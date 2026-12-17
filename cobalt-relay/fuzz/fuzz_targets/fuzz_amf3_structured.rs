#![no_main]

use arbitrary::{Arbitrary, Unstructured};
use gserver_protocol::amf3::{
    decode_from, encode, Amf3Object, DecodeConfig, Value, AMF3_INT_MAX, AMF3_INT_MIN,
    MARKER_DOUBLE, MARKER_INTEGER,
};
use gserver_protocol::frame::{
    encode_c2s_lcpacket, encode_c2s_raw_frame, C2sFrameMode, ClientRxDecoder, S2cFlags,
    ServerRxDecoder, ServerTxEncoder,
};
use gserver_rpc_catalog::ALL_NET_CONSTS;
use libfuzzer_sys::fuzz_target;

const MAX_FUZZ_DEPTH: usize = 5;
const MAX_FUZZ_ITEMS: usize = 8;

/// Boundary-biased integer generator targeting AMF3 U29 encoding thresholds:
///   - 1-byte U29: 0..=0x7F
///   - 2-byte U29: 0x80..=0x3FFF
///   - 3-byte U29: 0x4000..=0x1F_FFFF
///   - 4-byte U29: 0x20_0000..=0x0FFF_FFFF (268_435_455) and negative [-268_435_456..-1]
///   - Promotion boundary: ±268_435_455 vs ±268_435_456 (`0x04` integer vs `0x05` double)
#[derive(Debug)]
enum BoundaryInt {
    Zero,
    One,
    NegOne,
    U29Byte1Max,
    U29Byte2Min,
    U29Byte2Max,
    U29Byte3Min,
    U29Byte3Max,
    U29Byte4Min,
    Amf3IntMax,
    Amf3IntMin,
    OverAmf3IntMax,
    UnderAmf3IntMin,
    I32Max,
    I32Min,
    Arbitrary(i32),
}

impl<'a> Arbitrary<'a> for BoundaryInt {
    fn arbitrary(u: &mut Unstructured<'a>) -> arbitrary::Result<Self> {
        let tag: u8 = u.int_in_range(0..=15)?;
        Ok(match tag {
            0 => Self::Zero,
            1 => Self::One,
            2 => Self::NegOne,
            3 => Self::U29Byte1Max,
            4 => Self::U29Byte2Min,
            5 => Self::U29Byte2Max,
            6 => Self::U29Byte3Min,
            7 => Self::U29Byte3Max,
            8 => Self::U29Byte4Min,
            9 => Self::Amf3IntMax,
            10 => Self::Amf3IntMin,
            11 => Self::OverAmf3IntMax,
            12 => Self::UnderAmf3IntMin,
            13 => Self::I32Max,
            14 => Self::I32Min,
            _ => Self::Arbitrary(u.arbitrary()?),
        })
    }
}

impl BoundaryInt {
    fn to_i32(&self) -> i32 {
        match *self {
            Self::Zero => 0,
            Self::One => 1,
            Self::NegOne => -1,
            Self::U29Byte1Max => 0x7F,
            Self::U29Byte2Min => 0x80,
            Self::U29Byte2Max => 0x3FFF,
            Self::U29Byte3Min => 0x4000,
            Self::U29Byte3Max => 0x1F_FFFF,
            Self::U29Byte4Min => 0x20_0000,
            Self::Amf3IntMax => AMF3_INT_MAX,
            Self::Amf3IntMin => AMF3_INT_MIN,
            Self::OverAmf3IntMax => AMF3_INT_MAX + 1,
            Self::UnderAmf3IntMin => AMF3_INT_MIN - 1,
            Self::I32Max => i32::MAX,
            Self::I32Min => i32::MIN,
            Self::Arbitrary(v) => v,
        }
    }
}

/// Generates a non-empty key string, frequently reusing real RPC/protocol field
/// names to stress AMF3 string-reference deduplication across nested structures.
fn arbitrary_non_empty_key(u: &mut Unstructured<'_>) -> arbitrary::Result<String> {
    const COMMON_KEYS: &[&str] = &[
        "err",
        "ret",
        "callback",
        "callbackName",
        "token",
        "time",
        "method",
        "args",
        "uid",
        "pid",
        "gold_num",
        "silver_num",
        "bag",
        "va_hero",
        "wash_attr",
        "halo_attr",
    ];
    let choice: u8 = u.int_in_range(0..=3)?;
    match choice {
        0 => {
            let idx = u.int_in_range(0..=(COMMON_KEYS.len() - 1))?;
            Ok(COMMON_KEYS[idx].to_owned())
        }
        1 if !ALL_NET_CONSTS.is_empty() => {
            let idx = u.int_in_range(0..=(ALL_NET_CONSTS.len() - 1))?;
            Ok(ALL_NET_CONSTS[idx].method.to_owned())
        }
        _ => {
            let len: usize = u.int_in_range(1..=16)?;
            let mut s = String::with_capacity(len);
            for _ in 0..len {
                let ch = u.int_in_range(b'a'..=b'z')? as char;
                s.push(ch);
            }
            Ok(s)
        }
    }
}

fn arbitrary_value(u: &mut Unstructured<'_>, depth: usize) -> arbitrary::Result<Value> {
    let max_tag = if depth >= MAX_FUZZ_DEPTH { 9 } else { 13 };
    let tag: u8 = u.int_in_range(0..=max_tag)?;
    match tag {
        0 => Ok(Value::Undefined),
        1 => Ok(Value::Null),
        2 => Ok(Value::Bool(u.arbitrary()?)),
        3 => {
            let iv = BoundaryInt::arbitrary(u)?.to_i32();
            Ok(Value::Int(iv))
        }
        4 => {
            let d: f64 = u.arbitrary()?;
            Ok(Value::Double(d))
        }
        5 => {
            if u.arbitrary()? {
                Ok(Value::String(arbitrary_non_empty_key(u)?))
            } else {
                let s: String = u.arbitrary()?;
                Ok(Value::String(s))
            }
        }
        6 => {
            // Non-UTF-8 byte string exercises Value::ByteString roundtrip
            let len: usize = u.int_in_range(1..=24)?;
            let mut raw = vec![0xFFu8; len];
            for b in raw.iter_mut().skip(1) {
                *b = u.arbitrary()?;
            }
            Ok(Value::ByteString(raw))
        }
        7 => {
            let len: usize = u.int_in_range(0..=32)?;
            let bytes = u.bytes(len)?.to_vec();
            Ok(Value::ByteArray(bytes))
        }
        8 => {
            let ms: f64 = u.arbitrary()?;
            Ok(Value::Date(ms))
        }
        9 => {
            let len: usize = u.int_in_range(0..=24)?;
            let bytes = u.bytes(len)?.to_vec();
            if u.arbitrary()? {
                Ok(Value::Xml(bytes))
            } else {
                Ok(Value::XmlDoc(bytes))
            }
        }
        10 => {
            // Hybrid dense + associative AMF3 Array (0x09)
            let dense_len: usize = u.int_in_range(0..=MAX_FUZZ_ITEMS)?;
            let assoc_len: usize = u.int_in_range(0..=MAX_FUZZ_ITEMS)?;
            let mut dense = Vec::with_capacity(dense_len);
            for _ in 0..dense_len {
                dense.push(arbitrary_value(u, depth + 1)?);
            }
            let mut assoc = Vec::with_capacity(assoc_len);
            for _ in 0..assoc_len {
                let k = arbitrary_non_empty_key(u)?;
                let v = arbitrary_value(u, depth + 1)?;
                assoc.push((k, v));
            }
            Ok(Value::Array { dense, assoc })
        }
        11 => {
            // Sealed + dynamic AMF3 Object with named class trait (0x0A)
            let class_name = if u.arbitrary()? {
                arbitrary_non_empty_key(u)?
            } else {
                String::new()
            };
            let dynamic: bool = u.arbitrary()?;
            let sealed_len: usize = u.int_in_range(0..=4)?;
            let mut sealed_members = Vec::with_capacity(sealed_len);
            for _ in 0..sealed_len {
                let k = arbitrary_non_empty_key(u)?;
                let v = arbitrary_value(u, depth + 1)?;
                sealed_members.push((k, v));
            }
            let mut dynamic_members = Vec::new();
            if dynamic {
                let dyn_len: usize = u.int_in_range(0..=4)?;
                for _ in 0..dyn_len {
                    let k = arbitrary_non_empty_key(u)?;
                    let v = arbitrary_value(u, depth + 1)?;
                    dynamic_members.push((k, v));
                }
            }
            Ok(Value::Object(Amf3Object {
                class_name,
                dynamic,
                sealed_members,
                dynamic_members,
                externalized: None,
            }))
        }
        12 => {
            // Repeated trait-reference stress: two objects sharing identical TraitInfo
            let class_name = arbitrary_non_empty_key(u)?;
            let k1 = arbitrary_non_empty_key(u)?;
            let k2 = arbitrary_non_empty_key(u)?;
            let v1a = arbitrary_value(u, depth + 1)?;
            let v2a = arbitrary_value(u, depth + 1)?;
            let v1b = arbitrary_value(u, depth + 1)?;
            let v2b = arbitrary_value(u, depth + 1)?;
            let o1 = Value::Object(Amf3Object {
                class_name: class_name.clone(),
                dynamic: false,
                sealed_members: vec![(k1.clone(), v1a), (k2.clone(), v2a)],
                dynamic_members: Vec::new(),
                externalized: None,
            });
            let o2 = Value::Object(Amf3Object {
                class_name,
                dynamic: false,
                sealed_members: vec![(k1, v1b), (k2, v2b)],
                dynamic_members: Vec::new(),
                externalized: None,
            });
            Ok(Value::dense_array(vec![o1, o2]))
        }
        _ => {
            // Anonymous dynamic object (fast-path 0x0A 0x0B 0x01)
            let dyn_len: usize = u.int_in_range(0..=MAX_FUZZ_ITEMS)?;
            let mut dynamic_members = Vec::with_capacity(dyn_len);
            for _ in 0..dyn_len {
                let k = arbitrary_non_empty_key(u)?;
                let v = arbitrary_value(u, depth + 1)?;
                dynamic_members.push((k, v));
            }
            Ok(Value::Object(Amf3Object {
                class_name: String::new(),
                dynamic: true,
                sealed_members: Vec::new(),
                dynamic_members,
                externalized: None,
            }))
        }
    }
}

/// Normalizes expected roundtrip semantics:
///   - `Value::Int(iv)` outside `AMF3_INT_MIN..=AMF3_INT_MAX` promotes to `Value::Double(f64::from(iv))`
///   - `NaN` equals `NaN`
///   - `Value::ByteString(b)` with valid UTF-8 decodes as `Value::String`
fn values_roundtrip_equiv(original: &Value, decoded: &Value) -> bool {
    match (original, decoded) {
        (Value::Undefined, Value::Undefined) | (Value::Null, Value::Null) => true,
        (Value::Bool(a), Value::Bool(b)) => a == b,
        (Value::Int(a), Value::Int(b)) => {
            (AMF3_INT_MIN..=AMF3_INT_MAX).contains(a) && a == b
        }
        (Value::Int(a), Value::Double(b)) => {
            !(AMF3_INT_MIN..=AMF3_INT_MAX).contains(a) && f64::from(*a).to_bits() == b.to_bits()
        }
        (Value::Double(a), Value::Double(b)) | (Value::Date(a), Value::Date(b)) => {
            (a.is_nan() && b.is_nan()) || a.to_bits() == b.to_bits()
        }
        (Value::String(a), Value::String(b)) => a == b,
        (Value::ByteString(a), Value::ByteString(b)) => a == b,
        (Value::ByteString(a), Value::String(b)) => a.as_slice() == b.as_bytes(),
        (Value::XmlDoc(a), Value::XmlDoc(b))
        | (Value::Xml(a), Value::Xml(b))
        | (Value::ByteArray(a), Value::ByteArray(b)) => a == b,
        (
            Value::Array {
                dense: da,
                assoc: aa,
            },
            Value::Array {
                dense: db,
                assoc: ab,
            },
        ) => {
            da.len() == db.len()
                && aa.len() == ab.len()
                && da
                    .iter()
                    .zip(db.iter())
                    .all(|(x, y)| values_roundtrip_equiv(x, y))
                && aa
                    .iter()
                    .zip(ab.iter())
                    .all(|((ka, va), (kb, vb))| ka == kb && values_roundtrip_equiv(va, vb))
        }
        (Value::Object(a), Value::Object(b)) => {
            a.class_name == b.class_name
                && a.dynamic == b.dynamic
                && a.sealed_members.len() == b.sealed_members.len()
                && a.dynamic_members.len() == b.dynamic_members.len()
                && a.sealed_members
                    .iter()
                    .zip(b.sealed_members.iter())
                    .all(|((ka, va), (kb, vb))| ka == kb && values_roundtrip_equiv(va, vb))
                && a.dynamic_members
                    .iter()
                    .zip(b.dynamic_members.iter())
                    .all(|((ka, va), (kb, vb))| ka == kb && values_roundtrip_equiv(va, vb))
                && match (&a.externalized, &b.externalized) {
                    (None, None) => true,
                    (Some(ea), Some(eb)) => values_roundtrip_equiv(ea, eb),
                    _ => false,
                }
        }
        _ => false,
    }
}

fuzz_target!(|data: &[u8]| {
    let mut u = Unstructured::new(data);
    let Ok(val) = arbitrary_value(&mut u, 0) else {
        return;
    };

    let encoded = encode(&val).expect("structured AMF3 value must encode without error");

    // Verify 0x04 (Integer) vs 0x05 (Double) marker at top-level U29 boundary
    if let Value::Int(iv) = val {
        let expected_marker = if (AMF3_INT_MIN..=AMF3_INT_MAX).contains(&iv) {
            MARKER_INTEGER
        } else {
            MARKER_DOUBLE
        };
        assert_eq!(
            encoded[0], expected_marker,
            "marker mismatch for Value::Int({iv}): got 0x{:02X}",
            encoded[0]
        );
    }

    let (decoded, consumed) = decode_from(&encoded, 0, DecodeConfig::default())
        .expect("encoded structured AMF3 value must decode cleanly");
    assert_eq!(
        consumed,
        encoded.len(),
        "AMF3 decoder must consume exact encoded length"
    );
    assert!(
        values_roundtrip_equiv(&val, &decoded),
        "AMF3 roundtrip semantic mismatch:\noriginal={val:?}\ndecoded={decoded:?}"
    );

    // Exercise C2S LCPacket24 + Raw4Byte and S2C framing roundtrip on the encoded AMF3 bytes
    let compress: bool = u.arbitrary().unwrap_or(false);
    if let Ok(c2s_lc) = encode_c2s_lcpacket(&encoded, compress) {
        let mut rx = ClientRxDecoder::new(C2sFrameMode::Auto);
        rx.feed(&c2s_lc);
        let frames = rx.decode_all().expect("valid C2S LCPacket24 must decode");
        assert_eq!(frames.len(), 1);
        assert_eq!(frames[0].amf3_payload, encoded);
    }
    if let Ok(c2s_raw) = encode_c2s_raw_frame(&encoded) {
        let mut rx = ClientRxDecoder::new(C2sFrameMode::Raw4Byte);
        rx.feed(&c2s_raw);
        let frames = rx.decode_all().expect("valid C2S Raw4Byte must decode");
        assert_eq!(frames.len(), 1);
        assert_eq!(frames[0].amf3_payload, encoded);
    }
    let tx = ServerTxEncoder::new();
    let flags = S2cFlags::new(compress, false);
    if let Ok(s2c) = tx.encode_frame(&encoded, flags) {
        let mut rx = ServerRxDecoder::new();
        rx.feed(&s2c);
        let frames = rx.decode_all().expect("valid S2C frame must decode");
        assert_eq!(frames.len(), 1);
        assert_eq!(frames[0].payload, encoded);
    }
});
