//! Thread-safe `ServerWorld` coordinating `MapiService` (HTTP SDK), `PlayerStore` (WAL + atomic JSON),
//! `GameplayEngine` (towns, chat/GM, gacha, shop, mail/rewards, PvE copy, arena), and live TCP peer pushes.

use std::collections::{BTreeMap, HashMap};
use std::io::{self, Write};
use std::net::TcpStream;
use std::sync::atomic::{AtomicU16, Ordering};
use std::sync::{Arc, Mutex, Weak};
use std::time::{SystemTime, UNIX_EPOCH};

use arc_swap::ArcSwap;
use bytes::{Bytes, BytesMut};
use parking_lot::{Mutex as FastMutex, RwLock as FastRwLock};

use gserver_data::GameDataStore;
use gserver_gameplay::engine::GameplayEngine;
use gserver_gameplay::festival_conf::OfficialEventRecord;
use gserver_gameplay::protocol::PushPacket;
use gserver_http::{AccountPersistence, MapiService, PersistedAccount, RoleSummary};
use gserver_player::{Account, EventCatalogRow, PlayerProfile, PlayerStore};
use gserver_protocol::{RpcRequest, S2cEnvelope, ServerTxEncoder, Value};

use crate::bxh_snapshot::BxhSnapshot;
use crate::config::DaemonConfig;
use crate::peer_tx::PeerTx;
use gserver_events::{normalize_player_method, try_handle_player_rpc};
use gserver_gameplay::state_sync::{dto_to_amf3, player_json_to_dto};

macro_rules! vmap {
    ($($k:expr => $v:expr),* $(,)?) => {
        gserver_protocol::Value::map([$(($k, crate::world::StageBVal::into_val($v))),*])
    };
}

trait StageBVal {
    fn into_val(self) -> Value;
}
impl StageBVal for Value {
    fn into_val(self) -> Value {
        self
    }
}
impl StageBVal for i32 {
    fn into_val(self) -> Value {
        Value::Int(self)
    }
}
impl StageBVal for bool {
    fn into_val(self) -> Value {
        Value::Bool(self)
    }
}
impl StageBVal for &str {
    fn into_val(self) -> Value {
        Value::String(self.to_string())
    }
}

mod auth_bootstrap;
mod gameplay_dispatch;
mod static_stage_b;
mod world_rpcs;

#[cfg(test)]
mod tests;

use self::auth_bootstrap::ReconnectTicketState;
use self::gameplay_dispatch::gp_register_and_role;
use self::world_rpcs::{HeroEvalEntry, SecondaryGatewayGrant};

/// Per-TCP-connection session state tracked across RPCs.
#[derive(Debug, Default, Clone)]
pub struct ConnectionSession {
    pub authenticated_pid: Option<String>,
    pub qid: String,
    pub group_id: String,
    pub logged_in_uid: Option<u64>,
    pub session_token: String,
    pub is_tm: bool,
    pub is_royal_city: bool,
    pub is_secondary_channel: bool,
}

/// Output envelopes produced by handling one client `RpcRequest`.
pub struct HandledRpc {
    /// Envelopes to send back to the calling TCP connection (response first, followed by caller pushes).
    pub caller_envelopes: Vec<S2cEnvelope>,
    /// Asynchronous `(target_uid, S2cEnvelope)` pushes to deliver to other connected peers.
    pub peer_envelopes: Vec<(u64, S2cEnvelope)>,
}

type HydratedProfileSig = (u64, u64, u64, u64, u64);

struct WorldInner {
    store: PlayerStore,
    gameplay: GameplayEngine,
    hydrated_revisions: HashMap<(u64, bool), HydratedProfileSig>,
    token_seq: u64,
    evaluates: BTreeMap<u32, Vec<HeroEvalEntry>>,
    eval_seq: u32,
    secondary_grants: Vec<SecondaryGatewayGrant>,
    reconnect_tickets: HashMap<String, ReconnectTicketState>,
    session_login_hashes: HashMap<String, String>,
}

struct LoggedInRpcCtx<'a> {
    req: &'a RpcRequest,
    norm_world_method: &'a str,
    req_is_tm: bool,
    uid: u64,
    has_tm_profile: bool,
    chat_has_tm_prefix: bool,
    is_tm_realm: bool,
    is_tm_wire_or_realm: bool,
    missing_player_err: &'a str,
    now_ts: u64,
    now_i64: i64,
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
    peers: FastRwLock<HashMap<u64, Vec<Arc<PeerTx>>>>,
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
        Self::sync_events_catalog_from_turso(&store, &mut gameplay, boot_ts);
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

        let world = Arc::new(Self {
            config,
            mapi: Arc::clone(&mapi),
            data_store,
            bxh_snapshot: ArcSwap::from_pointee(bxh_snapshot),
            tx_encoder: ServerTxEncoder::new(),
            bound_tcp_port: AtomicU16::new(9001),
            peers: FastRwLock::new(HashMap::new()),
            inner: FastMutex::new(WorldInner {
                store,
                gameplay,
                hydrated_revisions: HashMap::new(),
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

    fn sync_events_catalog_from_turso(
        store: &PlayerStore,
        gameplay: &mut GameplayEngine,
        now_ts: u64,
    ) {
        let seed_rows: Vec<EventCatalogRow> = gameplay
            .events_db
            .catalog()
            .values()
            .map(|rec| EventCatalogRow {
                event_key: rec.key.clone(),
                bucket: rec.bucket.clone(),
                duration_days: rec.duration_days,
                version: u64::from(rec.version),
                enabled: true,
                csv_data: rec.csv_data.clone(),
            })
            .collect();
        let _ = store.seed_events_catalog_if_empty(&seed_rows, now_ts);
        if let Ok(db_rows) = store.load_events_catalog() {
            let enabled_records: Vec<OfficialEventRecord> = db_rows
                .into_iter()
                .filter(|r| r.enabled)
                .map(|r| OfficialEventRecord {
                    key: r.event_key,
                    duration_days: r.duration_days,
                    bucket: r.bucket,
                    version: r.version as u32,
                    csv_data: r.csv_data,
                })
                .collect();
            if !enabled_records.is_empty() {
                gameplay
                    .events_db
                    .replace_catalog_from_records(enabled_records);
            }
        }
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

    /// Atomically publishes a refreshed BXH leaderboard snapshot without blocking RPC readers.
    pub fn reload_bxh_snapshot(&self, next: BxhSnapshot) {
        self.bxh_snapshot.store(Arc::new(next));
    }

    /// Atomically refreshes the lock-free Stage B static snapshot cache.
    pub fn refresh_stage_b_cache() {
        static_stage_b::refresh_stage_b_static_snapshot();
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
    pub fn bind_peer_stream(&self, uid: u64, writer: Arc<PeerTx>) {
        let mut peers = self.peers.write();
        let list = peers.entry(uid).or_default();
        if !list.iter().any(|existing| Arc::ptr_eq(existing, &writer)) {
            list.push(writer);
        }
    }

    fn detach_peer_writer(&self, uid: u64, writer: &Arc<PeerTx>) -> (bool, usize) {
        let mut peers = self.peers.write();
        let mut removed = false;
        let mut remaining = 0usize;
        if let Some(list) = peers.get_mut(&uid) {
            let before = list.len();
            list.retain(|cur| !Arc::ptr_eq(cur, writer));
            removed = list.len() != before;
            remaining = list.len();
            if list.is_empty() {
                peers.remove(&uid);
            }
        }
        (removed, remaining)
    }

    /// Removes a specific TCP sender from `peers[uid]` when a connection re-authenticates or
    /// leaves its previous `logged_in_uid`, leaving town cleanly if no sockets remain for `uid`.
    pub fn unbind_peer_stream(&self, uid: u64, writer: &Arc<PeerTx>) {
        let (removed, remaining) = self.detach_peer_writer(uid, writer);
        if !removed || remaining > 0 {
            return;
        }
        let now_ts = Self::now_unix_secs();
        let bcasts = {
            let mut guard = self.inner.lock();
            guard.gameplay.town.leave_town(uid, now_ts).1
        };
        let pending_bcasts: Vec<(Vec<Arc<PeerTx>>, PushPacket)> = {
            let peers = self.peers.read();
            bcasts
                .into_iter()
                .filter_map(|(target_uid, pkt)| {
                    peers
                        .get(&target_uid)
                        .filter(|s| !s.is_empty())
                        .map(|streams| (streams.clone(), pkt))
                })
                .collect()
        };
        self.deliver_push_packets(pending_bcasts);
    }

    /// Removes only the disconnected sender from `peers`, leaving other active sockets (such as
    /// the main socket when a `RoyalCity` secondary socket closes) connected cleanly.
    pub fn on_disconnect(&self, session: &ConnectionSession, writer: &Arc<PeerTx>) {
        if session.session_token.is_empty() && session.logged_in_uid.is_none() {
            return;
        }
        let peer_detached = session
            .logged_in_uid
            .map(|uid| (uid, self.detach_peer_writer(uid, writer)));
        let now_ts = Self::now_unix_secs();
        let bcasts = {
            let mut guard = self.inner.lock();
            if !session.session_token.is_empty() {
                if let Some(vh) = guard.session_login_hashes.remove(&session.session_token) {
                    if let Some(entry) = guard.reconnect_tickets.get_mut(&vh) {
                        entry.active_conns = entry.active_conns.saturating_sub(1);
                    }
                }
            }
            let Some((uid, (removed, remaining))) = peer_detached else {
                return;
            };
            if !removed {
                return;
            }
            let should_leave_town = remaining == 0
                || (session.is_royal_city && guard.gameplay.town.is_in_royal_city(uid));
            if !should_leave_town {
                return;
            }
            guard.gameplay.town.leave_town(uid, now_ts).1
        };
        let pending_bcasts: Vec<(Vec<Arc<PeerTx>>, PushPacket)> = {
            let peers = self.peers.read();
            bcasts
                .into_iter()
                .filter_map(|(target_uid, pkt)| {
                    peers
                        .get(&target_uid)
                        .filter(|s| !s.is_empty())
                        .map(|streams| (streams.clone(), pkt))
                })
                .collect()
        };
        self.deliver_push_packets(pending_bcasts);
    }

    /// Serializes an [`S2cEnvelope`] into AMF3 once and frames it into an 8-byte S2C wire packet.
    pub fn encode_framed_envelope(&self, env: &S2cEnvelope) -> Result<Vec<u8>, String> {
        let raw = env.to_amf3_bytes().map_err(|e| e.to_string())?;
        let compress = raw.len() >= self.config.compress_s2c_threshold;
        self.tx_encoder
            .encode_single(&raw, compress)
            .map_err(|e| e.to_string())
    }

    fn write_raw_frame_io(
        &self,
        stream_arc: &Arc<Mutex<TcpStream>>,
        bytes: &[u8],
    ) -> io::Result<()> {
        let mut guard = stream_arc
            .lock()
            .map_err(|_| io::Error::other("poisoned TCP stream mutex"))?;
        guard.write_all(bytes)?;
        guard.flush()
    }

    /// Writes pre-encoded 8-byte framed S2C bytes directly to a client socket.
    pub fn write_raw_frame(
        &self,
        stream_arc: &Arc<Mutex<TcpStream>>,
        bytes: &[u8],
    ) -> Result<(), String> {
        self.write_raw_frame_io(stream_arc, bytes)
            .map_err(|e| e.to_string())
    }

    /// Writes a single S2C 8-byte framed envelope to a client socket, auto-compressing large payloads.
    pub fn write_envelope(
        &self,
        stream_arc: &Arc<Mutex<TcpStream>>,
        env: &S2cEnvelope,
    ) -> io::Result<()> {
        let bytes = self
            .encode_framed_envelope(env)
            .map_err(|e| io::Error::new(io::ErrorKind::InvalidData, e))?;
        self.write_raw_frame_io(stream_arc, &bytes)
    }

    /// Encodes all caller S2C envelopes into a single contiguous buffer and flushes in one syscall.
    pub fn write_envelopes_coalesced(
        &self,
        stream_arc: &Arc<Mutex<TcpStream>>,
        envs: &[S2cEnvelope],
    ) -> io::Result<usize> {
        if envs.is_empty() {
            return Ok(0);
        }
        if envs.len() == 1 {
            self.write_envelope(stream_arc, &envs[0])?;
            return Ok(1);
        }
        let mut coalesced = Vec::with_capacity(envs.len() * 128);
        for env in envs {
            let frame = self
                .encode_framed_envelope(env)
                .map_err(|e| io::Error::new(io::ErrorKind::InvalidData, e))?;
            coalesced.extend_from_slice(&frame);
        }
        self.write_raw_frame_io(stream_arc, &coalesced)?;
        Ok(envs.len())
    }

    /// Encodes all caller S2C envelopes into a reusable `BytesMut` scratch buffer and freezes it
    /// into a contiguous `Bytes` slice for zero-copy handoff to [`PeerTx`].
    pub fn encode_envelopes_coalesced_into(
        &self,
        envs: &[S2cEnvelope],
        scratch: &mut BytesMut,
    ) -> io::Result<Bytes> {
        scratch.clear();
        for env in envs {
            let frame = self
                .encode_framed_envelope(env)
                .map_err(|e| io::Error::new(io::ErrorKind::InvalidData, e))?;
            scratch.extend_from_slice(&frame);
        }
        Ok(scratch.split().freeze())
    }

    fn evict_dead_peer_streams(&self, dead: &[Arc<PeerTx>]) {
        if dead.is_empty() {
            return;
        }
        let mut peers = self.peers.write();
        peers.retain(|_, list| {
            list.retain(|s| !dead.iter().any(|d| Arc::ptr_eq(s, d)));
            !list.is_empty()
        });
    }

    fn deliver_push_packets(&self, deliveries: Vec<(Vec<Arc<PeerTx>>, PushPacket)>) {
        if deliveries.is_empty() {
            return;
        }
        let envelopes = deliveries
            .into_iter()
            .map(|(streams, pkt)| {
                let env = S2cEnvelope::push(pkt.callback_name, dto_to_amf3(&pkt.ret, true))
                    .with_time(pkt.time as i64);
                (streams, env)
            })
            .collect();
        self.deliver_encoded_envelopes(envelopes);
    }

    fn deliver_encoded_envelopes(&self, deliveries: Vec<(Vec<Arc<PeerTx>>, S2cEnvelope)>) {
        let mut encoded_cache: Vec<(S2cEnvelope, Bytes)> = Vec::new();
        let mut dead_peers: Vec<Arc<PeerTx>> = Vec::new();
        for (peers, env) in deliveries {
            let payload: Bytes = if let Some((_, bytes)) = encoded_cache
                .iter()
                .find(|(cached_env, _)| *cached_env == env)
            {
                bytes.clone()
            } else {
                let Ok(raw) = self.encode_framed_envelope(&env) else {
                    continue;
                };
                let frozen = Bytes::from(raw);
                encoded_cache.push((env, frozen.clone()));
                frozen
            };
            for peer_tx in peers {
                if peer_tx.try_send(payload.clone()).is_err() {
                    dead_peers.push(peer_tx);
                }
            }
        }
        self.evict_dead_peer_streams(&dead_peers);
    }

    /// Delivers queued peer pushes across active TCP connections, encoding each distinct envelope once
    /// and enqueueing non-blockingly into each peer's bounded [`PeerTx`] without acquiring `self.inner`.
    pub fn broadcast_peer_pushes(&self, peer_envelopes: Vec<(u64, S2cEnvelope)>) {
        if peer_envelopes.is_empty() {
            return;
        }
        let deliveries: Vec<(Vec<Arc<PeerTx>>, S2cEnvelope)> = {
            let peers = self.peers.read();
            peer_envelopes
                .into_iter()
                .filter_map(|(target_uid, env)| {
                    peers
                        .get(&target_uid)
                        .filter(|s| !s.is_empty())
                        .map(|streams| (streams.clone(), env))
                })
                .collect()
        };
        self.deliver_encoded_envelopes(deliveries);
    }

    /// Routes any GServer (`vnsg2`) RPC request through auth, bootstrap, persistence, and gameplay.
    pub fn handle_rpc(&self, session: &mut ConnectionSession, req: &RpcRequest) -> HandledRpc {
        let now_ts = Self::now_unix_secs();
        let now_i64 = now_ts as i64;

        if matches!(req.method.as_str(), "ping" | "user.ping" | "tmUser.ping") {
            return HandledRpc {
                caller_envelopes: vec![S2cEnvelope::ping().with_time(now_i64)],
                peer_envelopes: Vec::new(),
            };
        }

        let (norm_world_method, req_is_tm) = normalize_player_method(&req.method);

        if norm_world_method == "user.login" {
            return self.handle_user_login(session, req, req_is_tm, now_ts, now_i64);
        }

        if Self::is_stage_a_rpc(&norm_world_method) {
            return self.handle_stage_a_rpc(
                session,
                req,
                &norm_world_method,
                req_is_tm,
                now_ts,
                now_i64,
            );
        }

        let mut guard = self.inner.lock();
        guard.store.set_tm_scope(false);

        let Some(uid) = session.logged_in_uid else {
            return Self::err_reply(req, "user_not_logged_in", now_i64);
        };
        if self.config.strict_session && req.token != session.session_token {
            return Self::err_reply(req, "invalid_session_token", now_i64);
        }
        if session.is_secondary_channel && !is_allowed_secondary_rpc(&norm_world_method) {
            return Self::err_reply(req, "secondary_channel_forbidden", now_i64);
        }

        if let Some(handled) = Self::apply_logged_in_session_lifecycle(
            session,
            req,
            &norm_world_method,
            req_is_tm,
            now_i64,
        ) {
            return handled;
        }

        let has_tm_profile = guard
            .store
            .get_main_player(uid)
            .is_some_and(|mp| mp.tm_profile.is_some());
        let chat_has_tm_prefix = norm_world_method.starts_with("chat.")
            && req.args.iter().any(|a| {
                a.as_str().is_some_and(|s| {
                    let trimmed = s.trim_start();
                    trimmed.starts_with("/tm ") || trimmed.starts_with("/TM ")
                })
            });
        let is_mainline_or_cross_server_rpc = matches!(
            req.method.as_str(),
            "tmTimeMachine.getInfo"
                | "timeMachine.getInfo"
                | "tmChat.sendCrossGuild"
                | "tmChat.getCrossGuildLastMsgs"
        ) || matches!(
            norm_world_method.as_str(),
            "timeMachine.getInfo" | "chat.sendCrossGuild" | "chat.getCrossGuildLastMsgs"
        ) || norm_world_method.starts_with("crossGuild.")
            || norm_world_method.starts_with("crossGuildTech.")
            || norm_world_method.starts_with("crossGuildWar.")
            || norm_world_method.starts_with("guild.")
            || norm_world_method.starts_with("guildTech.")
            || norm_world_method.starts_with("top.")
            || norm_world_method.starts_with("praise.")
            || norm_world_method.starts_with("heroLegend.")
            || norm_world_method.starts_with("heroLegendCopy.")
            || (!req_is_tm
                && (norm_world_method.starts_with("onlineFestival")
                    || norm_world_method == "pay.instantBuy"
                    || norm_world_method.starts_with("activity8Years.")
                    || norm_world_method.starts_with("activity9Years.")
                    || norm_world_method.starts_with("activitySecretEdict.")
                    || norm_world_method.starts_with("activityBattlePass.")
                    || norm_world_method.starts_with("activityDream.")
                    || norm_world_method.starts_with("activityDailyFundDraw.")
                    || norm_world_method.starts_with("activityHeroesTreasure.")
                    || norm_world_method.starts_with("activityPowerWheel.")
                    || norm_world_method.starts_with("activityFestival")
                    || norm_world_method.starts_with("activityTimeLimitGift.")
                    || norm_world_method.starts_with("activityWeekGift.")
                    || norm_world_method.starts_with("activityBack.")
                    || norm_world_method.starts_with("activityDoubleGift.")
                    || norm_world_method.starts_with("activitySevenDay")
                    || norm_world_method.starts_with("activityThirtyDay.")
                    || norm_world_method.starts_with("activityReturn")
                    || norm_world_method.starts_with("activitySign")
                    || norm_world_method.starts_with("activityHeroGift.")
                    || norm_world_method.starts_with("activityFirstGift.")
                    || norm_world_method.starts_with("activityGroupOn.")
                    || norm_world_method.starts_with("activityMonthFund.")
                    || norm_world_method.starts_with("activityWeekFund.")
                    || norm_world_method.starts_with("activityRecharge")
                    || norm_world_method.starts_with("activityConsume")
                    || norm_world_method.starts_with("activityTask.")
                    || norm_world_method.starts_with("activityActiveTaskShop.")
                    || norm_world_method.starts_with("activityDaily")
                    || norm_world_method.starts_with("activityQuarter.")
                    || norm_world_method.starts_with("activityWeekly.")
                    || norm_world_method.starts_with("activityMonthly.")
                    || norm_world_method.starts_with("activityBeauty.")
                    || norm_world_method.starts_with("activityStarPlayOpen.")
                    || norm_world_method.starts_with("activityStarPlaySignOpen.")
                    || norm_world_method.starts_with("activitySoulStoneRecruit.")
                    || norm_world_method.starts_with("activityTopAnimalRecruit.")
                    || norm_world_method.starts_with("activityFamousRaffle.")
                    || norm_world_method.starts_with("sign.")
                    || norm_world_method.starts_with("superSign.")
                    || norm_world_method.starts_with("monthCard.")
                    || norm_world_method.starts_with("weekGift.")
                    || norm_world_method.starts_with("growUp.")
                    || norm_world_method.starts_with("growthFund.")
                    || norm_world_method.starts_with("firstWeek.")
                    || norm_world_method.starts_with("loginGiveGold.")
                    || norm_world_method.starts_with("loginReward.")
                    || norm_world_method.starts_with("juBaoPen.")
                    || norm_world_method.starts_with("openCarnival")
                    || norm_world_method.starts_with("vipBenefit.")
                    || norm_world_method.starts_with("discount.")
                    || norm_world_method.starts_with("mergeDiscount.")));

        let explicit_tm_char_rpc = !is_mainline_or_cross_server_rpc
            && (req_is_tm
                || req.method.starts_with("timeMachine")
                || req.method.starts_with("traderShop.")
                || req.method.starts_with("ployGift."));
        let is_tm_realm = !is_mainline_or_cross_server_rpc
            && (session.is_tm || ((explicit_tm_char_rpc || chat_has_tm_prefix) && has_tm_profile));
        let is_tm_wire_or_realm = is_tm_realm || explicit_tm_char_rpc;
        guard.store.set_tm_scope(is_tm_realm);

        // Keep realm-specific gameplay combat snapshot hydrated before player_rpcs combat helpers run.
        if !guard.gameplay.players_map(is_tm_realm).contains_key(&uid) {
            let WorldInner {
                ref store,
                ref mut gameplay,
                ..
            } = *guard;
            gameplay_dispatch::ensure_player_loaded_in_gameplay(
                store,
                gameplay,
                &self.data_store,
                uid,
            );
        }
        if let Some(cur_prof) = guard.store.get_player(uid).cloned() {
            let cur_sig: HydratedProfileSig = (
                cur_prof.revision,
                cur_prof.currency(gserver_player::CurrencyType::Execution),
                cur_prof.currency(gserver_player::CurrencyType::Energy),
                cur_prof.currency(gserver_player::CurrencyType::Gold),
                cur_prof.currency(gserver_player::CurrencyType::Copper),
            );
            let needs_hydrate = guard.hydrated_revisions.get(&(uid, is_tm_realm)).copied()
                != Some(cur_sig)
                || !guard.gameplay.players_map(is_tm_realm).contains_key(&uid);
            if needs_hydrate {
                let mut gp_state =
                    gserver_gameplay::state_sync::profile_to_gameplay_state_with_store(
                        &cur_prof,
                        Some(&self.data_store),
                    );
                gp_state.is_tm = is_tm_realm;
                guard.gameplay.register_player(gp_state);
                guard.hydrated_revisions.insert((uid, is_tm_realm), cur_sig);
            }
        }

        // Check `PlayerStore`-backed progression, bag, hero, squad, arming, forge & extended RPCs
        let WorldInner {
            ref mut store,
            ref mut gameplay,
            ..
        } = *guard;
        if let Some(player_res) =
            try_handle_player_rpc(store, gameplay, &self.data_store, uid, req, now_ts)
        {
            if matches!(
                norm_world_method.as_str(),
                "formation.getOtherPositionInfo" | "formation.getOtherServerPositionInfo"
            ) {
                if let Err(ref code) = player_res {
                    if code == "target_player_not_found" {
                        if let Some(target_uid) = req.args.first().and_then(Value::as_i64) {
                            if target_uid > 0 {
                                let tuid = target_uid as u64;
                                if let Some(snap_form) =
                                    self.bxh_snapshot.load().get_other_formation(tuid)
                                {
                                    return Self::ok_reply(req, session, snap_form, now_i64);
                                }
                                // Pillar 3.1: Fallback for NPC Arena Guards (`ArenaGuard_1..15`, UIDs 1..=15)
                                if let Some(guard_dto) =
                                    gameplay.arena.build_other_formation_dto(tuid, is_tm_realm)
                                {
                                    return Self::ok_reply(
                                        req,
                                        session,
                                        dto_to_amf3(&guard_dto, true),
                                        now_i64,
                                    );
                                }
                            }
                        }
                    }
                }
            }
            return match player_res {
                Ok(mut ok) => {
                    if let Some((task_id, add_num)) = match norm_world_method.as_str() {
                        "forge.reinforceArm" | "forge.reinforce" => Some((4u32, 1u32)),
                        "forge.autoReinforceArm" => Some((4, 5)),
                        "forge.upgradeArm" | "forge.upgradeArmUpLevel" | "forge.upgrade" => {
                            Some((5, 1))
                        }
                        "forge.reinforceTreasure"
                        | "forge.upgradeTreasure"
                        | "forge.evolveTreasure" => Some((6, 1)),
                        "forge.oneKeyUpgradeTreasure" => Some((6, 3)),
                        "hero.heroLevelUp" | "hero.levelUp" | "hero.addExp" => Some((7, 1)),
                        "user.buyCopper" => {
                            let cnt = req
                                .args
                                .first()
                                .and_then(Value::as_i64)
                                .unwrap_or(1)
                                .clamp(1, 50) as u32;
                            Some((12, cnt))
                        }
                        "alchemy.alchemy" | "alchemy.buy" => Some((12, 1)),
                        "forge.exploreSoul"
                        | "exploreSoul.explore"
                        | "exploreSoul.quickExplore" => {
                            let n = if norm_world_method == "exploreSoul.quickExplore" {
                                5
                            } else {
                                req.args
                                    .first()
                                    .and_then(Value::as_i64)
                                    .unwrap_or(1)
                                    .clamp(1, 50) as u32
                            };
                            Some((21, n))
                        }
                        "mine.attack" | "worldMine.attack" | "mine.capture" | "mine.occupy" => {
                            Some((22, 1))
                        }
                        "passcity.pass" | "passcity.sweep" | "passcity.sweepByAssistant" => {
                            Some((23, 1))
                        }
                        "animalCopy.attack" | "animalCopy.pass" | "animalCopy.sweep" => {
                            Some((27, 1))
                        }
                        "friendEnergy.presentEnergy" => Some((28, 1)),
                        "friendEnergy.presentEnergyForList" => {
                            let n = req
                                .args
                                .first()
                                .and_then(|v| match v {
                                    Value::Array { dense, assoc } => {
                                        Some((dense.len() + assoc.len()).clamp(1, 50) as u32)
                                    }
                                    Value::Object(m) => Some(
                                        (m.dynamic_members.len() + m.sealed_members.len())
                                            .clamp(1, 50)
                                            as u32,
                                    ),
                                    _ => None,
                                })
                                .unwrap_or(1);
                            Some((28, n))
                        }
                        "friendEnergy.oneKeyReceiveAndPresent" => Some((28, 10)),
                        "forge.reinforcePet" | "pet.feed" | "pet.feedOneKey" => Some((32, 1)),
                        "soulGeneral.attack" => Some((35, 1)),
                        "pillCopy.pass" | "pillCopy.sweep" | "statueCopy.pass"
                        | "statueCopy.sweep" => Some((38, 1)),
                        "darkGoldCopy.pass" | "darkGoldCopy.sweep" => Some((40, 1)),
                        _ => None,
                    } {
                        let dt = if is_tm_realm {
                            &mut gameplay.tm_daily_task
                        } else {
                            &mut gameplay.daily_task
                        };
                        if let Some(tp) = dt.record_progress_push(uid, task_id, add_num) {
                            let cb = if is_tm_realm {
                                "tmDailytask.updateTask"
                            } else {
                                "dailytask.updateTask"
                            };
                            ok.caller_pushes.push(
                                S2cEnvelope::push(cb, dto_to_amf3(&tp.ret, true))
                                    .with_time(now_i64),
                            );
                            if let Some(exp) = dt.export_player_state(uid) {
                                let exp_json =
                                    gserver_gameplay::state_sync::dto_to_player_json(&exp);
                                let _ = store.mutate_player(uid, now_ts, |p| {
                                    p.raffle_state.insert("gp_daily_task".to_owned(), exp_json);
                                    Ok(())
                                });
                            }
                        }
                    }
                    if is_tm_realm {
                        for env in &mut ok.caller_pushes {
                            if let Some(ref mut cb) = env.callback_name {
                                match cb.as_str() {
                                    "user.updateUser" => *cb = "tmUser.updateUser".to_string(),
                                    "bag.update" => *cb = "tmBag.update".to_string(),
                                    "re.hero.new" => *cb = "re.tmHero.new".to_string(),
                                    "re.dress.addDress" => {
                                        *cb = "re.tmDress.addDress".to_string();
                                    }
                                    "re.dresshero.addDress" => {
                                        *cb = "re.tmDresshero.addDress".to_string();
                                    }
                                    "re.heroSkin.addSkin" => {
                                        *cb = "re.tmHeroSkin.addSkin".to_string();
                                    }
                                    "re.heroTitle.getNewHeroTitle" => {
                                        *cb = "re.tmHeroTitle.getNewHeroTitle".to_string();
                                    }
                                    _ => {}
                                }
                            }
                        }
                    }
                    let pending_roles = ok
                        .refresh_roles_pid
                        .as_deref()
                        .and_then(|pid| Self::collect_mapi_roles(store, pid));
                    drop(guard);
                    if let Some((r_pid, roles)) = pending_roles {
                        self.mapi.set_roles_for_pid(r_pid, roles);
                    }
                    let mut main_env =
                        S2cEnvelope::ok_response(&req.callback_name, ok.ret).with_time(now_i64);
                    if !session.session_token.is_empty() {
                        main_env = main_env.with_token(session.session_token.clone());
                    }
                    let caller_envelopes =
                        assemble_ordered_caller_envelopes(main_env, ok.caller_pushes);
                    HandledRpc {
                        caller_envelopes,
                        peer_envelopes: ok.peer_pushes,
                    }
                }
                Err(code) => {
                    let norm_err = if code == "player_error:tm_user_not_created"
                        || (is_tm_realm
                            && !has_tm_profile
                            && code == "player_missing"
                            && store.get_main_player(uid).is_some())
                    {
                        "tm_user_not_created"
                    } else {
                        code.as_str()
                    };
                    Self::err_reply(req, norm_err, now_i64)
                }
            };
        }

        let missing_player_err =
            if is_tm_realm && !has_tm_profile && guard.store.get_main_player(uid).is_some() {
                "tm_user_not_created"
            } else {
                "player_missing"
            };

        let ctx = LoggedInRpcCtx {
            req,
            norm_world_method: &norm_world_method,
            req_is_tm,
            uid,
            has_tm_profile,
            chat_has_tm_prefix,
            is_tm_realm,
            is_tm_wire_or_realm,
            missing_player_err,
            now_ts,
            now_i64,
        };

        if let Some(handled) = self.try_handle_logged_in_bootstrap_rpc(&mut guard, session, &ctx) {
            return handled;
        }

        if let Some(handled) = self.try_handle_world_rpc(&mut guard, session, &ctx) {
            return handled;
        }

        if let Some(ret_val) =
            static_stage_b::stage_b_static_reply(ctx.norm_world_method, now_ts, now_i64)
        {
            return Self::ok_reply(req, session, ret_val, now_i64);
        }

        self.dispatch_gameplay_rpc(guard, session, &ctx)
    }

    fn collect_mapi_roles(store: &PlayerStore, pid: &str) -> Option<(String, Vec<RoleSummary>)> {
        let acc = store.get_account(pid)?;
        let mut roles = Vec::new();
        for (gid, &uid) in &acc.characters {
            if let Some(p) = store.get_main_player(uid) {
                roles.push(RoleSummary {
                    uid: p.uid,
                    uname: p.uname.clone(),
                    level: p.level,
                    quality: 6,
                    groupid: gid.clone(),
                    groupname: format!("S161.Võ Xương ({gid})"),
                    maintainflag: 0,
                    vip: p.vip,
                });
            }
        }
        Some((pid.to_string(), roles))
    }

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

/// Orders S2C caller envelopes per **B-09** & **B-12**:
/// - Pre-response pushes (`re.[tm]Hero.new`, `[tm]Bag.update`, `sc.recruitment.addnum`, etc.) are sent **BEFORE** `main_env`
///   so `HerosData` & `BagData` have newly created `hid`s/`item_id`s populated before Lua `callback(ret.ret, args)` runs!
/// - Post-response pushes (`[tm]User.updateUser`) are sent **AFTER** `main_env` so `SpendManager` / callbacks never double-apply Gold/Copper!
fn assemble_ordered_caller_envelopes(
    main_env: S2cEnvelope,
    pushes: Vec<S2cEnvelope>,
) -> Vec<S2cEnvelope> {
    let mut out = Vec::with_capacity(1 + pushes.len());
    let mut post_pushes = Vec::new();
    for p in pushes {
        if matches!(
            p.callback_name.as_deref(),
            Some(
                "user.updateUser"
                    | "tmUser.updateUser"
                    | "dailyDiscount.normalUpdate"
                    | "tmDailyDiscount.normalUpdate"
                    | "dailyDiscount.preBuyUpdate"
                    | "tmDailyDiscount.preBuyUpdate"
                    | "activityDailyRecharge2.update"
                    | "tmActivityDailyRecharge2.update"
                    | "activityQuarter.update"
                    | "tmActivityQuarter.update"
                    | "re.monthCard.updateCardInfo"
                    | "tmRe.monthCard.updateCardInfo"
                    | "activityWeekly.update"
                    | "tmActivityWeekly.update"
                    | "activityMonthly.update"
                    | "tmActivityMonthly.update"
                    | "activityBeauty.update"
                    | "tmActivityBeauty.update"
                    | "activityActiveTaskShop.pushNormalPay"
                    | "tmActivityActiveTaskShop.pushNormalPay"
                    | "activity8Years.pushNormalPay"
                    | "tmActivity8Years.pushNormalPay"
                    | "activityBattlePass.pushNormalPay"
                    | "multipleFunds.buy"
                    | "tmMultipleFunds.buy"
                    | "voucher.recharge"
                    | "re.crossGuildWar.buyUpdate"
                    | "re.tmCrossGuildWar.buyUpdate"
                    | "timeMachine.pushNormalPay"
                    | "re.TMPloyGift.pushNormalPay"
                    | "activityForwardPurchase.updateForwardPurchase"
                    | "activityDoubleGift.pushNormalPay"
                    | "activityActiveCelebration.update"
                    | "re.crossGuildWar.buyGuildGift"
                    | "re.tmCrossGuildWar.buyGuildGift"
                    | "activitySoulStoneRecruit.pushNormalPay"
                    | "activityTopAnimalRecruit.pushNormalPay"
                    | "activityDailyFundDraw.pushNormalPay"
                    | "activityHunShiXiLianAct.pushNormalPay"
                    | "activityClanBattle.buy"
                    | "crossServerRobGrain.pushNormalPay"
                    | "tmCrossServerRobGrain.pushNormalPay"
                    | "CrossGuildClanBattleBoss.buy"
                    | "tmCrossGuildClanBattleBoss.buy"
                    | "activitySecretEdict.pushNormalPay"
                    | "activityDream.update"
                    | "activityCounsellorXiLian.pushNormalPay"
                    | "activityCounsellorXiLian.activityFundPay"
                    | "activity9Years.pushNormalPay"
                    | "re.activityAllServerGift.buyGift"
                    | "halidomCollection.pushNormalPay"
                    | "activityTopAnimalRecharge.update"
            )
        ) {
            post_pushes.push(p);
        } else {
            out.push(p);
        }
    }
    out.push(main_env);
    out.extend(post_pushes);
    out
}

fn is_allowed_secondary_rpc(norm_method: &str) -> bool {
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
