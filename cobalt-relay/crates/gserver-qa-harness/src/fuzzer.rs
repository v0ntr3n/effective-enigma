#![forbid(unsafe_code)]

use std::collections::HashMap;
use std::sync::Mutex;

use crate::amf3::{Amf3Decoder, Amf3Encoder, Amf3Value, AMF3_INT_MAX, AMF3_INT_MIN};
use crate::crypto::compute_babeltime_md5;
use crate::framing::{
    encode_client_lc_packet, encode_server_single_frame, ServerRxStreamDecoder,
    Win32ClientSimulator, CLIENT_LC_HEADER_LEN,
};
use crate::http_gateway::{route_sdk_http_request, HttpGatewayConfig, HttpGatewayMetrics};
use crate::zlib::{zlib_compress, zlib_decompress_bounded};

pub const DEFAULT_FUZZ_SEED: u64 = 0x4F4D_4733_5156_4E53;

#[derive(Debug, Clone)]
pub struct DeterministicPrng {
    s: [u64; 4],
}

impl DeterministicPrng {
    pub fn new(seed: u64) -> Self {
        let mut sm = seed;
        let mut next_sm = || {
            sm = sm.wrapping_add(0x9E37_79B9_7F4A_7C15);
            let mut z = (sm ^ (sm >> 30)).wrapping_mul(0xBF58_476D_1CE4_E5B9);
            z = (z ^ (z >> 27)).wrapping_mul(0x94D0_49BB_1331_11EB);
            z ^ (z >> 31)
        };
        Self {
            s: [next_sm(), next_sm(), next_sm(), next_sm()],
        }
    }

    pub fn next_u64(&mut self) -> u64 {
        let result = (self.s[1].wrapping_mul(5)).rotate_left(7).wrapping_mul(9);
        let t = self.s[1] << 17;
        self.s[2] ^= self.s[0];
        self.s[3] ^= self.s[1];
        self.s[1] ^= self.s[2];
        self.s[0] ^= self.s[3];
        self.s[2] ^= t;
        self.s[3] = self.s[3].rotate_left(45);
        result
    }

    pub fn next_u32(&mut self) -> u32 {
        (self.next_u64() >> 32) as u32
    }
    pub fn next_u8(&mut self) -> u8 {
        (self.next_u64() & 0xFF) as u8
    }
    pub fn gen_range(&mut self, upper: usize) -> usize {
        if upper <= 1 {
            0
        } else {
            (self.next_u64() as usize) % upper
        }
    }
    pub fn gen_bool(&mut self) -> bool {
        (self.next_u64() & 1) != 0
    }

    pub fn fill_bytes(&mut self, buf: &mut [u8]) {
        let mut i = 0;
        while i + 8 <= buf.len() {
            buf[i..i + 8].copy_from_slice(&self.next_u64().to_le_bytes());
            i += 8;
        }
        while i < buf.len() {
            buf[i] = self.next_u8();
            i += 1;
        }
    }

    pub fn gen_amf3_value(&mut self, depth: usize, max_depth: usize) -> Amf3Value {
        const POOL: &[&[u8]] = &[
            b"",
            b"err",
            b"ok",
            b"ret",
            b"callback",
            b"callbackName",
            b"token",
            b"time",
            b"user.login_2",
            b"vnsg2",
            b"\x00\xFF\xFE\x80raw_lua_binary\x00",
        ];
        const INTS: &[i64] = &[
            -268_435_457,
            AMF3_INT_MIN as i64,
            -2_097_152,
            -16_384,
            -128,
            -1,
            0,
            1,
            127,
            128,
            16_383,
            16_384,
            2_097_151,
            2_097_152,
            AMF3_INT_MAX as i64,
            268_435_456,
            1_795_500_450,
            -1_795_500_450,
        ];

        match self.gen_range(if depth >= max_depth { 8 } else { 11 }) {
            0 => Amf3Value::Undefined,
            1 => Amf3Value::Null,
            2 => Amf3Value::Bool(self.gen_bool()),
            3 => Amf3Value::from_i64_auto(if self.gen_bool() {
                INTS[self.gen_range(INTS.len())]
            } else {
                ((self.next_u32() as i32) >> 3) as i64
            }),
            4 => Amf3Value::Double(if self.gen_range(6) == 0 {
                -0.0
            } else {
                (self.next_u64() as i64 as f64) / 1024.5
            }),
            5 => {
                if self.gen_bool() {
                    Amf3Value::String(POOL[self.gen_range(POOL.len())].to_vec())
                } else {
                    let mut b = vec![0u8; self.gen_range(24)];
                    self.fill_bytes(&mut b);
                    Amf3Value::String(b)
                }
            }
            6 => Amf3Value::Date((self.next_u32() as f64) * 1000.0),
            7 => {
                let mut b = vec![0u8; self.gen_range(20)];
                self.fill_bytes(&mut b);
                Amf3Value::ByteArray(b)
            }
            8 if self.gen_range(3) == 0 => Amf3Value::empty_lua_table(),
            8 => {
                let (an, dn) = (self.gen_range(3), self.gen_range(5));
                let assoc = (0..an)
                    .map(|i| {
                        (
                            format!("k{i}_{}", self.gen_range(4)).into_bytes(),
                            self.gen_amf3_value(depth + 1, max_depth),
                        )
                    })
                    .collect();
                let dense = (0..dn)
                    .map(|_| self.gen_amf3_value(depth + 1, max_depth))
                    .collect();
                Amf3Value::Array { assoc, dense }
            }
            9 => {
                let n = self.gen_range(5);
                let dynamic_members = (0..n)
                    .map(|idx| {
                        let k = match idx {
                            0 => b"err".to_vec(),
                            1 => b"ret".to_vec(),
                            _ => format!("f{idx}").into_bytes(),
                        };
                        (k, self.gen_amf3_value(depth + 1, max_depth))
                    })
                    .collect();
                Amf3Value::Object {
                    class_name: Vec::new(),
                    dynamic: true,
                    sealed: Vec::new(),
                    dynamic_members,
                    externalizable: None,
                }
            }
            _ => {
                let n = 1 + self.gen_range(3);
                let sealed = (0..n)
                    .map(|idx| {
                        (
                            format!("s{idx}").into_bytes(),
                            self.gen_amf3_value(depth + 1, max_depth),
                        )
                    })
                    .collect();
                Amf3Value::Object {
                    class_name: b"bt.Model".to_vec(),
                    dynamic: false,
                    sealed,
                    dynamic_members: Vec::new(),
                    externalizable: None,
                }
            }
        }
    }
}

#[derive(Debug, Clone, Default)]
pub struct FuzzCampaignSummary {
    pub structured_roundtrips: usize,
    pub mutated_amf3_cases: usize,
    pub mutated_zlib_cases: usize,
    pub mutated_frame_cases: usize,
    pub mutated_http_cases: usize,
}

pub fn run_deterministic_fuzz_campaign(seed: u64, iterations: usize) -> FuzzCampaignSummary {
    let (mut rng, mut summary) = (DeterministicPrng::new(seed), FuzzCampaignSummary::default());
    let (http_cfg, http_metrics, http_sessions) = (
        HttpGatewayConfig::default(),
        HttpGatewayMetrics::default(),
        Mutex::new(HashMap::new()),
    );

    for _ in 0..iterations {
        let val = rng.gen_amf3_value(0, 4);
        let encoded = Amf3Encoder::encode(&val).expect("encode");
        let (decoded, end_pos) = Amf3Decoder::decode_at(&encoded, 0).expect("decode");
        assert_eq!(end_pos, encoded.len());
        assert_amf3_bits_eq(&val, &decoded);

        let compressed = zlib_compress(&encoded);
        assert_eq!(
            zlib_decompress_bounded(&compressed, 1024 * 1024).expect("zlib"),
            encoded
        );

        let lc_pkt = encode_client_lc_packet(&encoded, rng.gen_bool());
        let out_pkts = ServerRxStreamDecoder::new(65536, 65536)
            .push_bytes(&lc_pkt)
            .expect("lcpacket");
        assert_eq!(out_pkts.len(), 1);
        assert_amf3_bits_eq(&val, &out_pkts[0].value);
        summary.structured_roundtrips += 1;

        let mut mutated = if rng.gen_bool() {
            encoded.clone()
        } else {
            let mut raw = vec![0u8; rng.gen_range(96)];
            rng.fill_bytes(&mut raw);
            raw
        };
        if !mutated.is_empty() {
            for _ in 0..(1 + rng.gen_range(4)) {
                let idx = rng.gen_range(mutated.len());
                mutated[idx] ^= 1u8 << rng.gen_range(8);
            }
            if rng.gen_bool() {
                let t = rng.gen_range(mutated.len());
                mutated.truncate(t);
            }
        }
        let _ = Amf3Decoder::decode(&mutated);
        summary.mutated_amf3_cases += 1;

        let mut zmut = compressed;
        if !zmut.is_empty() {
            let idx = rng.gen_range(zmut.len());
            zmut[idx] = rng.next_u8();
            if rng.gen_range(4) == 0 {
                let t = rng.gen_range(zmut.len());
                zmut.truncate(t);
            }
        }
        let _ = zlib_decompress_bounded(&zmut, 4096);
        summary.mutated_zlib_cases += 1;

        let mut fmut = lc_pkt;
        if fmut.len() >= CLIENT_LC_HEADER_LEN && rng.gen_bool() {
            let body_idx = CLIENT_LC_HEADER_LEN + rng.gen_range(fmut.len() - CLIENT_LC_HEADER_LEN);
            fmut[body_idx] ^= rng.next_u8().max(1);
            let new_md5 = compute_babeltime_md5(&fmut[CLIENT_LC_HEADER_LEN..]);
            fmut[8..24].copy_from_slice(&new_md5);
        } else if !fmut.is_empty() {
            let idx = rng.gen_range(fmut.len());
            fmut[idx] ^= rng.next_u8();
        }
        let _ = ServerRxStreamDecoder::new(8192, 8192).push_bytes(&fmut);

        if let Ok(mut srv_frame) = encode_server_single_frame(&val, rng.gen_bool()) {
            if !srv_frame.is_empty() {
                let idx = rng.gen_range(srv_frame.len());
                srv_frame[idx] ^= rng.next_u8();
            }
            let _ = Win32ClientSimulator::new().receive_server_bytes(&srv_frame, 1_795_500_450);
        }
        summary.mutated_frame_cases += 1;

        let mut qbytes = vec![0u8; rng.gen_range(64)];
        rng.fill_bytes(&mut qbytes);
        let noisy_q: String = qbytes
            .iter()
            .map(|&b| match b % 8 {
                0 => '&',
                1 => '=',
                2 => '%',
                3 => '?',
                _ => (b'a' + (b % 26)) as char,
            })
            .collect();
        let (status, _, body) = route_sdk_http_request(
            &format!("/phone/gethash/?&{noisy_q}"),
            Some("PHPSESSID=fuzz;;="),
            &http_cfg,
            &http_metrics,
            &http_sessions,
        );
        assert_eq!(status, 200);
        assert!(body.starts_with('{'));
        summary.mutated_http_cases += 1;
    }
    summary
}

pub fn assert_amf3_bits_eq(a: &Amf3Value, b: &Amf3Value) {
    let check_pairs = |pa: &[(Vec<u8>, Amf3Value)], pb: &[(Vec<u8>, Amf3Value)]| {
        assert_eq!(pa.len(), pb.len());
        for ((ka, va), (kb, vb)) in pa.iter().zip(pb.iter()) {
            assert_eq!(ka, kb);
            assert_amf3_bits_eq(va, vb);
        }
    };
    match (a, b) {
        (Amf3Value::Double(da), Amf3Value::Double(db))
        | (Amf3Value::Date(da), Amf3Value::Date(db)) => assert_eq!(da.to_bits(), db.to_bits()),
        (
            Amf3Value::Array {
                assoc: aa,
                dense: da,
            },
            Amf3Value::Array {
                assoc: ab,
                dense: db,
            },
        ) => {
            check_pairs(aa, ab);
            assert_eq!(da.len(), db.len());
            for (va, vb) in da.iter().zip(db.iter()) {
                assert_amf3_bits_eq(va, vb);
            }
        }
        (
            Amf3Value::Object {
                class_name: ca,
                dynamic: dyna,
                sealed: sa,
                dynamic_members: dma,
                externalizable: ea,
            },
            Amf3Value::Object {
                class_name: cb,
                dynamic: dynb,
                sealed: sb,
                dynamic_members: dmb,
                externalizable: eb,
            },
        ) => {
            assert_eq!((ca, dyna), (cb, dynb));
            check_pairs(sa, sb);
            check_pairs(dma, dmb);
            match (ea, eb) {
                (Some(va), Some(vb)) => assert_amf3_bits_eq(va, vb),
                (None, None) => {}
                _ => panic!("externalizable mismatch"),
            }
        }
        _ => assert_eq!(a, b),
    }
}
