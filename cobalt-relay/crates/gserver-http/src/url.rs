//! RFC 3986 URL percent-encoder/decoder, query parser, path normalizer, and Cookie parser.

use std::collections::BTreeMap;

pub fn percent_encode(input: &str) -> String {
    const HEX: &[u8; 16] = b"0123456789ABCDEF";
    let mut out = String::with_capacity(input.len());
    for &b in input.as_bytes() {
        if b.is_ascii_alphanumeric() || matches!(b, b'-' | b'_' | b'.' | b'~') {
            out.push(b as char);
        } else {
            out.push('%');
            out.push(HEX[(b >> 4) as usize] as char);
            out.push(HEX[(b & 0x0F) as usize] as char);
        }
    }
    out
}

fn hex_val(b: u8) -> Option<u8> {
    match b {
        b'0'..=b'9' => Some(b - b'0'),
        b'a'..=b'f' => Some(b - b'a' + 10),
        b'A'..=b'F' => Some(b - b'A' + 10),
        _ => None,
    }
}

pub fn percent_decode_bytes(input: &str, plus_as_space: bool) -> Vec<u8> {
    let bytes = input.as_bytes();
    let (mut out, mut i) = (Vec::with_capacity(bytes.len()), 0);
    while i < bytes.len() {
        match bytes[i] {
            b'+' if plus_as_space => {
                out.push(b' ');
                i += 1;
            }
            b'%' if i + 2 < bytes.len() => {
                if let (Some(hi), Some(lo)) = (hex_val(bytes[i + 1]), hex_val(bytes[i + 2])) {
                    out.push((hi << 4) | lo);
                    i += 3;
                } else {
                    out.push(b'%');
                    i += 1;
                }
            }
            b => {
                out.push(b);
                i += 1;
            }
        }
    }
    out
}

fn decode_to_string(input: &str, plus_as_space: bool) -> String {
    if !input
        .as_bytes()
        .iter()
        .any(|&b| b == b'%' || (plus_as_space && b == b'+'))
    {
        return input.to_owned();
    }
    String::from_utf8(percent_decode_bytes(input, plus_as_space))
        .unwrap_or_else(|e| String::from_utf8_lossy(e.as_bytes()).into_owned())
}

pub fn percent_decode(input: &str) -> String {
    decode_to_string(input, false)
}

pub fn form_decode(input: &str) -> String {
    decode_to_string(input, true)
}

pub fn split_request_target(target: &str) -> (String, String) {
    let stripped: String;
    let s = if let Some(rest) = target
        .strip_prefix("http://")
        .or_else(|| target.strip_prefix("https://"))
    {
        stripped = match (rest.find('/'), rest.find('?')) {
            (Some(sl), Some(q)) if sl < q => rest[sl..].to_string(),
            (_, Some(q)) => format!("/{}", &rest[q..]),
            (Some(sl), None) => rest[sl..].to_string(),
            (None, None) => "/".to_string(),
        };
        stripped.as_str()
    } else {
        target
    };
    let no_frag = s.split('#').next().unwrap_or(s);
    let (raw_path, raw_query) = no_frag.split_once('?').unwrap_or((no_frag, ""));
    (normalize_path(raw_path), raw_query.to_string())
}

pub fn normalize_path(raw_path: &str) -> String {
    let decoded = percent_decode(raw_path);
    let mut out = String::from("/");
    for seg in decoded.split('/').filter(|s| !s.is_empty() && *s != ".") {
        if out.len() > 1 {
            out.push('/');
        }
        out.push_str(seg);
    }
    out
}

pub fn parse_query_params(raw_query: &str) -> BTreeMap<String, String> {
    let q = raw_query.strip_prefix('?').unwrap_or(raw_query);
    if q.is_empty() {
        return BTreeMap::new();
    }
    q.split('&')
        .filter(|p| !p.is_empty())
        .map(|part| match part.split_once('=') {
            Some((k, v)) => (form_decode(k), form_decode(v)),
            None => (form_decode(part), String::new()),
        })
        .collect()
}

pub fn parse_cookie_header(header_val: &str) -> BTreeMap<String, String> {
    header_val
        .split(';')
        .filter_map(|pair| {
            let (name, mut val) = pair.trim().split_once('=')?;
            let name = name.trim();
            val = val.trim();
            if val.len() >= 2 && val.starts_with('"') && val.ends_with('"') {
                val = &val[1..val.len() - 1];
            }
            (!name.is_empty()).then(|| (name.to_string(), val.to_string()))
        })
        .collect()
}
