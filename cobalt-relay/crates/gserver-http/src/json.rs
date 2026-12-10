//! RFC 8259 JSON value wrapper with direct `serde::Serialize` / `serde::Deserialize` support.

use std::collections::HashMap;
use std::fmt;

use serde::de::{self, MapAccess, SeqAccess, Visitor};
use serde::ser::{Serialize, SerializeMap, SerializeSeq, Serializer};
use serde::{Deserialize, Deserializer};

const LINEAR_DEDUP_THRESHOLD: usize = 16;

#[derive(Clone, Copy, Debug, PartialEq)]
pub enum JsonNumber {
    Int(i64),
    Uint(u64),
    Float(f64),
}

impl JsonNumber {
    pub fn as_i64(&self) -> Option<i64> {
        match *self {
            Self::Int(v) => Some(v),
            Self::Uint(v) => i64::try_from(v).ok(),
            Self::Float(v)
                if v.is_finite()
                    && v.fract() == 0.0
                    && v >= (i64::MIN as f64)
                    && v < (i64::MAX as f64) =>
            {
                Some(v as i64)
            }
            Self::Float(_) => None,
        }
    }

    pub fn as_u64(&self) -> Option<u64> {
        match *self {
            Self::Int(v) => u64::try_from(v).ok(),
            Self::Uint(v) => Some(v),
            Self::Float(v)
                if v.is_finite() && v.fract() == 0.0 && v >= 0.0 && v < (u64::MAX as f64) =>
            {
                Some(v as u64)
            }
            Self::Float(_) => None,
        }
    }

    pub fn as_f64(&self) -> f64 {
        match *self {
            Self::Int(v) => v as f64,
            Self::Uint(v) => v as f64,
            Self::Float(v) => v,
        }
    }
}

impl Serialize for JsonNumber {
    fn serialize<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        match *self {
            Self::Int(v) => serializer.serialize_i64(v),
            Self::Uint(v) => serializer.serialize_u64(v),
            Self::Float(v) => {
                if v.is_finite() {
                    serializer.serialize_f64(v)
                } else {
                    serializer.serialize_none()
                }
            }
        }
    }
}

#[derive(Clone, Debug, Default, PartialEq)]
pub struct JsonObject {
    entries: Vec<(String, JsonValue)>,
}

impl JsonObject {
    pub fn new() -> Self {
        Self {
            entries: Vec::new(),
        }
    }

    pub fn with_capacity(cap: usize) -> Self {
        Self {
            entries: Vec::with_capacity(cap),
        }
    }

    pub(crate) fn from_unique_entries(entries: Vec<(String, JsonValue)>) -> Self {
        #[cfg(debug_assertions)]
        {
            for i in 0..entries.len() {
                for j in (i + 1)..entries.len() {
                    debug_assert_ne!(
                        entries[i].0, entries[j].0,
                        "duplicate key {:?} in jobj! literal",
                        entries[i].0
                    );
                }
            }
        }
        Self { entries }
    }

    pub(crate) fn into_entries(self) -> Vec<(String, JsonValue)> {
        self.entries
    }

    pub fn insert(&mut self, key: impl Into<String>, value: impl Into<JsonValue>) {
        let (key, value) = (key.into(), value.into());
        if let Some((_, existing)) = self.entries.iter_mut().find(|(k, _)| *k == key) {
            *existing = value;
        } else {
            self.entries.push((key, value));
        }
    }

    pub fn get(&self, key: &str) -> Option<&JsonValue> {
        self.entries
            .iter()
            .rev()
            .find(|(k, _)| k == key)
            .map(|(_, v)| v)
    }

    pub fn get_str(&self, key: &str) -> Option<&str> {
        self.get(key).and_then(JsonValue::as_str)
    }

    pub fn get_i64(&self, key: &str) -> Option<i64> {
        self.get(key).and_then(JsonValue::as_i64)
    }

    pub fn get_array(&self, key: &str) -> Option<&[JsonValue]> {
        self.get(key).and_then(JsonValue::as_array)
    }

    pub fn get_object(&self, key: &str) -> Option<&JsonObject> {
        self.get(key).and_then(JsonValue::as_object)
    }

    pub fn contains_key(&self, key: &str) -> bool {
        self.entries.iter().any(|(k, _)| k == key)
    }

    pub fn len(&self) -> usize {
        self.entries.len()
    }

    pub fn is_empty(&self) -> bool {
        self.entries.is_empty()
    }

    pub fn iter(&self) -> std::slice::Iter<'_, (String, JsonValue)> {
        self.entries.iter()
    }
}

impl Serialize for JsonObject {
    fn serialize<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        let mut map = serializer.serialize_map(Some(self.entries.len()))?;
        for (k, v) in &self.entries {
            map.serialize_entry(k, v)?;
        }
        map.end()
    }
}

macro_rules! jobj {
    () => {
        $crate::json::JsonValue::Object($crate::json::JsonObject::new())
    };
    ($($k:expr => $v:expr),+ $(,)?) => {{
        $crate::json::JsonValue::Object($crate::json::JsonObject::from_unique_entries(vec![
            $((
                ::std::convert::Into::<String>::into($k),
                ::std::convert::Into::<$crate::json::JsonValue>::into($v),
            )),+
        ]))
    }};
}
pub(crate) use jobj;

#[derive(Clone, Debug, PartialEq)]
pub enum JsonValue {
    Null,
    Bool(bool),
    Number(JsonNumber),
    String(String),
    Array(Vec<JsonValue>),
    Object(JsonObject),
}

impl JsonValue {
    pub fn object() -> Self {
        Self::Object(JsonObject::new())
    }

    pub fn array() -> Self {
        Self::Array(Vec::new())
    }

    pub fn is_null(&self) -> bool {
        matches!(self, Self::Null)
    }

    pub fn as_bool(&self) -> Option<bool> {
        if let Self::Bool(b) = self {
            Some(*b)
        } else {
            None
        }
    }

    pub fn as_i64(&self) -> Option<i64> {
        if let Self::Number(n) = self {
            n.as_i64()
        } else {
            None
        }
    }

    pub fn as_u64(&self) -> Option<u64> {
        if let Self::Number(n) = self {
            n.as_u64()
        } else {
            None
        }
    }

    pub fn as_f64(&self) -> Option<f64> {
        if let Self::Number(n) = self {
            Some(n.as_f64())
        } else {
            None
        }
    }

    pub fn as_str(&self) -> Option<&str> {
        if let Self::String(s) = self {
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

    pub fn as_object(&self) -> Option<&JsonObject> {
        if let Self::Object(o) = self {
            Some(o)
        } else {
            None
        }
    }

    pub fn get(&self, key: &str) -> Option<&Self> {
        self.as_object()?.get(key)
    }

    pub fn as_scalar_string(&self) -> Option<String> {
        match self {
            Self::String(s) => Some(s.clone()),
            Self::Number(JsonNumber::Int(n)) => Some(n.to_string()),
            Self::Number(JsonNumber::Uint(n)) => Some(n.to_string()),
            Self::Number(JsonNumber::Float(n)) => Some(n.to_string()),
            Self::Bool(b) => Some(b.to_string()),
            _ => None,
        }
    }

    pub(crate) fn into_scalar_string(self) -> Option<String> {
        match self {
            Self::String(s) => Some(s),
            Self::Number(JsonNumber::Int(n)) => Some(n.to_string()),
            Self::Number(JsonNumber::Uint(n)) => Some(n.to_string()),
            Self::Number(JsonNumber::Float(n)) => Some(n.to_string()),
            Self::Bool(b) => Some(b.to_string()),
            _ => None,
        }
    }

    pub fn to_json_string(&self) -> String {
        serde_json::to_string(self).unwrap_or_else(|_| "null".into())
    }

    pub(crate) fn to_json_vec(&self) -> Vec<u8> {
        serde_json::to_vec(self).unwrap_or_else(|_| b"null".to_vec())
    }
}

impl Serialize for JsonValue {
    fn serialize<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        match self {
            Self::Null => serializer.serialize_none(),
            Self::Bool(b) => serializer.serialize_bool(*b),
            Self::Number(n) => n.serialize(serializer),
            Self::String(s) => serializer.serialize_str(s),
            Self::Array(arr) => {
                let mut seq = serializer.serialize_seq(Some(arr.len()))?;
                for item in arr {
                    seq.serialize_element(item)?;
                }
                seq.end()
            }
            Self::Object(obj) => obj.serialize(serializer),
        }
    }
}

struct JsonValueVisitor;

impl<'de> Visitor<'de> for JsonValueVisitor {
    type Value = JsonValue;

    fn expecting(&self, formatter: &mut fmt::Formatter<'_>) -> fmt::Result {
        formatter.write_str("any valid RFC 8259 JSON value")
    }

    fn visit_bool<E>(self, v: bool) -> Result<Self::Value, E> {
        Ok(JsonValue::Bool(v))
    }

    fn visit_i64<E>(self, v: i64) -> Result<Self::Value, E> {
        Ok(JsonValue::Number(JsonNumber::Int(v)))
    }

    fn visit_u64<E>(self, v: u64) -> Result<Self::Value, E> {
        match i64::try_from(v) {
            Ok(i) => Ok(JsonValue::Number(JsonNumber::Int(i))),
            Err(_) => Ok(JsonValue::Number(JsonNumber::Uint(v))),
        }
    }

    fn visit_f64<E>(self, v: f64) -> Result<Self::Value, E> {
        Ok(JsonValue::Number(JsonNumber::Float(v)))
    }

    fn visit_str<E: de::Error>(self, v: &str) -> Result<Self::Value, E> {
        Ok(JsonValue::String(v.to_owned()))
    }

    fn visit_string<E>(self, v: String) -> Result<Self::Value, E> {
        Ok(JsonValue::String(v))
    }

    fn visit_none<E>(self) -> Result<Self::Value, E> {
        Ok(JsonValue::Null)
    }

    fn visit_unit<E>(self) -> Result<Self::Value, E> {
        Ok(JsonValue::Null)
    }

    fn visit_seq<A: SeqAccess<'de>>(self, mut access: A) -> Result<Self::Value, A::Error> {
        let mut arr = Vec::with_capacity(access.size_hint().unwrap_or(0).min(4096));
        while let Some(elem) = access.next_element()? {
            arr.push(elem);
        }
        Ok(JsonValue::Array(arr))
    }

    fn visit_map<M: MapAccess<'de>>(self, mut access: M) -> Result<Self::Value, M::Error> {
        let mut entries: Vec<(String, JsonValue)> =
            Vec::with_capacity(access.size_hint().unwrap_or(0).min(1024));
        let mut index_by_key: Option<HashMap<String, usize>> = None;

        while let Some((key, value)) = access.next_entry::<String, JsonValue>()? {
            if let Some(ref mut idx_map) = index_by_key {
                if let Some(&existing_idx) = idx_map.get(&key) {
                    entries[existing_idx].1 = value;
                } else {
                    let idx = entries.len();
                    idx_map.insert(key.clone(), idx);
                    entries.push((key, value));
                }
            } else if let Some((_, existing_val)) = entries.iter_mut().find(|(k, _)| *k == key) {
                *existing_val = value;
            } else {
                entries.push((key, value));
                if entries.len() > LINEAR_DEDUP_THRESHOLD {
                    let mut map = HashMap::with_capacity(entries.len() * 2);
                    for (i, (k, _)) in entries.iter().enumerate() {
                        map.insert(k.clone(), i);
                    }
                    index_by_key = Some(map);
                }
            }
        }

        Ok(JsonValue::Object(JsonObject { entries }))
    }
}

impl<'de> Deserialize<'de> for JsonValue {
    fn deserialize<D: Deserializer<'de>>(deserializer: D) -> Result<Self, D::Error> {
        deserializer.deserialize_any(JsonValueVisitor)
    }
}

macro_rules! impl_from_json {
    ($($t:ty => $e:expr),* $(,)?) => {
        $(impl From<$t> for JsonValue { fn from(v: $t) -> Self { ($e)(v) } })*
    };
}

impl_from_json! {
    bool => Self::Bool,
    i32 => |v| Self::Number(JsonNumber::Int(i64::from(v))),
    i64 => |v| Self::Number(JsonNumber::Int(v)),
    u16 => |v| Self::Number(JsonNumber::Uint(u64::from(v))),
    u32 => |v| Self::Number(JsonNumber::Uint(u64::from(v))),
    u64 => |v| Self::Number(JsonNumber::Uint(v)),
    usize => |v| Self::Number(JsonNumber::Uint(v as u64)),
    f64 => |v| Self::Number(JsonNumber::Float(v)),
    &str => |v: &str| Self::String(v.to_string()),
    String => Self::String,
    Vec<JsonValue> => Self::Array,
    JsonObject => Self::Object,
}

impl fmt::Display for JsonValue {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.to_json_string())
    }
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct JsonParseError {
    pub offset: usize,
    pub message: String,
}

impl fmt::Display for JsonParseError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(
            f,
            "JSON parse error at byte {}: {}",
            self.offset, self.message
        )
    }
}

impl std::error::Error for JsonParseError {}

pub fn parse_json(input: &str) -> Result<JsonValue, JsonParseError> {
    serde_json::from_str::<JsonValue>(input).map_err(|e| JsonParseError {
        offset: e.column(),
        message: e.to_string(),
    })
}
