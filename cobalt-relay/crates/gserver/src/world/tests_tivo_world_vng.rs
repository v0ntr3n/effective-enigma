//! End-to-End Regression Suite for `#226` Official VNG Tỉ Võ & Thế Giới Snapshot + Playable Modes.

use super::*;
use gserver_events::tivo_world_snapshot::TivoWorldSnapshot;
use gserver_http::ServerConfig as HttpMapiConfig;
use std::path::PathBuf;
use std::sync::atomic::{AtomicU64, Ordering as AtomicOrdering};

static TIVO_TEST_SEQ: AtomicU64 = AtomicU64::new(1);

struct TivoClient {
    world: Arc<ServerWorld>,
    s: ConnectionSession,
    seq: u32,
}

impl TivoClient {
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

    fn ok(&mut self, method: &str, args: Vec<Value>, ts: u64) -> Value {
        let (err, ret, _) = self.call_raw(method, args, ts);
        assert_eq!(err, "ok", "{method} expected ok, got err={err} ret={ret:?}");
        ret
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
        let b4 = self.ok("user.getUserBeforLogin", vec![], ts + 2);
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

fn temp_tivo_dir(tag: &str) -> PathBuf {
    let n = TIVO_TEST_SEQ.fetch_add(1, AtomicOrdering::Relaxed);
    let p = std::env::temp_dir().join(format!("gserver_tivo_{tag}_{}_{n}", std::process::id()));
    let _ = std::fs::remove_dir_all(&p);
    std::fs::create_dir_all(&p).expect("mkdir");
    p
}

fn tivo_cfg(data_dir: PathBuf) -> DaemonConfig {
    DaemonConfig {
        data_dir,
        verify_tickets: false,
        bxh_snapshot_path: None,
        ..DaemonConfig::default()
    }
}

#[test]
fn official_vng_tivo_world_snapshot_sanitized_and_rebased() {
    let raw = gserver_data::decode_official_tivo_world_json();
    assert!(!raw.contains("Kaiaoaoa"), "PII Kaiaoaoa must be stripped");
    assert!(
        !raw.contains("61.28.240.52"),
        "official host IP must be stripped"
    );
    // #231 regression: zero newer VNG fashion=125 on player entries, zero godanimal color_gold/nirvana_gold
    // origin_quality crash keys, and zero ornate non-UTM Unicode symbols.
    assert!(
        !raw.contains("\"dress_id\":125"),
        "unknown fashion_id 125 must be clamped for local fashion.db (1..124)"
    );
    // #236 regression: contest.getPromotionInfo JD (slot 2, originally dress_id=125) must clamp
    // to a valid non-zero fashion ID (1..=124), never 0 (which Lua treats as truthy and passes
    // to fashionReader:getRowById(0)).
    let cp = TivoWorldSnapshot::global()
        .rpc_rebased("contest.getPromotionInfo", 1_800_000_000)
        .expect("contest.getPromotionInfo");
    let jd_dress = cp
        .get("playerLists")
        .and_then(|v| v.get("4"))
        .and_then(|v| v.get("playerLists"))
        .and_then(|v| v.get("2"))
        .and_then(|v| v.get("dress_id"))
        .and_then(|v| v.as_u64())
        .unwrap_or(0);
    assert!(
        (1..=124).contains(&jd_dress),
        "JD dress_id must be valid non-zero fashion ID in 1..=124, got {jd_dress}"
    );
    for glyph in ['꧁', '꧂', '༒', '亗', '✨', '•'] {
        assert!(
            !raw.contains(glyph),
            "ornate non-UTM symbol {glyph:?} must be stripped from display names"
        );
    }

    let snap = TivoWorldSnapshot::global();
    // #231 regression: Alley's godanimal entries must have color_gold/nirvana_gold keys stripped
    // so Lua BaseCompanionAnimalItem:initData never hits origin_quality == nil, and bingshu <= 23.
    let alley = snap
        .get_world_formation(Some(2900507), None, Some(321941))
        .expect("Alley formation");
    if let Some(Value::Object(ga_obj)) = alley.get_field("godanimal") {
        assert!(!ga_obj.dynamic_members.is_empty());
        for (_, item) in &ga_obj.dynamic_members {
            if let Some(vt) = item.get_field("va_item_text") {
                assert!(
                    vt.get_field("color_gold_route").is_none()
                        && vt.get_field("nirvana_gold_route").is_none()
                        && vt.get_field("color_gold_rank").is_none()
                        && vt.get_field("nirvana_gold_rank").is_none(),
                    "godanimal va_item_text must strip color/nirvana gold keys: {vt:?}"
                );
            }
        }
    }
    if let Some(Value::Object(bs_obj)) = alley.get_field("bingshu") {
        for (_, item) in &bs_obj.dynamic_members {
            let tid = item.get_field("tid").and_then(Value::as_i64).unwrap_or(0);
            assert!(
                tid <= 23,
                "bingshu tid {tid} exceeds local bingShu.db max 23"
            );
        }
    }
    assert!(snap.rpc_count() >= 90, "expected >= 90 captured VNG RPCs");
    assert_eq!(
        snap.formation_count(),
        15,
        "expected 15 real VNG formations"
    );
    assert_eq!(
        snap.world_rank_rows().len(),
        50,
        "expected Top 50 world rows"
    );

    // Timestamp rebasing 1 year in the future keeps worldarena & countryWar live/active!
    let future_ts = snap.base_ts + 365 * 86_400;
    let wa = snap
        .rpc_rebased("worldarena.getWorldArenaState", future_ts)
        .expect("worldarena state");
    let atk_bgn = wa
        .get("attack_bgn_time")
        .and_then(|v| v.as_u64())
        .unwrap_or(0);
    let atk_end = wa
        .get("attack_end_time")
        .and_then(|v| v.as_u64())
        .unwrap_or(0);
    assert!(
        atk_bgn <= future_ts && future_ts < atk_end,
        "rebased worldarena attack window [{atk_bgn}, {atk_end}) must contain future_ts={future_ts}"
    );
    let cw = snap
        .rpc_rebased("countryWar.getInfo", future_ts)
        .expect("countryWar info");
    let cw_start = cw.get("start_time").and_then(|v| v.as_u64()).unwrap_or(0);
    let cw_end = cw.get("end_time").and_then(|v| v.as_u64()).unwrap_or(0);
    assert!(
        cw_start <= future_ts && future_ts < cw_end,
        "rebased countryWar window [{cw_start}, {cw_end}) must contain future_ts={future_ts}"
    );
}

#[test]
fn tivo_and_world_vng_playable_modes_and_cold_restart_e2e() {
    let data_dir = temp_tivo_dir("playable_e2e");
    let pid = "tivo_vng_e2e_pid";
    let ts: u64 = 1_800_000_000;
    let uid;

    {
        let cfg = tivo_cfg(data_dir.clone());
        let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
        let mut c = TivoClient::open(cfg, mapi);
        uid = c.login_new(pid, "TivoTester", ts);
        c.ok(
            "chat.sendWorld",
            vec![Value::Int(1), Value::String("/gold 500000".into())],
            ts + 5,
        );
        c.ok(
            "chat.sendWorld",
            vec![Value::Int(1), Value::String("/copper 5000000".into())],
            ts + 6,
        );

        // 1. Cross-server BXH Top 50 + real cross-server formations (Alley Lv.230 133.7B LC)
        let wf = c.ok(
            "top.getWorldFightForceRank",
            vec![Value::Int(0), Value::Int(50)],
            ts + 10,
        );
        let top1 = wf
            .get_field("rank")
            .and_then(|r| r.get_field("1"))
            .expect("rank 1");
        assert_eq!(
            top1.get_field("uname").and_then(Value::as_str),
            Some("Alley")
        );
        assert!(wf.get_field("self").is_some());

        let form1 = c.ok(
            "top.getWorldFormation",
            vec![
                Value::Int(2_900_507),
                Value::Int(7_464_361),
                Value::Int(321_941),
            ],
            ts + 11,
        );
        assert!(form1.get_field("position").is_some());
        let form2 = c.ok(
            "formation.getOtherServerPositionInfo",
            vec![Value::Int(2_900_507), Value::Int(7_464_361)],
            ts + 12,
        );
        assert!(form2.get_field("position").is_some());

        // 2. seperateTeam.getServerInfo(1..=3)
        for z in 1..=3 {
            let st = c.ok(
                "seperateTeam.getServerInfo",
                vec![Value::Int(z)],
                ts + 12 + z as u64,
            );
            assert!(st.get_field("myInfo").is_some() && st.get_field("info").is_some());
        }

        // 3. Tỉ Võ modes: worldarena, contest, lordwar, worldRank, survival, worldperson,
        //    twinsBattle, worldTrinity, worldteam, worldChampion
        let wa_s = c.ok("worldarena.getWorldArenaState", vec![], ts + 20);
        assert_eq!(
            wa_s.get_field("stage").and_then(Value::as_str),
            Some("attack")
        );
        let wa_atk = c.ok(
            "worldarena.attack",
            vec![Value::Int(1), Value::Int(321_941)],
            ts + 21,
        );
        assert!(wa_atk.get_field("fightStr").is_some());
        c.ok("worldarena.buyAtkNum", vec![Value::Int(1)], ts + 22);
        c.ok("worldarena.fetchReward", vec![Value::Int(1)], ts + 23);
        assert!(c
            .err("worldarena.fetchReward", vec![Value::Int(1)], ts + 24)
            .contains("already_claimed"));
        assert!(c
            .ok(
                "worldarena.getFormation",
                vec![Value::Int(2_900_507), Value::Int(7_464_361)],
                ts + 25
            )
            .get_field("position")
            .is_some());

        let ct_prom = c.ok("contest.getPromotionInfo", vec![], ts + 30);
        assert!(ct_prom.get_field("playerLists").is_some());
        c.ok("contest.signUp", vec![], ts + 31);
        let ct_btl = c.ok("contest.challenge", vec![Value::Int(1)], ts + 32);
        assert!(ct_btl.get_field("fightStr").is_some());
        c.ok("contest.support", vec![Value::Int(1)], ts + 33);
        c.ok("contest.worship", vec![], ts + 34);
        assert!(c
            .err("contest.worship", vec![], ts + 35)
            .contains("already_claimed"));

        let lw = c.ok("lordwar.getLordInfo", vec![], ts + 40);
        assert_eq!(lw.get_field("ret").and_then(Value::as_str), Some("ok"));
        c.ok("lordwar.register", vec![], ts + 41);
        c.ok("lordwar.support", vec![Value::Int(1)], ts + 42);
        c.ok("lordwar.worship", vec![], ts + 43);

        let wr_m = c.ok("worldRank.match", vec![], ts + 50);
        assert!(wr_m.get_field("fightStr").is_some());
        assert!(wr_m.get_field("score").and_then(Value::as_i64).unwrap_or(0) > 0);
        c.ok("worldRank.recvTaskReward", vec![Value::Int(1)], ts + 51);
        assert!(c
            .err("worldRank.recvTaskReward", vec![Value::Int(1)], ts + 52)
            .contains("already_claimed"));
        c.ok("worldRank.recvDailyReward", vec![], ts + 53);

        let sv = c.ok("survival.getInfo", vec![], ts + 60);
        assert!(sv.get_field("user").is_some() && sv.get_field("map").is_some());
        assert!(c
            .ok("survival.challenge", vec![], ts + 61)
            .get_field("fightStr")
            .is_some());
        c.ok("survival.fetchReward", vec![Value::Int(1)], ts + 62);

        let wp = c.ok("worldperson.getInfo", vec![], ts + 70);
        assert!(wp.get_field("enemies").is_some());
        // #231 regression: worldperson.refreshEnemies MUST return a bare enemy array [enemy0..2],
        // never the outer getInfo object containing numeric fields.
        let wp_ref = c.ok("worldperson.refreshEnemies", vec![], ts + 70);
        match &wp_ref {
            Value::Array { dense, assoc } => {
                assert!(
                    assoc.is_empty() && dense.len() == 3,
                    "worldperson.refreshEnemies must return 3 enemies in dense array, got dense={} assoc={}",
                    dense.len(),
                    assoc.len()
                );
                for enemy in dense {
                    assert!(
                        enemy.get_field("defeat").is_some(),
                        "each refreshed enemy must be an object with defeat field: {enemy:?}"
                    );
                }
            }
            other => panic!("worldperson.refreshEnemies must return Value::Array, got {other:?}"),
        }
        let wp_atk = c.ok("worldperson.attack", vec![Value::Int(1)], ts + 71);
        assert!(wp_atk.get_field("fightStr").is_some());
        assert!(matches!(wp_atk.get_field("win"), Some(Value::Bool(_))));
        c.ok("worldperson.fetchWinReward", vec![Value::Int(1)], ts + 72);

        assert!(c
            .ok("twinsBattle.getBaseInfo", vec![], ts + 80)
            .get_field("tasks")
            .is_some());
        c.ok("twinsBattle.autoInviteRobot", vec![], ts + 81);
        assert!(c
            .ok("twinsBattle.attack", vec![], ts + 82)
            .get_field("fightStr")
            .is_some());
        c.ok(
            "twinsBattle.fetchTaskReward",
            vec![Value::Int(2001)],
            ts + 83,
        );

        let wt_b = c.ok("worldTrinity.getBaseInfo", vec![], ts + 90);
        assert_eq!(wt_b.get_field("ret").and_then(Value::as_str), Some("ok"));
        assert!(c
            .ok("worldTrinity.getPromotionInfo", vec![], ts + 91)
            .get_field("playerLists")
            .is_some());
        c.ok("worldTrinity.autoInviteRobot", vec![], ts + 92);
        assert!(c
            .ok("worldTrinity.matchEnemy", vec![], ts + 93)
            .get_field("fightStr")
            .is_some());

        let wtm = c.ok("worldteam.getWorldTeamInfo", vec![], ts + 100);
        assert_eq!(
            wtm.get_field("uname").and_then(Value::as_str),
            Some("TivoTester")
        );
        assert!(c
            .ok("worldteam.attack", vec![], ts + 101)
            .get_field("fightStr")
            .is_some());

        let wc_p = c.ok(
            "worldChampion.getPromotionInfo",
            vec![Value::Int(1)],
            ts + 105,
        );
        assert!(wc_p.get_field("playerLists").is_some());
        let wc_t = c.ok("worldChampion.getTempleInfo", vec![], ts + 106);
        assert!(wc_t.get_field("1").is_some());
        let wc_info = c.ok("worldChampion.getInfo", vec![], ts + 107);
        assert_eq!(wc_info.get_field("ret").and_then(Value::as_str), Some("ok"));
        assert!(
            wc_info
                .get_field("begin_time")
                .and_then(Value::as_i64)
                .unwrap_or(0)
                > 0
        );
        assert_eq!(
            wc_info.get_field("can_challenge").and_then(Value::as_i64),
            Some(1)
        );
        let wc_p1 = c.ok(
            "worldChampion.getPageInfo",
            vec![Value::Int(1), Value::Int(1)],
            ts + 107,
        );
        for pos in 1..=8 {
            let entry = wc_p1
                .get_field(&pos.to_string())
                .expect("worldChampion page 1 pedestal");
            assert_eq!(entry.get_field("npc_id").and_then(Value::as_i64), Some(0));
            let va = entry.get_field("va_info").expect("pedestal va_info");
            assert!(va.get_field("name").and_then(Value::as_str).is_some());
            let dr = va
                .get_field("dress_id")
                .and_then(Value::as_i64)
                .unwrap_or(0);
            assert!((1..=124).contains(&dr), "invalid dress_id {dr}");
        }
        assert!(c
            .ok(
                "worldChampion.getBattleDataOfUser",
                vec![Value::Int(2_900_507), Value::Int(7_464_361)],
                ts + 107,
            )
            .get_field("position")
            .is_some());
        assert!(c
            .ok("worldChampion.updateFightInfo", vec![], ts + 108)
            .get_field("fight_force")
            .is_some());
        let wc_atk = c.ok(
            "worldChampion.challenge",
            vec![
                Value::Int(1),
                Value::Int(2),
                Value::Int(2_900_507),
                Value::Int(7_464_361),
                Value::Int(0),
            ],
            ts + 108,
        );
        assert_eq!(wc_atk.get_field("ret").and_then(Value::as_str), Some("ok"));
        assert!(wc_atk.get_field("battleRecord").is_some());
        c.ok("worldChampion.getAuditionRecord", vec![], ts + 108);
        c.ok(
            "worldChampion.support",
            vec![Value::Int(1), Value::Int(3)],
            ts + 109,
        );

        // 4. Thế Giới modes: guildarmy, huntDeer, guildWar, clanRobGrain, crossServerRobGrain,
        //    crossClanBattle, countryWar
        assert!(c
            .ok("guildarmy.getInfo", vec![Value::empty_array()], ts + 110)
            .get_field("user")
            .is_some());
        assert!(matches!(
            c.ok("guildarmy.getArmyList", vec![], ts + 111),
            Value::Object(ref obj) if obj.dynamic_members.len() >= 6
        ));
        // #264/#265 regression: guildarmy.getArmyInfo for Hịh-Dạo (3450727, 2900223) AND a non-top-6
        // map enemy (4897753, 2900330) must both return valid fight_force, level, vip, and va_formation.allHeros
        for (ep, es) in [(3_450_727, 2_900_223), (4_897_753, 2_900_330)] {
            let ai = c.ok(
                "guildarmy.getArmyInfo",
                vec![Value::Int(ep), Value::Int(es)],
                ts + 111,
            );
            assert!(ai.get_field("fight_force").is_some());
            assert!(ai.get_field("level").is_some());
            assert!(ai
                .get_field("va_formation")
                .and_then(|v| v.get_field("allHeros"))
                .is_some());
        }
        // guildarmy.attack returns client-simulated battleInfo (arrTeam1, arrTeam2) + userInfo
        let ga_atk = c.ok(
            "guildarmy.attack",
            vec![Value::Int(3_450_727), Value::Int(2_900_223)],
            ts + 112,
        );
        assert!(ga_atk
            .get_field("battleInfo")
            .and_then(|b| b.get_field("arrTeam1"))
            .is_some());
        assert!(ga_atk
            .get_field("battleInfo")
            .and_then(|b| b.get_field("arrTeam2"))
            .is_some());
        assert!(ga_atk.get_field("userInfo").is_some());
        // guildarmy.pass win settles battle_result=1 & +10 score; empty report settles battle_result=0
        assert_eq!(
            c.ok(
                "guildarmy.pass",
                vec![
                    Value::Int(3_450_727),
                    Value::Int(2_900_223),
                    Value::String(String::new()),
                ],
                ts + 112,
            )
            .get_field("battle_result")
            .and_then(Value::as_i64),
            Some(0)
        );
        assert_eq!(
            c.ok(
                "guildarmy.pass",
                vec![
                    Value::Int(3_450_727),
                    Value::Int(2_900_223),
                    Value::String("win_report".into()),
                ],
                ts + 112,
            )
            .get_field("battle_result")
            .and_then(Value::as_i64),
            Some(1)
        );
        // guildarmy.stopWar returns replacement entry with exact Lua typo `formation_date`
        let sw = c.ok(
            "guildarmy.stopWar",
            vec![Value::Int(676_210), Value::Int(2_900_056)],
            ts + 113,
        );
        assert!(sw
            .get_field("formation_date")
            .and_then(|f| f.get_field("va_formation"))
            .is_some());
        // guildarmy.sweep returns battle_result=1 + fightForce=[my_fc, enemy_fc]
        let gs = c.ok(
            "guildarmy.sweep",
            vec![Value::Int(5_146_336), Value::Int(2_900_332)],
            ts + 113,
        );
        assert_eq!(
            gs.get_field("battle_result").and_then(Value::as_i64),
            Some(1)
        );
        assert!(matches!(
            gs.get_field("fightForce"),
            Some(Value::Array { dense, .. }) if dense.len() == 2
        ));
        // guildarmy.sweepGroups returns nested { pid: { serverid: { battle_result: 1 } } }
        let gsg = c.ok(
            "guildarmy.sweepGroups",
            vec![Value::dense_array(vec![Value::dense_array(vec![
                Value::Int(10_870_415),
                Value::Int(2_900_900),
            ])])],
            ts + 114,
        );
        assert_eq!(
            gsg.get_field("10870415")
                .and_then(|m| m.get_field("2900900"))
                .and_then(|r| r.get_field("battle_result"))
                .and_then(Value::as_i64),
            Some(1)
        );
        // guildarmy.receiveScoreReward claims list [1] once and rejects duplicate
        c.ok(
            "guildarmy.receiveScoreReward",
            vec![Value::dense_array(vec![Value::Int(1)])],
            ts + 115,
        );
        assert!(c
            .err(
                "guildarmy.receiveScoreReward",
                vec![Value::dense_array(vec![Value::Int(1)])],
                ts + 116,
            )
            .contains("already_claimed"));

        assert!(c
            .ok("huntDeer.getInfo", vec![], ts + 120)
            .get_field("team_id")
            .is_some());
        assert!(c
            .ok("huntDeer.getTop", vec![], ts + 121)
            .get_field("user_top")
            .is_some());
        c.ok("huntDeer.enterCity", vec![Value::Int(1)], ts + 122);
        assert!(c
            .ok("huntDeer.attack", vec![Value::Int(1)], ts + 123)
            .get_field("fightStr")
            .is_some());
        assert!(c
            .ok("huntDeer.sweepEnemy", vec![Value::Int(1)], ts + 123)
            .get_field("fightStr")
            .is_some());
        c.ok("huntDeer.buyChaseNum", vec![Value::Int(1)], ts + 124);
        c.ok("huntDeer.receiveTaskReward", vec![Value::Int(1)], ts + 125);
        c.ok("huntDeer.oneKeyReceiveTaskReward", vec![], ts + 126);
        assert!(c
            .err("huntDeer.oneKeyReceiveTaskReward", vec![], ts + 127)
            .contains("already_claimed"));

        assert!(c
            .ok("guildWar.getCityList", vec![], ts + 130)
            .get_field("1")
            .is_some());
        c.ok("guildWar.signUp", vec![Value::Int(1)], ts + 131);
        c.ok("guildWar.getSignUpList", vec![Value::Int(1)], ts + 132);
        let gwl = c.ok("guildWar.getGuildSignUpList", vec![Value::Int(1)], ts + 132);
        assert!(gwl.get_field("sign").is_some() && gwl.get_field("occupy").is_some());
        assert!(c
            .ok(
                "guildWar.getCurGuildSignUpList",
                vec![Value::Int(1)],
                ts + 132
            )
            .get_field("cityInfo")
            .is_some());
        assert_eq!(
            c.ok(
                "guildWar.getBattleInfo",
                vec![Value::Int(1), Value::Int(1)],
                ts + 132
            )
            .get_field("ret")
            .and_then(Value::as_i64),
            Some(0)
        );
        assert_eq!(
            c.ok("guildWar.getRewardType", vec![Value::Int(1)], ts + 132)
                .as_i64(),
            Some(1)
        );

        assert!(c
            .ok("clanRobGrain.getMyInfo", vec![], ts + 140)
            .get_field("server_list")
            .is_some());
        c.ok("clanRobGrain.depart", vec![], ts + 141);
        assert!(c
            .ok("clanRobGrain.robGrain", vec![], ts + 142)
            .get_field("fightStr")
            .is_some());

        assert!(c
            .ok("crossServerRobGrain.getInfo", vec![], ts + 150)
            .get_field("loot_num")
            .is_some());
        c.ok("crossServerRobGrain.departSelfCart", vec![], ts + 151);
        assert!(c
            .ok("crossServerRobGrain.robSelfCart", vec![], ts + 152)
            .get_field("fightStr")
            .is_some());

        assert!(c
            .ok(
                "crossClanBattle.getMyInfo",
                vec![Value::Int(uid as i32)],
                ts + 160
            )
            .get_field("ret")
            .is_some());
        assert!(c
            .ok("crossClanBattle.getTempleInfo", vec![], ts + 161)
            .get_field("guild_info")
            .is_some());
        c.ok("crossClanBattle.bet", vec![Value::Int(1)], ts + 162);
        c.ok("crossClanBattle.worship", vec![], ts + 163);

        let cw = c.ok("countryWar.getInfo", vec![], ts + 170);
        assert!(cw.get_field("allCity").is_some() && cw.get_field("user").is_some());
        c.ok("countryWar.adjustPosition", vec![Value::Int(5)], ts + 171);
        assert!(c
            .ok("countryWar.attack", vec![Value::Int(5)], ts + 172)
            .get_field("fightStr")
            .is_some());
        c.ok(
            "countryWar.receiveTaskReward",
            vec![Value::Int(1)],
            ts + 173,
        );
        assert!(c
            .err(
                "countryWar.receiveTaskReward",
                vec![Value::Int(1)],
                ts + 174
            )
            .contains("already_claimed"));
    }

    // Cold-restart persistence check across SQLite reload
    {
        let cfg = tivo_cfg(data_dir.clone());
        let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
        let mut c = TivoClient::open(cfg, mapi);
        c.relogin(pid, uid, ts + 500);

        let wr = c.ok("worldRank.getInfo", vec![], ts + 510);
        assert!(wr.get_field("score").and_then(Value::as_i64).unwrap_or(0) > 0);
        let hd = c.ok("huntDeer.getInfo", vec![], ts + 511);
        assert_eq!(hd.get_field("attack_num").and_then(Value::as_i64), Some(2));
        assert!(matches!(
            hd.get_field("va_task"),
            Some(Value::Array { dense, .. }) if dense.len() == 12
        ));
        let cw = c.ok("countryWar.getInfo", vec![], ts + 512);
        assert_eq!(
            cw.get_field("user")
                .and_then(|u| u.get_field("city_id"))
                .and_then(Value::as_i64),
            Some(5)
        );
        let ga_cold = c.ok("guildarmy.getInfo", vec![Value::empty_array()], ts + 513);
        let ga_u = ga_cold.get_field("user").expect("guildarmy.user");
        assert_eq!(ga_u.get_field("score").and_then(Value::as_i64), Some(30));
        assert_eq!(ga_u.get_field("stop_num").and_then(Value::as_i64), Some(1));
        assert!(matches!(
            ga_u.get_field("va_score_reward"),
            Some(Value::Array { dense, .. }) if dense.len() == 1
        ));
        let wc_cold = c.ok("worldChampion.getInfo", vec![], ts + 514);
        assert_eq!(
            wc_cold.get_field("support_pos").and_then(Value::as_i64),
            Some(3)
        );
    }

    let _ = std::fs::remove_dir_all(&data_dir);
}

#[test]
fn tm_world_champion_pedestals_and_ploy_gift_raw_args_push_e2e() {
    let data_dir = std::env::temp_dir().join(format!(
        "gserver_tm_wc_ploy_{}_{}",
        std::process::id(),
        std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .unwrap_or_default()
            .as_nanos()
    ));
    let _ = std::fs::remove_dir_all(&data_dir);
    let ts: u64 = 1_796_915_000;

    let cfg = tivo_cfg(data_dir.clone());
    let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
    let mut c = TivoClient::open(cfg, mapi);
    let pid = "tm_wc_tester";
    let _uid = c.login_new(pid, "TmWcTester", ts);

    // Enter Time Machine and create isolated TM profile
    c.ok("tmUser.createUser", vec![Value::Int(102)], ts + 5);
    c.ok("tmUser.enter", vec![], ts + 6);

    // 0. #289 regression: activity_time_machine window must satisfy WorldChampionData:contestIsOpen()
    //    (start_time + 1d offset + 10d first_startTime <= now) AND active non-showcase phase (end_time - 5d > now)
    let act_conf = c.ok("activity.getActivityConf", vec![], ts + 9);
    let tm_act = act_conf
        .get_field("arrData")
        .and_then(|d| d.get_field("activity_time_machine"))
        .expect("activity_time_machine entry");
    let tm_act_start = tm_act
        .get_field("start_time")
        .and_then(Value::as_i64)
        .unwrap_or(0) as u64;
    let tm_act_end = tm_act
        .get_field("end_time")
        .and_then(Value::as_i64)
        .unwrap_or(0) as u64;
    assert!(
        tm_act_start + 11 * 86_400 <= ts + 9,
        "activity_time_machine start_time={tm_act_start} must be >= 11 days before now={} for WorldChampion contestIsOpen()",
        ts + 9
    );
    assert!(
        tm_act_end > ts + 9 + 5 * 86_400,
        "activity_time_machine end_time={tm_act_end} must stay outside 5d ShowTime window"
    );

    // 1. #284 Bug #2: tmWorldChampion.getInfo must have active non-zero begin_time (no XX:XX:XX)
    let info = c.ok("tmWorldChampion.getInfo", vec![], ts + 10);
    assert_eq!(info.get_field("ret").and_then(Value::as_str), Some("ok"));
    let begin_time = info
        .get_field("begin_time")
        .and_then(Value::as_i64)
        .unwrap_or(0);
    let end_time = info
        .get_field("end_time")
        .and_then(Value::as_i64)
        .unwrap_or(0);
    assert!(
        begin_time > 0 && begin_time <= (ts + 10) as i64 && end_time > (ts + 10) as i64,
        "expected live audition window, got begin={begin_time} end={end_time}"
    );
    assert_eq!(
        info.get_field("can_challenge").and_then(Value::as_i64),
        Some(1)
    );

    // 2. tmWorldChampion.getPageInfo(1, 1) and (1, 8) must return 8 valid pedestals with TM-safe utid/dress_id
    for page in [1i32, 8i32] {
        let pg = c.ok(
            "tmWorldChampion.getPageInfo",
            vec![Value::Int(1), Value::Int(page)],
            ts + 11,
        );
        let start = (page - 1) * 8 + 1;
        for pos in start..start + 8 {
            let entry = pg
                .get_field(&pos.to_string())
                .unwrap_or_else(|| panic!("missing tmWorldChampion pos {pos}"));
            assert_eq!(entry.get_field("npc_id").and_then(Value::as_i64), Some(0));
            let va = entry.get_field("va_info").expect("va_info");
            let utid = va.get_field("utid").and_then(Value::as_i64).unwrap_or(0);
            let dress = va
                .get_field("dress_id")
                .and_then(Value::as_i64)
                .unwrap_or(0);
            assert!(
                (1..=36).contains(&utid),
                "TM heroReader only has protagonist utids 1..=36, got {utid}"
            );
            assert!(
                (1..=110).contains(&dress),
                "TM fashionReader only has dress_id 1..=110, got {dress}"
            );
            assert!(
                va.get_field("fight_force")
                    .and_then(Value::as_i64)
                    .unwrap_or(0)
                    > 0
            );
        }
    }

    // 3. #284 Bug #1 wire-shape verification: SDKUtil.lua:555 sends payload directly as raw_args map
    let seq_cb = c.seq + 1;
    c.seq = seq_cb;
    let cb = format!("tmPay.instantBuy_{seq_cb}");
    let raw_payload = Value::map([
        ("pay_id", Value::Int(1865)),
        ("pay_price", Value::Int(249_000)),
        ("pay_type", Value::String("04".into())),
        ("buy_type", Value::Int(26)),
        ("item_id", Value::Int(1)),
        (
            "extra_data",
            Value::dense_array(vec![Value::Int(26), Value::Int(1), Value::Int(1865)]),
        ),
    ]);
    let mut req = RpcRequest::new(
        "tmPay.instantBuy",
        Vec::new(),
        c.s.session_token.clone(),
        cb.clone(),
    );
    req.raw_args = Some(raw_payload);
    let handled = c.world.handle_rpc_at(&mut c.s, &req, ts + 20);
    let main_idx = handled
        .caller_envelopes
        .iter()
        .position(|e| e.callback_name.as_deref() == Some(cb.as_str()) && e.err == "ok")
        .expect("tmPay.instantBuy ok");
    let push_idx = handled
        .caller_envelopes
        .iter()
        .position(|e| e.callback_name.as_deref() == Some("re.TMPloyGift.pushNormalPay"))
        .expect("re.TMPloyGift.pushNormalPay push emitted");
    assert!(
        push_idx > main_idx,
        "re.TMPloyGift.pushNormalPay must arrive after main reply"
    );
    let push_ret = &handled.caller_envelopes[push_idx].ret;
    assert_eq!(push_ret.get_field("id").and_then(Value::as_i64), Some(1));
    assert_eq!(
        push_ret.get_field("voucherNum").and_then(Value::as_i64),
        Some(0)
    );
    assert!(
        push_ret
            .get_field("vipExp")
            .and_then(Value::as_i64)
            .unwrap_or(0)
            > 0
    );
    let pg_info = c.ok("tmPloyGift.getInfo", vec![], ts + 21);
    assert_eq!(
        pg_info
            .get_field("buy_info")
            .and_then(|m| m.get_field("1"))
            .and_then(Value::as_i64),
        Some(1)
    );
    let _ = pid;

    let _ = std::fs::remove_dir_all(&data_dir);
}

#[test]
fn wave1_guild_point_grain_and_five_solo_tivo_modes_e2e() {
    let data_dir = std::env::temp_dir().join(format!(
        "gserver_wave1_tivo_guild_{}_{}",
        std::process::id(),
        std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .unwrap()
            .as_nanos()
    ));
    let _ = std::fs::remove_dir_all(&data_dir);
    let ts = 1_797_150_000u64;
    let pid = "4119301292a5f722";
    let uid: u64;

    {
        let cfg = tivo_cfg(data_dir.clone());
        let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
        let mut c = TivoClient::open(cfg, mapi);
        uid = c.login_new(pid, "DinhPhongVN", ts);

        // --- #308: Legacy backfill from cross_guild_coin (1800) + guild.contribute/getReward/sign + guildWar grain ---
        c.world
            .inner
            .lock()
            .store
            .mutate_player(uid, ts, |p| {
                p.currencies
                    .insert(gserver_player::CurrencyType::CrossGuildCoin, 1_800);
                p.currencies
                    .insert(gserver_player::CurrencyType::ClanContri, 0);
                p.currencies
                    .insert(gserver_player::CurrencyType::GuildPoint, 0);
                Ok(())
            })
            .expect("seed legacy cross_guild_coin");
        let u0 = c.ok("user.getUser", vec![], ts + 1);
        assert_eq!(
            u0.get_field("guild_point").and_then(Value::as_i64),
            Some(1_800),
            "legacy cross_guild_coin=1800 must backfill guild_point on login"
        );
        assert_eq!(u0.get_field("grain").and_then(Value::as_i64), Some(0));

        assert_eq!(
            c.ok(
                "guild.createGuild",
                vec![Value::String("VNTop".into()), Value::Int(1), Value::Int(2)],
                ts + 2,
            )
            .get_field("ret")
            .and_then(Value::as_str),
            Some("ok")
        );
        // contribute(3): +600 guild_point (1800 -> 2400)
        assert_eq!(
            c.ok("guild.contribute", vec![Value::Int(3)], ts + 3)
                .as_str(),
            Some("ok")
        );
        // getReward(1): +200 guild_point (2400 -> 2600)
        assert_eq!(
            c.ok("guild.getReward", vec![Value::Int(1)], ts + 4)
                .as_str(),
            Some("ok")
        );
        // sign: +300 guild_point (2600 -> 2900)
        assert_eq!(c.ok("guild.sign", vec![], ts + 5).as_str(), Some("ok"));
        // guildWar.receiveReward(1): +500 guild_point (2900 -> 3400) & +500 grain
        assert_eq!(
            c.ok("guildWar.receiveReward", vec![Value::Int(1)], ts + 6)
                .as_str(),
            Some("ok")
        );
        let u1 = c.ok("user.getUser", vec![], ts + 7);
        assert_eq!(
            u1.get_field("guild_point").and_then(Value::as_i64),
            Some(3_400),
            "guild.contribute + getReward + sign + guildWar must accumulate guild_point"
        );
        assert_eq!(
            u1.get_field("grain").and_then(Value::as_i64),
            Some(500),
            "guildWar.receiveReward must award Lương Thảo (grain)"
        );
        let m_info = c.ok("guild.getMemberInfo", vec![], ts + 8);
        assert_eq!(
            m_info.get_field("contri_point").and_then(Value::as_i64),
            Some(3_400)
        );

        // --- #310.1: worldarena (Đỉnh Phong PK) ---
        let wa_info = c.ok("worldarena.getWorldArenaInfo", vec![], ts + 10);
        let wa_ex = wa_info.get_field("extra").expect("worldarena.extra");
        assert_eq!(wa_ex.get_field("atk_num").and_then(Value::as_i64), Some(10));
        let atk_bgn = wa_info
            .get_field("attack_bgn_time")
            .and_then(Value::as_i64)
            .unwrap_or(0);
        let atk_end = wa_info
            .get_field("attack_end_time")
            .and_then(Value::as_i64)
            .unwrap_or(0);
        assert!(atk_bgn < (ts as i64) && (ts as i64) < atk_end);
        let wa_atk = c.ok(
            "worldarena.attack",
            vec![Value::Int(2_900_163), Value::Int(2_612_211), Value::Int(0)],
            ts + 11,
        );
        assert_eq!(wa_atk.get_field("ret").and_then(Value::as_str), Some("ok"));
        assert_eq!(wa_atk.get_field("atk_num").and_then(Value::as_i64), Some(9));
        assert!(matches!(
            wa_atk.get_field("fightRet"),
            Some(Value::ByteArray(b)) if !b.is_empty()
        ));
        assert!(wa_atk.get_field("cur_conti_num").is_some());
        assert!(wa_atk.get_field("max_conti_num").is_some());
        assert!(wa_atk.get_field("player").is_some());
        assert!(wa_atk
            .get_field("topPlayer")
            .and_then(|tp| tp.get_field("3"))
            .is_some());
        assert!(wa_atk.get_field("reward").is_some());
        // buyAtkNum(1): costs 20 Gold, +1 atk_num (9 -> 10)
        let g0 = c
            .world
            .inner
            .lock()
            .store
            .get_player(uid)
            .expect("p")
            .currency(gserver_player::CurrencyType::Gold);
        let wa_buy = c.ok("worldarena.buyAtkNum", vec![Value::Int(1)], ts + 12);
        assert_eq!(
            wa_buy.get_field("atk_num").and_then(Value::as_i64),
            Some(10)
        );
        assert_eq!(
            c.world
                .inner
                .lock()
                .store
                .get_player(uid)
                .expect("p")
                .currency(gserver_player::CurrencyType::Gold),
            g0 - 20
        );
        assert!(
            c.ok("worldarena.signUp", vec![], ts + 13)
                .as_i64()
                .unwrap_or(0)
                >= ts as i64
        );
        assert!(
            c.ok("worldarena.updateFmt", vec![], ts + 14)
                .as_i64()
                .unwrap_or(0)
                >= ts as i64
        );
        assert!(
            c.ok("worldarena.fetchReward", vec![Value::Int(1)], ts + 15)
                .as_i64()
                .unwrap_or(0)
                >= ts as i64
        );
        assert_eq!(
            c.ok(
                "worldarena.reset",
                vec![Value::String("copper".into())],
                ts + 16
            )
            .as_str(),
            Some("ok")
        );

        // --- #310.2: contest (Đấu Lôi Đài) ---
        let ct0 = c.ok("contest.getContestInfo", vec![], ts + 20);
        assert_eq!(ct0.get_field("pos").and_then(Value::as_i64), Some(-1));
        assert!(
            (ts as i64)
                - ct0
                    .get_field("begin_time")
                    .and_then(Value::as_i64)
                    .unwrap_or(0)
                < 172_800
        );
        let ct_p2 = c.ok("contest.getPageInfo", vec![Value::Int(2)], ts + 21);
        assert!(ct_p2.get_field("9").is_some() && ct_p2.get_field("16").is_some());
        let ct_atk = c.ok(
            "contest.challenge",
            vec![
                Value::Int(3),
                Value::Int(2_900_161),
                Value::Int(1),
                Value::Int(0),
            ],
            ts + 22,
        );
        assert!(matches!(
            ct_atk.get_field("battleRecord"),
            Some(Value::ByteArray(b)) if !b.is_empty()
        ));
        assert!(ct_atk.get_field("challenge_time").is_some());
        let ct_rep = c.ok("contest.getPromotionReport", vec![], ts + 23);
        assert!(ct_rep.get_field("report").is_some());
        let ct_upd = c.ok("contest.updateFightInfo", vec![], ts + 24);
        assert!(ct_upd.get_field("fight_force").is_some());

        // --- #310.3: lordwar (Quần Hùng Tranh Bá) ---
        let lw_upd = c.ok("lordwar.updateFightInfo", vec![], ts + 30);
        assert_eq!(
            lw_upd.get_field("update").and_then(Value::as_str),
            Some("ok")
        );
        assert!(
            lw_upd
                .get_field("time")
                .and_then(Value::as_i64)
                .unwrap_or(0)
                >= ts as i64
        );
        c.ok("lordwar.getPromotionBtl", vec![], ts + 31);
        c.ok(
            "lordwar.getBattleDataOfUser",
            vec![Value::Int(1), Value::Int(1)],
            ts + 32,
        );
        c.ok("lordwar.serverReward", vec![], ts + 33);
        c.ok("lordwar.recordAdInfo", vec![], ts + 34);

        // --- #310.4: worldRank (Vương Giả Đỉnh) ---
        let wr_m = c.ok("worldRank.match", vec![], ts + 40);
        assert!(matches!(
            wr_m.get_field("battleRecord"),
            Some(Value::ByteArray(b)) if !b.is_empty()
        ));
        assert!(matches!(wr_m.get_field("result"), Some(Value::Bool(_))));
        assert!(wr_m
            .get_field("player")
            .and_then(|p| p.get_field("va_extra"))
            .is_some());
        let wr_sk = c.ok(
            "worldRank.promoteSkill",
            vec![Value::Int(1), Value::Int(2), Value::Int(15)],
            ts + 41,
        );
        assert!(
            wr_sk
                .get_field("1")
                .and_then(|s| s.get_field("level"))
                .and_then(Value::as_i64)
                .unwrap_or(0)
                >= 1
        );
        let wr_brids = c.ok("worldRank.getTopBrid", vec![], ts + 42);
        assert!(matches!(wr_brids, Value::Array { dense, .. } if !dense.is_empty()));

        // --- #310.5: worldChampion (Vấn Đỉnh Thiên Hạ) ---
        let wc0 = c.ok("worldChampion.getInfo", vec![], ts + 50);
        assert_eq!(wc0.get_field("pos").and_then(Value::as_i64), Some(-1));
        c.ok(
            "worldChampion.challenge",
            vec![
                Value::Int(1),
                Value::Int(2),
                Value::Int(2_900_507),
                Value::Int(7_464_361),
                Value::Int(0),
            ],
            ts + 51,
        );
        let wc_p1 = c.ok(
            "worldChampion.getPageInfo",
            vec![Value::Int(1), Value::Int(1)],
            ts + 52,
        );
        assert_eq!(
            wc_p1
                .get_field("2")
                .and_then(|e| e.get_field("pid"))
                .and_then(Value::as_str),
            Some(pid),
            "worldChampion self pedestal must emit string pid for ContestHeroDto:isMe()"
        );
        let wc_ua = c.ok(
            "worldChampion.userAttack",
            vec![Value::Int(2_900_507), Value::Int(7_464_361)],
            ts + 53,
        );
        assert!(
            matches!(wc_ua, Value::ByteArray(ref b) if !b.is_empty()),
            "worldChampion.userAttack must return raw fightReport ByteArray"
        );
        assert!(c
            .ok("worldChampion.getPromotionReport", vec![], ts + 54)
            .get_field("report")
            .is_some());

        // --- #316: Evolved Treasure (Chân-Phi Điện 186002 -> base Phi Điện 185002) + virgin fodder guard ---
        let (chan_item_id, upgraded_fodder_id) = c
            .world
            .inner
            .lock()
            .store
            .mutate_player(uid, ts + 60, |p| {
                p.grant_currency(gserver_player::CurrencyType::Copper, 5_000_000, ts + 60);
                p.add_item_with_delta(10_012, 1_000, ts + 60)?;
                // Add evolved Chân-Phi Điện (186002) at progress_level=5 (5->6 needs 2x 185002)
                let (chan_items, _) = p.add_item_with_delta(186_002, 1, ts + 60)?;
                let chan_id = chan_items[0].item_id;
                // Add 1 upgraded (non-virgin) Phi Điện (185002, progress_level=3) — MUST NOT be eaten!
                let (upg_items, _) = p.add_item_with_delta(185_002, 1, ts + 60)?;
                let upg_id = upg_items[0].item_id;
                for bag in p.inventory.bags.values_mut() {
                    for it in bag.values_mut() {
                        if it.item_id == chan_id {
                            it.va_item_text.insert(
                                "progress_level".into(),
                                gserver_player::JsonValue::from(5u32),
                            );
                        } else if it.item_id == upg_id {
                            it.va_item_text.insert(
                                "progress_level".into(),
                                gserver_player::JsonValue::from(3u32),
                            );
                        }
                    }
                }
                // Add 3 virgin base Phi Điện (185002)
                p.add_item_with_delta(185_002, 1, ts + 60)?;
                p.add_item_with_delta(185_002, 1, ts + 60)?;
                p.add_item_with_delta(185_002, 1, ts + 60)?;
                Ok((chan_id, upg_id))
            })
            .expect("seed Chân-Phi Điện + base Phi Điện fodder");
        assert_eq!(
            gserver_data::equip_progression::base_progress_material_tid(186_002),
            185_002
        );
        assert_eq!(
            gserver_data::equip_progression::base_progress_material_tid(325_010),
            305_010
        );
        let upg_ret = c.ok(
            "forge.upgradeTreasure",
            vec![Value::Int(chan_item_id as i32)],
            ts + 61,
        );
        assert_eq!(
            upg_ret.get_field("progress_level").and_then(Value::as_i64),
            Some(6),
            "Chân-Phi Điện 5->6 must succeed using base Phi Điện (185002): {upg_ret:?}"
        );
        // Verify upgraded Phi Điện fodder was NOT consumed, while 2 of 3 virgin copies were consumed!
        {
            let guard = c.world.inner.lock();
            let prof = guard.store.get_player(uid).expect("p");
            let has_upg = prof
                .inventory
                .bags
                .values()
                .any(|bag| bag.values().any(|it| it.item_id == upgraded_fodder_id));
            assert!(
                has_upg,
                "upgraded unequipped Phi Điện must be protected by virgin-fodder guard"
            );
            assert_eq!(
                prof.inventory.count_by_template(185_002),
                2,
                "1 upgraded + 1 remaining virgin Phi Điện should remain (2 virgin consumed)"
            );
        }

        // --- #317: Unified event task progress (activity9Years + siblings) ---
        // Reinforce equipment 5x (via 1-key upgrade or 5 calls) + verify live activity9Years.updateTask push!
        let mut ny_push_seen = false;
        for step in 0..5u64 {
            let req_cb = format!("ny_reinforce_{step}");
            let req = RpcRequest::new(
                "forge.upgradeTreasure",
                vec![Value::Int(chan_item_id as i32)],
                c.s.session_token.clone(),
                req_cb,
            );
            let out = c.world.handle_rpc_at(&mut c.s, &req, ts + 62 + step);
            if out
                .caller_envelopes
                .iter()
                .any(|e| e.callback_name.as_deref() == Some("activity9Years.updateTask"))
            {
                ny_push_seen = true;
            }
        }
        // Even if only 1st upgrade succeeded (or buyCopper 3x for task 8), verify buyCopper(3) pushes updateTask!
        let buy_req = RpcRequest::new(
            "user.buyCopper",
            vec![Value::Int(3)],
            c.s.session_token.clone(),
            "ny_buy_copper",
        );
        let buy_out = c.world.handle_rpc_at(&mut c.s, &buy_req, ts + 70);
        if let Some(push) = buy_out
            .caller_envelopes
            .iter()
            .find(|e| e.callback_name.as_deref() == Some("activity9Years.updateTask"))
        {
            assert!(
                push.ret
                    .get_field("task")
                    .and_then(|t| t.get_field("8"))
                    .and_then(Value::as_i64)
                    .unwrap_or(0)
                    >= 3,
                "activity9Years.updateTask must emit 2-level task map: {:?}",
                push.ret
            );
            ny_push_seen = true;
        }
        assert!(
            ny_push_seen,
            "gameplay action must emit live activity9Years.updateTask push"
        );
        let ny0 = c.ok("activity9Years.getInfo", vec![], ts + 71);
        let ny_tasks = ny0.get_field("task").expect("activity9Years.task");
        assert_eq!(
            ny_tasks
                .get_field("1")
                .and_then(|t| t.get_field("status"))
                .and_then(Value::as_i64),
            Some(2),
            "task 1 (Daily Login) must auto-complete to status=2"
        );
        assert_eq!(
            ny_tasks
                .get_field("8")
                .and_then(|t| t.get_field("status"))
                .and_then(Value::as_i64),
            Some(2),
            "task 8 (BuyCopper x3) must complete to status=2"
        );
        // 0-arg claim-ALL must claim BOTH task 1 (+10) and task 8 (+10) -> edict_score >= 20!
        c.ok("activity9Years.recvTaskReward", vec![], ts + 72);
        let ny1 = c.ok("activity9Years.getInfo", vec![], ts + 73);
        let edict_score = ny1
            .get_field("edict")
            .and_then(|e| e.get_field("edict_score"))
            .and_then(Value::as_i64)
            .unwrap_or(0);
        assert!(
            edict_score >= 20,
            "0-arg activity9Years.recvTaskReward must claim all completed tasks & add edict_score: {ny1:?}"
        );
        // Sibling activity8Years & activitySecretEdict must also reflect BuyCopper x3!
        let ey = c.ok("activity8Years.getInfo", vec![], ts + 74);
        assert_eq!(
            ey.get_field("task_info")
                .and_then(|t| t.get_field("7"))
                .and_then(|c| c.get_field("status"))
                .and_then(Value::as_i64),
            Some(2),
            "activity8Years task 7 (BuyCopper x3) must reach status=2"
        );
        let se = c.ok("activitySecretEdict.getInfo", vec![], ts + 75);
        assert_eq!(
            se.get_field("task_info")
                .and_then(|t| t.get_field("7"))
                .and_then(|c| c.get_field("status"))
                .and_then(Value::as_i64),
            Some(2),
            "activitySecretEdict task 7 (BuyCopper) must reach status=2"
        );
    }

    // Cold SQLite restart: verify guild_point, grain, worldarena extra stats, and worldRank skills persist!
    {
        let cfg = tivo_cfg(data_dir.clone());
        let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
        let mut c = TivoClient::open(cfg, mapi);
        c.relogin(pid, uid, ts + 200);
        let u_cold = c.ok("user.getUser", vec![], ts + 201);
        assert_eq!(
            u_cold.get_field("guild_point").and_then(Value::as_i64),
            Some(3_400)
        );
        assert_eq!(u_cold.get_field("grain").and_then(Value::as_i64), Some(500));
        let wa_cold = c.ok("worldarena.getWorldArenaInfo", vec![], ts + 202);
        let wa_ex = wa_cold.get_field("extra").expect("extra");
        assert_eq!(wa_ex.get_field("atk_num").and_then(Value::as_i64), Some(10));
        assert_eq!(
            wa_ex.get_field("buy_atk_num").and_then(Value::as_i64),
            Some(1)
        );
        let wr_skills = c.ok("worldRank.getAllSkillInfo", vec![], ts + 203);
        assert!(
            wr_skills
                .get_field("1")
                .and_then(|s| s.get_field("level"))
                .and_then(Value::as_i64)
                .unwrap_or(0)
                >= 1
        );
    }

    let _ = std::fs::remove_dir_all(&data_dir);
}

#[test]
fn wave2_team_tivo_and_world_modes_e2e() {
    let data_dir = std::env::temp_dir().join(format!(
        "gserver_wave2_tivo_world_{}_{}",
        std::process::id(),
        std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .unwrap_or_default()
            .as_nanos()
    ));
    let _ = std::fs::remove_dir_all(&data_dir);
    let ts = 1_797_250_000u64;
    let pid = "wave2_tivo_world_pid";
    let uid: u64;

    {
        let cfg = tivo_cfg(data_dir.clone());
        let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
        let mut c = TivoClient::open(cfg, mapi);
        uid = c.login_new(pid, "Wave2Hero", ts);

        // --- 1. survival (#309) ---
        let sv_en = c.ok("survival.getEnemyInfo", vec![], ts + 1);
        assert!(sv_en
            .get_field("player")
            .and_then(|p| p.get_field("1"))
            .is_some());
        assert!(sv_en
            .get_field("special")
            .and_then(|s| s.get_field("1"))
            .is_some());
        let sv_atk = c.ok(
            "survival.challenge",
            vec![
                Value::Int(1),
                Value::Int(7_300_031),
                Value::Int(3),
                Value::Int(1),
            ],
            ts + 2,
        );
        assert!(matches!(sv_atk.get_field("result"), Some(Value::Bool(_))));
        assert!(matches!(
            sv_atk.get_field("battle"),
            Some(Value::ByteArray(b)) if !b.is_empty()
        ));
        assert_eq!(
            sv_atk
                .get_field("enemy")
                .and_then(|e| e.get_field("1"))
                .and_then(|u| u.get_field("area"))
                .and_then(Value::as_i64),
            Some(3),
            "survival.challenge must read areaId from arg[2]"
        );
        assert!(matches!(
            sv_atk.get_field("buff"),
            Some(Value::Array { dense, assoc }) if dense.is_empty() && assoc.is_empty()
        ));
        let sv_upd = c.ok("survival.updateFmt", vec![], ts + 3);
        assert_eq!(
            sv_upd.get_field("result").and_then(Value::as_str),
            Some("OK")
        );
        assert!(sv_upd.get_field("update_fmt_time").is_some());
        let sv_buf = c.ok("survival.getBuff", vec![], ts + 4);
        assert_eq!(sv_buf.get_field("result"), Some(&Value::Bool(true)));
        assert_eq!(
            c.ok("survival.register", vec![], ts + 5)
                .get_field("user")
                .and_then(|u| u.get_field("is_register"))
                .and_then(Value::as_i64),
            Some(1)
        );

        // --- 2. worldperson (#309) ---
        let wp0 = c.ok("worldperson.getInfo", vec![], ts + 10);
        assert_eq!(
            wp0.get_field("stage").and_then(Value::as_str),
            Some("attack")
        );
        if let Some(Value::Array { dense, .. }) = wp0.get_field("enemies") {
            assert_eq!(
                dense[0].get_field("defeat"),
                Some(&Value::Bool(false)),
                "worldperson enemies[].defeat must be boolean false for Lua getAutoPos"
            );
        }
        let wp_atk = c.ok("worldperson.attack", vec![Value::Int(0)], ts + 11);
        let wp_delta = wp_atk
            .get_field("score")
            .and_then(Value::as_i64)
            .unwrap_or(0);
        assert!(
            wp_delta == 50 || wp_delta == 15,
            "delta score expected: {wp_delta}"
        );
        assert!(matches!(
            wp_atk.get_field("battle_record"),
            Some(Value::ByteArray(b)) if !b.is_empty()
        ));
        assert!(matches!(
            wp_atk.get_field("data").and_then(|d| d.get_field("battle_record")),
            Some(Value::ByteArray(b)) if !b.is_empty()
        ));
        let wp_box1 = c.ok("worldperson.receiveBox", vec![], ts + 12);
        assert!(wp_box1.get_field("enemies").is_some());
        // receiveBox is repeatable and resets defeated mask
        let wp_box2 = c.ok("worldperson.receiveBox", vec![], ts + 13);
        assert!(wp_box2.get_field("enemies").is_some());
        assert_eq!(
            c.ok("worldperson.fetchWinReward", vec![Value::Int(3)], ts + 14)
                .as_str(),
            Some("ok")
        );
        let wp1 = c.ok("worldperson.getInfo", vec![], ts + 15);
        assert_eq!(
            wp1.get_field("fetch_win_reward_info")
                .and_then(|m| m.get_field("3")),
            Some(&Value::Bool(true)),
            "fetch_win_reward_info must be map {{ [need_num_str] = true }} for Lua pairs()"
        );

        // --- 3. twinsBattle (#309) ---
        let tb_ct = c.ok("twinsBattle.createTeam", vec![], ts + 20);
        assert_eq!(tb_ct.get_field("tid").and_then(Value::as_i64), Some(10_001));
        assert!(tb_ct.get_field("va_team").is_some());
        let tb_rob = c.ok("twinsBattle.autoInviteRobot", vec![], ts + 21);
        assert!(tb_rob
            .get_field("va_team")
            .and_then(|t| t.get_field("2"))
            .is_some());
        assert_eq!(
            c.ok("twinsBattle.ready", vec![], ts + 22).as_str(),
            Some("ok")
        );
        let tb_reg = c.ok("twinsBattle.regTeam", vec![], ts + 23);
        assert!(tb_reg.get_field("heroes").is_some() && tb_reg.get_field("formation").is_some());
        let tb_atk = c.ok("twinsBattle.attack", vec![Value::Int(1)], ts + 24);
        assert!(matches!(
            tb_atk.get_field("battleRecord"),
            Some(Value::ByteArray(b)) if !b.is_empty()
        ));
        assert!(tb_atk.get_field("point").is_some());
        assert!(c
            .ok("twinsBattle.sweep", vec![Value::Int(1)], ts + 25)
            .get_field("reward")
            .is_some());
        assert!(c
            .ok("twinsBattle.useItem", vec![Value::Int(1)], ts + 26)
            .get_field("localItem")
            .is_some());
        assert!(c
            .ok("twinsBattle.refreshBattleInfo", vec![], ts + 27)
            .get_field("heroes")
            .is_some());
        let tb_brid = tb_atk
            .get_field("brid")
            .and_then(Value::as_i64)
            .unwrap_or(0) as i32;
        assert!(matches!(
            c.ok("twinsBattle.getReportByBrid", vec![Value::Int(tb_brid)], ts + 28),
            Value::ByteArray(b) if !b.is_empty()
        ));
        assert_eq!(
            c.ok("twinsBattle.invite", vec![Value::Int(1)], ts + 29)
                .as_str(),
            Some("ok")
        );
        assert_eq!(
            c.ok(
                "twinsBattle.chat",
                vec![Value::String("hi".into())],
                ts + 29
            )
            .as_str(),
            Some("ok")
        );
        assert!(c
            .ok("twinsBattle.leaveTeamAfterReg", vec![], ts + 30)
            .get_field("isReg")
            .is_some());

        // --- 4. worldTrinity (#309) ---
        let wt_ct = c.ok("worldTrinity.createTeam", vec![], ts + 40);
        assert!(wt_ct.get_field("1").is_some());
        // autoInviteRobot must push re.worldTrinity.refreshTeam after main reply
        let wt_rob_req = RpcRequest::new(
            "worldTrinity.autoInviteRobot",
            vec![],
            c.s.session_token.clone(),
            "wt_rob_cb",
        );
        let wt_rob_out = c.world.handle_rpc_at(&mut c.s, &wt_rob_req, ts + 41);
        let wt_main = wt_rob_out
            .caller_envelopes
            .iter()
            .position(|e| e.callback_name.as_deref() == Some("wt_rob_cb") && e.err == "ok")
            .expect("worldTrinity.autoInviteRobot ok");
        let wt_push = wt_rob_out
            .caller_envelopes
            .iter()
            .position(|e| e.callback_name.as_deref() == Some("re.worldTrinity.refreshTeam"))
            .expect("re.worldTrinity.refreshTeam push emitted");
        assert!(wt_push > wt_main, "refreshTeam push must follow main reply");
        assert!(wt_rob_out.caller_envelopes[wt_push]
            .ret
            .get_field("member")
            .and_then(|m| m.get_field("3"))
            .is_some());
        let wt_reg = c.ok("worldTrinity.register", vec![], ts + 42);
        assert_eq!(
            wt_reg.get_field("tid").and_then(Value::as_i64),
            Some(20_001)
        );
        assert!(c
            .ok("worldTrinity.getTeamFormation", vec![], ts + 43)
            .get_field("3")
            .is_some());
        let wt_m = c.ok("worldTrinity.matchEnemy", vec![], ts + 44);
        assert!(wt_m
            .get_field("br")
            .and_then(|b| b.get_field("battleRecord"))
            .is_some());
        assert!(wt_m
            .get_field("enemy")
            .and_then(|e| e.get_field("va_member"))
            .is_some());
        c.ok("worldTrinity.getInviteList", vec![], ts + 45);
        c.ok("worldTrinity.updateBattleInfo", vec![], ts + 45);
        c.ok("worldTrinity.changeFormation", vec![], ts + 45);
        c.ok("worldTrinity.getPromotionReport", vec![], ts + 45);
        assert_eq!(
            c.ok(
                "worldTrinity.teamChat",
                vec![Value::String("go".into())],
                ts + 45
            )
            .as_str(),
            Some("ok")
        );

        // --- 5. worldteam (#309) ---
        let wtm0 = c.ok("worldteam.getWorldTeamInfo", vec![], ts + 50);
        assert!(wtm0
            .get_field("time_config")
            .and_then(|t| t.get_field("attack_end_time"))
            .is_some());
        let wtm_ct = c.ok("worldteam.createTeam", vec![], ts + 51);
        assert_eq!(
            wtm_ct.get_field("tid").and_then(Value::as_i64),
            Some(30_001)
        );
        assert!(wtm_ct.get_field("team_info").is_some());
        let wtm_inv = c.ok("worldteam.oneKeyInvite", vec![], ts + 52);
        assert!(wtm_inv.get_field("team_info").is_some());
        // worldteam.start must push startMatch + doneBattle after main reply
        let wtm_start_req = RpcRequest::new(
            "worldteam.start",
            vec![],
            c.s.session_token.clone(),
            "wtm_start_cb",
        );
        let wtm_out = c.world.handle_rpc_at(&mut c.s, &wtm_start_req, ts + 53);
        let wtm_main = wtm_out
            .caller_envelopes
            .iter()
            .position(|e| e.callback_name.as_deref() == Some("wtm_start_cb") && e.err == "ok")
            .expect("worldteam.start ok");
        let wtm_p1 = wtm_out
            .caller_envelopes
            .iter()
            .position(|e| e.callback_name.as_deref() == Some("push.worldteam.startMatch"))
            .expect("push.worldteam.startMatch emitted");
        let wtm_p2 = wtm_out
            .caller_envelopes
            .iter()
            .position(|e| e.callback_name.as_deref() == Some("push.worldteam.doneBattle"))
            .expect("push.worldteam.doneBattle emitted");
        assert!(wtm_p1 > wtm_main && wtm_p2 > wtm_main);
        c.ok("worldteam.stop", vec![], ts + 54);
        c.ok("worldteam.buyRewardNum", vec![Value::Int(1)], ts + 54);
        c.ok("worldteam.setOpenStatus", vec![Value::Int(1)], ts + 54);
        c.ok("worldteam.getGuildMember", vec![], ts + 54);

        // --- 6. huntDeer (#311) ---
        let hd0 = c.ok("huntDeer.getInfo", vec![], ts + 60);
        assert_eq!(
            hd0.get_field("chase_num").and_then(Value::as_i64),
            Some(0),
            "huntDeer chase_num is USED count (must start at 0, not 5)"
        );
        c.ok("huntDeer.buyChaseNum", vec![Value::Int(2)], ts + 61);
        let hd1 = c.ok("huntDeer.getInfo", vec![], ts + 62);
        assert_eq!(
            hd1.get_field("buy_chase_num").and_then(Value::as_i64),
            Some(2)
        );
        assert_eq!(
            hd1.get_field("chase_num").and_then(Value::as_i64),
            Some(0),
            "buyChaseNum must NOT increment used chase_num"
        );
        let hd_city = c.ok("huntDeer.enterCity", vec![Value::Int(3)], ts + 63);
        assert!(hd_city
            .get_field("page_info")
            .and_then(|m| m.get_field("1"))
            .is_some());
        let hd_pos = c.ok(
            "huntDeer.getPositionInfo",
            vec![Value::Int(3), Value::Int(1)],
            ts + 64,
        );
        assert!(
            hd_pos.get_field("ret").is_none(),
            "getPositionInfo must be direct pos->user map"
        );
        assert!(hd_pos
            .get_field("1")
            .and_then(|u| u.get_field("uname"))
            .is_some());
        let hd_en = c.ok("huntDeer.getEnemyInfo", vec![], ts + 65);
        assert!(hd_en.get_field("pid").is_some() && hd_en.get_field("city_id").is_some());
        let hd_atk = c.ok(
            "huntDeer.attack",
            vec![Value::Int(1), Value::Int(1), Value::Int(3), Value::Int(2)],
            ts + 66,
        );
        assert!(matches!(hd_atk.get_field("result"), Some(Value::Bool(_))));
        assert_eq!(
            hd_atk.get_field("is_chase"),
            Some(&Value::Bool(false)),
            "huntDeer.attack is_chase must be boolean false (0 is truthy in Lua)"
        );
        assert!(matches!(
            hd_atk.get_field("br"),
            Some(Value::ByteArray(b)) if !b.is_empty()
        ));
        assert!(hd_atk.get_field("newEnemy").is_some());
        let hd_sw = c.ok("huntDeer.sweepEnemy", vec![], ts + 67);
        assert!(hd_sw.get_field("old_score").is_some() && hd_sw.get_field("pid").is_some());

        // --- 7. clanRobGrain (#311) ---
        let crg_map = c.ok("clanRobGrain.getMapData", vec![], ts + 70);
        assert!(
            matches!(crg_map.get_field("cars"), Some(Value::Array { dense, .. }) if dense.len() >= 3)
        );
        let crg_ref = c.ok("clanRobGrain.refreshMap", vec![], ts + 71);
        assert!(matches!(crg_ref, Value::Array { dense, .. } if dense.len() >= 3));
        let crg_call = c.ok("clanRobGrain.callCar", vec![], ts + 72);
        assert_eq!(
            crg_call.get_field("car_tid").and_then(Value::as_i64),
            Some(4)
        );
        let crg_dep = c.ok("clanRobGrain.depart", vec![], ts + 73);
        assert!(crg_dep.get_field("myCart").is_some());
        let crg_rob = c.ok("clanRobGrain.robGrain", vec![], ts + 74);
        assert!(matches!(crg_rob.get_field("result"), Some(Value::Bool(_))));
        assert!(matches!(
            crg_rob.get_field("battleRecord"),
            Some(Value::ByteArray(b)) if !b.is_empty()
        ));
        assert_eq!(
            crg_rob.get_field("loss_rate").and_then(Value::as_i64),
            Some(2_000)
        );
        assert!(c
            .ok(
                "clanRobGrain.getCarInfo",
                vec![Value::Int(800_101)],
                ts + 75
            )
            .get_field("car_id")
            .is_some());
        assert!(
            matches!(c.ok("clanRobGrain.canOfferListSearch", vec![Value::Int(1)], ts + 75), Value::Array { dense, .. } if !dense.is_empty())
        );
        assert_eq!(
            c.ok("clanRobGrain.offer", vec![Value::Int(800_201)], ts + 75)
                .as_str(),
            Some("ok")
        );

        // --- 8. crossServerRobGrain (#311) ---
        let cs_q = c.ok("crossServerRobGrain.refreshCartQuality", vec![], ts + 80);
        assert_eq!(
            cs_q.get_field("data")
                .and_then(|d| d.get_field("quality"))
                .and_then(Value::as_i64),
            Some(5)
        );
        let cs_map = c.ok("crossServerRobGrain.refreshMapInfo", vec![], ts + 81);
        assert!(matches!(
            cs_map.get_field("data").and_then(|d| d.get_field("self_cart")),
            Some(Value::Array { dense, .. }) if dense.len() >= 2
        ));
        let cs_dep = c.ok("crossServerRobGrain.departSelfCart", vec![], ts + 82);
        assert!(cs_dep
            .get_field("data")
            .and_then(|d| d.get_field("cart_id"))
            .is_some());
        let cs_rob = c.ok("crossServerRobGrain.robSelfCart", vec![], ts + 83);
        assert!(matches!(
            cs_rob.get_field("data").and_then(|d| d.get_field("battle_record")),
            Some(Value::ByteArray(b)) if !b.is_empty()
        ));
        let cs_mrob = c.ok("crossServerRobGrain.robMultipleCart", vec![], ts + 84);
        assert!(cs_mrob
            .get_field("data")
            .and_then(|d| d.get_field("winnerTeam"))
            .is_some());
        assert!(c
            .ok(
                "crossServerRobGrain.getCartInfo",
                vec![Value::Int(900_101)],
                ts + 85
            )
            .get_field("data")
            .is_some());
        assert!(c
            .ok("crossServerRobGrain.checkDepart", vec![], ts + 85)
            .get_field("data")
            .is_some());
        assert!(c
            .ok("crossServerRobGrain.robMultipleCartCheck", vec![], ts + 85)
            .get_field("data")
            .is_some());
        assert!(c
            .ok("crossServerRobGrain.callTreasureCart", vec![], ts + 85)
            .get_field("data")
            .is_some());
        assert!(c
            .ok("crossServerRobGrain.checkTreasureCart", vec![], ts + 85)
            .get_field("data")
            .is_some());
        assert!(c
            .ok(
                "crossServerRobGrain.refreshTreasureCartReward",
                vec![],
                ts + 85
            )
            .get_field("data")
            .is_some());
        assert!(c
            .ok(
                "crossServerRobGrain.getselfBattleDataByRecordId",
                vec![Value::Int(0)],
                ts + 85
            )
            .get_field("data")
            .and_then(|d| d.get_field("battle_record"))
            .is_some());
        c.ok(
            "crossServerRobGrain.getBattleFormation",
            vec![Value::Int(1), Value::Int(1)],
            ts + 85,
        );

        // --- 9. crossClanBattle (#311) ---
        let ccb0 = c.ok(
            "crossClanBattle.getMyInfo",
            vec![Value::Int(uid as i32)],
            ts + 90,
        );
        assert_eq!(ccb0.get_field("round").and_then(Value::as_i64), Some(1));
        assert_eq!(ccb0.get_field("status").and_then(Value::as_i64), Some(1));
        let ccb_reg = c.ok("crossClanBattle.register", vec![], ts + 91);
        assert!(
            ccb_reg
                .get_field("register_time")
                .and_then(Value::as_i64)
                .unwrap_or(0)
                >= ts as i64
        );
        assert_eq!(
            c.ok("crossClanBattle.buyStreak", vec![], ts + 92).as_str(),
            Some("ok")
        );
        assert_eq!(
            c.ok("crossClanBattle.inspirate", vec![Value::Int(2)], ts + 93)
                .as_str(),
            Some("ok")
        );
        assert_eq!(
            c.ok("crossClanBattle.getBetNum", vec![], ts + 94)
                .get_field("num")
                .and_then(Value::as_i64),
            Some(0)
        );
        c.ok("crossClanBattle.getHisPromotionInfo", vec![], ts + 94);
        c.ok("crossClanBattle.getGuildMemberInfo", vec![], ts + 94);
        c.ok("crossClanBattle.saveCombatants", vec![], ts + 94);
        c.ok("crossClanBattle.getPromotionTeamList", vec![], ts + 94);
        c.ok("crossClanBattle.getPromotionBtl", vec![], ts + 94);
        assert!(
            matches!(c.ok("crossClanBattle.getRecordById", vec![Value::Int(0)], ts + 94), Value::ByteArray(b) if !b.is_empty())
        );
        c.ok("crossClanBattle.getCrashById", vec![Value::Int(1)], ts + 94);

        // --- 10. countryWar (#311) ---
        let cw_move = c.ok("countryWar.adjustPosition", vec![Value::Int(7)], ts + 100);
        assert_eq!(
            cw_move.as_str(),
            Some("ok"),
            "adjustPosition must return string ok"
        );
        let cw_city = c.ok("countryWar.getCityInfo", vec![Value::Int(7)], ts + 101);
        assert!(cw_city.get_field("user_def").is_some() && cw_city.get_field("user_atk").is_some());
        let cw_ua = c.ok(
            "countryWar.userAttack",
            vec![Value::Int(1), Value::Int(750_001)],
            ts + 102,
        );
        assert!(
            matches!(cw_ua, Value::ByteArray(b) if !b.is_empty()),
            "userAttack returns raw bytes"
        );
        c.ok(
            "countryWar.getFormationInfo",
            vec![Value::Int(1), Value::Int(750_001)],
            ts + 103,
        );
        let cw_msg = c.ok(
            "countryWar.sendWorldMessage",
            vec![Value::String("xung phong".into())],
            ts + 103,
        );
        assert_eq!(
            cw_msg.get_field("error_code").and_then(Value::as_i64),
            Some(10_000)
        );
        assert_eq!(
            c.ok("countryWar.receiveTaskRewardOneKey", vec![], ts + 104)
                .as_str(),
            Some("ok")
        );
        assert!(c
            .err("countryWar.receiveTaskRewardOneKey", vec![], ts + 105)
            .contains("already_claimed"));
        let cw_tasks = c.ok("countryWar.getTaskInfo", vec![], ts + 106);
        if let Value::Array { dense, .. } = cw_tasks {
            assert!(!dense.is_empty());
            assert_eq!(
                dense[0].get_field("state").and_then(Value::as_i64),
                Some(3),
                "claimed countryWar task (1001..=1018) must emit state=3"
            );
        } else {
            panic!("countryWar.getTaskInfo must return array");
        }
    }

    // Cold SQLite restart verification across Wave 2 modes
    {
        let cfg = tivo_cfg(data_dir.clone());
        let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
        let mut c = TivoClient::open(cfg, mapi);
        c.relogin(pid, uid, ts + 400);

        let hd = c.ok("huntDeer.getInfo", vec![], ts + 401);
        assert_eq!(
            hd.get_field("buy_chase_num").and_then(Value::as_i64),
            Some(2)
        );
        assert_eq!(hd.get_field("chase_num").and_then(Value::as_i64), Some(1));
        let ccb = c.ok(
            "crossClanBattle.getMyInfo",
            vec![Value::Int(uid as i32)],
            ts + 402,
        );
        assert_eq!(
            ccb.get_field("buy_streak_num").and_then(Value::as_i64),
            Some(1)
        );
        assert_eq!(ccb.get_field("ins_num").and_then(Value::as_i64), Some(1));
        assert!(
            ccb.get_field("register_time")
                .and_then(Value::as_i64)
                .unwrap_or(0)
                >= ts as i64
        );
        let crg = c.ok("clanRobGrain.getMyInfo", vec![], ts + 403);
        assert_eq!(crg.get_field("car_tid").and_then(Value::as_i64), Some(4));
        assert!(crg.get_field("myCart").is_some());
        let cw = c.ok("countryWar.getInfo", vec![], ts + 404);
        assert_eq!(
            cw.get_field("user")
                .and_then(|u| u.get_field("city_id"))
                .and_then(Value::as_i64),
            Some(7)
        );
    }

    let _ = std::fs::remove_dir_all(&data_dir);
}
