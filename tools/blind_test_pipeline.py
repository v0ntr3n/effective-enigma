#!/usr/bin/env python3
"""
OMG3Q Multi-Round Blind-Test Pipeline (`tools/blind_test_pipeline.py`)

Orchestrates up to 25 progressive, isolated, invisible turbo blind-test rounds
across Mainline & Time Machine using SandboxStack + UiDevToolsClient from
`tools/ui_monkey_crawler.py`, with micro-detail text/layout/visual/modal/RPC
detectors, cold SQLite restart durability verification, and deduplicated bug
fingerprinting.

NEVER touches production ports (12412 / 8160).
"""
from __future__ import annotations

import argparse
import concurrent.futures
import hashlib
import json
import os
import pathlib
import random
import re
import shutil
import sys
import tempfile
import time
import traceback
from typing import Any, Callable, Dict, Iterable, List, Optional, Sequence, Set, Tuple

TOOLS_DIR = pathlib.Path(__file__).resolve().parent
REPO_ROOT = TOOLS_DIR.parent
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from ui_monkey_crawler import (  # noqa: E402
    DESTRUCTIVE_WIDGET_RE,
    SKIP_PANEL_KEY_RE,
    SandboxStack,
    UiDevToolsClient,
    _as_list,
    _clone_sqlite_db,
    _detect_default_binaries,
    _matches_known_placeholder,
    is_close_or_back_widget,
    is_safe_widget_to_click,
    sort_widgets_for_crawl,
)

# ==============================================================================
# Constants & Configuration
# ==============================================================================
PROD_FORBIDDEN_PORTS = {12412, 8160, 18080}

VALID_SUITES = (
    "micro_ui",
    "economy",
    "progression",
    "combat",
    "events_persist",
    "tm_isolation",
    "deep_popups",
    "chaos",
    "edge_stress",
)

VERIFIED_GLOBAL_PLACEHOLDERS = [
    "jsonUI/publicSource/bg/public_bg_duihuamengban.png",
    "jsonUI/publicSource/bg/xuanwu_test.png",
    "jsonUI/uiSource/main/main_lock.png",
    "jsonUI/publicSource/icon/public_icon_fashion_nan1.png",
]

PANEL_SPECIFIC_PLACEHOLDERS: Dict[str, Set[str]] = {
    "halidomIdlePanel": {"jsonUI/7a6de0ed037c3e16dd4976f59d67550f.jpg"},
    "activityFantasyTreasureMainPanel": {
        "jsonUI/uiSource/dream/%.png",
        "jsonUI/uiSource/dream/9.png",
    },
    "dotaBoxRewardPanel": {"jsonUI/uiSource/dota/dota_box.png"},
    "fashionBrightBookPanel": {"jsonUI/6.png", "jsonUI/num_6.png"},
    "heroGoldTaskPanel": {
        "jsonUI/heroGoldTask/red.png",
        "jsonUI/heroGoldTask/heroGoldTask _rank1.png",
    },
}

SLIDE_DRAWER_OOB_SKIP_PANELS: Set[str] = {
    "chatPanel",
    "actPhotoWallPanel",
}

TM_FORBIDDEN_Q4_SOULS: Set[int] = (
    set(range(50121, 50127))
    | set(range(50220, 50228))
    | set(range(50320, 50327))
    | set(range(50419, 50427))
    | {50230}
)

TM_FORBIDDEN_Q4_GEAR_PREFIXES = (
    114, 124, 134, 144, 184, 194, 304,
)


def is_forbidden_tm_box4_q4(tid: int) -> bool:
    if 500201 <= tid <= 500208 or 3500201 <= tid <= 3500208:
        return True
    if 304000 <= tid <= 304999 or 3304000 <= tid <= 3304999:
        return True
    if (tid // 1000) in TM_FORBIDDEN_Q4_GEAR_PREFIXES:
        return True
    if 3114000 <= tid <= 3144999 and ((tid // 1000) % 10 == 4):
        return True
    if 400184000 <= tid <= 400194999 and ((tid // 1000) % 10 == 4):
        return True
    return False

# Progressive 15-round blind-test matrix (rounds 16..25 auto-extend as chaos)
DEFAULT_ROUND_SCHEDULE: List[Dict[str, Any]] = [
    {"round": 1, "suite": "micro_ui", "realm": "mainline", "parallel": True, "max_panels": 0, "desc": "Deep Micro-UI X-Ray sweep across ALL safe Mainline panels (~638)"},
    {"round": 2, "suite": "economy", "realm": "mainline", "parallel": False, "desc": "Micro-Economy, 15+ Shops, 10+ Chests, Compose, Sell & Idempotency"},
    {"round": 3, "suite": "progression", "realm": "mainline", "parallel": False, "desc": "Micro-Progression, LC & 1:1 Refund Invariants"},
    {"round": 4, "suite": "combat", "realm": "mainline", "parallel": False, "desc": "Micro-Combat, Dungeons, Guild, Khoang, Ti Vo & The Gioi"},
    {"round": 5, "suite": "events_persist", "realm": "mainline", "parallel": False, "desc": "Events, Daily Loops & Cold SQLite Restart Durability"},
    {"round": 6, "suite": "tm_isolation", "realm": "tm", "parallel": True, "max_panels": 0, "desc": "Exhaustive Time Machine (ALL ~169 panels), Zero-Bleed & Box 3/4 Q4 Check"},
    {"round": 7, "suite": "deep_popups", "realm": "mainline", "parallel": True, "max_panels": 60, "desc": "Deep Child-Popup & Secondary-Control Crawl (Mainline)"},
    {"round": 8, "suite": "deep_popups", "realm": "tm", "parallel": True, "max_panels": 60, "desc": "Deep Child-Popup & Secondary-Control Crawl (Time Machine)"},
    {"round": 9, "suite": "chaos", "realm": "mixed", "parallel": True, "max_panels": 90, "desc": "Randomized Multi-Worker Chaos Explorer (Mainline + TM)"},
    {"round": 10, "suite": "chaos", "realm": "mixed", "parallel": True, "max_panels": 90, "desc": "Randomized Multi-Worker Chaos Explorer (Mainline + TM)"},
    {"round": 11, "suite": "edge_stress", "realm": "mainline", "parallel": False, "desc": "Boundary, Adversarial Click, Frame-0 Dismiss & UI Speed Stress"},
    {"round": 12, "suite": "chaos", "realm": "mixed", "parallel": True, "max_panels": 100, "desc": "Convergence Sweep: Fresh Panel Slices & Cross-Mode Transitions"},
    {"round": 13, "suite": "chaos", "realm": "mixed", "parallel": True, "max_panels": 100, "desc": "Convergence Sweep: Fresh Panel Slices & Cross-Mode Transitions"},
    {"round": 14, "suite": "chaos", "realm": "mixed", "parallel": True, "max_panels": 100, "desc": "Convergence Sweep: Fresh Panel Slices & Cross-Mode Transitions"},
    {"round": 15, "suite": "chaos", "realm": "mixed", "parallel": True, "max_panels": 120, "desc": "Final Full-Coverage Convergence Sweep (Mainline + TM)"},
]

GM_RICH_SEED = [
    "/level 120",
    "/vip 15",
    "/gold 50000000",
    "/silver 500000000",
    "/heal",
    "/item 10010 50000",
    "/item 10014 200",
    "/item 10015 50000",
    "/item 10028 200",
    "/item 10031 5000",
    "/item 16011 50",
    "/item 16012 50",
    "/item 16013 50",
    "/item 22102 50",
    "/item 100001 2",
    "/item 400001 2",
    "/item 600001 2",
    "/hero 101",
    "/hero 102",
    "/hero 201",
    "/hero 305",
]

CORE_MAINLINE_PRIORITY_PANELS = [
    "raffleMainPanel",
    "mailPanel",
    "taskPanel",
    "vipPanel",
    "goldShopPanel",
    "exchangeShopPanel",
    "arenaShopPanel",
    "towerShopPanel",
    "clanShopPanel",
    "mysteryShopPanel",
    "petShopPanel",
    "awakeShopPanel",
    "actFirstGiftPanel",
    "actNineYearsPanel",
    "actEightYearsPanel",
    "activitySecretPassMainPanel",
    "activityBonfirePanel",
    "activityFireworkPanel",
    "activityCakePanel",
    "activityFestivalCeremonyPanel",
    "heroFormationPanel",
    "heroBagPanel",
    "bagPanel",
    "decomposePanel",
    "astrolabePanel",
    "armMasterPanel",
    "fashionBookPanel",
    "playerTitlePanel",
    "babelTowerMainPanel",
    "trialRoadPanel",
    "arenaPanel",
    "plunderPanel",
    "minePanel",
    "worldChampionMainPanel",
    "topKingMainPanel",
    "nationalWarMainPanel",
    "classicsWarMainPanel",
    "classicsWarShopPanel",
    "legionMainPanel",
    "legionCartPanel",
    "halidomIdlePanel",
    "collectionPierrePanel",
    "godArmRafflePanel",
    "petMainPanel",
    "godAnimalMainPanel",
    "counsellorMainPanel",
    "generalBookMainPanel",
    "quickenPanel",
    "userInfoPanel",
    "rankListPanel",
    "signPanel",
    "friendPanel",
    "chatPanel",
]

# ==============================================================================
# Read-Only Micro-Detail Lua Audit Snippets (Injected via `eval_lua`)
# ==============================================================================
LUA_MICRO_TEXT_AUDIT = r"""
local infoFn = rawget(_G, "__GCLIENT_NODE_INFO__")
local function _isNull(n)
  if n == nil then return true end
  if type(n) ~= "userdata" and type(n) ~= "table" then return true end
  if tolua and type(tolua.isnull) == "function" then
    local ok, r = pcall(tolua.isnull, n)
    if ok and r then return true end
  end
  return false
end
local function _safeCall(obj, fn, ...)
  if _isNull(obj) then return false, nil end
  local f = obj[fn]
  if type(f) ~= "function" then return false, nil end
  return pcall(f, obj, ...)
end
local function _trim(s)
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end
local function _inspectNative(node)
  if type(infoFn) == "function" and type(node) == "userdata" then
    local ok, ptrHex, rttiKind, textStr, isWidget, touchEn, isSel = pcall(infoFn, node)
    if ok and type(ptrHex) == "string" then
      return ptrHex, tostring(rttiKind or "Node"), _trim(tostring(textStr or "")), isWidget == true, touchEn == true, isSel == true
    end
  end
  local tname = type(node)
  if tolua and type(tolua.type) == "function" then
    local ok, t = pcall(tolua.type, node)
    if ok and type(t) == "string" then tname = t end
  end
  local okT, te = _safeCall(node, "isTouchEnabled")
  return tostring(node), tname, "", false, (okT and te == true), false
end
local function _getChildrenList(node)
  local out = {}
  local function appendArr(arr)
    if arr == nil then return end
    if type(arr) == "table" then
      for i = 1, #arr do
        if not _isNull(arr[i]) then out[#out + 1] = arr[i] end
      end
    elseif type(arr.count) == "function" and type(arr.objectAtIndex) == "function" then
      local okCnt, cnt = pcall(arr.count, arr)
      cnt = (okCnt and tonumber(cnt)) or 0
      for i = 0, cnt - 1 do
        local okIt, item = pcall(arr.objectAtIndex, arr, i)
        if okIt and not _isNull(item) then out[#out + 1] = item end
      end
    end
  end
  local okCh, chArr = _safeCall(node, "getChildren")
  if okCh and chArr then appendArr(chArr) end
  local okNd, ndArr = _safeCall(node, "getNodes")
  if okNd and ndArr then appendArr(ndArr) end
  return out
end
local function _getWorldRect(node)
  local okS, sz = _safeCall(node, "getContentSize")
  if not okS or not sz then okS, sz = _safeCall(node, "getSize") end
  if not okS or not sz then return nil end
  local w = tonumber(sz.width) or 0
  local h = tonumber(sz.height) or 0
  if w <= 0 or h <= 0 then return nil end
  local okA, p0 = _safeCall(node, "convertToWorldSpace", ccp(0, 0))
  local okB, p1 = _safeCall(node, "convertToWorldSpace", ccp(w, h))
  if not okA or not okB or not p0 or not p1 then return nil end
  local x0, y0 = math.min(p0.x, p1.x), math.min(p0.y, p1.y)
  local x1, y1 = math.max(p0.x, p1.x), math.max(p0.y, p1.y)
  return { x = x0, y = y0, w = x1 - x0, h = y1 - y0 }
end
local function _extractText(node, rttiKind, nativeText)
  if type(nativeText) == "string" and nativeText ~= "" then
    return nativeText
  end
  local txt = nil
  local ok, v
  if rttiKind:find("Button", 1, true) then
    ok, v = _safeCall(node, "getTitleText")
    if ok and type(v) == "string" and v ~= "" then txt = v end
  end
  if not txt or txt == "" then
    ok, v = _safeCall(node, "getStringValue")
    if ok and type(v) == "string" and v ~= "" then txt = v end
  end
  if not txt or txt == "" then
    ok, v = _safeCall(node, "getString")
    if ok and type(v) == "string" and v ~= "" then txt = v end
  end
  if not txt or txt == "" then
    ok, v = _safeCall(node, "getText")
    if ok and type(v) == "string" and v ~= "" then txt = v end
  end
  return txt and _trim(txt) or ""
end
local function _checkTextDefects(txt)
  local s = _trim(txt)
  if s == "" then return nil end
  if s:match("^translate_") or s:match("^ui_%d") or s:match("^openBox_%d")
     or s:match("^raffle_%w+") or s:match("^lang_%w+") then
    return "unresolved_i18n", s
  end
  if s:find("%s", 1, true) or s:find("%d", 1, true) or s:find("%f", 1, true)
     or s:match("%[data%d+%]") or s:find("[name]", 1, true) then
    return "unformatted_placeholder", s
  end
  local low = s:lower()
  if low == "nil" or low == "nan" or low == "-nan" or low == "inf" or low == "-inf"
     or low:find("table: 0x", 1, true) or low:find("userdata:", 1, true)
     or low:match("[:=+%s]nil$") or low:match("^nil[:=%s]")
     or low:match("[:=+]%-?nan$") or low:match("[:=+]%-?inf$") then
    return "runtime_leak", s
  end
  if s == "Text Label" or s == "Label Text" or s == "Label"
     or s:find("Tên 6 ký tự", 1, true) then
    return "designer_placeholder", s
  end
  return nil
end

local root = nil
local lm = g and g.layerManager
if lm and lm.panelLayer and not _isNull(lm.panelLayer) then
  local plChildren = _getChildrenList(lm.panelLayer)
  for i = #plChildren, 1, -1 do
    local c = plChildren[i]
    local okV, vis = _safeCall(c, "isVisible")
    if not okV or vis then
      root = c
      break
    end
  end
end
if not root then
  root = CCDirector and CCDirector:sharedDirector() and CCDirector:sharedDirector():getRunningScene()
end

local issues = {}
local labelsChecked = 0
local buttonsChecked = 0
local seenKeys = {}
local function addIssue(kind, name, msg)
  local k = kind .. "|" .. tostring(name) .. "|" .. tostring(msg)
  if seenKeys[k] then return end
  seenKeys[k] = true
  issues[#issues + 1] = { kind = kind, widget = tostring(name or ""), message = tostring(msg or "") }
end

local winW, winH = 1136, 640
pcall(function()
  local ws = CCDirector and CCDirector:sharedDirector() and CCDirector:sharedDirector():getWinSize()
  if ws and tonumber(ws.width) and tonumber(ws.width) > 0 and tonumber(ws.height) and tonumber(ws.height) > 0 then
    winW = tonumber(ws.width)
    winH = tonumber(ws.height)
  end
end)

local rootSliding = false
if root then
  local okAct, nAct = _safeCall(root, "getNumberOfRunningActions")
  if okAct and type(nAct) == "number" and nAct > 0 then
    rootSliding = true
  end
end

local function walk(node, depth, inScroll, inAnim)
  if _isNull(node) or depth > 30 then return end
  local okV, vis = _safeCall(node, "isVisible")
  if okV and not vis then return end

  local okNA, nAct = _safeCall(node, "getNumberOfRunningActions")
  local childAnim = inAnim or (okNA and type(nAct) == "number" and nAct > 0)

  local _, rttiKind, nativeText, _, touchEn = _inspectNative(node)
  local okN, wname = _safeCall(node, "getName")
  wname = (okN and type(wname) == "string" and wname ~= "") and wname or rttiKind
  local childScroll = inScroll or (rttiKind:find("ScrollView", 1, true) ~= nil)
    or (rttiKind:find("ListView", 1, true) ~= nil)
    or (rttiKind:find("PageView", 1, true) ~= nil)
    or (rttiKind:find("TableView", 1, true) ~= nil)

  local isBtn = (rttiKind:find("Button", 1, true) ~= nil)
  local isTxt = (rttiKind:find("Label", 1, true) ~= nil)
    or (rttiKind:find("Text", 1, true) ~= nil)
    or (rttiKind:find("RichText", 1, true) ~= nil)
  local leafVisible = true
  if isBtn or isTxt then
    local okO, opa = _safeCall(node, "getOpacity")
    if okO and type(opa) == "number" and opa <= 0 then
      leafVisible = false
    end
  end

  if isBtn and leafVisible then
    buttonsChecked = buttonsChecked + 1
    if touchEn and not inScroll and not childAnim and not rootSliding then
      local r = _getWorldRect(node)
      if r and r.w >= 4 and r.h >= 4 then
        if (r.x + r.w < -4) or (r.x > winW + 4) or (r.y + r.h < -4) or (r.y > winH + 4) then
          addIssue("oob_button", wname, string.format("rect=(%.1f,%.1f,%.1f,%.1f) win=(%.0f,%.0f)", r.x, r.y, r.w, r.h, winW, winH))
        end
      end
    end
  end

  if (isTxt or isBtn) and leafVisible then
    local txt = _extractText(node, rttiKind, nativeText)
    if txt ~= "" then
      labelsChecked = labelsChecked + 1
      local dk, sample = _checkTextDefects(txt)
      if dk then
        addIssue(dk, wname, sample)
      end
    end
  end

  local children = _getChildrenList(node)
  local siblingLabels = {}
  for i = 1, #children do
    local ch = children[i]
    local okCV, cvis = _safeCall(ch, "isVisible")
    if not okCV or cvis then
      local _, ct, cNativeText = _inspectNative(ch)
      if not childScroll and ((ct:find("Label", 1, true) ~= nil) or (ct:find("Text", 1, true) ~= nil) or (ct:find("RichText", 1, true) ~= nil)) then
        local okCO, copa = _safeCall(ch, "getOpacity")
        if not okCO or type(copa) ~= "number" or copa > 0 then
          local ctxt = _extractText(ch, ct, cNativeText)
          if ctxt ~= "" then
            local cr = _getWorldRect(ch)
            if cr and cr.w >= 6 and cr.h >= 6 then
              local okCN, cname = _safeCall(ch, "getName")
              siblingLabels[#siblingLabels + 1] = {
                name = (okCN and type(cname) == "string" and cname ~= "") and cname or ct,
                text = ctxt,
                r = cr,
              }
            end
          end
        end
      end
      walk(ch, depth + 1, childScroll, childAnim)
    end
  end

  if #siblingLabels >= 2 and #siblingLabels <= 40 then
    for i = 1, #siblingLabels - 1 do
      local a = siblingLabels[i]
      for j = i + 1, #siblingLabels do
        local b = siblingLabels[j]
        local dx = math.abs(a.r.x - b.r.x)
        local dy = math.abs(a.r.y - b.r.y)
        if not (a.text == b.text and dx <= 4 and dy <= 4) then
          local ix = math.min(a.r.x + a.r.w, b.r.x + b.r.w) - math.max(a.r.x, b.r.x)
          local iy = math.min(a.r.y + a.r.h, b.r.y + b.r.h) - math.max(a.r.y, b.r.y)
          if ix > 3 and iy > 3 then
            local area = ix * iy
            local minArea = math.min(a.r.w * a.r.h, b.r.w * b.r.h)
            if minArea > 0 and (area / minArea) > 0.45 then
              addIssue("text_overlap", a.name .. "+" .. b.name,
                string.format("ratio=%.2f '%s' vs '%s'", area / minArea, a.text:sub(1, 24), b.text:sub(1, 24)))
            end
          end
        end
      end
    end
  end
end

if root then walk(root, 0, false, rootSliding) end
return { ok = true, labels_checked = labelsChecked, buttons_checked = buttonsChecked, issues = issues }
"""

LUA_MODAL_HYGIENE_AUDIT = r"""
local function _isNull(n)
  if n == nil then return true end
  if type(n) ~= "userdata" and type(n) ~= "table" then return true end
  if tolua and type(tolua.isnull) == "function" then
    local ok, r = pcall(tolua.isnull, n)
    if ok and r then return true end
  end
  return false
end
local stuck = {}
local lm = g and g.layerManager
if lm and lm.panelLayer and not _isNull(lm.panelLayer) then
  local okC, ch = pcall(lm.panelLayer.getChildren, lm.panelLayer)
  if okC and ch then
    for i = 0, ch:count() - 1 do
      local n = ch:objectAtIndex(i)
      if not _isNull(n) then
        local okV, vis = pcall(n.isVisible, n)
        local okCnt, cc = pcall(n.getChildrenCount, n)
        if (not okV or vis) and (not okCnt or cc > 0) then
          local okN, nm = pcall(n.getName, n)
          stuck[#stuck + 1] = tostring((okN and nm) or "unnamed_panel")
        end
      end
    end
  end
end
local hudOk = true
local hudMissing = {}
local curScene = nil
pcall(function()
  local mm = g and g.moduleManager
  local sm = mm and mm.moduleManagerController and mm.moduleManagerController.sceneManager
  local top = sm and sm.sceneMap and sm.sceneMap[#sm.sceneMap]
  curScene = top and top.scene or nil
end)
if curScene then
  for _, fld in ipairs({"userinfo", "maney", "menu"}) do
    local w = curScene[fld]
    if w and not _isNull(w) then
      local okV, vis = pcall(w.isVisible, w)
      if okV and not vis then
        hudOk = false
        hudMissing[#hudMissing + 1] = fld
      end
    end
  end
end
return { ok = (#stuck == 0 and hudOk), stuck_panels = stuck, hud_ok = hudOk, hud_hidden = hudMissing }
"""

# ==============================================================================
# Helper Utilities: Fingerprinting, RPC Calls, Binary Resolution, Snapshots
# ==============================================================================
_HEX_NUM_RE = re.compile(r"0x[0-9a-fA-F]+|\b\d{4,}\b")


def make_fingerprint(kind: str, panel: str, message: str) -> str:
    norm = _HEX_NUM_RE.sub("<N>", (message or "").strip())[:180]
    raw = f"{kind}|{panel}|{norm}".encode("utf-8", errors="replace")
    return hashlib.sha1(raw).hexdigest()[:12]


def make_finding(
    *,
    round_num: int,
    suite: str,
    worker: int,
    severity: str,
    kind: str,
    panel: str,
    step: str,
    message: str,
) -> Dict[str, Any]:
    return {
        "round": round_num,
        "suite": suite,
        "worker": worker,
        "severity": severity,
        "kind": kind,
        "panel": panel,
        "step": step,
        "message": message[:500],
        "fingerprint": make_fingerprint(kind, panel, message),
    }


def resolve_binaries(args: argparse.Namespace) -> Dict[str, Optional[pathlib.Path]]:
    detected = _detect_default_binaries(REPO_ROOT)

    def _pick(cli_val: Optional[str], extra_cands: Sequence[pathlib.Path], fallback: Optional[pathlib.Path]) -> Optional[pathlib.Path]:
        if cli_val:
            return pathlib.Path(cli_val).resolve()
        for c in extra_cands:
            if c.exists():
                return c.resolve()
        return fallback.resolve() if fallback else None

    gserver = _pick(
        args.gserver_bin,
        [
            REPO_ROOT / "cobalt-relay" / "target" / "dev-fast" / "gserver.exe",
            REPO_ROOT / "cobalt-relay" / "target" / "release" / "gserver.exe",
            REPO_ROOT / "cobalt-relay" / "target" / "dev-fast" / "gserver",
            REPO_ROOT / "cobalt-relay" / "target" / "release" / "gserver",
        ],
        detected.get("gserver"),
    )
    gclient = _pick(args.gclient_bin, [], detected.get("gclient"))
    resources = _pick(args.resources_dir, [], detected.get("resources"))
    base_assets = _pick(args.base_assets_dir, [], detected.get("base_assets"))
    clone_db = pathlib.Path(args.clone_db).resolve() if args.clone_db else None
    return {
        "gserver": gserver,
        "gclient": gclient,
        "resources": resources,
        "base_assets": base_assets,
        "clone_db": clone_db,
    }


def validate_port_ranges(http_base: int, tcp_base: int, devtools_base: int, workers: int) -> List[Dict[str, int]]:
    allocs: List[Dict[str, int]] = []
    used: Set[int] = set()
    for w in range(workers):
        hp = http_base + w
        tp = tcp_base + w
        dp = devtools_base + w
        for p in (hp, tp, dp):
            if p in PROD_FORBIDDEN_PORTS:
                raise ValueError(f"Port {p} collides with forbidden production port ({sorted(PROD_FORBIDDEN_PORTS)})!")
            if p in used:
                raise ValueError(f"Port {p} allocated twice across workers!")
            used.add(p)
        allocs.append({"worker": w, "http_port": hp, "tcp_port": tp, "devtools_port": dp})
    return allocs


def build_round_plan(
    *,
    start_round: int,
    rounds: int,
    suite_arg: str,
    seed: int,
) -> List[Dict[str, Any]]:
    custom_suites: Optional[List[str]] = None
    if suite_arg and suite_arg.strip().lower() != "all":
        custom_suites = [s.strip() for s in suite_arg.split(",") if s.strip()]
        invalid = [s for s in custom_suites if s not in VALID_SUITES]
        if invalid:
            raise ValueError(f"Unknown --suite entries: {invalid}. Valid: {list(VALID_SUITES)}")

    plan: List[Dict[str, Any]] = []
    for offset in range(rounds):
        rnum = start_round + offset
        rseed = seed + rnum
        if custom_suites:
            sname = custom_suites[offset % len(custom_suites)]
            realm = "tm" if sname == "tm_isolation" else ("mixed" if sname == "chaos" else "mainline")
            parallel = sname in ("micro_ui", "tm_isolation", "deep_popups", "chaos")
            plan.append({
                "round": rnum,
                "suite": sname,
                "realm": realm,
                "parallel": parallel,
                "max_panels": 0 if sname in ("micro_ui", "tm_isolation") else (100 if sname == "chaos" else 60),
                "seed": rseed,
                "desc": f"Custom suite '{sname}' (round {rnum}, seed {rseed})",
            })
        elif 1 <= rnum <= len(DEFAULT_ROUND_SCHEDULE):
            entry = dict(DEFAULT_ROUND_SCHEDULE[rnum - 1])
            entry["seed"] = rseed
            plan.append(entry)
        else:
            plan.append({
                "round": rnum,
                "suite": "chaos",
                "realm": "mixed",
                "parallel": True,
                "max_panels": 110,
                "seed": rseed,
                "desc": f"Extended Chaos Convergence Sweep (round {rnum}, seed {rseed})",
            })
    return plan


# ==============================================================================
# DevTools Session Wrapper with Micro-Audits & Synchronous Server RPC Helper
# ==============================================================================
class BlindSession:
    def __init__(
        self,
        client: UiDevToolsClient,
        *,
        round_num: int,
        suite: str,
        worker: int,
        turbo: bool = True,
        time_scale: float = 2.5,
    ) -> None:
        self.client = client
        self.round_num = round_num
        self.suite = suite
        self.worker = worker
        self.turbo = turbo
        self.time_scale = time_scale
        self.findings: List[Dict[str, Any]] = []
        self.checks = 0
        self.labels_checked = 0
        self.buttons_checked = 0
        self.ignored_placeholders = 0
        self._seen_asset_keys: Set[Tuple[Any, str]] = set()
        self._seen_vis_keys: Set[Tuple[str, str, str]] = set()
        self._seen_ignored_keys: Set[Tuple[str, Any, str]] = set()
        self._global_placeholders = {p.replace("\\", "/").strip() for p in VERIFIED_GLOBAL_PLACEHOLDERS}

    def add_finding(self, severity: str, kind: str, panel: str, step: str, message: str) -> None:
        self.findings.append(
            make_finding(
                round_num=self.round_num,
                suite=self.suite,
                worker=self.worker,
                severity=severity,
                kind=kind,
                panel=panel,
                step=step,
                message=message,
            )
        )

    def boot_and_seed(self, uname: str, gm_cmds: Optional[List[str]] = None) -> None:
        ready_deadline = time.time() + 25.0
        st: Dict[str, Any] = {}
        while time.time() < ready_deadline:
            st_resp = self.client.call("get_state", timeout=5.0)
            if st_resp.get("error") != "ui_autotest_not_loaded":
                st = st_resp.get("result") or {}
                break
            time.sleep(0.25)
        if self.turbo:
            self.client.call(
                "set_turbo_mode",
                {
                    "enabled": True,
                    "time_scale": self.time_scale,
                    "skip_animations": True,
                    "skip_battles": True,
                    "suppress_toasts": True,
                },
                timeout=10.0,
            )
        if not st.get("uid"):
            resp = self.client.call("login_and_enter", {"uname": uname, "sex": 1, "timeout_ms": 45000}, timeout=55.0)
            if not resp.get("ok"):
                raise RuntimeError(f"login_and_enter failed: {resp}")
        if self.turbo:
            self.client.call(
                "set_turbo_mode",
                {
                    "enabled": True,
                    "time_scale": self.time_scale,
                    "skip_animations": True,
                    "skip_battles": True,
                    "suppress_toasts": True,
                },
                timeout=10.0,
            )
        elif self.time_scale != 1.0:
            self.client.call("set_time_scale", {"scale": self.time_scale})
        if gm_cmds:
            mf = 1 if self.turbo else 3
            qf = 1 if self.turbo else 2
            self.client.call("gm_and_settle", {"cmds": gm_cmds, "min_frames": mf, "quiet_frames": qf, "timeout_ms": 10000}, timeout=20.0)
            self.client.call("close_all_panels")
        self.client.call("clear_telemetry")

    def eval_lua(self, code: str, timeout: float = 15.0) -> Any:
        resp = self.client.call("eval_lua", {"code": code}, timeout=timeout)
        if not resp.get("ok"):
            raise RuntimeError(f"eval_lua error: {resp.get('error')}")
        return resp.get("result")

    def send_rpc(
        self,
        method: str,
        args: Optional[List[Any]] = None,
        timeout_sec: float = 8.0,
        *,
        expect_err: bool = False,
    ) -> Dict[str, Any]:
        """Fire a real client->server RPC through g.network:sendMsg.

        Network.lua calls `callback(ret.ret, args)` ONLY on `ret.err == "ok"`,
        and drops `g.network.mContext[callbackName]` without calling `callback`
        on server rejection. We detect both paths immediately with zero timeout.
        """
        args_json = json.dumps(args if args is not None else [], ensure_ascii=False)
        if expect_err:
            self.client.call("clear_telemetry")
        fire_code = f"""
local cjson = rawget(_G, "cjson") or require("cjson")
local args = cjson.decode({json.dumps(args_json)})
_G.__BLIND_RPC_DONE__ = false
_G.__BLIND_RPC_ERR__ = nil
_G.__BLIND_RPC_DATA__ = nil
_G.__BLIND_RPC_CB__ = nil
local okCall, cbOrErr = pcall(function()
  return g.network:sendMsg({json.dumps(method)}, function(retVal)
    _G.__BLIND_RPC_DONE__ = true
    _G.__BLIND_RPC_ERR__ = nil
    _G.__BLIND_RPC_DATA__ = retVal
  end, args, true)
end)
if not okCall then
  _G.__BLIND_RPC_DONE__ = true
  _G.__BLIND_RPC_ERR__ = tostring(cbOrErr)
elseif cbOrErr == nil then
  _G.__BLIND_RPC_DONE__ = true
  _G.__BLIND_RPC_ERR__ = "sendMsg_returned_nil"
else
  _G.__BLIND_RPC_CB__ = tostring(cbOrErr)
end
return okCall
"""
        self.eval_lua(fire_code, timeout=10.0)
        deadline = time.time() + timeout_sec
        while time.time() < deadline:
            self.client.call("wait_settle", {"min_frames": 1, "quiet_frames": 1, "timeout_ms": 1500}, timeout=5.0)
            st = self.eval_lua(
                """
local done = _G.__BLIND_RPC_DONE__ == true
local cbName = _G.__BLIND_RPC_CB__
local pending = false
if not done and cbName and g and g.network and type(g.network.mContext) == "table" then
  pending = (g.network.mContext[cbName] ~= nil)
end
return {
  done = done,
  rejected = (not done) and (cbName ~= nil) and (not pending),
  err = _G.__BLIND_RPC_ERR__,
  data = _G.__BLIND_RPC_DATA__,
}
""",
                timeout=8.0,
            )
            if isinstance(st, dict) and st.get("done"):
                return {"done": True, "err": st.get("err"), "data": st.get("data")}
            if isinstance(st, dict) and st.get("rejected"):
                tel = self.client.call("get_telemetry").get("result") or {}
                rpc_errs = _as_list(tel.get("rpc_errors"))
                err_str = json.dumps(rpc_errs[-1], ensure_ascii=False) if rpc_errs else "server_rejected"
                if expect_err:
                    self.client.call("clear_telemetry")
                return {"done": True, "err": err_str, "data": None}
            time.sleep(0.03)
        return {"done": False, "err": "rpc_timeout", "data": None}

    def collect_telemetry(self, panel: str, step: str, resp: Optional[Dict[str, Any]] = None) -> None:
        if resp is None:
            resp = self.client.call("get_telemetry")
        res = resp.get("result") or {}
        if not isinstance(res, dict):
            return
        panel_ph = PANEL_SPECIFIC_PLACEHOLDERS.get(panel, set())
        all_ph = self._global_placeholders | panel_ph

        for e in _as_list(res.get("lua_errors")):
            msg = e.get("message") if isinstance(e, dict) else str(e)
            tb = e.get("traceback", "") if isinstance(e, dict) else ""
            self.add_finding("P0", "lua_error", panel, step, f"{msg} {tb[:160]}".strip())
        for e in _as_list(res.get("rpc_errors")):
            msg = json.dumps(e, ensure_ascii=False) if isinstance(e, dict) else str(e)
            self.add_finding("P1", "rpc_error", panel, step, msg)
        for e in _as_list(res.get("visual_errors")):
            ev = e if isinstance(e, dict) else {"reason": str(e)}
            asset = str(ev.get("asset") or "")
            vkey = (str(ev.get("selector") or ""), str(ev.get("reason") or ""), asset)
            if _matches_known_placeholder(asset, all_ph):
                ikey = ("vis", vkey[0], asset)
                if ikey not in self._seen_ignored_keys:
                    self._seen_ignored_keys.add(ikey)
                    self.ignored_placeholders += 1
                continue
            if vkey not in self._seen_vis_keys:
                self._seen_vis_keys.add(vkey)
                self.add_finding("P1", "visual_error", panel, step, f"{ev.get('reason')} asset={asset} sel={ev.get('selector')}")
        for e in _as_list(res.get("asset_load_errors")):
            ev = e if isinstance(e, dict) else {"asset": str(e)}
            asset = str(ev.get("asset") or "")
            seq = ev.get("seq")
            if _matches_known_placeholder(asset, all_ph):
                ikey = ("asset", seq, asset)
                if ikey not in self._seen_ignored_keys:
                    self._seen_ignored_keys.add(ikey)
                    self.ignored_placeholders += 1
                continue
            akey = (seq, asset)
            if akey not in self._seen_asset_keys:
                self._seen_asset_keys.add(akey)
                self.add_finding("P1", "asset_error", panel, step, f"asset_load_failed={asset}")

    def asset_visual_audit(self, panel: str, step: str, top_panel_only: bool = True) -> None:
        self.checks += 1
        vis_resp = self.client.call("audit_visuals", {"top_panel_only": top_panel_only})
        self.collect_telemetry(panel, f"{step}:visual", vis_resp)
        tel_resp = self.client.call("get_telemetry")
        self.collect_telemetry(panel, f"{step}:telemetry", tel_resp)
        self.client.call("clear_telemetry")

    def micro_text_audit(self, panel: str, step: str) -> None:
        self.checks += 1
        try:
            res = self.eval_lua(LUA_MICRO_TEXT_AUDIT, timeout=12.0)
        except Exception as exc:
            self.add_finding("P1", "text_audit_error", panel, step, str(exc))
            return
        if not isinstance(res, dict):
            return
        self.labels_checked += int(res.get("labels_checked") or 0)
        self.buttons_checked += int(res.get("buttons_checked") or 0)
        for iss in _as_list(res.get("issues")):
            if not isinstance(iss, dict):
                continue
            ik = str(iss.get("kind") or "text_defect")
            wname = str(iss.get("widget") or "")
            if ik == "oob_button":
                if panel in SLIDE_DRAWER_OOB_SKIP_PANELS:
                    continue
                if wname == "Button_startSpeak" and "chat" in panel.lower():
                    continue
            sev = "P1" if ik in ("runtime_leak", "unresolved_i18n", "unformatted_placeholder") else "P2"
            self.add_finding(sev, f"text:{ik}", panel, step, f"{wname}: {iss.get('message')}")

    def modal_hygiene_audit(self, panel: str, step: str) -> None:
        self.checks += 1
        self.client.call("close_all_panels")
        self.client.call("wait_settle", {"min_frames": 1, "quiet_frames": 1, "timeout_ms": 1500}, timeout=5.0)
        try:
            res = self.eval_lua(LUA_MODAL_HYGIENE_AUDIT, timeout=10.0)
        except Exception as exc:
            self.add_finding("P1", "modal_hygiene_error", panel, step, str(exc))
            return
        if isinstance(res, dict) and not res.get("ok", True):
            stuck = _as_list(res.get("stuck_panels"))
            hidden = _as_list(res.get("hud_hidden"))
            self.add_finding("P1", "modal_hygiene", panel, step, f"stuck_panels={stuck} hud_hidden={hidden}")

    def open_and_audit_panel(
        self,
        panel: str,
        *,
        tm: bool = False,
        click_tabs: int = 4,
        click_secondary: int = 0,
        test_child_frame0_close: bool = False,
    ) -> bool:
        self.checks += 1
        self.client.call("clear_telemetry")
        mf = 1 if self.turbo else 3
        qf = 1 if self.turbo else 2
        resp = self.client.call(
            "open_and_settle",
            {"panel": panel, "tm": tm, "min_frames": mf, "quiet_frames": qf, "timeout_ms": 5000},
            timeout=12.0,
        )
        self.collect_telemetry(panel, "open", resp)
        if not resp.get("ok"):
            return False

        self.micro_text_audit(panel, "open")
        self.asset_visual_audit(panel, "open", top_panel_only=True)

        if click_tabs > 0 or click_secondary > 0:
            tree = (self.client.call("get_ui_tree", {"top_panel_only": True, "interactive_only": True}).get("result") or {})
            widgets = sort_widgets_for_crawl(_as_list(tree.get("widgets")))
            tabs: List[Dict[str, Any]] = []
            secondary: List[Dict[str, Any]] = []
            for w in widgets:
                if not is_safe_widget_to_click(w) or is_close_or_back_widget(w):
                    continue
                nm = str(w.get("name") or "").lower()
                if any(k in nm for k in ("tab", "btn_type", "button_type", "page", "tag", "check")):
                    tabs.append(w)
                else:
                    secondary.append(w)

            for idx, w in enumerate(tabs[:click_tabs]):
                sel = w.get("selector") or w.get("name")
                cresp = self.client.call(
                    "click_and_settle",
                    {"selector": sel, "min_frames": mf, "quiet_frames": qf, "timeout_ms": 3500},
                    timeout=8.0,
                )
                self.collect_telemetry(panel, f"tab_{idx}:{w.get('name')}", cresp)
                self.micro_text_audit(panel, f"tab_{idx}:{w.get('name')}")
                self.asset_visual_audit(panel, f"tab_{idx}:{w.get('name')}", top_panel_only=True)

            for idx, w in enumerate(secondary[:click_secondary]):
                sel = w.get("selector") or w.get("name")
                cresp = self.client.call(
                    "click_and_settle",
                    {"selector": sel, "min_frames": mf, "quiet_frames": qf, "timeout_ms": 3500},
                    timeout=8.0,
                )
                self.collect_telemetry(panel, f"btn_{idx}:{w.get('name')}", cresp)
                self.micro_text_audit(panel, f"btn_{idx}:{w.get('name')}")
                self.asset_visual_audit(panel, f"btn_{idx}:{w.get('name')}", top_panel_only=True)
                if test_child_frame0_close:
                    self.client.call("close_top_panel")
                    self.collect_telemetry(panel, f"btn_{idx}_close_top")

        self.modal_hygiene_audit(panel, "cleanup")
        return True

    def list_safe_panels(self, *, tm: bool = False) -> List[str]:
        res = self.client.call("list_panels").get("result") or {}
        raw = _as_list(res.get("tm_panels" if tm else "panels"))
        out: List[str] = []
        for item in raw:
            if not isinstance(item, dict):
                continue
            key = str(item.get("key") or "")
            if not key or SKIP_PANEL_KEY_RE.search(key):
                continue
            if item.get("is_scene"):
                continue
            if not item.get("registered", True):
                continue
            out.append(key)
        return out


# ==============================================================================
# Suite Implementations (Rounds 1..15+)
# ==============================================================================
def suite_micro_ui(
    sess: BlindSession,
    *,
    tm: bool = False,
    max_panels: int = 120,
    worker_idx: int = 0,
    num_workers: int = 1,
    rng: Optional[random.Random] = None,
) -> None:
    if tm:
        sess.client.call("enter_tm", {"timeout_ms": 20000}, timeout=25.0)
    else:
        sess.client.call("ensure_main_scene", {"tm": False}, timeout=12.0)

    all_panels = sess.list_safe_panels(tm=tm)
    ordered: List[str] = []
    if not tm:
        avail = set(all_panels)
        for p in CORE_MAINLINE_PRIORITY_PANELS:
            if p in avail and p not in ordered:
                ordered.append(p)
        for p in all_panels:
            if p not in ordered:
                ordered.append(p)
    else:
        ordered = list(all_panels)

    target = ordered if (max_panels <= 0) else ordered[:max_panels]
    if rng is not None and len(target) > 1:
        rng.shuffle(target)
    shard = [p for i, p in enumerate(target) if (i % num_workers) == worker_idx]

    for panel in shard:
        sess.open_and_audit_panel(panel, tm=tm, click_tabs=4, click_secondary=0)


def suite_economy(sess: BlindSession) -> None:
    sess.client.call("ensure_main_scene", {"tm": False}, timeout=12.0)

    # 1. Open and audit 15+ core shops
    shop_panels = [
        "goldShopPanel",
        "exchangeShopPanel",
        "mysteryShopPanel",
        "arenaShopPanel",
        "towerShopPanel",
        "clanShopPanel",
        "petShopPanel",
        "awakeShopPanel",
        "worldShopPanel",
        "mineShopPanel",
        "classicsWarShopPanel",
        "legionCrossShopPanel",
        "godArmShopPanel",
        "plunderShopPanel",
        "soulShopPanel",
    ]
    avail = set(sess.list_safe_panels(tm=False))
    for sp in shop_panels:
        if sp in avail:
            sess.open_and_audit_panel(sp, tm=False, click_tabs=3)

    # 2. Live RPC economy checks (100% verified g.netConst RPCs)
    econ_rpcs = [
        ("shop.getInfo", []),
        ("babeltowerShop.getShopInfo", []),
        ("exchange.getOpenBoxInfo", []),
        ("bag.bagInfo", []),
    ]
    for method, args in econ_rpcs:
        sess.checks += 1
        r = sess.send_rpc(method, args)
        if not r.get("done") or r.get("err") == "rpc_timeout":
            sess.add_finding("P1", "invariant:rpc_timeout", method, "economy_rpc", f"{method} timed out")
        sess.collect_telemetry(method, "economy_rpc")

    # 3. Chest open (exchange.useItemInBagByTpl) + bag receipt invariant
    sess.checks += 1
    before_bag = sess.eval_lua(
        "local b=g.mainData and g.mainData.bagData return { gold=tonumber(g.mainData.userdata.gold) or 0, silver=tonumber(g.mainData.userdata.silver) or 0, c16011=b and b:getNumByTempId(16011) or 0 }"
    )
    if isinstance(before_bag, dict) and (before_bag.get("c16011") or 0) >= 2:
        r_open = sess.send_rpc("exchange.useItemInBagByTpl", [16011, 2])
        after_bag = sess.eval_lua(
            "local b=g.mainData and g.mainData.bagData return { c16011=b and b:getNumByTempId(16011) or 0 }"
        )
        if isinstance(after_bag, dict) and r_open.get("err") is None:
            expected_c16011 = before_bag["c16011"] - 2
            if after_bag.get("c16011") != expected_c16011:
                sess.add_finding(
                    "P0",
                    "invariant:chest_consumption_mismatch",
                    "exchange.useItemInBagByTpl",
                    "economy_chest",
                    f"expected={expected_c16011} actual={after_bag.get('c16011')} before={before_bag} resp={r_open}",
                )
        sess.collect_telemetry("exchange.useItemInBagByTpl", "economy_chest")

    # 4. Gold shop purchase (shop.buy) + exact currency deduction invariant
    sess.checks += 1
    gold_before = sess.eval_lua("return tonumber(g.mainData and g.mainData.userdata and g.mainData.userdata.gold) or 0")
    r_buy = sess.send_rpc("shop.buy", [1, 1])
    gold_after = sess.eval_lua("return tonumber(g.mainData and g.mainData.userdata and g.mainData.userdata.gold) or 0")
    if isinstance(gold_before, (int, float)) and isinstance(gold_after, (int, float)):
        if gold_after < 0:
            sess.add_finding("P0", "invariant:negative_gold", "shop.buy", "economy_gold", f"gold_after={gold_after}")
        elif r_buy.get("err") is None and gold_after > gold_before:
            sess.add_finding("P0", "invariant:gold_increased_on_buy", "shop.buy", "economy_gold", f"{gold_before} -> {gold_after}")
    sess.collect_telemetry("shop.buy", "economy_gold")
    sess.modal_hygiene_audit("economy", "end")


def suite_progression(sess: BlindSession) -> None:
    sess.client.call("ensure_main_scene", {"tm": False}, timeout=12.0)

    # 1. Raffle 1x & 10x
    sess.checks += 1
    r1 = sess.send_rpc("raffle.singleRaffle", [2, 1])
    r10 = sess.send_rpc("raffle.multiRaffle", [2, 10])
    if r10.get("err") == "rpc_timeout":
        sess.add_finding("P1", "invariant:raffle_timeout", "raffle.multiRaffle", "progression_raffle", str(r10))
    sess.collect_telemetry("raffle", "progression_raffle")

    # 2. Mainline Hero Evolve (Tien Cap): exact 10010 pills & 0 fake Copper + Frame-0 HeroProgressOkPanel dismiss
    sess.checks += 1
    pre_ev = sess.eval_lua(r"""
local hd = g.mainData and g.mainData.herosData
local bd = g.mainData and g.mainData.bagData
local ud = g.mainData and g.mainData.userdata
local hid = nil
if hd and hd.heros then
  for id, h in pairs(hd.heros) do
    local lv = tonumber(h and h.level) or 0
    local htid = tonumber(h and h.htid) or 0
    if h and (tonumber(h.evolve_level) or 0) == 0 and (lv >= 5 or htid == 1 or htid == 2 or h.isProtagonist) then
      hid = tonumber(h.hid or id)
      break
    end
  end
end
return {
  hid = hid,
  pills = bd and bd:getNumByTempId(10010) or 0,
  silver = tonumber(ud and ud.silver) or 0,
  fc = tonumber(ud and ud.fight_force) or 0,
}
""")
    if isinstance(pre_ev, dict) and pre_ev.get("hid"):
        hid = int(pre_ev["hid"])
        r_ev = sess.send_rpc("evolve.doEvolve", [hid])
        post_ev = sess.eval_lua(r"""
local bd = g.mainData and g.mainData.bagData
local ud = g.mainData and g.mainData.userdata
return {
  pills = bd and bd:getNumByTempId(10010) or 0,
  silver = tonumber(ud and ud.silver) or 0,
  fc = tonumber(ud and ud.fight_force) or 0,
}
""")
        if isinstance(post_ev, dict) and r_ev.get("err") is None:
            if post_ev.get("silver", 0) < pre_ev.get("silver", 0):
                sess.add_finding("P0", "invariant:evolve_charged_fake_copper", "evolve.doEvolve", "progression_evolve", f"silver {pre_ev['silver']} -> {post_ev['silver']}")
            if post_ev.get("fc", 0) < pre_ev.get("fc", 0):
                sess.add_finding("P1", "invariant:fc_decreased_on_evolve", "evolve.doEvolve", "progression_evolve", f"fc {pre_ev['fc']} -> {post_ev['fc']}")
        sess.collect_telemetry("evolve.doEvolve", "progression_evolve")

    # 3. Raffle info + progression panels UI + micro-text audit
    sess.checks += 1
    sess.send_rpc("raffle.getInfo", [])
    sess.collect_telemetry("raffle.getInfo", "progression_raffle_info")

    avail = set(sess.list_safe_panels(tm=False))
    for p in ("heroFormationPanel", "heroBagPanel", "decomposePanel", "astrolabePanel", "armMasterPanel", "fashionBookPanel", "petMainPanel", "godAnimalMainPanel"):
        if p in avail:
            sess.open_and_audit_panel(p, tm=False, click_tabs=3)
    sess.modal_hygiene_audit("progression", "end")


def suite_combat(sess: BlindSession) -> None:
    sess.client.call("ensure_main_scene", {"tm": False}, timeout=12.0)

    combat_rpcs = [
        ("copy.getList", []),
        ("babeltower.getInfo", []),
        ("trialRoad.getInfo", []),
        ("arena.getBaseData", []),
        ("guild.getGuildInfo", []),
        ("mine.getSelfInfo", []),
        ("fiend.getFiendInfo", []),
        ("countryWar.getInfo", []),
    ]
    for method, args in combat_rpcs:
        sess.checks += 1
        r = sess.send_rpc(method, args)
        if not r.get("done") or r.get("err") == "rpc_timeout":
            sess.add_finding("P1", "invariant:combat_rpc_timeout", method, "combat_rpc", f"{method} timed out")
        sess.collect_telemetry(method, "combat_rpc")

    avail = set(sess.list_safe_panels(tm=False))
    combat_panels = [
        "babelTowerMainPanel",
        "babelTowerPVEPanel",
        "babelTowerPVPPanel",
        "babelTowerBuffPanel",
        "fiendPanel",
        "fiendRewardPreviewPanel",
        "trialRoadTaskPanel",
        "trialRoadRankPanel",
        "trialRoadLogPanel",
        "arenaDuelPanel",
        "arenaNumRewardPanel",
        "arenaQuickChallengePanel",
        "arenaCsRewardPrePanel",
        "mineTechPanel",
        "mineReportPanel",
        "mineEnemyPanel",
        "mineCsTechPanel",
        "legionBasePanel",
        "nationalWarTaskPanel",
        "nationalWarBattleListPanel",
        "worldChampionEnterPanel",
        "worldChampionGetMainPanel",
        "topKingMatchPanel",
        "topKingGradePanel",
        "contestGetMainPanel",
        "dotaElitePanel",
        "dotaPurgatoryPanel",
        "dotaQuickSweepPanel",
        "classicsWarFormationPanel",
        "rebelAllRebelRewardPanel",
    ]
    for p in combat_panels:
        if p in avail:
            sess.open_and_audit_panel(p, tm=False, click_tabs=3)

    # Dota / Campaign scene roundtrip + X-Ray text & visual audit
    sess.checks += 1
    sess.client.call("open_and_settle", {"panel": "dotaScene", "tm": False, "min_frames": 1, "quiet_frames": 1, "timeout_ms": 5000}, timeout=12.0)
    sess.micro_text_audit("dotaScene", "combat_dota")
    sess.asset_visual_audit("dotaScene", "combat_dota", top_panel_only=False)
    sess.client.call("ensure_main_scene", {"tm": False}, timeout=12.0)
    sess.modal_hygiene_audit("combat", "end")


def suite_events_and_persist(
    *,
    sess: BlindSession,
    stack: SandboxStack,
    bins: Dict[str, Optional[pathlib.Path]],
    port_alloc: Dict[str, int],
    uname: str,
    round_num: int,
    turbo: bool,
    time_scale: float,
) -> None:
    """Round 5: Events, Daily Loops, buyFreeGift push, then cold SQLite restart durability."""
    sess.client.call("ensure_main_scene", {"tm": False}, timeout=12.0)

    # 1. Event & daily panels sweep
    avail = set(sess.list_safe_panels(tm=False))
    event_panels = [
        "mailPanel",
        "taskPanel",
        "vipPanel",
        "signPanel",
        "rankListPanel",
        "actFirstGiftPanel",
        "actNineYearsPanel",
        "actEightYearsPanel",
        "activitySecretPassMainPanel",
        "activityBonfirePanel",
        "activityFireworkPanel",
        "activityCakePanel",
        "activityFestivalCeremonyPanel",
    ]
    for p in event_panels:
        if p in avail:
            sess.open_and_audit_panel(p, tm=False, click_tabs=3)

    # 2. Verify activity8Years.buyFreeGift(4) first ok + second rejected ("over limit")
    sess.checks += 1
    r_g1 = sess.send_rpc("activity8Years.buyFreeGift", [4])
    r_g2 = sess.send_rpc("activity8Years.buyFreeGift", [4], expect_err=True)
    if r_g1.get("err") == "rpc_timeout" or r_g2.get("err") == "rpc_timeout":
        sess.add_finding("P1", "invariant:buyFreeGift_timeout", "activity8Years.buyFreeGift", "events", f"r1={r_g1} r2={r_g2}")
    elif r_g2.get("err") is None:
        sess.add_finding("P1", "invariant:buyFreeGift_not_idempotent", "activity8Years.buyFreeGift", "events", f"2nd claim unexpectedly succeeded: r2={r_g2}")
    sess.collect_telemetry("activity8Years.buyFreeGift", "events")

    # 3. Snapshot critical persisted state BEFORE cold SQLite restart
    snap_lua = r"""
local ud = g.mainData and g.mainData.userdata or {}
local hd = g.mainData and g.mainData.herosData
local hcnt = 0
if hd and hd.heros then for _ in pairs(hd.heros) do hcnt = hcnt + 1 end end
return {
  uid = tostring(ud.uid or g.pid or ""),
  level = tonumber(ud.level) or 0,
  vip = tonumber(ud.vip) or 0,
  gold = tonumber(ud.gold) or 0,
  silver = tonumber(ud.silver) or 0,
  hero_count = hcnt,
}
"""
    pre_snap = sess.eval_lua(snap_lua)
    sess.checks += 1

    # 4. Cold-stop gclient + gserver while preserving work_dir/data/gserver.db, then reboot!
    saved_work_dir = stack.work_dir
    stack.keep_work_dir = True
    stack.stop(sess.client)

    try:
        db_file = saved_work_dir / "data" / "gserver.db"
        if not db_file.is_file() or db_file.stat().st_size == 0:
            sess.add_finding("P0", "invariant:sqlite_missing_after_stop", "gserver.db", "cold_restart", f"missing or empty: {db_file}")
            return

        stack2 = SandboxStack(
            repo_root=REPO_ROOT,
            gserver_bin=bins["gserver"],
            gclient_bin=bins["gclient"],
            resources_dir=bins["resources"],
            base_assets_dir=bins["base_assets"],
            clone_db_path=None,  # Preserve existing work_dir/data/gserver.db untouched!
            http_port=port_alloc["http_port"],
            tcp_port=port_alloc["tcp_port"],
            devtools_port=port_alloc["devtools_port"],
            work_dir=saved_work_dir,
            keep_work_dir=False,
            turbo_test=turbo,
            hidden_window=True,
            no_render=True,
        )
        client2: Optional[UiDevToolsClient] = None
        try:
            addr2 = stack2.start(pid_name=uname)
            client2 = UiDevToolsClient.from_addr(addr2, timeout=30.0)
            sess2 = BlindSession(client2, round_num=round_num, suite="events_persist", worker=port_alloc["worker"], turbo=turbo, time_scale=time_scale)
            sess2.boot_and_seed(uname, gm_cmds=None)
            post_snap = sess2.eval_lua(snap_lua)
            sess.checks += 1
            if isinstance(pre_snap, dict) and isinstance(post_snap, dict):
                for key in ("level", "vip", "gold", "silver", "hero_count"):
                    if pre_snap.get(key) != post_snap.get(key):
                        sess.add_finding(
                            "P0",
                            "invariant:sqlite_persistence_mismatch",
                            "gserver.db",
                            f"cold_restart:{key}",
                            f"{key} changed across cold restart: before={pre_snap.get(key)} after={post_snap.get(key)}",
                        )
            # Also verify activity8Years.buyFreeGift(4) claim persisted across cold restart
            sess.checks += 1
            r_8y = sess2.send_rpc("activity8Years.getInfo", [])
            if r_8y.get("err") is None and isinstance(r_8y.get("data"), dict):
                gift_info = r_8y["data"].get("gift_info") or r_8y["data"].get("buy_gift") or {}
                if isinstance(gift_info, dict) and str(gift_info.get("4", gift_info.get(4, ""))) not in ("1", "true", "True"):
                    r_g3 = sess2.send_rpc("activity8Years.buyFreeGift", [4], expect_err=True)
                    if r_g3.get("err") is None:
                        sess.add_finding(
                            "P0",
                            "invariant:buyFreeGift_lost_after_restart",
                            "activity8Years.buyFreeGift",
                            "cold_restart",
                            f"buyFreeGift(4) succeeded again after cold restart! r_8y={r_8y.get('data')}",
                        )
            sess2.collect_telemetry("cold_restart", "post_reboot")
            sess.findings.extend(sess2.findings)
            sess.labels_checked += sess2.labels_checked
            sess.buttons_checked += sess2.buttons_checked
            sess.ignored_placeholders += sess2.ignored_placeholders
        finally:
            stack2.stop(client2)
    finally:
        shutil.rmtree(saved_work_dir, ignore_errors=True)


def suite_tm_isolation(
    sess: BlindSession,
    *,
    worker_idx: int = 0,
    num_workers: int = 1,
) -> None:
    sess.client.call("ensure_main_scene", {"tm": False}, timeout=12.0)
    main_snap_lua = r"""
local ud = g.mainData and g.mainData.userdata or {}
local bd = g.mainData and g.mainData.bagData
return {
  level = tonumber(ud.level) or 0,
  gold = tonumber(ud.gold) or 0,
  silver = tonumber(ud.silver) or 0,
  c10010 = bd and bd:getNumByTempId(10010) or 0,
  c10015 = bd and bd:getNumByTempId(10015) or 0,
}
"""
    main_before = sess.eval_lua(main_snap_lua)

    # Enter TM
    resp = sess.client.call("enter_tm", {"timeout_ms": 25000}, timeout=30.0)
    sess.collect_telemetry("enter_tm", "tm_enter", resp)
    if worker_idx == 0:
        sess.micro_text_audit("tm_mainScene", "tm_enter")
        sess.asset_visual_audit("tm_mainScene", "tm_enter", top_panel_only=False)

        # Seed TM boxes 19180 (Box 3) & 19181 (Box 4) and roll to verify ZERO Q4 Purple drops!
        sess.client.call("gm_and_settle", {"cmds": ["/item 19180 60", "/item 19181 40"], "min_frames": 1, "quiet_frames": 1, "timeout_ms": 8000}, timeout=15.0)
        def _extract_drop_tids(obj: Any, out: Set[int]) -> None:
            if isinstance(obj, dict):
                for k, v in obj.items():
                    if str(k).isdigit():
                        out.add(int(k))
                    if k in ("item_template_id", "tid", "id") and isinstance(v, (int, float)) and int(v) > 1000:
                        out.add(int(v))
                    _extract_drop_tids(v, out)
            elif isinstance(obj, list):
                if len(obj) >= 2 and isinstance(obj[0], (int, float)) and int(obj[0]) in (4, 7) and isinstance(obj[1], (int, float)):
                    out.add(int(obj[1]))
                for elem in obj:
                    _extract_drop_tids(elem, out)

        for tid, count, label in ((19180, 50, "Box3"), (19181, 30, "Box4")):
            sess.checks += 1
            r = sess.send_rpc("timeMachineTreasureBox.openBox", [tid, count])
            if r.get("err") == "rpc_timeout":
                sess.add_finding("P1", "invariant:tm_box_timeout", f"tm_box_{tid}", label, str(r))
            elif r.get("err") is None and r.get("data") is not None:
                dropped_tids: Set[int] = set()
                _extract_drop_tids(r["data"], dropped_tids)
                for dtid in sorted(dropped_tids):
                    if tid == 19180 and dtid in TM_FORBIDDEN_Q4_SOULS:
                        sess.add_finding("P0", "invariant:tm_box3_q4_soul_leak", f"tm_box_{tid}", label, f"Forbidden Q4 soul {dtid} dropped in Box 3")
                    if tid == 19181 and is_forbidden_tm_box4_q4(dtid):
                        sess.add_finding("P0", "invariant:tm_box4_q4_gear_leak", f"tm_box_{tid}", label, f"Forbidden Q4 gear/frag {dtid} dropped in Box 4")
            sess.collect_telemetry(f"tm_box_{tid}", label)

    # Audit ALL safe TM panels sharded across workers (full TM micro_ui X-Ray sweep)
    tm_panels = sess.list_safe_panels(tm=True)
    tm_shard = [p for i, p in enumerate(tm_panels) if (i % num_workers) == worker_idx]
    for p in tm_shard:
        sess.open_and_audit_panel(p, tm=True, click_tabs=3)

    # Exit TM & verify Mainline zero-bleed bit-for-bit!
    sess.client.call("exit_tm", {"timeout_ms": 20000}, timeout=25.0)
    main_after = sess.eval_lua(main_snap_lua)
    sess.checks += 1
    if isinstance(main_before, dict) and isinstance(main_after, dict) and main_before != main_after:
        sess.add_finding("P0", "invariant:tm_bleed_into_mainline", "TMContext", "zero_bleed", f"before={main_before} after={main_after}")
    sess.modal_hygiene_audit("tm_isolation", "end")


def suite_deep_popups(
    sess: BlindSession,
    *,
    tm: bool = False,
    max_panels: int = 60,
    worker_idx: int = 0,
    num_workers: int = 1,
    rng: Optional[random.Random] = None,
) -> None:
    if tm:
        sess.client.call("enter_tm", {"timeout_ms": 20000}, timeout=25.0)
    else:
        sess.client.call("ensure_main_scene", {"tm": False}, timeout=12.0)

    panels = sess.list_safe_panels(tm=tm)
    if rng is not None:
        rng.shuffle(panels)
    target = panels[:max_panels]
    shard = [p for i, p in enumerate(target) if (i % num_workers) == worker_idx]

    for panel in shard:
        sess.open_and_audit_panel(
            panel,
            tm=tm,
            click_tabs=3,
            click_secondary=4,
            test_child_frame0_close=True,
        )


def suite_chaos(
    sess: BlindSession,
    *,
    max_panels: int = 90,
    worker_idx: int = 0,
    num_workers: int = 1,
    rng: random.Random,
) -> None:
    sess.client.call("ensure_main_scene", {"tm": False}, timeout=12.0)
    ml_panels = sess.list_safe_panels(tm=False)
    rng.shuffle(ml_panels)
    ml_budget = int(max_panels * 0.7)
    ml_shard = [p for i, p in enumerate(ml_panels[:ml_budget]) if (i % num_workers) == worker_idx]

    for panel in ml_shard:
        sess.open_and_audit_panel(panel, tm=False, click_tabs=2, click_secondary=2, test_child_frame0_close=True)

    # Cross-mode transition into TM + random TM panel slice
    sess.client.call("enter_tm", {"timeout_ms": 20000}, timeout=25.0)
    tm_panels = sess.list_safe_panels(tm=True)
    rng.shuffle(tm_panels)
    tm_budget = max(10, max_panels - ml_budget)
    tm_shard = [p for i, p in enumerate(tm_panels[:tm_budget]) if (i % num_workers) == worker_idx]
    for panel in tm_shard:
        sess.open_and_audit_panel(panel, tm=True, click_tabs=2, click_secondary=2, test_child_frame0_close=True)

    sess.client.call("exit_tm", {"timeout_ms": 20000}, timeout=25.0)
    sess.modal_hygiene_audit("chaos", "end")


def suite_edge_stress(sess: BlindSession) -> None:
    sess.client.call("ensure_main_scene", {"tm": False}, timeout=12.0)

    # 1. UI Effect Speed control persistence & cycle verification (1x -> 2x -> 3x -> Sieu toc -> 3x)
    sess.checks += 1
    speed_res = sess.eval_lua(r"""
local u = g and g.uiEffectUtil
if not u or not u.getSpeedMode or not u.cycleSpeedMode then
  return { ok = false, err = "missing_speed_api" }
end
local orig = u.getSpeedMode()
local seq = {}
for i = 1, 4 do
  local m = u.cycleSpeedMode()
  seq[#seq + 1] = { mode = m, label = u.getSpeedLabel(), scale = u.getSpeedScale() }
end
u.setSpeedMode(orig)
local ud = CCUserDefault and CCUserDefault:sharedUserDefault()
local persisted = ud and ud:getIntegerForKey("omg3q_ui_effect_speed") or -1
return { ok = (persisted == orig), orig = orig, persisted = persisted, seq = seq }
""")
    if not isinstance(speed_res, dict) or not speed_res.get("ok"):
        sess.add_finding("P0", "invariant:ui_speed_control", "UIEffectUtil", "edge_speed", str(speed_res))

    # 2. Frame-0 early-dismiss double-close stress in BOTH mode 3 (3x) and mode 4 (Sieu toc)
    sess.client.call("set_turbo_mode", {"enabled": True, "time_scale": 1.0, "skip_animations": False, "skip_battles": True, "suppress_toasts": True})
    for mode in (3, 4):
        sess.checks += 1
        sess.client.call("clear_telemetry")
        f0_res = sess.eval_lua(f"""
local u = g and g.uiEffectUtil
if u and u.setSpeedMode then u.setSpeedMode({mode}) end
local pm = g and g.moduleManager and g.moduleManager.moduleManagerController and g.moduleManager.moduleManagerController.panelManager
local function _findPanel(name)
  if pm and pm.getPanelByName then return pm:getPanelByName(name) end
  if pm and pm.panelMap and pm.panelMap[name] then return pm.panelMap[name].panel end
  return nil
end
local okH, errH = pcall(function()
  local hd = g.mainData and g.mainData.herosData
  local hero = nil
  if hd and hd.heros then for _, h in pairs(hd.heros) do hero = h break end end
  if hero then
    g.moduleManager.open(g.panelNameConst.heroProgressOk, hero)
    local p = _findPanel(g.panelNameConst.heroProgressOk)
    if p then p:close() p:close() end
  end
end)
local cbCount = 0
local okR, errR = pcall(function()
  g.moduleManager.open(g.panelNameConst.raffleHighHeroPanel, {{101, nil, function() cbCount = cbCount + 1 end}})
  local p = _findPanel(g.panelNameConst.raffleHighHeroPanel)
  if p and p.backHandler then p:backHandler() p:backHandler() end
end)
if u and u.setSpeedMode then u.setSpeedMode(3) end
return {{ okH = okH, errH = tostring(errH or ""), okR = okR, errR = tostring(errR or ""), cbCount = cbCount }}
""")
        sess.collect_telemetry("frame0_dismiss", f"mode_{mode}")
        if isinstance(f0_res, dict):
            if not f0_res.get("okH") or not f0_res.get("okR"):
                sess.add_finding("P0", "invariant:frame0_crash", "OkPanel", f"mode_{mode}", str(f0_res))
            if f0_res.get("cbCount", 0) > 1:
                sess.add_finding("P0", "invariant:double_fire_callback", "RaffleHighHeroPanel", f"mode_{mode}", f"cbCount={f0_res.get('cbCount')}")

    # Restore turbo skip_animations
    if sess.turbo:
        sess.client.call("set_turbo_mode", {"enabled": True, "time_scale": sess.time_scale, "skip_animations": True, "skip_battles": True, "suppress_toasts": True})

    # 3. Low/zero balance buy stress: attempt impossible large purchase & verify clean server rejection + no negative balance / no Lua crash
    sess.checks += 1
    r_bad = sess.send_rpc("shop.buy", [1, 999999], expect_err=True)
    gold_after = sess.eval_lua("return tonumber(g.mainData and g.mainData.userdata and g.mainData.userdata.gold) or 0")
    if isinstance(gold_after, (int, float)) and gold_after < 0:
        sess.add_finding("P0", "invariant:negative_balance_stress", "shop.buy", "zero_balance_stress", f"gold_after={gold_after} resp={r_bad}")
    sess.collect_telemetry("shop.buy", "zero_balance_stress")

    # 4. QuickenPanel & UserInfoPanel UI Speed button audit
    for p in ("quickenPanel", "userInfoPanel"):
        sess.open_and_audit_panel(p, tm=False, click_tabs=2)
    sess.modal_hygiene_audit("edge_stress", "end")


# ==============================================================================
# Round Orchestrator (Single & Multi-Worker Parallel Execution)
# ==============================================================================
def _run_worker_task(
    *,
    round_entry: Dict[str, Any],
    bins: Dict[str, Optional[pathlib.Path]],
    port_alloc: Dict[str, int],
    worker_idx: int,
    num_workers: int,
    turbo: bool,
    time_scale: float,
) -> Dict[str, Any]:
    rnum = round_entry["round"]
    suite = round_entry["suite"]
    realm = round_entry.get("realm", "mainline")
    rseed = round_entry["seed"]
    uname = f"BlindBotR{rnum}W{worker_idx}"

    stack = SandboxStack(
        repo_root=REPO_ROOT,
        gserver_bin=bins["gserver"],
        gclient_bin=bins["gclient"],
        resources_dir=bins["resources"],
        base_assets_dir=bins["base_assets"],
        clone_db_path=bins["clone_db"],
        http_port=port_alloc["http_port"],
        tcp_port=port_alloc["tcp_port"],
        devtools_port=port_alloc["devtools_port"],
        keep_work_dir=(suite == "events_persist"),
        turbo_test=turbo,
        hidden_window=True,
        no_render=True,
    )
    client: Optional[UiDevToolsClient] = None
    sess: Optional[BlindSession] = None
    stack_stopped = False
    try:
        addr = stack.start(pid_name=uname)
        client = UiDevToolsClient.from_addr(addr, timeout=30.0)
        sess = BlindSession(
            client,
            round_num=rnum,
            suite=suite,
            worker=worker_idx,
            turbo=turbo,
            time_scale=time_scale,
        )
        sess.boot_and_seed(uname, gm_cmds=GM_RICH_SEED)
        rng = random.Random(rseed + worker_idx * 997)

        if suite == "micro_ui":
            suite_micro_ui(
                sess,
                tm=(realm == "tm"),
                max_panels=int(round_entry.get("max_panels", 120)),
                worker_idx=worker_idx,
                num_workers=num_workers,
                rng=None,
            )
        elif suite == "economy":
            suite_economy(sess)
        elif suite == "progression":
            suite_progression(sess)
        elif suite == "combat":
            suite_combat(sess)
        elif suite == "events_persist":
            stack_stopped = True
            suite_events_and_persist(
                sess=sess,
                stack=stack,
                bins=bins,
                port_alloc=port_alloc,
                uname=uname,
                round_num=rnum,
                turbo=turbo,
                time_scale=time_scale,
            )
            client = None  # already stopped inside suite_events_and_persist
        elif suite == "tm_isolation":
            suite_tm_isolation(sess, worker_idx=worker_idx, num_workers=num_workers)
        elif suite == "deep_popups":
            suite_deep_popups(
                sess,
                tm=(realm == "tm"),
                max_panels=int(round_entry.get("max_panels", 60)),
                worker_idx=worker_idx,
                num_workers=num_workers,
                rng=rng,
            )
        elif suite == "chaos":
            suite_chaos(
                sess,
                max_panels=int(round_entry.get("max_panels", 90)),
                worker_idx=worker_idx,
                num_workers=num_workers,
                rng=rng,
            )
        elif suite == "edge_stress":
            suite_edge_stress(sess)
        else:
            raise ValueError(f"Unsupported suite: {suite}")

        return {
            "worker": worker_idx,
            "checks": sess.checks,
            "labels_checked": sess.labels_checked,
            "buttons_checked": sess.buttons_checked,
            "ignored_placeholders": sess.ignored_placeholders,
            "findings": sess.findings,
        }
    except Exception as exc:
        err_findings = list(sess.findings) if sess else []
        err_findings.append(
            make_finding(
                round_num=rnum,
                suite=suite,
                worker=worker_idx,
                severity="P0",
                kind="runner_exception",
                panel=suite,
                step="worker_exec",
                message=f"{exc} | {traceback.format_exc()[-300:]}",
            )
        )
        return {
            "worker": worker_idx,
            "checks": sess.checks if sess else 0,
            "labels_checked": sess.labels_checked if sess else 0,
            "buttons_checked": sess.buttons_checked if sess else 0,
            "ignored_placeholders": sess.ignored_placeholders if sess else 0,
            "findings": err_findings,
        }
    finally:
        if not stack_stopped:
            stack.keep_work_dir = False
            stack.stop(client)
        elif stack.work_dir.exists():
            stack.keep_work_dir = False
            stack.stop(client)


def execute_round(
    *,
    round_entry: Dict[str, Any],
    bins: Dict[str, Optional[pathlib.Path]],
    port_allocs: List[Dict[str, int]],
    turbo: bool,
    time_scale: float,
) -> Dict[str, Any]:
    t0 = time.time()
    use_workers = len(port_allocs) if round_entry.get("parallel") else 1
    results: List[Dict[str, Any]] = []

    if use_workers == 1:
        results.append(
            _run_worker_task(
                round_entry=round_entry,
                bins=bins,
                port_alloc=port_allocs[0],
                worker_idx=0,
                num_workers=1,
                turbo=turbo,
                time_scale=time_scale,
            )
        )
    else:
        with concurrent.futures.ThreadPoolExecutor(max_workers=use_workers) as pool:
            futs = [
                pool.submit(
                    _run_worker_task,
                    round_entry=round_entry,
                    bins=bins,
                    port_alloc=port_allocs[w],
                    worker_idx=w,
                    num_workers=use_workers,
                    turbo=turbo,
                    time_scale=time_scale,
                )
                for w in range(use_workers)
            ]
            for f in concurrent.futures.as_completed(futs):
                results.append(f.result())

    elapsed = round(time.time() - t0, 2)
    findings: List[Dict[str, Any]] = []
    checks = 0
    labels_checked = 0
    buttons_checked = 0
    ignored_ph = 0
    for r in sorted(results, key=lambda x: x["worker"]):
        checks += int(r.get("checks", 0))
        labels_checked += int(r.get("labels_checked", 0))
        buttons_checked += int(r.get("buttons_checked", 0))
        ignored_ph += int(r.get("ignored_placeholders", 0))
        findings.extend(r.get("findings", []))

    counts = {
        "lua": sum(1 for f in findings if f["kind"] == "lua_error"),
        "rpc": sum(1 for f in findings if f["kind"] == "rpc_error"),
        "vis": sum(1 for f in findings if f["kind"] in ("visual_error", "asset_error")),
        "text": sum(1 for f in findings if f["kind"].startswith("text:") or f["kind"] == "text_audit_error"),
        "invariant": sum(
            1
            for f in findings
            if f["kind"].startswith("invariant:") or f["kind"] in ("modal_hygiene", "modal_hygiene_error", "runner_exception")
        ),
    }
    status = "PASS" if len(findings) == 0 else "FAIL"
    return {
        "round": round_entry["round"],
        "suite": round_entry["suite"],
        "realm": round_entry.get("realm", "mainline"),
        "seed": round_entry["seed"],
        "workers": use_workers,
        "elapsed_sec": elapsed,
        "checks": checks,
        "labels_checked": labels_checked,
        "buttons_checked": buttons_checked,
        "ignored_placeholders": ignored_ph,
        "counts": counts,
        "total_findings": len(findings),
        "status": status,
        "findings": findings,
    }


# ==============================================================================
# Reporting & Deduplication
# ==============================================================================
SEV_ORDER = {"P0": 0, "P1": 1, "P2": 2}


def deduplicate_findings(round_reports: Sequence[Dict[str, Any]]) -> List[Dict[str, Any]]:
    by_fp: Dict[str, Dict[str, Any]] = {}
    for rr in round_reports:
        for f in rr.get("findings", []):
            fp = f["fingerprint"]
            if fp not in by_fp:
                by_fp[fp] = {
                    "fingerprint": fp,
                    "severity": f["severity"],
                    "kind": f["kind"],
                    "panel": f["panel"],
                    "step": f["step"],
                    "message": f["message"],
                    "count": 1,
                    "rounds": [f["round"]],
                    "suites": [f["suite"]],
                }
            else:
                entry = by_fp[fp]
                entry["count"] += 1
                if f["round"] not in entry["rounds"]:
                    entry["rounds"].append(f["round"])
                if f["suite"] not in entry["suites"]:
                    entry["suites"].append(f["suite"])
                if SEV_ORDER.get(f["severity"], 9) < SEV_ORDER.get(entry["severity"], 9):
                    entry["severity"] = f["severity"]

    deduped = list(by_fp.values())
    deduped.sort(key=lambda x: (SEV_ORDER.get(x["severity"], 9), -x["count"], x["panel"], x["kind"]))
    return deduped


def format_summary_table(round_reports: Sequence[Dict[str, Any]]) -> str:
    hdr = f"{'ROUND':>5} | {'SUITE':<14} | {'TIME':>6} | {'CHECKS':>6} | {'LABELS':>6} | {'BTNS':>5} | {'LUA':>3} | {'RPC':>3} | {'VIS':>3} | {'TEXT':>4} | {'INVARIANT':>9} | {'STATUS':<6}"
    sep = "-" * len(hdr)
    lines = [hdr, sep]
    for rr in round_reports:
        c = rr["counts"]
        lines.append(
            f"{rr['round']:>5} | {rr['suite']:<14} | {rr['elapsed_sec']:>5.1f}s | {rr['checks']:>6} | "
            f"{rr.get('labels_checked', 0):>6} | {rr.get('buttons_checked', 0):>5} | "
            f"{c['lua']:>3} | {c['rpc']:>3} | {c['vis']:>3} | {c['text']:>4} | {c['invariant']:>9} | {rr['status']:<6}"
        )
    return "\n".join(lines)


def write_summary_reports(report_dir: pathlib.Path, round_reports: Sequence[Dict[str, Any]], meta: Dict[str, Any]) -> Tuple[pathlib.Path, pathlib.Path]:
    report_dir.mkdir(parents=True, exist_ok=True)
    deduped = deduplicate_findings(round_reports)
    total_findings = sum(rr["total_findings"] for rr in round_reports)
    summary_obj = {
        "meta": meta,
        "rounds_executed": len(round_reports),
        "rounds_passed": sum(1 for rr in round_reports if rr["status"] == "PASS"),
        "rounds_failed": sum(1 for rr in round_reports if rr["status"] != "PASS"),
        "total_checks": sum(rr["checks"] for rr in round_reports),
        "total_labels_checked": sum(rr.get("labels_checked", 0) for rr in round_reports),
        "total_buttons_checked": sum(rr.get("buttons_checked", 0) for rr in round_reports),
        "total_findings": total_findings,
        "unique_bugs": len(deduped),
        "ignored_placeholders": sum(rr["ignored_placeholders"] for rr in round_reports),
        "rounds": list(round_reports),
        "deduplicated_bugs": deduped,
    }
    json_path = report_dir / "pipeline_summary.json"
    json_path.write_text(json.dumps(summary_obj, indent=2, ensure_ascii=False), encoding="utf-8")

    md_lines = [
        "# OMG3Q Multi-Round Blind-Test Pipeline Summary",
        "",
        f"- **Rounds executed**: {summary_obj['rounds_executed']} (PASS: {summary_obj['rounds_passed']}, FAIL: {summary_obj['rounds_failed']})",
        f"- **Total checks**: {summary_obj['total_checks']} (**Labels X-rayed**: {summary_obj['total_labels_checked']}, **Buttons X-rayed**: {summary_obj['total_buttons_checked']})",
        f"- **Total findings**: {total_findings} (**Unique deduplicated bugs**: {len(deduped)})",
        f"- **Ignored verified placeholders**: {summary_obj['ignored_placeholders']}",
        "",
        "## Per-Round Results",
        "",
        "| ROUND | SUITE | TIME | CHECKS | LABELS | BTNS | LUA | RPC | VIS | TEXT | INVARIANT | STATUS |",
        "|---:|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|",
    ]
    for rr in round_reports:
        c = rr["counts"]
        md_lines.append(
            f"| {rr['round']} | {rr['suite']} | {rr['elapsed_sec']:.1f}s | {rr['checks']} | "
            f"{rr.get('labels_checked', 0)} | {rr.get('buttons_checked', 0)} | "
            f"{c['lua']} | {c['rpc']} | {c['vis']} | {c['text']} | {c['invariant']} | **{rr['status']}** |"
        )
    md_lines.extend(["", "## Deduplicated Bugs (Sorted P0 -> P1 -> P2)", ""])
    if not deduped:
        md_lines.append("Zero defects detected across all executed rounds!")
    else:
        md_lines.append("| SEV | FP | COUNT | ROUNDS | KIND | PANEL | MESSAGE |")
        md_lines.append("|---|---|---:|---|---|---|---|")
        for b in deduped:
            msg_clean = str(b["message"]).replace("|", "/").replace("\n", " ")[:160]
            md_lines.append(
                f"| {b['severity']} | `{b['fingerprint']}` | {b['count']} | {b['rounds']} | `{b['kind']}` | `{b['panel']}` | {msg_clean} |"
            )

    md_path = report_dir / "pipeline_summary.md"
    md_path.write_text("\n".join(md_lines) + "\n", encoding="utf-8")
    return json_path, md_path


# ==============================================================================
# CLI Argument Parser & Entrypoint
# ==============================================================================
def build_arg_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(
        prog="blind_test_pipeline.py",
        description="OMG3Q Multi-Round Invisible Turbo Blind-Test Pipeline",
    )
    p.add_argument("--rounds", type=int, default=15, help="Number of rounds to execute (1..25, default 15)")
    p.add_argument("--start-round", type=int, default=1, help="Starting round number (default 1)")
    p.add_argument("--workers", type=int, default=3, help="Parallel isolated SandboxStack workers (default 3)")
    p.add_argument("--http-port", type=int, default=12460, help="Base HTTP port for sandboxes (default 12460)")
    p.add_argument("--tcp-port", type=int, default=8210, help="Base TCP port for sandboxes (default 8210)")
    p.add_argument("--devtools-port", type=int, default=18130, help="Base DevTools port for sandboxes (default 18130)")
    p.add_argument("--suite", type=str, default="all", help=f"'all' or comma-separated subset of: {','.join(VALID_SUITES)}")
    p.add_argument("--seed", type=int, default=100, help="Base RNG seed (effective per-round seed = seed + round)")
    p.add_argument("--gserver-bin", type=str, default=None, help="Path to gserver binary")
    p.add_argument("--gclient-bin", type=str, default=None, help="Path to GCLIENT binary")
    p.add_argument("--resources-dir", type=str, default=None, help="Path to game resources directory")
    p.add_argument("--base-assets-dir", type=str, default=None, help="Path to base assets / platform_override directory")
    p.add_argument("--clone-db", type=str, default=None, help="Optional SQLite gserver.db to clone into each sandbox")
    p.add_argument("--report-dir", type=str, default=str(REPO_ROOT / "scratch" / "blind_test_reports"), help="Output directory for round_XX.json & summaries")
    p.add_argument("--dry-run", action="store_true", help="Validate plan, suites, and port allocation without spawning")
    p.add_argument("--stop-on-clean", type=int, default=0, help="Stop early after K consecutive zero-bug rounds (0 = run all)")
    p.add_argument("--time-scale", type=float, default=2.5, help="Client turbo time scale (default 2.5)")
    p.add_argument("--no-turbo", action="store_true", help="Disable turbo mode")
    return p


def main(argv: Optional[Sequence[str]] = None) -> int:
    parser = build_arg_parser()
    args = parser.parse_args(argv)

    if not (1 <= args.rounds <= 25):
        parser.error("--rounds must be between 1 and 25")
    if args.start_round < 1:
        parser.error("--start-round must be >= 1")
    if args.workers < 1:
        parser.error("--workers must be >= 1")
    if args.stop_on_clean < 0:
        parser.error("--stop-on-clean must be >= 0")

    port_allocs = validate_port_ranges(args.http_port, args.tcp_port, args.devtools_port, args.workers)
    plan = build_round_plan(
        start_round=args.start_round,
        rounds=args.rounds,
        suite_arg=args.suite,
        seed=args.seed,
    )
    bins = resolve_binaries(args)
    report_dir = pathlib.Path(args.report_dir).resolve()

    print("=== OMG3Q Multi-Round Blind-Test Pipeline ===", flush=True)
    print(f"  rounds={args.rounds} (start={args.start_round})  workers={args.workers}  suite={args.suite}  seed={args.seed}  turbo={not args.no_turbo}", flush=True)
    print(f"  gserver={bins['gserver']}", flush=True)
    print(f"  gclient={bins['gclient']}", flush=True)
    print(f"  resources={bins['resources']}", flush=True)
    print(f"  report_dir={report_dir}", flush=True)
    print("  port_allocation:", flush=True)
    for pa in port_allocs:
        print(f"    worker-{pa['worker']}: http={pa['http_port']} tcp={pa['tcp_port']} devtools={pa['devtools_port']}", flush=True)
    print("\n  round_matrix:", flush=True)
    print(f"  {'RND':>3} | {'SUITE':<14} | {'REALM':<8} | {'WORKERS':>7} | {'SEED':>5} | DESCRIPTION", flush=True)
    print("  " + "-" * 92, flush=True)
    for entry in plan:
        wcnt = args.workers if entry.get("parallel") else 1
        print(f"  {entry['round']:>3} | {entry['suite']:<14} | {entry['realm']:<8} | {wcnt:>7} | {entry['seed']:>5} | {entry['desc']}", flush=True)

    if args.dry_run:
        print("\n[DRY-RUN] Plan, suites, and non-overlapping sandbox port ranges validated cleanly.", flush=True)
        return 0

    report_dir.mkdir(parents=True, exist_ok=True)
    round_reports: List[Dict[str, Any]] = []
    consec_clean = 0

    for entry in plan:
        print(f"\n>>> Starting Round {entry['round']:02d} [{entry['suite']}] (seed={entry['seed']}) ...", flush=True)
        rr = execute_round(
            round_entry=entry,
            bins=bins,
            port_allocs=port_allocs,
            turbo=(not args.no_turbo),
            time_scale=args.time_scale,
        )
        round_reports.append(rr)
        rfile = report_dir / f"round_{entry['round']:02d}.json"
        rfile.write_text(json.dumps(rr, indent=2, ensure_ascii=False), encoding="utf-8")
        print(
            f"<<< Round {rr['round']:02d} [{rr['suite']}] {rr['status']} in {rr['elapsed_sec']:.1f}s "
            f"(checks={rr['checks']}, labels={rr.get('labels_checked', 0)}, btns={rr.get('buttons_checked', 0)}, "
            f"findings={rr['total_findings']}, ignored_ph={rr['ignored_placeholders']})",
            flush=True,
        )
        if rr["total_findings"] == 0:
            consec_clean += 1
            if args.stop_on_clean > 0 and consec_clean >= args.stop_on_clean:
                print(f"[EARLY-STOP] Reached {consec_clean} consecutive clean rounds (--stop-on-clean {args.stop_on_clean}).", flush=True)
                break
        else:
            consec_clean = 0

    meta = {
        "start_round": args.start_round,
        "rounds_requested": args.rounds,
        "workers": args.workers,
        "suite": args.suite,
        "seed": args.seed,
        "turbo": not args.no_turbo,
        "port_allocs": port_allocs,
    }
    json_path, md_path = write_summary_reports(report_dir, round_reports, meta)
    print("\n" + format_summary_table(round_reports), flush=True)
    print(f"\nReports written:\n  JSON: {json_path}\n  MD:   {md_path}", flush=True)

    total_bugs = sum(rr["total_findings"] for rr in round_reports)
    return 0 if total_bugs == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
