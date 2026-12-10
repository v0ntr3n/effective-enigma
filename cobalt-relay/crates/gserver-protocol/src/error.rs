use std::fmt;

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ProtocolError {
    Amf3(Amf3Error),
    Zlib(ZlibError),
    Frame(FrameError),
    Envelope(EnvelopeError),
    BtDecrypt(BtDecryptError),
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Amf3Error {
    UnexpectedEof {
        offset: usize,
        needed: usize,
        remaining: usize,
    },
    InvalidMarker {
        marker: u8,
        offset: usize,
    },
    InvalidStringRef {
        index: usize,
        table_len: usize,
        offset: usize,
    },
    InvalidObjectRef {
        index: usize,
        table_len: usize,
        offset: usize,
    },
    InvalidTraitRef {
        index: usize,
        table_len: usize,
        offset: usize,
    },
    CyclicObjectRef {
        index: usize,
        offset: usize,
    },
    RecursionLimitExceeded {
        max_depth: usize,
        offset: usize,
    },
    AllocationLimitExceeded {
        kind: &'static str,
        requested: usize,
        limit: usize,
        offset: usize,
    },
    LengthOverflow {
        kind: &'static str,
        len: usize,
    },
    InvalidUtf8 {
        offset: usize,
    },
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ZlibError {
    UnexpectedEof,
    InvalidZlibHeader {
        cmf: u8,
        flg: u8,
    },
    PresetDictionaryUnsupported,
    InvalidBlockType,
    StoredLengthMismatch {
        len: u16,
        nlen: u16,
    },
    InvalidDynamicHeader {
        hlit: usize,
        hdist: usize,
        hclen: usize,
    },
    InvalidHuffmanTable(&'static str),
    InvalidHuffmanCode,
    InvalidCodeLengthRepeat,
    InvalidBackReference {
        distance: usize,
        output_len: usize,
    },
    OutputLimitExceeded {
        max_output_size: usize,
    },
    Adler32Mismatch {
        expected: u32,
        actual: u32,
    },
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum FrameError {
    ZeroBodyLength,
    BodyTooLarge {
        body_len: u32,
        max_body_len: u32,
    },
    PayloadOverflow {
        len: usize,
    },
    InvalidLcFlags([u8; 4]),
    Md5Mismatch {
        expected: [u8; 16],
        actual: [u8; 16],
    },
    UnrecognizedC2sHeader([u8; 8]),
    InvalidMultiSubPacket {
        offset: usize,
        declared_len: usize,
        remaining: usize,
    },
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum EnvelopeError {
    ExpectedMap,
    MissingField(&'static str),
    InvalidFieldType {
        field: &'static str,
        expected: &'static str,
    },
    EmptyMultiBatch,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum BtDecryptError {
    TruncatedHeader {
        len: usize,
    },
    PayloadLengthMismatch {
        header_payload_size: u32,
        actual_payload_size: usize,
    },
    UnsupportedAlgoIndex(u8),
    InvalidKeyIndex(u8),
}

impl fmt::Display for Amf3Error {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::UnexpectedEof { offset, needed, remaining } => write!(f, "AMF3 unexpected EOF at offset {offset}: needed {needed} bytes, {remaining} remaining"),
            Self::InvalidMarker { marker, offset } => write!(f, "AMF3 unsupported type marker 0x{marker:02X} at offset {offset}"),
            Self::InvalidStringRef { index, table_len, offset } => write!(f, "AMF3 invalid string ref {index} (table len {table_len}) at offset {offset}"),
            Self::InvalidObjectRef { index, table_len, offset } => write!(f, "AMF3 invalid object ref {index} (table len {table_len}) at offset {offset}"),
            Self::InvalidTraitRef { index, table_len, offset } => write!(f, "AMF3 invalid trait ref {index} (table len {table_len}) at offset {offset}"),
            Self::CyclicObjectRef { index, offset } => write!(f, "AMF3 cyclic self-reference to in-progress object ref {index} at offset {offset}"),
            Self::RecursionLimitExceeded { max_depth, offset } => write!(f, "AMF3 nesting depth exceeded limit ({max_depth}) at offset {offset}"),
            Self::AllocationLimitExceeded { kind, requested, limit, offset } => write!(f, "AMF3 {kind} size {requested} exceeds limit {limit} at offset {offset}"),
            Self::LengthOverflow { kind, len } => write!(f, "AMF3 {kind} length {len} exceeds 28-bit U29 maximum"),
            Self::InvalidUtf8 { offset } => write!(f, "AMF3 string is not valid UTF-8 at offset {offset}"),
        }
    }
}

impl fmt::Display for ZlibError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::UnexpectedEof => write!(f, "zlib unexpected end of stream"),
            Self::InvalidZlibHeader { cmf, flg } => write!(f, "invalid RFC 1950 zlib header: CMF=0x{cmf:02X}, FLG=0x{flg:02X}"),
            Self::PresetDictionaryUnsupported => write!(f, "RFC 1950 FDICT preset dictionary is not supported"),
            Self::InvalidBlockType => write!(f, "invalid RFC 1951 deflate block type 0b11"),
            Self::StoredLengthMismatch { len, nlen } => write!(f, "deflate stored block LEN/NLEN mismatch: LEN=0x{len:04X}, NLEN=0x{nlen:04X}"),
            Self::InvalidDynamicHeader { hlit, hdist, hclen } => write!(f, "invalid deflate dynamic Huffman counts: HLIT={hlit}, HDIST={hdist}, HCLEN={hclen}"),
            Self::InvalidHuffmanTable(ctx) => write!(f, "invalid Huffman table ({ctx})"),
            Self::InvalidHuffmanCode => write!(f, "invalid or unmapped Huffman code in bitstream"),
            Self::InvalidCodeLengthRepeat => write!(f, "invalid repeat sequence in dynamic Huffman code-length table"),
            Self::InvalidBackReference { distance, output_len } => write!(f, "LZ77 distance {distance} exceeds current output length {output_len}"),
            Self::OutputLimitExceeded { max_output_size } => write!(f, "decompressed output exceeded maximum limit of {max_output_size} bytes"),
            Self::Adler32Mismatch { expected, actual } => write!(f, "zlib Adler-32 checksum mismatch: expected 0x{expected:08X}, computed 0x{actual:08X}"),
        }
    }
}

impl fmt::Display for FrameError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::ZeroBodyLength => write!(f, "TCP frame declared invalid bodyLen == 0"),
            Self::BodyTooLarge { body_len, max_body_len } => write!(f, "TCP frame bodyLen {body_len} exceeds limit {max_body_len}"),
            Self::PayloadOverflow { len } => write!(f, "TCP frame payload length {len} exceeds maximum allowed frame size"),
            Self::InvalidLcFlags(flags) => write!(f, "invalid LCPacket flags {:?} (expected [0|1, 1, 1, 1])", flags),
            Self::Md5Mismatch { .. } => write!(f, "BabelTime LCPacket 16-byte MD5 integrity mismatch"),
            Self::UnrecognizedC2sHeader(hdr) => write!(f, "unrecognized C2S frame header prefix {:02X?}", hdr),
            Self::InvalidMultiSubPacket { offset, declared_len, remaining } => write!(f, "invalid multi sub-packet at offset {offset}: len {declared_len} > remaining {remaining}"),
        }
    }
}

impl fmt::Display for EnvelopeError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::ExpectedMap => write!(f, "expected AMF3 Object or associative Array envelope"),
            Self::MissingField(field) => write!(f, "missing required envelope field '{field}'"),
            Self::InvalidFieldType { field, expected } => {
                write!(f, "envelope field '{field}' expected {expected}")
            }
            Self::EmptyMultiBatch => write!(f, "multi S2C envelope must contain at least 1 item"),
        }
    }
}

impl fmt::Display for BtDecryptError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::TruncatedHeader { len } => write!(f, "truncated 0xFEFEFEFE bt_decrypt header ({len} < 32 bytes)"),
            Self::PayloadLengthMismatch { header_payload_size, actual_payload_size } => write!(f, "bt_decrypt payload mismatch: header={header_payload_size}, actual={actual_payload_size}"),
            Self::UnsupportedAlgoIndex(algo) => write!(f, "unsupported bt_decrypt algoIndex {algo} (expected 0 or 1)"),
            Self::InvalidKeyIndex(idx) => write!(f, "bt_decrypt keyIndex {idx} out of range (expected 0..=15)"),
        }
    }
}

macro_rules! impl_sub_errors {
    ($($variant:ident($ty:ty)),+ $(,)?) => {
        $(
            impl std::error::Error for $ty {}
            impl From<$ty> for ProtocolError {
                fn from(v: $ty) -> Self { Self::$variant(v) }
            }
        )+
        impl fmt::Display for ProtocolError {
            fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
                match self { $(Self::$variant(e) => write!(f, "{e}"),)+ }
            }
        }
        impl std::error::Error for ProtocolError {
            fn source(&self) -> Option<&(dyn std::error::Error + 'static)> {
                match self { $(Self::$variant(e) => Some(e),)+ }
            }
        }
    };
}

impl_sub_errors!(
    Amf3(Amf3Error),
    Zlib(ZlibError),
    Frame(FrameError),
    Envelope(EnvelopeError),
    BtDecrypt(BtDecryptError),
);
