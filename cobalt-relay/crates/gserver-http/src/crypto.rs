//! FIPS 180-4 SHA-256, RFC 2104 HMAC-SHA-256 (backed by RustCrypto `sha2` + `hmac`),
//! and salted iterated credential hashing (`PBKDF2-HMAC-SHA256`) for `gserver-http`.

use std::sync::atomic::{AtomicU64, Ordering};
use std::time::{SystemTime, UNIX_EPOCH};

use hmac::{Hmac, Mac};
use sha2::Digest;

use crate::md5::{bytes_to_hex_lower, constant_time_eq_hex};

type HmacSha256 = Hmac<sha2::Sha256>;

/// Streaming FIPS 180-4 SHA-256 hasher backed by RustCrypto `sha2`.
#[derive(Clone, Debug, Default)]
pub struct Sha256 {
    inner: sha2::Sha256,
}

impl Sha256 {
    pub fn new() -> Self {
        Self {
            inner: sha2::Sha256::new(),
        }
    }

    pub fn update(&mut self, input: &[u8]) {
        self.inner.update(input);
    }

    pub fn finalize(self) -> [u8; 32] {
        let out = self.inner.finalize();
        let mut digest = [0u8; 32];
        digest.copy_from_slice(&out);
        digest
    }
}

pub fn sha256(data: &[u8]) -> [u8; 32] {
    let mut h = Sha256::new();
    h.update(data);
    h.finalize()
}

pub fn sha256_hex(data: impl AsRef<[u8]>) -> String {
    bytes_to_hex_lower(&sha256(data.as_ref()))
}

pub fn hmac_sha256(key: &[u8], message: &[u8]) -> [u8; 32] {
    let mut mac = HmacSha256::new_from_slice(key).expect("HMAC accepts keys of any length");
    mac.update(message);
    let out = mac.finalize().into_bytes();
    let mut digest = [0u8; 32];
    digest.copy_from_slice(&out);
    digest
}

const PASSWORD_KDF_ROUNDS: u32 = 1_000;
static SALT_SEQ: AtomicU64 = AtomicU64::new(1);

/// Generates a unique 32-hex-char per-account salt.
pub fn generate_password_salt(seed: &str, now_secs: i64, nonce: u64) -> String {
    let seq = SALT_SEQ.fetch_add(1, Ordering::Relaxed);
    let nanos = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map(|d| d.as_nanos())
        .unwrap_or(0);
    let material = format!(
        "gserver_salt:{seed}:{now_secs}:{nonce}:{seq}:{}:{nanos}",
        std::process::id()
    );
    let digest = sha256(material.as_bytes());
    bytes_to_hex_lower(&digest[..16])
}

/// Derives a salted PBKDF2-HMAC-SHA256 (1,000 rounds) hex digest from `salt` and `pass_md5`.
pub fn hash_password_salted(salt: &str, pass_md5: &str) -> String {
    let norm_md5 = pass_md5.trim().to_ascii_lowercase();
    let mut msg = Vec::with_capacity(salt.len() + 4);
    msg.extend_from_slice(salt.as_bytes());
    msg.extend_from_slice(&1u32.to_be_bytes());

    let mut u = hmac_sha256(norm_md5.as_bytes(), &msg);
    let mut acc = u;
    for _ in 1..PASSWORD_KDF_ROUNDS {
        u = hmac_sha256(norm_md5.as_bytes(), &u);
        for (dst, &src) in acc.iter_mut().zip(u.iter()) {
            *dst ^= src;
        }
    }
    format!(
        "pbkdf2_sha256${PASSWORD_KDF_ROUNDS}${}",
        bytes_to_hex_lower(&acc)
    )
}

/// Constant-time verification of a client `pass_md5` against `(salt, stored_hash)`.
pub fn verify_password_salted(salt: &str, stored_hash: &str, pass_md5: &str) -> bool {
    if salt.is_empty() || stored_hash.is_empty() || pass_md5.is_empty() {
        return false;
    }
    let computed = hash_password_salted(salt, pass_md5);
    constant_time_eq_hex(&computed, stored_hash)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn sha256_and_hmac_sha256_match_nist_and_rfc4231_vectors() {
        assert_eq!(
            sha256_hex(b""),
            "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
        );
        assert_eq!(
            sha256_hex(b"abc"),
            "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
        );
        assert_eq!(
            bytes_to_hex_lower(&hmac_sha256(&[0x0bu8; 20], b"Hi There")),
            "b0344c61d8db38535ca8afceaf0bf12b881dc200c9833da726e9376c2e32cff7"
        );
    }

    #[test]
    fn salted_password_hash_verifies_case_insensitive_md5_and_rejects_wrong() {
        let salt = "a1b2c3d4e5f60718293a4b5c6d7e8f90";
        let pw_md5 = "e10adc3949ba59abbe56e057f20f883e";
        let hashed = hash_password_salted(salt, pw_md5);
        assert!(hashed.starts_with("pbkdf2_sha256$1000$"));
        assert!(verify_password_salted(salt, &hashed, pw_md5));
        assert!(verify_password_salted(
            salt,
            &hashed,
            &pw_md5.to_ascii_uppercase()
        ));
        assert!(!verify_password_salted(
            salt,
            &hashed,
            "00000000000000000000000000000000"
        ));
        assert!(!verify_password_salted("other_salt", &hashed, pw_md5));
    }
}
