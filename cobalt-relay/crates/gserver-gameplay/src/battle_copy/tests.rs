#[cfg(test)]
pub(super) mod unit_tests {
    use super::super::*;
    use crate::cross_guild::CrossGuildEngine;
    use crate::mail::RewardEntry;
    use crate::player::PlayerState;
    use crate::protocol::DtoValue;
    use std::collections::BTreeMap;

    pub(crate) const TS: u64 = 1_795_521_600;

    pub(crate) fn make_lv_player(uid: u64, name: &str, utid: u32, lv: u32) -> PlayerState {
        let mut p = PlayerState::new(uid, name, utid);
        p.level = lv;
        if let Some(h) = p.roster.heroes.get_mut(&10_000_001) {
            h.level = lv;
            h.recalculate_stats();
        }
        p
    }

    pub(crate) fn make_geared_lv_player(uid: u64, name: &str, utid: u32, lv: u32) -> PlayerState {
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
            700_001,
            false,
            &t1,
            &[m],
            build_user_battle_dto(1001, "ChuaCong", 10, 2, 15_000, 0),
            build_user_battle_dto(0, "HoangCan", 5, 0, 3_000, 0),
            &[RewardEntry::Copper(1_000)],
        );
        let seeds = sim
            .server_attack_dto
            .get("arrSeed")
            .and_then(DtoValue::as_array)
            .unwrap();
        assert!(!seeds.is_empty() && seeds[0].as_u64().unwrap() > 0);
        let user_info = sim
            .server_attack_dto
            .get("userInfo")
            .and_then(DtoValue::as_map)
            .unwrap();
        assert!(user_info.contains_key("1") && user_info.contains_key("2"));

        let zblob = sim.to_zlib_amf3_report_bytes();
        assert_eq!(zblob[0], 0x78);
        let decoded = decode_zlib_amf3(&zblob).unwrap();
        assert_eq!(
            (
                decoded.get("appraisal").and_then(DtoValue::as_u32),
                decoded.get("result").and_then(DtoValue::as_u32)
            ),
            (Some(50), Some(1))
        );
        assert!(decoded
            .get("heroPercentInfo")
            .and_then(DtoValue::as_array)
            .is_some());
        let stats = decoded
            .get("statisticalDataInfo")
            .and_then(DtoValue::as_map)
            .unwrap();
        assert!(
            stats.get("team1").and_then(|t| t.get("info")).is_some()
                && stats.get("team2").and_then(|t| t.get("info")).is_some()
        );
    }

    #[test]
    fn normal_and_elite_copy_exact_db_unlock_and_sweep_array() {
        let mut p = make_lv_player(1001, "CopyHero", 106, 30);
        p.execution = 500;
        let mut engine = CopyCampaignEngine::new();
        assert_eq!(
            engine.attack_stage(&p, 1001, 100_104, false).unwrap_err(),
            "invalid_copy_stage"
        );

        for st in [100_101, 100_102] {
            engine.pass_stage(&mut p, 1001, st, TS).unwrap();
        }
        assert_eq!(
            engine.fetch_chapter_prize(&mut p, 1001, 1, TS).unwrap_err(),
            "stars_not_enough"
        );
        assert!(engine.fetch_chapter_prize(&mut p, 1001, 0, TS).is_ok());

        for st in [100_103, 100_105] {
            engine.pass_stage(&mut p, 1001, st, TS).unwrap();
        }
        assert!(engine
            .get_list(1001, 1)
            .get("copyData")
            .and_then(|c| c.get("1002"))
            .is_none());

        engine.pass_stage(&mut p, 1001, 100_106, TS).unwrap();
        assert!(engine
            .get_list(1001, 1)
            .get("copyData")
            .and_then(|c| c.get("1002"))
            .is_some());
        assert_eq!(
            engine
                .sweep_stage(&mut p, 1001, 100_101, 3, TS)
                .unwrap()
                .0
                .as_array()
                .unwrap()
                .len(),
            3
        );

        let edata = EliteCopyEngine::get_info(&mut engine, 1001)
            .get("copyData")
            .and_then(DtoValue::as_map)
            .cloned()
            .unwrap();
        assert!(edata.contains_key("2001") && !edata.contains_key("1001"));
    }

    #[test]
    fn test_copy_campaign_main_vs_tm_isolation_and_wal_roundtrip() {
        let mut p = make_geared_lv_player(9021, "IsoHero", 1, 80);
        p.execution = 2_000;
        let mut copy = CopyCampaignEngine::new();
        assert!(
            copy.attack_stage(&p, 1001, 100101, false).is_ok()
                && copy.pass_stage(&mut p, 1001, 100101, TS).is_ok()
        );
        assert!(copy
            .sweep_stage_ext(&mut p, 1001, 100101, 98, TS, false)
            .is_ok());
        assert_eq!(
            copy.sweep_stage_ext(&mut p, 1001, 100101, 1, TS, false)
                .unwrap_err(),
            "attack_limit_reached"
        );

        assert_eq!(
            (
                copy.player_copy_star_summary(p.uid, false).0,
                copy.player_copy_star_summary(p.uid, true),
                copy.max_tm_copy_stage_id(p.uid)
            ),
            (3, (0, 0, 0), 0)
        );
        assert_eq!(
            copy.get_chapter_ext(p.uid, 1001, true)
                .get("score")
                .and_then(DtoValue::as_u32),
            Some(0)
        );

        assert!(
            copy.attack_tm_stage(&p, 1001, 100101).is_ok()
                && copy.pass_tm_stage(&mut p, 1001, 100101, TS).is_ok()
        );
        assert_eq!(
            (
                copy.player_copy_star_summary(p.uid, true).0,
                copy.max_tm_copy_stage_id(p.uid)
            ),
            (3, 100101)
        );

        let exported = copy.export_player_progress(p.uid);
        assert!(
            exported.get("1").is_some() && exported.get("tm").and_then(|t| t.get("1")).is_some()
        );

        let mut copy2 = CopyCampaignEngine::new();
        copy2.import_player_progress(p.uid, &exported);
        assert_eq!(
            (
                copy2.player_copy_star_summary(p.uid, false).0,
                copy2.player_copy_star_summary(p.uid, true).0,
                copy2.max_tm_copy_stage_id(p.uid)
            ),
            (3, 3, 100101)
        );
        for (is_tm, exp) in [(false, 99u32), (true, 1)] {
            assert_eq!(
                copy2
                    .get_chapter_ext(p.uid, 1001, is_tm)
                    .get("va_copy_info")
                    .and_then(|v| v.get("100101"))
                    .and_then(|s| s.get("pass"))
                    .and_then(DtoValue::as_u32),
                Some(exp)
            );
        }
    }

    #[test]
    fn test_cross_guild_world_state_and_stale_member_seq_guard() {
        let mut p1 = PlayerState::new(9201, "Leader", 1);
        p1.copper = 600_000_000;
        p1.server_id = "game2900162".into();
        let (p2, p3) = (
            PlayerState::new(9202, "Member", 2),
            PlayerState::new(9203, "Applicant", 1),
        );
        let mut all_players = BTreeMap::from([
            (p1.uid, p1.clone()),
            (p2.uid, p2.clone()),
            (p3.uid, p3.clone()),
        ]);

        let mut cg = CrossGuildEngine::new();
        cg.create_guild(&mut p1, "InitG", TS).unwrap();
        let gid = p1.cross_guild_id;
        assert_eq!(cg.apply_guild(&p2, gid, TS), DtoValue::from("ok"));
        assert_eq!(
            cg.agree_apply(p1.uid, 1, &mut all_players, TS + 1).0,
            DtoValue::from("ok")
        );
        let stale_p2 = cg.export_player_state(p2.uid).unwrap();

        assert_eq!(cg.modify_post(p1.uid, "UpdatedPost"), DtoValue::from("ok"));
        assert_eq!(
            cg.modify_slogan(p1.uid, "UpdatedSlog"),
            DtoValue::from("ok")
        );
        assert_eq!(cg.modify_icon(p1.uid, 5), DtoValue::from("ok"));
        assert_eq!(
            cg.modify_name(&mut p1, "NewG", "000000", TS + 2).0,
            DtoValue::from("ok")
        );
        assert_eq!(
            cg.tech_level_up(p1.uid, 1)
                .get("level")
                .and_then(DtoValue::as_u32),
            Some(1)
        );
        assert_eq!(cg.apply_guild(&p3, gid, TS + 3), DtoValue::from("ok"));

        let mut cg_seq = CrossGuildEngine::new();
        cg_seq.import_player_state(p1.uid, &cg.export_player_state(p1.uid).unwrap());
        cg_seq.import_player_state(p2.uid, &stale_p2);
        let info_seq = cg_seq.get_guild_info(p2.uid, &all_players, TS + 4);
        assert_eq!(
            (
                info_seq.get("guild_name").and_then(DtoValue::as_str),
                info_seq.get("post").and_then(DtoValue::as_str),
                info_seq.get("guild_icon").and_then(DtoValue::as_u32)
            ),
            (Some("NewG"), Some("UpdatedPost"), Some(5))
        );
        assert_eq!(
            cg_seq
                .get_tech_info(p1.uid)
                .get("1")
                .and_then(|v| v.get("level"))
                .and_then(DtoValue::as_u32),
            Some(1)
        );

        let mut cg_world = CrossGuildEngine::new();
        cg_world.import_world_state(&cg.export_world_state());
        assert_eq!(
            cg_world
                .get_guild_apply_list(p1.uid, 0, 10)
                .get("count")
                .and_then(DtoValue::as_u32),
            Some(1)
        );
        assert!(cg_world
            .get_dynamic_list(p1.uid)
            .as_array()
            .is_some_and(|a| !a.is_empty()));
        assert_eq!(
            cg_world
                .get_tech_info(p1.uid)
                .get("1")
                .and_then(|v| v.get("level"))
                .and_then(DtoValue::as_u32),
            Some(1)
        );
        assert_eq!(
            cg_world.dismiss(p1.uid, &mut all_players, TS + 5),
            DtoValue::from("ok")
        );

        let mut cg_after = CrossGuildEngine::new();
        cg_after.import_world_state(&cg_world.export_world_state());
        assert_eq!(
            cg_after.get_guild_info(p2.uid, &all_players, TS + 6),
            DtoValue::from("not_In_Guild")
        );

        // Daily contribution rollover: `contri_num` and `va_info["1"]["progress"]` / `guild_progress`
        // both match on the contribution day and both reset to 0 on the next UTC+7 day while `curr_exp` persists.
        let mut cg_daily = CrossGuildEngine::new();
        let mut p3 = make_geared_lv_player(9150, "Builder", 1, 60);
        p3.gold = 5_000;
        p3.copper = 1_000_000_000;
        let (cr3, _) = cg_daily.create_guild(&mut p3, "Daily", TS).unwrap();
        assert_eq!(cr3.get("ret").and_then(DtoValue::as_str), Some("ok"));
        let mut map3 = BTreeMap::from([(p3.uid, p3.clone())]);
        cg_daily.contribute(&mut p3, 3, TS + 10).unwrap();
        map3.insert(p3.uid, p3.clone());
        let g_same = cg_daily.get_guild_info(p3.uid, &map3, TS + 20);
        let m_same = cg_daily.get_member_info(p3.uid, None, None, &map3, TS + 20);
        assert_eq!(g_same.get("contri_num").and_then(DtoValue::as_u32), Some(1));
        assert_eq!(
            g_same
                .get("va_info")
                .and_then(|v| v.get("1"))
                .and_then(|v| v.get("progress"))
                .and_then(DtoValue::as_u64),
            Some(1_500)
        );
        assert_eq!(m_same.get("contri_num").and_then(DtoValue::as_u32), Some(1));
        assert_eq!(
            m_same.get("guild_progress").and_then(DtoValue::as_u64),
            Some(1_500)
        );
        let next_day = TS + 86_400;
        let g_next = cg_daily.get_guild_info(p3.uid, &map3, next_day);
        let m_next = cg_daily.get_member_info(p3.uid, None, None, &map3, next_day);
        assert_eq!(g_next.get("contri_num").and_then(DtoValue::as_u32), Some(0));
        assert_eq!(
            g_next
                .get("va_info")
                .and_then(|v| v.get("1"))
                .and_then(|v| v.get("progress"))
                .and_then(DtoValue::as_u64),
            Some(0)
        );
        assert_eq!(
            g_next.get("curr_exp").and_then(DtoValue::as_u64),
            Some(1_500)
        );
        assert_eq!(m_next.get("contri_num").and_then(DtoValue::as_u32), Some(0));
        assert_eq!(
            m_next.get("guild_progress").and_then(DtoValue::as_u64),
            Some(0)
        );
        assert_eq!(
            m_next.get("contri_type").and_then(DtoValue::as_u32),
            Some(0)
        );
    }

    #[test]
    fn cb1_copy_pass_tm_pass_and_ecopy_pass_reject_stale_pending_when_exec_or_daily_cap_exhausted()
    {
        let mut p = make_geared_lv_player(9301, "Cb1Hero", 1, 50);
        p.execution = 6;
        let mut copy = CopyCampaignEngine::new();
        assert!(copy.attack_stage(&p, 1001, 100101, false).is_ok());
        p.execution = 0;
        assert_eq!(
            copy.pass_stage(&mut p, 1001, 100101, TS).unwrap_err(),
            "not_enough_execution"
        );
        p.execution = CopyCampaignEngine::exec_cost_for_stage(1001, 100101, false);
        assert!(copy.pass_stage(&mut p, 1001, 100101, TS + 1).is_ok() && p.execution == 0);

        p.execution = 200;
        let cap_100102 = CopyCampaignEngine::max_daily_attacks_for_stage(1001, 100102, false);
        assert!(
            cap_100102 >= 2
                && copy.attack_stage(&p, 1001, 100102, false).is_ok()
                && copy.pass_stage(&mut p, 1001, 100102, TS + 2).is_ok()
        );
        if cap_100102 > 2 {
            assert!(copy
                .sweep_stage(&mut p, 1001, 100102, cap_100102 - 2, TS + 3)
                .is_ok());
        }
        assert!(
            copy.attack_stage(&p, 1001, 100102, false).is_ok()
                && copy.sweep_stage(&mut p, 1001, 100102, 1, TS + 4).is_ok()
        );
        assert_eq!(
            copy.pass_stage(&mut p, 1001, 100102, TS + 5).unwrap_err(),
            "attack_limit_reached"
        );
        assert_eq!(
            copy.get_chapter(p.uid, 1001)
                .get("va_copy_info")
                .and_then(|m| m.get("100102"))
                .and_then(|s| s.get("pass"))
                .and_then(DtoValue::as_u32),
            Some(cap_100102)
        );

        p.execution = 6;
        assert!(copy.attack_tm_stage(&p, 1001, 100101).is_ok());
        p.execution = 0;
        assert_eq!(
            copy.pass_tm_stage(&mut p, 1001, 100101, TS + 6)
                .unwrap_err(),
            "not_enough_execution"
        );
        p.execution = 2_000;
        assert!(copy.pass_tm_stage(&mut p, 1001, 100101, TS + 7).is_ok());
        let tm_cap = CopyCampaignEngine::max_daily_attacks_for_stage(1001, 100101, true);
        if tm_cap > 2 {
            assert!(copy
                .sweep_stage_ext(&mut p, 1001, 100101, tm_cap - 2, TS + 8, true)
                .is_ok());
        }
        assert!(
            copy.attack_tm_stage(&p, 1001, 100101).is_ok()
                && copy
                    .sweep_stage_ext(&mut p, 1001, 100101, 1, TS + 9, true)
                    .is_ok()
        );
        assert_eq!(
            copy.pass_tm_stage(&mut p, 1001, 100101, TS + 10)
                .unwrap_err(),
            "attack_limit_reached"
        );

        p.execution = 12;
        assert!(EliteCopyEngine::attack(&mut copy, &p, 2001, 200101).is_ok());
        p.execution = 5;
        assert_eq!(
            EliteCopyEngine::pass(&mut copy, &mut p, 2001, 200101, TS + 11).unwrap_err(),
            "not_enough_execution"
        );
        p.execution = 200;
        assert!(EliteCopyEngine::pass(&mut copy, &mut p, 2001, 200101, TS + 12).is_ok());
        let elite_cap = CopyCampaignEngine::max_daily_attacks_for_stage(2001, 200101, false);
        if elite_cap > 2 {
            assert!(EliteCopyEngine::sweep(
                &mut copy,
                &mut p,
                2001,
                200101,
                elite_cap - 2,
                TS + 13
            )
            .is_ok());
        }
        assert!(
            EliteCopyEngine::attack(&mut copy, &p, 2001, 200101).is_ok()
                && EliteCopyEngine::sweep(&mut copy, &mut p, 2001, 200101, 1, TS + 14).is_ok()
        );
        assert_eq!(
            EliteCopyEngine::pass(&mut copy, &mut p, 2001, 200101, TS + 15).unwrap_err(),
            "attack_limit_reached"
        );
    }

    #[test]
    fn cb2_buy_attack_times_engines_reject_u32_max_overflow_without_wrap() {
        let mut p = PlayerState::new(9302, "OverflowTester", 1);
        p.gold = i64::MAX / 2;

        let mut daily = DailyCopyEngine::default();
        daily.buy_atk_num(&mut p, 1, 1, TS).unwrap();
        assert_eq!(
            daily.buy_atk_num(&mut p, 1, u32::MAX, TS).unwrap_err(),
            "buy_limit_reached"
        );

        let mut babel = BabelTowerEngine::default();
        babel.buy_atk_num(&mut p, 1, TS).unwrap();
        assert_eq!(
            babel.buy_atk_num(&mut p, u32::MAX, TS).unwrap_err(),
            "buy_limit_reached"
        );

        let mut dota = DotaTowerEngine::default();
        for mode in [0u32, 1, 2] {
            dota.buy_atk_num(&mut p, mode, 1, TS).unwrap();
            assert_eq!(
                dota.buy_atk_num(&mut p, mode, u32::MAX, TS).unwrap_err(),
                "buy_limit_reached"
            );
        }

        let mut awake = AwakeCopyEngine::default();
        awake.buy_num(&mut p, 1, TS).unwrap();
        assert_eq!(
            awake.buy_num(&mut p, u32::MAX, TS).unwrap_err(),
            "buy_limit_reached"
        );

        let mut rebel = WorldBossAndRebelEngine::new();
        rebel.buy_rebel_atk_num(&mut p, 1, TS).unwrap();
        assert_eq!(
            rebel.buy_rebel_atk_num(&mut p, u32::MAX, TS).unwrap_err(),
            "buy_limit_reached"
        );

        let mut devil = DevilCopyEngine::default();
        devil.buy_attack_times(&mut p, 1, TS).unwrap();
        assert_eq!(
            devil.buy_attack_times(&mut p, u32::MAX, TS).unwrap_err(),
            "buy_limit_reached"
        );

        let mut soaring = SoaringCopyEngine::default();
        soaring.buy_attack_times(&mut p, 1, TS).unwrap();
        assert_eq!(
            soaring.buy_attack_times(&mut p, u32::MAX, TS).unwrap_err(),
            "buy_limit_reached"
        );

        let mut arena = ArenaEngine::new();
        arena.buy_atk_num(&mut p, 1, TS).unwrap();
        assert_eq!(
            arena.buy_atk_num(&mut p, u32::MAX, TS).unwrap_err(),
            "buy_limit_reached"
        );
    }

    #[test]
    fn dota_tower_daily_reset_rollover_utc7_preserves_progress() {
        let mut p = make_geared_lv_player(2099, "TowerDailyTester", 1, 100);
        p.gold = 10_000;
        let mut copy_eng = CopyCampaignEngine::new();
        let mut dota = DotaTowerEngine::default();

        // Day 1: 23:30:00 UTC+7 (utc7_day_index changes 30m later at 00:00:00 UTC+7)
        let day1_ts = ((utc7_day_index(TS) + 1) * 86_400) - 7 * 3600 - 1800;
        let day1_later_ts = day1_ts + 600; // 23:40:00 UTC+7 (same day)
        let day2_ts = day1_ts + 2400; // 00:10:00 UTC+7 (next day)
        assert_eq!(utc7_day_index(day1_ts), utc7_day_index(day1_later_ts));
        assert_eq!(utc7_day_index(day1_ts) + 1, utc7_day_index(day2_ts));

        // Climb floor 1, fail floor 2, buy attempts, and consume the 1 TM daily reset.
        dota.attack(&p, 1, &mut copy_eng).unwrap();
        dota.pass(&mut p, 0, 1, true, day1_ts).unwrap();
        dota.attack(&p, 2, &mut copy_eng).unwrap();
        dota.pass(&mut p, 0, 2, false, day1_ts).unwrap();
        dota.buy_atk_num(&mut p, 0, 1, day1_ts).unwrap();
        dota.reset_with_cap(&mut p, 1, day1_ts).unwrap();
        assert_eq!(
            dota.reset_with_cap(&mut p, 1, day1_later_ts).unwrap_err(),
            "reset_limit_reached"
        );

        // Same UTC+7 day across export/import must keep normal_reset_num == 1.
        let exported = dota.export_player_state(p.uid).unwrap();
        let mut restored = DotaTowerEngine::default();
        restored.import_player_state(p.uid, &exported);
        let same_day = restored.get_info_at(p.uid, day1_later_ts);
        assert_eq!(
            same_day.get("normal_reset_num").and_then(DtoValue::as_u32),
            Some(1)
        );
        assert_eq!(
            same_day.get("normal_max_layer").and_then(DtoValue::as_u32),
            Some(1)
        );

        // Crossing 00:00:00 UTC+7 automatically resets daily counters while keeping max layer.
        let next_day = restored.get_info_at(p.uid, day2_ts);
        assert_eq!(
            next_day.get("normal_reset_num").and_then(DtoValue::as_u32),
            Some(0)
        );
        assert_eq!(
            next_day.get("defeat_num").and_then(DtoValue::as_u32),
            Some(0)
        );
        assert_eq!(
            next_day
                .get("normal_buy_attack_num")
                .and_then(DtoValue::as_u32),
            Some(0)
        );
        assert_eq!(
            next_day.get("normal_max_layer").and_then(DtoValue::as_u32),
            Some(1)
        );
        assert!(restored.reset_with_cap(&mut p, 1, day2_ts).is_ok());

        // Legacy saved state without daily_reset_day (e.g., stuck at normal_reset_num == 7)
        // must immediately auto-rollover on first Day 2 read.
        let legacy_dto = DtoValue::map([
            ("normal_layer", DtoValue::from(111u32)),
            ("normal_max_layer", DtoValue::from(111u32)),
            ("normal_reset_num", DtoValue::from(7u32)),
            ("defeat_num", DtoValue::from(2u32)),
        ]);
        let mut legacy = DotaTowerEngine::default();
        legacy.import_player_state(p.uid, &legacy_dto);
        let upgraded = legacy.get_info_at(p.uid, day2_ts);
        assert_eq!(
            upgraded.get("normal_reset_num").and_then(DtoValue::as_u32),
            Some(0)
        );
        assert_eq!(
            upgraded.get("defeat_num").and_then(DtoValue::as_u32),
            Some(0)
        );
        assert_eq!(
            upgraded.get("normal_layer").and_then(DtoValue::as_u32),
            Some(111)
        );
    }

    #[test]
    fn arena_challenge_num_rewards_match_authentic_arena_db_tiers_1_to_7() {
        let mut p = make_geared_lv_player(2055, "ArenaTierHero", 1, 80);
        let mut arena = ArenaEngine::new();
        let _ = arena.enter_arena(&p);

        assert_eq!(
            arena.fetch_challenge_num_reward(&mut p, 0, TS),
            Err("invalid_reward_id")
        );
        assert_eq!(
            arena.fetch_challenge_num_reward(&mut p, 8, TS),
            Err("invalid_reward_id")
        );

        let tiers: [(u32, u32, u32); 7] = [
            (1, 5, 5),
            (2, 10, 10),
            (3, 15, 10),
            (4, 20, 15),
            (5, 30, 15),
            (6, 45, 20),
            (7, 60, 20),
        ];
        let mut expected_total = 0u32;
        for (rid, req, qty) in tiers {
            arena.attacks_used.insert(p.uid, req - 1);
            assert_eq!(
                arena.fetch_challenge_num_reward(&mut p, rid, TS),
                Err("challenge_num_not_enough"),
                "tier {rid} must require {req} challenges"
            );
            arena.attacks_used.insert(p.uid, req);
            let (ret, pushes) = arena.fetch_challenge_num_reward(&mut p, rid, TS).unwrap();
            assert_eq!(ret.get("ret").and_then(DtoValue::as_str), Some("ok"));
            assert!(!pushes.is_empty());
            expected_total += qty;
            assert_eq!(
                p.bag.count_by_tid(15_005),
                expected_total,
                "tier {rid} must grant Đá Tướng Tinh (15005) x{qty}"
            );
            assert_eq!(
                arena.fetch_challenge_num_reward(&mut p, rid, TS),
                Err("already_claimed")
            );
        }
    }
}
