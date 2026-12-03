module(...,seeall("lib.Class"),package.seeall)
STATE_DISCONNECTED="DISCONNECTED"
STATE_CONNECTING="CONNECTING"
STATE_CONNECTED="CONNECTED"
STATE_CLOSING="CLOSING"
STATE_DISPOSED="DISPOSED"
kETClosedEvent="Network.onClosed"
DEFAULT_HEADER_SIZE=8
mToken=nil
mOffset=nil
mId=nil
mHost=nil
mPort=nil
mState=nil
mContext=nil
mConn=nil
_ins=nil
_timestamp_map=nil
_timestamp_last_send=nil
_lastSendTime=nil
_lastRecvTime=nil
_awaitingPongSince=nil
_connSeq=nil
log_print=nil
local _bootstrapConfigProbed=false
local _cachedBootstrapConfig=nil
local function _trimString(a)
if type(a)~="string"then
return nil
end
local b=string.match(a,"^%s*(.-)%s*$")
if b==""then
return nil
end
return b
end
local function _parseValidPort(a)
local b=tonumber(a)
if b==nil then
return nil
end
b=math.floor(b)
if b<1 or b>65535 then
return nil
end
return b
end
local function _safeTraceback(a)
local b=tostring(a)
if type(debug)=="table"and type(debug.traceback)=="function"then
local c,d=pcall(debug.traceback,b,2)
if c and type(d)=="string"then
b=d
end
end
if Logger and type(Logger.showError)=="function"then
pcall(Logger.showError,b,"Network")
elseif type(print)=="function"then
pcall(print,"[Network] "..b)
end
return b
end
local function _resolveAmf3()
if type(_G.amf3)=="table"then
return _G.amf3
end
if type(package)=="table"and type(package.loaded)=="table"then
return package.loaded.amf3 or package.loaded["scripts/amf3"]
end
return nil
end
local function _loadBootstrapConfigTable()
local a=rawget(_G,"g")
local b=rawget(_G,"BootstrapConfig")
or(type(a)=="table"and(a.bootstrapConfig or a.BootstrapConfig))
if type(b)=="table"then
return b
end
if type(package)=="table"and type(package.loaded)=="table"then
local c=package.loaded["config.BootstrapConfig"]
or package.loaded["config/BootstrapConfig"]
or package.loaded["scripts/config/BootstrapConfig"]
or package.loaded["BootstrapConfig"]
or package.loaded["scripts/BootstrapConfig"]
if type(c)=="table"then
return c
end
end
if not _bootstrapConfigProbed then
_bootstrapConfigProbed=true
local d=rawget(_G,"ori_require")or require
if type(d)=="function"then
local e={
"config.BootstrapConfig",
"BootstrapConfig",
}
for f=1,#e do
local g,h=pcall(d,e[f])
if g and type(h)=="table"then
_cachedBootstrapConfig=h
return h
end
end
end
end
return _cachedBootstrapConfig
end
local function _readEnvVar(a)
if type(os)=="table"and type(os.getenv)=="function"then
local b,c=pcall(os.getenv,a)
if b and type(c)=="string"then
return _trimString(c)
end
end
return nil
end
function ins(a)
if _ins==nil or rawget(_ins,"_isDisposed")==true then
_ins=a:new()
end
return _ins
end
function _newLazyContextMap(a)
local b=a
local c={}
return setmetatable({},{
__index=function(a,d)
if type(d)=="string"and not c[d]and not b._isDisposed and b:_isPrimaryNetwork()then
local e=package.loaded["bootstrap.LazyBootAccelerator"]or package.loaded["bootstrap/LazyBootAccelerator"]
if e and e.ensurePushTargets and not(e.isSuppressed and e.isSuppressed())then
c[d]=true
pcall(e.ensurePushTargets,d)
c[d]=nil
return rawget(a,d)
end
end
return nil
end,
})
end
function ctor(a)
a.mToken="0"
a.mOffset=0
a.mId=1
a.mHost=nil
a.mPort=nil
a.mState=STATE_DISCONNECTED
a.mContext=a:_newLazyContextMap()
a.mConn=nil
a.msgs_unused=nil
a._timestamp_map={}
a._timestamp_last_send=nil
a._lastSendTime=nil
a._lastRecvTime=nil
a._awaitingPongSince=nil
a._connSeq=0
a._rpcSeq=0
a._isDisposed=false
a._suppressCloseCallback=false
a._suppressReconnectOnce=false
a._inOnClosed=false
a.log_print={}
end
function _isPrimaryNetwork(a)
local b=rawget(_G,"g")
if type(b)~="table"then
return a==_ins
end
return b.network==nil or b.network==a
end
function _isRestartingGame(a)
if type(package)=="table"and type(package.loaded)=="table"then
local b=package.loaded["game/modules/reconnect/ReconnectProxy"]
or package.loaded["game.modules.reconnect.ReconnectProxy"]
if type(b)=="table"then
local c=rawget(b,"_ins")
if type(c)=="table"and c.is_restartGame==true then
return true
end
end
end
return false
end
function _getSafetyRadarProxy(a)
local b=rawget(a,"SafetyRadarProxy")
if type(b)=="table"then
return b
end
if type(package)=="table"and type(package.loaded)=="table"then
local c=package.loaded["game/modules/safetyRadar/SafetyRadarProxy"]
or package.loaded["game.modules.safetyRadar.SafetyRadarProxy"]
if type(c)=="table"and type(rawget(c,"_ins"))=="table"then
return rawget(c,"_ins")
end
end
local d,e=pcall(require,"game.modules.safetyRadar.SafetyRadarProxy")
if d and type(e)=="table"and type(e.ins)=="function"then
local f,g=pcall(e.ins,e)
if f and type(g)=="table"then
a.SafetyRadarProxy=g
return g
end
end
return nil
end
function _refreshOldestSendTimestamp(a)
if type(a._timestamp_map)~="table"then
a._timestamp_last_send=nil
return nil
end
local b=nil
for c,d in pairs(a._timestamp_map)do
if type(d)=="number"and(b==nil or d<b)then
b=d
end
end
a._timestamp_last_send=b
return b
end
function _safeHideDataLoading(a,b)
if not a:_isPrimaryNetwork()then
return
end
local c=rawget(_G,"g")
local d=type(c)=="table"and c.loadingManager or nil
if type(d)~="table"then
return
end
if b~=nil then
if type(d.hideDataLoading)=="function"then
pcall(d.hideDataLoading,d,b)
end
if type(d._dataLoadingKeyMap)=="table"and d._dataLoadingKeyMap[b]~=nil then
d._dataLoadingKeyMap[b]=nil
end
else
if type(d.hideDataLoading)=="function"then
pcall(d.hideDataLoading,d)
end
end
end
function resolveEndpoint(a,b,c)
local d=_loadBootstrapConfigTable()
local e=nil
local f=nil
if type(d)=="table"then
e=_trimString(d.KESTREL_GAME_HOST)
or _trimString(d.gameHost)
or _trimString(d.kestrelGameHost)
f=_parseValidPort(d.KESTREL_GAME_PORT)
or _parseValidPort(d.gamePort)
or _parseValidPort(d.kestrelGamePort)
end
if e==nil then
e=_trimString(rawget(_G,"KESTREL_GAME_HOST"))or _readEnvVar("KESTREL_GAME_HOST")
end
if f==nil then
f=_parseValidPort(rawget(_G,"KESTREL_GAME_PORT"))or _parseValidPort(_readEnvVar("KESTREL_GAME_PORT"))
end
if e~=nil then
local g,h=string.match(e,"^([^:]+):(%d+)$")
if g~=nil then
e=_trimString(g)
if f==nil then
f=_parseValidPort(h)
end
end
end
local i=_trimString(b)
local j=_parseValidPort(c)
local k=false
if e~=nil then
i=e
k=true
elseif f~=nil and i==nil then
i="127.0.0.1"
k=true
end
if f~=nil then
j=f
k=true
end
return i,j,k
end
function _detachAndCloseConn(a)
local b=a.mConn
a.mConn=nil
a._connSeq=(a._connSeq or 0)+1
if b~=nil then
local c=a._suppressCloseCallback
a._suppressCloseCallback=true
pcall(function()
if type(b.close)=="function"then
b:close()
end
end)
a._suppressCloseCallback=c
end
end
function connect(a,b,c)
a._isDisposed=false
a._suppressCloseCallback=false
a._suppressReconnectOnce=false
local d,e,f=a:resolveEndpoint(b,c)
if d==nil or e==nil then
if Logger and type(Logger.showWarning)=="function"then
pcall(Logger.showWarning,string.format(
"Network:connect invalid endpoint host=%s port=%s",
tostring(b),tostring(c)))
end
a.mState=STATE_DISCONNECTED
return false
end
if a.mConn~=nil then
a:_detachAndCloseConn()
end
a.mHost=d
a.mPort=e
a.host=d
a.port=e
local g=rawget(_G,"g")
if a:_isPrimaryNetwork()and type(g)=="table"then
g.host=d
end
if f and Logger and type(Logger.showTrace)=="function"then
pcall(Logger.showTrace,string.format(
"Network:connect BootstrapConfig override (%s:%s -> %s:%d)",
tostring(b),tostring(c),d,e))
end
if CNetwork==nil or type(CNetwork.sharedNetwork)~="function"then
a.mState=STATE_DISCONNECTED
return false
end
local h=CNetwork:sharedNetwork()
if h==nil or type(h.newConnection)~="function"then
a.mState=STATE_DISCONNECTED
return false
end
local i=h:newConnection()
if i==nil then
a.mState=STATE_DISCONNECTED
return false
end
a._connSeq=(a._connSeq or 0)+1
local j=a._connSeq
a.mState=STATE_CONNECTING
a.mConn=i
if type(i.setHeaderSize)=="function"then
pcall(i.setHeaderSize,i,DEFAULT_HEADER_SIZE)
end
i:registerBodyFunc(function(b,c)
if a._isDisposed or a._connSeq~=j or a.mConn~=i then
return
end
a:onBodyData(b,c)
end)
i:registerCloseFunc(function()
if a._isDisposed or a._connSeq~=j or a._suppressCloseCallback then
return
end
a:onClosed()
end)
local k,l=xpcall(function()
return i:connect(d,e)
end,_safeTraceback)
if not k or l~=true then
a:_detachAndCloseConn()
a.mState=STATE_DISCONNECTED
return false
end
local m=os.time()
a.mState=STATE_CONNECTED
a._lastSendTime=m
a._lastRecvTime=m
a._awaitingPongSince=nil
if a:_isPrimaryNetwork()and type(g)=="table"
and g.networkUtil and type(g.networkUtil.start)=="function"then
pcall(g.networkUtil.start,g.networkUtil)
end
return true
end
function reConnect(a,b,c)
local d=rawget(_G,"g")
local e=b or a.mHost or(type(d)=="table"and type(d.server)=="table"and d.server.host)
local f=c or a.mPort or(type(d)=="table"and type(d.server)=="table"and d.server.port)
if a:_isPrimaryNetwork()and type(d)=="table"
and d.networkUtil and type(d.networkUtil.stop)=="function"then
pcall(d.networkUtil.stop,d.networkUtil)
end
if a.mConn~=nil then
a:_detachAndCloseConn()
end
a._timestamp_last_send=nil
a._awaitingPongSince=nil
a.mState=STATE_DISCONNECTED
return a:connect(e,f)
end
reconnect=reConnect
function sendHeartbeat(a)
if a._isDisposed or a.mConn==nil or a.mState~=STATE_CONNECTED then
return false
end
local b=_resolveAmf3()
if type(b)~="table"or type(b.encode)~="function"then
return false
end
local c={
method="user.ping",
args={},
token=a.mToken or"0",
callback={callbackName="user.ping"},
}
local d,e=pcall(b.encode,c)
if not d or type(e)~="string"or#e==0 then
return false
end
local f=a.mConn
if f==nil then
return false
end
local g,h=pcall(f.send,f,e,true)
if not g or h==false then
return false
end
local i=os.time()
a._lastSendTime=i
if a._awaitingPongSince==nil then
a._awaitingPongSince=i
end
return true
end
function onClosed(a)
if a._isDisposed or a._suppressCloseCallback or a._inOnClosed then
return
end
if a:_isRestartingGame()then
a:dispose(true)
return
end
a._inOnClosed=true
local b=a._suppressReconnectOnce
a._suppressReconnectOnce=false
local c=rawget(_G,"g")
local d=a:_isPrimaryNetwork()
if d and type(c)=="table"
and c.networkUtil and type(c.networkUtil.stop)=="function"then
pcall(c.networkUtil.stop,c.networkUtil)
end
a.mConn=nil
a.mState=STATE_DISCONNECTED
a._timestamp_map={}
a._timestamp_last_send=nil
a._awaitingPongSince=nil
if type(a.mContext)=="table"and type(a.mContext[kETClosedEvent])=="table"then
local e=a.mContext[kETClosedEvent][1]
if type(e)=="function"then
xpcall(e,_safeTraceback)
end
end
if d and type(c)=="table"then
if c.mainData and type(c.mainData.networkCloseResetDatas)=="function"then
xpcall(function()
c.mainData:networkCloseResetDatas()
end,_safeTraceback)
end
if type(sendNotification)=="function"and c.noteConst and c.noteConst.NETWORK_CLOSE~=nil then
xpcall(function()
sendNotification(c.noteConst.NETWORK_CLOSE)
end,_safeTraceback)
end
end
local f=nil
local g=nil
if type(a.mContext)=="table"then
for h,i in pairs(a.mContext)do
if type(i)=="table"and i[3]==nil then
if d then
a:_safeHideDataLoading(h)
end
local j=i._seq or math.huge
if f==nil or j<g then
f=h
g=j
end
end
end
end
if d and f~=nil and not b then
local k=type(c)=="table"and c.loadingManager or nil
if type(k)=="table"then
if type(k.hideSwitchLoading)=="function"then
pcall(k.hideSwitchLoading,k)
end
if type(k.hideDataLoading)=="function"then
pcall(k.hideDataLoading,k)
end
end
a._inOnClosed=false
a:goReconnect("onClosed:"..tostring(f))
return
end
a._inOnClosed=false
end
function onBodyData(a,b,c)
if a._isDisposed then
return
end
local d=os.time()
a._lastRecvTime=d
a._awaitingPongSince=nil
local e,f=0,0
if type(c)=="string"and#c>=7 then
e,f=string.byte(c,6,7)
end
local g=b
if e~=nil and e~=0 then
if type(b)~="string"or#b==0 or GameUtil==nil or type(GameUtil.unzipData)~="function"then
if Logger and type(Logger.showWarning)=="function"then
pcall(Logger.showWarning,"Network:onBodyData cannot unzip compressed frame")
end
return
end
local h,i=xpcall(function()
return GameUtil:unzipData(b)
end,_safeTraceback)
if not h or type(i)~="string"or#i==0 then
return
end
g=i
end
local j=_resolveAmf3()
local k=g
if type(g)~="table"then
if type(g)~="string"or#g==0 or type(j)~="table"or type(j.decode)~="function"then
return
end
local l,m=xpcall(function()
return j.decode(g)
end,_safeTraceback)
if not l or type(m)~="table"then
return
end
k=m
end
local n={}
if f~=nil and f~=0 then
if type(k.ret)~="table"then
return
end
for o=1,#k.ret do
local p=k.ret[o]
if type(p)=="table"then
n[#n+1]=p
elseif type(p)=="string"and#p>0 and type(j)=="table"then
local q,r=xpcall(function()
return j.decode(p)
end,_safeTraceback)
if q and type(r)=="table"then
n[#n+1]=r
end
end
end
else
n[1]=k
end
if k.token~=nil then
a.mToken=k.token
end
local s=rawget(_G,"g")
local t=a:_isPrimaryNetwork()
if t and type(k.time)=="number"then
a.mOffset=k.time-os.time()
if type(s)=="table"and s.timeManager and type(s.timeManager.setOffset)=="function"then
pcall(s.timeManager.setOffset,s.timeManager,a.mOffset)
end
end
if#n==0 then
if Logger and type(Logger.showFatal)=="function"then
pcall(Logger.showFatal,"onBodyData rets 不合法")
end
return
end
for u=1,#n do
if Logger and type(Logger.showTrace)=="function"then
pcall(Logger.showTrace,"this is ret:")
end
local v=n[u]
if type(v)=="table"then
if type(s)=="table"and s.isDebug and s.util and type(s.util.dump)=="function"then
pcall(s.util.dump,v)
end
if v.err~="ping"then
if k.token==nil and v.token~=nil then
a.mToken=v.token
end
if t and k.time==nil and type(v.time)=="number"then
a.mOffset=v.time-os.time()
if type(s)=="table"and s.timeManager and type(s.timeManager.setOffset)=="function"then
pcall(s.timeManager.setOffset,s.timeManager,a.mOffset)
end
end
local w=type(v.callback)=="table"and v.callback.callbackName or nil
local x=(w~=nil and type(a.mContext)=="table")and a.mContext[w]or nil
if v.err=="ok"and x~=nil then
if type(s)=="table"and s.isQASimulation and type(a.log_print)=="table"then
table.insert(a.log_print,{callbackName=v})
end
local y=x[1]
local z=x[2]
if x[3]==nil then
a.mContext[w]=nil
if type(a._timestamp_map)=="table"then
a._timestamp_map[w]=nil
end
a:_refreshOldestSendTimestamp()
if type(s)=="table"and s.isDebug then
print("server ================> clint",w)
end
end
if type(y)=="function"then
xpcall(function()
y(v.ret,z)
end,_safeTraceback)
end
a:_safeHideDataLoading(w)
elseif v.err=="ok"and(w=="user.stat"or w=="user.guideEvent")then
else
print(string.format("callbackName:%s, err:%s",tostring(w),tostring(v.err)))
if v.err~="ok"then
if w~=nil then
a:_safeHideDataLoading(w)
if x and x[3]==nil then
a.mContext[w]=nil
if type(a._timestamp_map)=="table"then
a._timestamp_map[w]=nil
end
end
end
a:_refreshOldestSendTimestamp()
local A=(type(s)=="table"and s.host)or a.mHost or""
local B=(type(s)=="table"and s.pid)or""
local C=string.format(
"callbackName: %s\nhost:%s\npid:%s\ntoken:%s\nerr: %s",
tostring(w),
tostring(A),
tostring(B),
tostring(a.mToken),
tostring(v.err)
)
local D=type(lang)=="function"and lang("translate_1295")or"Error: "
if type(CCMessageBox)=="function"then
pcall(CCMessageBox,C,tostring(D)..tostring(v.err))
end
elseif w~=nil then
a:_safeHideDataLoading(w)
a:_refreshOldestSendTimestamp()
end
end
end
end
end
end
function sendUnusedMsg(a)
if a._isDisposed then
return
end
if a.mConn==nil then
a:showReconnectPanel()
return
end
local b=_resolveAmf3()
if type(b)~="table"or type(b.encode)~="function"then
return
end
local c={}
if type(a.mContext)=="table"then
for d,e in pairs(a.mContext)do
if type(e)=="table"and e[3]==nil and type(e[4])=="table"then
c[#c+1]={
name=d,
context=e,
seq=e._seq or 0,
}
end
end
end
table.sort(c,function(a,b)
if a.seq~=b.seq then
return a.seq<b.seq
end
return tostring(a.name)<tostring(b.name)
end)
local f=a.msgs_unused
a.msgs_unused=nil
local g=os.time()
local h=rawget(_G,"g")
for i=1,#c do
local j=c[i]
local k=j.context[4]
k["token"]=a.mToken
local l,m=xpcall(function()
return b.encode(k)
end,_safeTraceback)
if l and type(m)=="string"and#m>0 then
local n=a.mConn
if n==nil then
a.msgs_unused=f
a:showReconnectPanel()
return
end
local o,p=pcall(n.send,n,m,true)
if not o or p==false then
a.msgs_unused=f
a:showReconnectPanel()
return
end
a._timestamp_map[j.name]=g
a._lastSendTime=g
if a:_isPrimaryNetwork()and type(h)=="table"
and h.loadingManager and type(h.loadingManager.showDataLoading)=="function"
and j.context._showLoading==true then
pcall(h.loadingManager.showDataLoading,h.loadingManager,j.name)
end
end
end
a:_refreshOldestSendTimestamp()
if a:_isPrimaryNetwork()and type(h)=="table"
and h.networkUtil and type(h.networkUtil.start)=="function"then
pcall(h.networkUtil.start,h.networkUtil)
end
if type(f)=="table"then
for q=1,#f do
local r=f[q]
if a.mConn==nil then
local s={}
for t=q,#f do
s[#s+1]=f[t]
end
a.msgs_unused=s
a:showReconnectPanel()
return
end
a:sendMsg(r[1],r[2],r[3],r[4])
end
end
end
function flushPendingQueue(a,b)
a.msgs_unused=nil
if type(a.mContext)=="table"then
if b then
local c={}
for d,e in pairs(a.mContext)do
if type(e)~="table"or e[3]==nil then
c[#c+1]=d
end
end
for f=1,#c do
local g=c[f]
a:_safeHideDataLoading(g)
a.mContext[g]=nil
end
else
for h,i in pairs(a.mContext)do
if type(i)=="table"and i[3]==nil then
a:_safeHideDataLoading(h)
end
end
a.mContext=a:_newLazyContextMap()
end
end
a._timestamp_map={}
a._timestamp_last_send=nil
a._awaitingPongSince=nil
end
function showReconnectPanel(a)
if a._isDisposed or a:_isRestartingGame()then
return
end
local b=require("game.modules.reconnect.ReconnectProxy")
b:ins():showReconnectPanel()
end
function goReconnect(a,b)
if a._isDisposed or a:_isRestartingGame()then
return
end
local c=require("game.modules.reconnect.ReconnectProxy")
local d=rawget(_G,"g")
if type(d)=="table"and d.loadingManager and type(d.loadingManager.showReconnectLoading)=="function"then
d.loadingManager:showReconnectLoading()
end
c:ins():start(b)
end
function sendMsg(a,b,c,d,e)
if a._isDisposed then
return nil
end
local f=type(b)=="table"and b[#b]or b
if type(f)~="string"or f==""then
return nil
end
local g=rawget(_G,"g")
local h=a:_isPrimaryNetwork()
if a.mConn==nil then
a.msgs_unused=a.msgs_unused or{}
table.insert(a.msgs_unused,{f,c,d,e})
if h then
local i=type(g)=="table"and g.loadingManager or nil
if type(i)=="table"then
if type(i.hideSwitchLoading)=="function"then
pcall(i.hideSwitchLoading,i)
end
if type(i.hideDataLoading)=="function"then
pcall(i.hideDataLoading,i)
end
end
if#a.msgs_unused<=1 then
a:goReconnect("sendMsg:"..f)
end
end
return nil
end
if h then
local j,k=pcall(require,"game.modules.reconnect.ReconnectProxy")
if j and type(k)=="table"and type(k.ins)=="function"then
local l=k:ins()
if l and l:isBanSendMsg(f)then
return nil
end
end
end
local m=_resolveAmf3()
if type(m)~="table"or type(m.encode)~="function"then
return nil
end
a.mId=(a.mId or 0)+1
a._rpcSeq=(a._rpcSeq or 0)+1
local n=f.."_"..tostring(a.mId)
local o=(e~=true)
if o and h and type(g)=="table"
and g.loadingManager and type(g.loadingManager.showDataLoading)=="function"then
pcall(g.loadingManager.showDataLoading,g.loadingManager,n)
end
local p={
method=f,
args=(d~=nil)and d or{},
token=a.mToken,
callback={callbackName=n},
}
local q,r=xpcall(function()
return m.encode(p)
end,_safeTraceback)
if not q or type(r)~="string"or#r==0 then
if o then
a:_safeHideDataLoading(n)
end
return nil
end
local s=os.time()
a.mContext[n]={
c,
d,
nil,
p,
_seq=a._rpcSeq,
_showLoading=o,
}
a._timestamp_map[n]=s
a:_refreshOldestSendTimestamp()
a._lastSendTime=s
if h and type(g)=="table"
and g.networkUtil and type(g.networkUtil.start)=="function"then
pcall(g.networkUtil.start,g.networkUtil)
end
if h then
local t=a:_getSafetyRadarProxy()
if type(t)=="table"and t.isCaptureMsg and type(t.insertMsg)=="function"then
pcall(t.insertMsg,t,p)
end
end
local u=a.mConn
local v,w=false,false
if u~=nil then
v,w=xpcall(function()
return u:send(r,true)
end,_safeTraceback)
end
if not v or w==false then
a.mContext[n]=nil
a._timestamp_map[n]=nil
a:_refreshOldestSendTimestamp()
if o then
a:_safeHideDataLoading(n)
end
return nil
end
if type(g)=="table"and g.isDebug and g.util and type(g.util.tableToString)=="function"then
print("clint ================> server",n,g.util:tableToString(d))
end
return n
end
function _sendFireAndForget(a,b,c)
if a._isDisposed or a.mConn==nil then
return
end
local d=_resolveAmf3()
if type(d)~="table"or type(d.encode)~="function"then
return
end
local e={
method=b,
args=c or{},
token=a.mToken,
callback={callbackName=b},
}
local f,g=pcall(d.encode,e)
if f and type(g)=="string"and#g>0 then
pcall(a.mConn.send,a.mConn,g,true)
a._lastSendTime=os.time()
local h=rawget(_G,"g")
if type(h)=="table"and h.isDebug and h.util and type(h.util.tableToString)=="function"then
print("clint ================> server",b,h.util:tableToString(c))
end
end
end
function sendStatMsg(a,b)
return a:_sendFireAndForget("user.stat",b)
end
function sendNewStatMsg(a,b)
return a:_sendFireAndForget("user.guideEvent",b)
end
function bin2hex(a,b)
if type(b)~="string"then
return""
end
b=string.gsub(b,"(.)",function(a)
return string.format("%02X",string.byte(a))
end)
return b
end
function close(a,b)
if a:_isRestartingGame()then
a:dispose(true)
return
end
local c=rawget(_G,"g")
if a:_isPrimaryNetwork()and type(c)=="table"
and c.networkUtil and type(c.networkUtil.stop)=="function"then
pcall(c.networkUtil.stop,c.networkUtil)
end
if b==true then
a._suppressReconnectOnce=true
end
if a.mConn~=nil then
local d=a.mConn
a.mConn=nil
a.mState=STATE_CLOSING
pcall(function()
if type(d.close)=="function"then
d:close()
end
end)
end
a.mState=STATE_DISCONNECTED
a._suppressReconnectOnce=false
end
function dispose(a,b)
if a._isDisposed then
return
end
a._isDisposed=true
a.mState=STATE_DISPOSED
local c=rawget(_G,"g")
if a:_isPrimaryNetwork()and type(c)=="table"and c.networkUtil then
if type(c.networkUtil.dispose)=="function"then
pcall(c.networkUtil.dispose,c.networkUtil)
elseif type(c.networkUtil.stop)=="function"then
pcall(c.networkUtil.stop,c.networkUtil)
end
end
if a:_isPrimaryNetwork()and type(c)=="table"
and c.http and type(c.http.dispose)=="function"then
pcall(c.http.dispose,c.http)
end
a:_detachAndCloseConn()
a:flushPendingQueue(false)
a.mToken="0"
a.mOffset=0
a.mHost=nil
a.mPort=nil
a._lastSendTime=nil
a._lastRecvTime=nil
a._awaitingPongSince=nil
a.log_print={}
if not b and _ins==a then
_ins=nil
end
end
function regPushCallback(a,b,c,d)
if b==nil or type(c)~="function"then
return
end
a.mContext=a.mContext or a:_newLazyContextMap()
if rawget(a.mContext,b)~=nil and not d then
if Logger and type(Logger.showWarning)=="function"then
Logger.showWarning(string.format("callback:%s already exists; replacing handler",tostring(b)))
end
end
a.mContext[b]={c,{},true}
end
function removePushCallback(a,b)
if b==nil or type(a.mContext)~="table"or a.mContext[b]==nil then
if Logger and type(Logger.showWarning)=="function"then
Logger.showWarning(string.format("callback:%s does not exist",tostring(b)))
end
return
end
a.mContext[b]=nil
end
function hasPushCallback(a,b)
return type(a.mContext)=="table"and a.mContext[b]~=nil
end
