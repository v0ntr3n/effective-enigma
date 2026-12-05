//! Kestrel Asset Packer (`KPAK100`):
//! - Encodes 4x4-aligned PNG textures (>= 16x16) to GPU-native BC7 DX10 `.dds` via Intel ISPC AVX2.
//! - Deduplicates identical payloads by SHA-256 across the entire archive.
//! - Compresses entries with Zstd (storing already-compressed audio/video raw when Zstd doesn't help).
//! - Emits a single memory-mappable `.pak` file with a 64-byte header + O(1) FNV-1a open-addressed hash table.

use std::collections::HashMap;
use std::env;
use std::fs::{self, File};
use std::io::{BufWriter, Write};
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicU64, AtomicUsize, Ordering};
use std::time::Instant;

use image::GenericImageView;
use intel_tex_2::bc7;
use rayon::prelude::*;
use sha2::{Digest, Sha256};

const PAK_MAGIC: [u8; 8] = *b"KPAK100\0";
const PAK_VERSION: u32 = 1;
const HEADER_SIZE: usize = 64;
const BUCKET_SIZE: usize = 40;

const CODEC_RAW: u8 = 0;
const CODEC_ZSTD: u8 = 1;

const KIND_GENERIC: u8 = 0;
const KIND_DDS_BC7: u8 = 1;

// DDS DX10 constants
const DDS_MAGIC: u32 = 0x2053_4444; // "DDS "
const DDSD_CAPS: u32 = 0x1;
const DDSD_HEIGHT: u32 = 0x2;
const DDSD_WIDTH: u32 = 0x4;
const DDSD_PIXELFORMAT: u32 = 0x1000;
const DDSD_LINEARSIZE: u32 = 0x8_0000;
const DDPF_FOURCC: u32 = 0x4;
const DDSCAPS_TEXTURE: u32 = 0x1000;
const FOURCC_DX10: u32 = 0x3031_5844; // "DX10"
const DXGI_FORMAT_BC7_UNORM: u32 = 98;
const D3D10_RESOURCE_DIMENSION_TEXTURE2D: u32 = 3;

struct Config {
    input_dir: PathBuf,
    output_pak: PathBuf,
    prefix: String,
    zstd_level: i32,
    bc7_fast: bool,
    skip_db: bool,
    min_bc7_dim: u32,
}

struct PackedItem {
    rel_key: String,
    sha256: [u8; 32],
    stored_bytes: Vec<u8>,
    orig_len: u32,
    codec: u8,
    kind: u8,
    source_bytes: u64,
}

#[derive(Clone, Copy)]
struct Bucket {
    hash: u64,
    path_off: u32,
    path_len: u32,
    blob_off: u64,
    comp_len: u32,
    orig_len: u32,
    codec: u8,
    kind: u8,
}

impl Default for Bucket {
    fn default() -> Self {
        Self {
            hash: 0,
            path_off: 0,
            path_len: 0,
            blob_off: 0,
            comp_len: 0,
            orig_len: 0,
            codec: 0,
            kind: 0,
        }
    }
}

fn fnv1a64_lower(s: &str) -> u64 {
    let mut h: u64 = 14_695_981_039_346_656_037;
    for b in s.bytes() {
        let c = b.to_ascii_lowercase();
        h ^= u64::from(c);
        h = h.wrapping_mul(1_099_511_628_211);
    }
    if h == 0 {
        1
    } else {
        h
    }
}

fn build_dds_bc7_dx10(width: u32, height: u32, bc7_blocks: &[u8]) -> Vec<u8> {
    let mut out = Vec::with_capacity(148 + bc7_blocks.len());
    // 4-byte magic
    out.extend_from_slice(&DDS_MAGIC.to_le_bytes());
    // 124-byte DDS_HEADER
    out.extend_from_slice(&124u32.to_le_bytes()); // dwSize
    let flags = DDSD_CAPS | DDSD_HEIGHT | DDSD_WIDTH | DDSD_PIXELFORMAT | DDSD_LINEARSIZE;
    out.extend_from_slice(&flags.to_le_bytes()); // dwFlags
    out.extend_from_slice(&height.to_le_bytes()); // dwHeight
    out.extend_from_slice(&width.to_le_bytes()); // dwWidth
    let linear_size = bc7_blocks.len() as u32;
    out.extend_from_slice(&linear_size.to_le_bytes()); // dwPitchOrLinearSize
    out.extend_from_slice(&0u32.to_le_bytes()); // dwDepth
    out.extend_from_slice(&1u32.to_le_bytes()); // dwMipMapCount
    out.extend_from_slice(&[0u8; 44]); // dwReserved1[11]
    // 32-byte DDS_PIXELFORMAT
    out.extend_from_slice(&32u32.to_le_bytes()); // dwSize
    out.extend_from_slice(&DDPF_FOURCC.to_le_bytes()); // dwFlags
    out.extend_from_slice(&FOURCC_DX10.to_le_bytes()); // dwFourCC ("DX10")
    out.extend_from_slice(&[0u8; 20]); // dwRGBBitCount + masks
    // Caps
    out.extend_from_slice(&DDSCAPS_TEXTURE.to_le_bytes()); // dwCaps
    out.extend_from_slice(&[0u8; 16]); // dwCaps2..dwReserved2
    // 20-byte DDS_HEADER_DXT10
    out.extend_from_slice(&DXGI_FORMAT_BC7_UNORM.to_le_bytes()); // dxgiFormat
    out.extend_from_slice(&D3D10_RESOURCE_DIMENSION_TEXTURE2D.to_le_bytes()); // resourceDimension
    out.extend_from_slice(&0u32.to_le_bytes()); // miscFlag
    out.extend_from_slice(&1u32.to_le_bytes()); // arraySize
    out.extend_from_slice(&0u32.to_le_bytes()); // miscFlags2
    debug_assert_eq!(out.len(), 148);
    out.extend_from_slice(bc7_blocks);
    out
}

fn try_encode_png_to_bc7_dds(raw_png: &[u8], min_dim: u32, fast: bool) -> Option<Vec<u8>> {
    let dyn_img = image::load_from_memory_with_format(raw_png, image::ImageFormat::Png).ok()?;
    let (w, h) = dyn_img.dimensions();
    if w < min_dim || h < min_dim || !w.is_multiple_of(4) || !h.is_multiple_of(4) {
        return None;
    }
    let rgba = dyn_img.to_rgba8();
    let has_alpha = rgba.as_raw().chunks_exact(4).any(|px| px[3] < 255);
    let surface = intel_tex_2::RgbaSurface {
        data: rgba.as_raw(),
        width: w,
        height: h,
        stride: w * 4,
    };
    let settings = match (has_alpha, fast) {
        (true, true) => bc7::alpha_ultra_fast_settings(),
        (true, false) => bc7::alpha_basic_settings(),
        (false, true) => bc7::opaque_ultra_fast_settings(),
        (false, false) => bc7::opaque_basic_settings(),
    };
    let blocks = bc7::compress_blocks(&settings, &surface);
    Some(build_dds_bc7_dx10(w, h, &blocks))
}

fn collect_files(root: &Path, out: &mut Vec<PathBuf>) -> std::io::Result<()> {
    for entry in fs::read_dir(root)? {
        let entry = entry?;
        let p = entry.path();
        if p.is_dir() {
            collect_files(&p, out)?;
        } else if p.is_file() {
            out.push(p);
        }
    }
    Ok(())
}

fn normalize_rel_key(root: &Path, path: &Path, prefix: &str) -> String {
    let rel = path
        .strip_prefix(root)
        .unwrap_or(path)
        .to_string_lossy()
        .replace('\\', "/");
    let trimmed = rel.trim_start_matches('/');
    if prefix.is_empty() {
        trimmed.to_string()
    } else {
        format!("{}/{}", prefix.trim_matches('/'), trimmed)
    }
}

fn should_skip_zstd(ext: &str) -> bool {
    matches!(ext, "mp3" | "mp4" | "ogg" | "m4a" | "jpg" | "jpeg")
}

fn parse_args() -> Result<Config, String> {
    let args: Vec<String> = env::args().collect();
    if args.len() < 3 {
        return Err(
            "Usage: kestrel-asset-packer <input_dir> <output.pak> [--prefix res/gameImage] [--zstd-level 9] [--bc7-fast] [--include-db] [--min-bc7-dim 16]"
                .to_string(),
        );
    }
    let mut cfg = Config {
        input_dir: PathBuf::from(&args[1]),
        output_pak: PathBuf::from(&args[2]),
        prefix: String::new(),
        zstd_level: 9,
        bc7_fast: true,
        skip_db: true,
        min_bc7_dim: 16,
    };
    let mut i = 3;
    while i < args.len() {
        match args[i].as_str() {
            "--prefix" if i + 1 < args.len() => {
                cfg.prefix = args[i + 1].clone();
                i += 2;
            }
            "--zstd-level" if i + 1 < args.len() => {
                cfg.zstd_level = args[i + 1]
                    .parse::<i32>()
                    .map_err(|_| "invalid --zstd-level".to_string())?;
                i += 2;
            }
            "--bc7-fast" => {
                cfg.bc7_fast = true;
                i += 1;
            }
            "--bc7-quality" => {
                cfg.bc7_fast = false;
                i += 1;
            }
            "--include-db" => {
                cfg.skip_db = false;
                i += 1;
            }
            "--min-bc7-dim" if i + 1 < args.len() => {
                cfg.min_bc7_dim = args[i + 1]
                    .parse::<u32>()
                    .map_err(|_| "invalid --min-bc7-dim".to_string())?;
                i += 2;
            }
            other => return Err(format!("Unknown flag: {other}")),
        }
    }
    Ok(cfg)
}

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let cfg = parse_args().map_err(|e| {
        eprintln!("{e}");
        e
    })?;
    let t0 = Instant::now();

    let mut files = Vec::new();
    collect_files(&cfg.input_dir, &mut files)?;
    files.sort();

    if cfg.skip_db {
        files.retain(|p| {
            p.extension()
                .and_then(|e| e.to_str())
                .map(|e| !e.eq_ignore_ascii_case("db"))
                .unwrap_or(true)
        });
    }

    let total_files = files.len();
    println!(
        "[KPAK] Scanning {} files from {} (zstd={}, bc7={})...",
        total_files,
        cfg.input_dir.display(),
        cfg.zstd_level,
        if cfg.bc7_fast { "ultrafast" } else { "basic-hq" }
    );

    let done_cnt = AtomicUsize::new(0);
    let bc7_cnt = AtomicUsize::new(0);
    let bc7_png_in = AtomicU64::new(0);
    let bc7_dds_raw = AtomicU64::new(0);
    let bc7_dds_zstd = AtomicU64::new(0);

    let items: Vec<PackedItem> = files
        .par_iter()
        .filter_map(|path| {
            let raw = fs::read(path).ok()?;
            let src_len = raw.len() as u64;
            let ext = path
                .extension()
                .and_then(|e| e.to_str())
                .unwrap_or("")
                .to_ascii_lowercase();
            let mut rel_key = normalize_rel_key(&cfg.input_dir, path, &cfg.prefix);

            let (payload, kind) = if ext == "png" {
                if let Some(dds) = try_encode_png_to_bc7_dds(&raw, cfg.min_bc7_dim, cfg.bc7_fast) {
                    bc7_cnt.fetch_add(1, Ordering::Relaxed);
                    bc7_png_in.fetch_add(src_len, Ordering::Relaxed);
                    bc7_dds_raw.fetch_add(dds.len() as u64, Ordering::Relaxed);
                    // Replace .png suffix with .dds
                    if let Some(stem) = rel_key.strip_suffix(".png").or_else(|| rel_key.strip_suffix(".PNG")) {
                        rel_key = format!("{stem}.dds");
                    }
                    (dds, KIND_DDS_BC7)
                } else {
                    (raw, KIND_GENERIC)
                }
            } else {
                (raw, KIND_GENERIC)
            };

            let orig_len = u32::try_from(payload.len()).ok()?;
            let (stored_bytes, codec) = if should_skip_zstd(&ext) && kind != KIND_DDS_BC7 {
                (payload, CODEC_RAW)
            } else {
                match zstd::bulk::compress(&payload, cfg.zstd_level) {
                    Ok(z) if z.len() + 16 < payload.len() => (z, CODEC_ZSTD),
                    _ => (payload, CODEC_RAW),
                }
            };

            if kind == KIND_DDS_BC7 {
                bc7_dds_zstd.fetch_add(stored_bytes.len() as u64, Ordering::Relaxed);
            }

            let mut hasher = Sha256::new();
            hasher.update([codec, kind]);
            hasher.update(orig_len.to_le_bytes());
            hasher.update(&stored_bytes);
            let sha256: [u8; 32] = hasher.finalize().into();

            let n = done_cnt.fetch_add(1, Ordering::Relaxed) + 1;
            if n.is_multiple_of(2000) || n == total_files {
                println!(
                    "[KPAK] Progress: {n}/{total_files} ({:.1}s, bc7={})",
                    t0.elapsed().as_secs_f64(),
                    bc7_cnt.load(Ordering::Relaxed)
                );
            }

            Some(PackedItem {
                rel_key,
                sha256,
                stored_bytes,
                orig_len,
                codec,
                kind,
                source_bytes: src_len,
            })
        })
        .collect();

    // Build open-addressed FNV-1a table (load factor <= 0.5)
    let entry_count = items.len();
    let mut bucket_count = (entry_count.saturating_mul(2)).next_power_of_two().max(16);
    if bucket_count < entry_count * 2 {
        bucket_count *= 2;
    }
    let mask = bucket_count - 1;
    let mut buckets = vec![Bucket::default(); bucket_count];
    let mut paths_buf: Vec<u8> = Vec::new();
    let mut blobs_buf: Vec<u8> = Vec::new();
    let mut dedup_map: HashMap<[u8; 32], (u64, u32, u32, u8, u8)> = HashMap::new();

    let mut total_src_bytes: u64 = 0;
    let mut dedup_hits: usize = 0;
    let mut dedup_saved_bytes: u64 = 0;

    for item in &items {
        total_src_bytes += item.source_bytes;
        let path_off = paths_buf.len() as u32;
        let path_bytes = item.rel_key.as_bytes();
        let path_len = path_bytes.len() as u32;
        paths_buf.extend_from_slice(path_bytes);
        paths_buf.push(0); // NUL-terminated for convenience

        let (blob_off, comp_len, orig_len, codec, kind) = if let Some(&existing) = dedup_map.get(&item.sha256) {
            dedup_hits += 1;
            dedup_saved_bytes += item.stored_bytes.len() as u64;
            existing
        } else {
            let off = blobs_buf.len() as u64;
            let clen = item.stored_bytes.len() as u32;
            blobs_buf.extend_from_slice(&item.stored_bytes);
            let meta = (off, clen, item.orig_len, item.codec, item.kind);
            dedup_map.insert(item.sha256, meta);
            meta
        };

        let h = fnv1a64_lower(&item.rel_key);
        let mut slot = (h as usize) & mask;
        while buckets[slot].hash != 0 {
            slot = (slot + 1) & mask;
        }
        buckets[slot] = Bucket {
            hash: h,
            path_off,
            path_len,
            blob_off,
            comp_len,
            orig_len,
            codec,
            kind,
        };
    }

    // Align sections to 8 bytes
    while !paths_buf.len().is_multiple_of(8) {
        paths_buf.push(0);
    }

    let buckets_offset = HEADER_SIZE as u64;
    let paths_offset = buckets_offset + (bucket_count * BUCKET_SIZE) as u64;
    let blobs_offset = paths_offset + paths_buf.len() as u64;
    let total_bytes = blobs_offset + blobs_buf.len() as u64;

    if let Some(parent) = cfg.output_pak.parent() {
        if !parent.as_os_str().is_empty() {
            fs::create_dir_all(parent)?;
        }
    }

    let mut w = BufWriter::new(File::create(&cfg.output_pak)?);
    // 64-byte header
    w.write_all(&PAK_MAGIC)?;
    w.write_all(&PAK_VERSION.to_le_bytes())?;
    w.write_all(&0u32.to_le_bytes())?; // flags
    w.write_all(&(bucket_count as u32).to_le_bytes())?;
    w.write_all(&(entry_count as u32).to_le_bytes())?;
    w.write_all(&buckets_offset.to_le_bytes())?;
    w.write_all(&paths_offset.to_le_bytes())?;
    w.write_all(&blobs_offset.to_le_bytes())?;
    w.write_all(&total_bytes.to_le_bytes())?;
    w.write_all(&[0u8; 8])?; // reserved -> 8+4+4+4+4+8+8+8+8+8 = 64

    for b in &buckets {
        w.write_all(&b.hash.to_le_bytes())?;
        w.write_all(&b.path_off.to_le_bytes())?;
        w.write_all(&b.path_len.to_le_bytes())?;
        w.write_all(&b.blob_off.to_le_bytes())?;
        w.write_all(&b.comp_len.to_le_bytes())?;
        w.write_all(&b.orig_len.to_le_bytes())?;
        w.write_all(&[b.codec, b.kind, 0, 0, 0, 0, 0, 0])?;
    }
    w.write_all(&paths_buf)?;
    w.write_all(&blobs_buf)?;
    w.flush()?;

    let elapsed = t0.elapsed().as_secs_f64();
    let ratio = (total_bytes as f64 / total_src_bytes.max(1) as f64) * 100.0;
    println!("============================================================");
    println!("[KPAK] DONE in {:.2}s -> {}", elapsed, cfg.output_pak.display());
    println!(
        "  Entries      : {} (BC7 DDS: {}, Dedup hits: {}, saved {:.2} MB)",
        entry_count,
        bc7_cnt.load(Ordering::Relaxed),
        dedup_hits,
        dedup_saved_bytes as f64 / 1_048_576.0
    );
    println!(
        "  BC7 textures : PNG {:.2} MB -> DDS raw {:.2} MB -> DDS+Zstd {:.2} MB",
        bc7_png_in.load(Ordering::Relaxed) as f64 / 1_048_576.0,
        bc7_dds_raw.load(Ordering::Relaxed) as f64 / 1_048_576.0,
        bc7_dds_zstd.load(Ordering::Relaxed) as f64 / 1_048_576.0
    );
    println!(
        "  Total Size   : {:.2} MB -> {:.2} MB ({:.1}% of original)",
        total_src_bytes as f64 / 1_048_576.0,
        total_bytes as f64 / 1_048_576.0,
        ratio
    );
    println!("============================================================");
    Ok(())
}
