use std::env;
use std::fs;
use std::path::{Path, PathBuf};

use gserver_protocol::amf3::{
    self, Amf3Object, Value, AMF3_INT_MAX, AMF3_INT_MIN, MARKER_ARRAY, MARKER_DOUBLE,
    MARKER_INTEGER, MARKER_OBJECT, MARKER_STRING,
};
use gserver_protocol::frame::{
    C2sFrameMode, ClientRxDecoder, S2cFlags, ServerRxDecoder, ServerTxEncoder,
};
use gserver_protocol::rpc::{
    decode_s2c_frame_batch, encode_s2c_multi_frame, encode_s2c_single_frame, MultiItemEncoding,
    RpcRequest, S2cEnvelope,
};
use serde_json::{json, Value as JsonValue};

/// Resolves `<repo_root>/tools/golden_amf3` from `CARGO_MANIFEST_DIR`
/// (`<repo_root>/cobalt-relay/crates/gserver-protocol`).
fn golden_dir() -> PathBuf {
    let manifest_dir = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    manifest_dir
        .join("..")
        .join("..")
        .join("..")
        .join("tools")
        .join("golden_amf3")
}

fn should_update_golden() -> bool {
    matches!(
        env::var("UPDATE_GOLDEN_AMF3").as_deref(),
        Ok("1") | Ok("true") | Ok("yes")
    )
}

fn hex_prefix(bytes: &[u8], max_len: usize) -> String {
    bytes
        .iter()
        .take(max_len)
        .map(|b| format!("{b:02x}"))
        .collect::<Vec<_>>()
        .join("")
}

fn assert_or_write_bytes(path: &Path, expected: &[u8]) {
    if should_update_golden() || !path.exists() {
        if let Some(parent) = path.parent() {
            fs::create_dir_all(parent).expect("create golden_amf3 directory");
        }
        fs::write(path, expected).expect("write golden .amf3 fixture");
        return;
    }
    let committed = fs::read(path).unwrap_or_else(|e| {
        panic!(
            "failed to read committed golden fixture {}: {e}",
            path.display()
        )
    });
    assert_eq!(
        committed,
        expected,
        "golden wire fixture {} drifted! committed len={}, generated len={}; \
         committed prefix={}, generated prefix={}. \
         Re-run with UPDATE_GOLDEN_AMF3=1 if this wire change is intentional.",
        path.display(),
        committed.len(),
        expected.len(),
        hex_prefix(&committed, 32),
        hex_prefix(expected, 32),
    );
}

fn assert_or_write_json(path: &Path, value: &JsonValue) {
    let mut rendered = serde_json::to_string_pretty(value).expect("serialize golden manifest json");
    rendered.push('\n');
    if should_update_golden() || !path.exists() {
        if let Some(parent) = path.parent() {
            fs::create_dir_all(parent).expect("create golden_amf3 directory");
        }
        fs::write(path, rendered.as_bytes()).expect("write golden manifest.json");
        return;
    }
    let committed = fs::read_to_string(path)
        .unwrap_or_else(|e| panic!("failed to read committed manifest {}: {e}", path.display()));
    let normalized_committed = committed.replace("\r\n", "\n");
    assert_eq!(
        normalized_committed,
        rendered,
        "golden manifest {} drifted! Re-run with UPDATE_GOLDEN_AMF3=1 if intentional.",
        path.display()
    );
}

fn build_u29_int_boundary_envelope() -> S2cEnvelope {
    let ret = Value::map([
        ("int_zero", Value::Int(0)),
        ("int_max_u29", Value::Int(AMF3_INT_MAX)),
        ("int_over_u29", Value::from(i64::from(AMF3_INT_MAX) + 1)),
        ("int_neg_one", Value::Int(-1)),
        ("int_neg_128", Value::Int(-128)),
        ("int_min_u29", Value::Int(AMF3_INT_MIN)),
        ("int_under_u29", Value::from(i64::from(AMF3_INT_MIN) - 1)),
        ("combat_power_high", Value::from(1_250_000_000i64)),
        ("silver_large", Value::from(9_007_199_254_740_991i64)),
        ("frac_double", Value::Double(std::f64::consts::PI)),
    ]);
    S2cEnvelope::ok_response("user.getUser_101", ret)
        .with_token("101")
        .with_time(1_750_000_000)
}

fn build_arrays_objects_empty_envelope() -> S2cEnvelope {
    let ret = Value::map([
        (
            "dense_array",
            Value::dense_array(vec![Value::Int(10), Value::Int(20), Value::Int(30)]),
        ),
        (
            "mixed_array",
            Value::Array {
                dense: vec![Value::from("first"), Value::from("second")],
                assoc: vec![
                    ("tag".into(), Value::from("vip")),
                    ("score".into(), Value::Int(999)),
                ],
            },
        ),
        (
            "assoc_only_array",
            Value::Array {
                dense: Vec::new(),
                assoc: vec![
                    ("k1".into(), Value::Int(1)),
                    ("k2".into(), Value::Bool(true)),
                ],
            },
        ),
        (
            "dynamic_object",
            Value::map([
                ("a", Value::Int(7)),
                ("b", Value::from("hello")),
                ("flag", Value::Bool(false)),
                ("nil_field", Value::Null),
            ]),
        ),
        ("empty_array", Value::empty_array()),
        (
            "empty_object",
            Value::Object(Amf3Object::anonymous_dynamic()),
        ),
    ]);
    S2cEnvelope::ok_response("bag.bagInfo_102", ret)
        .with_token("102")
        .with_time(1_750_000_001)
}

fn make_sealed_hero(hid: i32, htid: i32, quality: i32, faction: &str, title: &str) -> Value {
    Value::Object(Amf3Object {
        class_name: "HeroSlot".into(),
        dynamic: true,
        sealed_members: vec![
            ("hid".into(), Value::Int(hid)),
            ("htid".into(), Value::Int(htid)),
            ("quality".into(), Value::Int(quality)),
            ("faction".into(), Value::from(faction)),
        ],
        dynamic_members: vec![("title".into(), Value::from(title))],
        externalized: None,
    })
}

fn build_reference_tables_strings_traits_envelope() -> S2cEnvelope {
    let heroes = Value::dense_array(vec![
        make_sealed_hero(1001, 20001, 6, "wei", "general"),
        make_sealed_hero(1002, 20002, 6, "wei", "general"),
        make_sealed_hero(1003, 20003, 5, "shu", "general"),
        make_sealed_hero(1004, 20004, 5, "shu", "vanguard"),
    ]);
    let repeated_keys = Value::dense_array(vec![
        Value::map([
            ("attr_id", Value::Int(1)),
            ("attr_val", Value::Int(5000)),
            ("source", Value::from("soulstone")),
        ]),
        Value::map([
            ("attr_id", Value::Int(9)),
            ("attr_val", Value::Int(750)),
            ("source", Value::from("soulstone")),
        ]),
        Value::map([
            ("attr_id", Value::Int(4)),
            ("attr_val", Value::Int(420)),
            ("source", Value::from("soulstone")),
        ]),
    ]);
    let ret = Value::map([("heroes", heroes), ("repeated_keys", repeated_keys)]);
    S2cEnvelope::ok_response("hero.getAllHeroes_103", ret)
        .with_token("103")
        .with_time(1_750_000_002)
}

fn push_inline_utf8(out: &mut Vec<u8>, s: &str) {
    assert!(s.len() < 64, "helper assumes short literal strings");
    out.push(((s.len() as u8) << 1) | 1);
    out.extend_from_slice(s.as_bytes());
}

/// Builds a canonical AMF3 payload containing an explicit Object Reference Table
/// back-pointer (`0x0A <ref_idx << 1>`) for `ret.alias` pointing to `ret.primary`.
///
/// Object reference indices in this payload:
/// - index 0: outer S2cEnvelope object
/// - index 1: `callback` object
/// - index 2: `ret` object
/// - index 3: `ret.primary` object `{ id: 77, name: "shared_item" }`
/// - `ret.alias` encodes `0x0A` + U29(`3 << 1` = `0x06`) referencing index 3.
fn build_object_backref_amf3_bytes() -> Vec<u8> {
    let mut b = Vec::new();
    // obj[0]: outer S2cEnvelope (anonymous dynamic object: trait header 0x0B, empty class name 0x01)
    b.extend_from_slice(&[MARKER_OBJECT, 0x0B, 0x01]);
    push_inline_utf8(&mut b, "err");
    b.push(MARKER_STRING);
    push_inline_utf8(&mut b, "ok");

    push_inline_utf8(&mut b, "callback");
    // obj[1]: callback (trait ref 0 => U29(0x01): bit0=1 inline obj, bit1=0 trait ref, idx=0)
    b.extend_from_slice(&[MARKER_OBJECT, 0x01]);
    push_inline_utf8(&mut b, "callbackName");
    b.push(MARKER_STRING);
    push_inline_utf8(&mut b, "ref.objectBackref_104");
    b.push(0x01); // end callback

    push_inline_utf8(&mut b, "ret");
    // obj[2]: ret (trait ref 0)
    b.extend_from_slice(&[MARKER_OBJECT, 0x01]);
    push_inline_utf8(&mut b, "primary");
    // obj[3]: primary (trait ref 0)
    b.extend_from_slice(&[MARKER_OBJECT, 0x01]);
    push_inline_utf8(&mut b, "id");
    b.extend_from_slice(&[MARKER_INTEGER, 77]);
    push_inline_utf8(&mut b, "name");
    b.push(MARKER_STRING);
    push_inline_utf8(&mut b, "shared_item");
    b.push(0x01); // end primary

    // alias -> explicit object back-reference to obj[3]
    push_inline_utf8(&mut b, "alias");
    b.extend_from_slice(&[MARKER_OBJECT, 3u8 << 1]); // U29(6): LSB=0 => object ref index 3
    b.push(0x01); // end ret
    b.push(0x01); // end envelope
    b
}

fn build_soulstone_wash_ret() -> Value {
    let wash_attr = Value::dense_array(vec![
        Value::map([
            ("id", Value::Int(1)),
            ("val", Value::Int(12_500)),
            ("lock", Value::Int(1)),
        ]),
        Value::map([
            ("id", Value::Int(9)),
            ("val", Value::Int(1_850)),
            ("lock", Value::Int(0)),
        ]),
        Value::map([
            ("id", Value::Int(4)),
            ("val", Value::Int(920)),
            ("lock", Value::Int(0)),
        ]),
    ]);
    let halo_attr = Value::dense_array(vec![
        Value::dense_array(vec![Value::Int(1), Value::Int(4_000)]),
        Value::dense_array(vec![Value::Int(9), Value::Int(600)]),
        Value::dense_array(vec![Value::Int(5), Value::Int(350)]),
    ]);
    let bag = Value::map([
        (
            "soulStone",
            Value::map([(
                "500012",
                Value::map([
                    ("item_id", Value::Int(500_012)),
                    ("item_template_id", Value::Int(601_001)),
                    ("item_num", Value::Int(1)),
                    (
                        "va_item_text",
                        Value::map([
                            ("level", Value::Int(12)),
                            ("wash_attr", wash_attr.clone()),
                            ("halo_attr", halo_attr.clone()),
                        ]),
                    ),
                ]),
            )]),
        ),
        (
            "props",
            Value::map([(
                "100045",
                Value::map([
                    ("item_id", Value::Int(100_045)),
                    ("item_template_id", Value::Int(60_001)),
                    ("item_num", Value::Int(42)),
                ]),
            )]),
        ),
    ]);
    Value::map([
        ("item_id", Value::Int(500_012)),
        ("item_template_id", Value::Int(601_001)),
        ("wash_attr", wash_attr),
        ("halo_attr", halo_attr),
        ("bag", bag),
        ("fight_force", Value::from(310_500_000i64)),
        ("empty_locks", Value::empty_array()),
    ])
}

fn build_soulstone_wash_envelope(callback_name: &str, token: &str) -> S2cEnvelope {
    S2cEnvelope::ok_response(callback_name, build_soulstone_wash_ret())
        .with_token(token)
        .with_time(1_750_000_123)
}

fn build_s2c_multi_batch_items() -> Vec<S2cEnvelope> {
    let wash = build_soulstone_wash_envelope("soulStone.wash_301", "301");
    let update_user = S2cEnvelope::push(
        "user.updateUser",
        Value::map([
            ("silver", Value::from(500_000_000i64)),
            ("gold", Value::Int(8_888)),
            ("level", Value::Int(120)),
        ]),
    );
    let bag_push = S2cEnvelope::push(
        "re.bag.bagInfo",
        Value::map([(
            "props",
            Value::map([(
                "100045",
                Value::map([
                    ("item_id", Value::Int(100_045)),
                    ("item_num", Value::Int(41)),
                ]),
            )]),
        )]),
    );
    vec![wash, update_user, bag_push]
}

fn build_c2s_soulstone_wash_request() -> RpcRequest {
    RpcRequest::with_seq_id(
        "soulStone.wash",
        42,
        vec![
            Value::Int(500_012),
            Value::Int(1),
            Value::dense_array(vec![Value::Int(1)]),
        ],
        "tok_42",
    )
    .with_epoch_seq(7, 42)
}

#[test]
fn golden_corpus_generate_and_verify_all_fixtures() {
    let dir = golden_dir();
    let tx = ServerTxEncoder::new();

    // 1. U29 29-bit int boundary (0x04 int vs 0x05 double + negative int)
    let env_u29 = build_u29_int_boundary_envelope();
    let amf_u29 = env_u29.to_amf3_bytes().expect("encode u29");
    // Verify exact wire markers on boundary values:
    // AMF3_INT_MAX (268_435_455) => 0x04 BF FF FF FF
    assert!(
        amf_u29
            .windows(5)
            .any(|w| w == [MARKER_INTEGER, 0xBF, 0xFF, 0xFF, 0xFF]),
        "expected U29 int max 0x04 BFFFFFFF on wire"
    );
    // AMF3_INT_MIN (-268_435_456) => 0x04 C0 80 80 00
    assert!(
        amf_u29
            .windows(5)
            .any(|w| w == [MARKER_INTEGER, 0xC0, 0x80, 0x80, 0x00]),
        "expected U29 int min 0x04 C0808000 on wire"
    );
    // AMF3_INT_MAX + 1 (268_435_456) => 0x05 + IEEE-754 BE f64
    let mut over_u29_wire = vec![MARKER_DOUBLE];
    over_u29_wire.extend_from_slice(&(268_435_456.0f64).to_be_bytes());
    assert!(
        amf_u29.windows(9).any(|w| w == over_u29_wire.as_slice()),
        "expected 268_435_456 encoded as 0x05 IEEE-754 double"
    );
    // AMF3_INT_MIN - 1 (-268_435_457) => 0x05 + IEEE-754 BE f64
    let mut under_u29_wire = vec![MARKER_DOUBLE];
    under_u29_wire.extend_from_slice(&(-268_435_457.0f64).to_be_bytes());
    assert!(
        amf_u29.windows(9).any(|w| w == under_u29_wire.as_slice()),
        "expected -268_435_457 encoded as 0x05 IEEE-754 double"
    );
    let frame_u29 = encode_s2c_single_frame(&tx, &env_u29, false).expect("frame u29");
    let mut rx = ServerRxDecoder::new();
    rx.feed(&frame_u29);
    let dec_u29 = decode_s2c_frame_batch(&rx.next_frame().unwrap().unwrap()).unwrap();
    assert_eq!(dec_u29.items, vec![env_u29]);

    // 2. Dense 0x09 array vs associative 0x09 array vs 0x0A object vs empty array/object
    let env_collections = build_arrays_objects_empty_envelope();
    let amf_collections = env_collections.to_amf3_bytes().expect("encode collections");
    // empty_array must encode with 0x09 0x01 0x01
    assert!(
        amf_collections
            .windows(3)
            .any(|w| w == [MARKER_ARRAY, 0x01, 0x01]),
        "expected empty 0x09 array wire sequence [0x09, 0x01, 0x01]"
    );
    let frame_collections =
        encode_s2c_single_frame(&tx, &env_collections, false).expect("frame collections");
    rx.feed(&frame_collections);
    let dec_collections = decode_s2c_frame_batch(&rx.next_frame().unwrap().unwrap()).unwrap();
    assert_eq!(dec_collections.items, vec![env_collections]);

    // 3. String & Traits reference tables
    let env_refs = build_reference_tables_strings_traits_envelope();
    let amf_refs = env_refs.to_amf3_bytes().expect("encode refs");
    // Verify "soulstone" only appears once on the wire (remaining 2 occurrences are string refs)
    let soulstone_count = amf_refs
        .windows(b"soulstone".len())
        .filter(|w| *w == b"soulstone")
        .count();
    assert_eq!(
        soulstone_count, 1,
        "expected string reference table to deduplicate 'soulstone' to 1 literal occurrence"
    );
    // Verify "HeroSlot" trait class name only appears once on the wire (3 subsequent instances use trait ref)
    let hero_slot_count = amf_refs
        .windows(b"HeroSlot".len())
        .filter(|w| *w == b"HeroSlot")
        .count();
    assert_eq!(
        hero_slot_count, 1,
        "expected trait reference table to deduplicate 'HeroSlot' to 1 literal occurrence"
    );
    let frame_refs = encode_s2c_single_frame(&tx, &env_refs, false).expect("frame refs");
    rx.feed(&frame_refs);
    let dec_refs = decode_s2c_frame_batch(&rx.next_frame().unwrap().unwrap()).unwrap();
    assert_eq!(dec_refs.items, vec![env_refs]);

    // 4. Object reference table back-pointer
    let amf_obj_ref = build_object_backref_amf3_bytes();
    let (val_obj_ref, used_obj_ref) = amf3::decode(&amf_obj_ref).expect("decode obj backref");
    assert_eq!(used_obj_ref, amf_obj_ref.len());
    let env_obj_ref = S2cEnvelope::from_amf3_value(&val_obj_ref).expect("envelope obj backref");
    assert_eq!(
        env_obj_ref.ret.get_field("primary"),
        env_obj_ref.ret.get_field("alias"),
        "object back-reference must decode identically to primary object"
    );
    let frame_obj_ref = tx
        .encode_single(&amf_obj_ref, false)
        .expect("frame obj backref");
    rx.feed(&frame_obj_ref);
    let dec_obj_ref = decode_s2c_frame_batch(&rx.next_frame().unwrap().unwrap()).unwrap();
    assert_eq!(dec_obj_ref.items, vec![env_obj_ref]);

    // 5. Real gameplay payload: SoulStone wash_attr + halo_attr 2D array + bag delta (uncompressed)
    let env_soulstone = build_soulstone_wash_envelope("soulStone.wash_205", "205");
    let amf_soulstone = env_soulstone.to_amf3_bytes().expect("encode soulstone");
    let frame_soulstone =
        encode_s2c_single_frame(&tx, &env_soulstone, false).expect("frame soulstone");
    rx.feed(&frame_soulstone);
    let dec_soulstone = decode_s2c_frame_batch(&rx.next_frame().unwrap().unwrap()).unwrap();
    assert_eq!(dec_soulstone.items, vec![env_soulstone.clone()]);

    // 6. Real gameplay payload: SoulStone wash + bag delta (zlib-compressed S2C frame)
    let frame_soulstone_zip =
        encode_s2c_single_frame(&tx, &env_soulstone, true).expect("frame soulstone zip");
    assert_eq!(frame_soulstone_zip[5], 1, "S2C zipped flag must be 1");
    assert!(
        frame_soulstone_zip.len() < frame_soulstone.len(),
        "zlib compressed S2C frame should be smaller than uncompressed"
    );
    rx.feed(&frame_soulstone_zip);
    let dec_soulstone_zip = decode_s2c_frame_batch(&rx.next_frame().unwrap().unwrap()).unwrap();
    assert_eq!(dec_soulstone_zip.items, vec![env_soulstone]);

    // 7. Multi-item S2C batch frame (zlib-compressed, InlineObject)
    let multi_items = build_s2c_multi_batch_items();
    let frame_multi = encode_s2c_multi_frame(
        &tx,
        &multi_items,
        Some("301"),
        Some(1_750_000_200),
        true,
        MultiItemEncoding::InlineObject,
    )
    .expect("frame multi");
    assert_eq!(
        S2cFlags::from_bytes(frame_multi[4..8].try_into().unwrap()),
        S2cFlags::new(true, true)
    );
    rx.feed(&frame_multi);
    let dec_multi = decode_s2c_frame_batch(&rx.next_frame().unwrap().unwrap()).unwrap();
    assert_eq!(dec_multi.items, multi_items);
    assert_eq!(dec_multi.token.as_deref(), Some("301"));
    assert_eq!(dec_multi.time, Some(1_750_000_200));

    // 8. C2S 24-byte LCPacket (zlib-compressed + BabelTime MD5)
    let c2s_req = build_c2s_soulstone_wash_request();
    let amf_c2s = c2s_req.to_amf3_bytes().expect("encode c2s");
    let frame_c2s = c2s_req.to_lcpacket_frame(true).expect("frame c2s");
    let mut c2s_rx = ClientRxDecoder::new(C2sFrameMode::LcPacket24);
    c2s_rx.feed(&frame_c2s);
    let dec_c2s_frame = c2s_rx.next_frame().unwrap().unwrap();
    let dec_c2s_req = RpcRequest::from_amf3_bytes(&dec_c2s_frame.amf3_payload).unwrap();
    assert_eq!(dec_c2s_req.method, "soulStone.wash");
    assert_eq!(dec_c2s_req.callback_name, "soulStone.wash_42");
    assert_eq!(dec_c2s_req.epoch_seq(), Some((7, 42)));

    // Write or verify all binary .amf3 fixtures
    let fixtures: [(&str, &[u8]); 8] = [
        ("01_u29_int_boundary.amf3", &frame_u29),
        ("02_arrays_objects_empty.amf3", &frame_collections),
        ("03_reference_tables_strings_traits.amf3", &frame_refs),
        ("04_reference_table_object_backref.amf3", &frame_obj_ref),
        ("05_soulstone_wash_and_bag_delta.amf3", &frame_soulstone),
        ("06_soulstone_wash_zipped.amf3", &frame_soulstone_zip),
        ("07_s2c_multi_batch_zipped.amf3", &frame_multi),
        ("08_c2s_lcpacket_soulstone_wash.amf3", &frame_c2s),
    ];
    for (filename, bytes) in fixtures {
        assert_or_write_bytes(&dir.join(filename), bytes);
    }

    // Build and assert/write deterministic manifest.json consumed by tools/run_kestrel_wire_test.py
    let manifest = json!({
        "schema_version": 1,
        "generator": "cobalt-relay/crates/gserver-protocol/tests/amf3_golden_corpus.rs",
        "fixtures": [
            {
                "id": "u29_int_boundary",
                "file": "01_u29_int_boundary.amf3",
                "frame_kind": "s2c_single",
                "zipped": false,
                "wire_len": frame_u29.len(),
                "amf3_len": amf_u29.len(),
                "assertions": [
                    {"path": "err", "kind": "string", "value": "ok"},
                    {"path": "callback.callbackName", "kind": "string", "value": "user.getUser_101"},
                    {"path": "token", "kind": "string", "value": "101"},
                    {"path": "time", "kind": "double", "value": 1750000000.0},
                    {"path": "ret.int_zero", "kind": "int", "value": 0},
                    {"path": "ret.int_max_u29", "kind": "int", "value": 268435455},
                    {"path": "ret.int_over_u29", "kind": "double", "value": 268435456.0},
                    {"path": "ret.int_neg_one", "kind": "int", "value": -1},
                    {"path": "ret.int_neg_128", "kind": "int", "value": -128},
                    {"path": "ret.int_min_u29", "kind": "int", "value": -268435456},
                    {"path": "ret.int_under_u29", "kind": "double", "value": -268435457.0},
                    {"path": "ret.combat_power_high", "kind": "double", "value": 1250000000.0},
                    {"path": "ret.silver_large", "kind": "double", "value": 9007199254740991.0},
                    {"path": "ret.frac_double", "kind": "double", "value": std::f64::consts::PI}
                ]
            },
            {
                "id": "arrays_objects_empty",
                "file": "02_arrays_objects_empty.amf3",
                "frame_kind": "s2c_single",
                "zipped": false,
                "wire_len": frame_collections.len(),
                "amf3_len": amf_collections.len(),
                "assertions": [
                    {"path": "err", "kind": "string", "value": "ok"},
                    {"path": "callback.callbackName", "kind": "string", "value": "bag.bagInfo_102"},
                    {"path": "ret.dense_array", "kind": "array", "dense_len": 3},
                    {"path": "ret.dense_array[0]", "kind": "int", "value": 10},
                    {"path": "ret.dense_array[1]", "kind": "int", "value": 20},
                    {"path": "ret.dense_array[2]", "kind": "int", "value": 30},
                    {"path": "ret.mixed_array", "kind": "array", "dense_len": 2},
                    {"path": "ret.mixed_array[0]", "kind": "string", "value": "first"},
                    {"path": "ret.mixed_array[1]", "kind": "string", "value": "second"},
                    {"path": "ret.mixed_array.tag", "kind": "string", "value": "vip"},
                    {"path": "ret.mixed_array.score", "kind": "int", "value": 999},
                    {"path": "ret.assoc_only_array", "kind": "map"},
                    {"path": "ret.assoc_only_array.k1", "kind": "int", "value": 1},
                    {"path": "ret.assoc_only_array.k2", "kind": "bool", "value": true},
                    {"path": "ret.dynamic_object", "kind": "map"},
                    {"path": "ret.dynamic_object.a", "kind": "int", "value": 7},
                    {"path": "ret.dynamic_object.b", "kind": "string", "value": "hello"},
                    {"path": "ret.dynamic_object.flag", "kind": "bool", "value": false},
                    {"path": "ret.dynamic_object.nil_field", "kind": "null"},
                    {"path": "ret.empty_array", "kind": "array", "dense_len": 0},
                    {"path": "ret.empty_object", "kind": "map"}
                ]
            },
            {
                "id": "reference_tables_strings_traits",
                "file": "03_reference_tables_strings_traits.amf3",
                "frame_kind": "s2c_single",
                "zipped": false,
                "wire_len": frame_refs.len(),
                "amf3_len": amf_refs.len(),
                "assertions": [
                    {"path": "err", "kind": "string", "value": "ok"},
                    {"path": "callback.callbackName", "kind": "string", "value": "hero.getAllHeroes_103"},
                    {"path": "ret.heroes", "kind": "array", "dense_len": 4},
                    {"path": "ret.heroes[0].hid", "kind": "int", "value": 1001},
                    {"path": "ret.heroes[0].faction", "kind": "string", "value": "wei"},
                    {"path": "ret.heroes[0].title", "kind": "string", "value": "general"},
                    {"path": "ret.heroes[1].hid", "kind": "int", "value": 1002},
                    {"path": "ret.heroes[1].faction", "kind": "string", "value": "wei"},
                    {"path": "ret.heroes[2].faction", "kind": "string", "value": "shu"},
                    {"path": "ret.heroes[3].title", "kind": "string", "value": "vanguard"},
                    {"path": "ret.repeated_keys", "kind": "array", "dense_len": 3},
                    {"path": "ret.repeated_keys[0].source", "kind": "string", "value": "soulstone"},
                    {"path": "ret.repeated_keys[1].attr_id", "kind": "int", "value": 9},
                    {"path": "ret.repeated_keys[2].attr_val", "kind": "int", "value": 420},
                    {"path": "ret.repeated_keys[2].source", "kind": "string", "value": "soulstone"}
                ]
            },
            {
                "id": "reference_table_object_backref",
                "file": "04_reference_table_object_backref.amf3",
                "frame_kind": "s2c_single",
                "zipped": false,
                "wire_len": frame_obj_ref.len(),
                "amf3_len": amf_obj_ref.len(),
                "assertions": [
                    {"path": "err", "kind": "string", "value": "ok"},
                    {"path": "callback.callbackName", "kind": "string", "value": "ref.objectBackref_104"},
                    {"path": "ret.primary.id", "kind": "int", "value": 77},
                    {"path": "ret.primary.name", "kind": "string", "value": "shared_item"},
                    {"path": "ret.alias.id", "kind": "int", "value": 77},
                    {"path": "ret.alias.name", "kind": "string", "value": "shared_item"}
                ]
            },
            {
                "id": "soulstone_wash_and_bag_delta",
                "file": "05_soulstone_wash_and_bag_delta.amf3",
                "frame_kind": "s2c_single",
                "zipped": false,
                "wire_len": frame_soulstone.len(),
                "amf3_len": amf_soulstone.len(),
                "assertions": [
                    {"path": "err", "kind": "string", "value": "ok"},
                    {"path": "callback.callbackName", "kind": "string", "value": "soulStone.wash_205"},
                    {"path": "ret.item_id", "kind": "int", "value": 500012},
                    {"path": "ret.item_template_id", "kind": "int", "value": 601001},
                    {"path": "ret.wash_attr", "kind": "array", "dense_len": 3},
                    {"path": "ret.wash_attr[0].id", "kind": "int", "value": 1},
                    {"path": "ret.wash_attr[0].val", "kind": "int", "value": 12500},
                    {"path": "ret.wash_attr[0].lock", "kind": "int", "value": 1},
                    {"path": "ret.wash_attr[2].id", "kind": "int", "value": 4},
                    {"path": "ret.wash_attr[2].val", "kind": "int", "value": 920},
                    {"path": "ret.halo_attr", "kind": "array", "dense_len": 3},
                    {"path": "ret.halo_attr[0]", "kind": "array", "dense_len": 2},
                    {"path": "ret.halo_attr[0][0]", "kind": "int", "value": 1},
                    {"path": "ret.halo_attr[0][1]", "kind": "int", "value": 4000},
                    {"path": "ret.halo_attr[1][0]", "kind": "int", "value": 9},
                    {"path": "ret.halo_attr[1][1]", "kind": "int", "value": 600},
                    {"path": "ret.halo_attr[2][0]", "kind": "int", "value": 5},
                    {"path": "ret.halo_attr[2][1]", "kind": "int", "value": 350},
                    {"path": "ret.bag.soulStone.500012.va_item_text.level", "kind": "int", "value": 12},
                    {"path": "ret.bag.soulStone.500012.va_item_text.halo_attr[0][1]", "kind": "int", "value": 4000},
                    {"path": "ret.bag.props.100045.item_num", "kind": "int", "value": 42},
                    {"path": "ret.fight_force", "kind": "double", "value": 310500000.0},
                    {"path": "ret.empty_locks", "kind": "array", "dense_len": 0}
                ]
            },
            {
                "id": "soulstone_wash_zipped",
                "file": "06_soulstone_wash_zipped.amf3",
                "frame_kind": "s2c_single",
                "zipped": true,
                "wire_len": frame_soulstone_zip.len(),
                "amf3_len": amf_soulstone.len(),
                "assertions": [
                    {"path": "err", "kind": "string", "value": "ok"},
                    {"path": "callback.callbackName", "kind": "string", "value": "soulStone.wash_205"},
                    {"path": "ret.wash_attr", "kind": "array", "dense_len": 3},
                    {"path": "ret.wash_attr[1].id", "kind": "int", "value": 9},
                    {"path": "ret.wash_attr[1].val", "kind": "int", "value": 1850},
                    {"path": "ret.halo_attr[2][1]", "kind": "int", "value": 350},
                    {"path": "ret.fight_force", "kind": "double", "value": 310500000.0}
                ]
            },
            {
                "id": "s2c_multi_batch_zipped",
                "file": "07_s2c_multi_batch_zipped.amf3",
                "frame_kind": "s2c_multi",
                "zipped": true,
                "wire_len": frame_multi.len(),
                "assertions": [
                    {"path": "err", "kind": "string", "value": "ok"},
                    {"path": "token", "kind": "string", "value": "301"},
                    {"path": "time", "kind": "double", "value": 1750000200.0},
                    {"path": "ret", "kind": "array", "dense_len": 3},
                    {"path": "ret[0].callback.callbackName", "kind": "string", "value": "soulStone.wash_301"},
                    {"path": "ret[0].ret.halo_attr[0][1]", "kind": "int", "value": 4000},
                    {"path": "ret[1].callback.callbackName", "kind": "string", "value": "user.updateUser"},
                    {"path": "ret[1].ret.silver", "kind": "double", "value": 500000000.0},
                    {"path": "ret[1].ret.gold", "kind": "int", "value": 8888},
                    {"path": "ret[2].callback.callbackName", "kind": "string", "value": "re.bag.bagInfo"},
                    {"path": "ret[2].ret.props.100045.item_num", "kind": "int", "value": 41}
                ]
            },
            {
                "id": "c2s_lcpacket_soulstone_wash",
                "file": "08_c2s_lcpacket_soulstone_wash.amf3",
                "frame_kind": "c2s_lcpacket",
                "zipped": true,
                "wire_len": frame_c2s.len(),
                "amf3_len": amf_c2s.len(),
                "assertions": [
                    {"path": "method", "kind": "string", "value": "soulStone.wash"},
                    {"path": "token", "kind": "string", "value": "tok_42"},
                    {"path": "callback.callbackName", "kind": "string", "value": "soulStone.wash_42"},
                    {"path": "epoch", "kind": "double", "value": 7.0},
                    {"path": "seq", "kind": "double", "value": 42.0},
                    {"path": "args", "kind": "array", "dense_len": 3},
                    {"path": "args[0]", "kind": "int", "value": 500012},
                    {"path": "args[1]", "kind": "int", "value": 1},
                    {"path": "args[2]", "kind": "array", "dense_len": 1},
                    {"path": "args[2][0]", "kind": "int", "value": 1}
                ]
            }
        ]
    });
    assert_or_write_json(&dir.join("manifest.json"), &manifest);
}
