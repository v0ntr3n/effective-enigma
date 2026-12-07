#![forbid(unsafe_code)]

use std::collections::HashMap;
use std::fmt;

use crate::amf3::{Amf3Decoder, Amf3Encoder, Amf3Error, Amf3Value};
use crate::crypto::compute_babeltime_md5;
use crate::zlib::{zlib_compress, zlib_decompress_bounded, ZlibError};

pub const CLIENT_LC_HEADER_LEN: usize = 24;
pub const SERVER_RX_HEADER_LEN: usize = 8;
pub const MAX_SERVER_FRAME_BODY_LEN: usize = 16 * 1024 * 1024;
pub const CLIENT_MAX_FRAME_BODY_LEN: usize = 64 * 1024 * 1024;

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum FrameError {
    ZeroLengthBody,
    OversizedBody { declared: u32, max: usize },
    InvalidClientFlags([u8; 4]),
    Md5Mismatch { expected: [u8; 16], actual: [u8; 16] },
    Zlib(ZlibError),
    Amf3(Amf3Error),
    ClientSocketClosed(&'static str),
    LuaRuntimeCrash(String),
}

impl fmt::Display for FrameError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::ZeroLengthBody => write!(f, "zero-length frame body (body_len == 0)"),
            Self::OversizedBody { declared, max } => write!(f, "oversized frame body {declared} bytes exceeds max {max} bytes"),
            Self::InvalidClientFlags(fl) => write!(f, "invalid LCPacket flags {fl:?}"),
            Self::Md5Mismatch { .. } => write!(f, "BabelTime 16-byte MD5 integrity check failed"),
            Self::Zlib(e) => write!(f, "zlib decompression error: {e}"),
            Self::Amf3(e) => write!(f, "AMF3 codec error: {e}"),
            Self::ClientSocketClosed(reason) => write!(f, "Win32 CConnection closed: {reason}"),
            Self::LuaRuntimeCrash(msg) => write!(f, "Win32 Lua runtime panic in Network.lua: {msg}"),
        }
    }
}

impl From<ZlibError> for FrameError { fn from(e: ZlibError) -> Self { Self::Zlib(e) } }
impl From<Amf3Error> for FrameError { fn from(e: Amf3Error) -> Self { Self::Amf3(e) } }

pub fn encode_client_lc_packet(raw_payload: &[u8], compress: bool) -> Vec<u8> {
    let body = if compress { zlib_compress(raw_payload) } else { raw_payload.to_vec() };
    let mut pkt = Vec::with_capacity(CLIENT_LC_HEADER_LEN + body.len());
    pkt.extend_from_slice(&(body.len() as u32).to_be_bytes());
    pkt.extend_from_slice(&[compress as u8, 1, 1, 1]);
    pkt.extend_from_slice(&compute_babeltime_md5(&body));
    pkt.extend_from_slice(&body);
    pkt
}

pub fn is_framed_lc_packet(data: &[u8]) -> bool {
    if data.len() < CLIENT_LC_HEADER_LEN {
        return false;
    }
    let body_len = u32::from_be_bytes(data[0..4].try_into().unwrap()) as usize;
    body_len == data.len() - CLIENT_LC_HEADER_LEN
        && data[4] <= 1
        && data[5..8] == [1, 1, 1]
        && data[8..24] == compute_babeltime_md5(&data[CLIENT_LC_HEADER_LEN..])
}

#[derive(Debug, Clone)]
pub struct DecodedClientPacket {
    pub body_len: u32,
    pub flags: [u8; 4],
    pub md5: [u8; 16],
    pub raw_amf3: Vec<u8>,
    pub value: Amf3Value,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum DecoderParserState {
    Idle,
    AwaitingLengthPrefix { buffered_bytes: usize },
    AwaitingLcHeader { declared_body_len: u32, buffered_bytes: usize },
    AwaitingFrameBody { declared_body_len: u32, buffered_body_bytes: usize },
}

impl fmt::Display for DecoderParserState {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match *self {
            Self::Idle => write!(f, "Idle"),
            Self::AwaitingLengthPrefix { buffered_bytes } => write!(f, "AwaitingLengthPrefix({buffered_bytes}/4B)"),
            Self::AwaitingLcHeader { declared_body_len, buffered_bytes } => write!(f, "AwaitingLcHeader(hdr={buffered_bytes}/24B, declared_body={declared_body_len}B)"),
            Self::AwaitingFrameBody { declared_body_len, buffered_body_bytes } => write!(f, "AwaitingFrameBody(body={buffered_body_bytes}/{declared_body_len}B)"),
        }
    }
}

pub struct ServerRxStreamDecoder {
    buf: Vec<u8>,
    read_offset: usize,
    max_body_len: usize,
    max_decompressed_len: usize,
}

impl Default for ServerRxStreamDecoder {
    fn default() -> Self { Self::new(MAX_SERVER_FRAME_BODY_LEN, MAX_SERVER_FRAME_BODY_LEN) }
}

impl ServerRxStreamDecoder {
    pub fn new(max_body_len: usize, max_decompressed_len: usize) -> Self {
        Self { buf: Vec::new(), read_offset: 0, max_body_len, max_decompressed_len }
    }

    pub fn buffered_len(&self) -> usize { self.buf.len().saturating_sub(self.read_offset) }

    pub fn parser_state(&self) -> DecoderParserState {
        let avail = self.buffered_len();
        if avail == 0 {
            return DecoderParserState::Idle;
        }
        if avail < 4 {
            return DecoderParserState::AwaitingLengthPrefix { buffered_bytes: avail };
        }
        let declared_body_len = u32::from_be_bytes(self.buf[self.read_offset..self.read_offset + 4].try_into().unwrap());
        if avail < CLIENT_LC_HEADER_LEN {
            DecoderParserState::AwaitingLcHeader { declared_body_len, buffered_bytes: avail }
        } else {
            DecoderParserState::AwaitingFrameBody { declared_body_len, buffered_body_bytes: avail - CLIENT_LC_HEADER_LEN }
        }
    }

    pub fn push_bytes(&mut self, chunk: &[u8]) -> Result<Vec<DecodedClientPacket>, FrameError> {
        if !chunk.is_empty() {
            self.buf.extend_from_slice(chunk);
        }
        let mut packets = Vec::new();
        loop {
            let avail = self.buf.len() - self.read_offset;
            if avail < 4 {
                break;
            }
            let hdr = &self.buf[self.read_offset..];
            let body_len = u32::from_be_bytes(hdr[0..4].try_into().unwrap());
            if body_len == 0 {
                self.clear();
                return Err(FrameError::ZeroLengthBody);
            }
            if (body_len as usize) > self.max_body_len {
                self.clear();
                return Err(FrameError::OversizedBody { declared: body_len, max: self.max_body_len });
            }
            if avail < CLIENT_LC_HEADER_LEN {
                break;
            }
            let flags: [u8; 4] = hdr[4..8].try_into().unwrap();
            if flags[0] > 1 || flags[1..4] != [1, 1, 1] {
                self.clear();
                return Err(FrameError::InvalidClientFlags(flags));
            }
            let total = CLIENT_LC_HEADER_LEN + (body_len as usize);
            if avail < total {
                break;
            }
            let md5: [u8; 16] = hdr[8..24].try_into().unwrap();
            let body = &hdr[CLIENT_LC_HEADER_LEN..total];
            let expected = compute_babeltime_md5(body);
            if md5 != expected {
                self.clear();
                return Err(FrameError::Md5Mismatch { expected, actual: md5 });
            }
            let raw_amf3 = if flags[0] != 0 {
                zlib_decompress_bounded(body, self.max_decompressed_len).inspect_err(|_| self.clear())?
            } else {
                body.to_vec()
            };
            let value = Amf3Decoder::decode(&raw_amf3).inspect_err(|_| self.clear())?;
            self.read_offset += total;
            packets.push(DecodedClientPacket { body_len, flags, md5, raw_amf3, value });
        }
        compact_cursor(&mut self.buf, &mut self.read_offset);
        Ok(packets)
    }

    pub fn clear(&mut self) {
        self.buf.clear();
        self.read_offset = 0;
    }
}

fn compact_cursor(buf: &mut Vec<u8>, off: &mut usize) {
    if *off > 0 {
        if *off >= buf.len() {
            buf.clear();
            *off = 0;
        } else if *off >= 4096 || *off * 2 >= buf.len() {
            buf.drain(..*off);
            *off = 0;
        }
    }
}

pub fn encode_server_single_frame(payload: &Amf3Value, compress: bool) -> Result<Vec<u8>, FrameError> {
    encode_server_raw_frame(&Amf3Encoder::encode(payload)?, compress, false)
}

pub fn encode_server_multi_frame(
    rets: &[Amf3Value],
    token: Option<&str>,
    server_time_sec: Option<i64>,
    compress: bool,
    encode_inner_as_bytes: bool,
) -> Result<Vec<u8>, FrameError> {
    let mut dense_items = Vec::with_capacity(rets.len());
    for item in rets {
        dense_items.push(if encode_inner_as_bytes { Amf3Value::String(Amf3Encoder::encode(item)?) } else { item.clone() });
    }
    let mut fields = vec![("ret", Amf3Value::dense_array(dense_items))];
    if let Some(tok) = token {
        fields.push(("token", Amf3Value::from_str(tok)));
    }
    if let Some(ts) = server_time_sec {
        fields.push(("time", Amf3Value::from_i64_auto(ts)));
    }
    encode_server_raw_frame(&Amf3Encoder::encode(&Amf3Value::anonymous_object(fields))?, compress, true)
}

pub fn encode_server_raw_frame(raw_amf3: &[u8], compress: bool, multi: bool) -> Result<Vec<u8>, FrameError> {
    if raw_amf3.is_empty() {
        return Err(FrameError::ZeroLengthBody);
    }
    let body = if compress { zlib_compress(raw_amf3) } else { raw_amf3.to_vec() };
    if body.is_empty() {
        return Err(FrameError::ZeroLengthBody);
    }
    let mut out = Vec::with_capacity(SERVER_RX_HEADER_LEN + body.len());
    out.extend_from_slice(&(body.len() as u32).to_be_bytes());
    out.extend_from_slice(&[0x00, compress as u8, multi as u8, 0x00]);
    out.extend_from_slice(&body);
    Ok(out)
}

pub fn build_rpc_response(err: &str, callback_name: &str, ret: Amf3Value, token: Option<&str>, server_time_sec: Option<i64>) -> Amf3Value {
    let mut entries = vec![
        ("err", Amf3Value::from_str(err)),
        ("callback", Amf3Value::anonymous_object(vec![("callbackName", Amf3Value::from_str(callback_name))])),
        ("ret", ret),
    ];
    if let Some(t) = token {
        entries.push(("token", Amf3Value::from_str(t)));
    }
    if let Some(ts) = server_time_sec {
        entries.push(("time", Amf3Value::from_i64_auto(ts)));
    }
    Amf3Value::anonymous_object(entries)
}

pub fn build_ping_response(server_time_sec: i64) -> Amf3Value {
    Amf3Value::anonymous_object(vec![("err", Amf3Value::from_str("ping")), ("time", Amf3Value::from_i64_auto(server_time_sec))])
}

#[derive(Debug, Clone)]
pub struct DispatchedRpcEvent {
    pub callback_name: String,
    pub err: String,
    pub ret: Amf3Value,
    pub was_push: bool,
}

#[derive(Debug, Clone)]
struct PendingRpcContext {
    is_push: bool,
    request_obj: Amf3Value,
}

pub struct Win32ClientSimulator {
    pub token: String,
    pub time_offset_sec: i64,
    pub m_id: u64,
    pub socket_closed: bool,
    pub close_reason: Option<&'static str>,
    pub message_boxes: Vec<String>,
    recv_buf: Vec<u8>,
    recv_cursor: usize,
    expected_body_len: u32,
    current_header: [u8; SERVER_RX_HEADER_LEN],
    contexts: HashMap<String, PendingRpcContext>,
}

impl Default for Win32ClientSimulator {
    fn default() -> Self { Self::new() }
}

impl Win32ClientSimulator {
    pub fn new() -> Self {
        Self {
            token: "0".into(),
            time_offset_sec: 0,
            m_id: 1,
            socket_closed: false,
            close_reason: None,
            message_boxes: Vec::new(),
            recv_buf: Vec::new(),
            recv_cursor: 0,
            expected_body_len: 0,
            current_header: [0u8; SERVER_RX_HEADER_LEN],
            contexts: HashMap::new(),
        }
    }

    pub fn reg_push_callback(&mut self, method: &str) {
        self.contexts.insert(method.to_string(), PendingRpcContext { is_push: true, request_obj: Amf3Value::Null });
    }

    fn make_req_obj(&self, method: &str, args: Amf3Value, cb: &str) -> Amf3Value {
        Amf3Value::anonymous_object(vec![
            ("method", Amf3Value::from_str(method)),
            ("args", args),
            ("token", Amf3Value::from_str(&self.token)),
            ("callback", Amf3Value::anonymous_object(vec![("callbackName", Amf3Value::from_str(cb))])),
        ])
    }

    pub fn build_send_msg(&mut self, method: &str, args: Amf3Value, compress: bool) -> (String, Vec<u8>) {
        self.m_id += 1;
        let cb = format!("{method}_{}", self.m_id);
        let req = self.make_req_obj(method, args, &cb);
        self.contexts.insert(cb.clone(), PendingRpcContext { is_push: false, request_obj: req.clone() });
        let raw = Amf3Encoder::encode(&req).expect("valid client request AMF3");
        (cb, encode_client_lc_packet(&raw, compress))
    }

    pub fn build_stat_msg(&self, args: Amf3Value) -> Vec<u8> {
        let req = self.make_req_obj("user.stat", args, "user.stat");
        encode_client_lc_packet(&Amf3Encoder::encode(&req).expect("valid stat AMF3"), true)
    }

    pub fn build_reconnect_replay_packets(&self) -> Vec<Vec<u8>> {
        let mut out = Vec::new();
        for ctx in self.contexts.values().filter(|c| !c.is_push) {
            if let Amf3Value::Object { class_name, dynamic, sealed, mut dynamic_members, externalizable } = ctx.request_obj.clone() {
                for (k, v) in &mut dynamic_members {
                    if k.as_slice() == b"token" {
                        *v = Amf3Value::from_str(&self.token);
                    }
                }
                let updated = Amf3Value::Object { class_name, dynamic, sealed, dynamic_members, externalizable };
                out.push(encode_client_lc_packet(&Amf3Encoder::encode(&updated).expect("valid replay AMF3"), true));
            }
        }
        out
    }

    pub fn pending_one_shot_count(&self) -> usize {
        self.contexts.values().filter(|c| !c.is_push).count()
    }

    pub fn receive_server_bytes(&mut self, chunk: &[u8], client_now_sec: i64) -> Result<Vec<DispatchedRpcEvent>, FrameError> {
        if self.socket_closed {
            return Err(FrameError::ClientSocketClosed(self.close_reason.unwrap_or("ALREADY_CLOSED")));
        }
        if !chunk.is_empty() {
            self.recv_buf.extend_from_slice(chunk);
        }
        let mut events = Vec::new();
        loop {
            let avail = self.recv_buf.len() - self.recv_cursor;
            if self.expected_body_len == 0 {
                if avail < SERVER_RX_HEADER_LEN {
                    break;
                }
                let hdr = &self.recv_buf[self.recv_cursor..self.recv_cursor + SERVER_RX_HEADER_LEN];
                let body_len = u32::from_be_bytes(hdr[0..4].try_into().unwrap());
                if body_len == 0 || (body_len as usize) > CLIENT_MAX_FRAME_BODY_LEN {
                    self.socket_closed = true;
                    self.close_reason = Some("HEAD_SCRIPT_ERROR");
                    self.recv_buf.clear();
                    self.recv_cursor = 0;
                    return Err(FrameError::ClientSocketClosed("HEAD_SCRIPT_ERROR"));
                }
                self.current_header.copy_from_slice(hdr);
                self.recv_cursor += SERVER_RX_HEADER_LEN;
                self.expected_body_len = body_len;
            }
            let needed = self.expected_body_len as usize;
            if self.recv_buf.len() - self.recv_cursor < needed {
                break;
            }
            let body = self.recv_buf[self.recv_cursor..self.recv_cursor + needed].to_vec();
            let head = self.current_header;
            self.recv_cursor += needed;
            self.expected_body_len = 0;
            self.on_body_data(&body, &head, client_now_sec, &mut events)?;
        }
        compact_cursor(&mut self.recv_buf, &mut self.recv_cursor);
        Ok(events)
    }

    fn on_body_data(&mut self, body: &[u8], head: &[u8; SERVER_RX_HEADER_LEN], client_now_sec: i64, events: &mut Vec<DispatchedRpcEvent>) -> Result<(), FrameError> {
        let raw_amf3 = if head[5] != 0 { zlib_decompress_bounded(body, CLIENT_MAX_FRAME_BODY_LEN)? } else { body.to_vec() };
        let data = Amf3Decoder::decode(&raw_amf3)?;
        let mut rets = Vec::new();

        if head[6] != 0 {
            match data.get_field("ret").ok_or_else(|| FrameError::LuaRuntimeCrash("Network.lua:112: attempt to get length of field 'ret' (a nil value)".into()))? {
                Amf3Value::Array { dense, .. } => {
                    for item in dense.iter().take(lua51_seq_len(dense)) {
                        match item {
                            Amf3Value::Null | Amf3Value::Undefined => {
                                return Err(FrameError::LuaRuntimeCrash("Network.lua:116: bad argument #1 to 'decode' (string expected, got nil)".into()));
                            }
                            tbl @ (Amf3Value::Array { .. } | Amf3Value::Object { .. }) => rets.push(tbl.clone()),
                            other => {
                                let bytes = other.as_lua_bytes().ok_or_else(|| FrameError::LuaRuntimeCrash("Network.lua:116: bad argument #1 to 'decode' (string expected)".into()))?;
                                rets.push(Amf3Decoder::decode(bytes)?);
                            }
                        }
                    }
                }
                Amf3Value::Object { .. } => {}
                _ => return Err(FrameError::LuaRuntimeCrash("Network.lua:112: attempt to get length of field 'ret' (not a table)".into())),
            }
        } else {
            rets.push(data.clone());
        }

        if let Some(s) = data.get_field("token").filter(|v| !matches!(v, Amf3Value::Null | Amf3Value::Undefined)).and_then(Amf3Value::as_str) {
            self.token = s.to_string();
        }
        if let Some(ts) = data.get_field("time").and_then(Amf3Value::as_f64) {
            self.time_offset_sec = (ts as i64) - client_now_sec;
        }
        if rets.is_empty() {
            return Err(FrameError::LuaRuntimeCrash("Network.lua:133: Logger.showFatal('onBodyData rets 不合法') (#rets == 0)".into()));
        }

        for ret in rets {
            let err_str = ret.get_field("err").and_then(Amf3Value::as_str);
            if err_str == Some("ping") {
                events.push(DispatchedRpcEvent { callback_name: "ping".into(), err: "ping".into(), ret: Amf3Value::Null, was_push: true });
                continue;
            }
            let cb_obj = ret.get_field("callback").ok_or_else(|| FrameError::LuaRuntimeCrash("Network.lua:146: attempt to index field 'callback' (a nil value)".into()))?;
            let cb_name = cb_obj
                .get_field("callbackName")
                .and_then(Amf3Value::as_str)
                .ok_or_else(|| FrameError::LuaRuntimeCrash("Network.lua:146: callbackName missing or non-string".into()))?
                .to_string();
            let err_owned = err_str
                .ok_or_else(|| FrameError::LuaRuntimeCrash("Network.lua:173: bad argument #5 to 'format' (string expected, got nil for ret.err)".into()))?
                .to_string();

            let was_push = self.contexts.get(&cb_name).map(|c| c.is_push);
            if was_push == Some(false) {
                self.contexts.remove(&cb_name);
            }
            if err_owned == "ok" {
                if let Some(is_push) = was_push {
                    events.push(DispatchedRpcEvent {
                        callback_name: cb_name,
                        err: err_owned,
                        ret: ret.get_field("ret").cloned().unwrap_or(Amf3Value::Null),
                        was_push: is_push,
                    });
                }
            } else {
                self.message_boxes.push(format!("callbackName: {cb_name} err: {err_owned}"));
                events.push(DispatchedRpcEvent {
                    callback_name: cb_name,
                    err: err_owned,
                    ret: ret.get_field("ret").cloned().unwrap_or(Amf3Value::Null),
                    was_push: false,
                });
            }
        }
        Ok(())
    }
}

fn lua51_seq_len(dense: &[Amf3Value]) -> usize {
    let is_nil = |idx1: usize| idx1 == 0 || idx1 > dense.len() || matches!(dense[idx1 - 1], Amf3Value::Null | Amf3Value::Undefined);
    if dense.is_empty() || is_nil(1) {
        return 0;
    }
    let mut j = dense.len();
    if !is_nil(j) {
        return j;
    }
    let mut i = 0usize;
    while j - i > 1 {
        let m = (i + j) / 2;
        if is_nil(m) { j = m; } else { i = m; }
    }
    i
}
