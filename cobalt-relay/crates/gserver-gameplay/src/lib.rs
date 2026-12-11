#![allow(clippy::too_many_arguments, clippy::type_complexity)]
#![forbid(unsafe_code)]

pub mod battle_copy;
pub mod chat_gm;
pub mod contracts;
pub mod cross_guild;
mod cross_guild_ops;
pub mod engine;
pub mod festival_conf;
pub mod festival_rewards;
pub mod mail;
pub mod mail_types;
pub mod player;
pub mod protocol;
pub mod shop_pub;
pub mod state_sync;
pub mod town;

#[cfg(test)]
mod tests;

pub(crate) fn decode_zlib_str(bytes: &[u8]) -> String {
    use std::io::Read;
    let mut s = String::new();
    flate2::read::ZlibDecoder::new(bytes)
        .read_to_string(&mut s)
        .expect("valid embedded zlib data");
    s
}
