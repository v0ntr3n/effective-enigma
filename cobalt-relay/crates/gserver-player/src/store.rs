use std::collections::BTreeMap;
use std::fs::{self, File, OpenOptions};
use std::io::Write;
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicU64, Ordering};

use crate::error::{PlayerError, Result};
use crate::json::{JsonObjReader, JsonValue};
use crate::models::{Account, PlayerProfile, StarterPackConfig};
use crate::turso_db::{EventCatalogRow, PlayerRankRow, TursoDb};
use crate::wal::{WalOp, WriteAheadLog};

static TMP_FILE_SEQ: AtomicU64 = AtomicU64::new(1);

/// Crash-safe atomic file replacement:
/// 1. Writes complete payload to `<target>.tmp.<pid>.<seq>` in the same directory.
/// 2. Calls `File::sync_all()` so data blocks reach stable storage before rename.
/// 3. Atomically replaces `<target>` via `fs::rename`.
/// 4. Calls `sync_all()` on the parent directory so the directory entry update is durable.
pub fn atomic_write_bytes(target: &Path, bytes: &[u8]) -> Result<()> {
    let parent = target.parent().ok_or_else(|| {
        PlayerError::InvalidParameter(format!(
            "path '{}' has no parent directory",
            target.display()
        ))
    })?;
    fs::create_dir_all(parent)?;

    let seq = TMP_FILE_SEQ.fetch_add(1, Ordering::Relaxed);
    let pid = std::process::id();
    let file_name = target
        .file_name()
        .and_then(|s| s.to_str())
        .unwrap_or("snapshot.json");
    let tmp_path = parent.join(format!(".{file_name}.tmp.{pid}.{seq}"));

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

/// Summary of startup integrity checks, Turso migration, and crash recovery executed by `PlayerStore::open`.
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

/// Embedded Turso SQLite + crash-safe WAL/snapshot persistence engine managing:
/// - `<root>/gserver.db` (authoritative local Turso SQLite database)
/// - `<root>/accounts.json` (JSON export mirror / legacy migration source)
/// - `<root>/players/<uid>.json` (JSON export mirror / legacy migration source)
/// - `<root>/wal/operations.wal` (auto-compacted CRC32 WAL)
pub struct PlayerStore {
    data_dir: PathBuf,
    players_dir: PathBuf,
    accounts_path: PathBuf,
    cross_guild_path: PathBuf,
    starter_config: StarterPackConfig,
    turso: TursoDb,
    accounts: BTreeMap<String, Account>,
    players: BTreeMap<u64, PlayerProfile>,
    cross_guild_state: Option<JsonValue>,
    next_uid: u64,
    wal: Option<WriteAheadLog>,
    turso_only: bool,
    ops_since_checkpoint: u64,
    last_recovery: RecoveryReport,
}

impl PlayerStore {
    /// UID offset separating Time Machine shadow profiles (`main_uid + TM_UID_OFFSET`) from
    /// main-world characters inside the single Turso `players` table.
    pub const TM_UID_OFFSET: u64 = 1_000_000_000;

    /// Automatic WAL compaction thresholds (keeps `operations.wal` compact at <= ~4 MiB while
    /// preserving full crash safety since Turso ACID commits & snapshots are always flushed first).
    const AUTO_COMPACT_WAL_BYTES: u64 = 4 * 1024 * 1024;
    const AUTO_COMPACT_WAL_OPS: u64 = 64;

    /// Open or initialize `<data_dir>` backed by local Turso (`gserver.db`) with legacy JSON/WAL
    /// mirrors enabled (used by legacy WAL/snapshot crash-recovery tests).
    pub fn open(data_dir: impl AsRef<Path>, starter_config: StarterPackConfig) -> Result<Self> {
        Self::open_with_mode(data_dir, starter_config, false)
    }

    /// Open or initialize `<data_dir>` in **Turso-only** mode: stores 100% of accounts, players,
    /// events, and server state strictly inside `<data_dir>/gserver.db` without writing redundant
    /// `accounts.json`, `players/*.json`, `cross_guilds.json`, or `wal/operations.wal` files.
    /// Any legacy JSON/WAL files already present on disk are still auto-migrated into `gserver.db`.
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
        let players_dir = data_dir.join("players");
        let wal_dir = data_dir.join("wal");
        fs::create_dir_all(&data_dir)?;
        if !turso_only {
            fs::create_dir_all(&players_dir)?;
            fs::create_dir_all(&wal_dir)?;
        }

        let mut report = RecoveryReport::default();
        report.cleaned_orphan_tmp_files += sweep_orphan_tmp_files(&data_dir)?;
        if players_dir.exists() {
            report.cleaned_orphan_tmp_files += sweep_orphan_tmp_files(&players_dir)?;
        }
        if wal_dir.exists() {
            report.cleaned_orphan_tmp_files += sweep_orphan_tmp_files(&wal_dir)?;
        }

        let turso = TursoDb::open(data_dir.join("gserver.db"))?;
        let mut accounts = turso.load_all_accounts()?;
        let mut players = turso.load_all_players()?;
        let mut cross_guild_state = match turso.get_kv("cross_guilds")? {
            Some(txt) => Some(JsonValue::parse(&txt)?),
            None => None,
        };
        let mut next_uid = turso.get_next_uid()?.unwrap_or(50_001);
        for acc in accounts.values() {
            for &uid in acc.characters.values() {
                if uid >= next_uid {
                    next_uid = uid + 1;
                }
            }
        }
        for &uid in players.keys() {
            if uid < Self::TM_UID_OFFSET && uid >= next_uid {
                next_uid = uid + 1;
            }
        }

        let turso_was_empty = accounts.is_empty() && players.is_empty() && cross_guild_state.is_none();
        report.turso_loaded_accounts = accounts.len();
        report.turso_loaded_players = players.len();

        let wal_path = wal_dir.join("operations.wal");
        let wal_existed = wal_path.exists();

        let mut needs_turso_sync = false;
        let accounts_path = data_dir.join("accounts.json");
        if accounts_path.exists() {
            let txt = fs::read_to_string(&accounts_path)?;
            let val = JsonValue::parse(&txt)?;
            let r = JsonObjReader::new(&val, "accounts.json")?;
            let json_next_uid = r.opt_u64("next_uid", 50_001)?;
            if json_next_uid > next_uid {
                next_uid = json_next_uid;
                needs_turso_sync = true;
            }
            if let Some(acc_obj) = r.opt_obj("accounts")? {
                for (pid, a_val) in acc_obj {
                    let mut acc = Account::from_json(a_val)?;
                    acc.pid = pid.clone();
                    for &uid in acc.characters.values() {
                        if uid >= next_uid {
                            next_uid = uid + 1;
                        }
                    }
                    let should_merge = match accounts.get(pid.as_str()) {
                        None => true,
                        // Honor direct admin edits to `accounts.json` when WAL was deliberately cleared
                        Some(existing) => !wal_existed && existing != &acc,
                    };
                    if should_merge {
                        accounts.insert(pid.clone(), acc);
                        needs_turso_sync = true;
                    }
                }
            }
        }

        if players_dir.exists() {
            for entry in fs::read_dir(&players_dir)? {
                let entry = entry?;
                let path = entry.path();
                if path.extension().and_then(|s| s.to_str()) != Some("json") {
                    continue;
                }
                let Some(name) = path.file_name().and_then(|s| s.to_str()) else {
                    continue;
                };
                if name.starts_with('.') {
                    continue;
                }
                let txt = fs::read_to_string(&path)?;
                let val = JsonValue::parse(&txt)?;
                let player = PlayerProfile::from_storage_json(&val)?;
                if player.uid >= next_uid {
                    next_uid = player.uid + 1;
                }
                let should_merge = match players.get(&player.uid) {
                    None => true,
                    Some(existing) => player.revision > existing.revision,
                };
                if should_merge {
                    players.insert(player.uid, player);
                    needs_turso_sync = true;
                }
            }
        }

        let cross_guild_path = data_dir.join("cross_guilds.json");
        if cross_guild_state.is_none() && cross_guild_path.exists() {
            let txt = fs::read_to_string(&cross_guild_path)?;
            cross_guild_state = Some(JsonValue::parse(&txt)?);
            needs_turso_sync = true;
        }

        report.loaded_accounts = accounts.len();
        report.loaded_players = players.len();

        let (wal, wal_records, truncated_wal_bytes) = if !turso_only || wal_existed {
            let (w, scan) = WriteAheadLog::open_and_recover(wal_path)?;
            let keep_wal = if turso_only { None } else { Some(w) };
            (keep_wal, scan.records, scan.truncated_corrupt_tail_bytes)
        } else {
            (None, Vec::new(), 0)
        };
        report.truncated_corrupt_wal_bytes = truncated_wal_bytes;

        // Replay WAL records that were durably committed before a crash prevented snapshot rename
        let mut dirty_accounts = false;
        let mut dirty_player_uids = Vec::new();
        let mut dirty_cross_guild = false;

        let wal_record_count = wal_records.len() as u64;
        let last_wal_ts = wal_records.last().map_or(0, |r| r.timestamp);
        for rec in wal_records {
            match rec.op {
                WalOp::UpsertAccount(acc) => {
                    let acc = *acc;
                    for &uid in acc.characters.values() {
                        if uid >= next_uid {
                            next_uid = uid + 1;
                        }
                    }
                    let needs_apply = accounts.get(&acc.pid) != Some(&acc);
                    if needs_apply {
                        accounts.insert(acc.pid.clone(), acc);
                        dirty_accounts = true;
                        needs_turso_sync = true;
                        report.replayed_wal_accounts += 1;
                    }
                }
                WalOp::UpsertPlayer(player) => {
                    let player = *player;
                    if player.uid >= next_uid {
                        next_uid = player.uid + 1;
                    }
                    let needs_apply = match players.get(&player.uid) {
                        None => true,
                        Some(existing) => {
                            player.revision > existing.revision || existing != &player
                        }
                    };
                    if needs_apply {
                        let uid = player.uid;
                        players.insert(uid, player);
                        if !dirty_player_uids.contains(&uid) {
                            dirty_player_uids.push(uid);
                        }
                        needs_turso_sync = true;
                        report.replayed_wal_players += 1;
                    }
                }
                WalOp::SetCrossGuildState(state) => {
                    if cross_guild_state.as_ref() != Some(&state) {
                        cross_guild_state = Some(state);
                        dirty_cross_guild = true;
                        needs_turso_sync = true;
                    }
                }
                WalOp::Checkpoint { .. } => {}
            }
        }

        // Normalize any legacy treasures whose cumulative `reinforce_exp` fell below their
        // `reinforce_level` curve threshold so client EXP bars never render negative.
        for (&uid, player) in players.iter_mut() {
            if player.normalize_treasure_reinforce_exp() {
                if !dirty_player_uids.contains(&uid) {
                    dirty_player_uids.push(uid);
                }
                needs_turso_sync = true;
            }
        }

        if needs_turso_sync {
            let sync_ts = if last_wal_ts > 0 {
                last_wal_ts
            } else {
                std::time::SystemTime::now()
                    .duration_since(std::time::UNIX_EPOCH)
                    .map(|d| d.as_secs())
                    .unwrap_or(1_796_000_000)
            };
            turso.bulk_migrate(
                &accounts,
                &players,
                cross_guild_state.as_ref(),
                next_uid,
                sync_ts,
            )?;
            if turso_was_empty && (!accounts.is_empty() || !players.is_empty() || cross_guild_state.is_some()) {
                report.migrated_to_turso = true;
                tracing::info!(
                    accounts = accounts.len(),
                    players = players.len(),
                    db = %turso.path().display(),
                    "Auto-migrated legacy JSON/WAL state into local Turso database"
                );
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
            players,
            cross_guild_state,
            next_uid,
            wal,
            turso_only,
            ops_since_checkpoint: wal_record_count,
            last_recovery: report,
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

            // Automatically compact oversized WAL once all recovered snapshots are durably on disk.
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

    /// Reads a JSON blob from Turso's `kv_state` table (e.g., `"events_schedule"`).
    pub fn get_kv_json(&self, key: &str) -> Result<Option<String>> {
        self.turso.get_kv(key)
    }

    /// Upserts a JSON blob into Turso's `kv_state` table.
    pub fn set_kv_json(&self, key: &str, payload: &str, now_ts: u64) -> Result<()> {
        self.turso.set_kv(key, payload, now_ts)
    }

    /// Queries the top `limit` players sorted by `fight_force DESC` directly from Turso SQL index.
    pub fn query_top_players_by_fight_force(&self, limit: usize) -> Result<Vec<PlayerRankRow>> {
        self.turso.query_top_players_by_fight_force(limit)
    }

    /// Loads all festival/activity rows stored in Turso's `events_catalog` SQL table.
    pub fn load_events_catalog(&self) -> Result<Vec<EventCatalogRow>> {
        self.turso.load_all_events_catalog()
    }

    /// Seeds `events_catalog` inside `gserver.db` if empty, returning `true` when seeded.
    pub fn seed_events_catalog_if_empty(
        &self,
        rows: &[EventCatalogRow],
        now_ts: u64,
    ) -> Result<bool> {
        if self.turso.count_events_catalog()? == 0 && !rows.is_empty() {
            self.turso.bulk_upsert_events_catalog(rows, now_ts)?;
            tracing::info!(
                events = rows.len(),
                db = %self.turso.path().display(),
                "Seeded official events_catalog into local Turso database"
            );
            return Ok(true);
        }
        Ok(false)
    }

    /// Inserts or updates a single event in Turso's `events_catalog` SQL table.
    pub fn upsert_event_catalog(&self, row: &EventCatalogRow, now_ts: u64) -> Result<()> {
        self.turso.upsert_event_catalog(row, now_ts)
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

    pub fn find_account_by_username(&self, username: &str) -> Option<&Account> {
        self.accounts.values().find(|a| a.username == username)
    }

    pub fn find_account_by_username_ci(&self, username: &str) -> Option<&Account> {
        self.accounts
            .values()
            .find(|a| a.username.eq_ignore_ascii_case(username))
    }

    pub fn get_player(&self, uid: u64) -> Option<&PlayerProfile> {
        self.players.get(&uid)
    }

    pub fn all_players(&self) -> impl Iterator<Item = &PlayerProfile> {
        self.players
            .values()
            .filter(|p| p.uid < Self::TM_UID_OFFSET)
    }

    pub fn all_tm_players(&self) -> impl Iterator<Item = &PlayerProfile> {
        self.players
            .values()
            .filter(|p| p.uid >= Self::TM_UID_OFFSET)
    }

    pub fn has_tm_character(&self, main_uid: u64) -> bool {
        self.players
            .contains_key(&main_uid.saturating_add(Self::TM_UID_OFFSET))
    }

    /// Creates a fresh Lv.1 Time Machine character (`main_uid + TM_UID_OFFSET`) in Turso
    /// `gserver.db` with only the protagonist + chosen starter hero (`starter_htid`), completely
    /// isolated from the main world's hero roster, squad, bag, silver, and level.
    pub fn create_tm_character(
        &mut self,
        main_uid: u64,
        starter_htid: u32,
        now_ts: u64,
    ) -> Result<PlayerProfile> {
        let tm_uid = main_uid.saturating_add(Self::TM_UID_OFFSET);
        if let Some(existing) = self.players.get(&tm_uid) {
            return Ok(existing.clone());
        }
        let main_prof = self
            .players
            .get(&main_uid)
            .ok_or(PlayerError::CharacterNotFound(main_uid))?
            .clone();

        let mut tm_starter = self.starter_config.clone();
        tm_starter.initial_level = 1;
        tm_starter.initial_vip = main_prof.vip;
        tm_starter.initial_vip_exp = main_prof.gold_recharge_accum_all;
        tm_starter.gold = main_prof.currency(crate::CurrencyType::Gold);
        tm_starter.gold_bind = main_prof.currency(crate::CurrencyType::GoldBind);
        tm_starter.copper = 50_000;
        tm_starter.hero_soul = 1_000;
        tm_starter.prestige = 0;
        tm_starter.jewel_num = 0;
        tm_starter.execution = 150;
        tm_starter.energy = 30;
        tm_starter.companion_heroes = if starter_htid > 0 {
            vec![crate::StarterHeroSeed {
                htid: starter_htid,
                level: 1,
                evolve_level: 0,
                auto_deploy_slot: Some(2),
            }]
        } else {
            Vec::new()
        };
        tm_starter.starter_items = Vec::new();

        let profile = PlayerProfile::new_character(
            tm_uid,
            &main_prof.pid,
            &main_prof.group_id,
            main_prof.utid,
            &main_prof.uname,
            now_ts,
            &tm_starter,
        )?;
        self.turso.upsert_player(&profile, now_ts)?;
        self.players.insert(tm_uid, profile.clone());
        Ok(profile)
    }

    pub fn get_player_for_account(&self, pid: &str, group_id: &str) -> Option<&PlayerProfile> {
        let acc = self.accounts.get(pid)?;
        let uid = acc.characters.get(group_id).copied()?;
        self.players.get(&uid)
    }

    /// Return `user.getUserBeforLogin` payload (`{}` if account has no character in `group_id`, else `{uid, ...}`).
    pub fn get_user_before_login(&self, pid: &str, group_id: &str) -> Result<JsonValue> {
        let acc = self
            .accounts
            .get(pid)
            .ok_or_else(|| PlayerError::AccountNotFound(pid.to_string()))?;
        if let Some(&uid) = acc.characters.get(group_id) {
            if let Some(player) = self.players.get(&uid) {
                return Ok(player.to_vnsg2_user_before_login());
            }
        }
        Ok(JsonValue::empty_object())
    }

    /// Return HTTP `/phone/loginrole/` / `user.getUsers` role summaries across all groups for `pid`.
    pub fn list_character_summaries(&self, pid: &str) -> Result<Vec<JsonValue>> {
        let acc = self
            .accounts
            .get(pid)
            .ok_or_else(|| PlayerError::AccountNotFound(pid.to_string()))?;
        let mut out = Vec::new();
        for &uid in acc.characters.values() {
            if let Some(p) = self.players.get(&uid) {
                out.push(p.to_character_summary());
            }
        }
        Ok(out)
    }

    /// Register a new account in `accounts.json` + WAL.
    pub fn register_account(
        &mut self,
        pid: impl Into<String>,
        qid: impl Into<String>,
        username: impl Into<String>,
        auth_token: impl Into<String>,
        now_ts: u64,
    ) -> Result<Account> {
        let pid = pid.into();
        let username = username.into();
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
            pid: pid.clone(),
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

        self.turso.upsert_account(&acc, now_ts)?;
        if let Some(ref mut wal) = self.wal {
            wal.append(now_ts, WalOp::UpsertAccount(Box::new(acc.clone())))?;
        }
        self.accounts.insert(pid, acc.clone());
        if !self.turso_only {
            self.write_accounts_snapshot()?;
        }
        Ok(acc)
    }

    /// Durably inserts a MAPI-registered account (with salted credentials / guest binding) or
    /// updates login metadata (`last_login_at`, `auth_token`, `login_count`) without EVER
    /// overwriting existing credentials or `characters`.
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
            // Only populate credentials/device metadata if the existing record had none;
            // NEVER overwrite an existing password hash or guest flag.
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
            if self.find_account_by_username_ci(&incoming.username).is_some() {
                return Err(PlayerError::AccountAlreadyExists(incoming.username));
            }
            incoming
        };

        self.turso.upsert_account(&updated, now_ts)?;
        if let Some(ref mut wal) = self.wal {
            wal.append(now_ts, WalOp::UpsertAccount(Box::new(updated.clone())))?;
        }
        self.accounts.insert(updated.pid.clone(), updated.clone());
        if !self.turso_only {
            self.write_accounts_snapshot()?;
        }
        Ok(updated)
    }

    /// Create a new character (`user.createUser`) with starter gift pack, writing WAL first and then
    /// atomically persisting `data/players/<uid>.json` and `data/accounts.json`.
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
        if let Some(&existing_uid) = acc.characters.get(&resolved_group) {
            return Err(PlayerError::CharacterAlreadyExists {
                pid: pid.to_string(),
                group_id: resolved_group,
                uid: existing_uid,
            });
        }

        // Reject duplicate character name within the same server group
        if self
            .players
            .values()
            .any(|p| p.group_id == resolved_group && p.uname == uname.trim())
        {
            return Err(PlayerError::InvalidParameter(format!(
                "character uname '{}' is already taken in group {}",
                uname.trim(),
                resolved_group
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

        // Commit atomically to Turso SQLite (plus legacy WAL/JSON when not turso_only)
        self.turso
            .upsert_character_and_account(&profile, &updated_acc, uid + 1, now_ts)?;
        if let Some(ref mut wal) = self.wal {
            wal.append(now_ts, WalOp::UpsertPlayer(Box::new(profile.clone())))?;
            wal.append(now_ts, WalOp::UpsertAccount(Box::new(updated_acc.clone())))?;
        }

        self.next_uid = uid + 1;
        self.players.insert(uid, profile.clone());
        self.accounts.insert(pid.to_string(), updated_acc);

        if !self.turso_only {
            self.write_player_snapshot(&profile)?;
            self.write_accounts_snapshot()?;
        }
        Ok(profile)
    }

    /// Execute `CS_USER_USERLOGIN` (`user.userLogin`): returns `"ok"` or `"ban:<until>:<reason>"`
    /// while updating login timestamps and natural stamina recovery.
    pub fn record_user_login(&mut self, uid: u64, now_ts: u64) -> Result<String> {
        let pid = self
            .players
            .get(&uid)
            .map(|p| p.pid.clone())
            .ok_or(PlayerError::CharacterNotFound(uid))?;

        if let Some(acc) = self.accounts.get(&pid) {
            if acc.is_banned(now_ts) {
                let reason = acc.ban_reason.as_deref().unwrap_or("suspended");
                return Ok(format!("ban:{}:{reason}", acc.banned_until));
            }
        }

        self.mutate_player(uid, now_ts, |player| {
            player.tick_stamina_recovery(now_ts);
            player.last_login_time = player.login_time;
            player.login_time = now_ts;
            player.revision = player.revision.saturating_add(1);
            Ok(())
        })?;

        Ok("ok".to_string())
    }

    /// Transactional player mutation:
    /// 1. Clones `PlayerProfile` so any error inside `f` leaves in-memory and on-disk state untouched!
    /// 2. Appends + `sync_data`s the post-mutation state to `operations.wal`.
    /// 3. Atomically writes `data/players/<uid>.json` via temp-file + `sync_all` + `fs::rename`.
    pub fn mutate_player<F, R>(&mut self, uid: u64, now_ts: u64, f: F) -> Result<R>
    where
        F: FnOnce(&mut PlayerProfile) -> Result<R>,
    {
        let mut working = self
            .players
            .get(&uid)
            .cloned()
            .ok_or(PlayerError::CharacterNotFound(uid))?;
        let prev_rev = working.revision;
        let out = f(&mut working)?;
        if working.revision <= prev_rev {
            working.revision = prev_rev + 1;
        }

        self.turso.upsert_player(&working, now_ts)?;
        if let Some(ref mut wal) = self.wal {
            wal.append(now_ts, WalOp::UpsertPlayer(Box::new(working.clone())))?;
        }
        if !self.turso_only {
            self.write_player_snapshot(&working)?;
        }
        self.players.insert(uid, working);
        self.maybe_auto_compact_wal(now_ts)?;
        Ok(out)
    }

    pub fn cross_guild_state(&self) -> Option<&JsonValue> {
        self.cross_guild_state.as_ref()
    }

    pub fn save_cross_guild_state(&mut self, now_ts: u64, state: JsonValue) -> Result<()> {
        self.turso
            .set_kv("cross_guilds", &state.to_json_string(), now_ts)?;
        if let Some(ref mut wal) = self.wal {
            wal.append(now_ts, WalOp::SetCrossGuildState(state.clone()))?;
        }
        self.cross_guild_state = Some(state);
        if !self.turso_only {
            self.write_cross_guild_snapshot()?;
        }
        self.maybe_auto_compact_wal(now_ts)
    }

    /// Flush all snapshots and compact `operations.wal` to a single checkpoint entry.
    pub fn checkpoint(&mut self, now_ts: u64) -> Result<u64> {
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
        self.wal.as_ref().map_or(0, |w| w.size_bytes())
    }

    fn maybe_auto_compact_wal(&mut self, now_ts: u64) -> Result<()> {
        let Some(ref mut wal) = self.wal else {
            return Ok(());
        };
        self.ops_since_checkpoint = self.ops_since_checkpoint.saturating_add(1);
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
            let pretty = state.to_json_pretty();
            atomic_write_bytes(&self.cross_guild_path, pretty.as_bytes())?;
        }
        Ok(())
    }

    fn write_accounts_snapshot(&self) -> Result<()> {
        let mut acc_map = BTreeMap::new();
        for (pid, acc) in &self.accounts {
            acc_map.insert(pid.clone(), acc.to_json());
        }
        let mut root = BTreeMap::new();
        root.insert("schema_version".into(), JsonValue::from(1u32));
        root.insert("next_uid".into(), JsonValue::from(self.next_uid));
        root.insert("accounts".into(), JsonValue::Object(acc_map));
        let pretty = JsonValue::Object(root).to_json_pretty();
        atomic_write_bytes(&self.accounts_path, pretty.as_bytes())
    }

    fn write_player_snapshot(&self, player: &PlayerProfile) -> Result<()> {
        let path = self.player_path(player.uid);
        let pretty = player.to_storage_json().to_json_pretty();
        atomic_write_bytes(&path, pretty.as_bytes())
    }
}

fn sweep_orphan_tmp_files(dir: &Path) -> Result<usize> {
    let mut removed = 0usize;
    if !dir.exists() {
        return Ok(0);
    }
    for entry in fs::read_dir(dir)? {
        let entry = entry?;
        let path = entry.path();
        if !path.is_file() {
            continue;
        }
        if let Some(name) = path.file_name().and_then(|s| s.to_str()) {
            if name.contains(".tmp.") || name.ends_with(".ckpt.tmp") {
                fs::remove_file(&path)?;
                removed += 1;
            }
        }
    }
    Ok(removed)
}

#[cfg(test)]
mod wal_compaction_tests {
    use super::*;
    use crate::models::CurrencyType;

    #[test]
    fn auto_compacts_wal_after_threshold_and_preserves_state_on_reopen() {
        let dir = std::env::temp_dir().join(format!(
            "gserver_wal_compact_test_{}_{}",
            std::process::id(),
            TMP_FILE_SEQ.fetch_add(1, Ordering::Relaxed)
        ));
        let _ = fs::remove_dir_all(&dir);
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
            // Should have auto-compacted at op 64, keeping WAL well below 1 MiB.
            assert!(
                store.wal_size_bytes() < 512 * 1024,
                "expected compacted WAL, got {} bytes",
                store.wal_size_bytes()
            );
            store.checkpoint(1_700_000_999).unwrap();
            assert!(store.wal_size_bytes() < 512);
        }
        // Reopen and verify all 70 copper mutations survived intact
        let reopened = PlayerStore::open(&dir, StarterPackConfig::default()).unwrap();
        let p = reopened.get_player(50_001).expect("player survives reopen");
        assert!(p.currencies.get(&CurrencyType::Copper).copied().unwrap_or(0) >= 7_000);
        let _ = fs::remove_dir_all(&dir);
    }

    #[test]
    fn turso_auto_migrates_legacy_json_and_survives_json_wal_removal() {
        let dir = std::env::temp_dir().join(format!(
            "gserver_turso_migrate_test_{}_{}",
            std::process::id(),
            TMP_FILE_SEQ.fetch_add(1, Ordering::Relaxed)
        ));
        let _ = fs::remove_dir_all(&dir);

        // Step 1: create state then delete gserver.db to simulate a legacy JSON-only server directory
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
                    pl.level = 42;
                    pl.vip = 16;
                    pl.fc = 321_000;
                    Ok(())
                })
                .unwrap();
            p.uid
        };

        // Remove gserver.db (+ WAL/SHM if any) so next open mimics first upgrade from legacy JSON
        for entry in fs::read_dir(&dir).unwrap() {
            let path = entry.unwrap().path();
            if let Some(name) = path.file_name().and_then(|s| s.to_str()) {
                if name.starts_with("gserver.db") {
                    let _ = fs::remove_file(&path);
                }
            }
        }

        // Step 2: reopen -> must auto-migrate into gserver.db
        {
            let migrated = PlayerStore::open(&dir, StarterPackConfig::default()).unwrap();
            assert!(migrated.last_recovery_report().migrated_to_turso);
            assert!(migrated.turso_db_path().exists());
            let top = migrated.query_top_players_by_fight_force(5).unwrap();
            assert_eq!(top.len(), 1);
            assert_eq!(top[0].uid, uid);
            assert_eq!(top[0].level, 42);
            assert_eq!(top[0].vip, 16);
            assert_eq!(top[0].fight_force, 321_000);
        }

        // Step 3: delete legacy JSON + WAL files -> gserver.db alone restores 100% of player state!
        let _ = fs::remove_file(dir.join("accounts.json"));
        let _ = fs::remove_dir_all(dir.join("players"));
        let _ = fs::remove_dir_all(dir.join("wal"));

        let pure_turso = PlayerStore::open(&dir, StarterPackConfig::default()).unwrap();
        assert_eq!(pure_turso.last_recovery_report().turso_loaded_accounts, 1);
        assert_eq!(pure_turso.last_recovery_report().turso_loaded_players, 1);
        let restored = pure_turso.get_player(uid).expect("restored from Turso gserver.db");
        assert_eq!(restored.uname, "DiTruyen");
        assert_eq!(restored.level, 42);
        assert_eq!(restored.vip, 16);
        assert_eq!(restored.fc, 321_000);

        let _ = fs::remove_dir_all(&dir);
    }
}
