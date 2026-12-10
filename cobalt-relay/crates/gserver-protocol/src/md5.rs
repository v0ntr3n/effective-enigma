use md5::Digest;

#[derive(Clone, Debug, Default)]
pub struct Md5 {
    inner: md5::Md5,
}

impl Md5 {
    pub fn new() -> Self {
        Self {
            inner: md5::Md5::new(),
        }
    }
    pub fn update(&mut self, data: &[u8]) {
        self.inner.update(data);
    }
    pub fn finalize(self) -> [u8; 16] {
        self.inner.finalize().into()
    }
}

pub fn md5_digest(data: &[u8]) -> [u8; 16] {
    let mut h = Md5::new();
    h.update(data);
    h.finalize()
}

pub fn md5_hex(data: &[u8]) -> String {
    const HEX: &[u8; 16] = b"0123456789abcdef";
    let mut out = String::with_capacity(32);
    for b in md5_digest(data) {
        out.push(HEX[(b >> 4) as usize] as char);
        out.push(HEX[(b & 0x0F) as usize] as char);
    }
    out
}

pub fn compute_babeltime_md5(body: &[u8]) -> [u8; 16] {
    let mut hasher = Md5::new();
    hasher.update(b"BabelTime");
    if !body.is_empty() {
        let mut scratch = [0u8; 256];
        let (mut idx, n) = (0usize, body.len());
        while idx + 1 < n {
            let count = scratch.len().min(n - 1 - idx);
            for k in 0..count {
                scratch[k] = body[idx + k + 1] ^ body[idx + k];
            }
            hasher.update(&scratch[..count]);
            idx += count;
        }
        hasher.update(&[body[n - 1] ^ ((n & 0xFF) as u8)]);
    }
    hasher.finalize()
}
