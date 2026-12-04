//! RFC 8259 JSON value wrapper backed by `serde_json` preserving exact integer (`i64`/`u64`)
//! vs `f64` fidelity and ordered object insertion order for `gserver-http`.

use std::fmt;

/// Numeric value in JSON preserving exact integer vs floating-point fidelity.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum JsonNumber {
    Int(i64),
    Uint(u64),
    Float(f64),
}

impl JsonNumber {
    pub fn as_i64(&self) -> Option<i64> {
        match *self {
            JsonNumber::Int(v) => Some(v),
            JsonNumber::Uint(v) => i64::try_from(v).ok(),
            JsonNumber::Float(v) => {
                if v.is_finite()
                    && v.fract() == 0.0
                    && v >= (i64::MIN as f64)
                    && v < (i64::MAX as f64)
                {
                    Some(v as i64)
                } else {
                    None
                }
            }
        }
    }

    pub fn as_u64(&self) -> Option<u64> {
        match *self {
            JsonNumber::Int(v) => u64::try_from(v).ok(),
            JsonNumber::Uint(v) => Some(v),
            JsonNumber::Float(v) => {
                if v.is_finite() && v.fract() == 0.0 && v >= 0.0 && v < (u64::MAX as f64) {
                    Some(v as u64)
                } else {
                    None
                }
            }
        }
    }

    pub fn as_f64(&self) -> f64 {
        match *self {
            JsonNumber::Int(v) => v as f64,
            JsonNumber::Uint(v) => v as f64,
            JsonNumber::Float(v) => v,
        }
    }
}

/// Ordered JSON object preserving key insertion order with deterministic key lookup.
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

    pub fn insert(&mut self, key: impl Into<String>, value: impl Into<JsonValue>) {
        let key = key.into();
        let value = value.into();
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

    pub fn get_bool(&self, key: &str) -> Option<bool> {
        self.get(key).and_then(JsonValue::as_bool)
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

/// Complete RFC 8259 JSON value AST.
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
        JsonValue::Object(JsonObject::new())
    }

    pub fn array() -> Self {
        JsonValue::Array(Vec::new())
    }

    pub fn is_null(&self) -> bool {
        matches!(self, JsonValue::Null)
    }

    pub fn as_bool(&self) -> Option<bool> {
        match self {
            JsonValue::Bool(b) => Some(*b),
            _ => None,
        }
    }

    pub fn as_i64(&self) -> Option<i64> {
        match self {
            JsonValue::Number(n) => n.as_i64(),
            _ => None,
        }
    }

    pub fn as_u64(&self) -> Option<u64> {
        match self {
            JsonValue::Number(n) => n.as_u64(),
            _ => None,
        }
    }

    pub fn as_f64(&self) -> Option<f64> {
        match self {
            JsonValue::Number(n) => Some(n.as_f64()),
            _ => None,
        }
    }

    pub fn as_str(&self) -> Option<&str> {
        match self {
            JsonValue::String(s) => Some(s.as_str()),
            _ => None,
        }
    }

    pub fn as_scalar_string(&self) -> Option<String> {
        match self {
            JsonValue::String(s) => Some(s.clone()),
            JsonValue::Number(JsonNumber::Int(n)) => Some(n.to_string()),
            JsonValue::Number(JsonNumber::Uint(n)) => Some(n.to_string()),
            JsonValue::Number(JsonNumber::Float(n)) => Some(n.to_string()),
            JsonValue::Bool(b) => Some(b.to_string()),
            _ => None,
        }
    }

    pub fn as_array(&self) -> Option<&[JsonValue]> {
        match self {
            JsonValue::Array(arr) => Some(arr.as_slice()),
            _ => None,
        }
    }

    pub fn as_object(&self) -> Option<&JsonObject> {
        match self {
            JsonValue::Object(obj) => Some(obj),
            _ => None,
        }
    }

    pub fn get(&self, key: &str) -> Option<&JsonValue> {
        self.as_object()?.get(key)
    }

    pub fn to_json_string(&self) -> String {
        let mut out = String::with_capacity(128);
        self.write_compact(&mut out);
        out
    }

    pub fn to_json_pretty(&self) -> String {
        serde_json::to_string_pretty(&self.to_serde_value()).unwrap_or_else(|_| self.to_json_string())
    }

    fn to_serde_value(&self) -> serde_json::Value {
        match self {
            JsonValue::Null => serde_json::Value::Null,
            JsonValue::Bool(b) => serde_json::Value::Bool(*b),
            JsonValue::Number(JsonNumber::Int(n)) => serde_json::Value::Number((*n).into()),
            JsonValue::Number(JsonNumber::Uint(n)) => serde_json::Value::Number((*n).into()),
            JsonValue::Number(JsonNumber::Float(f)) => serde_json::Number::from_f64(*f)
                .map(serde_json::Value::Number)
                .unwrap_or(serde_json::Value::Null),
            JsonValue::String(s) => serde_json::Value::String(s.clone()),
            JsonValue::Array(arr) => {
                serde_json::Value::Array(arr.iter().map(Self::to_serde_value).collect())
            }
            JsonValue::Object(obj) => {
                let mut m = serde_json::Map::with_capacity(obj.len());
                for (k, v) in obj.iter() {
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
                if let Some(i) = n.as_i64() {
                    JsonValue::Number(JsonNumber::Int(i))
                } else if let Some(u) = n.as_u64() {
                    JsonValue::Number(JsonNumber::Uint(u))
                } else {
                    JsonValue::Number(JsonNumber::Float(n.as_f64().unwrap_or(0.0)))
                }
            }
            serde_json::Value::String(s) => JsonValue::String(s),
            serde_json::Value::Array(arr) => {
                JsonValue::Array(arr.into_iter().map(Self::from_serde_value).collect())
            }
            serde_json::Value::Object(map) => {
                let mut obj = JsonObject::with_capacity(map.len());
                for (k, v) in map {
                    obj.insert(k, Self::from_serde_value(v));
                }
                JsonValue::Object(obj)
            }
        }
    }

    fn write_compact(&self, out: &mut String) {
        match self {
            JsonValue::Null => out.push_str("null"),
            JsonValue::Bool(true) => out.push_str("true"),
            JsonValue::Bool(false) => out.push_str("false"),
            JsonValue::Number(JsonNumber::Int(n)) => out.push_str(&n.to_string()),
            JsonValue::Number(JsonNumber::Uint(n)) => out.push_str(&n.to_string()),
            JsonValue::Number(JsonNumber::Float(f)) => {
                if f.is_finite() {
                    out.push_str(&f.to_string());
                } else {
                    out.push_str("null");
                }
            }
            JsonValue::String(s) => write_escaped_json_string(out, s),
            JsonValue::Array(items) => {
                out.push('[');
                for (i, item) in items.iter().enumerate() {
                    if i > 0 {
                        out.push(',');
                    }
                    item.write_compact(out);
                }
                out.push(']');
            }
            JsonValue::Object(obj) => {
                out.push('{');
                for (i, (k, v)) in obj.iter().enumerate() {
                    if i > 0 {
                        out.push(',');
                    }
                    write_escaped_json_string(out, k);
                    out.push(':');
                    v.write_compact(out);
                }
                out.push('}');
            }
        }
    }
}

impl From<bool> for JsonValue {
    fn from(v: bool) -> Self {
        JsonValue::Bool(v)
    }
}
impl From<i32> for JsonValue {
    fn from(v: i32) -> Self {
        JsonValue::Number(JsonNumber::Int(i64::from(v)))
    }
}
impl From<i64> for JsonValue {
    fn from(v: i64) -> Self {
        JsonValue::Number(JsonNumber::Int(v))
    }
}
impl From<u16> for JsonValue {
    fn from(v: u16) -> Self {
        JsonValue::Number(JsonNumber::Uint(u64::from(v)))
    }
}
impl From<u32> for JsonValue {
    fn from(v: u32) -> Self {
        JsonValue::Number(JsonNumber::Uint(u64::from(v)))
    }
}
impl From<u64> for JsonValue {
    fn from(v: u64) -> Self {
        JsonValue::Number(JsonNumber::Uint(v))
    }
}
impl From<usize> for JsonValue {
    fn from(v: usize) -> Self {
        JsonValue::Number(JsonNumber::Uint(v as u64))
    }
}
impl From<f64> for JsonValue {
    fn from(v: f64) -> Self {
        JsonValue::Number(JsonNumber::Float(v))
    }
}
impl From<&str> for JsonValue {
    fn from(v: &str) -> Self {
        JsonValue::String(v.to_string())
    }
}
impl From<String> for JsonValue {
    fn from(v: String) -> Self {
        JsonValue::String(v)
    }
}
impl From<Vec<JsonValue>> for JsonValue {
    fn from(v: Vec<JsonValue>) -> Self {
        JsonValue::Array(v)
    }
}
impl From<JsonObject> for JsonValue {
    fn from(v: JsonObject) -> Self {
        JsonValue::Object(v)
    }
}

impl fmt::Display for JsonValue {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.to_json_string())
    }
}

/// Writes an RFC 8259 escaped JSON string literal (including surrounding quotes) via `serde_json`.
pub fn write_escaped_json_string(out: &mut String, s: &str) {
    if let Ok(escaped) = serde_json::to_string(s) {
        out.push_str(&escaped);
    } else {
        out.push_str("\"\"");
    }
}

/// Error returned when parsing malformed RFC 8259 JSON text.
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

/// Parses RFC 8259 UTF-8 JSON text into a [`JsonValue`] using `serde_json`.
pub fn parse_json(input: &str) -> Result<JsonValue, JsonParseError> {
    let val: serde_json::Value = serde_json::from_str(input).map_err(|e| JsonParseError {
        offset: e.column(),
        message: e.to_string(),
    })?;
    Ok(JsonValue::from_serde_value(val))
}
