//! Cold-restart E2E regression tests for `#123`:
//! 1. Authentic CSV reward delivery into `Bag` (+ `bag.update` push + SQLite persistence) for
//!    `Nạp Đơn` (`activityRechargeReward`), `Hoàn trả nạp` (`recharge`), `Tích lũy tiêu phí`
//!    (`consume`), `Tích lũy đăng nhập` (`loginReward`), and `Hoàn trả mỗi ngày`
//!    (`activityRechargeRebate`).
//! 2. Authentic `activity.db` VIP benefits + 1-click atomic batch RPCs
//!    `vipBenefit.makeAllDailyBenefit` and `user.buyAllVipGift` (with UTC+7 daily reset & cold restart).

use super::*;
use gserver_http::ServerConfig as HttpMapiConfig;
use gserver_player::{CurrencyType, JsonValue as PlayerJson};
use std::collections::{BTreeMap, HashMap, HashSet};
use std::path::PathBuf;
use std::sync::atomic::{AtomicU64, Ordering as AtomicOrdering};

static SUITE_COUNTER: AtomicU64 = AtomicU64::new(1);

macro_rules! vmap {
    ($($k:expr => $v:expr),* $(,)?) => {
        gserver_protocol::Value::map([$(($k, gserver_protocol::Value::from($v))),*])
    };
}

struct TestClient {
    world: Arc<ServerWorld>,
    s: ConnectionSession,
    seq: u32,
}

impl TestClient {
    fn open(cfg: DaemonConfig, mapi: Arc<MapiService>) -> Self {
        Self {
            world: ServerWorld::open(cfg, mapi).expect("open world"),
            s: ConnectionSession::default(),
            seq: 0,
        }
    }

    fn call_with_envelopes(
        &mut self,
        method: &str,
        args: Vec<Value>,
        ts: u64,
    ) -> (String, Value, Vec<S2cEnvelope>) {
        self.seq += 1;
        let cb = format!("{method}_{}", self.seq);
        let tok = if self.s.session_token.is_empty() {
            "0"
        } else {
            self.s.session_token.as_str()
        };
        let req = RpcRequest::new(method, args, tok, cb.clone());
        let out = self.world.handle_rpc_at(&mut self.s, &req, ts);
        let env = out
            .caller_envelopes
            .iter()
            .find(|e| e.callback_name.as_deref() == Some(cb.as_str()))
            .unwrap_or(&out.caller_envelopes[0]);
        (env.err.clone(), env.ret.clone(), out.caller_envelopes)
    }

    fn call(&mut self, method: &str, args: Vec<Value>, ts: u64) -> Value {
        let (err, ret, _) = self.call_with_envelopes(method, args, ts);
        assert_eq!(err, "ok", "RPC `{method}` at ts={ts} failed: err=`{err}`");
        ret
    }

    fn call_expect_bag_push(&mut self, method: &str, args: Vec<Value>, ts: u64) -> Value {
        let (err, ret, envs) = self.call_with_envelopes(method, args, ts);
        assert_eq!(err, "ok", "RPC `{method}` at ts={ts} failed: err=`{err}`");
        let has_bag_push = envs
            .iter()
            .any(|e| e.callback_name.as_deref() == Some("bag.update"));
        assert!(
            has_bag_push,
            "RPC `{method}` must emit `bag.update` push so client Túi refreshes immediately"
        );
        ret
    }

    fn bag_item_counts(&mut self, ts: u64) -> HashMap<u32, u64> {
        fn visit_slot(slot: &Value, seen_ids: &mut HashSet<u64>, counts: &mut HashMap<u32, u64>) {
            let iid = slot
                .get_field("item_id")
                .and_then(Value::as_i64)
                .and_then(|v| u64::try_from(v).ok());
            if let Some(id) = iid {
                if !seen_ids.insert(id) {
                    return;
                }
            }
            if let Some(tid) = slot
                .get_field("item_template_id")
                .and_then(Value::as_i64)
                .and_then(|v| u32::try_from(v).ok())
            {
                let num = slot
                    .get_field("item_num")
                    .and_then(Value::as_i64)
                    .unwrap_or(0)
                    .max(0) as u64;
                *counts.entry(tid).or_insert(0) += num;
            }
        }
        fn visit_bucket(
            bucket: &Value,
            seen_ids: &mut HashSet<u64>,
            counts: &mut HashMap<u32, u64>,
        ) {
            match bucket {
                Value::Object(obj) => {
                    for (_, slot) in &obj.dynamic_members {
                        visit_slot(slot, seen_ids, counts);
                    }
                }
                Value::Array { assoc, dense } => {
                    for (_, slot) in assoc {
                        visit_slot(slot, seen_ids, counts);
                    }
                    for slot in dense {
                        visit_slot(slot, seen_ids, counts);
                    }
                }
                _ => {}
            }
        }
        let bag = self.call("bag.bagInfo", vec![], ts);
        let mut seen_ids = HashSet::new();
        let mut counts: HashMap<u32, u64> = HashMap::new();
        match &bag {
            Value::Object(obj) => {
                for (_, bucket) in &obj.dynamic_members {
                    visit_bucket(bucket, &mut seen_ids, &mut counts);
                }
            }
            Value::Array { assoc, .. } => {
                for (_, bucket) in assoc {
                    visit_bucket(bucket, &mut seen_ids, &mut counts);
                }
            }
            _ => {}
        }
        counts
    }
}

fn make_cfg(prefix: &str, vip: u32, gold: u64) -> (PathBuf, DaemonConfig) {
    let id = SUITE_COUNTER.fetch_add(1, AtomicOrdering::Relaxed);
    let tmp_dir = std::env::temp_dir().join(format!("{prefix}_{}_{id}", std::process::id()));
    let _ = std::fs::remove_dir_all(&tmp_dir);
    let mut cfg = DaemonConfig {
        data_dir: tmp_dir.clone(),
        verify_tickets: false,
        bxh_snapshot_path: None,
        ..DaemonConfig::default()
    };
    cfg.starter.initial_level = 80;
    cfg.starter.initial_vip = vip;
    cfg.starter.gold = gold;
    cfg.starter.copper = 5_000_000;
    (tmp_dir, cfg)
}

fn login_new_char(c: &mut TestClient, pid: &str, uname: &str, ts: u64) -> u64 {
    c.call(
        "user.login",
        vec![vmap!("pid" => pid, "serverID" => "game2900161")],
        ts,
    );
    c.call(
        "user.createUser",
        vec![Value::Int(1), Value::String(uname.into())],
        ts,
    );
    c.call("user.userLogin", vec![], ts);
    c.s.logged_in_uid.expect("uid")
}

fn relogin(c: &mut TestClient, pid: &str, ts: u64) {
    c.call(
        "user.login",
        vec![vmap!("pid" => pid, "serverID" => "game2900161")],
        ts,
    );
    c.call("user.userLogin", vec![], ts);
}

fn delta(after: &HashMap<u32, u64>, before: &HashMap<u32, u64>, tid: u32) -> u64 {
    after
        .get(&tid)
        .copied()
        .unwrap_or(0)
        .saturating_sub(before.get(&tid).copied().unwrap_or(0))
}

fn extract_i32_vec(v: &Value) -> Vec<i32> {
    match v {
        Value::Array { dense, .. } => dense
            .iter()
            .filter_map(Value::as_i64)
            .map(|n| n as i32)
            .collect(),
        _ => Vec::new(),
    }
}

#[test]
fn napon_and_event_pay_grant_authentic_csv_items_to_bag_and_persist_cold_restart() {
    let ts = 1_796_900_000u64;
    let (tmp_dir, cfg) = make_cfg("gserver_napon_csv", 12, 200_000);
    let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));

    let expected_snapshot: HashMap<u32, u64> = {
        let mut c = TestClient::open(cfg.clone(), Arc::clone(&mapi));
        let uid = login_new_char(&mut c, "pid_napon_csv", "NapDonHero", ts);

        // Regression (#132): legacy profile with `max_num=23 > recharge_num=6` on tier `200`
        // must be clamped to `max_num=6` on `activityRechargeReward.getInfo`, `recieveReward`,
        // and subsequent `pay.instantBuy` so Lua `getSingleRechargeStateByNum` renders `Nhận`.
        {
            let mut inner = c.world.inner.lock();
            inner
                .store
                .mutate_player(uid, ts, |p| {
                    let mut entry = BTreeMap::new();
                    entry.insert("max_num".into(), PlayerJson::from(23u64));
                    entry.insert("now_num".into(), PlayerJson::from(4u64));
                    let mut single = BTreeMap::new();
                    single.insert("200".into(), PlayerJson::Object(entry));
                    p.event_state
                        .insert("act_single_recharge".into(), PlayerJson::Object(single));
                    Ok(())
                })
                .expect("seed legacy max_num");
        }
        let info_clamped = c.call("activityRechargeReward.getInfo", vec![], ts);
        let tier200 = info_clamped.get_field("200").expect("tier 200");
        assert_eq!(
            tier200.get_field("max_num").and_then(Value::as_i64),
            Some(6)
        );
        assert_eq!(
            tier200.get_field("now_num").and_then(Value::as_i64),
            Some(4)
        );
        c.call_expect_bag_push(
            "activityRechargeReward.recieveReward",
            vec![Value::Int(200), Value::Int(1)],
            ts,
        );
        c.call(
            "pay.instantBuy",
            vec![vmap!(
                "pay_type" => "00",
                "pay_row" => vmap!("vip_exp" => 2_000)
            )],
            ts,
        );
        let info_after = c.call("activityRechargeReward.getInfo", vec![], ts);
        let tier200_after = info_after.get_field("200").expect("tier 200 after");
        assert_eq!(
            tier200_after.get_field("max_num").and_then(Value::as_i64),
            Some(6)
        );
        assert_eq!(
            tier200_after.get_field("now_num").and_then(Value::as_i64),
            Some(5)
        );

        // Perform real recharges via `pay.instantBuy` (passing `vip_exp` NB just like `PayProxy`)
        // to unlock `Nạp Đơn` tiers 2000 (20000 NB) & 8 (80 NB), `Hoàn trả nạp`, and `Hoàn trả mỗi ngày`,
        // and spend 676 Gold via VIP gifts to unlock `consume`.
        c.call(
            "pay.instantBuy",
            vec![vmap!(
                "pay_type" => "00",
                "pay_row" => vmap!("vip_exp" => 20_000)
            )],
            ts,
        );
        c.call(
            "pay.instantBuy",
            vec![vmap!(
                "pay_type" => "00",
                "pay_row" => vmap!("vip_exp" => 80)
            )],
            ts,
        );
        c.call("user.buyVipGift", vec![Value::Int(2)], ts);
        c.call("user.buyVipGift", vec![Value::Int(3)], ts);

        // 1. Nạp Đơn mốc 20000 NB (`req_rmb = 2000`, Lv80 -> `recharge_reward_16`, `ware_buy_type = 1`):
        //    Exact CSV rewards: 4|21238|40, 4|21210|40, 4|21179|40, 4|21259|1, 4|20358|40
        let before = c.bag_item_counts(ts);
        c.call_expect_bag_push(
            "activityRechargeReward.recieveReward",
            vec![Value::Int(2000)],
            ts,
        );
        let after = c.bag_item_counts(ts);
        assert_eq!(delta(&after, &before, 21_238), 40);
        assert_eq!(delta(&after, &before, 21_210), 40);
        assert_eq!(delta(&after, &before, 21_179), 40);
        assert_eq!(delta(&after, &before, 21_259), 1);
        assert_eq!(delta(&after, &before, 20_358), 40);

        // 2. Nạp Đơn mốc 80 NB (`req_rmb = 8`, `ware_buy_type = 2`, 0-based `select_idx = 1`):
        //    Options: [29237x2, 27600x25, 29010x35, 29009x40, 28694x1] -> picks ONLY 27600x25.
        let before = after;
        c.call_expect_bag_push(
            "activityRechargeReward.recieveReward",
            vec![Value::Int(8), Value::Int(1)],
            ts,
        );
        let after = c.bag_item_counts(ts);
        assert_eq!(delta(&after, &before, 27_600), 25);
        assert_eq!(delta(&after, &before, 29_237), 0);

        // 3. Hoàn trả nạp (`recharge.recieveReward([8, 2])`, 0-based idx 2 -> 4|27864|10):
        let before = after;
        c.call_expect_bag_push(
            "recharge.recieveReward",
            vec![Value::Int(8), Value::Int(2)],
            ts,
        );
        let after = c.bag_item_counts(ts);
        assert_eq!(delta(&after, &before, 27_864), 10);
        assert_eq!(delta(&after, &before, 28_705), 0);

        // 4. Tích lũy tiêu phí (`consume.recieveReward([500])` -> 4|10029|5, 4|10031|5):
        let before = after;
        c.call_expect_bag_push("consume.recieveReward", vec![Value::Int(500)], ts);
        let after = c.bag_item_counts(ts);
        assert_eq!(delta(&after, &before, 10_029), 5);
        assert_eq!(delta(&after, &before, 10_031), 5);

        // 5. Tích lũy đăng nhập: Day 1 (`ware_buy_type=1` -> 22102x5, 22202x5) +
        //    Day 2 (`ware_buy_type=2`, 0-based idx 1 -> 4|10010|4000, NOT 19033):
        let before = after;
        c.call_expect_bag_push("loginReward.make", vec![Value::Int(1)], ts);
        c.call_expect_bag_push("loginReward.make", vec![Value::Int(2), Value::Int(1)], ts);
        let after = c.bag_item_counts(ts);
        assert_eq!(delta(&after, &before, 22_102), 5);
        assert_eq!(delta(&after, &before, 22_202), 5);
        assert_eq!(delta(&after, &before, 10_010), 4_000);
        assert_eq!(delta(&after, &before, 19_033), 0);

        // 6. Hoàn trả mỗi ngày (`activityRechargeRebate.recieveReward`):
        //    Row 1 with 1-based choice 2 -> 4|20813|100 (NOT 19245)
        //    Row 7 with 0 -> all 5 items (20878x70, 20888x20, 28660x40, 28072x1, 19070x20)
        let before = after;
        c.call_expect_bag_push(
            "activityRechargeRebate.recieveReward",
            vec![Value::Int(1), Value::Int(2)],
            ts,
        );
        c.call_expect_bag_push(
            "activityRechargeRebate.recieveReward",
            vec![Value::Int(7), Value::Int(0)],
            ts,
        );
        let after = c.bag_item_counts(ts);
        assert_eq!(delta(&after, &before, 20_813), 100);
        assert_eq!(delta(&after, &before, 19_245), 0);
        assert_eq!(delta(&after, &before, 20_878), 70);
        assert_eq!(delta(&after, &before, 20_888), 20);
        assert_eq!(delta(&after, &before, 28_660), 40);
        assert_eq!(delta(&after, &before, 28_072), 1);
        assert_eq!(delta(&after, &before, 19_070), 20);

        after
    };

    // Cold SQLite restart -> all authentic CSV items must persist in `bag.bagInfo`.
    {
        let mut c = TestClient::open(cfg, mapi);
        relogin(&mut c, "pid_napon_csv", ts + 10);
        let persisted = c.bag_item_counts(ts + 10);
        for tid in [
            21_238u32, 21_210, 21_179, 21_259, 20_358, 27_600, 27_864, 10_029, 10_031, 22_102,
            22_202, 10_010, 20_813, 20_878, 20_888, 28_660, 28_072, 19_070,
        ] {
            assert_eq!(
                persisted.get(&tid).copied().unwrap_or(0),
                expected_snapshot.get(&tid).copied().unwrap_or(0),
                "item template {tid} did not survive cold SQLite restart"
            );
        }
    }

    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn vip_benefit_make_all_daily_and_user_buy_all_vip_gift_e2e_cold_restart() {
    let day_d = 1_796_921_700u64; // 23:55:00 UTC+7
    let day_d1 = day_d + 600; // 00:05:00 UTC+7 (next UTC+7 day)
    let (tmp_dir, cfg) = make_cfg("gserver_vip_batch", 5, 20_000);
    let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));

    let (uid, snapshot_after_day_d) = {
        let mut c = TestClient::open(cfg.clone(), Arc::clone(&mapi));
        let uid = login_new_char(&mut c, "pid_vip_batch", "VipBatchHero", day_d);

        // 1. 1-click `vipBenefit.makeAllDailyBenefit({})` for VIP 5:
        //    Claims tiers 0..=5 -> authentic activity_vip_benefit daily items:
        //    16001: 1+2+3+4+5 = 15, 17002: 1+2+3 = 6, 10203: 1
        let before = c.bag_item_counts(day_d);
        let ret = c.call_expect_bag_push("vipBenefit.makeAllDailyBenefit", vec![], day_d);
        assert_eq!(
            extract_i32_vec(ret.get_field("claimed").expect("claimed")),
            vec![0, 1, 2, 3, 4, 5]
        );
        let after = c.bag_item_counts(day_d);
        assert_eq!(delta(&after, &before, 16_001), 15);
        assert_eq!(delta(&after, &before, 17_002), 6);
        assert_eq!(delta(&after, &before, 10_203), 1);

        // Repeat immediately -> `already_claimed`
        let (err, _, _) = c.call_with_envelopes("vipBenefit.makeAllDailyBenefit", vec![], day_d);
        assert!(err.contains("already_claimed"), "unexpected err: {err}");

        // 2. Authentic `vipBenefit.makeWeeklyBenefit([3])`: sale_price=250 Gold,
        //    items: 4|33003|10
        let gold_before_weekly = c
            .world
            .inner
            .lock()
            .store
            .get_player(uid)
            .expect("player")
            .currency(CurrencyType::Gold);
        let before = after;
        c.call_expect_bag_push("vipBenefit.makeWeeklyBenefit", vec![Value::Int(3)], day_d);
        let after = c.bag_item_counts(day_d);
        assert_eq!(delta(&after, &before, 33_003), 10);
        let gold_after_weekly = c
            .world
            .inner
            .lock()
            .store
            .get_player(uid)
            .expect("player")
            .currency(CurrencyType::Gold);
        assert_eq!(gold_before_weekly - gold_after_weekly, 250);

        // 3. 1-click `user.buyAllVipGift({})` for VIP 5:
        //    Buys VIP 0..=5 -> total_gold = 88+188+288+388+488+688 = 2128
        let before = after;
        let ret = c.call_expect_bag_push("user.buyAllVipGift", vec![], day_d);
        assert_eq!(
            extract_i32_vec(ret.get_field("bought").expect("bought")),
            vec![0, 1, 2, 3, 4, 5]
        );
        assert_eq!(
            ret.get_field("total_gold").and_then(Value::as_i64),
            Some(88 + 188 + 288 + 388 + 488 + 688)
        );
        let after = c.bag_item_counts(day_d);
        assert_eq!(delta(&after, &before, 16_012), 2);
        assert_eq!(delta(&after, &before, 33_011), 1);
        assert_eq!(delta(&after, &before, 124_003), 1);
        assert_eq!(delta(&after, &before, 114_003), 1);

        // Repeat immediately -> `already_claimed`
        let (err, _, _) = c.call_with_envelopes("user.buyAllVipGift", vec![], day_d);
        assert!(err.contains("already_claimed"), "unexpected err: {err}");
        let bought_info = c.call("user.getVipGiftInfo", vec![], day_d);
        assert_eq!(extract_i32_vec(&bought_info), vec![0, 1, 2, 3, 4, 5]);

        let gold_after_buy_all = c
            .world
            .inner
            .lock()
            .store
            .get_player(uid)
            .expect("player")
            .currency(CurrencyType::Gold);
        assert_eq!(gold_after_weekly - gold_after_buy_all, 2_128);

        (uid, after)
    };

    // Cold SQLite restart on same day_d -> claims & bag items persist.
    {
        let mut c = TestClient::open(cfg.clone(), Arc::clone(&mapi));
        relogin(&mut c, "pid_vip_batch", day_d + 10);
        let (err, _, _) =
            c.call_with_envelopes("vipBenefit.makeAllDailyBenefit", vec![], day_d + 10);
        assert!(err.contains("already_claimed"), "unexpected err: {err}");
        let (err, _, _) = c.call_with_envelopes("user.buyAllVipGift", vec![], day_d + 10);
        assert!(err.contains("already_claimed"), "unexpected err: {err}");
        let persisted = c.bag_item_counts(day_d + 10);
        for tid in [
            16_001u32, 17_002, 10_203, 33_003, 16_012, 33_011, 124_003, 114_003,
        ] {
            assert_eq!(
                persisted.get(&tid).copied().unwrap_or(0),
                snapshot_after_day_d.get(&tid).copied().unwrap_or(0),
                "VIP item template {tid} did not persist across cold restart (uid={uid})"
            );
        }
    }

    // Next UTC+7 day (`day_d1`): daily VIP benefit resets cleanly, permanent VIP gifts stay bought!
    {
        let mut c = TestClient::open(cfg, mapi);
        relogin(&mut c, "pid_vip_batch", day_d1);
        let ret = c.call_expect_bag_push("vipBenefit.makeAllDailyBenefit", vec![], day_d1);
        assert_eq!(
            extract_i32_vec(ret.get_field("claimed").expect("claimed")),
            vec![0, 1, 2, 3, 4, 5]
        );
        let (err, _, _) = c.call_with_envelopes("user.buyAllVipGift", vec![], day_d1);
        assert!(err.contains("already_claimed"), "unexpected err: {err}");
    }

    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn player_exp_persists_across_dailytask_discover_mine_and_cold_restart() {
    let ts = 1_796_980_000u64;
    let (tmp_dir, cfg) = make_cfg("gserver_exp_persist", 12, 200_000);
    let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
    let base_lv80 = gserver_data::exp_curve_by_id(1)
        .expect("curve 1")
        .total_exp_for_level(80);
    assert_eq!(base_lv80, 15_013_610);

    let read_exp_pair = |c: &mut TestClient, t: u64| -> (u64, u64, u64) {
        let u = c.call("user.getUser", vec![], t);
        let u_exp = u.get_field("exp").and_then(Value::as_i64).unwrap_or(0) as u64;
        let u_exp_num = u.get_field("exp_num").and_then(Value::as_i64).unwrap_or(0) as u64;
        let heroes = c.call("hero.getAllHeroes", vec![], t);
        let hero_exp = match &heroes {
            Value::Object(obj) => obj
                .dynamic_members
                .iter()
                .find_map(|(_, h)| {
                    let htid = h.get_field("htid").and_then(Value::as_i64).unwrap_or(0) as u32;
                    gserver_data::is_protagonist_htid(htid)
                        .then(|| h.get_field("exp").and_then(Value::as_i64).unwrap_or(0) as u64)
                })
                .unwrap_or(0),
            _ => 0,
        };
        (u_exp, u_exp_num, hero_exp)
    };

    let expected_exp = {
        let mut c = TestClient::open(cfg.clone(), Arc::clone(&mapi));
        let uid = login_new_char(&mut c, "pid_exp_e2e", "ExpHero", ts);
        assert_eq!(read_exp_pair(&mut c, ts), (base_lv80, base_lv80, base_lv80));

        // Seed 3 completed daily tasks: #12 (30*80=2400), #2 (40*80=3200), #14 (50*80=4000).
        {
            let mut inner = c.world.inner.lock();
            inner.gameplay.daily_task.ensure_day(uid, ts);
            inner
                .gameplay
                .daily_task
                .ensure_min_progress(uid, 12, 1, ts);
            inner.gameplay.daily_task.ensure_min_progress(uid, 2, 5, ts);
            inner
                .gameplay
                .daily_task
                .ensure_min_progress(uid, 14, 3, ts);
        }

        // 1. Single daily task claim -> +2,400 EXP
        c.call("dailytask.receiveTask", vec![Value::Int(12)], ts);
        let exp1 = base_lv80 + 30 * 80;
        assert_eq!(read_exp_pair(&mut c, ts), (exp1, exp1, exp1));

        // 2. Claim-all daily tasks (#2 + #14) -> +7,200 EXP
        c.call("dailytask.receiveAllTask", vec![], ts);
        let exp2 = exp1 + (40 + 50) * 80;
        assert_eq!(read_exp_pair(&mut c, ts), (exp2, exp2, exp2));

        // 3. Mine attack (`mine.db:mine_prop` 20*80 = +1,600 EXP)
        c.call("mine.attack", vec![Value::Int(1001), Value::Int(1)], ts);
        let exp3 = exp2 + 20 * 80;
        assert_eq!(read_exp_pair(&mut c, ts), (exp3, exp3, exp3));

        // 4. Discover attack (`discover.db` tap_exp_level=1 * 80 * damage)
        let dret = c.call("discover.attack", vec![Value::Int(1)], ts);
        let dmg = dret
            .get_field("damage")
            .and_then(Value::as_i64)
            .unwrap_or(0) as u64;
        assert!(dmg > 0);
        let exp4 = exp3 + 80 * dmg;
        assert_eq!(read_exp_pair(&mut c, ts), (exp4, exp4, exp4));

        // Ensure HUD % (`(exp - base_lv80) * 100 / 840_000`) is strictly positive (> 0%)!
        assert!((exp4 - base_lv80) * 100 / 840_000 >= 1);
        exp4
    };

    // Cold SQLite restart -> `user.getUser` & `hero.getAllHeroes` MUST preserve exact EXP (never 0%!).
    {
        let mut c = TestClient::open(cfg, mapi);
        relogin(&mut c, "pid_exp_e2e", ts + 15);
        assert_eq!(
            read_exp_pair(&mut c, ts + 15),
            (expected_exp, expected_exp, expected_exp),
            "EXP must persist across cold SQLite restart on both user.getUser and hero.getAllHeroes"
        );
    }

    let _ = std::fs::remove_dir_all(&tmp_dir);
}
