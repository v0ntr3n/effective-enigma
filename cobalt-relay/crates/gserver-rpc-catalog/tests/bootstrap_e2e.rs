use std::collections::HashSet;
use gserver_rpc_catalog::{
    amf3::{decode_amf3, encode_amf3, Amf3Value, AMF3_INT_MAX, AMF3_INT_MIN},
    bootstrap::{
        BagSnapshot, BootstrapPhase, BootstrapSession, CopyChapterSnapshot, CopyListSnapshot,
        EnterViewSnapshot, FormationSquad, HeroFormationSnapshot, UserProfile, VaConfig,
        BAG_GRID_OPEN_TIMES_DEFAULTS, BAG_GRID_START_DEFAULTS, BAG_SUBBAG_KEYS, BOOTSTRAP_SEQUENCE,
    },
    envelope::{RpcRequestEnvelope, RpcResponseEnvelope},
    net_const::{self, RpcDirection, ALL_NET_CONSTS, INLINE_RPC_LITERALS, NET_CONST_COUNT},
    packet::{babeltime_body_checksum, md5, ClientFrame, PacketError, ServerFrame},
    validator::validate_response_for_method,
};

const TS: i64 = 1_795_496_852;

fn hex(bytes: &[u8]) -> String {
    bytes.iter().map(|b| format!("{b:02x}")).collect()
}

fn assert_ok_schema(method: &str, args: &[Amf3Value], cb: &str, ret: Amf3Value) {
    validate_response_for_method(method, args, &RpcResponseEnvelope::ok(cb, ret, TS, "tok"), true)
        .unwrap_or_else(|e| panic!("{method} valid check failed: {e:?}"));
}

#[test]
fn net_const_catalog_contains_all_2107_entries_and_tm_mirror() {
    assert_eq!(ALL_NET_CONSTS.len(), 2107);
    assert_eq!(NET_CONST_COUNT, 2107);
    assert_eq!(net_const::tm::ALL_TM_NET_CONSTS.len(), 2021);

    let (mut unique_names, mut empty_methods) = (HashSet::new(), Vec::new());
    for entry in ALL_NET_CONSTS.iter() {
        assert!(unique_names.insert(entry.const_name), "duplicate constant name {}", entry.const_name);
        if entry.method.is_empty() {
            empty_methods.push((entry.const_name, entry.line));
        }
    }
    assert_eq!(empty_methods, vec![("CS_CHESS_TAKEOFF_EQUIP", 5130)]);

    let bag_entry = net_const::by_const_name("CS_GET_BAG_DATA").expect("CS_GET_BAG_DATA present");
    assert_eq!((bag_entry.method, bag_entry.line, bag_entry.direction), ("bag.bagInfo", 86, RpcDirection::ClientToServer));

    for (actual, expected) in [
        (net_const::CS_USER_LOGIN, "user.login"),
        (net_const::CS_GET_USER_BEFRO_LOGIN, "user.getUserBeforLogin"),
        (net_const::CS_OPENSWITCH_GETSWITCH, "switchfunc.getSwitch"),
        (net_const::CS_USER_GET_VA_CONFIG, "user.getVaConfig"),
        (net_const::CS_FORMATION_GET, "formation.get"),
        (net_const::CS_FORMATION_GET_POSITION_INFO, "formation.getPositionInfo"),
    ] {
        assert_eq!(actual, expected);
    }
    for unknown in ["user.getUsers", "user.getUserConfig", "formation.getSquad"] {
        assert!(net_const::first_by_method(unknown).is_none());
    }

    assert_eq!(INLINE_RPC_LITERALS.len(), 16);
    for spec in BOOTSTRAP_SEQUENCE {
        assert!(net_const::is_known_rpc(spec.method), "bootstrap method {} missing", spec.method);
        if spec.net_const_name != "<inline>" {
            assert_eq!(net_const::by_const_name(spec.net_const_name).unwrap().method, spec.method);
        }
    }
}

#[test]
fn login_init_data_proxy_and_copy_proxy_fields_match_lua_parsedata_contracts() {
    let user_amf = UserProfile::default().to_get_user_amf3();
    let user_map = user_amf.as_map().expect("user map");
    assert_eq!(user_map.get("server_open_time").and_then(Amf3Value::as_str), Some("20260101000000"));
    assert_eq!(user_map.get("server_open_time").and_then(Amf3Value::as_str).map(str::len), Some(14));
    assert_eq!(user_map.get("destiny").and_then(Amf3Value::as_i64), Some(-1));
    for k in ["execution_time", "energy_time", "gold_recharge_accum_all"] {
        assert!(user_map.get(k).and_then(Amf3Value::as_i64).is_some());
    }
    assert_ok_schema(net_const::CS_GET_USER, &[], "user.getUser_5", user_amf);

    let switch_ret = Amf3Value::Array(vec![Amf3Value::Int(1), Amf3Value::Int(5), Amf3Value::Int(17)]);
    assert_ok_schema(net_const::CS_OPENSWITCH_GETSWITCH, &[], "switchfunc.getSwitch_6", switch_ret);

    let va_ret = VaConfig::default().to_amf3();
    assert_eq!(va_ret.get_field("guide_id").and_then(Amf3Value::as_i64), Some(240));
    assert_ok_schema(net_const::CS_USER_GET_VA_CONFIG, &[], "user.getVaConfig_7", va_ret);

    let form_ret = FormationSquad::with_major_hero(10_000_001).to_amf3();
    assert_eq!(form_ret.get_field("formation").and_then(Amf3Value::as_array).map(<[Amf3Value]>::len), Some(6));
    assert_ok_schema(net_const::CS_FORMATION_GET, &[], "formation.get_8", form_ret);

    let bag_ret = BagSnapshot::default().to_amf3();
    let bag_map = bag_ret.as_map().expect("bag map");
    assert_eq!((BAG_SUBBAG_KEYS.len(), BAG_GRID_START_DEFAULTS.len(), BAG_GRID_OPEN_TIMES_DEFAULTS.len()), (41, 29, 12));
    for &sub in BAG_SUBBAG_KEYS {
        assert!(bag_map.contains_key(sub), "missing bag sub-table {sub}");
    }
    assert_ok_schema(net_const::CS_GET_BAG_DATA, &[Amf3Value::empty_map()], "bag.bagInfo_10", bag_ret);
    assert_ok_schema(net_const::CS_FORMATION_GET_POSITION_INFO, &[], "formation.getPositionInfo_11", HeroFormationSnapshot::with_protagonist(10_000_001, 1, 10).to_amf3());
    assert_ok_schema(net_const::CS_COPY_LIST, &[Amf3Value::Int(1)], "copy.getList_12", CopyListSnapshot::default().to_amf3());
    assert_ok_schema(net_const::CS_COPY_CHAPTERINFO, &[Amf3Value::Int(1001)], "copy.getCopy_13", CopyChapterSnapshot::default().to_amf3());
    assert_ok_schema(net_const::CS_SMALLGAME_GETINFO, &[], "smallgame.getInfo_14", EnterViewSnapshot::default().to_amf3());
}

#[test]
fn rfc1321_md5_and_babeltime_lcpacket_framing_roundtrip() {
    for (msg, expected) in [
        (&b""[..], "d41d8cd98f00b204e9800998ecf8427e"),
        (b"abc", "900150983cd24fb0d6963f7d28e17f72"),
        (b"message digest", "f96b697d7cb7938d525a2f31aaf161d0"),
    ] {
        assert_eq!(hex(&md5(msg)), expected);
    }
    assert_eq!(babeltime_body_checksum(b""), md5(b"BabelTime"));

    let sample = [0x10u8, 0x35, 0x7A];
    let mut manual = b"BabelTime".to_vec();
    manual.extend_from_slice(&[0x35 ^ 0x10, 0x7A ^ 0x35, 0x7A ^ 0x03]);
    assert_eq!(babeltime_body_checksum(&sample), md5(&manual));

    let req = RpcRequestEnvelope::new_sequenced("user.getUser", vec![], "0", 2);
    let client_wire = req.to_client_frame().encode();
    assert_eq!(client_wire.len(), 24 + req.to_client_frame().body.len());
    let (decoded_req, used) = RpcRequestEnvelope::from_client_frame_bytes(&client_wire).expect("valid client frame");
    assert_eq!((used, decoded_req), (client_wire.len(), req));

    let mut corrupted = client_wire;
    *corrupted.last_mut().unwrap() ^= 0x01;
    assert!(matches!(ClientFrame::decode(&corrupted), Err(PacketError::ChecksumMismatch { .. })));

    let dummy = RpcResponseEnvelope::dummy_push(TS, "tok_sync");
    let srv_wire = dummy.to_server_frame().encode();
    let (srv_frame, srv_used) = ServerFrame::decode(&srv_wire).expect("valid server frame");
    assert_eq!((srv_used, srv_frame.zipped, srv_frame.multi), (srv_wire.len(), false, false));
    let (decoded_dummy, _) = RpcResponseEnvelope::from_server_frame_bytes(&srv_wire).expect("valid dummy envelope");
    assert_eq!((decoded_dummy.callback_name.as_str(), decoded_dummy.err.as_str()), ("dummy", "ok"));
}

#[test]
fn amf3_lua_array_vs_map_and_u29_boundaries_roundtrip() {
    for (val, expected) in [(Amf3Value::empty_array(), &[0x09, 0x01, 0x01][..]), (Amf3Value::empty_map(), &[0x0A, 0x0B, 0x01, 0x01][..])] {
        let raw = encode_amf3(&val);
        assert_eq!(raw, expected);
        assert_eq!(decode_amf3(&raw).unwrap(), val);
    }

    let boundary = Amf3Value::Array(vec![
        Amf3Value::Int(AMF3_INT_MIN), Amf3Value::Int(-1), Amf3Value::Int(0), Amf3Value::Int(AMF3_INT_MAX),
        Amf3Value::Int(TS), Amf3Value::String("Chúa Công GServer".into()), Amf3Value::String("Chúa Công GServer".into()),
    ]);
    let decoded = decode_amf3(&encode_amf3(&boundary)).expect("decode boundary array");
    let arr = decoded.as_array().expect("array");
    for (i, exp) in [AMF3_INT_MIN, -1, 0, AMF3_INT_MAX, TS].into_iter().enumerate() {
        assert_eq!(arr[i].as_i64(), Some(exp));
    }
    assert_eq!(arr[5].as_str(), Some("Chúa Công GServer"));
    assert_eq!(arr[6].as_str(), Some("Chúa Công GServer"));
}

#[test]
fn full_new_account_bootstrap_reaches_main_town_100_percent_over_wire() {
    let mut session = BootstrapSession::new_account(TS);
    let (mut token, mut m_id) = ("0".to_owned(), 1_u64);

    let mut send_rpc = |session: &mut BootstrapSession, method: &str, args: Vec<Amf3Value>, is_telemetry: bool| -> RpcResponseEnvelope {
        let req = if is_telemetry {
            RpcRequestEnvelope::new_telemetry(method, args, token.clone())
        } else {
            m_id += 1;
            RpcRequestEnvelope::new_sequenced(method, args, token.clone(), m_id)
        };
        let (wire_req, _) = RpcRequestEnvelope::from_client_frame_bytes(&req.to_client_frame().encode()).unwrap();
        let resp = session.handle_request(&wire_req);
        let (wire_resp, _) = RpcResponseEnvelope::from_server_frame_bytes(&resp.to_server_frame().encode()).unwrap();
        validate_response_for_method(method, &wire_req.args, &wire_resp, true)
            .unwrap_or_else(|v| panic!("schema violation on {method}: {v:?}"));
        token = wire_resp.token.clone();
        wire_resp
    };

    let login_hash = Amf3Value::map_from([
        ("AMF", Amf3Value::Int(3)), ("pid", Amf3Value::string("636df6782106606d")),
        ("serverID", Amf3Value::string("game1")), ("canCreateUser", Amf3Value::Int(1)),
        ("canPay", Amf3Value::Int(1)), ("record", Amf3Value::empty_map()),
    ]);
    let r_login = send_rpc(&mut session, net_const::CS_USER_LOGIN, vec![login_hash, Amf3Value::string("uuid-vn-001"), Amf3Value::string("1.9.80")], false);
    assert_eq!(r_login.callback_name, "user.login_2");

    let r_before_1 = send_rpc(&mut session, net_const::CS_GET_USER_BEFRO_LOGIN, vec![], false);
    assert!(r_before_1.ret.get_field("uid").is_none());

    let r_names = send_rpc(&mut session, net_const::CS_USER_GET_RANDOM_NAME, vec![Amf3Value::Int(20), Amf3Value::Int(1)], false);
    let chosen_name = r_names.ret.as_array().and_then(|a| a.last()).and_then(|e| e.get_field("name")).and_then(Amf3Value::as_str).unwrap().to_owned();

    assert_eq!(send_rpc(&mut session, "user.stat", vec![Amf3Value::Int(1)], true).callback_name, "user.stat");
    send_rpc(&mut session, net_const::CS_USER_CREATEUSER, vec![Amf3Value::Int(2), Amf3Value::String(chosen_name.clone())], false);

    let r_before_2 = send_rpc(&mut session, net_const::CS_GET_USER_BEFRO_LOGIN, vec![], false);
    let uid = r_before_2.ret.get_field("uid").and_then(Amf3Value::as_i64).expect("created uid present");
    assert_eq!(r_before_2.ret.get_field("uname").and_then(Amf3Value::as_str), Some(chosen_name.as_str()));
    assert_eq!(send_rpc(&mut session, net_const::CS_USER_USERLOGIN, vec![Amf3Value::Int(uid)], false).ret.as_str(), Some("ok"));

    for (m, args) in [
        (net_const::CS_GET_USER, vec![]),
        (net_const::CS_OPENSWITCH_GETSWITCH, vec![]),
        (net_const::CS_USER_GET_VA_CONFIG, vec![]),
        (net_const::CS_FORMATION_GET, vec![]),
        (net_const::CS_ALL_ACTIVITY_GETACTIVITYINFO, vec![]),
        (net_const::CS_GET_BAG_DATA, vec![Amf3Value::empty_map()]),
        (net_const::CS_FORMATION_GET_POSITION_INFO, vec![]),
        ("halidom.getInfo", vec![]),
        (net_const::CS_COPY_LIST, vec![Amf3Value::Int(1)]),
        (net_const::CS_COPY_CHAPTERINFO, vec![Amf3Value::Int(1001)]),
    ] {
        send_rpc(&mut session, m, args, false);
    }

    assert!(!session.main_town_ready_100_percent);
    for (m, args) in [
        (net_const::CS_SMALLGAME_GETINFO, vec![]),
        (net_const::CS_REWARD_GETREWARDLIST, vec![Amf3Value::Int(0), Amf3Value::Int(100)]),
        (net_const::CS_CHAT_WORLD_GET, vec![]),
        (net_const::CS_CHAT_GUILD_GET, vec![]),
        (net_const::CS_ACTIVITY_OPEN_CARNIVAL_GET_OPEN_ACHIEVE, vec![]),
        ("barrage.get", vec![]),
        ("barrage.enterRoom", vec![Amf3Value::Int(1)]),
    ] {
        send_rpc(&mut session, m, args, false);
    }
    assert!(session.main_town_ready_100_percent);

    for (m, args) in [
        ("barrage.getBarrageRecord", vec![Amf3Value::Int(1)]),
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
    let mut call = |m: &str, args: Vec<Amf3Value>, seq: u64| {
        session.handle_request(&RpcRequestEnvelope::new_sequenced(m, args, "tok", seq))
    };

    let bad_before = RpcResponseEnvelope::ok(
        "user.getUserBeforLogin_3",
        Amf3Value::Array(vec![UserProfile::default().to_before_login_amf3()]),
        TS, "tok",
    );
    assert!(validate_response_for_method(net_const::CS_GET_USER_BEFRO_LOGIN, &[], &bad_before, true).is_err());

    let mut bad_user = call(net_const::CS_GET_USER, vec![], 4);
    if let Amf3Value::Map(ref mut m) = bad_user.ret {
        m.insert("server_open_time".into(), Amf3Value::String("2026-01-01".into()));
    }
    let errs = validate_response_for_method(net_const::CS_GET_USER, &[], &bad_user, true).unwrap_err();
    assert!(errs.iter().any(|e| e.field_path == "ret.server_open_time"));

    let good_bag = call(net_const::CS_GET_BAG_DATA, vec![Amf3Value::empty_map()], 5);
    assert!(validate_response_for_method(net_const::CS_GET_BAG_DATA, &[], &good_bag, true).is_err());
    let mut bad_bag = good_bag;
    if let Amf3Value::Map(ref mut m) = bad_bag.ret { m.remove("daily_use"); }
    assert!(validate_response_for_method(net_const::CS_GET_BAG_DATA, &[Amf3Value::empty_map()], &bad_bag, true).is_err());

    let mut bad_pos = call(net_const::CS_FORMATION_GET_POSITION_INFO, vec![], 6);
    if let Amf3Value::Map(ref mut m) = bad_pos.ret {
        m.remove("bingfu");
        if let Some(Amf3Value::Map(ref mut heros)) = m.get_mut("allHeros") {
            if let Some(Amf3Value::Map(ref mut h)) = heros.get_mut("10000001") { h.remove("va_fail_reward"); }
        }
    }
    let pos_errs = validate_response_for_method(net_const::CS_FORMATION_GET_POSITION_INFO, &[], &bad_pos, true).unwrap_err();
    assert!(pos_errs.iter().any(|e| e.field_path.ends_with("va_fail_reward")));
    assert!(pos_errs.iter().any(|e| e.field_path == "ret.bingfu"));

    let mut bad_chap = call(net_const::CS_COPY_CHAPTERINFO, vec![Amf3Value::Int(1001)], 7);
    if let Amf3Value::Map(ref mut m) = bad_chap.ret {
        if let Some(Amf3Value::Map(ref mut vc)) = m.get_mut("va_copy") {
            if let Some(Amf3Value::Map(ref mut st)) = vc.get_mut("100101") {
                st.insert("normal_star".into(), Amf3Value::Int(0));
            }
        }
    }
    assert!(validate_response_for_method(net_const::CS_COPY_CHAPTERINFO, &[Amf3Value::Int(1001)], &bad_chap, true).is_err());

    let mut bad_va = call(net_const::CS_USER_GET_VA_CONFIG, vec![], 8);
    if let Amf3Value::Map(ref mut m) = bad_va.ret { m.insert("guide_id".into(), Amf3Value::Int(10)); }
    assert!(validate_response_for_method(net_const::CS_USER_GET_VA_CONFIG, &[], &bad_va, true).is_err());
    if let Amf3Value::Map(ref mut m) = bad_va.ret { m.insert("guide_id".into(), Amf3Value::Int(360)); }
    assert!(validate_response_for_method(net_const::CS_USER_GET_VA_CONFIG, &[], &bad_va, true).is_ok());
}
