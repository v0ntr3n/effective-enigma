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
local _cfgModule=g.config
local _targetIOS=(_cfgModule and _cfgModule.TargetIOS)or rawget(_G,"TargetIOS")or"ios"
local _detectedOS=(_cfgModule and _cfgModule.currentOS)or(_bootstrap and _bootstrap.currentOS)or"android"
local _gameCfgPl=(g.gameConfig and g.gameConfig.pl)or nil
local _mapiBase=(_bootstrap and _bootstrap.mapiUrl)or"http://127.0.0.1:8080"
local t_config={}
t_config.profile=(_bootstrap and _bootstrap.profile)or"local"
t_config.isLocalMode=(_bootstrap and _bootstrap.isLocalMode)or false
t_config.pl=(_bootstrap and _bootstrap.pl)or _gameCfgPl or"develop"
t_config.gn=(_bootstrap and _bootstrap.gn)or"vnsg2"
t_config.appKey=(_bootstrap and _bootstrap.appKey)or"2A0ce68806G8aJ58Mo6_vnsg2@OmZHv"
if _bootstrap and _bootstrap.os then
t_config.os=_bootstrap.os
elseif _detectedOS==_targetIOS then
t_config.os="ios"
else
t_config.os="android"
end
t_config.mapiUrl=_mapiBase
t_config.authUrl=(_bootstrap and _bootstrap.authUrl)or _mapiBase
t_config.serverListUrl=(_bootstrap and _bootstrap.serverListUrl)or(_mapiBase.."/phone/serverlist/")
t_config.loginUrl=(_bootstrap and _bootstrap.loginUrl)or(_mapiBase.."/phone/login")
t_config.loginRoleUrl=(_bootstrap and _bootstrap.loginRoleUrl)or(_mapiBase.."/phone/loginrole/")
t_config.getHashUrl=(_bootstrap and _bootstrap.getHashUrl)or(_mapiBase.."/phone/gethash/")
t_config.appleReviewUrl=(_bootstrap and _bootstrap.appleReviewUrl)or(_mapiBase.."/phone/applereview/")
t_config.noticeUrl=(_bootstrap and _bootstrap.noticeUrl)or(_mapiBase.."/phone/notice/")
t_config.superNoticeUrl=(_bootstrap and _bootstrap.superNoticeUrl)or(_mapiBase.."/phone/supernotice/")
t_config.pushUrl=(_bootstrap and _bootstrap.pushUrl)or(_mapiBase.."/push")
t_config.webHost=(_bootstrap and _bootstrap.webHost)or _mapiBase
t_config.actUrl=(_bootstrap and _bootstrap.actUrl)or(_mapiBase.."/act/research300?")
t_config.checkVersionUrl=(_bootstrap and _bootstrap.checkVersionUrl)or(_mapiBase.."/phone/getversion?")
t_config.customServiceQueUrlPat=(_bootstrap and _bootstrap.customServiceQueUrlPat)
or(_mapiBase.."/phone/question?serverID=%s&server_id=%d&content=%s&classID=%d&uid=%d&uname=%s&action=question")
t_config.customServiceAnsUrlPat=(_bootstrap and _bootstrap.customServiceAnsUrlPat)
or(_mapiBase.."/phone/question?serverID=%s&server_id=%d&uid=%d&action=answer")
t_config.gameHost=(_bootstrap and _bootstrap.gameHost)or"127.0.0.1"
t_config.gamePort=(_bootstrap and _bootstrap.gamePort)or 8160
t_config.defaultGroupId=(_bootstrap and _bootstrap.defaultGroupId)or"2900161"
t_config.httpConnTimeout=(_bootstrap and _bootstrap.httpConnTimeout)or 15
t_config.httpReadTimeout=(_bootstrap and _bootstrap.httpReadTimeout)or 30
t_config.downloadSpeed=(_bootstrap and _bootstrap.downloadSpeed)or 32
function t_config.getHost()
return t_config.mapiUrl.."/"
end
function t_config.buildUrl(a)
if _bootstrap and type(_bootstrap.buildMapiUrl)=="function"then
return _bootstrap:buildMapiUrl(a)
end
local b=tostring(a or"")
if b~=""and string.sub(b,1,1)~="/"then
b="/"..b
end
return t_config.mapiUrl..b
end
local _modEnv=rawget(getfenv(1),"_M")or getfenv(1)
for k,v in pairs(t_config)do
_modEnv[k]=v
end
g.platformConfig=t_config
