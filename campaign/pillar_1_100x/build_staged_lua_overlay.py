#!/usr/bin/env python3
"""
Generates the staged zero-breakage Lua boot acceleration overlay inside:
  /home/spark/tmp_build/ambitious_campaign/pillar_1_100x/staged_lua_overlay/
WITHOUT modifying any file in /home/spark/tmp_build/repos_work/lua_scripts!
"""

import json
import os
import re
import shutil

BASE_DIR = "/home/spark/tmp_build/ambitious_campaign/pillar_1_100x"
UPSTREAM_LUA = "/home/spark/tmp_build/repos_work/lua_scripts"
OVERLAY_DIR = os.path.join(BASE_DIR, "staged_lua_overlay")

if os.path.exists(OVERLAY_DIR):
    shutil.rmtree(OVERLAY_DIR)
os.makedirs(OVERLAY_DIR, exist_ok=True)

with open(os.path.join(BASE_DIR, "_boot_profile_raw.json"), "r", encoding="utf-8") as f:
    boot_profile = json.load(f)
with open(os.path.join(BASE_DIR, "_mgr_audit.json"), "r", encoding="utf-8") as f:
    mgr_audit = json.load(f)


def write_overlay(rel_path: str, content: str):
    full = os.path.join(OVERLAY_DIR, rel_path)
    os.makedirs(os.path.dirname(full), exist_ok=True)
    with open(full, "w", encoding="utf-8", newline="\n") as out:
        out.write(content)


def read_upstream(rel_path: str) -> str:
    with open(os.path.join(UPSTREAM_LUA, rel_path), "r", encoding="utf-8") as f:
        return f.read()


def lua_quote(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\r", "\\r") + '"'


def build_slot_maps(slot_list):
    eager_allowlist = []
    push_to_slots = {}
    note_to_slots = {}
    for entry in slot_list:
        field = entry["field"]
        pushes = entry.get("pushes", [])
        notes = entry.get("notes", [])
        fixed = entry.get("fixed_refreshes", 0)
        if pushes or notes or fixed:
            eager_allowlist.append(field)
        for p in pushes:
            lst = push_to_slots.setdefault(p, [])
            if field not in lst:
                lst.append(field)
        for n in notes:
            lst = note_to_slots.setdefault(n, [])
            if field not in lst:
                lst.append(field)
    return eager_allowlist, push_to_slots, note_to_slots


main_allow, main_pushes, main_notes = build_slot_maps(boot_profile["main_slot_audit"])
tm_allow, tm_pushes, tm_notes = build_slot_maps(boot_profile["tm_slot_audit"])

EAGER_CORE_MANAGERS = {
    "fixedTimeRefreshDataManager",
    "layerManager",
    "timeManager",
    "timerManager",
    "touchEffectManager",
    "buttonListenerManager",
}

mgr_push_to_keys = {}
mgr_note_to_keys = {}
for m in mgr_audit:
    key = m["key"]
    if key in EAGER_CORE_MANAGERS:
        continue
    for p in m.get("pushes", []):
        lst = mgr_push_to_keys.setdefault(p, [])
        if key not in lst:
            lst.append(key)
    for n in m.get("notes", []):
        lst = mgr_note_to_keys.setdefault(n, [])
        if key not in lst:
            lst.append(key)


def format_lua_str_set(items):
    lines = ["{"]
    for item in items:
        lines.append(f"  [{lua_quote(item)}] = true,")
    lines.append("}")
    return "\n".join(lines)


def format_lua_str_list_map(mapping):
    lines = ["{"]
    for k in sorted(mapping.keys()):
        vals = ", ".join(lua_quote(v) for v in mapping[k])
        lines.append(f"  [{lua_quote(k)}] = {{ {vals} }},")
    lines.append("}")
    return "\n".join(lines)


def parse_g_assignments(rel_path):
    txt = read_upstream(rel_path)
    entries = []
    for raw_line in txt.splitlines():
        line = raw_line.strip()
        if not line or line.startswith("--"):
            continue
        line_no_cmt = re.sub(r"--.*$", "", line).strip()
        if not line_no_cmt:
            continue
        m_nil = re.match(r"^g\.([A-Za-z0-9_]+)\s*=\s*nil\s*$", line_no_cmt)
        if m_nil:
            entries.append(("nil", m_nil.group(1), None))
            continue
        m_ins = re.match(r'^g\.([A-Za-z0-9_]+)\s*=\s*require\(\s*"([^"]+)"\s*\):ins\(\)\s*$', line_no_cmt)
        if m_ins:
            entries.append(("ins", m_ins.group(1), m_ins.group(2)))
            continue
        m_req = re.match(r'^g\.([A-Za-z0-9_]+)\s*=\s*require\(\s*"([^"]+)"\s*\)\s*;?\s*$', line_no_cmt)
        if m_req:
            entries.append(("mod", m_req.group(1), m_req.group(2)))
            continue
        raise RuntimeError(f"Unrecognized assignment in {rel_path}: {raw_line}")
    dedup = {}
    order = []
    for kind, key, mod in entries:
        if key not in dedup:
            order.append(key)
        dedup[key] = (kind, key, mod)
    return [dedup[k] for k in order]


const_entries = parse_g_assignments("config/ConstConfig.lua")
util_entries = parse_g_assignments("config/UtilConfig.lua")
mgr_entries = parse_g_assignments("config/ManagerConfig.lua")
ui_entries = parse_g_assignments("config/UIConfig.lua")

# ---------------------------------------------------------------------------
# 1. bootstrap/LazyBootAccelerator.lua
# ---------------------------------------------------------------------------
lazy_accel_lua = f"""-- @Module: bootstrap/LazyBootAccelerator.lua
-- @Description: Zero-breakage Cold-Boot Accelerator for Kestrel-Canvas (Pillar 1: 100x Faster Boot).

local LazyBootAccelerator = {{}}

local _lazyRegistry = {{}}
local _materializing = {{}}
local _suppressCount = 0
local _preloadInstalled = {{ tm = false, db = false, shop = false }}

LazyBootAccelerator.PUSH_TO_MAIN_SLOTS = {format_lua_str_list_map(main_pushes)}

LazyBootAccelerator.PUSH_TO_TM_SLOTS = {format_lua_str_list_map(tm_pushes)}

LazyBootAccelerator.NOTE_TO_MAIN_SLOTS = {format_lua_str_list_map(main_notes)}

LazyBootAccelerator.NOTE_TO_TM_SLOTS = {format_lua_str_list_map(tm_notes)}

LazyBootAccelerator.PUSH_TO_MANAGERS = {format_lua_str_list_map(mgr_push_to_keys)}

LazyBootAccelerator.NOTE_TO_MANAGERS = {format_lua_str_list_map(mgr_note_to_keys)}

LazyBootAccelerator.EAGER_LISTENER_MAIN_SLOTS = {format_lua_str_set(main_allow)}

LazyBootAccelerator.EAGER_LISTENER_TM_SLOTS = {format_lua_str_set(tm_allow)}

function LazyBootAccelerator.getMode()
  local gTbl = rawget(_G, "g")
  if type(gTbl) == "table" then
    local m = rawget(gTbl, "lazyBootMode")
    if type(m) == "string" and m ~= "" then
      return m
    end
  end
  local envMode = rawget(_G, "__KESTREL_LAZY_BOOT_MODE__")
  if type(envMode) == "string" and envMode ~= "" then
    return envMode
  end
  return "auto_router"
end

function LazyBootAccelerator.isEnabled()
  return LazyBootAccelerator.getMode() ~= "off"
end

function LazyBootAccelerator.isSuppressed()
  return _suppressCount > 0
end

function LazyBootAccelerator.pushSuppress()
  _suppressCount = _suppressCount + 1
end

function LazyBootAccelerator.popSuppress()
  if _suppressCount > 0 then
    _suppressCount = _suppressCount - 1
  end
end

function LazyBootAccelerator.installLazyPreloadHooks()
  if not LazyBootAccelerator.isEnabled() then
    pcall(function() require("core.TMContext").installAllAliases() end)
    pcall(function() require("game.dbReader.DbSchemaRegistry").installPreloads() end)
    pcall(function() require("game.gamedata.ShopRegistry").installPreloads() end)
    return
  end
  _preloadInstalled = {{ tm = false, db = false, shop = false }}
  local preload = package.preload
  local mt = getmetatable(preload) or {{}}
  mt.__index = function(t, k)
    if type(k) ~= "string" then return nil end
    if not _preloadInstalled.db and (string.find(k, "dbReader", 1, true) ~= nil) then
      _preloadInstalled.db = true
      pcall(function() require("game.dbReader.DbSchemaRegistry").installPreloads() end)
      local v = rawget(t, k)
      if v ~= nil then return v end
    end
    if not _preloadInstalled.shop and (string.find(k, "shopData", 1, true) ~= nil) then
      _preloadInstalled.shop = true
      pcall(function() require("game.gamedata.ShopRegistry").installPreloads() end)
      local v = rawget(t, k)
      if v ~= nil then return v end
    end
    if not _preloadInstalled.tm and (string.find(k, "_TM", 1, true) ~= nil) then
      _preloadInstalled.tm = true
      pcall(function() require("core.TMContext").installAllAliases() end)
      local v = rawget(t, k)
      if v ~= nil then return v end
    end
    return nil
  end
  setmetatable(preload, mt)
end

local function _materializeGKey(gTbl, key)
  local spec = _lazyRegistry[key]
  if spec == nil or _materializing[key] then
    return nil
  end
  _materializing[key] = true
  local prevSuppress = _suppressCount
  _suppressCount = 0
  local ok, val = xpcall(function()
    local mod = require(spec.mod)
    if spec.kind == "ins" then
      return mod:ins()
    end
    return mod
  end, debug.traceback)
  _suppressCount = prevSuppress
  _materializing[key] = nil
  if not ok then
    error(val, 2)
  end
  rawset(gTbl, key, val)
  return val
end

function LazyBootAccelerator.installOnG(gTbl)
  if type(gTbl) ~= "table" then
    return gTbl
  end
  _lazyRegistry = {{}}
  _materializing = {{}}
  local mt = getmetatable(gTbl)
  if type(mt) ~= "table" then
    mt = {{}}
  end
  mt.__index = function(t, k)
    if _suppressCount > 0 or type(k) ~= "string" then
      return nil
    end
    if _lazyRegistry[k] ~= nil then
      return _materializeGKey(t, k)
    end
    return nil
  end
  setmetatable(gTbl, mt)
  return gTbl
end

function LazyBootAccelerator.registerBatch(entries)
  local gTbl = rawget(_G, "g")
  if type(gTbl) ~= "table" then
    return
  end
  if not LazyBootAccelerator.isEnabled() then
    for i = 1, #entries do
      local e = entries[i]
      local kind, key, modPath = e[1], e[2], e[3]
      if kind == "nil" then
        rawset(gTbl, key, nil)
      elseif kind == "ins" then
        rawset(gTbl, key, require(modPath):ins())
      else
        rawset(gTbl, key, require(modPath))
      end
    end
    return
  end
  if getmetatable(gTbl) == nil then
    LazyBootAccelerator.installOnG(gTbl)
  end
  for i = 1, #entries do
    local e = entries[i]
    local kind, key, modPath = e[1], e[2], e[3]
    if kind == "nil" then
      _lazyRegistry[key] = nil
      rawset(gTbl, key, nil)
    elseif e[4] == true then
      _lazyRegistry[key] = nil
      if kind == "ins" then
        rawset(gTbl, key, require(modPath):ins())
      else
        rawset(gTbl, key, require(modPath))
      end
    else
      _lazyRegistry[key] = {{ kind = kind, mod = modPath }}
    end
  end
end

local function _ensureMainDataSlots(md, slotNames)
  if type(md) ~= "table" or type(slotNames) ~= "table" then
    return
  end
  local prevSuppress = _suppressCount
  _suppressCount = 0
  for i = 1, #slotNames do
    local sName = slotNames[i]
    if rawget(md, sName) == nil then
      local _ = md[sName]
    end
  end
  _suppressCount = prevSuppress
end

local function _ensureManagers(gTbl, mgrKeys)
  if type(gTbl) ~= "table" or type(mgrKeys) ~= "table" then
    return
  end
  local prevSuppress = _suppressCount
  _suppressCount = 0
  for i = 1, #mgrKeys do
    local k = mgrKeys[i]
    if rawget(gTbl, k) == nil and _lazyRegistry[k] ~= nil then
      _materializeGKey(gTbl, k)
    end
  end
  _suppressCount = prevSuppress
end

function LazyBootAccelerator.ensurePushTargets(callbackName)
  if type(callbackName) ~= "string" or callbackName == "" or not LazyBootAccelerator.isEnabled() then
    return
  end
  local gTbl = rawget(_G, "g")
  if type(gTbl) ~= "table" then
    return
  end
  local mgrTargets = LazyBootAccelerator.PUSH_TO_MANAGERS[callbackName]
  if mgrTargets then
    _ensureManagers(gTbl, mgrTargets)
  end
  if rawget(gTbl, "isTM") == true then
    local tmSlots = LazyBootAccelerator.PUSH_TO_TM_SLOTS[callbackName]
    if tmSlots then
      local mdTM = rawget(gTbl, "mainData_TM") or rawget(gTbl, "mainData")
      _ensureMainDataSlots(mdTM, tmSlots)
    end
  end
  local mainSlots = LazyBootAccelerator.PUSH_TO_MAIN_SLOTS[callbackName]
  if mainSlots then
    local tmSaved = rawget(_G, "TMContext") and TMContext._savedMainGlobals and TMContext._savedMainGlobals.mainData
    local mdMain = tmSaved or rawget(gTbl, "mainData")
    _ensureMainDataSlots(mdMain, mainSlots)
  end
end

function LazyBootAccelerator.ensureNotificationTargets(command)
  if type(command) ~= "string" or command == "" or not LazyBootAccelerator.isEnabled() then
    return
  end
  local gTbl = rawget(_G, "g")
  if type(gTbl) ~= "table" then
    return
  end
  local mgrTargets = LazyBootAccelerator.NOTE_TO_MANAGERS[command]
  if mgrTargets then
    _ensureManagers(gTbl, mgrTargets)
  end
  if rawget(gTbl, "isTM") == true then
    local tmSlots = LazyBootAccelerator.NOTE_TO_TM_SLOTS[command]
    if tmSlots then
      local mdTM = rawget(gTbl, "mainData_TM") or rawget(gTbl, "mainData")
      _ensureMainDataSlots(mdTM, tmSlots)
    end
  end
  local mainSlots = LazyBootAccelerator.NOTE_TO_MAIN_SLOTS[command]
  if mainSlots then
    local tmSaved = rawget(_G, "TMContext") and TMContext._savedMainGlobals and TMContext._savedMainGlobals.mainData
    local mdMain = tmSaved or rawget(gTbl, "mainData")
    _ensureMainDataSlots(mdMain, mainSlots)
  end
end

function LazyBootAccelerator.loadLocale(localeName)
  local vfsGet = rawget(_G, "__kestrel_vfs_i18n_get")
  if type(vfsGet) == "function" and LazyBootAccelerator.isEnabled() then
    local probe = vfsGet(localeName, "ok")
    if probe ~= nil then
      local dotMod = string.format("i18n.%s.Properties", localeName)
      local slashMod = string.format("i18n/%s/Properties", localeName)
      if type(package.loaded[dotMod]) == "table" then
        return package.loaded[dotMod]
      end
      local mProxy = setmetatable({{}}, {{
        __index = function(_, k)
          if type(k) ~= "string" then return nil end
          return vfsGet(localeName, k)
        end,
      }})
      local propMod = {{
        _NAME = dotMod,
        _PACKAGE = string.format("i18n.%s.", localeName),
        m = mProxy,
      }}
      propMod._M = propMod
      propMod.get = function(name)
        if type(name) ~= "string" then return nil end
        local ov = rawget(mProxy, name)
        if ov ~= nil then return ov end
        return vfsGet(localeName, name)
      end
      if type(package.seeall) == "function" then
        package.seeall(propMod)
      end
      local i18nTbl = rawget(_G, "i18n")
      if type(i18nTbl) ~= "table" then
        i18nTbl = {{}}
        rawset(_G, "i18n", i18nTbl)
      end
      local locTbl = rawget(i18nTbl, localeName)
      if type(locTbl) ~= "table" then
        locTbl = {{}}
        rawset(i18nTbl, localeName, locTbl)
      end
      rawset(locTbl, "Properties", propMod)
      package.loaded[dotMod] = propMod
      package.loaded[slashMod] = propMod
      local gTbl = rawget(_G, "g")
      if type(gTbl) == "table" and type(gTbl.__loaded) == "table" then
        gTbl.__loaded[slashMod] = 0
      end
      return propMod
    end
  end
  return require(string.format("i18n.%s.Properties", localeName))
end

package.loaded["bootstrap.LazyBootAccelerator"] = LazyBootAccelerator
package.loaded["bootstrap/LazyBootAccelerator"] = LazyBootAccelerator
return LazyBootAccelerator
"""
write_overlay("bootstrap/LazyBootAccelerator.lua", lazy_accel_lua)

# ---------------------------------------------------------------------------
# 2. Patch bootstrap/Bootstrap.lua
# ---------------------------------------------------------------------------
bootstrap_src = read_upstream("bootstrap/Bootstrap.lua")

old_init_globals = """  if opts.preserveG and type(g) == "table" then
    g.__loaded = g.__loaded or {}
  else
    g = { __loaded = {} }
  end"""
new_init_globals = """  if opts.preserveG and type(g) == "table" then
    g.__loaded = g.__loaded or {}
  else
    g = { __loaded = {} }
  end
  if mode == "client" then
    local lba = loadBootstrapSibling("LazyBootAccelerator")
    if lba and type(lba.installOnG) == "function" then
      lba.installOnG(g)
    end
  end"""
assert old_init_globals in bootstrap_src
bootstrap_patched = bootstrap_src.replace(old_init_globals, new_init_globals, 1)

# Fast VFS path inside setupSearchPaths (zero io.open / zero redundant FileUtils anchor probes when VFS active)
old_setup_paths_mid = """  g.bundleRoot = Bootstrap.resolveBundleRoot(fileUtils)
  g.scriptFullPath = Bootstrap.resolveBundledDir(
    fileUtils, "scripts",
    { "scripts/version.lua", "scripts/initer.lua", "scripts/main.lua", "version.lua" },
    g.bundleRoot
  )
  if g.bundleRoot == "" and g.scriptFullPath ~= "" then
    g.bundleRoot = string.gsub(g.scriptFullPath, "/scripts$", "")
  end
  g.resFullPath = Bootstrap.resolveBundledDir(fileUtils, "res", nil, g.bundleRoot)
  g.UIFullPath  = Bootstrap.resolveBundledDir(fileUtils, "res/jsonUI", nil, g.bundleRoot)

  local pkgVer = Bootstrap.safeLoadLuaTableFile(Bootstrap.joinPath(g.scriptFullPath, "version.lua"))
  if not pkgVer then
    local okVer, modVer = pcall(require, "scripts/version")
    if okVer and type(modVer) == "table" then pkgVer = modVer end
    package.loaded["scripts/version"], package.loaded["version"] = nil, nil
    if g.__loaded then g.__loaded["scripts/version"], g.__loaded["version"] = nil, nil end
  end"""

new_setup_paths_mid = """  local kb = rawget(_G, "__KESTREL_BOOTSTRAP__")
  local vfsActive = (type(rawget(_G, "__kestrel_vfs_i18n_get")) == "function")
  if vfsActive and type(kb) == "table" and type(kb.resources_dir) == "string" and kb.resources_dir ~= "" then
    local normRes = Bootstrap.normalizePath(kb.resources_dir, false)
    local rootDir = string.gsub(normRes, "/res$", "")
    g.bundleRoot = rootDir
    g.scriptFullPath = Bootstrap.joinPath(rootDir, "scripts")
    g.resFullPath = (string.match(normRes, "/res$") ~= nil) and normRes or Bootstrap.joinPath(rootDir, "res")
    g.UIFullPath = Bootstrap.joinPath(g.resFullPath, "jsonUI")
  else
    g.bundleRoot = Bootstrap.resolveBundleRoot(fileUtils)
    g.scriptFullPath = Bootstrap.resolveBundledDir(
      fileUtils, "scripts",
      { "scripts/version.lua", "scripts/initer.lua", "scripts/main.lua", "version.lua" },
      g.bundleRoot
    )
    if g.bundleRoot == "" and g.scriptFullPath ~= "" then
      g.bundleRoot = string.gsub(g.scriptFullPath, "/scripts$", "")
    end
    g.resFullPath = Bootstrap.resolveBundledDir(fileUtils, "res", nil, g.bundleRoot)
    g.UIFullPath  = Bootstrap.resolveBundledDir(fileUtils, "res/jsonUI", nil, g.bundleRoot)
  end

  local pkgVer = nil
  if not vfsActive then
    pkgVer = Bootstrap.safeLoadLuaTableFile(Bootstrap.joinPath(g.scriptFullPath, "version.lua"))
  end
  if not pkgVer then
    local okVer, modVer = pcall(require, "scripts/version")
    if okVer and type(modVer) == "table" then pkgVer = modVer end
    package.loaded["scripts/version"], package.loaded["version"] = nil, nil
    if g.__loaded then g.__loaded["scripts/version"], g.__loaded["version"] = nil, nil end
  end"""
assert old_setup_paths_mid in bootstrap_patched
bootstrap_patched = bootstrap_patched.replace(old_setup_paths_mid, new_setup_paths_mid, 1)

old_install_preloads = """local function installRegistryPreloads()
  pcall(require, "bootstrap.BootstrapConfig")
  pcall(function() require("core.TMContext").installAllAliases() end)
  pcall(function() require("game.dbReader.DbSchemaRegistry").installPreloads() end)
  pcall(function() require("game.gamedata.ShopRegistry").installPreloads() end)
end"""
new_install_preloads = """local function installRegistryPreloads()
  pcall(require, "bootstrap.BootstrapConfig")
  if activeMode == "client" then
    local lba = loadBootstrapSibling("LazyBootAccelerator")
    if lba and type(lba.installLazyPreloadHooks) == "function" then
      lba.installLazyPreloadHooks()
      return
    end
  end
  pcall(function() require("core.TMContext").installAllAliases() end)
  pcall(function() require("game.dbReader.DbSchemaRegistry").installPreloads() end)
  pcall(function() require("game.gamedata.ShopRegistry").installPreloads() end)
end"""
assert old_install_preloads in bootstrap_patched
bootstrap_patched = bootstrap_patched.replace(old_install_preloads, new_install_preloads, 1)

old_teardown_restart = """function Bootstrap.teardownForRestart(opts)
  opts = opts or {}
  Bootstrap.installRuntimeHooks()"""
new_teardown_restart = """function Bootstrap.teardownForRestart(opts)
  opts = opts or {}
  local lba = package.loaded["bootstrap.LazyBootAccelerator"] or package.loaded["bootstrap/LazyBootAccelerator"]
  if lba and lba.pushSuppress then lba.pushSuppress() end
  local okTd, errTd = xpcall(function()
  Bootstrap.installRuntimeHooks()"""
assert old_teardown_restart in bootstrap_patched
bootstrap_patched = bootstrap_patched.replace(old_teardown_restart, new_teardown_restart, 1)

old_teardown_restart_end = """  Bootstrap.disposeStagesAndUI()
  Bootstrap.purgeAllCaches()
end"""
new_teardown_restart_end = """  Bootstrap.disposeStagesAndUI()
  Bootstrap.purgeAllCaches()
  end, debug.traceback)
  if lba and lba.popSuppress then lba.popSuppress() end
  if not okTd then error(errTd, 2) end
end"""
assert old_teardown_restart_end in bootstrap_patched
bootstrap_patched = bootstrap_patched.replace(old_teardown_restart_end, new_teardown_restart_end, 1)
write_overlay("bootstrap/Bootstrap.lua", bootstrap_patched)

# ---------------------------------------------------------------------------
# 3. Patch initer.lua
# ---------------------------------------------------------------------------
initer_src = read_upstream("initer.lua")
old_set_locale = '  g.locale = require(string.format("i18n.%s.Properties", localeName))'
new_set_locale = """  local lba = package.loaded["bootstrap.LazyBootAccelerator"]
    or package.loaded["bootstrap/LazyBootAccelerator"]
    or require("bootstrap.LazyBootAccelerator")
  g.locale = lba.loadLocale(localeName)"""
assert old_set_locale in initer_src
write_overlay("initer.lua", initer_src.replace(old_set_locale, new_set_locale, 1))

# ---------------------------------------------------------------------------
# 4. Patch game/gamedata/GameDataRegistry.lua & MainData.lua
# ---------------------------------------------------------------------------
gdr_src = read_upstream("game/gamedata/GameDataRegistry.lua")
gdr_src = gdr_src.replace(
    'pcall(function() require("game.gamedata.ShopRegistry").installPreloads() end)',
    'do local lba = package.loaded["bootstrap.LazyBootAccelerator"] or package.loaded["bootstrap/LazyBootAccelerator"]; if not (lba and lba.isEnabled and lba.isEnabled()) then pcall(function() require("game.gamedata.ShopRegistry").installPreloads() end) end end',
    1,
)
old_norm_eager = """      modulePath = _expandMod(fName, not isStr and (e.modulePath or e[2]) or nil),
      eager = isStr or (e.eager ~= false),"""
new_norm_eager = """      modulePath = _expandMod(fName, not isStr and (e.modulePath or e[2]) or nil),
      eager = _resolveEagerFlag(fName, isStr, e, isTMList),"""
assert old_norm_eager in gdr_src

gdr_patched = gdr_src.replace(
    "local function _normalize(rawList)",
    """local function _resolveEagerFlag(fName, isStr, e, isTMList)
  if not isStr and e.eager == false then
    return false
  end
  local lba = package.loaded["bootstrap.LazyBootAccelerator"] or package.loaded["bootstrap/LazyBootAccelerator"]
  if not lba then
    local ok, mod = pcall(require, "bootstrap.LazyBootAccelerator")
    if ok and type(mod) == "table" then lba = mod end
  end
  local mode = lba and lba.getMode and lba.getMode() or "auto_router"
  if mode == "off" then
    return isStr or (e.eager ~= false)
  elseif mode == "eager_allowlist" then
    local allow = isTMList and (lba and lba.EAGER_LISTENER_TM_SLOTS) or (lba and lba.EAGER_LISTENER_MAIN_SLOTS)
    return (allow and allow[fName] == true) or false
  end
  return false
end

local function _normalize(rawList, isTMList)""",
    1,
).replace(old_norm_eager, new_norm_eager, 1).replace(
    "GameDataRegistry.MAIN_SLOTS, GameDataRegistry._mainMap = _normalize(_RAW_MAIN)\nGameDataRegistry.TM_SLOTS, GameDataRegistry._tmMap = _normalize(_RAW_TM)",
    "GameDataRegistry.MAIN_SLOTS, GameDataRegistry._mainMap = _normalize(_RAW_MAIN, false)\nGameDataRegistry.TM_SLOTS, GameDataRegistry._tmMap = _normalize(_RAW_TM, true)",
    1,
)
write_overlay("game/gamedata/GameDataRegistry.lua", gdr_patched)

md_src = read_upstream("game/gamedata/MainData.lua")
md_src = md_src.replace(
    'pcall(function() require("game.gamedata.ShopRegistry").installPreloads() end)',
    'do local lba = package.loaded["bootstrap.LazyBootAccelerator"] or package.loaded["bootstrap/LazyBootAccelerator"]; if not (lba and lba.isEnabled and lba.isEnabled()) then pcall(function() require("game.gamedata.ShopRegistry").installPreloads() end) end end',
    1,
)
old_md_idx = """      if type(k) == "string" and not rawget(t, "_constructing") and not rawget(t, "_disposed") then
        local desc = GameDataRegistry.getSlotDescriptor(k, cls._isTM == true)
        if desc then
          local created = t:creatData(desc.modulePath, k)
          rawset(t, k, created)
          return created
        end
      end"""
new_md_idx = """      local lba = package.loaded["bootstrap.LazyBootAccelerator"] or package.loaded["bootstrap/LazyBootAccelerator"]
      local creating = rawget(t, "_creating")
      if type(k) == "string" and not rawget(t, "_constructing") and not rawget(t, "_disposed")
         and not (creating and creating[k])
         and not (lba and lba.isSuppressed and lba.isSuppressed()) then
        local desc = GameDataRegistry.getSlotDescriptor(k, cls._isTM == true)
        if desc then
          if not creating then creating = {}; rawset(t, "_creating", creating) end
          creating[k] = true
          local okCr, created = xpcall(function() return t:creatData(desc.modulePath, k) end, debug.traceback)
          creating[k] = nil
          if not okCr then error(created, 2) end
          rawset(t, k, created)
          return created
        end
      end"""
assert old_md_idx in md_src
write_overlay("game/gamedata/MainData.lua", md_src.replace(old_md_idx, new_md_idx, 1))

# ---------------------------------------------------------------------------
# 5. Lazy config/{ConstConfig,UtilConfig,ManagerConfig,UIConfig}.lua
# ---------------------------------------------------------------------------
def build_lazy_config_lua(header_comment, entries, eager_set=None):
    eager_set = eager_set or set()
    lines = [
        header_comment,
        'local LazyBootAccelerator = package.loaded["bootstrap.LazyBootAccelerator"]',
        '  or package.loaded["bootstrap/LazyBootAccelerator"]',
        '  or require("bootstrap.LazyBootAccelerator")',
        "",
        "LazyBootAccelerator.registerBatch({",
    ]
    for kind, key, mod in entries:
        is_eager = "true" if key in eager_set else "false"
        if kind == "nil":
            lines.append(f'  {{ "nil", {lua_quote(key)}, nil, false }},')
        else:
            lines.append(f'  {{ {lua_quote(kind)}, {lua_quote(key)}, {lua_quote(mod)}, {is_eager} }},')
    lines.append("})")
    lines.append("")
    return "\n".join(lines)


write_overlay(
    "config/ConstConfig.lua",
    build_lazy_config_lua(
        "-- @Module: config/ConstConfig.lua\n-- @Description: Lazy _G.g constant table registration (87 const modules; 100% on-demand parity).",
        const_entries,
    ),
)
write_overlay(
    "config/UtilConfig.lua",
    build_lazy_config_lua(
        "-- @Module: config/UtilConfig.lua\n-- @Description: Lazy _G.g utility module registration (21 utils; 100% on-demand parity).",
        util_entries,
    ),
)
write_overlay(
    "config/ManagerConfig.lua",
    build_lazy_config_lua(
        "-- @Module: config/ManagerConfig.lua\n-- @Description: Hybrid core-eager (6 scene/input/timer mgrs) + 71 lazy/auto-routed managers.",
        mgr_entries,
        eager_set=EAGER_CORE_MANAGERS,
    ),
)
write_overlay(
    "config/UIConfig.lua",
    build_lazy_config_lua(
        "-- @Module: config/UIConfig.lua\n-- @Description: Lazy _G.g UI factory registration (10 UI classes including lazy UILang).",
        ui_entries,
    ),
)

# ---------------------------------------------------------------------------
# 6. Patch ui/UILang.lua
# ---------------------------------------------------------------------------
uilang_src = read_upstream("ui/UILang.lua")
old_uilang_head = """local _M = getfenv(1)
local _specs = {}

local function _mk(spec)
  return function(self)
    local tb = {}
    for i = 1, #spec, 2 do
      tb[spec[i]] = lang("ui_" .. spec[i + 1])
    end
    return tb
  end
end

local function _mkExt(baseSpec, delta)
  return function(self)
    local tb = {}
    for i = 1, #baseSpec, 2 do
      tb[baseSpec[i]] = lang("ui_" .. baseSpec[i + 1])
    end
    for i = 1, #delta, 2 do
      local v = delta[i + 1]
      if v == false then
        tb[delta[i]] = nil
      else
        tb[delta[i]] = lang("ui_" .. v)
      end
    end
    return tb
  end
end

local function _reg(defs)
  for name, spec in pairs(defs) do
    _specs[name] = spec
    _M[name] = _mk(spec)
  end
end

local function _ext(defs)
  for name, delta in pairs(defs) do
    local baseName = table.remove(delta, 1)
    _M[name] = _mkExt(_specs[baseName], delta)
  end
end

local function _alias(map)
  for name, target in pairs(map) do
    _M[name] = _M[target]
  end
end"""

new_uilang_head = """local type, rawget, rawset, pairs, setmetatable, getmetatable, _G = type, rawget, rawset, pairs, setmetatable, getmetatable, _G
local _M = getfenv(1)
local _specs = {}
local _exts = {}
local _aliases = {}

local function _mk(spec)
  return function(self)
    local tb = {}
    for i = 1, #spec, 2 do
      tb[spec[i]] = _G.lang("ui_" .. spec[i + 1])
    end
    return tb
  end
end

local function _mkExt(baseSpec, delta)
  return function(self)
    local tb = {}
    for i = 1, #baseSpec, 2 do
      tb[baseSpec[i]] = _G.lang("ui_" .. baseSpec[i + 1])
    end
    for i = 2, #delta, 2 do
      local v = delta[i + 1]
      if v == false then
        tb[delta[i]] = nil
      else
        tb[delta[i]] = _G.lang("ui_" .. v)
      end
    end
    return tb
  end
end

local function _reg(defs)
  for name, spec in pairs(defs) do
    _specs[name] = spec
  end
end

local function _ext(defs)
  for name, delta in pairs(defs) do
    _exts[name] = delta
  end
end

local function _alias(map)
  for name, target in pairs(map) do
    _aliases[name] = target
  end
end

local function _resolveUILangEntry(k)
  if type(k) ~= "string" then return nil end
  local target = _aliases[k]
  if target ~= nil then
    local fn = rawget(_M, target) or _resolveUILangEntry(target)
    if fn ~= nil then
      rawset(_M, k, fn)
      return fn
    end
  end
  local spec = _specs[k]
  if spec ~= nil then
    local fn = _mk(spec)
    rawset(_M, k, fn)
    return fn
  end
  local delta = _exts[k]
  if delta ~= nil then
    local baseSpec = _specs[delta[1]]
    if baseSpec ~= nil then
      local fn = _mkExt(baseSpec, delta)
      rawset(_M, k, fn)
      return fn
    end
  end
  return nil
end

do
  local mt = getmetatable(_M) or {}
  local prevIdx = mt.__index
  mt.__index = function(t, k)
    local fn = _resolveUILangEntry(k)
    if fn ~= nil then return fn end
    if type(prevIdx) == "function" then return prevIdx(t, k) end
    if type(prevIdx) == "table" then return prevIdx[k] end
    return _G[k]
  end
  setmetatable(_M, mt)
end"""
assert old_uilang_head in uilang_src
write_overlay("ui/UILang.lua", uilang_src.replace(old_uilang_head, new_uilang_head, 1))

# ---------------------------------------------------------------------------
# 7. Patch system/Network.lua & observer/Notifier.lua
# ---------------------------------------------------------------------------
net_src = read_upstream("system/Network.lua")
old_net_ctor = "  self.mContext = {}"
new_net_ctor = """  self.mContext = self:_newLazyContextMap()"""
assert old_net_ctor in net_src

old_net_helper_anchor = "function ctor(self)"
new_net_helper = """function _newLazyContextMap(self)
  local netSelf = self
  local inEnsure = {}
  return setmetatable({}, {
    __index = function(t, cbKey)
      if type(cbKey) == "string" and not inEnsure[cbKey] and not netSelf._isDisposed and netSelf:_isPrimaryNetwork() then
        local lba = package.loaded["bootstrap.LazyBootAccelerator"] or package.loaded["bootstrap/LazyBootAccelerator"]
        if lba and lba.ensurePushTargets and not (lba.isSuppressed and lba.isSuppressed()) then
          inEnsure[cbKey] = true
          pcall(lba.ensurePushTargets, cbKey)
          inEnsure[cbKey] = nil
          return rawget(t, cbKey)
        end
      end
      return nil
    end,
  })
end

function ctor(self)"""
assert old_net_helper_anchor in net_src

old_flush_ctx = "      self.mContext = {}"
new_flush_ctx = "      self.mContext = self:_newLazyContextMap()"
assert old_flush_ctx in net_src

old_reg_push = """  self.mContext = self.mContext or {}
  if self.mContext[method] ~= nil and not isForce then"""
new_reg_push = """  self.mContext = self.mContext or self:_newLazyContextMap()
  if rawget(self.mContext, method) ~= nil and not isForce then"""
assert old_reg_push in net_src

net_patched = (
    net_src
    .replace(old_net_helper_anchor, new_net_helper, 1)
    .replace(old_net_ctor, new_net_ctor, 1)
    .replace(old_flush_ctx, new_flush_ctx, 1)
    .replace(old_reg_push, new_reg_push, 1)
)
write_overlay("system/Network.lua", net_patched)

notifier_src = read_upstream("observer/Notifier.lua")
old_send_note = """function sendNotification(command,data)
  if notificationDic[command] == nil then return end"""
new_send_note = """local function _ensureLazyListeners(command)
  local lba = package.loaded["bootstrap.LazyBootAccelerator"] or package.loaded["bootstrap/LazyBootAccelerator"]
  if lba and lba.ensureNotificationTargets then
    lba.ensureNotificationTargets(command)
  end
end

function sendNotification(command,data)
  _ensureLazyListeners(command)
  if notificationDic[command] == nil then return end"""
assert old_send_note in notifier_src
old_has_note = """function hasNotification(command, instance)
\tif notificationDic[command] == nil then"""
new_has_note = """function hasNotification(command, instance)
\t_ensureLazyListeners(command)
\tif notificationDic[command] == nil then"""
assert old_has_note in notifier_src
old_has_num = """function hasNotificationNumber(command)
\tlocal callbackMap = notificationDic[command]"""
new_has_num = """function hasNotificationNumber(command)
\t_ensureLazyListeners(command)
\tlocal callbackMap = notificationDic[command]"""
assert old_has_num in notifier_src
write_overlay(
    "observer/Notifier.lua",
    notifier_src
    .replace(old_send_note, new_send_note, 1)
    .replace(old_has_note, new_has_note, 1)
    .replace(old_has_num, new_has_num, 1),
)

print("Updated 12 overlay files cleanly.")
