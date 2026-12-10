#include "bindings/NetworkResilienceHook.h"

extern "C" {
#include "lauxlib.h"
#include "lua.h"
}

#include <string>

namespace gclient::bindings {
namespace gclient::bindings {

const char* const* GetNetworkResilienceExtraChunks(size_t& outCount) noexcept;

void InstallNetworkResilienceHookImpl(lua_State* L) {
    if (L == nullptr) return;

    
    static const char* const kLuaChunks[] = {
        R"LUA(
do
  if type(_G.__gclient_apply_net_resilience_sweep) == "function" then
    _G.__gclient_apply_net_resilience_sweep()
    return
  end

  local _unpack = unpack or table.unpack
  local function _weakMap() return setmetatable({}, { __mode = "k" }) end
  local _rawPushFns, _bdStates = _weakMap(), _weakMap()

  local function _patchMethodOnce(tbl, key, memo, makeWrapped)
    if type(tbl) ~= "table" then return end
    local cur = rawget(tbl, key)
    if type(cur) == "function" and memo[cur] then return end
    local wrapped = makeWrapped(cur)
    memo[wrapped] = cur or true
    tbl[key] = wrapped
  end

  local function _formatTraceback(errObj, level)
    local msg = tostring(errObj)
    if type(debug) == "table" and type(debug.traceback) == "function" and not string.find(msg, "stack traceback:", 1, true) then
      local ok, tb = pcall(debug.traceback, msg, level or 2)
      if ok and type(tb) == "string" and #tb > 0 then return tb end
    end
    return msg
  end

  local function _emitCCLuaLog(text)
    local full = "[NetResilience] " .. tostring(text)
    local fn = _G.CCLuaLog or _G.__GCLIENT_LOG_ERR__ or _G.release_print or _G.print
    if type(fn) == "function" then pcall(fn, full) end
  end

  local function _tbHandler(errObj)
    local full = _formatTraceback(errObj, 2)
    _emitCCLuaLog(full)
    return full
  end

  local function _isNodeDisposed(node)
    if node == nil then return true end
    local tp = type(node)
    if tp == "table" then return rawget(node, "_isDisposed") == true end
    if tp ~= "userdata" then return false end
    if getmetatable(node) == nil then return true end
    if tolua and type(tolua.isnull) == "function" then
      local ok, res = pcall(tolua.isnull, node)
      if ok and res then return true end
    end
    return false
  end

  local function _isUnderMainLoading(lm)
    return type(lm) == "table" and lm._mainLoading ~= nil and not _isNodeDisposed(lm._mainLoading)
  end

  local function _clearDataLoadingIfEmpty(lm, km)
    if (lm._dataLoadingShowCount or 0) < 0 then lm._dataLoadingShowCount = 0 end
    if (lm._dataLoadingShowCount or 0) <= 0 then
      local hasKey = false
      if type(lm._checkHasLoadingKey) == "function" then
        local okK, resK = pcall(lm._checkHasLoadingKey, lm)
        hasKey = (okK and resK == true)
      elseif type(km) == "table" then
        for _, v in pairs(km) do
          if type(v) == "number" and v > 0 then hasKey = true; break end
        end
      end
      if not hasKey and lm._curLoadingType == (lm.DATA_LOADING_TYPE or 1) and type(lm._forceClearDataLoading) == "function" then
        pcall(lm._forceClearDataLoading, lm)
      end
    end
  end

)LUA",
        R"LUA(  local function _hideIdleLoadingOverlays()
    for _, lmKey in ipairs({ "loadingManager", "loadingManager_TM" }) do
      local lm = g and g[lmKey]
      if type(lm) == "table" and not _isUnderMainLoading(lm) then
        if type(lm.hideSwitchLoading) == "function" then xpcall(function() lm:hideSwitchLoading() end, _tbHandler) end
        if lm._curLoadingType == (lm.DATA_LOADING_TYPE or 1) then
          local hasKey = false
          if type(lm._checkHasLoadingKey) == "function" then
            local okK, resK = pcall(lm._checkHasLoadingKey, lm)
            hasKey = (okK and resK == true)
          end
          if not hasKey and type(lm._forceClearDataLoading) == "function" then
            xpcall(function() lm:_forceClearDataLoading() end, _tbHandler)
          elseif type(lm.hideDataLoading) == "function" then
            xpcall(function() lm:hideDataLoading() end, _tbHandler)
          end
        end
      end
    end
  end

  local function _safeHideDataLoadingKey(key)
    if key == nil then return end
    local lm = g and g.loadingManager
    if type(lm) ~= "table" then return end
    if type(lm.hideDataLoading) == "function" then xpcall(function() lm:hideDataLoading(key) end, _tbHandler) end
    if type(lm._dataLoadingKeyMap) == "table" and lm._dataLoadingKeyMap[key] ~= nil then
      if type(lm._delLoadingKey) == "function" then pcall(lm._delLoadingKey, lm, key)
      else lm._dataLoadingKeyMap[key] = nil end
      _clearDataLoadingIfEmpty(lm, nil)
    end
  end
)LUA",
        R"LUA(
  local function _reconcileLoadingKeys(netSelf, clearSelfPendingToo)
    local lm = g and g.loadingManager
    if type(lm) ~= "table" then return end
    local km = lm._dataLoadingKeyMap
    if type(km) == "table" then
      local toClear = {}
      local ctxMap = (type(netSelf) == "table" and type(netSelf.mContext) == "table") and netSelf.mContext or nil
      for k, _ in pairs(km) do
        if k ~= "showLoginProtect" then
          local ctx = ctxMap and ctxMap[k] or nil
          if clearSelfPendingToo or not (type(ctx) == "table" and ctx[3] == nil) then toClear[#toClear + 1] = k end
        end
      end
      for i = 1, #toClear do
        local k, guard = toClear[i], 0
        while km[k] ~= nil and guard < 16 do
          guard = guard + 1
          local before = km[k]
          if type(lm.hideDataLoading) == "function" then pcall(lm.hideDataLoading, lm, k) end
          if km[k] == before then km[k] = nil; break end
        end
      end
    end
    _clearDataLoadingIfEmpty(lm, km)
  end

  local function _getBdState(bd)
    local st = _bdStates[bd]
    if not st then
      st = { waiters = {}, hasParsedOk = (bd.isok == true), reqGen = 0 }
      _bdStates[bd] = st
    end
    return st
  end

  local function _enqueueBdWaiter(bd, st, cb)
    local legacy = bd._onReceiveData
    if legacy ~= nil then
      bd._onReceiveData = nil
      if type(legacy) == "function" then st.waiters[#st.waiters + 1] = legacy end
    end
    if type(cb) == "function" then st.waiters[#st.waiters + 1] = cb end
  end

  local function _drainBdWaiters(bd, st)
    local list = st.waiters
    st.waiters = {}
    local legacy = bd._onReceiveData
    if legacy ~= nil then
      bd._onReceiveData = nil
      if type(legacy) == "function" then table.insert(list, 1, legacy) end
    end
    for i = 1, #list do
      if type(list[i]) == "function" then xpcall(list[i], _tbHandler) end
    end
  end

  local function _resetBindableOnFailure(bd)
    if type(bd) ~= "table" and type(bd) ~= "userdata" then return end
    local st = _getBdState(bd)
    st.reqGen = (st.reqGen or 0) + 1
    bd._isloading = false
    if not st.hasParsedOk then bd.isok = false end
    _drainBdWaiters(bd, st)
  end

  local function _resetProxyOnFailure(proxy, expectedGen)
    if type(proxy) ~= "table" then return end
    if type(proxy._moduleRequestTime) == "number" and proxy._moduleRequestTime > 0 then
      proxy._moduleRequestTime = proxy._moduleRequestTime - 1
    end
    if type(proxy._finishCheckDataAvailableSafe) == "function" then
      xpcall(function() proxy:_finishCheckDataAvailableSafe(expectedGen) end, _tbHandler)
    else
      proxy._isCheckingData, proxy._numUnavailable, proxy.dataAvialableCallback = false, 0, nil
    end
    _hideIdleLoadingOverlays()
  end

  local function _notifyRequestFailure(netSelf, ctx, errReason)
    if type(ctx) ~= "table" then return end
    local handledBd, handledProxy = {}, {}
    if ctx._bdOwner ~= nil then handledBd[ctx._bdOwner] = true; _resetBindableOnFailure(ctx._bdOwner) end
    if ctx._proxyOwner ~= nil then handledProxy[ctx._proxyOwner] = true; _resetProxyOnFailure(ctx._proxyOwner, ctx._proxyGen) end
    if type(ctx._onNetErrorCb) == "function" then xpcall(function() ctx._onNetErrorCb(errReason) end, _tbHandler) end
    local cb = ctx[1]
    local rawCb = (type(cb) == "function" and (_rawPushFns[cb] or cb)) or nil
    if type(rawCb) == "function" and type(debug) == "table" and type(debug.getupvalue) == "function" then
      for idx = 1, 8 do
        local okUv, uName, uVal = pcall(debug.getupvalue, rawCb, idx)
        if not okUv or uName == nil then break end
        if type(uVal) == "table" then
          if not handledBd[uVal] and uVal._isloading == true and type(uVal.parseData) == "function" and type(uVal.initdata) == "function" then
)LUA",
        R"LUA(            handledBd[uVal] = true; _resetBindableOnFailure(uVal)
          elseif not handledProxy[uVal] and (type(uVal._onModuleDataAvailable) == "function" or type(uVal.checkDataAvialable) == "function") then
            handledProxy[uVal] = true; _resetProxyOnFailure(uVal, nil)
          end
        end
      end
    end
  end
)LUA",
        R"LUA(
  local function _cancelInFlightWatchdog(netSelf, cbKey)
    if not cbKey or type(netSelf) ~= "table" or type(netSelf._inFlightWatchdogs) ~= "table" then return end
    local tid = netSelf._inFlightWatchdogs[cbKey]
    if tid ~= nil then
      netSelf._inFlightWatchdogs[cbKey] = nil
      if g and g.timerManager and type(g.timerManager.removeTimer) == "function" then
        pcall(g.timerManager.removeTimer, g.timerManager, tid)
      end
    end
  end

  local function _dropPendingContext(netSelf, cbKey)
    if not cbKey or type(netSelf) ~= "table" then return end
    _cancelInFlightWatchdog(netSelf, cbKey)
    if type(netSelf.mContext) == "table" then netSelf.mContext[cbKey] = nil end
    if type(netSelf._timestamp_map) == "table" then
      netSelf._timestamp_map[cbKey] = nil
      local oldest = nil
      for _, ts in pairs(netSelf._timestamp_map) do
        if type(ts) == "number" and (oldest == nil or ts < oldest) then oldest = ts end
      end
      netSelf._timestamp_last_send = oldest
    end
  end

  local function _applyEnvelopeTokenAndTime(netSelf, tok, ts, isPrimary)
    if tok ~= nil then netSelf.mToken = tok end
    if isPrimary and type(ts) == "number" then
      netSelf.mOffset = ts - os.time()
      if g and g.timeManager and type(g.timeManager.setOffset) == "function" then
        xpcall(function() g.timeManager:setOffset(netSelf.mOffset) end, _tbHandler)
      end
    end
  end

  local function _wrapPushCallback(fn)
    if type(fn) ~= "function" then return fn end
    local orig = _rawPushFns[fn] or fn
    local wrapped = function(...)
      local argc, argv = select("#", ...), { ... }
      local ok, res = xpcall(function() return orig(_unpack(argv, 1, argc)) end, _tbHandler)
      return ok and res or nil
    end
    _rawPushFns[wrapped] = orig
    return wrapped
  end

  local function _resolveAmf3()
    if type(_G.amf3) == "table" then return _G.amf3 end
    if type(package) == "table" and type(package.loaded) == "table" then
      return package.loaded.amf3 or package.loaded["scripts/amf3"]
    end
    return nil
  end

  local function _patchNetworkTarget(target, isPrimary)
    if type(target) ~= "table" or rawget(target, "_patchedGClientNetResilience") then return end
    rawset(target, "_patchedGClientNetResilience", true)
    rawset(target, "_patchedSafeNetworkV15", true)

    local origRegPush = rawget(target, "_origCleanRegPushCallback") or target.regPushCallback
    rawset(target, "_origCleanRegPushCallback", origRegPush)
    local origSendUnused = rawget(target, "_origCleanSendUnusedMsg") or target.sendUnusedMsg
    rawset(target, "_origCleanSendUnusedMsg", origSendUnused)

    if type(target.mContext) == "table" then
      for _, ctx in pairs(target.mContext) do
        if type(ctx) == "table" and ctx[3] ~= nil and type(ctx[1]) == "function" and not ctx._gclientWrappedPush then
          ctx._gclientWrappedPush = true
          ctx[1] = _wrapPushCallback(ctx[1])
        end
      end
    end

    if type(origRegPush) == "function" then
      target.regPushCallback = function(self, method, callback, isForce, ...)
        if method == nil then return nil end
        local safeCb = _wrapPushCallback(callback)
        local argc, argv = select("#", ...), { ... }
        local ok, res = xpcall(function() return origRegPush(self, method, safeCb, isForce, _unpack(argv, 1, argc)) end, _tbHandler)
        if type(self.mContext) == "table" and type(self.mContext[method]) == "table" then
          self.mContext[method]._gclientWrappedPush = true
        end
        return ok and res or nil
      end
    end

    target.onClosed = function(self)
      self._activeConnToken, self._deferredTxQueue, self._txFlushScheduled = nil, {}, false
      if g and g.networkUtil and type(g.networkUtil.stop) == "function" then
        xpcall(function() g.networkUtil:stop() end, _tbHandler)
      end
      self.mConn, self._timestamp_map, self._timestamp_last_send, self._awaitingPongSince = nil, {}, nil, nil

      local closedKey = self.kETClosedEvent or "Network.onClosed"
      if type(self.mContext) == "table" and type(self.mContext[closedKey]) == "table" and type(self.mContext[closedKey][1]) == "function" then
)LUA",
        R"LUA(        xpcall(self.mContext[closedKey][1], _tbHandler)
      end

      if isPrimary then
        if g and g.mainData and type(g.mainData.networkCloseResetDatas) == "function" then
          xpcall(function() g.mainData:networkCloseResetDatas() end, _tbHandler)
        end
        if type(sendNotification) == "function" and g and g.noteConst and g.noteConst.NETWORK_CLOSE ~= nil then
          xpcall(function() sendNotification(g.noteConst.NETWORK_CLOSE) end, _tbHandler)
        end
        _reconcileLoadingKeys(self, true)
      end

      local firstPendingName = nil
      if type(self.mContext) == "table" then
        for name, ctx in pairs(self.mContext) do
          if type(ctx) == "table" and ctx[3] == nil then firstPendingName = name; break end
        end
      end
      if isPrimary then
        _hideIdleLoadingOverlays()
        if firstPendingName ~= nil and type(self.goReconnect) == "function" then
          xpcall(function() self:goReconnect("onClosed:" .. tostring(firstPendingName)) end, _tbHandler)
        end
      end
    end
)LUA",
        R"LUA(
    target.sendMsg = function(self, method, callback, args, isNotShowLoading, ...)
      self._lastSentCbKey = nil
      local proxyOwner, proxyGen = self._activeProxyRequestOwner, self._activeProxyRequestGen
      local bdOwner, bdErrCb = self._activeBindableDataOwner, self._activeBindableDataErrorCb

      local function abortEarly(reason)
        if proxyOwner then proxyOwner._lastModuleSendSkipped = true end
        if bdOwner then _resetBindableOnFailure(bdOwner) end
        if type(bdErrCb) == "function" then xpcall(function() bdErrCb(reason) end, _tbHandler) end
        return nil
      end

      local methodStr = type(method) == "table" and method[#method] or method
      if type(methodStr) ~= "string" or methodStr == "" then return abortEarly("invalid_method") end

      self._lastSendQueuedForReconnect = false
      if self.mConn == nil then
        self.msgs_unused = self.msgs_unused or {}
        table.insert(self.msgs_unused, { methodStr, callback, args, isNotShowLoading, _bdOwner = bdOwner, _bdErrCb = bdErrCb, _proxyOwner = proxyOwner, _proxyGen = proxyGen })
        self._lastSendQueuedForReconnect = true
        if isPrimary then
          _reconcileLoadingKeys(self, false)
          _hideIdleLoadingOverlays()
          if #self.msgs_unused <= 1 and type(self.goReconnect) == "function" then
            xpcall(function() self:goReconnect("sendMsg:" .. methodStr) end, _tbHandler)
          end
        end
        return nil
      end

      if isPrimary then
        local okRp, rpMod = pcall(require, "game.modules.reconnect.ReconnectProxy")
        if okRp and type(rpMod) == "table" and type(rpMod.ins) == "function" then
          local okIns, rpIns = pcall(rpMod.ins, rpMod)
          if okIns and type(rpIns) == "table" and type(rpIns.isBanSendMsg) == "function" then
            local okBan, isBanned = pcall(rpIns.isBanSendMsg, rpIns, methodStr)
            if okBan and isBanned then
              self.msgs_unused = self.msgs_unused or {}
              table.insert(self.msgs_unused, { methodStr, callback, args, isNotShowLoading, _bdOwner = bdOwner, _bdErrCb = bdErrCb, _proxyOwner = proxyOwner, _proxyGen = proxyGen })
              self._lastSendQueuedForReconnect = true
              return nil
            end
          end
        end
      end

      self.mId = (self.mId or 0) + 1
      local callbackName = methodStr .. "_" .. tostring(self.mId)

      local lm = isPrimary and g and g.loadingManager or nil
      if not (isNotShowLoading == true or _isUnderMainLoading(lm)) and type(lm) == "table" and type(lm.showDataLoading) == "function" then
        xpcall(function() lm:showDataLoading(callbackName) end, _tbHandler)
      end

      local request = {
        method = methodStr,
        args = (args ~= nil) and args or {},
        token = self.mToken,
        callback = { callbackName = callbackName }
      }

      self.mContext = self.mContext or {}
      local ctxEntry = { callback, args, nil, request, _bdOwner = bdOwner, _proxyOwner = proxyOwner, _proxyGen = proxyGen }
      if type(bdErrCb) == "function" then ctxEntry._onNetErrorCb = bdErrCb end
      if proxyOwner and type(proxyOwner._finishCheckDataAvailableSafe) == "function" then
        local prevErr = ctxEntry._onNetErrorCb
        ctxEntry._onNetErrorCb = function(reason)
          if type(prevErr) == "function" then xpcall(function() prevErr(reason) end, _tbHandler) end
          xpcall(function() proxyOwner:_finishCheckDataAvailableSafe(proxyGen) end, _tbHandler)
          _hideIdleLoadingOverlays()
        end
      end

      self.mContext[callbackName] = ctxEntry
      self._lastSentCbKey = callbackName
      self._timestamp_map = self._timestamp_map or {}
      local nowTs = os.time()
      self._timestamp_map[callbackName], self._timestamp_last_send = nowTs, nowTs

      local function cleanupFailedSend(reason)
        _dropPendingContext(self, callbackName)
        if self._lastSentCbKey == callbackName then self._lastSentCbKey = nil end
        if isPrimary then _safeHideDataLoadingKey(callbackName) end
        if proxyOwner then proxyOwner._lastModuleSendSkipped = true end
        _notifyRequestFailure(self, ctxEntry, reason)
        if isPrimary then _hideIdleLoadingOverlays() end
      end

      if isPrimary and g and g.networkUtil and type(g.networkUtil.start) == "function" then
)LUA",
        R"LUA(        xpcall(function() g.networkUtil:start() end, _tbHandler)
      end

      local amf3Mod = _resolveAmf3()
      if type(amf3Mod) ~= "table" or type(amf3Mod.encode) ~= "function" then
        _emitCCLuaLog(_formatTraceback("Network:sendMsg amf3.encode unavailable for " .. callbackName, 2))
        cleanupFailedSend("amf3_unavailable")
        return nil
      end

      local encOk, encoded = xpcall(function() return amf3Mod.encode(request) end, _tbHandler)
      if not encOk or type(encoded) ~= "string" or #encoded == 0 then
        if encOk then _emitCCLuaLog(_formatTraceback("Network:sendMsg amf3.encode returned empty/non-string for " .. callbackName, 2)) end
        cleanupFailedSend("encode_failed")
        return nil
      end

      if isPrimary then
        local sr = rawget(self, "SafetyRadarProxy") or (package and type(package.loaded) == "table" and package.loaded["game/modules/safetyRadar/SafetyRadarProxy"] and package.loaded["game/modules/safetyRadar/SafetyRadarProxy"]._ins)
        if type(sr) == "table" and sr.isCaptureMsg and type(sr.insertMsg) == "function" then
          xpcall(function() sr:insertMsg(request) end, _tbHandler)
        end
      end

      local conn = self.mConn
      if conn == nil or type(conn.send) ~= "function" then
        _emitCCLuaLog(_formatTraceback("Network:sendMsg mConn became nil before send for " .. callbackName, 2))
        cleanupFailedSend("conn_nil")
        return nil
      end

      local sendOk, sendRes = xpcall(function() return conn:send(encoded, true) end, _tbHandler)
      if not sendOk or sendRes == false then
        if sendOk then _emitCCLuaLog(_formatTraceback("Network:sendMsg mConn:send returned false for " .. callbackName, 2)) end
        cleanupFailedSend("send_failed")
        return nil
      end
      self._lastSendTime = os.time()

      if g and g.isDebug and g.util and type(g.util.tableToString) == "function" and type(print) == "function" then
        pcall(function() print("clint ================> server", callbackName, g.util:tableToString(args)) end)
      end
      return callbackName
    end

    target.sendUnusedMsg = function(self)
      if type(origSendUnused) == "function" then
        return origSendUnused(self)
      end
      local queued = self.msgs_unused
      if type(queued) ~= "table" or #queued == 0 then
        self.msgs_unused = {}
        return
      end
      self.msgs_unused = {}
      for i = 1, #queued do
        local item = queued[i]
        if type(item) == "table" and item[1] ~= nil then
          self._activeBindableDataOwner = item._bdOwner
          self._activeBindableDataErrorCb = item._bdErrCb
          self._activeProxyRequestOwner = item._proxyOwner
          self._activeProxyRequestGen = item._proxyGen
          xpcall(function() self:sendMsg(item[1], item[2], item[3], item[4]) end, _tbHandler)
          self._activeBindableDataOwner, self._activeBindableDataErrorCb = nil, nil
          self._activeProxyRequestOwner, self._activeProxyRequestGen = nil, nil
        end
      end
    end
)LUA",
        R"LUA(
    target.onBodyData = function(self, body, head)
      local nowTs = os.time()
      self._lastRecvTime = nowTs
      self._awaitingPongSince = nil
      self._inOnBodyDataDepth = (self._inOnBodyDataDepth or 0) + 1
      local function failBody(msg)
        if msg then _emitCCLuaLog(_formatTraceback(msg, 2)) end
        if isPrimary then _reconcileLoadingKeys(self, false) end
      end

      local function processPacket()
        local zipped, multi = 0, 0
        if type(head) == "string" and #head >= 7 then zipped, multi = string.byte(head, 6, 7) end

        local payload = body
        if zipped ~= nil and zipped ~= 0 then
          if type(body) ~= "string" or #body == 0 then
            return failBody("Network:onBodyData zipped~=0 with empty/non-string body")
          end
          if not (GameUtil and type(GameUtil.unzipData) == "function") then
            return failBody("Network:onBodyData GameUtil:unzipData missing")
          end
          local uzOk, unzipped = xpcall(function() return GameUtil:unzipData(body) end, _tbHandler)
          if not uzOk or type(unzipped) ~= "string" or #unzipped == 0 then
            return failBody(uzOk and "Network:onBodyData GameUtil:unzipData returned empty string" or nil)
          end
          payload = unzipped
        end

        local amf3Mod = _resolveAmf3()
        local data = payload
        if type(payload) ~= "table" then
          if type(payload) ~= "string" or #payload == 0 or type(amf3Mod) ~= "table" or type(amf3Mod.decode) ~= "function" then
            return failBody("Network:onBodyData invalid payload or missing amf3.decode")
          end
          local decOk, decoded = xpcall(function() return amf3Mod.decode(payload) end, _tbHandler)
          if not decOk or type(decoded) ~= "table" then
            return failBody(decOk and ("Network:onBodyData outer amf3.decode returned non-table: " .. tostring(decoded)) or nil)
          end
          data = decoded
        end

        local rets = {}
        if multi ~= nil and multi ~= 0 then
          if type(data.ret) ~= "table" then
            return failBody("Network:onBodyData multi~=0 with non-table data.ret (" .. type(data.ret) .. ")")
          end
          for i = 1, #data.ret do
            local rawSub = data.ret[i]
            if type(rawSub) == "table" then
              rets[#rets + 1] = rawSub
            elseif type(rawSub) == "string" and #rawSub > 0 and type(amf3Mod) == "table" and type(amf3Mod.decode) == "function" then
              local subOk, subDecoded = xpcall(function() return amf3Mod.decode(rawSub) end, _tbHandler)
              if subOk and type(subDecoded) == "table" then rets[#rets + 1] = subDecoded
              elseif subOk then _emitCCLuaLog(_formatTraceback("Network:onBodyData sub-packet #" .. tostring(i) .. " decoded non-table", 2)) end
            else
              _emitCCLuaLog(_formatTraceback("Network:onBodyData malformed sub-packet #" .. tostring(i) .. " (" .. type(rawSub) .. ")", 2))
            end
          end
        else
          rets[1] = data
        end

        _applyEnvelopeTokenAndTime(self, data.token, data.time, isPrimary)

        if #rets == 0 then
          if Logger and type(Logger.showFatal) == "function" then pcall(Logger.showFatal, "onBodyData rets invalid") end
          if isPrimary then _reconcileLoadingKeys(self, false) end
          return
        end

        for i = 1, #rets do
          local preRet = rets[i]
          local preCbName = (type(preRet) == "table" and type(preRet.callback) == "table") and preRet.callback.callbackName or nil
          local hidLoadingForSub = false

          local subLoopOk = xpcall(function()
            if Logger and type(Logger.showTrace) == "function" then pcall(Logger.showTrace, "this is ret:") end
            local ret = rets[i]
            if type(ret) ~= "table" then return end
)LUA",
        R"LUA(            if g and g.isDebug and g.util and type(g.util.dump) == "function" then pcall(g.util.dump, ret) end
            self._lastRecvTime = os.time()
            self._awaitingPongSince = nil
            if ret.err == "ping" then return end

            _applyEnvelopeTokenAndTime(self, data.token == nil and ret.token or nil, data.time == nil and ret.time or nil, isPrimary)
            self._timestamp_last_send = nil

            local callbackName = (type(ret.callback) == "table") and ret.callback.callbackName or nil
            local context = (callbackName ~= nil and type(self.mContext) == "table") and self.mContext[callbackName] or nil

            if ret.err == "ok" and context ~= nil then
              if g and g.isQASimulation and type(self.log_print) == "table" then
                table.insert(self.log_print, { callbackName = ret })
              end
              local callback, args = context[1], context[2]
              if context[3] == nil then
                _dropPendingContext(self, callbackName)
                if g and g.isDebug and type(print) == "function" then pcall(print, "server ================> clint", callbackName) end
              end
              if type(callback) == "function" then
                local rawFn = _rawPushFns[callback] or callback
                xpcall(function() rawFn(ret.ret, args) end, _tbHandler)
              end
              if isPrimary and callbackName ~= nil then
                hidLoadingForSub = true
                _safeHideDataLoadingKey(callbackName)
              end
            else
              if type(print) == "function" then
                pcall(print, string.format("callbackName:%s, err:%s", tostring(callbackName), tostring(ret.err)))
              end
              if ret.err ~= "ok" then
                if callbackName ~= nil and (context == nil or context[3] == nil) then _dropPendingContext(self, callbackName) end
                if isPrimary then
                  hidLoadingForSub = true
                  if callbackName ~= nil then _safeHideDataLoadingKey(callbackName) else _reconcileLoadingKeys(self, false) end
                end
                local hostVal = (g and g.host)
                if hostVal == nil then hostVal = self.host end
                local msg = string.format(
                  "callbackName: %s\nhost:%s\npid:%s\ntoken:%s\nerr: %s",
                  tostring(callbackName), tostring(hostVal), tostring(g and g.pid), tostring(self.mToken), tostring(ret.err))
                local prefix = "Error: "
                if type(lang) == "function" then
                  local okLang, resLang = pcall(lang, "translate_1295")
                  if okLang and resLang ~= nil then prefix = tostring(resLang) end
                end
                if not _isUnderMainLoading(g and g.loadingManager) and type(CCMessageBox) == "function" then
                  pcall(CCMessageBox, msg, prefix .. tostring(ret.err))
                end
                if context ~= nil then _notifyRequestFailure(self, context, ret.err) end
                if isPrimary then _hideIdleLoadingOverlays() end
              elseif isPrimary and callbackName ~= nil then
                hidLoadingForSub = true
                _safeHideDataLoadingKey(callbackName)
              end
            end
          end, _tbHandler)

          if not subLoopOk and isPrimary and not hidLoadingForSub and preCbName ~= nil then
            _safeHideDataLoadingKey(preCbName)
          end
        end
      end

      xpcall(processPacket, _tbHandler)
      local depth = (self._inOnBodyDataDepth or 1) - 1
      self._inOnBodyDataDepth = depth < 0 and 0 or depth
    end
  end
)LUA",
    };

    size_t extraCount = 0;
    const char* const* extraChunks = GetNetworkResilienceExtraChunks(extraCount);

    std::string fullScript;
    fullScript.reserve(65536);
    for (const char* chunk : kLuaChunks) {
        if (chunk != nullptr) fullScript.append(chunk);
    }
    for (size_t i = 0; i < extraCount; ++i) {
        if (extraChunks[i] != nullptr) fullScript.append(extraChunks[i]);
    }
    }

    const int savedTop = lua_gettop(L);
    if (luaL_loadbuffer(L, fullScript.data(), fullScript.size(), "@gclient_network_resilience") == 0 &&
        lua_pcall(L, 0, 0, 0) != 0) {
        const char* err = lua_tostring(L, -1);
        lua_getglobal(L, "CCLuaLog");
        if (lua_isfunction(L, -1)) {
            lua_pushfstring(L, "[NetResilience] Hook bootstrap error: %s", err ? err : "(null)");
            if (lua_pcall(L, 1, 0, 0) != 0) lua_pop(L, 1);
        } else {
            lua_pop(L, 1);
        }
    }
    lua_settop(L, savedTop);
}

} 
