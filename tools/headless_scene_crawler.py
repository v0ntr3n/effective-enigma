#!/usr/bin/env python3
"""
Automated Headless Scene Crawler & toluafix Ref/_luaID Leak Auditor (Pillar 7).

Drives a sandboxed Headless GCLIENT + local cobalt-relay gserver instance over the
UiDevToolsServer JSON-RPC bridge, cycling through core UI panels & scenes N times
each (default: 3) while auditing:
  1. Zero `[LUA ERROR]` / `showFatal` / RPC decode or server errors in telemetry.
  2. Non-empty DFS widget tree (`LuaHelpers_WidgetTree` via `get_ui_tree`) on every open.
  3. Clean panel/scene teardown (`open_panels == 0` after close / return to MainScene).
  4. Post-GC `toluafix_refid_ptr_mapping` live C++ Ref* count + Lua GC KB across cycles
     (uses C++ `get_lua_ref_stats` if available, falling back seamlessly to `eval_lua`
     with `collectgarbage("collect")` + `debug.getregistry()["toluafix_refid_ptr_mapping"]`),
     flagging monotonic per-cycle leaks.

Never touches live production gserver (12412/8160) or the user's desktop GCLIENT.

Usage:
    python tools/headless_scene_crawler.py --cycles 3
    python tools/headless_scene_crawler.py --cycles 5 --fail-on-leak --report-json leak_report.json
    python tools/headless_scene_crawler.py --filter "bag|formation|arena" --cycles 3
"""

from __future__ import annotations

import argparse
import json
import os
import pathlib
import re
import socket
import sys
import time
from dataclasses import asdict, dataclass, field
from typing import Any, Dict, List, Optional, Tuple

REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
TOOLS_DIR = pathlib.Path(__file__).resolve().parent
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from ui_monkey_crawler import (  # noqa: E402
    DEFAULT_GM_SEED_COMMANDS,
    SandboxStack,
    UiDevToolsClient,
    _detect_default_binaries,
)


# ==============================================================================
# Default Core UI Targets (Bag, Formation, Hero, Forge/SoulStone, Arena, Tower,
# Shop, Guild, Mail, Events)
# ==============================================================================
@dataclass(frozen=True)
class CrawlTarget:
    category: str
    key: str
    kind: str = "panel"  # "panel" or "scene"
    tm: bool = False
    min_widgets: int = 1


DEFAULT_TARGETS: Tuple[CrawlTarget, ...] = (
    CrawlTarget(category="Bag", key="bagItemPanel", kind="panel"),
    CrawlTarget(category="Bag", key="bagArmPanel", kind="panel"),
    CrawlTarget(category="Formation", key="formationScene", kind="scene"),
    CrawlTarget(category="Hero", key="bagSoulPanel", kind="panel"),
    CrawlTarget(category="Hero", key="raffleMainPanel", kind="panel"),
    CrawlTarget(category="Forge/Refinery", key="decomposePanel", kind="panel"),
    CrawlTarget(category="SoulStone", key="hunshiAltarPanel", kind="panel"),
    CrawlTarget(category="Arena", key="arenaScene", kind="scene"),
    CrawlTarget(category="Tower", key="babelTowerMainPanel", kind="panel"),
    CrawlTarget(category="Shop", key="goldShopPanel", kind="panel"),
    CrawlTarget(category="Guild", key="legionJoinPanel", kind="panel"),
    CrawlTarget(category="Mail", key="mailPanel", kind="panel"),
    CrawlTarget(category="Events", key="actNineYearsPanel", kind="panel"),
    CrawlTarget(category="Events", key="taskPanel", kind="panel"),
)


@dataclass
class CycleSample:
    cycle: int
    open_ok: bool
    widget_count: int
    button_count: int
    lua_errors: List[Any] = field(default_factory=list)
    rpc_errors: List[Any] = field(default_factory=list)
    fatal_messages: List[str] = field(default_factory=list)
    open_panels_after_close: int = 0
    ref_ptr_count: int = 0
    ref_func_count: int = 0
    ref_type_count: int = 0
    ref_id_max: int = 0
    lua_gc_kb: float = 0.0
    strict_qa_errors: int = 0
    stats_source: str = "eval_lua"
    duration_ms: int = 0


@dataclass
class TargetAuditReport:
    category: str
    key: str
    kind: str
    cycles: int
    passed: bool
    leak_status: str  # "CLEAN", "WARN", "LEAK"
    leak_suspected: bool
    monotonic_ref_growth: bool
    post_warmup_ref_delta: int
    total_ref_delta: int
    post_warmup_gc_delta_kb: float
    min_widget_count: int
    total_lua_errors: int
    total_rpc_errors: int
    total_fatals: int
    failure_reasons: List[str] = field(default_factory=list)
    samples: List[CycleSample] = field(default_factory=list)


# ==============================================================================
# Helpers: Port Allocation, Binary Discovery, Lua/C++ Ref-Leak Telemetry
# ==============================================================================
def _is_port_free(port: int) -> bool:
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        try:
            s.bind(("127.0.0.1", port))
            return True
        except OSError:
            return False


def _pick_free_port(preferred: int, span: int = 40) -> int:
    for p in range(preferred, preferred + span):
        if _is_port_free(p):
            return p
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.bind(("127.0.0.1", 0))
        return int(s.getsockname()[1])


def _binary_supports_flag(binary: pathlib.Path, flag: str) -> bool:
    try:
        data = binary.read_bytes()
        return flag.encode("ascii") in data
    except OSError:
        return False


def resolve_binaries(
    repo_root: pathlib.Path,
    gserver_arg: Optional[str],
    gclient_arg: Optional[str],
    resources_arg: Optional[str],
    base_assets_arg: Optional[str],
) -> Dict[str, Optional[pathlib.Path]]:
    defaults = _detect_default_binaries(repo_root)
    is_win = os.name == "nt"
    exe = ".exe" if is_win else ""

    # 1. gserver: prefer explicit arg/env, else newest among release / dev-fast / debug
    gserver_bin: Optional[pathlib.Path] = None
    if gserver_arg:
        gserver_bin = pathlib.Path(gserver_arg)
    elif os.environ.get("GSERVER_BIN"):
        gserver_bin = pathlib.Path(os.environ["GSERVER_BIN"])
    else:
        cands = [
            repo_root / "cobalt-relay" / "target" / "release" / f"gserver{exe}",
            repo_root / "cobalt-relay" / "target" / "dev-fast" / f"gserver{exe}",
            repo_root / "cobalt-relay" / "target" / "debug" / f"gserver{exe}",
        ]
        if defaults.get("gserver"):
            cands.append(defaults["gserver"])  # type: ignore[arg-type]
        existing = [p for p in cands if p and p.is_file()]
        if existing:
            gserver_bin = max(existing, key=lambda p: p.stat().st_mtime)
        else:
            gserver_bin = defaults.get("gserver")

    # 2. GCLIENT: prefer explicit arg/env, else local kestrel-canvas builds, else default
    gclient_bin: Optional[pathlib.Path] = None
    if gclient_arg:
        gclient_bin = pathlib.Path(gclient_arg)
    elif os.environ.get("GCLIENT_BIN"):
        gclient_bin = pathlib.Path(os.environ["GCLIENT_BIN"])
    else:
        gc_cands: List[pathlib.Path] = [
            repo_root / "kestrel-canvas" / "build" / "bin" / "gclient" / f"GCLIENT{exe}",
            repo_root / "kestrel-canvas" / "build-headless" / "bin" / "gclient" / f"GCLIENT{exe}",
            repo_root / "kestrel-canvas" / "build-qa" / "bin" / "gclient" / f"GCLIENT{exe}",
        ]
        if defaults.get("gclient"):
            gc_cands.append(defaults["gclient"])  # type: ignore[arg-type]
        existing_gc = [p for p in gc_cands if p and p.is_file()]
        gclient_bin = existing_gc[0] if existing_gc else defaults.get("gclient")

    resources_dir = (
        pathlib.Path(resources_arg)
        if resources_arg
        else defaults.get("resources")
    )
    base_assets_dir = (
        pathlib.Path(base_assets_arg)
        if base_assets_arg
        else defaults.get("base_assets")
    )
    return {
        "gserver": gserver_bin,
        "gclient": gclient_bin,
        "resources": resources_dir,
        "base_assets": base_assets_dir,
    }


INSTALL_FATAL_HOOK_LUA = r"""
_G.__CRAWLER_FATALS = {}
if Logger and type(Logger.showFatal) == "function" and not Logger.__crawlerHooked then
  local origFatal = Logger.showFatal
  Logger.__crawlerHooked = true
  Logger.showFatal = function(msg, ...)
    table.insert(_G.__CRAWLER_FATALS, tostring(msg or "showFatal"))
    return origFatal(msg, ...)
  end
end
return true
"""

COLLECT_REF_STATS_LUA = r"""
collectgarbage("collect")
collectgarbage("collect")
local reg = debug.getregistry()
local ptrMap = reg["toluafix_refid_ptr_mapping"]
local funcMap = reg["toluafix_refid_function_mapping"]
local typeMap = reg["toluafix_refid_type_mapping"]
local ptrCount = 0
local maxId = 0
if type(ptrMap) == "table" then
  for k, _ in pairs(ptrMap) do
    ptrCount = ptrCount + 1
    local kn = tonumber(k)
    if kn and kn > maxId then maxId = kn end
  end
end
local funcCount = 0
if type(funcMap) == "table" then
  for _ in pairs(funcMap) do
    funcCount = funcCount + 1
  end
end
local typeCount = 0
if type(typeMap) == "table" then
  for _ in pairs(typeMap) do
    typeCount = typeCount + 1
  end
end
local fatals = _G.__CRAWLER_FATALS or {}
_G.__CRAWLER_FATALS = {}
return {
  ref_ptr_count = ptrCount,
  ref_func_count = funcCount,
  ref_type_count = typeCount,
  ref_id_max = maxId,
  lua_gc_kb = collectgarbage("count"),
  fatals = fatals,
}
"""


def _eval_lua(client: UiDevToolsClient, code: str, timeout: float = 20.0) -> Any:
    resp = client.call("eval_lua", {"code": code}, timeout=timeout)
    if not resp.get("ok"):
        raise RuntimeError(f"eval_lua failed: {resp.get('error')}")
    return resp.get("result")


def _collect_gc_and_ref_stats(
    client: UiDevToolsClient,
    use_cpp_rpc: List[Optional[bool]],
) -> Dict[str, Any]:
    """Drain Cocos/Axmol AutoreleasePool (wait 2 frames), run full Lua GC, and read toluafix Ref stats."""
    # First GC pass + 2 frames so C++ AutoreleasePool::clear() releases unreferenced Ref* objects
    _eval_lua(client, 'collectgarbage("collect"); return true')
    client.call("wait_settle", {"min_frames": 2, "quiet_frames": 1, "timeout_ms": 3000}, timeout=10.0)

    # Probe C++ UiDevToolsServer `get_lua_ref_stats` (Pillar 6) once; fall back cleanly if absent
    cpp_stats: Optional[Dict[str, Any]] = None
    if use_cpp_rpc[0] is not False:
        try:
            resp = client.call("get_lua_ref_stats", {}, timeout=10.0)
            if resp.get("ok") and isinstance(resp.get("result"), dict):
                use_cpp_rpc[0] = True
                cpp_stats = resp["result"]
            else:
                use_cpp_rpc[0] = False
        except Exception:
            use_cpp_rpc[0] = False

    lua_stats = _eval_lua(client, COLLECT_REF_STATS_LUA)
    if not isinstance(lua_stats, dict):
        lua_stats = {}

    if cpp_stats is not None:
        ptr_cnt = int(
            cpp_stats.get("toluafix_refid_ptr_count")
            or cpp_stats.get("ref_ptr_count")
            or cpp_stats.get("live_refs")
            or lua_stats.get("ref_ptr_count")
            or 0
        )
        func_cnt = int(
            cpp_stats.get("toluafix_refid_func_count")
            or lua_stats.get("ref_func_count")
            or 0
        )
        strict_qa_errs = int(cpp_stats.get("strict_qa_errors") or 0)
        gc_kb = float(
            cpp_stats.get("lua_memory_kb")
            or cpp_stats.get("lua_gc_kb")
            or lua_stats.get("lua_gc_kb")
            or 0.0
        )
        source = "cpp:get_lua_ref_stats"
    else:
        ptr_cnt = int(lua_stats.get("ref_ptr_count") or 0)
        func_cnt = int(lua_stats.get("ref_func_count") or 0)
        strict_qa_errs = 0
        gc_kb = float(lua_stats.get("lua_gc_kb") or 0.0)
        source = "eval_lua"

    fatals_raw = lua_stats.get("fatals")
    fatals = list(fatals_raw) if isinstance(fatals_raw, list) else []
    return {
        "ref_ptr_count": ptr_cnt,
        "ref_func_count": func_cnt,
        "ref_type_count": int(lua_stats.get("ref_type_count") or 0),
        "ref_id_max": int(lua_stats.get("ref_id_max") or 0),
        "lua_gc_kb": round(gc_kb, 1),
        "strict_qa_errors": strict_qa_errs,
        "fatals": fatals,
        "source": source,
    }


def _count_tree_widgets(tree_resp: Dict[str, Any]) -> Tuple[int, int]:
    """Count total interactive/visible widget nodes and button-like nodes returned by get_ui_tree."""
    res = tree_resp.get("result")
    if not isinstance(res, dict):
        return (0, 0)

    widgets = res.get("widgets")
    if isinstance(widgets, list):
        total = len(widgets)
        buttons = sum(
            1
            for w in widgets
            if isinstance(w, dict)
            and (w.get("touch_enabled") or str(w.get("kind") or "") in {"button", "checkbox", "list_cell"})
        )
        if total > 0:
            return (total, buttons)

    # Fallback: recurse over hierarchical `nodes` / `tree` / `children` if present
    def _walk(node: Any) -> Tuple[int, int]:
        if isinstance(node, list):
            t, b = 0, 0
            for item in node:
                nt, nb = _walk(item)
                t += nt
                b += nb
            return (t, b)
        if isinstance(node, dict):
            t = 1
            b = 1 if (node.get("touch_enabled") or str(node.get("kind") or "") == "button") else 0
            for child_key in ("children", "nodes", "widgets"):
                if child_key in node:
                    nt, nb = _walk(node[child_key])
                    t += nt
                    b += nb
            return (t, b)
        return (0, 0)

    for key in ("tree", "root", "nodes", "panels"):
        if key in res:
            t, b = _walk(res[key])
            if t > 0:
                return (t, b)
    total_count = int(res.get("total_nodes") or res.get("count") or 0)
    return (total_count, 0)


def _open_target(client: UiDevToolsClient, target: CrawlTarget) -> Tuple[bool, str]:
    if target.kind == "scene":
        const_tbl = "g.sceneNameConst_TM" if target.tm else "g.sceneNameConst"
        r = _eval_lua(
            client,
            f"""
local name = {const_tbl} and {const_tbl}["{target.key}"]
if not name then return {{ok=false, err="unknown_scene_key:{target.key}"}} end
g.moduleManager.open(name)
return {{ok=true, name=name}}
""",
        )
        client.call("wait_settle", {"min_frames": 6, "quiet_frames": 2, "timeout_ms": 8000}, timeout=15.0)
        if not isinstance(r, dict) or not r.get("ok"):
            return (False, str(r))
        return (True, str(r.get("name") or target.key))

    resp = client.call(
        "open_and_settle",
        {
            "panel": target.key,
            "tm": target.tm,
            "min_frames": 4,
            "quiet_frames": 2,
            "timeout_ms": 8000,
        },
        timeout=15.0,
    )
    if not resp.get("ok"):
        return (False, str(resp.get("error") or resp))
    return (True, target.key)


def _close_target(client: UiDevToolsClient, target: CrawlTarget) -> int:
    if target.kind == "scene":
        client.call("close_all_panels", {}, timeout=10.0)
        client.call("ensure_main_scene", {"tm": target.tm, "timeout_ms": 8000}, timeout=15.0)
    else:
        client.call("close_all_panels", {}, timeout=10.0)
    client.call("wait_settle", {"min_frames": 3, "quiet_frames": 1, "timeout_ms": 4000}, timeout=10.0)
    st = client.call("get_state", {}, timeout=10.0).get("result") or {}
    open_panels = st.get("open_panels")
    if isinstance(open_panels, list):
        return len(open_panels)
    return 0


def audit_target(
    client: UiDevToolsClient,
    target: CrawlTarget,
    cycles: int,
    leak_ref_threshold: int,
    fail_on_leak: bool,
    use_cpp_rpc: List[Optional[bool]],
) -> TargetAuditReport:
    # Normalize to clean MainScene before cycling
    client.call("close_all_panels", {}, timeout=10.0)
    client.call("ensure_main_scene", {"tm": target.tm, "timeout_ms": 8000}, timeout=15.0)
    _collect_gc_and_ref_stats(client, use_cpp_rpc)

    samples: List[CycleSample] = []
    failure_reasons: List[str] = []

    def _run_one_cycle(cycle_num: int) -> CycleSample:
        t0 = time.perf_counter()
        client.call("clear_telemetry", {}, timeout=10.0)
        open_ok, open_detail = _open_target(client, target)

        tree_resp = client.call(
            "get_ui_tree",
            {"top_panel_only": (target.kind == "panel"), "max_nodes": 500},
            timeout=15.0,
        )
        widget_count, button_count = _count_tree_widgets(tree_resp)

        tel = client.call("get_telemetry", {}, timeout=10.0).get("result") or {}
        lua_errors = tel.get("lua_errors") if isinstance(tel.get("lua_errors"), list) else []
        rpc_errors = tel.get("rpc_errors") if isinstance(tel.get("rpc_errors"), list) else []

        lingering = _close_target(client, target)
        stats = _collect_gc_and_ref_stats(client, use_cpp_rpc)

        # Also capture any late errors raised during close / dispose
        tel_close = client.call("get_telemetry", {}, timeout=10.0).get("result") or {}
        close_lua = tel_close.get("lua_errors") if isinstance(tel_close.get("lua_errors"), list) else []
        close_rpc = tel_close.get("rpc_errors") if isinstance(tel_close.get("rpc_errors"), list) else []
        if len(close_lua) > len(lua_errors):
            lua_errors = close_lua
        if len(close_rpc) > len(rpc_errors):
            rpc_errors = close_rpc

        fatals: List[str] = list(stats.get("fatals") or [])
        elapsed_ms = int((time.perf_counter() - t0) * 1000)

        sample = CycleSample(
            cycle=cycle_num,
            open_ok=open_ok,
            widget_count=widget_count,
            button_count=button_count,
            lua_errors=lua_errors,
            rpc_errors=rpc_errors,
            fatal_messages=fatals,
            open_panels_after_close=lingering,
            ref_ptr_count=int(stats["ref_ptr_count"]),
            ref_func_count=int(stats["ref_func_count"]),
            ref_type_count=int(stats["ref_type_count"]),
            ref_id_max=int(stats["ref_id_max"]),
            lua_gc_kb=float(stats["lua_gc_kb"]),
            strict_qa_errors=int(stats.get("strict_qa_errors") or 0),
            stats_source=str(stats["source"]),
            duration_ms=elapsed_ms,
        )
        if not open_ok:
            failure_reasons.append(f"cycle {cycle_num}: open failed ({open_detail})")
        if widget_count < target.min_widgets:
            failure_reasons.append(f"cycle {cycle_num}: empty widget tree (widgets={widget_count})")
        if lua_errors:
            failure_reasons.append(f"cycle {cycle_num}: {len(lua_errors)} lua_error(s): {lua_errors[0]}")
        if rpc_errors:
            failure_reasons.append(f"cycle {cycle_num}: {len(rpc_errors)} rpc_error(s): {rpc_errors[0]}")
        if fatals:
            failure_reasons.append(f"cycle {cycle_num}: {len(fatals)} showFatal(s): {fatals[0]}")
        if lingering > 0:
            failure_reasons.append(f"cycle {cycle_num}: {lingering} panel(s) remained open after close")
        return sample

    for cycle in range(1, cycles + 1):
        samples.append(_run_one_cycle(cycle))

    # If cycles == 3 and only a single post-warmup jump occurred (e.g. an async timer/cache),
    # run 1 confirmation cycle to distinguish a 1-shot spike from a true monotonic leak.
    if len(samples) == 3 and (samples[2].ref_ptr_count - samples[1].ref_ptr_count) > leak_ref_threshold:
        samples.append(_run_one_cycle(4))

    # Monotonic leak analysis across post-warmup cycles (cycle 1 warms caches/singletons)
    refs = [s.ref_ptr_count for s in samples]
    gcs = [s.lua_gc_kb for s in samples]
    total_ref_delta = (refs[-1] - refs[0]) if len(refs) >= 2 else 0
    if len(refs) >= 4:
        post_deltas = [refs[i] - refs[i - 1] for i in range(2, len(refs))]
        post_warmup_ref_delta = refs[-1] - refs[1]
        post_warmup_gc_delta = round(gcs[-1] - gcs[1], 1)
    elif len(refs) == 3:
        post_deltas = [refs[1] - refs[0], refs[2] - refs[1]]
        post_warmup_ref_delta = refs[2] - refs[1]
        post_warmup_gc_delta = round(gcs[2] - gcs[1], 1)
    elif len(refs) == 2:
        post_deltas = [refs[1] - refs[0]]
        post_warmup_ref_delta = refs[1] - refs[0]
        post_warmup_gc_delta = round(gcs[1] - gcs[0], 1)
    else:
        post_deltas = []
        post_warmup_ref_delta = 0
        post_warmup_gc_delta = 0.0

    monotonic_ref_growth = bool(post_deltas) and all(d > 0 for d in post_deltas)
    leak_suspected = monotonic_ref_growth and (post_warmup_ref_delta > leak_ref_threshold)
    if leak_suspected:
        leak_status = "LEAK"
        if fail_on_leak:
            failure_reasons.append(
                f"monotonic toluafix Ref leak detected: post-warmup +{post_warmup_ref_delta} "
                f"(threshold={leak_ref_threshold}, trajectory={refs})"
            )
    elif monotonic_ref_growth and post_warmup_ref_delta > 0:
        leak_status = "WARN"
    else:
        leak_status = "CLEAN"

    return TargetAuditReport(
        category=target.category,
        key=target.key,
        kind=target.kind,
        cycles=cycles,
        passed=(len(failure_reasons) == 0),
        leak_status=leak_status,
        leak_suspected=leak_suspected,
        monotonic_ref_growth=monotonic_ref_growth,
        post_warmup_ref_delta=post_warmup_ref_delta,
        total_ref_delta=total_ref_delta,
        post_warmup_gc_delta_kb=post_warmup_gc_delta,
        min_widget_count=min((s.widget_count for s in samples), default=0),
        total_lua_errors=sum(len(s.lua_errors) for s in samples),
        total_rpc_errors=sum(len(s.rpc_errors) for s in samples),
        total_fatals=sum(len(s.fatal_messages) for s in samples),
        failure_reasons=failure_reasons,
        samples=samples,
    )


def print_summary_table(reports: List[TargetAuditReport], elapsed_s: float, stats_source: str) -> None:
    header = (
        f"{'STATUS':<6} {'CATEGORY':<14} {'PANEL/SCENE':<24} {'WDG':>4} "
        f"{'LUA':>3} {'RPC':>3} {'FTL':>3} {'LEAK':<5} {'dREF':>6} {'REF TRAJECTORY':<22} {'GC KB (c1->cN)'}"
    )
    print("\n" + header, flush=True)
    print("-" * len(header), flush=True)
    for r in reports:
        status = "PASS" if r.passed else "FAIL"
        refs_str = "->".join(str(s.ref_ptr_count) for s in r.samples)
        gc_str = f"{r.samples[0].lua_gc_kb:.0f}->{r.samples[-1].lua_gc_kb:.0f} ({r.post_warmup_gc_delta_kb:+.0f})" if r.samples else "-"
        print(
            f"{status:<6} {r.category:<14} {r.key:<24} {r.min_widget_count:>4} "
            f"{r.total_lua_errors:>3} {r.total_rpc_errors:>3} {r.total_fatals:>3} "
            f"{r.leak_status:<5} {r.post_warmup_ref_delta:>+6} {refs_str:<22} {gc_str}",
            flush=True,
        )
        for reason in r.failure_reasons:
            print(f"       -> {reason}", flush=True)
    print("-" * len(header), flush=True)
    passed = sum(1 for r in reports if r.passed)
    leaks = sum(1 for r in reports if r.leak_suspected)
    warns = sum(1 for r in reports if r.leak_status == "WARN")
    lua_tot = sum(r.total_lua_errors for r in reports)
    rpc_tot = sum(r.total_rpc_errors for r in reports)
    ftl_tot = sum(r.total_fatals for r in reports)
    print(
        f"SUMMARY: {passed}/{len(reports)} PASSED in {elapsed_s:.2f}s | "
        f"lua_errors={lua_tot} rpc_errors={rpc_tot} fatals={ftl_tot} | "
        f"leaks={leaks} warns={warns} | ref_probe={stats_source}",
        flush=True,
    )


def parse_args(argv: Optional[List[str]] = None) -> argparse.Namespace:
    ap = argparse.ArgumentParser(
        description="Automated Headless Scene Crawler & toluafix Ref/_luaID Leak Auditor (Pillar 7)."
    )
    ap.add_argument("--cycles", type=int, default=3, help="Open/close cycles per panel (default: 3)")
    ap.add_argument("--filter", type=str, default=None, help="Regex filter on category or panel/scene key")
    ap.add_argument(
        "--panels",
        type=str,
        default=None,
        help="Comma-separated panel/scene keys to crawl instead of the default 14-target core suite",
    )
    ap.add_argument(
        "--addr",
        type=str,
        default=None,
        help="Attach to an existing sandboxed UiDevToolsServer (host:port) instead of spawning SandboxStack",
    )
    ap.add_argument("--gserver-bin", type=str, default=None, help="Path to gserver binary")
    ap.add_argument("--gclient-bin", type=str, default=None, help="Path to GCLIENT binary")
    ap.add_argument("--resources-dir", type=str, default=None, help="Path to GCLIENT resources directory")
    ap.add_argument("--base-assets-dir", type=str, default=None, help="Optional --base-assets-dir override path")
    ap.add_argument("--clone-db", type=str, default=None, help="Optional SQLite DB to clone (default: fresh DB)")
    ap.add_argument("--http-port", type=int, default=12490, help="Isolated sandbox HTTP port (default: 12490)")
    ap.add_argument("--tcp-port", type=int, default=8240, help="Isolated sandbox TCP port (default: 8240)")
    ap.add_argument("--devtools-port", type=int, default=18160, help="Isolated sandbox DevTools port (default: 18160)")
    ap.add_argument("--time-scale", type=float, default=10.0, help="Turbo scheduler time scale (default: 10.0)")
    ap.add_argument("--no-seed-gm", action="store_true", help="Skip GM seeding of test account")
    ap.add_argument("--show-window", action="store_true", help="Show GCLIENT window instead of headless hidden mode")
    ap.add_argument(
        "--leak-ref-threshold",
        type=int,
        default=20,
        help="Post-warmup monotonic toluafix Ref* growth threshold to flag LEAK (default: 20)",
    )
    ap.add_argument(
        "--fail-on-leak",
        action="store_true",
        help="Exit non-zero when any panel exceeds --leak-ref-threshold monotonically",
    )
    ap.add_argument("--report-json", type=str, default=None, help="Optional path to write full JSON audit report")
    return ap.parse_args(argv)


def main(argv: Optional[List[str]] = None) -> int:
    args = parse_args(argv)
    if args.cycles < 1:
        raise SystemExit("--cycles must be >= 1")

    if args.panels:
        targets = [
            CrawlTarget(
                category="Custom",
                key=k.strip(),
                kind="scene" if k.strip().endswith("Scene") else "panel",
            )
            for k in args.panels.split(",")
            if k.strip()
        ]
    else:
        targets = list(DEFAULT_TARGETS)

    if args.filter:
        pat = re.compile(args.filter, re.IGNORECASE)
        targets = [t for t in targets if pat.search(t.category) or pat.search(t.key)]
    if not targets:
        raise SystemExit("No targets matched the given --panels / --filter")

    t_start = time.perf_counter()
    stack: Optional[SandboxStack] = None
    client: Optional[UiDevToolsClient] = None
    reports: List[TargetAuditReport] = []
    use_cpp_rpc: List[Optional[bool]] = [None]

    try:
        if args.addr:
            addr = args.addr
            print(f"[CRAWLER] Attaching to UiDevToolsServer at {addr}", flush=True)
        else:
            bins = resolve_binaries(
                REPO_ROOT,
                args.gserver_bin,
                args.gclient_bin,
                args.resources_dir,
                args.base_assets_dir,
            )
            gserver_bin = bins["gserver"]
            gclient_bin = bins["gclient"]
            resources_dir = bins["resources"]
            if gserver_bin is None or not gserver_bin.is_file():
                raise FileNotFoundError(f"gserver binary not found: {gserver_bin}")
            if gclient_bin is None or not gclient_bin.is_file():
                raise FileNotFoundError(f"GCLIENT binary not found: {gclient_bin}")
            if resources_dir is None or not resources_dir.is_dir():
                raise FileNotFoundError(f"Resources directory not found: {resources_dir}")

            http_port = _pick_free_port(args.http_port)
            tcp_port = _pick_free_port(args.tcp_port)
            devtools_port = _pick_free_port(args.devtools_port)
            supports_turbo = _binary_supports_flag(gclient_bin, "--turbo-test")
            supports_hidden = _binary_supports_flag(gclient_bin, "--hidden-window")
            supports_norender = _binary_supports_flag(gclient_bin, "--no-render")

            clone_db = pathlib.Path(args.clone_db) if args.clone_db else None
            stack = SandboxStack(
                repo_root=REPO_ROOT,
                gserver_bin=gserver_bin,
                gclient_bin=gclient_bin,
                resources_dir=resources_dir,
                base_assets_dir=bins["base_assets"],
                clone_db_path=clone_db,
                http_port=http_port,
                tcp_port=tcp_port,
                devtools_port=devtools_port,
                turbo_test=supports_turbo,
                hidden_window=(False if args.show_window else (True if supports_hidden else None)),
                no_render=(False if args.show_window else (True if supports_norender else None)),
            )
            print(
                f"[CRAWLER] Spawning isolated SandboxStack "
                f"(gserver={gserver_bin.name}, gclient={gclient_bin.name}, "
                f"ports={http_port}/{tcp_port}/{devtools_port}, turbo={supports_turbo})",
                flush=True,
            )
            addr = stack.start(pid_name="headless_scene_crawler_bot")

        client = UiDevToolsClient.from_addr(addr, timeout=30.0)

        # Login to MainScene
        login_resp = client.call(
            "login_and_enter",
            {"uname": "SceneCrawlerBot", "sex": 1, "timeout_ms": 45000},
            timeout=55.0,
        )
        if not login_resp.get("ok"):
            raise RuntimeError(f"login_and_enter failed: {login_resp}")

        # Enable Lua turbo mode for fast deterministic settles
        client.call(
            "set_turbo_mode",
            {
                "enabled": True,
                "time_scale": args.time_scale,
                "skip_animations": True,
                "skip_battles": True,
                "suppress_toasts": True,
            },
            timeout=10.0,
        )

        # Seed unlocked account via GM commands so all features (Forge, Tower, Arena, Guild, Events) open cleanly
        if not args.no_seed_gm:
            print(f"[CRAWLER] Seeding test account ({len(DEFAULT_GM_SEED_COMMANDS)} GM commands)...", flush=True)
            for cmd in DEFAULT_GM_SEED_COMMANDS:
                client.call("gm_and_settle", {"cmd": cmd, "timeout_ms": 4000}, timeout=10.0)
            client.call("close_all_panels", {}, timeout=10.0)
            client.call("ensure_main_scene", {"tm": False, "timeout_ms": 8000}, timeout=15.0)

        # Install Logger.showFatal trap in Lua VM
        _eval_lua(client, INSTALL_FATAL_HOOK_LUA)
        baseline = _collect_gc_and_ref_stats(client, use_cpp_rpc)
        print(
            f"[CRAWLER] Baseline MainScene: toluafix_refs={baseline['ref_ptr_count']} "
            f"(type_map={baseline['ref_type_count']}, max_id={baseline['ref_id_max']}), "
            f"lua_gc={baseline['lua_gc_kb']:.1f} KB, probe={baseline['source']}",
            flush=True,
        )

        # Cycle through each target N times
        for target in targets:
            rep = audit_target(
                client=client,
                target=target,
                cycles=args.cycles,
                leak_ref_threshold=args.leak_ref_threshold,
                fail_on_leak=args.fail_on_leak,
                use_cpp_rpc=use_cpp_rpc,
            )
            reports.append(rep)

        elapsed_s = time.perf_counter() - t_start
        stats_source = reports[0].samples[0].stats_source if (reports and reports[0].samples) else baseline["source"]
        print_summary_table(reports, elapsed_s, stats_source)

        if args.report_json:
            out_path = pathlib.Path(args.report_json)
            out_path.parent.mkdir(parents=True, exist_ok=True)
            payload = {
                "schema_version": 1,
                "cycles": args.cycles,
                "elapsed_seconds": round(elapsed_s, 3),
                "leak_ref_threshold": args.leak_ref_threshold,
                "fail_on_leak": args.fail_on_leak,
                "stats_source": stats_source,
                "baseline": baseline,
                "passed_count": sum(1 for r in reports if r.passed),
                "total_count": len(reports),
                "all_passed": all(r.passed for r in reports),
                "targets": [asdict(r) for r in reports],
            }
            out_path.write_text(json.dumps(payload, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
            print(f"[CRAWLER] JSON report written to {out_path}", flush=True)

        return 0 if all(r.passed for r in reports) else 1
    finally:
        if client is not None:
            client.close()
        if stack is not None:
            stack.stop()


if __name__ == "__main__":
    raise SystemExit(main())
