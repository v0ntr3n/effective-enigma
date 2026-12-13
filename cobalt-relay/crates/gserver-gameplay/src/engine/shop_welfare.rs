use std::collections::BTreeMap;

use crate::protocol::{rpc, DtoValue, PushPacket, RpcRequest};
use crate::shop_pub::RafflePool;

use super::{
    dto_to_key_string, dto_to_u32_vec, parse_optional_nonneg_dto_u32,
    parse_optional_positive_dto_u32, push_res, req_nonneg_u32, req_nonneg_u64, req_pos_u32,
    GameplayEngine,
};

fn parse_pos_and_count(req: &RpcRequest, default_count: u32) -> Result<(u32, u32), &'static str> {
    let check_cnt = |v: Option<&DtoValue>| -> Result<u32, &'static str> {
        match parse_optional_positive_dto_u32(v, "invalid_raffle_num")? {
            Some(n) if n == 1 || n == 10 => Ok(n),
            Some(_) => Err("invalid_raffle_num"),
            None => Ok(default_count),
        }
    };
    if let Some(z) = req.arg_zero() {
        Ok((
            parse_optional_nonneg_dto_u32(Some(z), "invalid_raffle_pos")?.unwrap_or(0),
            check_cnt(req.arg_at_lua0(1))?,
        ))
    } else if req.args.len() == 1
        && parse_optional_nonneg_dto_u32(req.args.first(), "invalid_raffle_pos")? == Some(10)
    {
        Ok((0, 10))
    } else {
        Ok((
            parse_optional_nonneg_dto_u32(req.args.first(), "invalid_raffle_pos")?.unwrap_or(0),
            check_cnt(req.args.get(1))?,
        ))
    }
}

impl GameplayEngine {
    pub(super) fn try_dispatch_shop_welfare(
        &mut self,
        uid: u64,
        use_tm_realm: bool,
        is_tm: bool,
        req: &RpcRequest,
        m: &str,
        now_ts: u64,
        client_pushes: &mut Vec<PushPacket>,
    ) -> Option<Result<DtoValue, &'static str>> {
        let Self {
            players,
            tm_players,
            raffle,
            tm_raffle,
            secondary_raffle,
            tm_secondary_raffle,
            shop,
            trader_shop,
            babel_shop,
            activity_shop,
            copy,
            tm_dota_tower,
            sign_online,
            tm_sign_online,
            daily_task,
            tm_daily_task,
            achievements,
            tm_achievements,
            eat_chicken,
            tm_eat_chicken,
            find_back,
            tm_find_back,
            tm_progress,
            tm_treasure_box,
            hero_book,
            tm_hero_book,
            events_db,
            ..
        } = self;

        let active_players = if use_tm_realm { tm_players } else { players };
        let active_raffle = if use_tm_realm { tm_raffle } else { raffle };
        let active_sec_raffle = if use_tm_realm {
            tm_secondary_raffle
        } else {
            secondary_raffle
        };
        let active_sign_online = if use_tm_realm {
            tm_sign_online
        } else {
            sign_online
        };
        let active_daily_task = if use_tm_realm {
            tm_daily_task
        } else {
            daily_task
        };
        let active_achievements = if use_tm_realm {
            tm_achievements
        } else {
            achievements
        };
        let active_eat_chicken = if use_tm_realm {
            tm_eat_chicken
        } else {
            eat_chicken
        };
        let active_find_back = if use_tm_realm {
            tm_find_back
        } else {
            find_back
        };
        let active_hero_book = if use_tm_realm {
            tm_hero_book
        } else {
            hero_book
        };

        let synthesized_named_args;
        let sec_args: &[DtoValue] = if req.args.is_empty() && !req.named_args.is_empty() {
            synthesized_named_args = vec![DtoValue::map(req.named_args.iter().cloned())];
            &synthesized_named_args[..]
        } else {
            &req.args[..]
        };

        let sec_res = {
            let player = active_players.get_mut(&uid).unwrap();
            active_sec_raffle
                .dispatch_rpc(&req.method, sec_args, player, now_ts)
                .or_else(|| {
                    (m != req.method)
                        .then(|| active_sec_raffle.dispatch_rpc(m, sec_args, player, now_ts))
                        .flatten()
                })
        };
        if let Some(sr) = sec_res {
            if sr.is_ok() && matches!(m, "godarmRaffle.singleRaffle" | "godarmRaffle.multiRaffle") {
                if let Some(tp) = active_daily_task.record_progress_push(uid, 33, 1) {
                    client_pushes.push(tp);
                }
            }
            return Some(push_res(sr, client_pushes));
        }

        let out: Result<Option<DtoValue>, &'static str> = (|| {
            let ret: Result<DtoValue, &'static str> = match m {
                // --- Shops ---
                rpc::SHOP_GET_INFO
                | "shop.getShopInfo"
                | "arenashop.getShopInfo"
                | "soulshop.getShopInfo"
                | "clanshop.getShopInfo"
                | "towershop.getShopInfo"
                | "mysteryshop.getShopInfo" => {
                    let def = match m {
                        "arenashop.getShopInfo" => 2,
                        "soulshop.getShopInfo" => 3,
                        "clanshop.getShopInfo" => 5,
                        "towershop.getShopInfo" => 7,
                        "mysteryshop.getShopInfo" => 12,
                        "shop.getShopInfo" => 8,
                        _ => 1,
                    };
                    let (p_vip, p_lv) = active_players
                        .get(&uid)
                        .map_or((0, 60), |p| (p.vip, p.level));
                    Ok(shop.get_info_for_player(
                        uid,
                        req_pos_u32(req, 0, def, "invalid_shop_type")?,
                        is_tm,
                        p_vip,
                        p_lv,
                        now_ts,
                    ))
                }
                rpc::SHOP_BUY => {
                    let (shop_type, goods_key) = (
                        req_pos_u32(req, 0, 1, "invalid_shop_type")?,
                        dto_to_key_string(req.args.get(1)),
                    );
                    let (idx, id, buy_num) = (
                        req_nonneg_u32(req, 2, 1, "invalid_offer_idx")?,
                        req_nonneg_u32(req, 3, 0, "invalid_offer_id")?,
                        req_pos_u32(req, 4, 1, "invalid_buy_num")?,
                    );
                    let out = shop.buy_ext(
                        active_players.get_mut(&uid).unwrap(),
                        shop_type,
                        is_tm,
                        &goods_key,
                        idx,
                        id,
                        buy_num,
                        now_ts,
                    );
                    if out.is_ok() {
                        super::daily_credit::credit_shop_pill_task(
                            shop,
                            active_daily_task,
                            uid,
                            (shop_type, is_tm, idx, id, buy_num),
                            client_pushes,
                        );
                    }
                    push_res(out, client_pushes)
                }
                rpc::SHOP_REFRESH => {
                    let st = req_pos_u32(req, 0, 1, "invalid_shop_type")?;
                    push_res(
                        shop.refresh_ext(active_players.get_mut(&uid).unwrap(), st, is_tm, now_ts),
                        client_pushes,
                    )
                }
                rpc::SHOP_MULTI_REFRESH => {
                    let st = req_pos_u32(req, 0, 1, "invalid_shop_type")?;
                    push_res(
                        shop.multi_refresh_ext(
                            active_players.get_mut(&uid).unwrap(),
                            st,
                            is_tm,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                rpc::SHOP_QUICK_BUY => {
                    let (st, items, heroes) = (
                        req_pos_u32(req, 0, 1, "invalid_shop_type")?,
                        dto_to_u32_vec(req.args.get(1)),
                        dto_to_u32_vec(req.args.get(2)),
                    );
                    let rm = req_nonneg_u32(req, 3, 1, "invalid_refresh_mode")?;
                    let gl = req_nonneg_u64(req, 4, 500, "invalid_gold_limit")?;
                    let (mr, consume) = match req.args.get(5) {
                        Some(DtoValue::Array(_) | DtoValue::Map(_)) => {
                            (500, dto_to_u32_vec(req.args.get(5)))
                        }
                        _ => (
                            req_nonneg_u32(req, 5, 5, "invalid_max_refresh")?,
                            Vec::new(),
                        ),
                    };
                    push_res(
                        shop.quick_buy_with_consume(
                            active_players.get_mut(&uid).unwrap(),
                            st,
                            is_tm,
                            &items,
                            &heroes,
                            rm,
                            gl,
                            mr,
                            &consume,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                rpc::SHOP_AUTO_BUY => {
                    let shop_type = req_pos_u32(req, 0, 1, "invalid_shop_type")?;
                    let mut quick_tb = Vec::new();
                    if let Some(DtoValue::Array(arr)) = req.args.get(1) {
                        for entry in arr {
                            if let Some(sub) = entry.as_array() {
                                quick_tb.push((
                                    parse_optional_positive_dto_u32(
                                        sub.first(),
                                        "invalid_offer_idx",
                                    )?
                                    .unwrap_or(1),
                                    parse_optional_nonneg_dto_u32(sub.get(1), "invalid_offer_id")?
                                        .unwrap_or(0),
                                    parse_optional_positive_dto_u32(sub.get(2), "invalid_buy_num")?
                                        .unwrap_or(1),
                                ));
                            }
                        }
                    }
                    let gold_limit = req_nonneg_u32(req, 2, 1_000, "invalid_gold_limit")?;
                    let out = shop.normal_shop_auto_buy_ext(
                        active_players.get_mut(&uid).unwrap(),
                        shop_type,
                        is_tm,
                        &quick_tb,
                        gold_limit,
                        now_ts,
                    );
                    if let Ok((ref res_dto, _)) = out {
                        super::daily_credit::credit_normal_shop_auto_buy_tasks(
                            shop,
                            active_daily_task,
                            uid,
                            (shop_type, is_tm),
                            &quick_tb,
                            res_dto,
                            client_pushes,
                        );
                    }
                    push_res(out, client_pushes)
                }
                "timeMachineTrader.getInfo" | "traderShop.getInfo" => {
                    Ok(trader_shop.get_info(uid, now_ts))
                }
                "timeMachineTrader.buyFreeGift" | "traderShop.buyFreeGift" | "traderShop.buy" => {
                    let gift_id = req_pos_u32(req, 0, 1, "invalid_trader_gift")?;
                    push_res(
                        trader_shop.buy_free_gift(
                            active_players.get_mut(&uid).unwrap(),
                            gift_id,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "timeMachineTrader.recvFundReward" | "traderShop.recvFundReward" => {
                    let fund_id = req_pos_u32(req, 0, 1, "invalid_fund_id")?;
                    push_res(
                        trader_shop.recv_fund_reward(
                            active_players.get_mut(&uid).unwrap(),
                            fund_id,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "babeltowerShop.getShopInfo" | "babeltowerShop.getInfo" => {
                    Ok(babel_shop.get_shop_info(uid))
                }
                "babeltowerShop.buy" | "babeltower.buy" => {
                    let (goods_id, num) = if req.args.len() >= 4 {
                        (
                            req_pos_u32(req, 2, 1001, "invalid_goods_id")?,
                            req_pos_u32(req, 3, 1, "invalid_buy_num")?,
                        )
                    } else {
                        (
                            req_pos_u32(req, 0, 1001, "invalid_goods_id")?,
                            req_pos_u32(req, 1, 1, "invalid_buy_num")?,
                        )
                    };
                    push_res(
                        babel_shop.buy_floor_item(
                            active_players.get_mut(&uid).unwrap(),
                            goods_id,
                            num,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "babeltowerShop.buyGoods" => {
                    let mut buy_tb = Vec::new();
                    if let Some(DtoValue::Map(map)) = req.args.first() {
                        for (k, v) in map {
                            let gid = k.parse::<u32>().map_err(|_| "invalid_buy_num")?;
                            if gid == 0 {
                                return Err("invalid_goods_id");
                            }
                            buy_tb.push((
                                gid,
                                parse_optional_positive_dto_u32(Some(v), "invalid_buy_num")?
                                    .ok_or("invalid_buy_num")?,
                            ));
                        }
                    } else if let Some(gid_val) = req.args.first() {
                        if let Some(gid) =
                            parse_optional_positive_dto_u32(Some(gid_val), "invalid_goods_id")?
                        {
                            buy_tb.push((gid, req_pos_u32(req, 1, 1, "invalid_buy_num")?));
                        }
                    }
                    push_res(
                        babel_shop.buy_sweep_goods(
                            active_players.get_mut(&uid).unwrap(),
                            &buy_tb,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "limitShop.getInfo"
                | "discount.getInfo"
                | "mergeDiscount.getInfo"
                | "dailyDiscount.getInfo" => Ok(activity_shop.get_info(uid, "limit")),
                "activityBusinessman.getInfo" => {
                    let base = activity_shop.get_info(uid, "businessman");
                    let va_buy = base
                        .get("va_buy")
                        .cloned()
                        .unwrap_or_else(|| DtoValue::Map(BTreeMap::new()));
                    let va_discount_info = DtoValue::Map(
                        (1..=12u32)
                            .map(|i| (i.to_string(), DtoValue::from(0u32)))
                            .collect(),
                    );
                    let mut map = BTreeMap::from([
                        ("schedule".to_owned(), DtoValue::from(0u32)),
                        ("va_discount_buy".to_owned(), va_buy),
                        ("va_discount_info".to_owned(), va_discount_info),
                        ("va_all".to_owned(), DtoValue::Map(BTreeMap::new())),
                        ("all_num".to_owned(), DtoValue::from(0u32)),
                        ("recharge_id".to_owned(), DtoValue::from(0u32)),
                        ("recharge_num".to_owned(), DtoValue::from(0u32)),
                        ("schedule_full_time".to_owned(), DtoValue::from(0u64)),
                    ]);
                    for i in 1..=12u32 {
                        map.insert(format!("discount_num_{i}"), DtoValue::from(0u32));
                    }
                    Ok(DtoValue::Map(map))
                }
                "activityBusinessman.buyDiscount" => {
                    let mut map = BTreeMap::from([
                        ("all_num".to_owned(), DtoValue::from(1u32)),
                        ("recharge_id".to_owned(), DtoValue::from(0u32)),
                        ("schedule_full_time".to_owned(), DtoValue::from(0u64)),
                    ]);
                    for i in 1..=12u32 {
                        map.insert(format!("discount_num_{i}"), DtoValue::from(1u32));
                    }
                    Ok(DtoValue::Map(map))
                }
                "activityBusinessman.getReward" | "activityBusinessman.receiveRechargeGold" => {
                    Ok(DtoValue::from("ok"))
                }
                "weekendShop.getInfo" | "weekGift.getInfo" | "activityWeekGift.getInfo" => {
                    Ok(activity_shop.get_info(uid, "weekend"))
                }
                "scoreShop.getInfo" | "activityAnniversary6Shop.getInfo" => {
                    Ok(activity_shop.get_info(uid, "score"))
                }
                "limitShop.buy"
                | "discount.buy"
                | "mergeDiscount.buy"
                | "dailyDiscount.buy"
                | "activityBusinessman.buy"
                | "weekendShop.buy"
                | "weekGift.buy"
                | "activityWeekGift.buy"
                | "scoreShop.buy"
                | "scoreShop.exchange"
                | "activityActiveTaskShop.buy"
                | "activityAnniversary6Shop.buy"
                | "activity8Years.exchangeYearShop"
                | "activity9Years.exchangeShop"
                | "activity9Years.cakeExchange"
                | "happyLottery.happyLotteryShop"
                | "activitySaveGoldExchange.exchangeReward"
                | "activityRareTreasure.exchangeByDailyScore"
                | "activityDoubleGift.exchange" => {
                    let (pack_id, qty) = (
                        req_pos_u32(req, 0, 1, "invalid_pack_id")?,
                        req_pos_u32(req, 1, 1, "invalid_buy_num")?,
                    );
                    let (kind, cost, cap, tid, per_qty) = if matches!(
                        m,
                        "limitShop.buy"
                            | "discount.buy"
                            | "mergeDiscount.buy"
                            | "dailyDiscount.buy"
                            | "activityBusinessman.buy"
                    ) {
                        ("limit", 100, 10, 16012, 1)
                    } else if matches!(
                        m,
                        "weekendShop.buy" | "weekGift.buy" | "activityWeekGift.buy"
                    ) {
                        ("weekend", 150, 5, 22102, 2)
                    } else {
                        ("score", 50, 20, 17002, 5)
                    };
                    push_res(
                        activity_shop.buy_pack(
                            active_players.get_mut(&uid).unwrap(),
                            kind,
                            pack_id,
                            qty,
                            cost,
                            cap,
                            tid,
                            per_qty,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }

                // --- Tavern Raffle & Recruitment ---
                rpc::RAFFLE_GET_INFO => Ok(active_raffle.get_info(uid, now_ts)),
                rpc::RAFFLE_SINGLE | "raffle.raffle" | rpc::RAFFLE_MULTI => {
                    let is_multi = m == rpc::RAFFLE_MULTI;
                    let pool = RafflePool::from_u32(req_pos_u32(req, 0, 2, "invalid_raffle_pool")?)
                        .ok_or("invalid_raffle_pool")?;
                    let count = if is_multi { 10 } else { 1 };
                    let out = active_raffle.draw_standard(
                        active_players.get_mut(&uid).unwrap(),
                        pool,
                        count,
                        !is_multi,
                        now_ts,
                    );
                    if out.is_ok() {
                        if let Some(tp) = active_daily_task.record_progress_push(uid, 8, count) {
                            client_pushes.push(tp);
                        }
                        if matches!(pool, RafflePool::Divine) {
                            if let Some(tp) = active_daily_task.record_progress_push(uid, 9, count)
                            {
                                client_pushes.push(tp);
                            }
                        }
                    }
                    push_res(out, client_pushes)
                }
                rpc::RAFFLE_AUTO => {
                    let out = active_raffle
                        .draw_auto_warrior(active_players.get_mut(&uid).unwrap(), now_ts);
                    if let Ok((ref dto, _)) = out {
                        let drawn = dto
                            .get("reward")
                            .and_then(DtoValue::as_array)
                            .map_or(1, |a| a.len().max(1) as u32);
                        if let Some(tp) = active_daily_task.record_progress_push(uid, 8, drawn) {
                            client_pushes.push(tp);
                        }
                    }
                    push_res(out, client_pushes)
                }
                rpc::RAFFLE_HOT | rpc::RAFFLE_MULTI_HOT | rpc::RAFFLE_RED => {
                    let (pool, def_cnt, force_10) = match m {
                        rpc::RAFFLE_MULTI_HOT => (RafflePool::HotLimit, 10, true),
                        rpc::RAFFLE_RED => (RafflePool::RedHero, 1, false),
                        _ => (RafflePool::HotLimit, 1, false),
                    };
                    let (pos, cnt) = parse_pos_and_count(req, def_cnt)?;
                    let real_cnt = if force_10 { 10 } else { cnt };
                    let out = active_raffle.draw_hot_or_red(
                        active_players.get_mut(&uid).unwrap(),
                        pool,
                        pos,
                        real_cnt,
                        now_ts,
                    );
                    if out.is_ok() {
                        if let Some(tp) = active_daily_task.record_progress_push(uid, 8, real_cnt) {
                            client_pushes.push(tp);
                        }
                        if let Some(tp) = active_daily_task.record_progress_push(uid, 9, real_cnt) {
                            client_pushes.push(tp);
                        }
                    }
                    push_res(out, client_pushes)
                }
                rpc::RAFFLE_BUY_TOKEN | "raffle.buyRaffleToken" => {
                    let a0 = req_pos_u32(req, 0, 1, "invalid_buy_num")?;
                    let qty_opt = (req.args.len() >= 2 && a0 >= 10_000)
                        .then(|| req_pos_u32(req, 1, 1, "invalid_buy_num"))
                        .transpose()?;
                    let player = active_players.get_mut(&uid).unwrap();
                    push_res(
                        match qty_opt {
                            Some(qty) => active_raffle.buy_token_by_tid(player, a0, qty, now_ts),
                            None => active_raffle.buy_token(player, a0, now_ts),
                        },
                        client_pushes,
                    )
                }
                rpc::RAFFLE_RECEIVE_LUCK
                | rpc::RAFFLE_RECEIVE_LUCK_HOT
                | rpc::RAFFLE_RECEIVE_LUCK_RED => {
                    let (pool, def_idx, err2) = match m {
                        rpc::RAFFLE_RECEIVE_LUCK_HOT => {
                            (RafflePool::HotLimit, 250, "invalid_raffle_pos")
                        }
                        rpc::RAFFLE_RECEIVE_LUCK_RED => {
                            (RafflePool::RedHero, 250, "invalid_raffle_pos")
                        }
                        _ => (RafflePool::Divine, 500, "invalid_hero_choice_index"),
                    };
                    let (luck_or_idx, second) = (
                        req_pos_u32(req, 0, def_idx, "invalid_box_index")?,
                        req_nonneg_u32(req, 1, 0, err2)?,
                    );
                    push_res(
                        active_raffle.receive_luck_box(
                            active_players.get_mut(&uid).unwrap(),
                            pool,
                            luck_or_idx,
                            second,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                rpc::RAFFLE_REFRESH_HOT => push_res(
                    active_raffle
                        .refresh_hot_by_hand(active_players.get_mut(&uid).unwrap(), now_ts),
                    client_pushes,
                ),
                rpc::RECRUITMENT_GET_INFO => Ok(active_raffle.get_recruitment_info(uid)),
                rpc::RECRUITMENT_RECEIVE_REWARD | "recruitment.receiveReward" => {
                    let tier = req_pos_u32(req, 0, 1, "invalid_recruitment_tier")?;
                    push_res(
                        active_raffle.receive_recruitment_reward(
                            active_players.get_mut(&uid).unwrap(),
                            tier,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }

                // --- TM Progress, TreasureBox & HeroBook ---
                "progress.getInfo" => Ok(tm_progress.get_info(
                    &active_players[&uid],
                    copy.max_tm_copy_stage_id(uid),
                    tm_dota_tower.max_normal_layer(uid),
                )),
                "progress.receiveReward" => {
                    let id = req_pos_u32(req, 0, 0, "invalid_reward_id")?;
                    let (mc, md) = (
                        copy.max_tm_copy_stage_id(uid),
                        tm_dota_tower.max_normal_layer(uid),
                    );
                    push_res(
                        tm_progress.receive_reward(
                            active_players.get_mut(&uid).unwrap(),
                            mc,
                            md,
                            id,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "timeMachineTreasureBox.getInfo" => Ok(tm_treasure_box.get_info(uid)),
                "timeMachineTreasureBox.openBox" => {
                    let (box_id, explicit_count) = (
                        req_pos_u32(req, 0, 1, "invalid_box_id")?,
                        parse_optional_positive_dto_u32(req.args.get(1), "invalid_open_count")?,
                    );
                    push_res(
                        tm_treasure_box.open_box(
                            active_players.get_mut(&uid).unwrap(),
                            box_id,
                            explicit_count,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "timeMachineTreasureBox.boxLevelUp" => {
                    tm_treasure_box.box_level_up(uid, req_pos_u32(req, 0, 1, "invalid_box_id")?)
                }
                "heroBook.getInfo" => Ok(active_hero_book.get_info(&active_players[&uid])),
                "heroBook.activate" => {
                    let htid = req_pos_u32(req, 0, 0, "invalid_hero_id")?;
                    push_res(
                        active_hero_book.activate(
                            active_players.get_mut(&uid).ok_or("user_not_found")?,
                            htid,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }

                // --- Sign, SuperCheckin, Online, DailyTask, MainTask, Achievements, EatChicken, FindBack & ActivityConf ---
                rpc::SIGN_GET_INFO | "sign.getSignInfo" | "sign.getNormalInfo" => {
                    Ok(active_sign_online.get_sign_info_with_recharge(
                        uid,
                        active_players
                            .get(&uid)
                            .map_or(0, |p| p.gold_recharge_accum_all),
                        now_ts,
                    ))
                }
                rpc::SIGN_TODAY | rpc::SIGN_GAIN_NORMAL => push_res(
                    active_sign_online.sign_today(active_players.get_mut(&uid).unwrap(), now_ts),
                    client_pushes,
                ),
                rpc::SIGN_GAIN_ACC => {
                    let days = req_pos_u32(req, 0, 1, "invalid_sign_days")?;
                    push_res(
                        active_sign_online.gain_acc_sign_reward(
                            active_players.get_mut(&uid).unwrap(),
                            days,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                rpc::SIGN_GAIN_VIP => {
                    let vip = req_pos_u32(req, 0, 1, "invalid_vip_level")?;
                    push_res(
                        active_sign_online.gain_vip_sign_reward(
                            active_players.get_mut(&uid).unwrap(),
                            vip,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                rpc::SIGN_GAIN_RECHARGE => {
                    let tier = req_pos_u32(req, 0, 1, "invalid_recharge_sign_tier")?;
                    push_res(
                        active_sign_online.gain_recharge_sign_reward(
                            active_players.get_mut(&uid).unwrap(),
                            tier,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                rpc::SUPER_CHECKIN_GET_INFO | "superSign.getInfo" => {
                    Ok(active_sign_online.get_super_checkin_info(uid, now_ts))
                }
                rpc::SUPER_CHECKIN_SIGN | "superSign.sign" => {
                    let day = req_pos_u32(
                        req,
                        0,
                        ((crate::battle_copy::utc7_day_index(now_ts) % 30) + 1) as u32,
                        "invalid_day",
                    )?;
                    push_res(
                        active_sign_online.super_checkin_sign(
                            active_players.get_mut(&uid).unwrap(),
                            day,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                rpc::SUPER_CHECKIN_FETCH
                | "superSign.receiveAccReward"
                | "superCheckin.fetch"
                | "superCheckin.gainReward" => push_res(
                    active_sign_online
                        .super_checkin_fetch_reward(active_players.get_mut(&uid).unwrap(), now_ts),
                    client_pushes,
                ),
                rpc::ONLINE_GET_INFO | "online.getOnlineInfo" => Ok(
                    active_sign_online.get_online_info_ext(&active_players[&uid], false, now_ts)
                ),
                rpc::OPEN_ONLINE_GET_INFO => {
                    Ok(active_sign_online.get_online_info_ext(&active_players[&uid], true, now_ts))
                }
                rpc::ONLINE_FETCH | "online.fetchOnlineReward" | "online.recv" => {
                    let tier = req_pos_u32(req, 0, 1, "invalid_online_tier")?;
                    push_res(
                        active_sign_online.fetch_online_reward_ext(
                            active_players.get_mut(&uid).unwrap(),
                            tier,
                            false,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                rpc::OPEN_ONLINE_RECEIVE => {
                    let tier = req_pos_u32(req, 0, 1, "invalid_online_tier")?;
                    push_res(
                        active_sign_online.fetch_online_reward_ext(
                            active_players.get_mut(&uid).unwrap(),
                            tier,
                            true,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "dailytask.getInfo" | "dailytask.getDailyTaskInfo" => {
                    Ok(active_daily_task.get_info_at(&active_players[&uid], now_ts))
                }
                "dailytask.receiveTask" | "dailytask.complete" | "dailytask.getTaskPrize" => {
                    let tid = req_pos_u32(req, 0, 1, "invalid_task_id")?;
                    push_res(
                        active_daily_task.receive_task(
                            active_players.get_mut(&uid).unwrap(),
                            tid,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "dailytask.receiveActivePoint"
                | "dailytask.fetchReward"
                | "dailytask.receiveActivePrize" => {
                    let sc = req_pos_u32(req, 0, 20, "invalid_active_score")?;
                    push_res(
                        active_daily_task.receive_active_point(
                            active_players.get_mut(&uid).unwrap(),
                            sc,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "dailytask.receiveAllTask" | "dailytask.oneKeyReceive" => push_res(
                    active_daily_task
                        .receive_all_task(active_players.get_mut(&uid).unwrap(), now_ts),
                    client_pushes,
                ),
                "task.getAllTask" | "task.getAllMainTasks" | "task.getInfo" => {
                    Ok(active_daily_task.get_all_main_tasks(uid))
                }
                "task.completeMainTask" | "task.complete" => {
                    let tid = req_pos_u32(req, 0, 1, "invalid_task_id")?;
                    push_res(
                        active_daily_task.complete_main_task(
                            active_players.get_mut(&uid).unwrap(),
                            tid,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "achievements.getShowAchievements" | "achievements.getInfo" => {
                    Ok(active_achievements.get_show_achievements(uid))
                }
                "achievements.getPointRewardInfo"
                | "achievements.getShowAchievementsPointReward" => {
                    Ok(active_achievements.get_point_reward_info(uid))
                }
                "achievements.receiveAchievementPrize"
                | "achievements.receivePrize"
                | "achievements.fetchPrize" => {
                    let aid = req_pos_u32(req, 0, 1, "invalid_achievement_id")?;
                    push_res(
                        active_achievements.receive_achievement_prize(
                            active_players.get_mut(&uid).unwrap(),
                            aid,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "achievements.receiveAchievementPointPrize" | "achievements.receivePointPrize" => {
                    let bid = req_pos_u32(req, 0, 1, "invalid_box_id")?;
                    push_res(
                        active_achievements.receive_achievement_point_prize(
                            active_players.get_mut(&uid).unwrap(),
                            bid,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "eatChicken.getInfo" => Ok(active_eat_chicken.get_info(uid, now_ts)),
                "eatChicken.eat" | "eatChicken.eatChicken" => push_res(
                    active_eat_chicken.eat_chicken(active_players.get_mut(&uid).unwrap(), now_ts),
                    client_pushes,
                ),
                "recoverReward.getInfo" => {
                    Ok(active_find_back.get_info(&active_players[&uid], now_ts))
                }
                "recoverReward.recover" => {
                    let (rt, id) = (
                        req_pos_u32(req, 0, 1, "invalid_recover_type")?,
                        req_pos_u32(req, 1, 0, "invalid_recover_id")?,
                    );
                    push_res(
                        active_find_back.recover(
                            active_players.get_mut(&uid).unwrap(),
                            rt,
                            id,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "recoverReward.recoverAll" => {
                    let (rt, ids) = (
                        req_pos_u32(req, 0, 1, "invalid_recover_type")?,
                        dto_to_u32_vec(req.args.get(1)),
                    );
                    push_res(
                        active_find_back.recover_all(
                            active_players.get_mut(&uid).unwrap(),
                            rt,
                            &ids,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                rpc::ACTIVITY_GET_CONF => Ok(events_db.build_activity_conf_dto(now_ts)),

                _ => return Ok(None),
            };
            ret.map(Some)
        })();
        out.transpose()
    }
}
