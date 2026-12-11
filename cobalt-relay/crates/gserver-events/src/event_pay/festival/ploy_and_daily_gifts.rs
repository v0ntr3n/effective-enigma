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
        "activity.getActivityConf" => rpc_ok(dto_to_amf3(
            &ctx.gameplay.events_db.build_activity_conf_dto(now_ts),
            false,
        )),

        "ployGift.getInfo" | "tmPloyGift.getInfo" => {
            let has_tm = ctx
                .store
                .get_main_player(uid)
                .is_some_and(|mp| mp.tm_profile.is_some());
            if prev_tm_scope && !has_tm {
                return rpc_err("tm_user_not_created");
            }
            if has_tm {
                ctx.store.set_tm_scope(true);
                let out = ctx.read_profile(|p| {
                    let saved = p
                        .va_config
                        .get("tm_ploy_gift_buy_info")
                        .and_then(PlayerJson::as_object);
                    let buy_info: Vec<(String, Value)> = (1u32..=31)
                        .map(|id| {
                            let k = id.to_string();
                            let cnt = saved
                                .and_then(|m| m.get(&k))
                                .and_then(PlayerJson::as_i64)
                                .unwrap_or(0) as i32;
                            (k, Value::Int(cnt))
                        })
                        .collect();
                    vmap!("buy_info" => Value::map(buy_info))
                });
                ctx.store.set_tm_scope(prev_tm_scope);
                out
            } else {
                let buy_info: Vec<(String, Value)> = (1u32..=31)
                    .map(|id| (id.to_string(), Value::Int(0)))
                    .collect();
                rpc_ok(vmap!("buy_info" => Value::map(buy_info)))
            }
        }

        "activityWeekGift.getInfo" => {
            let Some(p) = ctx.store.get_player(uid) else {
                return rpc_err("player_missing");
            };
            if is_week_gift_state_ready(p, now_ts) {
                let lv = p.level.max(1);
                return rpc_ok(build_week_gift_info_value(
                    sub_obj_ref(p, "act_week_gift"),
                    lv,
                ));
            }
            ctx.mutate_quiet(|p| {
                let lv = p.level.max(1);
                let wg = ensure_week_gift_state(p, now_ts);
                Ok(build_week_gift_info_value(&wg, lv))
            })
        }

        // ====================================================================
        // `dailyDiscount.*`, `activityDailyRecharge2.*`, `activityWeekGift.*`, `activityQuarter.*`
        // ====================================================================
        "dailyDiscount.receive" => {
            let id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_daily_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            let Some(row) = lookup_act_daily_row(id).filter(|r| (1..=4).contains(&r.id)) else {
                return rpc_err("invalid_daily_id");
            };
            mutate_grant(
                ctx,
                |p| {
                    let mut st = NormalizedDailyState::load(p, now_ts);
                    if st.is_bought(id) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    if id != 1 && !st.is_prebuy_active() {
                        return Err(PlayerError::InvalidParameter("prebuy_not_active".into()));
                    }
                    let combined: Vec<Triplet> =
                        row.reward1.iter().chain(row.reward2).copied().collect();
                    let (d, hs) = grant_triplets(p, &combined, now_ts)?;
                    st.mark_bought(id);
                    st.maybe_bump_day_rec_num(false);
                    st.save(p);
                    Ok((d, hs, ()))
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "dailyDiscount.receiveAllReward" => mutate_grant(
            ctx,
            |p| {
                let mut st = NormalizedDailyState::load(p, now_ts);
                let max_id = if st.is_prebuy_active() { 4u32 } else { 1u32 };
                let mut combined = Vec::new();
                for id in 1..=max_id {
                    if !st.is_bought(id) {
                        if let Some(row) = lookup_act_daily_row(id) {
                            combined.extend_from_slice(row.reward1);
                            combined.extend_from_slice(row.reward2);
                            st.mark_bought(id);
                        }
                    }
                }
                if combined.is_empty() {
                    return Err(PlayerError::InvalidParameter("nothing_to_claim".into()));
                }
                let (d, hs) = grant_triplets(p, &combined, now_ts)?;
                st.maybe_bump_day_rec_num(true);
                st.save(p);
                Ok((d, hs, ()))
            },
            |_, ()| Value::String("ok".into()),
        ),

        "dailyDiscount.redeem" => {
            let Ok(Some(shop_id)) = parse_optional_positive_u32(arg_val(req, 0), "invalid_shop_id")
            else {
                return rpc_err("invalid_shop_id");
            };
            let num = match parse_optional_positive_u32(arg_val(req, 1), "invalid_buy_num") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if num > 99 {
                return rpc_err("invalid_buy_num");
            }
            let Some(&(_, out_tid, out_unit_qty, ticket_cost, degree_limit)) =
                lookup_act_daily_shop_row(shop_id)
            else {
                return rpc_err("invalid_shop_id");
            };
            ctx.mutate_sync_ok(|p| {
                let mut st = NormalizedDailyState::load(p, now_ts);
                let k = shop_id.to_string();
                let used = st.redeem.get(&k).and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                let next_used = used
                    .checked_add(num)
                    .filter(|&n| n <= degree_limit)
                    .ok_or_else(|| PlayerError::InvalidParameter("redeem_limit_exceeded".into()))?;
                let total_tickets = ticket_cost
                    .checked_mul(num)
                    .ok_or_else(|| PlayerError::InvalidParameter("invalid_buy_num".into()))?;
                let (_, mut delta) = p.remove_item_by_template_with_delta(14_374, total_tickets)?;
                delta.merge(
                    grant_triplets(
                        p,
                        &[(4, out_tid, u64::from(out_unit_qty) * u64::from(num))],
                        now_ts,
                    )?
                    .0,
                );
                st.redeem.insert(k, PlayerJson::from(next_used));
                st.save(p);
                Ok(delta)
            })
        }

        "dailyDiscount.recRechargeReward" => {
            let mid = match parse_optional_nonneg_u32(arg_val(req, 0), "invalid_point_id") {
                Ok(opt) => opt.unwrap_or(0),
                Err(code) => return rpc_err(code),
            };
            let Some(&(_, req_pt, reward_tid)) = lookup_act_daily_point_row(mid) else {
                return rpc_err("invalid_point_id");
            };
            ctx.mutate_sync_ok(|p| {
                let mut st = NormalizedDailyState::load(p, now_ts);
                let k = mid.to_string();
                if obj_u64(&st.point_claimed, &k, 0) == 3 {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                if st.recharge_sum < req_pt {
                    return Err(PlayerError::InvalidParameter(
                        "recharge_points_not_enough".into(),
                    ));
                }
                let (delta, _) = grant_triplets(p, &[(4, reward_tid, 1)], now_ts)?;
                st.point_claimed.insert(k, PlayerJson::from(3u32));
                st.save(p);
                Ok(delta)
            })
        }

        "dailyDiscount.useVoucher" => {
            let id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_daily_id") {
                Ok(opt) => opt.unwrap_or(2),
                Err(code) => return rpc_err(code),
            };
            if !(2..=12).contains(&id) {
                return rpc_err("invalid_daily_id");
            }
            let vip_exp = lookup_act_daily_row(id).map_or(60, |r| r.goldprice.max(10));
            mutate_voucher(ctx, &[19_901, 19_902, 14_375], vip_exp, |p| {
                let (d, hs, push, _) = fulfill_act_daily_purchase(p, id, vip_exp, is_tm, now_ts)?;
                Ok((d, hs, push))
            })
        }

        "activityDailyRecharge2.useVoucher" => {
            let id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_daily_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            let Some(row) = lookup_daily_recharge2_row(id) else {
                return rpc_err("invalid_daily_id");
            };
            let day_bucket = gserver_player::utc7_day_index(now_ts);
            if let Some(p) = ctx.store.get_player(uid) {
                let m2 = sub_obj_ref(p, "daily_recharge2");
                if obj_u64(m2, "day_bucket", u64::MAX) == day_bucket
                    && (obj_u64(nested_ref(m2, "buy_info"), &row.id.to_string(), 0) as u32)
                        >= row.limit
                {
                    return rpc_err("invalid_parameter:daily_limit_reached");
                }
            }
            mutate_voucher(ctx, &[19_901, 19_902], row.goldprice, |p| {
                fulfill_daily_recharge2_charge(p, row, row.goldprice, is_tm, now_ts, true)
            })
        }

        "activityWeekGift.buyGift" | "activityWeekGift.receiveReward" => {
            let id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_week_gift_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            let Some(row) = lookup_week_gift_row(id) else {
                return rpc_err("invalid_week_gift_id");
            };
            let is_buy_call = m == "activityWeekGift.buyGift";
            ctx.mutate_sync_ok(|p| {
                let mut wg = ensure_week_gift_state(p, now_ts);
                let tab_key = if row.tabs == 1 {
                    "day_gift"
                } else {
                    "week_gift"
                };
                let mut tab_map = obj_nested(&wg, tab_key);
                let k = row.id.to_string();
                let mut cell = obj_nested(&tab_map, &k);
                let rec = obj_u64(&cell, "received_num", 0) as u32;
                let mut tot = obj_u64(&cell, "total", 0) as u32;
                let delta = if row.kind == 1 {
                    if rec >= row.buy_times {
                        return Err(PlayerError::InvalidParameter("already_bought".into()));
                    }
                    if row.gold_cost > 0 {
                        p.consume_currency(CurrencyType::Gold, row.gold_cost, now_ts)?;
                    }
                    let (d, _) = grant_triplets(p, row.reward, now_ts)?;
                    cell.insert("received_num".into(), PlayerJson::from(rec + 1));
                    cell.insert("total".into(), PlayerJson::from(tot.max(rec + 1)));
                    d
                } else {
                    if is_buy_call {
                        return Err(PlayerError::InvalidParameter("recharge_required".into()));
                    }
                    if tot == 0 && (p.gold_recharge_accum_all / 10) >= row.recharge_rmb {
                        tot = 1;
                    }
                    if rec >= tot || rec >= row.buy_times {
                        return Err(PlayerError::InvalidParameter(
                            "not_unlocked_or_claimed".into(),
                        ));
                    }
                    let (d, _) = grant_triplets(p, row.reward, now_ts)?;
                    cell.insert("received_num".into(), PlayerJson::from(rec + 1));
                    cell.insert("total".into(), PlayerJson::from(tot));
                    d
                };
                tab_map.insert(k, PlayerJson::Object(cell));
                wg.insert(tab_key.into(), PlayerJson::Object(tab_map));
                set_sub_obj(p, "act_week_gift", wg);
                Ok(delta)
            })
        }

        "activityQuarter.recReward" => {
            let idx_u32 =
                match parse_optional_positive_u32(arg_val(req, 0), "invalid_quarter_index") {
                    Ok(opt) => opt.unwrap_or(1),
                    Err(code) => return rpc_err(code),
                };
            if !(1..=4).contains(&idx_u32) {
                return rpc_err("invalid_quarter_index");
            }
            ctx.mutate_sync(
                |p| {
                    let day_bucket = gserver_player::utc7_day_index(now_ts);
                    let mut q = get_sub_obj(p, "act_quarter");
                    let is_active = obj_u64(&q, "end_time", 0) > now_ts;
                    let (weekly_active, monthly_active) = (
                        is_card_pass_recharged(p, "act_weekly"),
                        is_card_pass_recharged(p, "act_monthly"),
                    );
                    let unlocked = match idx_u32 {
                        1 => is_active,
                        2 => is_active && weekly_active && monthly_active,
                        3 => is_active && monthly_active,
                        _ => is_active && weekly_active,
                    };
                    if !unlocked {
                        return Err(PlayerError::InvalidParameter("quarter_slot_locked".into()));
                    }
                    let mut rec_map = if obj_u64(&q, "rec_day_bucket", u64::MAX) == day_bucket {
                        obj_nested(&q, "reward_rec")
                    } else {
                        BTreeMap::new()
                    };
                    let k = idx_u32.to_string();
                    if obj_bool(&rec_map, &k, false) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    let (delta, _) =
                        grant_triplets(p, QUARTER_REWARDS[(idx_u32 - 1) as usize], now_ts)?;
                    rec_map.insert(k, PlayerJson::Bool(true));
                    q.insert("rec_day_bucket".into(), PlayerJson::from(day_bucket));
                    q.insert("reward_rec".into(), PlayerJson::Object(rec_map));
                    set_sub_obj(p, "act_quarter", q);
                    Ok((delta, build_quarter_info_value(p, now_ts)))
                },
                |_, info| info,
            )
        }

        "activityQuarter.useVoucher" => {
            let cb = if is_tm {
                "tmActivityQuarter.update"
            } else {
                "activityQuarter.update"
            };
            mutate_voucher(ctx, &[19_901, 19_902], 5_800, |p| {
                activate_quarter_pass(p, now_ts);
                let info = build_quarter_info_value(p, now_ts);
                let push = S2cEnvelope::push(
                    cb,
                    vmap!("vipExp" => 5_800, "voucher" => false, "info" => info),
                )
                .with_time(now_i64);
                Ok((BagDelta::new(), Vec::new(), push))
            })
        }

        // ====================================================================
        // `firstGift.*`, `sign.*`, `superSign.*`, `monthCard.*`
        // ====================================================================
        "firstGift.receiveReward" => {
            let tier = match parse_optional_positive_u32(arg_val(req, 0), "invalid_first_gift_tier")
            {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            let Some(&(_, req_nb, rw)) = lookup_first_gift_tier(tier) else {
                return rpc_err("invalid_first_gift_tier");
            };
            mutate_grant(
                ctx,
                |p| {
                    if p.gold_recharge_accum_all < req_nb {
                        return Err(PlayerError::InvalidParameter("recharge_not_enough".into()));
                    }
                    let mut fr = p
                        .va_recharge
                        .get("first_recharge")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let k = tier.to_string();
                    if obj_u64(&fr, &k, 0) > 0 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    let (d, hs) = grant_triplets(p, rw, now_ts)?;
                    fr.insert(k, PlayerJson::from(now_ts));
                    p.va_recharge
                        .insert("first_recharge".into(), PlayerJson::Object(fr));
                    Ok((d, hs, ()))
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "sign.signToday" | "sign.gainNormalSignReward" => ctx.mutate_sync(
            |p| {
                let day_bucket = gserver_player::utc7_day_index(now_ts);
                let mut sign = get_sub_obj(p, "sign");
                let last_ts = obj_u64(&sign, "last_sign_time", 0);
                if last_ts > 0 && gserver_player::utc7_day_index(last_ts) == day_bucket {
                    return Err(PlayerError::InvalidParameter("already_signed_today".into()));
                }
                let day_num = obj_u64(&sign, "sign_num", 0) + 1;
                sign.insert("sign_num".into(), PlayerJson::from(day_num));
                sign.insert("last_sign_time".into(), PlayerJson::from(now_ts));
                sign.insert("last_sign_vip_multi".into(), PlayerJson::from(0u32));
                set_sub_obj(p, "sign", sign);
                let (d, _) = grant_triplets(p, &[(2, 0, 100), (4, 22_102, 1)], now_ts)?;
                Ok((d, day_num))
            },
            |_, day_num| vmap!("ret" => "ok", "sign_num" => day_num, "vip_multi" => false),
        ),

        "sign.gainVipSignReward" => {
            let req_vip = match parse_optional_nonneg_u32(arg_val(req, 0), "invalid_vip_level") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_user(
                |p| {
                    if p.vip < req_vip {
                        return Err(PlayerError::InvalidParameter("vip_too_low".into()));
                    }
                    let day_bucket = gserver_player::utc7_day_index(now_ts);
                    let mut sign = get_sub_obj(p, "sign");
                    let vip_ts = obj_u64(&sign, "vip_sign_time", 0);
                    let same_vip_day =
                        vip_ts > 0 && gserver_player::utc7_day_index(vip_ts) == day_bucket;
                    if same_vip_day || (vip_ts == 0 && obj_u64(&sign, "last_sign_vip_multi", 0) > 0)
                    {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    sign.insert("last_sign_vip_multi".into(), PlayerJson::from(1u32));
                    sign.insert("vip_sign_time".into(), PlayerJson::from(now_ts));
                    set_sub_obj(p, "sign", sign);
                    p.grant_currency(CurrencyType::Gold, 100, now_ts);
                    Ok(())
                },
                |_, ()| vmap!("ret" => "ok"),
            )
        }

        "sign.gainAccSignReward" => {
            let req_days = match parse_optional_positive_u32(arg_val(req, 0), "invalid_sign_days") {
                Ok(opt) => u64::from(opt.unwrap_or(1)),
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync(
                |p| {
                    let mut sign = get_sub_obj(p, "sign");
                    if obj_u64(&sign, "sign_num", 0) < req_days {
                        return Err(PlayerError::InvalidParameter("sign_days_not_enough".into()));
                    }
                    let mut acc = sign
                        .get("acc_got")
                        .and_then(PlayerJson::as_array)
                        .map(<[PlayerJson]>::to_vec)
                        .unwrap_or_default();
                    if acc.iter().any(|v| v.as_u64() == Some(req_days)) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    acc.push(PlayerJson::from(req_days));
                    sign.insert("acc_got".into(), PlayerJson::Array(acc));
                    set_sub_obj(p, "sign", sign);
                    Ok((
                        grant_triplets(p, &[(2, 0, 150), (4, 16_012, 1)], now_ts)?.0,
                        (),
                    ))
                },
                |_, ()| vmap!("ret" => "ok"),
            )
        }
        _ => None,
    }
}
