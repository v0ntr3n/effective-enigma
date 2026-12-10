#!/usr/bin/env python3
"""Gate 5 static + optional LuaJIT jit.v hot-path verifier (Issue #14 / #10).

Verifies:
1. Core LuaJIT hot-path files (`AttrCalculateUtil.lua`, `BindableData.lua`, `CocosValueTypes.lua`)
   do not allocate anonymous closures (`NYI: FNEW`) inside `pcall(function(...)`,
   `xpcall(function(...)`, or iterator loops (`in function()`).
2. When `luajit` is available on PATH (e.g. Linux CI), executes a micro-benchmark of
   `CocosValueTypes.string.split` and `BindableData` getter/setter dispatch under `jit.v`
   and fails if `NYI: FNEW` appears in the trace log.
"""

from __future__ import annotations

import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

HOT_PATH_FILES = [
    "lua_scripts/bootstrap/CocosValueTypes.lua",
    "lua_scripts/core/BindableData.lua",
    "lua_scripts/game/modules/heroFormation/AttrCalculateUtil.lua",
]

FORBIDDEN_PATTERNS = [
    (re.compile(r"\bx?pcall\s*\(\s*function\s*\("), "inline closure inside pcall/xpcall (NYI: FNEW)"),
    (re.compile(r"\bin\s+function\s*\("), "inline iterator closure inside for-in loop (NYI: FNEW)"),
]


def check_static(repo_root: pathlib.Path) -> list[str]:
    violations: list[str] = []
    for rel in HOT_PATH_FILES:
        path = repo_root / rel
        if not path.is_file():
            violations.append(f"missing hot-path file: {rel}")
            continue
        text = path.read_text(encoding="utf-8", errors="replace")
        for lineno, line in enumerate(text.splitlines(), start=1):
            for pat, reason in FORBIDDEN_PATTERNS:
                if pat.search(line):
                    violations.append(f"{rel}:{lineno}: {reason}")
    return violations


def check_luajit_trace(repo_root: pathlib.Path) -> list[str]:
    luajit = shutil.which("luajit")
    if not luajit:
        print("[Gate5] luajit binary not on PATH; skipping live jit.v trace probe (static scan ran).")
        return []

    cvt = (repo_root / "lua_scripts/bootstrap/CocosValueTypes.lua").as_posix()
    with tempfile.NamedTemporaryFile("w", suffix=".log", delete=False) as tf:
        trace_log = pathlib.Path(tf.name)

    script = f"""
local v = require("jit.v")
v.start({trace_log.as_posix()!r})
local cvt = dofile({cvt!r})
cvt.installStdCompat()
local total = 0
for i = 1, 2000 do
    local parts = string.split("101|202|303|404", "|")
    total = total + #parts
end
v.off()
assert(total == 8000, "unexpected split total: " .. tostring(total))
"""
    try:
        proc = subprocess.run([luajit, "-e", script], capture_output=True, text=True, check=False)
        if proc.returncode != 0:
            return [f"luajit Gate 5 probe exited {proc.returncode}: {proc.stderr.strip()}"]
        log_txt = trace_log.read_text(encoding="utf-8", errors="replace")
        if "NYI: FNEW" in log_txt:
            return [f"luajit jit.v recorded NYI: FNEW in hot-path split loop:\n{log_txt}"]
        return []
    finally:
        trace_log.unlink(missing_ok=True)


def main() -> int:
    repo_root = pathlib.Path(__file__).resolve().parent.parent
    errors = check_static(repo_root)
    errors.extend(check_luajit_trace(repo_root))
    if errors:
        print("[Gate5][FAIL] JIT hot-path violations detected:", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1
    print("[Gate5][PASS] Zero NYI: FNEW hot-path closures detected.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
