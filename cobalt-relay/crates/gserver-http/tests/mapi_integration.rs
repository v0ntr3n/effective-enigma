#![allow(clippy::field_reassign_with_default)]
#![forbid(unsafe_code)]

use std::collections::BTreeMap;
use std::io::{BufRead, BufReader, Read, Write};
use std::net::{SocketAddr, TcpStream};
use std::sync::Arc;
use std::thread;
use std::time::Duration;

use gserver_http::url::{
    form_decode, normalize_path, parse_cookie_header, parse_query_params, percent_decode,
    percent_encode, split_request_target,
};
use gserver_http::{
    compute_account_auth_sig, compute_guest_auth_sig, compute_mapi_signature, hmac_md5_hex,
    md5_hex, parse_json, sign_mapi_url, sort_url_params, start_mapi_server,
    verify_mapi_query_signature, GameServerEntry, HttpServerHandle, JsonNumber, JsonObject,
    JsonValue, MapiService, RoleSummary, ScriptPatchEntry, ServerConfig, ServerStatus,
    VersionPolicy, COOKIE_GAME_SESSION, COOKIE_PHPSESSID, DEFAULT_AUTH_SECRET,
    DEFAULT_FALLBACK_SIGN_KEY, DEFAULT_GTSDK_GAME_ID, VNSG2_MAPI_APP_KEY,
};

#[derive(Debug)]
struct RawHttpResp {
    status: u16,
    headers: Vec<(String, String)>,
    cookies: BTreeMap<String, String>,
    body: String,
}

impl RawHttpResp {
    fn json(&self) -> JsonValue {
        parse_json(&self.body)
            .unwrap_or_else(|e| panic!("JSON parse failed ({e}): {:?}", self.body))
    }
}

fn spawn_srv(cfg: ServerConfig) -> (Arc<MapiService>, HttpServerHandle, SocketAddr) {
    let (svc, handle) = start_mapi_server("127.0.0.1:0", cfg).expect("bind server");
    let addr = handle.local_addr();
    (svc, handle, addr)
}

fn connect_loopback(addr: SocketAddr) -> TcpStream {
    let s = TcpStream::connect(addr).expect("connect loopback");
    s.set_read_timeout(Some(Duration::from_secs(5)))
        .expect("set timeout");
    s
}

fn send_raw_http_on_stream(
    stream: &mut TcpStream,
    method: &str,
    target: &str,
    extra_headers: &[(&str, &str)],
    body: &[u8],
) -> RawHttpResp {
    let mut req = format!("{method} {target} HTTP/1.1\r\nHost: 127.0.0.1\r\n");
    if !body.is_empty() {
        req.push_str(&format!("Content-Length: {}\r\n", body.len()));
    }
    for &(k, v) in extra_headers {
        req.push_str(&format!("{k}: {v}\r\n"));
    }
    req.push_str("\r\n");
    stream.write_all(req.as_bytes()).unwrap();
    if !body.is_empty() {
        stream.write_all(body).unwrap();
    }
    stream.flush().unwrap();
    read_http_response(stream, method.eq_ignore_ascii_case("HEAD"))
}

fn read_http_response(stream: &mut TcpStream, head_only: bool) -> RawHttpResp {
    let mut reader = BufReader::new(stream);
    let mut status_line = String::new();
    reader.read_line(&mut status_line).unwrap();
    let status: u16 = status_line
        .split_whitespace()
        .nth(1)
        .unwrap()
        .parse()
        .unwrap();
    let (mut headers, mut cookies, mut content_length) = (Vec::new(), BTreeMap::new(), 0usize);
    loop {
        let mut line = String::new();
        reader.read_line(&mut line).unwrap();
        let trimmed = line.trim_end_matches(&['\r', '\n'][..]);
        if trimmed.is_empty() {
            break;
        }
        let (k, v) = trimmed.split_once(':').unwrap();
        let (name, val) = (k.trim().to_string(), v.trim().to_string());
        if name.eq_ignore_ascii_case("content-length") {
            content_length = val.parse().unwrap();
        } else if name.eq_ignore_ascii_case("set-cookie") {
            if let Some((ck, cv)) = val.split(';').next().and_then(|s| s.split_once('=')) {
                cookies.insert(ck.trim().to_string(), cv.trim().to_string());
            }
        }
        headers.push((name, val));
    }
    let mut body_bytes = vec![0u8; if head_only { 0 } else { content_length }];
    if !body_bytes.is_empty() {
        reader.read_exact(&mut body_bytes).unwrap();
    }
    RawHttpResp {
        status,
        headers,
        cookies,
        body: String::from_utf8_lossy(&body_bytes).into_owned(),
    }
}

fn http_method(addr: SocketAddr, method: &str, target: &str) -> RawHttpResp {
    let mut s = connect_loopback(addr);
    send_raw_http_on_stream(&mut s, method, target, &[("Connection", "close")], b"")
}

fn http_get(addr: SocketAddr, target: &str, cookie: Option<&str>) -> RawHttpResp {
    let mut s = connect_loopback(addr);
    let mut hdrs = vec![("Connection", "close")];
    if let Some(c) = cookie {
        hdrs.push(("Cookie", c));
    }
    send_raw_http_on_stream(&mut s, "GET", target, &hdrs, b"")
}

fn http_post(
    addr: SocketAddr,
    target: &str,
    ct: &str,
    body: &[u8],
    cookie: Option<&str>,
) -> RawHttpResp {
    let mut s = connect_loopback(addr);
    let mut hdrs = vec![("Connection", "close"), ("Content-Type", ct)];
    if let Some(c) = cookie {
        hdrs.push(("Cookie", c));
    }
    send_raw_http_on_stream(&mut s, "POST", target, &hdrs, body)
}

#[test]
fn test_01_rfc1321_md5_official_vectors() {
    for (msg, exp) in [
        ("", "d41d8cd98f00b204e9800998ecf8427e"),
        ("a", "0cc175b9c0f1b6a831c399e269772661"),
        ("abc", "900150983cd24fb0d6963f7d28e17f72"),
        ("message digest", "f96b697d7cb7938d525a2f31aaf161d0"),
        (
            "abcdefghijklmnopqrstuvwxyz",
            "c3fcd3d76192e4007dfb496cca67e13b",
        ),
        (
            "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789",
            "d174ab98d277d9f5a5611c2c9f419d9f",
        ),
        (
            "12345678901234567890123456789012345678901234567890123456789012345678901234567890",
            "57edf4a22be3c955ac49da2e2107b67a",
        ),
    ] {
        assert_eq!(md5_hex(msg), exp);
    }
}

#[test]
fn test_02_md5_multi_chunk_streaming_boundary() {
    let payload: Vec<u8> = (0..512).map(|i| (i * 37 % 251) as u8).collect();
    let mut streaming = gserver_http::md5::Md5::new();
    for chunk in payload.chunks(7) {
        streaming.update(chunk);
    }
    assert_eq!(streaming.finalize_hex(), md5_hex(&payload));
}

#[test]
fn test_03_rfc2104_hmac_md5_vectors() {
    assert_eq!(
        hmac_md5_hex(&[0x0bu8; 16], b"Hi There"),
        "9294727a3638bb1c13f48ef8158bfc9d"
    );
    assert_eq!(
        hmac_md5_hex(b"Jefe", b"what do ya want for nothing?"),
        "750c783e6ab0b503eaa86e310a5db738"
    );
    assert_eq!(
        hmac_md5_hex(&[0xaau8; 16], &[0xddu8; 50]),
        "56be34521d144c88dbb8c733f0e8b3f6"
    );
    assert_eq!(
        hmac_md5_hex(
            &[0xaau8; 80],
            b"Test Using Larger Than Block-Size Key - Hash Key First"
        ),
        "6b1ab7fe4bd7bf8f0b62e6ce61b9d0cd"
    );
}

#[test]
fn test_04_live_capture_all_six_mapi_signatures_exact_match() {
    let keys = vec![
        VNSG2_MAPI_APP_KEY.to_string(),
        DEFAULT_FALLBACK_SIGN_KEY.to_string(),
    ];
    for (url, expected_sign) in [
        ("http://127.0.0.1:8080/phone/applereview/?uuid=21a23244ed44810da2d40c6d4455e686&pl=android&os=android&gn=vnsg2&version=1.0.34&time=1795500444&sign=ae1afadf7779b11b79ca86e9d7fc72c7", "ae1afadf7779b11b79ca86e9d7fc72c7"),
        ("http://127.0.0.1:8080/phone/serverlist/?uuid=21a23244ed44810da2d40c6d4455e686&pl=android&os=android&gn=vnsg2&packageVersion=1.0.34&scriptVersion=1.0.1194&time=1795500444&sign=364dfa193b076f7ab50b8c4ce17bec20", "364dfa193b076f7ab50b8c4ce17bec20"),
        ("http://127.0.0.1:8080/phone/supernotice/?uuid=21a23244ed44810da2d40c6d4455e686&pl=android&os=android&gn=vnsg2&action=get&browser_width=221.5&reserve01=1&reserve02=1&returntype=tpl&serverKey=2901000&time=1795500446&sign=c9ee3c6c503be557a3b1c67757f447b1", "c9ee3c6c503be557a3b1c67757f447b1"),
        ("http://127.0.0.1:8080/phone/login?userid=1243831974477471744&sessionid=SID_56921a50f34cf49824123bfd56a62d70bb1e51795440318446&pl=android&os=android&gn=vnsg2&bind=21a23244ed44810da2d40c6d4455e686&uuid=21a23244ed44810da2d40c6d4455e686&country=VN&time=1795500447&sign=ff287c962a529dc40aa76175968273fd", "ff287c962a529dc40aa76175968273fd"),
        ("http://127.0.0.1:8080/phone/loginrole/?uuid=21a23244ed44810da2d40c6d4455e686&pl=android&os=android&gn=vnsg2&pid=636df6782106606d&time=1795500448&sign=b2b3ac6177ec9380f0713f304bb49429", "b2b3ac6177ec9380f0713f304bb49429"),
        ("http://127.0.0.1:8080/phone/gethash/?pid=636df6782106606d&uuid=21a23244ed44810da2d40c6d4455e686&pl=android&os=android&gn=vnsg2&group_id=2900161&time=1795500451&sign=57d777266bf1346b90118e5127550da4", "57d777266bf1346b90118e5127550da4"),
    ] {
        assert_eq!(compute_mapi_signature(url, VNSG2_MAPI_APP_KEY), expected_sign);
        assert!(verify_mapi_query_signature(&split_request_target(url).1, &keys));
    }
}

#[test]
fn test_05_sign_mapi_url_and_sort_url_params() {
    let raw = "http://127.0.0.1:8080/phone/loginrole/?uuid=21a23244ed44810da2d40c6d4455e686&pl=android&os=android&gn=vnsg2&pid=636df6782106606d";
    let signed = sign_mapi_url(raw, 1795500448, VNSG2_MAPI_APP_KEY);
    assert!(signed.ends_with("&time=1795500448&sign=b2b3ac6177ec9380f0713f304bb49429"));
    assert_eq!(sort_url_params(&signed, true), "gn=vnsg2os=androidpid=636df6782106606dpl=androidtime=1795500448uuid=21a23244ed44810da2d40c6d4455e686");
}

#[test]
fn test_06_account_and_guest_signatures() {
    let pass_md5 = md5_hex("secret123");
    let sig = compute_account_auth_sig(
        DEFAULT_AUTH_SECRET,
        DEFAULT_GTSDK_GAME_ID,
        "player01",
        &pass_md5,
        "1795500440",
    );
    assert_eq!(
        sig,
        md5_hex(format!(
            "{DEFAULT_AUTH_SECRET}{DEFAULT_GTSDK_GAME_ID}player01{pass_md5}1795500440"
        ))
    );
    assert_eq!(
        compute_guest_auth_sig(
            DEFAULT_AUTH_SECRET,
            DEFAULT_GTSDK_GAME_ID,
            "21a23244ed44810da2d40c6d4455e686",
            "1795500440"
        )
        .len(),
        32
    );
}

#[test]
fn test_07_url_percent_encode_decode_vietnamese_utf8() {
    let original = "S161.Võ Xương & Tương Dương!";
    let encoded = percent_encode(original);
    assert!(!encoded.contains(' ') && !encoded.contains('&'));
    assert_eq!(percent_decode(&encoded), original);
    assert_eq!(form_decode("S161.V%C3%B5+X%C6%B0%C6%A1ng"), "S161.Võ Xương");
    assert_eq!(percent_decode("100%25_raw%ZZ%2"), "100%_raw%ZZ%2");
}

#[test]
fn test_08_request_target_and_path_normalization() {
    let (p1, q1) = split_request_target("/phone/serverlist/?uuid=abc&pl=android#frag");
    assert_eq!(
        (p1.as_str(), q1.as_str()),
        ("/phone/serverlist", "uuid=abc&pl=android")
    );
    let (p2, q2) = split_request_target("http://127.0.0.1:8080/phone/gethash///?pid=1");
    assert_eq!((p2.as_str(), q2.as_str()), ("/phone/gethash", "pid=1"));
    assert_eq!(
        (
            normalize_path("/").as_str(),
            normalize_path("//phone//login///").as_str()
        ),
        ("/", "/phone/login")
    );
    let parsed = parse_query_params(&q1);
    assert_eq!(
        (
            parsed.get("uuid").map(String::as_str),
            parsed.get("pl").map(String::as_str)
        ),
        (Some("abc"), Some("android"))
    );
}

#[test]
fn test_09_cookie_header_parser() {
    let cookies = parse_cookie_header(
        "PHPSESSID=a8l2b6rupljq89ebag0lndj1s3; GSESS_ID=\"99887766aabb\"; theme=dark",
    );
    for (k, exp) in [
        ("PHPSESSID", "a8l2b6rupljq89ebag0lndj1s3"),
        ("GSESS_ID", "99887766aabb"),
        ("theme", "dark"),
    ] {
        assert_eq!(cookies.get(k).map(String::as_str), Some(exp));
    }
}

#[test]
fn test_10_json_parse_unicode_escapes_and_surrogate_pairs() {
    let raw = r#"{"groupname":"S161.V\u00f5 X\u01b0\u01a1ng","emoji":"\uD83D\uDE80","escaped":"line1\n\"quoted\"\\slash\/"}"#;
    let parsed = parse_json(raw).expect("valid JSON");
    assert_eq!(
        parsed.get("groupname").and_then(JsonValue::as_str),
        Some("S161.Võ Xương")
    );
    assert_eq!(parsed.get("emoji").and_then(JsonValue::as_str), Some("🚀"));
    assert_eq!(
        parsed.get("escaped").and_then(JsonValue::as_str),
        Some("line1\n\"quoted\"\\slash/")
    );
    assert_eq!(parsed, parse_json(&parsed.to_json_string()).unwrap());
}

#[test]
fn test_11_json_numbers_arrays_and_nested_objects() {
    let raw = r#"{"AMF":3,"offset":-420,"big":1243831974477471744,"ratio":221.5,"sci":1.25e-3,"flags":[true,false,null,{"nested":[1,2,3]}]}"#;
    let val = parse_json(raw).unwrap();
    assert_eq!(
        (
            val.get("AMF").and_then(JsonValue::as_i64),
            val.get("offset").and_then(JsonValue::as_i64)
        ),
        (Some(3), Some(-420))
    );
    assert_eq!(
        (
            val.get("big").and_then(JsonValue::as_i64),
            val.get("ratio").and_then(JsonValue::as_f64)
        ),
        (Some(1243831974477471744), Some(221.5))
    );
    let flags = val.get("flags").and_then(JsonValue::as_array).unwrap();
    assert_eq!(
        (flags[0].as_bool(), flags[1].as_bool(), flags[2].is_null()),
        (Some(true), Some(false), true)
    );
    assert_eq!(
        flags[3]
            .get("nested")
            .and_then(JsonValue::as_array)
            .unwrap()
            .len(),
        3
    );

    let mut check_obj = JsonObject::new();
    check_obj.insert("AMF", 3);
    check_obj.insert("ratio", JsonValue::Number(JsonNumber::Float(221.5)));
    assert_eq!(
        JsonValue::Object(check_obj).to_json_string(),
        r#"{"AMF":3,"ratio":221.5}"#
    );
}

#[test]
fn test_12_json_rejects_malformed_inputs() {
    for bad in [
        "",
        "{",
        r#"{"a": 01}"#,
        r#"{"a": 1,}"#,
        r#"[1, 2,]"#,
        r#"{"a": "unterminated"#,
        r#"{"a": "\uD83D"}"#,
        r#"{"a": "\uDC00"}"#,
        r#"{"a": 1} trailing"#,
    ] {
        assert!(
            parse_json(bad).is_err(),
            "Expected JSON parse failure for: {bad:?}"
        );
    }
}

#[test]
fn test_13_live_admin_status_health_endpoint() {
    let (_svc, _h, addr) = spawn_srv(ServerConfig::default());
    let resp = http_get(addr, "/admin/status", None);
    assert_eq!(resp.status, 200);
    let j = resp.json();
    assert_eq!(
        (
            j.get("status").and_then(JsonValue::as_str),
            j.get("game").and_then(JsonValue::as_str),
            j.get("sdk_version").and_then(JsonValue::as_str)
        ),
        (Some("ok"), Some("vnsg2"), Some("0.10.41"))
    );
    assert!(j.get("servers_count").and_then(JsonValue::as_i64).unwrap() >= 2);
}

#[test]
fn test_14_live_applereview_endpoint() {
    let (_svc, _h, addr) = spawn_srv(ServerConfig::default());
    let path = sign_mapi_url("/phone/applereview/?uuid=21a23244ed44810da2d40c6d4455e686&pl=android&os=android&gn=vnsg2&version=1.0.34", 1795500444, VNSG2_MAPI_APP_KEY);
    let resp = http_get(addr, &path, None);
    assert_eq!(resp.status, 200);
    let j = resp.json();
    assert_eq!(
        (
            j.get("errornu").and_then(JsonValue::as_str),
            j.get("applereview").and_then(JsonValue::as_i64),
            j.get("ret").and_then(JsonValue::as_i64)
        ),
        (Some("0"), Some(0), Some(404))
    );
}

#[test]
fn test_15_live_getversion_uptodate_and_script_and_base_policies() {
    let (svc, _h, addr) = spawn_srv(ServerConfig::default());
    let resp = http_get(
        addr,
        "/phone/getversion/?packageVersion=1.0.34&scriptVersion=1.0.1194",
        None,
    );
    assert_eq!(resp.status, 200);
    let j = resp.json();
    assert_eq!(
        (
            j.get("errornu").and_then(JsonValue::as_str),
            j.get("error_id").and_then(JsonValue::as_i64),
            j.get("script").and_then(JsonValue::as_array).unwrap().len()
        ),
        (Some("0"), Some(500), 0)
    );

    let vlua = http_get(addr, "/version.lua", None);
    assert_eq!(vlua.status, 200);
    assert!(vlua.body.contains("package = \"1.0.34\""));

    svc.set_version_policy(VersionPolicy::ScriptUpdate {
        static_url: "http://127.0.0.1:9000/cdn".into(),
        spare_static_url: "http://127.0.0.1:9001/cdn".into(),
        patches: vec![ScriptPatchEntry {
            tar_version: "1.0.1195".into(),
            total_size: 4096,
            path: "/patches/1195".into(),
            files: vec!["d41d8cd98f00b204e9800998ecf8427e".into()],
            svn: 452500,
            csv_svn: 449200,
            update_time: 1795500500,
        }],
    });
    let j2 = http_get(addr, "/phone/getversion", None).json();
    assert_eq!(
        (
            j2.get("error_id").and_then(JsonValue::as_i64),
            j2.get("static_url").and_then(JsonValue::as_str)
        ),
        (Some(200), Some("http://127.0.0.1:9000/cdn"))
    );
    let patches = j2.get("script").and_then(JsonValue::as_array).unwrap();
    assert_eq!(
        (
            patches.len(),
            patches[0].get("tar_version").and_then(JsonValue::as_str)
        ),
        (1, Some("1.0.1195"))
    );

    svc.set_version_policy(VersionPolicy::BaseUpdate {
        package_url: "https://example.com/gclient_1.0.38.apk".into(),
        update_desc: "Update base package".into(),
    });
    let j3 = http_get(addr, "/phone/getversion/", None).json();
    assert_eq!(
        j3.get("base")
            .and_then(JsonValue::as_object)
            .unwrap()
            .get_object("package")
            .unwrap()
            .get_str("packageUrl"),
        Some("https://example.com/gclient_1.0.38.apk")
    );
}

#[test]
fn test_16_live_serverlist_schema_and_trailing_slash_equivalence() {
    let (_svc, _h, addr) = spawn_srv(ServerConfig::default());
    let r1 = http_get(
        addr,
        "/phone/serverlist?packageVersion=1.0.34&scriptVersion=1.0.1194",
        None,
    );
    let r2 = http_get(
        addr,
        "/phone/serverlist/?packageVersion=1.0.34&scriptVersion=1.0.1194",
        None,
    );
    assert_eq!((r1.status, &r1.body), (200, &r2.body));
    let j = r1.json();
    assert_eq!(j.get("errornu").and_then(JsonValue::as_str), Some("0"));
    let root = j.get("root").and_then(JsonValue::as_object).unwrap();
    let items = root.get_array("item").unwrap();
    assert!(items.len() >= 2);
    let s161 = items[0].as_object().unwrap();
    for (k, exp) in [
        ("groupid", "2900161"),
        ("group", "game2900161"),
        ("name", "S161.Võ Xương"),
        ("host", "127.0.0.1"),
    ] {
        assert_eq!(s161.get_str(k), Some(exp));
    }
    for (k, exp) in [("port", 8160), ("status", 1), ("hot", 1), ("new", 0)] {
        assert_eq!(s161.get_i64(k), Some(exp));
    }
    assert_eq!(root.get_object("notice").unwrap().get_i64("open"), Some(0));
}

#[test]
fn test_17_live_notice_and_supernotice_endpoints() {
    let (_svc, _h, addr) = spawn_srv(ServerConfig::default());
    let sn = http_get(addr, "/phone/supernotice/?action=get&returntype=tpl&browser_width=221.5&reserve01=1&reserve02=1&serverKey=2900161", None);
    assert_eq!(sn.status, 200);
    let sn_j = sn.json();
    assert_eq!(sn_j.get("errornu").and_then(JsonValue::as_str), Some("0"));
    assert!(sn_j
        .get("data")
        .and_then(JsonValue::as_str)
        .unwrap()
        .starts_with("<!DOCTYPE html>"));

    let n = http_get(
        addr,
        "/phone/notice/?action=get&returntype=sgstr&serverKey=2900161",
        None,
    );
    assert_eq!(n.status, 200);
    let n_j = n.json();
    assert_eq!(n_j.get("errornu").and_then(JsonValue::as_str), Some("0"));
    assert!(!n_j
        .get("data")
        .and_then(JsonValue::as_str)
        .unwrap()
        .is_empty());

    let html_resp = http_get(addr, "/phone/supernotice?format=html", None);
    assert_eq!(html_resp.status, 200);
    assert!(html_resp.body.starts_with("<!DOCTYPE html>"));
}

#[test]
fn test_18_live_full_captured_login_loginrole_gethash_flow() {
    let (svc, _h, addr) = spawn_srv(ServerConfig::default());
    svc.set_mock_time(Some(1795500450));

    let login_url = sign_mapi_url(
        "/phone/login?userid=1243831974477471744&sessionid=SID_56921a50f34cf49824123bfd56a62d70bb1e51795440318446&pl=android&os=android&gn=vnsg2&bind=21a23244ed44810da2d40c6d4455e686&uuid=21a23244ed44810da2d40c6d4455e686&country=VN",
        1795500447, VNSG2_MAPI_APP_KEY,
    );
    let login_resp = http_get(addr, &login_url, None);
    assert_eq!(login_resp.status, 200);
    let php_sess = login_resp.cookies.get(COOKIE_PHPSESSID).unwrap().clone();
    assert_eq!(
        &php_sess,
        login_resp.cookies.get(COOKIE_GAME_SESSION).unwrap()
    );

    let lj = login_resp.json();
    for (k, exp) in [
        ("errornu", "0"),
        ("uid", "636df6782106606d"),
        ("errordesc", "OK(1-0)"),
        ("env", "online"),
    ] {
        assert_eq!(lj.get(k).and_then(JsonValue::as_str), Some(exp));
    }
    assert_eq!(lj.get("newuser").and_then(JsonValue::as_i64), Some(0));

    let cookie_hdr = format!("PHPSESSID={php_sess}");
    let role_url = sign_mapi_url("/phone/loginrole/?uuid=21a23244ed44810da2d40c6d4455e686&pl=android&os=android&gn=vnsg2&pid=636df6782106606d", 1795500448, VNSG2_MAPI_APP_KEY);
    let rj = http_get(addr, &role_url, Some(&cookie_hdr)).json();
    assert_eq!(rj.get("errornu").and_then(JsonValue::as_str), Some("0"));
    let roles = rj
        .get("root")
        .and_then(JsonValue::as_object)
        .unwrap()
        .get_array("role")
        .unwrap();
    assert_eq!(
        (
            roles.len(),
            roles[0].get("uname").and_then(JsonValue::as_str),
            roles[0].get("level").and_then(JsonValue::as_i64),
            roles[0].get("vip").and_then(JsonValue::as_i64)
        ),
        (1, Some("Kaiaoaoa.s161.s161"), Some(121), Some(3))
    );

    let hash_url = sign_mapi_url("/phone/gethash/?pid=636df6782106606d&uuid=21a23244ed44810da2d40c6d4455e686&pl=android&os=android&gn=vnsg2&group_id=2900161", 1795500451, VNSG2_MAPI_APP_KEY);
    let hash_resp = http_get(addr, &hash_url, Some(&cookie_hdr));
    assert_eq!(hash_resp.status, 200);
    let hj = hash_resp.json();
    for (k, exp) in [
        ("errornu", "0"),
        ("feignRoleId", "487932b"),
        ("serverID", "game2900161"),
        ("host", "127.0.0.1"),
        ("offset", "-420"),
        ("openDateTime", "2018-11-06-09-00-00"),
        ("qid", "1243831974477471744"),
    ] {
        assert_eq!(hj.get(k).and_then(JsonValue::as_str), Some(exp));
    }
    for (k, exp) in [
        ("AMF", 3),
        ("b_fightLog", 1),
        ("canCreateUser", 1),
        ("canPay", 1),
        ("port", 8160),
        ("mergeServerTime", 1667530800),
        ("plosgn", 2),
        ("timestamp", 1795500450),
    ] {
        assert_eq!(hj.get(k).and_then(JsonValue::as_i64), Some(exp));
    }
    let game_hash = hj.get("hash").and_then(JsonValue::as_str).unwrap();
    assert_eq!(game_hash.len(), 32);
    assert_eq!(
        http_get(
            addr,
            &format!("/admin/verify_hash?pid=636df6782106606d&hash={game_hash}"),
            None
        )
        .json()
        .get("valid")
        .and_then(JsonValue::as_bool),
        Some(true)
    );
}

#[test]
fn test_19_strict_session_missing_cookie_returns_err_code_102() {
    let (_svc, _h, addr) = spawn_srv(ServerConfig {
        strict_session: true,
        ..ServerConfig::default()
    });
    let resp = http_get(addr, "/phone/gethash/?pid=636df6782106606d&uuid=21a23244ed44810da2d40c6d4455e686&group_id=2900161", None);
    assert_eq!(resp.status, 200);
    let j = resp.json();
    assert_eq!(
        (
            j.get("errornu").and_then(JsonValue::as_str),
            j.get("err_code").and_then(JsonValue::as_i64),
            j.get("errordesc").and_then(JsonValue::as_str)
        ),
        (Some("102"), Some(102), Some("session time out"))
    );
}

#[test]
fn test_20_strict_session_pid_mismatch_and_expiry_return_err_code_102() {
    let (svc, _h, addr) = spawn_srv(ServerConfig {
        strict_session: true,
        session_ttl_secs: 60,
        ..ServerConfig::default()
    });
    svc.set_mock_time(Some(1_800_000_000));
    let login_resp = http_get(
        addr,
        "/phone/login?userid=1243831974477471744&sessionid=SID_tok1&uuid=dev1",
        None,
    );
    let cookie_hdr = format!(
        "GSESS_ID={}",
        login_resp.cookies.get(COOKIE_GAME_SESSION).unwrap()
    );

    assert_eq!(
        http_get(
            addr,
            "/phone/gethash/?pid=deadbeef00001111&uuid=dev1&group_id=2900161",
            Some(&cookie_hdr)
        )
        .json()
        .get("err_code")
        .and_then(JsonValue::as_i64),
        Some(102)
    );
    assert_eq!(
        http_get(
            addr,
            "/phone/gethash/?pid=636df6782106606d&uuid=dev1&group_id=2900161",
            Some(&cookie_hdr)
        )
        .json()
        .get("errornu")
        .and_then(JsonValue::as_str),
        Some("0")
    );
    svc.set_mock_time(Some(1_800_000_120));
    assert_eq!(
        http_get(
            addr,
            "/phone/gethash/?pid=636df6782106606d&uuid=dev1&group_id=2900161",
            Some(&cookie_hdr)
        )
        .json()
        .get("err_code")
        .and_then(JsonValue::as_i64),
        Some(102)
    );
}

#[test]
fn test_21_permissive_session_allows_cookie_free_gethash() {
    let (_svc, _h, addr) = spawn_srv(ServerConfig {
        strict_session: false,
        ..ServerConfig::default()
    });
    let j = http_get(
        addr,
        "/phone/gethash/?pid=636df6782106606d&uuid=dev1&group_id=2900161",
        None,
    )
    .json();
    assert_eq!(
        (
            j.get("errornu").and_then(JsonValue::as_str),
            j.get("AMF").and_then(JsonValue::as_i64)
        ),
        (Some("0"), Some(3))
    );
}

#[test]
fn test_22_gethash_maintenance_104_and_unknown_group_101_and_missing_pid_103() {
    let (svc, _h, addr) = spawn_srv(ServerConfig {
        strict_session: false,
        ..ServerConfig::default()
    });
    assert_eq!(
        http_get(addr, "/phone/gethash/?group_id=2900161", None)
            .json()
            .get("err_code")
            .and_then(JsonValue::as_i64),
        Some(103)
    );
    assert_eq!(
        http_get(
            addr,
            "/phone/gethash/?pid=636df6782106606d&group_id=9999999",
            None
        )
        .json()
        .get("err_code")
        .and_then(JsonValue::as_i64),
        Some(101)
    );

    let mut maint = GameServerEntry::default_s161("127.0.0.1", 8160);
    maint.groupid = "2900999".into();
    maint.group = "game2900999".into();
    maint.status = ServerStatus::Maintenance as u8;
    maint.maintenance_notice = "Bảo trì nâng cấp S999".into();
    svc.upsert_server(maint);

    let j104 = http_get(
        addr,
        "/phone/gethash/?pid=636df6782106606d&group_id=2900999",
        None,
    )
    .json();
    assert_eq!(
        (
            j104.get("errornu").and_then(JsonValue::as_str),
            j104.get("err_code").and_then(JsonValue::as_i64),
            j104.get("notice").and_then(JsonValue::as_str)
        ),
        (Some("104"), Some(104), Some("Bảo trì nâng cấp S999"))
    );
}

#[test]
fn test_23_strict_sign_mode_enforces_valid_md5_signature() {
    let (_svc, _h, addr) = spawn_srv(ServerConfig {
        strict_sign: true,
        ..ServerConfig::default()
    });
    assert_eq!(
        http_get(
            addr,
            "/phone/serverlist/?packageVersion=1.0.34&scriptVersion=1.0.1194",
            None
        )
        .json()
        .get("errornu")
        .and_then(JsonValue::as_str),
        Some("1")
    );
    let signed = sign_mapi_url("/phone/serverlist/?uuid=dev1&pl=android&os=android&gn=vnsg2&packageVersion=1.0.34&scriptVersion=1.0.1194", 1795500444, VNSG2_MAPI_APP_KEY);
    let tampered = signed.replacen("packageVersion=1.0.34", "packageVersion=9.9.99", 1);
    assert_eq!(
        http_get(addr, &tampered, None)
            .json()
            .get("errornu")
            .and_then(JsonValue::as_str),
        Some("1")
    );
    assert_eq!(
        http_get(addr, &signed, None)
            .json()
            .get("errornu")
            .and_then(JsonValue::as_str),
        Some("0")
    );
}

#[test]
fn test_24_account_auth_and_password_verification() {
    let (_svc, _h, addr) = spawn_srv(ServerConfig {
        strict_auth_sig: true,
        ..ServerConfig::default()
    });
    let (u, pw_md5, ts) = ("acct_warrior", md5_hex("MyStrongPass!"), "1795500600");
    let sig = compute_account_auth_sig(DEFAULT_AUTH_SECRET, DEFAULT_GTSDK_GAME_ID, u, &pw_md5, ts);
    let url = format!("/api/login/auth/account?u={u}&p={pw_md5}&timestamp={ts}&sig={sig}&gameID=GCLIENT&game_version=1.0.38&lang=vi&country=VN&ver=v2.0");

    let j1 = http_post(addr, &url, "application/x-www-form-urlencoded", b"", None).json();
    assert_eq!(j1.get("returnCode").and_then(JsonValue::as_str), Some("2"));
    let uid1 = j1
        .get("userID")
        .and_then(JsonValue::as_str)
        .unwrap()
        .to_string();
    assert!(j1
        .get("sessionID")
        .and_then(JsonValue::as_str)
        .unwrap()
        .starts_with("SID_"));

    let j2 = http_post(addr, &url, "application/x-www-form-urlencoded", b"", None).json();
    assert_eq!(
        (
            j2.get("returnCode").and_then(JsonValue::as_str),
            j2.get("userID").and_then(JsonValue::as_str)
        ),
        (Some("1"), Some(uid1.as_str()))
    );

    let bad_pw = md5_hex("WrongPass");
    let bad_sig =
        compute_account_auth_sig(DEFAULT_AUTH_SECRET, DEFAULT_GTSDK_GAME_ID, u, &bad_pw, ts);
    let bad_url = format!(
        "/api/login/auth/account?u={u}&p={bad_pw}&timestamp={ts}&sig={bad_sig}&gameID=GCLIENT"
    );
    assert_eq!(
        http_post(
            addr,
            &bad_url,
            "application/x-www-form-urlencoded",
            b"",
            None
        )
        .json()
        .get("returnCode")
        .and_then(JsonValue::as_str),
        Some("-1")
    );
}

#[test]
fn test_25_guest_auth_persistent_device_recovery() {
    let (_svc, _h, addr) = spawn_srv(ServerConfig {
        strict_auth_sig: true,
        ..ServerConfig::default()
    });
    let (dev, ts) = ("win32_device_99887766554433221100", "1795500700");
    let sig = compute_guest_auth_sig(DEFAULT_AUTH_SECRET, DEFAULT_GTSDK_GAME_ID, dev, ts);
    let url = format!("/api/login/createUser/guest?deviceID={dev}&timestamp={ts}&sig={sig}&gameID=GCLIENT&ver=v2.0");

    let j1 = http_post(addr, &url, "application/x-www-form-urlencoded", b"", None).json();
    assert_eq!(j1.get("returnCode").and_then(JsonValue::as_str), Some("2"));
    let (uid1, pid1) = (
        j1.get("userID")
            .and_then(JsonValue::as_str)
            .unwrap()
            .to_string(),
        j1.get("pid")
            .and_then(JsonValue::as_str)
            .unwrap()
            .to_string(),
    );

    let j2 = http_post(addr, &url, "application/x-www-form-urlencoded", b"", None).json();
    assert_eq!(
        (
            j2.get("returnCode").and_then(JsonValue::as_str),
            j2.get("userID").and_then(JsonValue::as_str),
            j2.get("pid").and_then(JsonValue::as_str)
        ),
        (Some("1"), Some(uid1.as_str()), Some(pid1.as_str()))
    );
}

#[test]
fn test_26_custom_json_registration_and_duplicate_rejection() {
    let (_svc, _h, addr) = spawn_srv(ServerConfig {
        auto_register_on_account_login: false,
        ..ServerConfig::default()
    });
    assert_eq!(
        http_post(
            addr,
            "/api/login/login",
            "application/json",
            br#"{"username":"custom_hero","password":"pw_alpha"}"#,
            None
        )
        .json()
        .get("errornu")
        .and_then(JsonValue::as_str),
        Some("1")
    );

    let reg = http_post(
        addr,
        "/api/login/register",
        "application/json",
        br#"{"username":"custom_hero","password":"pw_alpha","uuid":"win32_uuid_abc"}"#,
        None,
    );
    let rj = reg.json();
    assert_eq!(
        (
            rj.get("errornu").and_then(JsonValue::as_str),
            rj.get("returnCode").and_then(JsonValue::as_str)
        ),
        (Some("0"), Some("2"))
    );
    let pid = rj
        .get("pid")
        .and_then(JsonValue::as_str)
        .unwrap()
        .to_string();
    let cookie = reg.cookies.get(COOKIE_PHPSESSID).unwrap().clone();

    assert_eq!(
        http_post(
            addr,
            "/api/login/register",
            "application/json",
            br#"{"username":"custom_hero","password":"pw_beta"}"#,
            None
        )
        .json()
        .get("returnCode")
        .and_then(JsonValue::as_str),
        Some("-2")
    );
    assert_eq!(
        http_get(
            addr,
            &format!("/phone/gethash/?pid={pid}&uuid=win32_uuid_abc&group_id=2900161"),
            Some(&format!("PHPSESSID={cookie}"))
        )
        .json()
        .get("errornu")
        .and_then(JsonValue::as_str),
        Some("0")
    );
}

#[test]
fn test_27_http11_keep_alive_persistent_connection_multiple_requests() {
    let (_svc, _h, addr) = spawn_srv(ServerConfig::default());
    let mut stream = connect_loopback(addr);

    let r1 = send_raw_http_on_stream(
        &mut stream,
        "GET",
        "/phone/login?userid=1243831974477471744&sessionid=SID_ka&uuid=ka_uuid",
        &[("Connection", "keep-alive")],
        b"",
    );
    assert_eq!(r1.status, 200);
    let cookie_val = format!("PHPSESSID={}", r1.cookies.get(COOKIE_PHPSESSID).unwrap());

    let r2 = send_raw_http_on_stream(
        &mut stream,
        "GET",
        "/phone/serverlist/?packageVersion=1.0.34&scriptVersion=1.0.1194",
        &[("Connection", "keep-alive"), ("Cookie", &cookie_val)],
        b"",
    );
    assert_eq!(
        (
            r2.status,
            r2.json().get("errornu").and_then(JsonValue::as_str)
        ),
        (200, Some("0"))
    );

    let r3 = send_raw_http_on_stream(
        &mut stream,
        "GET",
        "/phone/gethash/?pid=636df6782106606d&uuid=ka_uuid&group_id=2900161",
        &[("Connection", "close"), ("Cookie", &cookie_val)],
        b"",
    );
    assert_eq!(
        (r3.status, r3.json().get("AMF").and_then(JsonValue::as_i64)),
        (200, Some(3))
    );
}

#[test]
fn test_28_chunked_transfer_encoding_post_body() {
    let (_svc, _h, addr) = spawn_srv(ServerConfig::default());
    let mut stream = connect_loopback(addr);
    let (c1, c2) = (r#"{"username":"chunked_"#, r#"user","password":"secret"}"#);
    let raw_req = format!(
        "POST /api/login/register HTTP/1.1\r\nHost: 127.0.0.1\r\nContent-Type: application/json\r\nTransfer-Encoding: chunked\r\nConnection: close\r\n\r\n{:x}\r\n{c1}\r\n{:x}\r\n{c2}\r\n0\r\n\r\n",
        c1.len(), c2.len()
    );
    stream.write_all(raw_req.as_bytes()).unwrap();
    stream.flush().unwrap();
    let resp = read_http_response(&mut stream, false);
    assert_eq!(
        (
            resp.status,
            resp.json().get("accountName").and_then(JsonValue::as_str)
        ),
        (200, Some("chunked_user"))
    );
}

#[test]
fn test_29_auxiliary_sdk_endpoints_and_404_handling() {
    let (_svc, _h, addr) = spawn_srv(ServerConfig::default());
    for ep in [
        "/phone/userinfo/",
        "/phone/platform/getPlatformUserInfo/?xpid=636df6782106606d",
        "/phone/helper/getagreeversion/?appid=1003",
        "/phone/addiction/getaddiction/?pid=636df6782106606d&limit_time=0",
        "/phone/addiction/clear/?pid=636df6782106606d",
        "/phone/innerbrowse/?serverKey=2900161",
        "/phone/question/?action=answer",
        "/phone/getforcefix/",
    ] {
        let r = http_get(addr, ep, None);
        assert_eq!(
            (
                r.status,
                r.json().get("errornu").and_then(JsonValue::as_str)
            ),
            (200, Some("0")),
            "Failed on {ep}"
        );
    }
    let r404 = http_get(addr, "/phone/nonexistent_route", None);
    assert_eq!(
        (
            r404.status,
            r404.json().get("errornu").and_then(JsonValue::as_str)
        ),
        (404, Some("1"))
    );
}

#[test]
fn test_30_concurrent_multi_client_socket_stress() {
    let (svc, _h, addr) = spawn_srv(ServerConfig::default());
    svc.set_roles_for_pid(
        "636df6782106606d",
        vec![RoleSummary {
            uid: 88888,
            uname: "TriệuVân.s161".into(),
            level: 150,
            quality: 7,
            groupid: "2900161".into(),
            groupname: "S161.Võ Xương".into(),
            maintainflag: 0,
            vip: 10,
        }],
    );

    let barrier = Arc::new(std::sync::Barrier::new(8));
    let threads: Vec<_> = (0..8)
        .map(|i| {
            let b = Arc::clone(&barrier);
            thread::spawn(move || {
                b.wait();
                let dev = format!("concurrent_device_{i:04}");
                let gj = http_post(
                    addr,
                    &format!("/api/login/createUser/guest?deviceID={dev}&timestamp=1795500800"),
                    "application/x-www-form-urlencoded",
                    b"",
                    None,
                )
                .json();
                let (uid, sid) = (
                    gj.get("userID").and_then(JsonValue::as_str).unwrap(),
                    gj.get("sessionID").and_then(JsonValue::as_str).unwrap(),
                );
                let login_resp = http_get(
                    addr,
                    &format!("/phone/login?userid={uid}&sessionid={sid}&uuid={dev}"),
                    None,
                );
                let php_cookie = login_resp.cookies.get(COOKIE_PHPSESSID).unwrap().clone();
                let pid = login_resp
                    .json()
                    .get("uid")
                    .and_then(JsonValue::as_str)
                    .unwrap()
                    .to_string();
                let hj = http_get(
                    addr,
                    &format!("/phone/gethash/?pid={pid}&uuid={dev}&group_id=2900161"),
                    Some(&format!("PHPSESSID={php_cookie}")),
                )
                .json();
                assert_eq!(
                    (
                        hj.get("errornu").and_then(JsonValue::as_str),
                        hj.get("pid").and_then(JsonValue::as_str)
                    ),
                    (Some("0"), Some(pid.as_str()))
                );
            })
        })
        .collect();
    for t in threads {
        t.join().unwrap();
    }
}

#[test]
fn test_31_http_head_and_options_headers_and_method_not_allowed() {
    let (_svc, _h, addr) = spawn_srv(ServerConfig::default());
    let opt = http_method(addr, "OPTIONS", "/phone/serverlist/");
    assert_eq!(opt.status, 204);
    assert!(opt
        .headers
        .iter()
        .any(|(k, v)| k.eq_ignore_ascii_case("allow") && v.contains("GET")));

    let head = http_method(addr, "HEAD", "/admin/status");
    assert_eq!(head.status, 200);
    assert!(head.body.is_empty());
    let cl: usize = head
        .headers
        .iter()
        .find(|(k, _)| k.eq_ignore_ascii_case("content-length"))
        .unwrap()
        .1
        .parse()
        .unwrap();
    assert!(cl > 20);

    assert_eq!(
        http_method(addr, "DELETE", "/phone/serverlist/").status,
        405
    );
}

#[test]
fn test_32_post_phone_login_body_smuggling_and_duplicate_sign_rejected() {
    let (_svc, _h, addr) = spawn_srv(ServerConfig {
        strict_sign: true,
        strict_auth_sig: false,
        strict_auth_token: false,
        ..ServerConfig::default()
    });

    let query_only = sign_mapi_url(
        "/phone/login?pl=android&os=win32&gn=vnsg2",
        1_795_500_900,
        VNSG2_MAPI_APP_KEY,
    );
    let smuggle = http_post(
        addr,
        &query_only,
        "application/x-www-form-urlencoded",
        b"userid=1243831974477471744&sessionid=SID_smuggled",
        None,
    );
    assert_eq!(
        smuggle.json().get("err_code").and_then(JsonValue::as_i64),
        Some(403)
    );
    assert!(smuggle.cookies.is_empty());

    let signed_query = sign_mapi_url(
        "/phone/login?userid=1243831974477471744&sessionid=SID_tok1&pl=android&os=win32&gn=vnsg2",
        1_795_500_901,
        VNSG2_MAPI_APP_KEY,
    );
    assert_eq!(
        http_post(
            addr,
            &signed_query,
            "application/x-www-form-urlencoded",
            b"uuid=smuggled_uuid",
            None
        )
        .json()
        .get("err_code")
        .and_then(JsonValue::as_i64),
        Some(403)
    );

    let valid_signed = sign_mapi_url(
        "/phone/serverlist/?pl=android&os=win32&gn=vnsg2",
        1_795_500_902,
        VNSG2_MAPI_APP_KEY,
    );
    let zero_sig = "0".repeat(32);
    assert_eq!(
        http_get(addr, &format!("{valid_signed}&sign={zero_sig}"), None)
            .json()
            .get("err_code")
            .and_then(JsonValue::as_i64),
        Some(403)
    );

    let (_, raw_q) = valid_signed.split_once('?').unwrap();
    let (base_without_sign, valid_sig) = raw_q.rsplit_once("&sign=").unwrap();
    assert_eq!(
        http_get(
            addr,
            &format!("/phone/serverlist/?{base_without_sign}&sign={zero_sig}&sign={valid_sig}"),
            None
        )
        .json()
        .get("err_code")
        .and_then(JsonValue::as_i64),
        Some(403)
    );
    assert!(!verify_mapi_query_signature(
        &format!("{base_without_sign}&sign={valid_sig}&sign={valid_sig}"),
        &[VNSG2_MAPI_APP_KEY.to_string()]
    ));
}

#[test]
fn test_33_consume_issued_game_hash_single_use_and_bindings() {
    let (svc, _h, addr) = spawn_srv(ServerConfig::default());
    let login = http_get(
        addr,
        "/phone/login?userid=1243831974477471744&sessionid=SID_t33&uuid=dev_t33",
        None,
    );
    let cookie_hdr = format!("PHPSESSID={}", login.cookies.get(COOKIE_PHPSESSID).unwrap());
    let gh = http_get(
        addr,
        "/phone/gethash?pid=636df6782106606d&group_id=2900161&uuid=dev_t33",
        Some(&cookie_hdr),
    )
    .json();
    let (hash, pid, qid, sid) = (
        gh.get("hash").and_then(JsonValue::as_str).unwrap(),
        gh.get("pid").and_then(JsonValue::as_str).unwrap(),
        gh.get("qid").and_then(JsonValue::as_str).unwrap(),
        gh.get("serverID").and_then(JsonValue::as_str).unwrap(),
    );

    assert!(svc.verify_issued_game_hash(hash, pid).is_some());
    for (q, s, u) in [
        (Some("999999999"), Some(sid), Some("dev_t33")),
        (Some(qid), Some("game9999999"), Some("dev_t33")),
        (Some(qid), Some(sid), Some("tampered_uuid")),
        (None, Some(sid), Some("dev_t33")),
    ] {
        assert!(svc.consume_issued_game_hash(hash, pid, q, s, u).is_none());
    }
    assert!(svc
        .consume_issued_game_hash(hash, pid, Some(qid), Some(sid), Some("dev_t33"))
        .is_some());
    assert!(svc
        .consume_issued_game_hash(hash, pid, Some(qid), Some(sid), Some("dev_t33"))
        .is_none());
}

#[test]
fn test_34_guest_account_cannot_be_hijacked_via_account_auth() {
    let (_svc, _h, addr) = spawn_srv(ServerConfig {
        strict_auth_sig: true,
        ..ServerConfig::default()
    });
    let (dev, ts) = ("victim_device_secret_12345", "1795501000");
    let gsig = compute_guest_auth_sig(DEFAULT_AUTH_SECRET, DEFAULT_GTSDK_GAME_ID, dev, ts);
    let create_url = format!(
        "/api/login/createUser/guest?deviceID={dev}&timestamp={ts}&sig={gsig}&gameID=GCLIENT"
    );
    let gj = http_post(
        addr,
        &create_url,
        "application/x-www-form-urlencoded",
        b"",
        None,
    )
    .json();
    assert_eq!(gj.get("returnCode").and_then(JsonValue::as_str), Some("2"));
    let expected_uid = gj
        .get("userID")
        .and_then(JsonValue::as_str)
        .unwrap()
        .to_string();

    let guest_uname = format!("guest_{}", &md5_hex(dev)[..12]);
    let wrong_pw = md5_hex("TotallyWrongPassword999!");
    let asig = compute_account_auth_sig(
        DEFAULT_AUTH_SECRET,
        DEFAULT_GTSDK_GAME_ID,
        &guest_uname,
        &wrong_pw,
        ts,
    );
    let hijack = http_post(
        addr,
        "/api/login/auth/account",
        "application/x-www-form-urlencoded",
        format!("u={guest_uname}&p={wrong_pw}&timestamp={ts}&sig={asig}&gameID=GCLIENT").as_bytes(),
        None,
    );
    let hj = hijack.json();
    assert_eq!(hj.get("returnCode").and_then(JsonValue::as_str), Some("-1"));
    assert!(hj.get("sessionID").is_none() && hijack.cookies.is_empty());

    let rj = http_post(
        addr,
        &create_url,
        "application/x-www-form-urlencoded",
        b"",
        None,
    )
    .json();
    assert_eq!(
        (
            rj.get("returnCode").and_then(JsonValue::as_str),
            rj.get("userID").and_then(JsonValue::as_str)
        ),
        (Some("1"), Some(expected_uid.as_str()))
    );
}

#[test]
fn test_35_opportunistic_ttl_eviction_reclaims_cookie_auth_and_hash_maps() {
    let (svc, _h, addr) = spawn_srv(ServerConfig {
        strict_session: true,
        strict_auth_token: true,
        session_ttl_secs: 30,
        ..ServerConfig::default()
    });
    svc.set_mock_time(Some(1_800_000_000));

    let mut first_sid = String::new();
    let mut first_uid = String::new();
    let mut first_pid = String::new();
    let mut first_cookie = String::new();

    for i in 0..40 {
        let dev = format!("ttl_evict_dev_{i:03}");
        let gj = http_post(
            addr,
            &format!("/api/login/createUser/guest?deviceID={dev}&timestamp=1800000000"),
            "application/x-www-form-urlencoded",
            b"",
            None,
        )
        .json();
        let uid = gj
            .get("userID")
            .and_then(JsonValue::as_str)
            .unwrap()
            .to_string();
        let sid = gj
            .get("sessionID")
            .and_then(JsonValue::as_str)
            .unwrap()
            .to_string();
        let login_resp = http_get(
            addr,
            &format!("/phone/login?userid={uid}&sessionid={sid}&uuid={dev}"),
            None,
        );
        assert_eq!(login_resp.status, 200);
        let cookie = login_resp.cookies.get(COOKIE_PHPSESSID).unwrap().clone();
        let pid = login_resp
            .json()
            .get("pid")
            .and_then(JsonValue::as_str)
            .unwrap()
            .to_string();
        let hj = http_get(
            addr,
            &format!("/phone/gethash/?pid={pid}&uuid={dev}&group_id=2900161"),
            Some(&format!("PHPSESSID={cookie}")),
        )
        .json();
        assert_eq!(hj.get("errornu").and_then(JsonValue::as_str), Some("0"));
        if i == 0 {
            first_sid = sid;
            first_uid = uid;
            first_pid = pid;
            first_cookie = cookie;
        }
    }

    let before_st = http_get(addr, "/admin/status", None).json();
    assert!(
        before_st
            .get("active_cookie_sessions")
            .and_then(JsonValue::as_i64)
            .unwrap()
            >= 40
    );
    assert!(
        before_st
            .get("issued_hashes_count")
            .and_then(JsonValue::as_i64)
            .unwrap()
            >= 40
    );

    // Advance past both 30s session TTL and 600s game-hash TTL
    svc.set_mock_time(Some(1_800_001_000));

    // Expired auth token rejected under strict_auth_token
    let exp_login = http_get(
        addr,
        &format!("/phone/login?userid={first_uid}&sessionid={first_sid}&uuid=ttl_evict_dev_000"),
        None,
    );
    assert_eq!(exp_login.status, 401);

    // Expired cookie returns HTTP 200 with BOTH errornu="102" and err_code=102
    let exp_hash = http_get(
        addr,
        &format!("/phone/gethash/?pid={first_pid}&uuid=ttl_evict_dev_000&group_id=2900161"),
        Some(&format!("PHPSESSID={first_cookie}")),
    );
    assert_eq!(exp_hash.status, 200);
    let exp_j = exp_hash.json();
    assert_eq!(
        (
            exp_j.get("errornu").and_then(JsonValue::as_str),
            exp_j.get("err_code").and_then(JsonValue::as_i64),
        ),
        (Some("102"), Some(102))
    );

    // Perform normal traffic writes to cross the opportunistic eviction interval (64 writes)
    for i in 0..35 {
        let dev = format!("ttl_fresh_dev_{i:03}");
        let _ = http_post(
            addr,
            &format!("/api/login/createUser/guest?deviceID={dev}&timestamp=1800001000"),
            "application/x-www-form-urlencoded",
            b"",
            None,
        );
    }

    let after_st = http_get(addr, "/admin/status", None).json();
    assert_eq!(
        after_st
            .get("issued_hashes_count")
            .and_then(JsonValue::as_i64),
        Some(0),
        "all 40 expired issued_hashes must be opportunistically evicted"
    );
    assert_eq!(
        after_st
            .get("active_cookie_sessions")
            .and_then(JsonValue::as_i64),
        Some(35),
        "all expired cookie_sessions must be evicted, leaving only the 35 fresh ones"
    );
    // 35 fresh guest auth sessions + 1 built-in seeded fixture account
    assert_eq!(
        after_st
            .get("active_auth_sessions")
            .and_then(JsonValue::as_i64),
        Some(36),
        "all 40 expired auth_sessions must be evicted"
    );
}

#[test]
fn test_36_concurrent_auto_register_and_register_toctou_race_safety() {
    let (_svc, _h, addr) = spawn_srv(ServerConfig::default());

    // 1. Concurrent /api/login/register for identical username: strictly 1 winner ("2"), 11 duplicates ("-2")
    let barrier = Arc::new(std::sync::Barrier::new(12));
    let reg_handles: Vec<_> = (0..12)
        .map(|i| {
            let b = Arc::clone(&barrier);
            thread::spawn(move || {
                b.wait();
                let body = format!(
                    r#"{{"username":"race_reg_hero","password":"pw_same_secret","uuid":"u_{i}"}}"#
                );
                http_post(
                    addr,
                    "/api/login/register",
                    "application/json",
                    body.as_bytes(),
                    None,
                )
                .json()
                .get("returnCode")
                .and_then(JsonValue::as_str)
                .unwrap_or("")
                .to_string()
            })
        })
        .collect();
    let reg_codes: Vec<String> = reg_handles.into_iter().map(|h| h.join().unwrap()).collect();
    assert_eq!(reg_codes.iter().filter(|c| c.as_str() == "2").count(), 1);
    assert_eq!(reg_codes.iter().filter(|c| c.as_str() == "-2").count(), 11);

    // 2. Concurrent /api/login/auth/account auto-registration with unlocked PBKDF2:
    //    10 threads with the right password all succeed (1 created "2", 9 signed-in "1");
    //    wrong password rejected afterwards without corrupting credentials.
    let barrier2 = Arc::new(std::sync::Barrier::new(10));
    let auth_handles: Vec<_> = (0..10)
        .map(|_| {
            let b = Arc::clone(&barrier2);
            thread::spawn(move || {
                b.wait();
                http_post(
                    addr,
                    "/api/login/auth/account?u=race_auto_hero&password=SharedAutoPass!",
                    "application/x-www-form-urlencoded",
                    b"",
                    None,
                )
                .json()
                .get("returnCode")
                .and_then(JsonValue::as_str)
                .unwrap_or("")
                .to_string()
            })
        })
        .collect();
    let auth_codes: Vec<String> = auth_handles
        .into_iter()
        .map(|h| h.join().unwrap())
        .collect();
    assert_eq!(auth_codes.iter().filter(|c| c.as_str() == "2").count(), 1);
    assert_eq!(auth_codes.iter().filter(|c| c.as_str() == "1").count(), 9);

    let wrong = http_post(
        addr,
        "/api/login/auth/account?u=race_auto_hero&password=WrongPassword!",
        "application/x-www-form-urlencoded",
        b"",
        None,
    )
    .json();
    assert_eq!(
        wrong.get("returnCode").and_then(JsonValue::as_str),
        Some("-1")
    );
}

#[test]
fn test_37_json_direct_serde_uint64_duplicate_keys_and_large_object_dedup() {
    // 1. u64 > i64::MAX roundtrip and NaN/Inf serialization to null
    let raw_nums = r#"{"u_max":18446744073709551615,"i_min":-9223372036854775808,"small":42}"#;
    let parsed = parse_json(raw_nums).unwrap();
    assert_eq!(
        parsed.get("u_max").and_then(JsonValue::as_u64),
        Some(u64::MAX)
    );
    assert_eq!(parsed.get("u_max").and_then(JsonValue::as_i64), None);
    assert_eq!(
        parsed.get("i_min").and_then(JsonValue::as_i64),
        Some(i64::MIN)
    );
    assert_eq!(
        parsed.get("small"),
        Some(&JsonValue::Number(JsonNumber::Int(42)))
    );
    assert_eq!(parsed.to_json_string(), raw_nums);

    let mut non_finite = JsonObject::new();
    non_finite.insert("nan", f64::NAN);
    non_finite.insert("inf", f64::INFINITY);
    assert_eq!(
        JsonValue::Object(non_finite).to_json_string(),
        r#"{"nan":null,"inf":null}"#
    );

    // 2. Duplicate keys in both small (<=16) and large (>16) JSON objects preserve order & last-value-wins
    let small_dup = parse_json(r#"{"a":1,"b":2,"a":99}"#).unwrap();
    assert_eq!(small_dup.to_json_string(), r#"{"a":99,"b":2}"#);

    let mut large_parts: Vec<String> = (0..40).map(|i| format!(r#""k{i}":{i}"#)).collect();
    large_parts.push(r#""k5":555"#.into());
    large_parts.push(r#""k39":3999"#.into());
    let large_raw = format!("{{{}}}", large_parts.join(","));
    let large_parsed = parse_json(&large_raw).unwrap();
    let obj = large_parsed.as_object().unwrap();
    assert_eq!(obj.len(), 40);
    assert_eq!(obj.get_i64("k5"), Some(555));
    assert_eq!(obj.get_i64("k39"), Some(3999));
}
