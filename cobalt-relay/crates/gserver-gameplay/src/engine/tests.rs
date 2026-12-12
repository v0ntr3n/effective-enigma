use crate::chat_gm::ChatErrorCode;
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
