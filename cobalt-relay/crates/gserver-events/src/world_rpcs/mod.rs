//! World-level RPC handlers (`copy.getCopy`, `top.*`, `evaluate.*`, `heroLegend.*`, Stage B bootstrap).

use crate::gameplay_dispatch::HydratedProfileSig;
use std::collections::{BTreeMap, BTreeSet};

use rustc_hash::FxHashMap;

use gserver_data::GameDataStore;
use gserver_gameplay::engine::GameplayEngine;
use gserver_gameplay::state_sync::{
    dto_to_amf3, player_json_to_amf3, profile_to_gameplay_state_with_store, u64_to_amf3,
};
use gserver_gameplay::town::TownRoomManager;
use gserver_player::{CurrencyType, JsonValue as PlayerJson, PlayerStore};
use gserver_protocol::{RpcRequest, S2cEnvelope, Value};

use crate::bxh_snapshot::{build_self_rank_entry, BxhSnapshot};
use crate::rpc_ctx::vmap;

mod bootstrap;
mod copy_and_social;
mod cross_server_wars;
mod daily_tasks;
mod destiny_info;
mod helpers;
mod hero_legend;
mod leaderboard_rankings;

pub use bootstrap::try_handle_logged_in_bootstrap_rpc;
use helpers::*;
pub use helpers::{
    collect_all_persisted_profiles, err_reply, ok_reply, HeroEvalEntry, SecondaryGatewayGrant,
    WorldRpcOutput,
};

pub struct WorldRpcEnv<'a> {
    pub store: &'a mut PlayerStore,
    pub gameplay: &'a mut GameplayEngine,
    pub data_store: &'a GameDataStore,
    pub bxh_snapshot: &'a BxhSnapshot,
    pub evaluates: &'a mut BTreeMap<u32, Vec<HeroEvalEntry>>,
    pub eval_seq: &'a mut u32,
    pub secondary_grants: &'a mut Vec<SecondaryGatewayGrant>,
    pub hydrated_revisions: &'a mut FxHashMap<(u64, bool), HydratedProfileSig>,
    pub online_peer_uids: &'a [u64],
    pub bound_tcp_port: u16,
    pub public_host: &'a str,
    pub req: &'a RpcRequest,
    pub norm_world_method: &'a str,
    pub req_is_tm: bool,
    pub uid: u64,
    pub has_tm_profile: bool,
    pub is_tm_realm: bool,
    pub is_tm_wire_or_realm: bool,
    pub missing_player_err: &'a str,
    pub session_token: &'a str,
    pub authenticated_pid: Option<&'a str>,
    pub qid: &'a str,
    pub group_id: &'a str,
    pub session_is_tm: bool,
    pub now_ts: u64,
    pub now_i64: i64,
}

pub fn try_handle_world_rpc(env: &mut WorldRpcEnv<'_>) -> Option<WorldRpcOutput> {
    copy_and_social::try_handle(env)
        .or_else(|| destiny_info::try_handle(env))
        .or_else(|| leaderboard_rankings::try_handle(env))
        .or_else(|| cross_server_wars::try_handle(env))
        .or_else(|| hero_legend::try_handle(env))
        .or_else(|| daily_tasks::try_handle(env))
}
