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
