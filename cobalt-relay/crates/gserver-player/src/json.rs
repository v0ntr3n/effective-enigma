//! Deterministic RFC 8259 JSON AST backed by `serde_json`.
//!
//! Uses `BTreeMap` for objects so serialized snapshots, Turso rows, and WAL entries have
//! canonical key ordering across runs and platforms.

use std::collections::BTreeMap;

use crate::error::{PlayerError, Result};

/// Deterministic RFC 8259 JSON value AST.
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

impl JsonValue {
    pub fn empty_object() -> Self {
        JsonValue::Object(BTreeMap::new())
    }

    pub fn empty_array() -> Self {
        JsonValue::Array(Vec::new())
    }

    pub fn parse(input: &str) -> Result<Self> {
        let val: serde_json::Value =
            serde_json::from_str(input).map_err(|e| PlayerError::Json(e.to_string()))?;
        Ok(Self::from_serde_value(val))
    }

    pub fn to_json_string(&self) -> String {
        serde_json::to_string(&self.to_serde_value()).unwrap_or_else(|_| "null".to_string())
    }

    pub fn to_json_pretty(&self) -> String {
        let mut s = serde_json::to_string_pretty(&self.to_serde_value())
            .unwrap_or_else(|_| "null".to_string());
        s.push('\n');
        s
    }

    pub fn as_bool(&self) -> Option<bool> {
        match self {
            JsonValue::Bool(b) => Some(*b),
            _ => None,
        }
    }

    pub fn as_u64(&self) -> Option<u64> {
        match self {
            JsonValue::UInt(n) => Some(*n),
            JsonValue::Int(n) if *n >= 0 => Some(*n as u64),
            _ => None,
        }
    }

    pub fn as_i64(&self) -> Option<i64> {
        match self {
            JsonValue::Int(n) => Some(*n),
            JsonValue::UInt(n) => i64::try_from(*n).ok(),
            _ => None,
        }
    }

    pub fn as_f64(&self) -> Option<f64> {
        match self {
            JsonValue::Float(f) => Some(*f),
            JsonValue::Int(n) => Some(*n as f64),
            JsonValue::UInt(n) => Some(*n as f64),
            _ => None,
        }
    }

    pub fn as_str(&self) -> Option<&str> {
        match self {
            JsonValue::Str(s) => Some(s.as_str()),
            _ => None,
        }
    }

    pub fn as_array(&self) -> Option<&[JsonValue]> {
        match self {
            JsonValue::Array(arr) => Some(arr.as_slice()),
            _ => None,
        }
    }

    pub fn as_object(&self) -> Option<&BTreeMap<String, JsonValue>> {
        match self {
            JsonValue::Object(map) => Some(map),
            _ => None,
        }
    }

    pub fn as_object_mut(&mut self) -> Option<&mut BTreeMap<String, JsonValue>> {
        match self {
            JsonValue::Object(map) => Some(map),
            _ => None,
        }
    }

    pub fn get(&self, key: &str) -> Option<&JsonValue> {
        self.as_object()?.get(key)
    }

    fn to_serde_value(&self) -> serde_json::Value {
        match self {
            JsonValue::Null => serde_json::Value::Null,
            JsonValue::Bool(b) => serde_json::Value::Bool(*b),
            JsonValue::Int(n) => serde_json::Value::Number((*n).into()),
            JsonValue::UInt(n) => serde_json::Value::Number((*n).into()),
            JsonValue::Float(f) => serde_json::Number::from_f64(*f)
                .map(serde_json::Value::Number)
                .unwrap_or(serde_json::Value::Null),
            JsonValue::Str(s) => serde_json::Value::String(s.clone()),
            JsonValue::Array(arr) => {
                serde_json::Value::Array(arr.iter().map(Self::to_serde_value).collect())
            }
            JsonValue::Object(map) => {
                let mut m = serde_json::Map::with_capacity(map.len());
                for (k, v) in map {
                    m.insert(k.clone(), v.to_serde_value());
                }
                serde_json::Value::Object(m)
            }
        }
    }

    fn from_serde_value(val: serde_json::Value) -> Self {
        match val {
            serde_json::Value::Null => JsonValue::Null,
            serde_json::Value::Bool(b) => JsonValue::Bool(b),
            serde_json::Value::Number(n) => {
                if let Some(u) = n.as_u64() {
                    JsonValue::UInt(u)
                } else if let Some(i) = n.as_i64() {
                    JsonValue::Int(i)
                } else {
                    JsonValue::Float(n.as_f64().unwrap_or(0.0))
                }
            }
            serde_json::Value::String(s) => JsonValue::Str(s),
            serde_json::Value::Array(arr) => {
                JsonValue::Array(arr.into_iter().map(Self::from_serde_value).collect())
            }
            serde_json::Value::Object(map) => {
                let mut out = BTreeMap::new();
                for (k, v) in map {
                    out.insert(k, Self::from_serde_value(v));
                }
                JsonValue::Object(out)
            }
        }
    }
}

impl From<bool> for JsonValue {
    fn from(v: bool) -> Self {
        JsonValue::Bool(v)
    }
}
impl From<u8> for JsonValue {
    fn from(v: u8) -> Self {
        JsonValue::UInt(u64::from(v))
    }
}
impl From<u16> for JsonValue {
    fn from(v: u16) -> Self {
        JsonValue::UInt(u64::from(v))
    }
}
impl From<u32> for JsonValue {
    fn from(v: u32) -> Self {
        JsonValue::UInt(u64::from(v))
    }
}
impl From<u64> for JsonValue {
    fn from(v: u64) -> Self {
        JsonValue::UInt(v)
    }
}
impl From<i32> for JsonValue {
    fn from(v: i32) -> Self {
        JsonValue::Int(i64::from(v))
    }
}
impl From<i64> for JsonValue {
    fn from(v: i64) -> Self {
        JsonValue::Int(v)
    }
}
impl From<f64> for JsonValue {
    fn from(v: f64) -> Self {
        JsonValue::Float(v)
    }
}
impl From<&str> for JsonValue {
    fn from(v: &str) -> Self {
        JsonValue::Str(v.to_string())
    }
}
impl From<String> for JsonValue {
    fn from(v: String) -> Self {
        JsonValue::Str(v)
    }
}

/// Typed extraction helpers for JSON objects.
pub struct JsonObjReader<'a> {
    map: &'a BTreeMap<String, JsonValue>,
}

impl<'a> JsonObjReader<'a> {
    pub fn new(val: &'a JsonValue, ctx: &str) -> Result<Self> {
        let map = val
            .as_object()
            .ok_or_else(|| PlayerError::Json(format!("expected JSON object for {ctx}")))?;
        Ok(Self { map })
    }

    pub fn raw(&self) -> &'a BTreeMap<String, JsonValue> {
        self.map
    }

    pub fn req_str(&self, key: &str) -> Result<String> {
        self.map
            .get(key)
            .and_then(|v| v.as_str())
            .map(ToOwned::to_owned)
            .ok_or_else(|| PlayerError::Json(format!("missing or non-string field '{key}'")))
    }

    pub fn opt_str(&self, key: &str) -> Result<Option<String>> {
        match self.map.get(key) {
            None | Some(JsonValue::Null) => Ok(None),
            Some(v) => v
                .as_str()
                .map(|s| Some(s.to_string()))
                .ok_or_else(|| PlayerError::Json(format!("field '{key}' must be string or null"))),
        }
    }

    pub fn req_u64(&self, key: &str) -> Result<u64> {
        self.map
            .get(key)
            .and_then(|v| v.as_u64())
            .ok_or_else(|| PlayerError::Json(format!("missing or non-u64 field '{key}'")))
    }

    pub fn opt_u64(&self, key: &str, default: u64) -> Result<u64> {
        match self.map.get(key) {
            None | Some(JsonValue::Null) => Ok(default),
            Some(v) => v
                .as_u64()
                .ok_or_else(|| PlayerError::Json(format!("field '{key}' must be u64"))),
        }
    }

    pub fn opt_u64_nullable(&self, key: &str) -> Result<Option<u64>> {
        match self.map.get(key) {
            None | Some(JsonValue::Null) => Ok(None),
            Some(v) => v
                .as_u64()
                .map(Some)
                .ok_or_else(|| PlayerError::Json(format!("field '{key}' must be u64 or null"))),
        }
    }

    pub fn req_u32(&self, key: &str) -> Result<u32> {
        let val = self.req_u64(key)?;
        u32::try_from(val).map_err(|_| PlayerError::Json(format!("field '{key}' overflows u32")))
    }

    pub fn opt_u32(&self, key: &str, default: u32) -> Result<u32> {
        let val = self.opt_u64(key, u64::from(default))?;
        u32::try_from(val).map_err(|_| PlayerError::Json(format!("field '{key}' overflows u32")))
    }

    pub fn opt_u8(&self, key: &str, default: u8) -> Result<u8> {
        let val = self.opt_u64(key, u64::from(default))?;
        u8::try_from(val).map_err(|_| PlayerError::Json(format!("field '{key}' overflows u8")))
    }

    pub fn opt_i64(&self, key: &str, default: i64) -> Result<i64> {
        match self.map.get(key) {
            None | Some(JsonValue::Null) => Ok(default),
            Some(v) => v
                .as_i64()
                .ok_or_else(|| PlayerError::Json(format!("field '{key}' must be i64"))),
        }
    }

    pub fn opt_i32(&self, key: &str, default: i32) -> Result<i32> {
        let val = self.opt_i64(key, i64::from(default))?;
        i32::try_from(val).map_err(|_| PlayerError::Json(format!("field '{key}' overflows i32")))
    }

    pub fn opt_bool(&self, key: &str, default: bool) -> Result<bool> {
        match self.map.get(key) {
            None | Some(JsonValue::Null) => Ok(default),
            Some(v) => v
                .as_bool()
                .ok_or_else(|| PlayerError::Json(format!("field '{key}' must be bool"))),
        }
    }

    pub fn req_val(&self, key: &str) -> Result<&'a JsonValue> {
        self.map
            .get(key)
            .ok_or_else(|| PlayerError::Json(format!("missing required field '{key}'")))
    }

    pub fn opt_obj(&self, key: &str) -> Result<Option<&'a BTreeMap<String, JsonValue>>> {
        match self.map.get(key) {
            None | Some(JsonValue::Null) => Ok(None),
            Some(v) => v
                .as_object()
                .map(Some)
                .ok_or_else(|| PlayerError::Json(format!("field '{key}' must be object"))),
        }
    }

    pub fn opt_arr(&self, key: &str) -> Result<Option<&'a [JsonValue]>> {
        match self.map.get(key) {
            None | Some(JsonValue::Null) => Ok(None),
            Some(v) => v
                .as_array()
                .map(Some)
                .ok_or_else(|| PlayerError::Json(format!("field '{key}' must be array"))),
        }
    }
}
