//! Single-writer background loop for [`super::SqliteDb`].
//!
//! Coalesces async write-behind player updates by `uid` over a short flush window
//! (`WRITE_BEHIND_FLUSH_WINDOW`) and commits them in a single SQLite `BEGIN IMMEDIATE ... COMMIT`
//! transaction while guaranteeing strict read-your-own-writes and sync-barrier ordering
//! (`FlushSync`, sync `Write`, reads, checkpoint, and `Shutdown` all flush pending writes first).

use std::collections::BTreeMap;
use std::fs;
use std::path::Path;
use std::sync::atomic::Ordering;
use std::sync::mpsc::{Receiver, RecvTimeoutError, SyncSender, TryRecvError};
use std::time::Instant;

use rusqlite::{Connection, MAIN_DB};

use crate::error::Result;

use super::sql_ops::{
    db_err, exec_set_kv, exec_upsert_account, exec_upsert_event_catalog, exec_upsert_player,
    exec_wal_checkpoint_truncate, query_all_accounts, query_all_events_catalog, query_all_players,
    query_count, query_kv, query_top_players,
};
use super::{
    DbRequest, PlayerRow, SharedStats, WriteJob, WriteOp, GROUP_COMMIT_MAX_BATCH,
    GROUP_COMMIT_WINDOW, WAL_CHECKPOINT_INTERVAL_OPS, WAL_PROACTIVE_TRUNCATE_BYTES,
    WAL_SIZE_CHECK_INTERVAL_OPS, WRITE_BEHIND_FLUSH_WINDOW,
};

fn maybe_checkpoint_wal(
    conn: &Connection,
    wal_path: &Path,
    stats: &SharedStats,
    ops_since_checkpoint: &mut u64,
    ops_since_size_check: &mut u64,
    batch_weight: u64,
) {
    *ops_since_checkpoint = ops_since_checkpoint.saturating_add(batch_weight);
    *ops_since_size_check = ops_since_size_check.saturating_add(batch_weight);
    let size_exceeded = if *ops_since_size_check >= WAL_SIZE_CHECK_INTERVAL_OPS {
        *ops_since_size_check = 0;
        fs::metadata(wal_path).is_ok_and(|m| m.len() >= WAL_PROACTIVE_TRUNCATE_BYTES)
    } else {
        false
    };
    if *ops_since_checkpoint >= WAL_CHECKPOINT_INTERVAL_OPS || size_exceeded {
        if let Err(err) = exec_wal_checkpoint_truncate(conn) {
            tracing::warn!(error = %err, "proactive SQLite wal_checkpoint(TRUNCATE) failed");
        } else {
            stats.total_wal_checkpoints.fetch_add(1, Ordering::Relaxed);
            *ops_since_checkpoint = 0;
            *ops_since_size_check = 0;
        }
    }
}

fn flush_pending_players(
    conn: &Connection,
    pending: &mut BTreeMap<u64, PlayerRow>,
    wal_path: &Path,
    is_in_memory: bool,
    stats: &SharedStats,
    ops_since_checkpoint: &mut u64,
    ops_since_size_check: &mut u64,
) -> Result<()> {
    if pending.is_empty() {
        return Ok(());
    }
    let rows: Vec<PlayerRow> = std::mem::take(pending).into_values().collect();
    let count = rows.len() as u64;
    conn.execute_batch("BEGIN IMMEDIATE")
        .map_err(|e| db_err("begin write-behind batch", e))?;
    for row in &rows {
        if let Err(err) = exec_upsert_player(conn, row) {
            let _ = conn.execute_batch("ROLLBACK");
            return Err(err);
        }
    }
    if let Err(err) = conn.execute_batch("COMMIT") {
        let _ = conn.execute_batch("ROLLBACK");
        return Err(db_err("commit write-behind batch", err));
    }
    stats.total_write_ops.fetch_add(count, Ordering::Relaxed);
    stats.total_commit_batches.fetch_add(1, Ordering::Relaxed);
    if !is_in_memory {
        maybe_checkpoint_wal(
            conn,
            wal_path,
            stats,
            ops_since_checkpoint,
            ops_since_size_check,
            count,
        );
    }
    Ok(())
}

fn flush_pending_players_logged(
    conn: &Connection,
    pending: &mut BTreeMap<u64, PlayerRow>,
    wal_path: &Path,
    is_in_memory: bool,
    stats: &SharedStats,
    ops_since_checkpoint: &mut u64,
    ops_since_size_check: &mut u64,
) {
    if let Err(err) = flush_pending_players(
        conn,
        pending,
        wal_path,
        is_in_memory,
        stats,
        ops_since_checkpoint,
        ops_since_size_check,
    ) {
        tracing::warn!(error = %err, "write-behind SQLite flush failed");
    }
}

pub(super) fn run_writer_loop(
    mut conn: Connection,
    rx: Receiver<DbRequest>,
    wal_path: &Path,
    is_in_memory: bool,
    stats: &SharedStats,
) {
    let mut pending_non_write: Option<DbRequest> = None;
    let mut pending_players: BTreeMap<u64, PlayerRow> = BTreeMap::new();
    let mut dirty_deadline: Option<Instant> = None;
    let mut ops_since_checkpoint = 0u64;
    let mut ops_since_size_check = 0u64;

    loop {
        let first = match pending_non_write.take() {
            Some(req) => req,
            None => match dirty_deadline {
                Some(dl) => match dl.checked_duration_since(Instant::now()) {
                    Some(rem) => match rx.recv_timeout(rem) {
                        Ok(req) => req,
                        Err(RecvTimeoutError::Timeout) => {
                            flush_pending_players_logged(
                                &conn,
                                &mut pending_players,
                                wal_path,
                                is_in_memory,
                                stats,
                                &mut ops_since_checkpoint,
                                &mut ops_since_size_check,
                            );
                            dirty_deadline = None;
                            continue;
                        }
                        Err(RecvTimeoutError::Disconnected) => {
                            flush_pending_players_logged(
                                &conn,
                                &mut pending_players,
                                wal_path,
                                is_in_memory,
                                stats,
                                &mut ops_since_checkpoint,
                                &mut ops_since_size_check,
                            );
                            break;
                        }
                    },
                    None => {
                        flush_pending_players_logged(
                            &conn,
                            &mut pending_players,
                            wal_path,
                            is_in_memory,
                            stats,
                            &mut ops_since_checkpoint,
                            &mut ops_since_size_check,
                        );
                        dirty_deadline = None;
                        continue;
                    }
                },
                None => match rx.recv() {
                    Ok(req) => req,
                    Err(_) => break,
                },
            },
        };

        match first {
            DbRequest::WritePlayerAsync(row) => {
                if pending_players.insert(row.uid, *row).is_some() {
                    stats.total_coalesced_writes.fetch_add(1, Ordering::Relaxed);
                }
                if dirty_deadline.is_none() {
                    dirty_deadline = Some(Instant::now() + WRITE_BEHIND_FLUSH_WINDOW);
                }
                while pending_players.len() < GROUP_COMMIT_MAX_BATCH {
                    match rx.try_recv() {
                        Ok(DbRequest::WritePlayerAsync(r)) => {
                            if pending_players.insert(r.uid, *r).is_some() {
                                stats.total_coalesced_writes.fetch_add(1, Ordering::Relaxed);
                            }
                        }
                        Ok(other) => {
                            pending_non_write = Some(other);
                            break;
                        }
                        Err(TryRecvError::Empty | TryRecvError::Disconnected) => break,
                    }
                }
                if pending_players.len() >= GROUP_COMMIT_MAX_BATCH {
                    flush_pending_players_logged(
                        &conn,
                        &mut pending_players,
                        wal_path,
                        is_in_memory,
                        stats,
                        &mut ops_since_checkpoint,
                        &mut ops_since_size_check,
                    );
                    dirty_deadline = None;
                }
            }
            DbRequest::FlushBarrier(reply) => {
                let res = flush_pending_players(
                    &conn,
                    &mut pending_players,
                    wal_path,
                    is_in_memory,
                    stats,
                    &mut ops_since_checkpoint,
                    &mut ops_since_size_check,
                );
                dirty_deadline = None;
                let _ = reply.send(res);
            }
            DbRequest::Write(first_job) => {
                flush_pending_players_logged(
                    &conn,
                    &mut pending_players,
                    wal_path,
                    is_in_memory,
                    stats,
                    &mut ops_since_checkpoint,
                    &mut ops_since_size_check,
                );
                dirty_deadline = None;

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
                if !is_in_memory {
                    maybe_checkpoint_wal(
                        &conn,
                        wal_path,
                        stats,
                        &mut ops_since_checkpoint,
                        &mut ops_since_size_check,
                        batch_weight,
                    );
                }
            }
            DbRequest::Shutdown => {
                flush_pending_players_logged(
                    &conn,
                    &mut pending_players,
                    wal_path,
                    is_in_memory,
                    stats,
                    &mut ops_since_checkpoint,
                    &mut ops_since_size_check,
                );
                if !is_in_memory && exec_wal_checkpoint_truncate(&conn).is_ok() {
                    stats.total_wal_checkpoints.fetch_add(1, Ordering::Relaxed);
                }
                break;
            }
            other => {
                flush_pending_players_logged(
                    &conn,
                    &mut pending_players,
                    wal_path,
                    is_in_memory,
                    stats,
                    &mut ops_since_checkpoint,
                    &mut ops_since_size_check,
                );
                dirty_deadline = None;
                handle_non_write_request(&mut conn, other, stats, &mut ops_since_checkpoint);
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
    conn: &mut Connection,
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
        DbRequest::SerializeSnapshot(reply) => {
            let res = conn
                .serialize(MAIN_DB)
                .map(|data| data.to_vec())
                .map_err(|e| db_err("serialize snapshot", e));
            let _ = reply.send(res);
        }
        DbRequest::Write(_)
        | DbRequest::WritePlayerAsync(_)
        | DbRequest::FlushBarrier(_)
        | DbRequest::Shutdown => {}
    }
}
