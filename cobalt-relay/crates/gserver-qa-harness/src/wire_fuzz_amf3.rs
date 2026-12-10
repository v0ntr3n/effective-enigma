use std::fmt;

use gserver_protocol::amf3::{
    Amf3Decoder as ProtoDecoder, Amf3Encoder as ProtoEncoder, Amf3Object, DecodeConfig,
    Value as ProtoValue, AMF3_MAX_INLINE_LEN,
};
pub use gserver_protocol::amf3::{
    AMF3_INT_MAX, AMF3_INT_MIN, MARKER_ARRAY, MARKER_BYTE_ARRAY, MARKER_DATE, MARKER_DOUBLE,
    MARKER_FALSE, MARKER_INTEGER, MARKER_NULL, MARKER_OBJECT, MARKER_STRING, MARKER_TRUE,
    MARKER_UNDEFINED, MARKER_XML, MARKER_XML_DOC,
};
use gserver_protocol::error::Amf3Error as ProtoAmf3Error;

pub const MAX_SAFE_F64_INT: u64 = 9_007_199_254_740_992;
pub const MAX_RECURSION_DEPTH: usize = 64;

#[derive(Debug, Clone, PartialEq)]
pub enum Amf3Value {
    Undefined,
    Null,
    Bool(bool),
    Integer(i32),
    Double(f64),
    String(Vec<u8>),
    XmlDoc(Vec<u8>),
    Date(f64),
    Array {
        assoc: Vec<(Vec<u8>, Amf3Value)>,
        dense: Vec<Amf3Value>,
    },
    Object {
        class_name: Vec<u8>,
        dynamic: bool,
        sealed: Vec<(Vec<u8>, Amf3Value)>,
        dynamic_members: Vec<(Vec<u8>, Amf3Value)>,
        externalizable: Option<Box<Amf3Value>>,
    },
    Xml(Vec<u8>),
    ByteArray(Vec<u8>),
}

impl Amf3Value {
    pub fn from_i64_auto(v: i64) -> Self {
        if (i64::from(AMF3_INT_MIN)..=i64::from(AMF3_INT_MAX)).contains(&v) {
            Self::Integer(v as i32)
        } else {
            Self::Double(v as f64)
        }
    }

    pub fn from_lua_number(d: f64) -> Self {
        match ProtoValue::from_lua_number(d) {
            ProtoValue::Int(iv) => Self::Integer(iv),
            ProtoValue::Double(fv) => Self::Double(fv),
            _ => Self::Double(d),
        }
    }

    pub fn from_i64_precision_safe(v: i64) -> Self {
        if v.unsigned_abs() > MAX_SAFE_F64_INT {
            Self::from_str(&v.to_string())
        } else {
            Self::from_i64_auto(v)
        }
    }

    pub fn from_str(s: &str) -> Self {
        Self::String(s.as_bytes().to_vec())
    }
    pub fn empty_lua_table() -> Self {
        Self::Array {
            assoc: Vec::new(),
            dense: Vec::new(),
        }
    }
    pub fn dense_array(dense: Vec<Amf3Value>) -> Self {
        Self::Array {
            assoc: Vec::new(),
            dense,
        }
    }

    pub fn anonymous_object(entries: Vec<(&str, Amf3Value)>) -> Self {
        Self::Object {
            class_name: Vec::new(),
            dynamic: true,
            sealed: Vec::new(),
            dynamic_members: entries
                .into_iter()
                .map(|(k, v)| (k.as_bytes().to_vec(), v))
                .collect(),
            externalizable: None,
        }
    }

    pub fn as_str(&self) -> Option<&str> {
        self.as_lua_bytes()
            .and_then(|b| std::str::from_utf8(b).ok())
    }

    pub fn as_lua_bytes(&self) -> Option<&[u8]> {
        match self {
            Self::String(b) | Self::ByteArray(b) | Self::XmlDoc(b) | Self::Xml(b) => Some(b),
            _ => None,
        }
    }

    pub fn as_f64(&self) -> Option<f64> {
        match self {
            Self::Integer(i) => Some(f64::from(*i)),
            Self::Double(d) | Self::Date(d) => Some(*d),
            _ => None,
        }
    }

    pub fn as_i64(&self) -> Option<i64> {
        match self {
            Self::Integer(i) => Some(i64::from(*i)),
            Self::Double(d) if d.is_finite() && d.fract() == 0.0 => Some(*d as i64),
            _ => None,
        }
    }

    pub fn get_field(&self, key: &str) -> Option<&Amf3Value> {
        let target = key.as_bytes();
        match self {
            Self::Object {
                sealed,
                dynamic_members,
                ..
            } => dynamic_members
                .iter()
                .rev()
                .chain(sealed.iter().rev())
                .find(|(k, _)| k.as_slice() == target)
                .map(|(_, v)| v),
            Self::Array { assoc, .. } => assoc
                .iter()
                .rev()
                .find(|(k, _)| k.as_slice() == target)
                .map(|(_, v)| v),
            _ => None,
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Amf3Error {
    UnexpectedEof { offset: usize },
    UnsupportedMarker { marker: u8, offset: usize },
    MaxDepthExceeded { depth: usize },
    InvalidStringRef { index: u32, table_len: usize },
    InvalidObjectRef { index: u32, table_len: usize },
    InvalidTraitRef { index: u32, table_len: usize },
    StringTooLong { len: usize },
    EmptyObjectKey,
}

impl fmt::Display for Amf3Error {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::UnexpectedEof { offset } => {
                write!(f, "amf3.decode: unexpected end of input at offset {offset}")
            }
            Self::UnsupportedMarker { marker, offset } => write!(
                f,
                "amf3.decode: unsupported AMF3 type marker 0x{marker:02X} at offset {offset}"
            ),
            Self::MaxDepthExceeded { depth } => {
                write!(f, "amf3: maximum nesting depth exceeded ({depth})")
            }
            Self::InvalidStringRef { index, table_len } => write!(
                f,
                "amf3.decode: invalid string reference index {index} (len={table_len})"
            ),
            Self::InvalidObjectRef { index, table_len } => write!(
                f,
                "amf3.decode: invalid object reference index {index} (len={table_len})"
            ),
            Self::InvalidTraitRef { index, table_len } => write!(
                f,
                "amf3.decode: invalid trait reference index {index} (len={table_len})"
            ),
            Self::StringTooLong { len } => write!(
                f,
                "amf3.encode: string/array length {len} exceeds U29 limit"
            ),
            Self::EmptyObjectKey => {
                write!(f, "amf3.encode: dynamic/associative key cannot be empty")
            }
        }
    }
}

pub(crate) fn map_proto_amf3_error(err: ProtoAmf3Error) -> Amf3Error {
    match err {
        ProtoAmf3Error::UnexpectedEof { offset, .. } => Amf3Error::UnexpectedEof { offset },
        ProtoAmf3Error::InvalidMarker { marker, offset } => {
            Amf3Error::UnsupportedMarker { marker, offset }
        }
        ProtoAmf3Error::RecursionLimitExceeded { max_depth, .. } => Amf3Error::MaxDepthExceeded {
            depth: max_depth + 1,
        },
        ProtoAmf3Error::InvalidStringRef {
            index, table_len, ..
        } => Amf3Error::InvalidStringRef {
            index: index as u32,
            table_len,
        },
        ProtoAmf3Error::InvalidObjectRef {
            index, table_len, ..
        } => Amf3Error::InvalidObjectRef {
            index: index as u32,
            table_len,
        },
        ProtoAmf3Error::CyclicObjectRef { index, .. } => Amf3Error::InvalidObjectRef {
            index: index as u32,
            table_len: 0,
        },
        ProtoAmf3Error::InvalidTraitRef {
            index, table_len, ..
        } => Amf3Error::InvalidTraitRef {
            index: index as u32,
            table_len,
        },
        ProtoAmf3Error::AllocationLimitExceeded { requested, .. }
        | ProtoAmf3Error::LengthOverflow { len: requested, .. } => {
            Amf3Error::StringTooLong { len: requested }
        }
        ProtoAmf3Error::InvalidUtf8 { offset } => Amf3Error::UnexpectedEof { offset },
    }
}

fn bytes_to_key(bytes: &[u8], reject_empty: bool) -> Result<String, Amf3Error> {
    if reject_empty && bytes.is_empty() {
        return Err(Amf3Error::EmptyObjectKey);
    }
    Ok(String::from_utf8_lossy(bytes).into_owned())
}

fn to_proto_value(val: &Amf3Value, depth: usize) -> Result<ProtoValue, Amf3Error> {
    if depth > MAX_RECURSION_DEPTH {
        return Err(Amf3Error::MaxDepthExceeded { depth });
    }
    Ok(match val {
        Amf3Value::Undefined => ProtoValue::Undefined,
        Amf3Value::Null => ProtoValue::Null,
        Amf3Value::Bool(b) => ProtoValue::Bool(*b),
        Amf3Value::Integer(iv) => ProtoValue::Int(*iv),
        Amf3Value::Double(d) => ProtoValue::Double(*d),
        Amf3Value::String(b) => ProtoValue::ByteString(b.clone()),
        Amf3Value::XmlDoc(b) => ProtoValue::XmlDoc(b.clone()),
        Amf3Value::Date(ms) => ProtoValue::Date(*ms),
        Amf3Value::Xml(b) => ProtoValue::Xml(b.clone()),
        Amf3Value::ByteArray(b) => ProtoValue::ByteArray(b.clone()),
        Amf3Value::Array { assoc, dense } => {
            let mut proto_assoc = Vec::with_capacity(assoc.len());
            for (k, v) in assoc {
                proto_assoc.push((bytes_to_key(k, true)?, to_proto_value(v, depth + 1)?));
            }
            let mut proto_dense = Vec::with_capacity(dense.len());
            for item in dense {
                proto_dense.push(to_proto_value(item, depth + 1)?);
            }
            ProtoValue::Array {
                dense: proto_dense,
                assoc: proto_assoc,
            }
        }
        Amf3Value::Object {
            class_name,
            dynamic,
            sealed,
            dynamic_members,
            externalizable,
        } => {
            let mut proto_sealed = Vec::with_capacity(sealed.len());
            for (k, v) in sealed {
                proto_sealed.push((bytes_to_key(k, false)?, to_proto_value(v, depth + 1)?));
            }
            let mut proto_dynamic = Vec::with_capacity(dynamic_members.len());
            for (k, v) in dynamic_members {
                proto_dynamic.push((bytes_to_key(k, true)?, to_proto_value(v, depth + 1)?));
            }
            let externalized = match externalizable {
                Some(ext) => Some(Box::new(to_proto_value(ext, depth + 1)?)),
                None => None,
            };
            ProtoValue::Object(Amf3Object {
                class_name: bytes_to_key(class_name, false)?,
                dynamic: *dynamic,
                sealed_members: proto_sealed,
                dynamic_members: proto_dynamic,
                externalized,
            })
        }
    })
}

fn from_proto_value(val: ProtoValue) -> Amf3Value {
    match val {
        ProtoValue::Undefined => Amf3Value::Undefined,
        ProtoValue::Null => Amf3Value::Null,
        ProtoValue::Bool(b) => Amf3Value::Bool(b),
        ProtoValue::Int(iv) => Amf3Value::Integer(iv),
        ProtoValue::Double(d) => Amf3Value::Double(d),
        ProtoValue::String(s) => Amf3Value::String(s.into_bytes()),
        ProtoValue::ByteString(b) => Amf3Value::String(b),
        ProtoValue::XmlDoc(b) => Amf3Value::XmlDoc(b),
        ProtoValue::Date(ms) => Amf3Value::Date(ms),
        ProtoValue::Xml(b) => Amf3Value::Xml(b),
        ProtoValue::ByteArray(b) => Amf3Value::ByteArray(b),
        ProtoValue::Array { dense, assoc } => Amf3Value::Array {
            assoc: assoc
                .into_iter()
                .map(|(k, v)| (k.into_bytes(), from_proto_value(v)))
                .collect(),
            dense: dense.into_iter().map(from_proto_value).collect(),
        },
        ProtoValue::Object(obj) => Amf3Value::Object {
            class_name: obj.class_name.into_bytes(),
            dynamic: obj.dynamic,
            sealed: obj
                .sealed_members
                .into_iter()
                .map(|(k, v)| (k.into_bytes(), from_proto_value(v)))
                .collect(),
            dynamic_members: obj
                .dynamic_members
                .into_iter()
                .map(|(k, v)| (k.into_bytes(), from_proto_value(v)))
                .collect(),
            externalizable: obj.externalized.map(|v| Box::new(from_proto_value(*v))),
        },
    }
}

pub fn write_u29(out: &mut Vec<u8>, v: u32) {
    let mut enc = ProtoEncoder::new();
    enc.write_u29(v);
    out.extend_from_slice(enc.as_bytes());
}

pub fn read_u29(data: &[u8], pos: &mut usize) -> Result<u32, Amf3Error> {
    let mut dec = ProtoDecoder::with_config(data, *pos, DecodeConfig::default());
    let val = dec.read_u29().map_err(map_proto_amf3_error)?;
    *pos = dec.position();
    Ok(val)
}

pub fn sign_extend_u29(raw: u32) -> i32 {
    if (raw & 0x1000_0000) != 0 {
        (raw | 0xE000_0000) as i32
    } else {
        (raw & 0x0FFF_FFFF) as i32
    }
}

pub fn encode_buggy_truncated_u29_integer(v: i64) -> Vec<u8> {
    let mut out = vec![MARKER_INTEGER];
    write_u29(&mut out, (v as u32) & 0x1FFF_FFFF);
    out
}

#[derive(Default)]
pub struct Amf3Encoder;

impl Amf3Encoder {
    pub fn new() -> Self {
        Self
    }

    pub fn encode(val: &Amf3Value) -> Result<Vec<u8>, Amf3Error> {
        let proto = to_proto_value(val, 0)?;
        let mut enc = ProtoEncoder::new().with_max_depth(MAX_RECURSION_DEPTH);
        enc.encode_value(&proto).map_err(map_proto_amf3_error)?;
        Ok(enc.into_bytes())
    }
}

pub struct Amf3Decoder<'a> {
    inner: ProtoDecoder<'a>,
}

impl<'a> Amf3Decoder<'a> {
    pub fn new(data: &'a [u8], start_pos: usize) -> Self {
        let cfg = DecodeConfig {
            max_depth: MAX_RECURSION_DEPTH,
            max_bytes_len: AMF3_MAX_INLINE_LEN,
            max_collection_len: AMF3_MAX_INLINE_LEN,
            strict_utf8: false,
        };
        Self {
            inner: ProtoDecoder::with_config(data, start_pos, cfg),
        }
    }

    pub fn decode_at(data: &'a [u8], start_pos: usize) -> Result<(Amf3Value, usize), Amf3Error> {
        let mut dec = Self::new(data, start_pos);
        let proto = dec.inner.decode_value().map_err(map_proto_amf3_error)?;
        Ok((from_proto_value(proto), dec.inner.position()))
    }

    pub fn decode(data: &'a [u8]) -> Result<Amf3Value, Amf3Error> {
        Ok(Self::decode_at(data, 0)?.0)
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum LuaClientHazard {
    DenseArrayNilHole { lua_index: usize },
    UnsafeLargeFloatInteger,
    ExternalizableObjectUsed,
}

pub fn audit_lua_client_hazards(val: &Amf3Value) -> Vec<LuaClientHazard> {
    let mut out = Vec::new();
    audit_inner(val, &mut out);
    out
}

fn audit_inner(val: &Amf3Value, hazards: &mut Vec<LuaClientHazard>) {
    match val {
        Amf3Value::Double(d)
            if d.is_finite() && d.fract() == 0.0 && d.abs() > (MAX_SAFE_F64_INT as f64) =>
        {
            hazards.push(LuaClientHazard::UnsafeLargeFloatInteger);
        }
        Amf3Value::Array { assoc, dense } => {
            for (_, v) in assoc {
                audit_inner(v, hazards);
            }
            for (idx0, item) in dense.iter().enumerate() {
                if matches!(item, Amf3Value::Null | Amf3Value::Undefined) {
                    hazards.push(LuaClientHazard::DenseArrayNilHole {
                        lua_index: idx0 + 1,
                    });
                }
                audit_inner(item, hazards);
            }
        }
        Amf3Value::Object {
            sealed,
            dynamic_members,
            externalizable,
            ..
        } => {
            if let Some(ext) = externalizable {
                hazards.push(LuaClientHazard::ExternalizableObjectUsed);
                audit_inner(ext, hazards);
            }
            for (_, v) in sealed.iter().chain(dynamic_members.iter()) {
                audit_inner(v, hazards);
            }
        }
        _ => {}
    }
}
