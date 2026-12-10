#![forbid(unsafe_code)]

use std::collections::BTreeMap;
use std::fmt;

pub use gserver_http::md5::{
    bytes_to_hex_lower, VNSG2_MAPI_APP_KEY as LOCAL_DEV_SIGN_KEY,
    VNSG2_MAPI_APP_KEY as VNSG2_LIVE_SIGN_KEY,
};
pub use gserver_protocol::bt_decrypt::{BT_DECRYPT_HEADER_SIZE, BT_DECRYPT_MAGIC, BT_KEY_TABLES};
use gserver_protocol::error::BtDecryptError as ProtoBtDecryptError;
pub use gserver_protocol::md5::{
    compute_babeltime_md5, md5_digest as md5_raw, md5_hex, Md5 as Md5Hasher,
};

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum SignatureError {
    MissingSignParam,
    InvalidSignature { expected: String, actual: String },
}

impl fmt::Display for SignatureError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::MissingSignParam => write!(f, "missing 'sign' query parameter"),
            Self::InvalidSignature { expected, actual } => {
                write!(f, "signature mismatch: expected {expected}, got {actual}")
            }
        }
    }
}

pub fn sort_url_params(url_or_query: &str) -> String {
    let query = url_or_query
        .split_once('?')
        .map_or(url_or_query, |(_, q)| q);
    gserver_http::md5::sort_url_params(query, false)
}

pub fn sign_platform_url(url: &str, time_sec: i64, sign_key: &str) -> String {
    gserver_http::md5::sign_mapi_url(url, time_sec, sign_key)
}

pub fn verify_platform_url_signature(
    url_or_query: &str,
    sign_key: &str,
) -> Result<(), SignatureError> {
    let query = url_or_query
        .split_once('?')
        .map_or(url_or_query, |(_, q)| q);
    let actual = query
        .split('&')
        .filter_map(|seg| seg.strip_prefix("sign="))
        .next_back()
        .ok_or(SignatureError::MissingSignParam)?;
    let expected = gserver_http::md5::compute_mapi_signature(query, sign_key);
    if gserver_http::md5::constant_time_eq_hex(&expected, actual) {
        Ok(())
    } else {
        Err(SignatureError::InvalidSignature {
            expected,
            actual: actual.to_string(),
        })
    }
}

pub fn percent_decode(raw: &str) -> String {
    gserver_http::url::form_decode(raw)
}

pub fn parse_tolerant_query_params(url_or_query: &str) -> BTreeMap<String, String> {
    let query = url_or_query
        .split_once('?')
        .map_or(url_or_query, |(_, q)| q);
    let mut map = gserver_http::url::parse_query_params(query);
    map.retain(|k, _| !k.is_empty());
    map
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum BtDecryptError {
    TruncatedMagicHeader,
    NotEncrypted,
    PayloadLengthMismatch { declared: u32, actual: usize },
    UnsupportedAlgoIndex(u8),
    InvalidKeyIndex(u8),
}

impl fmt::Display for BtDecryptError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::TruncatedMagicHeader => write!(f, "truncated 0xFEFEFEFE header (< 32 bytes)"),
            Self::NotEncrypted => write!(f, "buffer does not start with 0xFEFEFEFE magic"),
            Self::PayloadLengthMismatch { declared, actual } => {
                write!(f, "header payload_len {declared} != actual {actual}")
            }
            Self::UnsupportedAlgoIndex(a) => write!(f, "unsupported algo index {a}"),
            Self::InvalidKeyIndex(k) => write!(f, "invalid key index {k} (expected 0..=15)"),
        }
    }
}

fn map_proto_bt_err(err: ProtoBtDecryptError) -> BtDecryptError {
    match err {
        ProtoBtDecryptError::TruncatedHeader { .. } => BtDecryptError::TruncatedMagicHeader,
        ProtoBtDecryptError::PayloadLengthMismatch {
            header_payload_size,
            actual_payload_size,
        } => BtDecryptError::PayloadLengthMismatch {
            declared: header_payload_size,
            actual: actual_payload_size,
        },
        ProtoBtDecryptError::UnsupportedAlgoIndex(a) => BtDecryptError::UnsupportedAlgoIndex(a),
        ProtoBtDecryptError::InvalidKeyIndex(k) => BtDecryptError::InvalidKeyIndex(k),
    }
}

pub fn bt_decrypt_asset(raw: &[u8]) -> Result<Vec<u8>, BtDecryptError> {
    if !gserver_protocol::bt_decrypt::has_bt_magic(raw) {
        return Err(BtDecryptError::NotEncrypted);
    }
    gserver_protocol::bt_decrypt::bt_decrypt(raw).map_err(map_proto_bt_err)
}

pub fn bt_encrypt_asset(plaintext: &[u8], key_idx: u8) -> Result<Vec<u8>, BtDecryptError> {
    gserver_protocol::bt_decrypt::bt_encrypt(plaintext, key_idx).map_err(map_proto_bt_err)
}
