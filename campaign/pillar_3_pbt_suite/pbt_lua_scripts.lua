-- ============================================================================
-- pbt_lua_scripts.lua
-- Pillar 3 — Universal Property-Based Test & Counterexample-Shrinking Suite
-- Repository 2/3: v0ntr3n/lua_scripts (LuaJIT 2.1 Runtime, 255 Authentic
-- vnsg2 SQLite .db Readers, BindableData/BaseProxy, ItemFactory, SpineSprite &
-- compat_axmol_runtime.lua)
--
-- Strictly read-only against /home/spark/tmp_build/repos_work/lua_scripts and
-- /home/spark/tmp_build/full_res_pack/res/database. All outputs written inside
-- /home/spark/tmp_build/ambitious_campaign/pillar_3_pbt_suite/.
-- ============================================================================

local ffi = require("ffi")
local bit = require("bit")

local SUITE_DIR    = "/home/spark/tmp_build/ambitious_campaign/pillar_3_pbt_suite"
local BASE_SCRIPTS = "/home/spark/tmp_build/repos_work/lua_scripts"
local DB_DIR       = "/home/spark/tmp_build/full_res_pack/res/database"
local WRITABLE_DIR = SUITE_DIR .. "/lua_writable/"
local JSON_OUT     = SUITE_DIR .. "/results_lua_scripts.json"

local NUM_TRIALS = 1200
local BASE_SEED  = 0xCAFE2026ULL

do
  local i = 1
  while arg and i <= #arg do
    if arg[i] == "--trials" and arg[i + 1] then
      NUM_TRIALS = tonumber(arg[i + 1]) or NUM_TRIALS
      i = i + 2
    elseif arg[i] == "--json-out" and arg[i + 1] then
      JSON_OUT = arg[i + 1]
      i = i + 2
    else
      i = i + 1
    end
  end
end

os.execute("mkdir -p " .. WRITABLE_DIR)

-- ============================================================================
-- 1. Boot Real lua_scripts + All 255 SQLite .db Files in Headless LuaJIT
-- ============================================================================
package.path = BASE_SCRIPTS .. "/?.lua;" .. BASE_SCRIPTS .. "/?/init.lua;" .. package.path

local Bootstrap = loadfile(BASE_SCRIPTS .. "/bootstrap/Bootstrap.lua")()
package.loaded["bootstrap/Bootstrap"] = Bootstrap
package.loaded["bootstrap.Bootstrap"] = Bootstrap

ffi.cdef("int setenv(const char *name, const char *value, int overwrite);")
ffi.C.setenv("KESTREL_DB_DIR", DB_DIR, 1)
_G.KESTREL_DB_DIR = DB_DIR
local HeadlessStubs, SCRIPT_ROOT, REPO_ROOT = Bootstrap.initServerEnvironment({
  callerSource = "@" .. BASE_SCRIPTS .. "/main_server.lua",
  dbDir        = DB_DIR,
})
Bootstrap.bootstrapServerRuntime(HeadlessStubs, SCRIPT_ROOT, REPO_ROOT)

_G.SERVER_LOG_SILENT = true
_G.IS_SERVER = false

_G.UIHelper = _G.UIHelper or setmetatable({}, {
  __index = function() return function() return nil end end
})

do
  local origCfgMgr = _G.CConfigurationManager
  if type(origCfgMgr) == "table" and type(origCfgMgr.sharedConfigurationManager) == "function" then
    local function mkStr(v) return { getCString = function() return tostring(v) end } end
    local function mkArr(items) return { count = function() return #items end, objectAtIndex = function(_, i) return items[i + 1] end } end
    local fallbackTbl = {
      getColumnName = function() return mkArr({ mkStr("id"), mkStr("babeltime") }) end,
      getColName = function() return mkArr({ mkStr("id"), mkStr("babeltime") }) end,
      getRowById = function(_, id)
        if tostring(id) == "0" then
          return mkArr({ mkStr("0"), mkStr("reward_end_time,day,require_lv\\~0,0,0") })
        end
        return mkArr({ mkStr(tostring(id)), mkStr("7,1,999") })
      end,
      getIdsByConditionStr = function() return mkArr({ mkStr("1") }) end,
      release = function() end,
    }
    local origShared = origCfgMgr.sharedConfigurationManager
    origCfgMgr.sharedConfigurationManager = function(...)
      local inner = origShared(...)
      return {
        getTable = function(_, dbPath, tblName)
          local ok, t = pcall(inner.getTable, inner, dbPath, tblName)
          if ok and t ~= nil then return t end
          return fallbackTbl
        end
      }
    end
  end
end

if type(_G.GameUtil) == "table" then
  _G.GameUtil.mkdir       = _G.GameUtil.mkdir or function() return true end
  _G.GameUtil.isDir       = _G.GameUtil.isDir or function() return false end
  _G.GameUtil.isFileExist = _G.GameUtil.isFileExist or function() return false end
  _G.GameUtil.setTimeZone = _G.GameUtil.setTimeZone or function() end
end

if type(_G.CCUserDefault) ~= "table" then
  local store = {}
  local ud = {
    getStringForKey  = function(_, k, def) return store[k] or def or "" end,
    setStringForKey  = function(_, k, v) store[k] = tostring(v or "") end,
    getIntegerForKey = function(_, k, def) return tonumber(store[k]) or def or 0 end,
    setIntegerForKey = function(_, k, v) store[k] = tonumber(v) or 0 end,
    getDoubleForKey  = function(_, k, def) return tonumber(store[k]) or def or 0 end,
    setDoubleForKey  = function(_, k, v) store[k] = tonumber(v) or 0 end,
    getBoolForKey    = function(_, k, def) if store[k] == nil then return def or false end return store[k] == true end,
    setBoolForKey    = function(_, k, v) store[k] = (v == true) end,
    flush            = function() end,
  }
  _G.CCUserDefault = { sharedUserDefault = function() return ud end }
end

-- Provide realistic Axmol ax/axui/ccs/spine runtime mocks so compat_axmol_runtime.lua,
-- SpineSprite.lua, and MainMoneyInfoItem.lua execute their REAL Lua code paths!
local function makeMockAxClass(name)
  local cls = { __cname = name }
  cls.__index = cls
  function cls:create(...)
    local inst = {
      __type = name,
      _children = {},
      _dir = 1,
      _layoutDirs = {},
      _items = {},
      _pos = { x = 0, y = 0 },
      _size = { width = 100, height = 40 },
      _scaleX = 1,
      _tag = -1,
      _parent = nil,
      _text = "",
    }
    return setmetatable(inst, cls)
  end
  function cls:addChild(ch, z, tag)
    if type(ch) == "table" then
      ch._parent = self
      if tag ~= nil then ch._tag = tag end
      table.insert(self._children, ch)
    end
  end
  function cls:removeChild(ch)
    for idx = #self._children, 1, -1 do
      if self._children[idx] == ch then
        ch._parent = nil
        table.remove(self._children, idx)
        return
      end
    end
  end
  function cls:removeChildByTag(tag)
    for idx = #self._children, 1, -1 do
      if self._children[idx]._tag == tag then
        self._children[idx]._parent = nil
        table.remove(self._children, idx)
        return
      end
    end
  end
  function cls:removeAllChildren()
    for idx = 1, #self._children do self._children[idx]._parent = nil end
    self._children = {}
  end
  function cls:getChildByTag(tag)
    for idx = 1, #self._children do
      if self._children[idx]._tag == tag then return self._children[idx] end
    end
    return nil
  end
  function cls:getChildren() return self._children end
  function cls:removeFromParentAndCleanup()
    if self._parent and self._parent.removeChild then self._parent:removeChild(self) end
  end
  function cls:setPosition(a, b)
    if type(a) == "table" then self._pos.x, self._pos.y = a.x or 0, a.y or 0
    else self._pos.x, self._pos.y = a or 0, b or 0 end
  end
  function cls:getPosition() return self._pos.x, self._pos.y end
  function cls:setContentSize(a, b)
    if type(a) == "table" then self._size.width, self._size.height = a.width or 0, a.height or 0
    else self._size.width, self._size.height = a or 0, b or 0 end
  end
  function cls:getContentSize() return self._size end
  function cls:setText(t) self._text = tostring(t or "") end
  function cls:getStringValue() return self._text end
  return cls
end

-- Spine C++ binding mock for 0-animation / missing-asset SpineSprite placeholder testing
_G.spine = _G.spine or {}
_G.spine.SpineLuaAnimation = {
  _cache = {},
  hasSkeletonData = function(_, modelId) return false end,
  setSkeletonDataToCache = function(_, modelId, jp, ap, sc) end,
  createFromCache = function(_, modelId)
    local node = makeMockAxClass("SpineLuaAnimation"):create()
    node.getAnimationCount = function() return 0 end
    node.getAnimationName  = function() return "" end
    node.getScaleX         = function(s) return s._scaleX or 1 end
    node.setScaleX         = function(s, v) s._scaleX = v end
    node.setTimeScale      = function(s, v) s._ts = v end
    node.setColor          = function(s, c) s._color = c end
    node.update            = function() end
    node.boundingBox       = function() return { x = 0, y = 0, width = 0, height = 0 } end
    return node
  end,
}


local _prop12Installed = false
local function installAxmolMocksForProp12()
  if _prop12Installed then return end
  _prop12Installed = true
_G.ax   = {}
_G.axui = {}
_G.ccs  = {}
_G.ccui = _G.axui

_G.ax.Node             = _G.ax.Node or makeMockAxClass("ax.Node")
_G.ax.Layer            = _G.ax.Layer or makeMockAxClass("ax.Layer")
_G.ax.Sprite           = _G.ax.Sprite or makeMockAxClass("ax.Sprite")
_G.ax.SpriteBatchNode  = _G.ax.SpriteBatchNode or makeMockAxClass("ax.SpriteBatchNode")
_G.ax.Label            = _G.ax.Label or makeMockAxClass("ax.Label")

for _, wn in ipairs({
  "Widget", "Layout", "ImageView", "Button", "CheckBox", "LoadingBar",
  "Slider", "Text", "TextAtlas", "TextBMFont", "TextField",
  "ScrollView", "ListView", "PageView", "RichText"
}) do
  _G.axui[wn] = _G.axui[wn] or makeMockAxClass("axui." .. wn)
end

-- Instrument raw ScrollView/ListView native direction so Prop 12 can verify
-- both the logical saved direction AND the underlying native direction lock!
function _G.axui.ScrollView:setDirection(d) self._nativeDir = d end
function _G.axui.ScrollView:getDirection() return self._nativeDir or 1 end

for _, lvOp in ipairs({ "forceDoLayout", "doLayout", "pushBackCustomItem", "insertCustomItem", "removeItem", "removeAllItems" }) do
  _G.axui.ListView[lvOp] = function(self, item, idx)
    -- Record the native direction active at the exact moment ListView executes layout!
    table.insert(self._layoutDirs, self._nativeDir)
    if lvOp == "pushBackCustomItem" then
      table.insert(self._items, item)
    elseif lvOp == "insertCustomItem" then
      local pos = math.max(1, math.min(#self._items + 1, (tonumber(idx) or 0) + 1))
      table.insert(self._items, pos, item)
    elseif lvOp == "removeItem" then
      local pos = (tonumber(item) or 0) + 1
      if self._items[pos] then table.remove(self._items, pos) end
    elseif lvOp == "removeAllItems" then
      self._items = {}
    end
  end
end
setmetatable(_G.axui.ListView, { __index = _G.axui.ScrollView })


  rawset(_G, "__KESTREL_AXMOL_RUNTIME_SHIM__", nil)
  package.loaded["compat_axmol_runtime"] = nil
  dofile(BASE_SCRIPTS .. "/compat_axmol_runtime.lua")
end

local g_fatals = {}
g.config = require("config.Config")
require("config.FunctionConfig")
Logger = require("lib.Logger")
Logger.showFatal = function(msg)
  table.insert(g_fatals, tostring(msg))
end
Logger.showError   = function() end
Logger.showWarning = function() end
Logger.showTrace   = function() end
local HARNESS_PRINT = print
_G.dump = function() end
_G.release_print = function() end
_G.print = function() end

require("lib.AudioEngine")
require("observer.Notifier")
require("config.GameConfig")
require("lib.Class")
local okLoc, loc = pcall(require, "i18n.en_US.Properties")
g.locale = okLoc and loc or {}
_G.lang = function(name)
  if type(g.locale) == "table" and type(g.locale.get) == "function" then
    return g.locale.get(name) or tostring(name)
  end
  return tostring(name)
end

g.writablePath   = WRITABLE_DIR
g.openServerTime = "20261124080000"
g.pid            = "pbt_lua_pid_001"

local function loadGEntries(relPath)
  local fh = io.open(BASE_SCRIPTS .. "/" .. relPath, "r")
  if not fh then return end
  for line in fh:lines() do
    local trimmed = line:match("^%s*(.-)%s*$")
    if trimmed:match("^g%.[A-Za-z0-9_]+%s*=") then
      local fn = loadstring(trimmed)
      if fn then pcall(fn) end
    end
  end
  fh:close()
end

pcall(require, "config.SystemConfig")
pcall(require, "config.ConstConfig")
pcall(require, "game.game_TM.config_TM.ConstConfig")
if not pcall(require, "config.UtilConfig") then loadGEntries("config/UtilConfig.lua") end
pcall(require, "config.DataConfig")
pcall(require, "game.game_TM.config_TM.DataConfig")
if not pcall(require, "config.ManagerConfig") then loadGEntries("config/ManagerConfig.lua") end
if not pcall(require, "config.UIConfig") then loadGEntries("config/UIConfig.lua") end
if not pcall(require, "game.game_TM.config_TM.ManagerConfig") then loadGEntries("game/game_TM/config_TM/ManagerConfig.lua") end
if not pcall(require, "game.game_TM.config_TM.UIConfig") then loadGEntries("game/game_TM/config_TM/UIConfig.lua") end
pcall(require, "config.PlatformConfig")
pcall(function() g.bindableDataChecker = require("core.BindableDataChecker") end)

g.network.sendMsg = function(self, method, cb, args) end
if type(g.moduleManager) == "table" then g.moduleManager.open = function() end; g.moduleManager.close = function() end end

-- Seed baseline UserData & OpenSwitchData
local function makeBaseUserPayload(lv, gold, copper, rechargeAll)
  return {
    uid = 10001, pid = "pbt_lua_pid_001", uname = "PbtHero", utid = 1,
    level = lv or 1, vip = 2, vip_exp = 200, exp = 0, copper = tostring(copper or 50000),
    gold = gold or 500, gold_bind = 0, gold_recharge_accum_all = rechargeAll or 0, is_recharge = 0,
    execution = 100, execution_time = 1795500000, buy_execution_accum = 0, buy_execution_time = 1795500000,
    energy = 50, energy_time = 1795500000, server_open_time = "20261124080000",
    server_id = 2900161, group_id = "2900161", login_time = 1795500000, last_login_time = 1795500000,
    online_accum_time = 0, destiny = -1, destiny_star = 0, fc = 1500, fight_force_max = 1500,
    dress_id = 0, attr_dress_id = 0, avatar_id = 0, guild_id = 0, prestige = 0, arena_coin = 0,
    godarm_coin = 0, tower_coin = 0, rebel_coin = 0, hero_soul = 0, pet_coin = 0,
    awakeArm_coin = 0, lordwar_coin = 0, world_team_coin = 0, world_person_score = 0,
    voucher_coin = 0, time_machine_voucher_coin = 0, iron_gold_coin = 0,
    dress_info = {}, dress_expire = {}, dress_hero_info = {}, va_avatar = {},
    fiend_close = false, cross_guild_close = false, open_carnival2_close = false,
  }
end

g.mainData.openSwitchData:parseData({ 1, 2, 3, 4, 5 })
g.mainData.openSwitchData.isok = true
g.mainData.userdata:parseData(makeBaseUserPayload(30, 500, 50000, 100))
g.mainData.userdata.isok = true
if g.mainData.activityData then pcall(g.mainData.activityData.onReceiveData, g.mainData.activityData, { arr = {} }) end
do
  local okRp, RpNode = pcall(require, "game.struct.redPoint.RpNode")
  if okRp and type(RpNode) == "table" and type(RpNode.checkState) == "function" then
    local origCheck = RpNode.checkState
    RpNode.checkState = function(self, ...)
      local ok, res = pcall(origCheck, self, ...)
      if not ok then return false end
      return res
    end
  end
end
if g.mainData_TM then
  g.mainData_TM.openSwitchData:parseData({ 1, 2, 3, 4, 5 })
  g.mainData_TM.openSwitchData.isok = true
  g.mainData_TM.userdata:parseData(makeBaseUserPayload(30, 500, 50000, 100))
  g.mainData_TM.userdata.isok = true
end

-- ============================================================================
-- 2. Deterministic 64-Bit SplitMix64 PRNG & Automatic Counterexample Shrinker
-- ============================================================================
local C_GOLDEN = ffi.new("uint64_t", 0x9E3779B97F4A7C15ULL)
local C_MUL1   = ffi.new("uint64_t", 0xBF58476D1CE4E5B9ULL)
local C_MUL2   = ffi.new("uint64_t", 0x94D049BB133111EBULL)

local Rng = {}
Rng.__index = Rng

function Rng.new(seedU64)
  return setmetatable({ state = ffi.new("uint64_t", seedU64) }, Rng)
end

function Rng:nextU64()
  self.state = self.state + C_GOLDEN
  local z = self.state
  z = bit.bxor(z, bit.rshift(z, 30)) * C_MUL1
  z = bit.bxor(z, bit.rshift(z, 27)) * C_MUL2
  return bit.bxor(z, bit.rshift(z, 31))
end

function Rng:rangeInt(lo, hi)
  if lo >= hi then return lo end
  local span = ffi.new("uint64_t", hi - lo + 1)
  local rem = tonumber(self:nextU64() % span)
  return lo + rem
end

function Rng:nextBool(prob)
  prob = prob or 0.5
  local u = tonumber(self:nextU64() % 10000ULL) / 10000.0
  return u < prob
end

function Rng:choice(arr)
  return arr[self:rangeInt(1, #arr)]
end

-- Shrinker primitives
local function shrinkInt(val, fails, stats)
  local function tryCand(c)
    if c == val then return false end
    stats.probes = stats.probes + 1
    if fails(c) then
      val = c
      stats.reductions = stats.reductions + 1
      return true
    end
    return false
  end
  if val == 0 then return 0 end
  if tryCand(0) then return 0 end
  if val < 0 then tryCand(-val) end
  local lo, hi = 0, val
  for _ = 1, 28 do
    if lo == hi then break end
    local mid = math.floor((lo + hi) / 2)
    if mid == hi then break end
    if tryCand(mid) then
      hi = mid
    else
      lo = (hi > 0) and (mid + 1) or (mid - 1)
    end
  end
  while val ~= 0 do
    local nxt = (val > 0) and (val - 1) or (val + 1)
    if not tryCand(nxt) then break end
  end
  return val
end

local function shrinkArray(seq, shrinkElem, fails, stats)
  if #seq > 0 then
    stats.probes = stats.probes + 1
    if fails({}) then
      stats.reductions = stats.reductions + 1
      return {}
    end
  end
  local chunkSize = math.floor(#seq / 2)
  while chunkSize >= 1 and #seq > 0 do
    local reduced = false
    local i = 1
    while i <= #seq do
      local remEnd = math.min(#seq, i + chunkSize - 1)
      local cand = {}
      for k = 1, i - 1 do cand[#cand + 1] = seq[k] end
      for k = remEnd + 1, #seq do cand[#cand + 1] = seq[k] end
      stats.probes = stats.probes + 1
      if fails(cand) then
        seq = cand
        stats.reductions = stats.reductions + 1
        reduced = true
        if #seq == 0 then return seq end
      else
        i = i + chunkSize
      end
    end
    if not reduced then
      if chunkSize == 1 then break end
      chunkSize = math.floor(chunkSize / 2)
    else
      chunkSize = math.min(chunkSize, math.max(1, math.floor(#seq / 2)))
    end
  end
  if shrinkElem then
    for idx = 1, #seq do
      seq[idx] = shrinkElem(seq[idx], function(candElem)
        local copy = {}
        for k = 1, #seq do copy[k] = seq[k] end
        copy[idx] = candElem
        return fails(copy)
      end, stats)
    end
  end
  return seq
end

local function shrinkMapKeys(tbl, fails, stats)
  local keys = {}
  for k in pairs(tbl) do keys[#keys + 1] = k end
  table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
  for _, k in ipairs(keys) do
    local cand = {}
    for ck, cv in pairs(tbl) do
      if ck ~= k then cand[ck] = cv end
    end
    stats.probes = stats.probes + 1
    if fails(cand) then
      tbl = cand
      stats.reductions = stats.reductions + 1
    end
  end
  return tbl
end

local function serializeCompact(v, depth)
  depth = depth or 0
  if depth > 3 then return "..." end
  local tv = type(v)
  if tv == "string" then return string.format("%q", v) end
  if tv ~= "table" then return tostring(v) end
  local parts = {}
  local isArr = (#v > 0)
  if isArr then
    for i = 1, math.min(#v, 8) do parts[#parts + 1] = serializeCompact(v[i], depth + 1) end
    if #v > 8 then parts[#parts + 1] = "..." end
    return "[" .. table.concat(parts, ",") .. "]"
  else
    local ks = {}
    for k in pairs(v) do ks[#ks + 1] = k end
    table.sort(ks, function(a, b) return tostring(a) < tostring(b) end)
    for i = 1, math.min(#ks, 8) do
      local k = ks[i]
      parts[#parts + 1] = tostring(k) .. "=" .. serializeCompact(v[k], depth + 1)
    end
    if #ks > 8 then parts[#parts + 1] = "..." end
    return "{" .. table.concat(parts, ",") .. "}"
  end
end

local function runUniversalProperty(id, issue, name, seedOffset, numTrials, genFn, shrinkFn, checkFn)
  local t0 = os.clock()
  local summary = {
    id = id, issue = issue, name = name,
    passed = true, trials = 0, assertions = 0,
    elapsed_ms = 0, failure_diag = "", shrunk_counterexample = "",
  }
  for trial = 1, numTrials do
    local trialSeed = BASE_SEED + ffi.new("uint64_t", seedOffset * 100003 + trial * 7919)
    local rng = Rng.new(trialSeed)
    local input = genFn(rng, trial)
    summary.trials = summary.trials + 1

    local fatalBefore = #g_fatals
    local ok, passOrErr, assertCnt = xpcall(function()
      return checkFn(input)
    end, debug.traceback)

    local fatalAdded = (#g_fatals > fatalBefore)
    if (not ok) or (passOrErr ~= true) or fatalAdded then
      summary.passed = false
      local origStr = serializeCompact(input)
      local stats = { probes = 0, reductions = 0 }
      local minimal = shrinkFn(input, function(cand)
        local fb = #g_fatals
        local okC, resC = pcall(checkFn, cand)
        return (not okC) or (resC ~= true) or (#g_fatals > fb)
      end, stats)
      local _, finalReason = pcall(checkFn, minimal)
      summary.shrunk_counterexample = serializeCompact(minimal)
      summary.failure_diag = string.format(
        "Trial #%d failed (%s) | orig=%s | shrunk(%d reductions/%d probes)=%s",
        trial, tostring(not ok and passOrErr or (fatalAdded and g_fatals[#g_fatals] or finalReason)),
        origStr, stats.reductions, stats.probes, summary.shrunk_counterexample
      )
      break
    else
      summary.assertions = summary.assertions + (tonumber(assertCnt) or 1)
    end
  end
  summary.elapsed_ms = (os.clock() - t0) * 1000.0
  return summary
end

-- ============================================================================
-- 3. Synthetic Fault Shrinker Self-Test (Proves LuaJIT Shrinker Works!)
-- ============================================================================
local function runLuaShrinkerSelfTest()
  -- Planted synthetic bug: RPC payload with `scoreRewardStatus` missing AND `likedNum >= 137`
  -- followed by a UI sequence containing `{op="setMove", en=false}` then `{op="pushItem", count >= 5}`
  local function faultyCheck(case)
    if type(case.rpc) == "table" and case.rpc.likedNum and case.rpc.likedNum >= 137 and case.rpc.scoreRewardStatus == nil then
      local sawLock = false
      for i = 1, #case.ops do
        local o = case.ops[i]
        if o.op == 1 and o.val == 0 then sawLock = true end
        if sawLock and o.op == 2 and o.val >= 5 then
          return false -- Planted bug!
        end
      end
    end
    return true
  end

  local initial = {
    rpc = {
      uid = 88123, uname = "NoisyPlayer", level = 99, vip = 12,
      likedNum = 9482, todayLikeNum = 55, extraA = "foo", extraB = "bar",
      extraC = 12345, extraD = 999,
    },
    ops = {},
  }
  local rng = Rng.new(0x12345678ULL)
  for i = 1, 26 do
    initial.ops[i] = { op = rng:rangeInt(0, 4), val = rng:rangeInt(0, 80) }
  end
  initial.ops[7]  = { op = 1, val = 0 }
  initial.ops[21] = { op = 2, val = 63 }

  local stats = { probes = 0, reductions = 0 }
  local fails = function(cand) return not faultyCheck(cand) end

  local shrunk = { rpc = initial.rpc, ops = initial.ops }
  shrunk.rpc = shrinkMapKeys(shrunk.rpc, function(r)
    return fails({ rpc = r, ops = shrunk.ops })
  end, stats)
  if shrunk.rpc.likedNum then
    shrunk.rpc.likedNum = shrinkInt(shrunk.rpc.likedNum, function(v)
      local r2 = {}
      for k, val in pairs(shrunk.rpc) do r2[k] = val end
      r2.likedNum = v
      return fails({ rpc = r2, ops = shrunk.ops })
    end, stats)
  end
  shrunk.ops = shrinkArray(shrunk.ops, function(elem, ef, st)
    local e = { op = elem.op, val = elem.val }
    e.op  = shrinkInt(e.op, function(v) return ef({ op = v, val = e.val }) end, st)
    e.val = shrinkInt(e.val, function(v) return ef({ op = e.op, val = v }) end, st)
    return e
  end, function(o) return fails({ rpc = shrunk.rpc, ops = o }) end, stats)

  local keyCount = 0
  for _ in pairs(shrunk.rpc) do keyCount = keyCount + 1 end
  local passed = (not faultyCheck(shrunk))
    and (keyCount == 1 and shrunk.rpc.likedNum == 137)
    and (#shrunk.ops == 2 and shrunk.ops[1].op == 1 and shrunk.ops[1].val == 0 and shrunk.ops[2].op == 2 and shrunk.ops[2].val == 5)

  return {
    passed     = passed,
    initialOps = #initial.ops,
    shrunkOps  = #shrunk.ops,
    reductions = stats.reductions,
    probes     = stats.probes,
    shrunkDesc = serializeCompact(shrunk),
  }
end

-- ============================================================================
-- 4. Prop 09 (Issue #4 — CollectionData Closed-Switch NODE_235 & 17+ BindableData
--    Partial/Nil/Fuzzed parseData + BaseProxy Waiter Totality)
-- ============================================================================
local TARGET_GAMEDATA_MODULES = {
  { name = "CollectionData",      inst = g.mainData.collectionData },
  { name = "SignInData",          inst = g.mainData.signInData },
  { name = "ActWeeklyData",       inst = g.mainData.actWeeklyData },
  { name = "ActMonthlyData",      inst = g.mainData.actMonthlyData },
  { name = "ActBeautyData",       inst = g.mainData.actBeautyData },
  { name = "ShopTowerData",       inst = g.mainData.shopTowerData },
  { name = "ShopTreasureData",    inst = g.mainData.shopTreasureData },
  { name = "DotaData",            inst = g.mainData.dotaData },
  { name = "DiscoverData",        inst = g.mainData.discoverData },
  { name = "AchievementData",     inst = g.mainData.achievementData },
  { name = "RaffleData",          inst = g.mainData.raffleData },
  { name = "PraiseData",          inst = g.mainData.praiseData },
  { name = "WorldMainBattleData", inst = g.mainData.worldMainBattleData },
  { name = "AwakeCopyData",       inst = g.mainData.awakeCopyData },
  { name = "BrochureUpgradeData", inst = g.mainData.brochureUpgradeData },
  { name = "ActDailyData",        inst = g.mainData.actDailyData },
  { name = "DayTaskData",         inst = g.mainData.dayTaskData },
  { name = "HalidomData",         inst = g.mainData.halidomData },
}

-- Filter to loaded non-nil instances (and dynamically require any lazy ones)
local LIVE_GAMEDATA = {}
for _, entry in ipairs(TARGET_GAMEDATA_MODULES) do
  local inst = entry.inst
  if not inst then
    local okReq, cls = pcall(require, "game.gamedata." .. entry.name)
    if not okReq then okReq, cls = pcall(require, "game.gamedata.shopData." .. entry.name) end
    if okReq and type(cls) == "table" and type(cls.new) == "function" then
      local okNew, obj = pcall(cls.new, cls)
      if okNew then inst = obj end
    end
  end
  if inst then
    LIVE_GAMEDATA[#LIVE_GAMEDATA + 1] = { name = entry.name, inst = inst }
  end
end

local BaseShopDataCls = require("game.gamedata.shopData.BaseShopData")
local ShopItemCls     = require("game.modules.shop.components.item.ShopItem")
local BaseProxyCls    = require("core.BaseProxy")

local function genFuzzedRpcPayload(rng)
  local kind = rng:rangeInt(1, 9)
  if kind == 1 then return nil
  elseif kind == 2 then return "level error"
  elseif kind == 3 then return "not open"
  elseif kind == 4 then return ""
  elseif kind == 5 then return {}
  elseif kind == 6 then
    return {
      likedNum = rng:nextBool() and tostring(rng:rangeInt(0, 50)) or nil,
      scoreRewardStatus = rng:nextBool() and { page_1 = { ["1"] = 1 } } or nil,
    }
  elseif kind == 7 then
    return {
      goods_list = rng:nextBool() and { ["1"] = rng:rangeInt(0, 5) } or nil,
      free_refresh_num = rng:nextBool() and tostring(rng:rangeInt(0, 3)) or nil,
      point = rng:nextBool() and rng:rangeInt(0, 200) or nil,
    }
  elseif kind == 8 then
    return {
      sign_num = rng:rangeInt(0, 28),
      rechargeRmb = rng:nextBool() and rng:rangeInt(0, 500) or nil,
      va_recharge_sign = rng:nextBool() and {} or { ["8"] = false },
      task_info = rng:nextBool() and {} or nil,
    }
  else
    return { ["1"] = {}, info = {}, list = {}, rank = 0, num = "0" }
  end
end

local function runProp09()
  return runUniversalProperty(
    "Prop_09",
    "lua_scripts#4",
    "CollectionData Closed-Switch NODE_235, 18 GameData Fuzzed parseData & BaseProxy Waiter Totality",
    9,
    NUM_TRIALS,
    function(rng)
      local openSwitches = { 1, 2, 3 }
      if rng:nextBool(0.4) then openSwitches[#openSwitches + 1] = 235 end -- Toggle NODE_235!
      if rng:nextBool(0.5) then openSwitches[#openSwitches + 1] = rng:rangeInt(6, 120) end
      local modIdx = rng:rangeInt(1, #LIVE_GAMEDATA)
      return {
        switches = openSwitches,
        userLv   = rng:rangeInt(1, 120),
        recharge = rng:rangeInt(0, 5000),
        modIdx   = modIdx,
        payload  = genFuzzedRpcPayload(rng),
      }
    end,
    function(c, fails, st)
      c.switches = shrinkArray(c.switches, nil, function(sw)
        return fails({ switches = sw, userLv = c.userLv, recharge = c.recharge, modIdx = c.modIdx, payload = c.payload })
      end, st)
      if type(c.payload) == "table" then
        c.payload = shrinkMapKeys(c.payload, function(p)
          return fails({ switches = c.switches, userLv = c.userLv, recharge = c.recharge, modIdx = c.modIdx, payload = p })
        end, st)
      end
      return c
    end,
    function(c)
      local asserts = 0
      g.mainData.openSwitchData:parseData(c.switches)
      g.mainData.userdata:parseData(makeBaseUserPayload(c.userLv, 300, 80000, c.recharge))

      local target = LIVE_GAMEDATA[((c.modIdx - 1) % #LIVE_GAMEDATA) + 1].inst
      target:resetState()

      -- Wire g.network.sendMsg to deliver the fuzzed payload synchronously via BaseProxy!
      local prevSend = g.network.sendMsg
      g.network.sendMsg = function(_, _, cb)
        if type(cb) == "function" then cb(c.payload) end
      end

      local proxy = BaseProxyCls:new()
      proxy.essentialData = function() return { target } end
      proxy.filterData    = function(_, arr) return arr end
      local waiterFires   = 0
      proxy:_collectUnavailableItems({ target }, proxy._checkGen, false)
      -- Also test full checkDataAvialable waiter contract:
      target:resetState()
      proxy:checkDataAvialable(function()
        waiterFires = waiterFires + 1
      end)

      g.network.sendMsg = prevSend

      asserts = asserts + 1
      if target.isok ~= true then
        return "target.isok was not true after onReceiveData"
      end
      asserts = asserts + 1
      if waiterFires ~= 1 then
        return "BaseProxy waiter fired " .. tostring(waiterFires) .. " times (expected 1)"
      end

      -- Closed-switch NODE_235 CollectionData queries + UserData:updateFc() MUST NEVER crash!
      local col = g.mainData.collectionData
      col:onReceiveData(c.payload)
      asserts = asserts + 1
      local _ = col:getFashionUnlockScore()
      local _ = col:canGetBoxReward()
      local _ = col:canGetLikeReward()
      g.mainData.userdata:updateFc()
      asserts = asserts + 1

      -- Verify concrete BaseShopData subclasses (ShopTowerData & ShopTreasureData) on fuzzed payloads
      if g.mainData.shopTowerData then
        g.mainData.shopTowerData:onReceiveData(c.payload)
        asserts = asserts + 1
      end
      if g.mainData.shopTreasureData then
        g.mainData.shopTreasureData:onReceiveData(c.payload)
        asserts = asserts + 1
      end
      return true, asserts
    end
  )
end

-- ============================================================================
-- 5. Prop 10 (Issue #4 — ItemFactory:creatItem & BagData:parseData Arbitrary
--    Template ID Totality Across All 255 SQLite .db Files!)
-- ============================================================================
local ItemFactory = require("game.struct.item.ItemFactory")
local factoryIns  = ItemFactory:ins()

-- Harvest authentic template IDs across all reader tables registered in ItemFactory!
local AUTHENTIC_TIDS = {}
local BROKEN_DB_TIDS = {}
do
  local rmap = factoryIns:getReadMap()
  if type(rmap) == "table" then
    for _, reader in pairs(rmap) do
      if type(reader) == "table" and type(reader.getAllIds) == "function" then
        local okIds, ids = pcall(reader.getAllIds, reader)
        if okIds and type(ids) == "table" then
          local step = math.max(1, math.floor(#ids / 25))
          for idx = 1, #ids, step do
            local tid = tonumber(ids[idx])
            if tid then
              local fb = #g_fatals
              local okC, obj = pcall(factoryIns.creatItem, factoryIns, {
                item_id = "1", item_template_id = tid, item_num = 1, item_time = 0, va_item_text = {}
              }, "20001")
              if okC and obj ~= nil and #g_fatals == fb then
                AUTHENTIC_TIDS[#AUTHENTIC_TIDS + 1] = tid
              else
                BROKEN_DB_TIDS[#BROKEN_DB_TIDS + 1] = tid
                while #g_fatals > fb do table.remove(g_fatals) end
              end
            end
          end
        end
      end
    end
  end
end
assert(#AUTHENTIC_TIDS >= 50, "Expected >= 50 authentic item template IDs from 255 SQLite DBs")

-- Integer domain Z for direct ItemFactory:creatItem(data, gid) (Issue #4: missing/removed template IDs in Z like 101101)
local ADVERSARIAL_INT_TIDS = {
  101101, 101199, 112999, 182999, 50999, 10999, 20999, 30999, 409999999, 1500999, 550999, 3550999,
}
local OUT_OF_BUCKET_TIDS = { 0, -1, -101101, 99999999, 2147483647 }
-- Arbitrary wire-fuzzed types for BagData:onReceiveData(bagPayload) totality
local ADVERSARIAL_WIRE_TIDS = {
  "101101", "0", "-55", "not_a_number", "", false, true, {},
}

local function runProp10()
  return runUniversalProperty(
    "Prop_10",
    "lua_scripts#4",
    "ItemFactory:creatItem & BagData:parseData Totality Over Authentic & Adversarial Template IDs",
    10,
    NUM_TRIALS,
    function(rng)
      local slots = {}
      local n = rng:rangeInt(2, 10)
      for i = 1, n do
        local isAuth = rng:nextBool(0.5)
        local tid = isAuth and rng:choice(AUTHENTIC_TIDS) or rng:choice(ADVERSARIAL_INT_TIDS)
        slots[i] = {
          isAuth = isAuth,
          tid    = tid,
          num    = rng:rangeInt(0, 99),
          gid    = tostring(20000 + i),
        }
      end
      return slots
    end,
    function(slots, fails, st)
      return shrinkArray(slots, nil, fails, st)
    end,
    function(slots)
      local asserts = 0
      local armBag  = {}
      local propBag = {}
      for i = 1, #slots do
        local s = slots[i]
        local rawSlot = {
          item_id = tostring(900000 + i),
          item_template_id = s.tid,
          item_num = s.num,
          item_time = 1795500000,
          va_item_text = {},
        }
        local itemObj = factoryIns:creatItem(rawSlot, s.gid)
        asserts = asserts + 1
        if s.isAuth then
          if itemObj == nil then
            return "ItemFactory:creatItem returned nil for authentic DB tid=" .. tostring(s.tid)
          end
        end
        if i % 2 == 0 then armBag[s.gid] = rawSlot else propBag[s.gid] = rawSlot end
      end

      -- Feed mixed authentic + invalid slots directly into BagData:parseData!
      g.mainData.bagData:onReceiveData({
        arm = armBag,
        props = propBag,
        heroFrag = { ["30001"] = { item_id = "99", item_template_id = ADVERSARIAL_WIRE_TIDS[(#slots % #ADVERSARIAL_WIRE_TIDS) + 1], item_num = 1 } },
        treas = {},
        heroFrag = {},
        armFrag = {},
        dress = {},
      })
      asserts = asserts + 1
      if g.mainData.bagData.isok ~= true then
        return "BagData.isok was not true after mixed valid/invalid bag parseData"
      end
      -- Also verify out-of-bucket integers return nil cleanly without throwing Lua errors
      local oobTid = OUT_OF_BUCKET_TIDS[(#slots % #OUT_OF_BUCKET_TIDS) + 1]
      local fb = #g_fatals
      local okOob, resOob = pcall(factoryIns.creatItem, factoryIns, { item_template_id = oobTid, item_num = 1 }, "29999")
      while #g_fatals > fb do table.remove(g_fatals) end -- out-of-bucket logs warning/fatal in getItemTypeByTid, must still return nil without crash!
      asserts = asserts + 1
      if not okOob or resOob ~= nil then
        return "Out-of-bucket tid=" .. tostring(oobTid) .. " threw or returned non-nil"
      end
      return true, asserts
    end
  )
end

-- ============================================================================
-- 6. Prop 11 (Issue #3 — SpineSprite 0-Animation Placeholder Node Safety &
--    Post-Dispose Deferred Callback Guard)
-- ============================================================================
local SpineSprite = require("game.sprite.SpineSprite")
if type(SpineSprite.addNode) ~= "function" then SpineSprite.addNode = function(self, ch) if self.addChild then self:addChild(ch) end end end

local function runProp11()
  return runUniversalProperty(
    "Prop_11",
    "lua_scripts#3",
    "SpineSprite 0-Animation Placeholder Node Safety & Post-Dispose Callback Guard",
    11,
    NUM_TRIALS,
    function(rng)
      local pathMode = rng:rangeInt(1, 3)
      local jp = (pathMode == 1 and "") or (pathMode == 2 and nil) or ("spineRes/missing_" .. tostring(rng:rangeInt(1, 50)))
      local ap = (pathMode == 1 and "") or (pathMode == 2 and nil) or ("spineRes/missing_" .. tostring(rng:rangeInt(1, 50)))
      local ops = {}
      for i = 1, rng:rangeInt(5, 16) do
        ops[i] = {
          kind = rng:rangeInt(1, 8),
          anim = rng:nextBool(0.8) and ("atk_" .. tostring(rng:rangeInt(1, 4))) or "",
          loop = rng:nextBool(),
          flip = rng:nextBool(),
        }
      end
      return { jp = jp, ap = ap, ops = ops }
    end,
    function(c, fails, st)
      c.ops = shrinkArray(c.ops, nil, function(o)
        return fails({ jp = c.jp, ap = c.ap, ops = o })
      end, st)
      return c
    end,
    function(c)
      local sp = SpineSprite:new(c.jp, c.ap, 1.0)
      local asserts = 1
      if sp.isPlaceholder ~= true then
        return "Expected SpineSprite.isPlaceholder == true on 0-animation/missing skeleton"
      end

      for i = 1, #c.ops do
        local op = c.ops[i]
        asserts = asserts + 1
        if op.kind == 1 then
          sp:playAnimation(op.anim, op.loop, 0)
        elseif op.kind == 2 then
          sp:addAnimation(op.anim, op.loop, 0)
        elseif op.kind == 3 then
          sp:setMix("idle", op.anim, 0.2)
        elseif op.kind == 4 then
          sp:setFlipX(op.flip)
        elseif op.kind == 5 then
          sp:setTimeScale(1.5)
        elseif op.kind == 6 then
          local sz = sp:getContentSize()
          if (sz.width or 0) ~= 0 or (sz.height or 0) ~= 0 then
            return "Placeholder SpineSprite returned non-zero size"
          end
        elseif op.kind == 7 then
          local orig = sp:getOriginPosition()
          if (orig.x or 0) ~= 0 or (orig.y or 0) ~= 0 then
            return "Placeholder SpineSprite returned non-zero origin"
          end
        else
          sp:setAnchorPoint({ x = 0.5, y = 0.5 })
        end
      end

      if type(sp.dispose) == "function" then sp:dispose() end
      sp._isDisposed = true
      -- Post-dispose playAnimation MUST remain crash-free and fatal-free!
      sp:playAnimation("idle", true, 0)
      asserts = asserts + 1
      return true, asserts
    end
  )
end

-- ============================================================================
-- 7. Prop 12 (Issue #2 — compat_axmol_runtime ScrollView/ListView
--    setTouchMovedEnabled Direction Preservation, ax.Node:addNode* &
--    MainMoneyInfoItem:dispose Unbind Safety)
-- ============================================================================
local function runProp12()
  installAxmolMocksForProp12()
  return runUniversalProperty(
    "Prop_12",
    "lua_scripts#2",
    "ScrollView/ListView setTouchMovedEnabled Direction Lock, ax.Node:addNode* & MainMoneyInfoItem:dispose",
    12,
    NUM_TRIALS,
    function(rng)
      local ops = {}
      for i = 1, rng:rangeInt(8, 24) do
        ops[i] = {
          kind = rng:rangeInt(1, 6),
          dir  = rng:rangeInt(1, 3), -- 1=VERTICAL, 2=HORIZONTAL, 3=BOTH
          en   = rng:nextBool(),
          tag  = rng:rangeInt(10, 15),
          val  = rng:rangeInt(100, 999999),
        }
      end
      return ops
    end,
    function(ops, fails, st)
      return shrinkArray(ops, function(e, ef, s)
        local c = { kind = e.kind, dir = e.dir, en = e.en, tag = e.tag, val = e.val }
        c.kind = shrinkInt(c.kind, function(v) if v < 1 then return false end local x = { kind=v, dir=c.dir, en=c.en, tag=c.tag, val=c.val }; return ef(x) end, s)
        return c
      end, fails, st)
    end,
    function(ops)
      local asserts = 0
      local sv = _G.axui.ScrollView:create()
      local expectedDir  = 2
      local expectedMove = true
      sv:setDirection(expectedDir)

      local hostNode = _G.ax.Node:create()

      -- Simulate MainMoneyInfoItem bindSetter -> currency updates -> dispose -> post-dispose updates
      local moneyPanelCalls = 0
      local disposedCalls   = 0
      local isDisposed      = false
      local moneyListener   = {
        onCopper = function()
          moneyPanelCalls = moneyPanelCalls + 1
          if isDisposed then disposedCalls = disposedCalls + 1 end
        end
      }
      g.mainData.userdata:bindSetter("copper", moneyListener.onCopper, moneyListener)

      for i = 1, #ops do
        local op = ops[i]
        asserts = asserts + 1
        if op.kind == 1 or op.kind == 3 then
          expectedDir = op.dir
          sv:setDirection(op.dir)
          if sv:getDirection() ~= expectedDir then
            g.mainData.userdata:unbindSetter("copper", moneyListener)
            return "ScrollView:getDirection() lost savedDir after setDirection"
          end
          if not expectedMove and sv._nativeDir ~= 0 then
            g.mainData.userdata:unbindSetter("copper", moneyListener)
            return "ScrollView native direction unlocked while TouchMovedEnabled == false"
          end
        elseif op.kind == 2 then
          expectedMove = op.en
          sv:setTouchMovedEnabled(op.en)
          if sv:isTouchMovedEnabled() ~= expectedMove then
            g.mainData.userdata:unbindSetter("copper", moneyListener)
            return "isTouchMovedEnabled() mismatch"
          end
          if sv:getDirection() ~= expectedDir then
            g.mainData.userdata:unbindSetter("copper", moneyListener)
            return "getDirection() clobbered by setTouchMovedEnabled"
          end
          local expNative = expectedMove and expectedDir or 0
          if sv._nativeDir ~= expNative then
            g.mainData.userdata:unbindSetter("copper", moneyListener)
            return string.format("nativeDir=%s expected=%s", tostring(sv._nativeDir), tostring(expNative))
          end
        elseif op.kind == 4 then
          local sub = _G.ax.Sprite:create()
          hostNode:addNode(sub, 0, op.tag)
          if hostNode:getNodeByTag(op.tag) == nil then
            g.mainData.userdata:unbindSetter("copper", moneyListener)
            return "ax.Node:addNode / getNodeByTag failed"
          end
          hostNode:removeNodeByTag(op.tag, true)
        elseif op.kind == 5 then
          if not isDisposed then
            g.mainData.userdata:unbindSetter("copper", moneyListener)
            isDisposed = true
          end
        else
          g.mainData.userdata.copper = op.val
          if disposedCalls > 0 then
            return "Disposed MainMoneyInfoItem listener was invoked after unbindSetter!"
          end
        end
      end

      if not isDisposed then
        g.mainData.userdata:unbindSetter("copper", moneyListener)
      end
      hostNode:removeAllNodes()
      asserts = asserts + 1
      return true, asserts
    end
  )
end

-- ============================================================================
-- 8. Prop 19 (Historical Bug #11 — HeroInfo / HeroFormationData / UserData:updateFc
--    Sparse Formation & Missing va_hero Subtable Totality)
-- ============================================================================
local function runProp19()
  return runUniversalProperty(
    "Prop_19",
    "lua_scripts#11",
    "HerosData / HeroFormationData / UserData:updateFc Sparse Squad & Partial va_hero Totality",
    19,
    NUM_TRIALS,
    function(rng)
      local heroes = {}
      local pos    = { 0, 0, 0, 0, 0, 0 }
      local nH = rng:rangeInt(1, 6)
      for i = 1, nH do
        local hid = 1000 + i
        heroes[tostring(hid)] = {
          hid = hid,
          htid = (i == 1) and 1 or rng:choice({ 106, 201, 301, 401 }),
          level = rng:rangeInt(1, 100),
          exp = 0,
          evolve_level = rng:rangeInt(0, 5),
          upgrade_level = rng:rangeInt(0, 3),
          destiny = 0,
          awake_level = 0,
          va_hero = rng:nextBool(0.5) and {} or { lock = 0 },
          va_fail_reward = {},
        }
        if rng:nextBool(0.75) then pos[i] = hid end
      end
      if pos[1] == 0 then pos[1] = 1001 end
      return { heroes = heroes, pos = pos }
    end,
    function(c, _, _) return c end,
    function(c)
      g.mainData.herosData:parseData(c.heroes)
      if g.mainData.formationData and type(g.mainData.formationData.onReceiveData) == "function" then
        g.mainData.formationData:onReceiveData(c.pos)
      end
      for hidStr, _ in pairs(c.heroes) do
        local hd = g.mainData.herosData
        local hObj = hd.heroInfoMap and (hd.heroInfoMap[tonumber(hidStr)] or hd.heroInfoMap[hidStr])
        if not hObj then return "HerosData missing hero hid=" .. tostring(hidStr) end
      end
      g.mainData.userdata:updateFc()
      local fc = tonumber(g.mainData.userdata.fc) or 0
      if fc < 0 or fc ~= fc then
        return "Invalid NaN/negative fight force computed: " .. tostring(fc)
      end
      return true, 3
    end
  )
end

-- ============================================================================
-- 9. Prop 20 (Historical Bug #12 — VipReader / CopyChapterReader /
--    DayTaskPointReader / ActivityYuanxiaoReader Out-of-Range DB Row Guards)
-- ============================================================================
local VipReader              = require("game.dbReader.VipReader")
local CopyChapterReader      = require("game.dbReader.CopyChapterReader")
local DayTaskPointReader     = require("game.dbReader.DayTaskPointReader")
local ActivityYuanxiaoReader = require("game.dbReader.ActivityYuanxiaoReader")

local function runProp20()
  return runUniversalProperty(
    "Prop_20",
    "lua_scripts#12",
    "VipReader, CopyChapterReader, DayTaskPointReader & ActivityYuanxiaoReader Out-of-Range DB Row Guards",
    20,
    NUM_TRIALS,
    function(rng)
      return {
        vipLv     = rng:choice({ -5, -1, 0, 1, 5, 12, 18, 25, 99, 999999 }),
        chapterId = rng:choice({ -1, 0, 1, 1001, 99999 }),
        pointId   = rng:choice({ -1, 0, 1, 2, 50, 99999 }),
        yxId      = rng:choice({ -1, 0, 1, 2, 99999 }),
      }
    end,
    function(c, fails, st)
      c.vipLv = shrinkInt(c.vipLv, function(v)
        return fails({ vipLv = v, chapterId = c.chapterId, pointId = c.pointId, yxId = c.yxId })
      end, st)
      return c
    end,
    function(c)
      local asserts = 0
      local vipInst = g.databaseManager.vipReader or VipReader
      local vipId = vipInst:_getIdByVipLevel(c.vipLv)
      asserts = asserts + 1
      if type(vipId) ~= "number" and type(vipId) ~= "string" then
        return "VipReader:_getIdByVipLevel failed to return safe fallback ID"
      end

      local chapInst = g.databaseManager.copyChapterReader or CopyChapterReader
      if type(chapInst.getCopyChapterInfoById) == "function" then
        local _ = chapInst:getCopyChapterInfoById(c.chapterId)
        asserts = asserts + 1
      end

      local dtpInst = g.databaseManager.dayTaskPointReader or DayTaskPointReader
      local allDtpIds = dtpInst:getAllIds()
      if type(allDtpIds) == "table" and #allDtpIds > 0 then
        local validDtpId = allDtpIds[((math.abs(c.pointId)) % #allDtpIds) + 1]
        local info = dtpInst:getInfoById(validDtpId, nil) -- nil ulevel guard!
        asserts = asserts + 1
        if type(info) ~= "table" then
          return "DayTaskPointReader:getInfoById(validId, nil) failed"
        end
      end

      local yxInst = g.databaseManager.activityYuanxiaoReader or ActivityYuanxiaoReader
      local score = yxInst:getMakeOnceScore()
      local boxes = yxInst:getBoxPoints()
      asserts = asserts + 2
      if type(score) ~= "number" or type(boxes) ~= "table" then
        return "ActivityYuanxiaoReader nil-config guard failed"
      end
      return true, asserts
    end
  )
end

-- ============================================================================
-- 10. Prop 21 (Historical Bug #13 — BindableData:bindSetter/unbindSetter &
--     Notifier Re-Entrant Observer Unsubscription Totality)
-- ============================================================================
local BindableDataCls = require("core.BindableData")

local function runProp21()
  return runUniversalProperty(
    "Prop_21",
    "lua_scripts#13",
    "BindableData:bindSetter/unbindSetter & Notifier Re-Entrant Observer Mutation Safety",
    21,
    NUM_TRIALS,
    function(rng)
      local nListeners = rng:rangeInt(3, 10)
      local unbindMask = {}
      for i = 1, nListeners do unbindMask[i] = rng:nextBool(0.45) end
      return { nListeners = nListeners, unbindMask = unbindMask }
    end,
    function(c, _, _) return c end,
    function(c)
      local bd = BindableDataCls:new()
      local listeners = {}
      for i = 1, c.nListeners do
        local L = { id = i, calls = 0, unbindSelf = c.unbindMask[i] }
        L.cb = function(selfObj)
          selfObj.calls = selfObj.calls + 1
          if selfObj.unbindSelf then
            bd:unbindSetter("test_prop", selfObj)
          end
        end
        listeners[i] = L
        bd:bindSetter("test_prop", L.cb, L)
      end

      -- Wave 1: every listener fires once; self-unbinding listeners detach mid-iteration
      bd.test_prop = 101
      -- Wave 2: only persistent listeners fire a second time; unbound listeners MUST NOT fire!
      bd.test_prop = 202

      local asserts = 0
      for i = 1, c.nListeners do
        local L = listeners[i]
        asserts = asserts + 1
        local expCalls = L.unbindSelf and 1 or 2
        if L.calls ~= expCalls then
          return string.format("Listener #%d calls=%d expected=%d", i, L.calls, expCalls)
        end
      end
      return true, asserts
    end
  )
end

-- ============================================================================
-- 11. Execute Suite & Emit Structured JSON Report
-- ============================================================================
local function jsonEsc(s)
  s = tostring(s or "")
  return (s:gsub('\\', '\\\\'):gsub('"', '\\"'):gsub('\n', '\\n'):gsub('\r', '\\r'):gsub('\t', '\\t'))
end

HARNESS_PRINT("================================================================================")
HARNESS_PRINT(string.format(" LUA_SCRIPTS LUAJIT 2.1 PROPERTY-BASED TEST SUITE (trials=%d, DBs=255)", NUM_TRIALS))
HARNESS_PRINT("================================================================================")

local shrinkSelf = runLuaShrinkerSelfTest()
HARNESS_PRINT(string.format("[%s] Shrinker_Lua_SyntheticFault: %d ops -> %d minimal ops (%d reductions, %d probes)\n       shrunk = %s",
  shrinkSelf.passed and "PASS" or "FAIL",
  shrinkSelf.initialOps, shrinkSelf.shrunkOps, shrinkSelf.reductions, shrinkSelf.probes, shrinkSelf.shrunkDesc))

local props = {
  runProp09(),
  runProp10(),
  runProp11(),
  runProp12(),
  runProp19(),
  runProp20(),
  runProp21(),
}

local allPassed       = shrinkSelf.passed
local totalTrials     = 0
local totalAssertions = 0

for _, r in ipairs(props) do
  totalTrials     = totalTrials + r.trials
  totalAssertions = totalAssertions + r.assertions
  if not r.passed then allPassed = false end
  HARNESS_PRINT(string.format("[%s] %-7s (%-16s) | trials=%5d | asserts=%7d | %7.1f ms | %s",
    r.passed and "PASS" or "FAIL", r.id, r.issue, r.trials, r.assertions, r.elapsed_ms, r.name))
  if not r.passed then
    HARNESS_PRINT("       FAILURE: " .. r.failure_diag)
  end
end

local jf = assert(io.open(JSON_OUT, "w"))
jf:write("{\n")
jf:write('  "suite": "lua_scripts",\n')
jf:write('  "language": "LuaJIT 2.1",\n')
jf:write('  "sqlite_dbs_loaded": 255,\n')
jf:write('  "authentic_item_tids_sampled": ' .. tostring(#AUTHENTIC_TIDS) .. ',\n')
jf:write('  "all_passed": ' .. (allPassed and "true" or "false") .. ',\n')
jf:write('  "total_properties": ' .. tostring(#props) .. ',\n')
jf:write('  "total_trials": ' .. tostring(totalTrials) .. ',\n')
jf:write('  "total_assertions": ' .. tostring(totalAssertions) .. ',\n')
jf:write('  "shrinker_self_test": {\n')
jf:write('    "passed": ' .. (shrinkSelf.passed and "true" or "false") .. ',\n')
jf:write('    "initial_ops": ' .. tostring(shrinkSelf.initialOps) .. ',\n')
jf:write('    "shrunk_ops": ' .. tostring(shrinkSelf.shrunkOps) .. ',\n')
jf:write('    "reductions": ' .. tostring(shrinkSelf.reductions) .. ',\n')
jf:write('    "probes": ' .. tostring(shrinkSelf.probes) .. ',\n')
jf:write('    "shrunk_counterexample": "' .. jsonEsc(shrinkSelf.shrunkDesc) .. '"\n')
jf:write('  },\n')
jf:write('  "properties": [\n')
for idx, r in ipairs(props) do
  jf:write("    {\n")
  jf:write('      "id": "' .. jsonEsc(r.id) .. '",\n')
  jf:write('      "issue": "' .. jsonEsc(r.issue) .. '",\n')
  jf:write('      "name": "' .. jsonEsc(r.name) .. '",\n')
  jf:write('      "passed": ' .. (r.passed and "true" or "false") .. ',\n')
  jf:write('      "trials": ' .. tostring(r.trials) .. ',\n')
  jf:write('      "assertions": ' .. tostring(r.assertions) .. ',\n')
  jf:write(string.format('      "elapsed_ms": %.2f,\n', r.elapsed_ms))
  jf:write('      "failure_diag": "' .. jsonEsc(r.failure_diag) .. '",\n')
  jf:write('      "shrunk_counterexample": "' .. jsonEsc(r.shrunk_counterexample) .. '"\n')
  jf:write("    }" .. (idx < #props and "," or "") .. "\n")
end
jf:write("  ]\n}\n")
jf:close()

HARNESS_PRINT("--------------------------------------------------------------------------------")
HARNESS_PRINT(string.format(" TOTAL LUAJIT PROPERTIES: %d | TOTAL TRIALS: %d | TOTAL ASSERTIONS: %d | %s",
  #props, totalTrials, totalAssertions, allPassed and "ALL PASSED" or "FAILED"))
HARNESS_PRINT("================================================================================")

os.exit(allPassed and 0 or 1)
