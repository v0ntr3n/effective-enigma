use gserver_protocol::zlib_compress;

use super::wire_codec::is_already_zlib_compressed;

#[test]
fn rfc1950_zlib_header_check_detects_compressed_blobs_in_o1() {
    let compressed = zlib_compress(b"Tam Quoc Chi GServer battle record payload");
    assert!(is_already_zlib_compressed(&compressed));
    assert!(is_already_zlib_compressed(&[
        0x78, 0x01, 0x03, 0x00, 0x00, 0x01
    ]));
    assert!(is_already_zlib_compressed(&[
        0x78, 0x9C, 0x03, 0x00, 0x00, 0x01
    ]));
    assert!(is_already_zlib_compressed(&[
        0x78, 0xDA, 0x03, 0x00, 0x00, 0x01
    ]));
    assert!(!is_already_zlib_compressed(&[
        0x78, 0x00, 0x03, 0x00, 0x00, 0x01
    ]));
    assert!(!is_already_zlib_compressed(&[0x78, 0x9C, 0x00]));
    assert!(!is_already_zlib_compressed(&[
        0x0A, 0x0B, 0x01, 0x01, 0x00, 0x00
    ]));
}
