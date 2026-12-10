//! SHA-256, HMAC-SHA-256 (`sha2` + `hmac`), and salted PBKDF2-HMAC-SHA256 credential hashing.

use std::sync::atomic::{AtomicU64, Ordering};
use std::time::{SystemTime, UNIX_EPOCH};

use hmac::{Hmac, Mac};
use sha2::Digest;

use crate::md5::{bytes_to_hex_lower, constant_time_eq_hex};

type HmacSha256 = Hmac<sha2::Sha256>;

pub fn sha256(data: &[u8]) -> [u8; 32] {
    sha2::Sha256::digest(data).into()
}

pub fn sha256_hex(data: impl AsRef<[u8]>) -> String {
    bytes_to_hex_lower(&sha256(data.as_ref()))
}

pub fn hmac_sha256(key: &[u8], message: &[u8]) -> [u8; 32] {
    let mut mac = HmacSha256::new_from_slice(key).expect("HMAC accepts keys of any length");
    mac.update(message);
    mac.finalize().into_bytes().into()
}

const PASSWORD_KDF_ROUNDS: u32 = 1_000;
static SALT_SEQ: AtomicU64 = AtomicU64::new(1);

pub fn generate_password_salt(seed: &str, now_secs: i64, nonce: u64) -> String {
    let seq = SALT_SEQ.fetch_add(1, Ordering::Relaxed);
    let nanos = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map_or(0, |d| d.as_nanos());
    let digest = sha256(
        format!(
            "gserver_salt:{seed}:{now_secs}:{nonce}:{seq}:{}:{nanos}",
            std::process::id()
        )
        .as_bytes(),
    );
    bytes_to_hex_lower(&digest[..16])
}

pub fn hash_password_salted(salt: &str, pass_md5: &str) -> String {
    let norm_md5 = pass_md5.trim().to_ascii_lowercase();
    let base_mac =
        HmacSha256::new_from_slice(norm_md5.as_bytes()).expect("HMAC accepts keys of any length");

    let mut first_mac = base_mac.clone();
    first_mac.update(salt.as_bytes());
    first_mac.update(&1u32.to_be_bytes());
    let mut u: [u8; 32] = first_mac.finalize().into_bytes().into();
    let mut acc = u;
    for _ in 1..PASSWORD_KDF_ROUNDS {
        let mut round_mac = base_mac.clone();
        round_mac.update(&u);
        u = round_mac.finalize().into_bytes().into();
        for (dst, &src) in acc.iter_mut().zip(u.iter()) {
            *dst ^= src;
        }
    }
    format!(
        "pbkdf2_sha256${PASSWORD_KDF_ROUNDS}${}",
        bytes_to_hex_lower(&acc)
    )
}

pub fn verify_password_salted(salt: &str, stored_hash: &str, pass_md5: &str) -> bool {
    !salt.is_empty()
        && !stored_hash.is_empty()
        && !pass_md5.is_empty()
        && constant_time_eq_hex(&hash_password_salted(salt, pass_md5), stored_hash)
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
        let (salt, pw_md5) = (
            "a1b2c3d4e5f60718293a4b5c6d7e8f90",
            "e10adc3949ba59abbe56e057f20f883e",
        );
        let hashed = hash_password_salted(salt, pw_md5);
        assert_eq!(
            hashed,
            "pbkdf2_sha256$1000$24fdf27228128b5420044eee202d03e6bc0a6822b19607e5ff0d3c15da1016d1"
        );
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
