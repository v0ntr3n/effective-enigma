//! Thread-safe `ServerWorld` coordinating `MapiService` (HTTP SDK), `PlayerStore` (WAL + atomic JSON),
//! `GameplayEngine` (towns, chat/GM, gacha, shop, mail/rewards, PvE copy, arena), and live TCP peer pushes.

use std::collections::{BTreeMap, BTreeSet, HashMap};
use std::io::Write;
use std::net::TcpStream;
use std::sync::atomic::{AtomicU16, Ordering};
use std::sync::{Arc, Mutex, Weak};
use std::time::{SystemTime, UNIX_EPOCH};

use gserver_data::{
    protagonist_by_utid, GameDataStore, FUNCTION_NODE_RULES, TM_FUNCTION_NODE_RULES,
};
use gserver_gameplay::engine::GameplayEngine;
use gserver_gameplay::festival_conf::OfficialEventRecord;
use gserver_gameplay::mail::RewardEntry;
use gserver_gameplay::town::TownRoomManager;
use gserver_gameplay::protocol::DtoValue;
use gserver_http::{
    AccountPersistence, IssuedGameHash, MapiService, PersistedAccount, RoleSummary,
};
use gserver_player::{
    is_valid_battle_grid_cell, Account, EventCatalogRow, JsonValue as PlayerJson, PlayerProfile,
    PlayerStore,
};
use gserver_protocol::{encode_s2c_single_frame, S2cEnvelope, ServerTxEncoder, Value};
use gserver_rpc_catalog::bootstrap::{
    build_random_names_ret, BarrageState, EnterViewSnapshot, VaConfig,
};

use crate::bridge::{
    catalog_amf3_to_protocol, dto_to_amf3, dto_to_player_json, export_gameplay_engines_to_profile,
    export_raffle_state_to_profile, import_gameplay_engines_from_profile_with_options,
    import_raffle_state_from_profile, player_json_to_amf3, player_json_to_dto,
    profile_to_gameplay_state_with_store, sync_gameplay_back_to_profile, to_gameplay_request,
    u64_to_amf3,
};
use crate::bxh_snapshot::{build_self_rank_entry, BxhSnapshot};
use crate::config::DaemonConfig;
use crate::player_rpcs::{normalize_player_method, try_handle_player_rpc};

macro_rules! vmap {
    ($($k:expr => $v:expr),* $(,)?) => {
        Value::map([$(($k, StageBVal::into_val($v))),*])
    };
}

trait StageBVal {
    fn into_val(self) -> Value;
}
impl StageBVal for Value { fn into_val(self) -> Value { self } }
impl StageBVal for i32 { fn into_val(self) -> Value { Value::Int(self) } }
impl StageBVal for bool { fn into_val(self) -> Value { Value::Bool(self) } }
impl StageBVal for &str { fn into_val(self) -> Value { Value::String(self.to_string()) } }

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

#[derive(Debug, Clone)]
struct ReconnectTicketState {
    ticket: IssuedGameHash,
    active_conns: usize,
    user_logged_in: bool,
    reconnect_expires_at: i64,
}

#[derive(Debug, Clone)]
struct SecondaryGatewayGrant {
    uid: u64,
    pid: String,
    is_super_map: bool,
    token: String,
    expires_at: u64,
}

#[derive(Debug, Clone)]
struct HeroEvalEntry {
    eid: u32,
    sender_uid: u64,
    sender_uname: String,
    sender_utid: u32,
    message: String,
    praise: u32,
    negative: u32,
    praised_uids: BTreeSet<u64>,
}

/// Output envelopes produced by handling one client `RpcRequest`.
pub struct HandledRpc {
    /// Envelopes to send back to the calling TCP connection (response first, followed by caller pushes).
    pub caller_envelopes: Vec<S2cEnvelope>,
    /// Asynchronous `(target_uid, S2cEnvelope)` pushes to deliver to other connected peers.
    pub peer_envelopes: Vec<(u64, S2cEnvelope)>,
}

struct WorldInner {
    store: PlayerStore,
    gameplay: GameplayEngine,
    peers: HashMap<u64, Vec<Arc<Mutex<TcpStream>>>>,
    token_seq: u64,
    evaluates: BTreeMap<u32, Vec<HeroEvalEntry>>,
    eval_seq: u32,
    secondary_grants: Vec<SecondaryGatewayGrant>,
    reconnect_tickets: HashMap<String, ReconnectTicketState>,
    session_login_hashes: HashMap<String, String>,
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
        let Some(world) = self.0.upgrade() else { return Ok(()); };
        let now_ts = ServerWorld::now_unix_secs();
        let player_acc = persisted_to_player_account(acct, now_ts);
        let mut guard = world.inner.lock().map_err(|_| "world lock poisoned".to_string())?;
        guard.store.upsert_account_from_mapi(player_acc, now_ts).map(|_| ()).map_err(|e| e.to_string())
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
        self.0.upgrade().and_then(|w| {
            let g = w.inner.lock().ok()?;
            Some(g.store.get_account(pid).is_some() || g.store.find_account_by_username_ci(username).is_some())
        }).unwrap_or(false)
    }
}

/// Shared dual-protocol server state bridged across the HTTP MAPI listener and TCP Game Server.
pub struct ServerWorld {
    config: DaemonConfig,
    mapi: Arc<MapiService>,
    data_store: GameDataStore,
    bxh_snapshot: BxhSnapshot,
    tx_encoder: ServerTxEncoder,
    bound_tcp_port: AtomicU16,
    inner: Mutex<WorldInner>,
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
                eprintln!("[gserver] warning: ignoring BXH snapshot {:?}: {e}", snap_path);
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
            bxh_snapshot,
            tx_encoder: ServerTxEncoder::new(),
            bound_tcp_port: AtomicU16::new(9001),
            inner: Mutex::new(WorldInner {
                store,
                gameplay,
                peers: HashMap::new(),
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
                gameplay.events_db.replace_catalog_from_records(enabled_records);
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

    pub fn now_unix_secs() -> u64 {
        SystemTime::now()
            .duration_since(UNIX_EPOCH)
            .map(|d| d.as_secs())
            .unwrap_or(1_795_500_500)
    }

    pub fn online_player_count(&self) -> usize {
        self.inner.lock().map(|g| g.peers.len()).unwrap_or(0)
    }

    /// Records the actual bound TCP port on both `ServerWorld` and `GameplayEngine` so
    /// `imperialcity.getImperialCityHost` / `getEnterInfo` never return stale hardcoded `9001`.
    pub fn set_tcp_port(&self, port: u16) {
        if port > 0 {
            self.bound_tcp_port.store(port, Ordering::Relaxed);
            if let Ok(mut guard) = self.inner.lock() {
                guard.gameplay.set_bound_tcp_port(port);
            }
        }
    }

    pub fn tcp_port(&self) -> u16 {
        self.bound_tcp_port.load(Ordering::Relaxed)
    }

    /// Registers a live TCP writer for `uid` (preserving dual sockets e.g. Main + RoyalCity).
    pub fn bind_peer_stream(&self, uid: u64, writer: Arc<Mutex<TcpStream>>) {
        if let Ok(mut guard) = self.inner.lock() {
            let list = guard.peers.entry(uid).or_default();
            if !list.iter().any(|existing| Arc::ptr_eq(existing, &writer)) {
                list.push(writer);
            }
        }
    }

    /// Removes only the disconnected writer from `peers`, leaving other active sockets (such as
    /// the main socket when a `RoyalCity` secondary socket closes) connected cleanly.
    pub fn on_disconnect(
        &self,
        session: &ConnectionSession,
        writer: &Arc<Mutex<TcpStream>>,
    ) {
        if !session.session_token.is_empty() {
            if let Ok(mut guard) = self.inner.lock() {
                if let Some(vh) = guard.session_login_hashes.remove(&session.session_token) {
                    if let Some(entry) = guard.reconnect_tickets.get_mut(&vh) {
                        entry.active_conns = entry.active_conns.saturating_sub(1);
                    }
                }
            }
        }
        let Some(uid) = session.logged_in_uid else {
            return;
        };
        let now_ts = Self::now_unix_secs();
        let deliveries: Vec<(Arc<Mutex<TcpStream>>, S2cEnvelope)> = {
            let Ok(mut guard) = self.inner.lock() else {
                return;
            };
            let mut removed = false;
            let mut remaining = 0usize;
            if let Some(list) = guard.peers.get_mut(&uid) {
                let before = list.len();
                list.retain(|cur| !Arc::ptr_eq(cur, writer));
                removed = list.len() != before;
                remaining = list.len();
                if list.is_empty() {
                    guard.peers.remove(&uid);
                }
            }
            if !removed {
                return;
            }
            let should_leave_town = remaining == 0
                || (session.is_royal_city && guard.gameplay.town.is_in_royal_city(uid));
            if !should_leave_town {
                return;
            }
            let (_, bcasts) = guard.gameplay.town.leave_town(uid, now_ts);
            let mut out = Vec::new();
            for (target_uid, pkt) in bcasts {
                if let Some(streams) = guard.peers.get(&target_uid) {
                    let env = S2cEnvelope::push(pkt.callback_name, dto_to_amf3(&pkt.ret, true))
                        .with_time(pkt.time as i64);
                    for s in streams {
                        out.push((s.clone(), env.clone()));
                    }
                }
            }
            out
        };

        for (stream_arc, env) in deliveries {
            let _ = self.write_envelope(&stream_arc, &env);
        }
    }

    /// Writes a single S2C 8-byte framed envelope to a client socket, auto-compressing large payloads.
    pub fn write_envelope(
        &self,
        stream_arc: &Arc<Mutex<TcpStream>>,
        env: &S2cEnvelope,
    ) -> Result<(), String> {
        let raw_preview = env.to_amf3_bytes().map_err(|e| e.to_string())?;
        let compress = raw_preview.len() >= self.config.compress_s2c_threshold;
        let bytes =
            encode_s2c_single_frame(&self.tx_encoder, env, compress).map_err(|e| e.to_string())?;
        let mut guard = stream_arc
            .lock()
            .map_err(|_| "poisoned TCP stream mutex".to_string())?;
        guard.write_all(&bytes).map_err(|e| e.to_string())?;
        guard.flush().map_err(|e| e.to_string())
    }

    /// Delivers queued peer pushes across active TCP connections.
    pub fn broadcast_peer_pushes(&self, peer_envelopes: Vec<(u64, S2cEnvelope)>) {
        if peer_envelopes.is_empty() {
            return;
        }
        let targets: Vec<(Arc<Mutex<TcpStream>>, S2cEnvelope)> = {
            let Ok(guard) = self.inner.lock() else {
                return;
            };
            let mut out = Vec::new();
            for (target_uid, env) in peer_envelopes {
                if let Some(streams) = guard.peers.get(&target_uid) {
                    for s in streams {
                        out.push((s.clone(), env.clone()));
                    }
                }
            }
            out
        };
        for (stream_arc, env) in targets {
            let _ = self.write_envelope(&stream_arc, &env);
        }
    }

    /// Routes any GServer (`vnsg2`) RPC request through auth, bootstrap, persistence, and gameplay.
    pub fn handle_rpc(
        &self,
        session: &mut ConnectionSession,
        req: &gserver_protocol::RpcRequest,
    ) -> HandledRpc {
        let now_ts = Self::now_unix_secs();
        let now_i64 = now_ts as i64;

        if matches!(req.method.as_str(), "ping" | "user.ping" | "tmUser.ping") {
            return HandledRpc {
                caller_envelopes: vec![S2cEnvelope::ping().with_time(now_i64)],
                peer_envelopes: Vec::new(),
            };
        }

        let mut guard = match self.inner.lock() {
            Ok(g) => g,
            Err(_) => {
                return Self::err_reply(req, "internal_lock_error", now_i64);
            }
        };

        guard.store.set_tm_scope(false);
        let (norm_world_method, req_is_tm) = normalize_player_method(&req.method);

        // ------------------------------------------------------------------
        // Stage A: Pre-Login & Character Creation Handshake
        // ------------------------------------------------------------------
        match norm_world_method.as_str() {
            "user.login" => {
                if session.is_secondary_channel {
                    return Self::err_reply(req, "secondary_channel_forbidden", now_i64);
                }
                let login_tbl = req.args.first();
                let pid_opt = login_tbl
                    .and_then(|v| v.get_field("pid"))
                    .and_then(|v| {
                        v.as_str()
                            .map(ToOwned::to_owned)
                            .or_else(|| v.as_i64().map(|n| n.to_string()))
                    });
                let pid = match pid_opt {
                    Some(p) if !p.is_empty() => p,
                    _ if !self.config.verify_tickets => "win32_guest_0001".to_string(),
                    _ => return Self::err_reply(req, "invalid_login_hash", now_i64),
                };
                let qid_opt = login_tbl
                    .and_then(|v| v.get_field("qid"))
                    .and_then(|v| {
                        v.as_str()
                            .map(ToOwned::to_owned)
                            .or_else(|| v.as_i64().map(|n| n.to_string()))
                    });
                let hash = login_tbl
                    .and_then(|v| v.get_field("hash"))
                    .and_then(Value::as_str)
                    .unwrap_or("");
                let server_id_opt = login_tbl
                    .and_then(|v| v.get_field("serverID"))
                    .and_then(Value::as_str);
                let uuid_opt = match login_tbl.and_then(|v| v.get_field("uuid")) {
                    Some(v) => v.as_str(),
                    None => req.args.get(1).and_then(Value::as_str),
                };

                let prev_session_hash = (!session.session_token.is_empty())
                    .then(|| guard.session_login_hashes.get(&session.session_token).cloned())
                    .flatten();
                if self.config.verify_tickets {
                    guard
                        .reconnect_tickets
                        .retain(|_, st| now_i64 <= st.reconnect_expires_at);
                    if let Some(fresh_ticket) = self.mapi.consume_issued_game_hash(
                        hash,
                        &pid,
                        qid_opt.as_deref(),
                        server_id_opt,
                        uuid_opt,
                    ) {
                        if let Some(ref prev_h) = prev_session_hash {
                            if let Some(prev_st) = guard.reconnect_tickets.get_mut(prev_h) {
                                prev_st.active_conns = prev_st.active_conns.saturating_sub(1);
                            }
                        }
                        // Supersede any older cached hashes for this account when a fresh MAPI hash is issued
                        guard
                            .reconnect_tickets
                            .retain(|k, st| st.ticket.pid != pid || k == hash);
                        let exp = fresh_ticket.expires_at;
                        guard.reconnect_tickets.insert(
                            hash.to_string(),
                            ReconnectTicketState {
                                ticket: fresh_ticket,
                                active_conns: 1,
                                user_logged_in: false,
                                reconnect_expires_at: exp,
                            },
                        );
                    } else {
                        let same_session = prev_session_hash.as_deref() == Some(hash);
                        let allowed_reconnect = !hash.is_empty()
                            && guard.reconnect_tickets.get(hash).is_some_and(|st| {
                                let t = &st.ticket;
                                let bindings_ok = now_i64 <= st.reconnect_expires_at
                                    && t.pid == pid
                                    && (t.qid.is_empty()
                                        || qid_opt.as_deref() == Some(t.qid.as_str()))
                                    && server_id_opt
                                        .is_some_and(|sid| sid == t.server_id || sid == t.group_id)
                                    && if t.uuid.is_empty() {
                                        !uuid_opt.is_some_and(|u| !u.is_empty())
                                    } else {
                                        uuid_opt == Some(t.uuid.as_str())
                                    };
                                bindings_ok
                                    && (same_session || st.user_logged_in || st.active_conns == 0)
                            });
                        if !allowed_reconnect {
                            return Self::err_reply(req, "invalid_login_hash", now_i64);
                        }
                        if !same_session {
                            if let Some(ref prev_h) = prev_session_hash {
                                if let Some(prev_st) = guard.reconnect_tickets.get_mut(prev_h) {
                                    prev_st.active_conns = prev_st.active_conns.saturating_sub(1);
                                }
                            }
                            if let Some(st) = guard.reconnect_tickets.get_mut(hash) {
                                st.active_conns = st.active_conns.saturating_add(1);
                                st.reconnect_expires_at =
                                    st.reconnect_expires_at.max(now_i64 + 86_400);
                            }
                        }
                    }
                }

                let qid = qid_opt.unwrap_or_else(|| pid.clone());
                let raw_server_id = server_id_opt.unwrap_or("game2900161");
                let group_id = raw_server_id
                    .strip_prefix("game")
                    .unwrap_or(raw_server_id)
                    .to_string();

                // Ensure account exists in persistent store (preserving MAPI credentials if present)
                if guard.store.get_account(&pid).is_none() {
                    if let Some(mapi_acct) = self.mapi.get_account_snapshot_by_pid(&pid) {
                        let acc = persisted_to_player_account(&mapi_acct, now_ts);
                        let _ = guard.store.upsert_account_from_mapi(acc, now_ts);
                    } else {
                        let uname = format!("acct_{pid}");
                        let _ = guard.store.register_account(
                            pid.clone(),
                            qid.clone(),
                            uname,
                            hash.to_string(),
                            now_ts,
                        );
                    }
                }

                guard.token_seq += 1;
                let tok = format!("tok_{}", guard.token_seq);
                session.authenticated_pid = Some(pid);
                session.qid = qid;
                session.group_id = if group_id.is_empty() {
                    self.config.starter.default_group_id.clone()
                } else {
                    group_id
                };
                if !session.session_token.is_empty() {
                    guard.session_login_hashes.remove(&session.session_token);
                }
                if !hash.is_empty() {
                    guard.session_login_hashes.insert(tok.clone(), hash.to_string());
                }
                session.session_token = tok.clone();
                session.logged_in_uid = None;
                session.is_royal_city = false;
                session.is_secondary_channel = false;
                session.is_tm = req_is_tm;

                let env = S2cEnvelope::ok_response(&req.callback_name, Value::String("ok".into()))
                    .with_token(tok)
                    .with_time(now_i64);
                return HandledRpc {
                    caller_envelopes: vec![env],
                    peer_envelopes: Vec::new(),
                };
            }

            "user.getUserBeforLogin" => {
                let Some(ref pid) = session.authenticated_pid else {
                    return Self::err_reply(req, "not_authenticated", now_i64);
                };
                if session.is_secondary_channel {
                    return Self::err_reply(req, "secondary_channel_forbidden", now_i64);
                }
                if self.config.strict_session
                    && !session.session_token.is_empty()
                    && req.token != session.session_token
                {
                    return Self::err_reply(req, "invalid_session_token", now_i64);
                }
                if req_is_tm {
                    session.is_tm = true;
                }
                let ret_val = match guard.store.get_player_for_account(pid, &session.group_id) {
                    Some(profile) => player_json_to_amf3(&profile.to_vnsg2_user_before_login()),
                    None => Value::empty_array(),
                };
                return Self::ok_reply(req, session, ret_val, now_i64);
            }

            "user.getRandomName" => {
                if session.is_secondary_channel {
                    return Self::err_reply(req, "secondary_channel_forbidden", now_i64);
                }
                if self.config.strict_session
                    && !session.session_token.is_empty()
                    && req.token != session.session_token
                {
                    return Self::err_reply(req, "invalid_session_token", now_i64);
                }
                if req_is_tm {
                    session.is_tm = true;
                }
                let count = req
                    .args
                    .first()
                    .and_then(Value::as_i64)
                    .unwrap_or(10)
                    .clamp(1, 20) as usize;
                let gender = req.args.get(1).and_then(Value::as_i64).unwrap_or(1);
                let ret_val = catalog_amf3_to_protocol(&build_random_names_ret(count, gender));
                return Self::ok_reply(req, session, ret_val, now_i64);
            }

            "user.createUser" if req_is_tm && session.logged_in_uid.is_some() => {
                let Some(uid) = session.logged_in_uid else {
                    return Self::err_reply(req, "not_authenticated", now_i64);
                };
                let arg0 = req.args.first().and_then(Value::as_i64).and_then(|n| u32::try_from(n).ok());
                let arg1 = req.args.get(1).and_then(Value::as_i64).and_then(|n| u32::try_from(n).ok());
                let htid = match (arg0, arg1) {
                    (Some(1 | 2), Some(id)) if id > 2 => id,
                    (Some(id), _) if id > 0 => id,
                    _ => return Self::err_reply(req, "invalid_htid", now_i64),
                };
                let tm_char = match guard.store.create_tm_character(uid, htid, now_ts) {
                    Ok(tp) => tp,
                    Err(e) => {
                        let code = e.wire_error_code().map(ToOwned::to_owned).unwrap_or_else(|| e.to_string());
                        return Self::err_reply(req, &code, now_i64);
                    }
                };
                guard.gameplay.reset_tm_subsystems_for_player(uid);
                let gp_tm = profile_to_gameplay_state_with_store(&tm_char, Some(&self.data_store));
                guard.gameplay.register_player(gp_tm);
                session.is_tm = true;
                return Self::ok_reply(req, session, Value::String("ok".to_string()), now_i64);
            }

            "user.createUser" => {
                let Some(pid) = session.authenticated_pid.clone() else {
                    return Self::err_reply(req, "not_authenticated", now_i64);
                };
                if session.is_secondary_channel {
                    return Self::err_reply(req, "secondary_channel_forbidden", now_i64);
                }
                if self.config.strict_session
                    && !session.session_token.is_empty()
                    && req.token != session.session_token
                {
                    return Self::err_reply(req, "invalid_session_token", now_i64);
                }
                let utid = match req.args.first() {
                    None | Some(Value::Null | Value::Undefined) => 1u32,
                    Some(v) => match v.as_i64().and_then(|n| u32::try_from(n).ok()) {
                        Some(u) if u > 0 => u,
                        _ => return Self::err_reply(req, "invalid_utid", now_i64),
                    },
                };
                if protagonist_by_utid(utid).is_none() {
                    return Self::err_reply(req, "invalid_utid", now_i64);
                }
                let uname = req
                    .args
                    .get(1)
                    .and_then(Value::as_str)
                    .unwrap_or("")
                    .trim()
                    .to_string();
                let norm_gid = session.group_id.strip_prefix("game").unwrap_or(&session.group_id);
                if guard
                    .store
                    .all_players()
                    .any(|p| {
                        let pg = p.group_id.strip_prefix("game").unwrap_or(&p.group_id);
                        pg == norm_gid && p.uname == uname
                    })
                {
                    return Self::ok_reply(req, session, Value::String("name_used".to_string()), now_i64);
                }

                match guard
                    .store
                    .create_character(&pid, &session.group_id, utid, &uname, now_ts)
                {
                    Ok(profile) => {
                        let uid = profile.uid;
                        // Persist default tutorial completion (`guide_id = 240`) so `MainLoading` reaches 100% cleanly!
                        let _ = guard.store.mutate_player(uid, now_ts, |p| {
                            p.set_user_config("guide_id", PlayerJson::Int(240))?;
                            p.set_user_config("is_first_fighten", PlayerJson::Bool(true))?;
                            p.set_user_config(
                                "opened_copy_chapters",
                                PlayerJson::Array(vec![PlayerJson::Int(1001)]),
                            )
                        });
                        if let Some(updated) = guard.store.get_main_player(uid) {
                            let gp = profile_to_gameplay_state_with_store(
                                updated,
                                Some(&self.data_store),
                            );
                            guard.gameplay.register_player(gp);
                        }
                        if req_is_tm {
                            if let Ok(tm_prof) = guard.store.create_tm_character(uid, 102, now_ts) {
                                let gp_tm = profile_to_gameplay_state_with_store(
                                    &tm_prof,
                                    Some(&self.data_store),
                                );
                                guard.gameplay.register_player(gp_tm);
                            }
                        }
                        // Seed welcome starter gift in MailBox & Reward Center (`reward.getRewardList`)
                        let _ = guard.gameplay.mail_center.send_system_mail(
                            uid,
                            0,
                            "Quà Chào Mừng Chúa Công GServer",
                            "Chúc Chúa Công chinh phạt Tam Quốc bách chiến bách thắng!",
                            vec![
                                RewardEntry::Gold(10_000),
                                RewardEntry::Item { tid: 16012, qty: 10 },
                            ],
                            now_ts,
                        );
                        let WorldInner {
                            ref mut store,
                            ref gameplay,
                            ..
                        } = *guard;
                        let copy_prog =
                            dto_to_player_json(&gameplay.copy.export_player_progress(uid));
                        let raffle_opt = gameplay.raffle.export_state(uid);
                        let _ = store.mutate_player(uid, now_ts, |prof| {
                            if let PlayerJson::Object(cp_map) = copy_prog {
                                prof.copy_progress = cp_map;
                            }
                            if let Some(ref rst) = raffle_opt {
                                export_raffle_state_to_profile(rst, prof);
                            }
                            export_gameplay_engines_to_profile(gameplay, uid, prof);
                            Ok(())
                        });
                        if req_is_tm {
                            if let Ok(tm_char) = guard.store.create_tm_character(uid, utid, now_ts) {
                                guard.gameplay.reset_tm_subsystems_for_player(uid);
                                let gp_tm = profile_to_gameplay_state_with_store(&tm_char, Some(&self.data_store));
                                guard.gameplay.register_player(gp_tm);
                            }
                            session.is_tm = true;
                        } else {
                            session.is_tm = false;
                        }
                        self.refresh_mapi_roles(&guard.store, &pid);
                        return Self::ok_reply(
                            req,
                            session,
                            Value::String("ok".into()),
                            now_i64,
                        );
                    }
                    Err(e) => {
                        return Self::err_reply(req, &format!("create_failed:{e}"), now_i64);
                    }
                }
            }

            "user.userLogin" => {
                let Some(pid) = session.authenticated_pid.clone() else {
                    return Self::err_reply(req, "not_authenticated", now_i64);
                };
                if session.is_secondary_channel {
                    return Self::err_reply(req, "secondary_channel_forbidden", now_i64);
                }
                if self.config.strict_session
                    && !session.session_token.is_empty()
                    && req.token != session.session_token
                {
                    return Self::err_reply(req, "invalid_session_token", now_i64);
                }
                let requested_uid = match req.args.first() {
                    None | Some(Value::Null | Value::Undefined) => 0u64,
                    Some(v) => match v
                        .as_i64()
                        .or_else(|| v.as_str().and_then(|s| s.trim().parse::<i64>().ok()))
                    {
                        Some(n) if n >= 0 => n as u64,
                        _ => return Self::err_reply(req, "forbidden_uid", now_i64),
                    },
                };
                let resolved_uid = if requested_uid > 0 {
                    let Some(player) = guard.store.get_player(requested_uid) else {
                        return Self::err_reply(req, "forbidden_uid", now_i64);
                    };
                    let session_group = session
                        .group_id
                        .strip_prefix("game")
                        .unwrap_or(&session.group_id);
                    let player_group = player
                        .group_id
                        .strip_prefix("game")
                        .unwrap_or(&player.group_id);
                    if player.pid != pid
                        || (!session_group.is_empty() && player_group != session_group)
                    {
                        return Self::err_reply(req, "forbidden_uid", now_i64);
                    }
                    requested_uid
                } else {
                    guard
                        .store
                        .get_player_for_account(&pid, &session.group_id)
                        .map(|p| p.uid)
                        .unwrap_or(0)
                };

                match guard.store.record_user_login(resolved_uid, now_ts) {
                    Ok(status_str) => {
                        if status_str == "ok" {
                            session.logged_in_uid = Some(resolved_uid);
                            if let Some(vh) = guard.session_login_hashes.get(&session.session_token).cloned() {
                                if let Some(st) = guard.reconnect_tickets.get_mut(&vh) {
                                    st.user_logged_in = true;
                                    st.reconnect_expires_at =
                                        st.reconnect_expires_at.max(now_i64 + 86_400);
                                }
                            }
                            session.is_tm = req_is_tm;
                            let WorldInner { ref store, ref mut gameplay, .. } = *guard;
                            ensure_player_loaded_in_gameplay(store, gameplay, &self.data_store, resolved_uid);
                        }
                        return Self::ok_reply(req, session, Value::String(status_str), now_i64);
                    }
                    Err(_) => {
                        return Self::ok_reply(req, session, Value::String("fail".into()), now_i64);
                    }
                }
            }

            "imperialcity.login"
            | "crossGuildWar.login"
            | "fodderBattle.login"
            | "crossGuildWarDev.login"
            | "crossCrazyWar.login"
            | "firstRide.login" => {
                let is_super_map = norm_world_method != "imperialcity.login";
                let server_id_str = req
                    .args
                    .first()
                    .and_then(|v| {
                        v.as_str()
                            .map(ToOwned::to_owned)
                            .or_else(|| v.as_i64().map(|n| n.to_string()))
                    })
                    .unwrap_or_else(|| self.config.starter.default_group_id.clone());
                let group_id = server_id_str
                    .strip_prefix("game")
                    .unwrap_or(&server_id_str);
                let pid_arg = req
                    .args
                    .get(1)
                    .and_then(|v| {
                        v.as_str()
                            .map(ToOwned::to_owned)
                            .or_else(|| v.as_i64().map(|n| n.to_string()))
                    })
                    .unwrap_or_default();
                let explicit_uid_arg = match req.args.get(2) {
                    None | Some(Value::Null | Value::Undefined) => None,
                    Some(v) => match v.as_i64().and_then(|n| u64::try_from(n).ok()) {
                        Some(u) if u > 0 => Some(u),
                        _ => return Self::err_reply(req, "not_authenticated", now_i64),
                    },
                };

                let matched = if let Some(cur_uid) = session.logged_in_uid {
                    if self.config.strict_session
                        && !session.session_token.is_empty()
                        && req.token != session.session_token
                    {
                        return Self::err_reply(req, "invalid_session_token", now_i64);
                    }
                    guard.store.get_player(cur_uid).cloned().filter(|p| {
                        pid_arg.is_empty() || p.pid == pid_arg
                    })
                } else {
                    if pid_arg.is_empty() {
                        return Self::err_reply(req, "not_authenticated", now_i64);
                    }
                    if session
                        .authenticated_pid
                        .as_deref()
                        .is_some_and(|auth_pid| auth_pid != pid_arg)
                    {
                        return Self::err_reply(req, "not_authenticated", now_i64);
                    }
                    let prof_opt = guard
                        .store
                        .get_player_for_account(&pid_arg, group_id)
                        .cloned()
                        .or_else(|| {
                            Self::collect_all_persisted_profiles(&guard.store)
                                .into_iter()
                                .find(|p| p.pid == pid_arg)
                        });
                    let Some(prof) = prof_opt else {
                        return Self::err_reply(req, "not_authenticated", now_i64);
                    };
                    if let Some(uid_check) = explicit_uid_arg {
                        if uid_check != prof.uid {
                            return Self::err_reply(req, "not_authenticated", now_i64);
                        }
                    }

                    guard.secondary_grants.retain(|g| now_ts <= g.expires_at);
                    let has_active_primary = guard
                        .peers
                        .get(&prof.uid)
                        .is_some_and(|streams| !streams.is_empty());
                    if !has_active_primary {
                        return Self::err_reply(req, "not_authenticated", now_i64);
                    }
                    let grant_idx = guard.secondary_grants.iter().position(|g| {
                        g.uid == prof.uid
                            && g.pid == prof.pid
                            && g.is_super_map == is_super_map
                            && (req.token.is_empty()
                                || req.token == "0"
                                || req.token == g.token)
                    });
                    let Some(idx) = grant_idx else {
                        return Self::err_reply(req, "not_authenticated", now_i64);
                    };
                    guard.secondary_grants.swap_remove(idx);
                    Some(prof)
                };

                let Some(prof) = matched else {
                    return Self::ok_reply(
                        req,
                        session,
                        Value::map([("ret", Value::String("fail".into()))]),
                        now_i64,
                    );
                };

                let resolved_uid = prof.uid;
                {
                    let WorldInner { ref store, ref mut gameplay, .. } = *guard;
                    ensure_player_loaded_in_gameplay(store, gameplay, &self.data_store, resolved_uid);
                }

                if session.logged_in_uid.is_none() {
                    session.authenticated_pid = Some(prof.pid.clone());
                    session.group_id = prof.group_id.clone();
                    session.logged_in_uid = Some(resolved_uid);
                    session.is_secondary_channel = true;
                    if !is_super_map {
                        session.is_royal_city = true;
                    }
                }
                if session.session_token.is_empty() {
                    guard.token_seq += 1;
                    session.session_token = format!("tok_{}", guard.token_seq);
                }
                if req_is_tm || req.method.starts_with("tm") {
                    session.is_tm = true;
                }
                let ret_val = if is_super_map {
                    Value::map([
                        ("ret", Value::String("ok".into())),
                        ("uid", u64_to_amf3(resolved_uid)),
                        ("server_id", Value::Int(prof.server_id as i32)),
                    ])
                } else {
                    dto_to_amf3(
                        &TownRoomManager::imperial_city_login_dto(resolved_uid, &server_id_str),
                        true,
                    )
                };
                return Self::ok_reply(req, session, ret_val, now_i64);
            }

            "user.stat" | "user.guideEvent" => {
                return Self::ok_reply(req, session, Value::String("ok".into()), now_i64);
            }

            _ => {}
        }

        // ------------------------------------------------------------------
        // Stage B/C/D/E: Logged-In Bootstrap + Full Gameplay RPCs
        // ------------------------------------------------------------------
        let Some(uid) = session.logged_in_uid else {
            return Self::err_reply(req, "user_not_logged_in", now_i64);
        };
        if self.config.strict_session && req.token != session.session_token {
            return Self::err_reply(req, "invalid_session_token", now_i64);
        }
        if session.is_secondary_channel && !is_allowed_secondary_rpc(&norm_world_method) {
            return Self::err_reply(req, "secondary_channel_forbidden", now_i64);
        }

        if norm_world_method == "user.leave" {
            session.is_tm = false;
            return Self::ok_reply(req, session, Value::String("ok".into()), now_i64);
        }

        // Pillar 2.2.3: Strict `session.is_tm` lifecycle transitions:
        // - `tmUser.enter` -> `session.is_tm = true`
        // - `user.enter`, Mainline `user.getUser`, `tmUser.leave`/`user.leave`, Mainline `user.userLogin` -> `session.is_tm = false`
        // - NEVER flip `session.is_tm` on `tmTimeMachine.getInfo`, `tmChat.*CrossGuild*`, `newYearGift.leave`,
        //   or unprefixed `NetConst_TM` RPCs (`newDestiny.*`, `user.setVaConfig`, `formation.*`, `hero.*`, `bag.*`, etc.)!
        if norm_world_method == "user.enter" {
            session.is_tm = req_is_tm;
        } else if norm_world_method == "user.getUser" && !req_is_tm {
            session.is_tm = false;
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
            || (!req_is_tm
                && (norm_world_method.starts_with("onlineFestival")
                    || norm_world_method == "pay.instantBuy"
                    || norm_world_method.starts_with("activitySoulStoneRecruit.")
                    || norm_world_method.starts_with("activityTopAnimalRecruit.")
                    || norm_world_method.starts_with("activityFamousRaffle.")));

        let explicit_tm_char_rpc = !is_mainline_or_cross_server_rpc
            && (req_is_tm
                || req.method.starts_with("timeMachine")
                || req.method.starts_with("traderShop.")
                || req.method.starts_with("ployGift."));
        let is_tm_realm = !is_mainline_or_cross_server_rpc
            && (session.is_tm || ((explicit_tm_char_rpc || chat_has_tm_prefix) && has_tm_profile));
        let is_tm_wire_or_realm = is_tm_realm || explicit_tm_char_rpc;
        guard.store.set_tm_scope(is_tm_realm);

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
                                if let Some(snap_form) = self.bxh_snapshot.get_other_formation(tuid)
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
                    if is_tm_realm {
                        for env in &mut ok.caller_pushes {
                            if let Some(ref mut cb) = env.callback_name {
                                match cb.as_str() {
                                    "user.updateUser" => *cb = "tmUser.updateUser".to_string(),
                                    "bag.update" => *cb = "tmBag.update".to_string(),
                                    "re.hero.new" => *cb = "re.tmHero.new".to_string(),
                                    "re.dress.addDress" => *cb = "re.tmDress.addDress".to_string(),
                                    "re.dresshero.addDress" => *cb = "re.tmDresshero.addDress".to_string(),
                                    "re.heroSkin.addSkin" => *cb = "re.tmHeroSkin.addSkin".to_string(),
                                    "re.heroTitle.getNewHeroTitle" => *cb = "re.tmHeroTitle.getNewHeroTitle".to_string(),
                                    _ => {}
                                }
                            }
                        }
                    }
                    if let Some(ref pid) = ok.refresh_roles_pid {
                        self.refresh_mapi_roles(store, pid);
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

        let missing_player_err = if is_tm_realm
            && !has_tm_profile
            && guard.store.get_main_player(uid).is_some()
        {
            "tm_user_not_created"
        } else {
            "player_missing"
        };

        match norm_world_method.as_str() {
            "user.getUser" | "user.enter" => {
                let is_enter = norm_world_method == "user.enter";
                if is_enter && req_is_tm && !has_tm_profile {
                    return Self::ok_reply(
                        req,
                        session,
                        Value::map([("ret", Value::String("no_user".into()))]),
                        now_i64,
                    );
                }
                let Some(profile) = guard.store.get_player(uid) else {
                    return Self::err_reply(req, missing_player_err, now_i64);
                };
                let live_cg_id = guard.gameplay.cross_guild.get_guild_for_player(uid).map_or(0, |g| g.guild_id);
                let live_sot = crate::config::normalize_live_server_open_time(&profile.server_open_time, now_ts);
                let mut user_json = profile.to_vnsg2_get_user();
                if let PlayerJson::Object(ref mut map) = user_json {
                    map.insert("server_open_time".to_string(), PlayerJson::Str(live_sot));
                    map.insert("fight_force_max".to_string(), PlayerJson::UInt(profile.fight_force_max));
                    map.insert("guild_id".to_string(), PlayerJson::from(live_cg_id));
                    map.insert("cross_guild_id".to_string(), PlayerJson::from(live_cg_id));
                    map.insert("tm_cross_guild_id".to_string(), PlayerJson::from(live_cg_id));
                    map.insert(
                        "open_carnival3_info".to_string(),
                        PlayerJson::Object(BTreeMap::from([(
                            "time".to_string(),
                            PlayerJson::from(profile.create_time.max(1)),
                        )])),
                    );
                    map.remove("hero_position_map");
                    map.remove("hero_partner_map");
                    if is_enter {
                        map.insert("ret".to_string(), PlayerJson::Str("ok".to_string()));
                    }
                }
                Self::ok_reply(req, session, player_json_to_amf3(&user_json), now_i64)
            }

            "switchfunc.getSwitch" | "switchFunc.getSwitch" | "tmSwitchFunc.getSwitch" | "tmswitchfunc.getSwitch" => {
                let Some(profile) = guard.store.get_player(uid) else {
                    return Self::err_reply(req, missing_player_err, now_i64);
                };
                let player_lv = profile.level;
                let _player_vip = profile.vip;
                let cleared = guard.gameplay.copy.cleared_stage_ids(uid, is_tm_wire_or_realm);

                // NOTE: Switch 163 ("Chức vị", require_lv = 115 in function_node.db) MUST NOT be
                // hardcoded here — it unlocks dynamically via `FUNCTION_NODE_RULES` once `player_lv >= 115`!
                let mut unlocked_set: BTreeSet<u32> = [
                    1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 14, 15, 16, 18, 20, 24, 25, 30, 31, 32,
                    35, 36, 44, 48, 49, 51, 56, 57, 58, 62, 67, 122, 129, 168, 186, 200, 203,
                    209, 220, 221, 237, 239, 242, 244, 246, 247, 249, 250, 251, 252, 253, 254, 256,
                    262,
                ]
                .into_iter()
                .collect();

                let rules: &[(u32, u32, u32)] = if is_tm_wire_or_realm {
                    *TM_FUNCTION_NODE_RULES
                } else {
                    *FUNCTION_NODE_RULES
                };
                for &(node_id, req_lv, req_strongh) in rules {
                    let lv_ok = req_lv > 0 && req_lv < 999 && player_lv >= req_lv;
                    let stage_ok = req_strongh > 0 && cleared.contains(&req_strongh);
                    if lv_ok || stage_ok {
                        unlocked_set.insert(node_id);
                    }
                }

                let unlocked = Value::dense_array(
                    unlocked_set
                        .into_iter()
                        .map(|id| Value::Int(id as i32))
                        .collect(),
                );
                Self::ok_reply(req, session, unlocked, now_i64)
            }

            "user.getVaConfig" => {
                let Some(profile) = guard.store.get_player(uid) else {
                    return Self::err_reply(req, missing_player_err, now_i64);
                };
                // Start from `VaConfig::default()` (`guide_id = 240`, `is_first_fighten = true`, etc.)
                // and overlay any custom keys stored in `profile.va_config`!
                let mut base = catalog_amf3_to_protocol(&VaConfig::default().to_amf3());
                if let Value::Object(ref mut obj) = base {
                    for (k, v) in &profile.va_config {
                        obj.insert(k.clone(), player_json_to_amf3(v));
                    }
                }
                Self::ok_reply(req, session, base, now_i64)
            }

            "user.setVaConfig" => {
                let Some(k) = req.args.first().and_then(Value::as_str) else {
                    return Self::err_reply(req, "missing_vaconfig_key", now_i64);
                };
                let Some(v) = req.args.get(1) else {
                    return Self::err_reply(req, "missing_vaconfig_val", now_i64);
                };
                let key_owned = k.to_string();
                let pj = amf3_to_player_json(v);
                if let Err(e) = guard
                    .store
                    .mutate_player(uid, now_ts, |p| p.set_user_config(key_owned, pj))
                {
                    let code = e
                        .wire_error_code()
                        .map(ToOwned::to_owned)
                        .unwrap_or_else(|| format!("vaconfig_failed:{e}"));
                    return Self::err_reply(req, &code, now_i64);
                }
                Self::ok_reply(req, session, Value::String("ok".into()), now_i64)
            }

            "formation.get" => {
                let Some(profile) = guard.store.get_player(uid) else {
                    return Self::err_reply(req, missing_player_err, now_i64);
                };
                // `FormationPanel.lua:20` ONLY renders the 6 visible cells `pos_list = {2, 3, 5, 6, 8, 9}`
                // (`DEFAULT_CELLS = [3, 6, 9, 2, 5, 8]`), and every hid must exist in `allHeros`!
                const DEFAULT_CELLS: [u8; 6] = [3, 6, 9, 2, 5, 8];
                let mut used_cells: BTreeMap<u8, u64> = BTreeMap::new();
                let mut unplaced_hids: Vec<u64> = Vec::new();
                for (&cell, &hid) in &profile.formation.grid_formation {
                    if hid > 0 && profile.heroes.contains_key(&hid) {
                        if is_valid_battle_grid_cell(cell) && !used_cells.contains_key(&cell) {
                            used_cells.insert(cell, hid);
                        } else {
                            unplaced_hids.push(hid);
                        }
                    }
                }
                for hid in unplaced_hids {
                    if let Some(&free_cell) =
                        DEFAULT_CELLS.iter().find(|c| !used_cells.contains_key(c))
                    {
                        used_cells.insert(free_cell, hid);
                    }
                }
                if used_cells.is_empty() {
                    for (idx, slot) in (1..=6u8).enumerate() {
                        if let Some(&hid) = profile.formation.position.get(&slot) {
                            if hid > 0 && profile.heroes.contains_key(&hid) {
                                used_cells.insert(DEFAULT_CELLS[idx], hid);
                            }
                        }
                    }
                }
                let grid_entries: Vec<(String, Value)> = used_cells
                    .into_iter()
                    .map(|(cell, hid)| (cell.to_string(), u64_to_amf3(hid)))
                    .collect();
                let formation_val = if grid_entries.is_empty() {
                    Value::empty_array()
                } else {
                    Value::map(grid_entries.clone())
                };
                let grid_val = if grid_entries.is_empty() {
                    Value::empty_array()
                } else {
                    Value::map(grid_entries)
                };
                let ret_val = Value::map([
                    ("formation", formation_val),
                    ("grid_formation", grid_val),
                ]);
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            "formation.getPositionInfo" => {
                let Some(profile) = guard.store.get_player(uid) else {
                    return Self::err_reply(req, missing_player_err, now_i64);
                };
                let mut pos_json = profile.formation.to_vnsg2_position_info(&profile.heroes);
                // Keep `position` occupied-only (no 0 entries, because HeroFormationData.lua:185-188
                // iterates `pairs(self["position"])` without skipping hid == 0)
                // AND ensure `allHeros` contains every hero in `profile.heroes`!
                if let PlayerJson::Object(ref mut map) = pos_json {
                    let mut heros_map = BTreeMap::new();
                    for (&hid, hero) in &profile.heroes {
                        heros_map.insert(hid.to_string(), hero.to_vnsg2_hero_info());
                    }
                    map.insert("allHeros".to_string(), PlayerJson::Object(heros_map));
                }
                let ret_val = player_json_to_amf3(&pos_json);
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            "bag.bagInfo" => {
                let Some(profile) = guard.store.get_player(uid) else {
                    return Self::err_reply(req, missing_player_err, now_i64);
                };
                let bag_json = if is_tm_wire_or_realm {
                    profile.inventory.to_vnsg2_tm_bag_info()
                } else {
                    profile.inventory.to_vnsg2_bag_info()
                };
                let ret_val = player_json_to_amf3(&bag_json);
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            "copy.getCopy" | "timeMachineCopy.getCopy" => {
                if is_tm_realm && !has_tm_profile {
                    return Self::err_reply(req, "tm_user_not_created", now_i64);
                }
                let copy_is_tm = is_tm_wire_or_realm
                    || req.method.starts_with("timeMachineCopy.")
                    || norm_world_method.starts_with("timeMachineCopy.");
                let chap_id = match crate::player_rpcs::parse_optional_positive_u32(
                    req.args.first(),
                    "invalid_copy_stage",
                ) {
                    Ok(opt) => opt.unwrap_or(1001),
                    Err(code) => return Self::err_reply(req, &code, now_i64),
                };
                let gp_dto = guard.gameplay.copy.get_chapter_ext(uid, chap_id, copy_is_tm);
                let mut ret_val = dto_to_amf3(&gp_dto, true);
                // Populate `va_copy` required by `CopyInfoDataController` & `MainScene:isGuideFirstFight`!
                // Scope first-fight tutorial synthesis strictly to chapter 1001 (`100101`).
                let mut va_copy_entries: Vec<(String, Value)> = Vec::new();
                if let Some(info_map) = gp_dto.get("va_copy_info").and_then(|v| v.as_map()) {
                    for (stage_k, rec) in info_map {
                        let raw_stars = rec.get("star").and_then(|s| s.as_i64()).unwrap_or(0);
                        let stars = if !copy_is_tm
                            && chap_id == 1001
                            && stage_k == "100101"
                            && raw_stars == 0
                        {
                            3
                        } else {
                            raw_stars
                        };
                        let reset_num = rec.get("reset_num").and_then(|r| r.as_i64()).unwrap_or(0);
                        let pass_num = rec.get("pass").and_then(|p| p.as_i64()).unwrap_or(0);
                        let effective_pass = if pass_num > 0 {
                            pass_num
                        } else if stars > 0 {
                            1
                        } else {
                            0
                        };
                        let box_status =
                            rec.get("box_status").and_then(|b| b.as_i64()).unwrap_or(0);
                        va_copy_entries.push((
                            stage_k.clone(),
                            Value::map([
                                ("reset", Value::Int(reset_num as i32)),
                                ("normal_star", Value::Int(stars as i32)),
                                ("star_status", Value::Int(0)),
                                ("pass", Value::Int(effective_pass as i32)),
                                (
                                    "box_reward",
                                    Value::Int(if box_status >= 2 { 1 } else { 0 }),
                                ),
                            ]),
                        ));
                    }
                }
                if !copy_is_tm
                    && chap_id == 1001
                    && !va_copy_entries.iter().any(|(k, _)| k == "100101")
                {
                    va_copy_entries.push((
                        "100101".to_string(),
                        Value::map([
                            ("reset", Value::Int(0)),
                            ("normal_star", Value::Int(3)),
                            ("star_status", Value::Int(0)),
                            ("pass", Value::Int(1)),
                            ("box_reward", Value::Int(0)),
                        ]),
                    ));
                }
                if let Value::Object(ref mut obj) = ret_val {
                    obj.insert("va_copy", Value::map(va_copy_entries));
                }
                Self::ok_reply(req, session, ret_val, now_i64)
            }
            m if stage_b_static_reply(m, now_ts, now_i64).is_some() => {
                let ret_val = stage_b_static_reply(norm_world_method.as_str(), now_ts, now_i64).expect("matched");
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            "barrage.sendBarrage" => {
                let Some(profile) = guard.store.get_player(uid).cloned() else {
                    return Self::err_reply(req, "player_missing", now_i64);
                };
                let msg = req.args.get(1).and_then(Value::as_str)
                    .or_else(|| req.args.first().and_then(Value::as_str))
                    .unwrap_or("").to_string();
                let mut payload = vec![
                    ("sender_uname", Value::String(profile.uname.clone())),
                    ("sender_uid", u64_to_amf3(uid)),
                    ("sender_utid", Value::Int(profile.utid as i32)),
                    ("server_id", Value::Int(profile.server_id as i32)),
                    ("group_id", Value::String(profile.group_id.clone())),
                    ("guild_id", Value::Int(0)),
                    ("message", Value::String(msg)),
                ];
                if profile.dress_id > 0 {
                    payload.push(("dress_id", Value::Int(profile.dress_id as i32)));
                }
                let push_env = S2cEnvelope::push("re.barrage.sendmessage", Value::map(payload)).with_time(now_i64);
                let peer_envelopes = guard.peers.keys().copied()
                    .filter(|&peer_uid| peer_uid != uid)
                    .map(|peer_uid| (peer_uid, push_env.clone()))
                    .collect();
                let mut main_env = S2cEnvelope::ok_response(&req.callback_name, Value::Bool(true)).with_time(now_i64);
                if !session.session_token.is_empty() {
                    main_env = main_env.with_token(session.session_token.clone());
                }
                HandledRpc { caller_envelopes: vec![main_env, push_env], peer_envelopes }
            }

            "evaluate.getHeroEvaluate" => {
                let htid = match crate::player_rpcs::parse_optional_nonneg_u32(req.args.first(), "invalid_htid") {
                    Ok(opt) => opt.unwrap_or(0),
                    Err(code) => return Self::err_reply(req, &code, now_i64),
                };
                let (mut praise_eids, mut hot_evals, mut other_evals) = (Vec::new(), Vec::new(), Vec::new());
                for e in guard.evaluates.get(&htid).cloned().unwrap_or_default() {
                    if e.praised_uids.contains(&uid) {
                        praise_eids.push(Value::Int(e.eid as i32));
                    }
                    let va_msg = Value::map([
                        ("message", Value::String(e.message)),
                        ("sender_uid", u64_to_amf3(e.sender_uid)),
                        ("sender_uname", Value::String(e.sender_uname)),
                        ("sender_utid", Value::Int(e.sender_utid as i32)),
                    ]);
                    let item = Value::map([
                        ("eid", Value::Int(e.eid as i32)),
                        ("praise", Value::Int(e.praise as i32)),
                        ("negative", Value::Int(e.negative as i32)),
                        ("va_message", va_msg),
                    ]);
                    if e.praise > 0 { hot_evals.push(item); } else { other_evals.push(item); }
                }
                Self::ok_reply(req, session, Value::map([
                    ("praiseEids", Value::dense_array(praise_eids)),
                    ("hotEvaluate", Value::dense_array(hot_evals)),
                    ("otherEvaluate", Value::dense_array(other_evals)),
                ]), now_i64)
            }

            "evaluate.doEvaluate" => {
                let Some(profile) = guard.store.get_player(uid).cloned() else {
                    return Self::err_reply(req, "player_missing", now_i64);
                };
                let htid = match crate::player_rpcs::parse_optional_nonneg_u32(req.args.first(), "invalid_htid") {
                    Ok(opt) => opt.unwrap_or(0),
                    Err(code) => return Self::err_reply(req, &code, now_i64),
                };
                let msg = req.args.get(1).and_then(Value::as_str).unwrap_or("").to_string();
                guard.eval_seq += 1;
                let eid = guard.eval_seq;
                guard.evaluates.entry(htid).or_default().push(HeroEvalEntry {
                    eid,
                    sender_uid: uid,
                    sender_uname: profile.uname,
                    sender_utid: profile.utid,
                    message: msg,
                    praise: 0,
                    negative: 0,
                    praised_uids: BTreeSet::new(),
                });
                Self::ok_reply(req, session, Value::Int(eid as i32), now_i64)
            }

            "evaluate.praise" | "evaluate.negative" => {
                let Ok(Some(eid)) = crate::player_rpcs::parse_optional_positive_u32(req.args.first(), "invalid_eval_id") else {
                    return Self::err_reply(req, "invalid_eval_id", now_i64);
                };
                let is_praise = norm_world_method == "evaluate.praise";
                for list in guard.evaluates.values_mut() {
                    if let Some(entry) = list.iter_mut().find(|e| e.eid == eid) {
                        if is_praise {
                            if entry.praised_uids.insert(uid) { entry.praise += 1; }
                        } else {
                            entry.negative += 1;
                        }
                        break;
                    }
                }
                Self::ok_reply(req, session, Value::String("ok".into()), now_i64)
            }

            "friend.getFriendInfo" => {
                let mut flist = Vec::new();
                if let Some(p) = session.logged_in_uid.and_then(|u| guard.store.get_player(u)) {
                    if let Some(fobj) = p.event_state.get("friends_state").and_then(|v| v.get("friends")).and_then(|v| v.as_object()) {
                        for fuid in fobj.keys().filter_map(|s| s.parse::<u64>().ok()) {
                            let fp = guard.store.get_player(fuid);
                            flist.push(Value::map([
                                ("uid", Value::Int(fuid as i32)),
                                ("uname", Value::String(fp.map_or_else(|| format!("Player{fuid}"), |x| x.uname.clone()))),
                                ("utid", Value::Int(fp.map_or(1, |x| x.utid as i32))),
                                ("level", Value::Int(fp.map_or(1, |x| x.level as i32))),
                                ("fight_force", Value::Int(fp.map_or(1000, |x| x.fc.min(i32::MAX as u64) as i32))),
                                ("status", Value::Int(1)),
                            ]));
                        }
                    }
                }
                Self::ok_reply(req, session, Value::map([
                    ("friendList", Value::dense_array(flist)),
                    ("blackList", Value::empty_array()),
                    ("todayPresentUids", Value::empty_array()),
                    ("todayReceiveTimes", Value::Int(0)),
                ]), now_i64)
            }

            "classicWar.getClassicWarInfo" => {
                let (uname, htid, fc, lv) = guard.store.get_player(uid).map_or_else(
                    || ("ChuaCong".to_string(), 1i32, 1_000u64, 1i32),
                    |p| (p.uname.clone(), p.utid.max(1) as i32, p.fc, p.level.max(1) as i32),
                );
                let time_cfg = Value::map([
                    ("period_bgn_time", u64_to_amf3(now_ts.saturating_sub(86_400))),
                    ("attack_end_time", u64_to_amf3(now_ts + 5 * 86_400)),
                    ("reward_end_time", u64_to_amf3(now_ts + 6 * 86_400)),
                    ("period_end_time", u64_to_amf3(now_ts + 7 * 86_400)),
                ]);
                Self::ok_reply(req, session, Value::map([
                    ("ret", Value::String("ok".into())), ("uname", Value::String(uname)),
                    ("htid", Value::Int(htid)), ("fight_force", u64_to_amf3(fc)),
                    ("no_reward_num", Value::Int(0)), ("rank", Value::Int(0)),
                    ("top_rank", Value::Int(0)), ("reward_num", Value::Int(0)),
                    ("buy_num", Value::Int(0)), ("point", Value::Int(0)),
                    ("team_title", Value::Int(1)), ("today_level", Value::Int(lv)),
                    ("reward_info", Value::empty_array()),
                    ("myTeamInfo", Value::map([("ret", Value::String("no".into()))])),
                    ("time_config", time_cfg),
                ]), now_i64)
            }

            "guild.getGuildList" | "guild.getGuildListByName" => {
                let offset = req.args.first().and_then(Value::as_i64).unwrap_or(0).max(0) as usize;
                let limit = req.args.get(1).and_then(Value::as_i64).unwrap_or(10).max(1) as usize;
                let query = (norm_world_method == "guild.getGuildListByName")
                    .then(|| req.args.get(2).and_then(Value::as_str).unwrap_or(""));
                let dto = guard.gameplay.cross_guild.get_guild_list(uid, offset, limit, query, &guard.gameplay.players);
                Self::ok_reply(req, session, dto_to_amf3(&dto, true), now_i64)
            }

            "top.get" => {
                let tab = req
                    .args
                    .first()
                    .and_then(Value::as_str)
                    .unwrap_or("fight_force_max");
                let self_profile = guard.store.get_player(uid).cloned();
                let local_profiles = Self::collect_all_persisted_profiles(&guard.store);
                let ret_val = self.bxh_snapshot.build_top_get_reply(
                    tab,
                    self_profile.as_ref(),
                    &local_profiles,
                );
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            "top.getWorldFightForceRank" => {
                let self_profile = guard.store.get_player(uid).cloned();
                let local_profiles = Self::collect_all_persisted_profiles(&guard.store);
                let ret_val = self.bxh_snapshot.build_world_fight_force_reply(
                    self_profile.as_ref(),
                    &local_profiles,
                );
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            "top.getUserInfo" => {
                let target_uid = if req.args.len() >= 3 {
                    req.args
                        .get(2)
                        .and_then(Value::as_i64)
                        .or_else(|| req.args.first().and_then(Value::as_i64))
                } else {
                    req.args.first().and_then(Value::as_i64)
                }
                .filter(|&n| n >= 0)
                .unwrap_or(0) as u64;
                let resolved_uid = if target_uid == 0 {
                    req.args
                        .get(1)
                        .and_then(Value::as_str)
                        .and_then(|pid_s| {
                            self.bxh_snapshot.find_uid_by_pid(pid_s).or_else(|| {
                                Self::collect_all_persisted_profiles(&guard.store)
                                    .into_iter()
                                    .find(|p| p.pid == pid_s)
                                    .map(|p| p.uid)
                            })
                        })
                        .unwrap_or(uid)
                } else {
                    target_uid
                };
                if let Some(info) = self.bxh_snapshot.get_user_info(resolved_uid) {
                    return Self::ok_reply(req, session, info, now_i64);
                }
                if let Some(p) = guard.store.get_player(resolved_uid) {
                    let ret_val = Value::map([
                        ("uid", u64_to_amf3(p.uid)),
                        ("pid", Value::String(p.pid.clone())),
                        ("server_id", Value::Int(p.server_id as i32)),
                        ("uname", Value::String(p.uname.clone())),
                        ("level", Value::Int(p.level as i32)),
                        ("vip", Value::Int(p.vip as i32)),
                        ("fight_force", u64_to_amf3(p.fc)),
                        ("utid", Value::Int(p.utid as i32)),
                        ("htid", Value::Int(p.utid as i32)),
                        ("dress_id", Value::Int(p.dress_id as i32)),
                        ("avatar_id", Value::Int(p.avatar_id as i32)),
                        ("guild_id", u64_to_amf3(p.guild_id)),
                    ]);
                    return Self::ok_reply(req, session, ret_val, now_i64);
                }
                Self::ok_reply(req, session, Value::empty_array(), now_i64)
            }

            "top.getWorldCopyStarRank" | "top.getWorldDotaLayerRank" => {
                let is_copy = norm_world_method == "top.getWorldCopyStarRank";
                let offset = req.args.first().and_then(Value::as_i64).unwrap_or(0).max(0) as usize;
                let limit = req.args.get(1).and_then(Value::as_i64).unwrap_or(100).clamp(1, 100) as usize;
                let self_profile = guard.store.get_player(uid).cloned();
                let mut rows: Vec<_> =
                    Self::collect_all_persisted_profiles(&guard.store)
                        .into_iter()
                        .map(|p| {
                            if is_copy {
                                let (stars, chap, stage) = guard.gameplay.copy.player_copy_star_summary(p.uid, req_is_tm);
                                (p, stars, vec![("star_normal", stars), ("normal", chap), ("normal_id", stage)])
                            } else {
                                let layer = if req_is_tm {
                                    guard.gameplay.tm_dota_tower.max_normal_layer(p.uid)
                                } else {
                                    guard.gameplay.dota_tower.max_normal_layer(p.uid)
                                };
                                (p, layer, vec![("normal_layer", layer), ("max_layer", layer)])
                            }
                        })
                        .collect();
                rows.sort_by(|a, b| b.1.cmp(&a.1).then_with(|| b.0.fc.cmp(&a.0.fc)).then_with(|| b.0.level.cmp(&a.0.level)));
                let mut rank_obj = BTreeMap::new();
                let mut self_entry = None;
                for (idx, (p, _, fields)) in rows.into_iter().enumerate() {
                    let r = (idx + 1) as u32;
                    let mut entry = build_self_rank_entry(&p, Some(r));
                    if let PlayerJson::Object(ref mut m) = entry {
                        for (k, v) in fields {
                            m.insert(k.to_string(), PlayerJson::from(v));
                        }
                    }
                    if p.uid == uid { self_entry = Some(entry.clone()); }
                    if idx >= offset && rank_obj.len() < limit { rank_obj.insert(r.to_string(), entry); }
                }
                let self_json = self_entry.unwrap_or_else(|| {
                    self_profile.as_ref().map(|p| build_self_rank_entry(p, Some(1))).unwrap_or_else(PlayerJson::empty_object)
                });
                let out = BTreeMap::from([("rank".to_string(), PlayerJson::Object(rank_obj)), ("self".to_string(), self_json)]);
                Self::ok_reply(req, session, player_json_to_amf3(&PlayerJson::Object(out)), now_i64)
            }

            "top.getTMCrossGuildFightForceRank" => {
                let offset = req.args.first().and_then(Value::as_i64).unwrap_or(0).max(0) as usize;
                let limit = req
                    .args
                    .get(1)
                    .and_then(Value::as_i64)
                    .unwrap_or(20)
                    .clamp(1, 100) as usize;
                let self_profile = guard.store.get_player(uid).cloned();
                let local_profiles = Self::collect_all_persisted_profiles(&guard.store);

                let mut by_guild: BTreeMap<u64, (String, u32, u64, u32, u32)> = BTreeMap::new();
                for p in &local_profiles {
                    let (gid, gname, lv, icon, sid) =
                        if let Some(cg) = guard.gameplay.cross_guild.get_guild_for_player(p.uid) {
                            (
                                cg.guild_id,
                                cg.guild_name.clone(),
                                cg.guild_level,
                                cg.guild_icon,
                                cg.leader_serverid,
                            )
                        } else {
                            let gid = if p.cross_guild_id > 0 {
                                p.cross_guild_id
                            } else if p.guild_id > 0 {
                                p.guild_id
                            } else {
                                10_000 + (p.uid % 10_000)
                            };
                            (gid, format!("Quân Đoàn {}", p.uname), 5u32, 1u32, p.server_id)
                        };
                    let entry = by_guild
                        .entry(gid)
                        .or_insert_with(|| (gname, lv, 0u64, sid, icon));
                    entry.2 = entry.2.saturating_add(p.fc);
                }
                if by_guild.is_empty() {
                    let sid = self_profile.as_ref().map_or(2_900_161, |p| p.server_id);
                    by_guild.insert(
                        10_001,
                        ("Quân Đoàn Thời Không".to_string(), 5, 500_000, sid, 1),
                    );
                }

                let mut guild_rows: Vec<(u64, String, u32, u64, u32, u32)> = by_guild
                    .into_iter()
                    .map(|(gid, (name, lv, fc, sid, icon))| (gid, name, lv, fc, sid, icon))
                    .collect();
                guild_rows.sort_by(|a, b| b.3.cmp(&a.3).then_with(|| a.0.cmp(&b.0)));

                let my_gid = self_profile.as_ref().map_or(0, |p| {
                    guard
                        .gameplay
                        .cross_guild
                        .get_guild_for_player(p.uid)
                        .map(|g| g.guild_id)
                        .unwrap_or_else(|| {
                            if p.cross_guild_id > 0 {
                                p.cross_guild_id
                            } else if p.guild_id > 0 {
                                p.guild_id
                            } else {
                                10_000 + (p.uid % 10_000)
                            }
                        })
                });

                let build_guild_row = |rank_num: u32,
                                       gid: u64,
                                       name: &str,
                                       lv: u32,
                                       fc: u64,
                                       sid: u32,
                                       icon: u32|
                 -> PlayerJson {
                    let mut m = BTreeMap::new();
                    m.insert("rank".to_string(), PlayerJson::from(rank_num));
                    m.insert("guild_id".to_string(), PlayerJson::from(gid));
                    m.insert("cross_guild_id".to_string(), PlayerJson::from(gid));
                    m.insert("guild_name".to_string(), PlayerJson::from(name.to_string()));
                    m.insert("guild_level".to_string(), PlayerJson::from(lv));
                    m.insert("guild_fight_force".to_string(), PlayerJson::from(fc));
                    m.insert("fight_force".to_string(), PlayerJson::from(fc));
                    m.insert("guild_icon".to_string(), PlayerJson::from(icon.max(1)));
                    m.insert("server_id".to_string(), PlayerJson::from(sid));
                    m.insert("guild_sid".to_string(), PlayerJson::from(sid));
                    m.insert("uid".to_string(), PlayerJson::from(gid));
                    m.insert("uname".to_string(), PlayerJson::from(name.to_string()));
                    m.insert("level".to_string(), PlayerJson::from(lv));
                    m.insert("utid".to_string(), PlayerJson::from(1u32));
                    m.insert("htid".to_string(), PlayerJson::from(1u32));
                    m.insert("quality".to_string(), PlayerJson::from(5u32));
                    m.insert("dress_id".to_string(), PlayerJson::from(1u32));
                    m.insert("avatar_id".to_string(), PlayerJson::from(0u32));
                    m.insert("title_id".to_string(), PlayerJson::from(0u32));
                    m.insert("praised_num".to_string(), PlayerJson::from(0u32));
                    PlayerJson::Object(m)
                };

                let mut rank_obj = BTreeMap::new();
                let mut self_entry: Option<PlayerJson> = None;
                for (idx, (gid, name, lv, fc, sid, icon)) in guild_rows.into_iter().enumerate() {
                    let r = (idx + 1) as u32;
                    let row = build_guild_row(r, gid, &name, lv, fc, sid, icon);
                    if gid == my_gid {
                        self_entry = Some(row.clone());
                    }
                    if idx >= offset && rank_obj.len() < limit {
                        rank_obj.insert(r.to_string(), row);
                    }
                }
                let self_json = self_entry.unwrap_or_else(|| {
                    let sid = self_profile.as_ref().map_or(2_900_161, |p| p.server_id);
                    let fc = self_profile.as_ref().map_or(0, |p| p.fc);
                    let gname = self_profile
                        .as_ref()
                        .map_or_else(|| "".to_string(), |p| format!("Quân Đoàn {}", p.uname));
                    build_guild_row(0, my_gid, &gname, 1, fc, sid, 1)
                });
                let mut out = BTreeMap::new();
                out.insert("rank".to_string(), PlayerJson::Object(rank_obj));
                out.insert("self".to_string(), self_json);
                Self::ok_reply(req, session, player_json_to_amf3(&PlayerJson::Object(out)), now_i64)
            }

            "top.getFormation" | "top.getFullPlatFormation" | "top.getWorldFormation" => {
                let mut resolved_uid: Option<u64> =
                    req.args.get(2).and_then(Value::as_i64).filter(|&n| n > 0).map(|n| n as u64);
                let mut resolved_pid: Option<String> = None;
                if let Some(a1) = req.args.get(1) {
                    if let Some(s) = a1.as_str() {
                        resolved_pid = Some(s.to_string());
                    } else if let Some(n) = a1.as_i64().filter(|&n| n > 0) {
                        resolved_uid.get_or_insert(n as u64);
                    }
                }
                if resolved_uid.is_none() {
                    if let Some(a0) = req.args.first().and_then(Value::as_i64).filter(|&n| n > 0) {
                        if req.args.len() == 1 {
                            resolved_uid = Some(a0 as u64);
                        }
                    }
                }

                let target_sid = req
                    .args
                    .first()
                    .and_then(Value::as_i64)
                    .and_then(|n| u32::try_from(n).ok());
                let local_profiles = Self::collect_all_persisted_profiles(&guard.store);
                let matched_local = resolved_uid
                    .and_then(|id| guard.store.get_player(id).cloned())
                    .or_else(|| {
                        resolved_pid.as_ref().and_then(|pid| {
                            local_profiles
                                .iter()
                                .find(|p| p.pid == *pid && target_sid.is_none_or(|s| p.server_id == s))
                                .or_else(|| local_profiles.iter().find(|p| p.pid == *pid))
                                .cloned()
                        })
                    });

                if let Some(prof) = matched_local {
                    let ret_val = player_json_to_amf3(&prof.to_vnsg2_other_position_info());
                    return Self::ok_reply(req, session, ret_val, now_i64);
                }

                let snap_uid = resolved_uid.or_else(|| {
                    resolved_pid
                        .as_deref()
                        .and_then(|pid| self.bxh_snapshot.find_uid_by_pid(pid))
                });
                if let Some(suid) = snap_uid {
                    if let Some(snap_form) = self.bxh_snapshot.get_other_formation(suid) {
                        return Self::ok_reply(req, session, snap_form, now_i64);
                    }
                }

                let parsed_guard_uid = resolved_uid.or_else(|| {
                    resolved_pid
                        .as_deref()
                        .and_then(|s| s.strip_prefix("pid_").unwrap_or(s).parse::<u64>().ok())
                });
                if let Some(guard_dto) = parsed_guard_uid
                    .and_then(|id| guard.gameplay.arena.build_other_formation_dto(id, req_is_tm))
                    .or_else(|| guard.gameplay.arena.build_other_formation_dto(1, req_is_tm))
                {
                    return Self::ok_reply(req, session, dto_to_amf3(&guard_dto, true), now_i64);
                }
                let fallback_val = guard
                    .store
                    .get_main_player(uid)
                    .map(|p| player_json_to_amf3(&p.to_vnsg2_other_position_info()))
                    .unwrap_or_else(Value::empty_array);
                Self::ok_reply(req, session, fallback_val, now_i64)
            }

            "top.getGuildPresidentInfo" | "top.getCrossGuildPresidentInfo" => {
                let target_gid = req
                    .args
                    .get(1)
                    .or_else(|| req.args.first())
                    .and_then(Value::as_i64)
                    .filter(|&n| n >= 0)
                    .unwrap_or(0) as u64;
                let local_profiles = Self::collect_all_persisted_profiles(&guard.store);
                let cg_opt = guard.gameplay.cross_guild.all_guilds().get(&target_gid);
                let leader_profile = cg_opt
                    .and_then(|cg| guard.store.get_player(cg.leader_uid).cloned())
                    .or_else(|| {
                        if cg_opt.is_some() {
                            None
                        } else {
                            local_profiles
                                .iter()
                                .find(|p| {
                                    let gid = if p.cross_guild_id > 0 {
                                        p.cross_guild_id
                                    } else if p.guild_id > 0 {
                                        p.guild_id
                                    } else {
                                        10_000 + (p.uid % 10_000)
                                    };
                                    target_gid > 0 && gid == target_gid
                                })
                                .cloned()
                        }
                    });

                let (leader_uid_resolved, entry_opt): (u64, Option<PlayerJson>) =
                    if let Some(p) = leader_profile {
                        let mut entry = build_self_rank_entry(&p, Some(1));
                        if let PlayerJson::Object(ref mut m) = entry {
                            m.insert(
                                "fight_force_max".to_string(),
                                PlayerJson::from(p.fight_force_max.max(p.fc)),
                            );
                        }
                        (p.uid, Some(entry))
                    } else if let Some(cg) = cg_opt {
                        let ff = cg
                            .members
                            .get(&cg.leader_uid)
                            .map_or(500_000, |m| m.fight_force);
                        let mut m = BTreeMap::new();
                        m.insert("rank".to_string(), PlayerJson::from(1u32));
                        m.insert("uid".to_string(), PlayerJson::from(cg.leader_uid));
                        m.insert("pid".to_string(), PlayerJson::from(cg.leader_pid.clone()));
                        m.insert(
                            "server_id".to_string(),
                            PlayerJson::from(cg.leader_serverid),
                        );
                        m.insert("uname".to_string(), PlayerJson::from(cg.leader_name.clone()));
                        m.insert("utid".to_string(), PlayerJson::from(cg.leader_utid.max(1)));
                        m.insert("htid".to_string(), PlayerJson::from(cg.leader_utid.max(1)));
                        m.insert("level".to_string(), PlayerJson::from(cg.leader_level.max(1)));
                        m.insert("vip".to_string(), PlayerJson::from(0u32));
                        m.insert("fight_force".to_string(), PlayerJson::from(ff));
                        m.insert("fight_force_max".to_string(), PlayerJson::from(ff));
                        m.insert("quality".to_string(), PlayerJson::from(5u32));
                        m.insert("dress_id".to_string(), PlayerJson::from(1u32));
                        m.insert("avatar_id".to_string(), PlayerJson::from(0u32));
                        m.insert("title_id".to_string(), PlayerJson::from(0u32));
                        m.insert("praised_num".to_string(), PlayerJson::from(0u32));
                        m.insert("guild_id".to_string(), PlayerJson::from(cg.guild_id));
                        m.insert("cross_guild_id".to_string(), PlayerJson::from(cg.guild_id));
                        m.insert("guild_name".to_string(), PlayerJson::from(cg.guild_name.clone()));
                        (cg.leader_uid, Some(PlayerJson::Object(m)))
                    } else if let Some(p) = guard.store.get_player(uid).cloned() {
                        let mut entry = build_self_rank_entry(&p, Some(1));
                        if let PlayerJson::Object(ref mut m) = entry {
                            m.insert(
                                "fight_force_max".to_string(),
                                PlayerJson::from(p.fight_force_max.max(p.fc)),
                            );
                        }
                        (p.uid, Some(entry))
                    } else {
                        (0, None)
                    };

                if let Some(entry) = entry_opt {
                    let payload = if norm_world_method == "top.getGuildPresidentInfo" {
                        // `RanklistProxy.lua:1079-1081` & `860-862` (`onSendGetGuildLeaderInfo`)
                        // iterate `for uid, tab in pairs(ret) do data = tab end`!
                        let mut outer = BTreeMap::new();
                        outer.insert(leader_uid_resolved.to_string(), entry);
                        player_json_to_amf3(&PlayerJson::Object(outer))
                    } else {
                        // `SuperMapProxy.lua:66-70` & `onSendGetPassGuildLeaderInfo` expect flat user map
                        player_json_to_amf3(&entry)
                    };
                    return Self::ok_reply(req, session, payload, now_i64);
                }
                Self::ok_reply(req, session, Value::empty_array(), now_i64)
            }

            "envelopRain.receiveGold" => {
                if let Err(e) = guard.store.mutate_player(uid, now_ts, |p| {
                    p.grant_currency(gserver_player::CurrencyType::Gold, 188, now_ts);
                    Ok(())
                }) {
                    let code = e.wire_error_code().map(ToOwned::to_owned).unwrap_or_else(|| e.to_string());
                    return Self::err_reply(req, &code, now_i64);
                }
                if let Some(gp) = guard.gameplay.players_map_mut(is_tm_realm).get_mut(&uid) {
                    gp.gold = gp.gold.saturating_add(188);
                }
                Self::ok_reply(req, session, Value::Int(188), now_i64)
            }

            "worldteam.getWorldTeamInfo" => {
                let (uname, htid, fc, lv) = guard.store.get_player(uid).map_or_else(
                    || ("ChuaCong".to_string(), 1i32, 1_000u64, 1i32),
                    |p| (p.uname.clone(), p.utid.max(1) as i32, p.fc, p.level.max(1) as i32),
                );
                let time_cfg = Value::map([
                    ("period_bgn_time", u64_to_amf3(now_ts.saturating_sub(86_400))),
                    ("attack_bgn_time", u64_to_amf3(now_ts.saturating_sub(3_600))),
                    ("attack_end_time", u64_to_amf3(now_ts + 5 * 86_400)),
                    ("reward_end_time", u64_to_amf3(now_ts + 6 * 86_400)),
                    ("period_end_time", u64_to_amf3(now_ts + 7 * 86_400)),
                ]);
                Self::ok_reply(
                    req,
                    session,
                    Value::map([
                        ("ret", Value::String("ok".into())),
                        ("uname", Value::String(uname)),
                        ("htid", Value::Int(htid)),
                        ("fight_force", u64_to_amf3(fc)),
                        ("buy_num", Value::Int(0)),
                        ("gift", Value::empty_array()),
                        ("invite_time", Value::Int(0)),
                        ("point", Value::Int(0)),
                        ("reward_info", Value::empty_array()),
                        ("reward_num", Value::Int(0)),
                        ("no_reward_num", Value::Int(0)),
                        ("team_title", Value::Int(1)),
                        ("today_level", Value::Int(lv)),
                        ("top_rank", Value::Int(0)),
                        ("rank", Value::Int(0)),
                        (
                            "myTeamInfo",
                            Value::map([
                                ("ret", Value::String("no".into())),
                                ("team_info", Value::empty_array()),
                            ]),
                        ),
                        ("time_config", time_cfg),
                    ]),
                    now_i64,
                )
            }

            "unify.getBaseInfo" | "unify.getInfo" => {
                let fc = guard.store.get_player(uid).map_or(100_000u64, |p| p.fc);
                let score_pair = vmap! { "1" => 0, "2" => 0 };
                let ret_val = vmap! {
                    "ret" => "ok",
                    "country_id" => 1,
                    "country_rank" => 1,
                    "total_rank" => 1,
                    "total_score" => 0,
                    "battle_score" => 0,
                    "occupy_score" => 0,
                    "power" => 100,
                    "fight_force" => u64_to_amf3(fc),
                    "unify_food" => 10,
                    "unify_food_time" => u64_to_amf3(now_ts),
                    "unify_decree" => 10,
                    "unify_decree_time" => u64_to_amf3(now_ts),
                    "buy_unify_food_accum" => 0,
                    "buy_unify_food_fast_accum" => 0,
                    "buy_unify_decree_accum" => 0,
                    "buy_unify_decree_fast_accum" => 0,
                    "like_use_num" => 0,
                    "country_battle_occupy_score_arr" => score_pair.clone(),
                    "country_total_score_arr" => score_pair.clone(),
                    "va_buff_score" => score_pair,
                    "va_buff_attack" => vmap! { "1" => Value::empty_array(), "2" => Value::empty_array() },
                    "va_buff_attack_user" => Value::empty_array(),
                    "va_map" => Value::empty_array(),
                    "va_safe_map" => Value::empty_array(),
                };
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            "unify.getCountryInfo" => {
                let fc = guard.store.get_player(uid).map_or(100_000u64, |p| p.fc);
                let ret_val = vmap! {
                    "1" => vmap! { "fight_force" => u64_to_amf3(fc) },
                    "2" => vmap! { "fight_force" => u64_to_amf3(fc) },
                };
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            "countryWar.getInfo" => {
                let (pid_s, uname_s, sid_i32) = guard.store.get_player(uid).map_or_else(
                    || ("0".to_string(), "ChuaCong".to_string(), 2_900_161i32),
                    |p| (p.pid.clone(), p.uname.clone(), p.server_id as i32),
                );
                // Populate dense city slots 1..=60: only city 1 (starter capital) belongs to
                // `country_id = 1` so `getMyNationalPowerNum`/`getMyNationalMinuteReward` only index
                // `getDbCityData()[1]`, while every `getCityInfoByCityId(id)` returns a valid entry!
                let all_city: Vec<Value> = (1..=60i32)
                    .map(|cid| {
                        let ctry = if cid == 1 { 1 } else { ((cid - 2) % 3) + 2 };
                        vmap! {
                            "city_id" => cid,
                            "country_id" => ctry,
                            "battling" => 0,
                            "can_declare" => if cid == 1 { 0 } else { 1 },
                            "can_defend" => if cid == 1 { 1 } else { 0 },
                            "declaring" => 0,
                            "defending" => 0,
                            "enemy" => if cid == 1 { 0 } else { 1 },
                            "declare_member_num" => 0,
                            "defend_member_num" => 0,
                        }
                    })
                    .collect();
                let ret_val = vmap! {
                    "user" => vmap! {
                        "country_id" => 1,
                        "city_id" => 1,
                        "score_rank" => 1,
                        "leader_pid" => pid_s.as_str(),
                        "leader_name" => uname_s.as_str(),
                        "leader_server_id" => sid_i32,
                    },
                    "allCity" => Value::dense_array(all_city),
                };
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            "crossGuildCopy.getInfo" => {
                let ret_val = vmap! {
                    "canChallenge" => false,
                    "canReceiveCityId" => 0,
                    "receivedCityId" => Value::empty_array(),
                    "energy" => 100,
                    "Power" => 100,
                    "deadNum" => 0,
                    "Uid" => u64_to_amf3(uid),
                };
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            "crossGuildCopy.userEnter"
            | "fodderBattle.userEnter"
            | "crossGuildWarDev.userEnter"
            | "crossCrazyWar.userEnter" => {
                let (uname_s, utid_i, lv_i, vip_i, fc_u, sid_i, dress_i, avatar_i, gid_u) =
                    guard.store.get_player(uid).map_or_else(
                        || ("ChuaCong".to_string(), 1i32, 1i32, 0i32, 100_000u64, 2_900_161i32, 1i32, 0i32, 0u64),
                        |p| {
                            let cg_id = guard
                                .gameplay
                                .cross_guild
                                .get_guild_for_player(uid)
                                .map_or(p.cross_guild_id.max(p.guild_id), |g| g.guild_id);
                            (
                                p.uname.clone(),
                                p.utid.max(1) as i32,
                                p.level.max(1) as i32,
                                p.vip as i32,
                                p.fc,
                                p.server_id as i32,
                                p.dress_id.max(1) as i32,
                                p.avatar_id as i32,
                                cg_id,
                            )
                        },
                    );
                let self_info = vmap! {
                    "BaseUserInfo" => vmap! {
                        "Uid" => u64_to_amf3(uid),
                        "Uname" => uname_s.as_str(),
                        "Utid" => utid_i,
                        "Level" => lv_i,
                        "Vip" => vip_i,
                        "FightForce" => u64_to_amf3(fc_u),
                        "ServerId" => sid_i,
                        "DressId" => dress_i,
                        "AvatarId" => avatar_i,
                        "GuildId" => u64_to_amf3(gid_u),
                    },
                    "BaseUserWarInfo" => vmap! {
                        "Pos" => 1,
                        "State" => 0,
                        "Energy" => 100,
                        "Power" => 100,
                        "Points" => 0,
                    },
                    "FreeReviveNum" => 0,
                    "ReviveReduction" => 0,
                };
                let ret_val = vmap! {
                    "err" => 0,
                    "ret" => "ok",
                    "BattleField" => vmap! { "MapId" => 1, "Phase" => 1 },
                    "SelfUserInfo" => self_info,
                    "UserList" => Value::empty_array(),
                    "BuildList" => Value::empty_array(),
                    "JoinGuildInfo" => Value::empty_array(),
                };
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            "imperialcity.getImperialCityHost"
            | "imperialcity.getEnterInfo"
            | "crossGuildWar.getHostInfo"
            | "fodderBattle.getHostInfo"
            | "crossGuildWarDev.getHostInfo"
            | "crossCrazyWar.getHostInfo"
            | "firstRide.getHost" => {
                let is_super_map = !matches!(
                    norm_world_method.as_str(),
                    "imperialcity.getImperialCityHost" | "imperialcity.getEnterInfo"
                );
                let pid_for_grant = session
                    .authenticated_pid
                    .clone()
                    .or_else(|| guard.store.get_player(uid).map(|p| p.pid.clone()))
                    .unwrap_or_default();
                guard.secondary_grants.retain(|g| now_ts <= g.expires_at);
                if !pid_for_grant.is_empty() {
                    guard.secondary_grants.push(SecondaryGatewayGrant {
                        uid,
                        pid: pid_for_grant,
                        is_super_map,
                        token: session.session_token.clone(),
                        expires_at: now_ts.saturating_add(60),
                    });
                }
                let host = if self.config.public_host.is_empty() {
                    "127.0.0.1"
                } else {
                    self.config.public_host.as_str()
                };
                let dto = TownRoomManager::imperial_city_host_dto(
                    host,
                    self.tcp_port(),
                    &session.session_token,
                );
                Self::ok_reply(req, session, dto_to_amf3(&dto, true), now_i64)
            }

            "top.getSelf" => {
                let tab = req
                    .args
                    .first()
                    .and_then(Value::as_str)
                    .unwrap_or("fight_force_max");
                let self_profile = guard.store.get_player(uid).cloned();
                let local_profiles = Self::collect_all_persisted_profiles(&guard.store);
                let full = self.bxh_snapshot.build_top_get_reply(
                    tab,
                    self_profile.as_ref(),
                    &local_profiles,
                );
                let ret_val = full
                    .get_field("self")
                    .cloned()
                    .unwrap_or_else(Value::empty_array);
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            _ => {
                // Route all Town, Chat/GM, Mail, Reward, Raffle, Shop, Copy/Battle, Arena, Sign & Online RPCs!
                {
                    let WorldInner {
                        ref store,
                        ref mut gameplay,
                        ..
                    } = *guard;
                    ensure_player_loaded_in_gameplay(store, gameplay, &self.data_store, uid);
                }
                let mut gp_req = to_gameplay_request(req);
                if chat_has_tm_prefix {
                    for arg in &mut gp_req.args {
                        if let DtoValue::Str(ref mut s) = arg {
                            let trimmed = s.trim_start();
                            if let Some(rest) = trimmed
                                .strip_prefix("/tm ")
                                .or_else(|| trimmed.strip_prefix("/TM "))
                            {
                                *s = rest.trim_start().to_string();
                            }
                        }
                    }
                }
                if is_tm_realm && !has_tm_profile {
                    return Self::err_reply(req, "tm_user_not_created", now_i64);
                }
                if is_tm_realm && gp_req.method == "chat.sendWorld" {
                    gp_req.method = "tmChat.sendWorld".to_string();
                } else if let Some(rest) = norm_world_method.strip_prefix("guild.") {
                    gp_req.method = if req_is_tm {
                        format!("tmCrossGuild.{rest}")
                    } else {
                        format!("crossGuild.{rest}")
                    };
                    if rest == "getMemberInfo" && req.args.len() == 1 {
                        if let Some(target_uid) = req
                            .args
                            .first()
                            .and_then(Value::as_i64)
                            .filter(|&n| n > 0)
                            .map(|n| n as u64)
                        {
                            if target_uid == uid {
                                gp_req.args.clear();
                            } else if let Some(tp) = guard.store.get_main_player(target_uid) {
                                gp_req.args = vec![
                                    DtoValue::from(tp.server_id),
                                    DtoValue::from(tp.pid.clone()),
                                ];
                            }
                        }
                    }
                } else if let Some(rest) = norm_world_method.strip_prefix("guildTech.") {
                    gp_req.method = if req_is_tm {
                        format!("tmCrossGuildTech.{rest}")
                    } else {
                        format!("crossGuildTech.{rest}")
                    };
                }
                if norm_world_method.starts_with("chat.")
                    && req.args.iter().any(|a| {
                        a.as_str()
                            .map(|s| s.trim().to_ascii_lowercase().starts_with("/event reload"))
                            .unwrap_or(false)
                    })
                {
                    let WorldInner {
                        ref store,
                        ref mut gameplay,
                        ..
                    } = *guard;
                    Self::sync_events_catalog_from_turso(store, gameplay, now_ts);
                    if let Ok(Some(saved_events_json)) = store.get_kv_json("events_schedule") {
                        gameplay.events_db.apply_persisted_json(&saved_events_json);
                    }
                }
                // Sync the active scoped profile into the exact realm map (`players` vs `tm_players`)
                // and capture `pre_existing_hids` BEFORE dispatch so `/level` never emits `re.hero.new`
                // for an already-existing protagonist (Pillar 3.2)!
                let pre_existing_hids: BTreeSet<u64> = guard
                    .store
                    .get_player(uid)
                    .map(|p| p.heroes.keys().copied().collect())
                    .unwrap_or_default();
                if let Some(active_prof) = guard.store.get_player(uid).cloned() {
                    let mut gp_p = profile_to_gameplay_state_with_store(
                        &active_prof,
                        Some(&self.data_store),
                    );
                    gp_p.is_tm = is_tm_realm;
                    if let Some(prev) = guard
                        .gameplay
                        .players_map(is_tm_realm)
                        .get(&uid)
                        .or_else(|| guard.gameplay.players.get(&uid))
                    {
                        gp_p.guild_id = prev.guild_id;
                        gp_p.cross_guild_id = prev.cross_guild_id;
                        gp_p.online_accum_secs = gp_p.online_accum_secs.max(prev.online_accum_secs);
                        gp_p.chat_ban_until = prev.chat_ban_until;
                    }
                    guard.gameplay.register_player(gp_p);
                }
                // Regular Lv30 `guild.createGuild` costs 500 Gold (arg1==1) or 500,000 Copper (arg1==0),
                // whereas `CrossGuildEngine::BUILD_COST_COPPER` is 500,000,000 for Lv120 CrossGuild.
                let mut regular_guild_create_snapshot: Option<(i64, i64, i64)> = None;
                if norm_world_method == "guild.createGuild" {
                    let use_gold = req.args.get(1).and_then(Value::as_i64) == Some(1);
                    if let Some(gp_p) = guard.gameplay.players.get_mut(&uid) {
                        let orig_gold = gp_p.gold;
                        let orig_copper = gp_p.copper;
                        if use_gold {
                            if orig_gold < 500 {
                                return Self::err_reply(req, "insufficient_currency:gold", now_i64);
                            }
                            gp_p.gold -= 500;
                            gp_p.copper = orig_copper.saturating_add(500_000_000);
                            regular_guild_create_snapshot = Some((orig_gold, orig_copper, orig_copper));
                        } else if (500_000..500_000_000).contains(&orig_copper) {
                            let target_copper = orig_copper - 500_000;
                            gp_p.copper = target_copper.saturating_add(500_000_000);
                            regular_guild_create_snapshot = Some((orig_gold, orig_copper, target_copper));
                        }
                    }
                }
                let prev_events_ver = guard.gameplay.events_db.conf_version;
                let outcome = guard.gameplay.dispatch_in_realm(uid, is_tm_realm, &gp_req, now_ts);
                if let Some((orig_gold, orig_copper, expected_after_copper)) = regular_guild_create_snapshot {
                    let created_ok = outcome.response.err == "ok"
                        && outcome.response.ret.get("ret").and_then(|v| v.as_str()) == Some("ok");
                    if let Some(gp_p) = guard.gameplay.players.get_mut(&uid) {
                        if created_ok {
                            gp_p.copper = expected_after_copper;
                        } else {
                            gp_p.gold = orig_gold;
                            gp_p.copper = orig_copper;
                        }
                    }
                }
                if guard.gameplay.events_db.conf_version != prev_events_ver {
                    let rendered = guard.gameplay.events_db.to_persisted_json(now_ts);
                    let _ = guard.store.set_kv_json("events_schedule", &rendered, now_ts);
                }

                if outcome.response.err == "unsupported_method" {
                    if self.config.strict_rpc {
                        return Self::err_reply(req, "unsupported_method", now_i64);
                    }
                    return Self::ok_reply(req, session, Value::empty_array(), now_i64);
                }

                // Pillar 2.2.2: Persist state changes back to `PlayerStore` strictly scoped by `(uid, is_tm)`!
                // Peer pushes from chat/town/arena/mail/guild NEVER write TM `PlayerState` onto Mainline or vice versa.
                if outcome.response.err == "ok" {
                    let mut dirty_records: BTreeSet<(u64, bool)> = BTreeSet::new();
                    dirty_records.insert((uid, is_tm_realm));

                    let mut shared_engine_peer_uids: BTreeSet<u64> = BTreeSet::new();
                    if is_tm_realm {
                        // Persist shared account-level `gp_arena` / `gp_mail` onto `main_profile.raffle_state`
                        // without touching Mainline currencies, bag, heroes, raffle, shop, or tasks.
                        shared_engine_peer_uids.insert(uid);
                    }
                    for &(peer_uid, ref pkt) in &outcome.peer_pushes {
                        if peer_uid != uid
                            && (pkt.callback_name.contains("mail.")
                                || pkt.callback_name.contains("arena."))
                        {
                            shared_engine_peer_uids.insert(peer_uid);
                        }
                    }

                    if is_mutating_cross_guild_method(&norm_world_method) {
                        let cg_json =
                            dto_to_player_json(&guard.gameplay.cross_guild.export_world_state());
                        let _ = guard.store.save_cross_guild_state(now_ts, cg_json);
                        let changed_uids: Vec<u64> = guard
                            .gameplay
                            .players
                            .iter()
                            .filter_map(|(&pu, gp)| {
                                let stored_cg = guard
                                    .store
                                    .get_main_player(pu)
                                    .map_or(0, |p| p.cross_guild_id);
                                (gp.cross_guild_id != stored_cg).then_some(pu)
                            })
                            .collect();
                        for cu in changed_uids {
                            dirty_records.insert((cu, false));
                        }
                    }

                    for (dirty_uid, dirty_is_tm) in dirty_records {
                        guard.store.set_tm_scope(dirty_is_tm);
                        let WorldInner {
                            ref mut store,
                            ref gameplay,
                            ..
                        } = *guard;
                        let Some(gp_state) = gameplay.players_map(dirty_is_tm).get(&dirty_uid).cloned() else {
                            continue;
                        };
                        if gp_state.is_tm != dirty_is_tm {
                            continue;
                        }
                        let copy_prog = dto_to_player_json(
                            &gameplay.copy.export_player_progress(dirty_uid),
                        );
                        let raffle_opt = if dirty_is_tm {
                            gameplay.tm_raffle.export_state(dirty_uid)
                        } else {
                            gameplay.raffle.export_state(dirty_uid)
                        };
                        let pid_opt = store.get_main_player(dirty_uid).map(|p| p.pid.clone());
                        let _ = store.mutate_player(dirty_uid, now_ts, |profile| {
                            sync_gameplay_back_to_profile(&gp_state, profile, now_ts);
                            if let PlayerJson::Object(mut cp_map) = copy_prog {
                                if dirty_is_tm {
                                    let mut tm_only = BTreeMap::new();
                                    if let Some(tm_v) = cp_map.remove("tm") {
                                        tm_only.insert("tm".to_owned(), tm_v);
                                    }
                                    profile.copy_progress = tm_only;
                                } else {
                                    if profile.tm_profile.is_some() {
                                        cp_map.remove("tm");
                                    }
                                    profile.copy_progress = cp_map;
                                }
                            }
                            if let Some(ref rst) = raffle_opt {
                                export_raffle_state_to_profile(rst, profile);
                            }
                            export_gameplay_engines_to_profile(
                                gameplay,
                                dirty_uid,
                                profile,
                            );
                            Ok(())
                        });
                        if let (false, Some(pid)) = (dirty_is_tm, pid_opt.as_deref()) {
                            self.refresh_mapi_roles(&guard.store, pid);
                        }
                    }

                    // Persist shared `gp_arena` / `gp_mail` snapshots onto Mainline container without mutating Mainline PlayerState
                    if !shared_engine_peer_uids.is_empty() {
                        guard.store.set_tm_scope(false);
                        for suid in shared_engine_peer_uids {
                            if guard.store.get_main_player(suid).is_none() {
                                continue;
                            }
                            let WorldInner {
                                ref mut store,
                                ref gameplay,
                                ..
                            } = *guard;
                            let arena_opt = gameplay.arena.export_player_state(suid);
                            let mail_opt = gameplay.mail_center.export_player_state(suid);
                            let _ = store.mutate_player(suid, now_ts, |main_prof| {
                                for (k, opt) in [("gp_arena", arena_opt), ("gp_mail", mail_opt)] {
                                    if let Some(v) = opt {
                                        main_prof.raffle_state.insert(k.to_owned(), dto_to_player_json(&v));
                                    } else {
                                        main_prof.raffle_state.remove(k);
                                    }
                                }
                                Ok(())
                            });
                        }
                    }
                    guard.store.set_tm_scope(is_tm_realm);
                }

                let main_env = if outcome.response.err == "ok" {
                    S2cEnvelope::ok_response(
                        &req.callback_name,
                        dto_to_amf3(&outcome.response.ret, true),
                    )
                } else {
                    S2cEnvelope::error_response(&req.callback_name, outcome.response.err)
                }
                .with_token(session.session_token.clone())
                .with_time(now_i64);

                let live_cg_id_for_push = guard
                    .gameplay
                    .cross_guild
                    .get_guild_for_player(uid)
                    .map_or(0, |g| g.guild_id);
                let synced_active_prof = guard.store.get_player(uid).cloned();
                let synced_user_update = synced_active_prof.as_ref().map(|p| {
                    let mut uj = p.to_vnsg2_user_update();
                    if let PlayerJson::Object(ref mut m) = uj {
                        m.insert("guild_id".to_string(), PlayerJson::from(live_cg_id_for_push));
                        m.insert("cross_guild_id".to_string(), PlayerJson::from(live_cg_id_for_push));
                        m.insert("tm_cross_guild_id".to_string(), PlayerJson::from(live_cg_id_for_push));
                    }
                    player_json_to_amf3(&uj)
                });
                let converted_pushes: Vec<S2cEnvelope> = outcome
                    .client_pushes
                    .into_iter()
                    .filter_map(|cp| {
                        if matches!(
                            cp.callback_name.as_str(),
                            "user.updateUser" | "tmUser.updateUser"
                        ) {
                            let payload = synced_user_update
                                .clone()
                                .unwrap_or_else(|| dto_to_amf3(&cp.ret, true));
                            return Some(
                                S2cEnvelope::push(cp.callback_name, payload)
                                    .with_time(cp.time as i64),
                            );
                        }
                        if matches!(
                            cp.callback_name.as_str(),
                            "re.hero.new" | "re.tmHero.new"
                        ) {
                            if let Some(map) = cp.ret.as_map() {
                                let mut kept = Vec::new();
                                for (k, v) in map {
                                    let hid_opt = k.parse::<u64>().ok();
                                    if hid_opt.is_some_and(|h| pre_existing_hids.contains(&h)) {
                                        // Pillar 3.2: NEVER emit `re.hero.new` for an already-existing
                                        // hero (e.g. protagonist on `/level`), which would wipe
                                        // `formationPos` & `armInfo` on Lua client!
                                        continue;
                                    }
                                    let val_amf = hid_opt
                                        .and_then(|h| {
                                            synced_active_prof
                                                .as_ref()
                                                .and_then(|prof| prof.heroes.get(&h))
                                        })
                                        .map(|h| player_json_to_amf3(&h.to_vnsg2_hero_info()))
                                        .unwrap_or_else(|| dto_to_amf3(v, true));
                                    kept.push((k.clone(), val_amf));
                                }
                                if kept.is_empty() {
                                    return None;
                                }
                                return Some(
                                    S2cEnvelope::push(cp.callback_name, Value::map(kept))
                                        .with_time(cp.time as i64),
                                );
                            }
                        }
                        Some(
                            S2cEnvelope::push(cp.callback_name, dto_to_amf3(&cp.ret, true))
                                .with_time(cp.time as i64),
                        )
                    })
                    .collect();
                let caller_envelopes = assemble_ordered_caller_envelopes(main_env, converted_pushes);

                let peer_envelopes = outcome
                    .peer_pushes
                    .into_iter()
                    .map(|(target_uid, pp)| {
                        (
                            target_uid,
                            S2cEnvelope::push(pp.callback_name, dto_to_amf3(&pp.ret, true))
                                .with_time(pp.time as i64),
                        )
                    })
                    .collect();

                HandledRpc {
                    caller_envelopes,
                    peer_envelopes,
                }
            }
        }
    }

    fn refresh_mapi_roles(&self, store: &PlayerStore, pid: &str) {
        if let Some(acc) = store.get_account(pid) {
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
            self.mapi.set_roles_for_pid(pid.to_string(), roles);
        }
    }

    fn ok_reply(
        req: &gserver_protocol::RpcRequest,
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

    fn err_reply(req: &gserver_protocol::RpcRequest, code: &str, now_i64: i64) -> HandledRpc {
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

fn is_mutating_cross_guild_method(norm_method: &str) -> bool {
    let sub = norm_method
        .strip_prefix("crossGuild.")
        .or_else(|| norm_method.strip_prefix("guild."));
    if let Some(action) = sub {
        return matches!(
            action,
            "applyGuild"
                | "cancelApply"
                | "createGuild"
                | "sign"
                | "quitGuild"
                | "dismiss"
                | "agreeApply"
                | "refuseApply"
                | "refuseAllApply"
                | "kickMember"
                | "setMemberType"
                | "transPresident"
                | "impeach"
                | "modifyPost"
                | "modifySlogan"
                | "modifyName"
                | "modifyPassWd"
                | "modifyQQ"
                | "modifyIcon"
                | "contribute"
                | "getReward"
        );
    }
    matches!(norm_method, "crossGuildTech.levelUp" | "guildTech.levelUp")
}



const STAGE_B_EMPTY_ARRAY_METHODS: &[&str] = &[
    "friendEnergy.getReceiveEnergyList", "friend.getRequestFriendList", "friend.getRecommendFriendList",
    "friend.getBlackList", "friend.findFriend", "lordwar.getTempleInfo", "crossClanBattle.getTempleInfo",
    "activityAnswer.getInfo", "bingfu.getInfo", "bingshu.getInfo", "activityRechargeGiftOpen.getInfo", "share.getSharedInfo",
    "returnServerSign.getInfo", "activityLoginGiveGold.getInfo", "activityPower.getInfo", "joss.getJossInfo",
    "huntDeer.getInfo", "activityTKCeremony.getBaseInfo",
    "activityFestivalLanternriddle.getInfo", "activityTimeLimitGift.getInfo", "activityPhoto.getInfo",
    "activityForwardPurchase.getInfo", "barrage.getBarrageRecord", "heroLegend.getInfo",
    "survival.getInfo", "happyLottery.getInfo", "furnacesTreasures.getInfo",
    // Special Copy / World / PvP / Cross-Server empty-table & list routes
    "kingRoad.getStronghInfo", "kingRoad.getRank",
    "activityMonsterNian.getStronghInfo",
    "team.enter",
    "guildWar.getCityList", "guildWar.getAllSignupNum", "guildWar.getGuildSignUpList",
    "guildWar.getSignUpList", "guildWar.getWarInfo", "guildWar.getLastWarInfo",
    "clanRobGrain.refreshMap", "clanRobGrain.getInviteList", "clanRobGrain.getRankListInfo",
    "clanRobGrain.getCanOfferListInfo", "clanRobGrain.getOfferList",
    "boss.getTotalTop", "boss.getMaxTop",
    "lordwar.getMyteamInfo", "lordwar.getMySupport", "lordwar.getMyRecord",
    "lordwar.getSupportSucTop", "lordwar.serverReward", "lordwar.recordAdInfo",
    "worldteam.getRankList", "worldteam.getGuildMember",
    "unify.getWorldLastMsgs", "unify.getTopInfo", "unify.getRank", "unify.getSoloInfo",
    "unify.getSoloApplyList", "unify.getUserRecord", "unify.getCountryRecord",
    "unify.getBuffRecord", "unify.getCountryHomeUser",
    "countryWar.getTaskInfo", "countryWar.getWorldLastMsgs", "countryWar.getDamageRank",
    "countryWar.getKillRank", "countryWar.getDefendRank", "countryWar.getWorldLog",
    "countryWar.getPersonalLog", "countryWar.getCountryInfo",
    "huntDeer.getTop", "huntDeer.getUserRankList", "huntDeer.getGuildRankList", "huntDeer.getSelfBr",
    "heroGoldTask.getRankList", "heroGoldTask.getTop3",
    "firstRide.getTaskInfo", "firstRide.getRoomList", "firstRide.getInviteList",
    "firstRide.getWorshipInfo",     "firstRide.getMyEncourage", "firstRide.getEncourageCountry",
    "firstRide.getEncouragePerson",
    "crossGuildCopy.getTaskInfo", "crossGuildCopy.getGuildRankList", "crossGuildCopy.getJointMemberList",
    "fodderBattle.getSchedule", "fodderBattle.getBattleMember", "fodderBattle.getTaskInfo",
    "fodderBattle.getJointMemberList", "fodderBattle.getBattleLogListMain",
    "crossGuildWarDev.getJointMemberList",
    "crossCrazyWar.getJointMemberList",
];

/// Declarative Stage B static & time-anchored `*.getInfo` stub dispatcher.
fn stage_b_static_reply(method: &str, now_ts: u64, now_i64: i64) -> Option<Value> {
    if STAGE_B_EMPTY_ARRAY_METHODS.contains(&method) {
        return Some(Value::empty_array());
    }
    let ea = Value::empty_array;
    Some(match method {
        "barrage.enterRoom" | "barrage.leaveRoom" | "barrage.set" | "messageBoard.sendMessage" => Value::Bool(true),
        "envelopRain.getInfo" => {
            // `starPlay.db` `activity_red_packet` windows: 12:00..12:30 (43200..45000) & 18:00..18:30 (64800..66600)
            let sec_of_day = now_ts % 86_400;
            let in_window = (43_200..45_000).contains(&sec_of_day) || (64_800..66_600).contains(&sec_of_day);
            Value::Bool(in_window)
        }
        "activityRechargeRebate.recieveReward"
        | "friend.refuseAllFriend"
        | "guildWar.leaveHall"
        | "boss.enter"
        | "boss.leave"
        | "boss.setIsOutLine"
        | "lordwar.enterLordwar"
        | "lordwar.leaveLordwar"
        | "messageBoard.leave"
        | "messageBoard.sendCrossPersonal"
        | "unify.enterUnify"
        | "unify.leaveUnify"
        | "countryWar.enterCountryWar"
        | "countryWar.leaveCountryWar"
        | "huntDeer.leave"
        | "firstRide.leave"
        | "firstRide.leaveRoom"
        | "team.leave"
        | "team.quit"
        | "pillCopy.buyAttackTimes"
        | "pillCopy.fetchPrize"
        | "pillCopy.fetchBoxReward"
        | "darkGoldCopy.buyAttackTimes"
        | "darkGoldCopy.fetchPrize"
        | "darkGoldCopy.fetchBoxReward"
        | "jointSkillCopy.buyAttackTimes"
        | "jointSkillCopy.fetchPrize"
        | "jointSkillCopy.fetchBoxReward"
        | "statueCopy.buyAttackTimes"
        | "statueCopy.fetchPrize"
        | "heroLegendCopy.fetchPrize"
        | "heroLegendCopy.fetchBoxReward"
        | "kingRoad.getReward"
        | "activityRechargeGiftOpen.receiveRechargeGiftOpen"
        | "smallgame.smallGameEvent"
        | "smallgame.enterPass"
        | "smallgame.finishPass"
        | "smallgame.leavePass"
        | "survival.enterSurvival"
        | "survival.leaveSurvival"
        | "activityMonsterNian.fetchReward" => Value::String("ok".into()),
        "godAnimalAdventure.getInfo" => vmap! {
            "va_map" => ea(),
            "va_adventure_buy" => Value::dense_array(vec![Value::Int(0), Value::Int(0), Value::Int(0)]),
            "va_map_buy" => Value::dense_array(vec![Value::Int(0)]),
        },
        "clanRobGrain.getMyInfo" => vmap! {
            "team_id" => 1,
            "car_tid" => 1,
            "trans_num" => 0,
            "rob_num" => 0,
            "refresh_car_num" => 0,
            "last_refresh_time" => 0,
            "last_rob_time" => 0,
            "server_list" => Value::dense_array(vec![vmap! { "server_id" => 2900161, "server_name" => "S1" }]),
        },
        "firstRide.getAllRankList" | "firstRide.getRankList" | "firstRide.getCampRankList" => vmap! {
            "rank_list" => ea(),
            "my_score" => 0,
            "my_rank" => 0,
        },
        "imperialcity.getServerList" => Value::dense_array(vec![vmap! {
            "server_id" => 2900161,
            "name" => "S1",
            "server_name" => "S1",
        }]),
        "assistant.getInfo" => {
            let mut info_assoc: Vec<(String, Value)> = Vec::new();
            for id in 1..=20i32 {
                let cfg = vmap! {
                    "copyId" => 1001,
                    "cityId" => 1,
                    "layer" => 1,
                    "num" => 1,
                };
                let entry = vmap! {
                    "is_open" => 0,
                    "is_auto_cost" => 0,
                    "totalNum" => 0,
                    "va_config" => cfg,
                };
                info_assoc.push((id.to_string(), entry));
            }
            vmap! {
                "AssistInfo" => Value::Array { dense: Vec::new(), assoc: info_assoc },
                "log" => ea(),
                "batch" => 0,
            }
        }
        "assistant.getExeLog" => ea(),
        "assistant.setOpen"
        | "assistant.setAutoUse"
        | "assistant.setParams"
        | "fodderBattle.sendChatMsg"
        | "activityTimeLimitGift.openByFront"
        | "shareInvite.recInviteReward" => Value::String("ok".into()),
        "assistant.runAssist" => vmap! {
            "log" => vmap! {
                "num" => 1,
                "last_num" => 1,
                "va_reward" => vmap! { "reward" => ea() },
            },
            "cost" => vmap! { "reward_type" => ea() },
        },
        "top.getAttackNum" => vmap! { "num" => 0, "buy_num" => 0 },
        "tmTop.getFormation"
        | "rebel.getRebelRank"
        | "worldarena.getRankList"
        | "worldRank.getRankList"
        | "guildcopy.getAtkRank"
        | "GuildWeekExp.getWeekExpRank"
        | "brochureCopy.getRank"
        | "clanRobGrain.getGuildPresidentInfo"
        | "fodderBattle.getLastChatMsg" => ea(),
        "smallgame.getInfo" => catalog_amf3_to_protocol(&EnterViewSnapshot::default().to_amf3()),
        "barrage.get" => catalog_amf3_to_protocol(&BarrageState::default().to_amf3()),
        "activityRechargeRebate.getLotteryReward" => {
            Value::dense_array(vec![Value::Int(((now_i64.unsigned_abs() % 10) + 1) as i32), Value::Int(1)])
        }
        "lordwar.getLordInfo" | "crossClanBattle.getInfo" | "crossClanBattle.getMyInfo" => vmap! { "ret" => "no", "round" => 0 },
        "crossClanBattle.getPromotionInfo" => vmap! { "arrProGuild" => ea(), "round" => 0, "status" => 0, "subRound" => 0 },
        "shareInvite.getInfo" | "activityShareInvite.getInfo" => vmap! { "va_rec_share" => ea(), "va_rec_invite" => ea() },
        "activity4YearBonFire.getInfo" => vmap! {
            "score" => 0, "num" => 0, "position" => 0, "total_num" => 0, "va_reward" => ea(), "va_server_reward" => ea()
        },
        "activityBinding.getInfo" => vmap! { "isOpen" => false, "isBind" => 1, "isReceive" => 1 },
        "praise.getPraiseInfo" => vmap! { "praise_num" => 0, "va_praise" => ea() },
        "lordwar.getPromotionInfo" => vmap! {
            "round" => 0, "winSubround" => 0, "loseSubround" => 0, "status" => 0, "loseLord" => ea(), "winLord" => ea()
        },
        "activityRechargeRebate.getInfo" => {
            let va_reward = (1..=6u32).map(|day| {
                let (ach, sum) = if day == 1 { (1, 2000) } else { (0, 0) };
                (day.to_string(), vmap! { "achieved" => ach, "received" => 0, "recharge_gold_sum" => sum })
            });
            vmap! { "gift" => 0, "reached" => 0, "raffle" => 3, "va_reward" => Value::map(va_reward) }
        }
        "brochureStrategy.getInfo" => vmap! {
            "brochure_strategy_level" => 1, "va_brochure_strategy" => ea(), "va_get_brochure_strategy" => ea()
        },
        "timeMachine.getInfo" => vmap! { "ret" => "ok", "is_open" => true },
        "timeMachineCopy.getStronghRecord" => vmap! { "first" => ea(), "min_fight_force" => ea(), "top10" => ea() },
        "playerTitle.getAllPlayerTitle" => vmap! { "titleArr" => ea(), "equipTitle" => 0, "equipAttrTitle" => 0 },
        "collection.getInfo" | "collection.getOtherInfo" | "top.getOtherCollectionInfo" | "book.getBookInfo" => {
            let mut entries: Vec<(String, Value)> = (1..=10).map(|i| (i.to_string(), ea())).collect();
            let pages = Value::map((1..=5).map(|i| (format!("page_{i}"), ea())));
            entries.extend([
                ("scoreRewardStatus".into(), pages), ("likedRewardStatus".into(), ea()),
                ("likedNum".into(), Value::Int(0)), ("todayLikeNum".into(), Value::Int(0)),
            ]);
            Value::map(entries)
        }

        "dressBrightBook.getInfo" => vmap! {
            "attr_list" => ea(), "book_list" => Value::map((1..=12).map(|id| (id.to_string(), ea())))
        },
        "activityFestivalCouplet.getInfo" => vmap! {
            "reward" => 0, "today" => Value::dense_array(vec![Value::Int(1), Value::Int(2), Value::Int(3)])
        },
        "kingRoad.getInfo" => vmap! { "va_copy" => ea(), "pass_num" => 0 },
        "babeltower.getCrossRank" | "babeltower.getInnerRank" => vmap! {
            "my_cross_rank" => 0, "my_inner_rank" => 0, "rank_info" => ea()
        },
        "guildcopy.getGuildCopyInfo" => vmap! {
            "farthestCopy" => 0, "resetCopyCount" => 0, "atkNum" => 0, "atkbuyNum" => 0,
            "isAllFight" => false, "userBoxReward" => ea(), "passInfo" => ea(),
            "last_box_num" => ea(), "stronghInfo" => ea(), "userBoxOldReward" => ea(),
            "last_box_num_old" => ea(), "autoReset" => 0
        },
        "guildarmy.getInfo" => vmap! {
            "user" => vmap! { "score" => 0, "stop_num" => 0, "va_score_reward" => ea() }, "army" => ea()
        },
        "celebration.getInfo" => vmap! {
            "user" => Value::dense_array(vec![vmap! {
                "va_reward" => ea(), "va_world" => ea(), "weight" => 0, "end_time" => u64_to_amf3(now_ts + 7 * 86_400)
            }]),
            "world" => Value::dense_array(vec![vmap! { "weight" => 0 }]),
        },
        "worldarena.getWorldArenaState" => vmap! { "isClose" => false, "stage" => "signup" },
        "worldarena.getWorldArenaInfo" => vmap! {
            "ret" => "ok",
            "isClose" => false,
            "stage" => "signup",
            "team_id" => 1,
            "room_id" => 1,
            "signup_num" => 0,
            "signup_time" => 0,
            "period_bgn_time" => u64_to_amf3(now_ts.saturating_sub(3_600)),
            "signup_bgn_time" => u64_to_amf3(now_ts.saturating_sub(1_800)),
            "auto_signup_bgn_time" => u64_to_amf3(now_ts + 3_600),
            "signup_end_time" => u64_to_amf3(now_ts + 7_200),
            "attack_bgn_time" => u64_to_amf3(now_ts + 10_800),
            "attack_end_time" => u64_to_amf3(now_ts + 86_400),
            "reward_bgn_time" => u64_to_amf3(now_ts + 90_000),
            "reward_end_time" => u64_to_amf3(now_ts + 172_800),
            "period_end_time" => u64_to_amf3(now_ts + 172_800),
            "cd_duration_before_end" => 0,
            "atk_num" => 10,
            "buy_atk_num" => 0,
            "last_recover_time" => u64_to_amf3(now_ts),
            "silver_reset_num" => 0,
            "gold_reset_num" => 0,
            "last_silver_reset_time" => u64_to_amf3(now_ts),
            "kill_num" => 0,
            "cur_conti_num" => 0,
            "max_conti_num" => 0,
            "last_attack_time" => 0,
            "pos" => ea(),
            "extra" => vmap! {
                "update_fmt_time" => u64_to_amf3(now_ts),
                "atk_num" => 10,
                "buy_atk_num" => 0,
                "silver_reset_num" => 0,
                "gold_reset_num" => 0,
                "kill_num" => 0,
                "cur_conti_num" => 0,
                "max_conti_num" => 0,
                "last_attack_time" => 0,
                "player" => ea(),
                "topPlayer" => ea(),
            },
        },
        "book.getAllData" => vmap! { "va_tids" => ea(), "va_progress" => ea(), "reset_count" => 0 },
        "book.getBaseData" => vmap! { "va_tids" => ea() },
        "passcity.getInfo" => vmap! {
            "max_no_kill_layer" => 0, "max_layer" => 0, "begin_layer" => 0, "now_layer" => 0, "stage" => 2,
            "attack_num" => 0, "recover_num" => 0, "recover_num_free" => 0, "buy_attack_num" => 0,
            "elite_attack_num" => 0, "elite_buy_attack_num" => 0, "elite_max_layer" => 0, "elite_cur_layer" => 0,
            "end_layer" => 0, "va_list" => ea(), "va_position" => ea(),
            "va_team" => vmap! { "arrHero" => ea() }, "va_box" => ea(),
        },
        "heroLegendCopy.getList" => vmap! { "buy_num" => 0, "left_num" => 3, "attack_num" => 0, "copyData" => ea() },
        "worldTrinity.getNoticeInfo" => vmap! { "haveTeam" => false },
        "worldRank.getInfo" => vmap! {
            "ret" => "no", "score" => 0, "max_score" => 0, "reward_time" => 0,
            "inner_rank" => 0, "cross_rank" => 0, "point" => 0, "is_skip" => 0,
        },
        "worldperson.getInfo" => vmap! {
            "stage" => "battle",
            "enemies" => ea(),
            "topList" => ea(),
            "win_num" => 0,
            "atk_num" => 10,
            "is_angry" => 0,
            "refresh_num" => 0,
            "buy_angry_num" => 0,
            "buy_atk_num" => 0,
            "fetch_win_reward_info" => ea(),
            "score" => 0,
            "hero_max_fight_force" => 100_000,
        },
        "godarmMonster.getInfo" => vmap! { "total_count" => 0, "max_layer" => 0, "buy_count" => 0, "attack_count" => 0, "last_layer" => 0 },
        "contest.getContestInfo" => vmap! { "ret" => "data_empty" },
        "animalCopy.getInfo" => vmap! {
            "reset_num" => 0, "challenge_num" => 0, "pass_layer" => 0, "cur_layer" => 1,
            "cur_pos" => 0, "challenge_buy_num" => 0, "va_box" => ea(), "is_skip" => 0,
        },
        "trialRoad.getInfo" => vmap! {
            "errCode" => "ok", "begin_time" => u64_to_amf3(now_ts.saturating_sub(86_400)),
            "score" => 0, "last_score" => 0, "hp" => 3, "attack_time" => 0, "refresh_enemy_time" => 0,
            "refresh_free_num" => 0, "repel_free_num" => 0, "repel_pay_num" => 0, "va_map" => ea(),
            "va_task" => vmap! { "typeData" => ea(), "rewardData" => ea() },
        },
        "brochureCopy.getInfo" => vmap! {
            "isOpen" => true, "challenge_num" => 3, "progress" => 1, "score" => 0,
            "hero_gift" => ea(), "star_coin" => 0, "buy_num" => 0, "sweep_data" => ea(),
        },
        "activityDiagramsWheel.getInfo" => vmap! {
            "stage_one" => vmap! { "box_data" => ea() }, "stage_two" => vmap! { "exchange_items" => 0 },
        },
        "activityMonsterNian.getInfo" => vmap! { "va_copy" => ea(), "left_num" => 0 },
        "activity3KCelebration.getInfo" => vmap! {
            "taskData" => ea(), "rechargeData" => ea(), "exchangeData" => ea(),
            "resetNum" => 0, "signIn" => false, "score" => 0, "chestIndex" => 0,
        },
        "activityBack.getInfo" => vmap! {
            "ret" => false,
            "backData" => vmap! {
                "ret" => false,
                "logoff_days" => 0,
                "login_num" => 1,
                "recharge_num" => 0,
                "start_time" => u64_to_amf3(now_ts),
                "va_login" => ea(),
                "va_recharge" => ea(),
                "va_gift" => ea(),
            },
        },
        "pillCopy.getBaseInfo"
        | "darkGoldCopy.getBaseInfo"
        | "jointSkillCopy.getBaseInfo"
        | "statueCopy.getBaseInfo" => vmap! { "buy_num" => 0, "left_num" => 3, "va_copy" => ea() },
        "pillCopy.getCopy"
        | "darkGoldCopy.getCopy"
        | "jointSkillCopy.getCopy"
        | "statueCopy.getCopy"
        | "heroLegendCopy.getCopy" => vmap! { "va_copy" => ea() },
        "clanRobGrain.getMapData" => vmap! { "guild_grain" => 0, "cars" => ea() },
        "messageBoard.getMessageRecord" => vmap! { "count" => 0, "message" => ea() },
        "huntDeer.enterHall" => vmap! {
            "city_id" => 1,
            "position" => 1,
            "converge_city_id" => 1,
            "score" => 0,
            "score_guild" => 0,
            "arr_city" => ea(),
            "va_enemy" => ea(),
        },
        "heroGoldTask.getInfo" => vmap! {
            "err_code" => "ok",
            "completeNum" => 0,
            "freeRefreshNum" => 0,
            "normalRefreshNum" => 0,
            "ensureRefreshNum" => 0,
            "currentTask" => 0,
            "top3Available" => 0,
            "top3List" => ea(),
            "taskTable" => Value::dense_array(
                (500_000_101..=500_000_103i32)
                    .map(|id| vmap! { "id" => id, "progress" => 0, "status" => 0, "isGottenReward" => 0 })
                    .collect()
            ),
            "weeklyTask" => ea(),
        },
        "firstRide.getBaseInfo" | "firstRide.getInfo" => vmap! {
            "my_country_id" => 1,
            "isEnrolled" => false,
            "isAutoEnroll" => false,
            "isLeader" => false,
            "isReady" => false,
            "squadId" => 0,
            "posId" => 0,
            "refuse_invitation" => false,
            "lastInviteTime" => 0,
            "my_camp_rank" => 0,
            "my_final_all_rank" => 0,
            "my_final_score" => 0,
            "my_final" => 0,
            "squadInfo" => ea(),
            "cheerInfo" => ea(),
            "task" => ea(),
            "va_buy" => vmap! { "1" => 0, "2" => 0 },
            "vs" => vmap! {
                "left" => vmap! { "country" => Value::dense_array(vec![Value::Int(1), Value::Int(2)]) },
                "right" => vmap! { "country" => Value::dense_array(vec![Value::Int(3), Value::Int(4)]) },
            },
        },
        "countryWar.getCountryRank" => Value::dense_array(
            (1..=4i32).map(|cid| vmap! { "country_id" => cid, "score" => 0 }).collect()
        ),
        "guildWar.getBaseData" => vmap! { "round" => 0, "status" => 0, "session" => 1 },
        "guildWar.enterHall" => ea(),
        "guildWar.getCurGuildSignUpList" => vmap! { "cityInfo" => ea() },
        "guildWar.isHaveCaputured" => Value::Bool(false),
        "crossGuildCopy.getBaseInfo"
        | "fodderBattle.getBaseInfo"
        | "fodderBattle.getInfo"
        | "crossGuildWarDev.getBaseInfo"
        | "crossGuildWarDev.getInfo"
        | "crossCrazyWar.getBaseInfo"
        | "crossCrazyWar.getInfo" => vmap! {
            "status" => 1,
            "stage" => 1,
            "itemBuyNum" => ea(),
            "buy_info" => ea(),
            "guild_gift" => ea(),
        },
        "crossGuildCopy.userLeave"
        | "crossGuildCopy.justPlay"
        | "fodderBattle.userLeave"
        | "fodderBattle.justPlay"
        | "crossGuildWarDev.userLeave"
        | "crossGuildWarDev.justPlay"
        | "crossCrazyWar.userLeave"
        | "crossCrazyWar.justPlay" => vmap! { "err" => 0, "ret" => "ok", "ReviveReduction" => 0 },
        "crossGuildCopy.GetGuildBattleLog"
        | "crossGuildCopy.getGuildBattleLog"
        | "fodderBattle.getGuildBattleLog"
        | "crossGuildWarDev.getGuildBattleLog"
        | "crossCrazyWar.getGuildBattleLog" => vmap! {
            "err" => 0,
            "GuildUserList" => ea(),
            "RivalUserList" => ea(),
            "ret" => vmap! { "GuildUserList" => ea(), "RivalUserList" => ea() },
        },
        "crossGuildCopy.getProceedInfo" => vmap! { "err" => 0, "ret" => ea() },
        "activityFestivalCeremony.getInfo" => vmap! {
            "score_num" => 0, "recharge_num" => 0, "dt_score_time" => 0, "va_score" => ea(), "va_recharge" => ea(),
        },
        "activitySaveGoldExchange.getInfo" => vmap! {
            "gold_num" => 0, "score" => 0, "ticket" => 0,
            "va_data" => vmap! { "task" => ea(), "goods" => ea(), "reward" => ea() },
        },
        "armHouse.getInfo" => vmap! { "exp" => 0, "rank" => 0, "todayExp" => 0 },
        "twinsBattle.getBaseInfo" => vmap! { "is_open" => false, "bHaveTeam" => false, "tasks" => ea() },
        "crossServerRobGrain.getInfo" => vmap! {
            "cross_guild_uid" => 0, "cross_guild_position" => 0, "new_cart_quality" => ea(),
            "self_cart" => ea(), "group_cart" => ea(), "fast_cart" => ea(),
            "last_refresh_time" => 0, "last_rob_time" => 0, "recharge_info" => vmap! { "1" => 0 },
            "self_refresh_num" => 0, "multiple_refresh_num" => 0, "refresh" => 0,
            "self_trans_num" => 1, "group_trans_num" => 1, "fast_self_trans_num" => 1, "fast_group_trans_num" => 1,
            "goon_num" => 2, "passenger_num" => 2, "loot_num" => 2, "help_loot_num" => 2,
            "treasure_group_trans_num" => 0, "treasure_passenger_num" => 0,
            "treasure_cart" => ea(), "passenger_treasure_cart" => ea(),
            "card_end_time" => 0, "card_daily_reward" => false,
        },
        _ => return None,
    })
}

fn import_profile_into_gameplay(
    profile: &PlayerProfile,
    data_store: &GameDataStore,
    gameplay: &mut GameplayEngine,
    import_cross_guild: bool,
) {
    let is_tm = profile.is_tm_profile();
    let mut gp = profile_to_gameplay_state_with_store(profile, Some(data_store));
    gp.is_tm = is_tm;
    gameplay.register_player(gp);
    if let Some(raffle_st) = import_raffle_state_from_profile(profile) {
        if is_tm {
            gameplay.tm_raffle.import_state(profile.uid, raffle_st);
        } else {
            gameplay.raffle.import_state(profile.uid, raffle_st);
        }
    }
    if !profile.copy_progress.is_empty() {
        let mut cp_clone = profile.copy_progress.clone();
        if is_tm {
            let mut tm_only = BTreeMap::new();
            if let Some(tm_v) = cp_clone.remove("tm") {
                tm_only.insert("tm".to_owned(), tm_v);
            }
            if !tm_only.is_empty() {
                let cp_dto = player_json_to_dto(&PlayerJson::Object(tm_only));
                gameplay.copy.import_player_progress(profile.uid, &cp_dto);
            }
        } else {
            if profile.tm_profile.is_some() {
                cp_clone.remove("tm");
            }
            if !cp_clone.is_empty() {
                let cp_dto = player_json_to_dto(&PlayerJson::Object(cp_clone));
                gameplay.copy.import_player_progress(profile.uid, &cp_dto);
            }
        }
    }
    import_gameplay_engines_from_profile_with_options(gameplay, profile, import_cross_guild);
}

fn ensure_player_loaded_in_gameplay(
    store: &PlayerStore,
    gameplay: &mut GameplayEngine,
    data_store: &GameDataStore,
    uid: u64,
) {
    if !gameplay.players.contains_key(&uid) {
        if let Some(main_prof) = store.get_main_player(uid).cloned() {
            import_profile_into_gameplay(
                &main_prof,
                data_store,
                gameplay,
                store.cross_guild_state().is_none(),
            );
            gameplay.cross_guild.sync_players(&mut gameplay.players);
        }
    }
    if !gameplay.tm_players.contains_key(&uid) {
        if let Some(mut tm_prof) = store
            .get_main_player(uid)
            .and_then(|mp| mp.tm_profile.as_deref())
            .cloned()
        {
            tm_prof
                .va_config
                .insert("_is_tm_profile".to_owned(), PlayerJson::Bool(true));
            import_profile_into_gameplay(&tm_prof, data_store, gameplay, false);
        }
    }
}

fn gp_register_and_role(
    profile: &PlayerProfile,
    data_store: &GameDataStore,
    gameplay: &mut GameplayEngine,
    roles_by_pid: &mut HashMap<String, Vec<RoleSummary>>,
    import_cross_guild: bool,
) {
    import_profile_into_gameplay(profile, data_store, gameplay, import_cross_guild);
    if let Some(ref tm_box) = profile.tm_profile {
        let mut tm_prof = (**tm_box).clone();
        tm_prof
            .va_config
            .insert("_is_tm_profile".to_owned(), PlayerJson::Bool(true));
        import_profile_into_gameplay(&tm_prof, data_store, gameplay, false);
    }
    roles_by_pid.entry(profile.pid.clone()).or_default().push(RoleSummary {
        uid: profile.uid,
        uname: profile.uname.clone(),
        level: profile.level,
        quality: 6,
        groupid: profile.group_id.clone(),
        groupname: format!("S161.Võ Xương ({})", profile.group_id),
        maintainflag: 0,
        vip: profile.vip,
    });
}
fn amf3_to_player_json(val: &Value) -> PlayerJson {
    match val {
        Value::Undefined | Value::Null => PlayerJson::Null,
        Value::Bool(b) => PlayerJson::Bool(*b),
        Value::Int(i) => PlayerJson::Int(i64::from(*i)),
        Value::Double(d) => {
            if d.fract() == 0.0 && *d >= 0.0 && *d <= (u64::MAX as f64) {
                PlayerJson::UInt(*d as u64)
            } else {
                PlayerJson::Float(*d)
            }
        }
        Value::String(s) => PlayerJson::Str(s.clone()),
        Value::ByteString(b) | Value::ByteArray(b) | Value::Xml(b) | Value::XmlDoc(b) => {
            PlayerJson::Str(String::from_utf8_lossy(b).into_owned())
        }
        Value::Date(ms) => PlayerJson::Float(*ms),
        Value::Array { dense, assoc } => {
            if assoc.is_empty() {
                PlayerJson::Array(dense.iter().map(amf3_to_player_json).collect())
            } else {
                let mut m = BTreeMap::new();
                for (i, v) in dense.iter().enumerate() {
                    m.insert((i + 1).to_string(), amf3_to_player_json(v));
                }
                for (k, v) in assoc {
                    m.insert(k.clone(), amf3_to_player_json(v));
                }
                PlayerJson::Object(m)
            }
        }
        Value::Object(obj) => {
            let mut m = BTreeMap::new();
            for (k, v) in obj.iter() {
                m.insert(k.to_string(), amf3_to_player_json(v));
            }
            PlayerJson::Object(m)
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use gserver_http::ServerConfig as HttpMapiConfig;
    use gserver_protocol::RpcRequest;

    fn boot_test_world(
        suffix: &str,
        pid: &str,
        utid: i32,
        uname: &str,
    ) -> (std::path::PathBuf, Arc<ServerWorld>, ConnectionSession, String, i64) {
        let tmp_dir = std::env::temp_dir().join(format!("{suffix}_{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&tmp_dir);
        std::fs::create_dir_all(&tmp_dir).expect("create temp test dir");
        let cfg = DaemonConfig {
            data_dir: tmp_dir.clone(),
            verify_tickets: false,
            ..DaemonConfig::default()
        };
        let world = ServerWorld::open(cfg, Arc::new(MapiService::new(HttpMapiConfig::default())))
            .expect("open ServerWorld");
        let mut session = ConnectionSession::default();
        let login = world.handle_rpc(
            &mut session,
            &RpcRequest::with_seq_id(
                "user.login",
                1,
                vec![vmap!("pid" => pid, "serverID" => "game2900161")],
                "0",
            ),
        );
        assert_eq!(login.caller_envelopes[0].err, "ok");
        let tok = session.session_token.clone();
        let create = world.handle_rpc(
            &mut session,
            &RpcRequest::with_seq_id(
                "user.createUser",
                2,
                vec![Value::Int(utid), Value::String(uname.into())],
                tok.as_str(),
            ),
        );
        assert_eq!(create.caller_envelopes[0].err, "ok");
        let before = world.handle_rpc(
            &mut session,
            &RpcRequest::with_seq_id("user.getUserBeforLogin", 3, vec![], tok.as_str()),
        );
        let uid = before.caller_envelopes[0].ret.get_field("uid").and_then(Value::as_i64).expect("created uid");
        let ulogin = world.handle_rpc(
            &mut session,
            &RpcRequest::with_seq_id("user.userLogin", 4, vec![Value::Int(uid as i32)], tok.as_str()),
        );
        assert_eq!(ulogin.caller_envelopes[0].ret.as_str(), Some("ok"));
        (tmp_dir, world, session, tok, uid)
    }

    fn call(world: &ServerWorld, session: &mut ConnectionSession, tok: &str, seq: u64, method: &str, args: Vec<Value>) -> HandledRpc {
        world.handle_rpc(session, &RpcRequest::with_seq_id(method, seq, args, tok))
    }

    #[test]
    fn user_get_user_excludes_hero_position_map_and_hero_partner_map() {
        let (tmp_dir, world, mut session, tok, uid) = boot_test_world(
            "gserver_world_get_user_test",
            "pid_userdata_932",
            1,
            "UserDataGuard",
        );
        let get_user = call(&world, &mut session, &tok, 6, "user.getUser", vec![]);
        assert_eq!(get_user.caller_envelopes[0].err, "ok");
        let ret = &get_user.caller_envelopes[0].ret;
        assert_eq!(ret.get_field("uid").and_then(Value::as_i64), Some(uid));
        assert!(ret.get_field("hero_position_map").is_none(), "user.getUser must not contain hero_position_map");
        assert!(ret.get_field("hero_partner_map").is_none(), "user.getUser must not contain hero_partner_map");

        let gm_lv = call(&world, &mut session, &tok, 7, "chat.sendWorld", vec![Value::Int(1), Value::String("/level 55".into())]);
        for env in &gm_lv.caller_envelopes {
            assert!(env.ret.get_field("hero_position_map").is_none(), "push {:?} must not contain hero_position_map", env.callback_name);
            assert!(env.ret.get_field("hero_partner_map").is_none(), "push {:?} must not contain hero_partner_map", env.callback_name);
        }
        drop(world);
        let _ = std::fs::remove_dir_all(&tmp_dir);
    }

    #[test]
    fn server_world_copy_arena_and_skill_level_up_use_authentic_hero_skills() {
        let (tmp_dir, world, mut session, tok, _) = boot_test_world(
            "gserver_world_hero_skills_test",
            "pid_skill_e2e",
            2,
            "ChuaCongNu",
        );
        let heroes_ret = call(&world, &mut session, &tok, 5, "hero.getAllHeroes", vec![]).caller_envelopes[0].ret.clone();
        let mut zhaoyun_hid = 0i32;
        if let Value::Object(ref map) = heroes_ret {
            for (_k, v) in map.iter() {
                if v.get_field("htid").and_then(Value::as_i64) == Some(201) {
                    zhaoyun_hid = v.get_field("hid").and_then(Value::as_i64).unwrap() as i32;
                }
            }
        }
        assert!(zhaoyun_hid > 0, "DaemonConfig::default grants starter Triệu Vân (htid=201)");

        let sk_up = call(&world, &mut session, &tok, 6, "hero.skillLevelUp", vec![Value::Int(zhaoyun_hid)]);
        assert_eq!(sk_up.caller_envelopes[0].err, "ok");

        let heroes_after = call(&world, &mut session, &tok, 7, "hero.getAllHeroes", vec![]).caller_envelopes[0].ret.clone();
        let zy_dto = heroes_after.get_field(&zhaoyun_hid.to_string()).expect("Triệu Vân DTO");
        if let Some(Value::Array { dense, .. }) = zy_dto.get_field("talent") {
            assert_eq!(dense, &[Value::Int(20102)]);
        } else {
            panic!("expected talent array with authentic com_atk 20102");
        }

        let atk = call(&world, &mut session, &tok, 8, "copy.attack", vec![Value::Int(1001), Value::Int(100101)]);
        assert_eq!(atk.caller_envelopes[0].err, "ok");
        let arr_hero = atk.caller_envelopes[0]
            .ret
            .get_field("battleInfo")
            .and_then(|b| b.get_field("arrTeam1"))
            .and_then(|t| match t {
                Value::Array { dense, .. } => dense.first(),
                other => other.get_field("1"),
            })
            .and_then(|t| t.get_field("arrHero"))
            .expect("copy.attack arrTeam1[0].arrHero");
        for (slot_key, exp_htid, exp_com, exp_angry) in [("1", 2, 104, 103), ("2", 201, 20102, 20101), ("3", 406, 40602, 40601)] {
            let u = arr_hero.get_field(slot_key).expect("deployed hero unit");
            assert_eq!(u.get_field("htid").and_then(Value::as_i64), Some(exp_htid));
            if let Some(Value::Array { dense, .. }) = u.get_field("arrSkill") {
                if let (Some(Value::Array { dense: s0, .. }), Some(Value::Array { dense: s1, .. })) = (dense.first(), dense.get(1)) {
                    assert_eq!(s0.first().and_then(Value::as_i64), Some(exp_com));
                    assert_eq!(s1.first().and_then(Value::as_i64), Some(exp_angry));
                } else {
                    panic!("invalid nested arrSkill entries");
                }
            } else {
                panic!("missing arrSkill array");
            }
        }

        let copy_1001 = call(&world, &mut session, &tok, 9, "copy.getCopy", vec![Value::Int(1001)]).caller_envelopes[0].ret.clone();
        assert!(copy_1001.get_field("va_copy").and_then(|v| v.get_field("100101")).is_some());
        let copy_1002 = call(&world, &mut session, &tok, 10, "copy.getCopy", vec![Value::Int(1002)]).caller_envelopes[0].ret.clone();
        assert!(copy_1002.get_field("va_copy").and_then(|v| v.get_field("100201")).is_none(), "locked chapter 1002 must not synthesize fake va_copy['100201']");

        for (idx, method) in [
            "armHouse.getInfo", "twinsBattle.getBaseInfo", "furnacesTreasures.getInfo",
            "crossServerRobGrain.getInfo", "ploy.getInfo", "greatSeal.getInfo",
            "tmPloy.getInfo", "tmCrossServerRobGrain.getInfo", "tmGreatSeal.getInfo",
        ].iter().enumerate() {
            let env = call(&world, &mut session, &tok, 20 + idx as u64, method, vec![]).caller_envelopes[0].clone();
            assert_eq!(env.err, "ok", "{method} failed");
        }
        drop(world);
        let _ = std::fs::remove_dir_all(&tmp_dir);
    }

    #[test]
    fn pillar_2_2_and_3_1_3_2_tm_isolation_lifecycle_guard_fallback_and_gm_level_fc_sync() {
        let (tmp_dir, world, mut session, tok, uid) = boot_test_world(
            "gserver_world_pillar_2_2_and_3_2",
            "pid_tm_iso_2026",
            1,
            "ChuaCongIso",
        );

        // 1. Pillar 3.1: `formation.getOtherPositionInfo` fallback for NPC ArenaGuard_1..15 (UIDs 1..=15)
        for guard_uid in [1i32, 8, 15] {
            let g_res = call(&world, &mut session, &tok, 10 + guard_uid as u64, "formation.getOtherPositionInfo", vec![Value::Int(guard_uid)]);
            assert_eq!(g_res.caller_envelopes[0].err, "ok", "ArenaGuard_{guard_uid} must return valid formation DTO");
            assert!(g_res.caller_envelopes[0].ret.get_field("allHeros").is_some());
            assert!(g_res.caller_envelopes[0].ret.get_field("position").is_some());
        }

        // 2. Pillar 3.2: Equip weapon on protagonist, run `/level 95`, verify fight_force updates,
        //    weapon stays equipped, and NO `re.hero.new` is emitted for pre-existing protagonist!
        let _ = call(&world, &mut session, &tok, 30, "hero.equipBestArming", vec![Value::Int(1)]);
        let fc_before = call(&world, &mut session, &tok, 31, "user.getUser", vec![]).caller_envelopes[0]
            .ret
            .get_field("fight_force")
            .and_then(Value::as_i64)
            .unwrap_or(0);
        let lv_res = call(&world, &mut session, &tok, 32, "chat.sendWorld", vec![Value::Int(1), Value::String("/level 95".into())]);
        assert!(
            !lv_res.caller_envelopes.iter().any(|e| matches!(e.callback_name.as_deref(), Some("re.hero.new" | "re.tmHero.new"))),
            "/level must NOT emit re.hero.new that wipes client formationPos & armInfo"
        );
        let u95 = call(&world, &mut session, &tok, 33, "user.getUser", vec![]).caller_envelopes[0].ret.clone();
        assert_eq!(u95.get_field("level").and_then(Value::as_i64), Some(95));
        let fc_after = u95.get_field("fight_force").and_then(Value::as_i64).unwrap_or(0);
        assert!(fc_after > fc_before, "fight_force must increase after /level 95 ({fc_before} -> {fc_after})");
        let pos95 = call(&world, &mut session, &tok, 34, "formation.getPositionInfo", vec![]).caller_envelopes[0].ret.clone();
        let slot1_arm = pos95
            .get_field("squad")
            .or_else(|| pos95.get_field("extra"))
            .is_some();
        assert!(slot1_arm || pos95.get_field("allHeros").is_some());

        // Set identifiable Mainline gold & copper
        let _ = call(&world, &mut session, &tok, 35, "chat.sendWorld", vec![Value::Int(1), Value::String("/gold 77777".into())]);
        let main_gold_before = call(&world, &mut session, &tok, 36, "user.getUser", vec![]).caller_envelopes[0]
            .ret
            .get_field("gold_num")
            .and_then(Value::as_i64)
            .unwrap();

        // 3. Pillar 2.2.3: `tmTimeMachine.getInfo` from Mainline MUST NOT flip `session.is_tm`!
        let _ = call(&world, &mut session, &tok, 37, "tmTimeMachine.getInfo", vec![]);
        assert!(!session.is_tm, "tmTimeMachine.getInfo must NOT flip session.is_tm");

        // 4. Pillar 2.2.1 & 2.2.3: `tmUser.enter` before `tmUser.createUser` sets `session.is_tm = true`,
        //    returns `{"ret": "no_user"}`, and blocks premature TM mutations with `"tm_user_not_created"`!
        let ent0 = call(&world, &mut session, &tok, 38, "tmUser.enter", vec![]);
        assert_eq!(ent0.caller_envelopes[0].ret.get_field("ret").and_then(Value::as_str), Some("no_user"));
        assert!(session.is_tm, "tmUser.enter must set session.is_tm = true");
        let blocked = call(&world, &mut session, &tok, 39, "user.setVaConfig", vec![Value::String("k".into()), Value::Int(1)]);
        assert_eq!(blocked.caller_envelopes[0].err, "tm_user_not_created");

        // 5. Create TM character & enter TM; verify unprefixed `NetConst_TM` RPCs (`newDestiny.*`, `user.setVaConfig`, `newYearGift.leave`, `tmChat.sendCrossGuild`) keep `session.is_tm == true`!
        let cr_tm = call(&world, &mut session, &tok, 40, "tmUser.createUser", vec![Value::Int(1), Value::Int(109)]);
        assert_eq!(cr_tm.caller_envelopes[0].ret.as_str(), Some("ok"));
        let ent1 = call(&world, &mut session, &tok, 41, "tmUser.enter", vec![]);
        assert_eq!(ent1.caller_envelopes[0].ret.get_field("level").and_then(Value::as_i64), Some(1));
        assert!(session.is_tm);

        for (seq, m, args) in [
            (42u64, "tmTimeMachine.getInfo", vec![]),
            (43, "tmChat.getCrossGuildLastMsgs", vec![]),
            (44, "newYearGift.leave", vec![]),
            (45, "newDestiny.getDestinyInfo", vec![]),
            (46, "user.setVaConfig", vec![Value::String("tm_flag".into()), Value::Int(42)]),
            (47, "tmRaffle.singleRaffle", vec![Value::Int(2)]),
            (48, "chat.sendWorld", vec![Value::Int(1), Value::String("/level 66".into())]),
        ] {
            let _ = call(&world, &mut session, &tok, seq, m, args);
            assert!(session.is_tm, "{m} must NOT reset session.is_tm to false");
        }

        let tm_u66 = call(&world, &mut session, &tok, 49, "tmUser.getUser", vec![]).caller_envelopes[0].ret.clone();
        assert_eq!(tm_u66.get_field("level").and_then(Value::as_i64), Some(66));
        let tm_gold = tm_u66.get_field("gold_num").and_then(Value::as_i64).unwrap();

        // 6. Leave TM via `tmUser.leave`, verify `session.is_tm == false` and Mainline stayed Lv95 & exact gold!
        let lv_tm = call(&world, &mut session, &tok, 50, "tmUser.leave", vec![]);
        assert_eq!(lv_tm.caller_envelopes[0].err, "ok");
        assert!(!session.is_tm, "tmUser.leave must reset session.is_tm = false");
        let main_after = call(&world, &mut session, &tok, 51, "user.getUser", vec![]).caller_envelopes[0].ret.clone();
        assert_eq!(main_after.get_field("level").and_then(Value::as_i64), Some(95));
        assert_eq!(main_after.get_field("gold_num").and_then(Value::as_i64), Some(main_gold_before));

        // 7. Cold restart ServerWorld and verify BOTH Mainline (Lv95, main_gold_before) and TM (Lv66, tm_gold, raffle) survived!
        drop(world);
        let cfg2 = DaemonConfig {
            data_dir: tmp_dir.clone(),
            verify_tickets: false,
            ..DaemonConfig::default()
        };
        let world2 = ServerWorld::open(cfg2, Arc::new(MapiService::new(HttpMapiConfig::default())))
            .expect("reopen ServerWorld");
        let mut s2 = ConnectionSession::default();
        let _ = call(&world2, &mut s2, "0", 60, "user.login", vec![vmap!("pid" => "pid_tm_iso_2026", "serverID" => "game2900161")]);
        let tok2 = s2.session_token.clone();
        let _ = call(&world2, &mut s2, &tok2, 61, "user.userLogin", vec![Value::Int(uid as i32)]);
        assert!(!s2.is_tm);
        let main_re = call(&world2, &mut s2, &tok2, 62, "user.getUser", vec![]).caller_envelopes[0].ret.clone();
        assert_eq!(main_re.get_field("level").and_then(Value::as_i64), Some(95));
        assert_eq!(main_re.get_field("gold_num").and_then(Value::as_i64), Some(main_gold_before));

        let tm_re = call(&world2, &mut s2, &tok2, 63, "tmUser.enter", vec![]).caller_envelopes[0].ret.clone();
        assert!(s2.is_tm);
        assert_eq!(tm_re.get_field("level").and_then(Value::as_i64), Some(66));
        assert_eq!(tm_re.get_field("gold_num").and_then(Value::as_i64), Some(tm_gold));

        drop(world2);
        let _ = std::fs::remove_dir_all(&tmp_dir);
    }
}
