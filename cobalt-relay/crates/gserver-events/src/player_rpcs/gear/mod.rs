//! Complete persisted RPC handlers for extended equipment & gear progression subsystems:
//! TopAnimal, Brochure & BrochureStrategy, SoulJade, SoulStone, YanWu, SoulSkill,
//! BingFu, BingShu, ArmHouse, Halidom upgrades, Counsellor & CounsellorEquip,
//! Protection, TM BeastTemple, and Book star-up/reset (Main + Time Machine).

use std::collections::BTreeMap;

use gserver_player::{BagDelta, CurrencyType, JsonValue as PlayerJson, PlayerError};
use gserver_protocol::{RpcRequest, Value};

use crate::rpc_ctx::*;
use gserver_gameplay::state_sync::player_json_to_amf3;

mod helpers;
use helpers::*;

mod part_1;
mod part_2;
mod part_3;

pub(super) fn try_handle_gear_subsystem_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> RpcResult {
    part_1::try_handle(ctx, req, m)
        .or_else(|| part_2::try_handle(ctx, req, m))
        .or_else(|| part_3::try_handle(ctx, req, m))
}
