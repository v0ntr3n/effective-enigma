use crate::battle_copy::{simulate_battle, CombatUnit};
use crate::chat_gm::{parse_gm_command, ChatErrorCode, GmCommand, GmParseError};
use crate::engine::GameplayEngine;
use crate::mail::RewardEntry;
use crate::player::PlayerState;
use crate::protocol::{decode_amf3, push, rpc, DtoValue, RpcRequest};
const NOW: u64 = 1_795_500_500;
fn make_engine_with_two_players() -> GameplayEngine {
    let mut eng = GameplayEngine::new(42);
    let mut p1 = PlayerState::new(1001, "ChuaCongA", 106);
    p1.gold = 10_000;
    p1.copper = 500_000;
    let mut p2 = PlayerState::new(1002, "ChuaCongB", 203);
    p2.level = 50;
    p2.vip = 5;
    eng.register_player(p1);
    eng.register_player(p2);
    eng
}
#[test]
fn test_07_town_enter_and_peer_add_broadcast() {
    let mut eng = make_engine_with_two_players();
    let r1 = eng.dispatch(
        1001,
        &RpcRequest::new(rpc::CITY_ENTER, vec![DtoValue::from(1u32)], 10),
        NOW,
    );
    assert_eq!(r1.response.err, "ok");
    assert!(r1.peer_pushes.is_empty());
    let r2 = eng.dispatch(
        1002,
        &RpcRequest::new(rpc::CITY_ENTER, vec![DtoValue::from(1u32)], 11),
        NOW,
    );
    assert_eq!(r2.response.err, "ok");
    assert_eq!(r2.peer_pushes.len(), 1);
    assert_eq!(r2.peer_pushes[0].0, 1001);
    assert_eq!(r2.peer_pushes[0].1.callback_name, push::TOWN_ADD_PLAYER);
    let list = r2
        .response
        .ret
        .get("enter_list")
        .and_then(DtoValue::as_array)
        .unwrap();
    assert_eq!(list.len(), 2);
}
#[test]
fn test_08_royalcity_move_clamps_bounds_and_sets_direction() {
    let mut eng = make_engine_with_two_players();
    eng.dispatch(1001, &RpcRequest::new(rpc::ROYALCITY_ENTER, vec![], 1), NOW);
    eng.dispatch(1002, &RpcRequest::new(rpc::ROYALCITY_ENTER, vec![], 2), NOW);
    let mv1 = eng.dispatch(
        1001,
        &RpcRequest::new(
            rpc::ROYALCITY_MOVE,
            vec![DtoValue::from(9999), DtoValue::from(999)],
            3,
        ),
        NOW,
    );
    assert_eq!(
        mv1.response.ret.get("x").and_then(DtoValue::as_i64),
        Some(2770)
    );
    assert_eq!(
        mv1.response.ret.get("y").and_then(DtoValue::as_i64),
        Some(342)
    );
    assert_eq!(
        mv1.response.ret.get("dir").and_then(DtoValue::as_i64),
        Some(1)
    );
    assert_eq!(mv1.peer_pushes[0].1.callback_name, push::TOWN_MOVE);
    let mv2 = eng.dispatch(
        1001,
        &RpcRequest::new(
            rpc::ROYALCITY_MOVE,
            vec![DtoValue::from(-20), DtoValue::from(-5)],
            4,
        ),
        NOW,
    );
    assert_eq!(
        mv2.response.ret.get("x").and_then(DtoValue::as_i64),
        Some(50)
    );
    assert_eq!(
        mv2.response.ret.get("y").and_then(DtoValue::as_i64),
        Some(0)
    );
    assert_eq!(
        mv2.response.ret.get("dir").and_then(DtoValue::as_i64),
        Some(-1)
    );
}
#[test]
fn test_13_gm_command_parser_all_variants() {
    assert_eq!(parse_gm_command("/help"), Ok(GmCommand::Help));
    assert_eq!(parse_gm_command("/gold 5000"), Ok(GmCommand::Gold(5000)));
    assert_eq!(
        parse_gm_command("/silver 100000"),
        Ok(GmCommand::Silver(100000))
    );
    assert_eq!(parse_gm_command("/vip 12"), Ok(GmCommand::Vip(12)));
    assert_eq!(parse_gm_command("/level 85"), Ok(GmCommand::Level(85)));
    assert_eq!(
        parse_gm_command("/item 16012 20"),
        Ok(GmCommand::Item {
            tid: 16012,
            qty: 20
        })
    );
    assert_eq!(
        parse_gm_command("/hero 20008"),
        Ok(GmCommand::Hero { htid: 20008 })
    );
    assert_eq!(
        parse_gm_command("/mail 17002 5"),
        Ok(GmCommand::Mail { tid: 17002, qty: 5 })
    );
    assert_eq!(parse_gm_command("/heal"), Ok(GmCommand::Heal));
    assert_eq!(
        parse_gm_command("hello world"),
        Err(GmParseError::NotAGmCommand)
    );
    assert!(matches!(
        parse_gm_command("/unknown"),
        Err(GmParseError::UnknownCommand(_))
    ));
}
#[test]
fn test_17_world_chat_gate_broadcast_and_amf3_last_msgs() {
    let mut eng = make_engine_with_two_players();
    let blocked = eng.dispatch(
        1001,
        &RpcRequest::new(
            rpc::CHAT_SEND_WORLD,
            vec![DtoValue::from(1), DtoValue::from("Hello world!")],
            1,
        ),
        NOW,
    );
    assert_eq!(
        blocked
            .response
            .ret
            .get("error_code")
            .and_then(DtoValue::as_i64),
        Some(ChatErrorCode::NotOpen as i64)
    );
    let sent1 = eng.dispatch(
        1002,
        &RpcRequest::new(
            rpc::CHAT_SEND_WORLD,
            vec![DtoValue::from(1), DtoValue::from("First message")],
            2,
        ),
        NOW,
    );
    assert_eq!(
        sent1
            .response
            .ret
            .get("error_code")
            .and_then(DtoValue::as_i64),
        Some(ChatErrorCode::Succ as i64)
    );
    assert_eq!(sent1.peer_pushes.len(), 1);
    assert_eq!(sent1.peer_pushes[0].0, 1001);
    assert_eq!(sent1.peer_pushes[0].1.callback_name, push::CHAT_GET_MSG);
    eng.dispatch(
        1002,
        &RpcRequest::new(
            rpc::CHAT_SEND_WORLD,
            vec![DtoValue::from(1), DtoValue::from("Second message")],
            3,
        ),
        NOW + 1,
    );
    let hist = eng.dispatch(
        1001,
        &RpcRequest::new(rpc::CHAT_GET_WORLD_LAST, vec![], 4),
        NOW + 2,
    );
    let blobs = hist.response.ret.as_array().unwrap();
    assert_eq!(blobs.len(), 2);
    let newest = decode_amf3(blobs[0].as_bytes().unwrap()).unwrap();
    assert_eq!(
        newest
            .get("message")
            .and_then(|m| m.get("message"))
            .and_then(DtoValue::as_str),
        Some("Second message")
    );
}
#[test]
fn test_19_mail_and_reward_center_idempotent_claim() {
    let mut eng = make_engine_with_two_players();
    let (_, bundle, _) = eng.mail_center.send_system_mail(
        1001,
        5,
        "Arena Daily Settlement",
        "Rank #1 reward",
        vec![
            RewardEntry::Gold(300),
            RewardEntry::Item { tid: 16012, qty: 2 },
        ],
        NOW,
    );
    let rid = bundle.unwrap().rid;
    let list_out = eng.dispatch(
        1001,
        &RpcRequest::new(
            rpc::REWARD_GET_LIST,
            vec![DtoValue::from(0), DtoValue::from(100)],
            1,
        ),
        NOW,
    );
    let rewards = list_out.response.ret.as_array().unwrap();
    assert_eq!(rewards.len(), 1);
    let va_reward = rewards[0]
        .get("va_reward")
        .and_then(DtoValue::as_array)
        .unwrap();
    assert_eq!(va_reward.len(), 2);
    assert_eq!(va_reward[0].as_array().unwrap().len(), 2);
    assert!(va_reward[1].as_map().is_some());
    let gold_before = eng.players[&1001].gold;
    let claim1 = eng.dispatch(
        1001,
        &RpcRequest::new(
            rpc::REWARD_RECEIVE_BY_RID_ARR,
            vec![DtoValue::array([DtoValue::from(rid)])],
            2,
        ),
        NOW,
    );
    assert_eq!(claim1.response.err, "ok");
    assert_eq!(eng.players[&1001].gold, gold_before + 300);
    assert_eq!(eng.players[&1001].bag.count_by_tid(16012), 2);
    let claim2 = eng.dispatch(
        1001,
        &RpcRequest::new(
            rpc::REWARD_RECEIVE_BY_RID_ARR,
            vec![DtoValue::array([DtoValue::from(rid)])],
            3,
        ),
        NOW,
    );
    assert_eq!(claim2.response.err, "reward_not_found_or_claimed");
    let read_all = eng.dispatch(1001, &RpcRequest::new(rpc::MAIL_READ_ALL, vec![], 4), NOW);
    assert_eq!(
        read_all
            .response
            .ret
            .get("read_count")
            .and_then(DtoValue::as_i64),
        Some(1)
    );
}
#[test]
fn test_25_battle_simulator_crash_proof_dto_and_appraisal_50() {
    let p = PlayerState::new(1001, "Hero", 106);
    let t1 = vec![CombatUnit::from_hero(
        p.roster.heroes.values().next().unwrap(),
        0,
    )];
    let t2 = vec![CombatUnit::monster(9001, 5001, 0, 1)];
    let u1 = DtoValue::map([
        ("uid", DtoValue::from(1001u64)),
        ("fight_force", DtoValue::from(5000u64)),
        ("dress_id", DtoValue::from(0u32)),
    ]);
    let u2 = DtoValue::map([
        ("uid", DtoValue::from(0u64)),
        ("fight_force", DtoValue::from(1000u64)),
        ("dress_id", DtoValue::from(0u32)),
    ]);
    let sim = simulate_battle(888, false, &t1, &t2, u1, u2, &[]);
    assert!(sim.is_win);
    assert_eq!(
        sim.appraisal, 50,
        "FightProxy:isSuccessFight requires appraisal == 50"
    );
    assert_eq!(
        sim.server_attack_dto.get("brid").and_then(DtoValue::as_u64),
        Some(888)
    );
    let user_info = sim
        .server_attack_dto
        .get("userInfo")
        .and_then(DtoValue::as_map)
        .expect("FightProxy requires string-keyed Map userInfo");
    assert!(user_info.contains_key("1") && user_info.contains_key("2"));
    assert!(!sim
        .server_attack_dto
        .get("arrSeed")
        .and_then(DtoValue::as_array)
        .unwrap()
        .is_empty());
    let report_decoded = decode_amf3(&sim.to_amf3_report_bytes()).unwrap();
    assert_eq!(
        report_decoded.get("appraisal").and_then(DtoValue::as_u64),
        Some(50)
    );
}
#[test]
fn test_28_arena_challenge_rank_swap_and_defender_refresh_push() {
    let mut eng = make_engine_with_two_players();
    let e1 = eng.dispatch(1001, &RpcRequest::new(rpc::ARENA_ENTER, vec![], 1), NOW);
    let pos1 = e1
        .response
        .ret
        .get("res")
        .and_then(|r| r.get("position"))
        .and_then(DtoValue::as_u64)
        .unwrap();
    assert_eq!(pos1, 16);
    let e2 = eng.dispatch(1002, &RpcRequest::new(rpc::ARENA_ENTER, vec![], 2), NOW);
    let pos2 = e2
        .response
        .ret
        .get("res")
        .and_then(|r| r.get("position"))
        .and_then(DtoValue::as_u64)
        .unwrap();
    assert_eq!(pos2, 17);
    let ch = eng.dispatch(
        1002,
        &RpcRequest::new(
            rpc::ARENA_CHALLENGE,
            vec![
                DtoValue::from(17u32),
                DtoValue::from(16u32),
                DtoValue::from(0u32),
                DtoValue::from("ChuaCongA"),
            ],
            3,
        ),
        NOW,
    );
    assert_eq!(ch.response.err, "ok");
    assert_eq!(
        ch.response.ret.get("position").and_then(DtoValue::as_u64),
        Some(16)
    );
    assert!(ch
        .response
        .ret
        .get("battleRecord")
        .and_then(DtoValue::as_bytes)
        .is_some());
    assert_eq!(ch.peer_pushes.len(), 1);
    assert_eq!(ch.peer_pushes[0].0, 1001);
    assert_eq!(ch.peer_pushes[0].1.callback_name, push::ARENA_DATA_REFRESH);
}
#[test]
fn test_30_non_gm_player_cannot_run_gm_commands() {
    let mut eng = make_engine_with_two_players();
    eng.players.get_mut(&1002).unwrap().gm_enabled = false;
    let gold_before = eng.players[&1002].gold;
    let out = eng.dispatch(
        1002,
        &RpcRequest::new(
            rpc::CHAT_SEND_WORLD,
            vec![DtoValue::from(1), DtoValue::from("/gold 999999")],
            1,
        ),
        NOW,
    );
    assert_eq!(eng.players[&1002].gold, gold_before);
    assert_eq!(
        out.response
            .ret
            .get("error_code")
            .and_then(DtoValue::as_i64),
        Some(ChatErrorCode::Succ as i64)
    );
}
#[test]
fn cb4_engine_buy_rpcs_and_copy_ids_reject_invalid_and_overflow_inputs() {
    let mut eng = make_engine_with_two_players();
    let gold_before = eng.players[&1001].gold;
    for method in [
        "awakeCopy.buyNum",
        "rebel.buyRebelAtkNum",
        "devilCopy.buyAttackTimes",
        "soaringCopy.buyAttackTimes",
    ] {
        for bad_val in [
            DtoValue::from(0i32),
            DtoValue::from(-5i32),
            DtoValue::from("abc"),
            DtoValue::from(1i64 << 32),
            DtoValue::from((1i64 << 32) + 1),
        ] {
            let out = eng.dispatch(1001, &RpcRequest::new(method, vec![bad_val], 11), NOW);
            assert_eq!(
                out.response.err, "invalid_buy_num",
                "{method} failed to reject"
            );
        }
    }
    assert_eq!(eng.players[&1001].gold, gold_before);
    let truncated_chap = DtoValue::from((1i64 << 32) + 1001);
    let truncated_stage = DtoValue::from((1i64 << 32) + 100101);
    for (method, args) in [
        (
            "copy.attack",
            vec![truncated_chap.clone(), DtoValue::from(100101i32)],
        ),
        (
            "copy.attack",
            vec![DtoValue::from(1001i32), truncated_stage.clone()],
        ),
        ("copy.pass", vec![truncated_chap, DtoValue::from(100101i32)]),
        ("copy.pass", vec![DtoValue::from(1001i32), truncated_stage]),
    ] {
        let out = eng.dispatch(1001, &RpcRequest::new(method, args, 12), NOW);
        assert_eq!(
            out.response.err, "invalid_copy_stage",
            "{method} must reject >u32::MAX IDs without truncation"
        );
    }
}
