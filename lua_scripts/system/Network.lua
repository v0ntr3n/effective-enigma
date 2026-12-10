module(...,seeall("lib.Class"),package.seeall)STATE_DISCONNECTED="DISCONNECTED"STATE_CONNECTING="CONNECTING"
STATE_CONNECTED="CONNECTED"STATE_CLOSING="CLOSING"STATE_DISPOSED="DISPOSED"kETClosedEvent="Network.onClosed"
DEFAULT_HEADER_SIZE=8 mToken=nil mOffset=nil mId=nil mHost=nil mPort=nil mState=nil mContext=nil mConn=nil
_ins=nil _timestamp_map=nil _timestamp_last_send=nil _lastSendTime=nil _lastRecvTime=nil
_awaitingPongSince=nil _connSeq=nil log_print=nil local _bootstrapConfigProbed=false local _cachedBootstrapConfig=nil
local function _trimString(val)if type(val)~="string"then return nil end local trimmed=string.match(val,"^%s*(.-)%s*$")
if trimmed==""then return nil end return trimmed end local function _parseValidPort(val)local num=tonumber(val)
if num==nil then return nil end num=math.floor(num)if num<1 or num>65535 then return nil end return num
end local function _safeTraceback(errObj)local msg=tostring(errObj)if type(debug)=="table"and type(debug.traceback)=="function"then
local ok,tb=pcall(debug.traceback,msg,2)if ok and type(tb)=="string"then msg=tb end end if Logger and type(Logger.showError)=="function"then
pcall(Logger.showError,msg,"Network")elseif type(print)=="function"then pcall(print,"[Network] "..msg)end
return msg end local function _resolveAmf3()if type(_G.amf3)=="table"then return _G.amf3 end if type(package)=="table"and type(package.loaded)=="table"then
return package.loaded.amf3 or package.loaded["scripts/amf3"]end return nil end local function _loadBootstrapConfigTable()
local gTbl=rawget(_G,"g")local direct=rawget(_G,"BootstrapConfig")or(type(gTbl)=="table"and(gTbl.bootstrapConfig or gTbl.BootstrapConfig))
if type(direct)=="table"then return direct end if type(package)=="table"and type(package.loaded)=="table"then
local loaded=package.loaded["config.BootstrapConfig"]or package.loaded["config/BootstrapConfig"]or package.loaded["scripts/config/BootstrapConfig"]
or package.loaded["BootstrapConfig"]or package.loaded["scripts/BootstrapConfig"]if type(loaded)=="table"then
return loaded end end if not _bootstrapConfigProbed then _bootstrapConfigProbed=true local reqFn=rawget(_G,"ori_require")or require
if type(reqFn)=="function"then local candidates={"config.BootstrapConfig","BootstrapConfig",}for i=1,#candidates do
local ok,mod=pcall(reqFn,candidates[i])if ok and type(mod)=="table"then _cachedBootstrapConfig=mod return mod
end end end end return _cachedBootstrapConfig end local function _readEnvVar(name)if type(os)=="table"and type(os.getenv)=="function"then
local ok,val=pcall(os.getenv,name)if ok and type(val)=="string"then return _trimString(val)end end return nil
end function ins(self)if _ins==nil or rawget(_ins,"_isDisposed")==true then _ins=self:new()end return _ins
end function _newLazyContextMap(self)local netSelf=self local inEnsure={}return setmetatable({},{__index=function(t,cbKey)
if type(cbKey)=="string"and not inEnsure[cbKey]and not netSelf._isDisposed and netSelf:_isPrimaryNetwork()then
local lba=package.loaded["bootstrap.LazyBootAccelerator"]or package.loaded["bootstrap/LazyBootAccelerator"]
if lba and lba.ensurePushTargets and not(lba.isSuppressed and lba.isSuppressed())then inEnsure[cbKey]=true
pcall(lba.ensurePushTargets,cbKey)inEnsure[cbKey]=nil return rawget(t,cbKey)end end return nil end,})end
function ctor(self)self.mToken="0"self.mOffset=0 self.mId=1 self.mHost=nil self.mPort=nil self.mState=STATE_DISCONNECTED
self.mContext=self:_newLazyContextMap()self.mConn=nil self.msgs_unused=nil self._timestamp_map={}self._timestamp_last_send=nil
self._lastSendTime=nil self._lastRecvTime=nil self._awaitingPongSince=nil self._connSeq=0 self._rpcSeq=0
self._isDisposed=false self._suppressCloseCallback=false self._suppressReconnectOnce=false self._inOnClosed=false
self.log_print={}end function _isPrimaryNetwork(self)local gTbl=rawget(_G,"g")if type(gTbl)~="table"then
return self==_ins end return gTbl.network==nil or gTbl.network==self end
function _isRestartingGame(self)if type(package)=="table"and type(package.loaded)=="table"then local rp=package.loaded["game/modules/reconnect/ReconnectProxy"]
or package.loaded["game.modules.reconnect.ReconnectProxy"]if type(rp)=="table"then local rpIns=rawget(rp,"_ins")
if type(rpIns)=="table"and rpIns.is_restartGame==true then return true end end end return false end
function _getSafetyRadarProxy(self)local cached=rawget(self,"SafetyRadarProxy")if type(cached)=="table"then
return cached end if type(package)=="table"and type(package.loaded)=="table"then local mod=package.loaded["game/modules/safetyRadar/SafetyRadarProxy"]
or package.loaded["game.modules.safetyRadar.SafetyRadarProxy"]if type(mod)=="table"and type(rawget(mod,"_ins"))=="table"then
return rawget(mod,"_ins")end end local ok,mod=pcall(require,"game.modules.safetyRadar.SafetyRadarProxy")
if ok and type(mod)=="table"and type(mod.ins)=="function"then local okIns,srIns=pcall(mod.ins,mod)if okIns and type(srIns)=="table"then
self.SafetyRadarProxy=srIns return srIns end end return nil end
function _refreshOldestSendTimestamp(self)if type(self._timestamp_map)~="table"then self._timestamp_last_send=nil
return nil end local oldest=nil for _,ts in pairs(self._timestamp_map)do if type(ts)=="number"and(oldest==nil or ts<oldest)then
oldest=ts end end self._timestamp_last_send=oldest return oldest end
function _safeHideDataLoading(self,key)if not self:_isPrimaryNetwork()then return end local gTbl=rawget(_G,"g")
local lm=type(gTbl)=="table"and gTbl.loadingManager or nil if type(lm)~="table"then return end if key~=nil then
if type(lm.hideDataLoading)=="function"then pcall(lm.hideDataLoading,lm,key)end if type(lm._dataLoadingKeyMap)=="table"and lm._dataLoadingKeyMap[key]~=nil then
lm._dataLoadingKeyMap[key]=nil end else if type(lm.hideDataLoading)=="function"then pcall(lm.hideDataLoading,lm)
end end end function resolveEndpoint(self,host,port)local cfg=_loadBootstrapConfigTable()local overrideHost=nil
local overridePort=nil if type(cfg)=="table"then overrideHost=_trimString(cfg.KESTREL_GAME_HOST)or _trimString(cfg.gameHost)
or _trimString(cfg.kestrelGameHost)overridePort=_parseValidPort(cfg.KESTREL_GAME_PORT)or _parseValidPort(cfg.gamePort)
or _parseValidPort(cfg.kestrelGamePort)end if overrideHost==nil then overrideHost=_trimString(rawget(_G,"KESTREL_GAME_HOST"))or _readEnvVar("KESTREL_GAME_HOST")
end if overridePort==nil then overridePort=_parseValidPort(rawget(_G,"KESTREL_GAME_PORT"))or _parseValidPort(_readEnvVar("KESTREL_GAME_PORT"))
end if overrideHost~=nil then local splitHost,splitPort=string.match(overrideHost,"^([^:]+):(%d+)$")if splitHost~=nil then
overrideHost=_trimString(splitHost)if overridePort==nil then overridePort=_parseValidPort(splitPort)end
end end local resolvedHost=_trimString(host)local resolvedPort=_parseValidPort(port)local overridden=false
local isLoopbackTarget=(resolvedHost=="127.0.0.1"or resolvedHost=="localhost"or resolvedHost=="::1")local hasAuthoritativeLoopback=isLoopbackTarget and resolvedPort~=nil
if overrideHost~=nil then if not hasAuthoritativeLoopback or overrideHost~="127.0.0.1"then if resolvedHost~=overrideHost then
overridden=true end resolvedHost=overrideHost end elseif overridePort~=nil and resolvedHost==nil then
resolvedHost="127.0.0.1"overridden=true end if overridePort~=nil then if not hasAuthoritativeLoopback or overridePort~=8160 then
if resolvedPort~=overridePort then overridden=true end resolvedPort=overridePort end end return resolvedHost,resolvedPort,overridden
end function _detachAndCloseConn(self)local prevConn=self.mConn self.mConn=nil self._connSeq=(self._connSeq or 0)+1
if prevConn~=nil then local prevSuppress=self._suppressCloseCallback self._suppressCloseCallback=true
pcall(function()if type(prevConn.close)=="function"then prevConn:close()end end)self._suppressCloseCallback=prevSuppress
end end function connect(self,host,port)self._isDisposed=false self._suppressCloseCallback=false self._suppressReconnectOnce=false
local resolvedHost,resolvedPort,overridden=self:resolveEndpoint(host,port)if resolvedHost==nil or resolvedPort==nil then
if Logger and type(Logger.showWarning)=="function"then pcall(Logger.showWarning,string.format(
"Network:connect invalid endpoint host=%s port=%s",tostring(host),tostring(port)))end self.mState=STATE_DISCONNECTED
return false end if self.mConn~=nil then self:_detachAndCloseConn()end self.mHost=resolvedHost self.mPort=resolvedPort
self.host=resolvedHost self.port=resolvedPort local gTbl=rawget(_G,"g")if self:_isPrimaryNetwork()and type(gTbl)=="table"then
gTbl.host=resolvedHost end if overridden and Logger and type(Logger.showTrace)=="function"then pcall(Logger.showTrace,string.format(
"Network:connect BootstrapConfig override (%s:%s -> %s:%d)",tostring(host),tostring(port),resolvedHost,resolvedPort))
end if CNetwork==nil or type(CNetwork.sharedNetwork)~="function"then self.mState=STATE_DISCONNECTED
return false end local sharedNet=CNetwork:sharedNetwork()if sharedNet==nil or type(sharedNet.newConnection)~="function"then
self.mState=STATE_DISCONNECTED return false end local conn=sharedNet:newConnection()if conn==nil then
self.mState=STATE_DISCONNECTED return false end self._connSeq=(self._connSeq or 0)+1 local mySeq=self._connSeq
self.mState=STATE_CONNECTING self.mConn=conn if type(conn.setHeaderSize)=="function"then pcall(conn.setHeaderSize,conn,DEFAULT_HEADER_SIZE)
end conn:registerBodyFunc(function(body,head)if self._isDisposed or self._connSeq~=mySeq or self.mConn~=conn then
return end self:onBodyData(body,head)end)conn:registerCloseFunc(function()if self._isDisposed or self._connSeq~=mySeq or self._suppressCloseCallback then
return end self:onClosed()end)local okConn,connected=xpcall(function()return conn:connect(resolvedHost,resolvedPort)
end,_safeTraceback)if not okConn or connected~=true then self:_detachAndCloseConn()self.mState=STATE_DISCONNECTED
return false end local now=os.time()self.mState=STATE_CONNECTED self._lastSendTime=now self._lastRecvTime=now
self._awaitingPongSince=nil if self:_isPrimaryNetwork()and type(gTbl)=="table"and gTbl.networkUtil and type(gTbl.networkUtil.start)=="function"then
pcall(gTbl.networkUtil.start,gTbl.networkUtil)end return true end
function reConnect(self,host,port)local gTbl=rawget(_G,"g")local targetHost=host or self.mHost or(type(gTbl)=="table"and type(gTbl.server)=="table"and gTbl.server.host)
local targetPort=port or self.mPort or(type(gTbl)=="table"and type(gTbl.server)=="table"and gTbl.server.port)
if self:_isPrimaryNetwork()and type(gTbl)=="table"and gTbl.networkUtil and type(gTbl.networkUtil.stop)=="function"then
pcall(gTbl.networkUtil.stop,gTbl.networkUtil)end if self.mConn~=nil then self:_detachAndCloseConn()end
self._timestamp_last_send=nil self._awaitingPongSince=nil self.mState=STATE_DISCONNECTED return self:connect(targetHost,targetPort)
end reconnect=reConnect function sendHeartbeat(self)if self._isDisposed or self.mConn==nil or self.mState~=STATE_CONNECTED then
return false end local amf3Mod=_resolveAmf3()if type(amf3Mod)~="table"or type(amf3Mod.encode)~="function"then
return false end local pingReq={method="user.ping",args={},token=self.mToken or"0",callback={callbackName="user.ping"},
}local okEnc,encoded=pcall(amf3Mod.encode,pingReq)if not okEnc or type(encoded)~="string"or#encoded==0 then
return false end local conn=self.mConn if conn==nil then return false end local okSend,sent=pcall(conn.send,conn,encoded,true)
if not okSend or sent==false then return false end local now=os.time()self._lastSendTime=now if self._awaitingPongSince==nil then
self._awaitingPongSince=now end return true end
function onClosed(self)if self._isDisposed or self._suppressCloseCallback or self._inOnClosed then return
end if self:_isRestartingGame()then self:dispose(true)return end self._inOnClosed=true local suppressReconnect=self._suppressReconnectOnce
self._suppressReconnectOnce=false local gTbl=rawget(_G,"g")local isPrimary=self:_isPrimaryNetwork()if isPrimary and type(gTbl)=="table"
and gTbl.networkUtil and type(gTbl.networkUtil.stop)=="function"then pcall(gTbl.networkUtil.stop,gTbl.networkUtil)
end self.mConn=nil self.mState=STATE_DISCONNECTED self._timestamp_map={}self._timestamp_last_send=nil
self._awaitingPongSince=nil if type(self.mContext)=="table"and type(self.mContext[kETClosedEvent])=="table"then
local closeListener=self.mContext[kETClosedEvent][1]if type(closeListener)=="function"then xpcall(closeListener,_safeTraceback)
end end if isPrimary and type(gTbl)=="table"then if gTbl.mainData and type(gTbl.mainData.networkCloseResetDatas)=="function"then
xpcall(function()gTbl.mainData:networkCloseResetDatas()end,_safeTraceback)end if type(sendNotification)=="function"and gTbl.noteConst and gTbl.noteConst.NETWORK_CLOSE~=nil then
xpcall(function()sendNotification(gTbl.noteConst.NETWORK_CLOSE)end,_safeTraceback)end end local firstPendingName=nil
local firstPendingSeq=nil if type(self.mContext)=="table"then for name,context in pairs(self.mContext)do
if type(context)=="table"and context[3]==nil then if isPrimary then self:_safeHideDataLoading(name)end
local seq=context._seq or math.huge if firstPendingName==nil or seq<firstPendingSeq then firstPendingName=name
firstPendingSeq=seq end end end end if isPrimary and firstPendingName~=nil and not suppressReconnect then
local lm=type(gTbl)=="table"and gTbl.loadingManager or nil if type(lm)=="table"then if type(lm.hideSwitchLoading)=="function"then
pcall(lm.hideSwitchLoading,lm)end if type(lm.hideDataLoading)=="function"then pcall(lm.hideDataLoading,lm)
end end self._inOnClosed=false self:goReconnect("onClosed:"..tostring(firstPendingName))return end self._inOnClosed=false
end function onBodyData(self,body,head)if self._isDisposed then return end local now=os.time()self._lastRecvTime=now
self._awaitingPongSince=nil local zipped,multi=0,0 if type(head)=="string"and#head>=7 then zipped,multi=string.byte(head,6,7)
end local payload=body if zipped~=nil and zipped~=0 then if type(body)~="string"or#body==0 or GameUtil==nil or type(GameUtil.unzipData)~="function"then
if Logger and type(Logger.showWarning)=="function"then pcall(Logger.showWarning,"Network:onBodyData cannot unzip compressed frame")
end return end local okUnzip,unzipped=xpcall(function()return GameUtil:unzipData(body)end,_safeTraceback)
if not okUnzip or type(unzipped)~="string"or#unzipped==0 then return end payload=unzipped end local amf3Mod=_resolveAmf3()
local data=payload if type(payload)~="table"then if type(payload)~="string"or#payload==0 or type(amf3Mod)~="table"or type(amf3Mod.decode)~="function"then
return end local okDec,decoded=xpcall(function()return amf3Mod.decode(payload)end,_safeTraceback)if not okDec or type(decoded)~="table"then
return end data=decoded end local rets={}if multi~=nil and multi~=0 then if type(data.ret)~="table"then
return end for i=1,#data.ret do local subItem=data.ret[i]if type(subItem)=="table"then rets[#rets+1]=subItem
elseif type(subItem)=="string"and#subItem>0 and type(amf3Mod)=="table"then local okSub,subDecoded=xpcall(function()
return amf3Mod.decode(subItem)end,_safeTraceback)if okSub and type(subDecoded)=="table"then rets[#rets+1]=subDecoded
end end end else rets[1]=data end if data.token~=nil then self.mToken=data.token end local gTbl=rawget(_G,"g")
local isPrimary=self:_isPrimaryNetwork()if isPrimary and type(data.time)=="number"then self.mOffset=data.time-os.time()
if type(gTbl)=="table"and gTbl.timeManager and type(gTbl.timeManager.setOffset)=="function"then pcall(gTbl.timeManager.setOffset,gTbl.timeManager,self.mOffset)
end end if#rets==0 then if Logger and type(Logger.showFatal)=="function"then pcall(Logger.showFatal,"onBodyData rets 不合法")
end return end for i=1,#rets do if Logger and type(Logger.showTrace)=="function"then pcall(Logger.showTrace,"this is ret:")
end local ret=rets[i]if type(ret)=="table"then if type(gTbl)=="table"and gTbl.isDebug and gTbl.util and type(gTbl.util.dump)=="function"then
pcall(gTbl.util.dump,ret)end if ret.err~="ping"then if data.token==nil and ret.token~=nil then self.mToken=ret.token
end if isPrimary and data.time==nil and type(ret.time)=="number"then self.mOffset=ret.time-os.time()if type(gTbl)=="table"and gTbl.timeManager and type(gTbl.timeManager.setOffset)=="function"then
pcall(gTbl.timeManager.setOffset,gTbl.timeManager,self.mOffset)end end local callbackName=type(ret.callback)=="table"and ret.callback.callbackName or nil
local context=(callbackName~=nil and type(self.mContext)=="table")and self.mContext[callbackName]or nil
if ret.err=="ok"and context~=nil then if type(gTbl)=="table"and gTbl.isQASimulation and type(self.log_print)=="table"then
table.insert(self.log_print,{callbackName=ret})end local callback=context[1]local args=context[2]if context[3]==nil then
self.mContext[callbackName]=nil if type(self._timestamp_map)=="table"then self._timestamp_map[callbackName]=nil
end self:_refreshOldestSendTimestamp()if type(gTbl)=="table"and gTbl.isDebug then print("server ================> clint",callbackName)
end end if type(callback)=="function"then xpcall(function()callback(ret.ret,args)end,_safeTraceback)end
self:_safeHideDataLoading(callbackName)elseif ret.err=="ok"and(callbackName=="user.stat"or callbackName=="user.guideEvent")then
else print(string.format("callbackName:%s, err:%s",tostring(callbackName),tostring(ret.err)))if ret.err~="ok"then
if type(gTbl)=="table"and gTbl.loadingManager then
if type(gTbl.loadingManager.hideSwitchLoading)=="function"then pcall(gTbl.loadingManager.hideSwitchLoading,gTbl.loadingManager)end
if type(gTbl.loadingManager.hideDataLoading)=="function"then
for _,lk in ipairs({"heroLegendOpen","copyProxyFightById","fetchFresherReward","heroGoldTaskContribute","leaveAndEnterTeam","showLoginProtect"})do
pcall(gTbl.loadingManager.hideDataLoading,gTbl.loadingManager,lk)
end
end
end
if callbackName~=nil then self:_safeHideDataLoading(callbackName)if context and context[3]==nil then self.mContext[callbackName]=nil
if type(self._timestamp_map)=="table"then self._timestamp_map[callbackName]=nil end end end self:_refreshOldestSendTimestamp()
local errStr=tostring(ret.err)local cbStr=tostring(callbackName):gsub("_%d+$","")
local isMainCopyRpc=(cbStr=="copy.attack"or cbStr=="copy.pass"or cbStr=="copy.sweep"or cbStr=="ecopy.attack"or cbStr=="ecopy.pass"or cbStr=="ecopy.sweep")
local isTmCopyRpc=(cbStr=="timeMachineCopy.attack"or cbStr=="timeMachineCopy.pass"or cbStr=="timeMachineCopy.sweep"or cbStr=="timeMachineCopy.fetchPrize"or cbStr=="timeMachineCopy.fetchBoxReward"or cbStr=="tmCopy.attack"or cbStr=="tmCopy.pass"or cbStr=="tmCopy.sweep")
local isDotaRpc=(string.find(cbStr,"^dota%.")~=nil or string.find(cbStr,"^tmDota%.")~=nil)
if isDotaRpc and type(gTbl)=="table"then gTbl._autoDotaEnabled=false;gTbl._autoDotaInFlight=false;gTbl._autoTmDotaEnabled=false;gTbl._autoTmDotaInFlight=false end
if cbStr=="discount.buy"or cbStr=="mergeDiscount.buy"or cbStr=="discount.buyAll"or cbStr=="mergeDiscount.buyAll"then pcall(function()local p=require("game.modules.activity.actDiscount.ActivityDiscountProxy"):ins()if p then p._buyingAll=false end end)end
local isPillRpc=string.find(cbStr,"^pillCopy%.")~=nil
local isDgRpc=string.find(cbStr,"^darkGoldCopy%.")~=nil
local isStatueRpc=string.find(cbStr,"^statueCopy%.")~=nil
local autoNote=nil
local autoKey=nil
if isMainCopyRpc and((type(gTbl)=="table"and gTbl._autoCopyEnabled)or errStr=="not_enough_execution")then autoKey="_autoCopyEnabled";autoNote="AUTO_COPY_SKIP_DONE"
elseif isTmCopyRpc and(type(gTbl)=="table"and gTbl._autoTmCopyEnabled)then autoKey="_autoTmCopyEnabled";autoNote="AUTO_TM_COPY_SKIP_DONE";gTbl._autoCopyInFlight=false
elseif isPillRpc and(type(gTbl)=="table"and gTbl._autoPillCopyEnabled)then autoKey="_autoPillCopyEnabled";autoNote="AUTO_PILLCOPY_SKIP_DONE"
elseif isDgRpc and(type(gTbl)=="table"and gTbl._autoDarkGoldCopyEnabled)then autoKey="_autoDarkGoldCopyEnabled";autoNote="AUTO_DARKGOLDCOPY_SKIP_DONE"
elseif isStatueRpc and(type(gTbl)=="table"and gTbl._autoStatueCopyEnabled)then autoKey="_autoStatueCopyEnabled";autoNote="AUTO_STATUECOPY_SKIP_DONE"
end
if autoKey~=nil then
if type(gTbl)=="table"then
if gTbl.loadingManager and type(gTbl.loadingManager.hideSwitchLoading)=="function"then pcall(gTbl.loadingManager.hideSwitchLoading,gTbl.loadingManager)end
local wasAuto=gTbl[autoKey]
gTbl[autoKey]=false
if gTbl.alertSuspend and type(gTbl.alertSuspend.showAlert)=="function"then
local tip=(errStr=="not_enough_execution")and(wasAuto and"Auto PB dừng: Hết thể lực!"or"Không đủ thể lực!")or((errStr=="attack_limit_reached"or errStr=="no_attack_times")and"Auto PB dừng: Hết lượt đánh!"or("Auto PB dừng: "..errStr))
pcall(gTbl.alertSuspend.showAlert,gTbl.alertSuspend,tip)
end
end
if autoNote and type(sendNotification)=="function"then pcall(sendNotification,autoNote,{success=false,stopped=true,err=errStr})end
else
local hostVal=(type(gTbl)=="table"and gTbl.host)or self.mHost or""local pidVal=(type(gTbl)=="table"and gTbl.pid)or""
local msg=string.format("callbackName: %s\nhost:%s\npid:%s\ntoken:%s\nerr: %s",tostring(callbackName),
tostring(hostVal),tostring(pidVal),tostring(self.mToken),tostring(ret.err))local titlePrefix=type(lang)=="function"and lang("translate_1295")or"Error: "
if type(CCMessageBox)=="function"then pcall(CCMessageBox,msg,tostring(titlePrefix)..tostring(ret.err))end
end
elseif callbackName~=nil then self:_safeHideDataLoading(callbackName)self:_refreshOldestSendTimestamp()
end end end end end end function sendUnusedMsg(self)if self._isDisposed then return end if self.mConn==nil then
self:showReconnectPanel()return end local amf3Mod=_resolveAmf3()if type(amf3Mod)~="table"or type(amf3Mod.encode)~="function"then
return end local pendingInFlight={}if type(self.mContext)=="table"then for name,context in pairs(self.mContext)do
if type(context)=="table"and context[3]==nil and type(context[4])=="table"then pendingInFlight[#pendingInFlight+1]={
name=name,context=context,seq=context._seq or 0,}end end end table.sort(pendingInFlight,function(a,b)if a.seq~=b.seq then
return a.seq<b.seq end return tostring(a.name)<tostring(b.name)end)local queuedUnused=self.msgs_unused
self.msgs_unused=nil local now=os.time()local gTbl=rawget(_G,"g")for i=1,#pendingInFlight do local entry=pendingInFlight[i]
local reqTable=entry.context[4]reqTable["token"]=self.mToken local okEnc,data=xpcall(function()return amf3Mod.encode(reqTable)
end,_safeTraceback)if okEnc and type(data)=="string"and#data>0 then local conn=self.mConn if conn==nil then
self.msgs_unused=queuedUnused self:showReconnectPanel()return end local okSend,sent=pcall(conn.send,conn,data,true)
if not okSend or sent==false then self.msgs_unused=queuedUnused self:showReconnectPanel()return end self._timestamp_map[entry.name]=now
self._lastSendTime=now if self:_isPrimaryNetwork()and type(gTbl)=="table"and gTbl.loadingManager and type(gTbl.loadingManager.showDataLoading)=="function"
and entry.context._showLoading==true then pcall(gTbl.loadingManager.showDataLoading,gTbl.loadingManager,entry.name)
end end end self:_refreshOldestSendTimestamp()if self:_isPrimaryNetwork()and type(gTbl)=="table"and gTbl.networkUtil and type(gTbl.networkUtil.start)=="function"then
pcall(gTbl.networkUtil.start,gTbl.networkUtil)end if type(queuedUnused)=="table"then for i=1,#queuedUnused do
local msg=queuedUnused[i]if self.mConn==nil then local remaining={}for j=i,#queuedUnused do remaining[#remaining+1]=queuedUnused[j]
end self.msgs_unused=remaining self:showReconnectPanel()return end if type(msg)=="table"then self._activeBindableDataOwner=msg._bdOwner;self._activeBindableDataErrorCb=msg._bdErrCb;self._activeProxyRequestOwner=msg._proxyOwner;self._activeProxyRequestGen=msg._proxyGen;self:sendMsg(msg[1],msg[2],msg[3],msg[4])self._activeBindableDataOwner=nil;self._activeBindableDataErrorCb=nil;self._activeProxyRequestOwner=nil;self._activeProxyRequestGen=nil end
end end end function flushPendingQueue(self,preservePushCallbacks)self.msgs_unused=nil if type(self.mContext)=="table"then
if preservePushCallbacks then local toRemove={}for name,context in pairs(self.mContext)do if type(context)~="table"or context[3]==nil then
toRemove[#toRemove+1]=name end end for i=1,#toRemove do local name=toRemove[i]self:_safeHideDataLoading(name)
self.mContext[name]=nil end else for name,context in pairs(self.mContext)do if type(context)=="table"and context[3]==nil then
self:_safeHideDataLoading(name)end end self.mContext=self:_newLazyContextMap()end end self._timestamp_map={}
self._timestamp_last_send=nil self._awaitingPongSince=nil end
function showReconnectPanel(self)if self._isDisposed or self:_isRestartingGame()then return end local proxy=require("game.modules.reconnect.ReconnectProxy")
proxy:ins():showReconnectPanel()end
function goReconnect(self,des)if self._isDisposed or self:_isRestartingGame()then return end local ReconnectProxy=require("game.modules.reconnect.ReconnectProxy")
local gTbl=rawget(_G,"g")if type(gTbl)=="table"and gTbl.loadingManager and type(gTbl.loadingManager.showReconnectLoading)=="function"then
gTbl.loadingManager:showReconnectLoading()end ReconnectProxy:ins():start(des)end
function sendMsg(self,method,callback,args,isNotShowLoading)if self._isDisposed then return nil end local methodName=type(method)=="table"and method[#method]or method
if type(methodName)~="string"or methodName==""then return nil end local gTbl=rawget(_G,"g")local isPrimary=self:_isPrimaryNetwork()
self._lastSendQueuedForReconnect=false if self.mConn==nil then self.msgs_unused=self.msgs_unused or{}table.insert(self.msgs_unused,{methodName,callback,args,isNotShowLoading,_bdOwner=self._activeBindableDataOwner,_bdErrCb=self._activeBindableDataErrorCb,_proxyOwner=self._activeProxyRequestOwner,_proxyGen=self._activeProxyRequestGen})self._lastSendQueuedForReconnect=true
if isPrimary then local lm=type(gTbl)=="table"and gTbl.loadingManager or nil if type(lm)=="table"then if type(lm.hideSwitchLoading)=="function"then
pcall(lm.hideSwitchLoading,lm)end if type(lm.hideDataLoading)=="function"then pcall(lm.hideDataLoading,lm)
end end if#self.msgs_unused<=1 then self:goReconnect("sendMsg:"..methodName)end end return nil end if isPrimary then
local okRp,rpMod=pcall(require,"game.modules.reconnect.ReconnectProxy")if okRp and type(rpMod)=="table"and type(rpMod.ins)=="function"then
local proxy=rpMod:ins()if proxy and proxy:isBanSendMsg(methodName)then self.msgs_unused=self.msgs_unused or{}table.insert(self.msgs_unused,{methodName,callback,args,isNotShowLoading,_bdOwner=self._activeBindableDataOwner,_bdErrCb=self._activeBindableDataErrorCb,_proxyOwner=self._activeProxyRequestOwner,_proxyGen=self._activeProxyRequestGen})self._lastSendQueuedForReconnect=true return nil end end end local amf3Mod=_resolveAmf3()
if type(amf3Mod)~="table"or type(amf3Mod.encode)~="function"then return nil end self.mId=(self.mId or 0)+1
self._rpcSeq=(self._rpcSeq or 0)+1 local callbackName=methodName.."_"..tostring(self.mId)local showLoading=(isNotShowLoading~=true)
if showLoading and isPrimary and type(gTbl)=="table"and gTbl.loadingManager and type(gTbl.loadingManager.showDataLoading)=="function"then
pcall(gTbl.loadingManager.showDataLoading,gTbl.loadingManager,callbackName)end local request={method=methodName,
args=(args~=nil)and args or{},token=self.mToken,callback={callbackName=callbackName},}local okEnc,data=xpcall(function()
return amf3Mod.encode(request)end,_safeTraceback)if not okEnc or type(data)~="string"or#data==0 then if showLoading then
self:_safeHideDataLoading(callbackName)end return nil end local now=os.time()self.mContext[callbackName]={
callback,args,nil,request,_seq=self._rpcSeq,_showLoading=showLoading,}self._timestamp_map[callbackName]=now
self:_refreshOldestSendTimestamp()self._lastSendTime=now if isPrimary and type(gTbl)=="table"and gTbl.networkUtil and type(gTbl.networkUtil.start)=="function"then
pcall(gTbl.networkUtil.start,gTbl.networkUtil)end if isPrimary then local sr=self:_getSafetyRadarProxy()
if type(sr)=="table"and sr.isCaptureMsg and type(sr.insertMsg)=="function"then pcall(sr.insertMsg,sr,request)
end end local conn=self.mConn local okSend,sent=false,false if conn~=nil then okSend,sent=xpcall(function()
return conn:send(data,true)end,_safeTraceback)end if not okSend or sent==false then self.mContext[callbackName]=nil
self._timestamp_map[callbackName]=nil self:_refreshOldestSendTimestamp()if showLoading then self:_safeHideDataLoading(callbackName)
end return nil end if type(gTbl)=="table"and gTbl.isDebug and gTbl.util and type(gTbl.util.tableToString)=="function"then
print("clint ================> server",callbackName,gTbl.util:tableToString(args))end return callbackName
end function _sendFireAndForget(self,method,args)if self._isDisposed or self.mConn==nil then return end
local amf3Mod=_resolveAmf3()if type(amf3Mod)~="table"or type(amf3Mod.encode)~="function"then return end
local request={method=method,args=args or{},token=self.mToken,callback={callbackName=method},}local okEnc,data=pcall(amf3Mod.encode,request)
if okEnc and type(data)=="string"and#data>0 then pcall(self.mConn.send,self.mConn,data,true)self._lastSendTime=os.time()
local gTbl=rawget(_G,"g")if type(gTbl)=="table"and gTbl.isDebug and gTbl.util and type(gTbl.util.tableToString)=="function"then
print("clint ================> server",method,gTbl.util:tableToString(args))end end end
function sendStatMsg(self,args)return self:_sendFireAndForget("user.stat",args)end
function sendNewStatMsg(self,args)return self:_sendFireAndForget("user.guideEvent",args)end
function bin2hex(self,s)if type(s)~="string"then return""end s=string.gsub(s,"(.)",function(x)return string.format("%02X",string.byte(x))
end)return s end function close(self,suppressReconnect)if self:_isRestartingGame()then self:dispose(true)
return end local gTbl=rawget(_G,"g")if self:_isPrimaryNetwork()and type(gTbl)=="table"and gTbl.networkUtil and type(gTbl.networkUtil.stop)=="function"then
pcall(gTbl.networkUtil.stop,gTbl.networkUtil)end if suppressReconnect==true then self._suppressReconnectOnce=true
end if self.mConn~=nil then local conn=self.mConn self.mConn=nil self.mState=STATE_CLOSING pcall(function()
if type(conn.close)=="function"then conn:close()end end)end self.mState=STATE_DISCONNECTED self._suppressReconnectOnce=false
end function dispose(self,keepSingleton)if self._isDisposed then return end self._isDisposed=true self.mState=STATE_DISPOSED
local gTbl=rawget(_G,"g")if self:_isPrimaryNetwork()and type(gTbl)=="table"and gTbl.networkUtil then if type(gTbl.networkUtil.dispose)=="function"then
pcall(gTbl.networkUtil.dispose,gTbl.networkUtil)elseif type(gTbl.networkUtil.stop)=="function"then pcall(gTbl.networkUtil.stop,gTbl.networkUtil)
end end if self:_isPrimaryNetwork()and type(gTbl)=="table"and gTbl.http and type(gTbl.http.dispose)=="function"then
pcall(gTbl.http.dispose,gTbl.http)end self:_detachAndCloseConn()self:flushPendingQueue(false)self.mToken="0"
self.mOffset=0 self.mHost=nil self.mPort=nil self._lastSendTime=nil self._lastRecvTime=nil self._awaitingPongSince=nil
self.log_print={}if not keepSingleton and _ins==self then _ins=nil end end
function regPushCallback(self,method,callback,isForce)if method==nil or type(callback)~="function"then
return end self.mContext=self.mContext or self:_newLazyContextMap()if rawget(self.mContext,method)~=nil and not isForce then
if Logger and type(Logger.showWarning)=="function"then Logger.showWarning(string.format("callback:%s already exists; replacing handler",tostring(method)))
end end self.mContext[method]={callback,{},true}end
function removePushCallback(self,method)if method==nil or type(self.mContext)~="table"or rawget(self.mContext,method)==nil then
if Logger and type(Logger.showWarning)=="function"then Logger.showWarning(string.format("callback:%s does not exist",tostring(method)))
end return end rawset(self.mContext,method,nil)end
function hasPushCallback(self,method)return type(self.mContext)=="table"and rawget(self.mContext,method)~=nil
end
