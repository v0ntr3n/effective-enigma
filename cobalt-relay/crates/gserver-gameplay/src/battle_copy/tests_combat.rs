#[cfg(test)]
mod unit_tests_combat {
    use super::super::tests::unit_tests::{make_geared_lv_player, make_lv_player, TS};
    use super::super::*;
    use crate::mail::RewardEntry;
    use crate::player::{BagCategory, PlayerState};
    use crate::protocol::{push, DtoValue};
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
    fn rem5_all_battle_copy_siblings_are_atomic_on_bag_full() {
        let mut copy = CopyCampaignEngine::default();
        let mut p = make_geared_lv_player(889, "SiblingAtomicTester", 1, 60);
        p.gold = 50_000;
        p.online_accum_secs = 20_000;
        assert!(p.bag.add_item(19_186, 2, TS).is_ok());
        for cat in BagCategory::ALL {
            p.bag
                .grid_max
                .insert(cat, u32::from(cat == BagCategory::Item));
        }

        assert_eq!(
            copy.fetch_fresher_reward(&mut p, TS).unwrap_err(),
            "bag_full"
        );
        assert_eq!(
            copy.fresher_reward_index.get(&p.uid).copied().unwrap_or(0),
            0
        );

        let mut dota = DotaTowerEngine::default();
        assert!(dota.attack(&p, 1, &mut copy).is_ok());
        assert_eq!(dota.pass(&mut p, 0, 1, true, TS).unwrap_err(), "bag_full");
        assert_eq!(dota.players[&p.uid].normal_layer, 0);
        assert!(dota.pending_battles.contains_key(&(p.uid, 0)));

        dota.players.entry(p.uid).or_default().normal_layer = 5;
        dota.players.entry(p.uid).or_default().normal_max_layer = 5;
        dota.players.entry(p.uid).or_default().is_open = 0;
        assert_eq!(
            dota.open_box_ext(&mut p, false, TS).unwrap_err(),
            "bag_full"
        );
        assert_eq!(dota.players[&p.uid].is_open, 0);

        dota.players.entry(p.uid).or_default().normal_layer = 0;
        assert_eq!(dota.quick_sweep(&mut p, false, TS).unwrap_err(), "bag_full");
        assert_eq!(dota.players[&p.uid].normal_layer, 0);
        assert_eq!(
            dota.one_key_sweep_normal_tower(&mut p, true, TS)
                .unwrap_err(),
            "bag_full"
        );
        assert_eq!(dota.players[&p.uid].normal_layer, 0);

        let mut awake = AwakeCopyEngine::default();
        assert_eq!(
            awake
                .quick_battle(&mut p, 500_001, &mut copy, TS)
                .unwrap_err(),
            "bag_full"
        );
        assert!(
            awake.left_attack_num.get(&p.uid).copied().unwrap_or(3) == 3
                && awake.passed.get(&p.uid).is_none_or(|s| s.is_empty())
        );

        let mut discover = DiscoverEngine::default();
        assert!(discover.patrol(p.uid, 1, TS).is_ok());
        assert_eq!(
            discover.receive_patrol_reward(&mut p, 1, TS).unwrap_err(),
            "bag_full"
        );
        assert!(discover.patrolling_cities.contains_key(&(p.uid, 1)));

        let mut devil = DevilCopyEngine::default();
        assert!(devil.attack(&p, 1, &mut copy).is_ok());
        assert_eq!(
            devil.pass(&mut p, 1, &mut copy, TS).unwrap_err(),
            "bag_full"
        );
        assert!(devil
            .states
            .get(&p.uid)
            .is_none_or(|s| s.cleared_ids.is_empty()));

        let mut arena = ArenaEngine::default();
        assert_eq!(
            arena.tm_rec_rank_reward(&mut p, 0, TS).unwrap_err(),
            "bag_full"
        );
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
            (
                p.bag.count_by_tid(19_186),
                arena.tm_atk_num.get(&p.uid).copied(),
                arena.tm_defend_num.get(&p.uid).copied().unwrap_or(0)
            ),
            (2, Some(2), 0)
        );

        let mut tm_prog = TmProgressEngine::default();
        assert_eq!(
            tm_prog
                .receive_reward(&mut p, 100_110, 20, 301, TS)
                .unwrap_err(),
            "bag_full"
        );
        assert!(tm_prog.claimed.get(&p.uid).is_none_or(|s| s.is_empty()));

        let mut sign = SignAndOnlineService::default();
        assert_eq!(
            sign.fetch_online_reward(&mut p, 1, TS).unwrap_err(),
            "bag_full"
        );
        assert!(sign
            .claimed_online_tiers
            .get(&p.uid)
            .is_none_or(|s| s.is_empty()));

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

        let mut ach = AchievementEngine::default();
        ach.points.insert(p.uid, 1000);
        assert_eq!(
            ach.receive_achievement_point_prize(&mut p, 999, TS)
                .unwrap_err(),
            "bag_full"
        );
        assert!(ach.claimed_boxes.get(&p.uid).is_none_or(|s| s.is_empty()));

        for cat in BagCategory::ALL {
            p.bag.grid_max.insert(cat, 300);
        }
        assert!(
            copy.fetch_fresher_reward(&mut p, TS).is_ok()
                && copy.fresher_reward_index.get(&p.uid).copied() == Some(1)
        );
        assert!(
            discover.receive_patrol_reward(&mut p, 1, TS).is_ok()
                && !discover.patrolling_cities.contains_key(&(p.uid, 1))
        );
        assert!(arena
            .tm_challenge_winner(&mut p, "pid_1", &empty_players, &mut copy, TS)
            .is_ok());
        assert_eq!(
            (
                p.bag.count_by_tid(19_186),
                arena.tm_atk_num.get(&p.uid).copied()
            ),
            (1, Some(3))
        );
        assert!(
            sign.fetch_online_reward(&mut p, 1, TS).is_ok()
                && daily_task.receive_active_point(&mut p, 20, TS).is_ok()
                && ach.receive_achievement_point_prize(&mut p, 1, TS).is_ok()
        );
        // Daily rollover regression: calling `ensure_day` on Day N+1 resets prior-day claimed task #7
        // so new progress is recorded and claiming increments `active_point` from 0 -> 5 cleanly.
        let next_day_ts = TS + 86_400;
        daily_task.ensure_day(p.uid, next_day_ts);
        assert!(daily_task.record_progress_push(p.uid, 7, 1).is_some());
        let (dt_claim, _) = daily_task.receive_task(&mut p, 7, next_day_ts).unwrap();
        assert_eq!(
            dt_claim.get("active_point").and_then(DtoValue::as_u32),
            Some(5)
        );
        assert_eq!(dt_claim.get("point").and_then(DtoValue::as_u32), Some(5));
        assert_eq!(
            dt_claim
                .get("super_checkin_score")
                .and_then(DtoValue::as_u32),
            Some(5)
        );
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

        p.roster
            .heroes
            .get_mut(&10_000_001)
            .unwrap()
            .equip_item(gserver_data::EquippedItemInput {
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

        let sim_phy = simulate_battle(
            1,
            true,
            std::slice::from_ref(&phy_attacker),
            std::slice::from_ref(&geared_unit),
            DtoValue::Null,
            DtoValue::Null,
            &[],
        );
        let sim_mag = simulate_battle(
            2,
            true,
            std::slice::from_ref(&mag_attacker),
            std::slice::from_ref(&geared_unit),
            DtoValue::Null,
            DtoValue::Null,
            &[],
        );
        let first_phy_dmg = sim_phy
            .steps
            .iter()
            .find(|s| s.attacker_hid == 20_001)
            .unwrap()
            .damage;
        let first_mag_dmg = sim_mag
            .steps
            .iter()
            .find(|s| s.attacker_hid == 20_002)
            .unwrap()
            .damage;
        assert!(first_mag_dmg > first_phy_dmg * 3, "Magical attacker targeting low mdef must deal far more than Physical attacker hitting 800k pdef ({first_mag_dmg} vs {first_phy_dmg})");

        let mut town = TownRoomManager::new();
        let mut mail_c = MailAndRewardCenter::new();
        let lv_res = execute_gm_command(
            parse_gm_command("/level 120").unwrap(),
            &mut p,
            &mut mail_c,
            &mut town,
            TS,
        )
        .unwrap();
        assert!(p.exp > 0 && p.roster.heroes[&10_000_001].exp == p.exp);
        assert!(lv_res
            .client_pushes
            .iter()
            .any(|pk| pk.callback_name == push::HERO_NEW));
        assert!(lv_res
            .client_pushes
            .iter()
            .any(|pk| pk.callback_name == push::SWITCH_NEW));
        execute_gm_command(
            parse_gm_command("/mail 10010 5").unwrap(),
            &mut p,
            &mut mail_c,
            &mut town,
            TS,
        )
        .unwrap();
        let mailbox = mail_c.get_mail_list(p.uid);
        let first_tmpl = mailbox
            .as_array()
            .and_then(|a| a.first())
            .and_then(|m| m.get("template_id"))
            .and_then(DtoValue::as_u32);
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
        let opps = enter
            .get("res")
            .and_then(|r| r.get("opponents"))
            .and_then(DtoValue::as_array)
            .unwrap();
        assert!(opps
            .iter()
            .all(|o| o.get("position").and_then(DtoValue::as_u32) != Some(my_pos)));

        let devil = DevilCopyEngine::default().get_info(p.uid);
        let p_extra = devil
            .get("va_copy")
            .and_then(|v| v.get("1"))
            .and_then(|e| e.get("va_player_extra"))
            .unwrap();
        assert!(p_extra.get("uname").and_then(DtoValue::as_str).is_some());
        assert_eq!(p_extra.get("utid").and_then(DtoValue::as_u32), Some(1));
        assert_eq!(
            p_extra.get("server_id").and_then(DtoValue::as_u32),
            Some(10_001)
        );

        let mut eng = GameplayEngine::new(42);
        eng.register_player(p);
        let g_apply = eng.dispatch(
            88_001,
            &RpcRequest::new("guild.getGuildApplyList", vec![], 1),
            TS,
        );
        assert_eq!(g_apply.response.err, "ok");
        let bus = eng.dispatch(
            88_001,
            &RpcRequest::new("activityBusinessman.getInfo", vec![], 2),
            TS,
        );
        assert!(
            bus.response.ret.get("schedule").is_some()
                && bus.response.ret.get("va_discount_info").is_some()
        );
        for m_name in [
            "activityFamousRaffle.getInfo",
            "activityTopAnimalRecruit.getInfo",
        ] {
            let rec = eng.dispatch(88_001, &RpcRequest::new(m_name, vec![], 3), TS);
            assert!(rec
                .response
                .ret
                .get("boxList")
                .and_then(DtoValue::as_array)
                .is_some_and(|a| !a.is_empty()));
            assert!(rec
                .response
                .ret
                .get("heroList")
                .and_then(DtoValue::as_array)
                .is_some_and(|a| !a.is_empty()));
        }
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
    fn pillar_1_3_pvp_real_defenders_guard_scaling_and_sweep_rules() {
        let mut copy = CopyCampaignEngine::new();
        let mut attacker = make_lv_player(50_001, "Attacker50", 201, 80);
        let mut defender = make_lv_player(50_002, "Defender200", 1, 40);

        let mut arena = ArenaEngine::new();
        let pos_def = arena
            .enter_arena(&defender)
            .get("position")
            .and_then(DtoValue::as_u32)
            .unwrap();
        let _pos_atk = arena
            .enter_arena(&attacker)
            .get("position")
            .and_then(DtoValue::as_u32)
            .unwrap();

        // Against naked Lv.40 defender, Lv.80 Zhao Yun wins
        let (ch1, _, _) = arena
            .challenge(&mut attacker, pos_def, &mut copy, TS)
            .unwrap();
        assert_eq!(ch1.get("result").and_then(DtoValue::as_u32), Some(1));

        // Now equip Defender with +800k PDEF / +4M FC weapon `169101` + 6-hero geared squad and re-sync!
        defender = make_geared_lv_player(50_002, "Defender200", 1, 200);
        let def_new_pos = arena
            .enter_arena(&defender)
            .get("position")
            .and_then(DtoValue::as_u32)
            .unwrap();
        // Swap defender ahead or challenge defender directly -> Attacker MUST LOSE to real geared defender!
        let (ch2, _, _) = arena
            .challenge(&mut attacker, def_new_pos, &mut copy, TS + 1)
            .unwrap();
        assert_eq!(
            ch2.get("result").and_then(DtoValue::as_u32),
            Some(0),
            "Naked Lv.80 attacker must lose to geared 4M+ FC real defender"
        );

        // SuperMapEngine::challenge also extracts real geared defender
        let mut sm = SuperMapEngine::new();
        let players_map = BTreeMap::from([
            (attacker.uid, attacker.clone()),
            (defender.uid, defender.clone()),
        ]);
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
        let pos_23 = arena
            .enter_arena(&rank23)
            .get("position")
            .and_then(DtoValue::as_u32)
            .unwrap();
        assert!(pos_23 > 20);
        assert_eq!(
            arena.sweep(&mut rank23, 1, 1, TS).unwrap_err(),
            "position_err"
        );
        // Sweeping higher-ranked stronger opponent (`pos 15`, `fc = 4200 > 950`) yields `result = 0` and 0 wins
        let (sw_weak, _) = arena.sweep(&mut rank23, 15, 2, TS).unwrap();
        assert_eq!(
            sw_weak
                .get("res")
                .and_then(|r| r.get("result"))
                .and_then(DtoValue::as_u32),
            Some(0)
        );
        assert_eq!(
            arena
                .enter_arena(&rank23)
                .get("win_num")
                .and_then(DtoValue::as_u32),
            Some(0)
        );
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
        assert_eq!(
            dota.pass(&mut strong, 0, 1, true, TS).unwrap_err(),
            "no_pending_battle"
        );
        assert_eq!(
            dota.open_box(&mut strong, TS).unwrap_err(),
            "box_not_available"
        );
        assert_eq!(
            dota.one_key_sweep_normal_tower(&mut weak, true, TS)
                .unwrap_err(),
            "fight_force_not_enough"
        );

        // Client-authoritative defeat (`is_win = false`) returns clean `"fail"` without advancing
        // Purgatory progress, while client-authoritative victory (`is_win = true`) with a valid
        // pending battle settles cleanly (`"ok"`) instead of rejecting with `battle_lost` and
        // freezing `DotaEliteFightScene` / `DotaPurgatoryFightScene`.
        dota.attack_mode(&weak, 2, 1, false, &mut copy).unwrap();
        assert_eq!(
            dota.pass(&mut weak, 2, 1, false, TS).unwrap().0.as_str(),
            Some("fail")
        );
        assert_eq!(dota.players[&weak.uid].purgatory_max_layer, 0);
        dota.attack_mode(&weak, 2, 1, false, &mut copy).unwrap();
        assert_eq!(
            dota.pass(&mut weak, 2, 1, true, TS).unwrap().0.as_str(),
            Some("ok")
        );
        assert_eq!(dota.players[&weak.uid].purgatory_max_layer, 1);

        // Strong geared player climbs floors 1..=5 sequentially and opens box once at floor 5
        for fl in 1..=5u32 {
            dota.attack_ext(&strong, fl, false, &mut copy).unwrap();
            if fl < 5 {
                assert_eq!(
                    dota.open_box(&mut strong, TS).unwrap_err(),
                    "box_not_available"
                );
            }
            dota.pass(&mut strong, 0, fl, true, TS).unwrap();
        }
        assert_eq!(
            dota.open_box(&mut strong, TS).unwrap().0.as_str(),
            Some("ok")
        );
        assert_eq!(
            dota.open_box(&mut strong, TS).unwrap_err(),
            "box_already_opened"
        );
        assert_eq!(dota.players[&strong.uid].normal_layer, 5); // openBox must NOT advance normal_layer!

        // `is_tm = true` resolves distinct TM monsters (`10_111` -> `38_120_111` with 124M HP!)
        let mut tm_dota = DotaTowerEngine::default();
        tm_dota.players.entry(strong.uid).or_default().normal_layer = 110;
        tm_dota
            .players
            .entry(strong.uid)
            .or_default()
            .normal_max_layer = 110;
        let tm_atk_111 = tm_dota.attack_ext(&strong, 111, true, &mut copy).unwrap();
        let tm_h1 = tm_atk_111
            .get("battleInfo")
            .and_then(|b| b.get("arrTeam2"))
            .and_then(DtoValue::as_array)
            .and_then(|a| a.first())
            .and_then(|t| t.get("arrHero"))
            .and_then(|m| m.get("1"))
            .unwrap();
        assert_eq!(
            tm_h1.get("htid").and_then(DtoValue::as_u64),
            Some(38_120_111)
        );
        assert_eq!(
            tm_h1.get("maxHp").and_then(DtoValue::as_i64),
            Some(124_360_752)
        );

        // Elite daily sweep cap (`3` free attempts total including initial pass)
        dota.attack_mode(&strong, 1, 1, false, &mut copy).unwrap();
        dota.pass(&mut strong, 1, 1, true, TS).unwrap(); // 1/3 used
        dota.sweep(&mut strong, 1, TS).unwrap(); // 2/3 used
        dota.sweep(&mut strong, 1, TS).unwrap(); // 3/3 used
        assert_eq!(
            dota.sweep(&mut strong, 1, TS).unwrap_err(),
            "attack_limit_reached"
        );

        // Strong geared player passes `one_key_sweep_normal_tower` frontier FC gate (`fc > stage_combat * 1.3`)
        let mut dota_onekey = DotaTowerEngine::default();
        let (ok_ret, _) = dota_onekey
            .one_key_sweep_normal_tower(&mut strong, true, TS)
            .unwrap();
        assert_eq!(ok_ret.get("layer").and_then(DtoValue::as_u32), Some(5));

        // 2. CopyCampaignEngine: `one_key_sweep_tm_copy` frontier `fight_force >= stage_combat * 13 / 10` gate
        assert_eq!(
            copy.one_key_sweep_tm_copy(&mut weak, TS).unwrap_err(),
            "fight_force_not_enough"
        );
        assert_eq!(copy.max_tm_copy_stage_id(weak.uid), 0);
        assert!(copy.one_key_sweep_tm_copy(&mut strong, TS).is_ok());
        assert!(copy.max_tm_copy_stage_id(strong.uid) >= 100_101);

        // 3. AwakeCopyEngine::quick_battle does NOT pass, deduct attempts, or grant rewards on loss
        let mut awake = AwakeCopyEngine::default();
        let copper_before = weak.copper;
        let (aw_lose, aw_pushes) = awake
            .quick_battle(&mut weak, 500_001, &mut copy, TS)
            .unwrap();
        assert_eq!(
            aw_lose.get("isWin").and_then(DtoValue::as_bool),
            Some(false)
        );
        assert!(aw_pushes.is_empty() && weak.copper == copper_before);
        assert_eq!(
            awake
                .get_info(weak.uid)
                .get("last_attack_num")
                .and_then(DtoValue::as_u32),
            Some(3)
        );
        assert!(awake
            .get_info(weak.uid)
            .get("pass_str")
            .and_then(DtoValue::as_array)
            .unwrap()
            .is_empty());

        // 4. DailyCopyEngine: sequential unlock, pending win gate, and `one_key_sweep`
        let mut daily = DailyCopyEngine::default();
        assert_eq!(
            daily.attack(&strong, 1, 1002, &mut copy).unwrap_err(),
            "point_locked"
        );
        assert_eq!(
            daily.pass(&mut strong, 1, 1001, TS).unwrap_err(),
            "no_pending_battle"
        );
        assert_eq!(
            daily.one_key_sweep(&mut strong, false, TS).unwrap_err(),
            "nothing_to_sweep"
        );
        // Defeat returns clean `{is_pass: 0, reward: 0}` (opens copyFailPanel) instead of fatal `battle_lost`
        daily.attack(&weak, 1, 1001, &mut copy).unwrap();
        let (d_fail, d_fail_pushes) = daily.pass(&mut weak, 1, 1001, TS).unwrap();
        assert_eq!(d_fail.get("is_pass").and_then(DtoValue::as_u32), Some(0));
        assert_eq!(d_fail.get("reward").and_then(DtoValue::as_u32), Some(0));
        assert_eq!(d_fail.get("last_num").and_then(DtoValue::as_u32), Some(2));
        assert!(d_fail_pushes.is_empty());
        assert!(daily
            .get_info(weak.uid, Some(1))
            .get("pass")
            .and_then(DtoValue::as_array)
            .unwrap()
            .is_empty());
        daily.attack(&strong, 1, 1001, &mut copy).unwrap();
        let (d_pass, _) = daily.pass(&mut strong, 1, 1001, TS).unwrap();
        assert_eq!(d_pass.get("is_pass").and_then(DtoValue::as_u32), Some(1));
        assert_eq!(
            d_pass.get("reward").and_then(DtoValue::as_u32),
            Some(1 << 9),
            "100% kill on damage-based Daily Copy must set bit 10 (reward=512)"
        );
        // Partial damage (e.g. 50% -> tier 5) awards tiered bitmask `1 << 4 = 16`, sets `is_pass = 0`,
        // decrements `last_num`, and keeps next difficulty `1002` locked.
        let mut partial_daily = DailyCopyEngine::default();
        partial_daily.pending.insert(
            weak.uid,
            PendingDailyBattle {
                copy_type_id: 1,
                point_id: 1001,
                brid: 777,
                reward_tier: 5,
            },
        );
        let pre_partial_copper = weak.copper;
        let (d_part, d_part_pushes) = partial_daily.pass(&mut weak, 1, 1001, TS).unwrap();
        assert_eq!(d_part.get("is_pass").and_then(DtoValue::as_u32), Some(0));
        assert_eq!(
            d_part.get("reward").and_then(DtoValue::as_u32),
            Some(1 << 4)
        );
        assert_eq!(d_part.get("last_num").and_then(DtoValue::as_u32), Some(1));
        assert!(!d_part_pushes.is_empty());
        assert_eq!(weak.copper, pre_partial_copper + 30_000);
        assert_eq!(
            partial_daily.attack(&weak, 1, 1002, &mut copy).unwrap_err(),
            "point_locked"
        );
        // Round-based copy type 4: winning in 4 rounds (`reward_tier = 3` < 5) still sets `is_pass = 1`,
        // awards bit 3 (`1 << 2 = 4`), preserves first-clear `last_num = 2`, and unlocks `4002`.
        partial_daily.pending.insert(
            weak.uid,
            PendingDailyBattle {
                copy_type_id: 4,
                point_id: 4001,
                brid: 778,
                reward_tier: 3,
            },
        );
        let (d_c4, _) = partial_daily.pass(&mut weak, 4, 4001, TS).unwrap();
        assert_eq!(d_c4.get("is_pass").and_then(DtoValue::as_u32), Some(1));
        assert_eq!(d_c4.get("reward").and_then(DtoValue::as_u32), Some(1 << 2));
        assert_eq!(d_c4.get("last_num").and_then(DtoValue::as_u32), Some(2));
        assert!(partial_daily.attack(&weak, 4, 4002, &mut copy).is_ok());
        let (d_sweep, _) = daily.one_key_sweep(&mut strong, false, TS).unwrap();
        let pairs = d_sweep.as_array().unwrap();
        assert_eq!(pairs.len(), 1);
        assert_eq!(
            pairs[0],
            DtoValue::array([DtoValue::from(1u32), DtoValue::from(1001u32)])
        );
        assert_eq!(
            daily
                .get_info(strong.uid, Some(1))
                .get("last_num")
                .and_then(DtoValue::as_u32),
            Some(0)
        );

        // 5. BabelTowerEngine: `sweep` blocked when `last_max_floor == 0`
        let mut babel = BabelTowerEngine::default();
        assert_eq!(
            babel.sweep(&mut strong, TS).unwrap_err(),
            "nothing_to_sweep"
        );

        // 6. DiscoverEngine: sequential city unlock & pending boss win gate
        let mut disc = DiscoverEngine::default();
        assert_eq!(
            disc.attack_mob(&mut strong, 2, TS).unwrap_err(),
            "city_locked"
        );
        assert_eq!(
            disc.pass(&mut strong, 1, TS).unwrap_err(),
            "no_pending_battle"
        );
        disc.attack(&weak, 1, &mut copy).unwrap();
        assert_eq!(disc.pass(&mut weak, 1, TS).unwrap_err(), "battle_lost");
        disc.attack(&strong, 1, &mut copy).unwrap();
        assert!(disc.pass(&mut strong, 1, TS).is_ok());
        assert!(disc.attack_mob(&mut strong, 2, TS).is_ok());

        // 7. WorldBossAndRebelEngine: non-empty `enter_rebel` scaled to `level.max(30)` & real simulated World Boss damage
        let mut wb = WorldBossAndRebelEngine::new();
        let reb_enter_weak = wb.enter_rebel(&weak);
        let reb_list = reb_enter_weak
            .get("rebel")
            .and_then(DtoValue::as_array)
            .unwrap();
        assert_eq!(reb_list.len(), 3);
        assert_eq!(
            reb_list[0].get("level").and_then(DtoValue::as_u32),
            Some(30)
        );

        let (wb_weak, _) = wb.attack_boss(&mut weak, &mut copy, TS).unwrap();
        let (wb_strong, _) = wb.attack_boss(&mut strong, &mut copy, TS).unwrap();
        let dmg_weak = wb_weak.get("damage").and_then(DtoValue::as_u64).unwrap();
        let dmg_strong = wb_strong.get("damage").and_then(DtoValue::as_u64).unwrap();
        assert!(dmg_strong > dmg_weak * 50, "Real simulated World Boss damage must reflect actual combat stats ({dmg_strong} vs {dmg_weak})");

        // 8. DevilCopyEngine & SoaringCopyEngine: sequential unlock, pending win gate, and `quick_attack`
        let mut devil = DevilCopyEngine::default();
        assert_eq!(
            devil.pass(&mut strong, 1, &mut copy, TS).unwrap_err(),
            "no_pending_battle"
        );
        assert_eq!(
            devil.quick_attack(&mut strong, 2, TS).unwrap_err(),
            "stage_locked"
        );
        let (dv_lose, _) = devil.quick_attack(&mut weak, 1, TS).unwrap();
        assert_eq!(
            dv_lose.get("battle_result").and_then(DtoValue::as_u32),
            Some(2)
        );
        assert!(devil.states[&weak.uid].cleared_ids.is_empty());

        let (dv_win1, _) = devil.quick_attack(&mut strong, 1, TS).unwrap();
        assert_eq!(
            dv_win1.get("battle_result").and_then(DtoValue::as_u32),
            Some(1)
        );
        let (dv_win2, _) = devil.quick_attack(&mut strong, 2, TS).unwrap();
        assert_eq!(
            dv_win2.get("battle_result").and_then(DtoValue::as_u32),
            Some(1)
        );

        let mut soaring = SoaringCopyEngine::default();
        assert_eq!(
            soaring.quick_attack(&mut strong, 2, TS).unwrap_err(),
            "stage_locked"
        );
        let (sr_win1, _) = soaring.quick_attack(&mut strong, 1, TS).unwrap();
        assert_eq!(
            sr_win1.get("battle_result").and_then(DtoValue::as_u32),
            Some(1)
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
}
