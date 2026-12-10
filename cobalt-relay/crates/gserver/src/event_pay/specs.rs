//! Declarative `*.getInfo` & duplicate-guarded bucket-claim spec tables
//! indexed in O(1) via `LazyLock<HashMap<&'static str, usize>>`.

use std::collections::{BTreeMap, HashMap};
use std::sync::LazyLock;

use gserver_player::{JsonValue as PlayerJson, PlayerError, PlayerProfile};
use gserver_protocol::{RpcRequest, Value};

use crate::bridge::{player_json_to_amf3, u64_to_amf3};
use crate::player_rpcs::{
    arg_val, parse_optional_positive_u32, rpc_err, rpc_ok, vmap, RpcCtx, RpcResult,
};

use super::helpers::{
    build_active_task_shop_shop_info, build_eight_years_info, build_month_card_info_value,
    build_quarter_info_value, build_sign_info_value, build_single_recharge_value, empty_json_map,
    get_sub_obj, grant_triplets, json_map_to_amf, json_u32_array_to_amf, nested_amf_ref,
    nested_ref, obj_bool, obj_nested, obj_u64, set_sub_obj, sub_obj_ref, NormalizedDailyState,
    Triplet,
};

fn build_open_carnival_achieve_value(
    profile: &PlayerProfile,
    state_key: &str,
    max_days: u32,
) -> Value {
    // CRITICAL (`mod_activitySevenDay.lua:131,159`, `mod_activitySevenDayTwo`, `mod_actThirtyDay`):
    // Top-level payload MUST be a map of day strings `"1"`..`"max_days"` where EVERY value is a Table!
    // Never insert flat scalar fields (`"day": 7`, `"active_point": 100`, `"ret": "ok"`) at top level!
    let st = sub_obj_ref(profile, state_key);
    let daily_claimed = nested_ref(st, "daily_claimed");
    let discount_claimed = nested_ref(st, "discount_claimed");
    let recharge_claimed = nested_ref(st, "recharge_claimed");
    let rmb = (profile.gold_recharge_accum_all / 10) as i32;

    Value::map((1..=max_days).map(|day| {
        let dk = day.to_string();
        let is_daily = if obj_u64(daily_claimed, &dk, 0) > 0 { 1 } else { 0 };
        let is_disc = if obj_u64(discount_claimed, &dk, 0) > 0 { 1 } else { 0 };
        let day_rech = json_u32_array_to_amf(recharge_claimed.get(&dk));
        (
            dk,
            vmap!(
                "daily_reward" => is_daily,
                "discount" => is_disc,
                "recharge" => vmap!(
                    "reward" => day_rech,
                    "recharge_num" => rmb,
                ),
                "active_one" => Value::empty_array(),
                "active_two" => Value::empty_array(),
                "active_three" => Value::empty_array(),
            ),
        )
    }))
}

fn build_double_gift_info_value(profile: &PlayerProfile) -> Value {
    let st = sub_obj_ref(profile, "act_double_gift");
    let vouchers = nested_ref(st, "vouchers");
    let exchanged = nested_ref(st, "exchanged");
    let score = obj_u64(st, "integral_num", obj_u64(st, "total_score", 0)) as i32;
    let gold_num = obj_u64(st, "gold_num", profile.gold_recharge_accum_all);
    let gift_items: Vec<Value> = (1..=32u32)
        .map(|idx| {
            let k = idx.to_string();
            let is_buy = if obj_u64(vouchers, &k, 0) > 0 { 1 } else { 0 };
            let is_ex = if obj_u64(exchanged, &k, 0) > 0 { 1 } else { 0 };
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

fn build_festival_activity_info_value(profile: &PlayerProfile) -> Value {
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

fn build_xilian_act_info_value(profile: &PlayerProfile, state_key: &str) -> Value {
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
        "fund_info" => Value::dense_array(vec![Value::empty_array(), Value::empty_array()]),
        "charge_num" => if state_key == "act_counsellor_xilian" {
            u64_to_amf3(obj_u64(st, "charge_num", profile.gold_recharge_accum_all.saturating_mul(400)))
        } else {
            Value::Int((profile.gold_recharge_accum_all / 10) as i32)
        },
        "total_recharge_list" => total_recharge_list,
    )
}


// Declarative `*.getInfo` Descriptor Table + `FieldSpec` Evaluator (Task 1c)
// ============================================================================

enum FieldSpec {
    ConstInt(i32),
    ConstStr(&'static str),
    EmptyArr,
    DenseInts(&'static [i32]),
    Int(&'static str, u64, u64),
    U64(&'static str, u64),
    NonZeroBool(&'static str),
    Nested(&'static str),
    NestedEmptyObjs(&'static str, &'static [&'static str]),
    NestedDefaults(&'static str, &'static [(&'static str, u32)]),
    U32Arr(&'static str),
    NestedLen(&'static str),
    TopEventU64(&'static str, u64),
    TopEventRmbOrAccum(&'static str),
    RechargeAll,
    RechargeDiv10,
    CurMonthDay,
    NowOffset(i64),
    SubMap(&'static [(&'static str, FieldSpec)]),
}

impl FieldSpec {
    fn eval(&self, profile: &PlayerProfile, st: &BTreeMap<String, PlayerJson>, now_ts: u64) -> Value {
        match *self {
            Self::ConstInt(n) => Value::Int(n),
            Self::ConstStr(s) => Value::String(s.into()),
            Self::EmptyArr => Value::empty_array(),
            Self::DenseInts(xs) => Value::dense_array(xs.iter().map(|&n| Value::Int(n)).collect()),
            Self::Int(k, def, min_v) => Value::Int(obj_u64(st, k, def).max(min_v) as i32),
            Self::U64(k, def) => u64_to_amf3(obj_u64(st, k, def)),
            Self::NonZeroBool(k) => Value::Bool(obj_u64(st, k, 0) > 0),
            Self::Nested(k) => nested_amf_ref(st, k),
            Self::NestedEmptyObjs(k, keys) => {
                let src = nested_ref(st, k);
                let mut out: BTreeMap<String, Value> = src
                    .iter()
                    .map(|(ek, ev)| (ek.clone(), player_json_to_amf3(ev)))
                    .collect();
                for &ek in keys {
                    out.entry(ek.into()).or_insert_with(Value::empty_array);
                }
                if out.is_empty() { Value::empty_array() } else { Value::map(out) }
            }
            Self::NestedDefaults(k, defs) => {
                let src = nested_ref(st, k);
                let mut out: BTreeMap<String, Value> = src
                    .iter()
                    .map(|(ek, ev)| (ek.clone(), player_json_to_amf3(ev)))
                    .collect();
                for &(dk, dv) in defs {
                    out.entry(dk.into()).or_insert_with(|| Value::Int(dv as i32));
                }
                if out.is_empty() { Value::empty_array() } else { Value::map(out) }
            }
            Self::U32Arr(k) => json_u32_array_to_amf(st.get(k)),
            Self::NestedLen(k) => Value::Int(nested_ref(st, k).len() as i32),
            Self::TopEventU64(k, def) => u64_to_amf3(profile.event_state.get(k).and_then(PlayerJson::as_u64).unwrap_or(def)),
            Self::TopEventRmbOrAccum(k) => u64_to_amf3(
                profile.event_state.get(k).and_then(PlayerJson::as_u64).unwrap_or(profile.gold_recharge_accum_all / 10),
            ),
            Self::RechargeAll => u64_to_amf3(profile.gold_recharge_accum_all),
            Self::RechargeDiv10 => u64_to_amf3(profile.gold_recharge_accum_all / 10),
            Self::CurMonthDay => Value::Int((((now_ts / 86_400) % 30) + 1) as i32),
            Self::NowOffset(off) => u64_to_amf3((now_ts as i64 + off).max(0) as u64),
            Self::SubMap(fields) => eval_field_map(profile, st, now_ts, fields),
        }
    }
}

fn eval_field_map(
    profile: &PlayerProfile,
    st: &BTreeMap<String, PlayerJson>,
    now_ts: u64,
    fields: &[(&'static str, FieldSpec)],
) -> Value {
    Value::map(fields.iter().map(|(k, spec)| (*k, spec.eval(profile, st, now_ts))))
}

pub(super) struct EventInfoSpec {
    pub(super) methods: &'static [&'static str],
    pub(super) state_key: &'static str,
    fields: &'static [(&'static str, FieldSpec)],
}

const LOGIN_REWARD_FIELDS: &[(&str, FieldSpec)] = &[
    ("login_num", FieldSpec::Int("login_num", 7, 1)),
    ("maked", FieldSpec::U32Arr("maked")),
];

const MONTH_FUND_FIELDS: &[(&str, FieldSpec)] = &[
    ("va_recharge_time", FieldSpec::Nested("va_recharge_time")),
    ("va_rec_info", FieldSpec::Nested("va_rec_info")),
    ("box_reward", FieldSpec::U64("box_reward", 0)),
    ("all_rechage_reward", FieldSpec::U64("box_reward", 0)),
];
const WEEK_FUND_FIELDS: &[(&str, FieldSpec)] = &[
    ("va_open_time", FieldSpec::Nested("va_open_time")),
    ("va_reward", FieldSpec::NestedEmptyObjs("va_reward", &["1", "2", "3"])),
    ("all_reward", FieldSpec::Int("all_reward", 0, 0)),
];
const WEEKLY_PASS_FIELDS: &[(&str, FieldSpec)] = &[
    ("score", FieldSpec::U64("score", 0)),
    ("daily_task_finish", FieldSpec::ConstInt(5)),
    ("recharge", FieldSpec::Int("recharge", 0, 0)),
    ("vaScore", FieldSpec::Nested("vaScore")),
    ("vaTask", FieldSpec::Nested("vaTask")),
];
const MONTHLY_PASS_FIELDS: &[(&str, FieldSpec)] = &[
    ("score", FieldSpec::U64("score", 0)),
    ("va_activity_num", FieldSpec::DenseInts(&[100, 100, 100])),
    ("recharge", FieldSpec::Int("recharge", 0, 0)),
    ("vaScore", FieldSpec::Nested("vaScore")),
    ("vaTask", FieldSpec::Nested("vaTask")),
];

const RECHARGE_DOUBLE_GIFT_FIELDS: &[(&str, FieldSpec)] = &[
    ("ret", FieldSpec::ConstStr("ok")),
    ("recharge_num", FieldSpec::RechargeDiv10),
    ("received", FieldSpec::Nested("received")),
];

pub(super) static EVENT_INFO_SPECS: &[EventInfoSpec] = &[
    EventInfoSpec {
        methods: &["loginReward.getInfo", "loginReward_1.getInfo", "mergeLoginReward.getInfo"],
        state_key: "login_reward",
        fields: LOGIN_REWARD_FIELDS,
    },
    EventInfoSpec { methods: &["activityMonthFund.getInfo"], state_key: "month_fund", fields: MONTH_FUND_FIELDS },
    EventInfoSpec { methods: &["activityWeekFund.getInfo"], state_key: "week_fund", fields: WEEK_FUND_FIELDS },
    EventInfoSpec { methods: &["activityWeekly.getInfo"], state_key: "act_weekly", fields: WEEKLY_PASS_FIELDS },
    EventInfoSpec { methods: &["activityMonthly.getInfo"], state_key: "act_monthly", fields: MONTHLY_PASS_FIELDS },
    EventInfoSpec { methods: &["activityBeauty.getInfo"], state_key: "act_beauty", fields: MONTHLY_PASS_FIELDS },
    EventInfoSpec {
        methods: &["superSign.getInfo", "superCheckin.getInfo"],
        state_key: "super_sign",
        fields: &[
            ("cur_day", FieldSpec::CurMonthDay),
            ("acc_num", FieldSpec::NestedLen("acc_claimed")),
            ("sign_num", FieldSpec::Int("sign_count", 0, 0)),
            ("signed_days", FieldSpec::Nested("signed")),
            ("va_sign", FieldSpec::Nested("signed")),
            ("va_acc", FieldSpec::Nested("acc_claimed")),
        ],
    },
    EventInfoSpec {
        methods: &["activityRechargeFund.getInfo"],
        state_key: "recharge_fund",
        fields: &[("va_buy", FieldSpec::Nested("va_buy")), ("va_receive", FieldSpec::Nested("va_receive"))],
    },
    EventInfoSpec {
        methods: &["activityActiveTaskShop.getTaskInfo"],
        state_key: "active_task_shop",
        fields: &[
            ("daily_execution", FieldSpec::ConstInt(500)),
            ("active_point", FieldSpec::ConstInt(1_000)),
            ("daily_task_list", FieldSpec::Nested("daily_task_list")),
            ("active_task_list", FieldSpec::Nested("active_task_list")),
        ],
    },
    EventInfoSpec {
        methods: &["activityBattlePass.getInfo"],
        state_key: "battle_pass",
        fields: &[
            ("pass_id", FieldSpec::Int("pass_id", 0, 0)),
            ("pass_score", FieldSpec::Int("pass_score", 500, 0)),
            ("pass_info", FieldSpec::Nested("pass_info")),
        ],
    },
    EventInfoSpec {
        methods: &["activityLimit.getInfo"],
        state_key: "act_limit",
        fields: &[
            ("ret", FieldSpec::ConstStr("ok")),
            ("received", FieldSpec::Nested("received")),
            ("progress", FieldSpec::Nested("progress")),
        ],
    },
    EventInfoSpec { methods: &["activityRechargeDouble.getInfo"], state_key: "act_recharge_double", fields: RECHARGE_DOUBLE_GIFT_FIELDS },
    EventInfoSpec { methods: &["activityRechargeGift.getInfo"], state_key: "act_recharge_gift", fields: RECHARGE_DOUBLE_GIFT_FIELDS },
    EventInfoSpec {
        methods: &["activityDailyFundDraw.getInfo"],
        state_key: "act_daily_fund_draw",
        fields: &[
            ("lottery_ticket_num", FieldSpec::Int("lottery_ticket_num", 0, 0)),
            ("cur_round", FieldSpec::Int("cur_round", 1, 1)),
            ("cur_floor", FieldSpec::Int("cur_floor", 1, 1)),
            ("lottery_total_num", FieldSpec::Int("lottery_total_num", 0, 0)),
            ("reward_list", FieldSpec::Nested("reward_list")),
            ("selected_items", FieldSpec::Nested("selected_items")),
        ],
    },
    EventInfoSpec {
        methods: &["activityDailyFundDraw.getSignInfo"],
        state_key: "act_daily_fund_draw",
        fields: &[
            ("day", FieldSpec::Int("day", 1, 1)),
            ("sign_list", FieldSpec::Nested("sign_list")),
            ("fund_sum", FieldSpec::Int("fund_sum", 1000, 0)),
            ("principal_rebate", FieldSpec::Int("principal_rebate", 0, 0)),
            ("fund_received", FieldSpec::Int("fund_received", 0, 0)),
        ],
    },
    EventInfoSpec {
        methods: &["activityDailyFundDraw.getPoolInfo"],
        state_key: "act_daily_fund_draw",
        fields: &[("fund_sum", FieldSpec::Int("fund_sum", 1000, 0)), ("fund_own", FieldSpec::Int("principal_rebate", 0, 0))],
    },
    EventInfoSpec {
        methods: &["activity9Years.getInfo"],
        state_key: "act_nine_years",
        fields: &[
            (
                "login",
                FieldSpec::SubMap(&[
                    ("act_day", FieldSpec::Int("act_day", 1, 1)),
                    ("high_status", FieldSpec::Int("login_high", 0, 0)),
                    ("rare_status", FieldSpec::Int("login_rare", 0, 0)),
                    ("login_info", FieldSpec::Nested("login_info")),
                    ("all_status", FieldSpec::Int("login_all", 0, 0)),
                ]),
            ),
            ("memory", FieldSpec::Nested("memory")),
            (
                "edict",
                FieldSpec::SubMap(&[
                    ("edict_score", FieldSpec::Int("edict_score", 0, 0)),
                    ("edict_info", FieldSpec::Nested("edict_info")),
                    ("box_open_num", FieldSpec::Int("box_open_num", 0, 0)),
                    ("high_status", FieldSpec::Int("edict_high", 0, 0)),
                    ("rare_status", FieldSpec::Int("edict_rare", 0, 0)),
                    ("all_status", FieldSpec::Int("edict_all", 0, 0)),
                ]),
            ),
            ("task", FieldSpec::Nested("task")),
            (
                "total_recharge",
                FieldSpec::SubMap(&[
                    ("total_recharge_num", FieldSpec::RechargeDiv10),
                    ("recharge_reward", FieldSpec::Nested("recharge_reward")),
                ]),
            ),
            (
                "lucky",
                FieldSpec::SubMap(&[
                    ("lucky_ticket", FieldSpec::Int("lucky_ticket", 0, 0)),
                    ("lucky_item", FieldSpec::Int("lucky_item", 0, 0)),
                    ("lucky_score", FieldSpec::Int("lucky_score", 0, 0)),
                    ("lucky_score_reward", FieldSpec::Nested("lucky_score_reward")),
                ]),
            ),
            (
                "cake",
                FieldSpec::SubMap(&[
                    ("personal_score", FieldSpec::Int("personal_score", 0, 0)),
                    ("cross_guild_score", FieldSpec::Int("cross_guild_score", 0, 0)),
                    ("target_reward", FieldSpec::Nested("target_reward")),
                    ("cake_exchange_info", FieldSpec::Nested("cake_exchange_info")),
                ]),
            ),
            ("exchange", FieldSpec::Nested("exchange")),
            ("gift_info", FieldSpec::Nested("gift_info")),
        ],
    },
    EventInfoSpec {
        methods: &["activity9Years.getCakeBagStatus"],
        state_key: "act_nine_years",
        fields: &[("get_num", FieldSpec::Int("cake_bag_get_num", 0, 0)), ("day_num", FieldSpec::Int("cake_bag_day_num", 0, 0))],
    },
    EventInfoSpec {
        methods: &["activity9Years.getCakeScoreInfo"],
        state_key: "act_nine_years",
        fields: &[("personal_score", FieldSpec::Int("personal_score", 0, 0)), ("guild_score", FieldSpec::Int("cross_guild_score", 0, 0))],
    },
    EventInfoSpec {
        methods: &["activity9Years.getRankList"],
        state_key: "act_nine_years",
        fields: &[("my_rank", FieldSpec::ConstInt(1)), ("my_score", FieldSpec::Int("personal_score", 0, 0)), ("rank_list", FieldSpec::EmptyArr)],
    },
    EventInfoSpec {
        methods: &["activityHeroesTreasure.getInfo"],
        state_key: "act_heroes_treasure",
        fields: &[
            ("buy_num", FieldSpec::Int("buy_num", 0, 0)),
            ("layer_id", FieldSpec::Int("layer_id", 1, 1)),
            ("ultimate_prize_idx", FieldSpec::Int("ultimate_prize_idx", 0, 0)),
            ("prize_info", FieldSpec::Nested("prize_info")),
            ("golds_num", FieldSpec::RechargeAll),
            ("recharge", FieldSpec::Nested("recharge")),
            ("task", FieldSpec::Nested("task")),
        ],
    },
    EventInfoSpec {
        methods: &["activityPowerWheel.getInfo"],
        state_key: "act_power_wheel",
        fields: &[
            ("integral_total", FieldSpec::Int("integral_total", 0, 0)),
            ("integral_today", FieldSpec::Int("integral_today", 0, 0)),
            ("va_box", FieldSpec::Nested("va_box")),
            ("va_free_num", FieldSpec::NestedDefaults("va_free_num", &[("1", 1), ("2", 1)])),
            ("va_num", FieldSpec::NestedDefaults("va_num", &[("1", 0), ("2", 0)])),
        ],
    },
    EventInfoSpec {
        methods: &["activitySecretEdict.getInfo"],
        state_key: "act_secret_edict",
        fields: &[
            ("score", FieldSpec::Int("score", 0, 0)),
            ("act_day", FieldSpec::Int("act_day", 1, 1)),
            ("edict_info", FieldSpec::Nested("edict_info")),
            ("sign_info", FieldSpec::Nested("sign_info")),
            ("task_info", FieldSpec::Nested("task_info")),
            ("gift_info", FieldSpec::Nested("gift_info")),
            ("gift_recv_reward", FieldSpec::Nested("gift_recv_reward")),
            ("gift_buy_count", FieldSpec::Int("gift_buy_count", 0, 0)),
        ],
    },
    EventInfoSpec {
        methods: &["activityFestivalFireworks.getInfo"],
        state_key: "act_festival_fireworks",
        fields: &[
            ("va_firework_exchange", FieldSpec::Nested("exchange")),
            ("va_unrecv", FieldSpec::Nested("unrecv")),
            ("va_firework_set", FieldSpec::Nested("set_log")),
            ("recv_times", FieldSpec::Int("recv_times", 0, 0)),
            ("start_time", FieldSpec::NowOffset(-86_400)),
            ("end_time", FieldSpec::NowOffset(7 * 86_400)),
        ],
    },
    EventInfoSpec {
        methods: &["newYearGift.getInfo"],
        state_key: "act_new_year_gift",
        fields: &[("box_info", FieldSpec::Nested("box_info")), ("recive_info", FieldSpec::Nested("recive_info"))],
    },
    EventInfoSpec {
        methods: &["activityFestivalValentine.getInfo"],
        state_key: "act_festival_valentine",
        fields: &[
            ("point", FieldSpec::Int("point", 0, 0)),
            ("unlock", FieldSpec::Int("unlock", 1, 0)),
            ("va_box", FieldSpec::Nested("va_box")),
            ("total_reward", FieldSpec::Nested("va_box")),
        ],
    },
    EventInfoSpec {
        methods: &["festivalYuanXiao.getInfo"],
        state_key: "act_festival_yuanxiao",
        fields: &[
            ("point", FieldSpec::Int("point", 0, 0)),
            ("va_box", FieldSpec::Nested("va_box")),
            ("va_buy", FieldSpec::Nested("va_buy")),
            ("va_recharge", FieldSpec::Nested("va_recharge")),
        ],
    },
    EventInfoSpec {
        methods: &["activityHeroGift.getInfo"],
        state_key: "act_hero_gift",
        fields: &[("gottenReward", FieldSpec::Nested("gottenReward"))],
    },
    EventInfoSpec {
        methods: &["activityJigsaw.getInfo"],
        state_key: "act_jigsaw",
        fields: &[
            ("love", FieldSpec::Int("love", 0, 0)),
            ("lettreId", FieldSpec::Int("lettreId", 0, 0)),
            ("received", FieldSpec::Nested("received")),
        ],
    },
    EventInfoSpec {
        methods: &["activityRareTreasure.getInfo"],
        state_key: "act_rare_treasure",
        fields: &[
            ("pool_generate", FieldSpec::NonZeroBool("pool_generate")),
            ("received", FieldSpec::Nested("received")),
            ("exchange_recharge", FieldSpec::Nested("exchange_recharge")),
            ("reset_count", FieldSpec::Int("reset_count", 0, 0)),
        ],
    },
    // `opencarnival*.getOpenAchieve` handled in `try_handle_declarative_info` with pure day-table maps!
];

pub(super) static EVENT_INFO_INDEX: LazyLock<HashMap<&'static str, usize>> = LazyLock::new(|| {
    let mut map = HashMap::with_capacity(EVENT_INFO_SPECS.len() + 8);
    for (idx, spec) in EVENT_INFO_SPECS.iter().enumerate() {
        for &method in spec.methods {
            map.entry(method).or_insert(idx);
        }
    }
    map
});

#[inline]
pub(super) fn lookup_event_info_spec(method: &str) -> Option<&'static EventInfoSpec> {
    EVENT_INFO_INDEX.get(method).map(|&idx| &EVENT_INFO_SPECS[idx])
}

fn build_consume_info_value(p: &PlayerProfile) -> Value {
    vmap!(
        "consume_gold" => FieldSpec::TopEventU64("consume_gold_total", 0).eval(p, empty_json_map(), 0),
        "got_rewards" => json_map_to_amf(sub_obj_ref(p, "consume_got")),
    )
}

fn build_accum_recharge_value(p: &PlayerProfile) -> Value {
    vmap!(
        "recharge_gold" => FieldSpec::TopEventRmbOrAccum("act_recharge_rmb").eval(p, empty_json_map(), 0),
        "got_rewards" => json_map_to_amf(sub_obj_ref(p, "recharge_got")),
    )
}

pub(super) fn try_handle_declarative_info(ctx: &mut RpcCtx<'_>, m: &str) -> RpcResult {
    // 1. Pure static replies (no player lookup required)
    let static_ret = match m {
        "activityWeekly.getTodayTaskFinishNum" => Some(Value::Int(5)),
        "activityMonthly.getActivePoint" | "activityBeauty.getActivePoint" => {
            Some(Value::dense_array(vec![Value::Int(100), Value::Int(100), Value::Int(100)]))
        }
        "multipleFunds.getRedDoc" => Some(vmap!("1" => 0, "2" => 0, "3" => 0, "4" => 0)),
        "activity8Years.getDinnerTotalScore" => Some(vmap!("total_score" => 10_050)),
        "activityPowerWheel.getRankInfo" => Some(vmap!(
            "myRank_normal" => 1, "myRank_rich" => 1,
            "rank_normal" => Value::empty_array(), "rank_rich" => Value::empty_array(),
        )),
        "newYearGift.enter" | "newYearGift.leave" => Some(Value::Bool(true)),
        "festivalYuanXiao.getMsg" | "activityRareTreasure.getRecord" => Some(Value::empty_array()),
        "activityHeroGift.enter" => Some(vmap!("receiveList" => Value::empty_array())),
        "crossGuildWar.tryBuyGuildGift"
        | "activityPowerWheel.enterRoom"
        | "activityPowerWheel.leaveRoom"
        | "activityHeroGift.leave"
        | "task.accept"
        | "task.npcVisit" => Some(Value::String("ok".into())),
        _ => None,
    };
    if let Some(ret) = static_ret {
        return rpc_ok(ret);
    }

    // 2. Descriptor-table `EVENT_INFO_SPECS`
    if let Some(spec) = lookup_event_info_spec(m) {
        let now_ts = ctx.now_ts;
        return ctx.read_profile(|p| eval_field_map(p, sub_obj_ref(p, spec.state_key), now_ts, spec.fields));
    }

    // 3. Whole-object, single-field & computed `*.getInfo` descriptor table
    let now_ts = ctx.now_ts;
    match m {
        "discount.getInfo" | "mergeDiscount.getInfo" => {
            ctx.read_profile(|p| json_map_to_amf(sub_obj_ref(p, "festival_discount")))
        }
        "activityDoubleGift.getInfo" => ctx.read_profile(build_double_gift_info_value),
        "opencarnival.getOpenAchieve" => {
            ctx.read_profile(|p| build_open_carnival_achieve_value(p, "open_carnival_1", 7))
        }
        "opencarnivaltwo.getOpenAchieve" => {
            ctx.read_profile(|p| build_open_carnival_achieve_value(p, "open_carnival_2", 14))
        }
        "opencarnivalthree.getOpenAchieve" => {
            ctx.read_profile(|p| build_open_carnival_achieve_value(p, "open_carnival_3", 30))
        }
        "festivalActivity.getInfo" => ctx.read_profile(build_festival_activity_info_value),
        "activityAnniversary6Boss.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_anniv6_boss");
            vmap!(
                "defeat_num" => obj_u64(st, "defeat_num", 0) as i32,
                "buy_num" => obj_u64(st, "buy_num", 0) as i32,
                "va_copy" => vmap!(
                    "va_cur_hp" => vmap!("1" => 1_000_000),
                    "va_max_hp" => vmap!("1" => 1_000_000),
                    "va_player_extra" => Value::empty_array(),
                ),
            )
        }),
        "activityDream.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_dream");
            vmap!(
                "curReward" => obj_u64(st, "curReward", 1).max(1) as i32,
                "curStatus" => obj_u64(st, "curStatus", 0) as i32,
            )
        }),
        "activityHunShiXiLianAct.getInfo" => {
            ctx.read_profile(|p| build_xilian_act_info_value(p, "act_hunshi_xilian"))
        }
        "activityCounsellorXiLian.getInfo" | "activityCounsellorXiLian.getTaskAndAchList" => {
            ctx.read_profile(|p| build_xilian_act_info_value(p, "act_counsellor_xilian"))
        }
        "activityHunShiXiLianAct.getRankList" | "activityCounsellorXiLian.getRankList" => {
            ctx.read_profile(|_p| {
                vmap!(
                    "my_rank" => 1,
                    "my_score" => 0,
                    "rank_list" => Value::empty_array(),
                    "soul_power_list" => Value::empty_array(),
                    "strategy_rank_list" => Value::empty_array(),
                )
            })
        }
        "activityRechargeGiftDraw.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_recharge_gift_draw");
            let saved_gifts = nested_ref(st, "gift_list");
            let saved_status = nested_ref(st, "reward_status");
            let gift_list = Value::map((1..=30u32).map(|i| {
                let k = i.to_string();
                let v = obj_u64(saved_gifts, &k, 1).max(1) as i32;
                (k, Value::Int(v))
            }));
            let reward_status = Value::map((1..=30u32).map(|i| {
                let k = i.to_string();
                let v = obj_u64(saved_status, &k, 1).max(1) as i32;
                (k, Value::Int(v))
            }));
            let saved_digits = nested_ref(st, "digit");
            let digit_map = Value::map((1..=30u32).map(|i| {
                let k = i.to_string();
                let d_str = saved_digits
                    .get(&k)
                    .and_then(PlayerJson::as_str)
                    .map(ToOwned::to_owned)
                    .unwrap_or_else(|| format!("{:04}", 1000 + i));
                (k, Value::String(d_str))
            }));
            let reward_list = Value::map((1..=30u32).map(|i| (i.to_string(), Value::empty_array())));
            vmap!(
                "daily_box" => obj_u64(st, "daily_box", 1).max(1) as i32,
                "server_list" => vmap!(p.server_id.to_string() => format!("S161.Võ Xương ({})", p.group_id)),
                "gift_list" => gift_list,
                "digit" => digit_map,
                "reward_status" => reward_status,
                "reward_list" => reward_list,
            )
        }),
        "activityActiveCelebration.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_active_celebration");
            let free_saved = nested_ref(st, "freeReward");
            let rech_saved = nested_ref(st, "rechargeReward");
            let free_rw = Value::map((1..=35u32).map(|i| {
                let k = i.to_string();
                let v = obj_u64(free_saved, &k, 0) as i32;
                (k, Value::Int(v))
            }));
            let rech_rw = Value::map((1..=35u32).map(|i| {
                let k = i.to_string();
                let v = obj_u64(rech_saved, &k, 0) as i32;
                (k, Value::Int(v))
            }));
            vmap!(
                "recharge" => obj_u64(st, "recharge", 0) as i32,
                "activePoint" => obj_u64(st, "activePoint", 0) as i32,
                "freeReward" => free_rw,
                "rechargeReward" => rech_rw,
            )
        }),
        "activityTopAnimalRecharge.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_top_animal_recharge");
            let saved = nested_ref(st, "recharge");
            let rech_map = Value::map((1..=30u32).map(|i| {
                let k = i.to_string();
                let v = obj_u64(saved, &k, 0) as i32;
                (k, Value::Int(v))
            }));
            vmap!("ret" => "ok", "recharge" => rech_map)
        }),
        "levelRecharge.getInfo" => {
            ctx.read_profile(|p| json_map_to_amf(sub_obj_ref(p, "level_recharge")))
        }
        "activityDailyFundDraw.getChargeInfo" => {
            ctx.read_profile(|p| nested_amf_ref(sub_obj_ref(p, "act_daily_fund_draw"), "charge_buy_list"))
        }
        "growUp.getInfo" => ctx.read_profile(|p| json_u32_array_to_amf(sub_obj_ref(p, "grow_up").get("claimed"))),
        "firstGift.getRechargeGold" => ctx.read_profile(|p| u64_to_amf3(p.gold_recharge_accum_all)),
        "growth.getInfo" => ctx.read_profile(|p| {
            let gr = sub_obj_ref(p, "growth_fund");
            let is_buy = obj_u64(gr, "is_buy", 0) as i32;
            vmap!("userNum" => 500 + is_buy, "is_buy" => is_buy, "va_gold" => nested_amf_ref(gr, "va_gold"), "va_benefit" => nested_amf_ref(gr, "va_benefit"))
        }),
        "growth.getNum" => ctx.read_profile(|p| Value::Int(500 + obj_u64(sub_obj_ref(p, "growth_fund"), "is_buy", 0) as i32)),
        "firstWeek.getInfo" => ctx.read_profile(|p| {
            let fw = sub_obj_ref(p, "first_week");
            let def_open = if p.gold_recharge_accum_all >= 2_000 { p.create_time.max(1) } else { 0 };
            vmap!("open_time" => obj_u64(fw, "open_time", def_open), "va_reward" => nested_amf_ref(fw, "va_reward"))
        }),
        "crossGuildWar.getBaseInfo" => {
            let prev = ctx.store.is_tm_scope();
            let has_tm = ctx.store.get_main_player(ctx.uid).is_some_and(|mp| mp.tm_profile.is_some());
            if ctx.is_tm && has_tm {
                ctx.store.set_tm_scope(true);
            } else if !ctx.is_tm {
                ctx.store.set_tm_scope(false);
            }
            let out = ctx.read_profile(|p| {
                let buy_info = json_map_to_amf(sub_obj_ref(p, "super_map_direct"));
                vmap!(
                    "status" => 1,
                    "stage" => 1,
                    "buy_item_num" => buy_info.clone(),
                    "itemBuyNum" => buy_info.clone(),
                    "buy_info" => buy_info,
                    "guild_gift" => Value::empty_array(),
                )
            });
            ctx.store.set_tm_scope(prev);
            out
        }
        "crossServerRobGrain.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "cross_rob_grain");
            let r1 = obj_u64(st, "recharge_1", 0) as i32;
            vmap!(
                "cross_guild_uid" => 0,
                "cross_guild_position" => 0,
                "new_cart_quality" => 1,
                "self_cart" => Value::empty_array(),
                "group_cart" => Value::empty_array(),
                "fast_cart" => Value::empty_array(),
                "last_refresh_time" => 0,
                "last_rob_time" => 0,
                "recharge_info" => vmap!("1" => r1),
                "self_refresh_num" => 0,
                "multiple_refresh_num" => 0,
                "refresh" => 0,
                "self_trans_num" => 0,
                "group_trans_num" => 0,
                "fast_self_trans_num" => obj_u64(st, "fast_self_trans_num", 0) as i32,
                "fast_group_trans_num" => 0,
                "goon_num" => 0,
                "passenger_num" => 0,
                "loot_num" => 0,
                "help_loot_num" => 0,
                "treasure_group_trans_num" => 0,
                "treasure_passenger_num" => 0,
                "treasure_cart" => Value::empty_array(),
                "passenger_treasure_cart" => Value::empty_array(),
                "card_end_time" => u64_to_amf3(obj_u64(st, "card_end_time", 0)),
                "card_daily_reward" => obj_bool(st, "card_daily_reward", false),
            )
        }),
        "activityForwardPurchase.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_forward_purchase");
            let start_ts = obj_u64(st, "system_start_time", now_ts.saturating_sub(3_600));
            vmap!(
                "ret" => "ok",
                "system_start_time" => u64_to_amf3(start_ts),
                "va_buy" => nested_amf_ref(st, "va_buy"),
                "voucher" => nested_amf_ref(st, "voucher"),
            )
        }),
        "activityTimeLimitGift.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_time_limit_gift");
            let slots_saved = nested_ref(st, "slots");
            let open_ts = now_ts.saturating_sub(3_600);
            let over_ts = now_ts.saturating_add(7 * 86_400);
            let mut items = Vec::with_capacity(6);
            for cfg_idx in 1..=2u32 {
                for rech_idx in 1..=3u32 {
                    let sk = format!("{cfg_idx}_{rech_idx}");
                    let slot = nested_ref(slots_saved, &sk);
                    items.push(vmap!(
                        "cfg_index" => cfg_idx as i32,
                        "recharge_index" => rech_idx as i32,
                        "open_time" => u64_to_amf3(obj_u64(slot, "open_time", open_ts)),
                        "over_time" => u64_to_amf3(obj_u64(slot, "over_time", over_ts)),
                        "recharge_time" => u64_to_amf3(obj_u64(slot, "recharge_time", 0)),
                        "recv_time" => u64_to_amf3(obj_u64(slot, "recv_time", 0)),
                        "recv_over_time" => u64_to_amf3(obj_u64(slot, "recv_over_time", 0)),
                    ));
                }
            }
            Value::dense_array(items)
        }),
        "activityAllServerGift.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_all_server_gift");
            let saved_buy = nested_ref(st, "buy");
            let saved_all = nested_ref(st, "all_buy_num");
            let buy_map = Value::map((1..=7u32).map(|d| {
                let k = d.to_string();
                let v = obj_u64(saved_buy, &k, 0) as i32;
                (k, Value::Int(v))
            }));
            let all_map = Value::map((1..=7u32).map(|d| {
                let k = d.to_string();
                let v = obj_u64(saved_all, &k, 10) as i32;
                (k, Value::Int(v))
            }));
            vmap!(
                "free" => nested_amf_ref(st, "free"),
                "all_buy_reward" => nested_amf_ref(st, "all_buy_reward"),
                "all_buy_limit_reward" => nested_amf_ref(st, "all_buy_limit_reward"),
                "buy" => buy_map,
                "task" => nested_amf_ref(st, "task"),
                "all_buy_num" => all_map,
            )
        }),
        "halidomCollection.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "halidom_idle");
            vmap!(
                "halidom_list" => nested_amf_ref(st, "halidom_list"),
                "fast_recv" => obj_u64(st, "fast_recv", 1) as i32,
                "card_end_time" => u64_to_amf3(obj_u64(st, "card_end_time", 0)),
                "card_daily_reward" => obj_bool(st, "card_daily_reward", false),
                "last_recv_time" => u64_to_amf3(obj_u64(st, "last_recv_time", now_ts.saturating_sub(3_600))),
                "cur_reward" => Value::empty_array(),
                "last_calcu_time" => u64_to_amf3(obj_u64(st, "last_calcu_time", now_ts)),
            )
        }),
        "CGClanBattle.getBaseInfo" | "CGClanBattle.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "cg_clan_battle");
            let eff_gid = if p.guild_id > 0 { p.guild_id } else { 10_001 };
            vmap!(
                "crossGuildId" => eff_gid as i32,
                "guildServerId" => p.server_id as i32,
                "guildName" => format!("Kestrel_{eff_gid}"),
                "guildIcon" => 1,
                "matchServerId" => p.server_id as i32,
                "matchName" => "RivalClan",
                "matchGuildId" => (eff_gid + 1) as i32,
                "matchIcon" => 2,
                "selfScoreTheme" => obj_u64(st, "self_score", 100) as i32,
                "allThemeScore" => nested_amf_ref(st, "allThemeScore"),
                "scoreReward" => nested_amf_ref(st, "scoreReward"),
                "rechargeInfo" => nested_amf_ref(st, "rechargeInfo"),
                "mvpInfo" => Value::empty_array(),
                "achiInfo" => nested_amf_ref(st, "achiInfo"),
            )
        }),
        "onlineFestival.getInfo" | "onlineFestivalReset.getInfo" => {
            let key = if m.starts_with("onlineFestivalReset") { "online_festival_reset" } else { "online_festival" };
            ctx.read_profile(|p| {
                let recv_arr: Vec<Value> = nested_ref(sub_obj_ref(p, key), "received")
                    .iter()
                    .filter_map(|(k, v)| (v.as_bool() == Some(true)).then(|| k.parse::<i32>().ok().map(Value::Int)).flatten())
                    .collect();
                vmap!("online_time" => p.online_accum_time, "received" => Value::dense_array(recv_arr))
            })
        }
        "activityDailyRecharge2.getInfo" => ctx.read_profile(|p| {
            let m2 = sub_obj_ref(p, "daily_recharge2");
            let buy_info = if obj_u64(m2, "day_bucket", u64::MAX) == now_ts / 86_400 {
                nested_amf_ref(m2, "buy_info")
            } else {
                Value::empty_array()
            };
            vmap!("buyInfo" => buy_info)
        }),
        "vipBenefit.getBenefitInfo" => ctx.read_profile(|p| {
            let vb = sub_obj_ref(p, "vip_benefit");
            let daily = if obj_u64(vb, "day_bucket", u64::MAX) == now_ts / 86_400 {
                json_u32_array_to_amf(vb.get("daily"))
            } else {
                Value::empty_array()
            };
            vmap!(
                "daily" => daily,
                "weekly" => json_u32_array_to_amf(vb.get("weekly")),
                "weekGift" => vmap!("time" => now_ts, "buyInfo" => nested_amf_ref(vb, "week_gift_buy")),
            )
        }),
        "dailyDiscount.getInfo" => ctx.read_profile(|p| NormalizedDailyState::load(p, now_ts).to_get_info_value()),
        "activityQuarter.getInfo" => ctx.read_profile(|p| build_quarter_info_value(p, now_ts)),
        "sign.getInfo" | "sign.getSignInfo" | "sign.getNormalInfo" => ctx.read_profile(|p| build_sign_info_value(p, now_ts)),
        "monthCard.getInfo" => ctx.read_profile(|p| build_month_card_info_value(p, now_ts)),
        "consume.getInfo" => ctx.read_profile(build_consume_info_value),
        "recharge.getInfo" | "activityRecharge2.getInfo" => ctx.read_profile(build_accum_recharge_value),
        "activityRechargeReward.getInfo" | "activityRechargeReward2.getInfo" | "activityRechargeRewardNew.getInfo" | "activitySingleRecharge.getInfo" => {
            ctx.read_profile(build_single_recharge_value)
        }
        "activityActiveTaskShop.getShopInfo" | "activityActiveTaskShop.getInfo" => ctx.read_profile(build_active_task_shop_shop_info),
        "activity8Years.getInfo" => ctx.read_profile(|p| build_eight_years_info(p, now_ts)),
        "allActivity.getActivityInfo" => ctx.read_profile(|p| {
            vmap!(
                "activity_groupon" => Value::empty_array(),
                "activity_login_reward" => eval_field_map(p, sub_obj_ref(p, "login_reward"), now_ts, LOGIN_REWARD_FIELDS),
                "activity_recharge" => build_accum_recharge_value(p),
                "activity_recharge_reward" => build_single_recharge_value(p),
                "activity_consume" => build_consume_info_value(p),
                "activity_month_fund" => eval_field_map(p, sub_obj_ref(p, "month_fund"), now_ts, MONTH_FUND_FIELDS),
                "activity_week_fund" => eval_field_map(p, sub_obj_ref(p, "week_fund"), now_ts, WEEK_FUND_FIELDS),
                "raffle_arm" => vmap!(
                    "point" => 0,
                    "free_num" => 1,
                    "lucky_num" => 0,
                    "va_reward" => Value::empty_array(),
                ),
            )
        }),
        "timeLimitRecharge.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "time_limit_recharge");
            let get_info = nested_ref(st, "get_info");
            let recv_info = nested_ref(st, "recieve_info");
            Value::map((1..=20u32).map(|id| {
                let k = id.to_string();
                let def_rech = u64::from(id == 1);
                let rn = obj_u64(get_info, &k, def_rech) as i32;
                let rcv = obj_u64(recv_info, &k, 0) as i32;
                (
                    k,
                    vmap!(
                        "recharge_num" => rn,
                        "recieve_num" => rcv,
                    ),
                )
            }))
        }),
        "juBaoPen.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "ju_bao_pen");
            let gold_num = obj_u64(st, "gold_num", p.gold_recharge_accum_all / 10);
            vmap!(
                "gold_num" => u64_to_amf3(gold_num),
                "va_time" => nested_amf_ref(st, "va_time"),
                "va_reward" => nested_amf_ref(st, "va_reward"),
            )
        }),
        "activityRechargeCustomize.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_recharge_customize");
            vmap!(
                "get_info" => nested_amf_ref(st, "get_info"),
                "num_info" => nested_amf_ref(st, "num_info"),
                "reward_info" => nested_amf_ref(st, "reward_info"),
            )
        }),
        "activitySixYearFund.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "six_year_fund");
            vmap!(
                "recharge" => nested_amf_ref(st, "recharge"),
                "rewardRecInfo" => nested_amf_ref(st, "rewardRecInfo"),
                "recAllBuyReward" => obj_bool(st, "recAllBuyReward", false),
            )
        }),
        "activityFestivalReturn.getInfo" => ctx.read_profile(|p| {
            let claimed = nested_amf_ref(sub_obj_ref(p, "rotating_event_state"), "activityFestivalReturn");
            vmap!("ret" => "ok", "va_receive" => claimed.clone(), "claimed" => claimed)
        }),
        "activitySevenStar.getInfo" => ctx.read_profile(|p| {
            let claimed = nested_amf_ref(sub_obj_ref(p, "rotating_event_state"), "activitySevenStar");
            vmap!(
                "ret" => "ok",
                "claimed" => claimed,
                "crossInfo" => vmap!("arrRewardId" => Value::empty_array()),
            )
        }),
        "activitySignInJoy.getInfo" => ctx.read_profile(|p| {
            let rot = nested_ref(sub_obj_ref(p, "rotating_event_state"), "activitySignInJoy");
            let sign_cnt = rot.len() as i32;
            vmap!(
                "ret" => "ok",
                "level" => p.level as i32,
                "add_up_sign_num" => sign_cnt,
                "va_sign_info" => nested_amf_ref(sub_obj_ref(p, "rotating_event_state"), "activitySignInJoy"),
            )
        }),
        "activitytask.getInfo"
        | "activityAnniversary6SignIn.getInfo" => {
            let prefix = m.split('.').next().unwrap_or(m);
            ctx.read_profile(|p| {
                vmap!("ret" => "ok", "claimed" => nested_amf_ref(sub_obj_ref(p, "rotating_event_state"), prefix))
            })
        }
        _ => None,
    }
}

// ============================================================================
// Declarative Duplicate-Guarded Bucket Claim Table
// ============================================================================

pub(super) struct BucketClaimSpec {
    pub(super) methods: &'static [&'static str],
    pub(super) state_key: &'static str,
    bucket: &'static str, // "" means top-level keys inside `state_key`
    store_bool: bool,
    ret_map: bool,
    id_offset: u32,
    allow_str_key: bool,
    reward: &'static [Triplet],
}

pub(super) static BUCKET_CLAIM_SPECS: &[BucketClaimSpec] = &[
    BucketClaimSpec {
        methods: &["activityLimit.getReward"],
        state_key: "act_limit", bucket: "received", store_bool: false, ret_map: false, id_offset: 0, allow_str_key: false,
        reward: &[(2, 0, 150), (1, 0, 100_000)],
    },
    BucketClaimSpec {
        methods: &["activityRechargeDouble.receiveReward"],
        state_key: "act_recharge_double", bucket: "received", store_bool: false, ret_map: false, id_offset: 0, allow_str_key: false,
        reward: &[(2, 0, 200), (1, 0, 100_000)],
    },
    BucketClaimSpec {
        methods: &["activityRechargeGift.receiveRechargeGift"],
        state_key: "act_recharge_gift", bucket: "received", store_bool: false, ret_map: false, id_offset: 0, allow_str_key: false,
        reward: &[(2, 0, 200), (4, 16_012, 1)],
    },
    BucketClaimSpec {
        methods: &["activityDoubleGift.useVoucher"],
        state_key: "act_double_gift", bucket: "vouchers", store_bool: false, ret_map: false, id_offset: 0, allow_str_key: false,
        reward: &[(2, 0, 150), (1, 0, 100_000)],
    },
    BucketClaimSpec {
        methods: &["activityHeroesTreasure.receiveRechargeRewards"],
        state_key: "act_heroes_treasure", bucket: "recharge", store_bool: false, ret_map: false, id_offset: 0, allow_str_key: false,
        reward: &[(2, 0, 150), (1, 0, 100_000)],
    },
    BucketClaimSpec {
        methods: &["activityHeroesTreasure.receiveTaskRewards"],
        state_key: "act_heroes_treasure", bucket: "task", store_bool: false, ret_map: false, id_offset: 0, allow_str_key: false,
        reward: &[(2, 0, 150), (1, 0, 100_000)],
    },
    BucketClaimSpec {
        methods: &["activityPowerWheel.exchangeBox"],
        state_key: "act_power_wheel", bucket: "va_box", store_bool: false, ret_map: false, id_offset: 1, allow_str_key: false,
        reward: &[(2, 0, 200), (4, 16_012, 1)],
    },
    BucketClaimSpec {
        methods: &["newYearGift.getBoxReward"],
        state_key: "act_new_year_gift", bucket: "box_info", store_bool: false, ret_map: false, id_offset: 0, allow_str_key: true,
        reward: &[(2, 0, 200), (1, 0, 100_000)],
    },
    BucketClaimSpec {
        methods: &["newYearGift.newYearGiftCode"],
        state_key: "act_new_year_gift", bucket: "recive_info", store_bool: false, ret_map: false, id_offset: 0, allow_str_key: true,
        reward: &[(2, 0, 200), (1, 0, 100_000)],
    },
    BucketClaimSpec {
        methods: &["activityFestivalValentine.receiveBoxReward"],
        state_key: "act_festival_valentine", bucket: "va_box", store_bool: false, ret_map: true, id_offset: 0, allow_str_key: false,
        reward: &[(2, 0, 200), (4, 16_012, 1)],
    },
    BucketClaimSpec {
        methods: &["activityHeroGift.receiveGift"],
        state_key: "act_hero_gift", bucket: "gottenReward", store_bool: false, ret_map: false, id_offset: 0, allow_str_key: false,
        reward: &[(2, 0, 200), (1, 0, 100_000)],
    },
    BucketClaimSpec {
        methods: &["activityRareTreasure.receiveReward"],
        state_key: "act_rare_treasure", bucket: "received", store_bool: false, ret_map: false, id_offset: 0, allow_str_key: false,
        reward: &[(2, 0, 200), (4, 16_012, 1)],
    },
    BucketClaimSpec {
        methods: &["activityRareTreasure.exchangeByRecharge"],
        state_key: "act_rare_treasure", bucket: "exchange_recharge", store_bool: false, ret_map: false, id_offset: 0, allow_str_key: false,
        reward: &[(2, 0, 200), (4, 16_012, 1)],
    },
    BucketClaimSpec {
        methods: &["levelRecharge.getReward"],
        state_key: "level_recharge", bucket: "", store_bool: false, ret_map: false, id_offset: 0, allow_str_key: false,
        reward: &[(2, 0, 300), (4, 22_102, 5)],
    },
];

pub(super) static BUCKET_CLAIM_INDEX: LazyLock<HashMap<&'static str, usize>> = LazyLock::new(|| {
    let mut map = HashMap::with_capacity(BUCKET_CLAIM_SPECS.len() + 4);
    for (idx, spec) in BUCKET_CLAIM_SPECS.iter().enumerate() {
        for &method in spec.methods {
            map.entry(method).or_insert(idx);
        }
    }
    map
});

#[inline]
pub(super) fn lookup_bucket_claim_spec(method: &str) -> Option<&'static BucketClaimSpec> {
    BUCKET_CLAIM_INDEX.get(method).map(|&idx| &BUCKET_CLAIM_SPECS[idx])
}

pub(super) fn try_handle_bucket_claim(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let spec = lookup_bucket_claim_spec(m)?;
    let k = if spec.allow_str_key {
        req.args
            .first()
            .and_then(|v| v.as_str().map(ToOwned::to_owned).or_else(|| v.as_i64().map(|n| n.to_string())))
            .unwrap_or_else(|| "1".to_string())
    } else if spec.store_bool {
        match parse_optional_positive_u32(arg_val(req, 0), "invalid_acc_id") {
            Ok(opt) => opt.unwrap_or(1).to_string(),
            Err(code) => return rpc_err(code),
        }
    } else if spec.id_offset > 0 {
        let base = req.args.first().and_then(Value::as_i64).unwrap_or(0).max(0) as u32;
        (base + spec.id_offset).to_string()
    } else {
        let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
        rid.to_string()
    };
    let now_ts = ctx.now_ts;
    ctx.mutate_sync(
        |p| {
            let mut st = get_sub_obj(p, spec.state_key);
            if spec.bucket.is_empty() {
                if st.contains_key(&k) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                st.insert(k, PlayerJson::from(1u32));
            } else {
                let mut sub = obj_nested(&st, spec.bucket);
                let dup = if spec.store_bool {
                    sub.get(&k).and_then(PlayerJson::as_bool) == Some(true)
                } else {
                    sub.contains_key(&k)
                };
                if dup {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                sub.insert(k, if spec.store_bool { PlayerJson::Bool(true) } else { PlayerJson::from(1u32) });
                st.insert(spec.bucket.into(), PlayerJson::Object(sub));
            }
            set_sub_obj(p, spec.state_key, st);
            Ok((grant_triplets(p, spec.reward, now_ts)?.0, ()))
        },
        |_, ()| if spec.ret_map { vmap!("ret" => "ok") } else { Value::String("ok".into()) },
    )
}

