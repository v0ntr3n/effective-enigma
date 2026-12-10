use crate::rpc_ctx::*;
use gserver_gameplay::state_sync::{player_json_to_amf3, u64_to_amf3};
use gserver_player::{
    BagDelta, BagItem, BagType, CurrencyType, JsonValue as PlayerJson, PlayerError, PlayerProfile,
    RefinerySellKind,
};
use gserver_protocol::{RpcRequest, Value};
use std::collections::BTreeMap;

mod helpers;
mod refinery;
pub use helpers::load_praise_counts;
pub(super) use helpers::*;
pub(crate) use refinery::handle_refinery_decompose_or_reborn;

mod part_1;
mod part_2;
mod part_3;
mod part_4;

pub(super) fn try_handle_economy_bag_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> RpcResult {
    if let Some(res) = handle_refinery_decompose_or_reborn(ctx, req, m) {
        return Some(res);
    }
    part_1::try_handle(ctx, req, m)
        .or_else(|| part_2::try_handle(ctx, req, m))
        .or_else(|| part_3::try_handle(ctx, req, m))
        .or_else(|| part_4::try_handle(ctx, req, m))
}
