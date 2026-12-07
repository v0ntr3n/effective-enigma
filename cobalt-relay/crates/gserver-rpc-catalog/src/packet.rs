use std::fmt;

pub const CLIENT_HEADER_LEN: usize = 24;
pub const SERVER_HEADER_LEN: usize = 8;
pub const BABELTIME_MAGIC_SALT: &[u8; 9] = b"BabelTime";

const MD5_S: [u32; 64] = [
    7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22,
    5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20,
    4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23,
    6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21,
];

const MD5_K: [u32; 64] = [
    0xd76aa478, 0xe8c7b756, 0x242070db, 0xc1bdceee, 0xf57c0faf, 0x4787c62a, 0xa8304613, 0xfd469501,
    0x698098d8, 0x8b44f7af, 0xffff5bb1, 0x895cd7be, 0x6b901122, 0xfd987193, 0xa679438e, 0x49b40821,
    0xf61e2562, 0xc040b340, 0x265e5a51, 0xe9b6c7aa, 0xd62f105d, 0x02441453, 0xd8a1e681, 0xe7d3fbc8,
    0x21e1cde6, 0xc33707d6, 0xf4d50d87, 0x455a14ed, 0xa9e3e905, 0xfcefa3f8, 0x676f02d9, 0x8d2a4c8a,
    0xfffa3942, 0x8771f681, 0x6d9d6122, 0xfde5380c, 0xa4beea44, 0x4bdecfa9, 0xf6bb4b60, 0xbebfbc70,
    0x289b7ec6, 0xeaa127fa, 0xd4ef3085, 0x04881d05, 0xd9d4d039, 0xe6db99e5, 0x1fa27cf8, 0xc4ac5665,
    0xf4292244, 0x432aff97, 0xab9423a7, 0xfc93a039, 0x655b59c3, 0x8f0ccc92, 0xffeff47d, 0x85845dd1,
    0x6fa87e4f, 0xfe2ce6e0, 0xa3014314, 0x4e0811a1, 0xf7537e82, 0xbd3af235, 0x2ad7d2bb, 0xeb86d391,
];

pub fn md5(input: &[u8]) -> [u8; 16] {
    let (mut a0, mut b0, mut c0, mut d0) = (0x6745_2301u32, 0xefcd_ab89u32, 0x98ba_dcfeu32, 0x1032_5476u32);
    let bit_len = (input.len() as u64).wrapping_mul(8);
    let mut msg = Vec::with_capacity(input.len() + 72);
    msg.extend_from_slice(input);
    msg.push(0x80);
    msg.resize(msg.len() + (120 - msg.len() % 64) % 64, 0);
    msg.extend_from_slice(&bit_len.to_le_bytes());

    for chunk in msg.as_chunks::<64>().0 {
        let mut m = [0u32; 16];
        for (i, w) in m.iter_mut().enumerate() {
            *w = u32::from_le_bytes(chunk[i * 4..i * 4 + 4].try_into().unwrap());
        }
        let (mut a, mut b, mut c, mut d) = (a0, b0, c0, d0);
        for i in 0..64 {
            let (f, g) = match i / 16 {
                0 => ((b & c) | (!b & d), i),
                1 => ((d & b) | (!d & c), (5 * i + 1) % 16),
                2 => (b ^ c ^ d, (3 * i + 5) % 16),
                _ => (c ^ (b | !d), (7 * i) % 16),
            };
            let next_b = b.wrapping_add(a.wrapping_add(f).wrapping_add(MD5_K[i]).wrapping_add(m[g]).rotate_left(MD5_S[i]));
            (a, d, c, b) = (d, c, b, next_b);
        }
        a0 = a0.wrapping_add(a);
        b0 = b0.wrapping_add(b);
        c0 = c0.wrapping_add(c);
        d0 = d0.wrapping_add(d);
    }

    let mut out = [0u8; 16];
    for (i, w) in [a0, b0, c0, d0].into_iter().enumerate() {
        out[i * 4..i * 4 + 4].copy_from_slice(&w.to_le_bytes());
    }
    out
}

pub fn babeltime_body_checksum(body: &[u8]) -> [u8; 16] {
    let mut scratch = Vec::with_capacity(BABELTIME_MAGIC_SALT.len() + body.len());
    scratch.extend_from_slice(BABELTIME_MAGIC_SALT);
    if !body.is_empty() {
        for i in 0..(body.len() - 1) {
            scratch.push(body[i + 1] ^ body[i]);
        }
        scratch.push(body[body.len() - 1] ^ ((body.len() & 0xFF) as u8));
    }
    md5(&scratch)
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum PacketError {
    IncompleteHeader { needed: usize, available: usize },
    IncompleteBody { needed: usize, available: usize },
    InvalidFlags([u8; 4]),
    ChecksumMismatch { expected: [u8; 16], actual: [u8; 16] },
}

impl fmt::Display for PacketError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::IncompleteHeader { needed, available } => write!(f, "incomplete packet header: need {needed} bytes, have {available}"),
            Self::IncompleteBody { needed, available } => write!(f, "incomplete packet body: need {needed} bytes, have {available}"),
            Self::InvalidFlags(fl) => write!(f, "invalid LCPacket flags {fl:?}"),
            Self::ChecksumMismatch { .. } => write!(f, "LCPacket BabelTime MD5 checksum mismatch"),
        }
    }
}

impl std::error::Error for PacketError {}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ClientFrame {
    pub zipped: bool,
    pub body: Vec<u8>,
}

impl ClientFrame {
    pub fn uncompressed(body: Vec<u8>) -> Self { Self { zipped: false, body } }

    pub fn encode(&self) -> Vec<u8> {
        let mut out = Vec::with_capacity(CLIENT_HEADER_LEN + self.body.len());
        out.extend_from_slice(&(self.body.len() as u32).to_be_bytes());
        out.extend_from_slice(&[u8::from(self.zipped), 1, 1, 1]);
        out.extend_from_slice(&babeltime_body_checksum(&self.body));
        out.extend_from_slice(&self.body);
        out
    }

    pub fn decode(stream: &[u8]) -> Result<(Self, usize), PacketError> {
        if stream.len() < CLIENT_HEADER_LEN {
            return Err(PacketError::IncompleteHeader { needed: CLIENT_HEADER_LEN, available: stream.len() });
        }
        let body_len = u32::from_be_bytes(stream[0..4].try_into().unwrap()) as usize;
        let flags: [u8; 4] = stream[4..8].try_into().unwrap();
        if flags[0] > 1 || flags[1..4] != [1, 1, 1] {
            return Err(PacketError::InvalidFlags(flags));
        }
        let total = CLIENT_HEADER_LEN + body_len;
        if stream.len() < total {
            return Err(PacketError::IncompleteBody { needed: total, available: stream.len() });
        }
        let actual: [u8; 16] = stream[8..24].try_into().unwrap();
        let body = stream[24..total].to_vec();
        let expected = babeltime_body_checksum(&body);
        if actual != expected {
            return Err(PacketError::ChecksumMismatch { expected, actual });
        }
        Ok((Self { zipped: flags[0] == 1, body }, total))
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ServerFrame {
    pub zipped: bool,
    pub multi: bool,
    pub body: Vec<u8>,
}

impl ServerFrame {
    pub fn single_uncompressed(body: Vec<u8>) -> Self { Self { zipped: false, multi: false, body } }

    pub fn encode(&self) -> Vec<u8> {
        let mut out = Vec::with_capacity(SERVER_HEADER_LEN + self.body.len());
        out.extend_from_slice(&(self.body.len() as u32).to_be_bytes());
        out.extend_from_slice(&[0, u8::from(self.zipped), u8::from(self.multi), 0]);
        out.extend_from_slice(&self.body);
        out
    }

    pub fn decode(stream: &[u8]) -> Result<(Self, usize), PacketError> {
        if stream.len() < SERVER_HEADER_LEN {
            return Err(PacketError::IncompleteHeader { needed: SERVER_HEADER_LEN, available: stream.len() });
        }
        let total = SERVER_HEADER_LEN + u32::from_be_bytes(stream[0..4].try_into().unwrap()) as usize;
        if stream.len() < total {
            return Err(PacketError::IncompleteBody { needed: total, available: stream.len() });
        }
        Ok((Self { zipped: stream[5] != 0, multi: stream[6] != 0, body: stream[SERVER_HEADER_LEN..total].to_vec() }, total))
    }
}
