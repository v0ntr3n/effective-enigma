if type(rawget(_G, "__KESTREL_UI_AUTOTEST_SINGLETON__")) == "table" then
  local existing = rawget(_G, "__KESTREL_UI_AUTOTEST_SINGLETON__")
  if type(g) == "table" then
    g.uiAutoTest = existing
  end
  if type(package) == "table" and type(package.loaded) == "table" then
    package.loaded["core.ui_autotest"] = existing
    package.loaded["core/ui_autotest"] = existing
    package.loaded["scripts/core/ui_autotest"] = existing
  end
  return existing
end
local M = {}
local _touchCbs = rawget(_G, "__KESTREL_UI_TOUCH_CBS__")
if type(_touchCbs) ~= "table" then
  _touchCbs = setmetatable({}, { __mode = "k" })
  rawset(_G, "__KESTREL_UI_TOUCH_CBS__", _touchCbs)
end
local _checkCbs = rawget(_G, "__KESTREL_UI_CHECK_CBS__")
if type(_checkCbs) ~= "table" then
  _checkCbs = setmetatable({}, { __mode = "k" })
  rawset(_G, "__KESTREL_UI_CHECK_CBS__", _checkCbs)
end
local _editCbs = rawget(_G, "__KESTREL_UI_EDIT_CBS__")
if type(_editCbs) ~= "table" then
  _editCbs = setmetatable({}, { __mode = "k" })
  rawset(_G, "__KESTREL_UI_EDIT_CBS__", _editCbs)
end
local _ptrTouchCbs = rawget(_G, "__KESTREL_UI_PTR_TOUCH_CBS__")
if type(_ptrTouchCbs) ~= "table" then
  _ptrTouchCbs = {}
  rawset(_G, "__KESTREL_UI_PTR_TOUCH_CBS__", _ptrTouchCbs)
end
local _ptrCheckCbs = rawget(_G, "__KESTREL_UI_PTR_CHECK_CBS__")
if type(_ptrCheckCbs) ~= "table" then
  _ptrCheckCbs = {}
  rawset(_G, "__KESTREL_UI_PTR_CHECK_CBS__", _ptrCheckCbs)
end
local _json = rawget(_G, "cjson")
local function getJson()
  if _json then
    return _json
  end
  local ok, mod = pcall(require, "cjson")
  if ok and type(mod) == "table" then
    _json = mod
    return _json
  end
  return nil
end
local function jsonEncode(val)
  local j = getJson()
  if j and type(j.encode) == "function" then
    local ok, str = pcall(j.encode, val)
    if ok and type(str) == "string" then
      return str
    end
  end
  return '{"ok":false,"error":"json_encode_failed"}'
end
local function jsonDecode(str)
  local j = getJson()
  if j and type(j.decode) == "function" then
    local ok, val = pcall(j.decode, str)
    if ok and type(val) == "table" then
      return val
    end
  end
  return nil
end
local function isNullNode(obj)
  if obj == nil then
    return true
  end
  local t = type(obj)
  if t ~= "userdata" and t ~= "table" then
    return true
  end
  if tolua and type(tolua.isnull) == "function" then
    local ok, res = pcall(tolua.isnull, obj)
    if ok and res then
      return true
    end
  end
  return false
end
local function getObjPtr(obj)
  if isNullNode(obj) then
    return nil
  end
  local fn = rawget(_G, "__GCLIENT_OBJ_PTR__")
  if type(fn) == "function" and type(obj) == "userdata" then
    local ok, p = pcall(fn, obj)
    if ok and type(p) == "string" and p ~= "" then
      return p
    end
  end
  return nil
end
local function safePeerField(obj, key)
  if obj == nil then
    return nil
  end
  if type(obj) == "table" then
    return rawget(obj, key)
  end
  if type(obj) == "userdata" and tolua and type(tolua.getpeer) == "function" then
    local okP, peer = pcall(tolua.getpeer, obj)
    if okP and type(peer) == "table" then
      return rawget(peer, key)
    end
  end
  local okIdx, val = pcall(function()
    return obj[key]
  end)
  if okIdx then
    return val
  end
  return nil
end
local function trimStr(s)
  if type(s) ~= "string" then
    return ""
  end
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end
local function safeStr(v, depth)
  depth = depth or 0
  local t = type(v)
  if t == "string" then
    if #v > 240 then
      return string.sub(v, 1, 240) .. "..."
    end
    return v
  elseif t == "number" or t == "boolean" or t == "nil" then
    return tostring(v)
  elseif t == "table" then
    if depth >= 1 then
      return "{table}"
    end
    local parts = {}
    local n = 0
    for k, val in pairs(v) do
      n = n + 1
      if n <= 8 then
        parts[#parts + 1] = tostring(k) .. "=" .. safeStr(val, depth + 1)
      end
    end
    if n > 8 then
      parts[#parts + 1] = "...(" .. n .. " keys)"
    end
    return "{" .. table.concat(parts, ", ") .. "}"
  else
    return "<" .. t .. ">"
  end
end
local function sanitizeForJson(v, depth, seen)
  depth = depth or 0
  if depth > 6 then
    return tostring(v)
  end
  local t = type(v)
  if t == "nil" or t == "boolean" or t == "string" then
    return v
  elseif t == "number" then
    if v ~= v or v == math.huge or v == -math.huge then
      return 0
    end
    return v
  elseif t == "table" then
    seen = seen or {}
    if seen[v] then
      return "<cycle>"
    end
    seen[v] = true
    local isArr = true
    local maxIdx = 0
    local count = 0
    for k, _ in pairs(v) do
      count = count + 1
      if type(k) ~= "number" or k < 1 or math.floor(k) ~= k then
        isArr = false
      elseif k > maxIdx then
        maxIdx = k
      end
    end
    if count == 0 then
      local j = getJson()
      if j and j.empty_array_mt then
        return setmetatable({}, j.empty_array_mt)
      end
      return {}
    end
    if isArr and maxIdx == count then
      local out = {}
      for i = 1, count do
        out[i] = sanitizeForJson(v[i], depth + 1, seen)
      end
      return out
    else
      local out = {}
      for k, val in pairs(v) do
        out[tostring(k)] = sanitizeForJson(val, depth + 1, seen)
      end
      return out
    end
  else
    return tostring(v)
  end
end
local function nowSec()
  local monoFn = rawget(_G, "__GCLIENT_MONOTONIC_MS__")
  if type(monoFn) == "function" then
    local ok, ms = pcall(monoFn)
    if ok and type(ms) == "number" then
      return ms / 1000.0
    end
  end
  if os and type(os.time) == "function" then
    return os.time()
  end
  return 0
end
local MAX_LOG_ITEMS = 500
local _hookedNetworkInstance = nil
local _hookedTrackback = nil
local _frameCounter = 0
local _rpcSeq = 0
local _errSeq = 0
local _toastSeq = 0
local _panelSeq = 0
local _assetErrSeq = 0
local _rpcLog = {}
local _rpcErrors = {}
local _luaErrors = {}
local _toasts = {}
local _panelEvents = {}
local _inFlightMap = {}
local _inFlightTokenSeq = 0
local _sawGetRandomName = false
local _turboMode = false
local _turboTimeScale = 1.0
local _turboSkipAnimations = false
local _turboSkipBattles = false
local _turboSuppressToasts = false
local _turboHookState = {
  uiEffectOrig = {},
  tipsOrig = {},
  moduleOrig = {},
  proxyPassFightOrig = {},
  fightBaseOrig = nil,
  fightProxyTbl = nil,
  audioVolSaved = false,
  prevBgmVol = 1.0,
  prevEffVol = 1.0
}
local function _turboNoop()
end
local _turboDummyAnim = setmetatable({}, {
  __index = function()
    return _turboNoop
  end
})
local _turboDummyArmature = setmetatable({
  getAnimation = function()
    return _turboDummyAnim
  end
}, {
  __index = function()
    return _turboNoop
  end
})
local function getCppTurboCaps()
  local fn = rawget(_G, "__GCLIENT_GET_TURBO_CAPS__")
  if type(fn) == "function" then
    local ok, tTest, hWin, nRen = pcall(fn)
    if ok then
      return tTest == true, hWin == true, nRen == true
    end
  end
  return false, false, false
end
local function _setDirectorTimeScale(scale)
  if CCDirector and type(CCDirector.sharedDirector) == "function" then
    local dir = CCDirector:sharedDirector()
    if dir and type(dir.getScheduler) == "function" then
      local sched = dir:getScheduler()
      if sched and type(sched.setTimeScale) == "function" then
        sched:setTimeScale(scale)
        return true
      end
    end
  end
  return false
end
local function applyTimeScale(scale)
  local s = tonumber(scale) or 1.0
  local okNative = false
  local fn = rawget(_G, "__GCLIENT_SET_TIME_SCALE__")
  if type(fn) == "function" then
    local okCall, res = pcall(fn, s)
    if okCall and res then
      okNative = true
    end
  end
  local okDir = false
  if (not okNative) or s > 20.0 then
    local okD, resD = pcall(_setDirectorTimeScale, s)
    okDir = okD and resD == true
  end
  return okNative or okDir
end
local function _turboSafeCall(fn)
  if type(fn) == "function" then
    pcall(fn)
  end
end
local function _turboSetVisAndOpacity(node, vis, opa)
  if isNullNode(node) then
    return
  end
  if vis ~= nil and type(node.setVisible) == "function" then
    pcall(node.setVisible, node, vis)
  end
  if opa ~= nil and type(node.setOpacity) == "function" then
    pcall(node.setOpacity, node, opa)
  end
end
local function _turboRunZeroDelay(node, cb)
  node:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0), CCCallFunc:create(cb)))
end
local function _turboDelayDoCallback(self, node, frames, cb)
  if not (_turboMode and _turboSkipAnimations) then
    local orig = _turboHookState.uiEffectOrig[self] and _turboHookState.uiEffectOrig[self].delayDoCallback
    if type(orig) == "function" then
      return orig(self, node, frames, cb)
    end
  end
  if type(cb) ~= "function" then
    return
  end
  if (not isNullNode(node)) and type(node.runAction) == "function" and CCSequence and CCDelayTime and CCCallFunc then
    local okAct = pcall(_turboRunZeroDelay, node, cb)
    if okAct then
      return
    end
  end
  pcall(cb)
end
local function _turboPlayMoveTo(self, node, sF, eF, destPos, endCb, startCb)
  if not (_turboMode and _turboSkipAnimations) then
    local orig = _turboHookState.uiEffectOrig[self] and _turboHookState.uiEffectOrig[self].playMoveTo
    if type(orig) == "function" then
      return orig(self, node, sF, eF, destPos, endCb, startCb)
    end
  end
  if not isNullNode(node) then
    _turboSetVisAndOpacity(node, true, nil)
    if destPos ~= nil and type(node.setPosition) == "function" then
      pcall(node.setPosition, node, destPos)
    end
  end
  _turboSafeCall(startCb)
  _turboSafeCall(endCb)
end
local function _turboPlayScaleTo(self, node, startScale, endScale, sF, eF)
  if not (_turboMode and _turboSkipAnimations) then
    local orig = _turboHookState.uiEffectOrig[self] and _turboHookState.uiEffectOrig[self].playScaleTo
    if type(orig) == "function" then
      return orig(self, node, startScale, endScale, sF, eF)
    end
  end
  if not isNullNode(node) then
    _turboSetVisAndOpacity(node, true, nil)
    local targetScale = endScale or startScale or 1
    if type(node.setScale) == "function" then
      pcall(node.setScale, node, targetScale)
    end
  end
end
local function _turboPlayFadeTo(self, node, a3, a4, a5, a6, a7)
  if not (_turboMode and _turboSkipAnimations) then
    local orig = _turboHookState.uiEffectOrig[self] and _turboHookState.uiEffectOrig[self].playFadeTo
    if type(orig) == "function" then
      return orig(self, node, a3, a4, a5, a6, a7)
    end
  end
  _turboSetVisAndOpacity(node, true, 255)
  _turboSafeCall(a5)
  _turboSafeCall(a6)
  _turboSafeCall(a7)
end
local function _turboPlayFadeIn(self, node, sF, eF, endCb, startCb)
  if not (_turboMode and _turboSkipAnimations) then
    local orig = _turboHookState.uiEffectOrig[self] and _turboHookState.uiEffectOrig[self].playFadeIn
    if type(orig) == "function" then
      return orig(self, node, sF, eF, endCb, startCb)
    end
  end
  _turboSetVisAndOpacity(node, true, 255)
  _turboSafeCall(startCb)
  _turboSafeCall(endCb)
end
local function _turboPlayFadeOut(self, node, sF, eF, endCb, startCb)
  if not (_turboMode and _turboSkipAnimations) then
    local orig = _turboHookState.uiEffectOrig[self] and _turboHookState.uiEffectOrig[self].playFadeOut
    if type(orig) == "function" then
      return orig(self, node, sF, eF, endCb, startCb)
    end
  end
  _turboSetVisAndOpacity(node, true, 0)
  _turboSafeCall(startCb)
  _turboSafeCall(endCb)
end
local function _turboPlayArmatureOnce(self, armName, animName, pos, delayF, parent, zOrder, endCb, startCb, scale, scaleX, scaleY)
  if not (_turboMode and _turboSkipAnimations) then
    local orig = _turboHookState.uiEffectOrig[self] and _turboHookState.uiEffectOrig[self].playArmatureOnce
    if type(orig) == "function" then
      return orig(self, armName, animName, pos, delayF, parent, zOrder, endCb, startCb, scale, scaleX, scaleY)
    end
  end
  _turboSafeCall(startCb)
  _turboSafeCall(endCb)
  return _turboDummyArmature
end
local _TURBO_UI_EFFECT_HOOKS = {
  delayDoCallback = _turboDelayDoCallback,
  playMoveTo = _turboPlayMoveTo,
  playScaleTo = _turboPlayScaleTo,
  playFadeTo = _turboPlayFadeTo,
  playFadeIn = _turboPlayFadeIn,
  playFadeOut = _turboPlayFadeOut,
  playArmatureOnce = _turboPlayArmatureOnce
}
local function installUiEffectTurboHooks()
  local targets = {}
  if type(g) == "table" and type(g.uiEffectUtil) == "table" then
    targets[#targets + 1] = g.uiEffectUtil
  end
  if type(package) == "table" and type(package.loaded) == "table" then
    local loaded = package.loaded["ui.UIEffectUtil"]
    if type(loaded) == "table" and loaded ~= targets[1] then
      targets[#targets + 1] = loaded
    end
  end
  for i = 1, #targets do
    local tbl = targets[i]
    local saved = _turboHookState.uiEffectOrig[tbl]
    if not saved then
      saved = {}
      _turboHookState.uiEffectOrig[tbl] = saved
    end
    for k, hookFn in pairs(_TURBO_UI_EFFECT_HOOKS) do
      if type(tbl[k]) == "function" and tbl[k] ~= hookFn then
        if saved[k] == nil then
          saved[k] = tbl[k]
        end
        tbl[k] = hookFn
      end
    end
  end
end
local function restoreUiEffectTurboHooks()
  for tbl, saved in pairs(_turboHookState.uiEffectOrig) do
    if type(tbl) == "table" and type(saved) == "table" then
      for k, origFn in pairs(saved) do
        tbl[k] = origFn
      end
    end
  end
  _turboHookState.uiEffectOrig = {}
end
local _TURBO_PASS_FIGHT_PROXIES = {
  "game.modules.arena.ArenaProxy",
  "game.modules.arenaCs.ArenaCsProxy",
  "game.modules.huntDeer.HuntDeerProxy",
  "game.modules.worldArena.WorldArenaProxy",
  "game.game_TM.modules_TM.tmArena.TmArenaProxy"
}
local function _turboSetFightBaseData(self, baseData)
  if _turboMode and _turboSkipBattles and type(baseData) == "table" then
    baseData.isJump = true
    baseData.hideFightEffect = true
  end
  if type(_turboHookState.fightBaseOrig) == "function" then
    return _turboHookState.fightBaseOrig(self, baseData)
  end
end
local function installBattleSkipTurboHooks()
  if type(package) == "table" and type(package.loaded) == "table" then
    for i = 1, #_TURBO_PASS_FIGHT_PROXIES do
      local modName = _TURBO_PASS_FIGHT_PROXIES[i]
      local mod = package.loaded[modName]
      if type(mod) == "table" then
        local inst = rawget(mod, "_ins") or mod
        if type(inst) == "table" and rawget(inst, "bPassFight") ~= nil then
          if _turboHookState.proxyPassFightOrig[inst] == nil then
            _turboHookState.proxyPassFightOrig[inst] = inst.bPassFight
          end
          inst.bPassFight = 1
        end
      end
    end
    local fpMod = package.loaded["game.battle.fight.FightProxy"]
    if type(fpMod) == "table" and type(fpMod.setFightBaseData) == "function" and fpMod.setFightBaseData ~= _turboSetFightBaseData then
      _turboHookState.fightProxyTbl = fpMod
      _turboHookState.fightBaseOrig = fpMod.setFightBaseData
      fpMod.setFightBaseData = _turboSetFightBaseData
    end
  end
end
local function restoreBattleSkipTurboHooks()
  for inst, prevVal in pairs(_turboHookState.proxyPassFightOrig) do
    if type(inst) == "table" then
      inst.bPassFight = prevVal
    end
  end
  _turboHookState.proxyPassFightOrig = {}
  if type(_turboHookState.fightProxyTbl) == "table" and type(_turboHookState.fightBaseOrig) == "function" then
    _turboHookState.fightProxyTbl.setFightBaseData = _turboHookState.fightBaseOrig
  end
  _turboHookState.fightProxyTbl = nil
  _turboHookState.fightBaseOrig = nil
end
local function _turboSuppressRewardNew(self, ...)
  if _turboMode and _turboSuppressToasts then
    recordToast("rewardFloatSuppressed", "RewardFloatUI")
    return nil
  end
  local orig = _turboHookState.moduleOrig[self] and _turboHookState.moduleOrig[self].new
  if type(orig) == "function" then
    return orig(self, ...)
  end
end
local function _turboSuppressFcNew(self, ...)
  if _turboMode and _turboSuppressToasts then
    recordToast("fcChangeSuppressed", "FcChangeMotionItem")
    return nil
  end
  local orig = _turboHookState.moduleOrig[self] and _turboHookState.moduleOrig[self].new
  if type(orig) == "function" then
    return orig(self, ...)
  end
end
local function _turboSuppressAttrShow(self, ...)
  if _turboMode and _turboSuppressToasts then
    recordToast("attrChangeSuppressed", "AttributeChangeTips")
    return nil
  end
  local orig = _turboHookState.tipsOrig[self] and _turboHookState.tipsOrig[self].showAttributeChangeTips
  if type(orig) == "function" then
    return orig(self, ...)
  end
end
local function _turboSuppressAttrTips(self, ...)
  if _turboMode and _turboSuppressToasts then
    recordToast("attrChangeSuppressed", "AttributeChangeTips")
    return nil
  end
  local orig = _turboHookState.moduleOrig[self] and _turboHookState.moduleOrig[self].showTips
  if type(orig) == "function" then
    return orig(self, ...)
  end
end
local function _turboSuppressAttrPlay(self, ...)
  if _turboMode and _turboSuppressToasts then
    return nil
  end
  local orig = _turboHookState.moduleOrig[self] and _turboHookState.moduleOrig[self].play
  if type(orig) == "function" then
    return orig(self, ...)
  end
end
local _TURBO_REWARD_FLOAT_MODS = {
  "game.modules.uiModule.rewardFloat.RewardFloatUI",
  "game.game_TM.modules_TM.uiModule.rewardFloat.RewardFloatUI"
}
local function _saveAndHookField(store, tbl, key, hookFn)
  if type(tbl) ~= "table" or type(tbl[key]) ~= "function" or tbl[key] == hookFn then
    return
  end
  if not store[tbl] then
    store[tbl] = {}
  end
  if store[tbl][key] == nil then
    store[tbl][key] = tbl[key]
  end
  tbl[key] = hookFn
end
local function installToastSuppressTurboHooks()
  if type(g) == "table" and type(g.tipsManager) == "table" then
    _saveAndHookField(_turboHookState.tipsOrig, g.tipsManager, "showAttributeChangeTips", _turboSuppressAttrShow)
  end
  if type(package) == "table" and type(package.loaded) == "table" then
    for i = 1, #_TURBO_REWARD_FLOAT_MODS do
      local rf = package.loaded[_TURBO_REWARD_FLOAT_MODS[i]]
      if type(rf) == "table" then
        _saveAndHookField(_turboHookState.moduleOrig, rf, "new", _turboSuppressRewardNew)
      end
    end
    local fcMod = package.loaded["ui.FcChangeMotionItem"]
    if type(fcMod) == "table" then
      _saveAndHookField(_turboHookState.moduleOrig, fcMod, "new", _turboSuppressFcNew)
    end
    local attrMod = package.loaded["ui.AttributeChangeTips"]
    if type(attrMod) == "table" then
      _saveAndHookField(_turboHookState.moduleOrig, attrMod, "showTips", _turboSuppressAttrTips)
      _saveAndHookField(_turboHookState.moduleOrig, attrMod, "play", _turboSuppressAttrPlay)
    end
    local mainSceneMod = package.loaded["game.modules.main.MainScene"]
    if type(mainSceneMod) == "table" and type(mainSceneMod.openTimeMachinePopup) == "function" then
      _saveAndHookField(_turboHookState.moduleOrig, mainSceneMod, "openTimeMachinePopup", _turboNoop)
    end
    local tmMainMod = package.loaded["game.game_TM.modules_TM.main.MainScene"]
    if type(tmMainMod) == "table" and type(tmMainMod.showAdPanel) == "function" then
      _saveAndHookField(_turboHookState.moduleOrig, tmMainMod, "showAdPanel", _turboNoop)
    end
  end
end
local function restoreToastSuppressTurboHooks()
  for tbl, saved in pairs(_turboHookState.tipsOrig) do
    if type(tbl) == "table" and type(saved) == "table" then
      for k, origFn in pairs(saved) do
        tbl[k] = origFn
      end
    end
  end
  _turboHookState.tipsOrig = {}
  for tbl, saved in pairs(_turboHookState.moduleOrig) do
    if type(tbl) == "table" and type(saved) == "table" then
      for k, origFn in pairs(saved) do
        tbl[k] = origFn
      end
    end
  end
  _turboHookState.moduleOrig = {}
end
local function _muteAudioImpl(sae)
  local eng = sae:sharedEngine()
  if eng then
    if not _turboHookState.audioVolSaved then
      if type(eng.getBackgroundMusicVolume) == "function" then
        _turboHookState.prevBgmVol = tonumber(eng:getBackgroundMusicVolume()) or 1.0
      end
      if type(eng.getEffectsVolume) == "function" then
        _turboHookState.prevEffVol = tonumber(eng:getEffectsVolume()) or 1.0
      end
      _turboHookState.audioVolSaved = true
    end
    if type(eng.setBackgroundMusicVolume) == "function" then
      eng:setBackgroundMusicVolume(0)
    end
    if type(eng.setEffectsVolume) == "function" then
      eng:setEffectsVolume(0)
    end
  end
end
local function _restoreAudioImpl(sae)
  local eng = sae:sharedEngine()
  if eng then
    if type(eng.setBackgroundMusicVolume) == "function" then
      eng:setBackgroundMusicVolume(_turboHookState.prevBgmVol or 1.0)
    end
    if type(eng.setEffectsVolume) == "function" then
      eng:setEffectsVolume(_turboHookState.prevEffVol or 1.0)
    end
  end
end
local function muteAudioForTurbo()
  local sae = rawget(_G, "SimpleAudioEngine")
  if type(sae) == "table" or type(sae) == "userdata" then
    pcall(_muteAudioImpl, sae)
  end
end
local function restoreAudioFromTurbo()
  if not _turboHookState.audioVolSaved then
    return
  end
  local sae = rawget(_G, "SimpleAudioEngine")
  if type(sae) == "table" or type(sae) == "userdata" then
    pcall(_restoreAudioImpl, sae)
  end
  _turboHookState.audioVolSaved = false
end
local function refreshTurboHooksIfActive()
  if not _turboMode then
    return
  end
  if _turboSkipAnimations then
    installUiEffectTurboHooks()
  end
  if _turboSkipBattles then
    installBattleSkipTurboHooks()
  end
  if _turboSuppressToasts then
    installToastSuppressTurboHooks()
  end
end
function M.set_turbo_mode(params)
  params = params or {}
  local enabled = (params.enabled ~= false)
  if enabled then
    local scale = tonumber(params.time_scale) or 50.0
    _turboMode = true
    _turboTimeScale = scale
    _turboSkipAnimations = (params.skip_animations ~= false)
    _turboSkipBattles = (params.skip_battles ~= false)
    _turboSuppressToasts = (params.suppress_toasts ~= false)
    applyTimeScale(scale)
    if _turboSkipAnimations then
      installUiEffectTurboHooks()
    else
      restoreUiEffectTurboHooks()
    end
    if _turboSkipBattles then
      installBattleSkipTurboHooks()
    else
      restoreBattleSkipTurboHooks()
    end
    if _turboSuppressToasts then
      installToastSuppressTurboHooks()
    else
      restoreToastSuppressTurboHooks()
    end
    muteAudioForTurbo()
  else
    _turboMode = false
    _turboTimeScale = 1.0
    _turboSkipAnimations = false
    _turboSkipBattles = false
    _turboSuppressToasts = false
    restoreUiEffectTurboHooks()
    restoreBattleSkipTurboHooks()
    restoreToastSuppressTurboHooks()
    restoreAudioFromTurbo()
    applyTimeScale(1.0)
  end
  local cppTurbo, cppHidden, cppNoRender = getCppTurboCaps()
  return {
    ok = true,
    enabled = _turboMode,
    time_scale = _turboTimeScale,
    skip_animations = _turboSkipAnimations,
    skip_battles = _turboSkipBattles,
    suppress_toasts = _turboSuppressToasts,
    cpp_turbo_test = cppTurbo,
    cpp_hidden_window = cppHidden,
    cpp_no_render = cppNoRender
  }
end
local function pushBounded(buf, item)
  buf[#buf + 1] = item
  if #buf > MAX_LOG_ITEMS then
    table.remove(buf, 1)
  end
end
local function getCurSceneName()
  if type(g) == "table" and type(g.moduleManager) == "table" then
    local mm = g.moduleManager
    if mm.moduleManagerController and type(mm.moduleManagerController.getCurSceneName) == "function" then
      local ok, s = pcall(mm.moduleManagerController.getCurSceneName, mm.moduleManagerController)
      if ok and type(s) == "string" and s ~= "" then
        return s
      end
    end
    if type(mm.getCurrentSceneName) == "function" then
      local ok, s = pcall(mm.getCurrentSceneName, mm)
      if ok and type(s) == "string" and s ~= "" then
        return s
      end
    end
    if type(mm.getTopPanelOrSceneName) == "function" then
      local ok, s = pcall(mm.getTopPanelOrSceneName)
      if ok and type(s) == "string" and s ~= "" then
        return s
      end
    end
  end
  return "unknown"
end
local function isTmActive()
  local ok, TMContext = pcall(require, "core.TMContext")
  if ok and type(TMContext) == "table" and type(TMContext.isActive) == "function" then
    local okA, res = pcall(TMContext.isActive)
    if okA and res then
      return true
    end
  end
  local cs = getCurSceneName()
  return cs:find("_TM") ~= nil
end
local function recordLuaError(kind, msg, tb)
  _errSeq = _errSeq + 1
  local entry = {
    seq = _errSeq,
    kind = tostring(kind or "lua_error"),
    message = safeStr(msg, 0),
    traceback = safeStr(tb or debug.traceback(tostring(msg), 2), 0),
    scene = getCurSceneName(),
    frame = _frameCounter
  }
  pushBounded(_luaErrors, entry)
  return entry
end
local function recordToast(kind, text)
  _toastSeq = _toastSeq + 1
  pushBounded(_toasts, {
    seq = _toastSeq,
    kind = tostring(kind or "alert"),
    text = safeStr(text, 0),
    scene = getCurSceneName(),
    frame = _frameCounter
  })
end
local function recordPanelEvent(op, name, okFlag)
  _panelSeq = _panelSeq + 1
  pushBounded(_panelEvents, {
    seq = _panelSeq,
    op = op,
    name = tostring(name or ""),
    ok = okFlag and true or false,
    frame = _frameCounter
  })
end
local function countActiveInFlight(rpcTimeoutSec)
  rpcTimeoutSec = rpcTimeoutSec or 2.5
  local tNow = nowSec()
  local net = (type(g) == "table" and type(g.network) == "table") and g.network or nil
  local mCtx = (net and type(net.mContext) == "table") and net.mContext or nil
  local cnt = 0
  local toExpire = nil
  for tok, info in pairs(_inFlightMap) do
    local stillInCtx = true
    if info.cbKey and mCtx ~= nil and mCtx[info.cbKey] == nil then
      stillInCtx = false
    end
    if (not stillInCtx) or ((tNow - (info.startSec or tNow)) > rpcTimeoutSec) then
      toExpire = toExpire or {}
      toExpire[#toExpire + 1] = tok
    else
      cnt = cnt + 1
    end
  end
  if toExpire then
    for i = 1, #toExpire do
      _inFlightMap[toExpire[i]] = nil
    end
  end
  return cnt
end
local function ensureNetworkHooked()
  if type(g) ~= "table" or type(g.network) ~= "table" then
    return
  end
  local net = g.network
  if _hookedNetworkInstance == net and net.__uiAutoTestHooked then
    return
  end
  _hookedNetworkInstance = net
  net.__uiAutoTestHooked = true
  local origSendMsg = net.sendMsg
  if type(origSendMsg) == "function" then
    net.sendMsg = function(self, method, cb, args, ...)
      local mStr = tostring(method or "")
      if mStr == "user.getRandomName" then
        _sawGetRandomName = true
      end
      _inFlightTokenSeq = _inFlightTokenSeq + 1
      local tok = _inFlightTokenSeq
      local t0 = nowSec()
      local hasCb = (type(cb) == "function")
      _rpcSeq = _rpcSeq + 1
      local rpcEntry = {
        seq = _rpcSeq,
        method = mStr,
        args = safeStr(args, 0),
        ok = not hasCb,
        pending = false,
        duration_ms = 0
      }
      pushBounded(_rpcLog, rpcEntry)
      local wrappedCb = cb
      if hasCb then
        wrappedCb = function(ret, ...)
          _inFlightMap[tok] = nil
          rpcEntry.pending = false
          rpcEntry.duration_ms = math.max(0, math.floor((nowSec() - t0) * 1000 + 0.5))
          if mStr == "user.getRandomName" then
            _sawGetRandomName = true
          end
          local isErr = false
          local errReason = nil
          if ret == "err" or ret == "fail" then
            isErr = true
            errReason = tostring(ret)
          elseif type(ret) == "table" then
            if ret.err ~= nil and ret.err ~= "ok" and ret.err ~= "incd" and ret.err ~= 0 and ret.err ~= "0" then
              isErr = true
              errReason = tostring(ret.err)
            elseif ret.ret == "err" or ret.ret == "error" or ret.ret == "fail" or ret.ret == "unsupported_method" then
              isErr = true
              errReason = tostring(ret.ret)
            end
          elseif type(ret) == "string" and (ret:find("unsupported_method") or ret == "err" or ret == "error" or ret == "fail") then
            isErr = true
            errReason = ret
          end
          rpcEntry.ok = not isErr
          if isErr then
            rpcEntry.err = errReason or safeStr(ret, 0)
            pushBounded(_rpcErrors, { seq = rpcEntry.seq, method = mStr, err = rpcEntry.err, ret = safeStr(ret, 0) })
          end
          return cb(ret, ...)
        end
      end
      if hasCb then
        _inFlightMap[tok] = { method = mStr, startSec = t0 }
        rpcEntry.pending = true
      end
      local cbKey = origSendMsg(self, method, wrappedCb, args, ...)
      if hasCb then
        if type(cbKey) == "string" and cbKey ~= "" then
          if _inFlightMap[tok] then
            _inFlightMap[tok].cbKey = cbKey
          end
        else
          _inFlightMap[tok] = nil
          rpcEntry.pending = false
        end
      end
      return cbKey
    end
  end
  local origRecv = net.onReceiveData
  if type(origRecv) == "function" then
    net.onReceiveData = function(self, data, ...)
      if type(data) == "table" then
        local errVal = data.err
        local cbVal = tostring(data.callback or data.method or "")
        if cbVal == "user.getRandomName" then
          _sawGetRandomName = true
        end
        if errVal ~= nil and errVal ~= "ok" and errVal ~= "incd" and errVal ~= 0 and errVal ~= "0" then
          _rpcSeq = _rpcSeq + 1
          pushBounded(_rpcErrors, { seq = _rpcSeq, method = cbVal, err = tostring(errVal), ret = safeStr(data, 0) })
        end
      end
      return origRecv(self, data, ...)
    end
  end
end
local function ensureRuntimeHooks()
  ensureNetworkHooked()
  local curTb = rawget(_G, "__G__TRACKBACK__")
  if type(curTb) == "function" and curTb ~= _hookedTrackback then
    local prevTb = curTb
    local wrapped = function(msg)
      recordLuaError("traceback", msg, debug.traceback(tostring(msg), 2))
      return prevTb(msg)
    end
    _hookedTrackback = wrapped
    rawset(_G, "__G__TRACKBACK__", wrapped)
    rawset(_G, "__G__TRACEBACK__", wrapped)
  end
  if type(Logger) == "table" and not Logger.__uiAutoTestHooked then
    Logger.__uiAutoTestHooked = true
    local origFatal = Logger.showFatal
    if type(origFatal) == "function" then
      Logger.showFatal = function(msg, lvl)
        recordLuaError("showFatal", msg, debug.traceback(tostring(msg), 2))
        return origFatal(msg, lvl)
      end
    end
    local origErr = Logger.showError
    if type(origErr) == "function" then
      Logger.showError = function(...)
        local first = select(1, ...)
        recordLuaError("showError", first, debug.traceback(tostring(first), 2))
        return origErr(...)
      end
    end
  end
  if type(g) == "table" then
    if type(g.alertSuspend) == "table" and not g.alertSuspend.__uiAutoTestHooked then
      g.alertSuspend.__uiAutoTestHooked = true
      local origShow = g.alertSuspend.showAlert
      if type(origShow) == "function" then
        g.alertSuspend.showAlert = function(self, text, ...)
          recordToast("alertSuspend", text)
          if self.panel and not isNullNode(self.panel) then
            pcall(function()
              self.panel:removeFromParentAndCleanup(true)
              self.panel = nil
            end)
          else
            self.panel = nil
          end
          return origShow(self, text, ...)
        end
      end
      local origRich = g.alertSuspend.showRichTextAlert
      if type(origRich) == "function" then
        g.alertSuspend.showRichTextAlert = function(self, text, ...)
          recordToast("richAlert", text)
          if self.panel and not isNullNode(self.panel) then
            pcall(function()
              self.panel:removeFromParentAndCleanup(true)
              self.panel = nil
            end)
          else
            self.panel = nil
          end
          return origRich(self, text, ...)
        end
      end
    end
    if type(g.tipsManager) == "table" and not g.tipsManager.__uiAutoTestHooked then
      g.tipsManager.__uiAutoTestHooked = true
      local origTips = g.tipsManager.showTextTips
      if type(origTips) == "function" then
        g.tipsManager.showTextTips = function(self, text, ...)
          recordToast("textTip", text)
          return origTips(self, text, ...)
        end
      end
    end
    if type(g.moduleManager) == "table" and not g.moduleManager.__uiAutoTestHooked then
      g.moduleManager.__uiAutoTestHooked = true
      local mm = g.moduleManager
      local origOpen = mm.open
      if type(origOpen) == "function" then
        mm.open = function(name, ...)
          local sname = tostring(name or "")
          local lowName = sname:lower()
          if _turboMode and _turboSuppressToasts and (lowName:find("timemachineadpanel", 1, true) ~= nil or lowName:find("timemachinenotifypanel", 1, true) ~= nil) then
            recordToast("adPanelSuppressed", sname)
            return true
          end
          local okCall, res = xpcall(function(...)
            return origOpen(name, ...)
          end, function(e)
            recordLuaError("moduleManager.open", tostring(name) .. ": " .. tostring(e), debug.traceback(tostring(e), 2))
            return false
          end, ...)
          recordPanelEvent("open", name, okCall and res ~= false)
          return res
        end
      end
      local origClose = mm.close
      if type(origClose) == "function" then
        mm.close = function(name, ...)
          local okCall, res = xpcall(function(...)
            return origClose(name, ...)
          end, function(e)
            recordLuaError("moduleManager.close", tostring(name) .. ": " .. tostring(e), debug.traceback(tostring(e), 2))
            return false
          end, ...)
          recordPanelEvent("close", name, okCall and res ~= false)
          return res
        end
      end
    end
  end
end
function M.installHooks()
  ensureRuntimeHooks()
  return true
end
local _nextHandleId = 0
local _handleMap = {}
local function newHandleRecord(rec)
  _nextHandleId = _nextHandleId + 1
  rec.id = _nextHandleId
  local box = setmetatable({ node = rec._node, sender = rec._sender, jsonOwner = rec._jsonOwner }, { __mode = "v" })
  local cbFn = rec._cbFn
  rec._node = nil
  rec._sender = nil
  rec._jsonOwner = nil
  rec._cbFn = nil
  _handleMap[rec.id] = { meta = rec, box = box, cb = cbFn }
  return rec
end
local function inspectNodeNative(node)
  local infoFn = rawget(_G, "__GCLIENT_NODE_INFO__")
  if type(infoFn) == "function" and type(node) == "userdata" then
    local ok, ptrHex, rttiKind, textStr, isWidget, touchEn, isSel = pcall(infoFn, node)
    if ok and type(ptrHex) == "string" then
      return ptrHex, rttiKind or "Node", trimStr(textStr or ""), isWidget == true, touchEn == true, isSel == true
    end
  end
  local nameType = (tolua and type(tolua.type) == "function" and tolua.type(node)) or type(node)
  local te = false
  pcall(function()
    if type(node.isTouchEnabled) == "function" then
      te = node:isTouchEnabled() == true
    end
  end)
  local txt = ""
  pcall(function()
    for _, gname in ipairs({ "getTitleText", "getStringValue", "getString", "getText" }) do
      if type(node[gname]) == "function" then
        local v = trimStr(node[gname](node) or "")
        if v ~= "" then
          txt = v
          break
        end
      end
    end
  end)
  return tostring(node), tostring(nameType), txt, false, te, false
end
local function getNodeChildrenList(node)
  local out = {}
  if isNullNode(node) or type(node.getChildren) ~= "function" then
    return out
  end
  local ok, ch = pcall(node.getChildren, node)
  if not ok or ch == nil then
    return out
  end
  if type(ch) == "table" then
    for i = 1, #ch do
      if not isNullNode(ch[i]) then
        out[#out + 1] = ch[i]
      end
    end
  elseif type(ch.count) == "function" and type(ch.objectAtIndex) == "function" then
    local okCnt, cnt = pcall(ch.count, ch)
    cnt = (okCnt and tonumber(cnt)) or 0
    for i = 0, cnt - 1 do
      local okIt, item = pcall(ch.objectAtIndex, ch, i)
      if okIt and not isNullNode(item) then
        out[#out + 1] = item
      end
    end
  end
  return out
end
local function extractChildLabelText(node)
  local children = getNodeChildrenList(node)
  for i = 1, math.min(#children, 10) do
    local _, _, cText = inspectNodeNative(children[i])
    if cText ~= "" then
      return cText
    end
    local grand = getNodeChildrenList(children[i])
    for j = 1, math.min(#grand, 6) do
      local _, _, gText = inspectNodeNative(grand[j])
      if gText ~= "" then
        return gText
      end
    end
  end
  if type(node.getParent) == "function" then
    local okP, parent = pcall(node.getParent, node)
    if okP and parent and not isNullNode(parent) and type(parent.getContentSize) == "function" then
      local okSz, sz = pcall(parent.getContentSize, parent)
      local pw = (okSz and sz and tonumber(sz.width)) or 9999
      local ph = (okSz and sz and tonumber(sz.height)) or 9999
      if pw <= 220 and ph <= 220 then
        local sibs = getNodeChildrenList(parent)
        for i = 1, math.min(#sibs, 8) do
          if sibs[i] ~= node then
            local _, _, sText = inspectNodeNative(sibs[i])
            if sText ~= "" then
              return sText
            end
          end
        end
      end
    end
  end
  return ""
end
local function getNodeWorldRect(node)
  local rect = { x = 0, y = 0, w = 0, h = 0 }
  if isNullNode(node) then
    return rect
  end
  pcall(function()
    if type(node.getContentSize) == "function" then
      local sz = node:getContentSize()
      if type(sz) == "table" or type(sz) == "userdata" then
        rect.w = math.floor((tonumber(sz.width) or 0) + 0.5)
        rect.h = math.floor((tonumber(sz.height) or 0) + 0.5)
      end
    end
    if type(node.convertToWorldSpace) == "function" then
      local pt = node:convertToWorldSpace(ccp(0, 0))
      if type(pt) == "table" or type(pt) == "userdata" then
        rect.x = math.floor((tonumber(pt.x) or 0) + 0.5)
        rect.y = math.floor((tonumber(pt.y) or 0) + 0.5)
      end
    end
  end)
  return rect
end
local function isAncestryVisible(node)
  local cur = node
  local guard = 0
  while cur ~= nil and not isNullNode(cur) and guard < 64 do
    guard = guard + 1
    if type(cur.isVisible) == "function" then
      local ok, vis = pcall(cur.isVisible, cur)
      if ok and vis == false then
        return false
      end
    end
    if type(cur.getParent) == "function" then
      local okP, parent = pcall(cur.getParent, cur)
      cur = okP and parent or nil
    else
      break
    end
  end
  return true
end
local function collectOpenPanelsInfo()
  local panelPtrMap = {}
  local openNodeByName = {}
  local openList = {}
  local curScene = getCurSceneName()
  pcall(function()
    local managers = {}
    if g and g.moduleManager and g.moduleManager.moduleManagerController and g.moduleManager.moduleManagerController.panelManager then
      managers[#managers + 1] = g.moduleManager.moduleManagerController.panelManager
    end
    local okMmc, mmcMod = pcall(require, "game.manager.ModuleManagerController")
    if okMmc and type(mmcMod) == "table" and mmcMod.panelManager then
      managers[#managers + 1] = mmcMod.panelManager
    end
    local okMm, mmMod = pcall(require, "game.manager.ModuleManager")
    if okMm and type(mmMod) == "table" and mmMod.moduleManagerController and mmMod.moduleManagerController.panelManager then
      managers[#managers + 1] = mmMod.moduleManagerController.panelManager
    end
    if isTmActive() then
      local okTmPm, tmPmMod = pcall(require, "game.game_TM.manager_TM.ModuleManagerProxy")
      if okTmPm and type(tmPmMod) == "table" then
        if rawget(tmPmMod, "panelManager") then
          managers[#managers + 1] = rawget(tmPmMod, "panelManager")
        end
        local inst = rawget(tmPmMod, "_ins")
        if inst and inst._controller and inst._controller.panelManager then
          managers[#managers + 1] = inst._controller.panelManager
        elseif inst and inst.panelManager then
          managers[#managers + 1] = inst.panelManager
        end
      end
    end
    local seenNames = {}
    for _, pm in ipairs(managers) do
      if type(pm) == "table" and type(pm.panelMap) == "table" then
        for pName, entry in pairs(pm.panelMap) do
          local pNode = type(entry) == "table" and entry.panel or nil
          if pNode and not isNullNode(pNode) then
            local prio = 0
            pcall(function()
              if type(pNode.getTouchPriority) == "function" then
                prio = tonumber(pNode:getTouchPriority()) or 0
              end
            end)
            local vis = isAncestryVisible(pNode)
            local phex = getObjPtr(pNode) or tostring(pNode)
            panelPtrMap[phex] = { name = tostring(pName), priority = prio, visible = vis }
            if not seenNames[pName] then
              seenNames[pName] = true
              openNodeByName[tostring(pName)] = pNode
              openList[#openList + 1] = {
                name = tostring(pName),
                scene = tostring(entry.sceneName or curScene),
                priority = prio,
                visible = vis
              }
            end
          end
        end
      end
    end
    if g and g.layerManager and g.layerManager.panelLayer and not isNullNode(g.layerManager.panelLayer) then
      local pKids = getNodeChildrenList(g.layerManager.panelLayer)
      for i = 1, #pKids do
        local pNode = pKids[i]
        if pNode and not isNullNode(pNode) then
          local pName = ""
          pcall(function()
            if type(pNode.getName) == "function" then
              pName = tostring(pNode:getName() or "")
            end
          end)
          if pName ~= "" then
            local prio = 0
            pcall(function()
              if type(pNode.getTouchPriority) == "function" then
                prio = tonumber(pNode:getTouchPriority()) or 0
              end
            end)
            local vis = isAncestryVisible(pNode)
            local phex = getObjPtr(pNode) or tostring(pNode)
            panelPtrMap[phex] = { name = pName, priority = prio, visible = vis }
            if not seenNames[pName] then
              seenNames[pName] = true
              openNodeByName[pName] = pNode
              openList[#openList + 1] = { name = pName, scene = curScene, priority = prio, visible = vis }
            end
          end
        end
      end
    end
  end)
  table.sort(openList, function(a, b)
    if a.visible ~= b.visible then
      return a.visible
    end
    return (a.priority or 0) < (b.priority or 0)
  end)
  local topPanel = nil
  local topPanelNode = nil
  for i = 1, #openList do
    if openList[i].visible then
      topPanel = openList[i].name
      topPanelNode = openNodeByName[topPanel]
      break
    end
  end
  return panelPtrMap, openList, topPanel, topPanelNode
end
local function buildLayerPtrMap()
  local map = {}
  pcall(function()
    if type(g) == "table" and type(g.layerManager) == "table" then
      for _, ln in ipairs({
        "sceneLayer",
        "sceneIconLayer",
        "panelLayer",
        "coinBarLayer",
        "tipsLayer",
        "alertLayer",
        "guideLayer",
        "loadingLayer"
      }) do
        local lnode = g.layerManager[ln]
        if lnode and not isNullNode(lnode) then
          local phex = getObjPtr(lnode) or tostring(lnode)
          map[phex] = ln
        end
      end
    end
  end)
  return map
end
local function resolveNodeInteraction(node, ptrHex, name, rttiKind, touchEnabled, jsonOwner)
  local touchCb = _touchCbs[node]
  local sender = node
  if not touchCb and ptrHex and _ptrTouchCbs[ptrHex] then
    local pe = _ptrTouchCbs[ptrHex]
    if type(pe) == "table" and type(pe.cb) == "function" then
      if pe.box and not isNullNode(pe.box.w) then
        sender = pe.box.w
        touchCb = pe.cb
      end
    end
  end
  local checkCb = _checkCbs[node]
  if not checkCb and ptrHex and _ptrCheckCbs[ptrHex] then
    local pe = _ptrCheckCbs[ptrHex]
    if type(pe) == "table" and type(pe.cb) == "function" then
      if pe.box and not isNullNode(pe.box.w) then
        sender = pe.box.w
        checkCb = pe.cb
      end
    end
  end
  local editCb = _editCbs[node]
  if not touchCb and jsonOwner and name ~= "" then
    local bw = safePeerField(jsonOwner, "_boundWidgets")
    if type(bw) == "table" and type(bw[name]) == "table" and type(bw[name].cb) == "function" then
      touchCb = bw[name].cb
      if not isNullNode(bw[name].widget) then
        sender = bw[name].widget
      end
    else
      local em = safePeerField(jsonOwner, "_endedCbMap")
      local bm = safePeerField(jsonOwner, "_beginCbMap")
      if (type(em) == "table" and type(em[name]) == "function") or (type(bm) == "table" and type(bm[name]) == "function") then
        touchCb = function(s, ev)
          if ev == TOUCH_EVENT_BEGAN and type(bm) == "table" and type(bm[name]) == "function" then
            bm[name](s)
          elseif ev == TOUCH_EVENT_ENDED and type(em) == "table" and type(em[name]) == "function" then
            em[name](s)
          end
        end
      end
    end
  end
  local selCellCb = safePeerField(node, "_selectedCb")
  local isListCell = (safePeerField(node, "IsListViewCell") == true) and type(selCellCb) == "function"
  if rttiKind == "CheckBox" or checkCb ~= nil then
    return "checkbox", checkCb or touchCb, sender
  elseif rttiKind == "TextField" or rttiKind == "EditBox" or editCb ~= nil then
    return "text_input", editCb or touchCb, sender
  elseif isListCell then
    return "list_cell", selCellCb, node
  elseif touchCb ~= nil then
    return "touch", touchCb, sender
  elseif rttiKind == "MenuItem" then
    return "menu_item", nil, node
  end
  return nil, nil, sender
end
function M.get_ui_tree(params)
  params = params or {}
  ensureRuntimeHooks()
  local interactiveOnly = (params.interactive_only ~= false)
  local visibleOnly = (params.visible_only ~= false)
  local topPanelOnly = (params.top_panel_only == true)
  local maxDepth = tonumber(params.max_depth) or 40
  _handleMap = {}
  _nextHandleId = 0
  local director = CCDirector and CCDirector:sharedDirector() or nil
  local scene = director and director:getRunningScene() or nil
  local curScene = getCurSceneName()
  local panelPtrMap, openPanels, topPanel = collectOpenPanelsInfo()
  local layerPtrMap = buildLayerPtrMap()
  local jsonPtrMap = rawget(_G, "__KESTREL_JSON_UI_BY_PTR__") or {}
  local widgets = {}
  local labels = {}
  local selectorCounts = {}
  local visitedPtrs = {}
  local function walk(node, depth, chainVis, curLayer, curPanel, curJsonOwner, curJsonName)
    if depth > maxDepth or isNullNode(node) then
      return
    end
    local ptrHex, rttiKind, nativeText, _, touchEnabled, isSelected = inspectNodeNative(node)
    if ptrHex and visitedPtrs[ptrHex] then
      return
    end
    if ptrHex then
      visitedPtrs[ptrHex] = true
    end
    local selfVis = true
    pcall(function()
      if type(node.isVisible) == "function" then
        selfVis = node:isVisible() ~= false
      end
    end)
    local vis = chainVis and selfVis
    if visibleOnly and not vis then
      return
    end
    if ptrHex and layerPtrMap[ptrHex] then
      curLayer = layerPtrMap[ptrHex]
    end
    if ptrHex and panelPtrMap[ptrHex] then
      curPanel = panelPtrMap[ptrHex].name
    end
    local directFile = safePeerField(node, "_fileName")
    if type(directFile) == "string" and directFile ~= "" then
      curJsonOwner = node
      curJsonName = directFile
    elseif ptrHex and type(jsonPtrMap[ptrHex]) == "table" then
      local je = jsonPtrMap[ptrHex]
      if je.box and not isNullNode(je.box.w) then
        curJsonOwner = je.box.w
        curJsonName = je.fileName
      end
    end
    local name = ""
    pcall(function()
      if type(node.getName) == "function" then
        name = tostring(node:getName() or "")
      end
    end)
    if rttiKind == "TouchGroup" and name ~= "" and name:find("%.") then
      curPanel = name
    end
    local inTopPanel = true
    if topPanel ~= nil then
      inTopPanel = (curPanel == topPanel) or (curLayer == "coinBarLayer") or (curLayer == "tipsLayer") or (curLayer == "alertLayer") or (curLayer == "guideLayer")
    end
    local kind, cbFn, senderUd = resolveNodeInteraction(node, ptrHex, name, rttiKind, touchEnabled, curJsonOwner)
    local shouldInclude = false
    if interactiveOnly then
      shouldInclude = (kind ~= nil) and (not topPanelOnly or inTopPanel)
    else
      shouldInclude = (not topPanelOnly or inTopPanel)
    end
    local nodeText = nativeText
    if nodeText == "" and kind ~= nil then
      nodeText = extractChildLabelText(node)
    end
    if not shouldInclude and nodeText ~= "" and vis and #labels < 60 and (not topPanelOnly or inTopPanel) then
      labels[#labels + 1] = { name = name, text = nodeText, panel = curPanel, json_ui = curJsonName }
    end
    if shouldInclude then
      local scopeName = curPanel or curLayer or "root"
      local shortScope = scopeName:match("([^%.]+)$") or scopeName
      local baseSel = shortScope .. "/" .. (curJsonName or "-") .. "/" .. (name ~= "" and name or (kind or "node"))
      local dupIdx = (selectorCounts[baseSel] or 0) + 1
      selectorCounts[baseSel] = dupIdx
      local selector = (dupIdx == 1) and baseSel or (baseSel .. "#" .. tostring(dupIdx))
      local rec = newHandleRecord({
        selector = selector,
        name = name,
        kind = kind or "node",
        cpp_type = rttiKind,
        layer = curLayer or "root",
        panel = curPanel,
        json_ui = curJsonName,
        text = nodeText,
        visible = vis,
        touch_enabled = touchEnabled and true or false,
        selected = (kind == "checkbox") and isSelected or nil,
        in_top_panel = inTopPanel,
        rect = getNodeWorldRect(node),
        _node = node,
        _sender = senderUd,
        _jsonOwner = curJsonOwner,
        _cbFn = cbFn
      })
      widgets[#widgets + 1] = rec
    end
    local children = getNodeChildrenList(node)
    for i = 1, #children do
      walk(children[i], depth + 1, vis, curLayer, curPanel, curJsonOwner, curJsonName)
    end
  end
  if scene and not isNullNode(scene) then
    walk(scene, 0, true, "root", nil, nil, nil)
  end
  return {
    cur_scene = curScene,
    is_tm = isTmActive(),
    top_panel = topPanel,
    open_panels = openPanels,
    widget_count = #widgets,
    widgets = widgets,
    labels = labels,
    in_flight_rpcs = countActiveInFlight()
  }
end
local function resolveTargetWidget(params)
  params = params or {}
  if type(params) == "number" then
    params = { id = params }
  elseif type(params) == "string" then
    params = { target = params }
  end
  if params.id and _handleMap[tonumber(params.id)] then
    local entry = _handleMap[tonumber(params.id)]
    if entry and entry.box and not isNullNode(entry.box.node) then
      return entry
    end
  end
  local tree = M.get_ui_tree({
    interactive_only = true,
    visible_only = (params.force ~= true),
    top_panel_only = (params.top_panel_only == true)
  })
  if params.id then
    local entry = _handleMap[tonumber(params.id)]
    if entry and entry.box and not isNullNode(entry.box.node) then
      return entry
    end
    return nil, "id_not_found"
  end
  local wantSel = params.selector or params.path
  local wantName = params.name or params.target
  local wantText = params.text
  local wantPanel = params.panel
  local wantJson = params.json_ui
  local wantIdx = tonumber(params.index) or 1
  local passes = wantPanel and { false } or { true, false }
  for _, requireTop in ipairs(passes) do
    local matchIdx = 0
    for _, w in ipairs(tree.widgets) do
      if (not requireTop) or w.in_top_panel then
        local okMatch = true
        if wantSel and w.selector ~= wantSel then
          okMatch = false
        end
        if okMatch and wantPanel and w.panel ~= wantPanel and (w.panel or ""):match("([^%.]+)$") ~= wantPanel then
          okMatch = false
        end
        if okMatch and wantJson and w.json_ui ~= wantJson then
          okMatch = false
        end
        if okMatch and wantName and w.name ~= wantName and w.selector ~= wantName then
          okMatch = false
        end
        if okMatch and wantText and w.text ~= wantText and (w.text or ""):find(wantText, 1, true) == nil then
          okMatch = false
        end
        if okMatch then
          matchIdx = matchIdx + 1
          if matchIdx == wantIdx then
            local entry = _handleMap[w.id]
            if entry and entry.box and not isNullNode(entry.box.node) then
              return entry
            end
          end
        end
      end
    end
  end
  return nil, "widget_not_found"
end
function M.click(params)
  params = params or {}
  ensureRuntimeHooks()
  local entry, errReason = resolveTargetWidget(params)
  if not entry or not entry.box or isNullNode(entry.box.node) then
    return { ok = false, error = errReason or "widget_not_found" }
  end
  local meta = entry.meta
  local node = entry.box.node
  local sender = (not isNullNode(entry.box.sender)) and entry.box.sender or node
  local cbFn = entry.cb
  if params.force ~= true then
    if not isAncestryVisible(node) then
      return { ok = false, error = "widget_not_visible", widget = meta }
    end
    if not meta.touch_enabled and meta.kind ~= "list_cell" then
      return { ok = false, error = "widget_touch_disabled", widget = meta }
    end
  end
  local actionErr = nil
  local okExec = xpcall(function()
    if meta.kind == "checkbox" then
      local _, _, _, _, _, curSel = inspectNodeNative(node)
      local nextSel = not curSel
      if params.selected ~= nil then
        nextSel = params.selected and true or false
      end
      local setCbFn = rawget(_G, "__GCLIENT_SET_CHECKBOX__")
      if type(setCbFn) == "function" then
        setCbFn(node, nextSel)
      elseif type(sender.setSelectedState) == "function" then
        sender:setSelectedState(nextSel)
      end
      if type(cbFn) == "function" then
        local evCode = nextSel and (CHECKBOX_STATE_EVENT_SELECTED or 0) or (CHECKBOX_STATE_EVENT_UNSELECTED or 1)
        cbFn(sender, evCode)
      end
    elseif meta.kind == "list_cell" then
      if type(sender.cellSelectedBySelf) == "function" then
        sender:cellSelectedBySelf()
      elseif type(cbFn) == "function" then
        cbFn()
      end
    elseif meta.kind == "menu_item" then
      if type(sender.activate) == "function" then
        sender:activate()
      end
    else
      if type(cbFn) == "function" then
        cbFn(sender, TOUCH_EVENT_BEGAN or 0)
        if not isNullNode(sender) then
          cbFn(sender, TOUCH_EVENT_ENDED or 2)
        end
      else
        error("no_bound_touch_callback")
      end
    end
  end, function(e)
    actionErr = tostring(e)
    recordLuaError("synthetic_click", tostring(meta.selector) .. ": " .. tostring(e), debug.traceback(tostring(e), 2))
  end)
  if not okExec then
    return { ok = false, error = actionErr or "click_exception", widget = meta }
  end
  return { ok = true, clicked = meta, cur_scene = getCurSceneName() }
end
function M.input_text(params)
  params = params or {}
  ensureRuntimeHooks()
  local text = tostring(params.value or params.text_value or "")
  local entry, errReason = resolveTargetWidget({
    id = params.id,
    selector = params.selector or params.path,
    name = params.name or params.target,
    panel = params.panel,
    force = params.force
  })
  if not entry or not entry.box or isNullNode(entry.box.node) then
    return { ok = false, error = errReason or "input_not_found" }
  end
  local meta = entry.meta
  local node = entry.box.node
  local sender = (not isNullNode(entry.box.sender)) and entry.box.sender or node
  local okExec, errMsg = pcall(function()
    local setTxtFn = rawget(_G, "__GCLIENT_SET_TEXT__")
    if type(setTxtFn) == "function" then
      setTxtFn(node, text)
    elseif type(sender.setText) == "function" then
      sender:setText(text)
    elseif type(sender.setString) == "function" then
      sender:setString(text)
    end
    local ecb = _editCbs[sender] or entry.cb
    if type(ecb) == "function" and meta.kind == "text_input" then
      pcall(ecb, "changed", sender)
      pcall(ecb, "ended", sender)
      pcall(ecb, "return", sender)
    end
  end)
  if not okExec then
    recordLuaError("input_text", errMsg)
    return { ok = false, error = tostring(errMsg), widget = meta }
  end
  return { ok = true, widget = meta, value = text }
end
function M.list_panels(params)
  params = params or {}
  ensureRuntimeHooks()
  pcall(function()
    if g and g.moduleManager and type(g.moduleManager.initData) == "function" then
      g.moduleManager.initData()
    end
  end)
  local mmap = (g and g.moduleManager and g.moduleManager.moduleMap) or {}
  local tmMmap = {}
  if isTmActive() then
    pcall(function()
      local okM, mmp = pcall(require, "game.game_TM.manager_TM.ModuleManagerProxy")
      if okM and type(mmp) == "table" then
        local inst = rawget(mmp, "_ins")
        if inst and type(inst._moduleMap) == "table" then
          tmMmap = inst._moduleMap
        end
      end
    end)
  end
  local openSceneFn = g and g.moduleManager and g.moduleManager.openScene or nil
  local function iterConstPairs(tbl)
    local out = {}
    if type(tbl) ~= "table" then
      return out
    end
    for k, v in pairs(tbl) do
      if type(k) == "string" and type(v) == "string" and k ~= "_NAME" and k ~= "_PACKAGE" then
        out[k] = v
      end
    end
    local mt = getmetatable(tbl)
    local cs = mt and (rawget(mt, "__const_store") or (type(mt.__index) == "table" and mt.__index)) or nil
    if type(cs) == "table" then
      for k, v in pairs(cs) do
        if type(k) == "string" and type(v) == "string" and k ~= "_NAME" and k ~= "_PACKAGE" then
          out[k] = v
        end
      end
    end
    return out
  end
  local function dumpConstTable(tbl, isTm)
    local arr = {}
    local kv = iterConstPairs(tbl)
    for key, modPath in pairs(kv) do
      if type(key) == "string" and type(modPath) == "string" and ((not isTm) or modPath:find("game_TM", 1, true) ~= nil) then
        local cfg = isTm and (tmMmap[modPath] or mmap[modPath]) or mmap[modPath]
        local swNode = type(cfg) == "table" and cfg.switchNode or nil
        local swOpen = true
        if swNode ~= nil and g and g.mainData and g.mainData.openSwitchData and type(g.mainData.openSwitchData.isAlreadyOpen) == "function" then
          local okSw, resSw = pcall(g.mainData.openSwitchData.isAlreadyOpen, g.mainData.openSwitchData, swNode)
          if okSw then
            swOpen = resSw and true or false
          end
        end
        arr[#arr + 1] = {
          key = key,
          module = modPath,
          registered = (cfg ~= nil) or isTm,
          is_scene = (type(cfg) == "table" and cfg.openMode == openSceneFn) or false,
          is_full_screen = (type(cfg) == "table" and cfg.isFullScreen == true) or false,
          switch_node = swNode,
          switch_open = swOpen
        }
      end
    end
    table.sort(arr, function(a, b)
      return a.key < b.key
    end)
    return arr
  end
  local pnc = (g and g.panelNameConst) or nil
  if not pnc then
    local okP, m = pcall(require, "game.consts.PanelNameConst")
    if okP then
      pnc = m
    end
  end
  local pncTm = (g and g.panelNameConst_TM) or nil
  if not pncTm and isTmActive() then
    local okPT, mT = pcall(require, "game.game_TM.consts_TM.PanelNameConst")
    if okPT then
      pncTm = mT
    end
  end
  return { panels = dumpConstTable(pnc, false), tm_panels = dumpConstTable(pncTm, true) }
end
function M.open_panel(params)
  params = params or {}
  ensureRuntimeHooks()
  local target = tostring(params.panel or params.name or "")
  if target == "" then
    return { ok = false, error = "missing_panel_name" }
  end
  local useTm = (params.tm == true) or (params.tm == nil and isTmActive())
  local resolved = target
  if useTm then
    if g and type(g.panelNameConst_TM) == "table" and g.panelNameConst_TM[target] then
      resolved = g.panelNameConst_TM[target]
    elseif g and type(g.sceneNameConst_TM) == "table" and g.sceneNameConst_TM[target] then
      resolved = g.sceneNameConst_TM[target]
    end
  elseif g and type(g.panelNameConst) == "table" and g.panelNameConst[target] then
    resolved = g.panelNameConst[target]
  elseif useTm and g and type(g.sceneNameConst_TM) == "table" and g.sceneNameConst_TM[target] then
    resolved = g.sceneNameConst_TM[target]
  elseif g and type(g.sceneNameConst) == "table" and g.sceneNameConst[target] then
    resolved = g.sceneNameConst[target]
  end
  local unlockSwitch = (params.unlock_switch == true)
  local mmc = g and g.moduleManager and g.moduleManager.moduleManagerController or nil
  local origCheckSwitch = mmc and mmc.checkSwitchNode or nil
  if unlockSwitch and mmc and origCheckSwitch then
    mmc.checkSwitchNode = function()
      return true
    end
  end
  local openOk = false
  local openRet = nil
  local openErr = nil
  openOk = xpcall(function()
    if useTm then
      local okCtx, TMContext = pcall(require, "core.TMContext")
      if okCtx and TMContext and type(TMContext.enter) == "function" then
        TMContext.enter()
      end
    end
    openRet = g.moduleManager.open(resolved, params.arg1, params.arg2, params.arg3)
  end, function(e)
    openErr = tostring(e)
    recordLuaError("open_panel", resolved .. ": " .. tostring(e), debug.traceback(tostring(e), 2))
  end)
  if unlockSwitch and mmc and origCheckSwitch then
    mmc.checkSwitchNode = origCheckSwitch
  end
  if not openOk then
    return { ok = false, panel = resolved, error = openErr or "open_exception" }
  end
  return { ok = (openRet ~= false), panel = resolved, cur_scene = getCurSceneName() }
end
function M.close_top_panel()
  ensureRuntimeHooks()
  local _, openPanels, topPanel = collectOpenPanelsInfo()
  if topPanel then
    local ok, err = pcall(g.moduleManager.close, topPanel)
    return {
      ok = ok,
      closed = topPanel,
      error = (not ok) and tostring(err) or nil,
      remaining = #openPanels - 1
    }
  end
  return { ok = true, closed = nil, remaining = 0 }
end
local function restoreMainLayersVisible()
  pcall(function()
    if g and g.layerManager then
      for _, ln in ipairs({ "sceneLayer", "sceneIconLayer", "coinBarLayer" }) do
        local lnode = g.layerManager[ln]
        if lnode and not isNullNode(lnode) and type(lnode.setVisible) == "function" then
          lnode:setVisible(true)
        end
      end
    end
  end)
end
function M.close_all_panels()
  ensureRuntimeHooks()
  for _ = 1, 4 do
    local _, openPanels = collectOpenPanelsInfo()
    if #openPanels == 0 then
      break
    end
    for i = 1, #openPanels do
      local pname = openPanels[i].name
      if pname and pname ~= "" then
        pcall(function()
          if g and g.moduleManager and type(g.moduleManager.close) == "function" then
            g.moduleManager.close(pname)
          end
        end)
      end
    end
  end
  pcall(function()
    if g and g.tipsManager and type(g.tipsManager.closeAllTips) == "function" then
      g.tipsManager:closeAllTips()
    elseif g and g.layerManager and g.layerManager.tipsLayer and not isNullNode(g.layerManager.tipsLayer) then
      g.layerManager.tipsLayer:removeAllChildrenWithCleanup(true)
    end
    if g and g.alertManager and type(g.alertManager.closeAllAlert) == "function" then
      g.alertManager:closeAllAlert()
    end
    if g and g.loadingManager then
      if g.loadingManager.hideSwitchLoading then
        pcall(g.loadingManager.hideSwitchLoading, g.loadingManager)
      end
      if g.loadingManager.hideDataLoading then
        pcall(g.loadingManager.hideDataLoading, g.loadingManager)
      end
    end
  end)
  restoreMainLayersVisible()
  return { ok = true, cur_scene = getCurSceneName() }
end
function M.ensure_main_scene(params)
  params = params or {}
  ensureRuntimeHooks()
  local wantTm = (params.tm == true)
  M.close_all_panels()
  local cur = getCurSceneName()
  if wantTm then
    if not cur:find("MainScene") or not cur:find("_TM") then
      pcall(function()
        if isTmActive() and g and g.sceneNameConst_TM and g.sceneNameConst_TM.mainScene then
          g.moduleManager.open(g.sceneNameConst_TM.mainScene, nil, true)
        else
          local EnTM = require("game.game_TM.TM.EnTimeMachineProxy")
          EnTM:ins():openTMMainScene()
        end
      end)
    end
  else
    if cur:find("_TM") then
      pcall(function()
        local TMContext = require("core.TMContext")
        if TMContext and type(TMContext.exit) == "function" then
          TMContext.exit()
        end
      end)
    end
    if cur ~= "game.modules.main.MainScene" then
      pcall(function()
        if g and g.moduleManager and g.sceneNameConst and g.sceneNameConst.mainScene then
          g.moduleManager.open(g.sceneNameConst.mainScene, nil, true)
        end
      end)
    end
  end
  restoreMainLayersVisible()
  return { ok = true, cur_scene = getCurSceneName(), is_tm = isTmActive() }
end
function M.gm(params)
  params = params or {}
  ensureRuntimeHooks()
  if not (g and g.network and type(g.network.sendMsg) == "function") then
    return { ok = false, error = "network_not_ready" }
  end
  local cmds = {}
  if type(params.cmds) == "table" then
    for i = 1, #params.cmds do
      cmds[#cmds + 1] = tostring(params.cmds[i])
    end
  elseif type(params.cmd) == "string" and params.cmd ~= "" then
    cmds[#cmds + 1] = params.cmd
  end
  if #cmds == 0 then
    return { ok = false, error = "missing_gm_cmd" }
  end
  for i = 1, #cmds do
    local c = cmds[i]
    g.network:sendMsg("chat.sendWorld", function() end, { c, 1, 0 })
  end
  return { ok = true, sent = #cmds }
end
function M.get_state()
  ensureRuntimeHooks()
  local _, openPanels, topPanel = collectOpenPanelsInfo()
  local visAudit = M.audit_visuals({ top_panel_only = false })
  local ud = (g and g.mainData and g.mainData.userdata) or nil
  local cppTurbo, cppHidden, cppNoRender = getCppTurboCaps()
  return {
    boot_stage = tostring((g and g.bootStage) or "unknown"),
    cur_scene = getCurSceneName(),
    is_tm = isTmActive(),
    top_panel = topPanel,
    open_panels = openPanels,
    in_flight_rpcs = countActiveInFlight(),
    uid = ud and tonumber(ud.uid) or 0,
    uname = ud and tostring(ud.uname or "") or "",
    level = ud and tonumber(ud.level) or 0,
    vip = ud and tonumber(ud.vip) or 0,
    gold = ud and tonumber(ud.gold) or 0,
    copper = ud and tonumber(ud.copper) or 0,
    rpc_count = #_rpcLog,
    rpc_error_count = #_rpcErrors,
    lua_error_count = #_luaErrors,
    visual_error_count = #(visAudit.visual_errors or {}),
    asset_error_count = #(visAudit.asset_load_errors or {}),
    toast_count = #_toasts,
    turbo = {
      enabled = _turboMode,
      time_scale = _turboTimeScale,
      skip_animations = _turboSkipAnimations,
      skip_battles = _turboSkipBattles,
      suppress_toasts = _turboSuppressToasts,
      cpp_turbo_test = cppTurbo,
      cpp_hidden_window = cppHidden,
      cpp_no_render = cppNoRender
    }
  }
end
function M.audit_visuals(params)
  params = params or {}
  local _, openPanels, topPanel, topPanelNode = collectOpenPanelsInfo()
  local rootNode = nil
  if params.top_panel_only and topPanelNode and not isNullNode(topPanelNode) then
    rootNode = topPanelNode
  end
  local sinceAssetSeq = tonumber(params.since_asset_seq) or 0
  local auditFn = rawget(_G, "__GCLIENT_AUDIT_VISUALS__")
  local visualErrs = {}
  local assetErrs = {}
  if type(auditFn) == "function" then
    local okA, vList, aList, latestSeq = pcall(auditFn, rootNode, sinceAssetSeq)
    if okA then
      if type(vList) == "table" then
        visualErrs = vList
      end
      if type(aList) == "table" then
        assetErrs = aList
      end
      if type(latestSeq) == "number" and latestSeq > _assetErrSeq then
        _assetErrSeq = latestSeq
      end
    end
  end
  return {
    cur_scene = getCurSceneName(),
    top_panel = topPanel,
    open_panels = openPanels,
    visual_error_count = #visualErrs,
    asset_error_count = #assetErrs,
    visual_errors = visualErrs,
    asset_load_errors = assetErrs
  }
end
function M.get_telemetry(params)
  params = params or {}
  local sinceRpc = tonumber(params.since_rpc_seq) or 0
  local sinceErr = tonumber(params.since_err_seq) or 0
  local sinceToast = tonumber(params.since_toast_seq) or 0
  local sincePanel = tonumber(params.since_panel_seq) or 0
  local function sliceSince(buf, minSeq)
    local out = {}
    for i = 1, #buf do
      if (tonumber(buf[i].seq) or 0) > minSeq then
        out[#out + 1] = buf[i]
      end
    end
    return out
  end
  return {
    rpc_seq = _rpcSeq,
    err_seq = _errSeq,
    toast_seq = _toastSeq,
    panel_seq = _panelSeq,
    in_flight_rpcs = countActiveInFlight(),
    rpcs = sliceSince(_rpcLog, sinceRpc),
    rpc_errors = sliceSince(_rpcErrors, sinceRpc),
    lua_errors = sliceSince(_luaErrors, sinceErr),
    toasts = sliceSince(_toasts, sinceToast),
    panels_changed = sliceSince(_panelEvents, sincePanel)
  }
end
function M.clear_telemetry()
  _rpcLog = {}
  _rpcErrors = {}
  _luaErrors = {}
  _toasts = {}
  _panelEvents = {}
  local clearVis = rawget(_G, "__GCLIENT_CLEAR_VISUAL_ERRORS__")
  if type(clearVis) == "function" then
    pcall(clearVis)
  end
  return { ok = true }
end
local _asyncJobs = {}
local function snapshotBaseline()
  M.audit_visuals({ top_panel_only = false, since_asset_seq = _assetErrSeq })
  return {
    rpcSeq = _rpcSeq,
    errSeq = _errSeq,
    toastSeq = _toastSeq,
    panelSeq = _panelSeq,
    assetSeq = _assetErrSeq,
    frame = _frameCounter,
    startSec = nowSec()
  }
end
local function buildSettleResult(baseResult, baseline, timedOut)
  local delta = M.get_telemetry({
    since_rpc_seq = baseline.rpcSeq,
    since_err_seq = baseline.errSeq,
    since_toast_seq = baseline.toastSeq,
    since_panel_seq = baseline.panelSeq
  })
  local _, openPanels, topPanel = collectOpenPanelsInfo()
  local vis = M.audit_visuals({ top_panel_only = (topPanel ~= nil), since_asset_seq = baseline.assetSeq or 0 })
  local res = baseResult or { ok = true }
  res.settled = not timedOut
  res.frames_waited = _frameCounter - baseline.frame
  res.elapsed_ms = math.max(0, math.floor((nowSec() - baseline.startSec) * 1000 + 0.5))
  res.rpcs = delta.rpcs
  res.rpc_errors = delta.rpc_errors
  res.lua_errors = delta.lua_errors
  res.visual_errors = vis.visual_errors
  res.asset_load_errors = vis.asset_load_errors
  res.toasts = delta.toasts
  res.panels_changed = delta.panels_changed
  res.cur_scene = getCurSceneName()
  res.top_panel = topPanel
  res.open_panels = openPanels
  return res
end
local function enqueueSettleJob(connId, reqId, baseResult, baseline, opts)
  opts = opts or {}
  _asyncJobs[#_asyncJobs + 1] = {
    kind = "settle",
    connId = connId,
    reqId = reqId,
    baseResult = baseResult,
    baseline = baseline,
    minFrames = tonumber(opts.min_frames) or 3,
    quietFramesNeeded = tonumber(opts.quiet_frames) or 2,
    quietFramesSeen = 0,
    timeoutSec = (tonumber(opts.timeout_ms) or 5000) / 1000.0
  }
end
local function enqueueLoginJob(connId, reqId, opts)
  opts = opts or {}
  _asyncJobs[#_asyncJobs + 1] = {
    kind = "login",
    connId = connId,
    reqId = reqId,
    uname = tostring(opts.uname or "AutoTester"),
    sex = tonumber(opts.sex) or 1,
    timeoutSec = (tonumber(opts.timeout_ms) or 25000) / 1000.0,
    startSec = nowSec(),
    loginTriggered = false,
    createTriggered = false,
    settleTicks = 0,
    baseline = snapshotBaseline()
  }
end
local function enqueueEnterTmJob(connId, reqId, opts)
  opts = opts or {}
  _asyncJobs[#_asyncJobs + 1] = {
    kind = "enter_tm",
    connId = connId,
    reqId = reqId,
    timeoutSec = (tonumber(opts.timeout_ms) or 15000) / 1000.0,
    startSec = nowSec(),
    triggeredOpen = false,
    triggeredCreate = false,
    settleTicks = 0,
    baseline = snapshotBaseline()
  }
end
local function pollAsyncJobs()
  _frameCounter = _frameCounter + 1
  ensureRuntimeHooks()
  refreshTurboHooksIfActive()
  if #_asyncJobs == 0 then
    return nil
  end
  local completed = {}
  local remaining = {}
  local tNow = nowSec()
  for i = 1, #_asyncJobs do
    local job = _asyncJobs[i]
    if job.kind == "settle" then
      local framesElapsed = _frameCounter - job.baseline.frame
      local inFlight = countActiveInFlight()
      if inFlight == 0 then
        job.quietFramesSeen = job.quietFramesSeen + 1
      else
        job.quietFramesSeen = 0
      end
      local timedOut = (tNow - job.baseline.startSec) >= job.timeoutSec
      if (framesElapsed >= job.minFrames and job.quietFramesSeen >= job.quietFramesNeeded) or timedOut then
        local payload = buildSettleResult(job.baseResult, job.baseline, timedOut)
        completed[#completed + 1] = {
          conn_id = job.connId,
          json = jsonEncode({ id = job.reqId, ok = payload.ok ~= false, result = sanitizeForJson(payload) })
        }
      else
        remaining[#remaining + 1] = job
      end
    elseif job.kind == "login" then
      local curScene = getCurSceneName()
      local ud = g and g.mainData and g.mainData.userdata or nil
      local hasUser = ud and type(ud.uname) == "string" and ud.uname ~= "" and (tonumber(ud.uid) or 0) > 0
      local elapsed = tNow - job.startSec
      if hasUser and (curScene:find("MainScene") or curScene:find("mainScene")) then
        if countActiveInFlight() == 0 then
          job.settleTicks = job.settleTicks + 1
        else
          job.settleTicks = 0
        end
        local loginNeedTicks = _turboMode and 1 or 4
        if job.settleTicks >= loginNeedTicks then
          local res = buildSettleResult({
            ok = true,
            uid = tonumber(ud.uid) or 0,
            uname = tostring(ud.uname),
            level = tonumber(ud.level) or 1,
            vip = tonumber(ud.vip) or 0
          }, job.baseline, false)
          completed[#completed + 1] = {
            conn_id = job.connId,
            json = jsonEncode({ id = job.reqId, ok = true, result = sanitizeForJson(res) })
          }
        else
          remaining[#remaining + 1] = job
        end
      elseif elapsed >= job.timeoutSec then
        local res = buildSettleResult({ ok = false, error = "login_timeout", cur_scene = curScene }, job.baseline, true)
        completed[#completed + 1] = {
          conn_id = job.connId,
          json = jsonEncode({ id = job.reqId, ok = false, error = "login_timeout", result = sanitizeForJson(res) })
        }
      else
        local loginReadySec = _turboMode and 0.05 or 0.3
        if (not job.createTriggered) and (_sawGetRandomName or curScene:find("CreateUser") or curScene:find("createUser")) then
          job.createTriggered = true
          pcall(function()
            local CreateUserProxy = require("game.modules.createUser.CreateUserProxy")
            local LoginProxy = require("game.modules.login.LoginProxy")
            CreateUserProxy:ins():createUser(job.sex, job.uname, function()
              LoginProxy:getUserBeforLogin()
            end)
          end)
        elseif (not job.loginTriggered) and (curScene:find("LoginServerScene") or curScene:find("loginServerScene")) and elapsed >= loginReadySec then
          pcall(function()
            local LoginProxy = require("game.modules.login.LoginProxy")
            local srv = (LoginProxy.getLastServer and LoginProxy:getLastServer()) or (g and g.server)
            if srv and srv.host then
              job.loginTriggered = true
              g.server = srv
              LoginProxy:login()
            end
          end)
        end
        remaining[#remaining + 1] = job
      end
    elseif job.kind == "enter_tm" then
      local curScene = getCurSceneName()
      local elapsed = tNow - job.startSec
      if curScene:find("_TM") and (curScene:find("MainScene") or curScene:find("mainScene")) then
        if countActiveInFlight() == 0 then
          job.settleTicks = job.settleTicks + 1
        else
          job.settleTicks = 0
        end
        local tmNeedTicks = _turboMode and 1 or 4
        if job.settleTicks >= tmNeedTicks then
          local res = buildSettleResult({ ok = true, is_tm = true }, job.baseline, false)
          completed[#completed + 1] = {
            conn_id = job.connId,
            json = jsonEncode({ id = job.reqId, ok = true, result = sanitizeForJson(res) })
          }
        else
          remaining[#remaining + 1] = job
        end
      elseif elapsed >= job.timeoutSec then
        if not curScene:find("_TM") then
          pcall(function()
            require("core.TMContext").exit()
          end)
        end
        local res = buildSettleResult({ ok = false, error = "enter_tm_timeout", cur_scene = curScene }, job.baseline, true)
        completed[#completed + 1] = {
          conn_id = job.connId,
          json = jsonEncode({ id = job.reqId, ok = false, error = "enter_tm_timeout", result = sanitizeForJson(res) })
        }
      else
        if not job.triggeredOpen then
          job.triggeredOpen = true
          M.ensure_main_scene({ tm = false })
          pcall(function()
            local EnTM = require("game.game_TM.TM.EnTimeMachineProxy")
            EnTM:ins():openTMMainScene()
          end)
        elseif (not job.triggeredCreate) and (curScene:find("selectHero") or curScene:find("SelectHero") or (elapsed >= 3.5 and not curScene:find("_TM"))) then
          job.triggeredCreate = true
          pcall(function()
            local TMContext = require("core.TMContext")
            local SelectHeroProxy = require("game.game_TM.modules_TM.selectHero.SelectHeroProxy")
            local EnTM = require("game.game_TM.TM.EnTimeMachineProxy")
            local row = g.festivalManager:getDb(g.festivalConst.ACTIVITY_TIME_MACHINE):getRowById(1)
            local htid = (row and row["Choose_hero"] and row["Choose_hero"][1]) or 101
            SelectHeroProxy:ins():createUser(htid, function()
              TMContext.exit()
              EnTM:ins():openTMMainScene()
            end)
          end)
        end
        remaining[#remaining + 1] = job
      end
    end
  end
  _asyncJobs = remaining
  if #completed == 0 then
    return nil
  end
  return completed
end
local function dispatchRpc(reqJson, connId)
  ensureRuntimeHooks()
  local req = jsonDecode(reqJson)
  if type(req) ~= "table" then
    return jsonEncode({ id = nil, ok = false, error = "invalid_json" })
  end
  local reqId = req.id
  local method = tostring(req.method or "")
  local params = type(req.params) == "table" and req.params or {}
  if method == "ping" or method == "get_state" then
    return jsonEncode({ id = reqId, ok = true, result = sanitizeForJson(M.get_state()) })
  elseif method == "list_panels" then
    return jsonEncode({ id = reqId, ok = true, result = sanitizeForJson(M.list_panels(params)) })
  elseif method == "get_ui_tree" or method == "tree" then
    return jsonEncode({ id = reqId, ok = true, result = sanitizeForJson(M.get_ui_tree(params)) })
  elseif method == "click" then
    local res = M.click(params)
    return jsonEncode({ id = reqId, ok = res.ok ~= false, error = res.error, result = sanitizeForJson(res) })
  elseif method == "click_and_settle" then
    local baseline = snapshotBaseline()
    local res = M.click(params)
    if res.ok == false then
      return jsonEncode({ id = reqId, ok = false, error = res.error, result = sanitizeForJson(res) })
    end
    enqueueSettleJob(connId, reqId, res, baseline, params)
    return nil
  elseif method == "input_text" then
    local res = M.input_text(params)
    return jsonEncode({ id = reqId, ok = res.ok ~= false, error = res.error, result = sanitizeForJson(res) })
  elseif method == "open_panel" then
    local res = M.open_panel(params)
    return jsonEncode({ id = reqId, ok = res.ok ~= false, error = res.error, result = sanitizeForJson(res) })
  elseif method == "open_and_settle" then
    local baseline = snapshotBaseline()
    local res = M.open_panel(params)
    if res.ok == false then
      local settledRes = buildSettleResult(res, baseline, false)
      return jsonEncode({ id = reqId, ok = false, error = res.error, result = sanitizeForJson(settledRes) })
    end
    enqueueSettleJob(connId, reqId, res, baseline, params)
    return nil
  elseif method == "close_top_panel" then
    return jsonEncode({ id = reqId, ok = true, result = sanitizeForJson(M.close_top_panel()) })
  elseif method == "close_all_panels" then
    return jsonEncode({ id = reqId, ok = true, result = sanitizeForJson(M.close_all_panels()) })
  elseif method == "ensure_main_scene" then
    local baseline = snapshotBaseline()
    local res = M.ensure_main_scene(params)
    local mf = _turboMode and 1 or 2
    local qf = _turboMode and 1 or 2
    enqueueSettleJob(connId, reqId, res, baseline, { min_frames = mf, quiet_frames = qf, timeout_ms = 3000 })
    return nil
  elseif method == "gm" then
    local res = M.gm(params)
    return jsonEncode({ id = reqId, ok = res.ok ~= false, error = res.error, result = sanitizeForJson(res) })
  elseif method == "gm_and_settle" then
    local baseline = snapshotBaseline()
    local res = M.gm(params)
    if res.ok == false then
      return jsonEncode({ id = reqId, ok = false, error = res.error, result = sanitizeForJson(res) })
    end
    enqueueSettleJob(connId, reqId, res, baseline, params)
    return nil
  elseif method == "wait_settle" then
    local baseline = snapshotBaseline()
    enqueueSettleJob(connId, reqId, { ok = true }, baseline, params)
    return nil
  elseif method == "login_and_enter" then
    enqueueLoginJob(connId, reqId, params)
    return nil
  elseif method == "enter_tm" then
    enqueueEnterTmJob(connId, reqId, params)
    return nil
  elseif method == "exit_tm" then
    local baseline = snapshotBaseline()
    local res = M.ensure_main_scene({ tm = false })
    enqueueSettleJob(connId, reqId, res, baseline, params)
    return nil
  elseif method == "audit_visuals" then
    return jsonEncode({ id = reqId, ok = true, result = sanitizeForJson(M.audit_visuals(params)) })
  elseif method == "get_telemetry" then
    return jsonEncode({ id = reqId, ok = true, result = sanitizeForJson(M.get_telemetry(params)) })
  elseif method == "clear_telemetry" then
    return jsonEncode({ id = reqId, ok = true, result = sanitizeForJson(M.clear_telemetry()) })
  elseif method == "set_turbo_mode" then
    local res = M.set_turbo_mode(params)
    return jsonEncode({ id = reqId, ok = res.ok ~= false, result = sanitizeForJson(res) })
  elseif method == "set_time_scale" then
    local scale = tonumber(params.scale) or 1.0
    local okS = applyTimeScale(scale)
    return jsonEncode({ id = reqId, ok = okS, result = { scale = scale } })
  elseif method == "screenshot" then
    local path = tostring(params.path or "devtools_shot.png")
    local fn = rawget(_G, "__GCLIENT_CAPTURE_SCREENSHOT__")
    local okCap = false
    if type(fn) == "function" then
      okCap = fn(path) and true or false
    end
    return jsonEncode({ id = reqId, ok = okCap, result = { path = path } })
  elseif method == "eval_lua" then
    local code = tostring(params.code or "")
    local chunk, loadErr = (loadstring or load)(code, "@devtools_eval")
    if not chunk then
      return jsonEncode({ id = reqId, ok = false, error = tostring(loadErr) })
    end
    local okRun, runRes = xpcall(chunk, function(e)
      return debug.traceback(tostring(e), 2)
    end)
    if not okRun then
      return jsonEncode({ id = reqId, ok = false, error = tostring(runRes) })
    end
    return jsonEncode({ id = reqId, ok = true, result = sanitizeForJson(runRes) })
  elseif method == "quit" then
    local exitCode = tonumber(params.code) or 0
    local fn = rawget(_G, "__GCLIENT_REQUEST_QUIT__")
    if type(fn) == "function" then
      fn(exitCode)
    end
    return jsonEncode({ id = reqId, ok = true, result = { quitting = true } })
  end
  return jsonEncode({ id = reqId, ok = false, error = "unknown_method:" .. method })
end
rawset(_G, "__KESTREL_UI_AUTOTEST_SINGLETON__", M)
rawset(_G, "__KESTREL_UI_AUTOTEST_DISPATCH__", dispatchRpc)
rawset(_G, "__KESTREL_UI_AUTOTEST_POLL_ASYNC__", pollAsyncJobs)
rawset(_G, "uiAutoTest", M)
if type(g) == "table" then
  g.uiAutoTest = M
end
if type(package) == "table" and type(package.loaded) == "table" then
  package.loaded["core.ui_autotest"] = M
  package.loaded["core/ui_autotest"] = M
  package.loaded["scripts/core/ui_autotest"] = M
end
return M
