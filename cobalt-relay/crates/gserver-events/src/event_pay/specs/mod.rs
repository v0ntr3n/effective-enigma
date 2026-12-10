use crate::event_pay::helpers::*;
use gserver_gameplay::state_sync::u64_to_amf3;
use gserver_player::JsonValue as PlayerJson;
use gserver_protocol::Value;
use std::collections::BTreeMap;

use crate::event_pay::helpers::{
    build_active_task_shop_shop_info, build_eight_years_info, build_month_card_info_value,
    build_quarter_info_value, build_sign_info_value, build_single_recharge_value, json_map_to_amf,
    json_u32_array_to_amf, nested_amf_ref, obj_bool, obj_u64, sub_obj_ref,
};
use crate::rpc_ctx::{rpc_ok, vmap, RpcCtx, RpcResult};

mod bucket_claims;
mod declarative_1;
mod declarative_2;
mod info_builders;
mod info_table;

pub(crate) use bucket_claims::try_handle_bucket_claim;
#[cfg(test)]
pub(crate) use bucket_claims::{lookup_bucket_claim_spec, BUCKET_CLAIM_INDEX, BUCKET_CLAIM_SPECS};
pub(crate) use info_builders::{
    build_double_gift_info_value, build_festival_activity_info_value,
    build_open_carnival_achieve_value, build_xilian_act_info_value, eval_field_map,
    LOGIN_REWARD_FIELDS, MONTH_FUND_FIELDS, WEEK_FUND_FIELDS,
};
pub(crate) use info_table::{
    build_accum_recharge_value, build_consume_info_value, lookup_event_info_spec,
};
#[cfg(test)]
pub(crate) use info_table::{EVENT_INFO_INDEX, EVENT_INFO_SPECS};

pub(super) fn try_handle_declarative_info(ctx: &mut RpcCtx<'_>, m: &str) -> RpcResult {
    // 1. Pure static replies (no player lookup required)
    let static_ret = match m {
        "activityWeekly.getTodayTaskFinishNum" => Some(Value::Int(5)),
        "activityMonthly.getActivePoint" | "activityBeauty.getActivePoint" => {
            Some(Value::dense_array(vec![
                Value::Int(100),
                Value::Int(100),
                Value::Int(100),
            ]))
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
        return ctx.read_profile(|p| {
            eval_field_map(p, sub_obj_ref(p, spec.state_key), now_ts, spec.fields)
        });
    }

    // 3. Whole-object, single-field & computed `*.getInfo` descriptor table
    declarative_1::try_handle(ctx, m).or_else(|| declarative_2::try_handle(ctx, m))
}
