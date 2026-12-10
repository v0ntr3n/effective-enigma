use gserver_player::{
    BagItem, BagType, CurrencyType, JsonValue as PlayerJson,
};
use gserver_protocol::Value;
use crate::bridge::u64_to_amf3;
use super::*;
use super::ctx::parse_sell_bag_entries;

    fn boot_player_env(
        suffix: &str,
        pid: &str,
        uname: &str,
        now_ts: u64,
    ) -> (std::path::PathBuf, PlayerStore, GameplayEngine, GameDataStore, u64) {
        let tmp_dir = std::env::temp_dir().join(format!("{suffix}_{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&tmp_dir);
        std::fs::create_dir_all(&tmp_dir).expect("create temp test dir");
        let mut store = PlayerStore::open(&tmp_dir, gserver_player::StarterPackConfig::default())
            .expect("open PlayerStore");
        store.register_account(pid, pid, uname, "tok", now_ts).expect("register account");
        let uid = store.create_character(pid, "game2900161", 1, uname, now_ts).expect("create character").uid;
        let mut gameplay = GameplayEngine::new(1);
        let data_store = GameDataStore::new_embedded();
        resync_gameplay_with_store(&store, &mut gameplay, &data_store, uid);
        (tmp_dir, store, gameplay, data_store, uid)
    }

    #[allow(clippy::too_many_arguments)]
    fn call(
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
            (1u64, "0", Value::dense_array(vec![Value::Int(0), Value::Int(1)])),
            (4u64, "1", Value::dense_array(vec![Value::Int(0), Value::Int(1)])),
            (5u64, "stray", Value::dense_array(vec![Value::Int(30005), Value::Int(1)])),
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
            assert_eq!(parse_sell_bag_entries(&req).unwrap_err(), "invalid_sell_entry");
        }

        let mut zero_req = RpcRequest::with_seq_id("bag.sellItems", 2, vec![], "tok");
        zero_req.raw_args = Some(Value::Array {
            dense: vec![Value::Int(1)],
            assoc: vec![("0".to_string(), Value::Int(0))],
        });
        assert_eq!(parse_sell_bag_entries(&zero_req).unwrap_err(), "invalid_sell_entry");

        let scalar_req = RpcRequest::with_seq_id("bag.sellItem", 3, vec![Value::Int(30005), Value::Int(2)], "tok");
        let parsed = parse_sell_bag_entries(&scalar_req).expect("valid scalar sellItem");
        assert_eq!(parsed.len(), 1);
        assert_eq!((parsed[0].gid, parsed[0].num), (30005, Some(2)));
    }

    #[test]
    fn rem6_compose_rejects_unmatched_u64_truncation_and_preserves_item_id_lookup() {
        let now_ts = 1_700_000_000u64;
        let (tmp_dir, mut store, mut gameplay, data_store, uid) =
            boot_player_env("gserver_player_rpcs_rem6_test", "pid_rem6", "Rem6Unit", now_ts);

        let large_hero_item_id: u64 = (1u64 << 33) + 50_105;
        let large_arm_item_id: u64 = (1u64 << 33) + 3_113_001;
        store
            .mutate_player(uid, now_ts, |p| {
                p.grant_currency(CurrencyType::Copper, 1_000_000, now_ts);
                p.inventory.insert_instance(BagItem::new(0, large_hero_item_id, 50_105, 100, now_ts)?)?;
                p.inventory.insert_instance(BagItem::new(0, large_arm_item_id, 3_113_001, 40, now_ts)?)?;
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
            call(&mut store, &mut gameplay, &data_store, uid, now_ts, 10, "exchange.composeHero", vec![Value::Double(bad_hero_id), Value::Int(1)]).err(),
            Some("invalid_fragment_id".to_string())
        );
        for sibling in ["exchange.composeArm", "exchange.composeTreasureByFragment", "forge.composeSoulSkill"] {
            assert_eq!(
                call(&mut store, &mut gameplay, &data_store, uid, now_ts, 11, sibling, vec![Value::Double(bad_arm_id), Value::Int(1)]).err(),
                Some("invalid_fragment_id".to_string()),
                "{sibling} must reject unmatched >= 2^32"
            );
        }
        for treas_m in ["exchange.oneKeycomposeTreasure", "exchange.oneKeyComposeTreasure"] {
            assert_eq!(
                call(&mut store, &mut gameplay, &data_store, uid, now_ts, 12, treas_m, vec![Value::Double(bad_treas_id)]).err(),
                Some("invalid_treasure_id".to_string())
            );
            assert!(call(&mut store, &mut gameplay, &data_store, uid, now_ts, 13, treas_m, vec![]).is_ok());
        }
        assert!(call(&mut store, &mut gameplay, &data_store, uid, now_ts, 14, "exchange.composeHero", vec![Value::Double(large_hero_item_id as f64), Value::Int(1)]).is_ok());
        assert!(call(&mut store, &mut gameplay, &data_store, uid, now_ts, 15, "exchange.composeArm", vec![Value::Double(large_arm_item_id as f64), Value::Int(1)]).is_ok());
        assert_eq!(
            call(&mut store, &mut gameplay, &data_store, uid, now_ts, 16, "spirit.transferSpirit", vec![Value::Int(1), Value::Int(2), Value::Int(257), Value::Int(258)]).err(),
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
                p.inventory.bags.get(&bt).and_then(|s| s.values().find(|it| it.item_template_id == tid)).unwrap().gid
            };
            (gid_of(BagType::Soul, 50_105), gid_of(BagType::Arm, 101_001), gid_of(BagType::TopAnimal, 5_400_001), p.inventory.count_by_template(50_105))
        };
        for (method, bad_gid) in [
            ("formation.addTopAnimal", frag_gid),
            ("topanimal.addTopAnimal", frag_gid),
            ("formation.addTopAnimal", arm_gid),
            ("topanimal.addTopAnimal", arm_gid),
        ] {
            assert_eq!(
                call(&mut store, &mut gameplay, &data_store, uid, now_ts, 17, method, vec![Value::Int(1), Value::Int(bad_gid as i32)]).err(),
                Some("equip_type_mismatch".to_string())
            );
        }
        assert_eq!(store.get_player(uid).unwrap().inventory.count_by_template(50_105), frag_count_before);
        assert!(call(&mut store, &mut gameplay, &data_store, uid, now_ts, 18, "topanimal.addTopAnimal", vec![Value::Int(1), Value::Int(ta_gid as i32)]).is_ok());
        {
            let p = store.get_player(uid).unwrap();
            let equipped = p.formation.topanimal.get(&1).and_then(|o| o.as_ref()).expect("equipped topanimal");
            assert_eq!((equipped.item_num, equipped.gid, p.inventory.count_by_template(5_400_001)), (1, 0, 0));
        }
        assert!(call(&mut store, &mut gameplay, &data_store, uid, now_ts, 19, "topanimal.removeTopAnimal", vec![Value::Int(1)]).is_ok());
        assert_eq!(store.get_player(uid).unwrap().inventory.count_by_template(5_400_001), 1);

        let _ = std::fs::remove_dir_all(&tmp_dir);
    }

    #[test]
    fn lua_rpc_payload_compat_all_15_fixes() {
        let now_ts = 1_700_000_100u64;
        let (tmp_dir, mut store, mut gameplay, data_store, uid) =
            boot_player_env("gserver_player_rpcs_lua15_test", "pid_lua15", "Lua15Unit", now_ts);

        let (main_hid, arm_id, spirit_id, ga_id, ta_id, godarm_id) = {
            store
                .mutate_player(uid, now_ts, |p| {
                    p.grant_currency(CurrencyType::Gold, 100_000, now_ts);
                    p.grant_currency(CurrencyType::Copper, 10_000_000, now_ts);
                    p.grant_currency(CurrencyType::SpiritCoin, 100_000, now_ts);
                    p.grant_currency(CurrencyType::GodarmCoin, 100_000, now_ts);
                    for (tid, qty) in [
                        (101_001, 1), (200_001, 1), (600_001, 1), (5_400_001, 1),
                        (500_001, 1), (3_113_001, 40), (3_220_011, 5), (3_220_012, 5), (3_220_013, 5),
                    ] {
                        p.add_item_with_delta(tid, qty, now_ts)?;
                    }
                    Ok(())
                })
                .expect("seed lua15 items");
            let p = store.get_player(uid).expect("exists");
            let hid = *p.heroes.keys().next().expect("protagonist hero");
            let find_id = |bt: BagType, tid: u32| {
                p.inventory.bags.get(&bt).and_then(|m| m.values().find(|it| it.item_template_id == tid)).unwrap().item_id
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
            (1, "formation.addMultiArming", vec![Value::dense_array(vec![Value::dense_array(vec![Value::Int(1), Value::Int(1), u64_to_amf3(arm_id)])])]),
            (2, "spirit.addMultiSpirit", vec![Value::dense_array(vec![Value::dense_array(vec![Value::Int(1), Value::Int(1), u64_to_amf3(spirit_id)])])]),
            (3, "formation.addGodAnimal", vec![u64_to_amf3(ga_id), Value::Int(1)]),
            (4, "formation.addTopAnimal", vec![u64_to_amf3(ta_id), Value::Int(1)]),
            (5, "formation.getOtherServerPositionInfo", vec![Value::Int(999), Value::Int(123_456)]),
            (6, "wash.doWash", vec![u64_to_amf3(main_hid), Value::Int(0), Value::Int(0)]),
            (7, "wash.save", vec![u64_to_amf3(main_hid), Value::Int(0)]),
            (8, "wash.transferWash", vec![u64_to_amf3(main_hid), u64_to_amf3(main_hid), Value::dense_array(vec![Value::Int(0)])]),
            (9, "forge.godArmWash", vec![u64_to_amf3(godarm_id), Value::Bool(true)]),
            (10, "forge.upgradeGodAnimal", vec![u64_to_amf3(ga_id), Value::dense_array(vec![Value::dense_array(vec![Value::Int(5_200_001), Value::Int(2)])])]),
            (11, "forge.composeSoulSkill", vec![Value::Int(3_113_001), Value::dense_array(vec![Value::Int(1001)])]),
            (12, "exchange.composeTreasure", vec![Value::dense_array(vec![Value::Int(182_001)])]),
            (13, "exchange.oneKeycomposeTreasure", vec![]),
            (14, "forge.armWashRefresh", vec![u64_to_amf3(arm_id), Value::Int(0)]),
            (15, "forge.armOneKeyWash", vec![u64_to_amf3(arm_id), Value::Int(4), Value::Int(0)]),
            (19, "trayGold.promote", vec![u64_to_amf3(main_hid)]),
            (20, "tmTrayGold.addHeroTrayGoldGift", vec![u64_to_amf3(main_hid), Value::Int(1)]),
            (21, "forge.toTrayGold", vec![u64_to_amf3(arm_id)]),
        ] {
            let res = call(&mut store, &mut gameplay, &data_store, uid, now_ts, seq, method, args);
            assert!(res.is_ok(), "{method} failed: {:?}", res.err());
        }

        let r12 = call(&mut store, &mut gameplay, &data_store, uid, now_ts, 16, "forge.reinforceSpiritOneKey", vec![u64_to_amf3(spirit_id), Value::Int(2)])
            .expect("reinforceSpiritOneKey ok");
        let lv_after = r12.ret.get_field("level").and_then(Value::as_i64).unwrap_or(0);
        assert!(lv_after >= 3, "expected spirit level >= 3 after addLevel=2, got {lv_after}");

        for m in ["dress.set", "dress.setAttrDress", "dress.reinforce", "dress.reinforceOneKey"] {
            assert!(call(&mut store, &mut gameplay, &data_store, uid, now_ts, 17, m, vec![Value::Int(1)]).is_ok(), "{m} failed");
        }
        store.mutate_player(uid, now_ts, |p| {
            for tid in [1_200_301, 1_200_302, 1_200_303, 1_200_304, 1_200_305, 1_200_306, 1_200_101, 1_200_102, 1_200_103, 1_200_104, 1_200_201, 1_200_202] {
                let _ = p.add_item(tid, 20, now_ts);
            }
            Ok(())
        }).expect("grant pills");
        for m in ["heroPill.promote", "heroPill.inlay", "heroPill.inlayOnekey", "heroPill.compose", "heroPill.composeOnekey"] {
            assert!(call(&mut store, &mut gameplay, &data_store, uid, now_ts, 18, m, vec![u64_to_amf3(main_hid)]).is_ok(), "{m} failed");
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

        store.mutate_player(uid_a, now_ts, |p| {
            for pt in 1..=4u32 {
                for g in 1..=5u32 {
                    let _ = p.add_item(1_200_000 + pt * 100 + g, 10, now_ts);
                }
            }
            Ok(())
        }).expect("grant pills");
        let _ = call(
            &mut store,
            &mut gameplay,
            &data_store,
            uid_a,
            now_ts,
            3,
            "heroPill.inlay",
            vec![u64_to_amf3(hid_a), Value::Int(1), Value::Int(1_200_101)],
        )
        .expect("heroPill.inlay");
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
        let hero_wire = all_heroes_a.get_field(&hid_a.to_string()).expect("hero wire");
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

        
        assert!(inspect.caller_pushes.is_empty(), "must emit zero caller pushes");
        assert_eq!(store.get_player(uid_b).unwrap().formation.position, b_squad_before);
        assert_eq!(inspect.ret.get_field("uname").and_then(Value::as_str), Some("OpponentA"));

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
        assert!(cs_inspect.ret.get_field("bagInfo").and_then(|b| b.get_field("arm")).is_some());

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
            assert_eq!(dense[0].get_field("uname").and_then(Value::as_str), Some("MinerA"));
            assert_eq!(dense[0].get_field("occupant_uid").and_then(Value::as_i64), Some(uid_a as i64));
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
            assert_eq!(dense[0].get_field("uname").and_then(Value::as_str), Some("MinerA"));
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
            assert_eq!(dense[0].get_field("uname").and_then(Value::as_str), Some("MinerB"));
            assert_eq!(dense[0].get_field("occupant_uid").and_then(Value::as_i64), Some(uid_b as i64));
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
                        it.va_item_text.insert("reinforce_level".into(), PlayerJson::from(400u32));
                        it.va_item_text.insert("progress_level".into(), PlayerJson::from(60u32));
                        it.va_item_text.insert("upgrade_level".into(), PlayerJson::from(1500u32));
                        it.va_item_text.insert("star_level".into(), PlayerJson::from(24u32));
                    }
                }
                p.recalculate_fight_force();
                Ok(())
            })
            .unwrap();
        let mut used_arm_b = std::collections::BTreeSet::new();
        for slot in 1..=6i32 {
            for (sub, tid) in [(1i32, 169_101u32), (2, 169_102), (3, 169_103), (4, 169_104), (9, 537_005)] {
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
                        it.va_item_text.insert("reinforce_level".into(), PlayerJson::from(300u32));
                        it.va_item_text.insert("progress_level".into(), PlayerJson::from(60u32));
                        it.va_item_text.insert("upgrade_level".into(), PlayerJson::from(400u32));
                        it.va_item_text.insert("star_level".into(), PlayerJson::from(24u32));
                    }
                }
                p.recalculate_fight_force();
                Ok(())
            })
            .expect("boost uid_a for real monster.db combat");
        let mut used_arm_a = std::collections::BTreeSet::new();
        for slot in 1..=5i32 {
            for (sub, tid) in [(1i32, 169_101u32), (2, 169_102), (3, 169_103), (4, 169_104), (9, 537_005)] {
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
            call(&mut store, &mut gameplay, &data_store, uid_a, now_ts, 1, "passcity.attack", vec![Value::Int(3)]).err(),
            Some("passcity_stage_locked".to_string())
        );
        assert_eq!(
            call(&mut store, &mut gameplay, &data_store, uid_a, now_ts, 2, "passcity.openBox", vec![Value::Int(6)]).err(),
            Some("passcity_box_locked".to_string())
        );
        for stg in 1..=6i32 {
            let atk = call(&mut store, &mut gameplay, &data_store, uid_a, now_ts, 10 + stg as u64, "passcity.attack", vec![Value::Int(stg)])
                .expect("passcity.attack");
            assert!(matches!(atk.ret.get_field("fightRet"), Some(Value::ByteArray(b)) if !b.is_empty()));
            let ps = call(&mut store, &mut gameplay, &data_store, uid_a, now_ts, 20 + stg as u64, "passcity.pass", vec![Value::Int(stg)])
                .expect("passcity.pass");
            assert_eq!(ps.ret.get_field("battle_Result"), Some(&Value::Int(1)));
        }
        assert!(call(&mut store, &mut gameplay, &data_store, uid_a, now_ts, 30, "passcity.openBox", vec![Value::Int(6)]).is_ok());

        
        for (prefix, ch, s1, s2) in [
            ("pillCopy", 9001, 900101, 900102),
            ("statueCopy", 13001, 1300101, 1300102),
            ("darkGoldCopy", 12001, 1200101, 1200102),
        ] {
            assert_eq!(
                call(&mut store, &mut gameplay, &data_store, uid_a, now_ts, 40, &format!("{prefix}.attack"), vec![Value::Int(ch), Value::Int(s2)]).err(),
                Some("stronghold_locked".to_string())
            );
            assert_eq!(
                call(&mut store, &mut gameplay, &data_store, uid_a, now_ts, 41, &format!("{prefix}.sweep"), vec![Value::Int(ch), Value::Int(s1), Value::Int(1)]).err(),
                Some("stronghold_not_passed".to_string())
            );
            let atk = call(&mut store, &mut gameplay, &data_store, uid_a, now_ts, 42, &format!("{prefix}.attack"), vec![Value::Int(ch), Value::Int(s1)])
                .expect("copy attack");
            assert!(matches!(atk.ret.get_field("fightRet"), Some(Value::ByteArray(b)) if !b.is_empty()));
            let ps = call(&mut store, &mut gameplay, &data_store, uid_a, now_ts, 43, &format!("{prefix}.pass"), vec![Value::Int(ch), Value::Int(s1)])
                .expect("copy pass");
            assert_eq!(ps.ret.get_field("battle_result"), Some(&Value::Int(1)));
            assert!(call(&mut store, &mut gameplay, &data_store, uid_a, now_ts, 44, &format!("{prefix}.sweep"), vec![Value::Int(ch), Value::Int(s1), Value::Int(1)]).is_ok());
        }

        
        assert_eq!(
            call(&mut store, &mut gameplay, &data_store, uid_a, now_ts, 50, "animalCopy.enterLayerEnemy", vec![Value::Int(2)]).err(),
            Some("animal_layer_locked".to_string())
        );
        assert_eq!(
            call(&mut store, &mut gameplay, &data_store, uid_a, now_ts, 51, "animalCopy.attack", vec![Value::Int(1), Value::Int(10)]).err(),
            Some("animal_pos_locked".to_string())
        );
        for pnode in [1, 4, 7, 10] {
            let r = call(&mut store, &mut gameplay, &data_store, uid_a, now_ts, 52, "animalCopy.attack", vec![Value::Int(1), Value::Int(pnode)])
                .expect("animalCopy.attack");
            assert_eq!(r.ret.get_field("result"), Some(&Value::Int(1)));
            assert!(matches!(r.ret.get_field("fightRet"), Some(Value::ByteArray(b)) if !b.is_empty()));
        }
        assert!(call(&mut store, &mut gameplay, &data_store, uid_a, now_ts, 53, "animalCopy.openBox", vec![Value::Int(1), Value::Int(1)]).is_ok());
        assert!(call(&mut store, &mut gameplay, &data_store, uid_a, now_ts, 54, "animalCopy.enterLayerEnemy", vec![Value::Int(2)]).is_ok());

        
        let _ = call(&mut store, &mut gameplay, &data_store, uid_a, now_ts, 60, "trialRoad.getInfo", vec![]).unwrap();
        assert_eq!(
            call(&mut store, &mut gameplay, &data_store, uid_a, now_ts, 61, "trialRoad.attack", vec![Value::Int(1), Value::Int(2)]).err(),
            Some("trial_pos_locked".to_string())
        );
        let tr_atk = call(&mut store, &mut gameplay, &data_store, uid_a, now_ts, 62, "trialRoad.attack", vec![Value::Int(1), Value::Int(1)])
            .expect("trialRoad.attack");
        assert_eq!(tr_atk.ret.get_field("errCode").and_then(Value::as_str), Some("ok"));
        assert!(matches!(tr_atk.ret.get_field("fightRet"), Some(Value::ByteArray(b)) if !b.is_empty()));

        
        
        let before_frag = store.get_player(uid_a).unwrap().inventory.count_by_template(183_001);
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
            store.get_player(uid_a).unwrap().inventory.count_by_template(183_001),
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
            store.get_player(uid_a).unwrap().inventory.count_by_template(183_001),
            before_frag + 1,
            "must drop fragment on battle win"
        );

        
        assert_eq!(
            call(&mut store, &mut gameplay, &data_store, uid_a, now_ts, 80, "clanBattleBoss.attack", vec![Value::Int(600_102)]).err(),
            Some("clan_boss_locked_or_defeated".to_string())
        );
        let boss_hit_a = call(&mut store, &mut gameplay, &data_store, uid_a, now_ts, 81, "clanBattleBoss.attack", vec![])
            .expect("A hits guild boss 600101");
        let dmg_a = boss_hit_a.ret.get_field("damage").and_then(Value::as_i64).unwrap_or(0);
        assert!(dmg_a > 0);
        assert!(matches!(boss_hit_a.ret.get_field("fightRet"), Some(Value::ByteArray(b)) if !b.is_empty()));

        
        let mut cur_boss = call(&mut store, &mut gameplay, &data_store, uid_b, now_ts, 82, "clanBattleBoss.getInfo", vec![])
            .unwrap()
            .ret
            .get_field("boss_id")
            .and_then(Value::as_i64)
            .unwrap_or(0);
        let mut step_seq = 83u64;
        while cur_boss == 600_101 && step_seq < 90 {
            let hit_b = call(&mut store, &mut gameplay, &data_store, uid_b, now_ts, step_seq, "clanBattleBoss.attack", vec![])
                .expect("B hits guild boss");
            cur_boss = hit_b.ret.get_field("next_boss_id").and_then(Value::as_i64).unwrap_or(0);
            step_seq += 1;
        }
        assert_eq!(cur_boss, 600_102, "guild boss must advance to 600102 after 600101 HP reaches 0");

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
                res.caller_pushes.iter().any(|e| e.callback_name.as_deref() == Some(expected_cb)),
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

        store.create_tm_character(uid, 101, now_ts + 300).expect("create tm character");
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
                res.caller_pushes.iter().any(|e| e.callback_name.as_deref() == Some(expected_cb)),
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
        crate::event_pay_rpcs::try_handle_event_or_pay_rpc(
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
        let _ = call(&mut store, &mut gameplay, &data_store, uid, now_ts, 1, "trialRoad.getInfo", vec![])
            .expect("initial trialRoad.getInfo");
        let rev_before = store.get_player(uid).unwrap().revision;
        let wal_before = store.wal_size_bytes();
        let tr_info = call(&mut store, &mut gameplay, &data_store, uid, now_ts + 1, 2, "trialRoad.getInfo", vec![])
            .expect("second trialRoad.getInfo");
        assert!(tr_info.ret.get_field("va_map").is_some());
        assert_eq!(store.get_player(uid).unwrap().revision, rev_before);
        assert_eq!(store.wal_size_bytes(), wal_before);

        // 2. clanBattleBoss.getInfo / CGCBBoss.getBaseInfo: only save_clan_boss_kv when newly inserted
        let _ = call(&mut store, &mut gameplay, &data_store, uid, now_ts + 2, 3, "clanBattleBoss.getInfo", vec![])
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
                pl.event_state.insert("clean_battle_boss".into(), PlayerJson::empty_object());
                Ok(())
            })
            .unwrap();
        let _ = call(&mut store, &mut gameplay, &data_store, uid, now_ts + 3, 4, "clanBattleBoss.getInfo", vec![])
            .expect("second clanBattleBoss.getInfo");
        let _ = call(&mut store, &mut gameplay, &data_store, uid, now_ts + 4, 5, "CGCBBoss.getBaseInfo", vec![])
            .expect("CGCBBoss.getBaseInfo");
        assert_eq!(
            store.get_kv_json("shared_clan_battle_boss_v1_main").unwrap().as_deref(),
            Some(marked_kv.as_str()),
            "read-only clanBattleBoss.getInfo must not overwrite existing guild KV"
        );

        // 3. activityWeekGift.getInfo: skip mutate_quiet once day/week buckets & rows exist
        let _ = call_ep(&mut store, &mut gameplay, &data_store, uid, now_ts + 5, 6, "activityWeekGift.getInfo", vec![])
            .expect("initial activityWeekGift.getInfo");
        let rev_wg = store.get_player(uid).unwrap().revision;
        let wal_wg = store.wal_size_bytes();
        let wg_res = call_ep(&mut store, &mut gameplay, &data_store, uid, now_ts + 10, 7, "activityWeekGift.getInfo", vec![])
            .expect("second activityWeekGift.getInfo");
        assert!(wg_res.ret.get_field("day_gift").is_some());
        assert!(wg_res.ret.get_field("week_gift").is_some());
        assert_eq!(store.get_player(uid).unwrap().revision, rev_wg);
        assert_eq!(store.wal_size_bytes(), wal_wg);

        // 4. friend.*: skip writes for non-mutating methods, target_uid == 0, and idempotent duplicates
        let rev_fr = store.get_player(uid).unwrap().revision;
        let wal_fr = store.wal_size_bytes();
        for (idx, (m, args)) in [
            ("friend.sendMsg", vec![Value::Int(888), Value::String("hi".into())]),
            ("friend.refuseFriend", vec![Value::Int(888)]),
            ("friend.delBlack", vec![Value::Int(888)]),
            ("friend.requestFriendByName", vec![Value::String("nobody".into())]),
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

        let _ = call_ep(&mut store, &mut gameplay, &data_store, uid, now_ts + 30, 30, "friend.applyFriend", vec![Value::Int(888)])
            .expect("applyFriend 888");
        assert_eq!(store.get_player(uid).unwrap().revision, rev_fr + 1);
        let _ = call_ep(&mut store, &mut gameplay, &data_store, uid, now_ts + 31, 31, "friend.loveFriend", vec![Value::Int(888)])
            .expect("duplicate friend add 888");
        assert_eq!(store.get_player(uid).unwrap().revision, rev_fr + 1);
        let _ = call_ep(&mut store, &mut gameplay, &data_store, uid, now_ts + 32, 32, "friend.blackFriend", vec![Value::Int(888)])
            .expect("blackFriend 888");
        assert_eq!(store.get_player(uid).unwrap().revision, rev_fr + 2);

        // 5. friendEnergy.presentEnergy*: zero writes and zero caller_pushes
        let rev_fe = store.get_player(uid).unwrap().revision;
        let wal_fe = store.wal_size_bytes();
        for (seq, m) in [(40, "friendEnergy.presentEnergy"), (41, "friendEnergy.presentEnergyForList")] {
            let res = call_ep(&mut store, &mut gameplay, &data_store, uid, now_ts + seq, seq, m, vec![Value::Int(888)])
                .expect(m);
            assert!(res.caller_pushes.is_empty(), "{m} must not emit spurious user.updateUser push");
        }
        assert_eq!(store.get_player(uid).unwrap().revision, rev_fe);
        assert_eq!(store.wal_size_bytes(), wal_fe);

        // 6. exchange.oneKeycomposeTreasure: skip mutate when no treasure fragments are composable
        let rev_ex = store.get_player(uid).unwrap().revision;
        let wal_ex = store.wal_size_bytes();
        let comp = call(&mut store, &mut gameplay, &data_store, uid, now_ts + 50, 50, "exchange.oneKeycomposeTreasure", vec![])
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

        let _ = call(&mut store, &mut gameplay, &data_store, uid, now_ts + 1, 1, "trialRoad.getInfo", vec![])
            .expect("trialRoad.getInfo");
        let copper_before = store.get_player(uid).unwrap().currency(CurrencyType::Copper);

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
        assert_eq!(atk.ret.get_field("errCode").and_then(Value::as_str), Some("ok"));

        let copper_after = store.get_player(uid).unwrap().currency(CurrencyType::Copper);
        assert!(copper_after > copper_before, "winning trialRoad.attack must grant copper");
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
        assert!(payload.get_field("fc").is_none(), "user.updateUser must NEVER contain fc");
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

        store.mutate_player(uid, now_ts, |p| {
            p.grant_currency(gserver_player::CurrencyType::VoucherCoin, 10, now_ts);
            Ok(())
        }).expect("grant voucher_coin");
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
        store.register_account("pid_w1_def", "pid_w1_def", "Wave1Def", "tok2", now_ts).unwrap();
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

        for unknown in ["ncopy.doBattle", "guild.getGuildInfo", "mail.getMailBoxList", "ping_no_dot", ""] {
            let res = try_handle_player_rpc(
                &mut store,
                &mut gameplay,
                &data_store,
                uid_a,
                &RpcRequest::with_seq_id(unknown, 1, vec![], "tok"),
                now_ts,
            );
            assert!(res.is_none(), "non-player RPC {unknown:?} must fast-exit with None");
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
        assert_eq!(pvp_pid_res.ret.get_field("ret").and_then(Value::as_str), Some("ok"));
        assert!(matches!(pvp_pid_res.ret.get_field("fightRet"), Some(Value::ByteArray(b)) if !b.is_empty()));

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
        assert_eq!(pvp_guard_res.ret.get_field("ret").and_then(Value::as_str), Some("ok"));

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
