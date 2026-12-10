use std::collections::HashMap;
use std::sync::LazyLock;

use gserver_player::PlayerProfile;
use gserver_protocol::Value;

use super::info_builders::{
    EventInfoSpec, FieldSpec, LOGIN_REWARD_FIELDS, MONTHLY_PASS_FIELDS, MONTH_FUND_FIELDS,
    RECHARGE_DOUBLE_GIFT_FIELDS, WEEKLY_PASS_FIELDS, WEEK_FUND_FIELDS,
};
use crate::event_pay::helpers::{empty_json_map, json_map_to_amf, sub_obj_ref};
use crate::rpc_ctx::vmap;

pub(crate) static EVENT_INFO_SPECS: &[EventInfoSpec] = &[
    EventInfoSpec {
        methods: &[
            "loginReward.getInfo",
            "loginReward_1.getInfo",
            "mergeLoginReward.getInfo",
        ],
        state_key: "login_reward",
        fields: LOGIN_REWARD_FIELDS,
    },
    EventInfoSpec {
        methods: &["activityMonthFund.getInfo"],
        state_key: "month_fund",
        fields: MONTH_FUND_FIELDS,
    },
    EventInfoSpec {
        methods: &["activityWeekFund.getInfo"],
        state_key: "week_fund",
        fields: WEEK_FUND_FIELDS,
    },
    EventInfoSpec {
        methods: &["activityWeekly.getInfo"],
        state_key: "act_weekly",
        fields: WEEKLY_PASS_FIELDS,
    },
    EventInfoSpec {
        methods: &["activityMonthly.getInfo"],
        state_key: "act_monthly",
        fields: MONTHLY_PASS_FIELDS,
    },
    EventInfoSpec {
        methods: &["activityBeauty.getInfo"],
        state_key: "act_beauty",
        fields: MONTHLY_PASS_FIELDS,
    },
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
        fields: &[
            ("va_buy", FieldSpec::Nested("va_buy")),
            ("va_receive", FieldSpec::Nested("va_receive")),
        ],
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
            ("id", FieldSpec::Int("id", 1, 1)),
            ("num", FieldSpec::Int("num", 0, 0)),
            ("reward_record", FieldSpec::MapKeysU32Arr("received")),
            ("received", FieldSpec::Nested("received")),
            ("progress", FieldSpec::Nested("progress")),
        ],
    },
    EventInfoSpec {
        methods: &["activityRechargeDouble.getInfo"],
        state_key: "act_recharge_double",
        fields: RECHARGE_DOUBLE_GIFT_FIELDS,
    },
    EventInfoSpec {
        methods: &["activityRechargeGift.getInfo"],
        state_key: "act_recharge_gift",
        fields: RECHARGE_DOUBLE_GIFT_FIELDS,
    },
    EventInfoSpec {
        methods: &["activityDailyFundDraw.getInfo"],
        state_key: "act_daily_fund_draw",
        fields: &[
            (
                "lottery_ticket_num",
                FieldSpec::Int("lottery_ticket_num", 0, 0),
            ),
            ("cur_round", FieldSpec::Int("cur_round", 1, 1)),
            ("cur_floor", FieldSpec::Int("cur_floor", 1, 1)),
            (
                "lottery_total_num",
                FieldSpec::Int("lottery_total_num", 0, 0),
            ),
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
        fields: &[
            ("fund_sum", FieldSpec::Int("fund_sum", 1000, 0)),
            ("fund_own", FieldSpec::Int("principal_rebate", 0, 0)),
        ],
    },
    EventInfoSpec {
        methods: &["activity9Years.getInfo"],
        state_key: "act_nine_years",
        fields: &[
            (
                "login",
                FieldSpec::SubMap(&[
                    ("act_day", FieldSpec::Int("act_day", 1, 1)),
                    ("high_status", FieldSpec::Bool("login_high", false)),
                    ("rare_status", FieldSpec::Bool("login_rare", false)),
                    ("login_info", FieldSpec::Nested("login_info")),
                    ("all_status", FieldSpec::Bool("login_all", false)),
                ]),
            ),
            ("memory", FieldSpec::Nested("memory")),
            (
                "edict",
                FieldSpec::SubMap(&[
                    ("edict_score", FieldSpec::Int("edict_score", 0, 0)),
                    ("edict_info", FieldSpec::Nested("edict_info")),
                    ("box_open_num", FieldSpec::Int("box_open_num", 0, 0)),
                    ("high_status", FieldSpec::Bool("edict_high", false)),
                    ("rare_status", FieldSpec::Bool("edict_rare", false)),
                    ("all_status", FieldSpec::Bool("edict_all", false)),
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
                    (
                        "lucky_score_reward",
                        FieldSpec::Nested("lucky_score_reward"),
                    ),
                ]),
            ),
            (
                "cake",
                FieldSpec::SubMap(&[
                    ("personal_score", FieldSpec::Int("personal_score", 0, 0)),
                    (
                        "cross_guild_score",
                        FieldSpec::Int("cross_guild_score", 0, 0),
                    ),
                    ("target_reward", FieldSpec::Nested("target_reward")),
                    (
                        "cake_exchange_info",
                        FieldSpec::Nested("cake_exchange_info"),
                    ),
                ]),
            ),
            ("exchange", FieldSpec::Nested("exchange")),
            (
                "gift_info",
                FieldSpec::NestedDefaults("gift_info", &[("1", 0), ("2", 0)]),
            ),
        ],
    },
    EventInfoSpec {
        methods: &["activity9Years.getCakeBagStatus"],
        state_key: "act_nine_years",
        fields: &[
            ("get_num", FieldSpec::Int("cake_bag_get_num", 0, 0)),
            ("day_num", FieldSpec::Int("cake_bag_day_num", 0, 0)),
        ],
    },
    EventInfoSpec {
        methods: &["activity9Years.getCakeScoreInfo"],
        state_key: "act_nine_years",
        fields: &[
            ("personal_score", FieldSpec::Int("personal_score", 0, 0)),
            ("guild_score", FieldSpec::Int("cross_guild_score", 0, 0)),
        ],
    },
    EventInfoSpec {
        methods: &["activity9Years.getRankList"],
        state_key: "act_nine_years",
        fields: &[
            ("my_rank", FieldSpec::ConstInt(1)),
            ("my_score", FieldSpec::Int("personal_score", 0, 0)),
            ("rank_list", FieldSpec::EmptyArr),
        ],
    },
    EventInfoSpec {
        methods: &["activityHeroesTreasure.getInfo"],
        state_key: "act_heroes_treasure",
        fields: &[
            ("buy_num", FieldSpec::Int("buy_num", 0, 0)),
            ("layer_id", FieldSpec::Int("layer_id", 1, 1)),
            (
                "ultimate_prize_idx",
                FieldSpec::Int("ultimate_prize_idx", 0, 0),
            ),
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
            (
                "va_free_num",
                FieldSpec::NestedDefaults("va_free_num", &[("1", 1), ("2", 1)]),
            ),
            (
                "va_num",
                FieldSpec::NestedDefaults("va_num", &[("1", 0), ("2", 0)]),
            ),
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
            (
                "gift_info",
                FieldSpec::NestedDefaults("gift_info", &[("1", 0), ("2", 0)]),
            ),
            ("gift_recv_reward", FieldSpec::Nested("gift_recv_reward")),
            ("gift_buy_count", FieldSpec::Int("gift_buy_count", 0, 0)),
        ],
    },
    EventInfoSpec {
        methods: &["newYearGift.getInfo"],
        state_key: "act_new_year_gift",
        fields: &[
            ("box_info", FieldSpec::Nested("box_info")),
            ("recive_info", FieldSpec::Nested("recive_info")),
        ],
    },
    EventInfoSpec {
        methods: &["activityFestivalValentine.getInfo"],
        state_key: "act_festival_valentine",
        fields: &[
            ("point", FieldSpec::Int("point", 0, 0)),
            ("love_num", FieldSpec::Int("point", 0, 0)),
            ("love_num_total", FieldSpec::Int("point", 0, 0)),
            ("unlock", FieldSpec::Int("unlock", 1, 0)),
            ("va_box", FieldSpec::Nested("va_box")),
            ("va_rec_box", FieldSpec::MapKeysU32Arr("va_box")),
            ("va_rewardId", FieldSpec::EmptyArr),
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
            ("va_receive", FieldSpec::Nested("va_receive")),
            ("va_make", FieldSpec::Nested("va_make")),
        ],
    },
    EventInfoSpec {
        methods: &["activityHeroGift.getInfo"],
        state_key: "act_hero_gift",
        fields: &[("gottenReward", FieldSpec::MapKeysU32Arr("gottenReward"))],
    },
    EventInfoSpec {
        methods: &["activityJigsaw.getInfo"],
        state_key: "act_jigsaw",
        fields: &[
            ("love", FieldSpec::Int("love", 0, 0)),
            ("lettreId", FieldSpec::Int("lettreId", 0, 0)),
            ("va_jigsaw", FieldSpec::Nested("received")),
            ("received", FieldSpec::Nested("received")),
            ("recv_list", FieldSpec::EmptyArr),
            ("send_list", FieldSpec::EmptyArr),
            ("love_time", FieldSpec::Int("love_time", 0, 0)),
        ],
    },
    EventInfoSpec {
        methods: &["activityRareTreasure.getInfo"],
        state_key: "act_rare_treasure",
        fields: &[
            ("pool_generate", FieldSpec::NonZeroBool("pool_generate")),
            ("coin", FieldSpec::Int("coin", 0, 0)),
            ("pool", FieldSpec::Nested("pool")),
            ("recharge", FieldSpec::RechargeDiv10),
            ("recharge_use", FieldSpec::Int("recharge_use", 0, 0)),
            ("daily_score", FieldSpec::Int("daily_score", 0, 0)),
            ("daily_score_pos", FieldSpec::Int("daily_score_pos", 0, 0)),
            ("received", FieldSpec::Nested("received")),
            ("exchange_recharge", FieldSpec::Nested("exchange_recharge")),
            ("reset_count", FieldSpec::Int("reset_count", 0, 0)),
        ],
    },
    // `opencarnival*.getOpenAchieve` handled in `try_handle_declarative_info` with pure day-table maps!
];

pub(crate) static EVENT_INFO_INDEX: LazyLock<HashMap<&'static str, usize>> = LazyLock::new(|| {
    let mut map = HashMap::with_capacity(EVENT_INFO_SPECS.len() + 8);
    for (idx, spec) in EVENT_INFO_SPECS.iter().enumerate() {
        for &method in spec.methods {
            map.entry(method).or_insert(idx);
        }
    }
    map
});

#[inline]
pub(crate) fn lookup_event_info_spec(method: &str) -> Option<&'static EventInfoSpec> {
    EVENT_INFO_INDEX
        .get(method)
        .map(|&idx| &EVENT_INFO_SPECS[idx])
}

pub(crate) fn build_consume_info_value(p: &PlayerProfile) -> Value {
    vmap!(
        "consume_gold" => FieldSpec::TopEventU64("consume_gold_total", 0).eval(p, empty_json_map(), 0),
        "got_rewards" => json_map_to_amf(sub_obj_ref(p, "consume_got")),
    )
}

pub(crate) fn build_accum_recharge_value(p: &PlayerProfile) -> Value {
    vmap!(
        "recharge_gold" => FieldSpec::TopEventRmbOrAccum("act_recharge_rmb").eval(p, empty_json_map(), 0),
        "got_rewards" => json_map_to_amf(sub_obj_ref(p, "recharge_got")),
    )
}
