#[macro_use]
mod ctx;
mod combat_modes;
mod economy_bag;
mod forge_mine_progression;
mod gear_subsystems;
mod hero_formation;
mod mine;
mod pvp_cross_modes;
mod quality_tier;
#[cfg(test)]
mod tests;
#[cfg(test)]
mod tests_wave;

use gserver_data::GameDataStore;
use gserver_gameplay::engine::GameplayEngine;
use gserver_player::PlayerStore;
use gserver_protocol::RpcRequest;

use combat_modes::try_handle_pve_combat_modes_rpc;
pub(crate) use ctx::{
    arg_val, build_bag_delta_env, build_new_heroes_env, build_user_update_env, map_player_err,
    parse_optional_nonneg_u32, parse_optional_positive_u32, parse_optional_positive_u64,
    resync_gameplay_with_store, rpc_err, rpc_ok, rpc_ok_str, val_as_i64_loose, vmap, IntoAmfVal,
    RpcCtx, RpcResult,
};
pub use ctx::{
    normalize_player_method, vip_gift_gold_cost, vip_gift_reward_triplets, PlayerRpcSuccess,
};
pub(crate) use economy_bag::load_praise_counts;
use economy_bag::{handle_refinery_decompose_or_reborn, try_handle_economy_bag_rpc};
use forge_mine_progression::try_handle_forge_mine_progression_rpc;
use gear_subsystems::try_handle_gear_subsystem_rpc;
use hero_formation::try_handle_hero_formation_rpc;
use pvp_cross_modes::try_handle_pvp_cross_modes_rpc;
use quality_tier::handle_quality_promotion;

pub fn try_handle_player_rpc(
    store: &mut PlayerStore,
    gameplay: &mut GameplayEngine,
    data_store: &GameDataStore,
    uid: u64,
    req: &RpcRequest,
    now_ts: u64,
) -> Option<Result<PlayerRpcSuccess, String>> {
    let now_i64 = now_ts as i64;
    let (norm_method, req_is_tm) = normalize_player_method(&req.method);
    let is_tm = req_is_tm || store.is_tm_scope();
    let m = norm_method.as_str();
    let prefix = m.split('.').next().unwrap_or("");

    let player_res = {
        let mut ctx = RpcCtx {
            store,
            gameplay,
            data_store,
            uid,
            is_tm,
            now_ts,
            now_i64,
        };
        match prefix {
            "ironGold" | "gildGold" | "nirvanaGold" | "trayGold" | "colorGold" | "purpleGold"
            | "darkGold" | "heroRed" | "heroGold" => handle_quality_promotion(&mut ctx, req, m),

            "passcity" | "pillCopy" | "statueCopy" | "darkGoldCopy" | "animalCopy" => {
                try_handle_pve_combat_modes_rpc(&mut ctx, req, m)
            }

            "trialRoad" | "fragseize" | "robtreasure" | "rob" | "clanBattleBoss" | "CGCBBoss"
            | "cGCBBoss" => try_handle_pvp_cross_modes_rpc(&mut ctx, req, m),

            "refinery"
            | "user"
            | "avatar"
            | "transferSex"
            | "bag"
            | "shop"
            | "collection"
            | "praise"
            | "worldChampion"
            | "ploy"
            | "greatSeal"
            | "arena"
            | "timeMachineTreasureBox"
            | "treasureBox" => try_handle_economy_bag_rpc(&mut ctx, req, m),

            "soulSkill" | "exchange" => try_handle_economy_bag_rpc(&mut ctx, req, m)
                .or_else(|| try_handle_gear_subsystem_rpc(&mut ctx, req, m)),

            "brochure"
            | "brochureStrategy"
            | "soulJade"
            | "soulStone"
            | "yanWu"
            | "bingfu"
            | "bingshu"
            | "armHouse"
            | "counsellor"
            | "protection"
            | "beastTemple"
            | "book" => try_handle_gear_subsystem_rpc(&mut ctx, req, m),

            "hero" | "evolve" | "herostar" | "wash" | "dressHero" | "starSoul" | "destiny"
            | "newDestiny" | "heroTitle" | "heroSkin" | "formationBook" | "formation"
            | "godanimal" | "topanimal" => try_handle_hero_formation_rpc(&mut ctx, req, m),

            "heroPill" | "dress" => handle_refinery_decompose_or_reborn(&mut ctx, req, m)
                .or_else(|| try_handle_hero_formation_rpc(&mut ctx, req, m)),

            "spirit" => handle_refinery_decompose_or_reborn(&mut ctx, req, m)
                .or_else(|| try_handle_hero_formation_rpc(&mut ctx, req, m))
                .or_else(|| try_handle_forge_mine_progression_rpc(&mut ctx, req, m)),

            "forge" => handle_quality_promotion(&mut ctx, req, m)
                .or_else(|| try_handle_economy_bag_rpc(&mut ctx, req, m))
                .or_else(|| try_handle_forge_mine_progression_rpc(&mut ctx, req, m))
                .or_else(|| try_handle_gear_subsystem_rpc(&mut ctx, req, m)),

            "mine" | "worldMine" => try_handle_economy_bag_rpc(&mut ctx, req, m)
                .or_else(|| try_handle_forge_mine_progression_rpc(&mut ctx, req, m)),

            "halidom" => try_handle_forge_mine_progression_rpc(&mut ctx, req, m)
                .or_else(|| try_handle_gear_subsystem_rpc(&mut ctx, req, m)),

            "awake"
            | "godarm"
            | "exploreSoul"
            | "castle"
            | "copy"
            | "activityStarPlayOpen"
            | "activityStarPlaySignOpen"
            | "soulGeneral"
            | "generalBook"
            | "job"
            | "statue"
            | "beauty"
            | "newswap" => try_handle_forge_mine_progression_rpc(&mut ctx, req, m),

            _ => None,
        }
    };

    if player_res.is_some() {
        return player_res;
    }

    crate::event_pay_rpcs::try_handle_event_or_pay_rpc(
        store, gameplay, data_store, uid, req, m, is_tm, now_ts,
    )
}
