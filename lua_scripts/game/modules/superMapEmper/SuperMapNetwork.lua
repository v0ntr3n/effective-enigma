module(..., seeall("lib.Class"), package.seeall)
kETClosedEvent = 'SuperMapNetwork.onClosed'
mToken = nil
mOffset = nil
mId = nil
mContext = nil
mConn = nil
_ins = nil
_timestamp_map = nil
_timestamp_last_send = nil
log_print = nil
function ins(self)
  _ins = _ins or self:new()
  return _ins
end
function ctor(self)
  self.mToken = "0"
  self.mOffset = 0
  self.mId = 1
  self.mContext = {}
  self._timestamp_map = {}
  self.log_print = {}
end
function connect(self, host, port)
  print("connect --", host, port)
  self.host = host
  self.mConn = CNetwork:sharedNetwork():newConnection()
  self.mConn:registerBodyFunc(function(body, head)
    self:onBodyData(body, head)
  end)
  self.mConn:registerCloseFunc(function()
    self:onClosed()
  end)
  return self.mConn:connect(host, port)
end
function onBodyData(self, body, head)
  local data = body
  local zipped, multi = string.byte(head, 6, 7)
  if zipped ~= 0 then
    data = GameUtil:unzipData(body)
  end
  data = amf3.decode(data)
  local rets = {}
  if multi ~= 0 then
    for i = 1, #data.ret do
      if (type(data.ret[i]) == "table") then
        rets[i] = data.ret[i]
      else
        rets[i] = amf3.decode(data.ret[i])
      end
    end
  else
    rets[1] = data
  end
  if (data.token ~= nil) then
    self.mToken = data.token
  end
  if (#rets == 0) then
    Logger.showFatal("onBodyData rets 不合法")
  end
  for i = 1, #rets do
    Logger.showTrace("this is ret:")
    local ret = rets[i]
    if g.isDebug then
      g.util.dump(ret)
    end
    if ret.err ~= "ping" then
      self._timestamp_last_send = nil
      local callbackName = ret.callback.callbackName
      local context = self.mContext[callbackName]
      if ret.err == "ok" and context ~= nil then
        if g.isQASimulation then
          table.insert(self.log_print, { callbackName = ret })
        end
        local callback = context[1]
        local args = context[2]
        if context and context[3] == nil then
          self.mContext[callbackName] = nil
          self._timestamp_map[callbackName] = nil
          if g.isDebug then
            print("server =======SuperMapNetwork=========> clint", callbackName)
          end
        end
        callback(ret.ret, args)
        g.loadingManager:hideDataLoading(callbackName)
        print("Loading+=========2", callbackName)
      else
        print(string.format("callbackName:%s, err:%s", callbackName, ret.err))
        if (ret.err ~= "ok") then
          g.loadingManager:hideDataLoading(callbackName)
          local msg = string.format("SuperMapNetwork==callbackName: %s\nhost:%s\npid:%s\ntoken:%s\nerr: %s", callbackName, self.host, g.pid, self.mToken, ret.err)
          CCMessageBox(msg, lang("translate_1295") .. ret.err)
          if context and context[3] == nil then
            self.mContext[callbackName] = nil
            self._timestamp_map[callbackName] = nil
          end
        end
      end
    end
  end
end
function onClosed(self)
  sendNotification(g.superMapEmperConst.CC_NOTE_NETWORKCLOSED)
  self.mConn = nil
  self._timestamp_map = {}
  self._timestamp_last_send = nil
  if self.mContext[kETClosedEvent] ~= nil then
    local context = self.mContext[kETClosedEvent]
    context[1]()
  end
end
function sendMsg(self, method, callback, args, isNotShowLoading)
  if self.mConn == nil then
    self.msgs_unused = self.msgs_unused or {}
    local t = { method, callback, args, isNotShowLoading }
    table.insert(self.msgs_unused, t)
    g.loadingManager:hideSwitchLoading()
    g.loadingManager:hideDataLoading()
    if (#self.msgs_unused > 1) then
      return
    end
    return
  end
  self.mId = self.mId + 1
  local callbackName = method .. '_' .. self.mId
  if isNotShowLoading ~= true then
    g.loadingManager:showDataLoading(callbackName)
    print("Loading+=========1", callbackName)
  end
  local request = {
    method = method,
    args = args or {},
    token = self.mToken,
    callback = { callbackName = callbackName }
  }
  self.mContext[callbackName] = { callback, args, nil, request }
  self._timestamp_map[callbackName] = os.time()
  self._timestamp_last_send = os.time()
  local data = amf3.encode(request)
  self.mConn:send(data, true)
  if (g.isDebug) then
    print("clint =======SuperMapNetwork=========> server", callbackName, g.util:tableToString(args))
  end
end
function close(self)
  if self.mConn ~= nil then
    local mConn = self.mConn
    self.mConn = nil
    mConn:close()
  end
end
function regPushCallback(self, method, callback)
  if self.mContext[method] ~= nil then
    Logger.showFatal(string.format("callback:%s already exits", method))
    return
  end
  self.mContext[method] = { callback, {}, true }
end
function removePushCallback(self, method)
  if self.mContext[method] == nil then
    Logger.showFatal(string.format("callback:%s is not exits", method))
    return
  end
  self.mContext[method] = nil
end
