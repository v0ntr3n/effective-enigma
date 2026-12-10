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

use rusqlite::Connection;

use crate::error::Result;
use crate::json::JsonValue;
use crate::models::{Account, PlayerProfile};

mod sql_ops;
#[cfg(test)]
mod tests;

use sql_ops::{
    db_err, exec_set_kv, exec_upsert_account, exec_upsert_event_catalog, exec_upsert_player,
    exec_wal_checkpoint_truncate, open_and_init_connection, query_all_accounts,
    query_all_events_catalog, query_all_players, query_count, query_kv, query_top_players,
};

const WRITE_QUEUE_CAPACITY: usize = 2_048;
const GROUP_COMMIT_MAX_BATCH: usize = 128;
const GROUP_COMMIT_WINDOW: Duration = Duration::from_millis(5);
const WAL_CHECKPOINT_INTERVAL_OPS: u64 = 1_000;
const WAL_SIZE_CHECK_INTERVAL_OPS: u64 = 128;
const WAL_PROACTIVE_TRUNCATE_BYTES: u64 = 8 * 1024 * 1024;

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

pub(super) struct AccountRow {
    pub(super) pid: String,
    pub(super) username: String,
    pub(super) payload: String,
    pub(super) now_ts: u64,
}

pub(super) struct PlayerRow {
    pub(super) uid: u64,
    pub(super) pid: String,
    pub(super) group_id: String,
    pub(super) uname: String,
    pub(super) level: u32,
    pub(super) vip: u32,
    pub(super) fc: u64,
    pub(super) revision: u64,
    pub(super) payload: String,
    pub(super) now_ts: u64,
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

pub struct SqliteDb {
    path: PathBuf,
    wal_path: PathBuf,
    tx: SyncSender<DbRequest>,
    stats: Arc<SharedStats>,
    worker: Mutex<Option<JoinHandle<()>>>,
}

/// Compatibility alias for legacy callers referencing `TursoDb`.
pub type TursoDb = SqliteDb;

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

impl SqliteDb {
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

impl Drop for SqliteDb {
    fn drop(&mut self) {
        let _ = self.tx.send(DbRequest::Shutdown);
        if let Ok(mut guard) = self.worker.lock() {
            if let Some(handle) = guard.take() {
                let _ = handle.join();
            }
        }
    }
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

                while batch.len() < GROUP_COMMIT_MAX_BATCH {
                    match rx.try_recv() {
                        Ok(DbRequest::Write(job)) => batch.push(*job),
                        Ok(other) => {
                            pending_non_write = Some(other);
                            break;
                        }
                        Err(TryRecvError::Empty | TryRecvError::Disconnected) => break,
                    }
                }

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
