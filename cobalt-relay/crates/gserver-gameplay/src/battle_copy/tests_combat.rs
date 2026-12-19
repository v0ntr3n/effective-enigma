#[cfg(test)]
mod unit_tests_combat {
    use super::super::tests::unit_tests::{make_geared_lv_player, TS};
    use super::super::*;
    use crate::mail::RewardEntry;
    use crate::player::BagCategory;
    use crate::protocol::DtoValue;
    use std::collections::BTreeMap;

    #[test]
    fn rem5_daily_copy_pass_and_sweep_are_atomic_on_bag_full() {
        let (mut copy, mut daily) = (CopyCampaignEngine::default(), DailyCopyEngine::default());
        let mut p = make_geared_lv_player(888, "DailyCopyAtomicTester", 1, 50);
        p.gold = 50_000;
        p.bag.grid_max.insert(BagCategory::Treasure, 200);
        assert!(
            p.bag.add_item(182_001, 200, TS).is_ok()
                && p.bag.is_category_full(BagCategory::Treasure)
        );

        assert!(daily.attack(&p, 3, 301, &mut copy).is_ok() && daily.pending.contains_key(&p.uid));
        let info_before = daily.get_info(p.uid, Some(3));
        assert_eq!(
            (
                info_before.get("last_num").and_then(DtoValue::as_u32),
                info_before
                    .get("pass")
                    .and_then(DtoValue::as_array)
                    .map(<[_]>::len)
            ),
            (Some(2), Some(0))
        );

        assert_eq!(daily.pass(&mut p, 3, 301, TS).unwrap_err(), "bag_full");
        assert!(daily.pending.contains_key(&p.uid));
        let info_fail = daily.get_info(p.uid, Some(3));
        assert_eq!(
            (
                info_fail.get("last_num").and_then(DtoValue::as_u32),
                info_fail
                    .get("pass")
                    .and_then(DtoValue::as_array)
                    .map(<[_]>::len)
            ),
            (Some(2), Some(0))
        );

        let (t_start, t_end) = BagCategory::Treasure.gid_range();
        let freed_gid = *p.bag.slots.range(t_start..=t_end).next().unwrap().0;
        p.bag.slots.remove(&freed_gid);
        assert_eq!(
            daily
                .pass(&mut p, 3, 301, TS)
                .unwrap()
                .0
                .get("last_num")
                .and_then(DtoValue::as_u32),
            Some(2)
        );
        assert!(!daily.pending.contains_key(&p.uid));

        // Replace the newly added `181_001` stack slot with a non-stackable `182_001` so `Treasure`
        // is 200/200 full without an existing `181_001` stack before testing replay `pass`/`sweep`.
        p.bag.slots.remove(&freed_gid);
        assert!(p.bag.add_item(182_001, 1, TS).is_ok());

        assert!(daily.attack(&p, 3, 301, &mut copy).is_ok());
        assert_eq!(daily.pass(&mut p, 3, 301, TS).unwrap_err(), "bag_full");
        assert!(daily.pending.contains_key(&p.uid));
        assert_eq!(
            daily
                .get_info(p.uid, Some(3))
                .get("last_num")
                .and_then(DtoValue::as_u32),
            Some(2)
        );

        assert_eq!(daily.sweep(&mut p, 3, 301, TS).unwrap_err(), "bag_full");
        assert_eq!(
            daily
                .get_info(p.uid, Some(3))
                .get("last_num")
                .and_then(DtoValue::as_u32),
            Some(2)
        );

        let freed_gid2 = *p.bag.slots.range(t_start..=t_end).next().unwrap().0;
        p.bag.slots.remove(&freed_gid2);
        assert_eq!(
            daily
                .sweep(&mut p, 3, 301, TS)
                .unwrap()
                .0
                .get("last_num")
                .and_then(DtoValue::as_u32),
            Some(1)
        );
    }

    #[test]
    fn pillar_1_2_u64_monster_stats_dummy_filter_wire_fixes_and_unit_calculator() {
        // 1. Dummy 20_000_000 filtered out of stage & mode spawns
        assert!(is_dummy_monster_id(20_000_000));
        let filtered_team =
            build_authentic_mode_team2(&[(20_000_000, 0), (10_010_112, 2)], 90_001, 1, 10_010_112);
        assert_eq!(filtered_team.len(), 1);
        assert_eq!(filtered_team[0].htid, 10_010_112);

        // 2. u64 > u32::MAX monster (`10001010101` actMonsterNian.db) roundtrips via AMF3 Int64
        let nian = CombatUnit::monster(99_001, 10_001_010_101u64, 0, 30);
        assert_eq!(nian.htid, 10_001_010_101u64);
        assert_eq!(
            (
                nian.max_hp,
                nian.gen_atk,
                nian.normal_skill_id,
                nian.rage_skill_id
            ),
            (3_802, 422, 20_003_102, 20_003_101)
        );
        let nian_dto = nian.to_unit_dto();
        assert_eq!(
            nian_dto.get("htid").and_then(DtoValue::as_i64),
            Some(10_001_010_101i64)
        );

        let p = make_geared_lv_player(77_001, "NianSlayer", 1, 60);
        let t1 = extract_player_combat_units(&p);
        let sim_nian = simulate_battle(
            555_001,
            false,
            &t1,
            std::slice::from_ref(&nian),
            DtoValue::Null,
            DtoValue::Null,
            &[],
        );
        let decoded_nian = decode_zlib_amf3(&sim_nian.to_zlib_amf3_report_bytes()).unwrap();
        let stat_t2_htid = decoded_nian
            .get("statisticalDataInfo")
            .and_then(|s| s.get("team2"))
            .and_then(|t| t.get("info"))
            .and_then(DtoValue::as_array)
            .and_then(|a| a.first())
            .and_then(|u| u.get("htid"))
            .and_then(DtoValue::as_i64);
        assert_eq!(stat_t2_htid, Some(10_001_010_101i64));
        let res_t2_htid = decoded_nian
            .get("heroResoultInfo")
            .and_then(DtoValue::as_array)
            .and_then(|a| a.first())
            .and_then(|m| m.get("team2"))
            .and_then(DtoValue::as_array)
            .and_then(|a| a.first())
            .and_then(|u| u.get("htid"))
            .and_then(DtoValue::as_i64);
        assert_eq!(res_t2_htid, Some(10_001_010_101i64));

        // 3. Dynamic Rebel (`16010111`) scales by `player_level.max(30)` & Devil/Soaring `devil_soaring_scale`
        let reb_10 = CombatUnit::monster(91_001, 16_010_111u64, 0, 10);
        let reb_30 = CombatUnit::monster(91_002, 16_010_111u64, 0, 30);
        let reb_90 = CombatUnit::monster(91_003, 16_010_111u64, 0, 90);
        assert_eq!(reb_10.max_hp, reb_30.max_hp);
        assert!(reb_90.max_hp > reb_30.max_hp * 2);

        let devil_s1 = build_devil_soaring_team2(1, false, &t1, 97_001, 180_000_105);
        assert_eq!(devil_s1[0].max_hp, 1_500);
        assert_eq!(devil_s1[0].gen_atk, 300);
        let devil_s3_mirror = build_devil_soaring_team2(3, false, &t1, 97_101, 180_000_105);
        assert_eq!(devil_s3_mirror.len(), t1.len());
        assert_eq!(devil_s3_mirror[0].max_hp, (t1[0].max_hp * 6_500) / 10_000);
        let soar_s9_mirror = build_devil_soaring_team2(9, true, &t1, 98_101, 190_000_105);
        assert_eq!(soar_s9_mirror[0].max_hp, (t1[0].max_hp * 9_000) / 10_000);

        // 4. All 4 mandatory `to_unit_dto()` wire/formula fixes (`BabelTower 80000001` & Hero)
        let babel_m = CombatUnit::monster(92_001, 80_000_001u64, 0, 50);
        let b_dto = babel_m.to_unit_dto();
        // (1) Distinct meleeAtkBase, magicAtkBase, generalAtkBase (no 2x double-counted ATK!)
        let m_atk = b_dto
            .get("meleeAtkBase")
            .and_then(DtoValue::as_i64)
            .unwrap();
        let mg_atk = b_dto
            .get("magicAtkBase")
            .and_then(DtoValue::as_i64)
            .unwrap();
        let g_atk = b_dto
            .get("generalAtkBase")
            .and_then(DtoValue::as_i64)
            .unwrap();
        assert_eq!((m_atk, mg_atk, g_atk), (0, 0, 36_456));
        // (2) `finalUndamage` present, `finalAvoid` absent
        assert!(b_dto.get("finalUndamage").is_some() && b_dto.get("finalAvoid").is_none());
        // (3) `hit` is pure `hit_bonus` (`8861`), NOT `+ 10000` (`18861`)
        assert_eq!(b_dto.get("hit").and_then(DtoValue::as_i64), Some(8_861));
        // (4) `47..50` emitted as `0`, folded into `newcomAtk*` / `newrageAtk*` (`138..141`)
        for zero_k in [
            "comAtkDamageAdd",
            "comAtkUndamageAdd",
            "rageAtkDamageAdd",
            "rageAtkUndamageAdd",
        ] {
            assert_eq!(b_dto.get(zero_k).and_then(DtoValue::as_i64), Some(0));
        }
        assert_eq!(
            b_dto.get("newcomAtkDamageAdd").and_then(DtoValue::as_i64),
            Some(1_480)
        );
        assert_eq!(
            b_dto.get("newrageAtkDamageAdd").and_then(DtoValue::as_i64),
            Some(300)
        );
        for req_k in [
            "leadBase",
            "forceBase",
            "intellectBase",
            "parry",
            "dodge",
            "critResist",
            "parryResist",
            "parryUndamageRatio",
            "critDamageRatio",
            "finalDamageAdd",
            "finalUndamageAdd",
            "angryness_resis",
            "ignore_deduction_blood",
            "ImmuneIds",
        ] {
            assert!(b_dto.get(req_k).is_some(), "missing PropertyKey {req_k}");
        }

        // 5. UnitCalculator channel 3 (heal `42601`) and channel 5 (buff `42602`) + crit/parry/dodge
        let mut wounded = CombatUnit::monster(81_001, 10_010_112u64, 0, 1);
        wounded.max_hp = 5_000;
        wounded.cur_hp = 500;
        let mut healer = CombatUnit::monster(81_002, 10_010_112u64, 1, 1);
        healer.gen_atk = 1_000;
        healer.atk = 1_000;
        healer.normal_skill_id = 42_601; // channel 3 heal
        healer.rage_skill_id = 42_602; // channel 5 buff
        healer.cur_rage = 0;
        let mut dummy_enemy = CombatUnit::monster(82_001, 10_010_112u64, 0, 1);
        dummy_enemy.max_hp = 50_000;
        dummy_enemy.cur_hp = 50_000;
        dummy_enemy.gen_atk = 1;
        dummy_enemy.atk = 1;
        dummy_enemy.dodge = 50_000; // high dodge tests miss path on wounded's physical swing!

        let sim_heal = simulate_battle(
            999_111,
            false,
            &[wounded, healer],
            &[dummy_enemy],
            DtoValue::Null,
            DtoValue::Null,
            &[],
        );
        let all_cure = sim_heal
            .fight_report_dto
            .get("statisticalDataInfo")
            .and_then(|s| s.get("team1"))
            .and_then(|t| t.get("allCure"))
            .and_then(DtoValue::as_i64)
            .unwrap_or(0);
        assert!(
            all_cure >= 900,
            "Channel 3 skill 42601 must heal wounded ally and record allCure > 0, got {all_cure}"
        );
    }

    #[test]
    fn wave1_to_both_report_bytes_and_composite_range_isolation() {
        let mut p1 = make_geared_lv_player(41_001, "RangeUser1", 1, 80);
        let mut p2 = make_geared_lv_player(41_002, "RangeUser2", 2, 85);
        p1.pid = "custom_pid_41001".to_owned();
        p2.pid = "custom_pid_41002".to_owned();
        p1.execution = 500;
        p2.execution = 500;
        p1.energy = 100;
        p2.energy = 100;

        let t1 = extract_player_combat_units(&p1);
        let t2 = build_stage_team2(100_101, 90_000_001, 10);
        let sim = simulate_battle(
            777_888,
            false,
            &t1,
            &t2,
            build_user_battle_dto_with_utid(
                p1.uid,
                &p1.uname,
                p1.utid,
                p1.level,
                p1.vip,
                p1.fight_force(),
                p1.dress_id,
            ),
            build_user_battle_dto(0, "Wave1Boss", 10, 0, 15_000, 0),
            &[RewardEntry::Copper(2_000)],
        );
        let (raw_both, zlib_both) = sim.to_both_report_bytes();
        assert_eq!(raw_both, sim.to_amf3_report_bytes());
        assert_eq!(zlib_both, sim.to_zlib_amf3_report_bytes());
        assert_eq!(
            decode_zlib_amf3(&zlib_both)
                .unwrap()
                .get("brid")
                .and_then(DtoValue::as_u64),
            Some(777_888)
        );

        // Verify pending stage battle report blob lookup before & after pass, plus multi-uid range export isolation
        let mut copy = CopyCampaignEngine::new();
        let atk_dto = copy.attack_stage(&p1, 1001, 100_101, false).unwrap();
        let pend_brid = atk_dto.get("brid").and_then(DtoValue::as_u64).unwrap();
        let blob_while_pending = copy
            .get_record_blob(pend_brid)
            .expect("record blob available while pending");
        copy.pass_stage(&mut p1, 1001, 100_101, TS).unwrap();
        assert_eq!(
            copy.get_record_blob(pend_brid).as_deref(),
            Some(blob_while_pending.as_slice())
        );
        copy.pass_tm_stage(&mut p2, 1001, 100_101, TS).unwrap();

        let exp_p1 = copy.export_player_progress(p1.uid);
        let exp_p2 = copy.export_player_progress(p2.uid);
        assert!(exp_p1.get("1").is_some() && exp_p1.get("tm").is_none());
        assert!(exp_p2.get("1").is_none() && exp_p2.get("tm").is_some());

        // DailyCopy, Discover, EatChicken composite range isolation across adjacent uids
        let mut daily = DailyCopyEngine::default();
        daily.attack(&p1, 1, 1001, &mut copy).unwrap();
        daily.pass(&mut p1, 1, 1001, TS).unwrap();
        daily.attack(&p2, 2, 2001, &mut copy).unwrap();
        daily.pass(&mut p2, 2, 2001, TS).unwrap();
        let d_exp1 = daily.export_player_state(p1.uid).unwrap();
        assert!(d_exp1.get("1").is_some() && d_exp1.get("2").is_none());

        let mut disc = DiscoverEngine::default();
        disc.attack_mob(&mut p1, 1, TS).unwrap();
        disc.patrol(p1.uid, 1, TS).unwrap();
        disc.attack_mob(&mut p2, 1, TS).unwrap();
        let disc_exp2 = disc.export_player_state(p2.uid).unwrap();
        assert!(disc_exp2
            .get("patrolling_cities")
            .and_then(DtoValue::as_map)
            .unwrap()
            .is_empty());

        let mut chicken = EatChickenService::default();
        chicken.eat_chicken(&mut p1, TS).unwrap();
        chicken.eat_chicken(&mut p2, TS).unwrap();
        chicken.clear_player_state(p1.uid);
        assert!(chicken.export_player_state(p1.uid).is_none());
        assert_eq!(
            chicken
                .export_player_state(p2.uid)
                .unwrap()
                .as_array()
                .unwrap()
                .len(),
            1
        );

        // Arena custom PID O(1) lookup & formation DTO
        let mut arena = ArenaEngine::new();
        arena.enter_arena(&p1);
        arena.enter_arena(&p2);
        let all_players = BTreeMap::from([(p1.uid, p1.clone()), (p2.uid, p2.clone())]);
        let f_dto =
            arena.build_other_formation_for_target("custom_pid_41002", &p1, &all_players, false);
        assert_eq!(f_dto.get("uid").and_then(DtoValue::as_u64), Some(p2.uid));
    }

    #[test]
    fn battle_team_dto_empty_companions_preserves_legacy_shape() {
        let p = make_geared_lv_player(91_001, "EmptyCompUser", 1, 60);
        let t1 = extract_player_combat_units(&p);
        let t2 = build_stage_team2(100_101, 90_000_001, 10);
        let u1 = build_user_battle_dto_with_utid(p.uid, &p.uname, p.utid, p.level, 0, 50_000, 0);
        let u2 = build_user_battle_dto(0, "NPC", 10, 0, 10_000, 0);

        let dto = build_attack_server_dto_with_companions(
            888_001,
            false,
            &t1,
            &t2,
            u1,
            u2,
            &[],
            BTreeMap::new(),
            Some(&BattleTeamCompanions::default()),
            None,
        );
        let team1 = &dto
            .get("battleInfo")
            .unwrap()
            .get("arrTeam1")
            .unwrap()
            .as_array()
            .unwrap()[0];
        let t1_map = team1.as_map().unwrap();
        assert!(t1_map["arrGodAnimalInfo"].as_map().unwrap().is_empty());
        assert!(t1_map["arrGodAnimalSkill"].as_map().unwrap().is_empty());
        assert!(t1_map["arrTopAnimalInfo"].as_map().unwrap().is_empty());
        assert!(t1_map["arrTopAnimalSkill"].as_map().unwrap().is_empty());
        assert!(!t1_map.contains_key("arrCounsellor"));
        assert!(!t1_map.contains_key("arrGodAnimalAngerPer"));
    }

    #[test]
    fn battle_team_dto_serializes_godanimal_topanimal_and_counsellor_companions() {
        let p = make_geared_lv_player(91_002, "Uid50001Mirror", 13, 167);
        let t1 = extract_player_combat_units(&p);
        let t2 = build_stage_team2(100_101, 90_000_001, 10);
        let u1 = build_user_battle_dto_with_utid(p.uid, &p.uname, p.utid, p.level, 16, 5_000_000, 1);
        let u2 = build_user_battle_dto(0, "NPC", 10, 0, 10_000, 0);

        let companions = BattleTeamCompanions {
            god_animals: vec![
                GodAnimalCompanion {
                    slot: 1,
                    item_template_id: 603_001,
                    reinforce_level: 120,
                    star_level: 6,
                },
                GodAnimalCompanion {
                    slot: 2,
                    item_template_id: 603_003,
                    reinforce_level: 120,
                    star_level: 7,
                },
                GodAnimalCompanion {
                    slot: 3,
                    item_template_id: 604_016,
                    reinforce_level: 120,
                    star_level: 0,
                },
                GodAnimalCompanion {
                    slot: 4,
                    item_template_id: 604_015,
                    reinforce_level: 120,
                    star_level: 2,
                },
            ],
            top_animals: vec![
                TopAnimalCompanion {
                    slot: 1,
                    item_template_id: 5_400_001,
                    reinforce_level: 120,
                    star_level: 7,
                },
                TopAnimalCompanion {
                    slot: 2,
                    item_template_id: 5_400_002,
                    reinforce_level: 120,
                    star_level: 7,
                },
            ],
            counsellors: vec![CounsellorCompanion {
                slot: 1,
                item_id: 90_026_475,
                item_template_id: 4_300_004,
                progress_level: 100,
                star_level: 50,
                awake_level: 0,
            }],
        };

        let dto = build_attack_server_dto_with_companions(
            888_002,
            false,
            &t1,
            &t2,
            u1,
            u2,
            &[],
            BTreeMap::new(),
            Some(&companions),
            None,
        );
        let team1 = dto
            .get("battleInfo")
            .unwrap()
            .get("arrTeam1")
            .unwrap()
            .as_array()
            .unwrap()[0]
            .as_map()
            .unwrap();

        // 4 GodAnimals with matching info & skill keys ("1".."4")
        let ga_info = team1["arrGodAnimalInfo"].as_map().unwrap();
        let ga_skill = team1["arrGodAnimalSkill"].as_map().unwrap();
        assert_eq!(ga_info.len(), 4);
        assert_eq!(ga_skill.len(), 4);
        assert_eq!(
            ga_info["1"].get("item_template_id").and_then(DtoValue::as_u64),
            Some(603_001)
        );
        assert!(ga_info["1"].get("finalAtk").and_then(DtoValue::as_i64).unwrap_or(0) > 0);
        let ga1_skills = ga_skill["1"].as_array().unwrap();
        assert_eq!(ga1_skills.len(), 2);
        assert_eq!(ga1_skills[0].as_array().unwrap()[0].as_u64(), Some(10_030_101));
        assert_eq!(ga1_skills[1].as_array().unwrap()[0].as_u64(), Some(10_030_108));
        let ga3_skills = ga_skill["3"].as_array().unwrap();
        assert_eq!(ga3_skills[0].as_array().unwrap()[0].as_u64(), Some(10_084_101));
        assert_eq!(ga3_skills[1].as_array().unwrap()[0].as_u64(), Some(10_084_102));

        // 2 TopAnimals + anger suppression
        let ta_info = team1["arrTopAnimalInfo"].as_map().unwrap();
        let ta_skill = team1["arrTopAnimalSkill"].as_map().unwrap();
        let anger_per = team1["arrGodAnimalAngerPer"].as_map().unwrap();
        assert_eq!(ta_info.len(), 2);
        assert_eq!(ta_skill.len(), 2);
        assert_eq!(
            ta_info["1"].get("item_template_id").and_then(DtoValue::as_u64),
            Some(5_400_001)
        );
        assert_eq!(
            ta_skill["1"].as_array().unwrap()[0].as_array().unwrap()[0].as_u64(),
            Some(23_003_001)
        );
        assert_eq!(
            ta_skill["1"].as_array().unwrap()[1].as_array().unwrap()[0].as_u64(),
            Some(23_003_009)
        );
        assert_eq!(anger_per["1"].as_u64(), Some(9_000));
        assert_eq!(anger_per["2"].as_u64(), Some(9_000));

        // 1 Counsellor (4300004 -> hero_id 10106, pos 17, skills 5910402 / 5910401)
        let couns_map = team1["arrCounsellor"].as_map().unwrap();
        assert_eq!(couns_map.len(), 1);
        let c1 = couns_map["1"].as_map().unwrap();
        assert_eq!(c1["htid"].as_u64(), Some(10_106));
        assert_eq!(c1["position"].as_u64(), Some(17));
        assert!(c1["maxHp"].as_i64().unwrap_or(0) > 0);
        assert_eq!(c1["curHp"], c1["maxHp"]);
        let c_hid = c1["hid"].as_u64().unwrap();
        assert!(c_hid > 0);
        assert!(!t1.iter().any(|u| u.hid == c_hid));
        assert!(!t2.iter().any(|u| u.hid == c_hid));
        let c_skills = c1["arrSkill"].as_array().unwrap();
        assert_eq!(c_skills[0].as_array().unwrap()[0].as_u64(), Some(5_910_402));
        assert_eq!(c_skills[1].as_array().unwrap()[0].as_u64(), Some(5_910_401));
    }

    #[test]
    fn battle_companions_cache_populated_and_cleared_on_unequip() {
        let uid = 91_003u64;
        let comp = BattleTeamCompanions {
            god_animals: vec![GodAnimalCompanion {
                slot: 1,
                item_template_id: 603_001,
                reinforce_level: 50,
                star_level: 3,
            }],
            top_animals: Vec::new(),
            counsellors: Vec::new(),
        };
        cache_player_battle_companions(uid, comp.clone());
        assert_eq!(cached_player_battle_companions(uid), Some(comp));

        // build_attack_server_dto picks up cached companions automatically via user1_dto["uid"]
        let p = make_geared_lv_player(uid, "CachedCompUser", 1, 60);
        let t1 = extract_player_combat_units(&p);
        let t2 = build_stage_team2(100_101, 90_000_001, 10);
        let u1 = build_user_battle_dto_with_utid(uid, &p.uname, p.utid, p.level, 0, 50_000, 0);
        let u2 = build_user_battle_dto(0, "NPC", 10, 0, 10_000, 0);
        let dto = build_attack_server_dto(888_003, false, &t1, &t2, u1, u2, &[]);
        let team1 = dto
            .get("battleInfo")
            .unwrap()
            .get("arrTeam1")
            .unwrap()
            .as_array()
            .unwrap()[0]
            .as_map()
            .unwrap();
        assert_eq!(
            team1["arrGodAnimalInfo"].as_map().unwrap()["1"]
                .get("item_template_id")
                .and_then(DtoValue::as_u64),
            Some(603_001)
        );

        // Clearing with empty companions removes the cache entry
        cache_player_battle_companions(uid, BattleTeamCompanions::default());
        assert_eq!(cached_player_battle_companions(uid), None);
    }

    #[test]
    fn slot0_protagonist_htid13_unit_dto_fields_valid() {
        let mut p = make_geared_lv_player(91_004, "ProtagAudit", 13, 167);
        let lead_hid = p.roster.formation[0];
        if let Some(hero) = p.roster.heroes.get_mut(&lead_hid) {
            hero.htid = 13;
            hero.level = 167;
            hero.evolve_level = 25;
            hero.awake_rank = 6;
            hero.awake_level = 0;
            hero.dress_id = 0;
        }
        let units = extract_player_combat_units(&p);
        let slot0 = units
            .iter()
            .find(|u| u.hid == lead_hid)
            .expect("slot 0 protagonist present");
        let dto = slot0.to_unit_dto();
        assert_eq!(dto.get("position").and_then(DtoValue::as_u64), Some(0));
        assert_eq!(dto.get("htid").and_then(DtoValue::as_u64), Some(13));
        assert_eq!(dto.get("dress_id").and_then(DtoValue::as_u64), Some(0));
        let max_hp = dto.get("maxHp").and_then(DtoValue::as_i64).unwrap_or(0);
        let cur_hp = dto.get("curHp").and_then(DtoValue::as_i64).unwrap_or(0);
        assert!(max_hp > 0);
        assert_eq!(cur_hp, max_hp);
    }
}
