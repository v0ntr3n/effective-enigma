#![forbid(unsafe_code)]

use std::fmt;

const ADLER_MOD: u32 = 65521;
const LENGTH_BASE: [u16; 29] = [3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258];
const LENGTH_EXTRA: [u8; 29] = [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0];
const DIST_BASE: [u16; 30] = [1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33, 49, 65, 97, 129, 193, 257, 385, 513, 769, 1025, 1537, 2049, 3073, 4097, 6145, 8193, 12289, 16385, 24577];
const DIST_EXTRA: [u8; 30] = [0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13];
const CL_ORDER: [usize; 19] = [16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15];

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ZlibError {
    TruncatedHeader,
    InvalidCompressionMethod(u8),
    InvalidWindowSize(u8),
    HeaderChecksumFailed,
    PresetDictUnsupported,
    UnexpectedEof,
    ReservedBlockType,
    StoredLengthComplementMismatch,
    InvalidHuffmanTree,
    InvalidSymbol,
    InvalidDistanceCode(u16),
    DistanceBeforeStart { dist: usize, available: usize },
    OutputLimitExceeded { limit: usize },
    Adler32Mismatch { expected: u32, actual: u32 },
}

impl fmt::Display for ZlibError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::TruncatedHeader => write!(f, "zlib stream shorter than 6-byte header+trailer"),
            Self::InvalidCompressionMethod(cm) => write!(f, "invalid zlib CM={cm} (expected 8)"),
            Self::InvalidWindowSize(ci) => write!(f, "invalid zlib CINFO={ci} (expected <= 7)"),
            Self::HeaderChecksumFailed => write!(f, "zlib CMF/FLG FCHECK modulo-31 failed"),
            Self::PresetDictUnsupported => write!(f, "zlib FDICT preset dictionary unsupported"),
            Self::UnexpectedEof => write!(f, "unexpected EOF in DEFLATE bitstream"),
            Self::ReservedBlockType => write!(f, "reserved DEFLATE block type BTYPE=11"),
            Self::StoredLengthComplementMismatch => write!(f, "stored block LEN != !NLEN"),
            Self::InvalidHuffmanTree => write!(f, "invalid or oversubscribed Huffman code lengths"),
            Self::InvalidSymbol => write!(f, "unassigned Huffman code encountered"),
            Self::InvalidDistanceCode(code) => write!(f, "reserved DEFLATE distance code {code}"),
            Self::DistanceBeforeStart { dist, available } => write!(f, "LZ77 back-reference distance {dist} exceeds output length {available}"),
            Self::OutputLimitExceeded { limit } => write!(f, "decompressed output exceeds limit {limit} bytes"),
            Self::Adler32Mismatch { expected, actual } => write!(f, "zlib Adler-32 mismatch: expected 0x{expected:08x}, computed 0x{actual:08x}"),
        }
    }
}

pub fn adler32(data: &[u8]) -> u32 {
    let (mut s1, mut s2) = (1u32, 0u32);
    for chunk in data.chunks(5552) {
        for &b in chunk {
            s1 += b as u32;
            s2 += s1;
        }
        s1 %= ADLER_MOD;
        s2 %= ADLER_MOD;
    }
    (s2 << 16) | s1
}

struct HuffmanTable {
    max_bits: u8,
    counts: [u16; 16],
    symbols: Vec<u16>,
    offsets: [u16; 16],
}

impl HuffmanTable {
    fn from_lengths(lengths: &[u8]) -> Result<Self, ZlibError> {
        let (mut counts, mut max_bits) = ([0u16; 16], 0u8);
        for &len in lengths {
            if len > 15 {
                return Err(ZlibError::InvalidHuffmanTree);
            }
            if len > 0 {
                counts[len as usize] += 1;
                max_bits = max_bits.max(len);
            }
        }
        if max_bits > 0 {
            let mut left = 1i32;
            for &cnt in counts.iter().skip(1) {
                left = (left << 1) - i32::from(cnt);
                if left < 0 {
                    return Err(ZlibError::InvalidHuffmanTree);
                }
            }
        }
        let (mut offsets, mut total) = ([0u16; 16], 0u16);
        for bits in 1..=15 {
            offsets[bits] = total;
            total += counts[bits];
        }
        let (mut next_slot, mut symbols) = (offsets, vec![0u16; total as usize]);
        for (sym, &len) in lengths.iter().enumerate() {
            if len > 0 {
                symbols[next_slot[len as usize] as usize] = sym as u16;
                next_slot[len as usize] += 1;
            }
        }
        Ok(Self { max_bits, counts, symbols, offsets })
    }

    fn fixed_lit_len() -> Self {
        let mut l = [0u8; 288];
        l[0..144].fill(8);
        l[144..256].fill(9);
        l[256..280].fill(7);
        l[280..288].fill(8);
        Self::from_lengths(&l).unwrap()
    }

    fn fixed_dist() -> Self { Self::from_lengths(&[5u8; 32]).unwrap() }
}

struct BitReader<'a> {
    data: &'a [u8],
    pos: usize,
    bit_buf: u64,
    bit_count: u8,
}

impl<'a> BitReader<'a> {
    fn read_bits(&mut self, count: u8) -> Result<u32, ZlibError> {
        if count == 0 {
            return Ok(0);
        }
        while self.bit_count < count {
            let &b = self.data.get(self.pos).ok_or(ZlibError::UnexpectedEof)?;
            self.bit_buf |= (b as u64) << self.bit_count;
            self.pos += 1;
            self.bit_count += 8;
        }
        let val = (self.bit_buf & ((1u64 << count) - 1)) as u32;
        self.bit_buf >>= count;
        self.bit_count -= count;
        Ok(val)
    }

    fn read_aligned_bytes(&mut self, len: usize) -> Result<&'a [u8], ZlibError> {
        let drop_bits = self.bit_count & 7;
        self.bit_buf >>= drop_bits;
        self.bit_count -= drop_bits;
        self.pos -= (self.bit_count / 8) as usize;
        self.bit_buf = 0;
        self.bit_count = 0;
        if self.pos.saturating_add(len) > self.data.len() {
            return Err(ZlibError::UnexpectedEof);
        }
        let s = &self.data[self.pos..self.pos + len];
        self.pos += len;
        Ok(s)
    }

    fn decode_huffman(&mut self, table: &HuffmanTable) -> Result<u16, ZlibError> {
        if table.max_bits == 0 {
            return Err(ZlibError::InvalidSymbol);
        }
        let (mut code, mut first) = (0i32, 0i32);
        for len in 1..=(table.max_bits as usize) {
            code |= self.read_bits(1)? as i32;
            let count = table.counts[len] as i32;
            if code - count < first {
                return Ok(table.symbols[(table.offsets[len] as i32 + (code - first)) as usize]);
            }
            first = (first + count) << 1;
            code <<= 1;
        }
        Err(ZlibError::InvalidSymbol)
    }
}

pub fn zlib_decompress_bounded(input: &[u8], max_output: usize) -> Result<Vec<u8>, ZlibError> {
    if input.len() < 6 {
        return Err(ZlibError::TruncatedHeader);
    }
    let (cmf, flg) = (input[0], input[1]);
    if (cmf & 0x0F) != 8 {
        return Err(ZlibError::InvalidCompressionMethod(cmf & 0x0F));
    }
    if (cmf >> 4) > 7 {
        return Err(ZlibError::InvalidWindowSize(cmf >> 4));
    }
    if (((cmf as u16) << 8) | (flg as u16)) % 31 != 0 {
        return Err(ZlibError::HeaderChecksumFailed);
    }
    if (flg & 0x20) != 0 {
        return Err(ZlibError::PresetDictUnsupported);
    }

    let mut reader = BitReader { data: input, pos: 2, bit_buf: 0, bit_count: 0 };
    let mut out = Vec::with_capacity(input.len().saturating_mul(2).min(max_output).min(65536));

    loop {
        let bfinal = reader.read_bits(1)?;
        match reader.read_bits(2)? {
            0 => {
                let hdr = reader.read_aligned_bytes(4)?;
                let (len, nlen) = (u16::from_le_bytes([hdr[0], hdr[1]]), u16::from_le_bytes([hdr[2], hdr[3]]));
                if len != !nlen {
                    return Err(ZlibError::StoredLengthComplementMismatch);
                }
                if out.len().saturating_add(len as usize) > max_output {
                    return Err(ZlibError::OutputLimitExceeded { limit: max_output });
                }
                out.extend_from_slice(reader.read_aligned_bytes(len as usize)?);
            }
            1 => inflate_huffman_block(&mut reader, &HuffmanTable::fixed_lit_len(), &HuffmanTable::fixed_dist(), &mut out, max_output)?,
            2 => {
                let (hlit, hdist, hclen) = (reader.read_bits(5)? as usize + 257, reader.read_bits(5)? as usize + 1, reader.read_bits(4)? as usize + 4);
                if hlit > 286 || hdist > 30 {
                    return Err(ZlibError::InvalidHuffmanTree);
                }
                let mut cl_lengths = [0u8; 19];
                for i in 0..hclen {
                    cl_lengths[CL_ORDER[i]] = reader.read_bits(3)? as u8;
                }
                let cl_table = HuffmanTable::from_lengths(&cl_lengths)?;
                let total_codes = hlit + hdist;
                let mut lengths = Vec::with_capacity(total_codes);
                while lengths.len() < total_codes {
                    match reader.decode_huffman(&cl_table)? {
                        sym @ 0..=15 => lengths.push(sym as u8),
                        sym @ (16..=18) => {
                            let (val, rep) = match sym {
                                16 => (*lengths.last().ok_or(ZlibError::InvalidHuffmanTree)?, reader.read_bits(2)? as usize + 3),
                                17 => (0, reader.read_bits(3)? as usize + 3),
                                _ => (0, reader.read_bits(7)? as usize + 11),
                            };
                            if lengths.len() + rep > total_codes {
                                return Err(ZlibError::InvalidHuffmanTree);
                            }
                            lengths.resize(lengths.len() + rep, val);
                        }
                        _ => return Err(ZlibError::InvalidHuffmanTree),
                    }
                }
                if lengths[256] == 0 {
                    return Err(ZlibError::InvalidHuffmanTree);
                }
                inflate_huffman_block(&mut reader, &HuffmanTable::from_lengths(&lengths[..hlit])?, &HuffmanTable::from_lengths(&lengths[hlit..])?, &mut out, max_output)?;
            }
            _ => return Err(ZlibError::ReservedBlockType),
        }
        if bfinal == 1 {
            break;
        }
    }

    let expected = u32::from_be_bytes(reader.read_aligned_bytes(4)?.try_into().unwrap());
    let actual = adler32(&out);
    if expected != actual {
        return Err(ZlibError::Adler32Mismatch { expected, actual });
    }
    Ok(out)
}

fn inflate_huffman_block(reader: &mut BitReader<'_>, lit_table: &HuffmanTable, dist_table: &HuffmanTable, out: &mut Vec<u8>, max_output: usize) -> Result<(), ZlibError> {
    loop {
        let sym = reader.decode_huffman(lit_table)?;
        if sym < 256 {
            if out.len() >= max_output {
                return Err(ZlibError::OutputLimitExceeded { limit: max_output });
            }
            out.push(sym as u8);
        } else if sym == 256 {
            return Ok(());
        } else if sym <= 285 {
            let l_idx = (sym - 257) as usize;
            let match_len = (LENGTH_BASE[l_idx] as usize) + (reader.read_bits(LENGTH_EXTRA[l_idx])? as usize);
            let dist_sym = reader.decode_huffman(dist_table)?;
            if dist_sym >= 30 {
                return Err(ZlibError::InvalidDistanceCode(dist_sym));
            }
            let d_idx = dist_sym as usize;
            let dist = (DIST_BASE[d_idx] as usize) + (reader.read_bits(DIST_EXTRA[d_idx])? as usize);
            if dist == 0 || dist > out.len() {
                return Err(ZlibError::DistanceBeforeStart { dist, available: out.len() });
            }
            if out.len().saturating_add(match_len) > max_output {
                return Err(ZlibError::OutputLimitExceeded { limit: max_output });
            }
            let start = out.len() - dist;
            if dist >= match_len {
                out.extend_from_within(start..start + match_len);
            } else {
                for i in 0..match_len {
                    out.push(out[start + i]);
                }
            }
        } else {
            return Err(ZlibError::InvalidSymbol);
        }
    }
}

struct BitWriter {
    out: Vec<u8>,
    bit_buf: u64,
    bit_count: u8,
}

impl BitWriter {
    fn with_capacity(cap: usize) -> Self { Self { out: Vec::with_capacity(cap), bit_buf: 0, bit_count: 0 } }
    fn write_bits(&mut self, val: u32, count: u8) {
        if count == 0 {
            return;
        }
        self.bit_buf |= ((val as u64) & ((1u64 << count) - 1)) << self.bit_count;
        self.bit_count += count;
        while self.bit_count >= 8 {
            self.out.push((self.bit_buf & 0xFF) as u8);
            self.bit_buf >>= 8;
            self.bit_count -= 8;
        }
    }
    fn write_huffman_msb(&mut self, code: u16, bits: u8) {
        self.write_bits((code.reverse_bits() >> (16 - bits)) as u32, bits);
    }
    fn flush_align(&mut self) {
        if self.bit_count > 0 {
            self.out.push((self.bit_buf & 0xFF) as u8);
            self.bit_buf = 0;
            self.bit_count = 0;
        }
    }
}

fn write_fixed_sym(bw: &mut BitWriter, sym: u16) {
    match sym {
        0..=143 => bw.write_huffman_msb(0x30 + sym, 8),
        144..=255 => bw.write_huffman_msb(0x190 + (sym - 144), 9),
        256..=279 => bw.write_huffman_msb(sym - 256, 7),
        280..=287 => bw.write_huffman_msb(0xC0 + (sym - 280), 8),
        _ => unreachable!(),
    }
}

fn encode_len_dist(bw: &mut BitWriter, match_len: usize, dist: usize) {
    let l_idx = (0..LENGTH_BASE.len()).rev().find(|&i| match_len >= LENGTH_BASE[i] as usize).unwrap_or(0);
    write_fixed_sym(bw, 257 + l_idx as u16);
    bw.write_bits((match_len - LENGTH_BASE[l_idx] as usize) as u32, LENGTH_EXTRA[l_idx]);

    let d_idx = (0..DIST_BASE.len()).rev().find(|&i| dist >= DIST_BASE[i] as usize).unwrap_or(0);
    bw.write_huffman_msb(d_idx as u16, 5);
    bw.write_bits((dist - DIST_BASE[d_idx] as usize) as u32, DIST_EXTRA[d_idx]);
}

pub fn zlib_compress(input: &[u8]) -> Vec<u8> {
    let mut bw = BitWriter::with_capacity(input.len() + 16);
    bw.out.extend_from_slice(&[0x78, 0x9C]);
    bw.write_bits(0b011, 3); // BFINAL=1, BTYPE=01

    const HASH_SIZE: usize = 1 << 13;
    let mut head = vec![usize::MAX; HASH_SIZE];
    let mut prev = vec![usize::MAX; 32768];
    let hash3 = |b: &[u8]| ((((b[0] as usize) << 10) ^ ((b[1] as usize) << 5) ^ (b[2] as usize)).wrapping_mul(2654435761)) & (HASH_SIZE - 1);

    let mut pos = 0usize;
    while pos < input.len() {
        let (mut best_len, mut best_dist) = (0usize, 0usize);
        if pos + 3 <= input.len() {
            let h = hash3(&input[pos..pos + 3]);
            let mut cand = head[h];
            prev[pos & 32767] = cand;
            head[h] = pos;
            let max_len = (input.len() - pos).min(258);
            let mut steps = 0usize;
            while cand != usize::MAX && steps < 24 {
                let dist = pos - cand;
                if dist == 0 || dist > 32768 {
                    break;
                }
                if input[cand + best_len.min(max_len - 1)] == input[pos + best_len.min(max_len - 1)]
                    && input[cand..cand + 3] == input[pos..pos + 3]
                {
                    let mlen = 3 + input[cand + 3..cand + max_len].iter().zip(&input[pos + 3..pos + max_len]).take_while(|(a, b)| a == b).count();
                    if mlen > best_len {
                        (best_len, best_dist) = (mlen, dist);
                        if best_len == 258 {
                            break;
                        }
                    }
                }
                let next_cand = prev[cand & 32767];
                if next_cand >= cand {
                    break;
                }
                cand = next_cand;
                steps += 1;
            }
        }

        if best_len >= 3 {
            encode_len_dist(&mut bw, best_len, best_dist);
            for p in (pos + 1)..(pos + best_len) {
                if p + 3 <= input.len() {
                    let h = hash3(&input[p..p + 3]);
                    prev[p & 32767] = head[h];
                    head[h] = p;
                }
            }
            pos += best_len;
        } else {
            write_fixed_sym(&mut bw, input[pos] as u16);
            pos += 1;
        }
    }

    write_fixed_sym(&mut bw, 256);
    bw.flush_align();
    bw.out.extend_from_slice(&adler32(input).to_be_bytes());
    bw.out
}

pub fn craft_zlib_zero_bomb(target_zeros: usize) -> Vec<u8> {
    if target_zeros == 0 {
        return zlib_compress(&[]);
    }
    let mut bw = BitWriter::with_capacity(target_zeros / 128 + 32);
    bw.out.extend_from_slice(&[0x78, 0x9C]);
    bw.write_bits(0b011, 3);
    write_fixed_sym(&mut bw, 0);
    let mut rem = target_zeros - 1;
    while rem >= 258 {
        write_fixed_sym(&mut bw, 285);
        bw.write_huffman_msb(0, 5);
        rem -= 258;
    }
    if rem >= 3 {
        encode_len_dist(&mut bw, rem, 1);
    } else {
        for _ in 0..rem {
            write_fixed_sym(&mut bw, 0);
        }
    }
    write_fixed_sym(&mut bw, 256);
    bw.flush_align();
    let checksum = ((((target_zeros as u64) % (ADLER_MOD as u64)) as u32) << 16) | 1;
    bw.out.extend_from_slice(&checksum.to_be_bytes());
    bw.out
}
