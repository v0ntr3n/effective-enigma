use super::*;

pub(super) fn try_handle(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
    prev_tm_scope: bool,
) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let now_i64 = ctx.now_i64;
    let _ = (uid, is_tm, now_ts, now_i64, prev_tm_scope);
    match m {
        "activity8Years.luckyBuyTicket" => {
            let num = match parse_optional_positive_u32(arg_val(req, 0), "invalid_buy_num") {
                Ok(opt) => u64::from(opt.unwrap_or(1)),
                Err(code) => return rpc_err(code),
            };
            if num > 10 {
                return rpc_err("invalid_buy_num");
            }
            ctx.mutate_sync_user(
                |p| {
                    p.consume_currency(CurrencyType::Gold, 100 * num, now_ts)?;
                    add_eight_years_currency(p, "lucky_ticket", num);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "activity8Years.luckyLottery" | "activity8Years.wheelLottery" => {
            let count = match parse_optional_positive_u32(arg_val(req, 0), "invalid_lottery_num") {
                Ok(opt) => opt.unwrap_or(1).clamp(1, 10),
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync(
                |p| {
                    let mut ey = get_sub_obj(p, "eight_years");
                    let mut wheel_positions = Vec::with_capacity(count as usize);
                    let mut lucky_rolls: Vec<Value> = Vec::with_capacity(count as usize);
                    let mut rewards: Vec<Triplet> = Vec::new();
                    let need = u64::from(count);
                    if m == "activity8Years.wheelLottery" {
                        let cur_ticket = obj_u64(&ey, "wheel_ticket", 2);
                        if cur_ticket < need {
                            return Err(PlayerError::InvalidParameter("insufficient_ticket".into()));
                        }
                        let cur_num = obj_u64(&ey, "wheel_num", 0);
                        ey.insert("wheel_ticket".into(), PlayerJson::from(cur_ticket - need));
                        ey.insert("wheel_num".into(), PlayerJson::from(cur_num + need));
                        for i in 0..need {
                            let mix = now_ts
                                .wrapping_mul(6_364_136_223_846_793_005)
                                .wrapping_add(uid.wrapping_mul(1_442_695_040_888_963_407))
                                .wrapping_add((cur_num + i + 1).wrapping_mul(2_654_435_761));
                            let pos = pick_weighted_1based(&EIGHT_YEARS_TURNTABLE_WEIGHTS, mix);
                            wheel_positions.push(Value::Int(pos as i32));
                            rewards.push(EIGHT_YEARS_TURNTABLE_JACKPOT[pos - 1]);
                        }
                    } else {
                        let cur_ticket = obj_u64(&ey, "lucky_ticket", 5);
                        if cur_ticket < need {
                            return Err(PlayerError::InvalidParameter("insufficient_ticket".into()));
                        }
                        let cur_total = obj_u64(&ey, "lucky_ticket_total", 0);
                        let cur_num = obj_u64(&ey, "lucky_num", 0);
                        ey.insert("lucky_ticket".into(), PlayerJson::from(cur_ticket - need));
                        ey.insert(
                            "lucky_ticket_total".into(),
                            PlayerJson::from(cur_total.saturating_add(need)),
                        );
                        ey.insert(
                            "lucky_num".into(),
                            PlayerJson::from(cur_num.saturating_add(need * 3)),
                        );
                        for i in 0..need {
                            let mut row = Vec::with_capacity(3);
                            for reel in 0..3u64 {
                                let mix = now_ts
                                    .wrapping_mul(6_364_136_223_846_793_005)
                                    .wrapping_add(uid.wrapping_mul(1_442_695_040_888_963_407))
                                    .wrapping_add(
                                        (cur_total + i + 1)
                                            .wrapping_mul(3)
                                            .wrapping_add(reel + 1)
                                            .wrapping_mul(2_654_435_761),
                                    );
                                let idx =
                                    pick_weighted_1based(&EIGHT_YEARS_LUCKDRAW_WEIGHTS, mix);
                                row.push(Value::Int(idx as i32));
                                rewards.push(EIGHT_YEARS_LUCKDRAW_POOL[idx - 1]);
                            }
                            lucky_rolls.push(Value::dense_array(row));
                        }
                    }
                    set_sub_obj(p, "eight_years", ey);
                    let (d, _) = grant_triplets(p, &rewards, now_ts)?;
                    Ok((d, (wheel_positions, lucky_rolls, rewards)))
                },
                |_, (wheel_positions, lucky_rolls, rewards)| {
                    if m == "activity8Years.luckyLottery" {
                        Value::dense_array(lucky_rolls)
                    } else {
                        vmap!(
                            "ret" => "ok",
                            "pos_id" => Value::dense_array(wheel_positions),
                            "reward" => triplets_to_amf3(&rewards),
                        )
                    }
                },
            )
        }

        "onlineFestival.receive" | "onlineFestivalReset.receive" => {
            let tier_id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_tier_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            let key = if m.starts_with("onlineFestivalReset") { "online_festival_reset" } else { "online_festival" };
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, key);
                    let mut recv = obj_nested(&st, "received");
                    let k = tier_id.to_string();
                    if obj_bool(&recv, &k, false) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    recv.insert(k, PlayerJson::Bool(true));
                    st.insert("received".into(), PlayerJson::Object(recv));
                    set_sub_obj(p, key, st);
                    Ok((grant_triplets(p, &[(1, 0, 50_000), (2, 0, 50), (4, 17_002, 2)], now_ts)?.0, ()))
                },
                |_, ()| vmap!("ret" => "ok", "id" => tier_id as i32),
            )
        }

        "activityDailyFundDraw.sign" => {
            let day_id = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_daily_fund_draw");
                    let mut signs = obj_nested(&st, "sign_list");
                    let k = day_id.to_string();
                    if signs.contains_key(&k) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    signs.insert(k, PlayerJson::from(1u32));
                    st.insert("sign_list".into(), PlayerJson::Object(signs));
                    let new_rebate = obj_u64(&st, "principal_rebate", 0).saturating_add(100);
                    st.insert("principal_rebate".into(), PlayerJson::from(new_rebate));
                    st.insert("fund_sum".into(), PlayerJson::from(obj_u64(&st, "fund_sum", 1000).saturating_add(100)));
                    set_sub_obj(p, "act_daily_fund_draw", st);
                    Ok((grant_triplets(p, &[(2, 0, 100), (1, 0, 50_000)], now_ts)?.0, new_rebate))
                },
                |_, rebate| vmap!("fund_rebate" => rebate as i32),
            )
        }

        "activityDailyFundDraw.receiveFund" => ctx.mutate_sync(
            |p| {
                let mut st = get_sub_obj(p, "act_daily_fund_draw");
                if obj_u64(&st, "fund_received", 0) > 0 {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                st.insert("fund_received".into(), PlayerJson::from(1u32));
                set_sub_obj(p, "act_daily_fund_draw", st);
                Ok((grant_triplets(p, &[(2, 0, 300), (1, 0, 100_000)], now_ts)?.0, ()))
            },
            |_, ()| {
                vmap!(
                    "fund_prin" => triplets_to_amf3(&[(2, 0, 300)]),
                    "fund_own" => triplets_to_amf3(&[(1, 0, 100_000)]),
                )
            },
        ),

        "activityDailyFundDraw.buyLotteryTicket" => {
            let count = req.args.first().and_then(Value::as_i64).unwrap_or(1).clamp(1, 100) as u64;
            ctx.mutate_sync_user(
                |p| {
                    p.consume_currency(CurrencyType::Gold, 50 * count, now_ts)?;
                    let mut st = get_sub_obj(p, "act_daily_fund_draw");
                    st.insert("lottery_ticket_num".into(), PlayerJson::from(obj_u64(&st, "lottery_ticket_num", 0).saturating_add(count)));
                    set_sub_obj(p, "act_daily_fund_draw", st);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "activityDailyFundDraw.chooseGridItem" => {
            let item_id = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let select_id = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_quiet(|p| {
                let mut st = get_sub_obj(p, "act_daily_fund_draw");
                let mut sel = obj_nested(&st, "selected_items");
                sel.insert(item_id.to_string(), PlayerJson::from(select_id));
                st.insert("selected_items".into(), PlayerJson::Object(sel));
                set_sub_obj(p, "act_daily_fund_draw", st);
                Ok(Value::String("ok".into()))
            })
        }

        "activityDailyFundDraw.lottery" => ctx.mutate_sync(
            |p| {
                let mut st = get_sub_obj(p, "act_daily_fund_draw");
                let cur_tickets = obj_u64(&st, "lottery_ticket_num", 0);
                if cur_tickets < 1 {
                    return Err(PlayerError::InvalidParameter("not_enough_ticket".into()));
                }
                let new_tickets = cur_tickets - 1;
                let total = obj_u64(&st, "lottery_total_num", 0).saturating_add(1);
                let (cur_floor, cur_round) = (obj_u64(&st, "cur_floor", 1).max(1), obj_u64(&st, "cur_round", 1).max(1));
                let pos_out = ((total - 1) % 6 + 1) as i32;
                let (next_floor, next_round) = if cur_floor >= 6 { (1, cur_round.saturating_add(1)) } else { (cur_floor.saturating_add(1), cur_round) };
                st.insert("lottery_ticket_num".into(), PlayerJson::from(new_tickets));
                st.insert("lottery_total_num".into(), PlayerJson::from(total));
                st.insert("cur_floor".into(), PlayerJson::from(next_floor));
                st.insert("cur_round".into(), PlayerJson::from(next_round));
                let mut rlist = obj_nested(&st, "reward_list");
                let rk = pos_out.to_string();
                rlist.insert(rk.clone(), PlayerJson::from(obj_u64(&rlist, &rk, 0).saturating_add(1)));
                st.insert("reward_list".into(), PlayerJson::Object(rlist));
                set_sub_obj(p, "act_daily_fund_draw", st);
                let (d, _) = grant_triplets(p, &[(2, 0, 150), (4, 16_012, 1)], now_ts)?;
                Ok((d, (pos_out, next_floor as i32, next_round as i32, new_tickets as i32)))
            },
            |_, (pos, fl, rd, tk)| vmap!("pos" => pos, "cur_floor" => fl, "cur_round" => rd, "lottery_ticket_num" => tk),
        ),

        "activityDailyFundDraw.useVoucher" => {
            let vid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_ok(|p| {
                let mut delta = try_consume_any_voucher_ticket(p, &[19_901, 19_902], now_ts)?;
                let mut st = get_sub_obj(p, "act_daily_fund_draw");
                let mut buys = obj_nested(&st, "charge_buy_list");
                let k = vid.to_string();
                buys.insert(k.clone(), PlayerJson::from(obj_u64(&buys, &k, 0).saturating_add(1)));
                st.insert("charge_buy_list".into(), PlayerJson::Object(buys));
                set_sub_obj(p, "act_daily_fund_draw", st);
                delta.merge(grant_triplets(p, &[(2, 0, 150)], now_ts)?.0);
                Ok(delta)
            })
        }

        "activity9Years.luckyLottery" => {
            let times = req.args.first().and_then(Value::as_i64).unwrap_or(1).clamp(1, 10) as u64;
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_nine_years");
                    let new_item = obj_u64(&st, "lucky_item", 0).saturating_add(times);
                    st.insert("lucky_score".into(), PlayerJson::from(obj_u64(&st, "lucky_score", 0).saturating_add(10 * times)));
                    st.insert("lucky_item".into(), PlayerJson::from(new_item));
                    set_sub_obj(p, "act_nine_years", st);
                    Ok((
                        grant_triplets(p, &[(2, 0, 100 * times), (4, 19_220, times)], now_ts)?.0,
                        new_item,
                    ))
                },
                |_, new_item| {
                    Value::dense_array(vec![vmap!(
                        "lucky_item" => new_item as i32,
                        "cur_lucky_item" => 1,
                        "list" => Value::dense_array(vec![Value::Int(1), Value::Int(1), Value::Int(1)]),
                        "lucky_reawrd" => triplets_to_amf3(&[(2, 0, 100 * times)]),
                        "lucky_num" => 1,
                    )])
                },
            )
        }

        "activity9Years.makeCake" | "activity9Years.openCakeBag" => {
            let count = req.args.first().and_then(Value::as_i64).unwrap_or(1).clamp(1, 50) as u64;
            let gold_drop = 100 * count;
            let silver_drop = 50_000 * count;
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_nine_years");
                    if m == "activity9Years.makeCake" {
                        for k in ["personal_score", "cross_guild_score"] {
                            st.insert(k.into(), PlayerJson::from(obj_u64(&st, k, 0).saturating_add(10 * count)));
                        }
                    } else {
                        for k in ["cake_bag_get_num", "cake_bag_day_num"] {
                            st.insert(k.into(), PlayerJson::from(obj_u64(&st, k, 0).saturating_add(count)));
                        }
                    }
                    set_sub_obj(p, "act_nine_years", st);
                    Ok((grant_triplets(p, &[(2, 0, gold_drop), (1, 0, silver_drop)], now_ts)?.0, ()))
                },
                |_, ()| {
                    if m == "activity9Years.openCakeBag" {
                        vmap!(
                            "gold" => u64_to_amf3(gold_drop),
                            "silver" => u64_to_amf3(silver_drop),
                        )
                    } else {
                        Value::String("ok".into())
                    }
                },
            )
        }

        "activity9Years.exchangeShop" | "activity9Years.cakeExchange" => {
            let item_id = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let count = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).clamp(1, 50) as u64;
            let bucket = if m == "activity9Years.cakeExchange" {
                "cake_exchange_info"
            } else {
                "exchange"
            };
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "act_nine_years");
                let mut sub = obj_nested(&st, bucket);
                let k = item_id.to_string();
                sub.insert(
                    k.clone(),
                    PlayerJson::from(obj_u64(&sub, &k, 0).saturating_add(count)),
                );
                st.insert(bucket.into(), PlayerJson::Object(sub));
                set_sub_obj(p, "act_nine_years", st);
                Ok(grant_triplets(p, &[(4, 16_012, count), (2, 0, 50 * count)], now_ts)?.0)
            })
        }

        "activity9Years.recvTargetReward" => {
            let exp_tid = req.args.first().and_then(Value::as_i64).filter(|&v| v > 0).map(|v| v as u32);
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_nine_years");
                    let mut sub = obj_nested(&st, "target_reward");
                    let mut claimed = Vec::new();
                    let range = exp_tid.map_or(1..=5u32, |id| id..=id);
                    for tid in range {
                        let k = tid.to_string();
                        if !obj_bool(&sub, &k, false) {
                            sub.insert(k, PlayerJson::Bool(true));
                            claimed.push(Value::Int(tid as i32));
                        }
                    }
                    if claimed.is_empty() {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    st.insert("target_reward".into(), PlayerJson::Object(sub));
                    set_sub_obj(p, "act_nine_years", st);
                    Ok((
                        grant_triplets(p, &[(2, 0, 150), (1, 0, 100_000)], now_ts)?.0,
                        claimed,
                    ))
                },
                |_, claimed| Value::dense_array(claimed),
            )
        }

        "activity9Years.recvLoginReward"
        | "activity9Years.recvEdictReward"
        | "activity9Years.recvTaskReward"
        | "activity9Years.recvTotalRechargeReward"
        | "activity9Years.recvBook"
        | "activity9Years.recvCardBoxReward"
        | "activity9Years.recvLuckyScoreReward"
        | "activity9Years.recvUnLimitBoxReward"
        | "activity9Years.buyFreeGift"
        | "activity9Years.useVoucher" => {
            let explicit_rid = req.args.first().and_then(Value::as_i64).filter(|&v| v > 0).map(|v| v as u32);
            let rid = explicit_rid.unwrap_or(1);
            let arg1 = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let bucket = match m {
                "activity9Years.recvLoginReward" => "login_info",
                "activity9Years.recvEdictReward" => "edict_info",
                "activity9Years.recvTaskReward" => "task",
                "activity9Years.recvTotalRechargeReward" => "recharge_reward",
                "activity9Years.recvTargetReward" => "target_reward",
                "activity9Years.recvBook" => "memory",
                "activity9Years.recvLuckyScoreReward" => "lucky_score_reward",
                "activity9Years.buyFreeGift" | "activity9Years.useVoucher" => "gift_info",
                _ => "exchange",
            };
            let is_rep = matches!(m, "activity9Years.recvUnLimitBoxReward" | "activity9Years.recvCardBoxReward");
            ctx.mutate_sync_ok(|p| {
                let mut delta = gserver_player::BagDelta::new();
                if m == "activity9Years.useVoucher" {
                    delta.merge(try_consume_any_voucher_ticket(
                        p,
                        &[19_901, 19_902],
                        now_ts,
                    )?);
                }
                let mut st = get_sub_obj(p, "act_nine_years");
                let mut sub = obj_nested(&st, bucket);
                let k = rid.to_string();
                match m {
                    "activity9Years.recvLoginReward" => {
                        let tier = match arg1 { 2 => "high", 3 => "rare", _ => "normal" };
                        let mut cell = obj_nested(&sub, &k);
                        if obj_bool(&cell, tier, false) {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        for t in ["normal", "high", "rare"] {
                            cell.entry(t.into()).or_insert(PlayerJson::Bool(false));
                        }
                        cell.insert(tier.into(), PlayerJson::Bool(true));
                        sub.insert(k, PlayerJson::Object(cell));
                    }
                    "activity9Years.recvEdictReward" => {
                        let has_high = obj_bool(&st, "edict_high", false)
                            || obj_bool(&st, "edict_all", false);
                        let has_rare = obj_bool(&st, "edict_rare", false)
                            || obj_bool(&st, "edict_all", false);
                        if explicit_rid.is_none() {
                            let mut any = false;
                            for pid in 1..=15u32 {
                                let pk = pid.to_string();
                                let mut cell = obj_nested(&sub, &pk);
                                for (t, ok) in [("normal", true), ("high", has_high), ("rare", has_rare)] {
                                    cell.entry(t.into()).or_insert(PlayerJson::Bool(false));
                                    if ok && !obj_bool(&cell, t, false) {
                                        cell.insert(t.into(), PlayerJson::Bool(true));
                                        any = true;
                                    }
                                }
                                sub.insert(pk, PlayerJson::Object(cell));
                            }
                            if !any {
                                return Err(PlayerError::InvalidParameter("already_claimed".into()));
                            }
                        } else {
                            let mut cell = obj_nested(&sub, &k);
                            let tier = match arg1 { 2 => "high", 3 => "rare", _ => "normal" };
                            if (tier == "high" && !has_high) || (tier == "rare" && !has_rare) {
                                return Err(PlayerError::InvalidParameter("edict_not_unlocked".into()));
                            }
                            if obj_bool(&cell, tier, false) {
                                return Err(PlayerError::InvalidParameter("already_claimed".into()));
                            }
                            for t in ["normal", "high", "rare"] {
                                cell.entry(t.into()).or_insert(PlayerJson::Bool(false));
                            }
                            cell.insert(tier.into(), PlayerJson::Bool(true));
                            sub.insert(k, PlayerJson::Object(cell));
                        }
                    }
                    "activity9Years.recvTaskReward" => {
                        crate::gameplay_dispatch::event_task_credits::claim_nine_years_task_reward(
                            &mut st,
                            &mut sub,
                            explicit_rid,
                            now_ts,
                        )?;
                    }
                    "activity9Years.recvBook" => {
                        if obj_bool(&sub, "is_book_recv", false) && explicit_rid.is_none() {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        if let Some(id) = explicit_rid {
                            let ik = id.to_string();
                            let mut cell = obj_nested(&sub, &ik);
                            if obj_bool(&cell, "is_book_recv", false) {
                                return Err(PlayerError::InvalidParameter("already_claimed".into()));
                            }
                            cell.insert("is_book_recv".into(), PlayerJson::Bool(true));
                            cell.insert("is_card_recv".into(), PlayerJson::Bool(true));
                            sub.insert(ik, PlayerJson::Object(cell));
                        }
                        sub.insert("is_book_recv".into(), PlayerJson::Bool(true));
                        sub.insert("is_card_recv".into(), PlayerJson::Bool(true));
                    }
                    _ => {
                        if !is_rep && sub.contains_key(&k) {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        sub.insert(k.clone(), PlayerJson::from(obj_u64(&sub, &k, 0).saturating_add(1)));
                        if m == "activity9Years.recvUnLimitBoxReward" {
                            st.insert("box_open_num".into(), PlayerJson::from(obj_u64(&st, "box_open_num", 0).saturating_add(1)));
                        } else if m == "activity9Years.useVoucher" {
                            apply_nine_years_unlock(&mut st, rid);
                        }
                    }
                }
                st.insert(bucket.into(), PlayerJson::Object(sub));
                set_sub_obj(p, "act_nine_years", st);
                delta.merge(grant_triplets(p, &[(2, 0, 150), (1, 0, 100_000)], now_ts)?.0);
                Ok(delta)
            })
        }

        "activityHeroesTreasure.setUltimatePrize" => {
            let idx = req.args.get(1).or_else(|| req.args.first()).and_then(Value::as_i64).unwrap_or(1).max(0) as u64;
            ctx.mutate_quiet(|p| {
                let mut st = get_sub_obj(p, "act_heroes_treasure");
                st.insert("ultimate_prize_idx".into(), PlayerJson::from(idx));
                set_sub_obj(p, "act_heroes_treasure", st);
                Ok(Value::String("ok".into()))
            })
        }

        "activityHeroesTreasure.nextLayer" | "activityHeroesTreasure.resetLayer" => ctx.mutate_quiet(|p| {
            let mut st = get_sub_obj(p, "act_heroes_treasure");
            if m == "activityHeroesTreasure.nextLayer" {
                st.insert("layer_id".into(), PlayerJson::from(obj_u64(&st, "layer_id", 1).max(1).saturating_add(1)));
            }
            st.insert("prize_info".into(), PlayerJson::empty_object());
            set_sub_obj(p, "act_heroes_treasure", st);
            Ok(Value::String("ok".into()))
        }),
        _ => None,
    }
}
