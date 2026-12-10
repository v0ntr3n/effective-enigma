//! Embedded local Turso (pure-Rust SQLite-compatible) persistence backend for `gserver-player`.

use std::collections::BTreeMap;
use std::fs;
use std::future::Future;
use std::path::{Path, PathBuf};

use tokio::runtime::{Builder as RuntimeBuilder, Runtime};
use turso::{Builder as TursoBuilder, Connection, Database};

use crate::error::{PlayerError, Result};
use crate::json::JsonValue;
use crate::models::{Account, PlayerProfile};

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

pub struct TursoDb {
    path: PathBuf,
    rt: Runtime,
    _db: Database,
    conn: Connection,
}

fn db_err(ctx: &str, err: impl std::fmt::Display) -> PlayerError {
    PlayerError::Database(format!("{ctx}: {err}"))
}

async fn run_in_tx<F>(conn: &Connection, ctx: &str, fut: F) -> Result<()>
where
    F: Future<Output = Result<()>>,
{
    conn.execute("BEGIN IMMEDIATE", ())
        .await
        .map_err(|e| db_err(ctx, e))?;
    match fut.await {
        Ok(()) => conn
            .execute("COMMIT", ())
            .await
            .map(|_| ())
            .map_err(|e| db_err(ctx, e)),
        Err(err) => {
            let _ = conn.execute("ROLLBACK", ()).await;
            Err(err)
        }
    }
}

impl TursoDb {
    pub fn open(path: impl AsRef<Path>) -> Result<Self> {
        let path = path.as_ref().to_path_buf();
        if let Some(parent) = path.parent() {
            fs::create_dir_all(parent)?;
        }
        let rt = RuntimeBuilder::new_current_thread()
            .enable_all()
            .build()
            .map_err(|e| db_err("create Tokio runtime", e))?;
        let path_str = path.to_string_lossy().to_string();
        let (db, conn) = rt.block_on(async {
            let db = TursoBuilder::new_local(&path_str)
                .build()
                .await
                .map_err(|e| db_err("open local Turso", e))?;
            let conn = db.connect().map_err(|e| db_err("connect local Turso", e))?;
            init_schema(&conn).await?;
            Ok::<_, PlayerError>((db, conn))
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

    pub fn count_rows(&self) -> Result<(usize, usize)> {
        self.rt.block_on(async {
            Ok((
                query_count(&self.conn, "SELECT COUNT(*) FROM accounts").await?,
                query_count(&self.conn, "SELECT COUNT(*) FROM players").await?,
            ))
        })
    }

    pub fn load_all_accounts(&self) -> Result<BTreeMap<String, Account>> {
        self.rt.block_on(async {
            let mut rows = self
                .conn
                .query(
                    "SELECT pid, payload_json FROM accounts ORDER BY pid ASC",
                    (),
                )
                .await
                .map_err(|e| db_err("select accounts", e))?;
            let mut out = BTreeMap::new();
            while let Some(row) = rows
                .next()
                .await
                .map_err(|e| db_err("iterate accounts", e))?
            {
                let pid: String = row.get(0).map_err(|e| db_err("accounts.pid", e))?;
                let payload: String = row.get(1).map_err(|e| db_err("accounts.payload_json", e))?;
                let mut acc = Account::from_json(&JsonValue::parse(&payload)?)?;
                acc.pid = pid.clone();
                out.insert(pid, acc);
            }
            Ok(out)
        })
    }

    pub fn load_all_players(&self) -> Result<BTreeMap<u64, PlayerProfile>> {
        self.rt.block_on(async {
            let mut rows = self
                .conn
                .query("SELECT uid, payload_json FROM players ORDER BY uid ASC", ())
                .await
                .map_err(|e| db_err("select players", e))?;
            let mut out = BTreeMap::new();
            while let Some(row) = rows
                .next()
                .await
                .map_err(|e| db_err("iterate players", e))?
            {
                let payload: String = row.get(1).map_err(|e| db_err("players.payload_json", e))?;
                let player = PlayerProfile::from_storage_json(&JsonValue::parse(&payload)?)?;
                out.insert(player.uid, player);
            }
            Ok(out)
        })
    }

    pub fn upsert_account(&self, acc: &Account, now_ts: u64) -> Result<()> {
        let payload = acc.to_json().to_json_string();
        self.rt
            .block_on(exec_upsert_account(&self.conn, acc, &payload, now_ts))
    }

    pub fn upsert_player(&self, player: &PlayerProfile, now_ts: u64) -> Result<()> {
        let payload = player.to_storage_json().to_json_string();
        self.rt
            .block_on(exec_upsert_player(&self.conn, player, &payload, now_ts))
    }

    pub fn upsert_players_batch<'a, I>(&self, players: I, now_ts: u64) -> Result<()>
    where
        I: IntoIterator<Item = &'a PlayerProfile>,
    {
        let player_rows: Vec<_> = players
            .into_iter()
            .map(|p| (p, p.to_storage_json().to_json_string()))
            .collect();
        if player_rows.is_empty() {
            return Ok(());
        }
        self.rt
            .block_on(run_in_tx(&self.conn, "dirty players tx", async {
                for (player, payload) in &player_rows {
                    exec_upsert_player(&self.conn, player, payload, now_ts).await?;
                }
                Ok(())
            }))
    }

    pub fn upsert_character_and_account(
        &self,
        player: &PlayerProfile,
        acc: &Account,
        next_uid: u64,
        now_ts: u64,
    ) -> Result<()> {
        let p_str = player.to_storage_json().to_json_string();
        let a_str = acc.to_json().to_json_string();
        let next_str = next_uid.to_string();
        self.rt
            .block_on(run_in_tx(&self.conn, "character tx", async {
                exec_upsert_player(&self.conn, player, &p_str, now_ts).await?;
                exec_upsert_account(&self.conn, acc, &a_str, now_ts).await?;
                exec_set_kv(&self.conn, "meta:next_uid", &next_str, now_ts).await
            }))
    }

    pub fn bulk_migrate(
        &self,
        accounts: &BTreeMap<String, Account>,
        players: &BTreeMap<u64, PlayerProfile>,
        cross_guild: Option<&JsonValue>,
        next_uid: u64,
        now_ts: u64,
    ) -> Result<()> {
        let acc_rows: Vec<_> = accounts
            .values()
            .map(|a| (a, a.to_json().to_json_string()))
            .collect();
        let player_rows: Vec<_> = players
            .values()
            .map(|p| (p, p.to_storage_json().to_json_string()))
            .collect();
        let cg_str = cross_guild.map(JsonValue::to_json_string);
        let next_str = next_uid.to_string();
        self.rt.block_on(run_in_tx(&self.conn, "migrate tx", async {
            for (acc, payload) in &acc_rows {
                exec_upsert_account(&self.conn, acc, payload, now_ts).await?;
            }
            for (player, payload) in &player_rows {
                exec_upsert_player(&self.conn, player, payload, now_ts).await?;
            }
            if let Some(ref cg) = cg_str {
                exec_set_kv(&self.conn, "cross_guilds", cg, now_ts).await?;
            }
            exec_set_kv(&self.conn, "meta:next_uid", &next_str, now_ts).await
        }))
    }

    pub fn get_kv(&self, key: &str) -> Result<Option<String>> {
        self.rt.block_on(async {
            let mut rows = self
                .conn
                .query("SELECT payload_json FROM kv_state WHERE key = ?1", [key])
                .await
                .map_err(|e| db_err("select kv_state", e))?;
            match rows.next().await.map_err(|e| db_err("next kv_state", e))? {
                Some(row) => Ok(Some(
                    row.get(0).map_err(|e| db_err("kv_state.payload_json", e))?,
                )),
                None => Ok(None),
            }
        })
    }

    pub fn set_kv(&self, key: &str, payload: &str, now_ts: u64) -> Result<()> {
        self.rt
            .block_on(exec_set_kv(&self.conn, key, payload, now_ts))
    }

    pub fn get_next_uid(&self) -> Result<Option<u64>> {
        Ok(self
            .get_kv("meta:next_uid")?
            .and_then(|s| s.parse::<u64>().ok()))
    }

    pub fn count_events_catalog(&self) -> Result<usize> {
        self.rt.block_on(query_count(
            &self.conn,
            "SELECT COUNT(*) FROM events_catalog",
        ))
    }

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
                .map_err(|e| db_err("select events_catalog", e))?;
            let mut out = Vec::new();
            while let Some(row) = rows
                .next()
                .await
                .map_err(|e| db_err("iterate events_catalog", e))?
            {
                out.push(EventCatalogRow {
                    event_key: row.get(0).map_err(|e| db_err("event_key", e))?,
                    bucket: row.get(1).map_err(|e| db_err("bucket", e))?,
                    duration_days: row
                        .get::<i64>(2)
                        .map_err(|e| db_err("duration_days", e))?
                        .max(1) as u32,
                    version: row.get::<i64>(3).map_err(|e| db_err("version", e))?.max(1) as u64,
                    enabled: row.get::<i64>(4).map_err(|e| db_err("enabled", e))? != 0,
                    csv_data: row.get(5).map_err(|e| db_err("csv_data", e))?,
                });
            }
            Ok(out)
        })
    }

    pub fn upsert_event_catalog(&self, row: &EventCatalogRow, now_ts: u64) -> Result<()> {
        self.rt
            .block_on(exec_upsert_event_catalog(&self.conn, row, now_ts))
    }

    pub fn bulk_upsert_events_catalog(&self, rows: &[EventCatalogRow], now_ts: u64) -> Result<()> {
        self.rt
            .block_on(run_in_tx(&self.conn, "events_catalog tx", async {
                for row in rows {
                    exec_upsert_event_catalog(&self.conn, row, now_ts).await?;
                }
                Ok(())
            }))
    }

    pub fn query_top_players_by_fight_force(&self, limit: usize) -> Result<Vec<PlayerRankRow>> {
        let lim = limit.max(1) as i64;
        self.rt.block_on(async {
            let mut rows = self
                .conn
                .query(
                    "SELECT uid, pid, group_id, uname, level, vip, fight_force \
                     FROM players ORDER BY fight_force DESC, level DESC, uid ASC LIMIT ?1",
                    [lim],
                )
                .await
                .map_err(|e| db_err("query top players", e))?;
            let mut out = Vec::new();
            while let Some(row) = rows
                .next()
                .await
                .map_err(|e| db_err("iterate top players", e))?
            {
                out.push(PlayerRankRow {
                    uid: row.get::<i64>(0).map_err(|e| db_err("uid", e))?.max(0) as u64,
                    pid: row.get(1).map_err(|e| db_err("pid", e))?,
                    group_id: row.get(2).map_err(|e| db_err("group_id", e))?,
                    uname: row.get(3).map_err(|e| db_err("uname", e))?,
                    level: row.get::<i64>(4).map_err(|e| db_err("level", e))?.max(0) as u32,
                    vip: row.get::<i64>(5).map_err(|e| db_err("vip", e))?.max(0) as u32,
                    fight_force: row
                        .get::<i64>(6)
                        .map_err(|e| db_err("fight_force", e))?
                        .max(0) as u64,
                });
            }
            Ok(out)
        })
    }
}

async fn init_schema(conn: &Connection) -> Result<()> {
    for (pragma, val) in [
        ("journal_mode", "WAL"),
        ("synchronous", "NORMAL"),
        ("temp_store", "MEMORY"),
        ("busy_timeout", "5000"),
    ] {
        if let Err(err) = conn.pragma_update(pragma, val).await {
            tracing::debug!(pragma, value = val, error = %err, "Turso pragma skipped");
        }
    }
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
        conn.execute(sql, ()).await.map_err(|e| db_err("init schema", e))?;
    }
    Ok(())
}

async fn query_count(conn: &Connection, sql: &str) -> Result<usize> {
    let mut rows = conn
        .query(sql, ())
        .await
        .map_err(|e| db_err("count query", e))?;
    match rows.next().await.map_err(|e| db_err("count row", e))? {
        Some(row) => Ok(row
            .get::<i64>(0)
            .map_err(|e| db_err("count col", e))?
            .max(0) as usize),
        None => Ok(0),
    }
}

async fn exec_upsert_account(
    conn: &Connection,
    acc: &Account,
    payload: &str,
    now_ts: u64,
) -> Result<()> {
    conn.execute(
        "INSERT INTO accounts (pid, username, payload_json, updated_at) VALUES (?1, ?2, ?3, ?4) \
         ON CONFLICT(pid) DO UPDATE SET username = excluded.username, payload_json = excluded.payload_json, updated_at = excluded.updated_at",
        (acc.pid.as_str(), acc.username.as_str(), payload, now_ts as i64),
    ).await.map(|_| ()).map_err(|e| db_err("upsert account", e))
}

async fn exec_upsert_player(
    conn: &Connection,
    p: &PlayerProfile,
    payload: &str,
    now_ts: u64,
) -> Result<()> {
    conn.execute(
        "INSERT INTO players (uid, pid, group_id, uname, level, vip, fight_force, revision, payload_json, updated_at) \
         VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10) \
         ON CONFLICT(uid) DO UPDATE SET pid = excluded.pid, group_id = excluded.group_id, uname = excluded.uname, \
         level = excluded.level, vip = excluded.vip, fight_force = excluded.fight_force, revision = excluded.revision, \
         payload_json = excluded.payload_json, updated_at = excluded.updated_at",
        (p.uid as i64, p.pid.as_str(), p.group_id.as_str(), p.uname.as_str(), p.level as i64, p.vip as i64, p.fc as i64, p.revision as i64, payload, now_ts as i64),
    ).await.map(|_| ()).map_err(|e| db_err("upsert player", e))
}

async fn exec_set_kv(conn: &Connection, key: &str, payload: &str, now_ts: u64) -> Result<()> {
    conn.execute(
        "INSERT INTO kv_state (key, payload_json, updated_at) VALUES (?1, ?2, ?3) \
         ON CONFLICT(key) DO UPDATE SET payload_json = excluded.payload_json, updated_at = excluded.updated_at",
        (key, payload, now_ts as i64),
    ).await.map(|_| ()).map_err(|e| db_err("upsert kv_state", e))
}

async fn exec_upsert_event_catalog(
    conn: &Connection,
    r: &EventCatalogRow,
    now_ts: u64,
) -> Result<()> {
    conn.execute(
        "INSERT INTO events_catalog (event_key, bucket, duration_days, version, enabled, csv_data, updated_at) \
         VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7) \
         ON CONFLICT(event_key) DO UPDATE SET bucket = excluded.bucket, duration_days = excluded.duration_days, \
         version = excluded.version, enabled = excluded.enabled, csv_data = excluded.csv_data, updated_at = excluded.updated_at",
        (r.event_key.as_str(), r.bucket.as_str(), i64::from(r.duration_days), r.version as i64, i64::from(r.enabled), r.csv_data.as_str(), now_ts as i64),
    ).await.map(|_| ()).map_err(|e| db_err("upsert events_catalog", e))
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

        let reopened = TursoDb::open(&db_path).expect("reopen turso");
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
