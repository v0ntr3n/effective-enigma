#![forbid(unsafe_code)]
//! End-to-End full-stack integration test suite for `gserver`:
//! HTTP MAPI / Guest Auth + Cookie `102`, 28-step `MainTown` bootstrap + Lua schema checks,
//! 2-client concurrent multiplayer town/chat/GM pushes, full gameplay loop, and WAL restart recovery.

mod common;

use common::*;
use gserver::{DaemonConfig, RunningServer};
use gserver_http::JsonValue;
use gserver_protocol::{amf3, zlib_decompress, Value};
use gserver_rpc_catalog::BOOTSTRAP_SEQUENCE;

#[test]
fn full_stack_bootstrap_multiplayer_gm_gameplay_and_restart_recovery() {
    let tmp = TempDirGuard::new("e2e");
    let cfg = DaemonConfig {
        http_bind: "127.0.0.1:0".into(),
        tcp_bind: "127.0.0.1:0".into(),
        public_host: "127.0.0.1".into(),
        data_dir: tmp.path.clone(),
        bxh_snapshot_path: None,
        compress_s2c_threshold: 256,
        ..DaemonConfig::default()
    };

    let server = RunningServer::start(cfg.clone()).expect("start RunningServer");
    let (http_addr, tcp_addr) = (server.http_addr, server.tcp_addr);

    // 1. Check /phone/getversion & /phone/serverlist
    let (st_ver, _, ver_json) = raw_http_get(
        http_addr,
        "/phone/getversion?pl=android_vnsg2&gn=vnsg2&os=win32&ResVer=1.8.60&ScriptVer=1.8.68",
        &[],
    );
    assert_eq!(
        (st_ver, ver_json.get("error_id").and_then(JsonValue::as_i64)),
        (200, Some(500))
    );

    let (_, _, sl_json) = raw_http_get(
        http_addr,
        "/phone/serverlist/?pl=android_vnsg2&gn=vnsg2",
        &[],
    );
    let hot_port = sl_json
        .get("root")
        .and_then(|r| r.get("item"))
        .and_then(JsonValue::as_array)
        .unwrap()[0]
        .get("port")
        .and_then(JsonValue::as_u64)
        .unwrap() as u16;
    assert_eq!(
        hot_port,
        tcp_addr.port(),
        "serverlist port must match live TCP port"
    );

    // 2. Authenticate Client A via HTTP SDK + verify cookie `102` + invalid hash rejection
    let ticket_a = http_authenticate_guest(http_addr, "win32_dev_alpha", true);
    let pid_a = ticket_a.pid.clone();
    assert_eq!(ticket_a.port, tcp_addr.port());

    let mut client_a = SimulatedGameClient::connect(tcp_addr);
    client_a.err(
        "user.login",
        vargs![tmap! {
            "pid" => &pid_a,
            "qid" => &ticket_a.qid,
            "hash" => "forged_bad_hash",
            "serverID" => &ticket_a.server_id,
            "uuid" => &ticket_a.uuid,
        }],
        "invalid_login_hash",
    );

    // 3. Execute ALL 28 steps of `BOOTSTRAP_SEQUENCE` for Client A & validate Lua invariants
    assert_eq!(BOOTSTRAP_SEQUENCE.len(), 28);
    let login_args = vargs![ticket_a.login_map(), &ticket_a.uuid, "1.8.68"];
    let env = client_a.call_rpc("user.login", login_args.clone(), true);
    assert_catalog_valid("user.login", &login_args, &env);

    let env_b4_empty = client_a.call_rpc("user.getUserBeforLogin", vec![], false);
    assert_catalog_valid("user.getUserBeforLogin", &[], &env_b4_empty);

    let rn_args = vargs![10, 1];
    let env_rn = client_a.call_rpc("user.getRandomName", rn_args.clone(), false);
    assert_catalog_valid("user.getRandomName", &rn_args, &env_rn);
    client_a.ok("user.stat", vargs![1]);

    let create_args = vargs![1, "TriệuVânVIP"];
    let env_create = client_a.call_rpc("user.createUser", create_args.clone(), true);
    assert_catalog_valid("user.createUser", &create_args, &env_create);

    let env_b4 = client_a.call_rpc("user.getUserBeforLogin", vec![], false);
    assert_catalog_valid("user.getUserBeforLogin", &[], &env_b4);
    let uid_a = env_b4
        .ret
        .i64("uid")
        .expect("numeric uid in getUserBeforLogin") as u64;

    let ul_args = vargs![uid_a as i32];
    let env_ul = client_a.call_rpc("user.userLogin", ul_args.clone(), false);
    assert_catalog_valid("user.userLogin", &ul_args, &env_ul);
    client_a.run_bootstrap_from_step7();

    // 4. Connect Client B, create character, and verify real-time multiplayer town + chat + GM pushes
    let ticket_b = http_authenticate_guest(http_addr, "win32_dev_bravo", false);
    let mut client_b = SimulatedGameClient::connect(tcp_addr);
    client_b.call_rpc("user.login", vargs![ticket_b.login_map()], false);
    client_b.call_rpc("user.createUser", vargs![2, "ĐiêuThuyền"], false);
    let uid_b = client_b
        .call_rpc("user.getUserBeforLogin", vec![], false)
        .ret
        .i64("uid")
        .unwrap() as u64;
    client_b.call_rpc("user.userLogin", vargs![uid_b as i32], false);

    client_a.ok("city.enter", vargs![1]);
    client_b.ok("city.enter", vargs![1]);
    assert!(
        client_a
            .wait_for_push("town.addPlayer")
            .iter()
            .any(|p| p.callback_name.as_deref() == Some("town.addPlayer")),
        "Client A must receive live `town.addPlayer` push when Client B enters town"
    );

    client_b.ok("town.move", vargs![680, 180]);
    assert!(
        client_a
            .wait_for_push("town.move")
            .iter()
            .any(|p| p.callback_name.as_deref() == Some("town.move")),
        "Client A must receive live `town.move` push"
    );

    client_a.gms(&[
        "/level 55",
        "/vip 12",
        "/gold 50000",
        "/hero 20008",
        "/item 16012 10",
    ]);
    assert!(
        client_b
            .wait_for_push("town.update")
            .iter()
            .any(|p| p.callback_name.as_deref() == Some("town.update")),
        "Client B must receive `town.update` when Client A upgrades level/VIP"
    );

    client_a.ok_z("chat.sendWorld", vargs![1, "Anh em tập hợp công thành!"]);
    assert!(
        client_b
            .wait_for_push("re.chat.getMsg")
            .iter()
            .any(|p| p.callback_name.as_deref() == Some("re.chat.getMsg")),
        "Client B must receive live `re.chat.getMsg` broadcast"
    );

    let last_msgs = client_b.call_rpc("chat.getWorldLastMsgs", vec![], false);
    let Value::Array { dense: blobs, .. } = &last_msgs.ret else {
        panic!("expected array of Zlib-compressed chat blobs");
    };
    let decompressed_blob =
        zlib_decompress(blobs[0].as_bytes().expect("ByteString blob")).expect("Zlib chat blob");
    let (decoded_msg, _) = amf3::decode(&decompressed_blob).expect("AMF3 chat record");
    assert_eq!(
        decoded_msg
            .get_field("message")
            .and_then(|m| m.str_f("message")),
        Some("Anh em tập hợp công thành!")
    );

    // 5. Full Gameplay Loop: Gift Code + Reward Center + Tavern 10-Pull + Shop + PvE Copy + Arena
    client_a.ok("reward.giftByCode", vargs!["GSERVERVIP888"]);
    if let Value::Array { dense, .. } = client_a
        .call_rpc("reward.getRewardList", vargs![0, 50], false)
        .ret
    {
        assert!(!dense.is_empty(), "welcome reward bundle must be present");
        let rid = dense[0].i64("rid").unwrap() as i32;
        client_a.ok("reward.receiveByRidArr", vargs![tdense![rid]]);
    }

    client_a.ok("raffle.multiRaffle", vargs![2]);
    let gk = client_a
        .call_rpc("shop.getInfo", vargs![1], false)
        .ret
        .str_f("goods_key")
        .unwrap()
        .to_string();
    client_a.ok("shop.buy", vargs![1, gk, 2, 102, 1]);

    let brid = client_a
        .ok("copy.attack", vargs![1001, 100101])
        .i64("brid")
        .unwrap() as i32;
    client_a.ok("copy.pass", vargs![1001, 100101, Value::empty_array()]);

    let rec = client_a.call_rpc("battle.getRecord", vargs![brid], false);
    let rec_raw =
        zlib_decompress(rec.ret.as_bytes().expect("Zlib-compressed battle record")).unwrap();
    let (rec_amf, _) = amf3::decode(&rec_raw).expect("decode battle record AMF3");
    assert_eq!(rec_amf.i64("appraisal"), Some(50));

    let _ = client_b.call_rpc("arena.enterArena", vec![], false);
    let _ = client_a.call_rpc("arena.enterArena", vec![], false);
    let _ = client_b.drain_pushes();
    let ch = client_a.ok("arena.challenge", vargs![17, 16, 0, "ĐiêuThuyền"]);
    assert_eq!(ch.i64("position"), Some(16));
    assert!(
        client_b
            .wait_for_push("re.arena.dataRefresh")
            .iter()
            .any(|p| p.callback_name.as_deref() == Some("re.arena.dataRefresh")),
        "Defender Client B must receive `re.arena.dataRefresh` push"
    );

    let pre_user = client_a.call_rpc("user.getUser", vec![], false).ret;
    let pre_gold = pre_user.i64("gold").unwrap();
    assert_eq!(
        (pre_user.i64("level"), pre_user.i64("vip")),
        (Some(55), Some(12))
    );

    drop(client_a);
    drop(client_b);
    server.shutdown();

    // 6. Restart a brand-new `RunningServer` over the same `data_dir` and verify 100% state recovery
    let server2 = RunningServer::start(cfg).expect("restart RunningServer from WAL + snapshots");
    let ticket_a2 = http_authenticate_guest(server2.http_addr, "win32_dev_alpha", false);

    let (_, _, lr2) = raw_http_get(
        server2.http_addr,
        &format!("/phone/loginrole/?pl=android_vnsg2&gn=vnsg2&pid={pid_a}"),
        &[],
    );
    let roles = lr2
        .get("root")
        .and_then(|r| r.get("role"))
        .and_then(JsonValue::as_array)
        .unwrap();
    assert!(
        roles
            .iter()
            .any(|r| r.get("level").and_then(JsonValue::as_i64) == Some(55)
                && r.get("vip").and_then(JsonValue::as_i64) == Some(12)),
        "restarted MAPI serverlist must expose persisted Lv.55 VIP 12 character"
    );

    let mut client_a2 = SimulatedGameClient::connect(server2.tcp_addr);
    client_a2.call_rpc("user.login", vargs![ticket_a2.login_map()], false);
    assert_eq!(
        client_a2
            .call_rpc("user.userLogin", vargs![uid_a as i32], false)
            .ret
            .as_str(),
        Some("ok")
    );

    let post_user = client_a2.call_rpc("user.getUser", vec![], false).ret;
    assert_eq!(
        (
            post_user.i64("level"),
            post_user.i64("vip"),
            post_user.i64("gold")
        ),
        (Some(55), Some(12), Some(pre_gold))
    );

    let pos_after = client_a2
        .call_rpc("formation.getPositionInfo", vec![], false)
        .ret;
    let Some(Value::Object(hm)) = pos_after.get_field("allHeros") else {
        panic!("expected allHeros map in PositionInfo");
    };
    assert!(
        hm.iter().any(|(_, hv)| hv.i64("htid") == Some(20008)),
        "GM-summoned Red hero 20008 + raffle heroes must survive full server restart"
    );

    drop(client_a2);
    server2.shutdown();
}
