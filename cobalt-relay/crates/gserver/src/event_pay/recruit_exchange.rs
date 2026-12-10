//! Recruit, exchange shops, VIP benefits, funds, welfare card-pass tasks, group-buy,
//! forward purchase, halidom collection, cross-guild/clan battle vouchers, active task shop,
//! and rotating exchange/recruit event RPC handlers.

use std::collections::BTreeMap;

use gserver_player::{BagDelta, CurrencyType, JsonValue as PlayerJson, PlayerError};
use gserver_protocol::{RpcRequest, Value};

use crate::bridge::u64_to_amf3;
use crate::player_rpcs::{
    arg_val, parse_optional_nonneg_u32, parse_optional_positive_u32, parse_optional_positive_u64,
    rpc_err, rpc_ok, rpc_ok_str, val_as_i64_loose, vmap, RpcCtx, RpcResult,
};

use super::helpers::{
    get_sub_obj, grant_triplets, lookup_active_task_shop_gift, lookup_active_task_shop_ware,
    lookup_recharge_current_row, mutate_grant, mutate_voucher, nested_amf_ref, nested_ref,
    obj_bool, obj_nested, obj_u64, set_sub_obj, sub_obj_ref, triplets_to_amf3, with_sub_obj_mut,
    Triplet, ACTIVE_TASK_SHOP_GIFTS, RECHARGE_CURRENT_ROWS, TM_RECHARGE_CURRENT_ROWS,
};
use super::instant_buy::{
    fulfill_active_task_shop_gift, fulfill_battle_pass_charge, fulfill_cg_clan_battle_charge,
    fulfill_cross_guild_war_charge, fulfill_cross_rob_grain_charge, fulfill_halidom_card_charge,
    fulfill_multiple_funds_charge,
};

pub(super) fn try_handle_recruit_exchange_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    match m {
        "multipleFunds.getInfo" => {
            let fund_type = match parse_optional_positive_u32(arg_val(req, 0), "invalid_fund_type")
            {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=4).contains(&fund_type) {
                return rpc_err("invalid_fund_type");
            }
            ctx.read_profile(|p| {
                let mf = sub_obj_ref(p, "multiple_funds");
                Value::map((1..=6u32).map(|stage| {
                    (
                        stage.to_string(),
                        vmap!(
                            "is_recharge" => obj_u64(mf, &format!("{fund_type}_{stage}_recharged"), 0) as i32,
                            "va_free_info" => nested_amf_ref(mf, &format!("{fund_type}_{stage}_free")),
                            "va_recharge_info" => nested_amf_ref(mf, &format!("{fund_type}_{stage}_rech")),
                        ),
                    )
                }))
            })
        }

        // ====================================================================
        // Card Passes (`[tm]activityWeekly.*`, `[tm]activityMonthly.*`, `[tm]activityBeauty.*`)
        // ====================================================================
        "activityWeekly.recTaskReward"
        | "activityMonthly.recTaskReward"
        | "activityBeauty.recTaskReward" => {
            let id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_task_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=10).contains(&id) {
                return rpc_err("invalid_task_id");
            }
            let (sk, coin_pt, pill_tid) = match m {
                "activityWeekly.recTaskReward" => ("act_weekly", 73u32, 22_102u32),
                "activityMonthly.recTaskReward" => ("act_monthly", 74u32, 22_202u32),
                _ => ("act_beauty", 90u32, 16_012u32),
            };
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, sk);
                let mut vt = obj_nested(&st, "vaTask");
                let k = id.to_string();
                if obj_bool(&vt, &k, false) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                vt.insert(k, PlayerJson::Bool(true));
                st.insert("vaTask".into(), PlayerJson::Object(vt));
                set_sub_obj(p, sk, st);
                Ok(grant_triplets(p, &[(coin_pt, 0, 10), (4, pill_tid, 1)], now_ts)?.0)
            })
        }

        "activityWeekly.recScoreReward"
        | "activityMonthly.recScoreReward"
        | "activityBeauty.recScoreReward" => {
            let id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_score_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=15).contains(&id) {
                return rpc_err("invalid_score_id");
            }
            let sk = match m {
                "activityWeekly.recScoreReward" => "act_weekly",
                "activityMonthly.recScoreReward" => "act_monthly",
                _ => "act_beauty",
            };
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, sk);
                if obj_u64(&st, "recharge", 0) == 0 {
                    return Err(PlayerError::InvalidParameter("pass_not_recharged".into()));
                }
                if obj_u64(&st, "score", 0) < u64::from(id) * 10 {
                    return Err(PlayerError::InvalidParameter("score_not_enough".into()));
                }
                let mut vs = obj_nested(&st, "vaScore");
                let k = id.to_string();
                if obj_bool(&vs, &k, false) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                vs.insert(k, PlayerJson::Bool(true));
                st.insert("vaScore".into(), PlayerJson::Object(vs));
                set_sub_obj(p, sk, st);
                let rw: &[Triplet] = match id {
                    1 => &[(2, 0, 150)],
                    2 => &[(4, 16_012, 2)],
                    _ => &[(4, 28_002, 2)],
                };
                Ok(grant_triplets(p, rw, now_ts)?.0)
            })
        }

        "activityWeekly.oneKeyRec" | "activityMonthly.oneKeyRec" | "activityBeauty.oneKeyRec" => {
            let (sk, coin_pt) = match m {
                "activityWeekly.oneKeyRec" => ("act_weekly", 73u32),
                "activityMonthly.oneKeyRec" => ("act_monthly", 74u32),
                _ => ("act_beauty", 90u32),
            };
            ctx.mutate_sync_ok(|p| {
                let mut delta = BagDelta::new();
                let mut st = get_sub_obj(p, sk);
                let mut vt = obj_nested(&st, "vaTask");
                let mut rw = Vec::new();
                for id in 1..=3u32 {
                    let k = id.to_string();
                    if !obj_bool(&vt, &k, false) {
                        vt.insert(k, PlayerJson::Bool(true));
                        rw.push((coin_pt, 0, 10));
                        rw.push((4, 22_102, 1));
                    }
                }
                st.insert("vaTask".into(), PlayerJson::Object(vt));
                set_sub_obj(p, sk, st);
                if !rw.is_empty() {
                    delta.merge(grant_triplets(p, &rw, now_ts)?.0);
                }
                let mut st2 = get_sub_obj(p, sk);
                if obj_u64(&st2, "recharge", 0) == 1 {
                    let sc = obj_u64(&st2, "score", 0);
                    let mut vs = obj_nested(&st2, "vaScore");
                    let mut srw = Vec::new();
                    for id in 1..=3u32 {
                        let k = id.to_string();
                        if sc >= u64::from(id) * 10 && !obj_bool(&vs, &k, false) {
                            vs.insert(k, PlayerJson::Bool(true));
                            srw.push((2, 0, 100));
                        }
                    }
                    st2.insert("vaScore".into(), PlayerJson::Object(vs));
                    set_sub_obj(p, sk, st2);
                    if !srw.is_empty() {
                        delta.merge(grant_triplets(p, &srw, now_ts)?.0);
                    }
                }
                Ok(delta)
            })
        }

        // ====================================================================
        // VIP Benefits, Growth & Funds
        // ====================================================================
        "vipBenefit.makeDailyBenefit" | "vipBenefit.makeWeeklyBenefit" => {
            let vip_req = match parse_optional_nonneg_u32(arg_val(req, 0), "invalid_vip_level") {
                Ok(opt) => opt.unwrap_or(0),
                Err(code) => return rpc_err(code),
            };
            if vip_req > 16 {
                return rpc_err("invalid_vip_level");
            }
            let is_daily = m == "vipBenefit.makeDailyBenefit";
            ctx.mutate_sync_ok(|p| {
                if p.vip < vip_req {
                    return Err(PlayerError::InvalidParameter("vip_too_low".into()));
                }
                let day_bucket = now_ts / 86_400;
                let week_bucket = (day_bucket + 3) / 7;
                let mut vb = get_sub_obj(p, "vip_benefit");
                let arr_key = if is_daily { "daily" } else { "weekly" };
                let same_period = if is_daily {
                    obj_u64(&vb, "day_bucket", u64::MAX) == day_bucket
                } else {
                    obj_u64(&vb, "week_bucket", u64::MAX) == week_bucket
                };
                let mut arr = if same_period {
                    vb.get(arr_key)
                        .and_then(PlayerJson::as_array)
                        .map(<[PlayerJson]>::to_vec)
                        .unwrap_or_default()
                } else {
                    Vec::new()
                };
                if arr.iter().any(|v| v.as_u64() == Some(u64::from(vip_req))) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                arr.push(PlayerJson::from(vip_req));
                if is_daily {
                    vb.insert("day_bucket".into(), PlayerJson::from(day_bucket));
                } else {
                    vb.insert("week_bucket".into(), PlayerJson::from(week_bucket));
                }
                vb.insert(arr_key.into(), PlayerJson::Array(arr));
                set_sub_obj(p, "vip_benefit", vb);
                let mut rw = vec![(1u32, 0u32, u64::from(vip_req + 1) * 10_000)];
                if vip_req >= 1 {
                    rw.push((4, 16_001, u64::from(vip_req.min(10))));
                }
                Ok(grant_triplets(p, &rw, now_ts)?.0)
            })
        }

        "weekGift.buy" => {
            let id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_gift_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=13).contains(&id) {
                return rpc_err("invalid_gift_id");
            }
            let (cost_gold, rw): (u64, &[Triplet]) = match id {
                1 => (100, &[(1, 0, 200_000)]),
                2 => (125, &[(4, 22_202, 5)]),
                3 => (125, &[(4, 22_102, 5)]),
                4 => (240, &[(4, 17_004, 5)]),
                _ => (320, &[(4, 10_204, 20)]),
            };
            ctx.mutate_sync_ok(|p| {
                p.consume_currency(CurrencyType::Gold, cost_gold, now_ts)?;
                let (d, _) = grant_triplets(p, rw, now_ts)?;
                let week_bucket = (now_ts / 86_400 + 3) / 7;
                let mut vb = get_sub_obj(p, "vip_benefit");
                let mut bi = if obj_u64(&vb, "week_gift_bucket", u64::MAX) == week_bucket {
                    obj_nested(&vb, "week_gift_buy")
                } else {
                    BTreeMap::new()
                };
                let k = id.to_string();
                bi.insert(k.clone(), PlayerJson::from(obj_u64(&bi, &k, 0) + 1));
                vb.insert("week_gift_bucket".into(), PlayerJson::from(week_bucket));
                vb.insert("week_gift_buy".into(), PlayerJson::Object(bi));
                set_sub_obj(p, "vip_benefit", vb);
                Ok(d)
            })
        }

        "growUp.make" => {
            let req_lv = match parse_optional_positive_u32(arg_val(req, 0), "invalid_level") {
                Ok(opt) => opt.unwrap_or(7),
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_ok(|p| {
                if p.level < req_lv {
                    return Err(PlayerError::InvalidParameter("level_not_enough".into()));
                }
                let mut gu = get_sub_obj(p, "grow_up");
                let mut arr = gu
                    .get("claimed")
                    .and_then(PlayerJson::as_array)
                    .map(<[PlayerJson]>::to_vec)
                    .unwrap_or_default();
                if arr.iter().any(|v| v.as_u64() == Some(u64::from(req_lv))) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                arr.push(PlayerJson::from(req_lv));
                gu.insert("claimed".into(), PlayerJson::Array(arr));
                set_sub_obj(p, "grow_up", gu);
                Ok(grant_triplets(p, &[(2, 0, 150), (1, 0, 50_000), (4, 22_102, 2)], now_ts)?.0)
            })
        }

        "growth.buy" => ctx.mutate_sync_user(
            |p| {
                if p.vip < 3 {
                    return Err(PlayerError::InvalidParameter("vip_too_low".into()));
                }
                let mut gr = get_sub_obj(p, "growth_fund");
                if obj_u64(&gr, "is_buy", 0) == 1 {
                    return Err(PlayerError::InvalidParameter("already_bought".into()));
                }
                p.consume_currency(CurrencyType::Gold, 500, now_ts)?;
                gr.insert("is_buy".into(), PlayerJson::from(1u32));
                set_sub_obj(p, "growth_fund", gr);
                Ok(())
            },
            |_, ()| Value::Int(501),
        ),

        "growth.receiveReward" => {
            let rtype = match parse_optional_nonneg_u32(arg_val(req, 0), "invalid_reward_type") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if rtype > 2 {
                return rpc_err("invalid_reward_type");
            }
            let id = match parse_optional_positive_u32(arg_val(req, 1), "invalid_reward_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_ok(|p| {
                let mut gr = get_sub_obj(p, "growth_fund");
                let k = id.to_string();
                let delta = if rtype == 1 {
                    if obj_u64(&gr, "is_buy", 0) == 0 {
                        return Err(PlayerError::InvalidParameter("growth_not_bought".into()));
                    }
                    let mut vg = obj_nested(&gr, "va_gold");
                    if obj_u64(&vg, &k, 0) == 1 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    let gold_rw = match id {
                        1 => 500,
                        2 | 3 => 1_000,
                        4 | 5 => 1_500,
                        _ => 2_000,
                    };
                    p.grant_currency(CurrencyType::Gold, gold_rw, now_ts);
                    vg.insert(k, PlayerJson::from(1u32));
                    gr.insert("va_gold".into(), PlayerJson::Object(vg));
                    BagDelta::new()
                } else {
                    let mut vb = obj_nested(&gr, "va_benefit");
                    if obj_u64(&vb, &k, 0) == 1 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    let (d, _) = grant_triplets(p, &[(2, 0, 200), (4, 22_102, 5)], now_ts)?;
                    vb.insert(k, PlayerJson::from(1u32));
                    gr.insert("va_benefit".into(), PlayerJson::Object(vb));
                    d
                };
                set_sub_obj(p, "growth_fund", gr);
                Ok(delta)
            })
        }

        "firstWeek.recReward" => {
            let day_arg = arg_val(req, 1).or_else(|| arg_val(req, 0));
            let day = match parse_optional_positive_u32(day_arg, "invalid_day") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=7).contains(&day) {
                return rpc_err("invalid_day");
            }
            ctx.mutate_sync_ok(|p| {
                let mut fw = get_sub_obj(p, "first_week");
                let mut vr = obj_nested(&fw, "va_reward");
                let k = day.to_string();
                if obj_u64(&vr, &k, 0) > 0 {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                vr.insert(k, PlayerJson::from(now_ts));
                fw.insert("va_reward".into(), PlayerJson::Object(vr));
                fw.insert("reward_time".into(), PlayerJson::from(now_ts));
                set_sub_obj(p, "first_week", fw);
                Ok(grant_triplets(p, &[(4, 28_002, 2), (4, 16_001, 10)], now_ts)?.0)
            })
        }

        "activityMonthFund.recReward" => {
            let day = match parse_optional_positive_u32(arg_val(req, 0), "invalid_day") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            let reward_id = match parse_optional_positive_u32(arg_val(req, 1), "invalid_reward_id")
            {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=2).contains(&reward_id) {
                return rpc_err("invalid_reward_id");
            }
            ctx.mutate_sync_ok(|p| {
                let mut mf = get_sub_obj(p, "month_fund");
                let mut va_rec = obj_nested(&mf, "va_rec_info");
                let rk = reward_id.to_string();
                let mut sub = obj_nested(&va_rec, &rk);
                let dk = day.to_string();
                if sub.contains_key(&dk) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                sub.insert(dk, PlayerJson::from(day));
                va_rec.insert(rk, PlayerJson::Object(sub));
                mf.insert("va_rec_info".into(), PlayerJson::Object(va_rec));
                set_sub_obj(p, "month_fund", mf);
                let rw: &[Triplet] = if reward_id == 1 {
                    &[(2, 0, 100), (4, 22_102, 2)]
                } else {
                    &[(2, 0, 300), (4, 16_012, 2)]
                };
                Ok(grant_triplets(p, rw, now_ts)?.0)
            })
        }

        "activityMonthFund.recAllReward" => ctx.mutate_sync_ok(|p| {
            let mut mf = get_sub_obj(p, "month_fund");
            if obj_u64(&mf, "box_reward", 0) > 0 {
                return Err(PlayerError::InvalidParameter("already_claimed".into()));
            }
            mf.insert("box_reward".into(), PlayerJson::from(now_ts));
            set_sub_obj(p, "month_fund", mf);
            Ok(grant_triplets(p, &[(2, 0, 500), (4, 28_002, 2)], now_ts)?.0)
        }),

        "activityWeekFund.fetchReward" | "activityWeekFund.fetchAllReward" => {
            let ftype = match parse_optional_positive_u32(arg_val(req, 0), "invalid_fund_type") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=3).contains(&ftype) {
                return rpc_err("invalid_fund_type");
            }
            let day = match parse_optional_positive_u32(arg_val(req, 1), "invalid_day") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=7).contains(&day) {
                return rpc_err("invalid_day");
            }
            let is_box = m == "activityWeekFund.fetchAllReward";
            ctx.mutate_sync_ok(|p| {
                let mut wf = get_sub_obj(p, "week_fund");
                if is_box {
                    if obj_u64(&wf, "all_reward", 0) > 0 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    wf.insert("all_reward".into(), PlayerJson::from(1u32));
                } else {
                    let mut vr = obj_nested(&wf, "va_reward");
                    let tk = ftype.to_string();
                    let mut sub = obj_nested(&vr, &tk);
                    let dk = day.to_string();
                    if sub.contains_key(&dk) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    sub.insert(dk, PlayerJson::from(1u32));
                    vr.insert(tk, PlayerJson::Object(sub));
                    wf.insert("va_reward".into(), PlayerJson::Object(vr));
                }
                set_sub_obj(p, "week_fund", wf);
                Ok(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0)
            })
        }

        "activityRechargeFund.recieveReward" => {
            let id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_reward_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=3).contains(&id) {
                return rpc_err("invalid_reward_id");
            }
            ctx.mutate_sync_user(
                |p| {
                    let mut rf = get_sub_obj(p, "recharge_fund");
                    let mut vr = obj_nested(&rf, "va_receive");
                    let k = id.to_string();
                    let cur = obj_u64(&vr, &k, 0);
                    if cur >= 10 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    vr.insert(k, PlayerJson::from(cur + 1));
                    rf.insert("va_receive".into(), PlayerJson::Object(vr));
                    set_sub_obj(p, "recharge_fund", rf);
                    let gold_rw = match id {
                        1 => 100,
                        2 => 300,
                        _ => 800,
                    };
                    p.grant_currency(CurrencyType::Gold, gold_rw, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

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
                    let mut dc = get_sub_obj(p, "festival_discount");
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
                    let mut dc = get_sub_obj(p, "festival_discount");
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
                let rw: &[Triplet] = match req_consume {
                    0..=200 => &[(4, 22_102, 2), (1, 0, 100_000)],
                    201..=500 => &[(4, 16_012, 2), (1, 0, 200_000)],
                    501..=1_000 => &[(4, 17_004, 5), (4, 22_202, 3)],
                    1_001..=3_000 => &[(4, 28_002, 2), (4, 10_204, 30)],
                    _ => &[(4, 27_501, 1), (4, 15_005, 500)],
                };
                Ok(grant_triplets(p, rw, now_ts)?.0)
            })
        }

        "recharge.recieveReward" | "activityRecharge2.recieveReward" => {
            let req_rmb =
                match parse_optional_positive_u64(arg_val(req, 0), "invalid_recharge_tier") {
                    Ok(opt) => opt.unwrap_or(6),
                    Err(code) => return rpc_err(code),
                };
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
                let rw: &[Triplet] = match req_rmb {
                    0..=6 => &[(2, 0, 100), (4, 22_102, 2)],
                    7..=30 => &[(2, 0, 300), (4, 16_012, 3)],
                    31..=98 => &[(2, 0, 888), (4, 28_002, 2)],
                    99..=328 => &[(2, 0, 1_888), (4, 27_501, 1)],
                    _ => &[(2, 0, 3_888), (4, 28_006, 1)],
                };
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
            ctx.mutate_sync_ok(|p| {
                let mut single = get_sub_obj(p, "act_single_recharge");
                let k = req_rmb.to_string();
                let mut sub = obj_nested(&single, &k);
                let (max_num, now_num) = (obj_u64(&sub, "max_num", 0), obj_u64(&sub, "now_num", 0));
                if now_num >= max_num {
                    return Err(PlayerError::InvalidParameter(
                        "single_recharge_not_available".into(),
                    ));
                }
                sub.insert("now_num".into(), PlayerJson::from(now_num + 1));
                single.insert(k, PlayerJson::Object(sub));
                set_sub_obj(p, "act_single_recharge", single);
                let rw: &[Triplet] = match req_rmb {
                    0..=6 => &[(2, 0, 100), (4, 16_012, 2)],
                    7..=30 => &[(2, 0, 300), (4, 22_102, 5)],
                    _ => &[(2, 0, 888), (4, 28_002, 2)],
                };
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

        "activityActiveTaskShop.useVoucher" => {
            let gid = match parse_optional_positive_u32(arg_val(req, 0), "invalid_gift_id") {
                Ok(opt) => opt.unwrap_or(2),
                Err(code) => return rpc_err(code),
            };
            if !(2..=5).contains(&gid) {
                return rpc_err("invalid_gift_id");
            }
            let &(_, _, vip_exp, _, rw) =
                lookup_active_task_shop_gift(gid).unwrap_or(&ACTIVE_TASK_SHOP_GIFTS[1]);
            mutate_voucher(ctx, &[19_901, 19_902], vip_exp, |p| {
                fulfill_active_task_shop_gift(p, gid, rw, vip_exp, is_tm, now_ts)
            })
        }

        "activityBattlePass.recvReward" => {
            let id = match parse_optional_positive_u32(req.args.first(), "invalid_reward_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=100).contains(&id) {
                return rpc_err("invalid_reward_id");
            }
            ctx.mutate_sync_ok(|p| {
                let mut bp = get_sub_obj(p, "battle_pass");
                let (pass_id, pass_score) =
                    (obj_u64(&bp, "pass_id", 0), obj_u64(&bp, "pass_score", 500));
                if pass_score < u64::from(id) * 100 {
                    return Err(PlayerError::InvalidParameter("not enough".into()));
                }
                let mut pi = obj_nested(&bp, "pass_info");
                let k = id.to_string();
                let mut cell = obj_nested(&pi, &k);
                let (normal_done, high_done) = (
                    obj_bool(&cell, "normal", false),
                    obj_bool(&cell, "high", false),
                );
                if normal_done && (pass_id == 0 || high_done) {
                    return Err(PlayerError::InvalidParameter("have received".into()));
                }
                let mut rw = Vec::new();
                if !normal_done {
                    cell.insert("normal".into(), PlayerJson::Bool(true));
                    rw.push(match id {
                        1 => (2, 0, 100),
                        2 => (4, 22_102, 2),
                        3 => (4, 16_012, 2),
                        4 => (2, 0, 200),
                        _ => (4, 28_002, 2),
                    });
                }
                if pass_id > 0 && !high_done {
                    cell.insert("high".into(), PlayerJson::Bool(true));
                    rw.push((2, 0, 300));
                }
                pi.insert(k, PlayerJson::Object(cell));
                bp.insert("pass_info".into(), PlayerJson::Object(pi));
                set_sub_obj(p, "battle_pass", bp);
                Ok(grant_triplets(p, &rw, now_ts)?.0)
            })
        }

        "activityBattlePass.useVoucher" => {
            let prod_id = match parse_optional_positive_u32(req.args.first(), "invalid_product_id")
            {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            mutate_voucher(ctx, &[19_901, 19_902], 600, |p| {
                fulfill_battle_pass_charge(p, prod_id, &[(2, 0, 600), (4, 16_012, 5)], 600, now_ts)
            })
        }

        "crossGuildWar.useVoucher" => {
            let buy_id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_buy_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=3).contains(&buy_id) {
                return rpc_err("invalid_buy_id");
            }
            let fallback = if is_tm {
                &TM_RECHARGE_CURRENT_ROWS[0]
            } else {
                &RECHARGE_CURRENT_ROWS[0]
            };
            let &(prod_id, vip_exp, rw) =
                lookup_recharge_current_row(buy_id, is_tm).unwrap_or(fallback);
            mutate_voucher(ctx, &[19_901, 19_902], vip_exp, |p| {
                fulfill_cross_guild_war_charge(p, prod_id, rw, vip_exp, is_tm, now_ts)
            })
        }

        "activityLimit.addNum" => {
            let tid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let add = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u64;
            ctx.mutate_quiet(|p| {
                let mut st = get_sub_obj(p, "act_limit");
                let mut prog = obj_nested(&st, "progress");
                let k = tid.to_string();
                prog.insert(
                    k.clone(),
                    PlayerJson::from(obj_u64(&prog, &k, 0).saturating_add(add)),
                );
                st.insert("progress".into(), PlayerJson::Object(prog));
                set_sub_obj(p, "act_limit", st);
                Ok(Value::String("ok".into()))
            })
        }

        "friend.requestFriend"
        | "friend.applyFriend"
        | "friend.requestFriendByName"
        | "friend.addFriend"
        | "friend.loveFriend"
        | "friend.delFriend"
        | "friend.refuseFriend"
        | "friend.addBlack"
        | "friend.blackFriend"
        | "friend.delBlack"
        | "friend.sendMsg" => {
            let target_uid = req.args.first().and_then(Value::as_i64).unwrap_or(0).max(0) as u64;
            if target_uid > 0 {
                let is_add = matches!(
                    m,
                    "friend.addFriend"
                        | "friend.requestFriend"
                        | "friend.applyFriend"
                        | "friend.loveFriend"
                );
                let is_del = matches!(
                    m,
                    "friend.delFriend" | "friend.addBlack" | "friend.blackFriend"
                );
                if is_add || is_del {
                    let target_key = target_uid.to_string();
                    let needs_write = ctx.store.get_player(uid).is_some_and(|p| {
                        let has = nested_ref(sub_obj_ref(p, "friends_state"), "friends")
                            .contains_key(&target_key);
                        if is_add {
                            !has
                        } else {
                            has
                        }
                    });
                    if needs_write {
                        let _ = ctx.store.mutate_player(uid, now_ts, |p| {
                            with_sub_obj_mut(p, "friends_state", |fobj| {
                                let entry = fobj
                                    .entry("friends".into())
                                    .or_insert_with(PlayerJson::empty_object);
                                if entry.as_object().is_none() {
                                    *entry = PlayerJson::empty_object();
                                }
                                let list = entry.as_object_mut().expect("object");
                                if is_add {
                                    list.insert(target_key, PlayerJson::from(1u32));
                                } else {
                                    list.remove(&target_key);
                                }
                            });
                            Ok(())
                        });
                    }
                }
            }
            if matches!(m, "friend.addFriend" | "friend.sendMsg") {
                rpc_ok(vmap!("ret" => "ok"))
            } else {
                rpc_ok_str()
            }
        }

        "friendEnergy.presentEnergy" | "friendEnergy.presentEnergyForList" => {
            rpc_ok(vmap!("ret" => "ok"))
        }

        "friendEnergy.receiveEnergy" => ctx.mutate_sync_user(
            |p| {
                p.grant_currency(CurrencyType::Energy, 10, now_ts);
                Ok(())
            },
            |_, ()| Value::String("ok".into()),
        ),

        "friendEnergy.oneKeyReceiveAndPresent" => ctx.mutate_sync_user(
            |p| {
                p.grant_currency(CurrencyType::Energy, 10, now_ts);
                Ok(())
            },
            |_, ()| Value::empty_array(),
        ),

        "juBaoPen.recieveReward" => {
            let rtype = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let day = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "ju_bao_pen");
                let mut vr = obj_nested(&st, "va_reward");
                let tk = rtype.to_string();
                let mut arr = vr
                    .get(&tk)
                    .and_then(PlayerJson::as_array)
                    .map(<[PlayerJson]>::to_vec)
                    .unwrap_or_default();
                if arr.iter().any(|x| x.as_u64() == Some(u64::from(day))) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                arr.push(PlayerJson::from(day));
                vr.insert(tk, PlayerJson::Array(arr));
                st.insert("va_reward".into(), PlayerJson::Object(vr));
                set_sub_obj(p, "ju_bao_pen", st);
                Ok(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0)
            })
        }

        "timeLimitRecharge.recieveReward" => {
            let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "time_limit_recharge");
                let mut ri = obj_nested(&st, "recieve_info");
                let k = rid.to_string();
                ri.insert(k.clone(), PlayerJson::from(obj_u64(&ri, &k, 0) + 1));
                st.insert("recieve_info".into(), PlayerJson::Object(ri));
                set_sub_obj(p, "time_limit_recharge", st);
                Ok(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0)
            })
        }

        "activityRechargeCustomize.chooseRewardGift" => {
            let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let sel_val = req.args.get(1).cloned().unwrap_or_else(Value::empty_array);
            ctx.mutate_quiet(|p| {
                let mut st = get_sub_obj(p, "act_recharge_customize");
                let mut rw_info = obj_nested(&st, "reward_info");
                let mut sub = BTreeMap::new();
                for idx in 1..=16u32 {
                    let sk = idx.to_string();
                    let opt_v = sel_val.get_field(&sk).or_else(|| {
                        if let Value::Array { dense, .. } = &sel_val {
                            dense.get((idx - 1) as usize)
                        } else {
                            None
                        }
                    });
                    if let Some(n) = opt_v.and_then(val_as_i64_loose) {
                        sub.insert(sk, PlayerJson::from(n.max(0) as u64));
                    }
                }
                rw_info.insert(rid.to_string(), PlayerJson::Object(sub));
                st.insert("reward_info".into(), PlayerJson::Object(rw_info));
                set_sub_obj(p, "act_recharge_customize", st);
                Ok(Value::String("ok".into()))
            })
        }

        "activityRechargeCustomize.receiveReward" => {
            let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "act_recharge_customize");
                let mut gi = obj_nested(&st, "get_info");
                let mut ni = obj_nested(&st, "num_info");
                let k = rid.to_string();
                let avail = obj_u64(&gi, &k, 0);
                if avail > 0 {
                    gi.insert(k.clone(), PlayerJson::from(avail - 1));
                }
                ni.insert(k.clone(), PlayerJson::from(obj_u64(&ni, &k, 0) + 1));
                st.insert("get_info".into(), PlayerJson::Object(gi));
                st.insert("num_info".into(), PlayerJson::Object(ni));
                set_sub_obj(p, "act_recharge_customize", st);
                Ok(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0)
            })
        }

        "activityTimeLimitGift.receiveReward" => {
            let cfg_idx = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let rech_idx = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_time_limit_gift");
                    let mut slots = obj_nested(&st, "slots");
                    let sk = format!("{cfg_idx}_{rech_idx}");
                    let mut slot = obj_nested(&slots, &sk);
                    if obj_u64(&slot, "recv_time", 0) > 0 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    slot.insert("recv_time".into(), PlayerJson::from(now_ts));
                    slots.insert(sk, PlayerJson::Object(slot));
                    st.insert("slots".into(), PlayerJson::Object(slots));
                    set_sub_obj(p, "act_time_limit_gift", st);
                    Ok((
                        grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0,
                        (),
                    ))
                },
                |_, ()| vmap!("ret" => "ok"),
            )
        }

        "activityForwardPurchase.useVoucher" => {
            let item_id = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let pay_id = req.args.get(2).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "act_forward_purchase");
                let mut va_buy = obj_nested(&st, "va_buy");
                let tk = item_id.to_string();
                let pk = pay_id.to_string();
                let mut sub = obj_nested(&va_buy, &tk);
                sub.insert(pk.clone(), PlayerJson::from(obj_u64(&sub, &pk, 0) + 1));
                va_buy.insert(tk, PlayerJson::Object(sub));
                st.insert("va_buy".into(), PlayerJson::Object(va_buy));
                set_sub_obj(p, "act_forward_purchase", st);
                Ok(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0)
            })
        }

        "activityAllServerGift.recvFreeReward"
        | "activityAllServerGift.recvAllBuyReward"
        | "activityAllServerGift.recvAllBuyLimitReward"
        | "activityAllServerGift.recvTaskReward"
        | "activityAllServerGift.oneKeyRecvTaskReward"
        | "activityAllServerGift.userVoucher" => {
            let a0 = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let a1 = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "act_all_server_gift");
                match m {
                    "activityAllServerGift.recvFreeReward" => {
                        let mut f = obj_nested(&st, "free");
                        f.insert(a0.to_string(), PlayerJson::from(1u32));
                        st.insert("free".into(), PlayerJson::Object(f));
                    }
                    "activityAllServerGift.recvAllBuyReward" => {
                        st.insert("all_buy_reward".into(), PlayerJson::Bool(true));
                    }
                    "activityAllServerGift.recvAllBuyLimitReward" => {
                        st.insert("all_buy_limit_reward".into(), PlayerJson::Bool(true));
                    }
                    "activityAllServerGift.userVoucher" => {
                        let mut b = obj_nested(&st, "buy");
                        let dk = a0.to_string();
                        b.insert(dk.clone(), PlayerJson::from(obj_u64(&b, &dk, 0) + 1));
                        st.insert("buy".into(), PlayerJson::Object(b));
                    }
                    "activityAllServerGift.oneKeyRecvTaskReward" => {
                        let mut t = obj_nested(&st, "task");
                        let mut sub = obj_nested(&t, &a0.to_string());
                        for tid in 1..=10u32 {
                            sub.insert(tid.to_string(), PlayerJson::from(1u32));
                        }
                        t.insert(a0.to_string(), PlayerJson::Object(sub));
                        st.insert("task".into(), PlayerJson::Object(t));
                    }
                    _ => {
                        let mut t = obj_nested(&st, "task");
                        let mut sub = obj_nested(&t, &a0.to_string());
                        sub.insert(a1.to_string(), PlayerJson::from(1u32));
                        t.insert(a0.to_string(), PlayerJson::Object(sub));
                        st.insert("task".into(), PlayerJson::Object(t));
                    }
                }
                set_sub_obj(p, "act_all_server_gift", st);
                Ok(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0)
            })
        }

        "halidomCollection.equipHalidom"
        | "halidomCollection.unloadHalidom"
        | "halidomCollection.recvReward"
        | "halidomCollection.recvCardDailyReward"
        | "halidomCollection.quickRecvReward"
        | "halidomCollection.useVoucher" => {
            if m == "halidomCollection.useVoucher" {
                return mutate_voucher(ctx, &[19_901, 19_902], 880, |p| {
                    fulfill_halidom_card_charge(p, 880, now_ts)
                });
            }
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "halidom_idle");
                    if m == "halidomCollection.recvCardDailyReward" {
                        st.insert("card_daily_reward".into(), PlayerJson::Bool(true));
                    } else if m == "halidomCollection.quickRecvReward" {
                        let fr = obj_u64(&st, "fast_recv", 1);
                        st.insert("fast_recv".into(), PlayerJson::from(fr.saturating_sub(1)));
                    }
                    st.insert("last_recv_time".into(), PlayerJson::from(now_ts));
                    set_sub_obj(p, "halidom_idle", st);
                    Ok((grant_triplets(p, &[(4, 19_238, 200), (2, 0, 100)], now_ts)?.0, ()))
                },
                |_, ()| {
                    if matches!(m, "halidomCollection.recvReward" | "halidomCollection.quickRecvReward") {
                        vmap!("ret" => "ok", "last_recv_time" => u64_to_amf3(now_ts), "reward" => triplets_to_amf3(&[(4, 19_238, 200), (2, 0, 100)]))
                    } else {
                        Value::String("ok".into())
                    }
                },
            )
        }

        "crossServerRobGrain.recvWeeklyCardDailyReward"
        | "crossServerRobGrain.useVoucher"
        | "crossServerRobGrain.useVoucherByWeeklyCard" => {
            if matches!(
                m,
                "crossServerRobGrain.useVoucher" | "crossServerRobGrain.useVoucherByWeeklyCard"
            ) {
                let item_id = if m == "crossServerRobGrain.useVoucherByWeeklyCard" {
                    30
                } else {
                    req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32
                };
                return mutate_voucher(ctx, &[19_901, 19_902], 300, |p| {
                    fulfill_cross_rob_grain_charge(p, item_id, &[(2, 0, 300)], 300, is_tm, now_ts)
                });
            }
            ctx.mutate_sync_ok(|p| {
                let day_bucket = now_ts / 86_400;
                let mut st = get_sub_obj(p, "cross_rob_grain");
                if obj_u64(&st, "card_daily_day_bucket", u64::MAX) == day_bucket {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                st.insert("card_daily_day_bucket".into(), PlayerJson::from(day_bucket));
                st.insert("card_daily_reward".into(), PlayerJson::Bool(true));
                set_sub_obj(p, "cross_rob_grain", st);
                Ok(grant_triplets(p, &[(2, 0, 150)], now_ts)?.0)
            })
        }

        "CGClanBattle.receiveScoreReward"
        | "CGClanBattle.useVoucher"
        | "CGClanBattle.getRank"
        | "CGClanBattle.getScoreRankAll"
        | "CGClanBattle.getOpponentMemberInfo"
        | "CGClanBattle.getTopMvp"
        | "CGClanBattle.getGuildInfo" => match m {
            "CGClanBattle.receiveScoreReward" => {
                let box_id = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
                ctx.mutate_sync_ok(|p| {
                    let mut st = get_sub_obj(p, "cg_clan_battle");
                    let mut sr = obj_nested(&st, "scoreReward");
                    sr.insert(box_id.to_string(), PlayerJson::from(1u32));
                    st.insert("scoreReward".into(), PlayerJson::Object(sr));
                    set_sub_obj(p, "cg_clan_battle", st);
                    Ok(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0)
                })
            }
            "CGClanBattle.useVoucher" => {
                let gid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
                mutate_voucher(ctx, &[19_901, 19_902], 300, |p| {
                    fulfill_cg_clan_battle_charge(
                        p,
                        gid,
                        &[(2, 0, 300), (4, 16_012, 3)],
                        300,
                        now_ts,
                    )
                })
            }
            _ => rpc_ok(Value::empty_array()),
        },

        "activitySixYearFund.recReward"
        | "activitySixYearFund.recAllBuyReward"
        | "activityAnniversary6Fund.recReward"
        | "activityAnniversary6Fund.recAllBuyRewrad"
        | "activityAnniversary6Fund.recAllBuyReward" => {
            let ftype = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let day = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let is_all_buy = m.ends_with(".recAllBuyReward") || m.ends_with(".recAllBuyRewrad");
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "six_year_fund");
                if is_all_buy {
                    st.insert("recAllBuyReward".into(), PlayerJson::Bool(true));
                } else {
                    let mut rec = obj_nested(&st, "rewardRecInfo");
                    let tk = ftype.to_string();
                    let mut arr = rec
                        .get(&tk)
                        .and_then(PlayerJson::as_array)
                        .map(<[PlayerJson]>::to_vec)
                        .unwrap_or_default();
                    if !arr.iter().any(|x| x.as_u64() == Some(u64::from(day))) {
                        arr.push(PlayerJson::from(day));
                    }
                    rec.insert(tk, PlayerJson::Array(arr));
                    st.insert("rewardRecInfo".into(), PlayerJson::Object(rec));
                }
                set_sub_obj(p, "six_year_fund", st);
                Ok(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0)
            })
        }

        "activityBusinessman.buyDiscount" => {
            let item_idx = req
                .args
                .first()
                .and_then(Value::as_i64)
                .unwrap_or(1)
                .clamp(1, 12) as u32;
            let num = req
                .args
                .get(1)
                .and_then(Value::as_i64)
                .unwrap_or(1)
                .clamp(1, 99) as u32;
            ctx.mutate_sync(
                |p| {
                    let gold_cost = u64::from(num).saturating_mul(50);
                    p.consume_currency(CurrencyType::Gold, gold_cost, now_ts)?;
                    let mut bm = get_sub_obj(p, "act_businessman");
                    let next_all = obj_u64(&bm, "all_num", 0).saturating_add(u64::from(num));
                    bm.insert("all_num".into(), PlayerJson::from(next_all));
                    let dk = format!("discount_num_{item_idx}");
                    let next_d = obj_u64(&bm, &dk, 0).saturating_add(u64::from(num));
                    bm.insert(dk, PlayerJson::from(next_d));
                    let mut all_slots = [0i32; 12];
                    for (idx, slot) in all_slots.iter_mut().enumerate() {
                        let k = format!("discount_num_{}", idx + 1);
                        *slot = obj_u64(&bm, &k, 0) as i32;
                    }
                    let recharge_id = obj_u64(&bm, "recharge_id", 0) as i32;
                    let schedule_full = obj_u64(&bm, "schedule_full_time", 0);
                    set_sub_obj(p, "act_businessman", bm);
                    let (d, _) = grant_triplets(p, &[(4, 16_012, u64::from(num))], now_ts)?;
                    Ok((d, (next_all, recharge_id, schedule_full, all_slots)))
                },
                |_, (next_all, recharge_id, schedule_full, all_slots)| {
                    let mut m_entries = vec![
                        ("all_num".to_string(), Value::Int(next_all as i32)),
                        ("recharge_id".to_string(), Value::Int(recharge_id)),
                        ("schedule_full_time".to_string(), u64_to_amf3(schedule_full)),
                    ];
                    for (idx, v) in all_slots.into_iter().enumerate() {
                        m_entries.push((format!("discount_num_{}", idx + 1), Value::Int(v)));
                    }
                    Value::map(m_entries)
                },
            )
        }

        "activityRechargeRebate.recieveReward" => {
            let day = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_day_rebate");
                    let mut rec = obj_nested(&st, "received_days");
                    let dk = day.to_string();
                    if obj_u64(&rec, &dk, 0) > 0 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    rec.insert(dk, PlayerJson::from(1u32));
                    st.insert("received_days".into(), PlayerJson::Object(rec));
                    set_sub_obj(p, "act_day_rebate", st);
                    Ok((
                        grant_triplets(p, &[(2, 0, 200), (1, 0, 50_000)], now_ts)?.0,
                        (),
                    ))
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "activityRechargeRebate.getLotteryReward" => ctx.mutate_sync(
            |p| {
                let mut st = get_sub_obj(p, "act_day_rebate");
                let cur = obj_u64(&st, "raffle", 3);
                if cur > 0 {
                    st.insert("raffle".into(), PlayerJson::from(cur - 1));
                }
                set_sub_obj(p, "act_day_rebate", st);
                Ok((grant_triplets(p, &[(2, 0, 100)], now_ts)?.0, ()))
            },
            |_, ()| Value::dense_array(vec![Value::Int(1), Value::Int(100)]),
        ),

        "activitytask.recieveReward"
        | "activitySignInJoy.sign"
        | "activitySignInJoy.addUpSign"
        | "activityAnniversary6SignIn.receiveSignRewards"
        | "activityFestivalReturn.receiveReward"
        | "activitySaveGoldExchange.getReward"
        | "activitySaveGoldExchange.getTaskReward"
        | "activitySevenStar.recReward"
        | "activityBusinessman.receiveAllBenefit"
        | "activityBusinessman.receiveRechargeGold"
        | "activity4YearBonFire.random"
        | "activity4YearBonFire.receiveServerReward"
        | "activityFestivalCeremony.fetchRechargeReward"
        | "activityFestivalCeremony.fetchScoreReward"
        | "activityFestivalCeremony.oneKeyFetchReward"
        | "festivalActivity.receiveReward"
        | "activityDream.receiveReward"
        | "activityDream.useVoucher"
        | "activityHunShiXiLianAct.recvScoreBox"
        | "activityHunShiXiLianAct.recvTaskReward"
        | "activityHunShiXiLianAct.useVoucher"
        | "activityCounsellorXiLian.recvScoreBox"
        | "activityCounsellorXiLian.recvTaskReward"
        | "activityCounsellorXiLian.buyFreeGift"
        | "activityCounsellorXiLian.useVoucher"
        | "activityCounsellorXiLian.recvFundReward"
        | "activityCounsellorXiLian.recvChargeReward"
        | "activityRechargeGiftDraw.receiveDailyBox"
        | "activityRechargeGiftDraw.receiveGiftReward"
        | "activityRechargeGiftDraw.receiveFinalReward"
        | "activityActiveCelebration.recReward"
        | "activityActiveCelebration.recAllReward"
        | "activityActiveCelebration.useVoucher"
        | "activityTopAnimalRecharge.useVoucher" => {
            let arg_id = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let arg1_str = req
                .args
                .get(1)
                .and_then(Value::as_str)
                .map(ToOwned::to_owned);
            let arg2_id = req
                .args
                .get(1)
                .and_then(Value::as_i64)
                .filter(|&v| v > 0)
                .map(|v| v as u32);
            let arg3_id = req
                .args
                .get(2)
                .and_then(Value::as_i64)
                .filter(|&v| v > 0)
                .map(|v| v as u32);
            let prefix = m.split('.').next().unwrap_or(m);
            let is_rep = matches!(
                m,
                "activity4YearBonFire.random"
                    | "activityTopAnimalRecharge.useVoucher"
                    | "activityHunShiXiLianAct.useVoucher"
                    | "activityCounsellorXiLian.useVoucher"
            );
            ctx.mutate_sync(
                |p| {
                    let mut all_rot = get_sub_obj(p, "rotating_event_state");
                    let mut ev = obj_nested(&all_rot, prefix);
                    let ckey = if m == "festivalActivity.receiveReward" {
                        let tname = arg1_str.as_deref().unwrap_or("login");
                        let rid = arg3_id.or(arg2_id).unwrap_or(1);
                        format!("{m}_{arg_id}_{tname}_{rid}")
                    } else if let Some(a2) = arg2_id {
                        if matches!(
                            m,
                            "activityActiveCelebration.recReward"
                                | "activitytask.recieveReward"
                                | "activityHunShiXiLianAct.recvScoreBox"
                                | "activityCounsellorXiLian.recvScoreBox"
                                | "activityCounsellorXiLian.recvFundReward"
                        ) {
                            format!("{m}_{arg_id}_{a2}")
                        } else {
                            format!("{m}_{arg_id}")
                        }
                    } else {
                        format!("{m}_{arg_id}")
                    };
                    if !is_rep && ev.contains_key(&ckey) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    let next = obj_u64(&ev, &ckey, 0).saturating_add(1);
                    ev.insert(ckey.clone(), PlayerJson::from(next));
                    all_rot.insert(prefix.into(), PlayerJson::Object(ev));
                    set_sub_obj(p, "rotating_event_state", all_rot);
                    match m {
                        "activityDream.receiveReward" | "activityDream.useVoucher" => {
                            let mut dr = get_sub_obj(p, "act_dream");
                            dr.insert(
                                "curReward".into(),
                                PlayerJson::from(obj_u64(&dr, "curReward", 1).max(1) + 1),
                            );
                            set_sub_obj(p, "act_dream", dr);
                        }
                        "activityBusinessman.receiveAllBenefit" => {
                            let mut bm = get_sub_obj(p, "act_businessman");
                            let mut va = obj_nested(&bm, "va_all");
                            va.insert(arg_id.to_string(), PlayerJson::Bool(true));
                            bm.insert("va_all".into(), PlayerJson::Object(va));
                            set_sub_obj(p, "act_businessman", bm);
                        }
                        "festivalActivity.receiveReward" => {
                            let mut st = get_sub_obj(p, "act_festival_activity");
                            let gk = arg_id.to_string();
                            let mut grp = obj_nested(&st, &gk);
                            let bname = match arg1_str.as_deref() {
                                Some("recharge") | Some("va_recharge") => "va_recharge",
                                Some("task") | Some("va_task") => "va_task",
                                Some("shop") | Some("va_shop") => "va_shop",
                                _ => "va_login",
                            };
                            let mut sub = obj_nested(&grp, bname);
                            let rid = arg3_id.or(arg2_id).unwrap_or(1);
                            sub.insert(rid.to_string(), PlayerJson::from(1u32));
                            grp.insert(bname.into(), PlayerJson::Object(sub));
                            st.insert(gk, PlayerJson::Object(grp));
                            let mut top_sub = obj_nested(&st, bname);
                            top_sub.insert(rid.to_string(), PlayerJson::from(1u32));
                            st.insert(bname.into(), PlayerJson::Object(top_sub));
                            set_sub_obj(p, "act_festival_activity", st);
                        }
                        "activityRechargeGiftDraw.receiveDailyBox" => {
                            let mut st = get_sub_obj(p, "act_recharge_gift_draw");
                            st.insert("daily_box".into(), PlayerJson::from(2u32));
                            set_sub_obj(p, "act_recharge_gift_draw", st);
                        }
                        "activityRechargeGiftDraw.receiveGiftReward" => {
                            let mut st = get_sub_obj(p, "act_recharge_gift_draw");
                            let mut gl = obj_nested(&st, "gift_list");
                            gl.insert(arg_id.to_string(), PlayerJson::from(3u32));
                            st.insert("gift_list".into(), PlayerJson::Object(gl));
                            set_sub_obj(p, "act_recharge_gift_draw", st);
                        }
                        "activityRechargeGiftDraw.receiveFinalReward" => {
                            let mut st = get_sub_obj(p, "act_recharge_gift_draw");
                            let mut rs = obj_nested(&st, "reward_status");
                            rs.insert(arg_id.to_string(), PlayerJson::from(3u32));
                            st.insert("reward_status".into(), PlayerJson::Object(rs));
                            set_sub_obj(p, "act_recharge_gift_draw", st);
                        }
                        "activityActiveCelebration.recReward"
                        | "activityActiveCelebration.recAllReward" => {
                            let mut st = get_sub_obj(p, "act_active_celebration");
                            let mut fr = obj_nested(&st, "freeReward");
                            let mut rr = obj_nested(&st, "rechargeReward");
                            if m == "activityActiveCelebration.recAllReward" {
                                for id in 1..=10u32 {
                                    fr.insert(id.to_string(), PlayerJson::from(3u32));
                                    rr.insert(id.to_string(), PlayerJson::from(3u32));
                                }
                            } else {
                                let rk = arg2_id.unwrap_or(arg_id).to_string();
                                if arg_id == 2 {
                                    rr.insert(rk, PlayerJson::from(3u32));
                                } else {
                                    fr.insert(rk, PlayerJson::from(3u32));
                                }
                            }
                            st.insert("freeReward".into(), PlayerJson::Object(fr));
                            st.insert("rechargeReward".into(), PlayerJson::Object(rr));
                            set_sub_obj(p, "act_active_celebration", st);
                        }
                        "activityTopAnimalRecharge.useVoucher" => {
                            let mut st = get_sub_obj(p, "act_top_animal_recharge");
                            let mut rc = obj_nested(&st, "recharge");
                            let rk = arg_id.to_string();
                            rc.insert(
                                rk.clone(),
                                PlayerJson::from(obj_u64(&rc, &rk, 0).saturating_add(1)),
                            );
                            st.insert("recharge".into(), PlayerJson::Object(rc));
                            set_sub_obj(p, "act_top_animal_recharge", st);
                        }
                        "activityHunShiXiLianAct.recvScoreBox"
                        | "activityHunShiXiLianAct.recvTaskReward"
                        | "activityHunShiXiLianAct.useVoucher"
                        | "activityCounsellorXiLian.recvScoreBox"
                        | "activityCounsellorXiLian.recvTaskReward"
                        | "activityCounsellorXiLian.buyFreeGift"
                        | "activityCounsellorXiLian.useVoucher"
                        | "activityCounsellorXiLian.recvFundReward"
                        | "activityCounsellorXiLian.recvChargeReward" => {
                            let state_key = if m.starts_with("activityHunShi") {
                                "act_hunshi_xilian"
                            } else {
                                "act_counsellor_xilian"
                            };
                            let mut st = get_sub_obj(p, state_key);
                            if m.ends_with(".recvScoreBox") {
                                let mut sb = obj_nested(&st, "score_box_list");
                                let sk = arg2_id.unwrap_or(arg_id).to_string();
                                sb.insert(sk, PlayerJson::from(1u32));
                                st.insert("score_box_list".into(), PlayerJson::Object(sb));
                            } else if m.ends_with(".recvTaskReward") {
                                let mut tl = obj_nested(&st, "task_list");
                                let mut cell = BTreeMap::new();
                                cell.insert("rate".into(), PlayerJson::from(1u32));
                                cell.insert("status".into(), PlayerJson::from(3u32));
                                tl.insert(arg_id.to_string(), PlayerJson::Object(cell));
                                st.insert("task_list".into(), PlayerJson::Object(tl));
                            } else if m.ends_with(".buyFreeGift") || m.ends_with(".useVoucher") {
                                let mut gl = obj_nested(&st, "gift_list");
                                let gk = arg_id.to_string();
                                gl.insert(
                                    gk.clone(),
                                    PlayerJson::from(obj_u64(&gl, &gk, 0).saturating_add(1)),
                                );
                                st.insert("gift_list".into(), PlayerJson::Object(gl));
                            } else if m.ends_with(".recvFundReward") {
                                let mut fi = obj_nested(&st, "fund_info");
                                let fk = arg_id.to_string();
                                let mut fsub = obj_nested(&fi, &fk);
                                let rk = arg2_id.unwrap_or(1).to_string();
                                fsub.insert(rk, PlayerJson::Bool(true));
                                fi.insert(fk, PlayerJson::Object(fsub));
                                st.insert("fund_info".into(), PlayerJson::Object(fi));
                            } else if m.ends_with(".recvChargeReward") {
                                let mut cl = obj_nested(&st, "charge_list");
                                cl.insert(arg_id.to_string(), PlayerJson::Bool(true));
                                st.insert("charge_list".into(), PlayerJson::Object(cl));
                            }
                            set_sub_obj(p, state_key, st);
                        }
                        _ => {}
                    }
                    let mut claims = get_sub_obj(p, "rotating_event_claims");
                    claims.insert(ckey, PlayerJson::from(next));
                    set_sub_obj(p, "rotating_event_claims", claims);
                    Ok((
                        grant_triplets(p, &[(2, 0, 150), (1, 0, 100_000), (4, 16_012, 1)], now_ts)?
                            .0,
                        (),
                    ))
                },
                |_, ()| {
                    if m == "activityAnniversary6SignIn.receiveSignRewards" {
                        vmap!("ret" => "ok")
                    } else {
                        Value::String("ok".into())
                    }
                },
            )
        }

        _ => None,
    }
}
