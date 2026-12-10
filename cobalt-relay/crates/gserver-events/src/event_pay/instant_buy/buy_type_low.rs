use super::*;

#[allow(clippy::too_many_arguments)]
pub(super) fn apply_buy_type_low(
    p: &mut PlayerProfile,
    params: &InstantBuyParams,
    target_id: u32,
    gold_equiv: u64,
    effective_is_tm: bool,
    now_ts: u64,
    now_i64: i64,
    out: &mut InstantBuyOutcome,
) -> Result<bool, PlayerError> {
    let push_normal = |cb: &str, id: u32| {
        S2cEnvelope::push(
            cb,
            vmap!("id" => id as i32, "vipExp" => gold_equiv, "voucherNum" => 0),
        )
        .with_time(now_i64)
    };
    match params.buy_type {
        0 => {
            let rw = if !params.row_triplets.is_empty() {
                params.row_triplets.clone()
            } else {
                vec![(2, 0, gold_equiv), (4, 16_012, 3)]
            };
            out.apply_rw(p, &rw, now_ts)?;
            let mut st = get_sub_obj(p, "act_forward_purchase");
            if obj_u64(&st, "system_start_time", 0) == 0 {
                st.insert(
                    "system_start_time".into(),
                    PlayerJson::from(now_ts.saturating_sub(3_600)),
                );
            }
            let mut va_buy = obj_nested(&st, "va_buy");
            let tk = target_id.to_string();
            let pk = params.pay_id.max(1).to_string();
            let mut sub_map = obj_nested(&va_buy, &tk);
            sub_map.insert(pk.clone(), PlayerJson::from(obj_u64(&sub_map, &pk, 0) + 1));
            va_buy.insert(tk, PlayerJson::Object(sub_map));
            st.insert("va_buy".into(), PlayerJson::Object(va_buy.clone()));
            set_sub_obj(p, "act_forward_purchase", st);
            out.module_pushes.push(
                S2cEnvelope::push(
                    "activityForwardPurchase.updateForwardPurchase",
                    vmap!(
                        "vipExp" => gold_equiv,
                        "reward" => triplets_to_amf3(&rw),
                        "va_buy" => player_json_to_amf3(&PlayerJson::Object(va_buy)),
                        "voucher" => false,
                    ),
                )
                .with_time(now_i64),
            );
        }
        4 => {
            let (d, hids, push, trs) =
                fulfill_act_daily_purchase(p, target_id, gold_equiv, effective_is_tm, now_ts)?;
            out.delta.merge(d);
            out.summoned_hids.extend(hids);
            out.module_pushes.push(push);
            out.granted_triplets.extend(trs);
        }
        5 => {
            let single_tr: Triplet = params
                .row_triplets
                .first()
                .copied()
                .unwrap_or((2, 0, gold_equiv));
            out.apply_rw(p, &[single_tr], now_ts)?;
            let mut st = get_sub_obj(p, "act_double_gift");
            let mut vouchers = obj_nested(&st, "vouchers");
            vouchers.insert(target_id.to_string(), PlayerJson::from(1u32));
            let integral_num = obj_u64(&st, "integral_num", 0)
                .saturating_add(gold_equiv / 10)
                .max(1);
            let gold_num = obj_u64(&st, "gold_num", 0).saturating_add(gold_equiv);
            st.insert("vouchers".into(), PlayerJson::Object(vouchers));
            st.insert("integral_num".into(), PlayerJson::from(integral_num));
            st.insert("gold_num".into(), PlayerJson::from(gold_num));
            set_sub_obj(p, "act_double_gift", st);
            let single_rw_amf = Value::dense_array(vec![
                Value::Int(single_tr.0 as i32),
                Value::Int(single_tr.1 as i32),
                u64_to_amf3(single_tr.2),
            ]);
            out.module_pushes.push(
                S2cEnvelope::push(
                    "activityDoubleGift.pushNormalPay",
                    vmap!(
                        "exp" => gold_equiv,
                        "index" => (target_id.saturating_sub(1)) as i32,
                        "integral_num" => integral_num as i32,
                        "gold_num" => u64_to_amf3(gold_num),
                        "reward" => single_rw_amf,
                        "voucher" => false,
                    ),
                )
                .with_time(now_i64),
            );
        }
        7 => {
            let rw = if !params.row_triplets.is_empty() {
                params.row_triplets.clone()
            } else {
                vec![(2, 0, gold_equiv), (4, 16_012, 3)]
            };
            out.apply_rw(p, &rw, now_ts)?;
            let mut st = get_sub_obj(p, "act_active_celebration");
            st.insert("recharge".into(), PlayerJson::from(1u32));
            st.insert(
                "activePoint".into(),
                PlayerJson::from(obj_u64(&st, "activePoint", 100).max(100)),
            );
            set_sub_obj(p, "act_active_celebration", st);
            out.module_pushes.push(
                S2cEnvelope::push(
                    "activityActiveCelebration.update",
                    vmap!("vipExp" => gold_equiv, "voucher" => false),
                )
                .with_time(now_i64),
            );
        }
        11 => {
            let rw = if !params.row_triplets.is_empty() {
                params.row_triplets.clone()
            } else {
                vec![(4, 19_144, 5), (2, 0, gold_equiv)]
            };
            out.apply_rw(p, &rw, now_ts)?;
            out.soul_stone_pay = Some((target_id, gold_equiv));
            out.module_pushes.push(
                S2cEnvelope::push(
                    "activitySoulStoneRecruit.pushNormalPay",
                    vmap!(
                        "exp" => gold_equiv,
                        "index" => target_id as i32,
                        "rechargeNum" => p.gold_recharge_accum_all,
                        "reward" => triplets_to_amf3(&rw),
                        "voucherNum" => 0,
                    ),
                )
                .with_time(now_i64),
            );
        }
        12 => {
            let row = lookup_daily_recharge2_row(target_id).unwrap_or(&DAILY_RECHARGE2_ROWS[0]);
            let (d, hids, push) =
                fulfill_daily_recharge2_charge(p, row, gold_equiv, effective_is_tm, now_ts, false)?;
            out.delta.merge(d);
            out.summoned_hids.extend(hids);
            out.granted_triplets.extend_from_slice(row.reward);
            out.module_pushes.push(push);
        }
        13 => {
            let rw = if !params.row_triplets.is_empty() {
                params.row_triplets.clone()
            } else {
                vec![(2, 0, gold_equiv), (4, 16_012, 3)]
            };
            out.apply_rw(p, &rw, now_ts)?;
            let mut st = get_sub_obj(p, "act_daily_fund_draw");
            let mut buys = obj_nested(&st, "charge_buy_list");
            let k = target_id.to_string();
            buys.insert(k.clone(), PlayerJson::from(obj_u64(&buys, &k, 0) + 1));
            st.insert("charge_buy_list".into(), PlayerJson::Object(buys));
            set_sub_obj(p, "act_daily_fund_draw", st);
            out.module_pushes.push(push_normal(
                "activityDailyFundDraw.pushNormalPay",
                target_id,
            ));
        }
        8 => {
            activate_quarter_pass(p, now_ts);
            let info = build_quarter_info_value(p, now_ts);
            let cb = if effective_is_tm {
                "tmActivityQuarter.update"
            } else {
                "activityQuarter.update"
            };
            out.module_pushes.push(
                S2cEnvelope::push(
                    cb,
                    vmap!("vipExp" => gold_equiv, "voucher" => false, "info" => info),
                )
                .with_time(now_i64),
            );
        }
        1 | 2 | 15 => {
            let (state_k, cb, rw): (&str, &str, &[Triplet]) = match params.buy_type {
                1 => (
                    "act_weekly",
                    if effective_is_tm {
                        "tmActivityWeekly.update"
                    } else {
                        "activityWeekly.update"
                    },
                    &[(2, 0, 300), (4, 22_102, 5)],
                ),
                2 => (
                    "act_monthly",
                    if effective_is_tm {
                        "tmActivityMonthly.update"
                    } else {
                        "activityMonthly.update"
                    },
                    &[(2, 0, 600), (4, 16_012, 5)],
                ),
                _ => (
                    "act_beauty",
                    if effective_is_tm {
                        "tmActivityBeauty.update"
                    } else {
                        "activityBeauty.update"
                    },
                    &[(2, 0, 600), (4, 22_102, 5)],
                ),
            };
            let (d, hids, push) = activate_card_pass(p, state_k, cb, gold_equiv, rw, now_ts)?;
            out.delta.merge(d);
            out.summoned_hids.extend(hids);
            out.module_pushes.push(push);
            out.granted_triplets.extend_from_slice(rw);
        }
        10 | 27 => {
            let fallback = if effective_is_tm {
                &TM_RECHARGE_CURRENT_ROWS[0]
            } else {
                &RECHARGE_CURRENT_ROWS[0]
            };
            let &(prod_id, _, rw) =
                lookup_recharge_current_row(target_id, effective_is_tm).unwrap_or(fallback);
            let (d, hids, push) = fulfill_cross_guild_war_charge(
                p,
                prod_id,
                rw,
                gold_equiv,
                effective_is_tm,
                now_ts,
            )?;
            out.delta.merge(d);
            out.summoned_hids.extend(hids);
            out.granted_triplets.extend_from_slice(rw);
            out.module_pushes.push(push);
            if prod_id == 3 {
                let gcb = if effective_is_tm {
                    "re.tmCrossGuildWar.buyGuildGift"
                } else {
                    "re.crossGuildWar.buyGuildGift"
                };
                out.module_pushes.push(
                    S2cEnvelope::push(
                        gcb,
                        vmap!(
                            "product_id" => 3,
                            "gift_index" => 1,
                            "server_id" => p.server_id as i32,
                            "pid" => p.pid.clone(),
                            "uname" => p.uname.clone(),
                        ),
                    )
                    .with_time(now_i64),
                );
            }
        }
        14 => {
            let &(gid, _, _, _, rw) =
                lookup_active_task_shop_gift(target_id).unwrap_or(&ACTIVE_TASK_SHOP_GIFTS[1]);
            let (d, hids, push) =
                fulfill_active_task_shop_gift(p, gid, rw, gold_equiv, effective_is_tm, now_ts)?;
            out.delta.merge(d);
            out.summoned_hids.extend(hids);
            out.granted_triplets.extend_from_slice(rw);
            out.module_pushes.push(push);
        }
        16 => {
            let rw = if !params.row_triplets.is_empty() {
                params.row_triplets.clone()
            } else {
                vec![(89, 0, 50), (2, 0, gold_equiv)]
            };
            out.apply_rw(p, &rw, now_ts)?;
            let mut st = get_sub_obj(p, "act_hunshi_xilian");
            let mut gl = obj_nested(&st, "gift_list");
            let k = target_id.to_string();
            gl.insert(k.clone(), PlayerJson::from(obj_u64(&gl, &k, 0) + 1));
            st.insert("gift_list".into(), PlayerJson::Object(gl));
            set_sub_obj(p, "act_hunshi_xilian", st);
            out.module_pushes.push(
                S2cEnvelope::push(
                    "activityHunShiXiLianAct.pushNormalPay",
                    vmap!("id" => target_id as i32, "vipExp" => gold_equiv, "voucher" => 0),
                )
                .with_time(now_i64),
            );
        }
        17 => {
            let rw = if !params.row_triplets.is_empty() {
                params.row_triplets.clone()
            } else {
                vec![(2, 0, gold_equiv), (4, 16_012, 3)]
            };
            let (d, hids, push) =
                fulfill_cg_clan_battle_charge(p, target_id, &rw, gold_equiv, now_ts)?;
            out.delta.merge(d);
            out.summoned_hids.extend(hids);
            out.granted_triplets.extend_from_slice(&rw);
            out.module_pushes.push(push);
        }
        18 | 31 => {
            let rw = if !params.row_triplets.is_empty() {
                params.row_triplets.clone()
            } else {
                vec![(2, 0, gold_equiv)]
            };
            let (d, hids, push) = fulfill_cross_rob_grain_charge(
                p,
                target_id,
                &rw,
                gold_equiv,
                effective_is_tm,
                now_ts,
            )?;
            out.delta.merge(d);
            out.summoned_hids.extend(hids);
            out.granted_triplets.extend_from_slice(&rw);
            out.module_pushes.push(push);
        }
        _ => return Ok(false),
    }
    Ok(true)
}
