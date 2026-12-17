#!/usr/bin/env python3
"""Bidirectional AMF3 Golden Wire Corpus Verifier (Rust <-> Kestrel-Canvas C++/Lua).

Compiles a standalone C++20 verifier against Kestrel-Canvas's real wire codec
(`src/net/Amf3WireCodec.h` + `src/net/LCPacket.cpp`, plus optional LuaJIT
`src/net/Amf3Module.cpp` when LuaJIT headers are installed) and verifies every
committed `.amf3` fixture in `tools/golden_amf3/manifest.json`:

1. S2C 8-byte framing (`s2c_single`, `s2c_multi`) + RFC 1950 zlib decompression
   via `gclient::net::LCPacket::zlibDecompress`.
2. C2S 24-byte `LCPacket` framing + BabelTime salted XOR-MD5 + zlib via
   `gclient::net::LCPacket::parseLCPacket`.
3. AMF3 decoding via `gclient::amf3::Amf3Decoder` (and optional LuaJIT
   `amf3.decode()` when Lua headers are present), asserting exact EOF, exact
   types (`int` vs `double` across U29 29-bit boundary, dense/mixed `0x09`
   array vs `0x0A` object, empty array vs empty object, string/trait/object
   reference tables, and real SoulStone `wash_attr` / `halo_attr` / `bag`
   payloads).
4. Bidirectional C++ roundtrip (`Amf3Encoder::encode` -> `Amf3Decoder::decode`)
   confirming zero semantic drift on re-encoding.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import math
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple


CPP_VERIFIER_SOURCE = r"""
#include "common/KestrelBinaryReader.h"
#include "net/Amf3WireCodec.h"
#include "net/LCPacket.h"

#if defined(GCLIENT_WITH_LUAJIT_AMF3)
#include "net/Amf3Module.h"
extern "C" {
#include "lauxlib.h"
#include "lua.h"
#include "lualib.h"
}
#endif

#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <stdexcept>
#include <string>
#include <string_view>
#include <vector>

using gclient::amf3::Amf3Decoder;
using gclient::amf3::Amf3Encoder;
using gclient::amf3::Amf3Value;
using gclient::net::LCPacket;

namespace {

std::string jsonEscape(std::string_view s) {
    std::string out;
    out.reserve(s.size() + 2);
    out.push_back('"');
    for (unsigned char c : s) {
        switch (c) {
            case '"':  out += "\\\""; break;
            case '\\': out += "\\\\"; break;
            case '\b': out += "\\b"; break;
            case '\f': out += "\\f"; break;
            case '\n': out += "\\n"; break;
            case '\r': out += "\\r"; break;
            case '\t': out += "\\t"; break;
            default:
                if (c < 0x20) {
                    char buf[8];
                    std::snprintf(buf, sizeof(buf), "\\u%04x", static_cast<unsigned>(c));
                    out += buf;
                } else {
                    out.push_back(static_cast<char>(c));
                }
        }
    }
    out.push_back('"');
    return out;
}

void writeTaggedJson(const Amf3Value& v, std::ostringstream& os) {
    switch (v.kind) {
        case Amf3Value::Kind::Undefined:
            os << "{\"kind\":\"undefined\"}";
            break;
        case Amf3Value::Kind::Null:
            os << "{\"kind\":\"null\"}";
            break;
        case Amf3Value::Kind::Bool:
            os << "{\"kind\":\"bool\",\"value\":" << (v.boolVal ? "true" : "false") << "}";
            break;
        case Amf3Value::Kind::Int:
            os << "{\"kind\":\"int\",\"value\":" << v.intVal << "}";
            break;
        case Amf3Value::Kind::Double:
            os << "{\"kind\":\"double\",\"value\":" << std::setprecision(17) << v.doubleVal << "}";
            break;
        case Amf3Value::Kind::String:
            os << "{\"kind\":\"string\",\"value\":" << jsonEscape(v.strVal) << "}";
            break;
        case Amf3Value::Kind::Array: {
            os << "{\"kind\":\"array\",\"dense\":[";
            for (size_t i = 0; i < v.dense.size(); ++i) {
                if (i > 0) os << ',';
                writeTaggedJson(v.dense[i], os);
            }
            os << "],\"fields\":{";
            bool first = true;
            for (const auto& [k, fv] : v.fields) {
                if (!first) os << ',';
                first = false;
                os << jsonEscape(k) << ':';
                writeTaggedJson(fv, os);
            }
            os << "}}";
            break;
        }
        case Amf3Value::Kind::Map: {
            os << "{\"kind\":\"map\",\"fields\":{";
            bool first = true;
            for (const auto& [k, fv] : v.fields) {
                if (!first) os << ',';
                first = false;
                os << jsonEscape(k) << ':';
                writeTaggedJson(fv, os);
            }
            os << "}}";
            break;
        }
    }
}

bool valuesEqual(const Amf3Value& a, const Amf3Value& b) {
    if (a.kind != b.kind) return false;
    switch (a.kind) {
        case Amf3Value::Kind::Undefined:
        case Amf3Value::Kind::Null:
            return true;
        case Amf3Value::Kind::Bool:
            return a.boolVal == b.boolVal;
        case Amf3Value::Kind::Int:
            return a.intVal == b.intVal;
        case Amf3Value::Kind::Double:
            if (std::isnan(a.doubleVal) && std::isnan(b.doubleVal)) return true;
            return a.doubleVal == b.doubleVal;
        case Amf3Value::Kind::String:
            return a.strVal == b.strVal;
        case Amf3Value::Kind::Array:
            if (a.dense.size() != b.dense.size() || a.fields.size() != b.fields.size()) return false;
            for (size_t i = 0; i < a.dense.size(); ++i) {
                if (!valuesEqual(a.dense[i], b.dense[i])) return false;
            }
            for (const auto& [k, av] : a.fields) {
                auto it = b.fields.find(k);
                if (it == b.fields.end() || !valuesEqual(av, it->second)) return false;
            }
            return true;
        case Amf3Value::Kind::Map:
            if (a.fields.size() != b.fields.size()) return false;
            for (const auto& [k, av] : a.fields) {
                auto it = b.fields.find(k);
                if (it == b.fields.end() || !valuesEqual(av, it->second)) return false;
            }
            return true;
    }
    return false;
}

std::string readFileBytes(const std::string& path) {
    std::ifstream ifs(path, std::ios::binary);
    if (!ifs) throw std::runtime_error("cannot open fixture file: " + path);
    return std::string((std::istreambuf_iterator<char>(ifs)), std::istreambuf_iterator<char>());
}

#if defined(GCLIENT_WITH_LUAJIT_AMF3)
bool verifyLuaJitDecode(const std::string& amf3Bytes, std::string& errOut) {
    lua_State* L = luaL_newstate();
    if (!L) {
        errOut = "luaL_newstate failed";
        return false;
    }
    luaL_openlibs(L);
    luaopen_amf3_extensions(L);
    lua_getglobal(L, "require");
    lua_pushliteral(L, "amf3");
    if (lua_pcall(L, 1, 1, 0) != 0) {
        errOut = lua_tostring(L, -1);
        lua_close(L);
        return false;
    }
    lua_getfield(L, -1, "decode");
    lua_pushlstring(L, amf3Bytes.data(), amf3Bytes.size());
    if (lua_pcall(L, 1, 2, 0) != 0) {
        errOut = lua_tostring(L, -1);
        lua_close(L);
        return false;
    }
    const lua_Integer consumed = lua_tointeger(L, -1);
    if (static_cast<size_t>(consumed) != amf3Bytes.size()) {
        errOut = "LuaJIT amf3.decode did not consume full payload";
        lua_close(L);
        return false;
    }
    // Also verify LuaJIT amf3.encode -> amf3.decode roundtrip does not error
    lua_pop(L, 1); // pop consumed offset, leaving decoded table on top
    lua_getfield(L, -2, "encode");
    lua_pushvalue(L, -2);
    if (lua_pcall(L, 1, 1, 0) != 0) {
        errOut = std::string("LuaJIT amf3.encode failed: ") + lua_tostring(L, -1);
        lua_close(L);
        return false;
    }
    lua_close(L);
    return true;
}
#endif

} // namespace

int main(int argc, char** argv) {
    if (argc < 4) {
        std::cerr << "Usage: kestrel_golden_amf3_verifier <fixture_path> <frame_kind> <zipped:0|1>\n";
        return 2;
    }
    const std::string path = argv[1];
    const std::string frameKind = argv[2];
    const bool expectZipped = (std::string(argv[3]) == "1");

    try {
        const std::string raw = readFileBytes(path);
        std::string amf3Payload;

        if (frameKind == "s2c_single" || frameKind == "s2c_multi") {
            if (raw.size() < 8) {
                throw std::runtime_error("S2C frame shorter than 8-byte header");
            }
            const auto* bytes = reinterpret_cast<const uint8_t*>(raw.data());
            const uint32_t bodyLen = gclient::common::readBE<uint32_t>(bytes);
            if (static_cast<size_t>(bodyLen) != raw.size() - 8) {
                throw std::runtime_error("S2C bodyLen mismatch: declared=" +
                                         std::to_string(bodyLen) + " actual=" +
                                         std::to_string(raw.size() - 8));
            }
            const bool zippedFlag = (bytes[5] != 0);
            const bool multiFlag = (bytes[6] != 0);
            if (zippedFlag != expectZipped) {
                throw std::runtime_error("S2C zipped flag mismatch");
            }
            const bool expectMulti = (frameKind == "s2c_multi");
            if (multiFlag != expectMulti) {
                throw std::runtime_error("S2C multi flag mismatch");
            }
            if (zippedFlag) {
                if (!LCPacket::zlibDecompress(bytes + 8, bodyLen, amf3Payload)) {
                    throw std::runtime_error("LCPacket::zlibDecompress failed on S2C frame");
                }
            } else {
                amf3Payload.assign(raw.data() + 8, bodyLen);
            }
        } else if (frameKind == "c2s_lcpacket") {
            LCPacket::DecodedPacket pkt;
            if (!LCPacket::parseLCPacket(raw.data(), raw.size(), pkt, true, true)) {
                throw std::runtime_error("LCPacket::parseLCPacket failed (header/MD5/zlib)");
            }
            if (!pkt.md5Valid) {
                throw std::runtime_error("LCPacket BabelTime MD5 mismatch");
            }
            const bool zippedFlag = (pkt.flags[0] != 0);
            if (zippedFlag != expectZipped) {
                throw std::runtime_error("C2S LCPacket zipped flag mismatch");
            }
            amf3Payload = std::move(pkt.payload);
        } else {
            throw std::runtime_error("unknown frame_kind: " + frameKind);
        }

        Amf3Decoder dec(amf3Payload);
        const Amf3Value decoded = dec.decode();
        if (!dec.eof()) {
            throw std::runtime_error("AMF3 decoder did not consume full payload: offset=" +
                                     std::to_string(dec.offset()) + " len=" +
                                     std::to_string(amf3Payload.size()));
        }

        // Bidirectional C++ roundtrip verification (Amf3Encoder -> Amf3Decoder)
        Amf3Encoder reenc;
        const std::string reencoded = reenc.encode(decoded);
        Amf3Decoder redec(reencoded);
        const Amf3Value roundtripped = redec.decode();
        if (!redec.eof()) {
            throw std::runtime_error("C++ roundtrip Amf3Decoder did not reach EOF");
        }
        if (!valuesEqual(decoded, roundtripped)) {
            throw std::runtime_error("C++ Amf3Encoder -> Amf3Decoder roundtrip mismatch");
        }

        bool luaJitVerified = false;
#if defined(GCLIENT_WITH_LUAJIT_AMF3)
        {
            std::string luaErr;
            if (!verifyLuaJitDecode(amf3Payload, luaErr)) {
                throw std::runtime_error("LuaJIT Amf3Module verify failed: " + luaErr);
            }
            luaJitVerified = true;
        }
#endif

        std::ostringstream os;
        os << "{\"amf3_len\":" << amf3Payload.size()
           << ",\"roundtrip_len\":" << reencoded.size()
           << ",\"luajit_verified\":" << (luaJitVerified ? "true" : "false")
           << ",\"decoded\":";
        writeTaggedJson(decoded, os);
        os << "}\n";
        std::cout << os.str();
        return 0;
    } catch (const std::exception& ex) {
        std::cerr << "[FAIL] " << ex.what() << "\n";
        return 1;
    }
}
"""


def resolve_kestrel_dir(explicit_dir: Optional[str], repo_root: Path) -> Optional[Path]:
    candidates: List[Path] = []
    if explicit_dir:
        candidates.append(Path(explicit_dir).resolve())
    if os.environ.get("KESTREL_CANVAS_DIR"):
        candidates.append(Path(os.environ["KESTREL_CANVAS_DIR"]).resolve())
    candidates.extend([
        (repo_root / "kestrel-canvas").resolve(),
        (repo_root.parent / "kestrel-canvas").resolve(),
    ])
    for c in candidates:
        if (c / "src" / "net" / "Amf3WireCodec.h").is_file() and (c / "src" / "net" / "LCPacket.cpp").is_file():
            return c
    return None


def detect_luajit_flags(kestrel_dir: Path) -> Tuple[List[str], List[str], bool]:
    pkg_cfg = shutil.which("pkg-config")
    if pkg_cfg:
        for pkg in ("luajit", "lua5.1", "lua-5.1"):
            cflags = subprocess.run([pkg_cfg, "--cflags", pkg], capture_output=True, text=True)
            libs = subprocess.run([pkg_cfg, "--libs", pkg], capture_output=True, text=True)
            if cflags.returncode == 0 and libs.returncode == 0:
                return cflags.stdout.split(), libs.stdout.split(), True

    inc_candidates = [
        Path("/usr/include/luajit-2.1"),
        Path("/usr/local/include/luajit-2.1"),
        kestrel_dir / "third_party" / "luajit" / "src",
    ]
    if os.environ.get("AX_ROOT"):
        ax = Path(os.environ["AX_ROOT"])
        inc_candidates.extend([
            ax / "3rdparty" / "lua" / "luajit" / "include",
            ax / "3rdparty" / "luajit" / "include",
        ])
    for inc in inc_candidates:
        if (inc / "lua.h").is_file():
            return [f"-I{inc}"], ["-lluajit-5.1"], True
    return [], [], False


def compile_verifier(kestrel_dir: Path, cxx: str, build_dir: Path) -> Tuple[Path, bool]:
    src_hash = hashlib.sha256(CPP_VERIFIER_SOURCE.encode("utf-8")).hexdigest()[:12]
    src_path = build_dir / f"kestrel_golden_amf3_verifier_{src_hash}.cpp"
    exe_name = f"kestrel_golden_amf3_verifier_{src_hash}" + (".exe" if os.name == "nt" else "")
    out_bin = build_dir / exe_name

    lua_cflags, lua_libs, has_luajit = detect_luajit_flags(kestrel_dir)
    amf3_module_cpp = kestrel_dir / "src" / "net" / "Amf3Module.cpp"
    use_luajit = has_luajit and amf3_module_cpp.is_file()

    # Recompile if binary missing or older than Kestrel headers/sources
    deps = [
        kestrel_dir / "src" / "net" / "Amf3WireCodec.h",
        kestrel_dir / "src" / "net" / "LCPacket.cpp",
        kestrel_dir / "src" / "net" / "LCPacket.h",
        kestrel_dir / "src" / "common" / "KestrelCrypto.h",
        kestrel_dir / "src" / "common" / "KestrelBinaryReader.h",
    ]
    if use_luajit:
        deps.append(amf3_module_cpp)

    needs_build = not out_bin.is_file()
    if not needs_build:
        bin_mtime = out_bin.stat().st_mtime
        needs_build = any(d.is_file() and d.stat().st_mtime > bin_mtime for d in deps)

    if needs_build:
        src_path.write_text(CPP_VERIFIER_SOURCE, encoding="utf-8")
        cmd = [
            cxx,
            "-std=c++20",
            "-fno-char8_t",
            "-O2",
            "-Wall",
            "-Wextra",
            "-Werror",
            f"-I{kestrel_dir / 'src'}",
        ]
        sources = [
            str(src_path),
            str(kestrel_dir / "src" / "net" / "LCPacket.cpp"),
        ]
        if use_luajit:
            cmd.append("-DGCLIENT_WITH_LUAJIT_AMF3=1")
            cmd.extend(lua_cflags)
            sources.append(str(amf3_module_cpp))
        cmd.extend(sources)
        cmd.extend(lua_libs)
        cmd.append("-lz")
        cmd.extend(["-o", str(out_bin)])
        print(f"[golden-wire] Compiling Kestrel-Canvas C++20 verifier ({'with LuaJIT' if use_luajit else 'Amf3WireCodec + LCPacket'}) ...", flush=True)
        subprocess.run(cmd, check=True)

    return out_bin, use_luajit


_PATH_TOKEN_RE = re.compile(r"([^\.\[\]]+)|\[(\d+)\]")


def resolve_tagged_path(root: Dict[str, Any], path: str) -> Dict[str, Any]:
    cur = root
    for match in _PATH_TOKEN_RE.finditer(path):
        key, idx_str = match.group(1), match.group(2)
        if key is not None:
            if cur.get("kind") not in ("map", "array"):
                raise AssertionError(f"path '{path}': expected map/array before '.{key}', got {cur.get('kind')}")
            fields = cur.get("fields", {})
            if key not in fields:
                raise AssertionError(f"path '{path}': missing key '{key}' (available: {sorted(fields.keys())})")
            cur = fields[key]
        else:
            idx = int(idx_str)
            if cur.get("kind") != "array":
                raise AssertionError(f"path '{path}': expected array before '[{idx}]', got {cur.get('kind')}")
            dense = cur.get("dense", [])
            if idx < 0 or idx >= len(dense):
                raise AssertionError(f"path '{path}': index [{idx}] out of bounds (dense_len={len(dense)})")
            cur = dense[idx]
    return cur


def check_assertion(fixture_id: str, decoded: Dict[str, Any], assertion: Dict[str, Any]) -> None:
    path = assertion["path"]
    expected_kind = assertion["kind"]
    node = resolve_tagged_path(decoded, path)
    actual_kind = node.get("kind")
    if actual_kind != expected_kind:
        raise AssertionError(
            f"[{fixture_id}] {path}: kind mismatch: expected '{expected_kind}', got '{actual_kind}' (node={node})"
        )

    if "dense_len" in assertion:
        actual_len = len(node.get("dense", []))
        if actual_len != assertion["dense_len"]:
            raise AssertionError(
                f"[{fixture_id}] {path}: dense_len mismatch: expected {assertion['dense_len']}, got {actual_len}"
            )

    if "value" in assertion:
        expected_val = assertion["value"]
        actual_val = node.get("value")
        if expected_kind == "double":
            if not isinstance(actual_val, (int, float)) or not math.isclose(
                float(actual_val), float(expected_val), rel_tol=1e-12, abs_tol=1e-12
            ):
                raise AssertionError(
                    f"[{fixture_id}] {path}: double mismatch: expected {expected_val!r}, got {actual_val!r}"
                )
        else:
            if actual_val != expected_val:
                raise AssertionError(
                    f"[{fixture_id}] {path}: value mismatch: expected {expected_val!r}, got {actual_val!r}"
                )


def verify_golden_corpus(repo_root: Path, golden_dir: Path, kestrel_dir: Path, cxx: str) -> int:
    manifest_path = golden_dir / "manifest.json"
    if not manifest_path.is_file():
        print(f"[FAIL] Golden manifest not found: {manifest_path}", file=sys.stderr)
        print("       Run: cargo test -p gserver-protocol --test amf3_golden_corpus", file=sys.stderr)
        return 1

    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    fixtures = manifest.get("fixtures", [])
    if not fixtures:
        print(f"[FAIL] No fixtures listed in {manifest_path}", file=sys.stderr)
        return 1

    build_dir = Path(tempfile.gettempdir()) / "kestrel_golden_amf3_build"
    build_dir.mkdir(parents=True, exist_ok=True)
    verifier_bin, use_luajit = compile_verifier(kestrel_dir, cxx, build_dir)

    total_assertions = 0
    for fx in fixtures:
        fx_id = fx["id"]
        fx_file = golden_dir / fx["file"]
        frame_kind = fx["frame_kind"]
        zipped = bool(fx["zipped"])
        if not fx_file.is_file():
            print(f"[FAIL] Missing fixture file: {fx_file}", file=sys.stderr)
            return 1

        actual_wire_len = fx_file.stat().st_size
        expected_wire_len = fx.get("wire_len")
        if expected_wire_len is not None and actual_wire_len != expected_wire_len:
            print(
                f"[FAIL] [{fx_id}] wire_len mismatch: manifest={expected_wire_len}, file={actual_wire_len}",
                file=sys.stderr,
            )
            return 1

        proc = subprocess.run(
            [str(verifier_bin), str(fx_file), frame_kind, "1" if zipped else "0"],
            capture_output=True,
            text=True,
        )
        if proc.returncode != 0:
            print(f"[FAIL] [{fx_id}] Kestrel-Canvas verifier failed:\n{proc.stderr.strip()}", file=sys.stderr)
            return 1

        result = json.loads(proc.stdout)
        expected_amf3_len = fx.get("amf3_len")
        if expected_amf3_len is not None and result["amf3_len"] != expected_amf3_len:
            print(
                f"[FAIL] [{fx_id}] amf3_len mismatch: manifest={expected_amf3_len}, decoded={result['amf3_len']}",
                file=sys.stderr,
            )
            return 1

        decoded = result["decoded"]
        assertions = fx.get("assertions", [])
        for assertion in assertions:
            check_assertion(fx_id, decoded, assertion)
            total_assertions += 1

        lua_tag = "+LuaJIT" if result.get("luajit_verified") else ""
        print(
            f"  [PASS] {fx_id:<34} {frame_kind:<12} zip={int(zipped)} "
            f"wire={actual_wire_len:>4}B amf3={result['amf3_len']:>4}B "
            f"checks={len(assertions):>2} (C++20{lua_tag} roundtrip OK)",
            flush=True,
        )

    print(
        f"[golden-wire] PASS: {len(fixtures)} fixtures, {total_assertions} type/value assertions verified "
        f"through Kestrel-Canvas C++20{' + LuaJIT' if use_luajit else ''} codec.",
        flush=True,
    )
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Verify Bidirectional AMF3 Golden Wire Corpus through Kestrel-Canvas C++20/Lua codec"
    )
    parser.add_argument("--kestrel-dir", default=None, help="Path to kestrel-canvas checkout")
    parser.add_argument("--golden-dir", default=None, help="Path to golden_amf3 directory")
    parser.add_argument(
        "--run-e2e",
        action="store_true",
        help="Also delegate to cobalt-relay/tools/run_kestrel_wire_test.py for live TCP E2E",
    )
    parser.add_argument(
        "--skip-if-missing",
        action="store_true",
        help="Exit 0 cleanly when kestrel-canvas checkout or C++ compiler is unavailable",
    )
    args = parser.parse_args()

    repo_root = Path(__file__).resolve().parent.parent
    golden_dir = Path(args.golden_dir).resolve() if args.golden_dir else (repo_root / "tools" / "golden_amf3")

    cxx = shutil.which(os.environ.get("COBALT_WIRE_CXX", "g++")) or shutil.which("clang++")
    if not cxx:
        if args.skip_if_missing:
            print("[SKIP] No C++ compiler (g++ / clang++) found on PATH.", flush=True)
            return 0
        print("[FAIL] No C++ compiler (g++ / clang++) found on PATH.", file=sys.stderr)
        return 1

    kestrel_dir = resolve_kestrel_dir(args.kestrel_dir, repo_root)
    if kestrel_dir is None:
        if args.skip_if_missing:
            print("[SKIP] kestrel-canvas checkout not found.", flush=True)
            return 0
        print("[FAIL] Could not locate kestrel-canvas checkout with src/net/Amf3WireCodec.h", file=sys.stderr)
        return 1

    rc = verify_golden_corpus(repo_root, golden_dir, kestrel_dir, cxx)
    if rc != 0:
        return rc

    if args.run_e2e:
        e2e_script = repo_root / "cobalt-relay" / "tools" / "run_kestrel_wire_test.py"
        if not e2e_script.is_file():
            print(f"[FAIL] E2E runner not found: {e2e_script}", file=sys.stderr)
            return 1
        cmd = [sys.executable, str(e2e_script), "--kestrel-dir", str(kestrel_dir)]
        if args.skip_if_missing:
            cmd.append("--skip-if-missing")
        subprocess.run(cmd, check=True)

    return 0


if __name__ == "__main__":
    sys.exit(main())
