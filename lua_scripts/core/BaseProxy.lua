module(...,seeall("lib.Class"),package.seeall)
dataAvialableCallback=nil
_numUnavailable=nil
_moduleRequestTime=nil
_batchTimerId=nil
_checkGen=nil
_MAXREQUESTCOUNT=80
function toString()
return"BaseProxy"
end
function ctor(a)
a._numUnavailable=0
a._moduleRequestTime=0
a._batchTimerId=nil
a._checkGen=0
a._isDisposed=false
end
local function _cancelBatchTimer(a)
local b=a._batchTimerId
a._batchTimerId=nil
if b~=nil and b~=-1 then
local c=rawget(_G,"g")
local d=type(c)=="table"and c.timerManager or nil
if type(d)=="table"and type(d.removeTimer)=="function"then
pcall(d.removeTimer,d,b)
end
end
end
function _getMainData(a)
local b=rawget(_G,"g")
if type(b)~="table"then
return nil
end
local c=b.mainData
if type(c)=="table"or type(c)=="userdata"then
return c
end
return nil
end
function _getDatabaseManager(a)
local b=rawget(_G,"g")
if type(b)~="table"then
return nil
end
local c=b.databaseManager
if type(c)=="table"or type(c)=="userdata"then
return c
end
return nil
end
function _getNetwork(a)
if type(a.network)=="table"and type(a.network.sendMsg)=="function"then
return a.network
end
local b=rawget(_G,"g")
if type(b)=="table"and type(b.network)=="table"
and type(b.network.sendMsg)=="function"then
return b.network
end
return nil
end
function _getOpenSwitchData(a)
local b=a:_getMainData()
if b==nil then
return nil
end
local c=b.openSwitchData
if(type(c)=="table"or type(c)=="userdata")
and type(c.isAlreadyOpen)=="function"then
return c
end
return nil
end
function _collectUnavailableItems(a,b,c,d)
if type(b)~="table"then
return
end
for e,f in ipairs(b)do
if f.isok~=true then
local g=false
f:initdata(function()
if g or a._isDisposed or a._checkGen~=c then
return
end
g=true
a:onDataAvailable(c)
end)
elseif d then
a:onDataAvailable(c)
end
end
end
function checkDataAvialable(a,b)
if b~=nil and type(b)~="function"then
if Logger and type(Logger.showWarning)=="function"then
Logger.showWarning("checkDataAvialable中的callback只能是函数")
end
return
end
if Logger and type(Logger.showTrace)=="function"then
Logger.showTrace("ProxyName: "..a:toString().."检查数据可用")
end
_cancelBatchTimer(a)
a._isDisposed=false
a._checkGen=(a._checkGen or 0)+1
local c=a._checkGen
a.dataAvialableCallback=b
a._numUnavailable=0
local d=a:essentialData()
local e=a:filterData(type(d)=="table"and d or{})
local f={}
if#e>=_MAXREQUESTCOUNT then
for g=#e,_MAXREQUESTCOUNT,-1 do
table.insert(f,1,e[g])
table.remove(e,g)
end
end
for h,i in ipairs(e)do
if i.isok~=true then
a._numUnavailable=a._numUnavailable+1
end
end
if#f>0 then
for j,k in ipairs(f)do
if k.isok~=true then
a._numUnavailable=a._numUnavailable+1
end
end
end
a:_collectUnavailableItems(e,c,false)
if#f>0 then
local l=rawget(_G,"g")
local m=type(l)=="table"and l.timerManager or nil
if type(m)=="table"and type(m.addTimer)=="function"then
local n=nil
n=m:addTimer(1,nil,function()
if a._batchTimerId==n then
a._batchTimerId=nil
end
if a._isDisposed or a._checkGen~=c then
return
end
a:_collectUnavailableItems(f,c,true)
end,1,nil,a)
a._batchTimerId=n
else
a:_collectUnavailableItems(f,c,false)
end
end
if a._numUnavailable==0 then
if Logger and type(Logger.showTrace)=="function"then
Logger.showTrace("ProxyName: "..a:toString().." 直接回调")
end
a:_moduleRequest()
end
end
function onDataAvailable(a,b)
if a._isDisposed then
return
end
if b~=nil and b~=a._checkGen then
return
end
if(a._numUnavailable or 0)<=0 then
return
end
a._numUnavailable=a._numUnavailable-1
if a._numUnavailable==0 then
if Logger and type(Logger.showTrace)=="function"then
Logger.showTrace("ProxyName: "..a:toString().." 拉取数据后回调")
end
a:_moduleRequest()
end
end
function _finishCheckDataAvailableSafe(a,b)
if b~=nil and b~=a._checkGen then
return
end
_cancelBatchTimer(a)
a._numUnavailable=0
a.dataAvialableCallback=nil
end
function _moduleRequest(a)
if a._isDisposed then
return
end
local b=a:_moduleRequestMethodName()
local c=a:_isModuleRequestRepeat()
if b==""or b==nil then
a:_onModuleDataAvailable()
elseif c or(a._moduleRequestTime==0)then
local d=a:_getNetwork()
if d~=nil then
a._moduleRequestTime=(a._moduleRequestTime or 0)+1
d:sendMsg(b,function(b,c)
a:_onModuleDataAvailable(b,c)
end,a:_moduleRequestArgs())
else
a:_onModuleDataAvailable()
end
else
a:_onModuleDataAvailable()
end
end
function clearModuleRequest(a)
a._moduleRequestTime=0
end
function _moduleRequestMethodName(a)
return""
end
function _moduleRequestArgs(a)
return{}
end
function _isModuleRequestRepeat(a)
return true
end
function _onModuleDataAvailable(a,b,c)
if a._isDisposed then
return
end
local d,e=xpcall(function()
a:parseData(b)
end,debug.traceback)
if not d then
if Logger and type(Logger.showError)=="function"then
pcall(Logger.showError,"[BaseProxy] "..tostring(a:toString())..":parseData error: "..tostring(e))
end
end
local f=a.dataAvialableCallback
if f~=nil then
a.dataAvialableCallback=nil
f()
end
end
function parseData(a,b)
end
function essentialData(a)
return{}
end
function filterData(a,b)
local c={}
if type(b)~="table"then
return c
end
for d,e in pairs(b)do
if a:checkFilterData(e)then
table.insert(c,e)
end
end
return c
end
function checkFilterData(a,b)
if type(b)~="table"and type(b)~="userdata"then
return false
end
local c=nil
if type(b.getOpenSwitchEnums)=="function"then
local d,e=pcall(b.getOpenSwitchEnums,b)
if d then
c=e
else
return false
end
end
if type(c)=="table"and next(c)~=nil then
local f=a:_getOpenSwitchData()
if f==nil then
if Logger and type(Logger.showTrace)=="function"then
pcall(Logger.showTrace,a:toString()..": openSwitchData not initialized yet; skipping gated data")
end
return false
end
for g,h in pairs(c)do
local i,j=pcall(f.isAlreadyOpen,f,h)
if not i or j==false then
return false
end
end
end
if type(b.isFunctionOpen)=="function"then
local k,l=pcall(b.isFunctionOpen,b)
if not k or l~=true then
return false
end
end
return true
end
function dispose(a)
a._isDisposed=true
a._checkGen=(a._checkGen or 0)+1
_cancelBatchTimer(a)
a._numUnavailable=0
a._moduleRequestTime=0
a.dataAvialableCallback=nil
end
