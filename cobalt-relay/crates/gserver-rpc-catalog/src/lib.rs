#![allow(clippy::too_many_arguments)]
#![forbid(unsafe_code)]

pub mod amf3;
pub mod bootstrap;
pub mod envelope;
pub mod net_const;
pub mod packet;
pub mod validator;

pub use amf3::{decode_amf3, encode_amf3, Amf3Error, Amf3Value};
pub use bootstrap::{
    BootstrapPhase, BootstrapRpcSpec, BootstrapSession, CopyChapterSnapshot, CopyListSnapshot,
    EnterViewSnapshot, FormationSquad, HeroDto, HeroFormationSnapshot, UserProfile, VaConfig,
    BOOTSTRAP_SEQUENCE,
};
pub use envelope::{RpcRequestEnvelope, RpcResponseEnvelope};
pub use net_const::{NetConstEntry, RpcDirection, ALL_NET_CONSTS, NET_CONST_COUNT};
pub use packet::{babeltime_body_checksum, md5, ClientFrame, PacketError, ServerFrame};
pub use validator::{validate_response_for_method, LuaSchemaViolation};
