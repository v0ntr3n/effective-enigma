-- /home/spark/tmp_build/ambitious_campaign/pillar_4_invariants/lua_runtime_dumper.lua
-- Executes directly inside LuaJIT 2.1 against /home/spark/tmp_build/repos_work/lua_scripts
-- and compiled Amf3Module.cpp (amf3.so) to extract exact runtime ground truth (0 regex guessing).

local SCRIPT_ROOT = "/home/spark/tmp_build/repos_work/lua_scripts"
local OUT_JSON    = "/home/spark/tmp_build/ambitious_campaign/pillar_4_invariants/lua_runtime_facts.json"

package.path  = SCRIPT_ROOT .. "/?.lua;" .. SCRIPT_ROOT .. "/?/init.lua;" .. package.path
package.cpath = "/home/spark/tmp_build/ambitious_campaign/pillar_4_invariants/?.so;" .. package.cpath

local amf3_native = require("amf3")
local Bootstrap   = require("bootstrap.Bootstrap")
local Headless    = require("bootstrap.HeadlessStubs")

Bootstrap.installLuaShims()
Headless.installBitOps(require)
Bootstrap.initGlobals({ mode = "client" })
Bootstrap.installPackageSeeall()
Bootstrap.installRequire({ mode = "client" })

-- Capture fatals/warnings instead of aborting
local captured_fatals = {}
_G.Logger = {
  showFatal   = function(msg, ...)
    local ok, s = pcall(string.format, tostring(msg), ...)
    captured_fatals[#captured_fatals + 1] = ok and s or tostring(msg)
  end,
  showError   = function() end,
  showWarning = function() end,
  showTrace   = function() end,
  showDebug   = function() end,
}

-- Minimal Cocos/UI dummy classes so UI/Manager/Reader modules load cleanly
local dummy_mt
dummy_mt = {
  __index = function(_, k)
    if k == "create" or k == "sharedDirector" or k == "sharedConfigurationManager"
       or k == "sharedTextureCache" or k == "sharedNotificationCenter" or k == "getInstance" then
      return function() return setmetatable({}, dummy_mt) end
    end
    if k == "getTable" then
      return function(_, dbPath, tblName)
        return nil
      end
    end
    if k == "getPriorityByType" then return function() return -128 end end
    if k == "getGemOpenLevel" then return function() return 999 end end
    if k == "getRowById" then return function() return { require_lv = 999 } end end
    return function() return setmetatable({}, dummy_mt) end
  end
}
local function makeDummy() return setmetatable({}, dummy_mt) end

for _, cname in ipairs({
  "CCNode", "CCLayer", "CCScene", "CCSprite", "CCDirector", "CCTextureCache",
  "CCNotificationCenter", "CCConfigurationManager", "CConfigurationManager",
  "TouchGroup", "Layout", "Widget", "ImageView", "Button", "Label", "CCArray",
  "CCFadeOut", "CCFadeIn", "CCRepeatForever", "CCSequence", "AudioEngine",
}) do
  _G[cname] = _G[cname] or makeDummy()
end
_G.ccp  = _G.ccp  or function(x, y) return { x = x, y = y } end
_G.ccc3 = _G.ccc3 or function(r, g, b) return { r = r, g = g, b = b } end
_G.CCSize = _G.CCSize or function(w, h) return { width = w, height = h } end
_G.tolua = _G.tolua or {
  isnull = function(x) return x == nil end,
  cast   = function(x) return x end,
  type   = function(x) return type(x) end,
  getpeer = function(x) return type(x) == "table" and x or nil end,
}

require("config.FunctionConfig")
require("observer.Notifier")

local TMContext = require("core.TMContext")
TMContext.installAllAliases()

-- Load Consts
g.itemConsts       = require("game.consts.ItemConsts")
g.itemQualityConst = require("game.consts.ItemQualityConst")
g.shopConst        = require("game.consts.ShopConst")
g.shopConst_TM     = require("game.game_TM.consts_TM.ShopConst")
g.netConst         = require("game.consts.NetConst")
g.netConst_TM      = require("game.game_TM.consts_TM.NetConst")
g.panelNameConst   = require("game.consts.PanelNameConst")
g.panelNameConst_TM = require("game.game_TM.consts_TM.PanelNameConst")
g.sceneNameConst   = require("game.consts.SceneNameConst")
g.sceneNameConst_TM = require("game.game_TM.consts_TM.SceneNameConst")
g.openSwitchConst  = require("game.consts.OpenSwitchConst")
g.openSwitchConst_TM = require("game.game_TM.consts_TM.OpenSwitchConst")
g.noteConst        = require("game.consts.NoteConst")
g.noteConst_TM     = require("game.game_TM.consts_TM.NoteConst")
g.menuConst        = require("game.consts.MenuConst")
g.menuConst_TM     = require("game.game_TM.consts_TM.MenuConst")
g.priceTypeConst   = require("game.consts.PriceTypeConst")
g.resPathConst     = require("game.consts.ResPathConst")
g.config           = { designSize = { width = 1136, height = 640 }, visibleSize = { width = 1136, height = 640 } }
g.touchPriorityManager = makeDummy()
g.layerManager     = { panelLayer = makeDummy(), sceneLayer = makeDummy() }
g.loadingManager   = makeDummy()
g.timeManager      = { getServerTime = function() return 1700000000 end }
g.fixedTimeRefreshDataManager = { regNeedRefreshData = function() end, unregNeedRefreshData = function() end, regNeedRefreshDataNoDelay = function() end, unregNeedRefreshDataNoDelay = function() end }
g.network          = { regPushCallback = function() end, sendMsg = function() end }
g.SDKUtil          = { getAppleReviewState = function() return false end }

local BagConsts = require("game.modules.bag.BagConst.BagConsts")
local ShopRegistry = require("game.gamedata.ShopRegistry")
ShopRegistry.installPreloads()
local DbSchemaRegistry = require("game.dbReader.DbSchemaRegistry")
DbSchemaRegistry.installPreloads()

-- 1. Extract const tables cleanly via TMContext.extractConstEntries
local result = {}
result.itemConsts       = TMContext.extractConstEntries(g.itemConsts)
result.bagConsts        = TMContext.extractConstEntries(BagConsts)
result.shopConst        = TMContext.extractConstEntries(g.shopConst)
result.shopConst_TM     = TMContext.extractConstEntries(g.shopConst_TM)
result.netConst         = TMContext.extractConstEntries(g.netConst)
result.netConst_TM      = TMContext.extractConstEntries(g.netConst_TM)
result.panelNameConst   = TMContext.extractConstEntries(g.panelNameConst)
result.panelNameConst_TM = TMContext.extractConstEntries(g.panelNameConst_TM)
result.sceneNameConst   = TMContext.extractConstEntries(g.sceneNameConst)
result.sceneNameConst_TM = TMContext.extractConstEntries(g.sceneNameConst_TM)
result.priceTypeConst   = TMContext.extractConstEntries(g.priceTypeConst)

-- 2. DatabaseManager & DatabaseManager_TM reader resolution
local DatabaseManager    = require("game.manager.DatabaseManager")
local DatabaseManager_TM = require("game.game_TM.manager_TM.DatabaseManager")

local function inspectReaderInstance(r)
  if type(r) ~= "table" then return nil end
  local cfg = nil
  if type(r.getDBNameConfig) == "function" then
    local ok, c = pcall(r.getDBNameConfig, r)
    if ok and type(c) == "table" then cfg = c end
  end
  if not cfg and type(r._dBNameConfig) == "table" then cfg = r._dBNameConfig end
  if not cfg and type(r._dbConfig) == "table" then cfg = r._dbConfig end
  return {
    class_name = tostring(r._NAME or ""),
    db   = cfg and tostring(cfg.databaseName or "") or nil,
    tbl  = cfg and tostring(cfg.tableName or "") or nil,
  }
end

local dbm_ins = DatabaseManager:ins()
local main_readers = {}
local main_reader_count = 0
for field, spec in pairs(DatabaseManager.READER_SPECS) do
  main_reader_count = main_reader_count + 1
  captured_fatals = {}
  local ok, inst = pcall(function() return dbm_ins[field] end)
  if ok and inst ~= nil then
    local info = inspectReaderInstance(inst)
    info.ok = true
    info.fatals = captured_fatals
    main_readers[field] = info
  else
    main_readers[field] = { ok = false, err = tostring(inst), fatals = captured_fatals }
  end
end
result.main_readers = main_readers
result.main_reader_count = main_reader_count

local dbm_tm_ins = DatabaseManager_TM:ins()
local tm_readers = {}
local tm_reader_count = 0
for field, spec in pairs(DatabaseManager_TM.READER_SPECS) do
  tm_reader_count = tm_reader_count + 1
  captured_fatals = {}
  local ok, inst = pcall(function() return dbm_tm_ins[field] end)
  if ok and inst ~= nil then
    local info = inspectReaderInstance(inst)
    info.ok = true
    info.fatals = captured_fatals
    tm_readers[field] = info
  else
    tm_readers[field] = { ok = false, err = tostring(inst), fatals = captured_fatals }
  end
end
result.tm_readers = tm_readers
result.tm_reader_count = tm_reader_count

local schema_readers = {}
local schema_count = 0
for sname, sspec in pairs(DbSchemaRegistry.SCHEMAS) do
  schema_count = schema_count + 1
  local ok, cls = pcall(require, "game.dbReader." .. sname)
  local inst_ok, info = false, nil
  if ok and type(cls) == "table" and type(cls.new) == "function" then
    local ok2, inst = pcall(cls.new, cls)
    if ok2 and type(inst) == "table" then
      inst_ok = true
      info = inspectReaderInstance(inst)
    else
      info = { err = tostring(inst) }
    end
  else
    info = { err = tostring(cls) }
  end
  schema_readers[sname] = {
    db = sspec.db,
    tbl = sspec.table,
    inst_ok = inst_ok,
    resolved = info,
  }
end
result.schema_readers = schema_readers
result.schema_count = schema_count

-- 3. ItemFactory & ItemFactory_TM readerMap, classMap, and boundary evaluation
local spy_dbm = setmetatable({}, {
  __index = function(_, k) return { __reader_key = k } end
})
g.databaseManager = spy_dbm
g.databaseManager_TM = spy_dbm

local ItemFactory    = require("game.struct.item.ItemFactory")
local ItemFactory_TM = require("game.game_TM.struct_TM.item.ItemFactory")
local if_main = ItemFactory:new()
local if_tm   = ItemFactory_TM:new()

local function dumpItemFactoryMaps(inst)
  local rmap = inst:getReadMap()
  local cmap = inst:getClassMap()
  local out_r, out_c = {}, {}
  for k, v in pairs(rmap) do
    out_r[tostring(k)] = type(v) == "table" and v.__reader_key or tostring(v)
  end
  for k, v in pairs(cmap) do
    out_c[tostring(k)] = type(v) == "table" and tostring(v._NAME or "table") or tostring(v)
  end
  return { readerMap = out_r, classMap = out_c }
end

result.itemFactory_main = dumpItemFactoryMaps(if_main)
result.itemFactory_tm   = dumpItemFactoryMaps(if_tm)

-- Restore real DatabaseManager instances
g.databaseManager    = dbm_ins
g.databaseManager_TM = dbm_tm_ins

-- Probe ItemFactory:getItemTypeByTid across all interval endpoints!
local probe_boundaries = {
  0, 1, 10000, 10001, 20000, 20001, 30000, 30001, 40000, 40001, 50000, 50001, 60000, 60001,
  80000, 80001, 90000, 90001, 100000, 100001, 180000, 180001, 200000, 200001, 300000, 300001,
  400000, 400001, 500000, 500001, 600000, 600001, 700000, 700001, 800000, 800001, 900000, 900001,
  1000000, 1000001, 1100000, 1100001, 1200000, 1200001, 1300000, 1300001, 1400000, 1400001,
  1500000, 1500001, 1600000, 1600001, 1700000, 1700001, 1800000, 1800001, 1850000, 1850001,
  1900000, 1900001, 2000000, 2000001, 3100000, 3100001, 3200000, 3200001, 3300000, 3300001,
  3400000, 3400001, 3500000, 3500001, 3600000, 3600001, 3700000, 3700001, 3800000, 3800001,
  3900000, 3900001, 4000000, 4000001, 4100000, 4100001, 4200000, 4200001, 4300000, 4300001,
  4400000, 4400001, 4500000, 4500001, 4600000, 4600001, 4700000, 4700001, 4800000, 4800001,
  4900000, 4900001, 5000000, 5000001, 5200000, 5200001, 5300000, 5300001, 5400000, 5400001,
  5500000, 5500001, 5600000, 5600001, 5700000, 5700001, 100000000, 400000000, 400000001,
  500000000, 500000001
}

local tid_eval_main, tid_eval_tm = {}, {}
for _, tid in ipairs(probe_boundaries) do
  if_main.typeMap = {}
  captured_fatals = {}
  local t_m = if_main:getItemTypeByTid(tid)
  tid_eval_main[tostring(tid)] = { itemType = t_m, fatal = (#captured_fatals > 0) and captured_fatals[1] or nil }

  if_tm.typeMap = {}
  captured_fatals = {}
  local t_tm = if_tm:getItemTypeByTid(tid)
  tid_eval_tm[tostring(tid)] = { itemType = t_tm, fatal = (#captured_fatals > 0) and captured_fatals[1] or nil }
end
result.tid_eval_main = tid_eval_main
result.tid_eval_tm   = tid_eval_tm

-- 4. BagData & BagData_TM inspection
g.mainData = { userdata = { pet_close = false, godArm_close = false, yanwu_close = false, bindSetter = function() end }, openSwitchData = { isAlreadyOpen = function() return false end } }
g.mainData_TM = { userdata = { pet_close = false, godArm_close = false, yanwu_close = false, bindSetter = function() end }, openSwitchData = { isAlreadyOpen = function() return false end } }
g.itemFactory = if_main
g.itemFactory_TM = if_tm

local BagData    = require("game.gamedata.BagData")
local BagData_TM = require("game.game_TM.gamedata_TM.BagData")
local bd_main = BagData:new()
bd_main:parseData({ gridStart = {}, gridMaxNum = {}, gridOpenTimes = {}, daily_use = {} })
local bd_tm = BagData_TM:new()
pcall(function() bd_tm:parseData({ gridStart = {}, gridMaxNum = {}, gridOpenTimes = {}, daily_use = {} }) end)

local function inspectBagData(bd)
  local mapNameLookup = {}
  for k, v in pairs(bd.bagItemsData or {}) do
    mapNameLookup[v] = k
  end
  local bagItemsKeys = {}
  for k, _ in pairs(bd.bagItemsData or {}) do
    bagItemsKeys[#bagItemsKeys + 1] = k
  end
  table.sort(bagItemsKeys)

  local byItemType = {}
  for cname, cval in pairs(result.itemConsts) do
    if string.sub(cname, 1, 10) == "ITEM_TYPE_" and type(cval) == "number" then
      local m = bd:getBagByItemType(cval)
      byItemType[cname] = { id = cval, bagKey = m and (mapNameLookup[m] or "unmapped_table") or nil }
    end
  end

  local gidChecks = {}
  for base = 0, 750000, 10000 do
    for _, off in ipairs({ 0, 1 }) do
      local gid = base + off
      local bt = bd:getBagTypeByGid(gid)
      local hasMap = (bt ~= nil and bd.bagItemsData and bd.bagItemsData[bt] ~= nil) or false
      gidChecks[tostring(gid)] = { bagType = bt, hasBagItemsData = hasMap }
    end
  end
  return {
    bagItemsDataKeys = bagItemsKeys,
    byItemType = byItemType,
    gidChecks = gidChecks,
  }
end

result.bagData_main = inspectBagData(bd_main)
result.bagData_tm   = inspectBagData(bd_tm)

-- 5. ShopRegistry & ShopManager (Mainline & TM)
local shop_specs = {}
for clsName, spec in pairs(ShopRegistry.SPECS) do
  shop_specs[clsName] = {
    shopTypeKey = spec.shopTypeKey,
    shopTypeId  = spec.shopTypeId,
    resolvedShopConst = result.shopConst[spec.shopTypeKey],
    resolvedShopConstTM = result.shopConst_TM[spec.shopTypeKey],
    dbReader    = spec.dbReader,
    rpc         = spec.rpc,
    buyNoteKey  = spec.buyNoteKey,
    refreshNoteKey = spec.refreshNoteKey,
    pureSpec    = spec.pureSpec,
    isTimedShop = spec.isTimedShop or false,
  }
end
result.shopRegistrySpecs = shop_specs

-- Inspect ShopManager.lua & game_TM/manager_TM/ShopManager.lua with spy databaseManager
local spy_shop_dbm = setmetatable({
  shopConfigReader = { getAllShopConfig = function() return {} end }
}, {
  __index = function(_, k) return { __reader_key = k } end
})
g.databaseManager = spy_shop_dbm
g.databaseManager_TM = spy_shop_dbm
local ShopManager = require("game.manager.ShopManager")
local sm_ins = ShopManager:ins()
local sm_map = {}
for shopId, r in pairs(sm_ins.dbShopItemReader or {}) do
  sm_map[tostring(shopId)] = {
    reader = type(r) == "table" and r.__reader_key or tostring(r),
    panel  = sm_ins.shopPanels[shopId],
    buyPanel = sm_ins.shopBuyPanel[shopId],
  }
end
result.shopManagerMain = sm_map

local okSmTm, ShopManager_TM = pcall(require, "game.game_TM.manager_TM.ShopManager")
if okSmTm and type(ShopManager_TM) == "table" then
  local okIns, sm_tm = pcall(ShopManager_TM.ins, ShopManager_TM)
  if okIns and type(sm_tm) == "table" then
    local sm_tm_map = {}
    for shopId, r in pairs(sm_tm.dbShopItemReader or {}) do
      sm_tm_map[tostring(shopId)] = {
        reader = type(r) == "table" and r.__reader_key or tostring(r),
        panel  = sm_tm.shopPanels and sm_tm.shopPanels[shopId] or nil,
        buyPanel = sm_tm.shopBuyPanel and sm_tm.shopBuyPanel[shopId] or nil,
      }
    end
    result.shopManagerTM = sm_tm_map
  end
end
g.databaseManager = dbm_ins
g.databaseManager_TM = dbm_tm_ins

-- 6. ModuleManager & ModuleManagerProxy
local ModuleManager = require("game.manager.ModuleManager")
g.moduleManager = ModuleManager
ModuleManager.initData()
local mm_entries = {}
for k, v in pairs(ModuleManager.moduleMap or {}) do
  local mode = "unknown"
  if v.openMode == ModuleManager.openScene then mode = "openScene"
  elseif v.openMode == ModuleManager.openPanel then mode = "openPanel"
  elseif v.openMode == ModuleManager.popupPanel then mode = "popupPanel"
  elseif type(v.openMode) == "function" then mode = "customFunc"
  end
  mm_entries[tostring(k)] = { openMode = mode, switchNode = v.switchNode, isFullScreen = v.isFullScreen }
end
result.moduleManagerMain = mm_entries

local okMmp, ModuleManagerProxy = pcall(require, "game.game_TM.manager_TM.ModuleManagerProxy")
if okMmp and type(ModuleManagerProxy) == "table" then
  local mmp = ModuleManagerProxy:ins()
  local mmp_entries = {}
  for k, v in pairs(mmp._moduleMap or {}) do
    local mode = "unknown"
    if v.openMode == ModuleManager.openScene then mode = "openScene"
    elseif v.openMode == ModuleManager.openPanel then mode = "openPanel"
    elseif v.openMode == ModuleManager.popupPanel then mode = "popupPanel"
    elseif type(v.openMode) == "function" then mode = "customFunc"
    end
    mmp_entries[tostring(k)] = { openMode = mode, switchNode = v.switchNode, isFullScreen = v.isFullScreen }
  end
  result.moduleManagerTM = mmp_entries
end

-- 7. TM Aliases runtime load test
local alias_mods = {
  modules     = require("core.tm_aliases_modules"),
  struct_data = require("core.tm_aliases_struct_data"),
  ui          = require("core.tm_aliases_ui"),
}
local alias_results = {}
for group, tbl in pairs(alias_mods) do
  for tm_path, base_path in pairs(tbl) do
    local okReq, modOrErr = pcall(require, tm_path)
    alias_results[tm_path] = {
      group = group,
      base_path = base_path,
      ok = okReq and type(modOrErr) == "table",
      _NAME = (okReq and type(modOrErr) == "table") and tostring(modOrErr._NAME or "") or nil,
      err = (not okReq) and tostring(modOrErr) or nil,
    }
  end
end
result.tmAliases = alias_results

-- 8. Amf3Module.cpp (amf3.so) live boundary & table encoding vectors
local function toHex(s)
  return (string.gsub(s, ".", function(c) return string.format("%02x", string.byte(c)) end))
end

local function inspectLuaTable(t)
  if type(t) ~= "table" then
    return { kind = type(t), val = (type(t) == "number" and string.format("%.17g", t) or tostring(t)) }
  end
  local entries = {}
  for k, v in pairs(t) do
    entries[#entries + 1] = {
      ktype = type(k),
      kval  = type(k) == "number" and string.format("%.17g", k) or tostring(k),
      vtype = type(v),
      vval  = type(v) == "number" and string.format("%.17g", v) or tostring(v),
    }
  end
  table.sort(entries, function(a, b)
    if a.ktype ~= b.ktype then return a.ktype < b.ktype end
    return a.kval < b.kval
  end)
  return { kind = "table", rawlen = #t, entries = entries }
end

local amf3_cases = {
  { name = "int_min_minus_1", val = -268435457 },
  { name = "int_min",         val = -268435456 },
  { name = "minus_1",         val = -1 },
  { name = "neg_zero",        val = -0.0 },
  { name = "zero",            val = 0 },
  { name = "int_max",         val = 268435455 },
  { name = "int_max_plus_1",  val = 268435456 },
  { name = "i32_max",         val = 2147483647 },
  { name = "i32_max_plus_1",  val = 2147483648 },
  { name = "u32_max",         val = 4294967295 },
  { name = "safe_int_max",    val = 9007199254740991 }, -- 2^53 - 1
  { name = "two_pow_53",      val = 9007199254740992 }, -- 2^53
  { name = "empty_table",     val = {} },
  { name = "dense_1_to_3",    val = { "a", "b", "c" } },
  { name = "zero_indexed_only", val = { [0] = "zero_only" } },
  { name = "zero_and_one_indexed", val = { [0] = "z", [1] = "one", [2] = "two" } },
  { name = "sparse_1_and_3",  val = { [1] = "first", [3] = "third" } },
  { name = "sparse_2_only",   val = { [2] = "second" } },
  { name = "mixed_dense_and_str", val = { [1] = 10, [2] = 20, foo = "bar" } },
  { name = "neg_and_float_keys", val = { [-1] = "neg", [1.5] = "frac" } },
  { name = "pure_assoc_map",  val = { alpha = 1, beta = "two" } },
  { name = "numeric_str_key_in_dense", val = { [1] = "num1", ["1"] = "str1" } },
}

local amf3_out = {}
for _, c in ipairs(amf3_cases) do
  local enc = amf3_native.encode(c.val)
  local dec, consumed = amf3_native.decode(enc)
  amf3_out[#amf3_out + 1] = {
    name     = c.name,
    hex      = toHex(enc),
    byte_len = #enc,
    consumed = consumed,
    orig     = inspectLuaTable(c.val),
    decoded  = inspectLuaTable(dec),
  }
end

-- Also test shared/diamond table reference encoding in Amf3Module.cpp vs Amf3WireCodec.h
local shared_leaf = { x = 42 }
local diamond = { a = shared_leaf, b = shared_leaf }
local diamond_enc = amf3_native.encode(diamond)
local diamond_dec = amf3_native.decode(diamond_enc)
amf3_out[#amf3_out + 1] = {
  name = "diamond_shared_object_ref",
  hex = toHex(diamond_enc),
  byte_len = #diamond_enc,
  same_ref_after_decode = (diamond_dec.a == diamond_dec.b),
}

local shared_arr = { 10, 20 }
local diamond_arr = { shared_arr, shared_arr }
local darr_enc = amf3_native.encode(diamond_arr)
local darr_dec = amf3_native.decode(darr_enc)
amf3_out[#amf3_out + 1] = {
  name = "diamond_shared_array_ref",
  hex = toHex(darr_enc),
  byte_len = #darr_enc,
  same_ref_after_decode = (darr_dec[1] == darr_dec[2]),
}

result.amf3_vectors = amf3_out

-- Serialize to JSON via Headless cjson shim
Headless.installCodecs(require)
local cjson = require("cjson")
local fp = assert(io.open(OUT_JSON, "wb"))
fp:write(cjson.encode(result))
fp:close()
print("Dumped lua_runtime_facts.json successfully! main_readers=", main_reader_count, "tm_readers=", tm_reader_count, "schemas=", schema_count)
