use super::*;
use crate::rpc_ctx::parse_sell_bag_entries;
use crate::rpc_ctx::*;
use gserver_protocol::Value;

pub(super) fn boot_player_env(
    suffix: &str,
    pid: &str,
    uname: &str,
    now_ts: u64,
) -> (
    std::path::PathBuf,
    PlayerStore,
    GameplayEngine,
    GameDataStore,
    u64,
) {
    let tmp_dir = std::env::temp_dir().join(format!("{suffix}_{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&tmp_dir);
    std::fs::create_dir_all(&tmp_dir).expect("create temp test dir");
    let mut store = PlayerStore::open(&tmp_dir, gserver_player::StarterPackConfig::default())
        .expect("open PlayerStore");
    store
        .register_account(pid, pid, uname, "tok", now_ts)
        .expect("register account");
    let uid = store
        .create_character(pid, "game2900161", 1, uname, now_ts)
        .expect("create character")
        .uid;
    let mut gameplay = GameplayEngine::new(1);
    let data_store = GameDataStore::new_embedded();
    resync_gameplay_with_store(&store, &mut gameplay, &data_store, uid);
    (tmp_dir, store, gameplay, data_store, uid)
}

#[allow(clippy::too_many_arguments)]
pub(super) fn call(
    store: &mut PlayerStore,
    gameplay: &mut GameplayEngine,
    data_store: &GameDataStore,
    uid: u64,
    now_ts: u64,
    seq: u64,
    method: &str,
    args: Vec<Value>,
) -> Result<PlayerRpcSuccess, String> {
    try_handle_player_rpc(
        store,
        gameplay,
        data_store,
        uid,
        &RpcRequest::with_seq_id(method, seq, args, "tok"),
        now_ts,
    )
    .expect("handled")
}

#[test]
fn cb8_parse_sell_bag_entries_rejects_invalid_assoc0_and_preserves_valid_forms() {
    for (seq, assoc_key, assoc_val) in [
        (
            1u64,
            "0",
            Value::dense_array(vec![Value::Int(0), Value::Int(1)]),
        ),
        (
            4u64,
            "1",
            Value::dense_array(vec![Value::Int(0), Value::Int(1)]),
        ),
        (
            5u64,
            "stray",
            Value::dense_array(vec![Value::Int(30005), Value::Int(1)]),
        ),
    ] {
        let req = RpcRequest::with_seq_id(
            "bag.sellItems",
            seq,
            vec![Value::Array {
                dense: vec![Value::dense_array(vec![Value::Int(30005), Value::Int(1)])],
                assoc: vec![(assoc_key.to_string(), assoc_val)],
            }],
            "tok",
        );
        assert_eq!(
            parse_sell_bag_entries(&req).unwrap_err(),
            "invalid_sell_entry"
        );
    }

    let mut zero_req = RpcRequest::with_seq_id("bag.sellItems", 2, vec![], "tok");
    zero_req.raw_args = Some(Value::Array {
        dense: vec![Value::Int(1)],
        assoc: vec![("0".to_string(), Value::Int(0))],
    });
    assert_eq!(
        parse_sell_bag_entries(&zero_req).unwrap_err(),
        "invalid_sell_entry"
    );

    let scalar_req = RpcRequest::with_seq_id(
        "bag.sellItem",
        3,
        vec![Value::Int(30005), Value::Int(2)],
        "tok",
    );
    let parsed = parse_sell_bag_entries(&scalar_req).expect("valid scalar sellItem");
    assert_eq!(parsed.len(), 1);
    assert_eq!((parsed[0].gid, parsed[0].num), (30005, Some(2)));
}

#[test]
fn pillar13_shared_mine_cross_player_visibility_win_gate_and_tm_isolation() {
    let now_ts = 1_700_020_000u64;
    let (tmp_dir, mut store, mut gameplay, data_store, uid_a) =
        boot_player_env("gserver_p13_mine_test", "pid_mine_a", "MinerA", now_ts);
    store
        .register_account("pid_mine_b", "pid_mine_b", "MinerB", "tok_b", now_ts)
        .unwrap();
    let uid_b = store
        .create_character("pid_mine_b", "game2900161", 1, "MinerB", now_ts)
        .unwrap()
        .uid;
    store
        .register_account("pid_mine_c", "pid_mine_c", "WeakMinerC", "tok_c", now_ts)
        .unwrap();
    let uid_c = store
        .create_character("pid_mine_c", "game2900161", 2, "WeakMinerC", now_ts)
        .unwrap()
        .uid;

    store
        .mutate_player(uid_a, now_ts, |p| {
            p.level = 50;
            for h in p.heroes.values_mut() {
                h.level = 50;
                h.evolve_level = 8;
            }
            p.recalculate_fight_force();
            Ok(())
        })
        .unwrap();
    store
        .mutate_player(uid_b, now_ts, |p| {
            p.level = 95;
            for h in p.heroes.values_mut() {
                h.level = 95;
                h.evolve_level = 15;
            }
            p.recalculate_fight_force();
            Ok(())
        })
        .unwrap();
    resync_gameplay_with_store(&store, &mut gameplay, &data_store, uid_a);
    resync_gameplay_with_store(&store, &mut gameplay, &data_store, uid_b);
    resync_gameplay_with_store(&store, &mut gameplay, &data_store, uid_c);

    let cap_a = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        now_ts,
        1,
        "mine.attack",
        vec![Value::Int(1001), Value::Int(2), Value::Int(0)],
    )
    .expect("A occupies pit");
    assert_eq!(cap_a.ret.get_field("is_win"), Some(&Value::Bool(true)));

    let page_b = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_b,
        now_ts,
        2,
        "mine.getPageInfo",
        vec![Value::dense_array(vec![Value::Int(1001)])],
    )
    .expect("B views page 1001");
    if let Some(Value::Array { dense, .. }) = page_b.ret.get_field("1001") {
        assert_eq!(dense.len(), 1);
        assert_eq!(
            dense[0].get_field("uname").and_then(Value::as_str),
            Some("MinerA")
        );
        assert_eq!(
            dense[0].get_field("occupant_uid").and_then(Value::as_i64),
            Some(uid_a as i64)
        );
    } else {
        panic!("expected dense pit list for page 1001");
    }

    let tm_page_b = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_b,
        now_ts,
        3,
        "tmMine.getPageInfo",
        vec![Value::dense_array(vec![Value::Int(1001)])],
    )
    .expect("B views TM page 1001");
    if let Some(Value::Array { dense, .. }) = tm_page_b.ret.get_field("1001") {
        assert!(dense.is_empty(), "Mainline pit leaked into TM mine!");
    }

    let grab_c = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_c,
        now_ts + 10,
        4,
        "mine.grabPit",
        vec![Value::Int(1001), Value::Int(2)],
    )
    .expect("Weak C attacks A");
    assert_eq!(grab_c.ret.get_field("is_win"), Some(&Value::Bool(false)));
    let page_after_c = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_b,
        now_ts + 10,
        5,
        "mine.getPageInfo",
        vec![Value::dense_array(vec![Value::Int(1001)])],
    )
    .unwrap();
    if let Some(Value::Array { dense, .. }) = page_after_c.ret.get_field("1001") {
        assert_eq!(
            dense[0].get_field("uname").and_then(Value::as_str),
            Some("MinerA")
        );
    }

    let grab_b = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_b,
        now_ts + 20,
        6,
        "mine.grabPit",
        vec![Value::Int(1001), Value::Int(2)],
    )
    .expect("Strong B grabs from A");
    assert_eq!(grab_b.ret.get_field("is_win"), Some(&Value::Bool(true)));
    let page_after_b = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        now_ts + 20,
        7,
        "mine.getPageInfo",
        vec![Value::dense_array(vec![Value::Int(1001)])],
    )
    .unwrap();
    if let Some(Value::Array { dense, .. }) = page_after_b.ret.get_field("1001") {
        assert_eq!(
            dense[0].get_field("uname").and_then(Value::as_str),
            Some("MinerB")
        );
        assert_eq!(
            dense[0].get_field("occupant_uid").and_then(Value::as_i64),
            Some(uid_b as i64)
        );
    }

    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn costume_chests_both_realms_and_categories_emit_s2c_pushes_and_equip() {
    let now_ts = 1_700_000_000u64;
    let (tmp_dir, mut store, mut gameplay, data_store, uid) =
        boot_player_env("costume_chests_e2e", "pid_costume", "CostumeTester", now_ts);

    let (companion_hid, g_fash, g_first, g_dir_fash, g_hdress, g_skin, g_title, g_frame) = store
        .mutate_player(uid, now_ts, |p| {
            let h = p.summon_hero(101, 1)?;
            let g1 = p.add_item(20_066, 1, now_ts)?[0].gid;
            let g2 = p.add_item(28_937, 1, now_ts)?[0].gid;
            let g3 = p.add_item(28_689, 1, now_ts)?[0].gid;
            let g4 = p.add_item(20_070, 1, now_ts)?[0].gid;
            let g5 = p.add_item(20_491, 2, now_ts)?[0].gid;
            let g6 = p.add_item(20_087, 1, now_ts)?[0].gid;
            let g7 = p.add_item(29_000, 1, now_ts)?[0].gid;
            Ok((h, g1, g2, g3, g4, g5, g6, g7))
        })
        .expect("seed mainline costume chests");

    let mut seq = 100u64;
    for (gid, opt_idx, expected_cb) in [
        (g_fash, Some(0), "re.dress.addDress"),
        (g_first, Some(0), "re.dress.addDress"),
        (g_dir_fash, None, "re.dress.addDress"),
        (g_hdress, Some(0), "re.dresshero.addDress"),
        (g_skin, Some(0), "re.heroSkin.addSkin"),
        (g_skin, Some(0), "re.heroSkin.addSkin"),
        (g_title, Some(0), "re.heroTitle.getNewHeroTitle"),
        (g_frame, Some(0), "user.updateUser"),
    ] {
        seq += 1;
        let mut args = vec![Value::Int(gid as i32), Value::Int(1)];
        if let Some(ix) = opt_idx {
            args.push(Value::Int(ix));
        }
        let res = call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid,
            now_ts + seq,
            seq,
            "exchange.useItemInBag",
            args,
        )
        .expect("mainline chest open ok");
        assert!(
            res.caller_pushes
                .iter()
                .any(|e| e.callback_name.as_deref() == Some(expected_cb)),
            "missing S2C push {expected_cb} when opening gid={gid}"
        );
    }

    let unlocked_hdress = store
        .get_player(uid)
        .unwrap()
        .dress_hero_info
        .first()
        .copied()
        .expect("g_hdress must unlock a companion dress");
    let hd_res = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 200,
        200,
        "dressHero.setDress",
        vec![
            Value::Int(companion_hid as i32),
            Value::Int(unlocked_hdress as i32),
        ],
    )
    .expect("dressHero.setDress ok");
    assert_eq!(hd_res.ret, Value::String("ok".into()));
    let first_frame = {
        let main_p = store.get_player(uid).unwrap();
        assert_ne!(main_p.dress_id, companion_hid as u32);
        assert_eq!(
            main_p.heroes.get(&companion_hid).unwrap().dress_id,
            unlocked_hdress
        );
        assert!(!main_p.va_avatar.is_empty());
        main_p.va_avatar[0]
    };

    let sk_all = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 201,
        201,
        "heroSkin.getAllHeroSkin",
        vec![],
    )
    .expect("heroSkin.getAllHeroSkin ok");
    assert_ne!(sk_all.ret, Value::empty_array());

    let ht_all = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 202,
        202,
        "heroTitle.getAllHeroTitle",
        vec![],
    )
    .expect("heroTitle.getAllHeroTitle ok");
    assert_ne!(ht_all.ret, Value::empty_array());

    let av_set = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 203,
        203,
        "avatar.setAvatar",
        vec![Value::Int(first_frame as i32)],
    )
    .expect("avatar.setAvatar ok");
    assert_eq!(av_set.ret, Value::String("ok".into()));
    assert_eq!(store.get_player(uid).unwrap().avatar_id, first_frame);

    store
        .create_tm_character(uid, 101, now_ts + 300)
        .expect("create tm character");
    store.set_tm_scope(true);
    let (g_tm_28722, g_tm_28929, g_tm_20539, g_tm_20413, g_tm_20554) = store
        .mutate_player(uid, now_ts + 301, |p| {
            assert!(p.is_tm_profile());
            Ok((
                p.add_item(28_722, 1, now_ts)?[0].gid,
                p.add_item(28_929, 1, now_ts)?[0].gid,
                p.add_item(20_539, 1, now_ts)?[0].gid,
                p.add_item(20_413, 1, now_ts)?[0].gid,
                p.add_item(20_554, 1, now_ts)?[0].gid,
            ))
        })
        .expect("seed tm costume chests");

    for (gid, expected_cb) in [
        (g_tm_28722, "re.tmDress.addDress"),
        (g_tm_28929, "re.tmDress.addDress"),
        (g_tm_20539, "re.tmDress.addDress"),
        (g_tm_20413, "re.tmDresshero.addDress"),
        (g_tm_20554, "re.tmHeroSkin.addSkin"),
    ] {
        seq += 1;
        let res = call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid,
            now_ts + 300 + seq,
            300 + seq,
            "tmExchange.useItemInBag",
            vec![Value::Int(gid as i32), Value::Int(1), Value::Int(0)],
        )
        .expect("tm chest open ok");
        assert!(
            res.caller_pushes
                .iter()
                .any(|e| e.callback_name.as_deref() == Some(expected_cb)),
            "missing TM S2C push {expected_cb} when opening gid={gid}"
        );
    }

    let tm_p = store.get_player(uid).unwrap();
    assert!(tm_p.dress_info.contains_key(&50));
    assert!(tm_p.dress_info.contains_key(&79));
    assert!(tm_p.dress_info.contains_key(&112));
    store.set_tm_scope(false);
    let _ = std::fs::remove_dir_all(&tmp_dir);
}
