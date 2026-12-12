use crate::player::PlayerState;
use crate::protocol::{push, DtoValue};

use super::tavern::BONUS_ITEMS;
use super::*;

const NOW: u64 = 1_795_500_500;

#[test]
fn raffle_get_info_includes_hot_and_red_raffle_and_used_free_counts() {
    let mut eng = TavernRaffleEngine::new(7);
    let mut p = PlayerState::new(1, "Tester", 1);
    (p.level, p.vip) = (95, 10);
    let info0 = eng.get_info(1, NOW);
    let r0 = info0.get("raffle").unwrap();
    for k in [
        "primary_free_num",
        "senior_free_num",
        "hot_free_num",
        "red_free_num",
    ] {
        assert_eq!(r0.get(k).and_then(DtoValue::as_u32), Some(0));
    }
    assert!(info0
        .get("hot_raffle")
        .and_then(|h| h.get("va_hots"))
        .is_some());
    assert!(info0
        .get("red_raffle")
        .and_then(|h| h.get("va_hots"))
        .is_some());
    assert!(
        info0
            .get("hot_raffle")
            .and_then(|h| h.get("hot_refresh_time"))
            .and_then(DtoValue::as_u64)
            .unwrap()
            > NOW
    );
    let (s1, _) = eng
        .draw_standard(&mut p, RafflePool::Warrior, 1, true, NOW)
        .unwrap();
    assert_eq!(s1.get("reward").unwrap().as_array().unwrap().len(), 1);
    let (ar, _) = eng.draw_auto_warrior(&mut p, NOW + 1).unwrap();
    assert_eq!(ar.get("reward").unwrap().as_array().unwrap().len(), 4);
    assert_eq!(
        eng.get_info(1, NOW + 2)
            .get("raffle")
            .unwrap()
            .get("primary_free_num")
            .and_then(DtoValue::as_u32),
        Some(5)
    );
}

#[test]
fn raffle_buy_token_1_gold_and_divine_consumes_16013_without_double_charging_gold() {
    let mut eng = TavernRaffleEngine::new(99);
    let mut p = PlayerState::new(2, "Whale", 1);
    (p.gold, p.vip) = (5_000, 5);
    let (bt_ret, bt_pushes) = eng.buy_token(&mut p, 900, NOW).unwrap();
    assert_eq!(
        (bt_ret.as_str(), p.gold, p.bag.count_by_tid(16013)),
        (Some("ok"), 4_100, 900)
    );
    let (pre, post) = partition_pushes_around_response(bt_pushes);
    assert_eq!(
        (
            pre[0].callback_name.as_str(),
            post[0].callback_name.as_str()
        ),
        (push::BAG_UPDATE, push::USER_UPDATE)
    );
    let (ten_ret, ten_pushes) = eng
        .draw_standard(&mut p, RafflePool::Divine, 10, false, NOW)
        .unwrap();
    assert_eq!((p.gold, p.bag.count_by_tid(16013)), (4_100, 0));
    let rewards = ten_ret.get("reward").unwrap().as_array().unwrap();
    assert_eq!(rewards.len(), 10);
    assert!(rewards.iter().all(|r| r.as_map().unwrap().len() == 1));
    assert!(
        ten_ret
            .get("senior_luck_num")
            .and_then(DtoValue::as_u32)
            .unwrap()
            >= 100
    );
    assert!(ten_ret.get("luck_boom_num").is_some());
    let (pre_draw, post_draw) = partition_pushes_around_response(ten_pushes);
    assert!(pre_draw.iter().any(|pk| pk.callback_name == push::HERO_NEW));
    assert!(pre_draw
        .iter()
        .any(|pk| pk.callback_name == push::BAG_UPDATE));
    assert_eq!(post_draw[0].callback_name, push::USER_UPDATE);
}

#[test]
fn raffle_hot_and_red_fragments_pos0_and_luck_box_plain_int_cycle_reset() {
    let mut eng = TavernRaffleEngine::new(123);
    let mut p = PlayerState::new(3, "RedCollector", 1);
    (p.gold, p.vip) = (200_000, 14);
    let (red0, _) = eng
        .draw_limit_or_red(&mut p, RafflePool::RedHero, 0, NOW)
        .unwrap();
    let tid: u32 = red0.get("reward").unwrap().as_array().unwrap()[0]
        .get("item")
        .unwrap()
        .as_map()
        .unwrap()
        .keys()
        .next()
        .unwrap()
        .parse()
        .unwrap();
    assert!((50_101..=50_499).contains(&tid) || BONUS_ITEMS.contains(&tid));
    assert_eq!(
        red0.get("red_luck_num").and_then(DtoValue::as_u32),
        Some(10)
    );
    eng.state_mut(3).divine_luck = 1_500;
    for (req, ch, exp) in [(500, 0, 1_500u32), (1_000, 1, 1_500), (1_500, 11, 0)] {
        assert_eq!(
            eng.receive_luck_box(&mut p, RafflePool::Divine, req, ch, NOW)
                .unwrap()
                .0,
            DtoValue::from(exp)
        );
    }
    let g_before = p.gold;
    let _ = eng.refresh_hot_by_hand(&mut p, NOW).unwrap();
    assert_eq!(g_before - p.gold, 100);
    let _ = eng.refresh_hot_by_hand(&mut p, NOW).unwrap();
    assert_eq!(g_before - p.gold, 300);
}

#[test]
fn secondary_raffle_hub_covers_godarm_herolegend_soulstone_famous_topanimal_and_arm() {
    let mut hub = SecondaryRaffleHub::new(555);
    let mut p = PlayerState::new(9, "AllModes", 1);
    (p.gold, p.legend_book_coin) = (100_000, 1_000);
    for (tid, q) in [(19074, 2), (19144, 12), (19207, 2)] {
        p.bag.add_item(tid, q, NOW).unwrap();
    }
    let (ga_info, _) = hub
        .dispatch_rpc("godarmRaffle.getInfo", &[], &mut p, NOW)
        .unwrap()
        .unwrap();
    assert_eq!(
        ga_info.get("godarm_free_num").and_then(DtoValue::as_u32),
        Some(0)
    );
    let (ga_5, _) = hub
        .dispatch_rpc(
            "godarmRaffle.multiRaffle",
            &[DtoValue::from(1u32)],
            &mut p,
            NOW,
        )
        .unwrap()
        .unwrap();
    assert_eq!(ga_5.get("reward").unwrap().as_array().unwrap().len(), 5);
    let gold_pre_hl = p.gold;
    let (hl_5, _) = hub
        .dispatch_rpc(
            "heroLegendRaffle.raffle",
            &[DtoValue::from(5u32)],
            &mut p,
            NOW,
        )
        .unwrap()
        .unwrap();
    assert_eq!(
        (
            p.legend_book_coin,
            gold_pre_hl - p.gold,
            hl_5.get("reward").unwrap().as_array().unwrap().len()
        ),
        (0, 888, 5)
    );
    let (ss_10, _) = hub
        .dispatch_rpc(
            "activitySoulStoneRecruit.raffle",
            &[DtoValue::from(1u32), DtoValue::from(true)],
            &mut p,
            NOW,
        )
        .unwrap()
        .unwrap();
    assert_eq!(ss_10.as_array().unwrap().len(), 10);
    hub.festival
        .inner
        .entry_mut(9, ActivityRecruitEngine::SUB_SOUL, 0, 0)
        .score = 60;
    let (ss_box, _) = hub
        .dispatch_rpc(
            "activitySoulStoneRecruit.openBox",
            &[DtoValue::map([("boxId", DtoValue::from(1u32))])],
            &mut p,
            NOW,
        )
        .unwrap()
        .unwrap();
    assert_eq!(ss_box.as_str(), Some("ok"));
    assert!(hub
        .dispatch_rpc(
            "activityFamousRaffle.raffle",
            &[
                DtoValue::from(1u32),
                DtoValue::from(1u32),
                DtoValue::from(false)
            ],
            &mut p,
            NOW
        )
        .unwrap()
        .is_ok());
    assert!(hub
        .dispatch_rpc(
            "activityTopAnimalRecruit.raffle",
            &[DtoValue::from(1u32), DtoValue::from(false)],
            &mut p,
            NOW
        )
        .unwrap()
        .is_ok());
    assert!(hub
        .dispatch_rpc("raffleArm.raffle", &[DtoValue::from(1u32)], &mut p, NOW)
        .unwrap()
        .is_ok());
}

#[test]
fn shop_engine_all_types_awake_365_gold_stepped_exchange_hero_and_refresh_key_1() {
    let mut shop = ShopEngine::new();
    let mut p = PlayerState::new(10, "Shopper", 1);
    (p.gold, p.vip, p.rebel_coin, p.awake_coin, p.hero_soul) = (50_000, 2, 10_000, 10_000, 10_000);
    let awake_info = shop.get_info(10, 10, NOW);
    assert_eq!(awake_info.get("goods_key"), Some(&DtoValue::from(0u32)));
    let g1 = awake_info.get("va_shop").unwrap().as_array().unwrap()[0]
        .as_array()
        .unwrap();
    let gl1 = awake_info.get("goods_list").unwrap().as_map().unwrap();
    assert_eq!(g1.len(), 6);
    assert_eq!(gl1.len(), 6);
    for it in g1 {
        let idx = it.get("idx").and_then(DtoValue::as_u32).unwrap();
        assert_eq!(gl1.get(&idx.to_string()), Some(it));
        assert!(it.get("id").and_then(DtoValue::as_u32).unwrap() >= 365);
    }
    let (ref1, _) = shop.refresh(&mut p, 10, NOW).unwrap();
    assert_eq!(ref1.get("goods_key"), Some(&DtoValue::from(1u32)));
    assert_eq!(ref1.get("cos_type"), Some(&DtoValue::from("add_free")));
    let va_ref = ref1.get("va_shop").unwrap().as_array().unwrap();
    assert_eq!(va_ref.len(), 2);
    assert!(va_ref[0].as_array().unwrap().is_empty());
    let gl_ref = ref1.get("goods_list").unwrap().as_map().unwrap();
    for it in va_ref[1].as_array().unwrap() {
        let idx = it.get("idx").and_then(DtoValue::as_u32).unwrap();
        assert_eq!(gl_ref.get(&idx.to_string()), Some(it));
    }
    let _ = shop.get_info(10, 8, NOW);
    let gold_before = p.gold;
    let _ = shop.buy(&mut p, 8, "0", 1, 1, 5, NOW).unwrap();
    assert_eq!((gold_before - p.gold, p.bag.count_by_tid(22102)), (120, 5));
    assert_eq!(
        shop.get_info(10, 8, NOW)
            .get("va_shop")
            .unwrap()
            .as_array()
            .unwrap()[0]
            .as_array()
            .unwrap()[0]
            .get("num")
            .and_then(DtoValue::as_u32),
        Some(5)
    );
    let (sac_hero, _) = p.roster.recruit_hero_to_bench(101, 1, NOW);
    let (ex_ret, _) = shop.buy(&mut p, 27, "", 1, 1, 1, NOW).unwrap();
    assert_eq!(
        ex_ret.get("arr_del_hid").unwrap().as_array().unwrap()[0].as_u64(),
        Some(sac_hero.hid)
    );
    assert_eq!(p.bag.count_by_tid(19081), 1);
    let (mref, _) = shop.multi_refresh(&mut p, 3, NOW).unwrap();
    assert_eq!(mref.get("goods_key"), Some(&DtoValue::from(1u32)));
    for it in mref.get("va_shop").unwrap().as_array().unwrap()[1]
        .as_array()
        .unwrap()
    {
        let idx = it.get("idx").and_then(DtoValue::as_u32).unwrap();
        assert_eq!(
            mref.get("goods_list")
                .unwrap()
                .as_map()
                .unwrap()
                .get(&idx.to_string()),
            Some(it)
        );
    }
    assert!(shop
        .quick_buy(&mut p, 3, &[181001, 17002], &[108], 1, 200, 3, NOW)
        .unwrap()
        .0
        .get("costType")
        .is_some());
    // Real Lua client wire shape: args[5] = consume array (e.g. [16] for Hồn Ngọc), coin_type = 3, cost = 16000
    let mut eng = crate::engine::GameplayEngine::new(77);
    let mut p_eng = p.clone();
    p_eng.gold = 50_000;
    eng.register_player(p_eng);
    let qb_req = crate::protocol::RpcRequest::new(
        crate::protocol::rpc::SHOP_QUICK_BUY,
        vec![
            DtoValue::from(3u32),
            DtoValue::array([DtoValue::from(181001u32), DtoValue::from(17002u32)]),
            DtoValue::array([DtoValue::from(108u32)]),
            DtoValue::from(3u32),
            DtoValue::from(16_000u64),
            DtoValue::array([DtoValue::from(16u32)]),
        ],
        191,
    );
    let qb_out = eng.dispatch(10, &qb_req, NOW);
    assert_eq!(qb_out.response.err, "ok");
    let cost_type_map = qb_out
        .response
        .ret
        .get("costType")
        .and_then(DtoValue::as_map)
        .expect("costType must be string-keyed map matching Lua g.shopConst.SHOP_REFRESH_TYPE_*");
    assert!(
        cost_type_map
            .keys()
            .all(|k| matches!(k.as_str(), "free" | "item" | "money" | "add_free")),
        "unexpected costType keys: {:?}",
        cost_type_map
    );
    assert!(
        qb_out
            .response
            .ret
            .get("refreshNum")
            .and_then(DtoValue::as_u32)
            .unwrap_or(0)
            > 20,
        "quickBuy should auto-refresh beyond old artificial 20-refresh cap"
    );
    assert!(
        qb_out.client_pushes.len() <= 16,
        "quickBuy pushes must be coalesced"
    );
    assert!(qb_out.response.ret.get("va_shop").is_some());
    assert_eq!(
        shop.normal_shop_auto_buy(&mut p, 8, &[(2, 2, 2)], 200, NOW)
            .unwrap()
            .0
            .as_array()
            .unwrap()
            .len(),
        1
    );
    assert_eq!(p.bag.count_by_tid(22202), 2);
    let mut trader = TimeMachineTraderEngine::new();
    assert!(trader.get_info(10, NOW).get("fund_info").is_some());
    trader.buy_free_gift(&mut p, 1, NOW).unwrap();
    assert_eq!(p.bag.count_by_tid(22102), 30);
    let mut babel = BabelTowerShopEngine::new();
    assert!(babel.get_shop_info(10).as_map().is_some());
    babel.buy_sweep_goods(&mut p, &[(1001, 2)], NOW).unwrap();
    let mut act_shop = ActivityDiscountShopEngine::new();
    act_shop
        .buy_pack(&mut p, "weekend", 1, 1, 188, 2, 16012, 5, NOW)
        .unwrap();
    assert_eq!(p.bag.count_by_tid(16012), 5);
}

#[test]
fn shop_free_refresh_timer_normalization_and_import_recovery() {
    let mut shop = ShopEngine::new();
    let mut p = PlayerState::new(77, "TimerShopper", 1);
    p.gold = 10_000;
    let _ = shop.get_info(77, 10, NOW);
    for dt in [0, 100, 200] {
        shop.refresh(&mut p, 10, NOW + dt).unwrap();
    }
    let after = NOW + 200 + 10_800;
    let info = shop.get_info(77, 10, after);
    assert_eq!(info.get("free_num").and_then(DtoValue::as_u32), Some(8));
    assert_eq!(
        info.get("last_free_num_time")
            .and_then(DtoValue::as_u64)
            .unwrap()
            + 7_200
            - after,
        3_600
    );
    let exported = shop.export_player_state(77).unwrap();
    let mut shop2 = ShopEngine::new();
    shop2.import_player_state(77, &exported);
    let sheet = shop2.sheets.get_mut(&(77, 10)).unwrap();
    (sheet.free_num, sheet.last_free_num_time) = (4, 0);
    let info2 = shop2.get_info(77, 10, after);
    assert_eq!(info2.get("free_num").and_then(DtoValue::as_u32), Some(4));
    assert_eq!(
        info2.get("last_free_num_time").and_then(DtoValue::as_u64),
        Some(after)
    );
}

#[test]
fn cb2_activity_shop_and_babel_shop_reject_u32_overflow_without_wrap() {
    let mut p = PlayerState::new(88, "WrapTester", 1);
    p.gold = i64::MAX / 2;
    let mut act = ActivityDiscountShopEngine::new();
    act.buy_pack(&mut p, "score", 1, 1, 50, 20, 17002, 5, NOW)
        .unwrap();
    let (gold1, bag1) = (p.gold, p.bag.count_by_tid(17002));
    assert_eq!(bag1, 5);
    for lim in [20, u32::MAX] {
        assert_eq!(
            act.buy_pack(&mut p, "score", 1, u32::MAX, 50, lim, 17002, 5, NOW)
                .unwrap_err(),
            "buy_limit_reached"
        );
    }
    assert_eq!((p.gold, p.bag.count_by_tid(17002)), (gold1, bag1));
    let mut babel = BabelTowerShopEngine::new();
    babel.buy_floor_item(&mut p, 1001, 1, NOW).unwrap();
    let gold_b = p.gold;
    assert_eq!(
        babel
            .buy_floor_item(&mut p, 1001, u32::MAX, NOW)
            .unwrap_err(),
        "buy_limit_reached"
    );
    assert_eq!(
        babel
            .buy_sweep_goods(&mut p, &[(1001, u32::MAX)], NOW)
            .unwrap_err(),
        "buy_limit_reached"
    );
    assert_eq!(p.gold, gold_b);
}

#[test]
fn new1_total_cost_for_closed_form_matches_stepped_and_handles_u32_max() {
    let brute = |o: &ShopOffer, n: u32| -> u64 {
        (1..=n)
            .map(|k| {
                let nth = o.bought.saturating_add(k);
                o.unit_price
                    + o.increase_steps
                        .iter()
                        .find(|&&(u, _)| nth <= u)
                        .or_else(|| o.increase_steps.last())
                        .map_or(0, |s| s.1)
            })
            .sum()
    };
    let shadowed: &[(u32, u64)] = &[(5, 10), (3, 99), (10, 30)];
    for steps in [
        &[][..],
        INC_STAMINA_PILL,
        INC_EXP_BOOK,
        INC_REVIVE,
        INC_REBEL_TOKEN,
        INC_PET_BOX,
        shadowed,
    ] {
        for bought in 0..=15u32 {
            let mut o = offer_from_static_row(1, (1, 4, 22102, 1, 2, 20, -1, 0, 0, 0));
            (o.bought, o.increase_steps) = (bought, steps);
            for n in 0..=25u32 {
                let expected = Some(brute(&o, n));
                assert_eq!(o.total_cost_for(n), expected);
                assert_eq!(
                    total_cost_for_stepped(o.unit_price, o.bought, o.increase_steps, n),
                    expected
                );
            }
        }
    }
    let mut shop = ShopEngine::new();
    let mut p = PlayerState::new(101, "DosTester", 1);
    p.gold = 100_000;
    let _ = shop.get_info(101, 8, NOW);
    let t0 = std::time::Instant::now();
    assert_eq!(
        shop.buy(&mut p, 8, "", 18, 18, u32::MAX, NOW).unwrap_err(),
        "not_enough_gold"
    );
    assert!(t0.elapsed() < std::time::Duration::from_millis(50) && p.gold == 100_000);
    let mut ov = offer_from_static_row(1, (1, 4, 22102, 1, 2, u64::MAX / 2, -1, 0, 0, 0));
    ov.increase_steps = INC_REVIVE;
    assert_eq!(ov.total_cost_for(10), None);
    let _ = shop.get_info(101, 27, NOW);
    assert_eq!(
        shop.buy(&mut p, 27, "", 9, 9, u32::MAX, NOW).unwrap_err(),
        "exceed_buy_limit"
    );
    let t1 = std::time::Instant::now();
    let _ = shop.normal_shop_auto_buy(&mut p, 8, &[(18, 18, u32::MAX)], 500, NOW);
    assert!(t1.elapsed() < std::time::Duration::from_millis(50));
}

#[test]
fn new4_secondary_raffle_hub_rejects_invalid_and_negative_quantities() {
    let mut hub = SecondaryRaffleHub::new(999);
    let mut p = PlayerState::new(102, "RaffleTester", 1);
    p.gold = 50_000;
    for bad in [
        DtoValue::from(0i32),
        DtoValue::from(-5i32),
        DtoValue::from("abc"),
        DtoValue::from(1i64 << 32),
        DtoValue::from((1i64 << 32) + 1),
    ] {
        for (methods, err) in [
            (
                ["heroLegendRaffle.buyToken", "tmHeroLegendRaffle.buyToken"],
                "invalid_buy_num",
            ),
            (
                ["heroLegendRaffle.raffle", "tmHeroLegendRaffle.raffle"],
                "invalid_raffle_num",
            ),
            (
                ["raffleArm.raffle", "tmRaffleArm.raffle"],
                "invalid_arm_raffle_num",
            ),
        ] {
            for m in methods {
                assert_eq!(
                    hub.dispatch_rpc(m, std::slice::from_ref(&bad), &mut p, NOW)
                        .unwrap()
                        .unwrap_err(),
                    err
                );
            }
        }
    }
    assert_eq!(p.gold, 50_000);
}

#[test]
fn rem1_shop_buy_and_raffles_are_atomic_on_bag_full() {
    let mut shop = ShopEngine::default();
    let mut p = PlayerState::new(103, "AtomicTester", 1);
    (p.gold, p.vip) = (1_000_000, 10);
    p.bag
        .grid_max
        .insert(crate::player::BagCategory::Treasure, 0);
    let _ = shop.get_info(p.uid, 8, NOW);
    let (gold_before, bag_before) = (p.gold, p.bag.to_bag_info_dto());
    assert_eq!(
        shop.buy_ext(&mut p, 8, false, "", 10, 10, 200, NOW)
            .unwrap_err(),
        "bag_full"
    );
    assert_eq!((p.gold, p.bag.to_bag_info_dto()), (gold_before, bag_before));
    assert!(shop.buy_ext(&mut p, 8, false, "", 18, 18, 1, NOW).is_ok());
    assert_eq!(p.gold, gold_before - 10);
    let mut pf = PlayerState::new(104, "FullBagTester", 1);
    (pf.gold, pf.vip) = (500_000, 10);
    for cat in crate::player::BagCategory::ALL {
        pf.bag.grid_max.insert(cat, 0);
    }
    let (fbag, fgold) = (pf.bag.to_bag_info_dto(), pf.gold);
    assert_eq!(
        TavernRaffleEngine::new(77)
            .buy_token_by_tid(&mut pf, 16_013, 10, NOW)
            .unwrap_err(),
        "bag_full"
    );
    assert_eq!((pf.gold, &pf.bag.to_bag_info_dto()), (fgold, &fbag));
    let mut hub = SecondaryRaffleHub::new(78);
    for (m, args) in [
        ("godarmRaffle.singleRaffle", &[][..]),
        ("heroLegendRaffle.raffle", &[DtoValue::from(1u32)]),
        ("raffleArm.raffle", &[DtoValue::from(1u32)]),
    ] {
        assert_eq!(
            hub.dispatch_rpc(m, args, &mut pf, NOW)
                .unwrap()
                .unwrap_err(),
            "bag_full"
        );
        assert_eq!((pf.gold, &pf.bag.to_bag_info_dto()), (fgold, &fbag));
    }
    assert_eq!(
        hub.godarm.0.states.get(&(pf.uid, 0)).map_or(0, |s| s.count),
        0
    );
    assert_eq!(
        hub.hero_legend
            .0
            .states
            .get(&(pf.uid, 0))
            .map_or(0, |s| s.count),
        0
    );
    assert_eq!(
        hub.limit_arm
            .0
            .states
            .get(&(pf.uid, 0))
            .map_or(0, |s| s.count),
        0
    );
}

#[test]
fn multi_refresh_and_activity_shop_range_queries_isolate_players_and_rollback_atomically() {
    let mut shop = ShopEngine::default();
    let mut p = PlayerState::new(205, "MultiRefreshAtomic", 1);
    p.gold = 30;
    let _ = shop.get_info(p.uid, 1, NOW);
    shop.sheets.get_mut(&(p.uid, 1)).unwrap().free_num = 0;
    let snap = p.clone();
    assert_eq!(
        shop.multi_refresh_ext(&mut p, 1, false, NOW).unwrap_err(),
        "not_enough_gold"
    );
    assert_eq!(p, snap);
    assert_eq!(shop.sheets[&(p.uid, 1)].refresh_num, 0);

    let mut act = ActivityDiscountShopEngine::new();
    let mut p1 = PlayerState::new(301, "Buyer1", 1);
    let mut p2 = PlayerState::new(302, "Buyer2", 1);
    p1.gold = 10_000;
    p2.gold = 10_000;
    act.buy_pack(&mut p1, "limit", 1, 2, 100, 5, 16_012, 1, NOW)
        .unwrap();
    act.buy_pack(&mut p1, "weekend", 3, 1, 200, 5, 16_011, 2, NOW)
        .unwrap();
    act.buy_pack(&mut p2, "limit", 1, 4, 100, 5, 16_012, 1, NOW)
        .unwrap();
    assert_eq!(
        act.get_info(301, "limit")
            .get("buy_info")
            .unwrap()
            .get("1")
            .and_then(DtoValue::as_u32),
        Some(2)
    );
    assert_eq!(
        act.get_info(302, "limit")
            .get("buy_info")
            .unwrap()
            .get("1")
            .and_then(DtoValue::as_u32),
        Some(4)
    );
    let exp1 = act.export_player_state(301).unwrap();
    assert_eq!(
        exp1.get("limit")
            .unwrap()
            .get("1")
            .and_then(DtoValue::as_u32),
        Some(2)
    );
    assert_eq!(
        exp1.get("weekend")
            .unwrap()
            .get("3")
            .and_then(DtoValue::as_u32),
        Some(1)
    );
}

#[test]
fn trader_fund_reward_10_stacks_4000_exp_treasures_in_single_slot() {
    let mut p = PlayerState::new(901, "FundReward10", 1);
    let mut trader = TimeMachineTraderEngine::new();
    trader.add_fund_exp(p.uid, 1_500, NOW);
    let before_slots = p.bag.used_grids(crate::player::BagCategory::Treasure);
    let (ret, _) = trader.recv_fund_reward(&mut p, 10, NOW).unwrap();
    assert_eq!(ret.as_str(), Some("ok"));
    assert_eq!(p.bag.count_by_tid(181_002), 4_000);
    assert_eq!(
        p.bag.used_grids(crate::player::BagCategory::Treasure),
        before_slots + 1,
        "4000x 181002 EXP Trang Sức-Tím must stack into 1 Treasure slot"
    );
}

#[test]
fn shop_batch_1000_tower_reconcile_and_mua_nhanh_persistence() {
    let mut shop = ShopEngine::new();
    let mut p = PlayerState::new(902, "BatchShopper", 1);
    p.gold = 500_000;
    p.tower_num = 500_000;
    p.hero_soul = 500_000;

    // 1. Fresh Shop Trang Bi (st=7) exposes all 62 authentic ware_type=1 offers
    let info7 = shop.get_info(902, 7, NOW);
    let offers7 = info7
        .get("va_shop")
        .and_then(DtoValue::as_array)
        .and_then(|a| a.first())
        .and_then(DtoValue::as_array)
        .unwrap();
    assert_eq!(
        offers7.len(),
        62,
        "Shop Trang Bi (st=7) must expose all 62 authentic ware_type=1 rows"
    );

    // 2. Batch buy_num=1000 succeeds on unlimited offer (id=7, tid=3113001, max_num=-1)
    let (_, _) = shop.buy(&mut p, 7, "0", 7, 7, 1_000, NOW).unwrap();
    assert_eq!(p.bag.count_by_tid(3_113_001), 1_000);
    // Capped offer (id=1, max_buy=10) rejects buy_num=1000 cleanly
    assert_eq!(
        shop.buy(&mut p, 7, "0", 1, 1, 1_000, NOW).unwrap_err(),
        "exceed_buy_limit"
    );

    // 3. normal_shop_auto_buy persists va_normal_auto_buy + gold_limit across export/import
    let (auto_res, _) = shop
        .normal_shop_auto_buy(&mut p, 7, &[(2, 2, 1_000), (1, 1, 5)], 777, NOW)
        .unwrap();
    let auto_arr = auto_res.as_array().unwrap();
    assert_eq!(auto_arr.len(), 2);
    // id=2 (limit=100) clamped from 1000 -> 100; id=1 bought 5
    assert_eq!(auto_arr[0].as_array().unwrap()[1].as_u32(), Some(100));
    assert_eq!(auto_arr[1].as_array().unwrap()[1].as_u32(), Some(5));

    // 4. quick_buy_with_consume persists va_quick_buy (item, hero, coin_type, cost, consume)
    let _ = shop
        .quick_buy_with_consume(
            &mut p,
            3,
            false,
            &[181_001, 17_002],
            &[108],
            3,
            2_500,
            2,
            &[15],
            NOW,
        )
        .unwrap();

    let exported = shop.export_player_state(902).unwrap();
    let mut reloaded = ShopEngine::new();
    reloaded.import_player_state(902, &exported);

    let re7 = reloaded.get_info(902, 7, NOW);
    assert_eq!(
        re7.get("normal_auto_buy_gold_limit")
            .and_then(DtoValue::as_u32),
        Some(777)
    );
    let saved_auto = re7
        .get("va_normal_auto_buy")
        .and_then(DtoValue::as_array)
        .unwrap();
    assert_eq!(saved_auto.len(), 2);
    assert_eq!(
        saved_auto[0].as_array().unwrap(),
        &[
            DtoValue::from(2u32),
            DtoValue::from(2u32),
            DtoValue::from(1_000u32)
        ]
    );
    assert_eq!(
        saved_auto[1].as_array().unwrap(),
        &[
            DtoValue::from(1u32),
            DtoValue::from(1u32),
            DtoValue::from(5u32)
        ]
    );

    let re3 = reloaded.get_info(902, 3, NOW);
    let qb = re3.get("va_quick_buy").unwrap();
    assert_eq!(
        qb.get("item").and_then(DtoValue::as_array).unwrap(),
        &[DtoValue::from(181_001u32), DtoValue::from(17_002u32)]
    );
    assert_eq!(
        qb.get("hero").and_then(DtoValue::as_array).unwrap(),
        &[DtoValue::from(108u32)]
    );
    assert_eq!(qb.get("coin_type").and_then(DtoValue::as_u32), Some(3));
    assert_eq!(qb.get("cost").and_then(DtoValue::as_u64), Some(2_500));
    assert_eq!(
        qb.get("consume").and_then(DtoValue::as_array).unwrap(),
        &[DtoValue::from(15u32)]
    );

    // 5. Legacy pre-b9edbf6 saved st=7 sheet (only 5 offers 1..=5 + 1 wt=0 reward 101)
    //    MUST reconcile to all 62 authentic catalog rows while preserving bought counts!
    let legacy_snapshot = DtoValue::array([DtoValue::map([
        ("shop_type", DtoValue::from(7u32)),
        ("is_tm", DtoValue::Bool(false)),
        ("goods_key_int", DtoValue::from(0u32)),
        ("goods_key", DtoValue::from("0")),
        (
            "offers",
            DtoValue::array([
                DtoValue::map([
                    ("idx", DtoValue::from(1u32)),
                    ("id", DtoValue::from(1u32)),
                    ("bought", DtoValue::from(3u32)),
                ]),
                DtoValue::map([
                    ("idx", DtoValue::from(2u32)),
                    ("id", DtoValue::from(2u32)),
                    ("bought", DtoValue::from(0u32)),
                ]),
                DtoValue::map([
                    ("idx", DtoValue::from(3u32)),
                    ("id", DtoValue::from(3u32)),
                    ("bought", DtoValue::from(0u32)),
                ]),
                DtoValue::map([
                    ("idx", DtoValue::from(4u32)),
                    ("id", DtoValue::from(4u32)),
                    ("bought", DtoValue::from(0u32)),
                ]),
                DtoValue::map([
                    ("idx", DtoValue::from(5u32)),
                    ("id", DtoValue::from(5u32)),
                    ("bought", DtoValue::from(0u32)),
                ]),
                DtoValue::map([
                    ("idx", DtoValue::from(6u32)),
                    ("id", DtoValue::from(101u32)),
                    ("reward_type", DtoValue::from(1u32)),
                    ("item_tid", DtoValue::from(0u32)),
                    ("item_qty", DtoValue::from(100_000u32)),
                    ("price_type", DtoValue::from(10u32)),
                    ("unit_price", DtoValue::from(100u64)),
                    ("max_buy", DtoValue::from(1u32)),
                    ("bought", DtoValue::from(1u32)),
                ]),
            ]),
        ),
    ])]);
    let mut legacy_shop = ShopEngine::new();
    legacy_shop.import_player_state(903, &legacy_snapshot);
    let rec7 = legacy_shop.get_info(903, 7, NOW);
    let rec_offers = rec7
        .get("va_shop")
        .and_then(DtoValue::as_array)
        .and_then(|a| a.first())
        .and_then(DtoValue::as_array)
        .unwrap();
    assert_eq!(
        rec_offers.len(),
        63,
        "legacy 5-item st=7 sheet must reconcile to all 62 wt=1 rows + preserved wt=0 row 101"
    );
    let offer1 = rec_offers
        .iter()
        .find(|o| o.get("id").and_then(DtoValue::as_u32) == Some(1))
        .unwrap();
    assert_eq!(offer1.get("num").and_then(DtoValue::as_u32), Some(3));
    let offer101 = rec_offers
        .iter()
        .find(|o| o.get("id").and_then(DtoValue::as_u32) == Some(101))
        .unwrap();
    assert_eq!(offer101.get("num").and_then(DtoValue::as_u32), Some(1));
    assert!(rec_offers
        .iter()
        .any(|o| o.get("id").and_then(DtoValue::as_u32) == Some(128)));
}

#[test]
fn shop_daily_rollover_preserves_only_ware_type_zero_lifetime_offers() {
    let mut shop = ShopEngine::new();
    let mut p = PlayerState::new(915, "RolloverShopper", 1);
    p.level = 200;
    p.vip = 16;
    p.gold = 5_000_000;
    p.copper = 50_000_000;
    p.arena_coin = 5_000_000;
    p.tower_num = 5_000_000;
    p.clan_contri = 5_000_000;

    let day_d = 1_780_000_000u64;
    let day_d1 = day_d + 86_400;

    // 1. Shop Trang Bi (st=7): buy BOTH lifetime Quà id=110 (ware_type=0, max_buy=1)
    //    AND daily-limited id=42 (ware_type=1, max_buy=1, Mảnh Trang Sức Kim Hồn)
    let _ = shop.get_info(915, 7, day_d);
    let _ = shop.buy(&mut p, 7, "0", 110, 110, 1, day_d).unwrap();
    let _ = shop.buy(&mut p, 7, "0", 42, 42, 1, day_d).unwrap();
    assert!(shop.buy(&mut p, 7, "0", 110, 110, 1, day_d).is_err());
    assert!(shop.buy(&mut p, 7, "0", 42, 42, 1, day_d).is_err());

    // 2. Arena Shop (st=2): lifetime id=101 (ware_type=0) vs daily max_buy=1 id=27 (ware_type=1)
    let _ = shop.get_info(915, 2, day_d);
    let _ = shop.buy(&mut p, 2, "0", 101, 101, 1, day_d).unwrap();
    let _ = shop.buy(&mut p, 2, "0", 27, 27, 1, day_d).unwrap();

    // 3. Clan Shop (st=5): lifetime id=101 (ware_type=0) vs daily max_buy=1 id=10 (ware_type=1)
    let _ = shop.get_info(915, 5, day_d);
    let _ = shop.buy(&mut p, 5, "0", 101, 101, 1, day_d).unwrap();
    let _ = shop.buy(&mut p, 5, "0", 10, 10, 1, day_d).unwrap();

    // 4. TM Tower Shop (st=7, is_tm=true): lifetime id=901 (ware_type=0)
    let _ = shop.get_info_ext(915, 7, true, day_d);
    let _ = shop
        .buy_ext(&mut p, 7, true, "0", 901, 901, 1, day_d)
        .unwrap();

    // Rollover across UTC+7 midnight for both Mainline and TM
    shop.rollover_daily(915, false, day_d1);
    shop.rollover_daily(915, true, day_d1);

    // Lifetime ware_type=0 offers MUST stay sold out on Day D+1
    assert!(shop.buy(&mut p, 7, "0", 110, 110, 1, day_d1).is_err());
    assert!(shop.buy(&mut p, 2, "0", 101, 101, 1, day_d1).is_err());
    assert!(shop.buy(&mut p, 5, "0", 101, 101, 1, day_d1).is_err());
    assert!(shop
        .buy_ext(&mut p, 7, true, "0", 901, 901, 1, day_d1)
        .is_err());

    // Daily ware_type=1 offers with max_buy=1 MUST reset and be buyable again on Day D+1!
    assert!(shop.buy(&mut p, 7, "0", 42, 42, 1, day_d1).is_ok());
    assert!(shop.buy(&mut p, 2, "0", 27, 27, 1, day_d1).is_ok());
    assert!(shop.buy(&mut p, 5, "0", 10, 10, 1, day_d1).is_ok());
}
