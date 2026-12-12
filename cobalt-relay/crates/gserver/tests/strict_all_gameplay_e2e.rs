#![forbid(unsafe_code)]
//! Strict All-Gameplay End-to-End Integration Suite (`--strict-all`) for `cobalt-relay` (`gserver`).

mod common;

use std::fs;
use std::io::{Read, Write};
use std::net::SocketAddr;
use std::path::PathBuf;

use common::*;
use gserver::{DaemonConfig, RunningServer};
use gserver_http::{
    compute_account_auth_sig, compute_guest_auth_sig, md5_hex, parse_json, JsonValue,
    DEFAULT_AUTH_SECRET, DEFAULT_GTSDK_GAME_ID,
};
use gserver_protocol::{amf3, decode_s2c_frame_batch, zlib_decompress, RpcRequest, Value};

#[test]
fn strict_all_12_domains_gameplay_security_and_wal_recovery() {
    let (_tmp, cfg, server) = boot_strict("all12");
    let http_addr = server.http_addr;
    let tcp_addr = server.tcp_addr;

    // DOMAIN 1: Strict HTTP MAPI Sign, GTSDK Sig, Token, Cookie `102` & Ticket
    // 1a. Unsigned `/phone/getversion` MUST fail with `err_code = 403`
    let (_, _, unsigned_ver) = raw_http_get(
        http_addr,
        "/phone/getversion?pl=android_vnsg2&gn=vnsg2",
        &[],
    );
    assert_eq!(
        unsigned_ver.get("err_code").and_then(JsonValue::as_i64),
        Some(403),
        "strict_sign must reject unsigned /phone/* queries"
    );

    // 1b. Signed `/phone/getversion`, `/phone/applereview`, `/phone/serverlist`, `/phone/notice`, `/phone/supernotice`
    for path in [
        "/phone/getversion?pl=android_vnsg2&gn=vnsg2&os=win32",
        "/phone/applereview/?pl=android_vnsg2&gn=vnsg2",
        "/phone/serverlist/?pl=android_vnsg2&gn=vnsg2",
        "/phone/notice/?pl=android_vnsg2&gn=vnsg2",
        "/phone/supernotice/?pl=android_vnsg2&gn=vnsg2",
    ] {
        let target = signed_mapi_target(http_addr, path, 1_795_501_000);
        let (st, _, body) = raw_http_get(http_addr, &target, &[]);
        assert_eq!(st, 200, "signed {path} must return HTTP 200");
        assert_ne!(
            body.get("err_code").and_then(JsonValue::as_i64),
            Some(403),
            "signed {path} must pass signature check"
        );
    }

    // 1c. Unsigned `/api/login/createUser/guest` MUST fail under `strict_auth_sig`
    let (_, _, unsigned_guest) = raw_http_get(
        http_addr,
        "/api/login/createUser/guest?deviceID=strict_dev_a&gameID=GCLIENT",
        &[],
    );
    assert_eq!(
        unsigned_guest.get("returnCode").and_then(JsonValue::as_str),
        Some("-3"),
        "strict_auth_sig must reject unsigned guest auth"
    );

    // 1d. `/phone/login` with forged `sessionid` MUST fail under `strict_auth_token`
    let forged_login_target = signed_mapi_target(
        http_addr,
        "/phone/login/?pl=android_vnsg2&gn=vnsg2&os=win32&userid=999999&sessionid=SID_forged",
        1_795_501_002,
    );
    let (_, _, forged_login_json) = raw_http_get(http_addr, &forged_login_target, &[]);
    assert_ne!(
        forged_login_json.get("errornu").and_then(JsonValue::as_str),
        Some("0"),
        "strict_auth_token must reject unissued sessionID"
    );

    // 1e. Authenticate Client A (Guest) & Client B (Account) strictly + verify cookie `102`
    let ticket_a = strict_auth_guest(http_addr, "strict_dev_alpha");
    let pid_a = ticket_a.pid.clone();
    assert_eq!(ticket_a.port, tcp_addr.port());
    let gethash_no_cookie = signed_mapi_target(
        http_addr,
        &format!(
            "/phone/gethash/?pl=android_vnsg2&gn=vnsg2&pid={pid_a}&group_id=2900161&uuid=uuid_x"
        ),
        1_795_501_003,
    );
    let (_, _, err102) = raw_http_get(http_addr, &gethash_no_cookie, &[]);
    assert_eq!(
        err102.get("errornu").and_then(JsonValue::as_str),
        Some("102")
    );

    let ticket_b = strict_auth_account(http_addr, "quanvu_strict", "TamQuoc@2026");

    // 1f. Pre-login TCP negative guards
    let mut client_a = StrictWireClient::connect(tcp_addr);
    client_a.err_all(&[
        ("user.getUser", vargs![], "user_not_logged_in"),
        ("user.login", vargs![tmap! { "pid" => pid_a.clone(), "qid" => ticket_a.qid.clone(), "hash" => "bad_ticket_000", "serverID" => ticket_a.server_id.clone(), "uuid" => ticket_a.uuid.clone() }], "invalid_login_hash"),
    ]);

    // Heartbeat `ping` & `user.ping`
    assert_eq!(client_a.call_ping("ping").err, "ping");
    assert_eq!(client_a.call_ping("user.ping").err, "ping");

    // DOMAIN 2: 28-Step MainTown Bootstrap + Strict Unknown RPC Rejection
    let login_args = vec![
        ticket_a.login_map(),
        Value::String(ticket_a.uuid.clone()),
        Value::String("1.0.1194".into()),
    ];
    let env_login = client_a.call_rpc("user.login", login_args.clone(), true);
    assert_catalog_valid("user.login", &login_args, &env_login);

    // Invalid protagonist utid=999 must fail strictly
    client_a.err("user.createUser", vargs![999, "BadUtid"], "invalid_utid");

    let create_a_args = vec![Value::Int(1), Value::String("TriệuTửLong".into())];
    let env_create_a = client_a.call_rpc("user.createUser", create_a_args.clone(), true);
    assert_catalog_valid("user.createUser", &create_a_args, &env_create_a);

    let env_b4_a = client_a.call_rpc("user.getUserBeforLogin", vargs![], false);
    let uid_a = env_b4_a.ret.i64("uid").unwrap() as u64;
    let env_ul_a = client_a.call_rpc("user.userLogin", vargs![uid_a as i32], false);
    assert_eq!(env_ul_a.ret.as_str(), Some("ok"));

    client_a.run_bootstrap_from_step7();

    // Strict RPC check: unknown method MUST return `err = "unsupported_method"`!
    client_a.err("bogus.nonExistentRpc", vargs![], "unsupported_method");

    // Bring Client B online on the same server (`QuanVũVIP`)
    let mut client_b = StrictWireClient::connect(tcp_addr);
    client_b.call_rpc("user.login", vargs![ticket_b.login_map()], false);
    // Negative: duplicate character name on creation
    let dup_create = client_b.call_rpc("user.createUser", vargs![2, "TriệuTửLong"], false);
    assert!(dup_create.err == "uname_used" || dup_create.ret.as_str() == Some("name_used"));

    client_b.ok("user.createUser", vargs![2, "QuanVũVIP"]);
    let uid_b = client_b
        .call_rpc("user.getUserBeforLogin", vargs![], false)
        .ret
        .i64("uid")
        .unwrap() as u64;
    client_b.ok_str("user.userLogin", vargs![uid_b as i32], "ok");

    // DOMAIN 3: Progression, Rename, Stamina/Energy, Copper, HeroBag & VIP Gift
    let _ = client_a.drain_pushes();
    let user0 = client_a.call_rpc("user.getUser", vargs![], false).ret;
    let copper0 = parse_copper(&user0);
    let exec0 = user0.i64("execution").unwrap();
    let energy0 = user0.i64("energy").unwrap();

    // Negative rename: empty & colliding with Client B
    client_a.err_all(&[
        ("user.changeUname", vargs!["   "], "invalid_uname"),
        ("user.changeUname", vargs!["QuanVũVIP"], "uname_used"),
    ]);
    client_a.ok_all(&[
        ("user.changeUname", vargs!["LongĐởmThần"]),
        ("user.buyCopper", vargs![2]),
        ("user.buyExecution", vargs![1]),
        ("user.addEnergy", vargs![1]),
        ("user.openHeroBag", vargs![2]),
    ]);

    // VIP gifts: starter VIP is 8 -> buying VIP 1 succeeds, re-buying VIP 1 fails, buying VIP 12 fails!
    client_a.err("user.buyVipGift", vargs![12], "vip_too_low");
    client_a.ok("user.buyVipGift", vargs![1]);
    client_a.err("user.buyVipGift", vargs![1], "vip_gift_already_bought");
    client_a.ok("user.getVipGiftInfo", vargs![]);

    // Client preference `vaConfig` roundtrip
    client_a.ok("user.setVaConfig", vargs!["music_mute", "1"]);
    let va_cfg = client_a.call_rpc("user.getVaConfig", vargs![], false);
    assert_eq!(va_cfg.ret.str_f("music_mute"), Some("1"));

    let pushes_d3 = client_a.drain_pushes();
    assert!(
        pushes_d3
            .iter()
            .any(|p| p.callback_name.as_deref() == Some("user.updateUser")),
        "Domain 3 mutations must emit live user.updateUser pushes"
    );
    let user1 = client_a.call_rpc("user.getUser", vargs![], false).ret;
    assert_eq!(user1.str_f("uname"), Some("LongĐởmThần"));
    // buyCopper(2) grants +200_000 silver and buyVipGift(1) grants +100_000 silver from vip.db
    assert_eq!(parse_copper(&user1), copper0 + 300_000);
    assert_eq!(user1.i64("execution"), Some(exec0 + 25));
    assert_eq!(user1.i64("energy"), Some(energy0 + 10));

    // DOMAIN 4: 42 Sub-Bags, Item Use, Sell, Expand & Fragment Synthesis
    let expand_resp = client_a.ok("bag.openGridByGold", vargs![5, "arm"]);
    assert_eq!(expand_resp.as_str(), Some("ok"));

    // Inspect bagInfo to verify expanded `gridMaxNum.arm` (200 + 10 = 210) and locate gids for `22102` & `16012`
    let bag_info = client_a.call_rpc("bag.bagInfo", vargs![], false).ret;
    assert_eq!(
        bag_info
            .get_field("gridMaxNum")
            .and_then(|gm| gm.get_field("arm"))
            .and_then(Value::as_i64),
        Some(250)
    );
    let item_bag = bag_info.get_field("item").expect("item sub-bag");
    let mut gid_22102 = 0i32;
    let mut gid_16012 = 0i32;
    if let Value::Object(map) = item_bag {
        for (k, v) in map.iter() {
            let tid = v.i64("item_template_id");
            if tid == Some(22102) {
                gid_22102 = k.parse().unwrap();
            } else if tid == Some(16012) {
                gid_16012 = k.parse().unwrap();
            }
        }
    }
    assert!(
        gid_22102 > 0 && gid_16012 > 0,
        "starter items must exist in item bag"
    );

    // Negative item use: bad gid + excessive count
    client_a.err_all(&[
        ("exchange.useItemInBag", vargs![39999, 1], "item_not_found"),
        (
            "exchange.useItemInBag",
            vargs![gid_22102, 9999],
            "insufficient_item_count",
        ),
    ]);

    let _ = client_a.drain_pushes();
    let use_pill = client_a.ok("exchange.useItemInBag", vargs![gid_22102, 2]);
    assert_eq!(use_pill.i64("execution"), Some(50));

    client_a.ok_all(&[
        ("exchange.useItemInBagByTpl", vargs![22202, 3]),
        ("bag.sellItems", vargs![tdense![tdense![gid_16012, 0, 5]]]),
    ]);

    // Compose hero from `50_101` x 30 soul fragments -> summons `htid = 401`
    let compose_hero = client_a.ok("exchange.composeHero", vargs![50_101, 1]);
    let composed_hid = compose_hero.i64("hid").unwrap() as u64;
    assert!(composed_hid > 10_000_001);

    // Negative: composing again with 0 remaining fragments must fail!
    client_a.err(
        "exchange.composeHero",
        vargs![50_101, 1],
        "insufficient_item_count",
    );

    // Compose equipment from `3_113_001` x 20 arm fragments
    let compose_arm = client_a.ok("exchange.composeArm", vargs![3_113_001, 1]);
    assert_eq!(compose_arm.as_str(), Some("ok"));
    let bag_after_arm = client_a.call_rpc("bag.bagInfo", vargs![], false).ret;
    let (crafted_arm_gid, _) =
        find_bag_entry_by_tid(&bag_after_arm, "arm", 113_001).expect("crafted 113_001 in arm bag");
    assert!((10_001..=30_000).contains(&crafted_arm_gid));

    let pushes_d4 = client_a.drain_pushes();
    assert!(
        pushes_d4
            .iter()
            .any(|p| p.callback_name.as_deref() == Some("bag.update")),
        "Domain 4 mutations must emit bag.update pushes"
    );
    assert!(
        pushes_d4
            .iter()
            .any(|p| p.callback_name.as_deref() == Some("re.hero.new")),
        "exchange.composeHero must emit re.hero.new push"
    );

    // DOMAIN 5: Hero Level-Up, Skill, Breakthrough, Lock Protection & Evolve
    // Negative: leveling protagonist directly must be rejected!
    client_a.err(
        "hero.heroLevelUp",
        vargs![10_000_001, 1],
        "protagonist_cannot_level_directly",
    );

    let lv_up = client_a.ok("hero.heroLevelUp", vargs![composed_hid as i32, 5]);
    assert_eq!(lv_up.i64("level"), Some(6));

    client_a.ok("hero.skillLevelUp", vargs![composed_hid as i32, 2001]);

    let surmount = client_a.ok("evolve.surmount", vargs![composed_hid as i32]);
    assert_eq!(surmount.i64("upgrade_level"), Some(1));

    // Summon an extra fodder hero via GM `/hero 305`, lock it, verify sacrifice fails, unlock & evolve!
    client_a.gm("/hero 305");
    let all_heroes = client_a.call_rpc("hero.getAllHeroes", vargs![], false).ret;
    let mut fodder_hid = 0i32;
    let mut partner_hid = 0i32;
    if let Value::Object(hm) = &all_heroes {
        for (k, hv) in hm.iter() {
            if hv.i64("htid") == Some(305) {
                fodder_hid = k.parse().unwrap();
            }
        }
    }
    assert!(fodder_hid > 0);

    client_a.ok("hero.lock", vargs![fodder_hid]);
    client_a.err(
        "evolve.doEvolve",
        vargs![composed_hid as i32, tdense![fodder_hid]],
        "locked_hero_cannot_sacrifice",
    );

    client_a.ok("hero.unLock", vargs![fodder_hid]);
    // Negative: GM /hero auto-deployed fodder_hid into squad slot 4, so sacrificing while deployed MUST fail!
    client_a.err(
        "evolve.doEvolve",
        vargs![composed_hid as i32, tdense![fodder_hid]],
        "deployed_hero_cannot_sacrifice",
    );

    // Unset fodder_hid from squad slot 4, then sacrifice succeeds!
    client_a.ok("formation.unsetHeroFromPosition", vargs![4]);
    let ok_ev = client_a.ok(
        "evolve.doEvolve",
        vargs![composed_hid as i32, tdense![fodder_hid]],
    );
    assert_eq!(ok_ev.i64("evolve_level"), Some(1));

    // DOMAIN 6: 6-Slot Squad, 3x3 Battle Grid, Partner, 9-Slot Arming & Forge
    // Negative: removing protagonist from slot 1 MUST fail!
    client_a.err(
        "formation.unsetHeroFromPosition",
        vargs![1],
        "protagonist_cannot_be_removed",
    );

    // Deploy `composed_hid` into squad slot 4 (unlocked because starter level is 10; let's level to 20 via GM first)
    client_a.gm("/level 35");
    client_a.ok_all(&[
        (
            "formation.setHeroToPosition",
            vargs![composed_hid as i32, 4],
        ),
        ("formation.transHero", vargs![2, 4]),
    ]);

    // Rearrange 3x3 battle grid (`1..=9`) with the exact 4 deployed heroes (`slot 1..4`)
    let squad_arr = client_a
        .call_rpc("formation.getHeroes", vargs![], false)
        .ret;
    let Value::Array { dense: sq, .. } = squad_arr else {
        panic!("expected 6-slot squad array");
    };
    let active_hids: Vec<i64> = sq
        .iter()
        .filter_map(Value::as_i64)
        .filter(|&h| h > 0)
        .collect();
    assert_eq!(active_hids.len(), 4);

    // Negative: omitting a deployed squad hero in `formation.set` MUST fail!
    client_a.err(
        "formation.set",
        vargs![tmap! { "1" => active_hids[0] as i32 }],
        "invalid_formation_slot",
    );

    client_a.ok("formation.set", vargs![tmap! { "1" => active_hids[0] as i32, "4" => active_hids[1] as i32, "7" => active_hids[2] as i32, "9" => active_hids[3] as i32 }]);

    // LittleFriend `partner`: summon hero `htid = 309` via GM and assign to partner slot 2
    client_a.gm("/hero 309");
    if let Value::Object(hm) = client_a.call_rpc("hero.getAllHeroes", vec![], false).ret {
        for (k, hv) in hm.iter() {
            if hv.i64("htid") == Some(309) {
                partner_hid = k.parse().unwrap();
            }
        }
    }
    assert!(partner_hid > 0);
    client_a.ok("formation.openPartner", vargs![2]);
    // Negative: deployed squad hero cannot be placed into partner slot!
    client_a.err(
        "formation.setPartner",
        vargs![composed_hid as i32, 2],
        "invalid_formation_slot",
    );
    // If GM /hero 309 auto-deployed partner_hid into squad slot 5, unset slot 5 first
    let sq_check = client_a
        .call_rpc("formation.getHeroes", vargs![], false)
        .ret;
    if let Value::Array {
        dense: sq_slots, ..
    } = sq_check
    {
        for (idx, v) in sq_slots.iter().enumerate() {
            if v.as_i64() == Some(i64::from(partner_hid)) {
                assert_eq!(
                    client_a
                        .call_rpc(
                            "formation.unsetHeroFromPosition",
                            vec![Value::Int((idx + 1) as i32)],
                            false
                        )
                        .err,
                    "ok"
                );
            }
        }
    }
    assert_eq!(
        client_a
            .call_rpc(
                "formation.setPartner",
                vec![Value::Int(partner_hid), Value::Int(2)],
                false
            )
            .err,
        "ok"
    );

    // Equipment (`arming`) + Forge: locate starter weapon `112_001` (`20001`) and treasure `182_001` (`10001`)
    let bag_now = client_a.call_rpc("bag.bagInfo", vargs![], false).ret;
    let mut starter_wpn_gid = 0i32;
    let mut starter_trs_gid = 0i32;
    if let Some(Value::Object(am)) = bag_now.get_field("arm") {
        for (k, v) in am.iter() {
            if v.i64("item_template_id") == Some(112_001) {
                starter_wpn_gid = k.parse().unwrap();
            }
        }
    }
    if let Some(Value::Object(tm)) = bag_now.get_field("treasure") {
        for (k, v) in tm.iter() {
            if v.i64("item_template_id") == Some(182_001) {
                starter_trs_gid = k.parse().unwrap();
            }
        }
    }
    assert!(starter_wpn_gid > 0 && starter_trs_gid > 0);

    // Negative: equipping a Treasure (`182_001`) into Weapon slot `1` MUST fail with `equip_type_mismatch`!
    client_a.err(
        "formation.addArming",
        vargs![1, 1, starter_trs_gid],
        "equip_type_mismatch",
    );

    // Equip Weapon `112_001` onto slot 1 equip_slot 1, and Treasure `182_001` onto slot 1 equip_slot 5
    client_a.ok_all(&[
        ("formation.addArming", vargs![1, 1, starter_wpn_gid]),
        ("formation.addArming", vargs![1, 5, starter_trs_gid]),
    ]);

    // Reinforce slot 1 arming via `forge.autoReinforceArm` + reinforce `crafted_arm_gid` in bag via `forge.upgradeArm`
    let auto_rf = client_a.ok("forge.autoReinforceArm", vargs![1]);
    if let Value::Object(ref step_map) = auto_rf {
        let (_, first_step) = step_map.iter().next().expect("reinforced weapon entry");
        assert!(first_step.i64("level").unwrap_or(0) > 1);
        assert!(first_step.i64("upLevel").unwrap_or(0) >= 1);
    } else {
        panic!(
            "expected ArmProxy autoReinforceArm map keyed by item_id, got {:?}",
            auto_rf
        );
    }
    let bag_rf = client_a.ok("forge.upgradeArm", vargs![crafted_arm_gid, 3]);
    assert_eq!(bag_rf.i64("reinforce_level"), Some(4));

    // Transfer weapon from squad slot 1 -> squad slot 2, then unequip Treasure from slot 1 back to bag!
    client_a.ok_all(&[
        ("formation.transferArming", vargs![1, 2, 1]),
        ("formation.removeArming", vargs![1, 5]),
    ]);

    // Re-equip crafted weapon `101_102` onto slot 1 so both slot 1 and slot 2 carry reinforced weapons!
    client_a.ok("formation.addArming", vargs![1, 1, crafted_arm_gid]);

    // Cross-player inspection: Client B inspects Client A (`formation.getOtherPositionInfo`)
    let inspect_a = client_b.ok("formation.getOtherPositionInfo", vargs![uid_a as i32]);
    assert_eq!(inspect_a.str_f("uname"), Some("LongĐởmThần"));

    // DOMAIN 7: Multiplayer Town, RoyalCity & Castle Buildings
    let _ = client_a.drain_pushes();
    let _ = client_b.drain_pushes();
    client_a.ok("city.enter", vargs![1]);
    client_b.ok("city.enter", vargs![1]);
    assert!(client_a
        .drain_pushes()
        .iter()
        .any(|p| p.callback_name.as_deref() == Some("town.addPlayer")));
    client_b.ok("town.move", vargs![520, 240]);
    assert!(client_a
        .drain_pushes()
        .iter()
        .any(|p| p.callback_name.as_deref() == Some("town.move")));

    for method in [
        "city.getEnterList",
        "castle.getInfo",
        "hall.getInfo",
        "market.getInfo",
        "workshop.getInfo",
        "smithy.getInfo",
    ] {
        client_a.ok(method, vargs![]);
    }
    client_a.ok("castle.levelUp", vargs![]);
    client_b.ok_all(&[
        ("royalcity.enter", vargs![300, 200]),
        ("royalcity.move", vargs![350, 210]),
        ("royalcity.leave", vargs![]),
    ]);

    // DOMAIN 8: Multi-Channel Chat, Private Whisper & GM Slash Commands
    let _ = client_b.drain_pushes();
    client_a.ok_z(
        "chat.sendWorld",
        vargs![1, "Chiến trường Xích Bích mở cửa!"],
    );
    client_a.ok(
        "chat.sendPersonal",
        vargs!["QuanVũVIP", 1, "Nhị đệ giữ vững Kinh Châu!"],
    );
    let b_chat_pushes = client_b.drain_pushes();
    assert!(
        b_chat_pushes
            .iter()
            .filter(|p| p.callback_name.as_deref() == Some("re.chat.getMsg"))
            .count()
            >= 2,
        "Client B must receive both world broadcast and personal whisper pushes"
    );
    client_b.ok("chat.getPersonalLastMsgs", vargs![]);

    // DOMAIN 9: Mail Box, Reward Center & Gift Code Redemption
    client_a.ok(
        "mail.sendMail",
        vargs![uid_b as i32, "Quân lệnh", "Xuất binh chinh phạt Bắc Ngụy"],
    );
    client_b.ok_methods(&["mail.getMailList", "mail.readAllMail"]);

    let rlist = client_a.call_rpc("reward.getRewardList", vargs![0, 50], false);
    let Value::Array { dense: rewards, .. } = &rlist.ret else {
        panic!("expected reward list array");
    };
    let rid = rewards[0].i64("rid").unwrap() as i32;
    client_a.ok("reward.receiveByRidArr", vargs![tdense![rid]]);
    // Negative: claiming the same `rid` twice must fail!
    client_a.fail("reward.receiveByRidArr", vargs![tdense![rid]]);

    client_a.ok("reward.giftByCode", vargs!["GSERVERVIP888"]);
    // Negative: duplicate giftcode redemption must fail!
    client_a.fail("reward.giftByCode", vargs!["GSERVERVIP888"]);

    // DOMAIN 10: Tavern Gacha (`raffle.*`) & Shops (`shop.*`)
    client_a.ok_all(&[
        ("raffle.getInfo", vargs![]),
        ("raffle.buyRaffleToken", vargs![5]),
        ("raffle.raffle", vargs![2]),
        ("raffle.multiRaffle", vargs![2]),
        ("raffle.raffleHot", vargs![]),
        ("raffle.refreshHotByHand", vargs![]),
        ("raffle.raffleRed", vargs![1]),
    ]);

    let shop_info = client_a.call_rpc("shop.getInfo", vargs![1], false);
    let gk = shop_info.ret.str_f("goods_key").unwrap().to_string();
    client_a.ok_all(&[
        ("shop.buy", vargs![1, gk, 1, 101, 1]),
        ("shop.refresh", vargs![1]),
    ]);

    // DOMAIN 11: PvE Campaign (`copy.*`) + Zlib Battle Replay (`battle.getRecord`)
    let atk = client_a.ok("copy.attack", vargs![1001, 100101]);
    let brid = atk.i64("brid").unwrap() as i32;
    let rec = client_a.call_rpc("battle.getRecord", vargs![brid], false);
    let raw_rec = zlib_decompress(rec.ret.as_bytes().unwrap()).unwrap();
    let (rec_amf, _) = amf3::decode(&raw_rec).unwrap();
    assert_eq!(rec_amf.i64("appraisal"), Some(50));

    // Negative: nonexistent battle record ID must fail strictly!
    client_a.err(
        "battle.getRecord",
        vargs![999_999],
        "battle_record_not_found",
    );

    client_a.ok_all(&[
        ("copy.pass", vargs![1001, 100101, Value::empty_array()]),
        ("copy.sweep", vargs![1001, 100101, 2]),
        ("copy.oneKeyResetAtk", vargs![1001, 100101]),
        ("copy.fetchBoxReward", vargs![1001, 100101]),
        ("copy.fetchFresherReward", vargs![]),
    ]);
    client_a.err("copy.fetchFresherReward", vargs![], "already_claimed");

    // DOMAIN 12: PvP Arena, Daily Sign-In, Online Rewards & Cold WAL Restart
    let _ = client_b.call_rpc("arena.enterArena", vargs![], false);
    let _ = client_a.call_rpc("arena.enterArena", vargs![], false);
    let _ = client_b.drain_pushes();

    let ch = client_a.ok("arena.challenge", vargs![17, 16, 0, "QuanVũVIP"]);
    assert_eq!(ch.i64("position"), Some(16));
    assert!(client_b
        .drain_pushes()
        .iter()
        .any(|p| p.callback_name.as_deref() == Some("re.arena.dataRefresh")));

    client_a.ok_all(&[
        ("arena.quickChallenge", vargs![16, 15]),
        ("arena.quickChallenge", vargs![15, 16]),
        ("arena.quickChallenge", vargs![15, 16]),
        ("arena.quickChallenge", vargs![15, 16]),
        ("arena.quickChallenge", vargs![15, 16]),
        ("arena.buyChallengeTimes", vargs![2]),
        ("arena.fetchChallengeNumReward", vargs![1]),
    ]);
    client_a.err(
        "arena.fetchChallengeNumReward",
        vargs![1],
        "already_claimed",
    );

    client_a.claim_once("sign.signToday", vargs![]);
    client_a.ok_all(&[
        ("sign.gainVipSignReward", vargs![1]),
        ("sign.gainRechargeSignReward", vargs![1]),
        ("online.fetchOnlineReward", vargs![1]),
    ]);

    // Snapshot final Client A state before cold server shutdown
    let snap_user = client_a.call_rpc("user.getUser", vargs![], false).ret;
    let snap_gold = snap_user.i64("gold").unwrap();
    let snap_fc = snap_user
        .get_field("fight_force")
        .or_else(|| snap_user.get_field("fc"))
        .and_then(Value::as_i64)
        .unwrap_or(0);

    drop(client_a);
    drop(client_b);
    server.shutdown();

    // Cold-restart `RunningServer` over the exact same `data_dir` under `--strict-all`
    let server2 = RunningServer::start(cfg).expect("cold restart strict RunningServer");
    let ticket_a2 = strict_auth_guest(server2.http_addr, "strict_dev_alpha");
    let mut client_a2 = StrictWireClient::connect(server2.tcp_addr);
    client_a2.ok("user.login", vargs![ticket_a2.login_map()]);
    client_a2.ok_str("user.userLogin", vargs![uid_a as i32], "ok");

    let after_user = client_a2.call_rpc("user.getUser", vargs![], false).ret;
    assert_eq!(after_user.str_f("uname"), Some("LongĐởmThần"));
    assert_eq!(after_user.i64("level"), Some(35));
    assert_eq!(after_user.i64("gold"), Some(snap_gold));
    let after_fc = after_user
        .get_field("fight_force")
        .or_else(|| after_user.get_field("fc"))
        .and_then(Value::as_i64)
        .unwrap_or(0);
    assert_eq!(after_fc, snap_fc);

    // Verify composed, leveled, evolved &突破 hero + partner + reinforced arming + 3x3 grid all survived!
    let after_pos = client_a2
        .call_rpc("formation.getPositionInfo", vargs![], false)
        .ret;
    let after_hero = after_pos
        .get_field("allHeros")
        .and_then(|m| m.get_field(&composed_hid.to_string()))
        .expect("composed hero persisted");
    assert_eq!(after_hero.i64("level"), Some(6));
    assert_eq!(after_hero.i64("evolve_level"), Some(1));
    assert_eq!(after_hero.i64("upgrade_level"), Some(1));

    let after_grid = client_a2.call_rpc("formation.get", vargs![], false).ret;
    let mut grid_contains_composed = false;
    if let Some(Value::Object(gm)) = after_grid.get_field("grid_formation") {
        for (_, v) in gm.iter() {
            if v.as_i64() == Some(composed_hid as i64) {
                grid_contains_composed = true;
            }
        }
    }
    assert!(
        grid_contains_composed,
        "composed & deployed hero must remain in 3x3 battle grid after cold restart"
    );

    // VIP 1 gift must still be marked bought after cold restart!
    client_a2.err("user.buyVipGift", vargs![1], "vip_gift_already_bought");

    drop(client_a2);
    server2.shutdown();
}

#[test]
fn issue_3_flow_a_copy_battle_and_flow_b_act_star_gift_claim_live_e2e() {
    let (_tmp, cfg, server) = boot_strict("issue3_flows");
    let (http_addr, tcp_addr) = (server.http_addr, server.tcp_addr);

    let login_and_enter = |http: SocketAddr,
                           tcp: SocketAddr,
                           dev: &str,
                           utid: i32,
                           uname: &str,
                           existing_uid: Option<u64>|
     -> (StrictWireClient, String, u64) {
        let ticket = strict_auth_guest(http, dev);
        let pid = ticket.pid.clone();
        let mut cli = StrictWireClient::connect(tcp);
        let login_env = cli.call_rpc("user.login", vec![ticket.login_map()], true);
        assert_eq!(login_env.err, "ok");
        let uid = if let Some(u) = existing_uid {
            u
        } else {
            let cu = cli.call_rpc(
                "user.createUser",
                vec![Value::Int(utid), Value::String(uname.into())],
                false,
            );
            assert_eq!(cu.err, "ok");
            cli.call_rpc("user.getUserBeforLogin", vec![], false)
                .ret
                .i64("uid")
                .unwrap() as u64
        };
        assert_eq!(
            cli.call_rpc("user.userLogin", vec![Value::Int(uid as i32)], false)
                .ret
                .as_str(),
            Some("ok")
        );
        (cli, pid, uid)
    };

    // Client A (promoted to Lv.35 + deployed companion) & Client B (stays at starter Lv.10)
    let (mut client_a, _pid_a, uid_a) = login_and_enter(
        http_addr,
        tcp_addr,
        "issue3_player_alpha",
        1,
        "ChiếnThầnA6",
        None,
    );
    let (mut client_b, _pid_b, _uid_b) = login_and_enter(
        http_addr,
        tcp_addr,
        "issue3_player_beta",
        2,
        "TânThủB1",
        None,
    );

    client_a.gm("/level 35");
    let comp_hero = client_a.ok("exchange.composeHero", vargs![50_101, 1]);
    let comp_hid = comp_hero.i64("hid").unwrap() as i32;
    client_a.ok("formation.setHeroToPosition", vargs![comp_hid, 2]);
    let _ = client_a.drain_pushes();

    // === FLOW A: Copy Battle (`copy.attack` + `copy.pass`) Live E2E ===
    for (ch_id, cp_id) in [(0, 0), (1001, 200_101)] {
        client_a.err("copy.attack", vargs![ch_id, cp_id], "invalid_copy_stage");
    }

    let pre_user = client_a.call_rpc("user.getUser", vargs![], false).ret;
    let pre_exec = pre_user.i64("execution").unwrap();
    let _pre_exp = pre_user.i64("exp").unwrap();
    let pre_copper = parse_copper(&pre_user) as i64;
    let pre_soul = pre_user.i64("hero_soul").unwrap();
    let pre_gold = pre_user.i64("gold").unwrap();
    let pre_bag = client_a.call_rpc("bag.bagInfo", vargs![], false).ret;
    let pre_17002 = sum_bag_template_count(&pre_bag, "item", 17_002);
    let pre_16012 = sum_bag_template_count(&pre_bag, "item", 16_012);

    let atk_args = vec![Value::Int(1001), Value::Int(100_101)];
    let atk = client_a.ok_env("copy.attack", atk_args.clone());
    assert_catalog_valid("copy.attack", &atk_args, &atk);
    assert_eq!(atk.ret.str_f("ret"), Some("ok"));
    let brid = atk.ret.i64("brid").unwrap();
    assert!(brid > 0);
    assert_eq!(atk.ret.i64("appraisal"), Some(50));

    let atk_drop = atk.ret.get_field("drop").expect("drop dictionary");
    let st_100101 = gserver_data::authentic_stage(100_101, false).expect("authentic stage 100101");
    let exp_copper_100101 = i64::from(st_100101.copper_base)
        .saturating_add(i64::from(st_100101.copper_lv) * 35)
        .max(1_500);
    assert_eq!(atk_drop.i64("copper"), Some(exp_copper_100101));
    assert_eq!(atk_drop.i64("soul"), Some(60));
    assert!(
        atk_drop
            .get_field("item")
            .and_then(|m| match m {
                Value::Object(o) => Some(!o.dynamic_members.is_empty()),
                _ => None,
            })
            .unwrap_or(false),
        "authentic stage 100101 must drop real copy.db items"
    );

    let battle_info = atk.ret.get_field("battleInfo").expect("battleInfo");
    assert_eq!(battle_info.i64("isPVP"), Some(0));
    for team_key in ["arrTeam1", "arrTeam2"] {
        let Value::Object(heroes) = battle_info
            .get_field(team_key)
            .and_then(|t| match t {
                Value::Array { dense, .. } => dense.first(),
                other => other.get_field("1"),
            })
            .and_then(|t| t.get_field("arrHero"))
            .expect("arrHero")
        else {
            panic!("expected {team_key}[0].arrHero object");
        };
        if team_key == "arrTeam1" {
            assert_eq!(heroes.iter().count(), 3);
        }
        for (_, unit) in heroes.iter() {
            let Value::Array { dense: skills, .. } = unit.get_field("arrSkill").expect("arrSkill")
            else {
                panic!("expected arrSkill array");
            };
            assert_eq!(skills.len(), 2);
            let Value::Array { dense: s0, .. } = &skills[0] else {
                panic!("skill 0")
            };
            let Value::Array { dense: s1, .. } = &skills[1] else {
                panic!("skill 1")
            };
            let htid = unit.i64("htid").unwrap_or(0);
            if team_key == "arrTeam1" {
                let resolved = gserver_data::resolve_hero_battle_skills(htid as u32);
                let expected = match htid {
                    1 => (102, 101),
                    2 => (104, 103),
                    101 => (10102, 10101),
                    401 => (40102, 40101),
                    406 => (40602, 40601),
                    426 => (42602, 42601),
                    _ => (
                        resolved.normal_skill_id as i64,
                        resolved.rage_skill_id as i64,
                    ),
                };
                assert!(!resolved.used_normal_fallback && !resolved.used_rage_fallback);
                assert_eq!(
                    (s0[0].as_i64(), s1[0].as_i64()),
                    (Some(expected.0), Some(expected.1))
                );
                assert_ne!(s0[0].as_i64(), Some(1001));
                assert_ne!(s1[0].as_i64(), Some(2001));
                assert_ne!(s0[0].as_i64(), Some(1201));
            } else {
                let (exp_n, exp_r) =
                    gserver_data::resolve_unit_or_monster_battle_skills(htid as u32);
                assert_eq!(
                    (s0[0].as_i64(), s1[0].as_i64()),
                    (Some(i64::from(exp_n)), Some(i64::from(exp_r)))
                );
                assert_ne!(exp_n, 1001);
                assert_ne!(exp_r, 2001);
            }
        }
    }

    let raw_fight_ret = zlib_decompress(
        atk.ret
            .get_field("fightRet")
            .and_then(Value::as_bytes)
            .unwrap(),
    )
    .unwrap();
    let (fight_report, _) = amf3::decode(&raw_fight_ret).unwrap();
    assert_eq!(fight_report.i64("brid"), Some(brid));
    assert_eq!(fight_report.i64("appraisal"), Some(50));
    if let Some(Value::Array { dense: rq, .. }) = fight_report.get_field("rageQueue") {
        for step in rq {
            let rq_sid = step.i64("skillId").unwrap_or(0);
            assert!(
                rq_sid > 0 && rq_sid != 1201 && gserver_data::is_validated_skill_id(rq_sid as u32),
                "unexpected rageQueue skillId {rq_sid}"
            );
        }
    }
    let rec_env = client_a.ok("battle.getRecord", vargs![brid as i32]);
    let (rec_amf, _) =
        amf3::decode(&zlib_decompress(rec_env.as_bytes().unwrap()).unwrap()).unwrap();
    assert_eq!(rec_amf.i64("appraisal"), Some(50));

    let _ = client_a.drain_pushes();
    let pass_args = vec![Value::Int(1001), Value::Int(100_101), Value::empty_array()];
    let pass_env = client_a.ok_env("copy.pass", pass_args.clone());
    assert_catalog_valid("copy.pass", &pass_args, &pass_env);
    assert_eq!(pass_env.ret.i64("battle_result"), Some(1));
    assert_eq!(pass_env.ret.i64("star"), Some(3));
    assert_eq!(pass_env.ret.i64("exp"), Some(700));
    let pass_pushes = client_a.drain_pushes();
    assert!(pass_pushes
        .iter()
        .any(|p| p.callback_name.as_deref() == Some("user.updateUser")));
    assert!(pass_pushes
        .iter()
        .any(|p| p.callback_name.as_deref() == Some("bag.update")));

    // Locked stage 100106 must be rejected before clearing 100102 -> 100103 -> 100105
    client_a.err("copy.attack", vargs![1001, 100_106], "stage_locked");
    for st in [100_102, 100_103, 100_105, 100_106] {
        client_a.ok_all(&[
            ("copy.attack", vargs![1001, st]),
            ("copy.pass", vargs![1001, st, Value::empty_array()]),
        ]);
    }
    client_a.ok("copy.fetchPrize", vargs![1001, 0]);
    client_a.err("copy.fetchPrize", vargs![1001, 0], "prize_already_claimed");

    let exp_curve = gserver_data::exp_curve_by_id(1).expect("protagonist exp curve 1");
    let mut expected_lv = 35u32;
    let mut expected_exp = exp_curve.total_exp_for_level(expected_lv);
    for _ in 0..5 {
        expected_exp = expected_exp.saturating_add(u64::from(expected_lv) * 20);
        expected_lv = exp_curve
            .level_from_total_exp(expected_exp, expected_lv)
            .min(200);
    }

    let expected_exec_spent: i64 = [100_101u32, 100_102, 100_103, 100_105, 100_106]
        .iter()
        .map(|&sid| {
            i64::from(
                gserver_data::authentic_stage(sid, false)
                    .map(|s| s.stamina_cost)
                    .filter(|&c| c > 0)
                    .unwrap_or(6),
            )
        })
        .sum();
    let mid_user = client_a.call_rpc("user.getUser", vargs![], false).ret;
    assert_eq!(
        mid_user.i64("execution"),
        Some(pre_exec - expected_exec_spent)
    );
    assert_eq!(mid_user.i64("level"), Some(i64::from(expected_lv)));
    assert_eq!(mid_user.i64("exp"), Some(expected_exp as i64));
    assert!(parse_copper(&mid_user) as i64 > pre_copper);
    assert_eq!(
        mid_user.i64("hero_soul"),
        Some(pre_soul + 60 + 70 + 80 + 100 + 110)
    );
    assert!(mid_user.i64("gold").unwrap_or(0) >= pre_gold);
    let mid_bag = client_a.call_rpc("bag.bagInfo", vargs![], false).ret;
    let _ = (pre_17002, pre_16012);

    let copy_list = client_a.ok_env("copy.getList", vargs![1]);
    assert_catalog_valid("copy.getList", &[Value::Int(1)], &copy_list);
    let c1001 = copy_list
        .ret
        .get_field("copyData")
        .and_then(|cd| cd.get_field("1001"))
        .unwrap();
    assert_eq!(c1001.i64("star"), Some(15));
    assert_eq!(c1001.i64("pass_strongh"), Some(5));
    assert_eq!(c1001.i64("prize"), Some(1));
    assert!(copy_list
        .ret
        .get_field("copyData")
        .and_then(|cd| cd.get_field("1002"))
        .is_some());

    // === FLOW B: ActStar Gift Claim (`activityStarPlayOpen.receiveGift`) Live E2E ===
    let star_init = client_a.ok_env("activityStarPlayOpen.getInfo", vargs![]);
    assert_catalog_valid("activityStarPlayOpen.getInfo", &[], &star_init);
    assert!(
        matches!(star_init.ret, Value::Array { ref dense, ref assoc } if dense.is_empty() && assoc.is_empty())
    );

    for bad_id in [0, -1, 99] {
        client_a.err(
            "activityStarPlayOpen.receiveGift",
            vargs![bad_id],
            "invalid_gift_id",
        );
    }
    // Starter Lv.10 player (`client_b`) can claim Lv.1 (id 1..4) and Lv.10 (id 5..7)
    // authentic `starPlay_gift` tiers, while Lv.15 tiers (id 8..10) require Lv.15.
    for locked_id in [8, 9, 10] {
        client_b.err(
            "activityStarPlayOpen.receiveGift",
            vargs![locked_id],
            "level_not_enough",
        );
    }
    let gb5 = client_b.ok_env("activityStarPlayOpen.receiveGift", vargs![5]);
    assert_catalog_valid("activityStarPlayOpen.receiveGift", &[Value::Int(5)], &gb5);
    assert_eq!(gb5.ret.i64("id"), Some(5));

    let pre_star_gold = mid_user.i64("gold").unwrap();
    let pre_star_copper = parse_copper(&mid_user) as i64;
    let pre_29011 = sum_bag_template_count(&mid_bag, "item", 29_011);
    let pre_29014 = sum_bag_template_count(&mid_bag, "item", 29_014);
    let pre_27725 = sum_bag_template_count(&mid_bag, "item", 27_725);
    let pre_33301 = sum_bag_template_count(&mid_bag, "item", 33_301);

    let _ = client_a.drain_pushes();
    let g1 = client_a.ok_env("activityStarPlayOpen.receiveGift", vargs![1]);
    assert_catalog_valid("activityStarPlayOpen.receiveGift", &[Value::Int(1)], &g1);
    assert_eq!(g1.ret.i64("id"), Some(1));
    let Value::Array { dense: g1_rw, .. } = g1.ret.get_field("reward").unwrap() else {
        panic!("reward")
    };
    assert_eq!(g1_rw.len(), 1);
    let star_pushes = client_a.drain_pushes();
    assert!(star_pushes
        .iter()
        .any(|p| p.callback_name.as_deref() == Some("user.updateUser")));
    assert!(star_pushes
        .iter()
        .any(|p| p.callback_name.as_deref() == Some("bag.update")));

    let g4 = client_a.ok_env("activityStarPlayOpen.receiveGift", vargs![4]);
    assert_catalog_valid("activityStarPlayOpen.receiveGift", &[Value::Int(4)], &g4);
    let g10 = client_a.ok_env("activityStarPlayOpen.receiveGift", vargs![10]);
    assert_catalog_valid("activityStarPlayOpen.receiveGift", &[Value::Int(10)], &g10);

    for dup_id in [1, 4, 10] {
        client_a.err(
            "activityStarPlayOpen.receiveGift",
            vargs![dup_id],
            "already_claimed",
        );
    }

    // Authentic `starPlay_sign` level rewards: Lv.20/30 grant 33301/33302; Lv.40/50 locked for Lv.35
    client_a.ok("activityStarPlaySignOpen.receiveReward", vargs![20]);
    client_a.err(
        "activityStarPlaySignOpen.receiveReward",
        vargs![40],
        "level_not_enough",
    );

    let post_star_user = client_a.call_rpc("user.getUser", vargs![], false).ret;
    assert_eq!(post_star_user.i64("gold"), Some(pre_star_gold));
    assert_eq!(parse_copper(&post_star_user) as i64, pre_star_copper);
    let post_star_bag = client_a.call_rpc("bag.bagInfo", vargs![], false).ret;
    assert_eq!(
        sum_bag_template_count(&post_star_bag, "item", 29_011),
        pre_29011 + 1
    );
    assert_eq!(
        sum_bag_template_count(&post_star_bag, "item", 29_014),
        pre_29014 + 1
    );
    assert_eq!(
        sum_bag_template_count(&post_star_bag, "item", 27_725),
        pre_27725 + 1
    );
    assert_eq!(
        sum_bag_template_count(&post_star_bag, "item", 33_301),
        pre_33301 + 1
    );

    // === Fresh TCP Reconnect + Cold WAL Server Restart Verification ===
    drop(client_a);
    drop(client_b);
    let (mut reconn_client, _, _) = login_and_enter(
        http_addr,
        tcp_addr,
        "issue3_player_alpha",
        1,
        "ChiếnThầnA6",
        Some(uid_a),
    );
    let reconn_star = reconn_client.ok_env("activityStarPlayOpen.getInfo", vargs![]);
    assert_catalog_valid("activityStarPlayOpen.getInfo", &[], &reconn_star);
    assert_eq!(reconn_star.ret.get_field("1"), Some(&Value::Bool(true)));
    assert_eq!(reconn_star.ret.get_field("4"), Some(&Value::Bool(true)));
    assert!(reconn_star.ret.get_field("2").is_none());
    drop(reconn_client);

    server.shutdown();
    let server2 = RunningServer::start(cfg).expect("cold restart RunningServer");
    let (mut cold_client, _, _) = login_and_enter(
        server2.http_addr,
        server2.tcp_addr,
        "issue3_player_alpha",
        1,
        "ChiếnThầnA6",
        Some(uid_a),
    );
    let cold_user = cold_client.call_rpc("user.getUser", vargs![], false).ret;
    assert_eq!(
        cold_user.i64("execution"),
        Some(pre_exec - expected_exec_spent)
    );
    assert_eq!(cold_user.i64("level"), Some(i64::from(expected_lv)));
    assert_eq!(cold_user.i64("exp"), Some(expected_exp as i64));
    assert_eq!(cold_user.i64("gold"), Some(pre_star_gold));

    let cold_copy_list = cold_client.call_rpc("copy.getList", vargs![1], false).ret;
    let cold_c1001 = cold_copy_list
        .get_field("copyData")
        .and_then(|cd| cd.get_field("1001"))
        .unwrap();
    assert_eq!(cold_c1001.i64("star"), Some(15));
    assert_eq!(cold_c1001.i64("pass_strongh"), Some(5));
    assert_eq!(cold_c1001.i64("prize"), Some(1));
    assert!(cold_copy_list
        .get_field("copyData")
        .and_then(|cd| cd.get_field("1002"))
        .is_some());
    let cold_copy_chap = cold_client
        .call_rpc("copy.getCopy", vargs![1001], false)
        .ret;
    assert_eq!(
        cold_copy_chap
            .get_field("va_copy")
            .and_then(|vc| vc.get_field("100106"))
            .and_then(|s| s.get_field("normal_star"))
            .and_then(Value::as_i64),
        Some(3)
    );

    let cold_star = cold_client.ok("activityStarPlayOpen.getInfo", vargs![]);
    assert_eq!(cold_star.get_field("1"), Some(&Value::Bool(true)));
    assert_eq!(cold_star.get_field("4"), Some(&Value::Bool(true)));
    assert_eq!(cold_star.get_field("10"), Some(&Value::Bool(true)));
    cold_client.err_all(&[
        (
            "activityStarPlayOpen.receiveGift",
            vargs![1],
            "already_claimed",
        ),
        (
            "activityStarPlaySignOpen.receiveReward",
            vargs![20],
            "already_claimed",
        ),
        (
            "activityStarPlaySignOpen.receiveReward",
            vargs![50],
            "level_not_enough",
        ),
    ]);
    let cold_bag = cold_client.call_rpc("bag.bagInfo", vargs![], false).ret;
    assert_eq!(
        sum_bag_template_count(&cold_bag, "item", 17_002),
        sum_bag_template_count(&mid_bag, "item", 17_002)
    );
    assert_eq!(
        sum_bag_template_count(&cold_bag, "item", 29_011),
        pre_29011 + 1
    );
    assert_eq!(
        sum_bag_template_count(&cold_bag, "item", 27_725),
        pre_27725 + 1
    );
    assert_eq!(
        sum_bag_template_count(&cold_bag, "item", 33_301),
        pre_33301 + 1
    );

    drop(cold_client);
    server2.shutdown();
}

#[test]
fn cross_repo_kestrel_canvas_cpp_client_against_strict_gserver() {
    let manifest_dir = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    let relay_root = manifest_dir.parent().unwrap().parent().unwrap();
    let runner = relay_root.join("tools").join("run_kestrel_wire_test.py");
    if !runner.is_file() {
        return;
    }

    // Locate sibling kestrel-canvas checkout if present in the workspace
    let mut kestrel_dir: Option<PathBuf> = None;
    if let Ok(env_dir) = std::env::var("KESTREL_CANVAS_DIR") {
        let p = PathBuf::from(env_dir);
        if p.join("tests/test_cobalt_relay_e2e.cpp").is_file()
            && p.join("tools/run_cobalt_relay_e2e.py").is_file()
        {
            kestrel_dir = Some(p);
        }
    }
    if kestrel_dir.is_none() {
        if let Some(ws_parent) = relay_root.parent() {
            for name in ["kestrel-canvas", "repo"] {
                let cand = ws_parent.join(name);
                if cand.join("tests/test_cobalt_relay_e2e.cpp").is_file()
                    && cand.join("tools/run_cobalt_relay_e2e.py").is_file()
                {
                    kestrel_dir = Some(cand);
                    break;
                }
            }
        }
    }
    let Some(kdir) = kestrel_dir else {
        // Standalone cobalt-relay CI without sibling C++ repo still runs the full Rust strict E2E above
        return;
    };

    // Require python3 and g++ on POSIX when sibling C++ checkout is present
    let has_gpp = std::process::Command::new("g++")
        .arg("--version")
        .output()
        .map(|o| o.status.success())
        .unwrap_or(false);
    let has_py3 = std::process::Command::new("python3")
        .arg("--version")
        .output()
        .map(|o| o.status.success())
        .unwrap_or(false);
    if !has_gpp || !has_py3 {
        return;
    }

    let gserver_exe = env!("CARGO_BIN_EXE_gserver");
    let status = std::process::Command::new("python3")
        .arg(&runner)
        .arg("--kestrel-dir")
        .arg(&kdir)
        .arg("--gserver-bin")
        .arg(gserver_exe)
        .status()
        .expect("spawn run_kestrel_wire_test.py");
    assert!(
        status.success(),
        "live kestrel-canvas C++17 client <-> cobalt-relay strict E2E test failed"
    );
}

#[test]
fn wave2_raffle_shops_vip_and_s2c_ordering_e2e() {
    let (_tmp, _cfg, server) = boot_strict("w2_raffle_shops");

    let (mut client, uid, _) = wave2_login_and_enter(
        server.http_addr,
        server.tcp_addr,
        "w2_raffle_alpha",
        1,
        "TriệuTửLongW2",
        None,
    );
    assert!(uid > 0);

    // Fund player generously via GM commands for exhaustive raffle & shop testing
    client.gms(&[
        "/level 85",
        "/vip 12",
        "/gold 500000",
        "/silver 20000000",
        "/item 16011 15",
        "/item 16012 40",
        "/item 16013 40",
        "/item 19009 20",
        "/item 19056 20",
        "/item 19144 60",
        "/item 19074 110",
        "/item 19207 20",
        "/item 16001 20",
    ]);
    let _ = client.drain_pushes();

    // 1. B-09 & B-12 S2C Envelope Ordering + Tavern Raffle (`raffle.*` & `tmRaffle.*`)
    client.ok("raffle.getInfo", vargs![]);

    // 10-pull on Divine pool (`2`) -> `re.hero.new` / `bag.update` MUST arrive BEFORE `main_env`,
    // and `user.updateUser` MUST arrive AFTER `main_env` with numeric `copper`!
    let (envs_10, m_idx_10, main_10) = client.call_rpc_with_raw_ordered(
        "raffle.multiRaffle",
        vargs![2],
        None,
        Some("user.updateUser"),
    );
    assert_eq!(main_10.err, "ok");
    let Value::Array { dense: rw10, .. } = main_10.ret.get_field("reward").expect("reward array")
    else {
        panic!("expected reward array on raffle.multiRaffle");
    };
    assert_eq!(rw10.len(), 10);

    let mut saw_pre_state_push = false;
    let mut saw_post_user_push = false;
    for (idx, env) in envs_10.iter().enumerate() {
        match env.callback_name.as_deref() {
            Some("re.hero.new") | Some("bag.update") => {
                assert!(
                    idx < m_idx_10,
                    "B-09: state push {:?} at {idx} must precede main_env at {m_idx_10}",
                    env.callback_name
                );
                saw_pre_state_push = true;
            }
            Some("user.updateUser") => {
                assert!(
                    idx > m_idx_10,
                    "B-12: user.updateUser at {idx} must follow main_env at {m_idx_10}"
                );
                assert!(
                    matches!(
                        env.ret.get_field("copper"),
                        Some(Value::Int(_) | Value::Double(_))
                    ),
                    "user.updateUser copper must be numeric, got {:?}",
                    env.ret.get_field("copper")
                );
                saw_post_user_push = true;
            }
            _ => {}
        }
    }
    assert!(
        saw_pre_state_push,
        "multiRaffle must emit pre-callback state push"
    );
    assert!(
        saw_post_user_push,
        "multiRaffle must emit post-callback user.updateUser"
    );

    // `tmRaffle.multiRaffle` -> emits `re.tmHero.new` / `tmBag.update` BEFORE and `tmUser.updateUser` AFTER!
    let (tm_envs, tm_midx, tm_main) = client.call_rpc_with_raw_ordered(
        "tmRaffle.multiRaffle",
        vec![Value::Int(2)],
        None,
        Some("tmUser.updateUser"),
    );
    assert_eq!(tm_main.err, "ok");
    for (idx, env) in tm_envs.iter().enumerate() {
        match env.callback_name.as_deref() {
            Some("re.tmHero.new") | Some("tmBag.update") => assert!(idx < tm_midx),
            Some("tmUser.updateUser") => assert!(idx > tm_midx),
            _ => {}
        }
    }

    // `raffle.singleRaffle` (`[2]`), `raffle.autoRaffle` (multi-pull up to 10 warrior tokens `16011`),
    // `raffle.buyToken` (`5` Gold -> `5` `16013`), `raffle.raffleHot` (`pos = 0`), `raffle.refreshHotByHand`,
    // `raffle.raffleRed` (`pos = 0`), `recruitment.*`, `chat.getLastMainPop`
    client.ok("raffle.singleRaffle", vargs![2]);
    let auto_r = client.ok("raffle.autoRaffle", vargs![]);
    if let Some(Value::Array { dense: arw, .. }) = auto_r.get_field("reward") {
        assert_eq!(
            arw.len(),
            5,
            "autoRaffle must pull all 5 daily free warrior draws at once"
        );
    }

    let pre_buy_tok_gold = client
        .call_rpc("user.getUser", vargs![], false)
        .ret
        .i64("gold")
        .unwrap();
    client.ok("raffle.buyToken", vargs![5]);
    let post_buy_tok_gold = client
        .call_rpc("user.getUser", vargs![], false)
        .ret
        .i64("gold")
        .unwrap();
    assert_eq!(
        pre_buy_tok_gold - post_buy_tok_gold,
        5,
        "raffle.buyToken(5) must cost 5 Gold (1 Gold = 1 Recruit Seal 16013)"
    );

    // Hot & Red limit pools with 0-based `pos = 0` (`RaffleProxy.lua`)
    client.ok_all(&[
        ("raffle.raffleHot", vargs![0, 1]),
        ("raffle.refreshHotByHand", vargs![]),
        ("raffle.raffleRed", vargs![0, 1]),
    ]);

    // Accumulate enough Divine luck to claim `raffle.receiveLuckHeroGift` (`500` plain Int)
    for _ in 0..3 {
        client.ok("raffle.multiRaffle", vargs![2]);
    }
    client.ok_all(&[
        ("raffle.receiveLuckHeroGift", vargs![500, 0]),
        ("recruitment.getInfo", vargs![]),
        ("recruitment.receiveActiveReward", vargs![1]),
        ("chat.getLastMainPop", vargs![]),
    ]);

    // 2. All Secondary Raffles (incl. `{ boxId = 1 }` named map arg!)
    client.ok_all(&[
        ("godarmRaffle.getInfo", vargs![]),
        ("godarmRaffle.singleRaffle", vargs![]),
        ("tmGodarmRaffle.multiRaffle", vargs![]),
        ("heroLegendRaffle.getInfo", vargs![]),
        ("heroLegendRaffle.buyToken", vargs![2000]),
        ("tmHeroLegendRaffle.raffle", vargs![5]),
        ("activitySoulStoneRecruit.getInfo", vargs![]),
    ]);
    for _ in 0..5 {
        client.ok("activitySoulStoneRecruit.raffle", vargs![1, true]);
    }
    // Named map argument `{ boxId = 1 }` on `activitySoulStoneRecruit.openBox` (`score >= 50`)!
    let (_, _, ss_box) = client.call_rpc_with_raw_ordered(
        "activitySoulStoneRecruit.openBox",
        vec![],
        Some(tmap! { "boxId" => 1 }),
        None,
    );
    assert_eq!(
        ss_box.err, "ok",
        "openBox with {{boxId=1}} failed: {ss_box:?}"
    );

    client.ok("activityFamousRaffle.getInfo", vargs![]);
    for _ in 0..10 {
        client.ok("activityFamousRaffle.raffle", vargs![1, 1, true]);
    }
    let (_, _, fam_box) = client.call_rpc_with_raw_ordered(
        "activityFamousRaffle.openBox",
        vec![],
        Some(tmap! { "boxId" => 1 }),
        None,
    );
    assert_eq!(fam_box.err, "ok");

    client.ok_all(&[
        ("activityTopAnimalRecruit.getInfo", vargs![]),
        ("tmActivityTopAnimalRecruit.raffle", vargs![1, false]),
        ("raffleArm.getInfo", vargs![]),
        ("tmRaffleArm.raffle", vargs![1]),
    ]);

    // 3. `tmUser.buyCopper` 1-based Dense Array + VIP-0 Gift + Stamina/Execution
    let (bc_envs, bc_midx, bc_main) = client.call_rpc_with_raw_ordered(
        "tmUser.buyCopper",
        vargs![3],
        None,
        Some("tmUser.updateUser"),
    );
    assert_eq!(bc_main.err, "ok");
    let Value::Array {
        dense: bc_rows,
        assoc: bc_assoc,
    } = &bc_main.ret
    else {
        panic!(
            "BuyCoinPanel.lua:187 requires 1-based dense array, got {:?}",
            bc_main.ret
        );
    };
    assert!(bc_assoc.is_empty(), "buyCopper array must be purely dense");
    assert_eq!(bc_rows.len(), 3);
    for row in bc_rows {
        let Value::Array { dense: pair, .. } = row else {
            panic!("each buyCopper entry must be [mult, silver]");
        };
        assert_eq!(pair.len(), 2);
        assert!(pair[1].as_i64().unwrap_or(0) >= 100_000);
    }
    assert!(
        bc_envs
            .iter()
            .position(|e| e.callback_name.as_deref() == Some("tmUser.updateUser"))
            .unwrap()
            > bc_midx
    );

    // VIP-0 gift (`args = [0]`) returning `"ok"` (`VipProxy.lua`)!
    let vip0 = client.ok("user.buyVipGift", vargs![0]);
    assert_eq!(vip0.as_str(), Some("ok"));
    client.err("user.buyVipGift", vargs![0], "vip_gift_already_bought");
    client.ok_all(&[
        ("tmUser.getVipGiftInfo", vargs![]),
        ("tmUser.buyExecution", vargs![1]),
        ("tmUser.buyStamina", vargs![1]),
    ]);

    // 4. All Shops & Extended Currencies (`GoldShop 8`, `MysteryShop 12`, `ArenaShop 2`,
    //    `SoulShop 3`, `TowerShop 7`, `AwakeShop 10`, `Trader`, `BabelShop`, `ActivityShop`)
    // 4a. GoldShop (`8`) stepped pricing
    let gs_info = client.ok("shop.getInfo", vargs![8]);
    let (gs_gk, gs_idx, gs_id) = pick_first_shop_offer(&gs_info);
    let g_before_1 = client
        .call_rpc("user.getUser", vargs![], false)
        .ret
        .i64("gold")
        .unwrap();
    client.ok("shop.buy", vargs![8, gs_gk.clone(), gs_idx, gs_id, 1]);
    let g_after_1 = client
        .call_rpc("user.getUser", vargs![], false)
        .ret
        .i64("gold")
        .unwrap();
    client.ok("shop.buy", vargs![8, gs_gk, gs_idx, gs_id, 1]);
    let g_after_2 = client
        .call_rpc("user.getUser", vargs![], false)
        .ret
        .i64("gold")
        .unwrap();
    let cost_1 = g_before_1 - g_after_1;
    let cost_2 = g_after_1 - g_after_2;
    assert!(
        cost_1 > 0 && cost_2 >= cost_1,
        "GoldShop stepped price must be positive and non-decreasing ({cost_1} -> {cost_2})"
    );

    // 4b. MysteryShop (`12`) + `shop.refresh` + `shop.multiRefresh` + `SoulShop` (`3`)
    client.ok_all(&[("shop.getInfo", vargs![12]), ("shop.refresh", vargs![12])]);
    let mys_multi = client.ok("shop.multiRefresh", vargs![12]);
    let (mys_gk, mys_idx, mys_id) = pick_first_shop_offer(&mys_multi);
    // Ensure enough `hero_soul` via SoulShop/raffle or stage before buying if currency is soul
    let soul_info = client.call_rpc("shop.getInfo", vargs![3], false);
    let (s_gk, s_idx, s_id) = pick_first_shop_offer(&soul_info.ret);
    client.ok("shop.buy", vargs![3, s_gk, s_idx, s_id, 1]);
    let _ = (mys_gk, mys_idx, mys_id);

    // 4c. Earn `arena_coin` via Arena sweep, then spend in `ArenaShop` (`2`) and verify exact sync!
    client.ok_all(&[
        ("arena.enterArena", vargs![]),
        ("arena.sweep", vargs![1, 5]),
        ("arena.fetchReward", vargs![]),
    ]);
    let arena_coin_before = client
        .call_rpc("user.getUser", vargs![], false)
        .ret
        .i64("arena_coin")
        .unwrap_or(0);
    assert!(
        arena_coin_before >= 200,
        "expected arena_coin >= 200, got {arena_coin_before}"
    );
    let ar_shop = client.call_rpc("shop.getInfo", vargs![2], false);
    let ar_gk = ar_shop.ret.i64("goods_key").unwrap_or(0).to_string();
    // Slot idx=7 (`id=7`, `shop.db:arena_ware`) costs `1500` `arena_coin`
    client.ok("shop.buy", vargs![2, ar_gk, 7, 7, 1]);
    let arena_coin_after = client
        .call_rpc("user.getUser", vargs![], false)
        .ret
        .i64("arena_coin")
        .unwrap_or(0);
    assert_eq!(
        arena_coin_before - arena_coin_after,
        1500,
        "spent arena_coin must sync back to PlayerStore without.max() resurrection"
    );

    // 4d. Earn `tower_num` via sequential `dota.pass` (1..=5 -> box floor 5), then spend in `tmShop` (`TowerShop = 7`)!
    client.gms(&["/level 100", "/hero 102", "/hero 201", "/hero 301"]);
    client.err("dota.openBox", vargs![], "box_not_available");
    for fl in 1..=5 {
        client.ok_all(&[("dota.attack", vargs![fl]), ("dota.pass", vargs![fl, true])]);
    }
    client.ok_all(&[
        ("dota.openBox", vargs![]),
        ("dota.reset", vargs![]),
        ("dota.sweep", vargs![]),
    ]);
    let tw_shop = client.ok("shop.getInfo", vargs![7]);
    let (tw_gk, tw_idx, tw_id) = pick_first_shop_offer(&tw_shop);
    client.ok("shop.buy", vargs![7, tw_gk, tw_idx, tw_id, 1]);
    let tm_gs = client.ok("tmShop.getInfo", vargs![8]);
    let (tm_gk, tm_idx, tm_id) = pick_first_shop_offer(&tm_gs);
    client.ok("tmShop.buy", vargs![8, tm_gk, tm_idx, tm_id, 1]);

    // 4e. AwakeShop (`10` — real IDs `>= 365`, offer 1 `id=365` costs `162` Gold!)
    let aw_shop = client.ok("shop.getInfo", vargs![10]);
    let (aw_gk, aw_idx, aw_id) = pick_first_shop_offer(&aw_shop);
    assert!(
        aw_id >= 365,
        "AwakeShop offer IDs must start at 365, got {aw_id}"
    );
    client.ok("shop.buy", vargs![10, aw_gk, aw_idx, aw_id, 1]);

    // 4f. TraderShop (`timeMachineTrader.*`), BabelTowerShop, LimitShop, WeekendShop, ScoreShop
    client.ok_all(&[
        ("timeMachineTrader.getInfo", vargs![]),
        ("traderShop.buyFreeGift", vargs![1]),
        ("traderShop.recvFundReward", vargs![1]),
        ("babeltowerShop.getShopInfo", vargs![]),
        ("limitShop.getInfo", vargs![]),
        ("limitShop.buy", vargs![1, 1]),
        ("weekendShop.buy", vargs![1, 1]),
        ("scoreShop.buy", vargs![1, 1]),
    ]);

    // Verify strict-RPC town/barrage/friend/carnival probes return err="ok" with expected shapes
    for m in [
        "newYearGift.enter",
        "newYearGift.leave",
        "newYearGift.getInfo",
        "friendEnergy.getReceiveEnergyList",
        "friend.getRequestFriendList",
        "friend.getRecommendFriendList",
        "opencarnivaltwo.getOpenAchieve",
        "opencarnivalthree.getOpenAchieve",
    ] {
        client.ok(m, vargs![]);
    }

    drop(client);
    server.shutdown();
}

#[test]
fn wave2_bag_sell_use_openbox_furnace_compose_squad_hero_forge_tm_e2e() {
    let (_tmp, _cfg, server) = boot_strict("w2_player_tm");

    let (mut client, uid, _) = wave2_login_and_enter(
        server.http_addr,
        server.tcp_addr,
        "w2_player_beta",
        1,
        "QuanVũW2TM",
        None,
    );

    client.gms(&[
        "/level 90",
        "/vip 12",
        "/gold 500000",
        "/silver 50000000",
        "/item 10028 10",
        "/item 33001 5",
        "/item 30011 5",
        "/item 33003 5",
        "/item 3113002 40",
        "/item 3220021 2",
        "/item 3220022 2",
        "/item 3220023 2",
        "/item 3200105 20",
        "/item 3304001 40",
        "/item 3500401 80",
        "/item 3430001 80",
        "/item 3601001 50",
        "/item 5500001 50",
        "/item 1000101 6",
        "/item 10001 5",
        "/item 701001 2",
        "/item 50406 80",
        "/item 200101 1",
        "/item 200102 1",
        "/item 1400001 1",
        "/item 182003 1",
        "/item 10010 500",
        "/item 10014 50",
        "/item 10015 50",
        "/item 10016 50",
        "/item 10017 20",
        "/item 10018 20",
        "/hero 406",
        "/hero 406",
        "/hero 426",
    ]);
    let _ = client.drain_pushes();

    // 1. 0-Indexed Lua `args[0]` Selling + Refinery Selling (`tmBag.sellItems`, `tmRefinery.*`)
    let bag0 = client.call_rpc("tmBag.bagInfo", vargs![], false).ret;
    let (gid_16012, iid_16012) =
        find_bag_entry_by_tid(&bag0, "item", 16_012).expect("starter 16012");
    let (gid_22102, iid_22102) =
        find_bag_entry_by_tid(&bag0, "item", 22_102).expect("starter 22102");

    // `tmBag.sellItems` with authentic Lua 0-indexed nested table:
    // `args = { [0] = { [0] = gid, [1] = item_id, [2] = 3 } }`
    let sell_inner = Value::Array {
        dense: vec![Value::Int(iid_16012 as i32), Value::Int(3)],
        assoc: vec![("0".to_string(), Value::Int(gid_16012))],
    };
    let sell_outer = Value::Array {
        dense: vec![],
        assoc: vec![("0".to_string(), sell_inner)],
    };
    let (sell_envs, sell_midx, sell_main) = client.call_rpc_with_raw_ordered(
        "tmBag.sellItems",
        vec![],
        Some(sell_outer),
        Some("tmUser.updateUser"),
    );
    assert_eq!(sell_main.err, "ok");
    assert_eq!(sell_main.ret.as_str(), Some("ok"));
    assert!(
        sell_envs
            .iter()
            .position(|e| e.callback_name.as_deref() == Some("tmBag.update"))
            .unwrap()
            < sell_midx
    );

    // `tmRefinery.refineryFragment`, `tmRefinery.refinerySoul`, `tmRefinery.refineryHeroLegend`
    let (frag_gid, _) =
        find_bag_entry_by_tid(&bag0, "fragment", 3_113_001).expect("starter armFrag");
    client.ok("tmRefinery.refineryFragment", vargs![tdense![frag_gid]]);
    let (soul_gid, _) = find_bag_entry_by_tid(&bag0, "soul", 50_406).expect("50406 soul");
    client.ok("tmRefinery.refinerySoul", vargs![tdense![soul_gid]]);
    let (hl_gid, _) =
        find_bag_entry_by_tid(&bag0, "hero_legend", 701_001).expect("701001 heroLegend");
    client.ok("tmRefinery.refineryHeroLegend", vargs![tdense![hl_gid]]);

    // 2. 0-Indexed `tmExchange.useItemInBag`, `useItemInBagByTpl`, `openRandgiftBox*` & Bag Expansion
    // Lua 0-indexed `args[0] = gid, args[1] = item_id, args[2] = 2`!
    let use_raw = Value::Array {
        dense: vec![Value::Int(iid_22102 as i32), Value::Int(2)],
        assoc: vec![("0".to_string(), Value::Int(gid_22102))],
    };
    let (_, _, use_env) = client.call_rpc_with_raw_ordered(
        "tmExchange.useItemInBag",
        vec![],
        Some(use_raw),
        Some("tmUser.updateUser"),
    );
    assert_eq!(use_env.err, "ok");
    assert_eq!(use_env.ret.i64("execution"), Some(50));

    client.ok_all(&[
        ("tmExchange.useItemInBagByTpl", vargs![22_202, 2]),
        ("tmExchange.getOpenBoxInfo", vargs![]),
        ("tmExchange.openRandgiftBoxByKey", vargs![33_001, 2]),
        ("tmExchange.openRandgiftBoxByGold", vargs![33_003, 2]),
    ]);

    // Bag expansion (`tmBag.openGridByGold`, `tmBag.openGridByItem`, `tmUser.openHeroGrid`)
    client.ok_all(&[
        ("tmBag.openGridByGold", vargs![2, "arm"]),
        ("tmBag.openGridByItem", vargs![2, "treasure"]),
        ("tmUser.openHeroGrid", vargs![1]),
    ]);

    // 3. Synthesis (`tmExchange.compose*`, `quickCompose*` & `emExchange.composeTreasure`)
    let (ch_envs, ch_midx, ch_main) = client.call_rpc_with_raw_ordered(
        "tmExchange.composeHero",
        vec![Value::Int(50_101), Value::Int(1)],
        None,
        Some("tmUser.updateUser"),
    );
    assert_eq!(ch_main.err, "ok");
    let composed_hid = ch_main.ret.i64("hid").unwrap();
    assert!(
        ch_envs
            .iter()
            .position(|e| e.callback_name.as_deref() == Some("re.tmHero.new"))
            .unwrap()
            < ch_midx
    );

    // Equipment compose (`3_113_002` x20 -> `113_002`) + `quickComposeArm` (remaining x20 -> `113_002`)
    client.ok_all(&[
        ("tmExchange.composeArm", vargs![3_113_002, 1]),
        ("tmExchange.quickComposeArm", vargs![]),
    ]);

    // Client typo `emExchange.composeTreasure` (`3_220_021..=3_220_023` -> `182_002`) + `oneKeycomposeTreasure` + `composeTreasureByFragment`
    client.ok_all(&[
        ("emExchange.composeTreasure", vargs![182_002, 1]),
        ("tmExchange.oneKeycomposeTreasure", vargs![182_002]),
        ("tmExchange.composeTreasureByFragment", vargs![3_200_105, 1]),
    ]);

    // Awake (`x2`), GodArm (`x2`), Pet (`x2`), GodAnimal, TopAnimal, Gem, Normal
    client.ok_all(&[
        ("tmExchange.composeAwake", vargs![3_304_001, 1]),
        ("tmExchange.quickComposeAwake", vargs![]),
        ("tmExchange.composeGodArm", vargs![3_500_401, 1]),
        ("tmExchange.quickComposeGodArm", vargs![]),
        ("tmExchange.composePet", vargs![3_430_001, 2]),
        ("tmExchange.composeGodAnimal", vargs![3_601_001, 1]),
        ("tmExchange.composeTopAnimal", vargs![5_500_001, 1]),
        ("tmExchange.composeGem", vargs![1_000_101, 1]),
        ("tmExchange.quickComposeGem", vargs![]),
    ]);
    // Non-composable normal consumables (e.g. 10_001 Đá Tẩy Luyện) must be rejected instead of destroyed
    let bad_compose = client.call_rpc("tmExchange.composeNormal", vargs![10_001, 1], false);
    assert_ne!(
        bad_compose.err, "ok",
        "non-composable normal item 10_001 must not synthesize into 10_002"
    );

    // 4. Squad, Battle Grid (`{"2","3","5","6","8","9"}`), Slot Gear & Spirit (`tmFormation.*`)
    let f_get = client.ok("tmFormation.get", vargs![]);
    let grid_val = f_get.get_field("formation").unwrap_or(&f_get);
    let Value::Object(f_cells) = grid_val else {
        panic!(
            "expected 6-cell battle grid map from tmFormation.get, got {:?}",
            f_get
        );
    };
    let valid_cells = ["2", "3", "5", "6", "8", "9"];
    assert!((1..=6).contains(&f_cells.iter().count()));
    for (k, _) in f_cells.iter() {
        assert!(
            valid_cells.contains(&k),
            "tmFormation.get emitted illegal grid cell key `{k}`"
        );
    }

    // Locate bench heroes `406` (two copies) and `426`
    let all_h = client.call_rpc("tmHero.getAllHeroes", vargs![], false).ret;
    let mut hids_406 = Vec::new();
    let mut hid_426 = 0i64;
    if let Value::Object(hm) = &all_h {
        for (_, hv) in hm.iter() {
            let htid = hv.i64("htid").unwrap_or(0);
            let hid = hv.i64("hid").unwrap_or(0);
            if htid == 406 {
                hids_406.push(hid);
            } else if htid == 426 {
                hid_426 = hid;
            }
        }
    }
    assert!(hids_406.len() >= 2 && hid_426 > 0);
    let main_406 = hids_406[0] as i32;
    let sac_406 = hids_406[1] as i32;

    client.ok_all(&[
        (
            "tmFormation.setHeroToPosition",
            vargs![composed_hid as i32, 2],
        ),
        ("tmFormation.setHeroToPosition", vargs![main_406, 3]),
    ]);
    // If GM `/hero 426` auto-deployed `hid_426` into squad `position`, unset it first before placing in Partner!
    if let Value::Array {
        dense: sq_slots, ..
    } = client.call_rpc("tmFormation.getHeroes", vec![], false).ret
    {
        for (idx, v) in sq_slots.iter().enumerate() {
            if v.as_i64() == Some(hid_426) {
                let unset_res = client.call_rpc(
                    "tmFormation.unsetHeroFromPosition",
                    vec![Value::Int((idx + 1) as i32)],
                    false,
                );
                assert_eq!(unset_res.err, "ok");
                assert_eq!(unset_res.ret, Value::Bool(true));
            }
        }
    }
    assert_eq!(
        client
            .call_rpc("tmFormation.openPartner", vec![Value::Int(7)], false)
            .err,
        "ok"
    );
    let set_partner_res = client.ok("tmFormation.setPartner", vargs![7, hid_426 as i32]);
    assert_eq!(set_partner_res, Value::Bool(true));
    client.ok_all(&[
        ("tmFormation.unsetMultiPartner", vargs![]),
        ("tmFormation.openBuddy", vargs![1]),
        ("tmFormation.setBuddy", vargs![1, hid_426 as i32]),
        ("tmFormation.buddyLvUp", vargs![1]),
        ("tmFormation.rebornBuddy", vargs![1]),
        ("tmFormation.activateMorePower", vargs![1]),
        ("tmFormation.morePowerAutoLvUp", vargs![1]),
        ("tmFormation.getOtherPositionInfo", vargs![uid as i32]),
    ]);

    // Equip Arm, Treasure, GodAnimal, TopAnimal, and Spirit onto Squad Slot 1/2
    let bag1 = client.call_rpc("tmBag.bagInfo", vargs![], false).ret;
    let (gid_weap, iid_weap) =
        find_bag_entry_by_tid(&bag1, "arm", 112_001).expect("starter weapon");
    let (_, iid_treas) =
        find_bag_entry_by_tid(&bag1, "treasure", 182_001).expect("starter treasure");
    let (_, iid_mat_treas) =
        find_bag_entry_by_tid(&bag1, "treasure", 182_003).expect("material treasure");
    let (_, iid_ga) =
        find_bag_entry_by_tid(&bag1, "god_animal", 601_001).expect("600101 godAnimal");
    let (_, iid_ta) =
        find_bag_entry_by_tid(&bag1, "top_animal", 5_400_001).expect("5400101 topAnimal");
    let (_, iid_sp1) = find_bag_entry_by_tid(&bag1, "spirit", 200_101).expect("200101 spirit");

    client.ok_all(&[
        ("tmFormation.addArming", vargs![1, 1, gid_weap]),
        (
            "tmHero.addMultiArming",
            vargs![1, tmap! { "5" => iid_treas as i32 }],
        ),
        ("tmFormation.transferArming", vargs![1, 2, 1]),
        ("tmFormation.addGodAnimal", vargs![1, iid_ga as i32]),
        ("tmFormation.removeGodAnimal", vargs![1]),
        ("tmFormation.addTopAnimal", vargs![1, iid_ta as i32]),
        ("tmFormation.removeTopAnimal", vargs![1]),
        ("spirit.addSpirit", vargs![1, 1, iid_sp1 as i32]),
        ("spirit.transferSpirit", vargs![1, 2, 1]),
        ("spirit.removeSpirit", vargs![2, 1]),
    ]);

    // 5. Hero Progression, Evolve, Star, Wash, Pill, Dress, Gold Tier & Forge
    let lv_up = client.ok("tmHero.heroLevelUp", vargs![main_406, 10]);
    assert!(lv_up.get_field("oldLv").is_some());
    assert!(lv_up.i64("newlv").unwrap_or(0) > 1);
    assert!(lv_up.get_field("itemCost").is_some());

    client.ok_all(&[
        ("tmHero.upgrade", vargs![main_406]),
        ("tmHero.awake", vargs![main_406]),
        ("tmHero.lock", vargs![main_406]),
        ("tmHero.unlock", vargs![main_406]),
    ]);

    // Ensure `sac_406` is undeployed (GM `/hero 406` auto-fills open squad slots) before evolving!
    let pos_info_ev = client
        .call_rpc("tmFormation.getPositionInfo", vargs![], false)
        .ret;
    if let Some(pos_map) = pos_info_ev.get_field("position") {
        for slot in 2..=6 {
            let k = slot.to_string();
            if pos_map.get_field(&k).and_then(Value::as_i64) == Some(i64::from(sac_406)) {
                client.ok("tmFormation.unsetHeroFromPosition", vargs![slot]);
            }
        }
    }
    // Evolve `main_406` using real 1-arg Lua contract (`{ hid }` auto-picks unlocked undeployed `sac_406`!)
    let ev = client.ok("tmEvolve.doEvolve", vargs![main_406]);
    assert!(ev.i64("newEvolvelv").unwrap_or(0) >= 1);

    client.ok_all(&[
        ("chat.sendWorld", vargs!["/item 15005 50"]),
        ("chat.sendWorld", vargs!["/item 1200301 10"]),
        ("tmHerostar.levelUp", vargs![main_406]),
        ("tmWash.doWash", vargs![main_406, 1, 0]),
        ("tmWash.save", vargs![main_406]),
        ("heroPill.addPill", vargs![main_406]),
        ("tmHeroPill.reborn", vargs![main_406]),
        ("tmDress.wear", vargs![1]),
        ("tmDress.reinforce", vargs![1]),
        ("tmDress.rebornDress", vargs![1]),
    ]);
    for gold_rpc in [
        "tmHeroGold.upTier",
        "tmDarkGold.upTier",
        "tmPurpleGold.upTier",
        "tmColorGold.upTier",
        "tmNirvanaGold.upTier",
        "tmGildGold.upTier",
    ] {
        client.ok(gold_rpc, vargs![main_406]);
    }

    // Forge: `reinforceArm`, `autoReinforceArm` (`{ [item_id]: { level, upLevel } }`),
    // `upgradeArm`, `armWashRefresh` + `armWashApply`, `reinforceTreasure`, `upgradeTreasure`,
    // `reinforceSpirit`, `exploreSoul.explore`
    client.ok("tmForge.reinforceArm", vargs![iid_weap as i32, 5]);
    let auto_reinf = client.ok("tmForge.autoReinforceArm", vargs![2]);
    let weap_key = iid_weap.to_string();
    assert!(
        auto_reinf
            .get_field(&weap_key)
            .and_then(|s| s.get_field("level"))
            .is_some(),
        "autoReinforceArm must return {{ [item_id]: {{ level, upLevel }} }}"
    );
    client.ok_all(&[
        (
            "tmForge.upgradeArm",
            vargs![iid_weap as i32, tmap! { "10016" => 5 }],
        ),
        ("tmForge.armWashRefresh", vargs![iid_weap as i32, 0, 0]),
        ("tmForge.armWashApply", vargs![iid_weap as i32]),
        (
            "tmForge.reinforceTreasure",
            vargs![iid_treas as i32, tdense![iid_mat_treas as i32]],
        ),
        ("tmForge.upgradeTreasure", vargs![iid_treas as i32]),
    ]);
    // Hunt souls first (`tmExploreSoul.explore`) or decompose a fodder spirit so `spirit_coin` / fodder is earned, then reinforce `iid_sp1`!
    client.ok("tmExploreSoul.explore", vargs![5]);
    let bag_sp = client.call_rpc("tmBag.bagInfo", vargs![], false).ret;
    let mut fodder_sp = Vec::new();
    if let Some(Value::Object(m)) = bag_sp.get_field("spirit") {
        for (_, v) in m.iter() {
            if let Some(id) = v.i64("item_id") {
                if id != iid_sp1 {
                    fodder_sp.push(id as i32);
                }
            }
        }
    }
    assert!(
        !fodder_sp.is_empty(),
        "tmExploreSoul.explore must grant spirit items"
    );
    client.ok(
        "tmForge.reinforceSpirit",
        vargs![iid_sp1 as i32, tdense![fodder_sp[0]]],
    );

    // 6. Furnace Decompose & Reborn (`tmRefinery.refinery*`, `reborn*`, `resolveSpirit`, `soulSkill.refinery`)
    //    including currency loop (`refineryAwake -> AwakeArmCoin -> upgradeAwake`,
    //    `refineryGodArm -> GodarmCoin -> godArmUpgrade`)!
    // Unequip weapon & treasure first so we can test reborn/decompose cleanly
    client.ok_all(&[
        ("tmFormation.removeArming", vargs![2, 1]),
        ("tmFormation.removeArming", vargs![1, 5]),
        ("tmFormation.unsetHeroFromPosition", vargs![3]),
    ]);

    let bag2 = client.call_rpc("tmBag.bagInfo", vargs![], false).ret;
    // Collect two Awake (`304_001`), two GodArm (`500_401`), two Pet (`430_001`), crafted Arm (`113_002`),
    // crafted Treasure (`182_002`), Spirit (`200_102`), SoulSkill (`1_400_001`)
    let collect_iids = |sub: &str, tid: i64| -> Vec<i32> {
        let mut out = Vec::new();
        if let Some(Value::Object(m)) = bag2.get_field(sub) {
            for (_, v) in m.iter() {
                if v.i64("item_template_id") == Some(tid) {
                    if let Some(id) = v.i64("item_id") {
                        out.push(id as i32);
                    }
                }
            }
        }
        out
    };
    let awake_ids = collect_iids("awake", 304_001);
    let godarm_ids = collect_iids("god_arm", 500_401);
    let pet_ids = collect_iids("pet", 430_001);
    let arm_113002 = collect_iids("arm", 113_002);
    let tr_182002 = collect_iids("treasure", 182_002);
    let ss_1400101 = collect_iids("soul_skill", 1_400_001);

    // Decompose first Awake (`304_001`) & first GodArm (`500_401`) -> grants `AwakeArmCoin` & `GodarmCoin`,
    // then upgrade the second Awake & second GodArm, then Reborn them!
    client.ok_all(&[
        ("tmRefinery.refineryAwake", vargs![tdense![awake_ids[0]]]),
        ("tmForge.upgradeAwake", vargs![awake_ids[1]]),
        ("tmRefinery.rebornAwake", vargs![tdense![awake_ids[1]]]),
        ("tmRefinery.refineryGodArm", vargs![tdense![godarm_ids[0]]]),
        ("tmForge.godArmUpgrade", vargs![godarm_ids[1], 1]),
        ("tmRefinery.rebornGodArm", vargs![tdense![godarm_ids[1]]]),
    ]);

    // Reborn upgraded Hero (`main_406`), Arm (`iid_weap`), Treasure (`iid_treas`), Spirit (`iid_sp1`)
    client.ok_all(&[
        ("tmRefinery.rebornHero", vargs![tdense![main_406]]),
        ("tmRefinery.rebornArm", vargs![tdense![iid_weap as i32]]),
        (
            "tmRefinery.rebornTreasure",
            vargs![tdense![iid_treas as i32]],
        ),
        ("tmRefinery.rebornSpirit", vargs![tdense![iid_sp1 as i32]]),
    ]);

    // Remove `hid_426` from Buddy slot 1 (`hid = 0`) first so it returns to bench before decomposing!
    let clear_buddy = client.ok("tmFormation.setBuddy", vargs![1, 0]);
    assert_eq!(clear_buddy, Value::Bool(true));

    // Decompose bench Hero (`tmRefinery.refineryHeros` exact `NetConst.lua:179` spelling!),
    // Arm, Treasure, Pet, Spirit (`resolveSpirit`), TopAnimal (`tmRefinery.refineryTopAnimal`), SoulSkill (`soulSkill.refinery`)
    client.ok_all(&[
        ("tmRefinery.refineryHeros", vargs![tdense![hid_426 as i32]]),
        ("tmRefinery.refineryArm", vargs![tdense![arm_113002[0]]]),
        ("tmRefinery.refineryTreasure", vargs![tdense![tr_182002[0]]]),
        ("tmRefinery.refineryPet", vargs![tdense![pet_ids[0]]]),
        ("refinery.resolveSpirit", vargs![tdense![fodder_sp[1]]]),
        (
            "tmRefinery.refineryTopAnimal",
            vargs![tdense![iid_ta as i32]],
        ),
        ("soulSkill.refinery", vargs![tdense![ss_1400101[0]]]),
    ]);

    drop(client);
    server.shutdown();
}

#[test]
fn wave2_all_playable_modes_pipelined_resilience_and_b08_b19_restart_e2e() {
    let (_tmp, cfg, server) = boot_strict("w2_modes_restart");

    let (mut client, uid, _) = wave2_login_and_enter(
        server.http_addr,
        server.tcp_addr,
        "w2_modes_gamma",
        1,
        "LữBốW2Play",
        None,
    );

    client.gms(&[
        "/level 95",
        "/vip 12",
        "/gold 500000",
        "/silver 20000000",
        "/item 22102 30",
        "/mail 17002 5",
        "/hero 102",
        "/hero 201",
        "/hero 301",
        "/item 169101 3",
        "/item 169102 3",
        "/item 169103 3",
        "/item 169104 3",
    ]);
    // Equip 4-piece Gild-Gold suits onto deployed slots 1..=3 so companions survive real monster.db hits with 3 stars
    for slot in 1..=3i32 {
        for (sub, tid) in [(1i32, 169_101i64), (2, 169_102), (3, 169_103), (4, 169_104)] {
            let cur_bag = client.call_rpc("bag.bagInfo", vargs![], false).ret;
            let (_g, arm_id) = find_bag_entry_by_tid(&cur_bag, "arm", tid).expect("16910x in bag");
            client.ok("formation.addArming", vargs![slot, sub, arm_id as i32]);
        }
    }
    // Top up execution via stamina pills for full campaign + dungeon runs
    let bag_init = client.call_rpc("bag.bagInfo", vargs![], false).ret;
    let (gid_pill, _) = find_bag_entry_by_tid(&bag_init, "item", 22_102).unwrap();
    client.ok("exchange.useItemInBag", vargs![gid_pill, 15]);
    let _ = client.drain_pushes();

    // 1. Campaign (`copy.*`), Chapter Unlock `1001 -> 1002`, `sweep` Top-Level Array,
    //    `timeMachineCopy.*`, `ecopy.*` & `copy_daily.*`
    for stage in [100_101, 100_102, 100_103, 100_105, 100_106] {
        client.ok_all(&[
            ("copy.attack", vargs![1001, stage]),
            ("copy.pass", vargs![1001, stage, Value::empty_array()]),
        ]);
    }
    // Chapter `1002` AND Elite Chapter `2001` (`level >= 26`) must now be unlocked!
    let clist = client.call_rpc("copy.getList", vargs![1], false).ret;
    assert!(
        clist
            .get_field("copyData")
            .and_then(|cd| cd.get_field("1002"))
            .is_some(),
        "clearing 100106 must unlock chapter 1002"
    );
    // `copy.sweep` (`CopySweepPanel.lua:79` requires top-level 1-indexed `Value::Array`!)
    let sweep = client.ok_env("copy.sweep", vargs![1001, 100_101, 2]);
    let Value::Array {
        dense: sweep_rounds,
        ..
    } = &sweep.ret
    else {
        panic!(
            "copy.sweep must return top-level Array, got {:?}",
            sweep.ret
        );
    };
    assert_eq!(sweep_rounds.len(), 2);
    client.ok_all(&[
        ("copy.fetchBoxReward", vargs![1001, 100_101]),
        ("copy.fetchPrize", vargs![1001, 2]),
        ("copy.resetAtk", vargs![1001, 100_101]),
        ("copy.fetchFresherReward", vargs![]),
    ]);

    // `timeMachineCopy.*` (`100_104` is exclusive to TM 10-stage chapter `1001`!)
    client.ok_all(&[
        ("timeMachineCopy.getList", vargs![]),
        ("timeMachineCopy.getCopy", vargs![1001]),
    ]);
    for tm_stage in [100_101, 100_102, 100_103, 100_104] {
        client.ok_all(&[
            ("timeMachineCopy.attack", vargs![1001, tm_stage]),
            ("timeMachineCopy.pass", vargs![1001, tm_stage]),
        ]);
    }

    // Elite Copy (`ecopy.*`)
    client.ok_all(&[
        ("ecopy.getEliteCopyInfo", vargs![]),
        ("ecopy.getCopy", vargs![2001]),
        ("ecopy.attack", vargs![2001, 200_101]),
        ("ecopy.pass", vargs![2001, 200_101]),
        ("ecopy.sweep", vargs![2001, 200_101, 1]),
        ("ecopy.reset", vargs![2001, 200_101]),
    ]);

    // Daily Copy (`copy_daily.*` & `timeMachineCopy_daily.*`)
    let dc_info = client.ok("copy_daily.getInfo", vargs![1]);
    assert!(matches!(
        dc_info.get_field("pass"),
        Some(Value::Array { .. })
    ));
    client.ok_all(&[
        ("copy_daily.attack", vargs![1, 101]),
        ("copy_daily.pass", vargs![1, 101]),
        ("copy_daily.sweep", vargs![1, 101]),
        ("copy_daily.buyAtkNum", vargs![1, 1]),
        ("timeMachineCopy_daily.getInfo", vargs![]),
    ]);

    // 2. All 12 `babeltower.*` RPCs + `dota.*` / `purgatory.*` + `awakeCopy.*`
    //    + `rebel.getRebelInfo` / `boss.*` + `discover.*` + `devilCopy.*` + `soaringCopy.*`
    client.ok_all(&[
        ("babeltower.getBabeltowerInfo", vargs![]),
        ("babeltower.getBagInfo", vargs![]),
        ("babeltower.setIdx", vargs![1, 1]),
        ("babeltower.attack", vargs![1, 1]),
        ("babeltower.answer", vargs![1, 2, 1]),
        ("babeltower.specialEvent", vargs![1, 4]),
        ("babeltower.passFloor", vargs![1]),
        ("babeltower.receiveReward", vargs![1, 1]),
        ("babeltower.autoReceiveReward", vargs![1]),
        ("babeltower.buyAtkNum", vargs![1]),
        ("babeltower.reset", vargs![]),
        ("babeltower.sweep", vargs![]),
    ]);

    // Dota Tower & Purgatory (box floor is 5; floor 1 has no box)
    client.ok("dota.getInfo", vargs![]);
    for fl in 1..=5 {
        client.ok_all(&[("dota.attack", vargs![fl]), ("dota.pass", vargs![fl, true])]);
    }
    client.ok_all(&[
        ("dota.openBox", vargs![]),
        ("dota.buyAtkNum", vargs![1]),
        ("dota.reset", vargs![]),
        ("dota.sweep", vargs![]),
        ("purgatory.getInfo", vargs![]),
        ("purgatory.attack", vargs![1]),
        ("purgatory.pass", vargs![1]),
    ]);

    // AwakeCopy
    client.ok_all(&[
        ("awakeCopy.getAwakeCopyInfo", vargs![]),
        ("awakeCopy.getRoomList", vargs![]),
        ("awakeCopy.quickBattle", vargs![1]),
        ("awakeCopy.buyNum", vargs![1]),
    ]);

    // Rebel (`rebel.getRebelInfo`) & World Boss
    let reb_info = client.ok("rebel.getRebelInfo", vargs![]);
    assert!(
        reb_info.get_field("rebel_list").is_some()
            || reb_info.get_field("list").is_some()
            || matches!(reb_info, Value::Object(_))
    );
    client.ok_all(&[
        ("rebel.enterRebel", vargs![]),
        ("rebel.attackRebel", vargs![1, 1]),
        ("rebel.buyRebelAtkNum", vargs![1]),
        ("boss.getBossData", vargs![]),
        ("boss.attack", vargs![]),
        ("boss.getFiendInfo", vargs![]),
    ]);

    // Discover, DevilCopy, SoaringCopy
    client.ok_all(&[
        ("discover.getRewardCity", vargs![]),
        ("discover.getDiscover", vargs![1]),
        ("discover.attack", vargs![1]),
        ("discover.attackBoss", vargs![1]),
        ("discover.pass", vargs![1]),
        ("discover.patrol", vargs![1]),
        ("discover.receivePatrolReward", vargs![1]),
    ]);

    for ns in ["devilCopy", "soaringCopy"] {
        client.ok_all(&[
            (&format!("{ns}.getLoginInfo"), vargs![]),
            (&format!("{ns}.getInfo"), vargs![]),
            (&format!("{ns}.getCopy"), vargs![1]),
            (&format!("{ns}.attack"), vargs![1]),
            (&format!("{ns}.pass"), vargs![1]),
            (&format!("{ns}.buyAttackTimes"), vargs![1]),
        ]);
    }

    // 3. Arena, TimeMachineArena, Mail/TM Mail, Sign/SuperCheckin/Online/DailyTask/Achievements/EatChicken/ImperialCity
    client.ok_all(&[
        ("arena.enterArena", vargs![]),
        ("arena.getRankList", vargs![]),
        ("arena.challenge", vargs![1]),
        ("arena.challenge", vargs![2]),
        ("arena.challenge", vargs![2]),
        ("arena.challenge", vargs![2]),
        ("arena.challenge", vargs![2]),
        ("arena.buyChallengeTimes", vargs![1]),
        ("arena.fetchChallengeNumReward", vargs![1]),
        ("timeMachineArena.getArenaInfo", vargs![]),
        ("timeMachineArena.challenge", vargs![]),
        ("tmArena.enterArena", vargs![]),
    ]);

    // Mail & TM Mail / TM Reward
    client.ok_all(&[
        ("mail.getMailBoxList", vargs![0, 50, "true"]),
        ("mail.drawAllMailItems", vargs![]),
        ("tmMail.getMailBoxList", vargs![0, 50, "true"]),
        ("tmReward.getRewardList", vargs![0, 50]),
        ("tmReward.giftByCode", vargs!["GSERVERVIP888"]),
    ]);

    // Daily Progression & City / ImperialCity
    client.ok_all(&[
        ("sign.getNormalInfo", vargs![]),
        ("sign.gainNormalSignReward", vargs![1]),
        ("superCheckin.getInfo", vargs![]),
        ("superCheckin.sign", vargs![]),
        ("superCheckin.fetchReward", vargs![]),
        ("openOnline.getInfo", vargs![]),
        ("achievements.getShowAchievementsPointReward", vargs![]),
        ("online.getOnlineInfo", vargs![]),
        ("online.recv", vargs![1]),
        ("copy.sweep", vargs![1001, 100101, 10]),
        ("arena.sweep", vargs![1, 5]),
        ("dailytask.getInfo", vargs![]),
    ]);
    // Regression (#39): `dailytask.updateTask` push MUST arrive AFTER the `dailytask.receiveTask` /
    // `dailytask.receiveAllTask` reply so Lua `TaskProxy:onQuickFetch` never sees `STATUS_COMPLETE`
    // before calling `dayTaskData:addScore(j.score)`.
    let (rt_envs, rt_midx, rt_main) = client.call_rpc_with_raw_ordered(
        "dailytask.receiveTask",
        vargs![1],
        None,
        Some("dailytask.updateTask"),
    );
    assert_eq!(rt_main.err, "ok");
    let rt_pts = rt_main.ret.i64("active_point").unwrap_or(0);
    assert!(rt_pts >= 15);
    assert_eq!(rt_main.ret.i64("point"), Some(rt_pts));
    assert_eq!(rt_main.ret.i64("super_checkin_score"), Some(rt_pts));
    assert!(
        rt_envs
            .iter()
            .position(|e| e.callback_name.as_deref() == Some("dailytask.updateTask"))
            .expect("dailytask.updateTask push")
            > rt_midx,
        "dailytask.updateTask must arrive after dailytask.receiveTask reply"
    );
    let (all_envs, all_midx, all_main) = client.call_rpc_with_raw_ordered(
        "dailytask.receiveAllTask",
        vargs![],
        None,
        Some("dailytask.updateTask"),
    );
    assert_eq!(all_main.err, "ok");
    let all_pts = all_main.ret.i64("active_point").unwrap_or(0);
    assert!(all_pts >= rt_pts + 10);
    assert_eq!(all_main.ret.i64("point"), Some(all_pts));
    assert!(
        all_envs
            .iter()
            .position(|e| e.callback_name.as_deref() == Some("dailytask.updateTask"))
            .expect("dailytask.updateTask push on receiveAllTask")
            > all_midx,
        "dailytask.updateTask must arrive after dailytask.receiveAllTask reply"
    );
    let dt_after = client.ok("dailytask.getInfo", vargs![]);
    assert_eq!(dt_after.i64("active_point"), Some(all_pts));
    client.ok_all(&[
        ("dailytask.receiveActivePoint", vargs![20]),
        ("achievements.getShowAchievements", vargs![]),
        ("achievements.fetchPrize", vargs![1]),
        ("eatChicken.getInfo", vargs![]),
        ("eatChicken.eat", vargs![]),
        ("city.enterShadowInfo", vargs![]),
        ("imperialcity.getEnterInfo", vargs![]),
        ("imperialcity.enter", vargs![1]),
    ]);

    let init_raffle_sub = client
        .call_rpc("raffle.getInfo", vec![], false)
        .ret
        .get_field("raffle")
        .cloned()
        .expect("raffle sub-table");
    client.ok("raffle.multiRaffle", vargs![2]);
    let pre_raffle_sub = client
        .call_rpc("raffle.getInfo", vec![], false)
        .ret
        .get_field("raffle")
        .cloned()
        .expect("raffle sub-table after 10-pull");
    assert_ne!(
        pre_raffle_sub, init_raffle_sub,
        "expected tavern raffle sub-table to advance after multiRaffle"
    );

    // 4. Pipelined Malformed AMF3 RPC Resilience (`tcp_server.rs`)
    let _ = client.drain_pushes();
    let bad_lcpacket =
        gserver_protocol::frame::encode_c2s_lcpacket(&[0xFF, 0x00, 0x7F], false).unwrap();
    client.seq += 1;
    let pipe_cb = format!("user.getUser_{}", client.seq);
    let good_req = RpcRequest::new("user.getUser", vec![], &client.token, pipe_cb.clone());
    let good_lcpacket = good_req.to_lcpacket_frame(false).unwrap();
    let mut pipelined = Vec::with_capacity(bad_lcpacket.len() + good_lcpacket.len());
    pipelined.extend_from_slice(&bad_lcpacket);
    pipelined.extend_from_slice(&good_lcpacket);
    client
        .stream
        .write_all(&pipelined)
        .expect("write pipelined bad + good frames");
    client.stream.flush().unwrap();

    // Read pipelined `user.getUser` response — connection MUST NOT stall!
    let mut pre_restart_user: Option<Value> = None;
    let mut buf = [0u8; 4096];
    while pre_restart_user.is_none() {
        while let Some(frame) = client.rx.next_frame().unwrap() {
            let batch = decode_s2c_frame_batch(&frame).unwrap();
            for env in batch.items {
                if env.callback_name.as_deref() == Some(pipe_cb.as_str()) {
                    assert_eq!(env.err, "ok");
                    pre_restart_user = Some(env.ret);
                }
            }
        }
        if pre_restart_user.is_none() {
            let n = client
                .stream
                .read(&mut buf)
                .expect("pipelined frame must not stall");
            assert!(n > 0);
            client.rx.feed(&buf[..n]);
        }
    }
    let pre_u = pre_restart_user.unwrap();
    let pre_tower = pre_u.i64("tower_num").unwrap_or(0);
    let pre_soul = pre_u.i64("hero_soul").unwrap_or(0);
    let pre_bag = client.call_rpc("bag.bagInfo", vargs![], false).ret;
    let (pre_weap_gid, pre_weap_iid) =
        find_bag_entry_by_tid(&pre_bag, "arm", 112_001).expect("starter weapon in arm bag");
    assert!(
        (10_001..=740_000).contains(&pre_weap_gid),
        "B-08: weapon GID {pre_weap_gid} must lie inside BagData:getBagTypeByGid range"
    );

    // 5. Cold WAL Restart (`B-08` Authentic GIDs + `B-19` `TavernRaffleEngine` State + Currencies)
    drop(client);
    server.shutdown();

    let server2 = RunningServer::start(cfg).expect("cold restart server");
    let (mut cold_client, _, _) = wave2_login_and_enter(
        server2.http_addr,
        server2.tcp_addr,
        "w2_modes_gamma",
        1,
        "LữBốW2Play",
        Some(uid),
    );

    let post_raffle_sub = cold_client
        .call_rpc("raffle.getInfo", vec![], false)
        .ret
        .get_field("raffle")
        .cloned()
        .expect("raffle sub-table after cold restart");
    assert_eq!(
        post_raffle_sub, pre_raffle_sub,
        "B-19: TavernRaffleEngine raffle state must survive cold WAL restart"
    );

    let post_bag = cold_client.call_rpc("bag.bagInfo", vargs![], false).ret;
    let (post_weap_gid, post_weap_iid) =
        find_bag_entry_by_tid(&post_bag, "arm", 112_001).expect("weapon after cold restart");
    assert_eq!(
        (post_weap_gid, post_weap_iid),
        (pre_weap_gid, pre_weap_iid),
        "B-08: authentic sub-bag GID & item_id must be 100% preserved across cold restart"
    );

    let post_u = cold_client.call_rpc("user.getUser", vargs![], false).ret;
    assert_eq!(post_u.i64("tower_num"), Some(pre_tower));
    assert_eq!(post_u.i64("hero_soul"), Some(pre_soul));

    drop(cold_client);
    server2.shutdown();
}

#[test]
fn active_events_instant_buy_welfare_passes_vip_and_wal_restart_e2e() {
    // 0. Verify `platform_override/platform/config.json` uses `"pl": "vngandroid"`
    let manifest_dir = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    let plat_cfg_path = manifest_dir
        .parent()
        .unwrap()
        .join("gserver-qa-harness/client_launcher/platform_override/platform/config.json");
    let plat_cfg_str =
        fs::read_to_string(&plat_cfg_path).expect("read platform_override config.json");
    let plat_cfg_json = parse_json(&plat_cfg_str).expect("parse platform_override config.json");
    assert_eq!(
        plat_cfg_json.get("pl").and_then(JsonValue::as_str),
        Some("vngandroid"),
        "platform_override config.json must advertise vngandroid"
    );

    // Start strict GServer with initial_vip = 2, initial_level = 65 so we can verify VIP progression -> 16!
    let tmp = TempDirGuard::new("active_events_instant_buy");
    let mut cfg = DaemonConfig::strict_all(tmp.path.clone());
    cfg.starter.initial_vip = 2;
    cfg.starter.initial_level = 65;
    cfg.starter.gold = 80_000;
    let server = RunningServer::start(cfg.clone()).expect("start strict server");

    let (mut client, uid, _) = wave2_login_and_enter(
        server.http_addr,
        server.tcp_addr,
        "events_instant_buy_dev1",
        1,
        "GiaCátLượngEv",
        None,
    );
    assert!(uid > 0);
    let _ = client.drain_pushes();

    // 1. Active Official Event Schedule (`[tm]activity.getActivityConf` & `allActivity.getActivityInfo`)
    for m in ["activity.getActivityConf", "tmActivity.getActivityConf"] {
        let conf_env = client.ok(m, vargs![0]);
        assert!(
            conf_env.i64("version").unwrap_or(0) >= 1,
            "{m} version must be >= 1"
        );
        let arr_data = conf_env.get_field("arrData").expect("arrData present");
        assert!(
            arr_data.get_field("activity_time_machine").is_some(),
            "{m} must activate activity_time_machine"
        );
        assert!(
            arr_data.get_field("activity_recharge_double").is_none(),
            "{m} must NEVER include nil-proxy activity_recharge_double"
        );
        for &req_key in gserver_gameplay::festival_conf::ACTIVE_FESTIVAL_KEYS {
            assert!(
                arr_data.get_field(req_key).is_some(),
                "{m} missing expected active festival `{req_key}`"
            );
        }
        if let Value::Object(entries) = arr_data {
            for (act_name, entry) in entries.iter() {
                let start_t = entry.i64("start_time").unwrap_or(0);
                let end_t = entry.i64("end_time").unwrap_or(0);
                assert!(
                    end_t > start_t && start_t > 0,
                    "{act_name} must have active start/end window"
                );
                let csv_data = entry.str_f("data").unwrap_or("");
                if !csv_data.is_empty() {
                    gserver_gameplay::festival_conf::validate_base_csv_reader(csv_data)
                        .unwrap_or_else(|e| panic!("CSV validation failed for {act_name}: {e}"));
                }
            }
        } else if let Value::Array { assoc, .. } = arr_data {
            assert!(!assoc.is_empty(), "{m} arrData assoc must be non-empty");
            for (act_name, entry) in assoc {
                let start_t = entry.i64("start_time").unwrap_or(0);
                let end_t = entry.i64("end_time").unwrap_or(0);
                assert!(
                    end_t > start_t && start_t > 0,
                    "{act_name} must have active start/end window"
                );
                let csv_data = entry.str_f("data").unwrap_or("");
                if !csv_data.is_empty() {
                    gserver_gameplay::festival_conf::validate_base_csv_reader(csv_data)
                        .unwrap_or_else(|e| panic!("CSV validation failed for {act_name}: {e}"));
                }
            }
        }
    }

    let all_act = client.ok("allActivity.getActivityInfo", vargs![]);
    assert!(
        all_act.get_field("activity_login_reward").is_some()
            && all_act.get_field("activity_recharge").is_some()
            && all_act.get_field("activity_consume").is_some(),
        "allActivity.getActivityInfo must expose active festival player state"
    );
    client.ok_methods(&["tmAllActivity.getActivityInfo", "switchfunc.getSwitch"]);

    // 2. `Ưu Đãi Mỗi Ngày/Tuần/Tháng/Shop/Quà` (`[tm]dailyDiscount.*` + `buy_type = 4`)
    let dd0 = client.ok("dailyDiscount.getInfo", vargs![]);
    assert_eq!(
        dd0.get_field("canRecDayPreBuy")
            .and_then(|m| m.get_field("1"))
            .and_then(Value::as_i64),
        Some(1),
        "0 VND free pack (id=1) must be immediately claimable on fresh character"
    );
    assert_eq!(dd0.bool_f("canDayPreBuy"), Some(true));
    assert_eq!(dd0.bool_f("dayPreBuyTomorrow"), Some(false));

    let g_before_free = client
        .call_rpc("user.getUser", vargs![], false)
        .ret
        .i64("gold")
        .unwrap();
    let (dd_free_envs, dd_free_midx, dd_free_main) = client.call_rpc_with_raw_ordered(
        "dailyDiscount.receive",
        vec![Value::Int(1)],
        None,
        Some("user.updateUser"),
    );
    assert_eq!(dd_free_main.err, "ok");
    assert_eq!(dd_free_main.ret.as_str(), Some("ok"));
    let bag_idx_free = dd_free_envs
        .iter()
        .position(|e| e.callback_name.as_deref() == Some("bag.update"))
        .expect("bag.update before dailyDiscount.receive");
    let usr_idx_free = dd_free_envs
        .iter()
        .position(|e| e.callback_name.as_deref() == Some("user.updateUser"))
        .expect("user.updateUser after dailyDiscount.receive");
    assert!(bag_idx_free < dd_free_midx && dd_free_midx < usr_idx_free);
    let g_after_free = client
        .call_rpc("user.getUser", vargs![], false)
        .ret
        .i64("gold")
        .unwrap();
    assert_eq!(
        g_after_free - g_before_free,
        20,
        "0 VND free pack must grant +20 NB"
    );

    // 1-Click `pay.instantBuy` on `5000 VND` (`buy_type = 4, item_id = 2`)!
    let (ib2_envs, ib2_midx, ib2_main) = client.call_rpc_with_raw_ordered(
        "pay.instantBuy",
        vec![tmap! { "pay_id" => 102, "pay_price" => 5_000, "pay_type" => "04", "product_name" => "Gói Ưu Đãi 5K", "extra_data" => Value::Array {
                    dense: vec![Value::Int(4), Value::Int(2), Value::Int(102)],
                    assoc: vec![],
                } }],
        None,
        Some("dailyDiscount.normalUpdate"),
    );
    assert_eq!(ib2_main.err, "ok");
    let ib2_bag_idx = ib2_envs
        .iter()
        .position(|e| e.callback_name.as_deref() == Some("bag.update"))
        .expect("bag.update on 5000 VND ActDaily");
    let ib2_usr_idx = ib2_envs
        .iter()
        .position(|e| e.callback_name.as_deref() == Some("user.updateUser"))
        .expect("user.updateUser on 5000 VND ActDaily");
    let ib2_norm_idx = ib2_envs
        .iter()
        .position(|e| e.callback_name.as_deref() == Some("dailyDiscount.normalUpdate"))
        .expect("dailyDiscount.normalUpdate on 5000 VND ActDaily");
    assert!(
        ib2_bag_idx < ib2_midx && ib2_midx < ib2_usr_idx && ib2_midx < ib2_norm_idx,
        "S2C payment pushes must follow strict pre/post main_env ordering"
    );
    assert_eq!(
        ib2_envs[ib2_norm_idx].ret.bool_f("voucher"),
        Some(false),
        "voucher must NEVER be true on dailyDiscount.normalUpdate"
    );

    // 1-Click `pay.instantBuy` on `249000 VND` 8-day pre-buy (`buy_type = 4, item_id = 5`)!
    let (ib5_envs, ib5_midx, ib5_main) = client.call_rpc_with_raw_ordered(
        "pay.instantBuy",
        vec![tmap! { "pay_id" => 105, "pay_price" => 249_000, "pay_type" => "04", "buy_type" => 4, "item_id" => 5 }],
        None,
        Some("dailyDiscount.preBuyUpdate"),
    );
    assert_eq!(ib5_main.err, "ok");
    let ib5_pre_idx = ib5_envs
        .iter()
        .position(|e| e.callback_name.as_deref() == Some("dailyDiscount.preBuyUpdate"))
        .expect("dailyDiscount.preBuyUpdate after 8-day prebuy");
    assert!(ib5_pre_idx > ib5_midx);
    assert_eq!(ib5_envs[ib5_pre_idx].ret.bool_f("voucher"), Some(false));

    // `receiveAllReward` (`Nhận nhanh`) claims unlocked daily packs 3 & 4!
    let rec_all = client.ok("dailyDiscount.receiveAllReward", vargs![]);
    assert_eq!(rec_all.as_str(), Some("ok"));

    let dd_after_pre = client
        .call_rpc("dailyDiscount.getInfo", vargs![], false)
        .ret;
    assert_eq!(dd_after_pre.bool_f("canDayPreBuy"), Some(false));
    assert!(dd_after_pre.i64("dayRecNum").unwrap_or(0) >= 1);
    assert_eq!(
        dd_after_pre
            .get_field("rechargePointRec")
            .and_then(|m| m.get_field("1"))
            .and_then(Value::as_i64),
        Some(2),
        "300-point milestone must be state=2 (claimable) after 600+ NB recharge"
    );

    // `Shop Ưu Đãi` (`dailyDiscount.redeem`) using `Vé Ưu Đãi` (`14374`)
    client.ok("dailyDiscount.redeem", vargs![15, 1]);

    // `Quà Ưu Đãi` milestone claim (`dailyDiscount.recRechargeReward(1)`)
    client.ok("dailyDiscount.recRechargeReward", vargs![1]);

    // `dailyDiscount.useVoucher(6)` -> `voucher == false`
    client.gms(&["/item 19901 20", "/item 14374 20"]);
    let (uv6_envs, uv6_midx, uv6_main) = client.call_rpc_with_raw_ordered(
        "dailyDiscount.useVoucher",
        vec![Value::Int(6)],
        None,
        Some("dailyDiscount.normalUpdate"),
    );
    assert_eq!(uv6_main.err, "ok");
    let uv6_pidx = uv6_envs
        .iter()
        .position(|e| e.callback_name.as_deref() == Some("dailyDiscount.normalUpdate"))
        .unwrap();
    assert!(uv6_pidx > uv6_midx);
    assert_eq!(uv6_envs[uv6_pidx].ret.bool_f("voucher"), Some(false));

    // 3. `Quà Ngày` (`activityDailyRecharge2`), `Quà Siêu Ưu Đãi` (`activityWeekGift`),
    //    `Tam Quốc Chí Tôn Lệnh` (`activityQuarter`)
    client.ok("activityDailyRecharge2.getInfo", vargs![]);
    let (dr2_envs, dr2_midx, dr2_main) = client.call_rpc_with_raw_ordered(
        "pay.instantBuy",
        vec![tmap! { "pay_id" => 201, "pay_price" => 25_000, "pay_type" => "04", "buy_type" => 12, "item_id" => 1 }],
        None,
        Some("activityDailyRecharge2.update"),
    );
    assert_eq!(dr2_main.err, "ok");
    let dr2_pidx = dr2_envs
        .iter()
        .position(|e| e.callback_name.as_deref() == Some("activityDailyRecharge2.update"))
        .unwrap();
    assert!(dr2_pidx > dr2_midx);
    assert_eq!(dr2_envs[dr2_pidx].ret.bool_f("voucher"), Some(false));
    client.ok("tmActivityDailyRecharge2.useVoucher", vargs![2]);

    // `activityWeekGift`: `getInfo` + `buyGift(1)` (type=1 gold gift) + recharge unlock `type=2`
    let wg0 = client.ok("activityWeekGift.getInfo", vargs![]);
    assert_eq!(wg0.i64("day_level"), Some(65));
    client.ok("activityWeekGift.buyGift", vargs![1]);
    // Recharge exact 300 NB (`30 RMB`) and claim any unlocked `type=2` gift from `wg_after["2"]`!
    client.ok("pay.instantBuy", vargs![tmap! { "pay_id" => 1003, "pay_price" => 99_000, "pay_type" => "00", "pay_row" => tmap! { "vip_exp" => 300, "base_reward" => 300 } }]);
    let wg1 = client
        .call_rpc("activityWeekGift.getInfo", vargs![], false)
        .ret;
    if let Some(Value::Object(t2_map)) = wg1.get_field("2") {
        if let Some((unlocked_k, _)) = t2_map.iter().next() {
            if let Ok(gid) = unlocked_k.parse::<i32>() {
                client.ok("activityWeekGift.receiveReward", vargs![gid]);
            }
        }
    }

    // `Tam Quốc Chí Tôn Lệnh` (`activityQuarter`, `buy_type = 8`)
    let aq0 = client.ok("activityQuarter.getInfo", vargs![]);
    assert_eq!(aq0.i64("buyTime"), Some(0));
    let (aq_envs, aq_midx, aq_main) = client.call_rpc_with_raw_ordered(
        "pay.instantBuy",
        vec![tmap! { "pay_id" => 301, "pay_price" => 349_000, "pay_type" => "04", "buy_type" => 8, "item_id" => 1 }],
        None,
        Some("activityQuarter.update"),
    );
    assert_eq!(aq_main.err, "ok");
    let aq_pidx = aq_envs
        .iter()
        .position(|e| e.callback_name.as_deref() == Some("activityQuarter.update"))
        .unwrap();
    assert!(aq_pidx > aq_midx);
    let aq_rec = client.ok("activityQuarter.recReward", vargs![1]);
    assert!(
        aq_rec
            .get_field("rewardRec")
            .and_then(|r| r.get_field("1"))
            .and_then(Value::as_i64)
            .unwrap_or(0)
            > 0
    );

    // 4. Gold Pack (`"00"`), Voucher Coin (`"05"`), `Nạp lần đầu` (`firstGift`),
    //    `Báo Danh VIP` (`sign.*` & `superSign.*`), and `Thẻ Tháng / Thẻ Chí Tôn` (`monthCard.*`)
    let mc_empty = client.ok("monthCard.getInfo", vargs![]);
    if let Value::Object(m) = &mc_empty {
        assert!(
            m.dynamic_members.is_empty() && m.sealed_members.is_empty(),
            "unbought monthCard.getInfo must be empty"
        );
    }

    // Gold Pack (`"00"`, `999_000 VND` -> `2500 NB` + first-recharge bonus + `show_gain_popup = true`)
    let gp_buy = client.ok(
        "pay.instantBuy",
        vargs![tmap! { "pay_id" => 9, "pay_price" => 999_000, "pay_type" => "00" }],
    );
    assert_eq!(gp_buy.bool_f("show_gain_popup"), Some(true));

    // Voucher Coin (`"05"`, `recharge_dianquan.db` `id = 1` -> `voucher_coin` + `voucher.recharge` push)
    let (vc_envs, vc_midx, vc_main) = client.call_rpc_with_raw_ordered(
        "pay.instantBuy",
        vec![tmap! { "pay_id" => 501, "pay_price" => 25_000, "pay_type" => "05", "extra_data" => Value::Array {
                    dense: vec![Value::Int(1), Value::Int(501)],
                    assoc: vec![],
                } }],
        None,
        Some("voucher.recharge"),
    );
    assert_eq!(vc_main.err, "ok");
    let vc_pidx = vc_envs
        .iter()
        .position(|e| e.callback_name.as_deref() == Some("voucher.recharge"))
        .unwrap();
    assert!(vc_pidx > vc_midx);

    // `firstGift`: total recharged NB is now > 2880 -> claim all 3 tiers (`60 / 980 / 2880`)!
    let fg_nb = client.ok("firstGift.getRechargeGold", vargs![]);
    assert!(fg_nb.as_i64().unwrap_or(0) >= 2_880);
    for tier in [1, 2, 3] {
        client.ok("firstGift.receiveReward", vargs![tier]);
    }
    client.fail("firstGift.receiveReward", vargs![1]);

    // `Báo Danh` & `Báo Danh VIP` (`sign.*` & `tmSuperSign.*`)
    let s_info = client.ok("sign.getSignInfo", vargs![]);
    assert_eq!(
        s_info
            .get_field("va_recharge_sign")
            .and_then(|v| v.get_field("8"))
            .and_then(val_bool),
        Some(false),
        "va_recharge_sign['8'] must be false (unlocked, unclaimed) after recharge"
    );
    client.ok_all(&[
        ("sign.gainRechargeSignReward", vargs![8]),
        ("sign.gainRechargeSignReward", vargs![40]),
        ("tmSign.gainRechargeSignReward", vargs![100]),
    ]);
    let s_info2 = client.call_rpc("sign.getSignInfo", vargs![], false).ret;
    assert_eq!(
        s_info2
            .get_field("va_recharge_sign")
            .and_then(|v| v.get_field("8"))
            .and_then(val_bool),
        Some(true),
        "va_recharge_sign['8'] must become true once claimed"
    );
    client.ok_all(&[
        ("sign.signToday", vargs![1]),
        ("sign.gainVipSignReward", vargs![1]),
        ("sign.gainAccSignReward", vargs![1]),
        ("tmSuperSign.getInfo", vargs![]),
        ("tmSuperSign.sign", vargs![1]),
    ]);

    // `MonthCard` (`"01"`) + `SupremeCard` (`"02"` via `tmPay.instantBuy`) + daily claims!
    let (mc1_envs, mc1_midx, mc1_main) = client.call_rpc_with_raw_ordered(
        "pay.instantBuy",
        vec![tmap! { "pay_id" => 1, "pay_price" => 99_000, "pay_type" => "01" }],
        None,
        Some("re.monthCard.updateCardInfo"),
    );
    assert_eq!(mc1_main.err, "ok");
    assert!(
        mc1_envs
            .iter()
            .position(|e| e.callback_name.as_deref() == Some("re.monthCard.updateCardInfo"))
            .unwrap()
            > mc1_midx
    );
    let (mc2_envs, mc2_midx, mc2_main) = client.call_rpc_with_raw_ordered(
        "tmPay.instantBuy",
        vec![tmap! { "pay_id" => 2, "pay_price" => 249_000, "pay_type" => "02" }],
        None,
        Some("tmRe.monthCard.updateCardInfo"),
    );
    assert_eq!(mc2_main.err, "ok");
    assert!(
        mc2_envs
            .iter()
            .position(|e| e.callback_name.as_deref() == Some("tmRe.monthCard.updateCardInfo"))
            .unwrap()
            > mc2_midx
    );
    client.ok_all(&[
        ("monthCard.receiveReward", vargs![1]),
        ("tmMonthCard.receiveReward", vargs![2]),
    ]);

    // 5. Card Passes (`Weekly/Monthly/Beauty`), Funds, `Hoạt động`, `activeTaskShop`,
    //    `activity8Years`, `activityBattlePass`, `crossGuildWar` (`buy_type = 10 & 27`)
    for (m_info, bt, push_cb) in [
        ("activityWeekly.getInfo", 1, "activityWeekly.update"),
        ("activityMonthly.getInfo", 2, "activityMonthly.update"),
        ("activityBeauty.getInfo", 15, "activityBeauty.update"),
    ] {
        client.ok(m_info, vargs![]);
        let (p_envs, p_midx, p_main) = client.call_rpc_with_raw_ordered(
            "pay.instantBuy",
            vec![tmap! { "pay_id" => 600 + bt, "pay_price" => 99_000, "pay_type" => "04", "buy_type" => bt, "item_id" => 1 }],
            None,
            Some(push_cb),
        );
        assert_eq!(p_main.err, "ok");
        assert!(
            p_envs
                .iter()
                .position(|e| e.callback_name.as_deref() == Some(push_cb))
                .unwrap()
                > p_midx
        );
    }
    client.ok("activityWeekly.oneKeyRec", vargs![]);
    let wk_after = client.ok("activityWeekly.getInfo", vargs![]);
    assert_eq!(
        wk_after.i64("score"),
        Some(150),
        "3 weekly tasks * 50 pts = 150 score"
    );
    assert_eq!(
        wk_after.get_field("vaScore").and_then(|v| v.bool_f("1")),
        Some(true),
        "100-pt chest 1 must be claimed at 150 score"
    );
    assert!(
        wk_after
            .get_field("vaScore")
            .and_then(|v| v.get_field("2"))
            .is_none(),
        "200-pt chest 2 must remain unclaimed at 150 score"
    );
    client.err(
        "activityWeekly.recScoreReward",
        vargs![2],
        "invalid_parameter:score_not_enough",
    );

    // VIP Benefits, Growth, Funds & `Hoạt động`
    client.ok_all(&[
        ("vipBenefit.getBenefitInfo", vargs![]),
        ("vipBenefit.makeDailyBenefit", vargs![]),
        ("weekGift.buy", vargs![1]),
        ("growUp.getInfo", vargs![]),
        ("growth.getInfo", vargs![]),
        ("growth.getNum", vargs![]),
        ("growth.buy", vargs![]),
        ("growth.receiveReward", vargs![1]),
        ("firstWeek.getInfo", vargs![]),
        ("activityMonthFund.getInfo", vargs![]),
        ("activityWeekFund.getInfo", vargs![]),
        ("activityRechargeFund.getInfo", vargs![]),
        ("multipleFunds.getInfo", vargs![]),
        ("multipleFunds.useVoucher", vargs![1]),
        ("discount.getInfo", vargs![]),
        ("discount.buy", vargs![2, 3]),
        ("loginReward.getInfo", vargs![]),
        ("loginReward.make", vargs![1]),
        ("consume.getInfo", vargs![]),
    ]);
    // Verify atomic 1-RPC `discount.buyAll` buys multiple offers in one transaction and respects buy_limit.
    let buy_all_ret = client.ok(
        "discount.buyAll",
        vargs![Value::dense_array(vec![
            Value::dense_array(vec![Value::Int(1), Value::Int(2)]),
            Value::dense_array(vec![Value::Int(2), Value::Int(2)]),
        ])],
    );
    assert_eq!(buy_all_ret.str_f("ret"), Some("ok"));
    assert_eq!(
        buy_all_ret.get_field("bought").and_then(|m| m.i64("1")),
        Some(2)
    );
    assert!(buy_all_ret.i64("total_gold").unwrap_or(0) > 0);
    // Player spent 1000+ gold on growth.buy + discount.buy -> claim 200-gold consume milestone!
    client.ok_all(&[
        ("consume.recieveReward", vargs![200]),
        ("recharge.getInfo", vargs![]),
        ("recharge.recieveReward", vargs![1]),
        ("activityRechargeReward.getInfo", vargs![]),
        ("activityRechargeReward.recieveReward", vargs![1]),
    ]);
    let single_new = client.ok("activityRechargeRewardNew.getInfo", vargs![]);
    for tier in ["6", "68", "168"] {
        assert!(
            single_new
                .get_field(tier)
                .and_then(|v| v.i64("now_num"))
                .is_some(),
            "activityRechargeRewardNew.getInfo must include tier {tier}"
        );
    }

    // `activeTaskShop` (`buy_type = 14`), `activity8Years` (`buy_type = 21`), `activityBattlePass` (`buy_type = 29`)
    client.ok_all(&[
        ("activityActiveTaskShop.getTaskInfo", vargs![]),
        ("activityActiveTaskShop.getShopInfo", vargs![]),
        ("pay.instantBuy", vargs![tmap! { "pay_id" => 714, "pay_price" => 25_000, "pay_type" => "04", "buy_type" => 14, "item_id" => 2 }]),
        ("activity8Years.getInfo", vargs![]),
        ("activity8Years.buyFreeGift", vargs![]),
        ("pay.instantBuy", vargs![tmap! { "pay_id" => 721, "pay_price" => 25_000, "pay_type" => "04", "buy_type" => 21, "item_id" => 1 }]),
        ("activityBattlePass.getInfo", vargs![]),
        ("pay.instantBuy", vargs![tmap! { "pay_id" => 729, "pay_price" => 99_000, "pay_type" => "04", "buy_type" => 29, "item_id" => 1 }]),
    ]);

    // `SuperMapDirectRecharge2` (`crossGuildWar` `buy_type = 10` & `tmPay.instantBuy` `buy_type = 27`)
    client.ok_all(&[
        ("crossGuildWar.getBaseInfo", vargs![]),
        ("pay.instantBuy", vargs![tmap! { "pay_id" => 810, "pay_price" => 25_000, "pay_type" => "04", "buy_type" => 10, "item_id" => 1 }]),
    ]);
    let (tm_cgw_envs, tm_cgw_midx, tm_cgw_main) = client.call_rpc_with_raw_ordered(
        "tmPay.instantBuy",
        vec![tmap! { "pay_id" => 827, "pay_price" => 25_000, "pay_type" => "04", "buy_type" => 27, "item_id" => 1 }],
        None,
        Some("re.tmCrossGuildWar.buyUpdate"),
    );
    assert_eq!(tm_cgw_main.err, "ok");
    assert!(
        tm_cgw_envs
            .iter()
            .position(|e| e.callback_name.as_deref() == Some("re.tmCrossGuildWar.buyUpdate"))
            .unwrap()
            > tm_cgw_midx
    );

    // 6. `/recharge <nb>` Chat GM Command + VIP 0..16 Progression & Exact `vip.db` Gift Costs
    client.gm("/recharge 1000000");
    let _ = client.drain_pushes();

    let u_vip16 = client.call_rpc("user.getUser", vargs![], false).ret;
    assert_eq!(
        u_vip16.i64("vip"),
        Some(16),
        "/recharge 1000000 must promote player to VIP 16 per vip.db"
    );
    let pre_accum_nb = client
        .call_rpc("firstGift.getRechargeGold", vargs![], false)
        .ret
        .as_i64()
        .unwrap();
    assert!(pre_accum_nb >= 1_000_000);

    // Verify exact `vip.db` gold costs on `user.buyVipGift`:
    // VIP 0 => 88, VIP 8 => 1288, VIP 16 => 6688!
    for (vip_lv, expected_cost) in [(0, 88), (8, 1_288), (16, 6_688)] {
        let g0 = client
            .call_rpc("user.getUser", vargs![], false)
            .ret
            .i64("gold")
            .unwrap();
        client.ok("user.buyVipGift", vargs![vip_lv]);
        let g1 = client
            .call_rpc("user.getUser", vargs![], false)
            .ret
            .i64("gold")
            .unwrap();
        assert_eq!(
            g0 - g1,
            expected_cost,
            "VIP-{vip_lv} gift must cost exact {expected_cost} gold per vip.db"
        );
    }

    // 7. Cold `RunningServer` WAL Restart Persistence
    drop(client);
    server.shutdown();

    let server2 = RunningServer::start(cfg).expect("cold restart server");
    let (mut cold_client, _, _) = wave2_login_and_enter(
        server2.http_addr,
        server2.tcp_addr,
        "events_instant_buy_dev1",
        1,
        "GiaCátLượngEv",
        Some(uid),
    );

    let post_u = cold_client.call_rpc("user.getUser", vargs![], false).ret;
    assert_eq!(post_u.i64("vip"), Some(16));
    assert_eq!(post_u.i64("is_recharge"), Some(1));
    assert_eq!(
        cold_client
            .call_rpc("firstGift.getRechargeGold", vec![], false)
            .ret
            .as_i64(),
        Some(pre_accum_nb),
        "gold_recharge_accum_all must survive cold WAL restart"
    );

    let post_dd = cold_client
        .call_rpc("dailyDiscount.getInfo", vargs![], false)
        .ret;
    assert_eq!(post_dd.bool_f("canDayPreBuy"), Some(false));
    assert_eq!(
        post_dd
            .get_field("redeem")
            .and_then(|r| r.get_field("15"))
            .and_then(Value::as_i64),
        Some(1),
        "Shop Ưu Đãi redeem state must survive cold WAL restart"
    );
    assert_eq!(
        post_dd
            .get_field("rechargePointRec")
            .and_then(|r| r.get_field("1"))
            .and_then(Value::as_i64),
        Some(3),
        "Quà Ưu Đãi claimed milestone must survive cold WAL restart"
    );

    let post_aq = cold_client
        .call_rpc("activityQuarter.getInfo", vargs![], false)
        .ret;
    assert!(post_aq.i64("buyTime").unwrap_or(0) > 0);
    assert!(
        post_aq
            .get_field("rewardRec")
            .and_then(|r| r.get_field("1"))
            .and_then(Value::as_i64)
            .unwrap_or(0)
            > 0
    );

    let post_mc = cold_client
        .call_rpc("monthCard.getInfo", vargs![], false)
        .ret;
    let mc_entries = match &post_mc {
        Value::Object(m) => m.dynamic_members.len() + m.sealed_members.len(),
        Value::Array { assoc, .. } => assoc.len(),
        _ => 0,
    };
    assert!(
        mc_entries >= 2,
        "Both MonthCard and SupremeCard entries must survive cold WAL restart: {post_mc:?}"
    );

    cold_client.err("user.buyVipGift", vargs![16], "vip_gift_already_bought");

    drop(cold_client);
    server2.shutdown();
}

#[test]
fn issue_10_and_issue_3_login_init_rpcs_db_ids_and_authentic_skills_e2e() {
    let (_tmp, _cfg, server) = boot_strict("issue10_3");
    let ticket = strict_auth_account(server.http_addr, "issue10_acc", "TamQuoc@2026");
    let _pid = ticket.pid.clone();
    let mut client = StrictWireClient::connect(server.tcp_addr);

    client.ok_all(&[
        ("user.login", vargs![ticket.login_map()]),
        ("user.createUser", vargs![1, "Issue10Hero"]),
    ]);
    let uid = client
        .call_rpc("user.getUserBeforLogin", vargs![], false)
        .ret
        .i64("uid")
        .unwrap();
    client.ok_str("user.userLogin", vargs![uid as i32], "ok");

    // 1. Starter bag verification (`item.db` + `timeMachine_item.db`): NO `101101`, all 6 equip slots valid!
    let bag = client.call_rpc("bag.bagInfo", vargs![], false).ret;
    for sub in ["arm", "treasure", "item", "fragment", "soul"] {
        if let Some(Value::Object(m)) = bag.get_field(sub) {
            for (_, v) in m.iter() {
                let tid = v.i64("item_template_id").unwrap_or(0);
                assert_ne!(
                    tid, 101_101,
                    "invalid item_arm 101101 must never appear in bag"
                );
                assert_ne!(
                    tid, 3_100_001,
                    "invalid fragment 3100001 must never appear in bag"
                );
                assert_ne!(
                    tid, 1_200_001,
                    "invalid pill 1200001 must never appear in bag"
                );
            }
        }
    }
    for arm_tid in [112_001i64, 122_001, 132_001, 142_001] {
        assert!(
            find_bag_entry_by_tid(&bag, "arm", arm_tid).is_some(),
            "missing valid starter arm tid={arm_tid}"
        );
    }
    for tr_tid in [182_001i64, 192_001] {
        assert!(
            find_bag_entry_by_tid(&bag, "treasure", tr_tid).is_some(),
            "missing valid starter treasure tid={tr_tid}"
        );
    }

    // 2. `collection.getInfo`, `tmCollection.getInfo`, `collection.getOtherInfo`, `book.getBookInfo`
    for col_rpc in [
        "collection.getInfo",
        "tmCollection.getInfo",
        "collection.getOtherInfo",
        "book.getBookInfo",
    ] {
        let col = client.ok(col_rpc, vargs![]);
        for cat in ["1", "2", "3", "4", "5", "6", "7", "8"] {
            assert!(
                col.get_field(cat).is_some(),
                "{col_rpc} missing category {cat}"
            );
        }
        let srs = col
            .get_field("scoreRewardStatus")
            .expect("scoreRewardStatus");
        for p in ["page_1", "page_2", "page_3", "page_4", "page_5"] {
            assert!(srs.get_field(p).is_some(), "{col_rpc} missing {p}");
        }
        assert_eq!(col.i64("likedNum"), Some(0));
        assert_eq!(col.i64("todayLikeNum"), Some(0));
    }

    // 3. Shop RPCs (`shop.getInfo`, `tmShop.getInfo`, `shop.getShopInfo`, `arenashop`, `soulshop`, `mysteryshop`)
    // Verify 2D `va_shop` (`[ [ {idx, id, num}, ... ] ]`) and integer `goods_key = 0` on real shops!
    for (shop_rpc, args) in [
        ("shop.getInfo", vec![Value::Int(2)]),
        ("tmShop.getInfo", vec![Value::Int(7)]),
        ("shop.getShopInfo", vec![]),
        ("arenashop.getShopInfo", vec![]),
        ("soulshop.getShopInfo", vec![]),
        ("mysteryshop.getShopInfo", vec![]),
    ] {
        let s = client.ok(shop_rpc, args);
        assert_eq!(s.i64("goods_key"), Some(0));
        let Some(Value::Array { dense: groups, .. }) = s.get_field("va_shop") else {
            panic!("{shop_rpc} va_shop must be outer dense array");
        };
        assert!(!groups.is_empty(), "{shop_rpc} va_shop must have group[0]");
        let Value::Array { dense: items, .. } = &groups[0] else {
            panic!("{shop_rpc} va_shop[1] must be inner dense array of item tables");
        };
        assert!(!items.is_empty());
        assert!(items[0].i64("idx").is_some());
        assert!(items[0].i64("id").is_some());
        assert!(items[0].i64("num").is_some());
    }

    // 4. `sign.getInfo` (`rechargeRmb`), `dota.getInfo` & `discover.getRewardCity` (`elite_max_layer`),
    // `achievements.getShowAchievements`, `raffle.getInfo`, `praise.getPraiseInfo`, `lordwar.*`,
    // `crossClanBattle.*`, `awakeCopy.getAwakeCopyInfo`, `activityRechargeRebate.getInfo`,
    // `brochureStrategy.getInfo`, `dailyDiscount.getInfo`, `shareInvite.getInfo`, `activityBinding.getInfo`
    let sign = client.call_rpc("sign.getInfo", vargs![], false).ret;
    assert_eq!(sign.i64("rechargeRmb"), Some(0));
    assert!(sign.get_field("va_recharge_sign").is_some());

    let dota = client.call_rpc("dota.getInfo", vargs![], false).ret;
    assert_eq!(dota.i64("elite_max_layer"), Some(0));

    let disc = client
        .call_rpc("discover.getRewardCity", vargs![], false)
        .ret;
    assert_eq!(disc.i64("elite_max_layer"), Some(0));

    let ach = client
        .call_rpc("achievements.getShowAchievements", vargs![], false)
        .ret;
    assert!(ach.get_field("achievements").is_some());
    assert!(ach.get_field("have_receive").is_some());

    let raf = client.call_rpc("raffle.getInfo", vargs![], false).ret;
    assert!(raf.get_field("raffle").is_some());
    assert!(raf.get_field("hot_raffle").is_some());
    assert!(raf.get_field("red_raffle").is_some());

    let praise = client.call_rpc("praise.getPraiseInfo", vargs![], false).ret;
    assert_eq!(praise.i64("praise_num"), Some(0));
    assert!(praise.get_field("va_praise").is_some());

    let lw_prom = client
        .call_rpc("lordwar.getPromotionInfo", vargs![], false)
        .ret;
    assert_eq!(lw_prom.i64("round"), Some(0));
    let lw_lord = client.call_rpc("lordwar.getLordInfo", vargs![], false).ret;
    assert_eq!(lw_lord.str_f("ret"), Some("ok"));
    assert_eq!(lw_lord.i64("round"), Some(0));

    let cc_info = client
        .call_rpc("crossClanBattle.getInfo", vargs![], false)
        .ret;
    assert_eq!(cc_info.str_f("ret"), Some("no"));
    assert_eq!(cc_info.i64("round"), Some(0));
    let cc_prom = client
        .call_rpc("crossClanBattle.getPromotionInfo", vargs![], false)
        .ret;
    assert!(cc_prom.get_field("arrProGuild").is_some());
    assert_eq!(cc_prom.i64("round"), Some(8));

    let awake_cp = client
        .call_rpc("awakeCopy.getAwakeCopyInfo", vargs![], false)
        .ret;
    assert!(awake_cp.get_field("pass_str").is_some());
    assert_eq!(awake_cp.i64("last_attack_num"), Some(3));

    let rebate = client
        .call_rpc("activityRechargeRebate.getInfo", vargs![], false)
        .ret;
    assert_eq!(rebate.i64("raffle"), Some(3));
    assert!(rebate.get_field("va_reward").is_some());
    let rebate_claim = client
        .call_rpc("activityRechargeRebate.recieveReward", vargs![1, 1], false)
        .ret;
    assert_eq!(rebate_claim.as_str(), Some("ok"));
    let rebate_wheel = client
        .call_rpc("activityRechargeRebate.getLotteryReward", vargs![], false)
        .ret;
    assert!(matches!(rebate_wheel, Value::Array { ref dense,.. } if dense.len() == 2));

    let broch = client
        .call_rpc("brochureStrategy.getInfo", vargs![], false)
        .ret;
    assert_eq!(broch.i64("brochure_strategy_level"), Some(1));
    assert!(broch.get_field("va_brochure_strategy").is_some());
    assert!(broch.get_field("va_get_brochure_strategy").is_some());

    let dd = client
        .call_rpc("dailyDiscount.getInfo", vargs![], false)
        .ret;
    assert!(dd.get_field("productBuy").is_some());
    assert!(dd.get_field("rechargePointRec").is_some());

    let si = client.call_rpc("shareInvite.getInfo", vargs![], false).ret;
    assert!(si.get_field("va_rec_share").is_some());
    assert!(si.get_field("va_rec_invite").is_some());

    let bind = client
        .call_rpc("activityBinding.getInfo", vargs![], false)
        .ret;
    assert_eq!(bind.get_field("isOpen"), Some(&Value::Bool(false)));

    let gaa = client
        .call_rpc("godAnimalAdventure.getInfo", vargs![], false)
        .ret;
    assert!(
        gaa.get_field("va_map").is_some()
            && gaa.get_field("va_adventure_buy").is_some()
            && gaa.get_field("va_map_buy").is_some()
    );

    // 5. `formation.getSquad` / `formation.getHeroes` / `formation.getExtra` hid consistency with `hero.getAllHeroes`
    let all_heroes = client.call_rpc("hero.getAllHeroes", vargs![], false).ret;
    for f_rpc in [
        "formation.getSquad",
        "formation.getHeroes",
        "formation.getExtra",
    ] {
        let f_res = client.ok(f_rpc, vargs![]);
        let Value::Array { dense: slots, .. } = f_res else {
            panic!("{f_rpc} must return dense array");
        };
        for slot_val in slots {
            let hid = slot_val.as_i64().unwrap_or(0);
            if hid > 0 {
                assert!(
                    all_heroes.get_field(&hid.to_string()).is_some(),
                    "{f_rpc} returned dangling hid={hid} missing from hero.getAllHeroes"
                );
            }
        }
    }

    // 6. Issue #3: Grant standard-only `6101` (`Tôn-Trương Liêu`) & missing-skill `283` (`Vương Việt`),
    // deploy them, and verify `copy.attack` emits `6610102/6610101` and safe fallback `1001/2001`!
    let _ = client.call_rpc("chat.sendWorld", vargs![1, "/level 50"], false);
    let _ = client.call_rpc("chat.sendWorld", vargs![1, "/hero 6101"], false);
    let _ = client.call_rpc("chat.sendWorld", vargs![1, "/hero 283"], false);
    let heroes_now = client.call_rpc("hero.getAllHeroes", vargs![], false).ret;
    let mut hid_6101 = 0i64;
    let mut hid_283 = 0i64;
    if let Value::Object(m) = heroes_now {
        for (k, v) in m.iter() {
            match v.i64("htid") {
                Some(6101) => hid_6101 = k.parse().unwrap(),
                Some(283) => hid_283 = k.parse().unwrap(),
                _ => {}
            }
        }
    }
    assert!(hid_6101 > 0 && hid_283 > 0);
    client.ok_all(&[
        ("formation.setHeroToPosition", vargs![hid_6101 as i32, 4]),
        ("formation.setHeroToPosition", vargs![hid_283 as i32, 5]),
    ]);

    let atk = client
        .call_rpc("copy.attack", vargs![1001, 100_101], false)
        .ret;
    let team1 = atk
        .get_field("battleInfo")
        .and_then(|b| b.get_field("arrTeam1"))
        .and_then(|t| match t {
            Value::Array { dense, .. } => dense.first(),
            other => other.get_field("1"),
        })
        .and_then(|u| u.get_field("arrHero"))
        .unwrap();
    let mut saw_6101 = false;
    let mut saw_283 = false;
    if let Value::Object(units) = team1 {
        for (_, u) in units.iter() {
            let u_htid = u.i64("htid").unwrap_or(0);
            let n_sid = u.i64("normalSkill").unwrap_or(0) as u32;
            let r_sid = u.i64("rageSkill").unwrap_or(0) as u32;
            assert!(
                gserver_data::is_validated_skill_id(n_sid),
                "unvalidated normalSkill={n_sid}"
            );
            assert!(
                gserver_data::is_validated_skill_id(r_sid),
                "unvalidated rageSkill={r_sid}"
            );
            if u_htid == 6101 {
                assert_eq!((n_sid, r_sid), (6610102, 6610101));
                saw_6101 = true;
            } else if u_htid == 283 {
                assert_eq!(
                    (n_sid, r_sid),
                    (
                        gserver_data::FALLBACK_NORMAL_SKILL_ID,
                        gserver_data::FALLBACK_RAGE_SKILL_ID
                    )
                );
                saw_283 = true;
            }
        }
    }
    assert!(
        saw_6101 && saw_283,
        "both 6101 and 283 must appear in battle team1"
    );

    drop(client);
    server.shutdown();
}

#[test]
fn m3_core_gameplay_hardening_all_rpcs_dual_socket_and_wal_restart_e2e() {
    let (_tmp, cfg, server) = boot_strict("m3_hardening");
    let (http_addr, tcp_addr) = (server.http_addr, server.tcp_addr);

    let ticket = strict_auth_guest(http_addr, "m3_player_alpha");
    let pid = ticket.pid.clone();
    let mut client = StrictWireClient::connect(tcp_addr);
    client.ok_all(&[
        ("user.login", vargs![ticket.login_map()]),
        ("user.createUser", vargs![1, "M3HaoKiet"]),
    ]);
    let summary = client.call_rpc("user.getUserBeforLogin", vargs![], false);
    let uid = summary.ret.i64("uid").expect("uid") as u64;
    client.ok_str("user.userLogin", vargs![uid as i32], "ok");

    // Task 1, 2, 3: Stat keys, authentic monster skills, & battleInfo.extraMonster
    client.ok_all(&[
        ("copy.attack", vargs![1001, 100_101]),
        ("copy.pass", vargs![1001, 100_101]),
    ]);
    let atk2 = client.ok("copy.attack", vargs![1001, 100_102]);
    let bi2 = atk2.get_field("battleInfo").expect("battleInfo");
    let extra2 = bi2.get_field("extraMonster").expect("extraMonster");
    let em_92 = extra2.get_field("10010292").expect("extraMonster 10010292");
    assert_eq!(em_92.i64("normalSkill"), Some(40302));
    assert_eq!(em_92.i64("rageSkill"), Some(93));
    for stat_key in [
        "hpBase",
        "meleeAtkBase",
        "magicAtkBase",
        "meleeDefBase",
        "magicDefBase",
        "generalAtkBase",
        "speedBase",
        "initRage",
        "rageTop",
        "finalDamage",
        "hit",
        "crit",
    ] {
        assert!(
            em_92.get_field(stat_key).is_some(),
            "missing PropertyKey {stat_key}"
        );
    }
    assert!(
        em_92.get_field("1").is_none(),
        "numeric PropertyKey '1' must not be emitted"
    );

    // Task 4: Dynamic switchfunc.getSwitch + tmSwitchFunc.getSwitch + brochure_strategy_level=1
    client.ok("switchfunc.getSwitch", vargs![]);
    let _ = client.call_rpc("chat.sendWorld", vargs![1, "/level 85"], false);
    let sw_lv85 = client.ok("switchfunc.getSwitch", vargs![]);
    let Value::Array { dense: sw_arr, .. } = sw_lv85 else {
        panic!("switchfunc.getSwitch must return dense array");
    };
    let sw_set: std::collections::BTreeSet<i64> = sw_arr.iter().filter_map(Value::as_i64).collect();
    assert!(
        sw_set.contains(&46),
        "NODE_46 (CopySweep, req Lv18) must unlock at Lv85"
    );
    assert!(
        sw_set.contains(&133),
        "NODE_133 (RoyalCity, req Lv80) must unlock at Lv85"
    );

    client.ok("tmSwitchFunc.getSwitch", vargs![]);

    let broch = client.call_rpc("brochureStrategy.getInfo", vargs![], false);
    assert_eq!(broch.ret.i64("brochure_strategy_level"), Some(1));

    // Task 5: RoyalCity actual bound TCP port + dual-socket login + barrage.sendBarrage
    let host_res = client.ok("imperialcity.getImperialCityHost", vargs![]);
    assert_eq!(host_res.i64("port"), Some(i64::from(tcp_addr.port())));
    let mut rc_sock = StrictWireClient::connect(tcp_addr);
    let rc_login = rc_sock.ok("imperialcity.login", vargs!["game2900161", pid.clone()]);
    assert_eq!(rc_login.str_f("ret"), Some("ok"));
    rc_sock.ok("imperialcity.enter", vargs![100, 100]);
    assert_eq!(
        rc_sock.call_rpc("barrage.set", vargs![true, 1], false).ret,
        Value::Bool(true)
    );
    let b_send = rc_sock.ok("barrage.sendBarrage", vargs![1, "Hello M3 Barrage"]);
    assert_eq!(b_send, Value::Bool(true));
    assert!(
        rc_sock
            .drain_pushes()
            .iter()
            .any(|p| p.callback_name.as_deref() == Some("re.barrage.sendmessage")),
        "barrage.sendBarrage must push re.barrage.sendmessage"
    );
    assert_eq!(
        rc_sock.call_rpc("barrage.leaveRoom", vargs![], false).ret,
        Value::Bool(true)
    );
    drop(rc_sock);
    // Primary socket must still remain alive and responsive after RoyalCity socket disconnects!
    client.ok("user.getUser", vargs![]);

    // Task 6: arena.quickChallenge +1 fix (`[my_pos, target_pos, target_uid, bPassFight]`)
    let ent_before = client.ok("arena.enterArena", vargs![]);
    let my_pos = ent_before.i64("position").unwrap_or(16);
    let atk_before = ent_before.i64("attack_num").unwrap_or(0);
    client.ok("arena.quickChallenge", vargs![my_pos as i32, 15, 15, true]);
    let ent_after_qc = client.call_rpc("arena.enterArena", vargs![], false);
    assert_eq!(
        ent_after_qc.ret.i64("attack_num"),
        Some(atk_before + 1),
        "arena.quickChallenge must increment attack_num by exactly 1, never +5"
    );
    let pos_after_qc = ent_after_qc.ret.i64("position").unwrap_or(15);
    assert_eq!(
        pos_after_qc, 15,
        "winning arena.quickChallenge vs rank 15 must swap ladder rank to 15"
    );

    // Task 7: Mutate Arena, Mail, Reward, Shop, Online, DailyTask before cold restart
    client.ok_all(&[
        ("arena.challenge", vargs![pos_after_qc as i32, 14]),
        ("arena.quickChallenge", vargs![14, 15]),
        ("arena.quickChallenge", vargs![14, 15]),
        ("arena.quickChallenge", vargs![14, 15]),
        ("arena.fetchChallengeNumReward", vargs![1]),
    ]);
    let mail_send = client.ok(
        "mail.sendMail",
        vargs![uid as i32, "M3WAL", "Persisted body"],
    );
    let sent_mid = mail_send.i64("mid").unwrap();
    client.ok("reward.giftByCode", vargs!["GSERVERVIP888"]);
    let sh_info = client.call_rpc("shop.getInfo", vargs![1], false);
    let sh_gk = sh_info.ret.i64("goods_key").unwrap_or(0).to_string();
    client.ok("shop.buy", vargs![1, sh_gk, 1, 101, 1]);
    let _ = client.call_rpc("chat.sendWorld", vargs![1, "/copper 100000"], false);
    client.ok_all(&[
        ("copy.attack", vargs![1001, 100101]),
        ("copy.pass", vargs![1001, 100101]),
        ("copy.sweep", vargs![1001, 100101, 9]),
        ("dailytask.receiveTask", vargs![1]),
        ("heroLegend.open", vargs![1001]),
        ("heroLegendCopy.attack", vargs![7001, 700101]),
        ("heroLegendCopy.pass", vargs![7001, 700101, 7]),
    ]);

    // Task 8: TimeMachine + Evaluate + Forge + Exchange + Arena extra + Activities + OnlineFestival
    let tm_ent_first = client.ok("tmUser.enter", vargs![]);
    assert_eq!(tm_ent_first.str_f("ret"), Some("no_user"));
    let tm_create = client.ok("tmUser.createUser", vargs![202]);
    assert_eq!(tm_create.as_str(), Some("ok"));
    let tm_ent = client.ok("tmUser.enter", vargs![]);
    assert_eq!(tm_ent.str_f("ret"), Some("ok"));
    assert!(tm_ent.get_field("level").is_some());
    client.ok_all(&[
        ("tmTimeMachine.getInfo", vargs![]),
        ("timeMachineCopy.getStronghRecord", vargs![1001, 100101]),
        ("timeMachineArena.getInfo", vargs![]),
    ]);
    client.ok_str("timeMachineArena.enter", vargs![], "ok");
    client.ok_all(&[
        ("timeMachineTreasureBox.getInfo", vargs![]),
        ("tmProgress.getInfo", vargs![]),
        ("tmHeroTitle.getAllHeroTitle", vargs![]),
        ("tmPlayerTitle.getAllPlayerTitle", vargs![]),
        ("onlineFestival.getInfo", vargs![]),
        ("onlineFestival.receive", vargs![1]),
        ("onlineFestivalReset.getInfo", vargs![]),
        ("onlineFestivalReset.receive", vargs![1]),
    ]);
    client.ok_str("tmUser.leave", vargs![], "ok");

    let ev_id = client
        .call_rpc(
            "evaluate.doEvaluate",
            vargs![201, "Triệu Vân quá mạnh"],
            false,
        )
        .ret
        .as_i64()
        .expect("eval id");
    client.ok_str("evaluate.praise", vargs![ev_id as i32], "ok");
    client.ok_str("evaluate.negative", vargs![ev_id as i32], "ok");
    let ev_list = client.ok("evaluate.getHeroEvaluate", vargs![201]);
    assert!(ev_list.get_field("hotEvaluate").is_some());

    // Forge & Exchange (`armWashCancel`, `armWashTransfer`, `upgradeRune`, Pet, GodAnimal, `exchangeAwake`, `composeHeroLegend`, `quickComposeYanWuSoul`)
    client.gms(&[
        "/item 100001 1",
        "/item 100002 1",
        "/item 400001 1",
        "/item 600001 1",
        "/item 3700001 30",
        "/item 4100001 3",
        "/item 19030 100",
    ]);
    let bag_now = client.call_rpc("bag.bagInfo", vargs![], false).ret;
    let (_arm1_gid, arm1_raw) = find_bag_entry_by_tid(&bag_now, "arm", 100_001).expect("arm1");
    let (_arm2_gid, arm2_raw) = find_bag_entry_by_tid(&bag_now, "arm", 100_002).expect("arm2");
    let (_pet1_gid, pet1_raw) = find_bag_entry_by_tid(&bag_now, "pet", 400_001).expect("pet1");
    let (_ga1_gid, ga1_raw) = find_bag_entry_by_tid(&bag_now, "god_animal", 600_001).expect("ga1");
    let arm1_id = arm1_raw as i32;
    let arm2_id = arm2_raw as i32;
    let pet1_id = pet1_raw as i32;
    let ga1_id = ga1_raw as i32;

    client.ok("forge.armWashRefresh", vargs![arm1_id]);
    client.ok_str("forge.armWashCancel", vargs![arm1_id], "ok");
    client.ok_all(&[
        ("forge.armWashRefresh", vargs![arm1_id]),
        ("forge.armWashApply", vargs![arm1_id]),
    ]);
    client.ok_str("forge.armWashTransfer", vargs![arm1_id, arm2_id], "ok");
    client.ok_str("forge.upgradeRune", vargs![arm1_id], "ok");
    assert!(client
        .call_rpc("forge.reinforcePet", vargs![pet1_id, 1], false)
        .ret
        .get_field("newlv")
        .is_some());
    assert!(client
        .call_rpc("forge.upgradePet", vargs![pet1_id], false)
        .ret
        .as_i64()
        .is_some());
    client.ok_str("forge.breakPet", vargs![pet1_id], "ok");
    assert!(client
        .call_rpc("forge.reinforceGodAnimal", vargs![ga1_id, 1], false)
        .ret
        .get_field("newlv")
        .is_some());
    assert!(client
        .call_rpc("forge.upgradeGodAnimal", vargs![ga1_id, 1], false)
        .ret
        .get_field("newlv")
        .is_some());
    client.ok_str("forge.upgradeStarGodAnimal", vargs![ga1_id], "ok");

    client.ok_all(&[
        ("exchange.composeHeroLegend", vargs![3_700_001, 1]),
        ("exchange.quickComposeYanWuSoul", vargs![]),
        ("exchange.exchangeAwake", vargs![300_001]),
        ("arena.refreshPlayerList", vargs![]),
        ("arena.clearFightCd", vargs![]),
        ("arena.buyAddedChallenge", vargs![1]),
        ("arena.sendRankReward", vargs![]),
    ]);

    for act_rpc in [
        "activityLimit.getInfo",
        "activityRechargeDouble.getInfo",
        "activityRechargeGift.getInfo",
        "activityDailyFundDraw.getInfo",
        "activity9Years.getInfo",
        "activityHeroesTreasure.getInfo",
        "activityPowerWheel.getInfo",
        "activitySecretEdict.getInfo",
        "activityActiveTaskShop.getInfo",
    ] {
        client.ok(act_rpc, vargs![]);
    }

    drop(client);
    server.shutdown();

    // Cold WAL Restart: Verify Arena, Mail, Reward, Shop, DailyTask all survived!
    let server2 = RunningServer::start(cfg).expect("cold restart server");
    let ticket2 = strict_auth_guest(server2.http_addr, "m3_player_alpha");
    let mut client2 = StrictWireClient::connect(server2.tcp_addr);
    client2.ok("user.login", vargs![ticket2.login_map()]);
    client2.ok_str("user.userLogin", vargs![uid as i32], "ok");

    let post_arena = client2.call_rpc("arena.enterArena", vargs![], false).ret;
    assert_eq!(
        post_arena.i64("position"),
        Some(14),
        "Arena pos must survive cold restart"
    );
    client2.err(
        "arena.fetchChallengeNumReward",
        vargs![1],
        "already_claimed",
    );

    let post_mails = client2.call_rpc("mail.getMailBoxList", vargs![], false).ret;
    let Value::Array {
        dense: mail_arr, ..
    } = post_mails
    else {
        panic!("mail list must be array");
    };
    assert!(
        mail_arr.iter().any(|m| m.i64("mid") == Some(sent_mid)),
        "sent mail must survive cold restart"
    );

    client2.err(
        "reward.giftByCode",
        vargs!["GSERVERVIP888"],
        "already_redeemed",
    );

    let post_shop = client2.call_rpc("shop.getInfo", vargs![1], false).ret;
    let bought_persisted = post_shop
        .get_field("goods_list")
        .and_then(|gl| gl.get_field("1"))
        .and_then(|o| o.get_field("num"))
        .and_then(Value::as_i64);
    assert_eq!(
        bought_persisted,
        Some(1),
        "shop bought count must survive cold restart"
    );

    client2.err_all(&[
        ("dailytask.receiveTask", vargs![1], "task_already_claimed"),
        (
            "onlineFestival.receive",
            vargs![1],
            "invalid_parameter:already_claimed",
        ),
    ]);
    let post_dt = client2.ok("dailytask.getInfo", vargs![]);
    assert_eq!(
        post_dt
            .get_field("dailytask")
            .and_then(|d| d.get_field("1"))
            .and_then(|t| t.get_field("task_status"))
            .and_then(Value::as_i64),
        Some(4),
        "claimed dailytask must retain task_status=4 after cold restart"
    );
    let post_hl = client2.ok("heroLegend.getInfo", vargs![]);
    let hl_books: Vec<i64> = match post_hl {
        Value::Array { dense, .. } => dense.iter().filter_map(Value::as_i64).collect(),
        _ => Vec::new(),
    };
    assert!(
        hl_books.contains(&1001),
        "heroLegend.open(1001) must survive cold restart, got {hl_books:?}"
    );
    let post_hlc = client2.ok("heroLegendCopy.getList", vargs![]);
    assert_eq!(
        post_hlc.i64("attack_num"),
        Some(1),
        "heroLegendCopy attack_num must survive cold restart"
    );
    assert_eq!(
        post_hlc
            .get_field("copyData")
            .and_then(|d| d.get_field("7001"))
            .and_then(|c| c.get_field("star"))
            .and_then(Value::as_i64),
        Some(3),
        "heroLegendCopy chapter 7001 stars must survive cold restart"
    );

    drop(client2);
    server2.shutdown();
}

#[test]
fn m3_iter2_timers_babel_recover_reward_and_lv1_to_lv90_essential_rpcs_strict_all() {
    let (_tmp, cfg, server) = boot_strict("m3_iter2_strict_all");
    let ticket = strict_auth_account(server.http_addr, "m3_iter2_acc", "TamQuoc@2026");
    let _pid = ticket.pid.clone();
    let mut client = StrictWireClient::connect(server.tcp_addr);

    client.ok_all(&[
        ("user.login", vargs![ticket.login_map()]),
        ("user.createUser", vargs![1, "Iter2Hero"]),
    ]);
    let uid = client
        .call_rpc("user.getUserBeforLogin", vargs![], false)
        .ret
        .i64("uid")
        .unwrap();
    client.ok_str("user.userLogin", vargs![uid as i32], "ok");

    // 1. Lv10: classicWar.getClassicWarInfo must already succeed under --strict-all (no unsupported_method!)
    client.gm("/level 10");
    let cw10 = client.ok("classicWar.getClassicWarInfo", vargs![]);
    assert_eq!(cw10.str_f("ret"), Some("ok"));
    assert_eq!(
        cw10.get_field("myTeamInfo")
            .and_then(|m| m.get_field("ret"))
            .and_then(Value::as_str),
        Some("no")
    );

    // 2. Lv18: verify user.getUser normalized timestamps & switchfunc progression
    client.gm("/level 18");
    let u18 = client.ok_env("user.getUser", vargs![]);
    let srv_time = u18.time.unwrap_or(0) as u64;
    assert!(srv_time > 1_795_500_000);

    // 3. Lv50: Rebel timer, Shop free-refresh timer, Arena reward_time, BabelTower valid NPCs, recoverReward.*
    client.gms(&["/level 50", "/gold 50000", "/copper 2000000"]);

    // Rebel timer normalization: 0 <= srv_time - last_recovery_time < 3600
    let rebel_env = client.ok_env("rebel.getRebelInfo", vargs![]);
    let rebel_now = rebel_env.time.unwrap() as u64;
    let lrt = rebel_env
        .ret
        .i64("last_recovery_time")
        .expect("last_recovery_time") as u64;
    assert!(
        rebel_now >= lrt && rebel_now - lrt < 3_600,
        "RebelData timer interval (3600 - (now - lrt)) must be > 0; now={rebel_now}, lrt={lrt}"
    );

    // Shop free-refresh cooldown: refresh once on Shop 10 (free_num < 10) -> last_free_num_time + 7200 - now > 0
    client.ok_all(&[("shop.getInfo", vargs![10]), ("shop.refresh", vargs![10])]);
    let shop_env = client.ok_env("shop.getInfo", vargs![10]);
    let shop_now = shop_env.time.unwrap() as u64;
    let free_num = shop_env.ret.i64("free_num").unwrap();
    let lft = shop_env.ret.i64("last_free_num_time").unwrap() as u64;
    assert_eq!(free_num, 9);
    assert!(
        lft + 7_200 > shop_now,
        "BaseShopData:getAutoFreeLessTime() must be > 0; lft={lft}, now={shop_now}"
    );

    // Arena reward_time initialized to current epoch, never stale 1_795_400_000
    let arena_env = client.ok("arena.getArenaInfo", vargs![]);
    let reward_time = arena_env.i64("reward_time").unwrap() as u64;
    assert_ne!(reward_time, 1_795_400_000);
    assert!(reward_time >= srv_time.saturating_sub(10));

    // BabelTower valid NPC IDs in 1..=371 (38, 46, 74 instead of 1011, 1013, 1021)
    let babel_env = client.ok("babeltower.getBabeltowerInfo", vargs![]);
    let npc_info = babel_env
        .get_field("floorInfo")
        .and_then(|f| f.get_field("npcInfo"))
        .expect("floorInfo.npcInfo");
    let npc3 = npc_info
        .get_field("3")
        .and_then(|n| n.get_field("npc"))
        .and_then(Value::as_i64);
    let npc4 = npc_info
        .get_field("4")
        .and_then(|n| n.get_field("npc"))
        .and_then(Value::as_i64);
    let npc5 = npc_info
        .get_field("5")
        .and_then(|n| n.get_field("npc"))
        .and_then(Value::as_i64);
    assert_eq!((npc3, npc4, npc5), (Some(38), Some(46), Some(74)));

    // DotaTower normal cap 270 & sequential frontier gate
    client.ok("dota.attack", vargs![1]);
    client.err("dota.attack", vargs![270], "layer_locked");
    client.err("dota.attack", vargs![271], "invalid_tower_layer");

    // FindBack (`recoverReward.*`): getInfo -> recover (type 1) -> recoverAll (type 2) -> persisted empty
    let fb_info = client.ok("recoverReward.getInfo", vargs![]);
    let Value::Array {
        dense: ref fb_rows, ..
    } = fb_info
    else {
        panic!("recoverReward.getInfo must return dense array");
    };
    assert_eq!(fb_rows.len(), 3);
    client.ok_str("recoverReward.recover", vargs![1, 1], "ok");
    client.ok_str("recoverReward.recoverAll", vargs![2, tdense![4, 5]], "ok");
    let fb_after = client.ok("recoverReward.getInfo", vargs![]);
    assert_eq!(fb_after, Value::empty_array());

    // 4. Lv80 & Lv90: Sweep ALL 33+ MainProxy:essentialData() RPCs under --strict-all (ZERO unsupported_method!)
    for lv in [50i32, 80, 90] {
        client.ok_all(&[
            ("chat.sendWorld", vargs![1, format!("/level {lv}")]),
            ("switchfunc.getSwitch", vargs![]),
        ]);
    }

    let essential_rpcs: &[(&str, Vec<Value>)] = &[
        ("classicWar.getClassicWarInfo", vec![]),
        ("recoverReward.getInfo", vec![]),
        ("activityFestivalCouplet.getInfo", vec![]),
        ("kingRoad.getInfo", vec![]),
        ("guild.getMemberInfo", vec![Value::Int(uid as i32)]),
        ("guild.getGuildList", vec![Value::Int(0), Value::Int(10)]),
        ("mine.getSelfInfo", vec![]),
        ("mine.getMyPageInfo", vec![Value::Int(1), Value::Int(1001)]),
        ("mine.getPageInfo", vec![tdense![1001]]),
        ("mine.getTechInfo", vec![]),
        ("guildarmy.getInfo", vec![Value::empty_array()]),
        ("celebration.getInfo", vec![]),
        ("activityFestivalFireworks.getInfo", vec![]),
        ("worldarena.getWorldArenaState", vec![]),
        ("book.getAllData", vec![Value::String("spirit".into())]),
        ("book.getAllData", vec![Value::String("godarm".into())]),
        ("book.getAllData", vec![Value::String("pet".into())]),
        ("book.getBaseData", vec![Value::String("godanimal".into())]),
        ("book.getBaseData", vec![Value::String("brochure".into())]),
        ("passcity.getInfo", vec![]),
        ("crossClanBattle.getMyInfo", vec![Value::Int(uid as i32)]),
        ("heroLegend.getInfo", vec![]),
        ("heroLegendCopy.getList", vec![]),
        ("worldTrinity.getNoticeInfo", vec![]),
        ("worldRank.getInfo", vec![Value::Int(1)]),
        ("starSoul.getStarSoul", vec![]),
        ("worldperson.getInfo", vec![]),
        ("godarmMonster.getInfo", vec![]),
        ("survival.getInfo", vec![]),
        ("contest.getContestInfo", vec![]),
        ("worldMine.getMyInfo", vec![]),
        ("animalCopy.getInfo", vec![]),
        ("trialRoad.getInfo", vec![]),
        ("brochureCopy.getInfo", vec![]),
        ("activityDiagramsWheel.getInfo", vec![]),
        ("happyLottery.getInfo", vec![]),
        ("activityMonsterNian.getInfo", vec![]),
        ("activity3KCelebration.getInfo", vec![]),
        ("activityBack.getInfo", vec![]),
        ("activityFestivalCeremony.getInfo", vec![]),
        ("activitySaveGoldExchange.getInfo", vec![]),
    ];

    for (method, args) in essential_rpcs {
        let resp = client.call_rpc(method, args.clone(), false);
        assert_ne!(
            resp.err, "unsupported_method",
            "{method} returned unsupported_method under --strict-all"
        );
        assert_eq!(resp.err, "ok", "{method} failed with err={}", resp.err);
    }

    // Spot-check critical Lua parseData schema contracts on responses
    let tr = client.call_rpc("trialRoad.getInfo", vargs![], false).ret;
    assert_eq!(tr.str_f("errCode"), Some("ok"));
    assert!(tr
        .get_field("va_task")
        .and_then(|t| t.get_field("typeData"))
        .is_some());
    assert!(tr
        .get_field("va_task")
        .and_then(|t| t.get_field("rewardData"))
        .is_some());

    let cp = client
        .call_rpc("activityFestivalCouplet.getInfo", vargs![], false)
        .ret;
    assert_eq!(cp.i64("reward"), Some(0));
    assert!(cp.get_field("today").is_some());

    let gd = client
        .call_rpc("guild.getMemberInfo", vargs![uid as i32], false)
        .ret;
    assert_eq!(gd.as_str(), Some("not_In_Guild"));

    let pc = client.call_rpc("passcity.getInfo", vargs![], false).ret;
    assert!(pc
        .get_field("va_team")
        .and_then(|t| t.get_field("arrHero"))
        .is_some());

    drop(client);
    server.shutdown();

    // 5. Cold WAL restart: recoverReward claimed state & shop free_num must persist!
    let server2 = RunningServer::start(cfg).expect("cold restart server");
    let ticket2 = strict_auth_account(server2.http_addr, "m3_iter2_acc", "TamQuoc@2026");
    let mut client2 = StrictWireClient::connect(server2.tcp_addr);
    client2.ok("user.login", vargs![ticket2.login_map()]);
    client2.ok_str("user.userLogin", vargs![uid as i32], "ok");
    let fb_cold = client2.ok("recoverReward.getInfo", vargs![]);
    assert_eq!(fb_cold, Value::empty_array());
    let shop_cold = client2.ok("shop.getInfo", vargs![10]);
    assert_eq!(shop_cold.i64("free_num"), Some(9));
    drop(client2);
    server2.shutdown();
}

#[test]
fn m3_iter3_time_machine_and_dota_strict_all() {
    let (_tmp, cfg, server) = boot_strict("m3_iter3_tm_strict_all");
    let ticket = strict_auth_account(server.http_addr, "m3_iter3_acc", "TamQuoc@2026");
    let pid = ticket.pid.clone();
    let mut client = StrictWireClient::connect(server.tcp_addr);

    client.ok_all(&[
        ("user.login", vargs![ticket.login_map()]),
        ("user.createUser", vargs![1, "Iter3TM"]),
    ]);
    let uid = client
        .call_rpc("user.getUserBeforLogin", vargs![], false)
        .ret
        .i64("uid")
        .unwrap();
    client.ok_str("user.userLogin", vargs![uid as i32], "ok");

    for cmd in [
        "/level 90",
        "/gold 100000",
        "/copper 500000",
        "/item 19178 800",
        "/item 19186 2",
    ] {
        client.ok("chat.sendWorld", vargs![1, cmd]);
    }

    // 1. Boot-blocking MainScene_TM RPCs under --strict-all
    // Finding 3: HeroBookEngine excludes protagonist `1`/`2` and only emits/activates the 32 unlockable htids.
    let hb = client.ok("tmHeroBook.getInfo", vargs![]);
    assert!(
        hb.get_field("1").is_none(),
        "protagonist 1 must not appear in tmHeroBook.getInfo: {:?}",
        hb
    );
    client.err("tmHeroBook.activate", vargs![1], "invalid_htid");
    client.gm("/hero 101");
    let hb_with_101 = client.ok("tmHeroBook.getInfo", vargs![]);
    assert_eq!(hb_with_101.i64("101"), Some(1));
    let hb_act = client.ok("tmHeroBook.activate", vargs![101]);
    assert_eq!(hb_act.as_str(), Some("ok"));
    assert_eq!(
        client
            .call_rpc("heroBook.getInfo", vargs![], false)
            .ret
            .i64("101"),
        Some(2)
    );

    client.ok_methods(&["tmCrossGuildWar.getTaskInfo", "crossGuildWar.getTaskInfo"]);

    let wc = client.ok("tmWorldChampion.getInfo", vargs![]);
    assert_eq!(wc.str_f("ret"), Some("ok"));
    assert_eq!(
        client
            .call_rpc("worldChampion.getInfo", vargs![], false)
            .ret
            .str_f("ret"),
        Some("ok")
    );

    client.ok("tmCopyDaily.getDailyCopyInfo", vargs![]);

    // 2. dota.* / tmDota.* & timeMachineDotaTop.*
    let dota_info = client.ok("tmDota.getInfo", vargs![]);
    assert!(dota_info.get_field("normal_now_attack_num").is_some());
    assert!(dota_info.get_field("elite_now_attack_num").is_some());

    client.gms(&[
        "/level 150",
        "/hero 102",
        "/hero 201",
        "/hero 301",
        "/item 169101 3",
        "/item 169102 3",
        "/item 169103 3",
        "/item 169104 3",
    ]);
    for slot in 1..=3i32 {
        for (sub, tid) in [(1i32, 169_101i64), (2, 169_102), (3, 169_103), (4, 169_104)] {
            let bag_iter3 = client.call_rpc("bag.bagInfo", vargs![], false).ret;
            if let Some((_g, arm_id)) = find_bag_entry_by_tid(&bag_iter3, "arm", tid) {
                client.ok("formation.addArming", vargs![slot, sub, arm_id as i32]);
            }
        }
    }
    client.err("dota.attackNormalTower", vargs![20], "layer_locked");
    for fl in 1..=20 {
        client.ok("dota.attackNormalTower", vargs![fl]);
        client.ok(
            "dota.resultNormalTower",
            vargs![fl, Value::empty_array(), true],
        );
        if fl % 5 == 0 && fl < 20 {
            client.ok("dota.openBoxReward", vargs![]);
        }
    }
    client.ok_all(&[
        ("dota.openBoxReward", vargs![]),
        ("dota.attackEliteTower", vargs![1]),
        ("dota.passEliteTower", vargs![1]),
        ("dota.sweepEliteTower", vargs![1]),
        ("dota.buyNormalAttackNum", vargs![1]),
        ("dota.buyEliteAttackNum", vargs![1]),
        ("dota.resetNormalTower", vargs![]),
        ("dota.sweepNormalTower", vargs![]),
        ("dota.resetNormalTower", vargs![]),
        ("dota.sweepNormalTowerQuick", vargs![]),
        ("dota.resetNormalTower", vargs![]),
    ]);
    // TM Dota Tower is isolated from Main World Dota Tower (does not leak Main World's layer 21):
    let onekey_dota = client.ok("tmDota.oneKeySweepNormalTower", vargs![]);
    assert_eq!(onekey_dota.i64("layer"), Some(5));

    let top_info = client.ok("timeMachineDotaTop.getInfo", vargs![]);
    assert_eq!(top_info.i64("isRecDay"), Some(0));

    let layer_rank = client.ok("timeMachineDotaTop.getLayerRank", vargs![]);
    assert_eq!(
        layer_rank
            .get_field("self")
            .and_then(|s| s.get_field("layer"))
            .and_then(Value::as_i64),
        Some(5)
    );
    let first_rank_row = layer_rank
        .get_field("rank")
        .and_then(val_dense)
        .and_then(|a| a.first())
        .expect("at least 1 rank row");
    assert!(
        first_rank_row.i64("server_id").is_some(),
        "server_id must be numeric for Lua modulo"
    );
    assert_ne!(
        first_rank_row.i64("dress_id"),
        Some(0),
        "dress_id must be omitted (nil) rather than 0"
    );

    client.ok("timeMachineDotaTop.getRankHistory", vargs![]);
    client.ok_str("timeMachineDotaTop.recTodayReward", vargs![], "ok");
    client.ok_str("timeMachineDotaTop.recTodayReward", vargs![], "received");
    client.ok_str("timeMachineDotaTop.recRankReward", vargs![0], "ok");
    let top_form = client.ok(
        "timeMachineDotaTop.getFormation",
        vargs![2900161, pid.clone()],
    );
    assert!(top_form.get_field("userInfo").is_some());
    assert!(top_form.get_field("position").is_some());
    assert!(top_form.get_field("allHeros").is_some());

    // 3. timeMachineArena.*
    let tma_info = client.ok("timeMachineArena.getInfo", vargs![]);
    let top_entry = tma_info
        .get_field("topInfo")
        .and_then(val_dense)
        .and_then(|a| a.first())
        .expect("topInfo[0]");
    assert!(top_entry.i64("server_id").is_some());
    assert!(top_entry.get_field("dress_id").is_none());

    client.ok("timeMachineArena.match", vargs![]);
    let refreshed = client.ok("timeMachineArena.refreshMatchPlayer", vargs![]);
    assert!(refreshed
        .get_field("playerInfo")
        .and_then(val_dense)
        .is_some_and(|a| !a.is_empty()));

    let atk_match = client.ok(
        "timeMachineArena.attackMatchPlayer",
        vargs![2900161, "pid_1"],
    );
    assert_eq!(atk_match.str_f("err"), Some("ok"));
    assert!(atk_match.get_field("battleRecord").is_some());

    let clg_win = client.ok("timeMachineArena.challengeWinner", vargs![2900161, "pid_1"]);
    assert_eq!(clg_win.str_f("err"), Some("ok"));

    let def_rank = client.ok("timeMachineArena.getDefendRank", vargs![]);
    assert!(def_rank.get_field("self").is_some());
    assert!(def_rank.get_field("rank").is_some());

    let tma_form = client.ok("timeMachineArena.getFormation", vargs![2900161, "pid_1"]);
    assert!(tma_form.get_field("userInfo").is_some());
    assert!(tma_form.get_field("allHeros").is_some());

    client.ok("timeMachineArena.getRankHistory", vargs![]);
    client.ok_str("timeMachineArena.recRankReward", vargs![0], "ok");
    client.ok_str("timeMachineArena.leave", vargs![], "ok");

    // 4. timeMachineCopy.oneKeySweepCopy
    let tm_onekey = client.ok("timeMachineCopy.oneKeySweepCopy", vargs![]);
    assert!(tm_onekey.get_field("drop").is_some());
    assert!(tm_onekey.get_field("reward").is_some());
    assert!(tm_onekey
        .get_field("list")
        .and_then(|l| l.get_field("copyData"))
        .is_some());

    // 5. tmProgress.getInfo & tmProgress.receiveReward (advance TM Dota sequentially from 5 -> 21 => "3" == 10021 => ID 301 eligible!)
    // Floor 5 box was already claimed atomically inside `tmDota.oneKeySweepNormalTower`.
    client.err("tmDota.openBoxReward", vargs![], "box_already_opened");
    for fl in 6..=21 {
        client.ok_all(&[
            ("tmDota.attackNormalTower", vargs![fl]),
            (
                "tmDota.resultNormalTower",
                vargs![fl, Value::empty_array(), true],
            ),
        ]);
        if fl % 5 == 0 {
            client.ok("tmDota.openBoxReward", vargs![]);
        }
    }
    let prog = client.ok("tmProgress.getInfo", vargs![]);
    assert_eq!(
        prog.get_field("data")
            .and_then(|d| d.get_field("3"))
            .and_then(Value::as_i64),
        Some(10021)
    );
    client.ok_str("tmProgress.receiveReward", vargs![301], "ok");
    client.ok_str("tmProgress.receiveReward", vargs![301], "received");

    // 6. timeMachineTreasureBox.{getInfo, openBox, boxLevelUp}
    let tb_open_1arg = client.ok("timeMachineTreasureBox.openBox", vargs![1]);
    assert!(tb_open_1arg.get_field("copper").is_some());
    assert!(tb_open_1arg.get_field("item").is_some());

    // Open remaining 750 boxes to cross 4000 box exp and level up box 1
    client.ok("timeMachineTreasureBox.openBox", vargs![1, 750]);
    client.ok_str("timeMachineTreasureBox.boxLevelUp", vargs![1], "ok");
    let tb_info = client.ok("timeMachineTreasureBox.getInfo", vargs![]);
    let box1_lv = val_dense(&tb_info)
        .and_then(|a| a.first())
        .and_then(|b| b.get_field("level"))
        .and_then(Value::as_i64);
    assert_eq!(box1_lv, Some(2));

    drop(client);
    server.shutdown();

    // 7. Cold WAL restart parity for M3 Iter3 engines
    let server2 = RunningServer::start(cfg).expect("cold restart iter3 server");
    let ticket2 = strict_auth_account(server2.http_addr, "m3_iter3_acc", "TamQuoc@2026");
    let mut client2 = StrictWireClient::connect(server2.tcp_addr);
    client2.ok("user.login", vargs![ticket2.login_map()]);
    client2.ok_str("user.userLogin", vargs![uid as i32], "ok");
    let cold_hb = client2.call_rpc("tmHeroBook.getInfo", vargs![], false);
    assert!(cold_hb.ret.get_field("1").is_none());
    assert_eq!(cold_hb.ret.i64("101"), Some(2));
    client2.ok_str("tmProgress.receiveReward", vargs![301], "received");
    let cold_tb = client2.call_rpc("timeMachineTreasureBox.getInfo", vargs![], false);
    assert_eq!(
        val_dense(&cold_tb.ret)
            .and_then(|a| a.first())
            .and_then(|b| b.get_field("level"))
            .and_then(Value::as_i64),
        Some(2)
    );
    assert_eq!(
        client2
            .call_rpc("timeMachineDotaTop.getInfo", vargs![], false)
            .ret
            .i64("isRecDay"),
        Some(1)
    );
    assert_eq!(
        client2
            .call_rpc("timeMachineArena.getInfo", vargs![], false)
            .ret
            .i64("atkNum"),
        Some(1)
    );
    drop(client2);
    server2.shutdown();
}

#[test]
fn strict_m3_iter4_tm_and_main_fixes_e2e() {
    let (_tmp, cfg, server) = boot_strict("m3_iter4_fixes_strict_all");
    let ticket = strict_auth_account(server.http_addr, "m3_iter4_acc", "TamQuoc@2026");
    let pid = ticket.pid.clone();
    let mut client = StrictWireClient::connect(server.tcp_addr);

    client.ok_all(&[
        ("user.login", vargs![ticket.login_map()]),
        ("user.createUser", vargs![1, "Iter4TM"]),
    ]);
    let uid = client
        .call_rpc("user.getUserBeforLogin", vargs![], false)
        .ret
        .i64("uid")
        .unwrap();
    client.ok_str("user.userLogin", vargs![uid as i32], "ok");

    for cmd in ["/level 90", "/gold 100000", "/copper 500000"] {
        client.ok("chat.sendWorld", vargs![1, cmd]);
    }
    for _ in 0..2 {
        client.ok("user.buyExecution", vargs![20]);
    }

    // 1. copy.sweep limit honors copy.db:strongh.default_limit (`100101 -> 99`)
    client.ok_all(&[
        ("copy.getCopy", vargs![1001]),
        ("copy.attack", vargs![1001, 100101]),
        ("copy.pass", vargs![1001, 100101, Value::empty_array()]),
        ("copy.sweep", vargs![1001, 100101, 98]),
    ]);
    client.err(
        "copy.sweep",
        vargs![1001, 100101, 1],
        "attack_limit_reached",
    );

    // 2. transferSex.* (500 gold in Main) & tmTransferSex.* (free in TM)
    let ts0 = client.ok("transferSex.getInfo", vargs![]);
    assert_eq!(ts0.i64("count"), Some(0));

    let gold_before = client
        .call_rpc("user.getUser", vargs![], false)
        .ret
        .i64("gold_num")
        .unwrap();
    let tr1 = client.ok("transferSex.transSex", vargs![]);
    assert_eq!(tr1, Value::Bool(true));
    let user_after_tr1 = client.call_rpc("user.getUser", vargs![], false).ret;
    assert_eq!(user_after_tr1.i64("gold_num"), Some(gold_before - 500));
    assert_eq!(user_after_tr1.i64("utid"), Some(2));

    let tm_ts1 = client.ok("tmTransferSex.getInfo", vargs![]);
    assert_eq!(tm_ts1.i64("count"), Some(1));
    assert!(tm_ts1.i64("buy_time").unwrap_or(0) > 0);

    let tr2 = client.ok("tmTransferSex.transSex", vargs![]);
    assert_eq!(tr2, Value::Bool(true));
    let user_after_tr2 = client.call_rpc("user.getUser", vargs![], false).ret;
    assert_eq!(
        user_after_tr2.i64("gold_num"),
        Some(gold_before - 500),
        "tmTransferSex.transSex must be free in TM"
    );
    assert_eq!(user_after_tr2.i64("utid"), Some(1));
    let tr3 = client.call_rpc("tmTransferSex.transSex", vargs![], false);
    assert_ne!(tr3.err, "ok", "3rd transferSex must be rejected (max 2)");

    // 3. Formation DTOs (`position` 1-based `"1".."6"`, no `0`, full HeroFormationInfo fields)
    for method in [
        "timeMachineArena.getFormation",
        "timeMachineDotaTop.getFormation",
        "tmTop.getFormation",
        "top.getFullPlatFormation",
        "top.getWorldFormation",
    ] {
        let resp = client.ok(method, vargs![2900161, pid.clone(), uid as i32]);
        let Some(Value::Object(pos)) = resp.get_field("position") else {
            panic!("{method} missing position map");
        };
        assert!(pos.get("0").is_none(), "{method} must not emit slot 0");
        assert!(
            pos.get("1").and_then(Value::as_i64).unwrap_or(0) > 0,
            "{method} must have slot 1"
        );
        for k in ["1", "2", "3", "4", "5", "6"] {
            if let Some(val) = pos.get(k) {
                assert_ne!(val.as_i64(), Some(0), "{method} slot {k} must omit 0");
            }
        }
        assert!(
            resp.get_field("soulStone").is_some(),
            "{method} missing soulStone"
        );
        assert!(
            resp.get_field("soulJade").is_some(),
            "{method} missing soulJade"
        );
        assert!(
            resp.get_field("topanimal").is_some(),
            "{method} missing topanimal"
        );
    }

    // 4. tmTop.* & top.* rank endpoints with numeric server_id
    for (method, extra_key) in [
        ("tmTop.getWorldFightForceRank", "fight_force"),
        ("tmTop.getWorldCopyStarRank", "star_normal"),
        ("tmTop.getWorldDotaLayerRank", "normal_layer"),
        ("tmTop.getTMCrossGuildFightForceRank", "guild_fight_force"),
    ] {
        let r = client.ok(method, vargs![0, 50]);
        let self_entry = r
            .get_field("self")
            .unwrap_or_else(|| panic!("{method} missing self"));
        assert!(
            self_entry.i64("server_id").is_some(),
            "{method} self.server_id must be numeric"
        );
        assert!(
            self_entry.get_field(extra_key).is_some(),
            "{method} self missing {extra_key}"
        );
        let rank_val = r
            .get_field("rank")
            .unwrap_or_else(|| panic!("{method} missing rank"));
        let rows: Vec<&Value> = match rank_val {
            Value::Array { dense, assoc } => {
                dense.iter().chain(assoc.iter().map(|(_, v)| v)).collect()
            }
            Value::Object(obj) => obj.iter().map(|(_, v)| v).collect(),
            other => panic!("{method} unexpected rank value: {other:?}"),
        };
        assert!(!rows.is_empty(), "{method} rank must be non-empty");
        for row in rows {
            assert!(
                row.i64("server_id").is_some(),
                "{method} rank row server_id must be numeric"
            );
        }
    }

    let pres = client.ok("tmTop.getCrossGuildPresidentInfo", vargs![]);
    assert!(pres.i64("server_id").is_some());
    assert!(pres.get_field("fight_force_max").is_some());

    let uinfo = client.ok("top.getUserInfo", vargs![2900161, pid.clone(), uid as i32]);
    assert!(uinfo.i64("server_id").is_some());

    // 5. tmCrossGuildWar.* SuperMap dual-socket flow
    let host = client.ok("tmCrossGuildWar.getHostInfo", vargs![]);
    assert!(host.str_f("ip").is_some());
    assert!(host.i64("port").is_some());

    let mut sm_client = StrictWireClient::connect(server.tcp_addr);
    sm_client.ok(
        "tmCrossGuildWar.login",
        vargs!["game2900161", pid.clone(), uid as i32],
    );

    let sm_enter = sm_client.call_rpc("tmCrossGuildWar.userEnter", vargs![], true);
    assert_eq!(sm_enter.err, "ok");
    let pushes = sm_client.drain_pushes();
    assert!(
        pushes
            .iter()
            .any(|p| p.callback_name.as_deref() == Some("tmGuildWar.PushUserMapAllData")),
        "expected tmGuildWar.PushUserMapAllData push on tmCrossGuildWar.userEnter, got: {:?}",
        pushes.iter().map(|p| &p.callback_name).collect::<Vec<_>>()
    );

    sm_client.ok_all(&[
        ("tmCrossGuildWar.justPlay", vargs![]),
        ("tmCrossGuildWar.preMarch", vargs![100601]),
        ("tmCrossGuildWar.march", vargs![100601]),
        ("tmCrossGuildWar.marchSpeedUp", vargs![]),
        ("tmCrossGuildWar.challenge", vargs![uid as i32]),
        ("tmCrossGuildWar.reborn", vargs![]),
        ("tmCrossGuildWar.revive", vargs![]),
        ("tmCrossGuildWar.getGuildRankList", vargs![]),
        ("tmCrossGuildWar.getPersonalRankList", vargs![]),
    ]);
    let b_logs = sm_client.ok("tmCrossGuildWar.getGuildBattleLog", vargs![]);
    assert!(!b_logs
        .get_field("ret")
        .and_then(|r| r.get_field("UserBattleLogList"))
        .and_then(val_dense)
        .unwrap_or(&[])
        .is_empty());
    sm_client.ok_all(&[
        ("tmCrossGuildWar.getProceedInfo", vargs![]),
        ("tmCrossGuildWar.receivePorceed", vargs![]),
        ("tmCrossGuildWar.getPromoted", vargs![]),
        ("tmCrossGuildWar.getJointMemberList", vargs![]),
        ("tmCrossGuildWar.register", vargs![]),
        ("tmCrossGuildWar.receiveGuildGift", vargs![1]),
        ("tmCrossGuildWar.tryBuyGuildGift", vargs![1]),
        ("tmCrossGuildWar.userLeave", vargs![]),
    ]);
    drop(sm_client);
    drop(client);
    server.shutdown();

    // 6. Cold WAL restart verifies transferSex & SuperMap state persistence
    let server2 = RunningServer::start(cfg).expect("cold restart iter4 server");
    let ticket2 = strict_auth_account(server2.http_addr, "m3_iter4_acc", "TamQuoc@2026");
    let mut client2 = StrictWireClient::connect(server2.tcp_addr);
    client2.ok("user.login", vargs![ticket2.login_map()]);
    client2.ok_str("user.userLogin", vargs![uid as i32], "ok");
    let ts_cold = client2.call_rpc("transferSex.getInfo", vargs![], false);
    assert_eq!(ts_cold.ret.i64("count"), Some(2));
    assert!(ts_cold.ret.i64("buy_time").unwrap_or(0) > 0);
    let cold_logs = client2.ok("tmCrossGuildWar.getGuildBattleLog", vargs![]);
    assert!(!cold_logs
        .get_field("ret")
        .and_then(|r| r.get_field("UserBattleLogList"))
        .and_then(val_dense)
        .unwrap_or(&[])
        .is_empty());

    drop(client2);
    server2.shutdown();
}

#[test]
fn e2e_m3_iter5_cross_guild_and_copy_isolation() {
    let (_tmp, cfg, server) = boot_strict("m3_iter5_cross_guild_copy");

    let ticket = strict_auth_account(server.http_addr, "m3_iter5_acc", "TamQuoc@2026");
    let pid = ticket.pid.clone();
    let mut client = StrictWireClient::connect(server.tcp_addr);
    client.ok_all(&[
        ("user.login", vargs![ticket.login_map()]),
        ("user.createUser", vargs![1, "Iter5Hero"]),
    ]);
    let uid = client
        .call_rpc("user.getUserBeforLogin", vargs![], false)
        .ret
        .i64("uid")
        .unwrap();
    client.ok_str("user.userLogin", vargs![uid as i32], "ok");

    for cmd in ["/level 120", "/gold 100000", "/copper 600000000"] {
        client.ok("chat.sendWorld", vargs![1, cmd]);
    }
    for _ in 0..10 {
        client.ok("user.buyExecution", vargs![20]);
    }

    // 1. CopyCampaignEngine Main-vs-TM bleed isolation:
    // Clear & sweep Main `copy` 100101 99/99 -> TM `timeMachineCopy` MUST remain 0/99 & `tmTop` 0 stars!
    client.ok_all(&[
        ("copy.attack", vargs![1001, 100101]),
        ("copy.pass", vargs![1001, 100101, Value::empty_array()]),
        ("copy.sweep", vargs![1001, 100101, 98]),
    ]);
    client.err(
        "copy.sweep",
        vargs![1001, 100101, 1],
        "attack_limit_reached",
    );

    let tm_chap = client.ok("timeMachineCopy.getCopy", vargs![1001]);
    assert_eq!(tm_chap.i64("score"), Some(0));
    let tm_rank_before = client.ok("tmTop.getWorldCopyStarRank", vargs![0, 10]);
    assert_eq!(
        tm_rank_before
            .get_field("self")
            .and_then(|s| s.get_field("star_normal"))
            .and_then(Value::as_i64),
        Some(0)
    );

    // Attack & pass TM `timeMachineCopy` 100101 -> succeeds independently!
    client.ok_all(&[
        ("timeMachineCopy.attack", vargs![1001, 100101]),
        (
            "timeMachineCopy.pass",
            vargs![1001, 100101, Value::empty_array()],
        ),
    ]);
    let tm_rank_after = client.call_rpc("tmTop.getWorldCopyStarRank", vargs![0, 10], false);
    assert_eq!(
        tm_rank_after
            .ret
            .get_field("self")
            .and_then(|s| s.get_field("star_normal"))
            .and_then(Value::as_i64),
        Some(3)
    );

    // 2. [tm]CrossGuild.* + LegionCrossServerScene entry RPCs under --strict-all:
    let glist = client.ok("tmCrossGuild.getGuildList", vargs![0, 10]);
    assert!(glist.i64("count").unwrap_or(0) >= 1);

    let search = client.ok("tmCrossGuild.getGuildListByName", vargs![0, 10, "VôSong"]);
    assert_eq!(search.i64("count"), Some(1));

    let apply = client.ok("tmCrossGuild.applyGuild", vargs![10001]);
    assert_eq!(apply.as_str(), Some("ok"));
    client.ok("tmCrossGuild.cancelApply", vargs![10001]);

    // Not in guild yet -> getGuildInfo returns "not_In_Guild"
    client.ok_str("tmCrossGuild.getGuildInfo", vargs![], "not_In_Guild");

    // Create cross-server guild
    let created = client.ok_env("tmCrossGuild.createGuild", vargs!["LongHổ"]);
    assert_eq!(created.ret.str_f("ret"), Some("ok"));
    let created_gid = created
        .ret
        .get_field("info")
        .and_then(|i| i.get_field("guild_id"))
        .and_then(Value::as_i64)
        .unwrap_or(0);
    assert!(created_gid >= 10_002);

    // Essential scene-entry RPCs (`LegionCrossServerProxy:essentialData`)
    let ginfo = client.ok("tmCrossGuild.getGuildInfo", vargs![]);
    assert_eq!(ginfo.str_f("guild_name"), Some("LongHổ"));
    let minfo = client.ok("tmCrossGuild.getMemberInfo", vargs![2900161, pid.clone()]);
    assert_eq!(minfo.i64("guild_id"), Some(created_gid));
    client.ok("tmCrossGuild.getGuildApplyList", vargs![0, 10]);
    let rename_act = client.ok("tmCrossGuildNameActivity.getInfo", vargs![]);
    assert!(rename_act.get_field("createTime").is_some());
    client.ok("tmCrossGuildTech.getInfo", vargs![]);
    let cgcb = client.ok("tmCGCBBoss.getBaseInfo", vargs![]);
    assert_eq!(cgcb.as_str(), Some("close"));

    // Scene/Member/Setting actions
    client.ok_all(&[
        ("tmCrossGuild.getMemberList", vargs![0, 25]),
        ("tmCrossGuild.getDynamicList", vargs![]),
    ]);
    client.ok_str("tmCrossGuild.sign", vargs![], "ok");
    client.ok_str("tmCrossGuild.modifyPost", vargs!["Chào mừng"], "ok");
    client.ok_str("tmCrossGuild.modifySlogan", vargs!["Chiến thắng"], "ok");
    client.ok_str("tmCrossGuild.modifyQQ", vargs!["888999"], "ok");
    client.ok_str("tmCrossGuild.modifyIcon", vargs![3], "ok");
    client.ok_str("tmCrossGuild.contribute", vargs![1], "ok");

    // tmTop & tmCrossGuildWar pick up created cross_guild_id & guild_name
    let tm_cg_rank = client.ok("tmTop.getTMCrossGuildFightForceRank", vargs![0, 20]);
    assert_eq!(
        tm_cg_rank
            .get_field("self")
            .and_then(|s| s.get_field("cross_guild_id"))
            .and_then(Value::as_i64),
        Some(created_gid)
    );
    assert_eq!(
        tm_cg_rank
            .get_field("self")
            .and_then(|s| s.get_field("guild_name"))
            .and_then(Value::as_str),
        Some("LongHổ")
    );

    drop(client);
    server.shutdown();

    // 3. Cold WAL restart verifies both isolated TM copy progress and CrossGuild state
    let server2 = RunningServer::start(cfg).expect("cold restart iter5 server");
    let ticket2 = strict_auth_account(server2.http_addr, "m3_iter5_acc", "TamQuoc@2026");
    let mut client2 = StrictWireClient::connect(server2.tcp_addr);
    client2.ok("user.login", vargs![ticket2.login_map()]);
    client2.ok_str("user.userLogin", vargs![uid as i32], "ok");

    let cold_user = client2.call_rpc("user.getUser", vargs![], false).ret;
    assert_eq!(cold_user.i64("cross_guild_id"), Some(created_gid));
    let cold_ginfo = client2.ok("tmCrossGuild.getGuildInfo", vargs![]);
    assert_eq!(cold_ginfo.str_f("guild_name"), Some("LongHổ"));
    assert_eq!(cold_ginfo.str_f("qq"), Some("888999"));
    let cold_tm_rank = client2.call_rpc("tmTop.getWorldCopyStarRank", vargs![0, 10], false);
    assert_eq!(
        cold_tm_rank
            .ret
            .get_field("self")
            .and_then(|s| s.get_field("star_normal"))
            .and_then(Value::as_i64),
        Some(3)
    );
    let cold_main_chap = client2.call_rpc("copy.getCopy", vargs![1001], false);
    assert_eq!(
        cold_main_chap
            .ret
            .get_field("va_copy_info")
            .and_then(|v| v.get_field("100101"))
            .and_then(|s| s.get_field("pass"))
            .and_then(Value::as_i64),
        Some(99)
    );
    let cold_tm_chap = client2.call_rpc("timeMachineCopy.getCopy", vargs![1001], false);
    assert_eq!(
        cold_tm_chap
            .ret
            .get_field("va_copy_info")
            .and_then(|v| v.get_field("100101"))
            .and_then(|s| s.get_field("pass"))
            .and_then(Value::as_i64),
        Some(1)
    );

    // Dismiss guild cleanly
    client2.ok_str("tmCrossGuild.quitGuild", vargs![], "ok");
    client2.ok_str("tmCrossGuild.getGuildInfo", vargs![], "not_In_Guild");

    drop(client2);
    server2.shutdown();
}

#[test]
fn strict_e2e_iter6_ranklist_formation_s162_and_cross_guild_wal() {
    let (_dir, cfg, server) = boot_strict("iter6_all");

    // 1. S162 ("game2900162") server_id parity across tmUser.getUser, tmCrossGuild.getMemberInfo & tmTop.getFormation
    let (mut boss, boss_uid, boss_pid) = strict_login_or_create_on_server(
        server.http_addr,
        server.tcp_addr,
        "iter6_boss_b",
        "game2900162",
        "BossB",
    );
    let boss_user = boss.ok("tmUser.getUser", vargs![]);
    assert_eq!(boss_user.str_f("group_id"), Some("2900162"));
    assert_eq!(boss_user.i64("server_id"), Some(2_900_162));

    // Give copper & create guild on S162
    boss.ok("chat.sendWorld", vargs!["/silver 600000000"]);
    let cr_b = boss.call_rpc("tmCrossGuild.createGuild", vargs!["TestB"], false);
    assert_eq!(cr_b.ret.str_f("ret"), Some("ok"));
    let gid_b = cr_b
        .ret
        .get_field("info")
        .and_then(|i| i.get_field("guild_id"))
        .and_then(Value::as_i64)
        .unwrap();

    let minfo = boss.ok(
        "tmCrossGuild.getMemberInfo",
        vargs![2_900_162, boss_pid.clone()],
    );
    assert_eq!(
        minfo.i64("server_id"),
        Some(2_900_162),
        "tmCrossGuild.getMemberInfo.server_id must match tmUser.getUser.server_id on S162"
    );

    // 2. tmTop.getGuildPresidentInfo nested map `{ [uid] = { ... } }` & NPC guild 10001
    let pres_npc = boss.ok("tmTop.getGuildPresidentInfo", vargs![10_001]);
    let Value::Object(ref npc_outer) = pres_npc else {
        panic!(
            "tmTop.getGuildPresidentInfo must return nested map, got {:?}",
            pres_npc
        );
    };
    let npc_entries: Vec<(&str, &Value)> = npc_outer.iter().collect();
    assert_eq!(npc_entries.len(), 1);
    let npc_leader = npc_entries[0].1;
    assert_eq!(npc_leader.str_f("uname"), Some("Tào Tháo"));
    assert!(npc_leader.get_field("fight_force_max").is_some());
    assert!(npc_leader.get_field("htid").is_some());

    let pres_b = boss.ok("tmTop.getGuildPresidentInfo", vargs![gid_b as i32]);
    let Value::Object(ref b_outer) = pres_b else {
        panic!("tmTop.getGuildPresidentInfo must return nested map");
    };
    let b_leader = b_outer
        .get(&boss_uid.to_string())
        .expect("outer key must be leader uid");
    assert_eq!(b_leader.str_f("uname"), Some("BossB"));
    assert_eq!(b_leader.i64("server_id"), Some(2_900_162));

    // 3. tmTop.getFormation heroAttr PropertyKey names (no numeric "1","4","5","9")
    let form = boss.ok(
        "tmTop.getFormation",
        vargs![2_900_162, boss_pid.clone(), boss_uid as i32],
    );
    let Value::Object(ref all_heros) = form.get_field("allHeros").expect("allHeros") else {
        panic!("allHeros must be Object");
    };
    let hero_entries: Vec<(&str, &Value)> = all_heros.iter().collect();
    assert!(!hero_entries.is_empty());
    for (_, h) in hero_entries {
        let attr = h.get_field("heroAttr").expect("heroAttr");
        assert!(attr.i64("hpBase").is_some());
        assert!(attr.i64("meleeDefBase").is_some());
        assert!(attr.i64("magicDefBase").is_some());
        assert!(attr.i64("generalAtkBase").is_some());
        for legacy in ["1", "4", "5", "9"] {
            assert!(
                attr.get_field(legacy).is_none(),
                "heroAttr must not emit numeric key {legacy}"
            );
        }
    }

    // 4a. Offline dismiss with 2 members across cold WAL restart
    let (mut mem_b, _mem_b_uid, _) = strict_login_or_create_on_server(
        server.http_addr,
        server.tcp_addr,
        "iter6_mem_b",
        "game2900162",
        "MemB",
    );
    mem_b.ok_str("tmCrossGuild.applyGuild", vargs![gid_b as i32], "ok");
    let qid_b = boss
        .call_rpc(
            "tmCrossGuild.getGuildApplyList",
            vec![Value::Int(0), Value::Int(10)],
            false,
        )
        .ret
        .get_field("data")
        .and_then(|d| match d {
            Value::Object(m) => m.iter().next().and_then(|(k, _)| k.parse::<i64>().ok()),
            _ => None,
        })
        .expect("qid_b");
    boss.ok_str("tmCrossGuild.agreeApply", vargs![qid_b as i32], "ok");
    // MemB disconnects BEFORE BossB calls dismiss
    drop(mem_b);
    boss.ok_str("tmCrossGuild.dismiss", vargs![], "ok");
    drop(boss);

    // 4b, 4c, 4d: Create guild with BossM, accept MemM, modify metadata + tech + dynamics, and leave AppP pending
    let (mut boss_m, _boss_m_uid, _) = strict_login_or_create_on_server(
        server.http_addr,
        server.tcp_addr,
        "iter6_boss_m",
        "game2900161",
        "BossM",
    );
    boss_m.ok("chat.sendWorld", vargs!["/silver 600000000"]);
    let cr_m = boss_m.call_rpc("tmCrossGuild.createGuild", vargs!["OrigM"], false);
    let gid_m = cr_m
        .ret
        .get_field("info")
        .and_then(|i| i.get_field("guild_id"))
        .and_then(Value::as_i64)
        .unwrap();

    let (mut mem_m, _mem_m_uid, mem_m_pid) = strict_login_or_create_on_server(
        server.http_addr,
        server.tcp_addr,
        "iter6_mem_m",
        "game2900161",
        "MemM",
    );
    mem_m.ok_str("tmCrossGuild.applyGuild", vargs![gid_m as i32], "ok");
    let qid_m = boss_m
        .call_rpc(
            "tmCrossGuild.getGuildApplyList",
            vec![Value::Int(0), Value::Int(10)],
            false,
        )
        .ret
        .get_field("data")
        .and_then(|d| match d {
            Value::Object(m) => m.iter().next().and_then(|(k, _)| k.parse::<i64>().ok()),
            _ => None,
        })
        .expect("qid_m");
    boss_m.ok_str("tmCrossGuild.agreeApply", vargs![qid_m as i32], "ok");
    drop(mem_m);

    boss_m.ok_str("tmCrossGuild.modifyPost", vargs!["PostM"], "ok");
    boss_m.ok_str("tmCrossGuild.modifySlogan", vargs!["SlogM"], "ok");
    boss_m.ok_str("tmCrossGuild.modifyIcon", vargs![4], "ok");
    boss_m.ok_str("tmCrossGuild.modifyQQ", vargs!["998877"], "ok");
    boss_m.ok_str(
        "tmCrossGuild.modifyPassWd",
        vargs!["000000", "123456"],
        "ok",
    );
    boss_m.ok_str("tmCrossGuild.modifyName", vargs!["NewM", "123456"], "ok");
    boss_m.ok_str(
        "tmCrossGuild.setMemberType",
        vargs![2_900_161, mem_m_pid.clone(), 2],
        "ok",
    );
    boss_m.ok_str(
        "tmCrossGuild.transPresident",
        vargs![2_900_161, mem_m_pid.clone()],
        "ok",
    );
    boss_m.ok_str("tmCrossGuild.sign", vargs![], "ok");
    assert_eq!(
        boss_m
            .call_rpc("tmCrossGuildTech.levelUp", vargs![1], false)
            .ret
            .i64("level"),
        Some(1)
    );
    assert_eq!(
        boss_m
            .call_rpc("tmCrossGuildTech.levelUp", vargs![1], false)
            .ret
            .i64("level"),
        Some(2)
    );

    // Pending applicant AppP
    let (mut app_p, _, _) = strict_login_or_create_on_server(
        server.http_addr,
        server.tcp_addr,
        "iter6_app_p",
        "game2900161",
        "AppP",
    );
    app_p.ok_str("tmCrossGuild.applyGuild", vargs![gid_m as i32], "ok");
    drop(app_p);
    drop(boss_m);
    server.shutdown();

    // Cold WAL restart on the SAME data_dir!
    let server2 = RunningServer::start(cfg).expect("cold restart iter6 server");

    // Verify 4a: MemB is NOT in dismissed TestB guild
    let (mut mem_b2, _, _) = strict_login_or_create_on_server(
        server2.http_addr,
        server2.tcp_addr,
        "iter6_mem_b",
        "game2900162",
        "MemB",
    );
    let mem_b_user = mem_b2.call_rpc("tmUser.getUser", vargs![], false);
    assert_eq!(
        mem_b_user.ret.i64("cross_guild_id"),
        Some(0),
        "offline dismiss must clear cross_guild_id on cold WAL restart"
    );
    assert_eq!(mem_b_user.ret.i64("server_id"), Some(2_900_162));
    mem_b2.ok_str("tmCrossGuild.getGuildInfo", vargs![], "not_In_Guild");
    mem_b2.ok_str("tmCrossGuild.applyGuild", vargs![10_001], "joincd");
    drop(mem_b2);

    // Verify 4b & 4c & 4d: MemM (new president), dynamics, tech_levels, and pending AppP
    let (mut mem_m2, _, _) = strict_login_or_create_on_server(
        server2.http_addr,
        server2.tcp_addr,
        "iter6_mem_m",
        "game2900161",
        "MemM",
    );
    let ginfo_m = mem_m2.call_rpc("tmCrossGuild.getGuildInfo", vargs![], false);
    assert_eq!(ginfo_m.ret.str_f("guild_name"), Some("NewM"));
    assert_eq!(ginfo_m.ret.str_f("post"), Some("PostM"));
    assert_eq!(ginfo_m.ret.str_f("slogan"), Some("SlogM"));
    assert_eq!(ginfo_m.ret.i64("guild_icon"), Some(4));
    assert_eq!(ginfo_m.ret.str_f("qq"), Some("998877"));
    assert_eq!(ginfo_m.ret.str_f("leader_name"), Some("MemM"));
    assert_eq!(ginfo_m.ret.i64("member_num"), Some(2));

    let dyns = mem_m2.call_rpc("tmCrossGuild.getDynamicList", vargs![], false);
    let Value::Array { dense, .. } = dyns.ret else {
        panic!("getDynamicList must return array");
    };
    assert!(
        dense.len() >= 5,
        "dynamics must survive cold WAL restart, got {}",
        dense.len()
    );

    let tech = mem_m2.call_rpc("tmCrossGuildTech.getInfo", vargs![], false);
    assert_eq!(
        tech.ret
            .get_field("1")
            .and_then(|t| t.get_field("level"))
            .and_then(Value::as_i64),
        Some(2),
        "tech_levels must survive cold WAL restart"
    );

    let applies = mem_m2.call_rpc("tmCrossGuild.getGuildApplyList", vargs![0, 10], false);
    assert_eq!(
        applies.ret.i64("count"),
        Some(1),
        "pending guild.applies must survive cold WAL restart"
    );
    let pending_qid = applies
        .ret
        .get_field("data")
        .and_then(|d| match d {
            Value::Object(m) => m.iter().next().and_then(|(k, _)| k.parse::<i64>().ok()),
            _ => None,
        })
        .expect("pending qid");

    // Verify AppP sees isApplied=true, and leader MemM can accept AppP after restart
    let (mut app_p2, _, _) = strict_login_or_create_on_server(
        server2.http_addr,
        server2.tcp_addr,
        "iter6_app_p",
        "game2900161",
        "AppP",
    );
    let glist_p = app_p2.call_rpc("tmCrossGuild.getGuildList", vargs![0, 10], false);
    let Value::Array { dense: g_rows, .. } = glist_p.ret.get_field("data").expect("data") else {
        panic!("guild list data array");
    };
    let applied_row = g_rows
        .iter()
        .find(|r| r.i64("guild_id") == Some(gid_m))
        .expect("NewM present");
    assert_eq!(applied_row.get_field("isApplied"), Some(&Value::Bool(true)));

    mem_m2.ok_str("tmCrossGuild.agreeApply", vargs![pending_qid as i32], "ok");
    let ginfo_m2 = mem_m2.call_rpc("tmCrossGuild.getGuildInfo", vargs![], false);
    assert_eq!(ginfo_m2.ret.i64("member_num"), Some(3));

    drop(app_p2);
    drop(mem_m2);
    server2.shutdown();
}

#[test]
fn strict_e2e_iter9_tm_reconnect_mixed_pure_and_ping_liveness() {
    let (_dir, _cfg, server) = boot_strict("iter9_tm_reconnect");

    // 0. Unauthenticated pre-auth guards for tmUser.* Stage A & Stage B methods
    {
        let mut unauth = StrictWireClient::connect(server.tcp_addr);
        unauth.err_all(&[
            ("tmUser.getUserBeforLogin", vargs![], "not_authenticated"),
            ("tmUser.userLogin", vargs![1], "not_authenticated"),
            ("tmUser.getUser", vargs![], "user_not_logged_in"),
            ("tmUser.enter", vargs![], "user_not_logged_in"),
        ]);
    }

    // 1. Socket A: create character, enter TM mode via `tmUser.enter`, then disconnect
    let (mut client_a, uid, pid) = strict_login_or_create_on_server(
        server.http_addr,
        server.tcp_addr,
        "iter9_tm_reconn_user",
        "game2900161",
        "TmReconnHero",
    );
    let tm_enter_0 = client_a.ok("tmUser.enter", vargs![]);
    assert_eq!(tm_enter_0.str_f("ret"), Some("no_user"));
    client_a.ok("tmUser.createUser", vargs![1, 102]);
    let tm_enter_a = client_a.ok("tmUser.enter", vargs![]);
    assert_eq!(tm_enter_a.str_f("ret"), Some("ok"));
    assert_eq!(tm_enter_a.i64("uid"), Some(uid as i64));
    drop(client_a);

    // Keep an online peer observer to verify Socket B re-binds its peer stream on `tmUser.userLogin`
    let (mut peer_obs, _, _) = strict_login_or_create_on_server(
        server.http_addr,
        server.tcp_addr,
        "iter9_tm_reconn_peer",
        "game2900161",
        "TmPeerObs",
    );

    // 2. Socket B: Mixed TM reconnect handshake (`user.login` -> `tmUser.getUserBeforLogin` -> `tmUser.userLogin`)
    let ticket_b = strict_auth_account(server.http_addr, "iter9_tm_reconn_user", "TamQuoc@2026");
    assert_eq!(ticket_b.pid, pid);
    let mut client_b = StrictWireClient::connect(server.tcp_addr);
    let login_b = client_b.ok("user.login", vargs![ticket_b.login_map()]);
    assert_eq!(login_b.as_str(), Some("ok"));

    let ubl_b = client_b.ok("tmUser.getUserBeforLogin", vargs![]);
    assert_eq!(ubl_b.i64("uid"), Some(uid as i64));

    let ulogin_b = client_b.ok("tmUser.userLogin", vargs![uid as i32]);
    assert_eq!(ulogin_b.as_str(), Some("ok"));

    // Verify `world.bind_peer_stream` was triggered for Socket B on `tmUser.userLogin`
    peer_obs.ok("chat.sendWorld", vargs![1, "iter9_peer_bind_ping"]);
    let peer_pushes_b = client_b.drain_pushes();
    assert!(
        peer_pushes_b
            .iter()
            .any(|p| p.callback_name.as_deref() == Some("re.chat.getMsg")),
        "Socket B must receive peer push after tmUser.userLogin binds peer stream, got {:?}",
        peer_pushes_b
            .iter()
            .map(|p| p.callback_name.as_deref())
            .collect::<Vec<_>>()
    );

    // Verify `tmUser.enter` is safe & idempotent immediately after TM reconnect
    for _ in 0..2 {
        let ent = client_b.ok("tmUser.enter", vargs![]);
        assert_eq!(ent.str_f("ret"), Some("ok"));
        assert_eq!(ent.i64("uid"), Some(uid as i64));
    }

    let get_user_b = client_b.ok("tmUser.getUser", vargs![]);
    assert_eq!(get_user_b.i64("uid"), Some(uid as i64));
    client_b.ok_all(&[
        ("timeMachineCopy.getCopy", vargs![1001]),
        ("tmCopyDaily.getInfo", vargs![]),
    ]);

    // Verify TM push behavior (`tmUser.updateUser` delivered AFTER main response)
    let (bc_envs, bc_midx, bc_main) = client_b.call_rpc_with_raw_ordered(
        "tmUser.buyCopper",
        vec![Value::Int(1)],
        None,
        Some("tmUser.updateUser"),
    );
    assert_eq!(bc_main.err, "ok");
    let tm_push_idx = bc_envs
        .iter()
        .position(|e| e.callback_name.as_deref() == Some("tmUser.updateUser"))
        .expect("tmUser.updateUser push after TM reconnect");
    assert!(tm_push_idx > bc_midx);
    assert!(
        !bc_envs
            .iter()
            .any(|e| e.callback_name.as_deref() == Some("user.updateUser")),
        "TM reconnect session must emit tmUser.updateUser, not user.updateUser"
    );
    drop(client_b);
    drop(peer_obs);

    // 3. Socket C: Pure TM reconnect handshake (`tmUser.login` -> `tmUser.getUserBeforLogin` -> `tmUser.userLogin` -> `tmUser.getUser`)
    //    plus `user.ping` & `tmUser.ping` liveness on authenticated TM socket
    let ticket_c = strict_auth_account(server.http_addr, "iter9_tm_reconn_user", "TamQuoc@2026");
    let mut client_c = StrictWireClient::connect(server.tcp_addr);
    let login_c = client_c.ok("tmUser.login", vargs![ticket_c.login_map()]);
    assert_eq!(login_c.as_str(), Some("ok"));

    let ubl_c = client_c.ok("tmUser.getUserBeforLogin", vargs![]);
    assert_eq!(ubl_c.i64("uid"), Some(uid as i64));

    let ulogin_c = client_c.ok("tmUser.userLogin", vargs![uid as i32]);
    assert_eq!(ulogin_c.as_str(), Some("ok"));

    let get_user_c = client_c.ok("tmUser.getUser", vargs![]);
    assert_eq!(get_user_c.i64("uid"), Some(uid as i64));

    // `user.ping` and `tmUser.ping` liveness on authenticated TM socket
    let ping_main = client_c.call_ping("user.ping");
    assert_eq!(ping_main.err, "ping");
    assert!(ping_main.time.is_some());

    let ping_tm = client_c.call_ping("tmUser.ping");
    assert_eq!(ping_tm.err, "ping");
    assert!(ping_tm.time.is_some());

    let after_ping = client_c.ok("tmUser.getUser", vargs![]);
    assert_eq!(after_ping.i64("uid"), Some(uid as i64));
    drop(client_c);

    // 4. Socket D: Main handshake (`user.login` -> `user.getUserBeforLogin` -> `user.userLogin`)
    //    immediately followed by `tmUser.enter` (idempotent TM entry on reconnect socket)
    let ticket_d = strict_auth_account(server.http_addr, "iter9_tm_reconn_user", "TamQuoc@2026");
    let mut client_d = StrictWireClient::connect(server.tcp_addr);
    client_d.ok("user.login", vargs![ticket_d.login_map()]);
    let ubl_d = client_d.ok("user.getUserBeforLogin", vargs![]);
    assert_eq!(ubl_d.i64("uid"), Some(uid as i64));
    client_d.ok_str("user.userLogin", vargs![uid as i32], "ok");
    let enter_d = client_d.ok("tmUser.enter", vargs![]);
    assert_eq!(enter_d.str_f("ret"), Some("ok"));
    assert_eq!(enter_d.i64("uid"), Some(uid as i64));
    client_d.ok_all(&[
        ("timeMachineCopy.getCopy", vargs![1001]),
        ("tmCopyDaily.getInfo", vargs![]),
    ]);
    let (st_envs, st_midx, st_main) = client_d.call_rpc_with_raw_ordered(
        "tmUser.buyStamina",
        vec![Value::Int(1)],
        None,
        Some("tmUser.updateUser"),
    );
    assert_eq!(st_main.err, "ok");
    assert!(
        st_envs
            .iter()
            .position(|e| e.callback_name.as_deref() == Some("tmUser.updateUser"))
            .expect("tmUser.updateUser push")
            > st_midx
    );
    drop(client_d);

    // 5. Socket E: Pure TM Stage A creation & telemetry (`tmUser.getRandomName`, `tmUser.createUser`, `tmUser.stat`, `tmUser.guideEvent`)
    let ticket_e = strict_auth_account(server.http_addr, "iter9_tm_new_char", "TamQuoc@2026");
    let mut client_e = StrictWireClient::connect(server.tcp_addr);
    client_e.ok_all(&[
        ("tmUser.login", vargs![ticket_e.login_map()]),
        ("tmUser.getRandomName", vargs![3, 1]),
    ]);
    client_e.ok_str("tmUser.createUser", vargs![1, "TmFreshHero"], "ok");
    client_e.ok_all(&[
        ("tmUser.stat", vargs!["enter_tm"]),
        ("tmUser.guideEvent", vargs![10]),
    ]);
    let ubl_e = client_e.ok("tmUser.getUserBeforLogin", vargs![]);
    let uid_e = ubl_e.i64("uid").expect("uid_e");
    client_e.ok_str("tmUser.userLogin", vargs![uid_e as i32], "ok");
    let gu_e = client_e.ok("tmUser.getUser", vargs![]);
    assert_eq!(gu_e.i64("uid"), Some(uid_e));
    drop(client_e);

    server.shutdown();
}

#[test]
fn strict_all_security_hardening_all_5_challenger_fixes() {
    let (_dir, _cfg, server) = boot_strict("challenger_5_fixes");

    // Create legitimate victim player (uid ~50001)
    let (mut victim, victim_uid, victim_pid) = strict_login_or_create_on_server(
        server.http_addr,
        server.tcp_addr,
        "sec_victim_user",
        "game2900161",
        "VictimHero",
    );

    // Fix 1: Pre-auth TCP session hijack (`imperialcity.login` & `crossGuildWar.login`)
    {
        // Even while victim is online, a rogue socket without a gateway grant CANNOT hijack by uid OR pid!
        let mut rogue = StrictWireClient::connect(server.tcp_addr);
        rogue.err_all(&[
            (
                "imperialcity.login",
                vargs!["game2900161", victim_uid as i32],
                "not_authenticated",
            ),
            ("user.getUser", vargs![], "user_not_logged_in"),
            (
                "imperialcity.login",
                vargs!["game2900161", victim_pid.clone()],
                "not_authenticated",
            ),
            ("user.getUser", vargs![], "user_not_logged_in"),
            (
                "crossGuildWar.login",
                vargs!["game2900161", victim_uid as i32],
                "not_authenticated",
            ),
            ("user.getUser", vargs![], "user_not_logged_in"),
        ]);
    }

    // Legitimate secondary socket flow (getImperialCityHost -> secondary imperialcity.login) works,
    // is single-use, and forbids non-secondary account RPCs like user.getUser!
    victim.ok("imperialcity.getImperialCityHost", vargs![]);
    let mut rc_sock = StrictWireClient::connect(server.tcp_addr);
    rc_sock.ok_all(&[
        (
            "imperialcity.login",
            vargs!["game2900161", victim_pid.clone()],
        ),
        ("imperialcity.enter", vargs![100, 100]),
    ]);
    rc_sock.err("user.getUser", vargs![], "secondary_channel_forbidden");
    // Single-use grant: second rogue socket trying to reuse without another getImperialCityHost fails!
    let mut rogue2 = StrictWireClient::connect(server.tcp_addr);
    rogue2.err(
        "imperialcity.login",
        vargs!["game2900161", victim_pid.clone()],
        "not_authenticated",
    );
    drop(rc_sock);

    // Fix 2: Ticket single-use replay & qid/serverID/uuid binding
    let t2 = strict_auth_account(server.http_addr, "sec_ticket_user", "TamQuoc@2026");
    let mut tamper_sock = StrictWireClient::connect(server.tcp_addr);
    tamper_sock.err_all(&[
        ("user.login", vargs![tmap! { "AMF" => 3, "pid" => t2.pid.clone(), "qid" => "999999999", "hash" => t2.hash.clone(), "serverID" => t2.server_id.clone(), "uuid" => t2.uuid.clone() }], "invalid_login_hash"),
        ("user.login", vargs![tmap! { "AMF" => 3, "pid" => t2.pid.clone(), "qid" => t2.qid.clone(), "hash" => t2.hash.clone(), "serverID" => t2.server_id.clone(), "uuid" => "tampered_uuid" }], "invalid_login_hash"),
        ("user.login", vargs![tmap! { "AMF" => 3, "pid" => t2.pid.clone(), "qid" => t2.qid.clone(), "hash" => t2.hash.clone(), "serverID" => "game2900162", "uuid" => t2.uuid.clone() }], "invalid_login_hash"),
    ]);
    // Exact valid ticket succeeds once
    tamper_sock.ok("user.login", vargs![t2.login_map()]);
    // Replay on a second socket MUST fail!
    let mut replay_sock = StrictWireClient::connect(server.tcp_addr);
    replay_sock.err("user.login", vargs![t2.login_map()], "invalid_login_hash");
    // ReconnectProxy flow: re-fetching a fresh `/phone/gethash` ticket succeeds!
    let t2_fresh = strict_auth_account(server.http_addr, "sec_ticket_user", "TamQuoc@2026");
    assert_ne!(t2_fresh.hash, t2.hash);
    replay_sock.ok("user.login", vargs![t2_fresh.login_map()]);

    // Fix 3: TCP `req.token` enforced on authenticated RPCs
    let saved_victim_tok = victim.token.clone();
    victim.token = "forged_token_999".to_string();
    victim.err("user.getUser", vargs![], "invalid_session_token");
    victim.token = "0".to_string();
    victim.err("shop.getInfo", vargs![1], "invalid_session_token");
    // Stage A post-user.login RPCs also enforce token
    let saved_tamper_tok = tamper_sock.token.clone();
    tamper_sock.token = "forged_stage_a_tok".to_string();
    tamper_sock.err("user.getUserBeforLogin", vargs![], "invalid_session_token");
    tamper_sock.token = saved_tamper_tok;
    tamper_sock.ok("user.getUserBeforLogin", vargs![]);
    victim.token = saved_victim_tok;

    // Fix 5: Negative / zero quantity rejection in `bag.sellItems`, `hero.heroLevelUp`, `shop.buy`
    let bag_before = victim.call_rpc("bag.bagInfo", vargs![], false).ret;
    let (gid_16012, _) = find_bag_entry_by_tid(&bag_before, "item", 16_012).unwrap();
    let user_before = victim.call_rpc("user.getUser", vargs![], false).ret;
    let copper_before = user_before.i64("silver_num").unwrap();
    let gold_before = user_before.i64("gold_num").unwrap();

    for bad_qty in [-5i32, 0] {
        victim.err(
            "bag.sellItems",
            vargs![tdense![tdense![gid_16012, 0, bad_qty]]],
            "invalid_sell_quantity",
        );
    }
    let bag_after = victim.call_rpc("bag.bagInfo", vargs![], false).ret;
    assert!(
        find_bag_entry_by_tid(&bag_after, "item", 16_012).is_some(),
        "item stack must NOT be deleted when negative/zero quantity is rejected"
    );

    let heroes_before = victim.call_rpc("hero.getAllHeroes", vargs![], false).ret;
    let lv_before = heroes_before
        .get_field("10000002")
        .and_then(|h| h.get_field("level"))
        .and_then(Value::as_i64)
        .unwrap();
    for bad_lv in [-5i32, 0] {
        victim.err(
            "hero.heroLevelUp",
            vargs![10_000_002, bad_lv],
            "invalid_level_count",
        );
    }
    let heroes_after = victim.call_rpc("hero.getAllHeroes", vargs![], false).ret;
    let lv_after = heroes_after
        .get_field("10000002")
        .and_then(|h| h.get_field("level"))
        .and_then(Value::as_i64)
        .unwrap();
    assert_eq!(lv_after, lv_before, "hero level must remain unchanged");

    let shop_info = victim.call_rpc("shop.getInfo", vargs![1], false).ret;
    let gk = shop_info.str_f("goods_key").unwrap().to_string();
    for bad_buy in [-5i32, 0] {
        victim.err(
            "shop.buy",
            vargs![1, gk.clone(), 1, 101, bad_buy],
            "invalid_buy_num",
        );
    }
    let user_after = victim.call_rpc("user.getUser", vargs![], false).ret;
    assert_eq!(user_after.i64("silver_num"), Some(copper_before));
    assert_eq!(user_after.i64("gold_num"), Some(gold_before));

    drop(victim);
    drop(tamper_sock);
    drop(replay_sock);
    server.shutdown();
}

#[test]
fn strict_all_security_hardening_user_login_ownership_and_adjacent_quantities() {
    let (_dir, _cfg, server) = boot_strict("challenger2_fixes");

    // Defect 1: Cross-account UID hijack & secondary-channel user.userLogin
    let (mut victim_a, uid_a, pid_a) = strict_login_or_create_on_server(
        server.http_addr,
        server.tcp_addr,
        "c2_victim_a",
        "game2900161",
        "C2VictimA",
    );
    let (mut attacker_b, uid_b, pid_b) = strict_login_or_create_on_server(
        server.http_addr,
        server.tcp_addr,
        "c2_attacker_b",
        "game2900161",
        "C2AttackerB",
    );
    assert_ne!(uid_a, uid_b);
    assert_ne!(pid_a, pid_b);

    // 1a. Primary socket cross-account UID hijack attempts
    attacker_b.err_all(&[
        ("user.userLogin", vargs![uid_a as i32], "forbidden_uid"),
        ("user.userLogin", vargs![999_999], "forbidden_uid"),
        ("user.userLogin", vargs![-5], "forbidden_uid"),
        ("user.userLogin", vargs!["abc"], "forbidden_uid"),
    ]);
    // Attacker session MUST remain bound to uid_b
    assert_eq!(
        attacker_b
            .call_rpc("user.getUser", vargs![], false)
            .ret
            .i64("uid"),
        Some(uid_b as i64)
    );

    // 1b. Pre-userLogin primary socket cannot hijack victim UID either
    let ticket_b2 = strict_auth_account(server.http_addr, "c2_attacker_b", "TamQuoc@2026");
    let mut b2_sock = StrictWireClient::connect(server.tcp_addr);
    b2_sock.ok("user.login", vargs![ticket_b2.login_map()]);
    b2_sock.err_all(&[
        ("user.userLogin", vargs![uid_a as i32], "forbidden_uid"),
        ("user.getUser", vargs![], "user_not_logged_in"),
    ]);
    // Own account omitted / 0 UID resolution still works cleanly
    b2_sock.ok("user.userLogin", vargs![0]);
    assert_eq!(
        b2_sock
            .call_rpc("user.getUser", vargs![], false)
            .ret
            .i64("uid"),
        Some(uid_b as i64)
    );
    drop(b2_sock);

    // 1c. Cross-group ticket (same account pid_a on game2900162) cannot userLogin into uid_a (game2900161)
    let ticket_a_s162 =
        strict_auth_account_for_group(server.http_addr, "c2_victim_a", "TamQuoc@2026", "2900162");
    let mut a_s162_sock = StrictWireClient::connect(server.tcp_addr);
    a_s162_sock.ok("user.login", vargs![ticket_a_s162.login_map()]);
    a_s162_sock.err("user.userLogin", vargs![uid_a as i32], "forbidden_uid");
    drop(a_s162_sock);

    // 1d. Secondary channel sockets (imperialcity.login & crossGuildWar.login) MUST reject Stage A RPCs
    attacker_b.ok("imperialcity.getImperialCityHost", vargs![]);
    let mut sec_ic = StrictWireClient::connect(server.tcp_addr);
    sec_ic.ok("imperialcity.login", vargs!["game2900161", pid_b.clone()]);
    sec_ic.err_all(&[
        (
            "user.userLogin",
            vargs![uid_a as i32],
            "secondary_channel_forbidden",
        ),
        (
            "user.userLogin",
            vargs![uid_b as i32],
            "secondary_channel_forbidden",
        ),
        (
            "user.getUserBeforLogin",
            vargs![],
            "secondary_channel_forbidden",
        ),
        (
            "user.createUser",
            vargs![1, "SecHack"],
            "secondary_channel_forbidden",
        ),
        ("user.getUser", vargs![], "secondary_channel_forbidden"),
    ]);
    sec_ic.ok("imperialcity.enter", vargs![100, 100]);
    drop(sec_ic);

    attacker_b.ok("crossGuildWar.getHostInfo", vargs![]);
    let mut sec_cgw = StrictWireClient::connect(server.tcp_addr);
    sec_cgw.ok("crossGuildWar.login", vargs!["game2900161", pid_b.clone()]);
    sec_cgw.err(
        "user.userLogin",
        vargs![uid_a as i32],
        "secondary_channel_forbidden",
    );
    drop(sec_cgw);

    // Defect 2: Adjacent quantity coercion & u32 integer truncation
    victim_a.gms(&[
        "/gold 50000",
        "/silver 100000",
        "/item 22102 10",
        "/item 10014 10",
        "/item 10028 5",
        "/item 33001 5",
        "/item 33002 5",
    ]);

    let bag_0 = victim_a.call_rpc("bag.bagInfo", vargs![], false).ret;
    let (gid_22102, iid_22102) = find_bag_entry_by_tid(&bag_0, "item", 22_102).unwrap();
    let (gid_16012, iid_16012) = find_bag_entry_by_tid(&bag_0, "item", 16_012).unwrap();
    let qty_22102_before = bag_0
        .get_field("item")
        .and_then(|m| m.get_field(&gid_22102.to_string()))
        .and_then(|it| it.get_field("item_num"))
        .and_then(Value::as_i64)
        .unwrap();
    let qty_16012_before = bag_0
        .get_field("item")
        .and_then(|m| m.get_field(&gid_16012.to_string()))
        .and_then(|it| it.get_field("item_num"))
        .and_then(Value::as_i64)
        .unwrap();
    let arm_bag = bag_0.get_field("arm").unwrap();
    let arm_id = match arm_bag {
        Value::Object(m) => m
            .iter()
            .next()
            .and_then(|(_, it)| it.get_field("item_id"))
            .and_then(Value::as_i64)
            .unwrap(),
        _ => panic!("expected arm item in starter bag"),
    };
    let user_0 = victim_a.call_rpc("user.getUser", vargs![], false).ret;
    let gold_0 = user_0.i64("gold_num").unwrap();
    let copper_0 = user_0.i64("silver_num").unwrap();
    let arm_max_0 = bag_0
        .get_field("gridMaxNum")
        .and_then(|g| g.get_field("arm"))
        .and_then(Value::as_i64)
        .unwrap();

    let bad_vals: Vec<Value> = vec![
        Value::Int(0),
        Value::Int(-5),
        Value::String("abc".into()),
        Value::Double(4_294_967_296.0),
        Value::Double(4_294_967_297.0),
    ];

    for bad in &bad_vals {
        // bag.sellItem (scalar)
        victim_a.err(
            "bag.sellItem",
            vargs![gid_16012, Value::Double(iid_16012 as f64), bad.clone()],
            "invalid_sell_quantity",
        );
        // bag.useItem (2-arg and 3-arg legacy)
        victim_a.err_all(&[
            (
                "bag.useItem",
                vargs![gid_22102, bad.clone()],
                "invalid_item_count",
            ),
            (
                "bag.useItem",
                vargs![gid_22102, Value::Double(iid_22102 as f64), bad.clone()],
                "invalid_item_count",
            ),
        ]);
        // exchange.useItemInBagByTpl
        victim_a.err(
            "exchange.useItemInBagByTpl",
            vargs![22_102, bad.clone()],
            "invalid_item_count",
        );
        // bag.openGridByGold (both arg orders) & bag.openGridByItem
        victim_a.err_all(&[
            (
                "bag.openGridByGold",
                vargs!["arm", bad.clone()],
                "invalid_expand_count",
            ),
            (
                "bag.openGridByGold",
                vargs![bad.clone(), "arm"],
                "invalid_expand_count",
            ),
            (
                "bag.openGridByItem",
                vargs!["arm", 10_028, bad.clone()],
                "invalid_expand_count",
            ),
        ]);
        // exchange.openRandgiftBoxByKey & ByGold
        victim_a.err_all(&[
            (
                "exchange.openRandgiftBoxByKey",
                vargs![33_001, bad.clone()],
                "invalid_open_count",
            ),
            (
                "exchange.openRandgiftBoxByGold",
                vargs![33_001, bad.clone()],
                "invalid_open_count",
            ),
        ]);
        // forge.upgradeArm (scalar and map)
        victim_a.err_all(&[
            (
                "forge.upgradeArm",
                vargs![Value::Double(arm_id as f64), bad.clone()],
                "invalid_upgrade_levels",
            ),
            (
                "forge.upgradeArm",
                vargs![
                    Value::Double(arm_id as f64),
                    tmap! { "10014" => bad.clone() }
                ],
                "invalid_material_count",
            ),
        ]);
        // Sibling quantity endpoints
        victim_a.err_all(&[
            ("user.buyCopper", vargs![bad.clone()], "invalid_buy_count"),
            (
                "user.buyExecution",
                vargs![bad.clone()],
                "invalid_buy_count",
            ),
            (
                "user.openHeroBag",
                vargs![bad.clone()],
                "invalid_expand_count",
            ),
            (
                "exchange.composeHero",
                vargs![50_101, bad.clone()],
                "invalid_compose_count",
            ),
        ]);
    }

    // Empty material map in forge.upgradeArm must also fail instead of falling through
    victim_a.err(
        "forge.upgradeArm",
        vargs![
            Value::Double(arm_id as f64),
            Value::map(Vec::<(&str, Value)>::new())
        ],
        "empty_material_map",
    );

    // Verify ZERO state mutation after all rejected probes
    let bag_1 = victim_a.call_rpc("bag.bagInfo", vargs![], false).ret;
    let qty_22102_after = bag_1
        .get_field("item")
        .and_then(|m| m.get_field(&gid_22102.to_string()))
        .and_then(|it| it.get_field("item_num"))
        .and_then(Value::as_i64)
        .unwrap();
    let qty_16012_after = bag_1
        .get_field("item")
        .and_then(|m| m.get_field(&gid_16012.to_string()))
        .and_then(|it| it.get_field("item_num"))
        .and_then(Value::as_i64)
        .unwrap();
    assert_eq!(qty_22102_after, qty_22102_before);
    assert_eq!(qty_16012_after, qty_16012_before);
    let user_1 = victim_a.call_rpc("user.getUser", vargs![], false).ret;
    assert_eq!(user_1.i64("gold_num"), Some(gold_0));
    assert_eq!(user_1.i64("silver_num"), Some(copper_0));
    assert_eq!(
        bag_1
            .get_field("gridMaxNum")
            .and_then(|g| g.get_field("arm"))
            .and_then(Value::as_i64),
        Some(arm_max_0)
    );

    // Verify omitted / null optional defaults & valid positive quantities still succeed cleanly
    victim_a.ok_all(&[
        ("bag.useItem", vargs![gid_22102]),
        ("bag.useItem", vargs![gid_22102, Value::Null]),
        ("exchange.useItemInBagByTpl", vargs![22_102]),
        ("bag.openGridByGold", vargs!["arm"]),
        ("exchange.openRandgiftBoxByKey", vargs![33_001]),
        ("forge.upgradeArm", vargs![Value::Double(arm_id as f64)]),
        (
            "bag.sellItem",
            vargs![gid_16012, Value::Double(iid_16012 as f64), 1],
        ),
    ]);

    drop(victim_a);
    drop(attacker_b);
    server.shutdown();
}

#[test]
fn m4_t2_challenger_4_findings_regression_strict_all() {
    let (_tmp, _cfg, server) = boot_strict("m4_t2_challenger_4");

    // 1. F1: Guest account created via /api/login/createUser/guest MUST NOT be hijackable
    //    via /api/login/auth/account with guest_<12hex> and an arbitrary password.
    let device_id = "victim_device_secret_12345";
    let ts = "1795600001";
    let gsig = compute_guest_auth_sig(DEFAULT_AUTH_SECRET, DEFAULT_GTSDK_GAME_ID, device_id, ts);
    let (_, _, guest_json) = raw_http_get(
        server.http_addr,
        &format!(
            "/api/login/createUser/guest?deviceID={device_id}&gameID={DEFAULT_GTSDK_GAME_ID}&timestamp={ts}&sig={gsig}"
        ),
        &[],
    );
    assert_eq!(
        guest_json.get("errornu").and_then(JsonValue::as_str),
        Some("0")
    );
    let guest_uname = format!("guest_{}", &md5_hex(device_id)[..12]);
    let wrong_pw_md5 = md5_hex("TotallyWrongPassword999!");
    let asig = compute_account_auth_sig(
        DEFAULT_AUTH_SECRET,
        DEFAULT_GTSDK_GAME_ID,
        &guest_uname,
        &wrong_pw_md5,
        ts,
    );
    let (_, hijack_cookies, hijack_json) = raw_http_get(
        server.http_addr,
        &format!(
            "/api/login/auth/account?u={guest_uname}&p={wrong_pw_md5}&gameID={DEFAULT_GTSDK_GAME_ID}&timestamp={ts}&sig={asig}"
        ),
        &[],
    );
    assert_eq!(
        hijack_json.get("returnCode").and_then(JsonValue::as_str),
        Some("-1"),
        "guest account login via /api/login/auth/account must be rejected: {hijack_json:?}"
    );
    assert!(hijack_json.get("sessionID").is_none());
    assert!(
        hijack_cookies.is_empty(),
        "rejected guest takeover must not issue session cookies"
    );

    // Legitimate guest recovery with real deviceID still works cleanly
    let ticket = strict_auth_guest(server.http_addr, device_id);
    let mut client = StrictWireClient::connect(server.tcp_addr);
    client.ok_all(&[
        ("user.login", vargs![ticket.login_map()]),
        ("user.createUser", vargs![1, "M4T2Hero"]),
    ]);
    let uid = client
        .call_rpc("user.getUserBeforLogin", vargs![], false)
        .ret
        .i64("uid")
        .unwrap();
    client.ok_str("user.userLogin", vargs![uid as i32], "ok");

    // 2. F4: GM /gold & /silver with i64::MAX must saturate cleanly (never wrap to 0)
    client.gm("/gold 88888");
    client.ok_all(&[
        ("chat.sendWorld", vargs![1, format!("/gold {}", i64::MAX)]),
        ("chat.sendWorld", vargs![1, format!("/silver {}", i64::MAX)]),
    ]);
    let after_gm = client.call_rpc("user.getUser", vargs![], false).ret;
    assert_eq!(
        after_gm.i64("gold"),
        Some(gserver_player::MAX_LUA_SAFE_INT as i64)
    );
    assert_eq!(parse_copper(&after_gm), 2_000_000_000);

    // 3. F5: Locked stages and locked chapters must be rejected on copy.attack and copy.pass
    client.err_all(&[
        ("copy.attack", vargs![1001, 100_102], "stage_locked"),
        (
            "copy.pass",
            vargs![1001, 100_102, Value::empty_array()],
            "stage_locked",
        ),
        ("copy.attack", vargs![1002, 100_201], "chapter_locked"),
        (
            "copy.pass",
            vargs![1002, 100_201, Value::empty_array()],
            "chapter_locked",
        ),
    ]);
    // Calling copy.getCopy([1002]) must not unlock chapter 1002
    let _ = client.call_rpc("copy.getCopy", vargs![1002], false);
    client.err("copy.attack", vargs![1002, 100_201], "chapter_locked");
    // Stage 100101 succeeds, then 100102 unlocks
    client.ok_all(&[
        ("copy.attack", vargs![1001, 100_101]),
        ("copy.pass", vargs![1001, 100_101, Value::empty_array()]),
        ("copy.attack", vargs![1001, 100_102]),
    ]);

    // 4. F6: heroGold.toGold / forge.toWash on nonexistent target must fail and preserve copper
    let copper_before = parse_copper(&client.call_rpc("user.getUser", vargs![], false).ret);
    client.err_all(&[
        ("heroGold.toGold", vargs![99_999_999], "hero_not_found"),
        ("forge.toWash", vargs![99_999_999], "item_not_found"),
    ]);
    let copper_after = parse_copper(&client.call_rpc("user.getUser", vargs![], false).ret);
    assert_eq!(
        copper_after, copper_before,
        "missing promotion target must not burn copper"
    );

    // 5. Optional LOW (M4.1 Caveat 1): arena.buyAtkNum([-1]) must fail cleanly without spending Gold
    client.err("arena.buyAtkNum", vargs![-1], "invalid_buy_num");

    drop(client);
    server.shutdown();
}

#[test]
fn m4_t3_challenger_3_cross_feature_defects_regression_strict_all() {
    let dir = TempDirGuard::new("m4_t3_challenger_3_defects");
    let cfg = DaemonConfig {
        http_bind: "127.0.0.1:0".to_string(),
        tcp_bind: "127.0.0.1:0".to_string(),
        data_dir: dir.path.clone(),
        strict_session: true,
        strict_sign: true,
        strict_auth_sig: true,
        strict_auth_token: true,
        verify_tickets: true,
        strict_rpc: true,
        ..DaemonConfig::default()
    };

    let server = RunningServer::start(cfg.clone()).expect("start strict_all server");

    // 1. F1xF2xF8: Register password account + guest account, create characters, mutate gold
    let victim_user = "probe_vic_a";
    let victim_pw = "VicPassword1!";
    let vic_ticket = strict_auth_account(server.http_addr, victim_user, victim_pw);
    let mut vic_client = StrictWireClient::connect(server.tcp_addr);
    vic_client.ok_all(&[
        ("user.login", vargs![vic_ticket.login_map()]),
        ("user.createUser", vargs![1, "VicProbeA"]),
    ]);
    let vic_uid = vic_client
        .call_rpc("user.getUserBeforLogin", vargs![], false)
        .ret
        .i64("uid")
        .unwrap();
    vic_client.ok_str("user.userLogin", vargs![vic_uid as i32], "ok");
    vic_client.gm("/gold 54321");
    let vic_gold = vic_client
        .call_rpc("user.getUser", vargs![], false)
        .ret
        .i64("gold")
        .unwrap();
    assert_eq!(vic_gold, 143_209);

    // 2. F4xF7xF8 (Direction A: Mail -> Reward blocked): welcome (50001/80001) + GM /mail (50002/80002)
    vic_client.gm("/mail 16012 3");
    vic_client.ok("mail.drawAllMailItems", vargs![]);
    let vic_gold_after_mail = vic_client
        .call_rpc("user.getUser", vargs![], false)
        .ret
        .i64("gold")
        .unwrap();
    assert_eq!(vic_gold_after_mail, 143_209 + 10_000 + 500);
    // Reward list must now be empty and claiming 80001/80002 must fail
    let rl_after_mail = vic_client
        .call_rpc("reward.getRewardList", vargs![0, 50], false)
        .ret;
    assert!(
        matches!(rl_after_mail, Value::Array { ref dense, ref assoc } if dense.is_empty() && assoc.is_empty())
    );
    vic_client.err(
        "reward.receiveByRidArr",
        vargs![tdense![80001, 80002]],
        "reward_not_found_or_claimed",
    );
    assert_eq!(
        vic_client
            .call_rpc("user.getUser", vargs![], false)
            .ret
            .i64("gold"),
        Some(vic_gold_after_mail)
    );

    // 3. F4xF7xF8 (Direction B: Reward -> Mail blocked) + F5xF6xF8 (copy.sweep level-up) on Player B
    let guest_dev = "m4t3_guest_dev";
    let b_ticket = strict_auth_guest(server.http_addr, guest_dev);
    let mut b_client = StrictWireClient::connect(server.tcp_addr);
    b_client.ok_all(&[
        ("user.login", vargs![b_ticket.login_map()]),
        ("user.createUser", vargs![1, "ProbeB2"]),
    ]);
    let b_uid = b_client
        .call_rpc("user.getUserBeforLogin", vargs![], false)
        .ret
        .i64("uid")
        .unwrap();
    b_client.ok_str("user.userLogin", vargs![b_uid as i32], "ok");
    b_client.gm("/mail 16012 3");
    let b_mails = b_client.call_rpc("mail.getMailList", vargs![], false).ret;
    let b_first_mid = match b_mails {
        Value::Array { ref dense, .. } => dense[0].i64("mid").unwrap() as i32,
        _ => panic!("expected mail array"),
    };
    let b_rl = b_client
        .call_rpc("reward.getRewardList", vargs![0, 50], false)
        .ret;
    let Value::Array {
        dense: b_bundles, ..
    } = b_rl
    else {
        panic!("expected reward array");
    };
    assert_eq!(b_bundles.len(), 2);
    let rids: Vec<Value> = b_bundles
        .iter()
        .map(|b| Value::Int(b.i64("rid").unwrap() as i32))
        .collect();
    b_client.ok("reward.receiveByRidArr", vargs![Value::dense_array(rids)]);
    let b_gold_after_reward = b_client
        .call_rpc("user.getUser", vargs![], false)
        .ret
        .i64("gold")
        .unwrap();
    assert_eq!(b_gold_after_reward, 88_888 + 10_000 + 500);
    // Drawing mail items afterwards must be rejected / empty
    b_client.err(
        "mail.drawMailItems",
        vargs![b_first_mid],
        "mail_items_already_drawn",
    );
    let b_draw_all = b_client.ok("mail.drawAllMailItems", vargs![]);
    assert!(
        matches!(b_draw_all.get_field("drawn_mids"), Some(Value::Array { dense, assoc }) if dense.is_empty() && assoc.is_empty())
    );
    assert_eq!(
        b_client
            .call_rpc("user.getUser", vargs![], false)
            .ret
            .i64("gold"),
        Some(b_gold_after_reward)
    );

    // 4. F5xF6xF8: copy.pass through 100106 then copy.sweep x10 must trigger level-up
    for st in [100_101, 100_102, 100_103, 100_105, 100_106] {
        b_client.ok_all(&[
            ("copy.attack", vargs![1001, st]),
            ("copy.pass", vargs![1001, st, Value::empty_array()]),
        ]);
    }
    let exp_curve = gserver_data::exp_curve_by_id(1).expect("protagonist exp curve 1");
    let pre_sweep = b_client.call_rpc("user.getUser", vargs![], false).ret;
    let lv_pre = pre_sweep.i64("level").unwrap();
    assert!(
        lv_pre > 10,
        "5 copy.pass calls must level up past 10, got {lv_pre}"
    );
    b_client.ok("copy.sweep", vargs![1001, 100_101, 10, 1]);
    let post_sweep = b_client.call_rpc("user.getUser", vargs![], false).ret;
    let lv_post = post_sweep.i64("level").unwrap();
    let exp_post = post_sweep.i64("exp").unwrap();
    assert!(
        lv_post > lv_pre,
        "copy.sweep must advance level past {lv_pre}, got lv={lv_post} exp={exp_post}"
    );
    let min_exp_post = exp_curve.total_exp_for_level(lv_post as u32) as i64;
    let next_exp_post = exp_curve.total_exp_for_level((lv_post + 1) as u32) as i64;
    assert!(
        exp_post >= min_exp_post && exp_post < next_exp_post,
        "cumulative exp={exp_post} must lie in [{min_exp_post}, {next_exp_post}) for level={lv_post}"
    );

    drop(vic_client);
    drop(b_client);
    server.shutdown();

    // Verify Turso gserver.db (+ WAL) stores salted pbkdf2_sha256 hash and NOT raw password/MD5,
    // and that Turso-only mode writes no redundant legacy accounts.json file.
    assert!(!dir.path.join("accounts.json").exists());
    let mut db_bytes = fs::read(dir.path.join("gserver.db")).unwrap();
    if let Ok(wal_bytes) = fs::read(dir.path.join("gserver.db-wal")) {
        db_bytes.extend_from_slice(&wal_bytes);
    }
    let db_lossy = String::from_utf8_lossy(&db_bytes);
    assert!(db_lossy.contains("pbkdf2_sha256$1000$"));
    assert!(!db_lossy.contains(victim_pw));
    assert!(!db_lossy.contains(&md5_hex(victim_pw)));

    // === COLD RESTART ===
    let server2 = RunningServer::start(cfg).expect("cold restart strict_all server");

    // Wrong password after cold restart MUST be rejected and NOT overwrite password
    let ts = "1795502000";
    let wrong_pw_md5 = md5_hex("COMPLETELY_WRONG_PW_999");
    let wrong_sig = compute_account_auth_sig(
        DEFAULT_AUTH_SECRET,
        DEFAULT_GTSDK_GAME_ID,
        victim_user,
        &wrong_pw_md5,
        ts,
    );
    let (_, wrong_cookies, wrong_json) = raw_http_get(
        server2.http_addr,
        &format!(
            "/api/login/auth/account?u={victim_user}&p={wrong_pw_md5}&gameID={DEFAULT_GTSDK_GAME_ID}&timestamp={ts}&sig={wrong_sig}"
        ),
        &[],
    );
    assert_eq!(
        wrong_json.get("returnCode").and_then(JsonValue::as_str),
        Some("-1")
    );
    assert!(wrong_json.get("sessionID").is_none());
    assert!(wrong_cookies.is_empty());

    // Duplicate registration of victim_user after restart MUST be rejected
    let (_, _, reg_dup) = raw_http_get(
        server2.http_addr,
        &format!("/api/login/register?username={victim_user}&password=AttackerPw999"),
        &[],
    );
    assert_eq!(
        reg_dup.get("returnCode").and_then(JsonValue::as_str),
        Some("-2")
    );

    // Legitimate owner still logs in cleanly with real password and enters victim's character
    let owner_ticket = strict_auth_account(server2.http_addr, victim_user, victim_pw);
    let mut owner_client = StrictWireClient::connect(server2.tcp_addr);
    owner_client.ok("user.login", vargs![owner_ticket.login_map()]);
    owner_client.ok_str("user.userLogin", vargs![vic_uid as i32], "ok");
    assert_eq!(
        owner_client
            .call_rpc("user.getUser", vargs![], false)
            .ret
            .i64("gold"),
        Some(vic_gold_after_mail)
    );
    // Mail->Reward exclusion survives cold restart
    owner_client.err(
        "reward.receiveByRidArr",
        vargs![tdense![80001, 80002]],
        "reward_not_found_or_claimed",
    );
    drop(owner_client);

    // Guest takeover via auth_account after cold restart rejected; guest device recovery succeeds
    let guest_uname = format!("guest_{}", &md5_hex(guest_dev)[..12]);
    let g_hijack_sig = compute_account_auth_sig(
        DEFAULT_AUTH_SECRET,
        DEFAULT_GTSDK_GAME_ID,
        &guest_uname,
        &wrong_pw_md5,
        ts,
    );
    let (_, _, g_hijack) = raw_http_get(
        server2.http_addr,
        &format!(
            "/api/login/auth/account?u={guest_uname}&p={wrong_pw_md5}&gameID={DEFAULT_GTSDK_GAME_ID}&timestamp={ts}&sig={g_hijack_sig}"
        ),
        &[],
    );
    assert_eq!(
        g_hijack.get("returnCode").and_then(JsonValue::as_str),
        Some("-1")
    );

    let b_ticket2 = strict_auth_guest(server2.http_addr, guest_dev);
    let mut b_client2 = StrictWireClient::connect(server2.tcp_addr);
    b_client2.ok("user.login", vargs![b_ticket2.login_map()]);
    b_client2.ok_str("user.userLogin", vargs![b_uid as i32], "ok");
    let b_cold_user = b_client2.call_rpc("user.getUser", vargs![], false).ret;
    assert_eq!(b_cold_user.i64("gold"), Some(b_gold_after_reward));
    assert_eq!(b_cold_user.i64("level"), Some(lv_post));
    assert_eq!(b_cold_user.i64("exp"), Some(exp_post));
    // Reward->Mail exclusion survives cold restart
    b_client2.err(
        "mail.drawMailItems",
        vargs![b_first_mid],
        "mail_items_already_drawn",
    );
    assert_eq!(
        b_client2
            .call_rpc("user.getUser", vargs![], false)
            .ret
            .i64("gold"),
        Some(b_gold_after_reward)
    );

    drop(b_client2);
    server2.shutdown();
}

#[test]
fn m4_t3_duplicate_rid_intra_batch_grants_strictly_once_and_persists() {
    let (_dir, cfg, server) = boot_strict("m4_t3_dup_rid");

    let dev = "m4t3_dup_rid_dev";
    let ticket = strict_auth_guest(server.http_addr, dev);
    let mut client = StrictWireClient::connect(server.tcp_addr);
    client.ok_all(&[
        ("user.login", vargs![ticket.login_map()]),
        ("user.createUser", vargs![1, "DupRidHero"]),
    ]);
    let uid = client
        .call_rpc("user.getUserBeforLogin", vargs![], false)
        .ret
        .i64("uid")
        .unwrap();
    client.ok_str("user.userLogin", vargs![uid as i32], "ok");

    let user0 = client.call_rpc("user.getUser", vargs![], false).ret;
    let gold0 = user0.i64("gold").unwrap();
    let bag0 = client.call_rpc("bag.bagInfo", vargs![], false).ret;
    let qty0 = sum_bag_template_count(&bag0, "item", 16012);

    // 1. Welcome bundle via reward.receiveByRidArr([[rid, rid, rid]]) must grant 1x
    let rl1 = client
        .call_rpc("reward.getRewardList", vargs![0, 50], false)
        .ret;
    let Value::Array { dense: b1, .. } = rl1 else {
        panic!("expected reward array");
    };
    assert_eq!(b1.len(), 1);
    let rid1 = b1[0].i64("rid").unwrap() as i32;
    let mails1 = client.call_rpc("mail.getMailList", vargs![], false).ret;
    let Value::Array { dense: m1_arr, .. } = mails1 else {
        panic!("expected mail array");
    };
    let mid1 = m1_arr[0].i64("mid").unwrap() as i32;

    let dup_claim = client.ok("reward.receiveByRidArr", vargs![tdense![rid1, rid1, rid1]]);
    match dup_claim.get_field("claimed_rids") {
        Some(Value::Array { dense, .. }) => {
            assert_eq!(dense.len(), 1);
            assert_eq!(dense[0].as_i64(), Some(i64::from(rid1)));
        }
        other => panic!("expected 1-element claimed_rids, got {other:?}"),
    }

    let user1 = client.call_rpc("user.getUser", vargs![], false).ret;
    let gold1 = user1.i64("gold").unwrap();
    let bag1 = client.call_rpc("bag.bagInfo", vargs![], false).ret;
    let qty1 = sum_bag_template_count(&bag1, "item", 16012);
    assert_eq!(gold1, gold0 + 10_000);
    assert_eq!(qty1, qty0 + 10);

    // Paired mail must be marked drawn, and duplicate re-claim rejected
    client.err_all(&[
        (
            "mail.drawMailItems",
            vargs![mid1],
            "mail_items_already_drawn",
        ),
        (
            "reward.receiveByRidArr",
            vargs![tdense![rid1, rid1]],
            "reward_not_found_or_claimed",
        ),
    ]);

    // 2. GM /mail bundle via tmReward.receiveByRidArr([[rid2, rid2, rid2, rid2]]) must grant 1x
    client.gm("/mail 16012 3");
    let rl2 = client
        .call_rpc("reward.getRewardList", vargs![0, 50], false)
        .ret;
    let Value::Array { dense: b2, .. } = rl2 else {
        panic!("expected reward array");
    };
    assert_eq!(b2.len(), 1);
    let rid2 = b2[0].i64("rid").unwrap() as i32;
    let mails2 = client.call_rpc("mail.getMailList", vargs![], false).ret;
    let Value::Array { dense: m2_arr, .. } = mails2 else {
        panic!("expected mail array");
    };
    let mid2 = m2_arr[0].i64("mid").unwrap() as i32;

    let tm_dup_claim = client.ok(
        "tmReward.receiveByRidArr",
        vargs![tdense![rid2, rid2, rid2, rid2]],
    );
    match tm_dup_claim.get_field("claimed_rids") {
        Some(Value::Array { dense, .. }) => {
            assert_eq!(dense.len(), 1);
            assert_eq!(dense[0].as_i64(), Some(i64::from(rid2)));
        }
        other => panic!("expected 1-element claimed_rids, got {other:?}"),
    }

    let user2 = client.call_rpc("user.getUser", vargs![], false).ret;
    let gold2 = user2.i64("gold").unwrap();
    let bag2 = client.call_rpc("bag.bagInfo", vargs![], false).ret;
    let qty2 = sum_bag_template_count(&bag2, "item", 16012);
    assert_eq!(gold2, gold1 + 500);
    assert_eq!(qty2, qty1 + 3);

    client.err_all(&[
        (
            "tmMail.drawMailItems",
            vargs![mid2],
            "mail_items_already_drawn",
        ),
        (
            "mail.drawMailItems",
            vargs![mid2],
            "mail_items_already_drawn",
        ),
    ]);

    drop(client);
    server.shutdown();

    // 3. Cold restart must persist 1x balances and keep rid1/rid2 & mid1/mid2 blocked
    let server2 = RunningServer::start(cfg).expect("cold restart strict_all server");
    let ticket2 = strict_auth_guest(server2.http_addr, dev);
    let mut client2 = StrictWireClient::connect(server2.tcp_addr);
    client2.ok("user.login", vargs![ticket2.login_map()]);
    client2.ok_str("user.userLogin", vargs![uid as i32], "ok");
    let cold_user = client2.call_rpc("user.getUser", vargs![], false).ret;
    assert_eq!(cold_user.i64("gold"), Some(gold2));
    let cold_bag = client2.call_rpc("bag.bagInfo", vargs![], false).ret;
    assert_eq!(sum_bag_template_count(&cold_bag, "item", 16012), qty2);
    client2.err_all(&[
        (
            "reward.receiveByRidArr",
            vargs![tdense![rid1, rid2]],
            "reward_not_found_or_claimed",
        ),
        (
            "tmReward.receiveByRidArr",
            vargs![tdense![rid2, rid2]],
            "reward_not_found_or_claimed",
        ),
        (
            "mail.drawMailItems",
            vargs![mid1],
            "mail_items_already_drawn",
        ),
        (
            "mail.drawMailItems",
            vargs![mid2],
            "mail_items_already_drawn",
        ),
    ]);

    drop(client2);
    server2.shutdown();
}

#[test]
fn m4_t5_tier5_adversarial_hardening_regression_strict_all() {
    let (_dir, _cfg, server) = boot_strict("m4_t5_tier5_hardening");

    let dev = "m4t5_adversarial_dev";
    let ticket = strict_auth_guest(server.http_addr, dev);
    let mut client = StrictWireClient::connect(server.tcp_addr);
    client.ok_all(&[
        ("user.login", vargs![ticket.login_map()]),
        ("user.createUser", vargs![1, "Tier5Hero"]),
    ]);
    let uid = client
        .call_rpc("user.getUserBeforLogin", vargs![], false)
        .ret
        .i64("uid")
        .unwrap();
    client.ok_str("user.userLogin", vargs![uid as i32], "ok");

    // NEW-1: shop.buy([8, "", 18, 18, u32::MAX]) on normal gold must reject cleanly in < 50ms (no DoS hang)
    let t_new1 = std::time::Instant::now();
    client.err(
        "shop.buy",
        vargs![8, String::new(), 18, 18, Value::Double(f64::from(u32::MAX))],
        "not_enough_gold",
    );
    assert!(
        t_new1.elapsed() < std::time::Duration::from_millis(50),
        "NEW-1 shop.buy u32::MAX took {:?}",
        t_new1.elapsed()
    );

    // Level up & fund player for all subsystem checks
    for gm in [
        "/level 110",
        "/gold 500000000000",
        "/item 14374 20",
        "/heal",
    ] {
        client.ok("chat.sendWorld", vargs![1, gm]);
    }

    // CB-7: copy.getCopy(1002) on locked chapter must NOT synthesize fake va_copy['100201']
    let c1002 = client.call_rpc("copy.getCopy", vargs![1002], false).ret;
    assert!(
        c1002
            .get_field("va_copy")
            .and_then(|v| v.get_field("100201"))
            .is_none(),
        "locked chapter 1002 must not synthesize fake va_copy['100201']"
    );

    // CG-3: All 9 Lv100+ MainLoading bootstrap RPCs succeed under --strict-all
    for method in [
        "armHouse.getInfo",
        "twinsBattle.getBaseInfo",
        "furnacesTreasures.getInfo",
        "crossServerRobGrain.getInfo",
        "ploy.getInfo",
        "greatSeal.getInfo",
        "tmPloy.getInfo",
        "tmCrossServerRobGrain.getInfo",
        "tmGreatSeal.getInfo",
    ] {
        client.ok(method, vargs![]);
    }

    // CB-8: bag.sellItems with invalid assoc["0"] must error without selling valid dense entry
    let bag_before = client.call_rpc("bag.bagInfo", vargs![], false).ret;
    let (gid_16012, _) = find_bag_entry_by_tid(&bag_before, "item", 16_012).unwrap();
    let count_16012_before = sum_bag_template_count(&bag_before, "item", 16_012);
    client.err(
        "bag.sellItems",
        vargs![Value::Array {
            dense: vec![tdense![gid_16012, 1]],
            assoc: vec![("0".to_string(), tdense![0, 1])],
        }],
        "invalid_sell_entry",
    );
    let bag_after = client.call_rpc("bag.bagInfo", vargs![], false).ret;
    assert_eq!(
        sum_bag_template_count(&bag_after, "item", 16_012),
        count_16012_before
    );

    // CB-4: 4 engine.rs buy RPCs, dailyDiscount.redeem, and copy.attack/pass >u32::MAX rejection
    let gold_before_cb4 = client
        .call_rpc("user.getUser", vargs![], false)
        .ret
        .i64("gold")
        .unwrap();
    let bad_inputs = [
        Value::Int(0),
        Value::Int(-5),
        Value::String("abc".into()),
        Value::Double((1u64 << 32) as f64),
        Value::Double(((1u64 << 32) + 1) as f64),
    ];
    for method in [
        "awakeCopy.buyNum",
        "rebel.buyRebelAtkNum",
        "devilCopy.buyAttackTimes",
        "soaringCopy.buyAttackTimes",
    ] {
        for bad in &bad_inputs {
            client.err(method, vargs![bad.clone()], "invalid_buy_num");
        }
    }
    for bad in &bad_inputs {
        client.err(
            "dailyDiscount.redeem",
            vargs![15, bad.clone()],
            "invalid_buy_num",
        );
    }
    client.err("dailyDiscount.redeem", vargs![15, 100], "invalid_buy_num");
    let gold_after_cb4 = client
        .call_rpc("user.getUser", vargs![], false)
        .ret
        .i64("gold")
        .unwrap();
    assert_eq!(gold_after_cb4, gold_before_cb4);
    client.err_all(&[
        (
            "copy.attack",
            vargs![Value::Double(((1u64 << 32) + 1001) as f64), 100_101],
            "invalid_copy_stage",
        ),
        (
            "copy.pass",
            vargs![1001, Value::Double(((1u64 << 32) + 100_101) as f64)],
            "invalid_copy_stage",
        ),
    ]);

    // CB-2: u32::MAX wrap protection across scoreShop/limitShop/weekendShop/babeltowerShop & buy_* RPCs
    client.ok("scoreShop.buy", vargs![1, 1]);
    let item_17002_before = sum_bag_template_count(
        &client.call_rpc("bag.bagInfo", vargs![], false).ret,
        "item",
        17_002,
    );
    client.fail(
        "scoreShop.buy",
        vargs![1, Value::Double(f64::from(u32::MAX))],
    );
    let item_17002_after = sum_bag_template_count(
        &client.call_rpc("bag.bagInfo", vargs![], false).ret,
        "item",
        17_002,
    );
    assert_eq!(item_17002_after, item_17002_before);
    for (m, first_args, overflow_args) in [
        (
            "limitShop.buy",
            vec![Value::Int(1), Value::Int(1)],
            vec![Value::Int(1), Value::Double(f64::from(u32::MAX))],
        ),
        (
            "weekendShop.buy",
            vec![Value::Int(1), Value::Int(1)],
            vec![Value::Int(1), Value::Double(f64::from(u32::MAX))],
        ),
        (
            "babeltowerShop.buy",
            vec![Value::Int(1001), Value::Int(1)],
            vec![Value::Int(1001), Value::Double(f64::from(u32::MAX))],
        ),
        (
            "babeltower.buyAtkNum",
            vec![Value::Int(1)],
            vec![Value::Double(f64::from(u32::MAX))],
        ),
        (
            "copy_daily.buyAtkNum",
            vec![Value::Int(1), Value::Int(1)],
            vec![Value::Int(1), Value::Double(f64::from(u32::MAX))],
        ),
        (
            "dota.buyAtkNum",
            vec![Value::Int(1)],
            vec![Value::Double(f64::from(u32::MAX))],
        ),
        (
            "purgatory.buyAtkNum",
            vec![Value::Int(1)],
            vec![Value::Double(f64::from(u32::MAX))],
        ),
        (
            "awakeCopy.buyNum",
            vec![Value::Int(1)],
            vec![Value::Double(f64::from(u32::MAX))],
        ),
        (
            "rebel.buyRebelAtkNum",
            vec![Value::Int(1)],
            vec![Value::Double(f64::from(u32::MAX))],
        ),
        (
            "devilCopy.buyAttackTimes",
            vec![Value::Int(1)],
            vec![Value::Double(f64::from(u32::MAX))],
        ),
        (
            "soaringCopy.buyAttackTimes",
            vec![Value::Int(1)],
            vec![Value::Double(f64::from(u32::MAX))],
        ),
        (
            "arena.buyChallengeTimes",
            vec![Value::Int(1)],
            vec![Value::Double(f64::from(u32::MAX))],
        ),
    ] {
        client.ok(m, first_args);
        client.fail(m, overflow_args);
    }

    // CB-3: Arena daily limit (drain all remaining surplus_num from enterArena, then next must reject)
    let enter_ret = client.call_rpc("arena.enterArena", vargs![], false).ret;
    let mut my_pos = enter_ret.i64("position").unwrap_or(16) as i32;
    let remaining_quota = enter_ret.i64("surplus_num").unwrap_or(25) as usize;
    assert!(
        remaining_quota >= 11,
        "expected at least 11 arena quota, got {remaining_quota}"
    );
    for _i in 0..remaining_quota {
        let target = if my_pos == 1 { 2 } else { my_pos - 1 };
        let resp = client.ok("arena.challenge", vargs![my_pos, target]);
        my_pos = resp.i64("position").unwrap_or(i64::from(my_pos)) as i32;
    }
    let over_target = if my_pos == 1 { 2 } else { my_pos - 1 };
    client.err_all(&[
        (
            "arena.challenge",
            vargs![my_pos, over_target],
            "attack_limit_reached",
        ),
        (
            "arena.sweep",
            vargs![over_target, 1],
            "attack_limit_reached",
        ),
    ]);

    // CB-1: copy.pass, timeMachineCopy.pass, ecopy.pass reject stale pending_battles after exec/cap drain
    client.ok_all(&[
        ("copy.attack", vargs![1001, 100_101]),
        ("copy.pass", vargs![1001, 100_101, Value::empty_array()]),
    ]);
    // Clear 100102..=100106 so 200101 (Elite) unlocks too
    for st in [100_102, 100_103, 100_105, 100_106] {
        client.ok_all(&[
            ("copy.attack", vargs![1001, st]),
            ("copy.pass", vargs![1001, st, Value::empty_array()]),
        ]);
    }
    // Start pending battle on 100102 (daily_cap = 10, currently 1/10), drain remaining 9 via sweep -> cap exhausted!
    client.ok_all(&[
        ("copy.attack", vargs![1001, 100_102]),
        ("copy.sweep", vargs![1001, 100_102, 9]),
    ]);
    client.err(
        "copy.pass",
        vargs![1001, 100_102, Value::empty_array()],
        "attack_limit_reached",
    );

    // Drain remaining execution (< 6) via sweep while keeping pending copy & timeMachineCopy battles
    client.ok_all(&[
        ("copy.attack", vargs![1001, 100_101]),
        ("timeMachineCopy.attack", vargs![1001, 100_101]),
    ]);
    loop {
        let cur_exec = client
            .call_rpc("user.getUser", vec![], false)
            .ret
            .i64("execution")
            .unwrap_or(0);
        if cur_exec < 5 {
            break;
        }
        assert_eq!(
            client
                .call_rpc(
                    "copy.sweep",
                    vec![Value::Int(1001), Value::Int(100_101), Value::Int(1)],
                    false
                )
                .err,
            "ok"
        );
    }
    client.err_all(&[
        (
            "copy.pass",
            vargs![1001, 100_101, Value::empty_array()],
            "not_enough_execution",
        ),
        (
            "timeMachineCopy.pass",
            vargs![1001, 100_101, Value::empty_array()],
            "not_enough_execution",
        ),
    ]);

    // Restore execution via /heal, start pending ecopy.attack, drain execution < 12, then ecopy.pass fails
    client.gm("/heal");
    client.ok("ecopy.attack", vargs![2001, 200_101]);
    loop {
        let cur_exec = client
            .call_rpc("user.getUser", vec![], false)
            .ret
            .i64("execution")
            .unwrap_or(0);
        if cur_exec < 10 {
            break;
        }
        assert_eq!(
            client
                .call_rpc(
                    "copy.sweep",
                    vec![Value::Int(1001), Value::Int(100_101), Value::Int(1)],
                    false
                )
                .err,
            "ok"
        );
    }
    client.err(
        "ecopy.pass",
        vargs![2001, 200_101, Value::empty_array()],
        "not_enough_execution",
    );

    // Iteration 2 Adversarial Hardening (`NEW-1`..`NEW-4` + `CB-8` assoc["1"])
    client.gm("/heal");

    // NEW-1 (overflow guard): ExchangeShop offer 9 (item_qty=80, max_buy=u32::MAX) rejects u32::MAX
    let t_new1_ex = std::time::Instant::now();
    client.err(
        "shop.buy",
        vargs![27, String::new(), 9, 9, Value::Double(f64::from(u32::MAX))],
        "exceed_buy_limit",
    );
    assert!(
        t_new1_ex.elapsed() < std::time::Duration::from_millis(50),
        "NEW-1 exchange shop.buy u32::MAX took {:?}",
        t_new1_ex.elapsed()
    );

    // NEW-2: arena.sweep([target, 100]) records actual executed sweeps (5), NOT 100!
    client.ok("arena.buyChallengeTimes", vargs![10]);
    let dt_before = client
        .call_rpc("dailytask.getInfo", vec![], false)
        .ret
        .get_field("dailytask")
        .and_then(|d| d.get_field("2"))
        .and_then(|t| t.get_field("num"))
        .and_then(Value::as_i64)
        .unwrap_or(0);
    let arena_sweep_target = if my_pos == 1 { 2 } else { 1 };
    client.ok("arena.sweep", vargs![arena_sweep_target, 100]);
    let dt_after = client
        .call_rpc("dailytask.getInfo", vec![], false)
        .ret
        .get_field("dailytask")
        .and_then(|d| d.get_field("2"))
        .and_then(|t| t.get_field("num"))
        .and_then(Value::as_i64)
        .unwrap_or(0);
    assert_eq!(
        dt_after - dt_before,
        5,
        "NEW-2 arena.sweep([target, 100]) must advance dailytask['2']['num'] by 5, not 100"
    );

    // NEW-3: timeMachineCopy / ecopy / copy.sweep reject >= 2^32 and negative IDs cleanly
    let ov_1001 = Value::Double(((1u64 << 32) + 1001) as f64);
    let ov_100101 = Value::Double(((1u64 << 32) + 100_101) as f64);
    let ov_2001 = Value::Double(((1u64 << 32) + 2001) as f64);
    let ov_200101 = Value::Double(((1u64 << 32) + 200_101) as f64);
    for (m, args, expected) in [
        ("copy.getCopy", vec![ov_1001.clone()], "invalid_copy_stage"),
        (
            "timeMachineCopy.getCopy",
            vec![ov_1001.clone()],
            "invalid_copy_stage",
        ),
        (
            "timeMachineCopy.attack",
            vec![ov_1001.clone(), Value::Int(100_101)],
            "invalid_copy_stage",
        ),
        (
            "timeMachineCopy.attack",
            vec![Value::Int(1001), ov_100101.clone()],
            "invalid_copy_stage",
        ),
        (
            "timeMachineCopy.pass",
            vec![ov_1001.clone(), Value::Int(100_101)],
            "invalid_copy_stage",
        ),
        (
            "timeMachineCopy.pass",
            vec![Value::Int(1001), ov_100101.clone()],
            "invalid_copy_stage",
        ),
        (
            "copy.sweep",
            vec![ov_1001.clone(), Value::Int(100_101), Value::Int(1)],
            "invalid_copy_stage",
        ),
        (
            "timeMachineCopy.sweep",
            vec![ov_1001, Value::Int(100_101), Value::Int(1)],
            "invalid_copy_stage",
        ),
        (
            "ecopy.attack",
            vec![ov_2001.clone(), Value::Int(200_101)],
            "invalid_elite_chapter",
        ),
        (
            "ecopy.attack",
            vec![Value::Int(2001), ov_200101.clone()],
            "invalid_copy_stage",
        ),
        (
            "ecopy.pass",
            vec![ov_2001.clone(), Value::Int(200_101)],
            "invalid_elite_chapter",
        ),
        (
            "ecopy.pass",
            vec![Value::Int(2001), ov_200101.clone()],
            "invalid_copy_stage",
        ),
        (
            "ecopy.sweep",
            vec![ov_2001, Value::Int(200_101), Value::Int(1)],
            "invalid_elite_chapter",
        ),
        (
            "ecopy.sweep",
            vec![Value::Int(2001), ov_200101, Value::Int(1)],
            "invalid_copy_stage",
        ),
    ] {
        assert_eq!(
            client.call_rpc(m, args, false).err,
            expected,
            "NEW-3 {m} failed to reject >= 2^32 ID"
        );
    }

    // NEW-4: SecondaryRaffleHub & event_pay_rpcs reject negative/0/invalid/>=2^32 quantities
    let gold_before_new4 = client
        .call_rpc("user.getUser", vargs![], false)
        .ret
        .i64("gold")
        .unwrap();
    for bad in &bad_inputs {
        for (m, expected) in [
            ("heroLegendRaffle.buyToken", "invalid_buy_num"),
            ("tmHeroLegendRaffle.buyToken", "invalid_buy_num"),
            ("heroLegendRaffle.raffle", "invalid_raffle_num"),
            ("tmHeroLegendRaffle.raffle", "invalid_raffle_num"),
            ("raffleArm.raffle", "invalid_arm_raffle_num"),
            ("tmRaffleArm.raffle", "invalid_arm_raffle_num"),
            ("activity8Years.luckyBuyTicket", "invalid_buy_num"),
        ] {
            assert_eq!(
                client.call_rpc(m, vargs![bad.clone()], false).err,
                expected,
                "NEW-4 {m} failed on {bad:?}"
            );
        }
        client.err(
            "activityActiveTaskShop.exchange",
            vargs![1, bad.clone()],
            "invalid_buy_num",
        );
    }
    let gold_after_new4 = client
        .call_rpc("user.getUser", vargs![], false)
        .ret
        .i64("gold")
        .unwrap();
    assert_eq!(gold_after_new4, gold_before_new4);

    // CB-8 note: bag.sellItems with Amf3Array(dense=[[gid, 1]], assoc={"1": [0, 1]}) must reject!
    client.err(
        "bag.sellItems",
        vargs![Value::Array {
            dense: vec![tdense![gid_16012, 1]],
            assoc: vec![("1".to_string(), tdense![0, 1])],
        }],
        "invalid_sell_entry",
    );

    drop(client);
    server.shutdown();
}

#[test]
fn m4_t5_tier5_iter3_rem1_to_rem4_strict_all() {
    let (_dir, _cfg, server) = boot_strict("m4_t5_iter3_rem1_to_rem4");

    let dev = "m4t5_iter3_dev";
    let ticket = strict_auth_guest(server.http_addr, dev);
    let mut client = StrictWireClient::connect(server.tcp_addr);
    client.ok_all(&[
        ("user.login", vargs![ticket.login_map()]),
        ("user.createUser", vargs![1, "Iter3Tester"]),
    ]);
    let uid = client
        .call_rpc("user.getUserBeforLogin", vargs![], false)
        .ret
        .i64("uid")
        .unwrap();
    client.ok_str("user.userLogin", vargs![uid as i32], "ok");

    for gm in ["/level 100", "/gold 50000000", "/vip 10"] {
        client.ok("chat.sendWorld", vargs![1, gm]);
    }

    let get_gold = |c: &mut StrictWireClient| -> i64 {
        c.call_rpc("user.getUser", vargs![], false)
            .ret
            .i64("gold")
            .unwrap()
    };

    // REM-1: when `treas` is full (200/200 non-stackable treasures), `shop.buy([8, "", 10, 10, 200])`
    // (181_001 EXP treasure, needing 1 new stack slot) fails with bag_full without deducting gold,
    // and gold remains preserved across a subsequent valid RPC.
    let bag_rem1 = client.call_rpc("bag.bagInfo", vargs![], false).ret;
    let cur_treas_rem1 = match bag_rem1.get_field("treas") {
        Some(Value::Object(m)) => m.dynamic_members.len() as i32,
        _ => 0,
    };
    let treas_cap_rem1 = bag_rem1
        .get_field("gridMaxNum")
        .and_then(|gm| gm.get_field("treas"))
        .and_then(Value::as_i64)
        .unwrap_or(200) as i32;
    let fill_rem1 = (treas_cap_rem1 - cur_treas_rem1).max(1);
    client.ok(
        "chat.sendWorld",
        vargs![1, format!("/item 182001 {fill_rem1}")],
    );
    client.ok("shop.getInfo", vargs![8]);
    let gold_rem1 = get_gold(&mut client);
    client.err(
        "shop.buy",
        vargs![8, String::new(), 10, 10, 200],
        "bag_full",
    );
    assert_eq!(
        get_gold(&mut client),
        gold_rem1,
        "gold must not drop on bag_full"
    );
    client.ok("shop.buy", vargs![8, String::new(), 18, 18, 1]);
    assert_eq!(get_gold(&mut client), gold_rem1 - 10);

    // REM-2: copy.resetAtkNum, timeMachineCopy.resetAtkNum, ecopy.reset, fetchPrize, fetchBoxReward, fail
    let gold_rem2 = get_gold(&mut client);
    let ov_1001 = Value::Double(((1u64 << 32) + 1001) as f64);
    let ov_200101 = Value::Double(((1u64 << 32) + 200_101) as f64);
    for (m, args, expected) in [
        (
            "copy.resetAtkNum",
            vec![Value::Int(0), Value::Int(0)],
            "invalid_copy_stage",
        ),
        (
            "copy.resetAtkNum",
            vec![Value::Int(1001), Value::Int(0)],
            "invalid_copy_stage",
        ),
        (
            "copy.resetAtkNum",
            vec![Value::Int(1001), Value::Int(-1)],
            "invalid_copy_stage",
        ),
        (
            "timeMachineCopy.resetAtkNum",
            vec![Value::Int(1001), Value::Int(0)],
            "invalid_copy_stage",
        ),
        (
            "timeMachineCopy.resetAtkNum",
            vec![ov_1001.clone(), Value::Int(100_101)],
            "invalid_copy_stage",
        ),
        (
            "ecopy.reset",
            vec![Value::Int(2001), Value::Int(0)],
            "invalid_copy_stage",
        ),
        (
            "ecopy.reset",
            vec![Value::Int(2001), ov_200101],
            "invalid_copy_stage",
        ),
        (
            "copy.fetchPrize",
            vec![Value::Int(0), Value::Int(1)],
            "invalid_copy_stage",
        ),
        (
            "copy.fetchBoxReward",
            vec![Value::Int(1001), Value::Int(0)],
            "invalid_copy_stage",
        ),
        (
            "copy.fail",
            vec![Value::Int(1001), Value::Int(0)],
            "invalid_copy_stage",
        ),
    ] {
        let resp = client.call_rpc(m, args, false);
        assert_eq!(resp.err, expected, "REM-2 {m} unexpected err");
    }
    assert_eq!(get_gold(&mut client), gold_rem2);

    // REM-3: arena.challenge rejects invalid/zero/negative/overflow target positions
    client.ok("arena.getArenaInfo", vargs![]);
    let bad_inputs = [
        Value::Int(0),
        Value::Int(-1),
        Value::String("abc".into()),
        Value::Double((1u64 << 32) as f64),
        Value::Double(((1u64 << 32) + 2) as f64),
    ];
    for bad in &bad_inputs {
        client.err_all(&[
            ("arena.challenge", vargs![bad.clone()], "opponents_err"),
            ("arena.challenge", vargs![0, bad.clone()], "opponents_err"),
        ]);
    }

    // REM-4: activityActiveTaskShop.{exchange,buy}, babeltowerShop.buy, and audited siblings reject bad inputs
    let gold_rem4 = get_gold(&mut client);
    for bad in &bad_inputs {
        client.err_all(&[
            (
                "activityActiveTaskShop.exchange",
                vargs![bad.clone(), 1],
                "invalid_ware_id",
            ),
            (
                "activityActiveTaskShop.buy",
                vargs![bad.clone()],
                "invalid_gift_id",
            ),
            (
                "babeltowerShop.buy",
                vargs![bad.clone(), 1],
                "invalid_goods_id",
            ),
            (
                "babeltowerShop.buy",
                vargs![1001, bad.clone()],
                "invalid_buy_num",
            ),
        ]);
        for (m, expected) in [
            ("dailyDiscount.receive", "invalid_daily_id"),
            ("firstGift.receiveReward", "invalid_first_gift_tier"),
            ("sign.gainAccSignReward", "invalid_sign_days"),
            ("superSign.sign", "invalid_day"),
            ("weekGift.buy", "invalid_gift_id"),
            ("activityBattlePass.recvReward", "invalid_reward_id"),
            ("evaluate.praise", "invalid_eval_id"),
            ("dress.wear", "invalid_dress_id"),
            ("exchange.exchangeAwake", "invalid_awake_id"),
        ] {
            assert_eq!(
                client.call_rpc(m, vargs![bad.clone()], false).err,
                expected,
                "REM-4 sibling {m} failed on {bad:?}"
            );
        }
    }
    assert_eq!(get_gold(&mut client), gold_rem4);

    drop(client);
    server.shutdown();
}

#[test]
fn m4_t5_tier5_iter4_rem5_copy_daily_bag_full_atomicity_strict_all() {
    let (_dir, _cfg, server) = boot_strict("m4_t5_iter4_rem5_copy_daily");

    let dev = "m4t5_iter4_rem5_dev";
    let ticket = strict_auth_guest(server.http_addr, dev);
    let mut client = StrictWireClient::connect(server.tcp_addr);
    client.ok_all(&[
        ("user.login", vargs![ticket.login_map()]),
        ("user.createUser", vargs![1, "Iter4Rem5Tester"]),
    ]);
    let uid = client
        .call_rpc("user.getUserBeforLogin", vargs![], false)
        .ret
        .i64("uid")
        .unwrap();
    client.ok_str("user.userLogin", vargs![uid as i32], "ok");
    for gm in [
        "/level 100",
        "/gold 50000000",
        "/vip 10",
        "/hero 102",
        "/hero 201",
        "/hero 301",
    ] {
        client.ok("chat.sendWorld", vargs![1, gm]);
    }

    // Fill Treasure sub-bag (`treas`) to 200/200 with non-stackable treasures (`182001`)
    let bag0 = client.call_rpc("bag.bagInfo", vargs![], false).ret;
    let cur_treas = match bag0.get_field("treas") {
        Some(Value::Object(m)) => m.dynamic_members.len() as i32,
        _ => 0,
    };
    let treas_cap = bag0
        .get_field("gridMaxNum")
        .and_then(|gm| gm.get_field("treas"))
        .and_then(Value::as_i64)
        .unwrap_or(200) as i32;
    let needed = (treas_cap - cur_treas).max(1);
    client.ok(
        "chat.sendWorld",
        vargs![1, format!("/item 182001 {needed}")],
    );

    // Confirm `copy_daily.getInfo([3])` starts at last_num == 2, pass == []
    let info0 = client.call_rpc("copy_daily.getInfo", vargs![3], false).ret;
    assert_eq!(info0.i64("last_num"), Some(2));
    assert_eq!(
        match info0.get_field("pass") {
            Some(Value::Array { dense, .. }) => Some(dense.len()),
            _ => None,
        },
        Some(0)
    );

    // Path A1: first-clear `copy_daily.pass([3, 301, []])` on full treas -> `bag_full` without mutating pass/last_num
    client.ok("copy_daily.attack", vargs![3, 301]);
    for _attempt in 0..3 {
        client.err(
            "copy_daily.pass",
            vargs![3, 301, Value::empty_array()],
            "bag_full",
        );
        let info_after = client.call_rpc("copy_daily.getInfo", vargs![3], false).ret;
        assert_eq!(
            info_after.i64("last_num"),
            Some(2),
            "last_num must remain 2 after bag_full"
        );
        assert_eq!(
            match info_after.get_field("pass") {
                Some(Value::Array { dense, .. }) => Some(dense.len()),
                _ => None,
            },
            Some(0),
            "pass must remain empty after bag_full"
        );
    }

    // Free 1 treasure slot -> first-clear `pass` succeeds cleanly
    let bag_full = client.call_rpc("bag.bagInfo", vargs![], false).ret;
    let sell_gid1 = match bag_full.get_field("treas") {
        Some(Value::Object(m)) => m
            .iter()
            .next()
            .and_then(|(k, _)| k.parse::<i32>().ok())
            .expect("treas gid"),
        other => panic!("expected treas map, got {other:?}"),
    };
    client.ok("bag.sellItems", vargs![tdense![tdense![sell_gid1, 1]]]);
    let pass_ok = client.ok("copy_daily.pass", vargs![3, 301, Value::empty_array()]);
    assert_eq!(pass_ok.i64("is_pass"), Some(1));
    assert_eq!(pass_ok.i64("reward"), Some(1 << 9));
    assert_eq!(pass_ok.i64("last_num"), Some(2));

    // Replace the newly created `181_001` stack slot with a non-stackable `182_001` so `treas` is
    // 200/200 full with no `181_001` stack; verify replay `pass` and `sweep` preserve `last_num == 2` on `bag_full`
    let bag_mid = client.call_rpc("bag.bagInfo", vargs![], false).ret;
    let exp_treas_gid = match bag_mid.get_field("treas") {
        Some(Value::Object(m)) => m
            .iter()
            .find(|(_, v)| v.get_field("item_template_id").and_then(Value::as_i64) == Some(181_001))
            .and_then(|(k, _)| k.parse::<i32>().ok())
            .expect("181001 treas gid"),
        other => panic!("expected treas map, got {other:?}"),
    };
    client.ok("bag.sellItems", vargs![tdense![tdense![exp_treas_gid, 1]]]);
    client.ok("chat.sendWorld", vargs![1, "/item 182001 1"]);
    client.ok("copy_daily.attack", vargs![3, 301]);
    client.err(
        "copy_daily.pass",
        vargs![3, 301, Value::empty_array()],
        "bag_full",
    );
    for _ in 0..2 {
        client.err("copy_daily.sweep", vargs![3, 301], "bag_full");
    }
    let info_mid = client.call_rpc("copy_daily.getInfo", vargs![3], false).ret;
    assert_eq!(info_mid.i64("last_num"), Some(2));

    // Free 1 slot -> `copy_daily.sweep([3, 301])` succeeds with `last_num == 1`
    let bag_full2 = client.call_rpc("bag.bagInfo", vargs![], false).ret;
    let sell_gid2 = match bag_full2.get_field("treas") {
        Some(Value::Object(m)) => m
            .iter()
            .next()
            .and_then(|(k, _)| k.parse::<i32>().ok())
            .expect("treas gid"),
        other => panic!("expected treas map, got {other:?}"),
    };
    client.ok("bag.sellItems", vargs![tdense![tdense![sell_gid2, 1]]]);
    let sweep_ok = client.ok("copy_daily.sweep", vargs![3, 301]);
    assert_eq!(sweep_ok.i64("last_num"), Some(1));

    drop(client);
    server.shutdown();
}

#[test]
fn m4_t5_tier5_iter5_rem6_and_truncation_hardening_strict_all() {
    let (_dir, _cfg, server) = boot_strict("m4_t5_iter5_rem6");

    let dev = "m4t5_iter5_rem6_dev";
    let ticket = strict_auth_guest(server.http_addr, dev);
    let mut client = StrictWireClient::connect(server.tcp_addr);
    client.ok_all(&[
        ("user.login", vargs![ticket.login_map()]),
        ("user.createUser", vargs![1, "Iter5Rem6Tester"]),
    ]);
    let uid = client
        .call_rpc("user.getUserBeforLogin", vargs![], false)
        .ret
        .i64("uid")
        .unwrap();
    client.ok_str("user.userLogin", vargs![uid as i32], "ok");
    for gm in [
        "/level 100",
        "/copper 50000000",
        "/item 50105 100",
        "/item 3113001 40",
        "/item 3220011 5",
        "/item 3220012 5",
        "/item 3220013 5",
    ] {
        client.ok("chat.sendWorld", vargs![1, gm]);
    }

    let heroes_before = match client.call_rpc("hero.getAllHeroes", vec![], false).ret {
        Value::Object(m) => m.dynamic_members.len(),
        other => panic!("expected hero map, got {other:?}"),
    };
    let bag_before = client.call_rpc("bag.bagInfo", vargs![], false).ret;
    let frag_50105_before = sum_bag_template_count(&bag_before, "heroFrag", 50_105);
    let frag_3113001_before = sum_bag_template_count(&bag_before, "armFrag", 3_113_001);
    assert!(frag_50105_before >= 100);
    assert!(frag_3113001_before >= 40);

    // [REM-6] `>= 2^32` unmatched IDs must reject cleanly instead of truncating `as u32`
    let trunc_hero = Value::Double(((1i64 << 32) + 50_105) as f64);
    let trunc_arm = Value::Double(((1i64 << 32) + 3_113_001) as f64);
    let trunc_treas = Value::Double(((1i64 << 32) + 182_001) as f64);

    client.err_all(&[
        (
            "exchange.composeHero",
            vargs![trunc_hero, 1],
            "invalid_fragment_id",
        ),
        (
            "exchange.composeArm",
            vargs![trunc_arm.clone(), 1],
            "invalid_fragment_id",
        ),
        (
            "exchange.composeTreasureByFragment",
            vargs![trunc_arm, 1],
            "invalid_fragment_id",
        ),
        (
            "exchange.oneKeycomposeTreasure",
            vargs![trunc_treas.clone()],
            "invalid_treasure_id",
        ),
        (
            "exchange.oneKeyComposeTreasure",
            vargs![trunc_treas],
            "invalid_treasure_id",
        ),
        (
            "spirit.transferSpirit",
            vargs![1, 2, 257, 258],
            "invalid_spirit_args",
        ),
    ]);

    // Verify no heroes were crafted and no fragments were consumed by rejected calls
    let heroes_after_rej = match client.call_rpc("hero.getAllHeroes", vec![], false).ret {
        Value::Object(m) => m.dynamic_members.len(),
        other => panic!("expected hero map, got {other:?}"),
    };
    assert_eq!(heroes_after_rej, heroes_before);
    let bag_after_rej = client.call_rpc("bag.bagInfo", vargs![], false).ret;
    assert_eq!(
        sum_bag_template_count(&bag_after_rej, "heroFrag", 50_105),
        frag_50105_before
    );
    assert_eq!(
        sum_bag_template_count(&bag_after_rej, "armFrag", 3_113_001),
        frag_3113001_before
    );

    // Verify valid IDs AND valid `item_id` lookup from `bag.bagInfo` still succeed
    let hero_item_id = match bag_after_rej.get_field("heroFrag") {
        Some(Value::Object(m)) => m
            .iter()
            .find_map(|(_, v)| {
                (v.i64("item_template_id") == Some(50_105))
                    .then(|| v.i64("item_id"))
                    .flatten()
            })
            .expect("50105 item_id"),
        other => panic!("expected heroFrag map, got {other:?}"),
    };
    client.ok_all(&[
        (
            "exchange.composeHero",
            vargs![Value::Double(hero_item_id as f64), 1],
        ),
        ("exchange.composeArm", vargs![3_113_001, 1]),
        ("exchange.oneKeycomposeTreasure", vargs![182_001]),
    ]);

    drop(client);
    server.shutdown();
}

#[test]
fn m4_t5_tier5_iter6_rem7_rem8_top_animal_and_raffle_strict_all() {
    let (_dir, _cfg, server) = boot_strict("m4_t5_iter6_rem7_rem8");

    let dev = "m4t5_iter6_rem7_rem8_dev";
    let ticket = strict_auth_guest(server.http_addr, dev);
    let mut client = StrictWireClient::connect(server.tcp_addr);
    client.ok_all(&[
        ("user.login", vargs![ticket.login_map()]),
        ("user.createUser", vargs![1, "Iter6Rem78QA"]),
    ]);
    let uid = client
        .call_rpc("user.getUserBeforLogin", vargs![], false)
        .ret
        .i64("uid")
        .unwrap();
    client.ok_str("user.userLogin", vargs![uid as i32], "ok");
    for gm in [
        "/level 100",
        "/gold 50000",
        "/item 50105 100",
        "/item 101001 1",
        "/item 5400001 1",
    ] {
        client.ok("chat.sendWorld", vargs![1, gm]);
    }

    // [REM-7] Non-TopAnimal items (stackable hero fragment 50105 & arm 101001) must be rejected
    // by `formation.addTopAnimal` & `topanimal.addTopAnimal` without duplicating stacks!
    let bag_before = client.call_rpc("bag.bagInfo", vargs![], false).ret;
    let frag_before = sum_bag_template_count(&bag_before, "heroFrag", 50_105);
    assert_eq!(frag_before, 100);
    let (frag_gid, _) = find_bag_entry_by_tid(&bag_before, "heroFrag", 50_105).expect("50105");
    let (arm_gid, _) = find_bag_entry_by_tid(&bag_before, "arm", 101_001).expect("101001");
    let (ta_gid, _) = find_bag_entry_by_tid(&bag_before, "top_animal", 5_400_001).expect("5400001");

    for (method, bad_gid) in [
        ("formation.addTopAnimal", frag_gid),
        ("topanimal.addTopAnimal", frag_gid),
        ("formation.addTopAnimal", arm_gid),
        ("topanimal.addTopAnimal", arm_gid),
    ] {
        client.err(method, vargs![1, bad_gid], "equip_type_mismatch");
    }
    let bag_after_rej = client.call_rpc("bag.bagInfo", vargs![], false).ret;
    assert_eq!(
        sum_bag_template_count(&bag_after_rej, "heroFrag", 50_105),
        frag_before
    );
    assert_eq!(sum_bag_template_count(&bag_after_rej, "arm", 101_001), 1);

    // Valid TopAnimal equip/unequip must preserve exact count
    client.ok("formation.addTopAnimal", vargs![1, ta_gid]);
    let bag_while_eq = client.call_rpc("bag.bagInfo", vargs![], false).ret;
    assert_eq!(
        sum_bag_template_count(&bag_while_eq, "top_animal", 5_400_001),
        0
    );
    client.ok("formation.removeTopAnimal", vargs![1]);
    let bag_after_unequip = client.call_rpc("bag.bagInfo", vargs![], false).ret;
    assert_eq!(
        sum_bag_template_count(&bag_after_unequip, "top_animal", 5_400_001),
        1
    );

    // [REM-8] `raffle.raffleHot` and `raffle.raffleRed` must reject invalid 2nd-arg counts
    // (-5, 999999, 0, "abc", 1.5, 2^32 + 10) without deducting Gold!
    client.ok_all(&[
        ("raffle.raffleHot", vargs![0]),
        ("raffle.raffleRed", vargs![0]),
    ]);
    let gold_before = client
        .call_rpc("user.getUser", vargs![], false)
        .ret
        .i64("gold_num")
        .unwrap();

    let bad_counts = [
        Value::Int(-5),
        Value::Int(999_999),
        Value::Int(0),
        Value::String("abc".into()),
        Value::Double(1.5),
        Value::Double(((1i64 << 32) + 10) as f64),
    ];
    for method in [
        "raffle.raffleHot",
        "raffle.raffleRed",
        "raffle.multiRaffleHot",
    ] {
        for bad in &bad_counts {
            client.err(method, vargs![0, bad.clone()], "invalid_raffle_num");
        }
    }
    let gold_after = client
        .call_rpc("user.getUser", vargs![], false)
        .ret
        .i64("gold_num")
        .unwrap();
    assert_eq!(gold_after, gold_before);

    drop(client);
    server.shutdown();
}

#[test]
fn strict_tm_treasure_box_full_lifecycle_and_restart_persistence() {
    let dir = TempDirGuard::new("tm_box_lifecycle");
    let dev = "tm_box_e2e_dev";

    {
        let cfg = DaemonConfig::strict_all(dir.path.clone());
        let server = RunningServer::start(cfg).expect("start strict_all server");
        let ticket = strict_auth_guest(server.http_addr, dev);
        let mut client = StrictWireClient::connect(server.tcp_addr);
        client.ok_all(&[
            ("user.login", vargs![ticket.login_map()]),
            ("user.createUser", vargs![1, "TmBoxTester"]),
        ]);

        let uid = client
            .call_rpc("user.getUserBeforLogin", vargs![], false)
            .ret
            .i64("uid")
            .unwrap();
        client.ok_all(&[
            ("user.userLogin", vargs![uid as i32]),
            ("user.getUser", vargs![]),
        ]);

        // 1. Create & enter fresh Lv1 Time Machine character
        client.ok_all(&[
            ("tmUser.createUser", vargs![102]),
            ("tmUser.enter", vargs![]),
        ]);

        // 2. Clearing TM copy stage 100101 MUST drop 19178 (Rương Nguyên Liệu), emit tmBag.update,
        //    and increment Hành Thương fund_exp by +10 (100 -> 110).
        let trader_before = client
            .call_rpc("timeMachineTrader.getInfo", vargs![], false)
            .ret;
        assert_eq!(trader_before.i64("fund_exp"), Some(100));

        client.ok("timeMachineCopy.attack", vargs![1001, 100101]);
        let (pass_ordered, _, pass) = client.call_rpc_with_raw_ordered(
            "timeMachineCopy.pass",
            vargs![1001, 100101],
            None,
            None,
        );
        assert_eq!(pass.err, "ok");
        assert!(
            pass_ordered
                .iter()
                .any(|e| e.callback_name.as_deref() == Some("tmBag.update")),
            "timeMachineCopy.pass must emit tmBag.update push"
        );
        let trader_after = client
            .call_rpc("timeMachineTrader.getInfo", vargs![], false)
            .ret;
        assert_eq!(
            trader_after.i64("fund_exp"),
            Some(110),
            "timeMachineCopy.pass must award +10 Hành Thương fund_exp"
        );

        let tm_bag = client.call_rpc("tmBag.bagInfo", vargs![], false).ret;
        let item_count_19178 = sum_bag_template_count(&tm_bag, "item", 19178);
        assert!(
            item_count_19178 >= 1,
            "TM stage 100101 clear must grant 19178 into tm_profile bag, got {item_count_19178}"
        );

        // 3. Unlock High Fund (`buy_type=23, item_id=30`) and claim slot 1 via alias `traderShop.recvFundReward`
        //    (without `timeMachine` prefix!) -> MUST stay in TM scope and emit `tmBag.update` with `19181 x50`.
        client.ok("tmPay.instantBuy", vargs![tmap! { "pay_type" => "04", "buy_type" => 23, "item_id" => 30, "pay_id" => 30, "extra_data" => tdense![23, 30, 30] }]);

        let (claim_ordered, _, claim) =
            client.call_rpc_with_raw_ordered("traderShop.recvFundReward", vargs![1], None, None);
        assert_eq!(claim.err, "ok");
        assert!(
            claim_ordered
                .iter()
                .any(|e| e.callback_name.as_deref() == Some("tmBag.update")),
            "traderShop.recvFundReward must emit tmBag.update (TM scope, not Main World bag.update)"
        );
        assert!(
            !claim_ordered
                .iter()
                .any(|e| e.callback_name.as_deref() == Some("bag.update")),
            "traderShop.recvFundReward must NOT emit Main World bag.update"
        );

        // 4. Open Rương Thần Binh (box_id=4, 19181) -> consumes 20 (50 -> 30) and grants 400 EXP
        let (open_ordered, _, open) = client.call_rpc_with_raw_ordered(
            "timeMachineTreasureBox.openBox",
            vargs![4],
            None,
            None,
        );
        assert_eq!(open.err, "ok");
        assert!(
            open_ordered
                .iter()
                .any(|e| e.callback_name.as_deref() == Some("tmBag.update")),
            "timeMachineTreasureBox.openBox must emit tmBag.update"
        );

        drop(client);
        server.shutdown();
    }

    // 5. Restart server and verify TM chest count (30) + chest EXP (400) + Hành Thương fund_exp (110) persisted!
    {
        let cfg = DaemonConfig::strict_all(dir.path.clone());
        let server = RunningServer::start(cfg).expect("restart strict_all server");
        let ticket = strict_auth_guest(server.http_addr, dev);
        let mut client = StrictWireClient::connect(server.tcp_addr);
        client.ok("user.login", vargs![ticket.login_map()]);
        let uid = client
            .call_rpc("user.getUserBeforLogin", vargs![], false)
            .ret
            .i64("uid")
            .unwrap();
        client.ok_all(&[
            ("user.userLogin", vargs![uid as i32]),
            ("tmUser.enter", vargs![]),
        ]);

        let box_info = client
            .call_rpc("timeMachineTreasureBox.getInfo", vargs![], false)
            .ret;
        let box4_exp = match box_info {
            Value::Array { dense: ref arr, .. } => arr
                .get(3)
                .and_then(|b| b.get_field("exp"))
                .and_then(Value::as_i64)
                .unwrap_or(0),
            _ => 0,
        };
        assert_eq!(
            box4_exp, 400,
            "Rương Thần Binh EXP must persist across restart"
        );

        let trader_re = client
            .call_rpc("timeMachineTrader.getInfo", vargs![], false)
            .ret;
        assert_eq!(
            trader_re.i64("fund_exp"),
            Some(110),
            "Hành Thương fund_exp must persist across restart"
        );

        let tm_bag_re = client.call_rpc("tmBag.bagInfo", vargs![], false).ret;
        assert_eq!(
            sum_bag_template_count(&tm_bag_re, "item", 19181),
            30,
            "Remaining 30x 19181 must persist across restart"
        );
        assert!(
            sum_bag_template_count(&tm_bag_re, "item", 19178) >= 1,
            "19178 dropped from TM copy must persist across restart"
        );

        drop(client);
        server.shutdown();
    }
}

#[test]
fn strict_mine_world_mine_and_assistant_dota_sweep_e2e() {
    let dir = TempDirGuard::new("mine_world_mine_e2e");
    let dev = "mine_e2e_dev_001";

    // Session 1: full mine.* + worldMine.* lifecycle + Assistant Dota sweep check
    {
        let cfg = DaemonConfig::strict_all(dir.path.clone());
        let server = RunningServer::start(cfg).expect("start strict_all server");
        let ticket = strict_auth_guest(server.http_addr, dev);
        let mut client = StrictWireClient::connect(server.tcp_addr);
        client.ok_all(&[
            ("user.login", vargs![ticket.login_map()]),
            ("user.createUser", vargs![1, "MineTester"]),
        ]);
        let uid = client
            .call_rpc("user.getUserBeforLogin", vargs![], false)
            .ret
            .i64("uid")
            .unwrap();
        client.ok("user.userLogin", vargs![uid as i32]);

        // 1. mine.attack -> dense array page info with all 16 required Lua fields
        let atk = client.ok("mine.attack", vargs![1001, 3, 0]);
        assert_eq!(atk.str_f("ret"), Some("ok"));
        assert!(
            matches!(atk.get_field("battleRecord"), Some(Value::ByteArray(b)) if !b.is_empty())
        );

        let page_info = client
            .call_rpc("mine.getPageInfo", vargs![tdense![1001]], false)
            .ret;
        let page_1001 = page_info
            .get_field("1001")
            .expect("page 1001 present in mine.getPageInfo");
        let dense_slots = match page_1001 {
            Value::Array { dense, assoc } => {
                assert!(
                    assoc.is_empty(),
                    "mine.getPageInfo page list must be dense, not assoc"
                );
                dense
            }
            other => panic!("expected dense array for page 1001, got {other:?}"),
        };
        assert_eq!(
            dense_slots.len(),
            1,
            "occupied mine must appear in dense array"
        );
        let slot = &dense_slots[0];
        assert_eq!(slot.i64("uid"), Some(uid));
        assert!(
            slot.str_f("pid").is_some_and(|s| !s.is_empty()),
            "string pid matching user.getUser required by Lua Util.isMeBySidAndPid"
        );
        assert!(slot.i64("guild_id").is_some(), "guild_id required by Lua");
        assert!(
            slot.str_f("guild").is_some(),
            "guild string required by Lua"
        );
        assert!(slot.i64("guild_icon").is_some(), "guild_icon required");
        assert!(slot.i64("bonus").is_some(), "bonus required by Lua math");
        assert!(slot.i64("quality").is_some(), "quality required");
        assert!(slot.i64("dress_id").is_some(), "dress_id required");

        // 2. mine.quickSearch preserves occupied mine on page 1001 (tid=5 exists on page 1001 pos 2)
        let qs = client.call_rpc("mine.quickSearch", vargs![1, 5], false).ret;
        let qs_p1001 = qs.get_field("pageInfo").and_then(|v| v.get_field("1001"));
        assert!(
            matches!(qs_p1001, Some(Value::Array { dense, .. }) if dense.len() == 1),
            "mine.quickSearch must preserve occupied mines instead of wiping with []"
        );

        // 3. mine.extend up to authentic mine.db longer_limit=2, 3rd returns extend_limit
        for _ in 0..2 {
            let ext = client.call_rpc("mine.extend", vargs![1001, 3], false).ret;
            assert_eq!(ext.str_f("ret"), Some("ok"));
        }
        let ext3 = client.call_rpc("mine.extend", vargs![1001, 3], false).ret;
        assert_eq!(
            ext3.str_f("ret"),
            Some("extend_limit"),
            "3rd extend must be rejected by authentic longer_limit=2"
        );

        // 4. mine.openTech persists
        client.ok("mine.openTech", vargs![1]);

        // 5. worldMine.* full lifecycle
        let wm_info = client.call_rpc("worldMine.getMyInfo", vargs![], false).ret;
        assert_eq!(wm_info.i64("teamId"), Some(1));
        let wm_atk = client.ok("worldMine.attack", vargs![1001, 2, 1, 0]);
        assert_eq!(wm_atk.str_f("ret"), Some("ok"));
        let wm_page = client
            .call_rpc("worldMine.getPageInfo", vargs![tdense![1001]], false)
            .ret;
        let wm_slots = match wm_page.get_field("1001") {
            Some(Value::Array { dense, .. }) => dense,
            other => panic!("expected dense array for worldMine page 1001, got {other:?}"),
        };
        assert_eq!(wm_slots.len(), 1);
        assert!(
            wm_slots[0].get_field("va_extra").is_some(),
            "worldMine slot must carry va_extra"
        );

        // 5b. friend.addFriend -> friend.getFriendInfo (regression guard against world lock deadlock & split-brain)
        client.ok("friend.addFriend", vargs![99999]);
        let fi = client.ok("friend.getFriendInfo", vargs![]);
        assert!(
            matches!(fi.get_field("friendList"), Some(Value::Array { dense, .. }) if dense.len() == 1),
            "friend.getFriendInfo must read back persisted friend without deadlocking"
        );

        // 6. Assistant Dota sweep must reject nothing_to_sweep (no free reward)
        let bad_sweep = client.call_rpc("dota.sweepNormalByAssistant", vargs![2], false);
        assert_ne!(
            bad_sweep.err, "ok",
            "dota.sweepNormalByAssistant must not grant free rewards when nothing_to_sweep"
        );

        drop(client);
        server.shutdown();
    }

    // Session 2: restart and verify persistence + endCapture anti-exploit
    {
        let cfg = DaemonConfig::strict_all(dir.path.clone());
        let server = RunningServer::start(cfg).expect("restart strict_all server");
        let ticket = strict_auth_guest(server.http_addr, dev);
        let mut client = StrictWireClient::connect(server.tcp_addr);
        client.ok("user.login", vargs![ticket.login_map()]);
        let uid = client
            .call_rpc("user.getUserBeforLogin", vargs![], false)
            .ret
            .i64("uid")
            .unwrap();
        client.ok("user.userLogin", vargs![uid as i32]);

        let self_info = client.call_rpc("mine.getSelfInfo", vargs![], false).ret;
        let self_arr = match self_info.get_field("selfInfo") {
            Some(Value::Array { dense, .. }) => dense,
            other => panic!("expected dense selfInfo, got {other:?}"),
        };
        assert_eq!(
            self_arr.len(),
            1,
            "occupied mine must persist across restart"
        );
        assert_eq!(self_arr[0].i64("extend_num"), Some(2));

        let tech = client.call_rpc("mine.getTechInfo", vargs![], false).ret;
        assert!(
            matches!(tech.get_field("opened_tech"), Some(Value::Array { dense, .. }) if dense.len() == 1),
            "opened_tech must persist across restart"
        );

        // endCapture succeeds once, second call on empty slot returns not_owner
        let end1 = client
            .call_rpc("mine.endCapture", vargs![1001, 3], false)
            .ret;
        assert_eq!(end1.str_f("ret"), Some("ok"));
        let end2 = client
            .call_rpc("mine.endCapture", vargs![1001, 3], false)
            .ret;
        assert_eq!(
            end2.str_f("ret"),
            Some("not_owner"),
            "second endCapture on empty slot must not grant infinite silver"
        );

        // worldMine capture also persisted across restart and can endCapture cleanly
        let wm_end = client
            .call_rpc("worldMine.endCapture", vargs![1001, 2], false)
            .ret;
        assert_eq!(wm_end.str_f("ret"), Some("ok"));

        drop(client);
        server.shutdown();
    }
}

#[test]
fn strict_rotating_events_stateful_and_restart_e2e() {
    let dir = TempDirGuard::new("strict_rotating_events_wave_b");
    let dev = "strict_rot_wave_b_dev";

    // Session 1: exercise all 11+ rotating events, verify read-back & duplicate-claim guards
    {
        let cfg = DaemonConfig::strict_all(dir.path.clone());
        let server = RunningServer::start(cfg).expect("start strict_all server");
        let (mut client, _uid, _) = wave2_login_and_enter(
            server.http_addr,
            server.tcp_addr,
            dev,
            1,
            "EventTestWaveB",
            None,
        );
        client.gms(&["/item 19901 20"]);
        let _ = client.drain_pushes();

        // 1. activity9Years: claim -> getInfo read-back -> duplicate guard + missing 8 RPCs
        client.claim_once("activity9Years.recvLoginReward", vargs![1]);
        client.ok_all(&[
            ("activity9Years.makeCake", vargs![2]),
            ("activity9Years.openCakeBag", vargs![1]),
        ]);
        client.claim_once("activity9Years.recvBook", vargs![1]);
        client.ok_all(&[
            ("activity9Years.recvLuckyScoreReward", vargs![1]),
            ("activity9Years.recvCardBoxReward", vargs![1]),
            ("activity9Years.recvUnLimitBoxReward", vargs![1]),
            ("activity9Years.useVoucher", vargs![1]),
            ("activity9Years.luckyLottery", vargs![1]),
        ]);
        let bag_st = client
            .call_rpc("activity9Years.getCakeBagStatus", vargs![], false)
            .ret;
        assert_eq!(bag_st.i64("get_num"), Some(1));
        let score_st = client
            .call_rpc("activity9Years.getCakeScoreInfo", vargs![], false)
            .ret;
        assert_eq!(score_st.i64("personal_score"), Some(20));
        client.ok("activity9Years.getRankList", vargs![]);

        // 2. activityDailyFundDraw: getSignInfo + sign + buyLotteryTicket + chooseGridItem + lottery + receiveFund
        client.claim_once("activityDailyFundDraw.sign", vargs![1]);
        let sign_info = client
            .call_rpc("activityDailyFundDraw.getSignInfo", vargs![], false)
            .ret;
        assert_eq!(sign_info.i64("principal_rebate"), Some(100));
        client.ok_all(&[
            ("activityDailyFundDraw.buyLotteryTicket", vargs![5]),
            ("activityDailyFundDraw.chooseGridItem", vargs![1, 2]),
        ]);
        let lot = client.ok("activityDailyFundDraw.lottery", vargs![]);
        assert_eq!(lot.i64("lottery_ticket_num"), Some(4));
        assert_eq!(lot.i64("cur_floor"), Some(2));
        client.ok_all(&[
            ("activityDailyFundDraw.getPoolInfo", vargs![]),
            ("activityDailyFundDraw.getChargeInfo", vargs![]),
            ("activityDailyFundDraw.useVoucher", vargs![1]),
        ]);
        client.claim_once("activityDailyFundDraw.receiveFund", vargs![]);

        // 3. activityHeroesTreasure: setUltimatePrize + open + quickOpen + nextLayer + resetLayer + task/recharge
        client.ok("activityHeroesTreasure.setUltimatePrize", vargs![3]);
        client.claim_once(
            "activityHeroesTreasure.openTreasureChestByGold",
            vargs![1, 2],
        );
        client.ok(
            "activityHeroesTreasure.quickOpenTreasureChest",
            vargs![1, 2],
        );
        client.claim_once("activityHeroesTreasure.receiveTaskRewards", vargs![1]);
        client.ok("activityHeroesTreasure.nextLayer", vargs![]);
        let ht_info = client
            .call_rpc("activityHeroesTreasure.getInfo", vargs![], false)
            .ret;
        assert_eq!(ht_info.i64("layer_id"), Some(2));
        assert_eq!(ht_info.i64("ultimate_prize_idx"), Some(3));
        client.ok("activityHeroesTreasure.resetLayer", vargs![]);

        // 4. activitySecretEdict
        client.claim_once("activitySecretEdict.sign", vargs![1]);
        client.ok("activitySecretEdict.useVoucher", vargs![1]);
        let se_info = client
            .call_rpc("activitySecretEdict.getInfo", vargs![], false)
            .ret;
        assert_eq!(se_info.i64("score"), Some(40));
        assert_eq!(se_info.i64("gift_buy_count"), Some(1));

        // 5. activityPowerWheel (7 missing RPCs)
        client.ok_all(&[
            ("activityPowerWheel.enterRoom", vargs![]),
            ("activityPowerWheel.buyToken", vargs![5]),
            ("activityPowerWheel.singleWheel", vargs![1]),
            ("activityPowerWheel.multiWheel", vargs![1]),
        ]);
        client.claim_once("activityPowerWheel.exchangeBox", vargs![0, 0]);
        client.ok_methods(&[
            "activityPowerWheel.getRankInfo",
            "activityPowerWheel.leaveRoom",
        ]);
        let pw_info = client
            .call_rpc("activityPowerWheel.getInfo", vargs![], false)
            .ret;
        assert_eq!(pw_info.i64("integral_total"), Some(110));

        // 6. activityRechargeDouble, activityRechargeGift, activityDoubleGift, activityLimit
        client.claim_once_all(&[
            ("activityRechargeDouble.receiveReward", vargs![1]),
            ("activityRechargeGift.receiveRechargeGift", vargs![1]),
            ("activityDoubleGift.useVoucher", vargs![1]),
        ]);
        client.ok("activityLimit.addNum", vargs![1, 3]);
        client.claim_once("activityLimit.getReward", vargs![1]);

        // 7. 7 Festival / Mini Rotating Events
        client.ok_all(&[
            ("activityFestivalFireworks.exchangeFireworks", vargs![1, 2]),
            ("activityFestivalFireworks.setFireworks", vargs![1, 1]),
            ("activityFestivalFireworks.receiveFireworksReward", vargs![]),
            ("activityFestivalFireworks.seekFireworks", vargs![]),
        ]);
        let fw_info = client
            .call_rpc("activityFestivalFireworks.getInfo", vargs![], false)
            .ret;
        assert_eq!(fw_info.i64("recv_times"), Some(1));

        client.ok("newYearGift.enter", vargs![]);
        client.claim_once_all(&[
            ("newYearGift.getBoxReward", vargs![1]),
            ("newYearGift.newYearGiftCode", vargs!["NY2026"]),
        ]);
        client.ok_all(&[
            ("newYearGift.leave", vargs![]),
            ("activityFestivalValentine.singleBuy", vargs![1]),
            ("activityFestivalValentine.multiBuy", vargs![1]),
        ]);
        client.claim_once("activityFestivalValentine.receiveBoxReward", vargs![1]);
        let val_info = client
            .call_rpc("activityFestivalValentine.getInfo", vargs![], false)
            .ret;
        assert_eq!(val_info.i64("point"), Some(110));

        client.ok_all(&[
            ("festivalYuanXiao.make", vargs![1, 1, 2]),
            ("festivalYuanXiao.buy", vargs![1, 1]),
        ]);
        client.claim_once_all(&[
            ("festivalYuanXiao.receiveBox", vargs![0]),
            ("festivalYuanXiao.receiveRecharge", vargs![1]),
        ]);
        client.ok("festivalYuanXiao.getMsg", vargs![]);
        let yx_info = client
            .call_rpc("festivalYuanXiao.getInfo", vargs![], false)
            .ret;
        assert_eq!(yx_info.i64("point"), Some(20));

        client.ok("activityHeroGift.enter", vargs![]);
        client.claim_once("activityHeroGift.receiveGift", vargs![1]);
        client.ok_all(&[
            ("activityHeroGift.leave", vargs![]),
            ("activityJigsaw.giveLove", vargs![1]),
        ]);
        client.claim_once_all(&[
            ("activityJigsaw.openLetter", vargs![2]),
            ("activityJigsaw.recieveReward", vargs![1]),
        ]);
        let jig_info = client
            .call_rpc("activityJigsaw.getInfo", vargs![], false)
            .ret;
        assert_eq!(jig_info.i64("love"), Some(1));
        assert_eq!(jig_info.i64("lettreId"), Some(2));

        client.ok("activityRareTreasure.generatePool", vargs![]);
        client.claim_once_all(&[
            ("activityRareTreasure.receiveReward", vargs![1]),
            ("activityRareTreasure.exchangeByRecharge", vargs![1]),
        ]);
        client.ok("activityRareTreasure.getRecord", vargs![]);
        let rt_info = client
            .call_rpc("activityRareTreasure.getInfo", vargs![], false)
            .ret;
        assert_eq!(rt_info.get_field("pool_generate"), Some(&Value::Bool(true)));
        client.ok("activityRareTreasure.reset", vargs![]);

        // 8. Remaining rotating event duplicate-claim guard + getInfo read-back
        client.claim_once("activitytask.recieveReward", vargs![1]);
        client.ok("activitytask.getInfo", vargs![]);
        client.claim_once("activitySignInJoy.sign", vargs![1]);

        drop(client);
        server.shutdown();
    }

    // Session 2: restart server on same DB and confirm full WAL persistence + duplicate guards
    {
        let cfg = DaemonConfig::strict_all(dir.path.clone());
        let server = RunningServer::start(cfg).expect("restart strict_all server");
        let ticket = strict_auth_guest(server.http_addr, dev);
        let mut client = StrictWireClient::connect(server.tcp_addr);
        client.ok("user.login", vargs![ticket.login_map()]);
        let uid = client
            .call_rpc("user.getUserBeforLogin", vargs![], false)
            .ret
            .i64("uid")
            .unwrap();
        client.ok("user.userLogin", vargs![uid as i32]);

        assert_eq!(
            client
                .call_rpc("activity9Years.getCakeScoreInfo", vargs![], false)
                .ret
                .i64("personal_score"),
            Some(20)
        );
        client.fail("activity9Years.recvLoginReward", vargs![1]);
        assert_eq!(
            client
                .call_rpc("activityDailyFundDraw.getInfo", vargs![], false)
                .ret
                .i64("lottery_ticket_num"),
            Some(4)
        );
        assert_eq!(
            client
                .call_rpc("activityHeroesTreasure.getInfo", vargs![], false)
                .ret
                .i64("layer_id"),
            Some(2)
        );
        assert_eq!(
            client
                .call_rpc("activityPowerWheel.getInfo", vargs![], false)
                .ret
                .i64("integral_total"),
            Some(110)
        );
        assert_eq!(
            client
                .call_rpc("activityFestivalFireworks.getInfo", vargs![], false)
                .ret
                .i64("recv_times"),
            Some(1)
        );
        assert_eq!(
            client
                .call_rpc("activityFestivalValentine.getInfo", vargs![], false)
                .ret
                .i64("point"),
            Some(110)
        );
        assert_eq!(
            client
                .call_rpc("festivalYuanXiao.getInfo", vargs![], false)
                .ret
                .i64("point"),
            Some(20)
        );
        assert_eq!(
            client
                .call_rpc("activityJigsaw.getInfo", vargs![], false)
                .ret
                .i64("lettreId"),
            Some(2)
        );
        client.fail("activityHeroGift.receiveGift", vargs![1]);
        client.fail("activitytask.recieveReward", vargs![1]);

        drop(client);
        server.shutdown();
    }
}

#[test]
fn audit_nine_engines_cold_restart_and_currency_atomicity() {
    let dir = TempDirGuard::new("audit_9_engines_cold");
    let dev = "dev-audit-9-engines-001";

    // Phase 1: Verify zero-balance currency atomicity + mutate all 9 newly persisted engines.
    {
        let mut cfg = DaemonConfig::strict_all(dir.path.clone());
        cfg.starter.gold = 0;
        cfg.starter.gold_bind = 0;
        cfg.starter.copper = 0;
        let server = RunningServer::start(cfg).expect("start strict_all server");
        let ticket = strict_auth_guest(server.http_addr, dev);
        let mut client = StrictWireClient::connect(server.tcp_addr);
        client.ok_all(&[
            ("user.login", vargs![ticket.login_map()]),
            ("user.createUser", vargs![1, "Audit9"]),
        ]);
        let uid = client
            .call_rpc("user.getUserBeforLogin", vargs![], false)
            .ret
            .i64("uid")
            .unwrap();
        client.ok("user.userLogin", vargs![uid as i32]);

        // 1. Axis 4 Atomicity: with 0 Gold & 0 Copper, paid RPCs MUST reject with insufficient_currency!
        assert!(
            client
                .call_rpc("exploreSoul.call", vec![Value::Int(4)], false)
                .err
                .contains("insufficient_currency"),
            "exploreSoul.call must reject with insufficient_currency when Gold < 200"
        );
        assert!(
            client
                .call_rpc("starSoul.resetStarSoul", vec![], false)
                .err
                .contains("insufficient_currency"),
            "starSoul.resetStarSoul must reject with insufficient_currency when Gold < 200"
        );
        assert!(
            client
                .call_rpc("dress.reinforceOneKey", vec![Value::Int(1)], false)
                .err
                .contains("insufficient_currency"),
            "dress.reinforceOneKey must reject with insufficient_currency when Copper < 50000"
        );

        // Grant level + Gold + Copper via GM commands to mutate all 9 engines.
        client.gms(&["/level 80", "/gold 50000", "/silver 500000"]);

        // Now paid RPCs succeed with sufficient currency:
        client.ok_all(&[
            ("starSoul.resetStarSoul", vargs![]),
            ("exploreSoul.call", vargs![4]),
            ("dress.reinforceOneKey", vargs![1]),
        ]);

        // Engine 1: Discover (Diệt Phỉ) — attack mob in city 1 + verify progress
        client.ok("discover.attack", vargs![1]);
        let disc_before = client.ok("discover.getDiscover", vargs![1]);
        let atk_times_before = disc_before.i64("attack_times").unwrap_or(0);
        assert!(
            atk_times_before >= 1,
            "discover attack_times must increment: {:?}",
            disc_before
        );

        // Engine 2: BabelTower (Tháp Ma Hồn)
        client.ok("babeltower.buyAtkNum", vargs![1]);

        // Engine 3 & 4: DailyCopy (Base + TM)
        client.ok_all(&[
            ("acopy.buyAtkNum", vargs![1, 1]),
            ("tmAcopy.buyAtkNum", vargs![1, 1]),
        ]);

        // Engine 5: AwakeCopy
        client.ok("awakeCopy.buyNum", vargs![1]);

        // Engine 6: WorldBossAndRebel
        client.ok("rebel.buyRebelAtkNum", vargs![2]);

        // Engine 7: DevilCopy
        client.ok("devilCopy.buyAttackTimes", vargs![1]);

        // Engine 8: SoaringCopy
        client.ok("soaringCopy.buyAttackTimes", vargs![1]);

        // Engine 9: SecondaryRaffleHub (godarmRaffle)
        client.ok("godarmRaffle.singleRaffle", vargs![]);

        drop(client);
        server.shutdown();
    }

    // Phase 2: Cold restart from disk and verify ALL 9 engines survived!
    {
        let cfg = DaemonConfig::strict_all(dir.path.clone());
        let server = RunningServer::start(cfg).expect("restart strict_all server");
        let ticket = strict_auth_guest(server.http_addr, dev);
        let mut client = StrictWireClient::connect(server.tcp_addr);
        client.ok("user.login", vargs![ticket.login_map()]);
        let uid = client
            .call_rpc("user.getUserBeforLogin", vargs![], false)
            .ret
            .i64("uid")
            .unwrap();
        client.ok("user.userLogin", vargs![uid as i32]);

        // 1. Discover survived cold restart
        let disc_after = client.ok("discover.getDiscover", vargs![1]);
        assert!(
            disc_after.i64("attack_times").unwrap_or(0) >= 1,
            "Discover progress must survive cold restart: {:?}",
            disc_after
        );

        // 2. BabelTower survived cold restart
        let babel = client.ok("babeltower.getBabeltowerInfo", vargs![]);
        assert_eq!(
            babel.i64("buy_attack_num"),
            Some(1),
            "BabelTower buy_attack_num must survive cold restart: {:?}",
            babel
        );

        // 3 & 4. DailyCopy (Base + TM) survived cold restart
        let dc_base = client.ok("acopy.getCopyList", vargs![]);
        assert_eq!(
            dc_base
                .get_field("copy")
                .and_then(|c| c.get_field("1"))
                .and_then(|v| v.get_field("buy_num"))
                .and_then(Value::as_i64),
            Some(1),
            "DailyCopy buy_num must survive cold restart: {:?}",
            dc_base
        );
        let dc_tm = client.ok("tmAcopy.getCopyList", vargs![]);
        assert_eq!(
            dc_tm
                .get_field("copy")
                .and_then(|c| c.get_field("1"))
                .and_then(|v| v.get_field("buy_num"))
                .and_then(Value::as_i64),
            Some(1),
            "TM DailyCopy buy_num must survive cold restart: {:?}",
            dc_tm
        );

        // 5. AwakeCopy survived cold restart
        let awake = client.ok("awakeCopy.getInfo", vargs![]);
        assert_eq!(
            awake.i64("buy_num"),
            Some(1),
            "AwakeCopy buy_num must survive cold restart: {:?}",
            awake
        );

        // 6. WorldBossAndRebel survived cold restart
        let rebel = client.ok("rebel.getRebelInfo", vargs![]);
        assert!(
            rebel.i64("atk_count").unwrap_or(0) >= 12,
            "Rebel atk_count must survive cold restart: {:?}",
            rebel
        );

        // 7. DevilCopy survived cold restart
        let devil = client.ok("devilCopy.getInfo", vargs![]);
        assert_eq!(
            devil.i64("buy_num"),
            Some(1),
            "DevilCopy buy_num must survive cold restart: {:?}",
            devil
        );

        // 8. SoaringCopy survived cold restart
        let soaring = client.ok("soaringCopy.getInfo", vargs![]);
        assert_eq!(
            soaring.i64("buy_num"),
            Some(1),
            "SoaringCopy buy_num must survive cold restart: {:?}",
            soaring
        );

        // 9. SecondaryRaffleHub survived cold restart
        let godarm = client.ok("godarmRaffle.getInfo", vargs![]);
        assert_eq!(
            godarm.i64("godarm_raffle_num"),
            Some(1),
            "SecondaryRaffleHub godarm_raffle_num must survive cold restart: {:?}",
            godarm
        );

        drop(client);
        server.shutdown();
    }
}

#[test]
fn live_bot_6_reports_all_5_critical_deliverables_strict_e2e() {
    let (_tmp, _cfg, server) = boot_strict("live_bot_6_reports_strict_e2e");
    let ticket = strict_auth_account(server.http_addr, "fixer3_bot_audit", "TamQuoc@2026");

    let mut client = StrictWireClient::connect(server.tcp_addr);
    client.ok("user.login", vargs![ticket.login_map()]);
    client.ok_str("user.createUser", vargs![1, "Fixer3Audit"], "ok");
    let before = client.ok("user.getUserBeforLogin", vargs![]);
    let uid = before.i64("uid").expect("uid") as u64;
    client.ok_str("user.userLogin", vargs![uid as i32], "ok");
    let u0 = client.ok("user.getUser", vargs![]);
    assert_eq!(u0.i64("level"), Some(10));

    // Deliverable 1: generalBook & job default level=0 (+0 phantom LC), switch 163 locked at Lv10
    let gb = client.ok("generalBook.getInfo", vargs![]);
    for bid in ["1", "2", "3"] {
        assert_eq!(
            gb.get_field(bid).and_then(|b| b.i64("level")),
            Some(0),
            "generalBook {bid} must default to level=0"
        );
    }
    let jb = client.ok("job.getInfo", vargs![]);
    assert_eq!(jb.i64("job"), Some(1));
    assert_eq!(jb.i64("level"), Some(0));
    assert_eq!(jb.i64("name"), Some(1));

    let sw10 = client.ok("switchfunc.getSwitch", vargs![]);
    let Value::Array {
        dense: sw10_arr, ..
    } = sw10
    else {
        panic!("switchfunc.getSwitch must return dense array");
    };
    assert!(
        !sw10_arr.iter().any(|v| v.as_i64() == Some(163)),
        "switch 163 must NOT be unlocked at Lv10"
    );

    // Deliverable 2: Welcome mail template_id == 0, ReconnectProxy loginHash reuse, and guild.getMemberInfo
    let mails = client.ok("mail.getMailBoxList", vargs![0, 20, "true"]);
    if let Some(Value::Array { dense: list, .. }) = mails.get_field("list") {
        if let Some(first_mail) = list.first() {
            assert_eq!(
                first_mail.i64("template_id"),
                Some(0),
                "welcome mail template_id must be 0 instead of 1 ('Bảo Vật Bị Đoạt')"
            );
        }
    }

    // ReconnectProxy: reconnect on a new TCP socket using the exact same valid loginHash after userLogin
    let mut reconn = StrictWireClient::connect(server.tcp_addr);
    reconn.ok("user.login", vargs![ticket.login_map()]);
    reconn.ok_str("user.userLogin", vargs![uid as i32], "ok");
    drop(reconn);

    // Before creating a guild -> "not_In_Guild"; after guild.createGuild -> real member map!
    let gm_before = client.ok("guild.getMemberInfo", vargs![uid as i32]);
    assert_eq!(gm_before.as_str(), Some("not_In_Guild"));
    let cg_res = client.ok(
        "guild.createGuild",
        vargs!["LongHo", 0, "Khẩu hiệu", "Thông báo", ""],
    );
    assert_eq!(cg_res.str_f("ret"), Some("ok"));
    let gm_after = client.ok("guild.getMemberInfo", vargs![uid as i32]);
    assert!(
        gm_after
            .get_field("guild_id")
            .and_then(Value::as_i64)
            .unwrap_or(0)
            > 0,
        "guild.getMemberInfo must return member map after guild.createGuild, got: {:?}",
        gm_after
    );
    let u_guild = client.ok("user.getUser", vargs![]);
    assert!(u_guild.i64("guild_id").unwrap_or(0) > 0);

    // Level up Main World to 120 -> switch 163 unlocks & Protagonist hero level syncs to 120
    client.ok("chat.sendWorld", vargs![1, "/level 120"]);
    let sw120 = client.ok("switchfunc.getSwitch", vargs![]);
    if let Value::Array {
        dense: sw120_arr, ..
    } = sw120
    {
        assert!(
            sw120_arr.iter().any(|v| v.as_i64() == Some(163)),
            "switch 163 must unlock at Lv120 (>= Lv115)"
        );
    }
    let pos120 = client.ok("formation.getPositionInfo", vargs![]);
    let protag_lv = pos120.get_field("allHeros").and_then(|ah| match ah {
        Value::Object(m) => m
            .iter()
            .map(|(_, v)| v)
            .find(|h| h.i64("htid") == Some(1))
            .and_then(|h| h.i64("level")),
        Value::Array { assoc, .. } => assoc
            .iter()
            .map(|(_, h)| h)
            .find(|h| h.i64("htid") == Some(1))
            .and_then(|h| h.i64("level")),
        _ => None,
    });
    assert_eq!(
        protag_lv,
        Some(120),
        "Main World protagonist hero level must sync to 120"
    );

    // Enter Time Machine, create TM character, run `chat.sendWorld` `/level 88` while in TM session!
    client.ok_str("tmUser.createUser", vargs![1, 109], "ok");
    let tm_enter = client.ok("tmUser.enter", vargs![]);
    assert_eq!(tm_enter.i64("level"), Some(1));
    client.ok("chat.sendWorld", vargs![1, "/level 88"]);
    let tm_u88 = client.ok("tmUser.getUser", vargs![]);
    assert_eq!(
        tm_u88.i64("level"),
        Some(88),
        "active TM session chat.sendWorld /level 88 must update TM profile"
    );
    // Return to Main World (`user.getUser` resets session.is_tm = false) and verify Main World stayed Lv120!
    let main_u120 = client.ok("user.getUser", vargs![]);
    assert_eq!(
        main_u120.i64("level"),
        Some(120),
        "Main World level must remain 120"
    );

    // Deliverable 3: forge.toRedArm vs forge.toGoldArm, ploy.getInfo (`slots` + `slot`), soulGeneral.getInfo (`current_id` 1..=5)
    let bag = client.ok("bag.bagInfo", vargs![]);
    let arm_item_id = bag
        .get_field("arm")
        .and_then(|arm_bag| match arm_bag {
            Value::Object(m) => m
                .iter()
                .map(|(_, v)| v)
                .next()
                .and_then(|it| it.i64("item_id")),
            Value::Array { assoc, .. } => assoc.first().and_then(|(_, it)| it.i64("item_id")),
            _ => None,
        })
        .expect("starter arm item_id");
    client.ok_str("forge.toRedArm", vargs![arm_item_id as i32], "ok");
    let bag_after_red = client.ok("bag.bagInfo", vargs![]);
    let arm_va = bag_after_red
        .get_field("arm")
        .and_then(|arm_bag| match arm_bag {
            Value::Object(m) => m
                .iter()
                .map(|(_, v)| v)
                .find(|it| it.i64("item_id") == Some(arm_item_id)),
            Value::Array { assoc, .. } => assoc
                .iter()
                .map(|(_, it)| it)
                .find(|it| it.i64("item_id") == Some(arm_item_id)),
            _ => None,
        })
        .and_then(|it| it.get_field("va_item_text"))
        .expect("arm va_item_text");
    assert_eq!(arm_va.i64("red_rank"), Some(1));
    assert_eq!(arm_va.i64("red_level"), Some(1));
    assert_ne!(
        arm_va.i64("gold_rank"),
        Some(1),
        "forge.toRedArm must NOT mutate gold_rank"
    );

    let ploy = client.ok("ploy.getInfo", vargs![]);
    assert!(
        ploy.get_field("slot").is_some(),
        "ploy.getInfo must include slot"
    );
    assert!(
        ploy.get_field("slots")
            .and_then(|s| s.get_field("1"))
            .is_some(),
        "ploy.getInfo must include slots['1']"
    );

    let sg = client.ok("soulGeneral.getInfo", vargs![]);
    let cid = sg.i64("current_id").unwrap_or(0);
    assert!(
        (1..=5).contains(&cid),
        "soulGeneral.getInfo current_id must be in 1..=5, got {cid}"
    );
    let sg_ref = client.ok("soulGeneral.refresh", vargs![]);
    let new_cid = sg_ref.i64("newId").unwrap_or(0);
    assert!((1..=5).contains(&new_cid));

    // Deliverable 4: OpenCarnival pure day-table schema, VNG singleRecharge tiers, DoubleGift, ActivityBack, EnvelopRain, & 8 Event RPCs
    for (oc_m, expected_day) in [
        ("opencarnival.getOpenAchieve", "7"),
        ("opencarnivaltwo.getOpenAchieve", "7"),
        ("opencarnivalthree.getOpenAchieve", "16"),
    ] {
        let oc = client.ok(oc_m, vargs![]);
        assert!(
            oc.get_field("day").is_none(),
            "{oc_m} must NOT contain flat scalar 'day'"
        );
        assert!(
            oc.get_field("active_point").is_none(),
            "{oc_m} must NOT contain flat scalar 'active_point'"
        );
        assert!(
            oc.get_field("ret").is_none(),
            "{oc_m} must NOT contain flat scalar 'ret'"
        );
        assert!(
            oc.get_field("1")
                .and_then(|d| d.get_field("active_one"))
                .is_some(),
            "{oc_m} day '1' must be a table with active_one"
        );
        assert!(
            oc.get_field(expected_day).is_some(),
            "{oc_m} must contain day {expected_day}"
        );
    }

    let sr = client.ok("activitySingleRecharge.getInfo", vargs![]);
    for tier in [
        "6", "8", "20", "30", "40", "80", "98", "198", "200", "328", "400", "600", "648", "2000",
    ] {
        assert!(
            sr.get_field(tier).is_some(),
            "singleRecharge missing tier {tier}"
        );
    }

    let dg = client.ok("activityDoubleGift.getInfo", vargs![]);
    assert_eq!(dg.i64("total_score"), Some(0));
    assert!(dg.get_field("gift_data").is_some());

    let ab = client.ok("activityBack.getInfo", vargs![]);
    assert_eq!(ab.get_field("ret"), Some(&Value::Bool(false)));
    assert!(ab.get_field("backData").is_some());

    let er = client.ok("envelopRain.getInfo", vargs![]);
    assert!(matches!(er, Value::Bool(_)));

    for ev_rpc in [
        "festivalActivity.getInfo",
        "activityAnniversary6Boss.getInfo",
        "activityDream.getInfo",
        "activityHunShiXiLianAct.getInfo",
        "activityCounsellorXiLian.getInfo",
        "activityRechargeGiftDraw.getInfo",
        "activityActiveCelebration.getInfo",
        "activityTopAnimalRecharge.getInfo",
    ] {
        let _ = client.ok(ev_rpc, vargs![]);
    }

    // Deliverable 5: All 38 Special Copy / World / PvP / Cross-Server / Lv200 RPCs + worldarena / worldperson / unify DTOs
    let wa = client.ok("worldarena.getWorldArenaInfo", vargs![]);
    for tf in [
        "signup_bgn_time",
        "signup_end_time",
        "signup_time",
        "attack_bgn_time",
        "attack_end_time",
        "period_bgn_time",
        "period_end_time",
    ] {
        assert!(
            wa.get_field(tf).is_some(),
            "worldarena.getWorldArenaInfo missing {tf}"
        );
    }

    let wp = client.ok("worldperson.getInfo", vargs![]);
    assert_eq!(wp.str_f("stage"), Some("attack"));
    assert!(wp.get_field("enemies").is_some());
    assert!(wp.get_field("fetch_win_reward_info").is_some());

    let uf = client.ok("unify.getInfo", vargs![]);
    assert_eq!(uf.i64("country_id"), Some(1));
    assert_eq!(
        uf.get_field("country_battle_occupy_score_arr")
            .and_then(|m| m.i64("1")),
        Some(0)
    );
    assert_eq!(
        uf.get_field("country_battle_occupy_score_arr")
            .and_then(|m| m.i64("2")),
        Some(0)
    );

    let all_38_rpcs: &[(&str, Vec<Value>)] = &[
        ("pillCopy.getBaseInfo", vec![]),
        ("pillCopy.getCopy", vec![Value::Int(1)]),
        ("darkGoldCopy.getBaseInfo", vec![]),
        ("darkGoldCopy.getCopy", vec![Value::Int(1)]),
        ("jointSkillCopy.getBaseInfo", vec![]),
        ("jointSkillCopy.getCopy", vec![Value::Int(1)]),
        ("statueCopy.getBaseInfo", vec![]),
        ("statueCopy.getCopy", vec![Value::Int(1)]),
        ("heroLegendCopy.getCopy", vec![Value::Int(1)]),
        ("kingRoad.getStronghInfo", vec![Value::Int(1)]),
        ("activityMonsterNian.getStronghInfo", vec![Value::Int(1)]),
        ("team.enter", vec![Value::Int(1)]),
        ("crossGuildCopy.getInfo", vec![]),
        ("crossGuildCopy.userEnter", vec![]),
        ("guildWar.getCityList", vec![]),
        ("guildWar.leaveHall", vec![]),
        ("clanRobGrain.getMapData", vec![]),
        ("boss.enter", vec![]),
        ("lordwar.getMyteamInfo", vec![]),
        ("lordwar.enterLordwar", vec![]),
        ("messageBoard.getMessageRecord", vec![Value::Int(1)]),
        ("worldteam.getWorldTeamInfo", vec![]),
        ("unify.getBaseInfo", vec![]),
        ("unify.enterUnify", vec![]),
        ("unify.getInfo", vec![]),
        ("countryWar.getInfo", vec![]),
        ("countryWar.getTaskInfo", vec![]),
        ("huntDeer.enterHall", vec![]),
        ("fodderBattle.getHostInfo", vec![]),
        ("crossGuildWarDev.getHostInfo", vec![]),
        ("crossCrazyWar.getHostInfo", vec![]),
        ("heroGoldTask.getInfo", vec![]),
        ("beauty.getInfo", vec![]),
        ("firstRide.getBaseInfo", vec![]),
        ("firstRide.getTaskInfo", vec![]),
        ("halidom.leave", vec![Value::Int(1)]),
        ("newswap.getSwapCountryNum", vec![]),
        ("statue.getInfo", vec![]),
    ];
    for (m, args) in all_38_rpcs {
        let resp = client.call_rpc(m, args.clone(), false);
        assert_eq!(
            resp.err, "ok",
            "{m} failed under --strict-rpc: err={}",
            resp.err
        );
    }

    drop(client);
    server.shutdown();
}

#[test]
fn all_event_activity_auto_purchase_matrix_mainline_and_tm_e2e() {
    let tmp = TempDirGuard::new("all_event_auto_purchase_matrix");
    let mut cfg = DaemonConfig::strict_all(tmp.path.clone());
    cfg.starter.initial_vip = 1;
    cfg.starter.initial_level = 95;
    cfg.starter.gold = 50_000;
    let server = RunningServer::start(cfg).expect("start strict server");

    let (mut client, uid, _) = wave2_login_and_enter(
        server.http_addr,
        server.tcp_addr,
        "event_matrix_auto_buy_u1",
        1,
        "TriệuVânSK",
        None,
    );
    assert!(uid > 0);
    let _ = client.ok("tmTimeMachine.getInfo", vargs![]);
    let _ = client.drain_pushes();

    let _ = client.ok(
        "pay.instantBuy",
        vargs![tmap! { "pay_id" => 1004, "pay_price" => 25_000, "pay_type" => "00", "pay_row" => tmap! { "vip_exp" => 60, "base_reward" => 60, "first_reward" => 60 } }],
    );
    let _ = client.drain_pushes();

    let (mut tm_client, _, _) = strict_login_or_create_on_server(
        server.http_addr,
        server.tcp_addr,
        "event_matrix_auto_buy_tm_u2",
        "game2900161",
        "TriệuVânTM",
    );
    let _ = tm_client.ok("tmUser.enter", vargs![]);
    let _ = tm_client.ok("tmUser.createUser", vargs![1, 102]);
    let _ = tm_client.ok("tmUser.enter", vargs![]);
    let _ = tm_client.drain_pushes();

    let buy_and_expect_push =
        |c: &mut StrictWireClient, method: &str, payload: Value, expected_push: &str| -> Value {
            let (envs, midx, main_env) =
                c.call_rpc_with_raw_ordered(method, vec![payload], None, Some(expected_push));
            assert_eq!(
                main_env.err, "ok",
                "{method} failed expecting {expected_push}"
            );
            let pidx = envs
                .iter()
                .position(|e| e.callback_name.as_deref() == Some(expected_push))
                .unwrap_or_else(|| panic!("missing push {expected_push} from {method}"));
            assert!(
                pidx > midx,
                "{expected_push} must arrive after main RPC ack"
            );
            envs[pidx].ret.clone()
        };

    let p_mc = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1210, "pay_price" => 109_000, "pay_type" => "01" },
        "re.monthCard.updateCardInfo",
    );
    assert_eq!(p_mc.i64("card_id"), Some(1210));
    let p_lc = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 0, "pay_price" => 249_000, "pay_type" => "02" },
        "re.monthCard.updateCardInfo",
    );
    assert_eq!(p_lc.i64("card_id"), Some(1213));
    let mc_info = client.ok("monthCard.getInfo", vargs![]);
    assert!(mc_info.get_field("1210").is_some() && mc_info.get_field("1213").is_some());

    let p_vc = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1601, "pay_price" => 25_000, "pay_type" => "05", "item_id" => 1 },
        "voucher.recharge",
    );
    assert!(p_vc.i64("id").unwrap_or(0) >= 1);

    let p_fp = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1701, "pay_price" => 25_000, "pay_type" => "04", "buy_type" => 0, "item_id" => 2 },
        "activityForwardPurchase.updateForwardPurchase",
    );
    assert_eq!(p_fp.bool_f("voucher"), Some(false));
    let fp_info = client.ok("activityForwardPurchase.getInfo", vargs![]);
    assert_eq!(fp_info.str_f("ret"), Some("ok"));
    assert_eq!(
        fp_info
            .get_field("va_buy")
            .and_then(|m| m.get_field("2"))
            .and_then(|m| m.i64("1701")),
        Some(1)
    );

    for (bt, push_cb, info_rpc) in [
        (1, "activityWeekly.update", "activityWeekly.getInfo"),
        (2, "activityMonthly.update", "activityMonthly.getInfo"),
        (15, "activityBeauty.update", "activityBeauty.getInfo"),
    ] {
        let _ = buy_and_expect_push(
            &mut client,
            "pay.instantBuy",
            tmap! { "pay_id" => 1610 + bt, "pay_price" => 99_000, "pay_type" => "04", "buy_type" => bt, "item_id" => 1 },
            push_cb,
        );
        let inf = client.ok(info_rpc, vargs![]);
        assert_eq!(inf.i64("recharge"), Some(1));
    }

    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1603, "pay_price" => 5_000, "pay_type" => "04", "buy_type" => 4, "item_id" => 2 },
        "dailyDiscount.normalUpdate",
    );
    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1606, "pay_price" => 249_000, "pay_type" => "04", "buy_type" => 4, "item_id" => 5 },
        "dailyDiscount.preBuyUpdate",
    );

    let p_dg = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1630, "pay_price" => 49_000, "pay_type" => "04", "buy_type" => 5, "item_id" => 3 },
        "activityDoubleGift.pushNormalPay",
    );
    assert_eq!(p_dg.i64("index"), Some(2));
    assert!(
        matches!(p_dg.get_field("reward"), Some(Value::Array { dense, .. }) if dense.len() == 3 && dense[0].as_i64().is_some())
    );
    let dg_info = client.ok("activityDoubleGift.getInfo", vargs![]);
    if let Some(Value::Array { dense, .. }) = dg_info.get_field("gift_data") {
        assert_eq!(dense[2].bool_f("is_buy"), Some(true));
    } else {
        panic!("gift_data missing");
    }

    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1640, "pay_price" => 199_000, "pay_type" => "04", "buy_type" => 6, "item_id" => 2 },
        "multipleFunds.buy",
    );
    let mf_info = client.ok("multipleFunds.getInfo", vargs![2]);
    assert_eq!(
        mf_info.get_field("1").and_then(|s| s.i64("is_recharge")),
        Some(1)
    );

    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1641, "pay_price" => 99_000, "pay_type" => "04", "buy_type" => 7, "item_id" => 1 },
        "activityActiveCelebration.update",
    );
    assert_eq!(
        client
            .ok("activityActiveCelebration.getInfo", vargs![])
            .i64("recharge"),
        Some(1)
    );

    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1619, "pay_price" => 349_000, "pay_type" => "04", "buy_type" => 8, "item_id" => 1 },
        "activityQuarter.update",
    );

    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1650, "pay_price" => 99_000, "pay_type" => "04", "buy_type" => 10, "item_id" => 3 },
        "re.crossGuildWar.buyGuildGift",
    );
    let cgw = client.ok("crossGuildWar.getBaseInfo", vargs![]);
    assert_eq!(
        cgw.get_field("buy_item_num").and_then(|m| m.i64("3")),
        Some(1)
    );

    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1651, "pay_price" => 49_000, "pay_type" => "04", "buy_type" => 11, "item_id" => 2 },
        "activitySoulStoneRecruit.pushNormalPay",
    );
    let ss_info = client.ok("activitySoulStoneRecruit.getInfo", vargs![]);
    assert_eq!(ss_info.get_field("vaBuy").and_then(|m| m.i64("2")), Some(1));

    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1620, "pay_price" => 25_000, "pay_type" => "04", "buy_type" => 12, "item_id" => 1 },
        "activityDailyRecharge2.update",
    );

    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1652, "pay_price" => 49_000, "pay_type" => "04", "buy_type" => 13, "item_id" => 2 },
        "activityDailyFundDraw.pushNormalPay",
    );
    let dfd_ch = client.ok("activityDailyFundDraw.getChargeInfo", vargs![]);
    assert_eq!(dfd_ch.i64("2"), Some(1));

    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1653, "pay_price" => 49_000, "pay_type" => "04", "buy_type" => 14, "item_id" => 2 },
        "activityActiveTaskShop.pushNormalPay",
    );

    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1654, "pay_price" => 49_000, "pay_type" => "04", "buy_type" => 16, "item_id" => 2 },
        "activityHunShiXiLianAct.pushNormalPay",
    );
    assert_eq!(
        client
            .ok("activityHunShiXiLianAct.getInfo", vargs![])
            .get_field("gift_list")
            .and_then(|m| m.i64("2")),
        Some(1)
    );

    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1655, "pay_price" => 49_000, "pay_type" => "04", "buy_type" => 17, "item_id" => 1 },
        "activityClanBattle.buy",
    );
    assert_eq!(
        client
            .ok("CGClanBattle.getBaseInfo", vargs![])
            .get_field("rechargeInfo")
            .and_then(|m| m.i64("1")),
        Some(1)
    );

    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1656, "pay_price" => 49_000, "pay_type" => "04", "buy_type" => 18, "item_id" => 1 },
        "crossServerRobGrain.pushNormalPay",
    );
    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1657, "pay_price" => 99_000, "pay_type" => "04", "buy_type" => 18, "item_id" => 30 },
        "crossServerRobGrain.pushNormalPay",
    );
    let rg_info = client.ok("crossServerRobGrain.getInfo", vargs![]);
    let rg_refresh = client.ok("crossServerRobGrain.refreshMapInfo", vargs![1]);
    assert_eq!(rg_refresh.str_f("ret"), Some("ok"));
    let rg_data = rg_refresh.get_field("data").expect("refreshMapInfo.data");
    assert!(rg_data.get_field("self_cart").is_some());
    assert!(rg_data.get_field("group_cart").is_some());
    assert!(rg_data.get_field("fast_cart").is_some());
    assert!(rg_data.get_field("treasure_cart").is_some());
    assert!(rg_data.i64("last_refresh_time").unwrap_or(0) > 0);

    // Wave 3/4 regression: GM `/vip 16` must set authentic `vip_exp == 1_000_000` so subsequent
    // `pay.instantBuy` -> `addVipExp` -> `calculateVip()` never downgrades HUD from VIP 16 to VIP 12.
    client.ok("chat.sendWorld", vargs![1, "/vip 16"]);
    let u_v16 = client.ok("user.getUser", vargs![]);
    assert_eq!(u_v16.i64("vip"), Some(16));
    assert_eq!(u_v16.i64("vip_exp"), Some(1_000_000));
    let pay_v16 = client.ok(
        "pay.instantBuy",
        vargs![tmap! { "pay_id" => 1004, "pay_price" => 25_000, "pay_type" => "00", "pay_row" => tmap! { "vip_exp" => 60, "base_reward" => 60 } }],
    );
    assert_eq!(pay_v16.i64("vip"), Some(16));
    assert!(pay_v16.i64("vip_exp").unwrap_or(0) >= 1_000_060);
    assert_eq!(
        rg_info.get_field("recharge_info").and_then(|m| m.i64("1")),
        Some(1)
    );
    assert!(rg_info.i64("card_end_time").unwrap_or(0) > 0);

    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1658, "pay_price" => 49_000, "pay_type" => "04", "buy_type" => 19, "item_id" => 2 },
        "CrossGuildClanBattleBoss.buy",
    );
    let cbb_main = client.ok("CGCBBoss.getBaseInfo", vargs![]);
    assert_eq!(
        cbb_main.get_field("buy_num").and_then(|m| m.i64("2")),
        Some(1)
    );

    let _ = buy_and_expect_push(
        &mut tm_client,
        "tmPay.instantBuy",
        tmap! { "pay_id" => 1858, "pay_price" => 49_000, "pay_type" => "04", "buy_type" => 19, "item_id" => 2 },
        "tmCrossGuildClanBattleBoss.buy",
    );
    let cbb_tm = tm_client.ok("tmCGCBBoss.getBaseInfo", vargs![]);
    assert_eq!(
        cbb_tm.get_field("buy_num").and_then(|m| m.i64("2")),
        Some(1)
    );

    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1659, "pay_price" => 99_000, "pay_type" => "04", "buy_type" => 20, "item_id" => 3 },
        "activitySecretEdict.pushNormalPay",
    );
    let se_inf = client.ok("activitySecretEdict.getInfo", vargs![]);
    assert_eq!(
        se_inf.get_field("gift_info").and_then(|m| m.i64("3")),
        Some(1)
    );

    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1660, "pay_price" => 99_000, "pay_type" => "04", "buy_type" => 21, "item_id" => 1 },
        "activity8Years.pushNormalPay",
    );
    assert_eq!(
        client
            .ok("activity8Years.getInfo", vargs![])
            .get_field("gift_info")
            .and_then(|m| m.i64("1")),
        Some(1)
    );

    let dream0 = client
        .ok("activityDream.getInfo", vargs![])
        .i64("curReward")
        .unwrap_or(1);
    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1661, "pay_price" => 49_000, "pay_type" => "04", "buy_type" => 22, "item_id" => 1 },
        "activityDream.update",
    );
    assert_eq!(
        client
            .ok("activityDream.getInfo", vargs![])
            .i64("curReward"),
        Some(dream0 + 1)
    );

    let _ = buy_and_expect_push(
        &mut tm_client,
        "tmPay.instantBuy",
        tmap! { "pay_id" => 1861, "pay_price" => 49_000, "pay_type" => "04", "buy_type" => 23, "item_id" => 2 },
        "timeMachine.pushNormalPay",
    );
    let _ = buy_and_expect_push(
        &mut tm_client,
        "tmPay.instantBuy",
        tmap! { "pay_id" => 1862, "pay_price" => 199_000, "pay_type" => "04", "buy_type" => 23, "item_id" => 30 },
        "timeMachine.pushNormalPay",
    );
    let ts_info = tm_client.ok("timeMachineTrader.getInfo", vargs![]);
    assert_eq!(ts_info.bool_f("fund_high"), Some(true));
    assert_eq!(
        ts_info.get_field("gift_info").and_then(|m| m.i64("2")),
        Some(1)
    );

    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1663, "pay_price" => 49_000, "pay_type" => "04", "buy_type" => 24, "item_id" => 2 },
        "activityCounsellorXiLian.pushNormalPay",
    );
    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1664, "pay_price" => 199_000, "pay_type" => "04", "buy_type" => 24, "item_id" => 50 },
        "activityCounsellorXiLian.activityFundPay",
    );
    let cx_info = client.ok("activityCounsellorXiLian.getInfo", vargs![]);
    assert_eq!(cx_info.bool_f("fund_high"), Some(true));
    assert_eq!(
        cx_info.get_field("gift_list").and_then(|m| m.i64("2")),
        Some(1)
    );

    let _ = buy_and_expect_push(
        &mut tm_client,
        "tmPay.instantBuy",
        tmap! { "pay_id" => 1865, "pay_price" => 49_000, "pay_type" => "04", "buy_type" => 26, "item_id" => 3 },
        "re.TMPloyGift.pushNormalPay",
    );
    assert_eq!(
        tm_client
            .ok("tmPloyGift.getInfo", vargs![])
            .get_field("buy_info")
            .and_then(|m| m.i64("3")),
        Some(1)
    );

    let _ = buy_and_expect_push(
        &mut tm_client,
        "tmPay.instantBuy",
        tmap! { "pay_id" => 1866, "pay_price" => 99_000, "pay_type" => "04", "buy_type" => 27, "item_id" => 3 },
        "re.tmCrossGuildWar.buyGuildGift",
    );
    assert_eq!(
        tm_client
            .ok("tmCrossGuildWar.getBaseInfo", vargs![])
            .get_field("buy_item_num")
            .and_then(|m| m.i64("3")),
        Some(1)
    );

    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1667, "pay_price" => 199_000, "pay_type" => "04", "buy_type" => 28, "item_id" => 6 },
        "activity9Years.pushNormalPay",
    );
    let ny_info = client.ok("activity9Years.getInfo", vargs![]);
    assert_eq!(
        ny_info.get_field("gift_info").and_then(|m| m.i64("6")),
        Some(1)
    );
    assert_eq!(
        ny_info
            .get_field("edict")
            .and_then(|e| e.bool_f("all_status")),
        Some(true)
    );

    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1668, "pay_price" => 199_000, "pay_type" => "04", "buy_type" => 29, "item_id" => 1 },
        "activityBattlePass.pushNormalPay",
    );
    assert_eq!(
        client
            .ok("activityBattlePass.getInfo", vargs![])
            .i64("pass_id"),
        Some(1)
    );

    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1669, "pay_price" => 49_000, "pay_type" => "04", "buy_type" => 30, "item_id" => 2 },
        "re.activityAllServerGift.buyGift",
    );
    assert_eq!(
        client
            .ok("activityAllServerGift.getInfo", vargs![])
            .get_field("buy")
            .and_then(|m| m.i64("2")),
        Some(1)
    );

    let _ = buy_and_expect_push(
        &mut tm_client,
        "tmPay.instantBuy",
        tmap! { "pay_id" => 1870, "pay_price" => 49_000, "pay_type" => "04", "buy_type" => 31, "item_id" => 1 },
        "tmCrossServerRobGrain.pushNormalPay",
    );
    assert_eq!(
        tm_client
            .ok("tmCrossServerRobGrain.getInfo", vargs![])
            .get_field("recharge_info")
            .and_then(|m| m.i64("1")),
        Some(1)
    );

    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1671, "pay_price" => 349_000, "pay_type" => "04", "buy_type" => 32, "item_id" => 1 },
        "halidomCollection.pushNormalPay",
    );
    let hl_info = client.ok("halidomCollection.getInfo", vargs![]);
    assert!(hl_info.i64("card_end_time").unwrap_or(0) > 0);
    assert!(hl_info.i64("fast_recv").unwrap_or(0) >= 4);

    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1672, "pay_price" => 49_000, "pay_type" => "04", "buy_type" => 33, "item_id" => 2 },
        "activityTopAnimalRecruit.pushNormalPay",
    );
    assert_eq!(
        client
            .ok("activityTopAnimalRecruit.getInfo", vargs![])
            .get_field("vaBuy")
            .and_then(|m| m.i64("2")),
        Some(1)
    );

    let _ = buy_and_expect_push(
        &mut client,
        "pay.instantBuy",
        tmap! { "pay_id" => 1673, "pay_price" => 49_000, "pay_type" => "04", "buy_type" => 34, "item_id" => 2 },
        "activityTopAnimalRecharge.update",
    );
    assert_eq!(
        client
            .ok("activityTopAnimalRecharge.getInfo", vargs![])
            .get_field("recharge")
            .and_then(|m| m.i64("2")),
        Some(1)
    );

    for (bt, iid, nb) in [
        (35, 1, 300),
        (36, 12, 80),
        (37, 2, 980),
        (38, 1, 60),
        (39, 2, 60),
        (40, 1, 300),
        (41, 1, 60),
        (42, 1, 300),
    ] {
        let ret = client.ok(
            "pay.instantBuy",
            vargs![tmap! { "pay_id" => iid, "pay_price" => nb, "pay_type" => "04", "buy_type" => bt, "item_id" => iid }],
        );
        assert_eq!(ret.str_f("ret"), Some("ok"));
        assert_eq!(ret.i64("vip_exp_added"), Some(i64::from(nb)));
        assert_eq!(ret.bool_f("show_gain_popup"), Some(true));
        let _ = client.drain_pushes();
    }

    let tlg = client.ok("activityTimeLimitGift.getInfo", vargs![]);
    if let Value::Array { dense, .. } = &tlg {
        assert!(dense[1].i64("recharge_time").unwrap_or(0) > 0);
    } else {
        panic!("activityTimeLimitGift.getInfo must return dense array");
    }
    let _ = client.ok("activityTimeLimitGift.receiveReward", vargs![1, 2]);

    let rc_info = client.ok("activityRechargeCustomize.getInfo", vargs![]);
    assert_eq!(
        rc_info.get_field("get_info").and_then(|m| m.i64("1")),
        Some(1)
    );
    let _ = client.ok(
        "activityRechargeCustomize.chooseRewardGift",
        vargs![1, tmap! { "1" => 1 }],
    );
    let _ = client.ok("activityRechargeCustomize.receiveReward", vargs![1]);

    let tlr_info = client.ok("timeLimitRecharge.getInfo", vargs![]);
    assert_eq!(
        tlr_info.get_field("2").and_then(|m| m.i64("recharge_num")),
        Some(1)
    );
    let _ = client.ok("timeLimitRecharge.recieveReward", vargs![2]);

    let rgd_info = client.ok("activityRechargeGiftDraw.getInfo", vargs![]);
    assert_eq!(
        rgd_info.get_field("gift_list").and_then(|m| m.i64("1")),
        Some(2)
    );
    assert!(rgd_info
        .get_field("digit")
        .and_then(|m| m.str_f("1"))
        .is_some());

    let sr_info = client.ok("activitySingleRecharge.getInfo", vargs![]);
    assert!(
        sr_info
            .get_field("30")
            .and_then(|m| m.i64("max_num"))
            .unwrap_or(0)
            >= 1
    );

    let sign_info = client.ok("sign.getInfo", vargs![]);
    assert!(sign_info.i64("today_gold_all").unwrap_or(0) >= 300);

    let jbp_info = client.ok("juBaoPen.getInfo", vargs![]);
    assert!(jbp_info.i64("gold_num").unwrap_or(0) >= 30);
    let _ = client.ok("juBaoPen.recieveReward", vargs![1, 1]);

    let syf_info = client.ok("activitySixYearFund.getInfo", vargs![]);
    assert!(
        syf_info
            .get_field("recharge")
            .and_then(|m| m.i64("1"))
            .unwrap_or(0)
            > 0
    );
    let _ = client.ok("activitySixYearFund.recReward", vargs![1, 1]);

    drop(tm_client);
    drop(client);
    server.shutdown();
}

#[test]
fn wave5_shop_batch_1000_mua_nhanh_persist_and_tm_isolation_e2e() {
    let tmp = TempDirGuard::new("wave5_shop_and_tm_iso");
    let mut cfg = DaemonConfig::strict_all(tmp.path.clone());
    cfg.starter.initial_level = 80;
    cfg.starter.initial_vip = 10;
    cfg.starter.gold = 500_000;
    let server = RunningServer::start(cfg.clone()).expect("start wave5 server");
    let dev = "dev_wave5_shop_tm_iso";
    let (mut client, uid, _) =
        wave2_login_and_enter(server.http_addr, server.tcp_addr, dev, 1, "W5ShopTM", None);
    let _ = client.drain_pushes();

    // 1. Shop Trang Bi (st=7) returns all 62 authentic ware_type=1 items
    let st7 = client.ok("shop.getInfo", vargs![7]);
    let st7_offers_len = match st7.get_field("va_shop") {
        Some(Value::Array { dense, .. }) => match dense.first() {
            Some(Value::Array { dense: inner, .. }) => inner.len(),
            _ => 0,
        },
        _ => 0,
    };
    assert_eq!(st7_offers_len, 62, "st=7 must expose all 62 wt=1 items");

    // 2. Batch buy_num=1000 succeeds on unlimited Gold Shop offer (st=8, id=5, tid=30001)
    //    and id=13 (Da Luyen Cam, limit=200) accepts 150 (> old 50 cap) & rejects 1000!
    let _ = client.ok("shop.getInfo", vargs![8]);
    client.ok("shop.buy", vargs![8, "0", 5, 5, 1_000]);
    client.ok("shop.buy", vargs![8, "0", 13, 13, 150]);
    client.err(
        "shop.buy",
        vargs![8, "0", 13, 13, 1_000],
        "exceed_buy_limit",
    );
    let main_bag_before_tm = client.ok("bag.bagInfo", vargs![]);
    assert_eq!(
        sum_bag_template_count(&main_bag_before_tm, "item", 30_001),
        1_000
    );
    assert_eq!(
        sum_bag_template_count(&main_bag_before_tm, "item", 10_204),
        150
    );

    // 3. Persist Mua nhanh settings on fixed shop (st=8) + refresh shop (st=3)
    client.ok(
        "shop.normalShopAutoBuy",
        vargs![8, tdense![tdense![12, 12, 1_000], tdense![1, 1, 3]], 888],
    );
    client.ok(
        "shop.quickBuy",
        vargs![
            3,
            tdense![181_001, 17_002],
            tdense![108],
            3,
            2_000,
            tdense![15]
        ],
    );

    // 4. Create TM character and verify 100% Mainline <-> TM bag/hero/mail isolation
    client.ok_str("tmUser.createUser", vargs![1, 102], "ok");
    client.ok("tmUser.enter", vargs![]);
    let _ = client.drain_pushes();

    let tm_bag0 = client.ok("tmBag.bagInfo", vargs![]);
    assert_eq!(
        sum_bag_template_count(&tm_bag0, "item", 30_001),
        0,
        "Mainline 1000x 30001 must NEVER leak into TM bag"
    );

    // Mutate TM bag via GM /item + /mail and verify ONLY tm* pushes fire
    let (tm_item_envs, _, _) =
        client.call_rpc_with_raw_ordered("chat.sendWorld", vargs![1, "/item 16012 77"], None, None);
    assert!(
        tm_item_envs
            .iter()
            .any(|e| e.callback_name.as_deref() == Some("tmBag.update")),
        "TM /item must emit tmBag.update"
    );
    assert!(
        !tm_item_envs
            .iter()
            .any(|e| e.callback_name.as_deref() == Some("bag.update")),
        "TM /item must NOT emit Mainline bag.update"
    );
    client.gm("/mail 10204 19");
    let tm_mail_list = client.ok("tmMail.getMailList", vargs![]);
    let tm_mail_len = match &tm_mail_list {
        Value::Array { dense, .. } => dense.len(),
        _ => 0,
    };
    assert!(tm_mail_len > 0, "TM /mail must land in TM mailbox");
    let tm_bag1 = client.ok("tmBag.bagInfo", vargs![]);
    assert_eq!(sum_bag_template_count(&tm_bag1, "item", 16_012), 77);

    // Leave TM back to Mainline and verify Mainline was 100% untouched!
    client.ok_str("tmUser.leave", vargs![], "ok");
    let main_bag_after_tm = client.ok("bag.bagInfo", vargs![]);
    assert_eq!(
        sum_bag_template_count(&main_bag_after_tm, "item", 16_012),
        sum_bag_template_count(&main_bag_before_tm, "item", 16_012),
        "TM /item 16012 x77 must NEVER mutate Mainline bag"
    );
    assert_eq!(
        sum_bag_template_count(&main_bag_after_tm, "item", 30_001),
        1_000
    );

    // 5. Cold restart and verify Mua nhanh persistence + TM/Mainline isolation survive SQLite reload
    drop(client);
    server.shutdown();

    let server2 = RunningServer::start(cfg).expect("cold restart wave5 server");
    let ticket2 = strict_auth_guest(server2.http_addr, dev);
    let mut client2 = StrictWireClient::connect(server2.tcp_addr);
    client2.ok("user.login", vargs![ticket2.login_map()]);
    client2.ok_str("user.userLogin", vargs![uid as i32], "ok");

    let cold_st8 = client2.ok("shop.getInfo", vargs![8]);
    assert_eq!(cold_st8.i64("normal_auto_buy_gold_limit"), Some(888));
    let cold_auto_len = match cold_st8.get_field("va_normal_auto_buy") {
        Some(Value::Array { dense, .. }) => dense.len(),
        _ => 0,
    };
    assert_eq!(cold_auto_len, 2);
    let cold_st3 = client2.ok("shop.getInfo", vargs![3]);
    let cold_qb = cold_st3.get_field("va_quick_buy").expect("va_quick_buy");
    assert_eq!(cold_qb.i64("coin_type"), Some(3));
    assert_eq!(cold_qb.i64("cost"), Some(2_000));

    let cold_main_bag = client2.ok("bag.bagInfo", vargs![]);
    assert_eq!(
        sum_bag_template_count(&cold_main_bag, "item", 30_001),
        1_000
    );
    client2.ok("tmUser.enter", vargs![]);
    let cold_tm_bag = client2.ok("tmBag.bagInfo", vargs![]);
    assert_eq!(sum_bag_template_count(&cold_tm_bag, "item", 16_012), 77);
    assert_eq!(sum_bag_template_count(&cold_tm_bag, "item", 30_001), 0);

    drop(client2);
    server2.shutdown();
}

#[test]
fn test_phase1_phase2_payment_sync_flush_disconnect_durability_and_static_bytes_cache() {
    // 1. Verify Phase 2 pre-encoded Stage B static AMF3 Bytes cache decodes identically.
    let cached_bytes =
        gserver_events::static_stage_b::stage_b_static_reply_amf3_bytes("assistant.getInfo")
            .expect("assistant.getInfo must be cached as pre-encoded AMF3 Bytes");
    let (decoded_val, consumed) =
        gserver_protocol::amf3::decode(&cached_bytes).expect("decode cached AMF3 Bytes");
    assert_eq!(consumed, cached_bytes.len());
    assert!(
        decoded_val.get_field("AssistInfo").is_some(),
        "cached assistant.getInfo AMF3 Bytes must contain AssistInfo"
    );

    // 2. Boot strict server, run burst gameplay + payment RPC (`pay.instantBuy`),
    //    verify immediate sync-flush durability on disk and clean disconnect + cold restart.
    let tmp = TempDirGuard::new("phase1_phase2_e2e");
    let cfg = DaemonConfig::strict_all(tmp.path.clone());
    let server = RunningServer::start(cfg.clone()).expect("start strict server");
    let dev = "dev_phase1_phase2_opt";
    let (mut client, uid, _) = wave2_login_and_enter(
        server.http_addr,
        server.tcp_addr,
        dev,
        1,
        "PhaseOptHero",
        None,
    );
    assert!(uid > 0);
    let _ = client.drain_pushes();

    // Burst of gameplay mutations (async write-behind path)
    for _ in 0..10 {
        client.gm("/gold 100");
    }

    // Payment RPC must execute `flush_sync()` immediately before returning `ok`.
    let pay_ret = client.ok("pay.instantBuy", vargs!["00", 1, 0, 0]);
    assert_eq!(pay_ret.get_field("ret").and_then(Value::as_str), Some("ok"));
    let expected_gold = client.ok("user.getUser", vargs![]).i64("gold_num").unwrap();
    let expected_vip_exp = client.ok("user.getUser", vargs![]).i64("vip_exp").unwrap();
    assert!(expected_vip_exp > 0, "pay.instantBuy must grant VIP exp");

    // Verify immediate durability in SQLite even BEFORE client disconnect / shutdown!
    {
        let reader_db =
            gserver_player::SqliteDb::open(tmp.path.join("gserver.db")).expect("open reader db");
        let persisted = reader_db
            .load_all_players()
            .expect("load persisted players");
        let saved = persisted
            .get(&uid)
            .expect("player row must be durable on disk");
        assert_eq!(
            saved.currency(gserver_player::CurrencyType::Gold) as i64,
            expected_gold,
            "payment sync-flush must make latest gold immediately durable in SQLite"
        );
        assert_eq!(saved.vip_exp as i64, expected_vip_exp);
    }

    // Additional gameplay mutation after payment, then disconnect + cold restart.
    client.gm("/silver 50000");
    let final_silver = client
        .ok("user.getUser", vargs![])
        .i64("silver_num")
        .unwrap();
    drop(client);
    server.shutdown();

    let server2 = RunningServer::start(cfg).expect("cold restart server");
    let ticket2 = strict_auth_guest(server2.http_addr, dev);
    let mut client2 = StrictWireClient::connect(server2.tcp_addr);
    client2.ok("user.login", vargs![ticket2.login_map()]);
    client2.ok_str("user.userLogin", vargs![uid as i32], "ok");
    let cold_user = client2.ok("user.getUser", vargs![]);
    assert_eq!(cold_user.i64("gold_num"), Some(expected_gold));
    assert_eq!(cold_user.i64("silver_num"), Some(final_silver));
    assert_eq!(cold_user.i64("vip_exp"), Some(expected_vip_exp));

    drop(client2);
    server2.shutdown();
}
