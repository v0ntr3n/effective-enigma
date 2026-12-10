use crate::chat_gm::ChatErrorCode;
use crate::mail::RewardEntry;
use crate::player::PlayerState;
use crate::protocol::{rpc, DtoValue, RpcRequest};

use super::GameplayEngine;

fn mk_req(method: &str, args: Vec<DtoValue>) -> RpcRequest {
    RpcRequest::new(method, args, 1)
}

#[test]
fn engine_isolates_mainline_and_tm_players_raffle_shop_and_tasks() {
    let mut engine = GameplayEngine::new(12_345);
    let uid = 10_001u64;
    let now_ts = 1_780_000_000u64;

    let mut main_p = PlayerState::new(uid, "MainHero", 1);
    main_p.level = 120;
    main_p.gold = 80_000;
    main_p.copper = 5_000_000;
    engine.register_player(main_p);

    let mut tm_p = PlayerState::new_tm(uid, "MainHero", 1);
    tm_p.level = 1;
    tm_p.gold = 10_000;
    tm_p.copper = 200_000;
    engine.register_player(tm_p);

    assert_eq!(engine.players[&uid].level, 120);
    assert_eq!(engine.tm_players[&uid].level, 1);

    // TM multi-raffle spends TM gold and advances TM raffle + TM daily task ONLY
    let tm_draw = engine.dispatch_in_realm(
        uid,
        true,
        &mk_req("tmRaffle.multiRaffle", vec![DtoValue::from(2u32)]),
        now_ts,
    );
    assert_eq!(tm_draw.response.err, "ok");
    assert_eq!(
        engine.players[&uid].gold, 80_000,
        "Mainline gold must stay untouched"
    );
    assert!(
        engine.tm_players[&uid].gold < 10_000,
        "TM gold must be spent"
    );
    assert!(tm_draw
        .client_pushes
        .iter()
        .all(|p| p.callback_name != "user.updateUser"));

    let main_raffle_info =
        engine.dispatch_in_realm(uid, false, &mk_req("raffle.getInfo", vec![]), now_ts);
    let tm_raffle_info =
        engine.dispatch_in_realm(uid, true, &mk_req("tmRaffle.getInfo", vec![]), now_ts);
    assert_ne!(
        main_raffle_info.response.ret, tm_raffle_info.response.ret,
        "Mainline and TM raffle pity/state must be strictly isolated"
    );

    let main_dt =
        engine.dispatch_in_realm(uid, false, &mk_req("dailytask.getInfo", vec![]), now_ts);
    let tm_dt = engine.dispatch_in_realm(uid, true, &mk_req("tmDailytask.getInfo", vec![]), now_ts);
    assert_ne!(
        main_dt.response.ret, tm_dt.response.ret,
        "Mainline and TM daily task progress must be strictly isolated"
    );
}

#[test]
fn dota_pass_elite_and_purgatory_respect_is_win_false_and_strict_routes_resolve() {
    let mut engine = GameplayEngine::new(99);
    let uid = 10_002u64;
    let now_ts = 1_780_000_000u64;
    let mut p = PlayerState::new(uid, "TowerTester", 1);
    p.level = 120;
    p.gold = 50_000;
    engine.register_player(p);

    // Advance normal layer 1 so elite/purgatory can be tested, then pass is_win = false to passElite
    let _ = engine.dispatch(
        uid,
        &mk_req("dota.attack", vec![DtoValue::from(1u32)]),
        now_ts,
    );
    let _ = engine.dispatch(
        uid,
        &mk_req(
            "dota.pass",
            vec![DtoValue::from(1u32), DtoValue::from(true)],
        ),
        now_ts,
    );
    let gold_before = engine.players[&uid].gold;
    let tower_before = engine.players[&uid].tower_num;

    let no_pending = engine.dispatch(
        uid,
        &mk_req(
            "dota.passElite",
            vec![DtoValue::from(1u32), DtoValue::from(true)],
        ),
        now_ts,
    );
    assert_eq!(no_pending.response.err, "no_pending_battle");

    let _ = engine.dispatch(
        uid,
        &mk_req("dota.attackElite", vec![DtoValue::from(1u32)]),
        now_ts,
    );
    let elite_lose = engine.dispatch(
        uid,
        &mk_req(
            "dota.passElite",
            vec![DtoValue::from(1u32), DtoValue::from(false)],
        ),
        now_ts,
    );
    assert_eq!(elite_lose.response.err, "ok");
    assert_eq!(engine.players[&uid].gold, gold_before);
    assert_eq!(
        engine.players[&uid].tower_num, tower_before,
        "failed dota.passElite must not award tower coins"
    );
    assert_eq!(
        engine
            .dota_tower
            .get_info(uid)
            .get("elite_max_layer")
            .and_then(DtoValue::as_u32),
        Some(0)
    );

    let _ = engine.dispatch(
        uid,
        &mk_req("purgatory.attack", vec![DtoValue::from(1u32)]),
        now_ts,
    );
    let purg_lose = engine.dispatch(
        uid,
        &mk_req(
            "purgatory.pass",
            vec![DtoValue::from(1u32), DtoValue::from(false)],
        ),
        now_ts,
    );
    assert_eq!(purg_lose.response.err, "ok");
    assert_eq!(
        engine
            .dota_tower
            .get_info(uid)
            .get("purgatory_max_layer")
            .and_then(DtoValue::as_u32),
        Some(0)
    );

    // Verify strict-rpc routes do not return `unsupported_method`
    for (m, args) in [
        ("copy_daily.oneKeySweep", vec![]),
        ("tmCopyDaily.oneKeySweep", vec![]),
        ("devilCopy.quickAttack", vec![DtoValue::from(1u32)]),
        ("soaringCopy.quickAttack", vec![DtoValue::from(1u32)]),
    ] {
        let out = engine.dispatch(uid, &mk_req(m, args), now_ts);
        assert_ne!(
            out.response.err, "unsupported_method",
            "route {m} must be wired"
        );
    }
}

#[test]
fn mail_get_mail_detail_resolves_top_level_array_for_main_and_tm_mailboxes() {
    let mut engine = GameplayEngine::new(2026);
    let uid = 20_001u64;
    let now_ts = 1_780_000_100u64;
    engine.register_player(PlayerState::new(uid, "MailReader", 1));
    engine.register_player(PlayerState::new_tm(uid, "MailReader", 1));

    let (m_main, _, _) = engine.mail_center.send_system_mail(
        uid,
        0,
        "Main Subject",
        "Main Secret Body",
        vec![RewardEntry::Gold(100)],
        now_ts,
    );
    let (m_tm, _, _) = engine.mail_center.send_tm_system_mail(
        uid,
        0,
        "TM Subject",
        "TM Secret Body",
        vec![RewardEntry::Gold(200)],
        now_ts,
    );

    let d_main = engine.dispatch(
        uid,
        &mk_req("mail.getMailDetail", vec![DtoValue::from(m_main.mid)]),
        now_ts,
    );
    assert_eq!(d_main.response.err, "ok");
    assert_eq!(
        d_main.response.ret.get("mid").and_then(DtoValue::as_u64),
        Some(m_main.mid)
    );
    assert_eq!(
        d_main
            .response
            .ret
            .get("subject")
            .and_then(DtoValue::as_str),
        Some("Main Subject")
    );
    assert_eq!(
        d_main
            .response
            .ret
            .get("content")
            .and_then(DtoValue::as_str),
        Some("Main Secret Body")
    );

    let d_tm = engine.dispatch_in_realm(
        uid,
        true,
        &mk_req("tmMail.getMailDetail", vec![DtoValue::from(m_tm.mid)]),
        now_ts,
    );
    assert_eq!(d_tm.response.err, "ok");
    assert_eq!(
        d_tm.response.ret.get("mid").and_then(DtoValue::as_u64),
        Some(m_tm.mid)
    );
    assert_eq!(
        d_tm.response.ret.get("content").and_then(DtoValue::as_str),
        Some("TM Secret Body")
    );

    let d_missing = engine.dispatch(
        uid,
        &mk_req("mail.getMailDetail", vec![DtoValue::from(999_999u64)]),
        now_ts,
    );
    assert_eq!(
        d_missing.response.ret.get("mid").and_then(DtoValue::as_u64),
        Some(999_999)
    );
    assert_eq!(
        d_missing
            .response
            .ret
            .get("content")
            .and_then(DtoValue::as_str),
        Some("")
    );
}

#[test]
fn guild_chat_filters_recipients_to_same_guild_id_and_rejects_unguilded_sender() {
    let mut engine = GameplayEngine::new(2027);
    let now_ts = 1_780_000_200u64;

    let mut p1 = PlayerState::new(30_001, "GuildA_1", 1);
    p1.guild_id = 777;
    p1.guild_name = "Alpha".to_owned();

    let mut p2 = PlayerState::new(30_002, "GuildA_2", 1);
    p2.guild_id = 777;
    p2.guild_name = "Alpha".to_owned();

    let mut p3 = PlayerState::new(30_003, "GuildB_1", 1);
    p3.guild_id = 888;
    p3.guild_name = "Beta".to_owned();

    let p4 = PlayerState::new(30_004, "SoloPlayer", 1);

    for p in [p1, p2, p3, p4] {
        engine.register_player(p);
    }

    let sent = engine.dispatch(
        30_001,
        &mk_req(
            rpc::CHAT_SEND_GUILD,
            vec![DtoValue::from(1), DtoValue::from("Hello Guild 777!")],
        ),
        now_ts,
    );
    assert_eq!(sent.response.err, "ok");
    assert_eq!(
        sent.response
            .ret
            .get("error_code")
            .and_then(DtoValue::as_u32),
        Some(ChatErrorCode::Succ as u32)
    );
    let peer_uids: Vec<u64> = sent.peer_pushes.iter().map(|(u, _)| *u).collect();
    assert_eq!(
        peer_uids,
        vec![30_002],
        "guild chat must only push to online members of same guild_id"
    );

    let unguilded = engine.dispatch(
        30_004,
        &mk_req(
            rpc::CHAT_SEND_GUILD,
            vec![DtoValue::from(1), DtoValue::from("Can I talk?")],
        ),
        now_ts,
    );
    assert_eq!(
        unguilded
            .response
            .ret
            .get("error_code")
            .and_then(DtoValue::as_u32),
        Some(ChatErrorCode::NoTeam as u32)
    );
    assert!(unguilded.peer_pushes.is_empty());
}

#[test]
fn batch_copy_reset_atk_rolls_back_without_cloning_whole_copy_engine() {
    let mut engine = GameplayEngine::new(2028);
    let now_ts = 1_780_000_300u64;
    let mut p = PlayerState::new(40_001, "BatchResetHero", 1);
    p.gold = 35; // enough for 1st reset (20g), not enough for 2nd reset (20g)
    engine.register_player(p);

    let batch = DtoValue::array([
        DtoValue::array([DtoValue::from(1001u32), DtoValue::from(100_101u32)]),
        DtoValue::array([DtoValue::from(1001u32), DtoValue::from(100_102u32)]),
    ]);
    let out_low_gold = engine.dispatch(
        40_001,
        &mk_req(rpc::COPY_ONE_KEY_RESET_ATK, vec![batch]),
        now_ts,
    );
    assert_eq!(out_low_gold.response.err, "not_enough_gold");
    assert_eq!(engine.players[&40_001].gold, 35);
    let ch_dto = engine.copy.get_chapter(40_001, 1001);
    assert!(ch_dto
        .get("va_copy_info")
        .and_then(DtoValue::as_map)
        .unwrap()
        .is_empty());

    engine.players.get_mut(&40_001).unwrap().gold = 100;
    let bad_batch = DtoValue::array([
        DtoValue::array([DtoValue::from(1001u32), DtoValue::from(100_101u32)]),
        DtoValue::array([DtoValue::from(1001u32), DtoValue::from(999_999u32)]),
    ]);
    let out_bad_stage = engine.dispatch(
        40_001,
        &mk_req(rpc::COPY_ONE_KEY_RESET_ATK, vec![bad_batch]),
        now_ts,
    );
    assert_eq!(out_bad_stage.response.err, "invalid_copy_stage");
    assert_eq!(engine.players[&40_001].gold, 100);

    let ok_batch = DtoValue::array([
        DtoValue::array([DtoValue::from(1001u32), DtoValue::from(100_101u32)]),
        DtoValue::array([DtoValue::from(1001u32), DtoValue::from(100_102u32)]),
    ]);
    let out_ok = engine.dispatch(
        40_001,
        &mk_req(rpc::COPY_ONE_KEY_RESET_ATK, vec![ok_batch]),
        now_ts,
    );
    assert_eq!(out_ok.response.err, "ok");
    assert_eq!(engine.players[&40_001].gold, 60);
}

#[test]
fn daily_tasks_credit_auto_raffle_shop_pills_discover_and_godarm() {
    let mut engine = GameplayEngine::new(2026);
    let uid = 50_001u64;
    let now_ts = 1_780_000_200u64;
    let mut p = PlayerState::new(uid, "DailyTester", 1);
    p.level = 80;
    p.vip = 16;
    p.gold = 100_000;
    p.copper = 1_000_000;
    engine.register_player(p);

    // 1. `raffle.autoRaffle` pulls all 5 daily free warrior draws -> Task 8 gets +5 (completes target 3)
    let auto_r = engine.dispatch(uid, &mk_req(rpc::RAFFLE_AUTO, vec![]), now_ts);
    assert_eq!(auto_r.response.err, "ok");

    // 2. Shop type 8 offer id=1 (22102 Thể Lực Đơn) & id=2 (22202 Hoạt Lực Đơn) -> Tasks 10 & 11
    let buy_stam = engine.dispatch(
        uid,
        &mk_req(
            rpc::SHOP_BUY,
            vec![
                DtoValue::from(8u32),
                DtoValue::from(""),
                DtoValue::from(1u32),
                DtoValue::from(1u32),
                DtoValue::from(5u32),
            ],
        ),
        now_ts,
    );
    assert_eq!(buy_stam.response.err, "ok");
    let buy_ener = engine.dispatch(
        uid,
        &mk_req(
            rpc::SHOP_BUY,
            vec![
                DtoValue::from(8u32),
                DtoValue::from(""),
                DtoValue::from(2u32),
                DtoValue::from(2u32),
                DtoValue::from(5u32),
            ],
        ),
        now_ts,
    );
    assert_eq!(buy_ener.response.err, "ok");

    // 3. `discover.attack` credits Tasks 3, 14, 19, 31
    let disc = engine.dispatch(
        uid,
        &mk_req("discover.attack", vec![DtoValue::from(1u32)]),
        now_ts,
    );
    assert_eq!(disc.response.err, "ok");

    // 4. `godarmRaffle.singleRaffle` credits Task 33
    let gar = engine.dispatch(uid, &mk_req("godarmRaffle.singleRaffle", vec![]), now_ts);
    assert_eq!(gar.response.err, "ok");

    let info = engine
        .dispatch(uid, &mk_req("dailytask.getInfo", vec![]), now_ts)
        .response
        .ret;
    let dt_map = info.get("dailytask").and_then(DtoValue::as_map).unwrap();
    let num_of = |tid: &str| {
        dt_map
            .get(tid)
            .and_then(|v| v.get("num"))
            .and_then(DtoValue::as_u32)
    };
    let status_of = |tid: &str| {
        dt_map
            .get(tid)
            .and_then(|v| v.get("task_status"))
            .and_then(DtoValue::as_u32)
    };
    assert_eq!(num_of("8"), Some(5));
    assert_eq!(status_of("8"), Some(3)); // STATUS_CAN_SUBMIT
    assert_eq!(num_of("10"), Some(5));
    assert_eq!(status_of("10"), Some(3));
    assert_eq!(num_of("11"), Some(5));
    assert_eq!(status_of("11"), Some(3));
    assert_eq!(num_of("14"), Some(1));
    assert_eq!(num_of("19"), Some(1));
    assert_eq!(num_of("31"), Some(1));
    assert_eq!(num_of("33"), Some(1));
    assert_eq!(status_of("33"), Some(3));
    assert!(dt_map.contains_key("42"));
    assert!(dt_map.contains_key("46"));
}
