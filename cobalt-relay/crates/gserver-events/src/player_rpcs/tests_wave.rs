use super::tests::{boot_player_env, call};
use super::*;
use crate::rpc_ctx::*;
use gserver_gameplay::state_sync::u64_to_amf3;
use gserver_player::{CurrencyType, JsonValue as PlayerJson};
use gserver_protocol::Value;

#[allow(clippy::too_many_arguments)]
fn call_ep(
    store: &mut PlayerStore,
    gameplay: &mut GameplayEngine,
    data_store: &GameDataStore,
    uid: u64,
    now_ts: u64,
    seq: u64,
    method: &str,
    args: Vec<Value>,
) -> Result<PlayerRpcSuccess, String> {
    let (norm, is_tm) = normalize_player_method(method);
    crate::event_pay::try_handle_event_or_pay_rpc(
        store,
        gameplay,
        data_store,
        uid,
        &RpcRequest::with_seq_id(method, seq, args, "tok"),
        norm.as_str(),
        is_tm,
        now_ts,
    )
    .expect("event_pay handled")
}

#[test]
fn wave1_readonly_and_noop_rpcs_do_not_persist_or_emit_spurious_pushes() {
    let now_ts = 1_705_000_000u64;
    let (tmp_dir, mut store, mut gameplay, data_store, uid) =
        boot_player_env("wave1_readonly", "pid_w1_ro", "Wave1ReadOnly", now_ts);

    // 1. trialRoad.getInfo: first call seeds va_map, subsequent calls are zero-write
    let _ = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts,
        1,
        "trialRoad.getInfo",
        vec![],
    )
    .expect("initial trialRoad.getInfo");
    let rev_before = store.get_player(uid).unwrap().revision;
    let wal_before = store.wal_size_bytes();
    let tr_info = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 1,
        2,
        "trialRoad.getInfo",
        vec![],
    )
    .expect("second trialRoad.getInfo");
    assert!(tr_info.ret.get_field("va_map").is_some());
    assert_eq!(store.get_player(uid).unwrap().revision, rev_before);
    assert_eq!(store.wal_size_bytes(), wal_before);

    // 2. clanBattleBoss.getInfo / CGCBBoss.getBaseInfo: only save_clan_boss_kv when newly inserted
    let _ = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 2,
        3,
        "clanBattleBoss.getInfo",
        vec![],
    )
    .expect("initial clanBattleBoss.getInfo");
    let raw_kv = store
        .get_kv_json("shared_clan_battle_boss_v1_main")
        .unwrap()
        .expect("clan boss kv exists");
    let marked_kv = format!("{raw_kv}\n");
    store
        .set_kv_json("shared_clan_battle_boss_v1_main", &marked_kv, now_ts + 2)
        .unwrap();
    store
        .mutate_player(uid, now_ts + 2, |pl| {
            pl.event_state
                .insert("clean_battle_boss".into(), PlayerJson::empty_object());
            Ok(())
        })
        .unwrap();
    let _ = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 3,
        4,
        "clanBattleBoss.getInfo",
        vec![],
    )
    .expect("second clanBattleBoss.getInfo");
    let _ = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 4,
        5,
        "CGCBBoss.getBaseInfo",
        vec![],
    )
    .expect("CGCBBoss.getBaseInfo");
    assert_eq!(
        store
            .get_kv_json("shared_clan_battle_boss_v1_main")
            .unwrap()
            .as_deref(),
        Some(marked_kv.as_str()),
        "read-only clanBattleBoss.getInfo must not overwrite existing guild KV"
    );

    // 3. activityWeekGift.getInfo: skip mutate_quiet once day/week buckets & rows exist
    let _ = call_ep(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 5,
        6,
        "activityWeekGift.getInfo",
        vec![],
    )
    .expect("initial activityWeekGift.getInfo");
    let rev_wg = store.get_player(uid).unwrap().revision;
    let wal_wg = store.wal_size_bytes();
    let wg_res = call_ep(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 10,
        7,
        "activityWeekGift.getInfo",
        vec![],
    )
    .expect("second activityWeekGift.getInfo");
    assert!(wg_res.ret.get_field("day_gift").is_some());
    assert!(wg_res.ret.get_field("week_gift").is_some());
    assert_eq!(store.get_player(uid).unwrap().revision, rev_wg);
    assert_eq!(store.wal_size_bytes(), wal_wg);

    // 4. friend.*: skip writes for non-mutating methods, target_uid == 0, and idempotent duplicates
    let rev_fr = store.get_player(uid).unwrap().revision;
    let wal_fr = store.wal_size_bytes();
    for (idx, (m, args)) in [
        (
            "friend.sendMsg",
            vec![Value::Int(888), Value::String("hi".into())],
        ),
        ("friend.refuseFriend", vec![Value::Int(888)]),
        ("friend.delBlack", vec![Value::Int(888)]),
        (
            "friend.requestFriendByName",
            vec![Value::String("nobody".into())],
        ),
        ("friend.applyFriend", vec![Value::Int(0)]),
        ("friend.delFriend", vec![Value::Int(888)]),
    ]
    .into_iter()
    .enumerate()
    {
        let _ = call_ep(
            &mut store,
            &mut gameplay,
            &data_store,
            uid,
            now_ts + 20 + idx as u64,
            20 + idx as u64,
            m,
            args,
        )
        .expect(m);
    }
    assert_eq!(store.get_player(uid).unwrap().revision, rev_fr);
    assert_eq!(store.wal_size_bytes(), wal_fr);

    let _ = call_ep(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 30,
        30,
        "friend.applyFriend",
        vec![Value::Int(888)],
    )
    .expect("applyFriend 888");
    assert_eq!(store.get_player(uid).unwrap().revision, rev_fr + 1);
    let _ = call_ep(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 31,
        31,
        "friend.loveFriend",
        vec![Value::Int(888)],
    )
    .expect("duplicate friend add 888");
    assert_eq!(store.get_player(uid).unwrap().revision, rev_fr + 1);
    let _ = call_ep(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 32,
        32,
        "friend.blackFriend",
        vec![Value::Int(888)],
    )
    .expect("blackFriend 888");
    assert_eq!(store.get_player(uid).unwrap().revision, rev_fr + 2);

    // 5. friendEnergy.presentEnergy*: zero writes and zero caller_pushes
    let rev_fe = store.get_player(uid).unwrap().revision;
    let wal_fe = store.wal_size_bytes();
    for (seq, m) in [
        (40, "friendEnergy.presentEnergy"),
        (41, "friendEnergy.presentEnergyForList"),
    ] {
        let res = call_ep(
            &mut store,
            &mut gameplay,
            &data_store,
            uid,
            now_ts + seq,
            seq,
            m,
            vec![Value::Int(888)],
        )
        .expect(m);
        assert!(
            res.caller_pushes.is_empty(),
            "{m} must not emit spurious user.updateUser push"
        );
    }
    assert_eq!(store.get_player(uid).unwrap().revision, rev_fe);
    assert_eq!(store.wal_size_bytes(), wal_fe);

    // 6. exchange.oneKeycomposeTreasure: skip mutate when no treasure fragments are composable
    let rev_ex = store.get_player(uid).unwrap().revision;
    let wal_ex = store.wal_size_bytes();
    let comp = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 50,
        50,
        "exchange.oneKeycomposeTreasure",
        vec![],
    )
    .expect("empty oneKeycomposeTreasure");
    assert!(comp.caller_pushes.is_empty());
    assert_eq!(store.get_player(uid).unwrap().revision, rev_ex);
    assert_eq!(store.wal_size_bytes(), wal_ex);

    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn wave1_trial_road_attack_syncs_gameplay_and_emits_vnsg2_user_update_without_fc() {
    let now_ts = 1_706_000_000u64;
    let (tmp_dir, mut store, mut gameplay, data_store, uid) =
        boot_player_env("wave1_tr_atk", "pid_w1_tr", "Wave1Trial", now_ts);

    store
        .mutate_player(uid, now_ts, |p| {
            p.level = 160;
            for (slot, htid) in [(2u8, 102u32), (3, 201), (4, 301), (5, 401)] {
                let hid = p.summon_hero(htid, 160)?;
                p.formation.position.insert(slot, hid);
            }
            for h in p.heroes.values_mut() {
                h.level = 160;
                h.evolve_level = 15;
                h.hero_star_level = 60;
                h.hero_star_pos = 8;
            }
            p.recalculate_fight_force();
            Ok(())
        })
        .expect("buff trial attacker");
    resync_gameplay_with_store(&store, &mut gameplay, &data_store, uid);

    let _ = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 1,
        1,
        "trialRoad.getInfo",
        vec![],
    )
    .expect("trialRoad.getInfo");
    let copper_before = store
        .get_player(uid)
        .unwrap()
        .currency(CurrencyType::Copper);

    let atk = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 2,
        2,
        "trialRoad.attack",
        vec![Value::Int(1), Value::Int(1)],
    )
    .expect("trialRoad.attack");
    assert_eq!(
        atk.ret.get_field("errCode").and_then(Value::as_str),
        Some("ok")
    );

    let copper_after = store
        .get_player(uid)
        .unwrap()
        .currency(CurrencyType::Copper);
    assert!(
        copper_after > copper_before,
        "winning trialRoad.attack must grant copper"
    );
    assert_eq!(
        gameplay.players.get(&uid).unwrap().copper as u64,
        copper_after,
        "GameplayEngine copper must resync with PlayerStore copper after trialRoad.attack"
    );

    let upd = atk
        .caller_pushes
        .iter()
        .find(|e| e.callback_name.as_deref() == Some("user.updateUser"))
        .expect("trialRoad.attack must emit user.updateUser push on copper gain");
    let payload = match &upd.ret {
        Value::Array { dense, assoc } if assoc.is_empty() && !dense.is_empty() => &dense[0],
        v => v,
    };
    assert!(payload.get_field("fight_force").is_some());
    assert!(
        payload.get_field("fc").is_none(),
        "user.updateUser must NEVER contain fc"
    );
    assert!(
        payload.get_field("fight_force_max").is_none(),
        "user.updateUser must NEVER contain fight_force_max"
    );

    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn wave1_activity_8years_use_voucher_unlocks_flags_and_history_caps_at_50() {
    let now_ts = 1_707_000_000u64;
    let (tmp_dir, mut store, mut gameplay, data_store, uid) =
        boot_player_env("wave1_8yr_hist", "pid_w1_8yr", "Wave1EightYr", now_ts);

    store
        .mutate_player(uid, now_ts, |p| {
            p.grant_currency(gserver_player::CurrencyType::VoucherCoin, 10, now_ts);
            Ok(())
        })
        .expect("grant voucher_coin");
    for (seq, cid, expected_key) in [
        (1u64, 1i32, "high_sign_unlocked"),
        (2u64, 2i32, "high_edict_unlocked"),
        (3u64, 3i32, "super_edict_unlocked"),
    ] {
        let _ = call_ep(
            &mut store,
            &mut gameplay,
            &data_store,
            uid,
            now_ts + seq,
            seq,
            "activity8Years.useVoucher",
            vec![Value::Int(cid)],
        )
        .expect("activity8Years.useVoucher");
        let ey = store
            .get_player(uid)
            .unwrap()
            .event_state
            .get("eight_years")
            .and_then(PlayerJson::as_object)
            .expect("eight_years state");
        assert_eq!(
            ey.get(expected_key).and_then(PlayerJson::as_bool),
            Some(true),
            "cid={cid} must unlock {expected_key}"
        );
    }

    // Verify history arrays cap at 50 entries
    store
        .register_account("pid_w1_def", "pid_w1_def", "Wave1Def", "tok2", now_ts)
        .unwrap();
    let uid_def = store
        .create_character("pid_w1_def", "game2900161", 1, "Wave1Def", now_ts)
        .unwrap()
        .uid;
    store
        .mutate_player(uid, now_ts + 10, |p| {
            p.grant_currency(CurrencyType::Gold, 5_000, now_ts + 10);
            p.grant_currency(CurrencyType::Energy, 500, now_ts + 10);
            Ok(())
        })
        .unwrap();
    resync_gameplay_with_store(&store, &mut gameplay, &data_store, uid);
    resync_gameplay_with_store(&store, &mut gameplay, &data_store, uid_def);
    let _ = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 11,
        11,
        "rob.buyRobTimes",
        vec![Value::Int(12)],
    )
    .expect("rob.buyRobTimes");

    for i in 0..56u64 {
        let _ = call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid,
            now_ts + 20 + i,
            20 + i,
            "rob.attack",
            vec![u64_to_amf3(uid_def), Value::Int(183_001)],
        )
        .expect("rob.attack");
    }
    let recs = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 100,
        100,
        "rob.getBattleRecord",
        vec![],
    )
    .expect("rob.getBattleRecord");
    let recs_len = match recs.ret {
        Value::Array { dense, .. } => dense.len(),
        _ => 0,
    };
    assert_eq!(recs_len, 50, "battle_records must be capped at 50 entries");

    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn w3_8_prefix_router_fast_exits_unknowns_and_pvp_helper_resolves_pid_and_guard() {
    let now_ts = 1_708_000_000u64;
    let (tmp_dir, mut store, mut gameplay, data_store, uid_a) =
        boot_player_env("w3_8_router_pvp", "777001", "AttackerA", now_ts);
    store
        .register_account("888002", "888002", "DefenderByPid", "tok_pid", now_ts)
        .unwrap();
    let uid_b = store
        .create_character("888002", "game2900161", 1, "DefenderByPid", now_ts)
        .unwrap()
        .uid;
    assert_ne!(uid_b, 888_002);
    resync_gameplay_with_store(&store, &mut gameplay, &data_store, uid_b);

    for unknown in [
        "ncopy.doBattle",
        "guild.getGuildInfo",
        "mail.getMailBoxList",
        "ping_no_dot",
        "",
    ] {
        let res = try_handle_player_rpc(
            &mut store,
            &mut gameplay,
            &data_store,
            uid_a,
            &RpcRequest::with_seq_id(unknown, 1, vec![], "tok"),
            now_ts,
        );
        assert!(
            res.is_none(),
            "non-player RPC {unknown:?} must fast-exit with None"
        );
    }

    // PvP opponent helper resolves opponent by numeric pid (888002) in clanBattleBoss.attackUser
    let pvp_pid_res = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        now_ts + 1,
        2,
        "clanBattleBoss.attackUser",
        vec![Value::Int(1), Value::Int(1), Value::Int(888_002)],
    )
    .expect("attackUser by pid");
    assert_eq!(
        pvp_pid_res.ret.get_field("ret").and_then(Value::as_str),
        Some("ok")
    );
    assert!(
        matches!(pvp_pid_res.ret.get_field("fightRet"), Some(Value::ByteArray(b)) if !b.is_empty())
    );

    // Guard fallback when neither uid nor pid exists
    let pvp_guard_res = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        now_ts + 2,
        3,
        "clanBattleBoss.attackUser",
        vec![Value::Int(1), Value::Int(1), Value::Int(999_999)],
    )
    .expect("attackUser vs guard fallback");
    assert_eq!(
        pvp_guard_res.ret.get_field("ret").and_then(Value::as_str),
        Some("ok")
    );

    // Self-rob via own numeric pid (777001) is also blocked by pid resolution
    let self_pid_rob = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        now_ts + 3,
        4,
        "rob.attack",
        vec![Value::Int(777_001), Value::Int(183_001)],
    );
    assert_eq!(self_pid_rob.err(), Some("cannot_rob_self".to_string()));

    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn treasure_five_for_one_compose_and_quick_compose_return_lua_shapes() {
    let now_ts = 1_706_000_000u64;
    let (tmp_dir, mut store, mut gameplay, data_store, uid) =
        boot_player_env("treasure_5to1", "pid_t5", "Treasure5To1", now_ts);

    let five_q2_ids: Vec<u64> = store
        .mutate_player(uid, now_ts, |p| {
            let mut ids = Vec::new();
            for tid in [182_001u32, 182_002, 192_001, 192_002, 182_001] {
                let (added, _) = p.add_item_with_delta(tid, 1, now_ts)?;
                ids.push(added[0].item_id);
            }
            Ok(ids)
        })
        .expect("seed 5 q2 treasures");

    let manual = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 1,
        1,
        "exchange.composeTreasure",
        vec![Value::dense_array(
            five_q2_ids.iter().copied().map(u64_to_amf3).collect(),
        )],
    )
    .expect("manual 5-for-1 composeTreasure");
    let created_tid = manual.ret.as_i64().expect("scalar created tid") as u32;
    assert!(
        [183_001, 183_002, 193_001, 193_002].contains(&created_tid),
        "expected quality-3 treasure tid, got {created_tid}"
    );
    assert!(!manual.caller_pushes.is_empty());

    store
        .mutate_player(uid, now_ts + 2, |p| {
            for tid in [182_001u32, 182_002, 192_001, 192_002, 182_002] {
                let _ = p.add_item_with_delta(tid, 1, now_ts + 2)?;
            }
            for tid in [183_001u32, 183_002, 193_001, 193_002] {
                let _ = p.add_item_with_delta(tid, 1, now_ts + 2)?;
            }
            Ok(())
        })
        .expect("seed 5 q2 + 4 more q3 treasures (5 q3 total)");

    let quick = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 3,
        2,
        "exchange.oneKeycomposeTreasure",
        vec![],
    )
    .expect("quick 5-for-1 oneKeycomposeTreasure");
    match quick.ret {
        Value::Array { dense, .. } => {
            assert_eq!(
                dense.len(),
                2,
                "expected 1 q3 + 1 q4 created, got {dense:?}"
            );
            let t0 = dense[0].as_i64().unwrap() as u32;
            let t1 = dense[1].as_i64().unwrap() as u32;
            assert!([183_001, 183_002, 193_001, 193_002].contains(&t0));
            assert!(
                [184_001, 184_002, 184_003, 184_004, 194_001, 194_002, 194_003, 194_004]
                    .contains(&t1)
            );
        }
        other => panic!("expected dense array of created tids, got {other:?}"),
    }

    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn weighted_randgift_shop_box_pity_and_tm_treasure_box_e2e() {
    let now_ts = 1_706_000_000u64;
    let (tmp_dir, mut store, mut gameplay, data_store, uid) =
        boot_player_env("weighted_chests", "pid_wc", "WeightedChests", now_ts);

    store
        .mutate_player(uid, now_ts, |p| {
            let _ = p.add_item_with_delta(39_219, 20, now_ts)?; // Lì Xì NB (drop 31057)
            let _ = p.add_item_with_delta(39_273, 10, now_ts)?; // Quà Huyền Thú Khế (drop 32093)
            let _ = p.add_item_with_delta(33_003, 10, now_ts)?; // Hoàng Kim Box (drop 42303)
            let _ = p.add_item_with_delta(19_178, 820, now_ts)?; // TM Rương Nguyên Liệu (5 exp/open -> 800 opens = 4000 exp)
            Ok(())
        })
        .expect("seed chests");

    // 1. RandGift Lì Xì 39219 (x20) grants gold in [20*188 .. 20*688]
    let gold_before = store.get_player(uid).unwrap().currency(CurrencyType::Gold);
    let r_nb = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 1,
        1,
        "exchange.useItemInBagByTpl",
        vec![Value::Int(39_219), Value::Int(20)],
    )
    .expect("useItemByTpl 39219");
    let gold_gain = r_nb
        .ret
        .get_field("gold")
        .and_then(Value::as_i64)
        .unwrap_or(0);
    assert!(
        (3_760..=13_760).contains(&gold_gain),
        "expected 20x Lì Xì gold in 3760..=13760, got {gold_gain}"
    );
    assert_eq!(
        store.get_player(uid).unwrap().currency(CurrencyType::Gold),
        gold_before + gold_gain as u64
    );

    // 2. RandGift Quà Huyền Thú Khế 39273 (x10) grants item 19207 in [10..=50]
    let r_kh = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 2,
        2,
        "exchange.useItemInBagByTpl",
        vec![Value::Int(39_273), Value::Int(10)],
    )
    .expect("useItemByTpl 39273");
    let kh_cnt = r_kh
        .ret
        .get_field("item")
        .and_then(|m| m.get_field("19207"))
        .and_then(Value::as_i64)
        .unwrap_or(0);
    assert!(
        (10..=50).contains(&kh_cnt),
        "expected 10x Quà Huyền Thú Khế -> 10..=50 of 19207, got {kh_cnt}"
    );

    // 3. Hoàng Kim shop chest x10: 10th open hits pity guarantee (full Orange arm 115xxx..145xxx)
    let r_box = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 3,
        3,
        "exchange.openRandgiftBoxByKey",
        vec![Value::Int(33_003), Value::Int(10)],
    )
    .expect("openRandgiftBoxByKey 33003 x10");
    match r_box.ret {
        Value::Array { dense, .. } => {
            assert_eq!(dense.len(), 10);
            let tenth_items = dense[9]
                .get_field("item")
                .expect("10th pity drop must be an Orange arm item");
            let orange_arm_hit = match tenth_items {
                Value::Object(m) => m.iter().any(|(k, _)| {
                    k.parse::<u32>()
                        .is_ok_and(|tid| (115_001..=145_004).contains(&tid))
                }),
                _ => false,
            };
            assert!(
                orange_arm_hit,
                "10th Hoàng Kim open must guarantee Orange arm, got {tenth_items:?}"
            );
        }
        other => panic!("expected 10-element drop array, got {other:?}"),
    }

    // 4. TimeMachine TreasureBox getInfo -> openBox -> boxLevelUp
    let info0 = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 4,
        4,
        "timeMachineTreasureBox.getInfo",
        vec![],
    )
    .expect("tmTreasureBox.getInfo");
    match info0.ret {
        Value::Array { dense, .. } => assert_eq!(dense.len(), 4),
        other => panic!("expected 4-slot tm box array, got {other:?}"),
    }
    // 16 opens of 50 chests = 800 chests * 5 exp = 4000 exp -> ready for Lv.2
    for step in 0..16u64 {
        let open_r = call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid,
            now_ts + 5 + step,
            5 + step,
            "timeMachineTreasureBox.openBox",
            vec![Value::Int(1)],
        )
        .expect("tmTreasureBox.openBox");
        assert!(matches!(open_r.ret, Value::Object(_)));
    }
    let lvup = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 30,
        30,
        "timeMachineTreasureBox.boxLevelUp",
        vec![Value::Int(1)],
    )
    .expect("tmTreasureBox.boxLevelUp");
    assert_eq!(lvup.ret.as_str(), Some("ok"));
    let info1 = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 31,
        31,
        "timeMachineTreasureBox.getInfo",
        vec![],
    )
    .expect("tmTreasureBox.getInfo after level up");
    let lv_after = match info1.ret {
        Value::Array { dense, .. } => dense[0].get_field("level").and_then(Value::as_i64),
        _ => None,
    };
    assert_eq!(lv_after, Some(2));

    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn collection_unlock_and_score_reward_persist_and_grant_currencies() {
    let now_ts = 1_706_000_000u64;
    let (tmp_dir, mut store, mut gameplay, data_store, uid) =
        boot_player_env("collection_persist", "pid_col", "ColTester", now_ts);

    let copper_before = store
        .get_player(uid)
        .unwrap()
        .currency(CurrencyType::Copper);
    let r1 = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 1,
        1,
        "tmCollection.unlock",
        vec![Value::Int(3), Value::Int(77)],
    )
    .expect("tmCollection.unlock");
    assert_eq!(r1.ret.as_str(), Some("ok"));
    assert_eq!(
        store
            .get_player(uid)
            .unwrap()
            .currency(CurrencyType::Copper),
        copper_before + 20_000
    );

    // Duplicate unlock must reject cleanly without double-granting
    let r2 = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 2,
        2,
        "tmCollection.unlock",
        vec![Value::Int(3), Value::Int(77)],
    )
    .expect("tmCollection.unlock dup");
    assert_eq!(r2.ret.as_str(), Some("already unlocked"));

    // Score reward persists & grants 50k copper in TM
    let rs = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 3,
        3,
        "tmCollection.getScoreReward",
        vec![Value::Int(1), Value::Int(1)],
    )
    .expect("tmCollection.getScoreReward");
    assert_eq!(rs.ret.as_str(), Some("ok"));
    assert_eq!(
        store
            .get_player(uid)
            .unwrap()
            .currency(CurrencyType::Copper),
        copper_before + 70_000
    );

    // getInfo must reflect both unlocked entry and claimed score reward
    let info = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 4,
        4,
        "tmCollection.getInfo",
        vec![],
    )
    .expect("tmCollection.getInfo");
    assert_eq!(
        info.ret.get_field("3").and_then(|b| b.get_field("77")),
        Some(&Value::Bool(true))
    );
    assert_eq!(
        info.ret
            .get_field("scoreRewardStatus")
            .and_then(|s| s.get_field("page_1"))
            .and_then(|p| p.get_field("1")),
        Some(&Value::Bool(true))
    );

    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn tm_evolve_uses_soul_fragments_instead_of_duplicate_heroes() {
    let now_ts = 1_770_000_000u64;
    let (tmp_dir, mut store, mut gameplay, data_store, uid) =
        boot_player_env("tm_evolve_frags", "pid_tmev", "TmEvTester", now_ts);
    store
        .create_tm_character(uid, 101, now_ts)
        .expect("create tm character");
    store.set_tm_scope(true);

    // Seed TM profile with Tôn Sách (htid=302) at lv=136, evolve_level=3, NO duplicate heroes,
    // plus advance pills (10010) and 342 soul fragments (50302).
    let hid = store
        .mutate_player_in_realm(uid, gserver_player::Realm::TimeMachine, now_ts, |p| {
            let hid = p.summon_hero(302, 136)?;
            if let Some(hero) = p.heroes.get_mut(&hid) {
                hero.evolve_level = 3;
            }
            p.add_item(10_010, 10_000, now_ts)?;
            p.add_item(50_302, 342, now_ts)?;
            p.grant_currency(gserver_player::CurrencyType::Copper, 1_000_000, now_ts);
            Ok(hid)
        })
        .expect("seed tm hero + soul frags");

    // Single evolve +3 -> +4 consumes 1500 pills + 160 frags (50302) with zero duplicate heroes
    let r1 = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 1,
        1,
        "tmEvolve.doEvolve",
        vec![Value::Int(hid as i32)],
    )
    .expect("tmEvolve.doEvolve +3->+4");
    assert_eq!(r1.ret.get_field("newEvolvelv"), Some(&Value::Int(4)));
    {
        let p = store
            .get_player_in_realm(uid, gserver_player::Realm::TimeMachine)
            .unwrap();
        assert_eq!(p.inventory.count_by_template(50_302), 182);
        assert_eq!(p.inventory.count_by_template(10_010), 8_500);
    }

    // One-key evolve +4 -> +5 consumes 3000 pills + 160 frags, then stops cleanly at +5 (22 frags left < 320)
    let r2 = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 2,
        2,
        "tmEvolve.oneKeyEvolve",
        vec![Value::Int(hid as i32)],
    )
    .expect("tmEvolve.oneKeyEvolve +4->+5");
    assert_eq!(r2.ret.get_field("newEvolvelv"), Some(&Value::Int(5)));
    {
        let p = store
            .get_player_in_realm(uid, gserver_player::Realm::TimeMachine)
            .unwrap();
        assert_eq!(p.inventory.count_by_template(50_302), 22);
        assert_eq!(p.inventory.count_by_template(10_010), 5_500);
    }

    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn activity8years_one_key_edict_persists_all_unlocked_tiers_up_to_score() {
    let now_ts = 1_770_000_000u64;
    let (tmp_dir, mut store, mut gameplay, data_store, uid) =
        boot_player_env("act8y_edict_persist", "pid_a8y", "Act8YTester", now_ts);

    // Unlock Quà Cao Cấp (2) and Quà Đặc Biệt (3) on Mainline profile (default edict_score = 200)
    store
        .mutate_player(uid, now_ts, |p| {
            let mut ey = p
                .event_state
                .get("eight_years")
                .and_then(gserver_player::JsonValue::as_object)
                .cloned()
                .unwrap_or_default();
            let mut gi = std::collections::BTreeMap::new();
            gi.insert("2".to_string(), gserver_player::JsonValue::from(1u32));
            gi.insert("3".to_string(), gserver_player::JsonValue::from(1u32));
            ey.insert("gift_info".into(), gserver_player::JsonValue::Object(gi));
            p.event_state
                .insert("eight_years".into(), gserver_player::JsonValue::Object(ey));
            Ok(())
        })
        .expect("unlock rare+super edict");

    // Claim all unlocked edict rewards (milestones 1 & 2 for score 200)
    let r1 = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 1,
        1,
        "activity8Years.oneKeyRecvEdictReward",
        vec![],
    )
    .expect("oneKeyRecvEdictReward");
    assert_eq!(r1.ret.as_str(), Some("ok"));

    // Second claim with no new score must reject as already received
    let r2 = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 2,
        2,
        "activity8Years.oneKeyRecvEdictReward",
        vec![],
    );
    assert!(r2.is_err(), "duplicate oneKeyRecvEdictReward must reject");

    // Verify getInfo reports milestones 1 & 2 claimed across normal/rare/super, milestone 3 untouched
    let info = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 3,
        3,
        "activity8Years.getInfo",
        vec![],
    )
    .expect("activity8Years.getInfo");
    let ei = info
        .ret
        .get_field("edict")
        .and_then(|e| e.get_field("edict_info"))
        .expect("edict_info");
    for pid in ["1", "2"] {
        let cell = ei.get_field(pid).expect("milestone cell");
        assert_eq!(cell.get_field("normal"), Some(&Value::Bool(true)));
        assert_eq!(cell.get_field("rare"), Some(&Value::Bool(true)));
        assert_eq!(cell.get_field("super"), Some(&Value::Bool(true)));
    }
    let cell3 = ei.get_field("3").expect("milestone 3 cell");
    assert_eq!(cell3.get_field("normal"), Some(&Value::Bool(false)));
    assert_eq!(cell3.get_field("rare"), Some(&Value::Bool(false)));
    assert_eq!(cell3.get_field("super"), Some(&Value::Bool(false)));

    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn ranklist_praise_and_world_champion_praise_persist_across_reloads() {
    let now_ts = 1_770_000_000u64;
    let (tmp_dir, mut store, mut gameplay, data_store, uid) =
        boot_player_env("praise_persist", "pid_pr", "PraiseTester", now_ts);

    // 1. Like self on fight_force ranklist and a cross-server bot via doPraiseFPFF
    let r1 = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 1,
        1,
        "praise.doPraise",
        vec![Value::String("fight_force".into()), Value::Int(uid as i32)],
    )
    .expect("praise.doPraise");
    assert_eq!(r1.ret.as_str(), Some("ok"));

    // Duplicate like on same tab/target must not double-count
    let dup = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 2,
        2,
        "praise.doPraise",
        vec![Value::String("fight_force".into()), Value::Int(uid as i32)],
    )
    .expect("praise.doPraise dup");
    assert_eq!(dup.ret.as_str(), Some("already praised"));

    let r2 = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 3,
        3,
        "praise.doPraiseFPFF",
        vec![Value::Int(2900162), Value::String("bot_pid_99".into())],
    )
    .expect("praise.doPraiseFPFF");
    assert_eq!(r2.ret.as_str(), Some("ok"));

    // 2. getPraiseInfo must return persisted praise_num = 2, va_praise, va_wff_praise
    let info = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 4,
        4,
        "praise.getPraiseInfo",
        vec![],
    )
    .expect("praise.getPraiseInfo");
    assert_eq!(info.ret.get_field("praise_num"), Some(&Value::Int(2)));
    assert!(info
        .ret
        .get_field("va_praise")
        .and_then(|v| v.get_field("fight_force"))
        .is_some());
    assert!(info.ret.get_field("va_wff_praise").is_some());

    // 3. Target real player's persisted praised_num == 1 and bot's kv praise_counts == 1
    let p_after = store.get_player(uid).unwrap();
    assert_eq!(
        p_after
            .va_config
            .get("praised_num")
            .and_then(gserver_player::JsonValue::as_u64),
        Some(1)
    );
    let counts = crate::player_rpcs::load_praise_counts(&store);
    assert_eq!(counts.get("sp:2900162:bot_pid_99"), Some(&1));

    // 4. WorldChampion doPraise persists in worldChampion.getInfo
    let wc1 = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 5,
        5,
        "worldChampion.doPraise",
        vec![Value::Int(2900162), Value::String("wc_pid_1".into())],
    )
    .expect("worldChampion.doPraise");
    assert_eq!(wc1.ret.as_str(), Some("ok"));
    let wc_info = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 6,
        6,
        "worldChampion.getInfo",
        vec![],
    )
    .expect("worldChampion.getInfo");
    assert_eq!(
        wc_info.ret.get_field("praise_use_num"),
        Some(&Value::Int(1))
    );

    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn activity_weekly_pass_score_matches_authentic_50pt_tasks_and_normalizes_legacy_state() {
    let now_ts = 1_770_000_000u64;
    let (tmp_dir, mut store, mut gameplay, data_store, uid) = boot_player_env(
        "activity_weekly_pass_score_norm",
        "pid_wk_norm",
        "WeeklyNorm",
        now_ts,
    );

    store
        .mutate_player(uid, now_ts, |p| {
            let mut st = std::collections::BTreeMap::new();
            st.insert("recharge".into(), PlayerJson::from(1u64));
            st.insert("score".into(), PlayerJson::from(30u64));
            let mut vt = std::collections::BTreeMap::new();
            let mut vs = std::collections::BTreeMap::new();
            for k in ["1", "2", "3"] {
                vt.insert(k.into(), PlayerJson::Bool(true));
                vs.insert(k.into(), PlayerJson::Bool(true));
            }
            st.insert("vaTask".into(), PlayerJson::Object(vt));
            st.insert("vaScore".into(), PlayerJson::Object(vs));
            p.event_state
                .insert("act_weekly".into(), PlayerJson::Object(st));
            Ok(())
        })
        .expect("seed legacy act_weekly");

    let info = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 1,
        1,
        "activityWeekly.getInfo",
        vec![],
    )
    .expect("activityWeekly.getInfo");
    assert_eq!(
        info.ret.get_field("score").and_then(Value::as_i64),
        Some(300)
    );

    let _ = std::fs::remove_dir_all(&tmp_dir);
}
