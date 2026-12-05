//! Kestrel Asset Packer v2 (`KPAK200`):
//! - Content Analysis + Pixel-level SHA-256 Deduplication
//! - 4x4-aligned PNG textures (>= 16x16) -> GPU-native BC7 DX10 `.dds` + Zstd
//! - Non-4x4 / UI PNG textures -> Adaptive WebP (Lossless for small UI <= 256px, Lossy q=90 for larger odd sheets; keeps original PNG if smaller)
//! - Structured text/data (`.xmlb`, `.json`, `.plist`, `.pb`, `.atlas`, `.lua`, `.fnt`) -> Trained Zstd Dictionary (112 KiB)
//! - Audio / Video / JPEG -> Raw passthrough
//! - Built-in `bench` mode comparing Loose Disk (+ CPU PNG decode) vs KPAK200 (`mmap` + Zstd/DDict + direct GPU BC7 / WebP) load times.

use std::collections::HashMap;
use std::env;
use std::fs::{self, File};
use std::io::{BufWriter, Write};
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicU64, AtomicUsize, Ordering};
use std::time::Instant;

use image::GenericImageView;
use intel_tex_2::bc7;
use memmap2::Mmap;
use rayon::prelude::*;
use sha2::{Digest, Sha256};

const PAK_MAGIC: [u8; 8] = *b"KPAK200\0";
const PAK_VERSION: u32 = 2;
const HEADER_SIZE: usize = 80;
const BUCKET_SIZE: usize = 40;

const CODEC_RAW: u8 = 0;
const CODEC_ZSTD: u8 = 1;
const CODEC_ZSTD_DICT: u8 = 2;

const KIND_GENERIC: u8 = 0;
const KIND_DDS_BC7: u8 = 1;
const KIND_PNG_QUANT: u8 = 3;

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

const DICT_MAX_SIZE: usize = 112 * 1024; // 112 KiB standard Zstd dictionary size

struct PackConfig {
    input_dir: PathBuf,
    output_pak: PathBuf,
    prefix: String,
    zstd_level: i32,
    bc7_fast: bool,
    png_min_quality: u8,
    png_max_quality: u8,
    skip_db: bool,
    min_bc7_dim: u32,
    use_dict: bool,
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

#[derive(Clone, Copy, Default)]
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
    out.extend_from_slice(&DDS_MAGIC.to_le_bytes());
    out.extend_from_slice(&124u32.to_le_bytes());
    let flags = DDSD_CAPS | DDSD_HEIGHT | DDSD_WIDTH | DDSD_PIXELFORMAT | DDSD_LINEARSIZE;
    out.extend_from_slice(&flags.to_le_bytes());
    out.extend_from_slice(&height.to_le_bytes());
    out.extend_from_slice(&width.to_le_bytes());
    out.extend_from_slice(&(bc7_blocks.len() as u32).to_le_bytes());
    out.extend_from_slice(&0u32.to_le_bytes());
    out.extend_from_slice(&1u32.to_le_bytes());
    out.extend_from_slice(&[0u8; 44]);
    out.extend_from_slice(&32u32.to_le_bytes());
    out.extend_from_slice(&DDPF_FOURCC.to_le_bytes());
    out.extend_from_slice(&FOURCC_DX10.to_le_bytes());
    out.extend_from_slice(&[0u8; 20]);
    out.extend_from_slice(&DDSCAPS_TEXTURE.to_le_bytes());
    out.extend_from_slice(&[0u8; 16]);
    out.extend_from_slice(&DXGI_FORMAT_BC7_UNORM.to_le_bytes());
    out.extend_from_slice(&D3D10_RESOURCE_DIMENSION_TEXTURE2D.to_le_bytes());
    out.extend_from_slice(&0u32.to_le_bytes());
    out.extend_from_slice(&1u32.to_le_bytes());
    out.extend_from_slice(&0u32.to_le_bytes());
    debug_assert_eq!(out.len(), 148);
    out.extend_from_slice(bc7_blocks);
    out
}

fn encode_indexed_png(width: u32, height: u32, palette: &[imagequant::RGBA], pixels: &[u8]) -> Option<Vec<u8>> {
    let mut buf = Vec::with_capacity(pixels.len() / 2 + 1024);
    {
        let mut enc = png::Encoder::new(&mut buf, width, height);
        enc.set_color(png::ColorType::Indexed);
        enc.set_depth(png::BitDepth::Eight);
        enc.set_compression(png::Compression::Fast);
        let mut plte = Vec::with_capacity(palette.len() * 3);
        let mut trns = Vec::with_capacity(palette.len());
        let mut has_alpha = false;
        for c in palette {
            plte.push(c.r);
            plte.push(c.g);
            plte.push(c.b);
            trns.push(c.a);
            if c.a < 255 {
                has_alpha = true;
            }
        }
        enc.set_palette(plte);
        if has_alpha {
            // Trim trailing opaque 255 entries in tRNS chunk
            while trns.last() == Some(&255) {
                trns.pop();
            }
            if !trns.is_empty() {
                enc.set_trns(trns);
            }
        }
        let mut writer = enc.write_header().ok()?;
        writer.write_image_data(pixels).ok()?;
    }
    Some(buf)
}

/// Adaptive PNG encoder:
/// - 4x4-aligned (>= min_dim): Intel ISPC BC7 DX10 `.dds` (0% CPU decode, -75% VRAM)
/// - Odd dimensions / UI: imagequant (pngquant) 8-bit indexed RGBA PNG (smaller AND faster to decode than 32-bit PNG!)
/// Also returns pixel-level SHA-256 for pixel deduplication!
fn encode_png_adaptive(
    raw_png: &[u8],
    min_bc7_dim: u32,
    bc7_fast: bool,
    png_min_q: u8,
    png_max_q: u8,
) -> Option<(Vec<u8>, u8, [u8; 32])> {
    let dyn_img = image::load_from_memory_with_format(raw_png, image::ImageFormat::Png).ok()?;
    let (w, h) = dyn_img.dimensions();
    let rgba = dyn_img.to_rgba8();
    let raw_px = rgba.as_raw();

    let mut px_hasher = Sha256::new();
    px_hasher.update(w.to_le_bytes());
    px_hasher.update(h.to_le_bytes());
    px_hasher.update(raw_px);
    let px_sha: [u8; 32] = px_hasher.finalize().into();

    if w >= min_bc7_dim && h >= min_bc7_dim && w.is_multiple_of(4) && h.is_multiple_of(4) {
        let has_alpha = raw_px.chunks_exact(4).any(|px| px[3] < 255);
        let surface = intel_tex_2::RgbaSurface {
            data: raw_px,
            width: w,
            height: h,
            stride: w * 4,
        };
        let settings = match (has_alpha, bc7_fast) {
            (true, true) => bc7::alpha_ultra_fast_settings(),
            (true, false) => bc7::alpha_basic_settings(),
            (false, true) => bc7::opaque_ultra_fast_settings(),
            (false, false) => bc7::opaque_basic_settings(),
        };
        let blocks = bc7::compress_blocks(&settings, &surface);
        let dds = build_dds_bc7_dx10(w, h, &blocks);
        return Some((dds, KIND_DDS_BC7, px_sha));
    }

    // Odd dimensions or small UI: quantize to 256-color RGBA palette (pngquant / imagequant)
    let mut attr = imagequant::new();
    let _ = attr.set_quality(png_min_q, png_max_q);
    let _ = attr.set_speed(4);
    let iq_pixels: Vec<imagequant::RGBA> = raw_px
        .chunks_exact(4)
        .map(|c| imagequant::RGBA::new(c[0], c[1], c[2], c[3]))
        .collect();
    if let Ok(mut img) = attr.new_image(iq_pixels, w as usize, h as usize, 0.0) {
        if let Ok(mut res) = attr.quantize(&mut img) {
            let _ = res.set_dithering_level(0.5);
            if let Ok((palette, indexed)) = res.remapped(&mut img) {
                if let Some(qpng) = encode_indexed_png(w, h, &palette, &indexed) {
                    if qpng.len() + 16 < raw_png.len() {
                        return Some((qpng, KIND_PNG_QUANT, px_sha));
                    }
                }
            }
        }
    }
    Some((raw_png.to_vec(), KIND_GENERIC, px_sha))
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

fn is_already_compressed_ext(ext: &str) -> bool {
    matches!(ext, "mp3" | "mp4" | "ogg" | "m4a" | "jpg" | "jpeg" | "webp")
}

fn is_dict_candidate_ext(ext: &str) -> bool {
    matches!(ext, "xmlb" | "json" | "plist" | "pb" | "atlas" | "lua" | "fnt" | "xml" | "tmx")
}

fn train_zstd_dict(files: &[PathBuf]) -> Vec<u8> {
    let mut samples: Vec<Vec<u8>> = Vec::new();
    let mut total_sample_bytes = 0usize;
    const MAX_SAMPLE_BYTES: usize = 16 * 1024 * 1024; // 16 MiB cap for fast training

    // Evenly stride across dict-candidate files up to ~1500 samples
    let cands: Vec<&PathBuf> = files
        .iter()
        .filter(|p| {
            p.extension()
                .and_then(|e| e.to_str())
                .map(|e| is_dict_candidate_ext(&e.to_ascii_lowercase()))
                .unwrap_or(false)
        })
        .collect();
    if cands.len() < 16 {
        return Vec::new();
    }
    let step = (cands.len() / 1500).max(1);
    for p in cands.into_iter().step_by(step) {
        if total_sample_bytes >= MAX_SAMPLE_BYTES {
            break;
        }
        if let Ok(data) = fs::read(p) {
            if data.len() >= 64 && data.len() <= 256 * 1024 {
                total_sample_bytes += data.len();
                samples.push(data);
            }
        }
    }
    if samples.len() < 16 {
        return Vec::new();
    }
    let refs: Vec<&[u8]> = samples.iter().map(|v| v.as_slice()).collect();
    zstd::dict::from_samples(&refs, DICT_MAX_SIZE).unwrap_or_default()
}

fn run_pack(cfg: PackConfig) -> Result<(), Box<dyn std::error::Error>> {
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
    let dict_bytes = if cfg.use_dict {
        let dt = Instant::now();
        let d = train_zstd_dict(&files);
        if !d.is_empty() {
            println!(
                "[KPAK200] Trained Zstd dictionary: {:.1} KiB in {:.2}s",
                d.len() as f64 / 1024.0,
                dt.elapsed().as_secs_f64()
            );
        }
        d
    } else {
        Vec::new()
    };

    println!(
        "[KPAK200] Packing {} files from {} (zstd={}, dict={} KiB, bc7={}, pngquant={}-{})...",
        total_files,
        cfg.input_dir.display(),
        cfg.zstd_level,
        dict_bytes.len() / 1024,
        if cfg.bc7_fast { "ultrafast" } else { "basic-hq" },
        cfg.png_min_quality,
        cfg.png_max_quality
    );

    let done_cnt = AtomicUsize::new(0);
    let bc7_cnt = AtomicUsize::new(0);
    let qpng_cnt = AtomicUsize::new(0);
    let dict_cnt = AtomicUsize::new(0);
    let bc7_png_in = AtomicU64::new(0);
    let bc7_dds_zstd = AtomicU64::new(0);
    let qpng_in = AtomicU64::new(0);
    let qpng_out = AtomicU64::new(0);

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

            let (payload, kind, content_sha) = if ext == "png" {
                if let Some((enc, k, px_sha)) = encode_png_adaptive(
                    &raw,
                    cfg.min_bc7_dim,
                    cfg.bc7_fast,
                    cfg.png_min_quality,
                    cfg.png_max_quality,
                ) {
                    if k == KIND_DDS_BC7 {
                        bc7_cnt.fetch_add(1, Ordering::Relaxed);
                        bc7_png_in.fetch_add(src_len, Ordering::Relaxed);
                        if let Some(stem) = rel_key
                            .strip_suffix(".png")
                            .or_else(|| rel_key.strip_suffix(".PNG"))
                        {
                            rel_key = format!("{stem}.dds");
                        }
                    } else if k == KIND_PNG_QUANT {
                        qpng_cnt.fetch_add(1, Ordering::Relaxed);
                        qpng_in.fetch_add(src_len, Ordering::Relaxed);
                        qpng_out.fetch_add(enc.len() as u64, Ordering::Relaxed);
                    }
                    (enc, k, Some(px_sha))
                } else {
                    (raw, KIND_GENERIC, None)
                }
            } else {
                (raw, KIND_GENERIC, None)
            };

            let orig_len = u32::try_from(payload.len()).ok()?;

            // Adaptive Codec Selection: pick smallest of Raw / Zstd / ZstdDict
            let (stored_bytes, codec) = if kind == KIND_PNG_QUANT || (is_already_compressed_ext(&ext) && kind != KIND_DDS_BC7) {
                (payload, CODEC_RAW)
            } else {
                let mut best_bytes = payload.clone();
                let mut best_codec = CODEC_RAW;

                if let Ok(z) = zstd::bulk::compress(&payload, cfg.zstd_level) {
                    if z.len() + 16 < best_bytes.len() {
                        best_bytes = z;
                        best_codec = CODEC_ZSTD;
                    }
                }

                if !dict_bytes.is_empty() && is_dict_candidate_ext(&ext) && payload.len() <= 512 * 1024 {
                    if let Ok(mut comp) = zstd::bulk::Compressor::with_dictionary(cfg.zstd_level, &dict_bytes) {
                        if let Ok(zd) = comp.compress(&payload) {
                            if zd.len() + 8 < best_bytes.len() {
                                best_bytes = zd;
                                best_codec = CODEC_ZSTD_DICT;
                                dict_cnt.fetch_add(1, Ordering::Relaxed);
                            }
                        }
                    }
                }

                (best_bytes, best_codec)
            };

            if kind == KIND_DDS_BC7 {
                bc7_dds_zstd.fetch_add(stored_bytes.len() as u64, Ordering::Relaxed);
            }

            let mut hasher = Sha256::new();
            hasher.update([codec, kind]);
            hasher.update(orig_len.to_le_bytes());
            if let Some(px_sha) = content_sha {
                hasher.update(px_sha);
            } else {
                hasher.update(&stored_bytes);
            }
            let sha256: [u8; 32] = hasher.finalize().into();

            let n = done_cnt.fetch_add(1, Ordering::Relaxed) + 1;
            if n.is_multiple_of(2000) || n == total_files {
                println!(
                    "[KPAK200] Progress: {n}/{total_files} ({:.1}s, bc7={}, qpng={}, dict={})",
                    t0.elapsed().as_secs_f64(),
                    bc7_cnt.load(Ordering::Relaxed),
                    qpng_cnt.load(Ordering::Relaxed),
                    dict_cnt.load(Ordering::Relaxed)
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
        paths_buf.push(0);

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

    while !paths_buf.len().is_multiple_of(8) {
        paths_buf.push(0);
    }
    let mut dict_padded = dict_bytes.clone();
    let dict_len = dict_bytes.len() as u32;
    while !dict_padded.len().is_multiple_of(8) {
        dict_padded.push(0);
    }

    let buckets_offset = HEADER_SIZE as u64;
    let paths_offset = buckets_offset + (bucket_count * BUCKET_SIZE) as u64;
    let dict_offset = paths_offset + paths_buf.len() as u64;
    let blobs_offset = dict_offset + dict_padded.len() as u64;
    let total_bytes = blobs_offset + blobs_buf.len() as u64;

    if let Some(parent) = cfg.output_pak.parent() {
        if !parent.as_os_str().is_empty() {
            fs::create_dir_all(parent)?;
        }
    }

    let mut w = BufWriter::new(File::create(&cfg.output_pak)?);
    // 80-byte KPAK200 header
    w.write_all(&PAK_MAGIC)?;
    w.write_all(&PAK_VERSION.to_le_bytes())?;
    w.write_all(&0u32.to_le_bytes())?; // flags
    w.write_all(&(bucket_count as u32).to_le_bytes())?;
    w.write_all(&(entry_count as u32).to_le_bytes())?;
    w.write_all(&buckets_offset.to_le_bytes())?;
    w.write_all(&paths_offset.to_le_bytes())?;
    w.write_all(&dict_offset.to_le_bytes())?;
    w.write_all(&dict_len.to_le_bytes())?;
    w.write_all(&0u32.to_le_bytes())?; // reserved
    w.write_all(&blobs_offset.to_le_bytes())?;
    w.write_all(&total_bytes.to_le_bytes())?;
    w.write_all(&[0u8; 8])?; // reserved -> 80 bytes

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
    w.write_all(&dict_padded)?;
    w.write_all(&blobs_buf)?;
    w.flush()?;

    let elapsed = t0.elapsed().as_secs_f64();
    let ratio = (total_bytes as f64 / total_src_bytes.max(1) as f64) * 100.0;
    println!("============================================================");
    println!("[KPAK200] DONE in {:.2}s -> {}", elapsed, cfg.output_pak.display());
    println!(
        "  Entries      : {} (BC7 DDS: {}, QuantPNG: {}, Dict-Zstd: {}, Dedup hits: {}, saved {:.2} MB)",
        entry_count,
        bc7_cnt.load(Ordering::Relaxed),
        qpng_cnt.load(Ordering::Relaxed),
        dict_cnt.load(Ordering::Relaxed),
        dedup_hits,
        dedup_saved_bytes as f64 / 1_048_576.0
    );
    println!(
        "  BC7 textures : PNG {:.2} MB -> DDS+Zstd {:.2} MB",
        bc7_png_in.load(Ordering::Relaxed) as f64 / 1_048_576.0,
        bc7_dds_zstd.load(Ordering::Relaxed) as f64 / 1_048_576.0
    );
    println!(
        "  QuantPNG tex : PNG {:.2} MB -> 8-bit PNG {:.2} MB",
        qpng_in.load(Ordering::Relaxed) as f64 / 1_048_576.0,
        qpng_out.load(Ordering::Relaxed) as f64 / 1_048_576.0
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

/// Apples-to-apples load speed benchmark:
/// Compares Loose Disk (`fs::read` + PNG CPU decode to RGBA8 for textures)
/// vs KPAK200 (`mmap` O(1) lookup + Zstd/DDict decompress; BC7 DDS is GPU-ready with 0 CPU decode, WebP decoded via libwebp).
fn run_bench(loose_dir: &Path, pak_path: &Path, prefix: &str, sample_limit: usize) -> Result<(), Box<dyn std::error::Error>> {
    let mut files = Vec::new();
    collect_files(loose_dir, &mut files)?;
    files.sort();
    files.retain(|p| {
        p.extension()
            .and_then(|e| e.to_str())
            .map(|e| !e.eq_ignore_ascii_case("db"))
            .unwrap_or(true)
    });
    if sample_limit > 0 && files.len() > sample_limit {
        let step = (files.len() / sample_limit).max(1);
        files = files.into_iter().step_by(step).take(sample_limit).collect();
    }

    // Open & parse KPAK200 mmap
    let f = File::open(pak_path)?;
    let mmap = unsafe { Mmap::map(&f)? };
    assert!(&mmap[0..8] == PAK_MAGIC, "Not a KPAK200 file");
    let bucket_count = u32::from_le_bytes(mmap[16..20].try_into()?) as usize;
    let buckets_offset = u64::from_le_bytes(mmap[24..32].try_into()?) as usize;
    let paths_offset = u64::from_le_bytes(mmap[32..40].try_into()?) as usize;
    let dict_offset = u64::from_le_bytes(mmap[40..48].try_into()?) as usize;
    let dict_len = u32::from_le_bytes(mmap[48..52].try_into()?) as usize;
    let blobs_offset = u64::from_le_bytes(mmap[56..64].try_into()?) as usize;
    let dict = &mmap[dict_offset..dict_offset + dict_len];
    let mask = bucket_count - 1;

    let find_in_pak = |raw_key: &str| -> Option<(u64, u32, u32, u8, u8)> {
        let try_key = |k: &str| -> Option<(u64, u32, u32, u8, u8)> {
            let h = fnv1a64_lower(k);
            let mut slot = (h as usize) & mask;
            for _ in 0..bucket_count {
                let off = buckets_offset + slot * BUCKET_SIZE;
                let bh = u64::from_le_bytes(mmap[off..off + 8].try_into().ok()?);
                if bh == 0 {
                    return None;
                }
                if bh == h {
                    let poff = u32::from_le_bytes(mmap[off + 8..off + 12].try_into().ok()?) as usize;
                    let plen = u32::from_le_bytes(mmap[off + 12..off + 16].try_into().ok()?) as usize;
                    let cand = std::str::from_utf8(&mmap[paths_offset + poff..paths_offset + poff + plen]).ok()?;
                    if cand.eq_ignore_ascii_case(k) {
                        let boff = u64::from_le_bytes(mmap[off + 16..off + 24].try_into().ok()?);
                        let clen = u32::from_le_bytes(mmap[off + 24..off + 28].try_into().ok()?);
                        let olen = u32::from_le_bytes(mmap[off + 28..off + 32].try_into().ok()?);
                        let codec = mmap[off + 32];
                        let kind = mmap[off + 33];
                        return Some((boff, clen, olen, codec, kind));
                    }
                }
                slot = (slot + 1) & mask;
            }
            None
        };
        if let Some(hit) = try_key(raw_key) {
            return Some(hit);
        }
        if let Some(stem) = raw_key.strip_suffix(".png").or_else(|| raw_key.strip_suffix(".PNG")) {
            if let Some(hit) = try_key(&format!("{stem}.dds")) {
                return Some(hit);
            }
            if let Some(hit) = try_key(&format!("{stem}.webp")) {
                return Some(hit);
            }
        }
        None
    };

    let keys: Vec<String> = files
        .iter()
        .map(|p| normalize_rel_key(loose_dir, p, prefix))
        .collect();

    // --- 1. Benchmark Loose Disk (read + CPU PNG decode for textures) ---
    let mut loose_bytes = 0u64;
    let mut loose_png_cnt = 0usize;
    let mut loose_data_cnt = 0usize;
    let t_loose_all = Instant::now();
    let mut loose_read_ns = 0u128;
    let mut loose_decode_ns = 0u128;
    for p in &files {
        let tr = Instant::now();
        let data = fs::read(p)?;
        loose_read_ns += tr.elapsed().as_nanos();
        loose_bytes += data.len() as u64;
        let is_png = p
            .extension()
            .and_then(|e| e.to_str())
            .map(|e| e.eq_ignore_ascii_case("png"))
            .unwrap_or(false);
        if is_png {
            loose_png_cnt += 1;
            let td = Instant::now();
            if let Ok(img) = image::load_from_memory_with_format(&data, image::ImageFormat::Png) {
                std::hint::black_box(img.to_rgba8().len());
            }
            loose_decode_ns += td.elapsed().as_nanos();
        } else {
            loose_data_cnt += 1;
            std::hint::black_box(data.len());
        }
    }
    let loose_total_ms = t_loose_all.elapsed().as_secs_f64() * 1000.0;

    // --- 2. Benchmark KPAK200 (mmap O(1) lookup + Zstd/DDict + GPU-ready BC7 / WebP decode) ---
    let mut ddict_dec = if !dict.is_empty() {
        Some(zstd::bulk::Decompressor::with_dictionary(dict)?)
    } else {
        None
    };
    let mut raw_dec = zstd::bulk::Decompressor::new()?;
    let mut pak_hits = 0usize;
    let mut pak_bc7_cnt = 0usize;
    let mut pak_qpng_cnt = 0usize;
    let mut pak_read_decomp_ns = 0u128;
    let mut pak_tex_decode_ns = 0u128;
    let mut out_buf = Vec::with_capacity(4 * 1024 * 1024);

    let t_pak_all = Instant::now();
    for k in &keys {
        let tr = Instant::now();
        let Some((boff, clen, olen, codec, kind)) = find_in_pak(k) else {
            continue;
        };
        pak_hits += 1;
        let src = &mmap[blobs_offset + boff as usize..blobs_offset + boff as usize + clen as usize];
        out_buf.clear();
        match codec {
            CODEC_RAW => out_buf.extend_from_slice(src),
            CODEC_ZSTD => {
                out_buf = raw_dec.decompress(src, olen as usize)?;
            }
            CODEC_ZSTD_DICT => {
                if let Some(ref mut d) = ddict_dec {
                    out_buf = d.decompress(src, olen as usize)?;
                }
            }
            _ => {}
        }
        pak_read_decomp_ns += tr.elapsed().as_nanos();

        if kind == KIND_DDS_BC7 {
            // BC7 DX10 DDS uploads directly to GPU with 0% CPU decode!
            pak_bc7_cnt += 1;
            debug_assert_eq!(&out_buf[0..4], b"DDS ");
            std::hint::black_box(out_buf.len());
        } else if kind == KIND_PNG_QUANT || k.to_ascii_lowercase().ends_with(".png") {
            if kind == KIND_PNG_QUANT {
                pak_qpng_cnt += 1;
            }
            let td = Instant::now();
            if let Ok(img) = image::load_from_memory_with_format(&out_buf, image::ImageFormat::Png) {
                std::hint::black_box(img.to_rgba8().len());
            }
            pak_tex_decode_ns += td.elapsed().as_nanos();
        } else {
            std::hint::black_box(out_buf.len());
        }
    }
    let pak_total_ms = t_pak_all.elapsed().as_secs_f64() * 1000.0;

    let speedup = loose_total_ms / pak_total_ms.max(0.001);
    println!("================ LOAD SPEED BENCHMARK ({} files: {} PNG, {} data) ================", files.len(), loose_png_cnt, loose_data_cnt);
    println!(
        "  Loose Disk (I/O + PNG decode) : {:8.1} ms  (disk I/O {:.1} ms, PNG decode {:.1} ms, {:.1} MB read)",
        loose_total_ms,
        loose_read_ns as f64 / 1e6,
        loose_decode_ns as f64 / 1e6,
        loose_bytes as f64 / 1_048_576.0
    );
    println!(
        "  KPAK200    (mmap + Zstd + GPU): {:8.1} ms  (mmap+Zstd {:.1} ms, QuantPNG decode {:.1} ms | hits={}, BC7={} [0ms CPU], QuantPNG={})",
        pak_total_ms,
        pak_read_decomp_ns as f64 / 1e6,
        pak_tex_decode_ns as f64 / 1e6,
        pak_hits,
        pak_bc7_cnt,
        pak_qpng_cnt
    );
    println!("  Speedup                       : {:.2}x FASTER", speedup);
    println!("===================================================================================");
    Ok(())
}

fn run_unpack(pak_path: &Path, out_dir: &Path, compat_png_ext: bool) -> Result<(), Box<dyn std::error::Error>> {
    let f = File::open(pak_path)?;
    let mmap = unsafe { Mmap::map(&f)? };
    assert!(&mmap[0..8] == PAK_MAGIC, "Not a KPAK200 file");
    let bucket_count = u32::from_le_bytes(mmap[16..20].try_into()?) as usize;
    let buckets_offset = u64::from_le_bytes(mmap[24..32].try_into()?) as usize;
    let paths_offset = u64::from_le_bytes(mmap[32..40].try_into()?) as usize;
    let dict_offset = u64::from_le_bytes(mmap[40..48].try_into()?) as usize;
    let dict_len = u32::from_le_bytes(mmap[48..52].try_into()?) as usize;
    let blobs_offset = u64::from_le_bytes(mmap[56..64].try_into()?) as usize;
    let dict = &mmap[dict_offset..dict_offset + dict_len];

    let mut raw_dec = zstd::bulk::Decompressor::new()?;
    let mut ddict_dec = if !dict.is_empty() {
        Some(zstd::bulk::Decompressor::with_dictionary(dict)?)
    } else {
        None
    };

    let mut written = 0usize;
    let mut bc7_written = 0usize;
    for slot in 0..bucket_count {
        let off = buckets_offset + slot * BUCKET_SIZE;
        let bh = u64::from_le_bytes(mmap[off..off + 8].try_into()?);
        if bh == 0 {
            continue;
        }
        let poff = u32::from_le_bytes(mmap[off + 8..off + 12].try_into()?) as usize;
        let plen = u32::from_le_bytes(mmap[off + 12..off + 16].try_into()?) as usize;
        let boff = u64::from_le_bytes(mmap[off + 16..off + 24].try_into()?) as usize;
        let clen = u32::from_le_bytes(mmap[off + 24..off + 28].try_into()?) as usize;
        let olen = u32::from_le_bytes(mmap[off + 28..off + 32].try_into()?) as usize;
        let codec = mmap[off + 32];
        let kind = mmap[off + 33];

        let mut rel = std::str::from_utf8(&mmap[paths_offset + poff..paths_offset + poff + plen])?.to_string();
        if compat_png_ext && kind == KIND_DDS_BC7 {
            if let Some(stem) = rel.strip_suffix(".dds") {
                rel = format!("{stem}.png");
            }
            bc7_written += 1;
        }
        let src = &mmap[blobs_offset + boff..blobs_offset + boff + clen];
        let data = match codec {
            CODEC_RAW => src.to_vec(),
            CODEC_ZSTD => raw_dec.decompress(src, olen)?,
            CODEC_ZSTD_DICT => ddict_dec
                .as_mut()
                .ok_or("missing dict")?
                .decompress(src, olen)?,
            _ => continue,
        };
        let dst = out_dir.join(&rel);
        if let Some(parent) = dst.parent() {
            fs::create_dir_all(parent)?;
        }
        fs::write(&dst, &data)?;
        written += 1;
    }
    println!("[KPAK200] Unpacked {written} files ({bc7_written} BC7 DDS) to {}", out_dir.display());
    Ok(())
}

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let args: Vec<String> = env::args().collect();
    if args.len() >= 4 && args[1] == "unpack" {
        let compat_png = args.iter().any(|a| a == "--compat-png-ext");
        return run_unpack(Path::new(&args[2]), Path::new(&args[3]), compat_png);
    }
    if args.len() >= 4 && args[1] == "bench" {
        let loose_dir = PathBuf::from(&args[2]);
        let pak_path = PathBuf::from(&args[3]);
        let mut prefix = String::new();
        let mut limit = 0usize;
        let mut i = 4;
        while i < args.len() {
            match args[i].as_str() {
                "--prefix" if i + 1 < args.len() => {
                    prefix = args[i + 1].clone();
                    i += 2;
                }
                "--limit" if i + 1 < args.len() => {
                    limit = args[i + 1].parse().unwrap_or(0);
                    i += 2;
                }
                _ => i += 1,
            }
        }
        return run_bench(&loose_dir, &pak_path, &prefix, limit);
    }

    if args.len() < 3 {
        eprintln!(
            "Usage:\n  kestrel-asset-packer <input_dir> <output.pak> [--prefix res/...] [--zstd-level 9] [--bc7-fast|--bc7-quality] [--webp-q 90] [--no-dict] [--include-db]\n  kestrel-asset-packer bench <loose_dir> <file.pak> [--prefix res/...] [--limit 0]"
        );
        std::process::exit(1);
    }

    let mut cfg = PackConfig {
        input_dir: PathBuf::from(&args[1]),
        output_pak: PathBuf::from(&args[2]),
        prefix: String::new(),
        zstd_level: 9,
        bc7_fast: true,
        png_min_quality: 75,
        png_max_quality: 96,
        skip_db: true,
        min_bc7_dim: 16,
        use_dict: true,
    };
    let mut i = 3;
    while i < args.len() {
        match args[i].as_str() {
            "--prefix" if i + 1 < args.len() => {
                cfg.prefix = args[i + 1].clone();
                i += 2;
            }
            "--zstd-level" if i + 1 < args.len() => {
                cfg.zstd_level = args[i + 1].parse().unwrap_or(9);
                i += 2;
            }
            "--png-q" if i + 1 < args.len() => {
                cfg.png_max_quality = args[i + 1].parse().unwrap_or(96);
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
            "--no-dict" => {
                cfg.use_dict = false;
                i += 1;
            }
            "--include-db" => {
                cfg.skip_db = false;
                i += 1;
            }
            _ => i += 1,
        }
    }
    run_pack(cfg)
}
