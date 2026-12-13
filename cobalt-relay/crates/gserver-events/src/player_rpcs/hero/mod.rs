use crate::rpc_ctx::*;
use gserver_gameplay::state_sync::{player_json_to_amf3, u64_to_amf3};
use gserver_player::{
    BagDelta, CurrencyType, EquipSlotType, JsonValue as PlayerJson, PlayerError, PlayerProfile,
};
use gserver_protocol::{RpcRequest, Value};
use std::collections::BTreeMap;

mod helpers;
use helpers::*;

mod companions_and_pets;
mod destiny_ops;
mod hero_progression;
mod hero_skins;
mod skins_and_formation;
mod wash;

pub(super) fn try_handle_hero_formation_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> RpcResult {
    wash::try_handle(ctx, req, m)
        .or_else(|| destiny_ops::try_handle(ctx, req, m))
        .or_else(|| hero_progression::try_handle(ctx, req, m))
        .or_else(|| hero_skins::try_handle(ctx, req, m))
        .or_else(|| skins_and_formation::try_handle(ctx, req, m))
        .or_else(|| companions_and_pets::try_handle(ctx, req, m))
}
