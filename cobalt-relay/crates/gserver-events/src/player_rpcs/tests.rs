use super::*;
use crate::rpc_ctx::parse_sell_bag_entries;
use crate::rpc_ctx::*;
use gserver_gameplay::state_sync::u64_to_amf3;
use gserver_player::{BagItem, BagType, CurrencyType, JsonValue as PlayerJson};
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
fn rem6_compose_rejects_unmatched_u64_truncation_and_preserves_item_id_lookup() {
    let now_ts = 1_700_000_000u64;
    let (tmp_dir, mut store, mut gameplay, data_store, uid) = boot_player_env(
        "gserver_player_rpcs_rem6_test",
        "pid_rem6",
        "Rem6Unit",
        now_ts,
    );

    let large_hero_item_id: u64 = (1u64 << 33) + 50_105;
    let large_arm_item_id: u64 = (1u64 << 33) + 3_113_001;
    store
        .mutate_player(uid, now_ts, |p| {
            p.grant_currency(CurrencyType::Copper, 1_000_000, now_ts);
            p.inventory.insert_instance(BagItem::new(
                0,
                large_hero_item_id,
                50_105,
                100,
                now_ts,
            )?)?;
            p.inventory.insert_instance(BagItem::new(
                0,
                large_arm_item_id,
                3_113_001,
                40,
                now_ts,
            )?)?;
            for tid in [3_220_011, 3_220_012, 3_220_013] {
                p.add_item_with_delta(tid, 5, now_ts)?;
            }
            Ok(())
        })
        .expect("seed player items");

    let bad_hero_id = ((1i64 << 32) + 50_105) as f64;
    let bad_arm_id = ((1i64 << 32) + 3_113_001) as f64;
    let bad_treas_id = ((1i64 << 32) + 182_001) as f64;

    assert_eq!(
        call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid,
            now_ts,
            10,
            "exchange.composeHero",
            vec![Value::Double(bad_hero_id), Value::Int(1)]
        )
        .err(),
        Some("invalid_fragment_id".to_string())
    );
    for sibling in [
        "exchange.composeArm",
        "exchange.composeTreasureByFragment",
        "forge.composeSoulSkill",
    ] {
        assert_eq!(
            call(
                &mut store,
                &mut gameplay,
                &data_store,
                uid,
                now_ts,
                11,
                sibling,
                vec![Value::Double(bad_arm_id), Value::Int(1)]
            )
            .err(),
            Some("invalid_fragment_id".to_string()),
            "{sibling} must reject unmatched >= 2^32"
        );
    }
    for treas_m in [
        "exchange.oneKeycomposeTreasure",
        "exchange.oneKeyComposeTreasure",
    ] {
        assert_eq!(
            call(
                &mut store,
                &mut gameplay,
                &data_store,
                uid,
                now_ts,
                12,
                treas_m,
                vec![Value::Double(bad_treas_id)]
            )
            .err(),
            Some("invalid_treasure_id".to_string())
        );
        assert!(call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid,
            now_ts,
            13,
            treas_m,
            vec![]
        )
        .is_ok());
    }
    assert!(call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts,
        14,
        "exchange.composeHero",
        vec![Value::Double(large_hero_item_id as f64), Value::Int(1)]
    )
    .is_ok());
    assert!(call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts,
        15,
        "exchange.composeArm",
        vec![Value::Double(large_arm_item_id as f64), Value::Int(1)]
    )
    .is_ok());
    assert_eq!(
        call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid,
            now_ts,
            16,
            "spirit.transferSpirit",
            vec![
                Value::Int(1),
                Value::Int(2),
                Value::Int(257),
                Value::Int(258)
            ]
        )
        .err(),
        Some("invalid_spirit_args".to_string())
    );

    store
        .mutate_player(uid, now_ts, |p| {
            p.add_item_with_delta(101_001, 1, now_ts)?;
            p.add_item_with_delta(5_400_001, 1, now_ts)?;
            Ok(())
        })
        .expect("seed arm and topanimal");
    let (frag_gid, arm_gid, ta_gid, frag_count_before) = {
        let p = store.get_player(uid).expect("exists");
        let gid_of = |bt: BagType, tid: u32| {
            p.inventory
                .bags
                .get(&bt)
                .and_then(|s| s.values().find(|it| it.item_template_id == tid))
                .unwrap()
                .gid
        };
        (
            gid_of(BagType::Soul, 50_105),
            gid_of(BagType::Arm, 101_001),
            gid_of(BagType::TopAnimal, 5_400_001),
            p.inventory.count_by_template(50_105),
        )
    };
    for (method, bad_gid) in [
        ("formation.addTopAnimal", frag_gid),
        ("topanimal.addTopAnimal", frag_gid),
        ("formation.addTopAnimal", arm_gid),
        ("topanimal.addTopAnimal", arm_gid),
    ] {
        assert_eq!(
            call(
                &mut store,
                &mut gameplay,
                &data_store,
                uid,
                now_ts,
                17,
                method,
                vec![Value::Int(1), Value::Int(bad_gid as i32)]
            )
            .err(),
            Some("equip_type_mismatch".to_string())
        );
    }
    assert_eq!(
        store
            .get_player(uid)
            .unwrap()
            .inventory
            .count_by_template(50_105),
        frag_count_before
    );
    assert!(call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts,
        18,
        "topanimal.addTopAnimal",
        vec![Value::Int(1), Value::Int(ta_gid as i32)]
    )
    .is_ok());
    {
        let p = store.get_player(uid).unwrap();
        let equipped = p
            .formation
            .topanimal
            .get(&1)
            .and_then(|o| o.as_ref())
            .expect("equipped topanimal");
        assert_eq!(
            (
                equipped.item_num,
                equipped.gid,
                p.inventory.count_by_template(5_400_001)
            ),
            (1, 0, 0)
        );
    }
    assert!(call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts,
        19,
        "topanimal.removeTopAnimal",
        vec![Value::Int(1)]
    )
    .is_ok());
    assert_eq!(
        store
            .get_player(uid)
            .unwrap()
            .inventory
            .count_by_template(5_400_001),
        1
    );

    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn lua_rpc_payload_compat_all_15_fixes() {
    let now_ts = 1_700_000_100u64;
    let (tmp_dir, mut store, mut gameplay, data_store, uid) = boot_player_env(
        "gserver_player_rpcs_lua15_test",
        "pid_lua15",
        "Lua15Unit",
        now_ts,
    );

    let (main_hid, arm_id, spirit_id, ga_id, ta_id, godarm_id) = {
        store
            .mutate_player(uid, now_ts, |p| {
                p.grant_currency(CurrencyType::Gold, 100_000, now_ts);
                p.grant_currency(CurrencyType::Copper, 10_000_000, now_ts);
                p.grant_currency(CurrencyType::SpiritCoin, 100_000, now_ts);
                p.grant_currency(CurrencyType::GodarmCoin, 100_000, now_ts);
                for (tid, qty) in [
                    (101_001, 1),
                    (200_001, 1),
                    (600_001, 1),
                    (5_400_001, 1),
                    (500_001, 1),
                    (3_113_001, 40),
                    (3_220_011, 5),
                    (3_220_012, 5),
                    (3_220_013, 5),
                ] {
                    p.add_item_with_delta(tid, qty, now_ts)?;
                }
                Ok(())
            })
            .expect("seed lua15 items");
        let p = store.get_player(uid).expect("exists");
        let hid = *p.heroes.keys().next().expect("protagonist hero");
        let find_id = |bt: BagType, tid: u32| {
            p.inventory
                .bags
                .get(&bt)
                .and_then(|m| m.values().find(|it| it.item_template_id == tid))
                .unwrap()
                .item_id
        };
        (
            hid,
            find_id(BagType::Arm, 101_001),
            find_id(BagType::Spirit, 200_001),
            find_id(BagType::GodAnimal, 600_001),
            find_id(BagType::TopAnimal, 5_400_001),
            find_id(BagType::GodArm, 500_001),
        )
    };

    for (seq, method, args) in [
        (
            1,
            "formation.addMultiArming",
            vec![Value::dense_array(vec![Value::dense_array(vec![
                Value::Int(1),
                Value::Int(1),
                u64_to_amf3(arm_id),
            ])])],
        ),
        (
            2,
            "spirit.addMultiSpirit",
            vec![Value::dense_array(vec![Value::dense_array(vec![
                Value::Int(1),
                Value::Int(1),
                u64_to_amf3(spirit_id),
            ])])],
        ),
        (
            3,
            "formation.addGodAnimal",
            vec![u64_to_amf3(ga_id), Value::Int(1)],
        ),
        (
            4,
            "formation.addTopAnimal",
            vec![u64_to_amf3(ta_id), Value::Int(1)],
        ),
        (
            5,
            "formation.getOtherServerPositionInfo",
            vec![Value::Int(999), Value::Int(123_456)],
        ),
        (
            6,
            "wash.doWash",
            vec![u64_to_amf3(main_hid), Value::Int(0), Value::Int(0)],
        ),
        (7, "wash.save", vec![u64_to_amf3(main_hid), Value::Int(0)]),
        (
            8,
            "wash.transferWash",
            vec![
                u64_to_amf3(main_hid),
                u64_to_amf3(main_hid),
                Value::dense_array(vec![Value::Int(0)]),
            ],
        ),
        (
            9,
            "forge.godArmWash",
            vec![u64_to_amf3(godarm_id), Value::Bool(true)],
        ),
        (
            10,
            "forge.upgradeGodAnimal",
            vec![
                u64_to_amf3(ga_id),
                Value::dense_array(vec![Value::dense_array(vec![
                    Value::Int(5_200_001),
                    Value::Int(2),
                ])]),
            ],
        ),
        (
            11,
            "forge.composeSoulSkill",
            vec![
                Value::Int(3_113_001),
                Value::dense_array(vec![Value::Int(1001)]),
            ],
        ),
        (
            12,
            "exchange.composeTreasure",
            vec![Value::dense_array(vec![Value::Int(182_001)])],
        ),
        (13, "exchange.oneKeycomposeTreasure", vec![]),
        (
            14,
            "forge.armWashRefresh",
            vec![u64_to_amf3(arm_id), Value::Int(0)],
        ),
        (
            15,
            "forge.armOneKeyWash",
            vec![u64_to_amf3(arm_id), Value::Int(4), Value::Int(0)],
        ),
        (19, "trayGold.promote", vec![u64_to_amf3(main_hid)]),
        (
            20,
            "tmTrayGold.addHeroTrayGoldGift",
            vec![u64_to_amf3(main_hid), Value::Int(1)],
        ),
        (21, "forge.toTrayGold", vec![u64_to_amf3(arm_id)]),
    ] {
        let res = call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid,
            now_ts,
            seq,
            method,
            args,
        );
        assert!(res.is_ok(), "{method} failed: {:?}", res.err());
    }

    let r12 = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts,
        16,
        "forge.reinforceSpiritOneKey",
        vec![u64_to_amf3(spirit_id), Value::Int(2)],
    )
    .expect("reinforceSpiritOneKey ok");
    let lv_after = r12
        .ret
        .get_field("level")
        .and_then(Value::as_i64)
        .unwrap_or(0);
    assert!(
        lv_after >= 3,
        "expected spirit level >= 3 after addLevel=2, got {lv_after}"
    );

    for m in [
        "dress.set",
        "dress.setAttrDress",
        "dress.reinforce",
        "dress.reinforceOneKey",
    ] {
        assert!(
            call(
                &mut store,
                &mut gameplay,
                &data_store,
                uid,
                now_ts,
                17,
                m,
                vec![Value::Int(1)]
            )
            .is_ok(),
            "{m} failed"
        );
    }
    store
        .mutate_player(uid, now_ts, |p| {
            for tid in [
                1_200_301, 1_200_302, 1_200_303, 1_200_304, 1_200_305, 1_200_306, 1_200_101,
                1_200_102, 1_200_103, 1_200_104, 1_200_201, 1_200_202, 1_200_401, 10_029,
            ] {
                let _ = p.add_item(tid, 500, now_ts);
            }
            Ok(())
        })
        .expect("grant pills");
    for m in [
        "heroPill.inlay",
        "heroPill.inlayOnekey",
        "heroPill.promote",
        "heroPill.compose",
        "heroPill.composeOnekey",
    ] {
        assert!(
            call(
                &mut store,
                &mut gameplay,
                &data_store,
                uid,
                now_ts,
                18,
                m,
                vec![u64_to_amf3(main_hid)]
            )
            .is_ok(),
            "{m} failed"
        );
    }

    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn pillar31_other_formation_hydration_zero_push_and_authentic_hero_pill() {
    let now_ts = 1_700_010_000u64;
    let (tmp_dir, mut store, mut gameplay, data_store, uid_a) =
        boot_player_env("gserver_p31_test", "pid_p31_a", "OpponentA", now_ts);
    store
        .register_account("pid_p31_b", "pid_p31_b", "CallerB", "tok_b", now_ts)
        .expect("register B");
    let uid_b = store
        .create_character("pid_p31_b", "game2900161", 2, "CallerB", now_ts)
        .expect("create B")
        .uid;
    resync_gameplay_with_store(&store, &mut gameplay, &data_store, uid_b);

    let hid_a = {
        store
            .mutate_player(uid_a, now_ts, |p| {
                p.add_item_with_delta(101_001, 1, now_ts)?;
                p.add_item_with_delta(1_200_101, 20, now_ts)?;
                p.add_item_with_delta(10_029, 400, now_ts)?;
                Ok(())
            })
            .expect("seed A");
        let p = store.get_player(uid_a).unwrap();
        let hid = *p.heroes.keys().next().unwrap();
        let arm_id = p
            .inventory
            .bags
            .get(&BagType::Arm)
            .and_then(|m| m.values().find(|i| i.item_template_id == 101_001))
            .unwrap()
            .item_id;
        let _ = call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid_a,
            now_ts,
            1,
            "formation.addArming",
            vec![Value::Int(1), Value::Int(1), u64_to_amf3(arm_id)],
        )
        .expect("equip arm on A");
        hid
    };

    let compose_res = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        now_ts,
        2,
        "heroPill.compose",
        vec![Value::Int(1)],
    )
    .expect("heroPill.compose");
    assert_eq!(compose_res.ret.as_str(), Some("ok"));

    store
        .mutate_player(uid_a, now_ts, |p| {
            for pt in 1..=4u32 {
                for g in 1..=5u32 {
                    let _ = p.add_item(1_200_000 + pt * 100 + g, 10, now_ts);
                }
            }
            let _ = p.add_item(10_029, 500, now_ts);
            Ok(())
        })
        .expect("grant pills");
    let _ = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        now_ts,
        3,
        "heroPill.inlayOnekey",
        vec![u64_to_amf3(hid_a)],
    )
    .expect("heroPill.inlayOnekey");
    let _ = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        now_ts,
        4,
        "heroPill.promote",
        vec![u64_to_amf3(hid_a), Value::Int(1)],
    )
    .expect("heroPill.promote");

    let _ = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        now_ts,
        41,
        "heroPill.inlay",
        vec![u64_to_amf3(hid_a), Value::Int(1), Value::Int(1_200_101)],
    )
    .expect("heroPill.inlay after promote");

    let all_heroes_a = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        now_ts,
        5,
        "hero.getAllHeroes",
        vec![],
    )
    .expect("getAllHeroes")
    .ret;
    let hero_wire = all_heroes_a
        .get_field(&hid_a.to_string())
        .expect("hero wire");
    let va_inlay = hero_wire.get_field("va_inlay").expect("va_inlay");
    if let Value::Array { dense, .. } = va_inlay {
        assert!(!dense.is_empty(), "expected non-empty pill inlay slots");
        let slot0 = &dense[0];
        let pill_cfg_id = slot0
            .get_field("id")
            .or_else(|| slot0.get_field("config_id"))
            .and_then(Value::as_i64)
            .or_else(|| slot0.as_i64())
            .unwrap_or(0);
        assert!(
            (1..=35).contains(&pill_cfg_id) || (1_200_101..=1_200_405).contains(&pill_cfg_id),
            "expected authentic pill.db ID, got {pill_cfg_id} in {slot0:?}"
        );
    } else {
        panic!("expected dense array for va_inlay on wire");
    }

    let b_squad_before = store.get_player(uid_b).unwrap().formation.position.clone();
    let inspect = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_b,
        now_ts,
        6,
        "formation.getOtherPositionInfo",
        vec![u64_to_amf3(uid_a)],
    )
    .expect("getOtherPositionInfo");

    assert!(
        inspect.caller_pushes.is_empty(),
        "must emit zero caller pushes"
    );
    assert_eq!(
        store.get_player(uid_b).unwrap().formation.position,
        b_squad_before
    );
    assert_eq!(
        inspect.ret.get_field("uname").and_then(Value::as_str),
        Some("OpponentA")
    );

    for required_key in [
        "userInfo",
        "arrHero",
        "squad",
        "littleFriend",
        "attrExtra",
        "pill",
        "bagInfo",
        "allHeros",
    ] {
        assert!(
            inspect.ret.get_field(required_key).is_some(),
            "missing required field `{required_key}` in getOtherPositionInfo"
        );
    }

    let uinfo = inspect.ret.get_field("userInfo").unwrap();
    assert!(uinfo.get_field("dress_id").is_none());

    let bag_info = inspect.ret.get_field("bagInfo").unwrap();
    for sub in [
        "arm",
        "treas",
        "treasure",
        "godarm",
        "fightSoul",
        "spirit",
        "pocket",
        "tally",
        "chariot",
        "pet",
        "awake",
    ] {
        assert!(
            bag_info.get_field(sub).is_some(),
            "bagInfo subtable `{sub}` must be hydrated"
        );
    }

    let cs_inspect = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_b,
        now_ts,
        7,
        "formation.getOtherServerPositionInfo",
        vec![Value::Int(2), u64_to_amf3(uid_a)],
    )
    .expect("getOtherServerPositionInfo");
    assert!(cs_inspect.caller_pushes.is_empty());
    assert!(cs_inspect
        .ret
        .get_field("bagInfo")
        .and_then(|b| b.get_field("arm"))
        .is_some());

    let _ = std::fs::remove_dir_all(&tmp_dir);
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
fn pillar13_all_8_combat_modes_authentic_sim_and_strict_gates() {
    let now_ts = 1_700_030_000u64;
    let (tmp_dir, mut store, mut gameplay, data_store, uid_a) =
        boot_player_env("gserver_p13_modes_test", "pid_modes_a", "HeroA", now_ts);
    store
        .register_account("pid_modes_b", "pid_modes_b", "BossPeerB", "tok_b", now_ts)
        .unwrap();
    let uid_b = store
        .create_character("pid_modes_b", "game2900161", 1, "BossPeerB", now_ts)
        .unwrap()
        .uid;

    store
        .mutate_player(uid_a, now_ts, |p| {
            p.level = 35;
            p.guild_id = 77;
            p.grant_currency(CurrencyType::Energy, 100, now_ts);
            p.grant_currency(CurrencyType::Gold, 10_000, now_ts);
            for h in p.heroes.values_mut() {
                h.level = 35;
                h.evolve_level = 5;
            }
            p.recalculate_fight_force();
            Ok(())
        })
        .unwrap();
    store
        .mutate_player(uid_b, now_ts, |p| {
            p.level = 200;
            p.guild_id = 77;
            p.add_item_with_delta(183_001, 3, now_ts)?;
            for (slot, htid) in [(2u8, 102u32), (3, 201), (4, 301), (5, 401), (6, 406)] {
                let hid = p.summon_hero(htid, 200)?;
                p.formation.position.insert(slot, hid);
            }
            p.destiny = 500;
            for h in p.heroes.values_mut() {
                h.level = 200;
                h.evolve_level = 25;
                h.upgrade_level = 120;
                h.hero_star_level = 150;
                h.hero_star_pos = 8;
                h.awake_rank = 5;
            }
            for _ in 0..6 {
                for tid in [169_101, 169_102, 169_103, 169_104, 537_005] {
                    p.add_item_with_delta(tid, 1, now_ts)?;
                }
            }
            for bag in p.inventory.bags.values_mut() {
                for it in bag.values_mut() {
                    it.va_item_text
                        .insert("reinforce_level".into(), PlayerJson::from(400u32));
                    it.va_item_text
                        .insert("progress_level".into(), PlayerJson::from(60u32));
                    it.va_item_text
                        .insert("upgrade_level".into(), PlayerJson::from(1500u32));
                    it.va_item_text
                        .insert("star_level".into(), PlayerJson::from(24u32));
                }
            }
            p.recalculate_fight_force();
            Ok(())
        })
        .unwrap();
    let mut used_arm_b = std::collections::BTreeSet::new();
    for slot in 1..=6i32 {
        for (sub, tid) in [
            (1i32, 169_101u32),
            (2, 169_102),
            (3, 169_103),
            (4, 169_104),
            (9, 537_005),
        ] {
            let arm_id = store
                .get_player(uid_b)
                .unwrap()
                .inventory
                .bags
                .values()
                .flat_map(|m| m.values())
                .find(|i| i.item_template_id == tid && used_arm_b.insert(i.item_id))
                .unwrap()
                .item_id;
            let _ = call(
                &mut store,
                &mut gameplay,
                &data_store,
                uid_b,
                now_ts,
                500 + (slot * 10 + sub) as u64,
                "formation.addArming",
                vec![Value::Int(slot), Value::Int(sub), u64_to_amf3(arm_id)],
            )
            .expect("equip 4-piece 16910x on uid_b");
        }
    }
    store
        .mutate_player(uid_a, now_ts, |p| {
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
            for _ in 0..5 {
                for tid in [169_101, 169_102, 169_103, 169_104, 537_005] {
                    p.add_item_with_delta(tid, 1, now_ts)?;
                }
            }
            for bag in p.inventory.bags.values_mut() {
                for it in bag.values_mut() {
                    it.va_item_text
                        .insert("reinforce_level".into(), PlayerJson::from(300u32));
                    it.va_item_text
                        .insert("progress_level".into(), PlayerJson::from(60u32));
                    it.va_item_text
                        .insert("upgrade_level".into(), PlayerJson::from(400u32));
                    it.va_item_text
                        .insert("star_level".into(), PlayerJson::from(24u32));
                }
            }
            p.recalculate_fight_force();
            Ok(())
        })
        .expect("boost uid_a for real monster.db combat");
    let mut used_arm_a = std::collections::BTreeSet::new();
    for slot in 1..=5i32 {
        for (sub, tid) in [
            (1i32, 169_101u32),
            (2, 169_102),
            (3, 169_103),
            (4, 169_104),
            (9, 537_005),
        ] {
            let arm_id = store
                .get_player(uid_a)
                .unwrap()
                .inventory
                .bags
                .values()
                .flat_map(|m| m.values())
                .find(|i| i.item_template_id == tid && used_arm_a.insert(i.item_id))
                .unwrap()
                .item_id;
            let _ = call(
                &mut store,
                &mut gameplay,
                &data_store,
                uid_a,
                now_ts,
                600 + (slot * 10 + sub) as u64,
                "formation.addArming",
                vec![Value::Int(slot), Value::Int(sub), u64_to_amf3(arm_id)],
            )
            .expect("equip 4-piece 16910x on uid_a");
        }
    }
    resync_gameplay_with_store(&store, &mut gameplay, &data_store, uid_a);
    resync_gameplay_with_store(&store, &mut gameplay, &data_store, uid_b);

    assert_eq!(
        call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid_a,
            now_ts,
            1,
            "passcity.attack",
            vec![Value::Int(3)]
        )
        .err(),
        Some("passcity_stage_locked".to_string())
    );
    assert_eq!(
        call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid_a,
            now_ts,
            2,
            "passcity.openBox",
            vec![Value::Int(6)]
        )
        .err(),
        Some("passcity_box_locked".to_string())
    );
    for stg in 1..=6i32 {
        let atk = call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid_a,
            now_ts,
            10 + stg as u64,
            "passcity.attack",
            vec![Value::Int(stg)],
        )
        .expect("passcity.attack");
        assert!(
            matches!(atk.ret.get_field("fightRet"), Some(Value::ByteArray(b)) if !b.is_empty())
        );
        let ps = call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid_a,
            now_ts,
            20 + stg as u64,
            "passcity.pass",
            vec![Value::Int(stg)],
        )
        .expect("passcity.pass");
        assert_eq!(ps.ret.get_field("battle_Result"), Some(&Value::Int(1)));
    }
    assert!(call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        now_ts,
        30,
        "passcity.openBox",
        vec![Value::Int(6)]
    )
    .is_ok());

    for (prefix, ch, s1, s2) in [
        ("pillCopy", 9001, 900101, 900102),
        ("statueCopy", 13001, 1300101, 1300102),
        ("darkGoldCopy", 12001, 1200101, 1200102),
    ] {
        assert_eq!(
            call(
                &mut store,
                &mut gameplay,
                &data_store,
                uid_a,
                now_ts,
                40,
                &format!("{prefix}.attack"),
                vec![Value::Int(ch), Value::Int(s2)]
            )
            .err(),
            Some("stronghold_locked".to_string())
        );
        assert_eq!(
            call(
                &mut store,
                &mut gameplay,
                &data_store,
                uid_a,
                now_ts,
                41,
                &format!("{prefix}.sweep"),
                vec![Value::Int(ch), Value::Int(s1), Value::Int(1)]
            )
            .err(),
            Some("stronghold_not_passed".to_string())
        );
        let atk = call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid_a,
            now_ts,
            42,
            &format!("{prefix}.attack"),
            vec![Value::Int(ch), Value::Int(s1)],
        )
        .expect("copy attack");
        assert!(
            matches!(atk.ret.get_field("fightRet"), Some(Value::ByteArray(b)) if !b.is_empty())
        );
        let ps = call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid_a,
            now_ts,
            43,
            &format!("{prefix}.pass"),
            vec![Value::Int(ch), Value::Int(s1)],
        )
        .expect("copy pass");
        assert_eq!(ps.ret.get_field("battle_result"), Some(&Value::Int(1)));
        assert!(call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid_a,
            now_ts,
            44,
            &format!("{prefix}.sweep"),
            vec![Value::Int(ch), Value::Int(s1), Value::Int(1)]
        )
        .is_ok());
    }

    assert_eq!(
        call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid_a,
            now_ts,
            50,
            "animalCopy.enterLayerEnemy",
            vec![Value::Int(2)]
        )
        .err(),
        Some("animal_layer_locked".to_string())
    );
    assert_eq!(
        call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid_a,
            now_ts,
            51,
            "animalCopy.attack",
            vec![Value::Int(1), Value::Int(10)]
        )
        .err(),
        Some("animal_pos_locked".to_string())
    );
    for pnode in [1, 4, 7, 10] {
        let r = call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid_a,
            now_ts,
            52,
            "animalCopy.attack",
            vec![Value::Int(1), Value::Int(pnode)],
        )
        .expect("animalCopy.attack");
        assert_eq!(r.ret.get_field("result"), Some(&Value::Int(1)));
        assert!(matches!(r.ret.get_field("fightRet"), Some(Value::ByteArray(b)) if !b.is_empty()));
    }
    assert!(call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        now_ts,
        53,
        "animalCopy.openBox",
        vec![Value::Int(1), Value::Int(1)]
    )
    .is_ok());
    assert!(call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        now_ts,
        54,
        "animalCopy.enterLayerEnemy",
        vec![Value::Int(2)]
    )
    .is_ok());

    let _ = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        now_ts,
        60,
        "trialRoad.getInfo",
        vec![],
    )
    .unwrap();
    assert_eq!(
        call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid_a,
            now_ts,
            61,
            "trialRoad.attack",
            vec![Value::Int(1), Value::Int(2)]
        )
        .err(),
        Some("trial_pos_locked".to_string())
    );
    let tr_atk = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        now_ts,
        62,
        "trialRoad.attack",
        vec![Value::Int(1), Value::Int(1)],
    )
    .expect("trialRoad.attack");
    assert_eq!(
        tr_atk.ret.get_field("errCode").and_then(Value::as_str),
        Some("ok")
    );
    assert!(matches!(tr_atk.ret.get_field("fightRet"), Some(Value::ByteArray(b)) if !b.is_empty()));

    let before_frag = store
        .get_player(uid_a)
        .unwrap()
        .inventory
        .count_by_template(183_001);
    let lose_rob = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        now_ts,
        70,
        "fragseize.seize",
        vec![u64_to_amf3(uid_b), Value::Int(183_001)],
    )
    .expect("seize vs stronger player");
    assert_eq!(lose_rob.ret.get_field("is_win"), Some(&Value::Bool(false)));
    assert_eq!(
        store
            .get_player(uid_a)
            .unwrap()
            .inventory
            .count_by_template(183_001),
        before_frag,
        "must NOT drop fragment on battle loss"
    );

    let win_rob = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        now_ts,
        71,
        "robtreasure.robTreasure",
        vec![Value::Int(950_101), Value::Int(183_001)],
    )
    .expect("seize vs NPC");
    assert_eq!(win_rob.ret.get_field("is_win"), Some(&Value::Bool(true)));
    assert_eq!(
        store
            .get_player(uid_a)
            .unwrap()
            .inventory
            .count_by_template(183_001),
        before_frag + 1,
        "must drop fragment on battle win"
    );

    assert_eq!(
        call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid_a,
            now_ts,
            80,
            "clanBattleBoss.attack",
            vec![Value::Int(600_102)]
        )
        .err(),
        Some("clan_boss_locked_or_defeated".to_string())
    );
    let boss_hit_a = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        now_ts,
        81,
        "clanBattleBoss.attack",
        vec![],
    )
    .expect("A hits guild boss 600101");
    let dmg_a = boss_hit_a
        .ret
        .get_field("damage")
        .and_then(Value::as_i64)
        .unwrap_or(0);
    assert!(dmg_a > 0);
    assert!(
        matches!(boss_hit_a.ret.get_field("fightRet"), Some(Value::ByteArray(b)) if !b.is_empty())
    );

    let mut cur_boss = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_b,
        now_ts,
        82,
        "clanBattleBoss.getInfo",
        vec![],
    )
    .unwrap()
    .ret
    .get_field("boss_id")
    .and_then(Value::as_i64)
    .unwrap_or(0);
    let mut step_seq = 83u64;
    while cur_boss == 600_101 && step_seq < 90 {
        let hit_b = call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid_b,
            now_ts,
            step_seq,
            "clanBattleBoss.attack",
            vec![],
        )
        .expect("B hits guild boss");
        cur_boss = hit_b
            .ret
            .get_field("next_boss_id")
            .and_then(Value::as_i64)
            .unwrap_or(0);
        step_seq += 1;
    }
    assert_eq!(
        cur_boss, 600_102,
        "guild boss must advance to 600102 after 600101 HP reaches 0"
    );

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

    let hd_res = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid,
        now_ts + 200,
        200,
        "dressHero.setDress",
        vec![Value::Int(companion_hid as i32), Value::Int(103)],
    )
    .expect("dressHero.setDress ok");
    assert_eq!(hd_res.ret, Value::String("ok".into()));
    let first_frame = {
        let main_p = store.get_player(uid).unwrap();
        assert_ne!(main_p.dress_id, companion_hid as u32);
        assert_eq!(main_p.heroes.get(&companion_hid).unwrap().dress_id, 103);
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

#[test]
fn mine_tech_capture_time_settles_expired_evicted_extended_bonus_and_persists() {
    let base_ts = 1_796_300_000u64;
    let (tmp_dir, mut store, mut gameplay, data_store, uid_a) =
        boot_player_env("gserver_mine_tech_count", "pid_mt_a", "LumberA", base_ts);
    store
        .register_account("pid_mt_b", "pid_mt_b", "LumberB", "tok_mt_b", base_ts)
        .unwrap();
    let uid_b = store
        .create_character("pid_mt_b", "game2900161", 1, "LumberB", base_ts)
        .unwrap()
        .uid;
    store
        .mutate_player(uid_a, base_ts, |p| {
            p.grant_currency(CurrencyType::Execution, 500, base_ts);
            p.grant_currency(CurrencyType::Gold, 10_000, base_ts);
            p.grant_currency(CurrencyType::Copper, 1_000_000, base_ts);
            Ok(())
        })
        .unwrap();
    store
        .mutate_player(uid_b, base_ts, |p| {
            p.level = 150;
            p.grant_currency(CurrencyType::Execution, 500, base_ts);
            for (slot, htid) in [(2u8, 102u32), (3, 201), (4, 301), (5, 401), (6, 406)] {
                let hid = p.summon_hero(htid, 150)?;
                p.formation.position.insert(slot, hid);
            }
            for h in p.heroes.values_mut() {
                h.level = 150;
                h.evolve_level = 20;
                h.upgrade_level = 100;
            }
            p.recalculate_fight_force();
            Ok(())
        })
        .unwrap();
    resync_gameplay_with_store(&store, &mut gameplay, &data_store, uid_a);
    resync_gameplay_with_store(&store, &mut gameplay, &data_store, uid_b);

    // 1. Occupy pit (1001, 3) at base_ts. While active (+2h), `capture_time` stays 0 so Lua's
    //    `getTotleCaptureTime()` (`capture_time + (now - begin_time)`) never double-counts.
    let atk1 = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        base_ts,
        1,
        "mine.attack",
        vec![Value::Int(1001), Value::Int(3), Value::Int(0)],
    )
    .expect("A occupies pit 1001_3");
    assert_eq!(atk1.ret.get_field("is_win"), Some(&Value::Bool(true)));

    let tech_active = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        base_ts + 7_200,
        2,
        "mine.getTechInfo",
        vec![],
    )
    .unwrap();
    assert_eq!(
        tech_active
            .ret
            .get_field("capture_time")
            .and_then(Value::as_i64),
        Some(0),
        "active pit must stay in selfInfo without being pre-added to historical capture_time"
    );
    let self_active = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        base_ts + 7_200,
        3,
        "mine.getSelfInfo",
        vec![],
    )
    .unwrap();
    assert!(matches!(
        self_active.ret.get_field("selfInfo"),
        Some(Value::Array { dense, .. }) if dense.len() == 1
    ));

    // 2. Natural expiration after 8h (28_800s): `mine.getTechInfo` settles exactly 28_800s once,
    //    clears `selfInfo`, and never double-counts on subsequent calls.
    let t_exp1 = base_ts + 28_800;
    let tech_exp1 = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        t_exp1,
        4,
        "mine.getTechInfo",
        vec![],
    )
    .unwrap();
    assert_eq!(
        tech_exp1
            .ret
            .get_field("capture_time")
            .and_then(Value::as_i64),
        Some(28_800),
        "expired 8h pit must settle 28_800s into capture_time"
    );
    let tech_exp1_again = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        t_exp1 + 60,
        5,
        "mine.getTechInfo",
        vec![],
    )
    .unwrap();
    assert_eq!(
        tech_exp1_again
            .ret
            .get_field("capture_time")
            .and_then(Value::as_i64),
        Some(28_800),
        "settled expired pit must never be double-counted"
    );
    let self_after_exp = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        t_exp1 + 60,
        6,
        "mine.getSelfInfo",
        vec![],
    )
    .unwrap();
    assert!(matches!(
        self_after_exp.ret.get_field("selfInfo"),
        Some(Value::Array { dense, .. }) if dense.is_empty()
    ));

    // 3. Occupy again, extend 3x (max 32h = 115_200s), and manually endCapture after 20h (72_000s).
    //    Must credit full 72_000s (not truncated at 4h * 4 = 57_600s).
    let t2 = t_exp1 + 100;
    call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        t2,
        7,
        "mine.attack",
        vec![Value::Int(1001), Value::Int(4), Value::Int(0)],
    )
    .unwrap();
    for i in 0..3u64 {
        call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid_a,
            t2 + 1 + i,
            8 + i,
            "mine.extend",
            vec![Value::Int(1001), Value::Int(4)],
        )
        .unwrap();
    }
    let copper_before_end_no_tech = store
        .get_player(uid_a)
        .unwrap()
        .currency(CurrencyType::Copper);
    call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        t2 + 72_000,
        11,
        "mine.endCapture",
        vec![Value::Int(1001), Value::Int(4)],
    )
    .unwrap();
    assert_eq!(
        store
            .get_player(uid_a)
            .unwrap()
            .currency(CurrencyType::Copper),
        copper_before_end_no_tech,
        "mine.endCapture must deliver Copper solely via Reward Center (source=40) without 2x direct payout"
    );
    let rc_no_tech = gameplay
        .mail_center
        .get_reward_list(uid_a, 0, 50, t2 + 72_000);
    let rid_no_tech = rc_no_tech
        .as_array()
        .unwrap()
        .iter()
        .filter(|b| b.get("source").and_then(|v| v.as_u32()) == Some(40))
        .filter_map(|b| b.get("rid").and_then(|v| v.as_u64()))
        .max()
        .expect("source=40 reward bundle");
    let mut gp_a = gserver_gameplay::state_sync::profile_to_gameplay_state_with_store(
        store.get_player(uid_a).unwrap(),
        Some(&data_store),
    );
    let copper_before_rc_no_tech = gp_a.copper;
    gameplay
        .mail_center
        .receive_reward(&mut gp_a, rid_no_tech, t2 + 72_001)
        .unwrap();
    let copper_gain_no_tech = (gp_a.copper - copper_before_rc_no_tech) as u64;
    assert_eq!(copper_gain_no_tech, 50_000 + 72_000 * 100);
    let tech_after_end = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        t2 + 72_000,
        12,
        "mine.getTechInfo",
        vec![],
    )
    .unwrap();
    assert_eq!(
        tech_after_end
            .ret
            .get_field("capture_time")
            .and_then(Value::as_i64),
        Some(28_800 + 72_000)
    );

    // 4. Occupy + extend 2x (authentic mine.db longer_limit=2 -> 24h = 86_400s) and let expire
    //    -> total 187_200s (52h >= 50h tier 1!).
    let t3 = t2 + 72_100;
    call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        t3,
        13,
        "mine.attack",
        vec![Value::Int(1001), Value::Int(5), Value::Int(0)],
    )
    .unwrap();
    for i in 0..2u64 {
        call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid_a,
            t3 + 1 + i,
            14 + i,
            "mine.extend",
            vec![Value::Int(1001), Value::Int(5)],
        )
        .unwrap();
    }
    let t4 = t3 + 86_400;
    let tech_52h = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        t4,
        17,
        "mine.getTechInfo",
        vec![],
    )
    .unwrap();
    assert_eq!(
        tech_52h
            .ret
            .get_field("capture_time")
            .and_then(Value::as_i64),
        Some(187_200),
        "52h total occupation must accumulate cleanly"
    );

    // 5. Unlock Thuật Đốn Gỗ 1 (+5% production bonus) and verify +5% Copper on next settlement!
    call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        t4 + 1,
        18,
        "mine.openTech",
        vec![Value::Int(1)],
    )
    .unwrap();
    let t5 = t4 + 10;
    call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        t5,
        19,
        "mine.attack",
        vec![Value::Int(1001), Value::Int(6), Value::Int(0)],
    )
    .unwrap();
    for i in 0..2u64 {
        call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid_a,
            t5 + 1 + i,
            20 + i,
            "mine.extend",
            vec![Value::Int(1001), Value::Int(6)],
        )
        .unwrap();
    }
    let copper_before_bonus = store
        .get_player(uid_a)
        .unwrap()
        .currency(CurrencyType::Copper);
    call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        t5 + 72_000,
        23,
        "mine.endCapture",
        vec![Value::Int(1001), Value::Int(6)],
    )
    .unwrap();
    assert_eq!(
        store
            .get_player(uid_a)
            .unwrap()
            .currency(CurrencyType::Copper),
        copper_before_bonus,
        "mine.endCapture with tech must also pay via Reward Center only (no 2x Copper)"
    );
    let rc_with_tech = gameplay
        .mail_center
        .get_reward_list(uid_a, 0, 50, t5 + 72_000);
    let rid_with_tech = rc_with_tech
        .as_array()
        .unwrap()
        .iter()
        .filter(|b| b.get("source").and_then(|v| v.as_u32()) == Some(40))
        .filter_map(|b| b.get("rid").and_then(|v| v.as_u64()))
        .max()
        .expect("source=40 tech reward bundle");
    let mut gp_a2 = gserver_gameplay::state_sync::profile_to_gameplay_state_with_store(
        store.get_player(uid_a).unwrap(),
        Some(&data_store),
    );
    let copper_before_rc_tech = gp_a2.copper;
    gameplay
        .mail_center
        .receive_reward(&mut gp_a2, rid_with_tech, t5 + 72_001)
        .unwrap();
    let copper_gain_with_tech = (gp_a2.copper - copper_before_rc_tech) as u64;
    assert_eq!(
        copper_gain_with_tech,
        copper_gain_no_tech * 10_500 / 10_000,
        "Thuật Đốn Gỗ 1 (+5%) must boost mine copper output by exactly 5%"
    );

    // 6. Eviction by stronger player B after 3h (10_800s) must credit A's capture_time!
    let t6 = t5 + 72_100;
    call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        t6,
        24,
        "mine.attack",
        vec![Value::Int(1001), Value::Int(7), Value::Int(0)],
    )
    .unwrap();
    let steal = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_b,
        t6 + 10_800,
        25,
        "mine.attack",
        vec![Value::Int(1001), Value::Int(7), Value::Int(uid_a as i32)],
    )
    .unwrap();
    assert_eq!(steal.ret.get_field("is_win"), Some(&Value::Bool(true)));
    let expected_total_secs = 187_200 + 72_000 + 10_800;
    let tech_after_evict = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        t6 + 10_800,
        26,
        "mine.getTechInfo",
        vec![],
    )
    .unwrap();
    assert_eq!(
        tech_after_evict
            .ret
            .get_field("capture_time")
            .and_then(Value::as_i64),
        Some(expected_total_secs)
    );

    // 7. worldMine refresh push carries real player server_id (not hardcoded 1) and settles expired pits.
    let wm_atk = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        t6 + 10_900,
        27,
        "worldMine.attack",
        vec![
            Value::Int(1001),
            Value::Int(2),
            Value::Int(1),
            Value::Int(0),
        ],
    )
    .unwrap();
    let wm_push = wm_atk
        .caller_pushes
        .iter()
        .find(|e| e.callback_name.as_deref() == Some("re.worldMine.refreshMine"))
        .expect("worldMine refresh push");
    assert_eq!(
        wm_push.ret.get_field("server_id").and_then(Value::as_i64),
        Some(2_900_161),
        "worldMine refreshMine must carry real player server_id for Lua isMeBySidAndPid"
    );
    let wm_tech_exp = call(
        &mut store,
        &mut gameplay,
        &data_store,
        uid_a,
        t6 + 10_900 + 28_800,
        28,
        "worldMine.getTechInfo",
        vec![],
    )
    .unwrap();
    assert_eq!(
        wm_tech_exp
            .ret
            .get_field("capture_time")
            .and_then(Value::as_i64),
        Some(28_800)
    );

    // 8. Cold SQLite reopen preserves capture_time + opened_tech durably.
    store.flush_sync().expect("flush");
    drop(store);
    let reopened =
        PlayerStore::open_turso_only(&tmp_dir, gserver_player::StarterPackConfig::default())
            .expect("reopen");
    let reloaded = reopened.get_main_player(uid_a).expect("reloaded A");
    assert_eq!(
        reloaded
            .va_config
            .get("mine_state")
            .and_then(|v| v.get("capture_time"))
            .and_then(PlayerJson::as_u64),
        Some(expected_total_secs as u64)
    );
    assert_eq!(
        reloaded
            .va_config
            .get("world_mine_state")
            .and_then(|v| v.get("capture_time"))
            .and_then(PlayerJson::as_u64),
        Some(28_800)
    );

    let _ = std::fs::remove_dir_all(&tmp_dir);
}
