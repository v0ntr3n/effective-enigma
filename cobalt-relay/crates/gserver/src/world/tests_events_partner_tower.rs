//! Cold-restart E2E regression tests covering Issues #4/#5/#7/#8/#9:
//! - `#102` remaining active-events wire contracts (`activityFestivalValentine`, `activity4YearBonFire`,
//!   `activity9Years.openCakeBag`, `crossServerRobGrain`, `activityRechargeRebate.recieveReward`)
//! - `#103` `Siêu Giảm Giá` (`discount.*`) & `act_rare_treasure` UTC+7 daily reset + legacy migration
//! - `#104` Issue #7 `HĐ Khánh Điển` (`activity8Years`) permanent vs daily persistence across days
//! - `#104` Issue #8 `Đội Hình -> Đồng Hành` (`formation.openPartner` 7..=12 gold cost & persistence)
//! - `#105` Issue #9 `Tháp Ma Hồn — Tinh Anh` (`dota.attackEliteTower` / `passEliteTower` Main & TM)

use super::*;
use gserver_http::ServerConfig as HttpMapiConfig;
use gserver_player::{CurrencyType, JsonValue as PlayerJson};
use std::collections::BTreeMap;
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

    fn call_raw(&mut self, method: &str, args: Vec<Value>, ts: u64) -> (String, Value) {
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
        (env.err.clone(), env.ret.clone())
    }

    fn call(&mut self, method: &str, args: Vec<Value>, ts: u64) -> Value {
        let (err, ret) = self.call_raw(method, args, ts);
        assert_eq!(err, "ok", "RPC `{method}` at ts={ts} failed: err=`{err}`");
        ret
    }
}

fn make_cfg(prefix: &str) -> (PathBuf, DaemonConfig) {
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
    cfg.starter.initial_vip = 12;
    cfg.starter.gold = 200_000;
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

#[test]
fn discount_daily_reset_legacy_migration_and_active_event_wire_contracts_e2e() {
    let day_d = 1_796_921_700u64; // 23:55:00 UTC+7
    let day_d1 = day_d + 600; // 00:05:00 UTC+7 (next UTC+7 day)
    let (tmp_dir, cfg) = make_cfg("gserver_discount_and_events");
    let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));

    let uid = {
        let mut c = TestClient::open(cfg.clone(), Arc::clone(&mapi));
        let uid = login_new_char(&mut c, "pid_disc_e2e", "DiscHero", day_d);

        // Inject legacy pre-patch `festival_discount` WITHOUT `festival_discount_day`
        // (matching `uid=50001` before patch).
        {
            let mut inner = c.world.inner.lock();
            inner
                .store
                .mutate_player(uid, day_d, |p| {
                    p.grant_currency(CurrencyType::Gold, 50_000, day_d);
                    let mut legacy = BTreeMap::new();
                    legacy.insert("1".to_owned(), PlayerJson::from(2u32));
                    p.event_state
                        .insert("festival_discount".to_owned(), PlayerJson::Object(legacy));
                    p.event_state.remove("festival_discount_day");
                    Ok(())
                })
                .expect("inject legacy discount");
        }

        // Legacy pre-patch discount without day_bucket must appear freshly reset immediately!
        let d_legacy = c.call("discount.getInfo", vec![], day_d + 1);
        assert!(
            d_legacy.get_field("1").is_none(),
            "legacy festival_discount without festival_discount_day must reset cleanly"
        );

        // Buy item 1 (limit=2) -> persists on same UTC+7 day!
        c.call(
            "discount.buy",
            vec![Value::Int(1), Value::Int(1), Value::Int(2)],
            day_d + 2,
        );
        let d_same = c.call("discount.getInfo", vec![], day_d + 3);
        assert_eq!(d_same.get_field("1").and_then(Value::as_i64), Some(2));
        let (err_lim, _) = c.call_raw(
            "discount.buy",
            vec![Value::Int(1), Value::Int(1), Value::Int(1)],
            day_d + 4,
        );
        assert!(
            err_lim.contains("discount_limit_reached"),
            "got `{err_lim}`"
        );

        // Rare Treasure daily score exchange
        c.call(
            "activityRareTreasure.exchangeByDailyScore",
            vec![],
            day_d + 5,
        );
        let rt_same = c.call("activityRareTreasure.getInfo", vec![], day_d + 6);
        assert_eq!(
            rt_same.get_field("daily_score_pos").and_then(Value::as_i64),
            Some(1)
        );

        // Verify remaining active-event wire contracts from #106:
        let val_res = c.call("activityFestivalValentine.singleBuy", vec![], day_d + 7);
        assert!(
            val_res
                .get_field("love_num")
                .and_then(Value::as_i64)
                .unwrap_or(0)
                > 0
        );
        assert!(
            val_res
                .get_field("love_num_total")
                .and_then(Value::as_i64)
                .unwrap_or(0)
                > 0
        );
        assert_eq!(
            val_res.get_field("crit_num").and_then(Value::as_i64),
            Some(1)
        );
        assert!(matches!(
            val_res.get_field("reward_id"),
            Some(Value::Array { dense, .. }) if dense.len() == 1
        ));

        let bf_res = c.call("activity4YearBonFire.random", vec![], day_d + 8);
        let step = bf_res
            .get_field("step")
            .and_then(Value::as_i64)
            .expect("step");
        assert!((1..=6).contains(&step));

        let cake_res = c.call("activity9Years.openCakeBag", vec![Value::Int(2)], day_d + 9);
        assert_eq!(
            cake_res.get_field("gold").and_then(Value::as_i64),
            Some(200)
        );
        assert_eq!(
            cake_res.get_field("silver").and_then(Value::as_i64),
            Some(100_000)
        );

        let rob_res = c.call("crossServerRobGrain.getInfo", vec![], day_d + 10);
        let ncq = rob_res
            .get_field("new_cart_quality")
            .expect("new_cart_quality");
        assert_eq!(ncq.get_field("1").and_then(Value::as_i64), Some(1));
        assert_eq!(ncq.get_field("3").and_then(Value::as_i64), Some(1));

        // activityRechargeRebate.recieveReward: daily choice (`[1, 2]` -> 1-based idx 2) marks
        // `va_reward["1"].achieved == 1` (while `reached` stays boolean `0`), then row 7 total
        // gift `[7, 0]` sets `gift == 1`, `reached == 1`, `+4` spins.
        c.call(
            "activityRechargeRebate.recieveReward",
            vec![Value::Int(1), Value::Int(2)],
            day_d + 11,
        );
        let reb_d1 = c.call("activityRechargeRebate.getInfo", vec![], day_d + 11);
        assert_eq!(
            reb_d1
                .get_field("va_reward")
                .and_then(|v| v.get_field("1"))
                .and_then(|d| d.get_field("achieved"))
                .and_then(Value::as_i64),
            Some(1)
        );
        assert_eq!(reb_d1.get_field("reached").and_then(Value::as_i64), Some(0));
        c.call(
            "activityRechargeRebate.recieveReward",
            vec![Value::Int(7), Value::Int(0)],
            day_d + 12,
        );
        let reb = c.call("activityRechargeRebate.getInfo", vec![], day_d + 12);
        assert_eq!(reb.get_field("gift").and_then(Value::as_i64), Some(1));
        assert_eq!(reb.get_field("reached").and_then(Value::as_i64), Some(1));
        assert_eq!(reb.get_field("raffle").and_then(Value::as_i64), Some(7));

        c.world.flush_persistence().expect("flush");
        uid
    };

    // Cold SQLite restart on SAME day: discount purchase persists!
    {
        let mut c2 = TestClient::open(cfg.clone(), Arc::clone(&mapi));
        c2.call(
            "user.login",
            vec![vmap!("pid" => "pid_disc_e2e", "serverID" => "game2900161")],
            day_d + 30,
        );
        c2.call("user.userLogin", vec![Value::Int(uid as i32)], day_d + 30);
        let d_cold = c2.call("discount.getInfo", vec![], day_d + 31);
        assert_eq!(d_cold.get_field("1").and_then(Value::as_i64), Some(2));

        // Cross 00:00 UTC+7 -> Siêu Giảm Giá & Rare Treasure daily_score_pos reset cleanly!
        let d_next = c2.call("discount.getInfo", vec![], day_d1);
        assert!(
            d_next.get_field("1").is_none(),
            "Siêu Giảm Giá must reset at 00:00 UTC+7"
        );
        c2.call(
            "discount.buy",
            vec![Value::Int(1), Value::Int(1), Value::Int(1)],
            day_d1 + 1,
        );
        let rt_next = c2.call("activityRareTreasure.getInfo", vec![], day_d1 + 2);
        assert_eq!(
            rt_next.get_field("daily_score_pos").and_then(Value::as_i64),
            Some(0),
            "act_rare_treasure.daily_score_pos must reset at 00:00 UTC+7"
        );
    }

    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn eight_years_permanent_vs_daily_persistence_across_cold_restart_and_rollover() {
    let day_d = 1_796_921_700u64; // 23:55:00 UTC+7
    let day_d1 = day_d + 600; // 00:05:00 UTC+7
    let (tmp_dir, cfg) = make_cfg("gserver_8years_persist");
    let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));

    let (uid, act_day_d) = {
        let mut c = TestClient::open(cfg.clone(), Arc::clone(&mapi));
        let uid = login_new_char(&mut c, "pid_8y_e2e", "EightYHero", day_d);

        let info0 = c.call("activity8Years.getInfo", vec![], day_d);
        let act_day_d = info0
            .get_field("act_day")
            .and_then(Value::as_i64)
            .expect("act_day");
        assert!((1..=7).contains(&act_day_d));

        // Claim permanent milestones (edict + sign) AND daily rewards (task + lucky daily + free gift)
        c.call(
            "activity8Years.recvEdictReward",
            vec![Value::Int(1), Value::Int(1)],
            day_d + 1,
        );
        c.call("activity8Years.sign", vec![Value::Int(1)], day_d + 2);
        c.call(
            "activity8Years.recvTaskReward",
            vec![Value::Int(1)],
            day_d + 3,
        );
        c.call("activity8Years.recvLuckyDailyReward", vec![], day_d + 4);
        c.call("activity8Years.buyFreeGift", vec![Value::Int(4)], day_d + 5);

        // Duplicate claims on same day must reject
        let (e1, _) = c.call_raw(
            "activity8Years.recvEdictReward",
            vec![Value::Int(1), Value::Int(1)],
            day_d + 6,
        );
        assert!(e1.contains("have received"), "got `{e1}`");
        let (e2, _) = c.call_raw(
            "activity8Years.recvTaskReward",
            vec![Value::Int(1)],
            day_d + 6,
        );
        assert!(e2.contains("have received"), "got `{e2}`");
        let (e3, _) = c.call_raw("activity8Years.recvLuckyDailyReward", vec![], day_d + 6);
        assert!(e3.contains("have received"), "got `{e3}`");

        c.world.flush_persistence().expect("flush");
        (uid, act_day_d)
    };

    // Cold restart on SAME day -> everything stays claimed!
    {
        let mut c2 = TestClient::open(cfg.clone(), Arc::clone(&mapi));
        c2.call(
            "user.login",
            vec![vmap!("pid" => "pid_8y_e2e", "serverID" => "game2900161")],
            day_d + 20,
        );
        c2.call("user.userLogin", vec![Value::Int(uid as i32)], day_d + 20);
        let info_same = c2.call("activity8Years.getInfo", vec![], day_d + 21);
        assert_eq!(
            info_same
                .get_field("edict")
                .and_then(|e| e.get_field("edict_info"))
                .and_then(|m| m.get_field("1"))
                .and_then(|c| c.get_field("normal")),
            Some(&Value::Bool(true))
        );
        assert_eq!(
            info_same
                .get_field("task_info")
                .and_then(|m| m.get_field("1"))
                .and_then(|c| c.get_field("status"))
                .and_then(Value::as_i64),
            Some(3)
        );
        assert_eq!(
            info_same
                .get_field("lucky")
                .and_then(|m| m.get_field("lucky_daily_reward")),
            Some(&Value::Bool(true))
        );

        // Cross 00:00 UTC+7 -> permanent edict/sign STAY claimed, ONLY daily task/lucky/free gift reset!
        let info_next = c2.call("activity8Years.getInfo", vec![], day_d1);
        let act_day_d1 = info_next
            .get_field("act_day")
            .and_then(Value::as_i64)
            .expect("act_day");
        assert_ne!(
            act_day_d1, act_day_d,
            "act_day must advance across UTC+7 day boundary"
        );
        assert_eq!(
            info_next
                .get_field("edict")
                .and_then(|e| e.get_field("edict_info"))
                .and_then(|m| m.get_field("1"))
                .and_then(|c| c.get_field("normal")),
            Some(&Value::Bool(true)),
            "permanent Chiến Lệnh milestone must NEVER reset on new day"
        );
        assert_eq!(
            info_next
                .get_field("sign")
                .and_then(|s| s.get_field("sign_info"))
                .and_then(|m| m.get_field("1"))
                .and_then(|c| c.get_field("sign")),
            Some(&Value::Bool(true)),
            "permanent Điểm Danh day 1 must NEVER reset on new day"
        );
        assert_eq!(
            info_next
                .get_field("task_info")
                .and_then(|m| m.get_field("1"))
                .and_then(|c| c.get_field("status"))
                .and_then(Value::as_i64),
            Some(1),
            "daily task must reset on new UTC+7 day"
        );
        assert_eq!(
            info_next
                .get_field("lucky")
                .and_then(|m| m.get_field("lucky_daily_reward")),
            Some(&Value::Bool(false)),
            "lucky_daily_reward must reset on new UTC+7 day"
        );
        assert_eq!(
            info_next
                .get_field("gift_info")
                .and_then(|m| m.get_field("4"))
                .and_then(Value::as_i64),
            Some(0),
            "daily free gift 4 must reset on new UTC+7 day"
        );
        // Permanent edict milestone still rejects duplicate claim on Day D+1
        let (e_perm, _) = c2.call_raw(
            "activity8Years.recvEdictReward",
            vec![Value::Int(1), Value::Int(1)],
            day_d1 + 1,
        );
        assert!(e_perm.contains("have received"), "got `{e_perm}`");
        // Daily task & daily lucky reward succeed on Day D+1
        c2.call(
            "activity8Years.recvTaskReward",
            vec![Value::Int(1)],
            day_d1 + 2,
        );
        c2.call("activity8Years.recvLuckyDailyReward", vec![], day_d1 + 3);
    }

    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn partner_slots_7_to_12_gold_cost_and_cold_sqlite_persistence() {
    let ts = 1_796_920_500u64;
    let (tmp_dir, cfg) = make_cfg("gserver_partner_slots_12");
    let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));

    let (uid, deployed_hid) = {
        let mut c = TestClient::open(cfg.clone(), Arc::clone(&mapi));
        let uid = login_new_char(&mut c, "pid_partner12", "PartnerHero", ts);

        let extra_hid = {
            let mut inner = c.world.inner.lock();
            inner
                .store
                .mutate_player(uid, ts, |p| p.summon_hero(108, 1))
                .expect("summon partner hero")
        };
        let gold_before = c
            .call("user.getUser", vec![], ts + 1)
            .get_field("gold_num")
            .and_then(Value::as_i64)
            .expect("gold_num");

        // Unlock slots 7..=12 (costs: 500 + 1000 + 1500 + 2000 + 0 + 0 = 5000 NB)
        for slot in 7..=12i32 {
            c.call("formation.openPartner", vec![Value::Int(slot)], ts + 2);
        }
        // Re-opening already-open slot 7 must be idempotent with 0 extra gold charged!
        c.call("formation.openPartner", vec![Value::Int(7)], ts + 3);
        let gold_after = c
            .call("user.getUser", vec![], ts + 4)
            .get_field("gold_num")
            .and_then(Value::as_i64)
            .expect("gold_num");
        assert_eq!(
            gold_before - gold_after,
            5_000,
            "opening partner slots 7..=12 must deduct exact official 500+1000+1500+2000 NB once"
        );

        c.call(
            "formation.setPartner",
            vec![Value::Int(8), Value::Int(extra_hid as i32)],
            ts + 5,
        );
        c.world.flush_persistence().expect("flush");
        (uid, extra_hid)
    };

    // Cold SQLite restart -> ALL slots 7..=12 must still exist and slot 8 must still hold `deployed_hid`!
    {
        let mut c2 = TestClient::open(cfg, mapi);
        c2.call(
            "user.login",
            vec![vmap!("pid" => "pid_partner12", "serverID" => "game2900161")],
            ts + 60,
        );
        c2.call("user.userLogin", vec![Value::Int(uid as i32)], ts + 60);

        let pos = c2.call("formation.getPositionInfo", vec![], ts + 61);
        let partner = pos.get_field("partner").expect("partner map");
        for slot in 7..=12u32 {
            let k = slot.to_string();
            assert!(
                partner.get_field(&k).is_some(),
                "unlocked partner slot {slot} vanished after cold restart!"
            );
        }
        assert_eq!(
            partner.get_field("8").and_then(Value::as_i64),
            Some(deployed_hid as i64),
            "hero deployed in partner slot 8 must persist across cold restart"
        );

        let extra = c2.call("formation.getExtra", vec![], ts + 62);
        match extra {
            Value::Array { dense, .. } => {
                assert_eq!(
                    dense.len(),
                    12,
                    "formation.getExtra must return all 12 partner slots"
                );
                assert_eq!(dense[7].as_i64(), Some(deployed_hid as i64));
            }
            other => panic!("expected 12-elem array, got {other:?}"),
        }
    }

    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn dota_elite_tower_pass_honors_client_victory_main_and_tm_no_freeze() {
    let ts = 1_796_920_500u64;
    let (tmp_dir, mut cfg) = make_cfg("gserver_dota_elite_pass");
    // Use low Lv.1 hero so coarse server mock sim loses while real client battle reports win!
    cfg.starter.initial_level = 1;
    let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));

    let uid = {
        let mut c = TestClient::open(cfg.clone(), Arc::clone(&mapi));
        let uid = login_new_char(&mut c, "pid_elite_dota", "EliteHero", ts);

        // Mainline Elite Tower layer 1: client victory must settle cleanly with `"ok"`!
        let atk = c.call("dota.attackEliteTower", vec![Value::Int(1)], ts + 1);
        assert!(
            atk.get_field("brid").is_some(),
            "attackEliteTower must return battle DTO"
        );
        let pass = c.call(
            "dota.passEliteTower",
            vec![Value::Int(1), vmap!("round" => 6, "result" => 1)],
            ts + 2,
        );
        assert_eq!(pass, Value::String("ok".into()));

        let info = c.call("dota.getInfo", vec![], ts + 3);
        assert_eq!(
            info.get_field("elite_max_layer").and_then(Value::as_i64),
            Some(1)
        );
        assert_eq!(
            info.get_field("elite_attack_num").and_then(Value::as_i64),
            Some(1)
        );

        // Explicit client defeat (`is_win = false`) still returns `"fail"` cleanly.
        c.call("dota.attackEliteTower", vec![Value::Int(2)], ts + 4);
        let fail_res = c.call(
            "dota.passEliteTower",
            vec![Value::Int(2), Value::Bool(false)],
            ts + 5,
        );
        assert_eq!(fail_res, Value::String("fail".into()));

        // Time Machine Elite Tower (`tmDota.attackEliteTower` / `tmDota.passEliteTower`):
        c.call("tmUser.createUser", vec![Value::Int(102)], ts + 6);
        c.call("tmUser.enter", vec![], ts + 6);
        let tm_atk = c.call("tmDota.attackEliteTower", vec![Value::Int(1)], ts + 7);
        assert!(tm_atk.get_field("brid").is_some());
        let tm_pass = c.call(
            "tmDota.passEliteTower",
            vec![Value::Int(1), vmap!("round" => 6)],
            ts + 8,
        );
        assert_eq!(tm_pass, Value::String("ok".into()));
        let tm_info = c.call("tmDota.getInfo", vec![], ts + 9);
        assert_eq!(
            tm_info.get_field("elite_max_layer").and_then(Value::as_i64),
            Some(1)
        );

        c.world.flush_persistence().expect("flush");
        uid
    };

    // Cold restart verifies Mainline elite_max_layer persistence
    {
        let mut c2 = TestClient::open(cfg, mapi);
        c2.call(
            "user.login",
            vec![vmap!("pid" => "pid_elite_dota", "serverID" => "game2900161")],
            ts + 60,
        );
        c2.call("user.userLogin", vec![Value::Int(uid as i32)], ts + 60);
        let info_cold = c2.call("dota.getInfo", vec![], ts + 61);
        assert_eq!(
            info_cold
                .get_field("elite_max_layer")
                .and_then(Value::as_i64),
            Some(1)
        );
    }

    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn tm_treasure_box_migrates_stranded_mainline_boxes_and_routes_cross_guild_sign_e2e() {
    let ts = 1_797_060_000u64;
    let (tmp_dir, cfg) = make_cfg("gserver_tm_box_migrate");
    let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));

    let uid = {
        let mut c = TestClient::open(cfg.clone(), Arc::clone(&mapi));
        c.call(
            "user.login",
            vec![vmap!("pid" => "pid_tm_box_260", "serverID" => "game2900161")],
            ts,
        );
        c.call(
            "user.createUser",
            vec![Value::Int(1), Value::String("TmBoxHero".into())],
            ts + 1,
        );
        let b4 = c.call("user.getUserBeforLogin", vec![], ts + 2);
        let uid = b4.get_field("uid").and_then(Value::as_i64).unwrap() as u64;
        c.call("user.userLogin", vec![Value::Int(uid as i32)], ts + 3);
        c.call(
            "chat.sendWorld",
            vec![Value::Int(1), Value::String("/lv 130".into())],
            ts + 4,
        );
        c.call(
            "chat.sendWorld",
            vec![Value::Int(1), Value::String("/rich".into())],
            ts + 5,
        );
        c.call(
            "chat.sendWorld",
            vec![Value::Int(1), Value::String("/silver 600000000".into())],
            ts + 5,
        );
        c.call("tmUser.createUser", vec![Value::Int(102)], ts + 6);
        c.call("tmUser.enter", vec![], ts + 7);

        // 1. Seed stranded TM Treasure Boxes in MAINLINE inventory (exact #260 uid=50001 state:
        //    19178 x350, 19179 x40, 19180 x20, 19181 x20; 0 in tm_profile.inventory).
        {
            let mut guard = c.world.inner.lock();
            guard
                .store
                .mutate_player_in_realm(uid, gserver_player::Realm::Main, ts + 8, |p| {
                    p.add_item_with_delta(19_178, 350, ts + 8)?;
                    p.add_item_with_delta(19_179, 40, ts + 8)?;
                    p.add_item_with_delta(19_180, 20, ts + 8)?;
                    p.add_item_with_delta(19_181, 20, ts + 8)?;
                    Ok(())
                })
                .expect("seed stranded mainnet boxes");
        }

        // 2. Open all 4 box tabs (1-arg RPC exactly like tm_treasureBox.lua:65):
        //    Must migrate stranded boxes into tm_profile and succeed with ZERO insufficient_item_count!
        let open1 = c.call(
            "timeMachineTreasureBox.openBox",
            vec![Value::Int(1)],
            ts + 9,
        );
        assert!(open1.get_field("item").is_some() || open1.get_field("copper").is_some());
        let open2 = c.call(
            "timeMachineTreasureBox.openBox",
            vec![Value::Int(2)],
            ts + 10,
        );
        assert!(open2.get_field("item").is_some() || open2.get_field("copper").is_some());
        let open3 = c.call(
            "timeMachineTreasureBox.openBox",
            vec![Value::Int(3)],
            ts + 11,
        );
        assert!(open3.get_field("item").is_some() || open3.get_field("copper").is_some());
        let open4 = c.call(
            "timeMachineTreasureBox.openBox",
            vec![Value::Int(4)],
            ts + 12,
        );
        assert!(open4.get_field("item").is_some() || open4.get_field("copper").is_some());

        // Verify Mainline has 0 stranded boxes left and TM has exact remaining counts (300, 0, 0, 0)
        {
            let guard = c.world.inner.lock();
            let mp = guard.store.get_main_player(uid).expect("main");
            for tid in [19_178, 19_179, 19_180, 19_181] {
                assert_eq!(mp.inventory.count_by_template(tid), 0);
            }
            let tp = mp.tm_profile.as_deref().expect("tm");
            assert_eq!(tp.inventory.count_by_template(19_178), 300);
            assert_eq!(tp.inventory.count_by_template(19_179), 0);
            assert_eq!(tp.inventory.count_by_template(19_180), 0);
            assert_eq!(tp.inventory.count_by_template(19_181), 0);
        }

        // 3. Root-cause prevention: tmCrossGuild.sign grants [(19178,20),(19179,20),(19180,10),(19181,10)].
        //    Must route directly into tm_profile.inventory (0 stranded in Mainline) so immediate openBox(2) succeeds!
        let cr = c.call(
            "tmCrossGuild.createGuild",
            vec![Value::String("BoxCl".into())],
            ts + 15,
        );
        assert_eq!(cr.get_field("ret").and_then(Value::as_str), Some("ok"));
        let sign_res = c.call("tmCrossGuild.sign", vec![], ts + 16);
        assert_eq!(sign_res, Value::String("ok".into()));
        {
            let guard = c.world.inner.lock();
            let mp = guard.store.get_main_player(uid).expect("main");
            for tid in [19_178, 19_179, 19_180, 19_181] {
                assert_eq!(
                    mp.inventory.count_by_template(tid),
                    0,
                    "tmCrossGuild.sign must never strand TM box {tid} in Mainline bag"
                );
            }
            let tp = mp.tm_profile.as_deref().expect("tm");
            assert_eq!(tp.inventory.count_by_template(19_178), 320);
            assert_eq!(tp.inventory.count_by_template(19_179), 20);
            assert_eq!(tp.inventory.count_by_template(19_180), 10);
            assert_eq!(tp.inventory.count_by_template(19_181), 10);
        }
        // Immediately open the newly signed-in Box 2 (20 boxes) without relogging
        let open2_again = c.call(
            "timeMachineTreasureBox.openBox",
            vec![Value::Int(2)],
            ts + 17,
        );
        assert!(
            open2_again.get_field("item").is_some() || open2_again.get_field("copper").is_some()
        );

        c.world.flush_persistence().expect("flush");
        uid
    };

    // 4. Cold SQLite restart verifies exact box EXPs & TM inventory persist
    {
        let mut c2 = TestClient::open(cfg, mapi);
        c2.call(
            "user.login",
            vec![vmap!("pid" => "pid_tm_box_260", "serverID" => "game2900161")],
            ts + 60,
        );
        c2.call("user.userLogin", vec![Value::Int(uid as i32)], ts + 61);
        c2.call("tmUser.enter", vec![], ts + 62);
        let info = c2.call("timeMachineTreasureBox.getInfo", vec![], ts + 63);
        let Value::Array { dense, .. } = info else {
            panic!("expected 4-element array");
        };
        assert_eq!(dense.len(), 4);
        assert_eq!(dense[0].get_field("exp").and_then(Value::as_i64), Some(250)); // 50 * 5
        assert_eq!(dense[1].get_field("exp").and_then(Value::as_i64), Some(360)); // (40 + 20) * 6
        assert_eq!(dense[2].get_field("exp").and_then(Value::as_i64), Some(300)); // 20 * 15
        assert_eq!(dense[3].get_field("exp").and_then(Value::as_i64), Some(400));
        // 20 * 20
    }

    let _ = std::fs::remove_dir_all(&tmp_dir);
}
