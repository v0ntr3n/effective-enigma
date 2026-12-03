module(...,seeall("lib.Class"),package.seeall)
timeId=nil
is_stop=nil
_ins=nil
TIME_OUT=10
HEARTBEAT_INTERVAL=25
PONG_TIME_OUT=10
CLOSE_NETWORK_UTIL=nil
if CCApplication and type(CCApplication.sharedApplication)=="function"then
local okApp,app=pcall(CCApplication.sharedApplication,CCApplication)
if okApp and app and type(app.getTargetPlatform)=="function"then
if app:getTargetPlatform()==kTargetAndroid then
CLOSE_NETWORK_UTIL=nil
end
end
end
function ins(a)
if _ins==nil or rawget(_ins,"_isDisposed")==true then
_ins=a:new()
end
return _ins
end
function ctor(a)
a.timeId=nil
a.is_stop=true
a._isDisposed=false
end
local function _removeWatchdogTimer(a)
local b=a.timeId
a.timeId=nil
if b~=nil and b~=-1 then
local c=rawget(_G,"g")
local d=type(c)=="table"and c.timerManager or nil
if type(d)=="table"and type(d.removeTimer)=="function"then
pcall(d.removeTimer,d,b)
end
end
end
function start(a)
if CLOSE_NETWORK_UTIL then
return
end
a._isDisposed=false
a.is_stop=false
if a.timeId==nil or a.timeId==-1 then
local b=rawget(_G,"g")
local c=type(b)=="table"and b.timerManager or nil
if type(c)=="table"and type(c.addTimer)=="function"then
local d=c:addTimer(1,function()
a:onTick()
end)
if d~=nil and d~=-1 then
a.timeId=d
else
a.timeId=nil
end
end
end
end
function stop(a)
a.is_stop=true
_removeWatchdogTimer(a)
end
function dispose(a)
a:stop()
a._isDisposed=true
if _ins==a then
_ins=nil
end
end
function onTick(a)
if a.is_stop==true or a._isDisposed then
return
end
local b=rawget(_G,"g")
local c=type(b)=="table"and b.network or nil
if type(c)~="table"or c.mConn==nil or rawget(c,"_isDisposed")==true then
a:stop()
return
end
local d=os.time()
local e=a.TIME_OUT or TIME_OUT
local f=nil
if type(c._timestamp_map)=="table"then
for g,h in pairs(c._timestamp_map)do
if type(h)=="number"and(f==nil or h<f)then
f=h
end
end
end
if f==nil and type(c._timestamp_last_send)=="number"then
f=c._timestamp_last_send
end
if f~=nil and(d-f)>e then
a:stop()
c:close(false)
return
end
local i=a.PONG_TIME_OUT or PONG_TIME_OUT
if type(c._awaitingPongSince)=="number"and(d-c._awaitingPongSince)>i then
a:stop()
c:close(false)
return
end
local j=a.HEARTBEAT_INTERVAL or HEARTBEAT_INTERVAL
if j and j>0 and type(c.sendHeartbeat)=="function"then
local k=type(c._lastSendTime)=="number"and c._lastSendTime or d
local l=type(c._lastRecvTime)=="number"and c._lastRecvTime or d
local m=k>l and k or l
if c._awaitingPongSince==nil and(d-m)>=j then
c:sendHeartbeat()
end
end
end
