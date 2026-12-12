use super::*;
use gserver_http::ServerConfig as HttpMapiConfig;

macro_rules! vmap {
    ($($k:expr => $v:expr),* $(,)?) => {
        gserver_protocol::Value::map([$(($k, gserver_protocol::Value::from($v))),*])
    };
}

struct RolloverClient {
    world: Arc<ServerWorld>,
    s: ConnectionSession,
    seq: u32,
}

impl RolloverClient {
    fn open(cfg: DaemonConfig, mapi: Arc<MapiService>) -> Self {
        Self {
            world: ServerWorld::open(cfg, mapi).expect("open world"),
            s: ConnectionSession::default(),
            seq: 0,
        }
    }

    fn call_raw(&mut self, method: &str, args: Vec<Value>, ts: u64) -> (String, Vec<S2cEnvelope>) {
        self.seq += 1;
        let cb = format!("{method}_{}", self.seq);
        let tok = if self.s.session_token.is_empty() {
            "0"
        } else {
            self.s.session_token.as_str()
        };
        let req = RpcRequest::new(method, args, tok, cb.clone());
        let out = self.world.handle_rpc_at(&mut self.s, &req, ts);
        (cb, out.caller_envelopes)
    }

    fn call(&mut self, method: &str, args: Vec<Value>, ts: u64) -> Value {
        let (cb, envs) = self.call_raw(method, args, ts);
        let env = envs
            .iter()
            .find(|e| e.callback_name.as_deref() == Some(cb.as_str()))
            .unwrap_or(&envs[0]);
        assert_eq!(env.err, "ok", "{method} at ts={ts} failed: {env:?}");
        env.ret.clone()
    }
}

fn shop_first_bought(shop_ret: &Value) -> Option<i64> {
    match shop_ret.get_field("goods_list") {
        Some(Value::Object(obj)) => obj
            .get("1")
            .and_then(|v| v.get_field("buy_num"))
            .and_then(Value::as_i64),
        Some(Value::Array { assoc, .. }) => assoc
            .iter()
            .find(|(k, _)| k == "1")
            .and_then(|(_, v)| v.get_field("buy_num"))
            .and_then(Value::as_i64),
        _ => None,
    }
}

fn rollover_test_cfg(prefix: &str) -> (std::path::PathBuf, DaemonConfig) {
    let tmp_dir = std::env::temp_dir().join(format!(
        "{prefix}_{}_{}",
        std::process::id(),
        ServerWorld::now_unix_secs()
    ));
    let _ = std::fs::remove_dir_all(&tmp_dir);
    let mut cfg = DaemonConfig {
        data_dir: tmp_dir.clone(),
        verify_tickets: false,
        bxh_snapshot_path: None,
        ..DaemonConfig::default()
    };
    cfg.starter.initial_level = 65;
    cfg.starter.initial_vip = 10;
    cfg.starter.gold = 200_000;
    cfg.starter.copper = 5_000_000;
    (tmp_dir, cfg)
}

#[test]
fn utc7_daily_rollover_resets_all_daily_counters_preserves_permanent_and_survives_cold_restart() {
    // 23:55:00 UTC+7 (16:55:00 UTC) -> +10 minutes -> 00:05:00 UTC+7 (17:05:00 UTC):
    // Crosses UTC+7 midnight while staying on the SAME UTC+0 day AND SAME UTC+7 week!
    let day_d = 1_796_921_700u64;
    let day_d1 = day_d + 600;
    assert_eq!(day_d / 86_400, day_d1 / 86_400);
    assert_eq!(
        gserver_player::utc7_day_index(day_d) + 1,
        gserver_player::utc7_day_index(day_d1)
    );
    assert_eq!(
        gserver_player::utc7_week_index(day_d),
        gserver_player::utc7_week_index(day_d1)
    );

    let (tmp_dir, cfg) = rollover_test_cfg("gserver_utc7_daily_rollover");
    let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
    let uid;

    {
        let mut c = RolloverClient::open(cfg.clone(), Arc::clone(&mapi));
        c.call(
            "user.login",
            vec![vmap!("pid" => "pid_rollover_e2e", "serverID" => "game2900161")],
            day_d,
        );
        c.call(
            "user.createUser",
            vec![Value::Int(1), Value::String("RolloverHero".into())],
            day_d,
        );
        c.call("user.userLogin", vec![], day_d);
        uid = c.s.logged_in_uid.expect("uid");

        // --- DAY D (23:55:00 UTC+7): exhaust major daily counters & set permanent/weekly state ---
        c.call(
            "raffle.singleRaffle",
            vec![Value::Int(1), Value::Int(1)],
            day_d,
        );
        let raf_d = c.call("raffle.getInfo", vec![], day_d);
        let raf_sub_d = raf_d.get_field("raffle").expect("raffle");
        assert_eq!(
            raf_sub_d
                .get_field("primary_free_num")
                .and_then(Value::as_i64),
            Some(1)
        );
        let pity_d = raf_sub_d
            .get_field("primary_raffle_num")
            .and_then(Value::as_i64)
            .unwrap_or(0);
        assert!(pity_d >= 1);

        let shop8_d = c.call("shop.getInfo", vec![Value::Int(8)], day_d);
        let gk8 = shop8_d
            .get_field("goods_key")
            .and_then(Value::as_i64)
            .unwrap_or(0);
        c.call(
            "shop.buy",
            vec![
                Value::Int(8),
                Value::Int(gk8 as i32),
                Value::Int(1),
                Value::Int(1),
            ],
            day_d,
        );
        c.call("user.buyVipGift", vec![Value::Int(1)], day_d);

        // Daily Copy: first clear is free (unlocks 1001), sweep consumes 1 daily attempt (2 -> 1).
        c.call(
            "copy_daily.attack",
            vec![Value::Int(1), Value::Int(1001)],
            day_d,
        );
        c.call(
            "copy_daily.pass",
            vec![Value::Int(1), Value::Int(1001), Value::Int(100)],
            day_d,
        );
        c.call(
            "copy_daily.sweep",
            vec![Value::Int(1), Value::Int(1001)],
            day_d,
        );
        let dc_d = c.call("copy_daily.getInfo", vec![], day_d);
        assert_eq!(
            dc_d.get_field("copy")
                .and_then(|v| v.get_field("1"))
                .and_then(|v| v.get_field("last_num"))
                .and_then(Value::as_i64),
            Some(1)
        );

        // Arena, economy, praise, sign, VIP benefits, daily task
        c.call(
            "arena.challenge",
            vec![Value::Int(15), Value::Int(15)],
            day_d,
        );
        let arena_d = c.call("arena.enterArena", vec![], day_d);
        assert_eq!(
            arena_d.get_field("attack_num").and_then(Value::as_i64),
            Some(1)
        );
        let arena_pos_d = arena_d
            .get_field("position")
            .and_then(Value::as_i64)
            .expect("arena position");

        c.call("user.buyCopper", vec![Value::Int(2)], day_d);
        c.call("user.buyExecution", vec![Value::Int(1)], day_d);
        c.call(
            "praise.doPraise",
            vec![Value::Int(uid as i32), Value::Int(1)],
            day_d,
        );
        c.call("sign.signToday", vec![], day_d);
        c.call("vipBenefit.makeDailyBenefit", vec![Value::Int(1)], day_d);
        c.call("vipBenefit.makeWeeklyBenefit", vec![Value::Int(1)], day_d);
        c.call("dailytask.receiveTask", vec![Value::Int(12)], day_d);
        let dt_d = c.call("dailytask.getInfo", vec![], day_d);
        assert!(
            dt_d.get_field("active_point")
                .and_then(Value::as_i64)
                .unwrap_or(0)
                > 0
        );

        // --- All 7 player_rpcs daily subsystems on Day D ---
        c.call(
            "animalCopy.attack",
            vec![Value::Int(1), Value::Int(1)],
            day_d,
        );
        c.call("animalCopy.buyChallengeNum", vec![Value::Int(1)], day_d);
        c.call("animalCopy.setIsSkip", vec![Value::Int(1)], day_d);
        let ac_d = c.call("animalCopy.getInfo", vec![], day_d);
        assert_eq!(
            ac_d.get_field("challenge_num").and_then(Value::as_i64),
            Some(6)
        );
        assert_eq!(
            ac_d.get_field("challenge_buy_num").and_then(Value::as_i64),
            Some(1)
        );
        assert_eq!(ac_d.get_field("cur_pos").and_then(Value::as_i64), Some(1));

        c.call("pillCopy.buyAttackTimes", vec![Value::Int(1)], day_d);
        {
            let mut guard = c.world.inner.lock();
            guard
                .store
                .mutate_player_in_place(uid, day_d, |p| {
                    if let Some(gserver_player::JsonValue::Object(st)) =
                        p.va_config.get_mut("pill_copy_state_main")
                    {
                        let ch = BTreeMap::from([
                            ("star".into(), gserver_player::JsonValue::from(3u32)),
                            ("prize".into(), gserver_player::JsonValue::from(0u32)),
                            ("is_pass".into(), gserver_player::JsonValue::from(1u32)),
                        ]);
                        st.insert(
                            "chapters".into(),
                            gserver_player::JsonValue::Object(BTreeMap::from([(
                                "9001".into(),
                                gserver_player::JsonValue::Object(ch),
                            )])),
                        );
                    }
                })
                .expect("seed pillCopy chapter");
        }
        let pc_d = c.call("pillCopy.getBaseInfo", vec![], day_d);
        assert_eq!(pc_d.get_field("left_num").and_then(Value::as_i64), Some(4));
        assert_eq!(pc_d.get_field("buy_num").and_then(Value::as_i64), Some(1));
        c.call("statueCopy.buyAttackTimes", vec![Value::Int(1)], day_d);
        c.call("darkGoldCopy.buyAttackTimes", vec![Value::Int(1)], day_d);

        c.call("passcity.gotoBattle", vec![], day_d);
        c.call("passcity.recover", vec![], day_d);
        c.call("passcity.buyAttackNum", vec![Value::Int(1)], day_d);
        let pass_d = c.call("passcity.getInfo", vec![], day_d);
        assert_eq!(
            pass_d.get_field("attack_num").and_then(Value::as_i64),
            Some(1)
        );
        assert_eq!(
            pass_d.get_field("recover_num_free").and_then(Value::as_i64),
            Some(1)
        );
        assert_eq!(
            pass_d.get_field("buy_attack_num").and_then(Value::as_i64),
            Some(1)
        );

        c.call("clanBattleBoss.attack", vec![], day_d);
        let cbb_d = c.call("clanBattleBoss.getInfo", vec![], day_d);
        assert_eq!(
            cbb_d
                .get_field("boss_num")
                .and_then(|v| v.get_field("used"))
                .and_then(Value::as_i64),
            Some(1)
        );
        let cbb_integral_d = cbb_d
            .get_field("integral")
            .and_then(Value::as_i64)
            .unwrap_or(0);

        c.call("trialRoad.getInfo", vec![], day_d);
        c.call("trialRoad.refresh", vec![], day_d);
        c.call("trialRoad.repel", vec![], day_d);
        let tr_d = c.call("trialRoad.getInfo", vec![], day_d);
        assert_eq!(
            tr_d.get_field("refresh_free_num").and_then(Value::as_i64),
            Some(1)
        );
        assert_eq!(
            tr_d.get_field("repel_free_num").and_then(Value::as_i64),
            Some(1)
        );

        c.call("exploreSoul.call", vec![Value::Int(4)], day_d);
        let es_d = c.call("exploreSoul.getInfo", vec![], day_d);
        assert_eq!(es_d.get_field("callCount").and_then(Value::as_i64), Some(1));
        assert_eq!(es_d.get_field("npc").and_then(Value::as_i64), Some(4));

        c.call("armHouse.levelUp", vec![], day_d);
        let ah_d = c.call("armHouse.getInfo", vec![], day_d);
        assert_eq!(ah_d.get_field("exp").and_then(Value::as_i64), Some(200));
        assert_eq!(
            ah_d.get_field("todayExp").and_then(Value::as_i64),
            Some(200)
        );

        // Time Machine Tavern on Day D
        c.call(
            "tmUser.createUser",
            vec![Value::Int(1), Value::Int(109)],
            day_d,
        );
        c.call("tmUser.enter", vec![], day_d);
        c.call(
            "tmRaffle.singleRaffle",
            vec![Value::Int(1), Value::Int(1)],
            day_d,
        );
        let tm_raf_d = c.call("tmRaffle.getInfo", vec![], day_d);
        assert_eq!(
            tm_raf_d
                .get_field("raffle")
                .and_then(|v| v.get_field("primary_free_num"))
                .and_then(Value::as_i64),
            Some(1)
        );
        c.call("tmUser.leave", vec![], day_d);

        // --- DAY D+1 (00:05:00 UTC+7 — staying connected, NO relogin!) ---
        let raf_d1 = c.call("raffle.getInfo", vec![], day_d1);
        let raf_sub_d1 = raf_d1.get_field("raffle").expect("raffle d1");
        assert_eq!(
            raf_sub_d1
                .get_field("primary_free_num")
                .and_then(Value::as_i64),
            Some(0)
        );
        assert_eq!(
            raf_sub_d1
                .get_field("primary_raffle_num")
                .and_then(Value::as_i64),
            Some(pity_d)
        );

        let shop8_d1 = c.call("shop.getInfo", vec![Value::Int(8)], day_d1);
        assert_eq!(shop_first_bought(&shop8_d1), Some(0));

        let dc_d1 = c.call("copy_daily.getInfo", vec![], day_d1);
        let dc1 = dc_d1
            .get_field("copy")
            .and_then(|v| v.get_field("1"))
            .expect("dc 1");
        assert_eq!(dc1.get_field("last_num").and_then(Value::as_i64), Some(2));
        assert_eq!(
            dc1.get_field("max_pass").and_then(Value::as_i64),
            Some(1001)
        );

        let arena_d1 = c.call("arena.enterArena", vec![], day_d1);
        assert_eq!(
            arena_d1.get_field("attack_num").and_then(Value::as_i64),
            Some(0)
        );
        assert_eq!(
            arena_d1.get_field("position").and_then(Value::as_i64),
            Some(arena_pos_d)
        );

        let dt_d1 = c.call("dailytask.getInfo", vec![], day_d1);
        assert_eq!(
            dt_d1.get_field("active_point").and_then(Value::as_i64),
            Some(0)
        );

        let user_d1 = c.call("user.getUser", vec![], day_d1);
        assert_eq!(
            user_d1
                .get_field("buy_copper_accum")
                .and_then(Value::as_i64),
            Some(0)
        );
        assert_eq!(
            user_d1
                .get_field("buy_execution_accum")
                .and_then(Value::as_i64),
            Some(0)
        );

        let praise_d1 = c.call("praise.getPraiseInfo", vec![], day_d1);
        assert_eq!(
            praise_d1.get_field("praise_num").and_then(Value::as_i64),
            Some(0)
        );

        let vb_d1 = c.call("vipBenefit.getBenefitInfo", vec![], day_d1);
        assert!(
            matches!(vb_d1.get_field("daily"), Some(Value::Array { dense, .. }) if dense.is_empty())
        );
        assert!(
            matches!(vb_d1.get_field("weekly"), Some(Value::Array { dense, .. }) if dense.len() == 1)
        );

        let sign_d1 = c.call("sign.signToday", vec![], day_d1);
        assert_eq!(
            sign_d1.get_field("sign_num").and_then(Value::as_i64),
            Some(2)
        );

        let vip_gift_d1 = c.call("user.getVipGiftInfo", vec![], day_d1);
        assert!(matches!(vip_gift_d1, Value::Array { ref dense, .. } if dense.len() == 1));

        // Verify all 7 player_rpcs subsystems reset daily counters & preserve permanent state
        let ac_d1 = c.call("animalCopy.getInfo", vec![], day_d1);
        assert_eq!(
            ac_d1.get_field("challenge_num").and_then(Value::as_i64),
            Some(5)
        );
        assert_eq!(
            ac_d1.get_field("challenge_buy_num").and_then(Value::as_i64),
            Some(0)
        );
        assert_eq!(
            ac_d1.get_field("reset_num").and_then(Value::as_i64),
            Some(0)
        );
        assert_eq!(ac_d1.get_field("cur_pos").and_then(Value::as_i64), Some(1));
        assert_eq!(ac_d1.get_field("is_skip").and_then(Value::as_i64), Some(1));

        let pc_d1 = c.call("pillCopy.getBaseInfo", vec![], day_d1);
        assert_eq!(pc_d1.get_field("left_num").and_then(Value::as_i64), Some(3));
        assert_eq!(pc_d1.get_field("buy_num").and_then(Value::as_i64), Some(0));
        assert_eq!(
            pc_d1
                .get_field("va_copy")
                .and_then(|v| v.get_field("9001"))
                .and_then(|v| v.get_field("star"))
                .and_then(Value::as_i64),
            Some(3)
        );
        for m in ["statueCopy.getBaseInfo", "darkGoldCopy.getBaseInfo"] {
            let r = c.call(m, vec![], day_d1);
            assert_eq!(r.get_field("left_num").and_then(Value::as_i64), Some(3));
            assert_eq!(r.get_field("buy_num").and_then(Value::as_i64), Some(0));
        }

        let pass_d1 = c.call("passcity.getInfo", vec![], day_d1);
        for k in [
            "attack_num",
            "recover_num",
            "recover_num_free",
            "buy_attack_num",
            "elite_attack_num",
            "elite_buy_attack_num",
        ] {
            assert_eq!(
                pass_d1.get_field(k).and_then(Value::as_i64),
                Some(0),
                "passcity.{k}"
            );
        }

        let cbb_d1 = c.call("clanBattleBoss.getInfo", vec![], day_d1);
        assert_eq!(
            cbb_d1
                .get_field("boss_num")
                .and_then(|v| v.get_field("used"))
                .and_then(Value::as_i64),
            Some(0)
        );
        assert_eq!(
            cbb_d1
                .get_field("boss_num")
                .and_then(|v| v.get_field("all"))
                .and_then(Value::as_i64),
            Some(5)
        );
        assert_eq!(
            cbb_d1.get_field("integral").and_then(Value::as_i64),
            Some(cbb_integral_d)
        );

        let tr_d1 = c.call("trialRoad.getInfo", vec![], day_d1);
        assert_eq!(tr_d1.get_field("hp").and_then(Value::as_i64), Some(3));
        assert_eq!(
            tr_d1.get_field("refresh_free_num").and_then(Value::as_i64),
            Some(0)
        );
        assert_eq!(
            tr_d1.get_field("repel_free_num").and_then(Value::as_i64),
            Some(0)
        );
        assert_eq!(
            tr_d1.get_field("repel_pay_num").and_then(Value::as_i64),
            Some(0)
        );

        let es_d1 = c.call("exploreSoul.getInfo", vec![], day_d1);
        assert_eq!(
            es_d1.get_field("callCount").and_then(Value::as_i64),
            Some(0)
        );
        assert_eq!(
            es_d1.get_field("use_free_count").and_then(Value::as_i64),
            Some(0)
        );
        assert_eq!(es_d1.get_field("npc").and_then(Value::as_i64), Some(4));

        let ah_d1 = c.call("armHouse.getInfo", vec![], day_d1);
        assert_eq!(ah_d1.get_field("todayExp").and_then(Value::as_i64), Some(0));
        assert_eq!(ah_d1.get_field("exp").and_then(Value::as_i64), Some(200));

        c.call("tmUser.enter", vec![], day_d1);
        let tm_raf_d1 = c.call("tmRaffle.getInfo", vec![], day_d1);
        assert_eq!(
            tm_raf_d1
                .get_field("raffle")
                .and_then(|v| v.get_field("primary_free_num"))
                .and_then(Value::as_i64),
            Some(0)
        );

        c.world.flush_persistence().expect("flush");
    }

    // --- COLD SQLITE RESTART on Day D+1: verify rolled-over state & permanent progress survive ---
    {
        let mut c2 = RolloverClient::open(cfg, mapi);
        let t_cold = day_d1 + 30;
        c2.call(
            "user.login",
            vec![vmap!("pid" => "pid_rollover_e2e", "serverID" => "game2900161")],
            t_cold,
        );
        c2.call("user.userLogin", vec![Value::Int(uid as i32)], t_cold);
        let raf_cold = c2.call("raffle.getInfo", vec![], t_cold);
        assert_eq!(
            raf_cold
                .get_field("raffle")
                .and_then(|v| v.get_field("primary_free_num"))
                .and_then(Value::as_i64),
            Some(0)
        );
        let vip_gift_cold = c2.call("user.getVipGiftInfo", vec![], t_cold);
        assert!(matches!(vip_gift_cold, Value::Array { ref dense, .. } if dense.len() == 1));
        let dc_cold = c2.call("copy_daily.getInfo", vec![], t_cold);
        let dc1 = dc_cold
            .get_field("copy")
            .and_then(|v| v.get_field("1"))
            .expect("dc cold");
        assert_eq!(dc1.get_field("last_num").and_then(Value::as_i64), Some(2));
        assert_eq!(
            dc1.get_field("max_pass").and_then(Value::as_i64),
            Some(1001)
        );
    }

    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn legacy_pre_patch_profile_without_reset_day_rolls_over_on_login_before_record_user_login() {
    let day_d = 1_781_196_900u64; // 2026-06-11 23:55:00 UTC+7
    let day_d1 = day_d + 600; // 2026-06-12 00:05:00 UTC+7
    let (tmp_dir, cfg) = rollover_test_cfg("gserver_legacy_rollover");
    let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
    let uid;

    {
        let mut c = RolloverClient::open(cfg.clone(), Arc::clone(&mapi));
        c.call(
            "user.login",
            vec![vmap!("pid" => "pid_legacy_db", "serverID" => "game2900161")],
            day_d,
        );
        c.call(
            "user.createUser",
            vec![Value::Int(1), Value::String("LegacyHero".into())],
            day_d,
        );
        c.call("user.userLogin", vec![], day_d);
        uid = c.s.logged_in_uid.expect("uid");

        c.call(
            "raffle.singleRaffle",
            vec![Value::Int(1), Value::Int(1)],
            day_d,
        );
        let shop8 = c.call("shop.getInfo", vec![Value::Int(8)], day_d);
        let gk8 = shop8
            .get_field("goods_key")
            .and_then(Value::as_i64)
            .unwrap_or(0);
        c.call(
            "shop.buy",
            vec![
                Value::Int(8),
                Value::Int(gk8 as i32),
                Value::Int(1),
                Value::Int(1),
            ],
            day_d,
        );
        c.call("animalCopy.buyChallengeNum", vec![Value::Int(1)], day_d);

        // Simulate a legacy pre-patch SQLite profile that had ALREADY logged in once on Day D+1
        // before deploying this patch: no `last_daily_reset_day`, legacy shop `day_bucket = 0`,
        // `last_login_time = day_d`, `login_time = day_d1`.
        {
            let mut guard = c.world.inner.lock();
            guard
                .store
                .mutate_player_in_place(uid, day_d, |p| {
                    p.va_config.remove(gserver_player::LAST_DAILY_RESET_DAY_KEY);
                    p.last_login_time = day_d;
                    p.login_time = day_d1;
                    if let Some(gserver_player::JsonValue::Object(ge)) =
                        p.raffle_state.get_mut("gameplay_engines")
                    {
                        if let Some(gserver_player::JsonValue::Object(shops)) = ge.get_mut("shops")
                        {
                            for sheet in shops.values_mut() {
                                if let gserver_player::JsonValue::Object(sm) = sheet {
                                    sm.remove("day_bucket");
                                }
                            }
                        }
                    }
                })
                .expect("mutate legacy profile");
        }
        c.world.flush_persistence().expect("flush");
    }

    // Cold reopen on Day D+1: logging in must run rollover BEFORE `record_user_login` overwrites
    // `last_login_time`, unstucking Tavern, Shop 8 (legacy `day_bucket == 0`), & animalCopy.
    {
        let mut c2 = RolloverClient::open(cfg, mapi);
        let t_login = day_d1 + 60;
        c2.call(
            "user.login",
            vec![vmap!("pid" => "pid_legacy_db", "serverID" => "game2900161")],
            t_login,
        );
        c2.call("user.userLogin", vec![Value::Int(uid as i32)], t_login);

        let raf = c2.call("raffle.getInfo", vec![], t_login);
        assert_eq!(
            raf.get_field("raffle")
                .and_then(|v| v.get_field("primary_free_num"))
                .and_then(Value::as_i64),
            Some(0)
        );
        let shop8 = c2.call("shop.getInfo", vec![Value::Int(8)], t_login);
        assert_eq!(shop_first_bought(&shop8), Some(0));
        let ac = c2.call("animalCopy.getInfo", vec![], t_login);
        assert_eq!(
            ac.get_field("challenge_num").and_then(Value::as_i64),
            Some(5)
        );

        // Subsequent same-day action after migration rollover must NOT be re-wiped.
        c2.call(
            "raffle.singleRaffle",
            vec![Value::Int(1), Value::Int(1)],
            t_login + 5,
        );
        let raf_after = c2.call("raffle.getInfo", vec![], t_login + 10);
        assert_eq!(
            raf_after
                .get_field("raffle")
                .and_then(|v| v.get_field("primary_free_num"))
                .and_then(Value::as_i64),
            Some(1)
        );
    }

    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn shop_buy_qua_delivers_main_reply_before_bag_update_and_rollover_respects_ware_type() {
    let (tmp_dir, cfg) = rollover_test_cfg("shop_qua_order");
    let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));

    let day_d = 1_780_000_000u64;
    let day_d1 = day_d + 86_400;

    let mut c = RolloverClient::open(cfg, mapi);
    c.call(
        "user.login",
        vec![vmap!("pid" => "pid_shop_qua", "serverID" => "game2900161")],
        day_d,
    );
    c.call(
        "user.createUser",
        vec![Value::Int(1), Value::String("ShopQuaTester".into())],
        day_d + 1,
    );
    let b4 = c.call("user.getUserBeforLogin", vec![], day_d + 2);
    let uid = b4.get_field("uid").and_then(Value::as_i64).unwrap() as u64;
    c.call("user.userLogin", vec![Value::Int(uid as i32)], day_d + 3);
    c.call(
        "chat.sendWorld",
        vec![Value::Int(1), Value::String("/lv 150".into())],
        day_d + 4,
    );
    c.call(
        "chat.sendWorld",
        vec![Value::Int(1), Value::String("/rich".into())],
        day_d + 5,
    );
    {
        let mut guard = c.world.inner.lock();
        guard
            .store
            .mutate_player_in_place(uid, day_d + 6, |p| {
                p.grant_currency(gserver_player::CurrencyType::TowerCoin, 500_000, day_d + 6);
            })
            .expect("grant tower_num");
    }

    let s7 = c.call("shop.getInfo", vec![Value::Int(7)], day_d + 10);
    let gk7 = s7
        .get_field("goods_key")
        .and_then(Value::as_i64)
        .unwrap_or(0) as i32;

    // #245 regression 1: Buying Shop Trang Bị (st=7) Quà ITEM id=110 (Đá Luyện Trang Sức x200)
    // MUST deliver `main_env` ("ok") STRICTLY BEFORE `bag.update` and `user.updateUser` so Lua
    // `BaseShopProxy:onBuyData` increments `buyNum` before `BAG_DATA_CHANGE` re-renders the cell!
    let (cb110, envs110) = c.call_raw(
        "shop.buy",
        vec![
            Value::Int(7),
            Value::Int(gk7),
            Value::Int(110),
            Value::Int(110),
            Value::Int(1),
        ],
        day_d + 11,
    );
    let main_idx = envs110
        .iter()
        .position(|e| e.callback_name.as_deref() == Some(cb110.as_str()))
        .expect("main_env for shop.buy");
    assert_eq!(envs110[main_idx].err, "ok");
    let bag_idx = envs110
        .iter()
        .position(|e| e.callback_name.as_deref() == Some("bag.update"))
        .expect("bag.update push for shop.buy item");
    let usr_idx = envs110
        .iter()
        .position(|e| e.callback_name.as_deref() == Some("user.updateUser"))
        .expect("user.updateUser push for shop.buy");
    assert!(
        main_idx < bag_idx && bag_idx < usr_idx,
        "shop.buy must deliver main_env ({main_idx}) < bag.update ({bag_idx}) < user.updateUser ({usr_idx})"
    );

    // Also buy daily-limited ware_type=1 id=42 (max_buy=1) on Day D.
    c.call(
        "shop.buy",
        vec![
            Value::Int(7),
            Value::Int(gk7),
            Value::Int(42),
            Value::Int(42),
            Value::Int(1),
        ],
        day_d + 12,
    );

    // #245 regression 2: Across UTC+7 midnight (Day D+1), ware_type=0 Quà id=110 stays bought=1
    // (second buy fails), while ware_type=1 daily id=42 (max_buy=1) resets and succeeds again!
    let s7_next = c.call("shop.getInfo", vec![Value::Int(7)], day_d1 + 10);
    let gk7_next = s7_next
        .get_field("goods_key")
        .and_then(Value::as_i64)
        .unwrap_or(0) as i32;
    let (cb_dup, envs_dup) = c.call_raw(
        "shop.buy",
        vec![
            Value::Int(7),
            Value::Int(gk7_next),
            Value::Int(110),
            Value::Int(110),
            Value::Int(1),
        ],
        day_d1 + 11,
    );
    let dup_env = envs_dup
        .iter()
        .find(|e| e.callback_name.as_deref() == Some(cb_dup.as_str()))
        .expect("dup shop.buy reply");
    assert_ne!(
        dup_env.err, "ok",
        "ware_type=0 Quà id=110 must stay sold out across UTC+7 midnight"
    );
    c.call(
        "shop.buy",
        vec![
            Value::Int(7),
            Value::Int(gk7_next),
            Value::Int(42),
            Value::Int(42),
            Value::Int(1),
        ],
        day_d1 + 12,
    );

    let _ = std::fs::remove_dir_all(&tmp_dir);
}
