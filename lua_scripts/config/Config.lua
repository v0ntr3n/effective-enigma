local function loadBootstrapConfig()
local a=rawget(_G,"__KESTREL_BOOTSTRAP_CONFIG__")
if type(a)=="table"then
return a
end
local b={
"bootstrap.BootstrapConfig",
"scripts.bootstrap.BootstrapConfig",
"config.BootstrapConfig",
}
for c=1,#b do
local d,e=pcall(require,b[c])
if d and type(e)=="table"then
return e
end
end
return nil
end
local _bootstrap=loadBootstrapConfig()
module(...,package.seeall)
g=rawget(_G,"g")or{}
_G.g=g
g_protect=rawget(_G,"g_protect")or{}
_G.g_protect=g_protect
bootstrap=_bootstrap
if _bootstrap then
g.bootstrap=_bootstrap
g.bootstrapConfig=_bootstrap
if _bootstrap.skipHotUpdate then
g.isRefresh=false
end
if _bootstrap.gameHost then
g.debugHost=_bootstrap.gameHost
end
if _bootstrap.pid then
g.debugPid=_bootstrap.pid
if _bootstrap.preseedLuaPid then
g.pid=g.pid or _bootstrap.pid
g_protect.pid=g_protect.pid or _bootstrap.pid
end
end
if _bootstrap.token and _bootstrap.preseedLuaPid then
g.token=g.token or _bootstrap.token
g_protect.token=g_protect.token or _bootstrap.token
end
end
locale=(_bootstrap and _bootstrap.locale)or"zh_CN"
if not rawget(_G,"IS_SERVER")and rawget(_G,"GameUtil")and type(GameUtil.setTimeZone)=="function"then
GameUtil:setTimeZone("GMT-7")
end
max_desigh_h=768
max_design_h=max_desigh_h
design_w=1136
design_h=640
local function makeSize(a,b)
local c=rawget(_G,"CCSize")
if type(c)=="function"then
return c(a,b)
end
return{width=a,height=b}
end
local eglView=nil
if not rawget(_G,"IS_SERVER")and rawget(_G,"CCEGLView")and type(CCEGLView.sharedOpenGLView)=="function"then
eglView=CCEGLView:sharedOpenGLView()
end
if eglView then
eglView:setDesignResolutionSize(design_w,design_h,kResolutionFixedWidth)
screenSize=eglView:getFrameSize()
designSize=eglView:getDesignResolutionSize()
else
screenSize=makeSize(design_w,design_h)
designSize=makeSize(design_w,design_h)
end
if g_protect.config_logicSSize then
logicSSize=g_protect.config_logicSSize
else
logicSSize=makeSize(designSize.width,designSize.height)
g_protect.config_logicSSize=logicSSize
end
if designSize.height>max_desigh_h then
if eglView then
eglView:setDesignResolutionSize(design_w,max_desigh_h,kResolutionShowAll)
designSize=eglView:getDesignResolutionSize()
else
designSize=makeSize(design_w,max_desigh_h)
end
elseif designSize.height<design_h then
if eglView then
eglView:setDesignResolutionSize(design_w,design_h,kResolutionShowAll)
designSize=eglView:getDesignResolutionSize()
else
designSize=makeSize(designSize.width,design_h)
end
end
if g.isDebug then
end
if not rawget(_G,"IS_SERVER")and rawget(_G,"CCDirector")and type(CCDirector.sharedDirector)=="function"then
visibleSize=CCDirector:sharedDirector():getVisibleSize()
else
visibleSize=makeSize(designSize.width,designSize.height)
end
fixSize=makeSize(design_w,design_h)
zipSavePath=(g.writablePath or"").."dltmp/"
groupName=(_bootstrap and _bootstrap.groupName)or"sgchuanqi"
groupBase=(_bootstrap and _bootstrap.groupBase)or"500"
os=(_bootstrap and _bootstrap.os)or"ios"
platform=(_bootstrap and _bootstrap.pl)or"appstore_test"
TargetIOS="ios"
TargetAndroid="android"
currentOS=nil
nativeOS=(_bootstrap and _bootstrap.nativeOS)or nil
isDesktop=(_bootstrap and _bootstrap.isDesktop)or false
local targetPlatform=nil
if not rawget(_G,"IS_SERVER")and rawget(_G,"CCApplication")and type(CCApplication.sharedApplication)=="function"then
targetPlatform=CCApplication:sharedApplication():getTargetPlatform()
end
if targetPlatform~=nil then
if(kTargetIphone~=nil and targetPlatform==kTargetIphone)
or(kTargetIpad~=nil and targetPlatform==kTargetIpad)
or(kTargetMacOS~=nil and targetPlatform==kTargetMacOS)then
currentOS=TargetIOS
elseif kTargetAndroid~=nil and targetPlatform==kTargetAndroid then
currentOS=TargetAndroid
else
isDesktop=true
if _bootstrap and _bootstrap.os==TargetIOS then
currentOS=TargetIOS
else
currentOS=TargetAndroid
end
end
else
currentOS=(_bootstrap and _bootstrap.currentOS)or TargetAndroid
end
startSecondPerDay=0
function resetAdaptation()
if not eglView then
return
end
local a=screenSize.width/designSize.width
local b=screenSize.height/designSize.height
local c=nil
if a>b then
c=makeSize(designSize.width,screenSize.height/a)
else
c=makeSize(screenSize.width/b,designSize.height)
end
eglView:setDesignResolutionSize(c.width,c.height,kResolutionShowAll)
end
local function getUserDefault()
if rawget(_G,"IS_SERVER")then
return nil
end
local a=rawget(_G,"CCUserDefault")
if a and type(a.sharedUserDefault)=="function"then
return a:sharedUserDefault()
end
return nil
end
function packageVersion()
local a=getUserDefault()
local b=a and a:getStringForKey("PACKAGE_VERSION")or nil
if b==nil or b==""then
return(g.pkgVer and g.pkgVer.package)or"1.0.0"
end
return b
end
function scriptVersion()
local a=getUserDefault()
local b=a and a:getStringForKey("SCRIPT_VERSION")or nil
if b==nil or b==""then
return(g.pkgVer and g.pkgVer.script)or"1.0.0"
end
return b
end
function saveScriptVersion(a,b)
if b==nil and type(a)=="string"then
b=a
end
if type(b)=="string"and string.match(b,"^%d+%.%d+%.%d+$")then
local c=getUserDefault()
if not c then
return false
end
c:setStringForKey("SCRIPT_VERSION",b)
if type(c.flush)=="function"then
c:flush()
end
return true
end
return false
end
