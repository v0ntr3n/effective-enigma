use super::*;
use gserver_http::ServerConfig as HttpMapiConfig;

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

    fn call_full(&mut self, method: &str, args: Vec<Value>, ts: u64) -> HandledRpc {
        self.seq += 1;
        let cb = format!("{method}_{}", self.seq);
        let tok = if self.s.session_token.is_empty() {
            "0"
        } else {
            self.s.session_token.as_str()
        };
        let req = RpcRequest::new(method, args, tok, cb);
        self.world.handle_rpc_at(&mut self.s, &req, ts)
    }

    fn call(&mut self, method: &str, args: Vec<Value>, ts: u64) -> (Value, Vec<S2cEnvelope>) {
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
        assert_eq!(env.err, "ok", "{method} at ts={ts} failed: {env:?}");
        (env.ret.clone(), out.caller_envelopes)
    }
}

fn make_cfg(prefix: &str) -> (std::path::PathBuf, DaemonConfig) {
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
    cfg.starter.initial_level = 80;
    cfg.starter.initial_vip = 12;
    cfg.starter.gold = 200_000;
    cfg.starter.copper = 5_000_000;
    (tmp_dir, cfg)
}

#[test]
fn world_mine_owner_identity_extend_end_capture_reports_quick_search_and_reward_center() {
    let base_ts = 1_796_920_000u64;
    let (tmp_dir, cfg) = make_cfg("gserver_world_mine_e2e");
    let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
    let uid;

    {
        let mut c = TestClient::open(cfg.clone(), Arc::clone(&mapi));
        c.call(
            "user.login",
            vec![vmap!("pid" => "pid_wm_owner", "serverID" => "game2900161")],
            base_ts,
        );
        c.call(
            "user.createUser",
            vec![Value::Int(1), Value::String("DoanThanhHero".into())],
            base_ts,
        );
        c.call("user.userLogin", vec![], base_ts);
        uid = c.s.logged_in_uid.expect("uid");
        let (user_info, _) = c.call("user.getUser", vec![], base_ts);
        let user_pid = user_info
            .get_field("pid")
            .and_then(Value::as_str)
            .expect("user.pid string")
            .to_owned();
        let user_sid = user_info
            .get_field("server_id")
            .and_then(Value::as_i64)
            .expect("user.server_id");

        // 1. Capture Thành-Đỉnh (page 1001, pos 3 -> tid 8, base_reward 1200, chest 34021).
        let (atk_ret, atk_envs) = c.call(
            "worldMine.attack",
            vec![
                Value::Int(1001),
                Value::Int(3),
                Value::Int(0),
                Value::Int(0),
            ],
            base_ts,
        );
        assert_eq!(atk_ret.get_field("ret").and_then(Value::as_str), Some("ok"));
        let refresh = atk_envs
            .iter()
            .find(|e| e.callback_name.as_deref() == Some("re.worldMine.refreshMine"))
            .expect("re.worldMine.refreshMine push");
        assert_eq!(
            refresh.ret.get_field("pid").and_then(Value::as_str),
            Some(user_pid.as_str()),
            "worldMine refreshMine pid must match user.getUser string pid for isMeBySidAndPid"
        );
        assert_eq!(
            refresh.ret.get_field("server_id").and_then(Value::as_i64),
            Some(user_sid)
        );

        // 2. Verify getMyInfo, getMineByServerIdAndPid (string pid), getAllReport, & quickSearch.
        let (my_info, _) = c.call("worldMine.getMyInfo", vec![], base_ts + 5);
        let self_first = match my_info.get_field("selfInfo") {
            Some(Value::Array { dense, .. }) => dense.first().cloned().expect("selfInfo[0]"),
            _ => panic!("expected dense selfInfo"),
        };
        assert_eq!(
            self_first.get_field("pid").and_then(Value::as_str),
            Some(user_pid.as_str())
        );
        assert_eq!(
            self_first.get_field("server_id").and_then(Value::as_i64),
            Some(user_sid)
        );

        let (found_by_pid, _) = c.call(
            "worldMine.getMineByServerIdAndPid",
            vec![Value::Int(user_sid as i32), Value::String(user_pid.clone())],
            base_ts + 6,
        );
        assert!(matches!(found_by_pid, Value::Array { ref dense, .. } if dense.len() == 1));

        let (reports, _) = c.call("worldMine.getAllReport", vec![], base_ts + 7);
        assert!(
            matches!(reports, Value::Array { ref dense, .. } if !dense.is_empty()),
            "Thông Tin Chiếm must record real capture report"
        );

        // Page 1001 pos 3 is occupied; quickSearch(field=1, mineTid=8) must find empty page 1002!
        let (qs, _) = c.call(
            "worldMine.quickSearch",
            vec![Value::Int(1), Value::Int(8)],
            base_ts + 8,
        );
        assert!(
            qs.get_field("pageInfo")
                .and_then(|v| v.get_field("1002"))
                .is_some(),
            "quickSearch for Thành-Đỉnh (tid=8) must jump to unoccupied page 1002"
        );

        // 3. Extend twice (longer_limit = 2 -> 24h), 3rd returns extend_limit.
        let (ext1, _) = c.call(
            "worldMine.extend",
            vec![Value::Int(1001), Value::Int(3)],
            base_ts + 10,
        );
        assert_eq!(ext1.get_field("ret").and_then(Value::as_str), Some("ok"));
        let (ext2, _) = c.call(
            "worldMine.extend",
            vec![Value::Int(1001), Value::Int(3)],
            base_ts + 20,
        );
        assert_eq!(ext2.get_field("ret").and_then(Value::as_str), Some("ok"));
        let (ext3, _) = c.call(
            "worldMine.extend",
            vec![Value::Int(1001), Value::Int(3)],
            base_ts + 30,
        );
        assert_eq!(
            ext3.get_field("ret").and_then(Value::as_str),
            Some("extend_limit")
        );

        // 4. End capture after 8h (28_800s): must deliver Bá Lệnh (640) + 1x chest 34021 via
        //    Reward Center (`source = 225`) + live `re.reward.new` push!
        let t_end = base_ts + 28_800;
        let (end_ret, end_envs) = c.call(
            "worldMine.endCapture",
            vec![Value::Int(1001), Value::Int(3)],
            t_end,
        );
        assert_eq!(end_ret.get_field("ret").and_then(Value::as_str), Some("ok"));
        assert!(
            end_envs
                .iter()
                .any(|e| e.callback_name.as_deref() == Some("re.reward.new")),
            "worldMine.endCapture must push re.reward.new to light up Lĩnh Thưởng red dot"
        );
        let clear_push = end_envs
            .iter()
            .find(|e| e.callback_name.as_deref() == Some("re.worldMine.refreshMine"))
            .expect("clear push");
        assert_eq!(
            clear_push.ret.get_field("pid").and_then(Value::as_i64),
            Some(0)
        );
        assert!(clear_push.ret.get_field("va_extra").is_some());

        // Inspect Reward Center list -> source 225, Bá Lệnh [32,0,640] + chest [4,34021,1].
        let (rlist, _) = c.call(
            "reward.getRewardList",
            vec![Value::Int(0), Value::Int(100)],
            t_end + 5,
        );
        let bundles = match rlist {
            Value::Array { dense, .. } => dense,
            _ => panic!("expected dense reward list"),
        };
        let wm_bundle = bundles
            .iter()
            .find(|b| b.get_field("source").and_then(Value::as_i64) == Some(225))
            .expect("source=225 worldMine reward bundle");
        let rid = wm_bundle
            .get_field("rid")
            .and_then(Value::as_i64)
            .expect("rid");
        let va_rw = match wm_bundle.get_field("va_reward") {
            Some(Value::Array { dense, .. }) => dense,
            _ => panic!("va_reward array"),
        };
        assert_eq!(
            va_rw[1].get_field("time").and_then(Value::as_i64),
            Some(28_800),
            "source=225 metadata.time must equal elapsed seconds"
        );
        let items = match &va_rw[0] {
            Value::Array { dense, .. } => dense,
            _ => panic!("va_reward[0] items"),
        };
        let has_ba_lenh = items.iter().any(|t| match t {
            Value::Array { dense, .. } => {
                dense.first().and_then(Value::as_i64) == Some(32)
                    && dense.get(2).and_then(Value::as_i64) == Some(640)
            }
            _ => false,
        });
        let has_chest = items.iter().any(|t| match t {
            Value::Array { dense, .. } => {
                dense.first().and_then(Value::as_i64) == Some(4)
                    && dense.get(1).and_then(Value::as_i64) == Some(34_021)
                    && dense.get(2).and_then(Value::as_i64) == Some(1)
            }
            _ => false,
        });
        assert!(has_ba_lenh, "expected [32, 0, 640] Bá Lệnh in {items:?}");
        assert!(has_chest, "expected [4, 34021, 1] chest in {items:?}");

        // Claim reward -> credits lordwar_coin += 640 & chest 34021!
        let _ = c.call(
            "reward.receiveByRidArr",
            vec![Value::dense_array(vec![Value::Int(rid as i32)])],
            t_end + 10,
        );
        let (u_after, _) = c.call("user.getUser", vec![], t_end + 12);
        assert_eq!(
            u_after.get_field("lordwar_coin").and_then(Value::as_i64),
            Some(640),
            "claiming source=225 reward must credit lordwar_coin (Bá Lệnh)"
        );
        c.world.flush_persistence().expect("flush");
    }

    // Verify cold SQLite persistence of credited lordwar_coin.
    {
        let mut c2 = TestClient::open(cfg, mapi);
        let t_cold = base_ts + 29_000;
        c2.call(
            "user.login",
            vec![vmap!("pid" => "pid_wm_owner", "serverID" => "game2900161")],
            t_cold,
        );
        c2.call("user.userLogin", vec![Value::Int(uid as i32)], t_cold);
        let (u_cold, _) = c2.call("user.getUser", vec![], t_cold);
        assert_eq!(
            u_cold.get_field("lordwar_coin").and_then(Value::as_i64),
            Some(640)
        );
    }

    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn daily_rollover_delivers_arena_rank_and_expired_mine_rewards_into_reward_center() {
    let day_d = 1_796_921_700u64; // 23:55:00 UTC+7
    let day_d1 = day_d + 600; // 00:05:00 UTC+7 (next UTC+7 day!)
    let (tmp_dir, cfg) = make_cfg("gserver_new_day_rewards");
    let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));

    {
        let mut c = TestClient::open(cfg.clone(), Arc::clone(&mapi));
        c.call(
            "user.login",
            vec![vmap!("pid" => "pid_newday_rw", "serverID" => "game2900161")],
            day_d - 28_800,
        );
        c.call(
            "user.createUser",
            vec![Value::Int(1), Value::String("NewDayHero".into())],
            day_d - 28_800,
        );
        c.call("user.userLogin", vec![], day_d - 28_800);

        // Register in Arena and capture a worldMine city 8h before Day D+1 so it expires at rollover.
        c.call(
            "arena.challenge",
            vec![Value::Int(15), Value::Int(15)],
            day_d - 28_700,
        );
        let (arena_d, _) = c.call("arena.enterArena", vec![], day_d - 28_650);
        let expected_rank = arena_d
            .get_field("position")
            .and_then(Value::as_i64)
            .expect("arena rank");
        c.call(
            "worldMine.attack",
            vec![
                Value::Int(1001),
                Value::Int(3),
                Value::Int(0),
                Value::Int(0),
            ],
            day_d - 28_600,
        );

        // First RPC on Day D+1 triggers UTC+7 rollover -> pushes `re.reward.new` immediately!
        let (_, envs_d1) = c.call("user.getUser", vec![], day_d1);
        assert!(
            envs_d1
                .iter()
                .any(|e| e.callback_name.as_deref() == Some("re.reward.new")),
            "UTC+7 daily rollover must push re.reward.new for immediate Lĩnh Thưởng red dot"
        );

        let (rlist, _) = c.call(
            "reward.getRewardList",
            vec![Value::Int(0), Value::Int(100)],
            day_d1 + 5,
        );
        let bundles = match rlist {
            Value::Array { dense, .. } => dense,
            _ => panic!("expected dense reward list"),
        };
        let arena_b = bundles
            .iter()
            .find(|b| b.get_field("source").and_then(Value::as_i64) == Some(3))
            .expect("source=3 Arena daily rank reward");
        let arena_meta = match arena_b.get_field("va_reward") {
            Some(Value::Array { dense, .. }) => &dense[1],
            _ => panic!("va_reward"),
        };
        assert_eq!(
            arena_meta.get_field("pos").and_then(Value::as_i64),
            Some(expected_rank),
            "Arena daily reward va_reward[2].pos must match player's Arena rank"
        );
        assert!(
            bundles
                .iter()
                .any(|b| b.get_field("source").and_then(Value::as_i64) == Some(225)),
            "Expired worldMine capture must settle into source=225 Reward Center bundle on rollover"
        );

        // Claim all pending rewards at once -> list becomes empty!
        let rids: Vec<Value> = bundles
            .iter()
            .filter_map(|b| b.get_field("rid").and_then(Value::as_i64))
            .map(|r| Value::Int(r as i32))
            .collect();
        c.call(
            "reward.receiveByRidArr",
            vec![Value::dense_array(rids)],
            day_d1 + 10,
        );
        let (rlist_after, _) = c.call(
            "reward.getRewardList",
            vec![Value::Int(0), Value::Int(100)],
            day_d1 + 15,
        );
        assert!(matches!(rlist_after, Value::Array { ref dense, .. } if dense.is_empty()));
    }

    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn activity_recharge_rebate_wheel_and_audited_rotating_events_e2e() {
    let ts = 1_796_920_500u64;
    let (tmp_dir, cfg) = make_cfg("gserver_events_audit_e2e");
    let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));

    {
        let mut c = TestClient::open(cfg, mapi);
        c.call(
            "user.login",
            vec![vmap!("pid" => "pid_ev_audit", "serverID" => "game2900161")],
            ts,
        );
        c.call(
            "user.createUser",
            vec![Value::Int(1), Value::String("EventAuditHero".into())],
            ts,
        );
        c.call("user.userLogin", vec![], ts);

        // 1. Hoàn trả mỗi ngày -> Vòng Quay Hoàn Trả (`activityRechargeRebate.*`)
        let (reb0, _) = c.call("activityRechargeRebate.getInfo", vec![], ts);
        assert_eq!(reb0.get_field("raffle").and_then(Value::as_i64), Some(3));
        assert!(reb0
            .get_field("va_reward")
            .and_then(|v| v.get_field("1"))
            .is_some());
        for expected_left in [2i64, 1, 0] {
            let (spin, _) = c.call("activityRechargeRebate.getLotteryReward", vec![], ts + 1);
            let dense = match spin {
                Value::Array { dense, .. } => dense,
                _ => panic!("expected [slot, tier] array"),
            };
            assert_eq!(dense.len(), 2);
            let slot = dense[0].as_i64().expect("slot");
            let tier = dense[1].as_i64().expect("tier");
            assert!((1..=10).contains(&slot), "slot must be 1..=10, got {slot}");
            assert!((1..=3).contains(&tier), "tier must be 1..=3, got {tier}");
            let (reb, _) = c.call("activityRechargeRebate.getInfo", vec![], ts + 2);
            assert_eq!(
                reb.get_field("raffle").and_then(Value::as_i64),
                Some(expected_left)
            );
        }
        // 4th spin at raffle=0 must fail cleanly with no_raffle_times!
        let spin4 = c.call_full("activityRechargeRebate.getLotteryReward", vec![], ts + 3);
        assert_ne!(spin4.caller_envelopes[0].err, "ok");
        // Claiming cumulative row 7 adds +4 spins!
        c.call(
            "activityRechargeRebate.recieveReward",
            vec![Value::Int(7)],
            ts + 4,
        );
        let (reb_after_7, _) = c.call("activityRechargeRebate.getInfo", vec![], ts + 5);
        assert_eq!(
            reb_after_7.get_field("raffle").and_then(Value::as_i64),
            Some(4)
        );
        assert_eq!(
            reb_after_7.get_field("gift").and_then(Value::as_i64),
            Some(1)
        );

        // 2. activity9Years: recvTargetReward returns dense ID array (not "ok"), exchangeShop & cakeExchange persist.
        let (t9, _) = c.call("activity9Years.recvTargetReward", vec![], ts + 10);
        assert!(
            matches!(t9, Value::Array { ref dense, .. } if !dense.is_empty()),
            "activity9Years.recvTargetReward must return dense array of claimed target IDs"
        );
        c.call(
            "activity9Years.exchangeShop",
            vec![Value::Int(1), Value::Int(2)],
            ts + 11,
        );
        c.call(
            "activity9Years.cakeExchange",
            vec![Value::Int(2), Value::Int(3)],
            ts + 12,
        );
        let (info9, _) = c.call("activity9Years.getInfo", vec![], ts + 13);
        assert_eq!(
            info9
                .get_field("exchange")
                .and_then(|v| v.get_field("1"))
                .and_then(Value::as_i64),
            Some(2)
        );
        assert_eq!(
            info9
                .get_field("cake")
                .and_then(|v| v.get_field("cake_exchange_info"))
                .and_then(|v| v.get_field("2"))
                .and_then(Value::as_i64),
            Some(3)
        );

        // 3. activityFestivalCeremony stateful getInfo + claims persist.
        c.call(
            "activityFestivalCeremony.fetchScoreReward",
            vec![Value::Int(1)],
            ts + 20,
        );
        c.call(
            "activityFestivalCeremony.fetchRechargeReward",
            vec![Value::Int(2)],
            ts + 21,
        );
        let (fc_info, _) = c.call("activityFestivalCeremony.getInfo", vec![], ts + 22);
        assert_eq!(
            fc_info
                .get_field("va_score")
                .and_then(|v| v.get_field("1"))
                .and_then(Value::as_i64),
            Some(1)
        );
        assert_eq!(
            fc_info
                .get_field("va_recharge")
                .and_then(|v| v.get_field("2"))
                .and_then(Value::as_i64),
            Some(1)
        );

        // 4. activitySaveGoldExchange stateful getInfo + task/exchange persist.
        c.call(
            "activitySaveGoldExchange.getTaskReward",
            vec![Value::Int(1)],
            ts + 30,
        );
        c.call(
            "activitySaveGoldExchange.exchangeReward",
            vec![Value::Int(3), Value::Int(2), Value::Int(1)],
            ts + 31,
        );
        let (sg_info, _) = c.call("activitySaveGoldExchange.getInfo", vec![], ts + 32);
        assert_eq!(
            sg_info
                .get_field("va_data")
                .and_then(|v| v.get_field("goods"))
                .and_then(|v| v.get_field("3"))
                .and_then(Value::as_i64),
            Some(2)
        );

        // 5. activityRareTreasure.exchangeByDailyScore persists daily_score_pos + coin.
        c.call(
            "activityRareTreasure.exchangeByDailyScore",
            vec![Value::Int(1)],
            ts + 40,
        );
        let (rt_info, _) = c.call("activityRareTreasure.getInfo", vec![], ts + 41);
        assert_eq!(
            rt_info.get_field("daily_score_pos").and_then(Value::as_i64),
            Some(1)
        );
        assert_eq!(rt_info.get_field("coin").and_then(Value::as_i64), Some(1));

        // 6. activityAnniversary6Shop buy + getInfo persist.
        c.call(
            "activityAnniversary6Shop.buy",
            vec![Value::Int(5), Value::Int(2)],
            ts + 50,
        );
        let (s6_info, _) = c.call("activityAnniversary6Shop.getInfo", vec![], ts + 51);
        assert_eq!(
            s6_info
                .get_field("buyInfo")
                .and_then(|v| v.get_field("5"))
                .and_then(Value::as_i64),
            Some(2)
        );
    }

    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn mine_gold_zone_capture_cost_zone_cap_extend_report_and_authentic_chest_persist() {
    let base_ts = 1_797_100_000u64;
    let (tmp_dir, cfg) = make_cfg("gserver_mine_gold_zone_e2e");
    let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
    let uid: u64;
    let user_pid: String;

    // Session 1: Create guild + capture Khu Mỏ Thường (1001,1) & Khu Mỏ NB Mỏ Xích Tinh (2001,1),
    // verify 50 NB capture cost, per-zone 1-pit cap, quickSearch by mineTid, extend cost & limit=2,
    // canonical & legacy-row Chiến Báo reports, and guild name/icon on pit DTOs.
    {
        let mut c = TestClient::open(cfg.clone(), Arc::clone(&mapi));
        c.call(
            "user.login",
            vec![vmap!(
                "pid" => "4119301292a5f722",
                "serverID" => "game2900161"
            )],
            base_ts,
        );
        c.call(
            "user.createUser",
            vec![Value::Int(1), Value::String("XichTHero".into())],
            base_ts,
        );
        c.call("user.userLogin", vec![], base_ts);
        uid = c.s.logged_in_uid.expect("uid");
        let (u0, _) = c.call("user.getUser", vec![], base_ts);
        user_pid = u0
            .get_field("pid")
            .and_then(Value::as_str)
            .expect("string pid")
            .to_owned();

        // Ensure ample Gold & Execution + real guild membership for guild name/icon assertions.
        c.world
            .inner
            .lock()
            .store
            .mutate_player(uid, base_ts, |p| {
                p.level = 80;
                p.grant_currency(gserver_player::CurrencyType::Gold, 5_000, base_ts);
                p.grant_currency(gserver_player::CurrencyType::Execution, 200, base_ts);
                Ok(())
            })
            .expect("seed player");
        let (cg_ret, _) = c.call(
            "guild.createGuild",
            vec![Value::String("XichT".into()), Value::Int(1), Value::Int(3)],
            base_ts + 1,
        );
        assert_eq!(
            cg_ret.get_field("ret").and_then(Value::as_str),
            Some("ok"),
            "createGuild: {cg_ret:?}"
        );

        let gold_of = |c: &TestClient| {
            c.world
                .inner
                .lock()
                .store
                .get_player(uid)
                .expect("p")
                .currencies
                .get_val(gserver_player::CurrencyType::Gold)
        };
        let exec_of = |c: &TestClient| {
            c.world
                .inner
                .lock()
                .store
                .get_player(uid)
                .expect("p")
                .currencies
                .get_val(gserver_player::CurrencyType::Execution)
        };

        let gold_before_normal = gold_of(&c);
        let exec_before_normal = exec_of(&c);

        // 1. Capture Khu Mỏ Thường (1001, 1 -> Mỏ Thủy Tinh, free Gold + 5 Execution).
        let (atk1, envs1) = c.call(
            "mine.attack",
            vec![Value::Int(1001), Value::Int(1), Value::Int(0)],
            base_ts + 2,
        );
        assert_eq!(atk1.get_field("ret").and_then(Value::as_str), Some("ok"));
        assert_eq!(
            gold_of(&c),
            gold_before_normal,
            "Khu Mỏ Thường capture must cost 0 Gold"
        );
        assert_eq!(
            exec_of(&c),
            exec_before_normal - 5,
            "Khu Mỏ Thường capture must cost 5 Execution"
        );
        let push1 = envs1
            .iter()
            .find(|e| e.callback_name.as_deref() == Some("re.mine.refreshMine"))
            .expect("re.mine.refreshMine push for 1001_1");
        assert_eq!(
            push1.ret.get_field("guild").and_then(Value::as_str),
            Some("XichT"),
            "pit DTO must populate real guild name"
        );
        assert!(
            push1
                .ret
                .get_field("guild_icon")
                .and_then(Value::as_i64)
                .unwrap_or(0)
                > 0,
            "pit DTO must populate real guild icon"
        );

        // 2. Per-zone 1-pit cap: 2nd capture in Khu Mỏ Thường (1001, 2) must return capture_limit!
        let (atk1_dup, _) = c.call(
            "mine.attack",
            vec![Value::Int(1001), Value::Int(2), Value::Int(0)],
            base_ts + 3,
        );
        assert_eq!(
            atk1_dup.get_field("ret").and_then(Value::as_str),
            Some("capture_limit"),
            "2nd pit in Khu Mỏ Thường must be rejected by per-zone cap"
        );

        // 3. Capture Khu Mỏ NB Mỏ Xích Tinh (2001, 1 -> tid 11, 50 Gold + 5 Execution).
        let gold_before_nb = gold_of(&c);
        let exec_before_nb = exec_of(&c);
        let (atk2, envs2) = c.call(
            "mine.attack",
            vec![Value::Int(2001), Value::Int(1), Value::Int(0)],
            base_ts + 4,
        );
        assert_eq!(atk2.get_field("ret").and_then(Value::as_str), Some("ok"));
        assert_eq!(
            gold_of(&c),
            gold_before_nb - 50,
            "Khu Mỏ NB capture must deduct authentic 50 Gold"
        );
        assert_eq!(
            exec_of(&c),
            exec_before_nb - 5,
            "Khu Mỏ NB capture must deduct authentic 5 Execution"
        );
        let push2 = envs2
            .iter()
            .find(|e| e.callback_name.as_deref() == Some("re.mine.refreshMine"))
            .expect("re.mine.refreshMine push for 2001_1");
        assert_eq!(
            push2.ret.get_field("uid").and_then(Value::as_i64),
            Some(uid as i64)
        );
        assert_eq!(
            push2.ret.get_field("pid").and_then(Value::as_str),
            Some(user_pid.as_str())
        );
        assert_eq!(
            push2.ret.get_field("page").and_then(Value::as_i64),
            Some(2001)
        );
        assert_eq!(
            push2.ret.get_field("position").and_then(Value::as_i64),
            Some(1)
        );

        // 4. Per-zone 1-pit cap in Khu Mỏ NB: 2nd pit (2001, 2) must return capture_limit!
        let (atk2_dup, _) = c.call(
            "mine.attack",
            vec![Value::Int(2001), Value::Int(2), Value::Int(0)],
            base_ts + 5,
        );
        assert_eq!(
            atk2_dup.get_field("ret").and_then(Value::as_str),
            Some("capture_limit")
        );

        // 5. mine.quickSearch respects mineTid (2001_1 is occupied -> searching tid=11 returns 2002!).
        let (qs_nb, _) = c.call(
            "mine.quickSearch",
            vec![Value::Int(2), Value::Int(11)],
            base_ts + 6,
        );
        assert!(
            qs_nb
                .get_field("pageInfo")
                .and_then(|v| v.get_field("2002"))
                .is_some(),
            "quickSearch(field=2, mineTid=11) must skip occupied 2001_1 and return page 2002: {qs_nb:?}"
        );

        // 6. mine.extend costs authentic 10 Gold + 5 Exec (1st), 20 Gold + 5 Exec (2nd), rejects 3rd.
        let g_ext0 = gold_of(&c);
        let e_ext0 = exec_of(&c);
        let (ext1, _) = c.call(
            "mine.extend",
            vec![Value::Int(2001), Value::Int(1)],
            base_ts + 7,
        );
        assert_eq!(ext1.get_field("ret").and_then(Value::as_str), Some("ok"));
        assert_eq!(gold_of(&c), g_ext0 - 10);
        assert_eq!(exec_of(&c), e_ext0 - 5);

        let (ext2, _) = c.call(
            "mine.extend",
            vec![Value::Int(2001), Value::Int(1)],
            base_ts + 8,
        );
        assert_eq!(ext2.get_field("ret").and_then(Value::as_str), Some("ok"));
        assert_eq!(gold_of(&c), g_ext0 - 30);
        assert_eq!(exec_of(&c), e_ext0 - 10);

        let (ext3, _) = c.call(
            "mine.extend",
            vec![Value::Int(2001), Value::Int(1)],
            base_ts + 9,
        );
        assert_eq!(
            ext3.get_field("ret").and_then(Value::as_str),
            Some("extend_limit")
        );

        // 7. Inject a legacy-format report row alongside new reports; getAllReport must return
        // valid attack_time, attack_utid, defend_utid, attack_uname, defend_uname for ALL rows.
        c.world
            .inner
            .lock()
            .store
            .mutate_player(uid, base_ts + 10, |p| {
                let mut st = p
                    .va_config
                    .get("mine_state")
                    .and_then(gserver_player::JsonValue::as_object)
                    .cloned()
                    .unwrap_or_default();
                let mut reps = st
                    .get("reports")
                    .and_then(gserver_player::JsonValue::as_array)
                    .map(<[gserver_player::JsonValue]>::to_vec)
                    .unwrap_or_default();
                reps.push(gserver_player::JsonValue::Object(
                    std::collections::BTreeMap::from([
                        ("id".into(), gserver_player::JsonValue::from(99u64)),
                        ("page".into(), gserver_player::JsonValue::from(2001u32)),
                        ("position".into(), gserver_player::JsonValue::from(1u32)),
                        ("uname".into(), gserver_player::JsonValue::from("LegacyDef")),
                        ("a_server_id".into(), gserver_player::JsonValue::from(1u32)),
                        ("result".into(), gserver_player::JsonValue::from(1u32)),
                        ("time".into(), gserver_player::JsonValue::from(base_ts)),
                    ]),
                ));
                st.insert("reports".into(), gserver_player::JsonValue::Array(reps));
                p.va_config
                    .insert("mine_state".into(), gserver_player::JsonValue::Object(st));
                Ok(())
            })
            .expect("inject legacy report");
        let (reports, _) = c.call("mine.getAllReport", vec![], base_ts + 11);
        let rep_rows = match reports {
            Value::Array { ref dense, .. } => dense,
            other => panic!("expected dense report list, got {other:?}"),
        };
        assert!(rep_rows.len() >= 3, "expected 2 new + 1 legacy report");
        for row in rep_rows {
            assert!(
                row.get_field("attack_time")
                    .and_then(Value::as_i64)
                    .unwrap_or(0)
                    > 0
            );
            assert!(
                row.get_field("attack_utid")
                    .and_then(Value::as_i64)
                    .unwrap_or(0)
                    >= 1
            );
            assert!(
                row.get_field("defend_utid")
                    .and_then(Value::as_i64)
                    .unwrap_or(0)
                    >= 1
            );
            assert!(row
                .get_field("attack_uname")
                .and_then(Value::as_str)
                .is_some_and(|s| !s.is_empty()));
            assert!(row
                .get_field("defend_uname")
                .and_then(Value::as_str)
                .is_some_and(|s| !s.is_empty()));
        }
    }

    // Session 2: Cold SQLite restart — verify BOTH captures + extend_num=2 persist before 8h,
    // then at >8h verify 1001_1 auto-settles with authentic box 34006 (Mỏ Thủy Tinh) while
    // extended 2001_1 (Mỏ Xích Tinh) stays active and endCapture delivers authentic box 34008!
    {
        let mut c = TestClient::open(cfg.clone(), Arc::clone(&mapi));
        let restart_ts = base_ts + 100;
        c.call(
            "user.login",
            vec![vmap!(
                "pid" => "4119301292a5f722",
                "serverID" => "game2900161"
            )],
            restart_ts,
        );
        c.call("user.userLogin", vec![], restart_ts);

        let (self_info, _) = c.call("mine.getSelfInfo", vec![], restart_ts);
        let self_slots = match self_info.get_field("selfInfo") {
            Some(Value::Array { dense, .. }) => dense,
            other => panic!("expected dense selfInfo, got {other:?}"),
        };
        assert_eq!(
            self_slots.len(),
            2,
            "both Khu Mỏ Thường (1001_1) and Khu Mỏ NB (2001_1) must persist across restart"
        );
        let nb_slot = self_slots
            .iter()
            .find(|s| s.get_field("page").and_then(Value::as_i64) == Some(2001))
            .expect("2001_1 slot");
        assert_eq!(
            nb_slot.get_field("extend_num").and_then(Value::as_i64),
            Some(2)
        );
        assert_eq!(
            nb_slot.get_field("guild").and_then(Value::as_str),
            Some("XichT")
        );

        let later_ts = base_ts + 28_900; // > 8h: 1001_1 expires & auto-settles; 2001_1 (24h cap) stays active
        let (end_ret, _) = c.call(
            "mine.endCapture",
            vec![Value::Int(2001), Value::Int(1)],
            later_ts,
        );
        assert_eq!(end_ret.get_field("ret").and_then(Value::as_str), Some("ok"));

        // Verify Reward Center (source=40) contains BOTH:
        // - 34006 (Rương Mỏ Thủy Tinh from 1001_1 auto-settlement)
        // - 34008 (Rương Mỏ Xích Tinh from 2001_1 endCapture after 8h)
        let (rc_list, _) = c.call(
            "reward.getRewardList",
            vec![Value::Int(0), Value::Int(100)],
            later_ts + 2,
        );
        let bundles = match rc_list {
            Value::Array { dense, .. } => dense,
            other => panic!("expected dense reward list, got {other:?}"),
        };
        let has_mine_box = |want_tid: i64| -> bool {
            bundles.iter().any(|b| {
                b.get_field("source").and_then(Value::as_i64) == Some(40)
                    && match b.get_field("va_reward") {
                        Some(Value::Array { dense: va, .. }) => match va.first() {
                            Some(Value::Array { dense: items, .. }) => {
                                items.iter().any(|t| match t {
                                    Value::Array { dense, .. } => {
                                        dense.first().and_then(Value::as_i64) == Some(4)
                                            && dense.get(1).and_then(Value::as_i64)
                                                == Some(want_tid)
                                            && dense.get(2).and_then(Value::as_i64) == Some(1)
                                    }
                                    _ => false,
                                })
                            }
                            _ => false,
                        },
                        _ => false,
                    }
            })
        };
        assert!(
            has_mine_box(34_006),
            "8h settlement of Mỏ Thủy Tinh (1001_1) must award authentic box [4, 34006, 1]: {bundles:?}"
        );
        assert!(
            has_mine_box(34_008),
            "8h settlement of Mỏ Xích Tinh (2001_1) must award authentic box [4, 34008, 1]: {bundles:?}"
        );
    }

    let _ = std::fs::remove_dir_all(&tmp_dir);
}
