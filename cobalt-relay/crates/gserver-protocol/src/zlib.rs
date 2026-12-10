use std::cell::RefCell;

use flate2::{Compress, Compression, Decompress, FlushCompress, FlushDecompress, Status};

use crate::error::ZlibError;

thread_local! {
    static TLS_DECOMPRESS: RefCell<Decompress> = RefCell::new(Decompress::new(true));
    static TLS_COMPRESS_DEFAULT: RefCell<Compress> =
        RefCell::new(Compress::new(Compression::default(), true));
    static TLS_COMPRESS_FAST: RefCell<Compress> =
        RefCell::new(Compress::new(Compression::fast(), true));
    static TLS_COMPRESS_STORED: RefCell<Compress> =
        RefCell::new(Compress::new(Compression::none(), true));
}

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

pub fn zlib_decompress_with_limit(
    input: &[u8],
    max_output_size: usize,
) -> Result<Vec<u8>, ZlibError> {
    if input.len() < 6 {
        return Err(ZlibError::UnexpectedEof);
    }
    let (cmf, flg) = (input[0], input[1]);
    if (cmf & 0x0F) != 8
        || ((cmf >> 4) & 0x0F) > 7
        || (((u16::from(cmf) << 8) | u16::from(flg)) % 31) != 0
    {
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

    let cap_limit = max_output_size.saturating_add(1);
    let init_cap = input
        .len()
        .saturating_mul(4)
        .clamp(64, 65_536)
        .min(cap_limit);
    let mut output = Vec::with_capacity(init_cap);

    TLS_DECOMPRESS.with(|cell| {
        let mut dec = cell.borrow_mut();
        dec.reset(true);
        loop {
            let in_before = dec.total_in() as usize;
            let out_before = output.len();
            if in_before > input.len() {
                return Err(ZlibError::UnexpectedEof);
            }
            let rem = &input[in_before..];
            let status = match dec.decompress_vec(rem, &mut output, FlushDecompress::None) {
                Ok(s) => s,
                Err(_) => {
                    if output.len() > max_output_size {
                        return Err(ZlibError::OutputLimitExceeded { max_output_size });
                    }
                    return Err(diagnose_zlib_stream_error(input, max_output_size));
                }
            };
            if output.len() > max_output_size {
                return Err(ZlibError::OutputLimitExceeded { max_output_size });
            }
            match status {
                Status::StreamEnd => return Ok(output),
                Status::Ok | Status::BufError => {
                    let consumed = (dec.total_in() as usize).saturating_sub(in_before);
                    let produced = output.len().saturating_sub(out_before);
                    if output.len() == output.capacity() {
                        if output.len() >= cap_limit {
                            return Err(ZlibError::OutputLimitExceeded { max_output_size });
                        }
                        let grow = output.len().max(1024).min(cap_limit - output.len());
                        output.reserve_exact(grow);
                    } else if consumed == 0 && produced == 0 {
                        return Err(if rem.is_empty() {
                            ZlibError::UnexpectedEof
                        } else {
                            ZlibError::InvalidHuffmanCode
                        });
                    }
                }
            }
        }
    })
}

#[cold]
fn diagnose_zlib_stream_error(input: &[u8], max_output_size: usize) -> ZlibError {
    let deflate_input = &input[2..];
    let mut dec = Decompress::new(false);
    let mut output = Vec::new();
    let mut scratch = [0u8; 8 * 1024];

    loop {
        let (in_before, out_before) = (dec.total_in() as usize, dec.total_out() as usize);
        if in_before > deflate_input.len() {
            return ZlibError::UnexpectedEof;
        }
        let rem = &deflate_input[in_before..];
        let Ok(status) = dec.decompress(rem, &mut scratch, FlushDecompress::None) else {
            return ZlibError::InvalidHuffmanCode;
        };
        let produced = (dec.total_out() as usize).saturating_sub(out_before);
        if produced > 0 {
            if output.len().saturating_add(produced) > max_output_size {
                return ZlibError::OutputLimitExceeded { max_output_size };
            }
            output.extend_from_slice(&scratch[..produced]);
        }
        match status {
            Status::StreamEnd => break,
            Status::Ok if (dec.total_in() as usize) == in_before && produced == 0 => {
                return ZlibError::UnexpectedEof
            }
            Status::Ok => {}
            Status::BufError => {
                return if rem.is_empty() {
                    ZlibError::UnexpectedEof
                } else {
                    ZlibError::InvalidHuffmanCode
                }
            }
        }
    }

    let pos = 2 + (dec.total_in() as usize);
    let Some(trailer_slice) = input.get(pos..pos + 4) else {
        return ZlibError::UnexpectedEof;
    };
    let expected = u32::from_be_bytes([
        trailer_slice[0],
        trailer_slice[1],
        trailer_slice[2],
        trailer_slice[3],
    ]);
    let actual = adler32(&output);
    if expected != actual {
        ZlibError::Adler32Mismatch { expected, actual }
    } else {
        ZlibError::InvalidHuffmanCode
    }
}

pub fn zlib_compress(input: &[u8]) -> Vec<u8> {
    zlib_compress_with_mode(input, CompressionMode::FixedHuffmanLz77)
}

pub fn zlib_compress_with_mode(input: &[u8], mode: CompressionMode) -> Vec<u8> {
    let tls = match mode {
        CompressionMode::Stored => &TLS_COMPRESS_STORED,
        CompressionMode::FixedLiteralsOnly => &TLS_COMPRESS_FAST,
        CompressionMode::FixedHuffmanLz77 => &TLS_COMPRESS_DEFAULT,
    };
    tls.with(|cell| {
        let mut comp = cell.borrow_mut();
        comp.reset();
        let mut out = Vec::with_capacity(input.len().min(4096) + 64);
        loop {
            let in_before = comp.total_in() as usize;
            let rem = &input[in_before.min(input.len())..];
            let status = match comp.compress_vec(rem, &mut out, FlushCompress::Finish) {
                Ok(s) => s,
                Err(_) => return Vec::new(),
            };
            match status {
                Status::StreamEnd => return out,
                Status::Ok | Status::BufError => {
                    if out.len() == out.capacity() {
                        let grow = out.len().max(1024);
                        out.reserve(grow);
                    }
                }
            }
        }
    })
}
