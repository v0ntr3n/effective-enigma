mod combat;
mod economy;
mod forge;
mod gear;
mod hero;
pub(crate) mod mine;
pub(crate) mod mine_settle;
pub(crate) mod pvp;
mod quality_tier;
mod quality_tier_costs;
#[cfg(test)]
mod tests;

use gserver_data::GameDataStore;
use gserver_gameplay::engine::GameplayEngine;
use gserver_player::PlayerStore;
use gserver_protocol::RpcRequest;

use combat::try_handle_pve_combat_modes_rpc;
pub use economy::load_praise_counts;
use economy::{handle_refinery_decompose_or_reborn, try_handle_economy_bag_rpc};
use forge::try_handle_forge_mine_progression_rpc;
use gear::try_handle_gear_subsystem_rpc;
use hero::try_handle_hero_formation_rpc;
pub use mine::{
    settle_all_expired_mines_for_rollover, REWARD_SOURCE_MINE_CAPTURE,
    REWARD_SOURCE_WORLD_MINE_CAPTURE,
};
use pvp::try_handle_pvp_cross_modes_rpc;
use quality_tier::handle_quality_promotion;

use crate::rpc_ctx::RpcCtx;
pub use crate::rpc_ctx::{
    normalize_player_method, vip_gift_gold_cost, vip_gift_reward_triplets, PlayerRpcSuccess,
};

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

            "trialRoad"
            | "fragseize"
            | "robtreasure"
            | "rob"
            | "clanBattleBoss"
            | "CGCBBoss"
            | "cGCBBoss"
            | "worldarena"
            | "contest"
            | "lordwar"
            | "worldRank"
            | "survival"
            | "worldperson"
            | "twinsBattle"
            | "worldTrinity"
            | "worldteam"
            | "seperateTeam"
            | "guildarmy"
            | "guildcopy"
            | "huntDeer"
            | "guildWar"
            | "clanRobGrain"
            | "crossServerRobGrain"
            | "crossClanBattle"
            | "countryWar" => try_handle_pvp_cross_modes_rpc(&mut ctx, req, m),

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

            "brochure" | "brochureStrategy" | "soulJade" | "soulStone" | "yanWu" | "bingfu"
            | "bingshu" | "armHouse" | "counsellor" | "protection" | "beastTemple" | "book" => {
                try_handle_gear_subsystem_rpc(&mut ctx, req, m)
            }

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

    crate::event_pay::try_handle_event_or_pay_rpc(
        store, gameplay, data_store, uid, req, m, is_tm, now_ts,
    )
}
