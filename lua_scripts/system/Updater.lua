module(...,seeall("lib.Class"),package.seeall)
local Downloader=_G.Downloader or require("system.Downloader")
g.config=(g and g.config)or require("config.Config")
Util=(g and g.util)or require("utils.Util")
T_SAVE_PATH=string.format("%s%s",(g and g.writablePath)or"","dltmp")
STATUS_PATTERN=Downloader.STATUS_PATTERN
RANGE_PATTERN_LOWER=Downloader.RANGE_PATTERN_LOWER
CONTENT_PATTERN_LOWER=Downloader.CONTENT_PATTERN_LOWER
local logDebug=Downloader._logDebug
local function logError(a,...)
local b=Downloader._formatLogMsg(a,...)
if Logger and type(Logger.showError)=="function"then
Logger.showError(b)
else
print("[Updater][ERROR] "..b)
end
end
local function safeTrackUpdaterEvent(a)
if not(g and g.SDKUtil and type(g.SDKUtil.trackEvent)=="function")then
return
end
local b=""
if type(g.SDKUtil.getDeviceInfo)=="function"then
local c,d=pcall(g.SDKUtil.getDeviceInfo)
if c and type(d)=="table"and d.UUID~=nil then
b=tostring(d.UUID)
end
end
pcall(g.SDKUtil.trackEvent,a,{device_id=b})
end
local function resolveTargetResPath()
local a=_G.BootstrapConfig or(g and g.bootstrapConfig)
if type(a)=="table"and type(a.hotUpdatePath)=="string"and a.hotUpdatePath~=""then
return a.hotUpdatePath
end
return string.format("%s%s",(g and g.writablePath)or"","Resources")
end
local function formatUpdaterHeaderErr(a,b)
if a=="length"then
return string.format("Missing Content-Length /%s",b)
elseif a=="range"then
return string.format("Invalid Content-Range offset /%s",b)
end
return string.format("Bad Http Response /%s",b)
end
function ctor(a)
a.mName=""
Downloader._initRangeState(a,"",0)
a.mFile=nil
a.mFiles=nil
end
function closeActiveFile(a)
Downloader._closeStreamFile(a)
end
function start(a,b,c,d)
safeTrackUpdaterEvent("af_first_cdn_start")
T_SAVE_PATH=string.format("%s%s",(g and g.writablePath)or"","dltmp")
local e=nil
if not GameUtil:isDir(T_SAVE_PATH)then
if 0~=GameUtil:mkdir(T_SAVE_PATH,Util:octal2Decimal("0700"))then
a:onDownloadOnceFinished({err="create tmp dir failed"})
return
end
else
local f=io.open(T_SAVE_PATH.."/id.txt","rb")
if f then
e=tonumber(f:read("*a"))
f:close()
end
end
a.timeOut=tonumber(d)or 30
a.mFiles=type(c)=="table"and c or{}
a.mUrl=string.gsub(tostring(b or""),"/+$","")
a.mIndex=(e and e>=0)and e or 0
if a.mIndex<#a.mFiles then
a.mIndex=a.mIndex+1
a.mName=tostring(a.mFiles[a.mIndex])
a:downloadOnce(string.format("%s/%s",a.mUrl,a.mName))
else
a:onUpdateOnceFinished(true)
end
end
function downloadOnce(a,b)
a:closeActiveFile()
logDebug("Updater:start: url:%s, fileName:%s",tostring(b),tostring(a.mName))
local c=string.format("%s/%s",T_SAVE_PATH,a.mName)
Downloader._startRangeRequest(
a,
b,
c,
a.timeOut,
{lowSpeed=1,timeout=10},
function(b)
a:onDownloadOnceFinished({err=b})
end,
function(...)a:onGetBody(...)end,
function(...)a:onGetHeader(...)end,
function(...)a:onHTTPReqFinished(...)end
)
end
function onProgress(a,b)
if not a.mFiles or#a.mFiles==0 then
return
end
local c=(a.mIndex-1+b/100)/#a.mFiles*100
if a.mlistener and type(a.mlistener.onDownloadProgress)=="function"then
a.mlistener:onDownloadProgress(c)
end
end
function onDownloadOnceFinished(a,b)
a:closeActiveFile()
if b and b.err=="ok"then
local c=string.format("%s/%s",T_SAVE_PATH,a.mName)
local d=Util:digestFile(c,CCCrypto.EDigestMD5,false)
logDebug("tmpMd5: %s, expected: %s",tostring(d),tostring(a.mName))
if string.lower(tostring(a.mName))~=string.lower(tostring(d or""))then
logError("MD5 mismatch for chunk %s (got %s)",tostring(a.mName),tostring(d))
Util:removeDir(c)
a:onUpdateOnceFinished(false)
return
end
local e=T_SAVE_PATH.."/id.txt"
local f=io.open(e,"wb")
if not f then
logError("Failed to persist chunk progress file: %s",e)
a:onUpdateOnceFinished(false)
return
end
f:write(tostring(a.mIndex))
f:flush()
f:close()
if a.mIndex<#a.mFiles then
a.mIndex=a.mIndex+1
a.mName=tostring(a.mFiles[a.mIndex])
a:downloadOnce(string.format("%s/%s",a.mUrl,a.mName))
else
a:onUpdateOnceFinished(true)
end
else
a:onUpdateOnceFinished(false)
end
end
function onUpdateOnceFinished(a,b)
if not b then
if a.mlistener and type(a.mlistener.onUpdateOnceFinished)=="function"then
a.mlistener:onUpdateOnceFinished(false)
end
return
end
local c=false
if a.mFiles and#a.mFiles>0 then
local d=string.format("%s/sg2Res.zip",T_SAVE_PATH)
Util:removeDir(d)
if a:combineFiles(a.mFiles,d)then
local e=GameUtil:unzip(d,T_SAVE_PATH)
if e==GameUtil.EUnzipOk then
local f=resolveTargetResPath()
if Util:copyDir(string.format("%s/Resources",T_SAVE_PATH),f,true)then
c=true
else
logError("Failed to copy extracted Resources into %s",tostring(f))
end
else
logError("Failed to unzip combined archive %s (ret=%s)",d,tostring(e))
end
end
else
c=true
end
Util:removeDir(T_SAVE_PATH)
if a.mlistener and type(a.mlistener.onUpdateOnceFinished)=="function"then
a.mlistener:onUpdateOnceFinished(c)
end
if c then
safeTrackUpdaterEvent("af_first_cdn_complete")
end
end
function doHeader(a)
Downloader._processHttpHeader(a,function(b)
a:onDownloadOnceFinished({err=b})
end,formatUpdaterHeaderErr)
end
function onGetBody(a,b)
Downloader._processBodyChunk(a,b,function(b)
a:onProgress(b)
end,function(b)
a:onDownloadOnceFinished({err=b})
end)
end
function onGetHeader(a,b)
if type(b)=="string"then
a.mHeader=a.mHeader..b
end
end
function onHTTPReqFinished(a,b,c)
Downloader._processHttpFinished(a,c,function(b)
a:onDownloadOnceFinished({err=b})
end)
end
function addListener(a,b)
a.mlistener=b
end
function dispatch(a,b,c)
end
function combineFiles(a,b,c)
local d,e=io.open(c,"wb")
if not d then
logError("Failed to open target archive %s for writing: %s",tostring(c),tostring(e))
return false
end
local f=8192
for g,h in ipairs(b or{})do
local i=string.format("%s/%s",T_SAVE_PATH,tostring(h))
local j=io.open(i,"rb")
if not j then
d:close()
Util:removeDir(c)
logError("Failed to open downloaded chunk %s during combineFiles",i)
return false
end
local k=j:read(f)
while k do
d:write(k)
k=j:read(f)
end
j:close()
end
d:flush()
d:close()
return true
end
function dispose(a)
a:closeActiveFile()
if type(a.clearUserData)=="function"then
a:clearUserData()
end
end
