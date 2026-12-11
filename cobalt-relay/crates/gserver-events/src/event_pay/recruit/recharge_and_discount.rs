use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let _ = (uid, is_tm, now_ts);
    match m {
        "multipleFunds.receiveReward" | "multipleFunds.receiveAllReward" => {
            let fund_type = match parse_optional_positive_u32(arg_val(req, 0), "invalid_fund_type")
            {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=4).contains(&fund_type) {
                return rpc_err("invalid_fund_type");
            }
            let id = match parse_optional_positive_u32(arg_val(req, 1), "invalid_reward_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut mf = get_sub_obj(p, "multiple_funds");
                    let fk = format!("{fund_type}_1_free");
                    let mut fi = obj_nested(&mf, &fk);
                    if obj_u64(&fi, &id.to_string(), 0) >= 3 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    fi.insert(id.to_string(), PlayerJson::from(3u32));
                    mf.insert(fk, PlayerJson::Object(fi));
                    set_sub_obj(p, "multiple_funds", mf);
                    p.grant_currency(CurrencyType::Gold, 200, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "multipleFunds.useVoucher" => {
            let fund_type = match parse_optional_positive_u32(arg_val(req, 0), "invalid_fund_type")
            {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=4).contains(&fund_type) {
                return rpc_err("invalid_fund_type");
            }
            let stage = match parse_optional_positive_u32(arg_val(req, 1), "invalid_stage") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=6).contains(&stage) {
                return rpc_err("invalid_stage");
            }
            mutate_voucher(ctx, &[19_901, 19_902], 600, |p| {
                let push = fulfill_multiple_funds_charge(p, fund_type, stage, 600, is_tm, now_ts);
                Ok((BagDelta::new(), Vec::new(), push))
            })
        }

        // ====================================================================
        // Festival `Hoạt động` RPCs
        // ====================================================================
        "discount.buy" | "mergeDiscount.buy" => {
            let id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_discount_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            let raw_num = arg_val(req, 2)
                .filter(|v| !matches!(v, Value::Null | Value::Undefined))
                .or_else(|| arg_val(req, 1));
            let num = match parse_optional_positive_u32(raw_num, "invalid_buy_num") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            let Some(offer) = gserver_gameplay::festival_conf::lookup_discount_offer(id) else {
                return rpc_err("invalid_discount_id");
            };
            mutate_grant(
                ctx,
                |p| {
                    let today = gserver_player::utc7_day_index(now_ts);
                    let saved_day = p
                        .event_state
                        .get("festival_discount_day")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(u64::MAX);
                    let mut dc = if saved_day == today {
                        get_sub_obj(p, "festival_discount")
                    } else {
                        BTreeMap::new()
                    };
                    let k = id.to_string();
                    let bought = obj_u64(&dc, &k, 0) as u32;
                    if bought.saturating_add(num) > offer.buy_limit {
                        return Err(PlayerError::InvalidParameter(
                            "discount_limit_reached".into(),
                        ));
                    }
                    let total_gold = offer
                        .unit_gold
                        .checked_mul(u64::from(num))
                        .ok_or_else(|| PlayerError::InvalidParameter("invalid_buy_num".into()))?;
                    let total_qty = offer
                        .reward_qty
                        .checked_mul(u64::from(num))
                        .ok_or_else(|| PlayerError::InvalidParameter("invalid_buy_num".into()))?;
                    p.consume_currency(CurrencyType::Gold, total_gold, now_ts)?;
                    let (d, hids) = grant_triplets(
                        p,
                        &[(offer.reward_type, offer.reward_tid, total_qty)],
                        now_ts,
                    )?;
                    dc.insert(k, PlayerJson::from(bought + num));
                    set_sub_obj(p, "festival_discount", dc);
                    p.event_state
                        .insert("festival_discount_day".into(), PlayerJson::from(today));
                    Ok((d, hids, ()))
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "discount.buyAll" | "mergeDiscount.buyAll" => {
            let mut req_pairs: Vec<(u32, u32)> = Vec::new();
            if let Some(Value::Array { dense, assoc }) = arg_val(req, 0) {
                let iter_entries = dense.iter().chain(assoc.iter().map(|(_, v)| v));
                for entry in iter_entries {
                    if let Value::Array {
                        dense: ed,
                        assoc: ea,
                    } = entry
                    {
                        let id_v = ed.first().or_else(|| {
                            ea.iter()
                                .find(|(k, _)| k == "1" || k == "id")
                                .map(|(_, v)| v)
                        });
                        let qty_v = ed.get(1).or_else(|| {
                            ea.iter()
                                .find(|(k, _)| k == "2" || k == "num" || k == "qty")
                                .map(|(_, v)| v)
                        });
                        if let Some(id) = id_v
                            .and_then(val_as_i64_loose)
                            .filter(|&v| v > 0)
                            .and_then(|v| u32::try_from(v).ok())
                        {
                            let qty = qty_v
                                .and_then(val_as_i64_loose)
                                .filter(|&v| v > 0)
                                .and_then(|v| u32::try_from(v).ok())
                                .unwrap_or(u32::MAX);
                            req_pairs.push((id, qty));
                        }
                    }
                }
            }
            mutate_grant(
                ctx,
                |p| {
                    let today = gserver_player::utc7_day_index(now_ts);
                    let saved_day = p
                        .event_state
                        .get("festival_discount_day")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(u64::MAX);
                    let mut dc = if saved_day == today {
                        get_sub_obj(p, "festival_discount")
                    } else {
                        BTreeMap::new()
                    };
                    let mut rem_gold = p.currency(CurrencyType::Gold);
                    let mut total_gold = 0u64;
                    let mut bought_map: BTreeMap<u32, u32> = BTreeMap::new();
                    let mut reward_merged: BTreeMap<(u32, u32), u64> = BTreeMap::new();
                    let mut reward_order: Vec<(u32, u32)> = Vec::new();

                    for (id, req_qty) in req_pairs {
                        let Some(offer) =
                            gserver_gameplay::festival_conf::lookup_discount_offer(id)
                        else {
                            continue;
                        };
                        let k = id.to_string();
                        let prev = obj_u64(&dc, &k, 0) as u32;
                        let rem = offer.buy_limit.saturating_sub(prev);
                        if rem == 0 {
                            continue;
                        }
                        let want = req_qty.min(rem);
                        let afford = rem_gold
                            .checked_div(offer.unit_gold)
                            .map_or(want, |max_buy| max_buy.min(u64::from(want)) as u32);
                        if afford == 0 {
                            continue;
                        }
                        let Some(cost) = offer.unit_gold.checked_mul(u64::from(afford)) else {
                            continue;
                        };
                        let Some(add_qty) = offer.reward_qty.checked_mul(u64::from(afford)) else {
                            continue;
                        };
                        rem_gold = rem_gold.saturating_sub(cost);
                        total_gold = total_gold.saturating_add(cost);
                        dc.insert(k, PlayerJson::from(prev.saturating_add(afford)));
                        *bought_map.entry(id).or_insert(0) += afford;
                        let rkey = (offer.reward_type, offer.reward_tid);
                        if !reward_merged.contains_key(&rkey) {
                            reward_order.push(rkey);
                        }
                        *reward_merged.entry(rkey).or_insert(0) += add_qty;
                    }

                    let merged_triplets: Vec<Triplet> = reward_order
                        .into_iter()
                        .filter_map(|(rt, tid)| {
                            let qty = reward_merged.get(&(rt, tid)).copied().unwrap_or(0);
                            (qty > 0).then_some((rt, tid, qty))
                        })
                        .collect();

                    if total_gold > 0 {
                        p.consume_currency(CurrencyType::Gold, total_gold, now_ts)?;
                    }
                    let (d, hids) = if merged_triplets.is_empty() {
                        (BagDelta::new(), Vec::new())
                    } else {
                        grant_triplets(p, &merged_triplets, now_ts)?
                    };
                    if !bought_map.is_empty() {
                        set_sub_obj(p, "festival_discount", dc);
                        p.event_state
                            .insert("festival_discount_day".into(), PlayerJson::from(today));
                    }
                    Ok((d, hids, (bought_map, total_gold, merged_triplets)))
                },
                |_, (bought_map, total_gold, merged_triplets)| {
                    let bought_entries: Vec<(String, Value)> = bought_map
                        .into_iter()
                        .map(|(id, qty)| (id.to_string(), Value::Int(qty as i32)))
                        .collect();
                    vmap!(
                        "ret" => "ok",
                        "bought" => Value::map(bought_entries),
                        "total_gold" => u64_to_amf3(total_gold),
                        "rewards" => triplets_to_amf3(&merged_triplets),
                    )
                },
            )
        }

        "consume.recieveReward" => {
            let req_consume =
                match parse_optional_positive_u64(arg_val(req, 0), "invalid_consume_tier") {
                    Ok(opt) => opt.unwrap_or(200),
                    Err(code) => return rpc_err(code),
                };
            ctx.mutate_sync_ok(|p| {
                let spent = p
                    .event_state
                    .get("consume_gold_total")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);
                if spent < req_consume {
                    return Err(PlayerError::InvalidParameter("consume_not_enough".into()));
                }
                let mut got = get_sub_obj(p, "consume_got");
                let k = req_consume.to_string();
                if obj_bool(&got, &k, false) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                got.insert(k, PlayerJson::Bool(true));
                set_sub_obj(p, "consume_got", got);
                let fallback: &[Triplet] = match req_consume {
                    0..=200 => &[(4, 22_102, 2), (1, 0, 100_000)],
                    201..=500 => &[(4, 16_012, 2), (1, 0, 200_000)],
                    501..=1_000 => &[(4, 17_004, 5), (4, 22_202, 3)],
                    1_001..=3_000 => &[(4, 28_002, 2), (4, 10_204, 30)],
                    _ => &[(4, 27_501, 1), (4, 15_005, 500)],
                };
                let csv_rw =
                    gserver_gameplay::festival_rewards::lookup_consume_rewards(req_consume);
                let rw = csv_rw.as_deref().unwrap_or(fallback);
                Ok(grant_triplets(p, rw, now_ts)?.0)
            })
        }

        "recharge.recieveReward"
        | "activityRecharge2.recieveReward"
        | "mergeRecharge.recieveReward" => {
            let req_rmb =
                match parse_optional_positive_u64(arg_val(req, 0), "invalid_recharge_tier") {
                    Ok(opt) => opt.unwrap_or(6),
                    Err(code) => return rpc_err(code),
                };
            let select_idx = arg_val(req, 1)
                .and_then(val_as_i64_loose)
                .filter(|&v| v >= 0)
                .map(|v| v as usize);
            ctx.mutate_sync_ok(|p| {
                let rmb = p
                    .event_state
                    .get("act_recharge_rmb")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(p.gold_recharge_accum_all / 10);
                if rmb < req_rmb {
                    return Err(PlayerError::InvalidParameter("recharge_not_enough".into()));
                }
                let mut got = get_sub_obj(p, "recharge_got");
                let k = req_rmb.to_string();
                if obj_bool(&got, &k, false) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                got.insert(k, PlayerJson::Bool(true));
                set_sub_obj(p, "recharge_got", got);
                let fallback: &[Triplet] = match req_rmb {
                    0..=6 => &[(2, 0, 100), (4, 22_102, 2)],
                    7..=30 => &[(2, 0, 300), (4, 16_012, 3)],
                    31..=98 => &[(2, 0, 888), (4, 28_002, 2)],
                    99..=328 => &[(2, 0, 1_888), (4, 27_501, 1)],
                    _ => &[(2, 0, 3_888), (4, 28_006, 1)],
                };
                let csv_rw = gserver_gameplay::festival_rewards::lookup_accum_recharge_rewards(
                    req_rmb, select_idx,
                );
                let rw = csv_rw.as_deref().unwrap_or(fallback);
                Ok(grant_triplets(p, rw, now_ts)?.0)
            })
        }

        "activityRechargeReward.recieveReward"
        | "activityRechargeReward2.recieveReward"
        | "activityRechargeRewardNew.recieveReward" => {
            let raw_arg =
                match parse_optional_positive_u64(arg_val(req, 0), "invalid_recharge_tier") {
                    Ok(opt) => opt.unwrap_or(6),
                    Err(code) => return rpc_err(code),
                };
            let req_rmb = match raw_arg {
                1 => 6,
                2 => 30,
                3 => 98,
                4 => 198,
                5 => 328,
                other => other,
            };
            let select_idx = arg_val(req, 1)
                .and_then(val_as_i64_loose)
                .filter(|&v| v >= 0)
                .map(|v| v as usize);
            ctx.mutate_sync_ok(|p| {
                let lim = gserver_gameplay::festival_rewards::lookup_single_recharge_limit(req_rmb);
                let mut single = get_sub_obj(p, "act_single_recharge");
                let k = req_rmb.to_string();
                let mut sub = obj_nested(&single, &k);
                let max_num = obj_u64(&sub, "max_num", 0).min(lim);
                let now_num = obj_u64(&sub, "now_num", 0).min(lim);
                if now_num >= max_num {
                    return Err(PlayerError::InvalidParameter(
                        "single_recharge_not_available".into(),
                    ));
                }
                sub.insert("max_num".into(), PlayerJson::from(max_num));
                sub.insert("now_num".into(), PlayerJson::from(now_num + 1));
                single.insert(k, PlayerJson::Object(sub));
                set_sub_obj(p, "act_single_recharge", single);
                let fallback: &[Triplet] = match req_rmb {
                    0..=6 => &[(2, 0, 100), (4, 16_012, 2)],
                    7..=30 => &[(2, 0, 300), (4, 22_102, 5)],
                    _ => &[(2, 0, 888), (4, 28_002, 2)],
                };
                let csv_rw = gserver_gameplay::festival_rewards::lookup_single_recharge_rewards(
                    req_rmb, p.level, now_ts, select_idx,
                );
                let rw = csv_rw.as_deref().unwrap_or(fallback);
                Ok(grant_triplets(p, rw, now_ts)?.0)
            })
        }

        // ====================================================================
        // `activityActiveTaskShop.*`, `activity8Years.*`, `activityBattlePass.*`, `crossGuildWar.*`
        // ====================================================================
        "activityActiveTaskShop.receiveTaskReward" => {
            let p_type = match parse_optional_positive_u32(arg_val(req, 0), "invalid_task_type") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=2).contains(&p_type) {
                return rpc_err("invalid_task_type");
            }
            let p_id = match parse_optional_positive_u32(arg_val(req, 1), "invalid_task_id") {
                Ok(opt) => opt.unwrap_or(101),
                Err(code) => return rpc_err(code),
            };
            let ticket_qty: u64 = match p_id {
                101 | 102 => 1,
                105 | 203 | 204 => 3,
                201 | 202 => 2,
                205 => 5,
                206 => 8,
                _ => 12,
            };
            ctx.mutate_sync_ok(|p| {
                let mut ats = get_sub_obj(p, "active_task_shop");
                let list_key = if p_type == 1 {
                    "daily_task_list"
                } else {
                    "active_task_list"
                };
                let mut tl = obj_nested(&ats, list_key);
                let k = p_id.to_string();
                if obj_bool(&tl, &k, false) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                tl.insert(k, PlayerJson::Bool(true));
                ats.insert(list_key.into(), PlayerJson::Object(tl));
                set_sub_obj(p, "active_task_shop", ats);
                Ok(grant_triplets(p, &[(4, 19_903, ticket_qty)], now_ts)?.0)
            })
        }

        "activityActiveTaskShop.exchange" => {
            let ware_id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_ware_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            let num = match parse_optional_positive_u32(arg_val(req, 1), "invalid_buy_num") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if num > 50 {
                return rpc_err("ware_limit_exceeded");
            }
            let Some(&(_, out_tid, out_qty, ticket_cost, limit)) =
                lookup_active_task_shop_ware(ware_id)
            else {
                return rpc_err("invalid_ware_id");
            };
            ctx.mutate_sync_ok(|p| {
                let mut ats = get_sub_obj(p, "active_task_shop");
                let rk = obj_u64(&ats, "cur_round", 1).max(1).to_string();
                let mut ex = obj_nested(&ats, "exchange_shop");
                let mut r_obj = obj_nested(&ex, &rk);
                let mut goods = obj_nested(&r_obj, "goods_list");
                let wk = ware_id.to_string();
                let used = obj_u64(&goods, &wk, 0) as u32;
                if used + num > limit {
                    return Err(PlayerError::InvalidParameter("ware_limit_exceeded".into()));
                }
                let total_cost = ticket_cost * num;
                let (_, mut delta) = p.remove_item_by_template_with_delta(19_903, total_cost)?;
                delta.merge(
                    grant_triplets(
                        p,
                        &[(4, out_tid, u64::from(out_qty) * u64::from(num))],
                        now_ts,
                    )?
                    .0,
                );
                goods.insert(wk, PlayerJson::from(used + num));
                r_obj.insert(
                    "use_coin".into(),
                    PlayerJson::from(obj_u64(&r_obj, "use_coin", 0) + u64::from(total_cost)),
                );
                r_obj.insert("goods_list".into(), PlayerJson::Object(goods));
                ex.insert(rk, PlayerJson::Object(r_obj));
                ats.insert("exchange_shop".into(), PlayerJson::Object(ex));
                set_sub_obj(p, "active_task_shop", ats);
                Ok(delta)
            })
        }

        "activityActiveTaskShop.buy" => {
            let gift_id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_gift_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            let Some(&(_, gold_opt, _, limit, rw)) = lookup_active_task_shop_gift(gift_id) else {
                return rpc_err("invalid_gift_id");
            };
            ctx.mutate_sync_ok(|p| {
                let mut ats = get_sub_obj(p, "active_task_shop");
                let mut act_shop = obj_nested(&ats, "active_shop");
                let k = gift_id.to_string();
                let bought = obj_u64(&act_shop, &k, 0) as u32;
                if bought >= limit {
                    return Err(PlayerError::InvalidParameter("gift_limit_exceeded".into()));
                }
                p.consume_currency(CurrencyType::Gold, gold_opt.unwrap_or(1_888), now_ts)?;
                let (d, _) = grant_triplets(p, rw, now_ts)?;
                act_shop.insert(k, PlayerJson::from(bought + 1));
                ats.insert("active_shop".into(), PlayerJson::Object(act_shop));
                set_sub_obj(p, "active_task_shop", ats);
                Ok(d)
            })
        }

        "activityActiveTaskShop.nextRound" => ctx.mutate_quiet(|p| {
            let mut ats = get_sub_obj(p, "active_task_shop");
            ats.insert(
                "cur_round".into(),
                PlayerJson::from((obj_u64(&ats, "cur_round", 1) + 1).min(2)),
            );
            set_sub_obj(p, "active_task_shop", ats);
            Ok(Value::String("ok".into()))
        }),
        _ => None,
    }
}
