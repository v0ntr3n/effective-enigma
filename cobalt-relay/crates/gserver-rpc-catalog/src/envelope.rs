use crate::amf3::{decode_amf3, encode_amf3, Amf3Value};
use crate::packet::{ClientFrame, ServerFrame};

#[derive(Debug, Clone, PartialEq)]
pub struct RpcRequestEnvelope {
    pub method: String,
    pub args: Vec<Amf3Value>,
    pub token: String,
    pub callback_name: String,
}

impl RpcRequestEnvelope {
    pub fn new_sequenced(method: impl Into<String>, args: Vec<Amf3Value>, token: impl Into<String>, msg_id: u64) -> Self {
        let method = method.into();
        let callback_name = format!("{method}_{msg_id}");
        Self { method, args, token: token.into(), callback_name }
    }

    pub fn new_telemetry(method: impl Into<String>, args: Vec<Amf3Value>, token: impl Into<String>) -> Self {
        let method = method.into();
        let callback_name = method.clone();
        Self { method, args, token: token.into(), callback_name }
    }

    pub fn to_amf3(&self) -> Amf3Value {
        Amf3Value::map_from([
            ("method", Amf3Value::String(self.method.clone())),
            ("args", Amf3Value::Array(self.args.clone())),
            ("token", Amf3Value::String(self.token.clone())),
            ("callback", Amf3Value::map_from([("callbackName", Amf3Value::String(self.callback_name.clone()))])),
        ])
    }

    pub fn from_amf3(val: &Amf3Value) -> Result<Self, String> {
        let map = val.as_map().ok_or("request envelope must be an AMF3 Object map")?;
        let method = map.get("method").and_then(Amf3Value::as_str).ok_or("request missing string 'method'")?.to_owned();
        let args = match map.get("args") {
            Some(Amf3Value::Array(items)) => items.clone(),
            Some(Amf3Value::Map(m)) if m.is_empty() => Vec::new(),
            _ => return Err("request 'args' must be a 1-based AMF3 Array".into()),
        };
        let token = map.get("token").and_then(Amf3Value::as_str).unwrap_or("0").to_owned();
        let callback_name = map
            .get("callback")
            .and_then(Amf3Value::as_map)
            .and_then(|cb| cb.get("callbackName"))
            .and_then(Amf3Value::as_str)
            .ok_or("request missing 'callback.callbackName'")?
            .to_owned();
        Ok(Self { method, args, token, callback_name })
    }

    pub fn to_client_frame(&self) -> ClientFrame {
        ClientFrame::uncompressed(encode_amf3(&self.to_amf3()))
    }

    pub fn from_client_frame_bytes(stream: &[u8]) -> Result<(Self, usize), String> {
        let (frame, used) = ClientFrame::decode(stream).map_err(|e| e.to_string())?;
        let amf = decode_amf3(&frame.body).map_err(|e| e.to_string())?;
        Ok((Self::from_amf3(&amf)?, used))
    }
}

#[derive(Debug, Clone, PartialEq)]
pub struct RpcResponseEnvelope {
    pub err: String,
    pub callback_name: String,
    pub ret: Amf3Value,
    pub time: i64,
    pub token: String,
}

impl RpcResponseEnvelope {
    pub fn ok(callback_name: impl Into<String>, ret: Amf3Value, time: i64, token: impl Into<String>) -> Self {
        Self { err: "ok".into(), callback_name: callback_name.into(), ret, time, token: token.into() }
    }

    pub fn dummy_push(time: i64, token: impl Into<String>) -> Self {
        Self::ok("dummy", Amf3Value::Null, time, token)
    }

    pub fn to_amf3(&self) -> Amf3Value {
        Amf3Value::map_from([
            ("err", Amf3Value::String(self.err.clone())),
            ("callback", Amf3Value::map_from([("callbackName", Amf3Value::String(self.callback_name.clone()))])),
            ("ret", self.ret.clone()),
            ("time", Amf3Value::Int(self.time)),
            ("token", Amf3Value::String(self.token.clone())),
        ])
    }

    pub fn from_amf3(val: &Amf3Value) -> Result<Self, String> {
        let map = val.as_map().ok_or("response envelope must be an AMF3 Object map")?;
        let err = map.get("err").and_then(Amf3Value::as_str).ok_or("response missing string 'err'")?.to_owned();
        let callback_name = map
            .get("callback")
            .and_then(Amf3Value::as_map)
            .and_then(|cb| cb.get("callbackName"))
            .and_then(Amf3Value::as_str)
            .ok_or("response missing 'callback.callbackName'")?
            .to_owned();
        let ret = map.get("ret").cloned().unwrap_or(Amf3Value::Null);
        let time = map.get("time").and_then(Amf3Value::as_i64).ok_or("response missing integer/numeric 'time'")?;
        let token = map.get("token").and_then(Amf3Value::as_str).ok_or("response missing string 'token'")?.to_owned();
        Ok(Self { err, callback_name, ret, time, token })
    }

    pub fn to_server_frame(&self) -> ServerFrame {
        ServerFrame::single_uncompressed(encode_amf3(&self.to_amf3()))
    }

    pub fn from_server_frame_bytes(stream: &[u8]) -> Result<(Self, usize), String> {
        let (frame, used) = ServerFrame::decode(stream).map_err(|e| e.to_string())?;
        let amf = decode_amf3(&frame.body).map_err(|e| e.to_string())?;
        Ok((Self::from_amf3(&amf)?, used))
    }
}
