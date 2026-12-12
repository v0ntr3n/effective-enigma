use gserver_gameplay::state_sync::{player_json_to_amf3, u64_to_amf3};
use gserver_player::{JsonValue as PlayerJson, PlayerProfile};
use gserver_protocol::Value;
use std::collections::BTreeMap;

use crate::event_pay::helpers::{
    json_u32_array_to_amf, nested_amf_ref, nested_ref, obj_bool, obj_u64, sub_obj_ref,
};
use crate::rpc_ctx::vmap;

pub(crate) fn build_open_carnival_achieve_value(
    profile: &PlayerProfile,
    state_key: &str,
    week: u8,
) -> Value {
    // CRITICAL (`mod_activitySevenDay.lua`, `mod_actSevenDayTwo.lua`, `mod_actThirtyDay.lua`):
    // Top-level payload MUST be a map of day strings `"1"`..`"N"` where N matches the authentic
    // DB row count (7 for Week 1, 7 for Week 2, 16 for Week 3) and EVERY achieveId comes from
    // `activity_open_carnival{,2,3}` (never synthetic suffixes from `st["claimed"]`).
    let st = sub_obj_ref(profile, state_key);
    let daily_claimed = nested_ref(st, "daily_claimed");
    let discount_claimed = nested_ref(st, "discount_claimed");
    let recharge_claimed = nested_ref(st, "recharge_claimed");
    let active_claimed = nested_ref(st, "active_claimed");
    let active_two_bought = nested_ref(st, "active_two_bought");
    let rmb = (profile.gold_recharge_accum_all / 10) as i32;
    let build_ach_list = |ids: &[u32]| -> Value {
        Value::dense_array(
            ids.iter()
                .map(|&id| {
                    let is_recv = i32::from(obj_u64(active_claimed, &id.to_string(), 0) > 0);
                    vmap!(
                        "achieveId" => id as i32,
                        "isGet" => 1,
                        "isReceive" => is_recv,
                        "number" => 999_999,
                    )
                })
                .collect(),
        )
    };

    Value::map(
        gserver_data::open_carnival::open_carnival_days(week)
            .iter()
            .map(|spec| {
                let dk = spec.day.to_string();
                let is_daily = i32::from(obj_u64(daily_claimed, &dk, 0) > 0);
                let is_disc = i32::from(obj_u64(discount_claimed, &dk, 0) > 0);
                let day_rech = json_u32_array_to_amf(recharge_claimed.get(&dk));
                let active_two = if week == 1 {
                    build_ach_list(spec.active_two_ids)
                } else {
                    let day_bought = nested_ref(active_two_bought, &dk);
                    Value::map(spec.active_two_ids.iter().map(|&dis_id| {
                        let k = dis_id.to_string();
                        let n = obj_u64(day_bought, &k, 0) as i32;
                        (k, Value::Int(n))
                    }))
                };
                (
                    dk,
                    vmap!(
                        "daily_reward" => is_daily,
                        "discount" => is_disc,
                        "recharge" => vmap!(
                            "reward" => day_rech,
                            "recharge_num" => rmb,
                        ),
                        "active_one" => build_ach_list(spec.active_one_ids),
                        "active_two" => active_two,
                        "active_three" => build_ach_list(spec.active_three_ids),
                    ),
                )
            }),
    )
}

pub(crate) fn build_double_gift_info_value(profile: &PlayerProfile) -> Value {
    let st = sub_obj_ref(profile, "act_double_gift");
    let vouchers = nested_ref(st, "vouchers");
    let exchanged = nested_ref(st, "exchanged");
    let score = obj_u64(st, "integral_num", obj_u64(st, "total_score", 0)) as i32;
    let gold_num = obj_u64(st, "gold_num", profile.gold_recharge_accum_all);
    let gift_items: Vec<Value> = (1..=32u32)
        .map(|idx| {
            let k = idx.to_string();
            let is_buy = obj_u64(vouchers, &k, 0) > 0;
            let is_ex = obj_u64(exchanged, &k, 0) > 0;
            vmap!("is_buy" => is_buy, "is_exchange" => is_ex)
        })
        .collect();
    vmap!(
        "total_score" => score,
        "integral_num" => score,
        "total_pay" => u64_to_amf3(gold_num),
        "gold_num" => u64_to_amf3(gold_num),
        "gift_data" => Value::dense_array(gift_items),
        "score_data" => Value::empty_array(),
        "reward_list" => Value::empty_array(),
    )
}

pub(crate) fn build_festival_activity_info_value(profile: &PlayerProfile) -> Value {
    let st = sub_obj_ref(profile, "act_festival_activity");
    let rmb_num = (profile.gold_recharge_accum_all / 100) as i32;
    Value::map((1..=10u32).map(|grp| {
        let gk = grp.to_string();
        let g_st = nested_ref(st, &gk);
        let task_claimed = nested_ref(g_st, "va_task");
        let rech_saved = nested_ref(g_st, "va_recharge");

        let va_recharge = Value::map((1..=64u32).map(|id| {
            let ik = id.to_string();
            let r_sub = nested_ref(rech_saved, &ik);
            let recv_n = obj_u64(r_sub, "received_num", 0) as i32;
            let rech_n = obj_u64(r_sub, "recharged_num", 0) as i32;
            (
                ik,
                vmap!(
                    "received_num" => recv_n,
                    "recharged_num" => rech_n.max(if rmb_num > 0 { 1 } else { 0 }),
                ),
            )
        }));

        let mut task_entries: Vec<(String, Value)> = vec![("num".into(), Value::empty_array())];
        for (tk, tv) in task_claimed {
            if tk != "num" {
                task_entries.push((tk.clone(), player_json_to_amf3(tv)));
            }
        }

        (
            gk,
            vmap!(
                "va_login" => nested_amf_ref(g_st, "va_login"),
                "va_recharge" => va_recharge,
                "va_task" => Value::map(task_entries),
                "va_discount" => nested_amf_ref(g_st, "va_discount"),
                "va_exchange" => nested_amf_ref(g_st, "va_exchange"),
            ),
        )
    }))
}

pub(crate) fn build_xilian_act_info_value(profile: &PlayerProfile, state_key: &str) -> Value {
    let st = sub_obj_ref(profile, state_key);
    let saved_tasks = nested_ref(st, "task_list");
    let saved_ach = nested_ref(st, "achievement_list");
    let saved_gifts = nested_ref(st, "gift_list");
    let saved_tot = nested_ref(st, "total_recharge_list");

    let task_list = Value::map((1..=60u32).map(|id| {
        let k = id.to_string();
        let sub = nested_ref(saved_tasks, &k);
        (
            k,
            vmap!(
                "rate" => obj_u64(sub, "rate", 0) as i32,
                "status" => obj_u64(sub, "status", 1).max(1) as i32,
            ),
        )
    }));
    let achievement_list = Value::map((1..=60u32).map(|id| {
        let k = id.to_string();
        let v = obj_u64(saved_ach, &k, 1).max(1) as i32;
        (k, Value::Int(v))
    }));
    let gift_list = Value::map((1..=40u32).map(|id| {
        let k = id.to_string();
        let v = obj_u64(saved_gifts, &k, 0) as i32;
        (k, Value::Int(v))
    }));
    let total_recharge_list = Value::map((1..=30u32).map(|id| {
        let k = id.to_string();
        let v = obj_u64(saved_tot, &k, 1).max(1) as i32;
        (k, Value::Int(v))
    }));

    let saved_fund = nested_ref(st, "fund_info");
    let saved_charge = nested_ref(st, "charge_list");
    let charge_list = Value::map((1..=30u32).map(|id| {
        let k = id.to_string();
        let claimed = obj_bool(saved_charge, &k, false) || obj_u64(saved_charge, &k, 0) > 0;
        (k, Value::Bool(claimed))
    }));
    let total_score = obj_u64(st, "total_score", 0) as i32;
    let use_score = obj_u64(st, "use_score", 0) as i32;
    vmap!(
        "use_score" => use_score,
        "total_score" => total_score,
        "score" => (total_score - use_score).max(0),
        "next_box_id" => obj_u64(st, "next_box_id", 1).max(1) as i32,
        "score_box_round" => obj_u64(st, "score_box_round", 1).max(1) as i32,
        "score_box_list" => nested_amf_ref(st, "score_box_list"),
        "task_list" => task_list,
        "achievement_list" => achievement_list,
        "gift_list" => gift_list,
        "fund_high" => obj_bool(st, "fund_high", false),
        "activity_day" => obj_u64(st, "activity_day", 1).max(1) as i32,
        "fund_info" => vmap!(
            "1" => nested_amf_ref(saved_fund, "1"),
            "2" => nested_amf_ref(saved_fund, "2"),
        ),
        "charge_num" => if state_key == "act_counsellor_xilian" {
            u64_to_amf3(obj_u64(st, "charge_num", profile.gold_recharge_accum_all.saturating_mul(400)))
        } else {
            Value::Int((profile.gold_recharge_accum_all / 10) as i32)
        },
        "charge_list" => charge_list,
        "total_recharge_list" => total_recharge_list,
    )
}

// Declarative `*.getInfo` Descriptor Table + `FieldSpec` Evaluator (Task 1c)
// ============================================================================

pub(crate) enum FieldSpec {
    ConstInt(i32),
    ConstStr(&'static str),
    EmptyArr,
    DenseInts(&'static [i32]),
    Int(&'static str, u64, u64),
    U64(&'static str, u64),
    PassScore(u64),
    NonZeroBool(&'static str),
    Nested(&'static str),
    DailyTaskMap(&'static str, bool),
    NestedEmptyObjs(&'static str, &'static [&'static str]),
    NestedDefaults(&'static str, &'static [(&'static str, u32)]),
    EdictDefaults(&'static str, u32),
    SignDefaults(&'static str, u32),
    U32Arr(&'static str),
    MapKeysU32Arr(&'static str),
    Bool(&'static str, bool),
    NestedLen(&'static str),
    TopEventU64(&'static str, u64),
    TopEventRmbOrAccum(&'static str),
    RechargeAll,
    RechargeDiv10,
    CurMonthDay,
    SubMap(&'static [(&'static str, FieldSpec)]),
}

impl FieldSpec {
    pub(crate) fn eval(
        &self,
        profile: &PlayerProfile,
        st: &BTreeMap<String, PlayerJson>,
        now_ts: u64,
    ) -> Value {
        match *self {
            Self::ConstInt(n) => Value::Int(n),
            Self::ConstStr(s) => Value::String(s.into()),
            Self::EmptyArr => Value::empty_array(),
            Self::DenseInts(xs) => Value::dense_array(xs.iter().map(|&n| Value::Int(n)).collect()),
            Self::Int(k, def, min_v) => Value::Int(obj_u64(st, k, def).max(min_v) as i32),
            Self::U64(k, def) => u64_to_amf3(obj_u64(st, k, def)),
            Self::PassScore(per_task) => {
                let saved = obj_u64(st, "score", 0);
                let task_cnt = nested_ref(st, "vaTask")
                    .values()
                    .filter(|v| v.as_bool().unwrap_or(false) || v.as_u64().unwrap_or(0) > 0)
                    .count() as u64;
                let max_chest = nested_ref(st, "vaScore")
                    .iter()
                    .filter(|(_, v)| v.as_bool().unwrap_or(false) || v.as_u64().unwrap_or(0) > 0)
                    .filter_map(|(k, _)| k.parse::<u64>().ok())
                    .max()
                    .unwrap_or(0);
                u64_to_amf3(
                    saved
                        .max(task_cnt.saturating_mul(per_task))
                        .max(max_chest.saturating_mul(100)),
                )
            }
            Self::NonZeroBool(k) => Value::Bool(obj_u64(st, k, 0) > 0),
            Self::Nested(k) => nested_amf_ref(st, k),
            Self::DailyTaskMap(k, is_nine_years) => {
                crate::gameplay_dispatch::build_daily_event_task_map_amf(
                    st,
                    k,
                    is_nine_years,
                    now_ts,
                )
            }
            Self::NestedEmptyObjs(k, keys) => {
                let src = nested_ref(st, k);
                let mut out: BTreeMap<String, Value> = src
                    .iter()
                    .map(|(ek, ev)| (ek.clone(), player_json_to_amf3(ev)))
                    .collect();
                for &ek in keys {
                    out.entry(ek.into()).or_insert_with(Value::empty_array);
                }
                if out.is_empty() {
                    Value::empty_array()
                } else {
                    Value::map(out)
                }
            }
            Self::NestedDefaults(k, defs) => {
                let src = nested_ref(st, k);
                let mut out: BTreeMap<String, Value> = src
                    .iter()
                    .map(|(ek, ev)| (ek.clone(), player_json_to_amf3(ev)))
                    .collect();
                for &(dk, dv) in defs {
                    out.entry(dk.into())
                        .or_insert_with(|| Value::Int(dv as i32));
                }
                if out.is_empty() {
                    Value::empty_array()
                } else {
                    Value::map(out)
                }
            }
            Self::U32Arr(k) => json_u32_array_to_amf(st.get(k)),
            Self::MapKeysU32Arr(k) => {
                let mut ids: Vec<u32> = nested_ref(st, k)
                    .iter()
                    .filter(|(_, v)| v.as_u64().unwrap_or(0) > 0 || v.as_bool().unwrap_or(false))
                    .filter_map(|(ek, _)| ek.parse::<u32>().ok())
                    .collect();
                ids.sort_unstable();
                Value::dense_array(ids.into_iter().map(|id| Value::Int(id as i32)).collect())
            }
            Self::Bool(k, def) => Value::Bool(obj_bool(st, k, def) || obj_u64(st, k, 0) > 0),
            Self::NestedLen(k) => Value::Int(nested_ref(st, k).len() as i32),
            Self::TopEventU64(k, def) => u64_to_amf3(
                profile
                    .event_state
                    .get(k)
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(def),
            ),
            Self::TopEventRmbOrAccum(k) => u64_to_amf3(
                profile
                    .event_state
                    .get(k)
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(profile.gold_recharge_accum_all / 10),
            ),
            Self::RechargeAll => u64_to_amf3(profile.gold_recharge_accum_all),
            Self::RechargeDiv10 => u64_to_amf3(profile.gold_recharge_accum_all / 10),
            Self::CurMonthDay => {
                Value::Int(((gserver_player::utc7_day_index(now_ts) % 30) + 1) as i32)
            }
            Self::SubMap(fields) => eval_field_map(profile, st, now_ts, fields),
            Self::EdictDefaults(k, count) => {
                let saved = nested_ref(st, k);
                Value::map((1..=count).map(|id| {
                    let ik = id.to_string();
                    let cell = nested_ref(saved, &ik);
                    (
                        ik,
                        vmap!(
                            "normal" => obj_bool(cell, "normal", false),
                            "high" => obj_bool(cell, "high", false),
                            "rare" => obj_bool(cell, "rare", false),
                        ),
                    )
                }))
            }
            Self::SignDefaults(k, count) => {
                let saved = nested_ref(st, k);
                Value::map((1..=count).map(|id| {
                    let ik = id.to_string();
                    let cell = nested_ref(saved, &ik);
                    let legacy_signed = saved.get(&ik).is_some_and(|v| {
                        v.as_u64().unwrap_or(0) > 0 || v.as_bool().unwrap_or(false)
                    });
                    (
                        ik,
                        vmap!(
                            "sign" => obj_bool(cell, "sign", legacy_signed),
                            "rare" => obj_bool(cell, "rare", false),
                        ),
                    )
                }))
            }
        }
    }
}

pub(crate) fn eval_field_map(
    profile: &PlayerProfile,
    st: &BTreeMap<String, PlayerJson>,
    now_ts: u64,
    fields: &[(&'static str, FieldSpec)],
) -> Value {
    Value::map(
        fields
            .iter()
            .map(|(k, spec)| (*k, spec.eval(profile, st, now_ts))),
    )
}

pub(crate) struct EventInfoSpec {
    pub(crate) methods: &'static [&'static str],
    pub(crate) state_key: &'static str,
    pub(crate) fields: &'static [(&'static str, FieldSpec)],
}

pub(crate) const LOGIN_REWARD_FIELDS: &[(&str, FieldSpec)] = &[
    ("login_num", FieldSpec::Int("login_num", 7, 1)),
    ("maked", FieldSpec::U32Arr("maked")),
];

pub(crate) const MONTH_FUND_FIELDS: &[(&str, FieldSpec)] = &[
    ("va_recharge_time", FieldSpec::Nested("va_recharge_time")),
    ("va_rec_info", FieldSpec::Nested("va_rec_info")),
    ("box_reward", FieldSpec::U64("box_reward", 0)),
    ("all_rechage_reward", FieldSpec::U64("box_reward", 0)),
];
pub(crate) const WEEK_FUND_FIELDS: &[(&str, FieldSpec)] = &[
    ("va_open_time", FieldSpec::Nested("va_open_time")),
    (
        "va_reward",
        FieldSpec::NestedEmptyObjs("va_reward", &["1", "2", "3"]),
    ),
    ("all_reward", FieldSpec::Int("all_reward", 0, 0)),
];
pub(crate) const WEEKLY_PASS_FIELDS: &[(&str, FieldSpec)] = &[
    ("score", FieldSpec::PassScore(50)),
    (
        "daily_task_finish",
        FieldSpec::Int("daily_task_finish", 5, 0),
    ),
    ("recharge", FieldSpec::Int("recharge", 0, 0)),
    ("vaScore", FieldSpec::Nested("vaScore")),
    ("vaTask", FieldSpec::Nested("vaTask")),
];
pub(crate) const MONTHLY_PASS_FIELDS: &[(&str, FieldSpec)] = &[
    ("score", FieldSpec::PassScore(150)),
    ("va_activity_num", FieldSpec::DenseInts(&[100, 100, 100])),
    ("recharge", FieldSpec::Int("recharge", 0, 0)),
    ("vaScore", FieldSpec::Nested("vaScore")),
    ("vaTask", FieldSpec::Nested("vaTask")),
];
