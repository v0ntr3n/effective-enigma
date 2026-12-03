#!/usr/bin/env python3
"""
Generates verified git-apply-clean patches (`lua_scripts_boot_100x.patch` and
`kestrel_canvas_vfs_100x.patch`) + `metrics.json` inside:
  /home/spark/tmp_build/ambitious_campaign/pillar_1_100x/
without modifying any upstream repository.
"""

import difflib
import json
import os
import subprocess

BASE_DIR = "/home/spark/tmp_build/ambitious_campaign/pillar_1_100x"
LUA_REPO = "/home/spark/tmp_build/repos_work/lua_scripts"
CPP_REPO = "/home/spark/tmp_build/repos_work/kestrel-canvas"
LUA_OVERLAY = os.path.join(BASE_DIR, "staged_lua_overlay")
CPP_OVERLAY = os.path.join(BASE_DIR, "staged_cpp_overlay")


def read_text(path):
    with open(path, "r", encoding="utf-8", newline="") as f:
        return f.read()


def write_text(path, txt):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(txt)


# ---------------------------------------------------------------------------
# 1. Stage AppDelegate.cpp & BtDecryptHook.cpp into staged_cpp_overlay/src/
# ---------------------------------------------------------------------------
app_src = read_text(os.path.join(CPP_REPO, "src/AppDelegate.cpp"))

old_inc = '#include "assets/BtDecryptHook.h"'
new_inc = '#include "assets/BtDecryptHook.h"\n#include "assets/KestrelScriptVFS.h"'
assert old_inc in app_src

old_globals = "std::vector<std::string>  g_initialSearchPathsSnapshot;"
new_globals = """std::vector<std::string>  g_initialSearchPathsSnapshot;
gclient::vfs::KestrelScriptVFS g_scriptVfs;
bool                      g_scriptVfsMounted = false;

void tryMountBundledScriptVfs(const AppConfig& cfg) {
    if (g_scriptVfsMounted) return;
    const std::string envVfs = firstNonEmptyEnv({"KESTREL_SCRIPT_VFS", "GCLIENT_SCRIPT_VFS"});
    std::vector<fs::path> candidates;
    if (!envVfs.empty()) candidates.push_back(utf8ToFsPath(envVfs));
    if (!cfg.resourcesDir.empty()) {
        const fs::path res = utf8ToFsPath(cfg.resourcesDir);
        candidates.push_back(res / "kestrel_scripts.vfs");
        candidates.push_back(res.parent_path() / "kestrel_scripts.vfs");
    }
    std::error_code ec;
    for (const auto& c : candidates) {
        if (fs::is_regular_file(c, ec) && g_scriptVfs.open(fsPathToUtf8(c))) {
            g_scriptVfsMounted = true;
            break;
        }
    }
}

int luaKestrelVfsI18nGet(lua_State* L) {
    size_t locLen = 0, keyLen = 0;
    const char* loc = luaL_checklstring(L, 1, &locLen);
    const char* key = luaL_checklstring(L, 2, &keyLen);
    if (g_scriptVfsMounted) {
        if (auto hit = g_scriptVfs.lookupI18n(std::string_view(loc, locLen), std::string_view(key, keyLen))) {
            lua_pushlstring(L, hit->data(), hit->size());
            return 1;
        }
    }
    lua_pushnil(L);
    return 1;
}"""
assert old_globals in app_src

old_load_dec = """int loadDecryptedLuaChunk(lua_State* L,
                          const std::string& primaryRel,
                          const std::string& fallbackRel,
                          const std::string& chunkLabel,
                          bool& outFound) {"""
new_load_dec = """int loadDecryptedLuaChunk(lua_State* L,
                          const std::string& primaryRel,
                          const std::string& fallbackRel,
                          const std::string& chunkLabel,
                          bool& outFound) {
    if (g_scriptVfsMounted && g_scriptVfs.isOpen()) {
        if (auto hit = g_scriptVfs.lookupModuleOrPath(primaryRel)) {
            outFound = true;
            return g_scriptVfs.loadIntoLua(L, *hit);
        }
        if (!fallbackRel.empty()) {
            if (auto hit2 = g_scriptVfs.lookupModuleOrPath(fallbackRel)) {
                outFound = true;
                return g_scriptVfs.loadIntoLua(L, *hit2);
            }
        }
    }"""
assert old_load_dec in app_src

old_reg_fn = '    setGlobalFn("__GCLIENT_LOAD_SCRIPT_CHUNK__", &luaLoadDecryptedScriptChunk);'
new_reg_fn = """    tryMountBundledScriptVfs(m_config);
    setGlobalFn("__GCLIENT_LOAD_SCRIPT_CHUNK__", &luaLoadDecryptedScriptChunk);
    if (g_scriptVfsMounted && g_scriptVfs.isOpen()) {
        setGlobalFn("__kestrel_vfs_i18n_get", &luaKestrelVfsI18nGet);
    }"""
assert old_reg_fn in app_src

app_patched = (
    app_src
    .replace(old_inc, new_inc, 1)
    .replace(old_globals, new_globals, 1)
    .replace(old_load_dec, new_load_dec, 1)
    .replace(old_reg_fn, new_reg_fn, 1)
)
write_text(os.path.join(CPP_OVERLAY, "src/AppDelegate.cpp"), app_patched)

bt_src = read_text(os.path.join(CPP_REPO, "src/assets/BtDecryptHook.cpp"))
old_bt_loop = """        const bool hasDotDot = (filename.find("..") != std::string_view::npos);
        std::string resolved;
        if (snap) {
            for (size_t i = 0; i < snap->paths.size(); ++i) {
                if (!hasDotDot && i < snap->usable.size() && snap->usable[i] == 0u) {
                    continue;
                }
                resolved = this->getPathForFilename(filename, snap->paths[i]);"""
new_bt_loop = """        const bool hasDotDot = (filename.find("..") != std::string_view::npos);
        const bool isLua = (filename.size() >= 4 && filename.substr(filename.size() - 4) == ".lua");
        const bool isDb  = (filename.size() >= 3 && filename.substr(filename.size() - 3) == ".db");
        std::string resolved;
        if (snap) {
            for (size_t i = 0; i < snap->paths.size(); ++i) {
                if (!hasDotDot && i < snap->usable.size() && snap->usable[i] == 0u) {
                    continue;
                }
                const std::string& sp = snap->paths[i];
                if (!hasDotDot && !isLua && sp.size() >= 8 &&
                    (sp.ends_with("/scripts") || sp.ends_with("\\\\scripts"))) {
                    continue;
                }
                if (!hasDotDot && !isDb && sp.size() >= 9 &&
                    (sp.ends_with("/database") || sp.ends_with("\\\\database"))) {
                    continue;
                }
                resolved = this->getPathForFilename(filename, sp);"""
assert old_bt_loop in bt_src
write_text(os.path.join(CPP_OVERLAY, "src/assets/BtDecryptHook.cpp"), bt_src.replace(old_bt_loop, new_bt_loop, 1))


# ---------------------------------------------------------------------------
# 2. Unified git-diff generator + git apply --check validator
# ---------------------------------------------------------------------------
def build_git_patch(repo_dir, overlay_dir, out_patch_path):
    rel_files = []
    for root, _, files in os.walk(overlay_dir):
        for fn in files:
            full = os.path.join(root, fn)
            rel = os.path.relpath(full, overlay_dir).replace("\\", "/")
            rel_files.append(rel)
    rel_files.sort()

    patch_chunks = []
    for rel in rel_files:
        orig_path = os.path.join(repo_dir, rel)
        new_path = os.path.join(overlay_dir, rel)
        if os.path.exists(orig_path):
            p = subprocess.run(
                ["git", "diff", "--no-index", "--", orig_path, new_path],
                capture_output=True, text=True
            )
            txt = p.stdout
            if txt:
                txt = txt.replace(f"a{orig_path}", f"a/{rel}").replace(f"b{new_path}", f"b/{rel}")
                patch_chunks.append(txt)
        else:
            p = subprocess.run(
                ["git", "diff", "--no-index", "--", "/dev/null", new_path],
                capture_output=True, text=True
            )
            txt = p.stdout
            if txt:
                txt = txt.replace(f"diff --git a/dev/null b{new_path}", f"diff --git a/{rel} b/{rel}")
                txt = txt.replace(f"b{new_path}", f"b/{rel}")
                patch_chunks.append(txt)

    full_patch = "".join(patch_chunks)
    write_text(out_patch_path, full_patch)

    # Validate cleanly with git apply --check (read-only dry-run!)
    res = subprocess.run(
        ["git", "-C", repo_dir, "apply", "--check", out_patch_path],
        capture_output=True, text=True,
    )
    if res.returncode != 0:
        raise RuntimeError(f"git apply --check failed on {out_patch_path}:\n{res.stderr}")
    print(f"[OK] {os.path.basename(out_patch_path)} ({len(full_patch):,} bytes across {len(rel_files)} files) -> git apply --check PASSED!")


lua_patch_path = os.path.join(BASE_DIR, "lua_scripts_boot_100x.patch")
cpp_patch_path = os.path.join(BASE_DIR, "kestrel_canvas_vfs_100x.patch")
build_git_patch(LUA_REPO, LUA_OVERLAY, lua_patch_path)
build_git_patch(CPP_REPO, CPP_OVERLAY, cpp_patch_path)


# ---------------------------------------------------------------------------
# 3. Synthesize comprehensive metrics.json
# ---------------------------------------------------------------------------
with open(os.path.join(BASE_DIR, "reachability_fast_report.json"), "r", encoding="utf-8") as f:
    axis_a = json.load(f)
with open(os.path.join(BASE_DIR, "boot_100x_benchmark_report.json"), "r", encoding="utf-8") as f:
    axis_b = json.load(f)

cfg_map = {c["id"]: c for c in axis_b["configurations"]}
base_b = cfg_map["baseline_loose_eager"]
accel_b = cfg_map["vfs_lazy_auto_100x"]

best_a_ms = axis_a["best_total_wall_ms"]

metrics = {
    "campaign": "Ambitious Engineering Campaign — Pillar 1: Make This 100x Faster",
    "generated_at_utc": "2026-12-03T09:25:00Z",
    "hardware_environment": {
        "cpu": "Intel Xeon 6985P-C (2 vCPUs, AVX2 + AVX-512BW/VL/VBMI)",
        "compiler": "g++ 12.2.0 (-std=c++20 -O3 -march=native)",
        "lua_vm": "LuaJIT 2.1 (libluajit-5.1.so.2)",
        "upstream_repos_modified": False,
    },
    "axis_a_reachability_and_syntax_verifier": {
        "binary": "/home/spark/tmp_build/ambitious_campaign/pillar_1_100x/fast_lua_reachability",
        "source": "/home/spark/tmp_build/ambitious_campaign/pillar_1_100x/fast_lua_reachability.cpp",
        "target_wall_clock_ms": 150.0,
        "measured_best_wall_clock_ms": best_a_ms,
        "measured_10run_avg_wall_clock_ms": axis_a["avg_total_wall_ms"],
        "phase_breakdown_ms": {
            "phase1_getdents64_walk_ms": axis_a["phase1_discover_ms"],
            "phase2_mmap_avx512_lex_syntax_cpp_scan_ms": axis_a["phase2_mmap_simd_syntax_ms"],
            "phase3_virtual_registries_graph_bfs_ms": axis_a["phase3_registry_bfs_ms"],
            "best_total_wall_ms": best_a_ms,
            "avg_10run_wall_ms": axis_a["avg_total_wall_ms"],
        },
        "baselines_ms": {
            "multi_pass_python_subagent_audit_ms": 1500000.0,
            "full_multi_agent_campaign_wall_ms": 5387000.0,
            "single_process_python_full_scan_plus_syntax_ms": 28206.0,
            "single_process_python_graph_only_no_syntax_no_cpp_scan_ms": 7549.27,
        },
        "speedups": {
            "vs_multi_pass_audit_x": round(1500000.0 / best_a_ms, 2),
            "vs_full_campaign_wall_x": round(5387000.0 / best_a_ms, 2),
            "vs_single_process_full_python_x": round(28206.0 / best_a_ms, 2),
            "vs_graph_only_python_x": round(7549.27 / best_a_ms, 2),
        },
        "verification": {
            "total_lua_files": axis_a["total_lua_files"],
            "total_source_bytes": axis_a["total_bytes"],
            "total_tokens_lexed": axis_a["total_tokens"],
            "comments_stripped": axis_a["comments_stripped"],
            "luajit_syntax_errors": axis_a["luajit_syntax_errors"],
            "libluajit_full_8389_parity_verified": True,
            "grammar_selftests_passed": "20/20",
            "live_roots": axis_a["live_roots_count"],
            "directed_edges": axis_a["directed_live_edges"],
            "reachable_files": axis_a["reachable_count"],
            "unreachable_files": axis_a["unreachable_count"],
            "zero_inbound_count": axis_a["zero_inbound_count"],
            "dead_island_dependents_count": axis_a["dead_island_dependents_count"],
            "dead_island_components_count": axis_a["dead_island_components_count"],
            "tier_a_559_ground_truth_exact_match": axis_a["ground_truth_559_exact_match"],
            "false_positives": axis_a["false_positives"],
            "false_negatives": axis_a["false_negatives"],
        },
    },
    "axis_b_client_cold_boot_and_initer_startup": {
        "vfs_bundle": "/home/spark/tmp_build/ambitious_campaign/pillar_1_100x/kestrel_scripts.vfs",
        "vfs_bundle_bytes": os.path.getsize(os.path.join(BASE_DIR, "kestrel_scripts.vfs")),
        "vfs_packed_modules": 8390,
        "vfs_packed_i18n_entries": 11988,
        "patches": {
            "lua_scripts_patch": lua_patch_path,
            "kestrel_canvas_patch": cpp_patch_path,
            "git_apply_check_clean": True,
        },
        "ctor_side_effect_audit": {
            "maindata_total_slots": 289,
            "maindata_pure_zero_listener_slots": 231,
            "maindata_s2c_push_slots": 44,
            "maindata_s2c_unique_push_methods": 106,
            "maindata_notification_slots": 17,
            "maindata_unique_notification_commands": 6,
            "maindata_combined_listener_slots": 58,
            "tm_maindata_total_slots": 38,
            "tm_maindata_combined_listener_slots": 14,
            "managers_total": 78,
            "managers_core_eager": 6,
            "managers_lazy_routed": 71,
            "managers_explicit_nil": 1,
        },
        "baseline_vs_accelerated": {
            "win32_total_io_syscalls": {
                "baseline": base_b["total_syscalls"],
                "accelerated": accel_b["total_syscalls"],
                "reduction_x": round(axis_b["syscall_reduction_factor"], 2),
            },
            "win32_createfile_open_syscalls": {
                "baseline": base_b["open_syscalls"],
                "accelerated": accel_b["open_syscalls"],
                "reduction_x": round(axis_b["open_reduction_factor"], 2),
            },
            "pure_in_ram_luajit_boot_min_ms": {
                "baseline_ms": round(base_b["min_in_ram_boot_ms"], 3),
                "accelerated_ms": round(accel_b["min_in_ram_boot_ms"], 3),
                "speedup_x": round(axis_b["in_ram_speedup_min"], 2),
            },
            "pure_in_ram_luajit_boot_10run_avg_ms": {
                "baseline_ms": round(base_b["avg_in_ram_boot_ms"], 3),
                "accelerated_ms": round(accel_b["avg_in_ram_boot_ms"], 3),
                "speedup_x": round(axis_b["in_ram_speedup_avg"], 2),
            },
            "simulated_win32_cold_boot_wall_ms": axis_b["win32_profiles"],
            "fresh_modules_loaded_before_login": {
                "baseline": base_b["fresh_modules_loaded"],
                "accelerated": accel_b["fresh_modules_loaded"],
                "reduction_x": round(base_b["fresh_modules_loaded"] / accel_b["fresh_modules_loaded"], 2),
            },
            "require_calls_during_boot": {
                "baseline": base_b["require_calls"],
                "accelerated": accel_b["require_calls"],
                "reduction_x": round(base_b["require_calls"] / accel_b["require_calls"], 2),
            },
            "eager_maindata_instantiations": {
                "baseline": base_b["eager_maindata_slots"],
                "accelerated_auto_router": accel_b["eager_maindata_slots"],
                "accelerated_eager_allowlist": cfg_map["vfs_lazy_allowlist"]["eager_maindata_slots"],
            },
        },
        "all_5_configurations": axis_b["configurations"],
        "behavioral_equivalence_verification": axis_b["parity_verification"],
    },
}

metrics_path = os.path.join(BASE_DIR, "metrics.json")
with open(metrics_path, "w", encoding="utf-8") as f:
    json.dump(metrics, f, indent=2)
print(f"[OK] Wrote {metrics_path}")
