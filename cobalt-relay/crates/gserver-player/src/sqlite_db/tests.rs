use super::*;
use crate::models::StarterPackConfig;
use std::sync::atomic::{AtomicU64, Ordering};

static DB_TEST_SEQ: AtomicU64 = AtomicU64::new(1);

#[test]
fn sqlite_crud_ranklist_and_reopen_persistence() {
    let id = DB_TEST_SEQ.fetch_add(1, Ordering::Relaxed);
    let dir = std::env::temp_dir().join(format!(
        "gserver_sqlite_test_crud_{}_{id}",
        std::process::id()
    ));
    fs::create_dir_all(&dir).unwrap();
    let db_path = dir.join("gserver.db");
    let cfg = StarterPackConfig::default();

    {
        let db = SqliteDb::open(&db_path).expect("open sqlite");
        assert_eq!(db.count_rows().unwrap(), (0, 0));
        let acc = Account {
            pid: "pid_t1".into(),
            qid: "qid_t1".into(),
            username: "sqlite_hero".into(),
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

    let reopened = SqliteDb::open(&db_path).expect("reopen sqlite");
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

#[test]
fn flush_barrier_commits_write_behind_before_independent_read_without_sleep() {
    let id = DB_TEST_SEQ.fetch_add(1, Ordering::Relaxed);
    let dir = std::env::temp_dir().join(format!(
        "gserver_sqlite_flush_barrier_{}_{id}",
        std::process::id()
    ));
    fs::create_dir_all(&dir).unwrap();
    let db_path = dir.join("gserver.db");
    let cfg = StarterPackConfig::default();

    let db = SqliteDb::open(&db_path).expect("open sqlite");
    let mut p = PlayerProfile::new_character(
        60_001,
        "pid_fb",
        "2900161",
        1,
        "BarrierHero",
        1_700_000_000,
        &cfg,
    )
    .unwrap();
    p.level = 10;
    p.fc = 12_345;
    p.revision = 1;
    db.enqueue_player_write_behind(&p, 1_700_000_001).unwrap();

    // Rapid second async update to same uid should coalesce ahead of the barrier.
    p.level = 99;
    p.fc = 888_888;
    p.revision = 2;
    db.enqueue_player_write_behind(&p, 1_700_000_002).unwrap();

    // Explicit FlushBarrier guarantees WAL commit without any sleep().
    db.flush_barrier().expect("flush_barrier must commit");

    // Independent read-only SQLite connection immediately observes the latest committed row.
    let ro =
        rusqlite::Connection::open_with_flags(&db_path, rusqlite::OpenFlags::SQLITE_OPEN_READ_ONLY)
            .expect("open independent read-only connection");
    let (uname, level, fc, revision): (String, u32, i64, i64) = ro
        .query_row(
            "SELECT uname, level, fight_force, revision FROM players WHERE uid = ?1",
            [60_001i64],
            |row| Ok((row.get(0)?, row.get(1)?, row.get(2)?, row.get(3)?)),
        )
        .expect("committed row must be immediately visible after FlushBarrier");
    assert_eq!(
        (uname.as_str(), level, fc, revision),
        ("BarrierHero", 99, 888_888, 2)
    );

    // Also verify non-blocking handle.enqueue_flush_barrier() oneshot API.
    let handle = db.flush_handle();
    p.level = 120;
    p.revision = 3;
    db.enqueue_player_write_behind(&p, 1_700_000_003).unwrap();
    let rx = handle
        .enqueue_flush_barrier()
        .expect("enqueue_flush_barrier");
    rx.recv()
        .expect("barrier signal")
        .expect("barrier commit ok");

    let (level2, rev2): (u32, i64) = ro
        .query_row(
            "SELECT level, revision FROM players WHERE uid = ?1",
            [60_001i64],
            |row| Ok((row.get(0)?, row.get(1)?)),
        )
        .expect("second barrier row visible");
    assert_eq!((level2, rev2), (120, 3));

    let stats = db.group_commit_stats();
    assert!(stats.total_commit_batches >= 2);
    assert!(stats.total_write_ops >= 2);

    drop(ro);
    drop(db);
    let _ = fs::remove_dir_all(&dir);
}

#[test]
fn memvfs_template_clones_isolated_writable_dbs_with_512b_delete_header() {
    let tpl = SqliteMemTemplate::global().expect("build global memvfs template");
    let raw = tpl.snapshot_bytes();
    assert!(
        raw.len() >= 512,
        "serialized template must contain at least one 512B SQLite page"
    );
    assert_eq!(&raw[..16], b"SQLite format 3\0");
    assert_eq!(
        u16::from_be_bytes([raw[16], raw[17]]),
        memvfs::MEMVFS_PAGE_SIZE as u16,
        "serialized SQLite header must encode 512-byte page_size"
    );
    assert_eq!(
        (raw[18], raw[19]),
        (1, 1),
        "serialized SQLite header must use rollback journal format (1, 1), never WAL (2, 2)"
    );

    let conn_a = tpl.clone_in_memory().expect("clone writable memvfs A");
    let conn_b = tpl.clone_in_memory().expect("clone writable memvfs B");

    // Touch schema first so SQLite loads page 1 header from the deserialized buffer.
    let initial_count: i64 = conn_a
        .query_row("SELECT COUNT(*) FROM kv_state", [], |row| row.get(0))
        .expect("read schema from cloned memvfs DB");
    assert_eq!(initial_count, 0);

    let page_size: i64 = conn_a
        .query_row("PRAGMA page_size", [], |row| row.get(0))
        .expect("read page_size");
    assert_eq!(page_size, i64::from(memvfs::MEMVFS_PAGE_SIZE));

    let journal_mode: String = conn_a
        .query_row("PRAGMA journal_mode", [], |row| row.get(0))
        .expect("read journal_mode");
    assert_ne!(
        journal_mode.to_ascii_lowercase(),
        "wal",
        "memvfs template must never carry WAL header"
    );

    conn_a
        .execute(
            "INSERT INTO kv_state (key, payload_json, updated_at) VALUES (?1, ?2, ?3)",
            rusqlite::params!["k_iso", "{\"clone\":\"A\"}", 1_700_000_000i64],
        )
        .expect("cloned memvfs DB must be writable and resizeable");

    let count_a: i64 = conn_a
        .query_row("SELECT COUNT(*) FROM kv_state", [], |row| row.get(0))
        .unwrap();
    let count_b: i64 = conn_b
        .query_row("SELECT COUNT(*) FROM kv_state", [], |row| row.get(0))
        .unwrap();
    assert_eq!((count_a, count_b), (1, 0));

    let ro = tpl
        .clone_in_memory_read_only()
        .expect("clone read-only memvfs");
    assert!(
        ro.execute(
            "INSERT INTO kv_state (key, payload_json, updated_at) VALUES ('ro', '{}', 1)",
            [],
        )
        .is_err(),
        "read-only memvfs clone must reject writes"
    );
}

#[test]
fn memvfs_cloned_sqlite_db_supports_flush_barrier_and_snapshot_determinism() {
    let cfg = StarterPackConfig::default();
    let mut p = PlayerProfile::new_character(
        70_001,
        "pid_mem",
        "2900161",
        1,
        "MemHero",
        1_700_000_000,
        &cfg,
    )
    .unwrap();
    p.level = 55;
    p.fc = 333_333;
    p.revision = 4;

    let db1 = SqliteDb::open_in_memory_cloned().expect("open cloned memvfs db1");
    db1.enqueue_player_write_behind(&p, 1_700_000_010).unwrap();
    db1.flush_barrier()
        .expect("flush_barrier on memvfs SqliteDb");
    let loaded1 = db1.load_all_players().unwrap();
    assert_eq!(loaded1[&70_001].level, 55);
    assert_eq!(loaded1[&70_001].fc, 333_333);
    let snap1 = db1.serialize_snapshot().expect("serialize db1");

    let db2 = SqliteDb::open_in_memory_cloned().expect("open cloned memvfs db2");
    db2.enqueue_player_write_behind(&p, 1_700_000_010).unwrap();
    db2.flush_barrier()
        .expect("flush_barrier on memvfs SqliteDb 2");
    let snap2 = db2.serialize_snapshot().expect("serialize db2");

    assert_eq!(
        snap1, snap2,
        "two independent memvfs clones applying identical writes must produce identical SQLite bytes"
    );
}
