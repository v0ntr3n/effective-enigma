//! Universal 1-click `[tm]pay.instantBuy`, `fulfill_*` card/fund/month-card/VIP/welfare-pass
//! fulfillment helpers, and `activity8Years.useVoucher`.

use std::collections::BTreeMap;

use gserver_player::{BagDelta, CurrencyType, JsonValue as PlayerJson, PlayerError, PlayerProfile};
use gserver_protocol::{RpcRequest, S2cEnvelope, Value};

use crate::bridge::{player_json_to_amf3, u64_to_amf3};
use crate::player_rpcs::{
    arg_val, build_bag_delta_env, build_new_heroes_env, build_user_update_env, map_player_err,
    parse_optional_positive_u32, resync_gameplay_with_store, rpc_err, val_as_i64_loose, vmap,
    PlayerRpcSuccess, RpcCtx, RpcResult,
};

use super::helpers::{
    build_quarter_info_value, get_sub_obj, grant_triplets, lookup_act_daily_row,
    lookup_active_task_shop_gift, lookup_daily_recharge2_row, lookup_dianquan_row,
    lookup_eight_years_charge, lookup_recharge_current_row, mutate_voucher, nested_ref, obj_nested,
    obj_u64, record_full_recharge_with_festivals, refresh_month_fund_recharge_state, set_sub_obj,
    sub_obj_ref, tm_ploy_gift_rewards, triplets_to_amf3, with_sub_obj_mut, DailyRecharge2Row,
    NormalizedDailyState, Triplet, ACTIVE_TASK_SHOP_GIFTS, DAILY_RECHARGE2_ROWS,
    EIGHT_YEARS_CHARGES, RECHARGE_CURRENT_ROWS, TM_RECHARGE_CURRENT_ROWS,
};

pub(super) fn fulfill_act_daily_purchase(
    profile: &mut PlayerProfile,
    id: u32,
    vip_exp: u64,
    is_tm: bool,
    now_ts: u64,
) -> Result<(BagDelta, Vec<u64>, S2cEnvelope, Vec<Triplet>), PlayerError> {
    let Some(row) = lookup_act_daily_row(id) else {
        return Err(PlayerError::InvalidParameter(
            "invalid_daily_discount_id".into(),
        ));
    };
    let mut st = NormalizedDailyState::load(profile, now_ts);
    let currency_num = row.goldprice.max(vip_exp);
    st.recharge_sum = st.recharge_sum.saturating_add(currency_num);
    let now_i64 = now_ts as i64;
    if id == 5 {
        st.mark_bought(5);
        let can_rec = st.can_rec_map();
        st.save(profile);
        let cb = if is_tm {
            "tmDailyDiscount.preBuyUpdate"
        } else {
            "dailyDiscount.preBuyUpdate"
        };
        let can_rec_val = if can_rec.is_empty() {
            Value::empty_array()
        } else {
            Value::map(can_rec)
        };
        let push = S2cEnvelope::push(
            cb,
            vmap!("vipExp" => vip_exp, "currencyNum" => currency_num, "canRec" => can_rec_val, "dayPreBuyTomorrow" => false, "voucher" => false),
        )
        .with_time(now_i64);
        Ok((BagDelta::new(), Vec::new(), push, Vec::new()))
    } else {
        let combined: Vec<Triplet> = row.reward1.iter().chain(row.reward2).copied().collect();
        let (delta, hids) = grant_triplets(profile, &combined, now_ts)?;
        st.mark_bought(id);
        st.maybe_bump_day_rec_num(false);
        st.save(profile);
        let cb = if is_tm {
            "tmDailyDiscount.normalUpdate"
        } else {
            "dailyDiscount.normalUpdate"
        };
        let push = S2cEnvelope::push(
            cb,
            vmap!("id" => id as i32, "vipExp" => vip_exp, "currencyNum" => currency_num, "reward" => triplets_to_amf3(&combined), "voucher" => false),
        )
        .with_time(now_i64);
        Ok((delta, hids, push, combined))
    }
}

pub(super) fn activate_quarter_pass(profile: &mut PlayerProfile, now_ts: u64) {
    with_sub_obj_mut(profile, "act_quarter", |q| {
        let base = obj_u64(q, "end_time", 0).max(now_ts);
        q.insert("buy_time".into(), PlayerJson::from(now_ts));
        q.insert("end_time".into(), PlayerJson::from(base + 30 * 86_400));
    });
}

fn activate_month_card(
    profile: &mut PlayerProfile,
    slot: u32,
    actual_card_id: u32,
    days: u64,
    daily_reward: u64,
    is_tm: bool,
    now_ts: u64,
) -> S2cEnvelope {
    let mut mc = get_sub_obj(profile, "month_cards");
    let slot_k = slot.to_string();
    let prev = obj_nested(&mc, &slot_k);
    let receive_time = obj_u64(&prev, "receive_time", 0);
    let end_time = obj_u64(&prev, "end_time", 0)
        .max(now_ts)
        .saturating_add(days.max(1).saturating_mul(86_400));
    mc.insert(
        slot_k,
        PlayerJson::Object(BTreeMap::from([
            ("slot".into(), PlayerJson::from(slot)),
            ("card_id".into(), PlayerJson::from(actual_card_id)),
            ("end_time".into(), PlayerJson::from(end_time)),
            ("receive_time".into(), PlayerJson::from(receive_time)),
            ("daily_reward".into(), PlayerJson::from(daily_reward)),
        ])),
    );
    set_sub_obj(profile, "month_cards", mc);
    refresh_month_fund_recharge_state(profile, 0, now_ts);
    let cb = if is_tm {
        "tmRe.monthCard.updateCardInfo"
    } else {
        "re.monthCard.updateCardInfo"
    };
    S2cEnvelope::push(cb, vmap!("card_id" => actual_card_id as i32, "end_time" => end_time, "receive_time" => receive_time))
        .with_time(now_ts as i64)
}

fn activate_card_pass(
    profile: &mut PlayerProfile,
    state_key: &str,
    push_cb: &str,
    vip_exp: u64,
    buy_reward: &[Triplet],
    now_ts: u64,
) -> Result<(BagDelta, Vec<u64>, S2cEnvelope), PlayerError> {
    let (delta, hids) = grant_triplets(profile, buy_reward, now_ts)?;
    let mut m = get_sub_obj(profile, state_key);
    m.insert("recharge".into(), PlayerJson::from(1u32));
    set_sub_obj(profile, state_key, m);
    let quarter_info = build_quarter_info_value(profile, now_ts);
    let push = S2cEnvelope::push(
        push_cb,
        vmap!("vipExp" => vip_exp, "reward" => triplets_to_amf3(buy_reward), "voucher" => false, "quarterInfo" => quarter_info),
    )
    .with_time(now_ts as i64);
    Ok((delta, hids, push))
}

// ============================================================================
// Universal 1-Click `pay.instantBuy` (`tmPay.instantBuy`) Parser & Executor
// ============================================================================

struct InstantBuyParams {
    pay_id: u32,
    pay_price: u64,
    pay_type: String,
    buy_type: u32,
    item_id: u32,
    row_vip_exp: Option<u64>,
    row_base_reward: Option<u64>,
    row_extra_reward: Option<u64>,
    row_first_reward: Option<u64>,
    row_days: Option<u64>,
    row_daily_reward: Option<u64>,
    row_triplets: Vec<Triplet>,
}

fn parse_u64_field(v: Option<&Value>) -> Option<u64> {
    v.and_then(val_as_i64_loose)
        .filter(|&n| n >= 0)
        .map(|n| n as u64)
}

fn parse_u32_field(v: Option<&Value>) -> Option<u32> {
    v.and_then(val_as_i64_loose)
        .and_then(|n| u32::try_from(n).ok())
}

fn parse_triplets_from_value(v: Option<&Value>) -> Vec<Triplet> {
    let Some(Value::Array { dense, .. }) = v else {
        return Vec::new();
    };
    dense
        .iter()
        .filter_map(|entry| {
            let Value::Array { dense: tr, .. } = entry else {
                return None;
            };
            if tr.len() < 3 {
                return None;
            }
            let (pt, tid, qty) = (
                val_as_i64_loose(&tr[0]).unwrap_or(0),
                val_as_i64_loose(&tr[1]).unwrap_or(0),
                val_as_i64_loose(&tr[2]).unwrap_or(0),
            );
            (pt > 0 && qty > 0 && tid >= 0)
                .then(|| {
                    Some((
                        u32::try_from(pt).ok()?,
                        u32::try_from(tid).ok()?,
                        qty as u64,
                    ))
                })
                .flatten()
        })
        .collect()
}

fn parse_instant_buy_params(req: &RpcRequest) -> InstantBuyParams {
    let map_opt = req
        .args
        .first()
        .or_else(|| req.arg_zero())
        .or(req.raw_args.as_ref());
    let get_f = |k: &str| map_opt.and_then(|m| m.get_field(k));

    let mut pay_id = parse_u32_field(get_f("pay_id")).unwrap_or(0);
    let pay_price = parse_u64_field(get_f("pay_price"))
        .or_else(|| parse_u64_field(get_f("consume_money")))
        .unwrap_or(0);
    let pay_type = get_f("pay_type")
        .or_else(|| get_f("price_type"))
        .and_then(|v| {
            v.as_str()
                .map(ToOwned::to_owned)
                .or_else(|| v.as_i64().map(|n| format!("{n:02}")))
        })
        .unwrap_or_else(|| "00".to_string());
    let mut buy_type = parse_u32_field(get_f("buy_type")).unwrap_or(0);
    let mut item_id = parse_u32_field(get_f("item_id")).unwrap_or(0);

    if let Some(extra) = get_f("extra_data") {
        match extra {
            Value::Array { dense, .. } if pay_type == "05" => {
                if item_id == 0 {
                    item_id = parse_u32_field(dense.first()).unwrap_or(0);
                }
                if pay_id == 0 {
                    pay_id = parse_u32_field(dense.get(1)).unwrap_or(0);
                }
            }
            Value::Array { dense, .. } => {
                if buy_type == 0 {
                    buy_type = parse_u32_field(dense.first()).unwrap_or(0);
                }
                if item_id == 0 {
                    item_id = parse_u32_field(dense.get(1)).unwrap_or(0);
                }
                if pay_id == 0 {
                    pay_id = parse_u32_field(dense.get(2)).unwrap_or(0);
                }
            }
            _ => {
                if item_id == 0 {
                    item_id = parse_u32_field(Some(extra)).unwrap_or(0);
                }
            }
        }
    }

    let pay_row = get_f("pay_row");
    let row_f = |k: &str| pay_row.and_then(|r| r.get_field(k));
    if pay_id == 0 {
        pay_id = parse_u32_field(row_f("id")).unwrap_or(0);
    }
    let row_vip_exp = parse_u64_field(row_f("vip_exp"))
        .or_else(|| parse_u64_field(row_f("goldprice")))
        .or_else(|| parse_u64_field(row_f("charge_num")));
    let row_base_reward =
        parse_u64_field(row_f("base_reward")).or_else(|| parse_u64_field(row_f("gold")));
    let row_triplets = [
        "reward",
        "rewards",
        "buy_reward",
        "charge_reward_content",
        "item_id_num",
    ]
    .into_iter()
    .map(|k| parse_triplets_from_value(row_f(k).or_else(|| get_f(k))))
    .find(|v| !v.is_empty())
    .unwrap_or_default();

    InstantBuyParams {
        pay_id,
        pay_price,
        pay_type,
        buy_type,
        item_id,
        row_vip_exp,
        row_base_reward,
        row_extra_reward: parse_u64_field(row_f("extra_reward")),
        row_first_reward: parse_u64_field(row_f("first_reward")),
        row_days: parse_u64_field(row_f("days")),
        row_daily_reward: parse_u64_field(row_f("daily_reward")),
        row_triplets,
    }
}

fn vnd_or_rmb_to_nb(price: u64) -> u64 {
    match price {
        0 => 60,
        5_000 => 10,
        9_000 => 20,
        19_000..=29_000 => 60,
        45_000..=55_000 => 120,
        90_000..=110_000 => 240,
        190_000..=210_000 => 480,
        240_000..=260_000 => 600,
        340_000..=360_000 => 880,
        490_000..=520_000 => 1_280,
        590_000..=620_000 => 1_500,
        790_000..=820_000 => 2_000,
        990_000..=1_050_000 => 2_500,
        1_490_000..=1_550_000 => 3_880,
        1_990_000..=2_400_000 => 5_800,
        p if p >= 1_000 => (p.saturating_mul(25) / 10_000).max(10),
        rmb => rmb.saturating_mul(10).max(10),
    }
}

fn resolve_instant_buy_nb(params: &InstantBuyParams, is_tm: bool) -> u64 {
    if params.pay_type == "05" {
        if let Some(&(_, coins, _, _)) = lookup_dianquan_row(params.item_id, params.pay_id) {
            return coins.max(10);
        }
    }
    if params.pay_type == "04" {
        match params.buy_type {
            4 => {
                if let Some(gp) = lookup_act_daily_row(params.item_id)
                    .map(|r| r.goldprice)
                    .filter(|&g| g > 0)
                {
                    return gp;
                }
            }
            8 => return 5_800,
            10 if !is_tm => {
                if let Some(&(_, gp, _)) = lookup_recharge_current_row(params.item_id, false) {
                    return gp;
                }
            }
            10 | 27 => {
                if let Some(&(_, gp, _)) = lookup_recharge_current_row(params.item_id, true) {
                    return gp;
                }
            }
            12 => {
                if let Some(r) = lookup_daily_recharge2_row(params.item_id) {
                    return r.goldprice;
                }
            }
            14 => {
                if let Some(&(_, _, nb, _, _)) =
                    lookup_active_task_shop_gift(params.item_id).filter(|&&(_, _, nb, _, _)| nb > 0)
                {
                    return nb;
                }
            }
            21 => {
                if let Some(&(_, nb, _)) =
                    lookup_eight_years_charge(params.item_id).filter(|&&(_, nb, _)| nb > 0)
                {
                    return nb;
                }
            }
            32 => return 880,
            35..=42 => return params.pay_price.max(10),
            _ => {}
        }
    }
    params
        .row_vip_exp
        .filter(|&v| v > 0)
        .or_else(|| params.row_base_reward.filter(|&v| v > 0))
        .unwrap_or_else(|| vnd_or_rmb_to_nb(params.pay_price).max(10))
}

pub(super) fn fulfill_daily_recharge2_charge(
    p: &mut PlayerProfile,
    row: &'static DailyRecharge2Row,
    vip_exp: u64,
    is_tm: bool,
    now_ts: u64,
    enforce_limit: bool,
) -> Result<(BagDelta, Vec<u64>, S2cEnvelope), PlayerError> {
    let day_bucket = now_ts / 86_400;
    let k = row.id.to_string();
    if enforce_limit {
        let m2 = sub_obj_ref(p, "daily_recharge2");
        if obj_u64(m2, "day_bucket", u64::MAX) == day_bucket
            && (obj_u64(nested_ref(m2, "buy_info"), &k, 0) as u32) >= row.limit
        {
            return Err(PlayerError::InvalidParameter("daily_limit_reached".into()));
        }
    }
    let (d, hids) = grant_triplets(p, row.reward, now_ts)?;
    with_sub_obj_mut(p, "daily_recharge2", |m2| {
        if obj_u64(m2, "day_bucket", u64::MAX) != day_bucket {
            m2.clear();
            m2.insert("day_bucket".into(), PlayerJson::from(day_bucket));
        }
        let mut bi = obj_nested(m2, "buy_info");
        bi.insert(k.clone(), PlayerJson::from(obj_u64(&bi, &k, 0) + 1));
        m2.insert("buy_info".into(), PlayerJson::Object(bi));
    });
    let cb = if is_tm {
        "tmActivityDailyRecharge2.update"
    } else {
        "activityDailyRecharge2.update"
    };
    let push = S2cEnvelope::push(
        cb,
        vmap!(
            "id" => row.id as i32,
            "reward" => triplets_to_amf3(row.reward),
            "vipExp" => vip_exp,
            "voucher" => false,
            "voucherNum" => 0,
        ),
    )
    .with_time(now_ts as i64);
    Ok((d, hids, push))
}

pub(super) fn fulfill_cross_guild_war_charge(
    p: &mut PlayerProfile,
    prod_id: u32,
    rw: &'static [Triplet],
    vip_exp: u64,
    is_tm: bool,
    now_ts: u64,
) -> Result<(BagDelta, Vec<u64>, S2cEnvelope), PlayerError> {
    let (d, hids) = grant_triplets(p, rw, now_ts)?;
    with_sub_obj_mut(p, "super_map_direct", |sm| {
        let k = prod_id.to_string();
        sm.insert(k.clone(), PlayerJson::from(obj_u64(sm, &k, 0) + 1));
    });
    let cb = if is_tm {
        "re.tmCrossGuildWar.buyUpdate"
    } else {
        "re.crossGuildWar.buyUpdate"
    };
    let push = S2cEnvelope::push(
        cb,
        vmap!("product_id" => prod_id as i32, "buy_num" => 1, "vip_exp" => vip_exp, "voucher_num" => 0),
    )
    .with_time(now_ts as i64);
    Ok((d, hids, push))
}

pub(super) fn fulfill_active_task_shop_gift(
    p: &mut PlayerProfile,
    gid: u32,
    rw: &'static [Triplet],
    vip_exp: u64,
    is_tm: bool,
    now_ts: u64,
) -> Result<(BagDelta, Vec<u64>, S2cEnvelope), PlayerError> {
    let (d, hids) = grant_triplets(p, rw, now_ts)?;
    with_sub_obj_mut(p, "active_task_shop", |ats| {
        let mut act_shop = obj_nested(ats, "active_shop");
        let k = gid.to_string();
        act_shop.insert(k.clone(), PlayerJson::from(obj_u64(&act_shop, &k, 0) + 1));
        ats.insert("active_shop".into(), PlayerJson::Object(act_shop));
    });
    let cb = if is_tm {
        "tmActivityActiveTaskShop.pushNormalPay"
    } else {
        "activityActiveTaskShop.pushNormalPay"
    };
    let push = S2cEnvelope::push(
        cb,
        vmap!("id" => gid as i32, "vipExp" => vip_exp, "voucher" => 0),
    )
    .with_time(now_ts as i64);
    Ok((d, hids, push))
}

pub(super) fn fulfill_cg_clan_battle_charge(
    p: &mut PlayerProfile,
    target_id: u32,
    rw: &[Triplet],
    vip_exp: u64,
    now_ts: u64,
) -> Result<(BagDelta, Vec<u64>, S2cEnvelope), PlayerError> {
    let (d, hids) = grant_triplets(p, rw, now_ts)?;
    with_sub_obj_mut(p, "cg_clan_battle", |st| {
        let mut ri = obj_nested(st, "rechargeInfo");
        let k = target_id.to_string();
        ri.insert(k.clone(), PlayerJson::from(obj_u64(&ri, &k, 0) + 1));
        st.insert("rechargeInfo".into(), PlayerJson::Object(ri));
    });
    let push = S2cEnvelope::push(
        "activityClanBattle.buy",
        vmap!("id" => target_id as i32, "buy_num" => 1, "exp" => vip_exp, "voucher_num" => 0),
    )
    .with_time(now_ts as i64);
    Ok((d, hids, push))
}

pub(super) fn fulfill_cross_rob_grain_charge(
    p: &mut PlayerProfile,
    item_id: u32,
    rw: &[Triplet],
    vip_exp: u64,
    is_tm: bool,
    now_ts: u64,
) -> Result<(BagDelta, Vec<u64>, S2cEnvelope), PlayerError> {
    let (d, hids) = grant_triplets(p, rw, now_ts)?;
    with_sub_obj_mut(p, "cross_rob_grain", |st| {
        if item_id == 30 {
            st.insert(
                "card_end_time".into(),
                PlayerJson::from(now_ts.saturating_add(7 * 86_400)),
            );
            st.insert("card_daily_reward".into(), PlayerJson::Bool(false));
        } else {
            st.insert(
                "recharge_1".into(),
                PlayerJson::from(obj_u64(st, "recharge_1", 0) + 1),
            );
            st.insert(
                "fast_self_trans_num".into(),
                PlayerJson::from(obj_u64(st, "fast_self_trans_num", 0) + 1),
            );
        }
    });
    let cb = if is_tm {
        "tmCrossServerRobGrain.pushNormalPay"
    } else {
        "crossServerRobGrain.pushNormalPay"
    };
    let push = S2cEnvelope::push(
        cb,
        vmap!("id" => item_id as i32, "vipExp" => vip_exp, "voucher" => 0),
    )
    .with_time(now_ts as i64);
    Ok((d, hids, push))
}

fn fulfill_eight_years_charge(
    p: &mut PlayerProfile,
    cid: u32,
    vip_exp: u64,
    is_tm: bool,
    now_ts: u64,
) -> Result<(BagDelta, Vec<u64>, S2cEnvelope, &'static [Triplet]), PlayerError> {
    let &(eff_cid, _, rw) = lookup_eight_years_charge(cid).unwrap_or(&EIGHT_YEARS_CHARGES[4]);
    let (d, hids) = grant_triplets(p, rw, now_ts)?;
    with_sub_obj_mut(p, "eight_years", |ey| {
        let mut gi = obj_nested(ey, "gift_info");
        let k = eff_cid.to_string();
        gi.insert(k.clone(), PlayerJson::from(obj_u64(&gi, &k, 0) + 1));
        ey.insert("gift_info".into(), PlayerJson::Object(gi));
        match eff_cid {
            1 => {
                ey.insert("high_sign_unlocked".into(), PlayerJson::Bool(true));
            }
            2 => {
                ey.insert("high_edict_unlocked".into(), PlayerJson::Bool(true));
            }
            3 => {
                ey.insert("super_edict_unlocked".into(), PlayerJson::Bool(true));
            }
            _ => {}
        }
    });
    let cb = if is_tm {
        "tmActivity8Years.pushNormalPay"
    } else {
        "activity8Years.pushNormalPay"
    };
    let push = S2cEnvelope::push(
        cb,
        vmap!("id" => eff_cid as i32, "vipExp" => vip_exp, "voucherNum" => 0),
    )
    .with_time(now_ts as i64);
    Ok((d, hids, push, rw))
}

pub(super) fn apply_nine_years_unlock(st: &mut BTreeMap<String, PlayerJson>, target_id: u32) {
    match target_id {
        1 => {
            st.insert("login_high".into(), PlayerJson::from(1u32));
        }
        2 => {
            st.insert("login_rare".into(), PlayerJson::from(1u32));
        }
        3 => {
            st.insert("login_high".into(), PlayerJson::from(1u32));
            st.insert("login_rare".into(), PlayerJson::from(1u32));
            st.insert("login_all".into(), PlayerJson::from(1u32));
        }
        4 => {
            st.insert("edict_high".into(), PlayerJson::from(1u32));
        }
        5 => {
            st.insert("edict_rare".into(), PlayerJson::from(1u32));
        }
        6 => {
            st.insert("edict_high".into(), PlayerJson::from(1u32));
            st.insert("edict_rare".into(), PlayerJson::from(1u32));
            st.insert("edict_all".into(), PlayerJson::from(1u32));
        }
        _ => {}
    }
}

pub(super) fn fulfill_battle_pass_charge(
    p: &mut PlayerProfile,
    pass_id: u32,
    rw: &[Triplet],
    vip_exp: u64,
    now_ts: u64,
) -> Result<(BagDelta, Vec<u64>, S2cEnvelope), PlayerError> {
    let (d, hids) = grant_triplets(p, rw, now_ts)?;
    with_sub_obj_mut(p, "battle_pass", |bp| {
        bp.insert("pass_id".into(), PlayerJson::from(pass_id));
        bp.insert(
            "pass_score".into(),
            PlayerJson::from(obj_u64(bp, "pass_score", 500).max(500)),
        );
    });
    let push = S2cEnvelope::push(
        "activityBattlePass.pushNormalPay",
        vmap!("id" => pass_id as i32, "vipExp" => vip_exp, "voucherNum" => 0),
    )
    .with_time(now_ts as i64);
    Ok((d, hids, push))
}

const HALIDOM_CARD_REWARD: &[Triplet] = &[
    (4, 19_238, 2_000),
    (4, 21_045, 2),
    (4, 28_066, 2),
    (2, 0, 880),
];

pub(super) fn fulfill_halidom_card_charge(
    p: &mut PlayerProfile,
    vip_exp: u64,
    now_ts: u64,
) -> Result<(BagDelta, Vec<u64>, S2cEnvelope), PlayerError> {
    let (d, hids) = grant_triplets(p, HALIDOM_CARD_REWARD, now_ts)?;
    with_sub_obj_mut(p, "halidom_idle", |st| {
        st.insert(
            "card_end_time".into(),
            PlayerJson::from(now_ts.saturating_add(7 * 86_400)),
        );
        st.insert(
            "fast_recv".into(),
            PlayerJson::from(obj_u64(st, "fast_recv", 1) + 3),
        );
        st.insert("card_daily_reward".into(), PlayerJson::Bool(false));
    });
    let push = S2cEnvelope::push(
        "halidomCollection.pushNormalPay",
        vmap!("id" => 1, "vipExp" => vip_exp, "voucher" => 0),
    )
    .with_time(now_ts as i64);
    Ok((d, hids, push))
}

pub(super) fn fulfill_multiple_funds_charge(
    p: &mut PlayerProfile,
    fund_type: u32,
    stage: u32,
    vip_exp: u64,
    is_tm: bool,
    now_ts: u64,
) -> S2cEnvelope {
    with_sub_obj_mut(p, "multiple_funds", |mf| {
        mf.insert(
            format!("{fund_type}_{stage}_recharged"),
            PlayerJson::from(1u32),
        );
    });
    p.grant_currency(CurrencyType::Gold, vip_exp, now_ts);
    let cb = if is_tm {
        "tmMultipleFunds.buy"
    } else {
        "multipleFunds.buy"
    };
    S2cEnvelope::push(
        cb,
        vmap!("vipExp" => vip_exp, "voucher" => false, "type" => fund_type as i32, "stage" => stage as i32),
    )
    .with_time(now_ts as i64)
}

pub(super) fn try_handle_instant_buy_rpc(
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
        // ====================================================================
        // Universal 1-Click `[tm]pay.instantBuy`
        // ====================================================================
        "pay.instantBuy" => {
            let params = parse_instant_buy_params(req);
            let has_tm = ctx
                .store
                .get_main_player(uid)
                .is_some_and(|mp| mp.tm_profile.is_some());
            let req_is_tm_pay = req.method.starts_with("tm");
            let effective_is_tm = req_is_tm_pay || matches!(params.buy_type, 23 | 26 | 27 | 31);
            let target_tm_scope = effective_is_tm && has_tm;
            ctx.store.set_tm_scope(target_tm_scope);
            let gold_equiv = resolve_instant_buy_nb(&params, effective_is_tm).max(1);
            let mut delta = BagDelta::new();
            let mut summoned_hids = Vec::new();
            let mut module_pushes = Vec::new();
            let mut show_gain_popup = false;
            let mut granted_triplets: Vec<Triplet> = Vec::new();
            let mut unlocked_tm_high_fund = false;
            let mut paid_tm_trader_gift: Option<u32> = None;
            let mut soul_stone_pay: Option<(u32, u64)> = None;
            let mut top_animal_pay: Option<(u32, u64)> = None;

            if let Err(e) = ctx.store.mutate_player(uid, now_ts, |p| {
                record_full_recharge_with_festivals(p, gold_equiv, now_ts);
                let mut apply_rw = |p: &mut PlayerProfile, rw: &[Triplet]| -> Result<(), PlayerError> {
                    let (d, hids) = grant_triplets(p, rw, now_ts)?;
                    delta.merge(d);
                    summoned_hids.extend(hids);
                    granted_triplets.extend_from_slice(rw);
                    Ok(())
                };

                match params.pay_type.as_str() {
                    "01" | "02" => {
                        let slot = if params.pay_type == "02" { 2u32 } else { 1u32 };
                        let actual_card_id = if params.pay_id >= 1_000 {
                            params.pay_id
                        } else if slot == 2 {
                            1_213
                        } else {
                            1_210
                        };
                        let days = params.row_days.unwrap_or(if slot == 2 { 3_650 } else { 30 });
                        let daily_rw = params.row_daily_reward.unwrap_or(if slot == 2 { 200 } else { 150 });
                        let base_nb = params.row_base_reward.unwrap_or(gold_equiv);
                        if base_nb > 0 {
                            p.grant_currency(CurrencyType::Gold, base_nb, now_ts);
                            granted_triplets.push((2, 0, base_nb));
                        }
                        module_pushes.push(activate_month_card(p, slot, actual_card_id, days, daily_rw, effective_is_tm, now_ts));
                    }
                    "05" => {
                        let (dq_id, coins) = lookup_dianquan_row(params.item_id, params.pay_id)
                            .map_or((params.item_id.max(1), gold_equiv), |&(id, c, _, _)| (id, c));
                        p.grant_currency(
                            if effective_is_tm { CurrencyType::TimeMachineVoucherCoin } else { CurrencyType::VoucherCoin },
                            coins,
                            now_ts,
                        );
                        granted_triplets.push((if effective_is_tm { 99 } else { 87 }, 0, coins));
                        module_pushes.push(S2cEnvelope::push("voucher.recharge", vmap!("id" => dq_id as i32)).with_time(now_i64));
                    }
                    "04" => {
                        let target_id = params.item_id.max(1);
                        let push_normal = |cb: &str, id: u32| {
                            S2cEnvelope::push(cb, vmap!("id" => id as i32, "vipExp" => gold_equiv, "voucherNum" => 0)).with_time(now_i64)
                        };
                        match params.buy_type {
                            0 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(2, 0, gold_equiv), (4, 16_012, 3)]
                                };
                                apply_rw(p, &rw)?;
                                let mut st = get_sub_obj(p, "act_forward_purchase");
                                if obj_u64(&st, "system_start_time", 0) == 0 {
                                    st.insert("system_start_time".into(), PlayerJson::from(now_ts.saturating_sub(3_600)));
                                }
                                let mut va_buy = obj_nested(&st, "va_buy");
                                let tk = target_id.to_string();
                                let pk = params.pay_id.max(1).to_string();
                                let mut sub_map = obj_nested(&va_buy, &tk);
                                sub_map.insert(pk.clone(), PlayerJson::from(obj_u64(&sub_map, &pk, 0) + 1));
                                va_buy.insert(tk, PlayerJson::Object(sub_map));
                                st.insert("va_buy".into(), PlayerJson::Object(va_buy.clone()));
                                set_sub_obj(p, "act_forward_purchase", st);
                                module_pushes.push(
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
                                let (d, hids, push, trs) = fulfill_act_daily_purchase(p, target_id, gold_equiv, effective_is_tm, now_ts)?;
                                delta.merge(d);
                                summoned_hids.extend(hids);
                                module_pushes.push(push);
                                granted_triplets.extend(trs);
                            }
                            5 => {
                                let single_tr: Triplet = params
                                    .row_triplets
                                    .first()
                                    .copied()
                                    .unwrap_or((2, 0, gold_equiv));
                                apply_rw(p, &[single_tr])?;
                                let mut st = get_sub_obj(p, "act_double_gift");
                                let mut vouchers = obj_nested(&st, "vouchers");
                                vouchers.insert(target_id.to_string(), PlayerJson::from(1u32));
                                let integral_num = obj_u64(&st, "integral_num", 0).saturating_add(gold_equiv / 10).max(1);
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
                                module_pushes.push(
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
                                apply_rw(p, &rw)?;
                                let mut st = get_sub_obj(p, "act_active_celebration");
                                st.insert("recharge".into(), PlayerJson::from(1u32));
                                st.insert("activePoint".into(), PlayerJson::from(obj_u64(&st, "activePoint", 100).max(100)));
                                set_sub_obj(p, "act_active_celebration", st);
                                module_pushes.push(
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
                                apply_rw(p, &rw)?;
                                soul_stone_pay = Some((target_id, gold_equiv));
                                module_pushes.push(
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
                                delta.merge(d);
                                summoned_hids.extend(hids);
                                granted_triplets.extend_from_slice(row.reward);
                                module_pushes.push(push);
                            }
                            13 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(2, 0, gold_equiv), (4, 16_012, 3)]
                                };
                                apply_rw(p, &rw)?;
                                let mut st = get_sub_obj(p, "act_daily_fund_draw");
                                let mut buys = obj_nested(&st, "charge_buy_list");
                                let k = target_id.to_string();
                                buys.insert(k.clone(), PlayerJson::from(obj_u64(&buys, &k, 0) + 1));
                                st.insert("charge_buy_list".into(), PlayerJson::Object(buys));
                                set_sub_obj(p, "act_daily_fund_draw", st);
                                module_pushes.push(push_normal("activityDailyFundDraw.pushNormalPay", target_id));
                            }
                            8 => {
                                activate_quarter_pass(p, now_ts);
                                let info = build_quarter_info_value(p, now_ts);
                                let cb = if effective_is_tm { "tmActivityQuarter.update" } else { "activityQuarter.update" };
                                module_pushes.push(S2cEnvelope::push(cb, vmap!("vipExp" => gold_equiv, "voucher" => false, "info" => info)).with_time(now_i64));
                            }
                            1 | 2 | 15 => {
                                let (state_k, cb, rw): (&str, &str, &[Triplet]) = match params.buy_type {
                                    1 => ("act_weekly", if effective_is_tm { "tmActivityWeekly.update" } else { "activityWeekly.update" }, &[(2, 0, 300), (4, 22_102, 5)]),
                                    2 => ("act_monthly", if effective_is_tm { "tmActivityMonthly.update" } else { "activityMonthly.update" }, &[(2, 0, 600), (4, 16_012, 5)]),
                                    _ => ("act_beauty", if effective_is_tm { "tmActivityBeauty.update" } else { "activityBeauty.update" }, &[(2, 0, 600), (4, 22_102, 5)]),
                                };
                                let (d, hids, push) = activate_card_pass(p, state_k, cb, gold_equiv, rw, now_ts)?;
                                delta.merge(d);
                                summoned_hids.extend(hids);
                                module_pushes.push(push);
                                granted_triplets.extend_from_slice(rw);
                            }
                            10 | 27 => {
                                let fallback = if effective_is_tm { &TM_RECHARGE_CURRENT_ROWS[0] } else { &RECHARGE_CURRENT_ROWS[0] };
                                let &(prod_id, _, rw) = lookup_recharge_current_row(target_id, effective_is_tm).unwrap_or(fallback);
                                let (d, hids, push) =
                                    fulfill_cross_guild_war_charge(p, prod_id, rw, gold_equiv, effective_is_tm, now_ts)?;
                                delta.merge(d);
                                summoned_hids.extend(hids);
                                granted_triplets.extend_from_slice(rw);
                                module_pushes.push(push);
                                if prod_id == 3 {
                                    let gcb = if effective_is_tm { "re.tmCrossGuildWar.buyGuildGift" } else { "re.crossGuildWar.buyGuildGift" };
                                    module_pushes.push(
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
                                let &(gid, _, _, _, rw) = lookup_active_task_shop_gift(target_id).unwrap_or(&ACTIVE_TASK_SHOP_GIFTS[1]);
                                let (d, hids, push) =
                                    fulfill_active_task_shop_gift(p, gid, rw, gold_equiv, effective_is_tm, now_ts)?;
                                delta.merge(d);
                                summoned_hids.extend(hids);
                                granted_triplets.extend_from_slice(rw);
                                module_pushes.push(push);
                            }
                            16 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(89, 0, 50), (2, 0, gold_equiv)]
                                };
                                apply_rw(p, &rw)?;
                                let mut st = get_sub_obj(p, "act_hunshi_xilian");
                                let mut gl = obj_nested(&st, "gift_list");
                                let k = target_id.to_string();
                                gl.insert(k.clone(), PlayerJson::from(obj_u64(&gl, &k, 0) + 1));
                                st.insert("gift_list".into(), PlayerJson::Object(gl));
                                set_sub_obj(p, "act_hunshi_xilian", st);
                                module_pushes.push(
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
                                delta.merge(d);
                                summoned_hids.extend(hids);
                                granted_triplets.extend_from_slice(&rw);
                                module_pushes.push(push);
                            }
                            18 | 31 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(2, 0, gold_equiv)]
                                };
                                let (d, hids, push) =
                                    fulfill_cross_rob_grain_charge(p, target_id, &rw, gold_equiv, effective_is_tm, now_ts)?;
                                delta.merge(d);
                                summoned_hids.extend(hids);
                                granted_triplets.extend_from_slice(&rw);
                                module_pushes.push(push);
                            }
                            19 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(2, 0, gold_equiv), (4, 16_012, 3)]
                                };
                                apply_rw(p, &rw)?;
                                let mut st = get_sub_obj(p, "clean_battle_boss");
                                let k = target_id.to_string();
                                let mut bn = obj_nested(&st, "buy_num");
                                bn.insert(k.clone(), PlayerJson::from(obj_u64(&bn, &k, 0) + 1));
                                let mut bg = obj_nested(&st, "buy_gift_info");
                                bg.insert(k.clone(), PlayerJson::from(obj_u64(&bg, &k, 0) + 1));
                                st.insert("buy_num".into(), PlayerJson::Object(bn));
                                st.insert("buy_gift_info".into(), PlayerJson::Object(bg));
                                set_sub_obj(p, "clean_battle_boss", st);
                                let cb = if effective_is_tm {
                                    "tmCrossGuildClanBattleBoss.buy"
                                } else {
                                    "CrossGuildClanBattleBoss.buy"
                                };
                                module_pushes.push(
                                    S2cEnvelope::push(cb, vmap!("id" => target_id as i32, "exp" => gold_equiv, "voucher_num" => 0))
                                        .with_time(now_i64),
                                );
                            }
                            20 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(91, 0, 50), (2, 0, gold_equiv)]
                                };
                                apply_rw(p, &rw)?;
                                let mut st = get_sub_obj(p, "act_secret_edict");
                                let mut gi = obj_nested(&st, "gift_info");
                                let k = target_id.to_string();
                                gi.insert(k.clone(), PlayerJson::from(obj_u64(&gi, &k, 0) + 1));
                                st.insert("gift_info".into(), PlayerJson::Object(gi));
                                st.insert("gift_buy_count".into(), PlayerJson::from(obj_u64(&st, "gift_buy_count", 0) + 1));
                                set_sub_obj(p, "act_secret_edict", st);
                                module_pushes.push(push_normal("activitySecretEdict.pushNormalPay", target_id));
                            }
                            21 => {
                                let (d, hids, push, rw) =
                                    fulfill_eight_years_charge(p, target_id, gold_equiv, effective_is_tm, now_ts)?;
                                delta.merge(d);
                                summoned_hids.extend(hids);
                                granted_triplets.extend_from_slice(rw);
                                module_pushes.push(push);
                            }
                            22 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(2, 0, gold_equiv), (4, 16_012, 3)]
                                };
                                apply_rw(p, &rw)?;
                                let mut st = get_sub_obj(p, "act_dream");
                                let cur = obj_u64(&st, "curReward", 1).max(1);
                                st.insert("curReward".into(), PlayerJson::from(cur + 1));
                                set_sub_obj(p, "act_dream", st);
                                module_pushes.push(push_normal("activityDream.update", target_id));
                            }
                            23 => {
                                if target_id == 30 {
                                    unlocked_tm_high_fund = true;
                                    p.grant_currency(CurrencyType::Gold, gold_equiv, now_ts);
                                    granted_triplets.push((2, 0, gold_equiv));
                                } else {
                                    paid_tm_trader_gift = Some(target_id);
                                    let rw = if !params.row_triplets.is_empty() { params.row_triplets.clone() } else { vec![(2, 0, gold_equiv)] };
                                    apply_rw(p, &rw)?;
                                }
                                module_pushes.push(push_normal("timeMachine.pushNormalPay", target_id));
                            }
                            24 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(101, 0, 50), (2, 0, gold_equiv)]
                                };
                                apply_rw(p, &rw)?;
                                let mut st = get_sub_obj(p, "act_counsellor_xilian");
                                let charge_vnd = p.gold_recharge_accum_all.saturating_mul(400);
                                st.insert("charge_num".into(), PlayerJson::from(charge_vnd));
                                let cb = if target_id == 50 {
                                    st.insert("fund_high".into(), PlayerJson::Bool(true));
                                    "activityCounsellorXiLian.activityFundPay"
                                } else {
                                    let mut gl = obj_nested(&st, "gift_list");
                                    let k = target_id.to_string();
                                    gl.insert(k.clone(), PlayerJson::from(obj_u64(&gl, &k, 0) + 1));
                                    st.insert("gift_list".into(), PlayerJson::Object(gl));
                                    "activityCounsellorXiLian.pushNormalPay"
                                };
                                set_sub_obj(p, "act_counsellor_xilian", st);
                                module_pushes.push(
                                    S2cEnvelope::push(
                                        cb,
                                        vmap!(
                                            "id" => target_id as i32,
                                            "vipExp" => gold_equiv,
                                            "charge_num" => u64_to_amf3(charge_vnd),
                                            "voucherNum" => 0,
                                        ),
                                    )
                                    .with_time(now_i64),
                                );
                            }
                            26 => {
                                let db_rw = tm_ploy_gift_rewards(target_id);
                                let rw = if !db_rw.is_empty() {
                                    db_rw.to_vec()
                                } else if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(2, 0, gold_equiv)]
                                };
                                apply_rw(p, &rw)?;
                                let mut buy_info = p.va_config.get("tm_ploy_gift_buy_info").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                                let k = target_id.to_string();
                                let prev = buy_info.get(&k).and_then(PlayerJson::as_i64).unwrap_or(0);
                                buy_info.insert(k, PlayerJson::from((prev + 1) as u64));
                                p.va_config.insert("tm_ploy_gift_buy_info".into(), PlayerJson::Object(buy_info));
                                module_pushes.push(push_normal("re.TMPloyGift.pushNormalPay", target_id));
                            }
                            28 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(102, 0, 50), (2, 0, gold_equiv)]
                                };
                                apply_rw(p, &rw)?;
                                let mut st = get_sub_obj(p, "act_nine_years");
                                let mut gi = obj_nested(&st, "gift_info");
                                let k = target_id.to_string();
                                gi.insert(k.clone(), PlayerJson::from(obj_u64(&gi, &k, 0) + 1));
                                st.insert("gift_info".into(), PlayerJson::Object(gi));
                                apply_nine_years_unlock(&mut st, target_id);
                                set_sub_obj(p, "act_nine_years", st);
                                module_pushes.push(push_normal("activity9Years.pushNormalPay", target_id));
                            }
                            29 => {
                                let pass_id = target_id.max(1);
                                let rw = if !params.row_triplets.is_empty() { params.row_triplets.clone() } else { vec![(2, 0, gold_equiv), (4, 16_012, 5)] };
                                let (d, hids, push) =
                                    fulfill_battle_pass_charge(p, pass_id, &rw, gold_equiv, now_ts)?;
                                delta.merge(d);
                                summoned_hids.extend(hids);
                                granted_triplets.extend_from_slice(&rw);
                                module_pushes.push(push);
                            }
                            30 => {
                                let day = target_id.clamp(1, 7);
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(2, 0, gold_equiv), (4, 16_012, 3)]
                                };
                                apply_rw(p, &rw)?;
                                let mut st = get_sub_obj(p, "act_all_server_gift");
                                let mut buy = obj_nested(&st, "buy");
                                let mut all_num = obj_nested(&st, "all_buy_num");
                                let dk = day.to_string();
                                buy.insert(dk.clone(), PlayerJson::from(obj_u64(&buy, &dk, 0) + 1));
                                all_num.insert(dk.clone(), PlayerJson::from(obj_u64(&all_num, &dk, 10) + 1));
                                st.insert("buy".into(), PlayerJson::Object(buy));
                                st.insert("all_buy_num".into(), PlayerJson::Object(all_num.clone()));
                                set_sub_obj(p, "act_all_server_gift", st);
                                let all_amf = Value::map((1..=7u32).map(|d| {
                                    let k = d.to_string();
                                    (k.clone(), Value::Int(obj_u64(&all_num, &k, 10) as i32))
                                }));
                                module_pushes.push(
                                    S2cEnvelope::push(
                                        "re.activityAllServerGift.buyGift",
                                        vmap!(
                                            "day" => day as i32,
                                            "vip_exp" => gold_equiv,
                                            "all_buy_num" => all_amf,
                                            "voucher" => 0,
                                        ),
                                    )
                                    .with_time(now_i64),
                                );
                            }
                            32 => {
                                let (d, hids, push) = fulfill_halidom_card_charge(p, gold_equiv, now_ts)?;
                                delta.merge(d);
                                summoned_hids.extend(hids);
                                granted_triplets.extend_from_slice(HALIDOM_CARD_REWARD);
                                module_pushes.push(push);
                            }
                            33 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(4, 19_207, 5), (2, 0, gold_equiv)]
                                };
                                apply_rw(p, &rw)?;
                                top_animal_pay = Some((target_id, gold_equiv));
                                module_pushes.push(
                                    S2cEnvelope::push(
                                        "activityTopAnimalRecruit.pushNormalPay",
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
                            34 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(2, 0, gold_equiv), (4, 19_207, 3)]
                                };
                                apply_rw(p, &rw)?;
                                let mut st = get_sub_obj(p, "act_top_animal_recharge");
                                let mut rech = obj_nested(&st, "recharge");
                                let k = target_id.to_string();
                                rech.insert(k.clone(), PlayerJson::from(obj_u64(&rech, &k, 0) + 1));
                                st.insert("recharge".into(), PlayerJson::Object(rech));
                                set_sub_obj(p, "act_top_animal_recharge", st);
                                module_pushes.push(push_normal("activityTopAnimalRecharge.update", target_id));
                            }
                            6 => {
                                let fund_type = target_id.clamp(1, 4);
                                let push = fulfill_multiple_funds_charge(p, fund_type, 1, gold_equiv, effective_is_tm, now_ts);
                                granted_triplets.push((2, 0, gold_equiv));
                                module_pushes.push(push);
                            }
                            35..=42 => {
                                match params.buy_type {
                                    36 => {
                                        let (cfg_idx, rech_idx) = if target_id >= 10 {
                                            ((target_id / 10).max(1), (target_id % 10).max(1))
                                        } else {
                                            (1, target_id.max(1))
                                        };
                                        let mut st = get_sub_obj(p, "act_time_limit_gift");
                                        let mut slots = obj_nested(&st, "slots");
                                        let sk = format!("{cfg_idx}_{rech_idx}");
                                        let mut slot = obj_nested(&slots, &sk);
                                        slot.insert("recharge_time".into(), PlayerJson::from(now_ts));
                                        slot.insert("recv_over_time".into(), PlayerJson::from(now_ts.saturating_add(7 * 86_400)));
                                        slots.insert(sk, PlayerJson::Object(slot));
                                        st.insert("slots".into(), PlayerJson::Object(slots));
                                        set_sub_obj(p, "act_time_limit_gift", st);
                                    }
                                    37 => {
                                        let mut rf = get_sub_obj(p, "recharge_fund");
                                        let mut vb = obj_nested(&rf, "va_buy");
                                        let k = target_id.to_string();
                                        vb.insert(k.clone(), PlayerJson::from(obj_u64(&vb, &k, 0) + 1));
                                        rf.insert("va_buy".into(), PlayerJson::Object(vb));
                                        set_sub_obj(p, "recharge_fund", rf);
                                    }
                                    38 => {
                                        let mut st = get_sub_obj(p, "act_recharge_customize");
                                        let mut gi = obj_nested(&st, "get_info");
                                        let k = target_id.to_string();
                                        gi.insert(k.clone(), PlayerJson::from(obj_u64(&gi, &k, 0) + 1));
                                        st.insert("get_info".into(), PlayerJson::Object(gi));
                                        set_sub_obj(p, "act_recharge_customize", st);
                                    }
                                    39 => {
                                        let mut st = get_sub_obj(p, "time_limit_recharge");
                                        let mut gi = obj_nested(&st, "get_info");
                                        let k = target_id.to_string();
                                        gi.insert(k.clone(), PlayerJson::from(obj_u64(&gi, &k, 0) + 1));
                                        st.insert("get_info".into(), PlayerJson::Object(gi));
                                        set_sub_obj(p, "time_limit_recharge", st);
                                    }
                                    40 => {
                                        let mut st = get_sub_obj(p, "act_recharge_gift_draw");
                                        let mut gl = obj_nested(&st, "gift_list");
                                        let mut dg = obj_nested(&st, "digit");
                                        let k = target_id.to_string();
                                        gl.insert(k.clone(), PlayerJson::from(2u32));
                                        dg.entry(k).or_insert_with(|| PlayerJson::from(format!("{:04}", 1000 + target_id)));
                                        st.insert("gift_list".into(), PlayerJson::Object(gl));
                                        st.insert("digit".into(), PlayerJson::Object(dg));
                                        set_sub_obj(p, "act_recharge_gift_draw", st);
                                    }
                                    _ => {}
                                }
                                let rw = if !params.row_triplets.is_empty() { params.row_triplets.clone() } else { vec![(2, 0, gold_equiv)] };
                                apply_rw(p, &rw)?;
                                show_gain_popup = true;
                            }
                            _ => {
                                let rw = if !params.row_triplets.is_empty() { params.row_triplets.clone() } else { vec![(2, 0, gold_equiv)] };
                                apply_rw(p, &rw)?;
                                show_gain_popup = true;
                            }
                        }
                    }
                    _ => {
                        let base_nb = params.row_base_reward.unwrap_or(gold_equiv);
                        let pay_key = params.pay_id.max(1).to_string();
                        let mut bought_ids = p.va_recharge.get("bought_pay_ids").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                        let bonus_nb = if !bought_ids.contains_key(&pay_key) {
                            params.row_first_reward.unwrap_or(base_nb)
                        } else {
                            params.row_extra_reward.unwrap_or(0)
                        };
                        bought_ids.insert(pay_key, PlayerJson::from(1u32));
                        p.va_recharge.insert("bought_pay_ids".into(), PlayerJson::Object(bought_ids));
                        let total_gold = base_nb.saturating_add(bonus_nb);
                        p.grant_currency(CurrencyType::Gold, total_gold, now_ts);
                        granted_triplets.push((2, 0, total_gold));
                        show_gain_popup = true;
                    }
                }
                Ok(())
            }) {
                ctx.store.set_tm_scope(prev_tm_scope);
                let code = e
                    .wire_error_code()
                    .map(ToOwned::to_owned)
                    .unwrap_or_else(|| map_player_err(e));
                return rpc_err(code);
            }

            if let Some((idx, add_nb)) = soul_stone_pay {
                ctx.gameplay
                    .secondary_raffle
                    .festival
                    .record_soul_stone_pay(uid, idx, add_nb);
            }
            if let Some((idx, add_nb)) = top_animal_pay {
                ctx.gameplay
                    .secondary_raffle
                    .festival
                    .record_top_animal_pay(uid, idx, add_nb);
            }
            if unlocked_tm_high_fund || paid_tm_trader_gift.is_some() {
                if unlocked_tm_high_fund {
                    ctx.gameplay.trader_shop.unlock_high_fund(uid, now_ts);
                }
                if let Some(gid) = paid_tm_trader_gift {
                    ctx.gameplay.trader_shop.record_paid_gift(uid, gid, now_ts);
                }
                if let Some(ts_dto) = ctx.gameplay.trader_shop.export_player_state(uid) {
                    let ts_json = crate::bridge::dto_to_player_json(&ts_dto);
                    let _ = ctx.store.mutate_player(uid, now_ts, |p| {
                        p.raffle_state.insert("gp_trader_shop".into(), ts_json);
                        Ok(())
                    });
                }
            }

            resync_gameplay_with_store(ctx.store, ctx.gameplay, ctx.data_store, uid);
            let Some(updated) = ctx.store.get_player(uid).cloned() else {
                ctx.store.set_tm_scope(prev_tm_scope);
                return rpc_err("tm_user_not_created");
            };
            let updated = &updated;
            ctx.store.set_tm_scope(prev_tm_scope);
            let pid = updated.pid.clone();
            let mut pushes = Vec::new();
            if let Some(hp) =
                build_new_heroes_env(updated, &summoned_hids, effective_is_tm, now_i64)
            {
                pushes.push(hp);
            }
            if let Some(bp) = build_bag_delta_env(&delta, effective_is_tm, now_i64) {
                pushes.push(bp);
            }
            pushes.push(build_user_update_env(updated, effective_is_tm, now_i64));
            pushes.extend(module_pushes);

            let ret = vmap!(
                "ret" => "ok",
                "pay_type" => params.pay_type,
                "pay_id" => params.pay_id as i32,
                "buy_type" => params.buy_type as i32,
                "item_id" => params.item_id as i32,
                "vip_exp_added" => gold_equiv,
                "vip" => updated.vip as i32,
                "vip_exp" => updated.vip_exp,
                "gold_recharge_accum_all" => updated.gold_recharge_accum_all,
                "show_gain_popup" => show_gain_popup,
                "reward" => triplets_to_amf3(&granted_triplets),
            );
            Some(Ok(PlayerRpcSuccess {
                ret,
                caller_pushes: pushes,
                peer_pushes: Vec::new(),
                refresh_roles_pid: Some(pid),
            }))
        }

        "activityWeekly.useVoucher"
        | "activityMonthly.useVoucher"
        | "activityBeauty.useVoucher" => {
            let (sk, cb, vip_exp, rw): (&str, &str, u64, &[Triplet]) = match m {
                "activityWeekly.useVoucher" => (
                    "act_weekly",
                    if is_tm {
                        "tmActivityWeekly.update"
                    } else {
                        "activityWeekly.update"
                    },
                    240,
                    &[(2, 0, 300), (4, 22_102, 5)],
                ),
                "activityMonthly.useVoucher" => (
                    "act_monthly",
                    if is_tm {
                        "tmActivityMonthly.update"
                    } else {
                        "activityMonthly.update"
                    },
                    600,
                    &[(2, 0, 600), (4, 16_012, 5)],
                ),
                _ => (
                    "act_beauty",
                    if is_tm {
                        "tmActivityBeauty.update"
                    } else {
                        "activityBeauty.update"
                    },
                    600,
                    &[(2, 0, 600), (4, 22_102, 5)],
                ),
            };
            mutate_voucher(ctx, &[19_901, 19_902], vip_exp, |p| {
                let (d, _, push) = activate_card_pass(p, sk, cb, vip_exp, rw, now_ts)?;
                Ok((d, Vec::new(), push))
            })
        }

        "activity8Years.useVoucher" => {
            let cid = match parse_optional_positive_u32(arg_val(req, 0), "invalid_charge_id") {
                Ok(opt) => opt.unwrap_or(5),
                Err(code) => return rpc_err(code),
            };
            let Some(&(_, vip_exp, _)) = lookup_eight_years_charge(cid) else {
                return rpc_err("invalid_charge_id");
            };
            let eff_vip = vip_exp.max(240);
            mutate_voucher(ctx, &[19_901, 19_902], eff_vip, |p| {
                let (d, hids, push, _) =
                    fulfill_eight_years_charge(p, cid, eff_vip, is_tm, now_ts)?;
                Ok((d, hids, push))
            })
        }

        _ => None,
    }
}
