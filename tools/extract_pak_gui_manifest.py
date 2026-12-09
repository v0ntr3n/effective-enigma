import argparse
import ctypes
import json
import mmap
import os
import struct
import sys
from pathlib import Path
from typing import Dict, List, Set, Tuple


def read_varint(buf: bytes, pos: int) -> Tuple[int, int]:
    result = 0
    shift = 0
    n = len(buf)
    while pos < n:
        b = buf[pos]
        pos += 1
        result |= (b & 0x7F) << shift
        if (b & 0x80) == 0:
            return result, pos
        shift += 7
    raise ValueError("Truncated protobuf varint")


def skip_field(buf: bytes, pos: int, wire_type: int) -> int:
    if wire_type == 0:
        _, pos = read_varint(buf, pos)
        return pos
    if wire_type == 1:
        return pos + 8
    if wire_type == 2:
        ln, pos = read_varint(buf, pos)
        return pos + ln
    if wire_type == 5:
        return pos + 4
    raise ValueError(f"Unsupported wire_type {wire_type}")


def decode_cs_data_path(buf: bytes) -> str:
    pos = 0
    n = len(buf)
    while pos < n:
        tag, pos = read_varint(buf, pos)
        field_no = tag >> 3
        wt = tag & 7
        if field_no == 2 and wt == 2:
            ln, pos = read_varint(buf, pos)
            return buf[pos:pos + ln].decode("utf-8", errors="replace")
        pos = skip_field(buf, pos, wt)
    return ""


def decode_cs_options(buf: bytes, names: Set[str], sub_files: Set[str]) -> None:
    pos = 0
    n = len(buf)
    while pos < n:
        tag, pos = read_varint(buf, pos)
        field_no = tag >> 3
        wt = tag & 7
        if field_no == 12 and wt == 2:
            ln, pos = read_varint(buf, pos)
            wname = buf[pos:pos + ln].decode("utf-8", errors="replace")
            if wname:
                names.add(wname)
            pos += ln
        elif field_no == 48 and wt == 2:
            ln, pos = read_varint(buf, pos)
            sub_p = decode_cs_data_path(buf[pos:pos + ln])
            if sub_p:
                stem = Path(sub_p).stem
                if stem:
                    sub_files.add(stem)
            pos += ln
        else:
            pos = skip_field(buf, pos, wt)


def decode_cs_widget(buf: bytes, names: Set[str], sub_files: Set[str]) -> None:
    pos = 0
    n = len(buf)
    while pos < n:
        tag, pos = read_varint(buf, pos)
        field_no = tag >> 3
        wt = tag & 7
        if field_no == 3 and wt == 2:
            ln, pos = read_varint(buf, pos)
            decode_cs_widget(buf[pos:pos + ln], names, sub_files)
            pos += ln
        elif field_no == 4 and wt == 2:
            ln, pos = read_varint(buf, pos)
            decode_cs_options(buf[pos:pos + ln], names, sub_files)
            pos += ln
        else:
            pos = skip_field(buf, pos, wt)


def decode_cs_gui_root(buf: bytes) -> Tuple[Set[str], Set[str]]:
    names: Set[str] = set()
    sub_files: Set[str] = set()
    pos = 0
    n = len(buf)
    while pos < n:
        tag, pos = read_varint(buf, pos)
        field_no = tag >> 3
        wt = tag & 7
        if field_no == 5 and wt == 2:
            ln, pos = read_varint(buf, pos)
            decode_cs_widget(buf[pos:pos + ln], names, sub_files)
            pos += ln
        else:
            pos = skip_field(buf, pos, wt)
    return names, sub_files


def walk_json_widget(obj: object, names: Set[str], sub_files: Set[str]) -> None:
    if isinstance(obj, dict):
        opts = obj.get("options")
        if isinstance(opts, dict):
            nm = opts.get("name")
            if isinstance(nm, str) and nm:
                names.add(nm)
            fn_data = opts.get("fileNameData")
            if isinstance(fn_data, dict):
                p = fn_data.get("path")
                if isinstance(p, str) and p:
                    sub_files.add(Path(p).stem)
        nm_direct = obj.get("name")
        if isinstance(nm_direct, str) and nm_direct:
            names.add(nm_direct)
        for ch in obj.get("children", []) or []:
            walk_json_widget(ch, names, sub_files)
        wt = obj.get("widgetTree")
        if isinstance(wt, dict):
            walk_json_widget(wt, names, sub_files)


def extract_manifest(pak_path: Path, out_path: Path) -> int:
    zstd = ctypes.CDLL("/usr/lib/x86_64-linux-gnu/libzstd.so.1")
    zstd.ZSTD_createDCtx.restype = ctypes.c_void_p
    zstd.ZSTD_createDDict.argtypes = [ctypes.c_char_p, ctypes.c_size_t]
    zstd.ZSTD_createDDict.restype = ctypes.c_void_p
    zstd.ZSTD_decompressDCtx.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_size_t, ctypes.c_char_p, ctypes.c_size_t]
    zstd.ZSTD_decompressDCtx.restype = ctypes.c_size_t
    zstd.ZSTD_decompress_usingDDict.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_size_t, ctypes.c_char_p, ctypes.c_size_t, ctypes.c_void_p]
    zstd.ZSTD_decompress_usingDDict.restype = ctypes.c_size_t

    layouts: Dict[str, Set[str]] = {}
    includes: Dict[str, Set[str]] = {}
    pak_lua_modules: Set[str] = set()

    with pak_path.open("rb") as fp:
        mm = mmap.mmap(fp.fileno(), 0, access=mmap.ACCESS_READ)
        magic, _, _, bcnt, _, boff, poff, doff, dlen, _, blob_off, _, _ = struct.unpack("<8sIIIIQQQIIQQ8s", mm[:80])
        if magic != b"KPAK200\x00":
            raise RuntimeError(f"Unexpected PAK magic: {magic!r}")
        ddict = zstd.ZSTD_createDDict(mm[doff:doff + dlen], dlen) if dlen > 0 else None
        dctx = zstd.ZSTD_createDCtx()

        for i in range(bcnt):
            off = boff + i * 40
            h, p_off, p_len, b_off, c_len, o_len, codec, _ = struct.unpack("<QIIQIIBB6x", mm[off:off + 40])
            if h == 0:
                continue
            p = mm[poff + p_off:poff + p_off + p_len].decode("utf-8", errors="replace")
            lp = p.lower()
            if lp.endswith(".lua"):
                clean = lp[:-4]
                if clean.startswith("scripts/"):
                    clean = clean[len("scripts/"):]
                pak_lua_modules.add(clean)
                continue
            if not (lp.startswith("res/jsonui/") and (lp.endswith(".pb") or lp.endswith(".json"))):
                continue
            comp = mm[blob_off + b_off:blob_off + b_off + c_len]
            if codec == 0:
                raw = comp
            elif codec == 1:
                buf = ctypes.create_string_buffer(o_len)
                rc = zstd.ZSTD_decompressDCtx(dctx, buf, o_len, comp, c_len)
                raw = buf.raw[:rc]
            else:
                buf = ctypes.create_string_buffer(o_len)
                rc = zstd.ZSTD_decompress_usingDDict(dctx, buf, o_len, comp, c_len, ddict)
                raw = buf.raw[:rc]

            stem = Path(p).stem
            if lp.endswith(".pb"):
                try:
                    wnames, subs = decode_cs_gui_root(raw)
                    layouts.setdefault(stem, set()).update(wnames)
                    includes.setdefault(stem, set()).update(subs)
                except Exception:
                    pass
            elif lp.endswith(".json"):
                try:
                    jobj = json.loads(raw.decode("utf-8", errors="replace"))
                    wnames = set()
                    subs = set()
                    walk_json_widget(jobj, wnames, subs)
                    layouts.setdefault(stem, set()).update(wnames)
                    includes.setdefault(stem, set()).update(subs)
                except Exception:
                    pass

    for _ in range(3):
        changed = False
        for stem, subs in list(includes.items()):
            cur = layouts.setdefault(stem, set())
            before = len(cur)
            for s in subs:
                if s in layouts:
                    cur.update(layouts[s])
            if len(cur) > before:
                changed = True
        if not changed:
            break

    out_path.parent.mkdir(parents=True, exist_ok=True)
    payload = {
        "layout_count": len(layouts),
        "pak_lua_module_count": len(pak_lua_modules),
        "layouts": {k: sorted(v) for k, v in sorted(layouts.items())},
        "pak_lua_modules": sorted(pak_lua_modules),
    }
    out_path.write_text(json.dumps(payload, separators=(",", ":")) + "\n", encoding="utf-8")
    print(f"Wrote {out_path} ({out_path.stat().st_size / 1024:.1f} KiB): {len(layouts)} GUI layouts, {len(pak_lua_modules)} PAK Lua modules")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--pak", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True)
    args = ap.parse_args()
    return extract_manifest(args.pak, args.out)


if __name__ == "__main__":
    sys.exit(main())
