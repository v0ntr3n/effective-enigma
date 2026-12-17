//! Deterministic `turmoil` VOPR network transport seam (`#[cfg(feature = "turmoil-sim")]`).
//!
//! Exposes a zero-production-overhead `turmoil::net` binding & connection seam for
//! deterministic multi-actor simulation of `clan_boss`, `rob_grain_ops`, and `world_arena_ops`.

pub use turmoil::net::{TcpListener as SimTcpListener, TcpStream as SimTcpStream};
pub use turmoil::{partition, repair, Builder as SimBuilder, Sim};
