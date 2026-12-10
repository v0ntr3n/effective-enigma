module(..., seeall("lib.Class"), package.seeall)
network = require("system.Network")
_isloading = nil
isok = nil
_bindPropertyMap = nil
function toString(a)
  return "BindableData"
end
function ctor(a)
end
function bindSetter(a, b, c, d)
  if (d == nil or c == nil) then
    Logger.showWarning(a:toString() .. "bindSetter instance或者callback为nil")
    return
  end
  if (a._bindPropertyMap[b] == nil) then
    a._bindPropertyMap[b] = {}
  end
  local e = a._bindPropertyMap[b]
  e[d] = c
end
function unbindSetter(a, b, c)
  if (c == nil) then
    Logger.showFatal(a:toString() .. "unbindSetter instance为nil")
    return
  end
  local d = a._bindPropertyMap[b]
  if (d ~= nil) then
    if (d[c] == nil) then
      Logger.showWarning(string.format("unbindSetter 解绑一个没有绑定过的回调,dataName:%s, property:%s", a:toString(), b))
    else
      d[c] = nil
    end
  end
end
local _getterNameCache = {}
local _setterNameCache = {}
local function _getGetterName(k)
  local v = _getterNameCache[k]
  if not v then
    v = "getter_" .. tostring(k)
    _getterNameCache[k] = v
  end
  return v
end
local function _getSetterName(k)
  local v = _setterNameCache[k]
  if not v then
    v = "setter_" .. tostring(k)
    _setterNameCache[k] = v
  end
  return v
end
local function _fireBindMap(d, c)
  for e, f in pairs(d) do
    f(e, c)
  end
end
local function _invokeParseData(a, d)
  a:parseData(d)
end
function dobindCallback(a, b, c)
  local d = a._bindPropertyMap[b]
  if (d) then
    a._firingProps = a._firingProps or {}
    if a._firingProps[b] then
      return
    end
    a._firingProps[b] = true
    local ok, err = xpcall(_fireBindMap, debug.traceback, d, c)
    a._firingProps[b] = nil
    if not ok then
      error(err)
    end
  end
end
_onReceiveData = nil
function initdata(a, b)
  a._onReceiveData = b
  if (a._isloading == true) then
    return
  end
  Logger.showTrace(a:toString() .. "向后端拉取数据")
  local c = a:methodName()
  if c == "" or c == nil then
    a:onReceiveData()
  else
    network:ins():sendMsg(a:methodName(), function(b, c)
      a:onReceiveData(b, c)
    end, a:methodArgs())
  end
  a._isloading = true
end
function methodName(a)
  return ""
end
function methodArgs(a)
  return {}
end
function onReceiveData(a, b, c)
  Logger.showTrace(a:toString() .. "返回后端数据")
  local d = b
  local e, f = xpcall(_invokeParseData, debug.traceback, a, d)
  if not e and Logger and type(Logger.showError) == "function" then
    pcall(Logger.showError, a:toString() .. ":parseData error: " .. tostring(f))
  end
  Logger.showTrace(a:toString() .. "数据处理完毕")
  a._isloading = false
  a.isok = true
  local g = a._onReceiveData
  a._onReceiveData = nil
  if (g ~= nil) then
    g()
  end
end
function resetState(a)
  local b = a:methodName()
  if b == "" or b == nil then
    return
  end
  a._isloading = false
  a.isok = false
end
function isFunctionOpen(a)
  return true
end
function new(a, b)
  local c = {}
  setmetatable(c, { __index = a })
  c.__type = "object"
  c._bindPropertyMap = {}
  c._isloading = false
  c.isok = false
  local d = a:methodName()
  if d == "" or d == nil then
    c.isok = true
  end
  c:_dealGetterAndSetterMap()
  local e = {}
  local f = {
    __index = function(a, b)
    if c._getterAndSetterMap[b] then
      local d = a[e][_getGetterName(b)]
      if d then
        return d(a[e])
      end
      return nil
    end
    return a[e][b]
  end,
    __newindex = function(a, b, d)
    if c._getterAndSetterMap[b] then
      local f = a[e][_getSetterName(b)]
      if f then
        f(a[e], d)
      else
        Logger.showFatal("不能修改没有setter的私有属性，key为" .. b)
      end
    else
      a[e][b] = d
    end
    a[e]:dobindCallback(b, d)
  end
  }
  local g = a.parseData
  if type(g) == "function" and g ~= parseData then
    c.parseData = function(a, b, ...)
      if type(b) ~= "table" then
        local e, f = xpcall(g, debug.traceback, a, b, ...)
        if e then
          return f
        end
        if Logger and type(Logger.showWarning) == "function" then
          pcall(Logger.showWarning, tostring(a:toString()) .. ":parseData ignored non-table payload (" .. tostring(b) .. ")")
        end
        return
      end
      return g(a, b, ...)
    end
  end
  local schema = rawget(a, "DEFAULT_SCHEMA") or a.DEFAULT_SCHEMA
  if type(schema) == "table" then
    for sk, sv in pairs(schema) do
      if c[sk] == nil then
        c[sk] = _copyVal(sv)
      end
    end
  end
  local h = {}
  h[e] = c
  setmetatable(h, f)
  h:ctor(b)
  if type(schema) == "table" then
    for sk, sv in pairs(schema) do
      if c[sk] == nil then
        c[sk] = _copyVal(sv)
      end
    end
  end
  return h
end
function parseData(a, b)
end
function getOpenSwitchEnums(a)
  return {}
end
function push2FixedTimeRefreshData(a)
  g.fixedTimeRefreshDataManager:regNeedRefreshData(a, a.fixedTimeRefreshData)
end
function unregFixedTimeRefreshData(a)
  g.fixedTimeRefreshDataManager:unregNeedRefreshData(a)
end
function fixedTimeRefreshData(a)
  Logger.showTrace("BindableData.fixedTimeRefreshData")
end
function push2FixedTimeRefreshNoDelay(a)
  g.fixedTimeRefreshDataManager:regNeedRefreshDataNoDelay(a, a.fixedTimeRefreshNoDelay)
end
function unregFixedTimeRefreshNoDelay(a)
  g.fixedTimeRefreshDataManager:unregNeedRefreshDataNoDelay(a)
end
function fixedTimeRefreshNoDelay(a)
  Logger.showTrace("BindableData.fixedTimeRefreshNoDelay")
end
local function _copyVal(a, b)
  if type(a) ~= "table" then
    return a
  end
  b = b or {}
  if b[a] then
    return b[a]
  end
  local c = {}
  b[a] = c
  for d, e in pairs(a) do
    c[_copyVal(d, b)] = _copyVal(e, b)
  end
  return c
end
local function _emitPropNote(a, b, c, d, e)
  local f = (type(b) == "function") and b(a) or b
  if type(f) ~= "string" or f == "" or type(rawget(_G, "sendNotification")) ~= "function" then
    return
  end
  local g = rawget(_G, "g")
  if type(g) == "table" then
    local h = (((type(a) == "table" and a._isTM) or g.isTM) and g.noteConst_TM) or g.noteConst
    if type(h) == "table" and h[f] ~= nil then
      f = h[f]
    end
  end
  sendNotification(f, c, d, e)
end
local function _unwrapRaw(a)
  if getmetatable(a) then
    for b, c in pairs(a) do
      if type(b) == "table" and type(c) == "table" and c.__type == "object" then
        return c
      end
    end
  end
  return a
end
function define(a, b, c)
  local d = getfenv(1)
  local e, f, g = a, b, c
  if type(a) == "table" and b == nil and a.__type ~= "class" then
    g = a
    e = d:extend(g.className or g.name or g.toString or "DeclarativeBindableData")
    e._M = e
    if type(package) == "table" and type(package.seeall) == "function" then
      package.seeall(e)
    end
    f = g.props or g.fields or {}
  elseif type(b) == "table" and b._meta ~= nil and g == nil then
    g = b._meta
  end
  assert(type(e) == "table", "BindableData.define: targetClass must be a table")
  if type(g) == "table" then
    local h = g.toString or (rawget(e, "toString") == nil and g.name or nil)
    if type(h) == "string" then
      e.toString = function()
        return h
      end
    end
    if g.rpc ~= nil then
      local i = g.rpc
      e.methodName = function(a)
        if i == false then
          return nil
        end
        if type(i) == "function" then
          return i(a)
        end
        local b = rawget(_G, "g")
        local c = type(b) == "table" and ((((a and a._isTM) or b.isTM) and b.netConst_TM) or b.netConst) or nil
        return (type(c) == "table" and c[i] ~= nil) and c[i] or i
      end
    end
    if g.rpcArgs ~= nil then
      local j = g.rpcArgs
      e.methodArgs = function(a)
        return type(j) == "function" and j(a) or _copyVal(j)
      end
    end
    local k = g.openSwitches or g.switches or (g.switch and { g.switch } or nil)
    if type(k) == "table" then
      e.getOpenSwitchEnums = function(a)
        local b, c = rawget(_G, "g"), {}
        local d = type(b) == "table" and ((((a and a._isTM) or b.isTM) and b.openSwitchConst_TM) or b.openSwitchConst) or nil
        for e = 1, #k do
          c[e] = (type(d) == "table" and d[k[e]] ~= nil) and d[k[e]] or k[e]
        end
        return c
      end
    end
    if type(g.isFunctionOpen) == "function" then
      e.isFunctionOpen = g.isFunctionOpen
    elseif type(g.isFunctionOpen) == "boolean" then
      local l = g.isFunctionOpen
      e.isFunctionOpen = function()
        return l
      end
    end
    if g.zeroRefresh == true and rawget(e, "fixedTimeRefreshData") == nil then
      e.fixedTimeRefreshData = function(a)
        a:resetState()
        a:initdata()
      end
    elseif type(g.fixedTimeRefreshData) == "function" then
      e.fixedTimeRefreshData = g.fixedTimeRefreshData
    end
  end
  if type(f) ~= "table" then
    return e
  end
  local m = {}
  if #f > 0 then
    for n = 1, #f do
      m[#m + 1] = type(f[n]) == "string" and { name = f[n] } or f[n]
    end
  else
    for o, p in pairs(f) do
      if type(o) == "string" and o ~= "_meta" then
        if type(p) == "table" and (p.default ~= nil or p.getter ~= nil or p.setter ~= nil or p.note ~= nil or p.getMethod ~= nil or p.setMethod ~= nil or p.onChange ~= nil or p.readonly ~= nil or p.virtual ~= nil or p.notifyAlways ~= nil) then
          local q = _copyVal(p)
          q.name = o
          m[#m + 1] = q
        else
          m[#m + 1] = { name = o, default = p }
        end
      end
    end
    table.sort(m, function(a, b)
      return a.name < b.name
    end)
  end
  local r, s = {}, {}
  for t = 1, #m do
    local u = m[t]
    local v = u.name
    local w = string.gsub(v, "^_+", "")
    local x = (w ~= "" and (string.upper(string.sub(w, 1, 1)) .. string.sub(w, 2)) or v)
    local y = u.backingKey or ("_" .. v)
    local z = (u.virtual == true) or (u.readonly == true) or (type(u.getter) == "function") or (type(u.setter) == "function")
    if z then
      r[#r + 1] = v
      if u.default ~= nil then
        s[#s + 1] = { key = y, val = u.default, raw = true }
      end
      if u.getter ~= false then
        e["getter_" .. v] = (type(u.getter) == "function") and u.getter or function(a)
          return a[y]
        end
      end
      if not u.readonly and u.setter ~= false then
        local A, B, C, D = type(u.setter) == "function" and u.setter or nil, u.onChange, u.note, u.notifyAlways == true
        e["setter_" .. v] = function(a, b)
          local c = a[y]
          if A then
            A(a, b, c)
          else
            a[y] = b
          end
          if D or c ~= b then
            if type(B) == "function" then
              B(a, b, c)
            end
            _emitPropNote(a, C, b, c, v)
          end
        end
      end
    elseif u.default ~= nil then
      s[#s + 1] = { key = v, val = u.default, raw = false }
    end
    if u.getter ~= false then
      local E = type(u.getMethod) == "string" and u.getMethod or ("get" .. x)
      if rawget(e, E) == nil then
        e[E] = function(a)
          return a[v]
        end
      end
    end
    if not u.readonly and u.setter ~= false then
      local F = type(u.setMethod) == "string" and u.setMethod or ("set" .. x)
      if rawget(e, F) == nil then
        local G, H, I = u.onChange, u.note, u.notifyAlways == true
        e[F] = z and function(a, b)
          a[v] = b
        end or function(a, b)
          local c = a[v]
          a[v] = b
          if I or c ~= b then
            if type(G) == "function" then
              G(a, b, c)
            end
            _emitPropNote(a, H, b, c, v)
          end
        end
      end
    end
  end
  if #r > 0 then
    local J = e.getGetterAndSetterList
    e.getGetterAndSetterList = function(a)
      local b, c = {}, {}
      for d, e in ipairs((type(J) == "function" and J(a)) or {}) do
        b[#b + 1] = e
        c[e] = true
      end
      for f = 1, #r do
        if not c[r[f]] then
          b[#b + 1] = r[f]
          c[r[f]] = true
        end
      end
      return b
    end
  end
  if #s > 0 then
    local K = rawget(e, "ctor") or (e.super and e.super.ctor) or nil
    e.ctor = function(a, ...)
      local b = _unwrapRaw(a)
      for c = 1, #s do
        local d = s[c]
        if b[d.key] == nil then
          rawset(b, d.key, _copyVal(d.val))
        end
      end
      if type(K) == "function" then
        K(a, ...)
      end
    end
  end
  return e
end
function ensureDefaults(a, schema)
  if type(schema) ~= "table" then
    return a
  end
  local raw = _unwrapRaw(a)
  for k, v in pairs(schema) do
    if raw[k] == nil then
      raw[k] = _copyVal(v)
    end
  end
  return a
end
