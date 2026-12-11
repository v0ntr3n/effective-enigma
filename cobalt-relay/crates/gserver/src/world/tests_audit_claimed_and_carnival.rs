//! Regression Suite for `#182` (Open Carnival Weeks 1–3 & `firstWeek.recReward`) and
//! `#183` (Hội Viên Tâm Huyết `activityFestivalCeremony` + systemic `already_claimed` sweep).

use super::*;
use gserver_http::ServerConfig as HttpMapiConfig;
use gserver_player::JsonValue as PlayerJson;
use std::path::PathBuf;
use std::sync::atomic::{AtomicU64, Ordering as AtomicOrdering};

static AUDIT_CC_SEQ: AtomicU64 = AtomicU64::new(1);

struct CcClient {
    world: Arc<ServerWorld>,
    s: ConnectionSession,
    seq: u32,
}

impl CcClient {
    fn open(cfg: DaemonConfig, mapi: Arc<MapiService>) -> Self {
        Self {
            world: ServerWorld::open(cfg, mapi).expect("open world"),
            s: ConnectionSession::default(),
            seq: 0,
        }
    }

    fn call_raw(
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
            .cloned()
            .expect("matching callback envelope");
        (env.err, env.ret, out.caller_envelopes)
    }

    fn ok(&mut self, method: &str, args: Vec<Value>, ts: u64) -> (Value, Vec<S2cEnvelope>) {
        let (err, ret, envs) = self.call_raw(method, args, ts);
        assert_eq!(err, "ok", "{method} expected ok, got err={err} ret={ret:?}");
        (ret, envs)
    }

    fn err(&mut self, method: &str, args: Vec<Value>, ts: u64) -> String {
        let (err, ret, _) = self.call_raw(method, args, ts);
        assert_ne!(
            err, "ok",
            "{method} expected error, got ok with ret={ret:?}"
        );
        err
    }

    fn login_new(&mut self, pid: &str, uname: &str, ts: u64) -> u64 {
        self.ok(
            "user.login",
            vec![Value::map([
                ("pid", Value::String(pid.into())),
                ("serverID", Value::String("game2900161".into())),
            ])],
            ts,
        );
        self.ok(
            "user.createUser",
            vec![Value::Int(1), Value::String(uname.into())],
            ts + 1,
        );
        let (b4, _) = self.ok("user.getUserBeforLogin", vec![], ts + 2);
        let uid = b4.get_field("uid").and_then(Value::as_i64).unwrap() as u64;
        self.ok("user.userLogin", vec![Value::Int(uid as i32)], ts + 3);
        uid
    }

    fn relogin(&mut self, pid: &str, uid: u64, ts: u64) {
        self.ok(
            "user.login",
            vec![Value::map([
                ("pid", Value::String(pid.into())),
                ("serverID", Value::String("game2900161".into())),
            ])],
            ts,
        );
        self.ok("user.userLogin", vec![Value::Int(uid as i32)], ts + 1);
    }
}

fn temp_cc_dir(tag: &str) -> PathBuf {
    let n = AUDIT_CC_SEQ.fetch_add(1, AtomicOrdering::Relaxed);
    let p = std::env::temp_dir().join(format!("gserver_cc_{tag}_{}_{n}", std::process::id()));
    let _ = std::fs::remove_dir_all(&p);
    std::fs::create_dir_all(&p).expect("mkdir");
    p
}

fn cc_cfg(data_dir: PathBuf) -> DaemonConfig {
    DaemonConfig {
        data_dir,
        verify_tickets: false,
        bxh_snapshot_path: None,
        ..DaemonConfig::default()
    }
}

#[test]
fn open_carnival_weeks_123_and_first_week_regressions() {
    let data_dir = temp_cc_dir("carnival");
    let pid = "cc_carnival_pid";
    let ts: u64 = 1_780_000_000;

    let uid;
    {
        let cfg = cc_cfg(data_dir.clone());
        let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
        let mut c = CcClient::open(cfg, mapi);
        uid = c.login_new(pid, "CarnivalTest", ts);
        c.ok(
            "chat.sendWorld",
            vec![Value::Int(1), Value::String("/gold 500000".into())],
            ts + 6,
        );

        // 1. Day counts match authentic activity_open_carnival{,2,3} row counts (7, 7, 16)
        let (w1, _) = c.ok("opencarnival.getOpenAchieve", vec![], ts + 10);
        assert!(w1.get_field("7").is_some() && w1.get_field("8").is_none());
        let (w2, _) = c.ok("opencarnivaltwo.getOpenAchieve", vec![], ts + 11);
        assert!(w2.get_field("7").is_some() && w2.get_field("8").is_none());
        let (w3, _) = c.ok("opencarnivalthree.getOpenAchieve", vec![], ts + 12);
        assert!(w3.get_field("16").is_some() && w3.get_field("17").is_none());

        // 2. Claiming Daily, Tab 3 buyDiscount (multi-buy!), Tab 4 discount, Recharge, & Active
        //    must NEVER inject synthetic IDs (1, 1501, 200023, 30) into active_one!
        c.ok(
            "opencarnivalthree.receiveDailyReward",
            vec![Value::Int(1)],
            ts + 13,
        );
        c.ok(
            "opencarnivalthree.buyDiscount",
            vec![
                Value::Int(1),
                Value::Int(1501),
                Value::Int(2),
                Value::Int(0),
            ],
            ts + 14,
        );
        // Repeat buyDiscount on 1501 (buy_limit >= 3) must succeed (not already_claimed)
        // and must NOT corrupt Tab 4 `discount`!
        let (w3_mid, _) = c.ok("opencarnivalthree.getOpenAchieve", vec![], ts + 15);
        let d1_mid = w3_mid.get_field("1").expect("day 1");
        assert_eq!(
            d1_mid.get_field("daily_reward").and_then(Value::as_i64),
            Some(1)
        );
        assert_eq!(
            d1_mid.get_field("discount").and_then(Value::as_i64),
            Some(0),
            "Tab 3 buyDiscount must NOT mark Tab 4 discount claimed"
        );
        assert_eq!(
            d1_mid
                .get_field("active_two")
                .and_then(|m| m.get_field("1501"))
                .and_then(Value::as_i64),
            Some(2),
            "Week 3 active_two must be a map tracking buyNum per disId"
        );
        c.ok(
            "opencarnivalthree.buyDiscount",
            vec![
                Value::Int(1),
                Value::Int(1501),
                Value::Int(1),
                Value::Int(0),
            ],
            ts + 16,
        );
        c.ok(
            "opencarnivalthree.receiveDiscountReward",
            vec![Value::Int(1), Value::Int(200_023)],
            ts + 17,
        );
        c.ok(
            "opencarnivalthree.receiveRechargeReward",
            vec![Value::Int(1), Value::Int(30)],
            ts + 18,
        );
        c.ok(
            "opencarnivalthree.receiveActiveReward",
            vec![Value::Int(1), Value::Int(1_000_020_001)],
            ts + 19,
        );
        assert!(c
            .err(
                "opencarnivalthree.receiveActiveReward",
                vec![Value::Int(1), Value::Int(1_000_020_001)],
                ts + 20,
            )
            .contains("already_claimed"));

        // 3. firstWeek.recReward Day 1 must NOT set rewardTime until all 7 days are claimed!
        c.ok(
            "firstWeek.recReward",
            vec![Value::Int(1), Value::Int(1)],
            ts + 21,
        );
        let (fw_d1, _) = c.ok("firstWeek.getInfo", vec![], ts + 22);
        let rt_d1 = fw_d1
            .get_field("va_rec_info")
            .and_then(|m| m.get_field("1"))
            .and_then(|m| m.get_field("rewardTime"))
            .and_then(Value::as_i64)
            .unwrap_or(-1);
        assert_eq!(
            rt_d1, 0,
            "firstWeek rewardTime must stay 0 after Day 1 only"
        );
        for d in 2..=7 {
            c.ok(
                "firstWeek.recReward",
                vec![Value::Int(1), Value::Int(d)],
                ts + 22 + d as u64,
            );
        }
        let (fw_d7, _) = c.ok("firstWeek.getInfo", vec![], ts + 35);
        let rt_d7 = fw_d7
            .get_field("va_rec_info")
            .and_then(|m| m.get_field("1"))
            .and_then(|m| m.get_field("rewardTime"))
            .and_then(Value::as_i64)
            .unwrap_or(0);
        assert!(
            rt_d7 > 0,
            "firstWeek rewardTime must be set after all 7 days claimed"
        );
    }

    // Cold restart check: Week 3 active_one contains ONLY authentic IDs >= 1_000_000_000
    {
        let cfg = cc_cfg(data_dir.clone());
        let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
        let mut c = CcClient::open(cfg, mapi);
        c.relogin(pid, uid, ts + 100);
        let (w3, _) = c.ok("opencarnivalthree.getOpenAchieve", vec![], ts + 110);
        let d1 = w3.get_field("1").expect("day 1");
        assert_eq!(d1.get_field("discount").and_then(Value::as_i64), Some(1));
        assert_eq!(
            d1.get_field("active_two")
                .and_then(|m| m.get_field("1501"))
                .and_then(Value::as_i64),
            Some(3)
        );
        if let Some(Value::Array { dense, .. }) = d1.get_field("active_one") {
            assert!(!dense.is_empty());
            let mut found_claimed = false;
            for item in dense {
                let aid = item
                    .get_field("achieveId")
                    .and_then(Value::as_i64)
                    .unwrap_or(0);
                assert!(
                    aid >= 1_000_000_000,
                    "bogus synthetic achieveId={aid} leaked into Week 3 active_one!"
                );
                if aid == 1_000_020_001 {
                    assert_eq!(item.get_field("isReceive").and_then(Value::as_i64), Some(1));
                    found_claimed = true;
                }
            }
            assert!(found_claimed, "claimed achieveId 1000020001 must persist");
        } else {
            panic!("active_one must be dense array");
        }
    }
    let _ = std::fs::remove_dir_all(&data_dir);
}

#[test]
fn festival_ceremony_and_systemic_already_claimed_regressions() {
    let data_dir = temp_cc_dir("claimed_sweep");
    let pid = "cc_sweep_pid";
    let day_d: u64 = 1_780_012_800; // clean UTC+7 day boundary + offset
    let day_d1: u64 = day_d + 86_400;

    let uid: u64;
    {
        let cfg = cc_cfg(data_dir.clone());
        let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
        let mut c = CcClient::open(cfg, mapi);
        uid = c.login_new(pid, "SweepTest", day_d);
        c.ok(
            "chat.sendWorld",
            vec![Value::Int(1), Value::String("/gold 500000".into())],
            day_d + 6,
        );
        c.ok(
            "chat.sendWorld",
            vec![Value::Int(1), Value::String("/level 80".into())],
            day_d + 7,
        );

        // 1. Hội Viên Tâm Huyết (`activityFestivalCeremony`):
        //    Seed exact live SQLite failure mode (`uid=50001`): empty `act_festival_ceremony`,
        //    stale `rotating_event_state.activityFestivalCeremony.oneKeyFetchReward_1 = 1` +
        //    `fetchScoreReward_16 = 1`, daily task score 100 (+4500 EXP), recharge >= 8000.
        {
            let today = gserver_player::utc7_day_index(day_d + 10);
            let mut g = c.world.inner.lock();
            g.store
                .mutate_player(uid, day_d + 10, |p| {
                    p.gold_recharge_accum_all = 100_000;
                    p.event_state.insert(
                        "rotating_event_state".into(),
                        PlayerJson::Object(BTreeMap::from([(
                            "activityFestivalCeremony".into(),
                            PlayerJson::Object(BTreeMap::from([
                                (
                                    "activityFestivalCeremony.oneKeyFetchReward_1".into(),
                                    PlayerJson::from(1u32),
                                ),
                                (
                                    "activityFestivalCeremony.fetchScoreReward_16".into(),
                                    PlayerJson::from(1u32),
                                ),
                            ])),
                        )])),
                    );
                    p.raffle_state.insert(
                        "gp_daily_task".into(),
                        PlayerJson::Object(BTreeMap::from([
                            ("active_points".into(), PlayerJson::from(100u32)),
                            ("day_bucket".into(), PlayerJson::from(today)),
                        ])),
                    );
                    Ok(())
                })
                .expect("seed legacy ceremony state");
        }
        let (fc0, _) = c.ok("activityFestivalCeremony.getInfo", vec![], day_d + 11);
        assert_eq!(
            fc0.get_field("score_num").and_then(Value::as_i64),
            Some(4_500)
        );
        assert!(
            fc0.get_field("dt_score_time")
                .and_then(Value::as_i64)
                .unwrap_or(0)
                > 0
        );
        assert_eq!(
            fc0.get_field("va_score")
                .and_then(|m| m.get_field("16"))
                .and_then(Value::as_i64),
            Some(1),
            "legacy fetchScoreReward_16 must migrate into va_score"
        );
        // `oneKeyFetchReward` MUST succeed despite stale `oneKeyFetchReward_1`!
        c.ok(
            "activityFestivalCeremony.oneKeyFetchReward",
            vec![],
            day_d + 12,
        );
        // Immediate repeat when no new levels unlocked -> already_claimed
        assert!(c
            .err(
                "activityFestivalCeremony.oneKeyFetchReward",
                vec![],
                day_d + 13
            )
            .contains("already_claimed"));
        // Spend 4,000 Gold -> unlocks LV.2 -> `oneKeyFetchReward` succeeds AGAIN!
        {
            let mut g = c.world.inner.lock();
            g.store
                .mutate_player(uid, day_d + 14, |p| {
                    p.consume_currency(gserver_player::CurrencyType::Gold, 4_000, day_d + 14)?;
                    Ok(())
                })
                .expect("spend gold");
        }
        c.ok(
            "activityFestivalCeremony.oneKeyFetchReward",
            vec![],
            day_d + 15,
        );
        let (fc1, _) = c.ok("activityFestivalCeremony.getInfo", vec![], day_d + 16);
        assert_eq!(
            fc1.get_field("va_score")
                .and_then(|m| m.get_field("2"))
                .and_then(Value::as_i64),
            Some(1)
        );
        assert_eq!(
            fc1.get_field("va_recharge")
                .and_then(|m| m.get_field("2"))
                .and_then(Value::as_i64),
            Some(1)
        );

        // 2. Class A: Businessman (`schedule`), 4YearBonFire, festivalActivity, SignInJoy, XiLian
        let (bm, _) = c.ok("activityBusinessman.getInfo", vec![], day_d + 20);
        assert!(bm.get_field("schedule").is_some() && bm.get_field("va_discount_buy").is_some());
        c.ok(
            "activity4YearBonFire.receiveServerReward",
            vec![Value::Int(3)],
            day_d + 21,
        );
        let (bf, _) = c.ok("activity4YearBonFire.getInfo", vec![], day_d + 22);
        assert!(matches!(
            bf.get_field("va_server_reward"),
            Some(Value::Array { dense, .. }) if dense.contains(&Value::Int(3))
        ));
        c.ok(
            "festivalActivity.receiveReward",
            vec![
                Value::Int(1),
                Value::String("recharge".into()),
                Value::Int(2),
            ],
            day_d + 23,
        );
        let (fa, _) = c.ok("festivalActivity.getInfo", vec![], day_d + 24);
        assert_eq!(
            fa.get_field("1")
                .and_then(|g| g.get_field("va_recharge"))
                .and_then(|r| r.get_field("2"))
                .and_then(|c| c.get_field("received_num"))
                .and_then(Value::as_i64),
            Some(1)
        );
        c.ok("activitySignInJoy.sign", vec![Value::Int(1)], day_d + 25);
        c.ok(
            "activitySignInJoy.addUpSign",
            vec![Value::Int(1)],
            day_d + 26,
        );
        let (sj, _) = c.ok("activitySignInJoy.getInfo", vec![], day_d + 27);
        let d1_sj = sj
            .get_field("va_sign_info")
            .and_then(|m| m.get_field("1"))
            .expect("day 1");
        assert_eq!(d1_sj.get_field("isSign"), Some(&Value::Bool(true)));
        assert_eq!(d1_sj.get_field("isAddUpSign"), Some(&Value::Bool(true)));
        c.ok(
            "activityCounsellorXiLian.recvScoreBox",
            vec![Value::Int(1)],
            day_d + 28,
        );
        let (xl, _) = c.ok("activityCounsellorXiLian.getInfo", vec![], day_d + 29);
        assert_eq!(xl.get_field("next_box_id").and_then(Value::as_i64), Some(2));

        // 3. Class B & C: Halidom card daily bucket, RechargeDouble/Gift/LevelRecharge shapes,
        //    HeroesTreasure objects, 9Years login normal+high, weekGift buy_limit=2, SecretEdict oneKey
        {
            let mut g = c.world.inner.lock();
            g.store
                .mutate_player(uid, day_d + 30, |p| {
                    p.event_state.insert(
                        "halidom_idle".into(),
                        PlayerJson::Object(BTreeMap::from([
                            ("card_active".into(), PlayerJson::Bool(true)),
                            ("card_end_time".into(), PlayerJson::from(day_d + 864_000)),
                        ])),
                    );
                    Ok(())
                })
                .expect("activate halidom card");
        }
        c.ok("halidomCollection.recvCardDailyReward", vec![], day_d + 31);
        let (hi, _) = c.ok("halidomCollection.getInfo", vec![], day_d + 32);
        assert_eq!(hi.get_field("card_daily_reward"), Some(&Value::Bool(true)));
        assert!(c
            .err("halidomCollection.recvCardDailyReward", vec![], day_d + 33)
            .contains("already_claimed"));

        c.ok(
            "activityRechargeDouble.receiveReward",
            vec![Value::Int(60)],
            day_d + 34,
        );
        let (rd, _) = c.ok("activityRechargeDouble.getInfo", vec![], day_d + 35);
        assert_eq!(rd.get_field("60").and_then(Value::as_i64), Some(2));
        assert!(rd.get_field("ret").is_none());

        c.ok(
            "activityRechargeGift.receiveRechargeGift",
            vec![Value::Int(1)],
            day_d + 36,
        );
        let (rg, _) = c.ok("activityRechargeGift.getInfo", vec![], day_d + 37);
        assert_eq!(
            rg.get_field("1").and_then(|m| m.get_field("isMake")),
            Some(&Value::Bool(true))
        );

        let (lr0, _) = c.ok("levelRecharge.getInfo", vec![], day_d + 38);
        assert!(matches!(lr0, Value::Array { ref dense, .. } if !dense.is_empty()));

        c.ok(
            "activityHeroesTreasure.receiveTaskRewards",
            vec![Value::Int(1)],
            day_d + 39,
        );
        let (ht, _) = c.ok("activityHeroesTreasure.getInfo", vec![], day_d + 40);
        assert_eq!(
            ht.get_field("task")
                .and_then(|m| m.get_field("1"))
                .and_then(|o| o.get_field("progress"))
                .and_then(Value::as_i64),
            Some(3)
        );

        c.ok(
            "activity9Years.recvLoginReward",
            vec![Value::Int(1), Value::Int(1)],
            day_d + 41,
        );
        c.ok(
            "activity9Years.recvLoginReward",
            vec![Value::Int(1), Value::Int(2)],
            day_d + 42,
        );
        let (ny, _) = c.ok("activity9Years.getInfo", vec![], day_d + 43);
        assert!(ny
            .get_field("edict")
            .and_then(|e| e.get_field("edict_info"))
            .and_then(|m| m.get_field("15"))
            .is_some());

        // weekGift id=5 has authentic buy_limit=2!
        c.ok("weekGift.buy", vec![Value::Int(5)], day_d + 44);
        c.ok("weekGift.buy", vec![Value::Int(5)], day_d + 45);
        assert!(c
            .err("weekGift.buy", vec![Value::Int(5)], day_d + 46)
            .contains("already_claimed"));

        // activitySecretEdict.oneKeyRecvGiftReawrd claims gifts 1..=3
        c.ok(
            "activitySecretEdict.oneKeyRecvGiftReawrd",
            vec![],
            day_d + 47,
        );
        let (se, _) = c.ok("activitySecretEdict.getInfo", vec![], day_d + 48);
        assert_eq!(
            se.get_field("gift_recv_reward")
                .and_then(|m| m.get_field("3")),
            Some(&Value::Bool(true))
        );

        // 4. Class D: Daily reset systems claim on Day D and reject same-day duplicate
        c.ok(
            "activityHeroGift.receiveGift",
            vec![Value::Int(1)],
            day_d + 50,
        );
        assert!(c
            .err(
                "activityHeroGift.receiveGift",
                vec![Value::Int(1)],
                day_d + 51
            )
            .contains("already_claimed"));
        c.ok(
            "activityPowerWheel.exchangeBox",
            vec![Value::Int(0)],
            day_d + 52,
        );
        assert!(c
            .err(
                "activityPowerWheel.exchangeBox",
                vec![Value::Int(0)],
                day_d + 53
            )
            .contains("already_claimed"));
        c.ok(
            "CGClanBattle.receiveScoreReward",
            vec![Value::Int(1)],
            day_d + 54,
        );
        assert!(c
            .err(
                "CGClanBattle.receiveScoreReward",
                vec![Value::Int(1)],
                day_d + 55
            )
            .contains("already_claimed"));
        c.ok(
            "activitySaveGoldExchange.getTaskReward",
            vec![Value::Int(1)],
            day_d + 56,
        );
        assert!(c
            .err(
                "activitySaveGoldExchange.getTaskReward",
                vec![Value::Int(1)],
                day_d + 57
            )
            .contains("already_claimed"));

        // UTC+7 Day D+1: all 5 daily-reset systems reset cleanly and allow fresh claims!
        let (hi_next, _) = c.ok("halidomCollection.getInfo", vec![], day_d1 + 1);
        assert_eq!(
            hi_next.get_field("card_daily_reward"),
            Some(&Value::Bool(false))
        );
        c.ok("halidomCollection.recvCardDailyReward", vec![], day_d1 + 2);
        c.ok(
            "activityHeroGift.receiveGift",
            vec![Value::Int(1)],
            day_d1 + 3,
        );
        c.ok(
            "activityPowerWheel.exchangeBox",
            vec![Value::Int(0)],
            day_d1 + 4,
        );
        c.ok(
            "CGClanBattle.receiveScoreReward",
            vec![Value::Int(1)],
            day_d1 + 5,
        );
        c.ok(
            "activitySaveGoldExchange.getTaskReward",
            vec![Value::Int(1)],
            day_d1 + 6,
        );
    }

    // Cold-restart persistence check for Hội Viên Tâm Huyết
    {
        let cfg = cc_cfg(data_dir.clone());
        let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
        let mut c = CcClient::open(cfg, mapi);
        c.relogin(pid, uid, day_d1 + 100);
        let (fc, _) = c.ok("activityFestivalCeremony.getInfo", vec![], day_d1 + 110);
        assert_eq!(
            fc.get_field("va_score")
                .and_then(|m| m.get_field("1"))
                .and_then(Value::as_i64),
            Some(1)
        );
        assert_eq!(
            fc.get_field("va_score")
                .and_then(|m| m.get_field("2"))
                .and_then(Value::as_i64),
            Some(1)
        );
    }
    let _ = std::fs::remove_dir_all(&data_dir);
}
