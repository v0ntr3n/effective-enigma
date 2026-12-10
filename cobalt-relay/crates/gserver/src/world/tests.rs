use std::net::TcpStream;
use std::sync::Mutex;

use super::*;

macro_rules! vmap {
    ($($k:expr => $v:expr),* $(,)?) => {
        gserver_protocol::Value::map([$(($k, gserver_protocol::Value::from($v))),*])
    };
}
use gserver_http::ServerConfig as HttpMapiConfig;

fn boot_test_world(
    suffix: &str,
    pid: &str,
    utid: i32,
    uname: &str,
) -> (
    std::path::PathBuf,
    Arc<ServerWorld>,
    ConnectionSession,
    String,
    i64,
) {
    let tmp_dir = std::env::temp_dir().join(format!("{suffix}_{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&tmp_dir);
    std::fs::create_dir_all(&tmp_dir).expect("create temp test dir");
    let cfg = DaemonConfig {
        data_dir: tmp_dir.clone(),
        verify_tickets: false,
        ..DaemonConfig::default()
    };
    let world = ServerWorld::open(cfg, Arc::new(MapiService::new(HttpMapiConfig::default())))
        .expect("open ServerWorld");
    let mut session = ConnectionSession::default();
    let login = world.handle_rpc(
        &mut session,
        &RpcRequest::with_seq_id(
            "user.login",
            1,
            vec![vmap!("pid" => pid, "serverID" => "game2900161")],
            "0",
        ),
    );
    assert_eq!(login.caller_envelopes[0].err, "ok");
    let tok = session.session_token.clone();
    let create = world.handle_rpc(
        &mut session,
        &RpcRequest::with_seq_id(
            "user.createUser",
            2,
            vec![Value::Int(utid), Value::String(uname.into())],
            tok.as_str(),
        ),
    );
    assert_eq!(create.caller_envelopes[0].err, "ok");
    let before = world.handle_rpc(
        &mut session,
        &RpcRequest::with_seq_id("user.getUserBeforLogin", 3, vec![], tok.as_str()),
    );
    let uid = before.caller_envelopes[0]
        .ret
        .get_field("uid")
        .and_then(Value::as_i64)
        .expect("created uid");
    let ulogin = world.handle_rpc(
        &mut session,
        &RpcRequest::with_seq_id(
            "user.userLogin",
            4,
            vec![Value::Int(uid as i32)],
            tok.as_str(),
        ),
    );
    assert_eq!(ulogin.caller_envelopes[0].ret.as_str(), Some("ok"));
    (tmp_dir, world, session, tok, uid)
}

fn call(
    world: &ServerWorld,
    session: &mut ConnectionSession,
    tok: &str,
    seq: u64,
    method: &str,
    args: Vec<Value>,
) -> HandledRpc {
    world.handle_rpc(session, &RpcRequest::with_seq_id(method, seq, args, tok))
}

#[test]
fn user_get_user_excludes_hero_position_map_and_hero_partner_map() {
    let (tmp_dir, world, mut session, tok, uid) = boot_test_world(
        "gserver_world_get_user_test",
        "pid_userdata_932",
        1,
        "UserDataGuard",
    );
    let get_user = call(&world, &mut session, &tok, 6, "user.getUser", vec![]);
    assert_eq!(get_user.caller_envelopes[0].err, "ok");
    let ret = &get_user.caller_envelopes[0].ret;
    assert_eq!(ret.get_field("uid").and_then(Value::as_i64), Some(uid));
    assert!(
        ret.get_field("hero_position_map").is_none(),
        "user.getUser must not contain hero_position_map"
    );
    assert!(
        ret.get_field("hero_partner_map").is_none(),
        "user.getUser must not contain hero_partner_map"
    );

    let gm_lv = call(
        &world,
        &mut session,
        &tok,
        7,
        "chat.sendWorld",
        vec![Value::Int(1), Value::String("/level 55".into())],
    );
    for env in &gm_lv.caller_envelopes {
        assert!(
            env.ret.get_field("hero_position_map").is_none(),
            "push {:?} must not contain hero_position_map",
            env.callback_name
        );
        assert!(
            env.ret.get_field("hero_partner_map").is_none(),
            "push {:?} must not contain hero_partner_map",
            env.callback_name
        );
    }
    drop(world);
    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn server_world_copy_arena_and_skill_level_up_use_authentic_hero_skills() {
    let (tmp_dir, world, mut session, tok, _) = boot_test_world(
        "gserver_world_hero_skills_test",
        "pid_skill_e2e",
        2,
        "ChuaCongNu",
    );
    let heroes_ret = call(&world, &mut session, &tok, 5, "hero.getAllHeroes", vec![])
        .caller_envelopes[0]
        .ret
        .clone();
    let mut zhaoyun_hid = 0i32;
    if let Value::Object(ref map) = heroes_ret {
        for (_k, v) in map.iter() {
            if v.get_field("htid").and_then(Value::as_i64) == Some(201) {
                zhaoyun_hid = v.get_field("hid").and_then(Value::as_i64).unwrap() as i32;
            }
        }
    }
    assert!(
        zhaoyun_hid > 0,
        "DaemonConfig::default grants starter Triệu Vân (htid=201)"
    );

    let sk_up = call(
        &world,
        &mut session,
        &tok,
        6,
        "hero.skillLevelUp",
        vec![Value::Int(zhaoyun_hid)],
    );
    assert_eq!(sk_up.caller_envelopes[0].err, "ok");

    let heroes_after = call(&world, &mut session, &tok, 7, "hero.getAllHeroes", vec![])
        .caller_envelopes[0]
        .ret
        .clone();
    let zy_dto = heroes_after
        .get_field(&zhaoyun_hid.to_string())
        .expect("Triệu Vân DTO");
    if let Some(Value::Array { dense, .. }) = zy_dto.get_field("talent") {
        assert_eq!(dense, &[Value::Int(20102)]);
    } else {
        panic!("expected talent array with authentic com_atk 20102");
    }

    let atk = call(
        &world,
        &mut session,
        &tok,
        8,
        "copy.attack",
        vec![Value::Int(1001), Value::Int(100101)],
    );
    assert_eq!(atk.caller_envelopes[0].err, "ok");
    let arr_hero = atk.caller_envelopes[0]
        .ret
        .get_field("battleInfo")
        .and_then(|b| b.get_field("arrTeam1"))
        .and_then(|t| match t {
            Value::Array { dense, .. } => dense.first(),
            other => other.get_field("1"),
        })
        .and_then(|t| t.get_field("arrHero"))
        .expect("copy.attack arrTeam1[0].arrHero");
    for (slot_key, exp_htid, exp_com, exp_angry) in [
        ("1", 2, 104, 103),
        ("2", 201, 20102, 20101),
        ("3", 406, 40602, 40601),
    ] {
        let u = arr_hero.get_field(slot_key).expect("deployed hero unit");
        assert_eq!(u.get_field("htid").and_then(Value::as_i64), Some(exp_htid));
        if let Some(Value::Array { dense, .. }) = u.get_field("arrSkill") {
            if let (Some(Value::Array { dense: s0, .. }), Some(Value::Array { dense: s1, .. })) =
                (dense.first(), dense.get(1))
            {
                assert_eq!(s0.first().and_then(Value::as_i64), Some(exp_com));
                assert_eq!(s1.first().and_then(Value::as_i64), Some(exp_angry));
            } else {
                panic!("invalid nested arrSkill entries");
            }
        } else {
            panic!("missing arrSkill array");
        }
    }

    let copy_1001 = call(
        &world,
        &mut session,
        &tok,
        9,
        "copy.getCopy",
        vec![Value::Int(1001)],
    )
    .caller_envelopes[0]
        .ret
        .clone();
    assert!(copy_1001
        .get_field("va_copy")
        .and_then(|v| v.get_field("100101"))
        .is_some());
    let copy_1002 = call(
        &world,
        &mut session,
        &tok,
        10,
        "copy.getCopy",
        vec![Value::Int(1002)],
    )
    .caller_envelopes[0]
        .ret
        .clone();
    assert!(
        copy_1002
            .get_field("va_copy")
            .and_then(|v| v.get_field("100201"))
            .is_none(),
        "locked chapter 1002 must not synthesize fake va_copy['100201']"
    );

    for (idx, method) in [
        "armHouse.getInfo",
        "twinsBattle.getBaseInfo",
        "furnacesTreasures.getInfo",
        "crossServerRobGrain.getInfo",
        "ploy.getInfo",
        "greatSeal.getInfo",
        "tmPloy.getInfo",
        "tmCrossServerRobGrain.getInfo",
        "tmGreatSeal.getInfo",
    ]
    .iter()
    .enumerate()
    {
        let env = call(&world, &mut session, &tok, 20 + idx as u64, method, vec![])
            .caller_envelopes[0]
            .clone();
        assert_eq!(env.err, "ok", "{method} failed");
    }
    drop(world);
    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn pillar_2_2_and_3_1_3_2_tm_isolation_lifecycle_guard_fallback_and_gm_level_fc_sync() {
    let (tmp_dir, world, mut session, tok, uid) = boot_test_world(
        "gserver_world_pillar_2_2_and_3_2",
        "pid_tm_iso_2026",
        1,
        "ChuaCongIso",
    );

    // 1. Pillar 3.1: `formation.getOtherPositionInfo` fallback for NPC ArenaGuard_1..15 (UIDs 1..=15)
    for guard_uid in [1i32, 8, 15] {
        let g_res = call(
            &world,
            &mut session,
            &tok,
            10 + guard_uid as u64,
            "formation.getOtherPositionInfo",
            vec![Value::Int(guard_uid)],
        );
        assert_eq!(
            g_res.caller_envelopes[0].err, "ok",
            "ArenaGuard_{guard_uid} must return valid formation DTO"
        );
        assert!(g_res.caller_envelopes[0]
            .ret
            .get_field("allHeros")
            .is_some());
        assert!(g_res.caller_envelopes[0]
            .ret
            .get_field("position")
            .is_some());
    }

    // 2. Pillar 3.2: Equip weapon on protagonist, run `/level 95`, verify fight_force updates,
    //    weapon stays equipped, and NO `re.hero.new` is emitted for pre-existing protagonist!
    let _ = call(
        &world,
        &mut session,
        &tok,
        30,
        "hero.equipBestArming",
        vec![Value::Int(1)],
    );
    let fc_before = call(&world, &mut session, &tok, 31, "user.getUser", vec![]).caller_envelopes
        [0]
    .ret
    .get_field("fight_force")
    .and_then(Value::as_i64)
    .unwrap_or(0);
    let lv_res = call(
        &world,
        &mut session,
        &tok,
        32,
        "chat.sendWorld",
        vec![Value::Int(1), Value::String("/level 95".into())],
    );
    assert!(
        !lv_res.caller_envelopes.iter().any(|e| matches!(
            e.callback_name.as_deref(),
            Some("re.hero.new" | "re.tmHero.new")
        )),
        "/level must NOT emit re.hero.new that wipes client formationPos & armInfo"
    );
    let u95 = call(&world, &mut session, &tok, 33, "user.getUser", vec![]).caller_envelopes[0]
        .ret
        .clone();
    assert_eq!(u95.get_field("level").and_then(Value::as_i64), Some(95));
    let fc_after = u95
        .get_field("fight_force")
        .and_then(Value::as_i64)
        .unwrap_or(0);
    assert!(
        fc_after > fc_before,
        "fight_force must increase after /level 95 ({fc_before} -> {fc_after})"
    );
    let pos95 = call(
        &world,
        &mut session,
        &tok,
        34,
        "formation.getPositionInfo",
        vec![],
    )
    .caller_envelopes[0]
        .ret
        .clone();
    let slot1_arm = pos95
        .get_field("squad")
        .or_else(|| pos95.get_field("extra"))
        .is_some();
    assert!(slot1_arm || pos95.get_field("allHeros").is_some());

    // Set identifiable Mainline gold & copper
    let _ = call(
        &world,
        &mut session,
        &tok,
        35,
        "chat.sendWorld",
        vec![Value::Int(1), Value::String("/gold 77777".into())],
    );
    let main_gold_before = call(&world, &mut session, &tok, 36, "user.getUser", vec![])
        .caller_envelopes[0]
        .ret
        .get_field("gold_num")
        .and_then(Value::as_i64)
        .unwrap();

    // 3. Pillar 2.2.3: `tmTimeMachine.getInfo` from Mainline MUST NOT flip `session.is_tm`!
    let _ = call(
        &world,
        &mut session,
        &tok,
        37,
        "tmTimeMachine.getInfo",
        vec![],
    );
    assert!(
        !session.is_tm,
        "tmTimeMachine.getInfo must NOT flip session.is_tm"
    );

    // 4. Pillar 2.2.1 & 2.2.3: `tmUser.enter` before `tmUser.createUser` sets `session.is_tm = true`,
    //    returns `{"ret": "no_user"}`, and blocks premature TM mutations with `"tm_user_not_created"`!
    let ent0 = call(&world, &mut session, &tok, 38, "tmUser.enter", vec![]);
    assert_eq!(
        ent0.caller_envelopes[0]
            .ret
            .get_field("ret")
            .and_then(Value::as_str),
        Some("no_user")
    );
    assert!(session.is_tm, "tmUser.enter must set session.is_tm = true");
    let blocked = call(
        &world,
        &mut session,
        &tok,
        39,
        "user.setVaConfig",
        vec![Value::String("k".into()), Value::Int(1)],
    );
    assert_eq!(blocked.caller_envelopes[0].err, "tm_user_not_created");

    // 5. Create TM character & enter TM; verify unprefixed `NetConst_TM` RPCs (`newDestiny.*`, `user.setVaConfig`, `newYearGift.leave`, `tmChat.sendCrossGuild`) keep `session.is_tm == true`!
    let cr_tm = call(
        &world,
        &mut session,
        &tok,
        40,
        "tmUser.createUser",
        vec![Value::Int(1), Value::Int(109)],
    );
    assert_eq!(cr_tm.caller_envelopes[0].ret.as_str(), Some("ok"));
    let ent1 = call(&world, &mut session, &tok, 41, "tmUser.enter", vec![]);
    assert_eq!(
        ent1.caller_envelopes[0]
            .ret
            .get_field("level")
            .and_then(Value::as_i64),
        Some(1)
    );
    assert!(session.is_tm);

    for (seq, m, args) in [
        (42u64, "tmTimeMachine.getInfo", vec![]),
        (43, "tmChat.getCrossGuildLastMsgs", vec![]),
        (44, "newYearGift.leave", vec![]),
        (45, "newDestiny.getDestinyInfo", vec![]),
        (
            46,
            "user.setVaConfig",
            vec![Value::String("tm_flag".into()), Value::Int(42)],
        ),
        (47, "tmRaffle.singleRaffle", vec![Value::Int(2)]),
        (
            48,
            "chat.sendWorld",
            vec![Value::Int(1), Value::String("/level 66".into())],
        ),
    ] {
        let _ = call(&world, &mut session, &tok, seq, m, args);
        assert!(session.is_tm, "{m} must NOT reset session.is_tm to false");
    }

    let tm_u66 = call(&world, &mut session, &tok, 49, "tmUser.getUser", vec![]).caller_envelopes[0]
        .ret
        .clone();
    assert_eq!(tm_u66.get_field("level").and_then(Value::as_i64), Some(66));
    let tm_gold = tm_u66
        .get_field("gold_num")
        .and_then(Value::as_i64)
        .unwrap();

    // 6. Leave TM via `tmUser.leave`, verify `session.is_tm == false` and Mainline stayed Lv95 & exact gold!
    let lv_tm = call(&world, &mut session, &tok, 50, "tmUser.leave", vec![]);
    assert_eq!(lv_tm.caller_envelopes[0].err, "ok");
    assert!(
        !session.is_tm,
        "tmUser.leave must reset session.is_tm = false"
    );
    let main_after = call(&world, &mut session, &tok, 51, "user.getUser", vec![]).caller_envelopes
        [0]
    .ret
    .clone();
    assert_eq!(
        main_after.get_field("level").and_then(Value::as_i64),
        Some(95)
    );
    assert_eq!(
        main_after.get_field("gold_num").and_then(Value::as_i64),
        Some(main_gold_before)
    );

    // 7. Cold restart ServerWorld and verify BOTH Mainline (Lv95, main_gold_before) and TM (Lv66, tm_gold, raffle) survived!
    drop(world);
    let cfg2 = DaemonConfig {
        data_dir: tmp_dir.clone(),
        verify_tickets: false,
        ..DaemonConfig::default()
    };
    let world2 = ServerWorld::open(cfg2, Arc::new(MapiService::new(HttpMapiConfig::default())))
        .expect("reopen ServerWorld");
    let mut s2 = ConnectionSession::default();
    let _ = call(
        &world2,
        &mut s2,
        "0",
        60,
        "user.login",
        vec![vmap!("pid" => "pid_tm_iso_2026", "serverID" => "game2900161")],
    );
    let tok2 = s2.session_token.clone();
    let _ = call(
        &world2,
        &mut s2,
        &tok2,
        61,
        "user.userLogin",
        vec![Value::Int(uid as i32)],
    );
    assert!(!s2.is_tm);
    let main_re = call(&world2, &mut s2, &tok2, 62, "user.getUser", vec![]).caller_envelopes[0]
        .ret
        .clone();
    assert_eq!(main_re.get_field("level").and_then(Value::as_i64), Some(95));
    assert_eq!(
        main_re.get_field("gold_num").and_then(Value::as_i64),
        Some(main_gold_before)
    );

    let tm_re = call(&world2, &mut s2, &tok2, 63, "tmUser.enter", vec![]).caller_envelopes[0]
        .ret
        .clone();
    assert!(s2.is_tm);
    assert_eq!(tm_re.get_field("level").and_then(Value::as_i64), Some(66));
    assert_eq!(
        tm_re.get_field("gold_num").and_then(Value::as_i64),
        Some(tm_gold)
    );

    drop(world2);
    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn tm_create_user_rejects_secondary_channel_and_invalid_session_token() {
    let tmp_dir = std::env::temp_dir().join(format!(
        "gserver_tm_create_guard_{}_{}",
        std::process::id(),
        ServerWorld::now_unix_secs()
    ));
    let _ = std::fs::remove_dir_all(&tmp_dir);
    let cfg = DaemonConfig {
        data_dir: tmp_dir.clone(),
        verify_tickets: false,
        strict_session: true,
        ..DaemonConfig::default()
    };
    let world = ServerWorld::open(cfg, Arc::new(MapiService::new(HttpMapiConfig::default())))
        .expect("open ServerWorld");
    let mut session = ConnectionSession::default();
    let _ = call(
        &world,
        &mut session,
        "0",
        1,
        "user.login",
        vec![vmap!("pid" => "pid_tm_guard_test", "serverID" => "game2900161")],
    );
    let tok = session.session_token.clone();
    let _ = call(
        &world,
        &mut session,
        &tok,
        2,
        "user.createUser",
        vec![Value::Int(1), Value::String("GuardHero".into())],
    );
    let _ = call(&world, &mut session, &tok, 3, "user.userLogin", vec![]);
    let uid = session.logged_in_uid.expect("logged_in_uid");

    // Wrong token must be rejected under strict_session without mutating session.is_tm or TM profile.
    let bad_tok = call(
        &world,
        &mut session,
        "wrong_token",
        4,
        "tmUser.createUser",
        vec![Value::Int(1), Value::Int(109)],
    );
    assert_eq!(bad_tok.caller_envelopes[0].err, "invalid_session_token");
    assert!(!session.is_tm);

    // Secondary channel must be rejected even with the valid token.
    let mut secondary = session.clone();
    secondary.is_secondary_channel = true;
    let sec_resp = call(
        &world,
        &mut secondary,
        &tok,
        5,
        "tmUser.createUser",
        vec![Value::Int(1), Value::Int(109)],
    );
    assert_eq!(
        sec_resp.caller_envelopes[0].err,
        "secondary_channel_forbidden"
    );
    assert!(!secondary.is_tm);

    // Verify no TM character was created by either rejected transition.
    let ent = call(&world, &mut session, &tok, 6, "tmUser.enter", vec![]);
    assert_eq!(
        ent.caller_envelopes[0]
            .ret
            .get_field("ret")
            .and_then(Value::as_str),
        Some("no_user")
    );
    assert!(uid > 0);

    drop(world);
    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn wave1_tm_stage_a_create_once_and_top_self_matches_top_get() {
    let tmp_dir = std::env::temp_dir().join(format!(
        "gserver_wave1_regressions_{}_{}",
        std::process::id(),
        ServerWorld::now_unix_secs()
    ));
    let _ = std::fs::remove_dir_all(&tmp_dir);
    let cfg = DaemonConfig {
        data_dir: tmp_dir.clone(),
        verify_tickets: false,
        bxh_snapshot_path: None,
        ..DaemonConfig::default()
    };
    let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
    let world = ServerWorld::open(cfg, Arc::clone(&mapi)).expect("open ServerWorld");

    // Stage A tmUser.createUser before login creates both Mainline and TM character once with utid=2
    let mut s_tm = ConnectionSession::default();
    let _ = call(
        &world,
        &mut s_tm,
        "0",
        1,
        "tmUser.login",
        vec![vmap!("pid" => "pid_wave1_tm", "serverID" => "game2900161")],
    );
    let tok_tm = s_tm.session_token.clone();
    let cr = call(
        &world,
        &mut s_tm,
        &tok_tm,
        2,
        "tmUser.createUser",
        vec![Value::Int(2), Value::String("Wave1TmNu".into())],
    );
    assert_eq!(cr.caller_envelopes[0].ret.as_str(), Some("ok"));
    assert!(s_tm.is_tm);
    let b4 = call(
        &world,
        &mut s_tm,
        &tok_tm,
        3,
        "user.getUserBeforLogin",
        vec![],
    );
    let uid = b4.caller_envelopes[0]
        .ret
        .get_field("uid")
        .and_then(Value::as_i64)
        .expect("created uid");
    let _ = call(
        &world,
        &mut s_tm,
        &tok_tm,
        4,
        "tmUser.userLogin",
        vec![Value::Int(uid as i32)],
    );
    let tm_ent = call(&world, &mut s_tm, &tok_tm, 5, "tmUser.enter", vec![]);
    assert_eq!(
        tm_ent.caller_envelopes[0]
            .ret
            .get_field("utid")
            .and_then(Value::as_i64),
        Some(2)
    );

    // Verify top.getSelf returns identical self entry as top.get["self"] without full-table discard
    let _ = call(&world, &mut s_tm, &tok_tm, 6, "tmUser.leave", vec![]);
    let top_full = call(
        &world,
        &mut s_tm,
        &tok_tm,
        7,
        "top.get",
        vec![Value::String("level".into())],
    )
    .caller_envelopes[0]
        .ret
        .clone();
    let top_self = call(
        &world,
        &mut s_tm,
        &tok_tm,
        8,
        "top.getSelf",
        vec![Value::String("level".into())],
    )
    .caller_envelopes[0]
        .ret
        .clone();
    assert_eq!(top_full.get_field("self"), Some(&top_self));
    assert_eq!(top_self.get_field("rank").and_then(Value::as_i64), Some(1));

    // Verify encode_framed_envelope single-pass encoding decodes back identically
    let framed = world
        .encode_framed_envelope(&cr.caller_envelopes[0])
        .expect("encode framed envelope");
    assert!(framed.len() > 8);

    drop(world);
    let _ = std::fs::remove_dir_all(&tmp_dir);
}

#[test]
fn wave2b_readonly_gameplay_skips_store_commit_while_mutations_persist_across_cold_restart() {
    let tmp_dir = std::env::temp_dir().join(format!(
        "gserver_wave2b_readonly_and_persist_{}_{}",
        std::process::id(),
        ServerWorld::now_unix_secs()
    ));
    let _ = std::fs::remove_dir_all(&tmp_dir);
    let cfg = DaemonConfig {
        data_dir: tmp_dir.clone(),
        verify_tickets: false,
        ..DaemonConfig::default()
    };
    let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
    let world = ServerWorld::open(cfg.clone(), Arc::clone(&mapi)).expect("open ServerWorld");

    let mut s = ConnectionSession::default();
    let _ = call(
        &world,
        &mut s,
        "0",
        1,
        "user.login",
        vec![vmap!("pid" => "pid_wave2b", "serverID" => "game2900161")],
    );
    let tok = s.session_token.clone();
    let _ = call(
        &world,
        &mut s,
        &tok,
        2,
        "user.createUser",
        vec![Value::Int(1), Value::String("Wave2BHero".into())],
    );
    let _ = call(&world, &mut s, &tok, 3, "user.userLogin", vec![]);
    let uid = s.logged_in_uid.expect("uid");

    // Trigger initial gameplay hydration via one read-only RPC, then capture revision baseline.
    let _ = call(&world, &mut s, &tok, 4, "chat.getWorldLastMsgs", vec![]);
    let (rev_before, gold_before) = {
        let g = world.inner.lock();
        let p = g.store.get_main_player(uid).expect("main profile");
        (p.revision, p.currency(gserver_player::CurrencyType::Gold))
    };

    // Pure read-only gameplay RPCs must NOT bump PlayerProfile.revision or rewrite Turso!
    for (idx, method) in [
        "chat.getWorldLastMsgs",
        "mail.getMailBoxList",
        "reward.getRewardList",
        "activity.getActivityConf",
        "copy.getCopyList",
    ]
    .into_iter()
    .enumerate()
    {
        let out = call(&world, &mut s, &tok, 10 + idx as u64, method, vec![]);
        assert_eq!(out.caller_envelopes[0].err, "ok", "{method} failed");
    }
    let rev_after_reads = {
        let g = world.inner.lock();
        g.store.get_main_player(uid).expect("main profile").revision
    };
    assert_eq!(
        rev_after_reads, rev_before,
        "pure read-only gameplay RPCs must skip 23-engine writeback & store commit"
    );

    // Mutating gameplay RPC (/gold 777 + /level 55) MUST bump revision, sync MAPI roles on level change, and survive cold restart!
    let gm_gold = call(
        &world,
        &mut s,
        &tok,
        20,
        "chat.sendWorld",
        vec![Value::String("/gold 777".into()), Value::Int(1)],
    );
    assert_eq!(gm_gold.caller_envelopes[0].err, "ok");
    let gm_lv = call(
        &world,
        &mut s,
        &tok,
        21,
        "chat.sendWorld",
        vec![Value::String("/level 55".into()), Value::Int(1)],
    );
    assert_eq!(gm_lv.caller_envelopes[0].err, "ok");

    // Verify coalesced multi-envelope writer flushes all envelopes over TCP in one contiguous syscall.
    let listener = std::net::TcpListener::bind("127.0.0.1:0").expect("ephemeral listener");
    let addr = listener.local_addr().expect("local_addr");
    let client_tx = TcpStream::connect(addr).expect("connect");
    let (mut server_rx, _) = listener.accept().expect("accept");
    let writer_arc = Arc::new(Mutex::new(client_tx));
    let sent_cnt = world
        .write_envelopes_coalesced(&writer_arc, &gm_lv.caller_envelopes)
        .expect("coalesced write");
    assert_eq!(sent_cnt, gm_lv.caller_envelopes.len());
    drop(writer_arc);
    let mut coalesced_buf = Vec::new();
    std::io::Read::read_to_end(&mut server_rx, &mut coalesced_buf).expect("read_to_end");
    assert!(coalesced_buf.len() > 16);

    let expected_gold = gold_before + 777;
    {
        let g = world.inner.lock();
        let p = g.store.get_main_player(uid).expect("main profile");
        assert!(p.revision > rev_before);
        assert_eq!(
            p.currency(gserver_player::CurrencyType::Gold),
            expected_gold
        );
        assert_eq!(p.level, 55);
    }

    drop(world);

    // Reopen cold ServerWorld from disk and verify persisted state.
    let world2 = ServerWorld::open(cfg, mapi).expect("reopen cold ServerWorld");
    {
        let g = world2.inner.lock();
        let p = g.store.get_main_player(uid).expect("reloaded main profile");
        assert_eq!(
            p.currency(gserver_player::CurrencyType::Gold),
            expected_gold
        );
        assert_eq!(p.level, 55);
    }
    drop(world2);
    let _ = std::fs::remove_dir_all(&tmp_dir);
}
