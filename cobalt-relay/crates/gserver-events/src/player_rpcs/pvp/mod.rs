use crate::player_rpcs::combat::{
    p13_load_state, p13_prepare_attacker, p13_state_ref, PreparedAttacker,
};
use crate::rpc_ctx::*;
use gserver_gameplay::state_sync::{dto_to_amf3, player_json_to_amf3};
use gserver_player::{BagDelta, BagType, CurrencyType, JsonValue as PlayerJson, PlayerError};
use gserver_protocol::{RpcRequest, Value};
use std::collections::BTreeMap;

mod clan_boss;
mod fragseize_rob;
mod guild_army_ops;
mod guild_copy_ops;
mod helpers;
mod pvp_opponent;
mod rob_grain_ops;
mod tivo_solo_modes;
mod tivo_team_modes;
mod trial_road;
mod twins_battle_ops;
mod world_arena_ops;
mod world_arena_ranks;
mod world_rank_ops;
mod world_territory_modes;
mod world_trinity_and_team_ops;
mod world_war_and_rob;

pub(crate) use helpers::*;

pub(super) fn try_handle_pvp_cross_modes_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> RpcResult {
    if matches!(m, "CGCBBoss.getBaseInfo" | "cGCBBoss.getBaseInfo")
        && !ctx
            .store
            .get_player(ctx.uid)
            .is_some_and(|p| p.event_state.contains_key("clean_battle_boss"))
    {
        return None;
    }
    trial_road::try_handle(ctx, req, m)
        .or_else(|| fragseize_rob::try_handle(ctx, req, m))
        .or_else(|| clan_boss::try_handle(ctx, req, m))
        .or_else(|| world_arena_ops::try_handle(ctx, req, m))
        .or_else(|| world_rank_ops::try_handle(ctx, req, m))
        .or_else(|| tivo_solo_modes::try_handle(ctx, req, m))
        .or_else(|| tivo_team_modes::try_handle(ctx, req, m))
        .or_else(|| twins_battle_ops::try_handle(ctx, req, m))
        .or_else(|| world_trinity_and_team_ops::try_handle(ctx, req, m))
        .or_else(|| guild_army_ops::try_handle(ctx, req, m))
        .or_else(|| guild_copy_ops::try_handle(ctx, req, m))
        .or_else(|| world_territory_modes::try_handle(ctx, req, m))
        .or_else(|| rob_grain_ops::try_handle(ctx, req, m))
        .or_else(|| world_war_and_rob::try_handle(ctx, req, m))
}
