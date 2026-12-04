//! RFC 1950 (Zlib) + RFC 1951 (Deflate) decompressor and compressor backed by
//! `flate2` (`zlib-rs` pure-Rust SIMD backend) with strict header validation,
//! decompression-bomb output limits, and Adler-32 integrity verification.

use std::io::Write;

use flate2::write::ZlibEncoder;
use flate2::{Compression, Decompress, FlushDecompress, Status};

use crate::error::ZlibError;

/// Default maximum decompressed output size (64 MiB, matching `LCPacket.h`).
pub const DEFAULT_MAX_DECOMPRESSED_SIZE: usize = 64 * 1024 * 1024;

const MOD_ADLER: u32 = 65521;
const ADLER_NMAX: usize = 5552;

/// Compression strategy for [`zlib_compress_with_mode`].
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub enum CompressionMode {
    /// RFC 1951 Stored (`BTYPE=00`) uncompressed blocks inside an RFC 1950 Zlib stream.
    Stored,
    /// Fast compression inside an RFC 1950 Zlib stream.
    FixedLiteralsOnly,
    /// Default LZ77 + Huffman compression inside an RFC 1950 Zlib stream (default).
    #[default]
    FixedHuffmanLz77,
}

/// Computes the RFC 1950 Adler-32 checksum of `data`.
pub fn adler32(data: &[u8]) -> u32 {
    let mut s1: u32 = 1;
    let mut s2: u32 = 0;

    for chunk in data.chunks(ADLER_NMAX) {
        for &b in chunk {
            s1 += u32::from(b);
            s2 += s1;
        }
        s1 %= MOD_ADLER;
        s2 %= MOD_ADLER;
    }

    (s2 << 16) | s1
}

/// Decompresses an RFC 1950 Zlib stream using [`DEFAULT_MAX_DECOMPRESSED_SIZE`] (64 MiB).
pub fn zlib_decompress(input: &[u8]) -> Result<Vec<u8>, ZlibError> {
    zlib_decompress_with_limit(input, DEFAULT_MAX_DECOMPRESSED_SIZE)
}

/// Decompresses an RFC 1950 Zlib stream while enforcing `max_output_size` bytes.
pub fn zlib_decompress_with_limit(
    input: &[u8],
    max_output_size: usize,
) -> Result<Vec<u8>, ZlibError> {
    if input.len() < 6 {
        return Err(ZlibError::UnexpectedEof);
    }

    let cmf = input[0];
    let flg = input[1];
    let cm = cmf & 0x0F;
    let cinfo = (cmf >> 4) & 0x0F;
    let hdr_u16 = (u16::from(cmf) << 8) | u16::from(flg);

    if cm != 8 || cinfo > 7 || (hdr_u16 % 31) != 0 {
        return Err(ZlibError::InvalidZlibHeader { cmf, flg });
    }
    if (flg & 0x20) != 0 {
        return Err(ZlibError::PresetDictionaryUnsupported);
    }

    // Fast RFC 1951 first-block validation so malformed block headers map to structured errors.
    let first_deflate_byte = input[2];
    let btype = (first_deflate_byte >> 1) & 0x03;
    if btype == 0b11 {
        return Err(ZlibError::InvalidBlockType);
    }
    if btype == 0b00 {
        if input.len() < 7 {
            return Err(ZlibError::UnexpectedEof);
        }
        let len = u16::from_le_bytes([input[3], input[4]]);
        let nlen = u16::from_le_bytes([input[5], input[6]]);
        if len != !nlen {
            return Err(ZlibError::StoredLengthMismatch { len, nlen });
        }
    }

    let deflate_input = &input[2..];
    let mut decompressor = Decompress::new(false);
    let mut output = Vec::new();
    let mut scratch = [0u8; 16 * 1024];

    loop {
        let in_before = decompressor.total_in() as usize;
        let out_before = decompressor.total_out() as usize;

        if in_before > deflate_input.len() {
            return Err(ZlibError::UnexpectedEof);
        }

        let remaining_in = &deflate_input[in_before..];
        let status = decompressor
            .decompress(remaining_in, &mut scratch, FlushDecompress::None)
            .map_err(|_| ZlibError::InvalidHuffmanCode)?;

        let produced = (decompressor.total_out() as usize).saturating_sub(out_before);
        if produced > 0 {
            if output.len().saturating_add(produced) > max_output_size {
                return Err(ZlibError::OutputLimitExceeded { max_output_size });
            }
            output.extend_from_slice(&scratch[..produced]);
        }

        match status {
            Status::StreamEnd => break,
            Status::Ok => {
                let consumed = (decompressor.total_in() as usize).saturating_sub(in_before);
                if consumed == 0 && produced == 0 {
                    return Err(ZlibError::UnexpectedEof);
                }
            }
            Status::BufError => {
                if remaining_in.is_empty() {
                    return Err(ZlibError::UnexpectedEof);
                }
                return Err(ZlibError::InvalidHuffmanCode);
            }
        }
    }

    let trailer_pos = 2 + (decompressor.total_in() as usize);
    if trailer_pos + 4 > input.len() {
        return Err(ZlibError::UnexpectedEof);
    }
    let expected = u32::from_be_bytes([
        input[trailer_pos],
        input[trailer_pos + 1],
        input[trailer_pos + 2],
        input[trailer_pos + 3],
    ]);
    let actual = adler32(&output);
    if expected != actual {
        return Err(ZlibError::Adler32Mismatch { expected, actual });
    }

    Ok(output)
}

/// Compresses `input` into a valid RFC 1950 Zlib stream using [`CompressionMode::FixedHuffmanLz77`].
pub fn zlib_compress(input: &[u8]) -> Vec<u8> {
    zlib_compress_with_mode(input, CompressionMode::FixedHuffmanLz77)
}

/// Compresses `input` into a valid RFC 1950 Zlib stream with the chosen [`CompressionMode`].
pub fn zlib_compress_with_mode(input: &[u8], mode: CompressionMode) -> Vec<u8> {
    let level = match mode {
        CompressionMode::Stored => Compression::none(),
        CompressionMode::FixedLiteralsOnly => Compression::fast(),
        CompressionMode::FixedHuffmanLz77 => Compression::default(),
    };
    let mut encoder = ZlibEncoder::new(Vec::with_capacity(input.len().min(4096) + 32), level);
    let _ = encoder.write_all(input);
    encoder.finish().unwrap_or_default()
}
