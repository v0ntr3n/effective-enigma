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
        "opencarnival.receiveDailyReward"
        | "opencarnival.receiveActiveReward"
        | "opencarnival.receiveRechargeReward"
        | "opencarnival.receiveDiscountReward"
        | "opencarnivaltwo.buyDiscount"
        | "opencarnivaltwo.receiveDailyReward"
        | "opencarnivaltwo.receiveActiveReward"
        | "opencarnivaltwo.receiveRechargeReward"
        | "opencarnivaltwo.receiveDiscountReward"
        | "opencarnivalthree.buyDiscount"
        | "opencarnivalthree.receiveDailyReward"
        | "opencarnivalthree.receiveActiveReward"
        | "opencarnivalthree.receiveRechargeReward"
        | "opencarnivalthree.receiveDiscountReward" => {
            let (key, week): (&str, u8) = if m.starts_with("opencarnivaltwo.") {
                ("open_carnival_2", 2)
            } else if m.starts_with("opencarnivalthree.") {
                ("open_carnival_3", 3)
            } else {
                ("open_carnival_1", 1)
            };
            let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let arg1 = req.args.get(1).and_then(Value::as_i64).unwrap_or(0).max(0) as u32;
            let arg2 = req.args.get(2).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, key);
                let dk = rid.to_string();
                let delta = if m.ends_with(".receiveDailyReward") {
                    let mut dc = obj_nested(&st, "daily_claimed");
                    if obj_u64(&dc, &dk, 0) > 0 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    dc.insert(dk, PlayerJson::from(1u32));
                    st.insert("daily_claimed".into(), PlayerJson::Object(dc));
                    let awards: Vec<(u32, u32, u64)> =
                        gserver_data::open_carnival::open_carnival_day(week, rid)
                            .map(|d| {
                                d.daily_award
                                    .iter()
                                    .map(|&(k, tid, n)| (u32::from(k), tid, u64::from(n)))
                                    .collect()
                            })
                            .filter(|v: &Vec<_>| !v.is_empty())
                            .unwrap_or_else(|| vec![(2, 0, 200), (1, 0, 100_000), (4, 16_012, 2)]);
                    grant_triplets(p, &awards, now_ts)?.0
                } else if m.ends_with(".receiveActiveReward") {
                    let achieve_id = if week == 1 && arg1 == 0 {
                        rid
                    } else {
                        arg1.max(1)
                    };
                    let aid_k = achieve_id.to_string();
                    let mut ac = obj_nested(&st, "active_claimed");
                    if obj_u64(&ac, &aid_k, 0) > 0 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    ac.insert(aid_k, PlayerJson::from(1u32));
                    st.insert("active_claimed".into(), PlayerJson::Object(ac));
                    grant_triplets(p, &[(2, 0, 200), (1, 0, 100_000), (4, 16_012, 2)], now_ts)?.0
                } else if m.ends_with(".receiveDiscountReward") {
                    let mut dsc = obj_nested(&st, "discount_claimed");
                    if obj_u64(&dsc, &dk, 0) > 0 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    let day_spec = gserver_data::open_carnival::open_carnival_day(week, rid);
                    let cost_gold = day_spec.map_or(0, |d| d.half_price_gold);
                    if cost_gold > 0 {
                        p.consume_currency(CurrencyType::Gold, cost_gold, now_ts)?;
                    }
                    dsc.insert(dk, PlayerJson::from(1u32));
                    st.insert("discount_claimed".into(), PlayerJson::Object(dsc));
                    let goods: Vec<(u32, u32, u64)> = day_spec
                        .map(|d| {
                            d.goods
                                .iter()
                                .map(|&(k, tid, n)| (u32::from(k), tid, u64::from(n)))
                                .collect()
                        })
                        .filter(|v: &Vec<_>| !v.is_empty())
                        .unwrap_or_else(|| vec![(4, 16_012, 2)]);
                    grant_triplets(p, &goods, now_ts)?.0
                } else if m.ends_with(".buyDiscount") {
                    let dis_id = arg1;
                    let buy_count = arg2;
                    let spec = gserver_data::open_carnival::open_carnival_discount(dis_id)
                        .ok_or_else(|| {
                            PlayerError::InvalidParameter("invalid_discount_id".into())
                        })?;
                    let mut all_bought = obj_nested(&st, "active_two_bought");
                    let mut day_bought = obj_nested(&all_bought, &dk);
                    let dis_k = dis_id.to_string();
                    let cur_bought = obj_u64(&day_bought, &dis_k, 0) as u32;
                    if cur_bought.saturating_add(buy_count) > spec.buy_limit {
                        return Err(PlayerError::InvalidParameter("buy_limit_reached".into()));
                    }
                    let total_gold = spec.gold_price.saturating_mul(u64::from(buy_count));
                    if total_gold > 0 {
                        p.consume_currency(CurrencyType::Gold, total_gold, now_ts)?;
                    }
                    day_bought.insert(
                        dis_k,
                        PlayerJson::from(cur_bought.saturating_add(buy_count)),
                    );
                    all_bought.insert(dk, PlayerJson::Object(day_bought));
                    st.insert("active_two_bought".into(), PlayerJson::Object(all_bought));
                    let (k, tid, cnt) = spec.item;
                    grant_triplets(
                        p,
                        &[(
                            u32::from(k),
                            tid,
                            u64::from(cnt).saturating_mul(u64::from(buy_count)),
                        )],
                        now_ts,
                    )?
                    .0
                } else {
                    let mut rc = obj_nested(&st, "recharge_claimed");
                    let tier = arg1.max(1);
                    let mut arr = rc
                        .get(&dk)
                        .and_then(PlayerJson::as_array)
                        .map(<[PlayerJson]>::to_vec)
                        .unwrap_or_default();
                    if arr.iter().any(|v| v.as_u64() == Some(u64::from(tier))) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    arr.push(PlayerJson::from(tier));
                    rc.insert(dk, PlayerJson::Array(arr));
                    st.insert("recharge_claimed".into(), PlayerJson::Object(rc));
                    grant_triplets(p, &[(2, 0, 200), (1, 0, 100_000), (4, 16_012, 2)], now_ts)?.0
                };
                set_sub_obj(p, key, st);
                Ok(delta)
            })
        }
        _ => None,
    }
}
