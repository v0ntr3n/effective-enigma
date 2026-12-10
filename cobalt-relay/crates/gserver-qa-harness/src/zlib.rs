use std::fmt;

use gserver_protocol::error::ZlibError as ProtoZlibError;
use gserver_protocol::zlib::zlib_decompress_with_limit;
pub use gserver_protocol::zlib::{adler32, zlib_compress};

const ADLER_MOD: u64 = 65521;

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ZlibError {
    TruncatedHeader,
    InvalidCompressionMethod(u8),
    InvalidWindowSize(u8),
    HeaderChecksumFailed,
    PresetDictUnsupported,
    UnexpectedEof,
    ReservedBlockType,
    StoredLengthComplementMismatch,
    InvalidHuffmanTree,
    InvalidSymbol,
    InvalidDistanceCode(u16),
    DistanceBeforeStart { dist: usize, available: usize },
    OutputLimitExceeded { limit: usize },
    Adler32Mismatch { expected: u32, actual: u32 },
}

impl fmt::Display for ZlibError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::TruncatedHeader => write!(f, "zlib stream shorter than 6-byte header+trailer"),
            Self::InvalidCompressionMethod(cm) => write!(f, "invalid zlib CM={cm} (expected 8)"),
            Self::InvalidWindowSize(ci) => write!(f, "invalid zlib CINFO={ci} (expected <= 7)"),
            Self::HeaderChecksumFailed => write!(f, "zlib CMF/FLG FCHECK modulo-31 failed"),
            Self::PresetDictUnsupported => write!(f, "zlib FDICT preset dictionary unsupported"),
            Self::UnexpectedEof => write!(f, "unexpected EOF in DEFLATE bitstream"),
            Self::ReservedBlockType => write!(f, "reserved DEFLATE block type BTYPE=11"),
            Self::StoredLengthComplementMismatch => write!(f, "stored block LEN != !NLEN"),
            Self::InvalidHuffmanTree => write!(f, "invalid or oversubscribed Huffman code lengths"),
            Self::InvalidSymbol => write!(f, "unassigned Huffman code encountered"),
            Self::InvalidDistanceCode(code) => write!(f, "reserved DEFLATE distance code {code}"),
            Self::DistanceBeforeStart { dist, available } => write!(
                f,
                "LZ77 back-reference distance {dist} exceeds output length {available}"
            ),
            Self::OutputLimitExceeded { limit } => {
                write!(f, "decompressed output exceeds limit {limit} bytes")
            }
            Self::Adler32Mismatch { expected, actual } => write!(
                f,
                "zlib Adler-32 mismatch: expected 0x{expected:08x}, computed 0x{actual:08x}"
            ),
        }
    }
}

pub(crate) fn map_proto_zlib_error(err: ProtoZlibError) -> ZlibError {
    match err {
        ProtoZlibError::UnexpectedEof => ZlibError::UnexpectedEof,
        ProtoZlibError::InvalidZlibHeader { cmf, .. } => {
            if (cmf & 0x0F) != 8 {
                ZlibError::InvalidCompressionMethod(cmf & 0x0F)
            } else if (cmf >> 4) > 7 {
                ZlibError::InvalidWindowSize(cmf >> 4)
            } else {
                ZlibError::HeaderChecksumFailed
            }
        }
        ProtoZlibError::PresetDictionaryUnsupported => ZlibError::PresetDictUnsupported,
        ProtoZlibError::InvalidBlockType => ZlibError::ReservedBlockType,
        ProtoZlibError::StoredLengthMismatch { .. } => ZlibError::StoredLengthComplementMismatch,
        ProtoZlibError::InvalidDynamicHeader { .. }
        | ProtoZlibError::InvalidHuffmanTable(_)
        | ProtoZlibError::InvalidCodeLengthRepeat => ZlibError::InvalidHuffmanTree,
        ProtoZlibError::InvalidHuffmanCode => ZlibError::InvalidSymbol,
        ProtoZlibError::InvalidBackReference {
            distance,
            output_len,
        } => ZlibError::DistanceBeforeStart {
            dist: distance,
            available: output_len,
        },
        ProtoZlibError::OutputLimitExceeded { max_output_size } => ZlibError::OutputLimitExceeded {
            limit: max_output_size,
        },
        ProtoZlibError::Adler32Mismatch { expected, actual } => {
            ZlibError::Adler32Mismatch { expected, actual }
        }
    }
}

pub fn zlib_decompress_bounded(input: &[u8], max_output: usize) -> Result<Vec<u8>, ZlibError> {
    if input.len() < 6 {
        return Err(ZlibError::TruncatedHeader);
    }
    zlib_decompress_with_limit(input, max_output).map_err(map_proto_zlib_error)
}

pub fn craft_zlib_zero_bomb(target_zeros: usize) -> Vec<u8> {
    if target_zeros == 0 {
        return zlib_compress(&[]);
    }
    let mut out = Vec::with_capacity(target_zeros / 128 + 32);
    out.extend_from_slice(&[0x78, 0x9C]);
    let (mut bit_buf, mut bit_count) = (0b011u64, 3u8);
    let mut push_bits = |val: u32, count: u8| {
        bit_buf |= (u64::from(val) & ((1u64 << count) - 1)) << bit_count;
        bit_count += count;
        while bit_count >= 8 {
            out.push((bit_buf & 0xFF) as u8);
            bit_buf >>= 8;
            bit_count -= 8;
        }
    };
    let lit_zero = u32::from(0x30u16.reverse_bits() >> 8);
    let len_258 = u32::from(0xC5u16.reverse_bits() >> 8);

    push_bits(lit_zero, 8);
    let mut rem = target_zeros - 1;
    while rem >= 258 {
        push_bits(len_258, 8);
        push_bits(0, 5);
        rem -= 258;
    }
    for _ in 0..rem {
        push_bits(lit_zero, 8);
    }
    push_bits(0, 7);
    if bit_count > 0 {
        out.push((bit_buf & 0xFF) as u8);
    }
    let checksum = ((((target_zeros as u64) % ADLER_MOD) as u32) << 16) | 1;
    out.extend_from_slice(&checksum.to_be_bytes());
    out
}
