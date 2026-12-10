//! Deterministic RFC 8259 JSON AST backed by `serde` + `serde_json` (`BTreeMap` canonical key order).

use std::collections::BTreeMap;
use std::fmt;

use serde::de::{self, MapAccess, SeqAccess, Visitor};
use serde::{Deserialize, Deserializer, Serialize, Serializer};

use crate::error::{PlayerError, Result};

#[derive(Clone, Debug, PartialEq)]
pub enum JsonValue {
    Null,
    Bool(bool),
    Int(i64),
    UInt(u64),
    Float(f64),
    Str(String),
    Array(Vec<JsonValue>),
    Object(BTreeMap<String, JsonValue>),
}

macro_rules! jobj {
    ($($k:expr => $v:expr),* $(,)?) => {{
        #[allow(unused_mut)]
        let mut m = ::std::collections::BTreeMap::<String, $crate::json::JsonValue>::new();
        $(m.insert(($k).into(), $crate::json::JsonValue::from($v));)*
        $crate::json::JsonValue::Object(m)
    }};
}
pub(crate) use jobj;

impl Serialize for JsonValue {
    fn serialize<S: Serializer>(&self, serializer: S) -> std::result::Result<S::Ok, S::Error> {
        match self {
            Self::Null => serializer.serialize_unit(),
            Self::Bool(b) => serializer.serialize_bool(*b),
            Self::Int(n) => serializer.serialize_i64(*n),
            Self::UInt(n) => serializer.serialize_u64(*n),
            Self::Float(f) => {
                if f.is_finite() {
                    serializer.serialize_f64(*f)
                } else {
                    serializer.serialize_unit()
                }
            }
            Self::Str(s) => serializer.serialize_str(s),
            Self::Array(a) => a.serialize(serializer),
            Self::Object(m) => m.serialize(serializer),
        }
    }
}

struct JsonValueVisitor;

impl<'de> Visitor<'de> for JsonValueVisitor {
    type Value = JsonValue;

    fn expecting(&self, formatter: &mut fmt::Formatter<'_>) -> fmt::Result {
        formatter.write_str("any valid JSON value")
    }

    #[inline]
    fn visit_bool<E>(self, value: bool) -> std::result::Result<JsonValue, E> {
        Ok(JsonValue::Bool(value))
    }

    #[inline]
    fn visit_i64<E>(self, value: i64) -> std::result::Result<JsonValue, E> {
        if value >= 0 {
            Ok(JsonValue::UInt(value as u64))
        } else {
            Ok(JsonValue::Int(value))
        }
    }

    #[inline]
    fn visit_u64<E>(self, value: u64) -> std::result::Result<JsonValue, E> {
        Ok(JsonValue::UInt(value))
    }

    #[inline]
    fn visit_f64<E>(self, value: f64) -> std::result::Result<JsonValue, E> {
        Ok(JsonValue::Float(value))
    }

    #[inline]
    fn visit_str<E: de::Error>(self, value: &str) -> std::result::Result<JsonValue, E> {
        Ok(JsonValue::Str(value.to_owned()))
    }

    #[inline]
    fn visit_string<E>(self, value: String) -> std::result::Result<JsonValue, E> {
        Ok(JsonValue::Str(value))
    }

    #[inline]
    fn visit_none<E>(self) -> std::result::Result<JsonValue, E> {
        Ok(JsonValue::Null)
    }

    #[inline]
    fn visit_some<D: Deserializer<'de>>(
        self,
        deserializer: D,
    ) -> std::result::Result<JsonValue, D::Error> {
        Deserialize::deserialize(deserializer)
    }

    #[inline]
    fn visit_unit<E>(self) -> std::result::Result<JsonValue, E> {
        Ok(JsonValue::Null)
    }

    fn visit_seq<A: SeqAccess<'de>>(self, mut seq: A) -> std::result::Result<JsonValue, A::Error> {
        let mut vec = Vec::with_capacity(seq.size_hint().unwrap_or(0).min(4096));
        while let Some(elem) = seq.next_element()? {
            vec.push(elem);
        }
        Ok(JsonValue::Array(vec))
    }

    fn visit_map<A: MapAccess<'de>>(self, mut map: A) -> std::result::Result<JsonValue, A::Error> {
        let mut obj = BTreeMap::new();
        while let Some((key, value)) = map.next_entry::<String, JsonValue>()? {
            obj.insert(key, value);
        }
        Ok(JsonValue::Object(obj))
    }
}

impl<'de> Deserialize<'de> for JsonValue {
    #[inline]
    fn deserialize<D: Deserializer<'de>>(deserializer: D) -> std::result::Result<Self, D::Error> {
        deserializer.deserialize_any(JsonValueVisitor)
    }
}

impl JsonValue {
    pub fn empty_object() -> Self {
        Self::Object(BTreeMap::new())
    }
    pub fn empty_array() -> Self {
        Self::Array(Vec::new())
    }

    pub fn parse(input: &str) -> Result<Self> {
        serde_json::from_str::<Self>(input).map_err(|e| PlayerError::Json(e.to_string()))
    }

    pub fn to_json_string(&self) -> String {
        serde_json::to_string(self).unwrap_or_else(|_| "null".into())
    }

    pub fn to_json_pretty(&self) -> String {
        let mut s = serde_json::to_string_pretty(self).unwrap_or_else(|_| "null".into());
        s.push('\n');
        s
    }

    pub fn as_bool(&self) -> Option<bool> {
        if let Self::Bool(b) = self {
            Some(*b)
        } else {
            None
        }
    }
    pub fn as_str(&self) -> Option<&str> {
        if let Self::Str(s) = self {
            Some(s)
        } else {
            None
        }
    }
    pub fn as_array(&self) -> Option<&[Self]> {
        if let Self::Array(a) = self {
            Some(a)
        } else {
            None
        }
    }
    pub fn as_object(&self) -> Option<&BTreeMap<String, Self>> {
        if let Self::Object(m) = self {
            Some(m)
        } else {
            None
        }
    }
    pub fn as_object_mut(&mut self) -> Option<&mut BTreeMap<String, Self>> {
        if let Self::Object(m) = self {
            Some(m)
        } else {
            None
        }
    }
    pub fn get(&self, key: &str) -> Option<&Self> {
        self.as_object()?.get(key)
    }

    pub fn as_u64(&self) -> Option<u64> {
        match self {
            Self::UInt(n) => Some(*n),
            Self::Int(n) if *n >= 0 => Some(*n as u64),
            _ => None,
        }
    }

    pub fn as_i64(&self) -> Option<i64> {
        match self {
            Self::Int(n) => Some(*n),
            Self::UInt(n) => i64::try_from(*n).ok(),
            _ => None,
        }
    }

    pub fn as_f64(&self) -> Option<f64> {
        match self {
            Self::Float(f) => Some(*f),
            Self::Int(n) => Some(*n as f64),
            Self::UInt(n) => Some(*n as f64),
            _ => None,
        }
    }
}

macro_rules! impl_json_from {
    ($($t:ty => $e:expr),* $(,)?) => {
        $(impl From<$t> for JsonValue { fn from(v: $t) -> Self { ($e)(v) } })*
    };
}

impl_json_from! {
    bool => Self::Bool,
    u8 => |v| Self::UInt(u64::from(v)),
    u16 => |v| Self::UInt(u64::from(v)),
    u32 => |v| Self::UInt(u64::from(v)),
    u64 => Self::UInt,
    i32 => |v| Self::Int(i64::from(v)),
    i64 => Self::Int,
    f64 => Self::Float,
    &str => |v: &str| Self::Str(v.to_string()),
    String => Self::Str,
}

pub struct JsonObjReader<'a> {
    map: &'a BTreeMap<String, JsonValue>,
}

impl<'a> JsonObjReader<'a> {
    pub fn new(val: &'a JsonValue, ctx: &str) -> Result<Self> {
        val.as_object()
            .map(|map| Self { map })
            .ok_or_else(|| PlayerError::Json(format!("expected JSON object for {ctx}")))
    }

    pub fn raw(&self) -> &'a BTreeMap<String, JsonValue> {
        self.map
    }

    fn opt_map<T>(
        &self,
        key: &str,
        ty: &str,
        f: impl FnOnce(&'a JsonValue) -> Option<T>,
    ) -> Result<Option<T>> {
        match self.map.get(key) {
            None | Some(JsonValue::Null) => Ok(None),
            Some(v) => f(v)
                .map(Some)
                .ok_or_else(|| PlayerError::Json(format!("field '{key}' must be {ty}"))),
        }
    }

    pub fn req_val(&self, key: &str) -> Result<&'a JsonValue> {
        self.map
            .get(key)
            .ok_or_else(|| PlayerError::Json(format!("missing required field '{key}'")))
    }

    pub fn req_str(&self, key: &str) -> Result<String> {
        self.map
            .get(key)
            .and_then(JsonValue::as_str)
            .map(ToOwned::to_owned)
            .ok_or_else(|| PlayerError::Json(format!("missing or non-string field '{key}'")))
    }

    pub fn opt_str(&self, key: &str) -> Result<Option<String>> {
        self.opt_map(key, "string or null", |v| v.as_str().map(ToOwned::to_owned))
    }

    pub fn req_u64(&self, key: &str) -> Result<u64> {
        self.map
            .get(key)
            .and_then(JsonValue::as_u64)
            .ok_or_else(|| PlayerError::Json(format!("missing or non-u64 field '{key}'")))
    }

    pub fn opt_u64(&self, key: &str, default: u64) -> Result<u64> {
        Ok(self
            .opt_map(key, "u64", JsonValue::as_u64)?
            .unwrap_or(default))
    }

    pub fn opt_u64_nullable(&self, key: &str) -> Result<Option<u64>> {
        self.opt_map(key, "u64 or null", JsonValue::as_u64)
    }

    pub fn req_u32(&self, key: &str) -> Result<u32> {
        u32::try_from(self.req_u64(key)?)
            .map_err(|_| PlayerError::Json(format!("field '{key}' overflows u32")))
    }

    pub fn opt_u32(&self, key: &str, default: u32) -> Result<u32> {
        u32::try_from(self.opt_u64(key, u64::from(default))?)
            .map_err(|_| PlayerError::Json(format!("field '{key}' overflows u32")))
    }

    pub fn opt_u8(&self, key: &str, default: u8) -> Result<u8> {
        u8::try_from(self.opt_u64(key, u64::from(default))?)
            .map_err(|_| PlayerError::Json(format!("field '{key}' overflows u8")))
    }

    pub fn opt_i64(&self, key: &str, default: i64) -> Result<i64> {
        Ok(self
            .opt_map(key, "i64", JsonValue::as_i64)?
            .unwrap_or(default))
    }

    pub fn opt_i32(&self, key: &str, default: i32) -> Result<i32> {
        i32::try_from(self.opt_i64(key, i64::from(default))?)
            .map_err(|_| PlayerError::Json(format!("field '{key}' overflows i32")))
    }

    pub fn opt_bool(&self, key: &str, default: bool) -> Result<bool> {
        Ok(self
            .opt_map(key, "bool", JsonValue::as_bool)?
            .unwrap_or(default))
    }

    pub fn opt_obj(&self, key: &str) -> Result<Option<&'a BTreeMap<String, JsonValue>>> {
        self.opt_map(key, "object", JsonValue::as_object)
    }

    pub fn opt_arr(&self, key: &str) -> Result<Option<&'a [JsonValue]>> {
        self.opt_map(key, "array", JsonValue::as_array)
    }
}
