use std::io::Write;

use flate2::write::ZlibEncoder;
use flate2::{Compression, Decompress, FlushDecompress, Status};

use crate::error::ZlibError;

pub const DEFAULT_MAX_DECOMPRESSED_SIZE: usize = 64 * 1024 * 1024;

#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub enum CompressionMode {
    Stored,
    FixedLiteralsOnly,
    #[default]
    FixedHuffmanLz77,
}

pub fn adler32(data: &[u8]) -> u32 {
    let (mut s1, mut s2) = (1u32, 0u32);
    for chunk in data.chunks(5552) {
        for &b in chunk {
            s1 += u32::from(b);
            s2 += s1;
        }
        s1 %= 65521;
        s2 %= 65521;
    }
    (s2 << 16) | s1
}

pub fn zlib_decompress(input: &[u8]) -> Result<Vec<u8>, ZlibError> {
    zlib_decompress_with_limit(input, DEFAULT_MAX_DECOMPRESSED_SIZE)
}

pub fn zlib_decompress_with_limit(input: &[u8], max_output_size: usize) -> Result<Vec<u8>, ZlibError> {
    if input.len() < 6 {
        return Err(ZlibError::UnexpectedEof);
    }
    let (cmf, flg) = (input[0], input[1]);
    if (cmf & 0x0F) != 8 || ((cmf >> 4) & 0x0F) > 7 || (((u16::from(cmf) << 8) | u16::from(flg)) % 31) != 0 {
        return Err(ZlibError::InvalidZlibHeader { cmf, flg });
    }
    if (flg & 0x20) != 0 {
        return Err(ZlibError::PresetDictionaryUnsupported);
    }

    let btype = (input[2] >> 1) & 0x03;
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
    let mut dec = Decompress::new(false);
    let mut output = Vec::new();
    let mut scratch = [0u8; 16 * 1024];

    loop {
        let (in_before, out_before) = (dec.total_in() as usize, dec.total_out() as usize);
        if in_before > deflate_input.len() {
            return Err(ZlibError::UnexpectedEof);
        }
        let rem = &deflate_input[in_before..];
        let status = dec.decompress(rem, &mut scratch, FlushDecompress::None).map_err(|_| ZlibError::InvalidHuffmanCode)?;
        let produced = (dec.total_out() as usize).saturating_sub(out_before);
        if produced > 0 {
            if output.len().saturating_add(produced) > max_output_size {
                return Err(ZlibError::OutputLimitExceeded { max_output_size });
            }
            output.extend_from_slice(&scratch[..produced]);
        }
        match status {
            Status::StreamEnd => break,
            Status::Ok if (dec.total_in() as usize) == in_before && produced == 0 => return Err(ZlibError::UnexpectedEof),
            Status::Ok => {}
            Status::BufError => return Err(if rem.is_empty() { ZlibError::UnexpectedEof } else { ZlibError::InvalidHuffmanCode }),
        }
    }

    let pos = 2 + (dec.total_in() as usize);
    let trailer: [u8; 4] = input.get(pos..pos + 4).ok_or(ZlibError::UnexpectedEof)?.try_into().unwrap();
    let expected = u32::from_be_bytes(trailer);
    let actual = adler32(&output);
    if expected != actual {
        return Err(ZlibError::Adler32Mismatch { expected, actual });
    }
    Ok(output)
}

pub fn zlib_compress(input: &[u8]) -> Vec<u8> {
    zlib_compress_with_mode(input, CompressionMode::FixedHuffmanLz77)
}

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
