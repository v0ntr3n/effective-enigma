Downloader=class("Downloader",function()
return EventDispatcher.create()
end)
local kETFinished="Downloader.finished"
local kETProgress="Downloader.progress"
local kStatusPattern="HTTP/[%d%.]+%s+(%d+)%s*([^\r\n]*)"
local kRangePatternLower="content%-range:%s*bytes%s+(%d+)%-(%d+)%/(%d+)"
local kContentPatternLower="content%-length:%s*(%d+)"
Downloader.STATUS_PATTERN=kStatusPattern
Downloader.RANGE_PATTERN_LOWER=kRangePatternLower
Downloader.CONTENT_PATTERN_LOWER=kContentPatternLower
local function formatLogMsg(a,...)
return(select("#",...)>0)and string.format(tostring(a),...)or tostring(a)
end
local function logTrace(a,...)
if Logger and type(Logger.showTrace)=="function"then
Logger.showTrace(formatLogMsg(a,...))
end
end
local function logDebug(a,...)
if Logger and type(Logger.showDebug)=="function"then
Logger.showDebug(formatLogMsg(a,...))
end
end
local function logWarn(a,...)
local b=formatLogMsg(a,...)
if Logger and type(Logger.showWarning)=="function"then
Logger.showWarning(b)
else
print("[Downloader][WARN] "..b)
end
end
local function openPartialBinaryFile(a)
local b=io.open(a,"r+b")
if b then
local c,d=b:seek("end")
if c==nil then
b:close()
return nil,0,d
end
return b,c,nil
end
local e,f=io.open(a,"wb")
if not e then
return nil,0,f
end
return e,0,nil
end
local function closeStreamFile(a)
if a.mFile then
pcall(function()a.mFile:flush()end)
pcall(function()a.mFile:close()end)
a.mFile=nil
end
end
local function initRangeState(a,b,c)
a.mRangeStart=0
a.mSavedBytes=c or 0
a.mRangeEnd=0
a.mRangeSize=0
a.mNowBytes=0
a.mHeader=""
a.mHeaderOk=nil
a.mSavePath=b or""
end
local function processHttpHeader(a,b,c)
if a.mHeader==""then
logTrace("header is empty")
return
end
local d,e=nil,nil
for f,g in string.gmatch(a.mHeader,kStatusPattern)do
d,e=f,g
end
if d==nil then
closeStreamFile(a)
a.mHeaderOk=false
b(c("status",a.mHeader))
return
end
local h=tonumber(d)or 0
if h>303 or h<200 then
closeStreamFile(a)
a.mHeaderOk=false
b(e or("HTTP "..tostring(d)))
return
end
local i=string.lower(a.mHeader)
local j,k=nil,nil
for l,m,n in string.gmatch(i,kRangePatternLower)do
j,k=l,m
end
if j==nil then
a.mRangeStart=0
local o=nil
for p in string.gmatch(i,kContentPatternLower)do
o=p
end
if o==nil then
closeStreamFile(a)
a.mHeaderOk=false
b(c("length",a.mHeader))
return
end
a.mRangeSize=tonumber(o)or 0
a.mRangeEnd=math.max(0,a.mRangeSize-1)
if a.mSavedBytes>0 then
closeStreamFile(a)
local q,r=io.open(a.mSavePath..".dl","wb")
if not q then
a.mHeaderOk=false
b(tostring(r))
return
end
a.mFile=q
a.mSavedBytes=0
end
else
a.mRangeStart=tonumber(j)or 0
a.mRangeEnd=tonumber(k)or 0
a.mRangeSize=a.mRangeEnd+1
end
if a.mRangeStart<=a.mSavedBytes and a.mFile~=nil then
a.mFile:seek("set",a.mRangeStart)
a.mNowBytes=a.mRangeStart
else
closeStreamFile(a)
a.mHeaderOk=false
b(c("range",a.mHeader))
return
end
a.mHeaderOk=true
if a.mRangeSize==0 then
closeStreamFile(a)
local s=GameUtil:rename(a.mSavePath..".dl",a.mSavePath)
b((s==0)and"ok"or"rename failed")
end
end
local function processBodyChunk(a,b,c,d)
if a.mHeaderOk==nil then
a:doHeader()
end
if a.mHeaderOk and a.mFile~=nil and type(b)=="string"then
a.mFile:write(b)
a.mNowBytes=a.mNowBytes+#b
local e=(a.mRangeSize>0)and math.ceil(a.mNowBytes*100/a.mRangeSize)or 100
c(e)
if a.mRangeSize>0 and a.mNowBytes>=a.mRangeSize then
closeStreamFile(a)
local f=GameUtil:rename(a.mSavePath..".dl",a.mSavePath)
d((f==0)and"ok"or"rename failed")
end
end
end
local function processHttpFinished(a,b,c)
logTrace("download finished")
if a.mHeaderOk==nil then
a:doHeader()
end
if a.mHeaderOk==false then
return
end
local d=(b and type(b.getResponseCode)=="function")and b:getResponseCode()or-1
if d>303 or d<0 then
local e=(b and type(b.getErrorBuffer)=="function")and b:getErrorBuffer()or"HTTP error"
closeStreamFile(a)
a.mHeaderOk=false
c(e)
end
end
local function startRangeRequest(a,b,c,d,e,f,g,h,i)
local j=tostring(c)..".dl"
local k,l,m=openPartialBinaryFile(j)
if not k then
f(string.format("open file:%s failed (%s)",j,tostring(m)))
return false
end
a.mFile=k
local n=LuaHttpRequest:newRequest()
n:setTimeoutForRead(tonumber(d)or 30)
if e then
n:setLowSpeed(e.lowSpeed)
n:setTimeoutForLowSpeed(e.timeout)
end
n:setRequestType(CCHttpRequest.kHttpGet)
n:setUrl(b)
if l>0 then
n:addHeader(string.format("Range: bytes=%d-",l))
end
logDebug("savedBytes:%d",l)
initRangeState(a,c,l)
n:setBodyDataScriptFunc(g,false)
n:setHeaderDataScriptFunc(h,false)
n:setResponseScriptFunc(i)
CCHttpClient:getInstance():send(n)
n:release()
return true
end
Downloader._formatLogMsg=formatLogMsg
Downloader._logTrace=logTrace
Downloader._logDebug=logDebug
Downloader._openPartialBinaryFile=openPartialBinaryFile
Downloader._closeStreamFile=closeStreamFile
Downloader._initRangeState=initRangeState
Downloader._processHttpHeader=processHttpHeader
Downloader._processBodyChunk=processBodyChunk
Downloader._processHttpFinished=processHttpFinished
Downloader._startRangeRequest=startRangeRequest
function Downloader.create()
local a=Downloader.new()
initRangeState(a,"",0)
a.mFile=nil
a.mPercent=0
return a
end
function Downloader:closeFile()
closeStreamFile(self)
end
local function defaultDownloaderErr(a,b)
return"Bad Http Response "..b
end
function Downloader:doHeader()
if self.mHeader~=""then
logTrace("header:%s",self.mHeader)
end
processHttpHeader(self,function(a)
self:dispatch({type=kETFinished,err=a})
end,defaultDownloaderErr)
end
function Downloader:onBodyData(a)
processBodyChunk(self,a,function(a)
if a~=self.mPercent then
self.mPercent=a
self:dispatch({type=kETProgress,percent=self.mPercent})
logTrace("download:%d",a)
end
end,function(a)
self:dispatch({type=kETFinished,err=a})
end)
end
function Downloader:onHeaderData(a)
if type(a)=="string"then
self.mHeader=self.mHeader..a
end
end
function Downloader:onFinished(a,b)
processHttpFinished(self,b,function(a)
logWarn("download failed:%s",tostring(a))
self:dispatch({type=kETFinished,err=a})
end)
end
function Downloader:start(a,b,c)
self:closeFile()
logTrace("save file to:%s",tostring(b))
self.mPercent=0
startRangeRequest(
self,
a,
b,
c,
nil,
function(a)
self:dispatch({type=kETFinished,err=a})
end,
function(...)self:onBodyData(...)end,
function(...)self:onHeaderData(...)end,
function(...)self:onFinished(...)end
)
end
function Downloader:dispatchEvent(a,b)
if not a or type(b)~="table"then
return
end
if b.type==kETFinished then
if type(a.onFinished)=="function"then
a:onFinished(b)
end
elseif b.type==kETProgress then
if type(a.onProgress)=="function"then
a:onProgress(b)
end
else
logWarn("unknown event type:%s",tostring(b.type))
end
end
return Downloader
