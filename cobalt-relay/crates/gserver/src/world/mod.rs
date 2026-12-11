//! Thread-safe `ServerWorld` coordinating `MapiService` (HTTP SDK), `PlayerStore` (SQLite WAL
//! Async Write-Behind + Group-Commit), `GameplayEngine`, lock-free `ArcSwap` snapshots,
//! and live TCP peer pushes.

use std::collections::{BTreeMap, HashMap};
use std::sync::atomic::{AtomicU16, Ordering};
use std::sync::{Arc, Weak};
use std::time::{SystemTime, UNIX_EPOCH};

use arc_swap::ArcSwap;
use parking_lot::{Mutex as FastMutex, RwLock as FastRwLock};
use rustc_hash::FxHashMap;

use gserver_data::GameDataStore;
use gserver_events::bxh_snapshot::BxhSnapshot;
use gserver_events::gameplay_dispatch::{
    gp_register_and_role, sync_events_catalog_from_turso, HydratedProfileSig,
};
use gserver_events::world_rpcs::{HeroEvalEntry, SecondaryGatewayGrant};
use gserver_gameplay::engine::GameplayEngine;
use gserver_gameplay::state_sync::player_json_to_dto;
use gserver_http::{AccountPersistence, MapiService, PersistedAccount, RoleSummary};
use gserver_player::{Account, PlayerProfile, PlayerStore, SqliteFlushHandle};
use gserver_protocol::{RpcRequest, S2cEnvelope, ServerTxEncoder, Value};

use crate::config::DaemonConfig;
use crate::peer_tx::PeerTx;

mod auth_login;
mod auth_stage_a;
mod daily_rollover;
mod dispatch;
mod peers;

#[cfg(test)]
mod tests;
#[cfg(test)]
mod tests_audit_claimed_and_carnival;
#[cfg(test)]
mod tests_audit_wave1;
#[cfg(test)]
mod tests_audit_wave2;
#[cfg(test)]
mod tests_audit_wave3;
#[cfg(test)]
mod tests_daily_rollover;
#[cfg(test)]
mod tests_events_partner_tower;
#[cfg(test)]
mod tests_napon_and_vip_batch;
#[cfg(test)]
mod tests_tivo_world_vng;
#[cfg(test)]
mod tests_world_mine_and_events;

use self::auth_login::ReconnectTicketState;

/// Per-TCP-connection session state tracked across RPCs.
#[derive(Debug, Default, Clone)]
pub struct ConnectionSession {
    pub authenticated_pid: Option<String>,
    pub qid: String,
    pub group_id: String,
    pub logged_in_uid: Option<u64>,
    pub session_token: String,
    pub session_epoch: u64,
    pub is_tm: bool,
    pub is_royal_city: bool,
    pub is_secondary_channel: bool,
}

/// Output envelopes produced by handling one client `RpcRequest`.
#[derive(Debug, Clone)]
pub struct HandledRpc {
    /// Envelopes to send back to the calling TCP connection (response first, followed by caller pushes).
    pub caller_envelopes: Vec<S2cEnvelope>,
    /// Asynchronous `(target_uid, S2cEnvelope)` pushes to deliver to other connected peers.
    pub peer_envelopes: Vec<(u64, S2cEnvelope)>,
}

pub(super) struct WorldInner {
    pub(super) store: PlayerStore,
    pub(super) gameplay: GameplayEngine,
    pub(super) hydrated_revisions: FxHashMap<(u64, bool), HydratedProfileSig>,
    pub(super) token_seq: u64,
    pub(super) evaluates: BTreeMap<u32, Vec<HeroEvalEntry>>,
    pub(super) eval_seq: u32,
    pub(super) secondary_grants: Vec<SecondaryGatewayGrant>,
    pub(super) reconnect_tickets: HashMap<String, ReconnectTicketState>,
    pub(super) session_login_hashes: HashMap<String, String>,
}

pub(super) struct LoggedInRpcCtx<'a> {
    pub(super) req: &'a RpcRequest,
    pub(super) norm_world_method: &'a str,
    pub(super) req_is_tm: bool,
    pub(super) uid: u64,
    pub(super) has_tm_profile: bool,
    pub(super) chat_has_tm_prefix: bool,
    pub(super) is_tm_realm: bool,
    pub(super) is_tm_wire_or_realm: bool,
    pub(super) missing_player_err: &'a str,
    pub(super) now_ts: u64,
    pub(super) now_i64: i64,
}

struct WorldMapiPersistence(Weak<ServerWorld>);
fn persisted_to_player_account(acct: &PersistedAccount, now_ts: u64) -> Account {
    Account {
        pid: acct.pid.clone(),
        qid: acct.user_id.clone(),
        username: acct.username.clone(),
        auth_token: acct.auth_token.clone(),
        characters: BTreeMap::new(),
        created_at: u64::try_from(acct.created_at).unwrap_or(now_ts),
        last_login_at: u64::try_from(acct.last_login_time).unwrap_or(now_ts),
        banned_until: 0,
        ban_reason: None,
        password_salt: acct.password_salt.clone(),
        password_hash: acct.password_hash.clone(),
        is_guest: Some(acct.is_guest),
        device_id: acct.device_id.clone(),
        reg_plosgn: Some(acct.reg_plosgn),
        login_count: Some(acct.login_count),
    }
}

impl WorldMapiPersistence {
    fn sync_account(&self, acct: &PersistedAccount) -> Result<(), String> {
        let Some(world) = self.0.upgrade() else {
            return Ok(());
        };
        let now_ts = ServerWorld::now_unix_secs();
        let player_acc = persisted_to_player_account(acct, now_ts);
        let mut guard = world.inner.lock();
        guard
            .store
            .upsert_account_from_mapi(player_acc, now_ts)
            .map(|_| ())
            .map_err(|e| e.to_string())
    }
}

impl AccountPersistence for WorldMapiPersistence {
    fn on_account_created(&self, acct: &PersistedAccount) -> Result<(), String> {
        self.sync_account(acct)
    }

    fn on_account_login(&self, acct: &PersistedAccount) -> Result<(), String> {
        self.sync_account(acct)
    }

    fn account_exists_by_pid_or_username(&self, pid: &str, username: &str) -> bool {
        self.0.upgrade().is_some_and(|w| {
            let g = w.inner.lock();
            g.store.get_account(pid).is_some()
                || g.store.find_account_by_username_ci(username).is_some()
        })
    }
}

/// Shared dual-protocol server state bridged across the HTTP MAPI listener and TCP Game Server.
pub struct ServerWorld {
    config: DaemonConfig,
    mapi: Arc<MapiService>,
    data_store: GameDataStore,
    bxh_snapshot: ArcSwap<BxhSnapshot>,
    tx_encoder: ServerTxEncoder,
    bound_tcp_port: AtomicU16,
    peers: FastRwLock<FxHashMap<u64, Vec<Arc<PeerTx>>>>,
    db_flush: SqliteFlushHandle,
    inner: FastMutex<WorldInner>,
}

impl ServerWorld {
    pub fn open(config: DaemonConfig, mapi: Arc<MapiService>) -> Result<Arc<Self>, String> {
        let store = PlayerStore::open_turso_only(&config.data_dir, config.starter.clone())
            .map_err(|e| format!("failed to open PlayerStore at {:?}: {e}", config.data_dir))?;

        let data_store = if let Some(ref export_dir) = config.db_export_dir {
            GameDataStore::from_export_dir(export_dir)
                .map_err(|e| format!("failed to load exported DB dir {:?}: {e}", export_dir))?
        } else {
            GameDataStore::new_embedded()
        };

        let bxh_snapshot = if let Some(ref snap_path) = config.bxh_snapshot_path {
            BxhSnapshot::load_optional(snap_path).unwrap_or_else(|e| {
                eprintln!(
                    "[gserver] warning: ignoring BXH snapshot {:?}: {e}",
                    snap_path
                );
                BxhSnapshot::default()
            })
        } else {
            BxhSnapshot::default()
        };

        let mut gameplay = GameplayEngine::new(0x4F4D_4733_515F_564E);
        let boot_ts = SystemTime::now()
            .duration_since(UNIX_EPOCH)
            .map(|d| d.as_secs())
            .unwrap_or(1_796_000_000);
        // Seed & hydrate the full 77-event catalog directly from Turso `events_catalog` SQL table
        // (Turso-only: never writes redundant `events_db.json` or `events_db.tsv` files to disk).
        sync_events_catalog_from_turso(&store, &mut gameplay, boot_ts);
        // Load persisted event schedule from Turso `kv_state` if present; otherwise migrate any
        // legacy `events_db.json` once into Turso `gserver.db`.
        if let Ok(Some(saved_events_json)) = store.get_kv_json("events_schedule") {
            gameplay.events_db.apply_persisted_json(&saved_events_json);
        } else {
            let legacy_events = config.data_dir.join("events_db.json");
            if let Ok(legacy_txt) = std::fs::read_to_string(&legacy_events) {
                gameplay.events_db.apply_persisted_json(&legacy_txt);
            }
            let rendered = gameplay.events_db.to_persisted_json(boot_ts);
            let _ = store.set_kv_json("events_schedule", &rendered, boot_ts);
        }
        let snap_arena = bxh_snapshot.extract_arena_players();
        if !snap_arena.is_empty() {
            gameplay.arena.seed_competitors_with_htid(
                snap_arena
                    .into_iter()
                    .map(|p| (p.uid, p.uname, p.level, p.fight_force, p.position, p.htid))
                    .collect(),
            );
        }

        // Hydrate MapiService role summaries & GameplayEngine from persisted PlayerStore!
        let import_cg_from_profiles = store.cross_guild_state().is_none();
        let mut roles_by_pid: HashMap<String, Vec<RoleSummary>> = HashMap::new();
        for profile in Self::collect_all_persisted_profiles(&store) {
            gp_register_and_role(
                &profile,
                &data_store,
                &mut gameplay,
                &mut roles_by_pid,
                import_cg_from_profiles,
            );
        }
        if let Some(cg_json) = store.cross_guild_state() {
            gameplay
                .cross_guild
                .import_world_state(&player_json_to_dto(cg_json));
        }
        gameplay.cross_guild.sync_players(&mut gameplay.players);
        for (pid, roles) in roles_by_pid {
            mapi.set_roles_for_pid(pid, roles);
        }
        // Hydrate persisted MAPI credentials, guest device bindings, and pid/username uniqueness.
        for acc in store.accounts().values() {
            mapi.hydrate_account(PersistedAccount {
                user_id: acc.qid.clone(),
                pid: acc.pid.clone(),
                username: acc.username.clone(),
                password_salt: acc.password_salt.clone(),
                password_hash: acc.password_hash.clone(),
                is_guest: acc.is_guest.unwrap_or(false),
                device_id: acc.device_id.clone(),
                auth_token: acc.auth_token.clone(),
                created_at: acc.created_at as i64,
                last_login_time: acc.last_login_at as i64,
                login_count: acc.login_count.unwrap_or(1),
                reg_plosgn: acc.reg_plosgn.unwrap_or(2),
            });
        }

        let db_flush = store.flush_handle();
        let world = Arc::new(Self {
            config,
            mapi: Arc::clone(&mapi),
            data_store,
            bxh_snapshot: ArcSwap::from_pointee(bxh_snapshot),
            tx_encoder: ServerTxEncoder::new(),
            bound_tcp_port: AtomicU16::new(9001),
            peers: FastRwLock::new(FxHashMap::default()),
            db_flush,
            inner: FastMutex::new(WorldInner {
                store,
                gameplay,
                hydrated_revisions: FxHashMap::default(),
                token_seq: 1000,
                evaluates: BTreeMap::new(),
                eval_seq: 0,
                secondary_grants: Vec::new(),
                reconnect_tickets: HashMap::new(),
                session_login_hashes: HashMap::new(),
            }),
        });
        mapi.set_persistence(Arc::new(WorldMapiPersistence(Arc::downgrade(&world))));
        Ok(world)
    }

    fn collect_all_persisted_profiles(store: &PlayerStore) -> Vec<PlayerProfile> {
        store.all_players().cloned().collect()
    }

    pub fn config(&self) -> &DaemonConfig {
        &self.config
    }

    pub fn mapi(&self) -> &Arc<MapiService> {
        &self.mapi
    }

    pub fn data_store(&self) -> &GameDataStore {
        &self.data_store
    }

    /// Lock-free atomic read of the current BXH leaderboard snapshot (`ArcSwap`).
    pub fn bxh_snapshot(&self) -> arc_swap::Guard<Arc<BxhSnapshot>> {
        self.bxh_snapshot.load()
    }

    /// Synchronously flushes all pending async write-behind mutations to SQLite without
    /// acquiring `world.inner.lock()`.
    pub fn flush_persistence(&self) -> Result<(), String> {
        self.db_flush.flush_sync().map_err(|e| e.to_string())
    }

    /// Atomically publishes a refreshed BXH leaderboard snapshot without blocking RPC readers.
    pub fn reload_bxh_snapshot(&self, next: BxhSnapshot) {
        self.bxh_snapshot.store(Arc::new(next));
    }

    /// Atomically refreshes the lock-free Stage B static snapshot cache.
    pub fn refresh_stage_b_cache() {
        gserver_events::static_stage_b::refresh_stage_b_static_snapshot();
    }

    pub fn now_unix_secs() -> u64 {
        SystemTime::now()
            .duration_since(UNIX_EPOCH)
            .map(|d| d.as_secs())
            .unwrap_or(1_795_500_500)
    }

    pub fn online_player_count(&self) -> usize {
        self.peers.read().len()
    }

    /// Records the actual bound TCP port on both `ServerWorld` and `GameplayEngine` so
    /// `imperialcity.getImperialCityHost` / `getEnterInfo` never return stale hardcoded `9001`.
    pub fn set_tcp_port(&self, port: u16) {
        if port > 0 {
            self.bound_tcp_port.store(port, Ordering::Relaxed);
            self.inner.lock().gameplay.set_bound_tcp_port(port);
        }
    }

    pub fn tcp_port(&self) -> u16 {
        self.bound_tcp_port.load(Ordering::Relaxed)
    }

    /// Registers a live bounded TCP sender for `uid` (preserving dual sockets e.g. Main + RoyalCity).
    fn ok_reply(
        req: &RpcRequest,
        session: &ConnectionSession,
        ret: Value,
        now_i64: i64,
    ) -> HandledRpc {
        let mut env = S2cEnvelope::ok_response(&req.callback_name, ret).with_time(now_i64);
        if !session.session_token.is_empty() {
            env = env.with_token(session.session_token.clone());
        }
        HandledRpc {
            caller_envelopes: vec![env],
            peer_envelopes: Vec::new(),
        }
    }

    fn err_reply(req: &RpcRequest, code: &str, now_i64: i64) -> HandledRpc {
        HandledRpc {
            caller_envelopes: vec![
                S2cEnvelope::error_response(&req.callback_name, code).with_time(now_i64)
            ],
            peer_envelopes: Vec::new(),
        }
    }
}

pub(super) fn is_allowed_secondary_rpc(norm_method: &str) -> bool {
    norm_method.starts_with("imperialcity.")
        || norm_method.starts_with("town.")
        || norm_method.starts_with("barrage.")
        || norm_method.starts_with("crossGuildWar.")
        || norm_method.starts_with("crossGuildWarDev.")
        || norm_method.starts_with("crossCrazyWar.")
        || norm_method.starts_with("crossGuildCopy.")
        || norm_method.starts_with("fodderBattle.")
        || norm_method.starts_with("firstRide.")
        || norm_method.starts_with("guildWar.")
        || norm_method.starts_with("royalcity.")
        || norm_method.starts_with("formation.getOther")
        || norm_method.starts_with("chat.")
        || norm_method == "battle.getRecord"
}
