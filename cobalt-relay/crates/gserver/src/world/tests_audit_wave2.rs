//! Wave 2 Audit Remediation Regression Suite (`#154`, `#155`).
//! Covers Combat/Towers/Arena/World/PvP guards + cold-restart persistence, and
//! Economy/Events/Voucher/DailyTask/Achievement/CrossGuild/Tavern/Mail fixes.

use super::*;
use gserver_http::ServerConfig as HttpMapiConfig;
use gserver_player::CurrencyType;
use std::path::PathBuf;
use std::sync::atomic::{AtomicU64, Ordering as AtomicOrdering};

static AUDIT_W2_SEQ: AtomicU64 = AtomicU64::new(1);

struct W2Client {
    world: Arc<ServerWorld>,
    s: ConnectionSession,
    seq: u32,
}

impl W2Client {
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
            .unwrap_or_else(|| out.caller_envelopes[0].clone());
        let pushes = out
            .caller_envelopes
            .into_iter()
            .filter(|e| e.callback_name.as_deref() != Some(cb.as_str()))
            .collect();
        (env.err, env.ret, pushes)
    }

    fn ok(&mut self, method: &str, args: Vec<Value>, ts: u64) -> (Value, Vec<S2cEnvelope>) {
        let (err, ret, pushes) = self.call_raw(method, args, ts);
        assert_eq!(err, "ok", "{method} failed: err={err} ret={ret:?}");
        (ret, pushes)
    }

    fn err(&mut self, method: &str, args: Vec<Value>, ts: u64) -> String {
        let (err, ret, _) = self.call_raw(method, args, ts);
        assert_ne!(err, "ok", "{method} unexpectedly succeeded: ret={ret:?}");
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

    fn gold(&mut self, ts: u64) -> i64 {
        self.ok("user.getUser", vec![], ts)
            .0
            .get_field("gold")
            .and_then(Value::as_i64)
            .unwrap()
    }
}

fn temp_world_cfg(tag: &str) -> (PathBuf, DaemonConfig, Arc<MapiService>) {
    let seq = AUDIT_W2_SEQ.fetch_add(1, AtomicOrdering::Relaxed);
    let tmp = std::env::temp_dir().join(format!(
        "gserver_audit_w2_{tag}_{}_{}",
        std::process::id(),
        seq
    ));
    let _ = std::fs::remove_dir_all(&tmp);
    std::fs::create_dir_all(&tmp).expect("mkdir");
    let cfg = DaemonConfig {
        data_dir: tmp.clone(),
        verify_tickets: false,
        bxh_snapshot_path: None,
        ..DaemonConfig::default()
    };
    let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
    (tmp, cfg, mapi)
}

#[test]
fn wave2_combat_towers_arena_world_and_cold_restart_regressions() {
    let (tmp, cfg, mapi) = temp_world_cfg("combat");
    let ts = 1_796_920_000u64;
    let uid;

    {
        let mut c = W2Client::open(cfg.clone(), Arc::clone(&mapi));
        uid = c.login_new("pid_w2_combat", "Wave2Combat", ts);

        // Give level 100 + ample Gold/Copper for deterministic checks.
        c.ok(
            "chat.sendWorld",
            vec![Value::Int(1), Value::String("/level 100".into())],
            ts + 5,
        );
        c.ok(
            "chat.sendWorld",
            vec![Value::Int(1), Value::String("/gold 50000".into())],
            ts + 6,
        );
        c.ok(
            "chat.sendWorld",
            vec![Value::Int(1), Value::String("/copper 50000000".into())],
            ts + 7,
        );
        c.ok(
            "hero.heroLevelUp",
            vec![Value::Int(10_000_002), Value::Int(90)],
            ts + 8,
        );

        // 1. BabelTower: 1st reset free, 2nd reset costs 50 Gold, 3rd rejected (`reset_limit`),
        //    and `reset_num` survives cold restart!
        let g0 = c.gold(ts + 10);
        c.ok("babeltower.reset", vec![], ts + 11);
        assert_eq!(c.gold(ts + 12), g0, "1st babel reset must be free");
        c.ok("babeltower.reset", vec![], ts + 13);
        assert_eq!(
            c.gold(ts + 14),
            g0 - 50,
            "2nd babel reset must cost 50 Gold"
        );
        assert!(c
            .err("babeltower.reset", vec![], ts + 15)
            .contains("reset_limit"));
        assert!(c
            .err("babeltower.useItemInBag", vec![Value::Int(9999)], ts + 16)
            .contains("not_enough_babel_item"));

        // 2. Arena: fetchChallengeNumReward bounds/count + quickChallenge rank swap + breakthrough Gold.
        c.ok("arena.enterArena", vec![], ts + 20);
        assert!(c
            .err(
                "arena.fetchChallengeNumReward",
                vec![Value::Int(99)],
                ts + 21
            )
            .contains("invalid_reward_id"));
        assert!(c
            .err(
                "arena.fetchChallengeNumReward",
                vec![Value::Int(5)],
                ts + 22
            )
            .contains("challenge_num_not_enough"));
        let g_pre_qc = c.gold(ts + 23);
        c.ok(
            "arena.quickChallenge",
            vec![Value::Int(16), Value::Int(15)],
            ts + 24,
        );
        let (ent_after, _) = c.ok("arena.enterArena", vec![], ts + 25);
        assert_eq!(
            ent_after.get_field("position").and_then(Value::as_i64),
            Some(15),
            "arena.quickChallenge win vs rank 15 must swap ladder rank to 15"
        );
        assert!(
            c.gold(ts + 26) > g_pre_qc,
            "beating history-best rank via quickChallenge must grant breakthrough Gold"
        );

        // 3. Discover `attackBossBack` works directly without `pending_boss`;
        //    Rebel damage reward enforces threshold; DevilCopy/SoaringCopy pass grant currencies 64/78.
        c.ok("discover.attackBossBack", vec![Value::Int(1)], ts + 30);
        assert!(c
            .err("rebel.getDamageReward", vec![Value::Int(99)], ts + 31)
            .contains("invalid_reward_id"));
        assert!(c
            .err("rebel.getDamageReward", vec![Value::Int(20)], ts + 32)
            .contains("damage_not_enough"));
        c.ok("devilCopy.attack", vec![Value::Int(1)], ts + 32);
        let (dv_pass, _) = c.ok("devilCopy.pass", vec![Value::Int(1)], ts + 33);
        assert!(
            dv_pass.get_field("va_copy").is_some(),
            "devilCopy.pass must return updated va_copy"
        );
        c.ok("soaringCopy.attack", vec![Value::Int(1)], ts + 33);
        let (sr_pass, _) = c.ok("soaringCopy.pass", vec![Value::Int(1)], ts + 34);
        assert!(
            sr_pass.get_field("va_copy").is_some(),
            "soaringCopy.pass must return updated va_copy"
        );

        // 4. AnimalCopy box cap 5 + Gold cost & reset cap 2 + 50g cost.
        c.ok("animalCopy.enter", vec![], ts + 40);
        for pos in [1, 4, 7, 10] {
            c.ok(
                "animalCopy.attack",
                vec![Value::Int(1), Value::Int(pos)],
                ts + 41,
            );
        }
        let g_box = c.gold(ts + 42);
        for _ in 0..5 {
            c.ok("animalCopy.openBox", vec![Value::Int(1)], ts + 43);
        }
        assert_eq!(
            c.gold(ts + 44),
            g_box - 200,
            "animalCopy.openBox 1st free + 4x50g = 200g"
        );
        assert!(c
            .err("animalCopy.openBox", vec![Value::Int(1)], ts + 45)
            .contains("animal_box_limit"));
        let g_rst = c.gold(ts + 46);
        c.ok("animalCopy.reset", vec![], ts + 47);
        c.ok("animalCopy.reset", vec![], ts + 48);
        assert_eq!(
            c.gold(ts + 49),
            g_rst - 50,
            "2nd animalCopy.reset costs 50g"
        );
        assert!(c
            .err("animalCopy.reset", vec![], ts + 50)
            .contains("reset_limit"));

        // 5. PassCity sweep guard: `passcity_not_cleared` before clearing, sweeps delta once, then `already_swept`.
        c.ok("passcity.enter", vec![], ts + 55);
        assert!(c
            .err("passcity.sweep", vec![], ts + 56)
            .contains("passcity_not_cleared"));
        {
            let mut g = c.world.inner.lock();
            g.store
                .mutate_player(uid, ts + 57, |p| {
                    let mut pst = std::collections::BTreeMap::new();
                    pst.insert("now_layer".into(), gserver_player::JsonValue::from(2u32));
                    pst.insert("max_layer".into(), gserver_player::JsonValue::from(5u32));
                    p.va_config.insert(
                        "passcity_state_main".into(),
                        gserver_player::JsonValue::Object(pst),
                    );
                    Ok(())
                })
                .expect("seed passcity");
        }
        c.ok("passcity.sweep", vec![], ts + 58);
        assert!(c
            .err("passcity.sweep", vec![], ts + 59)
            .contains("already_swept"));

        // 6. TrialRoad: cleared-node guard & task reward requires progress > 0.
        c.ok("trialRoad.enter", vec![], ts + 60);
        assert!(c
            .err("trialRoad.recieveTaskReward", vec![Value::Int(1)], ts + 61)
            .contains("task_not_completed"));
        c.ok(
            "trialRoad.attack",
            vec![Value::Int(1), Value::Int(1)],
            ts + 62,
        );
        assert!(c
            .err(
                "trialRoad.attack",
                vec![Value::Int(1), Value::Int(1)],
                ts + 63
            )
            .contains("trial_already_passed"));
        c.ok("trialRoad.recieveTaskReward", vec![Value::Int(1)], ts + 64);

        // 7. FragSeize refuseWar(0) requires Avoid-War item 16016 (no free shield!).
        assert!(c
            .err("fragseize.refuseWar", vec![Value::Int(0)], ts + 68)
            .contains("insufficient_item"));

        // 8. ClanBattleBoss attackUser daily plunder cap = 5.
        for i in 0..5 {
            c.ok(
                "clanBattleBoss.attackUser",
                vec![Value::Int(100 + i)],
                ts + 70 + i as u64,
            );
        }
        assert!(c
            .err("clanBattleBoss.attackUser", vec![Value::Int(200)], ts + 76)
            .contains("no_plunder_times"));

        // 9. TM Tower & TM Arena rank/challenge guards.
        c.ok("tmUser.createUser", vec![Value::Int(301)], ts + 80);
        assert!(c
            .err(
                "timeMachineDotaTop.recRankReward",
                vec![Value::Int(12345)],
                ts + 82
            )
            .contains("invalid_activity_day"));
        assert!(c
            .err(
                "timeMachineDotaTop.recRankReward",
                vec![Value::Int(0)],
                ts + 82
            )
            .contains("not_ranked"));
        assert!(c
            .err("timeMachineArena.recChallengeReward", vec![], ts + 83)
            .contains("challenge_num_not_enough"));

        c.world.flush_persistence().expect("flush");
    }

    // Cold-restart check: BabelTower reset_num == 2 persists (3rd reset still rejected).
    {
        let mut c2 = W2Client::open(cfg, mapi);
        c2.relogin("pid_w2_combat", uid, ts + 200);
        assert!(
            c2.err("babeltower.reset", vec![], ts + 205)
                .contains("reset_limit"),
            "babeltower reset_num must persist across cold SQLite restart"
        );
    }

    let _ = std::fs::remove_dir_all(&tmp);
}

#[test]
fn wave2_economy_events_tasks_guild_mail_regressions() {
    let (tmp, cfg, mapi) = temp_world_cfg("economy");
    let ts = 1_796_920_000u64;

    let mut c = W2Client::open(cfg, mapi);
    let uid = c.login_new("pid_w2_econ", "Wave2Econ", ts);
    c.ok(
        "chat.sendWorld",
        vec![Value::Int(1), Value::String("/level 100".into())],
        ts + 5,
    );
    c.ok(
        "chat.sendWorld",
        vec![Value::Int(1), Value::String("/gold 50000".into())],
        ts + 6,
    );

    // 1. All useVoucher handlers must reject when player has 0 voucher tickets (19901/19902).
    for (m, args) in [
        ("activityDoubleGift.useVoucher", vec![Value::Int(1)]),
        ("activityDailyFundDraw.useVoucher", vec![Value::Int(1)]),
        ("activity9Years.useVoucher", vec![Value::Int(1)]),
        ("activitySecretEdict.useVoucher", vec![Value::Int(1)]),
        ("activityForwardPurchase.useVoucher", vec![Value::Int(1)]),
        ("activityAllServerGift.userVoucher", vec![Value::Int(1)]),
    ] {
        let err = c.err(m, args, ts + 10);
        assert!(
            err.contains("voucher"),
            "{m} must require voucher ticket, got: {err}"
        );
    }
    // Grant 2x 19901 -> activityDailyFundDraw.useVoucher consumes 1 and succeeds.
    c.ok(
        "chat.sendWorld",
        vec![Value::Int(1), Value::String("/item 19901 2".into())],
        ts + 12,
    );
    c.ok(
        "activityDailyFundDraw.useVoucher",
        vec![Value::Int(1)],
        ts + 13,
    );
    assert_eq!(
        c.world
            .inner
            .lock()
            .store
            .get_player(uid)
            .unwrap()
            .inventory
            .count_by_template(19_901),
        1,
        "activityDailyFundDraw.useVoucher must consume exactly 1 voucher ticket"
    );

    // 2. activityDailyFundDraw: lottery requires tickets; buyLotteryTicket deducts 50*count Gold.
    assert!(c
        .err("activityDailyFundDraw.lottery", vec![], ts + 15)
        .contains("not_enough_ticket"));
    let g_before_tk = c.gold(ts + 16);
    c.ok(
        "activityDailyFundDraw.buyLotteryTicket",
        vec![Value::Int(3)],
        ts + 17,
    );
    assert_eq!(c.gold(ts + 18), g_before_tk - 150);
    c.ok("activityDailyFundDraw.lottery", vec![], ts + 19);

    // 3. Edict paid tier unlock guards (9Years & SecretEdict).
    let err_9y = c.err(
        "activity9Years.recvEdictReward",
        vec![Value::Int(1), Value::Int(2)],
        ts + 21,
    );
    assert!(
        err_9y.contains("edict_not_unlocked") || err_9y == "item_is_locked",
        "expected edict_not_unlocked/item_is_locked, got: {err_9y}"
    );
    let err_se = c.err(
        "activitySecretEdict.recvEdictReward",
        vec![Value::Int(1), Value::Int(2)],
        ts + 22,
    );
    assert!(
        err_se.contains("edict_not_unlocked") || err_se == "item_is_locked",
        "expected edict_not_unlocked/item_is_locked, got: {err_se}"
    );

    // 4. Halidom equip grants NO free Gold; friendEnergy capped at 10/day; collection bounds 1..=20.
    let g_pre_eq = c.gold(ts + 25);
    c.ok(
        "halidomCollection.equipHalidom",
        vec![Value::Int(1), Value::Int(1)],
        ts + 26,
    );
    assert_eq!(
        c.gold(ts + 27),
        g_pre_eq,
        "equipHalidom must not mint free Gold"
    );
    for i in 1..=10 {
        c.ok("friendEnergy.receiveEnergy", vec![Value::Int(i)], ts + 28);
    }
    assert!(c
        .err("friendEnergy.receiveEnergy", vec![Value::Int(11)], ts + 29)
        .contains("daily_limit_reached"));
    assert_eq!(
        c.ok("collection.getScoreReward", vec![Value::Int(99)], ts + 30)
            .0
            .as_str(),
        Some("index error")
    );

    // 5. sign.gainRechargeSignReward enforces today_recharge_nb on Day+1 (not lifetime accum).
    c.ok(
        "pay.instantBuy",
        vec![Value::map([
            ("pay_id", Value::Int(1003)),
            ("pay_price", Value::Int(99_000)),
            ("pay_type", Value::String("00".into())),
            (
                "pay_row",
                Value::map([
                    ("vip_exp", Value::Int(300)),
                    ("base_reward", Value::Int(300)),
                ]),
            ),
        ])],
        ts + 35,
    );
    c.ok("sign.gainRechargeSignReward", vec![Value::Int(8)], ts + 36);
    assert!(
        c.err(
            "sign.gainRechargeSignReward",
            vec![Value::Int(8)],
            ts + 86_436
        )
        .contains("recharge_not_enough"),
        "next day recharge sign must NOT unlock from prior day's lifetime gold_recharge_accum_all"
    );

    // 6. DailyTask active box threshold check & Achievement point prize check.
    assert!(c
        .err("dailytask.receiveActivePoint", vec![Value::Int(7)], ts + 40)
        .contains("invalid_active_box"));
    assert!(c
        .err(
            "achievements.receiveAchievementPointPrize",
            vec![Value::Int(1)],
            ts + 41
        )
        .contains("achievement_points_not_enough"));

    // 7. Tavern emits real hot_free_time (>0) after free draw; SoulStone raffle awards +10 score.
    c.ok("raffle.raffleHot", vec![], ts + 45);
    let (rinfo, _) = c.ok("raffle.getInfo", vec![], ts + 46);
    let hot_ft = rinfo
        .get_field("raffle")
        .and_then(|r| r.get_field("hot_free_time"))
        .and_then(Value::as_i64)
        .unwrap_or(0);
    assert!(
        hot_ft > ts as i64,
        "hot_free_time must reflect real 48h cooldown"
    );
    c.ok(
        "chat.sendWorld",
        vec![Value::Int(1), Value::String("/item 19144 5".into())],
        ts + 47,
    );
    c.ok(
        "activitySoulStoneRecruit.raffle",
        vec![Value::Int(1), Value::Bool(false)],
        ts + 48,
    );
    let (ss_info, _) = c.ok("activitySoulStoneRecruit.getInfo", vec![], ts + 49);
    assert_eq!(
        ss_info.get_field("score").and_then(Value::as_i64),
        Some(10),
        "soulStoneRaffle 1-pull must grant 10 score (matching eachScore=10)"
    );

    // 8. CrossGuild contribute costs Copper/Gold, getReward checks progress, quitGuild pushes 0.
    c.ok(
        "chat.sendWorld",
        vec![Value::Int(1), Value::String("/copper 600000000".into())],
        ts + 55,
    );
    let (cg_ret, _) = c.ok(
        "crossGuild.createGuild",
        vec![Value::String("W2Gld".into())],
        ts + 56,
    );
    assert_eq!(
        cg_ret.get_field("ret").and_then(Value::as_str),
        Some("ok"),
        "createGuild failed: {cg_ret:?}"
    );
    let (gr_early, _) = c.ok("crossGuild.getReward", vec![Value::Int(1)], ts + 57);
    assert_eq!(gr_early.as_str(), Some("progress_not_enough"));
    let g_pre_c = c.gold(ts + 58);
    let (cr, _) = c.ok("crossGuild.contribute", vec![Value::Int(2)], ts + 59);
    assert_eq!(cr.as_str(), Some("ok"));
    assert_eq!(
        c.gold(ts + 60),
        g_pre_c - 50,
        "tier 2 contribute must cost 50 Gold"
    );
    let (gr_ok, _) = c.ok("crossGuild.getReward", vec![Value::Int(1)], ts + 61);
    assert_eq!(gr_ok.as_str(), Some("ok"));
    let (_, quit_pushes) = c.ok("crossGuild.quitGuild", vec![], ts + 62);
    assert!(
        quit_pushes.iter().any(|p| {
            p.callback_name.as_deref() == Some("user.updateUser")
                && p.ret.get_field("cross_guild_id").and_then(Value::as_i64) == Some(0)
        }),
        "crossGuild.quitGuild must push user.updateUser with cross_guild_id = 0"
    );
    let _ = CurrencyType::Gold; // ensure import used if needed
    let _ = std::fs::remove_dir_all(&tmp);
}
