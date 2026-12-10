use std::collections::HashSet;

use gserver_protocol::{
    amf3::{self, AMF3_INT_MAX, AMF3_INT_MIN},
    frame::encode_c2s_lcpacket,
    md5::{compute_babeltime_md5, md5_digest},
    Amf3Object, C2sFrameMode, ClientRxDecoder, FrameError, ProtocolError, RpcRequest, S2cEnvelope,
    ServerRxDecoder, ServerTxEncoder, Value,
};
use gserver_rpc_catalog::{
    bootstrap::{
        BagSnapshot, BootstrapPhase, BootstrapSession, CopyChapterSnapshot, CopyListSnapshot,
        EnterViewSnapshot, FormationSquad, HeroFormationSnapshot, UserProfile, VaConfig,
        BAG_GRID_OPEN_TIMES_DEFAULTS, BAG_GRID_START_DEFAULTS, BAG_SUBBAG_KEYS, BOOTSTRAP_SEQUENCE,
    },
    net_const::{self, RpcDirection, ALL_NET_CONSTS, INLINE_RPC_LITERALS, NET_CONST_COUNT},
    validator::validate_response_for_method,
};

const TS: i64 = 1_795_496_852;

fn hex(bytes: &[u8]) -> String {
    bytes.iter().map(|b| format!("{b:02x}")).collect()
}

fn assert_ok_schema(method: &str, args: &[Value], cb: &str, ret: Value) {
    let env = S2cEnvelope::ok_response(cb, ret)
        .with_time(TS)
        .with_token("tok");
    validate_response_for_method(method, args, &env, true)
        .unwrap_or_else(|e| panic!("{method} valid check failed: {e:?}"));
}

fn remove_obj_field(obj: &mut Amf3Object, key: &str) {
    obj.sealed_members.retain(|(k, _)| k != key);
    obj.dynamic_members.retain(|(k, _)| k != key);
}

fn get_obj_field_mut<'a>(obj: &'a mut Amf3Object, key: &str) -> Option<&'a mut Value> {
    obj.sealed_members
        .iter_mut()
        .chain(obj.dynamic_members.iter_mut())
        .find(|(k, _)| k == key)
        .map(|(_, v)| v)
}

#[test]
fn net_const_catalog_contains_all_2107_entries_and_tm_mirror() {
    assert_eq!(ALL_NET_CONSTS.len(), 2107);
    assert_eq!(NET_CONST_COUNT, 2107);
    assert_eq!(net_const::tm::ALL_TM_NET_CONSTS.len(), 2021);

    let (mut unique_names, mut empty_methods) = (HashSet::new(), Vec::new());
    for entry in ALL_NET_CONSTS.iter() {
        assert!(
            unique_names.insert(entry.const_name),
            "duplicate constant name {}",
            entry.const_name
        );
        if entry.method.is_empty() {
            empty_methods.push((entry.const_name, entry.line));
        }
    }
    assert_eq!(empty_methods, vec![("CS_CHESS_TAKEOFF_EQUIP", 5130)]);

    let bag_entry = net_const::by_const_name("CS_GET_BAG_DATA").expect("CS_GET_BAG_DATA present");
    assert_eq!(
        (bag_entry.method, bag_entry.line, bag_entry.direction),
        ("bag.bagInfo", 86, RpcDirection::ClientToServer)
    );

    for (actual, expected) in [
        (net_const::CS_USER_LOGIN, "user.login"),
        (net_const::CS_GET_USER_BEFRO_LOGIN, "user.getUserBeforLogin"),
        (net_const::CS_OPENSWITCH_GETSWITCH, "switchfunc.getSwitch"),
        (net_const::CS_USER_GET_VA_CONFIG, "user.getVaConfig"),
        (net_const::CS_FORMATION_GET, "formation.get"),
        (
            net_const::CS_FORMATION_GET_POSITION_INFO,
            "formation.getPositionInfo",
        ),
    ] {
        assert_eq!(actual, expected);
    }
    for unknown in ["user.getUsers", "user.getUserConfig", "formation.getSquad"] {
        assert!(net_const::first_by_method(unknown).is_none());
        assert!(!net_const::is_known_rpc(unknown));
    }

    assert_eq!(INLINE_RPC_LITERALS.len(), 16);
    for spec in BOOTSTRAP_SEQUENCE {
        assert!(
            net_const::is_known_rpc(spec.method),
            "bootstrap method {} missing",
            spec.method
        );
        if spec.net_const_name != "<inline>" {
            assert_eq!(
                net_const::by_const_name(spec.net_const_name)
                    .unwrap()
                    .method,
                spec.method
            );
        }
    }
}

#[test]
fn login_init_data_proxy_and_copy_proxy_fields_match_lua_parsedata_contracts() {
    let user_amf = UserProfile::default().to_get_user_amf3();
    assert_eq!(
        user_amf
            .get_field("server_open_time")
            .and_then(Value::as_str),
        Some("20260101000000")
    );
    assert_eq!(
        user_amf
            .get_field("server_open_time")
            .and_then(Value::as_str)
            .map(str::len),
        Some(14)
    );
    assert_eq!(
        user_amf.get_field("destiny").and_then(Value::as_i64),
        Some(-1)
    );
    for k in ["execution_time", "energy_time", "gold_recharge_accum_all"] {
        assert!(user_amf.get_field(k).and_then(Value::as_i64).is_some());
    }
    assert_ok_schema(net_const::CS_GET_USER, &[], "user.getUser_5", user_amf);

    let switch_ret = Value::dense_array(vec![Value::Int(1), Value::Int(5), Value::Int(17)]);
    assert_ok_schema(
        net_const::CS_OPENSWITCH_GETSWITCH,
        &[],
        "switchfunc.getSwitch_6",
        switch_ret,
    );

    let va_ret = VaConfig::default().to_amf3();
    assert_eq!(
        va_ret.get_field("guide_id").and_then(Value::as_i64),
        Some(240)
    );
    assert_ok_schema(
        net_const::CS_USER_GET_VA_CONFIG,
        &[],
        "user.getVaConfig_7",
        va_ret,
    );

    let form_ret = FormationSquad::with_major_hero(10_000_001).to_amf3();
    let form_len = match form_ret.get_field("formation") {
        Some(Value::Array { dense, .. }) => Some(dense.len()),
        _ => None,
    };
    assert_eq!(form_len, Some(6));
    assert_ok_schema(
        net_const::CS_FORMATION_GET,
        &[],
        "formation.get_8",
        form_ret,
    );

    let bag_ret = BagSnapshot::default().to_amf3();
    assert_eq!(
        (
            BAG_SUBBAG_KEYS.len(),
            BAG_GRID_START_DEFAULTS.len(),
            BAG_GRID_OPEN_TIMES_DEFAULTS.len()
        ),
        (41, 29, 12)
    );
    for &sub in BAG_SUBBAG_KEYS {
        assert!(
            bag_ret.get_field(sub).is_some(),
            "missing bag sub-table {sub}"
        );
    }
    assert_ok_schema(
        net_const::CS_GET_BAG_DATA,
        &[Value::empty_array()],
        "bag.bagInfo_10",
        bag_ret,
    );
    assert_ok_schema(
        net_const::CS_FORMATION_GET_POSITION_INFO,
        &[],
        "formation.getPositionInfo_11",
        HeroFormationSnapshot::with_protagonist(10_000_001, 1, 10).to_amf3(),
    );
    assert_ok_schema(
        net_const::CS_COPY_LIST,
        &[Value::Int(1)],
        "copy.getList_12",
        CopyListSnapshot::default().to_amf3(),
    );
    assert_ok_schema(
        net_const::CS_COPY_CHAPTERINFO,
        &[Value::Int(1001)],
        "copy.getCopy_13",
        CopyChapterSnapshot::default().to_amf3(),
    );
    assert_ok_schema(
        net_const::CS_SMALLGAME_GETINFO,
        &[],
        "smallgame.getInfo_14",
        EnterViewSnapshot::default().to_amf3(),
    );
}

#[test]
fn rfc1321_md5_and_babeltime_lcpacket_framing_roundtrip() {
    for (msg, expected) in [
        (&b""[..], "d41d8cd98f00b204e9800998ecf8427e"),
        (b"abc", "900150983cd24fb0d6963f7d28e17f72"),
        (b"message digest", "f96b697d7cb7938d525a2f31aaf161d0"),
    ] {
        assert_eq!(hex(&md5_digest(msg)), expected);
    }
    assert_eq!(compute_babeltime_md5(b""), md5_digest(b"BabelTime"));

    let sample = [0x10u8, 0x35, 0x7A];
    let mut manual = b"BabelTime".to_vec();
    manual.extend_from_slice(&[0x35 ^ 0x10, 0x7A ^ 0x35, 0x7A ^ 0x03]);
    assert_eq!(compute_babeltime_md5(&sample), md5_digest(&manual));

    let req = RpcRequest::with_seq_id("user.getUser", 2, vec![], "0");
    let req_amf = req.to_amf3_bytes().expect("encode request AMF3");
    let client_wire = encode_c2s_lcpacket(&req_amf, false).expect("encode 24B LCPacket");
    assert_eq!(client_wire.len(), 24 + req_amf.len());

    let mut c2s_rx = ClientRxDecoder::new(C2sFrameMode::LcPacket24);
    c2s_rx.feed(&client_wire);
    let c2s_frame = c2s_rx
        .next_frame()
        .expect("valid client frame")
        .expect("complete frame");
    assert_eq!(c2s_rx.buffered_len(), 0);
    let decoded_req =
        RpcRequest::from_amf3_bytes(&c2s_frame.amf3_payload).expect("valid RpcRequest");
    assert_eq!(decoded_req.method, req.method);
    assert_eq!(decoded_req.args, req.args);
    assert_eq!(decoded_req.token, req.token);
    assert_eq!(decoded_req.callback_name, req.callback_name);

    let mut corrupted = client_wire;
    *corrupted.last_mut().unwrap() ^= 0x01;
    let mut bad_rx = ClientRxDecoder::new(C2sFrameMode::LcPacket24);
    bad_rx.feed(&corrupted);
    assert!(matches!(
        bad_rx.next_frame(),
        Err(ProtocolError::Frame(FrameError::Md5Mismatch { .. }))
    ));

    let dummy = S2cEnvelope::push("dummy", Value::Null)
        .with_time(TS)
        .with_token("tok_sync");
    let tx = ServerTxEncoder::new();
    let srv_wire = tx
        .encode_single(&dummy.to_amf3_bytes().unwrap(), false)
        .expect("encode S2C single frame");
    let mut s2c_rx = ServerRxDecoder::new();
    s2c_rx.feed(&srv_wire);
    let srv_frame = s2c_rx
        .next_frame()
        .expect("valid server frame")
        .expect("complete S2C frame");
    assert_eq!(
        (
            s2c_rx.buffered_len(),
            srv_frame.flags.is_zipped(),
            srv_frame.flags.is_multi()
        ),
        (0, false, false)
    );
    let decoded_dummy =
        S2cEnvelope::from_amf3_bytes(&srv_frame.payload).expect("valid dummy envelope");
    assert_eq!(
        (
            decoded_dummy.callback_name.as_deref(),
            decoded_dummy.err.as_str()
        ),
        (Some("dummy"), "ok")
    );
}

#[test]
fn amf3_lua_array_vs_map_and_u29_boundaries_roundtrip() {
    for (val, expected) in [
        (Value::empty_array(), &[0x09, 0x01, 0x01][..]),
        (
            Value::Object(Amf3Object::anonymous_dynamic()),
            &[0x0A, 0x0B, 0x01, 0x01][..],
        ),
    ] {
        let raw = amf3::encode(&val).expect("encode AMF3");
        assert_eq!(raw, expected);
        let (decoded, used) = amf3::decode(&raw).expect("decode AMF3");
        assert_eq!((used, decoded), (raw.len(), val));
    }

    let boundary = Value::dense_array(vec![
        Value::from(AMF3_INT_MIN),
        Value::from(-1),
        Value::from(0),
        Value::from(AMF3_INT_MAX),
        Value::from(TS),
        Value::String("Chúa Công GServer".into()),
        Value::String("Chúa Công GServer".into()),
    ]);
    let (decoded, _) = amf3::decode(&amf3::encode(&boundary).expect("encode boundary"))
        .expect("decode boundary array");
    let Value::Array { dense: arr, .. } = decoded else {
        panic!("expected dense array");
    };
    for (i, exp) in [i64::from(AMF3_INT_MIN), -1, 0, i64::from(AMF3_INT_MAX), TS]
        .into_iter()
        .enumerate()
    {
        assert_eq!(arr[i].as_i64(), Some(exp));
    }
    assert_eq!(arr[5].as_str(), Some("Chúa Công GServer"));
    assert_eq!(arr[6].as_str(), Some("Chúa Công GServer"));
}

#[test]
fn full_new_account_bootstrap_reaches_main_town_100_percent_over_wire() {
    let mut session = BootstrapSession::new_account(TS);
    let (mut token, mut m_id) = ("0".to_owned(), 1_u64);
    let tx = ServerTxEncoder::new();

    let mut send_rpc = |session: &mut BootstrapSession,
                        method: &str,
                        args: Vec<Value>,
                        is_telemetry: bool|
     -> S2cEnvelope {
        let req = if is_telemetry {
            RpcRequest::new(method, args, token.clone(), method)
        } else {
            m_id += 1;
            RpcRequest::with_seq_id(method, m_id, args, token.clone())
        };
        let c2s_wire = encode_c2s_lcpacket(&req.to_amf3_bytes().unwrap(), false).unwrap();
        let mut c2s_rx = ClientRxDecoder::new(C2sFrameMode::LcPacket24);
        c2s_rx.feed(&c2s_wire);
        let c2s_frame = c2s_rx.next_frame().unwrap().unwrap();
        let wire_req = RpcRequest::from_amf3_bytes(&c2s_frame.amf3_payload).unwrap();

        let resp = session.handle_request(&wire_req);
        let s2c_wire = tx
            .encode_single(&resp.to_amf3_bytes().unwrap(), false)
            .unwrap();
        let mut s2c_rx = ServerRxDecoder::new();
        s2c_rx.feed(&s2c_wire);
        let s2c_frame = s2c_rx.next_frame().unwrap().unwrap();
        let wire_resp = S2cEnvelope::from_amf3_bytes(&s2c_frame.payload).unwrap();

        validate_response_for_method(method, &wire_req.args, &wire_resp, true)
            .unwrap_or_else(|v| panic!("schema violation on {method}: {v:?}"));
        token = wire_resp.token.clone().unwrap_or_default();
        wire_resp
    };

    let login_hash = Value::map([
        ("AMF", Value::Int(3)),
        ("pid", Value::String("636df6782106606d".into())),
        ("serverID", Value::String("game1".into())),
        ("canCreateUser", Value::Int(1)),
        ("canPay", Value::Int(1)),
        ("record", Value::empty_array()),
    ]);
    let r_login = send_rpc(
        &mut session,
        net_const::CS_USER_LOGIN,
        vec![
            login_hash,
            Value::String("uuid-vn-001".into()),
            Value::String("1.9.80".into()),
        ],
        false,
    );
    assert_eq!(r_login.callback_name.as_deref(), Some("user.login_2"));

    let r_before_1 = send_rpc(
        &mut session,
        net_const::CS_GET_USER_BEFRO_LOGIN,
        vec![],
        false,
    );
    assert!(r_before_1.ret.get_field("uid").is_none());

    let r_names = send_rpc(
        &mut session,
        net_const::CS_USER_GET_RANDOM_NAME,
        vec![Value::Int(20), Value::Int(1)],
        false,
    );
    let Value::Array {
        dense: name_items, ..
    } = &r_names.ret
    else {
        panic!("expected dense array of random names");
    };
    let chosen_name = name_items
        .last()
        .and_then(|e| e.get_field("name"))
        .and_then(Value::as_str)
        .unwrap()
        .to_owned();

    assert_eq!(
        send_rpc(&mut session, "user.stat", vec![Value::Int(1)], true)
            .callback_name
            .as_deref(),
        Some("user.stat")
    );
    send_rpc(
        &mut session,
        net_const::CS_USER_CREATEUSER,
        vec![Value::Int(2), Value::String(chosen_name.clone())],
        false,
    );

    let r_before_2 = send_rpc(
        &mut session,
        net_const::CS_GET_USER_BEFRO_LOGIN,
        vec![],
        false,
    );
    let uid = r_before_2
        .ret
        .get_field("uid")
        .and_then(Value::as_i64)
        .expect("created uid present");
    assert_eq!(
        r_before_2.ret.get_field("uname").and_then(Value::as_str),
        Some(chosen_name.as_str())
    );
    assert_eq!(
        send_rpc(
            &mut session,
            net_const::CS_USER_USERLOGIN,
            vec![Value::from(uid)],
            false,
        )
        .ret
        .as_str(),
        Some("ok")
    );

    for (m, args) in [
        (net_const::CS_GET_USER, vec![]),
        (net_const::CS_OPENSWITCH_GETSWITCH, vec![]),
        (net_const::CS_USER_GET_VA_CONFIG, vec![]),
        (net_const::CS_FORMATION_GET, vec![]),
        (net_const::CS_ALL_ACTIVITY_GETACTIVITYINFO, vec![]),
        (net_const::CS_GET_BAG_DATA, vec![Value::empty_array()]),
        (net_const::CS_FORMATION_GET_POSITION_INFO, vec![]),
        ("halidom.getInfo", vec![]),
        (net_const::CS_COPY_LIST, vec![Value::Int(1)]),
        (net_const::CS_COPY_CHAPTERINFO, vec![Value::Int(1001)]),
    ] {
        send_rpc(&mut session, m, args, false);
    }

    assert!(!session.main_town_ready_100_percent);
    for (m, args) in [
        (net_const::CS_SMALLGAME_GETINFO, vec![]),
        (
            net_const::CS_REWARD_GETREWARDLIST,
            vec![Value::Int(0), Value::Int(100)],
        ),
        (net_const::CS_CHAT_WORLD_GET, vec![]),
        (net_const::CS_CHAT_GUILD_GET, vec![]),
        (
            net_const::CS_ACTIVITY_OPEN_CARNIVAL_GET_OPEN_ACHIEVE,
            vec![],
        ),
        ("barrage.get", vec![]),
        ("barrage.enterRoom", vec![Value::Int(1)]),
    ] {
        send_rpc(&mut session, m, args, false);
    }
    assert!(session.main_town_ready_100_percent);

    for (m, args) in [
        ("barrage.getBarrageRecord", vec![Value::Int(1)]),
        (net_const::CS_LORDWAR_GET_TOP, vec![]),
        (net_const::CS_CROSSCLANBATTLE_GET_TOP, vec![]),
        (net_const::CS_CROSSCLANBATTLE_ROUNDINFO, vec![]),
        (net_const::CS_MILLIONQUIZ_GETINFO, vec![]),
    ] {
        send_rpc(&mut session, m, args, false);
    }
    let phases: HashSet<BootstrapPhase> = BOOTSTRAP_SEQUENCE.iter().map(|s| s.phase).collect();
    assert_eq!(phases.len(), 5);
}

#[test]
fn validator_catches_every_critical_lua_nil_and_type_trap() {
    let mut session = BootstrapSession::existing_role(UserProfile::default(), TS);
    let mut call = |m: &str, args: Vec<Value>, seq: u64| {
        session.handle_request(&RpcRequest::with_seq_id(m, seq, args, "tok"))
    };

    let bad_before = S2cEnvelope::ok_response(
        "user.getUserBeforLogin_3",
        Value::dense_array(vec![UserProfile::default().to_before_login_amf3()]),
    )
    .with_time(TS)
    .with_token("tok");
    assert!(validate_response_for_method(
        net_const::CS_GET_USER_BEFRO_LOGIN,
        &[],
        &bad_before,
        true
    )
    .is_err());

    let mut bad_user = call(net_const::CS_GET_USER, vec![], 4);
    if let Value::Object(ref mut m) = bad_user.ret {
        m.insert("server_open_time", Value::String("2026-01-01".into()));
    }
    let errs =
        validate_response_for_method(net_const::CS_GET_USER, &[], &bad_user, true).unwrap_err();
    assert!(errs.iter().any(|e| e.field_path == "ret.server_open_time"));

    let good_bag = call(net_const::CS_GET_BAG_DATA, vec![Value::empty_array()], 5);
    assert!(
        validate_response_for_method(net_const::CS_GET_BAG_DATA, &[], &good_bag, true).is_err()
    );
    let mut bad_bag = good_bag;
    if let Value::Object(ref mut m) = bad_bag.ret {
        remove_obj_field(m, "daily_use");
    }
    assert!(validate_response_for_method(
        net_const::CS_GET_BAG_DATA,
        &[Value::empty_array()],
        &bad_bag,
        true
    )
    .is_err());

    let mut bad_pos = call(net_const::CS_FORMATION_GET_POSITION_INFO, vec![], 6);
    if let Value::Object(ref mut m) = bad_pos.ret {
        remove_obj_field(m, "bingfu");
        if let Some(Value::Object(ref mut heros)) = get_obj_field_mut(m, "allHeros") {
            if let Some(Value::Object(ref mut h)) = get_obj_field_mut(heros, "10000001") {
                remove_obj_field(h, "va_fail_reward");
            }
        }
    }
    let pos_errs = validate_response_for_method(
        net_const::CS_FORMATION_GET_POSITION_INFO,
        &[],
        &bad_pos,
        true,
    )
    .unwrap_err();
    assert!(pos_errs
        .iter()
        .any(|e| e.field_path.ends_with("va_fail_reward")));
    assert!(pos_errs.iter().any(|e| e.field_path == "ret.bingfu"));

    let mut bad_chap = call(net_const::CS_COPY_CHAPTERINFO, vec![Value::Int(1001)], 7);
    if let Value::Object(ref mut m) = bad_chap.ret {
        if let Some(Value::Object(ref mut vc)) = get_obj_field_mut(m, "va_copy") {
            if let Some(Value::Object(ref mut st)) = get_obj_field_mut(vc, "100101") {
                st.insert("normal_star", Value::Int(0));
            }
        }
    }
    assert!(validate_response_for_method(
        net_const::CS_COPY_CHAPTERINFO,
        &[Value::Int(1001)],
        &bad_chap,
        true
    )
    .is_err());

    let mut bad_va = call(net_const::CS_USER_GET_VA_CONFIG, vec![], 8);
    if let Value::Object(ref mut m) = bad_va.ret {
        m.insert("guide_id", Value::Int(10));
    }
    assert!(
        validate_response_for_method(net_const::CS_USER_GET_VA_CONFIG, &[], &bad_va, true).is_err()
    );
    if let Value::Object(ref mut m) = bad_va.ret {
        m.insert("guide_id", Value::Int(360));
    }
    assert!(
        validate_response_for_method(net_const::CS_USER_GET_VA_CONFIG, &[], &bad_va, true).is_ok()
    );
}
