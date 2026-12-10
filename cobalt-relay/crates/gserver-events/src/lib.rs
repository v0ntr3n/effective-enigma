#![forbid(unsafe_code)]
//! Extracted domain RPC handlers for events, welfare, instant-buy, and player progression (#12).

pub mod event_pay;
pub mod player_rpcs;
pub mod rpc_ctx;

pub use event_pay::{grant_triplets, try_handle_event_or_pay_rpc};
pub use player_rpcs::{
    load_praise_counts, normalize_player_method, try_handle_player_rpc, vip_gift_gold_cost,
    vip_gift_reward_triplets, PlayerRpcSuccess,
};
pub use rpc_ctx::{build_user_update_env, parse_optional_nonneg_u32, parse_optional_positive_u32};
