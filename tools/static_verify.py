import argparse
import json
import re
import shutil
import subprocess
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional, Set, Tuple

sys.path.insert(0, str(Path(__file__).resolve().parent))
import lua_ast_toolkit as lat


def gate_lua_hygiene_and_ast(
    lua_root: Path,
    oracle_bin: Optional[Path],
    errors: List[str],
) -> Tuple[int, Dict[str, Tuple[List[lat.Token], lat.Node]]]:
    files = sorted(lua_root.rglob("*.lua"))
    parsed_cache: Dict[str, Tuple[List[lat.Token], lat.Node]] = {}
    comment_violations = 0
    patch_violations = 0

    for f in files:
        rel = str(f.relative_to(lua_root)).replace("\\", "/")
        src = f.read_text(encoding="utf-8", errors="surrogateescape")
        try:
            toks_c = lat.tokenize_lua(src, keep_comments=True)
        except Exception as exc:
            errors.append(f"[lua_ast] Lexer error in {rel}: {exc}")
            continue
        for t in toks_c:
            if t.kind == "COMMENT":
                comment_violations += 1
                if comment_violations <= 10:
                    errors.append(f"[lua_hygiene] Prohibited comment in {rel}:{t.line}")
            elif "_patched" in t.value:
                patch_violations += 1
                if patch_violations <= 10:
                    errors.append(f"[lua_hygiene] Prohibited monkey-patch symbol {t.value!r} in {rel}:{t.line}")
        toks = [t for t in toks_c if t.kind != "COMMENT"]
        try:
            ast = lat.LuaParser(toks, rel).parse_chunk()
            parsed_cache[rel] = (toks, ast)
        except Exception as exc:
            errors.append(f"[lua_ast] Syntax error in {rel}: {exc}")

    luajit_cmd: Optional[str] = None
    if oracle_bin and oracle_bin.exists():
        luajit_cmd = str(oracle_bin)
    else:
        lj = shutil.which("luajit")
        if lj:
            luajit_cmd = lj

    if luajit_cmd:
        str_files = [str(f) for f in files]
        if luajit_cmd.endswith("luajit_bc_oracle"):
            for start in range(0, len(str_files), 100):
                rc = subprocess.run(
                    [luajit_cmd] + str_files[start:start + 100],
                    stdout=subprocess.DEVNULL,
                    stderr=subprocess.PIPE,
                    text=True,
                )
                if rc.returncode != 0:
                    errors.append(f"[lua_bytecode] luajit_bc_oracle failed: {rc.stderr.strip()}")
                    break
        else:
            for sf in str_files:
                rc = subprocess.run(
                    [luajit_cmd, "-bl", sf],
                    stdout=subprocess.DEVNULL,
                    stderr=subprocess.PIPE,
                    text=True,
                )
                if rc.returncode != 0:
                    errors.append(f"[lua_bytecode] luajit -bl failed on {sf}: {rc.stderr.strip()}")
                    break

    return len(files), parsed_cache


def gate_pak_gui_widgets(
    manifest_path: Path,
    parsed_cache: Dict[str, Tuple[List[lat.Token], lat.Node]],
    errors: List[str],
) -> int:
    if not manifest_path.exists():
        errors.append(f"[pak_widgets] Missing manifest: {manifest_path}")
        return 0
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    layouts: Dict[str, Set[str]] = {k: set(v) for k, v in manifest.get("layouts", {}).items()}
    checked = 0

    def verify_module(mod_block: lat.Node, toks: List[lat.Token], label: str) -> None:
        nonlocal checked
        var_to_layouts: Dict[str, Set[str]] = {}
        all_layouts: Set[str] = set()
        for node in lat.walk_nodes(mod_block):
            if node.kind in ("Assign", "LocalAssign"):
                vals = node.data["values"]
                for idx, v in enumerate(vals):
                    if v.kind == "String":
                        s = lat.unquote_lua_string(v.data["value"])
                        if s and s in layouts:
                            all_layouts.add(s)
                    if v.kind == "MethodCall" and v.data["method"] == "new" and v.data["args"]:
                        base_s = lat.emit_tokens_span(toks, v.data["base"].t_start, v.data["base"].t_end)
                        if "baseJsonUI" in base_s and v.data["args"][0].kind == "String":
                            lname = lat.unquote_lua_string(v.data["args"][0].data["value"])
                            if lname and lname in layouts:
                                all_layouts.add(lname)
                                if node.kind == "LocalAssign" and idx < len(node.data["names"]):
                                    tgt_s = node.data["names"][idx]
                                elif node.kind == "Assign" and idx < len(node.data["targets"]):
                                    tgt_s = lat.emit_tokens_span(
                                        toks,
                                        node.data["targets"][idx].t_start,
                                        node.data["targets"][idx].t_end,
                                    )
                                else:
                                    continue
                                var_to_layouts.setdefault(tgt_s, set()).add(lname)
        if len(all_layouts) != 1:
            return
        only_layout = next(iter(all_layouts))
        valid_widgets = layouts[only_layout]
        for node in lat.walk_nodes(mod_block):
            if node.kind == "MethodCall":
                inner = node.data["base"]
                if inner.kind == "MethodCall" and inner.data["method"] == "getUIByName" and len(inner.data["args"]) == 1:
                    recv_s = lat.emit_tokens_span(toks, inner.data["base"].t_start, inner.data["base"].t_end)
                    if recv_s in var_to_layouts and inner.data["args"][0].kind == "String":
                        wname = lat.unquote_lua_string(inner.data["args"][0].data["value"])
                        if wname:
                            checked += 1
                            if wname not in valid_widgets:
                                errors.append(
                                    f"[pak_widgets] {label}: unguarded {recv_s}:getUIByName({wname!r}):{node.data['method']}() not in {only_layout}"
                                )

    for rel, (toks, ast) in parsed_cache.items():
        if rel.startswith("packs/") and rel != "packs/init.lua":
            for st in ast.data["stmts"]:
                if st.kind == "CallStmt" and st.data["call"].kind == "Call":
                    c = st.data["call"]
                    args = c.data["args"]
                    if c.data["func"].kind == "Name" and c.data["func"].data["name"] == "_R" and len(args) >= 2 and args[1].kind == "FuncExpr":
                        mname = lat.unquote_lua_string(args[0].data["value"]) or rel
                        fb = args[1].data["body"]
                        if len(args) >= 3 and len(fb.data["stmts"]) == 1 and fb.data["stmts"][0].kind == "Return":
                            fb = fb.data["stmts"][0].data["exprs"][0].data["body"]
                        verify_module(fb, toks, f"{rel}::{mname}")
        else:
            verify_module(ast, toks, rel)

    return checked


def gate_panels_imports_and_dead_lua(
    manifest_path: Path,
    parsed_cache: Dict[str, Tuple[List[lat.Token], lat.Node]],
    rpc_catalog_rs: Path,
    errors: List[str],
) -> Dict[str, int]:
    defined_s: Set[int] = set()
    referenced_s: Set[int] = set()
    registered_mods: Dict[str, Tuple[str, lat.Node, List[lat.Token]]] = {}
    ci_mod_names: Set[str] = set()

    if manifest_path.exists():
        mdata = json.loads(manifest_path.read_text(encoding="utf-8"))
        ci_mod_names.update(mdata.get("pak_lua_modules", []))

    for rel, (toks, ast) in parsed_cache.items():
        is_shard = Path(rel).name.startswith("shared_methods_")
        if not rel.startswith("packs/"):
            mod_slash = rel[:-4]
            ci_mod_names.add(mod_slash.lower())
            registered_mods[mod_slash.lower()] = (rel, ast, toks)
        if rel == "packs/init.lua":
            for t in toks:
                if t.kind == "NUMBER" and t.value.isdigit():
                    referenced_s.add(int(t.value))

        for node in lat.walk_nodes(ast):
            if is_shard and node.kind == "Assign":
                for tgt in node.data["targets"]:
                    if tgt.kind == "Index" and tgt.data["base"].kind == "Name" and tgt.data["base"].data["name"] == "S":
                        k = tgt.data["key"]
                        if k.kind == "Number" and k.data["value"].isdigit():
                            defined_s.add(int(k.data["value"]))
            if node.kind == "Call":
                fn = node.data["func"]
                args = node.data["args"]
                fn_s = lat.emit_tokens_span(toks, fn.t_start, fn.t_end)
                if fn_s in ("_B", "_BT", "P.b", "P.bt"):
                    for a in args[1:]:
                        if a.kind == "Number" and a.data["value"].isdigit():
                            referenced_s.add(int(a.data["value"]))
                if fn.kind == "Name" and fn.data["name"] in ("_R", "_A") and len(args) >= 2 and args[0].kind == "String":
                    mname = lat.unquote_lua_string(args[0].data["value"])
                    if mname:
                        clean = mname.replace(".", "/")
                        ci_mod_names.add(clean.lower())
                        if args[1].kind == "FuncExpr":
                            fb = args[1].data["body"]
                            if len(args) >= 3 and len(fb.data["stmts"]) == 1 and fb.data["stmts"][0].kind == "Return":
                                fb = fb.data["stmts"][0].data["exprs"][0].data["body"]
                            registered_mods[clean.lower()] = (rel, fb, toks)

    dead_s = sorted(defined_s - referenced_s)
    if dead_s:
        errors.append(f"[dead_lua] Found {len(dead_s)} unreferenced S[id] shared methods: {dead_s[:15]}")

    panel_entries: Dict[str, str] = {}
    net_consts_lua: Set[str] = set()
    if "packs/pack_consts_01.lua" in parsed_cache:
        c_toks, c_ast = parsed_cache["packs/pack_consts_01.lua"]
        for node in lat.walk_nodes(c_ast):
            if node.kind == "Call" and node.data["func"].kind == "Name" and node.data["func"].data["name"] == "_R":
                args = node.data["args"]
                if args and args[0].kind == "String":
                    mname = lat.unquote_lua_string(args[0].data["value"])
                    if mname == "game/consts/PanelNameConst":
                        for st in args[1].data["body"].data["stmts"]:
                            if st.kind == "Assign":
                                for tgt, val in zip(st.data["targets"], st.data["values"]):
                                    if tgt.kind == "Name" and val.kind == "String":
                                        panel_entries[tgt.data["name"]] = lat.unquote_lua_string(val.data["value"]) or ""
                    elif mname == "game/consts/NetConst":
                        for st in args[1].data["body"].data["stmts"]:
                            if st.kind == "Assign":
                                for tgt, val in zip(st.data["targets"], st.data["values"]):
                                    if tgt.kind == "Name" and val.kind == "String":
                                        v = lat.unquote_lua_string(val.data["value"])
                                        if v:
                                            net_consts_lua.add(v)

    for pkey, mod_dot in panel_entries.items():
        lc = mod_dot.replace(".", "/").lower()
        if lc in registered_mods:
            rel_f, mblock, mtoks = registered_mods[lc]
            if mblock.data["stmts"]:
                first_st = mblock.data["stmts"][0]
                head = lat.emit_tokens_span(mtoks, first_st.t_start, first_st.t_end)
                if ('"BaseUI"' in head or '"ui.BaseUI"' in head) and "BasePanel" not in head:
                    errors.append(f"[panel_hierarchy] PanelNameConst.{pkey} ({mod_dot} in {rel_f}) inherits BaseUI instead of BasePanel")

    for mod_lc, (rel_f, mblock, mtoks) in registered_mods.items():
        is_foundation = mod_lc.startswith("lib/") or mod_lc.startswith("observer/")
        is_tm_battle_bridge = mod_lc.startswith("game/modules/fight/scene/") and "time" in mod_lc
        is_main_mod = mod_lc.startswith("game/modules/") and not is_tm_battle_bridge
        for node in lat.walk_nodes(mblock):
            if node.kind == "Call" and node.data["args"]:
                fn_s = lat.emit_tokens_span(mtoks, node.data["func"].t_start, node.data["func"].t_end)
                a0 = node.data["args"][0]
                if a0.kind == "String":
                    target = (lat.unquote_lua_string(a0.data["value"]) or "").replace(".", "/")
                    if is_foundation and fn_s in ("require", "_RM", "_RT") and (
                        target.startswith("game/modules/") or target.startswith("game/game_TM/") or fn_s in ("_RM", "_RT")
                    ):
                        errors.append(f"[lua_import_dag] Foundation module {mod_lc} illegally imports {fn_s}({target!r})")
                    if is_main_mod and (fn_s == "_RT" or (fn_s == "require" and target.startswith("game/game_TM/modules_TM/"))):
                        errors.append(f"[lua_import_dag] Mainline module {mod_lc} directly imports TM module {target!r}")

    rust_rpcs = 0
    if rpc_catalog_rs.exists():
        rs_txt = rpc_catalog_rs.read_text(encoding="utf-8")
        m_cnt = re.search(r"pub const NET_CONST_COUNT:\s*usize\s*=\s*(\d+)", rs_txt)
        rust_rpcs = int(m_cnt.group(1)) if m_cnt else len(re.findall(r"pub const [A-Z0-9_]+:\s*&str\s*=", rs_txt))
        if rust_rpcs < 2000:
            errors.append(f"[rpc_catalog] Expected >= 2000 NetConst entries in Rust catalog, got {rust_rpcs}")

    return {
        "shared_methods_active": len(defined_s),
        "panel_consts_verified": len(panel_entries),
        "lua_net_consts": len(net_consts_lua),
        "rust_rpc_catalog_consts": rust_rpcs,
    }


def gate_rust_architecture(cobalt_dir: Path, errors: List[str]) -> Dict[str, int]:
    for cfg in ["Cargo.toml", "rustfmt.toml", "clippy.toml", "deny.toml"]:
        if not (cobalt_dir / cfg).exists():
            errors.append(f"[rust_arch] Missing required workspace config: cobalt-relay/{cfg}")

    ws_toml = (cobalt_dir / "Cargo.toml").read_text(encoding="utf-8")
    if "[workspace.lints.rust]" not in ws_toml or 'unsafe_code = "forbid"' not in ws_toml:
        errors.append("[rust_arch] cobalt-relay/Cargo.toml must enforce [workspace.lints.rust] unsafe_code = 'forbid'")

    tier_map = {
        "gserver-protocol": 0,
        "gserver-http": 0,
        "gserver-data": 1,
        "gserver-rpc-catalog": 2,
        "gserver-player": 2,
        "gserver-qa-harness": 2,
        "gserver-gameplay": 3,
        "gserver-events": 4,
        "gserver": 5,
    }

    amf3_files = list((cobalt_dir / "crates").rglob("amf3.rs"))
    if len(amf3_files) != 1:
        errors.append(f"[rust_arch] Expected exactly 1 canonical amf3.rs, found {[str(p) for p in amf3_files]}")

    crate_count = 0
    for ctoml in sorted((cobalt_dir / "crates").glob("*/Cargo.toml")):
        crate_count += 1
        cname = ctoml.parent.name
        ctxt = ctoml.read_text(encoding="utf-8")
        if "workspace = true" not in ctxt:
            errors.append(f"[rust_arch] {cname}/Cargo.toml does not inherit workspace lints")
        src_tier = tier_map.get(cname, 2)
        for m in re.finditer(r'(gserver(?:-[a-z]+)*)\s*=\s*\{\s*path\s*=', ctxt):
            dep_name = m.group(1)
            dep_tier = tier_map.get(dep_name, 0)
            if dep_tier >= src_tier:
                errors.append(f"[rust_dag] Layer violation: {cname} (tier {src_tier}) depends on {dep_name} (tier {dep_tier})")

    for rs in sorted((cobalt_dir / "crates").rglob("*.rs")):
        rel = rs.relative_to(cobalt_dir)
        rtxt = rs.read_text(encoding="utf-8")
        if "src" in rel.parts and ("allow(dead_code)" in rtxt or "allow(unused_imports)" in rtxt):
            errors.append(f"[rust_lints] Prohibited dead_code/unused_imports suppression in {rel}")
        if "player_rpcs" in rel.parts:
            loc = len(rtxt.splitlines())
            if loc > 3500:
                errors.append(f"[rust_deep_modules] {rel} exceeds 3,500 LOC modular threshold ({loc} LOC)")

    return {"rust_crates_verified": crate_count}


def gate_cpp_architecture(kestrel_dir: Path, errors: List[str]) -> Dict[str, int]:
    for cfg in [".clang-format", ".clang-tidy"]:
        if not (kestrel_dir / cfg).exists():
            errors.append(f"[cpp_arch] Missing required config: kestrel-canvas/{cfg}")

    lower_layers = ["assets", "net", "compat", "diagnostics", "update"]
    cpp_files = sorted((kestrel_dir / "src").rglob("*"))
    checked = 0
    for f in cpp_files:
        if f.suffix not in (".h", ".hpp", ".cpp", ".cc"):
            continue
        checked += 1
        rel = f.relative_to(kestrel_dir / "src")
        top_dir = rel.parts[0] if len(rel.parts) > 1 else ""
        txt = f.read_text(encoding="utf-8", errors="replace")
        if top_dir in lower_layers:
            if re.search(r'#\s*include\s*[<"]bindings/', txt):
                errors.append(f"[cpp_include_dag] Lower-layer {rel} illegally includes bindings/* header")
        if top_dir == "bindings" and f.suffix in (".h", ".hpp") and f.name != "LuaBindTemplates.h":
            loc = len(txt.splitlines())
            if loc > 300:
                errors.append(f"[cpp_header_hygiene] Header {rel} exceeds 300 LOC interface threshold ({loc} LOC)")

    return {"cpp_units_verified": checked}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--repo-root", type=Path, required=True)
    ap.add_argument("--luajit-oracle", type=Path, default=None)
    args = ap.parse_args()

    repo = args.repo_root.resolve()
    errors: List[str] = []

    lua_count, parsed_cache = gate_lua_hygiene_and_ast(repo / "lua_scripts", args.luajit_oracle, errors)
    manifest_p = repo / "tools/static_manifests/pak_gui_widgets.json"
    widgets_checked = gate_pak_gui_widgets(manifest_p, parsed_cache, errors)
    lua_arch = gate_panels_imports_and_dead_lua(
        manifest_p,
        parsed_cache,
        repo / "cobalt-relay/crates/gserver-rpc-catalog/src/net_const.rs",
        errors,
    )
    rust_arch = gate_rust_architecture(repo / "cobalt-relay", errors)
    cpp_arch = gate_cpp_architecture(repo / "kestrel-canvas", errors)

    summary = {
        "lua_files_verified": lua_count,
        "unguarded_widget_calls_verified": widgets_checked,
        **lua_arch,
        **rust_arch,
        **cpp_arch,
        "total_errors": len(errors),
    }
    print(json.dumps(summary, indent=2))
    if errors:
        for e in errors[:50]:
            print(f"ERROR: {e}", file=sys.stderr)
        return 1
    print("ALL 8 STATIC ANALYSIS GATES PASSED WITH ZERO VIOLATIONS!")
    return 0


if __name__ == "__main__":
    sys.exit(main())
