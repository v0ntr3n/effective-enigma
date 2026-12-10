//! Thin delegate to [`gserver_events::try_handle_event_or_pay_rpc`] (preserved for wire test scripts).

use gserver_data::GameDataStore;
use gserver_events::PlayerRpcSuccess;
use gserver_gameplay::engine::GameplayEngine;
use gserver_player::PlayerStore;
use gserver_protocol::RpcRequest;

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
    gserver_events::try_handle_event_or_pay_rpc(
        store, gameplay, data_store, uid, req, m, is_tm, now_ts,
    )
}
