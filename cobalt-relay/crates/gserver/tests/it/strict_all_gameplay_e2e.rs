//! Strict All-Gameplay End-to-End Integration Suite (`--strict-all`) for `cobalt-relay` (`gserver`).

use std::path::PathBuf;

use crate::common::*;
use gserver::{DaemonConfig, RunningServer};
use gserver_http::JsonValue;
use gserver_protocol::{amf3, zlib_decompress, Value};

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

    // Inspect bagInfo to verify expanded `gridMaxNum.arm` (5_000 + 5*10 = 5_050) and locate gids for `22102` & `16012`
    let bag_info = client_a.call_rpc("bag.bagInfo", vargs![], false).ret;
    assert_eq!(
        bag_info
            .get_field("gridMaxNum")
            .and_then(|gm| gm.get_field("arm"))
            .and_then(Value::as_i64),
        Some(5_050)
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

    // Authentic hero_upgrade.db for htid=101 step 0 requires 10029 x 750 + 1 undeployed dup htid=101
    client_a.gm("/item 10029 750");
    client_a.gm("/hero 101");
    let _ = client_a.call_rpc("formation.unsetHeroFromPosition", vargs![4], false);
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

    // Unset fodder_hid from squad slot 4, seed authentic 10_010 evolve pills for Q6 htid=101, then sacrifice succeeds!
    client_a.ok("formation.unsetHeroFromPosition", vargs![4]);
    client_a.ok("chat.sendWorld", vargs!["/item 10010 200"]);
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
    client_a.ok("chat.sendWorld", vargs!["/item 10201 20"]);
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
    victim_a.ok("chat.sendWorld", vargs!["/item 10201 10"]);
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
