module(...,seeall("core.BaseProxy"),package.seeall)_ins=nil
function ins(self)_ins=_ins or self:new()return _ins end
count=0
is_restartGame=nil
is_connecting=false

local function _clearTimerField(self,field)
local tid=self[field]
if tid~=nil then
self[field]=nil
if g and g.timerManager and type(g.timerManager.removeTimer)=="function"then
pcall(g.timerManager.removeTimer,g.timerManager,tid)
end
end
end

local function _clearAllTimers(self)
_clearTimerField(self,"timeId")
_clearTimerField(self,"_tmEnterTimeoutId")
_clearTimerField(self,"_handshakeWatchdogId")
end

local function _getMainNetConst()
local ok,tmCtx=pcall(require,"core.TMContext")
if ok and type(tmCtx)=="table"and type(tmCtx.getMain)=="function"then
local mc=tmCtx.getMain("netConst")
if type(mc)=="table"then return mc end
end
local gTbl=rawget(_G,"g")
return type(gTbl)=="table"and gTbl.netConst or nil
end

local function _isTMModeActive()
if rawget(_G,"IS_IN_TM")==true then return true end
local gTbl=rawget(_G,"g")
if type(gTbl)=="table"and rawget(gTbl,"isTM")==true then return true end
local ok,tmCtx=pcall(require,"core.TMContext")
if ok and type(tmCtx)=="table"and type(tmCtx.isActive)=="function"then
local okAct,act=pcall(tmCtx.isActive)
if okAct and act==true then return true end
end
if type(gTbl)=="table"and gTbl.moduleManager then
local curScene=nil
if type(gTbl.moduleManager.getCurrentSceneName)=="function"then
local okSc,sc=pcall(gTbl.moduleManager.getCurrentSceneName,gTbl.moduleManager)
if okSc and type(sc)=="string"then curScene=sc end
end
if not curScene and type(gTbl.moduleManager.moduleManagerController)=="table"then
local sm=gTbl.moduleManager.moduleManagerController.sceneManager
if type(sm)=="table"and type(sm.currentSceneName)=="string"then curScene=sm.currentSceneName end
end
if type(curScene)=="string"and(string.find(curScene,"MainScene_TM",1,true)or string.find(curScene,"game_TM",1,true))then
return true
end
end
return false
end

function start(self,des)
if self.is_restartGame then
self.is_connecting=false
_clearAllTimers(self)
return
end
local nativePhase=rawget(_G,"__KESTREL_CONN_RECONNECT_PHASE__")
if type(nativePhase)=="function"then
local okP,phase=pcall(nativePhase)
if okP and type(phase)=="number"and phase>0 then
if g and g.loadingManager and type(g.loadingManager.showReconnectLoading)=="function"then
pcall(g.loadingManager.showReconnectLoading,g.loadingManager)
end
return
end
end
if g and g.openTest==false and g.tipsManager and type(g.tipsManager.showTextTips)=="function"then
pcall(function()g.tipsManager:showTextTips(lang("translate_397")..tostring(des or""))end)
end
if self.is_connecting==true then
return
end
_clearAllTimers(self)
self.is_connecting=true
self.count=0
local ok,err=pcall(function()self:login()end)
if not ok then
self.is_connecting=false
if Logger and type(Logger.showWarning)=="function"then
pcall(Logger.showWarning,"ReconnectProxy:start error: "..tostring(err))
end
end
end

function showReconnectPanel(self,code,des)
self.is_connecting=false
_clearAllTimers(self)
if g and g.loadingManager and type(g.loadingManager.hideReconnectLoading)=="function"then
pcall(g.loadingManager.hideReconnectLoading,g.loadingManager)
end
if not(g and g.panelNameConst and g.panelNameConst.reconnectPanel and g.layerManager and g.layerManager.loadingLayer)then
return
end
local okPanel,panelCls=pcall(require,g.panelNameConst.reconnectPanel)
if not okPanel or type(panelCls)~="table"or type(panelCls.new)~="function"then
return
end
local okInst,panel=pcall(panelCls.new,panelCls)
if not okInst or not panel then
return
end
pcall(function()
panel:setCode(code or"00")
if des then panel:setDes(des)end
panel:setTouchPriority(-99999)
g.layerManager.loadingLayer:addChild(panel)
end)
end

function checkVersion(self,callback_finish)
if g and g.isRefresh and g.isSDK and g.SDKUtil and(not g.SDKUtil.getAppleReviewState())then
local cb=function(jsonInfo)
if type(jsonInfo)=="table"and tostring(jsonInfo.errornu)=="0"then
local statusCode=g.platformUtil:parseVersionData(jsonInfo)
if statusCode==g.platformUtil.Code_Update_None then
callback_finish(false)
return
end
end
callback_finish(true)
end
local okCall=pcall(g.SDKUtil.getVersionInfo,cb,g.scrVersion,g.pkgVersion)
if not okCall then callback_finish(false)end
else
callback_finish(false)
end
end

function login(self)
if self.is_restartGame then
self.is_connecting=false
_clearAllTimers(self)
return
end
if g and g.loginProxy and g.loginProxy._is_otherDeviceLogin then
self.is_connecting=false
_clearAllTimers(self)
if g.isSDK and g.SDKUtil and type(g.SDKUtil.logout)=="function"then
g.SDKUtil.logout()
else
self:showReconnectPanel("01",type(lang)=="function"and lang("translate_398")or nil)
end
return
end
_clearTimerField(self,"timeId")
self.count=tonumber(self.count)or 0
if self.count>=1 then
self:showReconnectPanel("02")
return
end
self.count=self.count+1
local cb=function(result)
if self.is_restartGame then
self.is_connecting=false
_clearAllTimers(self)
return
end
if result==true then
self:showReconnectPanel("03",type(lang)=="function"and lang("translate_399")or nil)
return
end
self:tryGetLoginHash()
end
local okVer=pcall(self.checkVersion,self,cb)
if not okVer then
self:showReconnectPanel("03")
end
end

local function _armHandshakeWatchdog(self)
_clearTimerField(self,"_handshakeWatchdogId")
if g and g.timerManager and type(g.timerManager.addTimer)=="function"then
local okT,tid=pcall(g.timerManager.addTimer,g.timerManager,15,function()
self._handshakeWatchdogId=nil
if self.is_connecting then
self:showReconnectPanel("06")
end
end,nil,1,nil,nil,1)
if okT then self._handshakeWatchdogId=tid end
end
end

function tryGetLoginHash(self)
local onGetHashOk=function()
if self.is_restartGame then
self.is_connecting=false
_clearAllTimers(self)
return
end
local host=(g.loginHash and g.loginHash.host)or(g.server and g.server.host)or"127.0.0.1"
local port=tonumber(g.loginHash and g.loginHash.port)or tonumber(g.server and g.server.port)or 8160
if type(g.server)=="table"then g.server.host=host;g.server.port=port end
local okCall,okConn=pcall(function()return g.network:connect(host,port)end)
if okCall and okConn then
g.network.mToken="0"
_armHandshakeWatchdog(self)
self:loginPid()
else
if g and g.timerManager and type(g.timerManager.addTimer)=="function"then
local okTimer,tid=pcall(g.timerManager.addTimer,g.timerManager,1,function()
self.timeId=nil
self:login()
end,nil,1,nil,nil,1)
if okTimer and tid~=nil then
self.timeId=tid
else
self:showReconnectPanel("04")
end
else
self:showReconnectPanel("04")
end
end
end
local onGetHashError=function()
self:showReconnectPanel("05",type(lang)=="function"and lang("translate_400")or nil)
end
if not(g and g.loginProxy and type(g.loginProxy.getLoginHash)=="function")then
self:showReconnectPanel("05")
return
end
local okHash=pcall(g.loginProxy.getLoginHash,g.loginProxy,onGetHashOk,onGetHashError)
if not okHash then
self:showReconnectPanel("05")
end
end

function loginPid(self)
local mainNC=_getMainNetConst()
local method=(mainNC and mainNC.CS_USER_LOGIN)or"user.login"
local callBackFun=function(ret,args)self:onLoginPid(ret,args)end
local sentKey=g.network:sendMsg(method,callBackFun,{g.loginHash,g.SDKUtil and g.SDKUtil.getUUID and g.SDKUtil.getUUID()or"",g.scrVersion},true)
if not sentKey then
self:showReconnectPanel("06")
end
end

function onLoginPid(self)
self:getUserBeforLogin()
end

function getUserBeforLogin(self)
local mainNC=_getMainNetConst()
local method=(mainNC and mainNC.CS_GET_USER_BEFRO_LOGIN)or"user.getUserBeforLogin"
local callBackFun=function(ret,args)self:onGetUserBeforLogin(ret,args)end
local sentKey=g.network:sendMsg(method,callBackFun,nil,true)
if not sentKey then
self:showReconnectPanel("06")
end
end

function onGetUserBeforLogin(self,ret,args)
if type(ret)=="table"and ret.uid then
self:loginUid(ret.uid)
else
self:onLoginUid()
end
end

function loginUid(self,uid)
local mainNC=_getMainNetConst()
local method=(mainNC and mainNC.CS_USER_USERLOGIN)or"user.userLogin"
local callBackFun=function(ret,args)self:onLoginUid(ret,args)end
local sentKey=g.network:sendMsg(method,callBackFun,{uid},true)
if not sentKey then
self:showReconnectPanel("06")
end
end

function onLoginUid(self,ret,args)
_clearTimerField(self,"_handshakeWatchdogId")
_clearTimerField(self,"_tmEnterTimeoutId")
if type(ret)=="string"and(ret=="fail"or string.find(ret,"ban",1,true))then
self:showReconnectPanel("07",ret)
return
end
local function finishLoginUid()
if g and g.loadingManager then
if type(g.loadingManager.hideSwitchLoading)=="function"then
pcall(g.loadingManager.hideSwitchLoading,g.loadingManager)
end
if type(g.loadingManager.hideDataLoading)=="function"then
pcall(g.loadingManager.hideDataLoading,g.loadingManager)
end
end
self:onLoginOk()
if _isTMModeActive()then
local tmMainData=g and g.mainData_TM
local bagData=tmMainData and tmMainData.bagData
if type(bagData)=="table"and bagData.isok==false and g and g.bindableDataChecker and type(g.bindableDataChecker.checkDataAvialable)=="function"then
pcall(g.bindableDataChecker.checkDataAvialable,g.bindableDataChecker,function()end,{bagData})
end
end
if type(sendNotification)=="function"and g and g.noteConst and g.noteConst.NETWORK_RECONNECT~=nil then
sendNotification(g.noteConst.NETWORK_RECONNECT)
end
end
if _isTMModeActive()and g and g.network and g.network.mConn~=nil then
local completed=false
local function finishOnce()
if completed then return end
completed=true
_clearTimerField(self,"_tmEnterTimeoutId")
finishLoginUid()
end
if g.timerManager and type(g.timerManager.addTimer)=="function"then
local okTimer,tid=pcall(g.timerManager.addTimer,g.timerManager,5,finishOnce,nil,1,nil,nil,1)
if okTimer then self._tmEnterTimeoutId=tid end
end
local enterMethod=(g.netConst_TM and g.netConst_TM.CS_USER_ENTER)or"tmUser.enter"
local sentCb=g.network:sendMsg(enterMethod,function(enterRet)
if type(enterRet)=="table"and enterRet.ret~="err"and enterRet.ret~="error"
and enterRet.ret~="no_user"and enterRet.ret~="not_open"and enterRet.ret~="isok"then
local tmUserdata=g and g.mainData_TM and g.mainData_TM.userdata
if type(tmUserdata)=="table"and type(tmUserdata.parseData)=="function"then
pcall(tmUserdata.parseData,tmUserdata,enterRet)
tmUserdata.isok=true
end
end
finishOnce()
end,nil,true)
if not sentCb then finishOnce()end
return
end
finishLoginUid()
end

function onLoginOk(self)
self.is_connecting=false
_clearAllTimers(self)
self.count=0
if g and g.loadingManager and type(g.loadingManager.hideReconnectLoading)=="function"then
pcall(g.loadingManager.hideReconnectLoading,g.loadingManager)
end
if g and g.network and type(g.network.sendUnusedMsg)=="function"then
g.network:sendUnusedMsg()
end
if g and type(g.network_TM)=="table"and g.network_TM~=g.network and type(g.network_TM.sendUnusedMsg)=="function"then
g.network_TM:sendUnusedMsg()
end
end

function isBanSendMsg(self,method)
if not self.is_connecting then return false end
local mainNC=_getMainNetConst()
local curNC=g and g.netConst or nil
local tmNC=g and g.netConst_TM or nil
if method==((mainNC and mainNC.CS_USER_LOGIN)or"user.login")or method=="user.login"or method=="tmUser.login"or(curNC and method==curNC.CS_USER_LOGIN)then
return false
end
if method==((mainNC and mainNC.CS_GET_USER_BEFRO_LOGIN)or"user.getUserBeforLogin")or method=="user.getUserBeforLogin"or method=="tmUser.getUserBeforLogin"or(curNC and method==curNC.CS_GET_USER_BEFRO_LOGIN)then
return false
end
if method==((mainNC and mainNC.CS_USER_USERLOGIN)or"user.userLogin")or method=="user.userLogin"or method=="tmUser.userLogin"or(curNC and method==curNC.CS_USER_USERLOGIN)then
return false
end
if method==((tmNC and tmNC.CS_USER_ENTER)or"tmUser.enter")or method=="tmUser.enter"then
return false
end
return true
end
