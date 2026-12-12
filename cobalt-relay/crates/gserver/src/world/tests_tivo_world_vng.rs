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
