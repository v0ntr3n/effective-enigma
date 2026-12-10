use crate::event_pay::helpers::*;

use crate::event_pay::helpers::Triplet;
use gserver_gameplay::state_sync::{player_json_to_amf3, u64_to_amf3};
use gserver_player::{BagDelta, CurrencyType, JsonValue as PlayerJson, PlayerError, PlayerProfile};
use gserver_protocol::{RpcRequest, S2cEnvelope, Value};

use crate::event_pay::helpers::{
    build_quarter_info_value, get_sub_obj, grant_triplets, lookup_daily_recharge2_row,
    lookup_dianquan_row, lookup_recharge_current_row, mutate_voucher, obj_nested, obj_u64,
    record_full_recharge_with_festivals, set_sub_obj, triplets_to_amf3,
};
use crate::rpc_ctx::{
    arg_val, build_bag_delta_env, build_new_heroes_env, build_user_update_env, map_player_err,
    parse_optional_positive_u32, resync_gameplay_with_store, rpc_err, vmap, PlayerRpcSuccess,
    RpcCtx, RpcResult,
};

mod buy_type_high;
mod buy_type_low;
mod helpers;
pub(crate) use helpers::*;
use part_1::InstantBuyOutcome;

mod part_1;
mod part_2;

pub(crate) fn try_handle_instant_buy_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
    prev_tm_scope: bool,
) -> RpcResult {
    part_1::try_handle(ctx, req, m, prev_tm_scope)
        .or_else(|| part_2::try_handle(ctx, req, m, prev_tm_scope))
}
