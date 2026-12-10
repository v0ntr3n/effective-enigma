use std::collections::{BTreeMap, BTreeSet, HashMap};
use std::fs::{self, File, OpenOptions};
use std::io::Write;
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicU64, Ordering};
use std::sync::Mutex;

use crate::error::{PlayerError, Result};
use crate::json::{jobj, JsonObjReader, JsonValue};
use crate::models::{Account, PlayerProfile, StarterPackConfig};
use crate::sqlite_db::{EventCatalogRow, GroupCommitStats, PlayerRankRow, SqliteDb};
use crate::wal::{WalOp, WriteAheadLog};

static TMP_FILE_SEQ: AtomicU64 = AtomicU64::new(1);

pub fn atomic_write_bytes(target: &Path, bytes: &[u8]) -> Result<()> {
    let parent = target.parent().ok_or_else(|| {
        PlayerError::InvalidParameter(format!(
            "path '{}' has no parent directory",
            target.display()
        ))
    })?;
    fs::create_dir_all(parent)?;
    let seq = TMP_FILE_SEQ.fetch_add(1, Ordering::Relaxed);
    let file_name = target
        .file_name()
        .and_then(|s| s.to_str())
        .unwrap_or("snapshot.json");
    let tmp_path = parent.join(format!(".{file_name}.tmp.{}.{seq}", std::process::id()));
    {
        let mut f = OpenOptions::new()
            .create(true)
            .write(true)
            .truncate(true)
            .open(&tmp_path)?;
        f.write_all(bytes)?;
        f.sync_all()?;
    }
    if let Err(err) = fs::rename(&tmp_path, target) {
        let _ = fs::remove_file(&tmp_path);
        return Err(PlayerError::Io(err));
    }
    if let Ok(dir_handle) = File::open(parent) {
        let _ = dir_handle.sync_all();
    }
    Ok(())
}

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Hash)]
pub enum Realm {
    #[default]
    Main,
    TimeMachine,
}

impl Realm {
    #[inline]
    pub const fn from_is_tm(is_tm: bool) -> Self {
        if is_tm {
            Self::TimeMachine
        } else {
            Self::Main
        }
    }

    #[inline]
    pub const fn is_tm(self) -> bool {
        matches!(self, Self::TimeMachine)
    }
}

#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct RecoveryReport {
    pub loaded_accounts: usize,
    pub loaded_players: usize,
    pub turso_loaded_accounts: usize,
    pub turso_loaded_players: usize,
    pub migrated_to_turso: bool,
    pub replayed_wal_accounts: usize,
    pub replayed_wal_players: usize,
    pub cleaned_orphan_tmp_files: usize,
    pub truncated_corrupt_wal_bytes: u64,
}

pub struct PlayerStore {
    data_dir: PathBuf,
    players_dir: PathBuf,
    accounts_path: PathBuf,
    cross_guild_path: PathBuf,
    starter_config: StarterPackConfig,
    turso: SqliteDb,
    accounts: BTreeMap<String, Account>,
    username_ci_index: HashMap<String, String>,
    players: BTreeMap<u64, PlayerProfile>,
    pid_to_uid: HashMap<String, u64>,
    kv_cache: Mutex<HashMap<String, Option<String>>>,
    cross_guild_state: Option<JsonValue>,
    next_uid: u64,
    wal: Option<WriteAheadLog>,
    turso_only: bool,
    ops_since_checkpoint: u64,
    last_recovery: RecoveryReport,
    tm_scope: bool,
}

fn project_realm_mut(working: &mut PlayerProfile, realm: Realm) -> Result<&mut PlayerProfile> {
    match realm {
        Realm::Main => Ok(working),
        Realm::TimeMachine => {
            if working.uid >= 1_000_000_000 {
                Ok(working)
            } else if let Some(ref mut tm) = working.tm_profile {
                Ok(tm.as_mut())
            } else {
                Err(PlayerError::TmUserNotCreated(working.uid))
            }
        }
    }
}

fn finalize_realm_revision(
    working: &mut PlayerProfile,
    realm: Realm,
    prev_rev: u64,
    prev_tm_rev: Option<u64>,
) {
    if realm == Realm::TimeMachine && working.uid < 1_000_000_000 {
        if let (Some(ref mut tm), Some(prev_tr)) = (&mut working.tm_profile, prev_tm_rev) {
            if tm.revision <= prev_tr {
                tm.revision = prev_tr + 1;
            }
        }
    }
    if working.revision <= prev_rev {
        working.revision = prev_rev + 1;
    }
}

impl PlayerStore {
    const AUTO_COMPACT_WAL_BYTES: u64 = 4 * 1024 * 1024;
    const AUTO_COMPACT_WAL_OPS: u64 = 64;

    pub fn open(data_dir: impl AsRef<Path>, starter_config: StarterPackConfig) -> Result<Self> {
        Self::open_with_mode(data_dir, starter_config, false)
    }

    pub fn open_turso_only(
        data_dir: impl AsRef<Path>,
        starter_config: StarterPackConfig,
    ) -> Result<Self> {
        Self::open_with_mode(data_dir, starter_config, true)
    }

    fn open_with_mode(
        data_dir: impl AsRef<Path>,
        starter_config: StarterPackConfig,
        turso_only: bool,
    ) -> Result<Self> {
        let data_dir = data_dir.as_ref().to_path_buf();
        let (players_dir, wal_dir) = (data_dir.join("players"), data_dir.join("wal"));
        fs::create_dir_all(&data_dir)?;
        if !turso_only {
            fs::create_dir_all(&players_dir)?;
            fs::create_dir_all(&wal_dir)?;
        }

        let mut report = RecoveryReport::default();
        for dir in [&data_dir, &players_dir, &wal_dir] {
            report.cleaned_orphan_tmp_files += sweep_orphan_tmp_files(dir)?;
        }

        let turso = SqliteDb::open(data_dir.join("gserver.db"))?;
        let mut accounts = turso.load_all_accounts()?;
        let mut players = turso.load_all_players()?;
        let mut cross_guild_state = turso
            .get_kv("cross_guilds")?
            .map(|t| JsonValue::parse(&t))
            .transpose()?;
        let mut next_uid = turso.get_next_uid()?.unwrap_or(50_001);
        let bump_next_uid = |next: &mut u64, uid: u64| {
            if uid >= *next {
                *next = uid + 1;
            }
        };
        for acc in accounts.values() {
            for &uid in acc.characters.values() {
                bump_next_uid(&mut next_uid, uid);
            }
        }
        for &uid in players.keys() {
            bump_next_uid(&mut next_uid, uid);
        }

        let turso_was_empty =
            accounts.is_empty() && players.is_empty() && cross_guild_state.is_none();
        report.turso_loaded_accounts = accounts.len();
        report.turso_loaded_players = players.len();

        let wal_path = wal_dir.join("operations.wal");
        let wal_existed = wal_path.exists();
        let mut needs_bulk_turso_sync = false;

        let accounts_path = data_dir.join("accounts.json");
        if accounts_path.exists() {
            let val = JsonValue::parse(&fs::read_to_string(&accounts_path)?)?;
            let r = JsonObjReader::new(&val, "accounts.json")?;
            let json_next_uid = r.opt_u64("next_uid", 50_001)?;
            if json_next_uid > next_uid {
                next_uid = json_next_uid;
                needs_bulk_turso_sync = true;
            }
            for (pid, a_val) in r.opt_obj("accounts")?.into_iter().flatten() {
                let mut acc = Account::from_json(a_val)?;
                acc.pid = pid.clone();
                for &uid in acc.characters.values() {
                    bump_next_uid(&mut next_uid, uid);
                }
                if accounts
                    .get(pid.as_str())
                    .is_none_or(|ex| !wal_existed && ex != &acc)
                {
                    accounts.insert(pid.clone(), acc);
                    needs_bulk_turso_sync = true;
                }
            }
        }

        if players_dir.exists() {
            for entry in fs::read_dir(&players_dir)? {
                let path = entry?.path();
                if path.extension().and_then(|s| s.to_str()) != Some("json")
                    || path
                        .file_name()
                        .and_then(|s| s.to_str())
                        .is_none_or(|n| n.starts_with('.'))
                {
                    continue;
                }
                let player = PlayerProfile::from_storage_json(&JsonValue::parse(
                    &fs::read_to_string(&path)?,
                )?)?;
                bump_next_uid(&mut next_uid, player.uid);
                if players
                    .get(&player.uid)
                    .is_none_or(|ex| player.revision > ex.revision)
                {
                    players.insert(player.uid, player);
                    needs_bulk_turso_sync = true;
                }
            }
        }

        let cross_guild_path = data_dir.join("cross_guilds.json");
        if cross_guild_state.is_none() && cross_guild_path.exists() {
            cross_guild_state = Some(JsonValue::parse(&fs::read_to_string(&cross_guild_path)?)?);
            needs_bulk_turso_sync = true;
        }

        report.loaded_accounts = accounts.len();
        report.loaded_players = players.len();

        let (wal, wal_records, truncated_wal_bytes) = if !turso_only || wal_existed {
            let (w, scan) = WriteAheadLog::open_and_recover(wal_path)?;
            (
                (!turso_only).then_some(w),
                scan.records,
                scan.truncated_corrupt_tail_bytes,
            )
        } else {
            (None, Vec::new(), 0)
        };
        report.truncated_corrupt_wal_bytes = truncated_wal_bytes;

        let (mut dirty_accounts, mut dirty_cross_guild) = (false, false);
        let mut dirty_player_uids = BTreeSet::new();
        let wal_record_count = wal_records.len() as u64;
        let last_wal_ts = wal_records.last().map_or(0, |r| r.timestamp);

        for rec in wal_records {
            match rec.op {
                WalOp::UpsertAccount(acc) => {
                    let acc = *acc;
                    for &uid in acc.characters.values() {
                        bump_next_uid(&mut next_uid, uid);
                    }
                    if accounts.get(&acc.pid) != Some(&acc) {
                        accounts.insert(acc.pid.clone(), acc);
                        dirty_accounts = true;
                        needs_bulk_turso_sync = true;
                        report.replayed_wal_accounts += 1;
                    }
                }
                WalOp::UpsertPlayer(player) => {
                    let player = *player;
                    bump_next_uid(&mut next_uid, player.uid);
                    if players
                        .get(&player.uid)
                        .is_none_or(|ex| player.revision > ex.revision || ex != &player)
                    {
                        let uid = player.uid;
                        players.insert(uid, player);
                        dirty_player_uids.insert(uid);
                        needs_bulk_turso_sync = true;
                        report.replayed_wal_players += 1;
                    }
                }
                WalOp::SetCrossGuildState(state) => {
                    if cross_guild_state.as_ref() != Some(&state) {
                        cross_guild_state = Some(state);
                        dirty_cross_guild = true;
                        needs_bulk_turso_sync = true;
                    }
                }
                WalOp::Checkpoint { .. } => {}
            }
        }

        for (&uid, player) in &mut players {
            if let Some(ref mut tm) = player.tm_profile {
                if tm
                    .va_config
                    .get("_is_tm_profile")
                    .and_then(JsonValue::as_bool)
                    != Some(true)
                {
                    tm.va_config
                        .insert("_is_tm_profile".to_string(), JsonValue::Bool(true));
                    dirty_player_uids.insert(uid);
                }
                if tm.normalize_treasure_reinforce_exp() {
                    dirty_player_uids.insert(uid);
                }
            }
            if player.normalize_treasure_reinforce_exp() {
                dirty_player_uids.insert(uid);
            }
        }

        if needs_bulk_turso_sync || !dirty_player_uids.is_empty() {
            let sync_ts = if last_wal_ts > 0 {
                last_wal_ts
            } else {
                std::time::SystemTime::now()
                    .duration_since(std::time::UNIX_EPOCH)
                    .map_or(1_796_000_000, |d| d.as_secs())
            };
            if !turso_was_empty && !needs_bulk_turso_sync {
                turso.upsert_players_batch(
                    dirty_player_uids.iter().filter_map(|uid| players.get(uid)),
                    sync_ts,
                )?;
            } else {
                turso.bulk_migrate(
                    &accounts,
                    &players,
                    cross_guild_state.as_ref(),
                    next_uid,
                    sync_ts,
                )?;
                if turso_was_empty
                    && (!accounts.is_empty() || !players.is_empty() || cross_guild_state.is_some())
                {
                    report.migrated_to_turso = true;
                    tracing::info!(accounts = accounts.len(), players = players.len(), db = %turso.path().display(), "Auto-migrated legacy JSON/WAL state into local Turso database");
                }
            }
        }

        let mut username_ci_index = HashMap::with_capacity(accounts.len());
        for (pid, acc) in &accounts {
            username_ci_index
                .entry(acc.username.to_ascii_lowercase())
                .or_insert_with(|| pid.clone());
        }

        let mut pid_to_uid = HashMap::with_capacity(players.len());
        for (&uid, player) in &players {
            if uid < 1_000_000_000 {
                pid_to_uid.entry(player.pid.clone()).or_insert(uid);
            }
        }
        for (&uid, player) in &players {
            if uid >= 1_000_000_000 {
                pid_to_uid.entry(player.pid.clone()).or_insert(uid);
            }
        }

        let mut store = Self {
            data_dir,
            players_dir,
            accounts_path,
            cross_guild_path,
            starter_config,
            turso,
            accounts,
            username_ci_index,
            players,
            pid_to_uid,
            kv_cache: Mutex::new(HashMap::new()),
            cross_guild_state,
            next_uid,
            wal,
            turso_only,
            ops_since_checkpoint: wal_record_count,
            last_recovery: report,
            tm_scope: false,
        };

        if !store.turso_only {
            if dirty_accounts || !store.accounts_path.exists() {
                store.write_accounts_snapshot()?;
            }
            for uid in dirty_player_uids {
                if let Some(player) = store.players.get(&uid) {
                    store.write_player_snapshot(player)?;
                }
            }
            if dirty_cross_guild
                || (store.cross_guild_state.is_some() && !store.cross_guild_path.exists())
            {
                store.write_cross_guild_snapshot()?;
            }
            if let Some(ref mut wal) = store.wal {
                if wal.size_bytes() >= Self::AUTO_COMPACT_WAL_BYTES
                    || store.ops_since_checkpoint >= Self::AUTO_COMPACT_WAL_OPS
                {
                    wal.reset_with_checkpoint(last_wal_ts)?;
                    store.ops_since_checkpoint = 0;
                }
            }
        }
        Ok(store)
    }

    pub fn turso_db_path(&self) -> &Path {
        self.turso.path()
    }

    pub fn get_kv_json(&self, key: &str) -> Result<Option<String>> {
        let mut cache = self.kv_cache.lock().unwrap_or_else(|e| e.into_inner());
        if let Some(cached) = cache.get(key) {
            return Ok(cached.clone());
        }
        let fetched = self.turso.get_kv(key)?;
        cache.insert(key.to_string(), fetched.clone());
        Ok(fetched)
    }

    pub fn set_kv_json(&self, key: &str, payload: &str, now_ts: u64) -> Result<()> {
        let mut cache = self.kv_cache.lock().unwrap_or_else(|e| e.into_inner());
        self.turso.set_kv(key, payload, now_ts)?;
        cache.insert(key.to_string(), Some(payload.to_string()));
        Ok(())
    }

    pub fn query_top_players_by_fight_force(&self, limit: usize) -> Result<Vec<PlayerRankRow>> {
        self.turso.query_top_players_by_fight_force(limit)
    }
    pub fn load_events_catalog(&self) -> Result<Vec<EventCatalogRow>> {
        self.turso.load_all_events_catalog()
    }
    pub fn upsert_event_catalog(&self, row: &EventCatalogRow, now_ts: u64) -> Result<()> {
        self.turso.upsert_event_catalog(row, now_ts)
    }

    pub fn seed_events_catalog_if_empty(
        &self,
        rows: &[EventCatalogRow],
        now_ts: u64,
    ) -> Result<bool> {
        if self.turso.count_events_catalog()? == 0 && !rows.is_empty() {
            self.turso.bulk_upsert_events_catalog(rows, now_ts)?;
            tracing::info!(events = rows.len(), db = %self.turso.path().display(), "Seeded official events_catalog into local Turso database");
            return Ok(true);
        }
        Ok(false)
    }

    pub fn data_dir(&self) -> &Path {
        &self.data_dir
    }
    pub fn accounts_path(&self) -> &Path {
        &self.accounts_path
    }
    pub fn player_path(&self, uid: u64) -> PathBuf {
        self.players_dir.join(format!("{uid}.json"))
    }
    pub fn starter_config(&self) -> &StarterPackConfig {
        &self.starter_config
    }
    pub fn last_recovery_report(&self) -> &RecoveryReport {
        &self.last_recovery
    }
    pub fn accounts(&self) -> &BTreeMap<String, Account> {
        &self.accounts
    }
    pub fn get_account(&self, pid: &str) -> Option<&Account> {
        self.accounts.get(pid)
    }

    #[inline]
    pub fn find_uid_by_pid(&self, pid: &str) -> Option<u64> {
        self.pid_to_uid.get(pid).copied()
    }

    pub fn find_account_by_username(&self, username: &str) -> Option<&Account> {
        let ci_match = self.find_account_by_username_ci(username)?;
        if ci_match.username == username {
            return Some(ci_match);
        }
        self.accounts.values().find(|a| a.username == username)
    }

    pub fn find_account_by_username_ci(&self, username: &str) -> Option<&Account> {
        let pid = self.username_ci_index.get(&username.to_ascii_lowercase())?;
        self.accounts.get(pid)
    }

    pub const fn is_tm_scope(&self) -> bool {
        self.tm_scope
    }
    pub const fn current_realm(&self) -> Realm {
        Realm::from_is_tm(self.tm_scope)
    }
    pub fn set_tm_scope(&mut self, active: bool) {
        self.tm_scope = active;
    }
    pub fn get_main_player(&self, uid: u64) -> Option<&PlayerProfile> {
        self.players.get(&uid)
    }

    pub fn get_player_in_realm(&self, uid: u64, realm: Realm) -> Option<&PlayerProfile> {
        let p = self.players.get(&uid)?;
        match realm {
            Realm::Main => (p.uid < 1_000_000_000).then_some(p),
            Realm::TimeMachine => {
                if p.uid >= 1_000_000_000 {
                    Some(p)
                } else {
                    p.tm_profile.as_deref()
                }
            }
        }
    }

    pub fn get_player(&self, uid: u64) -> Option<&PlayerProfile> {
        self.get_player_in_realm(uid, Realm::from_is_tm(self.tm_scope))
    }

    pub fn all_players_in_realm(&self, realm: Realm) -> impl Iterator<Item = &PlayerProfile> {
        let players_ref = &self.players;
        self.players.values().filter_map(move |p| match realm {
            Realm::Main => (p.uid < 1_000_000_000).then_some(p),
            Realm::TimeMachine => {
                if p.uid >= 1_000_000_000 {
                    players_ref
                        .get(&(p.uid - 1_000_000_000))
                        .is_none_or(|mp| mp.tm_profile.is_none())
                        .then_some(p)
                } else {
                    p.tm_profile.as_deref()
                }
            }
        })
    }

    pub fn all_players(&self) -> impl Iterator<Item = &PlayerProfile> {
        self.all_players_in_realm(Realm::from_is_tm(self.tm_scope))
    }

    pub fn get_player_for_account_in_realm(
        &self,
        pid: &str,
        group_id: &str,
        realm: Realm,
    ) -> Option<&PlayerProfile> {
        let uid = self.accounts.get(pid)?.characters.get(group_id).copied()?;
        self.get_player_in_realm(uid, realm)
    }

    pub fn get_player_for_account(&self, pid: &str, group_id: &str) -> Option<&PlayerProfile> {
        self.get_player_for_account_in_realm(pid, group_id, Realm::from_is_tm(self.tm_scope))
    }

    pub fn get_main_player_for_account(&self, pid: &str, group_id: &str) -> Option<&PlayerProfile> {
        let uid = self.accounts.get(pid)?.characters.get(group_id).copied()?;
        (uid < 1_000_000_000)
            .then(|| self.players.get(&uid))
            .flatten()
    }

    pub fn get_user_before_login(&self, pid: &str, group_id: &str) -> Result<JsonValue> {
        let acc = self
            .accounts
            .get(pid)
            .ok_or_else(|| PlayerError::AccountNotFound(pid.to_string()))?;
        if let Some(&uid) = acc
            .characters
            .get(group_id)
            .filter(|&&u| self.tm_scope || u < 1_000_000_000)
        {
            if let Some(player) = self.players.get(&uid) {
                return Ok(player.to_vnsg2_user_before_login());
            }
        }
        Ok(JsonValue::empty_object())
    }

    pub fn list_character_summaries(&self, pid: &str) -> Result<Vec<JsonValue>> {
        let acc = self
            .accounts
            .get(pid)
            .ok_or_else(|| PlayerError::AccountNotFound(pid.to_string()))?;
        Ok(acc
            .characters
            .values()
            .filter(|&&uid| uid < 1_000_000_000)
            .filter_map(|uid| {
                self.players
                    .get(uid)
                    .map(PlayerProfile::to_character_summary)
            })
            .collect())
    }

    fn put_account_in_memory(&mut self, acc: Account) {
        if let Some(prev) = self.accounts.get(&acc.pid) {
            if !prev.username.eq_ignore_ascii_case(&acc.username) {
                let old_lower = prev.username.to_ascii_lowercase();
                if self
                    .username_ci_index
                    .get(&old_lower)
                    .is_some_and(|p| p == &acc.pid)
                {
                    self.username_ci_index.remove(&old_lower);
                }
            }
        }
        self.username_ci_index
            .insert(acc.username.to_ascii_lowercase(), acc.pid.clone());
        self.accounts.insert(acc.pid.clone(), acc);
    }

    fn put_player_in_memory(&mut self, profile: PlayerProfile) {
        let uid = profile.uid;
        if let Some(prev) = self.players.get(&uid) {
            if prev.pid != profile.pid && self.pid_to_uid.get(&prev.pid) == Some(&uid) {
                self.pid_to_uid.remove(&prev.pid);
                if let Some((&fallback_uid, _)) = self
                    .players
                    .iter()
                    .find(|(&u, p)| u != uid && u < 1_000_000_000 && p.pid == prev.pid)
                    .or_else(|| {
                        self.players
                            .iter()
                            .find(|(&u, p)| u != uid && p.pid == prev.pid)
                    })
                {
                    self.pid_to_uid.insert(prev.pid.clone(), fallback_uid);
                }
            }
        }
        match self.pid_to_uid.get(&profile.pid).copied() {
            None => {
                self.pid_to_uid.insert(profile.pid.clone(), uid);
            }
            Some(existing_uid) if uid < 1_000_000_000 && existing_uid >= 1_000_000_000 => {
                self.pid_to_uid.insert(profile.pid.clone(), uid);
            }
            _ => {}
        }
        self.players.insert(uid, profile);
    }

    fn persist_account(&mut self, acc: Account, now_ts: u64) -> Result<Account> {
        self.turso.upsert_account(&acc, now_ts)?;
        if let Some(ref mut wal) = self.wal {
            wal.append(now_ts, WalOp::UpsertAccount(Box::new(acc.clone())))?;
        }
        self.put_account_in_memory(acc.clone());
        if !self.turso_only {
            self.write_accounts_snapshot()?;
        }
        Ok(acc)
    }

    pub fn register_account(
        &mut self,
        pid: impl Into<String>,
        qid: impl Into<String>,
        username: impl Into<String>,
        auth_token: impl Into<String>,
        now_ts: u64,
    ) -> Result<Account> {
        let (pid, username) = (pid.into(), username.into());
        if pid.trim().is_empty() || username.trim().is_empty() {
            return Err(PlayerError::InvalidParameter(
                "account pid and username must be non-empty".into(),
            ));
        }
        if self.accounts.contains_key(&pid) {
            return Err(PlayerError::AccountAlreadyExists(pid));
        }
        if self.find_account_by_username(&username).is_some() {
            return Err(PlayerError::AccountAlreadyExists(username));
        }

        let acc = Account {
            pid,
            qid: qid.into(),
            username,
            auth_token: auth_token.into(),
            characters: BTreeMap::new(),
            created_at: now_ts,
            last_login_at: now_ts,
            banned_until: 0,
            ban_reason: None,
            password_salt: None,
            password_hash: None,
            is_guest: None,
            device_id: None,
            reg_plosgn: None,
            login_count: None,
        };
        self.persist_account(acc, now_ts)
    }

    pub fn upsert_account_from_mapi(&mut self, incoming: Account, now_ts: u64) -> Result<Account> {
        if incoming.pid.trim().is_empty() || incoming.username.trim().is_empty() {
            return Err(PlayerError::InvalidParameter(
                "account pid and username must be non-empty".into(),
            ));
        }
        let updated = if let Some(existing) = self.accounts.get(&incoming.pid) {
            let mut merged = existing.clone();
            merged.last_login_at = incoming.last_login_at.max(merged.last_login_at);
            if !incoming.auth_token.is_empty() {
                merged.auth_token = incoming.auth_token;
            }
            if let Some(cnt) = incoming.login_count {
                merged.login_count = Some(cnt.max(merged.login_count.unwrap_or(0)));
            }
            if merged.password_hash.is_none()
                && merged.is_guest.is_none()
                && incoming.password_hash.is_some()
            {
                merged.password_salt = incoming.password_salt;
                merged.password_hash = incoming.password_hash;
                if merged.username.starts_with("acct_") && !incoming.username.is_empty() {
                    merged.username = incoming.username;
                }
                merged.is_guest = incoming.is_guest;
                if merged.device_id.is_none() {
                    merged.device_id = incoming.device_id;
                }
            }
            if merged.reg_plosgn.is_none() {
                merged.reg_plosgn = incoming.reg_plosgn;
            }
            merged
        } else {
            if self
                .find_account_by_username_ci(&incoming.username)
                .is_some()
            {
                return Err(PlayerError::AccountAlreadyExists(incoming.username));
            }
            incoming
        };
        self.persist_account(updated, now_ts)
    }

    pub fn create_character(
        &mut self,
        pid: &str,
        group_id: &str,
        utid: u32,
        uname: &str,
        now_ts: u64,
    ) -> Result<PlayerProfile> {
        let resolved_group = if group_id.is_empty() {
            self.starter_config.default_group_id.clone()
        } else {
            group_id.to_string()
        };
        let acc = self
            .accounts
            .get(pid)
            .ok_or_else(|| PlayerError::AccountNotFound(pid.to_string()))?;
        if let Some(&existing_uid) = acc
            .characters
            .get(&resolved_group)
            .filter(|&&u| u < 1_000_000_000 && self.players.contains_key(&u))
        {
            return Err(PlayerError::CharacterAlreadyExists {
                pid: pid.to_string(),
                group_id: resolved_group,
                uid: existing_uid,
            });
        }
        if self.players.values().any(|p| {
            p.uid < 1_000_000_000 && p.group_id == resolved_group && p.uname == uname.trim()
        }) {
            return Err(PlayerError::InvalidParameter(format!(
                "character uname '{}' is already taken in group {resolved_group}",
                uname.trim()
            )));
        }

        let uid = self.next_uid;
        let profile = PlayerProfile::new_character(
            uid,
            pid,
            resolved_group.clone(),
            utid,
            uname,
            now_ts,
            &self.starter_config,
        )?;
        let mut updated_acc = acc.clone();
        updated_acc.characters.insert(resolved_group, uid);
        updated_acc.last_login_at = now_ts;

        self.turso
            .upsert_character_and_account(&profile, &updated_acc, uid + 1, now_ts)?;
        self.kv_cache
            .lock()
            .unwrap_or_else(|e| e.into_inner())
            .insert("meta:next_uid".to_string(), Some((uid + 1).to_string()));
        if let Some(ref mut wal) = self.wal {
            wal.append(now_ts, WalOp::UpsertPlayer(Box::new(profile.clone())))?;
            wal.append(now_ts, WalOp::UpsertAccount(Box::new(updated_acc.clone())))?;
        }
        self.next_uid = uid + 1;
        self.put_player_in_memory(profile.clone());
        self.put_account_in_memory(updated_acc);
        if !self.turso_only {
            self.write_player_snapshot(&profile)?;
            self.write_accounts_snapshot()?;
        }
        Ok(profile)
    }

    /// Initializes `tm_profile` directly on the player container record (`tmUser.createUser`)
    /// without going through `mutate_player`, so it succeeds even when `tm_scope == true` and
    /// `working.tm_profile` is currently `None`.
    pub fn create_tm_character(
        &mut self,
        uid: u64,
        starter_htid: u32,
        now_ts: u64,
    ) -> Result<PlayerProfile> {
        let mut working = self
            .players
            .get(&uid)
            .cloned()
            .ok_or(PlayerError::CharacterNotFound(uid))?;
        let prev_rev = working.revision;
        let mut tm_char = PlayerProfile::new_tm_character(&working, starter_htid, now_ts)?;
        let _ = tm_char.set_user_config("guide_id", JsonValue::Int(240));
        let _ = tm_char.set_user_config("is_first_fighten", JsonValue::Bool(true));
        let _ = tm_char.set_user_config(
            "opened_copy_chapters",
            JsonValue::Array(vec![JsonValue::Int(1001)]),
        );
        tm_char
            .va_config
            .insert("_is_tm_profile".to_string(), JsonValue::Bool(true));
        working.tm_profile = Some(Box::new(tm_char.clone()));
        working
            .va_config
            .insert("tm_created".to_string(), JsonValue::Bool(true));
        working.va_config.insert(
            "tm_starter_htid".to_string(),
            JsonValue::UInt(u64::from(starter_htid)),
        );
        working.revision = prev_rev.saturating_add(1);

        self.turso.upsert_player(&working, now_ts)?;
        if let Some(ref mut wal) = self.wal {
            wal.append(now_ts, WalOp::UpsertPlayer(Box::new(working.clone())))?;
        }
        if !self.turso_only {
            self.write_player_snapshot(&working)?;
        }
        self.put_player_in_memory(working);
        self.maybe_auto_compact_wal(now_ts)?;
        Ok(tm_char)
    }

    pub fn record_user_login(&mut self, uid: u64, now_ts: u64) -> Result<String> {
        let pid = self
            .players
            .get(&uid)
            .map(|p| p.pid.clone())
            .ok_or(PlayerError::CharacterNotFound(uid))?;
        if let Some(acc) = self.accounts.get(&pid).filter(|a| a.is_banned(now_ts)) {
            return Ok(format!(
                "ban:{}:{}",
                acc.banned_until,
                acc.ban_reason.as_deref().unwrap_or("suspended")
            ));
        }
        let mut working = self
            .players
            .get(&uid)
            .cloned()
            .ok_or(PlayerError::CharacterNotFound(uid))?;
        let prev_rev = working.revision;
        working.tick_stamina_recovery(now_ts);
        working.last_login_time = working.login_time;
        working.login_time = now_ts;
        if let Some(ref mut tm) = working.tm_profile {
            tm.tick_stamina_recovery(now_ts);
            tm.last_login_time = tm.login_time;
            tm.login_time = now_ts;
            tm.revision = tm.revision.saturating_add(1);
        }
        working.revision = prev_rev.saturating_add(1);

        self.turso.upsert_player(&working, now_ts)?;
        if let Some(ref mut wal) = self.wal {
            wal.append(now_ts, WalOp::UpsertPlayer(Box::new(working.clone())))?;
        }
        if !self.turso_only {
            self.write_player_snapshot(&working)?;
        }
        self.put_player_in_memory(working);
        self.maybe_auto_compact_wal(now_ts)?;
        Ok("ok".into())
    }

    pub fn mutate_player_in_realm<R, F>(
        &mut self,
        uid: u64,
        realm: Realm,
        now_ts: u64,
        f: F,
    ) -> Result<R>
    where
        F: FnOnce(&mut PlayerProfile) -> Result<R>,
    {
        let mut working = self
            .players
            .get(&uid)
            .cloned()
            .ok_or(PlayerError::CharacterNotFound(uid))?;
        let prev_rev = working.revision;
        let prev_tm_rev = working.tm_profile.as_ref().map(|tm| tm.revision);
        let out = {
            let target = project_realm_mut(&mut working, realm)?;
            f(target)?
        };

        if self
            .players
            .get(&uid)
            .is_some_and(|existing| &working == existing)
        {
            return Ok(out);
        }

        finalize_realm_revision(&mut working, realm, prev_rev, prev_tm_rev);

        self.turso.upsert_player(&working, now_ts)?;
        if let Some(ref mut wal) = self.wal {
            wal.append(now_ts, WalOp::UpsertPlayer(Box::new(working.clone())))?;
        }
        if !self.turso_only {
            self.write_player_snapshot(&working)?;
        }
        self.put_player_in_memory(working);
        self.maybe_auto_compact_wal(now_ts)?;
        Ok(out)
    }

    pub fn mutate_player<F, R>(&mut self, uid: u64, now_ts: u64, f: F) -> Result<R>
    where
        F: FnOnce(&mut PlayerProfile) -> Result<R>,
    {
        self.mutate_player_in_realm(uid, Realm::from_is_tm(self.tm_scope), now_ts, f)
    }

    pub fn mutate_two_players_in_realm<R, F>(
        &mut self,
        uid_a: u64,
        uid_b: u64,
        realm: Realm,
        now_ts: u64,
        f: F,
    ) -> Result<R>
    where
        F: FnOnce(&mut PlayerProfile, &mut PlayerProfile) -> Result<R>,
    {
        if uid_a == uid_b {
            return Err(PlayerError::InvalidParameter(format!(
                "mutate_two_players_in_realm requires distinct uids (got {uid_a})"
            )));
        }
        let mut working_a = self
            .players
            .get(&uid_a)
            .cloned()
            .ok_or(PlayerError::CharacterNotFound(uid_a))?;
        let mut working_b = self
            .players
            .get(&uid_b)
            .cloned()
            .ok_or(PlayerError::CharacterNotFound(uid_b))?;
        let prev_rev_a = working_a.revision;
        let prev_tm_rev_a = working_a.tm_profile.as_ref().map(|tm| tm.revision);
        let prev_rev_b = working_b.revision;
        let prev_tm_rev_b = working_b.tm_profile.as_ref().map(|tm| tm.revision);

        let out = {
            let target_a = project_realm_mut(&mut working_a, realm)?;
            let target_b = project_realm_mut(&mut working_b, realm)?;
            f(target_a, target_b)?
        };

        let dirty_a = !self.players.get(&uid_a).is_some_and(|ex| &working_a == ex);
        let dirty_b = !self.players.get(&uid_b).is_some_and(|ex| &working_b == ex);
        if !dirty_a && !dirty_b {
            return Ok(out);
        }

        if dirty_a {
            finalize_realm_revision(&mut working_a, realm, prev_rev_a, prev_tm_rev_a);
        }
        if dirty_b {
            finalize_realm_revision(&mut working_b, realm, prev_rev_b, prev_tm_rev_b);
        }

        let mut batch_refs = Vec::with_capacity(2);
        if dirty_a {
            batch_refs.push(&working_a);
        }
        if dirty_b {
            batch_refs.push(&working_b);
        }
        self.turso.upsert_players_batch(batch_refs, now_ts)?;

        let mut wal_ops = 0u64;
        if let Some(ref mut wal) = self.wal {
            if dirty_a {
                wal.append(now_ts, WalOp::UpsertPlayer(Box::new(working_a.clone())))?;
                wal_ops += 1;
            }
            if dirty_b {
                wal.append(now_ts, WalOp::UpsertPlayer(Box::new(working_b.clone())))?;
                wal_ops += 1;
            }
        }
        if !self.turso_only {
            if dirty_a {
                self.write_player_snapshot(&working_a)?;
            }
            if dirty_b {
                self.write_player_snapshot(&working_b)?;
            }
        }
        if dirty_a {
            self.put_player_in_memory(working_a);
        }
        if dirty_b {
            self.put_player_in_memory(working_b);
        }
        self.maybe_auto_compact_wal_ops(now_ts, wal_ops.max(1))?;
        Ok(out)
    }

    pub fn mutate_players_batch_in_realm<R, F>(
        &mut self,
        uids: &[u64],
        realm: Realm,
        now_ts: u64,
        f: F,
    ) -> Result<R>
    where
        F: FnOnce(&mut [&mut PlayerProfile]) -> Result<R>,
    {
        let mut seen = BTreeSet::new();
        let mut working_list = Vec::with_capacity(uids.len());
        let mut prev_revs = Vec::with_capacity(uids.len());
        for &uid in uids {
            if !seen.insert(uid) {
                return Err(PlayerError::InvalidParameter(format!(
                    "mutate_players_batch_in_realm requires distinct uids (duplicate {uid})"
                )));
            }
            let w = self
                .players
                .get(&uid)
                .cloned()
                .ok_or(PlayerError::CharacterNotFound(uid))?;
            prev_revs.push((w.revision, w.tm_profile.as_ref().map(|tm| tm.revision)));
            working_list.push(w);
        }

        let out = {
            let mut targets = Vec::with_capacity(working_list.len());
            for w in &mut working_list {
                targets.push(project_realm_mut(w, realm)?);
            }
            f(&mut targets)?
        };

        let mut dirty_indices = Vec::new();
        for (idx, w) in working_list.iter_mut().enumerate() {
            let uid = w.uid;
            if !self.players.get(&uid).is_some_and(|ex| w == ex) {
                let (prev_rev, prev_tm_rev) = prev_revs[idx];
                finalize_realm_revision(w, realm, prev_rev, prev_tm_rev);
                dirty_indices.push(idx);
            }
        }
        if dirty_indices.is_empty() {
            return Ok(out);
        }

        self.turso
            .upsert_players_batch(dirty_indices.iter().map(|&idx| &working_list[idx]), now_ts)?;

        let mut wal_ops = 0u64;
        if let Some(ref mut wal) = self.wal {
            for &idx in &dirty_indices {
                wal.append(
                    now_ts,
                    WalOp::UpsertPlayer(Box::new(working_list[idx].clone())),
                )?;
                wal_ops += 1;
            }
        }
        if !self.turso_only {
            for &idx in &dirty_indices {
                self.write_player_snapshot(&working_list[idx])?;
            }
        }
        let dirty_mask: BTreeSet<usize> = dirty_indices.into_iter().collect();
        for (idx, w) in working_list.into_iter().enumerate() {
            if dirty_mask.contains(&idx) {
                self.put_player_in_memory(w);
            }
        }
        self.maybe_auto_compact_wal_ops(now_ts, wal_ops.max(1))?;
        Ok(out)
    }

    pub fn mutate_players_batch<R, F>(&mut self, uids: &[u64], now_ts: u64, f: F) -> Result<R>
    where
        F: FnOnce(&mut [&mut PlayerProfile]) -> Result<R>,
    {
        self.mutate_players_batch_in_realm(uids, Realm::from_is_tm(self.tm_scope), now_ts, f)
    }

    pub fn cross_guild_state(&self) -> Option<&JsonValue> {
        self.cross_guild_state.as_ref()
    }

    pub fn save_cross_guild_state(&mut self, now_ts: u64, state: JsonValue) -> Result<()> {
        let payload = state.to_json_string();
        self.set_kv_json("cross_guilds", &payload, now_ts)?;
        if let Some(ref mut wal) = self.wal {
            wal.append(now_ts, WalOp::SetCrossGuildState(state.clone()))?;
        }
        self.cross_guild_state = Some(state);
        if !self.turso_only {
            self.write_cross_guild_snapshot()?;
        }
        self.maybe_auto_compact_wal(now_ts)
    }

    pub fn checkpoint(&mut self, now_ts: u64) -> Result<u64> {
        let _ = self.turso.checkpoint_wal_truncate()?;
        if self.turso_only {
            self.ops_since_checkpoint = 0;
            return Ok(0);
        }
        self.write_accounts_snapshot()?;
        for player in self.players.values() {
            self.write_player_snapshot(player)?;
        }
        self.write_cross_guild_snapshot()?;
        let seq = match self.wal {
            Some(ref mut wal) => wal.reset_with_checkpoint(now_ts)?,
            None => 0,
        };
        self.ops_since_checkpoint = 0;
        Ok(seq)
    }

    pub fn wal_size_bytes(&self) -> u64 {
        self.wal.as_ref().map_or(0, WriteAheadLog::size_bytes)
    }

    pub fn db_wal_size_bytes(&self) -> u64 {
        self.turso.wal_file_size_bytes()
    }

    pub fn db_group_commit_stats(&self) -> GroupCommitStats {
        self.turso.group_commit_stats()
    }

    fn maybe_auto_compact_wal(&mut self, now_ts: u64) -> Result<()> {
        self.maybe_auto_compact_wal_ops(now_ts, 1)
    }

    fn maybe_auto_compact_wal_ops(&mut self, now_ts: u64, ops: u64) -> Result<()> {
        let Some(ref mut wal) = self.wal else {
            return Ok(());
        };
        self.ops_since_checkpoint = self.ops_since_checkpoint.saturating_add(ops);
        if self.ops_since_checkpoint >= Self::AUTO_COMPACT_WAL_OPS
            || wal.size_bytes() >= Self::AUTO_COMPACT_WAL_BYTES
        {
            wal.reset_with_checkpoint(now_ts)?;
            self.ops_since_checkpoint = 0;
        }
        Ok(())
    }

    fn write_cross_guild_snapshot(&self) -> Result<()> {
        if let Some(ref state) = self.cross_guild_state {
            atomic_write_bytes(&self.cross_guild_path, state.to_json_pretty().as_bytes())?;
        }
        Ok(())
    }

    fn write_accounts_snapshot(&self) -> Result<()> {
        let acc_map = self
            .accounts
            .iter()
            .map(|(pid, acc)| (pid.clone(), acc.to_json()))
            .collect();
        let pretty = jobj! { "schema_version" => 1u32, "next_uid" => self.next_uid, "accounts" => JsonValue::Object(acc_map) }.to_json_pretty();
        atomic_write_bytes(&self.accounts_path, pretty.as_bytes())
    }

    fn write_player_snapshot(&self, player: &PlayerProfile) -> Result<()> {
        atomic_write_bytes(
            &self.player_path(player.uid),
            player.to_storage_json().to_json_pretty().as_bytes(),
        )
    }
}

fn sweep_orphan_tmp_files(dir: &Path) -> Result<usize> {
    if !dir.exists() {
        return Ok(0);
    }
    let mut removed = 0usize;
    for entry in fs::read_dir(dir)? {
        let path = entry?.path();
        if path.is_file()
            && path
                .file_name()
                .and_then(|s| s.to_str())
                .is_some_and(|n| n.contains(".tmp.") || n.ends_with(".ckpt.tmp"))
        {
            fs::remove_file(&path)?;
            removed += 1;
        }
    }
    Ok(removed)
}

#[cfg(test)]
mod wal_compaction_tests {
    use super::*;
    use crate::models::CurrencyType;

    fn fresh_dir(tag: &str) -> PathBuf {
        let dir = std::env::temp_dir().join(format!(
            "gserver_{tag}_{}_{}",
            std::process::id(),
            TMP_FILE_SEQ.fetch_add(1, Ordering::Relaxed)
        ));
        let _ = fs::remove_dir_all(&dir);
        dir
    }

    #[test]
    fn auto_compacts_wal_after_threshold_and_preserves_state_on_reopen() {
        let dir = fresh_dir("wal_compact_test");
        {
            let mut store = PlayerStore::open(&dir, StarterPackConfig::default()).unwrap();
            store
                .register_account("pid_c", "qid_c", "compact_user", "tok", 1_700_000_000)
                .unwrap();
            let p = store
                .create_character("pid_c", "1", 1, "CompTester", 1_700_000_001)
                .unwrap();
            for i in 0..70u64 {
                store
                    .mutate_player(p.uid, 1_700_000_010 + i, |pl| {
                        pl.grant_currency(CurrencyType::Copper, 100, 1_700_000_010 + i);
                        Ok(())
                    })
                    .unwrap();
            }
            assert!(store.wal_size_bytes() < 512 * 1024);
            store.checkpoint(1_700_000_999).unwrap();
            assert!(store.wal_size_bytes() < 512);
        }
        let reopened = PlayerStore::open(&dir, StarterPackConfig::default()).unwrap();
        assert!(
            reopened
                .get_player(50_001)
                .unwrap()
                .currencies
                .get(&CurrencyType::Copper)
                .copied()
                .unwrap_or(0)
                >= 7_000
        );
        let _ = fs::remove_dir_all(&dir);
    }

    #[test]
    fn turso_auto_migrates_legacy_json_and_survives_json_wal_removal() {
        let dir = fresh_dir("turso_migrate_test");
        let uid = {
            let mut store = PlayerStore::open(&dir, StarterPackConfig::default()).unwrap();
            store
                .register_account("pid_mig", "qid_mig", "legacy_user", "tok_m", 1_700_000_000)
                .unwrap();
            let p = store
                .create_character("pid_mig", "2900161", 1, "DiTruyen", 1_700_000_001)
                .unwrap();
            store
                .mutate_player(p.uid, 1_700_000_010, |pl| {
                    (pl.level, pl.vip, pl.fc) = (42, 16, 321_000);
                    Ok(())
                })
                .unwrap();
            p.uid
        };
        for entry in fs::read_dir(&dir).unwrap() {
            let path = entry.unwrap().path();
            if path
                .file_name()
                .and_then(|s| s.to_str())
                .is_some_and(|n| n.starts_with("gserver.db"))
            {
                let _ = fs::remove_file(&path);
            }
        }
        {
            let migrated = PlayerStore::open(&dir, StarterPackConfig::default()).unwrap();
            assert!(
                migrated.last_recovery_report().migrated_to_turso
                    && migrated.turso_db_path().exists()
            );
            let top = migrated.query_top_players_by_fight_force(5).unwrap();
            assert_eq!(
                (
                    top.len(),
                    top[0].uid,
                    top[0].level,
                    top[0].vip,
                    top[0].fight_force
                ),
                (1, uid, 42, 16, 321_000)
            );
        }
        let _ = fs::remove_file(dir.join("accounts.json"));
        let _ = fs::remove_dir_all(dir.join("players"));
        let _ = fs::remove_dir_all(dir.join("wal"));

        let pure_turso = PlayerStore::open(&dir, StarterPackConfig::default()).unwrap();
        assert_eq!(
            (
                pure_turso.last_recovery_report().turso_loaded_accounts,
                pure_turso.last_recovery_report().turso_loaded_players
            ),
            (1, 1)
        );
        let restored = pure_turso.get_player(uid).unwrap();
        assert_eq!(
            (
                restored.uname.as_str(),
                restored.level,
                restored.vip,
                restored.fc
            ),
            ("DiTruyen", 42, 16, 321_000)
        );
        let _ = fs::remove_dir_all(&dir);
    }
}
