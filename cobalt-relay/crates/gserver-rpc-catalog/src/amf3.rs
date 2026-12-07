use std::collections::{BTreeMap, HashMap};
use std::fmt;

pub const AMF3_INT_MIN: i64 = -268_435_456;
pub const AMF3_INT_MAX: i64 = 268_435_455;

const MARKER_UNDEFINED: u8 = 0x00;
const MARKER_NULL: u8 = 0x01;
const MARKER_FALSE: u8 = 0x02;
const MARKER_TRUE: u8 = 0x03;
const MARKER_INTEGER: u8 = 0x04;
const MARKER_DOUBLE: u8 = 0x05;
const MARKER_STRING: u8 = 0x06;
const MARKER_DATE: u8 = 0x08;
const MARKER_ARRAY: u8 = 0x09;
const MARKER_OBJECT: u8 = 0x0A;
const MARKER_BYTE_ARRAY: u8 = 0x0C;

#[derive(Debug, Clone, PartialEq)]
pub enum Amf3Value {
    Undefined,
    Null,
    Bool(bool),
    Int(i64),
    Double(f64),
    String(String),
    Date(f64),
    Array(Vec<Amf3Value>),
    Map(BTreeMap<String, Amf3Value>),
    ByteArray(Vec<u8>),
}

impl Amf3Value {
    pub fn string(s: impl Into<String>) -> Self { Self::String(s.into()) }
    pub fn int(v: i64) -> Self { Self::Int(v) }
    pub fn empty_array() -> Self { Self::Array(Vec::new()) }
    pub fn empty_map() -> Self { Self::Map(BTreeMap::new()) }

    pub fn map_from<I, K>(iter: I) -> Self
    where
        I: IntoIterator<Item = (K, Amf3Value)>,
        K: Into<String>,
    {
        Self::Map(iter.into_iter().map(|(k, v)| (k.into(), v)).collect())
    }

    pub fn as_str(&self) -> Option<&str> {
        if let Self::String(s) = self { Some(s) } else { None }
    }
    pub fn as_bool(&self) -> Option<bool> {
        if let Self::Bool(b) = self { Some(*b) } else { None }
    }
    pub fn as_i64(&self) -> Option<i64> {
        match self {
            Self::Int(n) => Some(*n),
            Self::Double(f) if f.is_finite() && f.fract() == 0.0 => Some(*f as i64),
            _ => None,
        }
    }
    pub fn as_f64(&self) -> Option<f64> {
        match self {
            Self::Int(n) => Some(*n as f64),
            Self::Double(f) if f.is_finite() => Some(*f),
            _ => None,
        }
    }
    pub fn is_lua_tonumber_compatible(&self) -> bool {
        self.as_f64().is_some() || self.as_str().is_some_and(|s| !s.trim().is_empty() && s.trim().parse::<f64>().is_ok())
    }
    pub fn as_array(&self) -> Option<&[Amf3Value]> {
        if let Self::Array(v) = self { Some(v) } else { None }
    }
    pub fn as_map(&self) -> Option<&BTreeMap<String, Amf3Value>> {
        if let Self::Map(m) = self { Some(m) } else { None }
    }
    pub fn is_lua_table(&self) -> bool { matches!(self, Self::Map(_) | Self::Array(_)) }
    pub fn get_field(&self, key: &str) -> Option<&Amf3Value> {
        self.as_map().and_then(|m| m.get(key))
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Amf3Error {
    UnexpectedEof,
    UnsupportedMarker(u8),
    InvalidUtf8,
    InvalidStringRef(usize),
    InvalidObjectRef(usize),
    UnsupportedSealedObjectTraits,
    TrailingBytes(usize),
}

impl fmt::Display for Amf3Error {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::UnexpectedEof => write!(f, "unexpected end of AMF3 buffer"),
            Self::UnsupportedMarker(m) => write!(f, "unsupported AMF3 type marker 0x{m:02X}"),
            Self::InvalidUtf8 => write!(f, "invalid UTF-8 string in AMF3 stream"),
            Self::InvalidStringRef(idx) => write!(f, "invalid AMF3 string reference index {idx}"),
            Self::InvalidObjectRef(idx) => write!(f, "invalid AMF3 object reference index {idx}"),
            Self::UnsupportedSealedObjectTraits => write!(f, "unsupported non-dynamic sealed AMF3 object traits"),
            Self::TrailingBytes(n) => write!(f, "{n} unexpected trailing bytes after AMF3 root"),
        }
    }
}

impl std::error::Error for Amf3Error {}

pub fn encode_amf3(value: &Amf3Value) -> Vec<u8> {
    let mut enc = Encoder::default();
    enc.write_value(value);
    enc.buf
}

pub fn decode_amf3(bytes: &[u8]) -> Result<Amf3Value, Amf3Error> {
    let mut dec = Decoder { bytes, pos: 0, string_refs: Vec::new(), object_refs: Vec::new() };
    let val = dec.read_value()?;
    if dec.pos != bytes.len() {
        return Err(Amf3Error::TrailingBytes(bytes.len() - dec.pos));
    }
    Ok(val)
}

#[derive(Default)]
struct Encoder {
    buf: Vec<u8>,
    string_refs: HashMap<String, u32>,
}

impl Encoder {
    fn write_u29(&mut self, v: u32) {
        let v = v & 0x1FFF_FFFF;
        if v < 0x80 {
            self.buf.push(v as u8);
        } else if v < 0x4000 {
            self.buf.extend_from_slice(&[(((v >> 7) & 0x7F) | 0x80) as u8, (v & 0x7F) as u8]);
        } else if v < 0x20_0000 {
            self.buf.extend_from_slice(&[(((v >> 14) & 0x7F) | 0x80) as u8, (((v >> 7) & 0x7F) | 0x80) as u8, (v & 0x7F) as u8]);
        } else {
            self.buf.extend_from_slice(&[
                (((v >> 22) & 0x7F) | 0x80) as u8,
                (((v >> 15) & 0x7F) | 0x80) as u8,
                (((v >> 8) & 0x7F) | 0x80) as u8,
                (v & 0xFF) as u8,
            ]);
        }
    }

    fn write_amf_string(&mut self, s: &str) {
        if s.is_empty() {
            self.write_u29(1);
            return;
        }
        if let Some(&idx) = self.string_refs.get(s) {
            if idx < (1 << 28) {
                self.write_u29(idx << 1);
                return;
            }
        }
        let next_idx = self.string_refs.len() as u32;
        self.string_refs.insert(s.to_owned(), next_idx);
        self.write_u29(((s.len() as u32) << 1) | 1);
        self.buf.extend_from_slice(s.as_bytes());
    }

    fn write_value(&mut self, val: &Amf3Value) {
        match val {
            Amf3Value::Undefined => self.buf.push(MARKER_UNDEFINED),
            Amf3Value::Null => self.buf.push(MARKER_NULL),
            Amf3Value::Bool(b) => self.buf.push(if *b { MARKER_TRUE } else { MARKER_FALSE }),
            Amf3Value::Int(n) if (AMF3_INT_MIN..=AMF3_INT_MAX).contains(n) => {
                self.buf.push(MARKER_INTEGER);
                self.write_u29((*n as i32 as u32) & 0x1FFF_FFFF);
            }
            Amf3Value::Int(n) => {
                self.buf.push(MARKER_DOUBLE);
                self.buf.extend_from_slice(&(*n as f64).to_be_bytes());
            }
            Amf3Value::Double(f) => {
                self.buf.push(MARKER_DOUBLE);
                self.buf.extend_from_slice(&f.to_be_bytes());
            }
            Amf3Value::String(s) => {
                self.buf.push(MARKER_STRING);
                self.write_amf_string(s);
            }
            Amf3Value::Date(ms) => {
                self.buf.push(MARKER_DATE);
                self.write_u29(1);
                self.buf.extend_from_slice(&ms.to_be_bytes());
            }
            Amf3Value::Array(items) => {
                self.buf.push(MARKER_ARRAY);
                self.write_u29(((items.len() as u32) << 1) | 1);
                self.write_amf_string("");
                for item in items {
                    self.write_value(item);
                }
            }
            Amf3Value::Map(entries) => {
                self.buf.push(MARKER_OBJECT);
                self.write_u29(0x0B);
                self.write_amf_string("");
                for (k, v) in entries {
                    if !k.is_empty() {
                        self.write_amf_string(k);
                        self.write_value(v);
                    }
                }
                self.write_amf_string("");
            }
            Amf3Value::ByteArray(raw) => {
                self.buf.push(MARKER_BYTE_ARRAY);
                self.write_u29(((raw.len() as u32) << 1) | 1);
                self.buf.extend_from_slice(raw);
            }
        }
    }
}

struct Decoder<'a> {
    bytes: &'a [u8],
    pos: usize,
    string_refs: Vec<String>,
    object_refs: Vec<Amf3Value>,
}

impl<'a> Decoder<'a> {
    fn read_u8(&mut self) -> Result<u8, Amf3Error> {
        let &b = self.bytes.get(self.pos).ok_or(Amf3Error::UnexpectedEof)?;
        self.pos += 1;
        Ok(b)
    }

    fn read_exact(&mut self, len: usize) -> Result<&'a [u8], Amf3Error> {
        if self.pos.saturating_add(len) > self.bytes.len() {
            return Err(Amf3Error::UnexpectedEof);
        }
        let s = &self.bytes[self.pos..self.pos + len];
        self.pos += len;
        Ok(s)
    }

    fn read_u29(&mut self) -> Result<u32, Amf3Error> {
        let mut acc = 0u32;
        for _ in 0..3 {
            let b = self.read_u8()?;
            acc = (acc << 7) | u32::from(b & 0x7F);
            if (b & 0x80) == 0 {
                return Ok(acc);
            }
        }
        Ok((acc << 8) | u32::from(self.read_u8()?))
    }

    fn read_amf_string(&mut self) -> Result<String, Amf3Error> {
        let h = self.read_u29()?;
        if (h & 1) == 0 {
            let idx = (h >> 1) as usize;
            return self.string_refs.get(idx).cloned().ok_or(Amf3Error::InvalidStringRef(idx));
        }
        let len = (h >> 1) as usize;
        if len == 0 {
            return Ok(String::new());
        }
        let s = std::str::from_utf8(self.read_exact(len)?).map_err(|_| Amf3Error::InvalidUtf8)?.to_owned();
        self.string_refs.push(s.clone());
        Ok(s)
    }

    fn get_obj_ref(&self, idx: usize) -> Result<Amf3Value, Amf3Error> {
        self.object_refs.get(idx).cloned().ok_or(Amf3Error::InvalidObjectRef(idx))
    }

    fn read_kv_into(&mut self, map: &mut BTreeMap<String, Amf3Value>) -> Result<(), Amf3Error> {
        loop {
            let key = self.read_amf_string()?;
            if key.is_empty() {
                return Ok(());
            }
            map.insert(key, self.read_value()?);
        }
    }

    fn read_value(&mut self) -> Result<Amf3Value, Amf3Error> {
        match self.read_u8()? {
            MARKER_UNDEFINED => Ok(Amf3Value::Undefined),
            MARKER_NULL => Ok(Amf3Value::Null),
            MARKER_FALSE => Ok(Amf3Value::Bool(false)),
            MARKER_TRUE => Ok(Amf3Value::Bool(true)),
            MARKER_INTEGER => {
                let u = self.read_u29()?;
                let s = if (u & 0x1000_0000) != 0 { (u | 0xE000_0000) as i32 } else { u as i32 };
                Ok(Amf3Value::Int(i64::from(s)))
            }
            MARKER_DOUBLE => Ok(Amf3Value::Double(f64::from_be_bytes(self.read_exact(8)?.try_into().unwrap()))),
            MARKER_STRING => Ok(Amf3Value::String(self.read_amf_string()?)),
            MARKER_DATE => {
                let h = self.read_u29()?;
                if (h & 1) == 0 {
                    return self.get_obj_ref((h >> 1) as usize);
                }
                let val = Amf3Value::Date(f64::from_be_bytes(self.read_exact(8)?.try_into().unwrap()));
                self.object_refs.push(val.clone());
                Ok(val)
            }
            MARKER_ARRAY => {
                let h = self.read_u29()?;
                if (h & 1) == 0 {
                    return self.get_obj_ref((h >> 1) as usize);
                }
                let slot = self.object_refs.len();
                self.object_refs.push(Amf3Value::Null);
                let mut assoc = BTreeMap::new();
                self.read_kv_into(&mut assoc)?;
                let dense_len = (h >> 1) as usize;
                let mut dense = Vec::with_capacity(dense_len);
                for _ in 0..dense_len {
                    dense.push(self.read_value()?);
                }
                let res = if assoc.is_empty() {
                    Amf3Value::Array(dense)
                } else {
                    for (i, item) in dense.into_iter().enumerate() {
                        assoc.insert((i + 1).to_string(), item);
                    }
                    Amf3Value::Map(assoc)
                };
                self.object_refs[slot] = res.clone();
                Ok(res)
            }
            MARKER_OBJECT => {
                let h = self.read_u29()?;
                if (h & 1) == 0 {
                    return self.get_obj_ref((h >> 1) as usize);
                }
                if (h & 0b0110) != 0b0010 || (h & 0b1000) == 0 {
                    return Err(Amf3Error::UnsupportedSealedObjectTraits);
                }
                let sealed_count = (h >> 4) as usize;
                let _class_name = self.read_amf_string()?;
                let slot = self.object_refs.len();
                self.object_refs.push(Amf3Value::Null);
                let mut sealed_names = Vec::with_capacity(sealed_count);
                for _ in 0..sealed_count {
                    sealed_names.push(self.read_amf_string()?);
                }
                let mut map = BTreeMap::new();
                for name in sealed_names {
                    map.insert(name, self.read_value()?);
                }
                self.read_kv_into(&mut map)?;
                let res = Amf3Value::Map(map);
                self.object_refs[slot] = res.clone();
                Ok(res)
            }
            MARKER_BYTE_ARRAY => {
                let h = self.read_u29()?;
                if (h & 1) == 0 {
                    return self.get_obj_ref((h >> 1) as usize);
                }
                let val = Amf3Value::ByteArray(self.read_exact((h >> 1) as usize)?.to_vec());
                self.object_refs.push(val.clone());
                Ok(val)
            }
            other => Err(Amf3Error::UnsupportedMarker(other)),
        }
    }
}
