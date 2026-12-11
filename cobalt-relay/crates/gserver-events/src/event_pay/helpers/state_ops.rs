use crate::event_pay::helpers::Triplet;
use std::collections::BTreeMap;

use gserver_gameplay::state_sync::{player_json_to_amf3, u64_to_amf3};
use gserver_player::{
    classify_template_id, BagDelta, CurrencyType, JsonValue as PlayerJson, PlayerError,
    PlayerProfile,
};
use gserver_protocol::{S2cEnvelope, Value};

use super::builders::{
    refresh_month_fund_recharge_state, unlock_week_gift_by_rmb, SINGLE_RECHARGE_TIERS,
};
use crate::rpc_ctx::{
    build_bag_delta_env, build_new_heroes_env, build_user_update_env, map_player_err,
    resync_gameplay_with_store, rpc_err, PlayerRpcSuccess, RpcCtx, RpcResult,
};

pub(crate) fn empty_json_map() -> &'static BTreeMap<String, PlayerJson> {
    static EMPTY: BTreeMap<String, PlayerJson> = BTreeMap::new();
    &EMPTY
}

#[inline]
pub(crate) fn sub_obj_ref<'a>(
    profile: &'a PlayerProfile,
    key: &str,
) -> &'a BTreeMap<String, PlayerJson> {
    profile
        .event_state
        .get(key)
        .and_then(PlayerJson::as_object)
        .unwrap_or_else(|| empty_json_map())
}

#[inline]
pub(crate) fn nested_ref<'a>(
    map: &'a BTreeMap<String, PlayerJson>,
    key: &str,
) -> &'a BTreeMap<String, PlayerJson> {
    map.get(key)
        .and_then(PlayerJson::as_object)
        .unwrap_or_else(|| empty_json_map())
}

#[inline]
pub(crate) fn json_map_to_amf(map: &BTreeMap<String, PlayerJson>) -> Value {
    if map.is_empty() {
        Value::empty_array()
    } else {
        Value::map(map.iter().map(|(k, v)| (k.clone(), player_json_to_amf3(v))))
    }
}

#[inline]
pub(crate) fn nested_amf_ref(map: &BTreeMap<String, PlayerJson>, key: &str) -> Value {
    json_map_to_amf(nested_ref(map, key))
}

#[inline]
pub(crate) fn with_sub_obj_mut<R>(
    profile: &mut PlayerProfile,
    key: &str,
    f: impl FnOnce(&mut BTreeMap<String, PlayerJson>) -> R,
) -> R {
    let entry = profile
        .event_state
        .entry(key.to_owned())
        .or_insert_with(PlayerJson::empty_object);
    if entry.as_object().is_none() {
        *entry = PlayerJson::empty_object();
    }
    f(entry.as_object_mut().expect("object"))
}

#[inline]
pub(crate) fn get_sub_obj(profile: &PlayerProfile, key: &str) -> BTreeMap<String, PlayerJson> {
    profile
        .event_state
        .get(key)
        .and_then(PlayerJson::as_object)
        .cloned()
        .unwrap_or_default()
}

#[inline]
pub(crate) fn set_sub_obj(
    profile: &mut PlayerProfile,
    key: &str,
    obj: BTreeMap<String, PlayerJson>,
) {
    profile
        .event_state
        .insert(key.to_owned(), PlayerJson::Object(obj));
}

#[inline]
pub(crate) fn obj_u64(map: &BTreeMap<String, PlayerJson>, key: &str, default: u64) -> u64 {
    map.get(key).and_then(PlayerJson::as_u64).unwrap_or(default)
}

#[inline]
pub(crate) fn obj_bool(map: &BTreeMap<String, PlayerJson>, key: &str, default: bool) -> bool {
    map.get(key)
        .and_then(PlayerJson::as_bool)
        .unwrap_or(default)
}

#[inline]
pub(crate) fn obj_nested(
    map: &BTreeMap<String, PlayerJson>,
    key: &str,
) -> BTreeMap<String, PlayerJson> {
    map.get(key)
        .and_then(PlayerJson::as_object)
        .cloned()
        .unwrap_or_default()
}

#[inline]
pub(crate) fn json_u32_array_to_amf(v: Option<&PlayerJson>) -> Value {
    v.and_then(PlayerJson::as_array)
        .map(|arr| {
            Value::dense_array(
                arr.iter()
                    .filter_map(|x| x.as_u64().map(|n| Value::Int(n as i32)))
                    .collect(),
            )
        })
        .unwrap_or_else(Value::empty_array)
}

pub(crate) fn triplets_to_amf3(triplets: &[Triplet]) -> Value {
    Value::dense_array(
        triplets
            .iter()
            .map(|&(pt, tid, qty)| {
                Value::dense_array(vec![
                    Value::Int(pt as i32),
                    Value::Int(tid as i32),
                    u64_to_amf3(qty),
                ])
            })
            .collect(),
    )
}

pub(crate) fn add_pass_score(profile: &mut PlayerProfile, state_key: &str, add_score: u64) {
    with_sub_obj_mut(profile, state_key, |m| {
        m.insert(
            "score".into(),
            PlayerJson::from(obj_u64(m, "score", 0).saturating_add(add_score)),
        );
    });
}

pub(crate) fn add_sub_currency(
    profile: &mut PlayerProfile,
    state_key: &str,
    field: &str,
    add_val: u64,
) {
    with_sub_obj_mut(profile, state_key, |m| {
        m.insert(
            field.into(),
            PlayerJson::from(obj_u64(m, field, 0).saturating_add(add_val)),
        );
    });
}

pub(crate) fn add_eight_years_currency(profile: &mut PlayerProfile, field: &str, add_val: u64) {
    let default_base = match field {
        "edict_score" => 200,
        "year_score" => 100,
        "dinner_score" => 50,
        "lucky_ticket" => 5,
        "wheel_ticket" => 2,
        _ => 0,
    };
    with_sub_obj_mut(profile, "eight_years", |m| {
        m.insert(
            field.into(),
            PlayerJson::from(obj_u64(m, field, default_base).saturating_add(add_val)),
        );
    });
}

pub fn grant_triplets(
    profile: &mut PlayerProfile,
    triplets: &[Triplet],
    now_ts: u64,
) -> Result<(BagDelta, Vec<u64>), PlayerError> {
    let mut delta = BagDelta::new();
    let mut hids = Vec::new();
    for &(pt, tid, qty) in triplets {
        if qty == 0 {
            continue;
        }
        let mut grant = |ct: CurrencyType| {
            let _ = profile.grant_currency(ct, qty, now_ts);
        };
        match pt {
            1 => grant(CurrencyType::Copper),
            2 => grant(CurrencyType::Gold),
            3 => grant(CurrencyType::Execution),
            4 if tid >= 10_000 => {
                if let Ok((_, bt)) = classify_template_id(tid) {
                    let cur_len = profile.inventory.bags.get(&bt).map_or(0, BTreeMap::len) as u32;
                    let cur_max = profile
                        .inventory
                        .grid_max_num
                        .get(&bt)
                        .copied()
                        .unwrap_or_else(|| bt.default_max_grids());
                    if cur_len + 2 >= cur_max {
                        profile.inventory.grid_max_num.insert(bt, cur_max + 20);
                    }
                }
                delta.merge(
                    profile
                        .add_item_with_delta(tid, qty.min(u64::from(u32::MAX)) as u32, now_ts)?
                        .1,
                );
            }
            4 if (101..=999).contains(&tid) => {
                for _ in 0..qty.min(10) {
                    if !gserver_data::is_protagonist_htid(tid) {
                        if (profile.heroes.len() as u32) >= profile.max_hero_capacity() {
                            profile.hero_bag_buy_times =
                                profile.hero_bag_buy_times.saturating_add(2);
                        }
                        hids.push(profile.summon_hero(tid, 1)?);
                    }
                }
            }
            4 => {}
            5 | 100 => {
                if tid > 0 && !gserver_data::is_protagonist_htid(tid) {
                    for _ in 0..qty.min(10) {
                        if (profile.heroes.len() as u32) >= profile.max_hero_capacity() {
                            profile.hero_bag_buy_times =
                                profile.hero_bag_buy_times.saturating_add(2);
                        }
                        hids.push(profile.summon_hero(tid, 1)?);
                    }
                }
            }
            6 => grant(CurrencyType::Energy),
            7 => grant(CurrencyType::Fame),
            8 => grant(CurrencyType::GoldBind),
            9 => {
                grant(CurrencyType::Prestige);
                grant(CurrencyType::ArenaCoin);
            }
            10 | 15 => grant(CurrencyType::HeroSoul),
            11 | 17 => grant(CurrencyType::TowerCoin),
            12 => {
                grant(CurrencyType::ClanContri);
                grant(CurrencyType::GuildPoint);
            }
            13 => grant(CurrencyType::BossCoin),
            14 | 23 => {
                grant(CurrencyType::AwakeArmCoin);
                grant(CurrencyType::JewelNum);
            }
            16 => grant(CurrencyType::RebelCoin),
            18 => grant(CurrencyType::PetCoin),
            19 => grant(CurrencyType::WorldCoin),
            20 | 32 => grant(CurrencyType::LordwarCoin),
            21 => grant(CurrencyType::GodarmCoin),
            22 => grant(CurrencyType::GodanimalCoin),
            37 => grant(CurrencyType::HeroSoul),
            73 => add_pass_score(profile, "act_weekly", qty),
            74 => add_pass_score(profile, "act_monthly", qty),
            87 => grant(CurrencyType::VoucherCoin),
            89 => add_sub_currency(profile, "act_hunshi_xilian", "total_score", qty),
            90 => add_pass_score(profile, "act_beauty", qty),
            91 => add_sub_currency(profile, "act_secret_edict", "score", qty),
            92 => add_sub_currency(profile, "act_secret_edict", "ticket", qty),
            93 => add_sub_currency(profile, "act_secret_edict", "token", qty),
            94 => add_eight_years_currency(profile, "edict_score", qty),
            95 => add_eight_years_currency(profile, "lucky_ticket", qty),
            96 => add_eight_years_currency(profile, "year_score", qty),
            97 => add_eight_years_currency(profile, "wheel_ticket", qty),
            99 => grant(CurrencyType::TimeMachineVoucherCoin),
            101 => add_sub_currency(profile, "act_counsellor_xilian", "total_score", qty),
            102 => add_sub_currency(profile, "act_nine_years", "edict_score", qty),
            103 => add_sub_currency(profile, "act_nine_years", "lucky_ticket", qty),
            104 => add_sub_currency(profile, "act_nine_years", "lucky_item", qty),
            105 => add_sub_currency(profile, "battle_pass", "pass_score", qty),
            999 => {
                profile.grant_authentic_exp_no_recalc(qty);
            }
            _ => grant(CurrencyType::Gold),
        }
    }
    Ok((delta, hids))
}

pub(crate) fn mutate_grant<R>(
    ctx: &mut RpcCtx<'_>,
    f: impl FnOnce(&mut PlayerProfile) -> Result<(BagDelta, Vec<u64>, R), PlayerError>,
    make_ret: impl FnOnce(&PlayerProfile, R) -> Value,
) -> RpcResult {
    match ctx.store.mutate_player(ctx.uid, ctx.now_ts, f) {
        Ok((delta, hids, out)) => ctx.finish_sync(
            Some(&delta),
            &hids,
            true,
            Vec::new(),
            Vec::new(),
            false,
            |u| make_ret(u, out),
        ),
        Err(e) => rpc_err(map_player_err(e)),
    }
}

pub(crate) fn mutate_voucher(
    ctx: &mut RpcCtx<'_>,
    tickets: &[u32],
    vip_exp: u64,
    f: impl FnOnce(&mut PlayerProfile) -> Result<(BagDelta, Vec<u64>, S2cEnvelope), PlayerError>,
) -> RpcResult {
    let now_ts = ctx.now_ts;
    let (delta, hids, mod_push) = match ctx.store.mutate_player(ctx.uid, now_ts, |p| {
        let mut d = try_consume_any_voucher_ticket(p, tickets, now_ts)?;
        record_full_recharge_with_festivals(p, vip_exp, now_ts);
        let (d_inner, hids, push) = f(p)?;
        d.merge(d_inner);
        Ok((d, hids, push))
    }) {
        Ok(res) => res,
        Err(e) => return rpc_err(map_player_err(e)),
    };
    resync_gameplay_with_store(ctx.store, ctx.gameplay, ctx.data_store, ctx.uid);
    let updated = ctx.store.get_player(ctx.uid).expect("exists");
    let pid = updated.pid.clone();
    let mut pushes = Vec::new();
    if let Some(hp) = build_new_heroes_env(updated, &hids, ctx.is_tm, ctx.now_i64) {
        pushes.push(hp);
    }
    if let Some(bp) = build_bag_delta_env(&delta, ctx.is_tm, ctx.now_i64) {
        pushes.push(bp);
    }
    pushes.push(build_user_update_env(updated, ctx.is_tm, ctx.now_i64));
    pushes.push(mod_push);
    Some(Ok(PlayerRpcSuccess {
        ret: Value::String("ok".into()),
        caller_pushes: pushes,
        peer_pushes: Vec::new(),
        refresh_roles_pid: Some(pid),
    }))
}

pub(crate) fn try_consume_any_voucher_ticket(
    profile: &mut PlayerProfile,
    ticket_tids: &[u32],
    now_ts: u64,
) -> Result<BagDelta, PlayerError> {
    let mut delta = BagDelta::new();
    for &tid in ticket_tids {
        if tid >= 10_000 && profile.inventory.count_by_template(tid) > 0 {
            let (_, d) = profile.remove_item_by_template_with_delta(tid, 1)?;
            delta.merge(d);
            return Ok(delta);
        }
    }
    let primary = if profile.is_tm_profile() {
        CurrencyType::TimeMachineVoucherCoin
    } else {
        CurrencyType::VoucherCoin
    };
    let secondary = if profile.is_tm_profile() {
        CurrencyType::VoucherCoin
    } else {
        CurrencyType::TimeMachineVoucherCoin
    };
    if profile.currency(primary) >= 1 {
        profile.consume_currency(primary, 1, now_ts)?;
        return Ok(delta);
    }
    if profile.currency(secondary) >= 1 {
        profile.consume_currency(secondary, 1, now_ts)?;
        return Ok(delta);
    }
    Err(PlayerError::InsufficientCurrency {
        currency: primary.vnsg2_key(),
        available: 0,
        required: 1,
    })
}

pub(crate) fn record_full_recharge_with_festivals(
    profile: &mut PlayerProfile,
    gold_equiv: u64,
    now_ts: u64,
) {
    profile.record_recharge_nb(gold_equiv, now_ts);
    unlock_week_gift_by_rmb(profile, (gold_equiv / 10).max(1), now_ts);

    let mut wf = get_sub_obj(profile, "week_fund");
    let mut va_open = obj_nested(&wf, "va_open_time");
    for (idx_k, req_nb) in [("1", 300u64), ("2", 980), ("3", 3_280)] {
        if gold_equiv >= req_nb && obj_u64(&va_open, idx_k, 0) == 0 {
            va_open.insert(idx_k.into(), PlayerJson::from(now_ts));
        }
    }
    wf.insert("va_open_time".into(), PlayerJson::Object(va_open));
    set_sub_obj(profile, "week_fund", wf);

    let mut rf = get_sub_obj(profile, "recharge_fund");
    let mut va_buy = obj_nested(&rf, "va_buy");
    for (idx_k, req_nb) in [("1", 300u64), ("2", 980), ("3", 3_280)] {
        if gold_equiv >= req_nb && obj_u64(&va_buy, idx_k, 0) == 0 {
            va_buy.insert(idx_k.into(), PlayerJson::from(1u32));
        }
    }
    rf.insert("va_buy".into(), PlayerJson::Object(va_buy));
    set_sub_obj(profile, "recharge_fund", rf);

    refresh_month_fund_recharge_state(profile, gold_equiv, now_ts);

    let day_bucket = gserver_player::utc7_day_index(now_ts);
    let mut sign = get_sub_obj(profile, "sign");
    let prev_today = if obj_u64(&sign, "recharge_day_bucket", u64::MAX) == day_bucket {
        obj_u64(&sign, "today_recharge_nb", 0)
    } else {
        sign.remove("va_recharge_sign");
        0
    };
    sign.insert("recharge_day_bucket".into(), PlayerJson::from(day_bucket));
    sign.insert(
        "today_recharge_nb".into(),
        PlayerJson::from(prev_today.saturating_add(gold_equiv)),
    );
    set_sub_obj(profile, "sign", sign);

    let rmb_tier = gold_equiv / 10;
    if SINGLE_RECHARGE_TIERS.contains(&rmb_tier) {
        let lim = gserver_gameplay::festival_rewards::lookup_single_recharge_limit(rmb_tier);
        let mut single = get_sub_obj(profile, "act_single_recharge");
        let tk = rmb_tier.to_string();
        let mut sub = obj_nested(&single, &tk);
        sub.insert(
            "max_num".into(),
            PlayerJson::from(obj_u64(&sub, "max_num", 0).saturating_add(1).min(lim)),
        );
        single.insert(tk, PlayerJson::Object(sub));
        set_sub_obj(profile, "act_single_recharge", single);
    }

    let mut jbp = get_sub_obj(profile, "ju_bao_pen");
    let next_jbp_rmb = obj_u64(&jbp, "gold_num", 0).saturating_add(rmb_tier.max(1));
    let mut jbp_time = obj_nested(&jbp, "va_time");
    for (idx_k, req_rmb) in [("1", 30u64), ("2", 98), ("3", 328)] {
        if next_jbp_rmb >= req_rmb && obj_u64(&jbp_time, idx_k, 0) == 0 {
            jbp_time.insert(idx_k.into(), PlayerJson::from(now_ts));
        }
    }
    jbp.insert("gold_num".into(), PlayerJson::from(next_jbp_rmb));
    jbp.insert("va_time".into(), PlayerJson::Object(jbp_time));
    set_sub_obj(profile, "ju_bao_pen", jbp);

    let mut syf = get_sub_obj(profile, "six_year_fund");
    let mut syf_rech = obj_nested(&syf, "recharge");
    for (idx_k, req_nb) in [
        ("1", 300u64),
        ("2", 680),
        ("3", 1_280),
        ("4", 3_280),
        ("5", 6_480),
    ] {
        if gold_equiv >= req_nb && obj_u64(&syf_rech, idx_k, 0) == 0 {
            syf_rech.insert(idx_k.into(), PlayerJson::from(now_ts));
        }
    }
    syf.insert("recharge".into(), PlayerJson::Object(syf_rech));
    set_sub_obj(profile, "six_year_fund", syf);
}

// ============================================================================
// Module State Builders & Mutators
// ============================================================================

/// Compute canonical `activityFestivalCeremony` state (score, recharge, dt_score_time,
/// `va_score`, `va_recharge`), migrating any legacy `rotating_event_state` keys and
/// incorporating tracked Gold spend (`consume_gold_total`) + daily task 100-pt bonus (+4500 EXP).
pub(crate) fn festival_ceremony_effective(
    p: &PlayerProfile,
    now_ts: u64,
) -> (
    u64,
    u64,
    u64,
    u64,
    BTreeMap<String, PlayerJson>,
    BTreeMap<String, PlayerJson>,
) {
    let st = sub_obj_ref(p, "act_festival_ceremony");
    let mut vs = obj_nested(st, "va_score");
    let mut vr = obj_nested(st, "va_recharge");
    let legacy = nested_ref(
        sub_obj_ref(p, "rotating_event_state"),
        "activityFestivalCeremony",
    );
    for (k, v) in legacy {
        if v.as_u64().unwrap_or(0) == 0 {
            continue;
        }
        if let Some(id) = k.strip_prefix("activityFestivalCeremony.fetchScoreReward_") {
            vs.entry(id.to_owned())
                .or_insert_with(|| PlayerJson::from(1u32));
        } else if let Some(id) = k.strip_prefix("activityFestivalCeremony.fetchRechargeReward_") {
            vr.entry(id.to_owned())
                .or_insert_with(|| PlayerJson::from(1u32));
        }
    }
    let today = gserver_player::utc7_day_index(now_ts);
    let gold_spent = obj_u64(&p.event_state, "consume_gold_total", 0);
    let last_gold = obj_u64(st, "last_consume_gold", 0);
    let mut score_num = obj_u64(st, "score_num", 0);
    if gold_spent > last_gold {
        score_num = score_num.saturating_add(gold_spent - last_gold);
    }
    let mut dt_time = obj_u64(st, "dt_score_time", 0);
    let dt_pts = p
        .raffle_state
        .get("gp_daily_task")
        .and_then(PlayerJson::as_object)
        .filter(|m| obj_u64(m, "day_bucket", 0) == today)
        .map_or(0, |m| obj_u64(m, "active_points", 0));
    if dt_pts >= 100 && (dt_time == 0 || gserver_player::utc7_day_index(dt_time) != today) {
        score_num = score_num.saturating_add(4_500);
        dt_time = now_ts;
    }
    let rech_num =
        obj_u64(st, "recharge_num", p.gold_recharge_accum_all).max(p.gold_recharge_accum_all);
    (score_num, rech_num, dt_time, gold_spent, vs, vr)
}
