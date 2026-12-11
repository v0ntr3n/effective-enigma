use crate::player_rpcs::mine::*;
use crate::player_rpcs::pvp::{build_pvp_combat_opponent, PvpGuardFallback};
use crate::rpc_ctx::*;
use gserver_gameplay::state_sync::{dto_to_amf3, player_json_to_amf3, u64_to_amf3};
use gserver_player::{
    BagDelta, BagType, CurrencyType, GodArmAction, JsonValue as PlayerJson, PlayerError,
};
use gserver_protocol::{RpcRequest, Value};
use std::collections::BTreeMap;

mod castle_and_starplay;
mod equipment_reinforce;
mod godarm_and_spirit;
mod halidom_and_beauty;
mod mine_end_capture;
mod mine_pits;

pub(super) fn try_handle_forge_mine_progression_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> RpcResult {
    equipment_reinforce::try_handle(ctx, req, m)
        .or_else(|| godarm_and_spirit::try_handle(ctx, req, m))
        .or_else(|| mine_pits::try_handle(ctx, req, m))
        .or_else(|| mine_end_capture::try_handle(ctx, req, m))
        .or_else(|| castle_and_starplay::try_handle(ctx, req, m))
        .or_else(|| halidom_and_beauty::try_handle(ctx, req, m))
}
