module(...,seeall("lib.Class"),package.seeall)
kETClosedEvent='FirstRideNetwork.onClosed'
mToken=nil
mOffset=nil
mId=nil
mContext=nil
mConn=nil
_ins=nil
_timestamp_map=nil
_timestamp_last_send=nil
log_print=nil
function ins(a)
_ins=_ins or a:new()
return _ins
end
function ctor(a)
a.mToken="0"
a.mOffset=0
a.mId=1
a.mContext={}
a._timestamp_map={}
a.log_print={}
end
function connect(a,b,c)
print("connect --",b,c)
a.host=b
a.mConn=CNetwork:sharedNetwork():newConnection()
a.mConn:registerBodyFunc(function(b,c)
a:onBodyData(b,c)
end)
a.mConn:registerCloseFunc(function()
a:onClosed()
end)
return a.mConn:connect(b,c)
end
function onBodyData(a,b,c)
local d=b
local e,f=string.byte(c,6,7);
if e~=0 then
d=GameUtil:unzipData(b)
end
d=amf3 .decode(d)
local h={}
if f~=0 then
for i=1,#d.ret do
if(type(d.ret[i])=="table")then
h[i]=d.ret[i]
else
h[i]=amf3 .decode(d.ret[i])
end
end
else
h[1]=d
end
if(d.token~=nil)then
a.mToken=d.token
end
if(#h==0)then
Logger.showFatal("onBodyData rets 不合法")
end
for j=1,#h do
local k=h[j]
if g.isDebug then
end
if k.err~="ping"then
a._timestamp_last_send=nil
local l=k.callback.callbackName
local m=a.mContext[l]
if k.err=="ok"and m~=nil then
if g.isQASimulation then
table.insert(a.log_print,{callbackName=k})
end
local n=m[1]
local o=m[2]
if m and m[3]==nil then
a.mContext[l]=nil
a._timestamp_map[l]=nil
if g.isDebug then print("server =======FirstRideNetwork=========> clint",l)end
end
n(k.ret,o)
g.loadingManager:hideDataLoading(l)
else
print(string.format("callbackName:%s, err:%s",l,k.err))
if(k.err~="ok")then
g.loadingManager:hideDataLoading(l)
local p=string.format("FirstRideNetwork==callbackName: %s\nhost:%s\npid:%s\ntoken:%s\nerr: %s",l,a.host,g.pid,a.mToken,k.err)
CCMessageBox(p,lang("translate_1295")..k.err)
if m and m[3]==nil then
a.mContext[l]=nil
a._timestamp_map[l]=nil
end
end
end
end
end
end
function onClosed(a)
sendNotification(g.firstRideConst.FIRST_RIDE_BATTLE_NETWORK_CLOSE)
a.mConn=nil
a._timestamp_map={}
a._timestamp_last_send=nil
if a.mContext[kETClosedEvent]~=nil then
local b=a.mContext[kETClosedEvent]
b[1]()
end
end
function sendMsg(a,b,c,d,e)
if a.mConn==nil then
a.msgs_unused=a.msgs_unused or{}
local f={b,c,d,e}
table.insert(a.msgs_unused,f)
g.loadingManager:hideSwitchLoading()
g.loadingManager:hideDataLoading()
if(#a.msgs_unused>1)then
return
end
return
end
a.mId=a.mId+1
local h=b..'_'..a.mId
if e~=true then
g.loadingManager:showDataLoading(h)
print("Loading+=========1",h)
end
local i={
method=b,
args=d or{},
token=a.mToken,
callback={callbackName=h}
}
a.mContext[h]={c,d,nil,i}
a._timestamp_map[h]=os.time()
a._timestamp_last_send=os.time()
local j=amf3 .encode(i)
a.mConn:send(j,true)
if(g.isDebug)then
print("clint =======FirstRideNetwork=========> server",h,g.util:tableToString(d))
end
end
function close(a)
if a.mConn~=nil then
local b=a.mConn
a.mConn=nil
b:close()
end
end
function regPushCallback(a,b,c)
if a.mContext[b]~=nil then
Logger.showFatal(string.format("callback:%s already exits",b))
return
end
a.mContext[b]={c,{},true}
end
function removePushCallback(a,b)
if a.mContext[b]==nil then
Logger.showFatal(string.format("callback:%s is not exits",b))
return
end
a.mContext[b]=nil
end
