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
use std::sync::mpsc::{self, SyncSender};
use std::sync::{Arc, Mutex};
use std::thread::{self, JoinHandle};
use std::time::Duration;

use crate::error::Result;
use crate::json::JsonValue;
use crate::models::{Account, PlayerProfile};

pub mod memvfs;
mod sql_ops;
#[cfg(test)]
mod tests;
mod writer;

pub use memvfs::SqliteMemTemplate;
use sql_ops::{db_err, open_and_init_connection};
use writer::run_writer_loop;

const WRITE_QUEUE_CAPACITY: usize = 2_048;
pub(super) const GROUP_COMMIT_MAX_BATCH: usize = 128;
pub(super) const GROUP_COMMIT_WINDOW: Duration = Duration::from_millis(5);
pub(super) const WRITE_BEHIND_FLUSH_WINDOW: Duration = Duration::from_millis(250);
pub(super) const WAL_CHECKPOINT_INTERVAL_OPS: u64 = 1_000;
pub(super) const WAL_SIZE_CHECK_INTERVAL_OPS: u64 = 128;
pub(super) const WAL_PROACTIVE_TRUNCATE_BYTES: u64 = 8 * 1024 * 1024;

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
    pub total_coalesced_writes: u64,
}

#[derive(Default)]
pub(super) struct SharedStats {
    pub(super) total_write_ops: AtomicU64,
    pub(super) total_commit_batches: AtomicU64,
    pub(super) total_wal_checkpoints: AtomicU64,
    pub(super) total_coalesced_writes: AtomicU64,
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

pub(super) enum WriteOp {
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
    pub(super) fn op_weight(&self) -> u64 {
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

pub(super) struct WriteJob {
    pub(super) op: WriteOp,
    pub(super) reply: SyncSender<Result<()>>,
}

/// Oneshot sender side of an explicit [`SqliteDb::flush_barrier`] request.
pub type FlushBarrierSender = SyncSender<Result<()>>;

/// Oneshot receiver awaited by callers to observe durable SQLite WAL commit without `sleep()`.
pub type FlushBarrierReceiver = mpsc::Receiver<Result<()>>;

pub(super) enum DbRequest {
    Write(Box<WriteJob>),
    WritePlayerAsync(Box<PlayerRow>),
    FlushBarrier(FlushBarrierSender),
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
    SerializeSnapshot(SyncSender<Result<Vec<u8>>>),
    Shutdown,
}

/// Lightweight cloneable handle that flushes pending write-behind mutations without
/// holding a lock on `PlayerStore` or `World`.
#[derive(Clone)]
pub struct SqliteFlushHandle {
    tx: SyncSender<DbRequest>,
}

impl SqliteFlushHandle {
    /// Enqueues an explicit `FlushBarrier` onto the single-writer SQLite actor queue and
    /// immediately returns a oneshot receiver that resolves once all prior async writes are
    /// durably committed to the WAL (eliminating arbitrary `sleep()` waits in tests).
    pub fn enqueue_flush_barrier(&self) -> Result<FlushBarrierReceiver> {
        let (reply_tx, reply_rx) = mpsc::sync_channel(1);
        self.tx
            .send(DbRequest::FlushBarrier(reply_tx))
            .map_err(|e| db_err("enqueue flush_barrier", e))?;
        Ok(reply_rx)
    }

    /// Blocks until all previously enqueued write-behind rows have committed to SQLite WAL.
    pub fn flush_barrier(&self) -> Result<()> {
        let rx = self.enqueue_flush_barrier()?;
        rx.recv().map_err(|e| db_err("await flush_barrier", e))?
    }

    pub fn flush_sync(&self) -> Result<()> {
        self.flush_barrier()
    }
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
        payload: p.to_storage_json_string(),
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
                    run_writer_loop(conn, rx, &worker_wal_path, false, &worker_stats);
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

    /// Opens an isolated writable in-memory [`SqliteDb`] cloned from `template` via `memvfs`
    /// (`sqlite3_deserialize` with `SQLITE_DESERIALIZE_RESIZEABLE`) on the dedicated OS writer thread.
    pub fn open_in_memory_from_template(template: &SqliteMemTemplate) -> Result<Self> {
        let path = PathBuf::from(":memory:");
        let wal_path = PathBuf::new();
        let (tx, rx) = mpsc::sync_channel::<DbRequest>(WRITE_QUEUE_CAPACITY);
        let (ready_tx, ready_rx) = mpsc::sync_channel::<Result<()>>(1);
        let stats = Arc::new(SharedStats::default());
        let worker_stats = Arc::clone(&stats);
        let worker_wal_path = wal_path.clone();
        let template_clone = template.clone();

        let handle = thread::Builder::new()
            .name("gserver-sqlite-writer".into())
            .spawn(move || match template_clone.clone_in_memory() {
                Ok(conn) => {
                    let _ = ready_tx.send(Ok(()));
                    run_writer_loop(conn, rx, &worker_wal_path, true, &worker_stats);
                }
                Err(err) => {
                    let _ = ready_tx.send(Err(db_err("clone memvfs template", err)));
                }
            })
            .map_err(|e| db_err("spawn sqlite memvfs writer thread", e))?;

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
                Err(db_err("sqlite memvfs writer startup channel closed", err))
            }
        }
    }

    /// Opens an isolated writable in-memory [`SqliteDb`] cloned from the process-wide
    /// [`SqliteMemTemplate::global`] schema snapshot in microseconds.
    pub fn open_in_memory_cloned() -> Result<Self> {
        let template = SqliteMemTemplate::global()?;
        Self::open_in_memory_from_template(template)
    }

    /// Flushes pending write-behind rows and serializes the main SQLite database into a contiguous
    /// byte image via `sqlite3_serialize` (useful for deterministic snapshot equivalence tests).
    pub fn serialize_snapshot(&self) -> Result<Vec<u8>> {
        self.call_read(DbRequest::SerializeSnapshot)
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
            total_coalesced_writes: self.stats.total_coalesced_writes.load(Ordering::Relaxed),
        }
    }

    pub fn enqueue_player_write_behind(&self, player: &PlayerProfile, now_ts: u64) -> Result<()> {
        self.tx
            .send(DbRequest::WritePlayerAsync(Box::new(player_to_row(
                player, now_ts,
            ))))
            .map_err(|e| db_err("enqueue async player write", e))
    }

    pub fn flush_handle(&self) -> SqliteFlushHandle {
        SqliteFlushHandle {
            tx: self.tx.clone(),
        }
    }

    pub fn enqueue_flush_barrier(&self) -> Result<FlushBarrierReceiver> {
        let (reply_tx, reply_rx) = mpsc::sync_channel(1);
        self.tx
            .send(DbRequest::FlushBarrier(reply_tx))
            .map_err(|e| db_err("enqueue flush_barrier", e))?;
        Ok(reply_rx)
    }

    pub fn flush_barrier(&self) -> Result<()> {
        let rx = self.enqueue_flush_barrier()?;
        rx.recv().map_err(|e| db_err("await flush_barrier", e))?
    }

    pub fn flush_sync(&self) -> Result<()> {
        self.flush_barrier()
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
