//! Babeltime `0xFEFEFEFE` asset container and `CConfigManager` hex-cell decryptor.
//!
//! Delegates all canonical key tables (`BT_KEY_TABLES`) and magic constants to
//! [`gserver_protocol::bt_decrypt`] — eliminating duplicate key definitions across crates (#12).

use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{OnceLock, RwLock};

pub use gserver_protocol::bt_decrypt::{BT_DECRYPT_HEADER_SIZE, BT_DECRYPT_MAGIC};

pub use crate::asset_paths::{
    normalize_asset_path, replace_file_extension, resolve_relative_asset_path,
};

pub const BT_MAX_KEY_INDEX: u8 = 15;
pub const BT_KEY_TABLE_COUNT: usize = 16;
pub const BT_MAX_KEY_LENGTH: usize = 508;

/// Complete 16-slot default key table backed by canonical `gserver_protocol::bt_decrypt::BT_KEY_TABLES`.
pub const BT_DEFAULT_KEY_TABLES: [&[u8]; BT_KEY_TABLE_COUNT] =
    gserver_protocol::bt_decrypt::BT_KEY_TABLES;

static HAS_RUNTIME_KEYS: AtomicBool = AtomicBool::new(false);

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[repr(u32)]
pub enum DecryptStatus {
    Ok = 0,
    NotEncrypted = 1,
    InvalidBuffer = 2,
    TruncatedHeader = 3,
    PayloadLengthMismatch = 4,
    UnsupportedAlgoIndex = 5,
    InvalidKeyIndex = 6,
    MissingKeyTable = 7,
}

impl DecryptStatus {
    pub const fn as_str(self) -> &'static str {
        match self {
            Self::Ok => "OK",
            Self::NotEncrypted => "NOT_ENCRYPTED",
            Self::InvalidBuffer => "INVALID_BUFFER",
            Self::TruncatedHeader => "TRUNCATED_HEADER",
            Self::PayloadLengthMismatch => "PAYLOAD_LENGTH_MISMATCH",
            Self::UnsupportedAlgoIndex => "UNSUPPORTED_ALGO_INDEX",
            Self::InvalidKeyIndex => "INVALID_KEY_INDEX",
            Self::MissingKeyTable => "MISSING_KEY_TABLE",
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct DecryptResult {
    pub status: DecryptStatus,
    pub magic: u32,
    pub algo_index: u8,
    pub key_index: u8,
    pub header_payload_size: u32,
    pub actual_payload_size: usize,
    pub message: String,
}

impl DecryptResult {
    pub const fn ok(&self) -> bool {
        matches!(self.status, DecryptStatus::Ok)
    }
}

impl std::fmt::Display for DecryptResult {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(
            f,
            "status={} magic=0x{:08X} algo={} key_index={} header_payload={} actual_payload={} detail=\"{}\"",
            self.status.as_str(),
            self.magic,
            self.algo_index,
            self.key_index,
            self.header_payload_size,
            self.actual_payload_size,
            self.message
        )
    }
}

impl std::error::Error for DecryptResult {}

fn runtime_keys() -> &'static RwLock<[Option<Vec<u8>>; BT_KEY_TABLE_COUNT]> {
    static RUNTIME_KEYS: OnceLock<RwLock<[Option<Vec<u8>>; BT_KEY_TABLE_COUNT]>> = OnceLock::new();
    RUNTIME_KEYS.get_or_init(|| RwLock::new(std::array::from_fn(|_| None)))
}

#[inline]
fn read_le_u32(bytes: &[u8]) -> u32 {
    u32::from_le_bytes([bytes[0], bytes[1], bytes[2], bytes[3]])
}

pub fn has_decrypt_keys() -> bool {
    if HAS_RUNTIME_KEYS.load(Ordering::Acquire) {
        if let Ok(guard) = runtime_keys().read() {
            if guard
                .iter()
                .any(|slot| slot.as_ref().is_some_and(|v| !v.is_empty()))
            {
                return true;
            }
        }
    }
    BT_DEFAULT_KEY_TABLES.iter().any(|k| !k.is_empty())
}

pub fn register_key_table(key_index: u8, key_data: &[u8]) -> bool {
    if key_index > BT_MAX_KEY_INDEX || key_data.is_empty() || key_data.len() > BT_MAX_KEY_LENGTH {
        return false;
    }
    if let Ok(mut guard) = runtime_keys().write() {
        guard[usize::from(key_index)] = Some(key_data.to_vec());
        HAS_RUNTIME_KEYS.store(true, Ordering::Release);
        true
    } else {
        false
    }
}

pub fn clear_runtime_key_tables() {
    if let Ok(mut guard) = runtime_keys().write() {
        for slot in guard.iter_mut() {
            *slot = None;
        }
        HAS_RUNTIME_KEYS.store(false, Ordering::Release);
    }
}

#[inline]
fn with_resolved_key<R>(key_index: u8, f: impl FnOnce(&[u8]) -> R) -> Option<R> {
    if key_index > BT_MAX_KEY_INDEX {
        return None;
    }
    let idx = usize::from(key_index);
    if HAS_RUNTIME_KEYS.load(Ordering::Acquire) {
        if let Ok(guard) = runtime_keys().read() {
            if let Some(custom) = guard[idx].as_deref() {
                if !custom.is_empty() {
                    return Some(f(custom));
                }
            }
        }
    }
    let default_key = BT_DEFAULT_KEY_TABLES[idx];
    if default_key.is_empty() {
        None
    } else {
        Some(f(default_key))
    }
}

#[inline]
fn xor_even_bytes_in_place(payload: &mut [u8], key: &[u8]) {
    let payload_len = payload.len();
    if payload_len == 0 {
        return;
    }
    let key_len = key.len();
    if key_len == 1 {
        let k0 = key[0];
        for slot in payload.iter_mut().step_by(2) {
            *slot ^= k0;
        }
        return;
    }
    let mut k_idx = payload_len % key_len;
    let mut i = 0usize;
    while i < payload_len {
        payload[i] ^= key[k_idx];
        i += 2;
        k_idx += 2;
        if k_idx >= key_len {
            k_idx -= key_len;
        }
    }
}

#[inline]
fn validate_bt_header_32(
    header: &[u8; BT_DECRYPT_HEADER_SIZE],
    payload_len: usize,
) -> Result<(u32, u8, u8), DecryptResult> {
    let magic = read_le_u32(&header[0..4]);
    let header_payload_size = read_le_u32(&header[4..8]);
    let algo_index = header[8];
    let key_index = header[9];

    if magic != BT_DECRYPT_MAGIC {
        return Err(DecryptResult {
            status: DecryptStatus::NotEncrypted,
            magic,
            algo_index,
            key_index,
            header_payload_size,
            actual_payload_size: payload_len,
            message: "No 0xFEFEFEFE header; plaintext asset".to_string(),
        });
    }

    if payload_len != usize::try_from(header_payload_size).unwrap_or(usize::MAX) {
        return Err(DecryptResult {
            status: DecryptStatus::PayloadLengthMismatch,
            magic,
            algo_index,
            key_index,
            header_payload_size,
            actual_payload_size: payload_len,
            message: "Header payload size does not match (totalSize - 32)".to_string(),
        });
    }

    if algo_index != 0 && algo_index != 1 {
        return Err(DecryptResult {
            status: DecryptStatus::UnsupportedAlgoIndex,
            magic,
            algo_index,
            key_index,
            header_payload_size,
            actual_payload_size: payload_len,
            message: "Unsupported encryption algorithm index in header[8]".to_string(),
        });
    }

    if key_index > BT_MAX_KEY_INDEX {
        return Err(DecryptResult {
            status: DecryptStatus::InvalidKeyIndex,
            magic,
            algo_index,
            key_index,
            header_payload_size,
            actual_payload_size: payload_len,
            message: "Key index out of range (expected 0..=15)".to_string(),
        });
    }

    Ok((header_payload_size, algo_index, key_index))
}

pub fn is_bt_encrypted_buffer(data: &[u8]) -> bool {
    data.len() >= BT_DECRYPT_HEADER_SIZE && read_le_u32(&data[..4]) == BT_DECRYPT_MAGIC
}

pub fn decrypt_basic_in_place(data: &mut [u8]) -> Result<DecryptResult, DecryptResult> {
    if data.len() < BT_DECRYPT_HEADER_SIZE {
        let magic = if data.len() >= 4 {
            read_le_u32(&data[..4])
        } else {
            0
        };
        return Err(DecryptResult {
            status: DecryptStatus::TruncatedHeader,
            magic,
            algo_index: 0,
            key_index: 0,
            header_payload_size: 0,
            actual_payload_size: 0,
            message: "Buffer smaller than 32-byte GServer header".to_string(),
        });
    }

    let (hdr_slice, payload) = data.split_at_mut(BT_DECRYPT_HEADER_SIZE);
    let mut header = [0u8; BT_DECRYPT_HEADER_SIZE];
    header.copy_from_slice(hdr_slice);
    let payload_len = payload.len();
    let (header_payload_size, algo_index, key_index) = validate_bt_header_32(&header, payload_len)?;

    let applied = with_resolved_key(key_index, |key| {
        xor_even_bytes_in_place(payload, key);
    });

    if applied.is_none() {
        return Err(DecryptResult {
            status: DecryptStatus::MissingKeyTable,
            magic: BT_DECRYPT_MAGIC,
            algo_index,
            key_index,
            header_payload_size,
            actual_payload_size: payload_len,
            message: "Key table slot is empty".to_string(),
        });
    }

    Ok(DecryptResult {
        status: DecryptStatus::Ok,
        magic: BT_DECRYPT_MAGIC,
        algo_index,
        key_index,
        header_payload_size,
        actual_payload_size: payload_len,
        message: "Decrypted successfully".to_string(),
    })
}

pub fn decrypt_buffer_in_place(
    data: &mut [u8],
    size: &mut usize,
) -> Result<DecryptResult, DecryptResult> {
    if *size > data.len() {
        return Err(DecryptResult {
            status: DecryptStatus::InvalidBuffer,
            magic: 0,
            algo_index: 0,
            key_index: 0,
            header_payload_size: 0,
            actual_payload_size: 0,
            message: "Declared size exceeds slice capacity".to_string(),
        });
    }

    let active_len = *size;
    if active_len < BT_DECRYPT_HEADER_SIZE {
        if active_len >= 4 && read_le_u32(&data[..4]) == BT_DECRYPT_MAGIC {
            return Err(DecryptResult {
                status: DecryptStatus::TruncatedHeader,
                magic: BT_DECRYPT_MAGIC,
                algo_index: 0,
                key_index: 0,
                header_payload_size: 0,
                actual_payload_size: 0,
                message: "Truncated 0xFEFEFEFE header (< 32 bytes)".to_string(),
            });
        }
        return Err(DecryptResult {
            status: DecryptStatus::NotEncrypted,
            magic: 0,
            algo_index: 0,
            key_index: 0,
            header_payload_size: 0,
            actual_payload_size: active_len,
            message: "Buffer shorter than 32-byte header; treating as plaintext".to_string(),
        });
    }

    let diag = decrypt_basic_in_place(&mut data[..active_len])?;
    let payload_len = active_len - BT_DECRYPT_HEADER_SIZE;
    if payload_len > 0 {
        data.copy_within(BT_DECRYPT_HEADER_SIZE..active_len, 0);
    }
    data[payload_len..active_len].fill(0);
    *size = payload_len;
    Ok(diag)
}

pub fn bt_decrypt(data: &mut [u8], size: &mut usize) -> bool {
    decrypt_buffer_in_place(data, size).is_ok()
}

pub fn bt_decrypt_vec(raw: &[u8]) -> Result<Vec<u8>, DecryptResult> {
    if raw.len() >= 4
        && raw.len() < BT_DECRYPT_HEADER_SIZE
        && read_le_u32(&raw[..4]) == BT_DECRYPT_MAGIC
    {
        return Err(DecryptResult {
            status: DecryptStatus::TruncatedHeader,
            magic: BT_DECRYPT_MAGIC,
            algo_index: 0,
            key_index: 0,
            header_payload_size: 0,
            actual_payload_size: 0,
            message: "Truncated 0xFEFEFEFE header (< 32 bytes)".to_string(),
        });
    }
    if !is_bt_encrypted_buffer(raw) {
        return Ok(raw.to_vec());
    }
    bt_decrypt_strict(raw)
}

pub fn bt_decrypt_strict(raw: &[u8]) -> Result<Vec<u8>, DecryptResult> {
    if raw.len() < BT_DECRYPT_HEADER_SIZE {
        if raw.len() >= 4 && read_le_u32(&raw[..4]) == BT_DECRYPT_MAGIC {
            return Err(DecryptResult {
                status: DecryptStatus::TruncatedHeader,
                magic: BT_DECRYPT_MAGIC,
                algo_index: 0,
                key_index: 0,
                header_payload_size: 0,
                actual_payload_size: 0,
                message: "Truncated 0xFEFEFEFE header (< 32 bytes)".to_string(),
            });
        }
        return Err(DecryptResult {
            status: DecryptStatus::NotEncrypted,
            magic: 0,
            algo_index: 0,
            key_index: 0,
            header_payload_size: 0,
            actual_payload_size: raw.len(),
            message: "Buffer shorter than 32-byte header; treating as plaintext".to_string(),
        });
    }

    let mut header = [0u8; BT_DECRYPT_HEADER_SIZE];
    header.copy_from_slice(&raw[..BT_DECRYPT_HEADER_SIZE]);
    let payload_src = &raw[BT_DECRYPT_HEADER_SIZE..];
    let payload_len = payload_src.len();
    let (header_payload_size, algo_index, key_index) = validate_bt_header_32(&header, payload_len)?;

    with_resolved_key(key_index, |key| {
        let mut out = payload_src.to_vec();
        xor_even_bytes_in_place(&mut out, key);
        out
    })
    .ok_or_else(|| DecryptResult {
        status: DecryptStatus::MissingKeyTable,
        magic: BT_DECRYPT_MAGIC,
        algo_index,
        key_index,
        header_payload_size,
        actual_payload_size: payload_len,
        message: "Key table slot is empty".to_string(),
    })
}

pub fn bt_encrypt_vec(
    plaintext: &[u8],
    algo_index: u8,
    key_index: u8,
) -> Result<Vec<u8>, DecryptResult> {
    if algo_index != 0 && algo_index != 1 {
        return Err(DecryptResult {
            status: DecryptStatus::UnsupportedAlgoIndex,
            magic: BT_DECRYPT_MAGIC,
            algo_index,
            key_index,
            header_payload_size: 0,
            actual_payload_size: plaintext.len(),
            message: "Unsupported encryption algorithm index".to_string(),
        });
    }
    let Ok(payload_u32) = u32::try_from(plaintext.len()) else {
        return Err(DecryptResult {
            status: DecryptStatus::PayloadLengthMismatch,
            magic: BT_DECRYPT_MAGIC,
            algo_index,
            key_index,
            header_payload_size: u32::MAX,
            actual_payload_size: plaintext.len(),
            message: "Plaintext exceeds u32::MAX".to_string(),
        });
    };

    let mut out = Vec::with_capacity(BT_DECRYPT_HEADER_SIZE + plaintext.len());
    out.extend_from_slice(&BT_DECRYPT_MAGIC.to_le_bytes());
    out.extend_from_slice(&payload_u32.to_le_bytes());
    out.push(algo_index);
    out.push(key_index);
    out.extend_from_slice(&[0u8; 22]);
    out.extend_from_slice(plaintext);

    decrypt_basic_in_place(&mut out)?;
    Ok(out)
}

#[inline]
fn hex_nibble(b: u8) -> Option<u8> {
    match b {
        b'0'..=b'9' => Some(b - b'0'),
        b'a'..=b'f' => Some(b - b'a' + 10),
        b'A'..=b'F' => Some(b - b'A' + 10),
        _ => None,
    }
}

#[inline]
fn hex_decode_into(src: &[u8], dst: &mut [u8]) -> bool {
    if src.len() != dst.len() * 2 {
        return false;
    }
    for (idx, slot) in dst.iter_mut().enumerate() {
        let Some(hi) = hex_nibble(src[idx * 2]) else {
            return false;
        };
        let Some(lo) = hex_nibble(src[idx * 2 + 1]) else {
            return false;
        };
        *slot = (hi << 4) | lo;
    }
    true
}

fn hex_decode(src: &[u8]) -> Option<Vec<u8>> {
    if !src.len().is_multiple_of(2) {
        return None;
    }
    let mut out = vec![0u8; src.len() / 2];
    if hex_decode_into(src, &mut out) {
        Some(out)
    } else {
        None
    }
}

pub fn decrypt_babeltime_cell(raw_col: &str) -> Result<String, DecryptResult> {
    let trimmed = raw_col.trim_end_matches(['\r', '\n', ' ', '\t']);
    let bytes = trimmed.as_bytes();
    if bytes.len() >= 64
        && bytes.len().is_multiple_of(2)
        && bytes[..8].eq_ignore_ascii_case(b"fefefefe")
    {
        let mut header = [0u8; BT_DECRYPT_HEADER_SIZE];
        if hex_decode_into(&bytes[..64], &mut header) {
            if let Some(mut payload) = hex_decode(&bytes[64..]) {
                let payload_len = payload.len();
                let (header_payload_size, algo_index, key_index) =
                    validate_bt_header_32(&header, payload_len)?;
                let applied = with_resolved_key(key_index, |key| {
                    xor_even_bytes_in_place(&mut payload, key);
                });
                if applied.is_none() {
                    return Err(DecryptResult {
                        status: DecryptStatus::MissingKeyTable,
                        magic: BT_DECRYPT_MAGIC,
                        algo_index,
                        key_index,
                        header_payload_size,
                        actual_payload_size: payload_len,
                        message: "Key table slot is empty".to_string(),
                    });
                }
                return Ok(String::from_utf8(payload)
                    .unwrap_or_else(|e| String::from_utf8_lossy(&e.into_bytes()).into_owned()));
            }
        }
    }
    Ok(raw_col.to_string())
}
