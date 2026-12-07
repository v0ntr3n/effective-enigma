#![forbid(unsafe_code)]

use std::collections::HashMap;
use std::fmt;

pub const MARKER_UNDEFINED: u8 = 0x00;
pub const MARKER_NULL: u8 = 0x01;
pub const MARKER_FALSE: u8 = 0x02;
pub const MARKER_TRUE: u8 = 0x03;
pub const MARKER_INTEGER: u8 = 0x04;
pub const MARKER_DOUBLE: u8 = 0x05;
pub const MARKER_STRING: u8 = 0x06;
pub const MARKER_XML_DOC: u8 = 0x07;
pub const MARKER_DATE: u8 = 0x08;
pub const MARKER_ARRAY: u8 = 0x09;
pub const MARKER_OBJECT: u8 = 0x0A;
pub const MARKER_XML: u8 = 0x0B;
pub const MARKER_BYTE_ARRAY: u8 = 0x0C;

pub const AMF3_INT_MIN: i32 = -268_435_456;
pub const AMF3_INT_MAX: i32 = 268_435_455;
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
    Array { assoc: Vec<(Vec<u8>, Amf3Value)>, dense: Vec<Amf3Value> },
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
        if (AMF3_INT_MIN as i64..=AMF3_INT_MAX as i64).contains(&v) { Self::Integer(v as i32) } else { Self::Double(v as f64) }
    }

    pub fn from_lua_number(d: f64) -> Self {
        if d.is_finite() && d >= (AMF3_INT_MIN as f64) && d <= (AMF3_INT_MAX as f64) {
            let iv = d as i32;
            if (iv as f64) == d && !(d == 0.0 && d.is_sign_negative()) {
                return Self::Integer(iv);
            }
        }
        Self::Double(d)
    }

    pub fn from_i64_precision_safe(v: i64) -> Self {
        if v.unsigned_abs() > MAX_SAFE_F64_INT { Self::from_str(&v.to_string()) } else { Self::from_i64_auto(v) }
    }

    pub fn from_str(s: &str) -> Self { Self::String(s.as_bytes().to_vec()) }
    pub fn empty_lua_table() -> Self { Self::Array { assoc: Vec::new(), dense: Vec::new() } }
    pub fn dense_array(dense: Vec<Amf3Value>) -> Self { Self::Array { assoc: Vec::new(), dense } }

    pub fn anonymous_object(entries: Vec<(&str, Amf3Value)>) -> Self {
        Self::Object {
            class_name: Vec::new(),
            dynamic: true,
            sealed: Vec::new(),
            dynamic_members: entries.into_iter().map(|(k, v)| (k.as_bytes().to_vec(), v)).collect(),
            externalizable: None,
        }
    }

    pub fn as_str(&self) -> Option<&str> {
        self.as_lua_bytes().and_then(|b| std::str::from_utf8(b).ok())
    }

    pub fn as_lua_bytes(&self) -> Option<&[u8]> {
        match self {
            Self::String(b) | Self::ByteArray(b) | Self::XmlDoc(b) | Self::Xml(b) => Some(b),
            _ => None,
        }
    }

    pub fn as_f64(&self) -> Option<f64> {
        match self {
            Self::Integer(i) => Some(*i as f64),
            Self::Double(d) | Self::Date(d) => Some(*d),
            _ => None,
        }
    }

    pub fn as_i64(&self) -> Option<i64> {
        match self {
            Self::Integer(i) => Some(*i as i64),
            Self::Double(d) if d.is_finite() && d.fract() == 0.0 => Some(*d as i64),
            _ => None,
        }
    }

    pub fn get_field(&self, key: &str) -> Option<&Amf3Value> {
        let target = key.as_bytes();
        match self {
            Self::Object { sealed, dynamic_members, .. } => dynamic_members
                .iter()
                .rev()
                .chain(sealed.iter().rev())
                .find(|(k, _)| k.as_slice() == target)
                .map(|(_, v)| v),
            Self::Array { assoc, .. } => assoc.iter().rev().find(|(k, _)| k.as_slice() == target).map(|(_, v)| v),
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
            Self::UnexpectedEof { offset } => write!(f, "amf3.decode: unexpected end of input at offset {offset}"),
            Self::UnsupportedMarker { marker, offset } => write!(f, "amf3.decode: unsupported AMF3 type marker 0x{marker:02X} at offset {offset}"),
            Self::MaxDepthExceeded { depth } => write!(f, "amf3: maximum nesting depth exceeded ({depth})"),
            Self::InvalidStringRef { index, table_len } => write!(f, "amf3.decode: invalid string reference index {index} (len={table_len})"),
            Self::InvalidObjectRef { index, table_len } => write!(f, "amf3.decode: invalid object reference index {index} (len={table_len})"),
            Self::InvalidTraitRef { index, table_len } => write!(f, "amf3.decode: invalid trait reference index {index} (len={table_len})"),
            Self::StringTooLong { len } => write!(f, "amf3.encode: string/array length {len} exceeds U29 limit"),
            Self::EmptyObjectKey => write!(f, "amf3.encode: dynamic/associative key cannot be empty"),
        }
    }
}

pub fn write_u29(out: &mut Vec<u8>, mut v: u32) {
    v &= 0x1FFF_FFFF;
    if v < 0x80 {
        out.push(v as u8);
    } else if v < 0x4000 {
        out.extend_from_slice(&[(((v >> 7) & 0x7F) | 0x80) as u8, (v & 0x7F) as u8]);
    } else if v < 0x20_0000 {
        out.extend_from_slice(&[(((v >> 14) & 0x7F) | 0x80) as u8, (((v >> 7) & 0x7F) | 0x80) as u8, (v & 0x7F) as u8]);
    } else {
        out.extend_from_slice(&[
            (((v >> 22) & 0x7F) | 0x80) as u8,
            (((v >> 15) & 0x7F) | 0x80) as u8,
            (((v >> 8) & 0x7F) | 0x80) as u8,
            (v & 0xFF) as u8,
        ]);
    }
}

pub fn read_u29(data: &[u8], pos: &mut usize) -> Result<u32, Amf3Error> {
    let mut res = 0u32;
    for _ in 0..3 {
        let &b = data.get(*pos).ok_or(Amf3Error::UnexpectedEof { offset: *pos })?;
        *pos += 1;
        res = (res << 7) | ((b & 0x7F) as u32);
        if (b & 0x80) == 0 {
            return Ok(res);
        }
    }
    let &last = data.get(*pos).ok_or(Amf3Error::UnexpectedEof { offset: *pos })?;
    *pos += 1;
    Ok((res << 8) | (last as u32))
}

pub fn sign_extend_u29(raw: u32) -> i32 {
    if (raw & 0x1000_0000) != 0 { (raw | 0xE000_0000) as i32 } else { (raw & 0x0FFF_FFFF) as i32 }
}

pub fn encode_buggy_truncated_u29_integer(v: i64) -> Vec<u8> {
    let mut out = vec![MARKER_INTEGER];
    write_u29(&mut out, (v as u32) & 0x1FFF_FFFF);
    out
}

#[derive(Default)]
pub struct Amf3Encoder {
    out: Vec<u8>,
    string_refs: HashMap<Vec<u8>, u32>,
}

impl Amf3Encoder {
    pub fn new() -> Self { Self::default() }

    pub fn encode(val: &Amf3Value) -> Result<Vec<u8>, Amf3Error> {
        let mut enc = Self { out: Vec::with_capacity(128), string_refs: HashMap::new() };
        enc.encode_value(val, 0)?;
        Ok(enc.out)
    }

    fn write_utf8_vr(&mut self, bytes: &[u8]) -> Result<(), Amf3Error> {
        if bytes.is_empty() {
            self.out.push(0x01);
            return Ok(());
        }
        if let Some(&ref_idx) = self.string_refs.get(bytes) {
            write_u29(&mut self.out, ref_idx << 1);
            return Ok(());
        }
        if bytes.len() > (AMF3_INT_MAX as usize) {
            return Err(Amf3Error::StringTooLong { len: bytes.len() });
        }
        let next_idx = self.string_refs.len() as u32;
        if next_idx <= (AMF3_INT_MAX as u32) {
            self.string_refs.insert(bytes.to_vec(), next_idx);
        }
        write_u29(&mut self.out, ((bytes.len() as u32) << 1) | 1);
        self.out.extend_from_slice(bytes);
        Ok(())
    }

    fn write_raw_blob(&mut self, marker: u8, b: &[u8]) -> Result<(), Amf3Error> {
        if b.len() > (AMF3_INT_MAX as usize) {
            return Err(Amf3Error::StringTooLong { len: b.len() });
        }
        self.out.push(marker);
        write_u29(&mut self.out, ((b.len() as u32) << 1) | 1);
        self.out.extend_from_slice(b);
        Ok(())
    }

    fn write_kv_pairs(&mut self, pairs: &[(Vec<u8>, Amf3Value)], depth: usize) -> Result<(), Amf3Error> {
        for (k, v) in pairs {
            if k.is_empty() {
                return Err(Amf3Error::EmptyObjectKey);
            }
            self.write_utf8_vr(k)?;
            self.encode_value(v, depth + 1)?;
        }
        self.out.push(0x01);
        Ok(())
    }

    fn encode_value(&mut self, val: &Amf3Value, depth: usize) -> Result<(), Amf3Error> {
        if depth > MAX_RECURSION_DEPTH {
            return Err(Amf3Error::MaxDepthExceeded { depth });
        }
        match val {
            Amf3Value::Undefined => self.out.push(MARKER_UNDEFINED),
            Amf3Value::Null => self.out.push(MARKER_NULL),
            Amf3Value::Bool(b) => self.out.push(if *b { MARKER_TRUE } else { MARKER_FALSE }),
            Amf3Value::Integer(iv) if (AMF3_INT_MIN..=AMF3_INT_MAX).contains(iv) => {
                self.out.push(MARKER_INTEGER);
                write_u29(&mut self.out, (*iv as u32) & 0x1FFF_FFFF);
            }
            Amf3Value::Integer(iv) => {
                self.out.push(MARKER_DOUBLE);
                self.out.extend_from_slice(&(*iv as f64).to_be_bytes());
            }
            Amf3Value::Double(d) => {
                self.out.push(MARKER_DOUBLE);
                self.out.extend_from_slice(&d.to_be_bytes());
            }
            Amf3Value::String(s) => {
                self.out.push(MARKER_STRING);
                self.write_utf8_vr(s)?;
            }
            Amf3Value::XmlDoc(b) => self.write_raw_blob(MARKER_XML_DOC, b)?,
            Amf3Value::Xml(b) => self.write_raw_blob(MARKER_XML, b)?,
            Amf3Value::ByteArray(b) => self.write_raw_blob(MARKER_BYTE_ARRAY, b)?,
            Amf3Value::Date(ms) => {
                self.out.push(MARKER_DATE);
                write_u29(&mut self.out, 0x01);
                self.out.extend_from_slice(&ms.to_be_bytes());
            }
            Amf3Value::Array { assoc, dense } => {
                if dense.len() > (AMF3_INT_MAX as usize) {
                    return Err(Amf3Error::StringTooLong { len: dense.len() });
                }
                self.out.push(MARKER_ARRAY);
                write_u29(&mut self.out, ((dense.len() as u32) << 1) | 1);
                self.write_kv_pairs(assoc, depth)?;
                for item in dense {
                    self.encode_value(item, depth + 1)?;
                }
            }
            Amf3Value::Object { class_name, dynamic, sealed, dynamic_members, externalizable } => {
                self.out.push(MARKER_OBJECT);
                if let Some(ext_val) = externalizable {
                    write_u29(&mut self.out, 0x07);
                    self.write_utf8_vr(class_name)?;
                    self.encode_value(ext_val, depth + 1)?;
                } else {
                    if sealed.len() > ((AMF3_INT_MAX as usize) >> 3) {
                        return Err(Amf3Error::StringTooLong { len: sealed.len() });
                    }
                    let traits_hdr = ((sealed.len() as u32) << 4) | 0x03 | if *dynamic { 0x08 } else { 0 };
                    write_u29(&mut self.out, traits_hdr);
                    self.write_utf8_vr(class_name)?;
                    for (name, _) in sealed {
                        self.write_utf8_vr(name)?;
                    }
                    for (_, v) in sealed {
                        self.encode_value(v, depth + 1)?;
                    }
                    if *dynamic {
                        self.write_kv_pairs(dynamic_members, depth)?;
                    }
                }
            }
        }
        Ok(())
    }
}

#[derive(Clone)]
struct TraitInfo {
    class_name: Vec<u8>,
    externalizable: bool,
    dynamic: bool,
    sealed_members: Vec<Vec<u8>>,
}

pub struct Amf3Decoder<'a> {
    data: &'a [u8],
    pos: usize,
    string_refs: Vec<Vec<u8>>,
    object_refs: Vec<Amf3Value>,
    trait_refs: Vec<TraitInfo>,
}

impl<'a> Amf3Decoder<'a> {
    pub fn new(data: &'a [u8], start_pos: usize) -> Self {
        Self { data, pos: start_pos, string_refs: Vec::new(), object_refs: Vec::new(), trait_refs: Vec::new() }
    }

    pub fn decode_at(data: &'a [u8], start_pos: usize) -> Result<(Amf3Value, usize), Amf3Error> {
        let mut dec = Self::new(data, start_pos);
        let val = dec.decode_value(0)?;
        Ok((val, dec.pos))
    }

    pub fn decode(data: &'a [u8]) -> Result<Amf3Value, Amf3Error> {
        Ok(Self::decode_at(data, 0)?.0)
    }

    fn ensure_available(&self, n: usize) -> Result<(), Amf3Error> {
        if n > self.data.len() || self.pos > self.data.len() - n {
            Err(Amf3Error::UnexpectedEof { offset: self.pos })
        } else {
            Ok(())
        }
    }

    fn read_byte(&mut self) -> Result<u8, Amf3Error> {
        self.ensure_available(1)?;
        let b = self.data[self.pos];
        self.pos += 1;
        Ok(b)
    }

    fn read_double_be(&mut self) -> Result<f64, Amf3Error> {
        self.ensure_available(8)?;
        let buf: [u8; 8] = self.data[self.pos..self.pos + 8].try_into().unwrap();
        self.pos += 8;
        Ok(f64::from_be_bytes(buf))
    }

    fn read_utf8_vr(&mut self) -> Result<Vec<u8>, Amf3Error> {
        let header = read_u29(self.data, &mut self.pos)?;
        if (header & 1) == 0 {
            let index = header >> 1;
            return self.string_refs.get(index as usize).cloned().ok_or(Amf3Error::InvalidStringRef { index, table_len: self.string_refs.len() });
        }
        let len = (header >> 1) as usize;
        if len == 0 {
            return Ok(Vec::new());
        }
        self.ensure_available(len)?;
        let s = self.data[self.pos..self.pos + len].to_vec();
        self.pos += len;
        self.string_refs.push(s.clone());
        Ok(s)
    }

    fn get_object_ref(&self, index: u32) -> Result<Amf3Value, Amf3Error> {
        self.object_refs.get(index as usize).cloned().ok_or(Amf3Error::InvalidObjectRef { index, table_len: self.object_refs.len() })
    }

    fn read_kv_list(&mut self, depth: usize) -> Result<Vec<(Vec<u8>, Amf3Value)>, Amf3Error> {
        let mut list = Vec::new();
        loop {
            let key = self.read_utf8_vr()?;
            if key.is_empty() {
                return Ok(list);
            }
            list.push((key, self.decode_value(depth + 1)?));
        }
    }

    fn decode_xml_or_byte_array(&mut self, marker: u8) -> Result<Amf3Value, Amf3Error> {
        let header = read_u29(self.data, &mut self.pos)?;
        if (header & 1) == 0 {
            return self.get_object_ref(header >> 1);
        }
        let len = (header >> 1) as usize;
        self.ensure_available(len)?;
        let bytes = self.data[self.pos..self.pos + len].to_vec();
        self.pos += len;
        let val = match marker {
            MARKER_XML_DOC => Amf3Value::XmlDoc(bytes),
            MARKER_XML => Amf3Value::Xml(bytes),
            _ => Amf3Value::ByteArray(bytes),
        };
        self.object_refs.push(val.clone());
        Ok(val)
    }

    fn decode_date(&mut self) -> Result<Amf3Value, Amf3Error> {
        let header = read_u29(self.data, &mut self.pos)?;
        if (header & 1) == 0 {
            return self.get_object_ref(header >> 1);
        }
        let val = Amf3Value::Date(self.read_double_be()?);
        self.object_refs.push(val.clone());
        Ok(val)
    }

    fn decode_array(&mut self, depth: usize) -> Result<Amf3Value, Amf3Error> {
        let header = read_u29(self.data, &mut self.pos)?;
        if (header & 1) == 0 {
            return self.get_object_ref(header >> 1);
        }
        let dense_count = (header >> 1) as usize;
        let obj_slot = self.object_refs.len();
        self.object_refs.push(Amf3Value::Null);
        let assoc = self.read_kv_list(depth)?;
        let mut dense = Vec::with_capacity(dense_count.min(self.data.len().saturating_sub(self.pos)).min(4096));
        for _ in 0..dense_count {
            dense.push(self.decode_value(depth + 1)?);
        }
        let arr = Amf3Value::Array { assoc, dense };
        self.object_refs[obj_slot] = arr.clone();
        Ok(arr)
    }

    fn decode_object(&mut self, depth: usize) -> Result<Amf3Value, Amf3Error> {
        let header = read_u29(self.data, &mut self.pos)?;
        if (header & 1) == 0 {
            return self.get_object_ref(header >> 1);
        }
        let traits = if (header & 0x02) == 0 {
            let index = header >> 2;
            self.trait_refs.get(index as usize).cloned().ok_or(Amf3Error::InvalidTraitRef { index, table_len: self.trait_refs.len() })?
        } else {
            let (externalizable, dynamic, sealed_count) = ((header & 0x04) != 0, (header & 0x08) != 0, (header >> 4) as usize);
            let class_name = self.read_utf8_vr()?;
            let mut sealed_members = Vec::with_capacity(sealed_count.min(self.data.len().saturating_sub(self.pos)).min(1024));
            for _ in 0..sealed_count {
                sealed_members.push(self.read_utf8_vr()?);
            }
            let info = TraitInfo { class_name, externalizable, dynamic, sealed_members };
            self.trait_refs.push(info.clone());
            info
        };

        let obj_slot = self.object_refs.len();
        self.object_refs.push(Amf3Value::Null);
        let obj = if traits.externalizable {
            Amf3Value::Object {
                class_name: traits.class_name,
                dynamic: traits.dynamic,
                sealed: Vec::new(),
                dynamic_members: Vec::new(),
                externalizable: Some(Box::new(self.decode_value(depth + 1)?)),
            }
        } else {
            let mut sealed = Vec::with_capacity(traits.sealed_members.len().min(self.data.len().saturating_sub(self.pos)).min(1024));
            for name in traits.sealed_members {
                sealed.push((name, self.decode_value(depth + 1)?));
            }
            let dynamic_members = if traits.dynamic { self.read_kv_list(depth)? } else { Vec::new() };
            Amf3Value::Object { class_name: traits.class_name, dynamic: traits.dynamic, sealed, dynamic_members, externalizable: None }
        };
        self.object_refs[obj_slot] = obj.clone();
        Ok(obj)
    }

    fn decode_value(&mut self, depth: usize) -> Result<Amf3Value, Amf3Error> {
        if depth > MAX_RECURSION_DEPTH {
            return Err(Amf3Error::MaxDepthExceeded { depth });
        }
        let offset = self.pos;
        match self.read_byte()? {
            MARKER_UNDEFINED => Ok(Amf3Value::Undefined),
            MARKER_NULL => Ok(Amf3Value::Null),
            MARKER_FALSE => Ok(Amf3Value::Bool(false)),
            MARKER_TRUE => Ok(Amf3Value::Bool(true)),
            MARKER_INTEGER => Ok(Amf3Value::Integer(sign_extend_u29(read_u29(self.data, &mut self.pos)?))),
            MARKER_DOUBLE => Ok(Amf3Value::Double(self.read_double_be()?)),
            MARKER_STRING => Ok(Amf3Value::String(self.read_utf8_vr()?)),
            m @ (MARKER_XML_DOC | MARKER_XML | MARKER_BYTE_ARRAY) => self.decode_xml_or_byte_array(m),
            MARKER_DATE => self.decode_date(),
            MARKER_ARRAY => self.decode_array(depth),
            MARKER_OBJECT => self.decode_object(depth),
            marker => Err(Amf3Error::UnsupportedMarker { marker, offset }),
        }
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
        Amf3Value::Double(d) if d.is_finite() && d.fract() == 0.0 && d.abs() > (MAX_SAFE_F64_INT as f64) => {
            hazards.push(LuaClientHazard::UnsafeLargeFloatInteger);
        }
        Amf3Value::Array { assoc, dense } => {
            for (_, v) in assoc {
                audit_inner(v, hazards);
            }
            for (idx0, item) in dense.iter().enumerate() {
                if matches!(item, Amf3Value::Null | Amf3Value::Undefined) {
                    hazards.push(LuaClientHazard::DenseArrayNilHole { lua_index: idx0 + 1 });
                }
                audit_inner(item, hazards);
            }
        }
        Amf3Value::Object { sealed, dynamic_members, externalizable, .. } => {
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
