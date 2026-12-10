use std::fmt;

use crate::error::{FrameError, ProtocolError};
use crate::md5::compute_babeltime_md5;
use crate::zlib::{
    zlib_compress_with_mode, zlib_decompress_with_limit, CompressionMode,
    DEFAULT_MAX_DECOMPRESSED_SIZE,
};

pub const C2S_LCPACKET_HEADER_SIZE: usize = 24;
pub const C2S_RAW_HEADER_SIZE: usize = 4;
pub const S2C_HEADER_SIZE: usize = 8;
pub const DEFAULT_MAX_FRAME_BODY_LEN: u32 = 16 * 1024 * 1024;

const RX_BUF_SHRINK_THRESHOLD: usize = 262_144;
const RX_BUF_SHRINK_TARGET: usize = 8_192;

#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub enum C2sFrameMode {
    #[default]
    Auto,
    LcPacket24,
    Raw4Byte,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum C2sWireKind {
    LcPacket24 { compressed: bool, md5: [u8; 16] },
    Raw4Byte,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct C2sFrame {
    pub wire_body_len: u32,
    pub kind: C2sWireKind,
    pub amf3_payload: Vec<u8>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum C2sParserState {
    Idle,
    AwaitingLengthPrefix {
        buffered_bytes: usize,
    },
    AwaitingHeader {
        declared_body_len: u32,
        buffered_bytes: usize,
    },
    AwaitingBody {
        declared_body_len: u32,
        buffered_bytes: usize,
    },
}

impl fmt::Display for C2sParserState {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match *self {
            Self::Idle => write!(f, "Idle"),
            Self::AwaitingLengthPrefix { buffered_bytes } => {
                write!(f, "AwaitingLengthPrefix({buffered_bytes}/4B)")
            }
            Self::AwaitingHeader {
                declared_body_len,
                buffered_bytes,
            } => write!(
                f,
                "AwaitingHeader(buffered={buffered_bytes}B, declared_body={declared_body_len}B)"
            ),
            Self::AwaitingBody {
                declared_body_len,
                buffered_bytes,
            } => write!(
                f,
                "AwaitingBody(buffered={buffered_bytes}B, declared_body={declared_body_len}B)"
            ),
        }
    }
}

pub fn encode_c2s_lcpacket(amf3_payload: &[u8], compress: bool) -> Result<Vec<u8>, ProtocolError> {
    encode_c2s_lcpacket_with_mode(amf3_payload, compress, CompressionMode::FixedHuffmanLz77)
}

pub fn encode_c2s_lcpacket_with_mode(
    amf3_payload: &[u8],
    compress: bool,
    compression_mode: CompressionMode,
) -> Result<Vec<u8>, ProtocolError> {
    let compressed;
    let body = if compress {
        compressed = zlib_compress_with_mode(amf3_payload, compression_mode);
        compressed.as_slice()
    } else {
        amf3_payload
    };
    if body.is_empty() {
        return Err(FrameError::ZeroBodyLength.into());
    }
    let body_len =
        u32::try_from(body.len()).map_err(|_| FrameError::PayloadOverflow { len: body.len() })?;
    let mut frame = Vec::with_capacity(C2S_LCPACKET_HEADER_SIZE + body.len());
    frame.extend_from_slice(&body_len.to_be_bytes());
    frame.extend_from_slice(&[u8::from(compress), 1, 1, 1]);
    frame.extend_from_slice(&compute_babeltime_md5(body));
    frame.extend_from_slice(body);
    Ok(frame)
}

pub fn encode_c2s_raw_frame(amf3_payload: &[u8]) -> Result<Vec<u8>, ProtocolError> {
    if amf3_payload.is_empty() {
        return Err(FrameError::ZeroBodyLength.into());
    }
    let body_len = u32::try_from(amf3_payload.len()).map_err(|_| FrameError::PayloadOverflow {
        len: amf3_payload.len(),
    })?;
    let mut frame = Vec::with_capacity(C2S_RAW_HEADER_SIZE + amf3_payload.len());
    frame.extend_from_slice(&body_len.to_be_bytes());
    frame.extend_from_slice(amf3_payload);
    Ok(frame)
}

#[derive(Debug, Clone, Default)]
struct RxBuf {
    buf: Vec<u8>,
    off: usize,
}

impl RxBuf {
    fn feed(&mut self, chunk: &[u8]) {
        if !chunk.is_empty() {
            self.buf.extend_from_slice(chunk);
        }
    }
    fn avail(&self) -> &[u8] {
        &self.buf[self.off..]
    }
    fn len(&self) -> usize {
        self.buf.len().saturating_sub(self.off)
    }
    fn consume(&mut self, count: usize) {
        self.off += count;
        if self.off >= self.buf.len() {
            self.buf.clear();
            self.off = 0;
            if self.buf.capacity() > RX_BUF_SHRINK_THRESHOLD {
                self.buf.shrink_to(RX_BUF_SHRINK_TARGET);
            }
        } else if self.off >= 4096 || self.off * 2 >= self.buf.len() {
            self.buf.drain(..self.off);
            self.off = 0;
        }
    }
}

fn check_body_len(avail: &[u8], max_body_len: u32) -> Result<u32, FrameError> {
    let body_len = u32::from_be_bytes([avail[0], avail[1], avail[2], avail[3]]);
    if body_len == 0 {
        Err(FrameError::ZeroBodyLength)
    } else if body_len > max_body_len {
        Err(FrameError::BodyTooLarge {
            body_len,
            max_body_len,
        })
    } else {
        Ok(body_len)
    }
}

#[derive(Debug, Clone)]
pub struct ClientRxDecoder {
    rx: RxBuf,
    mode: C2sFrameMode,
    max_body_len: u32,
    max_decompressed_len: usize,
}

impl Default for ClientRxDecoder {
    fn default() -> Self {
        Self::new(C2sFrameMode::Auto)
    }
}

impl ClientRxDecoder {
    pub fn new(mode: C2sFrameMode) -> Self {
        Self {
            rx: RxBuf::default(),
            mode,
            max_body_len: DEFAULT_MAX_FRAME_BODY_LEN,
            max_decompressed_len: DEFAULT_MAX_DECOMPRESSED_SIZE,
        }
    }
    pub fn with_limits(mut self, max_body_len: u32, max_decompressed_len: usize) -> Self {
        self.max_body_len = max_body_len;
        self.max_decompressed_len = max_decompressed_len;
        self
    }
    pub fn feed(&mut self, chunk: &[u8]) {
        self.rx.feed(chunk);
    }
    pub fn buffered_len(&self) -> usize {
        self.rx.len()
    }

    pub fn parser_state(&self) -> C2sParserState {
        let avail = self.rx.avail();
        if avail.is_empty() {
            return C2sParserState::Idle;
        }
        if avail.len() < 4 {
            return C2sParserState::AwaitingLengthPrefix {
                buffered_bytes: avail.len(),
            };
        }
        let declared_body_len = u32::from_be_bytes([avail[0], avail[1], avail[2], avail[3]]);
        let awaiting_hdr = match self.mode {
            C2sFrameMode::Raw4Byte => false,
            C2sFrameMode::LcPacket24 => avail.len() < C2S_LCPACKET_HEADER_SIZE,
            C2sFrameMode::Auto => {
                avail.len() < C2S_LCPACKET_HEADER_SIZE && (avail.len() < 5 || avail[4] <= 0x01)
            }
        };
        if awaiting_hdr {
            C2sParserState::AwaitingHeader {
                declared_body_len,
                buffered_bytes: avail.len(),
            }
        } else {
            C2sParserState::AwaitingBody {
                declared_body_len,
                buffered_bytes: avail.len(),
            }
        }
    }

    pub fn next_frame(&mut self) -> Result<Option<C2sFrame>, ProtocolError> {
        let avail = self.rx.avail();
        if avail.len() < 4 {
            return Ok(None);
        }
        let body_len = check_body_len(avail, self.max_body_len)?;
        let n = body_len as usize;

        let resolved_lc = match self.mode {
            C2sFrameMode::LcPacket24 => true,
            C2sFrameMode::Raw4Byte => false,
            C2sFrameMode::Auto => {
                if avail.len() < 5 {
                    return Ok(None);
                }
                let b4 = avail[4];
                if (0x02..=0x0C).contains(&b4) {
                    false
                } else if b4 <= 0x01 {
                    if n == 1 && avail.len() == 5 {
                        false
                    } else if avail.len() < 8 {
                        return Ok(None);
                    } else if avail[5..8] == [1, 1, 1] {
                        true
                    } else if n == 1 {
                        false
                    } else {
                        return Err(FrameError::UnrecognizedC2sHeader(
                            avail[..8].try_into().unwrap(),
                        )
                        .into());
                    }
                } else {
                    let mut hdr = [0u8; 8];
                    let k = avail.len().min(8);
                    hdr[..k].copy_from_slice(&avail[..k]);
                    return Err(FrameError::UnrecognizedC2sHeader(hdr).into());
                }
            }
        };

        if resolved_lc {
            if avail.len() >= C2S_LCPACKET_HEADER_SIZE {
                let flags: [u8; 4] = avail[4..8].try_into().unwrap();
                if flags[0] > 1 || flags[1..4] != [1, 1, 1] {
                    return Err(FrameError::InvalidLcFlags(flags).into());
                }
            }
            let total = C2S_LCPACKET_HEADER_SIZE + n;
            if avail.len() < total {
                return Ok(None);
            }
            let flags: [u8; 4] = avail[4..8].try_into().unwrap();
            let expected_md5: [u8; 16] = avail[8..24].try_into().unwrap();
            let body = &avail[24..total];
            let actual_md5 = compute_babeltime_md5(body);
            if expected_md5 != actual_md5 {
                return Err(FrameError::Md5Mismatch {
                    expected: expected_md5,
                    actual: actual_md5,
                }
                .into());
            }
            let compressed = flags[0] != 0;
            let amf3_payload = if compressed {
                zlib_decompress_with_limit(body, self.max_decompressed_len)?
            } else {
                body.to_vec()
            };
            self.rx.consume(total);
            Ok(Some(C2sFrame {
                wire_body_len: body_len,
                kind: C2sWireKind::LcPacket24 {
                    compressed,
                    md5: expected_md5,
                },
                amf3_payload,
            }))
        } else {
            let total = C2S_RAW_HEADER_SIZE + n;
            if avail.len() < total {
                return Ok(None);
            }
            let amf3_payload = avail[4..total].to_vec();
            self.rx.consume(total);
            Ok(Some(C2sFrame {
                wire_body_len: body_len,
                kind: C2sWireKind::Raw4Byte,
                amf3_payload,
            }))
        }
    }

    pub fn decode_all(&mut self) -> Result<Vec<C2sFrame>, ProtocolError> {
        let mut frames = Vec::new();
        while let Some(f) = self.next_frame()? {
            frames.push(f);
        }
        Ok(frames)
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub struct S2cFlags {
    pub flag0: u8,
    pub zipped: u8,
    pub multi: u8,
    pub flag3: u8,
}

impl S2cFlags {
    pub const fn new(zipped: bool, multi: bool) -> Self {
        Self {
            flag0: 0,
            zipped: zipped as u8,
            multi: multi as u8,
            flag3: 0,
        }
    }
    pub const fn to_bytes(self) -> [u8; 4] {
        [self.flag0, self.zipped, self.multi, self.flag3]
    }
    pub const fn from_bytes(b: [u8; 4]) -> Self {
        Self {
            flag0: b[0],
            zipped: b[1],
            multi: b[2],
            flag3: b[3],
        }
    }
    pub const fn is_zipped(self) -> bool {
        self.zipped != 0
    }
    pub const fn is_multi(self) -> bool {
        self.multi != 0
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct S2cFrame {
    pub wire_body_len: u32,
    pub flags: S2cFlags,
    pub payload: Vec<u8>,
}

#[derive(Debug, Clone)]
pub struct ServerTxEncoder {
    compression_mode: CompressionMode,
    max_body_len: u32,
}

impl Default for ServerTxEncoder {
    fn default() -> Self {
        Self::new()
    }
}

impl ServerTxEncoder {
    pub fn new() -> Self {
        Self {
            compression_mode: CompressionMode::FixedHuffmanLz77,
            max_body_len: DEFAULT_MAX_FRAME_BODY_LEN,
        }
    }

    pub fn encode_frame(
        &self,
        uncompressed_payload: &[u8],
        flags: S2cFlags,
    ) -> Result<Vec<u8>, ProtocolError> {
        let compressed;
        let wire_body = if flags.is_zipped() {
            compressed = zlib_compress_with_mode(uncompressed_payload, self.compression_mode);
            compressed.as_slice()
        } else {
            uncompressed_payload
        };
        if wire_body.is_empty() {
            return Err(FrameError::ZeroBodyLength.into());
        }
        let body_len = u32::try_from(wire_body.len()).map_err(|_| FrameError::PayloadOverflow {
            len: wire_body.len(),
        })?;
        if body_len > self.max_body_len {
            return Err(FrameError::BodyTooLarge {
                body_len,
                max_body_len: self.max_body_len,
            }
            .into());
        }
        let mut out = Vec::with_capacity(S2C_HEADER_SIZE + wire_body.len());
        out.extend_from_slice(&body_len.to_be_bytes());
        out.extend_from_slice(&flags.to_bytes());
        out.extend_from_slice(wire_body);
        Ok(out)
    }

    pub fn encode_single(
        &self,
        amf3_payload: &[u8],
        zipped: bool,
    ) -> Result<Vec<u8>, ProtocolError> {
        self.encode_frame(amf3_payload, S2cFlags::new(zipped, false))
    }

    pub fn encode_multi_amf3_payload(
        &self,
        outer_amf3_payload: &[u8],
        zipped: bool,
    ) -> Result<Vec<u8>, ProtocolError> {
        self.encode_frame(outer_amf3_payload, S2cFlags::new(zipped, true))
    }

    pub fn encode_multi_length_prefixed(
        &self,
        sub_payloads: &[&[u8]],
        zipped: bool,
    ) -> Result<Vec<u8>, ProtocolError> {
        if sub_payloads.is_empty() {
            return Err(FrameError::ZeroBodyLength.into());
        }
        let mut concat = Vec::with_capacity(sub_payloads.iter().map(|s| 4 + s.len()).sum());
        for sub in sub_payloads {
            if sub.is_empty() {
                return Err(FrameError::ZeroBodyLength.into());
            }
            let sub_len = u32::try_from(sub.len())
                .map_err(|_| FrameError::PayloadOverflow { len: sub.len() })?;
            concat.extend_from_slice(&sub_len.to_be_bytes());
            concat.extend_from_slice(sub);
        }
        self.encode_frame(&concat, S2cFlags::new(zipped, true))
    }
}

pub fn split_length_prefixed_subpackets(body: &[u8]) -> Result<Vec<&[u8]>, ProtocolError> {
    if body.is_empty() {
        return Err(FrameError::ZeroBodyLength.into());
    }
    let (mut out, mut pos) = (Vec::new(), 0usize);
    while pos < body.len() {
        let rem = body.len() - pos;
        if rem < 4 {
            return Err(FrameError::InvalidMultiSubPacket {
                offset: pos,
                declared_len: 4,
                remaining: rem,
            }
            .into());
        }
        let sub_len =
            u32::from_be_bytes([body[pos], body[pos + 1], body[pos + 2], body[pos + 3]]) as usize;
        pos += 4;
        if sub_len == 0 {
            return Err(FrameError::ZeroBodyLength.into());
        }
        let rem_after = body.len() - pos;
        if sub_len > rem_after {
            return Err(FrameError::InvalidMultiSubPacket {
                offset: pos - 4,
                declared_len: sub_len,
                remaining: rem_after,
            }
            .into());
        }
        out.push(&body[pos..pos + sub_len]);
        pos += sub_len;
    }
    Ok(out)
}

#[derive(Debug, Clone)]
pub struct ServerRxDecoder {
    rx: RxBuf,
    max_body_len: u32,
    max_decompressed_len: usize,
}

impl Default for ServerRxDecoder {
    fn default() -> Self {
        Self::new()
    }
}

impl ServerRxDecoder {
    pub fn new() -> Self {
        Self {
            rx: RxBuf::default(),
            max_body_len: DEFAULT_MAX_FRAME_BODY_LEN,
            max_decompressed_len: DEFAULT_MAX_DECOMPRESSED_SIZE,
        }
    }
    pub fn with_limits(mut self, max_body_len: u32, max_decompressed_len: usize) -> Self {
        self.max_body_len = max_body_len;
        self.max_decompressed_len = max_decompressed_len;
        self
    }
    pub fn feed(&mut self, chunk: &[u8]) {
        self.rx.feed(chunk);
    }
    pub fn buffered_len(&self) -> usize {
        self.rx.len()
    }

    pub fn next_frame(&mut self) -> Result<Option<S2cFrame>, ProtocolError> {
        let avail = self.rx.avail();
        if avail.len() < S2C_HEADER_SIZE {
            return Ok(None);
        }
        let body_len = check_body_len(avail, self.max_body_len)?;
        let total = S2C_HEADER_SIZE + (body_len as usize);
        if avail.len() < total {
            return Ok(None);
        }
        let flags = S2cFlags::from_bytes(avail[4..8].try_into().unwrap());
        let raw_body = &avail[S2C_HEADER_SIZE..total];
        let payload = if flags.is_zipped() {
            zlib_decompress_with_limit(raw_body, self.max_decompressed_len)?
        } else {
            raw_body.to_vec()
        };
        self.rx.consume(total);
        Ok(Some(S2cFrame {
            wire_body_len: body_len,
            flags,
            payload,
        }))
    }

    pub fn decode_all(&mut self) -> Result<Vec<S2cFrame>, ProtocolError> {
        let mut frames = Vec::new();
        while let Some(f) = self.next_frame()? {
            frames.push(f);
        }
        Ok(frames)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn rx_buf_shrinks_oversized_capacity_when_drained() {
        let mut rx = RxBuf::default();
        let big = vec![0xABu8; 512 * 1024];
        rx.feed(&big);
        assert!(rx.buf.capacity() > RX_BUF_SHRINK_THRESHOLD);
        rx.consume(big.len());
        assert_eq!(rx.len(), 0);
        assert!(rx.buf.capacity() <= RX_BUF_SHRINK_THRESHOLD);
        assert!(rx.buf.capacity() >= RX_BUF_SHRINK_TARGET);
    }
}
