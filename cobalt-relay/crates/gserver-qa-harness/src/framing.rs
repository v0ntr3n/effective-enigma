#![forbid(unsafe_code)]

use std::collections::HashMap;
use std::fmt;

use gserver_protocol::error::{FrameError as ProtoFrameError, ProtocolError};
use gserver_protocol::frame::{
    encode_c2s_lcpacket, C2sFrameMode, C2sParserState, C2sWireKind, ClientRxDecoder, S2cFlags,
    ServerRxDecoder, ServerTxEncoder, C2S_LCPACKET_HEADER_SIZE, DEFAULT_MAX_FRAME_BODY_LEN,
    S2C_HEADER_SIZE,
};
use gserver_protocol::zlib::DEFAULT_MAX_DECOMPRESSED_SIZE;

use crate::amf3::{map_proto_amf3_error, Amf3Decoder, Amf3Encoder, Amf3Error, Amf3Value};
use crate::crypto::compute_babeltime_md5;
use crate::zlib::{map_proto_zlib_error, ZlibError};

pub const CLIENT_LC_HEADER_LEN: usize = C2S_LCPACKET_HEADER_SIZE;
pub const SERVER_RX_HEADER_LEN: usize = S2C_HEADER_SIZE;
pub const MAX_SERVER_FRAME_BODY_LEN: usize = DEFAULT_MAX_FRAME_BODY_LEN as usize;
pub const CLIENT_MAX_FRAME_BODY_LEN: usize = DEFAULT_MAX_DECOMPRESSED_SIZE;

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum FrameError {
    ZeroLengthBody,
    OversizedBody {
        declared: u32,
        max: usize,
    },
    InvalidClientFlags([u8; 4]),
    Md5Mismatch {
        expected: [u8; 16],
        actual: [u8; 16],
    },
    Zlib(ZlibError),
    Amf3(Amf3Error),
    ClientSocketClosed(&'static str),
    LuaRuntimeCrash(String),
}

impl fmt::Display for FrameError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::ZeroLengthBody => write!(f, "zero-length frame body (body_len == 0)"),
            Self::OversizedBody { declared, max } => write!(
                f,
                "oversized frame body {declared} bytes exceeds max {max} bytes"
            ),
            Self::InvalidClientFlags(fl) => write!(f, "invalid LCPacket flags {fl:?}"),
            Self::Md5Mismatch { .. } => write!(f, "BabelTime 16-byte MD5 integrity check failed"),
            Self::Zlib(e) => write!(f, "zlib decompression error: {e}"),
            Self::Amf3(e) => write!(f, "AMF3 codec error: {e}"),
            Self::ClientSocketClosed(reason) => write!(f, "Win32 CConnection closed: {reason}"),
            Self::LuaRuntimeCrash(msg) => {
                write!(f, "Win32 Lua runtime panic in Network.lua: {msg}")
            }
        }
    }
}

impl From<ZlibError> for FrameError {
    fn from(e: ZlibError) -> Self {
        Self::Zlib(e)
    }
}
impl From<Amf3Error> for FrameError {
    fn from(e: Amf3Error) -> Self {
        Self::Amf3(e)
    }
}

fn map_proto_frame_error(err: ProtocolError, max_body_len: usize) -> FrameError {
    match err {
        ProtocolError::Frame(ProtoFrameError::ZeroBodyLength) => FrameError::ZeroLengthBody,
        ProtocolError::Frame(ProtoFrameError::BodyTooLarge { body_len, .. }) => {
            FrameError::OversizedBody {
                declared: body_len,
                max: max_body_len,
            }
        }
        ProtocolError::Frame(ProtoFrameError::PayloadOverflow { len }) => {
            FrameError::OversizedBody {
                declared: u32::try_from(len).unwrap_or(u32::MAX),
                max: max_body_len,
            }
        }
        ProtocolError::Frame(ProtoFrameError::InvalidLcFlags(fl)) => {
            FrameError::InvalidClientFlags(fl)
        }
        ProtocolError::Frame(ProtoFrameError::Md5Mismatch {
            expected: wire_md5,
            actual: computed_md5,
        }) => FrameError::Md5Mismatch {
            expected: computed_md5,
            actual: wire_md5,
        },
        ProtocolError::Zlib(ze) => FrameError::Zlib(map_proto_zlib_error(ze)),
        ProtocolError::Amf3(ae) => FrameError::Amf3(map_proto_amf3_error(ae)),
        _ => FrameError::InvalidClientFlags([0; 4]),
    }
}

pub fn encode_client_lc_packet(raw_payload: &[u8], compress: bool) -> Vec<u8> {
    encode_c2s_lcpacket(raw_payload, compress).unwrap_or_else(|_| {
        let mut pkt = Vec::with_capacity(CLIENT_LC_HEADER_LEN);
        pkt.extend_from_slice(&0u32.to_be_bytes());
        pkt.extend_from_slice(&[u8::from(compress), 1, 1, 1]);
        pkt.extend_from_slice(&compute_babeltime_md5(&[]));
        pkt
    })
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
    AwaitingLengthPrefix {
        buffered_bytes: usize,
    },
    AwaitingLcHeader {
        declared_body_len: u32,
        buffered_bytes: usize,
    },
    AwaitingFrameBody {
        declared_body_len: u32,
        buffered_body_bytes: usize,
    },
}

impl fmt::Display for DecoderParserState {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match *self {
            Self::Idle => write!(f, "Idle"),
            Self::AwaitingLengthPrefix { buffered_bytes } => {
                write!(f, "AwaitingLengthPrefix({buffered_bytes}/4B)")
            }
            Self::AwaitingLcHeader {
                declared_body_len,
                buffered_bytes,
            } => write!(
                f,
                "AwaitingLcHeader(hdr={buffered_bytes}/24B, declared_body={declared_body_len}B)"
            ),
            Self::AwaitingFrameBody {
                declared_body_len,
                buffered_body_bytes,
            } => write!(
                f,
                "AwaitingFrameBody(body={buffered_body_bytes}/{declared_body_len}B)"
            ),
        }
    }
}

pub struct ServerRxStreamDecoder {
    inner: ClientRxDecoder,
    max_body_len: usize,
    max_decompressed_len: usize,
}

impl Default for ServerRxStreamDecoder {
    fn default() -> Self {
        Self::new(MAX_SERVER_FRAME_BODY_LEN, MAX_SERVER_FRAME_BODY_LEN)
    }
}

impl ServerRxStreamDecoder {
    pub fn new(max_body_len: usize, max_decompressed_len: usize) -> Self {
        let max_u32 = u32::try_from(max_body_len).unwrap_or(u32::MAX);
        Self {
            inner: ClientRxDecoder::new(C2sFrameMode::LcPacket24)
                .with_limits(max_u32, max_decompressed_len),
            max_body_len,
            max_decompressed_len,
        }
    }

    pub fn buffered_len(&self) -> usize {
        self.inner.buffered_len()
    }

    pub fn parser_state(&self) -> DecoderParserState {
        match self.inner.parser_state() {
            C2sParserState::Idle => DecoderParserState::Idle,
            C2sParserState::AwaitingLengthPrefix { buffered_bytes } => {
                DecoderParserState::AwaitingLengthPrefix { buffered_bytes }
            }
            C2sParserState::AwaitingHeader {
                declared_body_len,
                buffered_bytes,
            } => DecoderParserState::AwaitingLcHeader {
                declared_body_len,
                buffered_bytes,
            },
            C2sParserState::AwaitingBody {
                declared_body_len,
                buffered_bytes,
            } => DecoderParserState::AwaitingFrameBody {
                declared_body_len,
                buffered_body_bytes: buffered_bytes.saturating_sub(CLIENT_LC_HEADER_LEN),
            },
        }
    }

    pub fn push_bytes(&mut self, chunk: &[u8]) -> Result<Vec<DecodedClientPacket>, FrameError> {
        self.inner.feed(chunk);
        let mut packets = Vec::new();
        loop {
            let frame = match self.inner.next_frame() {
                Ok(Some(f)) => f,
                Ok(None) => break,
                Err(err) => {
                    let mapped = map_proto_frame_error(err, self.max_body_len);
                    self.clear();
                    return Err(mapped);
                }
            };
            let (compressed, md5) = match frame.kind {
                C2sWireKind::LcPacket24 { compressed, md5 } => (compressed, md5),
                C2sWireKind::Raw4Byte => (false, [0u8; 16]),
            };
            let value = Amf3Decoder::decode(&frame.amf3_payload).inspect_err(|_| self.clear())?;
            packets.push(DecodedClientPacket {
                body_len: frame.wire_body_len,
                flags: [u8::from(compressed), 1, 1, 1],
                md5,
                raw_amf3: frame.amf3_payload,
                value,
            });
        }
        Ok(packets)
    }

    pub fn clear(&mut self) {
        let max_u32 = u32::try_from(self.max_body_len).unwrap_or(u32::MAX);
        self.inner = ClientRxDecoder::new(C2sFrameMode::LcPacket24)
            .with_limits(max_u32, self.max_decompressed_len);
    }
}

pub fn encode_server_single_frame(
    payload: &Amf3Value,
    compress: bool,
) -> Result<Vec<u8>, FrameError> {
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
        dense_items.push(if encode_inner_as_bytes {
            Amf3Value::String(Amf3Encoder::encode(item)?)
        } else {
            item.clone()
        });
    }
    let mut fields = vec![("ret", Amf3Value::dense_array(dense_items))];
    if let Some(tok) = token {
        fields.push(("token", Amf3Value::from_str(tok)));
    }
    if let Some(ts) = server_time_sec {
        fields.push(("time", Amf3Value::from_i64_auto(ts)));
    }
    encode_server_raw_frame(
        &Amf3Encoder::encode(&Amf3Value::anonymous_object(fields))?,
        compress,
        true,
    )
}

pub fn encode_server_raw_frame(
    raw_amf3: &[u8],
    compress: bool,
    multi: bool,
) -> Result<Vec<u8>, FrameError> {
    if raw_amf3.is_empty() {
        return Err(FrameError::ZeroLengthBody);
    }
    ServerTxEncoder::new()
        .encode_frame(raw_amf3, S2cFlags::new(compress, multi))
        .map_err(|e| map_proto_frame_error(e, MAX_SERVER_FRAME_BODY_LEN))
}

pub fn build_rpc_response(
    err: &str,
    callback_name: &str,
    ret: Amf3Value,
    token: Option<&str>,
    server_time_sec: Option<i64>,
) -> Amf3Value {
    let mut entries = vec![
        ("err", Amf3Value::from_str(err)),
        (
            "callback",
            Amf3Value::anonymous_object(vec![("callbackName", Amf3Value::from_str(callback_name))]),
        ),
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
    Amf3Value::anonymous_object(vec![
        ("err", Amf3Value::from_str("ping")),
        ("time", Amf3Value::from_i64_auto(server_time_sec)),
    ])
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
    rx: ServerRxDecoder,
    contexts: HashMap<String, PendingRpcContext>,
}

impl Default for Win32ClientSimulator {
    fn default() -> Self {
        Self::new()
    }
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
            rx: ServerRxDecoder::new()
                .with_limits(CLIENT_MAX_FRAME_BODY_LEN as u32, CLIENT_MAX_FRAME_BODY_LEN),
            contexts: HashMap::new(),
        }
    }

    pub fn reg_push_callback(&mut self, method: &str) {
        self.contexts.insert(
            method.to_string(),
            PendingRpcContext {
                is_push: true,
                request_obj: Amf3Value::Null,
            },
        );
    }

    fn make_req_obj(&self, method: &str, args: Amf3Value, cb: &str) -> Amf3Value {
        Amf3Value::anonymous_object(vec![
            ("method", Amf3Value::from_str(method)),
            ("args", args),
            ("token", Amf3Value::from_str(&self.token)),
            (
                "callback",
                Amf3Value::anonymous_object(vec![("callbackName", Amf3Value::from_str(cb))]),
            ),
        ])
    }

    pub fn build_send_msg(
        &mut self,
        method: &str,
        args: Amf3Value,
        compress: bool,
    ) -> (String, Vec<u8>) {
        self.m_id += 1;
        let cb = format!("{method}_{}", self.m_id);
        let req = self.make_req_obj(method, args, &cb);
        self.contexts.insert(
            cb.clone(),
            PendingRpcContext {
                is_push: false,
                request_obj: req.clone(),
            },
        );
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
            if let Amf3Value::Object {
                class_name,
                dynamic,
                sealed,
                mut dynamic_members,
                externalizable,
            } = ctx.request_obj.clone()
            {
                for (k, v) in &mut dynamic_members {
                    if k.as_slice() == b"token" {
                        *v = Amf3Value::from_str(&self.token);
                    }
                }
                let updated = Amf3Value::Object {
                    class_name,
                    dynamic,
                    sealed,
                    dynamic_members,
                    externalizable,
                };
                out.push(encode_client_lc_packet(
                    &Amf3Encoder::encode(&updated).expect("valid replay AMF3"),
                    true,
                ));
            }
        }
        out
    }

    pub fn pending_one_shot_count(&self) -> usize {
        self.contexts.values().filter(|c| !c.is_push).count()
    }

    pub fn receive_server_bytes(
        &mut self,
        chunk: &[u8],
        client_now_sec: i64,
    ) -> Result<Vec<DispatchedRpcEvent>, FrameError> {
        if self.socket_closed {
            return Err(FrameError::ClientSocketClosed(
                self.close_reason.unwrap_or("ALREADY_CLOSED"),
            ));
        }
        self.rx.feed(chunk);
        let mut events = Vec::new();
        loop {
            let frame = match self.rx.next_frame() {
                Ok(Some(f)) => f,
                Ok(None) => break,
                Err(ProtocolError::Frame(
                    ProtoFrameError::ZeroBodyLength | ProtoFrameError::BodyTooLarge { .. },
                )) => {
                    self.socket_closed = true;
                    self.close_reason = Some("HEAD_SCRIPT_ERROR");
                    self.rx = ServerRxDecoder::new()
                        .with_limits(CLIENT_MAX_FRAME_BODY_LEN as u32, CLIENT_MAX_FRAME_BODY_LEN);
                    return Err(FrameError::ClientSocketClosed("HEAD_SCRIPT_ERROR"));
                }
                Err(err) => return Err(map_proto_frame_error(err, CLIENT_MAX_FRAME_BODY_LEN)),
            };
            self.on_body_data(
                &frame.payload,
                frame.flags.is_multi(),
                client_now_sec,
                &mut events,
            )?;
        }
        Ok(events)
    }

    fn on_body_data(
        &mut self,
        raw_amf3: &[u8],
        is_multi: bool,
        client_now_sec: i64,
        events: &mut Vec<DispatchedRpcEvent>,
    ) -> Result<(), FrameError> {
        let data = Amf3Decoder::decode(raw_amf3)?;
        let mut rets = Vec::new();

        if is_multi {
            match data.get_field("ret").ok_or_else(|| {
                FrameError::LuaRuntimeCrash(
                    "Network.lua:112: attempt to get length of field 'ret' (a nil value)".into(),
                )
            })? {
                Amf3Value::Array { dense, .. } => {
                    for item in dense.iter().take(lua51_seq_len(dense)) {
                        match item {
                            Amf3Value::Null | Amf3Value::Undefined => {
                                return Err(FrameError::LuaRuntimeCrash("Network.lua:116: bad argument #1 to 'decode' (string expected, got nil)".into()));
                            }
                            tbl @ (Amf3Value::Array { .. } | Amf3Value::Object { .. }) => {
                                rets.push(tbl.clone())
                            }
                            other => {
                                let bytes = other.as_lua_bytes().ok_or_else(|| FrameError::LuaRuntimeCrash("Network.lua:116: bad argument #1 to 'decode' (string expected)".into()))?;
                                rets.push(Amf3Decoder::decode(bytes)?);
                            }
                        }
                    }
                }
                Amf3Value::Object { .. } => {}
                _ => {
                    return Err(FrameError::LuaRuntimeCrash(
                        "Network.lua:112: attempt to get length of field 'ret' (not a table)"
                            .into(),
                    ))
                }
            }
        } else {
            rets.push(data.clone());
        }

        if let Some(s) = data
            .get_field("token")
            .filter(|v| !matches!(v, Amf3Value::Null | Amf3Value::Undefined))
            .and_then(Amf3Value::as_str)
        {
            self.token = s.to_string();
        }
        if let Some(ts) = data.get_field("time").and_then(Amf3Value::as_f64) {
            self.time_offset_sec = (ts as i64) - client_now_sec;
        }
        if rets.is_empty() {
            return Err(FrameError::LuaRuntimeCrash(
                "Network.lua:133: Logger.showFatal('onBodyData rets 不合法') (#rets == 0)".into(),
            ));
        }

        for ret in rets {
            let err_str = ret.get_field("err").and_then(Amf3Value::as_str);
            if err_str == Some("ping") {
                events.push(DispatchedRpcEvent {
                    callback_name: "ping".into(),
                    err: "ping".into(),
                    ret: Amf3Value::Null,
                    was_push: true,
                });
                continue;
            }
            let cb_obj = ret.get_field("callback").ok_or_else(|| {
                FrameError::LuaRuntimeCrash(
                    "Network.lua:146: attempt to index field 'callback' (a nil value)".into(),
                )
            })?;
            let cb_name = cb_obj
                .get_field("callbackName")
                .and_then(Amf3Value::as_str)
                .ok_or_else(|| {
                    FrameError::LuaRuntimeCrash(
                        "Network.lua:146: callbackName missing or non-string".into(),
                    )
                })?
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
                self.message_boxes
                    .push(format!("callbackName: {cb_name} err: {err_owned}"));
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
    let is_nil = |idx1: usize| {
        idx1 == 0
            || idx1 > dense.len()
            || matches!(dense[idx1 - 1], Amf3Value::Null | Amf3Value::Undefined)
    };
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
        if is_nil(m) {
            j = m;
        } else {
            i = m;
        }
    }
    i
}
