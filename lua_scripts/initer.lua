local Bootstrap=package.loaded["bootstrap/Bootstrap"]
or package.loaded["scripts/bootstrap/Bootstrap"]
or require("bootstrap.Bootstrap")
local Initer={}
lang=lang or function(a)
return a
end
local function getHost()
return"61.28.240.20"
end
local function getPid()
return 40987
end
local writablePathHelper={}
Initer.writablePathHelper=writablePathHelper
function writablePathHelper.removeDir(a)
local b,c=Bootstrap.isProtectedResourceDir(a)
if b then
Bootstrap.safeLog(
"warn",
"Blocked removeDir on protected path '%s' (reason: %s)",
tostring(a),
tostring(c)
)
return false
end
if type(GameUtil)~="table"and type(GameUtil)~="userdata"then
Bootstrap.safeLog("warn","Skipping removeDir('%s'): GameUtil unavailable",tostring(a))
return false
end
if not GameUtil:isDir(a)then
GameUtil:unlink(a)
return true
end
local d=GameUtil:readdir(a)
if type(d)=="table"then
for e=1,#d do
local f=tostring(d[e])
if f~=""and f~="."and f~=".."then
writablePathHelper.removeDir(Bootstrap.joinPath(a,f))
end
end
elseif d~=nil and type(d.count)=="function"then
for g=0,d:count()-1 do
local h=d:objectAtIndex(g)
local i=nil
if type(h)=="string"then
i=h
elseif type(tolua)=="table"and type(tolua.cast)=="function"then
local j=tolua.cast(h,"CCString")
i=j and j:getCString()or nil
elseif h~=nil and type(h.getCString)=="function"then
i=h:getCString()
end
if type(i)=="string"and i~=""and i~="."and i~=".."then
writablePathHelper.removeDir(Bootstrap.joinPath(a,i))
end
end
end
GameUtil:rmdir(a)
return true
end
writablePathHelper.splitBy=Bootstrap.splitBy
writablePathHelper.compareVersion=Bootstrap.compareVersion
function writablePathHelper.checkWritablePath()
local a=Bootstrap.isProtectedResourceDir(g.resourcePath)
if a then
g.resVer=nil
return false
end
local b=Bootstrap.joinPath(g.resourcePath,"scripts/version.lua")
local c,d=Bootstrap.safeLoadLuaTableFile(b)
if not c then
g.resVer=nil
if d and d~="not_found"then
Bootstrap.safeLog("warn","Ignoring unreadable hot-update version.lua (%s)",tostring(d))
end
return false
end
g.resVer=c
local e=type(g.pkgVer)=="table"and g.pkgVer.script or nil
local f=c.script
local h=writablePathHelper.compareVersion(e,f)
if h~=nil and h>=0 then
if writablePathHelper.removeDir(g.resourcePath)then
g.resVer=nil
local i=CCFileUtils and CCFileUtils:sharedFileUtils()or nil
if i and type(i.purgeCachedEntries)=="function"then
i:purgeCachedEntries()
end
Bootstrap.setupSearchPaths({force=true})
return true
end
end
return false
end
function Initer.stage0_runtimeShimAndPaths()
g.bootStage="Stage 0: Runtime Shim & Paths"
Bootstrap.preloadCompatAxmolRuntime()
local a=Bootstrap.isDesktopPlatform()
if g.isRefresh==nil then
g.isRefresh=not a
elseif a then
g.isRefresh=false
end
Bootstrap.setupSearchPaths()
g.vntest=false
g.is_run_developing_code=false
g.isDebug=false
g.isControl=false
g.isSDK=true
g.openTest=true
g.WebErr=true
g.isQASimulation=false
if a then
g.isDebug=false
end
g.debugPid=getPid()
g.debugHost=getHost()
writablePathHelper.checkWritablePath()
end
function Initer.stage1_baseConfigAndLogger()
g.bootStage="Stage 1: Base Config & Logger"
g.config=require("config.Config")
require("config.FunctionConfig")
Logger=require("lib.Logger")
require("lib.AudioEngine")
require("observer.Notifier")
cjson=require("cjson")
amf3=require("amf3")
require("config.GameConfig")
end
initBase=Initer.stage1_baseConfigAndLogger
local function setLocale()
local a=(type(g.config)=="table"and type(g.config.locale)=="string"and g.config.locale~="")
and g.config.locale
or"vn"
local b=package.loaded["bootstrap.LazyBootAccelerator"]
or package.loaded["bootstrap/LazyBootAccelerator"]
or require("bootstrap.LazyBootAccelerator")
g.locale=b.loadLocale(a)
lang=function(a)
if type(g.locale)=="table"and type(g.locale.get)=="function"then
return g.locale.get(a)or a
end
return a
end
end
function Initer.stage2_coreOopAndLocale()
g.bootStage="Stage 2: Core OOP & Locale"
require("lib.Class")
setLocale()
end
function Initer.stage3_registries()
g.bootStage="Stage 3: System/Const/Util/Data/Manager/UI Registries"
require("config.SystemConfig")
require("config.ConstConfig")
require("config.UtilConfig")
require("config.DataConfig")
require("config.ManagerConfig")
require("config.UIConfig")
require("config.PlatformConfig")
g.stat=require("stat.Stat")
local okUiAt,uiAt=pcall(require,"core.ui_autotest")
if okUiAt and type(uiAt)=="table"then
g.uiAutoTest=uiAt
local envTbl=rawget(_G,"__KESTREL_BOOTSTRAP__")and _G.__KESTREL_BOOTSTRAP__.env or nil
local dtPort=(type(envTbl)=="table"and(envTbl.KESTREL_DEVTOOLS_PORT or envTbl.GCLIENT_DEVTOOLS_PORT or envTbl.KESTREL_UI_AUTOTEST))or os.getenv("KESTREL_DEVTOOLS_PORT")or os.getenv("GCLIENT_DEVTOOLS_PORT")or os.getenv("KESTREL_UI_AUTOTEST")
if dtPort and tostring(dtPort)~=""then uiAt.installHooks()end
end
end
function Initer.stage4_loginAndVersionHandshake()
g.bootStage="Stage 4: Login & Version Handshake"
if type(g.pkgVer)~="table"then
g.pkgVer=require("version")
end
if type(g.resVer)=="table"and type(g.pkgVer)=="table"then
writablePathHelper.compareVersion(g.pkgVer.script,g.resVer.script)
end
g.activeVer=g.resVer or g.pkgVer
g.loginProxy=require("game.modules.login.LoginProxy"):ins()
g.loginProxy:prepareLogin()
end
function Initer.run()
Initer.stage0_runtimeShimAndPaths()
Initer.stage1_baseConfigAndLogger()
Initer.stage2_coreOopAndLocale()
Initer.stage3_registries()
Initer.stage4_loginAndVersionHandshake()
g.bootStage="Ready"
end
run=Initer.run
return Initer
