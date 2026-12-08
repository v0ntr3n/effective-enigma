module(...,seeall("core.BaseProxy"),package.seeall)_ins=nil
function ins(self)_ins=_ins or self:new()return _ins end count=nil is_restartGame=nil is_connecting=nil
function start(self,des)if(g.openTest==false)then g.tipsManager:showTextTips(lang("translate_397")..des)
end self.is_connecting=true self.count=0 self:login()end
function showReconnectPanel(self,code,des)g.loadingManager:hideReconnectLoading()local panel=require(g.panelNameConst.reconnectPanel):new()
panel:setCode(code or"00")if(des)then panel:setDes(des)end panel:setTouchPriority(-99999)g.layerManager.loadingLayer:addChild(panel)
end function checkVersion(self,callback_finish)if g.isRefresh and g.isSDK and(not g.SDKUtil.getAppleReviewState())then
local cb=function(jsonInfo)if jsonInfo.errornu=="0"then local statusCode=g.platformUtil:parseVersionData(jsonInfo)
if(statusCode==g.platformUtil.Code_Update_None)then callback_finish(false)return end end callback_finish(true)
end g.SDKUtil.getVersionInfo(cb,g.scrVersion,g.pkgVersion)else callback_finish(false)end end
function login(self)if(self.is_restartGame)then return end if(g.loginProxy._is_otherDeviceLogin)then if g.isSDK then
g.SDKUtil.logout()else self:showReconnectPanel(01,lang("translate_398"))end return end if(self.timeId)then
g.timerManager:removeTimer(self.timeId)self.timeId=nil end if(self.count>=1)then self:showReconnectPanel(02)
return end self.count=self.count+1 local cb=function(result)if(result==true)then self:showReconnectPanel(03,lang("translate_399"))return end
self:tryGetLoginHash()end self:checkVersion(cb)end
function tryGetLoginHash(self)local onGetHashOk=function()
local host=(g.loginHash and g.loginHash.host)or(g.server and g.server.host)or"127.0.0.1"
local port=tonumber(g.loginHash and g.loginHash.port)or tonumber(g.server and g.server.port)or 8160
if type(g.server)=="table"then g.server.host=host;g.server.port=port end
local okConn=g.network:connect(host,port)
if okConn then g.network.mToken="0";self:loginPid()else self.timeId=g.timerManager:addTimer(1,function()self:login()end,nil,1,nil,nil,1)end
end local onGetHashError=function()self:showReconnectPanel(05,lang("translate_400"))end g.loginProxy:getLoginHash(onGetHashOk,onGetHashError)
end local function _getMainNetConst()local ok,tmCtx=pcall(require,"core.TMContext")if ok and type(tmCtx)=="table"and type(tmCtx.getMain)=="function"then
local mc=tmCtx.getMain("netConst")if type(mc)=="table"then return mc end end local gTbl=rawget(_G,"g")
return type(gTbl)=="table"and gTbl.netConst or nil end local function _isTMModeActive()local ok,tmCtx=pcall(require,"core.TMContext")
if ok and type(tmCtx)=="table"and type(tmCtx.isActive)=="function"then return tmCtx.isActive()==true end
local gTbl=rawget(_G,"g")return(type(gTbl)=="table"and gTbl.isTM==true)or rawget(_G,"IS_IN_TM")==true end
function loginPid(self)local mainNC=_getMainNetConst()local method=(mainNC and mainNC.CS_USER_LOGIN)or"user.login"
local callBackFun=function(ret,args)self:onLoginPid(ret,args)end g.network:sendMsg(method,callBackFun,{g.loginHash,g.SDKUtil.getUUID(),g.scrVersion},true)
end function onLoginPid(self)self:getUserBeforLogin()end
function getUserBeforLogin(self)local mainNC=_getMainNetConst()local method=(mainNC and mainNC.CS_GET_USER_BEFRO_LOGIN)or"user.getUserBeforLogin"
local callBackFun=function(ret,args)self:onGetUserBeforLogin(ret,args)end g.network:sendMsg(method,callBackFun,nil,true)
end function onGetUserBeforLogin(self,ret,args)if(type(ret)=="table"and ret.uid)then self:loginUid(ret.uid)
else self:onLoginUid()end end
function loginUid(self,uid)local mainNC=_getMainNetConst()local method=(mainNC and mainNC.CS_USER_USERLOGIN)or"user.userLogin"
local callBackFun=function(ret,args)self:onLoginUid(ret,args)end g.network:sendMsg(method,callBackFun,{uid},true)
end function onLoginUid(self,ret,args)if self._tmEnterTimeoutId and g and g.timerManager and type(g.timerManager.removeTimer)=="function"then
pcall(g.timerManager.removeTimer,g.timerManager,self._tmEnterTimeoutId)self._tmEnterTimeoutId=nil end
local function finishLoginUid()if g and g.loadingManager then if type(g.loadingManager.hideSwitchLoading)=="function"then
g.loadingManager:hideSwitchLoading()end if type(g.loadingManager.hideDataLoading)=="function"then g.loadingManager:hideDataLoading()
end end self:onLoginOk()if _isTMModeActive()then local tmMainData=g and g.mainData_TM local bagData=tmMainData and tmMainData.bagData
if type(bagData)=="table"and bagData.isok==false and g and g.bindableDataChecker and type(g.bindableDataChecker.checkDataAvialable)=="function"then
pcall(g.bindableDataChecker.checkDataAvialable,g.bindableDataChecker,function()end,{bagData})end end if type(sendNotification)=="function"and g and g.noteConst and g.noteConst.NETWORK_RECONNECT~=nil then
sendNotification(g.noteConst.NETWORK_RECONNECT)end end if _isTMModeActive()and g and g.network and g.network.mConn~=nil then
local completed=false local function finishOnce()if completed then return end completed=true if self._tmEnterTimeoutId and g and g.timerManager and type(g.timerManager.removeTimer)=="function"then
pcall(g.timerManager.removeTimer,g.timerManager,self._tmEnterTimeoutId)self._tmEnterTimeoutId=nil end
finishLoginUid()end if g.timerManager and type(g.timerManager.addTimer)=="function"then local okTimer,tid=pcall(g.timerManager.addTimer,g.timerManager,5,finishOnce,nil,1,nil,nil,1)
if okTimer then self._tmEnterTimeoutId=tid end end local enterMethod=(g.netConst_TM and g.netConst_TM.CS_USER_ENTER)or"tmUser.enter"
local sentCb=g.network:sendMsg(enterMethod,function(enterRet)if type(enterRet)=="table"and enterRet.ret~="err"and enterRet.ret~="error"
and enterRet.ret~="no_user"and enterRet.ret~="not_open"and enterRet.ret~="isok"then local tmUserdata=g and g.mainData_TM and g.mainData_TM.userdata
if type(tmUserdata)=="table"and type(tmUserdata.parseData)=="function"then pcall(tmUserdata.parseData,tmUserdata,enterRet)
tmUserdata.isok=true end end finishOnce()end,nil,true)if not sentCb then finishOnce()end return end
finishLoginUid()end function onLoginOk(self)self.is_connecting=nil g.network:sendUnusedMsg()g.loadingManager:hideReconnectLoading()
self.count=0 end function isBanSendMsg(self,method)if(self.is_connecting==nil)then return false end local mainNC=_getMainNetConst()
local curNC=g and g.netConst or nil local tmNC=g and g.netConst_TM or nil if(method==((mainNC and mainNC.CS_USER_LOGIN)or"user.login")or method=="user.login"or method=="tmUser.login"or(curNC and method==curNC.CS_USER_LOGIN))then
return false end if(method==((mainNC and mainNC.CS_GET_USER_BEFRO_LOGIN)or"user.getUserBeforLogin")or method=="user.getUserBeforLogin"or method=="tmUser.getUserBeforLogin"or(curNC and method==curNC.CS_GET_USER_BEFRO_LOGIN))then
return false end if(method==((mainNC and mainNC.CS_USER_USERLOGIN)or"user.userLogin")or method=="user.userLogin"or method=="tmUser.userLogin"or(curNC and method==curNC.CS_USER_USERLOGIN))then
return false end if(method==((tmNC and tmNC.CS_USER_ENTER)or"tmUser.enter")or method=="tmUser.enter")then
return false end return true end
