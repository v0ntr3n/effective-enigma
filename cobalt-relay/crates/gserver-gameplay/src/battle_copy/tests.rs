#[cfg(test)]
mod unit_tests {
    use std::collections::BTreeMap;
    use crate::cross_guild::CrossGuildEngine;
    use crate::mail::RewardEntry;
    use crate::player::{BagCategory, PlayerState};
    use crate::protocol::{push, DtoValue};
    use super::super::*;

    const TS: u64 = 1_795_521_600;

    fn make_lv_player(uid: u64, name: &str, utid: u32, lv: u32) -> PlayerState {
        let mut p = PlayerState::new(uid, name, utid);
        p.level = lv;
        if let Some(h) = p.roster.heroes.get_mut(&10_000_001) {
            h.level = lv;
            h.recalculate_stats();
        }
        p
    }

    fn make_geared_lv_player(uid: u64, name: &str, utid: u32, lv: u32) -> PlayerState {
        let mut p = make_lv_player(uid, name, utid, lv);
        let equip_full_set = |h: &mut crate::player::HeroInstance| {
            for (subslot, tid) in [(1u8, 169_101u32), (2, 169_102), (3, 169_103), (4, 169_104)] {
                h.equip_item(gserver_data::EquippedItemInput {
                    subslot,
                    reinforce_level: 100,
                    ..gserver_data::EquippedItemInput::new(tid, 100, 10)
                });
            }
            h.equip_item(gserver_data::EquippedItemInput {
                subslot: 5,
                reinforce_level: 40,
                ..gserver_data::EquippedItemInput::new(185_001, 40, 5)
            });
            h.evolve_level = 10;
            h.recalculate_stats();
        };
        if let Some(h) = p.roster.heroes.get_mut(&10_000_001) {
            equip_full_set(h);
        }
        for (idx, htid) in [101u32, 201, 301, 401, 102].into_iter().enumerate() {
            let (recruited, _) = p.roster.recruit_hero(htid, lv, TS);
            if let Some(rh) = p.roster.heroes.get_mut(&recruited.hid) {
                equip_full_set(rh);
            }
            p.roster.formation[idx + 1] = recruited.hid;
        }
        p
    }

    #[test]
    fn zlib_amf3_roundtrip_and_battle_schema_invariants() {
        let p = PlayerState::new(1001, "ChuaCong", 1);
        let t1 = extract_player_combat_units(&p);
        let m = CombatUnit::monster(9001, 5001, 0, 5);
        assert!(m.htid > 20_000);
        assert_eq!((m.cur_rage, m.max_rage, m.rage_cost), (50, 100, 100));

        let sim = simulate_battle(
            700_001, false, &t1, &[m],
            build_user_battle_dto(1001, "ChuaCong", 10, 2, 15_000, 0),
            build_user_battle_dto(0, "HoangCan", 5, 0, 3_000, 0),
            &[RewardEntry::Copper(1_000)],
        );
        let seeds = sim.server_attack_dto.get("arrSeed").and_then(DtoValue::as_array).unwrap();
        assert!(!seeds.is_empty() && seeds[0].as_u64().unwrap() > 0);
        let user_info = sim.server_attack_dto.get("userInfo").and_then(DtoValue::as_map).unwrap();
        assert!(user_info.contains_key("1") && user_info.contains_key("2"));

        let zblob = sim.to_zlib_amf3_report_bytes();
        assert_eq!(zblob[0], 0x78);
        let decoded = decode_zlib_amf3(&zblob).unwrap();
        assert_eq!((decoded.get("appraisal").and_then(DtoValue::as_u32), decoded.get("result").and_then(DtoValue::as_u32)), (Some(50), Some(1)));
        assert!(decoded.get("heroPercentInfo").and_then(DtoValue::as_array).is_some());
        let stats = decoded.get("statisticalDataInfo").and_then(DtoValue::as_map).unwrap();
        assert!(stats.get("team1").and_then(|t| t.get("info")).is_some() && stats.get("team2").and_then(|t| t.get("info")).is_some());
    }

    #[test]
    fn normal_and_elite_copy_exact_db_unlock_and_sweep_array() {
        let mut p = make_lv_player(1001, "CopyHero", 106, 30);
        p.execution = 500;
        let mut engine = CopyCampaignEngine::new();
        assert_eq!(engine.attack_stage(&p, 1001, 100_104, false).unwrap_err(), "invalid_copy_stage");

        for st in [100_101, 100_102] { engine.pass_stage(&mut p, 1001, st, TS).unwrap(); }
        assert_eq!(engine.fetch_chapter_prize(&mut p, 1001, 1, TS).unwrap_err(), "stars_not_enough");
        assert!(engine.fetch_chapter_prize(&mut p, 1001, 0, TS).is_ok());

        for st in [100_103, 100_105] { engine.pass_stage(&mut p, 1001, st, TS).unwrap(); }
        assert!(engine.get_list(1001, 1).get("copyData").and_then(|c| c.get("1002")).is_none());

        engine.pass_stage(&mut p, 1001, 100_106, TS).unwrap();
        assert!(engine.get_list(1001, 1).get("copyData").and_then(|c| c.get("1002")).is_some());
        assert_eq!(engine.sweep_stage(&mut p, 1001, 100_101, 3, TS).unwrap().0.as_array().unwrap().len(), 3);

        let edata = EliteCopyEngine::get_info(&mut engine, 1001).get("copyData").and_then(DtoValue::as_map).cloned().unwrap();
        assert!(edata.contains_key("2001") && !edata.contains_key("1001"));
    }

    #[test]
    fn daily_copy_babel_dota_rebel_discover_devil_soaring_engines() {
        let mut p = make_geared_lv_player(1001, "DungeonTester", 1, 100);
        p.gold = 5_000;
        let mut copy_eng = CopyCampaignEngine::new();

        let mut daily = DailyCopyEngine::default();
        assert!(daily.get_info(1001, Some(1)).get("pass").and_then(DtoValue::as_array).is_some());
        daily.attack(&p, 1, 1001, &mut copy_eng).unwrap();
        daily.pass(&mut p, 1, 1001, TS).unwrap();
        daily.sweep(&mut p, 1, 1001, TS).unwrap();
        daily.buy_atk_num(&mut p, 1, 1, TS).unwrap();

        let mut babel = BabelTowerEngine::default();
        assert_eq!(babel.get_babeltower_info(1001, TS).get("floorInfo").and_then(|f| f.get("addBuff")).and_then(DtoValue::as_u32), Some(1001));
        babel.set_idx(1001, 1, 1).unwrap();
        assert_eq!(babel.attack(&mut p, 1, 1, &mut copy_eng, TS).unwrap().0.get("result").and_then(DtoValue::as_str), Some("success"));
        assert!(babel.pass_floor(1001, 1).unwrap().get("npcInfo").is_some());
        assert_eq!(babel.answer(&mut p, 2, 3, 1, TS).unwrap().0.get("result").and_then(DtoValue::as_str), Some("success"));
        assert_eq!(babel.auto_receive_reward(&mut p, 1, TS).unwrap().0.get("receive").and_then(DtoValue::as_array).unwrap().len(), 2);

        let mut dota = DotaTowerEngine::default();
        assert!(dota.get_info(1001).get("normal_layer").is_some());
        dota.attack(&p, 1, &mut copy_eng).unwrap();
        dota.pass(&mut p, 0, 1, true, TS).unwrap();
        dota.reset(&mut p, TS).unwrap();
        dota.sweep(&mut p, 0, TS).unwrap();

        let mut boss_rebel = WorldBossAndRebelEngine::new();
        let r_info = boss_rebel.get_rebel_info(&p, TS);
        assert_eq!(r_info.get("level_record").and_then(DtoValue::as_u32), Some(100));
        assert!(r_info.get("damage_reward").and_then(DtoValue::as_array).is_some() && r_info.get("self_rebel").and_then(|sr| sr.get("va_reward")).is_some());
        let entered_rebel = boss_rebel.enter_rebel(&p);
        assert!(!entered_rebel.get("rebel").and_then(DtoValue::as_array).unwrap().is_empty());
        boss_rebel.attack_rebel(&mut p, 1, 1, &mut copy_eng, TS).unwrap();
        assert!(boss_rebel.get_boss_data(&p, TS).get("atker").is_some());
        let boss_fiend = boss_rebel.get_boss_fiend_info(&p, TS);
        assert!(boss_fiend.get("boss").and_then(|b| b.get("va_kill_uid")).is_some() && boss_fiend.get("atker").and_then(|a| a.get("va_open_envelope")).is_some());
        let (boss_atk, _) = boss_rebel.attack_boss(&mut p, &mut copy_eng, TS).unwrap();
        let expected_ret = if boss_atk.get("boss_hp").and_then(DtoValue::as_i64) == Some(0) { Some(2) } else { Some(1) };
        assert_eq!(boss_atk.get("ret").and_then(DtoValue::as_u32), expected_ret);
        assert!(boss_atk.get("atk_hp").and_then(DtoValue::as_u64).unwrap_or(0) > 0 && boss_atk.get("br").is_some());
        let fiend_info = boss_rebel.get_fiend_info(TS);
        assert!(fiend_info.get("fiend").and_then(|f| f.get("max_hp")).is_some() && fiend_info.get("atker").and_then(|a| a.get("total_atk_hp")).is_some());

        let mut awake = AwakeCopyEngine::default();
        assert!(awake.get_info(1001).get("pass_str").is_some());
        awake.quick_battle(&mut p, 500_001, &mut copy_eng, TS).unwrap();

        let mut disc = DiscoverEngine::default();
        let disc_info = disc.get_discover(1001, 1);
        assert_eq!((disc_info.get("cur_hp").and_then(DtoValue::as_i64), disc_info.get("monster_id").and_then(DtoValue::as_u32)), (Some(20), Some(1)));
        assert!(disc.attack(&p, 1, &mut copy_eng).unwrap().get("damage").and_then(DtoValue::as_u64).unwrap_or(0) > 0);
        p.energy = 100;
        let mut kills = 0u32;
        for _ in 0..80 {
            let (ret, _) = disc.attack_mob(&mut p, 1, TS).unwrap();
            if let Some(n) = ret.get("new") {
                kills += 1;
                if n.get("monster_id").and_then(DtoValue::as_u32) == Some(1001) { break; }
            }
        }
        assert!(kills == 10 && p.energy < 100);
        assert_eq!(disc.pass(&mut p, 1, TS).unwrap().0.get("new").and_then(|n| n.get("monster_id")).and_then(DtoValue::as_u32), Some(1));
        assert_eq!(disc.receive_pass_reward(&mut p, 1, TS).unwrap().0.as_str(), Some("ok"));
        p.energy = 0;
        assert_eq!(disc.attack_mob(&mut p, 1, TS).unwrap().0.get("energy").and_then(DtoValue::as_u32), Some(0));
        disc.patrol(1001, 1, TS).unwrap();
        disc.receive_patrol_reward(&mut p, 1, TS + 60).unwrap();

        let mut devil = DevilCopyEngine::default();
        assert!(devil.get_info(1001).get("va_copy").is_some());
        devil.attack(&p, 1, &mut copy_eng).unwrap();
        devil.pass(&mut p, 1, &mut copy_eng, TS).unwrap();

        let mut soaring = SoaringCopyEngine::default();
        assert!(soaring.get_info(1001).get("va_copy").is_some());
        soaring.attack(&p, 1, &mut copy_eng).unwrap();
        soaring.pass(&mut p, 1, &mut copy_eng, TS).unwrap();
    }

    #[test]
    fn arena_signin_online_dailytask_achievement_and_eatchicken() {
        let mut p = make_lv_player(1001, "ActivityTester", 201, 50);
        p.vip = 4;
        p.gold = 5_000;
        let mut copy_eng = CopyCampaignEngine::new();

        let mut arena = ArenaEngine::new();
        let enter = arena.enter_arena(&p);
        assert!(enter.get("res").and_then(|r| r.get("reward_time")).and_then(DtoValue::as_u64).is_some());
        for comp in enter.get("res").and_then(|r| r.get("top10")).and_then(DtoValue::as_array).unwrap() {
            assert!((1..=2).contains(&comp.get("utid").and_then(DtoValue::as_u32).unwrap_or(0)));
        }
        let (ch_ret, _, _) = arena.challenge(&mut p, 15, &mut copy_eng, TS).unwrap();
        assert!(ch_ret.get("draw").is_some() && ch_ret.get("top10").and_then(DtoValue::as_array).is_some());
        assert_eq!(arena.sweep(&mut p, 14, 3, TS).unwrap().0.get("res").and_then(|r| r.get("result")).and_then(DtoValue::as_u32), Some(1));
        arena.buy_atk_num(&mut p, 2, TS).unwrap();
        assert_eq!(arena.enter_arena(&p).get("buy_num").and_then(DtoValue::as_u32), Some(2));
        assert_eq!(arena.tm_get_info(&p).get("err").and_then(DtoValue::as_str), Some("ok"));

        let mut sign = SignAndOnlineService::default();
        let s0 = sign.get_sign_info(1001, TS);
        assert_eq!((s0.get("level_sign").and_then(DtoValue::as_u32), s0.get("last_sign_vip_multi").and_then(DtoValue::as_u32)), (Some(0), Some(0)));
        assert_eq!(sign.sign_today(&mut p, TS).unwrap().0.get("vip_multi").and_then(DtoValue::as_bool), Some(false));
        assert_eq!(sign.get_sign_info(1001, TS).get("last_sign_time").and_then(DtoValue::as_u64), Some(TS));
        assert!(sign.get_super_checkin_info(1001, TS).get("va_sign").is_some());
        assert!(sign.get_online_info(&p).get("va_fetched").and_then(DtoValue::as_array).is_some());

        let mut dt = DailyTaskEngine::default();
        assert!(dt.get_info(&p).get("dailytask").is_some());
        assert!(dt.record_progress_push(1001, 1, 10).is_some());
        assert!(dt.record_progress_push(1001, 2, 5).is_some());
        let info_pre = dt.get_info(&p);
        assert_eq!(info_pre.get("dailytask").and_then(|d| d.get("1")).and_then(|t| t.get("task_status")).and_then(DtoValue::as_u32), Some(3));
        dt.receive_task(&mut p, 1, TS).unwrap();
        dt.receive_task(&mut p, 2, TS).unwrap();
        let info_post = dt.get_info(&p);
        assert_eq!(info_post.get("dailytask").and_then(|d| d.get("1")).and_then(|t| t.get("task_status")).and_then(DtoValue::as_u32), Some(4));
        dt.receive_active_point(&mut p, 20, TS).unwrap();

        let mut ach = AchievementEngine::default();
        assert!(ach.get_show_achievements(1001).get("achievements").is_some());
        ach.receive_achievement_prize(&mut p, 1, TS).unwrap();

        let mut chicken = EatChickenService::default();
        assert_eq!(chicken.get_info(1001, TS), DtoValue::Bool(true));
        let exec_before = p.execution;
        assert_eq!(chicken.eat_chicken(&mut p, TS).unwrap().0.get("power").and_then(DtoValue::as_u32), Some(50));
        assert_eq!((p.execution, chicken.get_info(1001, TS)), (exec_before + 50, DtoValue::Bool(false)));
    }

    #[test]
    fn m3_engines_export_import_roundtrip_and_online_tier_persistence() {
        let mut p = make_geared_lv_player(1001, "PersistHero", 1, 50);
        p.online_accum_secs = 1_200;

        let (mut arena, mut cp) = (ArenaEngine::new(), CopyCampaignEngine::new());
        arena.challenge(&mut p, 15, &mut cp, TS).unwrap();
        arena.fetch_challenge_num_reward(&mut p, 1, TS).unwrap();
        let mut arena2 = ArenaEngine::new();
        arena2.import_player_state(1001, &arena.export_player_state(1001).unwrap());
        assert_eq!(arena2.enter_arena(&p).get("position").and_then(DtoValue::as_u32), Some(15));
        assert_eq!(arena2.fetch_challenge_num_reward(&mut p, 1, TS), Err("already_claimed"));

        let mut sign = SignAndOnlineService::default();
        sign.sign_today(&mut p, TS).unwrap();
        sign.fetch_online_reward(&mut p, 1, TS).unwrap();
        let mut sign2 = SignAndOnlineService::default();
        sign2.import_player_state(1001, &sign.export_player_state(1001).unwrap());
        assert_eq!(sign2.fetch_online_reward(&mut p, 1, TS), Err("online_tier_already_claimed"));
        assert_eq!(sign2.get_online_info(&p).get("va_fetched").and_then(DtoValue::as_array).map(<[_]>::len), Some(1));

        let mut dt = DailyTaskEngine::default();
        assert!(dt.record_progress_push(1001, 1, 10).is_some());
        dt.receive_task(&mut p, 1, TS).unwrap();
        let mut dt2 = DailyTaskEngine::default();
        dt2.import_player_state(1001, &dt.export_player_state(1001).unwrap());
        assert_eq!(dt2.receive_task(&mut p, 1, TS), Err("task_already_claimed"));
        assert_eq!(dt2.get_info(&p).get("dailytask").and_then(|d| d.get("1")).and_then(|t| t.get("task_status")).and_then(DtoValue::as_u32), Some(4));

        let mut ach = AchievementEngine::default();
        ach.receive_achievement_prize(&mut p, 1, TS).unwrap();
        let mut ach2 = AchievementEngine::default();
        ach2.import_player_state(1001, &ach.export_player_state(1001).unwrap());
        assert_eq!(ach2.receive_achievement_prize(&mut p, 1, TS), Err("achievement_already_claimed"));

        let mut chicken = EatChickenService::default();
        chicken.eat_chicken(&mut p, TS).unwrap();
        let mut chicken2 = EatChickenService::default();
        chicken2.import_player_state(1001, &chicken.export_player_state(1001).unwrap());
        assert_eq!(chicken2.get_info(1001, TS), DtoValue::Bool(false));
    }

    #[test]
    fn rebel_timer_normalization_babel_ids_dota_cap_and_find_back() {
        let mut p = make_geared_lv_player(2002, "HardenedHero", 1, 50);
        p.gold = 5_000;
        p.copper = 1_000_000;
        let mut cp = CopyCampaignEngine::new();

        assert_eq!(RebelPlayerState::default().last_recovery_time, 0);
        let mut rebel = WorldBossAndRebelEngine::new();
        let now1 = 1_800_000_000u64;
        assert_eq!(rebel.get_rebel_info(&p, now1).get("last_recovery_time").and_then(DtoValue::as_u64), Some(now1));
        rebel.attack_rebel(&mut p, 1, 2, &mut cp, now1).unwrap();
        let now2 = now1 + 9_000;
        let info2 = rebel.get_rebel_info(&p, now2);
        assert_eq!(info2.get("atk_count").and_then(DtoValue::as_u32), Some(10));
        let lrt2 = info2.get("last_recovery_time").and_then(DtoValue::as_u64).unwrap();
        assert!(now2 >= lrt2 && now2 - lrt2 < REBEL_RECOVER_SECS);
        let now3 = now2 + 36_000;
        let info3 = rebel.get_rebel_info(&p, now3);
        assert_eq!((info3.get("atk_count").and_then(DtoValue::as_u32), info3.get("last_recovery_time").and_then(DtoValue::as_u64)), (Some(12), Some(now3)));

        let mut babel = BabelTowerEngine::default();
        let npcs: Vec<u32> = babel.get_babeltower_info(p.uid, now1).get("floorInfo").and_then(|f| f.get("npcInfo")).and_then(DtoValue::as_map).unwrap().values().filter_map(|v| v.get("npc").and_then(DtoValue::as_u32)).collect();
        assert_eq!(npcs, vec![1, 2, 38, 46, 74]);

        let mut dota = DotaTowerEngine::default();
        // Out-of-order jump is rejected by sequential gate
        assert_eq!(dota.attack_ext(&p, 2, false, &mut cp).unwrap_err(), "layer_locked");
        dota.players.entry(p.uid).or_default().normal_layer = 269;
        dota.players.entry(p.uid).or_default().normal_max_layer = 269;
        assert!(dota.attack_ext(&p, 270, false, &mut cp).is_ok());
        assert_eq!(dota.attack_ext(&p, 271, false, &mut cp).unwrap_err(), "invalid_tower_layer");

        dota.players.entry(p.uid).or_default().normal_layer = 309;
        dota.players.entry(p.uid).or_default().normal_max_layer = 309;
        assert!(dota.attack_ext(&p, 310, true, &mut cp).is_ok());
        assert_eq!(dota.attack_ext(&p, 311, true, &mut cp).unwrap_err(), "invalid_tower_layer");

        let extract_t2_htids = |dto: &DtoValue| -> Vec<u64> {
            dto.get("battleInfo").and_then(|b| b.get("arrTeam2")).and_then(DtoValue::as_array).and_then(|a| a.first()).and_then(|t| t.get("arrHero")).and_then(DtoValue::as_map)
                .map(|hs| hs.values().filter_map(|h| h.get("htid").and_then(DtoValue::as_u64)).collect()).unwrap_or_default()
        };
        dota.players.entry(p.uid).or_default().normal_layer = 2;
        dota.players.entry(p.uid).or_default().normal_max_layer = 10;
        let fl3 = extract_t2_htids(&dota.attack_mode(&p, 0, 3, false, &mut cp).unwrap());
        assert!(fl3.len() == 6 && fl3.contains(&18_010_315));
        dota.players.entry(p.uid).or_default().normal_layer = 4;
        assert_eq!(extract_t2_htids(&dota.attack_mode(&p, 0, 5, false, &mut cp).unwrap()), vec![18_010_512]);
        dota.players.entry(p.uid).or_default().normal_layer = 9;
        let fl10 = extract_t2_htids(&dota.attack_mode(&p, 0, 10, false, &mut cp).unwrap());
        assert!(fl10.len() == 6 && fl10.contains(&18_011_015));

        let el1 = extract_t2_htids(&dota.attack_mode(&p, 1, 1, false, &mut cp).unwrap());
        assert!(el1.len() == 5 && el1.contains(&18_211_115));
        dota.players.entry(p.uid).or_default().elite_max_layer = 1;
        assert!(extract_t2_htids(&dota.attack_mode(&p, 1, 2, false, &mut cp).unwrap()).contains(&18_220_115));

        let pg1 = extract_t2_htids(&dota.attack_mode(&p, 2, 1, false, &mut cp).unwrap());
        assert!(pg1.len() == 6 && pg1.contains(&50_000_005));
        dota.players.entry(p.uid).or_default().purgatory_max_layer = 1;
        assert!(extract_t2_htids(&dota.attack_mode(&p, 2, 2, false, &mut cp).unwrap()).contains(&50_000_011));

        let mut fb = FindBackEngine::default();
        p.level = 29;
        assert_eq!(fb.get_info(&p, now1).as_array().unwrap().len(), 0);
        p.level = 50;
        assert_eq!(fb.get_info(&p, now1).as_array().unwrap().len(), 3);

        let (gold_before, arena_before) = (p.gold, p.arena_coin);
        let (rec1, pushes1) = fb.recover(&mut p, 1, 1, now1).unwrap();
        assert_eq!((rec1.as_str(), p.gold, p.arena_coin, p.bag.count_by_tid(15005)), (Some("ok"), gold_before - 20, arena_before + 700, 70));
        assert!(pushes1.iter().any(|pk| pk.callback_name == push::BAG_UPDATE) && pushes1.iter().any(|pk| pk.callback_name == push::USER_UPDATE));

        let (copper_before, exec_before) = (p.copper, p.execution);
        assert_eq!(fb.recover_all(&mut p, 2, &[4, 5], now1).unwrap().0.as_str(), Some("ok"));
        assert_eq!((p.execution, p.copper, p.bag.count_by_tid(15005), fb.get_info(&p, now1).as_array().unwrap().len()), (exec_before + 48, copper_before - 200_000 + 40_000, 102, 0));

        let mut fb2 = FindBackEngine::default();
        fb2.import_player_state(p.uid, &fb.export_player_state(p.uid).unwrap());
        assert_eq!((fb2.get_info(&p, now1).as_array().unwrap().len(), fb2.get_info(&p, now1 + 86_400).as_array().unwrap().len()), (0, 3));
    }

    #[test]
    fn test_copy_sweep_honors_strongh_daily_limit_99_for_100101() {
        let mut p = make_lv_player(9011, "SweepLimit", 1, 50);
        p.vip = 5;
        p.execution = 5_000;
        let (mut engine, now) = (CopyCampaignEngine::new(), 1_700_000_000u64);
        assert_eq!(engine.pass_stage(&mut p, 1001, 100_101, now).unwrap().0.get("battle_result").and_then(DtoValue::as_u32), Some(1));
        assert_eq!(engine.sweep_stage_ext(&mut p, 1001, 100_101, 98, now + 1, false).unwrap().0.as_array().map(<[_]>::len), Some(98));
        assert_eq!(engine.sweep_stage_ext(&mut p, 1001, 100_101, 1, now + 2, false).unwrap_err(), "attack_limit_reached");
    }

    #[test]
    fn test_build_other_formation_dto_uses_one_based_slots_and_omits_zero() {
        let mut target = PlayerState::new(9012, "OtherFormation", 1);
        target.level = 42;
        target.roster.formation = [10_000_001, 0, 0, 0, 0, 0];

        let mut arena = ArenaEngine::new();
        arena.sync_player_snapshot(&target);
        let dto = arena.build_other_formation_dto(9012, false).expect("registered snapshot player");
        let pos = dto.get("position").and_then(DtoValue::as_map).unwrap();
        assert_eq!(pos.get("1").and_then(DtoValue::as_u64), Some(10_000_001));
        for k in ["0", "2", "3", "4", "5", "6"] { assert!(pos.get(k).is_none()); }
        for k in ["soulStone", "soulJade", "topanimal", "bagInfo", "arrHero", "squad"] { assert!(dto.get(k).is_some()); }

        for guard_uid in 1..=15u64 {
            let g_dto = arena.build_other_formation_dto(guard_uid, false).expect("ArenaGuard_1..15");
            let g_pos = g_dto.get("position").and_then(DtoValue::as_map).unwrap();
            assert_eq!(g_pos.len(), 1);
            assert!(g_pos.get("1").and_then(DtoValue::as_u64).unwrap_or(0) > 0);
            assert!(g_dto.get("bagInfo").is_some() && g_dto.get("arrHero").is_some() && g_dto.get("squad").is_some());
            let tm_dto = arena.build_other_formation_dto(guard_uid, true).expect("TM ArenaGuard");
            assert!(tm_dto.get("topanimal").is_none());
        }
        assert!(arena.build_other_formation_dto(0, false).is_none());
        assert!(arena.build_other_formation_dto(999_999, false).is_none());
    }

    #[test]
    fn test_super_map_engine_march_battle_and_wal_roundtrip() {
        let mut p = make_lv_player(9014, "SuperMapHero", 1, 65);
        p.guild_id = 77_001;
        p.vip = 4;
        p.gold = 5_000;
        let mut all_players = BTreeMap::from([(p.uid, p.clone())]);
        let (mut copy_eng, mut sm, now) = (CopyCampaignEngine::new(), SuperMapEngine::default(), 1_700_000_000u64);

        let enter = sm.user_enter(&p, &all_players, now);
        assert!(enter.0.get("err").and_then(DtoValue::as_u32) == Some(0) && !enter.1.is_empty());
        assert_eq!(sm.march(p.uid, 100_601, now + 1).0.get("TargetBuildId").and_then(DtoValue::as_u32), Some(100_601));
        assert_eq!(sm.challenge(&mut p, 9014, &mut copy_eng, now + 2).0.get("err").and_then(DtoValue::as_u32), Some(0));

        let mut sm2 = SuperMapEngine::default();
        sm2.import_player_state(p.uid, &sm.export_player_state(p.uid).unwrap());
        all_players.insert(p.uid, p.clone());
        assert!(sm2.get_guild_battle_log(&p, &all_players).get("ret").and_then(|r| r.get("UserBattleLogList")).and_then(DtoValue::as_array).is_some_and(|a| !a.is_empty()));
    }

    #[test]
    fn test_hero_book_32_htid_filter_and_wal() {
        let mut p = PlayerState::new(9020, "BookHero", 1);
        p.roster.recruit_hero(101, 10, TS);
        p.roster.recruit_hero(1101, 10, TS);

        let mut hb = HeroBookEngine::new();
        for bad in [1, 2, 1101] { assert_eq!(hb.activate(&mut p, bad, TS), Err("invalid_htid")); }
        assert_eq!(hb.activate(&mut p, 402, TS), Err("unlock_condition_not_met"));

        let info0 = hb.get_info(&p);
        let map0 = info0.as_map().unwrap();
        assert!(!map0.contains_key("1") && !map0.contains_key("1101") && map0.len() == 32);
        assert_eq!((map0.get("101").and_then(DtoValue::as_u32), map0.get("402").and_then(DtoValue::as_u32)), (Some(1), Some(0)));

        let hero_count_before = p.roster.heroes.len();
        let (ret_101, pushes_101) = hb.activate(&mut p, 101, TS).unwrap();
        assert!(ret_101 == DtoValue::from("ok") && pushes_101.is_empty() && p.roster.heroes.len() == hero_count_before);

        p.level = 10;
        assert_eq!(hb.get_info(&p).as_map().and_then(|m| m.get("402")).and_then(DtoValue::as_u32), Some(1));
        let notify = hb.collect_newly_unlockable_push(&p, TS).unwrap();
        assert_eq!((notify.callback_name.as_str(), notify.ret.as_map().and_then(|m| m.get("402")).and_then(DtoValue::as_u32)), ("re.tmHeroBook.notify", Some(1)));

        let (ret_402, pushes_402) = hb.activate(&mut p, 402, TS).unwrap();
        assert!(ret_402 == DtoValue::from("ok") && pushes_402.len() == 1 && pushes_402[0].callback_name == "re.hero.new");
        assert!(p.roster.heroes.values().any(|h| h.htid == 402));
        assert_eq!(hb.get_info(&p).as_map().and_then(|m| m.get("402")).and_then(DtoValue::as_u32), Some(2));

        let mut hb2 = HeroBookEngine::new();
        hb2.import_player_state(p.uid, &hb.export_player_state(p.uid).unwrap());
        for k in ["101", "402"] {
            assert_eq!(hb2.get_info(&p).as_map().and_then(|m| m.get(k)).and_then(DtoValue::as_u32), Some(2));
        }
    }

    #[test]
    fn test_copy_campaign_main_vs_tm_isolation_and_wal_roundtrip() {
        let mut p = make_geared_lv_player(9021, "IsoHero", 1, 80);
        p.execution = 2_000;
        let mut copy = CopyCampaignEngine::new();
        assert!(copy.attack_stage(&p, 1001, 100101, false).is_ok() && copy.pass_stage(&mut p, 1001, 100101, TS).is_ok());
        assert!(copy.sweep_stage_ext(&mut p, 1001, 100101, 98, TS, false).is_ok());
        assert_eq!(copy.sweep_stage_ext(&mut p, 1001, 100101, 1, TS, false).unwrap_err(), "attack_limit_reached");

        assert_eq!((copy.player_copy_star_summary(p.uid, false).0, copy.player_copy_star_summary(p.uid, true), copy.max_tm_copy_stage_id(p.uid)), (3, (0, 0, 0), 0));
        assert_eq!(copy.get_chapter_ext(p.uid, 1001, true).get("score").and_then(DtoValue::as_u32), Some(0));

        assert!(copy.attack_tm_stage(&p, 1001, 100101).is_ok() && copy.pass_tm_stage(&mut p, 1001, 100101, TS).is_ok());
        assert_eq!((copy.player_copy_star_summary(p.uid, true).0, copy.max_tm_copy_stage_id(p.uid)), (3, 100101));

        let exported = copy.export_player_progress(p.uid);
        assert!(exported.get("1").is_some() && exported.get("tm").and_then(|t| t.get("1")).is_some());

        let mut copy2 = CopyCampaignEngine::new();
        copy2.import_player_progress(p.uid, &exported);
        assert_eq!((copy2.player_copy_star_summary(p.uid, false).0, copy2.player_copy_star_summary(p.uid, true).0, copy2.max_tm_copy_stage_id(p.uid)), (3, 3, 100101));
        for (is_tm, exp) in [(false, 99u32), (true, 1)] {
            assert_eq!(copy2.get_chapter_ext(p.uid, 1001, is_tm).get("va_copy_info").and_then(|v| v.get("100101")).and_then(|s| s.get("pass")).and_then(DtoValue::as_u32), Some(exp));
        }
    }

    #[test]
    fn test_cross_guild_lifecycle_and_wal_roundtrip() {
        let mut p1 = PlayerState::new(9030, "GuildBoss", 1);
        p1.copper = 600_000_000;
        let p2 = PlayerState::new(9031, "Applicant", 2);
        let mut all_players = BTreeMap::from([(p1.uid, p1.clone()), (p2.uid, p2.clone())]);

        let mut cg = CrossGuildEngine::new();
        assert_eq!(cg.get_guild_list(p2.uid, 0, 10, None, &all_players).get("count").and_then(DtoValue::as_u32), Some(1));
        assert_eq!(cg.apply_guild(&p2, 10_001, TS), DtoValue::from("ok"));
        assert_eq!(cg.cancel_apply(p2.uid, 10_001), DtoValue::from("ok"));

        let (cr, _) = cg.create_guild(&mut p1, "LongHổ", TS).unwrap();
        assert_eq!((cr.get("ret").and_then(DtoValue::as_str), p1.copper), (Some("ok"), 100_000_000));
        let gid = p1.cross_guild_id;
        assert!(gid > 10_001);

        all_players.insert(p1.uid, p1.clone());
        assert_eq!(cg.apply_guild(&p2, gid, TS), DtoValue::from("ok"));
        assert_eq!(cg.get_guild_apply_list(p1.uid, 0, 10).get("count").and_then(DtoValue::as_u32), Some(1));
        assert_eq!(cg.agree_apply(p1.uid, 1, &mut all_players, TS + 1).0, DtoValue::from("ok"));

        assert_eq!(cg.sign(&mut p1, TS + 2).unwrap().0, DtoValue::from("ok"));
        assert_eq!(cg.sign(&mut p1, TS + 2).unwrap().0, DtoValue::from("signed"));
        assert_eq!(cg.modify_post(p1.uid, "Notice!"), DtoValue::from("ok"));
        assert_eq!(cg.modify_slogan(p1.uid, "Slogan!"), DtoValue::from("ok"));
        assert_eq!(cg.modify_qq(p1.uid, "123456"), DtoValue::from("ok"));
        assert_eq!(cg.modify_icon(p1.uid, 2), DtoValue::from("ok"));

        let mut cg2 = CrossGuildEngine::new();
        cg2.import_player_state(p1.uid, &cg.export_player_state(p1.uid).unwrap());
        cg2.import_player_state(p2.uid, &cg.export_player_state(p2.uid).unwrap());
        let ginfo = cg2.get_guild_info(p1.uid, &all_players, TS + 2);
        assert_eq!((ginfo.get("guild_name").and_then(DtoValue::as_str), ginfo.get("member_num").and_then(DtoValue::as_u32), ginfo.get("qq").and_then(DtoValue::as_str)), (Some("LongHổ"), Some(2), Some("123456")));

        let mut p2_mut = all_players[&p2.uid].clone();
        assert_eq!(cg2.quit_guild(&mut p2_mut, &mut all_players, TS + 3), DtoValue::from("ok"));
        assert_eq!(cg2.dismiss(p1.uid, &mut all_players, TS + 4), DtoValue::from("ok"));
        assert_eq!(cg2.get_guild_info(p1.uid, &all_players, TS + 4), DtoValue::from("not_In_Guild"));
    }

    #[test]
    fn test_build_other_formation_dto_uses_property_key_names() {
        let dto = ArenaEngine::new().build_other_formation_dto(1, false).expect("ArenaGuard_1");
        let all_heros = dto.get("allHeros").and_then(DtoValue::as_map).unwrap();
        assert!(!all_heros.is_empty());
        for hero_val in all_heros.values() {
            let attr = hero_val.get("heroAttr").and_then(DtoValue::as_map).unwrap();
            for k in ["hpBase", "meleeDefBase", "magicDefBase", "generalAtkBase"] { assert!(attr.get(k).and_then(DtoValue::as_u64).is_some()); }
            for legacy in ["1", "4", "5", "9"] { assert!(attr.get(legacy).is_none()); }
        }
    }

    #[test]
    fn test_cross_guild_world_state_and_stale_member_seq_guard() {
        let mut p1 = PlayerState::new(9201, "Leader", 1);
        p1.copper = 600_000_000;
        p1.server_id = "game2900162".into();
        let (p2, p3) = (PlayerState::new(9202, "Member", 2), PlayerState::new(9203, "Applicant", 1));
        let mut all_players = BTreeMap::from([(p1.uid, p1.clone()), (p2.uid, p2.clone()), (p3.uid, p3.clone())]);

        let mut cg = CrossGuildEngine::new();
        cg.create_guild(&mut p1, "InitG", TS).unwrap();
        let gid = p1.cross_guild_id;
        assert_eq!(cg.apply_guild(&p2, gid, TS), DtoValue::from("ok"));
        assert_eq!(cg.agree_apply(p1.uid, 1, &mut all_players, TS + 1).0, DtoValue::from("ok"));
        let stale_p2 = cg.export_player_state(p2.uid).unwrap();

        assert_eq!(cg.modify_post(p1.uid, "UpdatedPost"), DtoValue::from("ok"));
        assert_eq!(cg.modify_slogan(p1.uid, "UpdatedSlog"), DtoValue::from("ok"));
        assert_eq!(cg.modify_icon(p1.uid, 5), DtoValue::from("ok"));
        assert_eq!(cg.modify_name(&mut p1, "NewG", "000000", TS + 2).0, DtoValue::from("ok"));
        assert_eq!(cg.tech_level_up(p1.uid, 1).get("level").and_then(DtoValue::as_u32), Some(1));
        assert_eq!(cg.apply_guild(&p3, gid, TS + 3), DtoValue::from("ok"));

        let mut cg_seq = CrossGuildEngine::new();
        cg_seq.import_player_state(p1.uid, &cg.export_player_state(p1.uid).unwrap());
        cg_seq.import_player_state(p2.uid, &stale_p2);
        let info_seq = cg_seq.get_guild_info(p2.uid, &all_players, TS + 4);
        assert_eq!((info_seq.get("guild_name").and_then(DtoValue::as_str), info_seq.get("post").and_then(DtoValue::as_str), info_seq.get("guild_icon").and_then(DtoValue::as_u32)), (Some("NewG"), Some("UpdatedPost"), Some(5)));
        assert_eq!(cg_seq.get_tech_info(p1.uid).get("1").and_then(|v| v.get("level")).and_then(DtoValue::as_u32), Some(1));

        let mut cg_world = CrossGuildEngine::new();
        cg_world.import_world_state(&cg.export_world_state());
        assert_eq!(cg_world.get_guild_apply_list(p1.uid, 0, 10).get("count").and_then(DtoValue::as_u32), Some(1));
        assert!(cg_world.get_dynamic_list(p1.uid).as_array().is_some_and(|a| !a.is_empty()));
        assert_eq!(cg_world.get_tech_info(p1.uid).get("1").and_then(|v| v.get("level")).and_then(DtoValue::as_u32), Some(1));
        assert_eq!(cg_world.dismiss(p1.uid, &mut all_players, TS + 5), DtoValue::from("ok"));

        let mut cg_after = CrossGuildEngine::new();
        cg_after.import_world_state(&cg_world.export_world_state());
        assert_eq!(cg_after.get_guild_info(p2.uid, &all_players, TS + 6), DtoValue::from("not_In_Guild"));
    }

    #[test]
    fn test_copy_progression_gates_reject_locked_stages_and_chapters() {
        let mut p = make_geared_lv_player(9201, "GateHero", 1, 50);
        p.execution = 500;
        let mut copy = CopyCampaignEngine::new();
        assert_eq!(copy.attack_stage(&p, 1001, 100102, false).unwrap_err(), "stage_locked");
        assert_eq!(copy.pass_stage(&mut p, 1001, 100102, TS).unwrap_err(), "stage_locked");
        assert_eq!(copy.attack_stage(&p, 1002, 100201, false).unwrap_err(), "chapter_locked");
        assert_eq!(copy.pass_stage(&mut p, 1002, 100201, TS).unwrap_err(), "chapter_locked");
        let _ = copy.get_chapter(p.uid, 1002);
        assert_eq!(copy.attack_stage(&p, 1002, 100201, false).unwrap_err(), "chapter_locked");

        for st in [100101, 100102, 100103, 100105, 100106] {
            assert!(copy.attack_stage(&p, 1001, st, false).is_ok() && copy.pass_stage(&mut p, 1001, st, TS).is_ok());
        }
        assert!(copy.attack_stage(&p, 1002, 100201, false).is_ok() && copy.pass_stage(&mut p, 1002, 100201, TS).is_ok());
    }

    #[test]
    fn test_copy_sweep_triggers_level_up_matching_copy_pass() {
        let curve = gserver_data::exp_curve_by_id(1).unwrap();
        let base_exp_11 = curve.total_exp_for_level(11);
        let mut p = PlayerState::new(9202, "SweepHero", 1);
        p.level = 11;
        p.exp = base_exp_11;
        p.execution = 300;
        let main_hid = p.roster.formation[0];
        {
            let mh = p.roster.heroes.get_mut(&main_hid).unwrap();
            mh.level = 11;
            mh.exp = base_exp_11;
            mh.recalculate_stats();
        }
        let ff_before = p.fight_force();

        let mut copy = CopyCampaignEngine::new();
        assert!(copy.attack_stage(&p, 1001, 100101, false).is_ok() && copy.pass_stage(&mut p, 1001, 100101, TS).is_ok());
        let exp_after_one = base_exp_11 + 660;
        let lv_after_one = curve.level_from_total_exp(exp_after_one, 11).min(200);
        assert_eq!((p.level, p.exp, p.roster.heroes[&main_hid].exp), (lv_after_one, exp_after_one, exp_after_one));

        let (mut p_pass, mut copy_pass) = (p.clone(), CopyCampaignEngine::new());
        assert!(copy_pass.attack_stage(&p_pass, 1001, 100101, false).is_ok() && copy_pass.pass_stage(&mut p_pass, 1001, 100101, TS).is_ok());
        p_pass.level = p.level;
        p_pass.exp = p.exp;
        p_pass.execution = p.execution;
        {
            let mh = p_pass.roster.heroes.get_mut(&main_hid).unwrap();
            mh.level = p.roster.heroes[&main_hid].level;
            mh.exp = p.roster.heroes[&main_hid].exp;
            mh.recalculate_stats();
        }
        for i in 0..10 {
            assert!(copy_pass.attack_stage(&p_pass, 1001, 100101, false).is_ok() && copy_pass.pass_stage(&mut p_pass, 1001, 100101, TS + 1 + i).is_ok());
        }

        let (sweep_ret, pushes) = copy.sweep_stage_ext(&mut p, 1001, 100101, 10, TS + 1, false).unwrap();
        assert_eq!(sweep_ret.as_array().unwrap().len(), 10);
        let expected_exp = p_pass.exp;
        let expected_lv = curve.level_from_total_exp(expected_exp, lv_after_one).min(200);
        assert!(p.level > 11 && p.fight_force() > ff_before);
        assert_eq!((p.level, p.exp, p_pass.level, p.roster.heroes[&main_hid].level, p.roster.heroes[&main_hid].exp), (expected_lv, expected_exp, expected_lv, expected_lv, expected_exp));

        let user_push = pushes.iter().find(|pk| pk.callback_name == "user.updateUser").unwrap();
        assert_eq!((user_push.ret.get("level").and_then(DtoValue::as_u32), user_push.ret.get("exp").and_then(DtoValue::as_u64)), (Some(expected_lv), Some(expected_exp)));
        assert!(user_push.ret.get("fight_force").and_then(DtoValue::as_u64).unwrap() > ff_before);
    }

    #[test]
    fn cb1_copy_pass_tm_pass_and_ecopy_pass_reject_stale_pending_when_exec_or_daily_cap_exhausted() {
        let mut p = make_geared_lv_player(9301, "Cb1Hero", 1, 50);
        p.execution = 6;
        let mut copy = CopyCampaignEngine::new();
        assert!(copy.attack_stage(&p, 1001, 100101, false).is_ok());
        p.execution = 0;
        assert_eq!(copy.pass_stage(&mut p, 1001, 100101, TS).unwrap_err(), "not_enough_execution");
        p.execution = CopyCampaignEngine::exec_cost_for_stage(1001, 100101, false);
        assert!(copy.pass_stage(&mut p, 1001, 100101, TS + 1).is_ok() && p.execution == 0);

        p.execution = 200;
        let cap_100102 = CopyCampaignEngine::max_daily_attacks_for_stage(1001, 100102, false);
        assert!(cap_100102 >= 2 && copy.attack_stage(&p, 1001, 100102, false).is_ok() && copy.pass_stage(&mut p, 1001, 100102, TS + 2).is_ok());
        if cap_100102 > 2 { assert!(copy.sweep_stage(&mut p, 1001, 100102, cap_100102 - 2, TS + 3).is_ok()); }
        assert!(copy.attack_stage(&p, 1001, 100102, false).is_ok() && copy.sweep_stage(&mut p, 1001, 100102, 1, TS + 4).is_ok());
        assert_eq!(copy.pass_stage(&mut p, 1001, 100102, TS + 5).unwrap_err(), "attack_limit_reached");
        assert_eq!(copy.get_chapter(p.uid, 1001).get("va_copy_info").and_then(|m| m.get("100102")).and_then(|s| s.get("pass")).and_then(DtoValue::as_u32), Some(cap_100102));

        p.execution = 6;
        assert!(copy.attack_tm_stage(&p, 1001, 100101).is_ok());
        p.execution = 0;
        assert_eq!(copy.pass_tm_stage(&mut p, 1001, 100101, TS + 6).unwrap_err(), "not_enough_execution");
        p.execution = 2_000;
        assert!(copy.pass_tm_stage(&mut p, 1001, 100101, TS + 7).is_ok());
        let tm_cap = CopyCampaignEngine::max_daily_attacks_for_stage(1001, 100101, true);
        if tm_cap > 2 { assert!(copy.sweep_stage_ext(&mut p, 1001, 100101, tm_cap - 2, TS + 8, true).is_ok()); }
        assert!(copy.attack_tm_stage(&p, 1001, 100101).is_ok() && copy.sweep_stage_ext(&mut p, 1001, 100101, 1, TS + 9, true).is_ok());
        assert_eq!(copy.pass_tm_stage(&mut p, 1001, 100101, TS + 10).unwrap_err(), "attack_limit_reached");

        p.execution = 12;
        assert!(EliteCopyEngine::attack(&mut copy, &p, 2001, 200101).is_ok());
        p.execution = 5;
        assert_eq!(EliteCopyEngine::pass(&mut copy, &mut p, 2001, 200101, TS + 11).unwrap_err(), "not_enough_execution");
        p.execution = 200;
        assert!(EliteCopyEngine::pass(&mut copy, &mut p, 2001, 200101, TS + 12).is_ok());
        let elite_cap = CopyCampaignEngine::max_daily_attacks_for_stage(2001, 200101, false);
        if elite_cap > 2 { assert!(EliteCopyEngine::sweep(&mut copy, &mut p, 2001, 200101, elite_cap - 2, TS + 13).is_ok()); }
        assert!(EliteCopyEngine::attack(&mut copy, &p, 2001, 200101).is_ok() && EliteCopyEngine::sweep(&mut copy, &mut p, 2001, 200101, 1, TS + 14).is_ok());
        assert_eq!(EliteCopyEngine::pass(&mut copy, &mut p, 2001, 200101, TS + 15).unwrap_err(), "attack_limit_reached");
    }

    #[test]
    fn cb2_buy_attack_times_engines_reject_u32_max_overflow_without_wrap() {
        let mut p = PlayerState::new(9302, "OverflowTester", 1);
        p.gold = i64::MAX / 2;

        let mut daily = DailyCopyEngine::default();
        daily.buy_atk_num(&mut p, 1, 1, TS).unwrap();
        assert_eq!(daily.buy_atk_num(&mut p, 1, u32::MAX, TS).unwrap_err(), "buy_limit_reached");

        let mut babel = BabelTowerEngine::default();
        babel.buy_atk_num(&mut p, 1, TS).unwrap();
        assert_eq!(babel.buy_atk_num(&mut p, u32::MAX, TS).unwrap_err(), "buy_limit_reached");

        let mut dota = DotaTowerEngine::default();
        for mode in [0u32, 1, 2] {
            dota.buy_atk_num(&mut p, mode, 1, TS).unwrap();
            assert_eq!(dota.buy_atk_num(&mut p, mode, u32::MAX, TS).unwrap_err(), "buy_limit_reached");
        }

        let mut awake = AwakeCopyEngine::default();
        awake.buy_num(&mut p, 1, TS).unwrap();
        assert_eq!(awake.buy_num(&mut p, u32::MAX, TS).unwrap_err(), "buy_limit_reached");

        let mut rebel = WorldBossAndRebelEngine::new();
        rebel.buy_rebel_atk_num(&mut p, 1, TS).unwrap();
        assert_eq!(rebel.buy_rebel_atk_num(&mut p, u32::MAX, TS).unwrap_err(), "buy_limit_reached");

        let mut devil = DevilCopyEngine::default();
        devil.buy_attack_times(&mut p, 1, TS).unwrap();
        assert_eq!(devil.buy_attack_times(&mut p, u32::MAX, TS).unwrap_err(), "buy_limit_reached");

        let mut soaring = SoaringCopyEngine::default();
        soaring.buy_attack_times(&mut p, 1, TS).unwrap();
        assert_eq!(soaring.buy_attack_times(&mut p, u32::MAX, TS).unwrap_err(), "buy_limit_reached");

        let mut arena = ArenaEngine::new();
        arena.buy_atk_num(&mut p, 1, TS).unwrap();
        assert_eq!(arena.buy_atk_num(&mut p, u32::MAX, TS).unwrap_err(), "buy_limit_reached");
    }

    #[test]
    fn cb3_arena_challenge_and_sweep_enforce_daily_limit_until_bought() {
        let mut p = make_geared_lv_player(9303, "ArenaCapTester", 201, 50);
        p.gold = 1_000;
        let (mut copy, mut arena) = (CopyCampaignEngine::new(), ArenaEngine::new());

        let mut my_pos = arena.enter_arena(&p).get("position").and_then(DtoValue::as_u32).unwrap();
        for _ in 0..18 {
            let target = if my_pos == 1 { 2 } else { my_pos - 1 };
            my_pos = arena.challenge(&mut p, target, &mut copy, TS).unwrap().0.get("position").and_then(DtoValue::as_u32).unwrap_or(my_pos);
        }
        let sweep_target = if my_pos == 1 { 2 } else { my_pos - 1 };
        assert_eq!(arena.sweep(&mut p, sweep_target, 3, TS).unwrap_err(), "attack_limit_reached");
        assert!(arena.sweep(&mut p, sweep_target, 2, TS).is_ok());
        assert_eq!(arena.challenge(&mut p, sweep_target, &mut copy, TS).unwrap_err(), "attack_limit_reached");
        assert_eq!(arena.sweep(&mut p, sweep_target, 1, TS).unwrap_err(), "attack_limit_reached");

        assert_eq!(arena.buy_atk_num(&mut p, 1, TS).unwrap().0.get("buy_num").and_then(DtoValue::as_u32), Some(1));
        for _ in 0..5 {
            let target = if my_pos == 1 { 2 } else { my_pos - 1 };
            my_pos = arena.challenge(&mut p, target, &mut copy, TS).unwrap().0.get("position").and_then(DtoValue::as_u32).unwrap_or(my_pos);
        }
        assert_eq!(arena.challenge(&mut p, if my_pos == 1 { 2 } else { my_pos - 1 }, &mut copy, TS).unwrap_err(), "attack_limit_reached");

        let mut devil = DevilCopyEngine::default();
        assert!(devil.attack(&p, 1, &mut copy).is_ok() && devil.pass(&mut p, 1, &mut copy, TS).is_ok());
        assert_eq!(devil.pass(&mut p, 1, &mut copy, TS).unwrap_err(), "stage_already_cleared");
        let mut soaring = SoaringCopyEngine::default();
        assert!(soaring.attack(&p, 1, &mut copy).is_ok() && soaring.pass(&mut p, 1, &mut copy, TS).is_ok());
        assert_eq!(soaring.pass(&mut p, 1, &mut copy, TS).unwrap_err(), "stage_already_cleared");
    }

    #[test]
    fn rem2_reset_atk_num_and_copy_box_reject_invalid_stage_before_gold_and_rem1_atomicity() {
        let mut copy = CopyCampaignEngine::default();
        let mut p = PlayerState::new(777, "CopyTester", 1);
        p.gold = 50_000;
        p.vip = 10;

        for (cid, sid, is_tm) in [(0, 0, false), (1001, 0, false), (1001, 999_999, true)] {
            assert_eq!(copy.reset_attack_count_ext(&mut p, cid, sid, TS, is_tm).unwrap_err(), "invalid_copy_stage");
            assert_eq!(p.gold, 50_000);
        }
        assert_eq!(EliteCopyEngine::reset(&mut copy, &mut p, 2001, 0, TS).unwrap_err(), "invalid_copy_stage");
        assert_eq!(p.gold, 50_000);
        assert_eq!(copy.fetch_chapter_prize_ext(&mut p, 0, 1, TS, false).unwrap_err(), "invalid_copy_stage");
        assert_eq!(copy.fetch_stage_box_reward_ext(&mut p, 1001, 0, TS, false).unwrap_err(), "invalid_copy_stage");
        assert_eq!(copy.battle_fail_ext(p.uid, 1001, 0, false).unwrap_err(), "invalid_copy_stage");

        assert!(p.bag.add_item(19_178, 5, TS).is_ok());
        for cat in BagCategory::ALL { p.bag.grid_max.insert(cat, u32::from(cat == BagCategory::Item)); }
        let (gold_before, key_before) = (p.gold, p.bag.count_by_tid(19_178));

        let mut tm_box = TmTreasureBoxEngine::default();
        assert_eq!(tm_box.open_box(&mut p, 1, Some(1), TS).unwrap_err(), "bag_full");
        assert_eq!((p.gold, p.bag.count_by_tid(19_178), tm_box.boxes.get(&p.uid).map_or(0, |v| v[0].1)), (gold_before, key_before, 0));

        let mut sign = SignAndOnlineService::default();
        assert!(sign.sign_today(&mut p, TS).is_ok());
        let gold_after_sign = p.gold;
        assert_eq!(sign.gain_acc_sign_reward(&mut p, 1, TS).unwrap_err(), "bag_full");
        assert!(sign.acc_sign_claimed.get(&p.uid).is_none_or(|s| s.is_empty()) && p.gold == gold_after_sign);

        assert_eq!(sign.super_checkin_fetch_reward(&mut p, TS).unwrap_err(), "bag_full");
        assert_eq!((sign.super_checkin_acc.get(&p.uid).copied().unwrap_or(0), p.gold), (0, gold_after_sign));
    }

    #[test]
    fn rem5_daily_copy_pass_and_sweep_are_atomic_on_bag_full() {
        let (mut copy, mut daily) = (CopyCampaignEngine::default(), DailyCopyEngine::default());
        let mut p = make_geared_lv_player(888, "DailyCopyAtomicTester", 1, 50);
        p.gold = 50_000;
        p.bag.grid_max.insert(BagCategory::Treasure, 200);
        assert!(p.bag.add_item(181_002, 200, TS).is_ok() && p.bag.is_category_full(BagCategory::Treasure));

        assert!(daily.attack(&p, 3, 301, &mut copy).is_ok() && daily.pending.contains_key(&p.uid));
        let info_before = daily.get_info(p.uid, Some(3));
        assert_eq!((info_before.get("last_num").and_then(DtoValue::as_u32), info_before.get("pass").and_then(DtoValue::as_array).map(<[_]>::len)), (Some(2), Some(0)));

        assert_eq!(daily.pass(&mut p, 3, 301, TS).unwrap_err(), "bag_full");
        assert!(daily.pending.contains_key(&p.uid));
        let info_fail = daily.get_info(p.uid, Some(3));
        assert_eq!((info_fail.get("last_num").and_then(DtoValue::as_u32), info_fail.get("pass").and_then(DtoValue::as_array).map(<[_]>::len)), (Some(2), Some(0)));

        let (t_start, t_end) = BagCategory::Treasure.gid_range();
        let freed_gid = *p.bag.slots.range(t_start..=t_end).next().unwrap().0;
        p.bag.slots.remove(&freed_gid);
        assert_eq!(daily.pass(&mut p, 3, 301, TS).unwrap().0.get("last_num").and_then(DtoValue::as_u32), Some(2));
        assert!(!daily.pending.contains_key(&p.uid));

        assert!(daily.attack(&p, 3, 301, &mut copy).is_ok());
        assert_eq!(daily.pass(&mut p, 3, 301, TS).unwrap_err(), "bag_full");
        assert!(daily.pending.contains_key(&p.uid));
        assert_eq!(daily.get_info(p.uid, Some(3)).get("last_num").and_then(DtoValue::as_u32), Some(2));

        assert_eq!(daily.sweep(&mut p, 3, 301, TS).unwrap_err(), "bag_full");
        assert_eq!(daily.get_info(p.uid, Some(3)).get("last_num").and_then(DtoValue::as_u32), Some(2));

        let freed_gid2 = *p.bag.slots.range(t_start..=t_end).next().unwrap().0;
        p.bag.slots.remove(&freed_gid2);
        assert_eq!(daily.sweep(&mut p, 3, 301, TS).unwrap().0.get("last_num").and_then(DtoValue::as_u32), Some(1));
    }

    #[test]
    fn rem5_all_battle_copy_siblings_are_atomic_on_bag_full() {
        let mut copy = CopyCampaignEngine::default();
        let mut p = make_geared_lv_player(889, "SiblingAtomicTester", 1, 60);
        p.gold = 50_000;
        p.online_accum_secs = 20_000;
        assert!(p.bag.add_item(19_186, 2, TS).is_ok());
        for cat in BagCategory::ALL { p.bag.grid_max.insert(cat, u32::from(cat == BagCategory::Item)); }

        assert_eq!(copy.fetch_fresher_reward(&mut p, TS).unwrap_err(), "bag_full");
        assert_eq!(copy.fresher_reward_index.get(&p.uid).copied().unwrap_or(0), 0);

        let mut dota = DotaTowerEngine::default();
        assert!(dota.attack(&p, 1, &mut copy).is_ok());
        assert_eq!(dota.pass(&mut p, 0, 1, true, TS).unwrap_err(), "bag_full");
        assert_eq!(dota.players[&p.uid].normal_layer, 0);
        assert!(dota.pending_battles.contains_key(&(p.uid, 0)));

        dota.players.entry(p.uid).or_default().normal_layer = 5;
        dota.players.entry(p.uid).or_default().normal_max_layer = 5;
        dota.players.entry(p.uid).or_default().is_open = 0;
        assert_eq!(dota.open_box_ext(&mut p, false, TS).unwrap_err(), "bag_full");
        assert_eq!(dota.players[&p.uid].is_open, 0);

        dota.players.entry(p.uid).or_default().normal_layer = 0;
        assert_eq!(dota.quick_sweep(&mut p, false, TS).unwrap_err(), "bag_full");
        assert_eq!(dota.players[&p.uid].normal_layer, 0);
        assert_eq!(dota.one_key_sweep_normal_tower(&mut p, true, TS).unwrap_err(), "bag_full");
        assert_eq!(dota.players[&p.uid].normal_layer, 0);

        let mut awake = AwakeCopyEngine::default();
        assert_eq!(awake.quick_battle(&mut p, 500_001, &mut copy, TS).unwrap_err(), "bag_full");
        assert!(awake.left_attack_num.get(&p.uid).copied().unwrap_or(3) == 3 && awake.passed.get(&p.uid).is_none_or(|s| s.is_empty()));

        let mut discover = DiscoverEngine::default();
        assert!(discover.patrol(p.uid, 1, TS).is_ok());
        assert_eq!(discover.receive_patrol_reward(&mut p, 1, TS).unwrap_err(), "bag_full");
        assert!(discover.patrolling_cities.contains_key(&(p.uid, 1)));

        let mut devil = DevilCopyEngine::default();
        assert!(devil.attack(&p, 1, &mut copy).is_ok());
        assert_eq!(devil.pass(&mut p, 1, &mut copy, TS).unwrap_err(), "bag_full");
        assert!(devil.states.get(&p.uid).is_none_or(|s| s.cleared_ids.is_empty()));

        let mut arena = ArenaEngine::default();
        assert_eq!(arena.tm_rec_rank_reward(&mut p, 0, TS).unwrap_err(), "bag_full");
        assert!(arena.tm_claimed_rank_days.get(&p.uid).is_none_or(|s| s.is_empty()));
        let empty_players = BTreeMap::new();
        arena.tm_atk_num.insert(p.uid, 2);
        assert_eq!(arena.tm_challenge_winner(&mut p, "pid_1", &empty_players, &mut copy, TS).unwrap_err(), "bag_full");
        assert_eq!((p.bag.count_by_tid(19_186), arena.tm_atk_num.get(&p.uid).copied(), arena.tm_defend_num.get(&p.uid).copied().unwrap_or(0)), (2, Some(2), 0));

        let mut tm_prog = TmProgressEngine::default();
        assert_eq!(tm_prog.receive_reward(&mut p, 100_110, 20, 301, TS).unwrap_err(), "bag_full");
        assert!(tm_prog.claimed.get(&p.uid).is_none_or(|s| s.is_empty()));

        let mut sign = SignAndOnlineService::default();
        assert_eq!(sign.fetch_online_reward(&mut p, 1, TS).unwrap_err(), "bag_full");
        assert!(sign.claimed_online_tiers.get(&p.uid).is_none_or(|s| s.is_empty()));

        let mut daily_task = DailyTaskEngine::default();
        daily_task.active_points.insert(p.uid, 100);
        assert_eq!(daily_task.receive_active_point(&mut p, 20, TS).unwrap_err(), "bag_full");
        assert!(daily_task.claimed_score_boxes.get(&p.uid).is_none_or(|s| s.is_empty()));

        let mut ach = AchievementEngine::default();
        assert_eq!(ach.receive_achievement_point_prize(&mut p, 999, TS).unwrap_err(), "bag_full");
        assert!(ach.claimed_boxes.get(&p.uid).is_none_or(|s| s.is_empty()));

        for cat in BagCategory::ALL { p.bag.grid_max.insert(cat, 300); }
        assert!(copy.fetch_fresher_reward(&mut p, TS).is_ok() && copy.fresher_reward_index.get(&p.uid).copied() == Some(1));
        assert!(discover.receive_patrol_reward(&mut p, 1, TS).is_ok() && !discover.patrolling_cities.contains_key(&(p.uid, 1)));
        assert!(arena.tm_challenge_winner(&mut p, "pid_1", &empty_players, &mut copy, TS).is_ok());
        assert_eq!((p.bag.count_by_tid(19_186), arena.tm_atk_num.get(&p.uid).copied()), (1, Some(3)));
        assert!(sign.fetch_online_reward(&mut p, 1, TS).is_ok() && daily_task.receive_active_point(&mut p, 20, TS).is_ok() && ach.receive_achievement_point_prize(&mut p, 1, TS).is_ok());
    }

    #[test]
    fn fixer2_combat_unit_gear_pdef_vs_mdef_gm_arena_and_events() {
        use crate::chat_gm::{execute_gm_command, parse_gm_command};
        use crate::engine::GameplayEngine;
        use crate::mail::MailAndRewardCenter;
        use crate::protocol::RpcRequest;
        use crate::town::TownRoomManager;

        let mut p = make_lv_player(88_001, "CombatFix2", 1, 200);
        let naked_ff = p.fight_force();
        let naked_unit = extract_player_combat_units(&p)[0].clone();
        assert_eq!(naked_ff, 14_880);
        assert_eq!(naked_unit.pdef, 214);

        p.roster.heroes.get_mut(&10_000_001).unwrap().equip_item(gserver_data::EquippedItemInput {
            subslot: 1,
            ..gserver_data::EquippedItemInput::new(169_101, 1, 0)
        });
        let geared_ff = p.fight_force();
        let geared_unit = extract_player_combat_units(&p)[0].clone();
        assert!(geared_ff - naked_ff > 4_000_000);
        assert_eq!(geared_unit.pdef, 800_214);
        assert_eq!(geared_unit.mdef, 214);

        let mut phy_hero = crate::player::HeroInstance::from_template(20_001, 201, 100);
        phy_hero.atk_type = 1;
        let phy_attacker = CombatUnit::from_hero(&phy_hero, 0);
        let mag_hero = crate::player::HeroInstance::from_template(20_002, 102, 100);
        let mag_attacker = CombatUnit::from_hero(&mag_hero, 0);
        assert_eq!(mag_attacker.atk_type, 2);

        let sim_phy = simulate_battle(1, true, std::slice::from_ref(&phy_attacker), std::slice::from_ref(&geared_unit), DtoValue::Null, DtoValue::Null, &[]);
        let sim_mag = simulate_battle(2, true, std::slice::from_ref(&mag_attacker), std::slice::from_ref(&geared_unit), DtoValue::Null, DtoValue::Null, &[]);
        let first_phy_dmg = sim_phy.steps.iter().find(|s| s.attacker_hid == 20_001).unwrap().damage;
        let first_mag_dmg = sim_mag.steps.iter().find(|s| s.attacker_hid == 20_002).unwrap().damage;
        assert!(first_mag_dmg > first_phy_dmg * 3, "Magical attacker targeting low mdef must deal far more than Physical attacker hitting 800k pdef ({first_mag_dmg} vs {first_phy_dmg})");

        let mut town = TownRoomManager::new();
        let mut mail_c = MailAndRewardCenter::new();
        let lv_res = execute_gm_command(parse_gm_command("/level 120").unwrap(), &mut p, &mut mail_c, &mut town, TS).unwrap();
        assert!(p.exp > 0 && p.roster.heroes[&10_000_001].exp == p.exp);
        assert!(lv_res.client_pushes.iter().any(|pk| pk.callback_name == push::HERO_NEW));
        assert!(lv_res.client_pushes.iter().any(|pk| pk.callback_name == push::SWITCH_NEW));
        execute_gm_command(parse_gm_command("/mail 10010 5").unwrap(), &mut p, &mut mail_c, &mut town, TS).unwrap();
        let mailbox = mail_c.get_mail_list(p.uid);
        let first_tmpl = mailbox.as_array().and_then(|a| a.first()).and_then(|m| m.get("template_id")).and_then(DtoValue::as_u32);
        assert_eq!(first_tmpl, Some(0));

        let deltas = p.bag.add_item(604_001, 1, TS).unwrap();
        let ga_dto = deltas[0].clone();
        if let crate::player::BagDelta::Upsert(it) = ga_dto {
            let va = it.to_dto().get("va_item_text").cloned().unwrap();
            assert_eq!(va.get("route").and_then(DtoValue::as_u32), Some(0));
            assert_eq!(va.get("origin_quality").and_then(DtoValue::as_u32), Some(6));
        }

        let mut arena = ArenaEngine::new();
        let enter = arena.enter_arena(&p);
        let my_pos = enter.get("position").and_then(DtoValue::as_u32).unwrap();
        let opps = enter.get("res").and_then(|r| r.get("opponents")).and_then(DtoValue::as_array).unwrap();
        assert!(opps.iter().all(|o| o.get("position").and_then(DtoValue::as_u32) != Some(my_pos)));

        let devil = DevilCopyEngine::default().get_info(p.uid);
        let p_extra = devil.get("va_copy").and_then(|v| v.get("1")).and_then(|e| e.get("va_player_extra")).unwrap();
        assert!(p_extra.get("uname").and_then(DtoValue::as_str).is_some());
        assert_eq!(p_extra.get("utid").and_then(DtoValue::as_u32), Some(1));
        assert_eq!(p_extra.get("server_id").and_then(DtoValue::as_u32), Some(10_001));

        let mut eng = GameplayEngine::new(42);
        eng.register_player(p);
        let g_apply = eng.dispatch(88_001, &RpcRequest::new("guild.getGuildApplyList", vec![], 1), TS);
        assert_eq!(g_apply.response.err, "ok");
        let bus = eng.dispatch(88_001, &RpcRequest::new("activityBusinessman.getInfo", vec![], 2), TS);
        assert!(bus.response.ret.get("schedule").is_some() && bus.response.ret.get("va_discount_info").is_some());
        for m_name in ["activityFamousRaffle.getInfo", "activityTopAnimalRecruit.getInfo"] {
            let rec = eng.dispatch(88_001, &RpcRequest::new(m_name, vec![], 3), TS);
            assert!(rec.response.ret.get("boxList").and_then(DtoValue::as_array).is_some_and(|a| !a.is_empty()));
            assert!(rec.response.ret.get("heroList").and_then(DtoValue::as_array).is_some_and(|a| !a.is_empty()));
        }
    }

    #[test]
    fn pillar_1_2_u64_monster_stats_dummy_filter_wire_fixes_and_unit_calculator() {
        // 1. Dummy 20_000_000 filtered out of stage & mode spawns
        assert!(is_dummy_monster_id(20_000_000));
        let filtered_team = build_authentic_mode_team2(&[(20_000_000, 0), (10_010_112, 2)], 90_001, 1, 10_010_112);
        assert_eq!(filtered_team.len(), 1);
        assert_eq!(filtered_team[0].htid, 10_010_112);

        // 2. u64 > u32::MAX monster (`10001010101` actMonsterNian.db) roundtrips via AMF3 Int64
        let nian = CombatUnit::monster(99_001, 10_001_010_101u64, 0, 30);
        assert_eq!(nian.htid, 10_001_010_101u64);
        assert_eq!((nian.max_hp, nian.gen_atk, nian.normal_skill_id, nian.rage_skill_id), (3_802, 422, 20_003_102, 20_003_101));
        let nian_dto = nian.to_unit_dto();
        assert_eq!(nian_dto.get("htid").and_then(DtoValue::as_i64), Some(10_001_010_101i64));

        let p = make_geared_lv_player(77_001, "NianSlayer", 1, 60);
        let t1 = extract_player_combat_units(&p);
        let sim_nian = simulate_battle(555_001, false, &t1, std::slice::from_ref(&nian), DtoValue::Null, DtoValue::Null, &[]);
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
        let m_atk = b_dto.get("meleeAtkBase").and_then(DtoValue::as_i64).unwrap();
        let mg_atk = b_dto.get("magicAtkBase").and_then(DtoValue::as_i64).unwrap();
        let g_atk = b_dto.get("generalAtkBase").and_then(DtoValue::as_i64).unwrap();
        assert_eq!((m_atk, mg_atk, g_atk), (0, 0, 36_456));
        // (2) `finalUndamage` present, `finalAvoid` absent
        assert!(b_dto.get("finalUndamage").is_some() && b_dto.get("finalAvoid").is_none());
        // (3) `hit` is pure `hit_bonus` (`8861`), NOT `+ 10000` (`18861`)
        assert_eq!(b_dto.get("hit").and_then(DtoValue::as_i64), Some(8_861));
        // (4) `47..50` emitted as `0`, folded into `newcomAtk*` / `newrageAtk*` (`138..141`)
        for zero_k in ["comAtkDamageAdd", "comAtkUndamageAdd", "rageAtkDamageAdd", "rageAtkUndamageAdd"] {
            assert_eq!(b_dto.get(zero_k).and_then(DtoValue::as_i64), Some(0));
        }
        assert_eq!(b_dto.get("newcomAtkDamageAdd").and_then(DtoValue::as_i64), Some(1_480));
        assert_eq!(b_dto.get("newrageAtkDamageAdd").and_then(DtoValue::as_i64), Some(300));
        for req_k in ["leadBase", "forceBase", "intellectBase", "parry", "dodge", "critResist", "parryResist", "parryUndamageRatio", "critDamageRatio", "finalDamageAdd", "finalUndamageAdd", "angryness_resis", "ignore_deduction_blood", "ImmuneIds"] {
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
        healer.rage_skill_id = 42_602;   // channel 5 buff
        healer.cur_rage = 0;
        let mut dummy_enemy = CombatUnit::monster(82_001, 10_010_112u64, 0, 1);
        dummy_enemy.max_hp = 50_000;
        dummy_enemy.cur_hp = 50_000;
        dummy_enemy.gen_atk = 1;
        dummy_enemy.atk = 1;
        dummy_enemy.dodge = 50_000; // high dodge tests miss path on wounded's physical swing!

        let sim_heal = simulate_battle(999_111, false, &[wounded, healer], &[dummy_enemy], DtoValue::Null, DtoValue::Null, &[]);
        let all_cure = sim_heal
            .fight_report_dto
            .get("statisticalDataInfo")
            .and_then(|s| s.get("team1"))
            .and_then(|t| t.get("allCure"))
            .and_then(DtoValue::as_i64)
            .unwrap_or(0);
        assert!(all_cure >= 900, "Channel 3 skill 42601 must heal wounded ally and record allCure > 0, got {all_cure}");
    }

    #[test]
    fn pillar_1_3_pvp_real_defenders_guard_scaling_and_sweep_rules() {
        let mut copy = CopyCampaignEngine::new();
        let mut attacker = make_lv_player(50_001, "Attacker50", 201, 80);
        let mut defender = make_lv_player(50_002, "Defender200", 1, 40);

        let mut arena = ArenaEngine::new();
        let pos_def = arena.enter_arena(&defender).get("position").and_then(DtoValue::as_u32).unwrap();
        let _pos_atk = arena.enter_arena(&attacker).get("position").and_then(DtoValue::as_u32).unwrap();

        // Against naked Lv.40 defender, Lv.80 Zhao Yun wins
        let (ch1, _, _) = arena.challenge(&mut attacker, pos_def, &mut copy, TS).unwrap();
        assert_eq!(ch1.get("result").and_then(DtoValue::as_u32), Some(1));

        // Now equip Defender with +800k PDEF / +4M FC weapon `169101` + 6-hero geared squad and re-sync!
        defender = make_geared_lv_player(50_002, "Defender200", 1, 200);
        let def_new_pos = arena.enter_arena(&defender).get("position").and_then(DtoValue::as_u32).unwrap();
        // Swap defender ahead or challenge defender directly -> Attacker MUST LOSE to real geared defender!
        let (ch2, _, _) = arena.challenge(&mut attacker, def_new_pos, &mut copy, TS + 1).unwrap();
        assert_eq!(ch2.get("result").and_then(DtoValue::as_u32), Some(0), "Naked Lv.80 attacker must lose to geared 4M+ FC real defender");

        // SuperMapEngine::challenge also extracts real geared defender
        let mut sm = SuperMapEngine::new();
        let players_map = BTreeMap::from([(attacker.uid, attacker.clone()), (defender.uid, defender.clone())]);
        sm.sync_players(&players_map);
        let (sm_ret, _) = sm.challenge(&mut attacker, defender.uid, &mut copy, TS + 2);
        assert_eq!(sm_ret.get("isWin").and_then(DtoValue::as_bool), Some(false));

        // Guard linear fight_force scaling: 100k FC guard has ~10x stats of 10k FC guard
        let g_10k = &build_scaled_guard_team(800_101, 310, 40, 10_000)[0];
        let g_100k = &build_scaled_guard_team(800_102, 310, 40, 100_000)[0];
        assert!(g_100k.max_hp >= g_10k.max_hp * 9 && g_100k.atk >= g_10k.atk * 9);

        // Arena sweep rank gate (`my_pos > 20` cannot sweep top 10) & `fight_force` loss outcome
        for extra_uid in 60_001..=60_006u64 {
            let p_ex = PlayerState::new(extra_uid, "Filler", 1);
            arena.enter_arena(&p_ex);
        }
        let mut rank23 = PlayerState::new(60_099, "Rank23", 1);
        let pos_23 = arena.enter_arena(&rank23).get("position").and_then(DtoValue::as_u32).unwrap();
        assert!(pos_23 > 20);
        assert_eq!(arena.sweep(&mut rank23, 1, 1, TS).unwrap_err(), "position_err");
        // Sweeping higher-ranked stronger opponent (`pos 15`, `fc = 4200 > 950`) yields `result = 0` and 0 wins
        let (sw_weak, _) = arena.sweep(&mut rank23, 15, 2, TS).unwrap();
        assert_eq!(sw_weak.get("res").and_then(|r| r.get("result")).and_then(DtoValue::as_u32), Some(0));
        assert_eq!(arena.enter_arena(&rank23).get("win_num").and_then(DtoValue::as_u32), Some(0));
    }

    #[test]
    fn pillar_1_3_pve_anti_bypass_gates_and_contract_quick_methods() {
        let mut copy = CopyCampaignEngine::new();
        let mut weak = make_lv_player(70_001, "WeakLv1", 1, 1);
        weak.execution = 500;
        weak.gold = 10_000;
        let mut strong = make_geared_lv_player(70_002, "StrongGeared", 1, 150);
        strong.execution = 500;
        strong.gold = 10_000;

        // 1. DotaTowerEngine: `is_tm` monster isolation, sequential progression, pending win check, openBox guard, Elite/Purgatory sweep caps, oneKeySweep FC gate
        let mut dota = DotaTowerEngine::default();
        assert_eq!(dota.pass(&mut strong, 0, 1, true, TS).unwrap_err(), "no_pending_battle");
        assert_eq!(dota.open_box(&mut strong, TS).unwrap_err(), "box_not_available");
        assert_eq!(dota.one_key_sweep_normal_tower(&mut weak, true, TS).unwrap_err(), "fight_force_not_enough");

        // Weak Lv.1 attacking Purgatory floor 1 (`50_000_001..50_000_006`, ~2M HP) loses simulation -> spoofing `pass(..., is_win=true)` MUST fail!
        dota.attack_mode(&weak, 2, 1, false, &mut copy).unwrap();
        assert_eq!(dota.pass(&mut weak, 2, 1, true, TS).unwrap_err(), "battle_lost");
        assert_eq!(dota.players[&weak.uid].purgatory_max_layer, 0);

        // Strong geared player climbs floors 1..=5 sequentially and opens box once at floor 5
        for fl in 1..=5u32 {
            dota.attack_ext(&strong, fl, false, &mut copy).unwrap();
            if fl < 5 {
                assert_eq!(dota.open_box(&mut strong, TS).unwrap_err(), "box_not_available");
            }
            dota.pass(&mut strong, 0, fl, true, TS).unwrap();
        }
        assert_eq!(dota.open_box(&mut strong, TS).unwrap().0.as_str(), Some("ok"));
        assert_eq!(dota.open_box(&mut strong, TS).unwrap_err(), "box_already_opened");
        assert_eq!(dota.players[&strong.uid].normal_layer, 5); // openBox must NOT advance normal_layer!

        // `is_tm = true` resolves distinct TM monsters (`10_111` -> `38_120_111` with 124M HP!)
        let mut tm_dota = DotaTowerEngine::default();
        tm_dota.players.entry(strong.uid).or_default().normal_layer = 110;
        tm_dota.players.entry(strong.uid).or_default().normal_max_layer = 110;
        let tm_atk_111 = tm_dota.attack_ext(&strong, 111, true, &mut copy).unwrap();
        let tm_h1 = tm_atk_111.get("battleInfo").and_then(|b| b.get("arrTeam2")).and_then(DtoValue::as_array).and_then(|a| a.first()).and_then(|t| t.get("arrHero")).and_then(|m| m.get("1")).unwrap();
        assert_eq!(tm_h1.get("htid").and_then(DtoValue::as_u64), Some(38_120_111));
        assert_eq!(tm_h1.get("maxHp").and_then(DtoValue::as_i64), Some(124_360_752));

        // Elite daily sweep cap (`3` free attempts total including initial pass)
        dota.attack_mode(&strong, 1, 1, false, &mut copy).unwrap();
        dota.pass(&mut strong, 1, 1, true, TS).unwrap(); // 1/3 used
        dota.sweep(&mut strong, 1, TS).unwrap();          // 2/3 used
        dota.sweep(&mut strong, 1, TS).unwrap();          // 3/3 used
        assert_eq!(dota.sweep(&mut strong, 1, TS).unwrap_err(), "attack_limit_reached");

        // Strong geared player passes `one_key_sweep_normal_tower` frontier FC gate (`fc > stage_combat * 1.3`)
        let mut dota_onekey = DotaTowerEngine::default();
        let (ok_ret, _) = dota_onekey.one_key_sweep_normal_tower(&mut strong, true, TS).unwrap();
        assert_eq!(ok_ret.get("layer").and_then(DtoValue::as_u32), Some(5));

        // 2. CopyCampaignEngine: `one_key_sweep_tm_copy` frontier `fight_force >= stage_combat * 13 / 10` gate
        assert_eq!(copy.one_key_sweep_tm_copy(&mut weak, TS).unwrap_err(), "fight_force_not_enough");
        assert_eq!(copy.max_tm_copy_stage_id(weak.uid), 0);
        assert!(copy.one_key_sweep_tm_copy(&mut strong, TS).is_ok());
        assert!(copy.max_tm_copy_stage_id(strong.uid) >= 100_101);

        // 3. AwakeCopyEngine::quick_battle does NOT pass, deduct attempts, or grant rewards on loss
        let mut awake = AwakeCopyEngine::default();
        let copper_before = weak.copper;
        let (aw_lose, aw_pushes) = awake.quick_battle(&mut weak, 500_001, &mut copy, TS).unwrap();
        assert_eq!(aw_lose.get("isWin").and_then(DtoValue::as_bool), Some(false));
        assert!(aw_pushes.is_empty() && weak.copper == copper_before);
        assert_eq!(awake.get_info(weak.uid).get("last_attack_num").and_then(DtoValue::as_u32), Some(3));
        assert!(awake.get_info(weak.uid).get("pass_str").and_then(DtoValue::as_array).unwrap().is_empty());

        // 4. DailyCopyEngine: sequential unlock, pending win gate, and `one_key_sweep`
        let mut daily = DailyCopyEngine::default();
        assert_eq!(daily.attack(&strong, 1, 1002, &mut copy).unwrap_err(), "point_locked");
        assert_eq!(daily.pass(&mut strong, 1, 1001, TS).unwrap_err(), "no_pending_battle");
        assert_eq!(daily.one_key_sweep(&mut strong, false, TS).unwrap_err(), "nothing_to_sweep");
        daily.attack(&strong, 1, 1001, &mut copy).unwrap();
        daily.pass(&mut strong, 1, 1001, TS).unwrap();
        let (d_sweep, _) = daily.one_key_sweep(&mut strong, false, TS).unwrap();
        let pairs = d_sweep.as_array().unwrap();
        assert_eq!(pairs.len(), 1);
        assert_eq!(pairs[0], DtoValue::array([DtoValue::from(1u32), DtoValue::from(1001u32)]));
        assert_eq!(daily.get_info(strong.uid, Some(1)).get("last_num").and_then(DtoValue::as_u32), Some(0));

        // 5. BabelTowerEngine: `sweep` blocked when `last_max_floor == 0`
        let mut babel = BabelTowerEngine::default();
        assert_eq!(babel.sweep(&mut strong, TS).unwrap_err(), "nothing_to_sweep");

        // 6. DiscoverEngine: sequential city unlock & pending boss win gate
        let mut disc = DiscoverEngine::default();
        assert_eq!(disc.attack_mob(&mut strong, 2, TS).unwrap_err(), "city_locked");
        assert_eq!(disc.pass(&mut strong, 1, TS).unwrap_err(), "no_pending_battle");
        disc.attack(&weak, 1, &mut copy).unwrap();
        assert_eq!(disc.pass(&mut weak, 1, TS).unwrap_err(), "battle_lost");
        disc.attack(&strong, 1, &mut copy).unwrap();
        assert!(disc.pass(&mut strong, 1, TS).is_ok());
        assert!(disc.attack_mob(&mut strong, 2, TS).is_ok());

        // 7. WorldBossAndRebelEngine: non-empty `enter_rebel` scaled to `level.max(30)` & real simulated World Boss damage
        let mut wb = WorldBossAndRebelEngine::new();
        let reb_enter_weak = wb.enter_rebel(&weak);
        let reb_list = reb_enter_weak.get("rebel").and_then(DtoValue::as_array).unwrap();
        assert_eq!(reb_list.len(), 3);
        assert_eq!(reb_list[0].get("level").and_then(DtoValue::as_u32), Some(30));

        let (wb_weak, _) = wb.attack_boss(&mut weak, &mut copy, TS).unwrap();
        let (wb_strong, _) = wb.attack_boss(&mut strong, &mut copy, TS).unwrap();
        let dmg_weak = wb_weak.get("damage").and_then(DtoValue::as_u64).unwrap();
        let dmg_strong = wb_strong.get("damage").and_then(DtoValue::as_u64).unwrap();
        assert!(dmg_strong > dmg_weak * 50, "Real simulated World Boss damage must reflect actual combat stats ({dmg_strong} vs {dmg_weak})");

        // 8. DevilCopyEngine & SoaringCopyEngine: sequential unlock, pending win gate, and `quick_attack`
        let mut devil = DevilCopyEngine::default();
        assert_eq!(devil.pass(&mut strong, 1, &mut copy, TS).unwrap_err(), "no_pending_battle");
        assert_eq!(devil.quick_attack(&mut strong, 2, TS).unwrap_err(), "stage_locked");
        let (dv_lose, _) = devil.quick_attack(&mut weak, 1, TS).unwrap();
        assert_eq!(dv_lose.get("battle_result").and_then(DtoValue::as_u32), Some(2));
        assert!(devil.states[&weak.uid].cleared_ids.is_empty());

        let (dv_win1, _) = devil.quick_attack(&mut strong, 1, TS).unwrap();
        assert_eq!(dv_win1.get("battle_result").and_then(DtoValue::as_u32), Some(1));
        let (dv_win2, _) = devil.quick_attack(&mut strong, 2, TS).unwrap();
        assert_eq!(dv_win2.get("battle_result").and_then(DtoValue::as_u32), Some(1));

        let mut soaring = SoaringCopyEngine::default();
        assert_eq!(soaring.quick_attack(&mut strong, 2, TS).unwrap_err(), "stage_locked");
        let (sr_win1, _) = soaring.quick_attack(&mut strong, 1, TS).unwrap();
        assert_eq!(sr_win1.get("battle_result").and_then(DtoValue::as_u32), Some(1));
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
            build_user_battle_dto_with_utid(p1.uid, &p1.uname, p1.utid, p1.level, p1.vip, p1.fight_force(), p1.dress_id),
            build_user_battle_dto(0, "Wave1Boss", 10, 0, 15_000, 0),
            &[RewardEntry::Copper(2_000)],
        );
        let (raw_both, zlib_both) = sim.to_both_report_bytes();
        assert_eq!(raw_both, sim.to_amf3_report_bytes());
        assert_eq!(zlib_both, sim.to_zlib_amf3_report_bytes());
        assert_eq!(decode_zlib_amf3(&zlib_both).unwrap().get("brid").and_then(DtoValue::as_u64), Some(777_888));

        // Verify pending stage battle report blob lookup before & after pass, plus multi-uid range export isolation
        let mut copy = CopyCampaignEngine::new();
        let atk_dto = copy.attack_stage(&p1, 1001, 100_101, false).unwrap();
        let pend_brid = atk_dto.get("brid").and_then(DtoValue::as_u64).unwrap();
        let blob_while_pending = copy.get_record_blob(pend_brid).expect("record blob available while pending");
        copy.pass_stage(&mut p1, 1001, 100_101, TS).unwrap();
        assert_eq!(copy.get_record_blob(pend_brid).as_deref(), Some(blob_while_pending.as_slice()));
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
        assert!(disc_exp2.get("patrolling_cities").and_then(DtoValue::as_map).unwrap().is_empty());

        let mut chicken = EatChickenService::default();
        chicken.eat_chicken(&mut p1, TS).unwrap();
        chicken.eat_chicken(&mut p2, TS).unwrap();
        chicken.clear_player_state(p1.uid);
        assert!(chicken.export_player_state(p1.uid).is_none());
        assert_eq!(chicken.export_player_state(p2.uid).unwrap().as_array().unwrap().len(), 1);

        // Arena custom PID O(1) lookup & formation DTO
        let mut arena = ArenaEngine::new();
        arena.enter_arena(&p1);
        arena.enter_arena(&p2);
        let all_players = BTreeMap::from([(p1.uid, p1.clone()), (p2.uid, p2.clone())]);
        let f_dto = arena.build_other_formation_for_target("custom_pid_41002", &p1, &all_players, false);
        assert_eq!(f_dto.get("uid").and_then(DtoValue::as_u64), Some(p2.uid));
    }
}
