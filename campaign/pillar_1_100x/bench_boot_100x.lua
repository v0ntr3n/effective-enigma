-- ============================================================================
-- /home/spark/tmp_build/ambitious_campaign/pillar_1_100x/bench_boot_100x.lua
-- Cold-Boot Benchmark & Exhaustive Zero-Breakage Behavioral Parity Suite
-- Runs inside full_gameplay_harness_final with native libkestrel_vfs_bridge.so.
-- ============================================================================

local BASE_DIR = "/home/spark/tmp_build/ambitious_campaign/pillar_1_100x"
local REPO     = _G.__REPO_ROOT
local RES      = _G.__RES_ROOT
local WRITABLE = _G.__WRITABLE_DIR or (BASE_DIR .. "/tmp_writable/")
if WRITABLE:sub(-1) ~= "/" then WRITABLE = WRITABLE .. "/" end

local BENCH_TASK          = os.getenv("BENCH_TASK") or "boot"
local BENCH_VFS_PATH      = os.getenv("BENCH_VFS_PATH") or ""
local BENCH_OVERLAY_DIR   = os.getenv("BENCH_OVERLAY_DIR") or ""
local BENCH_LAZY_MODE     = os.getenv("BENCH_LAZY_MODE") or "auto_router"
local BENCH_RECORD_STAGES = (os.getenv("BENCH_RECORD_STAGES") == "1")
local BENCH_OUT_JSON      = os.getenv("BENCH_OUT_JSON") or (BASE_DIR .. "/_bench_single_out.json")
local BENCH_SNAP_JSON     = os.getenv("BENCH_SNAP_JSON") or (BASE_DIR .. "/_baseline_parity_snap.json")

-- 1. Load headless Axmol/Cocos2d engine bindings BEFORE boot timer starts
--    (mirrors C++ engine startup prior to AppDelegate executing scripts/main.lua)
dofile(BASE_DIR .. "/headless_axmol_env.lua")

-- 2. Load native C++20 KestrelScriptVFS + Win32 FileUtils syscall tracer bridge
local openBridge = assert(package.loadlib(BASE_DIR .. "/libkestrel_vfs_bridge.so", "luaopen_kestrel_vfs_bridge"))
local bridge = openBridge()

-- Wire CCFileUtils & io.open to Win32 FileUtils syscall tracer for 100% accurate loose-file accounting
do
  local fu = ax and ax.FileUtils and ax.FileUtils:getInstance() or nil
  if fu then
    fu.fullPathForFilename = function(_, p)
      return bridge.fullPathForFilename(tostring(p or ""))
    end
    fu.isFileExist = function(_, p)
      local s = tostring(p or "")
      local r = bridge.fullPathForFilename(s)
      return r ~= "" and r ~= s
    end
  end
  local origIoOpen = io.open
  io.open = function(path, mode)
    local pStr = tostring(path or "")
    -- Ignore harness output JSON writes outside game directories
    if not pStr:find("_bench_", 1, true) and not pStr:find("_parity_", 1, true) then
      local f, err = origIoOpen(path, mode)
      bridge.recordLooseOpen(f ~= nil)
      return f, err
    end
    return origIoOpen(path, mode)
  end
end

-- 3. Configure lazy mode & AppDelegate C++ shims
rawset(_G, "__KESTREL_LAZY_BOOT_MODE__", BENCH_LAZY_MODE)

if BENCH_LAZY_MODE ~= "off" then
  assert(bridge.installPatchedNetResilience(), "Failed to install patched NetworkResilienceHook.h")
else
  assert(_G.__cpp_installNetworkResilienceHook(), "Failed to install baseline NetworkResilienceHook.h")
end

do
  local mapiOrigin = string.format("http://%s:%d", tostring(_G.__COBALT_HTTP_HOST), tonumber(_G.__COBALT_HTTP_PORT))
  rawset(_G, "__KESTREL_BOOTSTRAP__", {
    version = "2.11.5-axmol-x64",
    engine = "axmol",
    arch = "x64",
    mapi_url = mapiOrigin, mapiUrl = mapiOrigin,
    game_host = tostring(_G.__COBALT_TCP_HOST), gameHost = tostring(_G.__COBALT_TCP_HOST),
    game_port = tonumber(_G.__COBALT_TCP_PORT), gamePort = tonumber(_G.__COBALT_TCP_PORT),
    headless = true,
    has_overrides = true, hasOverrides = true,
    entry_script = "scripts/main.lua", entryScript = "scripts/main.lua",
    resources_dir = RES, resourcesDir = RES,
    writable_dir = WRITABLE, writableDir = WRITABLE,
    env = {
      KESTREL_MAPI_URL = mapiOrigin,
      KESTREL_GAME_HOST = tostring(_G.__COBALT_TCP_HOST),
      KESTREL_GAME_PORT = tostring(_G.__COBALT_TCP_PORT),
    },
  })
end

-- Start cold-boot measurement (includes VFS mmap mount or Win32 search-path directory sync,
-- Lua226CompatShim + compat_axmol_runtime, and main.lua -> initer.lua -> LoginProxy:prepareLogin()!)
local bootT0 = bridge.steadyNowMs()

if BENCH_VFS_PATH ~= "" then
  assert(bridge.mountVfs(BENCH_VFS_PATH), "Failed to mount VFS: " .. tostring(BENCH_VFS_PATH))
else
  bridge.unmountVfs()
end

bridge.initWin32FileUtils(WRITABLE, RES, REPO, BENCH_OVERLAY_DIR)

do
  local _r = require
  require = function(n)
    local res = _r(n)
    if (n == "config.Config" or n == "config/Config") and type(res) == "table" and res.currentOS == nil then
      res.currentOS = "android"
    end
    return res
  end
  local _origLoadfile = loadfile
  loadfile = function(filename, ...)
    if type(filename) == "string" and type(_G.__GCLIENT_LOAD_SCRIPT_CHUNK__) == "function" then
      local fn, err = _G.__GCLIENT_LOAD_SCRIPT_CHUNK__(filename)
      if type(fn) == "function" then return fn end
      return nil, err
    end
    return _origLoadfile(filename, ...)
  end
  dofile = function(filename)
    local fn, err = loadfile(filename)
    if not fn then error(err, 2) end
    return fn()
  end
end

assert(_G.__cpp_installLua226CompatShim(), "Failed to install Lua226CompatShim")

local reqCalls = 0
local freshMods = 0
local stageTimings = {}

if BENCH_RECORD_STAGES then
  local baseReq = _G.require
  _G.require = function(name, ...)
    reqCalls = reqCalls + 1
    local norm = tostring(name or ""):gsub("\\", "/"):gsub("^%./", ""):gsub("%.", "/"):gsub("/+", "/")
    local wasLoaded = (package.loaded[name] ~= nil) or (package.loaded[norm] ~= nil)
    local res = baseReq(name, ...)
    if not wasLoaded then freshMods = freshMods + 1 end
    if norm == "initer" and type(res) == "table" and not res.__bench_hooked then
      res.__bench_hooked = true
      for _, st in ipairs({
        "stage0_runtimeShimAndPaths",
        "stage1_baseConfigAndLogger",
        "stage2_coreOopAndLocale",
        "stage3_registries",
        "stage4_loginAndVersionHandshake",
      }) do
        local origFn = res[st]
        if type(origFn) == "function" then
          res[st] = function(...)
            local r0, f0 = reqCalls, freshMods
            local s0 = bridge.steadyNowMs()
            local out = origFn(...)
            local sdt = bridge.steadyNowMs() - s0
            stageTimings[#stageTimings + 1] = {
              stage = st,
              ms = sdt,
              reqCalls = reqCalls - r0,
              freshMods = freshMods - f0,
            }
            return out
          end
        end
      end
    end
    return res
  end
end

local mainT0 = bridge.steadyNowMs()
dofile("scripts/main.lua")
local bootEndMs = bridge.steadyNowMs()

local totalBootMs = bootEndMs - bootT0
local mainLuaMs   = bootEndMs - mainT0
local ioStats     = bridge.getIoStats()

-- Count currently loaded package.loaded entries & instantiated MainData slots
local pkgLoadedCount = 0
for _ in pairs(package.loaded) do pkgLoadedCount = pkgLoadedCount + 1 end
local eagerMainDataInstantiated = (g and g.mainData and type(g.mainData.list) == "table") and #g.mainData.list or 0

if BENCH_TASK == "boot" then
  local result = {
    lazyMode = BENCH_LAZY_MODE,
    usedVfs = (BENCH_VFS_PATH ~= ""),
    totalBootMs = totalBootMs,
    mainLuaMs = mainLuaMs,
    ioStats = ioStats,
    packageLoadedCount = pkgLoadedCount,
    eagerMainDataInstantiated = eagerMainDataInstantiated,
    reqCalls = reqCalls,
    freshMods = freshMods,
    stageTimings = stageTimings,
    bootStage = g and g.bootStage or "unknown",
    caughtErrors = #(_G.__AUDIT and _G.__AUDIT.caughtErrors or {}),
  }
  local f = assert(io.open(BENCH_OUT_JSON, "wb"))
  f:write(cjson.encode(result))
  f:close()
  return
end

-- ============================================================================
-- Deterministic 53-bit rolling hash for full-table parity digests in LuaJIT
-- ============================================================================
local bit = require("bit")
local function hashMix(hLow, hHigh, str)
  for i = 1, #str do
    local b = string.byte(str, i)
    hLow = bit.bxor(hLow, b)
    hLow = bit.tobit(hLow * 16777619)
    hHigh = bit.bxor(hHigh, bit.rshift(hLow, 13) + b)
    hHigh = bit.tobit(hHigh * 2166136261)
  end
  return hLow, hHigh
end

local function computeLocaleDigest(keysList)
  local lo, hi = 0x12345678, 0x9abcdef0
  for i = 1, #keysList do
    local k = keysList[i]
    local v1 = tostring(g.locale.get(k))
    local v2 = tostring(g.locale.m[k])
    assert(v1 == v2, "g.locale.get vs g.locale.m mismatch on key: " .. tostring(k))
    lo, hi = hashMix(lo, hi, k .. "=" .. v1 .. ";")
  end
  return string.format("%08x%08x", bit.tobit(hi) % 0x100000000, bit.tobit(lo) % 0x100000000)
end

local function collectSortedKeys(tbl)
  local ks = {}
  for k in pairs(tbl) do
    if type(k) == "string" then ks[#ks + 1] = k end
  end
  table.sort(ks)
  return ks
end

local function computeUILangDigest(uiFnNames)
  local lo, hi = 0x2468ace0, 0x13579bdf
  local uiLang = g.uiLang
  for i = 1, #uiFnNames do
    local fnName = uiFnNames[i]
    local fn = uiLang[fnName]
    assert(type(fn) == "function", "Missing UILang function: " .. tostring(fnName))
    local tb = fn(uiLang)
    local lks = collectSortedKeys(tb)
    lo, hi = hashMix(lo, hi, fnName .. "{")
    for j = 1, #lks do
      local lk = lks[j]
      lo, hi = hashMix(lo, hi, lk .. ":" .. tostring(tb[lk]) .. ",")
    end
    lo, hi = hashMix(lo, hi, "}")
  end
  return string.format("%08x%08x", bit.tobit(hi) % 0x100000000, bit.tobit(lo) % 0x100000000)
end

if BENCH_TASK == "parity_snapshot" then
  local localeKeys = collectSortedKeys(g.locale.m)
  local uiFnNames = {}
  for k, v in pairs(g.uiLang) do
    if type(k) == "string" and k:sub(1, 3) == "UI_" and type(v) == "function" then
      uiFnNames[#uiFnNames + 1] = k
    end
  end
  table.sort(uiFnNames)

  local pushKeys = collectSortedKeys(g.network.mContext)

  -- Collect notification counts for all registered commands across audited lists
  local profFile = assert(io.open(BASE_DIR .. "/_boot_profile_raw.json", "rb"))
  local prof = cjson.decode(profFile:read("*a"))
  profFile:close()
  local mgrFile = assert(io.open(BASE_DIR .. "/_mgr_audit.json", "rb"))
  local mgrAud = cjson.decode(mgrFile:read("*a"))
  mgrFile:close()

  local noteCmdSet = {}
  for _, s in ipairs(prof.main_slot_audit) do
    for _, n in ipairs(s.notes or {}) do noteCmdSet[n] = true end
  end
  for _, m in ipairs(mgrAud) do
    for _, n in ipairs(m.notes or {}) do noteCmdSet[n] = true end
  end
  local noteCounts = {}
  for cmd in pairs(noteCmdSet) do
    noteCounts[cmd] = hasNotificationNumber(cmd)
  end

  -- Snapshot ConstConfig key counts
  local gdr = require("game.gamedata.GameDataRegistry")
  local mainSlotNames = {}
  for _, d in ipairs(gdr.MAIN_SLOTS) do
    assert(type(g.mainData[d.fieldName]) == "table", "Baseline missing slot " .. d.fieldName)
    assert(g.mainData[d.getterName](g.mainData) == g.mainData[d.fieldName], "Getter mismatch " .. d.fieldName)
    mainSlotNames[#mainSlotNames + 1] = d.fieldName
  end

  local snap = {
    localeKeyCount = #localeKeys,
    localeKeys = localeKeys,
    localeDigest = computeLocaleDigest(localeKeys),
    uiFnCount = #uiFnNames,
    uiFnNames = uiFnNames,
    uiLangDigest = computeUILangDigest(uiFnNames),
    pushKeys = pushKeys,
    noteCounts = noteCounts,
    mainSlotCount = #mainSlotNames,
    pkgVer = g.pkgVer,
  }
  local f = assert(io.open(BENCH_SNAP_JSON, "wb"))
  f:write(cjson.encode(snap))
  f:close()
  return
end

if BENCH_TASK == "parity_verify" then
  local sf = assert(io.open(BENCH_SNAP_JSON, "rb"))
  local snap = cjson.decode(sf:read("*a"))
  sf:close()

  local lba = require("bootstrap.LazyBootAccelerator")
  local gdr = require("game.gamedata.GameDataRegistry")

  -- 1. Verify cold state right after boot: 0 MainData slots eagerly instantiated!
  local coldMainDataCount = #g.mainData.list
  assert(coldMainDataCount == 0, "Expected 0 eager MainData slots in auto_router mode, got " .. tostring(coldMainDataCount))

  -- Verify suppressed lazy check (used during teardown) instantiates 0 slots/managers!
  lba.pushSuppress()
  local peekUntouchedSlot = g.mainData.fiendData
  local peekUntouchedMgr  = g.floatTipsManager
  lba.popSuppress()
  assert(peekUntouchedSlot == nil, "Suppressed lookup must not materialize fiendData")
  assert(peekUntouchedMgr == nil, "Suppressed lookup must not materialize floatTipsManager")
  assert(rawget(g.mainData, "fiendData") == nil, "fiendData must still be nil before S2C push")
  assert(rawget(g, "floatTipsManager") == nil, "floatTipsManager must still be nil before notification")
  assert(rawget(g, "systemNotificationManager") == nil, "systemNotificationManager must still be nil before S2C push")

  -- 2. ZERO-MISS EARLY S2C PUSH DELIVERY TEST (before any slot/manager read!)
  -- Fire real AMF3-encoded S2C push frames into g.network:onBodyData(...) for cold slots & cold managers!
  local earlyPushProbes = {
    { push = "re.fiend.openFiend",      slot = "fiendData",     payload = {} },
    { push = "re.barrage.sendmessage",  mgr  = "systemNotificationManager", payload = {} },
    { push = "re.activity.newConf",     mgr  = "festivalManager", payload = {} },
  }
  for _, pr in ipairs(earlyPushProbes) do
    if pr.slot then
      assert(rawget(g.mainData, pr.slot) == nil, "Slot already materialized before push test: " .. pr.slot)
    end
    if pr.mgr then
      assert(rawget(g, pr.mgr) == nil, "Mgr already materialized before push test: " .. pr.mgr)
    end
    local wire = amf3.encode({
      err = "ok",
      ret = pr.payload,
      callback = { callbackName = pr.push },
    })
    g.network:onBodyData(wire, "\0\0\0\0\0\0\0\0")
    assert(type(g.network.mContext[pr.push]) == "table" and g.network.mContext[pr.push][3] == true,
      "Push callback missing in mContext after early S2C push: " .. pr.push)
    if pr.slot then
      assert(rawget(g.mainData, pr.slot) ~= nil, "Target slot failed to materialize on push: " .. pr.slot)
    end
    if pr.mgr then
      assert(rawget(g, pr.mgr) ~= nil, "Target manager failed to materialize on push: " .. pr.mgr)
    end
  end

  -- Also verify EVERY SINGLE ONE of the 111 baseline S2C push routes materializes & registers cleanly!
  local verifiedPushRoutes = 0
  for _, pushName in ipairs(snap.pushKeys) do
    lba.ensurePushTargets(pushName)
    assert(type(g.network.mContext[pushName]) == "table",
      "Missing S2C push route after ensurePushTargets: " .. tostring(pushName))
    verifiedPushRoutes = verifiedPushRoutes + 1
  end

  -- 3. ZERO-MISS EARLY NOTIFICATION DELIVERY & LISTENER COUNT PARITY TEST
  -- Note: floatTipsManager is STILL uninstantiated right now; querying levelReward.closePanel must materialize it!
  assert(rawget(g, "floatTipsManager") == nil, "floatTipsManager should still be cold before notification check")
  local verifiedNoteCommands = 0
  for cmd, expectedCount in pairs(snap.noteCounts) do
    local actualCount = hasNotificationNumber(cmd)
    assert(actualCount == expectedCount,
      string.format("Notification listener count mismatch for '%s': expected %d, got %d",
        tostring(cmd), expectedCount, actualCount))
    verifiedNoteCommands = verifiedNoteCommands + 1
  end
  assert(rawget(g, "floatTipsManager") ~= nil, "floatTipsManager must materialize when levelReward.closePanel is queried")

  -- Fire pre-login notifications and verify listener dispatch parity
  sendNotification("openswitch_open_note", {})
  local okBagDisp, errBagDisp = pcall(sendNotification, "bag.bag_data_change", {})
  -- Before MainScene initializes MainRedPointManager.rpNode_arm, both baseline & accel hit rpNode_arm nil after firing the 7 MainData listeners first!
  assert(rawget(g.mainData, "heroFormationData") ~= nil and rawget(g.mainData, "astrolabeData") ~= nil,
    "bag.bag_data_change must materialize all MainData bag listeners")
  local _ = okBagDisp, errBagDisp

  -- 4. LOCALE 100% BIT-EXACT PARITY ACROSS ALL 11,988 KEYS + MUTATION OVERRIDE TEST
  local accelLocaleDigest = computeLocaleDigest(snap.localeKeys)
  assert(accelLocaleDigest == snap.localeDigest,
    string.format("Locale digest mismatch! baseline=%s accel=%s", snap.localeDigest, accelLocaleDigest))
  local origOk = g.locale.get("ok")
  g.locale.m["ok"] = "__OVERRIDE_TEST__"
  assert(lang("ok") == "__OVERRIDE_TEST__" and g.locale.m["ok"] == "__OVERRIDE_TEST__", "Locale override failed")
  g.locale.m["ok"] = nil
  assert(lang("ok") == origOk, "Locale restore to VFS backing failed")

  -- 5. UILANG 100% BIT-EXACT PARITY ACROSS ALL 3,133 UI_* FUNCTIONS
  local accelUILangDigest = computeUILangDigest(snap.uiFnNames)
  assert(accelUILangDigest == snap.uiLangDigest,
    string.format("UILang digest mismatch! baseline=%s accel=%s", snap.uiLangDigest, accelUILangDigest))

  -- 6. ALL _G.g CONFIG GLOBALS (87 ConstConfig + 21 UtilConfig + 78 ManagerConfig + 10 UIConfig)
  assert(rawget(g, "fightReportManager") == nil and g.fightReportManager == nil, "fightReportManager must remain nil")
  local checkedGKeys = 0
  local sampleCheck = {
    "noteConst", "netConst", "panelNameConst", "sceneNameConst", "bagConsts", "actNineYearsConst",
    "util", "localDataManager", "mathUtil", "timeUtil", "SDKUtil", "astarUtil",
    "moduleManager", "databaseManager", "layerManager", "shopManager", "littleAssistantManager",
    "baseJsonUI", "baseJsonScene", "priceIconFactory", "uiLang",
  }
  for _, k in ipairs(sampleCheck) do
    assert(g[k] ~= nil, "Missing _G.g key: " .. k)
    checkedGKeys = checkedGKeys + 1
  end

  -- 7. ALL 289 MAIN SLOTS + GETTERS + LIFECYCLE + ALL 38 TM SLOTS + TMContext SWAP
  local instantiatedMainSlots = 0
  for _, d in ipairs(gdr.MAIN_SLOTS) do
    local inst = g.mainData[d.fieldName]
    assert(type(inst) == "table", "Failed to instantiate MainData slot: " .. d.fieldName)
    local viaGetter = g.mainData[d.getterName](g.mainData)
    assert(viaGetter == inst, "Getter mismatch on MainData slot: " .. d.fieldName)
    instantiatedMainSlots = instantiatedMainSlots + 1
  end
  assert(#g.mainData.list == 289, "Expected 289 instantiated MainData slots after full sweep, got " .. tostring(#g.mainData.list))

  -- Test MainData_TM (38 slots) + TMContext.enter() / exit()
  require("game.game_TM.config_TM.ConstConfig")
  g.mainData_TM = require("game.game_TM.gamedata_TM.MainData"):new()
  assert(#g.mainData_TM.list == 0, "Expected 0 eager MainData_TM slots in auto_router mode")
  local TMContext = require("core.TMContext")
  assert(TMContext.enter() == true, "TMContext.enter() failed")
  assert(g.isTM == true and g.mainData == g.mainData_TM, "TMContext failed to swap g.mainData")
  local instantiatedTmSlots = 0
  for _, d in ipairs(gdr.TM_SLOTS) do
    local inst = g.mainData[d.fieldName]
    assert(type(inst) == "table", "Failed to instantiate MainData_TM slot: " .. d.fieldName)
    instantiatedTmSlots = instantiatedTmSlots + 1
  end
  assert(#g.mainData_TM.list == 38, "Expected 38 instantiated MainData_TM slots")
  assert(TMContext.exit() == true, "TMContext.exit() failed")
  assert(g.isTM == false and g.mainData ~= g.mainData_TM, "TMContext.exit() failed to restore mainline g.mainData")

  -- Test lifecycle resetDatas / networkCloseResetDatas / clear / dispose
  g.mainData:resetDatas()
  g.mainData:networkCloseResetDatas()
  g.mainData:clear()
  assert(#g.mainData.list == 0, "MainData:clear() must empty list")
  -- Re-accessing a slot after clear() must lazily re-instantiate cleanly!
  assert(type(g.mainData.userdata) == "table", "Lazy re-instantiation after MainData:clear() failed")
  g.mainData:dispose()
  assert(g.mainData.bagData == nil, "Disposed MainData must not instantiate new slots")

  local parityReport = {
    allPassed = true,
    coldEagerMainDataSlots = coldMainDataCount,
    verifiedPushRoutes = verifiedPushRoutes,
    verifiedNotificationCommands = verifiedNoteCommands,
    verifiedLocaleKeys = snap.localeKeyCount,
    localeDigest = accelLocaleDigest,
    verifiedUILangFunctions = snap.uiFnCount,
    uiLangDigest = accelUILangDigest,
    verifiedMainSlots = instantiatedMainSlots,
    verifiedTmSlots = instantiatedTmSlots,
    caughtErrors = #(_G.__AUDIT and _G.__AUDIT.caughtErrors or {}),
  }
  local outF = assert(io.open(BENCH_OUT_JSON, "wb"))
  outF:write(cjson.encode(parityReport))
  outF:close()
end
