#![forbid(unsafe_code)]
//! Extracted domain RPC handlers, BXH snapshots, Stage B tables & Gameplay dispatch (#12).

pub mod bxh_snapshot;
pub mod event_pay;
pub mod gameplay_dispatch;
pub mod player_rpcs;
pub mod rpc_ctx;
pub mod static_stage_b;
pub mod tivo_world_snapshot;
#[cfg(feature = "turmoil-sim")]
pub mod turmoil_seam;
pub mod world_rpcs;

pub use event_pay::{grant_triplets, try_handle_event_or_pay_rpc};
pub use player_rpcs::{
    load_praise_counts, normalize_player_method, settle_all_expired_mines_for_rollover,
    try_handle_player_rpc, vip_gift_gold_cost, vip_gift_reward_triplets, PlayerRpcSuccess,
    REWARD_SOURCE_MINE_CAPTURE, REWARD_SOURCE_WORLD_MINE_CAPTURE,
};
pub use rpc_ctx::{build_user_update_env, parse_optional_nonneg_u32, parse_optional_positive_u32};
