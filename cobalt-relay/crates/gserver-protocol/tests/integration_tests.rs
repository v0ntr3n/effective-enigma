use gserver_protocol::amf3::{
    self, Amf3Decoder, Amf3Encoder, Amf3Object, DecodeConfig, Value, AMF3_INT_MAX, AMF3_INT_MIN,
    MARKER_BYTE_ARRAY, MARKER_DATE, MARKER_DOUBLE, MARKER_INTEGER, MARKER_OBJECT,
};
use gserver_protocol::bt_decrypt::{
    bt_decrypt, bt_decrypt_or_passthrough, bt_encrypt, has_bt_magic,
};
use gserver_protocol::error::{
    Amf3Error, BtDecryptError, EnvelopeError, FrameError, ProtocolError, ZlibError,
};
use gserver_protocol::frame::{
    encode_c2s_lcpacket, encode_c2s_lcpacket_with_mode, encode_c2s_raw_frame,
    split_length_prefixed_subpackets, C2sFrameMode, C2sWireKind, ClientRxDecoder, S2cFlags,
    ServerRxDecoder, ServerTxEncoder, C2S_LCPACKET_HEADER_SIZE, S2C_HEADER_SIZE,
};
use gserver_protocol::md5::{compute_babeltime_md5, md5_digest, md5_hex};
use gserver_protocol::rpc::{
    decode_s2c_frame_batch, encode_s2c_multi_frame, encode_s2c_single_frame, MultiItemEncoding,
    RpcRequest, S2cEnvelope,
};
use gserver_protocol::zlib::{
    adler32, zlib_compress, zlib_compress_with_mode, zlib_decompress, zlib_decompress_with_limit,
    CompressionMode,
};

fn decode_hex(hex: &str) -> Vec<u8> {
    assert_eq!(hex.len() % 2, 0);
    hex.as_bytes()
        .chunks_exact(2)
        .map(|pair| u8::from_str_radix(std::str::from_utf8(pair).unwrap(), 16).unwrap())
        .collect()
}

fn roundtrip_amf3(val: &Value) -> Vec<u8> {
    let enc = amf3::encode(val).unwrap();
    let (dec, used) = amf3::decode(&enc).unwrap();
    assert_eq!((used, &dec), (enc.len(), val));
    enc
}

fn make_rpc_map(method: &str, args: Value, tok: &str, cb: &str) -> RpcRequest {
    let v = Value::map([
        ("method", Value::from(method)),
        ("args", args),
        ("token", Value::from(tok)),
        ("callback", Value::map([("callbackName", Value::from(cb))])),
    ]);
    RpcRequest::from_amf3_bytes(&amf3::encode(&v).unwrap()).unwrap()
}

#[test]
fn test_01_amf3_primitives_undefined_null_bool() {
    for (val, expected) in [
        (Value::Undefined, &[0x00u8][..]),
        (Value::Null, &[0x01u8][..]),
        (Value::Bool(false), &[0x02u8][..]),
        (Value::Bool(true), &[0x03u8][..]),
    ] {
        assert_eq!(roundtrip_amf3(&val), expected);
    }
}

#[test]
fn test_02_amf3_u29_integer_widths_and_negative_sign_extension() {
    for (num, expected) in [
        (0, &[0x04u8, 0x00][..]),
        (1, &[0x04, 0x01]),
        (0x7F, &[0x04, 0x7F]),
        (0x80, &[0x04, 0x81, 0x00]),
        (0x3FFF, &[0x04, 0xFF, 0x7F]),
        (0x4000, &[0x04, 0x81, 0x80, 0x00]),
        (0x1F_FFFF, &[0x04, 0xFF, 0xFF, 0x7F]),
        (0x20_0000, &[0x04, 0x80, 0xC0, 0x80, 0x00]),
        (AMF3_INT_MAX, &[0x04, 0xBF, 0xFF, 0xFF, 0xFF]),
        (-1, &[0x04, 0xFF, 0xFF, 0xFF, 0xFF]),
        (-128, &[0x04, 0xFF, 0xFF, 0xFF, 0x80]),
        (AMF3_INT_MIN, &[0x04, 0xC0, 0x80, 0x80, 0x00]),
    ] {
        assert_eq!(
            roundtrip_amf3(&Value::Int(num)),
            expected,
            "mismatch for i32 {num}"
        );
    }
}

#[test]
fn test_03_amf3_integer_out_of_u29_range_promotes_to_double() {
    for n in [AMF3_INT_MAX + 1, AMF3_INT_MIN - 1] {
        let enc = amf3::encode(&Value::Int(n)).unwrap();
        assert_eq!(enc[0], MARKER_DOUBLE);
        assert_eq!(amf3::decode(&enc).unwrap().0, Value::Double(f64::from(n)));
    }
    let enc_nz = amf3::encode(&Value::from_lua_number(-0.0)).unwrap();
    assert_eq!(enc_nz[0], MARKER_DOUBLE);
    match amf3::decode(&enc_nz).unwrap().0 {
        Value::Double(d) => assert!(d == 0.0 && d.is_sign_negative()),
        other => panic!("expected Double(-0.0), got {other:?}"),
    }
    assert_eq!(
        amf3::encode(&Value::from_lua_number(42.0)).unwrap()[0],
        MARKER_INTEGER
    );
}

#[test]
fn test_04_amf3_doubles_nan_infinity_and_unix_timestamps() {
    for d in [
        0.0,
        std::f64::consts::PI,
        -1e100,
        f64::INFINITY,
        f64::NEG_INFINITY,
        1_795_500_450.0,
    ] {
        let enc = roundtrip_amf3(&Value::Double(d));
        assert_eq!((enc.len(), enc[0]), (9, MARKER_DOUBLE));
    }
    match amf3::decode(&amf3::encode(&Value::Double(f64::NAN)).unwrap())
        .unwrap()
        .0
    {
        Value::Double(x) => assert!(x.is_nan()),
        other => panic!("expected NaN Double, got {other:?}"),
    }
}

#[test]
fn test_05_amf3_empty_string_never_enters_string_ref_table() {
    let arr = Value::dense_array(vec![
        Value::from(""),
        Value::from("vnsg2"),
        Value::from(""),
        Value::from("vnsg2"),
    ]);
    assert_eq!(
        roundtrip_amf3(&arr),
        vec![
            0x09, 0x09, 0x01, 0x06, 0x01, 0x06, 0x0B, b'v', b'n', b's', b'g', b'2', 0x06, 0x01,
            0x06, 0x00
        ]
    );
}

#[test]
fn test_06_amf3_unicode_vietnamese_and_chinese_strings_dedup() {
    let (s1, s2) = ("S161.Võ Xương", "ActiveTaskShopTaskData初始化");
    let val = Value::dense_array(vec![
        Value::from(s1),
        Value::from(s2),
        Value::from(s1),
        Value::from(s2),
    ]);
    let enc = roundtrip_amf3(&val);
    assert!(enc.len() < 3 + 2 * (s1.len() + s2.len()));
}

#[test]
fn test_07_amf3_binary_safe_byte_string_and_strict_utf8_option() {
    let non_utf8 = vec![0xFF, 0xFE, 0x00, 0x80, 0xAB];
    let val = Value::dense_array(vec![
        Value::ByteString(non_utf8.clone()),
        Value::ByteString(non_utf8),
    ]);
    let enc = roundtrip_amf3(&val);
    let strict_cfg = DecodeConfig {
        strict_utf8: true,
        ..DecodeConfig::default()
    };
    assert!(matches!(
        amf3::decode_from(&enc, 0, strict_cfg).unwrap_err(),
        Amf3Error::InvalidUtf8 { .. }
    ));
}

#[test]
fn test_08_amf3_empty_lua_table_and_mixed_assoc_dense_array() {
    assert_eq!(
        roundtrip_amf3(&Value::empty_array()),
        vec![0x09, 0x01, 0x01]
    );
    let mixed = Value::Array {
        dense: vec![Value::Int(10), Value::Int(20), Value::from("thirty")],
        assoc: vec![
            ("extra".into(), Value::Bool(true)),
            ("tag".into(), Value::from("thirty")),
        ],
    };
    roundtrip_amf3(&mixed);
}

#[test]
fn test_09_amf3_anonymous_dynamic_object_matches_amf3module_cpp_wire_layout() {
    let obj = Value::map([("err", Value::from("ok"))]);
    assert_eq!(
        roundtrip_amf3(&obj),
        vec![0x0A, 0x0B, 0x01, 0x07, b'e', b'r', b'r', 0x06, 0x05, b'o', b'k', 0x01]
    );
}

#[test]
fn test_10_amf3_sealed_traits_and_trait_reference_deduplication() {
    let make_hero = |id: i32, name: &str| {
        Value::Object(Amf3Object {
            class_name: "vo.HeroVO".into(),
            dynamic: false,
            sealed_members: vec![
                ("hid".into(), Value::Int(id)),
                ("name".into(), Value::from(name)),
            ],
            dynamic_members: Vec::new(),
            externalized: None,
        })
    };
    let list = Value::dense_array(vec![
        make_hero(1001, "Guan Yu"),
        make_hero(1002, "Zhang Fei"),
        make_hero(1003, "Zhao Yun"),
    ]);
    let enc = roundtrip_amf3(&list);
    assert_eq!(
        enc.windows(b"vo.HeroVO".len())
            .filter(|w| *w == b"vo.HeroVO")
            .count(),
        1
    );
}

#[test]
fn test_11_amf3_externalizable_object_and_bytearray_date_xml() {
    let ext_obj = Value::Object(Amf3Object {
        class_name: "flex.messaging.io.ArrayCollection".into(),
        dynamic: false,
        sealed_members: Vec::new(),
        dynamic_members: Vec::new(),
        externalized: Some(Box::new(Value::dense_array(vec![
            Value::ByteArray(vec![0xDE, 0xAD, 0xBE, 0xEF]),
            Value::Date(1_795_500_450_000.0),
            Value::XmlDoc(b"<doc/>".to_vec()),
            Value::Xml(b"<node attr='1'/>".to_vec()),
        ]))),
    });
    roundtrip_amf3(&ext_obj);
}

#[test]
fn test_12_amf3_object_reference_table_shared_containers() {
    let mut enc = Amf3Encoder::new();
    let shared_obj = Value::map([("uid", Value::Int(52592)), ("vip", Value::Int(3))]);
    let shared_ba = Value::ByteArray(vec![1, 2, 3, 4, 5]);
    let shared_date = Value::Date(1_700_000_000_000.0);

    enc.encode_value(&Value::dense_array(vec![
        shared_obj.clone(),
        shared_ba.clone(),
        shared_date.clone(),
    ]))
    .unwrap();
    let mut bytes = enc.into_bytes();
    assert_eq!(bytes[1], 0x07);
    bytes[1] = 0x0D;
    bytes.extend_from_slice(&[
        MARKER_OBJECT,
        1 << 1,
        MARKER_BYTE_ARRAY,
        2 << 1,
        MARKER_DATE,
        3 << 1,
    ]);

    let (dec, used) = amf3::decode(&bytes).unwrap();
    assert_eq!(used, bytes.len());
    assert_eq!(
        dec,
        Value::dense_array(vec![
            shared_obj.clone(),
            shared_ba.clone(),
            shared_date.clone(),
            shared_obj,
            shared_ba,
            shared_date
        ])
    );
}

#[test]
fn test_13_amf3_cyclic_self_reference_and_invalid_refs_rejected_safely() {
    assert!(matches!(
        amf3::decode(&[0x09, 0x03, 0x01, 0x09, 0x00]).unwrap_err(),
        Amf3Error::CyclicObjectRef { index: 0, .. }
    ));
    assert!(matches!(
        amf3::decode(&[0x06, 5 << 1]).unwrap_err(),
        Amf3Error::InvalidStringRef { index: 5, .. }
    ));
    assert!(matches!(
        amf3::decode(&[0x0A, 2 << 1]).unwrap_err(),
        Amf3Error::InvalidObjectRef { index: 2, .. }
    ));
    assert!(matches!(
        amf3::decode(&[0x0A, 0x05]).unwrap_err(),
        Amf3Error::InvalidTraitRef { index: 1, .. }
    ));
    assert!(matches!(
        amf3::decode(&[0x7F]).unwrap_err(),
        Amf3Error::InvalidMarker {
            marker: 0x7F,
            offset: 0
        }
    ));
}

#[test]
fn test_14_amf3_recursion_depth_and_allocation_bounds() {
    let mut deep = [0x09u8, 0x03, 0x01].repeat(70);
    deep.push(0x01);
    assert!(matches!(
        amf3::decode(&deep).unwrap_err(),
        Amf3Error::RecursionLimitExceeded { max_depth: 64, .. }
    ));

    let nested_val = (0..10).fold(Value::Null, |acc, _| Value::dense_array(vec![acc]));
    assert!(matches!(
        Amf3Encoder::new()
            .with_max_depth(5)
            .encode_value(&nested_val)
            .unwrap_err(),
        Amf3Error::RecursionLimitExceeded { max_depth: 5, .. }
    ));

    let mut spoofed = Amf3Encoder::new();
    spoofed.write_u29(((128 * 1024 * 1024) << 1) | 1);
    let mut bad_ba = vec![MARKER_BYTE_ARRAY];
    bad_ba.extend_from_slice(spoofed.as_bytes());
    assert!(matches!(
        amf3::decode(&bad_ba).unwrap_err(),
        Amf3Error::AllocationLimitExceeded {
            kind: "ByteArray",
            ..
        }
    ));

    let mut two_vals = amf3::encode(&Value::from("first")).unwrap();
    let second_offset = two_vals.len();
    two_vals.extend_from_slice(&amf3::encode(&Value::Int(999)).unwrap());
    let mut dec = Amf3Decoder::new(&two_vals);
    assert_eq!(
        (dec.decode_value().unwrap(), dec.position()),
        (Value::from("first"), second_offset)
    );
    assert_eq!(
        (dec.decode_value().unwrap(), dec.position()),
        (Value::Int(999), two_vals.len())
    );
}

#[test]
fn test_15_adler32_rfc_vectors_and_large_nmax_rollover() {
    for (msg, exp) in [
        (&b""[..], 0x0000_0001),
        (b"a", 0x0062_0062),
        (b"Wikipedia", 0x11E6_0398),
    ] {
        assert_eq!(adler32(msg), exp);
    }
    let big = vec![0xFFu8; 20_000];
    let comp = zlib_compress_with_mode(&big, CompressionMode::Stored);
    assert_eq!(zlib_decompress(&comp).unwrap(), big);
    assert_eq!(
        u32::from_be_bytes(comp[comp.len() - 4..].try_into().unwrap()),
        adler32(&big)
    );
}

#[test]
fn test_16_zlib_roundtrip_stored_fixed_literals_and_fixed_lz77() {
    let payloads: Vec<Vec<u8>> = vec![
        Vec::new(),
        b"X".to_vec(),
        b"Hello GServer vnsg2!".to_vec(),
        b"callbackName:activity4YearBonFire.refreshTotalNum, err:ok\n".repeat(40),
        (0..140_000usize)
            .map(|i| ((i * 7 + (i / 251)) & 0xFF) as u8)
            .collect(),
    ];
    for mode in [
        CompressionMode::Stored,
        CompressionMode::FixedLiteralsOnly,
        CompressionMode::FixedHuffmanLz77,
    ] {
        for (idx, payload) in payloads.iter().enumerate() {
            let compressed = zlib_compress_with_mode(payload, mode);
            assert_eq!(
                &zlib_decompress(&compressed).unwrap(),
                payload,
                "failed mode {mode:?} #{idx}"
            );
        }
    }
    let rep = b"{\"method\":\"user.login\",\"serverID\":\"game2900161\",\"AMF\":3}".repeat(50);
    assert!(zlib_compress(&rep).len() * 5 < rep.len());
}

#[test]
fn test_17_zlib_decompress_real_c_libz_vectors_stored_fixed_and_dynamic_huffman() {
    let expected_rpc = b"{\"method\":\"user.login\",\"callback\":\"user.login_2\",\"serverID\":\"game2900161\",\"groupname\":\"S161.Vo Xuong\"}".repeat(8);
    for (hex_str, expected) in [
        ("78da030000000001", Vec::new()),
        ("7801012100deff48656c6c6f204753657276657220766e7367322073746f72656420626c6f636b21cb020be0", b"Hello GServer vnsg2 stored block!".to_vec()),
        ("78da73741c05231900004a9e8201", vec![b'A'; 512]),
        ("78da7374721c85a370148e500800a4b40610", b"AB".repeat(512)),
        ("789cab56ca4d2dc9c84f51b2522a2d4e2dd2cbc94fcfcc53d2514a4eccc9494a4cce46118f3702ca007965a9459e2e4099f4c4dc54234b0303433343a0447a517e69411e500828130c14d20bcb578828cdcf4b57aaad1eb565d49661610b00718c0678", expected_rpc),
    ] {
        assert_eq!(zlib_decompress(&decode_hex(hex_str)).unwrap(), expected);
    }

    let c_dyn_net_lua = decode_hex(
        "78da8d54cb6adb40145d475f71b11791c016e9d660087553c8a20fdaec4a3163ebda169666d499711313b2e98386a62d813e4c6971bb4936a525909045d2929f899464d55fe88c5e9193e6a18db8cf73eeb957aa56ab46b50ab3721820dc45b9c878dff09933f0d004dbb6012a201089e79925cf6dd90d8f0851b22a0169f74917ed240696f19074500e1f1087f0fb9c2d0da10e1c9f0c5c8e66a94b7cb493a6c216a789f6d9a2925573a9302d4529a615bedc3e19fd3c3e1847ef360ef7d60ef7778dfedc42c363029db9a748a542994e59db8c268169c3f017581f29a828753dc3bfd7e908949935ef807e122b456a332a7149de218132c297cf8f76be1fedbf8fc62f0096db6ac0961ab702cb2b15907c802b86df480ad296caa279cba61a21ebde94ae8f42123f68fa2448bc50ad46a3dd93d14eb4baad9cc51c25ae6c0aa44e56efb16e33e02e9579e9f1afadf0cfc768b4111e8c32f630db19d0b67419854701e14a977a3955e5312836718a0a105fedd2eb1879b6165b7b2c0320a51dbf188f136b14174d1de328079cc63143b1bb166e5b327e21b00ea6c853fa65a71bab4369a694b9f2b5cd649e792dcc0d2333d325407d7925759dd35b4714d7245a5453058a9384fb7b473fd6924bbb7232b56d6ccbb3c39d9a6521154a177a4c14b3ca74e0b79043c078e24e652db718f3905008379f45e3af098968753d7cfd2d5cfd7c7cf021fc32d667f7f7f79b707d3377758827b02069c22a56b5a2912b1ac72a68a5e56da453d4444f8de5a49669e95537920eaa99395156e3d87585447e9339c3db0acfcc40cd96f254a087c451155370e9135f14a3bac92d22c964ed65856a4f96f15f42f1073fc9e8da3c929f85790576069eaeaac021d33b961a12adb38b8293576fa34f5bd73b278e171c545e93679c5f2e80db318b1b8eff1316c81ed274b202f549d2bac53f18ad0f7a",
    );
    assert_eq!((c_dyn_net_lua[2] >> 1) & 3, 2);
    let inflated = zlib_decompress(&c_dyn_net_lua).unwrap();
    assert_eq!((inflated.len(), adler32(&inflated)), (1536, 0x18AD_0F7A));
    assert!(inflated.starts_with(b"---\n-- @type Network\nmodule( ..."));
}

#[test]
fn test_18_zlib_error_cases_corrupt_header_adler_backref_and_bomb_limit() {
    assert_eq!(zlib_decompress(b"789c"), Err(ZlibError::UnexpectedEof));
    assert!(matches!(
        zlib_decompress(&[0x78, 0x9D, 0x03, 0x00, 0, 0, 0, 1]),
        Err(ZlibError::InvalidZlibHeader {
            cmf: 0x78,
            flg: 0x9D
        })
    ));
    assert_eq!(
        zlib_decompress(&[0x78, 0xBB, 0x03, 0x00, 0, 0, 0, 1]),
        Err(ZlibError::PresetDictionaryUnsupported)
    );
    assert_eq!(
        zlib_decompress(&[0x78, 0x9C, 0x07, 0x00, 0, 0, 0, 1]),
        Err(ZlibError::InvalidBlockType)
    );
    assert!(matches!(
        zlib_decompress(&[0x78, 0x01, 0x01, 0x04, 0x00, 0x00, 0x00, 1, 2, 3, 4]),
        Err(ZlibError::StoredLengthMismatch { .. })
    ));

    let mut valid = zlib_compress(b"integrity test");
    *valid.last_mut().unwrap() ^= 0xFF;
    assert!(matches!(
        zlib_decompress(&valid),
        Err(ZlibError::Adler32Mismatch { .. })
    ));

    let run512 = decode_hex("78da73741c05231900004a9e8201");
    assert_eq!(
        zlib_decompress_with_limit(&run512, 256),
        Err(ZlibError::OutputLimitExceeded {
            max_output_size: 256
        })
    );
}

#[test]
fn test_19_md5_rfc1321_and_babeltime_salted_xor_vectors() {
    for (msg, expected) in [
        (&b""[..], "d41d8cd98f00b204e9800998ecf8427e"),
        (b"a", "0cc175b9c0f1b6a831c399e269772661"),
        (b"abc", "900150983cd24fb0d6963f7d28e17f72"),
        (b"message digest", "f96b697d7cb7938d525a2f31aaf161d0"),
        (
            b"abcdefghijklmnopqrstuvwxyz",
            "c3fcd3d76192e4007dfb496cca67e13b",
        ),
    ] {
        assert_eq!(md5_hex(msg), expected);
    }
    assert_eq!(
        md5_hex(&b"1234567890".repeat(8)),
        "57edf4a22be3c955ac49da2e2107b67a"
    );
    assert_eq!(compute_babeltime_md5(b""), md5_digest(b"BabelTime"));
    assert_eq!(
        compute_babeltime_md5(&decode_hex("789c0b0e010000")),
        decode_hex("8dfca961ddeaf530144430a3d0ba7e5f").as_slice()
    );
}

#[test]
fn test_20_bt_decrypt_all_16_keys_and_header_validation() {
    let sample_lua = b"module(..., seeall(\"lib.Class\"), package.seeall)\nlocal x = 42\n";
    for key_idx in 0..=15u8 {
        let encrypted = bt_encrypt(sample_lua, key_idx).unwrap();
        assert!(has_bt_magic(&encrypted));
        assert_eq!(
            (encrypted.len(), bt_decrypt(&encrypted).unwrap().as_slice()),
            (32 + sample_lua.len(), sample_lua.as_slice())
        );
    }
    assert_eq!(bt_decrypt_or_passthrough(sample_lua).unwrap(), sample_lua);
    assert!(matches!(
        bt_decrypt_or_passthrough(&[0xFE, 0xFE, 0xFE, 0xFE, 1, 2]),
        Err(BtDecryptError::TruncatedHeader { len: 6 })
    ));
    assert_eq!(
        bt_encrypt(sample_lua, 16),
        Err(BtDecryptError::InvalidKeyIndex(16))
    );
    let mut tampered = bt_encrypt(b"hello", 15).unwrap();
    tampered[4] = 99;
    assert!(matches!(
        bt_decrypt(&tampered),
        Err(BtDecryptError::PayloadLengthMismatch { .. })
    ));
}

#[test]
fn test_21_c2s_lcpacket24_compressed_and_uncompressed_roundtrip() {
    let req = RpcRequest::with_seq_id(
        "user.getUserBeforLogin",
        3,
        Vec::new(),
        "SID_session_token_abc",
    );
    let raw_amf3 = req.to_amf3_bytes().unwrap();
    for compress in [true, false] {
        let wire = encode_c2s_lcpacket(&raw_amf3, compress).unwrap();
        assert!(wire.len() > C2S_LCPACKET_HEADER_SIZE);
        assert_eq!(wire[4..8], [u8::from(compress), 1, 1, 1]);
        let mut rx = ClientRxDecoder::new(C2sFrameMode::LcPacket24);
        rx.feed(&wire);
        let frame = rx.next_frame().unwrap().unwrap();
        assert_eq!(rx.buffered_len(), 0);
        assert!(
            matches!(frame.kind, C2sWireKind::LcPacket24 { compressed, .. } if compressed == compress)
        );
        assert_eq!(
            (
                &frame.amf3_payload,
                &RpcRequest::from_amf3_bytes(&frame.amf3_payload).unwrap()
            ),
            (&raw_amf3, &req)
        );
    }
}

#[test]
fn test_22_c2s_raw_4byte_and_auto_mode_pipelined_1byte_streaming() {
    let req1 = RpcRequest::with_seq_id("user.login", 2, vec![Value::from("uuid-1")], "0");
    let req2 = RpcRequest::new("user.stat", vec![Value::Int(101)], "tok_2", "user.stat");
    let req3 = RpcRequest::with_seq_id("user.userLogin", 4, vec![Value::Int(52592)], "tok_2");

    let mut stream = req1.to_lcpacket_frame(true).unwrap();
    stream.extend_from_slice(&encode_c2s_raw_frame(&req2.to_amf3_bytes().unwrap()).unwrap());
    stream.extend_from_slice(
        &encode_c2s_lcpacket_with_mode(
            &req3.to_amf3_bytes().unwrap(),
            false,
            CompressionMode::Stored,
        )
        .unwrap(),
    );

    let mut rx = ClientRxDecoder::new(C2sFrameMode::Auto);
    let mut decoded_reqs = Vec::new();
    for &byte in &stream {
        rx.feed(&[byte]);
        while let Some(frame) = rx.next_frame().unwrap() {
            decoded_reqs.push(RpcRequest::from_amf3_bytes(&frame.amf3_payload).unwrap());
        }
    }
    assert_eq!(
        (decoded_reqs, rx.buffered_len()),
        (vec![req1, req2, req3], 0)
    );
}

#[test]
fn test_23_c2s_tampered_md5_bad_flags_and_size_caps_rejected() {
    let req = RpcRequest::with_seq_id("arena.getInfo", 5, vec![], "tok");
    let mut wire = req.to_lcpacket_frame(true).unwrap();
    *wire.last_mut().unwrap() ^= 0x01;
    let mut rx = ClientRxDecoder::new(C2sFrameMode::LcPacket24);
    rx.feed(&wire);
    assert!(matches!(
        rx.next_frame(),
        Err(ProtocolError::Frame(FrameError::Md5Mismatch { .. }))
    ));

    let mut bad_flags = req.to_lcpacket_frame(true).unwrap();
    bad_flags[4] = 2;
    let mut rx2 = ClientRxDecoder::new(C2sFrameMode::LcPacket24);
    rx2.feed(&bad_flags);
    assert_eq!(
        rx2.next_frame(),
        Err(ProtocolError::Frame(FrameError::InvalidLcFlags([
            2, 1, 1, 1
        ])))
    );

    let mut rx3 = ClientRxDecoder::default();
    rx3.feed(&[0, 0, 0, 0, 1, 1, 1, 1]);
    assert_eq!(
        rx3.next_frame(),
        Err(ProtocolError::Frame(FrameError::ZeroBodyLength))
    );

    let mut rx4 = ClientRxDecoder::default().with_limits(1024, 4096);
    rx4.feed(&2048u32.to_be_bytes());
    assert_eq!(
        rx4.next_frame(),
        Err(ProtocolError::Frame(FrameError::BodyTooLarge {
            body_len: 2048,
            max_body_len: 1024
        }))
    );
}

#[test]
fn test_24_s2c_8byte_header_layout_matches_lua_string_byte_6_7() {
    let tx = ServerTxEncoder::new();
    let env = S2cEnvelope::ok_response("user.userLogin_4", Value::from("ok"))
        .with_token("tok_99")
        .with_time(1_795_500_451);

    let frame_plain = encode_s2c_single_frame(&tx, &env, false).unwrap();
    assert_eq!(&frame_plain[4..8], &[0, 0, 0, 0]);
    assert_eq!(
        u32::from_be_bytes(frame_plain[0..4].try_into().unwrap()) as usize + S2C_HEADER_SIZE,
        frame_plain.len()
    );
    assert_eq!(
        &encode_s2c_single_frame(&tx, &env, true).unwrap()[4..8],
        &[0, 1, 0, 0]
    );

    for (zip, exp) in [(false, [0u8, 0, 1, 0]), (true, [0, 1, 1, 0])] {
        let f = encode_s2c_multi_frame(
            &tx,
            std::slice::from_ref(&env),
            Some("tok_99"),
            Some(1_795_500_451),
            zip,
            MultiItemEncoding::NestedAmf3ByteString,
        )
        .unwrap();
        assert_eq!(&f[4..8], &exp);
    }
}

#[test]
fn test_25_s2c_all_four_flag_modes_and_multi_encodings_streaming_roundtrip() {
    let tx = ServerTxEncoder::new();
    let single_ok = S2cEnvelope::ok_response(
        "activity4YearBonFire.refreshTotalNum_12",
        Value::map([("total", Value::Int(8888))]),
    );
    let push_mail = S2cEnvelope::push(
        "re.mail.newMail",
        Value::map([
            ("mid", Value::Int(701)),
            ("sender", Value::from("Hệ Thống")),
        ]),
    );
    let push_kick = S2cEnvelope::push("re.userLogin.otherDeviceLogin", Value::empty_array());
    let dummy_env = S2cEnvelope::ok_response("dummy", Value::Null);
    let ping_env = S2cEnvelope::ping();

    assert!(
        push_mail.is_push_topic()
            && push_kick.is_push_topic()
            && ping_env.is_ping()
            && !single_ok.is_push_topic()
    );
    let batch_items = vec![single_ok.clone(), push_mail.clone(), push_kick, dummy_env];

    let mut wire = encode_s2c_single_frame(&tx, &single_ok, false).unwrap();
    wire.extend_from_slice(&encode_s2c_single_frame(&tx, &ping_env, true).unwrap());
    for (tok, ts, zip, mode) in [
        (
            "sess_A",
            1_795_500_500,
            false,
            MultiItemEncoding::NestedAmf3ByteString,
        ),
        (
            "sess_B",
            1_795_500_501,
            true,
            MultiItemEncoding::NestedAmf3ByteArray,
        ),
        (
            "sess_C",
            1_795_500_502,
            true,
            MultiItemEncoding::InlineObject,
        ),
    ] {
        wire.extend_from_slice(
            &encode_s2c_multi_frame(&tx, &batch_items, Some(tok), Some(ts), zip, mode).unwrap(),
        );
    }
    let (sub1, sub2) = (
        single_ok.to_amf3_bytes().unwrap(),
        push_mail.to_amf3_bytes().unwrap(),
    );
    wire.extend_from_slice(
        &tx.encode_multi_length_prefixed(&[&sub1, &sub2], true)
            .unwrap(),
    );

    let (mut rx, mut frames) = (ServerRxDecoder::new(), Vec::new());
    for chunk in wire.chunks(3) {
        rx.feed(chunk);
        frames.extend(rx.decode_all().unwrap());
    }
    assert_eq!((frames.len(), rx.buffered_len()), (6, 0));

    assert_eq!(frames[0].flags, S2cFlags::new(false, false));
    assert_eq!(
        decode_s2c_frame_batch(&frames[0]).unwrap().items,
        vec![single_ok.clone()]
    );
    assert_eq!(frames[1].flags, S2cFlags::new(true, false));
    assert!(decode_s2c_frame_batch(&frames[1]).unwrap().items[0].is_ping());

    for (idx, tok, ts) in [
        (2usize, "sess_A", 1_795_500_500i64),
        (3, "sess_B", 1_795_500_501),
        (4, "sess_C", 1_795_500_502),
    ] {
        let batch = decode_s2c_frame_batch(&frames[idx]).unwrap();
        assert_eq!(
            (batch.token.as_deref(), batch.time, &batch.items),
            (Some(tok), Some(ts), &batch_items)
        );
    }
    assert_eq!(frames[5].flags, S2cFlags::new(true, true));
    assert_eq!(
        decode_s2c_frame_batch(&frames[5]).unwrap().items,
        vec![single_ok, push_mail]
    );
}

#[test]
fn test_26_full_vnsg2_live_capture_login_sequence_roundtrip() {
    let record_item = Value::map([
        ("device_model", Value::from("iphone")),
        ("platform", Value::from("android")),
        ("timestamp", Value::from(1_795_586_850i64)),
        ("userID", Value::from("1243831974477471744")),
    ]);
    let login_hash = Value::map([
        ("AMF", Value::Int(3)),
        ("b_fightLog", Value::Int(1)),
        ("canCreateUser", Value::Int(1)),
        ("canPay", Value::Int(1)),
        ("errordesc", Value::from("OK")),
        ("errornu", Value::from("0")),
        ("feignRoleId", Value::from("487932b")),
        ("hash", Value::from("5461251032ff30a14951332a67ff9ed7")),
        ("host", Value::from("61.28.240.52")),
        ("mergeServerTime", Value::from(1_667_530_800i64)),
        ("offset", Value::from("-420")),
        ("openDateTime", Value::from("2018-11-06-09-00-00")),
        ("pid", Value::from("636df6782106606d")),
        ("plname", Value::from("android")),
        ("plosgn", Value::Int(2)),
        ("port", Value::Int(8160)),
        ("ptype", Value::Int(0)),
        ("qid", Value::from("1243831974477471744")),
        ("record", Value::dense_array(vec![record_item])),
        ("serverID", Value::from("game2900161")),
        ("timestamp", Value::from(1_795_500_450i64)),
        ("uuid", Value::from("21a23244ed44810da2d40c6d4455e686")),
    ]);
    let c2s_login = RpcRequest::with_seq_id(
        "user.login",
        2,
        vec![
            login_hash,
            Value::from("21a23244ed44810da2d40c6d4455e686"),
            Value::from("1.0.1194"),
        ],
        "0",
    );
    let mut server_rx = ClientRxDecoder::new(C2sFrameMode::Auto);
    server_rx.feed(&c2s_login.to_lcpacket_frame(true).unwrap());
    let decoded =
        RpcRequest::from_amf3_bytes(&server_rx.next_frame().unwrap().unwrap().amf3_payload)
            .unwrap();
    assert_eq!(
        (
            decoded.method.as_str(),
            decoded.callback_name.as_str(),
            decoded.token.as_str(),
            decoded.args.len()
        ),
        ("user.login", "user.login_2", "0", 3)
    );
    assert_eq!(
        decoded.args[0].get_field("serverID"),
        Some(&Value::from("game2900161"))
    );
    assert_eq!(
        decoded.args[0]
            .get_field("timestamp")
            .and_then(Value::as_i64),
        Some(1_795_500_450)
    );

    let s2c_wire = encode_s2c_multi_frame(
        &ServerTxEncoder::new(),
        &[
            S2cEnvelope::ok_response("dummy", Value::Null),
            S2cEnvelope::ok_response("user.login_2", Value::from("ok")),
        ],
        Some("vnsg2_session_9f8e7d"),
        Some(1_795_500_451),
        true,
        MultiItemEncoding::NestedAmf3ByteString,
    )
    .unwrap();
    let mut client_rx = ServerRxDecoder::new();
    client_rx.feed(&s2c_wire);
    let batch = decode_s2c_frame_batch(&client_rx.next_frame().unwrap().unwrap()).unwrap();
    assert_eq!(
        (batch.token.as_deref(), batch.time),
        (Some("vnsg2_session_9f8e7d"), Some(1_795_500_451))
    );
    assert_eq!(
        (
            batch.items[0].callback_name.as_deref(),
            batch.items[1].callback_name.as_deref()
        ),
        (Some("dummy"), Some("user.login_2"))
    );
}

#[test]
fn test_27_envelope_validation_and_error_responses() {
    let parsed = S2cEnvelope::from_amf3_bytes(
        &S2cEnvelope::error_response("user.userLogin_4", "ban:1795600000:cheat")
            .to_amf3_bytes()
            .unwrap(),
    )
    .unwrap();
    assert_eq!(
        (parsed.err.as_str(), parsed.callback_name.as_deref()),
        ("ban:1795600000:cheat", Some("user.userLogin_4"))
    );
    assert_eq!(
        encode_s2c_multi_frame(
            &ServerTxEncoder::new(),
            &[],
            None,
            None,
            false,
            MultiItemEncoding::InlineObject
        ),
        Err(ProtocolError::Envelope(EnvelopeError::EmptyMultiBatch))
    );
    assert_eq!(
        RpcRequest::from_amf3_value(&Value::map([("token", Value::from("0"))])),
        Err(ProtocolError::Envelope(EnvelopeError::MissingField(
            "method"
        )))
    );
    assert_eq!(
        S2cEnvelope::from_amf3_value(&Value::map([("err", Value::from("ok"))])),
        Err(ProtocolError::Envelope(EnvelopeError::MissingField(
            "callback"
        )))
    );
}

#[test]
fn test_28_split_length_prefixed_subpackets_edge_cases() {
    assert_eq!(
        split_length_prefixed_subpackets(&[]),
        Err(ProtocolError::Frame(FrameError::ZeroBodyLength))
    );
    assert!(matches!(
        split_length_prefixed_subpackets(&[0x00, 0x05]),
        Err(ProtocolError::Frame(
            FrameError::InvalidMultiSubPacket { .. }
        ))
    ));
    assert!(matches!(
        split_length_prefixed_subpackets(&[0x00, 0x00, 0x00, 0x10, 1, 2, 3]),
        Err(ProtocolError::Frame(FrameError::InvalidMultiSubPacket {
            declared_len: 16,
            remaining: 3,
            ..
        }))
    ));
}

#[test]
fn test_29_associative_string_keyed_bingo_map_from_live_capture() {
    let mut task_obj = Amf3Object::anonymous_dynamic();
    for k in 1..=19 {
        task_obj.insert(k.to_string(), Value::Int(if k >= 8 { 110 } else { k % 2 }));
    }
    let bingo = Value::map([
        ("grid_light", Value::empty_array()),
        ("grid_reward", Value::empty_array()),
        ("star1_num", Value::Int(0)),
        ("star2_num", Value::Int(0)),
        ("task", Value::Object(task_obj)),
    ]);
    let wire = encode_s2c_single_frame(
        &ServerTxEncoder::new(),
        &S2cEnvelope::ok_response("bingo.getInfo_15", bingo.clone()),
        true,
    )
    .unwrap();
    let mut rx = ServerRxDecoder::new();
    rx.feed(&wire);
    assert_eq!(
        decode_s2c_frame_batch(&rx.next_frame().unwrap().unwrap())
            .unwrap()
            .items[0]
            .ret,
        bingo
    );
}

#[test]
fn test_30_c2s_auto_mode_single_byte_primitives_and_unrecognized_header() {
    let mut rx = ClientRxDecoder::new(C2sFrameMode::Auto);
    rx.feed(&encode_c2s_raw_frame(&[0x01]).unwrap());
    let f = rx.next_frame().unwrap().unwrap();
    assert_eq!(
        (f.kind, amf3::decode(&f.amf3_payload).unwrap().0),
        (C2sWireKind::Raw4Byte, Value::Null)
    );

    let mut rx_bad = ClientRxDecoder::new(C2sFrameMode::Auto);
    rx_bad.feed(&[0, 0, 0, 10, 0xFF, 0, 0, 0]);
    assert!(matches!(
        rx_bad.next_frame(),
        Err(ProtocolError::Frame(FrameError::UnrecognizedC2sHeader(_)))
    ));
}

#[test]
fn test_31_server_rx_limits_and_buffer_compaction_across_many_frames() {
    let tx = ServerTxEncoder::new();
    let mut rx = ServerRxDecoder::new().with_limits(8192, 16384);
    for i in 0..200 {
        let env = S2cEnvelope::ok_response(
            format!("bag.bagInfo_{i}"),
            Value::map([("slot", Value::Int(i)), ("item_tid", Value::Int(60000 + i))]),
        );
        rx.feed(&encode_s2c_single_frame(&tx, &env, i % 2 == 0).unwrap());
        assert_eq!(
            decode_s2c_frame_batch(&rx.next_frame().unwrap().unwrap())
                .unwrap()
                .items[0],
            env
        );
    }
    assert_eq!(rx.buffered_len(), 0);
}

#[test]
fn test_32_server_rx_decompression_bomb_rejected() {
    let wire = encode_s2c_single_frame(
        &ServerTxEncoder::new(),
        &S2cEnvelope::ok_response("huge_1", Value::ByteArray(vec![0xAA; 8192])),
        true,
    )
    .unwrap();
    assert!(wire.len() < 256);
    let mut rx = ServerRxDecoder::new().with_limits(4096, 1024);
    rx.feed(&wire);
    assert_eq!(
        rx.next_frame(),
        Err(ProtocolError::Zlib(ZlibError::OutputLimitExceeded {
            max_output_size: 1024
        }))
    );
}

#[test]
fn test_33_c_zlib_interop_binary_all_byte_values() {
    let c_bin = decode_hex(
        "78da6360646266616563e7e0e4e2e6e1e5e3171014121611151397909492969195935750545256515553d7d0d4d2d6d1d5d33730343236313533b7b0b4b2b6b1b5b37770747276717573f7f0f4f2f6f1f5f30f080c0a0e090d0b8f888c8a8e898d8b4f484c4a4e494d4bcfc8cccacec9cdcb2f282c2a2e292d2bafa8acaaaea9adab6f686c6a6e696d6befe8eceaeee9edeb9f3071d2e42953a74d9f3173d6ec3973e7cd5fb070d1e2254b972d5fb172d5ea356bd7addfb071d3e62d5bb76ddfb173d7ee3d7bf7ed3f70f0d0e123478f1d3f71f2d4e93367cf9dbf70f1d2e52b57af5dbf71f3d6ed3b77efdd7ff0f0d1e3274f9f3d7ff1f2d5eb376fdfbdfff0f1d3e72f5fbf7dfff1f3d7ef3f7ffffd6718f5ffa8ff47fd3feaff51ff8ffa7f04fa1f004138fc2e",
    );
    let expected: Vec<u8> = (0..2048).map(|i| (i & 0xFF) as u8).collect();
    assert_eq!(zlib_decompress(&c_bin).unwrap(), expected);
    let rust_comp = zlib_compress(&expected);
    assert!(rust_comp.len() < 400);
    assert_eq!(zlib_decompress(&rust_comp).unwrap(), expected);
}

#[test]
fn test_34_amf3_associative_array_envelope_compatibility() {
    let assoc_req = Value::Array {
        dense: Vec::new(),
        assoc: vec![
            ("method".into(), Value::from("user.getUser")),
            ("args".into(), Value::empty_array()),
            ("token".into(), Value::from("tok_assoc")),
            (
                "callback".into(),
                Value::Array {
                    dense: Vec::new(),
                    assoc: vec![("callbackName".into(), Value::from("user.getUser_7"))],
                },
            ),
        ],
    };
    let parsed_req = RpcRequest::from_amf3_value(&assoc_req).unwrap();
    assert_eq!(
        (
            parsed_req.method.as_str(),
            parsed_req.callback_name.as_str(),
            parsed_req.token.as_str()
        ),
        ("user.getUser", "user.getUser_7", "tok_assoc")
    );

    let assoc_resp = Value::Array {
        dense: Vec::new(),
        assoc: vec![
            ("err".into(), Value::from("ok")),
            ("callback".into(), Value::from("re.chat.getMsg")),
            ("ret".into(), Value::from("hello world")),
        ],
    };
    let parsed_resp = S2cEnvelope::from_amf3_value(&assoc_resp).unwrap();
    assert!(parsed_resp.is_push_topic());
    assert_eq!(parsed_resp.ret, Value::from("hello world"));
}

#[test]
fn test_35_error_display_and_std_error_source_implementations() {
    for e in [
        ProtocolError::from(Amf3Error::UnexpectedEof {
            offset: 3,
            needed: 8,
            remaining: 2,
        }),
        ZlibError::InvalidBlockType.into(),
        FrameError::ZeroBodyLength.into(),
        EnvelopeError::EmptyMultiBatch.into(),
        BtDecryptError::InvalidKeyIndex(99).into(),
    ] {
        assert!(!e.to_string().is_empty());
        assert!(std::error::Error::source(&e).is_some());
    }
}

#[test]
fn test_36_rpc_request_empty_string_and_scalar_args_handled_gracefully() {
    let parsed = make_rpc_map(
        "city.enterShadowInfo",
        Value::from(""),
        "tok_city",
        "city.enterShadowInfo_12",
    );
    assert_eq!(parsed.method, "city.enterShadowInfo");
    assert!(parsed.args.is_empty());
    assert_eq!(
        (parsed.arg_zero(), parsed.raw_args.as_ref()),
        (None, Some(&Value::from("")))
    );

    let parsed_scalar = make_rpc_map(
        "activity.pingFlag",
        Value::Int(42),
        "tok_1",
        "activity.pingFlag_3",
    );
    assert_eq!(parsed_scalar.args, vec![Value::Int(42)]);
    assert_eq!(parsed_scalar.arg_at_lua0(1), Some(&Value::Int(42)));
}

#[test]
fn test_37_rpc_request_lua_zero_indexed_mixed_array_and_sparse_assoc_preserved() {
    let mixed_args = Value::Array {
        dense: vec![Value::Int(90_000_001), Value::Int(5)],
        assoc: vec![
            ("0".into(), Value::Int(30_001)),
            ("4".into(), Value::Int(99)),
            ("tag".into(), Value::from("extra")),
        ],
    };
    let parsed = make_rpc_map("bag.useItem", mixed_args, "tok_bag", "bag.useItem_8");
    assert_eq!(parsed.arg_zero, Some(Value::Int(30_001)));
    for (idx, exp) in [
        (0, Value::Int(30_001)),
        (1, Value::Int(90_000_001)),
        (2, Value::Int(5)),
        (3, Value::Null),
        (4, Value::Int(99)),
    ] {
        assert_eq!(parsed.arg_at_lua0(idx), Some(&exp));
    }
    assert_eq!(
        parsed.args,
        vec![
            Value::Int(90_000_001),
            Value::Int(5),
            Value::Null,
            Value::Int(99)
        ]
    );
    assert_eq!(parsed.named_arg("tag"), Some(&Value::from("extra")));

    let rt_parsed = RpcRequest::from_amf3_bytes(&parsed.to_amf3_bytes().unwrap()).unwrap();
    assert_eq!(rt_parsed, parsed);
    assert_eq!(
        (rt_parsed.arg_at_lua0(0), rt_parsed.arg_at_lua0(4)),
        (Some(&Value::Int(30_001)), Some(&Value::Int(99)))
    );
}

#[test]
fn test_38_rpc_request_object_map_zero_only_named_and_sparse_nil_hole() {
    let p_zero = make_rpc_map(
        "forge.reinforce",
        Value::map([("0", Value::Int(20_001))]),
        "tok",
        "forge.reinforce_1",
    );
    assert_eq!(
        (
            p_zero.arg_zero(),
            p_zero.arg_at_lua0(0),
            p_zero.arg_at_lua0(1)
        ),
        (Some(&Value::Int(20_001)), Some(&Value::Int(20_001)), None)
    );
    assert_eq!(p_zero.args, vec![Value::Int(20_001)]);

    let p_sparse = make_rpc_map(
        "hero.equip",
        Value::map([("2", Value::Int(777))]),
        "tok",
        "hero.equip_2",
    );
    assert_eq!(p_sparse.args, vec![Value::Null, Value::Int(777)]);
    assert_eq!(
        (p_sparse.arg_at_lua0(1), p_sparse.arg_at_lua0(2)),
        (None, Some(&Value::Int(777)))
    );

    let p_named = make_rpc_map(
        "activitySoulStoneRecruit.openBox",
        Value::map([
            ("boxId", Value::Int(3)),
            ("brid", Value::Int(888)),
            ("token", Value::from("sec")),
        ]),
        "tok",
        "activitySoulStoneRecruit.openBox_9",
    );
    assert!(p_named.args.is_empty());
    assert_eq!(
        (
            p_named.named_arg("boxId"),
            p_named.named_arg("brid"),
            p_named.named_arg("token")
        ),
        (
            Some(&Value::Int(3)),
            Some(&Value::Int(888)),
            Some(&Value::from("sec"))
        )
    );

    let p_012 = make_rpc_map(
        "bag.useItem",
        Value::map([
            ("0", Value::Int(30_005)),
            ("1", Value::Int(90_000_099)),
            ("2", Value::Int(3)),
        ]),
        "tok",
        "bag.useItem_10",
    );
    assert_eq!(
        (
            p_012.arg_zero(),
            p_012.arg_at_lua0(0),
            p_012.arg_at_lua0(1),
            p_012.arg_at_lua0(2)
        ),
        (
            Some(&Value::Int(30_005)),
            Some(&Value::Int(30_005)),
            Some(&Value::Int(90_000_099)),
            Some(&Value::Int(3))
        )
    );
    assert_eq!(p_012.args, vec![Value::Int(90_000_099), Value::Int(3)]);
}

#[test]
fn test_39_wave1_multi_item_default_direct_envelope_and_mixed_traits() {
    assert_eq!(
        MultiItemEncoding::default(),
        MultiItemEncoding::InlineObject
    );

    let complex_ret = Value::map([
        (
            "heroes",
            Value::dense_array(vec![
                Value::Object(Amf3Object {
                    class_name: "vo.HeroVO".into(),
                    dynamic: false,
                    sealed_members: vec![
                        ("hid".into(), Value::Int(1001)),
                        ("name".into(), Value::from("Quan Vũ")),
                    ],
                    dynamic_members: Vec::new(),
                    externalized: None,
                }),
                Value::Object(Amf3Object {
                    class_name: "vo.HeroVO".into(),
                    dynamic: false,
                    sealed_members: vec![
                        ("hid".into(), Value::Int(1002)),
                        ("name".into(), Value::from("Trương Phi")),
                    ],
                    dynamic_members: Vec::new(),
                    externalized: None,
                }),
            ]),
        ),
        ("silver", Value::from(2_500_000_000i64)),
    ]);

    for env in [
        S2cEnvelope::ok_response("hero.getAll_9", complex_ret)
            .with_token("tok_direct")
            .with_time(1_795_500_999),
        S2cEnvelope::error_response("hero.getAll_9", "err_busy"),
        S2cEnvelope::ping().with_time(1_795_500_999),
        S2cEnvelope::ok_response("noop_1", Value::Undefined),
    ] {
        let direct = env.to_amf3_bytes().unwrap();
        let via_val = amf3::encode(&env.to_amf3_value()).unwrap();
        assert_eq!(direct, via_val);
        assert_eq!(
            S2cEnvelope::from_amf3_bytes(&direct).unwrap(),
            if matches!(env.ret, Value::Undefined) {
                S2cEnvelope {
                    ret: Value::Null,
                    ..env
                }
            } else {
                env
            }
        );
    }

    let payload = b"exact_boundary_zlib_payload_1234567890";
    let z = zlib_compress(payload);
    assert_eq!(
        zlib_decompress_with_limit(&z, payload.len()).unwrap(),
        payload
    );
    assert_eq!(
        zlib_decompress_with_limit(&z, payload.len() - 1),
        Err(ZlibError::OutputLimitExceeded {
            max_output_size: payload.len() - 1
        })
    );
    assert_eq!(
        zlib_decompress_with_limit(&zlib_compress(b""), 0).unwrap(),
        b""
    );
    assert_eq!(
        zlib_decompress_with_limit(&z[..z.len() - 2], 1024),
        Err(ZlibError::UnexpectedEof)
    );
}
