#!/usr/bin/env python3
"""Conservative Windows Ninja-tree cache with content-checked input mtimes.

Only same-toolchain trees produced by successful main builds are eligible.
A changed C/C++ file gets a fresh mtime; every other input must be identical.
Never copy an old input over the checkout. Unknown state fails closed.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
import time

ROOT = Path.cwd().resolve()
BUILD = ROOT / "build"
MANIFEST = BUILD / ".ci-tree-manifest.json"
SCHEMA = 1
CPP_EXT = {".c", ".cc", ".cpp", ".cxx", ".h", ".hh", ".hpp", ".hxx", ".inl"}


def sha(path: Path) -> str:
    with path.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()


def git(*args: str) -> bytes:
    return subprocess.check_output(["git", *args], cwd=ROOT)


def mutable(name: str) -> bool:
    p = Path(name)
    return p.parts[0] in ("src", "tests") and p.suffix.lower() in CPP_EXT


def tracked() -> dict[str, list]:
    result = {}
    for name in git("ls-files", "-z", "--", ".").decode("utf-8").split("\0"):
        if not name:
            continue
        p = ROOT / name
        if not p.is_file() or p.is_symlink() or not p.resolve().is_relative_to(ROOT):
            raise ValueError(f"unsupported tracked input: {name}")
        result[name] = [sha(p), p.stat().st_mtime_ns]
    return result


def walk(root: Path):
    if not root.is_dir():
        raise ValueError(f"missing directory: {root}")
    for d, dirs, files in os.walk(root, followlinks=False):
        parent = Path(d)
        dirs[:] = sorted(x for x in dirs if x != ".git")
        for name in dirs:
            p = parent / name
            if p.is_symlink() or (hasattr(p, "is_junction") and p.is_junction()):
                raise ValueError(f"unsupported linked directory: {p}")
        for name in sorted(files):
            p = parent / name
            if p == MANIFEST:
                continue
            if not p.is_file() or p.is_symlink() or not p.resolve().is_relative_to(root):
                raise ValueError(f"unsupported file: {p}")
            yield p.relative_to(root).as_posix(), p


def dependency_roots() -> dict[str, Path]:
    return {
        "axmol": (ROOT / "external" / "axmol").resolve(),
        "vcpkg": (Path(os.environ["VCPKG_INSTALLATION_ROOT"]) / "installed" / "x64-windows").resolve(),
    }


def dependencies() -> dict[str, dict]:
    return {
        label: {name: [sha(p), p.stat().st_mtime_ns] for name, p in walk(root)}
        for label, root in dependency_roots().items()
    }


def build_state() -> dict[str, list]:
    return {name: [p.stat().st_size, p.stat().st_mtime_ns] for name, p in walk(BUILD)}


def digest(value) -> str:
    return hashlib.sha256(json.dumps(value, sort_keys=True, separators=(",", ":")).encode()).hexdigest()


def identities(src: dict) -> tuple[str, str]:
    # All paths, all non-C/C++ files and workflow definitions are structural.
    # New/deleted files or CMake/proto changes cannot use an incremental seed.
    config = {name: ("CXX" if mutable(name) else data[0]) for name, data in src.items()}
    for name in ("kestrel-canvas.yml", "kestrel-native-build.yml"):
        p = ROOT.parent / ".github" / "workflows" / name
        config[f"workflow:{name}"] = sha(p)
    return digest(config), digest({name: data[0] for name, data in src.items()})


def check_tree():
    for rel in (
        "CMakeCache.txt", "build.ninja", "build-Release.ninja",
        "CTestTestfile.cmake", "bin/gclient/Release/GCLIENT.exe",
        "bin/gclient/Release/GCLIENT.pdb",
    ):
        p = BUILD / rel
        if not p.is_file() or p.stat().st_size == 0:
            raise ValueError(f"missing cached build output: {rel}")
    cache = (BUILD / "CMakeCache.txt").read_text(encoding="utf-8", errors="replace")
    if "CMAKE_GENERATOR:INTERNAL=Ninja Multi-Config" not in cache:
        raise ValueError("not a Ninja Multi-Config tree")


def set_mtime(p: Path, ns: int):
    st = p.stat()
    if st.st_mtime_ns != ns:
        os.utime(p, ns=(st.st_atime_ns, ns))


def snapshot(identity: str):
    check_tree()
    src = tracked()
    config, source = identities(src)
    data = {
        "schema": SCHEMA, "root": str(ROOT), "identity": identity,
        "config": config, "source": source, "tracked": src,
        "dependencies": dependencies(), "build": build_state(),
    }
    MANIFEST.write_text(json.dumps(data, separators=(",", ":")), encoding="utf-8")
    print(f"Saved verified Ninja tree manifest: {len(data['build'])} build files")


def restore(identity: str):
    check_tree()
    old = json.loads(MANIFEST.read_text(encoding="utf-8"))
    src = tracked()
    config, source = identities(src)
    if (old["schema"], old["root"], old["identity"], old["config"]) != (SCHEMA, str(ROOT), identity, config):
        raise ValueError("cache identity/configuration mismatch")
    if set(src) != set(old["tracked"]):
        raise ValueError("tracked file set changed")
    deps = dependencies()
    for label, current in deps.items():
        previous = old["dependencies"][label]
        if {k: v[0] for k, v in current.items()} != {k: v[0] for k, v in previous.items()}:
            raise ValueError(f"{label} dependency content mismatch")
    current_build = build_state()
    if {k: v[0] for k, v in current_build.items()} != {k: v[0] for k, v in old["build"].items()}:
        raise ValueError("cached build file set or size mismatch")
    changed = [name for name in src if src[name][0] != old["tracked"][name][0]]
    if any(not mutable(name) for name in changed):
        raise ValueError("non-C/C++ input changed")
    # Restore timestamps only after all input content and output inventory
    # checks pass. Ninja's dependency database uses exact output mtimes.
    for name, (_, ns) in old["build"].items():
        set_mtime(BUILD / name, ns)
    for label, root in dependency_roots().items():
        for name, (_, ns) in old["dependencies"][label].items():
            set_mtime(root / name, ns)
    newer = max(time.time_ns(), max(v[1] for v in old["build"].values()) + 1_000_000_000)
    for name, (h, _) in src.items():
        old_hash, ns = old["tracked"][name]
        set_mtime(ROOT / name, ns if h == old_hash else newer)
    print(f"Ninja tree restored: {len(changed)} changed C/C++ inputs; exact={source == old['source']}")
    for name in changed:
        print(f"  changed: {name}")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("mode", choices=["key", "snapshot", "restore"])
    ap.add_argument("--identity", default="")
    args = ap.parse_args()
    if args.mode == "key":
        config, source = identities(tracked())
        with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as f:
            f.write(f"config={config[:24]}\nsource={source[:24]}\n")
    elif args.mode == "snapshot":
        snapshot(args.identity)
    else:
        restore(args.identity)


if __name__ == "__main__":
    main()
