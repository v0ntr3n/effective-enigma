//! Embedded local SQLite (`rusqlite` bundled) persistence backend for `gserver-player`.
//!
//! Uses a **Single-Writer Group-Commit** worker thread over a bounded `mpsc` channel
//! (`BEGIN IMMEDIATE ... COMMIT` batching) paired with proactive `PRAGMA wal_checkpoint(TRUNCATE)`
//! every 1,000 writes (and on shutdown) so concurrent callers experience `0 SQLITE_BUSY` errors
//! while keeping `.db-wal` strictly bounded well below 32 MiB.

use std::collections::BTreeMap;
use std::fs;
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicU64, Ordering};
use std::sync::mpsc::{self, Receiver, RecvTimeoutError, SyncSender, TryRecvError};
use std::sync::{Arc, Mutex};
use std::thread::{self, JoinHandle};
use std::time::{Duration, Instant};

use rusqlite::{params, Connection, OpenFlags};

use crate::error::{PlayerError, Result};
use crate::json::JsonValue;
use crate::models::{Account, PlayerProfile};

const WRITE_QUEUE_CAPACITY: usize = 2_048;
const GROUP_COMMIT_MAX_BATCH: usize = 128;
const GROUP_COMMIT_WINDOW: Duration = Duration::from_millis(5);
const WAL_CHECKPOINT_INTERVAL_OPS: u64 = 1_000;
const WAL_SIZE_CHECK_INTERVAL_OPS: u64 = 128;
const WAL_PROACTIVE_TRUNCATE_BYTES: u64 = 8 * 1024 * 1024;
const SQLITE_JOURNAL_SIZE_LIMIT_BYTES: i64 = 16 * 1024 * 1024;

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PlayerRankRow {
    pub uid: u64,
    pub pid: String,
    pub group_id: String,
    pub uname: String,
    pub level: u32,
    pub vip: u32,
    pub fight_force: u64,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct EventCatalogRow {
    pub event_key: String,
    pub bucket: String,
    pub duration_days: u32,
    pub version: u64,
    pub enabled: bool,
    pub csv_data: String,
}

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct GroupCommitStats {
    pub total_write_ops: u64,
    pub total_commit_batches: u64,
    pub total_wal_checkpoints: u64,
}

#[derive(Default)]
struct SharedStats {
    total_write_ops: AtomicU64,
    total_commit_batches: AtomicU64,
    total_wal_checkpoints: AtomicU64,
}

struct AccountRow {
    pid: String,
    username: String,
    payload: String,
    now_ts: u64,
}

struct PlayerRow {
    uid: u64,
    pid: String,
    group_id: String,
    uname: String,
    level: u32,
    vip: u32,
    fc: u64,
    revision: u64,
    payload: String,
    now_ts: u64,
}

enum WriteOp {
    UpsertAccount(AccountRow),
    UpsertPlayer(PlayerRow),
    UpsertPlayersBatch(Vec<PlayerRow>),
    UpsertCharacterAndAccount {
        player: PlayerRow,
        account: AccountRow,
        next_uid: String,
        now_ts: u64,
    },
    BulkMigrate {
        accounts: Vec<AccountRow>,
        players: Vec<PlayerRow>,
        cross_guild: Option<String>,
        next_uid: String,
        now_ts: u64,
    },
    SetKv {
        key: String,
        payload: String,
        now_ts: u64,
    },
    UpsertEventCatalog {
        row: EventCatalogRow,
        now_ts: u64,
    },
    BulkUpsertEventsCatalog {
        rows: Vec<EventCatalogRow>,
        now_ts: u64,
    },
}

impl WriteOp {
    fn op_weight(&self) -> u64 {
        match self {
            Self::UpsertAccount(_)
            | Self::UpsertPlayer(_)
            | Self::SetKv { .. }
            | Self::UpsertEventCatalog { .. } => 1,
            Self::UpsertPlayersBatch(rows) => rows.len().max(1) as u64,
            Self::UpsertCharacterAndAccount { .. } => 3,
            Self::BulkMigrate {
                accounts, players, ..
            } => (accounts.len() + players.len() + 2) as u64,
            Self::BulkUpsertEventsCatalog { rows, .. } => rows.len().max(1) as u64,
        }
    }
}

struct WriteJob {
    op: WriteOp,
    reply: SyncSender<Result<()>>,
}

enum DbRequest {
    Write(Box<WriteJob>),
    CountRows(SyncSender<Result<(usize, usize)>>),
    LoadAllAccounts(SyncSender<Result<BTreeMap<String, Account>>>),
    LoadAllPlayers(SyncSender<Result<BTreeMap<u64, PlayerProfile>>>),
    GetKv {
        key: String,
        reply: SyncSender<Result<Option<String>>>,
    },
    CountEventsCatalog(SyncSender<Result<usize>>),
    LoadAllEventsCatalog(SyncSender<Result<Vec<EventCatalogRow>>>),
    QueryTopPlayers {
        limit: usize,
        reply: SyncSender<Result<Vec<PlayerRankRow>>>,
    },
    CheckpointTruncate(SyncSender<Result<(i64, i64, i64)>>),
    Shutdown,
}

pub struct TursoDb {
    path: PathBuf,
    wal_path: PathBuf,
    tx: SyncSender<DbRequest>,
    stats: Arc<SharedStats>,
    worker: Mutex<Option<JoinHandle<()>>>,
}

fn db_err(ctx: &str, err: impl std::fmt::Display) -> PlayerError {
    PlayerError::Database(format!("{ctx}: {err}"))
}

fn account_to_row(acc: &Account, now_ts: u64) -> AccountRow {
    AccountRow {
        pid: acc.pid.clone(),
        username: acc.username.clone(),
        payload: acc.to_json().to_json_string(),
        now_ts,
    }
}

fn player_to_row(p: &PlayerProfile, now_ts: u64) -> PlayerRow {
    PlayerRow {
        uid: p.uid,
        pid: p.pid.clone(),
        group_id: p.group_id.clone(),
        uname: p.uname.clone(),
        level: p.level,
        vip: p.vip,
        fc: p.fc,
        revision: p.revision,
        payload: p.to_storage_json().to_json_string(),
        now_ts,
    }
}

fn wal_sidecar_path(db_path: &Path) -> PathBuf {
    let mut os = db_path.as_os_str().to_os_string();
    os.push("-wal");
    PathBuf::from(os)
}

impl TursoDb {
    pub fn open(path: impl AsRef<Path>) -> Result<Self> {
        let path = path.as_ref().to_path_buf();
        if let Some(parent) = path.parent() {
            fs::create_dir_all(parent)?;
        }
        let wal_path = wal_sidecar_path(&path);
        let (tx, rx) = mpsc::sync_channel::<DbRequest>(WRITE_QUEUE_CAPACITY);
        let (ready_tx, ready_rx) = mpsc::sync_channel::<Result<()>>(1);
        let stats = Arc::new(SharedStats::default());
        let worker_stats = Arc::clone(&stats);
        let worker_path = path.clone();
        let worker_wal_path = wal_path.clone();

        let handle = thread::Builder::new()
            .name("gserver-sqlite-writer".into())
            .spawn(move || match open_and_init_connection(&worker_path) {
                Ok(conn) => {
                    let _ = ready_tx.send(Ok(()));
                    run_writer_loop(conn, rx, &worker_wal_path, &worker_stats);
                }
                Err(err) => {
                    let _ = ready_tx.send(Err(err));
                }
            })
            .map_err(|e| db_err("spawn sqlite writer thread", e))?;

        match ready_rx.recv() {
            Ok(Ok(())) => Ok(Self {
                path,
                wal_path,
                tx,
                stats,
                worker: Mutex::new(Some(handle)),
            }),
            Ok(Err(err)) => {
                let _ = handle.join();
                Err(err)
            }
            Err(err) => {
                let _ = handle.join();
                Err(db_err("sqlite writer startup channel closed", err))
            }
        }
    }

    pub fn path(&self) -> &Path {
        &self.path
    }

    pub fn wal_file_size_bytes(&self) -> u64 {
        fs::metadata(&self.wal_path).map_or(0, |m| m.len())
    }

    pub fn group_commit_stats(&self) -> GroupCommitStats {
        GroupCommitStats {
            total_write_ops: self.stats.total_write_ops.load(Ordering::Relaxed),
            total_commit_batches: self.stats.total_commit_batches.load(Ordering::Relaxed),
            total_wal_checkpoints: self.stats.total_wal_checkpoints.load(Ordering::Relaxed),
        }
    }

    fn send_write(&self, op: WriteOp) -> Result<()> {
        let (reply_tx, reply_rx) = mpsc::sync_channel(1);
        self.tx
            .send(DbRequest::Write(Box::new(WriteJob {
                op,
                reply: reply_tx,
            })))
            .map_err(|e| db_err("enqueue write", e))?;
        reply_rx
            .recv()
            .map_err(|e| db_err("await write commit", e))?
    }

    fn call_read<T>(&self, build: impl FnOnce(SyncSender<Result<T>>) -> DbRequest) -> Result<T> {
        let (reply_tx, reply_rx) = mpsc::sync_channel(1);
        self.tx
            .send(build(reply_tx))
            .map_err(|e| db_err("enqueue read", e))?;
        reply_rx
            .recv()
            .map_err(|e| db_err("await read response", e))?
    }

    pub fn checkpoint_wal_truncate(&self) -> Result<(i64, i64, i64)> {
        self.call_read(DbRequest::CheckpointTruncate)
    }

    pub fn count_rows(&self) -> Result<(usize, usize)> {
        self.call_read(DbRequest::CountRows)
    }

    pub fn load_all_accounts(&self) -> Result<BTreeMap<String, Account>> {
        self.call_read(DbRequest::LoadAllAccounts)
    }

    pub fn load_all_players(&self) -> Result<BTreeMap<u64, PlayerProfile>> {
        self.call_read(DbRequest::LoadAllPlayers)
    }

    pub fn upsert_account(&self, acc: &Account, now_ts: u64) -> Result<()> {
        self.send_write(WriteOp::UpsertAccount(account_to_row(acc, now_ts)))
    }

    pub fn upsert_player(&self, player: &PlayerProfile, now_ts: u64) -> Result<()> {
        self.send_write(WriteOp::UpsertPlayer(player_to_row(player, now_ts)))
    }

    pub fn upsert_players_batch<'a, I>(&self, players: I, now_ts: u64) -> Result<()>
    where
        I: IntoIterator<Item = &'a PlayerProfile>,
    {
        let rows: Vec<_> = players
            .into_iter()
            .map(|p| player_to_row(p, now_ts))
            .collect();
        if rows.is_empty() {
            return Ok(());
        }
        self.send_write(WriteOp::UpsertPlayersBatch(rows))
    }

    pub fn upsert_character_and_account(
        &self,
        player: &PlayerProfile,
        acc: &Account,
        next_uid: u64,
        now_ts: u64,
    ) -> Result<()> {
        self.send_write(WriteOp::UpsertCharacterAndAccount {
            player: player_to_row(player, now_ts),
            account: account_to_row(acc, now_ts),
            next_uid: next_uid.to_string(),
            now_ts,
        })
    }

    pub fn bulk_migrate(
        &self,
        accounts: &BTreeMap<String, Account>,
        players: &BTreeMap<u64, PlayerProfile>,
        cross_guild: Option<&JsonValue>,
        next_uid: u64,
        now_ts: u64,
    ) -> Result<()> {
        self.send_write(WriteOp::BulkMigrate {
            accounts: accounts
                .values()
                .map(|a| account_to_row(a, now_ts))
                .collect(),
            players: players.values().map(|p| player_to_row(p, now_ts)).collect(),
            cross_guild: cross_guild.map(JsonValue::to_json_string),
            next_uid: next_uid.to_string(),
            now_ts,
        })
    }

    pub fn get_kv(&self, key: &str) -> Result<Option<String>> {
        self.call_read(|reply| DbRequest::GetKv {
            key: key.to_owned(),
            reply,
        })
    }

    pub fn set_kv(&self, key: &str, payload: &str, now_ts: u64) -> Result<()> {
        self.send_write(WriteOp::SetKv {
            key: key.to_owned(),
            payload: payload.to_owned(),
            now_ts,
        })
    }

    pub fn get_next_uid(&self) -> Result<Option<u64>> {
        Ok(self
            .get_kv("meta:next_uid")?
            .and_then(|s| s.parse::<u64>().ok()))
    }

    pub fn count_events_catalog(&self) -> Result<usize> {
        self.call_read(DbRequest::CountEventsCatalog)
    }

    pub fn load_all_events_catalog(&self) -> Result<Vec<EventCatalogRow>> {
        self.call_read(DbRequest::LoadAllEventsCatalog)
    }

    pub fn upsert_event_catalog(&self, row: &EventCatalogRow, now_ts: u64) -> Result<()> {
        self.send_write(WriteOp::UpsertEventCatalog {
            row: row.clone(),
            now_ts,
        })
    }

    pub fn bulk_upsert_events_catalog(&self, rows: &[EventCatalogRow], now_ts: u64) -> Result<()> {
        if rows.is_empty() {
            return Ok(());
        }
        self.send_write(WriteOp::BulkUpsertEventsCatalog {
            rows: rows.to_vec(),
            now_ts,
        })
    }

    pub fn query_top_players_by_fight_force(&self, limit: usize) -> Result<Vec<PlayerRankRow>> {
        self.call_read(|reply| DbRequest::QueryTopPlayers { limit, reply })
    }
}

impl Drop for TursoDb {
    fn drop(&mut self) {
        let _ = self.tx.send(DbRequest::Shutdown);
        if let Ok(mut guard) = self.worker.lock() {
            if let Some(handle) = guard.take() {
                let _ = handle.join();
            }
        }
    }
}

fn open_and_init_connection(path: &Path) -> Result<Connection> {
    let flags = OpenFlags::SQLITE_OPEN_READ_WRITE
        | OpenFlags::SQLITE_OPEN_CREATE
        | OpenFlags::SQLITE_OPEN_NO_MUTEX;
    let conn = Connection::open_with_flags(path, flags).map_err(|e| db_err("open sqlite", e))?;
    conn.busy_timeout(Duration::from_millis(5_000))
        .map_err(|e| db_err("sqlite busy_timeout", e))?;
    conn.execute_batch(&format!(
        "PRAGMA journal_mode = WAL;\
         PRAGMA synchronous = NORMAL;\
         PRAGMA temp_store = MEMORY;\
         PRAGMA wal_autocheckpoint = 1000;\
         PRAGMA journal_size_limit = {SQLITE_JOURNAL_SIZE_LIMIT_BYTES};"
    ))
    .map_err(|e| db_err("sqlite pragmas", e))?;
    for sql in [
        "CREATE TABLE IF NOT EXISTS accounts (pid TEXT PRIMARY KEY NOT NULL, username TEXT NOT NULL, payload_json TEXT NOT NULL, updated_at INTEGER NOT NULL)",
        "CREATE INDEX IF NOT EXISTS idx_accounts_username ON accounts (username)",
        "CREATE TABLE IF NOT EXISTS players (uid INTEGER PRIMARY KEY NOT NULL, pid TEXT NOT NULL, group_id TEXT NOT NULL, uname TEXT NOT NULL, level INTEGER NOT NULL, vip INTEGER NOT NULL, fight_force INTEGER NOT NULL, revision INTEGER NOT NULL, payload_json TEXT NOT NULL, updated_at INTEGER NOT NULL)",
        "CREATE INDEX IF NOT EXISTS idx_players_pid_group ON players (pid, group_id)",
        "CREATE INDEX IF NOT EXISTS idx_players_fight_force ON players (fight_force DESC)",
        "CREATE TABLE IF NOT EXISTS kv_state (key TEXT PRIMARY KEY NOT NULL, payload_json TEXT NOT NULL, updated_at INTEGER NOT NULL)",
        "CREATE TABLE IF NOT EXISTS events_catalog (event_key TEXT PRIMARY KEY NOT NULL, bucket TEXT NOT NULL, duration_days INTEGER NOT NULL, version INTEGER NOT NULL, enabled INTEGER NOT NULL DEFAULT 1, csv_data TEXT NOT NULL, updated_at INTEGER NOT NULL)",
        "CREATE INDEX IF NOT EXISTS idx_events_catalog_bucket ON events_catalog (bucket)",
    ] {
        conn.execute(sql, [])
            .map_err(|e| db_err("init schema", e))?;
    }
    Ok(conn)
}

fn run_writer_loop(
    conn: Connection,
    rx: Receiver<DbRequest>,
    wal_path: &Path,
    stats: &SharedStats,
) {
    let mut pending_non_write: Option<DbRequest> = None;
    let mut ops_since_checkpoint = 0u64;
    let mut ops_since_size_check = 0u64;

    loop {
        let first = match pending_non_write.take() {
            Some(req) => req,
            None => match rx.recv() {
                Ok(req) => req,
                Err(_) => break,
            },
        };

        match first {
            DbRequest::Write(first_job) => {
                let mut batch = Vec::with_capacity(16);
                batch.push(*first_job);

                // Drain immediately queued writes first (zero artificial latency under single-writer load).
                while batch.len() < GROUP_COMMIT_MAX_BATCH {
                    match rx.try_recv() {
                        Ok(DbRequest::Write(job)) => batch.push(*job),
                        Ok(other) => {
                            pending_non_write = Some(other);
                            break;
                        }
                        Err(TryRecvError::Empty) => break,
                        Err(TryRecvError::Disconnected) => break,
                    }
                }

                // Under multi-writer contention (already >= 2 queued writes), coalesce briefly
                // within the group-commit window to amortize fsync across concurrent RPCs.
                if batch.len() > 1
                    && batch.len() < GROUP_COMMIT_MAX_BATCH
                    && pending_non_write.is_none()
                {
                    let deadline = Instant::now() + GROUP_COMMIT_WINDOW;
                    while batch.len() < GROUP_COMMIT_MAX_BATCH {
                        let Some(rem) = deadline.checked_duration_since(Instant::now()) else {
                            break;
                        };
                        match rx.recv_timeout(rem) {
                            Ok(DbRequest::Write(job)) => batch.push(*job),
                            Ok(other) => {
                                pending_non_write = Some(other);
                                break;
                            }
                            Err(RecvTimeoutError::Timeout | RecvTimeoutError::Disconnected) => {
                                break;
                            }
                        }
                    }
                }

                let batch_weight: u64 = batch.iter().map(|j| j.op.op_weight()).sum();
                commit_write_batch(&conn, batch);
                stats
                    .total_write_ops
                    .fetch_add(batch_weight, Ordering::Relaxed);
                stats.total_commit_batches.fetch_add(1, Ordering::Relaxed);

                ops_since_checkpoint = ops_since_checkpoint.saturating_add(batch_weight);
                ops_since_size_check = ops_since_size_check.saturating_add(batch_weight);
                let size_exceeded = if ops_since_size_check >= WAL_SIZE_CHECK_INTERVAL_OPS {
                    ops_since_size_check = 0;
                    fs::metadata(wal_path).is_ok_and(|m| m.len() >= WAL_PROACTIVE_TRUNCATE_BYTES)
                } else {
                    false
                };
                if ops_since_checkpoint >= WAL_CHECKPOINT_INTERVAL_OPS || size_exceeded {
                    if let Err(err) = exec_wal_checkpoint_truncate(&conn) {
                        tracing::warn!(error = %err, "proactive SQLite wal_checkpoint(TRUNCATE) failed");
                    } else {
                        stats.total_wal_checkpoints.fetch_add(1, Ordering::Relaxed);
                        ops_since_checkpoint = 0;
                        ops_since_size_check = 0;
                    }
                }
            }
            DbRequest::Shutdown => {
                if exec_wal_checkpoint_truncate(&conn).is_ok() {
                    stats.total_wal_checkpoints.fetch_add(1, Ordering::Relaxed);
                }
                break;
            }
            other => {
                handle_non_write_request(&conn, other, stats, &mut ops_since_checkpoint);
            }
        }
    }
}

fn commit_write_batch(conn: &Connection, batch: Vec<WriteJob>) {
    if let Err(err) = conn.execute_batch("BEGIN IMMEDIATE") {
        let msg = err.to_string();
        for job in batch {
            let _ = job.reply.send(Err(db_err("begin group commit", &msg)));
        }
        return;
    }

    let mut iter = batch.into_iter();
    let mut per_job_results: Vec<(SyncSender<Result<()>>, Result<()>)> = Vec::new();
    let mut any_failed = false;

    for job in iter.by_ref() {
        let res = apply_write_op(conn, &job.op);
        if res.is_err() {
            any_failed = true;
            per_job_results.push((job.reply, res));
            break;
        }
        per_job_results.push((job.reply, Ok(())));
    }

    if any_failed {
        let _ = conn.execute_batch("ROLLBACK");
        for (reply, res) in per_job_results {
            let out = match res {
                Ok(()) => Err(db_err("group commit rolled back", "sibling op failed")),
                Err(e) => Err(e),
            };
            let _ = reply.send(out);
        }
        for job in iter {
            let _ = job
                .reply
                .send(Err(db_err("group commit rolled back", "sibling op failed")));
        }
        return;
    }

    match conn.execute_batch("COMMIT") {
        Ok(()) => {
            for (reply, _) in per_job_results {
                let _ = reply.send(Ok(()));
            }
        }
        Err(err) => {
            let _ = conn.execute_batch("ROLLBACK");
            let msg = err.to_string();
            for (reply, _) in per_job_results {
                let _ = reply.send(Err(db_err("commit group batch", &msg)));
            }
        }
    }
}

fn apply_write_op(conn: &Connection, op: &WriteOp) -> Result<()> {
    match op {
        WriteOp::UpsertAccount(acc) => exec_upsert_account(conn, acc),
        WriteOp::UpsertPlayer(p) => exec_upsert_player(conn, p),
        WriteOp::UpsertPlayersBatch(rows) => {
            for row in rows {
                exec_upsert_player(conn, row)?;
            }
            Ok(())
        }
        WriteOp::UpsertCharacterAndAccount {
            player,
            account,
            next_uid,
            now_ts,
        } => {
            exec_upsert_player(conn, player)?;
            exec_upsert_account(conn, account)?;
            exec_set_kv(conn, "meta:next_uid", next_uid, *now_ts)
        }
        WriteOp::BulkMigrate {
            accounts,
            players,
            cross_guild,
            next_uid,
            now_ts,
        } => {
            for acc in accounts {
                exec_upsert_account(conn, acc)?;
            }
            for p in players {
                exec_upsert_player(conn, p)?;
            }
            if let Some(ref cg) = cross_guild {
                exec_set_kv(conn, "cross_guilds", cg, *now_ts)?;
            }
            exec_set_kv(conn, "meta:next_uid", next_uid, *now_ts)
        }
        WriteOp::SetKv {
            key,
            payload,
            now_ts,
        } => exec_set_kv(conn, key, payload, *now_ts),
        WriteOp::UpsertEventCatalog { row, now_ts } => {
            exec_upsert_event_catalog(conn, row, *now_ts)
        }
        WriteOp::BulkUpsertEventsCatalog { rows, now_ts } => {
            for row in rows {
                exec_upsert_event_catalog(conn, row, *now_ts)?;
            }
            Ok(())
        }
    }
}

fn handle_non_write_request(
    conn: &Connection,
    req: DbRequest,
    stats: &SharedStats,
    ops_since_checkpoint: &mut u64,
) {
    match req {
        DbRequest::CountRows(reply) => {
            let res = (|| {
                Ok((
                    query_count(conn, "SELECT COUNT(*) FROM accounts")?,
                    query_count(conn, "SELECT COUNT(*) FROM players")?,
                ))
            })();
            let _ = reply.send(res);
        }
        DbRequest::LoadAllAccounts(reply) => {
            let _ = reply.send(query_all_accounts(conn));
        }
        DbRequest::LoadAllPlayers(reply) => {
            let _ = reply.send(query_all_players(conn));
        }
        DbRequest::GetKv { key, reply } => {
            let _ = reply.send(query_kv(conn, &key));
        }
        DbRequest::CountEventsCatalog(reply) => {
            let _ = reply.send(query_count(conn, "SELECT COUNT(*) FROM events_catalog"));
        }
        DbRequest::LoadAllEventsCatalog(reply) => {
            let _ = reply.send(query_all_events_catalog(conn));
        }
        DbRequest::QueryTopPlayers { limit, reply } => {
            let _ = reply.send(query_top_players(conn, limit));
        }
        DbRequest::CheckpointTruncate(reply) => {
            let res = exec_wal_checkpoint_truncate(conn);
            if res.is_ok() {
                stats.total_wal_checkpoints.fetch_add(1, Ordering::Relaxed);
                *ops_since_checkpoint = 0;
            }
            let _ = reply.send(res);
        }
        DbRequest::Write(_) | DbRequest::Shutdown => {}
    }
}

fn exec_wal_checkpoint_truncate(conn: &Connection) -> Result<(i64, i64, i64)> {
    conn.query_row("PRAGMA wal_checkpoint(TRUNCATE)", [], |row| {
        Ok((row.get(0)?, row.get(1)?, row.get(2)?))
    })
    .map_err(|e| db_err("wal_checkpoint(TRUNCATE)", e))
}

fn query_count(conn: &Connection, sql: &str) -> Result<usize> {
    let count: i64 = conn
        .query_row(sql, [], |row| row.get(0))
        .map_err(|e| db_err("count query", e))?;
    Ok(count.max(0) as usize)
}

fn query_all_accounts(conn: &Connection) -> Result<BTreeMap<String, Account>> {
    let mut stmt = conn
        .prepare_cached("SELECT pid, payload_json FROM accounts ORDER BY pid ASC")
        .map_err(|e| db_err("select accounts", e))?;
    let mut rows = stmt.query([]).map_err(|e| db_err("query accounts", e))?;
    let mut out = BTreeMap::new();
    while let Some(row) = rows.next().map_err(|e| db_err("iterate accounts", e))? {
        let pid: String = row.get(0).map_err(|e| db_err("accounts.pid", e))?;
        let payload: String = row.get(1).map_err(|e| db_err("accounts.payload_json", e))?;
        let mut acc = Account::from_json(&JsonValue::parse(&payload)?)?;
        acc.pid = pid.clone();
        out.insert(pid, acc);
    }
    Ok(out)
}

fn query_all_players(conn: &Connection) -> Result<BTreeMap<u64, PlayerProfile>> {
    let mut stmt = conn
        .prepare_cached("SELECT uid, payload_json FROM players ORDER BY uid ASC")
        .map_err(|e| db_err("select players", e))?;
    let mut rows = stmt.query([]).map_err(|e| db_err("query players", e))?;
    let mut out = BTreeMap::new();
    while let Some(row) = rows.next().map_err(|e| db_err("iterate players", e))? {
        let payload: String = row.get(1).map_err(|e| db_err("players.payload_json", e))?;
        let player = PlayerProfile::from_storage_json(&JsonValue::parse(&payload)?)?;
        out.insert(player.uid, player);
    }
    Ok(out)
}

fn query_kv(conn: &Connection, key: &str) -> Result<Option<String>> {
    let mut stmt = conn
        .prepare_cached("SELECT payload_json FROM kv_state WHERE key = ?1")
        .map_err(|e| db_err("select kv_state", e))?;
    let mut rows = stmt.query([key]).map_err(|e| db_err("query kv_state", e))?;
    match rows.next().map_err(|e| db_err("next kv_state", e))? {
        Some(row) => Ok(Some(
            row.get(0).map_err(|e| db_err("kv_state.payload_json", e))?,
        )),
        None => Ok(None),
    }
}

fn query_all_events_catalog(conn: &Connection) -> Result<Vec<EventCatalogRow>> {
    let mut stmt = conn
        .prepare_cached(
            "SELECT event_key, bucket, duration_days, version, enabled, csv_data \
             FROM events_catalog ORDER BY event_key ASC",
        )
        .map_err(|e| db_err("select events_catalog", e))?;
    let mut rows = stmt
        .query([])
        .map_err(|e| db_err("query events_catalog", e))?;
    let mut out = Vec::new();
    while let Some(row) = rows
        .next()
        .map_err(|e| db_err("iterate events_catalog", e))?
    {
        out.push(EventCatalogRow {
            event_key: row.get(0).map_err(|e| db_err("event_key", e))?,
            bucket: row.get(1).map_err(|e| db_err("bucket", e))?,
            duration_days: row
                .get::<_, i64>(2)
                .map_err(|e| db_err("duration_days", e))?
                .max(1) as u32,
            version: row
                .get::<_, i64>(3)
                .map_err(|e| db_err("version", e))?
                .max(1) as u64,
            enabled: row.get::<_, i64>(4).map_err(|e| db_err("enabled", e))? != 0,
            csv_data: row.get(5).map_err(|e| db_err("csv_data", e))?,
        });
    }
    Ok(out)
}

fn query_top_players(conn: &Connection, limit: usize) -> Result<Vec<PlayerRankRow>> {
    let lim = limit.max(1) as i64;
    let mut stmt = conn
        .prepare_cached(
            "SELECT uid, pid, group_id, uname, level, vip, fight_force \
             FROM players ORDER BY fight_force DESC, level DESC, uid ASC LIMIT ?1",
        )
        .map_err(|e| db_err("query top players", e))?;
    let mut rows = stmt
        .query([lim])
        .map_err(|e| db_err("exec top players", e))?;
    let mut out = Vec::new();
    while let Some(row) = rows.next().map_err(|e| db_err("iterate top players", e))? {
        out.push(PlayerRankRow {
            uid: row.get::<_, i64>(0).map_err(|e| db_err("uid", e))?.max(0) as u64,
            pid: row.get(1).map_err(|e| db_err("pid", e))?,
            group_id: row.get(2).map_err(|e| db_err("group_id", e))?,
            uname: row.get(3).map_err(|e| db_err("uname", e))?,
            level: row.get::<_, i64>(4).map_err(|e| db_err("level", e))?.max(0) as u32,
            vip: row.get::<_, i64>(5).map_err(|e| db_err("vip", e))?.max(0) as u32,
            fight_force: row
                .get::<_, i64>(6)
                .map_err(|e| db_err("fight_force", e))?
                .max(0) as u64,
        });
    }
    Ok(out)
}

fn exec_upsert_account(conn: &Connection, acc: &AccountRow) -> Result<()> {
    let mut stmt = conn
        .prepare_cached(
            "INSERT INTO accounts (pid, username, payload_json, updated_at) VALUES (?1, ?2, ?3, ?4) \
             ON CONFLICT(pid) DO UPDATE SET username = excluded.username, payload_json = excluded.payload_json, updated_at = excluded.updated_at",
        )
        .map_err(|e| db_err("prepare upsert account", e))?;
    stmt.execute(params![
        acc.pid,
        acc.username,
        acc.payload,
        acc.now_ts as i64
    ])
    .map(|_| ())
    .map_err(|e| db_err("upsert account", e))
}

fn exec_upsert_player(conn: &Connection, p: &PlayerRow) -> Result<()> {
    let mut stmt = conn
        .prepare_cached(
            "INSERT INTO players (uid, pid, group_id, uname, level, vip, fight_force, revision, payload_json, updated_at) \
             VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10) \
             ON CONFLICT(uid) DO UPDATE SET pid = excluded.pid, group_id = excluded.group_id, uname = excluded.uname, \
             level = excluded.level, vip = excluded.vip, fight_force = excluded.fight_force, revision = excluded.revision, \
             payload_json = excluded.payload_json, updated_at = excluded.updated_at",
        )
        .map_err(|e| db_err("prepare upsert player", e))?;
    stmt.execute(params![
        p.uid as i64,
        p.pid,
        p.group_id,
        p.uname,
        p.level as i64,
        p.vip as i64,
        p.fc as i64,
        p.revision as i64,
        p.payload,
        p.now_ts as i64
    ])
    .map(|_| ())
    .map_err(|e| db_err("upsert player", e))
}

fn exec_set_kv(conn: &Connection, key: &str, payload: &str, now_ts: u64) -> Result<()> {
    let mut stmt = conn
        .prepare_cached(
            "INSERT INTO kv_state (key, payload_json, updated_at) VALUES (?1, ?2, ?3) \
             ON CONFLICT(key) DO UPDATE SET payload_json = excluded.payload_json, updated_at = excluded.updated_at",
        )
        .map_err(|e| db_err("prepare upsert kv_state", e))?;
    stmt.execute(params![key, payload, now_ts as i64])
        .map(|_| ())
        .map_err(|e| db_err("upsert kv_state", e))
}

fn exec_upsert_event_catalog(conn: &Connection, r: &EventCatalogRow, now_ts: u64) -> Result<()> {
    let mut stmt = conn
        .prepare_cached(
            "INSERT INTO events_catalog (event_key, bucket, duration_days, version, enabled, csv_data, updated_at) \
             VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7) \
             ON CONFLICT(event_key) DO UPDATE SET bucket = excluded.bucket, duration_days = excluded.duration_days, \
             version = excluded.version, enabled = excluded.enabled, csv_data = excluded.csv_data, updated_at = excluded.updated_at",
        )
        .map_err(|e| db_err("prepare upsert events_catalog", e))?;
    stmt.execute(params![
        r.event_key,
        r.bucket,
        i64::from(r.duration_days),
        r.version as i64,
        i64::from(r.enabled),
        r.csv_data,
        now_ts as i64
    ])
    .map(|_| ())
    .map_err(|e| db_err("upsert events_catalog", e))
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::models::StarterPackConfig;
    use std::sync::atomic::{AtomicU64, Ordering};

    static DB_TEST_SEQ: AtomicU64 = AtomicU64::new(1);

    #[test]
    fn turso_crud_ranklist_and_reopen_persistence() {
        let id = DB_TEST_SEQ.fetch_add(1, Ordering::Relaxed);
        let dir = std::env::temp_dir().join(format!(
            "gserver_turso_test_crud_{}_{id}",
            std::process::id()
        ));
        fs::create_dir_all(&dir).unwrap();
        let db_path = dir.join("gserver.db");
        let cfg = StarterPackConfig::default();

        {
            let db = TursoDb::open(&db_path).expect("open sqlite");
            assert_eq!(db.count_rows().unwrap(), (0, 0));
            let acc = Account {
                pid: "pid_t1".into(),
                qid: "qid_t1".into(),
                username: "turso_hero".into(),
                auth_token: "tok_1".into(),
                characters: BTreeMap::from([("2900161".into(), 50_001)]),
                created_at: 1_700_000_000,
                last_login_at: 1_700_000_000,
                banned_until: 0,
                ban_reason: None,
                password_salt: None,
                password_hash: None,
                is_guest: Some(false),
                device_id: None,
                reg_plosgn: Some(2),
                login_count: Some(1),
            };
            let mut p1 = PlayerProfile::new_character(
                50_001,
                "pid_t1",
                "2900161",
                1,
                "TriệuVân",
                1_700_000_000,
                &cfg,
            )
            .unwrap();
            (p1.fc, p1.level, p1.vip) = (250_000, 42, 16);
            let mut p2 = PlayerProfile::new_character(
                50_002,
                "pid_t2",
                "2900161",
                2,
                "LữBố",
                1_700_000_005,
                &cfg,
            )
            .unwrap();
            (p2.fc, p2.level, p2.vip) = (999_999, 80, 15);

            db.upsert_character_and_account(&p1, &acc, 50_002, 1_700_000_000)
                .unwrap();
            db.upsert_player(&p2, 1_700_000_005).unwrap();
            db.set_kv(
                "events_schedule",
                "{\"version\":1,\"active\":[101,102]}",
                1_700_000_010,
            )
            .unwrap();
            assert_eq!(db.count_rows().unwrap(), (1, 2));
        }

        let reopened = TursoDb::open(&db_path).expect("reopen sqlite");
        assert_eq!(reopened.count_rows().unwrap(), (1, 2));
        assert_eq!(reopened.get_next_uid().unwrap(), Some(50_002));
        assert_eq!(
            reopened.get_kv("events_schedule").unwrap().as_deref(),
            Some("{\"version\":1,\"active\":[101,102]}")
        );

        let top = reopened.query_top_players_by_fight_force(10).unwrap();
        assert_eq!(
            (
                top.len(),
                top[0].uid,
                top[0].uname.as_str(),
                top[0].fight_force
            ),
            (2, 50_002, "LữBố", 999_999)
        );
        assert_eq!(
            (top[1].uid, top[1].uname.as_str(), top[1].level, top[1].vip),
            (50_001, "TriệuVân", 42, 16)
        );

        let loaded_players = reopened.load_all_players().unwrap();
        assert_eq!(
            (
                loaded_players[&50_001].uname.as_str(),
                loaded_players[&50_001].vip
            ),
            ("TriệuVân", 16)
        );

        let ev_rows = vec![
            EventCatalogRow {
                event_key: "activity_festival_newyear".into(),
                bucket: "rot_mini".into(),
                duration_days: 3,
                version: 1,
                enabled: true,
                csv_data: "id,reward\nid,reward\n0,array\n1,\"2|0|888\"".into(),
            },
            EventCatalogRow {
                event_key: "activity_festival_redbag".into(),
                bucket: "archive".into(),
                duration_days: 3,
                version: 1,
                enabled: false,
                csv_data: "id,reward\nid,reward\n0,array\n1,\"2|0|188\"".into(),
            },
        ];
        reopened
            .bulk_upsert_events_catalog(&ev_rows, 1_700_000_020)
            .unwrap();
        assert_eq!(reopened.count_events_catalog().unwrap(), 2);
        let loaded_ev = reopened.load_all_events_catalog().unwrap();
        assert_eq!(
            (
                loaded_ev.len(),
                loaded_ev[0].event_key.as_str(),
                loaded_ev[0].enabled,
                loaded_ev[1].event_key.as_str(),
                loaded_ev[1].enabled
            ),
            (
                2,
                "activity_festival_newyear",
                true,
                "activity_festival_redbag",
                false
            )
        );

        let _ = fs::remove_dir_all(&dir);
    }
}
