//! Universal generative Property-Based Test (PBT) & automatic counterexample-shrinking suite
//! guarding historical bug families (`#3`, `#10`, `ZD-07`, `I1`, `I3`, `I7`, `I16`, `I17`) across
//! `gserver`, `gserver-player`, `gserver-gameplay`, `gserver-data`, and `gserver-protocol`.

use std::sync::Arc;
use std::time::{SystemTime, UNIX_EPOCH};

use crate::common::{direct_cfg, DirectWorldClient, TempDirGuard, ValExt};
use gserver::{ConnectionSession, DaemonConfig, ServerWorld};
use gserver_data::progression_costs::progression_costs_db;
use gserver_data::{
    authentic_exp_curve, hero_by_htid, is_valid_hero_htid, is_validated_skill_id,
    resolve_hero_battle_skills_with_awake,
};
use gserver_gameplay::engine::rewrite_push_for_tm;
use gserver_gameplay::mail::RewardEntry;
use gserver_gameplay::protocol::{DtoValue, PushPacket};
use gserver_http::{MapiService, ServerConfig as HttpMapiConfig};
use gserver_player::bag::BagType;
use gserver_player::{
    CurrencyType, PlayerProfile, PlayerStore, StarterPackConfig, MAX_LUA_SAFE_INT,
};
use gserver_protocol::{RpcRequest, Value};

struct SplitMix64(u64);

impl SplitMix64 {
    const fn new(seed: u64) -> Self {
        Self(seed)
    }

    fn next_u64(&mut self) -> u64 {
        self.0 = self.0.wrapping_add(0x9e37_79b9_7f4a_7c15);
        let mut z = self.0;
        z = (z ^ (z >> 30)).wrapping_mul(0xbf58_476d_1ce4_e5b9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94d0_49bb_1331_11eb);
        z ^ (z >> 31)
    }

    fn range_u64(&mut self, lo: u64, hi: u64) -> u64 {
        if hi <= lo {
            return lo;
        }
        let span = hi - lo;
        if span == u64::MAX {
            self.next_u64()
        } else {
            lo + (self.next_u64() % (span + 1))
        }
    }
}

fn shrink_u64(val: u64, mut fails: impl FnMut(u64) -> bool) -> u64 {
    if val == 0 || fails(0) {
        return 0;
    }
    let mut lo = 0u64;
    let mut hi = val;
    while hi - lo > 1 {
        let mid = lo + (hi - lo) / 2;
        if fails(mid) {
            hi = mid;
        } else {
            lo = mid;
        }
    }
    hi
}

fn count_template_in_profile(p: &PlayerProfile, tid: u32) -> u32 {
    p.inventory
        .bags
        .values()
        .flat_map(|sub| sub.values())
        .filter(|it| it.item_template_id == tid)
        .map(|it| it.item_num)
        .sum()
}

fn first_triplet_type(dto: DtoValue) -> Option<i64> {
    if let DtoValue::Array(items) = dto {
        items.first().and_then(DtoValue::as_i64)
    } else {
        None
    }
}

#[test]
fn pbt_shrinker_converges_to_exact_threshold() {
    let shrunk = shrink_u64(16_266_743_767_398_911_137, |x| x >= 9_007_199_254_682_104);
    assert_eq!(shrunk, 9_007_199_254_682_104);
}

#[test]
fn pbt_zd07_all_currencies_clamp_to_lua_safe_int() {
    let mut rng = SplitMix64::new(0xb0ba_2026_c0ba_1703);
    let sample_currencies = [
        CurrencyType::Copper,
        CurrencyType::Gold,
        CurrencyType::GoldBind,
        CurrencyType::Prestige,
        CurrencyType::ArenaCoin,
        CurrencyType::HeroSoul,
        CurrencyType::JewelNum,
        CurrencyType::AwakeArmCoin,
        CurrencyType::ClanContri,
        CurrencyType::GuildPoint,
        CurrencyType::WorldCoin,
        CurrencyType::WorldTeamCoin,
    ];
    for trial in 0..300u64 {
        let grant = match trial % 4 {
            0 => rng.range_u64(0, 1_000_000),
            1 => MAX_LUA_SAFE_INT - rng.range_u64(0, 250),
            2 => MAX_LUA_SAFE_INT + rng.range_u64(1, 50_000),
            _ => u64::MAX - rng.range_u64(0, 1_000),
        };
        let mut p = PlayerProfile::new_character(
            80_000 + trial,
            "pid_pbt",
            "2900161",
            (1 + (trial % 2)) as u32,
            "SafeIntPbt",
            1_795_500_000,
            &StarterPackConfig::default(),
        )
        .expect("new_character");
        for &cty in &sample_currencies {
            p.grant_currency(cty, grant, 1_795_500_001);
            let bal = p.currency(cty);
            assert!(
                bal <= MAX_LUA_SAFE_INT,
                "Currency {cty:?} exceeded MAX_LUA_SAFE_INT: {bal}"
            );
        }
    }
}

#[test]
fn pbt_i1_hero_exp_books_preserve_treasure_stones_and_tm_warehouse_isolation() {
    let mut rng = SplitMix64::new(0x1111_2026_aaaa_5555);
    for trial in 0..120u64 {
        let mut p = PlayerProfile::new_character(
            90_000 + trial,
            "pid_i1",
            "2900161",
            1,
            "TreasureGuard",
            1_795_500_000,
            &StarterPackConfig::default(),
        )
        .expect("new_character");
        p.level = 80;
        let stones_10012 = (rng.next_u64() % 7 + 1) as u32;
        let stones_10014 = (rng.next_u64() % 7 + 1) as u32;
        p.add_item(10_012, stones_10012, 1_795_500_010).unwrap();
        p.add_item(10_014, stones_10014, 1_795_500_010).unwrap();
        p.add_item(17_004, 10, 1_795_500_010).unwrap();
        p.add_item(5_209_005, 2, 1_795_500_010).unwrap();

        let target_hid = *p
            .heroes
            .iter()
            .find(|(_, h)| !gserver_data::is_protagonist_htid(h.htid))
            .map(|(k, _)| k)
            .expect("companion hero");
        let add_lv = (rng.next_u64() % 5 + 1) as u32;
        p.hero_level_up_vnsg2(target_hid, add_lv, 1_795_500_020)
            .expect("hero_level_up_vnsg2");

        assert_eq!(count_template_in_profile(&p, 10_012), stones_10012);
        assert_eq!(count_template_in_profile(&p, 10_014), stones_10014);

        let main_bag = p.inventory.to_vnsg2_bag_info();
        let tm_bag = p.inventory.to_vnsg2_tm_bag_info();
        let wh_key = BagType::WareHouse.vnsg2_key();
        assert_eq!(
            main_bag
                .get(wh_key)
                .and_then(|v| v.as_object())
                .map(|m| m.len()),
            Some(0),
            "Mainline bag.bagInfo must omit TM-only WareHouse items"
        );
        assert_eq!(
            tm_bag
                .get(wh_key)
                .and_then(|v| v.as_object())
                .map(|m| m.len()),
            Some(1),
            "TM tmBag.bagInfo must include WareHouse items"
        );
    }
}

#[test]
fn pbt_i3_i7_i16_i17_cross_system_invariants() {
    // I3: Unvalidated skill heroes 283 & 501 rejected; all valid heroes resolve validated skill IDs
    assert!(!is_valid_hero_htid(283));
    assert!(!is_valid_hero_htid(501));
    for htid in 1..=120_000u32 {
        if is_valid_hero_htid(htid) {
            let res = resolve_hero_battle_skills_with_awake(htid, 0);
            assert!(is_validated_skill_id(res.normal_skill_id));
            assert!(is_validated_skill_id(res.rage_skill_id));
        }
    }

    // I7: TM S2C push rewrites
    for (src_cb, exp_cb) in [
        ("re.reward.new", "re.tmReward.new"),
        ("dailytask.updateTask", "tmDailytask.updateTask"),
        (
            "sc.achievements.getNewAchievement",
            "sc.tmAchievements.getNewAchievement",
        ),
    ] {
        let mut pkt = PushPacket::new(src_cb, DtoValue::Null, 1_795_500_000);
        rewrite_push_for_tm(&mut pkt);
        assert_eq!(pkt.callback_name, exp_cb);
    }

    // I16: PriceTypeConst alignment (Hero=5, ArenaCoin=9, HeroSoul=15)
    assert_eq!(
        first_triplet_type(RewardEntry::HeroSoul(50).to_triplet_dto()),
        Some(15)
    );
    assert_eq!(
        first_triplet_type(RewardEntry::ArenaCoin(50).to_triplet_dto()),
        Some(9)
    );
    assert_eq!(
        first_triplet_type(
            RewardEntry::Hero {
                htid: 10001,
                count: 1
            }
            .to_triplet_dto()
        ),
        Some(5)
    );

    // I17: tmSwitchFunc.getSwitch under --strict-rpc
    let nanos = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .unwrap()
        .as_nanos();
    let dir = std::env::temp_dir().join(format!("cobalt_pbt_i17_{nanos}"));
    std::fs::create_dir_all(&dir).unwrap();
    let mut cfg = DaemonConfig::strict_all(dir.clone());
    cfg.verify_tickets = false;
    cfg.strict_rpc = true;
    let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
    let world = ServerWorld::open(cfg, mapi).unwrap();

    let mut session = ConnectionSession {
        authenticated_pid: Some("pid_i17".into()),
        qid: "pid_i17".into(),
        group_id: "2900161".into(),
        logged_in_uid: None,
        session_token: "0".into(),
        session_epoch: 0,
        is_tm: false,
        is_royal_city: false,
        is_secondary_channel: false,
    };
    let _ = world.handle_rpc(
        &mut session,
        &RpcRequest::new(
            "user.login",
            vec![Value::map([
                ("pid", Value::String("pid_i17".into())),
                ("qid", Value::String("pid_i17".into())),
                ("serverID", Value::String("game2900161".into())),
            ])],
            "0",
            "cb_login",
        ),
    );
    let tok = session.session_token.clone();
    let _ = world.handle_rpc(
        &mut session,
        &RpcRequest::new(
            "user.createUser",
            vec![Value::Int(1), Value::String("PbtSwitchHero".into())],
            &tok,
            "cb_create",
        ),
    );
    let tok = session.session_token.clone();
    let b4 = world.handle_rpc(
        &mut session,
        &RpcRequest::new("user.getUserBeforLogin", vec![], &tok, "cb_b4"),
    );
    let uid = b4.caller_envelopes[0]
        .ret
        .get_field("uid")
        .and_then(Value::as_i64)
        .expect("uid from getUserBeforLogin");
    let tok = session.session_token.clone();
    let _ = world.handle_rpc(
        &mut session,
        &RpcRequest::new(
            "user.userLogin",
            vec![Value::Int(uid as i32)],
            &tok,
            "cb_ulogin",
        ),
    );

    let tok = session.session_token.clone();
    let sw_reply = world.handle_rpc(
        &mut session,
        &RpcRequest::new("tmSwitchFunc.getSwitch", vec![], &tok, "cb_tmsw"),
    );
    assert_eq!(sw_reply.caller_envelopes[0].err, "ok");
    let _ = std::fs::remove_dir_all(&dir);
}

fn mutate_pbt_db<F>(data_dir: &std::path::Path, uid: u64, ts: u64, f: F)
where
    F: FnOnce(&mut PlayerProfile) -> Result<(), gserver_player::PlayerError>,
{
    let cfg = direct_cfg(data_dir.to_path_buf());
    let mut store =
        PlayerStore::open_turso_only(&cfg.data_dir, cfg.starter).expect("open PlayerStore");
    store.mutate_player(uid, ts, f).expect("mutate_player");
    store.flush_sync().expect("flush_sync");
}

fn read_pbt_db<R, F>(data_dir: &std::path::Path, f: F) -> R
where
    F: FnOnce(&PlayerStore) -> R,
{
    let cfg = direct_cfg(data_dir.to_path_buf());
    let store = PlayerStore::open_turso_only(&cfg.data_dir, cfg.starter).expect("open PlayerStore");
    f(&store)
}

#[test]
fn regression_natural_red_hero_upgrade_stays_on_htid_302() {
    // Natural-red hero Sun Ce (htid=302, init_quality=6) must stay on htid=302 across every
    // hero.upgrade step and NEVER mutate into shadow htid=1302 (which lacks hero_upgrade_ids).
    if let Some(tpl) = hero_by_htid(302) {
        assert_eq!(
            tpl.init_quality, 6,
            "Sun Ce (302) must be natural-red (init_quality=6)"
        );
    }

    let db = progression_costs_db();
    let (meta, steps) = db
        .schedule(false, "hero_upgrade", 302)
        .expect("Sun Ce (302) must have hero_upgrade schedule");
    assert_ne!(
        meta.next_tid, 1302,
        "Natural-red hero 302 schedule must never point to shadow 1302"
    );
    assert!(
        meta.max_step > 0,
        "Sun Ce must have at least 1 upgrade step"
    );

    let dir = TempDirGuard::new("pbt_reg_natural_red_302");
    let cfg = direct_cfg(dir.path.clone());
    let ts: u64 = 1_797_200_000;
    let pid = "pbt_red_302_pid";

    let mut c = DirectWorldClient::open(cfg.clone());
    let uid = c.login_new(pid, "SunCeRedHero", ts);
    c.flush();
    drop(c);

    let mut sun_ce_hid = 0u64;
    mutate_pbt_db(&dir.path, uid, ts + 1, |p| {
        p.hero_bag_buy_times = 100;
        sun_ce_hid = p.summon_hero(302, 80)?;
        p.grant_currency(CurrencyType::Copper, 100_000_000, ts + 1);
        p.grant_currency(CurrencyType::Gold, 100_000, ts + 1);
        for step in steps {
            for &(tid, qty) in &step.items {
                if tid > 0 && qty > 0 {
                    p.add_item(tid, qty, ts + 1)?;
                }
            }
            for &(dup_htid, qty) in &step.extra {
                for _ in 0..qty {
                    p.summon_hero(dup_htid, 1)?;
                }
            }
        }
        Ok(())
    });

    let mut c = DirectWorldClient::open(cfg);
    c.relogin(pid, uid, ts + 5);

    for step_idx in 0..meta.max_step {
        let (ret, envs) = c.ok_with_envs(
            "hero.upgrade",
            vargs![sun_ce_hid as i32],
            ts + 10 + u64::from(step_idx),
        );
        assert_eq!(
            ret.i64("htid"),
            Some(302),
            "Sun Ce mutated away from htid=302 at step {step_idx}: {ret:?}"
        );
        assert_eq!(
            ret.i64("upgrade_level"),
            Some(i64::from(step_idx + 1)),
            "Sun Ce upgrade_level mismatch at step {step_idx}"
        );
        if !steps
            .get(step_idx as usize)
            .is_none_or(|s| s.items.is_empty())
        {
            assert!(
                envs.iter()
                    .any(|e| e.callback_name.as_deref() == Some("bag.update")),
                "hero.upgrade step {step_idx} must push bag.update"
            );
        }
    }

    // One more upgrade past max_step must fail cleanly with hero_max_upgrade_level.
    let err = c.err(
        "hero.upgrade",
        vargs![sun_ce_hid as i32],
        ts + 10 + u64::from(meta.max_step),
    );
    assert!(
        err.contains("hero_max_upgrade_level"),
        "expected hero_max_upgrade_level, got {err}"
    );
    c.flush();

    read_pbt_db(&dir.path, |store| {
        let mp = store.get_main_player(uid).expect("main player");
        let h = mp.heroes.get(&sun_ce_hid).expect("Sun Ce present");
        assert_eq!(
            h.htid, 302,
            "Persisted Sun Ce htid must remain 302 (never 1302)"
        );
        assert_eq!(h.upgrade_level, meta.max_step);
    });
}

#[test]
fn regression_exchange_compose_normal_item_normal_composite_after() {
    // Regression: `exchange.composeNormal` for `item_normal` `composite_after` recipes
    // (tid=18217 -> 18218 x30) must deduct exact fragments, grant target item, and push bag.update.
    let db = progression_costs_db();
    let (aim_tid, need_num) = db
        .frag_recipe(false, 18_217)
        .expect("item_normal composite_after recipe for 18217 must exist");
    assert_eq!(aim_tid, 18_218, "18217 must compose into 18218");
    assert_eq!(need_num, 30, "18217 -> 18218 must require 30 fragments");

    let dir = TempDirGuard::new("pbt_reg_compose_normal_18217");
    let cfg = direct_cfg(dir.path.clone());
    let ts: u64 = 1_797_210_000;
    let pid = "pbt_compose_normal_pid";

    let mut c = DirectWorldClient::open(cfg.clone());
    let uid = c.login_new(pid, "ComposeNorm", ts);
    c.flush();
    drop(c);

    // Seed 65 of 18217 (enough for 2x compose = 60, leaving 5) and ensure 0 of 18218.
    mutate_pbt_db(&dir.path, uid, ts + 1, |p| {
        let cur_src = p.inventory.count_by_template(18_217) as u32;
        if cur_src > 0 {
            let _ = p.remove_item_by_template_with_delta(18_217, cur_src);
        }
        let cur_dst = p.inventory.count_by_template(18_218) as u32;
        if cur_dst > 0 {
            let _ = p.remove_item_by_template_with_delta(18_218, cur_dst);
        }
        p.add_item(18_217, 65, ts + 1)?;
        Ok(())
    });

    let mut c = DirectWorldClient::open(cfg);
    c.relogin(pid, uid, ts + 5);

    // Negative: requesting 3x (needs 90 > 65) must fail without mutating bag.
    let err = c.err("exchange.composeNormal", vargs![18_217, 3], ts + 6);
    assert!(
        err.contains("insufficient_item_count"),
        "expected insufficient_item_count, got {err}"
    );

    // Positive: requesting 2x consumes 60 of 18217, grants 2 of 18218, pushes bag.update.
    let (ret, envs) = c.ok_with_envs("exchange.composeNormal", vargs![18_217, 2], ts + 7);
    assert_eq!(ret.as_str(), Some("ok"));
    assert!(
        envs.iter()
            .any(|e| e.callback_name.as_deref() == Some("bag.update")),
        "exchange.composeNormal must push bag.update"
    );
    c.flush();

    read_pbt_db(&dir.path, |store| {
        let mp = store.get_main_player(uid).expect("main player");
        assert_eq!(
            mp.inventory.count_by_template(18_217),
            5,
            "65 - (2 * 30) = 5 fragments remaining"
        );
        assert_eq!(
            mp.inventory.count_by_template(18_218),
            2,
            "2 target items (18218) must be granted"
        );
    });
}

#[test]
fn regression_activity_recharge_customize_batch_claim_chosen_triplets() {
    // Regression: `activityRechargeCustomize.receiveReward` batch claim (count=15 with chosen
    // reward triplets) grants exact count * chosen items, pushes bag.update, and updates num_info.
    let dir = TempDirGuard::new("pbt_reg_recharge_customize");
    let cfg = direct_cfg(dir.path.clone());
    let ts: u64 = 1_797_220_000;
    let pid = "pbt_recharge_cust_pid";

    let mut c = DirectWorldClient::open(cfg.clone());
    let uid = c.login_new(pid, "CustomBatch", ts);
    c.flush();
    drop(c);

    // Clear target items 18217 and 16012 so deltas are exact.
    mutate_pbt_db(&dir.path, uid, ts + 1, |p| {
        for tid in [18_217u32, 16_012] {
            let cur = p.inventory.count_by_template(tid) as u32;
            if cur > 0 {
                let _ = p.remove_item_by_template_with_delta(tid, cur);
            }
        }
        Ok(())
    });

    let mut c = DirectWorldClient::open(cfg);
    c.relogin(pid, uid, ts + 5);

    let rid = 3i32;
    let count = 15i32;
    let chosen_a_per = 2i32;
    let chosen_b_per = 4i32;

    // Choose reward slots first (mirrors Lua client flow).
    c.ok(
        "activityRechargeCustomize.chooseRewardGift",
        vargs![rid, tdense![1, 2]],
        ts + 6,
    );

    // Batch claim count=15 with chosen triplets scaled by count: (4, 18217, 15*2), (4, 16012, 15*4).
    let triplets = Value::dense_array(vec![
        tdense![4, 18_217, count * chosen_a_per],
        tdense![4, 16_012, count * chosen_b_per],
    ]);
    let (ret, envs) = c.ok_with_envs(
        "activityRechargeCustomize.receiveReward",
        vargs![rid, count, triplets],
        ts + 7,
    );
    assert_eq!(ret.as_str(), Some("ok"));
    assert!(
        envs.iter()
            .any(|e| e.callback_name.as_deref() == Some("bag.update")),
        "activityRechargeCustomize.receiveReward must push bag.update"
    );

    // Verify getInfo reflects updated num_info["3"] == 15.
    let info = c.ok("activityRechargeCustomize.getInfo", vec![], ts + 8);
    let num_for_rid = info
        .get_field("num_info")
        .and_then(|m| m.get_field("3"))
        .and_then(Value::as_i64);
    assert_eq!(
        num_for_rid,
        Some(i64::from(count)),
        "num_info['3'] must equal batch claim count=15: {info:?}"
    );
    c.flush();

    read_pbt_db(&dir.path, |store| {
        let mp = store.get_main_player(uid).expect("main player");
        assert_eq!(
            mp.inventory.count_by_template(18_217),
            u64::from((count * chosen_a_per) as u32),
            "must grant exact count * chosen_a_per of 18217"
        );
        assert_eq!(
            mp.inventory.count_by_template(16_012),
            u64::from((count * chosen_b_per) as u32),
            "must grant exact count * chosen_b_per of 16012"
        );
    });
}

#[test]
fn regression_copy_sweep_10000x_and_stamina_cap_non_negative_currencies() {
    // Regression: Copy sweep up to 10,000x (or capped by stamina) succeeds without panic
    // and preserves non-negative currencies clamped to MAX_LUA_SAFE_INT.
    let dir = TempDirGuard::new("pbt_reg_copy_sweep_10k");
    let cfg = direct_cfg(dir.path.clone());
    let ts: u64 = 1_797_230_000;
    let pid = "pbt_copy_sweep_10k_pid";

    let mut c = DirectWorldClient::open(cfg.clone());
    let uid = c.login_new(pid, "Sweep10kHero", ts);

    // Clear stage 1001 / 100101 with 3 stars so sweep is unlocked.
    c.ok("copy.attack", vargs![1001, 100_101], ts + 1);
    c.ok(
        "copy.pass",
        vargs![1001, 100_101, Value::empty_array()],
        ts + 2,
    );

    // 1. Stamina-capped negative check: requesting 10,000x with insufficient execution fails cleanly.
    let pre_exec = c
        .ok("user.getUser", vec![], ts + 3)
        .i64("execution")
        .unwrap_or(0);
    let err = c.err("copy.sweep", vargs![1001, 100_101, 10_000, 0, true], ts + 4);
    assert_eq!(err, "not_enough_execution");
    let post_fail_exec = c
        .ok("user.getUser", vec![], ts + 5)
        .i64("execution")
        .unwrap_or(0);
    assert_eq!(
        post_fail_exec, pre_exec,
        "failed 10,000x sweep must not deduct execution"
    );
    c.flush();
    drop(c);

    // 2. Seed abundant execution (100,000) and run full 10,000x sweep with ignore_cap=true.
    mutate_pbt_db(&dir.path, uid, ts + 6, |p| {
        p.grant_currency(CurrencyType::Execution, 100_000, ts + 6);
        Ok(())
    });

    let mut c = DirectWorldClient::open(cfg);
    c.relogin(pid, uid, ts + 10);
    let exec_before = c
        .ok("user.getUser", vec![], ts + 11)
        .i64("execution")
        .unwrap();
    let sweep_ret = c.ok(
        "copy.sweep",
        vargs![1001, 100_101, 10_000, 0, true],
        ts + 12,
    );
    let rounds = crate::common::val_dense(&sweep_ret).expect("copy.sweep returns dense array");
    assert_eq!(
        rounds.len(),
        1,
        "10,000x sweep (>50 rounds) aggregates into 1 summary entry"
    );
    assert!(
        rounds[0].i64("exp").unwrap_or(0) > 0,
        "10,000x sweep must award positive total exp"
    );

    let user_after = c.ok("user.getUser", vec![], ts + 13);
    let exec_after = user_after.i64("execution").unwrap();
    assert!(
        exec_after >= 0 && exec_after < exec_before,
        "execution must decrease and stay non-negative: before={exec_before}, after={exec_after}"
    );
    c.flush();

    read_pbt_db(&dir.path, |store| {
        let mp = store.get_main_player(uid).expect("main player");
        for cty in [
            CurrencyType::Copper,
            CurrencyType::Gold,
            CurrencyType::Execution,
            CurrencyType::Energy,
            CurrencyType::HeroSoul,
        ] {
            let v = mp.currency(cty);
            assert!(
                v <= MAX_LUA_SAFE_INT,
                "Currency {cty:?} exceeded MAX_LUA_SAFE_INT after 10k sweep: {v}"
            );
        }
    });
}

#[test]
fn regression_hero_awake_rollover_5_per_rank_max_6_and_spirit_exp_never_negative() {
    // Part A: Hero awake rollover (5 levels/rank, max rank 6).
    let db = progression_costs_db();
    let mut p = PlayerProfile::new_character(
        99_101,
        "pid_awake_reg",
        "2900161",
        1,
        "AwakeRollover",
        1_797_240_000,
        &StarterPackConfig::default(),
    )
    .expect("new_character");
    p.hero_bag_buy_times = 100;
    let target_hid = p.protagonist_hid;
    let target_htid = p.heroes[&target_hid].htid;
    let base_htid = db.hero_base_htid(false, target_htid);

    // Seed exact materials for all 30 steps (6 ranks * 5 levels/rank).
    for step_idx in 0..30u32 {
        if let Some((_, step)) = db
            .step(false, "hero_awake", target_htid, step_idx)
            .or_else(|| db.step(false, "hero_awake", base_htid, step_idx))
        {
            if step.copper > 0 {
                p.grant_currency(CurrencyType::Copper, step.copper, 1_797_240_001);
            }
            if step.gold > 0 {
                p.grant_currency(CurrencyType::Gold, step.gold, 1_797_240_001);
            }
            for &(tid, qty) in &step.items {
                if tid > 0 && qty > 0 {
                    p.add_item(tid, qty, 1_797_240_001).unwrap();
                }
            }
            for &(dup_htid, qty) in &step.extra {
                for _ in 0..qty {
                    p.summon_hero(dup_htid, 1).unwrap();
                }
            }
        } else {
            p.add_item(10_031, 60 + (step_idx % 5) * 30, 1_797_240_001)
                .unwrap();
        }
    }

    for step_idx in 0..30u32 {
        let (rk, lv, _, _) = p
            .awake_hero_db(target_hid, 1_797_240_010 + u64::from(step_idx))
            .expect("awake_hero_db step");
        let expected_rk = (step_idx + 1) / 5;
        let expected_lv = (step_idx + 1) % 5;
        assert_eq!(
            (rk, lv),
            (expected_rk, expected_lv),
            "hero.awake rollover mismatch at step {step_idx}: expected ({expected_rk}, {expected_lv}), got ({rk}, {lv})"
        );
    }
    assert_eq!(p.heroes[&target_hid].awake_rank, 6);
    assert_eq!(p.heroes[&target_hid].awake_level, 0);
    // 31st call past max rank 6 must fail cleanly.
    let over = p.awake_hero_db(target_hid, 1_797_240_100);
    assert!(
        over.is_err(),
        "awake_hero_db past max rank 6 must return error"
    );

    // Part B: Spirit level-up EXP never goes negative (reinforce_exp >= curve.total_exp_for_level(level)).
    let mut rng = SplitMix64::new(0x5b12_1720_2600_9999);
    let spirit_tids = [201_001u32, 202_001, 203_001, 204_001, 204_015];
    for &sp_tid in &spirit_tids {
        let sp_id = p.add_item(sp_tid, 1, 1_797_240_200).unwrap()[0].item_id;
        let curve_id = PlayerProfile::spirit_exp_curve_id(sp_tid);
        let curve = authentic_exp_curve(curve_id).expect("spirit exp curve");
        p.grant_currency(CurrencyType::SpiritCoin, 50_000_000, 1_797_240_200);

        let mut prev_lv = 1u32;
        let mut prev_exp = 0u32;
        for step in 0..25u64 {
            if prev_lv >= curve.max_level() {
                break;
            }
            let coin_exp = rng.range_u64(1, 25_000);
            let out = p
                .reinforce_spirit_vnsg2(sp_id, &[], coin_exp, 1_797_240_210 + step)
                .expect("reinforce_spirit_vnsg2");
            let floor = curve.total_exp_for_level(out.level);
            assert!(
                u64::from(out.exp) >= floor,
                "Spirit tid={sp_tid} lv={} exp={} < curve floor={floor} (would go negative in UI!)",
                out.level,
                out.exp
            );
            assert!(out.level >= prev_lv && out.level <= curve.max_level());
            assert!(out.exp >= prev_exp);
            prev_lv = out.level;
            prev_exp = out.exp;
        }
    }
}
