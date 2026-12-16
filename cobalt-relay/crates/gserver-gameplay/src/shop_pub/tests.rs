use crate::player::PlayerState;
use crate::protocol::{push, DtoValue};

use super::*;

const NOW: u64 = 1_795_500_500;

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
    // Unlimited private-server buying allows re-purchasing on the same day.
    assert!(shop.buy(&mut p, 7, "0", 110, 110, 1, day_d).is_ok());
    assert!(shop.buy(&mut p, 7, "0", 42, 42, 1, day_d).is_ok());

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

    // Lifetime ware_type=0 offers preserve bought count; daily ware_type=1 offers reset bought to 0.
    let bought_of = |shop: &mut ShopEngine, st: u32, tm: bool, id: u32| -> u32 {
        shop.ensure_sheet_ext(915, st, tm, day_d1)
            .offers
            .iter()
            .find(|o| o.id == id)
            .map_or(0, |o| o.bought)
    };
    assert!(bought_of(&mut shop, 7, false, 110) >= 2);
    assert!(bought_of(&mut shop, 2, false, 101) >= 1);
    assert!(bought_of(&mut shop, 5, false, 101) >= 1);
    assert!(bought_of(&mut shop, 7, true, 901) >= 1);
    assert_eq!(bought_of(&mut shop, 7, false, 42), 0);
    assert_eq!(bought_of(&mut shop, 2, false, 27), 0);
    assert_eq!(bought_of(&mut shop, 5, false, 10), 0);
}

#[test]
fn mystery_shop_type_12_populates_all_4_faction_tabs_uses_hero_soul_and_auto_heals() {
    use super::mystery_shop::mystery_ware_tab;

    let ts = 1_797_600_000u64;
    let mut shop = ShopEngine::new();
    let mut p = PlayerState::new(920, "MysteryTester", 1);
    p.level = 80;
    p.hero_soul = 500;
    p.gold = 500;

    // 1. Fresh Shop Thần Bí (shop_type = 12) has 24 offers = 6 per faction tab (1..=4)
    let info = shop.get_info_for_player(920, 12, false, 0, p.level, ts);
    let goods = info
        .get("goods_list")
        .and_then(DtoValue::as_map)
        .expect("goods_list map");
    assert_eq!(goods.len(), 24, "Shop Thần Bí must have 24 offers");
    let mut counts = [0usize; 5];
    for offer in goods.values() {
        let wid = offer.get("id").and_then(DtoValue::as_u32).expect("ware id");
        let tab = mystery_ware_tab(wid).expect("mystery_ware tab");
        counts[tab as usize] += 1;
    }
    assert_eq!(
        &counts[1..=4],
        &[6, 6, 6, 6],
        "each faction tab must have 6 offers"
    );

    // 2. Refresh consumes 100 Hồn Ngọc (price_type 15) first and preserves 24 offers / 4 tabs
    let (ref_dto, _) = shop.refresh(&mut p, 12, ts + 10).expect("refresh ok");
    assert_eq!(p.hero_soul, 400, "refresh must deduct 100 Hồn Ngọc");
    assert_eq!(
        p.gold, 500,
        "refresh must not spend Gold when Hồn Ngọc suffices"
    );
    let ref_goods = ref_dto
        .get("goods_list")
        .and_then(DtoValue::as_map)
        .expect("refreshed goods_list");
    assert_eq!(ref_goods.len(), 24);

    // 3. Auto-heal legacy 6-offer single-tab sheet on get_info
    if let Some(sheet) = shop.sheets.get_mut(&(920, 12)) {
        sheet.offers.truncate(6);
    }
    let healed = shop.get_info_for_player(920, 12, false, 0, p.level, ts + 20);
    let healed_goods = healed
        .get("goods_list")
        .and_then(DtoValue::as_map)
        .expect("healed goods_list");
    assert_eq!(
        healed_goods.len(),
        24,
        "legacy 6-offer sheet must auto-heal to 24"
    );
    let mut healed_tabs = [0usize; 5];
    for offer in healed_goods.values() {
        let wid = offer.get("id").and_then(DtoValue::as_u32).unwrap();
        let tab = mystery_ware_tab(wid).unwrap();
        healed_tabs[tab as usize] += 1;
    }
    assert_eq!(&healed_tabs[1..=4], &[6, 6, 6, 6]);
}
