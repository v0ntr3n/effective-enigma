use crate::player_rpcs::mine::*;
use crate::player_rpcs::pvp::{build_pvp_combat_opponent, PvpGuardFallback};
use crate::rpc_ctx::*;
use gserver_gameplay::state_sync::{dto_to_amf3, player_json_to_amf3, u64_to_amf3};
use gserver_player::{
    BagDelta, BagType, CurrencyType, GodArmAction, JsonValue as PlayerJson, PlayerError,
};
use gserver_protocol::{RpcRequest, Value};
use std::collections::BTreeMap;

mod part_1;
mod part_2;
mod part_3;
mod part_4;
mod part_5;

pub(super) fn try_handle_forge_mine_progression_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> RpcResult {
    part_1::try_handle(ctx, req, m)
        .or_else(|| part_2::try_handle(ctx, req, m))
        .or_else(|| part_3::try_handle(ctx, req, m))
        .or_else(|| part_4::try_handle(ctx, req, m))
        .or_else(|| part_5::try_handle(ctx, req, m))
}
