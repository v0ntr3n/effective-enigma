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
        let mut p = make_lv_player(1001, "DungeonTester", 201, 60);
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
        assert_eq!(r_info.get("level_record").and_then(DtoValue::as_u32), Some(60));
        assert!(r_info.get("damage_reward").and_then(DtoValue::as_array).is_some() && r_info.get("self_rebel").and_then(|sr| sr.get("va_reward")).is_some());
        boss_rebel.attack_rebel(&mut p, 1, 1, &mut copy_eng, TS).unwrap();
        assert!(boss_rebel.get_boss_data(&p, TS).get("atker").is_some());
        let boss_fiend = boss_rebel.get_boss_fiend_info(&p, TS);
        assert!(boss_fiend.get("boss").and_then(|b| b.get("va_kill_uid")).is_some() && boss_fiend.get("atker").and_then(|a| a.get("va_open_envelope")).is_some());
        let (boss_atk, _) = boss_rebel.attack_boss(&mut p, &mut copy_eng, TS).unwrap();
        assert_eq!(boss_atk.get("ret").and_then(DtoValue::as_u32), Some(1));
        assert!(boss_atk.get("atk_hp").and_then(DtoValue::as_u64).unwrap_or(0) > 0 && boss_atk.get("br").is_some());
        let fiend_info = boss_rebel.get_fiend_info(TS);
        assert!(fiend_info.get("fiend").and_then(|f| f.get("max_hp")).is_some() && fiend_info.get("atker").and_then(|a| a.get("total_atk_hp")).is_some());

        let mut awake = AwakeCopyEngine::default();
        assert!(awake.get_info(1001).get("pass_str").is_some());
        awake.quick_battle(&mut p, 1, &mut copy_eng, TS).unwrap();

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
        devil.pass(&mut p, 1, &mut copy_eng, TS).unwrap();

        let mut soaring = SoaringCopyEngine::default();
        assert!(soaring.get_info(1001).get("va_copy").is_some());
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
        dt.receive_task(&mut p, 1, TS).unwrap();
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
        let mut p = make_lv_player(1001, "PersistHero", 1, 50);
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
        dt.receive_task(&mut p, 1, TS).unwrap();
        let mut dt2 = DailyTaskEngine::default();
        dt2.import_player_state(1001, &dt.export_player_state(1001).unwrap());
        assert_eq!(dt2.receive_task(&mut p, 1, TS), Err("task_already_claimed"));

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
        let mut p = make_lv_player(2002, "HardenedHero", 1, 50);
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
        assert!(dota.attack_ext(&p, 270, false, &mut cp).is_ok());
        assert_eq!(dota.attack_ext(&p, 271, false, &mut cp).unwrap_err(), "invalid_tower_layer");
        assert!(dota.attack_ext(&p, 271, true, &mut cp).is_ok() && dota.attack_ext(&p, 310, true, &mut cp).is_ok());
        assert_eq!(dota.attack_ext(&p, 311, true, &mut cp).unwrap_err(), "invalid_tower_layer");

        let extract_t2_htids = |dto: &DtoValue| -> Vec<u32> {
            dto.get("battleInfo").and_then(|b| b.get("arrTeam2")).and_then(DtoValue::as_array).and_then(|a| a.first()).and_then(|t| t.get("arrHero")).and_then(DtoValue::as_map)
                .map(|hs| hs.values().filter_map(|h| h.get("htid").and_then(DtoValue::as_u32)).collect()).unwrap_or_default()
        };
        let fl3 = extract_t2_htids(&dota.attack_mode(&p, 0, 3, false, &mut cp).unwrap());
        assert!(fl3.len() == 6 && fl3.contains(&18_010_315));
        assert_eq!(extract_t2_htids(&dota.attack_mode(&p, 0, 5, false, &mut cp).unwrap()), vec![18_010_512]);
        let fl10 = extract_t2_htids(&dota.attack_mode(&p, 0, 10, false, &mut cp).unwrap());
        assert!(fl10.len() == 6 && fl10.contains(&18_011_015));
        let el1 = extract_t2_htids(&dota.attack_mode(&p, 1, 1, false, &mut cp).unwrap());
        assert!(el1.len() == 5 && el1.contains(&18_211_115));
        assert!(extract_t2_htids(&dota.attack_mode(&p, 1, 2, false, &mut cp).unwrap()).contains(&18_220_115));
        let pg1 = extract_t2_htids(&dota.attack_mode(&p, 2, 1, false, &mut cp).unwrap());
        assert!(pg1.len() == 6 && pg1.contains(&50_000_005));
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
        let all_players = BTreeMap::from([(target.uid, target.clone())]);

        let arena = ArenaEngine::new();
        let dto = arena.build_other_formation_dto("9012", &target, &all_players);
        let pos = dto.get("position").and_then(DtoValue::as_map).unwrap();
        assert_eq!(pos.get("1").and_then(DtoValue::as_u64), Some(10_000_001));
        for k in ["0", "2", "3", "4", "5", "6"] { assert!(pos.get(k).is_none()); }
        for k in ["soulStone", "soulJade", "topanimal"] { assert!(dto.get(k).is_some()); }

        let bot_pos = arena.build_other_formation_dto("999999", &target, &all_players).get("position").and_then(DtoValue::as_map).cloned().unwrap();
        assert!(bot_pos.len() == 1 && bot_pos.get("1").and_then(DtoValue::as_u64).unwrap_or(0) > 0 && !bot_pos.contains_key("2"));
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
        let mut p = make_lv_player(9021, "IsoHero", 1, 80);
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
        let p = PlayerState::new(9101, "FormCheck", 1);
        let all_players = BTreeMap::from([(p.uid, p.clone())]);
        let dto = ArenaEngine::new().build_other_formation_dto(&p.uid.to_string(), &p, &all_players);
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
        let mut p = make_lv_player(9201, "GateHero", 1, 50);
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
        let mut p = make_lv_player(9301, "Cb1Hero", 1, 30);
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
        let mut p = make_lv_player(9303, "ArenaCapTester", 201, 50);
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
        assert!(devil.pass(&mut p, 1, &mut copy, TS).is_ok());
        assert_eq!(devil.pass(&mut p, 1, &mut copy, TS).unwrap_err(), "stage_already_cleared");
        let mut soaring = SoaringCopyEngine::default();
        assert!(soaring.pass(&mut p, 1, &mut copy, TS).is_ok());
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
        let mut p = make_lv_player(888, "DailyCopyAtomicTester", 1, 50);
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
        let mut p = make_lv_player(889, "SiblingAtomicTester", 1, 60);
        p.gold = 50_000;
        p.online_accum_secs = 20_000;
        assert!(p.bag.add_item(19_186, 2, TS).is_ok());
        for cat in BagCategory::ALL { p.bag.grid_max.insert(cat, u32::from(cat == BagCategory::Item)); }

        assert_eq!(copy.fetch_fresher_reward(&mut p, TS).unwrap_err(), "bag_full");
        assert_eq!(copy.fresher_reward_index.get(&p.uid).copied().unwrap_or(0), 0);

        let mut dota = DotaTowerEngine::default();
        assert_eq!(dota.pass(&mut p, 0, 5, true, TS).unwrap_err(), "bag_full");
        assert!(!dota.players.contains_key(&p.uid));
        assert_eq!(dota.open_box_ext(&mut p, false, TS).unwrap_err(), "bag_full");
        assert!(!dota.players.contains_key(&p.uid));
        dota.players.entry(p.uid).or_default().normal_max_layer = 5;
        assert_eq!(dota.quick_sweep(&mut p, false, TS).unwrap_err(), "bag_full");
        assert_eq!(dota.players[&p.uid].normal_layer, 0);
        assert_eq!(dota.one_key_sweep_normal_tower(&mut p, true, TS).unwrap_err(), "bag_full");
        assert_eq!(dota.players[&p.uid].normal_layer, 0);

        let mut awake = AwakeCopyEngine::default();
        assert_eq!(awake.quick_battle(&mut p, 1, &mut copy, TS).unwrap_err(), "bag_full");
        assert!(awake.left_attack_num.get(&p.uid).copied().unwrap_or(3) == 3 && awake.passed.get(&p.uid).is_none_or(|s| s.is_empty()));

        let mut discover = DiscoverEngine::default();
        assert!(discover.patrol(p.uid, 1, TS).is_ok());
        assert_eq!(discover.receive_patrol_reward(&mut p, 1, TS).unwrap_err(), "bag_full");
        assert!(discover.patrolling_cities.contains_key(&(p.uid, 1)));

        let mut devil = DevilCopyEngine::default();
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

        // 1. CombatUnit receives 169101 (+800,000 PDEF, +1,960 ATK) and distinguishes pdef vs mdef!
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

        // Physical attacker (atk_type=1) vs geared_unit (pdef=800,214) deals minimum floor damage,
        // whereas Magical attacker (htid=102 Sima Yi, atk_type=2) targets mdef=214 and deals full damage!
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

        // 2. GM /level 120 updates exp > 0, pushes HERO_NEW + sc.switch.newSwitch, and /mail uses template_id == 0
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

        // 3. GodAnimal BagItem DTO has route=0 & origin_quality=6
        let deltas = p.bag.add_item(604_001, 1, TS).unwrap();
        let ga_dto = deltas[0].clone();
        if let crate::player::BagDelta::Upsert(it) = ga_dto {
            let va = it.to_dto().get("va_item_text").cloned().unwrap();
            assert_eq!(va.get("route").and_then(DtoValue::as_u32), Some(0));
            assert_eq!(va.get("origin_quality").and_then(DtoValue::as_u32), Some(6));
        }

        // 4. Arena opponents never duplicate my_pos; DevilCopy va_player_extra has uname/utid/server_id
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

        // 5. GameplayEngine RPC aliases & DTOs: guild.getGuildApplyList, activityBusinessman.getInfo, ActivityRecruit boxList/heroList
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
}
