//! Prepared SQLite schema, query, and upsert operations for [`super::SqliteDb`].

use std::collections::BTreeMap;
use std::path::Path;
use std::time::Duration;

use rusqlite::{params, Connection, OpenFlags};

use crate::error::{PlayerError, Result};
use crate::json::JsonValue;
use crate::models::{Account, PlayerProfile};

use super::{AccountRow, EventCatalogRow, PlayerRankRow, PlayerRow};

pub(super) const SQLITE_JOURNAL_SIZE_LIMIT_BYTES: i64 = 16 * 1024 * 1024;

pub(super) fn db_err(ctx: &str, err: impl std::fmt::Display) -> PlayerError {
    PlayerError::Database(format!("{ctx}: {err}"))
}

pub(super) const SCHEMA_DDL: &[&str] = &[
    "CREATE TABLE IF NOT EXISTS accounts (pid TEXT PRIMARY KEY NOT NULL, username TEXT NOT NULL, payload_json TEXT NOT NULL, updated_at INTEGER NOT NULL)",
    "CREATE INDEX IF NOT EXISTS idx_accounts_username ON accounts (username)",
    "CREATE TABLE IF NOT EXISTS players (uid INTEGER PRIMARY KEY NOT NULL, pid TEXT NOT NULL, group_id TEXT NOT NULL, uname TEXT NOT NULL, level INTEGER NOT NULL, vip INTEGER NOT NULL, fight_force INTEGER NOT NULL, revision INTEGER NOT NULL, payload_json TEXT NOT NULL, updated_at INTEGER NOT NULL)",
    "CREATE INDEX IF NOT EXISTS idx_players_pid_group ON players (pid, group_id)",
    "CREATE INDEX IF NOT EXISTS idx_players_fight_force ON players (fight_force DESC)",
    "CREATE TABLE IF NOT EXISTS kv_state (key TEXT PRIMARY KEY NOT NULL, payload_json TEXT NOT NULL, updated_at INTEGER NOT NULL)",
    "CREATE TABLE IF NOT EXISTS events_catalog (event_key TEXT PRIMARY KEY NOT NULL, bucket TEXT NOT NULL, duration_days INTEGER NOT NULL, version INTEGER NOT NULL, enabled INTEGER NOT NULL DEFAULT 1, csv_data TEXT NOT NULL, updated_at INTEGER NOT NULL)",
    "CREATE INDEX IF NOT EXISTS idx_events_catalog_bucket ON events_catalog (bucket)",
];

pub(super) fn apply_schema(conn: &Connection) -> Result<()> {
    for sql in SCHEMA_DDL {
        conn.execute(sql, [])
            .map_err(|e| db_err("init schema", e))?;
    }
    Ok(())
}

pub(super) fn open_and_init_connection(path: &Path) -> Result<Connection> {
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
    apply_schema(&conn)?;
    Ok(conn)
}

pub(super) fn exec_wal_checkpoint_truncate(conn: &Connection) -> Result<(i64, i64, i64)> {
    conn.query_row("PRAGMA wal_checkpoint(TRUNCATE)", [], |row| {
        Ok((row.get(0)?, row.get(1)?, row.get(2)?))
    })
    .map_err(|e| db_err("wal_checkpoint(TRUNCATE)", e))
}

pub(super) fn query_count(conn: &Connection, sql: &str) -> Result<usize> {
    let count: i64 = conn
        .query_row(sql, [], |row| row.get(0))
        .map_err(|e| db_err("count query", e))?;
    Ok(count.max(0) as usize)
}

pub(super) fn query_all_accounts(conn: &Connection) -> Result<BTreeMap<String, Account>> {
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

pub(super) fn query_all_players(conn: &Connection) -> Result<BTreeMap<u64, PlayerProfile>> {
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

pub(super) fn query_kv(conn: &Connection, key: &str) -> Result<Option<String>> {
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

pub(super) fn query_all_events_catalog(conn: &Connection) -> Result<Vec<EventCatalogRow>> {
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

pub(super) fn query_top_players(conn: &Connection, limit: usize) -> Result<Vec<PlayerRankRow>> {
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

pub(super) fn exec_upsert_account(conn: &Connection, acc: &AccountRow) -> Result<()> {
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

pub(super) fn exec_upsert_player(conn: &Connection, p: &PlayerRow) -> Result<()> {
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

pub(super) fn exec_set_kv(conn: &Connection, key: &str, payload: &str, now_ts: u64) -> Result<()> {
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

pub(super) fn exec_upsert_event_catalog(
    conn: &Connection,
    r: &EventCatalogRow,
    now_ts: u64,
) -> Result<()> {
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
