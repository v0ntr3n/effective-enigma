use crate::event_pay::helpers::*;
use crate::rpc_ctx::*;
use std::collections::BTreeMap;

use crate::event_pay::helpers::Triplet;
use gserver_player::{BagDelta, CurrencyType, JsonValue as PlayerJson, PlayerError, PlayerProfile};
use gserver_protocol::{RpcRequest, S2cEnvelope, Value};

use crate::event_pay::helpers::{
    get_sub_obj, grant_triplets, lookup_act_daily_row, lookup_active_task_shop_gift,
    lookup_daily_recharge2_row, lookup_eight_years_charge, lookup_recharge_current_row, obj_nested,
    obj_u64, set_sub_obj, with_sub_obj_mut, NormalizedDailyState,
};
use crate::rpc_ctx::vmap;

pub(crate) fn fulfill_act_daily_purchase(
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

pub(crate) fn activate_quarter_pass(profile: &mut PlayerProfile, now_ts: u64) {
    with_sub_obj_mut(profile, "act_quarter", |q| {
        let base = obj_u64(q, "end_time", 0).max(now_ts);
        q.insert("buy_time".into(), PlayerJson::from(now_ts));
        q.insert("end_time".into(), PlayerJson::from(base + 30 * 86_400));
    });
}

pub(super) fn activate_month_card(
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

pub(super) fn activate_card_pass(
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

pub(super) struct InstantBuyParams {
    pub(crate) pay_id: u32,
    pub(crate) pay_price: u64,
    pub(crate) pay_type: String,
    pub(crate) buy_type: u32,
    pub(crate) item_id: u32,
    pub(crate) row_vip_exp: Option<u64>,
    pub(crate) row_base_reward: Option<u64>,
    pub(crate) row_extra_reward: Option<u64>,
    pub(crate) row_first_reward: Option<u64>,
    pub(crate) row_days: Option<u64>,
    pub(crate) row_daily_reward: Option<u64>,
    pub(crate) row_triplets: Vec<Triplet>,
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

pub(super) fn parse_instant_buy_params(req: &RpcRequest) -> InstantBuyParams {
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

pub(super) fn resolve_instant_buy_nb(params: &InstantBuyParams, is_tm: bool) -> u64 {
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

pub(crate) fn fulfill_daily_recharge2_charge(
    p: &mut PlayerProfile,
    row: &'static DailyRecharge2Row,
    vip_exp: u64,
    is_tm: bool,
    now_ts: u64,
    enforce_limit: bool,
) -> Result<(BagDelta, Vec<u64>, S2cEnvelope), PlayerError> {
    let day_bucket = gserver_player::utc7_day_index(now_ts);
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

pub(crate) fn fulfill_cross_guild_war_charge(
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

pub(crate) fn fulfill_active_task_shop_gift(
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

pub(crate) fn fulfill_cg_clan_battle_charge(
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

pub(crate) fn fulfill_cross_rob_grain_charge(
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

pub(super) fn fulfill_eight_years_charge(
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

pub(crate) fn apply_nine_years_unlock(st: &mut BTreeMap<String, PlayerJson>, target_id: u32) {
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

pub(crate) fn fulfill_battle_pass_charge(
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

pub(super) const HALIDOM_CARD_REWARD: &[Triplet] = &[
    (4, 19_238, 2_000),
    (4, 21_045, 2),
    (4, 28_066, 2),
    (2, 0, 880),
];

pub(crate) fn fulfill_halidom_card_charge(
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

pub(crate) fn fulfill_multiple_funds_charge(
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
