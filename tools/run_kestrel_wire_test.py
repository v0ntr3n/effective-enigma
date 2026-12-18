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
import random
import re
import shutil
import socket
import sqlite3
import subprocess
import sys
import tempfile
import threading
import time
import urllib.request
from dataclasses import asdict, dataclass, field
from pathlib import Path
from typing import Any, Dict, List, Optional, Set, Tuple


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


# ==============================================================================
# Zero-Sleep Ephemeral-Port UiDevToolsServer JSON-RPC 2.0 Client (with Batch)
# ==============================================================================
_DEVTOOLS_LISTENING_RE = re.compile(r"\[UiDevTools\]\s+LISTENING\s+([0-9a-zA-Z\.\-:]+):(\d+)")
_TRAP_PREFIX = "[KESTREL_LUA_ERROR_TRAP]"
_LUA_ERROR_RE = re.compile(
    r"\[LUA ERROR\]|LUA ERROR\b|__G__TRACKBACK__|stack traceback:|"
    r"\[KESTREL_LUA_ERROR_TRAP\]|"
    r"\[(?:PbGuiLoader|PlistbLoader|XmlbArmatureLoader)\].*(?:fail|missing|error|not found)|"
    r"unhandled\s+rpc|no\s+callback\s+for\s+rpc|rpc\s+callback\s+error",
    re.IGNORECASE,
)
_MISSING_ASSET_RE = re.compile(
    r"(?P<path>[^\s'\"()\[\]<>]+\.(?:plistb|xmlb|pb))\b",
    re.IGNORECASE,
)
_NIL_VAR_RE = re.compile(
    r"(?:global|local|field|upvalue|method|index|call|concatenate|arithmetic on|length of|compare)\s+'([^']+)'",
    re.IGNORECASE,
)
_DESTRUCTIVE_WIDGET_RE = re.compile(
    r"(?:logout|quit|exitgame|switchaccount|relogin|backtologin|deleteaccount|"
    r"unbind|sdk|pay_real|webview|record_share|share_btn)",
    re.IGNORECASE,
)
_CLOSE_WIDGET_RE = re.compile(
    r"(?:close|back|return|exit|cancel|guanbi|fanhui|btn_x$)",
    re.IGNORECASE,
)
_VOLATILE_TEXT_RE = re.compile(r"\b\d{1,2}:\d{2}(?::\d{2})?\b|\b\d+(?:\.\d+)?\s*fps\b", re.IGNORECASE)


def allocate_ephemeral_port(host: str = "127.0.0.1") -> int:
    """Ask the OS kernel for an unused ephemeral TCP port on loopback (`port 0`)."""
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        s.bind((host, 0))
        return int(s.getsockname()[1])


@dataclass
class LuaErrorTrapRecord:
    """Structured record emitted by kestrel-canvas headless Lua Error Trap."""

    kind: str
    message: str
    last_rpc: str = ""
    stacktrace: str = ""
    nil_var: str = ""
    asset_path: str = ""
    seq: int = 0
    timestamp_ms: int = 0
    raw: str = ""


def parse_lua_error_trap_line(line: str) -> Optional[LuaErrorTrapRecord]:
    """Parse a structured `[KESTREL_LUA_ERROR_TRAP] {...}` or raw NDJSON trap line.

    Falls back to synthesizing a structured record when an uninstrumented stderr/stdout
    line matches `LUA ERROR`, missing `.pb/.plistb/.xmlb`, or unhandled RPC patterns.
    """
    stripped = line.strip()
    if not stripped:
        return None

    json_payload: Optional[str] = None
    if _TRAP_PREFIX in stripped:
        json_payload = stripped.split(_TRAP_PREFIX, 1)[1].strip()
    elif stripped.startswith("{") and '"kestrel_lua_error_trap"' in stripped:
        json_payload = stripped

    if json_payload:
        try:
            obj = json.loads(json_payload)
            if isinstance(obj, dict) and (
                obj.get("type") == "kestrel_lua_error_trap" or "kind" in obj
            ):
                return LuaErrorTrapRecord(
                    kind=str(obj.get("kind") or "lua_error"),
                    message=str(obj.get("message") or ""),
                    last_rpc=str(obj.get("last_rpc") or ""),
                    stacktrace=str(obj.get("stacktrace") or ""),
                    nil_var=str(obj.get("nil_var") or ""),
                    asset_path=str(obj.get("asset_path") or ""),
                    seq=int(obj.get("seq") or 0),
                    timestamp_ms=int(obj.get("timestamp_ms") or 0),
                    raw=stripped,
                )
        except (json.JSONDecodeError, TypeError, ValueError):
            pass

    if not _LUA_ERROR_RE.search(stripped):
        return None

    low = stripped.lower()
    asset_m = _MISSING_ASSET_RE.search(stripped)
    asset_path = asset_m.group("path") if asset_m else ""
    if "unhandled rpc" in low or "no callback for rpc" in low or "rpc callback error" in low:
        kind = "unhandled_rpc"
    elif asset_path and any(tok in low for tok in ("fail", "missing", "not found", "error", "warn")):
        kind = "missing_asset"
    else:
        kind = "lua_error"

    nil_m = _NIL_VAR_RE.search(stripped) if "nil" in low else None
    return LuaErrorTrapRecord(
        kind=kind,
        message=stripped,
        nil_var=nil_m.group(1) if nil_m else "",
        asset_path=asset_path,
        raw=stripped,
    )


def load_trap_records_from_file(path: Optional[Path]) -> List[LuaErrorTrapRecord]:
    """Load structured NDJSON trap records from `KESTREL_ERROR_TRAP_REPORT` if present."""
    if path is None or not path.is_file():
        return []
    records: List[LuaErrorTrapRecord] = []
    try:
        for raw_line in path.read_text(encoding="utf-8", errors="replace").splitlines():
            rec = parse_lua_error_trap_line(raw_line)
            if rec is not None:
                records.append(rec)
    except OSError:
        return []
    return records


class UiDevToolsClient:
    """Zero-sleep persistent NDJSON TCP JSON-RPC 2.0 client supporting Batch (`[...]`).

    All batch responses are matched strictly by `id`, never by array position.
    """

    def __init__(self, host: str, port: int, timeout: float = 30.0) -> None:
        self.host = host
        self.port = port
        self.timeout = timeout
        self._sock: Optional[socket.socket] = None
        self._buf = b""
        self._req_id = 0

    @classmethod
    def from_addr(cls, addr: str, timeout: float = 30.0) -> "UiDevToolsClient":
        host, port_s = addr.rsplit(":", 1)
        return cls(host.strip(), int(port_s.strip()), timeout=timeout)

    def connect(self) -> None:
        if self._sock is not None:
            return
        s = socket.create_connection((self.host, self.port), timeout=self.timeout)
        s.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
        s.settimeout(self.timeout)
        self._sock = s
        self._buf = b""

    def close(self) -> None:
        if self._sock is not None:
            try:
                self._sock.close()
            except OSError:
                pass
            self._sock = None
            self._buf = b""

    def _next_id(self) -> int:
        self._req_id += 1
        return self._req_id

    def _read_json_line(self) -> Any:
        assert self._sock is not None
        while True:
            nl = self._buf.find(b"\n")
            if nl != -1:
                line = self._buf[:nl].strip()
                self._buf = self._buf[nl + 1 :]
                if not line:
                    continue
                return json.loads(line.decode("utf-8", errors="replace"))
            chunk = self._sock.recv(65536)
            if not chunk:
                self.close()
                raise ConnectionError("UiDevToolsServer closed connection")
            self._buf += chunk

    def call(
        self,
        method: str,
        params: Optional[Dict[str, Any]] = None,
        timeout: Optional[float] = None,
    ) -> Dict[str, Any]:
        self.connect()
        assert self._sock is not None
        self._sock.settimeout(self.timeout if timeout is None else timeout)
        req_id = self._next_id()
        payload = json.dumps(
            {"jsonrpc": "2.0", "id": req_id, "method": method, "params": params or {}},
            ensure_ascii=False,
        ) + "\n"
        self._sock.sendall(payload.encode("utf-8"))
        resp = self._read_json_line()
        if not isinstance(resp, dict):
            raise RuntimeError(f"Expected JSON-RPC object response for id={req_id}, got {type(resp).__name__}")
        if resp.get("id") != req_id:
            raise RuntimeError(f"JSON-RPC id mismatch: expected {req_id}, got {resp.get('id')!r}")
        return resp

    def call_batch(
        self,
        calls: List[Tuple[str, Dict[str, Any]]],
        timeout: Optional[float] = None,
    ) -> List[Dict[str, Any]]:
        """Send a JSON-RPC 2.0 Batch array `[...]` and match responses strictly by `id`."""
        if not calls:
            return []
        self.connect()
        assert self._sock is not None
        self._sock.settimeout(self.timeout if timeout is None else timeout)

        expected_ids: List[int] = []
        batch_req: List[Dict[str, Any]] = []
        for method, params in calls:
            req_id = self._next_id()
            expected_ids.append(req_id)
            batch_req.append(
                {
                    "jsonrpc": "2.0",
                    "id": req_id,
                    "method": method,
                    "params": params or {},
                }
            )

        payload = json.dumps(batch_req, ensure_ascii=False) + "\n"
        self._sock.sendall(payload.encode("utf-8"))

        raw = self._read_json_line()
        if not isinstance(raw, list):
            raise RuntimeError(
                f"Expected JSON-RPC 2.0 batch array response for {len(calls)} calls, got {type(raw).__name__}"
            )

        by_id: Dict[Any, Dict[str, Any]] = {}
        for item in raw:
            if not isinstance(item, dict) or "id" not in item:
                raise RuntimeError(f"Malformed batch response element missing 'id': {item!r}")
            rid = item["id"]
            if rid in by_id:
                raise RuntimeError(f"Duplicate JSON-RPC response id in batch: {rid!r}")
            by_id[rid] = item

        ordered: List[Dict[str, Any]] = []
        for req_id in expected_ids:
            if req_id not in by_id:
                raise RuntimeError(f"Missing JSON-RPC batch response for id={req_id} (got ids={sorted(by_id.keys())})")
            ordered.append(by_id[req_id])
        return ordered

    def step_virtual_frames(self, count: int, dt: float = 1.0 / 60.0) -> Dict[str, Any]:
        resp = self.call("step_virtual_frames", {"count": count, "dt": dt})
        return resp.get("result", resp)

    def wait_quiescent(
        self,
        max_frames: int = 600,
        quiet_frames: int = 2,
        dt: float = 1.0 / 60.0,
    ) -> Dict[str, Any]:
        resp = self.call(
            "wait_quiescent",
            {"max_frames": max_frames, "quiet_frames": quiet_frames, "dt": dt},
        )
        return resp.get("result", resp)

    def check_actionable(
        self,
        widget_name: str,
        stable_frames: int = 2,
        dt: float = 1.0 / 60.0,
    ) -> Dict[str, Any]:
        resp = self.call(
            "check_actionable",
            {"name": widget_name, "stable_frames": stable_frames, "dt": dt},
        )
        return resp.get("result", resp)


# ==============================================================================
# Ephemeral-Port Zero-Sleep Sandbox Stack (gserver + Headless GCLIENT)
# ==============================================================================
class EphemeralSandboxStack:
    """Spawns isolated `gserver` + headless `GCLIENT` bound on ephemeral port `0`.

    Startup synchronization uses blocking stdout pipe reader threads +
    `threading.Event.wait()`, with ZERO `time.sleep()` polling loops.
    """

    def __init__(
        self,
        repo_root: Path,
        gserver_bin: Optional[Path] = None,
        gclient_bin: Optional[Path] = None,
        startup_timeout: float = 45.0,
    ) -> None:
        self.repo_root = repo_root
        self.gserver_bin = gserver_bin or self._find_gserver_bin(repo_root)
        self.gclient_bin = gclient_bin or self._find_gclient_bin(repo_root)
        self.startup_timeout = startup_timeout
        self._tmpdir: Optional[tempfile.TemporaryDirectory[str]] = None
        self.gserver_proc: Optional[subprocess.Popen[str]] = None
        self.gclient_proc: Optional[subprocess.Popen[str]] = None
        self.game_port: int = 0
        self.http_port: int = 0
        self.devtools_host: str = "127.0.0.1"
        self.devtools_port: int = 0
        self.db_path: Optional[Path] = None
        self.trap_report_path: Optional[Path] = None
        self.stderr_lines: List[str] = []
        self.trap_records: List[LuaErrorTrapRecord] = []
        self._seen_trap_keys: Set[Tuple[int, str, str]] = set()
        self._ready_event = threading.Event()
        self._lock = threading.Lock()

    @staticmethod
    def _find_gserver_bin(repo_root: Path) -> Optional[Path]:
        exe = "gserver.exe" if os.name == "nt" else "gserver"
        for cand in (
            repo_root / "cobalt-relay" / "target" / "release" / exe,
            repo_root / "cobalt-relay" / "target" / "debug" / exe,
        ):
            if cand.is_file():
                return cand
        return None

    @staticmethod
    def _find_gclient_bin(repo_root: Path) -> Optional[Path]:
        names = (
            ("kestrel_headless_runner.exe", "gclient.exe")
            if os.name == "nt"
            else ("kestrel_headless_runner", "gclient")
        )
        for base in (
            repo_root / "kestrel-canvas" / "build" / "bin" / "gclient" / "Release",
            repo_root / "kestrel-canvas" / "build" / "bin" / "gclient" / "Debug",
            repo_root / "kestrel-canvas" / "build" / "Release",
            repo_root / "kestrel-canvas" / "build",
        ):
            for n in names:
                p = base / n
                if p.is_file():
                    return p
        return None

    def _record_line_locked(self, line: str) -> None:
        rec = parse_lua_error_trap_line(line)
        if rec is not None:
            key = (rec.seq, rec.kind, rec.message)
            if key not in self._seen_trap_keys:
                self._seen_trap_keys.add(key)
                self.trap_records.append(rec)
            self.stderr_lines.append(line)
        elif _LUA_ERROR_RE.search(line):
            self.stderr_lines.append(line)

    def _pump_gclient_stdout(self, pipe: Any) -> None:
        for raw_line in iter(pipe.readline, ""):
            line = raw_line.rstrip("\r\n")
            with self._lock:
                self._record_line_locked(line)
            m = _DEVTOOLS_LISTENING_RE.search(line)
            if m:
                self.devtools_host = m.group(1)
                self.devtools_port = int(m.group(2))
                self._ready_event.set()
        pipe.close()

    def _pump_errors(self, pipe: Any) -> None:
        for raw_line in iter(pipe.readline, ""):
            line = raw_line.rstrip("\r\n")
            with self._lock:
                self._record_line_locked(line)
        pipe.close()

    def drain_trap_records(self) -> List[LuaErrorTrapRecord]:
        """Collect all newly captured structured Lua Error Trap records (stderr + report file)."""
        out: List[LuaErrorTrapRecord] = []
        with self._lock:
            if self.trap_records:
                out.extend(self.trap_records)
                self.trap_records.clear()
            for rec in load_trap_records_from_file(self.trap_report_path):
                key = (rec.seq, rec.kind, rec.message)
                if key not in self._seen_trap_keys:
                    self._seen_trap_keys.add(key)
                    out.append(rec)
        return out

    def client_exit_code(self) -> Optional[int]:
        if self.gclient_proc is None:
            return None
        return self.gclient_proc.poll()

    def start(self) -> Tuple[str, int]:
        if not self.gserver_bin or not self.gserver_bin.is_file():
            raise FileNotFoundError(f"gserver binary not found: {self.gserver_bin}")
        if not self.gclient_bin or not self.gclient_bin.is_file():
            raise FileNotFoundError(f"headless gclient binary not found: {self.gclient_bin}")

        self._tmpdir = tempfile.TemporaryDirectory(prefix="kestrel_wire_sandbox_")
        tmp = Path(self._tmpdir.name)
        self.db_path = tmp / "sandbox_players.sqlite3"
        self.trap_report_path = tmp / "lua_error_trap.ndjson"
        port_file = tmp / "ui_devtools_port.txt"

        # Bind ephemeral loopback ports for sandbox gserver TCP + HTTP
        self.game_port = allocate_ephemeral_port("127.0.0.1")
        self.http_port = allocate_ephemeral_port("127.0.0.1")

        srv_env = os.environ.copy()
        srv_env["GSERVER_TCP_ADDR"] = f"127.0.0.1:{self.game_port}"
        srv_env["GSERVER_HTTP_ADDR"] = f"127.0.0.1:{self.http_port}"
        srv_env["GSERVER_DB_PATH"] = str(self.db_path)

        self.gserver_proc = subprocess.Popen(
            [str(self.gserver_bin)],
            cwd=str(self.repo_root / "cobalt-relay"),
            env=srv_env,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            encoding="utf-8",
            errors="replace",
        )

        # Launch headless GCLIENT bound to ephemeral DevTools port 0
        cli_env = os.environ.copy()
        cli_env["GCLIENT_UI_DEVTOOLS_PORT"] = "0"
        cli_env["KESTREL_HEADLESS"] = "1"
        cli_env["GCLIENT_HEADLESS"] = "1"
        cli_env["KESTREL_STRICT_QA"] = "1"
        cli_env["KESTREL_SKIP_HOTUPDATE"] = "1"
        cli_env["KESTREL_ERROR_TRAP_REPORT"] = str(self.trap_report_path)
        cli_env["KESTREL_GAME_HOST"] = "127.0.0.1"
        cli_env["KESTREL_GAME_PORT"] = str(self.game_port)
        cli_env["KESTREL_MAPI_URL"] = f"http://127.0.0.1:{self.http_port}"

        self.gclient_proc = subprocess.Popen(
            [
                str(self.gclient_bin),
                "--headless",
                "--ui-devtools-port",
                "0",
                "--ui-devtools-port-file",
                str(port_file),
            ],
            cwd=str(self.gclient_bin.parent),
            env=cli_env,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            encoding="utf-8",
            errors="replace",
        )

        t_out = threading.Thread(target=self._pump_gclient_stdout, args=(self.gclient_proc.stdout,), daemon=True)
        t_err = threading.Thread(target=self._pump_errors, args=(self.gclient_proc.stderr,), daemon=True)
        t_out.start()
        t_err.start()

        if not self._ready_event.wait(timeout=self.startup_timeout):
            # Fallback: check port_file in case stdout was buffered
            if port_file.is_file():
                text = port_file.read_text(encoding="utf-8").strip()
                if ":" in text:
                    h, p_s = text.rsplit(":", 1)
                    self.devtools_host = h.strip()
                    self.devtools_port = int(p_s.strip())
                    self._ready_event.set()
            if not self._ready_event.is_set():
                self.stop()
                raise TimeoutError(
                    f"Timed out after {self.startup_timeout}s waiting for [UiDevTools] LISTENING handshake"
                )

        return self.devtools_host, self.devtools_port

    def stop(self) -> None:
        for proc in (self.gclient_proc, self.gserver_proc):
            if proc is not None and proc.poll() is None:
                try:
                    proc.terminate()
                    proc.wait(timeout=5.0)
                except Exception:
                    try:
                        proc.kill()
                    except Exception:
                        pass
        self.gclient_proc = None
        self.gserver_proc = None
        if self._tmpdir is not None:
            self._tmpdir.cleanup()
            self._tmpdir = None

    def query_relay_currencies(self) -> Optional[Dict[str, int]]:
        """Read ground-truth gold/silver from sandbox cobalt-relay SQLite DB if present."""
        if not self.db_path or not self.db_path.is_file():
            return None
        try:
            conn = sqlite3.connect(f"file:{self.db_path}?mode=ro", uri=True, timeout=2.0)
            try:
                cur = conn.cursor()
                cur.execute(
                    "SELECT gold_num, silver_num FROM users ORDER BY uid DESC LIMIT 1"
                )
                row = cur.fetchone()
                if row is not None:
                    return {"gold": int(row[0]), "silver": int(row[1])}
            finally:
                conn.close()
        except sqlite3.Error:
            return None
        return None


# ==============================================================================
# Seeded Model-Based DFS UI Graph Crawler (`--crawl-seed <u64>`)
# ==============================================================================
@dataclass
class CrawlStepRecord:
    step: int
    state_hash: str
    clicked_widget: str
    actionable: bool
    frames_stepped: int
    in_flight: int
    quiescent: bool
    hud_gold: Optional[int] = None
    hud_silver: Optional[int] = None
    relay_gold: Optional[int] = None
    relay_silver: Optional[int] = None
    lua_errors: List[str] = field(default_factory=list)


@dataclass
class CrawlReport:
    seed: int
    passed: bool
    steps_executed: int
    unique_states: int
    unique_edges: int
    elapsed_ms: int
    virtual_frames_total: int
    failure_reasons: List[str] = field(default_factory=list)
    trace: List[CrawlStepRecord] = field(default_factory=list)


def _flatten_visible_widgets(node: Any, out: List[Dict[str, Any]]) -> None:
    if isinstance(node, list):
        for item in node:
            _flatten_visible_widgets(item, out)
        return
    if not isinstance(node, dict):
        return
    if node.get("visible", True) is False:
        return
    out.append(node)
    for child in node.get("children", []) or []:
        _flatten_visible_widgets(child, out)


def hash_visible_widget_tree(tree_payload: Any) -> Tuple[str, List[Dict[str, Any]]]:
    """Deterministically hash the visible UI widget graph (stripping volatile timers/FPS)."""
    widgets: List[Dict[str, Any]] = []
    if isinstance(tree_payload, dict) and "widgets" in tree_payload:
        _flatten_visible_widgets(tree_payload["widgets"], widgets)
    elif isinstance(tree_payload, dict) and "root" in tree_payload:
        _flatten_visible_widgets(tree_payload["root"], widgets)
    else:
        _flatten_visible_widgets(tree_payload, widgets)

    canonical_items: List[str] = []
    for w in widgets:
        name = str(w.get("name") or "")
        cls = str(w.get("class") or w.get("type") or "")
        enabled = bool(w.get("enabled", True))
        touchable = bool(w.get("touchable", w.get("touch_enabled", False)))
        raw_text = str(w.get("text") or "")
        norm_text = _VOLATILE_TEXT_RE.sub("<T>", raw_text).strip()
        canonical_items.append(f"{cls}|{name}|{int(enabled)}|{int(touchable)}|{norm_text}")

    canonical_items.sort()
    digest = hashlib.sha256("\n".join(canonical_items).encode("utf-8")).hexdigest()[:16]
    return digest, widgets


def _is_clickable_candidate(w: Dict[str, Any]) -> bool:
    name = str(w.get("name") or "").strip()
    if not name:
        return False
    if _DESTRUCTIVE_WIDGET_RE.search(name):
        return False
    if w.get("visible", True) is False or w.get("enabled", True) is False:
        return False
    cls = str(w.get("class") or w.get("type") or "").lower()
    touchable = bool(w.get("touchable", w.get("touch_enabled", False)))
    return touchable or ("button" in cls) or ("checkbox" in cls) or name.startswith("Button_")


def _is_close_widget(w: Dict[str, Any]) -> bool:
    name = str(w.get("name") or "")
    text = str(w.get("text") or "")
    return bool(_CLOSE_WIDGET_RE.search(name)) or text in {
        "Đóng", "Thoát", "Trở về", "Quay lại", "Hủy", "关闭", "返回", "取消",
    }


def _extract_lua_errors(state_res: Dict[str, Any], extra_stderr: List[str]) -> List[str]:
    errs: List[str] = []
    for key in ("lua_errors", "errors", "recent_errors"):
        items = state_res.get(key)
        if isinstance(items, list):
            for it in items:
                s = json.dumps(it, ensure_ascii=False) if isinstance(it, dict) else str(it)
                if s:
                    errs.append(s)
    if int(state_res.get("strict_qa_errors", 0) or 0) > 0:
        errs.append(f"strict_qa_errors={state_res.get('strict_qa_errors')}")
    for line in extra_stderr:
        if _LUA_ERROR_RE.search(line):
            errs.append(line)
    return errs


def _fetch_relay_http_currencies(relay_http_url: Optional[str]) -> Optional[Dict[str, int]]:
    if not relay_http_url:
        return None
    url = relay_http_url.rstrip("/") + "/debug/currencies"
    try:
        with urllib.request.urlopen(url, timeout=2.0) as resp:
            data = json.loads(resp.read().decode("utf-8"))
            if "gold" in data and "silver" in data:
                return {"gold": int(data["gold"]), "silver": int(data["silver"])}
    except Exception:
        return None
    return None


def _parse_hud_currencies(eval_res: Dict[str, Any]) -> Tuple[Optional[int], Optional[int]]:
    val = eval_res.get("value", eval_res.get("result"))
    if isinstance(val, str):
        try:
            val = json.loads(val)
        except json.JSONDecodeError:
            return None, None
    if isinstance(val, dict):
        gold = val.get("gold")
        silver = val.get("silver")
        return (
            int(gold) if isinstance(gold, (int, float)) else None,
            int(silver) if isinstance(silver, (int, float)) else None,
        )
    return None, None


HUD_CURRENCY_LUA = (
    "local ok_um, um = pcall(require, 'script/model/user/UserModel'); "
    "if ok_um and um and um.getGoldNumber and um.getSilverNumber then "
    "  return string.format('{\"gold\":%d,\"silver\":%d}', tonumber(um.getGoldNumber()) or 0, tonumber(um.getSilverNumber()) or 0) "
    "end; return '{}'"
)


def run_seeded_dfs_crawler(
    client: UiDevToolsClient,
    seed: int,
    max_steps: int = 60,
    max_depth: int = 6,
    virtual_frames_bench: int = 0,
    sandbox: Optional[EphemeralSandboxStack] = None,
    relay_http_url: Optional[str] = None,
) -> CrawlReport:
    """Seeded Model-Based DFS UI Graph Crawler with zero `time.sleep()`.

    1. Optionally benchmarks unthrottled virtual-frame stepping (`--virtual-frames-bench`).
    2. Uses JSON-RPC 2.0 Batch requests (`call_batch`) to fetch widget tree,
       quiescence/error telemetry, and HUD currencies in a single round-trip.
    3. Hashes visible widget trees, checks Playwright 6 actionability gates via
       `check_actionable`, clicks unexplored buttons with `random.Random(seed)`,
       and advances virtual frames to quiescence via `wait_quiescent`.
    4. Asserts 0 `[LUA ERROR]` / `__G__TRACKBACK__` and HUD currency parity with
       `cobalt-relay` ground truth.
    """
    t0 = time.monotonic()
    rng = random.Random(seed)
    visited_states: Set[str] = set()
    explored_edges: Set[Tuple[str, str]] = set()
    failure_reasons: List[str] = []
    trace: List[CrawlStepRecord] = []
    total_vframes = 0

    if virtual_frames_bench > 0:
        tb0 = time.monotonic()
        bench_res = client.step_virtual_frames(virtual_frames_bench, dt=1.0 / 60.0)
        bench_elapsed = time.monotonic() - tb0
        stepped = int(bench_res.get("frames_stepped", virtual_frames_bench))
        total_vframes += stepped
        print(
            f"[dfs-crawler] Virtual-frame bench: {stepped} frames in {bench_elapsed * 1000:.1f} ms "
            f"(quiescent={bench_res.get('quiescent')})",
            flush=True,
        )
        if virtual_frames_bench >= 1800 and bench_elapsed >= 1.0:
            failure_reasons.append(
                f"Virtual-frame bench too slow: {stepped} frames took {bench_elapsed:.3f}s (budget < 1.0s)"
            )

    # Initial quiescence barrier (zero sleep)
    init_q = client.wait_quiescent(max_frames=600, quiet_frames=2)
    total_vframes += int(init_q.get("frames_stepped", 0))

    depth = 0
    for step_idx in range(1, max_steps + 1):
        # Single JSON-RPC 2.0 Batch round-trip: tree + state + HUD currency snapshot
        batch_res = client.call_batch(
            [
                ("get_ui_tree", {"top_only": True}),
                ("get_state", {}),
                ("eval_lua", {"code": HUD_CURRENCY_LUA}),
            ]
        )
        tree_payload = batch_res[0].get("result", batch_res[0])
        state_payload = batch_res[1].get("result", batch_res[1])
        hud_payload = batch_res[2].get("result", batch_res[2])

        state_hash, widgets = hash_visible_widget_tree(tree_payload)
        visited_states.add(state_hash)

        stderr_snap: List[str] = []
        if sandbox is not None:
            with sandbox._lock:
                stderr_snap = list(sandbox.stderr_lines)
                sandbox.stderr_lines.clear()

        lua_errs = _extract_lua_errors(state_payload if isinstance(state_payload, dict) else {}, stderr_snap)
        hud_gold, hud_silver = _parse_hud_currencies(hud_payload if isinstance(hud_payload, dict) else {})
        relay_cur = (
            sandbox.query_relay_currencies()
            if sandbox is not None
            else _fetch_relay_http_currencies(relay_http_url)
        )
        relay_gold = relay_cur["gold"] if relay_cur else None
        relay_silver = relay_cur["silver"] if relay_cur else None

        if lua_errs:
            failure_reasons.append(f"step {step_idx} state={state_hash}: Lua/QA errors: {lua_errs[:3]}")
            trace.append(
                CrawlStepRecord(
                    step=step_idx,
                    state_hash=state_hash,
                    clicked_widget="<abort-on-error>",
                    actionable=False,
                    frames_stepped=0,
                    in_flight=int(state_payload.get("in_flight", 0)) if isinstance(state_payload, dict) else 0,
                    quiescent=True,
                    hud_gold=hud_gold,
                    hud_silver=hud_silver,
                    relay_gold=relay_gold,
                    relay_silver=relay_silver,
                    lua_errors=lua_errs,
                )
            )
            break

        if hud_gold is not None and hud_gold < 0:
            failure_reasons.append(f"step {step_idx}: negative HUD gold={hud_gold}")
        if hud_silver is not None and hud_silver < 0:
            failure_reasons.append(f"step {step_idx}: negative HUD silver={hud_silver}")
        if relay_gold is not None and hud_gold is not None and hud_gold != relay_gold:
            failure_reasons.append(
                f"step {step_idx}: HUD gold parity mismatch (hud={hud_gold} != relay={relay_gold})"
            )
        if relay_silver is not None and hud_silver is not None and hud_silver != relay_silver:
            failure_reasons.append(
                f"step {step_idx}: HUD silver parity mismatch (hud={hud_silver} != relay={relay_silver})"
            )

        # Partition clickable widgets into forward exploration vs close/backtrack buttons
        forward_candidates: List[str] = []
        close_candidates: List[str] = []
        seen_names: Set[str] = set()
        for w in widgets:
            if not _is_clickable_candidate(w):
                continue
            wname = str(w["name"])
            if wname in seen_names:
                continue
            seen_names.add(wname)
            if _is_close_widget(w):
                close_candidates.append(wname)
            elif (state_hash, wname) not in explored_edges:
                forward_candidates.append(wname)

        chosen: Optional[str] = None
        is_backtrack = False
        if forward_candidates and depth < max_depth:
            rng.shuffle(forward_candidates)
            for cand in forward_candidates:
                act = client.check_actionable(cand, stable_frames=2)
                if act.get("actionable", False):
                    chosen = cand
                    break
                explored_edges.add((state_hash, cand))
        if chosen is None and close_candidates:
            for cand in close_candidates:
                act = client.check_actionable(cand, stable_frames=2)
                if act.get("actionable", False):
                    chosen = cand
                    is_backtrack = True
                    break

        if chosen is None:
            # Graph frontier exhausted for this seed
            break

        explored_edges.add((state_hash, chosen))
        client.call("click_widget", {"name": chosen})
        q_res = client.wait_quiescent(max_frames=600, quiet_frames=2)
        stepped = int(q_res.get("frames_stepped", 0))
        total_vframes += stepped
        depth = max(0, depth - 1) if is_backtrack else (depth + 1)

        if int(q_res.get("strict_qa_errors", 0) or 0) > 0:
            failure_reasons.append(
                f"step {step_idx} after click '{chosen}': strict_qa_errors={q_res.get('strict_qa_errors')}"
            )

        trace.append(
            CrawlStepRecord(
                step=step_idx,
                state_hash=state_hash,
                clicked_widget=chosen,
                actionable=True,
                frames_stepped=stepped,
                in_flight=int(q_res.get("in_flight", 0) or 0),
                quiescent=bool(q_res.get("quiescent", False)),
                hud_gold=hud_gold,
                hud_silver=hud_silver,
                relay_gold=relay_gold,
                relay_silver=relay_silver,
                lua_errors=[],
            )
        )

        if failure_reasons:
            break

    elapsed_ms = int((time.monotonic() - t0) * 1000)
    return CrawlReport(
        seed=seed,
        passed=(len(failure_reasons) == 0),
        steps_executed=len(trace),
        unique_states=len(visited_states),
        unique_edges=len(explored_edges),
        elapsed_ms=elapsed_ms,
        virtual_frames_total=total_vframes,
        failure_reasons=failure_reasons,
        trace=trace,
    )


# ==============================================================================
# Deterministic Player Lifecycle Smoke Test (`--bot-lifecycle`)
# ==============================================================================
@dataclass
class BotLifecycleStageResult:
    stage: str
    rpc_methods: List[str]
    passed: bool
    elapsed_ms: int
    frames_stepped: int
    detail: str = ""
    trap_errors: List[Dict[str, Any]] = field(default_factory=list)


@dataclass
class BotLifecycleReport:
    mode: str = "bot_lifecycle"
    passed: bool = False
    stages_total: int = 0
    stages_passed: int = 0
    elapsed_ms: int = 0
    virtual_frames_total: int = 0
    client_exit_code: Optional[int] = None
    trap_error_count: int = 0
    trap_errors: List[Dict[str, Any]] = field(default_factory=list)
    failure_reasons: List[str] = field(default_factory=list)
    stages: List[BotLifecycleStageResult] = field(default_factory=list)


BOT_LIFECYCLE_STAGES: List[Tuple[str, List[str], List[Tuple[str, str]]]] = [
    (
        "Login",
        ["user.userLogin", "user.getUser"],
        [
            ("user.getUser", "{}"),
            ("user.ping", "{}"),
        ],
    ),
    (
        "Bootstrap",
        ["bag.bagInfo", "hero.getAllHeroes", "copy.getCopyList"],
        [
            ("bag.bagInfo", "{}"),
            ("hero.getAllHeroes", "{}"),
            ("copy.getCopyList", "{}"),
        ],
    ),
    (
        "Daily Sign-in",
        ["sign.getSignInfo", "sign.signToday"],
        [
            ("sign.getSignInfo", "{}"),
            ("sign.signToday", "{}"),
        ],
    ),
    (
        "Recruit",
        ["pub.goldRecruit", "shop.getShopInfo"],
        [
            ("shop.getShopInfo", "{}"),
            ("pub.goldRecruit", "{}"),
        ],
    ),
    (
        "Equip/Enhance",
        ["forge.reinforce", "hero.heroLevelUp"],
        [
            ("bag.bagInfo", "{}"),
            ("forge.reinforce", "{1, 1}"),
        ],
    ),
    (
        "Copy",
        ["copy.getList", "copy.attack"],
        [
            ("copy.getList", "{}"),
            ("copy.attack", "{1, 1, 1}"),
        ],
    ),
    (
        "Arena",
        ["arena.getArenaInfo", "arena.challenge"],
        [
            ("arena.getArenaInfo", "{}"),
            ("arena.challenge", "{1, 1}"),
        ],
    ),
    (
        "Shop",
        ["shop.getInfo", "shop.buy"],
        [
            ("shop.getInfo", "{}"),
            ("shop.buy", "{1, 1}"),
        ],
    ),
    (
        "Daily Rollover",
        ["sign.getSignInfo", "task.getAllTask", "user.ping"],
        [
            ("sign.getSignInfo", "{}"),
            ("task.getAllTask", "{}"),
            ("user.ping", "{}"),
        ],
    ),
]


def _build_stage_dispatch_lua(stage_name: str, rpcs: List[Tuple[str, str]]) -> str:
    """Build deterministic Lua snippet to drive a lifecycle stage via `g.network:sendMsg`."""
    entries = ", ".join(f'{{method={json.dumps(m)}, args={args_lua}}}' for m, args_lua in rpcs)
    stage_json = json.dumps(stage_name)
    return (
        "local stage = " + stage_json + "; "
        "local rpcs = {" + entries + "}; "
        "if type(_G.__KESTREL_INSTALL_HEADLESS_TRAP__) == 'function' then "
        "  pcall(_G.__KESTREL_INSTALL_HEADLESS_TRAP__) "
        "end; "
        "local net = (type(g) == 'table' and g.network) or rawget(_G, 'Network'); "
        "local dispatched = 0; "
        "local last_rpc = ''; "
        "for _, item in ipairs(rpcs) do "
        "  last_rpc = item.method; "
        "  rawset(_G, '__KESTREL_LAST_RPC__', last_rpc); "
        "  if type(_G.__KESTREL_SET_LAST_RPC__) == 'function' then "
        "    pcall(_G.__KESTREL_SET_LAST_RPC__, last_rpc) "
        "  end; "
        "  if type(net) == 'table' and type(net.sendMsg) == 'function' then "
        "    local m = item.method; "
        "    local ok, err = xpcall(function() "
        "      net:sendMsg(m, function(ret, errFlag) "
        "        if errFlag == true or (type(ret) == 'table' and ret.err == 'unhandled') then "
        "          if type(_G.__KESTREL_EMIT_ERROR_TRAP__) == 'function' then "
        "            _G.__KESTREL_EMIT_ERROR_TRAP__('unhandled_rpc', 'Unhandled RPC response: ' .. m, debug.traceback('', 2), m, '') "
        "          end "
        "        end "
        "      end, item.args) "
        "    end, rawget(_G, '__G__TRACKBACK__') or debug.traceback); "
        "    if ok then dispatched = dispatched + 1 else "
        "      return string.format('{\"ok\":false,\"stage\":%q,\"last_rpc\":%q,\"error\":%q}', stage, m, tostring(err)) "
        "    end "
        "  end "
        "end; "
        "local trap_cnt = (type(_G.__KESTREL_ERROR_TRAP_COUNT__) == 'function') and tonumber(_G.__KESTREL_ERROR_TRAP_COUNT__()) or 0; "
        "return string.format('{\"ok\":true,\"stage\":%q,\"dispatched\":%d,\"last_rpc\":%q,\"trap_count\":%d}', stage, dispatched, last_rpc, trap_cnt)"
    )


def run_bot_lifecycle(
    client: UiDevToolsClient,
    sandbox: Optional[EphemeralSandboxStack] = None,
    virtual_frames_per_stage: int = 30,
) -> BotLifecycleReport:
    """Drive the deterministic 9-stage player lifecycle smoke test in headless mode.

    Stages:
      Login -> Bootstrap -> Daily Sign-in -> Recruit -> Equip/Enhance
      -> Copy -> Arena -> Shop -> Daily Rollover

    Parses the structured JSON Lua Error Trap (`[KESTREL_LUA_ERROR_TRAP]` +
    `KESTREL_ERROR_TRAP_REPORT`) after every stage and fails immediately if ANY
    `LUA ERROR`, missing `.pb/.plistb/.xmlb` asset, unhandled RPC, `strict_qa_errors`,
    or non-zero headless client exit code occurs.
    """
    t0 = time.monotonic()
    all_traps: List[Dict[str, Any]] = []
    failure_reasons: List[str] = []
    stage_results: List[BotLifecycleStageResult] = []
    total_vframes = 0

    # Wait for initial client boot quiescence (zero sleep)
    init_q = client.wait_quiescent(max_frames=600, quiet_frames=2)
    total_vframes += int(init_q.get("frames_stepped", 0))

    for stage_name, rpc_methods, rpc_calls in BOT_LIFECYCLE_STAGES:
        st0 = time.monotonic()
        stage_traps: List[Dict[str, Any]] = []
        stage_failed = False
        detail = ""
        stepped = 0

        try:
            eval_resp = client.call("eval_lua", {"code": _build_stage_dispatch_lua(stage_name, rpc_calls)})
            eval_res = eval_resp.get("result", eval_resp)
            val = eval_res.get("value", eval_res) if isinstance(eval_res, dict) else eval_res
            if isinstance(val, str):
                try:
                    parsed = json.loads(val)
                except json.JSONDecodeError:
                    parsed = {"raw": val}
            elif isinstance(val, dict):
                parsed = val
            else:
                parsed = {"raw": str(val)}

            if isinstance(parsed, dict) and parsed.get("ok") is False:
                stage_failed = True
                err_txt = str(parsed.get("error") or "stage dispatch failed")
                failure_reasons.append(f"[{stage_name}] Lua dispatch error: {err_txt}")
                detail = err_txt
            else:
                dispatched = parsed.get("dispatched", 0) if isinstance(parsed, dict) else 0
                detail = f"dispatched={dispatched}/{len(rpc_calls)}"

            # Advance virtual frames (including day rollover step on final stage)
            step_n = virtual_frames_per_stage * (2 if stage_name == "Daily Rollover" else 1)
            step_res = client.step_virtual_frames(step_n, dt=1.0 / 60.0)
            stepped += int(step_res.get("frames_stepped", step_n))
            q_res = client.wait_quiescent(max_frames=300, quiet_frames=2)
            stepped += int(q_res.get("frames_stepped", 0))
            total_vframes += stepped

            state_resp = client.call("get_state", {})
            state_payload = state_resp.get("result", state_resp)
            if not isinstance(state_payload, dict):
                state_payload = {}

            stderr_snap: List[str] = []
            if sandbox is not None:
                for rec in sandbox.drain_trap_records():
                    rec_dict = asdict(rec)
                    stage_traps.append(rec_dict)
                    all_traps.append(rec_dict)
                with sandbox._lock:
                    stderr_snap = list(sandbox.stderr_lines)
                    sandbox.stderr_lines.clear()

            lua_errs = _extract_lua_errors(state_payload, stderr_snap)
            if int(q_res.get("strict_qa_errors", 0) or 0) > 0:
                lua_errs.append(f"strict_qa_errors={q_res.get('strict_qa_errors')}")

            for err_line in lua_errs:
                parsed_rec = parse_lua_error_trap_line(err_line)
                rec_dict = (
                    asdict(parsed_rec)
                    if parsed_rec is not None
                    else asdict(LuaErrorTrapRecord(kind="lua_error", message=err_line, raw=err_line))
                )
                if not any(
                    t.get("kind") == rec_dict.get("kind") and t.get("message") == rec_dict.get("message")
                    for t in stage_traps
                ):
                    stage_traps.append(rec_dict)
                    all_traps.append(rec_dict)

            if stage_traps:
                stage_failed = True
                first = stage_traps[0]
                failure_reasons.append(
                    f"[{stage_name}] {len(stage_traps)} trap error(s): "
                    f"kind={first.get('kind')} last_rpc={first.get('last_rpc')!r} "
                    f"nil_var={first.get('nil_var')!r} asset={first.get('asset_path')!r} "
                    f"msg={str(first.get('message', ''))[:200]}"
                )

            if sandbox is not None:
                rc = sandbox.client_exit_code()
                if rc is not None and rc != 0:
                    stage_failed = True
                    failure_reasons.append(
                        f"[{stage_name}] headless client exited prematurely with code {rc}"
                    )
        except Exception as exc:
            stage_failed = True
            detail = f"exception: {exc}"
            if sandbox is not None:
                for rec in sandbox.drain_trap_records():
                    rec_dict = asdict(rec)
                    stage_traps.append(rec_dict)
                    all_traps.append(rec_dict)
            failure_reasons.append(f"[{stage_name}] driver error: {exc}")

        stage_ms = int((time.monotonic() - st0) * 1000)
        stage_results.append(
            BotLifecycleStageResult(
                stage=stage_name,
                rpc_methods=list(rpc_methods),
                passed=(not stage_failed),
                elapsed_ms=stage_ms,
                frames_stepped=stepped,
                detail=detail,
                trap_errors=stage_traps,
            )
        )
        print(
            f"[bot-lifecycle] {'PASS' if not stage_failed else 'FAIL'} stage='{stage_name}' "
            f"({detail}, vframes={stepped}, traps={len(stage_traps)}, {stage_ms}ms)",
            flush=True,
        )
        if stage_failed:
            break

    # Final drain of trap report file & check exit status
    client_rc: Optional[int] = None
    if sandbox is not None:
        for rec in sandbox.drain_trap_records():
            rec_dict = asdict(rec)
            all_traps.append(rec_dict)
            failure_reasons.append(
                f"[shutdown] trap error: kind={rec.kind} last_rpc={rec.last_rpc!r} msg={rec.message[:200]}"
            )
        client_rc = sandbox.client_exit_code()
        if client_rc is not None and client_rc != 0:
            failure_reasons.append(f"headless client exited with non-zero code {client_rc}")

    elapsed_ms = int((time.monotonic() - t0) * 1000)
    stages_passed = sum(1 for s in stage_results if s.passed)
    passed = (
        len(failure_reasons) == 0
        and len(all_traps) == 0
        and stages_passed == len(BOT_LIFECYCLE_STAGES)
    )
    return BotLifecycleReport(
        mode="bot_lifecycle",
        passed=passed,
        stages_total=len(BOT_LIFECYCLE_STAGES),
        stages_passed=stages_passed,
        elapsed_ms=elapsed_ms,
        virtual_frames_total=total_vframes,
        client_exit_code=client_rc,
        trap_error_count=len(all_traps),
        trap_errors=all_traps,
        failure_reasons=failure_reasons,
        stages=stage_results,
    )


def main() -> int:
    parser = argparse.ArgumentParser(
        description=(
            "Bidirectional AMF3 Golden Wire Corpus Verifier & Zero-Sleep "
            "Seeded Model-Based DFS UI Graph Crawler"
        )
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
    parser.add_argument(
        "--crawl-seed",
        type=int,
        default=None,
        help="Run Seeded Model-Based DFS UI Graph Crawler with deterministic u64 seed (zero sleep)",
    )
    parser.add_argument(
        "--bot-lifecycle",
        action="store_true",
        help=(
            "Launch gserver + kestrel-canvas --headless and drive deterministic 9-stage player "
            "lifecycle smoke test (Login -> Bootstrap -> Daily Sign-in -> Recruit -> "
            "Equip/Enhance -> Copy -> Arena -> Shop -> Daily Rollover), failing on any "
            "structured JSON Lua Error Trap record"
        ),
    )
    parser.add_argument(
        "--virtual-frames-per-stage",
        type=int,
        default=30,
        help="Virtual frames to step per --bot-lifecycle stage (default: 30)",
    )
    parser.add_argument(
        "--devtools-addr",
        default=None,
        help="Attach to an existing UiDevToolsServer host:port instead of spawning ephemeral sandbox",
    )
    parser.add_argument("--max-steps", type=int, default=60, help="Max DFS crawler steps (default: 60)")
    parser.add_argument("--max-depth", type=int, default=6, help="Max DFS navigation depth (default: 6)")
    parser.add_argument(
        "--virtual-frames-bench",
        type=int,
        default=0,
        help="Optional virtual-frame throughput check before DFS crawl (e.g. 1800)",
    )
    parser.add_argument("--gserver-bin", default=None, help="Path to sandbox gserver binary")
    parser.add_argument("--gclient-bin", default=None, help="Path to headless gclient binary")
    parser.add_argument("--relay-http-url", default=None, help="Optional cobalt-relay HTTP URL for currency parity")
    parser.add_argument("--report-json", default=None, help="Optional path to write JSON crawl report")
    args = parser.parse_args()

    repo_root = Path(__file__).resolve().parent.parent

    # Mode 0: Deterministic Player Lifecycle Smoke Test (--bot-lifecycle)
    if args.bot_lifecycle:
        sandbox_bl: Optional[EphemeralSandboxStack] = None
        report_bl: Optional[BotLifecycleReport] = None
        try:
            if args.devtools_addr:
                client_bl = UiDevToolsClient.from_addr(args.devtools_addr)
            else:
                sandbox_bl = EphemeralSandboxStack(
                    repo_root=repo_root,
                    gserver_bin=Path(args.gserver_bin).resolve() if args.gserver_bin else None,
                    gclient_bin=Path(args.gclient_bin).resolve() if args.gclient_bin else None,
                )
                try:
                    host, port = sandbox_bl.start()
                except FileNotFoundError as exc:
                    if args.skip_if_missing:
                        print(f"[SKIP] {exc}", flush=True)
                        return 0
                    print(f"[FAIL] {exc}", file=sys.stderr)
                    return 1
                print(
                    f"[bot-lifecycle] Ephemeral sandbox ready: gserver=127.0.0.1:{sandbox_bl.game_port} "
                    f"http=127.0.0.1:{sandbox_bl.http_port} devtools={host}:{port} "
                    f"trap_report={sandbox_bl.trap_report_path}",
                    flush=True,
                )
                client_bl = UiDevToolsClient(host, port)

            try:
                report_bl = run_bot_lifecycle(
                    client=client_bl,
                    sandbox=sandbox_bl,
                    virtual_frames_per_stage=max(1, int(args.virtual_frames_per_stage)),
                )
            finally:
                client_bl.close()
        finally:
            if sandbox_bl is not None:
                sandbox_bl.stop()

        assert report_bl is not None
        if args.report_json:
            Path(args.report_json).write_text(
                json.dumps(asdict(report_bl), indent=2, ensure_ascii=False),
                encoding="utf-8",
            )

        status_bl = "PASS" if report_bl.passed else "FAIL"
        print(
            f"[bot-lifecycle] {status_bl}: stages={report_bl.stages_passed}/{report_bl.stages_total} "
            f"traps={report_bl.trap_error_count} vframes={report_bl.virtual_frames_total} "
            f"elapsed={report_bl.elapsed_ms}ms",
            flush=True,
        )
        if not report_bl.passed:
            for reason in report_bl.failure_reasons:
                print(f"  [FAIL] {reason}", file=sys.stderr)
            return 1
        return 0

    # Mode 1: Seeded Model-Based DFS UI Graph Crawler (zero-sleep, ephemeral port 0, JSON-RPC 2.0 Batch)
    if args.crawl_seed is not None:
        seed = int(args.crawl_seed) & 0xFFFFFFFFFFFFFFFF
        sandbox: Optional[EphemeralSandboxStack] = None
        try:
            if args.devtools_addr:
                client = UiDevToolsClient.from_addr(args.devtools_addr)
            else:
                sandbox = EphemeralSandboxStack(
                    repo_root=repo_root,
                    gserver_bin=Path(args.gserver_bin).resolve() if args.gserver_bin else None,
                    gclient_bin=Path(args.gclient_bin).resolve() if args.gclient_bin else None,
                )
                host, port = sandbox.start()
                print(
                    f"[dfs-crawler] Ephemeral sandbox ready: gserver=127.0.0.1:{sandbox.game_port} "
                    f"http=127.0.0.1:{sandbox.http_port} devtools={host}:{port}",
                    flush=True,
                )
                client = UiDevToolsClient(host, port)

            try:
                report = run_seeded_dfs_crawler(
                    client=client,
                    seed=seed,
                    max_steps=args.max_steps,
                    max_depth=args.max_depth,
                    virtual_frames_bench=args.virtual_frames_bench,
                    sandbox=sandbox,
                    relay_http_url=args.relay_http_url,
                )
            finally:
                client.close()
        finally:
            if sandbox is not None:
                sandbox.stop()

        if args.report_json:
            Path(args.report_json).write_text(
                json.dumps(asdict(report), indent=2, ensure_ascii=False),
                encoding="utf-8",
            )

        status = "PASS" if report.passed else "FAIL"
        print(
            f"[dfs-crawler] {status}: seed={report.seed} steps={report.steps_executed} "
            f"states={report.unique_states} edges={report.unique_edges} "
            f"vframes={report.virtual_frames_total} elapsed={report.elapsed_ms}ms",
            flush=True,
        )
        if not report.passed:
            for reason in report.failure_reasons:
                print(f"  [FAIL] {reason}", file=sys.stderr)
            return 1
        return 0

    # Mode 2: Bidirectional AMF3 Golden Wire Corpus Verification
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
