#include <cstddef>

namespace gclient::bindings {

const char* const* GetNetworkResilienceExtraChunks(size_t& outCount) noexcept {
    static const char* const kExtraChunks[] = {
        R"LUA(
  local function _patchNetworkModule(netMod, isPrimary)
    if type(netMod) ~= "table" then return end
    _patchNetworkTarget(netMod, isPrimary)

    if not rawget(netMod, "_patchedGClientNetFactory") then
      rawset(netMod, "_patchedGClientNetFactory", true)
      for _, ctorKey in ipairs({ "ins", "new" }) do
        local origFn = netMod[ctorKey]
        if type(origFn) == "function" then
          netMod[ctorKey] = function(self, ...)
            local inst = origFn(self, ...)
            if type(inst) == "table" then _patchNetworkTarget(inst, isPrimary) end
            return inst
          end
        end
      end
    end

    local existingIns = rawget(netMod, "_ins")
    if type(existingIns) == "table" then _patchNetworkTarget(existingIns, isPrimary) end
    if isPrimary and g and type(g.network) == "table" then _patchNetworkTarget(g.network, true) end
  end

  local function _bindableInitdata(self, callback)
    local st = _getBdState(self)
    _enqueueBdWaiter(self, st, callback)
    if self._isloading == true then return end

    if Logger and type(Logger.showTrace) == "function" and type(self.toString) == "function" then
      pcall(function() Logger.showTrace(tostring(self:toString()) .. " fetch") end)
    end

    local function failInit()
      self._isloading = false
      if not st.hasParsedOk then self.isok = false end
      _drainBdWaiters(self, st)
    end

    local okMn, mn = xpcall(function() return self:methodName() end, _tbHandler)
    if not okMn then return failInit() end
    if mn == "" or mn == nil then
      self._isloading = false
      self:onReceiveData(nil, nil)
      return
    end

    local net = (g and g.network)
    if type(net) ~= "table" and self.network and type(self.network.ins) == "function" then
      local okN, nIns = pcall(self.network.ins, self.network)
      if okN and type(nIns) == "table" then net = nIns end
    end
    if type(net) ~= "table" or type(net.sendMsg) ~= "function" then return failInit() end
    if not rawget(net, "_patchedGClientNetResilience") then _patchNetworkTarget(net, true) end

    local okArgs, mArgs = xpcall(function() return self:methodArgs() end, _tbHandler)
    if not okArgs or mArgs == nil then mArgs = {} end

    st.reqGen = (st.reqGen or 0) + 1
    local myGen, completed = st.reqGen, false
    self._isloading = true

    local function onFail()
      if not completed and st.reqGen == myGen then
        st.reqGen = myGen + 1
        failInit()
      end
    end

    local prevMid = net.mId or 0
    net._activeBindableDataOwner, net._activeBindableDataErrorCb = self, onFail
    local sendOk, sentKey = xpcall(function()
      return net:sendMsg(mn, function(ret, args) completed = true; self:onReceiveData(ret, args) end, mArgs)
    end, _tbHandler)
    net._activeBindableDataOwner, net._activeBindableDataErrorCb = nil, nil

    if not sendOk then return onFail() end
    if not completed then
      local key = (type(sentKey) == "string" and sentKey) or net._lastSentCbKey
      if not key and (net.mId or 0) > prevMid then
        local mStr = type(mn) == "table" and mn[#mn] or mn
        key = tostring(mStr) .. "_" .. tostring(net.mId)
      end
      local ctx = (key and type(net.mContext) == "table") and net.mContext[key] or nil
      if type(ctx) == "table" then
        ctx._bdOwner = self
        if ctx._onNetErrorCb == nil then ctx._onNetErrorCb = onFail end
      elseif not net._lastSendQueuedForReconnect and (net.mConn ~= nil or type(net.goReconnect) ~= "function") then
        onFail()
      end
    end
  end

  local function _bindableOnReceiveData(self, ret, args)
    local st = _getBdState(self)
    st.reqGen = (st.reqGen or 0) + 1
    if Logger and type(Logger.showTrace) == "function" and type(self.toString) == "function" then
)LUA",
        R"LUA(      pcall(function() Logger.showTrace(tostring(self:toString()) .. " recv") end)
    end
    local parseOk = xpcall(function() self:parseData(ret) end, _tbHandler)
    self._isloading = false
    if parseOk then st.hasParsedOk, self.isok = true, true
    else self.isok = st.hasParsedOk and true or false end
    _drainBdWaiters(self, st)
  end

  local function _bindableResetState(self)
    local st = _bdStates[self]
    if st then st.reqGen, st.hasParsedOk, st.waiters = (st.reqGen or 0) + 1, false, {} end
    local okMn, mn = pcall(self.methodName, self)
    if not okMn or mn == "" or mn == nil then return end
    self._isloading, self.isok = false, false
  end

  local function _bindableUnbindSetter(self, property, instance)
    if instance == nil then return end
    local cmap = self._bindPropertyMap and self._bindPropertyMap[property]
    if type(cmap) == "table" then cmap[instance] = nil end
  end

  local function _bindableDobindCallback(self, property, value)
    local cmap = self._bindPropertyMap and self._bindPropertyMap[property]
    if type(cmap) ~= "table" then return end
    local snap = {}
    for inst, cb in pairs(cmap) do snap[#snap + 1] = { inst, cb } end
    for i = 1, #snap do
      local inst, cb = snap[i][1], snap[i][2]
      if inst ~= nil and (type(inst) == "userdata" or type(inst) == "table") and _isNodeDisposed(inst) then
        cmap[inst] = nil
      elseif type(cb) == "function" then
        xpcall(function() cb(inst, value) end, _tbHandler)
      end
    end
  end
)LUA",
        R"LUA(
  local function _patchBindableClass(bdTbl)
    if type(bdTbl) ~= "table" or rawget(bdTbl, "_patchedGClientBindableResilience") then return end
    rawset(bdTbl, "_patchedGClientBindableResilience", true)
    rawset(bdTbl, "_patchedSafeBindableV15", true)
    bdTbl.initdata, bdTbl.onReceiveData, bdTbl.resetState = _bindableInitdata, _bindableOnReceiveData, _bindableResetState
    bdTbl.unbindSetter, bdTbl.dobindCallback = _bindableUnbindSetter, _bindableDobindCallback
  end

  local function _patchBaseProxyModule(bpMod)
    if type(bpMod) ~= "table" then return end
    if not rawget(bpMod, "_patchedGClientBaseProxyResilience") then
      rawset(bpMod, "_patchedGClientBaseProxyResilience", true)
      if type(bpMod._moduleRequest) == "function" then
        local origModReq = bpMod._moduleRequest
        bpMod._moduleRequest = function(self, ...)
          local net = g and g.network
          if type(net) == "table" then net._activeProxyRequestOwner, net._activeProxyRequestGen = self, self._checkGen end
          local argc, argv = select("#", ...), { ... }
          local ok, res = xpcall(function() return origModReq(self, _unpack(argv, 1, argc)) end, _tbHandler)
          if type(net) == "table" and net._activeProxyRequestOwner == self then
            net._activeProxyRequestOwner, net._activeProxyRequestGen = nil, nil
          end
          if not ok then _resetProxyOnFailure(self, nil) end
          return res
        end
      end
)LUA",
        R"LUA(      if type(bpMod._finishCheckDataAvailableSafe) == "function" then
        local origFinishSafe = bpMod._finishCheckDataAvailableSafe
        bpMod._finishCheckDataAvailableSafe = function(self, ...)
          local argc, argv = select("#", ...), { ... }
          local ok, res = xpcall(function() return origFinishSafe(self, _unpack(argv, 1, argc)) end, _tbHandler)
          _hideIdleLoadingOverlays()
          return ok and res or nil
        end
      end
      if type(bpMod._onModuleDataAvailable) == "function" then
        local origOnModAvail = bpMod._onModuleDataAvailable
        bpMod._onModuleDataAvailable = function(self, ret, ...)
          local argc, argv = select("#", ...), { ... }
          local ok, err = xpcall(function() return origOnModAvail(self, ret, _unpack(argv, 1, argc)) end, _tbHandler)
          if not ok then
            if type(CCLuaLog) == "function" then CCLuaLog("[NetResilience] BaseProxy:_onModuleDataAvailable error: " .. tostring(err)) end
            _resetProxyOnFailure(self, nil)
          end
        end
      end
    end

    local v11Fn = rawget(_G, "__ensureStuck99LoadingFlowGuardsV11")
    if type(v11Fn) == "function" and not _rawPushFns[v11Fn] then
      local wrappedV11 = function(...)
        local ok, res = pcall(v11Fn, ...)
        if type(_G.__gclient_apply_net_resilience_sweep) == "function" then pcall(_G.__gclient_apply_net_resilience_sweep) end
        if ok then return res end
      end
      _rawPushFns[wrappedV11] = v11Fn
      _G.__ensureStuck99LoadingFlowGuardsV11 = wrappedV11
      _G.__ensureCrash4LoadingToTownUafGuardsV12 = wrappedV11
    end
  end

  local function _normalizeVngPlatform(pl)
    if pl == "vngios" then return "vngios" end
    if pl == nil or pl == "" or pl == "android" or pl == "vnsg2" or pl == "android_vnsg2" or pl == "win32" then
      return "vngandroid"
    end
    return pl
  end

  local function _normalizeUserDataTarget(ud)
    if type(ud) ~= "table" and type(ud) ~= "userdata" then return end
    pcall(function() ud.platform = _normalizeVngPlatform(ud.platform) end)
  end

  local function _patchUserDataModule(udMod)
    if type(udMod) ~= "table" or rawget(udMod, "_patchedGClientVngUserData") then return end
    rawset(udMod, "_patchedGClientVngUserData", true)
    rawset(udMod, "platform", _normalizeVngPlatform(rawget(udMod, "platform")))
    for _, fnName in ipairs({ "ctor", "parseData", "onUpdateUser" }) do
      local origFn = rawget(udMod, fnName)
      if type(origFn) == "function" then
        udMod[fnName] = function(self, ...)
          local r1, r2, r3 = origFn(self, ...)
          _normalizeUserDataTarget(self)
          return r1, r2, r3
        end
      end
    end
  end

  local function _getPayPairCandidates(numId)
)LUA",
        R"LUA(    if (numId >= 1600 and numId <= 1699) or (numId >= 1800 and numId <= 1899) then return { numId + 100 }
    elseif (numId >= 1700 and numId <= 1799) or (numId >= 1900 and numId <= 1999) then return { numId - 100 }
    elseif numId >= 1001 and numId <= 1099 then return { numId + 100, numId + 200 }
    elseif numId >= 1201 and numId <= 1299 then return { numId - 100, numId - 200 }
    elseif numId >= 1101 and numId <= 1199 then return { numId - 100, numId + 100 } end
    return {}
  end

  local function _probePayReaderRaw(self, origFn, candidateId, ...)
    if type(origFn) ~= "function" then return nil end
    local loggerTbl = rawget(_G, "Logger")
    local origFatal = type(loggerTbl) == "table" and loggerTbl.showFatal or nil
    if type(origFatal) == "function" then loggerTbl.showFatal = function() end end
    local ok, row = pcall(origFn, self, candidateId, ...)
    if origFatal ~= nil then loggerTbl.showFatal = origFatal end
    return (ok and type(row) == "table") and row or nil
  end

  local _wrappedPayGetRowFns = _weakMap()
  local function _patchPayReaderTarget(prTbl)
    if type(prTbl) ~= "table" then return end
    local curFn = prTbl.getRowById
    if type(curFn) == "function" and _wrappedPayGetRowFns[curFn] then return end
    local wrapped = function(self, id, ...)
      local numId = id ~= nil and tonumber(id) or nil
      if numId == nil then return nil end
      if numId <= 0 then return _probePayReaderRaw(self, curFn, numId, ...) end
      local row = _probePayReaderRaw(self, curFn, numId, ...)
      if row then return row end
      local cands = _getPayPairCandidates(numId)
      for i = 1, #cands do
        local altRow = _probePayReaderRaw(self, curFn, cands[i], ...)
        if altRow then return altRow end
      end
      return { id = numId, is_open = 1, recharge_type = 5, consume_money = 0, currency_name = "VND", title = "Gift", des = "", vip_exp = 0 }
    end
    _wrappedPayGetRowFns[wrapped] = curFn or true
    prTbl.getRowById = wrapped
  end
)LUA",
        R"LUA(
  local function _plainLuaCopy(val, depth)
    local d = depth or 0
    if d > 6 then return nil end
    local vt = type(val)
    if vt == "number" or vt == "string" or vt == "boolean" or vt == "nil" then return val end
    if vt ~= "table" then return nil end
    local out = {}
    for k, v in pairs(val) do
      local kt = type(k)
      if (kt == "string" or kt == "number") and k ~= "_class" and k ~= "super" then
        local cv = _plainLuaCopy(v, d + 1)
        if cv ~= nil then out[k] = cv end
      end
    end
    return out
  end

  local function _extractPlainPayRow(rawRow)
    if type(rawRow) ~= "table" then return nil end
    local out = {}
    for _, nk in ipairs({ "id", "recharge_type", "consume_money", "Stall", "days", "vip_exp" }) do
      out[nk] = tonumber(rawRow[nk]) or rawRow[nk]
    end
    for _, rk in ipairs({ "base_reward", "first_reward", "general_reward", "daily_reward" }) do
      out[rk] = _plainLuaCopy(rawRow[rk], 0)
    end
    return out
  end

  local _ESC_MAP = { ['"'] = '"', ['\\'] = '\\', ['/'] = '/', n = '\n', r = '\r', t = '\t', b = '\b', f = '\f' }
  local function _jsonDecodeSafe(str)
    if type(str) ~= "string" or str == "" then return nil end
    local cj = rawget(_G, "cjson") or (type(package) == "table" and package.loaded and package.loaded.cjson) or rawget(_G, "json")
    if type(cj) == "table" and type(cj.decode) == "function" then
      local ok, decoded = pcall(cj.decode, str)
      if ok and decoded ~= nil then return decoded end
    end
    local pos, len, parseVal = 1, #str, nil
    local function ws() pos = select(2, string.find(str, "^[ \t\r\n]*", pos)) + 1 end
    local function pStr()
      pos = pos + 1
      local parts = {}
      while pos <= len do
        local c = string.sub(str, pos, pos); pos = pos + 1
        if c == '"' then return table.concat(parts) end
        if c == '\\' then local e = string.sub(str, pos, pos); pos = pos + 1; parts[#parts + 1] = _ESC_MAP[e] or e
        else parts[#parts + 1] = c end
      end
    end
    parseVal = function()
      ws()
      local c = string.sub(str, pos, pos)
      if c == '"' then return pStr()
      elseif c == "{" then
        pos = pos + 1; ws(); local o = {}
        if string.sub(str, pos, pos) == "}" then pos = pos + 1; return o end
        while pos <= len do
          ws(); if string.sub(str, pos, pos) ~= '"' then return o end
          local k = pStr(); ws(); if string.sub(str, pos, pos) ~= ":" then return o end
          pos = pos + 1; o[k] = parseVal(); ws()
          local sep = string.sub(str, pos, pos); pos = pos + 1
          if sep ~= "," then return o end
        end
        return o
      elseif c == "[" then
        pos = pos + 1; ws(); local a = {}
        if string.sub(str, pos, pos) == "]" then pos = pos + 1; return a end
        while pos <= len do
          a[#a + 1] = parseVal(); ws()
          local sep = string.sub(str, pos, pos); pos = pos + 1
          if sep ~= "," then return a end
        end
        return a
      elseif string.sub(str, pos, pos + 3) == "true" then pos = pos + 4; return true
      elseif string.sub(str, pos, pos + 4) == "false" then pos = pos + 5; return false
      elseif string.sub(str, pos, pos + 3) == "null" then pos = pos + 4; return nil end
      local sIdx, eIdx = string.find(str, "^[+-]?%d+%.?%d*[eE]?[+-]?%d*", pos)
      if sIdx then pos = eIdx + 1; return tonumber(string.sub(str, sIdx, eIdx)) end
    end
    local okP, out = pcall(parseVal)
    return okP and out or nil
  end

  local _inInstantBuyDispatch = false
  local function _dispatchInstantBuy(payId, payPrice, payType, productName, currencyName, productDesc, extraData)
    if _inInstantBuyDispatch or rawget(_G, "__KESTREL_IN_INSTANT_BUY__") == true then return true end
    local buyType, itemId, extraPayId, extraReward = 0, 0, 0, nil
    if type(extraData) == "table" then
      if tostring(payType) == "05" then
        itemId = tonumber(extraData[1]) or 0
        extraPayId = tonumber(extraData[2]) or 0
      else
        buyType = tonumber(extraData[1]) or 0
        itemId = tonumber(extraData[2]) or 0
        extraPayId = tonumber(extraData[3]) or 0
      end
      if type(extraData.reward) == "table" then extraReward = _plainLuaCopy(extraData.reward, 0) end
    elseif extraData ~= nil and tostring(extraData) ~= "" then
      local s = tostring(extraData)
      local m1, m2 = string.match(s, "^(%d+)_(%d+)")
      if m1 and m2 then buyType, itemId = tonumber(m1) or 0, tonumber(m2) or 0
      elseif tonumber(s) ~= nil then itemId = tonumber(s) or 0 end
    end
)LUA",
        R"LUA(
    local gTbl = rawget(_G, "g")

    local isTM = (type(gTbl) == "table" and gTbl.isTM == true) or (rawget(_G, "IS_IN_TM") == true)
      or buyType == 23 or buyType == 26 or buyType == 27 or buyType == 31

    local net = type(gTbl) == "table" and ((isTM and type(gTbl.network_TM) == "table" and gTbl.network_TM)
      or (type(gTbl.network) == "table" and gTbl.network) or gTbl.network_TM) or nil
    if type(net) ~= "table" or type(net.sendMsg) ~= "function" then return false end

    local method = isTM and "tmPay.instantBuy" or "pay.instantBuy"
    local payRow, numPayId = nil, tonumber(payId)
    if (numPayId == nil or numPayId == 0) and extraPayId > 0 then numPayId = extraPayId end
    if numPayId ~= nil and numPayId > 0 and type(gTbl) == "table" then
      local okRow, rawRow = pcall(function()
        for _, dmKey in ipairs({ "databaseManager", "databaseManager_TM" }) do
          local dm = gTbl[dmKey]
          if type(dm) == "table" and dm.payReader and type(dm.payReader.getRowById) == "function" then
            return dm.payReader:getRowById(numPayId)
          end
        end
      end)
      if okRow and type(rawRow) == "table" then payRow = _extractPlainPayRow(rawRow) end
    end

    local payload = {
      pay_id = numPayId or 0, pay_id_str = tostring(payId or ""), pay_price = tonumber(payPrice) or 0,
      pay_type = tostring(payType or "00"), product_name = tostring(productName or ""),
      extra_data = type(extraData) == "table" and _plainLuaCopy(extraData, 0) or extraData,
      buy_type = buyType, item_id = itemId, pay_row = payRow, reward = extraReward,
    }

    local function rpcCallback(ret)
      if type(ret) == "table" and ret.show_gain_popup == true and type(ret.reward) == "table" and #ret.reward > 0 then
        pcall(function()
          local gt = rawget(_G, "g")
          if type(gt) ~= "table" then return end
          local pConst = (isTM and type(gt.panelNameConst_TM) == "table" and gt.panelNameConst_TM) or gt.panelNameConst
          local panelName = (type(pConst) == "table" and pConst.gainItemListInfoPanel) or "gainItemListInfoPanel"
          local opened = false
          if type(gt.moduleManager) == "table" and type(gt.moduleManager.open) == "function" then
            local okOpen, resOpen = pcall(gt.moduleManager.open, panelName, ret.reward)
            opened = (okOpen and resOpen ~= false)
          end
          if not opened then
            local rList = (isTM and gt.rewardListInfoManager_TM) or gt.rewardListInfoManager
            if type(rList) == "table" and type(rList.showInfo) == "function" then
              pcall(rList.showInfo, rList, ret.reward)
            elseif type(gt.tipsManager) == "table" and type(gt.tipsManager.showTextTips) == "function" then
              pcall(gt.tipsManager.showTextTips, gt.tipsManager, tostring(ret.msg or "OK"))
            elseif type(gt.alertSuspend) == "table" and type(gt.alertSuspend.showAlert) == "function" then
              pcall(gt.alertSuspend.showAlert, gt.alertSuspend, tostring(ret.msg or "OK"))
            end
          end
        end)
      end
    end

    _inInstantBuyDispatch = true
    rawset(_G, "__KESTREL_IN_INSTANT_BUY__", true)
    local okSend = pcall(net.sendMsg, net, method, rpcCallback, payload)
    rawset(_G, "__KESTREL_IN_INSTANT_BUY__", false)
    _inInstantBuyDispatch = false
    return okSend
  end
)LUA",
        R"LUA(
  local _wrappedSdkGetPlFns, _wrappedSdkPayFns = _weakMap(), _weakMap()
  local _wrappedPlatformPayFns, _wrappedPlatformHostFns = _weakMap(), _weakMap()
  local _wrappedHttpSetUrlFns, _wrappedRestartFns, _wrappedReloadFns = _weakMap(), _weakMap(), _weakMap()

  local _DEAD_STAGING_DOMAINS = {
    "zing.vn", "zingplay.com", "vnggames.com", "gtarcade.com", "babeltime.com",
    "192.168.1.240", "10.0.0.240",
  }

  local function _isDeadStagingHostLua(host)
    if type(host) ~= "string" or host == "" then return false end
    local h = string.lower(host)
    for i = 1, #_DEAD_STAGING_DOMAINS do
      local dom = _DEAD_STAGING_DOMAINS[i]
      if h == dom or string.sub(h, -(#dom + 1)) == ("." .. dom) then return true end
    end
    return false
  end

  local function _defaultRelayOrigin()
    local gTbl = rawget(_G, "g")
    local orig = (type(gTbl) == "table" and type(gTbl.__cobaltRelayHttpOrigin) == "string" and gTbl.__cobaltRelayHttpOrigin ~= "")
      and gTbl.__cobaltRelayHttpOrigin or "http://127.0.0.1:8080"
    return (string.gsub(orig, "/+$", ""))
  end

  local function _rewriteDeadStagingUrl(url)
    if type(url) ~= "string" or url == "" then return url end
    local cHook = rawget(_G, "__gclient_rewrite_http_url")
    if type(cHook) == "function" then
      local ok, rewritten = pcall(cHook, url)
      if ok and type(rewritten) == "string" and rewritten ~= "" then return rewritten end
    end
    local scheme, auth, rest = string.match(url, "^([hH][tT][tT][pP][sS]?)://([^/%?#]+)(.*)$")
    if not scheme or not auth then return url end
    local hostOnly = string.gsub(string.gsub(auth, "^.*@", ""), ":%d+$", "")
    if not _isDeadStagingHostLua(hostOnly) then return url end
    return _defaultRelayOrigin() .. (rest or "")
  end

  local function _patchSDKUtilTable(sdkTbl)
    if type(sdkTbl) ~= "table" then return end
    _patchMethodOnce(sdkTbl, "getPL", _wrappedSdkGetPlFns, function(origGetPl)
      return function(...)
        local rawPl = nil
        if type(origGetPl) == "function" then
          local ok, res = pcall(origGetPl, ...)
          if ok then rawPl = res end
        else
          local plat = rawget(_G, "Platform")
          if type(plat) == "table" and type(plat.getPL) == "function" then
            local ok, res = pcall(plat.getPL, plat)
            if ok then rawPl = res end
          end
        end
        return _normalizeVngPlatform(rawPl)
      end
    end)

    _patchMethodOnce(sdkTbl, "pay", _wrappedSdkPayFns, function(origPay)
      return function(payId, payPrice, payType, productName, currencyName, productDesc, extraData)
        if _dispatchInstantBuy(payId, payPrice, payType, productName, currencyName, productDesc, extraData) then return end
        if type(origPay) == "function" then
          pcall(origPay, payId, payPrice, payType, productName, currencyName, productDesc, extraData)
        end
      end
    end)
  end

  local function _patchHttpReqClass(reqCls)
    if type(reqCls) ~= "table" or type(rawget(reqCls, "setUrl")) ~= "function" then return end
    _patchMethodOnce(reqCls, "setUrl", _wrappedHttpSetUrlFns, function(origSetUrl)
      return function(self, url, ...) return origSetUrl(self, _rewriteDeadStagingUrl(url), ...) end
    end)
  end

  local function _patchPlatformTable(platTbl)
    if type(platTbl) ~= "table" then return end
    for _, hostFnName in ipairs({ "getHost", "getLogHost" }) do
      if type(rawget(platTbl, hostFnName)) == "function" then
        _patchMethodOnce(platTbl, hostFnName, _wrappedPlatformHostFns, function(origHostFn)
          return function(...)
            local ok, res = pcall(origHostFn, ...)
            if not ok then return "http://127.0.0.1:8080" end
            if type(res) == "string" then
)LUA",
        R"LUA(              if res == "" or res == "null" then return "http://127.0.0.1:8080" end
              return _rewriteDeadStagingUrl(res)
            end
            return res
          end
        end)
      end
    end

    _patchMethodOnce(platTbl, "pay", _wrappedPlatformPayFns, function(origPlatPay)
      return function(a1, a2, ...)
        local selfObj = (type(a1) == "table" or type(a1) == "userdata") and a1 or nil
        local jsonStr = selfObj and a2 or a1
        if not _inInstantBuyDispatch and rawget(_G, "__KESTREL_IN_INSTANT_BUY__") ~= true and type(jsonStr) == "string" and jsonStr ~= "" then
          local parsed = _jsonDecodeSafe(jsonStr)
          if type(parsed) == "table" then
            local pId = parsed.pay_id or parsed.ProductId or parsed.product_id or parsed.payId or parsed.productId
            local pPrice = parsed.pay_price or parsed.ProductPrice or parsed.product_price or parsed.price or parsed.payPrice
            local pType = parsed.pay_type or parsed.PayType or parsed.payType or "00"
            local pName = parsed.product_name or parsed.ProductName or parsed.productName or ""
            local cName = parsed.currency_name or parsed.CurrencyName or parsed.currencyName or "VND"
            local pDesc = parsed.product_desc or parsed.ProductDesc or parsed.productDesc or ""
            local ex = parsed.extra_data
            if ex == nil then ex = parsed.ExtraData end
            if ex == nil then ex = parsed.extraData end
            if ex == nil then ex = parsed.private_data end
            if type(ex) == "string" and ex ~= "" then
              local decEx = _jsonDecodeSafe(ex)
              if decEx ~= nil then
                ex = decEx
              elseif string.find(ex, "_", 1, true) then
                local parts = {}
                for tok in string.gmatch(ex, "[^_]+") do parts[#parts + 1] = tonumber(tok) or tok end
                if #parts > 0 then ex = parts end
              end
            end
            _dispatchInstantBuy(pId, pPrice, pType, pName, cName, pDesc, ex)
          end
        end
        if type(origPlatPay) == "function" then
          if selfObj ~= nil then return origPlatPay(selfObj, jsonStr, ...) end
          return origPlatPay(a1, a2, ...)
        end
      end
    end)
  end
)LUA",
        R"LUA(
  local function _prepareCleanRestartTeardown()
    local gTbl = rawget(_G, "g")
    if type(gTbl) == "table" then
      for _, netKey in ipairs({ "network", "network_TM" }) do
        local n = gTbl[netKey]
        if type(n) == "table" then
          if type(n._inFlightWatchdogs) == "table" then
            for cbKey, _ in pairs(n._inFlightWatchdogs) do _cancelInFlightWatchdog(n, cbKey) end
          end
          local c = n.mConn
          n.mConn = nil
          if c ~= nil and type(c.close) == "function" then pcall(c.close, c) end
        end
      end
    end
    local softRestartHook = rawget(_G, "__gclient_on_lua_soft_restart")
    if type(softRestartHook) == "function" then pcall(softRestartHook) end
  end

  local function _normModName(name)
    if type(name) ~= "string" then return "" end
    local s = string.gsub(string.gsub(name, "\\", "/"), "/", ".")
    return string.sub(s, 1, 8) == "scripts." and string.sub(s, 9) or s
  end

  local _sweepLoaded
  local function _wrapRestartFunction(fn)
    if type(fn) ~= "function" or _wrappedRestartFns[fn] then return fn end
    local wrappedRestart = function(...)
      _prepareCleanRestartTeardown()
      local r1, r2 = fn(...)
      if type(_sweepLoaded) == "function" then pcall(_sweepLoaded) end
      return r1, r2
    end
    _wrappedRestartFns[wrappedRestart] = fn
    return wrappedRestart
  end

  local function _syncRuntimeGlobals()
    local gTbl = rawget(_G, "g")
    if type(gTbl) == "table" then
      local rawHost = rawget(gTbl, "host")
      if type(rawHost) == "string" and rawHost ~= "" then rawset(gTbl, "host", _rewriteDeadStagingUrl(rawHost)) end
      for _, pair in ipairs({ { "network", true }, { "network_TM", false } }) do
        local n = rawget(gTbl, pair[1])
        if type(n) == "table" and type(n.onBodyData) == "function" then _patchNetworkTarget(n, pair[2]) end
      end
      local rawSdk = rawget(gTbl, "SDKUtil")
      if type(rawSdk) == "table" then _patchSDKUtilTable(rawSdk) end
      for _, dmKey in ipairs({ "databaseManager", "databaseManager_TM" }) do
        local dm = rawget(gTbl, dmKey)
        if type(dm) == "table" and type(rawget(dm, "payReader")) == "table" then
          _patchPayReaderTarget(rawget(dm, "payReader"))
        end
      end
      for _, mdKey in ipairs({ "mainData", "mainData_TM" }) do
        local md = rawget(gTbl, mdKey)
        if type(md) == "table" and rawget(md, "userdata") ~= nil then
          _normalizeUserDataTarget(rawget(md, "userdata"))
        end
      end
    end

    local uTbl = rawget(_G, "utils")
    if type(uTbl) == "table" and type(uTbl.SDKUtil) == "table" then _patchSDKUtilTable(uTbl.SDKUtil) end

    if type(debug) == "table" and type(debug.getregistry) == "function" then
      local okReg, reg = pcall(debug.getregistry)
      if okReg and type(reg) == "table" then
        _patchHttpReqClass(reg["CCHttpRequest"])
        _patchHttpReqClass(reg["LuaHttpRequest"])
      end
    end
    _patchHttpReqClass(rawget(_G, "CCHttpRequest"))
    _patchHttpReqClass(rawget(_G, "LuaHttpRequest"))

    local plat = rawget(_G, "Platform")
    if type(plat) == "table" then
      _patchPlatformTable(plat)
      local mt = getmetatable(plat)
      if type(mt) == "table" and mt ~= plat then _patchPlatformTable(mt) end
      if type(plat.getInstance) == "function" then
        local okI, inst = pcall(plat.getInstance, plat)
        if okI and inst ~= nil then
          if type(inst) == "table" and inst ~= plat then _patchPlatformTable(inst)
          elseif type(inst) == "userdata" and type(debug) == "table" and type(debug.getmetatable) == "function" then
            local imt = debug.getmetatable(inst)
            if type(imt) == "table" then _patchPlatformTable(imt) end
          end
        end
      end
    elseif type(plat) == "userdata" and type(debug) == "table" and type(debug.getmetatable) == "function" then
      local mt = debug.getmetatable(plat)
      if type(mt) == "table" then _patchPlatformTable(mt) end
    end

    if type(rawget(_G, "reload")) == "function" then
)LUA",
        R"LUA(      _patchMethodOnce(_G, "reload", _wrappedReloadFns, function(origReload)
        return function(...)
          local r1, r2 = origReload(...)
          if type(_sweepLoaded) == "function" then pcall(_sweepLoaded) end
          return r1, r2
        end
      end)
    end

    if type(rawget(_G, "restartGame")) == "function" then _G.restartGame = _wrapRestartFunction(_G.restartGame) end
    local appTbl = rawget(_G, "Application")
    if type(appTbl) == "table" and type(appTbl.restartGame) == "function" then
      appTbl.restartGame = _wrapRestartFunction(appTbl.restartGame)
    end
  end

  local function _inspectModule(modName, modVal)
    if type(modVal) == "table" then
      local norm = _normModName(modName)
      if norm == "system.Network" then _patchNetworkModule(modVal, true)
      elseif norm == "core.BindableData" then _patchBindableClass(modVal)
      elseif norm == "core.BaseProxy" or norm == "core.BaseProxy_TM" then _patchBaseProxyModule(modVal)
      elseif norm == "utils.SDKUtil" then _patchSDKUtilTable(modVal)
      elseif norm == "game.dbReader.PayReader" then _patchPayReaderTarget(modVal)
      elseif norm == "game.gamedata.UserData" or norm == "game.game_TM.gamedata_TM.UserData" then _patchUserDataModule(modVal)
      elseif norm == "system.Application" or norm == "Application" then
        if type(modVal.restartGame) == "function" then modVal.restartGame = _wrapRestartFunction(modVal.restartGame) end
      elseif string.find(norm, "Network$", 1) and norm ~= "system.NetworkUtil" then
        if type(rawget(modVal, "onBodyData")) == "function" and type(rawget(modVal, "sendMsg")) == "function" then
          _patchNetworkModule(modVal, false)
        end
      else
        local sup, depth = rawget(modVal, "super"), 0
        while type(sup) == "table" and depth < 8 do
          if rawget(sup, "_patchedGClientBindableResilience") or (type(sup.toString) == "function" and sup:toString() == "BindableData") then
            _patchBindableClass(modVal)
            break
          end
          sup, depth = rawget(sup, "super"), depth + 1
        end
      end
    end
    _syncRuntimeGlobals()
  end

  _sweepLoaded = function()
    if type(package) == "table" and type(package.loaded) == "table" then
      local bd = package.loaded["core.BindableData"] or package.loaded["core/BindableData"]
        or package.loaded["scripts/core/BindableData"] or package.loaded["scripts.core.BindableData"]
      if type(bd) == "table" then _patchBindableClass(bd) end
      for k, v in pairs(package.loaded) do
        if type(k) == "string" and type(v) == "table" then _inspectModule(k, v) end
      end
    end
    _syncRuntimeGlobals()
  end

  _G.__gclient_apply_net_resilience_sweep = _sweepLoaded
  _G.__gclient_rewrite_dead_staging_url = _rewriteDeadStagingUrl

  local origRequire = _G.require
  if type(origRequire) == "function" then
    _G.require = function(modName, ...)
      local res = origRequire(modName, ...)
      _inspectModule(modName, res)
      return res
    end
  end

  _sweepLoaded()
end
)LUA"
    };
    outCount = sizeof(kExtraChunks) / sizeof(kExtraChunks[0]);
    return kExtraChunks;
}

} // namespace gclient::bindings
