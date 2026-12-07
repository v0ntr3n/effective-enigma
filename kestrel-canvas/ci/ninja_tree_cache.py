#!/usr/bin/env python3
"""Conservative Windows Ninja-tree cache with content-checked input mtimes.

Only same-toolchain trees produced by successful main builds are eligible.
A changed C/C++ file gets a fresh mtime; every other input must be identical.
Never copy an old input over the checkout. Unknown state fails closed.
"""
from __future__ import annotations

from concurrent.futures import ThreadPoolExecutor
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
SCHEMA = 2
CPP_EXT = {".c", ".cc", ".cpp", ".cxx", ".h", ".hh", ".hpp", ".hxx", ".inl"}


def is_dir_link(path: Path) -> bool:
    return path.is_symlink() or (hasattr(path, "is_junction") and path.is_junction())


def create_dir_link(link_path: Path, target_path: Path):
    link_path.parent.mkdir(parents=True, exist_ok=True)
    if os.name == "nt":
        subprocess.run(
            ["cmd", "/c", "mklink", "/J", str(link_path), str(target_path)],
            check=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.PIPE,
        )
    else:
        os.symlink(target_path, link_path, target_is_directory=True)


def remove_dir_link(link_path: Path):
    if os.name == "nt" and hasattr(link_path, "is_junction") and link_path.is_junction():
        os.rmdir(link_path)
    else:
        link_path.unlink()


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


def walk(root: Path, junctions: dict[str, str] | None = None):
    if not root.is_dir():
        raise ValueError(f"missing directory: {root}")
    for d, dirs, files in os.walk(root, followlinks=False):
        parent = Path(d)
        kept_dirs = []
        for name in sorted(x for x in dirs if x != ".git"):
            p = parent / name
            if is_dir_link(p):
                if junctions is None:
                    raise ValueError(f"unsupported linked directory: {p}")
                target = p.resolve()
                if not target.is_dir() or not target.is_relative_to(root):
                    raise ValueError(f"unsupported external linked directory: {p} -> {target}")
                junctions[p.relative_to(root).as_posix()] = target.relative_to(root).as_posix()
                continue
            kept_dirs.append(name)
        dirs[:] = kept_dirs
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


def _hash_entry(item: tuple[str, Path]) -> tuple[str, list]:
    name, p = item
    return name, [sha(p), p.stat().st_mtime_ns]


def dependencies() -> dict[str, dict]:
    workers = min(8, max(2, (os.cpu_count() or 4)))
    out: dict[str, dict] = {}
    with ThreadPoolExecutor(max_workers=workers) as pool:
        for label, root in dependency_roots().items():
            items = list(walk(root))
            out[label] = dict(pool.map(_hash_entry, items))
    return out


def build_state(junctions: dict[str, str] | None = None) -> dict[str, list]:
    return {name: [p.stat().st_size, p.stat().st_mtime_ns] for name, p in walk(BUILD, junctions=junctions)}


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
    junctions: dict[str, str] = {}
    build_files = build_state(junctions=junctions)
    # Strip internal build junctions (e.g. bin/gclient/Release/axslc -> runtime/axslc)
    # before actions/cache archives the tree; restore() recreates them deterministically.
    for link_rel, target_rel in sorted(junctions.items()):
        remove_dir_link(BUILD / link_rel)
        if not (BUILD / target_rel).is_dir():
            raise ValueError(f"junction target missing after strip: {target_rel}")
    data = {
        "schema": SCHEMA, "root": str(ROOT), "identity": identity,
        "config": config, "source": source, "tracked": src,
        "dependencies": dependencies(), "build": build_files,
        "junctions": junctions,
    }
    MANIFEST.write_text(json.dumps(data, separators=(",", ":")), encoding="utf-8")
    print(f"Saved verified Ninja tree manifest: {len(data['build'])} build files, {len(junctions)} internal junctions")


def restore(identity: str, fast_deps: bool = False):
    check_tree()
    old = json.loads(MANIFEST.read_text(encoding="utf-8"))
    src = tracked()
    config, source = identities(src)
    if (old["schema"], old["root"], old["identity"], old["config"]) != (SCHEMA, str(ROOT), identity, config):
        raise ValueError("cache identity/configuration mismatch")
    if set(src) != set(old["tracked"]):
        raise ValueError("tracked file set changed")
    if fast_deps:
        # Fast-path when vcpkg & axmol were exact immutable cache hits:
        # verify every recorded dependency file exists without re-hashing 10k+ files.
        for label, root in dependency_roots().items():
            for name in old["dependencies"][label]:
                p = root / name
                if not p.is_file() or p.is_symlink():
                    raise ValueError(f"{label} dependency missing: {name}")
    else:
        deps = dependencies()
        for label, current in deps.items():
            previous = old["dependencies"][label]
            if {k: v[0] for k, v in current.items()} != {k: v[0] for k, v in previous.items()}:
                raise ValueError(f"{label} dependency content mismatch")
    existing_junctions: dict[str, str] = {}
    current_build = build_state(junctions=existing_junctions)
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
    for link_rel, target_rel in sorted(old.get("junctions", {}).items()):
        link_path = BUILD / link_rel
        target_path = (BUILD / target_rel).resolve()
        if not target_path.is_dir() or not target_path.is_relative_to(BUILD):
            raise ValueError(f"invalid recorded junction target: {target_rel}")
        if not link_path.exists() and not is_dir_link(link_path):
            create_dir_link(link_path, target_path)
    print(f"Ninja tree restored: {len(changed)} changed C/C++ inputs; exact={source == old['source']}")
    for name in changed:
        print(f"  changed: {name}")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("mode", choices=["key", "snapshot", "restore"])
    ap.add_argument("--identity", default="")
    ap.add_argument("--fast-deps", action="store_true")
    args = ap.parse_args()
    if args.mode == "key":
        config, source = identities(tracked())
        with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as f:
            f.write(f"config={config[:24]}\nsource={source[:24]}\n")
    elif args.mode == "snapshot":
        snapshot(args.identity)
    else:
        restore(args.identity, fast_deps=args.fast_deps)


if __name__ == "__main__":
    main()
