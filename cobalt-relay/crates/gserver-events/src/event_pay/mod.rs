//! Stateful `Hoạt động`, Welfare, Card Pass, Fund, Sign-In, Month Card, and Universal 1-Click
//! `[tm]pay.instantBuy` RPC handlers.

use gserver_data::GameDataStore;
use gserver_gameplay::engine::GameplayEngine;
use gserver_player::PlayerStore;
use gserver_protocol::RpcRequest;

use crate::rpc_ctx::{PlayerRpcSuccess, RpcCtx};

mod festival;
pub(crate) mod helpers;
mod instant_buy;
mod recruit;
mod specs;
#[cfg(test)]
mod tests;

pub use helpers::grant_triplets;

#[allow(clippy::too_many_arguments)]
pub fn try_handle_event_or_pay_rpc(
    store: &mut PlayerStore,
    gameplay: &mut GameplayEngine,
    data_store: &GameDataStore,
    uid: u64,
    req: &RpcRequest,
    m: &str,
    is_tm: bool,
    now_ts: u64,
) -> Option<Result<PlayerRpcSuccess, String>> {
    let now_i64 = now_ts as i64;
    let prev_tm_scope = store.is_tm_scope();
    let is_tm = is_tm || prev_tm_scope;
    let mut ctx = RpcCtx {
        store,
        gameplay,
        data_store,
        uid,
        is_tm,
        now_ts,
        now_i64,
    };

    if let Some(res) = specs::try_handle_declarative_info(&mut ctx, m) {
        return Some(res);
    }
    if let Some(res) = specs::try_handle_bucket_claim(&mut ctx, req, m) {
        return Some(res);
    }
    if let Some(res) = instant_buy::try_handle_instant_buy_rpc(&mut ctx, req, m, prev_tm_scope) {
        return Some(res);
    }
    if let Some(res) = festival::try_handle_festival_activities_rpc(&mut ctx, req, m, prev_tm_scope)
    {
        return Some(res);
    }
    recruit::try_handle_recruit_exchange_rpc(&mut ctx, req, m)
}
