//! Unified wire codecs and realm-scoped `PlayerProfile <-> GameplayEngine` synchronization.
//!
//! Replaces the legacy monolithic `gserver/src/bridge.rs` (#12).

mod engine_sync;
mod profile_sync;
mod raffle_sync;
#[cfg(test)]
mod tests;
mod wire_codec;

pub use engine_sync::{
    export_gameplay_engines_to_profile, import_gameplay_engines_from_profile,
    import_gameplay_engines_from_profile_with_options,
};
pub use profile_sync::{
    profile_to_gameplay_state, profile_to_gameplay_state_with_realm,
    profile_to_gameplay_state_with_store, sync_gameplay_back_to_profile, PlayerRealmKey,
};
pub use raffle_sync::{export_raffle_state_to_profile, import_raffle_state_from_profile};
pub use wire_codec::{
    amf3_to_dto, amf3_to_player_json, dto_to_amf3, dto_to_player_json, i64_to_amf3,
    player_json_to_amf3, player_json_to_dto, to_gameplay_request, u64_to_amf3,
};
