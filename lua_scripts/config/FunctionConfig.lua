local function loadBootstrapConfig()
local cached=rawget(_G,"__KESTREL_BOOTSTRAP_CONFIG__")
if type(cached)=="table"then
return cached
end
local candidates={
"bootstrap.BootstrapConfig",
"scripts.bootstrap.BootstrapConfig",
"config.BootstrapConfig",
}
for i=1,#candidates do
local ok,mod=pcall(require,candidates[i])
if ok and type(mod)=="table"then
return mod
end
end
return nil
end
local _bootstrap=loadBootstrapConfig()
if rawget(_G,"IS_SERVER")==nil then
_G.IS_SERVER=(_bootstrap and _bootstrap.isServer)or false
end
if rawget(_G,"IS_CLIENTTEST")==nil then
_G.IS_CLIENTTEST=false
end
local function raiseOrLogFatal(msg)
local text=tostring(msg or"fatal error")
if _G.IS_SERVER and not _G.IS_CLIENTTEST then
error("错误:"..text,2)
elseif rawget(_G,"Logger")and type(Logger.showFatal)=="function"then
Logger.showFatal(text)
else
error("错误:"..text,2)
end
end
seeall=function(classname)
return function(t)
require(classname):extend_table(t._NAME,t)
end
end
const=function(t)
local _t={}
setmetatable(t,{
__newindex=function(_,k,v)
if _t[k]~=nil then
raiseOrLogFatal("尝试给const类型的"..tostring(k).."赋值")
else
_t[k]=v
end
end,
__index=_t,
__const_store=_t,
})
if rawget(_G,"lang")~=nil then
t.lang=lang
end
end
clone=function(t,deep)
if t==nil then return nil end
if type(t)~="table"then return t end
if not deep then
local _t={}
for k,v in pairs(t)do
_t[k]=v
end
return _t
else
local judge_table={}
local function _copy(obj)
if type(obj)~="table"then
return obj
elseif judge_table[obj]then
return judge_table[obj]
end
local _nt={}
judge_table[obj]=_nt
for k,v in pairs(obj)do
_nt[_copy(k)]=_copy(v)
end
return setmetatable(_nt,getmetatable(obj))
end
return _copy(t)
end
end
function toarray(t)
local temp={}
if type(t)~="table"then return temp end
for k,v in pairs(t)do
local i=tonumber(k)
if i~=nil then
temp[i]=v
end
end
return temp
end
function totable(t)
local temp={}
if type(t)~="table"then return temp end
for k,v in pairs(t)do
temp[tostring(k)]=v
end
return temp
end
function ipairsByKey(t)
local keyArr={}
if type(t)=="table"then
for n in pairs(t)do
keyArr[#keyArr+1]=n
end
table.sort(keyArr)
end
local i=0
return function()
i=i+1
local k=keyArr[i]
if k==nil then
return nil,nil
end
return k,t[k]
end
end
function tryCatch(try,catch)
if type(try)~="function"then
return
end
local oldTrackback=rawget(_G,"__G__TRACKBACK__")
local oldTraceback=rawget(_G,"__G__TRACEBACK__")
local function handler(err)
if type(catch)=="function"then
pcall(catch,err)
end
if type(oldTrackback)=="function"then
oldTrackback(err)
elseif type(oldTraceback)=="function"then
oldTraceback(err)
end
return err
end
__G__TRACKBACK__=handler
__G__TRACEBACK__=handler
xpcall(try,handler)
__G__TRACKBACK__=oldTrackback
__G__TRACEBACK__=oldTraceback
end
function LuaAssert(judge,...)
if not judge then
local n=select("#",...)
local parts={}
for i=1,n do
parts[i]=tostring(select(i,...))
end
local str=table.concat(parts," ")
raiseOrLogFatal(str)
end
end
function clearAllCache()
if _G.IS_SERVER then return end
if rawget(_G,'Bootstrap')and Bootstrap.unregisterTrackedScriptObservers and Bootstrap.purgeAllCaches then
Bootstrap.unregisterTrackedScriptObservers()
Bootstrap.disposeStagesAndUI()
Bootstrap.purgeAllCaches()
return
end
if _G.IS_SERVER then
local dbLoaded=type(package)=="table"and package.loaded and package.loaded["game.dbReader.DbControllor"]
if type(dbLoaded)=="table"and type(dbLoaded.ins)=="function"then
local ok,ctrl=pcall(dbLoaded.ins,dbLoaded)
if ok and ctrl and type(ctrl.clearAllTb)=="function"then
ctrl:clearAllTb()
end
end
return
end
_G.IS_SERVER=false
_G.IS_CLIENTTEST=false
if rawget(_G,"CCDirector")and type(CCDirector.sharedDirector)=="function"then
local director=CCDirector:sharedDirector()
local runningScene=director and director:getRunningScene()or nil
if runningScene then
runningScene:removeAllChildrenWithCleanup(true)
runningScene:stopAllActions()
end
end
if rawget(_G,"CCTextureCache")and type(CCTextureCache.sharedTextureCache)=="function"then
CCTextureCache:sharedTextureCache():dumpCachedTextureInfo()
end
local gTbl=rawget(_G,"g")
if type(gTbl)=="table"then
if gTbl.assetManager then
gTbl.assetManager:unloadAllEffect()
gTbl.assetManager:removeAllSpriteFrame()
gTbl.assetManager:removeAllEffect()
end
if gTbl.spineSpriteManager then
gTbl.spineSpriteManager:clearSpineCache()
end
end
if rawget(_G,"CCAnimationCache")and type(CCAnimationCache.purgeSharedAnimationCache)=="function"then
CCAnimationCache:purgeSharedAnimationCache()
end
if rawget(_G,"CCArmatureDataManager")and type(CCArmatureDataManager.purge)=="function"then
CCArmatureDataManager:purge()
end
if rawget(_G,"CCSpriteFrameCache")and type(CCSpriteFrameCache.purgeSharedSpriteFrameCache)=="function"then
CCSpriteFrameCache:purgeSharedSpriteFrameCache()
end
if rawget(_G,"CCTextureCache")and type(CCTextureCache.sharedTextureCache)=="function"then
CCTextureCache:sharedTextureCache():removeAllTextures()
CCTextureCache:sharedTextureCache():dumpCachedTextureInfo()
end
local okDb,dbCtrlMod=pcall(require,"game.dbReader.DbControllor")
if okDb and dbCtrlMod and type(dbCtrlMod.ins)=="function"then
dbCtrlMod:ins():clearAllTb()
end
if rawget(_G,"CCNotificationCenter")and type(CCNotificationCenter.sharedNotificationCenter)=="function"then
CCNotificationCenter:sharedNotificationCenter():unregisterScriptObserver(nil,"my_event_goto_background")
end
end
reload=function()
if not _G.IS_SERVER and rawget(_G,'Bootstrap')and Bootstrap.reloadMain then
return Bootstrap.reloadMain()
end
if _G.IS_SERVER then
return
end
local clearByPackage=nil
clearByPackage=function(parent,pkg)
local pos=string.find(pkg,"%.")
if pos==nil and parent then
parent[pkg]=nil
else
return parent and clearByPackage(parent[string.sub(pkg,0,pos-1)],string.sub(pkg,pos+1))
end
end
local gTbl=rawget(_G,"g")
if type(gTbl)=="table"and type(gTbl.__loaded)=="table"then
for k,_ in pairs(gTbl.__loaded)do
package.loaded[k]=nil
clearByPackage(_G,k)
end
end
rawset(_G,"__KESTREL_BOOTSTRAP_CONFIG__",nil)
package.loaded["bootstrap.BootstrapConfig"]=nil
package.loaded["bootstrap/BootstrapConfig"]=nil
if rawget(_G,"CCFileUtils")and type(CCFileUtils.sharedFileUtils)=="function"then
local fileUtils=CCFileUtils:sharedFileUtils()
fileUtils:removeAllPaths()
fileUtils:addSearchPath("")
end
require("scripts/main")
end
restartGame=function(opts)
if _G.IS_SERVER then
return
end
if rawget(_G,'Bootstrap')and Bootstrap.scheduleRestart then
return Bootstrap.scheduleRestart(opts)
end
local proxy=require("game.modules.reconnect.ReconnectProxy")
proxy:ins().is_restartGame=true
g_protect=rawget(_G,"g_protect")or{}
_G.g_protect=g_protect
if type(g)=="table"then
g_protect.pid=g.pid
g_protect.recallOk=g.recallOk
g_protect.sdkLoginData=g.sdkLoginData
g_protect.token=g.token
end
local id=nil
local fun=function(...)
if rawget(_G,"AudioEngine")and type(AudioEngine.kill)=="function"then
AudioEngine.kill()
end
if type(g)=="table"and g.network then
g.network:close()
end
RoyalCityNetwork=require("game.modules.royalCity.RoyalCityNetwork")
RoyalCityNetwork:ins():close()
SuperMapNetwork=require("game.modules.superMap.SuperMapNetwork")
SuperMapNetwork:ins():close()
if type(g)=="table"then
if g.timerManager then g.timerManager:killTimer()end
if g.layerManager then g.layerManager:killStage()end
end
CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(id)
clearAllCache()
reload()
end
id=CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(fun,0,false)
end
string.gfind=string.gfind or string.gmatch
math.mod=math.mod or math.fmod
_G.__orig_CCMessageBox=_G.__orig_CCMessageBox or rawget(_G,"CCMessageBox")
local function isDesktopTarget()
if _bootstrap and _bootstrap.isDesktop then
return true
end
local appCls=rawget(_G,"CCApplication")
if appCls and type(appCls.sharedApplication)=="function"then
local ok,plat=pcall(function()return appCls:sharedApplication():getTargetPlatform()end)
if ok and plat~=nil then
if(kTargetWindows~=nil and plat==kTargetWindows)
or(kTargetLinux~=nil and plat==kTargetLinux)
or(kTargetMacOS~=nil and plat==kTargetMacOS)then
return true
end
end
end
return false
end
if _G.IS_SERVER then
CCMessageBox=function(msg,title)
print(string.format("[IS_SERVER CCMessageBox][%s] %s",tostring(title or"INFO"),tostring(msg or"")))
end
else
local keepDesktopBox=isDesktopTarget()
or(_bootstrap and(_bootstrap.preserveMessageBox or _bootstrap.isLocalMode))
if keepDesktopBox then
if type(_G.__orig_CCMessageBox)=="function"then
CCMessageBox=_G.__orig_CCMessageBox
elseif type(rawget(_G,"CCMessageBox"))~="function"then
CCMessageBox=function(msg,title)
print(string.format("[Desktop CCMessageBox][%s] %s",tostring(title or"ERROR"),tostring(msg or"")))
end
end
elseif type(rawget(_G,"g"))=="table"and g.openTest then
CCMessageBox=function(...)end
end
end
