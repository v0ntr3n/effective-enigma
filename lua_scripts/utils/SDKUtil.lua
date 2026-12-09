module(...,package.seeall)
local BootstrapConfig=rawget(_G,"__KESTREL_BOOTSTRAP_CONFIG__")or rawget(_G,"BootstrapConfig")
if type(BootstrapConfig)~="table"then
local candidates={
"bootstrap.BootstrapConfig",
"config.BootstrapConfig",
"scripts.bootstrap.BootstrapConfig",
}
for i=1,#candidates do
local okBoot,mod=pcall(require,candidates[i])
if okBoot and type(mod)=="table"then
BootstrapConfig=mod
break
end
end
end
local function _installDesktopMobileBridgeShims()
local function a(a,b,c,d)
if b=="generateSaveFileName"then
return true,""
end
if type(d)=="string"then
if string.sub(d,-2)==")I"or string.sub(d,-2)==")F"then
return true,0
elseif string.sub(d,-2)==")Z"then
return true,false
elseif string.find(d,")Ljava/lang/String;",1,true)then
return true,""
end
end
return true,nil
end
local function b(a)
return type(a)=="number"and a or 0
end
local function c(a)
end
if rawget(_G,"CCLuaJavaBridge")==nil then
rawset(_G,"CCLuaJavaBridge",{
callStaticMethod=a,
retainLuaFunction=b,
retainLuaFunctionById=b,
releaseLuaFunction=c,
})
end
if rawget(_G,"luaj")==nil then
rawset(_G,"luaj",{
callStaticMethod=a,
})
end
if rawget(_G,"CCLuaObjcBridge")==nil then
rawset(_G,"CCLuaObjcBridge",{
callStaticMethod=a,
retainLuaFunctionById=b,
releaseLuaFunctionById=c,
})
end
if rawget(_G,"luaoc")==nil then
rawset(_G,"luaoc",{
callStaticMethod=a,
})
end
if rawget(_G,"NotificationManager")==nil then
rawset(_G,"NotificationManager",{
addLocalNotificationBy=function()end,
cancelLocalNotificationBy=function()end,
cancelAllLocalNotification=function()end,
})
end
end
_installDesktopMobileBridgeShims()
local _callbackMap={}
local _timerMap={}
local SDK=nil
local function _resolveSDK()
if SDK~=nil then
return SDK
end
local a=rawget(_G,"Platform")
if a~=nil then
if type(a)=="table"and type(a.getInstance)=="function"then
local b,c=pcall(a.getInstance,a)
if b and c~=nil then
SDK=c
end
elseif type(a)=="userdata"then
local d,e=pcall(function()return a:getInstance()end)
if d and e~=nil then
SDK=e
else
SDK=a
end
elseif type(a)=="table"and type(a.initSDK)=="function"then
SDK=a
end
end
if SDK~=nil then
local f,h=pcall(function()
if SDK.getSDKVersion then
return SDK:getSDKVersion()
end
return nil
end)
if f and type(h)=="string"and h~=""then
g.SDKVersion=h
else
g.SDKVersion=g.SDKVersion or BootstrapConfig.DEFAULT_SDK_VERSION
end
else
g.SDKVersion=g.SDKVersion or BootstrapConfig.DEFAULT_SDK_VERSION
end
return SDK
end
local function _hasSdkMethod(a,b)
if a==nil then
return false
end
local c,d=pcall(function()return a[b]end)
return c and type(d)=="function"
end
local function _compareSemverSafe(a,b)
local c=tostring(a or"0.0.0")
local d=tostring(b or"0.0.0")
local e,f={},{}
for g in string.gmatch(c,"%d+")do e[#e+1]=tonumber(g)or 0 end
for h in string.gmatch(d,"%d+")do f[#f+1]=tonumber(h)or 0 end
local i=#e>#f and#e or#f
for j=1,i do
local k=e[j]or 0
local l=f[j]or 0
if k>l then return 1 end
if k<l then return-1 end
end
return 0
end
local function _safeJsonDecode(a)
if type(a)=="table"then
return a
end
if type(a)~="string"or a==""then
return nil
end
if cjson and type(cjson.decode)=="function"then
local b,c=pcall(cjson.decode,a)
if b and type(c)=="table"then
return c
end
end
return nil
end
local function _safeJsonEncode(a)
if type(a)=="string"then
return a
end
if cjson and type(cjson.encode)=="function"then
local b,c=pcall(cjson.encode,a or{})
if b and type(c)=="string"then
return c
end
end
return"{}"
end
local function _safeFormat(a,...)
if type(a)~="string"then
return""
end
local b,c=pcall(string.format,a,...)
if b and type(c)=="string"then
return c
end
return a
end
_resolveSDK()
local ERROR_PASS={
["0"]=true,
["102"]=true,
["104"]=true,
}
kInit=rawget(_G,"kInit")or 1
kLogin=rawget(_G,"kLogin")or 2
kGetServerlist=rawget(_G,"kGetServerlist")or 3
kGetHash=rawget(_G,"kGetHash")or 4
kGetVersion=rawget(_G,"kGetVersion")or 5
kPay=rawget(_G,"kPay")or 6
kQuit=rawget(_G,"kQuit")or 7
kLogout=rawget(_G,"kLogout")or 8
kCrash=rawget(_G,"kCrash")or 9
kDiffAccount=rawget(_G,"kDiffAccount")or 10
kShareBack=rawget(_G,"kShareBack")or 11
kPlayFinish=rawget(_G,"kPlayFinish")or 12
kLowMemory=rawget(_G,"kLowMemory")or 13
kHandleOpenURL=rawget(_G,"kHandleOpenURL")or 14
kShowLogoFinish=rawget(_G,"kShowLogoFinish")or 15
kGetLoginedServerInfo=rawget(_G,"kGetLoginedServerInfo")or 16
kGetNotice=rawget(_G,"kGetNotice")or 17
kQuestion=rawget(_G,"kQuestion")or 18
kGetAppleReview=19
kGetSuperNotice=20
kGetUserInformation=21
kGetBrowseActive=22
kGetAccount=1001
kAvoidAddiction=1002
kClearAddiction=1003
kGetLocalAccount=1004
kGetPlatformUserInfo=1005
kInvited=102
kDeleteAccount=144
kCheckAgreement=1006
kShareUrl="1"
kShareImage="2"
kWXSceneSession="0"
kWXSceneTimeline="1"
function SDKhandler(a,b)
print("sdkUtilLog",a,b)
local c
if b==nil or b==""then
c={
errordesc=_safeFormat(lang("sdk_1"),tostring(a or 0)),
errornu="1-1",
}
else
c=_safeJsonDecode(b)
if type(c)~="table"then
c={
errordesc=tostring(b),
errornu="1-1",
}
end
end
if c.errornu~=nil then
c.errornu=tostring(c.errornu)
end
if not c.errordesc then
if c.errornu then
c.errordesc=string.format("SDK Error %s(%s)",tostring(a),tostring(c.errornu))
else
c.errordesc=string.format("SDK Error %s",tostring(a))
end
end
if ERROR_PASS[c.errornu]==nil then
asynErrorCallback(a,c)
return
end
if a==kInit then
asynCallback(a,c)
elseif a==kLogin then
if type(c)=="table"and tostring(c.errornu)=="0"and(c.uid or c.pid)then
syncAuthSession(tostring(c.uid or c.pid),tostring(c.token or c.sessionID or""),tostring(c.accountName or c.username or c.uid or c.pid))
end
asynCallback(a,c)
elseif a==kGetServerlist then
asynCallback(a,c)
elseif a==kGetHash then
asynCallback(a,c)
elseif a==kGetVersion then
asynCallback(a,c)
elseif a==kPay then
elseif a==kQuit then
elseif a==kLogout then
clearAuthSession()
if g and g.bLogoutRestart then
restartGame({clearAuth=true})
else
asynCallback(a,c)
end
elseif a==kCrash then
if Logger and Logger.showFatal then
Logger.showFatal("C kCrash")
end
elseif a==kDiffAccount then
elseif a==kShareBack then
asynCallback(a,c)
elseif a==kPlayFinish then
if _callbackMap[kPlayFinish]==nil then
return
end
local d=_callbackMap[kPlayFinish]
_callbackMap[kPlayFinish]=nil
d()
elseif a==kShowLogoFinish then
elseif a==kAvoidAddiction then
if _callbackMap[kAvoidAddiction]then
_callbackMap[kAvoidAddiction](c)
end
else
if a==kGetSuperNotice and type(c)=="table"and type(c.data)=="string"and c.data~=""then
_lastSuperNoticeHtml=c.data
local e=_resolveSDK()
if _hasSdkMethod(e,"doCustomWebViewAction")then
pcall(function()
e:doCustomWebViewAction(_safeJsonEncode({action="setHtml",html=_lastSuperNoticeHtml}))
end)
end
end
asynCallback(a,c)
end
end
function init(a)
local b=_resolveSDK()
if not _hasSdkMethod(b,"initSDK")then
if a then
a()
end
return
end
setAsynCallback(kInit,a)
if _compareSemverSafe(g.SDKVersion,"0.0.13")==1 then
local c={platformDir=""}
b:initSDK(_safeJsonEncode(c),SDKhandler)
else
b:initSDK(SDKhandler)
end
end
function login(a)
local b=_resolveSDK()
if not _hasSdkMethod(b,"login")then
if a then
a(BootstrapConfig.buildFallbackLoginData(g.pid))
end
return
end
setAsynCallback(kLogin,a)
b:login()
end
function clearAuthSession()
pcall(function()require("core.TMContext").exit()end)
rawset(_G,"IS_IN_TM",false)
rawset(_G,"__KESTREL_AUTH_CLEARED__",true)
rawset(_G,"__KESTREL_BOOTSTRAP_CONFIG__",nil)
if type(_G.g_protect)=="table"then
_G.g_protect.pid=nil
_G.g_protect.recallOk=nil
_G.g_protect.sdkLoginData=nil
_G.g_protect.token=nil
end
if type(g)=="table"then
g.pid=nil
g.token=nil
g.sdkLoginData=nil
g.loginHash=nil
g.isTM=false
pcall(function()
if g.localDataManager and g.localDataConst and g.localDataConst.loginId then
g.localDataManager:setString(g.localDataConst.loginId,"")
end
end)
end
pcall(function()
if CCUserDefault and CCUserDefault.sharedUserDefault then
local ud=CCUserDefault:sharedUserDefault()
if ud then
ud:setStringForKey("auto_login_token","")
ud:setStringForKey("session_token","")
ud:flush()
end
end
end)
local cppClear=rawget(_G,"__KESTREL_CLEAR_AUTH_SESSION__")
if type(cppClear)=="function"then pcall(cppClear)end
local sdk=_resolveSDK()
if _hasSdkMethod(sdk,"callUniversalFunction")then
pcall(function()sdk:callUniversalFunction("clearAccountSession","{}")end)
end
end
function syncAuthSession(pid,token,username)
local pidStr=(pid~=nil and pid~=0)and tostring(pid)or""
if pidStr==""then
clearAuthSession()
return
end
local tokStr=tostring(token or(type(g)=="table"and g.token)or"")
local usrStr=tostring((username~=nil and tostring(username)~="")and username or pidStr)
rawset(_G,"__KESTREL_AUTH_CLEARED__",nil)
if type(g)=="table"then
g.pid=pidStr
if tokStr~=""then g.token=tokStr end
end
local cppSync=rawget(_G,"__KESTREL_SYNC_AUTH_SESSION__")
if type(cppSync)=="function"then pcall(cppSync,pidStr,tokStr,usrStr)end
local sdk=_resolveSDK()
local payload=_safeJsonEncode({pid=pidStr,token=tokStr,username=usrStr,syncAuth="1"})
if _hasSdkMethod(sdk,"callUniversalFunction")then
pcall(function()sdk:callUniversalFunction("syncAccountSession",payload)end)
elseif _hasSdkMethod(sdk,"setSimulationInfo")then
pcall(function()sdk:setSimulationInfo(payload)end)
end
end
function logout(a)
pcall(function()require("core.TMContext").exit()end)
rawset(_G,"IS_IN_TM",false)
local b=_resolveSDK()
if not _hasSdkMethod(b,"logout")then
clearAuthSession()
if a then
a({errornu="0",errordesc="ok"})
elseif g and g.bLogoutRestart then
restartGame({clearAuth=true})
end
return
end
local c={}
local d=nil
local function e(b)
if d~=nil and g.timerManager then
g.timerManager:removeTimer(d)
d=nil
end
if a then
a(b)
end
end
local function f()
d=nil
asynErrorCallback(kLogout,{
errordesc=_safeFormat(lang("sdk_3"),kLogout),
errornu="1-2",
})
end
if g.timerManager and type(g.timerManager.addTimer)=="function"then
d=g.timerManager:addTimer(4,nil,f,1,nil,c)
end
setAsynCallback(kLogout,e)
b:logout()
end
local function _plainCopyPayVal(v,depth)
if depth>5 then return nil end
local tv=type(v)
if tv=="number"or tv=="string"or tv=="boolean"then return v end
if tv~="table"then return nil end
local out={}
for k,val in pairs(v)do
local tk=type(k)
if tk=="number"or tk=="string"then
local cv=_plainCopyPayVal(val,depth+1)
if cv~=nil then out[k]=cv end
end
end
return out
end
local _PAY_ROW_KEYS={
"id","platform","name","title","des","common_des","icon","is_open",
"daily_buy_limit","buy_limit","show_priority","recharge_type","consume_money",
"currency","currency_name","vip_exp","base_reward","first_reward","general_reward",
"extra_reward","daily_reward","days","else_reward","Stall","moneytransferticket",
"button_name","moneytransferticket2","reward","rewards","buy_reward","goldprice","charge_num",
}
local function _extractPlainPayRowNative(row)
if type(row)~="table"then return nil end
local out={}
for idx=1,#_PAY_ROW_KEYS do
local k=_PAY_ROW_KEYS[idx]
local okF,val=pcall(function()return row[k]end)
if okF and val~=nil then
local cv=_plainCopyPayVal(val,0)
if cv~=nil then out[k]=cv end
end
end
if out.extra_reward==nil and out.general_reward~=nil then
out.extra_reward=out.general_reward
end
return next(out)~=nil and out or nil
end
local function _parseExtraBuyArgs(payType,extraData)
local buyType,itemId,extraPayId,extraReward=0,0,0,nil
if type(extraData)=="table"then
if tostring(payType)=="05"then
itemId=tonumber(extraData[1])or 0
extraPayId=tonumber(extraData[2])or 0
else
buyType=tonumber(extraData[1])or 0
itemId=tonumber(extraData[2])or 0
extraPayId=tonumber(extraData[3])or 0
end
if type(extraData.reward)=="table"then
extraReward=_plainCopyPayVal(extraData.reward,0)
end
elseif extraData~=nil and tostring(extraData)~=""then
local s=tostring(extraData)
local m1,m2=string.match(s,"^(%d+)_(%d+)")
if m1 and m2 then
buyType=tonumber(m1)or 0
itemId=tonumber(m2)or 0
elseif tonumber(s)~=nil then
itemId=tonumber(s)or 0
end
end
return buyType,itemId,extraPayId,extraReward
end
function _dispatchInstantBuyNative(payId,payPrice,payType,productName,currencyName,productDesc,extraData)
if rawget(_G,"__KESTREL_IN_INSTANT_BUY__")==true then
return true
end
local buyType,itemId,extraPayId,extraReward=_parseExtraBuyArgs(payType,extraData)
local gTbl=rawget(_G,"g")
local isTM=(type(gTbl)=="table"and gTbl.isTM==true)or(rawget(_G,"IS_IN_TM")==true)
or buyType==23 or buyType==26 or buyType==27 or buyType==31
local net=type(gTbl)=="table"and((isTM and type(gTbl.network_TM)=="table"and gTbl.network_TM)
or(type(gTbl.network)=="table"and gTbl.network)or gTbl.network_TM)or nil
if type(net)~="table"or type(net.sendMsg)~="function"then
return false
end
local numPayId=tonumber(payId)
if(numPayId==nil or numPayId==0)and extraPayId>0 then
numPayId=extraPayId
end
local payRow=nil
if numPayId~=nil and numPayId>0 and type(gTbl)=="table"then
local okRow,rawRow=pcall(function()
for _,dmKey in ipairs({"databaseManager","databaseManager_TM"})do
local dm=gTbl[dmKey]
if type(dm)=="table"and dm.payReader and type(dm.payReader.getRowById)=="function"then
return dm.payReader:getRowById(numPayId)
end
end
end)
if okRow and type(rawRow)=="table"then
payRow=_extractPlainPayRowNative(rawRow)
end
end
local payload={
pay_id=numPayId or 0,
pay_id_str=tostring(payId or""),
pay_price=tonumber(payPrice)or 0,
pay_type=tostring(payType or"00"),
product_name=tostring(productName or""),
extra_data=type(extraData)=="table"and _plainCopyPayVal(extraData,0)or extraData,
buy_type=buyType,
item_id=itemId,
pay_row=payRow,
reward=extraReward,
}
local function rpcCallback(ret)
if type(ret)=="table"and ret.show_gain_popup==true and type(ret.reward)=="table"and#ret.reward>0 then
pcall(function()
local gt=rawget(_G,"g")
if type(gt)~="table"then return end
local pConst=(isTM and type(gt.panelNameConst_TM)=="table"and gt.panelNameConst_TM)or gt.panelNameConst
local panelName=(type(pConst)=="table"and pConst.gainItemListInfoPanel)or"gainItemListInfoPanel"
local opened=false
if type(gt.moduleManager)=="table"and type(gt.moduleManager.open)=="function"then
local okOpen,resOpen=pcall(gt.moduleManager.open,panelName,ret.reward)
opened=(okOpen and resOpen~=false)
end
if not opened then
local rList=(isTM and gt.rewardListInfoManager_TM)or gt.rewardListInfoManager
if type(rList)=="table"and type(rList.showInfo)=="function"then
pcall(rList.showInfo,rList,ret.reward)
end
end
end)
end
end
local method=isTM and"tmPay.instantBuy"or"pay.instantBuy"
rawset(_G,"__KESTREL_IN_INSTANT_BUY__",true)
local okSend=pcall(net.sendMsg,net,method,rpcCallback,payload)
rawset(_G,"__KESTREL_IN_INSTANT_BUY__",false)
return okSend
end
function pay(a,b,c,d,e,f,h)
if _dispatchInstantBuyNative(a,b,c,d,e,f,h)then
return
end
local i=_resolveSDK()
if not _hasSdkMethod(i,"pay")then
return
end
a=a or"1"
b=b or"1"
c=c or"1"
d=d or lang("sdk_4")
local j=(g.mainData and g.mainData.userdata)or{}
local k=g.mainData and g.mainData.legionData
local l=""
if k and type(k.getGuildName)=="function"then
l=k:getGuildName()or""
end
local m=g.server or{}
local n={
ProductId=tostring(a),
ProductName=tostring(d),
ProductPrice=tostring(b),
UID=tostring(j.uid or""),
Uname=tostring(j.uname or""),
Ulevel=tostring(j.level or 1),
ServerID=tostring(m.groupid or""),
ServerName=tostring(m.name or""),
Balance=tostring(j.gold or 0),
VIP=tostring(j.vip or 0),
Guild=tostring(l),
PayType=tostring(c),
CurrencyName=tostring(e or"VND"),
ProductDesc=tostring(f or""),
}
if h~=nil then
n.ExtraData=_safeJsonEncode(h)
end
i:pay(_safeJsonEncode(n))
end
function showToolBar(...)
local a=_resolveSDK()
if _hasSdkMethod(a,"showToolBar")then
a:showToolBar()
end
end
function hideToolBar(...)
local a=_resolveSDK()
if _hasSdkMethod(a,"hideToolBar")then
a:hideToolBar()
end
end
function enterUserCenter(...)
local a=_resolveSDK()
if _hasSdkMethod(a,"enterUserCenter")then
a:enterUserCenter()
end
end
function accountSwitch(...)
local a=_resolveSDK()
if _hasSdkMethod(a,"accountSwitch")then
a:accountSwitch()
end
end
function sendInformationToPlatform(a)
if not g.isSDK then
return
end
local b=_resolveSDK()
if not _hasSdkMethod(b,"sendInformationToPlatform")then
return
end
local c=(g.mainData and g.mainData.userdata)or{}
local d=g.mainData and g.mainData.legionData
local e=""
if d and type(d.getGuildName)=="function"then
e=d:getGuildName()or""
end
local f="1"
if tostring(a)~="0"and g.mainData and g.mainData.heroFormationData
and type(g.mainData.heroFormationData.getFc)=="function"then
local h,i=pcall(function()return g.mainData.heroFormationData:getFc()end)
if h and i~=nil then
f=tostring(i)
end
end
local j=lang("sdk_5")
if g.databaseManager and g.databaseManager.heroReader and c.utid~=nil then
local k,l=pcall(function()
return g.databaseManager.heroReader:getInfoById(c.utid)
end)
if k and type(l)=="table"and l.sex~=1 then
j=lang("sdk_6")
end
end
local m=g.server or{}
local n={
Type=tostring(a or"1"),
UID=tostring(c.uid or""),
Uname=tostring(c.uname or""),
Ulevel=tostring(c.level or 1),
ServerID=tostring(m.groupid or""),
ServerName=tostring(m.name or""),
RoleCreateTime=tostring(c.create_time or 0),
Balance=tostring(c.gold or 0),
VIP=tostring(c.vip or 0),
Guild=tostring(e),
Power=f,
Gender=j,
Profession="",
FriendList=_getAllFriendName(),
}
b:sendInformationToPlatform(_safeJsonEncode(n))
end
function _getAllFriendName(...)
local a=g.mainData and g.mainData.friendData
local b=type(a)=="table"and a.friendList or nil
if type(b)~="table"or#b==0 then
return""
end
local c={}
for d=1,#b do
if b[d]and b[d].uid~=nil then
c[#c+1]=tostring(b[d].uid)
end
end
return table.concat(c,",")
end
function getUserCenterName()
local a=_resolveSDK()
if _hasSdkMethod(a,"getUserCenterName")then
return a:getUserCenterName()
end
return"Desktop"
end
function pause(...)
local a=_resolveSDK()
if _hasSdkMethod(a,"pause")then
a:pause()
end
end
function onPressBack(...)
local a=_resolveSDK()
if _hasSdkMethod(a,"onPressBack")then
a:onPressBack()
end
end
function getServerList(a)
local b=_resolveSDK()
if not _hasSdkMethod(b,"getServerList")then
if a then
a({
errornu="0",
errordesc="OK",
root={
item=BootstrapConfig.buildCobaltServerEntries(),
notice=BootstrapConfig.buildFallbackNoticeData(),
},
})
end
return
end
setAsynCallback(kGetServerlist,a)
if _compareSemverSafe(g.SDKVersion,"0.0.20")==1 then
local c={
scriptVersion=tostring(g.scrVersion or(g.pkgVer and g.pkgVer.script)or"1.0.1194"),
packageVersion=tostring(g.pkgVersion or(g.pkgVer and g.pkgVer.package)or"1.0.34"),
}
b:getServerList(_safeJsonEncode(c))
else
b:getServerList(g.scrVersion,g.pkgVersion)
end
end
function getHash(a,b)
local c=_resolveSDK()
local d=(type(g)=="table"and type(g.server)=="table")and g.server or nil
local e=tostring(b or(d and d.groupid)or BootstrapConfig.getDefaultGroupId())
if not _hasSdkMethod(c,"getHash")then
if a then
local f=BootstrapConfig.buildCobaltServerEntry({
groupid=e,
host=d and d.host or nil,
port=d and d.port or nil,
mergeServerTime=d and d.mergeServerTime or 0,
offset=d and d.offset or nil,
})
a(BootstrapConfig.buildFallbackLoginHash(f,g.pid,getUUID(),getPL()))
end
return
end
setAsynCallback(kGetHash,a)
if _compareSemverSafe(g.SDKVersion,"0.0.20")==1 then
local h={group_id=e}
c:getHash(_safeJsonEncode(h))
else
c:getHash(e)
end
end
function getVersionInfo(a,b,c)
local d=_resolveSDK()
if not _hasSdkMethod(d,"getVersionInfo")then
if a then
a({errornu="0",errordesc="OK",error_id=200})
end
return
end
setAsynCallback(kGetVersion,a)
if _compareSemverSafe(g.SDKVersion,"0.0.20")==1 then
local e={
scriptVersion=tostring(b or""),
packageVersion=tostring(c or""),
}
d:getVersionInfo(_safeJsonEncode(e))
else
d:getVersionInfo(b,c)
end
end
function getLoginedServerInfo(a,b)
local c=_resolveSDK()
if not _hasSdkMethod(c,"getLoginedServerInfo")then
if a then
a({errornu="0",errordesc="OK(1-0)",root={role={},recallOk=0}})
end
return
end
setAsynCallback(kGetLoginedServerInfo,a)
if _compareSemverSafe(g.SDKVersion,"0.0.20")==1 then
local d={pid=tostring(b or"")}
c:getLoginedServerInfo(_safeJsonEncode(d))
else
c:getLoginedServerInfo(b)
end
end
function getNotice(a)
local b=_resolveSDK()
if not _hasSdkMethod(b,"getNotice")then
if a then
a({errornu="0",errordesc="OK",data="",notice=""})
end
return
end
setAsynCallback(kGetNotice,a)
if _compareSemverSafe(g.SDKVersion,"0.0.20")==1 then
local c={
serverKey=tostring(g.serverid or(g.server and g.server.groupid)or""),
action="get",
returntype="sgstr",
}
b:getNotice(_safeJsonEncode(c))
else
b:getNotice(g.serverid)
end
end
function getAppleReview(a)
local b=_resolveSDK()
if not _hasSdkMethod(b,"getAppleReview")and not _hasSdkMethod(b,"getARMode")then
if a then
a({errornu="0",errordesc="OK",applereview=0})
end
return
end
local c=tostring((g.pkgVer and g.pkgVer.package)or g.pkgVersion or"1.0.34")
setAsynCallback(kGetAppleReview,a)
if _compareSemverSafe(g.SDKVersion,"0.10.87")==1 and _hasSdkMethod(b,"getARMode")then
b:getARMode(_safeJsonEncode({version=c}))
elseif _compareSemverSafe(g.SDKVersion,"0.0.20")==1 then
b:getAppleReview(_safeJsonEncode({version=c}))
else
b:getAppleReview(c)
end
end
function getAppleReviewState()
return(g.isAppleReview==true)or(g.isGreenPack==true)
end
function question(a,b)
local c=_resolveSDK()
b=type(b)=="table"and b or{}
b.server_id=g.server and g.server.groupid or""
b.pid=g.pid
if not _hasSdkMethod(c,"question")then
if a then
a({errornu="0",errordesc="OK",data={}})
end
return
end
setAsynCallback(kQuestion,a)
c:question(_safeJsonEncode(b))
end
function realNameRegister(...)
end
function antiAddictionQuery(...)
end
function share(a,b)
local c=_resolveSDK()
if not _hasSdkMethod(c,"callUniversalFunction")or BootstrapConfig.isDesktopRuntime()then
if b then
b({errornu="0",errordesc="OK"})
end
return
end
setAsynCallback(kShareBack,b)
c:callUniversalFunction("shareFeed",_safeJsonEncode(a))
end
function invite(a,b)
local c=_resolveSDK()
if not _hasSdkMethod(c,"callUniversalFunction")or BootstrapConfig.isDesktopRuntime()then
if b then
b({errornu="0",errordesc="OK"})
end
return
end
setAsynCallback(kInvited,b)
c:callUniversalFunction("inviteFriend",_safeJsonEncode(a))
end
function deleteAccount(a)
local b=_resolveSDK()
if not _hasSdkMethod(b,"callUniversalFunction")or BootstrapConfig.isDesktopRuntime()then
if a then
a({errornu="0",errordesc="OK"})
end
return
end
setAsynCallback(kDeleteAccount,a)
return b:callUniversalFunction("deleteAccount","")
end
function generateSaveFileName(a)
if BootstrapConfig.isDesktopRuntime()then
return""
end
local b=_resolveSDK()
if _hasSdkMethod(b,"callUniversalFunctionWithBack")then
local c,d=pcall(function()
return b:callUniversalFunctionWithBack("generateSaveFileName",_safeJsonEncode(a))
end)
if c and type(d)=="string"then
return d
end
end
return""
end
function userDismiss()
if not g.isSDK or BootstrapConfig.isDesktopRuntime()then
return
end
local a=g.mainData and g.mainData.userdata
if not a or not a.level or 2>a.level or 35<a.level then
return
end
local b=_resolveSDK()
if _hasSdkMethod(b,"callUniversalFunction")then
local c={
score=tostring(a.exp or 0),
level=tostring(a.level),
}
b:callUniversalFunction("userDismiss",_safeJsonEncode(c))
end
end
function playVideo(a,b)
if BootstrapConfig.isDesktopRuntime()or not g.config or not g.config.currentOS then
if b then
b()
end
return
end
local c=_resolveSDK()
if not _hasSdkMethod(c,"playVideo")then
if b then
b()
end
return
end
a=type(a)=="table"and a or{}
local d=g.config.screenSize
local e=g.config.logicSSize
local f=g.config.designSize
local h=CCSize(g.config.fixSize.width,g.config.fixSize.height)
local i,j=890,20
a.iconX=tostring((i+(f.width-h.width)/2+(e.width-f.width)/2)*d.width/e.width)
if g.layerManager and g.layerManager.is_need_selfAdaptation_bg then
a.iconY=tostring(j*d.height/e.height)
else
a.iconY=tostring((j+(f.height-h.height)/2+(e.height-f.height)/2)*d.height/e.height)
end
_callbackMap[kPlayFinish]=b
c:playVideo(_safeJsonEncode(a))
end
function openCustomWebView(a)
local b=_resolveSDK()
if _hasSdkMethod(b,"openCustomWebView")then
local c={}
if type(a)=="table"then
for d,e in pairs(a)do
c[d]=e
end
if c.html==nil and type(_lastSuperNoticeHtml)=="string"and _lastSuperNoticeHtml~=""then
local f=tostring(c.url or"")
if string.find(f,"supernotice",1,true)~=nil then
c.html=_lastSuperNoticeHtml
end
end
end
b:openCustomWebView(_safeJsonEncode(c))
end
end
function closeCustomWebView()
local a=_resolveSDK()
if _hasSdkMethod(a,"closeCustomWebView")then
a:closeCustomWebView()
end
end
function openUrl(a)
if type(a)~="string"or a==""then
return
end
local b=_resolveSDK()
if _hasSdkMethod(b,"openUrl")then
b:openUrl(a)
end
end
function showLogoView()
local a=_resolveSDK()
if _hasSdkMethod(a,"showLogoView")then
a:showLogoView()
end
end
function getUUID()
local a=_resolveSDK()
if _hasSdkMethod(a,"getUUID")then
local b,c=pcall(function()return a:getUUID()end)
if b and type(c)=="string"and c~=""then
return c
end
end
return BootstrapConfig.DEFAULT_UUID
end
function getIdfa()
local a=_resolveSDK()
if _hasSdkMethod(a,"getIdfa")then
local b,c=pcall(function()return a:getIdfa()end)
if b and c~=nil then
return c
end
end
return""
end
local function _normalizeVngPl(rawPl)
if type(rawPl)=="string"then
local low=string.lower(rawPl)
if low=="vngios"then
return"vngios"
end
end
return"vngandroid"
end
function getPL()
local a=_resolveSDK()
if _hasSdkMethod(a,"getPL")then
local b,c=pcall(function()return a:getPL()end)
if b and type(c)=="string"and c~=""then
return _normalizeVngPl(c)
end
end
return _normalizeVngPl(BootstrapConfig.DEFAULT_PLATFORM)
end
function getOS()
local a=_resolveSDK()
if _hasSdkMethod(a,"getOS")then
local b,c=pcall(function()return a:getOS()end)
if b and type(c)=="string"and c~=""then
return c
end
end
return BootstrapConfig.DEFAULT_OS
end
function getGN()
local a=_resolveSDK()
if _hasSdkMethod(a,"getGN")then
local b,c=pcall(function()return a:getGN()end)
if b and type(c)=="string"and c~=""then
return c
end
end
return BootstrapConfig.DEFAULT_GN
end
function getUrlParam()
local a=_resolveSDK()
if _hasSdkMethod(a,"getUrlParam")then
local b,c=pcall(function()return a:getUrlParam()end)
if b and type(c)=="string"then
return c
end
end
return""
end
function getLogHost()
local a=_resolveSDK()
if _hasSdkMethod(a,"getLogHost")then
local b,c=pcall(function()return a:getLogHost()end)
if b and type(c)=="string"then
return c
end
end
return BootstrapConfig.getHttpBaseUrl()
end
function getVersion()
local a=_resolveSDK()
if _hasSdkMethod(a,"getVersion")then
local b,c=pcall(function()return a:getVersion()end)
if b and type(c)=="string"and c~=""then
return c
end
end
if _hasSdkMethod(a,"getSDKVersion")then
local d,e=pcall(function()return a:getSDKVersion()end)
if d and type(e)=="string"and e~=""then
return e
end
end
return g.SDKVersion or BootstrapConfig.DEFAULT_SDK_VERSION
end
function getHost()
local a=_resolveSDK()
if _hasSdkMethod(a,"getHost")then
local b,c=pcall(function()return a:getHost()end)
if b and type(c)=="string"and c~=""then
return c
end
end
return BootstrapConfig.getHttpBaseUrl()
end
function getStandAlone()
local a=_resolveSDK()
if _hasSdkMethod(a,"getStandAlone")then
local b,c=pcall(function()return a:getStandAlone()end)
if b and type(c)=="string"then
return c
end
end
return""
end
function sendLog(a)
local b=_resolveSDK()
if _hasSdkMethod(b,"sendLog")then
return b:sendLog(_safeJsonEncode(a))
end
end
function getDeviceInfo()
local a=nil
local b=_resolveSDK()
if _hasSdkMethod(b,"getDeviceInfo")then
local c,d=pcall(function()return b:getDeviceInfo()end)
if c and d~=nil then
a=_safeJsonDecode(d)
if a==nil and type(d)=="string"and d~=""then
a={Model=d,model=d}
end
end
end
return BootstrapConfig.normalizeDeviceInfo(a,getUUID())
end
function getSuperNoticeURL()
local a=(g.server and g.server.groupid)or""
local b={
action="get",
returntype="tpl",
serverKey=tostring(a),
browser_width="221.5",
reserve01="1",
reserve02="1",
}
local c=_resolveSDK()
if _hasSdkMethod(c,"getSuperNotice")then
local d,e=pcall(function()return c:getSuperNotice(_safeJsonEncode(b))end)
if d and type(e)=="string"and e~=""then
return e
end
end
local f=BootstrapConfig.getSuperNoticeHtmlUrl(a)
if type(f)=="string"and f~=""then
if _hasSdkMethod(c,"compleUrl")then
local h,i=pcall(function()return c:compleUrl(f)end)
if h and type(i)=="string"and i~=""then
return i
end
elseif _hasSdkMethod(c,"signUrl")then
local j,k=pcall(function()return c:signUrl(f)end)
if j and type(k)=="string"and k~=""then
return k
end
end
end
return f
end
function setSimulationInfo(a)
local b=_resolveSDK()
if _hasSdkMethod(b,"setSimulationInfo")then
b:setSimulationInfo(_safeJsonEncode(a))
end
end
function getUserInformation(...)
end
function avoidAddiction(a)
local b=_resolveSDK()
if not _hasSdkMethod(b,"callUniversalWebFunction")then
return
end
a=type(a)=="table"and a or{}
local c={
pid=g.pid,
serverid=g.server and g.server.groupid or"",
pl=getPL(),
limit_time=a.limit_time or 0,
}
b:callUniversalWebFunction(kAvoidAddiction,"addiction/getaddiction",_safeJsonEncode(c))
end
function clearAddiction(a)
local b=_resolveSDK()
if not _hasSdkMethod(b,"callUniversalWebFunction")then
return
end
local c={
pid=g.pid,
serverid=g.server and g.server.groupid or"",
pl=getPL(),
limit_time=0,
}
b:callUniversalWebFunction(kClearAddiction,"addiction/clear",_safeJsonEncode(c))
end
function getPlatformUserInfo(a)
local b=_resolveSDK()
if not _hasSdkMethod(b,"callUniversalWebFunction")then
if a then
a({
errornu="0",
errordesc="success",
data={
idcardStatus=1,
isForceRealName=0,
is_fastreg=0,
isAdult=1,
isBindPhone=1,
isConcern=0,
isFastUser=0,
},
})
end
return
end
setAsynCallback(kGetPlatformUserInfo,a)
local c={xpid=g.pid}
b:callUniversalWebFunction(kGetPlatformUserInfo,"platform/getPlatformUserInfo",_safeJsonEncode(c))
end
function getBrowseActive(a)
local b=_resolveSDK()
if not _hasSdkMethod(b,"getBrowseActive")then
if a then
a({errornu="0",errordesc="OK",data={}})
end
return
end
setAsynCallback(kGetBrowseActive,a)
local c={
reserve01="1",
reserve02="1",
getType="1",
serverKey=g.server and g.server.groupid or"",
}
b:getBrowseActive(_safeJsonEncode(c))
end
function verifyIdentity()
local a=_resolveSDK()
if _hasSdkMethod(a,"callUniversalFunction")and not BootstrapConfig.isDesktopRuntime()then
a:callUniversalFunction("universalUserCenterFunction",_safeJsonEncode({action="addUserIdCard"}))
end
end
function getAccount(a)
local b=_resolveSDK()
if not _hasSdkMethod(b,"callUniversalFunction")or BootstrapConfig.isDesktopRuntime()then
if a then
a({errornu="0",errordesc="OK",data={}})
end
return
end
setAsynCallback(kGetAccount,a)
local c={
module="getaccount",
action="getAccount",
actiontype=kGetAccount,
}
b:callUniversalFunction("universalWebRequestFunction",_safeJsonEncode(c))
end
function getLocalAccount(a)
local b=_resolveSDK()
if not _hasSdkMethod(b,"callUniversalFunction")or BootstrapConfig.isDesktopRuntime()then
if a then
a({errornu="0",errordesc="OK",data={}})
end
return
end
setAsynCallback(kGetLocalAccount,a)
b:callUniversalFunction("getAccounts",_safeJsonEncode({eventType=kGetLocalAccount}))
end
function checkUniversalWebInterface()
if _compareSemverSafe(g.pkgVersion or(g.pkgVer and g.pkgVer.package)or"1.4.999","1.4.312")==-1 then
return false
end
return true
end
function setCallback(a,b)
_callbackMap[a]=b
end
function addNotification(a,b,c,d)
if BootstrapConfig.isDesktopRuntime()then
return
end
d=d or 4
local e=rawget(_G,"NotificationManager")
if e and type(e.addLocalNotificationBy)=="function"then
pcall(e.addLocalNotificationBy,e,a,b,c,d)
end
end
function cancelNotificationById(a)
if BootstrapConfig.isDesktopRuntime()then
return
end
local b=rawget(_G,"NotificationManager")
if b and type(b.cancelLocalNotificationBy)=="function"then
pcall(b.cancelLocalNotificationBy,b,a)
end
end
function clearAllNotification()
if BootstrapConfig.isDesktopRuntime()then
return
end
local a=rawget(_G,"NotificationManager")
if a and type(a.cancelAllLocalNotification)=="function"then
pcall(a.cancelAllLocalNotification,a)
end
end
function setAsynCallback(a,b)
if g.loadingManager and type(g.loadingManager.showDataLoading)=="function"then
g.loadingManager:showDataLoading()
end
if a~=nil then
_callbackMap[a]=b
end
end
function asynCallback(a,b)
if g.loadingManager and type(g.loadingManager.hideDataLoading)=="function"then
g.loadingManager:hideDataLoading()
end
if a==nil or _callbackMap[a]==nil then
return
end
local c=_callbackMap[a]
_callbackMap[a]=nil
c(b)
end
function asynErrorCallback(a,b)
if g.loadingManager and type(g.loadingManager.hideDataLoading)=="function"then
g.loadingManager:hideDataLoading()
end
if not BootstrapConfig.isDevFallbackEnabled()then
local c=_safeFormat(lang("sdk_7"),tostring(a or 0))
if type(CCMessageBox)=="function"then
CCMessageBox("msg",c)
end
end
if a~=nil and _callbackMap[a]then
local d=_callbackMap[a]
_callbackMap[a]=nil
d(b)
end
end
function getPlatformDir()
if _compareSemverSafe(g.pkgVersion or(g.pkgVer and g.pkgVer.package)or"1.4.999","1.4.268")==-1 then
return"platform/res/"
else
return"platformRes/"
end
end
function openAgreement(a,b)
local c=_resolveSDK()
if _hasSdkMethod(c,"callUniversalFunction")and not BootstrapConfig.isDesktopRuntime()then
c:callUniversalFunction("openAgreement",_safeJsonEncode({type=a}))
end
end
function checkAgreement(a)
local b=_resolveSDK()
if not _hasSdkMethod(b,"callUniversalWebFunction")then
if a then
a({
errornu="0",
errordesc="OK",
data={
status=0,
version="1.0",
newUserAgree="",
newUserPrivacy="",
userChildPrivacy="",
},
})
end
return
end
setAsynCallback(kCheckAgreement,a)
b:callUniversalWebFunction(kCheckAgreement,"helper/getagreeversion",_safeJsonEncode({appid=1003}))
end
function showInAppComment()
local a=_resolveSDK()
if _hasSdkMethod(a,"callUniversalFunction")and not BootstrapConfig.isDesktopRuntime()then
return a:callUniversalFunction("showInAppComment","")
end
end
function trackEvent(a,b)
if BootstrapConfig.isDesktopRuntime()then
return
end
b=type(b)=="table"and b or{}
if g.timeManager and type(g.timeManager.getServerTime)=="function"then
b.time=g.timeManager:getServerTime()
end
local c={eventName=a,data=b}
local d=_resolveSDK()
if g.isSDK and g.config and g.config.currentOS==g.config.TargetAndroid and _hasSdkMethod(d,"callUniversalFunction")then
return d:callUniversalFunction("trackEvent",_safeJsonEncode(c))
end
end
function getDeviceFeature(a)
local b=_resolveSDK()
if _hasSdkMethod(b,"getDeviceFeature")then
local c,d=pcall(function()return b:getDeviceFeature()end)
if c and d~=nil then
local e=_safeJsonDecode(d)
if type(e)=="table"then
return e
end
end
end
return BootstrapConfig.defaultDeviceFeature()
end
