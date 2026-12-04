//! RFC 1321 MD5 (backed by RustCrypto `md-5`) and BabelTime `LCPacket` salted XOR-chain MD5.
//!
//! Ported from `LCPacket::computeBabelTimeMd5` / `GameUtil::makeLCPacket` (`0x2b4b04` in
//! `libcocos2dlua.so`).

use md5::Digest;

/// Streaming RFC 1321 MD5 hasher backed by RustCrypto `md-5`.
#[derive(Clone, Debug, Default)]
pub struct Md5 {
    inner: md5::Md5,
}

impl Md5 {
    /// Creates a new RFC 1321 MD5 context.
    pub fn new() -> Self {
        Self {
            inner: md5::Md5::new(),
        }
    }

    /// Feeds bytes into the MD5 state without heap allocations.
    pub fn update(&mut self, data: &[u8]) {
        self.inner.update(data);
    }

    /// Consumes the MD5 state and returns the raw 16-byte digest.
    pub fn finalize(self) -> [u8; 16] {
        let out = self.inner.finalize();
        let mut digest = [0u8; 16];
        digest.copy_from_slice(&out);
        digest
    }
}

/// Computes the raw 16-byte RFC 1321 MD5 digest of `data`.
pub fn md5_digest(data: &[u8]) -> [u8; 16] {
    let mut hasher = Md5::new();
    hasher.update(data);
    hasher.finalize()
}

/// Formats a 16-byte MD5 digest as a 32-character lowercase hex string.
pub fn md5_hex(data: &[u8]) -> String {
    const HEX: &[u8; 16] = b"0123456789abcdef";
    let digest = md5_digest(data);
    let mut out = String::with_capacity(32);
    for &b in &digest {
        out.push(HEX[(b >> 4) as usize] as char);
        out.push(HEX[(b & 0x0F) as usize] as char);
    }
    out
}

/// Computes the 16-byte BabelTime `LCPacket` integrity digest over a packet `body`:
///
/// - `hash_input[0..9]   = b"BabelTime"`
/// - `hash_input[9 + i]  = body[i + 1] ^ body[i]` for `0 <= i < N - 1`
/// - `hash_input[9 + N-1]= body[N - 1] ^ ((N & 0xFF) as u8)` for `N > 0`
///
/// Streaming implementation avoids allocating a temporary copy of `body`.
pub fn compute_babeltime_md5(body: &[u8]) -> [u8; 16] {
    let mut hasher = Md5::new();
    hasher.update(b"BabelTime");

    if !body.is_empty() {
        let mut scratch = [0u8; 256];
        let mut idx = 0usize;
        let n = body.len();

        while idx + 1 < n {
            let chunk_end = (idx + scratch.len()).min(n - 1);
            let count = chunk_end - idx;
            for k in 0..count {
                scratch[k] = body[idx + k + 1] ^ body[idx + k];
            }
            hasher.update(&scratch[..count]);
            idx = chunk_end;
        }

        let tail = [body[n - 1] ^ ((n & 0xFF) as u8)];
        hasher.update(&tail);
    }

    hasher.finalize()
}
