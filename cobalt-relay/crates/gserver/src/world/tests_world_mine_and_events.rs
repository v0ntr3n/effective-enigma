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
