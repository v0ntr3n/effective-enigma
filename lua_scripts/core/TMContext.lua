local TMContext = rawget(_G, "TMContext")
if type(TMContext) ~= "table" then
  TMContext = {}
end
TMContext.SERVICES = {
  "databaseManager",
  "mainData",
  "shopManager",
  "bagManager",
  "decomposeManager",
  "rewardManager",
  "spendManager",
  "costManager",
  "floatTipsManager",
  "fullScreenTipsManager",
  "userHeadManager",
  "legionCrossServerRedManager",
  "priceIconFactory",
  "itemFactory",
  "panelNameConst",
  "sceneNameConst",
  "noteConst",
  "netConst",
  "network",
  "redPointManager",
  "heroDressStoryManager",
  "linkTargetManager",
  "mainRedPointManager",
  "battleManager",
  "rewardListInfoManager",
  "fcChangeMotionItem",
  "openSwitchConst",
  "linkTargetTypeConst",
  "menuConst",
  "shopConst",
  "superMapConst"
}
local CONST_SERVICES = {
  panelNameConst = true,
  sceneNameConst = true,
  noteConst = true,
  netConst = true,
  openSwitchConst = true,
  linkTargetTypeConst = true,
  menuConst = true,
  shopConst = true,
  superMapConst = true
}
local ROOT_STOP_NAMES = {
  ["lib.Class"] = true,
  ["lib/Class"] = true,
  ["ui.BaseUI"] = true,
  ["ui/BaseUI"] = true,
  ["ui.BasePanel"] = true,
  ["ui/BasePanel"] = true,
  ["ui.BaseScene"] = true,
  ["ui/BaseScene"] = true,
  ["ui.BaseListViewCell"] = true,
  ["ui/BaseListViewCell"] = true,
  ["core.BaseProxy"] = true,
  ["core/BaseProxy"] = true,
  ["core.BaseProxy_TM"] = true,
  ["core/BaseProxy_TM"] = true
}
local SKIP_FIELD_KEYS = { _M = true, _NAME = true, _PACKAGE = true, super = true, _ins = true, __type = true }
local SKIP_FN_KEYS = {
  new = true,
  create = true,
  extend = true,
  extend_table = true,
  define = true,
  ins = true,
  clearUserData = true,
  _dealGetterAndSetterMap = true,
  getGetterAndSetterList = true
}
TMContext.DEFAULT_ALIAS_MODULES = { "core.tm_aliases_modules", "core.tm_aliases_struct_data", "core.tm_aliases_ui" }
TMContext._savedMainGlobals = TMContext._savedMainGlobals or {}
TMContext._savedKeys = TMContext._savedKeys or {}
TMContext._constFallbacks = TMContext._constFallbacks or {}
TMContext._bridgedMainDataFields = TMContext._bridgedMainDataFields or {}
TMContext._aliasRegistry = TMContext._aliasRegistry or {}
TMContext._aliasModuleCache = TMContext._aliasModuleCache or {}
TMContext._serviceSet = TMContext._serviceSet or {}
TMContext._mainGlobalsDepth = TMContext._mainGlobalsDepth or 0
TMContext._pushGuardDepth = TMContext._pushGuardDepth or 0
for i = 1, #TMContext.SERVICES do
  TMContext._serviceSet[TMContext.SERVICES[i]] = true
end
local unpackFn = unpack or table.unpack
local function _normalizeSpec(spec)
  if type(spec) ~= "string" then
    return nil, nil
  end
  local clean = string.gsub(spec, "^%s+", "")
  clean = string.gsub(clean, "%s+$", "")
  clean = string.gsub(clean, "\\", "/")
  clean = string.gsub(clean, "%.lua$", "")
  clean = string.gsub(clean, "^%./", "")
  clean = string.gsub(clean, "^/+", "")
  clean = string.gsub(clean, "/+", "/")
  if clean == "" then
    return nil, nil
  end
  local dotForm = string.gsub(clean, "/", ".")
  dotForm = string.gsub(dotForm, "%.+", ".")
  local slashForm = string.gsub(dotForm, "%.", "/")
  return dotForm, slashForm
end
local function _isTmModuleSpec(spec)
  if type(spec) ~= "string" then
    return false
  end
  return string.find(spec, "game.game_TM.", 1, true) ~= nil or string.find(spec, "game/game_TM/", 1, true) ~= nil or string.find(spec, "^@tm%.") ~= nil
end
local function _getNestedGlobal(dotName)
  local cur = _G
  for seg in string.gmatch(dotName, "[^%.]+") do
    if type(cur) ~= "table" then
      return nil
    end
    cur = rawget(cur, seg)
    if cur == nil then
      return nil
    end
  end
  return cur
end
local function _populateNestedGlobal(dotName, modTbl)
  local segments = {}
  for seg in string.gmatch(dotName, "[^%.]+") do
    segments[#segments + 1] = seg
  end
  if #segments == 0 then
    return
  end
  local cur = _G
  for i = 1, #segments - 1 do
    local seg = segments[i]
    local nextTbl = rawget(cur, seg)
    if type(nextTbl) ~= "table" then
      nextTbl = {}
      rawset(cur, seg, nextTbl)
    end
    cur = nextTbl
  end
  rawset(cur, segments[#segments], modTbl)
end
local function _applyPackageSeeall(modTbl)
  local mt = getmetatable(modTbl)
  local prevIndex = mt and mt.__index or nil
  if prevIndex == nil and type(package) == "table" and type(package.seeall) == "function" then
    package.seeall(modTbl)
    return
  end
  if prevIndex == nil or prevIndex == _G then
    local nextMt = mt or {}
    nextMt.__index = _G
    setmetatable(modTbl, nextMt)
  elseif type(prevIndex) == "function" then
    local nextMt = mt or {}
    nextMt.__index = function(tt, k)
      local v = prevIndex(tt, k)
      if v ~= nil then
        return v
      end
      return _G[k]
    end
    setmetatable(modTbl, nextMt)
  elseif type(prevIndex) == "table" then
    local nextMt = mt or {}
    nextMt.__index = function(_, k)
      local v = prevIndex[k]
      if v ~= nil then
        return v
      end
      return _G[k]
    end
    setmetatable(modTbl, nextMt)
  end
end
local function _attachConstFallback(tmConst, mainConst)
  if type(tmConst) ~= "table" or type(mainConst) ~= "table" or tmConst == mainConst then
    return
  end
  if TMContext._constFallbacks[tmConst] ~= nil then
    return
  end
  local mt = getmetatable(tmConst)
  if mt == nil then
    TMContext._constFallbacks[tmConst] = { hadMt = false }
    setmetatable(tmConst, { __index = mainConst })
    return
  end
  local origIndex = mt.__index
  TMContext._constFallbacks[tmConst] = { hadMt = true, mt = mt, origIndex = origIndex }
  if type(origIndex) == "function" then
    mt.__index = function(t, k)
      local v = origIndex(t, k)
      if v ~= nil then
        return v
      end
      return mainConst[k]
    end
  elseif type(origIndex) == "table" then
    mt.__index = function(_, k)
      local v = origIndex[k]
      if v ~= nil then
        return v
      end
      return mainConst[k]
    end
  else
    mt.__index = mainConst
  end
  setmetatable(tmConst, mt)
end
local function _detachAllConstFallbacks()
  for tmConst, info in pairs(TMContext._constFallbacks) do
    if type(tmConst) == "table" and type(info) == "table" then
      if info.hadMt and type(info.mt) == "table" then
        info.mt.__index = info.origIndex
        setmetatable(tmConst, info.mt)
      else
        setmetatable(tmConst, nil)
      end
    end
  end
  TMContext._constFallbacks = {}
end
function TMContext.isActive()
  local gTbl = rawget(_G, "g")
  return (type(gTbl) == "table" and rawget(gTbl, "isTM") == true) or rawget(_G, "IS_IN_TM") == true
end
function TMContext.get(serviceName)
  if type(serviceName) ~= "string" or serviceName == "" then
    return nil
  end
  local gTbl = rawget(_G, "g")
  if type(gTbl) ~= "table" then
    return nil
  end
  if TMContext.isActive() then
    local tmVal = rawget(gTbl, serviceName .. "_TM")
    if tmVal == nil then
      tmVal = gTbl[serviceName .. "_TM"]
    end
    if tmVal ~= nil then
      return tmVal
    end
    return gTbl[serviceName]
  end
  if TMContext._savedKeys[serviceName] then
    return TMContext._savedMainGlobals[serviceName]
  end
  return gTbl[serviceName]
end
function TMContext.getMain(serviceName)
  if type(serviceName) ~= "string" or serviceName == "" then
    return nil
  end
  if TMContext._savedKeys[serviceName] then
    return TMContext._savedMainGlobals[serviceName]
  end
  local gTbl = rawget(_G, "g")
  if type(gTbl) ~= "table" then
    return nil
  end
  return gTbl[serviceName]
end
function TMContext.registerService(serviceName)
  if type(serviceName) == "string" and serviceName ~= "" and not TMContext._serviceSet[serviceName] then
    TMContext._serviceSet[serviceName] = true
    TMContext.SERVICES[#TMContext.SERVICES + 1] = serviceName
  end
end
function TMContext.enter()
  local gTbl = rawget(_G, "g")
  if type(gTbl) ~= "table" then
    gTbl = {}
    rawset(_G, "g", gTbl)
  end
  rawset(gTbl, "isTM", true)
  rawset(_G, "IS_IN_TM", true)
  rawset(gTbl, "tmContext", TMContext)
  local lba = package.loaded["bootstrap.LazyBootAccelerator"] or package.loaded["bootstrap/LazyBootAccelerator"]
  for i = 1, #TMContext.SERVICES do
    local key = TMContext.SERVICES[i]
    local tmVal = rawget(gTbl, key .. "_TM")
    if tmVal ~= nil then
      if not TMContext._savedKeys[key] then
        TMContext._savedKeys[key] = true
        local curMain = rawget(gTbl, key)
        if curMain == nil and CONST_SERVICES[key] and not (lba and lba.isSuppressed and lba.isSuppressed()) then
          curMain = gTbl[key]
        end
        TMContext._savedMainGlobals[key] = curMain
      end
      local mainVal = TMContext._savedMainGlobals[key]
      if key == "mainData" and type(tmVal) == "table" and type(mainVal) == "table" then
        local sharedSlots = {
          "timeMachineData",
          "legionData",
          "legionBattleData",
          "legionBattleSignData",
          "legionBattleFightData",
          "mapManData",
          "superMapFodderData",
          "shopSteryData",
          "godArmBookData",
          "spiritBookData",
          "petBookData"
        }
        for _, sf in ipairs(sharedSlots) do
          if rawget(tmVal, sf) == nil and mainVal[sf] ~= nil then
            rawset(tmVal, sf, mainVal[sf])
            TMContext._bridgedMainDataFields[sf] = tmVal
          end
        end
      end
      if CONST_SERVICES[key] and type(mainVal) == "table" then
        _attachConstFallback(tmVal, mainVal)
      end
      rawset(gTbl, key, tmVal)
    end
  end
  return true
end
function TMContext.exit()
  _detachAllConstFallbacks()
  for field, tmVal in pairs(TMContext._bridgedMainDataFields) do
    if type(tmVal) == "table" then
      rawset(tmVal, field, nil)
    end
  end
  TMContext._bridgedMainDataFields = {}
  local gTbl = rawget(_G, "g")
  if type(gTbl) == "table" then
    for key in pairs(TMContext._savedKeys) do
      rawset(gTbl, key, TMContext._savedMainGlobals[key])
    end
    rawset(gTbl, "isTM", false)
  end
  TMContext._savedMainGlobals = {}
  TMContext._savedKeys = {}
  rawset(_G, "IS_IN_TM", false)
  if type(g) == "table" then
    rawset(g, "_autoTmCopyEnabled", false)
    rawset(g, "_autoTmDotaEnabled", false)
  end
  return true
end
function TMContext.withMainGlobals(fn, ...)
  if type(fn) ~= "function" then
    return nil
  end
  local gTbl = rawget(_G, "g")
  local isTmActive = TMContext.isActive()
  if not isTmActive and (TMContext._mainGlobalsDepth > 0 or next(TMContext._savedKeys) == nil) then
    return fn(...)
  end
  if type(gTbl) ~= "table" then
    local prevGlobalFlag = rawget(_G, "IS_IN_TM")
    rawset(_G, "IS_IN_TM", false)
    TMContext._mainGlobalsDepth = TMContext._mainGlobalsDepth + 1
    local nArgs = select("#", ...)
    local args = { ... }
    local results, nRes = nil, 0
    local function packRes(...)
      nRes = select("#", ...)
      results = { ... }
    end
    local ok, err = xpcall(function()
      packRes(fn(unpackFn(args, 1, nArgs)))
    end, debug.traceback)
    TMContext._mainGlobalsDepth = TMContext._mainGlobalsDepth - 1
    rawset(_G, "IS_IN_TM", prevGlobalFlag)
    if not ok then
      error(err, 2)
    end
    return unpackFn(results, 1, nRes)
  end
  local prevGIsTM = rawget(gTbl, "isTM")
  local prevGlobalIsTM = rawget(_G, "IS_IN_TM")
  local watchedKeys = {}
  local prevTmVals = {}
  for i = 1, #TMContext.SERVICES do
    local key = TMContext.SERVICES[i]
    local tmCandidate = rawget(gTbl, key .. "_TM")
    local curRaw = rawget(gTbl, key)
    if TMContext._savedKeys[key] or (tmCandidate ~= nil and curRaw == tmCandidate) then
      watchedKeys[#watchedKeys + 1] = key
      prevTmVals[key] = curRaw
      local mainVal = TMContext._savedMainGlobals[key]
      rawset(gTbl, key, mainVal)
    end
  end
  rawset(gTbl, "isTM", false)
  rawset(_G, "IS_IN_TM", false)
  TMContext._mainGlobalsDepth = TMContext._mainGlobalsDepth + 1
  local nArgs = select("#", ...)
  local args = { ... }
  local results, nRes = nil, 0
  local function packRes(...)
    nRes = select("#", ...)
    results = { ... }
  end
  local ok, err = xpcall(function()
    packRes(fn(unpackFn(args, 1, nArgs)))
  end, debug.traceback)
  TMContext._mainGlobalsDepth = TMContext._mainGlobalsDepth - 1
  for i = 1, #watchedKeys do
    local key = watchedKeys[i]
    local curVal = rawget(gTbl, key)
    local tmVal = prevTmVals[key]
    if curVal ~= nil and curVal ~= tmVal and TMContext._savedMainGlobals[key] == nil then
      TMContext._savedKeys[key] = true
      TMContext._savedMainGlobals[key] = curVal
      if CONST_SERVICES[key] and type(tmVal) == "table" and type(curVal) == "table" then
        _attachConstFallback(tmVal, curVal)
      end
    end
    rawset(gTbl, key, tmVal)
  end
  rawset(gTbl, "isTM", prevGIsTM)
  rawset(_G, "IS_IN_TM", prevGlobalIsTM)
  if not ok then
    error(err, 2)
  end
  return unpackFn(results, 1, nRes)
end
local function _getMainNetConstValueSet()
  if type(TMContext._mainNetConstValues) == "table" then
    return TMContext._mainNetConstValues
  end
  local mainNet = TMContext.getMain("netConst")
  if type(mainNet) ~= "table" then
    local okN, modN = pcall(function()
      return package.loaded["game.consts.NetConst"] or package.loaded["game/consts/NetConst"]
    end)
    if okN and type(modN) == "table" then
      mainNet = modN
    end
  end
  if type(mainNet) ~= "table" then
    return nil
  end
  local entries = TMContext.extractConstEntries(mainNet)
  local set = {}
  local count = 0
  for _, v in pairs(entries) do
    if type(v) == "string" and v ~= "" then
      set[v] = true
      count = count + 1
    end
  end
  if count > 0 then
    TMContext._mainNetConstValues = set
    return set
  end
  return nil
end
function TMContext.isMainlinePushMethod(method, netObj)
  if type(method) ~= "string" or method == "" then
    return false
  end
  local lba = package.loaded["bootstrap.LazyBootAccelerator"] or package.loaded["bootstrap/LazyBootAccelerator"]
  if type(lba) == "table" then
    if type(lba.PUSH_TO_TM_SLOTS) == "table" and lba.PUSH_TO_TM_SLOTS[method] ~= nil then
      return false
    end
    if type(lba.PUSH_TO_MAIN_SLOTS) == "table" and lba.PUSH_TO_MAIN_SLOTS[method] ~= nil then
      return true
    end
  end
  local lc = string.lower(method)
  local hasTmMarker = (string.find(lc, "tm", 1, true) ~= nil) or (string.find(lc, "timemachine", 1, true) ~= nil)
  local mainSet = _getMainNetConstValueSet()
  if type(mainSet) == "table" and mainSet[method] == true then
    return true
  end
  if not hasTmMarker then
    local net = netObj
    if type(net) ~= "table" then
      local gTbl = rawget(_G, "g")
      net = type(gTbl) == "table" and rawget(gTbl, "network") or nil
    end
    if type(net) == "table" then
      if type(net.hasPushCallback) == "function" and net:hasPushCallback(method) then
        return true
      end
      if type(net.mContext) == "table" and rawget(net.mContext, method) ~= nil then
        return true
      end
    end
  end
  return false
end
function TMContext.withProtectedMainlinePushes(fn, ...)
  if type(fn) ~= "function" then
    return nil
  end
  local gTbl = rawget(_G, "g")
  local net = type(gTbl) == "table" and (TMContext.getMain("network") or rawget(gTbl, "network")) or nil
  if type(net) == "table" and type(net.ins) == "function" and rawget(net, "mContext") == nil then
    local okI, netIns = pcall(net.ins, net)
    if okI and type(netIns) == "table" then
      net = netIns
    end
  end
  if type(net) ~= "table" or type(net.regPushCallback) ~= "function" or TMContext._pushGuardDepth > 0 then
    return fn(...)
  end
  local hadRawReg = rawget(net, "regPushCallback") ~= nil
  local origReg = net.regPushCallback
  rawset(net, "regPushCallback", function(selfNet, method, callback, isForce)
    local targetNet = (type(selfNet) == "table" and selfNet) or net
    if TMContext.isMainlinePushMethod(method, targetNet) then
      return
    end
    return origReg(targetNet, method, callback, isForce)
  end)
  TMContext._pushGuardDepth = TMContext._pushGuardDepth + 1
  local nArgs = select("#", ...)
  local args = { ... }
  local results, nRes = nil, 0
  local function packRes(...)
    nRes = select("#", ...)
    results = { ... }
  end
  local ok, err = xpcall(function()
    packRes(fn(unpackFn(args, 1, nArgs)))
  end, debug.traceback)
  TMContext._pushGuardDepth = TMContext._pushGuardDepth - 1
  if hadRawReg then
    rawset(net, "regPushCallback", origReg)
  else
    rawset(net, "regPushCallback", nil)
  end
  if not ok then
    error(err, 2)
  end
  return unpackFn(results, 1, nRes)
end
local function _requireModuleFlexible(dotName, slashName)
  local ok, mod = pcall(require, dotName)
  if ok and mod ~= nil then
    return mod
  end
  if slashName ~= dotName then
    local okSlash, modSlash = pcall(require, slashName)
    if okSlash and modSlash ~= nil then
      return modSlash
    end
  end
  error(tostring(mod), 2)
end
local function _requireMainOrTmFlexible(spec)
  local dotName, slashName = _normalizeSpec(spec)
  if not dotName then
    error("Invalid module spec: " .. tostring(spec), 2)
  end
  if _isTmModuleSpec(dotName) then
    return _requireModuleFlexible(dotName, slashName)
  end
  return TMContext.withMainGlobals(_requireModuleFlexible, dotName, slashName)
end
TMContext._fnDumpCache = TMContext._fnDumpCache or setmetatable({}, { __mode = "k" })
TMContext.gProxy = TMContext.gProxy or setmetatable({}, {
  __index = function(_, k)
  local gTbl = rawget(_G, "g")
  if type(gTbl) ~= "table" then
    return nil
  end
  if TMContext._serviceSet[k] then
    local tmVal = rawget(gTbl, k .. "_TM")
    if tmVal == nil then
      tmVal = gTbl[k .. "_TM"]
    end
    if tmVal ~= nil then
      return tmVal
    end
  end
  return gTbl[k]
end,
  __newindex = function(_, k, v)
  local gTbl = rawget(_G, "g")
  if type(gTbl) == "table" then
    gTbl[k] = v
  end
end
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
    if not ok or type(dumped) ~= "string" then
      return nil
    end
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
  if not (debug and debug.getinfo) then
    return false
  end
  local sup = rawget(baseMod, "super")
  for k, v in pairs(baseMod) do
    if type(v) == "function" and not SKIP_FN_KEYS[k] and (sup == nil or sup[k] ~= v) then
      local info = debug.getinfo(v, "u")
      if not info or info.nups ~= 0 then
        return false
      end
    end
  end
  return true
end
function TMContext._isolateSingleton(cls, refCls)
  if type(cls) ~= "table" then
    return
  end
  rawset(cls, "_ins", nil)
  local origIns = rawget(cls, "ins")
  if type(origIns) ~= "function" then
    local okI, inhIns = pcall(function()
      return cls.ins
    end)
    if okI and type(inhIns) == "function" then
      origIns = inhIns
    end
  end
  if type(origIns) ~= "function" and type(refCls) == "table" then
    local okR, refIns = pcall(function()
      return refCls.ins
    end)
    if okR and type(refIns) == "function" then
      origIns = refIns
    end
  end
  if type(origIns) == "function" then
    rawset(cls, "ins", function(self, ...)
      local target = (type(self) == "table" and self) or cls
      local inst = rawget(target, "_ins")
      if inst == nil or (type(inst) == "table" and rawget(inst, "_isDisposed") == true) then
        if type(target.new) == "function" then
          inst = target:new(...)
        elseif type(cls.new) == "function" then
          inst = cls:new(...)
        else
          inst = setmetatable({}, { __index = target })
          if type(target.ctor) == "function" then
            target.ctor(inst, ...)
          end
        end
        rawset(target, "_ins", inst)
      end
      return inst
    end)
  end
end
local function _mainDotToTmDot(name)
  if type(name) ~= "string" then
    return nil
  end
  if string.sub(name, 1, 13) == "game.modules." then
    return "game.game_TM.modules_TM." .. string.sub(name, 14)
  end
  if string.sub(name, 1, 12) == "game.struct." then
    return "game.game_TM.struct_TM." .. string.sub(name, 13)
  end
  if string.sub(name, 1, 14) == "game.gamedata." then
    return "game.game_TM.gamedata_TM." .. string.sub(name, 15)
  end
  if string.sub(name, 1, 14) == "game.dbReader." then
    return "game.game_TM.dbReader_TM." .. string.sub(name, 15)
  end
  if string.sub(name, 1, 3) == "ui." then
    return "game.game_TM.ui_TM." .. string.sub(name, 4)
  end
  return nil
end
local _TM_PREFIX_FALLBACK_RULES = {
  { "game/game_TM/modules_TM/", "game/modules/" },
  { "game/game_TM/struct_TM/", "game/struct/" },
  { "game/game_TM/gamedata_TM/", "game/gamedata/" },
  { "game/game_TM/dbReader_TM/", "game/dbReader/" },
  { "game/game_TM/manager_TM/", "game/manager/" },
  { "game/game_TM/ui_TM/", "ui/" },
  { "game/game_TM/consts_TM/", "game/consts/" },
  { "game/game_TM/util_TM/", "game/util/" },
}
local _TM_SPECIAL_FALLBACK_ALIASES = {
  ["game/game_TM/modules_TM/heroFormation/HeroProgressOkPanel"] = "game/game_TM/modules_TM/heroFormation/component/HeroProgressOkPanel",
  ["game/game_TM/modules_TM/shop/components/shopEnter/ShopEnterPanel"] = "game/modules/shop/shopEnter/ShopEnterPanel",
}
local function _hasFallbackTarget(slashTarget)
  if package.preload[slashTarget] or package.loaded[slashTarget] then
    return true
  end
  local dotTarget = string.gsub(slashTarget, "/", ".")
  if package.preload[dotTarget] or package.loaded[dotTarget] then
    return true
  end
  local P = rawget(_G, "__KESTREL_PACKS_CACHE__")
  if type(P) == "table" then
    local lc = string.lower(slashTarget)
    if (P._loaders and P._loaders[slashTarget]) or (P._ciLoaders and P._ciLoaders[lc]) then
      return true
    end
    if type(P._ciSearcherFn) == "function" then
      local ok, fn = pcall(P._ciSearcherFn, slashTarget)
      if ok and type(fn) == "function" then
        return true
      end
    end
  end
  return false
end
local function _resolveNativeTmAlias(tmSlash)
  local nativeFn = rawget(_G, "__KESTREL_RESOLVE_TM_ALIAS__")
  if type(nativeFn) == "function" then
    local ok, target = pcall(nativeFn, tmSlash)
    if ok and type(target) == "string" and target ~= "" then
      return target
    end
  end
  return nil
end
local function _resolveFallbackTmAlias(tmSlash)
  if type(tmSlash) ~= "string" then
    return nil
  end
  local special = _TM_SPECIAL_FALLBACK_ALIASES[tmSlash]
  if special then
    return special
  end
  for i = 1, #_TM_PREFIX_FALLBACK_RULES do
    local rule = _TM_PREFIX_FALLBACK_RULES[i]
    local pfx = rule[1]
    if string.sub(tmSlash, 1, #pfx) == pfx then
      local mapped = rule[2] .. string.sub(tmSlash, #pfx + 1)
      if _hasFallbackTarget(mapped) then
        return mapped
      end
      return nil
    end
  end
  return nil
end
local function _hasTmModule(tmDot)
  if not tmDot then
    return false
  end
  local tmSlash = string.gsub(tmDot, "%.", "/")
  if TMContext._aliasRegistry[tmDot] or TMContext._aliasRegistry[tmSlash] or package.preload[tmDot] or package.preload[tmSlash] or package.loaded[tmDot] or package.loaded[tmSlash] then
    return true
  end
  if _resolveNativeTmAlias(tmSlash) ~= nil then
    return true
  end
  local P = rawget(_G, "__KESTREL_PACKS_CACHE__")
  if type(P) == "table" and P._ciLoaders and P._ciLoaders[string.lower(tmSlash)] then
    return true
  end
  return false
end
function TMContext._remapMainValueToTM(k, v)
  if type(k) == "string" and TMContext._serviceSet[k] then
    local gTbl = rawget(_G, "g")
    local tmSvc = type(gTbl) == "table" and rawget(gTbl, k .. "_TM") or nil
    if tmSvc ~= nil then
      return tmSvc
    end
  end
  if type(v) ~= "table" then
    return v
  end
  if rawget(v, "_M") == v and type(rawget(v, "_NAME")) == "string" then
    local tmDot = _mainDotToTmDot(string.gsub(rawget(v, "_NAME"), "/", "."))
    if _hasTmModule(tmDot) then
      local ok, tmMod = pcall(require, tmDot)
      if ok and type(tmMod) == "table" then
        return tmMod
      end
    end
    return v
  end
  local mainMD = TMContext.getMain("mainData")
  if type(mainMD) == "table" and type(rawget(mainMD, "_slotByObj")) == "table" then
    local slotName = mainMD._slotByObj[v]
    if type(slotName) == "string" then
      local gTbl = rawget(_G, "g")
      local tmMD = type(gTbl) == "table" and rawget(gTbl, "mainData_TM") or nil
      if type(tmMD) == "table" then
        local okReg, GDR = pcall(require, "game.gamedata.GameDataRegistry")
        if okReg and type(GDR) == "table" and GDR.getSlotDescriptor(slotName, true) ~= nil then
          local tmSlot = tmMD[slotName]
          if tmSlot ~= nil then
            return tmSlot
          end
        end
      end
    end
  end
  local mt = getmetatable(v)
  local cls = (type(mt) == "table" and type(mt.__index) == "table" and mt.__index) or rawget(v, "class")
  if type(cls) == "table" and type(rawget(cls, "_NAME")) == "string" then
    local tmDot = _mainDotToTmDot(string.gsub(rawget(cls, "_NAME"), "/", "."))
    if _hasTmModule(tmDot) then
      local ok, tmCls = pcall(require, tmDot)
      if ok and type(tmCls) == "table" and type(tmCls.ins) == "function" then
        local okIns, tmIns = pcall(tmCls.ins, tmCls)
        if okIns and tmIns ~= nil then
          return tmIns
        end
      end
    end
  end
  return v
end
function TMContext._bindInheritedChain(modTbl, startCls, opts)
  if type(modTbl) ~= "table" or type(startCls) ~= "table" then
    return
  end
  opts = opts or {}
  local useGProxy = (opts.useGProxy ~= false)
  local remapFields = (opts.remapFields ~= false)
  local preExisting = opts.preExisting
  local directSuper = opts.directSuper
  local chain = {}
  local seen = {}
  local cur = startCls
  while type(cur) == "table" and not seen[cur] do
    local cName = rawget(cur, "_NAME")
    if type(cName) == "string" and ROOT_STOP_NAMES[cName] then
      break
    end
    seen[cur] = true
    chain[#chain + 1] = cur
    cur = rawget(cur, "super")
  end
  if #chain == 0 then
    if type(directSuper) == "table" and opts.keepModSuper ~= true then
      modTbl.super = directSuper
    end
    return
  end
  local superViews = {}
  local ownerEnvs = {}
  for idx = #chain, 1, -1 do
    local cls = chain[idx]
    local rawSup = rawget(cls, "super")
    local nextSup = (type(rawSup) == "table" and superViews[rawSup]) or rawSup
    local envBase = {}
    if useGProxy then
      envBase.g = TMContext.gProxy
    end
    if nextSup ~= nil then
      envBase.super = nextSup
    end
    local ownerEnv = setmetatable(envBase, { __index = modTbl, __newindex = modTbl })
    ownerEnvs[cls] = ownerEnv
    local sv = { super = nextSup }
    superViews[cls] = sv
    for k, v in pairs(cls) do
      if type(v) == "function" and not SKIP_FN_KEYS[k] then
        local isOwn = (rawSup == nil) or (rawget(rawSup, k) ~= v and rawSup[k] ~= v)
        if isOwn then
          local cloned = _cloneZeroUpvalueFn(v, ownerEnv)
          if cloned then
            rawset(sv, k, cloned)
          end
        end
      end
    end
    setmetatable(sv, {
      __index = function(_, k)
      local clsVal = rawget(cls, k)
      if clsVal ~= nil then
        return clsVal
      end
      if type(nextSup) == "table" then
        local svVal = nextSup[k]
        if svVal ~= nil then
          return svVal
        end
      end
      return cls[k]
    end
    })
  end
  local startSup = rawget(startCls, "super")
  local startMt = getmetatable(startCls)
  local isProtoInherit = (type(startMt) == "table" and startSup ~= nil and startMt.__index == startSup)
  local handled = {}
  for idx = 1, #chain do
    local cls = chain[idx]
    for k, v in pairs(cls) do
      if not SKIP_FIELD_KEYS[k] and not handled[k] and not (preExisting and preExisting[k] ~= nil) then
        if idx > 1 and not isProtoInherit and rawget(startCls, k) == nil then
          handled[k] = true
          if opts.clearRemovedFromSuper then
            modTbl[k] = nil
          end
        else
          handled[k] = true
          local ownerCls = cls
          local p = rawget(ownerCls, "super")
          local depthGuard = 0
          while type(p) == "table" and depthGuard < 32 do
            depthGuard = depthGuard + 1
            if rawget(p, k) == v then
              ownerCls = p
              p = rawget(ownerCls, "super")
            else
              break
            end
          end
          local ownerName = rawget(ownerCls, "_NAME")
          if not (type(ownerName) == "string" and ROOT_STOP_NAMES[ownerName]) then
            if type(v) == "function" then
              if not SKIP_FN_KEYS[k] then
                local ownerSv = superViews[ownerCls]
                local cloned = (ownerSv and rawget(ownerSv, k)) or _cloneZeroUpvalueFn(v, ownerEnvs[ownerCls] or ownerEnvs[cls])
                modTbl[k] = cloned or v
              end
            elseif remapFields then
              modTbl[k] = TMContext._remapMainValueToTM(k, v)
            elseif rawget(modTbl, k) == nil or (startSup ~= nil and rawget(modTbl, k) == startSup[k]) then
              modTbl[k] = v
            end
          end
        end
      end
    end
  end
  if opts.keepModSuper ~= true and type(directSuper) == "table" then
    modTbl.super = superViews[directSuper] or directSuper
  end
  return ownerEnvs[chain[1]]
end
local function _applyExtStatements(modTbl, stmts)
  if type(stmts) ~= "table" then
    return
  end
  for i = 1, #stmts, 3 do
    local var, kind, val = stmts[i], stmts[i + 1], stmts[i + 2]
    if kind == 0 then
      modTbl[var] = nil
    elseif kind == 1 then
      modTbl[var] = _requireMainOrTmFlexible(val)
    elseif kind == 2 then
      local depMod = _requireMainOrTmFlexible(val)
      if _isTmModuleSpec(val) then
        modTbl[var] = depMod:ins()
      else
        modTbl[var] = TMContext.withMainGlobals(function()
          return depMod:ins()
        end)
      end
    elseif kind == 3 then
      modTbl[var] = {}
    else
      modTbl[var] = val
    end
  end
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
    local preExisting = {}
    for k, v in pairs(modTbl) do
      if k ~= "_M" and k ~= "_NAME" and k ~= "_PACKAGE" then
        preExisting[k] = v
      end
    end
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
      if gTbl.__loaded[tmSlash] == nil then
        gTbl.__loaded[tmSlash] = 0
      end
      if gTbl.__loaded[tmDot] == nil then
        gTbl.__loaded[tmDot] = 0
      end
    end
    local baseMod = TMContext.withMainGlobals(_requireModuleFlexible, baseDot, baseSlash)
    local usedExtendTable = false
    if type(baseMod) == "table" then
      package.loaded[baseDot] = package.loaded[baseDot] or baseMod
      package.loaded[baseSlash] = package.loaded[baseSlash] or baseMod
      local baseSup = rawget(baseMod, "super")
      local canRebindFenv = (extSpec ~= nil) or _allOwnFunctionsZeroUpval(baseMod)
      local useGProxy = (not extSpec) or (extSpec.gp ~= false)
      if canRebindFenv then
        local seeallFn = rawget(_G, "seeall")
        local parentSpec = extSpec and extSpec.p or nil
        local hasCustomTmParent = type(parentSpec) == "string" and parentSpec ~= "" and _isTmModuleSpec(parentSpec)
        if type(parentSpec) == "string" and parentSpec ~= "" then
          if hasCustomTmParent then
            if type(seeallFn) == "function" then
              seeallFn(parentSpec)(modTbl)
              usedExtendTable = true
            else
              local pMod = _requireMainOrTmFlexible(parentSpec)
              if type(pMod) == "table" and type(pMod.extend_table) == "function" then
                pMod:extend_table(tmDot, modTbl)
                usedExtendTable = true
              end
            end
          else
            TMContext.withMainGlobals(function()
              if type(seeallFn) == "function" then
                seeallFn(parentSpec)(modTbl)
                usedExtendTable = true
              else
                local pMod = _requireModuleFlexible(_normalizeSpec(parentSpec))
                if type(pMod) == "table" and type(pMod.extend_table) == "function" then
                  pMod:extend_table(tmDot, modTbl)
                  usedExtendTable = true
                end
              end
            end)
          end
        elseif type(baseSup) == "table" and type(baseSup.extend_table) == "function" then
          TMContext.withMainGlobals(function()
            baseSup:extend_table(tmDot, modTbl)
          end)
          usedExtendTable = true
        end
        if hasCustomTmParent then
          if not extSpec or extSpec.s == nil then
            for k, v in pairs(baseMod) do
              if type(v) ~= "function" and not SKIP_FIELD_KEYS[k] and preExisting[k] == nil then
                if baseSup == nil or baseSup[k] ~= v then
                  modTbl[k] = TMContext._remapMainValueToTM(k, v)
                end
              end
            end
          else
            for k, v in pairs(baseMod) do
              if type(v) ~= "function" and not SKIP_FIELD_KEYS[k] and preExisting[k] == nil then
                if baseSup == nil or baseSup[k] ~= v then
                  if rawget(modTbl, k) == nil or (baseSup ~= nil and rawget(modTbl, k) == baseSup[k]) then
                    modTbl[k] = v
                  end
                end
              end
            end
            _applyExtStatements(modTbl, extSpec.s)
          end
          local fnEnv = modTbl
          if useGProxy then
            fnEnv = setmetatable({ g = TMContext.gProxy }, { __index = modTbl, __newindex = modTbl })
          end
          for k, v in pairs(baseMod) do
            if type(v) == "function" and not SKIP_FN_KEYS[k] and (baseSup == nil or baseSup[k] ~= v) then
              modTbl[k] = _cloneZeroUpvalueFn(v, fnEnv) or v
            end
          end
        else
          local effectiveSup = (type(parentSpec) == "string" and parentSpec ~= "") and rawget(modTbl, "super") or baseSup
          TMContext._bindInheritedChain(modTbl, baseMod, {
            useGProxy = useGProxy,
            remapFields = (not extSpec or extSpec.s == nil),
            clearRemovedFromSuper = (not extSpec or extSpec.s == nil),
            directSuper = effectiveSup,
            preExisting = preExisting
          })
          if extSpec and extSpec.s ~= nil then
            _applyExtStatements(modTbl, extSpec.s)
          end
        end
      else
        local seeallFn = rawget(_G, "seeall")
        if type(seeallFn) == "function" and type(baseMod.extend_table) == "function" then
          TMContext.withMainGlobals(function()
            seeallFn(baseDot)(modTbl)
          end)
          usedExtendTable = true
        elseif type(baseMod.extend_table) == "function" then
          TMContext.withMainGlobals(function()
            baseMod:extend_table(tmDot, modTbl)
          end)
          usedExtendTable = true
        else
          for k, v in pairs(baseMod) do
            if k ~= "_M" and k ~= "_NAME" and k ~= "_PACKAGE" and k ~= "_ins" then
              modTbl[k] = v
            end
          end
          modTbl.super = baseMod
        end
        TMContext._bindInheritedChain(modTbl, baseMod, {
          useGProxy = useGProxy,
          remapFields = true,
          clearRemovedFromSuper = false,
          directSuper = baseMod,
          preExisting = preExisting
        })
      end
      TMContext._isolateSingleton(modTbl, baseMod)
      modTbl._M = modTbl
      modTbl._NAME = tmDot
      modTbl._PACKAGE = pkgPrefix
    end
    if not usedExtendTable and type(rawget(modTbl, "super")) == "table" and getmetatable(modTbl) == nil then
      setmetatable(modTbl, { __index = rawget(modTbl, "super") })
    end
    _applyPackageSeeall(modTbl)
    return modTbl
  end
  package.preload[tmDot] = aliasLoader
  package.preload[tmSlash] = aliasLoader
  return true
end
function TMContext.registerAliasMap(aliasTable)
  if type(aliasTable) ~= "table" then
    return 0
  end
  local source = aliasTable
  if type(aliasTable.aliases) == "table" then
    source = aliasTable.aliases
  elseif type(aliasTable.entries) == "table" then
    source = aliasTable.entries
  elseif type(aliasTable.map) == "table" then
    source = aliasTable.map
  end
  local count = 0
  for k, v in pairs(source) do
    if type(k) == "string" and type(v) == "string" then
      if _registerSingleAlias(k, v) then
        count = count + 1
      end
    elseif type(k) == "string" and type(v) == "table" then
      if _registerSingleAlias(k, v) then
        count = count + 1
      end
    elseif type(k) == "number" and type(v) == "table" then
      local tmTarget = v.tm_file or v.tm or v[1]
      local baseTarget = v.base_file or v.base or v[2]
      if type(tmTarget) == "string" and type(baseTarget) == "string" and _registerSingleAlias(tmTarget, baseTarget) then
        count = count + 1
      end
    end
  end
  return count
end
function TMContext.installAllAliases()
  if not TMContext._nativeAliasLoaderInstalled then
    local loaders = package.loaders or package.searchers
    if type(loaders) == "table" then
      TMContext._nativeAliasLoaderInstalled = true
      local insertPos = 2
      local P = rawget(_G, "__KESTREL_PACKS_CACHE__")
      if type(P) == "table" and type(P._ciSearcherFn) == "function" then
        for idx = 1, #loaders do
          if loaders[idx] == P._ciSearcherFn then
            insertPos = idx + 1
            break
          end
        end
      end
      table.insert(loaders, insertPos, function(modName)
        local dotSpec, slashSpec = _normalizeSpec(modName)
        if not slashSpec then
          return nil
        end
        local baseTarget = _resolveNativeTmAlias(slashSpec)
        if not baseTarget and type(rawget(_G, "__KESTREL_RESOLVE_TM_ALIAS__")) ~= "function" then
          baseTarget = _resolveFallbackTmAlias(slashSpec)
        end
        if baseTarget then
          _registerSingleAlias(slashSpec, baseTarget)
          local pre = package.preload[dotSpec] or package.preload[slashSpec]
          if type(pre) == "function" then
            return pre
          end
        end
        return nil
      end)
    end
  end
  local total = 0
  for i = 1, #TMContext.DEFAULT_ALIAS_MODULES do
    local modSpec = TMContext.DEFAULT_ALIAS_MODULES[i]
    local dotSpec, slashSpec = _normalizeSpec(modSpec)
    local ok, tbl = pcall(require, dotSpec)
    if not ok or type(tbl) ~= "table" then
      ok, tbl = pcall(require, slashSpec)
    end
    if ok and type(tbl) == "table" then
      total = total + TMContext.registerAliasMap(tbl)
    end
  end
  return total
end
local function _deepCopyValue(val, seen)
  if type(val) ~= "table" then
    return val
  end
  seen = seen or {}
  if seen[val] then
    return seen[val]
  end
  local out = {}
  seen[val] = out
  for k, v in pairs(val) do
    out[_deepCopyValue(k, seen)] = _deepCopyValue(v, seen)
  end
  return out
end
function TMContext.extractConstEntries(modTbl)
  local entries = {}
  if type(modTbl) ~= "table" then
    return entries
  end
  local skip = { _M = true, _NAME = true, _PACKAGE = true, lang = true, super = true, __type = true }
  local mt = getmetatable(modTbl)
  if type(mt) == "table" then
    local store = rawget(mt, "__const_store")
    if type(store) ~= "table" and type(rawget(mt, "__index")) == "table" and rawget(mt, "__index") ~= _G then
      store = rawget(mt, "__index")
    end
    if type(store) ~= "table" and type(rawget(mt, "__newindex")) == "function" and debug and type(debug.getupvalue) == "function" then
      for i = 1, 6 do
        local uname, uval = debug.getupvalue(rawget(mt, "__newindex"), i)
        if not uname then
          break
        end
        if uname == "_t" and type(uval) == "table" then
          store = uval
          break
        end
      end
    end
    if type(store) == "table" then
      for k, v in pairs(store) do
        if not skip[k] then
          entries[k] = _deepCopyValue(v)
        end
      end
    end
  end
  for k, v in pairs(modTbl) do
    if not skip[k] then
      entries[k] = _deepCopyValue(v)
    end
  end
  return entries
end
function TMContext.deriveConst(targetMod, baseModulePath, opts)
  opts = opts or {}
  local baseMod = TMContext.withMainGlobals(require, baseModulePath)
  local merged = TMContext.extractConstEntries(baseMod)
  if type(opts.deleted) == "table" then
    for k, v in pairs(opts.deleted) do
      if type(k) == "number" and type(v) == "string" then
        merged[v] = nil
      elseif v then
        merged[k] = nil
      end
    end
  end
  if type(opts.transform) == "function" then
    for k, v in pairs(merged) do
      merged[k] = opts.transform(k, v)
    end
  end
  if type(opts.overrides) == "table" then
    for k, v in pairs(opts.overrides) do
      merged[k] = _deepCopyValue(v)
    end
  end
  local mt = getmetatable(targetMod)
  local constStore = type(mt) == "table" and rawget(mt, "__const_store") or nil
  if type(constStore) ~= "table" and type(mt) == "table" and type(rawget(mt, "__newindex")) == "function" and debug and type(debug.getupvalue) == "function" then
    for i = 1, 6 do
      local uname, uval = debug.getupvalue(rawget(mt, "__newindex"), i)
      if not uname then
        break
      end
      if uname == "_t" and type(uval) == "table" then
        constStore = uval
        break
      end
    end
  end
  for k, v in pairs(merged) do
    if type(constStore) == "table" then
      constStore[k] = v
    else
      targetMod[k] = v
    end
  end
  return targetMod
end
local _realmHandles = {}
local function _makeRealmHandle(realmId)
  local isTm = (realmId == "tm")
  local handle = { id = isTm and "tm" or "main", isTM = isTm }
  return setmetatable(handle, {
    __index = function(_, key)
    local gTbl = rawget(_G, "g")
    if type(gTbl) ~= "table" then
      return nil
    end
    if isTm then
      local tmProxy = TMContext.gProxy
      if type(tmProxy) == "table" and tmProxy[key] ~= nil then
        return tmProxy[key]
      end
      return gTbl[key .. "_TM"] or gTbl[key]
    end
    if key == "mainData" then
      return TMContext._savedMainGlobals and TMContext._savedMainGlobals.mainData or gTbl.mainData
    end
    if key == "databaseManager" then
      return TMContext._savedMainGlobals and TMContext._savedMainGlobals.databaseManager or gTbl.databaseManager
    end
    if key == "netConst" then
      return TMContext._savedMainGlobals and TMContext._savedMainGlobals.netConst or gTbl.netConst
    end
    if key == "noteConst" then
      return TMContext._savedMainGlobals and TMContext._savedMainGlobals.noteConst or gTbl.noteConst
    end
    return gTbl[key]
  end
  })
end
function TMContext.getRealm(realmId)
  local key = (realmId == "tm" or realmId == true) and "tm" or "main"
  if not _realmHandles[key] then
    _realmHandles[key] = _makeRealmHandle(key)
  end
  return _realmHandles[key]
end
function TMContext.currentRealm()
  return TMContext.getRealm(TMContext.isActive() and "tm" or "main")
end
function TMContext.bindRealmCallback(realmOrId, fn)
  local isTm = (type(realmOrId) == "table" and realmOrId.isTM == true) or realmOrId == "tm" or realmOrId == true
  if isTm then
    return fn
  end
  return function(...)
    return TMContext.withMainGlobals(fn, ...)
  end
end
_populateNestedGlobal("core.TMContext", TMContext)
rawset(_G, "TMContext", TMContext)
package.loaded["core.TMContext"] = TMContext
package.loaded["core/TMContext"] = TMContext
return TMContext
