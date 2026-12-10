//! Festival, 8/9-Year Anniversary, week gifts, daily discount, sign-in, month card claim,
//! lottery wheels, treasure chests, secret edict, fireworks, Valentine, YuanXiao, jigsaw,
//! and server-opening carnival RPC handlers.

use std::collections::BTreeMap;

use gserver_player::{BagDelta, CurrencyType, JsonValue as PlayerJson, PlayerError};
use gserver_protocol::{RpcRequest, S2cEnvelope, Value};

use crate::bridge::dto_to_amf3;
use crate::player_rpcs::{
    arg_val, parse_optional_nonneg_u32, parse_optional_positive_u32, parse_optional_positive_u64,
    rpc_err, rpc_ok, vmap, RpcCtx, RpcResult,
};

use super::helpers::{
    add_eight_years_currency, build_quarter_info_value, build_week_gift_info_value,
    ensure_week_gift_state, get_sub_obj, grant_triplets, is_card_pass_recharged,
    is_week_gift_state_ready, lookup_act_daily_point_row, lookup_act_daily_row,
    lookup_act_daily_shop_row, lookup_daily_recharge2_row, lookup_first_gift_tier,
    lookup_week_gift_row, mutate_grant, mutate_voucher, nested_ref, obj_bool, obj_nested, obj_u64,
    set_sub_obj, sub_obj_ref, triplets_to_amf3, NormalizedDailyState, Triplet, QUARTER_REWARDS,
};
use super::instant_buy::{
    activate_quarter_pass, apply_nine_years_unlock, fulfill_act_daily_purchase,
    fulfill_daily_recharge2_charge,
};

fn eight_years_war_reward(pid: u32, tier: u32) -> &'static [Triplet] {
    match (pid, tier) {
        (5 | 10 | 15, 1) => &[(97, 0, 1)],
        (_, 1) => &[(95, 0, 1)],
        (1 | 6 | 11, 2) => &[(95, 0, 2), (4, 21_143, 10)],
        (2 | 7 | 12, 2) => &[(95, 0, 2), (4, 15_304, 5)],
        (3 | 8 | 13, 2) => &[(95, 0, 2), (4, 24_992, 2)],
        (4 | 9 | 14, 2) => &[(95, 0, 2), (4, 20_418, 2)],
        (5, 2) => &[(97, 0, 2), (4, 20_280, 5)],
        (10, 2) => &[(97, 0, 2), (4, 20_911, 4)],
        (15, 2) => &[(97, 0, 2), (4, 21_243, 30)],
        (4 | 9 | 14, 3) => &[(95, 0, 6), (4, 20_280, 10)],
        (5 | 10, 3) => &[(97, 0, 6), (4, 20_911, 6)],
        (15, 3) => &[(97, 0, 6), (4, 20_279, 30)],
        (_, 3) => &[(95, 0, 6), (4, 20_911, 2)],
        _ => &[(95, 0, 1)],
    }
}

pub(super) fn try_handle_festival_activities_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
    prev_tm_scope: bool,
) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let now_i64 = ctx.now_i64;
    match m {
        "activity.getActivityConf" => rpc_ok(dto_to_amf3(&ctx.gameplay.events_db.build_activity_conf_dto(now_ts), false)),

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
                    let saved = p.va_config.get("tm_ploy_gift_buy_info").and_then(PlayerJson::as_object);
                    let buy_info: Vec<(String, Value)> = (1u32..=31)
                        .map(|id| {
                            let k = id.to_string();
                            let cnt = saved.and_then(|m| m.get(&k)).and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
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
                return rpc_ok(build_week_gift_info_value(sub_obj_ref(p, "act_week_gift"), lv));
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
                    let combined: Vec<Triplet> = row.reward1.iter().chain(row.reward2).copied().collect();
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
            let Ok(Some(shop_id)) = parse_optional_positive_u32(arg_val(req, 0), "invalid_shop_id") else {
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
                let next_used = used.checked_add(num).filter(|&n| n <= degree_limit).ok_or_else(|| {
                    PlayerError::InvalidParameter("redeem_limit_exceeded".into())
                })?;
                let total_tickets = ticket_cost.checked_mul(num).ok_or_else(|| PlayerError::InvalidParameter("invalid_buy_num".into()))?;
                let (_, mut delta) = p.remove_item_by_template_with_delta(14_374, total_tickets)?;
                delta.merge(grant_triplets(p, &[(4, out_tid, u64::from(out_unit_qty) * u64::from(num))], now_ts)?.0);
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
                    return Err(PlayerError::InvalidParameter("recharge_points_not_enough".into()));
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
            let day_bucket = now_ts / 86_400;
            if let Some(p) = ctx.store.get_player(uid) {
                let m2 = sub_obj_ref(p, "daily_recharge2");
                if obj_u64(m2, "day_bucket", u64::MAX) == day_bucket
                    && (obj_u64(nested_ref(m2, "buy_info"), &row.id.to_string(), 0) as u32) >= row.limit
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
                let tab_key = if row.tabs == 1 { "day_gift" } else { "week_gift" };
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
                        return Err(PlayerError::InvalidParameter("not_unlocked_or_claimed".into()));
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
            let idx_u32 = match parse_optional_positive_u32(arg_val(req, 0), "invalid_quarter_index") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=4).contains(&idx_u32) {
                return rpc_err("invalid_quarter_index");
            }
            ctx.mutate_sync(
                |p| {
                    let day_bucket = now_ts / 86_400;
                    let mut q = get_sub_obj(p, "act_quarter");
                    let is_active = obj_u64(&q, "end_time", 0) > now_ts;
                    let (weekly_active, monthly_active) = (is_card_pass_recharged(p, "act_weekly"), is_card_pass_recharged(p, "act_monthly"));
                    let unlocked = match idx_u32 {
                        1 => is_active,
                        2 => is_active && weekly_active && monthly_active,
                        3 => is_active && monthly_active,
                        _ => is_active && weekly_active,
                    };
                    if !unlocked {
                        return Err(PlayerError::InvalidParameter("quarter_slot_locked".into()));
                    }
                    let mut rec_map = if obj_u64(&q, "rec_day_bucket", u64::MAX) == day_bucket { obj_nested(&q, "reward_rec") } else { BTreeMap::new() };
                    let k = idx_u32.to_string();
                    if obj_bool(&rec_map, &k, false) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    let (delta, _) = grant_triplets(p, QUARTER_REWARDS[(idx_u32 - 1) as usize], now_ts)?;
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
            let cb = if is_tm { "tmActivityQuarter.update" } else { "activityQuarter.update" };
            mutate_voucher(ctx, &[19_901, 19_902], 5_800, |p| {
                activate_quarter_pass(p, now_ts);
                let info = build_quarter_info_value(p, now_ts);
                let push = S2cEnvelope::push(cb, vmap!("vipExp" => 5_800, "voucher" => false, "info" => info)).with_time(now_i64);
                Ok((BagDelta::new(), Vec::new(), push))
            })
        }

        // ====================================================================
        // `firstGift.*`, `sign.*`, `superSign.*`, `monthCard.*`
        // ====================================================================
        "firstGift.receiveReward" => {
            let tier = match parse_optional_positive_u32(arg_val(req, 0), "invalid_first_gift_tier") {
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
                    let mut fr = p.va_recharge.get("first_recharge").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let k = tier.to_string();
                    if obj_u64(&fr, &k, 0) > 0 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    let (d, hs) = grant_triplets(p, rw, now_ts)?;
                    fr.insert(k, PlayerJson::from(now_ts));
                    p.va_recharge.insert("first_recharge".into(), PlayerJson::Object(fr));
                    Ok((d, hs, ()))
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "sign.signToday" | "sign.gainNormalSignReward" => ctx.mutate_sync(
            |p| {
                let day_bucket = now_ts / 86_400;
                let mut sign = get_sub_obj(p, "sign");
                let last_ts = obj_u64(&sign, "last_sign_time", 0);
                if last_ts > 0 && (last_ts / 86_400) == day_bucket {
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
                    let day_bucket = now_ts / 86_400;
                    let mut sign = get_sub_obj(p, "sign");
                    let vip_ts = obj_u64(&sign, "vip_sign_time", 0);
                    let same_vip_day = vip_ts > 0 && (vip_ts / 86_400) == day_bucket;
                    if same_vip_day || (vip_ts == 0 && obj_u64(&sign, "last_sign_vip_multi", 0) > 0) {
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
                    let mut acc = sign.get("acc_got").and_then(PlayerJson::as_array).map(<[PlayerJson]>::to_vec).unwrap_or_default();
                    if acc.iter().any(|v| v.as_u64() == Some(req_days)) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    acc.push(PlayerJson::from(req_days));
                    sign.insert("acc_got".into(), PlayerJson::Array(acc));
                    set_sub_obj(p, "sign", sign);
                    Ok((grant_triplets(p, &[(2, 0, 150), (4, 16_012, 1)], now_ts)?.0, ()))
                },
                |_, ()| vmap!("ret" => "ok"),
            )
        }

        "sign.gainRechargeSignReward" => {
            let raw_tier = match parse_optional_positive_u64(arg_val(req, 0), "invalid_recharge_sign_tier") {
                Ok(opt) => opt.unwrap_or(8),
                Err(code) => return rpc_err(code),
            };
            let req_nb = match raw_tier {
                1 | 8 => 8,
                2 | 40 => 40,
                3 | 100 => 100,
                other => other,
            };
            ctx.mutate_sync(
                |p| {
                    let day_bucket = now_ts / 86_400;
                    let mut sign = get_sub_obj(p, "sign");
                    let same_day = obj_u64(&sign, "recharge_day_bucket", u64::MAX) == day_bucket;
                    let today_nb = if same_day { obj_u64(&sign, "today_recharge_nb", 0) } else { 0 };
                    let effective_nb = today_nb.max(p.gold_recharge_accum_all);
                    if effective_nb < req_nb {
                        return Err(PlayerError::InvalidParameter("recharge_not_enough".into()));
                    }
                    let mut va_rs = if same_day { obj_nested(&sign, "va_recharge_sign") } else { BTreeMap::new() };
                    let k = req_nb.to_string();
                    if obj_bool(&va_rs, &k, false) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    va_rs.insert(k, PlayerJson::Bool(true));
                    for t in [8u64, 40, 100] {
                        if effective_nb >= t {
                            va_rs.entry(t.to_string()).or_insert(PlayerJson::Bool(false));
                        }
                    }
                    sign.insert("recharge_day_bucket".into(), PlayerJson::from(day_bucket));
                    sign.insert("today_recharge_nb".into(), PlayerJson::from(today_nb));
                    sign.insert("va_recharge_sign".into(), PlayerJson::Object(va_rs));
                    sign.insert("recharge_sign_num".into(), PlayerJson::from(obj_u64(&sign, "recharge_sign_num", 0) + 1));
                    sign.insert("last_recharge_sign_time".into(), PlayerJson::from(now_ts));
                    set_sub_obj(p, "sign", sign);
                    let rw: &[Triplet] = match req_nb {
                        8 => &[(2, 0, 100), (4, 22_102, 2)],
                        40 => &[(2, 0, 200), (4, 16_012, 2)],
                        _ => &[(2, 0, 500), (4, 28_002, 1)],
                    };
                    Ok((grant_triplets(p, rw, now_ts)?.0, ()))
                },
                |_, ()| vmap!("ret" => "ok", "tier" => req_nb),
            )
        }

        "superSign.sign" | "superCheckin.sign" => {
            let default_day = (((now_ts / 86_400) % 30) + 1) as u32;
            let day = match parse_optional_positive_u32(arg_val(req, 0), "invalid_day") {
                Ok(opt) => opt.unwrap_or(default_day),
                Err(code) => return rpc_err(code),
            };
            if !(1..=31).contains(&day) {
                return rpc_err("invalid_day");
            }
            ctx.mutate_sync_ok(|p| {
                let cycle = (now_ts / 86_400) / 30;
                let mut ss = get_sub_obj(p, "super_sign");
                if obj_u64(&ss, "cycle", cycle) != cycle {
                    ss.insert("signed".into(), PlayerJson::empty_object());
                    ss.insert("acc_claimed".into(), PlayerJson::empty_object());
                    ss.insert("sign_count".into(), PlayerJson::from(0u32));
                }
                ss.insert("cycle".into(), PlayerJson::from(cycle));
                let mut signed = obj_nested(&ss, "signed");
                let k = day.to_string();
                if obj_u64(&signed, &k, 0) > 0 || obj_bool(&signed, &k, false) {
                    return Err(PlayerError::InvalidParameter("already_signed".into()));
                }
                let flag = if day < default_day { 2u32 } else { 1u32 };
                signed.insert(k, PlayerJson::from(flag));
                let cnt = signed.len() as u64;
                ss.insert("signed".into(), PlayerJson::Object(signed));
                ss.insert("sign_count".into(), PlayerJson::from(cnt));
                set_sub_obj(p, "super_sign", ss);
                Ok(grant_triplets(p, &[(2, 0, 100), (4, 22_102, 1)], now_ts)?.0)
            })
        }

        "superSign.receiveAccReward" | "superCheckin.fetchReward" => {
            let explicit_id = req.args.first().and_then(Value::as_i64).filter(|&v| v > 0).map(|v| v as u32);
            ctx.mutate_sync_ok(|p| {
                let cycle = (now_ts / 86_400) / 30;
                let mut ss = get_sub_obj(p, "super_sign");
                if obj_u64(&ss, "cycle", cycle) != cycle {
                    ss.insert("signed".into(), PlayerJson::empty_object());
                    ss.insert("acc_claimed".into(), PlayerJson::empty_object());
                    ss.insert("sign_count".into(), PlayerJson::from(0u32));
                }
                ss.insert("cycle".into(), PlayerJson::from(cycle));
                let mut acc = obj_nested(&ss, "acc_claimed");
                let box_id = match explicit_id {
                    Some(id) => id,
                    None => (1..=10u32)
                        .find(|id| !obj_bool(&acc, &id.to_string(), false) && obj_u64(&acc, &id.to_string(), 0) == 0)
                        .ok_or_else(|| PlayerError::InvalidParameter("already_claimed".into()))?,
                };
                let k = box_id.to_string();
                if obj_bool(&acc, &k, false) || obj_u64(&acc, &k, 0) > 0 {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                acc.insert(k, PlayerJson::Bool(true));
                ss.insert("acc_claimed".into(), PlayerJson::Object(acc));
                set_sub_obj(p, "super_sign", ss);
                Ok(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0)
            })
        }

        "monthCard.receiveReward" => {
            let req_card_id = match parse_optional_positive_u64(arg_val(req, 0), "invalid_card_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_user(
                |p| {
                    let day_bucket = now_ts / 86_400;
                    let mut mc = get_sub_obj(p, "month_cards");
                    let slot_k = ["1", "2"]
                        .into_iter()
                        .find(|&slot| {
                            mc.get(slot).and_then(PlayerJson::as_object).is_some_and(|card| {
                                obj_u64(card, "card_id", 0) == req_card_id || obj_u64(card, "slot", 0) == req_card_id
                            })
                        })
                        .ok_or_else(|| PlayerError::InvalidParameter("month_card_not_bought".into()))?
                        .to_string();
                    let mut card = obj_nested(&mc, &slot_k);
                    if obj_u64(&card, "end_time", 0) <= now_ts {
                        return Err(PlayerError::InvalidParameter("month_card_expired".into()));
                    }
                    let prev_rec = obj_u64(&card, "receive_time", 0);
                    if prev_rec > 0 && (prev_rec / 86_400) == day_bucket {
                        return Err(PlayerError::InvalidParameter("already_claimed_today".into()));
                    }
                    let daily_rw = obj_u64(&card, "daily_reward", if slot_k == "2" { 200 } else { 150 });
                    p.grant_currency(CurrencyType::Gold, daily_rw, now_ts);
                    card.insert("receive_time".into(), PlayerJson::from(now_ts));
                    mc.insert(slot_k, PlayerJson::Object(card));
                    set_sub_obj(p, "month_cards", mc);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }


        "loginReward.make" | "loginReward_1.make" | "mergeLoginReward.make" => {
            let day = match parse_optional_positive_u32(arg_val(req, 0), "invalid_day") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=7).contains(&day) {
                return rpc_err("invalid_day");
            }
            ctx.mutate_sync_ok(|p| {
                let mut lr = get_sub_obj(p, "login_reward");
                let mut maked = lr.get("maked").and_then(PlayerJson::as_array).map(<[PlayerJson]>::to_vec).unwrap_or_default();
                if maked.iter().any(|v| v.as_u64() == Some(u64::from(day))) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                maked.push(PlayerJson::from(day));
                lr.insert("login_num".into(), PlayerJson::from(7u32));
                lr.insert("maked".into(), PlayerJson::Array(maked));
                set_sub_obj(p, "login_reward", lr);
                let rw: &[Triplet] = match day {
                    1 => &[(2, 0, 100), (4, 22_102, 2)],
                    2 => &[(2, 0, 150), (4, 22_202, 2)],
                    3 => &[(2, 0, 200), (4, 16_012, 2)],
                    4 => &[(2, 0, 250), (4, 17_004, 5)],
                    5 => &[(2, 0, 300), (4, 10_204, 20)],
                    6 => &[(2, 0, 400), (4, 15_005, 200)],
                    _ => &[(2, 0, 500), (4, 28_002, 2)],
                };
                Ok(grant_triplets(p, rw, now_ts)?.0)
            })
        }


        "activity8Years.buyFreeGift" => ctx.mutate_sync_ok(|p| {
            let day_bucket = now_ts / 86_400;
            let ey = get_sub_obj(p, "eight_years");
            let mut gi = obj_nested(&ey, "gift_info");
            if obj_u64(&ey, "free_gift_day", u64::MAX) == day_bucket && obj_u64(&gi, "4", 0) > 0 {
                return Err(PlayerError::InvalidParameter("already_claimed_today".into()));
            }
            let (d, _) = grant_triplets(p, &[(95, 0, 1), (2, 0, 188)], now_ts)?;
            let mut ey2 = get_sub_obj(p, "eight_years");
            gi.insert("4".into(), PlayerJson::from(1u32));
            ey2.insert("free_gift_day".into(), PlayerJson::from(day_bucket));
            ey2.insert("gift_info".into(), PlayerJson::Object(gi));
            set_sub_obj(p, "eight_years", ey2);
            Ok(d)
        }),


        "activity8Years.sign"
        | "activity8Years.supSign"
        | "activity8Years.continueRecvSignReawrd"
        | "activity8Years.recvEdictReward"
        | "activity8Years.oneKeyRecvEdictReward"
        | "activity8Years.recvLuckyDailyReward"
        | "activity8Years.exchangeYearShop"
        | "activity8Years.commitDinnerScore"
        | "activity8Years.recvDinnerReward"
        | "activity8Years.recvLuckyReward"
        | "activity8Years.recvWheelReward"
        | "activity8Years.recvTaskReward" => {
            let arg_id = if matches!(
                m,
                "activity8Years.oneKeyRecvEdictReward" | "activity8Years.recvLuckyDailyReward"
            ) {
                1
            } else {
                match parse_optional_positive_u32(arg_val(req, 0), "invalid_arg_id") {
                    Ok(opt) => opt.unwrap_or(1),
                    Err(code) => return rpc_err(code),
                }
            };
            let arg1 = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_ok(|p| {
                let mut ey = get_sub_obj(p, "eight_years");
                let gi = obj_nested(&ey, "gift_info");
                let has_high_sign =
                    obj_u64(&gi, "1", 0) > 0 || obj_bool(&ey, "high_sign_unlocked", false);
                let has_rare_edict =
                    obj_u64(&gi, "2", 0) > 0 || obj_bool(&ey, "high_edict_unlocked", false);
                let has_super_edict =
                    obj_u64(&gi, "3", 0) > 0 || obj_bool(&ey, "super_edict_unlocked", false);
                let k = arg_id.to_string();
                let mut rewards: Vec<Triplet> = Vec::new();
                match m {
                    "activity8Years.sign" | "activity8Years.supSign" => {
                        let mut si = obj_nested(&ey, "sign_info");
                        let mut cell = obj_nested(&si, &k);
                        if obj_bool(&cell, "sign", false)
                            && (!has_high_sign || obj_bool(&cell, "rare", false))
                        {
                            return Err(PlayerError::InvalidParameter("have received".into()));
                        }
                        cell.insert("sign".into(), PlayerJson::Bool(true));
                        if has_high_sign {
                            cell.insert("rare".into(), PlayerJson::Bool(true));
                            rewards.extend_from_slice(&[(95, 0, 11), (4, 24_992, 8)]);
                        } else {
                            cell.entry("rare".into()).or_insert(PlayerJson::Bool(false));
                            rewards.push((95, 0, 3));
                        }
                        si.insert(k, PlayerJson::Object(cell));
                        ey.insert("sign_info".into(), PlayerJson::Object(si));
                    }
                    "activity8Years.continueRecvSignReawrd" => {
                        let mut si = obj_nested(&ey, "sign_info");
                        let mut cell = obj_nested(&si, &k);
                        if obj_bool(&cell, "rare", false) {
                            return Err(PlayerError::InvalidParameter("have received".into()));
                        }
                        cell.entry("sign".into()).or_insert(PlayerJson::Bool(true));
                        cell.insert("rare".into(), PlayerJson::Bool(true));
                        si.insert(k, PlayerJson::Object(cell));
                        ey.insert("sign_info".into(), PlayerJson::Object(si));
                        rewards.extend_from_slice(&[(95, 0, 8), (4, 24_992, 8)]);
                    }
                    "activity8Years.recvEdictReward" => {
                        let mut ei = obj_nested(&ey, "edict_info");
                        let mut cell = obj_nested(&ei, &k);
                        let tier = match arg1 { 2 => "rare", 3 => "super", _ => "normal" };
                        if obj_bool(&cell, tier, false) {
                            return Err(PlayerError::InvalidParameter("have received".into()));
                        }
                        cell.entry("normal".into()).or_insert(PlayerJson::Bool(false));
                        cell.entry("rare".into()).or_insert(PlayerJson::Bool(false));
                        cell.entry("super".into()).or_insert(PlayerJson::Bool(false));
                        cell.insert(tier.into(), PlayerJson::Bool(true));
                        ei.insert(k, PlayerJson::Object(cell));
                        ey.insert("edict_info".into(), PlayerJson::Object(ei));
                        rewards.extend_from_slice(eight_years_war_reward(arg_id, arg1));
                    }
                    "activity8Years.oneKeyRecvEdictReward" => {
                        let edict_score = obj_u64(&ey, "edict_score", 200);
                        let mut ei = obj_nested(&ey, "edict_info");
                        let mut any = false;
                        for pid in 1..=15u32 {
                            if u64::from(pid) * 100 > edict_score {
                                break;
                            }
                            let pk = pid.to_string();
                            let mut cell = obj_nested(&ei, &pk);
                            cell.entry("normal".into()).or_insert(PlayerJson::Bool(false));
                            cell.entry("rare".into()).or_insert(PlayerJson::Bool(false));
                            cell.entry("super".into()).or_insert(PlayerJson::Bool(false));
                            if !obj_bool(&cell, "normal", false) {
                                cell.insert("normal".into(), PlayerJson::Bool(true));
                                rewards.extend_from_slice(eight_years_war_reward(pid, 1));
                                any = true;
                            }
                            if has_rare_edict && !obj_bool(&cell, "rare", false) {
                                cell.insert("rare".into(), PlayerJson::Bool(true));
                                rewards.extend_from_slice(eight_years_war_reward(pid, 2));
                                any = true;
                            }
                            if has_super_edict && !obj_bool(&cell, "super", false) {
                                cell.insert("super".into(), PlayerJson::Bool(true));
                                rewards.extend_from_slice(eight_years_war_reward(pid, 3));
                                any = true;
                            }
                            ei.insert(pk, PlayerJson::Object(cell));
                        }
                        if !any {
                            return Err(PlayerError::InvalidParameter("have received".into()));
                        }
                        ey.insert("edict_info".into(), PlayerJson::Object(ei));
                    }
                    "activity8Years.recvLuckyDailyReward" => {
                        if obj_bool(&ey, "lucky_daily_reward", false) {
                            return Err(PlayerError::InvalidParameter("have received".into()));
                        }
                        ey.insert("lucky_daily_reward".into(), PlayerJson::Bool(true));
                        rewards.extend_from_slice(&[(2, 0, 100), (4, 22_102, 2)]);
                    }
                    "activity8Years.exchangeYearShop" => {
                        let mut ye = obj_nested(&ey, "year_exchange_info");
                        ye.insert(k.clone(), PlayerJson::from(obj_u64(&ye, &k, 0).saturating_add(u64::from(arg1))));
                        ey.insert("year_exchange_info".into(), PlayerJson::Object(ye));
                        rewards.extend_from_slice(&[(2, 0, 100), (4, 22_102, 2)]);
                    }
                    "activity8Years.commitDinnerScore" => {
                        ey.insert("dinner_score".into(), PlayerJson::from(obj_u64(&ey, "dinner_score", 50).saturating_add(10 * u64::from(arg_id))));
                        rewards.extend_from_slice(&[(2, 0, 100), (4, 22_102, 2)]);
                    }
                    "activity8Years.recvDinnerReward" => {
                        let mut di = obj_nested(&ey, "dinner_info");
                        if obj_bool(&di, &k, false) {
                            return Err(PlayerError::InvalidParameter("have received".into()));
                        }
                        di.insert(k, PlayerJson::Bool(true));
                        ey.insert("dinner_info".into(), PlayerJson::Object(di));
                        rewards.extend_from_slice(&[(2, 0, 100), (4, 22_102, 2)]);
                    }
                    "activity8Years.recvLuckyReward" => {
                        let mut lr = obj_nested(&ey, "lucky_reward");
                        if obj_bool(&lr, &k, false) {
                            return Err(PlayerError::InvalidParameter("have received".into()));
                        }
                        lr.insert(k, PlayerJson::Bool(true));
                        ey.insert("lucky_reward".into(), PlayerJson::Object(lr));
                        rewards.extend_from_slice(&[(2, 0, 100), (4, 22_102, 2)]);
                    }
                    "activity8Years.recvWheelReward" => {
                        let mut wr = obj_nested(&ey, "wheel_reward");
                        if obj_bool(&wr, &k, false) {
                            return Err(PlayerError::InvalidParameter("have received".into()));
                        }
                        wr.insert(k, PlayerJson::Bool(true));
                        ey.insert("wheel_reward".into(), PlayerJson::Object(wr));
                        rewards.extend_from_slice(&[(2, 0, 100), (4, 22_102, 2)]);
                    }
                    "activity8Years.recvTaskReward" => {
                        let mut tc = obj_nested(&ey, "task_claimed");
                        if obj_bool(&tc, &k, false) {
                            return Err(PlayerError::InvalidParameter("have received".into()));
                        }
                        tc.insert(k, PlayerJson::Bool(true));
                        ey.insert("task_claimed".into(), PlayerJson::Object(tc));
                        rewards.extend_from_slice(&[(94, 0, 30), (95, 0, 1), (2, 0, 88)]);
                    }
                    _ => {
                        rewards.extend_from_slice(&[(2, 0, 100), (4, 22_102, 2)]);
                    }
                }
                set_sub_obj(p, "eight_years", ey);
                Ok(grant_triplets(p, &rewards, now_ts)?.0)
            })
        }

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
                            wheel_positions.push(Value::Int(((mix >> 16) % 8) as i32 + 1));
                        }
                    } else {
                        let cur_ticket = obj_u64(&ey, "lucky_ticket", 2);
                        if cur_ticket >= need {
                            ey.insert("lucky_ticket".into(), PlayerJson::from(cur_ticket - need));
                        }
                    }
                    set_sub_obj(p, "eight_years", ey);
                    let (d, _) = grant_triplets(p, &[(4, 16_012, need), (4, 22_102, need * 2)], now_ts)?;
                    Ok((d, wheel_positions))
                },
                |_, wheel_positions| {
                    if m == "activity8Years.luckyLottery" {
                        Value::dense_array((0..count).map(|_| Value::dense_array(vec![Value::Int(1), Value::Int(2), Value::Int(3)])).collect())
                    } else {
                        vmap!(
                            "ret" => "ok",
                            "pos_id" => Value::dense_array(wheel_positions),
                            "reward" => triplets_to_amf3(&[(4, 16_012, u64::from(count)), (4, 22_102, u64::from(count) * 2)]),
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
            let count = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u64;
            ctx.mutate_quiet(|p| {
                let mut st = get_sub_obj(p, "act_daily_fund_draw");
                st.insert("lottery_ticket_num".into(), PlayerJson::from(obj_u64(&st, "lottery_ticket_num", 0).saturating_add(count)));
                set_sub_obj(p, "act_daily_fund_draw", st);
                Ok(Value::String("ok".into()))
            })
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
                let new_tickets = obj_u64(&st, "lottery_ticket_num", 0).saturating_sub(1);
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
                let mut st = get_sub_obj(p, "act_daily_fund_draw");
                let mut buys = obj_nested(&st, "charge_buy_list");
                let k = vid.to_string();
                buys.insert(k.clone(), PlayerJson::from(obj_u64(&buys, &k, 0).saturating_add(1)));
                st.insert("charge_buy_list".into(), PlayerJson::Object(buys));
                set_sub_obj(p, "act_daily_fund_draw", st);
                Ok(grant_triplets(p, &[(2, 0, 150)], now_ts)?.0)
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
                    Ok((grant_triplets(p, &[(2, 0, 100 * times)], now_ts)?.0, new_item))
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
            ctx.mutate_sync_ok(|p| {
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
                Ok(grant_triplets(p, &[(2, 0, 100), (1, 0, 50_000)], now_ts)?.0)
            })
        }

        "activity9Years.recvLoginReward"
        | "activity9Years.recvEdictReward"
        | "activity9Years.recvTaskReward"
        | "activity9Years.recvTotalRechargeReward"
        | "activity9Years.recvTargetReward"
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
                let mut st = get_sub_obj(p, "act_nine_years");
                let mut sub = obj_nested(&st, bucket);
                let k = rid.to_string();
                match m {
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
                                cell.entry("normal".into()).or_insert(PlayerJson::Bool(false));
                                cell.entry("high".into()).or_insert(PlayerJson::Bool(false));
                                cell.entry("rare".into()).or_insert(PlayerJson::Bool(false));
                                if !obj_bool(&cell, "normal", false) {
                                    cell.insert("normal".into(), PlayerJson::Bool(true));
                                    any = true;
                                }
                                if has_high && !obj_bool(&cell, "high", false) {
                                    cell.insert("high".into(), PlayerJson::Bool(true));
                                    any = true;
                                }
                                if has_rare && !obj_bool(&cell, "rare", false) {
                                    cell.insert("rare".into(), PlayerJson::Bool(true));
                                    any = true;
                                }
                                sub.insert(pk, PlayerJson::Object(cell));
                            }
                            if !any {
                                return Err(PlayerError::InvalidParameter("already_claimed".into()));
                            }
                        } else {
                            let mut cell = obj_nested(&sub, &k);
                            let tier = match arg1 { 2 => "high", 3 => "rare", _ => "normal" };
                            if obj_bool(&cell, tier, false) {
                                return Err(PlayerError::InvalidParameter("already_claimed".into()));
                            }
                            cell.insert(tier.into(), PlayerJson::Bool(true));
                            cell.entry("normal".into()).or_insert(PlayerJson::Bool(false));
                            cell.entry("high".into()).or_insert(PlayerJson::Bool(false));
                            cell.entry("rare".into()).or_insert(PlayerJson::Bool(false));
                            sub.insert(k, PlayerJson::Object(cell));
                        }
                        st.insert("edict_score".into(), PlayerJson::from(obj_u64(&st, "edict_score", 0).saturating_add(20)));
                    }
                    "activity9Years.recvTaskReward" => {
                        let mut cell = obj_nested(&sub, &k);
                        if obj_u64(&cell, "status", 0) >= 3 {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        cell.insert("rate".into(), PlayerJson::from(1u32));
                        cell.insert("status".into(), PlayerJson::from(3u32));
                        sub.insert(k, PlayerJson::Object(cell));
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
                Ok(grant_triplets(p, &[(2, 0, 150), (1, 0, 100_000)], now_ts)?.0)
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

        "activityHeroesTreasure.openTreasureChestByGold" | "activityHeroesTreasure.openTreasureChestByKey" => {
            let loc = req.args.get(1).or_else(|| req.args.first()).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_heroes_treasure");
                    let mut prizes = obj_nested(&st, "prize_info");
                    let k = loc.to_string();
                    if prizes.contains_key(&k) {
                        return Err(PlayerError::InvalidParameter("already_opened".into()));
                    }
                    let is_ult = prizes.len() >= 8;
                    prizes.insert(k, PlayerJson::from(1u32));
                    st.insert("prize_info".into(), PlayerJson::Object(prizes));
                    if m == "activityHeroesTreasure.openTreasureChestByGold" {
                        st.insert("buy_num".into(), PlayerJson::from(obj_u64(&st, "buy_num", 0).saturating_add(1)));
                    }
                    set_sub_obj(p, "act_heroes_treasure", st);
                    Ok((grant_triplets(p, &[(2, 0, 150), (4, 16_012, 1)], now_ts)?.0, is_ult))
                },
                |_, is_ult| {
                    vmap!(
                        "location" => loc as i32,
                        "info" => Value::dense_array(vec![Value::Int(2), Value::Int(0), Value::Int(150)]),
                        "is_ultimate" => is_ult,
                    )
                },
            )
        }

        "activityHeroesTreasure.quickOpenTreasureChest" => ctx.mutate_sync(
            |p| {
                let mut st = get_sub_obj(p, "act_heroes_treasure");
                let mut prizes = obj_nested(&st, "prize_info");
                let mut opened = Vec::new();
                for loc in 1..=16u32 {
                    if opened.len() >= 3 {
                        break;
                    }
                    if let std::collections::btree_map::Entry::Vacant(e) = prizes.entry(loc.to_string()) {
                        e.insert(PlayerJson::from(1u32));
                        opened.push(loc);
                    }
                }
                if opened.is_empty() {
                    return Err(PlayerError::InvalidParameter("layer_already_cleared".into()));
                }
                st.insert("prize_info".into(), PlayerJson::Object(prizes));
                st.insert("buy_num".into(), PlayerJson::from(obj_u64(&st, "buy_num", 0).saturating_add(opened.len() as u64)));
                set_sub_obj(p, "act_heroes_treasure", st);
                let (d, _) = grant_triplets(p, &[(2, 0, (150 * opened.len()) as u64)], now_ts)?;
                Ok((d, opened))
            },
            |_, opened| {
                Value::dense_array(
                    opened
                        .into_iter()
                        .map(|loc| {
                            vmap!(
                                "location" => loc as i32,
                                "info" => Value::dense_array(vec![Value::Int(2), Value::Int(0), Value::Int(150)]),
                                "is_ultimate" => false,
                            )
                        })
                        .collect(),
                )
            },
        ),

        "activityPowerWheel.buyToken" => {
            let count = req.args.first().and_then(Value::as_i64).unwrap_or(1).clamp(1, 100) as u64;
            ctx.mutate_quiet(|p| {
                let mut st = get_sub_obj(p, "act_power_wheel");
                st.insert("tokens_bought".into(), PlayerJson::from(obj_u64(&st, "tokens_bought", 0).saturating_add(count)));
                set_sub_obj(p, "act_power_wheel", st);
                Ok(Value::String("ok".into()))
            })
        }

        "activityPowerWheel.singleWheel" | "activityPowerWheel.multiWheel" => {
            let wheel_id = req.args.first().and_then(Value::as_i64).unwrap_or(1).clamp(1, 2) as u32;
            let spins: u64 = if m == "activityPowerWheel.multiWheel" { 10 } else { 1 };
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_power_wheel");
                    for k in ["integral_total", "integral_today"] {
                        st.insert(k.into(), PlayerJson::from(obj_u64(&st, k, 0).saturating_add(10 * spins)));
                    }
                    let mut va_num = obj_nested(&st, "va_num");
                    let wk = wheel_id.to_string();
                    va_num.insert(wk.clone(), PlayerJson::from(obj_u64(&va_num, &wk, 0).saturating_add(spins)));
                    st.insert("va_num".into(), PlayerJson::Object(va_num));
                    if spins == 1 {
                        let mut va_free = obj_nested(&st, "va_free_num");
                        let fn_cur = obj_u64(&va_free, &wk, 1);
                        if fn_cur > 0 {
                            va_free.insert(wk, PlayerJson::from(fn_cur - 1));
                            st.insert("va_free_num".into(), PlayerJson::Object(va_free));
                        }
                    }
                    set_sub_obj(p, "act_power_wheel", st);
                    Ok((grant_triplets(p, &[(2, 0, 100 * spins)], now_ts)?.0, ()))
                },
                |_, ()| vmap!("id" => 0, "gold" => 0, "reward" => triplets_to_amf3(&[(2, 0, 100 * spins)])),
            )
        }

        "activitySecretEdict.sign"
        | "activitySecretEdict.supSign"
        | "activitySecretEdict.continueRecvSignReawrd"
        | "activitySecretEdict.recvEdictReward"
        | "activitySecretEdict.oneKeyRecvEdictReward"
        | "activitySecretEdict.recvGiftReward"
        | "activitySecretEdict.oneKeyRecvGiftReawrd"
        | "activitySecretEdict.recvTaskReward"
        | "activitySecretEdict.useVoucher" => {
            let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let arg1 = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let bucket = match m {
                "activitySecretEdict.sign" | "activitySecretEdict.supSign" | "activitySecretEdict.continueRecvSignReawrd" => "sign_info",
                "activitySecretEdict.recvEdictReward" | "activitySecretEdict.oneKeyRecvEdictReward" => "edict_info",
                "activitySecretEdict.recvTaskReward" => "task_info",
                "activitySecretEdict.useVoucher" => "gift_info",
                _ => "gift_recv_reward",
            };
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "act_secret_edict");
                let mut sub = obj_nested(&st, bucket);
                let k = rid.to_string();
                match m {
                    "activitySecretEdict.sign" | "activitySecretEdict.supSign" => {
                        let mut cell = obj_nested(&sub, &k);
                        if obj_bool(&cell, "sign", false) {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        cell.insert("sign".into(), PlayerJson::Bool(true));
                        cell.entry("rare".into()).or_insert(PlayerJson::Bool(false));
                        sub.insert(k, PlayerJson::Object(cell));
                    }
                    "activitySecretEdict.continueRecvSignReawrd" => {
                        let mut cell = obj_nested(&sub, &k);
                        if obj_bool(&cell, "rare", false) {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        cell.entry("sign".into()).or_insert(PlayerJson::Bool(true));
                        cell.insert("rare".into(), PlayerJson::Bool(true));
                        sub.insert(k, PlayerJson::Object(cell));
                    }
                    "activitySecretEdict.recvEdictReward" => {
                        let mut cell = obj_nested(&sub, &k);
                        let tier = match arg1 { 2 => "rare", 3 => "super", _ => "normal" };
                        if obj_bool(&cell, tier, false) {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        cell.insert(tier.into(), PlayerJson::Bool(true));
                        cell.entry("normal".into()).or_insert(PlayerJson::Bool(false));
                        cell.entry("rare".into()).or_insert(PlayerJson::Bool(false));
                        sub.insert(k, PlayerJson::Object(cell));
                    }
                    "activitySecretEdict.oneKeyRecvEdictReward" => {
                        let gi = obj_nested(&st, "gift_info");
                        let has_rare = obj_u64(&gi, "2", 0) > 0;
                        let has_super = obj_u64(&gi, "3", 0) > 0;
                        let mut any = false;
                        for pid in 1..=15u32 {
                            let pk = pid.to_string();
                            let mut cell = obj_nested(&sub, &pk);
                            cell.entry("normal".into()).or_insert(PlayerJson::Bool(false));
                            cell.entry("rare".into()).or_insert(PlayerJson::Bool(false));
                            cell.entry("super".into()).or_insert(PlayerJson::Bool(false));
                            if !obj_bool(&cell, "normal", false) {
                                cell.insert("normal".into(), PlayerJson::Bool(true));
                                any = true;
                            }
                            if has_rare && !obj_bool(&cell, "rare", false) {
                                cell.insert("rare".into(), PlayerJson::Bool(true));
                                any = true;
                            }
                            if has_super && !obj_bool(&cell, "super", false) {
                                cell.insert("super".into(), PlayerJson::Bool(true));
                                any = true;
                            }
                            sub.insert(pk, PlayerJson::Object(cell));
                        }
                        if !any {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                    }
                    "activitySecretEdict.recvTaskReward" => {
                        let mut cell = obj_nested(&sub, &k);
                        if obj_u64(&cell, "status", 0) >= 3 {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        cell.insert("rate".into(), PlayerJson::from(1u32));
                        cell.insert("status".into(), PlayerJson::from(3u32));
                        sub.insert(k, PlayerJson::Object(cell));
                    }
                    "activitySecretEdict.useVoucher" => {
                        if obj_u64(&sub, &k, 0) > 0 {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        sub.insert(k, PlayerJson::from(1u32));
                        st.insert("gift_buy_count".into(), PlayerJson::from(obj_u64(&st, "gift_buy_count", 0).saturating_add(1)));
                    }
                    _ => {
                        if obj_bool(&sub, &k, false) || obj_u64(&sub, &k, 0) > 0 {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        sub.insert(k, PlayerJson::Bool(true));
                    }
                }
                st.insert(bucket.into(), PlayerJson::Object(sub));
                st.insert("score".into(), PlayerJson::from(obj_u64(&st, "score", 0).saturating_add(20)));
                set_sub_obj(p, "act_secret_edict", st);
                Ok(grant_triplets(p, &[(2, 0, 150), (1, 0, 100_000)], now_ts)?.0)
            })
        }

        "activityFestivalFireworks.exchangeFireworks"
        | "activityFestivalFireworks.setFireworks"
        | "activityFestivalFireworks.receiveFireworksReward"
        | "activityFestivalFireworks.seekFireworks" => {
            let id = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let count = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).clamp(1, 50) as u64;
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_festival_fireworks");
                    let k = id.to_string();
                    match m {
                        "activityFestivalFireworks.exchangeFireworks" => {
                            let mut ex = obj_nested(&st, "exchange");
                            ex.insert(k.clone(), PlayerJson::from(obj_u64(&ex, &k, 0).saturating_add(count)));
                            st.insert("exchange".into(), PlayerJson::Object(ex));
                        }
                        "activityFestivalFireworks.setFireworks" => {
                            let mut sl = obj_nested(&st, "set_log");
                            sl.insert(k.clone(), PlayerJson::from(obj_u64(&sl, &k, 0).saturating_add(count)));
                            st.insert("set_log".into(), PlayerJson::Object(sl));
                        }
                        "activityFestivalFireworks.receiveFireworksReward" => {
                            st.insert("recv_times".into(), PlayerJson::from(obj_u64(&st, "recv_times", 0).saturating_add(1)));
                            st.insert("unrecv".into(), PlayerJson::empty_object());
                        }
                        _ => {}
                    }
                    set_sub_obj(p, "act_festival_fireworks", st);
                    Ok((grant_triplets(p, &[(2, 0, 100), (1, 0, 50_000)], now_ts)?.0, ()))
                },
                |_, ()| {
                    if m == "activityFestivalFireworks.setFireworks" {
                        vmap!("reward" => triplets_to_amf3(&[(2, 0, 100)]))
                    } else {
                        Value::String("ok".into())
                    }
                },
            )
        }

        "activityFestivalValentine.singleBuy" | "activityFestivalValentine.multiBuy" => {
            let draws: u64 = if m == "activityFestivalValentine.multiBuy" { 10 } else { 1 };
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_festival_valentine");
                    let new_pt = obj_u64(&st, "point", 0).saturating_add(10 * draws);
                    st.insert("point".into(), PlayerJson::from(new_pt));
                    set_sub_obj(p, "act_festival_valentine", st);
                    Ok((grant_triplets(p, &[(2, 0, 100 * draws)], now_ts)?.0, new_pt))
                },
                |_, pt| vmap!("reward_id" => 1, "point" => pt as i32, "reward" => triplets_to_amf3(&[(2, 0, 100 * draws)])),
            )
        }

        "festivalYuanXiao.make" | "festivalYuanXiao.buy" | "festivalYuanXiao.receiveBox" | "festivalYuanXiao.receiveRecharge" => {
            let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(0) as u32;
            let count = req.args.get(2).or_else(|| req.args.get(1)).and_then(Value::as_i64).unwrap_or(1).clamp(1, 50) as u64;
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "act_festival_yuanxiao");
                let k = rid.to_string();
                match m {
                    "festivalYuanXiao.make" => {
                        st.insert("point".into(), PlayerJson::from(obj_u64(&st, "point", 0).saturating_add(10 * count)));
                    }
                    "festivalYuanXiao.buy" => {
                        let mut vb = obj_nested(&st, "va_buy");
                        vb.insert(k.clone(), PlayerJson::from(obj_u64(&vb, &k, 0).saturating_add(count)));
                        st.insert("va_buy".into(), PlayerJson::Object(vb));
                    }
                    "festivalYuanXiao.receiveBox" => {
                        let mut vx = obj_nested(&st, "va_box");
                        if vx.contains_key(&k) {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        vx.insert(k, PlayerJson::from(rid));
                        st.insert("va_box".into(), PlayerJson::Object(vx));
                    }
                    _ => {
                        let mut vr = obj_nested(&st, "va_receive");
                        if obj_u64(&vr, &k, 0) > 0 {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        vr.insert(k, PlayerJson::from(1u32));
                        st.insert("va_receive".into(), PlayerJson::Object(vr));
                    }
                }
                set_sub_obj(p, "act_festival_yuanxiao", st);
                Ok(grant_triplets(p, &[(2, 0, 150), (1, 0, 50_000)], now_ts)?.0)
            })
        }

        "activityJigsaw.giveLove" | "activityJigsaw.openLetter" | "activityJigsaw.recieveReward" => {
            let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            const JIGSAW_RW: &[Triplet] = &[(2, 0, 150), (1, 0, 50_000)];
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_jigsaw");
                    match m {
                        "activityJigsaw.giveLove" => {
                            st.insert("love".into(), PlayerJson::from(obj_u64(&st, "love", 0).saturating_add(1)));
                            st.insert("love_time".into(), PlayerJson::from(now_ts));
                        }
                        "activityJigsaw.openLetter" => {
                            if obj_u64(&st, "lettreId", 0) > 0 {
                                return Err(PlayerError::InvalidParameter("already_claimed".into()));
                            }
                            st.insert("lettreId".into(), PlayerJson::from(rid));
                        }
                        _ => {
                            let mut recv = obj_nested(&st, "received");
                            let k = rid.to_string();
                            if recv.contains_key(&k) {
                                return Err(PlayerError::InvalidParameter("already_claimed".into()));
                            }
                            recv.insert(k, PlayerJson::from(1u32));
                            st.insert("received".into(), PlayerJson::Object(recv));
                        }
                    }
                    set_sub_obj(p, "act_jigsaw", st);
                    Ok((grant_triplets(p, JIGSAW_RW, now_ts)?.0, ()))
                },
                |_, ()| match m {
                    "activityJigsaw.openLetter" => Value::Int(rid as i32),
                    "activityJigsaw.recieveReward" => triplets_to_amf3(JIGSAW_RW),
                    _ => Value::String("ok".into()),
                },
            )
        }

        "activityRareTreasure.generatePool" | "activityRareTreasure.reset" => ctx.mutate_quiet(|p| {
            let mut st = get_sub_obj(p, "act_rare_treasure");
            if m == "activityRareTreasure.generatePool" {
                st.insert("pool_generate".into(), PlayerJson::from(1u32));
            } else {
                st.insert("reset_count".into(), PlayerJson::from(obj_u64(&st, "reset_count", 0).saturating_add(1)));
                st.insert("pool_generate".into(), PlayerJson::from(0u32));
                st.insert("received".into(), PlayerJson::empty_object());
            }
            set_sub_obj(p, "act_rare_treasure", st);
            Ok(Value::String("ok".into()))
        }),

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
            let key = if m.starts_with("opencarnivaltwo.") {
                "open_carnival_2"
            } else if m.starts_with("opencarnivalthree.") {
                "open_carnival_3"
            } else {
                "open_carnival_1"
            };
            let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let arg1 = req.args.get(1).and_then(Value::as_i64).unwrap_or(0).max(0) as u32;
            let claim_key = if arg1 > 0 { format!("{m}_{rid}_{arg1}") } else { format!("{m}_{rid}") };
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, key);
                let mut claimed = obj_nested(&st, "claimed");
                if claimed.contains_key(&claim_key) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                claimed.insert(claim_key, PlayerJson::from(1u32));
                st.insert("claimed".into(), PlayerJson::Object(claimed));
                if m.ends_with(".receiveDailyReward") {
                    let mut dc = obj_nested(&st, "daily_claimed");
                    dc.insert(rid.to_string(), PlayerJson::from(1u32));
                    st.insert("daily_claimed".into(), PlayerJson::Object(dc));
                } else if m.ends_with(".receiveActiveReward") {
                    let mut ac = obj_nested(&st, "active_one");
                    let dk = rid.to_string();
                    let mut arr = ac
                        .get(&dk)
                        .and_then(PlayerJson::as_array)
                        .map(<[PlayerJson]>::to_vec)
                        .unwrap_or_default();
                    arr.push(PlayerJson::from(arg1.max(1)));
                    ac.insert(dk, PlayerJson::Array(arr));
                    st.insert("active_one".into(), PlayerJson::Object(ac));
                } else if m.ends_with(".receiveDiscountReward") || m.ends_with(".buyDiscount") {
                    let mut dsc = obj_nested(&st, "discount_claimed");
                    dsc.insert(rid.to_string(), PlayerJson::from(1u32));
                    st.insert("discount_claimed".into(), PlayerJson::Object(dsc));
                } else if m.ends_with(".receiveRechargeReward") {
                    let mut rc = obj_nested(&st, "recharge_claimed");
                    let dk = rid.to_string();
                    let mut arr = rc
                        .get(&dk)
                        .and_then(PlayerJson::as_array)
                        .map(<[PlayerJson]>::to_vec)
                        .unwrap_or_default();
                    arr.push(PlayerJson::from(arg1.max(1)));
                    rc.insert(dk, PlayerJson::Array(arr));
                    st.insert("recharge_claimed".into(), PlayerJson::Object(rc));
                }
                set_sub_obj(p, key, st);
                Ok(grant_triplets(p, &[(2, 0, 200), (1, 0, 100_000), (4, 16_012, 2)], now_ts)?.0)
            })
        }


        _ => None,
    }
}
