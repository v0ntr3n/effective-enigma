#![forbid(unsafe_code)]

use std::collections::HashMap;
use std::io::{self, Read, Write};
use std::net::{Shutdown, SocketAddr, TcpStream};
use std::sync::atomic::Ordering;
use std::sync::{Arc, Barrier, Mutex};
use std::thread;
use std::time::{Duration, Instant};

use gserver_qa_harness::amf3::{
    audit_lua_client_hazards, encode_buggy_truncated_u29_integer, read_u29, write_u29, Amf3Decoder,
    Amf3Encoder, Amf3Error, Amf3Value, LuaClientHazard, AMF3_INT_MAX, AMF3_INT_MIN, MARKER_ARRAY,
    MARKER_BYTE_ARRAY, MARKER_DOUBLE, MARKER_INTEGER, MARKER_OBJECT, MARKER_STRING,
    MAX_RECURSION_DEPTH,
};
use gserver_qa_harness::crypto::{
    bt_decrypt_asset, bt_encrypt_asset, compute_babeltime_md5, md5_hex,
    parse_tolerant_query_params, sign_platform_url, sort_url_params, verify_platform_url_signature,
    VNSG2_LIVE_SIGN_KEY,
};
use gserver_qa_harness::framing::{
    build_ping_response, build_rpc_response, encode_client_lc_packet, encode_server_multi_frame,
    encode_server_raw_frame, encode_server_single_frame, is_framed_lc_packet, DecoderParserState,
    FrameError, ServerRxStreamDecoder, Win32ClientSimulator, CLIENT_LC_HEADER_LEN,
    MAX_SERVER_FRAME_BODY_LEN, SERVER_RX_HEADER_LEN,
};
use gserver_qa_harness::fuzzer::{run_deterministic_fuzz_campaign, DEFAULT_FUZZ_SEED};
use gserver_qa_harness::http_gateway::{
    route_sdk_http_request, HttpGatewayConfig, HttpGatewayMetrics, HttpSdkGateway,
};
use gserver_qa_harness::server::{GameServerConfig, GameTcpServer, ShutdownReason};
use gserver_qa_harness::zlib::{
    adler32, craft_zlib_zero_bomb, zlib_compress, zlib_decompress_bounded, ZlibError,
};

fn wait_until<F: Fn() -> bool>(timeout: Duration, cond: F) {
    let deadline = Instant::now() + timeout;
    while Instant::now() < deadline && !cond() {
        thread::sleep(Duration::from_millis(5));
    }
}

fn is_expected_hostile_peer_cutoff(err: &io::Error) -> bool {
    matches!(
        err.kind(),
        io::ErrorKind::ConnectionReset
            | io::ErrorKind::ConnectionAborted
            | io::ErrorKind::BrokenPipe
    )
}

fn assert_zero_bytes_or_peer_cutoff<R: Read>(reader: &mut R, context: &str) {
    let mut probe = [0u8; 16];
    match reader.read(&mut probe) {
        Ok(0) => {}
        Ok(n) => panic!("{context}: server must emit 0 bytes, got {n}B"),
        Err(ref e) if is_expected_hostile_peer_cutoff(e) => {}
        Err(e) => panic!("{context}: unexpected socket read error: {e}"),
    }
}

fn connect_game(addr: SocketAddr, timeout_secs: u64) -> TcpStream {
    let s = TcpStream::connect(addr).unwrap();
    s.set_nodelay(true).unwrap();
    let d = Some(Duration::from_secs(timeout_secs));
    s.set_read_timeout(d).unwrap();
    s.set_write_timeout(d).unwrap();
    s
}

fn make_nested_amf3_bytes(levels: usize) -> Vec<u8> {
    let mut buf = [MARKER_ARRAY, 0x03, 0x01].repeat(levels);
    buf.extend_from_slice(&[MARKER_INTEGER, 0x2A]);
    buf
}

#[test]
fn test_u29_exact_boundaries_and_auto_double_promotion() {
    for &(val, expected_wire) in &[
        (-268_435_456, &[MARKER_INTEGER, 0xC0, 0x80, 0x80, 0x00][..]),
        (-1, &[MARKER_INTEGER, 0xFF, 0xFF, 0xFF, 0xFF]),
        (0, &[MARKER_INTEGER, 0x00]),
        (127, &[MARKER_INTEGER, 0x7F]),
        (128, &[MARKER_INTEGER, 0x81, 0x00]),
        (16_383, &[MARKER_INTEGER, 0xFF, 0x7F]),
        (16_384, &[MARKER_INTEGER, 0x81, 0x80, 0x00]),
        (2_097_151, &[MARKER_INTEGER, 0xFF, 0xFF, 0x7F]),
        (2_097_152, &[MARKER_INTEGER, 0x80, 0xC0, 0x80, 0x00]),
        (268_435_455, &[MARKER_INTEGER, 0xBF, 0xFF, 0xFF, 0xFF]),
    ] {
        let amf = Amf3Value::from_i64_auto(i64::from(val));
        assert_eq!(amf, Amf3Value::Integer(val));
        let wire = Amf3Encoder::encode(&amf).unwrap();
        assert_eq!(
            wire.as_slice(),
            expected_wire,
            "U29 wire mismatch for {val}"
        );
        assert_eq!(Amf3Decoder::decode(&wire).unwrap(), Amf3Value::Integer(val));
    }

    for &large in &[
        i64::from(AMF3_INT_MIN) - 1,
        i64::from(AMF3_INT_MAX) + 1,
        1_667_530_800,
        1_795_500_450,
        1_879_048_192,
        -1_795_500_450,
    ] {
        let amf = Amf3Value::from_i64_auto(large);
        assert_eq!(amf, Amf3Value::Double(large as f64));
        let wire = Amf3Encoder::encode(&amf).unwrap();
        assert_eq!(
            (wire[0], wire.len(), &wire[1..]),
            (MARKER_DOUBLE, 9, &(large as f64).to_be_bytes()[..])
        );
        assert_eq!(Amf3Decoder::decode(&wire).unwrap().as_i64(), Some(large));
    }

    let forced_wire = Amf3Encoder::encode(&Amf3Value::Integer(1_795_500_450)).unwrap();
    assert_eq!(
        (
            forced_wire[0],
            Amf3Decoder::decode(&forced_wire).unwrap().as_i64()
        ),
        (MARKER_DOUBLE, Some(1_795_500_450))
    );

    let nz_wire = Amf3Encoder::encode(&Amf3Value::from_lua_number(-0.0)).unwrap();
    assert_eq!(nz_wire[0], MARKER_DOUBLE);
    match Amf3Decoder::decode(&nz_wire).unwrap() {
        Amf3Value::Double(d) => assert!(d == 0.0 && d.is_sign_negative()),
        _ => panic!("expected Double(-0.0)"),
    }

    assert_eq!(
        Amf3Decoder::decode(&encode_buggy_truncated_u29_integer(1_795_500_450)).unwrap(),
        Amf3Value::Integer(184_887_714)
    );
    assert_eq!(
        Amf3Decoder::decode(&encode_buggy_truncated_u29_integer(0x7000_0000)).unwrap(),
        Amf3Value::Integer(-268_435_456)
    );

    let qid = 1_243_831_974_477_471_744_i64;
    assert_eq!(
        Amf3Value::from_i64_precision_safe(qid).as_str(),
        Some("1243831974477471744")
    );
    assert_eq!(
        audit_lua_client_hazards(&Amf3Value::Double(qid as f64)),
        vec![LuaClientHazard::UnsafeLargeFloatInteger]
    );
}

#[test]
fn test_amf3_empty_table_string_refs_bytearray_and_lua_nil_holes() {
    assert_eq!(
        Amf3Encoder::encode(&Amf3Value::empty_lua_table()).unwrap(),
        vec![MARKER_ARRAY, 0x01, 0x01]
    );
    let wire_map = Amf3Encoder::encode(&Amf3Value::anonymous_object(vec![(
        "err",
        Amf3Value::from_str("ok"),
    )]))
    .unwrap();
    assert_eq!(
        (&wire_map[0..3], *wire_map.last().unwrap()),
        (&[MARKER_OBJECT, 0x0B, 0x01][..], 0x01)
    );

    let arr_strs = Amf3Value::dense_array(vec![
        Amf3Value::from_str(""),
        Amf3Value::from_str("alpha"),
        Amf3Value::from_str(""),
        Amf3Value::from_str("alpha"),
    ]);
    let wire_strs = Amf3Encoder::encode(&arr_strs).unwrap();
    assert_eq!(
        wire_strs,
        vec![
            MARKER_ARRAY,
            (4 << 1) | 1,
            0x01,
            MARKER_STRING,
            0x01,
            MARKER_STRING,
            (5 << 1) | 1,
            b'a',
            b'l',
            b'p',
            b'h',
            b'a',
            MARKER_STRING,
            0x01,
            MARKER_STRING,
            0x00
        ]
    );
    assert_eq!(Amf3Decoder::decode(&wire_strs).unwrap(), arr_strs);

    let raw_mixed_refs = vec![
        MARKER_ARRAY,
        (4 << 1) | 1,
        0x01,
        MARKER_BYTE_ARRAY,
        (5 << 1) | 1,
        b'b',
        b'i',
        b'n',
        0x00,
        0xFF,
        MARKER_STRING,
        (5 << 1) | 1,
        b'h',
        b'e',
        b'l',
        b'l',
        b'o',
        MARKER_BYTE_ARRAY,
        1 << 1,
        MARKER_STRING,
        0,
    ];
    assert_eq!(
        Amf3Decoder::decode(&raw_mixed_refs).unwrap(),
        Amf3Value::dense_array(vec![
            Amf3Value::ByteArray(vec![b'b', b'i', b'n', 0x00, 0xFF]),
            Amf3Value::from_str("hello"),
            Amf3Value::ByteArray(vec![b'b', b'i', b'n', 0x00, 0xFF]),
            Amf3Value::from_str("hello"),
        ])
    );

    assert!(matches!(
        Amf3Decoder::decode(&[MARKER_STRING, 0x00]),
        Err(Amf3Error::InvalidStringRef { index: 0, .. })
    ));
    assert!(matches!(
        Amf3Decoder::decode(&[MARKER_ARRAY, 0x00]),
        Err(Amf3Error::InvalidObjectRef { index: 0, .. })
    ));
    assert!(matches!(
        Amf3Decoder::decode(&[MARKER_OBJECT, 0x01]),
        Err(Amf3Error::InvalidTraitRef { index: 0, .. })
    ));
    assert!(matches!(
        Amf3Decoder::decode(&[MARKER_ARRAY, 0xFF, 0xFF, 0xFF, 0xFF, 0x01]),
        Err(Amf3Error::UnexpectedEof { .. })
    ));

    let rpc = build_rpc_response(
        "ok",
        "user.getUser_2",
        Amf3Value::empty_lua_table(),
        None,
        None,
    );
    let hole_at_1 = Amf3Value::anonymous_object(vec![(
        "ret",
        Amf3Value::dense_array(vec![Amf3Value::Null, rpc.clone()]),
    )]);
    assert_eq!(
        audit_lua_client_hazards(&hole_at_1),
        vec![LuaClientHazard::DenseArrayNilHole { lua_index: 1 }]
    );
    let raw_hole_1 =
        encode_server_raw_frame(&Amf3Encoder::encode(&hole_at_1).unwrap(), true, true).unwrap();
    assert!(
        matches!(Win32ClientSimulator::new().receive_server_bytes(&raw_hole_1, 1_795_500_450), Err(FrameError::LuaRuntimeCrash(msg)) if msg.contains("#rets == 0"))
    );

    let hole_at_2 = Amf3Value::anonymous_object(vec![(
        "ret",
        Amf3Value::dense_array(vec![rpc.clone(), Amf3Value::Undefined, rpc]),
    )]);
    let raw_hole_2 =
        encode_server_raw_frame(&Amf3Encoder::encode(&hole_at_2).unwrap(), false, true).unwrap();
    assert!(
        matches!(Win32ClientSimulator::new().receive_server_bytes(&raw_hole_2, 1_795_500_450), Err(FrameError::LuaRuntimeCrash(msg)) if msg.contains("got nil"))
    );
}

#[test]
fn test_asymmetric_framing_and_off_by_one_flag_traps() {
    let mut client = Win32ClientSimulator::new();
    client.reg_push_callback("push.mail.new");
    let (cb_name, tx_pkt) = client.build_send_msg("user.login", Amf3Value::empty_lua_table(), true);
    assert_eq!(cb_name, "user.login_2");
    assert!(is_framed_lc_packet(&tx_pkt));
    assert_eq!(tx_pkt[4..8], [1, 1, 1, 1]);

    client.token = "reconnected_tok_999".into();
    let replayed = client.build_reconnect_replay_packets();
    assert_eq!(replayed.len(), 1);
    let replayed_decoded = ServerRxStreamDecoder::default()
        .push_bytes(&replayed[0])
        .unwrap();
    assert_eq!(
        replayed_decoded[0]
            .value
            .get_field("token")
            .and_then(Amf3Value::as_str),
        Some("reconnected_tok_999")
    );

    for &(compress, multi, nested_bytes) in &[
        (false, false, false),
        (true, false, false),
        (false, true, false),
        (true, true, false),
        (true, true, true),
    ] {
        let mut sim = Win32ClientSimulator::new();
        sim.reg_push_callback("push.mail.new");
        let (cb, _) = sim.build_send_msg("user.getUser", Amf3Value::empty_lua_table(), true);
        let reply = build_rpc_response(
            "ok",
            &cb,
            Amf3Value::anonymous_object(vec![("silver", Amf3Value::from_i64_auto(900_000_000))]),
            Some("tok_abc"),
            Some(1_795_500_455),
        );
        let wire = if multi {
            let push = build_rpc_response(
                "ok",
                "push.mail.new",
                Amf3Value::anonymous_object(vec![("count", Amf3Value::Integer(3))]),
                None,
                None,
            );
            encode_server_multi_frame(
                &[reply, push],
                Some("tok_abc"),
                Some(1_795_500_455),
                compress,
                nested_bytes,
            )
            .unwrap()
        } else {
            encode_server_single_frame(&reply, compress).unwrap()
        };
        assert_eq!(wire[4..8], [0, u8::from(compress), u8::from(multi), 0]);
        let events = sim.receive_server_bytes(&wire, 1_795_500_450).unwrap();
        assert_eq!(
            (
                sim.token.as_str(),
                sim.time_offset_sec,
                sim.pending_one_shot_count(),
                events.len()
            ),
            ("tok_abc", 5, 0, if multi { 2 } else { 1 })
        );
    }

    let valid_resp = build_ping_response(1_795_500_450);
    let mut off_by_one_frame = encode_server_single_frame(&valid_resp, true).unwrap();
    off_by_one_frame[4] = 1;
    off_by_one_frame[5] = 0;
    assert!(matches!(
        Win32ClientSimulator::new().receive_server_bytes(&off_by_one_frame, 1_795_500_450),
        Err(FrameError::Amf3(Amf3Error::UnsupportedMarker {
            marker: 0x78,
            offset: 0
        }))
    ));

    let wrong_24b = encode_client_lc_packet(&Amf3Encoder::encode(&valid_resp).unwrap(), true);
    assert!(Win32ClientSimulator::new()
        .receive_server_bytes(&wrong_24b, 1_795_500_450)
        .is_err());

    let mut bad_sim3 = Win32ClientSimulator::new();
    assert_eq!(
        bad_sim3
            .receive_server_bytes(&[0u8; SERVER_RX_HEADER_LEN], 1_795_500_450)
            .unwrap_err(),
        FrameError::ClientSocketClosed("HEAD_SCRIPT_ERROR")
    );
    assert!(bad_sim3.socket_closed);

    let missing_cb_wire = encode_server_single_frame(
        &Amf3Value::anonymous_object(vec![("err", Amf3Value::from_str("ok"))]),
        false,
    )
    .unwrap();
    assert!(
        matches!(Win32ClientSimulator::new().receive_server_bytes(&missing_cb_wire, 1_795_500_450), Err(FrameError::LuaRuntimeCrash(msg)) if msg.contains("field 'callback'"))
    );
}

#[test]
fn test_nested_amf3_bombs_corrupted_zlib_and_16mib_dos_guards() {
    assert!(Amf3Decoder::decode(&make_nested_amf3_bytes(MAX_RECURSION_DEPTH)).is_ok());
    assert_eq!(
        Amf3Decoder::decode(&make_nested_amf3_bytes(MAX_RECURSION_DEPTH + 1)),
        Err(Amf3Error::MaxDepthExceeded {
            depth: MAX_RECURSION_DEPTH + 1
        })
    );
    assert!(matches!(
        Amf3Decoder::decode(&make_nested_amf3_bytes(10_000)),
        Err(Amf3Error::MaxDepthExceeded { .. })
    ));

    let mut dec = ServerRxStreamDecoder::default();
    for declared in [(MAX_SERVER_FRAME_BODY_LEN as u32) + 1, u32::MAX] {
        assert_eq!(
            dec.push_bytes(&declared.to_be_bytes()).unwrap_err(),
            FrameError::OversizedBody {
                declared,
                max: MAX_SERVER_FRAME_BODY_LEN
            }
        );
    }

    assert_eq!(
        zlib_decompress_bounded(&[0x78, 0x9C, 0x03], 1024),
        Err(ZlibError::TruncatedHeader)
    );
    assert_eq!(
        zlib_decompress_bounded(&[0x79, 0x9C, 0, 0, 0, 1], 1024),
        Err(ZlibError::InvalidCompressionMethod(9))
    );
    assert_eq!(
        zlib_decompress_bounded(&[0x78, 0x00, 0, 0, 0, 1], 1024),
        Err(ZlibError::HeaderChecksumFailed)
    );
    assert_eq!(
        zlib_decompress_bounded(&[0x78, 0x9C, 0x07, 0x00, 0x00, 0x00, 0x01], 1024),
        Err(ZlibError::ReservedBlockType)
    );

    let mut bad_adler = zlib_compress(b"BabelTime_GCLIENT_vnsg2_payload");
    *bad_adler.last_mut().unwrap() ^= 0xFF;
    assert!(matches!(
        zlib_decompress_bounded(&bad_adler, 1024),
        Err(ZlibError::Adler32Mismatch { .. })
    ));

    let z_bomb = craft_zlib_zero_bomb(MAX_SERVER_FRAME_BODY_LEN + 4096);
    assert!(z_bomb.len() < 150_000);
    assert_eq!(
        zlib_decompress_bounded(&z_bomb, MAX_SERVER_FRAME_BODY_LEN),
        Err(ZlibError::OutputLimitExceeded {
            limit: MAX_SERVER_FRAME_BODY_LEN
        })
    );

    let mut framed_bomb = Vec::with_capacity(CLIENT_LC_HEADER_LEN + z_bomb.len());
    framed_bomb.extend_from_slice(&(z_bomb.len() as u32).to_be_bytes());
    framed_bomb.extend_from_slice(&[1, 1, 1, 1]);
    framed_bomb.extend_from_slice(&compute_babeltime_md5(&z_bomb));
    framed_bomb.extend_from_slice(&z_bomb);
    assert_eq!(
        ServerRxStreamDecoder::default()
            .push_bytes(&framed_bomb)
            .unwrap_err(),
        FrameError::Zlib(ZlibError::OutputLimitExceeded {
            limit: MAX_SERVER_FRAME_BODY_LEN
        })
    );

    let payload = b"StoredBlockTest_GCLIENT";
    let plen = payload.len() as u16;
    let mut stored_zlib = vec![0x78, 0x01, 0x01];
    stored_zlib.extend_from_slice(&plen.to_le_bytes());
    stored_zlib.extend_from_slice(&(!plen).to_le_bytes());
    stored_zlib.extend_from_slice(payload);
    stored_zlib.extend_from_slice(&adler32(payload).to_be_bytes());
    assert_eq!(
        zlib_decompress_bounded(&stored_zlib, 1024).unwrap(),
        payload
    );

    let mut tmp = Vec::new();
    for &u in &[
        0u32,
        0x7F,
        0x80,
        0x3FFF,
        0x4000,
        0x1F_FFFF,
        0x20_0000,
        0x1FFF_FFFF,
    ] {
        tmp.clear();
        write_u29(&mut tmp, u);
        let mut p = 0;
        assert_eq!((read_u29(&tmp, &mut p).unwrap(), p), (u, tmp.len()));
    }
}

#[test]
fn test_bt_platform_win32_live_signatures_empty_query_segments_and_bt_decrypt() {
    for url in [
        "http://127.0.0.1:8080/phone/applereview/?uuid=21a23244ed44810da2d40c6d4455e686&pl=android&os=android&gn=vnsg2&version=1.0.34&time=1795500444&sign=ae1afadf7779b11b79ca86e9d7fc72c7",
        "http://127.0.0.1:8080/phone/serverlist/?uuid=21a23244ed44810da2d40c6d4455e686&pl=android&os=android&gn=vnsg2&packageVersion=1.0.34&scriptVersion=1.0.1194&time=1795500444&sign=364dfa193b076f7ab50b8c4ce17bec20",
        "http://127.0.0.1:8080/phone/supernotice/?uuid=21a23244ed44810da2d40c6d4455e686&pl=android&os=android&gn=vnsg2&action=get&browser_width=221.5&reserve01=1&reserve02=1&returntype=tpl&serverKey=2901000&time=1795500446&sign=c9ee3c6c503be557a3b1c67757f447b1",
        "http://127.0.0.1:8080/phone/login?userid=1243831974477471744&sessionid=SID_56921a50f34cf49824123bfd56a62d70bb1e51795440318446&pl=android&os=android&gn=vnsg2&bind=21a23244ed44810da2d40c6d4455e686&uuid=21a23244ed44810da2d40c6d4455e686&country=VN&time=1795500447&sign=ff287c962a529dc40aa76175968273fd",
        "http://127.0.0.1:8080/phone/loginrole/?uuid=21a23244ed44810da2d40c6d4455e686&pl=android&os=android&gn=vnsg2&pid=636df6782106606d&time=1795500448&sign=b2b3ac6177ec9380f0713f304bb49429",
        "http://127.0.0.1:8080/phone/gethash/?pid=636df6782106606d&uuid=21a23244ed44810da2d40c6d4455e686&pl=android&os=android&gn=vnsg2&group_id=2900161&time=1795500451&sign=57d777266bf1346b90118e5127550da4",
    ] {
        verify_platform_url_signature(url, VNSG2_LIVE_SIGN_KEY).unwrap();
    }

    let with_empty_seg =
        "http://127.0.0.1:18080/phone/gethash/?&pid=636df6782106606d&&uuid=abc&gn=vnsg2";
    let clean_seg = "http://127.0.0.1:18080/phone/gethash/?pid=636df6782106606d&uuid=abc&gn=vnsg2";
    assert_eq!(sort_url_params(with_empty_seg), sort_url_params(clean_seg));
    let signed_weird = sign_platform_url(with_empty_seg, 1_795_500_451, VNSG2_LIVE_SIGN_KEY);
    verify_platform_url_signature(&signed_weird, VNSG2_LIVE_SIGN_KEY).unwrap();

    let sim_empty_pid = "http://127.0.0.1:18080/phone/gethash/?pid=&uuid=abc&gn=vnsg2";
    assert!(sort_url_params(sim_empty_pid).contains("pid="));
    verify_platform_url_signature(
        &sign_platform_url(sim_empty_pid, 1_795_500_451, VNSG2_LIVE_SIGN_KEY),
        VNSG2_LIVE_SIGN_KEY,
    )
    .unwrap();
    assert_eq!(
        parse_tolerant_query_params(&signed_weird)
            .get("pid")
            .map(String::as_str),
        Some("636df6782106606d")
    );

    let cfg = HttpGatewayConfig {
        enforce_signature: true,
        ..HttpGatewayConfig::default()
    };
    let (metrics, sessions) = (HttpGatewayMetrics::default(), Mutex::new(HashMap::new()));
    let login_url = sign_platform_url(
        "/phone/login?userid=1243831974477471744&sessionid=SID_tok&pl=android&os=android&gn=vnsg2",
        1_795_500_447,
        &cfg.sign_key,
    );
    let (st, set_cookie, login_body) =
        route_sdk_http_request(&login_url, None, &cfg, &metrics, &sessions);
    assert_eq!(st, 200);
    let cookie_pair = set_cookie.unwrap().split(';').next().unwrap().to_string();
    let expected_pid = md5_hex(b"gserver_pid_1243831974477471744")[..16].to_string();
    assert!(login_body.contains(&expected_pid));

    let gethash_url = sign_platform_url(
        "/phone/gethash/?&pid=&uuid=21a23244ed44810da2d40c6d4455e686&group_id=2900161",
        1_795_500_451,
        &cfg.sign_key,
    );
    let (st2, _, hash_body) =
        route_sdk_http_request(&gethash_url, Some(&cookie_pair), &cfg, &metrics, &sessions);
    assert_eq!(st2, 200);
    assert!(
        hash_body.contains(&format!("\"pid\":\"{expected_pid}\""))
            && hash_body.contains("\"host\":\"127.0.0.1\"")
            && hash_body.contains("\"port\":18160")
    );

    let sample = b"local zipped, multi = string.byte(head, 6, 7); -- Network.lua";
    for key_idx in 0u8..16u8 {
        assert_eq!(
            bt_decrypt_asset(&bt_encrypt_asset(sample, key_idx).unwrap()).unwrap(),
            sample
        );
    }
}

#[test]
fn test_tcp_scenario_1_valid_1byte_fragmented_packets() {
    for &read_timeout_ms in &[300u64, 1500u64] {
        let cfg = GameServerConfig {
            read_timeout: Duration::from_millis(read_timeout_ms),
            ..GameServerConfig::default()
        };
        let mut server = GameTcpServer::start("127.0.0.1:0", cfg).unwrap();
        let mut stream = connect_game(server.local_addr(), 5);

        let mut sim = Win32ClientSimulator::new();
        sim.reg_push_callback("push.reward.update");
        let (cb1, pkt1) = sim.build_send_msg("user.login", Amf3Value::empty_lua_table(), true);
        let (cb2, pkt2) = sim.build_send_msg("qa.multiBurst", Amf3Value::empty_lua_table(), false);
        let (cb3, pkt3) = sim.build_send_msg("user.getUser", Amf3Value::empty_lua_table(), true);

        let expected_rx_bytes = (pkt1.len() + pkt2.len() + pkt3.len()) as u64;
        for &b in pkt1.iter().chain(pkt2.iter()).chain(pkt3.iter()) {
            stream.write_all(&[b]).unwrap();
        }
        stream.flush().unwrap();

        let (mut received_events, mut one_byte, mut total_s2c_bytes) =
            (Vec::with_capacity(4), [0u8; 1], 0u64);
        while received_events.len() < 4 {
            assert_eq!(stream.read(&mut one_byte).unwrap(), 1);
            total_s2c_bytes += 1;
            received_events.extend(sim.receive_server_bytes(&one_byte, 1_795_500_450).unwrap());
        }
        assert_eq!(
            (
                received_events[0].callback_name.as_str(),
                received_events[1].callback_name.as_str()
            ),
            (cb1.as_str(), cb2.as_str())
        );
        assert_eq!(
            (
                received_events[2].callback_name.as_str(),
                received_events[2].was_push,
                received_events[3].callback_name.as_str()
            ),
            ("push.reward.update", true, cb3.as_str())
        );
        assert_eq!(sim.pending_one_shot_count(), 0);

        stream.shutdown(Shutdown::Write).unwrap();
        assert_eq!(stream.read(&mut [0u8; 8]).unwrap(), 0);
        drop(stream);

        let tel = Arc::clone(server.telemetry());
        server.stop();
        assert_eq!(
            (
                tel.clean_truncated_disconnects.load(Ordering::Acquire),
                tel.lua_hazard_violations.load(Ordering::Acquire),
                tel.valid_rpcs_handled.load(Ordering::Acquire)
            ),
            (0, 0, 3)
        );
        let rec = tel.connection_record(1).unwrap();
        assert_eq!(
            (
                rec.rx_bytes_total,
                rec.tx_bytes_total,
                rec.frames_decoded,
                rec.frames_sent,
                rec.final_parser_state,
                rec.shutdown_reason
            ),
            (
                expected_rx_bytes,
                total_s2c_bytes,
                3,
                3,
                DecoderParserState::Idle,
                ShutdownReason::CleanClientEof
            )
        );
    }
}

#[test]
fn test_tcp_scenario_2_valid_64_rpc_pipelined_burst() {
    let mut server = GameTcpServer::start("127.0.0.1:0", GameServerConfig::default()).unwrap();
    let mut stream = connect_game(server.local_addr(), 5);
    let (mut sim, mut burst, mut expected_cbs) = (
        Win32ClientSimulator::new(),
        Vec::new(),
        Vec::with_capacity(64),
    );
    for idx in 0..64 {
        let (cb, pkt) = sim.build_send_msg(
            "bag.bagInfo",
            Amf3Value::anonymous_object(vec![("slot", Amf3Value::Integer(idx))]),
            idx % 2 == 0,
        );
        expected_cbs.push(cb);
        burst.extend_from_slice(&pkt);
    }
    stream.write_all(&burst).unwrap();
    stream.flush().unwrap();

    let (mut all_events, mut rbuf, mut total_s2c_bytes) =
        (Vec::with_capacity(64), [0u8; 4096], 0u64);
    while all_events.len() < 64 {
        let n = stream.read(&mut rbuf).unwrap();
        assert!(n > 0);
        total_s2c_bytes += n as u64;
        all_events.extend(sim.receive_server_bytes(&rbuf[..n], 1_795_500_450).unwrap());
    }
    assert_eq!(
        all_events
            .into_iter()
            .map(|e| e.callback_name)
            .collect::<Vec<_>>(),
        expected_cbs
    );
    assert_eq!(sim.pending_one_shot_count(), 0);

    stream.shutdown(Shutdown::Write).unwrap();
    assert_eq!(stream.read(&mut [0u8; 8]).unwrap(), 0);
    drop(stream);

    let tel = Arc::clone(server.telemetry());
    server.stop();
    assert_eq!(
        (
            tel.valid_rpcs_handled.load(Ordering::Acquire),
            tel.clean_truncated_disconnects.load(Ordering::Acquire),
            tel.lua_hazard_violations.load(Ordering::Acquire)
        ),
        (64, 0, 0)
    );
    let rec = tel.connection_record(1).unwrap();
    assert_eq!(
        (
            rec.rx_bytes_total,
            rec.tx_bytes_total,
            rec.frames_decoded,
            rec.frames_sent,
            rec.final_parser_state,
            rec.shutdown_reason
        ),
        (
            burst.len() as u64,
            total_s2c_bytes,
            64,
            64,
            DecoderParserState::Idle,
            ShutdownReason::CleanClientEof
        )
    );
}

#[test]
fn test_tcp_scenario_3_truncated_frame_shutdown_and_idle_timeout() {
    let partial_timeout = Duration::from_millis(120);
    let mut server = GameTcpServer::start(
        "127.0.0.1:0",
        GameServerConfig {
            read_timeout: partial_timeout,
            ..GameServerConfig::default()
        },
    )
    .unwrap();
    let addr = server.local_addr();

    let sample_pkt = encode_client_lc_packet(
        &Amf3Encoder::encode(&Amf3Value::anonymous_object(vec![(
            "method",
            Amf3Value::from_str("ping"),
        )]))
        .unwrap(),
        true,
    );
    let declared_body_len =
        u32::from_be_bytes([sample_pkt[0], sample_pkt[1], sample_pkt[2], sample_pkt[3]]);

    for &cut in &[1usize, 10, CLIENT_LC_HEADER_LEN, sample_pkt.len() - 2] {
        let mut s = connect_game(addr, 3);
        s.write_all(&sample_pkt[..cut]).unwrap();
        s.flush().unwrap();
        if let Err(ref e) = s.shutdown(Shutdown::Write) {
            assert!(is_expected_hostile_peer_cutoff(e));
        }
        assert_zero_bytes_or_peer_cutoff(&mut s, "Scenario 3 Part A");
    }

    let mut stalled_hdr = connect_game(addr, 3);
    stalled_hdr.write_all(&sample_pkt[..12]).unwrap();
    stalled_hdr.flush().unwrap();

    let body_stall_cut = CLIENT_LC_HEADER_LEN + 2;
    let mut stalled_body = connect_game(addr, 3);
    stalled_body
        .write_all(&sample_pkt[..body_stall_cut])
        .unwrap();
    stalled_body.flush().unwrap();

    let tel = Arc::clone(server.telemetry());
    wait_until(Duration::from_secs(5), || {
        tel.clean_truncated_disconnects.load(Ordering::Acquire) == 6
    });
    assert_zero_bytes_or_peer_cutoff(&mut stalled_hdr, "Scenario 3 Part B hdr");
    assert_zero_bytes_or_peer_cutoff(&mut stalled_body, "Scenario 3 Part B body");
    drop((stalled_hdr, stalled_body));

    server.stop();
    assert_eq!(tel.clean_truncated_disconnects.load(Ordering::Acquire), 6);
    let records = tel.connection_records();
    assert_eq!(records.len(), 6);

    let last_cut = sample_pkt.len() - 2;
    for (idx, exp_reason, exp_state) in [
        (
            0,
            ShutdownReason::TruncatedFrameEof { buffered_bytes: 1 },
            DecoderParserState::AwaitingLengthPrefix { buffered_bytes: 1 },
        ),
        (
            1,
            ShutdownReason::TruncatedFrameEof { buffered_bytes: 10 },
            DecoderParserState::AwaitingLcHeader {
                declared_body_len,
                buffered_bytes: 10,
            },
        ),
        (
            2,
            ShutdownReason::TruncatedFrameEof {
                buffered_bytes: CLIENT_LC_HEADER_LEN,
            },
            DecoderParserState::AwaitingFrameBody {
                declared_body_len,
                buffered_body_bytes: 0,
            },
        ),
        (
            3,
            ShutdownReason::TruncatedFrameEof {
                buffered_bytes: last_cut,
            },
            DecoderParserState::AwaitingFrameBody {
                declared_body_len,
                buffered_body_bytes: last_cut - CLIENT_LC_HEADER_LEN,
            },
        ),
    ] {
        assert_eq!(
            (
                &records[idx].shutdown_reason,
                records[idx].final_parser_state
            ),
            (&exp_reason, exp_state)
        );
    }

    let (mut saw_hdr_timeout, mut saw_body_timeout) = (false, false);
    for rec in &records[4..6] {
        match (&rec.shutdown_reason, rec.final_parser_state) {
            (
                ShutdownReason::IdleTimeoutTruncatedFrame {
                    buffered_bytes: 12,
                    idle_ms,
                },
                DecoderParserState::AwaitingLcHeader {
                    declared_body_len: dlen,
                    buffered_bytes: 12,
                },
            ) => {
                assert!(
                    *idle_ms >= partial_timeout.as_millis() as u64 && dlen == declared_body_len
                );
                saw_hdr_timeout = true;
            }
            (
                ShutdownReason::IdleTimeoutTruncatedFrame {
                    buffered_bytes,
                    idle_ms,
                },
                DecoderParserState::AwaitingFrameBody {
                    declared_body_len: dlen,
                    buffered_body_bytes: 2,
                },
            ) if *buffered_bytes == body_stall_cut => {
                assert!(
                    *idle_ms >= partial_timeout.as_millis() as u64 && dlen == declared_body_len
                );
                saw_body_timeout = true;
            }
            other => panic!("unexpected stalled record: {other:?}"),
        }
    }
    assert!(saw_hdr_timeout && saw_body_timeout);
}

#[test]
fn test_tcp_scenario_4_oversized_frame_rejection() {
    let mut server = GameTcpServer::start("127.0.0.1:0", GameServerConfig::default()).unwrap();
    let addr = server.local_addr();
    let declared_a = (MAX_SERVER_FRAME_BODY_LEN as u32) + 42;

    {
        let mut s = connect_game(addr, 3);
        let mut fake_hdr = [0u8; CLIENT_LC_HEADER_LEN];
        fake_hdr[0..4].copy_from_slice(&declared_a.to_be_bytes());
        fake_hdr[4..8].copy_from_slice(&[1, 1, 1, 1]);
        s.write_all(&fake_hdr).unwrap();
        s.flush().unwrap();
        let _ = s.shutdown(Shutdown::Write);
        assert_zero_bytes_or_peer_cutoff(&mut s, "oversized hdr");
    }
    {
        let mut s = connect_game(addr, 3);
        let mut max_hdr = [0u8; CLIENT_LC_HEADER_LEN];
        max_hdr[0..4].copy_from_slice(&u32::MAX.to_be_bytes());
        max_hdr[4..8].copy_from_slice(&[1, 1, 1, 1]);
        s.write_all(&max_hdr).unwrap();
        let chunk = [0xA5u8; 4096];
        for _ in 0..32 {
            match s.write_all(&chunk) {
                Ok(()) => thread::sleep(Duration::from_millis(1)),
                Err(ref e) if is_expected_hostile_peer_cutoff(e) => break,
                Err(e) => panic!("unexpected flood write error: {e}"),
            }
        }
        assert_zero_bytes_or_peer_cutoff(&mut s, "oversized flood");
    }

    let tel = Arc::clone(server.telemetry());
    wait_until(Duration::from_secs(5), || {
        tel.rejected_oversized_frames.load(Ordering::Acquire) == 2
    });
    server.stop();
    assert_eq!(
        (
            tel.rejected_oversized_frames.load(Ordering::Acquire),
            tel.valid_rpcs_handled.load(Ordering::Acquire)
        ),
        (2, 0)
    );
    let records = tel.connection_records();
    assert_eq!(records.len(), 2);
    for (idx, decl) in [(0, declared_a), (1, u32::MAX)] {
        assert_eq!(
            (
                records[idx].frames_decoded,
                records[idx].tx_bytes_total,
                &records[idx].shutdown_reason
            ),
            (
                0,
                0,
                &ShutdownReason::OversizedFrame {
                    declared: decl,
                    max: MAX_SERVER_FRAME_BODY_LEN
                }
            )
        );
    }
}

#[test]
fn test_tcp_scenario_5_server_availability_after_malformed_connections() {
    let mut server = GameTcpServer::start(
        "127.0.0.1:0",
        GameServerConfig {
            read_timeout: Duration::from_millis(120),
            ..GameServerConfig::default()
        },
    )
    .unwrap();
    let addr = server.local_addr();
    let valid_ping_pkt = encode_client_lc_packet(
        &Amf3Encoder::encode(&Amf3Value::anonymous_object(vec![(
            "method",
            Amf3Value::from_str("ping"),
        )]))
        .unwrap(),
        true,
    );

    let send_hostile = |payload: &[u8], trailing: Option<&[u8]>| {
        let mut s = TcpStream::connect(addr).unwrap();
        s.set_nodelay(true).unwrap();
        if let Err(ref e) = s.write_all(payload) {
            assert!(is_expected_hostile_peer_cutoff(e));
        }
        if let Some(t) = trailing {
            if let Err(ref e) = s.write_all(t) {
                assert!(is_expected_hostile_peer_cutoff(e));
            }
        }
        let _ = s.flush();
        let _ = s.shutdown(Shutdown::Write);
    };

    send_hostile(&valid_ping_pkt[..10], None);

    let mut stalled = TcpStream::connect(addr).unwrap();
    stalled.set_nodelay(true).unwrap();
    stalled
        .write_all(&valid_ping_pkt[..CLIENT_LC_HEADER_LEN + 1])
        .unwrap();
    stalled.flush().unwrap();

    let mut over_hdr = [0u8; CLIENT_LC_HEADER_LEN];
    over_hdr[0..4].copy_from_slice(&((MAX_SERVER_FRAME_BODY_LEN as u32) + 1024).to_be_bytes());
    over_hdr[4..8].copy_from_slice(&[1, 1, 1, 1]);
    send_hostile(&over_hdr, Some(&[0xFFu8; 2048]));

    let mut zero_hdr = [0u8; CLIENT_LC_HEADER_LEN];
    zero_hdr[4..8].copy_from_slice(&[1, 1, 1, 1]);
    send_hostile(&zero_hdr, None);

    let mut tampered = valid_ping_pkt.clone();
    tampered[12] ^= 0x5A;
    send_hostile(&tampered, None);

    let framed_bomb = encode_client_lc_packet(&make_nested_amf3_bytes(80), true);
    send_hostile(&framed_bomb, None);

    for clean_idx in 0..2 {
        let mut clean = connect_game(addr, 5);
        let mut sim = Win32ClientSimulator::new();
        sim.reg_push_callback("push.reward.update");
        let (cb_login, pkt_login) =
            sim.build_send_msg("user.login", Amf3Value::empty_lua_table(), true);
        let (cb_user, pkt_user) =
            sim.build_send_msg("user.getUser", Amf3Value::empty_lua_table(), false);
        let (cb_multi, pkt_multi) =
            sim.build_send_msg("qa.multiBurst", Amf3Value::empty_lua_table(), true);

        if clean_idx == 0 {
            for &b in pkt_login
                .iter()
                .chain(pkt_user.iter())
                .chain(pkt_multi.iter())
            {
                clean.write_all(&[b]).unwrap();
            }
        } else {
            clean
                .write_all(&[pkt_login, pkt_user, pkt_multi].concat())
                .unwrap();
        }
        clean.flush().unwrap();

        let (mut events, mut rbuf) = (Vec::with_capacity(4), [0u8; 1024]);
        while events.len() < 4 {
            let n = clean.read(&mut rbuf).unwrap();
            assert!(n > 0);
            events.extend(sim.receive_server_bytes(&rbuf[..n], 1_795_500_450).unwrap());
        }
        assert_eq!(
            (
                events[0].callback_name.as_str(),
                events[1].callback_name.as_str(),
                events[2].callback_name.as_str(),
                events[3].callback_name.as_str()
            ),
            (
                cb_login.as_str(),
                cb_user.as_str(),
                cb_multi.as_str(),
                "push.reward.update"
            )
        );
        assert_eq!(sim.pending_one_shot_count(), 0);
        clean.shutdown(Shutdown::Write).unwrap();
        assert_eq!(clean.read(&mut [0u8; 8]).unwrap(), 0);
    }

    let tel = Arc::clone(server.telemetry());
    wait_until(Duration::from_secs(5), || {
        tel.clean_truncated_disconnects.load(Ordering::Acquire) == 2
            && tel.rejected_oversized_frames.load(Ordering::Acquire) == 1
            && tel.rejected_zero_frames.load(Ordering::Acquire) == 1
            && tel.rejected_md5_frames.load(Ordering::Acquire) == 1
            && tel.rejected_amf3_depth_bombs.load(Ordering::Acquire) == 1
            && tel.active_connections.load(Ordering::Acquire) == 0
    });
    drop(stalled);
    server.stop();

    assert_eq!(tel.clean_truncated_disconnects.load(Ordering::Acquire), 2);
    assert_eq!(
        (
            tel.rejected_oversized_frames.load(Ordering::Acquire),
            tel.rejected_zero_frames.load(Ordering::Acquire),
            tel.rejected_md5_frames.load(Ordering::Acquire),
            tel.rejected_amf3_depth_bombs.load(Ordering::Acquire)
        ),
        (1, 1, 1, 1)
    );
    assert_eq!(
        (
            tel.valid_rpcs_handled.load(Ordering::Acquire),
            tel.lua_hazard_violations.load(Ordering::Acquire)
        ),
        (6, 0)
    );
    let records = tel.connection_records();
    assert_eq!(records.len(), 8);
    assert_eq!(records.iter().filter(|r| r.shutdown_reason == ShutdownReason::CleanClientEof && r.frames_decoded == 3).count(), 2);
}

#[test]
fn test_32_thread_concurrent_client_and_hostile_neighbor_stress() {
    let game_server = GameTcpServer::start("127.0.0.1:0", GameServerConfig::default()).unwrap();
    let game_addr = game_server.local_addr();
    let http_cfg = HttpGatewayConfig {
        game_tcp_host: "127.0.0.1".into(),
        game_tcp_port: game_addr.port(),
        enforce_signature: true,
        ..HttpGatewayConfig::default()
    };
    let http_gateway = HttpSdkGateway::start("127.0.0.1:0", http_cfg.clone()).unwrap();
    let http_addr = http_gateway.local_addr();

    let barrier = Arc::new(Barrier::new(32));
    let handles: Vec<_> = (0..32usize).map(|tid| {
        let (bar, sign_key) = (Arc::clone(&barrier), http_cfg.sign_key.clone());
        thread::spawn(move || {
            bar.wait();
            let pid = format!("636df6782106{tid:04x}");
            let raw_url = format!("/phone/gethash/?&pid={pid}&&uuid=21a23244ed44810da2d40c6d4455{tid:04x}&pl=android&os=android&gn=vnsg2&group_id=2900161");
            let signed_path = sign_platform_url(&raw_url, 1_795_500_451, &sign_key);
            let mut hstream = TcpStream::connect(http_addr).unwrap();
            hstream.set_read_timeout(Some(Duration::from_secs(5))).unwrap();
            hstream.write_all(format!("GET {signed_path} HTTP/1.1\r\nHost: {http_addr}\r\nConnection: close\r\n\r\n").as_bytes()).unwrap();
            let mut hresp = String::new();
            hstream.read_to_string(&mut hresp).unwrap();
            assert!(hresp.starts_with("HTTP/1.1 200 OK") && hresp.contains(&format!("\"port\":{}", game_addr.port())));

            let mut tstream = connect_game(game_addr, 5);
            let mut sim = Win32ClientSimulator::new();
            sim.reg_push_callback("push.reward.update");
            let (cb_login, pkt_login) = sim.build_send_msg("user.login", Amf3Value::anonymous_object(vec![("pid", Amf3Value::from_str(&pid)), ("timestamp", Amf3Value::from_i64_auto(1_795_500_450))]), true);
            let pkt_stat = sim.build_stat_msg(Amf3Value::anonymous_object(vec![("step", Amf3Value::Integer(tid as i32))]));
            let (cb_user, pkt_user) = sim.build_send_msg("user.getUser", Amf3Value::empty_lua_table(), true);
            let (cb_multi, pkt_multi) = sim.build_send_msg("qa.multiBurst", Amf3Value::empty_lua_table(), false);

            let wire_batch = [pkt_login.clone(), pkt_stat, pkt_user, pkt_multi].concat();
            if tid % 2 == 1 {
                for slice in wire_batch.chunks(17) { tstream.write_all(slice).unwrap(); }
            } else {
                tstream.write_all(&wire_batch).unwrap();
            }
            tstream.flush().unwrap();

            let (mut events, mut rbuf) = (Vec::new(), [0u8; 2048]);
            while events.len() < 4 {
                let n = tstream.read(&mut rbuf).unwrap();
                assert!(n > 0);
                events.extend(sim.receive_server_bytes(&rbuf[..n], 1_795_500_450).unwrap());
            }
            assert_eq!((events[0].callback_name.as_str(), events[1].callback_name.as_str(), events[2].callback_name.as_str(), events[3].callback_name.as_str()), (cb_login.as_str(), cb_user.as_str(), cb_multi.as_str(), "push.reward.update"));
            assert_eq!((sim.pending_one_shot_count(), sim.time_offset_sec), (0, 0));

            if tid % 4 == 0 {
                if let Ok(mut bad) = TcpStream::connect(game_addr) {
                    let mut corrupt = pkt_login;
                    corrupt[12] ^= 0xAA;
                    let _ = bad.write_all(&corrupt);
                    let _ = bad.flush();
                    let _ = bad.shutdown(Shutdown::Write);
                }
                if let Ok(mut bad2) = TcpStream::connect(game_addr) {
                    let _ = bad2.write_all(&encode_client_lc_packet(&make_nested_amf3_bytes(80), true));
                    let _ = bad2.flush();
                    let _ = bad2.shutdown(Shutdown::Write);
                }
            }
        })
    }).collect();
    for h in handles {
        h.join().unwrap();
    }

    let tel = game_server.telemetry();
    wait_until(Duration::from_secs(5), || {
        tel.accepted_connections.load(Ordering::Acquire) >= 48
            && tel.rejected_md5_frames.load(Ordering::Acquire) == 8
            && tel.rejected_amf3_depth_bombs.load(Ordering::Acquire) == 8
    });
    assert!(tel.accepted_connections.load(Ordering::Acquire) >= 48);
    assert_eq!(
        (
            tel.valid_rpcs_handled.load(Ordering::Acquire),
            tel.stat_msgs_ignored_cleanly.load(Ordering::Acquire),
            tel.multi_batches_sent.load(Ordering::Acquire)
        ),
        (96, 32, 32)
    );
    assert_eq!(
        (
            tel.rejected_md5_frames.load(Ordering::Acquire),
            tel.rejected_amf3_depth_bombs.load(Ordering::Acquire),
            tel.lua_hazard_violations.load(Ordering::Acquire)
        ),
        (8, 8, 0)
    );
    assert_eq!(
        http_gateway
            .metrics()
            .gethash_requests
            .load(Ordering::Relaxed),
        32
    );
}

#[test]
fn test_deterministic_prng_fuzz_suite_5000_iterations() {
    let s = run_deterministic_fuzz_campaign(DEFAULT_FUZZ_SEED, 5_000);
    assert_eq!(
        (
            s.structured_roundtrips,
            s.mutated_amf3_cases,
            s.mutated_zlib_cases,
            s.mutated_frame_cases,
            s.mutated_http_cases
        ),
        (5_000, 5_000, 5_000, 5_000, 5_000)
    );
}

#[test]
fn test_c_zlib_dynamic_huffman_interop() {
    let c_zlib_dynamic: &[u8] = &[
        0x78, 0xDA, 0x73, 0x77, 0xF6, 0xF1, 0x74, 0xF5, 0x0B, 0x89, 0x2F, 0xCB, 0x2B, 0x4E, 0x37,
        0x8A, 0x4F, 0xA9, 0xCC, 0x4B, 0xCC, 0xCD, 0x4C, 0x8E, 0xCF, 0x28, 0x4D, 0x4B, 0xCB, 0x4D,
        0xCC, 0x8B, 0x4F, 0xCA, 0xC9, 0x4F, 0xCE, 0x8E, 0x37, 0x30, 0x34, 0x32, 0x36, 0x31, 0x35,
        0x33, 0xB7, 0xB0, 0x74, 0x74, 0x72, 0x76, 0x71, 0x75, 0x8B, 0x77, 0x1F, 0xD5, 0x34, 0xAA,
        0x89, 0x72, 0x4D, 0x00, 0xF4, 0xF2, 0xD3, 0xD5,
    ];
    let expected = b"GCLIENT_vnsg2_dynamic_huffman_block_0123456789ABCDEF_".repeat(12);
    assert_eq!(
        zlib_decompress_bounded(c_zlib_dynamic, 4096).unwrap(),
        expected
    );
    let rust_comp = zlib_compress(&expected);
    assert!(rust_comp.len() < expected.len() / 3);
    assert_eq!(zlib_decompress_bounded(&rust_comp, 4096).unwrap(), expected);
}

#[test]
fn test_windows_connection_reset_10054_tolerance_on_truncated_probe() {
    struct SimulatedWinsockResetReader {
        kind: io::ErrorKind,
    }
    impl Read for SimulatedWinsockResetReader {
        fn read(&mut self, _buf: &mut [u8]) -> io::Result<usize> {
            Err(io::Error::new(
                self.kind,
                "An existing connection was forcibly closed by the remote host. (os error 10054)",
            ))
        }
    }
    for kind in [
        io::ErrorKind::ConnectionReset,
        io::ErrorKind::ConnectionAborted,
        io::ErrorKind::BrokenPipe,
    ] {
        assert_zero_bytes_or_peer_cutoff(
            &mut SimulatedWinsockResetReader { kind },
            "simulated Winsock cutoff",
        );
    }
}
