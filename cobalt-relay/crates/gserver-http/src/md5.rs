//! MD5, HMAC-MD5 (`md-5` + `hmac`), and GServer (`vnsg2`) MAPI & GTSDK URL signing.

use std::collections::hash_map::RandomState;
use std::hash::{BuildHasher, Hasher};
use std::sync::atomic::{AtomicU64, Ordering};
use std::sync::OnceLock;
use std::time::{SystemTime, UNIX_EPOCH};

use hmac::{Hmac, Mac};
use md5::Digest;
use sha2::Sha256;

type HmacMd5 = Hmac<md5::Md5>;
type HmacSha256 = Hmac<Sha256>;

fn process_token_secret() -> &'static [u8; 32] {
    static SECRET: OnceLock<[u8; 32]> = OnceLock::new();
    SECRET.get_or_init(|| {
        let mut h = Sha256::new();
        for i in 0..8u64 {
            let rs = RandomState::new();
            let mut hasher = rs.build_hasher();
            hasher.write_u64(i);
            h.update(hasher.finish().to_le_bytes());
        }
        let nanos = SystemTime::now()
            .duration_since(UNIX_EPOCH)
            .map_or(0u128, |d| d.as_nanos());
        h.update(nanos.to_le_bytes());
        h.update(std::process::id().to_le_bytes());
        h.finalize().into()
    })
}

/// Mints a 256-bit hex token using HMAC-SHA256 with a per-process OS-seeded secret key and monotonic counter.
pub fn mint_unpredictable_token(context: &str) -> String {
    static COUNTER: AtomicU64 = AtomicU64::new(1);
    let seq = COUNTER.fetch_add(1, Ordering::Relaxed);
    let mut mac =
        HmacSha256::new_from_slice(process_token_secret()).expect("HMAC accepts 32-byte key");
    mac.update(context.as_bytes());
    mac.update(&seq.to_le_bytes());
    let rs = RandomState::new();
    let mut hasher = rs.build_hasher();
    hasher.write_u64(seq);
    mac.update(&hasher.finish().to_le_bytes());
    bytes_to_hex_lower(&mac.finalize().into_bytes())
}

pub const VNSG2_MAPI_APP_KEY: &str = "2A0ce68806G8aJ58Mo6_vnsg2@OmZHv";
pub const DEFAULT_FALLBACK_SIGN_KEY: &str = "9c98948d313ccdAE962e899a60692c_russia";
pub const DEFAULT_AUTH_SECRET: &str = "d345c6c5c29669eae007b682625fbf42";
pub const DEFAULT_GTSDK_GAME_ID: &str = "GCLIENT";

#[derive(Clone, Debug, Default)]
pub struct Md5 {
    inner: md5::Md5,
}

impl Md5 {
    pub fn new() -> Self {
        Self {
            inner: md5::Md5::new(),
        }
    }
    pub fn update(&mut self, input: &[u8]) {
        self.inner.update(input);
    }
    pub fn finalize(self) -> [u8; 16] {
        self.inner.finalize().into()
    }
    pub fn finalize_hex(self) -> String {
        bytes_to_hex_lower(&self.finalize())
    }
}

pub fn bytes_to_hex_lower(bytes: &[u8]) -> String {
    const HEX: &[u8; 16] = b"0123456789abcdef";
    let mut out = String::with_capacity(bytes.len() * 2);
    for &b in bytes {
        out.push(HEX[(b >> 4) as usize] as char);
        out.push(HEX[(b & 0x0F) as usize] as char);
    }
    out
}

pub fn md5(data: &[u8]) -> [u8; 16] {
    md5::Md5::digest(data).into()
}
pub fn md5_hex(data: impl AsRef<[u8]>) -> String {
    bytes_to_hex_lower(&md5(data.as_ref()))
}

pub fn hmac_md5(key: &[u8], message: &[u8]) -> [u8; 16] {
    let mut mac = HmacMd5::new_from_slice(key).expect("HMAC accepts keys of any length");
    mac.update(message);
    mac.finalize().into_bytes().into()
}

pub fn hmac_md5_hex(key: &[u8], message: &[u8]) -> String {
    bytes_to_hex_lower(&hmac_md5(key, message))
}

pub fn constant_time_eq_hex(a: &str, b: &str) -> bool {
    a.len() == b.len()
        && a.bytes().zip(b.bytes()).fold(0u8, |d, (x, y)| {
            d | (x.to_ascii_lowercase() ^ y.to_ascii_lowercase())
        }) == 0
}

pub fn sort_url_params(url_or_query: &str, strip_sign_param: bool) -> String {
    let query = match url_or_query.find('?') {
        Some(idx) if !url_or_query[..idx].contains('=') => &url_or_query[idx + 1..],
        _ => url_or_query,
    };
    let mut parts: Vec<&str> = query
        .split('&')
        .filter(|s| {
            !s.is_empty() && (!strip_sign_param || !(s.starts_with("sign=") || *s == "sign"))
        })
        .collect();
    parts.sort_unstable();
    parts.concat()
}

pub fn compute_mapi_signature(url_or_query: &str, app_key: &str) -> String {
    md5_hex(format!("{}{app_key}", sort_url_params(url_or_query, true)))
}

pub fn sign_mapi_url(url: &str, timestamp_sec: i64, app_key: &str) -> String {
    let sep = if url.contains('?') { '&' } else { '?' };
    let with_time = format!("{url}{sep}time={timestamp_sec}");
    let sig = compute_mapi_signature(&with_time, app_key);
    format!("{with_time}&sign={sig}")
}

pub fn verify_mapi_query_signature(raw_query: &str, accepted_keys: &[String]) -> bool {
    let mut provided_sign: Option<&str> = None;
    for seg in raw_query.split('&').filter(|s| !s.is_empty()) {
        if let Some(val) = seg.strip_prefix("sign=") {
            if provided_sign.replace(val).is_some() {
                return false;
            }
        } else if seg == "sign" {
            return false;
        }
    }
    let Some(sig) = provided_sign.filter(|s| s.len() == 32) else {
        return false;
    };
    let sorted = sort_url_params(raw_query, true);
    accepted_keys
        .iter()
        .any(|key| constant_time_eq_hex(sig, &md5_hex(format!("{sorted}{key}"))))
}

pub fn compute_account_auth_sig(
    ghk: &str,
    game_id: &str,
    username: &str,
    pass_md5: &str,
    timestamp: &str,
) -> String {
    md5_hex(format!("{ghk}{game_id}{username}{pass_md5}{timestamp}"))
}

pub fn compute_guest_auth_sig(
    ghk: &str,
    game_id: &str,
    device_id: &str,
    timestamp: &str,
) -> String {
    md5_hex(format!("{ghk}{game_id}{device_id}{timestamp}"))
}
