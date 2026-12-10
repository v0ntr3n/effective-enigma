use crate::amf3::{self, Amf3Encoder, Amf3Object, Value};
use crate::error::{Amf3Error, EnvelopeError, ProtocolError};
use crate::frame::{
    encode_c2s_lcpacket, split_length_prefixed_subpackets, S2cFrame, ServerTxEncoder,
};

const MAX_RECONSTRUCTED_SPARSE_INDEX: usize = 1024;

fn parse_canonical_usize_key(key: &str) -> Option<usize> {
    if key.is_empty()
        || (key.len() > 1 && key.starts_with('0'))
        || !key.bytes().all(|b| b.is_ascii_digit())
    {
        None
    } else {
        key.parse::<usize>().ok()
    }
}

fn req_str_field<'a>(val: &'a Value, field: &'static str) -> Result<&'a str, EnvelopeError> {
    val.get_field(field)
        .ok_or(EnvelopeError::MissingField(field))?
        .as_str()
        .ok_or(EnvelopeError::InvalidFieldType {
            field,
            expected: "String",
        })
}

fn opt_str_field(val: &Value, field: &'static str) -> Result<Option<String>, EnvelopeError> {
    match val.get_field(field) {
        None | Some(Value::Null | Value::Undefined) => Ok(None),
        Some(v) => v
            .as_str()
            .map(str::to_owned)
            .map(Some)
            .ok_or(EnvelopeError::InvalidFieldType {
                field,
                expected: "String",
            }),
    }
}

fn opt_i64_field(val: &Value, field: &'static str) -> Result<Option<i64>, EnvelopeError> {
    match val.get_field(field) {
        None | Some(Value::Null | Value::Undefined) => Ok(None),
        Some(v) => v.as_i64().map(Some).ok_or(EnvelopeError::InvalidFieldType {
            field,
            expected: "Int or integral Double",
        }),
    }
}

fn extract_callback_name(cb_val: &Value) -> Result<String, EnvelopeError> {
    match cb_val {
        Value::String(s) => Ok(s.clone()),
        other => other
            .get_field("callbackName")
            .ok_or(EnvelopeError::MissingField("callback.callbackName"))?
            .as_str()
            .map(str::to_owned)
            .ok_or(EnvelopeError::InvalidFieldType {
                field: "callback.callbackName",
                expected: "String",
            }),
    }
}

#[derive(Debug, Clone, PartialEq)]
pub struct RpcRequest {
    pub method: String,
    pub args: Vec<Value>,
    pub token: String,
    pub callback_name: String,
    pub arg_zero: Option<Value>,
    pub named_args: Vec<(String, Value)>,
    pub raw_args: Option<Value>,
    /// Monotonic client connection epoch synced with `CConnection::connectionEpoch()` (#13).
    pub session_epoch: Option<u64>,
    /// Monotonic per-epoch sequence ID for server-side replay deduplication (#12, #13).
    pub seq_id: Option<u64>,
}

impl RpcRequest {
    pub fn new(
        method: impl Into<String>,
        args: Vec<Value>,
        token: impl Into<String>,
        callback_name: impl Into<String>,
    ) -> Self {
        let raw_args = Some(Value::dense_array(args.clone()));
        Self {
            method: method.into(),
            args,
            token: token.into(),
            callback_name: callback_name.into(),
            arg_zero: None,
            named_args: Vec::new(),
            raw_args,
            session_epoch: None,
            seq_id: None,
        }
    }

    pub fn with_epoch_seq(mut self, session_epoch: u64, seq_id: u64) -> Self {
        self.session_epoch = Some(session_epoch);
        self.seq_id = Some(seq_id);
        self
    }

    /// Returns `(session_epoch, seq_id)` when present on the request for replay deduplication.
    pub fn epoch_seq(&self) -> Option<(u64, u64)> {
        Some((self.session_epoch?, self.seq_id?))
    }

    pub fn with_seq_id(
        method: impl Into<String>,
        seq_id: u64,
        args: Vec<Value>,
        token: impl Into<String>,
    ) -> Self {
        let m = method.into();
        let cb = format!("{m}_{seq_id}");
        Self::new(m, args, token, cb)
    }

    pub fn arg_zero(&self) -> Option<&Value> {
        self.arg_zero
            .as_ref()
            .or_else(|| self.raw_args.as_ref().and_then(|raw| raw.get_field("0")))
    }

    pub fn arg_at_lua0(&self, lua_idx: usize) -> Option<&Value> {
        if lua_idx == 0 {
            return self.arg_zero();
        }
        match &self.raw_args {
            Some(Value::Array { dense, assoc }) => {
                if lua_idx <= dense.len() {
                    Some(&dense[lua_idx - 1])
                } else {
                    let key = lua_idx.to_string();
                    assoc
                        .iter()
                        .find(|(k, _)| k == &key)
                        .map(|(_, v)| v)
                        .or_else(|| self.args.get(lua_idx - 1))
                }
            }
            Some(Value::Object(obj)) => obj.get(&lua_idx.to_string()),
            _ => self.args.get(lua_idx - 1),
        }
    }

    pub fn named_arg(&self, key: &str) -> Option<&Value> {
        self.named_args
            .iter()
            .find(|(k, _)| k == key)
            .map(|(_, v)| v)
            .or_else(|| self.raw_args.as_ref().and_then(|raw| raw.get_field(key)))
    }

    pub fn to_amf3_value(&self) -> Value {
        let args_val = match &self.raw_args {
            Some(raw) => raw.clone(),
            None if self.arg_zero.is_none() && self.named_args.is_empty() => {
                Value::dense_array(self.args.clone())
            }
            None => {
                let mut assoc = Vec::new();
                if let Some(z) = &self.arg_zero {
                    assoc.push(("0".into(), z.clone()));
                }
                for (k, v) in &self.named_args {
                    if k != "0" {
                        assoc.push((k.clone(), v.clone()));
                    }
                }
                Value::Array {
                    dense: self.args.clone(),
                    assoc,
                }
            }
        };
        let mut fields = vec![
            ("method", Value::String(self.method.clone())),
            ("args", args_val),
            ("token", Value::String(self.token.clone())),
            (
                "callback",
                Value::map([("callbackName", Value::String(self.callback_name.clone()))]),
            ),
        ];
        if let Some(ep) = self.session_epoch {
            fields.push(("epoch", Value::Double(ep as f64)));
        }
        if let Some(seq) = self.seq_id {
            fields.push(("seq", Value::Double(seq as f64)));
        }
        Value::map(fields)
    }

    pub fn to_amf3_bytes(&self) -> Result<Vec<u8>, ProtocolError> {
        let mut enc = Amf3Encoder::new();
        enc.begin_anonymous_dynamic_object();
        enc.write_dynamic_str_field("method", &self.method)?;
        if let Some(raw) = &self.raw_args {
            enc.write_dynamic_value_field("args", raw, 1)?;
        } else if self.arg_zero.is_none() && self.named_args.is_empty() {
            enc.write_dynamic_key("args")?;
            enc.begin_dense_array(self.args.len(), 1)?;
            for item in &self.args {
                enc.encode_value_at_depth(item, 2)?;
            }
        } else {
            let args_val = self.to_amf3_value();
            return Ok(amf3::encode(&args_val)?);
        }
        enc.write_dynamic_str_field("token", &self.token)?;
        enc.write_dynamic_key("callback")?;
        enc.begin_anonymous_dynamic_object();
        enc.write_dynamic_str_field("callbackName", &self.callback_name)?;
        enc.end_dynamic_object();
        if let Some(ep) = self.session_epoch {
            enc.write_dynamic_value_field("epoch", &Value::Double(ep as f64), 1)?;
        }
        if let Some(seq) = self.seq_id {
            enc.write_dynamic_value_field("seq", &Value::Double(seq as f64), 1)?;
        }
        enc.end_dynamic_object();
        Ok(enc.into_bytes())
    }

    pub fn to_lcpacket_frame(&self, compress: bool) -> Result<Vec<u8>, ProtocolError> {
        encode_c2s_lcpacket(&self.to_amf3_bytes()?, compress)
    }

    #[allow(clippy::type_complexity)]
    fn normalize_args_field(
        raw_field: Option<&Value>,
    ) -> (
        Vec<Value>,
        Option<Value>,
        Vec<(String, Value)>,
        Option<Value>,
    ) {
        match raw_field {
            None | Some(Value::Null | Value::Undefined) => {
                (Vec::new(), None, Vec::new(), raw_field.cloned())
            }
            Some(raw @ Value::Array { dense, assoc }) => {
                let (mut args, mut arg_zero, mut named_args, mut max_pos_idx) =
                    (dense.clone(), None, Vec::new(), dense.len());
                for (k, v) in assoc {
                    match parse_canonical_usize_key(k) {
                        Some(0) => arg_zero = Some(v.clone()),
                        Some(idx) if idx <= MAX_RECONSTRUCTED_SPARSE_INDEX => {
                            max_pos_idx = max_pos_idx.max(idx);
                            if args.len() < idx {
                                args.resize(idx, Value::Null);
                            }
                            if matches!(args[idx - 1], Value::Null | Value::Undefined)
                                || idx > dense.len()
                            {
                                args[idx - 1] = v.clone();
                            }
                        }
                        _ => named_args.push((k.clone(), v.clone())),
                    }
                }
                if dense.is_empty() && max_pos_idx == 0 {
                    if let Some(z) = &arg_zero {
                        args.push(z.clone());
                    }
                }
                (args, arg_zero, named_args, Some(raw.clone()))
            }
            Some(raw @ Value::Object(obj)) => {
                let (mut arg_zero, mut pos_entries, mut named_args, mut max_pos_idx) =
                    (None, Vec::new(), Vec::new(), 0usize);
                for (k, v) in obj.iter() {
                    match parse_canonical_usize_key(k) {
                        Some(0) => arg_zero = Some(v.clone()),
                        Some(idx) if idx <= MAX_RECONSTRUCTED_SPARSE_INDEX => {
                            max_pos_idx = max_pos_idx.max(idx);
                            pos_entries.push((idx, v.clone()));
                        }
                        _ => named_args.push((k.to_owned(), v.clone())),
                    }
                }
                let args = if max_pos_idx > 0 {
                    let mut vec = vec![Value::Null; max_pos_idx];
                    for (idx, v) in pos_entries {
                        vec[idx - 1] = v;
                    }
                    vec
                } else if let Some(z) = &arg_zero {
                    vec![z.clone()]
                } else {
                    Vec::new()
                };
                (args, arg_zero, named_args, Some(raw.clone()))
            }
            Some(raw) => {
                let args = if raw.as_str() == Some("") {
                    Vec::new()
                } else {
                    vec![raw.clone()]
                };
                (args, None, Vec::new(), Some(raw.clone()))
            }
        }
    }

    pub fn from_amf3_value(val: &Value) -> Result<Self, ProtocolError> {
        if !matches!(val, Value::Object(_) | Value::Array { .. }) {
            return Err(EnvelopeError::ExpectedMap.into());
        }
        let method = req_str_field(val, "method")?.to_owned();
        let (args, arg_zero, named_args, raw_args) =
            Self::normalize_args_field(val.get_field("args"));
        let token = opt_str_field(val, "token")?.unwrap_or_else(|| "0".into());
        let cb_val = val
            .get_field("callback")
            .ok_or(EnvelopeError::MissingField("callback"))?;
        let callback_name = extract_callback_name(cb_val)?;
        let session_epoch = opt_i64_field(val, "epoch")?.and_then(|v| u64::try_from(v).ok());
        let seq_id = opt_i64_field(val, "seq")?
            .and_then(|v| u64::try_from(v).ok())
            .or_else(|| {
                session_epoch.and_then(|_| {
                    callback_name
                        .rsplit_once('_')
                        .and_then(|(_, tail)| tail.parse::<u64>().ok())
                })
            });
        Ok(Self {
            method,
            args,
            token,
            callback_name,
            arg_zero,
            named_args,
            raw_args,
            session_epoch,
            seq_id,
        })
    }

    pub fn from_amf3_bytes(bytes: &[u8]) -> Result<Self, ProtocolError> {
        let (val, _) = amf3::decode(bytes)?;
        Self::from_amf3_value(&val)
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub enum MultiItemEncoding {
    NestedAmf3ByteString,
    NestedAmf3ByteArray,
    #[default]
    InlineObject,
}

#[derive(Debug, Clone, PartialEq)]
pub struct S2cEnvelope {
    pub err: String,
    pub callback_name: Option<String>,
    pub ret: Value,
    pub token: Option<String>,
    pub time: Option<i64>,
}

impl S2cEnvelope {
    pub fn ok_response(callback_name: impl Into<String>, ret: Value) -> Self {
        Self {
            err: "ok".into(),
            callback_name: Some(callback_name.into()),
            ret,
            token: None,
            time: None,
        }
    }
    pub fn error_response(callback_name: impl Into<String>, err: impl Into<String>) -> Self {
        Self {
            err: err.into(),
            callback_name: Some(callback_name.into()),
            ret: Value::Null,
            token: None,
            time: None,
        }
    }
    pub fn push(push_method: impl Into<String>, payload: Value) -> Self {
        Self::ok_response(push_method, payload)
    }
    pub fn ping() -> Self {
        Self {
            err: "ping".into(),
            callback_name: None,
            ret: Value::Null,
            token: None,
            time: None,
        }
    }
    pub fn with_token(mut self, token: impl Into<String>) -> Self {
        self.token = Some(token.into());
        self
    }
    pub fn with_time(mut self, unix_seconds: i64) -> Self {
        self.time = Some(unix_seconds);
        self
    }
    pub fn is_ping(&self) -> bool {
        self.err == "ping"
    }
    pub fn is_push_topic(&self) -> bool {
        matches!(self.callback_name.as_deref(), Some(name) if name.starts_with("re.") || name == "user.updateUser")
    }

    pub fn to_amf3_value(&self) -> Value {
        let mut obj = Amf3Object::anonymous_dynamic();
        obj.insert("err", Value::String(self.err.clone()));
        if let Some(cb) = &self.callback_name {
            obj.insert(
                "callback",
                Value::map([("callbackName", Value::String(cb.clone()))]),
            );
        }
        if !(matches!(self.ret, Value::Undefined)
            || self.is_ping() && matches!(self.ret, Value::Null))
        {
            obj.insert("ret", self.ret.clone());
        }
        if let Some(tok) = &self.token {
            obj.insert("token", Value::String(tok.clone()));
        }
        if let Some(ts) = self.time {
            obj.insert("time", Value::from(ts));
        }
        Value::Object(obj)
    }

    pub(crate) fn encode_into(&self, enc: &mut Amf3Encoder, depth: usize) -> Result<(), Amf3Error> {
        enc.check_depth(depth)?;
        enc.begin_anonymous_dynamic_object();
        enc.write_dynamic_str_field("err", &self.err)?;
        if let Some(cb) = &self.callback_name {
            enc.write_dynamic_key("callback")?;
            enc.check_depth(depth + 1)?;
            enc.begin_anonymous_dynamic_object();
            enc.write_dynamic_str_field("callbackName", cb)?;
            enc.end_dynamic_object();
        }
        if !(matches!(self.ret, Value::Undefined)
            || self.is_ping() && matches!(self.ret, Value::Null))
        {
            enc.write_dynamic_value_field("ret", &self.ret, depth + 1)?;
        }
        if let Some(tok) = &self.token {
            enc.write_dynamic_str_field("token", tok)?;
        }
        if let Some(ts) = self.time {
            enc.write_dynamic_value_field("time", &Value::from(ts), depth + 1)?;
        }
        enc.end_dynamic_object();
        Ok(())
    }

    pub fn to_amf3_bytes(&self) -> Result<Vec<u8>, ProtocolError> {
        let mut enc = Amf3Encoder::new();
        self.encode_into(&mut enc, 0)?;
        Ok(enc.into_bytes())
    }

    pub fn from_amf3_value(val: &Value) -> Result<Self, ProtocolError> {
        if !matches!(val, Value::Object(_) | Value::Array { .. }) {
            return Err(EnvelopeError::ExpectedMap.into());
        }
        let err = req_str_field(val, "err")?.to_owned();
        let callback_name = match val.get_field("callback") {
            None | Some(Value::Null | Value::Undefined) if err == "ping" => None,
            None | Some(Value::Null | Value::Undefined) => {
                return Err(EnvelopeError::MissingField("callback").into())
            }
            Some(cb) => Some(extract_callback_name(cb)?),
        };
        let ret = val.get_field("ret").cloned().unwrap_or(Value::Null);
        let token = opt_str_field(val, "token")?;
        let time = opt_i64_field(val, "time")?;
        Ok(Self {
            err,
            callback_name,
            ret,
            token,
            time,
        })
    }

    pub fn from_amf3_bytes(bytes: &[u8]) -> Result<Self, ProtocolError> {
        let (val, _) = amf3::decode(bytes)?;
        Self::from_amf3_value(&val)
    }
}

#[derive(Debug, Clone, PartialEq)]
pub struct DecodedS2cBatch {
    pub token: Option<String>,
    pub time: Option<i64>,
    pub items: Vec<S2cEnvelope>,
}

pub fn encode_s2c_multi_batch_amf3(
    items: &[S2cEnvelope],
    token: Option<&str>,
    time: Option<i64>,
    encoding: MultiItemEncoding,
) -> Result<Vec<u8>, ProtocolError> {
    if items.is_empty() {
        return Err(EnvelopeError::EmptyMultiBatch.into());
    }
    let mut enc = Amf3Encoder::new();
    enc.begin_anonymous_dynamic_object();
    enc.write_dynamic_str_field("err", "ok")?;
    enc.write_dynamic_key("ret")?;
    enc.begin_dense_array(items.len(), 1)?;
    for item in items {
        match encoding {
            MultiItemEncoding::NestedAmf3ByteString => {
                enc.write_byte_string_value(&item.to_amf3_bytes()?)?
            }
            MultiItemEncoding::NestedAmf3ByteArray => {
                enc.write_byte_array_value(&item.to_amf3_bytes()?)?
            }
            MultiItemEncoding::InlineObject => item.encode_into(&mut enc, 2)?,
        }
    }
    if let Some(tok) = token {
        enc.write_dynamic_str_field("token", tok)?;
    }
    if let Some(ts) = time {
        enc.write_dynamic_value_field("time", &Value::from(ts), 1)?;
    }
    enc.end_dynamic_object();
    Ok(enc.into_bytes())
}

pub fn encode_s2c_multi_frame(
    tx: &ServerTxEncoder,
    items: &[S2cEnvelope],
    token: Option<&str>,
    time: Option<i64>,
    zipped: bool,
    encoding: MultiItemEncoding,
) -> Result<Vec<u8>, ProtocolError> {
    tx.encode_multi_amf3_payload(
        &encode_s2c_multi_batch_amf3(items, token, time, encoding)?,
        zipped,
    )
}

pub fn encode_s2c_single_frame(
    tx: &ServerTxEncoder,
    envelope: &S2cEnvelope,
    zipped: bool,
) -> Result<Vec<u8>, ProtocolError> {
    tx.encode_single(&envelope.to_amf3_bytes()?, zipped)
}

pub fn decode_s2c_frame_batch(frame: &S2cFrame) -> Result<DecodedS2cBatch, ProtocolError> {
    if !frame.flags.is_multi() {
        let env = S2cEnvelope::from_amf3_bytes(&frame.payload)?;
        return Ok(DecodedS2cBatch {
            token: env.token.clone(),
            time: env.time,
            items: vec![env],
        });
    }
    let first_byte = frame.payload.first().copied().unwrap_or(0);
    if first_byte == amf3::MARKER_OBJECT || first_byte == amf3::MARKER_ARRAY {
        let (outer, _) = amf3::decode(&frame.payload)?;
        let token = opt_str_field(&outer, "token")?;
        let time = opt_i64_field(&outer, "time")?;
        let ret_arr = match outer.get_field("ret") {
            Some(Value::Array { dense, .. }) => dense,
            Some(_) => {
                return Err(EnvelopeError::InvalidFieldType {
                    field: "ret",
                    expected: "Array",
                }
                .into())
            }
            None => return Err(EnvelopeError::MissingField("ret").into()),
        };
        if ret_arr.is_empty() {
            return Err(EnvelopeError::EmptyMultiBatch.into());
        }
        let mut items = Vec::with_capacity(ret_arr.len());
        for elem in ret_arr {
            items.push(match elem {
                Value::Object(_) | Value::Array { .. } => S2cEnvelope::from_amf3_value(elem)?,
                other => S2cEnvelope::from_amf3_bytes(other.as_bytes().ok_or(
                    EnvelopeError::InvalidFieldType {
                        field: "ret[i]",
                        expected: "table or AMF3 byte string",
                    },
                )?)?,
            });
        }
        Ok(DecodedS2cBatch { token, time, items })
    } else {
        let slices = split_length_prefixed_subpackets(&frame.payload)?;
        if slices.is_empty() {
            return Err(EnvelopeError::EmptyMultiBatch.into());
        }
        let items = slices
            .into_iter()
            .map(S2cEnvelope::from_amf3_bytes)
            .collect::<Result<Vec<_>, _>>()?;
        Ok(DecodedS2cBatch {
            token: items.last().and_then(|e| e.token.clone()),
            time: items.last().and_then(|e| e.time),
            items,
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn rpc_request_session_epoch_and_seq_id_roundtrip_wire_compatible() {
        let req = RpcRequest::with_seq_id("shop.buy", 42, vec![Value::Int(101)], "tok_1")
            .with_epoch_seq(7, 42);
        let bytes = req.to_amf3_bytes().expect("encode rpc");
        let decoded = RpcRequest::from_amf3_bytes(&bytes).expect("decode rpc");
        assert_eq!(decoded.method, "shop.buy");
        assert_eq!(decoded.callback_name, "shop.buy_42");
        assert_eq!(decoded.epoch_seq(), Some((7, 42)));

        // Legacy request without epoch/seq still decodes with None
        let legacy = RpcRequest::with_seq_id("shop.buy", 99, vec![Value::Int(101)], "tok_1");
        let lbytes = legacy.to_amf3_bytes().expect("encode legacy rpc");
        let ldec = RpcRequest::from_amf3_bytes(&lbytes).expect("decode legacy rpc");
        assert_eq!(ldec.epoch_seq(), None);
    }
}
