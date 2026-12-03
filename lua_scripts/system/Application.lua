module(...,seeall("lib.Class"),package.seeall)
Updater=require("system.Updater")
RESPKGNAME="sg2Res"
TSAVEPATH=(g and g.writablePath or"").."dltmp"
RESPATH=(g and g.writablePath or"").."Resources"
T_SAVE_PATH=string.format("%s%s",(g and g.writablePath or""),"dltmp")
PF_CONFIG=g and g.platformConfig or nil
PF_UTIL=g and g.platformUtil or nil
local MAGIC_ENCRYPTED_HEADER="\254\254\254\254"
local MAGIC_LUAJIT_BC="\27LJ"
local MAGIC_LUA51_BC="\27Lua"
local UTF8_BOM="\239\187\191"
local _ins=nil
local _bootstrapCfgProbed=false
local _cachedBootstrapCfg=nil
local function logTrace(a,...)
local b=(select("#",...)>0)and string.format(tostring(a),...)or tostring(a)
if Logger and type(Logger.showTrace)=="function"then
Logger.showTrace(b)
else
print("[Application][TRACE] "..b)
end
end
local function logWarn(a,...)
local b=(select("#",...)>0)and string.format(tostring(a),...)or tostring(a)
if Logger and type(Logger.showWarning)=="function"then
Logger.showWarning(b)
else
print("[Application][WARN] "..b)
end
end
local function logError(a,...)
local b=(select("#",...)>0)and string.format(tostring(a),...)or tostring(a)
if Logger and type(Logger.showError)=="function"then
Logger.showError(b)
else
print("[Application][ERROR] "..b)
end
end
local function safeLang(a,b)
if type(lang)=="function"then
local c,d=pcall(lang,a)
if c and type(d)=="string"and d~=""then
return d
end
end
return b or tostring(a)
end
local function getBootstrapConfig()
if type(_G.BootstrapConfig)=="table"then
return _G.BootstrapConfig
end
if g and type(g.bootstrapConfig)=="table"then
return g.bootstrapConfig
end
if _cachedBootstrapCfg~=nil then
return _cachedBootstrapCfg
end
if not _bootstrapCfgProbed then
_bootstrapCfgProbed=true
local a={"BootstrapConfig","config.BootstrapConfig","scripts.config.BootstrapConfig"}
for b,c in ipairs(a)do
if type(package.loaded[c])=="table"then
_cachedBootstrapCfg=package.loaded[c]
return _cachedBootstrapCfg
end
local d,e=pcall(require,c)
if d and type(e)=="table"then
_cachedBootstrapCfg=e
return _cachedBootstrapCfg
end
end
end
return{}
end
local function getPfConfig()
local a=(g and g.platformConfig)or PF_CONFIG
if type(a)=="table"then
PF_CONFIG=a
return a
end
return{}
end
local function getPfUtil()
local a=(g and g.platformUtil)or PF_UTIL
if type(a)=="table"then
PF_UTIL=a
return a
end
return nil
end
local function normalizePath(a)
if type(a)~="string"then
return""
end
local b=string.gsub(a,"\\","/")
b=string.gsub(b,"/+$","")
return b
end
local function isDesktopPlatform()
local a=getBootstrapConfig()
if a.isDesktop~=nil then
return a.isDesktop==true
end
if CCApplication and type(CCApplication.sharedApplication)=="function"then
local b,c=pcall(function()return CCApplication:sharedApplication()end)
if b and c and type(c.getTargetPlatform)=="function"then
local d,e=pcall(function()return c:getTargetPlatform()end)
if d and e~=nil then
if(kTargetWindows~=nil and e==kTargetWindows)
or(kTargetLinux~=nil and e==kTargetLinux)
or(kTargetMacOS~=nil and e==kTargetMacOS)then
return true
end
if(kTargetAndroid~=nil and e==kTargetAndroid)
or(kTargetIphone~=nil and e==kTargetIphone)
or(kTargetIpad~=nil and e==kTargetIpad)then
return false
end
end
end
end
if g and g.config and g.config.currentOS==nil then
return true
end
return false
end
local function isDesktopOrDevMode()
local a=getBootstrapConfig()
if a.allowVersionFallback~=nil then
return a.allowVersionFallback==true
end
if isDesktopPlatform()then
return true
end
if g and(g.isDebug==true or g.is_run_developing_code==true or g.isRefresh==false)then
return true
end
return false
end
local function shouldSkipHotUpdate()
local a=getBootstrapConfig()
if a.skipHotUpdate==true then
return true
end
local b=getPfConfig()
if b.skipHotUpdate==true then
return true
end
if g and g.isRefresh==false then
return true
end
return false
end
local function getHotUpdateResPath()
local a=getBootstrapConfig()
if type(a.hotUpdatePath)=="string"and a.hotUpdatePath~=""then
return a.hotUpdatePath
end
return((g and g.writablePath)or"").."Resources"
end
local function isProtectedResourcePath(a)
local b=normalizePath(a)
if b==""or b=="/"or b=="."or b==".."or#b<4 then
return true
end
local c=getBootstrapConfig()
if c.protectResources==true then
return true
end
if isDesktopPlatform()then
local d=type(c.hotUpdatePath)=="string"
and c.hotUpdatePath~=""
and normalizePath(c.hotUpdatePath)~=normalizePath(((g and g.writablePath)or"").."Resources")
if not d then
return true
end
end
if CCFileUtils and type(CCFileUtils.sharedFileUtils)=="function"then
local e,f=pcall(function()return CCFileUtils:sharedFileUtils()end)
if e and f and type(f.fullPathForFilename)=="function"then
for h,i in ipairs({"scripts","res","scripts/main.lua"})do
local j,k=pcall(function()return f:fullPathForFilename(i)end)
if j and type(k)=="string"and k~=""then
local l=normalizePath(k)
if l==b
or string.sub(l,1,#b+1)==(b.."/")then
return true
end
end
end
end
end
return false
end
local function safeRemoveHotUpdateDir(a)
if isProtectedResourcePath(a)then
logWarn("Protected desktop/bundled resource directory; refusing removeDir(%s)",tostring(a))
return false
end
if g and g.util and type(g.util.removeDir)=="function"then
g.util:removeDir(a)
return true
end
return false
end
local function safeLoadVersionFile(a)
if type(a)~="string"or a==""then
return nil
end
local b=io.open(a,"rb")
if not b then
return nil
end
local c=b:read("*a")
b:close()
if type(c)~="string"or#c==0 then
return nil
end
if string.sub(c,1,3)==UTF8_BOM then
c=string.sub(c,4)
end
if#c>=4 and string.sub(c,1,4)==MAGIC_ENCRYPTED_HEADER then
logWarn("Skipping encrypted 0xFEFEFEFE header in %s (cannot pass raw encrypted bytes to loadstring)",a)
return nil
end
if(#c>=3 and string.sub(c,1,3)==MAGIC_LUAJIT_BC)
or(#c>=4 and string.sub(c,1,4)==MAGIC_LUA51_BC)then
logWarn("Skipping binary bytecode header (\\x1bLJ / \\x1bLua) in %s on x64 GC64 runtime",a)
return nil
end
local d,e
if type(load)=="function"then
local f,g,h=pcall(load,c,"@"..a,"t",{})
if f then
d,e=g,h
end
end
if not d and e==nil and type(loadstring)=="function"then
d,e=loadstring(c,"@"..a)
if d and type(setfenv)=="function"then
setfenv(d,{})
end
end
if type(d)~="function"then
logWarn("Failed to compile %s: %s",a,tostring(e))
return nil
end
local i,j=pcall(d)
if not i or type(j)~="table"then
logWarn("Failed to evaluate %s: %s",a,tostring(j))
return nil
end
if type(j.script)~="string"or type(j.package)~="string"then
logWarn("Ignoring malformed version table in %s (missing package/script string fields)",a)
return nil
end
return j
end
local function safeGetDeviceInfo()
if g and g.SDKUtil and type(g.SDKUtil.getDeviceInfo)=="function"then
local a,b=pcall(g.SDKUtil.getDeviceInfo)
if a and type(b)=="table"then
return b
end
end
return{}
end
local function safeGetAppleReviewState()
if g and g.SDKUtil and type(g.SDKUtil.getAppleReviewState)=="function"then
local a,b=pcall(g.SDKUtil.getAppleReviewState)
if a then
return b==true
end
end
if g then
return(g.isAppleReview==true)or(g.isGreenPack==true)
end
return false
end
local function safeOpenUrl(a)
if type(a)~="string"or a==""then
return
end
if g and g.SDKUtil and type(g.SDKUtil.openUrl)=="function"then
local b=pcall(g.SDKUtil.openUrl,a)
if b then
return
end
end
if CCApplication and type(CCApplication.sharedApplication)=="function"then
local c,d=pcall(function()return CCApplication:sharedApplication()end)
if c and d and type(d.openURL)=="function"then
pcall(function()d:openURL(a)end)
end
end
end
local function appendQueryString(a,b)
if type(a)~="string"or a==""then
return""
end
if type(b)~="string"or b==""then
return a
end
b=string.gsub(b,"^[?&]+","")
if string.find(a,"?",1,true)then
local c=string.sub(a,-1)
if c=="?"or c=="&"then
return a..b
end
return a.."&"..b
end
return a.."?"..b
end
local function joinUrlPath(a,b)
a=tostring(a or"")
b=tostring(b or"")
if a==""then
return b
end
if b==""then
return a
end
if string.sub(a,-1)=="/"and string.sub(b,1,1)=="/"then
return a..string.sub(b,2)
elseif string.sub(a,-1)~="/"and string.sub(b,1,1)~="/"then
return a.."/"..b
end
return a..b
end
local function compareVersionSafe(a,b)
local c=getPfUtil()
if c and type(c.compareVersion)=="function"then
local d,e=pcall(function()return c:compareVersion(a,b)end)
if d and type(e)=="number"then
return e
end
end
if tostring(a)==tostring(b)then
return 0
end
local f,g={},{}
for h in string.gmatch(tostring(a or""),"%d+")do f[#f+1]=tonumber(h)or 0 end
for i in string.gmatch(tostring(b or""),"%d+")do g[#g+1]=tonumber(i)or 0 end
local j=math.max(#f,#g)
for k=1,j do
local l,m=f[k]or 0,g[k]or 0
if l>m then return 1 elseif l<m then return-1 end
end
return 0
end
local function classifyVersionResponse(a,b)
local c=(a and a.Code_Update_None)or 1
local d=(a and a.Code_Update_Base)or 2
local e=(a and a.Code_Update_Script)or 3
local f=(a and a.Code_WebClient_Error)or-1
if type(b)~="table"or next(b)==nil then
return f
end
if b.errornu~=nil and tostring(b.errornu)~="0"then
logWarn("getversion returned errornu=%s errordesc=%s",
tostring(b.errornu),tostring(b.errordesc))
return f
end
if type(b.base)=="table"and next(b.base)~=nil then
local g=tonumber(b.base.is_force or b.base.isForce or 0)
if g==1 or tonumber(b.status)==2 then
return d
end
end
if type(b.script)=="table"and next(b.script)~=nil then
return e
end
local h=tonumber(b.status)
local i=tonumber(b.error_id)
if h==0 or i==200 or(i==500 and tostring(b.errornu or"0")=="0")then
return c
end
if a and type(a.parseVersionData)=="function"then
local j,k=pcall(function()return a:parseVersionData(b)end)
if j and k~=nil then
return k
end
end
return f
end
function ins(a)
_ins=_ins or a:new()
return _ins
end
function ctor(a)
a.mUpdating=false
a.tmpData={}
a._hasEnteredLogin=false
end
function startCheckAndUpdate(a,b)
a._OKCallback=b
a._hasEnteredLogin=false
a.checkOBBTag=false
RESPATH=getHotUpdateResPath()
TSAVEPATH=((g and g.writablePath)or"").."dltmp"
T_SAVE_PATH=TSAVEPATH
a:getTotalVersion()
end
function getTotalVersion(a)
local b=(g and g.pkgVer)or{package="1.0.0",script="1.0.0",svn=0,csvSvn=0}
local c=getHotUpdateResPath()
RESPATH=c
local d=c.."/scripts/version.lua"
local e=nil
if g and g.isRefresh~=false then
e=safeLoadVersionFile(d)
end
if g then
g.resVer=e
end
local f=not e
if e then
if compareVersionSafe(b.script,e.script)>=0 then
if safeRemoveHotUpdateDir(RESPATH)then
if CCFileUtils and type(CCFileUtils.sharedFileUtils)=="function"then
local h,i=pcall(function()return CCFileUtils:sharedFileUtils()end)
if h and i and type(i.purgeCachedEntries)=="function"then
i:purgeCachedEntries()
end
end
end
a.mPkgVersion,a.mScrVersion=b.package,b.script
a.mSvn,a.mCsvSvn=b.svn or 0,b.csvSvn or 0
f=true
else
a.mPkgVersion,a.mScrVersion=b.package,e.script
a.mSvn=e.svn or b.svn or 0
a.mCsvSvn=e.csvSvn or b.csvSvn or 0
end
else
a.mPkgVersion,a.mScrVersion=b.package,b.script
a.mSvn,a.mCsvSvn=b.svn or 0,b.csvSvn or 0
end
if g and g.localDataConst and g.localDataConst.updatePkgTime~=nil and g.localDataManager then
g.updatePkgTime=g.localDataManager:getNumber(g.localDataConst.updatePkgTime)
end
if shouldSkipHotUpdate()then
logTrace("skipHotUpdate active; bypassing remote version check (%s / %s)",
tostring(a.mPkgVersion),tostring(a.mScrVersion))
if type(sendNotification)=="function"then
sendNotification("login_unzip_google_obb_tips_close")
end
a:gotoLogin()
return
end
if f and a:getIsCheckOBB()then
a:checkOBB()
else
if type(sendNotification)=="function"then
sendNotification("login_unzip_google_obb_tips_close")
end
a:checkVersion()
end
end
function getIsCheckOBB(a)
if isDesktopPlatform()then
return false
end
if CCApplication and type(CCApplication.sharedApplication)=="function"then
local b,c=pcall(function()return CCApplication:sharedApplication():getTargetPlatform()end)
if not b or c~=kTargetAndroid then
return false
end
else
return false
end
if not(g and g.isSDK)then
return false
end
if a.checkOBBTag then
return false
end
if not(g.SDKUtil and type(g.SDKUtil.generateSaveFileName)=="function")then
return false
end
return true
end
function checkOBB(a)
local b,c=pcall(g.SDKUtil.generateSaveFileName,{eventType=103,obbName="main"})
local d,e=pcall(g.SDKUtil.generateSaveFileName,{eventType=103,obbName="patch"})
if not b then c=nil end
if not d then e=nil end
if c and c~=""then
if GameUtil:isDir(T_SAVE_PATH)then
g.util:removeDir(T_SAVE_PATH)
end
if 0~=GameUtil:mkdir(T_SAVE_PATH,g.util:octal2Decimal("0700"))then
logError("Failed to create temporary OBB directory: %s",tostring(T_SAVE_PATH))
a:checkVersion()
return
end
local f=getHotUpdateResPath()
local h=GameUtil:unzip(c,T_SAVE_PATH)
local i=(e and e~="")and GameUtil:unzip(e,T_SAVE_PATH)or GameUtil.EUnzipOk
if h==GameUtil.EUnzipOk and i==GameUtil.EUnzipOk then
local j=g.util:copyDir(string.format("%s/Resources",T_SAVE_PATH),f,true)
if j then
a.checkOBBTag=true
g.util:removeDir(c)
if e and e~=""then
g.util:removeDir(e)
end
g.util:removeDir(T_SAVE_PATH)
if type(restartGame)=="function"then
restartGame()
end
return
else
logError("OBB copyDir failed into %s",tostring(f))
end
else
logError("OBB unzip failed: main=%s patch=%s",tostring(h),tostring(i))
end
if type(sendNotification)=="function"then
sendNotification("login_unzip_google_obb_tips_close")
end
g.util:removeDir(T_SAVE_PATH)
end
a:checkVersion()
end
function resolveCheckVersionUrl(a)
local b=getBootstrapConfig()
local c=getPfConfig()
if type(b.checkVersionUrl)=="string"and b.checkVersionUrl~=""then
return b.checkVersionUrl
end
local d=b.mapiHost or b.httpHost or b.webHost or b.host
if type(d)=="string"and d~=""then
return joinUrlPath(d,"phone/getversion")
end
if type(c.checkVersionUrl)=="string"and c.checkVersionUrl~=""then
return c.checkVersionUrl
end
if type(c.webHost)=="string"and c.webHost~=""then
return joinUrlPath(c.webHost,"phone/getversion")
end
return nil
end
function buildVersionQueryParams(a)
local b=getBootstrapConfig()
local c=getPfConfig()
local d=b.os or c.os
if not d or d==""then
if g and g.config and g.config.currentOS and g.config.currentOS~=""then
d=g.config.currentOS
else
d="android"
end
end
local e=b.pl or c.pl
if not e or e==""or e=="develop"then
e=(d=="ios")and"vngios"or"vngadr"
end
local f=b.gn
if not f or f==""then
if c.gn and c.gn~=""and c.gn~="xsg"then
f=c.gn
else
f="vnsg2"
end
end
local h=os.time()
if g and g.timeManager and type(g.timeManager.getServerTime)=="function"then
local i,j=pcall(function()return g.timeManager:getServerTime()end)
if i and type(j)=="number"and j>0 then
h=j
end
end
return{
packageVersion=tostring(a.mPkgVersion or"1.0.0"),
scriptVersion=tostring(a.mScrVersion or"1.0.0"),
pl=tostring(e),
gn=tostring(f),
os=tostring(d),
time=h,
}
end
function checkVersion(a)
if shouldSkipHotUpdate()then
logTrace("skipHotUpdate enabled in checkVersion; proceeding directly to login")
a:gotoLogin()
return
end
local b=getBootstrapConfig()
local c=getPfUtil()
local d=(g and g.isSDK==true)
and(b.forceDirectHttpVersionCheck~=true)
and(b.checkVersionUrl==nil or b.checkVersionUrl=="")
and(b.mapiHost==nil or b.mapiHost=="")
and(g.SDKUtil and type(g.SDKUtil.getVersionInfo)=="function")
if d then
local e=function(b)
if type(b)=="table"and tostring(b.errornu)=="0"then
local d=classifyVersionResponse(c,b)
if d==((c and c.Code_Update_None)or 1)then
a.mSvn=tonumber(b.svn)or a.mSvn
a.mCsvSvn=tonumber(b.csvSvn)or a.mCsvSvn
end
a:parseVersionData(d,b)
else
local e=(type(b)=="table"and b.errordesc)or"getVersionInfo failed"
logWarn("SDK getVersionInfo returned error: %s",tostring(e))
if isDesktopOrDevMode()then
logWarn("Desktop/dev mode active; bypassing SDK getversion failure and proceeding to login")
a:gotoLogin()
elseif g and g.alertManager and type(g.alertManager.showConfirmAlert)=="function"then
g.alertManager:showConfirmAlert(nil,tostring(e),safeLang("app_1","Retry"),function()
a:checkVersion()
end)
else
a:gotoLogin()
end
end
end
g.SDKUtil.getVersionInfo(e,a.mScrVersion,a.mPkgVersion)
return
end
local f=a:resolveCheckVersionUrl()
if not f or f==""then
logWarn("No checkVersionUrl configured in BootstrapConfig or PF_CONFIG; falling back to gotoLogin()")
a:gotoLogin()
return
end
local h=getPfConfig()
local i=a:buildVersionQueryParams()
local j=""
if c and type(c.createParaString)=="function"then
j=c:createParaString(i)
else
local k={}
for l,m in pairs(i)do
k[#k+1]=tostring(l).."="..tostring(m)
end
table.sort(k)
j=table.concat(k,"&")
end
local n=appendQueryString(f,j)
logTrace("Checking game version via URL: %s",n)
local o=LuaHttpRequest:newRequest()
o:setRequestType(CCHttpRequest.kHttpGet)
o:setTimeoutForConnect(tonumber(h.httpConnTimeout)or 15)
o:setUrl(n)
o:setResponseScriptFunc(function(...)
a:onGetVersion(...)
end)
CCHttpClient:getInstance():send(o)
o:release()
end
function onGetVersion(a,b,c)
local d=getPfUtil()
local e=(d and d.Code_NetWork_Error)or 0
local f=(d and d.Code_WebClient_Error)or-1
local g=(d and d.Code_Update_None)or 1
local h=-1
local i=nil
if c~=nil then
if type(c.getResponseCode)=="function"then
h=tonumber(c:getResponseCode())or-1
end
if type(c.getResponseData)=="function"then
i=c:getResponseData()
end
end
local j
local k=nil
if h~=200 then
j=e
logWarn("getversion HTTP request returned non-200 status (code=%s): %s",
tostring(h),string.format(safeLang("app_2","HTTP status %s"),tostring(h)))
elseif type(i)=="string"and#i>0 then
local l,m=pcall(cjson.decode,i)
if l and type(m)=="table"then
k=m
j=classifyVersionResponse(d,k)
if j==g then
a.mSvn=tonumber(k.svn)or a.mSvn
a.mCsvSvn=tonumber(k.csvSvn)or a.mCsvSvn
end
else
logWarn("getversion returned invalid JSON payload: %s",tostring(m))
j=f
end
else
logWarn("getversion returned HTTP 200 with empty response body")
j=f
end
a:parseVersionData(j,k)
end
function parseVersionData(a,b,c)
if g and g.loadingManager and type(g.loadingManager.hideDataLoading)=="function"then
g.loadingManager:hideDataLoading()
end
local d=getPfUtil()
local e=(d and d.Code_Update_None)or 1
local f=(d and d.Code_Update_Base)or 2
local h=(d and d.Code_Update_Script)or 3
local i=(d and d.Code_NetWork_Error)or 0
if b==e then
logTrace("Version is up to date (Code_Update_None)")
a:gotoLogin()
elseif b==f then
logTrace("Base package update required (Code_Update_Base)")
local j=getBootstrapConfig()
if isDesktopOrDevMode()and j.ignoreBaseUpdate==true then
logWarn("ignoreBaseUpdate active in desktop/dev mode; proceeding to gotoLogin()")
a:gotoLogin()
return
end
local k=(type(c)=="table"
and type(c.base)=="table"
and type(c.base.package)=="table"
and c.base.package)or{}
local l=tostring(k.updataDes or k.updateDesc or safeLang("app_4","New version available"))
local m=function()
local a=k.packageUrl
if type(a)~="string"or a==""then
a="http://127.0.0.1/"
end
safeOpenUrl(a)
end
local n=function()
if BTUtil and type(BTUtil.exitNow)=="function"then
BTUtil:exitNow()
end
end
if g and g.alertManager and type(g.alertManager.showAlert)=="function"then
g.alertManager:showAlert(
l,
m,
safeLang("app_4","Update"),
n,
safeLang("app_5","Exit"),
safeLang("app_6","Notice"),
true
)
else
logWarn("AlertManager unavailable for BaseUpdate (%s); falling back to gotoLogin()",l)
if isDesktopOrDevMode()then
a:gotoLogin()
end
end
elseif b==h then
logTrace("Incremental script update required (Code_Update_Script)")
a.pkgInfo=(type(c)=="table"and type(c.script)=="table")and c.script or{}
if#a.pkgInfo==0 then
a:gotoLogin()
return
end
local o=(type(c.static_url)=="string"and c.static_url~="")
and c.static_url or nil
local p=(type(c.spare_static_url)=="string"and c.spare_static_url~="")
and c.spare_static_url or nil
if not o and not p then
logWarn("Code_Update_Script missing static_url and spare_static_url; falling back to gotoLogin()")
a:gotoLogin()
return
end
a.downloadUrlList={
o or p,
p or o,
}
a.downloadUrlId=math.random(1,#a.downloadUrlList)
local q=0
for r,s in ipairs(a.pkgInfo)do
q=q+(tonumber(s.total_size)or 0)
end
q=q/1024
a.mTotalSize=q
logTrace("Total hot-update download size: %.2f KB",a.mTotalSize)
local function t()
if g and g.moduleManager and g.sceneNameConst then
g.moduleManager.open(g.sceneNameConst.loginDownloadScene,{totalSize=q})
end
a:prepareUpdate()
end
local u=safeGetDeviceInfo()
local v=u.Network or"wifi"
if safeGetAppleReviewState()and g and g.moduleManager and g.panelNameConst then
g.moduleManager.open(g.panelNameConst.loginDownloadHintPanel,{size=a.mTotalSize,cb=t})
else
t()
end
elseif b==i then
logWarn("Version check failed due to network/HTTP error (%s)",safeLang("app_7","Network error"))
if isDesktopOrDevMode()then
logWarn("Desktop/dev mode active; falling back cleanly to gotoLogin() instead of hanging on loading screen")
a:gotoLogin()
elseif g and g.alertManager and type(g.alertManager.showConfirmAlert)=="function"then
g.alertManager:showConfirmAlert(
nil,
safeLang("app_7","Network error while checking version. Retry?"),
safeLang("app_1","Retry"),
function()
a:checkVersion()
end
)
else
a:gotoLogin()
end
else
logWarn("Version check returned non-fatal status (%s: %s); proceeding to gotoLogin()",
tostring(b),safeLang("app_8","Version manifest fallback"))
a:gotoLogin()
end
end
function prepareUpdate(a)
a.downloadIdx=1
a.tmpData.gotPackSize=0
a.mUpdater=Updater:new()
a.mUpdater:addListener(a)
a:updateOnce()
end
function updateOnce(a)
local b=a.downloadIdx
local c=a.pkgInfo and a.pkgInfo[b]
if not c then
a:onUpdateFinished()
return
end
local d=getPfConfig()
local e=tonumber(d.downloadSpeed)or 32
if e<=0 then e=32 end
local f=tonumber(d.httpReadTimeout)or 30
local h=math.ceil((tonumber(c.total_size)or 0)/1024)
if h>5*1024 then
h=5*1024
end
local i=math.ceil(h/e)
if i<f then
i=f
end
a.toVersion=tostring(c.tar_version or a.mScrVersion or"1.0.0")
a.toSvnVer={
svn=tonumber(c.mSvnVer or c.svn)or a.mSvn or 0,
csvSvn=tonumber(c.mCsvSvnVer or c.csvSvn)or a.mCsvSvn or 0,
}
if type(sendNotification)=="function"and g and g.noteConst then
sendNotification(g.noteConst.LOGIN_DOWN_ON_PROGRESS,{type=2,version=a.toVersion})
end
local j=a.downloadUrlList[a.downloadUrlId]or a.downloadUrlList[1]or""
local k=joinUrlPath(j,c.path or"")
a.mUpdater:start(k,c.files or{},i)
end
function onLowMemory(a)
if CCDirector and type(CCDirector.sharedDirector)=="function"then
CCDirector:sharedDirector():purgeCachedData()
end
end
function gotoLogin(a)
if a._hasEnteredLogin then
return
end
a._hasEnteredLogin=true
if g then
g.pkgVersion,g.scrVersion=a.mPkgVersion,a.mScrVersion
g.svnVersion,g.csvSvnVersion=a.mSvn,a.mCsvSvn
end
if type(a._OKCallback)=="function"then
a._OKCallback()
end
end
function saveVersion(a,b,c,d,e)
local f=getHotUpdateResPath()
if isProtectedResourcePath(f)then
logWarn("Refusing to overwrite version.lua inside protected desktop Resources (%s)",tostring(f))
return false
end
local h=normalizePath(f).."/scripts"
for i,j in ipairs({normalizePath(f),h})do
if not GameUtil:isDir(j)then
local k=GameUtil:mkdir(j,g.util:octal2Decimal("0700"))
if k~=0 then
logError("mkdir failed for %s (ret=%s)",j,tostring(k))
return false
end
end
end
local l=h.."/version.lua"
local m,n=io.open(l,"wb")
if not m then
logError("Failed to open %s for writing: %s",l,tostring(n))
return false
end
local o=string.format(
"local version = {package = \"%s\", script = \"%s\", svn = %d, csvSvn = %d}\nreturn version\n",
tostring(b or"1.0.0"),
tostring(c or"1.0.0"),
tonumber(d)or 0,
tonumber(e)or 0
)
m:write(o)
m:flush()
m:close()
return true
end
function onDownloadProgress(a,b)
local c=a.pkgInfo and a.pkgInfo[a.downloadIdx]
if not c then
return
end
local d=a.tmpData.gotPackSize+(tonumber(c.total_size)or 0)*(tonumber(b)or 0)/100
if type(sendNotification)=="function"and g and g.noteConst then
sendNotification(g.noteConst.LOGIN_DOWN_ON_PROGRESS,{type=1,size=d/1024})
end
end
function onUpdateOnceFinished(a,b)
if b then
a.mScrVersion=a.toVersion
a.mSvn,a.mCsvSvn=a.toSvnVer.svn,a.toSvnVer.csvSvn
a:saveVersion(a.mPkgVersion,a.mScrVersion,a.mSvn,a.mCsvSvn)
local c=a.pkgInfo[a.downloadIdx]
a.tmpData.gotPackSize=a.tmpData.gotPackSize+(tonumber(c.total_size)or 0)
if g then
g.updatePkgTime=tonumber(c.mTime or c.time)or os.time()
if g.localDataManager and g.localDataConst and g.localDataConst.updatePkgTime~=nil then
g.localDataManager:setNumber(g.localDataConst.updatePkgTime,g.updatePkgTime)
end
end
if a.downloadIdx<#a.pkgInfo then
a.downloadIdx=a.downloadIdx+1
a:updateOnce()
else
if type(sendNotification)=="function"and g and g.noteConst then
sendNotification(g.noteConst.LOGIN_DOWN_ON_PROGRESS,{type=3})
end
a:onUpdateFinished()
end
else
local d=function()
local b=#(a.downloadUrlList or{})
if b>1 then
a.downloadUrlId=(a.downloadUrlId%b)+1
else
a.downloadUrlId=1
end
a:updateOnce()
end
if g and g.alertManager and type(g.alertManager.showConfirmAlert)=="function"then
g.alertManager:showConfirmAlert(nil,safeLang("app_9","Download failed"),safeLang("app_10","Retry"),d)
else
logError("Hot-update patch chunk download/extract failed and AlertManager is unavailable")
if isDesktopOrDevMode()then
a:gotoLogin()
end
end
end
end
function onUpdateFinished(a)
if a.mUpdater then
a.mUpdater:dispose()
a.mUpdater=nil
end
if g and g.layerManager and g.layerManager.stage and CCDelayTime and CCCallFunc and CCSequence then
local b=CCDelayTime:create(1)
local c=CCCallFunc:create(restartGame)
local d=CCSequence:createWithTwoActions(b,c)
g.layerManager.stage:runAction(d)
elseif type(restartGame)=="function"then
restartGame()
end
end
