//! Canonical POSIX `'/'` asset path normalization helpers matching `BtDecryptHook.cpp`.

/// Canonical POSIX `'/'` path normalization matching `BtDecryptHook::NormalizeAssetPath`.
pub fn normalize_asset_path(raw_path: &str) -> String {
    if raw_path.is_empty() {
        return String::new();
    }

    let unified: String = raw_path
        .chars()
        .map(|c| if c == '\\' { '/' } else { c })
        .collect();
    let bytes = unified.as_bytes();

    let mut prefix = String::new();
    let mut pos = 0usize;
    let is_absolute: bool;
    let mut min_protected_segments = 0usize;

    if bytes.len() >= 2
        && bytes[0] == b'/'
        && bytes[1] == b'/'
        && (bytes.len() == 2 || bytes[2] != b'/')
    {
        prefix.push_str("//");
        pos = 2;
        is_absolute = true;
        min_protected_segments = 2;
    } else if bytes[0] == b'/' {
        prefix.push('/');
        is_absolute = true;
        while pos < bytes.len() && bytes[pos] == b'/' {
            pos += 1;
        }
    } else if bytes.len() >= 2 && bytes[0].is_ascii_alphabetic() && bytes[1] == b':' {
        if bytes.len() >= 3 && bytes[2] == b'/' {
            prefix.push_str(&unified[..3]);
            pos = 3;
            is_absolute = true;
            while pos < bytes.len() && bytes[pos] == b'/' {
                pos += 1;
            }
        } else {
            prefix.push_str(&unified[..2]);
            pos = 2;
            is_absolute = false;
        }
    } else {
        is_absolute = false;
    }

    let had_trailing_slash = pos < bytes.len() && bytes.last() == Some(&b'/');
    let mut segments: Vec<&str> = Vec::new();

    while pos < bytes.len() {
        while pos < bytes.len() && bytes[pos] == b'/' {
            pos += 1;
        }
        if pos >= bytes.len() {
            break;
        }
        let seg_end = unified[pos..]
            .find('/')
            .map_or(bytes.len(), |rel| pos + rel);
        let seg = &unified[pos..seg_end];
        pos = seg_end;

        if seg.is_empty() || seg == "." {
            continue;
        }
        if seg == ".." {
            if segments.len() > min_protected_segments && segments.last().copied() != Some("..") {
                segments.pop();
            } else if !is_absolute {
                segments.push(seg);
            }
        } else {
            segments.push(seg);
        }
    }

    if segments.is_empty() {
        if !prefix.is_empty() {
            return prefix;
        }
        if unified == "." {
            return ".".to_string();
        }
        return String::new();
    }

    let mut out = prefix;
    for (i, seg) in segments.iter().enumerate() {
        if i > 0 {
            out.push('/');
        }
        out.push_str(seg);
    }
    if had_trailing_slash && !out.ends_with('/') {
        out.push('/');
    }
    out
}

/// Resolves a relative asset path against a base file path using POSIX `'/'` separators.
pub fn resolve_relative_asset_path(relative_path: &str, base_file_path: &str) -> String {
    let norm_rel = normalize_asset_path(relative_path);
    let norm_base = normalize_asset_path(base_file_path);

    if norm_rel.is_empty() {
        return norm_base;
    }
    let rel_bytes = norm_rel.as_bytes();
    if rel_bytes[0] == b'/' || (rel_bytes.len() >= 2 && rel_bytes[1] == b':') {
        return norm_rel;
    }
    match norm_base.rfind('/') {
        None => norm_rel,
        Some(slash_pos) => {
            normalize_asset_path(&format!("{}{}", &norm_base[..=slash_pos], norm_rel))
        }
    }
}

/// Replaces or appends a file extension on a normalized POSIX path.
pub fn replace_file_extension(path: &str, new_ext: &str) -> String {
    let norm = normalize_asset_path(path);
    let slash_pos = norm.rfind('/');
    let dot_pos = norm.rfind('.');

    match (dot_pos, slash_pos) {
        (None, _) => format!("{norm}{new_ext}"),
        (Some(d), Some(s)) if d < s => format!("{norm}{new_ext}"),
        (Some(d), _) => format!("{}{}", &norm[..d], new_ext),
    }
}
