//! RFC 1321 MD5 message-digest, RFC 2104 HMAC-MD5 (backed by RustCrypto `md-5` + `hmac`),
//! and GServer (`vnsg2`) MAPI (`BtPlatformWin32::sortUrlParams` + `appKey`) & Platform Account/Guest URL signing.

use hmac::{Hmac, Mac};
use md5::Digest;

type HmacMd5 = Hmac<md5::Md5>;

/// Production `vnsg2` MAPI signing key verified against `live_capture_filtered.log`.
pub const VNSG2_MAPI_APP_KEY: &str = "2A0ce68806G8aJ58Mo6_vnsg2@OmZHv";

/// Fallback default SDK signing key from `BtPlatformWin32.h` (`kDefaultSignKey`).
pub const DEFAULT_FALLBACK_SIGN_KEY: &str = "9c98948d313ccdAE962e899a60692c_russia";

/// Default Platform GTSDK `ghk` secret from `AccountAuthProvider.cpp` (`kDefaultAuthSecret`).
pub const DEFAULT_AUTH_SECRET: &str = "d345c6c5c29669eae007b682625fbf42";

/// Default Platform GTSDK `gameID` from `AccountAuthProvider.cpp` (`kDefaultGtsdkGameId`).
pub const DEFAULT_GTSDK_GAME_ID: &str = "GCLIENT";

/// Streaming RFC 1321 MD5 hasher backed by RustCrypto `md-5`.
#[derive(Clone, Debug, Default)]
pub struct Md5 {
    inner: md5::Md5,
}

impl Md5 {
    /// Creates a new RFC 1321 MD5 state initialized with standard IV constants.
    pub fn new() -> Self {
        Self {
            inner: md5::Md5::new(),
        }
    }

    /// Feeds arbitrary bytes into the MD5 state.
    pub fn update(&mut self, input: &[u8]) {
        self.inner.update(input);
    }

    /// Finalizes the MD5 computation and returns the 16-byte raw digest.
    pub fn finalize(self) -> [u8; 16] {
        let out = self.inner.finalize();
        let mut digest = [0u8; 16];
        digest.copy_from_slice(&out);
        digest
    }

    /// Finalizes the MD5 computation and returns the lowercase 32-character hex digest.
    pub fn finalize_hex(self) -> String {
        bytes_to_hex_lower(&self.finalize())
    }
}

/// Encodes a byte slice as lowercase hexadecimal.
pub fn bytes_to_hex_lower(bytes: &[u8]) -> String {
    const HEX: &[u8; 16] = b"0123456789abcdef";
    let mut out = String::with_capacity(bytes.len() * 2);
    for &b in bytes {
        out.push(HEX[(b >> 4) as usize] as char);
        out.push(HEX[(b & 0x0F) as usize] as char);
    }
    out
}

/// Computes the 16-byte RFC 1321 MD5 digest of `data`.
pub fn md5(data: &[u8]) -> [u8; 16] {
    let mut hasher = Md5::new();
    hasher.update(data);
    hasher.finalize()
}

/// Computes the 32-character lowercase hexadecimal MD5 digest of `data`.
pub fn md5_hex(data: impl AsRef<[u8]>) -> String {
    bytes_to_hex_lower(&md5(data.as_ref()))
}

/// Computes the 16-byte RFC 2104 HMAC-MD5 authentication tag for `(key, message)`.
pub fn hmac_md5(key: &[u8], message: &[u8]) -> [u8; 16] {
    let mut mac = HmacMd5::new_from_slice(key).expect("HMAC accepts keys of any length");
    mac.update(message);
    let out = mac.finalize().into_bytes();
    let mut digest = [0u8; 16];
    digest.copy_from_slice(&out);
    digest
}

/// Computes the 32-character lowercase hexadecimal RFC 2104 HMAC-MD5 digest.
pub fn hmac_md5_hex(key: &[u8], message: &[u8]) -> String {
    bytes_to_hex_lower(&hmac_md5(key, message))
}

/// Constant-time ASCII case-insensitive comparison for 32-byte hex digests.
pub fn constant_time_eq_hex(a: &str, b: &str) -> bool {
    if a.len() != b.len() {
        return false;
    }
    let mut diff = 0u8;
    for (x, y) in a.bytes().zip(b.bytes()) {
        diff |= x.to_ascii_lowercase() ^ y.to_ascii_lowercase();
    }
    diff == 0
}

/// Exact port of `bt::Platform::sortUrlParams` (`BtPlatformWin32.cpp:1391`),
/// with optional exclusion of an existing `sign=...` parameter when verifying
/// already-signed URLs on the server.
pub fn sort_url_params(url_or_query: &str, strip_sign_param: bool) -> String {
    let query = match url_or_query.find('?') {
        Some(idx) if !url_or_query[..idx].contains('=') => &url_or_query[idx + 1..],
        _ => url_or_query,
    };

    let mut parts: Vec<&str> = query
        .split('&')
        .filter(|seg| !seg.is_empty())
        .filter(|seg| {
            if !strip_sign_param {
                return true;
            }
            !(seg.starts_with("sign=") || *seg == "sign")
        })
        .collect();

    parts.sort_unstable();

    let total_len: usize = parts.iter().map(|s| s.len()).sum();
    let mut out = String::with_capacity(total_len);
    for p in parts {
        out.push_str(p);
    }
    out
}

/// Computes the GServer MAPI `sign` value (`md5_hex(sortUrlParams(query) + appKey)`).
pub fn compute_mapi_signature(url_or_query: &str, app_key: &str) -> String {
    let sorted = sort_url_params(url_or_query, true);
    let mut hasher = Md5::new();
    hasher.update(sorted.as_bytes());
    hasher.update(app_key.as_bytes());
    hasher.finalize_hex()
}

/// Signs a raw MAPI URL just like `bt::Platform::signUrl(url, customKey)` by appending
/// `&time=<timestamp>&sign=<md5>` (or `?time=...` if no query exists yet).
pub fn sign_mapi_url(url: &str, timestamp_sec: i64, app_key: &str) -> String {
    let sep = if url.contains('?') { '&' } else { '?' };
    let url_with_time = format!("{}{}time={}", url, sep, timestamp_sec);
    let sig = compute_mapi_signature(&url_with_time, app_key);
    format!("{}&sign={}", url_with_time, sig)
}

/// Verifies the `sign` parameter in `raw_query` against one or more accepted `app_keys`.
/// Returns `true` if a single `sign` parameter is present and matches at least one configured `app_key`.
pub fn verify_mapi_query_signature(raw_query: &str, accepted_keys: &[String]) -> bool {
    let mut provided_sign: Option<&str> = None;
    for seg in raw_query.split('&').filter(|s| !s.is_empty()) {
        if let Some(val) = seg.strip_prefix("sign=") {
            if provided_sign.is_some() {
                return false;
            }
            provided_sign = Some(val);
        } else if seg == "sign" {
            return false;
        }
    }
    let Some(sig) = provided_sign else {
        return false;
    };
    if sig.len() != 32 {
        return false;
    }
    let sorted = sort_url_params(raw_query, true);
    for key in accepted_keys {
        let mut hasher = Md5::new();
        hasher.update(sorted.as_bytes());
        hasher.update(key.as_bytes());
        let expected = hasher.finalize_hex();
        if constant_time_eq_hex(sig, &expected) {
            return true;
        }
    }
    false
}

/// Computes Platform Account `sig = md5(ghk + gameID + username + passMd5 + timestamp)`
/// matching `callAccountAuth` in `AccountAuthProvider.cpp:371`.
pub fn compute_account_auth_sig(
    ghk: &str,
    game_id: &str,
    username: &str,
    pass_md5: &str,
    timestamp: &str,
) -> String {
    let mut hasher = Md5::new();
    hasher.update(ghk.as_bytes());
    hasher.update(game_id.as_bytes());
    hasher.update(username.as_bytes());
    hasher.update(pass_md5.as_bytes());
    hasher.update(timestamp.as_bytes());
    hasher.finalize_hex()
}

/// Computes Platform Guest `sig = md5(ghk + gameID + deviceID + timestamp)`
/// matching `callGuestAuth` in `AccountAuthProvider.cpp:424`.
pub fn compute_guest_auth_sig(
    ghk: &str,
    game_id: &str,
    device_id: &str,
    timestamp: &str,
) -> String {
    let mut hasher = Md5::new();
    hasher.update(ghk.as_bytes());
    hasher.update(game_id.as_bytes());
    hasher.update(device_id.as_bytes());
    hasher.update(timestamp.as_bytes());
    hasher.finalize_hex()
}
