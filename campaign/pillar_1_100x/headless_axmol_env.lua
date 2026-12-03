-- ============================================================================
-- /home/spark/tmp_build/agent_fix_6/driver_live_repro.lua
-- Exact AppDelegate.cpp + GCLIENT.exe Live Reproduction Driver:
--   1. Native Axmol C++ class bindings + strict CConfigManager SQLite (NO id="1" fallback, NO smartMockTable)
--   2. Real kestrel-canvas NetworkResilienceHook.h (InstallNetworkResilienceHookImpl)
--   3. Real AppDelegate kLuaBootstrapShim + _G.__KESTREL_BOOTSTRAP__ + Lua226CompatShim + compat_axmol_runtime.lua
--   4. Real main.lua -> LoginProxy -> CreateUserScene/CreateUserProxy -> LoginInitDataProxy -> FestivalManager
--      -> GuideManager -> MainLoading (0%..99%..100%) -> MainScene -> MainProxy
-- ============================================================================

local REPO = _G.__REPO_ROOT
local RES  = _G.__RES_ROOT
local WRITABLE = _G.__WRITABLE_DIR or "/home/spark/tmp_build/agent_fix_6/writable_repro/"
if WRITABLE:sub(-1) ~= "/" then WRITABLE = WRITABLE .. "/" end
local MODE = os.getenv("AGENT_FIX6_MODE") or "repro_raw"

local origPrint = print
if os.getenv("KESTREL_BENCH_QUIET") == "1" then
  print = function() end
  origPrint = function() end
end
local simFrame = 0
local simClock = 0.0

local AUDIT = {
  mode = MODE,
  rpcsSent = {},
  rpcsRecv = {},
  netResilienceErrors = {},
  netResilienceDedup = {},
  sqliteWarnings = {},
  fatalLogs = {},
  errorLogs = {},
  warnLogs = {},
  printAlerts = {},
  msgBoxes = {},
  caughtErrors = {},
  caughtErrorDedup = {},
  mainLoadingEvents = {},
  mainLoadingPercentTimeline = {},
  mainLoadingLabelTimeline = {},
  lastMainLoadingIntPct = -1,
  lastMainLoadingLabel = nil,
  activeRxCallback = nil,
  currentStage = "PreBoot",
}
_G.__AUDIT = AUDIT

local function summarizeVal(v, depth)
  depth = depth or 0
  local tv = type(v)
  if tv == "nil" or tv == "boolean" or tv == "number" then
    return tostring(v)
  elseif tv == "string" then
    if #v > 100 then
      return string.format("%q...(len=%d)", v:sub(1, 80), #v)
    end
    return string.format("%q", v)
  elseif tv == "table" then
    if depth >= 2 then return "{...}" end
    local parts = {}
    local n = 0
    for k, val in pairs(v) do
      n = n + 1
      if n <= 10 then
        parts[#parts + 1] = tostring(k) .. "=" .. summarizeVal(val, depth + 1)
      end
    end
    if n > 10 then parts[#parts + 1] = string.format("...(+%d keys)", n - 10) end
    return "{" .. table.concat(parts, ", ") .. "}"
  else
    return "<" .. tv .. ">"
  end
end

local function recordError(kind, msg, tb)
  local full = tostring(msg or "")
  local trace = tostring(tb or debug.traceback(full, 2))
  local firstLine = full:match("^[^\n]+") or full
  local sig = kind .. "|" .. firstLine:gsub("0x%x+", "0xADDR")
  if not AUDIT.caughtErrorDedup[sig] then
    AUDIT.caughtErrorDedup[sig] = {
      count = 1,
      frame = simFrame,
      simTime = tonumber(string.format("%.3f", simClock)),
      stage = AUDIT.currentStage,
      activeRpc = AUDIT.activeRxCallback,
      kind = kind,
      headline = firstLine,
      message = full,
      traceback = trace,
    }
    AUDIT.caughtErrors[#AUDIT.caughtErrors + 1] = AUDIT.caughtErrorDedup[sig]
  else
    AUDIT.caughtErrorDedup[sig].count = AUDIT.caughtErrorDedup[sig].count + 1
  end
end

_G.__onSqliteWarning = function(kind, dbFile, tbl, detail)
  local entry = {
    seq = #AUDIT.sqliteWarnings + 1,
    frame = simFrame,
    simTime = tonumber(string.format("%.3f", simClock)),
    stage = AUDIT.currentStage,
    activeRpc = AUDIT.activeRxCallback,
    kind = tostring(kind),
    dbFile = tostring(dbFile),
    table = tostring(tbl),
    detail = tostring(detail),
    traceback = debug.traceback("", 2),
  }
  AUDIT.sqliteWarnings[#AUDIT.sqliteWarnings + 1] = entry
end

local function handleCCLuaLog(msg)
  local text = tostring(msg or "")
  origPrint("[Lua] " .. text)
  if text:find("%[NetResilience%]", 1) then
    local headline = text:match("^[^\n]+") or text
    local entry = {
      seq = #AUDIT.netResilienceErrors + 1,
      frame = simFrame,
      simTime = tonumber(string.format("%.3f", simClock)),
      stage = AUDIT.currentStage,
      activeRpc = AUDIT.activeRxCallback,
      mainLoadingPct = AUDIT.lastMainLoadingIntPct,
      headline = headline,
      fullText = text,
    }
    AUDIT.netResilienceErrors[#AUDIT.netResilienceErrors + 1] = entry
    recordError("NetResilience", headline, text)
  end
end

_G.CCLuaLog = handleCCLuaLog
_G.__GCLIENT_LOG_ERR__ = function(msg)
  local text = tostring(msg or "")
  origPrint("[LuaErr] " .. text)
  if text:find("%[NetResilience%]", 1) then
    handleCCLuaLog(text)
  else
    recordError("__GCLIENT_LOG_ERR__", text, text)
  end
end
_G.__GCLIENT_LOG_INFO__ = function(...)
  local parts = {}
  for i = 1, select("#", ...) do parts[i] = tostring(select(i, ...)) end
  local line = table.concat(parts, "\t")
  origPrint("[LuaInfo] " .. line)
end

_G.print = function(...)
  local parts = {}
  for i = 1, select("#", ...) do parts[i] = tostring(select(i, ...)) end
  local line = table.concat(parts, "\t")
  if line:find("already exits", 1, true)
    or line:find("callbackName:", 1, true)
    or line:find("找不到", 1, true)
    or line:find("sqlite3_", 1, true)
    or line:find("==rViewProxy:checkGui====", 1, true)
  then
    AUDIT.printAlerts[#AUDIT.printAlerts + 1] = {
      frame = simFrame,
      simTime = tonumber(string.format("%.3f", simClock)),
      stage = AUDIT.currentStage,
      activeRpc = AUDIT.activeRxCallback,
      line = line,
    }
  end
  origPrint(...)
end

_G.__HARNESS_TRACEBACK__ = function(errObj)
  local msg = tostring(errObj)
  local tb = debug.traceback(msg, 2)
  recordError("CConnCallbackError", msg, tb)
  return tb
end

-- ============================================================================
-- Frame Scheduler + Time-Accurate Cocos2d-x / Axmol Action Runner
-- ============================================================================
local nextSchedId = 0
local schedEntries = {}
local nodeUpdateEntries = setmetatable({}, { __mode = "k" })
local pendingHttpCallbacks = {}
local activeActionRunners = {}

local function flattenActionSteps(act, out)
  out = out or {}
  if type(act) ~= "table" then return out end
  if act._isSeq and type(act.actions) == "table" then
    for i = 1, #act.actions do
      flattenActionSteps(act.actions[i], out)
    end
  elseif act._isSpawn and type(act.actions) == "table" then
    -- Spawn runs parallel; queue any fn steps with 0 delay and max child delay
    local maxDelay = 0
    for i = 1, #act.actions do
      local sub = flattenActionSteps(act.actions[i], {})
      local dSum = 0
      for j = 1, #sub do
        if sub[j].delay then dSum = dSum + sub[j].delay end
        if sub[j].fn then out[#out + 1] = { fn = sub[j].fn } end
      end
      if dSum > maxDelay then maxDelay = dSum end
    end
    if maxDelay > 0 then out[#out + 1] = { delay = maxDelay } end
  elseif act.delay ~= nil then
    out[#out + 1] = { delay = tonumber(act.delay) or 0 }
  elseif type(act.fn) == "function" then
    out[#out + 1] = { fn = act.fn }
  end
  return out
end

local function cancelActionsForTarget(target)
  if target == nil then return end
  for i = #activeActionRunners, 1, -1 do
    if activeActionRunners[i].target == target then
      table.remove(activeActionRunners, i)
    end
  end
end

local function enqueueNodeAction(target, act)
  local steps = flattenActionSteps(act, {})
  if #steps == 0 then return end
  activeActionRunners[#activeActionRunners + 1] = {
    target = target,
    steps = steps,
    idx = 1,
    wait = (steps[1].delay ~= nil) and steps[1].delay or 0,
  }
end

local function stepActionRunners(dt)
  local snap = {}
  for i = 1, #activeActionRunners do snap[i] = activeActionRunners[i] end
  for i = 1, #snap do
    local r = snap[i]
    if not r.cancelled then
      r.wait = r.wait - dt
      while not r.cancelled and r.idx <= #r.steps and r.wait <= 1e-6 do
        local st = r.steps[r.idx]
        r.idx = r.idx + 1
        if st.fn then
          local ok, err = xpcall(function() st.fn(r.target) end, function(e) return debug.traceback(tostring(e), 2) end)
          if not ok then
            recordError("ActionCallFuncError", tostring(err):match("^[^\n]+") or tostring(err), err)
          end
        end
        if r.idx <= #r.steps then
          local nxt = r.steps[r.idx]
          if nxt.delay ~= nil then
            r.wait = r.wait + nxt.delay
          else
            r.wait = 0
          end
        end
      end
    end
  end
  for i = #activeActionRunners, 1, -1 do
    local r = activeActionRunners[i]
    if r.cancelled or r.idx > #r.steps then
      table.remove(activeActionRunners, i)
    end
  end
end

local function pumpFrames(numFrames, dt, sleepMs)
  numFrames = numFrames or 1
  dt = dt or (1 / 60)
  sleepMs = sleepMs or 2
  for _ = 1, numFrames do
    simFrame = simFrame + 1
    simClock = simClock + dt
    _G.__cpp_pumpEngine(dt, sleepMs)

    if #pendingHttpCallbacks > 0 then
      local batch = pendingHttpCallbacks
      pendingHttpCallbacks = {}
      for i = 1, #batch do
        local ok, err = xpcall(batch[i], function(e) return debug.traceback(tostring(e), 2) end)
        if not ok then
          recordError("HttpCallbackError", tostring(err):match("^[^\n]+") or tostring(err), err)
        end
      end
    end

    stepActionRunners(dt)

    local ids = {}
    for id, _ in pairs(schedEntries) do ids[#ids + 1] = id end
    table.sort(ids)
    for i = 1, #ids do
      local e = schedEntries[ids[i]]
      if e and not e.paused then
        e.acc = e.acc + dt
        if e.interval <= 0 or e.acc >= e.interval then
          local step = (e.interval > 0) and e.acc or dt
          e.acc = 0
          local ok, err = xpcall(function() e.fn(step) end, function(er) return debug.traceback(tostring(er), 2) end)
          if not ok then
            recordError("SchedulerError", tostring(err):match("^[^\n]+") or tostring(err), err)
          end
        end
      end
    end

    local nodes = {}
    for nd, fn in pairs(nodeUpdateEntries) do
      nodes[#nodes + 1] = { nd = nd, fn = fn }
    end
    for i = 1, #nodes do
      local ok, err = xpcall(function() nodes[i].fn(dt) end, function(er) return debug.traceback(tostring(er), 2) end)
      if not ok then
        recordError("NodeUpdateError", tostring(err):match("^[^\n]+") or tostring(err), err)
      end
    end
  end
end
_G.__pumpFrames = pumpFrames

-- ============================================================================
-- STEP 1: Native Axmol v2.11.5 C++ Class Surface (Before NetworkResilienceHook)
-- ============================================================================
local realPlatformGlobal = rawget(_G, "Platform")
local realBtGlobal = rawget(_G, "bt")

local bit = require("bit")
_G.xorBit = bit.bxor
_G.andBit = bit.band
_G.orBit = bit.bor
_G.lshiftBit = bit.lshift
_G.rshiftBit = bit.rshift

local registry = debug.getregistry()
local _toluaSupers = {}
local _udActiveMt = setmetatable({}, { __mode = "k" })
local _nodeParents = setmetatable({}, { __mode = "kv" })
local _nodeDisposedUd = setmetatable({}, { __mode = "k" })

local function _regSuper(sub, sup)
  _toluaSupers[sub] = _toluaSupers[sub] or {}
  _toluaSupers[sub][sup] = true
  if _toluaSupers[sup] then
    for k, v in pairs(_toluaSupers[sup]) do _toluaSupers[sub][k] = v end
  end
end

local function makeNativeClass(typeName, baseCls, extraMethods)
  local mt = extraMethods or {}
  local baseMt = nil
  if type(baseCls) == "table" then
    baseMt = rawget(baseCls, ".isclass") and getmetatable(baseCls) or baseCls
  end
  local baseTypeName = baseMt and baseMt.__tolua_type or nil
  if baseTypeName then _regSuper(typeName, baseTypeName) end
  mt.__tolua_type = typeName
  mt.__cname = typeName
  mt.__base_mt = baseMt
  if baseMt then
    setmetatable(mt, baseMt)
  end
  mt.__index = function(obj, k)
    if type(obj) == "userdata" then
      local um = getmetatable(obj)
      local peer = um and um.__getpeer and um.__getpeer() or nil
      if peer and peer[k] ~= nil then return peer[k] end
      local cur = _udActiveMt[obj] or mt
      while cur do
        local v = rawget(cur, k)
        if v ~= nil then return v end
        cur = cur.__base_mt
      end
      return nil
    end
    local cur = mt
    while cur do
      local v = rawget(cur, k)
      if v ~= nil then return v end
      cur = cur.__base_mt
    end
    return nil
  end
  registry[typeName] = mt

  local cls = { [".isclass"] = true, __cname = typeName }
  setmetatable(cls, mt)
  if rawget(mt, "create") == nil then
    rawset(mt, "create", function()
      local ud = newproxy(true)
      local um = getmetatable(ud)
      local peer = nil
      _udActiveMt[ud] = mt
      um.__index = mt.__index
      um.__newindex = function(_, k, v)
        if not peer then peer = {} end
        peer[k] = v
      end
      um.__getpeer = function() return peer end
      um.__setpeer = function(p) peer = p end
      return ud
    end)
  end
  return cls
end

tolua = {
  type = function(o)
    if type(o) == "userdata" then
      local m = _udActiveMt[o]
      return (m and m.__tolua_type) or "userdata"
    end
    return type(o)
  end,
  rawtype = function(o)
    if type(o) == "userdata" then
      local m = _udActiveMt[o]
      return (m and m.__tolua_type) or "userdata"
    end
    return type(o)
  end,
  isnull = function(o)
    if o == nil then return true end
    if type(o) == "userdata" and _nodeDisposedUd[o] then return true end
    return false
  end,
  cast = function(o, targetType)
    if type(o) ~= "userdata" then return o end
    local targetMt = registry[targetType]
    if type(targetMt) ~= "table" or not targetMt.__tolua_type then return o end
    local curType = _udActiveMt[o] and _udActiveMt[o].__tolua_type
    if curType and (curType == targetType or (_toluaSupers[curType] and _toluaSupers[curType][targetType])) then
      return o
    end
    _udActiveMt[o] = targetMt
    return o
  end,
  getpeer = function(o)
    local mt = type(o) == "userdata" and getmetatable(o)
    return mt and mt.__getpeer and mt.__getpeer() or nil
  end,
  setpeer = function(o, p)
    local mt = type(o) == "userdata" and getmetatable(o)
    if mt and mt.__setpeer then mt.__setpeer(p) end
  end,
}

ax = {}
ax.Object = makeNativeClass("ax.Object", nil, { retain = function() end, release = function() end, autorelease = function(s) return s end })
ax.Node = makeNativeClass("ax.Node", ax.Object, {
  addChild = function(self, ch)
    if ch ~= nil and (type(ch) == "userdata" or type(ch) == "table") then _nodeParents[ch] = self end
  end,
  addNode = function(self, ch)
    if ch ~= nil and (type(ch) == "userdata" or type(ch) == "table") then _nodeParents[ch] = self end
  end,
  removeChild = function(self, ch, cleanup)
    if ch ~= nil then
      _nodeParents[ch] = nil
      cancelActionsForTarget(ch)
      if cleanup and type(ch) == "userdata" then
        _nodeDisposedUd[ch] = true
        local mt = getmetatable(ch)
        if mt and mt.__setpeer then mt.__setpeer(nil) end
      end
    end
  end,
  removeFromParent = function(self)
    _nodeParents[self] = nil
    cancelActionsForTarget(self)
  end,
  removeFromParentAndCleanup = function(self, cleanup)
    _nodeParents[self] = nil
    cancelActionsForTarget(self)
    if cleanup and type(self) == "userdata" then _nodeDisposedUd[self] = true end
  end,
  removeAllChildren = function() end,
  removeAllChildrenWithCleanup = function() end,
  getParent = function(self) return _nodeParents[self] or rawget(_G, "__dummyParentNode") end,
  pause = function() end, resume = function() end,
  setCascadeColorEnabled = function() end, setCascadeOpacityEnabled = function() end,
  isCascadeColorEnabled = function() return true end, isCascadeOpacityEnabled = function() return true end,
  getColor = function() return { r = 255, g = 255, b = 255 } end, getOpacity = function() return 255 end,
  getDisplayedColor = function() return { r = 255, g = 255, b = 255 } end, getDisplayedOpacity = function() return 255 end,
  updateDisplayedColor = function() end, updateDisplayedOpacity = function() end,
  disableCascadeColor = function() end, disableCascadeOpacity = function() end,
  setOpacityModifyRGB = function() end, isOpacityModifyRGB = function() return false end,
  cleanup = function(self) cancelActionsForTarget(self) end,
  sortAllChildren = function() end,
  getActionByTag = function() return nil end,
  getChildren = function() return {} end, getChildrenCount = function() return 0 end,
  getChildByTag = function() return nil end, getChildByName = function() return nil end,
  convertToWorldSpace = function(_, p) return p or { x = 0, y = 0 } end,
  convertToNodeSpace = function(_, p) return p or { x = 0, y = 0 } end,
  convertToWorldSpaceAR = function(_, p) return p or { x = 0, y = 0 } end,
  convertToNodeSpaceAR = function(_, p) return p or { x = 0, y = 0 } end,
  setIgnoreAnchorPointForPosition = function() end,
  ignoreAnchorPointForPosition = function() end,
  isIgnoreAnchorPointForPosition = function() return false end,
  setAnchorPoint = function(_, pt, y)
    if type(pt) == "number" and type(y) == "number" then return end
  end,
  getAnchorPoint = function() return { x = 0.5, y = 0.5 } end,
  setContentSize = function(_, sz, h)
    if type(sz) == "number" and type(h) == "number" then return end
  end,
  getContentSize = function() return { width = 100, height = 100 } end,
  setPosition = function() end, setPositionX = function() end, setPositionY = function() end, setPositionZ = function() end,
  getPosition = function() return 0, 0 end, getPositionX = function() return 0 end, getPositionY = function() return 0 end, getPositionZ = function() return 0 end,
  setRotation = function() end, getRotation = function() return 0 end,
  setSkewX = function() end, setSkewY = function() end,
  setFlipX = function() end, setFlipY = function() end, setFlippedX = function() end, setFlippedY = function() end,
  isFlippedX = function() return false end, isFlippedY = function() return false end,
  setScale = function() end, setScaleX = function() end, setScaleY = function() end,
  getScale = function() return 1 end, getScaleX = function() return 1 end, getScaleY = function() return 1 end,
  setVisible = function() end, isVisible = function() return true end,
  setLocalZOrder = function() end, getLocalZOrder = function() return 0 end,
  setZOrder = function() end, getZOrder = function() return 0 end,
  setGlobalZOrder = function() end,
  getBoundingBox = function() return { x = 0, y = 0, width = 100, height = 100 } end,
  boundingBox = function() return { x = 0, y = 0, width = 100, height = 100 } end,
  getNumberOfRunningActions = function() return 0 end,
  registerScriptHandler = function() end, unregisterScriptHandler = function() end,
  runAction = function(self, act) enqueueNodeAction(self, act); return act end,
  stopAction = function() end, stopActionByTag = function() end,
  stopAllActions = function(self) cancelActionsForTarget(self) end,
  scheduleUpdateWithPriorityLua = function(self, fn) if type(fn) == "function" then nodeUpdateEntries[self] = fn end end,
  unscheduleUpdate = function(self) nodeUpdateEntries[self] = nil end,
  setColor = function() end, setOpacity = function() end,
  setTag = function(self, t) if type(self) == "userdata" then self._tag = t end end,
  getTag = function(self) return (type(self) == "userdata" and self._tag) or 0 end,
  setName = function(self, n) if type(self) == "userdata" then self._widgetName = tostring(n or "") end end,
  getName = function(self) return (type(self) == "userdata" and self._widgetName) or "" end,
  getDescription = function() return "Node" end,
})
_G.__dummyParentNode = ax.Node:create()
ax.Scene = makeNativeClass("ax.Scene", ax.Node, {})
kCCTouchesAllAtOnce = 0; kCCTouchesOneByOne = 1
ax.Layer = makeNativeClass("ax.Layer", ax.Node, {})
ax.LayerColor = makeNativeClass("ax.LayerColor", ax.Layer, {
  create = function() return ax.Layer:create() end,
  changeWidthAndHeight = function() end,
})
ax.LayerGradient = makeNativeClass("ax.LayerGradient", ax.Layer, {
  create = function() return ax.Layer:create() end,
})
ax.Texture2D = makeNativeClass("ax.Texture2D", ax.Object, {
  getPixelsWide = function() return 64 end,
  getPixelsHigh = function() return 64 end,
  getContentSize = function() return { width = 64, height = 64 } end,
  getContentSizeInPixels = function() return { width = 64, height = 64 } end,
})
local _defaultTex2D = ax.Texture2D:create()
ax.Sprite = makeNativeClass("ax.Sprite", ax.Node, {
  createWithSpriteFrame = function() return ax.Sprite:create() end,
  createWithTexture = function() return ax.Sprite:create() end,
  setDisplayFrame = function() end, setSpriteFrame = function() end,
  setTexture = function() end, setTextureRect = function() end,
  setBlendFunc = function() end, getTexture = function() return _defaultTex2D end,
  setState = function() end,
})
ax.SpriteFrame = makeNativeClass("ax.SpriteFrame", ax.Object, {})
ax.SpriteBatchNode = makeNativeClass("ax.SpriteBatchNode", ax.Node, {})
ax.ProgressTimer = makeNativeClass("ax.ProgressTimer", ax.Node, {
  setType = function() end, setPercentage = function() end, getPercentage = function() return 100 end,
  setMidpoint = function() end, setBarChangeRate = function() end, setReverseProgress = function() end,
  setReverseDirection = function() end, setSprite = function() end,
})
ax.ClippingNode = makeNativeClass("ax.ClippingNode", ax.Node, {
  setStencil = function() end, setInverted = function() end, setAlphaThreshold = function() end,
})
ax.DrawNode = makeNativeClass("ax.DrawNode", ax.Node, {
  drawDot = function() end, drawSegment = function() end, drawPolygon = function() end, clear = function() end,
})
ax.RenderTexture = makeNativeClass("ax.RenderTexture", ax.Node, {
  begin = function() end, beginWithClear = function() end, endToLua = function() end, getSprite = function() return ax.Sprite:create() end,
})
ax.ParticleSystemQuad = makeNativeClass("ax.ParticleSystemQuad", ax.Node, {
  stopSystem = function() end, resetSystem = function() end, setAutoRemoveOnFinish = function() end,
})
ax.FastTMXTiledMap = makeNativeClass("ax.FastTMXTiledMap", ax.Node, {
  getLayer = function() return nil end, getObjectGroup = function() return nil end,
})
ax.Label = makeNativeClass("ax.Label", ax.Node, {
  createWithSystemFont = function() return ax.Label:create() end,
  createWithTTF = function() return ax.Label:create() end,
  createWithBMFont = function() return ax.Label:create() end,
  setString = function() end, getString = function() return "" end, setColor = function() end,
  setDimensions = function() end, setHorizontalAlignment = function() end, setVerticalAlignment = function() end,
  setSystemFontName = function() end, getSystemFontName = function() return "Arial" end,
  enableOutline = function() end, enableShadow = function() end, disableEffect = function() end,
  getDescription = function() return "Label" end,
})
ax.LabelAtlas = makeNativeClass("ax.LabelAtlas", ax.Node, {
  setString = function() end, getString = function() return "" end,
})
ax.MenuItem = makeNativeClass("ax.MenuItem", ax.Node, { registerScriptTapHandler = function() end, setEnabled = function() end })
ax.MenuItemLabel = makeNativeClass("ax.MenuItemLabel", ax.MenuItem, {})
ax.MenuItemSprite = makeNativeClass("ax.MenuItemSprite", ax.MenuItem, {})
ax.MenuItemImage = makeNativeClass("ax.MenuItemImage", ax.MenuItem, {})
ax.Menu = makeNativeClass("ax.Menu", ax.Layer, {})
ax.ScrollView = makeNativeClass("ax.ScrollView", ax.Layer, {
  setMinScale = function() end, setMaxScale = function() end,
})

ax.Scheduler = makeNativeClass("ax.Scheduler", ax.Object, {
  scheduleScriptFunc = function(_, fn, iv, paused)
    nextSchedId = nextSchedId + 1
    schedEntries[nextSchedId] = { fn = fn, interval = tonumber(iv) or 0, paused = paused and true or false, acc = 0 }
    return nextSchedId
  end,
  unscheduleScriptEntry = function(_, id)
    if id then schedEntries[id] = nil end
  end,
  setTimeScale = function() end,
  getTimeScale = function() return 1 end,
})
local schedInst = ax.Scheduler:create()
local runningScene = ax.Scene:create()
local rvInst = {
  getDesignResolutionSize = function() return { width = 1136, height = 640 } end,
  getFrameSize = function() return { width = 1136, height = 640 } end,
  setDesignResolutionSize = function() end,
}
local tcInst = {
  addImage = function() return nil end,
  addImageAsync = function(_, _, cb) if type(cb) == "function" then cb(nil) end end,
  getTextureForKey = function() return nil end,
  textureForKey = function() return nil end,
  removeAllTextures = function() end,
  removeUnusedTextures = function() end,
  removeTextureForKey = function() end,
  removeTexture = function() end,
  getCachedTextureInfo = function() return "" end,
}
local dirInst = {
  getRunningScene = function() return runningScene end,
  runWithScene = function(_, sc) runningScene = sc or runningScene end,
  replaceScene = function(_, sc) runningScene = sc or runningScene end,
  pushScene = function(_, sc) runningScene = sc or runningScene end,
  popScene = function() end,
  getScheduler = function() return schedInst end,
  getActionManager = function() return { pauseAllRunningActions = function() return {} end, resumeTargets = function() end } end,
  getRenderView = function() return rvInst end,
  getRenderer = function() return { render = function() end } end,
  getTextureCache = function() return tcInst end,
  getEventDispatcher = function() return { addEventListenerWithSceneGraphPriority = function() end, removeEventListener = function() end } end,
  getWinSize = function() return { width = 1136, height = 640 } end,
  getVisibleSize = function() return { width = 1136, height = 640 } end,
  getVisibleOrigin = function() return { x = 0, y = 0 } end,
  setAnimationInterval = function() end,
  setStatsDisplay = function() end,
}
ax.Director = { getInstance = function() return dirInst end, getCurrentTime = function() return simClock end }
ax.TextureCache = {
  getInstance = function() return tcInst end,
  addImage = function(_, p) return tcInst:addImage(p) end,
  getTextureForKey = function(_, k) return tcInst:getTextureForKey(k) end,
}
ax.SpriteFrameCache = { getInstance = function() return {
  addSpriteFramesWithFile = function(_, pl) if pl then _G.__cpp_loadArmatureAsset("", tostring(pl)) end end,
  addSpriteFrames = function(_, pl) if pl then _G.__cpp_loadArmatureAsset("", tostring(pl)) end end,
  removeSpriteFramesFromFile = function() end,
  removeUnusedSpriteFrames = function() end,
  removeSpriteFrames = function() end,
  getSpriteFrameByName = function() return ax.Sprite:create() end,
  spriteFrameByName = function() return ax.Sprite:create() end,
} end, destroyInstance = function() end }
ax.AnimationCache = { getInstance = function() return { getAnimation = function() return nil end } end, destroyInstance = function() end }
ax.Application = { getInstance = function() return { getTargetPlatform = function() return 0 end } end }
local userDefaultStore = {}
ax.UserDefault = { getInstance = function()
  return {
    getStringForKey = function(_, k, d) return userDefaultStore[k] or d or "" end,
    setStringForKey = function(_, k, v) userDefaultStore[k] = tostring(v) end,
    getIntegerForKey = function(_, k, d) return userDefaultStore[k] or d or 0 end,
    setIntegerForKey = function(_, k, v) userDefaultStore[k] = tonumber(v) or 0 end,
    getBoolForKey = function(_, k, d) return userDefaultStore[k] ~= nil and userDefaultStore[k] or (d or false) end,
    setBoolForKey = function(_, k, v) userDefaultStore[k] = v and true or false end,
    flush = function() end,
  }
end }

local searchPaths = { WRITABLE, WRITABLE .. "Resources", REPO, RES, RES .. "/database", RES .. "/jsonUI" }
local fuInst = {
  isFileExist = function(_, p) return _G.__cpp_resolveAssetPath(tostring(p or "")) ~= nil end,
  isDirectoryExist = function(_, _) return true end,
  getStringFromFile = function(_, p)
    local s = _G.__cpp_readDecryptedAsset(tostring(p or ""))
    return s or ""
  end,
  fullPathForFilename = function(_, p)
    return _G.__cpp_resolveAssetPath(tostring(p or "")) or tostring(p or "")
  end,
  getWritablePath = function() return WRITABLE end,
  getDefaultResourceRootPath = function() return REPO end,
  getSearchPaths = function() return searchPaths end,
  setSearchPaths = function(_, t) searchPaths = t end,
  addSearchPath = function(_, p) searchPaths[#searchPaths + 1] = p end,
  removeSearchPath = function() end,
  removeAllPaths = function() end,
  purgeCachedEntries = function() end,
}
ax.FileUtils = { getInstance = function() return fuInst end }

-- Actions (Sequence, Spawn, DelayTime, CallFunc, etc.)
local function _noopAct(...) return { _act = true } end
ax.Sequence = { create = function(_, ...) return { _isSeq = true, actions = { ... } } end }
ax.Spawn    = { create = function(_, ...) return { _isSpawn = true, actions = { ... } } end }
ax.DelayTime = { create = function(_, d) return { delay = tonumber(d) or 0 } end }
ax.CallFunc  = { create = function(_, fn) return { fn = fn } end }
for _, actName in ipairs({
  "Action", "FiniteTimeAction", "ActionInterval", "Speed", "Follow", "Repeat",
  "MoveTo", "MoveBy", "ScaleTo", "ScaleBy", "RotateTo", "RotateBy", "SkewTo", "SkewBy",
  "JumpTo", "JumpBy", "BezierTo", "BezierBy", "Blink", "FadeIn", "FadeOut", "FadeTo",
  "TintTo", "TintBy", "Show", "Hide", "Place", "RemoveSelf", "ToggleVisibility",
  "OrbitCamera", "ProgressTo", "ProgressFromTo",
}) do
  ax[actName] = ax[actName] or { create = _noopAct }
end
ax.RepeatForever = { create = function(_, inner) return { repeatForever = true, inner = inner } end }
for _, easeName in ipairs({
  "EaseIn", "EaseOut", "EaseInOut", "EaseSineIn", "EaseSineOut", "EaseSineInOut",
  "EaseBackIn", "EaseBackOut", "EaseBackInOut", "EaseBounceIn", "EaseBounceOut", "EaseBounceInOut",
  "EaseElasticIn", "EaseElasticOut", "EaseElasticInOut", "EaseExponentialIn", "EaseExponentialOut", "EaseExponentialInOut",
}) do
  ax[easeName] = ax[easeName] or { create = function(_, a) return a end }
end

local function recordMainLoadingLabel(valStr)
  if valStr ~= AUDIT.lastMainLoadingLabel then
    AUDIT.lastMainLoadingLabel = valStr
    AUDIT.mainLoadingLabelTimeline[#AUDIT.mainLoadingLabelTimeline + 1] = {
      frame = simFrame,
      simTime = tonumber(string.format("%.3f", simClock)),
      label = valStr,
      stage = AUDIT.currentStage,
    }
    origPrint(string.format("  [MainLoading Label_rate][frame=%d t=%.2fs] %s", simFrame, simClock, valStr))
  end
end

local makeWidgetForName
axui = {}
axui.Widget = makeNativeClass("axui.Widget", ax.Node, {
  setTouchEnabled = function() end, isTouchEnabled = function() return false end,
  ignoreContentAdaptWithSize = function() end, isIgnoreContentAdaptWithSize = function() return false end,
  enableOutline = function() end, enableShadow = function() end, disableEffect = function() end,
  enableTitleStroke = function() end,
  addTouchEventListener = function() end,
  clone = function() return axui.Layout:create() end,
  getDescription = function() return "Widget" end,
  getVirtualRenderer = function(s)
    local t = (tolua.rawtype or tolua.type)(s)
    if t == "axui.Text" or t == "axui.TextBMFont" or t == "axui.TextAtlas" then
      return ax.Label:create()
    end
    return ax.Sprite:create()
  end,
  getTitleRenderer = function() return ax.Label:create() end,
  getUIByName = function(_, n) return makeWidgetForName(n) end,
  getChildByName = function(_, n) return makeWidgetForName(n) end,
})

local function widgetSetStringImpl(self, v)
  local s = tostring(v or "")
  if type(self) == "userdata" then
    self._txtVal = s
    if self._widgetName == "Label_rate" then
      recordMainLoadingLabel(s)
    end
  end
end

for _, n in ipairs({ "Layout", "Button", "CheckBox", "ImageView", "Text", "TextAtlas", "TextBMFont", "LoadingBar", "Slider", "TextField", "ScrollView", "ListView", "PageView", "Scale9Sprite", "EditBox" }) do
  axui[n] = makeNativeClass("axui." .. n, axui.Widget, {
    setBackGroundColorType = function() end, setBackGroundColor = function() end,
    setBackGroundColorOpacity = function() end, setFontSize = function() end,
    setFontName = function() end, setFontColor = function() end,
    setString = widgetSetStringImpl,
    getString = function(self) return (type(self) == "userdata" and self._txtVal) or "" end,
    setPlaceHolder = function() end, getPlaceHolder = function() return "" end,
    setText = widgetSetStringImpl,
    getText = function(self) return (type(self) == "userdata" and self._txtVal) or "" end,
    setFont = function() end, setPlaceholderFont = function() end,
    setPlaceholderFontName = function() end, setPlaceholderFontSize = function() end,
    setPlaceHolderColor = function() end, setPlaceholderFontColor = function() end,
    setTextColor = function() end, setTouchPriority = function() end,
    m_pEditBoxImpl = function() return ax.Label:create() end,
    setMaxLengthEnabled = function() end, isMaxLengthEnabled = function() return false end,
    setMaxLength = function() end, getMaxLength = function() return 20 end,
    setPasswordEnabled = function() end, isPasswordEnabled = function() return false end,
    setPasswordStyleText = function() end, addEventListener = function() end,
    addScrollViewEventListener = function() end,
    setSelected = function() end, isSelected = function() return false end,
    setTouchSize = function() end, setTouchAreaEnabled = function() end,
    setTextHorizontalAlignment = function() end, setTextVerticalAlignment = function() end,
    setInputMode = function() end, setInputFlag = function() end, setReturnType = function() end,
    registerScriptEditBoxHandler = function() end,
    setTitleText = function() end, getTitleText = function() return "" end, getTitleRenderer = function() return ax.Label:create() end,
    setTitleFontSize = function() end, setTitleFontName = function() end, setTitleColor = function() end,
    loadTexture = function(self, f) if type(self) == 'userdata' then self._renderFile = tostring(f or '') end end, loadTextures = function() end,
    getRenderFile = function(self) return { type = 0, file = (type(self) == 'userdata' and self._renderFile) or '', plist = '' } end,
    loadTextureNormal = function() end, loadTexturePressed = function() end, loadTextureDisabled = function() end,
    setPercent = function() end, getPercent = function() return 0 end,
    setScale9Enabled = function() end, setCapInsets = function() end, getCapInsets = function() return { x = 0, y = 0, width = 0, height = 0 } end,
    setClippingEnabled = function() end, setClippingType = function() end, setBackGroundImage = function() end,
    setBackGroundImageScale9Enabled = function() end, setBackGroundImageCapInsets = function() end,
    setDirection = function() end, getDirection = function() return 1 end, setBounceEnabled = function() end, setInertiaScrollEnabled = function() end,
    setInnerContainerSize = function() end, getInnerContainerSize = function() return { width = 100, height = 100 } end,
    getInnerContainer = function() return axui.Layout:create() end,
    jumpToTop = function() end, jumpToBottom = function() end,
    jumpToLeft = function() end, jumpToRight = function() end,
    jumpToPercentVertical = function() end, jumpToPercentHorizontal = function() end,
    scrollToTop = function() end, scrollToBottom = function() end,
    removeAllItems = function() end, pushBackCustomItem = function() end, insertCustomItem = function() end,
    getItems = function() return {} end, getItem = function() return nil end, getCurSelectedIndex = function() return 0 end,
    getCurPageIndex = function() return 0 end, scrollToPage = function() end, addPage = function() end, removeAllPages = function() end,
    setBright = function() end, setBrightStyle = function() end, setEnabled = function() end, isEnabled = function() return true end,
  })
end
makeWidgetForName = function(name)
  local s = tostring(name or "")
  local w
  if s:find("^LabelBMFont") or s:find("_LabelBMFont") then w = axui.TextBMFont:create()
  elseif s:find("^LabelAtlas") or s:find("_LabelAtlas") then w = axui.TextAtlas:create()
  elseif s:find("^Label") or s:find("^Text") or s:find("^tfd_") then w = axui.Text:create()
  elseif s:find("^Button") or s:find("^btn_") then w = axui.Button:create()
  elseif s:find("^Image") or s:find("^img_") then w = axui.ImageView:create()
  elseif s:find("^LoadingBar") or s:find("^bar_") then w = axui.LoadingBar:create()
  elseif s:find("^CheckBox") or s:find("^cbx_") then w = axui.CheckBox:create()
  elseif s:find("^ScrollView") or s:find("^sv_") then w = axui.ScrollView:create()
  elseif s:find("^ListView") or s:find("^lsv_") then w = axui.ListView:create()
  elseif s:find("^PageView") or s:find("^pv_") then w = axui.PageView:create()
  elseif s:find("^TextField") then w = axui.TextField:create()
  else w = axui.Layout:create() end
  if type(w) == "userdata" then w._widgetName = s end
  return w
end
axui.RichElement = makeNativeClass("axui.RichElement", ax.Object, {})
axui.RichElementText = makeNativeClass("axui.RichElementText", axui.RichElement, { create = function() return axui.RichElement:create() end })
axui.RichElementImage = makeNativeClass("axui.RichElementImage", axui.RichElement, { create = function() return axui.RichElement:create() end })
axui.RichElementCustomNode = makeNativeClass("axui.RichElementCustomNode", axui.RichElement, { create = function() return axui.RichElement:create() end })
axui.RichElementNewLine = makeNativeClass("axui.RichElementNewLine", axui.RichElement, { create = function() return axui.RichElement:create() end })
axui.RichText = makeNativeClass("axui.RichText", axui.Widget, {
  pushBackElement = function() end, insertElement = function() end, removeElement = function() end,
  formatText = function() end, setVerticalSpace = function() end,
})
axui.Helper = {
  seekWidgetByName = function(_, _root, nm) return makeWidgetForName(nm) end,
  seekWidgetByTag = function() return axui.Layout:create() end,
}

ccs = {
  GUIReader = { getInstance = function() return { widgetFromJsonFile = function() return axui.Layout:create() end } end, destroyInstance = function() end },
  SceneReader = { getInstance = function() return { createNodeWithSceneFile = function() return ax.Node:create() end } end, destroyInstance = function() end },
  ActionManagerEx = { getInstance = function() return { playActionByName = function() end, releaseActions = function() end } end, destroyInstance = function() end },
  ArmatureDataManager = { getInstance = function() return {
    addArmatureFileInfo = function(_, a1, a2, a3)
      if a3 ~= nil then
        _G.__cpp_loadArmatureAsset(tostring(a3), tostring(a2))
      elseif a1 ~= nil then
        local xmlb = tostring(a1)
        local plist = xmlb:gsub("%.xmlb$", ".plist"):gsub("%.ExportJson$", ".plist")
        _G.__cpp_loadArmatureAsset(xmlb, plist)
      end
    end,
    removeArmatureFileInfo = function() end,
  } end, destroyInstance = function() end },
  Skin = makeNativeClass("ccs.Skin", ax.Sprite, {
    getDescription = function() return "<Sprite | Tag = -1, TextureID = 0>" end,
    getVirtualRenderer = function() return ax.Sprite:create() end,
  }),
  Bone = makeNativeClass("ccs.Bone", ax.Node, {
    getDescription = function() return "<Node | Tag = -1" end,
    getVirtualRenderer = function() return ax.Sprite:create() end,
    getChildren = function() return { ccs.Skin:create() } end,
    getChildrenCount = function() return 1 end,
    changeDisplayWithIndex = function() end,
    addDisplay = function() end,
  }),
  ArmatureAnimation = makeNativeClass("ccs.ArmatureAnimation", ax.Object, {
    play = function() end, playWithIndex = function() end,
    stop = function() end, pause = function() end, resume = function() end,
    gotoAndPlay = function() end, gotoAndPause = function() end,
    setSpeedScale = function() end, setProcessScale = function() end,
    setMovementEventCallFunc = function() end, setFrameEventCallFunc = function() end,
  }),
  Armature = makeNativeClass("ccs.Armature", ax.Node, {
    getDescription = function() return "<Node | Tag = -1" end,
    getVirtualRenderer = function() return ax.Sprite:create() end,
    getChildren = function() return { ccs.Bone:create() } end,
    getChildrenCount = function() return 1 end,
    getBone = function() return ccs.Bone:create() end,
    getBoneDic = function() return {} end,
    getAnimation = function() return ccs.ArmatureAnimation:create() end,
  }),
}

TouchGroup = makeNativeClass("TouchGroup", ax.Layer, {
  addWidget = function(self, w) if w ~= nil then _nodeParents[w] = self end end,
  removeWidget = function(_, w) if w ~= nil then _nodeParents[w] = nil end end,
  getWidgetByTag = function() return nil end,
  getWidgetByName = function(_, n) return makeWidgetForName(n) end,
  getRootWidget = function(s) return s end,
  clear = function() end,
  clearTouchStat = function() end,
  setTouchPriority = function() end,
  getTouchPriority = function() return 0 end,
})

local saeInst = {
  playBackgroundMusic = function() end, stopBackgroundMusic = function() end, pauseBackgroundMusic = function() end,
  resumeBackgroundMusic = function() end, isBackgroundMusicPlaying = function() return false end,
  setBackgroundMusicVolume = function() end, getBackgroundMusicVolume = function() return 1 end,
  playEffect = function() return 1 end, stopEffect = function() end, stopAllEffects = function() end,
  setEffectsVolume = function() end, getEffectsVolume = function() return 1 end,
  preloadBackgroundMusic = function() end, preloadEffect = function() end, unloadEffect = function() end,
}
SimpleAudioEngine = { sharedEngine = function() return saeInst end, getInstance = function() return saeInst end }
assert(loadfile("/home/spark/tmp_build/agent_fix_6/axmol_auto_methods.lua"))()

local cppSpine = assert(_G.__CPP_SPINE42, "Missing __CPP_SPINE42")
local SpineCls = makeNativeClass("SpineLuaAnimation", ax.Node, {
  hasSkeletonData        = function(_, id) return cppSpine.hasSkeletonData(nil, id) end,
  setSkeletonDataToCache = function(_, id, j, a, sc) return cppSpine.setSkeletonDataToCache(nil, id, j, a, sc) end,
  createFromCache        = function(_, id) return cppSpine.createFromCache(nil, id) end,
  removeSkeletonData     = function(_, id) return cppSpine.removeSkeletonData(nil, id) end,
  removeAllSkeletonData  = function(_) return cppSpine.removeAllSkeletonData() end,
  getAnimationCount      = function(self) return cppSpine.getAnimationCount(self) end,
  getAnimationName       = function(self, idx) return cppSpine.getAnimationName(self, idx) end,
  setAnimation           = function(self, tr, nm, lp) return cppSpine.setAnimation(self, tr, nm, lp) end,
  addAnimation           = function(self, tr, nm, lp, d) return cppSpine.addAnimation(self, tr, nm, lp, d) end,
  setMix                 = function(self, f, t, d) return cppSpine.setMix(self, f, t, d) end,
  clearTrack             = function(self, tr) return cppSpine.clearTrack(self, tr) end,
  clearTracks            = function(self) return cppSpine.clearTracks(self) end,
  setTimeScale           = function(self, sc) return cppSpine.setTimeScale(self, sc) end,
  update                 = function(self, dt) return cppSpine.update(self, dt) end,
  boundingBox            = function(self) return cppSpine.boundingBox(self) end,
  setLuaStartListener    = function(self, tr, cb) return cppSpine.setLuaStartListener(self, tr, cb) end,
  setLuaEndListener      = function(self, tr, cb) return cppSpine.setLuaEndListener(self, tr, cb) end,
  setLuaCompleteListener = function(self, tr, cb) return cppSpine.setLuaCompleteListener(self, tr, cb) end,
  setLuaEventListener    = function(self, tr, cb) return cppSpine.setLuaEventListener(self, tr, cb) end,
})
spine = { SpineLuaAnimation = SpineCls }
_G.SpineLuaAnimation = SpineCls
_G.__wrapCppSpineNode = function(cppPtr, gcBox)
  local ud = SpineCls:create()
  ud.__cpp_spine_ptr = cppPtr
  ud.__cpp_spine_gc  = gcBox
  return ud
end

-- Strict CConfigurationManager matching CConfigManager.cpp:251-305 (NO smartMockTable, NO id="1" fallback!)
local function makeMockCCStr(s)
  return { getCString = function() return tostring(s) end }
end
local function makeMockCCArr(items)
  return {
    count = function() return #items end,
    objectAtIndex = function(_, i) return items[i + 1] end,
  }
end

CConfigurationManager = {
  sharedConfigurationManager = function()
    return {
      getTable = function(_, dbPath, tblName)
        local cols = _G.__cpp_sqliteGetCols(tostring(dbPath), tostring(tblName))
        if not cols then
          return nil
        end
        local colObjs = {}
        for i = 1, #cols do colObjs[i] = makeMockCCStr(cols[i]) end
        local colArr = makeMockCCArr(colObjs)
        return {
          getColumnName = function() return colArr end,
          getColName    = function() return colArr end,
          getRowById    = function(_, id)
            local vals = _G.__cpp_sqliteGetRowById(tostring(dbPath), tostring(tblName), tostring(id))
            if not vals then
              return nil
            end
            local out = {}
            for i = 1, #vals do out[i] = makeMockCCStr(vals[i]) end
            return makeMockCCArr(out)
          end,
          getIdsByConditionStr = function(_, cond)
            local ids = _G.__cpp_sqliteGetIdsByCond(tostring(dbPath), tostring(tblName), tostring(cond or ""))
            local out = {}
            if type(ids) == "table" then
              for i = 1, #ids do out[i] = makeMockCCStr(ids[i]) end
            end
            return makeMockCCArr(out)
          end,
          release = function() end,
        }
      end
    }
  end
}

CNetwork = assert(_G.__CPP_CNETWORK, "Missing __CPP_CNETWORK")
CTimer = {
  create = function()
    return {
      registerHandler = function() end,
      addEvent = function() end,
      start = function() end,
      stop = function() end,
      getCurrentTime = function() return math.floor((os.time() + simClock) * 1000) end,
    }
  end,
  getCurrentTime = function() return math.floor((os.time() + simClock) * 1000) end,
}
BTUtil = {
  getPlatform = function() return "win32" end,
  getTime = function() return os.time() + math.floor(simClock) end,
  getMilliTime = function() return math.floor((os.time() + simClock) * 1000) end,
}
GameUtil = {
  isDir = function() return false end,
  readdir = function() return {} end,
  unlink = function() end,
  rmdir = function() end,
  mkdir = function(_, p)
    if type(p) == "string" and p:find("^/home/spark/tmp_build/ambitious_campaign/pillar_1_100x") then
      os.execute('mkdir -p "' .. p .. '"')
    end
    return true
  end,
  getCurrentTime = function() return math.floor((os.time() + simClock) * 1000) end,
  getTimezone = function() return 7 end,
  getDeviceId = function() return "agent_fix_6_dev01" end,
  zipData = function(_, data) return _G.__cpp_zlibCompress(tostring(data or "")) end,
  unzipData = function(_, data) return _G.__cpp_zlibDecompress(tostring(data or "")) end,
}
CLuaFuncs = { sharedLuaFuncs = function() return { addHandler = function() end } end }

LuaHttpRequest = {
  newRequest = function()
    local st = { reqType = 0, url = "", body = nil, cb = nil }
    return {
      setRequestType = function(_, t) st.reqType = t end,
      setTimeoutForConnect = function() end,
      setTimeoutForRead = function() end,
      setLowSpeed = function() end,
      setTimeoutForLowSpeed = function() end,
      setTag = function() end,
      setHeaders = function() end,
      addHeader = function() end,
      setUrl = function(_, u) st.url = tostring(u or "") end,
      setRequestData = function(_, d) st.body = tostring(d or "") end,
      setResponseScriptFunc = function(_, fn) st.cb = fn end,
      retain = function() end,
      release = function() end,
      _state = st,
    }
  end
}
setmetatable(LuaHttpRequest, { __index = LuaHttpRequest })
CCHttpRequest = { kHttpGet = 0, kHttpPost = 1, kHttpPut = 2, kHttpDelete = 3 }
CCHttpClient = {
  getInstance = function()
    return {
      send = function(client, req)
        local st = req and req._state
        if not st then return end
        local method = (st.reqType == 1) and "POST" or "GET"
        local res = _G.__cpp_httpPerform(method, st.url, st.body)
        if type(st.cb) == "function" then
          local respObj = {
            isSucceed = function() return res.ok and res.status >= 200 and res.status < 400 end,
            getResponseCode = function() return res.status end,
            getResponseData = function() return res.body end,
            getResponseDataString = function() return res.body end,
            getErrorBuffer = function() return res.error or "" end,
          }
          pendingHttpCallbacks[#pendingHttpCallbacks + 1] = function()
            st.cb(client, respObj)
          end
        end
      end
    }
  end
}
CCCrypto = { MD5Lua = function(_, s) return _G.__cpp_md5Hex(tostring(s or "")) end }
Platform = realPlatformGlobal
bt = realBtGlobal

CCMessageBox = function(msg, title)
  AUDIT.msgBoxes[#AUDIT.msgBoxes + 1] = {
    frame = simFrame,
    simTime = tonumber(string.format("%.3f", simClock)),
    stage = AUDIT.currentStage,
    title = tostring(title or ""),
    msg = tostring(msg or ""),
  }
  origPrint(string.format("  [CCMessageBox][%s] title='%s' msg='%s'",
    AUDIT.currentStage, tostring(title), tostring(msg):gsub("\n", " | ")))
end
