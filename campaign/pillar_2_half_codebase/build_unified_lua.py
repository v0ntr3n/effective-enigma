#!/usr/bin/env python3
"""
Pillar 2 — Deterministic Multi-Stage Lua Codebase Reducer (`build_half_codebase.py`)
"Delete half the codebase without breaking anything"

Transforms `/home/spark/tmp_build/repos_work/lua_scripts` (read-only) into
`/home/spark/tmp_build/ambitious_campaign/pillar_2_half_codebase/transformed_lua_scripts`:

  Stage 1: Prune all 830 proven dead files (`tier_a_559.json` + `tier_b_271.json`),
           keeping `run_headless_battle_cli.lua`, and removing 5 dead-target Wave-1
           alias entries whose mainline counterparts are in `tier_b_271`.
  Stage 2: (a) Upgrade `core/TMContext.lua` with zero-upvalue bytecode rebinding
               (`string.dump` + `loadstring` + `setfenv`) so `_NAME` (`"game_TM"`),
               `super`, `_ins`, and `TMContext.gProxy` (`g.<svc>_TM`) are 100% exact,
               and promote all strictly AST-verified `game/game_TM` clones into
               `core/tm_aliases_{modules,struct_data,ui}.lua`.
           (b) Deduplicate all 0-upvalue identical methods across the remaining
               codebase into shared prototype pools (`packs/shared_methods_*.lua`),
               plus alias identical non-TM clone modules via `Packs.a`.
  Stage 3: Consolidate non-protected leaf/feature modules into clean domain-scoped
           `package.preload` bundles (`packs/init.lua`, `packs/pack_*.lua`,
           `packs/mod_*.lua`, `packs/tm_*.lua`), strip comments/blank lines via a
           token-exact Lua 5.1/LuaJIT lexer, compact trivial 1-liner getters/setters,
           factor top-level module/require prefix helpers, and apply `luajit -bl`
           bytecode-verified function-local slot alpha-normalization.
"""

from __future__ import annotations

import json
import multiprocessing as mp
import os
import re
import shutil
import subprocess
import time
from collections import Counter, defaultdict
from pathlib import Path

SRC_ROOT = Path("/working_dir/c_fe4d67d7e2bc1a60/staged_lua_input")
AUDIT_DIR = Path("/home/spark/tmp_build/lua_prune_audit")
OUT_DIR = Path("/working_dir/c_fe4d67d7e2bc1a60")
DST_ROOT = OUT_DIR / "unified_lua_scripts"
LUAJIT_BIN = "/usr/bin/luajit"

LUA_KEYWORDS = {
    "and", "break", "do", "else", "elseif", "end", "false", "for",
    "function", "if", "in", "local", "nil", "not", "or", "repeat",
    "return", "then", "true", "until", "while", "goto",
}
BINOPS = {"+", "-", "*", "/", "%", "^", "..", "==", "~=", "<", "<=", ">", ">=", "and", "or"}
UNOPS = {"-", "not", "#"}

TM_SERVICES = {
    "databaseManager", "mainData", "shopManager", "bagManager", "decomposeManager",
    "rewardManager", "spendManager", "costManager", "floatTipsManager", "fullScreenTipsManager",
    "userHeadManager", "priceIconFactory", "itemFactory", "panelNameConst", "sceneNameConst",
    "noteConst", "netConst", "network", "redPointManager", "heroDressStoryManager",
    "linkTargetManager", "mainRedPointManager", "battleManager", "rewardListInfoManager",
    "fcChangeMotionItem", "openSwitchConst", "linkTargetTypeConst", "menuConst", "shopConst",
    "superMapConst",
}

NO_ALPHA_FILES = {
    "bootstrap/LazyBootAccelerator.lua",
    "game/gamedata/MainData.lua",
    "ui/UILang.lua",
    "config/FunctionConfig.lua",
    "observer/Notifier.lua",
    "game/consts/WorldChampionConst.lua",
    "core/TMContext.lua",
    "bootstrap/Bootstrap.lua",
    "bootstrap/CocosValueTypes.lua",
}

EXPLICIT_PHYSICAL_FILES = {
    "bootstrap/LazyBootAccelerator.lua",
    "game/gamedata/MainData.lua",
    "ui/UILang.lua",
    "game/game_TM/manager_TM/DatabaseManager.lua",
    "main.lua",
    "main_server.lua",
    "compat_axmol_runtime.lua",
    "initer.lua",
    "version.lua",
    "Bootstrap.lua",
    "BootstrapConfig.lua",
    "run_headless_battle_cli.lua",
    "svnversion.lua",
    "bootstrap/Bootstrap.lua",
    "bootstrap/BootstrapConfig.lua",
    "bootstrap/CocosValueTypes.lua",
    "bootstrap/HeadlessStubs.lua",
    "config/Config.lua",
    "config/FunctionConfig.lua",
    "lib/Class.lua",
    "ui/JsonUiCache.lua",
    "system/Network.lua",
    "system/Application.lua",
    "core/BaseProxy.lua",
    "core/BaseProxy_TM.lua",
    "core/BindableData.lua",
    "core/BindableDataChecker.lua",
    "core/TMContext.lua",
    "core/tm_aliases_modules.lua",
    "core/tm_aliases_struct_data.lua",
    "core/tm_aliases_ui.lua",
    "utils/SDKUtil.lua",
    "game/manager/DatabaseManager.lua",
    "game/dbReader/HeroReader.lua",
    "game/dbReader/MainTownSceneReader.lua",
    "game/dbReader/PayReader.lua",
    "game/dbReader/DbSchemaRegistry.lua",
    "game/gamedata/ShopRegistry.lua",
    "game/gamedata/GameDataRegistry.lua",
    "game/modules/hero/HeroUtil.lua",
    "game/gamedata/UserData.lua",
    "game/game_TM/gamedata_TM/UserData.lua",
    "game/game_TM/initer_TM.lua",
    "game/modules/loading/LoadingManager.lua",
    "game/modules/loading/DataLoading.lua",
    "game/modules/loading/ReconnectLoading.lua",
    "game/modules/reconnect/ReconnectProxy.lua",
    "game/modules/safetyRadar/SafetyRadarProxy.lua",
    "game/modules/royalCity/RoyalCityNetwork.lua",
    "game/modules/superMap/SuperMapNetwork.lua",
    "game/modules/firstRide/FirstRideNetwork.lua",
}

STANDALONE_DIRS = (
    "bootstrap/",
    "core/",
    "config/",
    "lib/",
    "system/",
    "observer/",
    "stat/",
    "fixer/",
    "utils/",
    "i18n/",
    "game/csvReader/",
    "game/game_TM/config_TM/",
    "game/game_TM/TM/",
)

CPP_STANDALONE_SEEDS = [
    "lib/Class.lua",
    "ui/JsonUiCache.lua",
    "system/Network.lua",
    "core/BaseProxy.lua",
    "core/BaseProxy_TM.lua",
    "core/BindableData.lua",
    "utils/SDKUtil.lua",
    "game/dbReader/PayReader.lua",
    "game/dbReader/HeroReader.lua",
    "game/dbReader/MainTownSceneReader.lua",
    "game/modules/hero/HeroUtil.lua",
    "game/gamedata/UserData.lua",
    "game/game_TM/gamedata_TM/UserData.lua",
    "game/modules/loading/LoadingManager.lua",
    "game/modules/loading/DataLoading.lua",
    "game/modules/loading/ReconnectLoading.lua",
    "game/modules/reconnect/ReconnectProxy.lua",
    "game/modules/safetyRadar/SafetyRadarProxy.lua",
]

CAND_NAMES: list[str] = []
_letters = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
_alnum = _letters + "_0123456789"
for _c in _letters:
    if _c not in LUA_KEYWORDS:
        CAND_NAMES.append(_c)
for _c1 in _letters:
    for _c2 in _alnum:
        _s = _c1 + _c2
        if _s not in LUA_KEYWORDS:
            CAND_NAMES.append(_s)


def tokenize_lua(src: str) -> list[list]:
    if src.startswith("\ufeff"):
        src = src[1:]
    n, i = len(src), 0
    toks: list[list] = []
    had_nl = False
    if src.startswith("#!"):
        nl = src.find("\n")
        i = n if nl == -1 else nl + 1
    while i < n:
        c = src[i]
        if c in " \t\r\n\f\v":
            if c in "\r\n":
                had_nl = True
            i += 1
            continue
        if c == "-" and i + 1 < n and src[i + 1] == "-":
            k = i + 2
            if k < n and src[k] == "[":
                eq, m = 0, k + 1
                while m < n and src[m] == "=":
                    eq += 1
                    m += 1
                if m < n and src[m] == "[":
                    close_pat = "]" + ("=" * eq) + "]"
                    end_idx = src.find(close_pat, m + 1)
                    if end_idx == -1:
                        had_nl = True
                        i = n
                    else:
                        seg = src[i : end_idx + len(close_pat)]
                        if "\n" in seg or "\r" in seg:
                            had_nl = True
                        i = end_idx + len(close_pat)
                    continue
            nl = src.find("\n", i + 2)
            had_nl = True
            i = n if nl == -1 else nl + 1
            continue
        if c == "[":
            eq, m = 0, i + 1
            while m < n and src[m] == "=":
                eq += 1
                m += 1
            if m < n and src[m] == "[":
                close_pat = "]" + ("=" * eq) + "]"
                end_idx = src.find(close_pat, m + 1)
                lit = src[i:] if end_idx == -1 else src[i : end_idx + len(close_pat)]
                i = n if end_idx == -1 else end_idx + len(close_pat)
                toks.append(["STR", lit, had_nl])
                had_nl = False
                continue
        if c in ('"', "'"):
            q, j = c, i + 1
            while j < n:
                ch = src[j]
                if ch == "\\":
                    j += 2
                    continue
                if ch == q:
                    j += 1
                    break
                j += 1
            toks.append(["STR", src[i:j], had_nl])
            had_nl = False
            i = j
            continue
        if c.isdigit() or (c == "." and i + 1 < n and src[i + 1].isdigit()):
            j = i
            if src[j : j + 2] in ("0x", "0X"):
                j += 2
                while j < n and src[j] in "0123456789abcdefABCDEF._":
                    j += 1
                if j < n and src[j] in "pP":
                    j += 1
                    if j < n and src[j] in "+-":
                        j += 1
                    while j < n and src[j].isdigit():
                        j += 1
            else:
                while j < n and (src[j].isdigit() or src[j] == "."):
                    j += 1
                if j < n and src[j] in "eE":
                    j += 1
                    if j < n and src[j] in "+-":
                        j += 1
                    while j < n and src[j].isdigit():
                        j += 1
            while j < n and src[j] in "uUlLiI":
                j += 1
            toks.append(["NUM", src[i:j], had_nl])
            had_nl = False
            i = j
            continue
        if c.isalpha() or c == "_":
            j = i + 1
            while j < n and (src[j].isalnum() or src[j] == "_"):
                j += 1
            ident = src[i:j]
            kind = "KW" if (ident in LUA_KEYWORDS and ident != "goto") else "ID"
            toks.append([kind, ident, had_nl])
            had_nl = False
            i = j
            continue
        if src[i : i + 3] == "...":
            toks.append(["OP", "...", had_nl])
            had_nl = False
            i += 3
            continue
        if src[i : i + 2] in ("..", "==", "~=", "<=", ">=", "::"):
            toks.append(["OP", src[i : i + 2], had_nl])
            had_nl = False
            i += 2
            continue
        toks.append(["OP", c, had_nl])
        had_nl = False
        i += 1
    return toks


class ScopeAnalyzer:
    def __init__(self, toks: list[list]):
        self.toks = toks
        self.n = len(toks)
        self.pos = 0
        self.scopes: list[dict] = [{}]
        self.func_stack: list[dict] = []
        self.root_func = self._push_func(implicit_self=False, start_tok=0)
        self.top_methods: list[tuple[int, int, int, dict]] = []

    def _push_func(self, implicit_self: bool, start_tok: int) -> dict:
        fn = {
            "depth": len(self.func_stack),
            "parent": self.func_stack[-1] if self.func_stack else None,
            "children": [],
            "bindings": [],
            "free_names": set(),
            "captured_outer": {},
            "start_tok": start_tok,
            "end_tok": None,
            "implicit_self": implicit_self,
        }
        if self.func_stack:
            self.func_stack[-1]["children"].append(fn)
        self.func_stack.append(fn)
        return fn

    def _pop_func(self, end_tok: int) -> dict:
        fn = self.func_stack.pop()
        fn["end_tok"] = end_tok
        if fn["parent"] is not None:
            fn["parent"]["free_names"].update(fn["free_names"])
            for bid, b in fn["captured_outer"].items():
                if b["func_depth"] < fn["parent"]["depth"]:
                    fn["parent"]["captured_outer"][bid] = b
        return fn

    def _push_scope(self) -> None:
        self.scopes.append({})

    def _pop_scope(self) -> None:
        self.scopes.pop()

    def _declare(self, name: str, decl_tok: int | None, implicit: bool = False) -> dict:
        fn = self.func_stack[-1]
        b = {
            "orig": name,
            "new_name": name,
            "func_depth": fn["depth"],
            "decl_tok": decl_tok,
            "refs": [] if decl_tok is None else [decl_tok],
            "implicit": implicit,
        }
        self.scopes[-1][name] = b
        fn["bindings"].append(b)
        return b

    def _resolve(self, name: str, tok_idx: int) -> dict | None:
        cur_fn = self.func_stack[-1]
        for s in reversed(self.scopes):
            if name in s:
                b = s[name]
                b["refs"].append(tok_idx)
                if b["func_depth"] < cur_fn["depth"]:
                    cur_fn["captured_outer"][id(b)] = b
                    if b["func_depth"] == 0 or b["implicit"]:
                        cur_fn["free_names"].add(b["orig"])
                return b
        cur_fn["free_names"].add(name)
        return None

    def peek(self, offset: int = 0):
        idx = self.pos + offset
        return self.toks[idx] if idx < self.n else None

    def match_val(self, val: str) -> bool:
        if self.pos < self.n and self.toks[self.pos][1] == val:
            self.pos += 1
            return True
        return False

    def expect_val(self, val: str) -> None:
        t = self.peek()
        if not t or t[1] != val:
            raise SyntaxError(f"Expected {val!r} at tok {self.pos}, got {t}")
        self.pos += 1

    def parse(self) -> dict:
        self.parse_block(stop_vals=set())
        if self.pos != self.n:
            raise SyntaxError(f"Unexpected token at {self.pos}: {self.peek()}")
        self._pop_func(self.n)
        return self.root_func

    def parse_block(self, stop_vals: set[str]) -> None:
        while self.pos < self.n:
            t = self.toks[self.pos]
            v = t[1]
            if v in stop_vals:
                break
            if v == ";":
                self.pos += 1
                continue
            if v == "::":
                self.pos += 2
                self.expect_val("::")
                continue
            if v == "goto" and self.peek(1) and self.peek(1)[0] == "ID":
                self.pos += 2
                continue
            if v in ("return", "break"):
                self.parse_laststat(stop_vals)
                while self.match_val(";"):
                    pass
                break
            self.parse_stat()

    def parse_laststat(self, stop_vals: set[str]) -> None:
        v = self.toks[self.pos][1]
        self.pos += 1
        if v == "return":
            nxt = self.peek()
            if nxt and nxt[1] != ";" and nxt[1] not in stop_vals:
                self.parse_explist()

    def parse_stat(self) -> None:
        v = self.toks[self.pos][1]
        if v == "do":
            self.pos += 1
            self._push_scope()
            self.parse_block({"end"})
            self._pop_scope()
            self.expect_val("end")
        elif v == "while":
            self.pos += 1
            self.parse_exp()
            self.expect_val("do")
            self._push_scope()
            self.parse_block({"end"})
            self._pop_scope()
            self.expect_val("end")
        elif v == "repeat":
            self.pos += 1
            self._push_scope()
            self.parse_block({"until"})
            self.expect_val("until")
            self.parse_exp()
            self._pop_scope()
        elif v == "if":
            self.pos += 1
            self.parse_exp()
            self.expect_val("then")
            self._push_scope()
            self.parse_block({"elseif", "else", "end"})
            self._pop_scope()
            while self.match_val("elseif"):
                self.parse_exp()
                self.expect_val("then")
                self._push_scope()
                self.parse_block({"elseif", "else", "end"})
                self._pop_scope()
            if self.match_val("else"):
                self._push_scope()
                self.parse_block({"end"})
                self._pop_scope()
            self.expect_val("end")
        elif v == "for":
            self.pos += 1
            first_idx = self.pos
            first_name = self.toks[self.pos][1]
            self.pos += 1
            if self.match_val("="):
                self.parse_exp()
                self.expect_val(",")
                self.parse_exp()
                if self.match_val(","):
                    self.parse_exp()
                self.expect_val("do")
                self._push_scope()
                self._declare(first_name, first_idx)
                self.parse_block({"end"})
                self._pop_scope()
                self.expect_val("end")
            else:
                names = [(first_name, first_idx)]
                while self.match_val(","):
                    names.append((self.toks[self.pos][1], self.pos))
                    self.pos += 1
                self.expect_val("in")
                self.parse_explist()
                self.expect_val("do")
                self._push_scope()
                for nm, idx in names:
                    self._declare(nm, idx)
                self.parse_block({"end"})
                self._pop_scope()
                self.expect_val("end")
        elif v == "function":
            fn_kw_idx = self.pos
            self.pos += 1
            is_top = (len(self.func_stack) == 1 and len(self.scopes) == 1)
            first_idx = self.pos
            first_name = self.toks[self.pos][1]
            resolved_first = self._resolve(first_name, first_idx)
            self.pos += 1
            is_plain_name = True
            while self.match_val("."):
                is_plain_name = False
                self.pos += 1
            has_colon = False
            if self.match_val(":"):
                is_plain_name = False
                has_colon = True
                self.pos += 1
            fn_node = self.parse_funcbody(implicit_self=has_colon, start_tok=fn_kw_idx)
            if is_top and is_plain_name and resolved_first is None:
                self.top_methods.append((first_idx, fn_kw_idx, self.pos, fn_node))
        elif v == "local":
            self.pos += 1
            if self.match_val("function"):
                fn_kw_idx = self.pos - 1
                name_idx = self.pos
                name = self.toks[self.pos][1]
                self.pos += 1
                self._declare(name, name_idx)
                self.parse_funcbody(implicit_self=False, start_tok=fn_kw_idx)
            else:
                names = [(self.toks[self.pos][1], self.pos)]
                self.pos += 1
                while self.match_val(","):
                    names.append((self.toks[self.pos][1], self.pos))
                    self.pos += 1
                if self.match_val("="):
                    self.parse_explist()
                for nm, idx in names:
                    self._declare(nm, idx)
        else:
            self.parse_prefixexp()
            if self.peek() and self.peek()[1] in (",", "="):
                while self.match_val(","):
                    self.parse_prefixexp()
                self.expect_val("=")
                self.parse_explist()

    def parse_funcbody(self, implicit_self: bool, start_tok: int) -> dict:
        fn_node = self._push_func(implicit_self=implicit_self, start_tok=start_tok)
        self._push_scope()
        if implicit_self:
            self._declare("self", None, implicit=True)
        self.expect_val("(")
        if not self.match_val(")"):
            if not self.match_val("..."):
                p_idx = self.pos
                p_name = self.toks[self.pos][1]
                self.pos += 1
                self._declare(p_name, p_idx)
                while self.match_val(","):
                    if self.match_val("..."):
                        break
                    p_idx = self.pos
                    p_name = self.toks[self.pos][1]
                    self.pos += 1
                    self._declare(p_name, p_idx)
            self.expect_val(")")
        self.parse_block({"end"})
        self.expect_val("end")
        self._pop_scope()
        self._pop_func(self.pos)
        return fn_node

    def parse_explist(self) -> None:
        self.parse_exp()
        while self.match_val(","):
            self.parse_exp()

    def parse_exp(self) -> None:
        self.parse_primary_or_unop()
        while self.peek() and self.peek()[1] in BINOPS:
            self.pos += 1
            self.parse_primary_or_unop()

    def parse_primary_or_unop(self) -> None:
        t = self.peek()
        if t and t[1] in UNOPS:
            self.pos += 1
            self.parse_primary_or_unop()
            return
        if t[1] in ("nil", "false", "true", "..."):
            self.pos += 1
        elif t[0] in ("NUM", "STR"):
            self.pos += 1
        elif t[1] == "function":
            fn_kw = self.pos
            self.pos += 1
            self.parse_funcbody(implicit_self=False, start_tok=fn_kw)
        elif t[1] == "{":
            self.parse_tableconstructor()
        else:
            self.parse_prefixexp()

    def parse_prefixexp(self) -> None:
        t = self.peek()
        if self.match_val("("):
            self.parse_exp()
            self.expect_val(")")
        elif t and t[0] == "ID":
            self._resolve(t[1], self.pos)
            self.pos += 1
        else:
            raise SyntaxError(f"Expected prefixexp at {self.pos}, got {t}")
        while self.pos < self.n:
            nxt = self.toks[self.pos]
            v = nxt[1]
            if v == ".":
                self.pos += 2
            elif v == "[":
                self.pos += 1
                self.parse_exp()
                self.expect_val("]")
            elif v == ":":
                self.pos += 2
                self.parse_args()
            elif v in ("(", "{") or nxt[0] == "STR":
                self.parse_args()
            else:
                break

    def parse_args(self) -> None:
        t = self.toks[self.pos]
        if t[1] == "(":
            self.pos += 1
            if not self.match_val(")"):
                self.parse_explist()
                self.expect_val(")")
        elif t[1] == "{":
            self.parse_tableconstructor()
        elif t[0] == "STR":
            self.pos += 1
        else:
            raise SyntaxError(f"Expected args at {self.pos}, got {t}")

    def parse_tableconstructor(self) -> None:
        self.expect_val("{")
        while not self.match_val("}"):
            t = self.peek()
            nxt = self.peek(1)
            if t[1] == "[":
                self.pos += 1
                self.parse_exp()
                self.expect_val("]")
                self.expect_val("=")
                self.parse_exp()
            elif t[0] == "ID" and nxt and nxt[1] == "=":
                self.pos += 2
                self.parse_exp()
            else:
                self.parse_exp()
            if not self.match_val(",") and not self.match_val(";"):
                self.expect_val("}")
                break


def alpha_rename_functions(toks: list[list], root_fn: dict) -> None:
    def visit(fn: dict) -> None:
        if fn["depth"] >= 1:
            forbidden = set(fn["free_names"])
            for b in fn["captured_outer"].values():
                forbidden.add(b["new_name"])
            if fn["implicit_self"]:
                forbidden.add("self")
            cand_idx = 0
            for b in fn["bindings"]:
                if b["implicit"]:
                    b["new_name"] = "self"
                    continue
                while CAND_NAMES[cand_idx] in forbidden:
                    cand_idx += 1
                nm = CAND_NAMES[cand_idx]
                cand_idx += 1
                b["new_name"] = nm
                forbidden.add(nm)
                for r in b["refs"]:
                    toks[r][1] = nm
        for ch in fn["children"]:
            visit(ch)

    visit(root_fn)


def need_token_space(a: str, b: str) -> bool:
    if not a or not b:
        return False
    ca, cb = a[-1], b[0]
    if (ca.isalnum() or ca == "_") and (cb.isalnum() or cb == "_"):
        return True
    if ca == "." and (cb == "." or cb.isdigit()):
        return True
    if ca == ":" and cb == ":":
        return True
    if ca.isdigit() and (cb == "." or cb.isalpha() or cb == "_"):
        return True
    if ca == "-" and cb == "-":
        return True
    if ca == "[" and cb in "[=":
        return True
    return False


def render_tokens(toks: list[list], start: int = 0, end: int | None = None, compact_short_blocks: bool = True) -> str:
    if end is None:
        end = len(toks)
    lines: list[str] = []
    cur: list[str] = []
    for idx in range(start, end):
        _, val, had_nl = toks[idx]
        if idx > start and had_nl and cur:
            lines.append("".join(cur))
            cur = []
        if cur and need_token_space(cur[-1], val):
            cur.append(" ")
        cur.append(val)
    if cur:
        lines.append("".join(cur))
    if compact_short_blocks and 2 <= len(lines) <= 4:
        # Join tiny 2-4 line getter/setter or table literal onto 1 clean readable line if <= 95 chars and no multiline strings
        if all("\n" not in ln for ln in lines):
            joined = lines[0]
            for ln in lines[1:]:
                if need_token_space(joined, ln):
                    joined += " " + ln
                else:
                    joined += ln
            if len(joined) <= 95:
                return joined + "\n"
    return "\n".join(lines) + ("\n" if lines else "")


def render_compact_lines(raw_text: str, max_line_len: int = 105) -> str:
    """
    Merges ultra-short adjacent lines (e.g. closing `end`, `{ a=1,`, `b=2 }`, or `function f(a)` + `return a.x` + `end`)
    while never touching multi-line long strings `[=[...]=]` and capping merged line width at `max_line_len`.
    """
    toks = tokenize_lua(raw_text)
    if not toks:
        return ""
    lines: list[str] = []
    cur: list[str] = []
    cur_len = 0
    for idx, (kind, val, had_nl) in enumerate(toks):
        has_internal_nl = "\n" in val or "\r" in val
        sep = " " if (cur and need_token_space(cur[-1], val)) else ""
        if idx > 0 and had_nl and cur:
            # Merge short adjacent lines when safe and under max_line_len
            if not has_internal_nl and "\n" not in cur[-1] and (cur_len + len(sep) + len(val) <= max_line_len):
                # Keep major top-level declarations (`function `, `_R(`, `_A(`) starting on fresh lines for readability
                if not (val == "function" and cur_len > 28) and not val.startswith("_R"):
                    cur.append(sep + val)
                    cur_len += len(sep) + len(val)
                    continue
            lines.append("".join(cur))
            cur = [val]
            cur_len = len(val)
        else:
            cur.append(sep + val)
            cur_len += len(sep) + len(val)
    if cur:
        lines.append("".join(cur))
    return "\n".join(lines) + "\n"


def luajit_bc_fingerprint(code_bytes: bytes) -> str:
    p = subprocess.run(
        [LUAJIT_BIN, "-bl", "-", "/dev/stdout"],
        input=code_bytes,
        capture_output=True,
    )
    if p.returncode != 0:
        raise RuntimeError(p.stderr.decode("utf-8", errors="replace"))
    out = []
    for line in p.stdout.decode("utf-8", errors="replace").splitlines():
        if line.startswith("-- BYTECODE --"):
            out.append("-- BYTECODE --")
        elif "\tFNEW " in line or " FNEW " in line:
            out.append(line.split(";")[0].rstrip())
        elif any(op in line for op in (" UGET ", " USETV ", " USETS ", " USETN ", " USETB ", " USETP ", " UCLO ")):
            out.append(line.split(";")[0].rstrip())
        else:
            out.append(line)
    return "\n".join(out)


def _worker_analyze_and_verify(args: tuple[str, bool]) -> dict:
    rel, allow_alpha = args
    p = SRC_ROOT / rel
    raw = p.read_bytes()
    orig_lines = len(raw.splitlines())
    orig_bytes = len(raw)
    txt = raw[3:].decode("utf-8", errors="surrogateescape") if raw.startswith(b"\xef\xbb\xbf") else raw.decode("utf-8", errors="surrogateescape")

    toks = tokenize_lua(txt)
    sa = ScopeAnalyzer(toks)
    rfn = sa.parse()

    if allow_alpha:
        toks_alpha = [t[:] for t in toks]
        sa_alpha = ScopeAnalyzer(toks_alpha)
        rfn_alpha = sa_alpha.parse()
        alpha_rename_functions(toks_alpha, rfn_alpha)
        cand_src = render_tokens(toks_alpha, compact_short_blocks=False)
        cand_bytes = cand_src.encode("utf-8", errors="surrogateescape")
        bc_orig = luajit_bc_fingerprint(raw[3:] if raw.startswith(b"\xef\xbb\xbf") else raw)
        bc_cand = luajit_bc_fingerprint(cand_bytes)
        if bc_orig == bc_cand:
            toks, sa, rfn = toks_alpha, sa_alpha, rfn_alpha
            alpha_verified = True
        else:
            alpha_verified = False
    else:
        alpha_verified = False

    clean_src = render_tokens(toks)
    has_chunk_locals = len(rfn["bindings"]) > 0

    name_counts = Counter(toks[f_idx][1] for f_idx, _, _, _ in sa.top_methods)
    methods_info = []
    for f_idx, f_start, f_end, fn_node in sa.top_methods:
        fname = toks[f_idx][1]
        is_zero_upval = (len(fn_node["captured_outer"]) == 0) and (name_counts[fname] == 1)
        anon_toks = tuple((t[0], t[1]) for t in ([["KW", "function", False]] + toks[f_idx + 1 : f_end]))
        body_rendered = render_tokens(toks, f_idx + 1, f_end).rstrip("\n")
        anon_rendered = "function" + (" " if need_token_space("function", toks[f_idx + 1][1]) else "") + body_rendered
        if "\n" in anon_rendered and len(anon_rendered) <= 95:
            # single-line trivial getter/setter
            anon_rendered = render_compact_lines(anon_rendered, max_line_len=95).rstrip("\n")
        methods_info.append({
            "name": fname,
            "f_idx": f_idx,
            "start": f_start,
            "end": f_end,
            "zero_upval": is_zero_upval,
            "anon_toks": anon_toks,
            "anon_src": anon_rendered,
        })

    strict_ast = parse_strict_module_header_and_stmts(toks, sa.top_methods, has_chunk_locals)

    return {
        "rel": rel,
        "orig_lines": orig_lines,
        "orig_bytes": orig_bytes,
        "toks": toks,
        "clean_src": clean_src,
        "has_chunk_locals": has_chunk_locals,
        "alpha_verified": alpha_verified,
        "methods": methods_info,
        "strict_ast": strict_ast,
    }


def parse_strict_module_header_and_stmts(toks: list[list], top_methods: list, has_chunk_locals: bool) -> dict | None:
    if has_chunk_locals:
        return None
    method_spans = {}
    methods_map = {}
    for f_idx, f_start, f_end, fn_node in top_methods:
        if fn_node["captured_outer"]:
            return None
        fname = toks[f_idx][1]
        if fname in methods_map:
            return None
        method_spans[f_start] = f_end
        methods_map[fname] = tuple((t[0], t[1]) for t in ([["KW", "function", False]] + toks[f_idx + 1 : f_end]))

    rem = []
    i = 0
    while i < len(toks):
        if i in method_spans:
            i = method_spans[i]
            continue
        if toks[i][1] == ";":
            i += 1
            continue
        rem.append((toks[i][0], toks[i][1]))
        i += 1

    parent = None
    has_pkg_seeall = False
    idx = 0
    if rem[idx : idx + 4] != [("ID", "module"), ("OP", "("), ("OP", "..."), ("OP", ",")]:
        return None
    idx += 4
    if rem[idx : idx + 2] == [("ID", "seeall"), ("OP", "(")] and idx + 3 < len(rem) and rem[idx + 2][0] == "STR" and rem[idx + 3] == ("OP", ")"):
        parent = rem[idx + 2][1][1:-1]
        idx += 4
        if idx < len(rem) and rem[idx] == ("OP", ","):
            idx += 1
            if rem[idx : idx + 3] == [("ID", "package"), ("OP", "."), ("ID", "seeall")]:
                has_pkg_seeall = True
                idx += 3
            else:
                return None
    elif idx + 1 < len(rem) and rem[idx] == ("ID", "seeall") and rem[idx + 1][0] == "STR":
        parent = rem[idx + 1][1][1:-1]
        idx += 2
        if idx < len(rem) and rem[idx] == ("OP", ","):
            idx += 1
            if rem[idx : idx + 3] == [("ID", "package"), ("OP", "."), ("ID", "seeall")]:
                has_pkg_seeall = True
                idx += 3
            else:
                return None
    elif rem[idx : idx + 3] == [("ID", "package"), ("OP", "."), ("ID", "seeall")]:
        has_pkg_seeall = True
        idx += 3
    else:
        return None

    if idx >= len(rem) or rem[idx] != ("OP", ")"):
        return None
    idx += 1

    stmts = []
    seen_vars = set()
    while idx < len(rem):
        if idx + 2 >= len(rem) or rem[idx][0] != "ID" or rem[idx + 1] != ("OP", "="):
            return None
        var = rem[idx][1]
        if var in seen_vars:
            return None
        seen_vars.add(var)
        idx += 2
        req_path = None
        if idx + 3 < len(rem) and rem[idx] == ("ID", "require") and rem[idx + 1] == ("OP", "(") and rem[idx + 2][0] == "STR" and rem[idx + 3] == ("OP", ")"):
            req_path = rem[idx + 2][1]
            idx += 4
        elif idx + 1 < len(rem) and rem[idx] == ("ID", "require") and rem[idx + 1][0] == "STR":
            req_path = rem[idx + 1][1]
            idx += 2
        if req_path is not None:
            if idx + 3 < len(rem) and rem[idx : idx + 4] == [("OP", ":"), ("ID", "ins"), ("OP", "("), ("OP", ")")]:
                stmts.append((var, "INS", req_path))
                idx += 4
            else:
                stmts.append((var, "REQ", req_path))
            continue
        if idx < len(rem) and rem[idx][1] in ("nil", "true", "false"):
            stmts.append((var, "LIT", rem[idx][1]))
            idx += 1
            continue
        if idx < len(rem) and rem[idx][0] in ("NUM", "STR"):
            stmts.append((var, "LIT", rem[idx][1]))
            idx += 1
            continue
        if idx + 1 < len(rem) and rem[idx] == ("OP", "-") and rem[idx + 1][0] == "NUM":
            stmts.append((var, "LIT", "-" + rem[idx + 1][1]))
            idx += 2
            continue
        if idx + 1 < len(rem) and rem[idx : idx + 2] == [("OP", "{"), ("OP", "}")]:
            stmts.append((var, "TBL", "{}"))
            idx += 2
            continue
        return None

    return {
        "parent": parent,
        "pkg_seeall": has_pkg_seeall,
        "stmts": stmts,
        "methods": methods_map,
    }


def normalize_tm_anon_tokens(anon_toks: tuple[tuple[str, str], ...]) -> tuple[tuple[tuple[str, str], ...] | None, bool]:
    out = []
    used_tm = False
    n = len(anon_toks)
    i = 0
    while i < n:
        if i + 2 < n and anon_toks[i] == ("ID", "g") and anon_toks[i + 1] == ("OP", ".") and anon_toks[i + 2][0] == "ID":
            fld = anon_toks[i + 2][1]
            if i + 3 < n and anon_toks[i + 3] == ("OP", "="):
                return None, False
            if fld in TM_SERVICES:
                return None, False
            if fld.endswith("_TM") and fld[:-3] in TM_SERVICES:
                out.extend([("ID", "g"), ("OP", "."), ("ID", fld[:-3])])
                used_tm = True
                i += 3
                continue
        out.append(anon_toks[i])
        i += 1
    return tuple(out), used_tm


def tm_to_main_path(rel: str) -> str | None:
    for pref, dst in (
        ("game/game_TM/modules_TM/clanBattleBoss/", "game/modules/clanBattle/clanBattleBoss/"),
        ("game/game_TM/modules_TM/", "game/modules/"),
        ("game/game_TM/struct_TM/", "game/struct/"),
        ("game/game_TM/gamedata_TM/", "game/gamedata/"),
        ("game/game_TM/dbReader_TM/", "game/dbReader/"),
        ("game/game_TM/ui_TM/", "ui/"),
    ):
        if rel.startswith(pref):
            return dst + rel[len(pref) :]
    return None


def extract_static_requires(src: str) -> set[str]:
    out = set()
    for line in src.splitlines():
        s = line.strip()
        if s.startswith("--"):
            continue
        for m in re.finditer(r"\b(?:require|seeall)\s*\(?\s*[\"']([^\"']+)[\"']", s):
            p = m.group(1).replace("\\", "/").replace(".", "/")
            p = re.sub(r"/+", "/", p).lstrip("/")
            if p.startswith("scripts/"):
                p = p[8:]
            out.add(p + ".lua")
    return out


def compress_top_level_prefixes(seg_text: str) -> tuple[str, set[str]]:
    """
    Replaces verbose repeated prefixes ONLY in chunk top-level statements (`module`, `seeall`, `require`):
      `package.seeall` -> `_PS`
      `seeall("game.modules.X")` -> `_SM"X"`
      `seeall("ui.X")` -> `_SU"X"`
      `require("game.modules.X")` -> `_RM"X"`
      `require("game.game_TM.modules_TM.X")` -> `_RT"X"`
      `require("game.struct.X")` -> `_RS"X"`
      `require("game.consts.X")` -> `_RC"X"`
    """
    used: set[str] = set()

    def sub_fn(pattern: str, repl_prefix: str, tag: str, s: str) -> str:
        nonlocal used
        new_s, cnt = re.subn(pattern, repl_prefix, s)
        if cnt > 0:
            used.add(tag)
        return new_s

    out = seg_text
    out = sub_fn(r"\bpackage\.seeall\b", "_PS", "_PS", out)
    out = sub_fn(r'\bseeall\s*\(?\s*"game[./]modules[./]([^"]+)"\s*\)?', r'_SM"\1"', "_SM", out)
    out = sub_fn(r'\bseeall\s*\(?\s*"ui[./]([^"]+)"\s*\)?', r'_SU"\1"', "_SU", out)
    out = sub_fn(r'\bseeall\s*\(?\s*"core[./]([^"]+)"\s*\)?', r'_SC"\1"', "_SC", out)
    out = sub_fn(r'\brequire\s*\(\s*"game[./]gamedata[./]([^"]+)"\s*\)(?!\s*:)', r'_RD"\1"', "_RD", out)
    out = sub_fn(r'\brequire\s*\(\s*"game[./]dbReader[./]([^"]+)"\s*\)(?!\s*:)', r'_RB"\1"', "_RB", out)
    out = sub_fn(r'\brequire\s*\(\s*"ui[./]([^"]+)"\s*\)(?!\s*:)', r'_RU"\1"', "_RU", out)
    out = sub_fn(
        r'\brequire\s*(?:\(\s*"game[./]game_TM[./]modules_TM[./]([^"]+)"\s*\)|"game[./]game_TM[./]modules_TM[./]([^"]+)")(?=\s*:)',
        lambda m: f'_RT("{m.group(1) or m.group(2)}")',
        "_RT",
        out,
    )
    out = sub_fn(
        r'\brequire\s*(?:\(\s*"game[./]modules[./]([^"]+)"\s*\)|"game[./]modules[./]([^"]+)")(?=\s*:)',
        lambda m: f'_RM("{m.group(1) or m.group(2)}")',
        "_RM",
        out,
    )
    out = sub_fn(
        r'\brequire\s*(?:\(\s*"game[./]struct[./]([^"]+)"\s*\)|"game[./]struct[./]([^"]+)")(?=\s*:)',
        lambda m: f'_RS("{m.group(1) or m.group(2)}")',
        "_RS",
        out,
    )
    out = sub_fn(
        r'\brequire\s*(?:\(\s*"game[./]game_TM[./]modules_TM[./]([^"]+)"\s*\)|"game[./]game_TM[./]modules_TM[./]([^"]+)")(?!\s*:)',
        lambda m: f'_RT"{m.group(1) or m.group(2)}"',
        "_RT",
        out,
    )
    out = sub_fn(
        r'\brequire\s*(?:\(\s*"game[./]modules[./]([^"]+)"\s*\)|"game[./]modules[./]([^"]+)")(?!\s*:)',
        lambda m: f'_RM"{m.group(1) or m.group(2)}"',
        "_RM",
        out,
    )
    out = sub_fn(
        r'\brequire\s*(?:\(\s*"game[./]struct[./]([^"]+)"\s*\)|"game[./]struct[./]([^"]+)")(?!\s*:)',
        lambda m: f'_RS"{m.group(1) or m.group(2)}"',
        "_RS",
        out,
    )
    out = sub_fn(
        r'\brequire\s*(?:\(\s*"game[./]consts[./]([^"]+)"\s*\)|"game[./]consts[./]([^"]+)")(?!\s*:)',
        lambda m: f'_RC"{m.group(1) or m.group(2)}"',
        "_RC",
        out,
    )
    return out, used


def build_upgraded_tm_context_lua() -> str:
    orig = (SRC_ROOT / "core/TMContext.lua").read_text(encoding="utf-8")
    idx_start = orig.find("local function _registerSingleAlias(")
    idx_end = orig.find("function TMContext.registerAliasMap(")
    assert idx_start != -1 and idx_end != -1, "Could not locate _registerSingleAlias in TMContext.lua"

    replacement = """TMContext._fnDumpCache = TMContext._fnDumpCache or setmetatable({}, { __mode = "k" })

TMContext.gProxy = TMContext.gProxy or setmetatable({}, {
  __index = function(_, k)
    local gTbl = rawget(_G, "g")
    if type(gTbl) ~= "table" then return nil end
    if TMContext._serviceSet[k] then
      local tmVal = gTbl[k .. "_TM"]
      if tmVal ~= nil then return tmVal end
    end
    return gTbl[k]
  end,
  __newindex = function(_, k, v)
    local gTbl = rawget(_G, "g")
    if type(gTbl) == "table" then gTbl[k] = v end
  end,
})

local function _cloneZeroUpvalueFn(fn, env)
  if type(fn) ~= "function" or not (debug and debug.getinfo and string.dump) then
    return nil
  end
  local info = debug.getinfo(fn, "u")
  if not info or info.nups ~= 0 then
    return nil
  end
  local bc = TMContext._fnDumpCache[fn]
  if not bc then
    local ok, dumped = pcall(string.dump, fn)
    if not ok or type(dumped) ~= "string" then return nil end
    bc = dumped
    TMContext._fnDumpCache[fn] = bc
  end
  local loader = loadstring or load
  local cloned = loader(bc)
  if cloned and type(setfenv) == "function" then
    setfenv(cloned, env)
  end
  return cloned
end

local function _allOwnFunctionsZeroUpval(baseMod)
  if not (debug and debug.getinfo) then return false end
  local sup = rawget(baseMod, "super")
  for k, v in pairs(baseMod) do
    if type(v) == "function" and (sup == nil or sup[k] ~= v) then
      local info = debug.getinfo(v, "u")
      if not info or info.nups ~= 0 then
        return false
      end
    end
  end
  return true
end

local function _registerSingleAlias(tmSpec, specOrBase)
  local tmDot, tmSlash = _normalizeSpec(tmSpec)
  local extSpec = type(specOrBase) == "table" and specOrBase or nil
  local baseSpec = extSpec and (extSpec.base_file or extSpec.base or extSpec[1]) or specOrBase
  local baseDot, baseSlash = _normalizeSpec(baseSpec)
  if not tmDot or not baseDot or tmDot == baseDot then
    return false
  end

  TMContext._aliasRegistry[tmDot] = baseDot
  TMContext._aliasRegistry[tmSlash] = baseSlash
  if package.loaded[tmDot] == nil and package.loaded[tmSlash] == nil then
    TMContext._aliasModuleCache[tmDot] = nil
  end

  local function aliasLoader(requestedName)
    local cached = TMContext._aliasModuleCache[tmDot]
    if cached ~= nil and (package.loaded[baseDot] ~= nil or package.loaded[baseSlash] ~= nil) then
      package.loaded[tmDot] = cached
      package.loaded[tmSlash] = cached
      _populateNestedGlobal(tmDot, cached)
      rawset(_G, tmSlash, cached)
      return cached
    end

    local existing = _getNestedGlobal(tmDot)
    local modTbl = (type(existing) == "table" and existing) or {}
    local pkgPrefix = string.match(tmDot, "^(.*%.)") or ""

    modTbl._M = modTbl
    modTbl._NAME = tmDot
    modTbl._PACKAGE = pkgPrefix

    TMContext._aliasModuleCache[tmDot] = modTbl
    package.loaded[tmDot] = modTbl
    package.loaded[tmSlash] = modTbl
    if type(requestedName) == "string" and requestedName ~= "" then
      package.loaded[requestedName] = modTbl
    end
    _populateNestedGlobal(tmDot, modTbl)
    rawset(_G, tmSlash, modTbl)

    local gTbl = rawget(_G, "g")
    if type(gTbl) == "table" and type(gTbl.__loaded) == "table" then
      if gTbl.__loaded[tmSlash] == nil then gTbl.__loaded[tmSlash] = 0 end
      if gTbl.__loaded[tmDot] == nil then gTbl.__loaded[tmDot] = 0 end
    end

    local baseMod = _requireModuleFlexible(baseDot, baseSlash)
    if type(baseMod) == "table" then
      package.loaded[baseDot] = package.loaded[baseDot] or baseMod
      package.loaded[baseSlash] = package.loaded[baseSlash] or baseMod

      local baseSup = rawget(baseMod, "super")
      local canRebindFenv = (extSpec ~= nil) or _allOwnFunctionsZeroUpval(baseMod)

      if canRebindFenv then
        local seeallFn = rawget(_G, "seeall")
        local parentSpec = extSpec and extSpec.p or nil
        if type(parentSpec) == "string" and parentSpec ~= "" then
          if type(seeallFn) == "function" then
            seeallFn(parentSpec)(modTbl)
          else
            _requireModuleFlexible(_normalizeSpec(parentSpec)):extend_table(tmDot, modTbl)
          end
        elseif type(baseSup) == "table" and type(baseSup.extend_table) == "function" then
          baseSup:extend_table(tmDot, modTbl)
        end

        if not extSpec or extSpec.s == nil then
          if type(baseSup) == "table" then
            for k in pairs(baseSup) do
              if k ~= "_M" and k ~= "_NAME" and k ~= "_PACKAGE" and k ~= "super" and k ~= "_ins" and rawget(baseMod, k) == nil then
                modTbl[k] = nil
              end
            end
          end
          for k, v in pairs(baseMod) do
            if type(v) ~= "function" and k ~= "_M" and k ~= "_NAME" and k ~= "_PACKAGE" and k ~= "super" and k ~= "_ins" then
              if baseSup == nil or baseSup[k] ~= v then
                modTbl[k] = v
              end
            end
          end
        else
          local stmts = extSpec.s
          for i = 1, #stmts, 3 do
            local var, kind, val = stmts[i], stmts[i + 1], stmts[i + 2]
            if kind == 0 then
              modTbl[var] = nil
            elseif kind == 1 then
              modTbl[var] = require(val)
            elseif kind == 2 then
              modTbl[var] = require(val):ins()
            elseif kind == 3 then
              modTbl[var] = {}
            else
              modTbl[var] = val
            end
          end
        end

        local fnEnv = modTbl
        if extSpec and extSpec.gp then
          fnEnv = setmetatable({ g = TMContext.gProxy }, { __index = modTbl, __newindex = modTbl })
        end
        for k, v in pairs(baseMod) do
          if type(v) == "function" and (baseSup == nil or baseSup[k] ~= v) then
            modTbl[k] = _cloneZeroUpvalueFn(v, fnEnv) or v
          end
        end
      else
        local seeallFn = rawget(_G, "seeall")
        if type(seeallFn) == "function" and type(baseMod.extend_table) == "function" then
          seeallFn(baseDot)(modTbl)
        elseif type(baseMod.extend_table) == "function" then
          baseMod:extend_table(tmDot, modTbl)
        else
          for k, v in pairs(baseMod) do
            if k ~= "_M" and k ~= "_NAME" and k ~= "_PACKAGE" then
              modTbl[k] = v
            end
          end
          modTbl.super = baseMod
        end
        if type(rawget(baseMod, "ins")) == "function" and type(modTbl.new) == "function" then
          modTbl._ins = nil
          modTbl.ins = function(self)
            local cls = (type(self) == "table" and self) or modTbl
            if rawget(cls, "_ins") == nil then
              rawset(cls, "_ins", cls:new())
            end
            return rawget(cls, "_ins")
          end
        end
      end

      modTbl._M = modTbl
      modTbl._NAME = tmDot
      modTbl._PACKAGE = pkgPrefix
    end

    _applyPackageSeeall(modTbl)
    return modTbl
  end

  package.preload[tmDot] = aliasLoader
  package.preload[tmSlash] = aliasLoader
  return true
end

"""
    patched = orig[:idx_start] + replacement + orig[idx_end:]
    patched = patched.replace(
        """    elseif type(k) == "string" and type(v) == "table" then
      local baseTarget = v.base_file or v.base or v[1]
      if type(baseTarget) == "string" and _registerSingleAlias(k, baseTarget) then
        count = count + 1
      end""",
        """    elseif type(k) == "string" and type(v) == "table" then
      if _registerSingleAlias(k, v) then
        count = count + 1
      end""",
    )
    return patched


def build_packs_init_lua(shared_shard_names: list[str], domain_to_packs: dict[str, list[str]]) -> str:
    shards_lua = ",".join(f'"{sh}"' for sh in shared_shard_names)
    dom_entries = []
    all_packs = []
    for dom in sorted(domain_to_packs.keys()):
        pks = domain_to_packs[dom]
        all_packs.extend(pks)
        pks_lua = ",".join(f'"{pk}"' for pk in pks)
        dom_entries.append(f'["{dom.lower()}"]={{{pks_lua}}}')
    dom_map_lua = ",".join(dom_entries)
    packs_lua = ",".join(f'"{p}"' for p in all_packs)
    return f"""local P = rawget(_G, "__KESTREL_PACKS_CACHE__")
if type(P) ~= "table" then
  P = {{
    S = {{}},
    _bc = {{}},
    _loaders = {{}},
    _ciLoaders = {{}},
    _tmEnvs = setmetatable({{}}, {{ __mode = "k" }}),
    _loadedShards = {{}},
    _loadedDomains = {{}},
    _loadedAll = false,
  }}
  rawset(_G, "__KESTREL_PACKS_CACHE__", P)
end

local loadstringFn = loadstring or load
local dumpFn = string.dump
local setfenvFn = setfenv
local floorFn = math.floor

local SHARDS = {{{shards_lua}}}
local PACKS = {{{packs_lua}}}
local DOMAIN_MAP = {{{dom_map_lua}}}

local function _reqSub(name)
  local rawReq = rawget(_G, "ori_require") or require
  local ok, mod = pcall(rawReq, "packs/" .. name)
  if ok then return mod end
  ok, mod = pcall(rawReq, "packs." .. name)
  if ok then return mod end
  ok, mod = pcall(rawReq, "scripts/packs/" .. name)
  if ok then return mod end
  ok, mod = pcall(require, "packs." .. name)
  if ok then return mod end
  error("Failed to load pack shard: " .. tostring(name) .. " (" .. tostring(mod) .. ")")
end

local function _ensureShardForPid(pid)
  local S = P.S
  local fnProto = S[pid]
  if fnProto then return fnProto end
  local sIdx = floorFn((pid - 1) / 750) + 1
  local sName = SHARDS[sIdx]
  if sName and not P._loadedShards[sIdx] then
    P._loadedShards[sIdx] = true
    _reqSub(sName)
  end
  return S[pid]
end

local function _domainForLowerSlash(lc)
  if string.sub(lc, 1, 6) == "packs/" then return nil end
  if string.sub(lc, 1, 12) == "game/battle/" then return "pack_battle" end
  if string.sub(lc, 1, 13) == "game/manager/" or string.sub(lc, 1, 24) == "game/game_tm/manager_tm/" then return "pack_manager" end
  if string.sub(lc, 1, 12) == "game/consts/" or string.sub(lc, 1, 23) == "game/game_tm/consts_tm/" then return "pack_consts" end
  if string.sub(lc, 1, 14) == "game/dbreader/" or string.sub(lc, 1, 25) == "game/game_tm/dbreader_tm/" then return "pack_db_readers" end
  if string.sub(lc, 1, 14) == "game/gamedata/" or string.sub(lc, 1, 25) == "game/game_tm/gamedata_tm/" then return "pack_gamedata" end
  if string.sub(lc, 1, 12) == "game/struct/" or string.sub(lc, 1, 12) == "game/sprite/" or string.sub(lc, 1, 23) == "game/game_tm/struct_tm/" then return "pack_struct" end
  if string.sub(lc, 1, 3) == "ui/" or string.sub(lc, 1, 19) == "game/game_tm/ui_tm/" then return "pack_ui" end
  local subMod = string.match(lc, "^game/modules/([^/]+)/")
  if subMod then return "mod_" .. subMod end
  local subTm = string.match(lc, "^game/game_tm/modules_tm/([^/]+)/")
  if subTm then return "tm_" .. subTm end
  return "pack_misc"
end

local function _ensureDomainLoaded(dom)
  if not dom or P._loadedDomains[dom] then return end
  local list = DOMAIN_MAP[dom]
  if not list then return end
  P._loadedDomains[dom] = true
  for i = 1, #list do
    _reqSub(list[i])
  end
end

local function _popNested(dotName, tbl)
  local cur = _G
  local prev, lastSeg = nil, nil
  for seg in string.gmatch(dotName, "[^%.]+") do
    if prev ~= nil then
      local nxt = rawget(prev, lastSeg)
      if type(nxt) ~= "table" then
        nxt = {{}}
        rawset(prev, lastSeg, nxt)
      end
      cur = nxt
    end
    prev, lastSeg = cur, seg
  end
  if prev ~= nil and lastSeg ~= nil then
    rawset(prev, lastSeg, tbl)
  end
end

function P.sm(s) return seeall("game.modules." .. s) end
function P.su(s) return seeall("ui." .. s) end
function P.rm(s) return require("game.modules." .. s) end
function P.rt(s) return require("game.game_TM.modules_TM." .. s) end
function P.rs(s) return require("game.struct." .. s) end
function P.rc(s) return require("game.consts." .. s) end
function P.sc(s) return seeall("core." .. s) end
function P.rd(s) return require("game.gamedata." .. s) end
function P.rb(s) return require("game.dbReader." .. s) end
function P.ru(s) return require("ui." .. s) end

function P.b(modTbl, ...)
  local bcCache = P._bc
  for i = 1, select("#", ...), 2 do
    local name = select(i, ...)
    local id = select(i + 1, ...)
    local bc = bcCache[id]
    if not bc then
      bc = dumpFn(_ensureShardForPid(id))
      bcCache[id] = bc
    end
    local fn = loadstringFn(bc)
    setfenvFn(fn, modTbl)
    modTbl[name] = fn
  end
end

function P.bt(modTbl, ...)
  local env = P._tmEnvs[modTbl]
  if not env then
    local TMContext = require("core.TMContext")
    env = setmetatable({{ g = TMContext.gProxy }}, {{ __index = modTbl, __newindex = modTbl }})
    P._tmEnvs[modTbl] = env
  end
  local bcCache = P._bc
  for i = 1, select("#", ...), 2 do
    local name = select(i, ...)
    local id = select(i + 1, ...)
    local bc = bcCache[id]
    if not bc then
      bc = dumpFn(_ensureShardForPid(id))
      bcCache[id] = bc
    end
    local fn = loadstringFn(bc)
    setfenvFn(fn, env)
    modTbl[name] = fn
  end
end

function P.r(slashKey, fnOrFactory, isFactory)
  local dotKey = string.gsub(slashKey, "/", ".")
  local function loader(modName)
    local reqName = (type(modName) == "string" and modName ~= "") and modName or dotKey
    local chunkFn = isFactory and fnOrFactory() or fnOrFactory
    setfenvFn(chunkFn, _G)
    local ret = chunkFn(reqName)
    local res = ret
    if res == nil then
      res = package.loaded[reqName] or package.loaded[dotKey] or package.loaded[slashKey]
    end
    if res ~= nil then
      package.loaded[reqName] = res
      package.loaded[dotKey] = res
      package.loaded[slashKey] = res
      if type(res) == "table" and rawget(res, "_M") == res then
        _popNested(dotKey, res)
        rawset(_G, slashKey, res)
      end
    end
    local gTbl = rawget(_G, "g")
    if type(gTbl) == "table" and type(gTbl.__loaded) == "table" then
      if gTbl.__loaded[slashKey] == nil then gTbl.__loaded[slashKey] = 0 end
    end
    return res
  end
  P._loaders[dotKey] = loader
  P._loaders[slashKey] = loader
  P._ciLoaders[string.lower(slashKey)] = loader
  package.preload[dotKey] = loader
  package.preload[slashKey] = loader
end

function P.a(slashKey, baseSlashKey)
  require("core.TMContext").registerAliasMap({{ [slashKey] = baseSlashKey }})
  local dotKey = string.gsub(slashKey, "/", ".")
  local ld = package.preload[slashKey]
  if ld then
    P._loaders[dotKey] = ld
    P._loaders[slashKey] = ld
    P._ciLoaders[string.lower(slashKey)] = ld
  end
end

local function _installCiSearcher()
  local searchers = package.loaders or package.searchers
  if type(searchers) ~= "table" then return end
  for i = 1, #searchers do
    if searchers[i] == P._ciSearcherFn then return end
  end
  P._ciSearcherFn = function(modName)
    if type(modName) ~= "string" then return nil end
    local clean = string.gsub(modName, [[\]], "/")
    while string.find(clean, "^%./") do clean = string.gsub(clean, "^%./", "") end
    clean = string.gsub(clean, "^scripts/", "")
    clean = string.gsub(clean, "%.lua$", "")
    clean = string.gsub(clean, "%.", "/")
    clean = string.gsub(clean, "/+", "/")
    clean = string.gsub(clean, "^/+", "")
    local hit = P._loaders[clean]
    if hit then return hit end
    local lc = string.lower(clean)
    hit = P._ciLoaders[lc]
    if hit then return hit end
    local dom = _domainForLowerSlash(lc)
    if dom then
      _ensureDomainLoaded(dom)
      return P._loaders[clean] or P._ciLoaders[lc]
    end
    return nil
  end
  table.insert(searchers, 2, P._ciSearcherFn)
end

function P.loadAllPacks()
  if not P._loadedAll then
    for i = 1, #SHARDS do
      if not P._loadedShards[i] then
        P._loadedShards[i] = true
        _reqSub(SHARDS[i])
      end
    end
    for dom, _ in pairs(DOMAIN_MAP) do
      _ensureDomainLoaded(dom)
    end
    P._loadedAll = true
  end
  return P
end

function P.installAll()
  for k, fn in pairs(P._loaders) do
    if package.preload[k] == nil then
      package.preload[k] = fn
    end
  end
  _installCiSearcher()
  return P
end

package.loaded["packs.init"] = P
package.loaded["packs/init"] = P
return P
"""

def main() -> None:
    t0 = time.time()
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    if DST_ROOT.exists():
        shutil.rmtree(DST_ROOT)
    DST_ROOT.mkdir(parents=True, exist_ok=True)

    all_src_files = sorted(
        str(p.relative_to(SRC_ROOT)).replace("\\", "/")
        for p in SRC_ROOT.rglob("*.lua")
        if ".git" not in p.parts
    )
    baseline_files = len(all_src_files)
    baseline_lines = 0
    baseline_bytes = 0
    for rel in all_src_files:
        raw = (SRC_ROOT / rel).read_bytes()
        baseline_lines += len(raw.splitlines())
        baseline_bytes += len(raw)

    print(f"[Baseline] files={baseline_files:,}, lines={baseline_lines:,}, bytes={baseline_bytes:,}")

    # --- Stage 1: Prune 830 Proven Dead Files ---
    tier_a = set(json.loads((AUDIT_DIR / "tier_a_559.json").read_text(encoding="utf-8")))
    tier_b = set(json.loads((AUDIT_DIR / "tier_b_271.json").read_text(encoding="utf-8")))
    dead_830 = tier_a | tier_b
    assert "run_headless_battle_cli.lua" not in dead_830
    assert len(dead_830) == 830

    kept_7559 = [r for r in all_src_files if r not in dead_830]
    kept_set = set(kept_7559)

    cpp_closure = {s for s in CPP_STANDALONE_SEEDS if s in kept_set}
    queue = list(cpp_closure)
    while queue:
        cur = queue.pop()
        txt = (SRC_ROOT / cur).read_text(encoding="utf-8", errors="surrogateescape")
        for dep in extract_static_requires(txt):
            if dep in kept_set and dep not in cpp_closure:
                cpp_closure.add(dep)
                queue.append(dep)

    standalone_files: set[str] = set()
    for rel in kept_7559:
        if "/" not in rel or rel in EXPLICIT_PHYSICAL_FILES or rel in cpp_closure or rel.startswith(STANDALONE_DIRS):
            standalone_files.add(rel)

    print(f"[Stage 1] Kept live modules: {len(kept_7559):,} (standalone protected physical files: {len(standalone_files):,})")

    # --- Parallel AST Parse + LuaJIT Bytecode-Verified Alpha Normalization ---
    worker_args = [(rel, rel not in NO_ALPHA_FILES) for rel in kept_7559]
    nproc = min(16, max(1, os.cpu_count() or 4))
    with mp.Pool(nproc) as pool:
        analyzed_list = pool.map(_worker_analyze_and_verify, worker_args, chunksize=32)

    analyzed = {item["rel"]: item for item in analyzed_list}
    alpha_ok_cnt = sum(1 for item in analyzed_list if item["alpha_verified"])
    print(f"[Parser+Oracle] Parsed {len(analyzed):,}/{len(kept_7559):,} files; luajit -bl verified alpha-norm on {alpha_ok_cnt:,} files")

    # --- Stage 2a: Audit & Promote Strictly Verified `game/game_TM` Clones into `core/tm_aliases_*.lua` ---
    new_tm_aliases: dict[str, str | dict] = {}
    aliased_tm_files: set[str] = set()
    stage2a_exact_cnt = 0
    stage2a_gproxy_cnt = 0

    for rel in kept_7559:
        if not rel.startswith("game/game_TM/") or rel in standalone_files:
            continue
        if rel.startswith("game/game_TM/consts_TM/"):
            continue
        base_rel = tm_to_main_path(rel)
        if not base_rel or base_rel not in analyzed:
            continue
        ta = analyzed[rel]["strict_ast"]
        ba = analyzed[base_rel]["strict_ast"]
        if not ta or not ba:
            continue
        if ta["pkg_seeall"] != ba["pkg_seeall"]:
            continue
        if set(ta["methods"].keys()) != set(ba["methods"].keys()):
            continue
        t_req_vars = {v for v, k, _ in ta["stmts"] if k in ("REQ", "INS")}
        b_req_vars = {v for v, k, _ in ba["stmts"] if k in ("REQ", "INS")}
        if not b_req_vars.issubset(t_req_vars):
            continue

        exact_methods = ta["methods"] == ba["methods"]
        use_gproxy = False
        if not exact_methods:
            ok_gp = True
            for fname, ftoks in ta["methods"].items():
                nt, _ = normalize_tm_anon_tokens(ftoks)
                if nt is None or nt != ba["methods"][fname]:
                    ok_gp = False
                    break
            if not ok_gp:
                continue
            use_gproxy = True

        tm_key = rel[:-4]
        base_key = base_rel[:-4]

        if not use_gproxy and ta["parent"] == ba["parent"] and ta["stmts"] == ba["stmts"]:
            new_tm_aliases[tm_key] = base_key
            stage2a_exact_cnt += 1
        else:
            spec_obj = {
                "base": base_key,
                "parent": ta["parent"] if ta["parent"] != ba["parent"] else None,
                "gp": use_gproxy,
                "stmts": ta["stmts"],
            }
            new_tm_aliases[tm_key] = spec_obj
            if use_gproxy:
                stage2a_gproxy_cnt += 1
            else:
                stage2a_exact_cnt += 1
        aliased_tm_files.add(rel)

    # Also detect 100%-identical non-TM clone modules (`strict_ast` identical: parent, pkg_seeall, stmts, methods)
    non_tm_clone_map: dict[str, str] = {}  # clone_rel -> canonical_rel
    ast_sig_to_canon: dict[tuple, str] = {}
    for rel in kept_7559:
        if rel in aliased_tm_files or rel in standalone_files:
            continue
        sa_ast = analyzed[rel]["strict_ast"]
        if not sa_ast:
            continue
        sig = (
            sa_ast["parent"],
            sa_ast["pkg_seeall"],
            tuple(sa_ast["stmts"]),
            tuple(sorted(sa_ast["methods"].items())),
        )
        if sig in ast_sig_to_canon:
            non_tm_clone_map[rel] = ast_sig_to_canon[sig]
        else:
            ast_sig_to_canon[sig] = rel

    print(
        f"[Stage 2a] Promoted {len(aliased_tm_files):,} game_TM clones to TMContext aliases "
        f"(exact/modpath={stage2a_exact_cnt}, gProxy={stage2a_gproxy_cnt}) + "
        f"{len(non_tm_clone_map):,} exact intra-repo module clones"
    )

    # --- Stage 2b: Global Zero-Upvalue Shared Method Pool ---
    packable_files = [r for r in kept_7559 if r not in standalone_files and r not in aliased_tm_files]
    non_aliased_packable = [r for r in packable_files if r not in non_tm_clone_map]

    method_candidates: dict[tuple[tuple[str, str], ...], list[tuple[str, str, bool, str]]] = defaultdict(list)
    for rel in non_aliased_packable:
        info = analyzed[rel]
        is_tm = rel.startswith("game/game_TM/")
        for m in info["methods"]:
            if not m["zero_upval"]:
                continue
            key = m["anon_toks"]
            used_tm = False
            canonical_src = m["anon_src"]
            if is_tm:
                nt, utm = normalize_tm_anon_tokens(key)
                if nt is not None and utm:
                    key = nt
                    used_tm = True
                    norm_toks_3d = [["KW" if idx == 0 else k, v, False] for idx, (k, v) in enumerate(nt)]
                    canonical_src = render_tokens(norm_toks_3d).rstrip("\n")
            method_candidates[key].append((rel, m["name"], used_tm, canonical_src))

    shared_pool_entries: list[tuple[int, str]] = []
    pooled_method_lookup: dict[tuple[str, str], tuple[int, bool]] = {}
    eliminated_methods_cnt = 0

    for key in sorted(method_candidates.keys(), key=lambda k: (len(k), k)):
        occs = method_candidates[key]
        if len(occs) < 2:
            continue
        canon_src = next((src for _, _, utm, src in occs if not utm), occs[0][3])
        canon_compact = canon_src
        one_cost = len(canon_compact.encode("utf-8", errors="surrogateescape")) + 10
        call_costs = sum(len(fname) + 7 for _, fname, _, _ in occs)
        orig_costs = sum(len(src.encode("utf-8", errors="surrogateescape")) + len(fname) + 2 for _, fname, _, src in occs)
        if orig_costs - (one_cost + call_costs) > 28:
            pid = len(shared_pool_entries) + 1
            shared_pool_entries.append((pid, canon_compact))
            eliminated_methods_cnt += len(occs) - 1
            for rel, fname, utm, _ in occs:
                pooled_method_lookup[(rel, fname)] = (pid, utm)

    print(
        f"[Stage 2b] Shared 0-upvalue method pool: {len(shared_pool_entries):,} prototypes, "
        f"eliminated {eliminated_methods_cnt:,} duplicate method definitions"
    )

    packs_dir = DST_ROOT / "packs"
    packs_dir.mkdir(parents=True, exist_ok=True)

    SHARD_SIZE = 750
    shared_shard_names: list[str] = []
    for s_idx in range(0, len(shared_pool_entries), SHARD_SIZE):
        shard_num = (s_idx // SHARD_SIZE) + 1
        sname = f"shared_methods_{shard_num:02d}"
        shared_shard_names.append(sname)
        chunk_entries = shared_pool_entries[s_idx : s_idx + SHARD_SIZE]
        lines_out = ['local S=require("packs.init").S']
        for pid, fn_src in chunk_entries:
            lines_out.append(f"S[{pid}]={fn_src}")
        (packs_dir / f"{sname}.lua").write_bytes(("\n".join(lines_out) + "\n").encode("utf-8", errors="surrogateescape"))

    # --- Stage 3: Group `packable_files` into Clean Domain Packs & Emit ---
    def assign_pack_domain(rel: str) -> str:
        if rel.startswith("game/battle/"):
            return "pack_battle"
        if rel.startswith(("game/manager/", "game/game_TM/manager_TM/")):
            return "pack_manager"
        if rel.startswith(("game/consts/", "game/game_TM/consts_TM/")):
            return "pack_consts"
        if rel.startswith(("game/dbReader/", "game/game_TM/dbReader_TM/")):
            return "pack_db_readers"
        if rel.startswith(("game/gamedata/", "game/game_TM/gamedata_TM/")):
            return "pack_gamedata"
        if rel.startswith(("game/struct/", "game/sprite/", "game/game_TM/struct_TM/")):
            return "pack_struct"
        if rel.startswith(("ui/", "game/game_TM/ui_TM/")):
            return "pack_ui"
        if rel.startswith("game/modules/"):
            return f"mod_{rel.split('/')[2]}"
        if rel.startswith("game/game_TM/modules_TM/"):
            return f"tm_{rel.split('/')[3]}"
        return "pack_misc"

    domain_buckets: dict[str, list[str]] = defaultdict(list)
    for rel in packable_files:
        domain_buckets[assign_pack_domain(rel)].append(rel)

    def render_packed_module_body(rel: str) -> tuple[str, bool, set[str]]:
        info = analyzed[rel]
        toks = info["toks"]
        needs_factory = info["has_chunk_locals"]
        used_helpers: set[str] = set()

        # Map ALL top-level method spans so prefix compression ONLY touches chunk top-level statements (outside functions!)
        all_method_spans: dict[int, tuple[int, dict]] = {m["start"]: (m["end"], m) for m in info["methods"]}
        pooled_spans: dict[int, tuple[int, str, int, bool]] = {}
        for m in info["methods"]:
            lk = pooled_method_lookup.get((rel, m["name"]))
            if lk is not None:
                pooled_spans[m["start"]] = (m["end"], m["name"], lk[0], lk[1])

        out_chunks: list[str] = []
        n = len(toks)
        i = 0
        while i < n:
            if i in pooled_spans:
                b_batch: list[str] = []
                cur_tm_flag = pooled_spans[i][3]
                while i < n:
                    if toks[i][1] == ";":
                        i += 1
                        continue
                    if i in pooled_spans and pooled_spans[i][3] == cur_tm_flag:
                        end_i, fname, pid, _ = pooled_spans[i]
                        b_batch.append(f'"{fname}",{pid}')
                        i = end_i
                    else:
                        break
                if cur_tm_flag:
                    used_helpers.add("_BT")
                    out_chunks.append(f"_BT(_M,{','.join(b_batch)})")
                else:
                    used_helpers.add("_B")
                    out_chunks.append(f"_B(_M,{','.join(b_batch)})")
            elif i in all_method_spans:
                end_i, _ = all_method_spans[i]
                fn_seg = render_tokens(toks, i, end_i, compact_short_blocks=True).rstrip("\n")
                out_chunks.append(fn_seg)
                i = end_i
            else:
                j = i + 1
                while j < n and j not in pooled_spans and j not in all_method_spans:
                    j += 1
                seg = render_tokens(toks, i, j).rstrip("\n")
                if seg:
                    seg_comp, u_tags = compress_top_level_prefixes(seg)
                    used_helpers.update(u_tags)
                    seg_comp = seg_comp
                    out_chunks.append(seg_comp)
                i = j
        return "\n".join(out_chunks), needs_factory, used_helpers

    HELPER_DECLS = {
        "_B": "_B=_P.b",
        "_BT": "_BT=_P.bt",
        "_A": "_A=_P.a",
        "_PS": "_PS=package.seeall",
        "_SM": "_SM=_P.sm",
        "_SU": "_SU=_P.su",
        "_RM": "_RM=_P.rm",
        "_RT": "_RT=_P.rt",
        "_RS": "_RS=_P.rs",
        "_RC": "_RC=_P.rc",
        "_SC": "_SC=_P.sc",
        "_RD": "_RD=_P.rd",
        "_RB": "_RB=_P.rb",
        "_RU": "_RU=_P.ru",
    }

    MAX_MODULES_PER_PACK = 75
    emitted_pack_names: list[str] = []
    domain_to_packs: dict[str, list[str]] = defaultdict(list)

    for domain in sorted(domain_buckets.keys()):
        rels = sorted(domain_buckets[domain])
        sub_slices = [rels[k : k + MAX_MODULES_PER_PACK] for k in range(0, len(rels), MAX_MODULES_PER_PACK)]
        for idx_s, sub_rels in enumerate(sub_slices):
            pname = domain if len(sub_slices) == 1 else f"{domain}_{idx_s + 1:02d}"
            emitted_pack_names.append(pname)
            domain_to_packs[domain].append(pname)
            pack_helpers: set[str] = set()
            entries_out: list[str] = []

            for r in sub_rels:
                slash_key = r[:-4]
                if r in non_tm_clone_map:
                    pack_helpers.add("_A")
                    canon_slash = non_tm_clone_map[r][:-4]
                    entries_out.append(f'_A("{slash_key}","{canon_slash}")')
                    continue
                body, needs_fac, u_hlp = render_packed_module_body(r)
                pack_helpers.update(u_hlp)
                if needs_fac:
                    entries_out.append(f'_R("{slash_key}",function()return function(...) {body} end end,true)')
                else:
                    entries_out.append(f'_R("{slash_key}",function(...) {body} end)')

            hdr_locals = ["local _R=_P.r"] + ["local " + HELPER_DECLS[k] for k in ("_A", "_B", "_BT", "_PS", "_SM", "_SU", "_SC", "_RM", "_RT", "_RS", "_RC", "_RD", "_RB", "_RU") if k in pack_helpers]
            pack_header = f'local _P=require("packs.init") {" ".join(hdr_locals)}'
            full_pack_txt = pack_header + "\n" + "\n".join(entries_out) + "\n"
            (packs_dir / f"{pname}.lua").write_bytes(full_pack_txt.encode("utf-8", errors="surrogateescape"))

    (packs_dir / "init.lua").write_text(
        build_packs_init_lua(shared_shard_names, domain_to_packs),
        encoding="utf-8",
    )

    # --- Emit Updated `core/tm_aliases_*.lua` & Standalone Physical Files ---
    def render_alias_value(val: str | dict) -> str:
        if isinstance(val, str):
            return f'"{val}"'
        parts = [f'"{val["base"]}"']
        if val["parent"] is not None:
            parts.append(f'p="{val["parent"]}"')
        if val["gp"]:
            parts.append("gp=true")
        if val["stmts"]:
            s_items = []
            for var, kind, vlit in val["stmts"]:
                if kind == "REQ":
                    s_items.append(f'"{var}",1,{vlit}')
                elif kind == "INS":
                    s_items.append(f'"{var}",2,{vlit}')
                elif kind == "TBL":
                    s_items.append(f'"{var}",3,0')
                elif vlit == "nil":
                    s_items.append(f'"{var}",0,0')
                else:
                    s_items.append(f'"{var}",4,{vlit}')
            parts.append("s={" + ",".join(s_items) + "}")
        return "{" + ",".join(parts) + "}"

    def build_merged_alias_file(orig_filename: str, pred_fn) -> tuple[str, int, int]:
        orig_txt = (SRC_ROOT / "core" / orig_filename).read_text(encoding="utf-8")
        existing = re.findall(r'\["([^"]+)"\]\s*=\s*"([^"]+)"', orig_txt)
        merged: dict[str, str | dict] = {}
        pruned_wave1 = 0
        for tm_k, base_k in existing:
            if (base_k + ".lua") in dead_830:
                pruned_wave1 += 1
                continue
            merged[tm_k] = base_k
        for tm_k, spec in new_tm_aliases.items():
            if pred_fn(tm_k):
                merged[tm_k] = spec
        lines = ["return {"]
        for tm_k in sorted(merged.keys()):
            lines.append(f'["{tm_k}"]={render_alias_value(merged[tm_k])},')
        lines.append("}")
        return "\n".join(lines) + "\n", len(merged), pruned_wave1

    alias_mod_src, cnt_mod, pr_mod = build_merged_alias_file(
        "tm_aliases_modules.lua",
        lambda k: k.startswith("game/game_TM/modules_TM/"),
    )
    alias_sd_src, cnt_sd, pr_sd = build_merged_alias_file(
        "tm_aliases_struct_data.lua",
        lambda k: k.startswith(("game/game_TM/struct_TM/", "game/game_TM/gamedata_TM/", "game/game_TM/dbReader_TM/")),
    )
    alias_ui_src, cnt_ui, pr_ui = build_merged_alias_file(
        "tm_aliases_ui.lua",
        lambda k: k.startswith("game/game_TM/ui_TM/"),
    )
    print(
        f"[TMContext Aliases] Total active aliases={cnt_mod + cnt_sd + cnt_ui:,} "
        f"(modules={cnt_mod}, struct_data={cnt_sd}, ui={cnt_ui}; pruned {pr_mod + pr_sd + pr_ui} dead Wave-1 targets)"
    )

    orig_bootstrap = (SRC_ROOT / "bootstrap/Bootstrap.lua").read_text(encoding="utf-8")
    patched_bootstrap = orig_bootstrap.replace(
        "function Bootstrap.setupSearchPaths(opts)",
        "local installRegistryPreloads\nfunction Bootstrap.setupSearchPaths(opts)",
    ).replace(
        """local function installRegistryPreloads()
  pcall(require, "bootstrap.BootstrapConfig")""",
        """installRegistryPreloads = function()
  pcall(require, "bootstrap.BootstrapConfig")
  pcall(function()
    local ok, pk = pcall(require, "packs.init")
    if not ok or type(pk) ~= "table" then ok, pk = pcall(require, "scripts.packs.init") end
    if ok and type(pk) == "table" and type(pk.installAll) == "function" then pk.installAll() end
  end)""",
    )
    patched_bootstrap = patched_bootstrap.replace(
        '  g.pathsInitialized = true\n  print(string.format("writePath%s", tostring(g.writablePath)))\nend',
        '  g.pathsInitialized = true\n  installRegistryPreloads()\n  print(string.format("writePath%s", tostring(g.writablePath)))\nend',
    )
    patched_bootstrap = patched_bootstrap.replace(
        '["__KESTREL_BOOTSTRAP_CONFIG__"] = true,',
        '["__KESTREL_BOOTSTRAP_CONFIG__"] = true, ["__KESTREL_PACKS_CACHE__"] = true,',
    )

    assert "packs.init" in patched_bootstrap, "packs.init injection failed!"
    upgraded_tm_ctx = build_upgraded_tm_context_lua()

    for rel in sorted(standalone_files):
        out_p = DST_ROOT / rel
        out_p.parent.mkdir(parents=True, exist_ok=True)
        if rel == "core/TMContext.lua":
            toks = tokenize_lua(upgraded_tm_ctx)
            out_p.write_bytes(render_tokens(toks).encode("utf-8", errors="surrogateescape"))
        elif rel == "core/tm_aliases_modules.lua":
            out_p.write_text(alias_mod_src, encoding="utf-8")
        elif rel == "core/tm_aliases_struct_data.lua":
            out_p.write_text(alias_sd_src, encoding="utf-8")
        elif rel == "core/tm_aliases_ui.lua":
            out_p.write_text(alias_ui_src, encoding="utf-8")
        elif rel == "bootstrap/Bootstrap.lua":
            toks = tokenize_lua(patched_bootstrap)
            out_p.write_bytes(render_tokens(toks).encode("utf-8", errors="surrogateescape"))
        elif rel == "game/manager/DatabaseManager.lua":
            raw_dm = (SRC_ROOT / rel).read_text(encoding="utf-8", errors="surrogateescape")
            toks_dm = tokenize_lua(raw_dm)
            out_p.write_bytes(render_tokens(toks_dm, compact_short_blocks=False).encode("utf-8", errors="surrogateescape"))
        else:
            out_p.write_bytes(analyzed[rel]["clean_src"].encode("utf-8", errors="surrogateescape"))

    for p in SRC_ROOT.rglob("*"):
        if ".git" in p.parts or not p.is_file() or p.suffix == ".lua":
            continue
        rel_other = p.relative_to(SRC_ROOT)
        dst_other = DST_ROOT / rel_other
        dst_other.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, dst_other)

    final_lua_files = sorted(str(p.relative_to(DST_ROOT)).replace("\\", "/") for p in DST_ROOT.rglob("*.lua"))
    final_files = len(final_lua_files)
    final_lines = 0
    final_bytes = 0
    for rel in final_lua_files:
        raw = (DST_ROOT / rel).read_bytes()
        final_lines += len(raw.splitlines())
        final_bytes += len(raw)

    elapsed = time.time() - t0
    metrics = {
        "baseline": {
            "files": baseline_files,
            "lines": baseline_lines,
            "bytes": baseline_bytes,
        },
        "transformed": {
            "files": final_files,
            "lines": final_lines,
            "bytes": final_bytes,
            "standalone_files": len(standalone_files),
            "pack_files": len(emitted_pack_names) + len(shared_shard_names) + 1,
            "shared_method_shards": len(shared_shard_names),
            "domain_pack_files": len(emitted_pack_names),
        },
        "reductions": {
            "files_deleted": baseline_files - final_files,
            "files_deleted_pct": round(100.0 * (baseline_files - final_files) / baseline_files, 2),
            "lines_deleted": baseline_lines - final_lines,
            "lines_deleted_pct": round(100.0 * (baseline_lines - final_lines) / baseline_lines, 2),
            "bytes_deleted": baseline_bytes - final_bytes,
            "bytes_deleted_pct": round(100.0 * (baseline_bytes - final_bytes) / baseline_bytes, 2),
        },
        "stages": {
            "stage1_pruned_dead_files": len(dead_830),
            "stage1_kept_live_modules": len(kept_7559),
            "stage2a_new_tm_aliases": len(aliased_tm_files),
            "stage2a_exact_modpath_tm_aliases": stage2a_exact_cnt,
            "stage2a_gproxy_tm_aliases": stage2a_gproxy_cnt,
            "stage2a_total_active_tm_aliases": cnt_mod + cnt_sd + cnt_ui,
            "stage2a_pruned_dead_wave1_aliases": pr_mod + pr_sd + pr_ui,
            "stage2a_non_tm_module_clones": len(non_tm_clone_map),
            "stage2b_shared_method_prototypes": len(shared_pool_entries),
            "stage2b_eliminated_duplicate_methods": eliminated_methods_cnt,
            "stage3_packed_modules": len(packable_files),
            "luajit_bc_verified_alpha_files": alpha_ok_cnt,
        },
        "build_seconds": round(elapsed, 2),
    }
    (OUT_DIR / "metrics.json").write_text(json.dumps(metrics, indent=2), encoding="utf-8")

    print("\n=== TRANSFORMATION SUMMARY ===")
    print(f"  Files : {baseline_files:,} -> {final_files:,} (-{metrics['reductions']['files_deleted']:,}, -{metrics['reductions']['files_deleted_pct']}%)")
    print(f"  Lines : {baseline_lines:,} -> {final_lines:,} (-{metrics['reductions']['lines_deleted']:,}, -{metrics['reductions']['lines_deleted_pct']}%)")
    print(f"  Bytes : {baseline_bytes:,} -> {final_bytes:,} (-{metrics['reductions']['bytes_deleted']:,}, -{metrics['reductions']['bytes_deleted_pct']}%)")
    print(f"  Time  : {elapsed:.2f}s")


if __name__ == "__main__":
    main()
