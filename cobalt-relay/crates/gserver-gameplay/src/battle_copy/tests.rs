#[allow(unused_imports)]
use std::collections::{BTreeMap, BTreeSet};

#[allow(unused_imports)]
use crate::mail::{grant_rewards_to_player, RewardEntry};
#[allow(unused_imports)]
use crate::player::{BagCategory, BagDelta, BagState, HeroInstance, PlayerState};
#[allow(unused_imports)]
use crate::protocol::{decode_amf3, encode_amf3, push, DtoValue, PushPacket};
use super::*;

#[cfg(test)]
mod unit_tests {
    #[allow(unused_imports)]
use std::collections::{BTreeMap, BTreeSet};

#[allow(unused_imports)]
use crate::mail::{grant_rewards_to_player, RewardEntry};
#[allow(unused_imports)]
use crate::player::{BagCategory, BagDelta, BagState, HeroInstance, PlayerState};
#[allow(unused_imports)]
use crate::protocol::{decode_amf3, encode_amf3, push, DtoValue, PushPacket};
use super::*;

    const TS: u64 = 1_795_521_600; // 12:00 UTC

    #[test]
    fn zlib_amf3_roundtrip_and_battle_schema_invariants() {
        let mut p = PlayerState::new(1001, "ChuaCong", 1);
        if let Some(h) = p.roster.heroes.get_mut(&10_000_001) {
            h.level = 30;
            h.evolve_level = 5;
            h.recalculate_stats();
        }
        let t1 = extract_player_combat_units(&p);
        // Legacy broken 5001 monster ID must auto-remap to >20000 valid monster.db ID!
        let m = CombatUnit::monster(9001, 5001, 0, 5);
        assert!(m.htid > 20_000, "monster htid must be > 20000 in monster.db");
        assert!(m.cur_rage >= 0 && m.max_rage >= 100 && m.rage_cost == 100);

        let u1 = build_user_battle_dto(1001, "ChuaCong", 10, 2, 15_000, 0);
        let u2 = build_user_battle_dto(0, "HoangCan", 5, 0, 3_000, 0);
        let sim = simulate_battle(
            700_001,
            false,
            &t1,
            &[m],
            u1,
            u2,
            &[RewardEntry::Copper(1_000)],
        );

        // Phase 1 `serverData` checks
        let seeds = sim
            .server_attack_dto
            .get("arrSeed")
            .and_then(DtoValue::as_array)
            .expect("arrSeed non-empty array");
        assert!(!seeds.is_empty());
        assert!(seeds[0].as_u64().unwrap() > 0);

        let user_info = sim
            .server_attack_dto
            .get("userInfo")
            .and_then(DtoValue::as_map)
            .expect("userInfo MUST be string-keyed Map {'1', '2'}");
        assert!(user_info.contains_key("1") && user_info.contains_key("2"));

        // Phase 2 `fightReport` + Zlib+AMF3 blob roundtrip
        let zblob = sim.to_zlib_amf3_report_bytes();
        assert_eq!(zblob[0], 0x78, "RFC 1950 Zlib header magic");
        let decoded = decode_zlib_amf3(&zblob).expect("decode zlib+AMF3 fightReport");
        assert_eq!(decoded.get("appraisal").and_then(DtoValue::as_u32), Some(50));
        assert_eq!(decoded.get("result").and_then(DtoValue::as_u32), Some(1));
        assert!(decoded
            .get("heroPercentInfo")
            .and_then(DtoValue::as_array)
            .is_some());
        let stats = decoded
            .get("statisticalDataInfo")
            .and_then(DtoValue::as_map)
            .expect("statisticalDataInfo map");
        assert!(stats.get("team1").and_then(|t| t.get("info")).is_some());
        assert!(stats.get("team2").and_then(|t| t.get("info")).is_some());
    }

    #[test]
    fn normal_and_elite_copy_exact_db_unlock_and_sweep_array() {
        let mut p = PlayerState::new(1001, "CopyHero", 106);
        p.level = 30;
        p.execution = 500;
        p.roster.heroes.get_mut(&10_000_001).unwrap().level = 30;
        p.roster
            .heroes
            .get_mut(&10_000_001)
            .unwrap()
            .recalculate_stats();

        let mut engine = CopyCampaignEngine::new();
        // Stage 100104 does NOT exist in strongh.db!
        assert_eq!(
            engine.attack_stage(&p, 1001, 100_104, false).unwrap_err(),
            "invalid_copy_stage"
        );

        // Clearing 100101 -> 100102 gives 6 stars (>= 5 box 0, < 10 box 1);
        // clearing through 100105 (4th stage of 1001) MUST NOT prematurely unlock chapter 1002!
        let _ = engine.pass_stage(&mut p, 1001, 100_101, TS).unwrap();
        let _ = engine.pass_stage(&mut p, 1001, 100_102, TS).unwrap();

        // With 6 stars >= 5 (`score_require = [5, 10, 15]`), box 0 succeeds while box 1 (10) rejects
        assert_eq!(
            engine.fetch_chapter_prize(&mut p, 1001, 1, TS).unwrap_err(),
            "stars_not_enough"
        );
        assert!(engine.fetch_chapter_prize(&mut p, 1001, 0, TS).is_ok());

        let _ = engine.pass_stage(&mut p, 1001, 100_103, TS).unwrap();
        let _ = engine.pass_stage(&mut p, 1001, 100_105, TS).unwrap();
        let list_mid = engine.get_list(1001, 1);
        assert!(
            list_mid
                .get("copyData")
                .and_then(|c| c.get("1002"))
                .is_none(),
            "Chapter 1002 must NOT unlock before clearing final boss 100106"
        );

        // Clearing 100106 (Tả Từ) unlocks chapter 1002 AND Elite 2001 (level >= 26)
        let _ = engine.pass_stage(&mut p, 1001, 100_106, TS).unwrap();
        let list_after = engine.get_list(1001, 1);
        assert!(list_after
            .get("copyData")
            .and_then(|c| c.get("1002"))
            .is_some());

        // Sweep returns top-level 1-indexed Array for CopySweepPanel.lua:79
        let (sweep_ret, _) = engine.sweep_stage(&mut p, 1001, 100_101, 3, TS).unwrap();
        assert_eq!(sweep_ret.as_array().expect("top-level sweep array").len(), 3);

        // Elite Copy list (`copy_type = 2`) returns 2001+, never polluted with 1001!
        let elite_list = EliteCopyEngine::get_info(&mut engine, 1001);
        let edata = elite_list
            .get("copyData")
            .and_then(DtoValue::as_map)
            .unwrap();
        assert!(edata.contains_key("2001") && !edata.contains_key("1001"));
    }

    #[test]
    fn daily_copy_babel_dota_rebel_discover_devil_soaring_engines() {
        let mut p = PlayerState::new(1001, "DungeonTester", 201);
        p.level = 60;
        p.gold = 5_000;
        {
            let h = p.roster.heroes.get_mut(&10_000_001).unwrap();
            h.level = 60;
            h.evolve_level = 10;
            h.awake_rank = 5;
            h.recalculate_stats();
            // Endgame test hero capable of clearing authentic Babel Tower / DevilCopy fixtures
            h.max_hp = h.max_hp.max(500_000_000);
            h.cur_hp = h.max_hp;
            h.atk = h.atk.max(50_000_000);
        }
        let mut copy_eng = CopyCampaignEngine::new();

        // 1. Daily Copy
        let mut daily = DailyCopyEngine::default();
        let d_info = daily.get_info(1001, Some(1));
        assert!(d_info.get("pass").and_then(DtoValue::as_array).is_some());
        let _ = daily.attack(&p, 1, 1001, &mut copy_eng).unwrap();
        let _ = daily.pass(&mut p, 1, 1001, TS).unwrap();
        let _ = daily.sweep(&mut p, 1, 1001, TS).unwrap();
        let _ = daily.buy_atk_num(&mut p, 1, 1, TS).unwrap();

        // 2. Babel Tower
        let mut babel = BabelTowerEngine::default();
        let b_info = babel.get_babeltower_info(1001, TS);
        assert_eq!(
            b_info
                .get("floorInfo")
                .and_then(|f| f.get("addBuff"))
                .and_then(DtoValue::as_u32),
            Some(1001)
        );
        babel.set_idx(1001, 1, 1).unwrap();
        let (b_atk, _) = babel.attack(&mut p, 1, 1, &mut copy_eng, TS).unwrap();
        assert_eq!(b_atk.get("result").and_then(DtoValue::as_str), Some("success"));
        let next_fl = babel.pass_floor(1001, 1).unwrap();
        assert!(next_fl.get("npcInfo").is_some());
        let (ans, _) = babel.answer(&mut p, 2, 3, 1, TS).unwrap();
        assert_eq!(ans.get("result").and_then(DtoValue::as_str), Some("success"));
        let (auto_rw, _) = babel.auto_receive_reward(&mut p, 1, TS).unwrap();
        assert_eq!(
            auto_rw
                .get("receive")
                .and_then(DtoValue::as_array)
                .unwrap()
                .len(),
            2
        );

        // 3. Dota & Purgatory
        let mut dota = DotaTowerEngine::default();
        assert!(dota.get_info(1001).get("normal_layer").is_some());
        let _ = dota.attack(&p, 1, &mut copy_eng).unwrap();
        let _ = dota.pass(&mut p, 0, 1, true, TS).unwrap();
        let _ = dota.reset(&mut p, TS).unwrap();
        let _ = dota.sweep(&mut p, 0, TS).unwrap();

        // 4. Rebel (`BaseShopProxy` dependency!) + Boss + Fiend
        let mut boss_rebel = WorldBossAndRebelEngine::new();
        let r_info = boss_rebel.get_rebel_info(&p, TS);
        assert_eq!(r_info.get("level_record").and_then(DtoValue::as_u32), Some(60));
        assert!(r_info
            .get("damage_reward")
            .and_then(DtoValue::as_array)
            .is_some());
        assert!(r_info
            .get("self_rebel")
            .and_then(|sr| sr.get("va_reward"))
            .is_some());
        let _ = boss_rebel.attack_rebel(&mut p, 1, 1, &mut copy_eng, TS).unwrap();
        assert!(boss_rebel.get_boss_data(&p, TS).get("atker").is_some());
        let boss_fiend = boss_rebel.get_boss_fiend_info(&p, TS);
        assert!(boss_fiend.get("boss").and_then(|b| b.get("va_kill_uid")).is_some());
        assert!(boss_fiend.get("atker").and_then(|a| a.get("va_open_envelope")).is_some());
        let (boss_atk, _) = boss_rebel.attack_boss(&mut p, &mut copy_eng, TS).unwrap();
        assert_eq!(boss_atk.get("ret").and_then(DtoValue::as_u32), Some(1));
        assert!(boss_atk.get("atk_hp").and_then(DtoValue::as_u64).unwrap_or(0) > 0);
        assert!(boss_atk.get("br").is_some());
        let fiend_info = boss_rebel.get_fiend_info(TS);
        assert!(fiend_info.get("fiend").and_then(|f| f.get("max_hp")).is_some());
        assert!(fiend_info.get("atker").and_then(|a| a.get("total_atk_hp")).is_some());

        // 5. AwakeCopy, Discover, DevilCopy, SoaringCopy
        let mut awake = AwakeCopyEngine::default();
        assert!(awake.get_info(1001).get("pass_str").is_some());
        let _ = awake.quick_battle(&mut p, 1, &mut copy_eng, TS).unwrap();

        let mut disc = DiscoverEngine::default();
        let disc_info = disc.get_discover(1001, 1);
        assert_eq!(disc_info.get("cur_hp").and_then(DtoValue::as_i64), Some(20));
        assert_eq!(disc_info.get("monster_id").and_then(DtoValue::as_u32), Some(1));
        let disc_atk = disc.attack(&p, 1, &mut copy_eng).unwrap();
        assert!(disc_atk.get("damage").and_then(DtoValue::as_u64).unwrap_or(0) > 0);
        // Stateful mob attack: deducts energy, emits "new" on mob death, spawns Boss 1001 after 10 kills,
        // and stops cleanly with {"energy": 0} when energy is exhausted.
        p.energy = 100;
        let mut kills = 0u32;
        for _ in 0..80 {
            let (ret, _) = disc.attack_mob(&mut p, 1, TS).unwrap();
            if let Some(n) = ret.get("new") {
                kills += 1;
                if n.get("monster_id").and_then(DtoValue::as_u32) == Some(1001) {
                    break;
                }
            }
        }
        assert_eq!(kills, 10, "must spawn city 1 Boss (1001) after 10 mob kills");
        assert!(p.energy < 100, "discover.attack must deduct player energy");
        let (pass_ret, _) = disc.pass(&mut p, 1, TS).unwrap();
        assert_eq!(
            pass_ret.get("new").and_then(|n| n.get("monster_id")).and_then(DtoValue::as_u32),
            Some(1)
        );
        let (rw_ret, _) = disc.receive_pass_reward(&mut p, 1, TS).unwrap();
        assert_eq!(rw_ret.as_str(), Some("ok"));
        p.energy = 0;
        let (no_en, _) = disc.attack_mob(&mut p, 1, TS).unwrap();
        assert_eq!(no_en.get("energy").and_then(DtoValue::as_u32), Some(0));
        disc.patrol(1001, 1, TS).unwrap();
        let _ = disc.receive_patrol_reward(&mut p, 1, TS + 60).unwrap();

        let mut devil = DevilCopyEngine::default();
        assert!(devil.get_info(1001).get("va_copy").is_some());
        let _ = devil.pass(&mut p, 1, &mut copy_eng, TS).unwrap();

        let mut soaring = SoaringCopyEngine::default();
        assert!(soaring.get_info(1001).get("va_copy").is_some());
        let _ = soaring.pass(&mut p, 1, &mut copy_eng, TS).unwrap();
    }

    #[test]
    fn arena_signin_online_dailytask_achievement_and_eatchicken() {
        let mut p = PlayerState::new(1001, "ActivityTester", 201);
        p.level = 50;
        p.vip = 4;
        p.gold = 5_000;
        p.roster.heroes.get_mut(&10_000_001).unwrap().level = 50;
        p.roster
            .heroes
            .get_mut(&10_000_001)
            .unwrap()
            .recalculate_stats();
        let mut copy_eng = CopyCampaignEngine::new();

        // Arena: reward_time, challenge draw/flop + top10/opponents, sweep res, buy_atk_num sync, TM Arena
        let mut arena = ArenaEngine::new();
        let enter = arena.enter_arena(&p);
        assert!(enter
            .get("res")
            .and_then(|r| r.get("reward_time"))
            .and_then(DtoValue::as_u64)
            .is_some());
        for comp in enter
            .get("res")
            .and_then(|r| r.get("top10"))
            .and_then(DtoValue::as_array)
            .unwrap()
        {
            let utid = comp.get("utid").and_then(DtoValue::as_u32).unwrap_or(0);
            assert!((1..=2).contains(&utid), "NPC arena utid must be 1 or 2, got {utid}");
        }
        let (ch_ret, _, _) = arena.challenge(&mut p, 15, &mut copy_eng, TS).unwrap();
        assert!(ch_ret.get("draw").is_some());
        assert!(ch_ret.get("top10").and_then(DtoValue::as_array).is_some());
        let (sw_ret, _) = arena.sweep(&mut p, 14, 3, TS).unwrap();
        assert_eq!(
            sw_ret
                .get("res")
                .and_then(|r| r.get("result"))
                .and_then(DtoValue::as_u32),
            Some(1)
        );
        let _ = arena.buy_atk_num(&mut p, 2, TS).unwrap();
        assert_eq!(
            arena
                .enter_arena(&p)
                .get("buy_num")
                .and_then(DtoValue::as_u32),
            Some(2)
        );
        assert_eq!(
            arena.tm_get_info(&p).get("err").and_then(DtoValue::as_str),
            Some("ok")
        );

        // Sign-In & SuperCheckin & Online
        let mut sign = SignAndOnlineService::default();
        let s0 = sign.get_sign_info(1001, TS);
        assert_eq!(s0.get("level_sign").and_then(DtoValue::as_u32), Some(0));
        assert_eq!(
            s0.get("last_sign_vip_multi").and_then(DtoValue::as_u32),
            Some(0)
        );
        let (s_today, _) = sign.sign_today(&mut p, TS).unwrap();
        assert_eq!(s_today.get("vip_multi").and_then(DtoValue::as_bool), Some(false));
        assert_eq!(
            sign.get_sign_info(1001, TS)
                .get("last_sign_time")
                .and_then(DtoValue::as_u64),
            Some(TS)
        );
        assert!(sign
            .get_super_checkin_info(1001, TS)
            .get("va_sign")
            .is_some());
        let onl = sign.get_online_info(&p);
        assert!(onl.get("va_fetched").and_then(DtoValue::as_array).is_some());

        // DailyTask, Achievement & EatChicken
        let mut dt = DailyTaskEngine::default();
        assert!(dt.get_info(&p).get("dailytask").is_some());
        let _ = dt.receive_task(&mut p, 1, TS).unwrap();
        let _ = dt.receive_active_point(&mut p, 20, TS).unwrap();

        let mut ach = AchievementEngine::default();
        assert!(ach.get_show_achievements(1001).get("achievements").is_some());
        let _ = ach.receive_achievement_prize(&mut p, 1, TS).unwrap();

        let mut chicken = EatChickenService::default();
        assert_eq!(chicken.get_info(1001, TS), DtoValue::Bool(true));
        let exec_before = p.execution;
        let (eat_ret, _) = chicken.eat_chicken(&mut p, TS).unwrap();
        assert_eq!(eat_ret.get("power").and_then(DtoValue::as_u32), Some(50));
        assert_eq!(p.execution, exec_before + 50);
        assert_eq!(chicken.get_info(1001, TS), DtoValue::Bool(false));
    }

    #[test]
    fn m3_engines_export_import_roundtrip_and_online_tier_persistence() {
        let mut p = PlayerState::new(1001, "PersistHero", 1);
        p.level = 80;
        {
            let h = p.roster.heroes.get_mut(&10_000_001).unwrap();
            h.level = 80;
            h.evolve_level = 10;
            h.recalculate_stats();
            h.max_hp = h.max_hp.max(200_000);
            h.cur_hp = h.max_hp;
            h.atk = h.atk.max(40_000);
        }
        p.online_accum_secs = 1_200;

        let mut arena = ArenaEngine::new();
        let mut cp = CopyCampaignEngine::new();
        let _ = arena.challenge(&mut p, 15, &mut cp, TS).unwrap();
        let _ = arena.fetch_challenge_num_reward(&mut p, 1, TS).unwrap();
        let arena_snap = arena.export_player_state(1001).expect("arena snapshot");
        let mut arena2 = ArenaEngine::new();
        arena2.import_player_state(1001, &arena_snap);
        assert_eq!(
            arena2.enter_arena(&p).get("position").and_then(DtoValue::as_u32),
            Some(15)
        );
        assert_eq!(
            arena2.fetch_challenge_num_reward(&mut p, 1, TS),
            Err("already_claimed")
        );

        let mut sign = SignAndOnlineService::default();
        let _ = sign.sign_today(&mut p, TS).unwrap();
        let _ = sign.fetch_online_reward(&mut p, 1, TS).unwrap();
        let sign_snap = sign.export_player_state(1001).expect("sign snapshot");
        let mut sign2 = SignAndOnlineService::default();
        sign2.import_player_state(1001, &sign_snap);
        assert_eq!(
            sign2.fetch_online_reward(&mut p, 1, TS),
            Err("online_tier_already_claimed")
        );
        assert_eq!(
            sign2.get_online_info(&p).get("va_fetched").and_then(DtoValue::as_array).map(|a| a.len()),
            Some(1)
        );

        let mut dt = DailyTaskEngine::default();
        let _ = dt.receive_task(&mut p, 1, TS).unwrap();
        let dt_snap = dt.export_player_state(1001).expect("dt snapshot");
        let mut dt2 = DailyTaskEngine::default();
        dt2.import_player_state(1001, &dt_snap);
        assert_eq!(dt2.receive_task(&mut p, 1, TS), Err("task_already_claimed"));

        let mut ach = AchievementEngine::default();
        let _ = ach.receive_achievement_prize(&mut p, 1, TS).unwrap();
        let ach_snap = ach.export_player_state(1001).expect("ach snapshot");
        let mut ach2 = AchievementEngine::default();
        ach2.import_player_state(1001, &ach_snap);
        assert_eq!(
            ach2.receive_achievement_prize(&mut p, 1, TS),
            Err("achievement_already_claimed")
        );

        let mut chicken = EatChickenService::default();
        let _ = chicken.eat_chicken(&mut p, TS).unwrap();
        let chk_snap = chicken.export_player_state(1001).expect("chicken snapshot");
        let mut chicken2 = EatChickenService::default();
        chicken2.import_player_state(1001, &chk_snap);
        assert_eq!(chicken2.get_info(1001, TS), DtoValue::Bool(false));
    }

    #[test]
    fn rebel_timer_normalization_babel_ids_dota_cap_and_find_back() {
        let mut p = PlayerState::new(2002, "HardenedHero", 1);
        p.level = 50;
        p.gold = 5_000;
        p.copper = 1_000_000;
        p.roster.heroes.get_mut(&10_000_001).unwrap().level = 50;
        p.roster
            .heroes
            .get_mut(&10_000_001)
            .unwrap()
            .recalculate_stats();
        let mut cp = CopyCampaignEngine::new();

        // 1. Rebel timer normalization (`0 <= now_ts - last_recovery_time < 3600`)
        assert_eq!(RebelPlayerState::default().last_recovery_time, 0);
        let mut rebel = WorldBossAndRebelEngine::new();
        let now1 = 1_800_000_000u64;
        let info1 = rebel.get_rebel_info(&p, now1);
        assert_eq!(
            info1.get("last_recovery_time").and_then(DtoValue::as_u64),
            Some(now1)
        );
        // Attack twice -> atk_count drops from 10 to 8, last_recovery_time = now1
        let _ = rebel.attack_rebel(&mut p, 1, 2, &mut cp, now1).unwrap();
        // Advance 2.5 hours (9000s) -> +2 ticks recovered (atk_count = 10), last_recovery_time = now1 + 7200
        let now2 = now1 + 9_000;
        let info2 = rebel.get_rebel_info(&p, now2);
        assert_eq!(info2.get("atk_count").and_then(DtoValue::as_u32), Some(10));
        let lrt2 = info2
            .get("last_recovery_time")
            .and_then(DtoValue::as_u64)
            .unwrap();
        assert!(now2 >= lrt2 && now2 - lrt2 < REBEL_RECOVER_SECS);
        // Advance another 10 hours past Lv50 max (12) -> caps at 12 and sets last_recovery_time = now3
        let now3 = now2 + 36_000;
        let info3 = rebel.get_rebel_info(&p, now3);
        assert_eq!(info3.get("atk_count").and_then(DtoValue::as_u32), Some(12));
        assert_eq!(
            info3.get("last_recovery_time").and_then(DtoValue::as_u64),
            Some(now3)
        );

        // 2. BabelTower valid NPC IDs (`1, 2, 38, 46, 74` in `1..=371`, never `1011/1013/1021`)
        let mut babel = BabelTowerEngine::default();
        let b_info = babel.get_babeltower_info(p.uid, now1);
        let npc_info = b_info
            .get("floorInfo")
            .and_then(|f| f.get("npcInfo"))
            .and_then(DtoValue::as_map)
            .expect("npcInfo map");
        let npcs: Vec<u32> = npc_info
            .values()
            .filter_map(|v| v.get("npc").and_then(DtoValue::as_u32))
            .collect();
        assert_eq!(npcs, vec![1, 2, 38, 46, 74]);

        // 3. DotaTower normal cap 270 vs TimeMachine cap 310
        let mut dota = DotaTowerEngine::default();
        assert!(dota.attack_ext(&p, 270, false, &mut cp).is_ok());
        assert_eq!(
            dota.attack_ext(&p, 271, false, &mut cp).unwrap_err(),
            "invalid_tower_layer"
        );
        assert!(dota.attack_ext(&p, 271, true, &mut cp).is_ok());
        assert!(dota.attack_ext(&p, 310, true, &mut cp).is_ok());
        assert_eq!(
            dota.attack_ext(&p, 311, true, &mut cp).unwrap_err(),
            "invalid_tower_layer"
        );
        // Authentic full squads per floor & mode (Normal / Elite / Purgatory)
        let extract_t2_htids = |dto: &DtoValue| -> Vec<u32> {
            dto.get("battleInfo")
                .and_then(|b| b.get("arrTeam2"))
                .and_then(DtoValue::as_array)
                .and_then(|a| a.first())
                .and_then(|t| t.get("arrHero"))
                .and_then(DtoValue::as_map)
                .map(|hs| {
                    hs.values()
                        .filter_map(|h| h.get("htid").and_then(DtoValue::as_u32))
                        .collect()
                })
                .unwrap_or_default()
        };
        let fl3 = extract_t2_htids(&dota.attack_mode(&p, 0, 3, false, &mut cp).unwrap());
        assert_eq!(fl3.len(), 6);
        assert!(fl3.contains(&18_010_315)); // Trương Giác
        let fl5 = extract_t2_htids(&dota.attack_mode(&p, 0, 5, false, &mut cp).unwrap());
        assert_eq!(fl5, vec![18_010_512]); // Solo BOSS Ma Vương
        let fl10 = extract_t2_htids(&dota.attack_mode(&p, 0, 10, false, &mut cp).unwrap());
        assert_eq!(fl10.len(), 6);
        assert!(fl10.contains(&18_011_015)); // Lữ Bố
        let el1 = extract_t2_htids(&dota.attack_mode(&p, 1, 1, false, &mut cp).unwrap());
        let el2 = extract_t2_htids(&dota.attack_mode(&p, 1, 2, false, &mut cp).unwrap());
        assert_eq!(el1.len(), 5);
        assert!(el1.contains(&18_211_115)); // Tân Hiến Anh
        assert!(el2.contains(&18_220_115)); // Hoa Hùng
        let pg1 = extract_t2_htids(&dota.attack_mode(&p, 2, 1, false, &mut cp).unwrap());
        let pg2 = extract_t2_htids(&dota.attack_mode(&p, 2, 2, false, &mut cp).unwrap());
        assert_eq!(pg1.len(), 6);
        assert!(pg1.contains(&50_000_005));
        assert!(pg2.contains(&50_000_011));

        // 4. FindBackEngine (`recoverReward.*`): Lv29 empty -> Lv30+ seeded, gold/copper recovery & persistence
        let mut fb = FindBackEngine::default();
        p.level = 29;
        assert_eq!(fb.get_info(&p, now1).as_array().unwrap().len(), 0);
        p.level = 50;
        let fb_info = fb.get_info(&p, now1);
        assert_eq!(fb_info.as_array().unwrap().len(), 3);

        // Gold recover id=1 (cost 20 gold -> +700 arena_coin, +70 item 15005)
        let gold_before = p.gold;
        let arena_before = p.arena_coin;
        let (rec1, pushes1) = fb.recover(&mut p, 1, 1, now1).unwrap();
        assert_eq!(rec1.as_str(), Some("ok"));
        assert_eq!(p.gold, gold_before - 20);
        assert_eq!(p.arena_coin, arena_before + 700);
        assert_eq!(p.bag.count_by_tid(15005), 70);
        assert!(pushes1.iter().any(|pk| pk.callback_name == push::BAG_UPDATE));
        assert!(pushes1.iter().any(|pk| pk.callback_name == push::USER_UPDATE));

        // Copper recoverAll [4, 5] (cost 200k copper, 80% rewards incl. COPPER_LEVEL 6 = 800 * 50)
        let copper_before = p.copper;
        let exec_before = p.execution;
        let (rec_all, _) = fb.recover_all(&mut p, 2, &[4, 5], now1).unwrap();
        assert_eq!(rec_all.as_str(), Some("ok"));
        // id=4: 60*0.8 = 48 exec; id=5: 800 arena_coin, 800*50=40_000 copper, 32 item 15005; cost 200_000
        assert_eq!(p.execution, exec_before + 48);
        assert_eq!(p.copper, copper_before - 200_000 + 40_000);
        assert_eq!(p.bag.count_by_tid(15005), 70 + 32);
        assert_eq!(fb.get_info(&p, now1).as_array().unwrap().len(), 0);

        // Export/Import + next-day rollover adds +1 missed day
        let snap = fb.export_player_state(p.uid).expect("fb snapshot");
        let mut fb2 = FindBackEngine::default();
        fb2.import_player_state(p.uid, &snap);
        assert_eq!(fb2.get_info(&p, now1).as_array().unwrap().len(), 0);
        let next_day = fb2.get_info(&p, now1 + 86_400);
        assert_eq!(next_day.as_array().unwrap().len(), 3);
    }

    #[test]
    fn test_copy_sweep_honors_strongh_daily_limit_99_for_100101() {
        let mut p = PlayerState::new(9011, "SweepLimit", 1);
        p.level = 50;
        p.vip = 5;
        p.execution = 5_000;
        p.roster.heroes.get_mut(&10_000_001).unwrap().level = 50;
        p.roster
            .heroes
            .get_mut(&10_000_001)
            .unwrap()
            .recalculate_stats();

        let mut engine = CopyCampaignEngine::new();
        let now = 1_700_000_000u64;
        // First clear stage 100101 once (`pass = 1`), then 98 sweeps bring pass == 99, 100th fails.
        let (pass_ret, _) = engine
            .pass_stage(&mut p, 1001, 100_101, now)
            .expect("initial clear");
        assert_eq!(
            pass_ret.get("battle_result").and_then(DtoValue::as_u32),
            Some(1)
        );

        let (sw_98, _) = engine
            .sweep_stage_ext(&mut p, 1001, 100_101, 98, now + 1, false)
            .expect("98 sweeps up to 99");
        assert!(
            sw_98.as_array().map(|a| a.len() == 98).unwrap_or(false),
            "98 sweeps should return 98 sweep entries"
        );
        let err = engine
            .sweep_stage_ext(&mut p, 1001, 100_101, 1, now + 2, false)
            .expect_err("100th daily attempt should be rejected");
        assert_eq!(err, "attack_limit_reached");
    }

    #[test]
    fn test_build_other_formation_dto_uses_one_based_slots_and_omits_zero() {
        let mut target = PlayerState::new(9012, "OtherFormation", 1);
        target.level = 42;
        target.roster.formation = [10_000_001, 0, 0, 0, 0, 0];

        let mut all_players = BTreeMap::new();
        all_players.insert(target.uid, target.clone());

        let arena = ArenaEngine::new();
        let dto = arena.build_other_formation_dto("9012", &target, &all_players);
        let pos = dto
            .get("position")
            .and_then(DtoValue::as_map)
            .expect("position map");
        assert_eq!(pos.get("1").and_then(DtoValue::as_u64), Some(10_000_001));
        assert!(pos.get("0").is_none());
        for k in ["2", "3", "4", "5", "6"] {
            assert!(pos.get(k).is_none(), "slot {k} must be omitted when 0");
        }
        assert!(dto.get("soulStone").is_some());
        assert!(dto.get("soulJade").is_some());
        assert!(dto.get("topanimal").is_some());

        let bot_dto = arena.build_other_formation_dto("999999", &target, &all_players);
        let bot_pos = bot_dto
            .get("position")
            .and_then(DtoValue::as_map)
            .expect("bot position map");
        assert_eq!(bot_pos.len(), 1);
        assert!(bot_pos.get("1").and_then(DtoValue::as_u64).unwrap_or(0) > 0);
        assert!(bot_pos.get("2").is_none());
    }

    #[test]
    fn test_super_map_engine_march_battle_and_wal_roundtrip() {
        let mut p = PlayerState::new(9014, "SuperMapHero", 1);
        p.guild_id = 77_001;
        p.level = 65;
        p.vip = 4;
        p.gold = 5_000;
        p.roster.heroes.get_mut(&10_000_001).unwrap().level = 65;
        p.roster
            .heroes
            .get_mut(&10_000_001)
            .unwrap()
            .recalculate_stats();

        let mut all_players = BTreeMap::new();
        all_players.insert(p.uid, p.clone());

        let mut copy_eng = CopyCampaignEngine::new();
        let mut sm = SuperMapEngine::default();
        let now = 1_700_000_000u64;
        let enter = sm.user_enter(&p, &all_players, now);
        assert_eq!(enter.0.get("err").and_then(DtoValue::as_u32), Some(0));
        assert!(!enter.1.is_empty());

        let march_ret = sm.march(p.uid, 100_601, now + 1);
        assert_eq!(
            march_ret.0.get("TargetBuildId").and_then(DtoValue::as_u32),
            Some(100_601)
        );

        let battle = sm.challenge(&mut p, 9014, &mut copy_eng, now + 2);
        assert_eq!(battle.0.get("err").and_then(DtoValue::as_u32), Some(0));

        let snap = sm.export_player_state(p.uid).expect("sm snapshot");
        let mut sm2 = SuperMapEngine::default();
        sm2.import_player_state(p.uid, &snap);
        all_players.insert(p.uid, p.clone());
        let logs = sm2.get_guild_battle_log(&p, &all_players);
        assert!(
            logs.get("ret")
                .and_then(|r| r.get("UserBattleLogList"))
                .and_then(DtoValue::as_array)
                .map(|a| !a.is_empty())
                .unwrap_or(false),
            "UserBattleLogList must persist across WAL snapshot: {logs:?}"
        );
    }

    #[test]
    fn test_hero_book_32_htid_filter_and_wal() {
        let mut p = PlayerState::new(9020, "BookHero", 1);
        p.roster.recruit_hero(101, 10, TS);
        p.roster.recruit_hero(1101, 10, TS); // evolved variant not in 32-htid book

        let mut hb = HeroBookEngine::new();
        assert_eq!(hb.activate(&mut p, 1, TS), Err("invalid_htid"));
        assert_eq!(hb.activate(&mut p, 2, TS), Err("invalid_htid"));
        assert_eq!(hb.activate(&mut p, 1101, TS), Err("invalid_htid"));
        // Lv1 player cannot activate Lv10 Tả Từ (402) yet.
        assert_eq!(hb.activate(&mut p, 402, TS), Err("unlock_condition_not_met"));

        let info0 = hb.get_info(&p);
        let map0 = info0.as_map().expect("heroBook map");
        assert!(map0.get("1").is_none(), "protagonist 1 must be excluded");
        assert!(map0.get("1101").is_none(), "non-book htid must be excluded");
        assert_eq!(map0.len(), 32, "all 32 unlockable TM heroes must be listed");
        assert_eq!(map0.get("101").and_then(DtoValue::as_u32), Some(1));
        assert_eq!(map0.get("402").and_then(DtoValue::as_u32), Some(0));

        // Activating already-owned 101 marks it activated without duplicating the hero.
        let hero_count_before = p.roster.heroes.len();
        let (ret_101, pushes_101) = hb.activate(&mut p, 101, TS).expect("activate 101");
        assert_eq!(ret_101, DtoValue::from("ok"));
        assert!(pushes_101.is_empty());
        assert_eq!(p.roster.heroes.len(), hero_count_before);

        // Reaching Lv10 unlocks Tả Từ (402) to status 1; activating grants the hero + push.
        p.level = 10;
        assert_eq!(
            hb.get_info(&p).as_map().and_then(|m| m.get("402")).and_then(DtoValue::as_u32),
            Some(1)
        );
        let notify = hb
            .collect_newly_unlockable_push(&p, TS)
            .expect("should emit re.tmHeroBook.notify");
        assert_eq!(notify.callback_name, "re.tmHeroBook.notify");
        assert_eq!(
            notify.ret.as_map().and_then(|m| m.get("402")).and_then(DtoValue::as_u32),
            Some(1)
        );
        let (ret_402, pushes_402) = hb.activate(&mut p, 402, TS).expect("activate 402");
        assert_eq!(ret_402, DtoValue::from("ok"));
        assert_eq!(pushes_402.len(), 1);
        assert_eq!(pushes_402[0].callback_name, "re.hero.new");
        assert!(p.roster.heroes.values().any(|h| h.htid == 402));
        assert_eq!(
            hb.get_info(&p).as_map().and_then(|m| m.get("402")).and_then(DtoValue::as_u32),
            Some(2)
        );

        let snap = hb.export_player_state(p.uid).expect("heroBook snap");
        let mut hb2 = HeroBookEngine::new();
        hb2.import_player_state(p.uid, &snap);
        assert_eq!(
            hb2.get_info(&p).as_map().and_then(|m| m.get("101")).and_then(DtoValue::as_u32),
            Some(2)
        );
        assert_eq!(
            hb2.get_info(&p).as_map().and_then(|m| m.get("402")).and_then(DtoValue::as_u32),
            Some(2)
        );
    }

    #[test]
    fn test_copy_campaign_main_vs_tm_isolation_and_wal_roundtrip() {
        let mut p = PlayerState::new(9021, "IsoHero", 1);
        p.execution = 2_000;
        p.level = 80;
        p.roster.heroes.get_mut(&10_000_001).unwrap().level = 80;
        p.roster.heroes.get_mut(&10_000_001).unwrap().recalculate_stats();

        let mut copy = CopyCampaignEngine::new();
        assert!(copy.attack_stage(&p, 1001, 100101, false).is_ok());
        assert!(copy.pass_stage(&mut p, 1001, 100101, TS).is_ok());
        assert!(copy.sweep_stage_ext(&mut p, 1001, 100101, 98, TS, false).is_ok());
        assert_eq!(
            copy.sweep_stage_ext(&mut p, 1001, 100101, 1, TS, false).unwrap_err(),
            "attack_limit_reached"
        );

        // TM copy must remain completely clean (`0` stars, `0` attacks, `99` remaining)
        assert_eq!(copy.player_copy_star_summary(p.uid, false).0, 3);
        assert_eq!(copy.player_copy_star_summary(p.uid, true), (0, 0, 0));
        assert_eq!(copy.max_tm_copy_stage_id(p.uid), 0);
        let tm_chap = copy.get_chapter_ext(p.uid, 1001, true);
        assert_eq!(tm_chap.get("score").and_then(DtoValue::as_u32), Some(0));

        // Now clear a TM stage independently
        assert!(copy.attack_tm_stage(&p, 1001, 100101).is_ok());
        assert!(copy.pass_tm_stage(&mut p, 1001, 100101, TS).is_ok());
        assert_eq!(copy.player_copy_star_summary(p.uid, true).0, 3);
        assert_eq!(copy.max_tm_copy_stage_id(p.uid), 100101);

        // Export & import WAL preserves both Main `"1"` and TM `"tm"."1"` without cross-bleed
        let exported = copy.export_player_progress(p.uid);
        assert!(exported.get("1").is_some());
        assert!(exported.get("tm").and_then(|t| t.get("1")).is_some());

        let mut copy2 = CopyCampaignEngine::new();
        copy2.import_player_progress(p.uid, &exported);
        assert_eq!(copy2.player_copy_star_summary(p.uid, false).0, 3);
        assert_eq!(copy2.player_copy_star_summary(p.uid, true).0, 3);
        assert_eq!(copy2.max_tm_copy_stage_id(p.uid), 100101);
        let main_rec = copy2
            .get_chapter_ext(p.uid, 1001, false)
            .get("va_copy_info")
            .and_then(|v| v.get("100101"))
            .and_then(|s| s.get("pass"))
            .and_then(DtoValue::as_u32);
        let tm_rec = copy2
            .get_chapter_ext(p.uid, 1001, true)
            .get("va_copy_info")
            .and_then(|v| v.get("100101"))
            .and_then(|s| s.get("pass"))
            .and_then(DtoValue::as_u32);
        assert_eq!(main_rec, Some(99));
        assert_eq!(tm_rec, Some(1));
    }

    #[test]
    fn test_cross_guild_lifecycle_and_wal_roundtrip() {
        use crate::cross_guild::CrossGuildEngine;
        let mut p1 = PlayerState::new(9030, "GuildBoss", 1);
        p1.copper = 600_000_000;
        let p2 = PlayerState::new(9031, "Applicant", 2);

        let mut all_players = BTreeMap::new();
        all_players.insert(p1.uid, p1.clone());
        all_players.insert(p2.uid, p2.clone());

        let mut cg = CrossGuildEngine::new();
        // Seeded NPC guild 10_001 is present
        let list0 = cg.get_guild_list(p2.uid, 0, 10, None, &all_players);
        assert_eq!(list0.get("count").and_then(DtoValue::as_u32), Some(1));
        assert_eq!(cg.apply_guild(&p2, 10_001, TS), DtoValue::from("ok"));
        assert_eq!(cg.cancel_apply(p2.uid, 10_001), DtoValue::from("ok"));

        // Create player guild
        let (cr, _) = cg.create_guild(&mut p1, "LongHổ", TS).expect("create");
        assert_eq!(cr.get("ret").and_then(DtoValue::as_str), Some("ok"));
        assert_eq!(p1.copper, 100_000_000);
        let gid = p1.cross_guild_id;
        assert!(gid > 10_001);

        all_players.insert(p1.uid, p1.clone());
        assert_eq!(cg.apply_guild(&p2, gid, TS), DtoValue::from("ok"));
        let apply_list = cg.get_guild_apply_list(p1.uid, 0, 10);
        assert_eq!(apply_list.get("count").and_then(DtoValue::as_u32), Some(1));
        let (agree_res, _) = cg.agree_apply(p1.uid, 1, &mut all_players, TS + 1);
        assert_eq!(agree_res, DtoValue::from("ok"));

        let (sign_res, _) = cg.sign(&mut p1, TS + 2).expect("sign");
        assert_eq!(sign_res, DtoValue::from("ok"));
        assert_eq!(cg.sign(&mut p1, TS + 2).expect("signed").0, DtoValue::from("signed"));
        assert_eq!(cg.modify_post(p1.uid, "Notice!"), DtoValue::from("ok"));
        assert_eq!(cg.modify_slogan(p1.uid, "Slogan!"), DtoValue::from("ok"));
        assert_eq!(cg.modify_qq(p1.uid, "123456"), DtoValue::from("ok"));
        assert_eq!(cg.modify_icon(p1.uid, 2), DtoValue::from("ok"));

        let snap1 = cg.export_player_state(p1.uid).expect("p1 cg snap");
        let snap2 = cg.export_player_state(p2.uid).expect("p2 cg snap");
        let mut cg2 = CrossGuildEngine::new();
        cg2.import_player_state(p1.uid, &snap1);
        cg2.import_player_state(p2.uid, &snap2);
        let ginfo = cg2.get_guild_info(p1.uid, &all_players, TS + 2);
        assert_eq!(ginfo.get("guild_name").and_then(DtoValue::as_str), Some("LongHổ"));
        assert_eq!(ginfo.get("member_num").and_then(DtoValue::as_u32), Some(2));
        assert_eq!(ginfo.get("qq").and_then(DtoValue::as_str), Some("123456"));

        let mut p2_mut = all_players.get(&p2.uid).cloned().unwrap();
        assert_eq!(cg2.quit_guild(&mut p2_mut, &mut all_players, TS + 3), DtoValue::from("ok"));
        assert_eq!(cg2.dismiss(p1.uid, &mut all_players, TS + 4), DtoValue::from("ok"));
        assert_eq!(
            cg2.get_guild_info(p1.uid, &all_players, TS + 4),
            DtoValue::from("not_In_Guild")
        );
    }

    #[test]
    fn test_build_other_formation_dto_uses_property_key_names() {
        let p = PlayerState::new(9101, "FormCheck", 1);
        let mut all_players = BTreeMap::new();
        all_players.insert(p.uid, p.clone());
        let arena = ArenaEngine::new();
        let dto = arena.build_other_formation_dto(&p.uid.to_string(), &p, &all_players);
        let all_heros = dto.get("allHeros").and_then(DtoValue::as_map).unwrap();
        assert!(!all_heros.is_empty());
        for hero_val in all_heros.values() {
            let attr = hero_val.get("heroAttr").and_then(DtoValue::as_map).unwrap();
            assert!(attr.get("hpBase").and_then(DtoValue::as_u64).is_some());
            assert!(attr.get("meleeDefBase").and_then(DtoValue::as_u64).is_some());
            assert!(attr.get("magicDefBase").and_then(DtoValue::as_u64).is_some());
            assert!(attr.get("generalAtkBase").and_then(DtoValue::as_u64).is_some());
            for legacy in ["1", "4", "5", "9"] {
                assert!(attr.get(legacy).is_none(), "legacy key {legacy} must not exist");
            }
        }
    }

    #[test]
    fn test_cross_guild_world_state_and_stale_member_seq_guard() {
        use crate::cross_guild::CrossGuildEngine;
        let mut p1 = PlayerState::new(9201, "Leader", 1);
        p1.copper = 600_000_000;
        p1.server_id = "game2900162".into();
        let p2 = PlayerState::new(9202, "Member", 2);
        let p3 = PlayerState::new(9203, "Applicant", 1);

        let mut all_players = BTreeMap::new();
        all_players.insert(p1.uid, p1.clone());
        all_players.insert(p2.uid, p2.clone());
        all_players.insert(p3.uid, p3.clone());

        let mut cg = CrossGuildEngine::new();
        cg.create_guild(&mut p1, "InitG", TS).unwrap();
        let gid = p1.cross_guild_id;
        assert_eq!(cg.apply_guild(&p2, gid, TS), DtoValue::from("ok"));
        assert_eq!(cg.agree_apply(p1.uid, 1, &mut all_players, TS + 1).0, DtoValue::from("ok"));

        // Capture stale snapshot for p2 BEFORE p1 modifies guild metadata
        let stale_p2 = cg.export_player_state(p2.uid).unwrap();

        assert_eq!(cg.modify_post(p1.uid, "UpdatedPost"), DtoValue::from("ok"));
        assert_eq!(cg.modify_slogan(p1.uid, "UpdatedSlog"), DtoValue::from("ok"));
        assert_eq!(cg.modify_icon(p1.uid, 5), DtoValue::from("ok"));
        assert_eq!(cg.modify_name(&mut p1, "NewG", "000000", TS + 2).0, DtoValue::from("ok"));
        assert_eq!(
            cg.tech_level_up(p1.uid, 1).get("level").and_then(DtoValue::as_u32),
            Some(1)
        );
        assert_eq!(cg.apply_guild(&p3, gid, TS + 3), DtoValue::from("ok"));

        // Per-player import with stale p2 imported AFTER fresh p1 must NOT clobber NewG
        let fresh_p1 = cg.export_player_state(p1.uid).unwrap();
        let mut cg_seq = CrossGuildEngine::new();
        cg_seq.import_player_state(p1.uid, &fresh_p1);
        cg_seq.import_player_state(p2.uid, &stale_p2);
        let info_seq = cg_seq.get_guild_info(p2.uid, &all_players, TS + 4);
        assert_eq!(info_seq.get("guild_name").and_then(DtoValue::as_str), Some("NewG"));
        assert_eq!(info_seq.get("post").and_then(DtoValue::as_str), Some("UpdatedPost"));
        assert_eq!(info_seq.get("guild_icon").and_then(DtoValue::as_u32), Some(5));
        assert_eq!(cg_seq.get_tech_info(p1.uid).get("1").and_then(|v| v.get("level")).and_then(DtoValue::as_u32), Some(1));

        // World-state roundtrip preserves dynamics, tech_levels, and pending applies
        let world_snap = cg.export_world_state();
        let mut cg_world = CrossGuildEngine::new();
        cg_world.import_world_state(&world_snap);
        assert_eq!(cg_world.get_guild_apply_list(p1.uid, 0, 10).get("count").and_then(DtoValue::as_u32), Some(1));
        let dyns = cg_world.get_dynamic_list(p1.uid);
        assert!(dyns.as_array().is_some_and(|a| !a.is_empty()));
        assert_eq!(
            cg_world.get_tech_info(p1.uid).get("1").and_then(|v| v.get("level")).and_then(DtoValue::as_u32),
            Some(1)
        );
        assert_eq!(cg_world.dismiss(p1.uid, &mut all_players, TS + 5), DtoValue::from("ok"));
        let world_after_dismiss = cg_world.export_world_state();
        let mut cg_after_dismiss = CrossGuildEngine::new();
        cg_after_dismiss.import_world_state(&world_after_dismiss);
        assert_eq!(
            cg_after_dismiss.get_guild_info(p2.uid, &all_players, TS + 6),
            DtoValue::from("not_In_Guild")
        );
    }

    #[test]
    fn test_copy_progression_gates_reject_locked_stages_and_chapters() {
        let mut p = PlayerState::new(9201, "GateHero", 1);
        p.execution = 500;
        p.level = 50;
        p.roster.heroes.get_mut(&10_000_001).unwrap().level = 50;
        p.roster.heroes.get_mut(&10_000_001).unwrap().recalculate_stats();

        let mut copy = CopyCampaignEngine::new();
        assert_eq!(
            copy.attack_stage(&p, 1001, 100102, false).unwrap_err(),
            "stage_locked"
        );
        assert_eq!(
            copy.pass_stage(&mut p, 1001, 100102, TS).unwrap_err(),
            "stage_locked"
        );
        assert_eq!(
            copy.attack_stage(&p, 1002, 100201, false).unwrap_err(),
            "chapter_locked"
        );
        assert_eq!(
            copy.pass_stage(&mut p, 1002, 100201, TS).unwrap_err(),
            "chapter_locked"
        );
        // Inspecting chapter 1002 via get_chapter must NOT unlock 1002
        let _ = copy.get_chapter(p.uid, 1002);
        assert_eq!(
            copy.attack_stage(&p, 1002, 100201, false).unwrap_err(),
            "chapter_locked"
        );

        // Sequential clear through 100106 unlocks 100201
        for st in [100101, 100102, 100103, 100105, 100106] {
            assert!(copy.attack_stage(&p, 1001, st, false).is_ok());
            assert!(copy.pass_stage(&mut p, 1001, st, TS).is_ok());
        }
        assert!(copy.attack_stage(&p, 1002, 100201, false).is_ok());
        assert!(copy.pass_stage(&mut p, 1002, 100201, TS).is_ok());
    }

    #[test]
    fn test_copy_sweep_triggers_level_up_matching_copy_pass() {
        let curve = gserver_data::exp_curve_by_id(1).expect("protagonist exp curve 1");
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
        assert!(copy.attack_stage(&p, 1001, 100101, false).is_ok());
        assert!(copy.pass_stage(&mut p, 1001, 100101, TS).is_ok());
        // After 1 pass at lv=11, cumulative exp increases by 660.
        let exp_after_one = base_exp_11 + 660;
        let lv_after_one = curve.level_from_total_exp(exp_after_one, 11).min(200);
        assert_eq!(p.level, lv_after_one);
        assert_eq!(p.exp, exp_after_one);
        assert_eq!(p.roster.heroes[&main_hid].exp, exp_after_one);

        // Build an identical shadow player and run 10 manual copy.pass calls to assert exact parity.
        let mut p_pass = p.clone();
        let mut copy_pass = CopyCampaignEngine::new();
        assert!(copy_pass.attack_stage(&p_pass, 1001, 100101, false).is_ok());
        assert!(copy_pass.pass_stage(&mut p_pass, 1001, 100101, TS).is_ok());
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
            assert!(copy_pass.attack_stage(&p_pass, 1001, 100101, false).is_ok());
            assert!(copy_pass.pass_stage(&mut p_pass, 1001, 100101, TS + 1 + i).is_ok());
        }

        // 10 sweeps should advance level & cumulative EXP matching 10 pass_stage calls.
        let (sweep_ret, pushes) = copy.sweep_stage_ext(&mut p, 1001, 100101, 10, TS + 1, false).unwrap();
        assert_eq!(sweep_ret.as_array().unwrap().len(), 10);
        let expected_exp = p_pass.exp;
        let expected_lv = curve.level_from_total_exp(expected_exp, lv_after_one).min(200);
        assert!(p.level > 11, "sweep must advance level past 11, got {}", p.level);
        assert_eq!(p.level, expected_lv);
        assert_eq!(p.exp, expected_exp);
        assert_eq!(p.level, p_pass.level);
        assert_eq!(p.exp, p_pass.exp);
        assert_eq!(p.roster.heroes[&main_hid].level, expected_lv);
        assert_eq!(p.roster.heroes[&main_hid].exp, expected_exp);
        assert!(p.fight_force() > ff_before);

        let user_push = pushes
            .iter()
            .find(|pk| pk.callback_name == "user.updateUser")
            .expect("user.updateUser push");
        assert_eq!(user_push.ret.get("level").and_then(DtoValue::as_u32), Some(expected_lv));
        assert_eq!(user_push.ret.get("exp").and_then(DtoValue::as_u64), Some(expected_exp));
        assert!(user_push.ret.get("fight_force").and_then(DtoValue::as_u64).unwrap() > ff_before);
    }

    #[test]
    fn cb1_copy_pass_tm_pass_and_ecopy_pass_reject_stale_pending_when_exec_or_daily_cap_exhausted() {
        // 1. copy.attack -> drain execution to 0 -> copy.pass rejected without mutating state
        let mut p = PlayerState::new(9301, "Cb1Hero", 1);
        p.level = 30;
        p.execution = 6;
        p.roster.heroes.get_mut(&10_000_001).unwrap().level = 30;
        p.roster
            .heroes
            .get_mut(&10_000_001)
            .unwrap()
            .recalculate_stats();
        let mut copy = CopyCampaignEngine::new();
        assert!(copy.attack_stage(&p, 1001, 100101, false).is_ok());
        p.execution = 0;
        assert_eq!(
            copy.pass_stage(&mut p, 1001, 100101, TS).unwrap_err(),
            "not_enough_execution"
        );
        assert_eq!(p.execution, 0);
        // Pending battle was preserved (not consumed by rejected pass); restoring exec lets pass finish.
        let stage_exec = CopyCampaignEngine::exec_cost_for_stage(1001, 100101, false);
        p.execution = stage_exec;
        assert!(copy.pass_stage(&mut p, 1001, 100101, TS + 1).is_ok());
        assert_eq!(p.execution, 0);

        // 2. copy.attack -> sweep exhausts daily cap -> copy.pass rejected
        p.execution = 200;
        let cap_100102 = CopyCampaignEngine::max_daily_attacks_for_stage(1001, 100102, false);
        assert!(cap_100102 >= 2);
        // Clear 100102 once (3 stars), then run up to cap - 1
        assert!(copy.attack_stage(&p, 1001, 100102, false).is_ok());
        assert!(copy.pass_stage(&mut p, 1001, 100102, TS + 2).is_ok());
        if cap_100102 > 2 {
            assert!(copy
                .sweep_stage(&mut p, 1001, 100102, cap_100102 - 2, TS + 3)
                .is_ok());
        }
        // At cap - 1: start pending battle, then drain last attempt via sweep
        assert!(copy.attack_stage(&p, 1001, 100102, false).is_ok());
        assert!(copy.sweep_stage(&mut p, 1001, 100102, 1, TS + 4).is_ok());
        assert_eq!(
            copy.pass_stage(&mut p, 1001, 100102, TS + 5).unwrap_err(),
            "attack_limit_reached"
        );
        let ch = copy.get_chapter(p.uid, 1001);
        assert_eq!(
            ch.get("va_copy_info")
                .and_then(|m| m.get("100102"))
                .and_then(|s| s.get("pass"))
                .and_then(DtoValue::as_u32),
            Some(cap_100102)
        );

        // 3. timeMachineCopy.attack -> drain execution / daily cap -> timeMachineCopy.pass rejected
        p.execution = 6;
        assert!(copy.attack_tm_stage(&p, 1001, 100101).is_ok());
        p.execution = 0;
        assert_eq!(
            copy.pass_tm_stage(&mut p, 1001, 100101, TS + 6).unwrap_err(),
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
        assert!(copy.attack_tm_stage(&p, 1001, 100101).is_ok());
        assert!(copy
            .sweep_stage_ext(&mut p, 1001, 100101, 1, TS + 9, true)
            .is_ok());
        assert_eq!(
            copy.pass_tm_stage(&mut p, 1001, 100101, TS + 10).unwrap_err(),
            "attack_limit_reached"
        );

        // 4. ecopy.attack -> drain execution / daily cap -> ecopy.pass rejected
        if let Some(h) = p.roster.heroes.get_mut(&10_000_001) {
            h.max_hp = h.max_hp.max(500_000);
            h.cur_hp = h.max_hp;
            h.atk = h.atk.max(50_000);
        }
        p.execution = 12;
        assert!(EliteCopyEngine::attack(&mut copy, &p, 2001, 200101).is_ok());
        p.execution = 5; // < 12
        assert_eq!(
            EliteCopyEngine::pass(&mut copy, &mut p, 2001, 200101, TS + 11).unwrap_err(),
            "not_enough_execution"
        );
        p.execution = 200;
        assert!(EliteCopyEngine::pass(&mut copy, &mut p, 2001, 200101, TS + 12).is_ok());
        let elite_cap = CopyCampaignEngine::max_daily_attacks_for_stage(2001, 200101, false);
        if elite_cap > 2 {
            assert!(EliteCopyEngine::sweep(&mut copy, &mut p, 2001, 200101, elite_cap - 2, TS + 13).is_ok());
        }
        assert!(EliteCopyEngine::attack(&mut copy, &p, 2001, 200101).is_ok());
        assert!(EliteCopyEngine::sweep(&mut copy, &mut p, 2001, 200101, 1, TS + 14).is_ok());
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
    fn cb3_arena_challenge_and_sweep_enforce_daily_limit_until_bought() {
        let mut p = PlayerState::new(9303, "ArenaCapTester", 201);
        p.level = 50;
        p.gold = 1_000;
        p.roster.heroes.get_mut(&10_000_001).unwrap().level = 50;
        p.roster
            .heroes
            .get_mut(&10_000_001)
            .unwrap()
            .recalculate_stats();
        let mut copy = CopyCampaignEngine::new();
        let mut arena = ArenaEngine::new();

        // Exhaust 18 of 20 free daily attempts via challenge, then 3-sweep must be rejected cleanly
        let mut my_pos = arena
            .enter_arena(&p)
            .get("position")
            .and_then(DtoValue::as_u32)
            .unwrap();
        for _ in 0..18 {
            let target = if my_pos == 1 { 2 } else { my_pos - 1 };
            let (ch_ret, _, _) = arena.challenge(&mut p, target, &mut copy, TS).unwrap();
            my_pos = ch_ret
                .get("position")
                .and_then(DtoValue::as_u32)
                .unwrap_or(my_pos);
        }
        let sweep_target = if my_pos == 1 { 2 } else { my_pos - 1 };
        assert_eq!(
            arena.sweep(&mut p, sweep_target, 3, TS).unwrap_err(),
            "attack_limit_reached"
        );
        // 2-sweep consumes remaining 2 free attempts (20/20)
        assert!(arena.sweep(&mut p, sweep_target, 2, TS).is_ok());
        // 21st challenge and 1-sweep both fail until extra times are bought
        assert_eq!(
            arena.challenge(&mut p, sweep_target, &mut copy, TS).unwrap_err(),
            "attack_limit_reached"
        );
        assert_eq!(
            arena.sweep(&mut p, sweep_target, 1, TS).unwrap_err(),
            "attack_limit_reached"
        );

        // Buying 1 extra pack grants exactly 5 more challenges (`arena.db` buy_times = 5)
        let (buy_ret, _) = arena.buy_atk_num(&mut p, 1, TS).unwrap();
        assert_eq!(buy_ret.get("buy_num").and_then(DtoValue::as_u32), Some(1));
        for _ in 0..5 {
            let target = if my_pos == 1 { 2 } else { my_pos - 1 };
            let (ch_ret, _, _) = arena.challenge(&mut p, target, &mut copy, TS).unwrap();
            my_pos = ch_ret
                .get("position")
                .and_then(DtoValue::as_u32)
                .unwrap_or(my_pos);
        }
        let over_target = if my_pos == 1 { 2 } else { my_pos - 1 };
        assert_eq!(
            arena.challenge(&mut p, over_target, &mut copy, TS).unwrap_err(),
            "attack_limit_reached"
        );

        // DevilCopy / SoaringCopy reject re-clearing an already-cleared stage in the same chapter
        // Give test hero endgame stats so DevilCopy/SoaringCopy Stage 1 battle succeeds against real monster.db boss
        if let Some(h) = p.roster.heroes.get_mut(&10_000_001) {
            h.max_hp = h.max_hp.max(5_000_000_000);
            h.cur_hp = h.max_hp;
            h.atk = h.atk.max(500_000_000);
        }
        let mut devil = DevilCopyEngine::default();
        assert!(devil.pass(&mut p, 1, &mut copy, TS).is_ok());
        assert_eq!(
            devil.pass(&mut p, 1, &mut copy, TS).unwrap_err(),
            "stage_already_cleared"
        );
        let mut soaring = SoaringCopyEngine::default();
        assert!(soaring.pass(&mut p, 1, &mut copy, TS).is_ok());
        assert_eq!(
            soaring.pass(&mut p, 1, &mut copy, TS).unwrap_err(),
            "stage_already_cleared"
        );
    }

    #[test]
    fn rem2_reset_atk_num_and_copy_box_reject_invalid_stage_before_gold_and_rem1_atomicity() {
        let mut copy = CopyCampaignEngine::default();
        let mut p = PlayerState::new(777, "CopyTester", 1);
        p.gold = 50_000;
        p.vip = 10;

        for (cid, sid, is_tm) in [(0, 0, false), (1001, 0, false), (1001, 999_999, true)] {
            assert_eq!(
                copy.reset_attack_count_ext(&mut p, cid, sid, TS, is_tm).unwrap_err(),
                "invalid_copy_stage"
            );
            assert_eq!(p.gold, 50_000);
        }
        assert_eq!(
            EliteCopyEngine::reset(&mut copy, &mut p, 2001, 0, TS).unwrap_err(),
            "invalid_copy_stage"
        );
        assert_eq!(p.gold, 50_000);
        assert_eq!(
            copy.fetch_chapter_prize_ext(&mut p, 0, 1, TS, false).unwrap_err(),
            "invalid_copy_stage"
        );
        assert_eq!(
            copy.fetch_stage_box_reward_ext(&mut p, 1001, 0, TS, false).unwrap_err(),
            "invalid_copy_stage"
        );
        assert_eq!(
            copy.battle_fail_ext(p.uid, 1001, 0, false).unwrap_err(),
            "invalid_copy_stage"
        );

        // REM-1 atomicity on bag_full for SignAndOnlineService and TmTreasureBoxEngine
        assert!(p.bag.add_item(19_178, 5, TS).is_ok());
        for cat in crate::player::BagCategory::ALL {
            p.bag.grid_max.insert(cat, if cat == crate::player::BagCategory::Item { 1 } else { 0 });
        }
        let gold_before = p.gold;
        let key_before = p.bag.count_by_tid(19_178);

        let mut tm_box = TmTreasureBoxEngine::default();
        assert_eq!(tm_box.open_box(&mut p, 1, Some(1), TS).unwrap_err(), "bag_full");
        assert_eq!(p.gold, gold_before);
        assert_eq!(p.bag.count_by_tid(19_178), key_before);
        assert_eq!(tm_box.boxes.get(&p.uid).map_or(0, |v| v[0].1), 0);

        let mut sign = SignAndOnlineService::default();
        assert!(sign.sign_today(&mut p, TS).is_ok());
        let gold_after_sign = p.gold;
        assert_eq!(sign.gain_acc_sign_reward(&mut p, 1, TS).unwrap_err(), "bag_full");
        assert!(sign.acc_sign_claimed.get(&p.uid).is_none_or(|s| s.is_empty()));
        assert_eq!(p.gold, gold_after_sign);

        assert_eq!(sign.super_checkin_fetch_reward(&mut p, TS).unwrap_err(), "bag_full");
        assert_eq!(sign.super_checkin_acc.get(&p.uid).copied().unwrap_or(0), 0);
        assert_eq!(p.gold, gold_after_sign);
    }

    #[test]
    fn rem5_daily_copy_pass_and_sweep_are_atomic_on_bag_full() {
        let mut copy = CopyCampaignEngine::default();
        let mut daily = DailyCopyEngine::default();
        let mut p = PlayerState::new(888, "DailyCopyAtomicTester", 1);
        p.level = 50;
        p.gold = 50_000;

        // Fill Treasure sub-bag to 200/200 (matching live `bridge.rs` `Treasure` capacity = 200)
        p.bag
            .grid_max
            .insert(crate::player::BagCategory::Treasure, 200);
        assert!(p.bag.add_item(181_002, 200, TS).is_ok());
        assert!(p.bag.is_category_full(crate::player::BagCategory::Treasure));

        // Path A1: `copy_daily.pass` on first clear (`copy_type=3, point=301`) -> `bag_full`
        assert!(daily.attack(&p, 3, 301, &mut copy).is_ok());
        assert!(daily.pending.contains_key(&p.uid));
        let info_before = daily.get_info(p.uid, Some(3));
        assert_eq!(info_before.get("last_num").and_then(DtoValue::as_u32), Some(2));
        assert_eq!(
            info_before.get("pass").and_then(DtoValue::as_array).map(<[_]>::len),
            Some(0)
        );

        assert_eq!(daily.pass(&mut p, 3, 301, TS).unwrap_err(), "bag_full");
        assert!(
            daily.pending.contains_key(&p.uid),
            "pending must remain intact after bag_full"
        );
        let info_after_fail = daily.get_info(p.uid, Some(3));
        assert_eq!(
            info_after_fail.get("last_num").and_then(DtoValue::as_u32),
            Some(2),
            "last_num must not drop on bag_full"
        );
        assert_eq!(
            info_after_fail.get("pass").and_then(DtoValue::as_array).map(<[_]>::len),
            Some(0),
            "passed_points must not be marked on bag_full"
        );

        // Free 1 treasure slot -> first clear succeeds cleanly
        let (t_start, t_end) = crate::player::BagCategory::Treasure.gid_range();
        let freed_gid = *p
            .bag
            .slots
            .range(t_start..=t_end)
            .next()
            .expect("has treasure")
            .0;
        p.bag.slots.remove(&freed_gid);
        let (pass_ok, _) = daily.pass(&mut p, 3, 301, TS).expect("pass after freeing 1 slot");
        assert_eq!(pass_ok.get("last_num").and_then(DtoValue::as_u32), Some(2));
        assert!(!daily.pending.contains_key(&p.uid));

        // `pass` added 1x 181_001 into the freed slot, so `Treasure` is back at 200/200;
        // test replay `pass` + `sweep`
        assert!(daily.attack(&p, 3, 301, &mut copy).is_ok());
        assert_eq!(daily.pass(&mut p, 3, 301, TS).unwrap_err(), "bag_full");
        assert!(daily.pending.contains_key(&p.uid));
        assert_eq!(
            daily.get_info(p.uid, Some(3)).get("last_num").and_then(DtoValue::as_u32),
            Some(2)
        );

        // Path B: `sweep` on 200/200 full treasure bag preserves `last_num == 2`
        assert_eq!(daily.sweep(&mut p, 3, 301, TS).unwrap_err(), "bag_full");
        assert_eq!(
            daily.get_info(p.uid, Some(3)).get("last_num").and_then(DtoValue::as_u32),
            Some(2)
        );

        // Free 1 slot -> sweep succeeds and decrements `last_num` 2 -> 1
        let freed_gid2 = *p
            .bag
            .slots
            .range(t_start..=t_end)
            .next()
            .expect("has treasure")
            .0;
        p.bag.slots.remove(&freed_gid2);
        let (sweep_ok, _) = daily.sweep(&mut p, 3, 301, TS).expect("sweep after freeing 1 slot");
        assert_eq!(sweep_ok.get("last_num").and_then(DtoValue::as_u32), Some(1));
    }

    #[test]
    fn rem5_all_battle_copy_siblings_are_atomic_on_bag_full() {
        let mut copy = CopyCampaignEngine::default();
        let mut p = PlayerState::new(889, "SiblingAtomicTester", 1);
        p.level = 60;
        p.gold = 50_000;
        p.online_accum_secs = 20_000;

        // Seed 2x 19_186 in Item bag and lock Item grid_max = 1 so consuming 1x still leaves the slot occupied
        // and adding 10_015 fails with `bag_full`
        assert!(p.bag.add_item(19_186, 2, TS).is_ok());
        for cat in crate::player::BagCategory::ALL {
            p.bag
                .grid_max
                .insert(cat, if cat == crate::player::BagCategory::Item { 1 } else { 0 });
        }

        // 1. CopyCampaignEngine::fetch_fresher_reward
        assert_eq!(copy.fetch_fresher_reward(&mut p, TS).unwrap_err(), "bag_full");
        assert_eq!(copy.fresher_reward_index.get(&p.uid).copied().unwrap_or(0), 0);

        // 2. DotaTowerEngine::{pass, open_box_ext, quick_sweep, one_key_sweep_normal_tower}
        let mut dota = DotaTowerEngine::default();
        assert_eq!(dota.pass(&mut p, 0, 5, true, TS).unwrap_err(), "bag_full");
        assert!(!dota.players.contains_key(&p.uid));
        assert_eq!(dota.open_box_ext(&mut p, false, TS).unwrap_err(), "bag_full");
        assert!(!dota.players.contains_key(&p.uid));
        dota.players.entry(p.uid).or_default().normal_max_layer = 5;
        assert_eq!(dota.quick_sweep(&mut p, false, TS).unwrap_err(), "bag_full");
        assert_eq!(dota.players[&p.uid].normal_layer, 0);
        assert_eq!(
            dota.one_key_sweep_normal_tower(&mut p, true, TS).unwrap_err(),
            "bag_full"
        );
        assert_eq!(dota.players[&p.uid].normal_layer, 0);

        // 3. AwakeCopyEngine::quick_battle
        let mut awake = AwakeCopyEngine::default();
        assert_eq!(awake.quick_battle(&mut p, 1, &mut copy, TS).unwrap_err(), "bag_full");
        assert_eq!(awake.left_attack_num.get(&p.uid).copied().unwrap_or(3), 3);
        assert!(awake.passed.get(&p.uid).is_none_or(|s| s.is_empty()));

        // 4. DiscoverEngine::receive_patrol_reward
        let mut discover = DiscoverEngine::default();
        assert!(discover.patrol(p.uid, 1, TS).is_ok());
        assert_eq!(discover.receive_patrol_reward(&mut p, 1, TS).unwrap_err(), "bag_full");
        assert!(discover.patrolling_cities.contains_key(&(p.uid, 1)));

        // 5. DevilCopyEngine::pass (give test hero endgame stats so battle wins and hits bag_full on reward grant)
        if let Some(h) = p.roster.heroes.get_mut(&10_000_001) {
            h.max_hp = h.max_hp.max(5_000_000_000);
            h.cur_hp = h.max_hp;
            h.atk = h.atk.max(500_000_000);
        }
        let mut devil = DevilCopyEngine::default();
        assert_eq!(devil.pass(&mut p, 1, &mut copy, TS).unwrap_err(), "bag_full");
        assert!(devil
            .states
            .get(&p.uid)
            .is_none_or(|s| s.cleared_ids.is_empty()));

        // 6. ArenaEngine::{tm_rec_rank_reward, tm_challenge_winner}
        let mut arena = ArenaEngine::default();
        assert_eq!(arena.tm_rec_rank_reward(&mut p, 0, TS).unwrap_err(), "bag_full");
        assert!(arena
            .tm_claimed_rank_days
            .get(&p.uid)
            .is_none_or(|s| s.is_empty()));
        let empty_players = BTreeMap::new();
        arena.tm_atk_num.insert(p.uid, 2);
        assert_eq!(
            arena
                .tm_challenge_winner(&mut p, "pid_1", &empty_players, &mut copy, TS)
                .unwrap_err(),
            "bag_full"
        );
        assert_eq!(
            p.bag.count_by_tid(19_186),
            2,
            "19_186 ticket must not be consumed on bag_full"
        );
        assert_eq!(arena.tm_atk_num.get(&p.uid).copied(), Some(2));
        assert_eq!(arena.tm_defend_num.get(&p.uid).copied().unwrap_or(0), 0);

        // 7. TmProgressEngine::receive_reward
        let mut tm_prog = TmProgressEngine::default();
        assert_eq!(
            tm_prog
                .receive_reward(&mut p, 100_110, 20, 301, TS)
                .unwrap_err(),
            "bag_full"
        );
        assert!(tm_prog
            .claimed
            .get(&p.uid)
            .is_none_or(|s| s.is_empty()));

        // 8. SignAndOnlineService::fetch_online_reward (tier 1 grants Item 22102)
        let mut sign = SignAndOnlineService::default();
        assert_eq!(sign.fetch_online_reward(&mut p, 1, TS).unwrap_err(), "bag_full");
        assert!(sign
            .claimed_online_tiers
            .get(&p.uid)
            .is_none_or(|s| s.is_empty()));

        // 9. DailyTaskEngine::receive_active_point
        let mut daily_task = DailyTaskEngine::default();
        daily_task.active_points.insert(p.uid, 100);
        assert_eq!(
            daily_task.receive_active_point(&mut p, 20, TS).unwrap_err(),
            "bag_full"
        );
        assert!(daily_task
            .claimed_score_boxes
            .get(&p.uid)
            .is_none_or(|s| s.is_empty()));

        // 10. AchievementEngine::receive_achievement_point_prize (use item-granting fallback box 999)
        let mut ach = AchievementEngine::default();
        assert_eq!(
            ach.receive_achievement_point_prize(&mut p, 999, TS).unwrap_err(),
            "bag_full"
        );
        assert!(ach.claimed_boxes.get(&p.uid).is_none_or(|s| s.is_empty()));

        // Restore bag capacity and verify previously-failed calls now succeed!
        for cat in crate::player::BagCategory::ALL {
            p.bag.grid_max.insert(cat, 300);
        }
        assert!(copy.fetch_fresher_reward(&mut p, TS).is_ok());
        assert_eq!(copy.fresher_reward_index.get(&p.uid).copied(), Some(1));
        assert!(discover.receive_patrol_reward(&mut p, 1, TS).is_ok());
        assert!(!discover.patrolling_cities.contains_key(&(p.uid, 1)));
        assert!(arena
            .tm_challenge_winner(&mut p, "pid_1", &empty_players, &mut copy, TS)
            .is_ok());
        assert_eq!(p.bag.count_by_tid(19_186), 1);
        assert_eq!(arena.tm_atk_num.get(&p.uid).copied(), Some(3));
        assert!(sign.fetch_online_reward(&mut p, 1, TS).is_ok());
        assert!(daily_task.receive_active_point(&mut p, 20, TS).is_ok());
        assert!(ach.receive_achievement_point_prize(&mut p, 1, TS).is_ok());
    }

    #[test]
    fn authentic_tower_scaling_blocks_low_cp_on_high_floors() {
        // A ~10k CP player (Lv 20 Lữ Bố, no gear) should beat Tower Floor 1 (401 HP)
        // but MUST LOSE decisively to Tower Floor 100 Boss (8.45M HP, 293k ATK).
        let mut p = PlayerState::new(9991, "LowCpTester", 401);
        p.level = 20;
        {
            let h = p.roster.heroes.get_mut(&10_000_001).unwrap();
            h.htid = 401;
            h.level = 20;
            h.recalculate_stats();
        }
        let fc = p.fight_force();
        assert!(fc > 5_000 && fc < 30_000, "expected ~10k CP, got {fc}");

        let t1 = extract_player_combat_units(&p);
        let f1_t2 = build_stage_team2_for_realm(10001, 93_000_001, 1, false);
        let f100_t2 = build_stage_team2_for_realm(10100, 93_000_001, 100, false);
        let tm100_t2 = build_stage_team2_for_realm(10100, 93_000_001, 100, true);

        // Floor 1 enemies have authentic 401 HP; Floor 100 boss has >2M HP; TM Floor 100 has >100M HP
        assert_eq!(f1_t2[0].max_hp, 401);
        assert!(f100_t2.iter().any(|u| u.max_hp >= 8_000_000), "f100={f100_t2:?}");
        assert!(tm100_t2.iter().any(|u| u.max_hp >= 190_000_000), "tm100={tm100_t2:?}");

        let u1 = build_user_battle_dto(p.uid, &p.uname, p.level, 0, fc, 0);
        let sim_f1 = simulate_battle(
            1,
            false,
            &t1,
            &f1_t2,
            u1.clone(),
            build_user_battle_dto(0, "F1", 1, 0, squad_fight_force(&f1_t2), 0),
            &[],
        );
        assert!(sim_f1.is_win, "10k CP player should clear Floor 1");

        let sim_f100 = simulate_battle(
            2,
            false,
            &t1,
            &f100_t2,
            u1,
            build_user_battle_dto(0, "F100", 100, 0, squad_fight_force(&f100_t2), 0),
            &[],
        );
        assert!(!sim_f100.is_win, "10k CP player MUST lose to Floor 100 (8.45M HP boss)");
    }
}
