//! Stateful Property-Based Tests (Layer 3):
//! 1. Atomic Rollback invariant (RAM state + SQLite WAL 100% unchanged on mid-way failure).
//! 2. Time-Travel / Daily, Weekly & Monthly UTC+7 Rollover invariant.
//! 3. Combat Parity invariant (`gserver-data::combat_calc` vs `gserver-player::squad_calc`).

use std::path::Path;

use crate::common::{direct_cfg, DirectWorldClient, TempDirGuard, ValExt};
use gserver_data::AuthenticGameDb;
use gserver_player::bag::BagType;
use gserver_player::{
    utc7_month_index, utc7_week_index, CurrencyType, LogicalClock, PlayerError, PlayerProfile,
    PlayerStore, StarterPackConfig, MAX_LUA_SAFE_INT, SECS_PER_DAY, UTC7_OFFSET_SECS,
};
use gserver_protocol::Value;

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
        lo + (self.next_u64() % (hi - lo + 1))
    }
}

fn snapshot_sqlite_profile(data_dir: &Path, uid: u64) -> (u64, String) {
    let cfg = direct_cfg(data_dir.to_path_buf());
    let store = PlayerStore::open_turso_only(&cfg.data_dir, cfg.starter).expect("open PlayerStore");
    let p = store.get_main_player(uid).expect("main player in SQLite");
    (p.revision, p.to_storage_json_string())
}

fn mutate_store_offline<F>(data_dir: &Path, uid: u64, ts: u64, f: F)
where
    F: FnOnce(&mut PlayerProfile) -> Result<(), PlayerError>,
{
    let cfg = direct_cfg(data_dir.to_path_buf());
    let mut store =
        PlayerStore::open_turso_only(&cfg.data_dir, cfg.starter).expect("open PlayerStore");
    store.mutate_player(uid, ts, f).expect("mutate_player");
    store.flush_sync().expect("flush_sync");
}

#[test]
fn pbt_state_machine_atomic_rollback_ram_and_sqlite_wal() {
    // 1. Direct PlayerStore mid-way failure rollback (RAM + SQLite WAL identical).
    let dir_store = TempDirGuard::new("pbt_sm_atomic_store");
    let cfg_store = direct_cfg(dir_store.path.clone());
    let ts: u64 = 1_797_300_000;
    let uid: u64;
    {
        let mut c = DirectWorldClient::open(cfg_store.clone());
        uid = c.login_new("pbt_atomic_store_pid", "AtomicStoreHero", ts);
        c.flush();
    }

    {
        let mut store = PlayerStore::open_turso_only(&cfg_store.data_dir, cfg_store.starter)
            .expect("open store");
        let before_ram = store
            .get_main_player(uid)
            .expect("player in RAM")
            .to_storage_json_string();
        let before_rev = store.get_main_player(uid).unwrap().revision;
        let (before_wal_rev, before_wal) = snapshot_sqlite_profile(&dir_store.path, uid);
        assert_eq!(before_rev, before_wal_rev);
        assert_eq!(before_ram, before_wal);

        // Mutate copper, add item, and level hero, then fail mid-way!
        let err = store.mutate_player(uid, ts + 5, |p| {
            p.consume_currency(CurrencyType::Copper, 12_345, ts + 5)?;
            p.add_item(18_217, 10, ts + 5)?;
            if let Some(h) = p.heroes.get_mut(&p.protagonist_hid) {
                h.level = h.level.saturating_add(5);
            }
            Err::<(), PlayerError>(PlayerError::InsufficientItemCount {
                template_id: 19_008,
                available: 0,
                required: 360,
            })
        });
        assert!(err.is_err(), "mid-way failing mutation must return Err");
        store
            .flush_sync()
            .expect("flush_sync after failed mutation");

        let after_ram = store
            .get_main_player(uid)
            .expect("player in RAM")
            .to_storage_json_string();
        let after_rev = store.get_main_player(uid).unwrap().revision;
        assert_eq!(
            after_rev, before_rev,
            "RAM revision must not advance on Err"
        );
        assert_eq!(
            after_ram, before_ram,
            "RAM profile must be 100% identical on Err"
        );

        let (after_wal_rev, after_wal) = snapshot_sqlite_profile(&dir_store.path, uid);
        assert_eq!(
            after_wal_rev, before_wal_rev,
            "SQLite WAL revision must not advance on Err"
        );
        assert_eq!(
            after_wal, before_wal,
            "SQLite WAL profile must be 100% identical on Err"
        );
    }

    // 2. End-to-end RPC state machine: interleave valid mutations with mid-way failing RPCs
    //    (insufficient secondary material, bag full, invalid/negative IDs).
    let dir = TempDirGuard::new("pbt_sm_atomic_rpc");
    let cfg = direct_cfg(dir.path.clone());
    let pid = "pbt_atomic_rpc_pid";
    let mut c = DirectWorldClient::open(cfg.clone());
    let uid = c.login_new(pid, "AtomicRpcHero", ts);
    c.flush();
    drop(c);

    let (protag_hid, arm_id, godarm_id) = {
        let mut ids = (0u64, 0u64, 0u64);
        mutate_store_offline(&dir.path, uid, ts + 1, |p| {
            // Seed primary material ONLY (e.g. Copper/Gold + partial stones) so secondary checks fail!
            p.grant_currency(CurrencyType::Copper, 20_000_000, ts + 1);
            p.grant_currency(CurrencyType::Gold, 50_000, ts + 1);
            // Clear upgrade materials so secondary material checks fail cleanly.
            for tid in [18_201u32, 18_219, 10_021, 10_022, 19_008, 10_031, 10_030] {
                let n = p.inventory.count_by_template(tid) as u32;
                if n > 0 {
                    let _ = p.remove_item_by_template_with_delta(tid, n);
                }
            }
            // Give ONLY primary material 10_021 (enough), but 0 of secondary 10_022 for armEvolve!
            p.add_item(10_021, 100, ts + 1)?;
            // Give fragments for arm compose, then fill Arm bag to max_grids so bag-full triggers!
            p.add_item(3_116_001, 20, ts + 1)?;
            ids.0 = p.protagonist_hid;
            ids.1 = p.add_item(116_001, 1, ts + 1)?[0].item_id;
            ids.2 = p.add_item(501_001, 1, ts + 1)?[0].item_id;
            let used = p
                .inventory
                .bags
                .get(&BagType::Arm)
                .map_or(0, |m| m.len() as u32);
            let max_g = p
                .inventory
                .grid_max_num
                .get(&BagType::Arm)
                .copied()
                .unwrap_or_else(|| BagType::Arm.default_max_grids());
            for _ in used..max_g {
                p.add_item(116_001, 1, ts + 1)?;
            }
            Ok(())
        });
        ids
    };

    let mut c = DirectWorldClient::open(cfg);
    c.relogin(pid, uid, ts + 5);
    c.flush();

    let failing_ops: Vec<(&str, Vec<Value>)> = vec![
        // Insufficient secondary material (has 10_021 & copper, missing 10_022 / dup)
        ("forge.armEvolve", vargs![arm_id as i32]),
        ("forge.godArmUpgrade", vargs![godarm_id as i32]),
        ("heroGold.promote", vargs![protag_hid as i32]),
        ("hero.awake", vargs![protag_hid as i32]),
        // Bag full on non-stackable arm fragment compose
        ("exchange.composeArm", vargs![3_116_001, 1]),
        // Invalid / negative IDs
        ("hero.upgrade", vargs![-1]),
        ("hero.upgrade", vargs![999_999_999]),
        ("exchange.composeNormal", vargs![0, 1]),
        ("exchange.composeNormal", vargs![999_999, 1]),
        ("forge.armEvolve", vargs![999_999_999]),
        ("dress.strengthen", vargs![999]),
        ("copy.sweep", vargs![1001, 100_101, 10_000, 0, true]),
    ];

    let mut rng = SplitMix64::new(0xa70a_1c50_11ba_c401);
    let steps: u64 = std::env::var("PROPTEST_CASES")
        .ok()
        .and_then(|v| v.parse::<u64>().ok())
        .map(|n| n.clamp(12, 64))
        .unwrap_or(16);
    let (mut wal_rev_before, mut wal_json_before) = snapshot_sqlite_profile(&dir.path, uid);
    for step in 0..steps {
        let cur_ts = ts + 10 + step;
        let idx = (rng.next_u64() as usize) % failing_ops.len();
        let (method, args) = &failing_ops[idx];

        let ram_user_before = c.ok("user.getUser", vec![], cur_ts);
        let ram_bag_before = c.ok("bag.bagInfo", vec![Value::empty_array()], cur_ts);

        let _err = c.err(method, args.clone(), cur_ts);
        c.flush();

        let ram_user_after = c.ok("user.getUser", vec![], cur_ts);
        let ram_bag_after = c.ok("bag.bagInfo", vec![Value::empty_array()], cur_ts);
        let (wal_rev_after, wal_json_after) = snapshot_sqlite_profile(&dir.path, uid);

        assert_eq!(
            ram_user_after, ram_user_before,
            "step {step} ({method}): RAM user.getUser mutated on failed RPC"
        );
        assert_eq!(
            ram_bag_after, ram_bag_before,
            "step {step} ({method}): RAM bag.bagInfo mutated on failed RPC"
        );
        assert_eq!(
            wal_rev_after, wal_rev_before,
            "step {step} ({method}): SQLite WAL revision changed on failed RPC"
        );
        assert_eq!(
            wal_json_after, wal_json_before,
            "step {step} ({method}): SQLite WAL state changed on failed RPC"
        );
        wal_rev_before = wal_rev_after;
        wal_json_before = wal_json_after;
    }
}

#[test]
fn pbt_state_machine_time_travel_daily_weekly_monthly_rollover() {
    // 2026-01-01 23:55:00 UTC+7 == 2026-01-01 16:55:00 UTC.
    let day0_midnight = 1_767_200_400u64; // 2026-01-01 00:00:00 UTC+7
    assert_eq!((day0_midnight + UTC7_OFFSET_SECS) % SECS_PER_DAY, 0);
    let clock0 = LogicalClock::from_unix_ts(day0_midnight + SECS_PER_DAY - 300); // 23:55:00 UTC+7
    let clock_d1 = clock0.advance_secs(600); // Day +1 (00:05:00 UTC+7)
    let clock_w1 = clock_d1.advance_days(7); // Week +1 (crosses Monday 00:00 UTC+7)
    let clock_m1 = clock_w1.advance_days(30); // Month +1 (crosses 30-day cycle)

    assert_eq!(clock0.logical_day() + 1, clock_d1.logical_day());
    assert!(
        utc7_week_index(clock_w1.unix_ts()) > utc7_week_index(clock_d1.unix_ts()),
        "advancing 7 days must cross weekly boundary"
    );
    assert!(
        utc7_month_index(clock_m1.unix_ts()) > utc7_month_index(clock_w1.unix_ts()),
        "advancing 30 days must cross monthly boundary"
    );

    let dir = TempDirGuard::new("pbt_sm_time_travel");
    let cfg = direct_cfg(dir.path.clone());
    let pid = "pbt_time_travel_pid";

    let mut c = DirectWorldClient::open(cfg.clone());
    let uid = c.login_new(pid, "TimeTravelHero", clock0.unix_ts() - 60);

    // Checkpoints: Day 0, Day +1 (midnight rollover), Week +1, Month +1.
    let checkpoints = [
        ("day0", clock0),
        ("day1_midnight", clock_d1),
        ("week1_boundary", clock_w1),
        ("month1_boundary", clock_m1),
    ];

    let mut prev_copper = 0i64;
    for (label, clk) in checkpoints {
        let ts = clk.unix_ts();
        // Relogin triggers rollover across day/week/month boundaries cleanly.
        c.relogin(pid, uid, ts);

        // 1. Daily sign-in: first claim ok, duplicate on same day fails.
        c.ok("sign.signToday", vec![], ts + 1);
        let dup_sign = c.err("sign.signToday", vec![], ts + 2);
        assert!(
            !dup_sign.is_empty(),
            "{label}: duplicate sign.signToday must fail"
        );

        // 2. VIP daily benefit: first claim ok, duplicate on same day fails.
        c.ok("vipBenefit.makeAllDailyBenefit", vec![], ts + 3);
        let dup_vip = c.err("vipBenefit.makeAllDailyBenefit", vec![], ts + 4);
        assert!(
            !dup_vip.is_empty(),
            "{label}: duplicate vipBenefit.makeAllDailyBenefit must fail"
        );

        // 3. Festival daily counters (8Years lucky daily + free gift): once per day.
        c.ok("activity8Years.recvLuckyDailyReward", vec![], ts + 5);
        let _ = c.err("activity8Years.recvLuckyDailyReward", vec![], ts + 6);
        c.ok("activity8Years.buyFreeGift", vargs![4], ts + 7);
        let _ = c.err("activity8Years.buyFreeGift", vargs![4], ts + 8);

        // 4. Daily accumulator (`user.buyCopper`) works fresh after each rollover.
        c.ok("user.buyCopper", vargs![1], ts + 9);

        let user = c.ok("user.getUser", vec![], ts + 10);
        let copper = user.i64("copper").unwrap_or(-1);
        let gold = user.i64("gold_num").unwrap_or(-1);
        assert!(
            copper >= prev_copper && copper >= 0,
            "{label}: copper must stay non-negative and never drop across rollovers"
        );
        assert!(gold >= 0, "{label}: gold must stay non-negative");
        prev_copper = copper;

        c.flush();
        let store =
            PlayerStore::open_turso_only(&cfg.data_dir, cfg.starter.clone()).expect("open store");
        let mp = store.get_main_player(uid).expect("main player");
        assert_eq!(
            mp.last_daily_reset_day(),
            clk.logical_day(),
            "{label}: last_daily_reset_day must track logical clock day"
        );
        assert!(mp.currency(CurrencyType::Copper) <= MAX_LUA_SAFE_INT);
        assert!(mp.currency(CurrencyType::Gold) <= MAX_LUA_SAFE_INT);
    }

    // Verify direct PlayerProfile::rollover_daily_at resets daily accumulators cleanly across midnight.
    let mut prof = PlayerProfile::new_character(
        99_500,
        "pid_rollover_direct",
        "2900161",
        1,
        "RolloverDirect",
        clock0.unix_ts(),
        &StarterPackConfig::default(),
    )
    .expect("new_character");
    prof.buy_copper_accum = 7;
    prof.buy_execution_accum = 4;
    prof.inventory.daily_use.insert(16_012, 5);
    assert!(!prof.rollover_daily_at(clock0));
    assert!(prof.rollover_daily_at(clock_d1));
    assert_eq!(prof.buy_copper_accum, 0);
    assert_eq!(prof.buy_execution_accum, 0);
    assert!(prof.inventory.daily_use.is_empty());
    assert_eq!(prof.last_daily_reset_day(), clock_d1.logical_day());
    // Idempotent on second call for same day.
    assert!(!prof.rollover_daily_at(clock_d1));
}

#[test]
fn pbt_combat_calc_and_squad_calc_parity() {
    let mut rng = SplitMix64::new(0xc0ab_a750_0ad1_9999);
    let mut profile = PlayerProfile::new_character(
        99_600,
        "pid_combat_parity",
        "2900161",
        1,
        "CombatParity",
        1_797_320_000,
        &StarterPackConfig::default(),
    )
    .expect("new_character");
    profile.level = 120;
    profile.hero_bag_buy_times = 50;

    // Build a standard 6-hero squad (protagonist in slot 1 + 5 authentic heroes in slots 2..=6).
    let squad_htids = [101u32, 102, 201, 202, 302];
    let mut deployed_hids = vec![profile.protagonist_hid];
    for (idx, &htid) in squad_htids.iter().enumerate() {
        let hid = profile.summon_hero(htid, 80).expect("summon squad hero");
        let slot = (idx + 2) as u8;
        profile
            .set_hero_to_position(slot, hid)
            .expect("deploy hero to slot");
        deployed_hids.push(hid);
    }

    // Equip standard gear (arm + fashion) to exercise full squad_calc -> combat_calc path.
    let arm_gid = profile.add_item(116_001, 1, 1_797_320_001).unwrap()[0].gid;
    let _ = profile.equip_item(1, gserver_player::EquipSlotType::Weapon, arm_gid);
    profile.dress_info.insert(7, 3);
    profile.recalculate_fight_force();

    let db = AuthenticGameDb::global();
    let mut prev_fc = profile.fc;
    assert!(
        prev_fc > 0,
        "standard 6-hero squad must have positive fight_force"
    );

    let trials: u64 = std::env::var("PROPTEST_CASES")
        .ok()
        .and_then(|v| v.parse::<u64>().ok())
        .map(|n| n.clamp(15, 250))
        .unwrap_or(15);
    for trial in 0..trials {
        // Deterministically level up a deployed hero and verify combat_calc == squad_calc parity.
        let pick = deployed_hids[(rng.next_u64() as usize) % deployed_hids.len()];
        if let Some(h) = profile.heroes.get_mut(&pick) {
            h.level = (h.level + rng.range_u64(1, 3) as u32).min(120);
            h.evolve_level = (h.evolve_level + 1).min(12);
        }
        profile.recalculate_fight_force();

        let direct_input = profile.build_squad_calc_input();
        let combat_calc_out = db.compute_squad(&direct_input);
        let squad_calc_out = profile.compute_squad_combat_stats();

        assert_eq!(
            combat_calc_out.total_fight_force, squad_calc_out.total_fight_force,
            "trial {trial}: combat_calc vs squad_calc total_fight_force mismatch"
        );
        assert_eq!(
            profile.fc, combat_calc_out.total_fight_force,
            "trial {trial}: profile.fc must equal combat_calc total_fight_force"
        );
        assert!(
            profile.fc >= prev_fc,
            "trial {trial}: upgrading deployed hero must not reduce fight_force ({prev_fc} -> {})",
            profile.fc
        );
        prev_fc = profile.fc;

        for slot_idx in 0..6 {
            let a = combat_calc_out.slot_stats[slot_idx]
                .as_ref()
                .expect("all 6 slots populated");
            let b = squad_calc_out.slot_stats[slot_idx]
                .as_ref()
                .expect("all 6 slots populated");
            assert_eq!(
                a,
                b,
                "trial {trial} slot {}: HeroCombatStats mismatch",
                slot_idx + 1
            );
            assert!(a.max_hp > 0 && a.effective_atk > 0 && a.fight_force > 0);

            let hero = profile
                .heroes
                .get(&a.hid)
                .expect("deployed hero exists in roster");
            let single = profile.compute_single_hero_combat_stats(hero);
            assert_eq!(
                &single,
                a,
                "trial {trial} slot {}: compute_single_hero_combat_stats must match squad slot",
                slot_idx + 1
            );
        }
    }
}
