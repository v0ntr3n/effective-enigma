#[macro_use]
mod ctx;
mod combat_modes;
mod economy_bag_hero;
mod forge_mine_progression;
mod mine;
mod quality_tier;
#[cfg(test)]
mod tests;

use gserver_data::GameDataStore;
use gserver_gameplay::engine::GameplayEngine;
use gserver_player::PlayerStore;
use gserver_protocol::{RpcRequest, Value};
use crate::bridge::player_json_to_amf3;

pub use ctx::{PlayerRpcSuccess, normalize_player_method, vip_gift_gold_cost, vip_gift_reward_triplets};
pub(crate) use ctx::{
    IntoAmfVal, RpcCtx, RpcResult, arg_val, build_bag_delta_env, build_new_heroes_env,
    build_user_update_env, map_player_err, parse_optional_nonneg_u32,
    parse_optional_positive_u32, parse_optional_positive_u64,
    resync_gameplay_with_store, rpc_err, rpc_ok, rpc_ok_str, val_as_i64_loose,
    vmap,
};
pub(crate) use combat_modes::try_handle_pillar13_combat_rpc;
use ctx::parse_target_id_list;
use economy_bag_hero::try_handle_economy_bag_hero_rpc;
use forge_mine_progression::try_handle_forge_mine_progression_rpc;
use quality_tier::{decompose_kind_for_method, handle_quality_promotion, reborn_kind_for_method};

pub fn try_handle_player_rpc(
    store: &mut PlayerStore,
    gameplay: &mut GameplayEngine,
    data_store: &GameDataStore,
    uid: u64,
    req: &RpcRequest,
    now_ts: u64,
) -> Option<Result<PlayerRpcSuccess, String>> {
    let now_i64 = now_ts as i64;
    let (norm_method, is_tm) = normalize_player_method(&req.method);
    let m = norm_method.as_str();
    let mut ctx = RpcCtx {
        store,
        gameplay,
        data_store,
        uid,
        is_tm,
        now_ts,
        now_i64,
    };

    if let Some((decomp_kind, preview_only, ret_triplets)) = decompose_kind_for_method(m) {
        let target_ids = parse_target_id_list(req);
        if target_ids.is_empty() {
            return rpc_err("empty_refinery_targets");
        }
        let make_ret = |o: &gserver_player::RefineryOutcome| {
            player_json_to_amf3(if ret_triplets { &o.reward_triplets } else { &o.reward_dict })
        };
        if preview_only {
            let Some(mut cloned) = ctx.store.get_player(uid).cloned() else {
                return rpc_err("player_missing");
            };
            return match cloned.refinery_decompose(decomp_kind, &target_ids, true, now_ts) {
                Ok(out) => rpc_ok(make_ret(&out)),
                Err(e) => rpc_err(map_player_err(e)),
            };
        }
        return ctx.mutate_sync(
            |p| {
                let out = p.refinery_decompose(decomp_kind, &target_ids, false, now_ts)?;
                let ret = make_ret(&out);
                Ok((out.bag_deltas, ret))
            },
            |_, ret| ret,
        );
    }

    if let Some((reborn_kind, preview_only, ret_triplets)) = reborn_kind_for_method(m) {
        let target_ids = parse_target_id_list(req);
        let Some(&target_id) = target_ids.first() else {
            return rpc_err("invalid_reborn_target");
        };
        let keep_destiny = req
            .args
            .get(1)
            .and_then(|v| match v { Value::Bool(b) => Some(*b), _ => v.as_i64().map(|n| n != 0) });
        let make_ret = |o: &gserver_player::RefineryOutcome| {
            player_json_to_amf3(if ret_triplets { &o.reward_triplets } else { &o.reward_dict })
        };
        if preview_only {
            let Some(mut cloned) = ctx.store.get_player(uid).cloned() else {
                return rpc_err("player_missing");
            };
            return match cloned.refinery_reborn(reborn_kind, target_id, keep_destiny, true, now_ts) {
                Ok(out) => rpc_ok(make_ret(&out)),
                Err(e) => rpc_err(map_player_err(e)),
            };
        }
        return ctx.mutate_sync(
            |p| {
                let mut first_out = p.refinery_reborn(reborn_kind, target_id, keep_destiny, false, now_ts)?;
                for &extra_id in target_ids.iter().skip(1) {
                    let next = p.refinery_reborn(reborn_kind, extra_id, keep_destiny, false, now_ts)?;
                    first_out.bag_deltas.merge(next.bag_deltas);
                }
                let ret = make_ret(&first_out);
                Ok((first_out.bag_deltas, ret))
            },
            |_, ret| ret,
        );
    }

    if let Some(res) = handle_quality_promotion(&mut ctx, req, m) {
        return Some(res);
    }

    if let Some(res) = try_handle_pillar13_combat_rpc(&mut ctx, req, m) {
        return Some(res);
    }

    if let Some(res) = try_handle_economy_bag_hero_rpc(&mut ctx, req, m) {
        return Some(res);
    }
    try_handle_forge_mine_progression_rpc(&mut ctx, req, m)
}
