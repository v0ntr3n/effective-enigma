//! AMF3 / `gserver_player::JsonValue` / `gserver_gameplay::protocol::DtoValue` wire codecs.

use std::collections::BTreeMap;

use gserver_player::JsonValue as PlayerJson;
use gserver_protocol::amf3::{AMF3_INT_MAX, AMF3_INT_MIN};
use gserver_protocol::{zlib_compress, Value};

use crate::protocol::{DtoValue, RpcRequest as GameplayRpcRequest};

#[inline]
pub fn i64_to_amf3(v: i64) -> Value {
    if (i64::from(AMF3_INT_MIN)..=i64::from(AMF3_INT_MAX)).contains(&v) {
        Value::Int(v as i32)
    } else {
        Value::Double(v as f64)
    }
}

#[inline]
pub fn u64_to_amf3(v: u64) -> Value {
    if v <= AMF3_INT_MAX as u64 {
        Value::Int(v as i32)
    } else {
        Value::Double(v as f64)
    }
}

/// Converts `gserver_player::JsonValue` wire projections into `gserver_protocol::Value`.
///
/// Empty objects `{}` map to `Value::empty_array()` (`[0x09, 0x01, 0x01]`), matching how
/// `Amf3Module.cpp` encodes empty Lua tables `{}`.
pub fn player_json_to_amf3(val: &PlayerJson) -> Value {
    match val {
        PlayerJson::Null => Value::Null,
        PlayerJson::Bool(b) => Value::Bool(*b),
        PlayerJson::Int(i) => i64_to_amf3(*i),
        PlayerJson::UInt(u) => u64_to_amf3(*u),
        PlayerJson::Float(f) => Value::Double(*f),
        PlayerJson::Str(s) => Value::String(s.clone()),
        PlayerJson::Array(arr) => Value::dense_array(arr.iter().map(player_json_to_amf3).collect()),
        PlayerJson::Object(map) => {
            if map.is_empty() {
                Value::empty_array()
            } else {
                Value::map(map.iter().map(|(k, v)| (k.clone(), player_json_to_amf3(v))))
            }
        }
    }
}

/// Converts `gserver_protocol::Value` into `gserver_player::JsonValue`.
pub fn amf3_to_player_json(val: &Value) -> PlayerJson {
    match val {
        Value::Undefined | Value::Null => PlayerJson::Null,
        Value::Bool(b) => PlayerJson::Bool(*b),
        Value::Int(i) => PlayerJson::Int(i64::from(*i)),
        Value::Double(d) => {
            if d.fract() == 0.0 && *d >= 0.0 && *d <= (u64::MAX as f64) {
                PlayerJson::UInt(*d as u64)
            } else {
                PlayerJson::Float(*d)
            }
        }
        Value::String(s) => PlayerJson::Str(s.clone()),
        Value::ByteString(b) | Value::ByteArray(b) | Value::Xml(b) | Value::XmlDoc(b) => {
            PlayerJson::Str(String::from_utf8_lossy(b).into_owned())
        }
        Value::Date(ms) => PlayerJson::Float(*ms),
        Value::Array { dense, assoc } => {
            if assoc.is_empty() {
                PlayerJson::Array(dense.iter().map(amf3_to_player_json).collect())
            } else {
                let mut m = BTreeMap::new();
                for (i, v) in dense.iter().enumerate() {
                    m.insert((i + 1).to_string(), amf3_to_player_json(v));
                }
                for (k, v) in assoc {
                    m.insert(k.clone(), amf3_to_player_json(v));
                }
                PlayerJson::Object(m)
            }
        }
        Value::Object(obj) => {
            let mut m = BTreeMap::new();
            for (k, v) in obj.iter() {
                m.insert(k.to_string(), amf3_to_player_json(v));
            }
            PlayerJson::Object(m)
        }
    }
}

/// Converts `gserver_protocol::Value` into `gserver_gameplay::protocol::DtoValue`.
pub fn amf3_to_dto(val: &Value) -> DtoValue {
    match val {
        Value::Undefined | Value::Null => DtoValue::Null,
        Value::Bool(b) => DtoValue::Bool(*b),
        Value::Int(i) => DtoValue::Int(i64::from(*i)),
        Value::Double(d) => {
            if d.is_finite()
                && d.fract() == 0.0
                && *d >= (i64::MIN as f64)
                && *d < (i64::MAX as f64)
            {
                DtoValue::Int(*d as i64)
            } else {
                DtoValue::Float(*d)
            }
        }
        Value::String(s) => DtoValue::Str(s.clone()),
        Value::ByteString(b) | Value::ByteArray(b) => match std::str::from_utf8(b) {
            Ok(s) => DtoValue::Str(s.to_string()),
            Err(_) => DtoValue::Bytes(b.clone()),
        },
        Value::Xml(b) | Value::XmlDoc(b) => DtoValue::Bytes(b.clone()),
        Value::Date(ms) => DtoValue::Float(*ms),
        Value::Array { dense, assoc } => {
            if assoc.is_empty() {
                DtoValue::Array(dense.iter().map(amf3_to_dto).collect())
            } else {
                let mut m = BTreeMap::new();
                for (i, item) in dense.iter().enumerate() {
                    m.insert((i + 1).to_string(), amf3_to_dto(item));
                }
                for (k, item) in assoc {
                    m.insert(k.clone(), amf3_to_dto(item));
                }
                DtoValue::Map(m)
            }
        }
        Value::Object(obj) => {
            let mut m = BTreeMap::new();
            for (k, v) in obj.iter() {
                m.insert(k.to_string(), amf3_to_dto(v));
            }
            DtoValue::Map(m)
        }
    }
}

#[inline]
pub(super) fn is_already_zlib_compressed(raw: &[u8]) -> bool {
    raw.len() >= 6
        && (raw[0] & 0x0F) == 8
        && (raw[0] >> 4) <= 7
        && u16::from_be_bytes([raw[0], raw[1]]).is_multiple_of(31)
}

/// Converts `gserver_gameplay::protocol::DtoValue` into `gserver_protocol::Value`.
///
/// When `compress_blobs` is `true`, nested `DtoValue::Bytes` payloads (used in
/// `chat.get*LastMsgs`, `arena.challenge.battleRecord`, `babeltower.attack.fightRet`, and
/// `battle.getRecord`) are RFC 1950 Zlib-compressed (avoiding double-compression if already
/// zlib-wrapped) and emitted as `Value::ByteString` (`0x06`), matching `GameUtil:unzipData(blob)`.
pub fn dto_to_amf3(val: &DtoValue, compress_blobs: bool) -> Value {
    match val {
        DtoValue::Null => Value::Null,
        DtoValue::Bool(b) => Value::Bool(*b),
        DtoValue::Int(i) => i64_to_amf3(*i),
        DtoValue::Float(f) => Value::Double(*f),
        DtoValue::Str(s) => Value::String(s.clone()),
        DtoValue::Bytes(raw) => {
            let payload = if compress_blobs && !is_already_zlib_compressed(raw) {
                zlib_compress(raw)
            } else {
                raw.clone()
            };
            Value::ByteString(payload)
        }
        DtoValue::Array(arr) => {
            Value::dense_array(arr.iter().map(|v| dto_to_amf3(v, compress_blobs)).collect())
        }
        DtoValue::Map(map) => {
            if map.is_empty() {
                Value::empty_array()
            } else {
                Value::map(
                    map.iter()
                        .map(|(k, v)| (k.clone(), dto_to_amf3(v, compress_blobs))),
                )
            }
        }
    }
}

/// Threads positional `args`, 0-indexed `arg_zero`, associative `named_args`, and `raw_args`
/// from `gserver_protocol::RpcRequest` into `gserver_gameplay::protocol::RpcRequest`.
pub fn to_gameplay_request(req: &gserver_protocol::RpcRequest) -> GameplayRpcRequest {
    let args: Vec<DtoValue> = req.args.iter().map(amf3_to_dto).collect();
    let arg_zero = req.arg_zero().map(amf3_to_dto);
    let named_args: Vec<(String, DtoValue)> = req
        .named_args
        .iter()
        .map(|(k, v)| (k.clone(), amf3_to_dto(v)))
        .collect();
    let raw_args = match req.raw_args.as_ref() {
        Some(Value::Array { assoc, .. })
            if assoc.is_empty() && arg_zero.is_none() && named_args.is_empty() =>
        {
            Some(DtoValue::Array(args.clone()))
        }
        Some(raw) => Some(amf3_to_dto(raw)),
        None => None,
    };
    GameplayRpcRequest {
        method: req.method.clone(),
        args,
        callback_name: req.callback_name.clone(),
        token: req.token.clone(),
        arg_zero,
        named_args,
        raw_args,
    }
}

/// Converts `DtoValue` into `gserver_player::JsonValue` for durable `PlayerProfile` storage.
pub fn dto_to_player_json(val: &DtoValue) -> PlayerJson {
    match val {
        DtoValue::Null => PlayerJson::Null,
        DtoValue::Bool(b) => PlayerJson::Bool(*b),
        DtoValue::Int(i) => {
            if *i >= 0 {
                PlayerJson::UInt(*i as u64)
            } else {
                PlayerJson::Int(*i)
            }
        }
        DtoValue::Float(f) => PlayerJson::Float(*f),
        DtoValue::Str(s) => PlayerJson::Str(s.clone()),
        DtoValue::Bytes(b) => PlayerJson::Str(String::from_utf8_lossy(b).into_owned()),
        DtoValue::Array(arr) => PlayerJson::Array(arr.iter().map(dto_to_player_json).collect()),
        DtoValue::Map(map) => {
            let mut m = BTreeMap::new();
            for (k, v) in map {
                m.insert(k.clone(), dto_to_player_json(v));
            }
            PlayerJson::Object(m)
        }
    }
}

/// Converts `gserver_player::JsonValue` back into `DtoValue` for `GameplayEngine` hydration.
pub fn player_json_to_dto(val: &PlayerJson) -> DtoValue {
    match val {
        PlayerJson::Null => DtoValue::Null,
        PlayerJson::Bool(b) => DtoValue::Bool(*b),
        PlayerJson::Int(i) => DtoValue::Int(*i),
        PlayerJson::UInt(u) => DtoValue::Int((*u).min(i64::MAX as u64) as i64),
        PlayerJson::Float(f) => DtoValue::Float(*f),
        PlayerJson::Str(s) => DtoValue::Str(s.clone()),
        PlayerJson::Array(arr) => DtoValue::Array(arr.iter().map(player_json_to_dto).collect()),
        PlayerJson::Object(map) => {
            let mut m = BTreeMap::new();
            for (k, v) in map {
                m.insert(k.clone(), player_json_to_dto(v));
            }
            DtoValue::Map(m)
        }
    }
}
