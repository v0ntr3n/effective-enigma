//! Recruit, exchange shops, VIP benefits, funds, welfare card-pass tasks, group-buy,
//! forward purchase, halidom collection, cross-guild/clan battle vouchers, active task shop,
//! and rotating exchange/recruit event RPC handlers.

use std::collections::BTreeMap;

use gserver_player::{BagDelta, CurrencyType, JsonValue as PlayerJson, PlayerError};
use gserver_protocol::{RpcRequest, Value};

use crate::rpc_ctx::{
    arg_val, parse_optional_nonneg_u32, parse_optional_positive_u32, parse_optional_positive_u64,
    rpc_err, rpc_ok, rpc_ok_str, val_as_i64_loose, vmap, RpcCtx, RpcResult,
};
use gserver_gameplay::state_sync::u64_to_amf3;

use crate::event_pay::helpers::{
    get_sub_obj, grant_triplets, lookup_active_task_shop_gift, lookup_active_task_shop_ware,
    lookup_recharge_current_row, mutate_grant, mutate_voucher, nested_amf_ref, nested_ref,
    obj_bool, obj_nested, obj_u64, set_sub_obj, sub_obj_ref, triplets_to_amf3,
    try_consume_any_voucher_ticket, with_sub_obj_mut, Triplet, ACTIVE_TASK_SHOP_GIFTS,
    RECHARGE_CURRENT_ROWS, TM_RECHARGE_CURRENT_ROWS,
};
use crate::event_pay::instant_buy::{
    fulfill_active_task_shop_gift, fulfill_battle_pass_charge, fulfill_cg_clan_battle_charge,
    fulfill_cross_guild_war_charge, fulfill_cross_rob_grain_charge, fulfill_halidom_card_charge,
    fulfill_multiple_funds_charge,
};

mod battle_pass_and_social;
mod ceremony_and_funds;
mod growth_and_vip_funds;
mod rebate_and_clan_events;
mod recharge_and_discount;
mod rotating_claims;

pub(crate) fn try_handle_recruit_exchange_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> RpcResult {
    ceremony_and_funds::try_handle(ctx, req, m)
        .or_else(|| growth_and_vip_funds::try_handle(ctx, req, m))
        .or_else(|| recharge_and_discount::try_handle(ctx, req, m))
        .or_else(|| battle_pass_and_social::try_handle(ctx, req, m))
        .or_else(|| rebate_and_clan_events::try_handle(ctx, req, m))
        .or_else(|| rotating_claims::try_handle(ctx, req, m))
}
