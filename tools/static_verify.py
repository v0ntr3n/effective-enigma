import argparse
import json
import re
import shutil
import subprocess
import sys
import zlib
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


_FORMAT_SPEC_RE = re.compile(r"%(?:%|[-+#0 ]*(?:\d+|\*)?(?:\.(?:\d+|\*))?[a-zA-Z])")
_GATE9_DECORATIVE_GLYPHS = ("꧁", "꧂", "༒", "亗", "✨", "•")
_GATE9_EMAIL_RE = re.compile(r"[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}")
_GATE9_TM_PUSH_ALLOWLIST = {
    "tmActivity9Years.updateTask",
    "tmActivitySecretEdict.updateTask",
    "tmDailytask.updateTask",
}
_GATE9_INLINE_RPC_ALLOWLIST_EXACT = {
    "arena.quickChallengeByAssistant",
    "battle.testGetTokenBattle",
    "chess.formGame",
    "console.execute",
    "discover.sweepEliteNPC",
    "lordwar.getPromotionHistory",
    "unify.getFormationInfo",
    "unify.userAttack",
    "user.forwardPurchaseByTimeMachineVoucherCoin",
    "user.goldBagByTimeMachineVoucherCoin",
    "user.rechargeByTimeMachineVoucherCoin",
}
_GATE9_INLINE_RPC_ALLOWLIST_PREFIXES = (
    "activity",
    "festivalActivity_",
    "colorGold.",
    "darkGold.",
    "gildGold.",
    "ironGold.",
    "nirvanaGold.",
    "purpleGold.",
    "dressBrightBook.",
    "furnacesTreasures.",
    "jointSkill.",
    "joss.",
)
_GATE9_REQUIRED_RUST_DISPATCH_RPCS = (
    "user.login",
    "tmUser.enter",
    "mine.getPageInfo",
    "mine.capture",
    "arena.getArenaInfo",
    "worldarena.getWorldArenaInfo",
    "worldperson.getInfo",
    "contest.getPageInfo",
    "crossGuild.getInfo",
    "tmPloy.getInfo",
)
_GATE9_REQUIRED_LUA_PUSHES = (
    "tmUser.updateUser",
    "re.mine.refreshMine",
    "re.TMPloyGift.pushNormalPay",
    "dailytask.updateTask",
    "re.arena.dataRefresh",
    "re.chat.getMsg",
    "re.tmChat.getMsg",
    "re.mail.newMail",
    "re.reward.new",
    "re.tmReward.new",
    "re.hero.new",
    "re.tmHero.new",
    "re.dress.addDress",
    "re.tmDress.addDress",
    "re.worldMine.refreshMine",
    "re.worldTrinity.refreshTeam",
    "push.worldteam.doneBattle",
    "push.worldteam.startMatch",
)


def _norm_tm_method(method: str) -> str:
    if len(method) > 2 and (method.startswith("tm") or method.startswith("TM")) and method[2].isupper():
        return method[2].lower() + method[3:]
    return method


def gate_cross_layer_contracts(
    repo: Path,
    parsed_cache: Dict[str, Tuple[List[lat.Token], lat.Node]],
    errors: List[str],
) -> Dict[str, int]:
    """Gate 9: Cross-layer Lua <-> Rust <-> .db contract verification (CI-safe, no local .db required)."""
    lua_root = repo / "lua_scripts"
    cobalt_crates = repo / "cobalt-relay" / "crates"
    bounds_path = repo / "tools" / "static_manifests" / "db_id_bounds.json"

    # 9.1 Lua format safety: ban string.format with %d/%i on any .pid argument across all Lua files
    format_calls_checked = 0
    for rel, (toks, ast) in parsed_cache.items():
        for node in lat.walk_nodes(ast):
            if node.kind != "Call":
                continue
            args = node.data.get("args") or []
            if len(args) < 2:
                continue
            fn_s = lat.emit_tokens_span(toks, node.data["func"].t_start, node.data["func"].t_end)
            if fn_s != "string.format":
                continue
            a0 = args[0]
            if a0.kind != "String":
                continue
            fmt_str = lat.unquote_lua_string(a0.data["value"]) or ""
            specs = [m.group(0) for m in _FORMAT_SPEC_RE.finditer(fmt_str) if m.group(0) != "%%"]
            if not specs:
                continue
            format_calls_checked += 1
            for idx, spec in enumerate(specs):
                if spec[-1] not in ("d", "i"):
                    continue
                if idx + 1 >= len(args):
                    continue
                arg_node = args[idx + 1]
                arg_src = lat.emit_tokens_span(toks, arg_node.t_start, arg_node.t_end)
                if re.search(r"\.pid\b", arg_src):
                    line = toks[node.t_start].line if node.t_start < len(toks) else 0
                    errors.append(
                        f"[gate9_lua_format_pid] {rel}:{line} passes {arg_src!r} to integer format {spec!r} (use %s for hex pid)"
                    )

    # 9.2 S2C push listener parity + pack_consts_02.lua SC_USER_UPDATEUSER regression guard
    pack_consts_02 = lua_root / "packs" / "pack_consts_02.lua"
    if not pack_consts_02.is_file():
        errors.append("[gate9_s2c_push_parity] Missing lua_scripts/packs/pack_consts_02.lua")
    else:
        pc02_txt = pack_consts_02.read_text(encoding="utf-8", errors="replace")
        if not re.search(r'SC_USER_UPDATEUSER\s*=\s*"tmUser\.updateUser"', pc02_txt):
            errors.append(
                '[gate9_s2c_push_parity] pack_consts_02.lua must keep SC_USER_UPDATEUSER="tmUser.updateUser"'
            )

    lua_all_string_lits: Set[str] = set()
    lua_cs_def: Dict[str, str] = {}
    lua_cs_refs: Set[str] = set()
    lua_inline_rpcs: Dict[str, Set[str]] = {}
    cs_def_re = re.compile(r'\b(CS_[A-Z0-9_]+)\s*=\s*"([A-Za-z0-9_]+\.[A-Za-z0-9_.]+)"')
    cs_ref_re = re.compile(r"\b(CS_[A-Z0-9_]+)\b")
    send_re = re.compile(r'(?:sendMsg|sendRequest|requestMsg|callRpc)\s*\(\s*"([A-Za-z0-9_]+\.[A-Za-z0-9_.]+)"')
    push_lit_re = re.compile(
        r'"((?:re|push)\.[A-Za-z0-9_]+(?:\.[A-Za-z0-9_]+)*|tmUser\.updateUser|[A-Za-z0-9_]+\.updateTask)"'
    )

    lua_files = sorted(lua_root.rglob("*.lua"))
    lua_texts: Dict[str, str] = {}
    for lf in lua_files:
        rel = str(lf.relative_to(lua_root)).replace("\\", "/")
        txt = lf.read_text(encoding="utf-8", errors="replace")
        lua_texts[rel] = txt
        for m in push_lit_re.finditer(txt):
            lua_all_string_lits.add(m.group(1))
        for m in cs_def_re.finditer(txt):
            lua_cs_def[m.group(1)] = m.group(2)
        for m in send_re.finditer(txt):
            lua_inline_rpcs.setdefault(m.group(1), set()).add(rel)

    for rel, txt in lua_texts.items():
        if rel in ("packs/pack_consts_01.lua", "packs/pack_consts_02.lua"):
            continue
        for m in cs_ref_re.finditer(txt):
            cname = m.group(1)
            if cname in lua_cs_def:
                lua_cs_refs.add(lua_cs_def[cname])

    for req_push in _GATE9_REQUIRED_LUA_PUSHES:
        if req_push not in lua_all_string_lits:
            errors.append(f"[gate9_s2c_push_parity] Required S2C push listener missing in Lua: {req_push!r}")

    rust_pushes: Set[str] = set()
    rust_exact_rpcs: Set[str] = set()
    rust_prefix_rpcs: Set[str] = set()
    rust_lit_re = re.compile(r'"([A-Za-z0-9_]+\.[A-Za-z0-9_.]+)"')
    rust_pref_re = re.compile(r'(?:starts_with|strip_prefix)\s*\(\s*"([A-Za-z0-9_]+(?:\.[A-Za-z0-9_]*)?)"')

    for rs in sorted(cobalt_crates.rglob("*.rs")):
        rel_parts = rs.relative_to(cobalt_crates).parts
        if (
            "tests" in rel_parts
            or rs.name.startswith("tests_")
            or rs.name.endswith("_test.rs")
            or rs.name == "tests.rs"
            or "gserver-qa-harness" in rel_parts
        ):
            continue
        rtxt = rs.read_text(encoding="utf-8", errors="replace")
        for m in push_lit_re.finditer(rtxt):
            rust_pushes.add(m.group(1))
        for m in rust_lit_re.finditer(rtxt):
            rust_exact_rpcs.add(m.group(1))
        for m in rust_pref_re.finditer(rtxt):
            rust_prefix_rpcs.add(m.group(1))

    for rp in sorted(rust_pushes):
        if rp in _GATE9_TM_PUSH_ALLOWLIST:
            continue
        if rp not in lua_all_string_lits:
            errors.append(f"[gate9_s2c_push_parity] Rust emits S2C push {rp!r} with no Lua NetConst/listener")

    # 9.3 Snapshot & table .db referential integrity using committed db_id_bounds.json
    snapshot_dress_checked = 0
    snapshot_bingshu_checked = 0
    shop_lifetime_checked = 0
    if not bounds_path.is_file():
        errors.append("[gate9_snapshot_db_integrity] Missing tools/static_manifests/db_id_bounds.json")
    else:
        bounds = json.loads(bounds_path.read_text(encoding="utf-8"))
        fashion_min = int(bounds["fashion"]["min"])
        fashion_max = int(bounds["fashion"]["max"])
        dress_hero_min = int(bounds["dress_hero"]["min"])
        dress_hero_max = int(bounds["dress_hero"]["max"])
        bingshu_min = int(bounds["bingshu"]["min"])
        bingshu_max = int(bounds["bingshu"]["max"])

        snap_path = cobalt_crates / "gserver-data" / "src" / "data" / "official_tivo_world.json.zlib"
        if not snap_path.is_file():
            errors.append(f"[gate9_snapshot_db_integrity] Missing snapshot: {snap_path.relative_to(repo)}")
        else:
            raw_snap = zlib.decompress(snap_path.read_bytes()).decode("utf-8")
            for pii_tok in ("Kaiaoaoa", "61.28.240.52"):
                if pii_tok in raw_snap:
                    errors.append(f"[gate9_snapshot_db_integrity] Prohibited PII/host token {pii_tok!r} in snapshot")
            if _GATE9_EMAIL_RE.search(raw_snap):
                errors.append("[gate9_snapshot_db_integrity] Email PII pattern detected in official_tivo_world.json.zlib")
            for glyph in _GATE9_DECORATIVE_GLYPHS:
                if glyph in raw_snap:
                    errors.append(f"[gate9_snapshot_db_integrity] Non-UTM decorative glyph {glyph!r} in snapshot")

            snap_obj = json.loads(raw_snap)

            def _walk_snapshot(obj: Any, path: str = "") -> None:
                nonlocal snapshot_dress_checked, snapshot_bingshu_checked
                if isinstance(obj, dict):
                    for k, v in obj.items():
                        cur = f"{path}.{k}"
                        if k == "dress_id" and isinstance(v, (int, float, str)):
                            try:
                                iv = int(v)
                            except ValueError:
                                continue
                            snapshot_dress_checked += 1
                            if ".allHeros." in cur:
                                if iv != 0 and not (dress_hero_min <= iv <= dress_hero_max):
                                    errors.append(
                                        f"[gate9_snapshot_db_integrity] {cur}={iv} outside dress_hero.db {dress_hero_min}..{dress_hero_max}"
                                    )
                            else:
                                if not (fashion_min <= iv <= fashion_max):
                                    errors.append(
                                        f"[gate9_snapshot_db_integrity] {cur}={iv} outside fashion.db {fashion_min}..{fashion_max}"
                                    )
                        elif k == "bingshu" and isinstance(v, dict):
                            for bkey, bval in v.items():
                                if isinstance(bval, dict) and "tid" in bval:
                                    try:
                                        btid = int(bval["tid"])
                                    except (ValueError, TypeError):
                                        continue
                                    snapshot_bingshu_checked += 1
                                    if not (bingshu_min <= btid <= bingshu_max):
                                        errors.append(
                                            f"[gate9_snapshot_db_integrity] {cur}.{bkey}.tid={btid} outside bingshu.db {bingshu_min}..{bingshu_max}"
                                        )
                        elif k == "godanimal" and isinstance(v, dict):
                            for gkey, gval in v.items():
                                vt = gval.get("va_item_text") if isinstance(gval, dict) else None
                                if isinstance(vt, dict):
                                    for bad_k in (
                                        "color_gold_route",
                                        "nirvana_gold_route",
                                        "color_gold_rank",
                                        "nirvana_gold_rank",
                                    ):
                                        if bad_k in vt:
                                            errors.append(
                                                f"[gate9_snapshot_db_integrity] {cur}.{gkey}.va_item_text contains disallowed key {bad_k!r}"
                                            )
                        else:
                            _walk_snapshot(v, cur)
                elif isinstance(obj, list):
                    for i, item in enumerate(obj):
                        _walk_snapshot(item, f"{path}[{i}]")

            _walk_snapshot(snap_obj)

        shop_tsv_path = cobalt_crates / "gserver-gameplay" / "src" / "data" / "shop_wares.tsv.zlib"
        if not shop_tsv_path.is_file():
            errors.append(f"[gate9_snapshot_db_integrity] Missing shop table: {shop_tsv_path.relative_to(repo)}")
        else:
            tsv_raw = zlib.decompress(shop_tsv_path.read_bytes()).decode("utf-8")
            wares_part = tsv_raw.split("\n---CATALOG---\n")[0]
            tsv_lifetime: Dict[str, List[int]] = {}
            for line in wares_part.splitlines():
                if not line.strip():
                    continue
                parts = line.split("\t")
                if len(parts) < 10:
                    continue
                st, tm, wid, is_lt = int(parts[0]), int(parts[1]), int(parts[2]), int(parts[9])
                if is_lt == 1:
                    tsv_lifetime.setdefault(f"{tm}:{st}", []).append(wid)
            tsv_lifetime = {k: sorted(v) for k, v in sorted(tsv_lifetime.items())}
            expected_lt = {
                k: sorted(int(x) for x in v["ware_ids"])
                for k, v in sorted((bounds.get("shop_lifetime_wares") or {}).items())
            }
            shop_lifetime_checked = sum(len(v) for v in tsv_lifetime.values())
            if tsv_lifetime != expected_lt:
                errors.append(
                    f"[gate9_snapshot_db_integrity] shop_wares.tsv.zlib lifetime ware IDs differ from db_id_bounds.json: "
                    f"tsv_keys={sorted(tsv_lifetime.keys())} vs expected_keys={sorted(expected_lt.keys())}"
                )

    # 9.4 Lua <-> Rust RPC route sanity
    catalog_rpcs: Set[str] = set()
    cat_data_dir = cobalt_crates / "gserver-rpc-catalog" / "src" / "data"
    for fn in ("net_consts.tsv.zlib", "net_consts_tm.tsv.zlib"):
        fp = cat_data_dir / fn
        if fp.is_file():
            ctxt = zlib.decompress(fp.read_bytes()).decode("utf-8", errors="replace")
            for line in ctxt.splitlines():
                parts = line.split("\t")
                if len(parts) >= 2 and "." in parts[1]:
                    catalog_rpcs.add(parts[1].strip())

    def _in_pool(method: str, pool: Set[str]) -> bool:
        for cand in (method, _norm_tm_method(method)):
            if cand in pool or any(cand.startswith(p) for p in rust_prefix_rpcs):
                return True
        return False

    for m in sorted(lua_cs_refs):
        if not _in_pool(m, rust_exact_rpcs | catalog_rpcs):
            errors.append(f"[gate9_rpc_route_parity] Active Lua CS_* RPC {m!r} missing from Rust dispatch & catalog")

    for m in sorted(lua_inline_rpcs):
        if m in _GATE9_INLINE_RPC_ALLOWLIST_EXACT or m.endswith("ByAssistant"):
            continue
        if any(m.startswith(pref) for pref in _GATE9_INLINE_RPC_ALLOWLIST_PREFIXES):
            continue
        if not _in_pool(m, rust_exact_rpcs):
            sample_f = sorted(lua_inline_rpcs[m])[0]
            errors.append(
                f"[gate9_rpc_route_parity] Inline Lua RPC {m!r} (in {sample_f}) has no matching Rust handler"
            )

    for core_rpc in _GATE9_REQUIRED_RUST_DISPATCH_RPCS:
        if not _in_pool(core_rpc, rust_exact_rpcs):
            errors.append(f"[gate9_rpc_route_parity] Core RPC {core_rpc!r} missing from production Rust dispatch")

    return {
        "gate9_format_calls_checked": format_calls_checked,
        "gate9_rust_pushes_verified": len(rust_pushes),
        "gate9_snapshot_dress_checked": snapshot_dress_checked,
        "gate9_snapshot_bingshu_checked": snapshot_bingshu_checked,
        "gate9_shop_lifetime_wares_verified": shop_lifetime_checked,
        "gate9_lua_cs_rpcs_verified": len(lua_cs_refs),
        "gate9_lua_inline_rpcs_verified": len(lua_inline_rpcs),
    }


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
    cross_layer = gate_cross_layer_contracts(repo, parsed_cache, errors)

    summary = {
        "lua_files_verified": lua_count,
        "unguarded_widget_calls_verified": widgets_checked,
        **lua_arch,
        **rust_arch,
        **cpp_arch,
        **cross_layer,
        "total_errors": len(errors),
    }
    print(json.dumps(summary, indent=2))
    if errors:
        for e in errors[:50]:
            print(f"ERROR: {e}", file=sys.stderr)
        return 1
    print("ALL 9 STATIC ANALYSIS GATES PASSED WITH ZERO VIOLATIONS!")
    return 0


if __name__ == "__main__":
    sys.exit(main())
