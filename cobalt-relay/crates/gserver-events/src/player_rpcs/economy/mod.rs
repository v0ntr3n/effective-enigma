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

mod bag_and_refinery;
mod collection_and_champion;
mod exchange_and_compose;
mod ploy_and_great_seal;
mod world_champion_ops;

pub(super) fn try_handle_economy_bag_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> RpcResult {
    if let Some(res) = handle_refinery_decompose_or_reborn(ctx, req, m) {
        return Some(res);
    }
    bag_and_refinery::try_handle(ctx, req, m)
        .or_else(|| exchange_and_compose::try_handle(ctx, req, m))
        .or_else(|| world_champion_ops::try_handle(ctx, req, m))
        .or_else(|| collection_and_champion::try_handle(ctx, req, m))
        .or_else(|| ploy_and_great_seal::try_handle(ctx, req, m))
}
