//! RFC 8259 JSON value wrapper backed directly by `serde_json`.

use std::fmt;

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
            Self::Float(v) if v.is_finite() && v.fract() == 0.0 && v >= (i64::MIN as f64) && v < (i64::MAX as f64) => Some(v as i64),
            Self::Float(_) => None,
        }
    }

    pub fn as_u64(&self) -> Option<u64> {
        match *self {
            Self::Int(v) => u64::try_from(v).ok(),
            Self::Uint(v) => Some(v),
            Self::Float(v) if v.is_finite() && v.fract() == 0.0 && v >= 0.0 && v < (u64::MAX as f64) => Some(v as u64),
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

#[derive(Clone, Debug, Default, PartialEq)]
pub struct JsonObject {
    entries: Vec<(String, JsonValue)>,
}

impl JsonObject {
    pub fn new() -> Self { Self { entries: Vec::new() } }
    pub fn with_capacity(cap: usize) -> Self { Self { entries: Vec::with_capacity(cap) } }

    pub fn insert(&mut self, key: impl Into<String>, value: impl Into<JsonValue>) {
        let (key, value) = (key.into(), value.into());
        if let Some((_, existing)) = self.entries.iter_mut().find(|(k, _)| *k == key) {
            *existing = value;
        } else {
            self.entries.push((key, value));
        }
    }

    pub fn get(&self, key: &str) -> Option<&JsonValue> {
        self.entries.iter().rev().find(|(k, _)| k == key).map(|(_, v)| v)
    }

    pub fn get_str(&self, key: &str) -> Option<&str> { self.get(key).and_then(JsonValue::as_str) }
    pub fn get_i64(&self, key: &str) -> Option<i64> { self.get(key).and_then(JsonValue::as_i64) }
    pub fn get_array(&self, key: &str) -> Option<&[JsonValue]> { self.get(key).and_then(JsonValue::as_array) }
    pub fn get_object(&self, key: &str) -> Option<&JsonObject> { self.get(key).and_then(JsonValue::as_object) }
    pub fn contains_key(&self, key: &str) -> bool { self.entries.iter().any(|(k, _)| k == key) }
    pub fn len(&self) -> usize { self.entries.len() }
    pub fn is_empty(&self) -> bool { self.entries.is_empty() }
    pub fn iter(&self) -> std::slice::Iter<'_, (String, JsonValue)> { self.entries.iter() }
}

macro_rules! jobj {
    ($($k:expr => $v:expr),* $(,)?) => {{
        #[allow(unused_mut)]
        let mut o = $crate::json::JsonObject::new();
        $(o.insert($k, $v);)*
        $crate::json::JsonValue::Object(o)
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
    pub fn object() -> Self { Self::Object(JsonObject::new()) }
    pub fn array() -> Self { Self::Array(Vec::new()) }
    pub fn is_null(&self) -> bool { matches!(self, Self::Null) }
    pub fn as_bool(&self) -> Option<bool> { if let Self::Bool(b) = self { Some(*b) } else { None } }
    pub fn as_i64(&self) -> Option<i64> { if let Self::Number(n) = self { n.as_i64() } else { None } }
    pub fn as_u64(&self) -> Option<u64> { if let Self::Number(n) = self { n.as_u64() } else { None } }
    pub fn as_f64(&self) -> Option<f64> { if let Self::Number(n) = self { Some(n.as_f64()) } else { None } }
    pub fn as_str(&self) -> Option<&str> { if let Self::String(s) = self { Some(s) } else { None } }
    pub fn as_array(&self) -> Option<&[Self]> { if let Self::Array(a) = self { Some(a) } else { None } }
    pub fn as_object(&self) -> Option<&JsonObject> { if let Self::Object(o) = self { Some(o) } else { None } }
    pub fn get(&self, key: &str) -> Option<&Self> { self.as_object()?.get(key) }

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

    pub fn to_json_string(&self) -> String {
        serde_json::to_string(&self.to_serde_value()).unwrap_or_else(|_| "null".into())
    }

    fn to_serde_value(&self) -> serde_json::Value {
        match self {
            Self::Null => serde_json::Value::Null,
            Self::Bool(b) => serde_json::Value::Bool(*b),
            Self::Number(JsonNumber::Int(n)) => serde_json::Value::Number((*n).into()),
            Self::Number(JsonNumber::Uint(n)) => serde_json::Value::Number((*n).into()),
            Self::Number(JsonNumber::Float(f)) => serde_json::Number::from_f64(*f).map_or(serde_json::Value::Null, serde_json::Value::Number),
            Self::String(s) => serde_json::Value::String(s.clone()),
            Self::Array(arr) => serde_json::Value::Array(arr.iter().map(Self::to_serde_value).collect()),
            Self::Object(obj) => serde_json::Value::Object(obj.iter().map(|(k, v)| (k.clone(), v.to_serde_value())).collect()),
        }
    }

    fn from_serde_value(val: serde_json::Value) -> Self {
        match val {
            serde_json::Value::Null => Self::Null,
            serde_json::Value::Bool(b) => Self::Bool(b),
            serde_json::Value::Number(n) => Self::Number(
                n.as_i64().map(JsonNumber::Int)
                    .or_else(|| n.as_u64().map(JsonNumber::Uint))
                    .unwrap_or_else(|| JsonNumber::Float(n.as_f64().unwrap_or(0.0))),
            ),
            serde_json::Value::String(s) => Self::String(s),
            serde_json::Value::Array(arr) => Self::Array(arr.into_iter().map(Self::from_serde_value).collect()),
            serde_json::Value::Object(map) => {
                let mut obj = JsonObject::with_capacity(map.len());
                for (k, v) in map { obj.insert(k, Self::from_serde_value(v)); }
                Self::Object(obj)
            }
        }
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
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result { f.write_str(&self.to_json_string()) }
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct JsonParseError {
    pub offset: usize,
    pub message: String,
}

impl fmt::Display for JsonParseError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "JSON parse error at byte {}: {}", self.offset, self.message)
    }
}

impl std::error::Error for JsonParseError {}

pub fn parse_json(input: &str) -> Result<JsonValue, JsonParseError> {
    serde_json::from_str::<serde_json::Value>(input)
        .map(JsonValue::from_serde_value)
        .map_err(|e| JsonParseError { offset: e.column(), message: e.to_string() })
}
