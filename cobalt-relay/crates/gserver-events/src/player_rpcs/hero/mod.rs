use crate::rpc_ctx::*;
use gserver_gameplay::state_sync::{player_json_to_amf3, u64_to_amf3};
use gserver_player::{
    BagDelta, CurrencyType, EquipSlotType, JsonValue as PlayerJson, PlayerError, PlayerProfile,
};
use gserver_protocol::{RpcRequest, Value};
use std::collections::BTreeMap;

mod helpers;
use helpers::*;

mod part_1;
mod part_2;
mod part_3;

pub(super) fn try_handle_hero_formation_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> RpcResult {
    part_1::try_handle(ctx, req, m)
        .or_else(|| part_2::try_handle(ctx, req, m))
        .or_else(|| part_3::try_handle(ctx, req, m))
}
