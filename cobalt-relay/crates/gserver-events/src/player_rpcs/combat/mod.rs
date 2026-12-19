use crate::rpc_ctx::*;
use gserver_gameplay::state_sync::{player_json_to_amf3, u64_to_amf3};
use gserver_player::{BagDelta, CurrencyType, JsonValue as PlayerJson};
use gserver_protocol::{RpcRequest, Value};
use std::collections::BTreeMap;

mod animal_copy;
mod godarm_monster_table;
mod helpers;
mod passcity_1;
mod passcity_2;
mod themed_copies;

pub(crate) use helpers::*;

pub(super) fn try_handle_pve_combat_modes_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> RpcResult {
    if let Some(sub) = m.strip_prefix("passcity.") {
        let state_key = if ctx.is_tm {
            "passcity_state_tm"
        } else {
            "passcity_state_main"
        };
        return passcity_1::try_handle(ctx, req, sub, state_key)
            .or_else(|| passcity_2::try_handle(ctx, req, sub, state_key));
    }
    themed_copies::try_handle(ctx, req, m).or_else(|| animal_copy::try_handle(ctx, req, m))
}
