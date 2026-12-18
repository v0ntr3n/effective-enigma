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
mod progression_ops;
use helpers::*;
use progression_ops::*;

mod beast_temple_and_book;
mod brochure_and_soul_jade;
mod tactics_and_arm_house;

pub(super) fn try_handle_gear_subsystem_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> RpcResult {
    brochure_and_soul_jade::try_handle(ctx, req, m)
        .or_else(|| tactics_and_arm_house::try_handle(ctx, req, m))
        .or_else(|| beast_temple_and_book::try_handle(ctx, req, m))
}
