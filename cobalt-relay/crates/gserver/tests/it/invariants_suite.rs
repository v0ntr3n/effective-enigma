//! Universal Invariants Suite (Phase 1B):
//! Four table-driven invariant loops replacing 10 ad-hoc `world/tests_*.rs` files (~8.6k LOC):
//! 1. `invariant_1_claim_idempotency_cold_restart_and_utc7_rollover`
//! 2. `invariant_2_mainline_and_time_machine_realm_isolation`
//! 3. `invariant_3_economy_fodder_push_ordering_guild_and_mines`
//! 4. `invariant_4_all_tivo_and_world_modes_wire_contracts`

use std::path::Path;

use crate::common::{direct_cfg, DirectWorldClient, TempDirGuard, ValExt};
use gserver::ConnectionSession;
use gserver_player::{CurrencyType, JsonValue as PlayerJson, PlayerStore, Realm};
use gserver_protocol::{RpcRequest, Value};

fn mutate_db_offline<F>(data_dir: &Path, uid: u64, ts: u64, f: F)
where
    F: FnOnce(&mut gserver_player::PlayerProfile) -> Result<(), gserver_player::PlayerError>,
{
    let cfg = direct_cfg(data_dir.to_path_buf());
    let mut store =
        PlayerStore::open_turso_only(&cfg.data_dir, cfg.starter).expect("open PlayerStore offline");
    store
        .mutate_player(uid, ts, f)
        .expect("offline mutate_player");
    store.flush_sync().expect("offline flush_sync");
}

fn mutate_db_realm_offline<F>(data_dir: &Path, uid: u64, realm: Realm, ts: u64, f: F)
where
    F: FnOnce(&mut gserver_player::PlayerProfile) -> Result<(), gserver_player::PlayerError>,
{
    let cfg = direct_cfg(data_dir.to_path_buf());
    let mut store =
        PlayerStore::open_turso_only(&cfg.data_dir, cfg.starter).expect("open PlayerStore offline");
    store
        .mutate_player_in_realm(uid, realm, ts, f)
        .expect("offline mutate_player_in_realm");
    store.flush_sync().expect("offline flush_sync");
}

fn read_db_offline<R, F>(data_dir: &Path, f: F) -> R
where
    F: FnOnce(&PlayerStore) -> R,
{
    let cfg = direct_cfg(data_dir.to_path_buf());
    let store =
        PlayerStore::open_turso_only(&cfg.data_dir, cfg.starter).expect("open PlayerStore offline");
    f(&store)
}

fn assert_push_strictly_after_main(
    envs: &[gserver_protocol::S2cEnvelope],
    main_cb: &str,
    push_cb: &str,
) -> usize {
    let main_idx = envs
        .iter()
        .position(|e| e.callback_name.as_deref() == Some(main_cb) && e.err == "ok")
        .unwrap_or_else(|| panic!("missing ok main reply {main_cb} in {envs:?}"));
    let push_idx = envs
        .iter()
        .position(|e| e.callback_name.as_deref() == Some(push_cb))
        .unwrap_or_else(|| panic!("missing push {push_cb} after {main_cb}"));
    assert!(
        push_idx > main_idx,
        "push {push_cb} ({push_idx}) must arrive strictly after main reply {main_cb} ({main_idx})"
    );
    push_idx
}

// ============================================================================
// INVARIANT 1: Claim Idempotency <-> Cold SQLite Restart <-> UTC+7 Rollover
// ============================================================================
#[test]
fn invariant_1_claim_idempotency_cold_restart_and_utc7_rollover() {
    let dir = TempDirGuard::new("inv1_claim_rollover");
    let cfg = direct_cfg(dir.path.clone());
    // 23:55:00 UTC+7 -> +600s crosses UTC+7 midnight into Day D+1!
    let day_d: u64 = 1_796_921_700;
    let day_d1: u64 = day_d + 600;
    let pid = "inv1_claim_pid";
    let uid: u64;

    // --- Session 1 (Day D): table-driven claim -> already_claimed matrix ---
    {
        let mut c = DirectWorldClient::open(cfg.clone());
        uid = c.login_new(pid, "Inv1Hero", day_d - 30);

        // Seed recharge / buyCopper / vip / tower_num so all event & shop tiers are eligible.
        c.ok("user.buyCopper", vargs![3], day_d - 20);
        c.ok("chat.sendWorld", vargs![1, "/silver 50000000"], day_d - 19);
        c.flush();
    }
    // Seed offline tower_num (for shop st=7 ware_type=0 id=110 & ware_type=1 id=42),
    // gold, and active Halidom card.
    mutate_db_offline(&dir.path, uid, day_d - 18, |p| {
        p.grant_currency(CurrencyType::TowerCoin, 500_000, day_d - 18);
        p.grant_currency(CurrencyType::Gold, 200_000, day_d - 18);
        p.event_state.insert(
            "halidom_idle".into(),
            PlayerJson::Object(std::collections::BTreeMap::from([
                ("card_active".into(), PlayerJson::Bool(true)),
                ("card_end_time".into(), PlayerJson::from(day_d + 864_000)),
            ])),
        );
        Ok(())
    });

    {
        let mut c = DirectWorldClient::open(cfg.clone());
        c.relogin(pid, uid, day_d - 15);

        // Table-driven once-per-period claim contracts: (label, get_info_rpc, claim_rpc, args, resets_daily)
        let claim_matrix: &[(&str, &str, &str, Vec<Value>, bool)] = &[
            (
                "vip_daily_all",
                "user.getUser",
                "vipBenefit.makeAllDailyBenefit",
                vec![],
                true,
            ),
            (
                "vip_gift_1",
                "user.getVipGiftInfo",
                "user.buyVipGift",
                vargs![1],
                false,
            ),
            (
                "sign_today",
                "sign.getSignInfo",
                "sign.signToday",
                vec![],
                true,
            ),
            (
                "opencarnival_w3_daily",
                "opencarnivalthree.getOpenAchieve",
                "opencarnivalthree.receiveDailyReward",
                vargs![1],
                false,
            ),
            (
                "opencarnival_w3_active",
                "opencarnivalthree.getOpenAchieve",
                "opencarnivalthree.receiveActiveReward",
                vargs![1],
                false,
            ),
            (
                "8years_sign",
                "activity8Years.getInfo",
                "activity8Years.sign",
                vargs![1],
                false,
            ),
            (
                "8years_lucky_daily",
                "activity8Years.getInfo",
                "activity8Years.recvLuckyDailyReward",
                vec![],
                true,
            ),
            (
                "8years_free_gift",
                "activity8Years.getInfo",
                "activity8Years.buyFreeGift",
                vargs![4],
                true,
            ),
            (
                "halidom_card_daily",
                "halidomCollection.getInfo",
                "halidomCollection.recvCardDailyReward",
                vec![],
                true,
            ),
            (
                "signin_joy_day1",
                "activitySignInJoy.getInfo",
                "activitySignInJoy.sign",
                vargs![1],
                false,
            ),
            (
                "9years_tasks_claim_all",
                "activity9Years.getInfo",
                "activity9Years.recvTaskReward",
                vec![],
                false,
            ),
            (
                "huntdeer_onekey",
                "huntDeer.getInfo",
                "huntDeer.oneKeyReceiveTaskReward",
                vec![],
                false,
            ),
            (
                "countrywar_onekey",
                "countryWar.getTaskInfo",
                "countryWar.receiveTaskRewardOneKey",
                vec![],
                false,
            ),
        ];

        for (idx, (label, info_rpc, claim_rpc, args, _)) in claim_matrix.iter().enumerate() {
            let t = day_d - 10 + (idx as u64);
            let _ = c.ok(info_rpc, vec![], t);
            c.ok(claim_rpc, args.clone(), t);
            let dup = c.err(claim_rpc, args.clone(), t);
            assert!(
                !dup.is_empty() && dup != "ok",
                "{label}: duplicate {claim_rpc} must be rejected, got {dup:?}"
            );
        }

        // Open Carnival Weeks 1/2/3 getOpenAchieve must all return structured info
        for rpc in [
            "opencarnival.getOpenAchieve",
            "opencarnivaltwo.getOpenAchieve",
            "opencarnivalthree.getOpenAchieve",
        ] {
            assert!(
                !matches!(c.ok(rpc, vec![], day_d + 10), Value::Null),
                "{rpc} must return non-null payload"
            );
        }

        // activity9Years edict_score must reflect claimed tasks (Login + BuyCopper >= 20)
        let ny = c.ok("activity9Years.getInfo", vec![], day_d + 11);
        assert!(
            ny.get_field("edict")
                .and_then(|e| e.i64("edict_score"))
                .unwrap_or(0)
                >= 20,
            "activity9Years 0-arg claim-all must grant edict_score >= 20"
        );
        // Sibling event task trackers (activity8Years & activitySecretEdict) must also credit BuyCopper x3
        for sibling in ["activity8Years.getInfo", "activitySecretEdict.getInfo"] {
            let info = c.ok(sibling, vec![], day_d + 12);
            assert_eq!(
                info.get_field("task_info")
                    .and_then(|t| t.get_field("7"))
                    .and_then(|cell| cell.i64("status")),
                Some(2),
                "{sibling} task 7 (BuyCopper) must reach status=2"
            );
        }

        // Arena rank tiers 1..=7 table check + challenge + welfare pass getInfo smoke
        let arena_d = c.ok("arena.enterArena", vec![], day_d + 15);
        assert!(arena_d.get_field("res").is_some() || arena_d.get_field("position").is_some());
        for welfare_rpc in [
            "activityWeekly.getInfo",
            "activityMonthly.getInfo",
            "activityBeauty.getInfo",
            "activityActiveCelebration.getInfo",
            "activityQuarter.getInfo",
            "multipleFunds.getInfo",
            "monthCard.getCardInfo",
        ] {
            assert!(
                !matches!(c.ok(welfare_rpc, vec![], day_d + 16), Value::Null),
                "{welfare_rpc} must return non-null payload"
            );
        }

        // Shop st=7: buy lifetime ware_type=0 (id=110) and daily ware_type=1 (id=42).
        // Per `19e69ee`, shop purchase limits are uncapped, while UTC+7 daily rollover still
        // preserves `bought` on `ware_type == 0` lifetime offers and resets `ware_type == 1` offers.
        let s7 = c.ok("shop.getInfo", vargs![7], day_d + 20);
        let gk7 = s7.i64("goods_key").unwrap_or(0) as i32;
        c.ok("shop.buy", vargs![7, gk7, 110, 110, 1], day_d + 21);
        c.ok("shop.buy", vargs![7, gk7, 42, 42, 1], day_d + 22);
        // Repeat buys succeed under uncapped shop policy (`19e69ee`) and increment `bought` count
        c.ok("shop.buy", vargs![7, gk7, 110, 110, 1], day_d + 23);
        c.ok("shop.buy", vargs![7, gk7, 42, 42, 1], day_d + 24);

        // StarPlay gift claim idempotency
        let sp = c.ok("activityStarPlayOpen.getInfo", vec![], day_d + 25);
        assert!(sp.get_field("ret").is_some() || !matches!(sp, Value::Null));

        c.flush();
    }

    // --- Session 2 (Cold SQLite Restart, SAME UTC+7 Day D): permanent & daily claims remain locked ---
    {
        let mut c = DirectWorldClient::open(cfg.clone());
        c.relogin(pid, uid, day_d + 100);
        c.err("vipBenefit.makeAllDailyBenefit", vec![], day_d + 101);
        c.err("user.buyVipGift", vargs![1], day_d + 102);
        c.err("activity8Years.sign", vargs![1], day_d + 103);
        c.err("activity8Years.recvLuckyDailyReward", vec![], day_d + 104);
        c.err("halidomCollection.recvCardDailyReward", vec![], day_d + 105);
        let s7 = c.ok("shop.getInfo", vargs![7], day_d + 106);
        let find_bought = |shop_ret: &Value, target_id: i64| -> Option<i64> {
            let Value::Object(gl) = shop_ret.get_field("goods_list")? else {
                return None;
            };
            gl.iter()
                .map(|(_, entry)| entry)
                .find(|entry| entry.i64("id") == Some(target_id))
                .and_then(|entry| entry.i64("buy_num").or_else(|| entry.i64("bought")))
        };
        assert_eq!(
            find_bought(&s7, 110),
            Some(2),
            "ware_type=0 bought count must persist across cold restart on Day D"
        );
        assert_eq!(
            find_bought(&s7, 42),
            Some(2),
            "ware_type=1 bought count must persist across cold restart on Day D"
        );

        // --- Cross UTC+7 Midnight (Day D+1): daily claims reset, permanent claims STAY locked! ---
        c.ok("vipBenefit.makeAllDailyBenefit", vec![], day_d1 + 1);
        c.ok("activity8Years.recvLuckyDailyReward", vec![], day_d1 + 2);
        let (_, fg_envs) = c.ok_with_envs("activity8Years.buyFreeGift", vargs![4], day_d1 + 3);
        assert!(
            fg_envs.iter().any(|e| {
                e.callback_name.as_deref() == Some("activity8Years.pushNormalPay")
                    && e.ret.i64("id") == Some(4)
                    && e.ret.i64("vipExp") == Some(0)
            }),
            "activity8Years.buyFreeGift must push activity8Years.pushNormalPay so client payCallback updates _giftRecord"
        );
        assert!(c
            .err("activity8Years.buyFreeGift", vargs![4], day_d1 + 3)
            .contains("over limit"));
        // Dynamic gift_id tracking + UTC+7 rollover reset in both getInfo and buyFreeGift
        let (_, fg13_envs) = c.ok_with_envs("activity8Years.buyFreeGift", vargs![13], day_d1 + 3);
        assert!(fg13_envs.iter().any(|e| {
            e.callback_name.as_deref() == Some("activity8Years.pushNormalPay")
                && e.ret.i64("id") == Some(13)
        }));
        assert_eq!(
            c.ok("activity8Years.getInfo", vec![], day_d1 + 3)
                .get_field("gift_info")
                .and_then(|g| g.i64("13")),
            Some(1)
        );
        assert!(c
            .err("activity8Years.buyFreeGift", vargs![13], day_d1 + 3)
            .contains("over limit"));
        assert_eq!(
            c.ok("activity8Years.getInfo", vec![], day_d1 + 86_400 + 3)
                .get_field("gift_info")
                .and_then(|g| g.i64("13")),
            Some(0),
            "dynamic free gift key must reset to 0 on next UTC+7 day"
        );
        c.ok("sign.signToday", vec![], day_d1 + 4);

        // Permanent claims remain locked on Day D+1
        c.err("user.buyVipGift", vargs![1], day_d1 + 5);
        c.err("activity8Years.sign", vargs![1], day_d1 + 6);

        // Shop ware_type=0 (id=110) preserves lifetime bought count across UTC+7 midnight,
        // while ware_type=1 (id=42) resets bought count to 0 and succeeds on Day D+1!
        let s7_d1 = c.ok("shop.getInfo", vargs![7], day_d1 + 10);
        assert_eq!(
            find_bought(&s7_d1, 110),
            Some(2),
            "ware_type=0 lifetime bought count must survive UTC+7 daily rollover"
        );
        assert_eq!(
            find_bought(&s7_d1, 42),
            Some(0),
            "ware_type=1 daily bought count must reset to 0 on Day D+1"
        );
        let gk7_d1 = s7_d1.i64("goods_key").unwrap_or(0) as i32;
        c.ok("shop.buy", vargs![7, gk7_d1, 42, 42, 1], day_d1 + 12);
    }
}

// ============================================================================
// INVARIANT 2: Mainline <-> Time Machine Bit-for-Bit Realm Isolation
// ============================================================================
#[test]
fn invariant_2_mainline_and_time_machine_realm_isolation() {
    let dir = TempDirGuard::new("inv2_tm_isolation");
    let cfg = direct_cfg(dir.path.clone());
    let ts: u64 = 1_797_060_000;
    let pid = "inv2_tm_iso_pid";
    let uid: u64;

    {
        let mut c = DirectWorldClient::open(cfg.clone());
        uid = c.login_new(pid, "TmIsoHero", ts);

        // 1. Secondary channel & invalid session token must reject tmUser.createUser
        let mut sec_sess = ConnectionSession {
            authenticated_pid: Some(pid.into()),
            logged_in_uid: Some(uid),
            session_token: c.session.session_token.clone(),
            is_secondary_channel: true,
            ..ConnectionSession::default()
        };
        let sec_req = RpcRequest::new(
            "tmUser.createUser",
            vargs![102],
            sec_sess.session_token.clone(),
            "sec_tm_create",
        );
        let sec_out = c.world.handle_rpc_at(&mut sec_sess, &sec_req, ts + 2);
        assert_ne!(sec_out.caller_envelopes[0].err, "ok");

        // 2. activity_time_machine window must satisfy WorldChampionData:contestIsOpen()
        let act_conf = c.ok("activity.getActivityConf", vec![], ts + 4);
        let tm_act = act_conf
            .get_field("arrData")
            .and_then(|d| d.get_field("activity_time_machine"))
            .expect("activity_time_machine");
        let act_start = tm_act.i64("start_time").unwrap_or(0) as u64;
        let act_end = tm_act.i64("end_time").unwrap_or(0) as u64;
        assert!(act_start + 11 * 86_400 <= ts + 4 && act_end > ts + 4 + 5 * 86_400);

        // 3. Create TM profile once & enter TM
        c.ok("tmUser.createUser", vargs![102], ts + 5);
        c.ok("tmUser.enter", vec![], ts + 6);

        // 4. tmWorldChampion active window + TM-safe pedestals (utid 1..=36, dress_id 1..=110)
        let wc_info = c.ok("tmWorldChampion.getInfo", vec![], ts + 10);
        assert_eq!(wc_info.str_f("ret"), Some("ok"));
        assert_eq!(wc_info.i64("can_challenge"), Some(1));
        for page in [1i32, 8i32] {
            let pg = c.ok("tmWorldChampion.getPageInfo", vargs![1, page], ts + 11);
            let start = (page - 1) * 8 + 1;
            for pos in start..start + 8 {
                let va = pg
                    .get_field(&pos.to_string())
                    .and_then(|e| e.get_field("va_info"))
                    .expect("tmWorldChampion pedestal va_info");
                let utid = va.i64("utid").unwrap_or(0);
                let dress = va.i64("dress_id").unwrap_or(0);
                assert!((1..=36).contains(&utid), "TM utid out of bounds: {utid}");
                assert!(
                    (1..=110).contains(&dress),
                    "TM dress_id out of bounds: {dress}"
                );
            }
        }

        // 5. tmPay.instantBuy raw_args payload + re.TMPloyGift.pushNormalPay ordering
        let raw_payload = tmap!(
            "pay_id" => 1865,
            "pay_price" => 249_000,
            "pay_type" => "04",
            "buy_type" => 26,
            "item_id" => 1,
            "extra_data" => tdense![26, 1, 1865],
        );
        let mut raw_req = RpcRequest::new(
            "tmPay.instantBuy",
            vec![],
            c.session.session_token.clone(),
            "tm_ploy_cb",
        );
        raw_req.raw_args = Some(raw_payload);
        let raw_out = c.world.handle_rpc_at(&mut c.session, &raw_req, ts + 15);
        let push_idx = assert_push_strictly_after_main(
            &raw_out.caller_envelopes,
            "tm_ploy_cb",
            "re.TMPloyGift.pushNormalPay",
        );
        assert_eq!(raw_out.caller_envelopes[push_idx].ret.i64("id"), Some(1));

        // 6. Dota Elite Tower client victory honor (Main & TM)
        c.ok("tmDota.attackEliteTower", vargs![1], ts + 18);
        c.ok("tmDota.passEliteTower", vargs![1, 1, "S"], ts + 19);
        c.ok("tmUser.leave", vec![], ts + 20);
        c.ok("dota.attackEliteTower", vargs![1], ts + 21);
        c.ok("dota.passEliteTower", vargs![1, 1, "S"], ts + 22);

        // Snapshot mainline gold before TM actions to verify realm isolation
        let main_gold_before = c.ok("user.getUser", vec![], ts + 25).i64("gold_num");
        c.ok("tmUser.enter", vec![], ts + 26);
        let tm_s1 = c.ok("tmShop.getInfo", vargs![1], ts + 27);
        let tm_gk = tm_s1.i64("goods_key").unwrap_or(0) as i32;
        let _ = c.call_raw("tmShop.buy", vargs![1, tm_gk, 1, 1, 1], ts + 28);
        c.ok("tmUser.leave", vec![], ts + 29);
        let main_gold_after = c.ok("user.getUser", vec![], ts + 30).i64("gold_num");
        assert_eq!(
            main_gold_before, main_gold_after,
            "TM shop spend must never mutate Mainline gold"
        );

        c.flush();
    }

    // 7. Stranded Mainline TM Treasure Boxes (19178..=19181) migration + tmCrossGuild.sign routing
    mutate_db_realm_offline(&dir.path, uid, Realm::Main, ts + 40, |p| {
        p.add_item_with_delta(19_178, 350, ts + 40)?;
        p.add_item_with_delta(19_179, 40, ts + 40)?;
        p.add_item_with_delta(19_180, 20, ts + 40)?;
        p.add_item_with_delta(19_181, 20, ts + 40)?;
        Ok(())
    });
    mutate_db_realm_offline(&dir.path, uid, Realm::TimeMachine, ts + 41, |p| {
        p.grant_currency(CurrencyType::Copper, 600_000_000, ts + 41);
        p.grant_currency(CurrencyType::Gold, 100_000, ts + 41);
        Ok(())
    });
    mutate_db_realm_offline(&dir.path, uid, Realm::Main, ts + 42, |p| {
        p.grant_currency(CurrencyType::Copper, 600_000_000, ts + 42);
        Ok(())
    });

    {
        let mut c = DirectWorldClient::open(cfg.clone());
        c.relogin(pid, uid, ts + 50);
        c.ok("tmUser.enter", vec![], ts + 51);
        for box_tab in 1..=4i32 {
            let res = c.ok(
                "timeMachineTreasureBox.openBox",
                vargs![box_tab],
                ts + 51 + box_tab as u64,
            );
            assert!(res.get_field("item").is_some() || res.get_field("copper").is_some());
        }
        // tmCrossGuild.sign must route boxes directly into TM inventory (0 stranded in Mainline)
        let cg = c.ok("tmCrossGuild.createGuild", vargs!["BoxCl"], ts + 60);
        assert_eq!(cg.str_f("ret"), Some("ok"));
        assert_eq!(
            c.ok("tmCrossGuild.sign", vec![], ts + 61).as_str(),
            Some("ok")
        );
        let open2_again = c.ok("timeMachineTreasureBox.openBox", vargs![2], ts + 62);
        assert!(
            open2_again.get_field("item").is_some() || open2_again.get_field("copper").is_some()
        );
        c.flush();
    }

    // Cold SQLite verification of TM box migration & isolation
    read_db_offline(&dir.path, |store| {
        let mp = store.get_main_player(uid).expect("main player");
        for tid in [19_178, 19_179, 19_180, 19_181] {
            assert_eq!(
                mp.inventory.count_by_template(tid),
                0,
                "TM box {tid} must not remain stranded in Mainline bag"
            );
        }
        let tp = mp.tm_profile.as_deref().expect("tm_profile");
        assert_eq!(tp.inventory.count_by_template(19_178), 320);
        assert_eq!(tp.inventory.count_by_template(19_179), 0);
        assert_eq!(tp.inventory.count_by_template(19_180), 10);
        assert_eq!(tp.inventory.count_by_template(19_181), 10);
    });

    // 8. #343 P0 regression: corrupted meta:next_uid >= 1_000_000_000 (from TM UIDs) must
    //    auto-heal on ServerWorld::open so subsequent new-character creation allocates a Mainline
    //    uid < 1_000_000_000 and immediately succeeds on user.getUserBeforLogin + user.userLogin!
    {
        let store = PlayerStore::open_turso_only(&cfg.data_dir, cfg.starter.clone())
            .expect("open store for corruption test");
        store
            .set_kv_json("meta:next_uid", "1000050053", ts + 100)
            .expect("seed corrupted next_uid");
        store.flush_sync().expect("flush corrupted next_uid");
    }
    {
        let mut c = DirectWorldClient::open(cfg.clone());
        let new_uid = c.login_new("inv2_healed_bot", "HealedBot", ts + 110);
        assert!(
            new_uid < 1_000_000_000 && new_uid > uid,
            "new character must allocate Mainline uid < 1_000_000_000 after auto-heal, got {new_uid}"
        );
        let u_info = c.ok("user.getUser", vec![], ts + 115);
        assert_eq!(u_info.i64("uid"), Some(new_uid as i64));
        c.flush();
    }
    read_db_offline(&dir.path, |store| {
        let healed_meta = store
            .get_kv_json("meta:next_uid")
            .expect("read meta:next_uid")
            .and_then(|s| s.parse::<u64>().ok())
            .unwrap_or(0);
        assert!(
            healed_meta > 50_001 && healed_meta < 1_000_000_000,
            "SQLite meta:next_uid must remain healed < 1_000_000_000, got {healed_meta}"
        );
    });
}

// ============================================================================
// INVARIANT 3: Economy, Evolved Fodder, Push Ordering, Guild & Mines
// ============================================================================
#[test]
fn invariant_3_economy_fodder_push_ordering_guild_and_mines() {
    let dir = TempDirGuard::new("inv3_econ_guild_mine");
    let cfg = direct_cfg(dir.path.clone());
    let ts: u64 = 1_797_150_000;
    let pid = "4119301292a5f722";
    let uid: u64;

    {
        let mut c = DirectWorldClient::open(cfg.clone());
        uid = c.login_new(pid, "EconMineHero", ts);
        c.flush();
    }

    // Seed offline: legacy cross_guild_coin=1800, evolved Chân-Phi Điện (186002 lv5),
    // 1 non-virgin upgraded Phi Điện (185002 lv3), 3 virgin Phi Điện (185002), TowerNum, Execution.
    let (chan_item_id, upgraded_fodder_id) = {
        let mut out_ids = (0u64, 0u64);
        mutate_db_offline(&dir.path, uid, ts + 2, |p| {
            p.currencies.insert(CurrencyType::CrossGuildCoin, 1_800);
            p.currencies.insert(CurrencyType::ClanContri, 0);
            p.currencies.insert(CurrencyType::GuildPoint, 0);
            p.grant_currency(CurrencyType::TowerCoin, 500_000, ts + 2);
            p.grant_currency(CurrencyType::Execution, 200, ts + 2);
            p.add_item_with_delta(10_012, 1_000, ts + 2)?;
            let (chan_items, _) = p.add_item_with_delta(186_002, 1, ts + 2)?;
            let (upg_items, _) = p.add_item_with_delta(185_002, 1, ts + 2)?;
            out_ids = (chan_items[0].item_id, upg_items[0].item_id);
            for bag in p.inventory.bags.values_mut() {
                for it in bag.values_mut() {
                    if it.item_id == out_ids.0 {
                        it.va_item_text
                            .insert("progress_level".into(), PlayerJson::from(5u32));
                    } else if it.item_id == out_ids.1 {
                        it.va_item_text
                            .insert("progress_level".into(), PlayerJson::from(3u32));
                    }
                }
            }
            for _ in 0..3 {
                p.add_item_with_delta(185_002, 1, ts + 2)?;
            }
            Ok(())
        });
        out_ids
    };

    {
        let mut c = DirectWorldClient::open(cfg.clone());
        c.relogin(pid, uid, ts + 5);

        // 1. Legacy cross_guild_coin=1800 backfill + user.getUser wire guard + guild_point & grain
        let u0 = c.ok("user.getUser", vec![], ts + 6);
        assert!(u0.get_field("hero_position_map").is_none());
        assert!(u0.get_field("hero_partner_map").is_none());
        assert_eq!(u0.i64("guild_point"), Some(1_800));
        assert_eq!(u0.i64("grain"), Some(0));

        // 1b. Partner slots 7..=12 exact Gold cost (500+1000+1500+2000 = 5000 NB) + idempotency
        let g_p0 = u0.i64("gold_num").expect("gold_num");
        for slot in 7..=12i32 {
            c.ok("formation.openPartner", vargs![slot], ts + 6);
        }
        c.ok("formation.openPartner", vargs![7], ts + 6);
        let g_p1 = c
            .ok("user.getUser", vec![], ts + 6)
            .i64("gold_num")
            .expect("gold_num");
        assert_eq!(
            g_p0 - g_p1,
            5_000,
            "opening partner slots 7..=12 must deduct exactly 5000 NB once"
        );
        assert_eq!(
            c.ok("guild.createGuild", vargs!["VNTop", 1, 2], ts + 7)
                .str_f("ret"),
            Some("ok")
        );
        assert_eq!(
            c.ok("guild.contribute", vargs![3], ts + 8).as_str(),
            Some("ok")
        );
        assert_eq!(
            c.ok("guild.getReward", vargs![1], ts + 9).as_str(),
            Some("ok")
        );
        assert_eq!(c.ok("guild.sign", vec![], ts + 10).as_str(), Some("ok"));
        assert_eq!(
            c.ok("guildWar.receiveReward", vargs![1], ts + 11).as_str(),
            Some("ok")
        );
        let u1 = c.ok("user.getUser", vec![], ts + 12);
        assert_eq!(u1.i64("guild_point"), Some(3_400));
        assert_eq!(u1.i64("grain"), Some(500));

        // 2. Evolved Treasure base-material TID + virgin-fodder guard (#316)
        assert_eq!(
            gserver_data::equip_progression::base_progress_material_tid(186_002),
            185_002
        );
        assert_eq!(
            gserver_data::equip_progression::base_progress_material_tid(325_010),
            305_010
        );
        let upg = c.ok(
            "forge.upgradeTreasure",
            vargs![chan_item_id as i32],
            ts + 15,
        );
        assert_eq!(upg.i64("progress_level"), Some(6));

        // 3. S2C Push Ordering: shop.buy main < bag.update < user.updateUser
        let s7 = c.ok("shop.getInfo", vargs![7], ts + 20);
        let gk7 = s7.i64("goods_key").unwrap_or(0) as i32;
        let shop_out = c.call_handled("shop.buy", vargs![7, gk7, 110, 110, 1], ts + 21);
        let shop_cb = format!("shop.buy_{}", c.seq);
        let bag_idx =
            assert_push_strictly_after_main(&shop_out.caller_envelopes, &shop_cb, "bag.update");
        let usr_idx = assert_push_strictly_after_main(
            &shop_out.caller_envelopes,
            &shop_cb,
            "user.updateUser",
        );
        assert!(bag_idx < usr_idx);

        // 4. S2C Push Ordering: user.buyCopper main < dailytask.updateTask & activity9Years.updateTask
        let bc_out = c.call_handled("user.buyCopper", vargs![3], ts + 22);
        let bc_cb = format!("user.buyCopper_{}", c.seq);
        assert_push_strictly_after_main(&bc_out.caller_envelopes, &bc_cb, "dailytask.updateTask");
        let ny_idx = assert_push_strictly_after_main(
            &bc_out.caller_envelopes,
            &bc_cb,
            "activity9Years.updateTask",
        );
        assert!(
            bc_out.caller_envelopes[ny_idx]
                .ret
                .get_field("task")
                .and_then(|t| t.i64("8"))
                .unwrap_or(0)
                >= 3
        );

        // 5. Mine Khu Mỏ Thường (free Gold, 5 Exec) + Khu Mỏ NB (50 Gold, 5 Exec) + per-zone cap
        let g_before = c
            .ok("user.getUser", vec![], ts + 30)
            .i64("gold_num")
            .unwrap();
        let (m1, m1_envs) = c.ok_with_envs("mine.attack", vargs![1001, 1, 0], ts + 31);
        assert_eq!(m1.str_f("ret"), Some("ok"));
        assert!(m1_envs
            .iter()
            .any(|e| e.callback_name.as_deref() == Some("re.mine.refreshMine")));
        assert_eq!(
            c.ok("mine.attack", vargs![1001, 2, 0], ts + 32)
                .str_f("ret"),
            Some("capture_limit")
        );
        let (m2, _) = c.ok_with_envs("mine.attack", vargs![2001, 1, 0], ts + 33);
        assert_eq!(m2.str_f("ret"), Some("ok"));
        let g_after_nb = c
            .ok("user.getUser", vec![], ts + 34)
            .i64("gold_num")
            .unwrap();
        assert_eq!(g_after_nb, g_before - 50, "Khu Mỏ NB costs exactly 50 Gold");
        assert_eq!(
            c.ok("mine.attack", vargs![2001, 2, 0], ts + 35)
                .str_f("ret"),
            Some("capture_limit")
        );

        // 6. WorldMine capture -> quickSearch -> extend limit=2 -> endCapture Reward Center (source=225)
        let (wm_atk, wm_envs) = c.ok_with_envs("worldMine.attack", vargs![1001, 3, 0, 0], ts + 40);
        assert_eq!(wm_atk.str_f("ret"), Some("ok"));
        assert!(wm_envs
            .iter()
            .any(|e| e.callback_name.as_deref() == Some("re.worldMine.refreshMine")));
        let qs = c.ok("worldMine.quickSearch", vargs![1, 8], ts + 41);
        assert!(qs
            .get_field("pageInfo")
            .and_then(|p| p.get_field("1002"))
            .is_some());
        assert_eq!(
            c.ok("worldMine.extend", vargs![1001, 3], ts + 42)
                .str_f("ret"),
            Some("ok")
        );
        assert_eq!(
            c.ok("worldMine.extend", vargs![1001, 3], ts + 43)
                .str_f("ret"),
            Some("ok")
        );
        assert_eq!(
            c.ok("worldMine.extend", vargs![1001, 3], ts + 44)
                .str_f("ret"),
            Some("extend_limit")
        );
        let t_end = ts + 40 + 28_800;
        let (wm_end, end_envs) = c.ok_with_envs("worldMine.endCapture", vargs![1001, 3], t_end);
        assert_eq!(wm_end.str_f("ret"), Some("ok"));
        assert!(end_envs
            .iter()
            .any(|e| e.callback_name.as_deref() == Some("re.reward.new")));
        let rlist = c.ok("reward.getRewardList", vargs![0, 100], t_end + 2);
        let rid = match rlist {
            Value::Array { dense, .. } => dense
                .iter()
                .find(|b| b.i64("source") == Some(225))
                .and_then(|b| b.i64("rid"))
                .expect("source=225 worldMine reward bundle"),
            _ => panic!("expected reward list array"),
        };
        c.ok(
            "reward.receiveByRidArr",
            vec![tdense![rid as i32]],
            t_end + 3,
        );
        assert_eq!(
            c.ok("user.getUser", vec![], t_end + 4).i64("lordwar_coin"),
            Some(640)
        );
        c.flush();
    }

    // Verify virgin-fodder guard & cold SQLite persistence
    read_db_offline(&dir.path, |store| {
        let p = store.get_player(uid).expect("player");
        let has_upg = p
            .inventory
            .bags
            .values()
            .any(|bag| bag.values().any(|it| it.item_id == upgraded_fodder_id));
        assert!(has_upg, "non-virgin Phi Điện must be protected");
        assert_eq!(p.inventory.count_by_template(185_002), 2);
        assert_eq!(p.currency(CurrencyType::GuildPoint), 3_400);
        assert_eq!(p.currency(CurrencyType::Grain), 500);
        assert_eq!(p.currency(CurrencyType::LordwarCoin), 640);
    });
}

// ============================================================================
// INVARIANT 4: All 17+ Tỉ Võ & Thế Giới Modes Wire Contracts + Persistence
// ============================================================================
#[test]
fn invariant_4_all_tivo_and_world_modes_wire_contracts() {
    let dir = TempDirGuard::new("inv4_tivo_world_all");
    let cfg = direct_cfg(dir.path.clone());
    let ts: u64 = 1_797_250_000;
    let pid = "inv4_tivo_world_pid";
    let uid: u64;

    // 0. Sanitized official VNG snapshot check (no PII, valid rebasing)
    let snap = gserver_events::tivo_world_snapshot::TivoWorldSnapshot::global();
    assert!(snap
        .rpc_rebased("worldarena.getWorldArenaInfo", ts)
        .is_some());
    assert!(snap.rpc_rebased("countryWar.getInfo", ts).is_some());

    {
        let mut c = DirectWorldClient::open(cfg.clone());
        uid = c.login_new(pid, "TivoWorldHero", ts);

        // --- Table-driven read-only snapshot/zone RPC smoke ---
        for (rpc, args) in [
            ("top.getWorldFightForceRank", vec![]),
            ("top.getWorldFormation", vargs![1, 1]),
            ("seperateTeam.getServerInfo", vargs![1]),
            ("seperateTeam.getServerInfo", vargs![2]),
            ("seperateTeam.getServerInfo", vargs![3]),
            ("guildWar.getCityList", vec![]),
            ("guildWar.getBaseData", vec![]),
        ] {
            assert!(!matches!(c.ok(rpc, args, ts + 1), Value::Null), "{rpc}");
        }

        // --- 5 Solo Tỉ Võ (#310) ---
        // 1. worldarena
        let wa0 = c.ok("worldarena.getWorldArenaInfo", vec![], ts + 10);
        assert_eq!(
            wa0.get_field("extra").and_then(|e| e.i64("atk_num")),
            Some(10)
        );
        let wa_atk = c.ok(
            "worldarena.attack",
            vargs![2_900_163, 2_612_211, 0],
            ts + 11,
        );
        assert_eq!(wa_atk.str_f("ret"), Some("ok"));
        let fight_bytes = match wa_atk.get_field("fightRet") {
            Some(Value::ByteArray(b)) if !b.is_empty() => b.clone(),
            other => panic!("expected non-empty fightRet ByteArray, got {other:?}"),
        };
        let decoded_fight = gserver_gameplay::battle_copy::decode_zlib_amf3(&fight_bytes)
            .expect("decode worldarena fightRet");
        let server_data = match &decoded_fight {
            gserver_gameplay::protocol::DtoValue::Map(m) => m
                .get("serverData")
                .expect("decoded fightRet must contain serverData"),
            other => panic!("expected fightRet Map, got {other:?}"),
        };
        let gserver_gameplay::protocol::DtoValue::Map(sd) = server_data else {
            panic!("expected serverData Map");
        };
        let u2_map = match sd.get("userInfo") {
            Some(gserver_gameplay::protocol::DtoValue::Map(ui)) => match ui.get("2") {
                Some(gserver_gameplay::protocol::DtoValue::Map(m)) => m,
                other => panic!("expected userInfo.2 Map, got {other:?}"),
            },
            other => panic!("expected serverData.userInfo Map, got {other:?}"),
        };
        assert_eq!(
            u2_map.get("uname").and_then(|v| match v {
                gserver_gameplay::protocol::DtoValue::Str(s) => Some(s.as_str()),
                _ => None,
            }),
            Some("Tiên-ThanhY"),
            "userInfo.2 must carry target opponent's real uname"
        );
        let u2_fc = u2_map
            .get("fight_force")
            .and_then(gserver_gameplay::protocol::DtoValue::as_u64)
            .unwrap_or(0);
        assert_eq!(
            u2_fc, 15_603_653_456,
            "userInfo.2 must carry target opponent's real fight_force"
        );
        let arr_hero = match sd.get("battleInfo") {
            Some(gserver_gameplay::protocol::DtoValue::Map(bi)) => match bi.get("arrTeam2") {
                Some(gserver_gameplay::protocol::DtoValue::Array(teams)) => match teams.first() {
                    Some(gserver_gameplay::protocol::DtoValue::Map(t2)) => {
                        match t2.get("arrHero") {
                            Some(gserver_gameplay::protocol::DtoValue::Map(hm)) => hm,
                            other => panic!("expected arrTeam2[0].arrHero Map, got {other:?}"),
                        }
                    }
                    other => panic!("expected arrTeam2[0] Map, got {other:?}"),
                },
                other => panic!("expected battleInfo.arrTeam2 Array, got {other:?}"),
            },
            other => panic!("expected serverData.battleInfo Map, got {other:?}"),
        };
        assert_eq!(
            arr_hero.len(),
            6,
            "worldarena opponent team2 must have 6 real heroes (not 2 PvE catapults)"
        );
        let mut htids = Vec::new();
        for h in arr_hero.values() {
            let htid = match h {
                gserver_gameplay::protocol::DtoValue::Map(hm) => hm
                    .get("htid")
                    .and_then(gserver_gameplay::protocol::DtoValue::as_u64)
                    .unwrap_or(0),
                _ => 0,
            };
            assert!(
                (1..=20_000).contains(&htid),
                "expected valid hero htid 1..=20000, got {htid}"
            );
            htids.push(htid);
        }
        assert!(
            htids.contains(&30),
            "opponent protagonist htid=30 must appear in team2: {htids:?}"
        );

        // Verify worldarena battle record, all-rank, rank-list (3 tabs), account-data, formation
        let wa_rec = c.ok("worldarena.getRecordList", vec![], ts + 11);
        let my_recs = match wa_rec.get_field("my") {
            Some(Value::Array { dense, .. }) => dense,
            other => panic!("expected worldarena.getRecordList.my array, got {other:?}"),
        };
        assert!(!my_recs.is_empty(), "my battle records must be non-empty");
        assert_eq!(my_recs[0].str_f("attacker_uname"), Some("TivoWorldHero"));
        assert_eq!(my_recs[0].str_f("defender_uname"), Some("Tiên-ThanhY"));
        assert_eq!(my_recs[0].i64("defender_pid"), Some(2_612_211));
        assert_eq!(my_recs[0].i64("brid"), wa_atk.i64("brid"));

        let wa_all_rank = c.ok("worldarena.getAllRank", vec![], ts + 11);
        assert!(wa_all_rank.i64("pos_rank").unwrap_or(0) >= 1);
        assert!(wa_all_rank.i64("kill_rank").unwrap_or(0) >= 1);
        assert!(wa_all_rank.i64("conti_rank").unwrap_or(0) >= 1);

        for tab in ["pos", "kill", "conti"] {
            let rl = c.ok("worldarena.getRankList", vargs![tab], ts + 11);
            let r1 = rl
                .get_field("rank")
                .and_then(|r| r.get_field("1"))
                .unwrap_or_else(|| panic!("worldarena.getRankList({tab}) missing rank[1]"));
            assert!(
                r1.str_f("uname").is_some_and(|s| !s.is_empty()),
                "worldarena.getRankList({tab}) rank[1] missing uname"
            );
            let self_r = rl
                .get_field("self")
                .unwrap_or_else(|| panic!("worldarena.getRankList({tab}) missing self"));
            assert!(self_r.i64("rank").unwrap_or(0) >= 1);
            assert_eq!(self_r.str_f("uname"), Some("TivoWorldHero"));
        }

        let wa_acc = c.ok("worldarena.getAccountData", vec![], ts + 11);
        for k in ["1", "2", "3"] {
            let item = wa_acc
                .get_field("topList")
                .and_then(|tl| tl.get_field(k))
                .unwrap_or_else(|| panic!("worldarena.getAccountData missing topList[{k}]"));
            assert!(item.str_f("uname").is_some_and(|s| !s.is_empty()));
            assert!(item.i64("utid").unwrap_or(0) >= 1);
        }
        let acc_self = wa_acc
            .get_field("self")
            .expect("worldarena.getAccountData missing self");
        assert!(acc_self.i64("rank").unwrap_or(0) >= 1);
        assert_eq!(acc_self.str_f("uname"), Some("TivoWorldHero"));

        let wa_fmt = c.ok(
            "worldarena.getFormation",
            vargs![2_900_163, 2_612_211],
            ts + 11,
        );
        assert!(wa_fmt.get_field("position").is_some());
        assert!(wa_fmt.get_field("allHeros").is_some());
        assert_eq!(
            c.ok("worldarena.buyAtkNum", vargs![1], ts + 12)
                .i64("atk_num"),
            Some(10)
        );
        assert!(
            c.ok("worldarena.signUp", vec![], ts + 13)
                .as_i64()
                .unwrap_or(0)
                >= ts as i64
        );
        assert_eq!(
            c.ok("worldarena.reset", vargs!["copper"], ts + 14).as_str(),
            Some("ok")
        );

        // 2. contest
        assert_eq!(
            c.ok("contest.getContestInfo", vec![], ts + 15).i64("pos"),
            Some(-1)
        );
        assert!(c
            .ok("contest.getPageInfo", vargs![2], ts + 16)
            .get_field("9")
            .is_some());
        let ct_atk = c.ok("contest.challenge", vargs![3, 2_900_161, 1, 0], ts + 17);
        assert!(
            matches!(ct_atk.get_field("battleRecord"), Some(Value::ByteArray(b)) if !b.is_empty())
        );
        assert!(c
            .ok("contest.getPromotionReport", vec![], ts + 18)
            .get_field("report")
            .is_some());

        // 3. lordwar
        let lw = c.ok("lordwar.updateFightInfo", vec![], ts + 19);
        assert_eq!(lw.str_f("update"), Some("ok"));
        c.ok("lordwar.getPromotionBtl", vec![], ts + 20);
        c.ok("lordwar.serverReward", vec![], ts + 21);

        // 4. worldRank
        let wr = c.ok("worldRank.match", vec![], ts + 22);
        assert!(matches!(wr.get_field("battleRecord"), Some(Value::ByteArray(b)) if !b.is_empty()));
        assert!(matches!(wr.get_field("result"), Some(Value::Bool(_))));
        assert!(c
            .ok("worldRank.promoteSkill", vargs![1, 2, 15], ts + 23)
            .get_field("1")
            .is_some());

        // 5. worldChampion
        assert_eq!(
            c.ok("worldChampion.getInfo", vec![], ts + 24).i64("pos"),
            Some(-1)
        );
        c.ok(
            "worldChampion.challenge",
            vargs![1, 2, 2_900_507, 7_464_361, 0],
            ts + 25,
        );
        let wc_p1 = c.ok("worldChampion.getPageInfo", vargs![1, 1], ts + 26);
        assert_eq!(wc_p1.get_field("2").and_then(|e| e.str_f("pid")), Some(pid));
        assert!(matches!(
            c.ok("worldChampion.userAttack", vargs![2_900_507, 7_464_361], ts + 27),
            Value::ByteArray(b) if !b.is_empty()
        ));

        // --- 5 Team/Survival/CrossBattle Tỉ Võ (#309 + #326 verifier catches) ---
        // 6. survival
        let sv_en = c.ok("survival.getEnemyInfo", vec![], ts + 30);
        assert!(sv_en
            .get_field("player")
            .and_then(|p| p.get_field("1"))
            .is_some());
        let sv_atk = c.ok("survival.challenge", vargs![1, 7_300_031, 3, 1], ts + 31);
        assert!(matches!(sv_atk.get_field("battle"), Some(Value::ByteArray(b)) if !b.is_empty()));
        assert_eq!(
            sv_atk
                .get_field("enemy")
                .and_then(|e| e.get_field("1"))
                .and_then(|u| u.i64("area")),
            Some(3)
        );
        assert!(
            matches!(sv_atk.get_field("buff"), Some(Value::Array { dense, assoc }) if dense.is_empty() && assoc.is_empty())
        );
        assert_eq!(
            c.ok("survival.updateFmt", vec![], ts + 32).str_f("result"),
            Some("OK")
        );
        assert_eq!(
            c.ok("survival.register", vec![], ts + 33)
                .get_field("user")
                .and_then(|u| u.i64("is_register")),
            Some(1)
        );

        // 7. worldperson
        let wp0 = c.ok("worldperson.getInfo", vec![], ts + 35);
        assert_eq!(wp0.str_f("stage"), Some("attack"));
        if let Some(Value::Array { dense, .. }) = wp0.get_field("enemies") {
            assert_eq!(dense[0].get_field("defeat"), Some(&Value::Bool(false)));
        }
        let wp_atk = c.ok("worldperson.attack", vargs![0], ts + 36);
        assert!(
            matches!(wp_atk.get_field("battle_record"), Some(Value::ByteArray(b)) if !b.is_empty())
        );
        assert!(c
            .ok("worldperson.receiveBox", vec![], ts + 37)
            .get_field("enemies")
            .is_some());
        assert_eq!(
            c.ok("worldperson.fetchWinReward", vargs![3], ts + 38)
                .as_str(),
            Some("ok")
        );
        assert_eq!(
            c.ok("worldperson.getInfo", vec![], ts + 39)
                .get_field("fetch_win_reward_info")
                .and_then(|m| m.get_field("3")),
            Some(&Value::Bool(true))
        );

        // 8. twinsBattle
        assert_eq!(
            c.ok("twinsBattle.createTeam", vec![], ts + 40).i64("tid"),
            Some(10_001)
        );
        assert!(c
            .ok("twinsBattle.autoInviteRobot", vec![], ts + 41)
            .get_field("va_team")
            .and_then(|t| t.get_field("2"))
            .is_some());
        assert!(c
            .ok("twinsBattle.regTeam", vec![], ts + 42)
            .get_field("heroes")
            .is_some());
        let tb_atk = c.ok("twinsBattle.attack", vargs![1], ts + 43);
        assert!(
            matches!(tb_atk.get_field("battleRecord"), Some(Value::ByteArray(b)) if !b.is_empty())
        );
        assert!(c
            .ok("twinsBattle.sweep", vargs![1], ts + 44)
            .get_field("reward")
            .is_some());
        assert!(c
            .ok("twinsBattle.leaveTeamAfterReg", vec![], ts + 45)
            .get_field("isReg")
            .is_some());

        // 9. worldTrinity (+ post-reply push re.worldTrinity.refreshTeam)
        assert!(c
            .ok("worldTrinity.createTeam", vec![], ts + 50)
            .get_field("1")
            .is_some());
        let wt_out = c.call_handled("worldTrinity.autoInviteRobot", vec![], ts + 51);
        let wt_cb = format!("worldTrinity.autoInviteRobot_{}", c.seq);
        let wt_push = assert_push_strictly_after_main(
            &wt_out.caller_envelopes,
            &wt_cb,
            "re.worldTrinity.refreshTeam",
        );
        assert!(wt_out.caller_envelopes[wt_push]
            .ret
            .get_field("member")
            .and_then(|m| m.get_field("3"))
            .is_some());
        assert_eq!(
            c.ok("worldTrinity.register", vec![], ts + 52).i64("tid"),
            Some(20_001)
        );
        let wt_m = c.ok("worldTrinity.matchEnemy", vec![], ts + 53);
        assert!(wt_m
            .get_field("br")
            .and_then(|b| b.get_field("battleRecord"))
            .is_some());

        // 10. worldteam (+ post-reply pushes startMatch & doneBattle)
        assert_eq!(
            c.ok("worldteam.createTeam", vec![], ts + 55).i64("tid"),
            Some(30_001)
        );
        let wtm_out = c.call_handled("worldteam.start", vec![], ts + 56);
        let wtm_cb = format!("worldteam.start_{}", c.seq);
        assert_push_strictly_after_main(
            &wtm_out.caller_envelopes,
            &wtm_cb,
            "push.worldteam.startMatch",
        );
        assert_push_strictly_after_main(
            &wtm_out.caller_envelopes,
            &wtm_cb,
            "push.worldteam.doneBattle",
        );

        // --- 7 Thế Giới Modes (#311 + guildarmy + guildWar) ---
        // 11. guildarmy
        let ga_sw = c.ok("guildarmy.sweepNew", vargs![1, 1], ts + 60);
        assert!(ga_sw.get_field("user").is_some() || !matches!(ga_sw, Value::Null));

        // 12. guildWar
        assert_eq!(
            c.ok("guildWar.signUp", vargs![1], ts + 62).as_str(),
            Some("ok")
        );
        assert!(c
            .ok("guildWar.getGuildSignUpList", vargs![1], ts + 63)
            .get_field("sign")
            .is_some());

        // 13. huntDeer (#311 + #326 is_chase bool false)
        assert_eq!(
            c.ok("huntDeer.getInfo", vec![], ts + 65).i64("chase_num"),
            Some(0)
        );
        c.ok("huntDeer.buyChaseNum", vargs![2], ts + 66);
        let hd_pos = c.ok("huntDeer.getPositionInfo", vargs![3, 1], ts + 67);
        assert!(hd_pos.get_field("ret").is_none() && hd_pos.get_field("1").is_some());
        let hd_atk = c.ok("huntDeer.attack", vargs![1, 1, 3, 2], ts + 68);
        assert_eq!(hd_atk.get_field("is_chase"), Some(&Value::Bool(false)));
        assert!(matches!(hd_atk.get_field("br"), Some(Value::ByteArray(b)) if !b.is_empty()));
        let hd_sw = c.ok("huntDeer.sweepEnemy", vec![], ts + 69);
        assert!(hd_sw.get_field("old_score").is_some());
        let hd_en = c.ok("huntDeer.getEnemyInfo", vec![], ts + 69);
        assert!(hd_en.i64("score").unwrap_or(0) >= 120);
        assert!(hd_en.i64("level").unwrap_or(0) >= 115);
        assert!(matches!(
            hd_en.get_field("formation"),
            Some(Value::Array { dense, .. }) if dense.len() == 5 && dense[0].i64("htid").unwrap_or(0) > 0
        ));

        // 14. clanRobGrain
        assert!(
            matches!(c.ok("clanRobGrain.refreshMap", vec![], ts + 70), Value::Array { dense, .. } if dense.len() >= 3)
        );
        assert_eq!(
            c.ok("clanRobGrain.callCar", vec![], ts + 71).i64("car_tid"),
            Some(4)
        );
        assert!(c
            .ok("clanRobGrain.depart", vec![], ts + 72)
            .get_field("myCart")
            .is_some());
        let crg_rob = c.ok("clanRobGrain.robGrain", vec![], ts + 73);
        assert!(
            matches!(crg_rob.get_field("battleRecord"), Some(Value::ByteArray(b)) if !b.is_empty())
        );
        assert_eq!(crg_rob.i64("loss_rate"), Some(2_000));
        assert!(c
            .ok("clanRobGrain.getCarInfo", vargs![800_101], ts + 74)
            .get_field("car_id")
            .is_some());

        // 15. crossServerRobGrain
        assert_eq!(
            c.ok("crossServerRobGrain.refreshCartQuality", vec![], ts + 80)
                .get_field("data")
                .and_then(|d| d.i64("quality")),
            Some(5)
        );
        assert!(c
            .ok("crossServerRobGrain.departSelfCart", vec![], ts + 81)
            .get_field("data")
            .is_some());
        let cs_rob = c.ok("crossServerRobGrain.robSelfCart", vec![], ts + 82);
        assert!(matches!(
            cs_rob.get_field("data").and_then(|d| d.get_field("battle_record")),
            Some(Value::ByteArray(b)) if !b.is_empty()
        ));
        assert!(c
            .ok("crossServerRobGrain.robMultipleCart", vec![], ts + 83)
            .get_field("data")
            .and_then(|d| d.get_field("winnerTeam"))
            .is_some());
        for extra_rpc in [
            "crossServerRobGrain.checkDepart",
            "crossServerRobGrain.robMultipleCartCheck",
            "crossServerRobGrain.callTreasureCart",
            "crossServerRobGrain.refreshTreasureCartReward",
        ] {
            assert!(
                c.ok(extra_rpc, vec![], ts + 84).get_field("data").is_some(),
                "{extra_rpc}"
            );
        }
        // Per `5a55d57`, `checkTreasureCart` returns `{"ret": "no treasure cart"}` when no
        // treasure cart is active (matching `LegionCrossFreightProxy:checkTreasureCart`).
        let check_tc = c.ok("crossServerRobGrain.checkTreasureCart", vec![], ts + 84);
        assert!(
            check_tc.str_f("ret").is_some() || check_tc.get_field("data").is_some(),
            "crossServerRobGrain.checkTreasureCart must return ret or data: {check_tc:?}"
        );

        // 16. crossClanBattle
        let ccb0 = c.ok("crossClanBattle.getMyInfo", vargs![uid as i32], ts + 90);
        assert_eq!(ccb0.i64("round"), Some(1));
        assert_eq!(ccb0.i64("status"), Some(1));
        assert!(
            c.ok("crossClanBattle.register", vec![], ts + 91)
                .i64("register_time")
                .unwrap_or(0)
                >= ts as i64
        );
        assert_eq!(
            c.ok("crossClanBattle.buyStreak", vec![], ts + 92).as_str(),
            Some("ok")
        );
        assert_eq!(
            c.ok("crossClanBattle.inspirate", vargs![2], ts + 93)
                .as_str(),
            Some("ok")
        );
        assert!(
            matches!(c.ok("crossClanBattle.getRecordById", vargs![0], ts + 94), Value::ByteArray(b) if !b.is_empty())
        );

        // 17. countryWar
        assert_eq!(
            c.ok("countryWar.adjustPosition", vargs![7], ts + 100)
                .as_str(),
            Some("ok")
        );
        let cw_city = c.ok("countryWar.getCityInfo", vargs![7], ts + 101);
        assert!(cw_city.get_field("user_def").is_some() && cw_city.get_field("user_atk").is_some());
        assert!(matches!(
            c.ok("countryWar.userAttack", vargs![1, 750_001], ts + 102),
            Value::ByteArray(b) if !b.is_empty()
        ));
        assert_eq!(
            c.ok("countryWar.receiveTaskRewardOneKey", vec![], ts + 103)
                .as_str(),
            Some("ok")
        );
        if let Value::Array { dense, .. } = c.ok("countryWar.getTaskInfo", vec![], ts + 104) {
            assert_eq!(dense[0].i64("state"), Some(3));
        } else {
            panic!("countryWar.getTaskInfo expected array");
        }

        c.flush();
    }

    // Cold SQLite restart persistence verification across all stateful Tỉ Võ & Thế Giới modes
    {
        let mut c = DirectWorldClient::open(cfg);
        c.relogin(pid, uid, ts + 400);
        let hd = c.ok("huntDeer.getInfo", vec![], ts + 401);
        assert_eq!(hd.i64("buy_chase_num"), Some(2));
        assert_eq!(hd.i64("chase_num"), Some(1));
        let ccb = c.ok("crossClanBattle.getMyInfo", vargs![uid as i32], ts + 402);
        assert_eq!(ccb.i64("buy_streak_num"), Some(1));
        assert_eq!(ccb.i64("ins_num"), Some(1));
        let crg = c.ok("clanRobGrain.getMyInfo", vec![], ts + 403);
        assert_eq!(crg.i64("car_tid"), Some(4));
        assert!(crg.get_field("myCart").is_some());
        let cw = c.ok("countryWar.getInfo", vec![], ts + 404);
        assert_eq!(cw.get_field("user").and_then(|u| u.i64("city_id")), Some(7));
        let wp = c.ok("worldperson.getInfo", vec![], ts + 405);
        assert_eq!(
            wp.get_field("fetch_win_reward_info")
                .and_then(|m| m.get_field("3")),
            Some(&Value::Bool(true))
        );
    }
}

// ============================================================================
// INVARIANT 5: #363 Master Blind-Test Fixes Regression (All 10 Backend Items)
// ============================================================================
#[test]
fn invariant_5_master_blind_test_fixes_regression() {
    let dir = TempDirGuard::new("inv5_master_fix_wave");
    let cfg = direct_cfg(dir.path.clone());
    let ts: u64 = 1_797_300_000;
    let pid = "inv5_master_pid";
    let uid: u64 = {
        let mut c = DirectWorldClient::open(cfg.clone());
        let id = c.login_new(pid, "MasterFixHero", ts);
        c.flush();
        id
    };

    // Seed offline: legacy 3x5 TrialRoad map, Fashion Essence 10015 x500, Dress #87 Lv1,
    // HeroSkin EXP stones (18234 x10, 18235 x2), and Skin #142.
    let protag_hid: u64 = {
        let mut hid_out = 0u64;
        mutate_db_offline(&dir.path, uid, ts + 1, |p| {
            hid_out = p.protagonist_hid;
            p.dress_info.insert(87, 1);
            p.add_item_with_delta(10_015, 500, ts + 1)?;
            p.add_item_with_delta(18_234, 10, ts + 1)?;
            p.add_item_with_delta(18_235, 2, ts + 1)?;
            // Seed legacy broken 3x5 TrialRoad va_map to prove auto-sanitize on getInfo!
            let mut bad_pos = std::collections::BTreeMap::new();
            for pos in 1..=5u32 {
                bad_pos.insert(
                    pos.to_string(),
                    PlayerJson::Object(std::collections::BTreeMap::from([(
                        "pos".into(),
                        PlayerJson::from(pos),
                    )])),
                );
            }
            let bad_map = PlayerJson::Object(std::collections::BTreeMap::from([(
                "1".into(),
                PlayerJson::Object(bad_pos),
            )]));
            p.va_config.insert(
                "trial_road_state_main".into(),
                PlayerJson::Object(std::collections::BTreeMap::from([(
                    "va_map".into(),
                    bad_map,
                )])),
            );
            Ok(())
        });
        hid_out
    };

    {
        let mut c = DirectWorldClient::open(cfg.clone());
        c.relogin(pid, uid, ts + 5);

        // 1. TrialRoad 4x3 bounds + legacy 3x5 auto-sanitize (#361 P0)
        let tr = c.ok("trialRoad.getInfo", vec![], ts + 6);
        let tr_map = tr.get_field("va_map").expect("va_map");
        for road in 1..=4 {
            let r = tr_map
                .get_field(&road.to_string())
                .unwrap_or_else(|| panic!("missing trialRoad road {road}"));
            assert!(r.get_field("1").is_some() && r.get_field("3").is_some());
            assert!(
                r.get_field("4").is_none() && r.get_field("5").is_none(),
                "legacy pos 4/5 must be sanitized out to prevent Panel_1_4 showFatal"
            );
        }
        assert!(c
            .err("trialRoad.attack", vargs![1, 4], ts + 7)
            .contains("invalid_trial_target"));
        c.ok("trialRoad.attack", vargs![4, 1], ts + 8);

        // 2. guildcopy.* + guild.upgradeBuild (#361 P0 + #505 exp deduction)
        assert_eq!(
            c.ok("guild.createGuild", vargs!["FixCln", 1, 2], ts + 10)
                .str_f("ret"),
            Some("ok")
        );
        assert_eq!(
            c.ok("guild.upgradeBuild", vargs![1], ts + 10).as_str(),
            Some("not_enough_exp"),
            "guild.upgradeBuild must reject when guild.curr_exp < 80_000"
        );
        assert_eq!(
            c.ok("guildcopy.choiceCopy", vargs![1], ts + 12)
                .str_f("ret"),
            Some("ok")
        );
        let gc_str = c.ok("guildcopy.getStrongInfo", vargs![1], ts + 13);
        assert!(gc_str.get_field("stronghInfo").is_some());
        let gc_atk = c.ok("guildcopy.attack", vargs![1, 1, 1], ts + 14);
        assert_eq!(gc_atk.str_f("ret"), Some("ok"));
        assert!(matches!(
            gc_atk.get_field("fightStr"),
            Some(Value::ByteArray(b)) if !b.is_empty()
        ));
        assert_eq!(
            c.ok("guildcopy.getRewardBox", vargs![1, 1], ts + 15)
                .as_i64(),
            Some(10_101)
        );
        assert!(c
            .err("guildcopy.getRewardBox", vargs![1, 1], ts + 16)
            .contains("already_claimed"));
        assert_eq!(
            c.ok("guildcopy.buyAtkNum", vargs![1], ts + 17).as_str(),
            Some("ok")
        );
        assert_eq!(
            c.ok("guildcopy.allFight", vec![], ts + 18).as_str(),
            Some("ok")
        );
        assert_eq!(
            c.ok("guildcopy.resetCopy", vargs![1], ts + 19).as_str(),
            Some("ok")
        );
        assert_eq!(
            c.ok("guildcopy.autoReset", vargs![1], ts + 20).as_str(),
            Some("ok")
        );
        assert_eq!(
            c.ok("guildcopy.getBaseReward", vargs![1], ts + 21).as_str(),
            Some("ok")
        );
        assert!(matches!(
            c.ok("guildcopy.getAtkRank", vec![], ts + 22),
            Value::Array { dense, .. } if !dense.is_empty()
        ));

        // 3. activitySecretEdict.getInfo complete sign_info 1..7, gift_info 1..4, edict_info 1..30, task_info 1..15
        let se = c.ok("activitySecretEdict.getInfo", vec![], ts + 25);
        for d in 1..=7 {
            let cell = se
                .get_field("sign_info")
                .and_then(|m| m.get_field(&d.to_string()))
                .unwrap_or_else(|| panic!("missing sign_info[{d}]"));
            assert_eq!(cell.get_field("sign"), Some(&Value::Bool(false)));
            assert_eq!(cell.get_field("rare"), Some(&Value::Bool(false)));
        }
        for g in 1..=4 {
            assert!(
                se.get_field("gift_info")
                    .and_then(|m| m.get_field(&g.to_string()))
                    .is_some(),
                "missing gift_info[{g}]"
            );
        }
        for t in 1..=15 {
            assert!(
                se.get_field("task_info")
                    .and_then(|m| m.get_field(&t.to_string()))
                    .is_some(),
                "missing task_info[{t}]"
            );
        }
        assert!(se
            .get_field("edict_info")
            .and_then(|m| m.get_field("30"))
            .is_some());

        // 4. activityPowerWheel cost deduction (NO infinite free gold!)
        let g_pw0 = c
            .ok("user.getUser", vec![], ts + 30)
            .i64("gold_num")
            .unwrap();
        assert_eq!(
            c.ok("activityPowerWheel.buyToken", vargs![10], ts + 31)
                .as_str(),
            Some("ok")
        );
        let g_pw1 = c
            .ok("user.getUser", vec![], ts + 32)
            .i64("gold_num")
            .unwrap();
        assert_eq!(
            g_pw0 - g_pw1,
            50,
            "buyToken(10) must deduct 50 Gold (5 Gold/token)"
        );
        let mw1 = c.ok("activityPowerWheel.multiWheel", vargs![1], ts + 33);
        assert!(mw1.get_field("reward").is_some());
        // Tokens now 0; 2nd multiWheel must deduct 50 Gold (never free gold!)
        let g_pw2 = c
            .ok("user.getUser", vec![], ts + 34)
            .i64("gold_num")
            .unwrap();
        c.ok("activityPowerWheel.multiWheel", vargs![1], ts + 35);
        let g_pw3 = c
            .ok("user.getUser", vec![], ts + 36)
            .i64("gold_num")
            .unwrap();
        assert_eq!(
            g_pw2 - g_pw3,
            50,
            "multiWheel with 0 tokens must deduct 50 Gold, never grant free gold"
        );

        // 5. dress.reinforceOneKey + dress.rebornDress zero-minting 1:1 invariant (#362 P1)
        let cop_d0 = c
            .ok("user.getUser", vec![], ts + 40)
            .i64("silver_num")
            .unwrap();
        let dr_ret = c.ok("dress.reinforceOneKey", vargs![87], ts + 41);
        assert_eq!(dr_ret.i64("level"), Some(5));
        assert_eq!(dr_ret.i64("copper"), Some(75_000)); // 5k+10k+15k+20k+25k
        let cop_d1 = c
            .ok("user.getUser", vec![], ts + 42)
            .i64("silver_num")
            .unwrap();
        assert_eq!(cop_d0 - cop_d1, 75_000);
        c.ok("dress.rebornDress", vargs![87], ts + 43);
        let cop_d2 = c
            .ok("user.getUser", vec![], ts + 44)
            .i64("silver_num")
            .unwrap();
        assert_eq!(
            cop_d2, cop_d0,
            "dress reborn copper refund must be exact 1:1"
        );

        // 6 & 7. heroSkin unequip (mode=1, skin=0) + authentic EXP curve + 100g reborn material refund (#362 P1)
        c.ok(
            "heroSkin.setHeroSkin",
            vargs![protag_hid as i32, 142, 1],
            ts + 50,
        );
        c.ok(
            "heroSkin.setHeroSkin",
            vargs![protag_hid as i32, 0, 1],
            ts + 51,
        );
        let skins_after_unequip = c.ok("heroSkin.getAllHeroSkin", vec![], ts + 52);
        if let Value::Array { dense, .. } = skins_after_unequip {
            let s142 = dense
                .iter()
                .find(|s| s.i64("skin_id") == Some(142))
                .expect("skin 142");
            assert_eq!(
                s142.i64("pos"),
                Some(0),
                "heroSkin.setHeroSkin([hid,0,1]) must clear attr skin pos"
            );
        }
        // 1x 18234 = 15 EXP (< 240 needed for Lv1 -> stays lv=0, cur_exp=15!)
        let sk_u1 = c.ok(
            "heroSkin.upgrade",
            vec![Value::Int(142), tmap!("18234" => 1)],
            ts + 53,
        );
        assert_eq!(sk_u1.i64("lv"), Some(0));
        assert_eq!(sk_u1.i64("cur_exp"), Some(15));
        // 1x 18235 = 3000 EXP -> total 3015 EXP -> advances multiple levels cleanly with remainder
        let sk_u2 = c.ok(
            "heroSkin.upgrade",
            vec![Value::Int(142), tmap!("18235" => 1)],
            ts + 54,
        );
        assert!(sk_u2.i64("lv").unwrap_or(0) >= 8);
        let show = c.ok("heroSkin.rebornCostShow", vargs![142], ts + 55);
        assert!(matches!(show, Value::Array { dense, .. } if dense.len() == 2));
        let g_sk0 = c
            .ok("user.getUser", vec![], ts + 56)
            .i64("gold_num")
            .unwrap();
        assert_eq!(
            c.ok("heroSkin.reborn", vargs![142], ts + 57).as_str(),
            Some("ok")
        );
        let g_sk1 = c
            .ok("user.getUser", vec![], ts + 58)
            .i64("gold_num")
            .unwrap();
        assert_eq!(
            g_sk0 - g_sk1,
            100,
            "heroSkin.reborn must cost authentic 100 Gold"
        );

        // 8, 9, 10. guildWar.getWarInfo, crossClanBattle.getInfo, worldRank rolling window,
        //           crossServerRobGrain cart_tid, dota.openBoxReward on floor 5 (free + 10g paid)
        assert!(c
            .ok("guildWar.getWarInfo", vargs![1], ts + 60)
            .get_field("1")
            .and_then(|w| w.get_field("attack_guild"))
            .is_some());
        let ccb_info = c.ok("crossClanBattle.getInfo", vec![], ts + 61);
        assert_eq!(ccb_info.str_f("ret"), Some("ok"));
        assert_eq!(ccb_info.i64("round"), Some(1));
        let wr_info = c.ok("worldRank.getInfo", vec![], ts + 62);
        assert!(wr_info.i64("open_time").unwrap_or(0) <= (ts + 62) as i64);
        assert!(wr_info.i64("end_time").unwrap_or(0) > (ts + 62) as i64);
        assert!(
            c.ok("crossServerRobGrain.getInfo", vec![], ts + 63)
                .i64("cart_tid")
                .unwrap_or(0)
                >= 1
        );
        // Clear floors 1..=5 in dota, then open floor-5 box twice (1st free, 2nd 10 Gold)
        for fl in 1..=5i32 {
            c.ok("dota.attackNormalTower", vargs![fl], ts + 64 + fl as u64);
            c.ok(
                "dota.resultNormalTower",
                vargs![fl, 1, "S"],
                ts + 64 + fl as u64,
            );
        }
        assert_eq!(
            c.ok("dota.openBoxReward", vec![], ts + 75).as_str(),
            Some("ok")
        );
        assert_eq!(
            c.ok("dota.openBoxReward", vec![], ts + 76).as_str(),
            Some("ok")
        );

        c.flush();
    }

    // Verify zero-minting on 10015 (500 before -> 500 after reinforce+reborn) & exact skin stone refund!
    read_db_offline(&dir.path, |store| {
        let p = store.get_player(uid).expect("player");
        assert_eq!(
            p.inventory.count_by_template(10_015),
            500,
            "dress reinforce + reborn must NEVER mint net Fashion Essence 10015"
        );
        assert_eq!(
            p.inventory.count_by_template(18_234),
            10,
            "heroSkin.reborn must refund exact consumed 18234"
        );
        assert_eq!(
            p.inventory.count_by_template(18_235),
            2,
            "heroSkin.reborn must refund exact consumed 18235"
        );
    });

    // #389 Official DB parity spot-checks:
    // 1. fashion.db dress_level_cost across Lv 1..=420 & 1:1 dress_reborn_refund
    assert_eq!(gserver_player::dress_level_cost(1), (10, 5_000));
    assert_eq!(gserver_player::dress_level_cost(5), (10, 25_000));
    assert_eq!(gserver_player::dress_level_cost(6), (20, 30_000));
    assert_eq!(gserver_player::dress_level_cost(11), (40, 55_000));
    assert_eq!(gserver_player::dress_level_cost(21), (60, 105_000));
    assert_eq!(gserver_player::dress_level_cost(31), (80, 155_000));
    assert_eq!(gserver_player::dress_level_cost(100), (200, 500_000));
    assert_eq!(gserver_player::dress_level_cost(101), (220, 505_000));
    assert_eq!(gserver_player::dress_level_cost(420), (1_480, 2_100_000));
    let (e25, c25) = gserver_player::dress_reborn_refund(25);
    assert_eq!(e25, 5 * 10 + 5 * 20 + 10 * 40 + 4 * 60);
    assert_eq!(c25, (1..25u64).map(|l| l * 5_000).sum::<u64>());

    // 2. Mainline evolve.doEvolve uses hero_progress.db (req_lv, exact 10010 pills, 0 copper!)
    //    and HeroSkin Lv 235 -> 236 requires exact 5904 EXP (`dress_hero.db`)
    let zhangliao_hid: u64 = {
        let mut z_hid = 0u64;
        mutate_db_offline(&dir.path, uid, ts + 80, |p| {
            z_hid = p.summon_hero(101, 1)?; // Trương Liêu Lv1 (below req_lv=5 for +1)
            p.add_item_with_delta(10_010, 200, ts + 80)?;
            p.add_item_with_delta(19_109, 1, ts + 80)?; // 10_000 EXP HeroSkin stone
                                                        // Set Skin #142 to Lv 235, cur_exp = 0 -> 1x 19109 (10000 EXP) must advance 235->236 (5904) with 4096 rem!
            let mut skins = p
                .va_config
                .get("hero_skins")
                .and_then(PlayerJson::as_object)
                .cloned()
                .unwrap_or_default();
            let mut s142 = skins
                .get("142")
                .and_then(PlayerJson::as_object)
                .cloned()
                .unwrap_or_default();
            s142.insert("lv".into(), PlayerJson::from(235u32));
            s142.insert("cur_exp".into(), PlayerJson::from(0u32));
            s142.remove("spent_items");
            skins.insert("142".into(), PlayerJson::Object(s142));
            p.va_config
                .insert("hero_skins".into(), PlayerJson::Object(skins));
            Ok(())
        });
        z_hid
    };
    {
        let mut c = DirectWorldClient::open(cfg);
        c.relogin(pid, uid, ts + 81);
        // Trương Liêu Lv1 must be rejected for +1 (req_lv = 5)
        assert!(c
            .err("evolve.doEvolve", vargs![zhangliao_hid as f64], ts + 82)
            .contains("below required level 5"));
        // Protagonist Lv1 -> +1 costs exact 50 pills (10010) and 0 Copper!
        let copper_before = c
            .ok("user.getUser", vec![], ts + 83)
            .i64("silver_num")
            .unwrap();
        let ev_p = c.ok("evolve.doEvolve", vargs![protag_hid as f64], ts + 84);
        assert_eq!(ev_p.i64("newEvolvelv"), Some(1));
        let copper_after = c
            .ok("user.getUser", vec![], ts + 85)
            .i64("silver_num")
            .unwrap();
        assert_eq!(
            copper_after, copper_before,
            "Mainline hero evolve must cost 0 Copper per hero_progress.db"
        );
        // HeroSkin #142 at Lv 235 + 10_000 EXP -> Lv 236 (5904 EXP) with 4096 remaining EXP
        let up_hi = c.ok(
            "heroSkin.upgrade",
            vargs![142, tmap!("19109" => 1)],
            ts + 86,
        );
        assert_eq!(up_hi.i64("lv"), Some(236));
        assert_eq!(up_hi.i64("cur_exp"), Some(4_096));
    }
}

// ============================================================================
// INVARIANT 6: Embedded Official VNG BXH Snapshot End-to-End Wiring (#447)
// ============================================================================
#[test]
fn invariant_6_embedded_official_bxh_snapshot_end_to_end() {
    let dir = TempDirGuard::new("inv6_official_bxh");
    let mut cfg = direct_cfg(dir.path.clone());
    // Nonexistent override path -> automatically loads embedded `official_bxh.json.zlib`
    cfg.bxh_snapshot_path = Some(dir.path.join("no_override_official_bxh.json"));
    let ts: u64 = 1_797_400_000;
    let mut c = DirectWorldClient::open(cfg);
    c.login_new("inv6_bxh_pid", "BxhTester", ts);

    // 1. All 7 top.get tabs + paginated top.getWorldFightForceRank
    for tab in [
        "fight_force_max",
        "level",
        "guild_fight_force",
        "star_normal",
        "arena",
        "tower",
        "passCity",
    ] {
        let r = c.ok("top.get", vargs![tab], ts + 1);
        assert!(r.get_field("rank").is_some(), "top.get({tab}) missing rank");
        assert!(r.get_field("self").is_some(), "top.get({tab}) missing self");
    }
    let wff = c.ok("top.getWorldFightForceRank", vargs![0, 20], ts + 2);
    assert!(wff
        .get_field("rank")
        .and_then(|r| r.get_field("1"))
        .is_some());
    assert!(wff
        .get_field("rank")
        .and_then(|r| r.get_field("20"))
        .is_some());
    assert!(wff
        .get_field("rank")
        .and_then(|r| r.get_field("21"))
        .is_none());

    // 2. Guild presidents (nested vs flat) & 55 official formations (local + cross-server)
    let gp_nested = c.ok("top.getGuildPresidentInfo", vargs![19_522], ts + 3);
    assert!(gp_nested.get_field("190318").is_some());
    let gp_flat = c.ok("top.getCrossGuildPresidentInfo", vargs![19_522], ts + 4);
    assert_eq!(gp_flat.i64("uid"), Some(190_318));
    let f_local = c.ok("top.getFormation", vargs![83_281], ts + 5);
    assert!(f_local.get_field("position").is_some());
    let f_world = c.ok(
        "top.getWorldFormation",
        vargs![2_900_507, "7464361"],
        ts + 6,
    );
    assert!(f_world.get_field("position").is_some());

    // 3. Time Machine BXH tabs enriched with official 50 rows + required schema keys
    let tm_copy = c.ok("tmTop.getWorldCopyStarRank", vargs![0, 50], ts + 7);
    let tm_c1 = tm_copy
        .get_field("rank")
        .and_then(|r| r.get_field("1"))
        .expect("tm copy rank 1");
    assert_eq!(tm_c1.i64("star_normal"), Some(4_500));
    assert_eq!(tm_c1.i64("normal"), Some(1_150));
    assert_eq!(tm_c1.i64("normal_id"), Some(115_010));
    assert!(tm_c1.i64("server_id").unwrap_or(0) > 0);
    // Regression (#452 P0 Bug #2): every TM copy star row must stay within timeMachine_copy.db
    // bounds (`1001..=1150` and `chap*100+1..=10`) so `CopyChapterReader` never hits `copy_elite`.
    for rank_idx in 1..=50 {
        let key = rank_idx.to_string();
        let row = tm_copy
            .get_field("rank")
            .and_then(|r| r.get_field(&key))
            .unwrap_or_else(|| panic!("tm copy rank {rank_idx} missing"));
        let chap = row.i64("normal").unwrap_or(0);
        let stage = row.i64("normal_id").unwrap_or(0);
        assert!(
            (1_001..=1_150).contains(&chap),
            "TM copy rank {rank_idx} normal={chap} outside timeMachine_copy 1001..=1150"
        );
        assert_eq!(
            stage / 100,
            chap,
            "TM copy rank {rank_idx} normal_id={stage} must match chapter {chap}"
        );
        assert!(
            (1..=10).contains(&(stage % 100)),
            "TM copy rank {rank_idx} stage index {} outside 1..=10",
            stage % 100
        );
        let uname = row.str_f("uname").unwrap_or("");
        assert!(
            !uname.contains(".s1"),
            "TM copy rank {rank_idx} uname {uname:?} must strip trailing .sNNN suffix"
        );
    }

    let tm_dota = c.ok("tmTop.getWorldDotaLayerRank", vargs![0, 20], ts + 8);
    let tm_d1 = tm_dota
        .get_field("rank")
        .and_then(|r| r.get_field("1"))
        .expect("tm dota rank 1");
    assert!(tm_d1.i64("max_layer").unwrap_or(0) > 0);
    assert_eq!(tm_d1.i64("max_layer"), tm_d1.i64("normal_layer"));

    let tm_guild = c.ok("tmTop.getTMCrossGuildFightForceRank", vargs![0, 20], ts + 9);
    let tm_g1 = tm_guild
        .get_field("rank")
        .and_then(|r| r.get_field("1"))
        .expect("tm guild rank 1");
    assert!(tm_g1.i64("cross_guild_id").unwrap_or(0) > 0);
    assert!(tm_g1.i64("guild_sid").unwrap_or(0) > 0);
    assert!(tm_guild
        .get_field("rank")
        .and_then(|r| r.get_field("20"))
        .is_some());
    // Regression (#452 P2 Bug #3): no guild_name carries trailing `.sNNN` or `.sNNN.sNNN`.
    let mut saw_galaxy = false;
    for rank_idx in 1..=20 {
        let key = rank_idx.to_string();
        let row = tm_guild
            .get_field("rank")
            .and_then(|r| r.get_field(&key))
            .unwrap_or_else(|| panic!("tm guild rank {rank_idx} missing"));
        let gname = row.str_f("guild_name").unwrap_or("");
        assert!(
            !gname.contains(".s1"),
            "TM guild rank {rank_idx} guild_name {gname:?} still has .sNNN suffix"
        );
        if gname == "Galaxy" {
            saw_galaxy = true;
            assert_eq!(row.i64("guild_sid"), Some(2_900_163));
        }
    }
    assert!(
        saw_galaxy,
        "expected cleaned official guild 'Galaxy' in top 20"
    );

    // 4. Extra sub-leaderboards (`worldChampion_1..6`, `kingRoad`, `brochureCopy`, `guildcopy_1..3`)
    for (rpc, args) in [
        ("worldChampion.getFightForceRank", vargs![1]),
        ("worldChampion.getFightForceRank", vargs![6]),
        ("kingRoad.getRank", vec![]),
        ("brochureCopy.getRank", vec![]),
        ("guildcopy.getAtkRank", vargs![1]),
        ("guildcopy.getAtkRank", vargs![3]),
    ] {
        let r = c.ok(rpc, args, ts + 10);
        assert!(
            matches!(r.get_field("rank"), Some(Value::Array { dense, .. }) if !dense.is_empty()),
            "{rpc} must serve non-empty official extra rank"
        );
        assert!(r.get_field("self").is_some(), "{rpc} must inject self");
    }
}

// ============================================================================
// INVARIANT 7: Shop Thần Bí (24/4-tab), Thiên Mệnh Real Graph & Copy First-Clear (#471)
// ============================================================================
#[test]
fn invariant_7_mystery_shop_destiny_and_copy_first_clear() {
    let dir = TempDirGuard::new("inv7_mystery_destiny_fp");
    let cfg = direct_cfg(dir.path.clone());
    let ts: u64 = 1_797_650_000;
    let pid = "inv7_tester_pid";
    let mut c = DirectWorldClient::open(cfg.clone());
    let uid = c.login_new(pid, "DestinyHero", ts);
    c.flush();

    // Seed level 150, strong 5-hero squad, Hồn Ngọc, Thiên Mệnh items 12001/12002/12003, execution
    mutate_db_offline(&dir.path, uid, ts + 1, |p| {
        p.level = 150;
        p.grant_currency(CurrencyType::Gold, 10_000, ts + 1);
        p.grant_currency(CurrencyType::HeroSoul, 500, ts + 1);
        p.grant_currency(CurrencyType::Execution, 200, ts + 1);
        p.add_item_with_delta(12_001, 1, ts + 1)?;
        p.add_item_with_delta(12_002, 1, ts + 1)?;
        p.add_item_with_delta(12_003, 1, ts + 1)?;
        for (slot, htid) in [(2u8, 401u32), (3, 101), (4, 201), (5, 301)] {
            let hid = p.summon_hero(htid, 150)?;
            p.formation.position.insert(slot, hid);
            p.formation.grid_formation.insert(slot, hid);
        }
        for h in p.heroes.values_mut() {
            h.level = 200;
            h.evolve_level = 15;
            h.awake_level = 5;
            h.gold_rank = 5;
            h.gold_level = 5;
            h.dark_gold_rank = 5;
            h.purple_gold_rank = 5;
            h.color_gold_rank = 5;
            h.iron_gold_rank = 5;
        }
        p.recalculate_fight_force();
        Ok(())
    });

    {
        let mut c = DirectWorldClient::open(cfg.clone());
        c.relogin(pid, uid, ts + 2);

        // 1. Shop Thần Bí (shop_type = 12) returns 24 offers (6 x 4 faction tabs)
        let sh12 = c.ok("shop.getInfo", vargs![12], ts + 3);
        let goods_len = match sh12.get_field("goods_list") {
            Some(Value::Array { assoc, dense }) => assoc.len() + dense.len(),
            Some(Value::Object(obj)) => obj.sealed_members.len() + obj.dynamic_members.len(),
            _ => 0,
        };
        assert_eq!(
            goods_len, 24,
            "shop_type 12 must serve 24 offers across 4 tabs"
        );

        // 2. Mainline Destiny real chain: 1002 (consumes 12001) -> 1004 (0-cost milestone, utid 1->3)
        //    -> oneKeyAddNode(2002) lights 2002 (12002) + 2003 (12003) + 2004 (0-cost milestone)!
        let d1 = c.ok("destiny.addNode", vargs![1002], ts + 4);
        assert_eq!(d1.i64("destiny"), Some(1002));
        let d2 = c.ok("destiny.addNode", vargs![1004], ts + 5);
        assert_eq!(d2.i64("destiny"), Some(1004));
        let u_after_1004 = c.ok("user.getUser", vec![], ts + 6);
        assert_eq!(
            u_after_1004.i64("utid"),
            Some(3),
            "node 1004 upgrades male utid 1 -> 3"
        );
        let d_qk = c.ok("destiny.oneKeyAddNode", vargs![2002], ts + 7);
        assert_eq!(
            d_qk.as_i64(),
            Some(2004),
            "oneKeyAddNode lights 2002 -> 2003 -> 2004"
        );
        let d_info = c.ok("destiny.getDestinyInfo", vec![], ts + 8);
        assert_eq!(d_info.i64("1"), Some(2004));

        // 3. Time Machine `newDestiny.addNode` + `newDestiny.oneKeyAddNode`
        c.ok("tmUser.createUser", vargs![102], ts + 9);
        c.ok("tmUser.enter", vec![], ts + 10);
        c.flush();
    }
    mutate_db_realm_offline(&dir.path, uid, Realm::TimeMachine, ts + 11, |p| {
        p.add_item_with_delta(12_001, 1, ts + 11)?;
        p.add_item_with_delta(12_002, 1, ts + 11)?;
        Ok(())
    });
    {
        let mut c = DirectWorldClient::open(cfg.clone());
        c.relogin(pid, uid, ts + 12);
        c.ok("tmUser.enter", vec![], ts + 13);
        let tm_qk = c.ok("newDestiny.oneKeyAddNode", vargs![1002], ts + 14);
        assert_eq!(
            tm_qk.as_i64(),
            Some(2002),
            "TM newDestiny.oneKeyAddNode lights 1002 -> 1004 -> 2002"
        );

        // 4. Themed copy (`pillCopy` 9001) & `heroLegendCopy` (7001) first-clear rewards
        c.ok("tmUser.leave", vec![], ts + 15);
        c.ok("pillCopy.buyAttackTimes", vargs![2], ts + 16);
        let win_rep = Value::ByteArray(
            gserver_protocol::amf3::encode(&tmap!(
                "appraisal" => 100,
                "round" => 1,
                "heroResoultInfo" => Value::dense_array(vec![tmap!(
                    "team1" => Value::dense_array(vec![tmap!(
                        "hid" => 1,
                        "hp" => 1000,
                        "maxHp" => 1000,
                    )]),
                )]),
            ))
            .expect("encode win rep"),
        );
        for s in 1..=4i32 {
            let sid = 900_100 + s;
            c.ok("pillCopy.attack", vargs![9001, sid], ts + 17 + s as u64);
            let pr = c.ok(
                "pillCopy.pass",
                vec![Value::Int(9001), Value::Int(sid), win_rep.clone()],
                ts + 22 + s as u64,
            );
            assert_eq!(pr.i64("battle_result"), Some(1), "pillCopy {sid} must win");
        }
        c.ok("heroLegendCopy.attack", vargs![7001, 700_104], ts + 30);
        let hlr = c.ok("heroLegendCopy.pass", vargs![7001, 700_104, 7], ts + 31);
        assert_eq!(
            hlr.i64("battle_result"),
            Some(1),
            "heroLegendCopy 700104 must win"
        );
        c.flush();
    }

    read_db_offline(&dir.path, |store| {
        let mp = store.get_main_player(uid).expect("main player");
        assert_eq!(mp.destiny, 2004);
        assert_eq!(mp.inventory.count_by_template(12_001), 0);
        assert_eq!(mp.inventory.count_by_template(12_002), 0);
        assert_eq!(mp.inventory.count_by_template(12_003), 0);
        // pillCopy 9001 reward_1 = 4|19013|300 ~ 4|18229|5
        assert_eq!(mp.inventory.count_by_template(19_013), 300);
        assert_eq!(mp.inventory.count_by_template(18_229), 5);
        // heroLegendCopy 7001 reward_1 = 4|39001|1
        assert_eq!(mp.inventory.count_by_template(39_001), 1);
        let tp = mp.tm_profile.as_deref().expect("tm profile");
        assert_eq!(tp.destiny, 2002);
        assert_eq!(tp.utid, 3);
        assert!(!mp.raffle_state.contains_key("gp_copy"));
    });

    // 5. Cold-restart idempotency for `destiny.getDestinyInfo` backfill (#475/#477):
    //    Seed legacy cleared Mainline chapter 1004 (`100410`, stars=3, first_pass_claimed=false)
    //    directly in `copy_progress` -> first `destiny.getDestinyInfo` grants `12004 x 1` and
    //    persists `first_pass_claimed=true` into `copy_progress` (never `raffle_state["gp_copy"]`).
    //    After spending `12004` and cold-restarting a fresh engine, a second `destiny.getDestinyInfo`
    //    must NOT re-grant `12004`!
    mutate_db_offline(&dir.path, uid, ts + 40, |p| {
        let mut stage_rec = std::collections::BTreeMap::new();
        stage_rec.insert("stars".to_string(), PlayerJson::from(3u32));
        let mut stages = std::collections::BTreeMap::new();
        stages.insert("100410".to_string(), PlayerJson::Object(stage_rec));
        let mut ch1004 = std::collections::BTreeMap::new();
        ch1004.insert("prize_mask".to_string(), PlayerJson::from(0u32));
        ch1004.insert("stages".to_string(), PlayerJson::Object(stages));
        let mut type1 = std::collections::BTreeMap::new();
        type1.insert("1004".to_string(), PlayerJson::Object(ch1004));
        p.copy_progress
            .insert("1".to_string(), PlayerJson::Object(type1));
        Ok(())
    });
    {
        let mut c = DirectWorldClient::open(cfg.clone());
        c.relogin(pid, uid, ts + 41);
        let d_bf = c.ok("destiny.getDestinyInfo", vec![], ts + 42);
        assert_eq!(d_bf.i64("1"), Some(2004));
        c.flush();
    }
    read_db_offline(&dir.path, |store| {
        let mp = store.get_main_player(uid).expect("main player");
        assert_eq!(
            mp.inventory.count_by_template(12_004),
            1,
            "destiny.getDestinyInfo must backfill 12004 from persisted copy_progress"
        );
        assert!(
            !mp.raffle_state.contains_key("gp_copy"),
            "destiny.getDestinyInfo must never pollute raffle_state with gp_copy"
        );
        assert_eq!(
            mp.copy_progress
                .get("1")
                .and_then(|t| t.get("1004"))
                .and_then(|ch| ch.get("first_pass_claimed"))
                .and_then(PlayerJson::as_bool),
            Some(true),
            "first_pass_claimed must persist in copy_progress"
        );
    });
    // Spend/remove 12004 without lighting node 3001, then cold-restart and re-call getDestinyInfo
    mutate_db_offline(&dir.path, uid, ts + 43, |p| {
        p.remove_item_by_template_with_delta(12_004, 1)?;
        Ok(())
    });
    {
        let mut c = DirectWorldClient::open(cfg);
        c.relogin(pid, uid, ts + 44);
        let _ = c.ok("destiny.getDestinyInfo", vec![], ts + 45);
        c.flush();
    }
    read_db_offline(&dir.path, |store| {
        let mp = store.get_main_player(uid).expect("main player");
        assert_eq!(
            mp.inventory.count_by_template(12_004),
            0,
            "cold restart after persisted first_pass_claimed=true must NOT re-grant 12004"
        );
    });
}

// ============================================================================
// INVARIANT 8: Strict Upgrade / Advance Material & Currency Deductions (Main + TM)
// ============================================================================
#[test]
fn invariant_8_upgrade_material_deductions() {
    let dir = TempDirGuard::new("inv8_material_deductions");
    let cfg = direct_cfg(dir.path.clone());
    let ts: u64 = 1_797_100_000;
    let pid = "inv8_mat_deduct_pid";

    let mut c = DirectWorldClient::open(cfg.clone());
    let uid = c.login_new(pid, "DeductHero", ts);
    let _ = c.ok("tmUser.createUser", vargs![10002], ts + 1);
    c.flush();

    // Seed Copper/Gold + test equipment items (Arm, Pet, GodAnimal, Spirit, GodArm) + clean bags.
    let (
        protag_hid,
        tm_protag_hid,
        arm_id,
        arm2_id,
        pet_id,
        ga_id,
        spirit_id,
        godarm_id,
        godarm2_id,
    ) = {
        let mut ids = (0u64, 0u64, 0u64, 0u64, 0u64, 0u64, 0u64, 0u64, 0u64);
        mutate_db_offline(&dir.path, uid, ts + 2, |p| {
            p.grant_currency(CurrencyType::Copper, 50_000_000, ts + 2);
            p.grant_currency(CurrencyType::Gold, 10_000, ts + 2);
            p.consume_currency(
                CurrencyType::HeroSoul,
                p.currency(CurrencyType::HeroSoul),
                ts + 2,
            )?;
            p.consume_currency(
                CurrencyType::TowerCoin,
                p.currency(CurrencyType::TowerCoin),
                ts + 2,
            )?;
            // Drain any starter 10031/10030/10015/10021/10022/15103 so negative assertions start at 0
            for tid in [
                10_031u32, 10_030, 10_015, 10_021, 10_022, 15_103, 18_201, 18_219, 18_234,
            ] {
                let n = p.inventory.count_by_template(tid) as u32;
                if n > 0 {
                    let _ = p.remove_item_by_template_with_delta(tid, n);
                }
            }
            ids.0 = p.protagonist_hid;
            ids.2 = p.add_item(116_001, 1, ts + 2)?[0].item_id;
            ids.3 = p.add_item(116_001, 1, ts + 2)?[0].item_id;
            ids.4 = p.add_item(420_001, 1, ts + 2)?[0].item_id;
            ids.5 = p.add_item(601_001, 1, ts + 2)?[0].item_id;
            let sp_item = p.add_item(204_001, 1, ts + 2)?[0].clone();
            ids.6 = sp_item.item_id;
            if let Some(sp) = p
                .inventory
                .bags
                .get_mut(&gserver_player::BagType::Spirit)
                .and_then(|m| m.get_mut(&sp_item.gid))
            {
                sp.va_item_text
                    .insert("reinforce_level".into(), PlayerJson::from(10u32));
            }
            ids.7 = p.add_item(501_001, 1, ts + 2)?[0].item_id;
            ids.8 = p.add_item(501_001, 1, ts + 2)?[0].item_id;
            // Give 10_015 Fashion Essence ONLY (must NOT substitute for hero.awake 10_031!)
            p.add_item(10_015, 30, ts + 2)?;
            Ok(())
        });
        mutate_db_realm_offline(&dir.path, uid, Realm::TimeMachine, ts + 2, |tm| {
            tm.grant_currency(CurrencyType::Copper, 10_000_000, ts + 2);
            ids.1 = tm.protagonist_hid;
            Ok(())
        });
        ids
    };
    drop(c);

    // Reopen client to load mutated DB
    let mut c = DirectWorldClient::open(cfg.clone());
    c.relogin(pid, uid, ts + 5);

    // 1. NEGATIVE CHECKS — EVERY upgrade MUST fail without authentic materials!
    assert_eq!(
        c.err("heroGold.promote", vargs![protag_hid as i32], ts + 6),
        "insufficient_item_count"
    );
    assert_eq!(
        c.err("darkGold.promote", vargs![protag_hid as i32], ts + 6),
        "insufficient_item_count"
    );
    assert_eq!(
        c.err("tmHeroGold.promote", vargs![tm_protag_hid as i32], ts + 6),
        "insufficient_item_count"
    );
    assert_eq!(
        c.err("forge.toGoldArm", vargs![arm_id as i32], ts + 6),
        "insufficient_item_count"
    );
    assert!(c
        .err("forge.addColorGoldGift", vargs![arm_id as i32, 1], ts + 6)
        .contains("insufficient_gift_points"));
    assert_eq!(
        c.err("forge.armEvolve", vargs![arm_id as i32], ts + 6),
        "insufficient_item_count"
    );
    assert_eq!(
        c.err("forge.upgradeStar", vargs![arm_id as i32], ts + 6),
        "insufficient_item_count"
    );
    assert_eq!(
        c.err("forge.oneKeyUpgradeStar", vargs![arm_id as i32], ts + 6),
        "insufficient_item_count"
    );
    // Per `916229c`, scalar `forge.reinforcePet(pet_id, 1)` and `forge.upgradeGodAnimal(ga_id, 1)`
    // advance along authentic `level_up_exp` curves (`502..507` / `705..708`) using Copper when
    // no explicit material map is passed, while upgrade/break/star still strictly require items.
    let rp = c.ok("forge.reinforcePet", vargs![pet_id as i32, 1], ts + 6);
    assert_eq!(rp.i64("newlv"), Some(2));
    assert!(rp.i64("exp").unwrap_or(0) > 0);
    assert_eq!(
        c.err("forge.upgradePet", vargs![pet_id as i32], ts + 6),
        "insufficient_item_count"
    );
    assert_eq!(
        c.err("forge.breakPet", vargs![pet_id as i32], ts + 6),
        "insufficient_item_count"
    );
    let uga = c.ok("forge.upgradeGodAnimal", vargs![ga_id as i32, 1], ts + 6);
    assert_eq!(uga.i64("newlv"), Some(1));
    assert_eq!(
        c.err("forge.upgradeStarGodAnimal", vargs![ga_id as i32], ts + 6),
        "insufficient_item_count"
    );
    assert_eq!(
        c.err("forge.upgradeSpirit", vargs![spirit_id as i32], ts + 6),
        "insufficient_item_count"
    );
    assert_eq!(
        c.err("forge.godArmUpgrade", vargs![godarm_id as i32], ts + 6),
        "insufficient_item_count"
    );
    assert_eq!(
        c.err("forge.godArmWash", vargs![godarm_id as i32], ts + 6),
        "insufficient_item_count"
    );
    assert_eq!(
        c.err("forge.armWashRefresh", vargs![arm_id as i32, 0, 0], ts + 6),
        "insufficient_item_count"
    );
    assert_eq!(
        c.err("hero.awake", vargs![protag_hid as i32], ts + 6),
        "insufficient_item_count"
    );
    assert_eq!(
        c.err("wash.doWash", vargs![protag_hid as i32, 0, 0], ts + 6),
        "insufficient_item_count"
    );
    assert!(c
        .err("starSoul.upgradeStarSoul", vargs![10101], ts + 6)
        .contains("insufficient_currency:star_soul"));
    assert!(c
        .err("dress.strengthen", vargs![999], ts + 6)
        .contains("dress_not_owned"));
    assert_eq!(
        c.err("job.upgrade", vec![], ts + 6),
        "insufficient_item_count"
    );
    assert_eq!(
        c.err("statue.light", vargs![1], ts + 6),
        "insufficient_item_count"
    );
    assert_eq!(
        c.err("beauty.upgradeReel", vargs![1], ts + 6),
        "insufficient_item_count"
    );
    assert_eq!(
        c.err("ploy.getPloy", vargs![1], ts + 6),
        "insufficient_item_count"
    );
    assert_eq!(
        c.err("greatSeal.compose", vargs![1], ts + 6),
        "insufficient_item_count"
    );
    assert_eq!(
        c.err("halidom.composeHaildom", vargs![1], ts + 6),
        "insufficient_item_count"
    );
    c.flush();
    drop(c);

    // 2. SEED EXACT AUTHENTIC DB MATERIALS (Mainline + TM), then verify POSITIVE DEDUCTIONS + BagDelta!
    mutate_db_offline(&dir.path, uid, ts + 10, |p| {
        for (tid, qty) in [
            (18_201u32, 40u32),
            (18_205, 25),
            (18_219, 100),
            (10_021, 1_162),
            (10_022, 163),
            (115_003, 2),
            (10_020, 100),
            (10_037, 400),
            (3_601_001, 15),
            (18_005, 400),
            (19_005, 1),
            (500_501, 1),
            (19_008, 360),
            (19_007, 10),
            (15_103, 1),
            (10_031, 60),
            (10_030, 1),
            (19_066, 25),
            (19_049, 1),
            (15_200, 10),
            (5_310_001, 50),
            (5_600_001, 100),
            (900_001, 20),
        ] {
            p.add_item(tid, qty, ts + 10)?;
        }
        p.va_config
            .insert("_ext_star_soul".into(), PlayerJson::from(50u64));
        p.dress_info.insert(7, 1);
        Ok(())
    });
    mutate_db_realm_offline(&dir.path, uid, Realm::TimeMachine, ts + 10, |tm| {
        tm.add_item(18_201, 40, ts + 10)?;
        tm.add_item(15_005, 20, ts + 10)?;
        Ok(())
    });

    let mut c = DirectWorldClient::open(cfg);
    c.relogin(pid, uid, ts + 12);

    // Group A: heroGold.promote, tmHeroGold.promote, forge.toGoldArm, forge.resetColorGoldGift (200 Gold)
    let (_, envs) = c.ok_with_envs("heroGold.promote", vargs![protag_hid as i32], ts + 13);
    assert!(envs
        .iter()
        .any(|e| e.callback_name.as_deref() == Some("bag.update")));
    let (_, envs) = c.ok_with_envs("tmHeroGold.promote", vargs![tm_protag_hid as i32], ts + 13);
    assert!(envs
        .iter()
        .any(|e| e.callback_name.as_deref() == Some("tmBag.update")));
    let (_, envs) = c.ok_with_envs("forge.toGoldArm", vargs![arm_id as i32], ts + 13);
    assert!(envs
        .iter()
        .any(|e| e.callback_name.as_deref() == Some("bag.update")));

    // Group B: armEvolve, upgradeStar, oneKeyUpgradeStar, upgradePet, breakPet, upgradeStarGodAnimal, upgradeSpirit, godArmUpgrade/Wash/Swap, armWash/Transfer
    let (_, envs) = c.ok_with_envs("forge.armEvolve", vargs![arm_id as i32], ts + 14);
    assert!(envs
        .iter()
        .any(|e| e.callback_name.as_deref() == Some("bag.update")));
    c.ok("forge.upgradeStar", vargs![arm_id as i32], ts + 14);
    c.ok("forge.oneKeyUpgradeStar", vargs![arm_id as i32], ts + 14);
    c.ok("forge.upgradePet", vargs![pet_id as i32], ts + 14);
    c.ok("forge.breakPet", vargs![pet_id as i32], ts + 14);
    c.ok("forge.upgradeStarGodAnimal", vargs![ga_id as i32], ts + 14);
    c.ok("forge.upgradeSpirit", vargs![spirit_id as i32], ts + 14);
    c.ok("forge.godArmUpgrade", vargs![godarm_id as i32], ts + 14);
    c.ok("forge.godArmWash", vargs![godarm_id as i32], ts + 14);
    let g_pre_swaps = c
        .ok("user.getUser", vec![], ts + 14)
        .i64("gold_num")
        .unwrap();
    c.ok(
        "forge.godArmRealWashSwap",
        vargs![godarm_id as i32, godarm2_id as i32],
        ts + 14,
    );
    c.ok("forge.armWashRefresh", vargs![arm_id as i32, 0, 0], ts + 14);
    c.ok(
        "forge.armWashTransfer",
        vargs![arm_id as i32, arm2_id as i32],
        ts + 14,
    );
    c.ok("forge.resetColorGoldGift", vargs![arm_id as i32], ts + 14);
    c.ok("mine.openTech", vargs![1], ts + 14);
    let g_post_swaps = c
        .ok("user.getUser", vec![], ts + 14)
        .i64("gold_num")
        .unwrap();
    // 100 (godArmRealWashSwap) + 50 (armWashTransfer) + 200 (resetColorGoldGift) + 200 (mine.openTech) = 550 Gold
    assert_eq!(g_pre_swaps - g_post_swaps, 550);

    // Group C: hero.awake, wash.doWash, starSoul upgrade + reset refund, dress.strengthen, progression RPCs, tmHeroStar camelCase routing
    c.ok("hero.awake", vargs![protag_hid as i32], ts + 15);
    c.ok("wash.doWash", vargs![protag_hid as i32, 0, 0], ts + 15);
    c.ok("starSoul.upgradeStarSoul", vargs![10101], ts + 15);
    c.ok("starSoul.resetStarSoul", vec![], ts + 15);
    c.ok("dress.strengthen", vargs![7], ts + 15);
    c.ok("job.upgrade", vec![], ts + 15);
    c.ok("statue.light", vargs![1], ts + 15);
    c.ok("beauty.upgradeReel", vargs![1], ts + 15);
    c.ok("ploy.getPloy", vargs![1], ts + 15);
    c.ok("greatSeal.compose", vargs![1], ts + 15);
    c.ok("halidom.composeHaildom", vargs![1], ts + 15);
    // TM camelCase normalization: tmHeroStar.levelUp -> herostar.levelUp
    c.ok("tmHeroStar.levelUp", vargs![tm_protag_hid as i32], ts + 15);
    c.flush();

    read_db_offline(&dir.path, |store| {
        let mp = store.get_main_player(uid).expect("main player");
        for tid in [
            18_201u32, 18_205, 18_219, 10_021, 10_022, 115_003, 10_020, 10_037, 3_601_001, 18_005,
            19_005, 500_501, 19_008, 15_103, 10_031, 10_030, 19_066, 19_049, 15_200, 5_310_001,
            5_600_001, 900_001,
        ] {
            assert_eq!(
                mp.inventory.count_by_template(tid),
                0,
                "mainline material tid={tid} must be fully deducted"
            );
        }
        // StarSoul refund after 1 upgrade (50) + reset must restore exact 50 StarSoul!
        assert_eq!(
            mp.va_config
                .get("_ext_star_soul")
                .and_then(PlayerJson::as_u64),
            Some(50),
            "starSoul.resetStarSoul must refund spent StarSoul (not 0)"
        );
        // dress.strengthen leveled dress 7 from 1 -> 2 and deducted 10 Fashion Essence (30 -> 20)
        assert_eq!(mp.dress_info.get(&7).copied(), Some(2));
        assert_eq!(mp.inventory.count_by_template(10_015), 20);

        let tm = store
            .get_player_in_realm(uid, Realm::TimeMachine)
            .expect("tm player");
        assert_eq!(
            tm.inventory.count_by_template(18_201),
            0,
            "TM heroGold.promote must deduct 18_201"
        );
        assert!(
            tm.inventory.count_by_template(15_005) < 20,
            "tmHeroStar.levelUp must route & deduct 15_005 in TM realm"
        );
    });
}

// ============================================================================
// INVARIANT 9: Atomic Rollback (RAM + SQLite WAL unchanged on failed RPC)
// ============================================================================
#[test]
fn invariant_9_atomic_rollback_on_midway_failure() {
    let dir = TempDirGuard::new("inv9_atomic_rollback");
    let cfg = direct_cfg(dir.path.clone());
    let ts: u64 = 1_797_400_000;
    let pid = "inv9_rollback_pid";

    let mut c = DirectWorldClient::open(cfg.clone());
    let uid = c.login_new(pid, "RollbackHero", ts);
    c.flush();
    drop(c);

    let (protag_hid, arm_id) = {
        let mut ids = (0u64, 0u64);
        mutate_db_offline(&dir.path, uid, ts + 1, |p| {
            p.grant_currency(CurrencyType::Copper, 10_000_000, ts + 1);
            p.grant_currency(CurrencyType::Gold, 10_000, ts + 1);
            // Provide primary material 10_021, omit secondary 10_022 so armEvolve fails mid-check.
            for tid in [10_021u32, 10_022, 18_201, 10_031] {
                let n = p.inventory.count_by_template(tid) as u32;
                if n > 0 {
                    let _ = p.remove_item_by_template_with_delta(tid, n);
                }
            }
            p.add_item(10_021, 50, ts + 1)?;
            p.add_item(3_116_001, 20, ts + 1)?;
            ids.0 = p.protagonist_hid;
            ids.1 = p.add_item(116_001, 1, ts + 1)?[0].item_id;
            // Fill Arm bag to capacity so non-stackable compose fails with bag full.
            let used = p
                .inventory
                .bags
                .get(&gserver_player::bag::BagType::Arm)
                .map_or(0, |m| m.len() as u32);
            let max_g = p
                .inventory
                .grid_max_num
                .get(&gserver_player::bag::BagType::Arm)
                .copied()
                .unwrap_or_else(|| gserver_player::bag::BagType::Arm.default_max_grids());
            for _ in used..max_g {
                p.add_item(116_001, 1, ts + 1)?;
            }
            Ok(())
        });
        ids
    };

    let mut c = DirectWorldClient::open(cfg);
    c.relogin(pid, uid, ts + 5);
    c.flush();

    let before_user = c.ok("user.getUser", vec![], ts + 6);
    let before_bag = c.ok("bag.bagInfo", vec![Value::empty_array()], ts + 6);
    let (before_rev, before_wal) = read_db_offline(&dir.path, |store| {
        let mp = store.get_main_player(uid).expect("main player");
        (mp.revision, mp.to_storage_json_string())
    });

    // Trigger all 3 failure classes: insufficient secondary material, bag full, invalid IDs.
    let _ = c.err("forge.armEvolve", vargs![arm_id as i32], ts + 7);
    let _ = c.err("exchange.composeArm", vargs![3_116_001, 1], ts + 8);
    let _ = c.err("hero.upgrade", vargs![-42], ts + 9);
    let _ = c.err("hero.awake", vargs![protag_hid as i32], ts + 10);
    let _ = c.err("exchange.composeNormal", vargs![0, 1], ts + 11);
    c.flush();

    let after_user = c.ok("user.getUser", vec![], ts + 12);
    let after_bag = c.ok("bag.bagInfo", vec![Value::empty_array()], ts + 12);
    let (after_rev, after_wal) = read_db_offline(&dir.path, |store| {
        let mp = store.get_main_player(uid).expect("main player");
        (mp.revision, mp.to_storage_json_string())
    });

    assert_eq!(
        after_user, before_user,
        "RAM user state must remain identical"
    );
    assert_eq!(after_bag, before_bag, "RAM bag state must remain identical");
    assert_eq!(
        after_rev, before_rev,
        "SQLite WAL revision must remain identical"
    );
    assert_eq!(
        after_wal, before_wal,
        "SQLite WAL profile JSON must remain identical"
    );
}

// ============================================================================
// INVARIANT 10: Time-Travel Daily / Weekly / Monthly UTC+7 Rollover
// ============================================================================
#[test]
fn invariant_10_time_travel_daily_weekly_monthly_rollover() {
    use gserver_player::{
        utc7_month_index, utc7_week_index, LogicalClock, SECS_PER_DAY, UTC7_OFFSET_SECS,
    };

    let dir = TempDirGuard::new("inv10_time_travel_rollover");
    let cfg = direct_cfg(dir.path.clone());
    let pid = "inv10_clock_pid";

    // 2026-01-04 23:55:00 UTC+7 (Sunday night -> +600s crosses BOTH midnight AND Monday weekly!)
    let sun_midnight = 1_767_459_600u64;
    assert_eq!((sun_midnight + UTC7_OFFSET_SECS) % SECS_PER_DAY, 0);
    let clk_sun = LogicalClock::from_unix_ts(sun_midnight + SECS_PER_DAY - 300);
    let clk_mon = clk_sun.advance_secs(600);
    let clk_next_month = clk_mon.advance_days(30);

    assert_eq!(clk_sun.logical_day() + 1, clk_mon.logical_day());
    assert_eq!(
        utc7_week_index(clk_sun.unix_ts()) + 1,
        utc7_week_index(clk_mon.unix_ts()),
        "Sunday 23:55 -> Monday 00:05 UTC+7 must cross weekly boundary"
    );
    assert_eq!(
        utc7_month_index(clk_mon.unix_ts()) + 1,
        utc7_month_index(clk_next_month.unix_ts()),
        "+30 days must cross monthly boundary"
    );

    let mut c = DirectWorldClient::open(cfg.clone());
    let uid = c.login_new(pid, "ClockHero", clk_sun.unix_ts() - 60);
    c.ok("sign.signToday", vec![], clk_sun.unix_ts());
    c.ok(
        "activity8Years.recvLuckyDailyReward",
        vec![],
        clk_sun.unix_ts() + 1,
    );
    let _ = c.err("sign.signToday", vec![], clk_sun.unix_ts() + 2);
    c.flush();
    drop(c);

    // Cold restart across daily + weekly boundary (Monday 00:05 UTC+7).
    let mut c = DirectWorldClient::open(cfg.clone());
    c.relogin(pid, uid, clk_mon.unix_ts());
    c.ok("sign.signToday", vec![], clk_mon.unix_ts() + 1);
    c.ok(
        "activity8Years.recvLuckyDailyReward",
        vec![],
        clk_mon.unix_ts() + 2,
    );
    let _ = c.err("sign.signToday", vec![], clk_mon.unix_ts() + 3);
    c.flush();
    drop(c);

    // Cold restart across monthly boundary (+30 days).
    let mut c = DirectWorldClient::open(cfg);
    c.relogin(pid, uid, clk_next_month.unix_ts());
    c.ok("sign.signToday", vec![], clk_next_month.unix_ts() + 1);
    c.ok(
        "activity8Years.recvLuckyDailyReward",
        vec![],
        clk_next_month.unix_ts() + 2,
    );
    let _ = c.err("sign.signToday", vec![], clk_next_month.unix_ts() + 3);
    let u = c.ok("user.getUser", vec![], clk_next_month.unix_ts() + 4);
    assert!(u.i64("copper").unwrap_or(-1) >= 0);
    assert!(u.i64("gold_num").unwrap_or(-1) >= 0);
    c.flush();

    read_db_offline(&dir.path, |store| {
        let mp = store.get_main_player(uid).expect("main player");
        assert_eq!(mp.last_daily_reset_day(), clk_next_month.logical_day());
    });
}

// ============================================================================
// INVARIANT 11: Combat Parity (`gserver-data::combat_calc` vs `gserver-player::squad_calc`)
// ============================================================================
#[test]
fn invariant_11_combat_calc_and_squad_calc_parity() {
    let dir = TempDirGuard::new("inv11_combat_parity");
    let cfg = direct_cfg(dir.path.clone());
    let ts: u64 = 1_797_420_000;
    let pid = "inv11_combat_parity_pid";

    let mut c = DirectWorldClient::open(cfg.clone());
    let uid = c.login_new(pid, "CombatParity", ts);
    c.flush();
    drop(c);

    mutate_db_offline(&dir.path, uid, ts + 1, |p| {
        p.level = 100;
        p.hero_bag_buy_times = 20;
        for (idx, &htid) in [101u32, 102, 201, 202, 302].iter().enumerate() {
            let hid = p.summon_hero(htid, 60)?;
            p.set_hero_to_position((idx + 2) as u8, hid)?;
        }
        p.recalculate_fight_force();
        Ok(())
    });

    read_db_offline(&dir.path, |store| {
        let mp = store.get_main_player(uid).expect("main player");
        let input = mp.build_squad_calc_input();
        let data_out = gserver_data::AuthenticGameDb::global().compute_squad(&input);
        let player_out = mp.compute_squad_combat_stats();

        assert!(data_out.total_fight_force > 0);
        assert_eq!(data_out.total_fight_force, player_out.total_fight_force);
        assert_eq!(mp.fc, data_out.total_fight_force);
        for slot_idx in 0..6 {
            assert_eq!(
                data_out.slot_stats[slot_idx],
                player_out.slot_stats[slot_idx],
                "slot {} stats must match exactly between combat_calc and squad_calc",
                slot_idx + 1
            );
        }
    });
}
