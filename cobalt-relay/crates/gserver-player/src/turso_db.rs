//! Embedded local Turso (pure-Rust SQLite-compatible) persistence backend for `gserver-player`.
//!
//! Manages `<data_dir>/gserver.db` with ACID SQL transactions and secondary indexes for:
//! - `accounts` (`pid`, `username`, `payload_json`, `updated_at`)
//! - `players` (`uid`, `pid`, `group_id`, `uname`, `level`, `vip`, `fight_force`, `revision`, `payload_json`, `updated_at`)
//! - `kv_state` (`key`, `payload_json`, `updated_at`) for `cross_guilds`, `events_schedule`, and `meta:next_uid`.

use std::collections::BTreeMap;
use std::fs;
use std::path::{Path, PathBuf};

use tokio::runtime::{Builder as RuntimeBuilder, Runtime};
use turso::{Builder as TursoBuilder, Connection, Database};

use crate::error::{PlayerError, Result};
use crate::json::JsonValue;
use crate::models::{Account, PlayerProfile};

/// Lightweight projection returned by SQL leaderboard queries (`ORDER BY fight_force DESC`).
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

/// Full festival/activity event row stored in the `events_catalog` SQL table of `gserver.db`.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct EventCatalogRow {
    pub event_key: String,
    pub bucket: String,
    pub duration_days: u32,
    pub version: u64,
    pub enabled: bool,
    pub csv_data: String,
}

/// Embedded local Turso database engine owning a lightweight single-thread Tokio runtime
/// so `PlayerStore` preserves a clean synchronous Rust API.
pub struct TursoDb {
    path: PathBuf,
    rt: Runtime,
    _db: Database,
    conn: Connection,
}

fn map_turso_err(ctx: &str, err: turso::Error) -> PlayerError {
    PlayerError::Database(format!("{ctx}: {err}"))
}

impl TursoDb {
    /// Opens or creates `<path>` (`gserver.db`) and ensures the SQL schema and indexes exist.
    pub fn open(path: impl AsRef<Path>) -> Result<Self> {
        let path = path.as_ref().to_path_buf();
        if let Some(parent) = path.parent() {
            fs::create_dir_all(parent)?;
        }

        let rt = RuntimeBuilder::new_current_thread()
            .enable_all()
            .build()
            .map_err(|e| PlayerError::Database(format!("failed to create Tokio runtime: {e}")))?;

        let path_str = path.to_string_lossy().to_string();
        let (db, conn) = rt.block_on(async {
            let db = TursoBuilder::new_local(&path_str)
                .build()
                .await
                .map_err(|e| map_turso_err("open local Turso database", e))?;
            let conn = db
                .connect()
                .map_err(|e| map_turso_err("connect local Turso database", e))?;

            init_schema(&conn).await?;
            Ok::<(Database, Connection), PlayerError>((db, conn))
        })?;

        Ok(Self {
            path,
            rt,
            _db: db,
            conn,
        })
    }

    pub fn path(&self) -> &Path {
        &self.path
    }

    /// Returns `(account_count, player_count)` stored in `gserver.db`.
    pub fn count_rows(&self) -> Result<(usize, usize)> {
        self.rt.block_on(async {
            let acc_count = query_count(&self.conn, "SELECT COUNT(*) FROM accounts").await?;
            let player_count = query_count(&self.conn, "SELECT COUNT(*) FROM players").await?;
            Ok((acc_count, player_count))
        })
    }

    /// Loads every persisted `Account` from the `accounts` table.
    pub fn load_all_accounts(&self) -> Result<BTreeMap<String, Account>> {
        self.rt.block_on(async {
            let mut rows = self
                .conn
                .query("SELECT pid, payload_json FROM accounts ORDER BY pid ASC", ())
                .await
                .map_err(|e| map_turso_err("select accounts", e))?;
            let mut out = BTreeMap::new();
            while let Some(row) = rows
                .next()
                .await
                .map_err(|e| map_turso_err("iterate accounts", e))?
            {
                let pid: String = row
                    .get(0)
                    .map_err(|e| map_turso_err("read accounts.pid", e))?;
                let payload: String = row
                    .get(1)
                    .map_err(|e| map_turso_err("read accounts.payload_json", e))?;
                let val = JsonValue::parse(&payload)?;
                let mut acc = Account::from_json(&val)?;
                acc.pid = pid.clone();
                out.insert(pid, acc);
            }
            Ok(out)
        })
    }

    /// Loads every persisted `PlayerProfile` from the `players` table.
    pub fn load_all_players(&self) -> Result<BTreeMap<u64, PlayerProfile>> {
        self.rt.block_on(async {
            let mut rows = self
                .conn
                .query(
                    "SELECT uid, payload_json FROM players ORDER BY uid ASC",
                    (),
                )
                .await
                .map_err(|e| map_turso_err("select players", e))?;
            let mut out = BTreeMap::new();
            while let Some(row) = rows
                .next()
                .await
                .map_err(|e| map_turso_err("iterate players", e))?
            {
                let _uid_col: i64 = row
                    .get(0)
                    .map_err(|e| map_turso_err("read players.uid", e))?;
                let payload: String = row
                    .get(1)
                    .map_err(|e| map_turso_err("read players.payload_json", e))?;
                let val = JsonValue::parse(&payload)?;
                let player = PlayerProfile::from_storage_json(&val)?;
                out.insert(player.uid, player);
            }
            Ok(out)
        })
    }

    /// Inserts or updates a single `Account` row in `gserver.db`.
    pub fn upsert_account(&self, acc: &Account, now_ts: u64) -> Result<()> {
        let payload = acc.to_json().to_json_string();
        self.rt
            .block_on(exec_upsert_account(&self.conn, acc, &payload, now_ts))
    }

    /// Inserts or updates a single `PlayerProfile` row (with indexed level/vip/fight_force/revision).
    pub fn upsert_player(&self, player: &PlayerProfile, now_ts: u64) -> Result<()> {
        let payload = player.to_storage_json().to_json_string();
        self.rt
            .block_on(exec_upsert_player(&self.conn, player, &payload, now_ts))
    }

    /// Atomically persists a newly created character, its updated owning account, and `meta:next_uid`
    /// in a single SQL transaction.
    pub fn upsert_character_and_account(
        &self,
        player: &PlayerProfile,
        acc: &Account,
        next_uid: u64,
        now_ts: u64,
    ) -> Result<()> {
        let player_payload = player.to_storage_json().to_json_string();
        let acc_payload = acc.to_json().to_json_string();
        let next_uid_str = next_uid.to_string();

        self.rt.block_on(async {
            self.conn
                .execute("BEGIN IMMEDIATE", ())
                .await
                .map_err(|e| map_turso_err("begin character tx", e))?;

            let res: Result<()> = async {
                exec_upsert_player(&self.conn, player, &player_payload, now_ts).await?;
                exec_upsert_account(&self.conn, acc, &acc_payload, now_ts).await?;
                exec_set_kv(&self.conn, "meta:next_uid", &next_uid_str, now_ts).await?;
                Ok(())
            }
            .await;

            match res {
                Ok(()) => {
                    self.conn
                        .execute("COMMIT", ())
                        .await
                        .map_err(|e| map_turso_err("commit character tx", e))?;
                    Ok(())
                }
                Err(err) => {
                    let _ = self.conn.execute("ROLLBACK", ()).await;
                    Err(err)
                }
            }
        })
    }

    /// Migrates or synchronizes full accounts, players, cross-guild state, and `next_uid`
    /// into `gserver.db` inside a single atomic SQL transaction.
    pub fn bulk_migrate(
        &self,
        accounts: &BTreeMap<String, Account>,
        players: &BTreeMap<u64, PlayerProfile>,
        cross_guild: Option<&JsonValue>,
        next_uid: u64,
        now_ts: u64,
    ) -> Result<()> {
        let acc_rows: Vec<(&Account, String)> = accounts
            .values()
            .map(|a| (a, a.to_json().to_json_string()))
            .collect();
        let player_rows: Vec<(&PlayerProfile, String)> = players
            .values()
            .map(|p| (p, p.to_storage_json().to_json_string()))
            .collect();
        let cg_str = cross_guild.map(JsonValue::to_json_string);
        let next_uid_str = next_uid.to_string();

        self.rt.block_on(async {
            self.conn
                .execute("BEGIN IMMEDIATE", ())
                .await
                .map_err(|e| map_turso_err("begin migrate tx", e))?;

            let res: Result<()> = async {
                for (acc, payload) in &acc_rows {
                    exec_upsert_account(&self.conn, acc, payload, now_ts).await?;
                }
                for (player, payload) in &player_rows {
                    exec_upsert_player(&self.conn, player, payload, now_ts).await?;
                }
                if let Some(ref cg) = cg_str {
                    exec_set_kv(&self.conn, "cross_guilds", cg, now_ts).await?;
                }
                exec_set_kv(&self.conn, "meta:next_uid", &next_uid_str, now_ts).await?;
                Ok(())
            }
            .await;

            match res {
                Ok(()) => {
                    self.conn
                        .execute("COMMIT", ())
                        .await
                        .map_err(|e| map_turso_err("commit migrate tx", e))?;
                    Ok(())
                }
                Err(err) => {
                    let _ = self.conn.execute("ROLLBACK", ()).await;
                    Err(err)
                }
            }
        })
    }

    /// Reads an arbitrary JSON blob from `kv_state` (e.g., `"cross_guilds"`, `"events_schedule"`).
    pub fn get_kv(&self, key: &str) -> Result<Option<String>> {
        self.rt.block_on(async {
            let mut rows = self
                .conn
                .query("SELECT payload_json FROM kv_state WHERE key = ?1", [key])
                .await
                .map_err(|e| map_turso_err("select kv_state", e))?;
            if let Some(row) = rows
                .next()
                .await
                .map_err(|e| map_turso_err("next kv_state", e))?
            {
                let payload: String = row
                    .get(0)
                    .map_err(|e| map_turso_err("read kv_state.payload_json", e))?;
                Ok(Some(payload))
            } else {
                Ok(None)
            }
        })
    }

    /// Upserts a JSON blob in `kv_state`.
    pub fn set_kv(&self, key: &str, payload: &str, now_ts: u64) -> Result<()> {
        self.rt
            .block_on(exec_set_kv(&self.conn, key, payload, now_ts))
    }

    pub fn get_next_uid(&self) -> Result<Option<u64>> {
        Ok(self.get_kv("meta:next_uid")?.and_then(|s| s.parse::<u64>().ok()))
    }

    /// Returns the number of event definitions currently stored in `events_catalog`.
    pub fn count_events_catalog(&self) -> Result<usize> {
        self.rt
            .block_on(query_count(&self.conn, "SELECT COUNT(*) FROM events_catalog"))
    }

    /// Loads all rows from `events_catalog` ordered by `event_key ASC`.
    pub fn load_all_events_catalog(&self) -> Result<Vec<EventCatalogRow>> {
        self.rt.block_on(async {
            let mut rows = self
                .conn
                .query(
                    "SELECT event_key, bucket, duration_days, version, enabled, csv_data \
                     FROM events_catalog ORDER BY event_key ASC",
                    (),
                )
                .await
                .map_err(|e| map_turso_err("select events_catalog", e))?;
            let mut out = Vec::new();
            while let Some(row) = rows
                .next()
                .await
                .map_err(|e| map_turso_err("iterate events_catalog", e))?
            {
                let event_key: String = row.get(0).map_err(|e| map_turso_err("event_key", e))?;
                let bucket: String = row.get(1).map_err(|e| map_turso_err("bucket", e))?;
                let duration_days: i64 = row.get(2).map_err(|e| map_turso_err("duration_days", e))?;
                let version: i64 = row.get(3).map_err(|e| map_turso_err("version", e))?;
                let enabled: i64 = row.get(4).map_err(|e| map_turso_err("enabled", e))?;
                let csv_data: String = row.get(5).map_err(|e| map_turso_err("csv_data", e))?;
                out.push(EventCatalogRow {
                    event_key,
                    bucket,
                    duration_days: duration_days.max(1) as u32,
                    version: version.max(1) as u64,
                    enabled: enabled != 0,
                    csv_data,
                });
            }
            Ok(out)
        })
    }

    /// Inserts or updates a single event row in `events_catalog`.
    pub fn upsert_event_catalog(&self, row: &EventCatalogRow, now_ts: u64) -> Result<()> {
        self.rt
            .block_on(exec_upsert_event_catalog(&self.conn, row, now_ts))
    }

    /// Atomically seeds or updates multiple event rows in `events_catalog` inside one transaction.
    pub fn bulk_upsert_events_catalog(&self, rows: &[EventCatalogRow], now_ts: u64) -> Result<()> {
        self.rt.block_on(async {
            self.conn
                .execute("BEGIN IMMEDIATE", ())
                .await
                .map_err(|e| map_turso_err("begin events_catalog tx", e))?;

            let res: Result<()> = async {
                for row in rows {
                    exec_upsert_event_catalog(&self.conn, row, now_ts).await?;
                }
                Ok(())
            }
            .await;

            match res {
                Ok(()) => {
                    self.conn
                        .execute("COMMIT", ())
                        .await
                        .map_err(|e| map_turso_err("commit events_catalog tx", e))?;
                    Ok(())
                }
                Err(err) => {
                    let _ = self.conn.execute("ROLLBACK", ()).await;
                    Err(err)
                }
            }
        })
    }

    /// Executes an indexed SQL query returning the top `limit` players sorted by `fight_force DESC`.
    pub fn query_top_players_by_fight_force(&self, limit: usize) -> Result<Vec<PlayerRankRow>> {
        let lim = (limit.max(1)) as i64;
        self.rt.block_on(async {
            let mut rows = self
                .conn
                .query(
                    "SELECT uid, pid, group_id, uname, level, vip, fight_force \
                     FROM players \
                     ORDER BY fight_force DESC, level DESC, uid ASC \
                     LIMIT ?1",
                    [lim],
                )
                .await
                .map_err(|e| map_turso_err("query top players", e))?;

            let mut out = Vec::new();
            while let Some(row) = rows
                .next()
                .await
                .map_err(|e| map_turso_err("iterate top players", e))?
            {
                let uid: i64 = row.get(0).map_err(|e| map_turso_err("row uid", e))?;
                let pid: String = row.get(1).map_err(|e| map_turso_err("row pid", e))?;
                let group_id: String = row.get(2).map_err(|e| map_turso_err("row group_id", e))?;
                let uname: String = row.get(3).map_err(|e| map_turso_err("row uname", e))?;
                let level: i64 = row.get(4).map_err(|e| map_turso_err("row level", e))?;
                let vip: i64 = row.get(5).map_err(|e| map_turso_err("row vip", e))?;
                let fight_force: i64 =
                    row.get(6).map_err(|e| map_turso_err("row fight_force", e))?;
                out.push(PlayerRankRow {
                    uid: uid.max(0) as u64,
                    pid,
                    group_id,
                    uname,
                    level: level.max(0) as u32,
                    vip: vip.max(0) as u32,
                    fight_force: fight_force.max(0) as u64,
                });
            }
            Ok(out)
        })
    }
}

async fn init_schema(conn: &Connection) -> Result<()> {
    let stmts = [
        "CREATE TABLE IF NOT EXISTS accounts (
            pid TEXT PRIMARY KEY NOT NULL,
            username TEXT NOT NULL,
            payload_json TEXT NOT NULL,
            updated_at INTEGER NOT NULL
        )",
        "CREATE INDEX IF NOT EXISTS idx_accounts_username ON accounts (username)",
        "CREATE TABLE IF NOT EXISTS players (
            uid INTEGER PRIMARY KEY NOT NULL,
            pid TEXT NOT NULL,
            group_id TEXT NOT NULL,
            uname TEXT NOT NULL,
            level INTEGER NOT NULL,
            vip INTEGER NOT NULL,
            fight_force INTEGER NOT NULL,
            revision INTEGER NOT NULL,
            payload_json TEXT NOT NULL,
            updated_at INTEGER NOT NULL
        )",
        "CREATE INDEX IF NOT EXISTS idx_players_pid_group ON players (pid, group_id)",
        "CREATE INDEX IF NOT EXISTS idx_players_fight_force ON players (fight_force DESC)",
        "CREATE TABLE IF NOT EXISTS kv_state (
            key TEXT PRIMARY KEY NOT NULL,
            payload_json TEXT NOT NULL,
            updated_at INTEGER NOT NULL
        )",
        "CREATE TABLE IF NOT EXISTS events_catalog (
            event_key TEXT PRIMARY KEY NOT NULL,
            bucket TEXT NOT NULL,
            duration_days INTEGER NOT NULL,
            version INTEGER NOT NULL,
            enabled INTEGER NOT NULL DEFAULT 1,
            csv_data TEXT NOT NULL,
            updated_at INTEGER NOT NULL
        )",
        "CREATE INDEX IF NOT EXISTS idx_events_catalog_bucket ON events_catalog (bucket)",
    ];
    for sql in stmts {
        conn.execute(sql, ())
            .await
            .map_err(|e| map_turso_err("init schema", e))?;
    }
    Ok(())
}

async fn query_count(conn: &Connection, sql: &str) -> Result<usize> {
    let mut rows = conn
        .query(sql, ())
        .await
        .map_err(|e| map_turso_err("count query", e))?;
    if let Some(row) = rows
        .next()
        .await
        .map_err(|e| map_turso_err("count row", e))?
    {
        let n: i64 = row.get(0).map_err(|e| map_turso_err("count col", e))?;
        Ok(n.max(0) as usize)
    } else {
        Ok(0)
    }
}

async fn exec_upsert_account(
    conn: &Connection,
    acc: &Account,
    payload: &str,
    now_ts: u64,
) -> Result<()> {
    conn.execute(
        "INSERT INTO accounts (pid, username, payload_json, updated_at)
         VALUES (?1, ?2, ?3, ?4)
         ON CONFLICT(pid) DO UPDATE SET
            username = excluded.username,
            payload_json = excluded.payload_json,
            updated_at = excluded.updated_at",
        (
            acc.pid.as_str(),
            acc.username.as_str(),
            payload,
            now_ts as i64,
        ),
    )
    .await
    .map_err(|e| map_turso_err("upsert account", e))?;
    Ok(())
}

async fn exec_upsert_player(
    conn: &Connection,
    player: &PlayerProfile,
    payload: &str,
    now_ts: u64,
) -> Result<()> {
    conn.execute(
        "INSERT INTO players (uid, pid, group_id, uname, level, vip, fight_force, revision, payload_json, updated_at)
         VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10)
         ON CONFLICT(uid) DO UPDATE SET
            pid = excluded.pid,
            group_id = excluded.group_id,
            uname = excluded.uname,
            level = excluded.level,
            vip = excluded.vip,
            fight_force = excluded.fight_force,
            revision = excluded.revision,
            payload_json = excluded.payload_json,
            updated_at = excluded.updated_at",
        (
            player.uid as i64,
            player.pid.as_str(),
            player.group_id.as_str(),
            player.uname.as_str(),
            player.level as i64,
            player.vip as i64,
            player.fc as i64,
            player.revision as i64,
            payload,
            now_ts as i64,
        ),
    )
    .await
    .map_err(|e| map_turso_err("upsert player", e))?;
    Ok(())
}

async fn exec_set_kv(conn: &Connection, key: &str, payload: &str, now_ts: u64) -> Result<()> {
    conn.execute(
        "INSERT INTO kv_state (key, payload_json, updated_at)
         VALUES (?1, ?2, ?3)
         ON CONFLICT(key) DO UPDATE SET
            payload_json = excluded.payload_json,
            updated_at = excluded.updated_at",
        (key, payload, now_ts as i64),
    )
    .await
    .map_err(|e| map_turso_err("upsert kv_state", e))?;
    Ok(())
}

async fn exec_upsert_event_catalog(
    conn: &Connection,
    row: &EventCatalogRow,
    now_ts: u64,
) -> Result<()> {
    conn.execute(
        "INSERT INTO events_catalog (event_key, bucket, duration_days, version, enabled, csv_data, updated_at)
         VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7)
         ON CONFLICT(event_key) DO UPDATE SET
            bucket = excluded.bucket,
            duration_days = excluded.duration_days,
            version = excluded.version,
            enabled = excluded.enabled,
            csv_data = excluded.csv_data,
            updated_at = excluded.updated_at",
        (
            row.event_key.as_str(),
            row.bucket.as_str(),
            i64::from(row.duration_days),
            row.version as i64,
            if row.enabled { 1i64 } else { 0i64 },
            row.csv_data.as_str(),
            now_ts as i64,
        ),
    )
    .await
    .map_err(|e| map_turso_err("upsert events_catalog", e))?;
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::models::StarterPackConfig;
    use std::sync::atomic::{AtomicU64, Ordering};

    static DB_TEST_SEQ: AtomicU64 = AtomicU64::new(1);

    fn temp_db_path(label: &str) -> (PathBuf, PathBuf) {
        let id = DB_TEST_SEQ.fetch_add(1, Ordering::Relaxed);
        let dir = std::env::temp_dir().join(format!(
            "gserver_turso_test_{label}_{}_{id}",
            std::process::id()
        ));
        fs::create_dir_all(&dir).unwrap();
        let db = dir.join("gserver.db");
        (dir, db)
    }

    #[test]
    fn turso_crud_ranklist_and_reopen_persistence() {
        let (dir, db_path) = temp_db_path("crud");
        let cfg = StarterPackConfig::default();

        {
            let db = TursoDb::open(&db_path).expect("open turso");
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
            p1.fc = 250_000;
            p1.level = 42;
            p1.vip = 16;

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
            p2.fc = 999_999;
            p2.level = 80;
            p2.vip = 15;

            db.upsert_character_and_account(&p1, &acc, 50_002, 1_700_000_000)
                .unwrap();
            db.upsert_player(&p2, 1_700_000_005).unwrap();
            db.set_kv("events_schedule", "{\"version\":1,\"active\":[101,102]}", 1_700_000_010)
                .unwrap();

            assert_eq!(db.count_rows().unwrap(), (1, 2));
        }

        // Reopen from disk and verify ACID persistence + SQL ORDER BY leaderboard
        let reopened = TursoDb::open(&db_path).expect("reopen turso");
        assert_eq!(reopened.count_rows().unwrap(), (1, 2));
        assert_eq!(reopened.get_next_uid().unwrap(), Some(50_002));
        assert_eq!(
            reopened.get_kv("events_schedule").unwrap().as_deref(),
            Some("{\"version\":1,\"active\":[101,102]}")
        );

        let top = reopened.query_top_players_by_fight_force(10).unwrap();
        assert_eq!(top.len(), 2);
        assert_eq!(top[0].uid, 50_002);
        assert_eq!(top[0].uname, "LữBố");
        assert_eq!(top[0].fight_force, 999_999);
        assert_eq!(top[1].uid, 50_001);
        assert_eq!(top[1].uname, "TriệuVân");
        assert_eq!(top[1].level, 42);
        assert_eq!(top[1].vip, 16);

        let loaded_players = reopened.load_all_players().unwrap();
        assert_eq!(loaded_players[&50_001].uname, "TriệuVân");
        assert_eq!(loaded_players[&50_001].vip, 16);

        // Verify `events_catalog` SQL table CRUD & persistence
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
        assert_eq!(loaded_ev.len(), 2);
        assert_eq!(loaded_ev[0].event_key, "activity_festival_newyear");
        assert!(loaded_ev[0].enabled);
        assert_eq!(loaded_ev[1].event_key, "activity_festival_redbag");
        assert!(!loaded_ev[1].enabled);

        let _ = fs::remove_dir_all(&dir);
    }
}
