//! Festival, 8/9-Year Anniversary, week gifts, daily discount, sign-in, month card claim,
//! lottery wheels, treasure chests, secret edict, fireworks, Valentine, YuanXiao, jigsaw,
//! and server-opening carnival RPC handlers.

use std::collections::BTreeMap;

use gserver_player::{BagDelta, CurrencyType, JsonValue as PlayerJson, PlayerError};
use gserver_protocol::{RpcRequest, S2cEnvelope, Value};

use crate::rpc_ctx::{
    arg_val, parse_optional_nonneg_u32, parse_optional_positive_u32, parse_optional_positive_u64,
    rpc_err, rpc_ok, vmap, RpcCtx, RpcResult,
};
use gserver_gameplay::state_sync::{dto_to_amf3, u64_to_amf3};

use crate::event_pay::helpers::{
    add_eight_years_currency, build_quarter_info_value, build_week_gift_info_value,
    ensure_week_gift_state, get_sub_obj, grant_triplets, is_card_pass_recharged,
    is_week_gift_state_ready, lookup_act_daily_point_row, lookup_act_daily_row,
    lookup_act_daily_shop_row, lookup_daily_recharge2_row, lookup_first_gift_tier,
    lookup_week_gift_row, mutate_grant, mutate_voucher, nested_ref, obj_bool, obj_nested, obj_u64,
    set_sub_obj, sub_obj_ref, triplets_to_amf3, try_consume_any_voucher_ticket,
    NormalizedDailyState, Triplet, QUARTER_REWARDS,
};
use crate::event_pay::instant_buy::{
    activate_quarter_pass, apply_nine_years_unlock, fulfill_act_daily_purchase,
    fulfill_daily_recharge2_charge,
};

pub(super) fn eight_years_war_reward(pid: u32, tier: u32) -> &'static [Triplet] {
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

mod anniversary_and_online;
mod open_carnival;
mod ploy_and_daily_gifts;
mod power_wheel;
mod signin_and_month_card;
mod treasure_and_seasonal;

pub(crate) fn try_handle_festival_activities_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
    prev_tm_scope: bool,
) -> RpcResult {
    ploy_and_daily_gifts::try_handle(ctx, req, m, prev_tm_scope)
        .or_else(|| signin_and_month_card::try_handle(ctx, req, m, prev_tm_scope))
        .or_else(|| anniversary_and_online::try_handle(ctx, req, m, prev_tm_scope))
        .or_else(|| power_wheel::try_handle(ctx, req, m))
        .or_else(|| treasure_and_seasonal::try_handle(ctx, req, m, prev_tm_scope))
        .or_else(|| open_carnival::try_handle(ctx, req, m, prev_tm_scope))
}
