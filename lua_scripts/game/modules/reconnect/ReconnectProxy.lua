module(...,seeall("core.BaseProxy"),package.seeall)
_ins=nil
function ins(a)
_ins=_ins or a:new()
return _ins
end
count=nil
is_restartGame=nil
is_connecting=nil
function start(a,b)
if(g.openTest==false)then
g.tipsManager:showTextTips(lang("translate_397")..b)
end
a.is_connecting=true
a.count=0
a:login()
end
function showReconnectPanel(a,b,c)
g.loadingManager:hideReconnectLoading()
local d=require(g.panelNameConst.reconnectPanel):new()
d:setCode(b or"00")
if(c)then
d:setDes(c)
end
d:setTouchPriority(-99999)
g.layerManager.loadingLayer:addChild(d)
end
function checkVersion(a,b)
if g.isRefresh and g.isSDK and(not g.SDKUtil.getAppleReviewState())then
local c=function(a)
if a.errornu=="0"then
local c=g.platformUtil:parseVersionData(a)
if(c==g.platformUtil.Code_Update_None)then
b(false)
return
end
end
b(true)
end
g.SDKUtil.getVersionInfo(c,g.scrVersion,g.pkgVersion)
else
b(false)
end
end
function login(a)
if(a.is_restartGame)then return end
if(g.loginProxy._is_otherDeviceLogin)then
if g.isSDK then
g.SDKUtil.logout()
else
a:showReconnectPanel(01,lang("translate_398"))
end
return
end
if(a.timeId)then
g.timerManager:removeTimer(a.timeId)
a.timeId=nil
end
if(a.count>=1)then
a:showReconnectPanel(02)
return
end
a.count=a.count+1
local b=g.network:connect(g.server.host,g.server.port)
if(b)then
local c=function(b)
if(b==true)then
a:showReconnectPanel(03,lang("translate_399"))
return
end
g.network.mToken="0"
a:tryGetLoginHash()
end
a:checkVersion(c)
else
a.timeId=g.timerManager:addTimer(1,function()a:login()end,nil,1,nil,nil,1)
end
end
function tryGetLoginHash(a)
local b=function()
a:loginPid()
end
local c=function()
a:showReconnectPanel(05,lang("translate_400"))
end
g.loginProxy:getLoginHash(b,c)
end
function loginPid(a)
local b=function(b,c)a:onLoginPid(b,c)end
g.network:sendMsg(g.netConst.CS_USER_LOGIN,b,{g.loginHash,g.SDKUtil.getUUID(),g.scrVersion},true)
end
function onLoginPid(a)
a:getUserBeforLogin()
end
function getUserBeforLogin(a)
local b=function(b,c)a:onGetUserBeforLogin(b,c)end
g.network:sendMsg(g.netConst.CS_GET_USER_BEFRO_LOGIN,b,nil,true)
end
function onGetUserBeforLogin(a,b,c)
if(b.uid)then
a:loginUid(b.uid)
else
a:onLoginUid()
end
end
function loginUid(a,b)
local c=function(b,c)a:onLoginUid(b,c)end
g.network:sendMsg(g.netConst.CS_USER_USERLOGIN,c,{b},true)
end
function onLoginUid(a,b,c)
g.loadingManager:hideSwitchLoading()
g.loadingManager:hideDataLoading()
a:onLoginOk()
sendNotification(g.noteConst.NETWORK_RECONNECT)
end
function onLoginOk(a)
a.is_connecting=nil
g.network:sendUnusedMsg()
g.loadingManager:hideReconnectLoading()
a.count=0
end
function isBanSendMsg(a,b)
if(a.is_connecting==nil)then
return false
end
if(b==g.netConst.CS_USER_LOGIN)then
return false
end
if(b==g.netConst.CS_GET_USER_BEFRO_LOGIN)then
return false
end
if(b==g.netConst.CS_USER_USERLOGIN)then
return false
end
return true
end
