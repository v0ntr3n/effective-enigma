#![no_main]

use gserver_protocol::amf3::{decode_from, encode, DecodeConfig};
use gserver_protocol::frame::{C2sFrameMode, ClientRxDecoder, ServerRxDecoder};
use gserver_protocol::rpc::decode_s2c_frame_batch;
use libfuzzer_sys::fuzz_target;

/// Bounded decode config to ensure hostile inputs targeting the 3 AMF3 reference
/// tables (String, Object, Traits) or oversized length prefixes can never trigger
/// panics or OOMs.
const FUZZ_DECODE_CONFIG: DecodeConfig = DecodeConfig {
    max_depth: 32,
    max_bytes_len: 64 * 1024,
    max_collection_len: 4096,
    strict_utf8: false,
};

const FUZZ_MAX_BODY_LEN: u32 = 64 * 1024;
const FUZZ_MAX_DECOMPRESSED_LEN: usize = 128 * 1024;

fuzz_target!(|data: &[u8]| {
    // 1. Raw AMF3 decode (non-strict UTF-8 and strict UTF-8) targeting all 3 ref tables:
    //    - String table (0x06 / keys / class names)
    //    - Object table (0x07, 0x08, 0x09, 0x0A, 0x0B, 0x0C)
    //    - Traits table (0x0A trait-ref vs inline traits)
    if let Ok((val, consumed)) = decode_from(data, 0, FUZZ_DECODE_CONFIG) {
        assert!(consumed <= data.len());
        // Re-encoding any successfully decoded value must never panic
        let _ = encode(&val);
    }

    let strict_cfg = DecodeConfig {
        strict_utf8: true,
        ..FUZZ_DECODE_CONFIG
    };
    let _ = decode_from(data, 0, strict_cfg);

    // 2. Streaming C2S frame parser (Auto, LcPacket24, Raw4Byte) with chunked feeds
    for mode in [
        C2sFrameMode::Auto,
        C2sFrameMode::LcPacket24,
        C2sFrameMode::Raw4Byte,
    ] {
        let mut c2s = ClientRxDecoder::new(mode)
            .with_limits(FUZZ_MAX_BODY_LEN, FUZZ_MAX_DECOMPRESSED_LEN);
        // Split input into two halves to exercise partial header/body buffering
        let mid = data.len() / 2;
        c2s.feed(&data[..mid]);
        let _ = c2s.parser_state();
        let _ = c2s.next_frame();
        c2s.feed(&data[mid..]);
        if let Ok(frames) = c2s.decode_all() {
            for frame in frames {
                let _ = decode_from(&frame.amf3_payload, 0, FUZZ_DECODE_CONFIG);
            }
        }
    }

    // 3. Streaming S2C frame parser + multi-batch RPC envelope decoder
    let mut s2c = ServerRxDecoder::new()
        .with_limits(FUZZ_MAX_BODY_LEN, FUZZ_MAX_DECOMPRESSED_LEN);
    s2c.feed(data);
    if let Ok(frames) = s2c.decode_all() {
        for frame in frames {
            let _ = decode_from(&frame.payload, 0, FUZZ_DECODE_CONFIG);
            let _ = decode_s2c_frame_batch(&frame);
        }
    }
});
