local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/superMap/MapChannelNetworkBase",function()return function(...)
module(...,seeall("lib.Class"),package.seeall)kETClosedEvent="MapChannelNetworkBase.onClosed"_channelTag="MapChannelNetworkBase"
_debugDumpBody=true mToken=nil mOffset=nil mId=nil mContext=nil mConn=nil _timestamp_map=nil
_timestamp_last_send=nil log_print=nil
function ctor(self)self.mToken="0"self.mOffset=0 self.mId=1 self.mContext={}self._timestamp_map={}self.log_print={}
end function connect(self,host,port)print("connect --",host,port)self.host=host self.mConn=CNetwork:sharedNetwork():newConnection()
self.mConn:registerBodyFunc(function(body,head)self:onBodyData(body,head)end)self.mConn:registerCloseFunc(function()
self:onClosed()end)return self.mConn:connect(host,port)end
function onBodyData(self,body,head)local data=body local zipped,multi=string.byte(head,6,7)if zipped~=0 then
data=GameUtil:unzipData(body)end data=amf3 .decode(data)local rets={}if multi~=0 then for i=1,#data.ret do
if type(data.ret[i])=="table"then rets[i]=data.ret[i]else rets[i]=amf3 .decode(data.ret[i])end end else
rets[1]=data end if data.token~=nil then self.mToken=data.token end if#rets==0 then Logger.showFatal("onBodyData rets 不合法")
end for i=1,#rets do Logger.showTrace("this is ret:")local ret=rets[i]if g.isDebug and self._debugDumpBody~=false then
g.util.dump(ret)end if ret.err~="ping"then self._timestamp_last_send=nil local callbackName=ret.callback.callbackName
local context=self.mContext[callbackName]if ret.err=="ok"and context~=nil then if g.isQASimulation then
table.insert(self.log_print,{callbackName=ret})end local callback=context[1]local args=context[2]if context and context[3]==nil then
self.mContext[callbackName]=nil self._timestamp_map[callbackName]=nil if g.isDebug then print("server ======="..self._channelTag.."=========> clint",callbackName)
end end callback(ret.ret,args)g.loadingManager:hideDataLoading(callbackName)print("Loading+=========2",callbackName)
else print(string.format("callbackName:%s, err:%s",callbackName,ret.err))if ret.err~="ok"then g.loadingManager:hideDataLoading(callbackName)
local msg=string.format("%s==callbackName: %s\nhost:%s\npid:%s\ntoken:%s\nerr: %s",self._channelTag,callbackName,self.host,g.pid,self.mToken,ret.err
)CCMessageBox(msg,lang("translate_1295")..ret.err)if context and context[3]==nil then self.mContext[callbackName]=nil
self._timestamp_map[callbackName]=nil end end end end end end
function _getClosedNote(self)return nil end
function onClosed(self)local closedNote=self:_getClosedNote()if closedNote~=nil then sendNotification(closedNote)
end self.mConn=nil self._timestamp_map={}self._timestamp_last_send=nil local closedKey=self.kETClosedEvent
if closedKey and self.mContext[closedKey]~=nil then self.mContext[closedKey][1]()end end
function sendMsg(self,method,callback,args,isNotShowLoading)if self.mConn==nil then self.msgs_unused=self.msgs_unused or{}
table.insert(self.msgs_unused,{method,callback,args,isNotShowLoading})g.loadingManager:hideSwitchLoading()
g.loadingManager:hideDataLoading()return end self.mId=self.mId+1 local callbackName=method.."_"..self.mId
if isNotShowLoading~=true then g.loadingManager:showDataLoading(callbackName)print("Loading+=========1",callbackName)
end local request={method=method,args=args or{},token=self.mToken,callback={callbackName=callbackName},}
self.mContext[callbackName]={callback,args,nil,request}self._timestamp_map[callbackName]=os.time()self._timestamp_last_send=os.time()
self.mConn:send(amf3 .encode(request),true)if g.isDebug then print("clint ======="..self._channelTag.."=========> server",callbackName,g.util:tableToString(args))
end end function close(self)if self.mConn~=nil then local mConn=self.mConn self.mConn=nil mConn:close()
end end function regPushCallback(self,method,callback,isForce)if method==nil or type(callback)~="function"then
return end self.mContext=self.mContext or{}if self.mContext[method]~=nil and not isForce then if Logger and type(Logger.showWarning)=="function"then
Logger.showWarning(string.format("callback:%s already exists; replacing handler",tostring(method)))end
end self.mContext[method]={callback,{},true}end
function removePushCallback(self,method)if method==nil or type(self.mContext)~="table"or self.mContext[method]==nil then
if Logger and type(Logger.showWarning)=="function"then Logger.showWarning(string.format("callback:%s does not exist",tostring(method)))
end return end self.mContext[method]=nil end
function hasPushCallback(self,method)return type(self.mContext)=="table"and self.mContext[method]~=nil
end
end end,true)
_R("game/modules/superMap/SuperMapProxy",function(...) module(...,_SC"BaseProxy",_PS)
SuperMapConst=_RC"SuperMapConst"
SuperMapTimeUtil=_RM"superMap.enterView.SuperMapTimeUtil"
SuperMapRankItemDto=_RM"superMap.mapView.mapDto.SuperMapRankItemDto"
_ins=nil
_B(_M,"ins",951,"ctor",5690,"toString",5,"essentialData",684,"parseData",2)
function getTeamRankListData(a,b,c)
local d=a.SuperMapTimeUtil:getCurPhases()[4]
local e=a.SuperMapTimeUtil:getcountDown()
local f=d
if e==a.SuperMapConst.COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE and a.SuperMapTimeUtil:getIsMonthly(f)then
f=f-1
end
if e==a.SuperMapConst.COMPETITION_PHASE.PREPARATION_PHASE and not a.SuperMapTimeUtil:getIsMonthly(f)then
f=f-1
end
g.network:sendMsg("crossGuildWar.getGuildRankList",function(c)a:upDataSuccessed(c,b)end,{f})
end
_B(_M,"getPersonRankListData",3732)
function upDataSuccessed(a,b,c)
a._rankDataMap[a.rankTabIndex]={}
if b["rank_list"]then
local d=1
for e,f in pairs(b["rank_list"])do
local h=tonumber(e)
local i=a.SuperMapRankItemDto:new()
i:parseData(f,d,h,a.tabIndex)
table.insert(a._rankDataMap[a.rankTabIndex],d,i)
d=d+1
end
end
local j=a.SuperMapRankItemDto:new()
j.tabIndex=a.tabIndex
if b["self_rank"]>=100 then
a.guildsData=g.mainData.superMapMapData.guildsData
a.userData=g.mainData.superMapMapData.userData
a.userSelfInfo=a.userData:getSelfInfo()
j.uname=g.mainData.userdata.uname
j.guild_name=a.guildsData:getGuildInfoById(a.userSelfInfo.BaseUserInfo.GuildId).GuildName or""
j.dress_id=g.mainData.userdata.dress_id
j.level=g.mainData.userdata.level
j.quality=g.mainData.herosData:getMajorHeroInfo():getQuality()
j.fighting=g.mainData.userdata.fc
j.server_id=g.mainData.userdata.server_id
j.avatar_id=g.mainData.userdata.avatar_id
j.rank=b["self_rank"]
j.points=b["self_point"]or lang("armRecuit_9")
j.guild_icon=a.userSelfInfo.BaseUserInfo.GuildId or 1
else
local k=b["self_rank"]
j=a._rankDataMap[a.rankTabIndex][k]
end
a._rankDataMap[a.rankTabIndex]["self_data"]=j
if c then
c()
end
end
_B(_M,"getRankListContentData",1311,"getSelfContent",1801,"onSendGetGuildLeaderInfo",7141,"getFriendMoreData",7686,"getRewardViewDataByType",6759)
function recvTaskReward(a,b,c)
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_RECVTASKREWARD,function(d)a:onRecvTaskReward(d,b,c)end,{b})
end
function onRecvTaskReward(a,b,c,d)
if b=="ok"then
for e,f in pairs(c)do
a:getTaskDataByTaskId(f)[2]=g.timeManager:getServerTime()
end
d()
sendNotification(g.superMapConst.CC_NOTE_MAP_TASK_RP)
g.mainData.superMapTaskData:updateRedState()
end
end
function getTaskDataByTaskId(a,b)return g.mainData.superMapTaskData:getTaskDataByTaskId(b)end
_B(_M,"getTaskListByTargetType",6760) end)
_R("game/modules/superMap/SuperMapScene",function(...) module(...,_SU"BaseScene",_PS)
SuperMapTimeUtil=_RM"superMap.enterView.SuperMapTimeUtil"
SuperMapConst=_RC"SuperMapConst"
SuperMapMapProxy=_RM"superMap.mapView.mapProxy.SuperMapMapProxy"
MapDataDto=_RU"tiledMap.mapDto.MapDataDto"
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
SuperMapSmallMapView=_RM"superMap.mapView.maps.SuperMapSmallMapView"
SuperMapTiledMap=_RM"superMap.mapView.maps.SuperMapTiledMap"
TiledMapCamera=_RU"tiledMap.TiledMapCamera"
SuperMapBtnsItem=_RM"superMap.mapView.mapComponent.SuperMapBtnsItem"
SuperMapPriceItem=_RM"superMap.mapView.mapComponent.SuperMapPriceItem"
SuperMapReviveItem=_RM"superMap.mapView.mapComponent.SuperMapReviveItem"
SuperMapChatItem=_RM"superMap.mapView.mapComponent.SuperMapChatItem"
SuperMapTimeItem=_RM"superMap.mapView.mapComponent.SuperMapTimeItem"
SuperMapVictoryTipsItem=_RM"superMap.mapView.mapComponent.SuperMapVictoryTipsItem"
_B(_M,"dispose",7509)
function ctor(a)
super.ctor(a)
a.isWarnEnd=true
a._proxy=a.SuperMapMapProxy:ins()
a:addResCache()
a:initTestData()
a:initLayout()
a:_addNoter()
local b=function(b,c)
if b["ret"]=="ok"then
local d=function(b)
g.mainData.superMapData:parseGiftInfo(b.guild_gift)
g.mainData.superMapData:setSpeedUpCost(b.speed_up_cost)
a:initScene()
a:sceneReady()
end
g.mainData.superMapMapData:setLoginRet(b)
a._proxy:sendEnterMap(d,b)
else
local e=function()
g.moduleManager.backScene()
end
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_3602"),lang("friend_18"),e)
a:sceneReady()
end
end
a._proxy:loginSuperMap(b)
end
function regPushAllData(a)
a.builderData=g.mainData.superMapMapData.builderData
a.userData=g.mainData.superMapMapData.userData
a.guildsData=g.mainData.superMapMapData.guildsData
a._proxy.builderData=g.mainData.superMapMapData.builderData
a._proxy.userData=g.mainData.superMapMapData.userData
a._proxy.guildsData=g.mainData.superMapMapData.guildsData
end
_B(_M,"addResCache",4978,"removeResCache",4979)
function _addNoter(a)
regNotification(g.superMapConst.CC_NOTI_TOUCH_MAP,a.mapTouchHandler,a)
regNotification(g.superMapConst.CC_HIDE_MAP_ITEMS,a.mapItemHideHandler,a)
regNotification(g.superMapConst.CC_PUSH_USER_REVIVE_CHANGE,a.userReviveHandler,a)
regNotification(g.superMapConst.CC_PUSH_USER_STATE_CHANGE,a.userStateHandler,a)
regNotification(g.superMapConst.CC_SET_LOCALIZATION,a.setLocalizationHandler,a)
regNotification(g.noteConst.NETWORK_CLOSE,a.onClosedEvent,a)
regNotification(g.superMapConst.CC_NOTE_NETWORKCLOSED,a.onClosedEvent,a)
regNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_END,a.onBattleEnd,a)
regNotification(g.superMapConst.CC_PUSH_BUILD_GUILD_CHANGE,a.onBuildGuildChange,a)
regNotification(g.superMapConst.CC_PUSH_BATTLE_RESULT,a.onBattleResult,a)
regNotification(g.superMapConst.CC_NOTI_PUSH_ALLDATA,a.regPushAllData,a)
regNotification(g.superMapConst.CC_PUSH_BUILD_HP_CHANGE,a.regPushBuildListChange,a)
end
function _removeNoter(a)
if hasNotification(g.superMapConst.CC_NOTI_TOUCH_MAP,a)then
removeNotification(g.superMapConst.CC_NOTI_TOUCH_MAP,a)
end
if hasNotification(g.superMapConst.CC_HIDE_MAP_ITEMS,a)then
removeNotification(g.superMapConst.CC_HIDE_MAP_ITEMS,a)
end
if hasNotification(g.superMapConst.CC_PUSH_USER_REVIVE_CHANGE,a)then
removeNotification(g.superMapConst.CC_PUSH_USER_REVIVE_CHANGE,a)
end
if hasNotification(g.superMapConst.CC_PUSH_USER_STATE_CHANGE,a)then
removeNotification(g.superMapConst.CC_PUSH_USER_STATE_CHANGE,a)
end
if hasNotification(g.superMapConst.CC_SET_LOCALIZATION,a)then
removeNotification(g.superMapConst.CC_SET_LOCALIZATION,a)
end
if hasNotification(g.superMapConst.CC_NOTE_NETWORKCLOSED,a)then
removeNotification(g.superMapConst.CC_NOTE_NETWORKCLOSED,a)
end
if hasNotification(g.noteConst.NETWORK_CLOSE,a)then
removeNotification(g.noteConst.NETWORK_CLOSE,a)
end
if hasNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_END,a)then
removeNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_END,a)
end
if hasNotification(g.superMapConst.CC_PUSH_BUILD_GUILD_CHANGE,a)then
removeNotification(g.superMapConst.CC_PUSH_BUILD_GUILD_CHANGE,a)
end
if hasNotification(g.superMapConst.CC_PUSH_BATTLE_RESULT,a)then
removeNotification(g.superMapConst.CC_PUSH_BATTLE_RESULT,a)
end
if hasNotification(g.superMapConst.CC_NOTI_PUSH_ALLDATA,a)then
removeNotification(g.superMapConst.CC_NOTI_PUSH_ALLDATA,a)
end
if hasNotification(g.superMapConst.CC_PUSH_BUILD_HP_CHANGE,a)then
removeNotification(g.superMapConst.CC_PUSH_BUILD_HP_CHANGE,a)
end
end
_B(_M,"initTestData",2,"initLayout",7920)
function createTabEvent(a)
local b={}
b["Button_back"]=function(...)
a._proxy:sendLeaveMap(
function()
g.moduleManager.backScene()
end
)
end
b["Button_juntuan"]=function(...)
local b=a._proxy:getMapStartPos()
a.sMap:setlocalization(b,true)
end
b["Button_chongsheng"]=function(...)
a:clickRebornBtn()
end
b["Button_shouhui"]=function(...)
a:moveHideItems()
end
b["Button_big"]=function(...)
local b=g.databaseManager.clanContendReader:getRowById(1)
local c=0.2
a.sMap:setScaleAct(c)
end
b["Button_small"]=function(...)
local b=g.databaseManager.clanContendReader:getRowById(1)
local c=0.2
a.sMap:setScaleAct(-c)
end
b["Button_start"]=function(...)
local b=function()
a.Button_start:setVisible(false)
a:showMask(false)
a.Button_chongsheng:setVisible(true)
a.timeItem:setWatchFightStateShow()
end
a._proxy:justPlay(b)
end
return b
end
_B(_M,"createTabSound",6422,"onClosedEvent",4703,"clickRebornBtn",7118)
function checkIsCanReborn(a)
local b=a.userData:getSelfBaseUserWarInfo()
local c=b.State
if c==g.superMapConst.EGuildWarUserState.GWUS_MARCH then
g.alertSuspend:showAlert(string.format(lang("translate_3605")))
return false
end
local d=a._proxy:getSelfIsFight()
if d then
g.alertSuspend:showAlert(string.format(lang("translate_3606")))
return false
end
if c==g.superMapConst.EGuildWarUserState.GWUS_GAME_OVER then
g.alertSuspend:showAlert(string.format(lang("translate_3607")))
return false
end
if c~=g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK then
return false
end
return true
end
_B(_M,"sendReborn",2851,"showMask",1595,"moveHideItems",7817,"mapItemHideHandler",6625,"userReviveHandler",4338)
function userStateHandler(a,b)
local c=b.data
if c.uid==a.userData.userSelfInfo.BaseUserInfo.Uid then
if c.oldSt==g.superMapConst.EGuildWarUserState.GWUS_MARCH then
g.alertSuspend:showAlert(lang("translate_3608"))
AudioEngine.playEffectByID(93)
end
end
if a.userData.userSelfInfo.BaseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_DEAD then
local d=b.data
if d.uid==a.userData.userSelfInfo.BaseUserInfo.Uid then
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.SuperMapClickBuildingPanel_2)then
g.moduleManager.close(g.panelNameConst.SuperMapClickBuildingPanel_2)
end
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.superMapClickBuildingInfoPanel)then
g.moduleManager.close(g.panelNameConst.superMapClickBuildingInfoPanel)
end
a:showMask(true)
a.reviveItem:setData()
a.timeItem:setWatchFightStateShow()
end
end
end
_B(_M,"setLocalizationHandler",2496)
function initScene(a)
local b=CCDirector:getCurrentTime()
a:addSuperMap()
local c=Logger.showInfo("创建大地图-初始化地块时间消耗-map:"..(CCDirector:getCurrentTime()-b))
a:addSuperMapSmallMapView()
a:initItems()
a.curPhase=0
a:setItemsStateByPhase()
a:addPhaseTime()
local d=Logger.showInfo("创建大地图-初始化地块时间消耗-scene:"..(CCDirector:getCurrentTime()-b))
end
function setItemsStateByPhase(a)
a.phase,a.startTime,a.countTime=SuperMapTimeUtil:getcountDown()
if a.curPhase==a.phase then
return
end
sendNotification(g.superMapConst.CC_NOTI_PHASE_CHANGE,{oldPhase=a.curPhase,nowPhase=a.phase})
a.curPhase=a.phase
if a.curPhase==SuperMapConst.COMPETITION_PHASE.PROTECT_PHASE or a.curPhase==g.superMapConst.COMPETITION_PHASE.CONFUSED_PHASE then
if not a.userData.userSelfInfo.BaseUserWarInfo:isGameOver()and a.userData.userSelfInfo.BaseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_WATCH then
a.Button_start:setVisible(true)
a.Button_chongsheng:setVisible(false)
else
a.Button_start:setVisible(false)
a.Button_chongsheng:setVisible(true)
end
end
a.btnsItem:setCurPhase(a.phase,a.startTime,a.countTime)
a.priceItem:setCurPhase(a.phase,a.startTime,a.countTime)
a.reviveItem:setCurPhase(a.phase,a.startTime,a.countTime)
a.chatItem:setCurPhase(a.phase,a.startTime,a.countTime)
a.timeItem:setCurPhase(a.phase,a.startTime,a.countTime)
a.smView:setCurPhase(a.phase,a.startTime,a.counTime)
if a.curPhase==SuperMapConst.COMPETITION_PHASE.COMPETITION_PREPARE then
a.Button_juntuan:setVisible(true)
a.Button_shouhui:setVisible(true)
a:showMask(true)
elseif a.curPhase==SuperMapConst.COMPETITION_PHASE.PROTECT_PHASE then
a.Button_juntuan:setVisible(true)
a.Button_shouhui:setVisible(true)
elseif a.curPhase==SuperMapConst.COMPETITION_PHASE.CONFUSED_PHASE then
a.Button_juntuan:setVisible(true)
a.Button_shouhui:setVisible(true)
elseif a.curPhase==SuperMapConst.COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE then
a.Button_juntuan:setVisible(false)
a.Button_shouhui:setVisible(false)
else
a.Button_juntuan:setVisible(false)
a.Button_shouhui:setVisible(false)
end
end
_B(_M,"addPhaseTime",3219,"removePhaseTime",2580)
function initItems(a)
local b=function(b)
a:showMask(b)
end
a.btnsItem=a.SuperMapBtnsItem:new()
a.priceItem=a.SuperMapPriceItem:new()
a.reviveItem=a.SuperMapReviveItem:new(b)
a.chatItem=a.SuperMapChatItem:new()
a.timeItem=a.SuperMapTimeItem:new()
a.victoryTipsItem=a.SuperMapVictoryTipsItem:new()
a:addWidget(a.reviveItem)
a:addWidget(a.timeItem)
a:addWidget(a.priceItem)
a:addWidget(a.victoryTipsItem)
a.Panel_left_adapter:addChild(a.chatItem)
a.Panel_right_adapter:addChild(a.btnsItem)
g.util:adapterNodePosition(a.Panel_right_adapter,false)
g.util:adapterNodePosition2(a.priceItem,false)
g.util:adapterNodePosition(a.timeItem,true)
g.util:adapterNodePosition(a.priceItem,true)
g.util:adapterNodePosition(a.btnsItem,true)
g.util:adapterNodePosition(a.chatItem,false)
end
function addSuperMap(a)
local b=
MapDataDto:new(
{
mapType=g.tiledMapConst.HEXAGONAL_MAP,
filePath=string.format("%s%s.tmx",g.resPathConst.superMapPath,"test"),
mapInitPos=ccp(0,0),
mapId=1
}
)
local c=CCDirector:getCurrentTime()
a.sMap=SuperMapTiledMap:new()
local d=a:getTouchPriority()or-2
a.sMap:regMapData(b,a.Panel_map,g.superMapConst.CC_NOTI_TOUCH_MAP,d)
a.Panel_map:addNode(a.sMap)
local e=Logger.showInfo("创建大地图时间消耗:"..(CCDirector:getCurrentTime()-c))
local f=CCDirector:getCurrentTime()
a._proxy:setMapIns(a.sMap)
a.sMap:initMapTiles(a._proxy:getItemsMapObjectsDto())
local h=Logger.showInfo("创建大地图-初始化地块时间消耗:"..(CCDirector:getCurrentTime()-f))
local i=a._proxy:getMapStartPos()
a.map_start_pos=a.sMap:centerPCoor(i,true)
a.sMap:setPosition(a.map_start_pos)
a.sMap:addTouchCamera()
a.sMap:addTouchesEvent()
end
function addSuperMapSmallMapView(a)
local b=a.sMap:getMap()
local c=CCSize(b:getMapWidth(),b:getMapHeight())
local d=ccp(0,0)
a.smView=a.SuperMapSmallMapView:new({mapInstance=a.sMap,mapSize=c})
a.Panel_left_adapter:addChild(a.smView)
local e=a._proxy:getSmallMapScaFactor()
a.sMap:addToTouchCamera(a.smView.Panel_small_screen,true,1/e,a.map_start_pos)
end
function mapTouchHandler(a,b)
local c,d,e=a.SuperMapTimeUtil:getcountDown()
if c<=g.superMapConst.COMPETITION_PHASE.COMPETITION_PREPARE then
g.alertSuspend:showAlert(string.format(lang("translate_3609")))
return
end
if c==g.superMapConst.COMPETITION_PHASE.CONFUSED_PHASE and g.timeManager:getServerTime()>=e then
g.alertSuspend:showAlert(string.format(lang("translate_3610")))
return
end
local f,h=a.userData.userSelfInfo.BaseUserWarInfo:isTouchEnable()
if not f then
g.alertSuspend:showAlert(h)
return
end
local i=b.data
local j=a._proxy:getMapStartPos()
local k=MapCoorDto:new(j)
a.sMap:interfaceWithCoor(k,i)
end
_B(_M,"mapMoveEvent",7934,"onBattleEnd",6078,"playBgMusic",1055,"stopBgMusic",200,"onBuildGuildChange",1516,"pushMainPopData",7870)
function onBattleResult(a,b)
local c=b.data
sendNotification(g.superMapConst.CC_NOTI_GAME_OVER)
if a.Button_start then
a.Button_start:setVisible(false)
end
local d=g.moduleManager.getCurrentSceneName()
if d==g.sceneNameConst.superMapScene then
g.moduleManager.open(g.panelNameConst.superMapGameOverPanel,c)
else
a.gameOverData=c
a.isOpenGameOverPanel=true
end
a.phase,a.startTime,a.countTime=a.SuperMapTimeUtil:getcountDown()
end
function upToTop(a)
if a.isOpenGameOverPanel then
g.moduleManager.open(g.panelNameConst.superMapGameOverPanel,a.gameOverData)
a.isOpenGameOverPanel=false
end
end
_B(_M,"regPushBuildListChange",7074)
function testSpine(a)
a.isWarnEnd=false
local b=CCEGLView:sharedOpenGLView():getFrameSize()
local c=CCEGLView:sharedOpenGLView():getDesignResolutionSize()
local d=CCEGLView:sharedOpenGLView():getScaleX()
local e=d
local f=1
if(c.height<g.config.design_h)then
f=c.height/g.config.design_h
end
local h=g.config.design_w*f*e
local i=g.config.design_h*f*e
local j=b.width/h
local k=b.height/i
local l=a.panel:getContentSize()
local m=ccp(l.width/2,l.height/2)
local n=function()
a.isWarnEnd=true
end
local o=function()
if a.splashScreenEffect then
a.splashScreenEffect:removeFromParentAndCleanup(true)
a.splashScreenEffect=nil
end
end
a.splashScreenEffect=g.uiEffectUtil:playArmature("clanContend_warn_shanping","clanContend_warn_shanping",m,0,a.panel,0,o,nil,1,j,k)
AudioEngine.playEffectByID(793)
local p=function()
if a.warnEffect then
a.warnEffect:removeFromParentAndCleanup(true)
a.warnEffect=nil
end
end
local q=ccp(m.x,m.y+180)
a.warnEffect=g.uiEffectUtil:playArmature("clanContend_warn_gongjiwenzi","clanContend_warn_gongjiwenzi",q,0,a.panel,0,p)
AudioEngine.playEffectByID(792)
local r=a.smView:isVisible()and a.Panel_left_adapter:isVisible()
if r then
a.smView:playEffect(n)
else
if n then n()end
end
end end)
_R("game/modules/superMap/enterView/SuperMapEnterPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapTimeUtil=_RM"superMap.enterView.SuperMapTimeUtil"
SuperMapEnterProxy=_RM"superMap.enterView.SuperMapEnterProxy"
SuperMapConst=_RC"SuperMapConst"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRankcell=_RM"superMap.enterView.cell.SuperMapRankcell"
SuperMapOpponentcell=_RM"superMap.enterView.cell.SuperMapOpponentcell"
_B(_M,"ctor",4617,"getProxy",241,"dataReady",5846,"initData",4240)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_clanContend_main")
a:addWidget(a.layout)
a.lable_week={}
for b=1,5 do
a.lable_week[b]=a.layout:getUIByName(string.format("Label_week_%d",b))
a.lable_week[b]:setText(a.pageData[b])
end
a.buttonArry={}
for c=1,5 do
a.buttonArry[c]=a.layout:getUIByName(string.format("Button_week_%d",c))
local d=a.layout:getUIByName(string.format("Image_tishi%d",c))
d:setVisible(c==a.curPage)
end
a.Panel_rule=a.layout:getUIByName("Panel_rule")
a.Panel_rule:setVisible(false)
a.ruleArry={}
for e=1,3 do
a.ruleArry[e]=a.layout:getUIByName(string.format("Label_rule_%d",e))
a.ruleArry[e]:setText("")
end
a.lable_rank=a.layout:getUIByName("Label_place_num")
a.image_place=a.layout:getUIByName("Image_place_1")
a.lable_name=a.layout:getUIByName("Label_name")
a.image_Icon=a.layout:getUIByName("Image_iconBg")
a.lable_num=a.layout:getUIByName("Label_num")
a.notMatchPanel=a.layout:getUIByName("Image_top_xinxi")
a.notMatch=a.layout:getUIByName("Label_center_xinxi")
a.notMatchPanel:setVisible(false)
a.notQualified=a.layout:getUIByName("Label_bottom_xinxi")
a.notQualified:setVisible(false)
a.countdown=a.layout:getUIByName("Label_daojishi")
a.signBtn=a.layout:getUIByName("Button_baoming")
a.isSign=a.layout:getUIByName("Image_yibaoming")
a.fightBtn=a.layout:getUIByName("Button_fight")
a.onHookBtn=a.layout:getUIByName("Button_onHook")
a.zhousaiPanel=a.layout:getUIByName("Panel_zhousai")
a.label_court=a.layout:getUIByName("Label_court")
a.Image_red=a.layout:getUIByName("Image_red")
a.Image_onHook_red=a.layout:getUIByName("Image_onHook_red")
a.Image_onHook_red:setVisible(g.mainData.superMapData:checkOnHookRedPoint())
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function refreshOnHookRed(a,b)
local c=b.data
a.Image_onHook_red=a.layout:getUIByName("Image_onHook_red")
a.Image_onHook_red:setVisible(g.mainData.superMapData:checkOnHookRedPoint(c))
end
function setSignInfo(a)
local b=g.mainData.superMapData:getMatchConfigDB()
local c=a.proxy:getCondition()
local d={b.total_number,b.total_combat_power,b.sign_in_num}
local e={lang("translate_3618"),lang("translate_3619"),lang("translate_3620")}
for f=1,3 do
a.ruleArry[f]:setText(string.format(e[f],f,c[f],d[f]))
a.layout:getUIByName(string.format("Image_yes_%d",f)):setVisible(c[f]>=d[f])
a.layout:getUIByName(string.format("Image_no_%d",f)):setVisible(c[f]<d[f])
end
end
_B(_M,"setListView",7336,"setSelfRankInfo",7846,"_createTitle",6874)
function refreshUI(a)
local b=a.proxy:getPagePhase(a.curPage)
local c=SuperMapConst.COMPETITION_PHASE
local d=not a.proxy:getIsMonthly(a.curPage)
local e=a.proxy:getRankPlayers(a.curPage)
local f=b==c.COMPETITION_DISPLAY_PHASE and#e>0
a.panel_rank:setVisible(f)
a._listViewRankAdapter:resetData(e)
if f then
a:setSelfRankInfo()
end
local h=a.proxy:getOpponentPlayers()
if not d then
h=a.proxy:getPromotedList()
end
f=false
local i=""
if#h==0 and not d and b~=c.COMPETITION_DISPLAY_PHASE then
i=lang("translate_3621")
f=true
end
if#e==0 and not d and b==c.COMPETITION_DISPLAY_PHASE then
i=lang("translate_3622")
f=true
end
if#e==0 and d and b==c.COMPETITION_DISPLAY_PHASE then
i=lang("translate_3623")
f=true
end
if b==c.NONE_PHASE and d then
i=lang("translate_3624")
f=true
end
a.notMatch:setText(i)
a.notMatchPanel:setVisible(f)
f=false
if#h>0 then
if not d then
f=true
end
if d and b>c.REGISTRATION_PHASE and b<c.COMPETITION_DISPLAY_PHASE then
f=true
end
end
a.panel_opponent:setVisible(f)
a._listViewOpponentAdapter:resetData(h)
local j=lang("ui_4208")
if not d then
j=lang("translate_3625")
end
a.label_epponent:setText(j)
f=b==c.REGISTRATION_PHASE or b==c.PREPARATION_PHASE
local k=b>=c.REGISTRATION_DISPLAY_PHASE and b<c.COMPETITION_DISPLAY_PHASE
and#h==0
a.Panel_rule:setVisible((f or k)and d)
a:_updateTabState()
a.signBtn:setVisible(a.curPhase==c.REGISTRATION_PHASE and not a.proxy:isSign())
a.fightBtn:setVisible(a.curPhase>c.REGISTRATION_DISPLAY_PHASE and a.curPhase<c.COMPETITION_DISPLAY_PHASE)
d=not a.proxy:getIsMonthly(a.proxy:getCurPhase()[4])
f=a.curPhase==c.REGISTRATION_PHASE or a.curPhase==c.REGISTRATION_DISPLAY_PHASE
a.isSign:setVisible(a.proxy:isSign()and f and d)
a:setSignInfo()
a.zhousaiPanel:setVisible(not a.proxy:getIsMonthly(a.curPage))
j=lang("ui_4209")
local l=g.mainData.superMapData:getBfIndex(a.curPage)
if l then
j=string.format(lang("translate_3626"),l)
end
a.label_court:setText(j)
end
_B(_M,"createTabSound",7338)
function createEventTable(a)
local b={}
b["Button_baoming"]=function()
a.proxy:sendSign()
end
b["Button_fight"]=function()
g.mainData.superMapData:setCurPage()
a.proxy:sendMatch()
a.curPage=a.proxy:getRoundSession()
a:refreshUI()
end
b["Button_shuoming"]=function()
g.moduleManager.open(g.panelNameConst.introductionPanel,109)
end
b["Button_liucheng"]=function()
a.proxy:sendPromoted()
end
b["Button_rewardPreview"]=function()
g.moduleManager.open(g.panelNameConst.superMapRewardViewPanel)
end
b["Button_back"]=function()
a:close()
end
b["Button_zhanbao"]=function()
g.moduleManager.open(g.panelNameConst.superMapFightReportTeamPanel,a.curPage)
end
b["Button_onHook"]=function()
a.proxy:getOnHookInfo(function(a)
g.moduleManager.open(g.panelNameConst.superMapOnHookPanel,a)
end)
end
for c=1,5 do
b[string.format("Button_week_%d",c)]=function()
a.curPage=c
g.mainData.superMapData:setCurPage(a.curPage)
local b=a.proxy:getPagePhase(a.curPage)
if b==SuperMapConst.COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE then
a.proxy:sendGuildRankList(c,function()
a:refreshUI()
end)
elseif a.proxy:getIsMonthly(a.curPage)then
a.proxy:sendGuildPromotedList(function()
a:refreshUI()
end)
else
a:refreshUI()
end
end
end
b["Image_iconBg"]=function()
a.proxy:openMapLegionInfo(a.proxy:getSelfRankInfo(a.curPage),false)
end
return b
end
_B(_M,"_updateTabState",6434,"initTimer",7229,"setTaskRpState",1627,"_addNoter",5547,"_removeNoter",4611,"removeListView",4259,"dispose",4350,"getName",478) end)
_R("game/modules/superMap/enterView/SuperMapEnterProxy",function(...) module(...,_SC"BaseProxy",_PS)
SuperMapTimeUtil=_RM"superMap.enterView.SuperMapTimeUtil"
SuperMapConst=_RC"SuperMapConst"
LegionCrossServerConst=_RC"LegionCrossServerConst"
_ins=nil
_B(_M,"ins",951,"essentialData",684,"ctor",223,"getPageData",245,"getRoundSession",728,"getIsMonthly",749,"getPagePhase",4885,"getCurPhase",244,"getSelfRankInfo",1378,"getRankPlayers",1377,"getOpponentPlayers",916,"getPromotedList",919,"getCondition",917)
function sendPromoted(a,b)
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_GRTPROMOTED,function(a,b)
g.moduleManager.open(g.panelNameConst.superMapSchedulePanel,a)
end,{})
end
function sendSign(a,b)
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_REGISTER,function(a,b)
if a.ret=="no_permission"then
return g.alertSuspend:showAlert(lang("translate_3612"))
end
g.mainData.superMapData:setCondition(a.limit)
if a.ret=="limit"then
return g.alertSuspend:showAlert(lang("translate_3613"))
end
if a.ret=="have_reg"then
g.alertSuspend:showAlert(lang("translate_3614"))
g.mainData.superMapData:setIsSign()
end
if a.ret=="ok"then
g.alertSuspend:showAlert(lang("translate_3615"))
g.mainData.superMapData:setIsSign()
end
sendNotification(g.noteConst.NOTE_CROSSGUILDWAR_RNTER_REFRESH)
end,{})
end
_B(_M,"sendMatch",4882)
function sendGuildRankList(a,b,c)
if#g.mainData.superMapData:getRankList(b)>0 then
c()
return
end
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_GUILDRANK,function(a,d)
g.mainData.superMapData:setRankList(a.rank_list,b)
g.mainData.superMapData:setBfIndex(a.bf_index,b)
c()
end,{tonumber(b)})
end
function sendGuildPromotedList(a,b)
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_GRTPROMOTED,function(a,c)
g.mainData.superMapData:setPromotedList(a)
b()
end,{})
end
_B(_M,"getOnHookInfo",6397,"getOnHookSortData",5977)
function sendReceiveOnHook(a,b)
g.network:sendMsg(
g.netConst.CS_CC_RECEIVE_PORCEED,
function(a,c)
if a.build_code==3 then
if b then b(a)end
else
if a.build_code==1 then
g.alertSuspend:showAlert(lang("translate_3765"))
elseif a.build_code==2 then
g.alertSuspend:showAlert(lang("translate_3766"))
end
end
end
)
end
_B(_M,"getOnHookRewardData",8136,"isSign",918,"canJoin",915,"openMapLegionInfo",7424) end)
_R("game/modules/superMap/enterView/SuperMapEnterSelectPanel",function(...) module(...,_SU"BasePanel",_PS)
function ctor(a,b,c)
super.ctor(a,b)
a:initlayout()
a:setOutSideClose(true,false)
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_clan_cross_server_choose")
a:addWidget(a.layout)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function createTabSound(a)
local b={}
b["Button_type1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_type2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_type3"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_type4"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_type1"]=function()
if g.mainData.userdata.cross_guild_war_close then
return g.alertSuspend:showAlert(lang("openfunc_1"))
end
g.moduleManager.open(g.panelNameConst.superMapEnterPanel)
end
b["Button_type2"]=function()
if g.mainData.userdata.cross_guild_war_dev_close then
return g.alertSuspend:showAlert(lang("translate_3810"))
end
g.moduleManager.open(g.panelNameConst.superMapBrawlEnterPanel)
end
b["Button_type3"]=function()
if g.mainData.userdata.cross_guild_war_dev_close then
return g.alertSuspend:showAlert(lang("translate_3902"))
end
g.moduleManager.open(g.panelNameConst.superMapScuffleEnterPanel)
end
b["Button_type4"]=function()
if g.mainData.userdata.fodder_battle_close then
return g.alertSuspend:showAlert(lang("translate_4559"))
end
local b=require("game.modules.fodderBattle.enterView.SuperMapTimeUtil")
if not b:isFodderOpen()then
return g.alertSuspend:showAlert(lang("translate_4559"))
end
g.moduleManager.open(g.panelNameConst.superMapFodderBattleEnterPanel)
a:close()
end
return b
end
_B(_M,"dispose",224)
function getName(a)return g.panelNameConst.superMapEnterSelectPanel end end)
_R("game/modules/superMap/enterView/SuperMapLegionInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapLegionInfoProxy=_RM"superMap.enterView.SuperMapLegionInfoProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapLegionInfocell=_RM"superMap.enterView.cell.SuperMapLegionInfocell"
SuperMapConst=_RC"SuperMapConst"
_B(_M,"ctor",5477,"getProxy",242,"dataReady",1287)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_clanContend_paihang_juntuan_xiangqing")
a:addWidget(a.layout)
local b=a.layout:getUIByName("Label_name_zhi")
b:setText(a.data.guild_name)
local c=a.layout:getUIByName("Label_zhanli_zhi")
c:setText(g.util.dealNumToWanStr(tonumber(a.data.fight_force)))
local d=a.layout:getUIByName("Label_level_zhi")
d:setText(a.data.guild_level)
local e=a.layout:getUIByName("Label_qufu")
e:setText(string.format("[s%d]",a.data.guild_sid%10000))
local f=a.layout:getUIByName("Image_juntuan_tx")
local h=a.data.guild_icon or 0
local i=g.databaseManager.clanIconReader:getIconPathById(h)
f:loadTexture(i)
a.ListView_player=a.layout:getUIByName("ListView_juntuan_chengyuan")
a._listViewPlayerAdapter=ListViewWithBaseCellAdapter:new()
a._listViewPlayerAdapter:regUI(a.ListView_player,SuperMapLegionInfocell,80,10,1,400,0)
local j=g.mainData.superMapData:getLegionInfo()
for k,l in ipairs(j)do
l.guild_name=a.data.guild_name
end
a._listViewPlayerAdapter:resetData(j)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabSound",533,"createEventTable",533,"addNoter",2,"removeNoter",2,"dispose",2943,"getName",482) end)
_R("game/modules/superMap/enterView/SuperMapLegionInfoProxy",function(...) module(...,_SC"BaseProxy",_PS)
SuperMapTimeUtil=_RM"superMap.enterView.SuperMapTimeUtil"
SuperMapConst=_RC"SuperMapConst"
_ins=nil
_crossGuildId=nil
_B(_M,"ins",951,"ctor",223)
function _moduleRequestMethodName(a)return g.netConst.CS_CROSSGUILDWAR_JOINMEMBERLIST end
function parseData(a,b)g.mainData.superMapData:setLegionInfo(b)end
function _moduleRequestArgs(a)
local b=SuperMapTimeUtil:getCurPhases()[4]
local c=SuperMapTimeUtil:getcountDown()
local d=b
if c==SuperMapConst.COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE and SuperMapTimeUtil:getIsMonthly(b)then
d=d-1
end
if c==SuperMapConst.COMPETITION_PHASE.PREPARATION_PHASE and not SuperMapTimeUtil:getIsMonthly(b)then
d=d-1
end
local e=g.mainData.superMapData:getCurPage()or d
return{e,a._crossGuildId}
end
_B(_M,"setRequestArgs",197) end)
_R("game/modules/superMap/enterView/SuperMapOnHookPanel",function(...) module(...,_SU"BasePanel",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapEnterProxy=_RM"superMap.enterView.SuperMapEnterProxy"
SuperMapOnHookCell=_RM"superMap.enterView.cell.SuperMapOnHookCell"
SuperMapOnHookRewardCell=_RM"superMap.enterView.cell.SuperMapOnHookRewardCell"
SuperMapTimeUtil=_RM"superMap.enterView.SuperMapTimeUtil"
_B(_M,"getName",484,"addNoter",2,"removeNoter",2,"ctor",6485,"dataReady",2357,"loadRes",2,"removeRes",2,"_initLayout",5882)
function createTabEvent(a)
local b={}
b["Button_receive"]=function()
local b=g.timeManager:getServerTime()
a.limitReciveTime=a.beginAccTime+a.minAccTime
if b<a.limitReciveTime then
local c=string.format(lang("translate_3759"),g.timeUtil:getTimeString(a.limitReciveTime-b))
g.alertSuspend:showAlert(c)
return
end
local d=function(b)
a.beginAccTime=b.start_time
a.buildInfo=b.build_info
local c=b.reward
g.rewardManager:addRewardsByFixTb(c,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)
a:refreshRewardListView(b)
sendNotification(g.superMapConst.CC_NOTE_REFRESH_ONHOOK_RED,b)
a:updateTimer()
a:close()
end
a.proxy:sendReceiveOnHook(d)
end
return b
end
_B(_M,"createTabSound",1962,"initPanel",5026,"initReward",7164,"refreshPanel",159,"initListView",4534,"cellCreaterFunc",1796,"refreshListView",3705,"initRewardListView",4535,"cellCreaterRewardFunc",1797,"refreshRewardListView",6155,"updateTimer",3979,"updateTimeInfo",6421,"addTime",5568,"_lessTimerChangeFunc",8085,"_lessTimerComplete",168,"removeTime",2120,"dispose",5596) end)
_R("game/modules/superMap/enterView/SuperMapSchedulePanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapEnterProxy=_RM"superMap.enterView.SuperMapEnterProxy"
SuperMapTimeUtil=_RM"superMap.enterView.SuperMapTimeUtil"
_B(_M,"ctor",4812,"getProxy",241,"dataReady",1287,"initlayout",7899,"_createTitle",6740,"createTabSound",533,"createEventTable",533,"dispose",224,"getName",488) end)
_R("game/modules/superMap/enterView/SuperMapTimeUtil",function(...) module(...,_PS)
SuperMapConst=_RC"SuperMapConst"
config=g.mainData.superMapData:getMatchConfigDB()
SECONEDS_DAY=24*3600
phaseArry=nil
sessionPhasesArry=nil
_B(_M,"getRoundAndBeiginTime",5664,"getTotalSession",195,"getIsMonthly",946,"getCurSessionPhases",2305,"getSessionPhases",6620,"getCurPhases",5820,"getAllPhases",1481)
function reBuildPhase(a)
local b=0
local c={}
local d=nil
local e=config.enter_battlefield
local f=config.protected_mode
local g=config.last_days
local h=SuperMapConst.COMPETITION_PHASE
local i,j=a:_getPhaseRange(config.process[1],1)
for k,l in ipairs(config.week_battle_day)do
i,j=a:_getPhaseRange(config.process[1],l)
if k<#config.week_battle_day then
table.insert(c,{b,i,h.PREPARATION_PHASE,k})
table.insert(c,{i,j,h.REGISTRATION_PHASE,k})
end
i,j=a:_getPhaseRange(config.process[2],l)
if k==#config.week_battle_day then
i=b
end
table.insert(c,{i,j-e,h.REGISTRATION_DISPLAY_PHASE,k})
table.insert(c,{j-e,j,h.COMPETITION_PREPARE,k})
i,j=a:_getPhaseRange(config.process[3],l)
table.insert(c,{i,i+f,h.PROTECT_PHASE,k})
table.insert(c,{i+f,j,h.CONFUSED_PHASE,k})
b=j
end
table.insert(c,{j,g*SECONEDS_DAY,h.COMPETITION_DISPLAY_PHASE,#config.week_battle_day})
return c
end
_B(_M,"_getPhaseRange",4965,"getcountDown",7459,"getPageData",6244,"getOnhookPageData",7264) end)
_R("game/modules/superMap/enterView/cell/SuperMapLegionInfocell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapEnterProxy=_RM"superMap.enterView.SuperMapEnterProxy"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",2351,"setData",6991,"setHeadImage",7012,"initLayout",6775,"createTabSound",1987,"createEventTable",5899,"dispose",224) end)
_R("game/modules/superMap/enterView/cell/SuperMapOnHookCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapEnterProxy=_RM"superMap.enterView.SuperMapEnterProxy"
TemplateItem=_RS"item.TemplateItem"
_B(_M,"ctor",3061,"getProxy",241,"createEventTable",533,"createTabSound",533,"addResCache",2539,"removeResCache",2541,"initLayout",5362,"setData",2021,"updateCell",8063,"setReNodeState",2,"dispose",997) end)
_R("game/modules/superMap/enterView/cell/SuperMapOnHookRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapEnterProxy=_RM"superMap.enterView.SuperMapEnterProxy"
_B(_M,"ctor",3060,"getProxy",241,"addNoter",1467,"removeNoter",2831,"createEventTable",533,"createTabSound",533,"initLayout",6388,"setData",5901,"initCell",6702,"updateItemNum",5700,"updateCell",5147,"dispose",3669) end)
_R("game/modules/superMap/enterView/cell/SuperMapOpponentcell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapEnterProxy=_RM"superMap.enterView.SuperMapEnterProxy"
_B(_M,"ctor",2351,"setData",7305,"_createTitle",6874,"initLayout",6774,"createTabSound",1987,"createEventTable",3497,"dispose",224) end)
_R("game/modules/superMap/enterView/cell/SuperMapRankcell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapEnterProxy=_RM"superMap.enterView.SuperMapEnterProxy"
_B(_M,"ctor",2351,"setData",7929,"_createTitle",6874,"initLayout",7273,"createTabSound",1987,"createEventTable",3222,"dispose",224) end)
_R("game/modules/superMap/mapView/cells/BaseSuperMapBuildEffectCell",function()return function(...) module(...,_SU"BaseUI",_PS)
local BASE_RES={
"clanContend/clanContend_dabenying1",
"clanContend/clanContend_dabenying2",
"clanContend/clanContend_fanghuzhao",
"clanContend/clanContend_dadou",
"clanContend/clanContend_xjmudidi1",
"clanContend/clanContend_xjmudidi2",
"clanContend/clanContend_shengli",
}
_uiJsonName="UI_clanContend_myEffect"
_constKey="superMapConst"
_mapDataKey="superMapMapData"
_proPhaseName="PROTECT_PHASE"
_refreshProOnSpine=true
_hasForbidRes=false
_hasFlagPanel=false
_hasLockPanel=false
_flagPhaseGte=false
_listenPosChange=false
_listenRoundChange=false
_listenGemChange=false
_B(_M,"createInstance",239,"ctor",2550)
function getProxy(a)return a.SuperMapMapProxy:ins()end
_B(_M,"createEventTable",37,"createTabSound",37)
function _getConst(a)return g[a._constKey]end
function _getMapData(a)return g.mainData[a._mapDataKey]end
function loadRes(a)
for b,c in ipairs(BASE_RES)do
g.assetManager:loadRes(c)
end
if a._hasForbidRes then
g.assetManager:loadRes("clanContend/clanContend_forbid")
end
end
function removeRes(a)
for b,c in ipairs(BASE_RES)do
g.assetManager:removeRes(c)
end
if a._hasForbidRes then
g.assetManager:removeRes("clanContend/clanContend_forbid")
end
end
function _safeUnreg(a,b)
if b and hasNotification(b,a)then
removeNotification(b,a)
end
end
function addNoter(a)
local b=a:_getConst()
regNotification(b.CC_NOTI_PHASE_CHANGE,a.onPhaseChange,a)
if a._listenRoundChange then
regNotification(b.CC_NOTE_ROUND_CHANGE,a.onRoundChange,a)
end
regNotification(b.CC_PUSH_BUILD_BATTLE_BEGIN,a.onBattleChange,a)
regNotification(b.CC_PUSH_BUILD_BATTLE_END,a.onBattleChange,a)
regNotification(b.CC_PUSH_USER_STATE_CHANGE,a.onStateChange,a)
regNotification(b.CC_PUSH_BUILD_GUILD_CHANGE,a.onBuildListChange,a)
if a._listenPosChange then
regNotification(b.CC_PUSH_USER_POS_CHANGE,a.refreshSpine,a)
end
if a._listenGemChange then
regNotification(b.CC_PUSH_USER_GEMNUM_CHANGE,a.refreshGemGroupEffect,a)
end
end
function removeNoter(a)
local b=a:_getConst()
a:_safeUnreg(b.CC_NOTI_PHASE_CHANGE)
if a._listenRoundChange then
a:_safeUnreg(b.CC_NOTE_ROUND_CHANGE)
end
a:_safeUnreg(b.CC_PUSH_BUILD_BATTLE_BEGIN)
a:_safeUnreg(b.CC_PUSH_BUILD_BATTLE_END)
a:_safeUnreg(b.CC_PUSH_USER_STATE_CHANGE)
a:_safeUnreg(b.CC_PUSH_BUILD_GUILD_CHANGE)
if a._listenPosChange then
a:_safeUnreg(b.CC_PUSH_USER_POS_CHANGE)
end
if a._listenGemChange then
a:_safeUnreg(b.CC_PUSH_USER_GEMNUM_CHANGE)
end
end
function initLayout(a)
a.panel=g.baseJsonUI:new(a._uiJsonName)
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.Panel_shengli=a.panel:getUIByName("Panel_shengli")
a.Panel_qianwangdiying=a.panel:getUIByName("Panel_qianwangdiying")
a.Panel_qianwangwoying=a.panel:getUIByName("Panel_qianwangwoying")
a.Panel_dadou=a.panel:getUIByName("Panel_dadou")
a.Panel_baohuzhao=a.panel:getUIByName("Panel_baohuzhao")
a.Panel_dabenying_all=a.panel:getUIByName("Panel_dabenying_all")
a.Panel_dabenying=a.panel:getUIByName("Panel_dabenying")
a.Panel_dabenyingMy_all=a.panel:getUIByName("Panel_dabenyingMy_all")
a.Panel_dabenyingMy=a.panel:getUIByName("Panel_dabenyingMy")
a.Panel_build_spine=a.panel:getUIByName("Panel_build_spine")
a.Label_desMy=a.panel:getUIByName("Label_desMy")
a.Label_des=a.panel:getUIByName("Label_des")
if a._hasFlagPanel then
a.Panel_flag=a.panel:getUIByName("Panel_flag")
end
if a._hasLockPanel then
a.Panel_lock=a.panel:getUIByName("Panel_lock")
end
end
_B(_M,"setData",3728,"updateCell",161)
function createSpine(a)
local b=a.itemData:getDb()
local c=b.build_spine
if c then
local d=string.format("%s/superMap/%s.json",g.resPathConst.SpineRes,c)
local e=string.format("%s/superMap/%s.atlas",g.resPathConst.SpineRes,c)
a.build_spine=g.spineSpriteManager:_getSpineSprite(d,e,1)
a.Panel_build_spine:addChild(a.build_spine)
a.build_spine:playAnimation("LIHUI",true)
end
if a._hasFlagPanel and a.SuperMapTimeUtil then
local f=a.SuperMapTimeUtil:getcountDown()
local h=a:_getConst().COMPETITION_PHASE.COMPETITION_BRAWL_PHASE
local i=a._flagPhaseGte and(f>=h)or(f==h)
if a.itemData:isShowFlag()and i then
local j=string.format("%s/superMap/clanContend_flag.json",g.resPathConst.SpineRes)
local k=string.format("%s/superMap/clanContend_flag.atlas",g.resPathConst.SpineRes)
a.build_flag=g.spineSpriteManager:_getSpineSprite(j,k,1)
a.Panel_flag:addChild(a.build_flag)
a.build_flag:playAnimation("LIHUI",true)
end
end
end
function onPhaseChange(a,b)a:refreshProEffect(b.data.nowPhase)end
function onBattleChange(a)a:refreshFightEffect()end
function onStateChange(a,b)
local c=b.data.uid
local d=b.data.oldSt
local e=b.data.newSt
local f=a:_getConst().EGuildWarUserState
if d==f.GWUS_MARCH or e==f.GWUS_MARCH or e==f.GWUS_DEF_ATK then
local g=a:_getMapData():getUserData()
if c==g.userSelfInfo.BaseUserInfo.Uid then
a:refreshMarchEffect(e)
end
end
end
function onBuildListChange(a,b)
for c,d in ipairs(b.data)do
if d.add and next(d.add)then
if d.add.guildId==a.itemData.GuildId and d.add.buildId==a.itemData.BuildId then
a:refreshVictoryEffect()
a:refreshHomeEffect()
end
end
end
end
function refreshSpine(a)
a:refreshHomeEffect()
if a._refreshProOnSpine and a.SuperMapTimeUtil then
a:refreshProEffect(a.SuperMapTimeUtil:getcountDown())
end
a:refreshFightEffect()
local b=a:_getMapData():getUserData()
a:refreshMarchEffect(b.userSelfInfo.BaseUserWarInfo.State)
end
_B(_M,"refreshVictoryEffect",6486)
function refreshMarchEffect(a,b)
local c,d=false,false
local e=a:_getMapData():getUserData()
local f=e.userSelfInfo
local h=f.BaseUserWarInfo.BaseMarch.CurrentBuildId
local i=f.BaseUserWarInfo.BaseMarch.TargetBuildId
local j=a:_getConst().EGuildWarUserState
if b==j.GWUS_MARCH and i==a.itemData.BuildId then
c=true
d=a.itemData.GuildId==f.BaseUserInfo.GuildId
end
a.Panel_qianwangdiying:setVisible(false)
a.Panel_qianwangwoying:setVisible(false)
if c then
if not a.marchEffectSelf then
a.marchEffectSelf=g.uiEffectUtil:playArmature("clanContend_xjmudidi2","clanContend_xjmudidi2",ccp(0,0),0,a.Panel_qianwangwoying,0)
end
if not a.marchEffectOther then
a.marchEffectOther=g.uiEffectUtil:playArmature("clanContend_xjmudidi1","clanContend_xjmudidi1",ccp(0,0),0,a.Panel_qianwangdiying,0)
end
a.Panel_qianwangwoying:setVisible(d)
a.Panel_qianwangdiying:setVisible(not d)
end
if b==j.GWUS_DEF_ATK and h==a.itemData.BuildId then
if not a.marchEffectSelf then
a.marchEffectSelf=g.uiEffectUtil:playArmature("clanContend_xjmudidi2","clanContend_xjmudidi2",ccp(0,0),0,a.Panel_qianwangwoying,0)
end
a.Panel_qianwangwoying:setVisible(true)
end
end
_B(_M,"refreshFightEffect",5834)
function refreshProEffect(a,b)
a.Panel_baohuzhao:setVisible(false)
if a.itemData:isHomeBuild()and a.itemData.InitGuildId==a.itemData.GuildId and a.itemData.InitGuildId~=0 then
local c=b==a:_getConst().COMPETITION_PHASE[a._proPhaseName]
if c then
if not a.proEffect then
a.proEffect=g.uiEffectUtil:playArmature("clanContend_fanghuzhao","clanContend_fanghuzhao",ccp(0,0),0,a.Panel_baohuzhao,0)
end
elseif a.proEffect then
a.proEffect:removeFromParentAndCleanup(true)
a.proEffect=nil
end
a.Panel_baohuzhao:setVisible(c)
end
end
function refreshHomeEffect(a)
a.Panel_dabenying_all:setVisible(false)
a.Panel_dabenyingMy_all:setVisible(false)
if a.itemData:isHomeBuild()and a.itemData.InitGuildId==a.itemData.GuildId and a.itemData.InitGuildId~=0 then
a.guildsData=a:_getMapData().guildsData
local b=a.guildsData:getGuildInfoById(a.itemData.GuildId)
local c=b.GuildName or""
local d=b.ServerId%10000 or""
local e=string.format("%s[s%s]",c,d)
if a.item:isSelfGuild()then
if not a.homeEffectSelf then
a.homeEffectSelf=g.uiEffectUtil:playArmature("clanContend_dabenying1","clanContend_dabenying1",ccp(0,0),0,a.Panel_dabenyingMy,0)
end
a.Panel_dabenyingMy_all:setVisible(true)
a.Panel_dabenying_all:setVisible(false)
a.Label_desMy:setText(e)
else
if not a.homeEffectOther then
a.homeEffectOther=g.uiEffectUtil:playArmature("clanContend_dabenying2","clanContend_dabenying2",ccp(0,0),0,a.Panel_dabenying,0)
end
a.Panel_dabenyingMy_all:setVisible(false)
a.Panel_dabenying_all:setVisible(true)
a.Label_des:setText(e)
end
end
end
_B(_M,"onMapScaling",3770,"disposeEffect",2245,"disposeSpine",1303,"dispose",2533) end end,true)
_R("game/modules/superMap/mapView/cells/SuperMapBuildEffectCell",function(...) module(...,_SM"superMap.mapView.cells.BaseSuperMapBuildEffectCell",_PS)
SuperMapMapProxy=_RM"superMap.mapView.mapProxy.SuperMapMapProxy"
SuperMapTimeUtil=_RM"superMap.enterView.SuperMapTimeUtil"
_uiJsonName="UI_clanContend_myEffect"
_constKey="superMapConst"
_mapDataKey="superMapMapData"
_proPhaseName="PROTECT_PHASE" end)
_R("game/modules/superMap/mapView/cells/SuperMapClickBuildingBattleCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
_B(_M,"ctor",1015,"initLayout",7932,"createTabEvent",7233,"createTabSound",3381,"setData",8396,"setMoreData",4658,"setMoreDataDto",7409,"setCityHead",6684,"_removeCityHead",2241,"setHeadImageLeft",6977,"setHeadImageRight",6978,"_removeHeadImage",2243,"_removeHeadImageRight",2244,"addTime",6188,"_lessTimerChangeFunc",1051,"_lessTimerComplete",168,"removeTime",2120,"dispose",2535) end)
_R("game/modules/superMap/mapView/cells/SuperMapClickBuildingCell1_2",function(...) module(...,_SU"BaseListViewCell",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",1015,"initLayout",6487,"setData",7981,"setCityHead",7044,"_removeCityHead",2241,"setHeadImageLeft",6995,"setHeadImageRight",6996,"_removeHeadImage",2243,"_removeHeadImage2",2244,"addTime",6189,"_lessTimerChangeFunc",1051,"_lessTimerComplete",168,"removeTime",2120,"dispose",2534) end)
_R("game/modules/superMap/mapView/cells/SuperMapClickBuildingCell2_2",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
SuperMapMapProxy=_RM"superMap.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"dispose",970,"ctor",2397,"initLayout",7850,"createTabEvent",5863,"createTabSound",1941,"setData",8067,"setBtnState",7904,"setUserState",6572,"_removeHeadImage",2243,"setHeadImage",6312) end)
_R("game/modules/superMap/mapView/cells/SuperMapClickBuildingInfoCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
SuperMapMapProxy=_RM"superMap.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"dispose",970,"ctor",2397,"initLayout",7639,"setData",7931,"setUserState",5315,"setBtnState",7903,"setHeadImage",6285,"_removeHeadImage",2243,"createTabEvent",7397,"setMoreData",7678,"createTabSound",3379) end)
_R("game/modules/superMap/mapView/cells/SuperMapEnemyAttackCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"dispose",970,"ctor",2718,"initLayout",5363,"setData",7663,"setHeadImage",6869,"_removeHeadImage",2243,"createTabEvent",5657,"createTabSound",1925) end)
_R("game/modules/superMap/mapView/cells/SuperMapFightReportPersonCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
SuperMapMapProxy=_RM"superMap.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"ctor",2415,"initLayout",5355,"createTabEvent",4553,"playFightReport",7720,"createTabSound",1327,"setData",7040,"setAtkIsSelfData",8311,"_removeHeadImage",1601,"getAttackerOrDefenderByType",2304,"getVictoryOrDefeatByType",3111,"setHeadImage",6353) end)
_R("game/modules/superMap/mapView/cells/SuperMapFightReportTeamCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",1015,"initLayout",5359,"setData",6955,"setHeadImage",6869,"_removeHeadImage",2243,"createTabEvent",4003,"createTabSound",1981) end)
_R("game/modules/superMap/mapView/cells/SuperMapItemInfoCell",function(...) module(...,_SU"BaseUI",_PS)
SuperMapMapProxy=_RM"superMap.mapView.mapProxy.SuperMapMapProxy"
SuperMapTimeUtil=_RM"superMap.enterView.SuperMapTimeUtil"
_B(_M,"createInstance",239,"ctor",2550,"getProxy",243,"createEventTable",533,"createTabSound",533,"loadRes",2,"removeRes",2,"addNoter",3466,"removeNoter",5041,"initLayout",7062,"setData",5903,"initCell",2,"updateCell",180,"updateCityInfo",7734,"updateOccupied",7302,"updateBlood",5208,"dispose",1684) end)
_R("game/modules/superMap/mapView/cells/SuperMapRankCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapProxy=_RM"superMap.SuperMapProxy"
FormationProxy=_RM("formation.FormationProxy"):ins()
HeroFormationInfo=_RS"heroOther.HeroFormationInfo"
SuperMapEnterProxy=_RM"superMap.enterView.SuperMapEnterProxy"
HeadIcon=_RU"headIcon.headIcon"
_lst_is_send=nil
_B(_M,"dispose",976,"ctor",8361,"setData",4317,"_refreshContent",7535,"getTexturePath",2045,"getRankIconPath",2044,"getContentPanel",734,"refreshContent",8373,"setHeadImage",6967,"_removeHeadImage",2243,"clearData",134,"headHanlder",7067,"onGetFormation",5782,"setSelected",1641,"cancelSelected",1640,"bgHandler",7192,"createTabSound",1987,"createEventTable",4207,"getGuideBtn",43,"regGuideNextStepCb",562,"guideNextStep",2117) end)
_R("game/modules/superMap/mapView/cells/SuperMapRanklistTabCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapProxy=_RM"superMap.SuperMapProxy"
function ctor(a)
super.ctor(a)
a.proxy=SuperMapProxy:ins()
a.tabName={lang("ui_2645"),lang("ui_2643")}
a:init()
end
_B(_M,"init",6387,"setSelected",3787,"cancelSelected",3788,"setData",4316,"btnHandler",2955,"createEventTable",2629,"createTabSound",1958) end)
_R("game/modules/superMap/mapView/cells/SuperMapRewardViewCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapProxy=_RM"superMap.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRewardViewItemCell=_RM"superMap.mapView.cells.SuperMapRewardViewItemCell"
_B(_M,"ctor",3058,"initLayout",3439,"setData",4226,"initList",4838,"_cellBenefitCreater",4097,"_refreshContent",6922) end)
_A("game/modules/superMap/mapView/cells/SuperMapRewardViewItemCell","game/modules/fodderBattle/mapView/cells/SuperMapRewardViewItemCell")
_R("game/modules/superMap/mapView/cells/SuperMapTaskCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapProxy=_RM"superMap.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRewardViewItemCell=_RM"superMap.mapView.cells.SuperMapRewardViewItemCell"
_B(_M,"ctor",3059,"initlayout",7063,"setData",6974,"initList",4838,"_cellBenefitCreater",4097,"createTabEvent",6469,"createTabSound",1316,"setBtnState",7337) end)
_R("game/modules/superMap/mapView/mapComponent/RouteFinder",function(...) module(...,_SU"BaseUI",_PS)
MAP_NPC="common/qimaxiaobing_hei"
MAP_XJD1="clanContend/clanContend_xjdian1"
MAP_XJD2="clanContend/clanContend_xjdian2"
_B(_M,"ctor",6758,"_intData",7804,"_linAction",7838)
function _creatLine(a)
g.assetManager:loadRes(MAP_NPC)
g.assetManager:loadRes(MAP_XJD1)
g.assetManager:loadRes(MAP_XJD2)
local b="jsonUI/publicSource/icon/public_line_emery.png"
local c={"clanContend_xjdian1","clanContend_xjdian1"}
if a.isSelfGuild then
b="jsonUI/publicSource/icon/public_line_my.png"
c={"clanContend_xjdian2","clanContend_xjdian2"}
end
if a.isSelf then
b="jsonUI/publicSource/icon/public_line_my.png"
c={"qimaxiaobing_hei","clanContend_xjdian2"}
end
local d=math.floor(a.totalSize/a.gap)+1
local e=CCSpriteBatchNode:create(b)
for f=1,d do
local h=CCSprite:createWithTexture(e:getTexture())
local i=(f-1)*a.gap
h:setPosition(ccp(i,0))
h:setAnchorPoint(ccp(0,0))
e:addChild(h)
a.arrowArry[#a.arrowArry+1]=h
end
a:addNode(e)
a.dot={}
local j={0,a.totalSize}
for k=1,2 do
a.dot[k]=CCArmature:create(c[k])
local l=a.dot[k]:getAnimation()
local m=1
local n=0
if a.isSelf and k==1 then
l:play("MOVE1")
if a.ep.x<a.sp.x then
m=-1
n=15
end
else
l:play(c[k])
end
a.dot[k]:setPosition(ccp(j[k],0+n))
a.dot[k]:setScaleY(m)
a.dot[k]:setAnchorPoint(ccp(0.5,0))
a:addNode(a.dot[k])
end
a.dot[1]:setZOrder(2)
end
function startForward(a,b)a.totalSize=a.v*b end
_B(_M,"dispose",5312,"createInstance",239) end)
_R("game/modules/superMap/mapView/mapComponent/SuperMapBtnsItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapProxy=_RM"superMap.SuperMapProxy"
SuperMapTimeUtil=_RM"superMap.enterView.SuperMapTimeUtil"
SuperMapConst=_RC"SuperMapConst"
_B(_M,"createInstance",239,"dispose",973,"ctor",5091,"_addNoter",1466,"_removeNoter",2830,"initLayout",5952,"setTaskRpState",1627,"setCurPhase",6297)
function createTabEvent(a)
local b={}
b["Button_buzhen"]=function(...)g.moduleManager.open(g.sceneNameConst.formationScene,nil,true)end
b["Button_paihang"]=function(...)g.moduleManager.open(g.panelNameConst.superMapRankPanel)end
b["Button_zhanbao"]=function(...)g.moduleManager.open(g.panelNameConst.superMapFightReportTeamPanel)end
b["Button_jiangli"]=function(...)g.moduleManager.open(g.panelNameConst.superMapRewardViewPanel)end
b["Button_guize"]=function(...)g.moduleManager.open(g.panelNameConst.introductionPanel,109)end
b["Button_task"]=function(...)g.moduleManager.open(g.panelNameConst.superMapTaskPanel)end
return b
end
_B(_M,"createTabSound",5609,"isShow",1343,"moveHide",6291) end)
_R("game/modules/superMap/mapView/mapComponent/SuperMapBuilderEffectCpt",function(...) module(...,_SU"BaseUI",_PS)
SuperMapBuildEffectCell=_RM"superMap.mapView.cells.SuperMapBuildEffectCell"
_B(_M,"ctor",2671,"initData",2765,"initCpt",150,"refreshCpt",2,"initEffectCell",7497,"onMapScaling",3644,"clearEffectNodes",3982,"dispose",977) end)
_R("game/modules/superMap/mapView/mapComponent/SuperMapChatItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapConst=_RC"SuperMapConst"
ChatProxy=_RM("chat.ChatProxy"):ins()
CHATCONST=g.chatConst
RichTextConst=g.richTextConst
_SIZECONST={w=220,h=54}
POSCONST={
YUYINFRAME={
x=88,
y=-15,
width=g.config.fixSize.width,
height=22
}
}
MSGLENGTH=18
_B(_M,"createInstance",239,"dispose",1747,"ctor",7137,"setCurPhase",3649,"initLayout",5953,"onReceiveMainMSG",5712,"setChatInfo",6872,"setMessage",8009)
function createTabEvent(a)
local b={}
b["Image_liaotian_bg"]=function()g.moduleManager.open(g.panelNameConst.chatPanel,{channel=g.chatConst.CHAT_TAB_SUPER_MAP})end
return b
end
_B(_M,"createTabSound",1989,"isShow",1343,"moveHide",6294) end)
_R("game/modules/superMap/mapView/mapComponent/SuperMapItemInfoCpt",function(...) module(...,_SU"BaseUI",_PS)
SuperMapItemInfoCell=_RM"superMap.mapView.cells.SuperMapItemInfoCell"
_B(_M,"ctor",3843,"loadRes",2,"removeRes",2,"addNoter",2,"removeNoter",2,"initData",2766,"initCpt",151,"initItemInfo",7498,"clearItemInfoNodes",3983,"dispose",2532) end)
_R("game/modules/superMap/mapView/mapComponent/SuperMapPriceItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapConst=_RC"SuperMapConst"
_B(_M,"createInstance",239,"dispose",1686,"ctor",5597,"addNoter",1458,"removeNoter",2827)
function addBindSetter(a)
regNotification(g.superMapConst.CC_PUSH_USER_ENERGY_CHANGE,a._energyChange,a)
g.mainData.userdata:bindSetter("gold",a._goldChange,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a._itemChange,a)
end
function unbindSetter(a)
removeNotification(g.superMapConst.CC_PUSH_USER_ENERGY_CHANGE,a)
g.mainData.userdata:unbindSetter("gold",a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
_B(_M,"_goldChange",3216,"_itemChange",3515,"getNumByTempId",4549,"setCurPhase",4415)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fight_main_cell2")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.sx,a.sy=a:getPosition()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"_energyChange",6506)
function createTabEvent(a)
local b={}
b["Button_jia1"]=function(...)g.moduleManager.open(g.panelNameConst.buyItemPopupPanel,{id=22102})end
b["Button_jia2"]=function(...)g.moduleManager.open(g.panelNameConst.vipPanel)end
b["Button_jia3"]=function(...)g.moduleManager.open(g.panelNameConst.superMapDirectRechargePanel)end
return b
end
_B(_M,"createTabSound",4383,"isShow",1343,"moveHide",6292,"setReNodeState",1624) end)
_R("game/modules/superMap/mapView/mapComponent/SuperMapRanklistSelfNormalItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapProxy=_RM"superMap.SuperMapProxy"
HeadIcon=_RU"headIcon.headIcon"
_data=nil
_type=nil
_proxy=nil
_B(_M,"dispose",2514,"removeNoter",2,"addNoter",2,"ctor",3057,"initLayout",8222,"setData",2317)
function updateView(a)
if not a._data then
return
end
local b=a._data.legion_id
local c=ccc3(0x1d,0xd7,0xfd)
local d=a._data.quality
if d==0 then
d=1
end
local e=ccc3(g.qualityColourConst.getColourByQualityId(d))
a._lb_name:setColor(c)
local f=true
local h=false
local i=false
a._panel_copy:setVisible(false)
a._panel_legion_copy:setVisible(false)
if a._data["rank"]>0 then
a._panel_rank:setVisible(true)
a._lb_my_rank:setText(a._data["rank"])
a._img_no_rank:setVisible(false)
else
a._panel_rank:setVisible(false)
a._img_no_rank:setVisible(true)
end
local j=" "
local k=""
if a._data["guild_name"]and string.len(a._data["guild_name"])>0 then
k=string.format("[%s]",a._data["guild_name"])
end
local l=lang("translate_3631")
if a.proxy.rankTabIndex==1 then
a._lb_name:setText(k)
i=true
f=false
else
l=lang("translate_3632")
a._lb_name:setText(a._data["uname"])
end
if not a._data["points"]then
a._lb_power:setText(" ")
l=""
else
a._lb_power:setText(tostring(a._data["points"]))
end
h=false
a._lb_des:setText(l)
a._lb_des:setPositionX(285)
a._lb_power:setPositionX(337)
a._lb_praise:setText(j)
a._img_force:setVisible(h)
if h then
local m="public_word_duel_zhanli"
if g.ranklistConst.LEGION_BATTLE_GONGXIAN==a._type then
m="public_word_zhougongxian"
end
local n=string.format("%s%s.png",g.resPathConst.PublicWordSource,m)
a._img_force:loadTexture(n)
end
if f then
a:setHeadImage()
else
a:removeHeadImage()
end
a._img_legion_head:setVisible(i)
if i then
local o=g.databaseManager.clanIconReader:getIconPathById(a._data["guild_icon"]or 1)
if o then
a._img_legion_head:setScale(0.55)
a._img_legion_head:loadTexture(o)
end
end
local p=f or i
a._img_icon:setVisible(p)
end
_B(_M,"setHeadImage",7307,"removeHeadImage",2230,"createInstance",239) end)
_R("game/modules/superMap/mapView/mapComponent/SuperMapReviveItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapMapProxy=_RM"superMap.mapView.mapProxy.SuperMapMapProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
SuperMapConst=_RC"SuperMapConst"
_B(_M,"createInstance",239,"dispose",998,"ctor",5570)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fight_main_cell3")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.sx,a.sy=a:getPosition()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_fuhuo_time:setText("00,00,00")
end
_B(_M,"setData",7879,"addTime",5811,"_lessTimerChangeFunc",1051,"_lessTimerComplete",168,"removeTime",2120,"createTabEvent",6393,"userRevive",640,"createTabSound",1321,"setCurPhase",519) end)
_R("game/modules/superMap/mapView/mapComponent/SuperMapSamllMapItem",function(...) module(...,_SU"BaseUI",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
SuperMapMapProxy=_RM"superMap.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"createInstance",239,"dispose",1690,"ctor",7378,"initLayout",5364,"addNoter",1469,"removeNoter",2832,"initData",4243,"addTime",5813,"_lessTimerChangeFunc",3094,"_lessTimerComplete",168,"removeTime",2120,"isShow",2864,"marchSpeedUpHandler",2239,"setData",7599,"resetUItype1",7924,"resetUItype2",8112,"resetUItype3",7601,"resetUItype4",7531,"resetUItype5",7076,"createTabEvent",2755,"createTabSound",1959) end)
_R("game/modules/superMap/mapView/mapComponent/SuperMapTileColorCpt",function(...) module(...,_SU"BaseUI",_PS)
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
ArcDto=_RM"superMap.mapView.mapDto.tileGraph.ArcDto"
MGraphDto=_RM"superMap.mapView.mapDto.tileGraph.MGraphDto"
SuperMapUtil=_RM"superMap.mapView.mapUtil.SuperMapUtil"
_B(_M,"ctor",2671)
function initData(a,b)
a.guildsData=g.mainData.superMapMapData.guildsData
a.builderData=g.mainData.superMapMapData.builderData
a.color_graphs={}
a.smTiledMapIns=b.smTiledMapIns
a.hexTiledMapIns=b.hexTiledMapIns
a:initGuildGraphs()
end
_B(_M,"initGuildBuildIds",4742,"initGuildGraphs",6153,"produceGraphs",7452)
function createArc(a,b,c,d,e)
local f=a:checkAdj(b,c)
local h=nil
if f==g.superMapConst.MGRAPH_WEIGHT.NORMAL then
h=e or a:_getPath(b,c,d)
end
local i=false
if b==c then
local j=a.smTiledMapIns:getItemByCityBuildId(c)[1]
if j:isBigItem()then
i=true
end
end
local k={adj=f,info={path=h,isBigItem=i}}
local l=ArcDto:new(k)
return l
end
function checkAdj(a,b,c)
local d=g.databaseManager.superMapCityReader:getRowById(b)
if b==c then
return g.superMapConst.MGRAPH_WEIGHT.NORMAL
end
for e,f in ipairs(d.city_connect)do
if f==c then
return g.superMapConst.MGRAPH_WEIGHT.NORMAL
end
end
return g.superMapConst.MGRAPH_WEIGHT.NO_WAY
end
_B(_M,"_getPath",7688,"addVexByCityBuildId",8190,"removeVexByCityBuildId",7897,"getPathByCityBuildId",7636,"addResCache",830,"removeResCache",832)
function addNoter(a)
regNotification(g.superMapConst.CC_PUSH_BUILD_GUILD_CHANGE,a.onPushBuildChange,a)
end
function removeNoter(a)
if hasNotification(g.superMapConst.CC_PUSH_BUILD_GUILD_CHANGE,a)then
removeNotification(g.superMapConst.CC_PUSH_BUILD_GUILD_CHANGE,a)
end
end
_B(_M,"initCpt",3038,"initCptData",3662,"createSpriteBatchNode",4849,"initColorMGraph",2555)
function addVexGraphsNode(a,b,c)
local d=a.color_graphs_nodes[c]or{}
if next(b.arcs)then
for e=1,b.vexnum do
local f=b.vexs[e]
for h=1,b.vexnum do
local i=b.vexs[h]
if not d[f..i..c]and not d[i..f..c]then
local j=b.arcs[e][h]
if j.adj~=g.superMapConst.MGRAPH_WEIGHT.NO_WAY then
if not j.info.path then
Logger.showTrace(string.format("两个顶点的连通图渲染路径为空!!!!!!:guildId:%s,vex1:%s,vex2:%s,adj:%s",c,f,i,j.adj))
end
local k=a:drawColorPath(j.info,c,d)
d[f..i..c]=k
end
end
end
end
end
a.color_graphs_nodes[c]=d
end
_B(_M,"drawColorPath",6975,"createColor",7816,"removeVexGraphsNode",7770,"removeColorPath",6405,"removeColor",6399,"getSpritePos",3745,"getSpritePath",2490,"getColorType",1046,"onPushBuildChange",7441,"dispose",6146) end)
_R("game/modules/superMap/mapView/mapComponent/SuperMapTimeItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapConst=_RC"SuperMapConst"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
_B(_M,"createInstance",239,"dispose",998,"ctor",1754,"initLayout",6717,"setCurPhase",7916,"moshiTipsShow",7954,"showStartTimeTips",2461,"showEndTimeTips",2460,"addTime",5812,"_lessTimerChangeFunc",6217,"_lessTimerComplete",168,"removeTime",2120,"setWatchFightStateShow",6753,"isShow",1343,"moveHide",6293) end)
_R("game/modules/superMap/mapView/mapComponent/SuperMapVictoryTipsItem",function(...) module(...,_SU"BaseUI",_PS)HeadIcon=require"ui.headIcon.headIcon"
_B(_M,"dispose",2531,"ctor",4856,"loadRes",213,"removeRes",214,"addNoter",1468,"removeNoter",869,"battleEndPaly",6950,"initLayout",4042,"palyNext",4450,"setInfoData",7685,"_removeHeadImage",4448,"getHeadImageByData",5663,"setHeadImage",6160,"palyEffect",7257,"createInstance",239) end)
_R("game/modules/superMap/mapView/mapData/SuperMapGuildsData",function(...) module(...,seeall("lib.Class"),_PS)
BaseGuildInfoDto=_RM"superMap.mapView.mapDto.base.BaseGuildInfoDto"
SuperMapUtil=_RM"superMap.mapView.mapUtil.SuperMapUtil"
SuperMapNetwork=_RM("superMap.SuperMapNetwork"):ins()
_B(_M,"ctor",1511,"toString",22,"regPush",2,"parseData",6447,"getAllGuildInfoDtos",83,"getGuildInfoById",759,"removeGuildInfoById",3623)
function getTileColorByGuildId(a,b)
local c=g.mainData.superMapMapData.userData
if b==c.userSelfInfo.BaseUserInfo.GuildId then
return"self"
end
for d,e in ipairs(a.guildIds)do
if e==b then
return d
end
end
end end)
_R("game/modules/superMap/mapView/mapData/SuperMapItemsData",function(...) module(...,seeall("lib.Class"),_PS)
SuperMapUtil=_RM"superMap.mapView.mapUtil.SuperMapUtil"
MapObjectsDto=_RU"tiledMap.mapDto.MapObjectsDto"
TileObjectDto=_RU"tiledMap.mapDto.TileObjectDto"
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
BuildInfoDto=_RM"superMap.mapView.mapDto.BuildInfoDto"
DoBattleBeginArmyDto=_RM"superMap.mapView.mapDto.fight.DoBattleBeginArmyDto"
UserBattleLogDto=_RM"superMap.mapView.mapDto.fight.UserBattleLogDto"
SuperMapNetwork=_RM("superMap.SuperMapNetwork"):ins()
_B(_M,"ctor",2296,"toString",23,"regPush",5984,"unRegPush",3651,"parseData",7154,"getMapObjectsDto",92,"getAllItems",58,"getItemTableByCoor",2499,"getItemTableByCoorId",753,"getItemTableByBuildId",3106,"removeItemTableByCoor",5180,"setItemTableByCoor",2883,"getCityBuildIDsByGuildId",4657,"getCityHomeInfoByGuildId",4880)
function onPushBuildListChange(a,b)
local c=a:getItemTableByBuildId(b.BuildId)
local d=c
if c.GuildId~=b.GuildId then
local e={}
if c.GuildId~=0 then
e.rm={
buildId=b.BuildId,
guildId=c.GuildId
}
end
if b.GuildId~=0 then
e.add={
buildId=b.BuildId,
guildId=b.GuildId
}
end
c.GuildId=b.GuildId
sendNotification(g.superMapConst.CC_PUSH_BUILD_GUILD_CHANGE,{e})
end
if c.BuildHP~=b.BuildHP then
c.BuildHP=b.BuildHP
sendNotification(g.superMapConst.CC_PUSH_BUILD_HP_CHANGE,b)
end
end
function onPushDoBattleBegin(a,b)
local c=a:getItemTableByBuildId(b.BuildId)
local d=DoBattleBeginArmyDto:new(b.BattleArmy)
c:insertDoBattle(d)
sendNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_BEGIN,b.BattleArmy)
end
function onPushDoBattleEnd(a,b)
local c=UserBattleLogDto:new(b)
local d=a:getItemTableByBuildId(b.BuildId)
d:removeDoBattle(b.BattleTime)
sendNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_END,{dto=c})
end
_B(_M,"dispose",1003) end)
_R("game/modules/superMap/mapView/mapData/SuperMapMapData",function(...) module(...,_SC"BindableData",_PS)
SuperMapUsersData=_RM"superMap.mapView.mapData.SuperMapUsersData"
SuperMapItemsData=_RM"superMap.mapView.mapData.SuperMapItemsData"
SuperMapGuildsData=_RM"superMap.mapView.mapData.SuperMapGuildsData"
BaseGuildInfoDto=_RM"superMap.mapView.mapDto.base.BaseGuildInfoDto"
GiftDto=_RM"superMap.mapView.mapDto.giftDto.GiftDto"
SuperMapNetwork=_RM("superMap.SuperMapNetwork"):ins()
_B(_M,"ctor",1619,"toString",24,"getOpenSwitchEnums",688,"isFunctionOpen",8,"methodName",13,"methodArgs",2,"regPush",4900,"unRegPush",2335,"setLoginRet",581,"onPushAllData",2471,"onPushBuyGuildGift",7806,"parseData",7017,"_parseUserData",5086,"_parseBuilderData",4130,"_parseGuildInfo",1833,"getItemsData",77,"getUserData",97,"dispose",1003) end)
_R("game/modules/superMap/mapView/mapData/SuperMapUsersData",function(...) module(...,seeall("lib.Class"),_PS)
SuperMapNetwork=_RM("superMap.SuperMapNetwork"):ins()
BaseUserInfoDto=_RM"superMap.mapView.mapDto.base.BaseUserInfoDto"
BaseUserWarInfoDto=_RM"superMap.mapView.mapDto.base.BaseUserWarInfoDto"
UserOtherInfoDto=_RM"superMap.mapView.mapDto.base.UserOtherInfoDto"
UserSelfInfoDto=_RM"superMap.mapView.mapDto.base.UserSelfInfoDto"
_B(_M,"ctor",2296,"toString",25,"regPush",7917,"unRegPush",6716,"parseData",2768,"initAllUserData",6020,"inserUserData",5619,"removeUserData",3954,"getUserData",752,"getAllUserListData",40,"initSelfUserData",7826,"getSelfInfo",98,"getSelfBaseUserWarInfo",259)
function getAttackerAndDefanceQuene(a,b,c)
local d={}
local e={}
for f,h in ipairs(a._allUserList)do
local i=h.BaseUserWarInfo
local j=h.BaseUserInfo
local k=i.State==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK
local l=j.GuildId==c
local m=i.BaseMarch.CurrentBuildId==b
local n=i.State==g.superMapConst.EGuildWarUserState.GWUS_MARCH
local o=i.BaseMarch.TargetBuildId==b
if k and l and m then
table.insert(e,h)
elseif(n and o)and l then
table.insert(e,h)
end
if k and(not l)and m then
table.insert(d,h)
elseif(n and o)and(not l)then
table.insert(d,h)
end
end
return d,e
end
function getAttackerQuene(a,b,c)
local d={}
for e,f in ipairs(a._allUserList)do
local h=f.BaseUserWarInfo
local i=f.BaseUserInfo
local j=h.State==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK
local k=i.GuildId==c
local l=h.BaseMarch.CurrentBuildId==b
if j and l and(not k)then
table.insert(d,f)
end
end
return d
end
function getDefendQuene(a,b,c)
local d={}
for e,f in ipairs(a._allUserList)do
local h=f.BaseUserWarInfo
local i=f.BaseUserInfo
local j=h.State==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK
local k=i.GuildId==c
local l=h.BaseMarch.CurrentBuildId==b
if j and k and l then
table.insert(d,f)
end
end
return d
end
_B(_M,"isEmptyForDefendQuene",2796)
function getMarchUsersData(a)
local b={}
for c,d in pairs(a._allUserDict)do
if d.BaseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_MARCH then
b[c]=d
end
end
return b
end
function onPushEnterMap(a,b)
a:inserUserData(b)
sendNotification(g.superMapConst.CC_PUSH_ENTER_MAP,b.UserInfo.Uid)
end
function onPushChangePos(a,b)
local c=a:getUserData(b.Uid)
c.BaseUserWarInfo.BaseMarch.CurrentBuildId=b.CurrentBuildId
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId=b.CurrentBuildId
end
sendNotification(g.superMapConst.CC_PUSH_USER_POS_CHANGE)
sendNotification(g.superMapConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_CHANGE_POS})
end
function onPushStateChange(a,b)
local c=a:getUserData(b.Uid)
local d=c.BaseUserWarInfo.State
local e=b.State
c.BaseUserWarInfo.State=b.State
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserWarInfo.State=b.State
end
if e==g.superMapConst.EGuildWarUserState.GWUS_DEAD then
a.userSelfInfo.LastDeadTime=g.timeManager:getServerTime()
end
sendNotification(g.superMapConst.CC_PUSH_USER_STATE_CHANGE,{uid=b.Uid,oldSt=d,newSt=e})
sendNotification(g.superMapConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_STATE_CHANGE})
end
function onPushRevive(a,b)
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.DeadNum=b.DeadNum
a.userSelfInfo.FreeReviveNum=b.FreeReviveNum
sendNotification(g.superMapConst.CC_PUSH_USER_REVIVE_CHANGE)
sendNotification(g.superMapConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_REVIVE})
end
end
function onPushMarch(a,b)
local c=a:getUserData(b.Uid)
c.BaseUserWarInfo:updateMarchDto(b.MarchData)
local d=c.BaseUserInfo.GuildId
local e=c.BaseUserWarInfo.BaseMarch
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserWarInfo:updateMarchDto(b.MarchData)
if a.userSelfInfo.BaseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_MARCH then
a.userSelfInfo.BaseUserWarInfo.BaseMarch.MarchTime=g.timeManager:getServerTime()
c.BaseUserWarInfo.BaseMarch.MarchTime=g.timeManager:getServerTime()
end
end
sendNotification(g.superMapConst.CC_PUSH_MARCH_CHANGE,{uid=b.Uid,marchDto=e,guildId=d})
sendNotification(g.superMapConst.CC_PUSH_USER_INFO_CHANGE,
{type=g.netConst.SC_CC_USER_MARCH,uid=b.Uid,marchDto=e})
end
function onPushEnergyChange(a,b)
local c=a:getUserData(b.Uid)
c.BaseUserWarInfo.Energy=b.Energy
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserWarInfo.Energy=b.Energy
end
sendNotification(g.superMapConst.CC_PUSH_USER_ENERGY_CHANGE)
sendNotification(g.superMapConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_ENERGY_CHANGE})
end
function onPushPointChange(a,b)
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.Points=b.Points
sendNotification(g.superMapConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_POINTS_CHANGE})
end
end
function onPushPowerChange(a,b)
local c=a:getUserData(b.Uid)
c.BaseUserInfo.Power=tonumber(b.Power)
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserInfo.Power=tonumber(b.Power)
end
sendNotification(g.superMapConst.CC_PUSH_USER_POWER_CHANGE)
sendNotification(g.superMapConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_POWER_CHANGE})
end
function onPushBattleResult(a,b)
a.BattleResult=b
sendNotification(g.superMapConst.CC_PUSH_BATTLE_RESULT,b)
end
_B(_M,"dispose",1003) end)
_R("game/modules/superMap/mapView/mapDto/BuildInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
DoBattleBeginArmyDto=_RM"superMap.mapView.mapDto.fight.DoBattleBeginArmyDto"
_B(_M,"ctor",1510,"getClassType",18)
function initData(a,b)
a.data=b
a.BuildId=b.BuildId
a.BuildHP=b.BuildHP
a.GuildId=b.GuildId
a.BuildTId=b.BuildTId
a.InitGuildId=b.InitGuildId
a.coorId=b.TiledPos
a.coor=a.coor or g.tiledUtil:simplreKeyToCoor(b.TiledPos)
a.DoBattleQueue={}
if b.DoBattleQueue then
for c,d in ipairs(b.DoBattleQueue)do
local e=DoBattleBeginArmyDto:new(d)
table.insert(a.DoBattleQueue,e)
end
end
end
_B(_M,"insertDoBattle",1257,"getDoBattleIndex",3103,"removeDoBattle",2680,"getDoBattle",750,"getBuildFightQuene",39,"isBuildFighting",1224,"checkUserIsFight",4399)
function isHomeBuild(a)
local b=g.databaseManager.superMapBuilderReader:getRowById(a.BuildTId)
if b.build_type==g.superMapConst.CC_ITEM_TYPE.base_camp then
return true
end
return false
end
_B(_M,"isOccupied",249,"getDb",2899,"getCityDb",2900,"isSelfBuild",2,"dispose",2933) end)
_A("game/modules/superMap/mapView/mapDto/SuperMapRankItemDto","game/modules/fodderBattle/mapView/mapDto/SuperMapRankItemDto")
_R("game/modules/superMap/mapView/mapDto/base/BaseGuildInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",1510,"getClassType",14,"initData",709)
function updateData(a,b)
a.GuildId=b.GuildId
a.GuildName=b.GuildName
a.ServerId=tonumber(b.ServerId)
end
_B(_M,"dispose",224) end)
_R("game/modules/superMap/mapView/mapDto/base/BaseMarchDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",1510,"getClassType",15,"initData",709,"updateData",4781,"getMarchResidue",3217,"isMarchCD",4362,"isLimitMarch",4870,"dispose",224) end)
_R("game/modules/superMap/mapView/mapDto/base/BaseUserInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",1510,"getClassType",16,"initData",709,"updateData",6881,"dispose",224) end)
_R("game/modules/superMap/mapView/mapDto/base/BaseUserWarInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
BaseMarchDto=_RM"superMap.mapView.mapDto.base.BaseMarchDto"
_B(_M,"ctor",1510,"getClassType",17,"initData",709,"updateData",2979,"updateMarchDto",3398)
function isTouchEnable(a)
local b,c,d
b=a.State~=g.superMapConst.EGuildWarUserState.GWUS_WATCH
c=a.State~=g.superMapConst.EGuildWarUserState.GWUS_DEAD
d=a.State~=g.superMapConst.EGuildWarUserState.GWUS_GAME_OVER
if not b then
return false,lang("translate_3666")
end
if not c then
return false,lang("translate_3667")
end
if not d then
return false,lang("translate_3668")
end
return true
end
function isGameOver(a)
if a.State==g.superMapConst.EGuildWarUserState.GWUS_GAME_OVER then
return true
end
end
_B(_M,"dispose",2932) end)
_R("game/modules/superMap/mapView/mapDto/base/UserOtherInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
BaseUserWarInfoDto=_RM"superMap.mapView.mapDto.base.BaseUserWarInfoDto"
BaseUserInfoDto=_RM"superMap.mapView.mapDto.base.BaseUserInfoDto"
_B(_M,"ctor",1510,"getClassType",30,"initData",709,"updateData",5461,"dispose",4759) end)
_R("game/modules/superMap/mapView/mapDto/base/UserSelfInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
BaseUserWarInfoDto=_RM"superMap.mapView.mapDto.base.BaseUserWarInfoDto"
BaseUserInfoDto=_RM"superMap.mapView.mapDto.base.BaseUserInfoDto"
_B(_M,"ctor",1510,"getClassType",31,"initData",709,"updateData",6708,"dispose",4759) end)
_R("game/modules/superMap/mapView/mapDto/fight/DoBattleBeginArmyDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",1510)
function getClassType(a)return"DoBattleBeginArmyDto"end
_B(_M,"initData",709)
function updateData(a,b)
a.BeginTime=b.BeginTime
a.AtkUid=b.AtkUid
a.DefUid=b.DefUid
end
function isPvE(a)return a.DefUid==0 end
_B(_M,"dispose",224) end)
_A("game/modules/superMap/mapView/mapDto/fight/UserBattleLogDto","game/modules/fodderBattle/mapView/mapDto/fight/UserBattleLogDto")
_A("game/modules/superMap/mapView/mapDto/giftDto/GiftDto","game/modules/fodderBattle/mapView/mapDto/giftDto/GiftDto")
_R("game/modules/superMap/mapView/mapDto/tileGraph/ArcDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",1510)
function getClassType(a)return"ArcDto"end
function initData(a,b)a.adj=b.adj a:initInfo(b.info)end
function initInfo(a,b)
a.info={}
a.info.path=b.path
a.info.isBigItem=b.isBigItem
end
_B(_M,"dispose",224) end)
_R("game/modules/superMap/mapView/mapDto/tileGraph/MGraphDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",1510)
function getClassType(a)return"MGraphDto"end
function initData(a,b)
a.guildId=b.guildId
a.vexs=b.vexs
a.arcs=b.arcs
a.vexnum=b.vexnum
end
_B(_M,"dispose",224) end)
_R("game/modules/superMap/mapView/mapItems/SuperMapBarrierItem",function(...) module(...,_SM"superMap.mapView.mapItems.SuperMapBaseItem",_PS)
function ctor(a,b)
super.ctor(a,b)
a._itemDataTable={}
a.zOrderLv=g.superMapConst.ITEM_ZORDR_LV.barrier
end
_B(_M,"canWalk",2843,"isBarrierItem",545,"getTypeFlag",19) end)
_R("game/modules/superMap/mapView/mapItems/SuperMapBaseItem",function(...) module(...,_SU"tiledMap.mapItems.BaseMapItem",_PS)
SuperMapMapProxy=_RM"superMap.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"createInstance",2442,"ctor",6729,"getItemData",57,"getTileObjectDto",74,"isBigItem",657,"isItemValid",2969,"updateValid",8,"_getDb",2842,"getItemId",5744,"getCityBuildID",5743,"_playAudio",2741,"resetInstance",6144,"_setInsOffset",7249,"getInsOffset",2731,"_setInsScale",3704,"_loadSpine",36,"getItemParticularZOrder",260,"canWalk",6,"canInterface",263,"_beforeInterface",8,"onInterface",36,"sinkTileOnCoor",5466,"getTypeFlag",20,"dispose",3209) end)
_R("game/modules/superMap/mapView/mapItems/SuperMapBuilderItem",function(...) module(...,_SM"superMap.mapView.mapItems.SuperMapBaseItem",_PS)
SuperMapBuilderEffectCpt=_RM"superMap.mapView.mapComponent.SuperMapBuilderEffectCpt"
function ctor(a,b)super.ctor(a,b)a.zOrderLv=g.superMapConst.ITEM_ZORDR_LV.builder end
_B(_M,"canInterface",8)
function canWalk(a,b,c)
local d=a:_getDb()
if b then
local e=g.mainData.superMapMapData.userData
local f=e.userSelfInfo.BaseUserInfo.GuildId
c=f
end
if(d.auto_pass==1)and a:isSameGuild(c)then
return true
else
return false
end
end
_B(_M,"isSameGuild",1846)
function isSelfGuild(a)
local b=g.mainData.superMapMapData.userData
local c=b.userSelfInfo.BaseUserInfo.GuildId
return a:isSameGuild(c)
end
_B(_M,"isBarrierItem",1486,"getTypeFlag",21)
function onInterface(a,b,c)
local d=a:_beforeInterface()
if(not d)then
return
end
g.moduleManager.open(g.panelNameConst.superMapClickBuildingPanel_2,{itemData=a._itemDataTable,tileObjectDto=a._tileObjectDto,isConnect=c})
end
_B(_M,"dispose",224) end)
_R("game/modules/superMap/mapView/mapItems/factory/SuperMapItemFactory",function(...) module(...,seeall("lib.Class"),_PS)
SuperMapBarrierItem=_RM"superMap.mapView.mapItems.SuperMapBarrierItem"
SuperMapBuilderItem=_RM"superMap.mapView.mapItems.SuperMapBuilderItem"
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a._itemTypes={
[g.superMapConst.CC_ITEM_TYPE.barrier]=SuperMapBarrierItem,
[g.superMapConst.CC_ITEM_TYPE.normal_buider]=SuperMapBuilderItem,
[g.superMapConst.CC_ITEM_TYPE.base_camp]=SuperMapBuilderItem,
}
end
_B(_M,"cloneItem",3425,"createItem",5473,"getObjIns",4675,"getTmxObjectType",4655) end)
_R("game/modules/superMap/mapView/mapProxy/SuperMapMapProxy",function(...) module(...,_SC"BaseProxy",_PS)
SuperMapNetwork=_RM"superMap.SuperMapNetwork"
_ins=nil
_B(_M,"ins",951,"ctor",4062,"loginSuperMap",1246)
function getHostInfo(a)
local b=function(b,c)
a:loginConnect(b)
end
g.network:sendMsg("crossGuildWar.getHostInfo",b)
end
_B(_M,"loginConnect",3949)
function login(a)
if(a.login_result)then
local b=function(b,c)
a.loginCbFun(b,c)
end
local c=g.mainData.userdata.server_id
local d=g.mainData.userdata.pid
a.network:sendMsg("crossGuildWar.login",b,{c,d})
else
g.alertSuspend:showAlert(lang("login_14"))
end
end
_B(_M,"toString",4)
function essentialData(a)return{g.mainData.superMapMapData}end
_B(_M,"sendEnterMap",5823)
function sendReceiveGuildGift(a,b,c,d)
local e={b,c}
g.network:sendMsg(
g.netConst.CS_CROSSGUILDWAR_RECVGUILDGIFT,
function(a,e)
if a=="ok"then
g.mainData.superMapData:setGainSt(b,c)
local f=g.databaseManager.directRechargReader:getRowById(b)
local h=f.free_reward
g.rewardManager:addRewardsByFixTb(h,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,h)
g.mainData.superMapData:refreshStage()
sendNotification(g.noteConst.NOTE_CLANGIFT_DIRECT_RECHARGE_REFRESH)
if d then
d()
end
elseif a=="busy"then
g.alertSuspend:showAlert(lang("translate_4150"))
end
end,
e
)
end
function sendTryBuyGuildGift(a,b,c)
local d={b}
a.network:sendMsg(
g.netConst.CS_CROSSGUILDWAR_TRYBUYGUILDGIFT,
function(a,b)
if a=="ok"then
c()
elseif a=="fail"then
g.alertSuspend:showAlert(lang("translate_4151"))
end
end,
d
)
end
_B(_M,"setMapIns",1832)
function getGuildBattleLog(a,b,c)
local d=function(c,d)
if c.err==0 then
a.RivalUserList=c.ret["RivalUserList"]
a.GuildUserList=c.ret["GuildUserList"]
b(c,d)
else
a:dealRespErrCode(c.err)
end
end
g.network:sendMsg("crossGuildWar.getGuildBattleLog",d,{c})
end
_B(_M,"getBattleLogUserDataByUid",5119,"mergeTable",5228,"justPlay",6379,"sendLeaveMap",5464,"sendMarch",6135,"sendMarchSpeedUp",5514,"sendReborn",4941,"sendChallenge",6671,"sendRevive",4998,"sendGetMarchTime",5434,"dealRespErrCode",8168,"getSmallMapScaFactor",12,"getWorldMapScaFactor",11,"getMapBoundSize",534,"getSelfBuildInfo",5746,"getMapStartPos",5639,"getSelfIsFight",3328,"getItemsMapObjectsDto",1217,"getItemsData",650,"getAttackerAndDefanceQuene",7090,"getBuildFightQuene",5178,"getAttackerAndDefanceQueneForThree",7266,"getBuildFightQueneForTwo",5620,"getEnemyAttackInfo",7753,"getWarSituationInfo",6781,"_gwusWatch",2281,"_gwusMarch",2280,"_gwusDead",2282,"_gwusDefAtk",2283,"_gwusGameOver",2281,"setAutoBattle",580,"setAutoCombat",572)
function getAutoCombat(a)return a.autoCombat end
_B(_M,"autoAttackHandler",4768,"setPersonFightInfoData",7009,"getPersonFightInfoByUid",2783,"setAutoAttackItemData",1525,"checkIsAttack",8131)
function getAutoCombat(a)return a.isAutoBattle and a.autoCombat end
_B(_M,"isSameGuildForAttackQuene",5980) end)
_R("game/modules/superMap/mapView/mapUtil/SuperMapUtil",function(...) module(...,seeall("lib.Class"),_PS)
function dealPathPn(a,b,c,d,e,f,h,i)
if(h)then
for j,k in pairs(h)do
if(not k:canWalk(false,i))then
e.noAcross=true
break
end
end
end
local l=b:getTilePicIdOnCoor(f)
if l==0 then
e.noAcross=true
else
local m=g.databaseManager.superMapBuilderReader:getRowById(l)
if not m or m.auto_pass==0 then
e.noAcross=true
end
end
end end)
_R("game/modules/superMap/mapView/maps/SuperMapSmallMapView",function(...) module(...,_SU"BaseUI",_PS)
TiledMapCamera=_RU"tiledMap.TiledMapCamera"
SuperMapMapProxy=_RM"superMap.mapView.mapProxy.SuperMapMapProxy"
SuperMapSamllMapItem=_RM"superMap.mapView.mapComponent.SuperMapSamllMapItem"
_B(_M,"dispose",5790,"createInstance",239,"loadRes",617,"removeRes",626)
function ctor(a,b)
super.ctor(a,b)
a:loadRes()
a.proxy=a.SuperMapMapProxy:ins()
a.mapSize=b.mapSize
a.mapInstance=b.mapInstance
a.curFreeReviveNum=nil
a.boundSize=a.proxy:getMapBoundSize()
a.scaFactor=a.proxy:getSmallMapScaFactor()
a.sx,a.sy=a:getPosition()
a:initLayout()
a:initView()
a:initData()
a:refreshItem()
a:addNoter()
end
function initData(a)
a.userdata=g.mainData.superMapMapData:getUserData()
a.itemsData=g.mainData.superMapMapData:getItemsData()
a.userSelfInfo=a.userdata.userSelfInfo
a.configData=g.databaseManager.clanContendReader:getRowById(1)
end
function addNoter(a)
regNotification(g.superMapConst.CC_PUSH_MARCH_CHANGE,a.marchChangeHandler,a)
regNotification(g.superMapConst.CC_PUSH_USER_INFO_CHANGE,a.refreshItem,a)
regNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_BEGIN,a.battleBeginHandler,a)
regNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_END,a.battleEndHandler,a)
regNotification(g.superMapConst.CC_NOTE_MAP_SCALE,a.regMapSca,a)
regNotification(g.superMapConst.CC_PUSH_USER_STATE_CHANGE,a.onUserPosChange,a)
regNotification(g.superMapConst.CC_PUSH_USER_POS_CHANGE,a.onUserPosChange,a)
end
function removeNoter(a)
if hasNotification(g.superMapConst.CC_PUSH_MARCH_CHANGE,a)then
removeNotification(g.superMapConst.CC_PUSH_MARCH_CHANGE,a)
end
if hasNotification(g.superMapConst.CC_PUSH_USER_INFO_CHANGE,a)then
removeNotification(g.superMapConst.CC_PUSH_USER_INFO_CHANGE,a)
end
if hasNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)then
removeNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)
end
if hasNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_END,a)then
removeNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_END,a)
end
if hasNotification(g.superMapConst.CC_NOTE_MAP_SCALE,a)then
removeNotification(g.superMapConst.CC_NOTE_MAP_SCALE,a)
end
if hasNotification(g.superMapConst.CC_PUSH_USER_STATE_CHANGE,a)then
removeNotification(g.superMapConst.CC_PUSH_USER_STATE_CHANGE,a)
end
if hasNotification(g.superMapConst.CC_PUSH_USER_POS_CHANGE,a)then
removeNotification(g.superMapConst.CC_PUSH_USER_POS_CHANGE,a)
end
end
_B(_M,"initLayout",7673,"marchChangeHandler",6076)
function battleBeginHandler(a,b)
local c=a.userdata:getSelfBaseUserWarInfo()
local d=c.State
if d~=g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK then
return
end
if d==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK and a.proxy:getSelfIsFight()then
local e=b.data
if e.AtkUid==a.userSelfInfo.BaseUserInfo.Uid or e.DefUid==a.userSelfInfo.BaseUserInfo.Uid then
a.infoItem2:setData(a:gwusFight(e))
end
end
end
function gwusFight(a,b)
local c={}
c["type"]=g.superMapConst.MAP_ACT_INFO.BATTLE_TYPE
c["BeginTime"]=b.BeginTime
return c
end
_B(_M,"battleEndHandler",4562)
function createTabEvent(a)
local b={}
b["Button_world"]=function(...)
g.moduleManager.open(g.panelNameConst.superMapMapViewPanel)
end
b["Image_map"]=function(...)
a.isOpenMap=not a.isOpenMap
a:openSmallMap(a.isOpenMap)
a.mapSwitch=not a.mapSwitch
a.Image_xiala:setVisible(not a.mapSwitch)
a.Image_shouqi:setVisible(a.mapSwitch)
end
b["Image_zhankuang"]=function(...)
a.isOpenZK=not a.isOpenZK
a:openZhankuang(a.isOpenZK)
a.infoSwitch=not a.infoSwitch
a.Image_xiala1:setVisible(not a.infoSwitch)
a.Image_shouqi1:setVisible(a.infoSwitch)
end
return b
end
_B(_M,"createTabSound",3609)
function setCurPhase(a,b,c,d)
if b==g.superMapConst.COMPETITION_PHASE.PROTECT_PHASE or b==g.superMapConst.COMPETITION_PHASE.CONFUSED_PHASE then
a:setVisible(true)
else
a:setVisible(false)
end
end
_B(_M,"openSmallMap",7055,"initView",1561)
function initInfoItem(a)
a.infoItem1=a.SuperMapSamllMapItem:new()
a.Panel_info:addChild(a.infoItem1)
a.infoItem2=a.SuperMapSamllMapItem:new()
a.Panel_info:addChild(a.infoItem2)
a.infoItem1:setPositionY(-55)
a.infoItem2:setPositionY(-110)
end
function refreshItem(a)
local b=a.configData["free_life"]-a.userSelfInfo.FreeReviveNum
a.Label_schedule:setText(string.format("%s/%s",b,a.configData["free_life"]))
a.curFreeReviveNum=a.userSelfInfo.FreeReviveNum
if a.userdata.userSelfInfo.BaseUserWarInfo:isGameOver()then
a.infoItem1:setData({type=0})
a.infoItem2:setData({type=0})
return
end
local c=a.proxy:getEnemyAttackInfo()
if c["listData"][1]then
a.infoItem1:setData(c)
a.infoItem2:setPositionY(-110)
a.infoItem1:setVisible(true)
else
a.infoItem1:setVisible(false)
a.infoItem1:setData({type=0})
a.infoItem2:setPositionY(-55)
end
if not a.proxy:getSelfIsFight()then
a.infoItem2:setData(a.proxy:getWarSituationInfo())
end
if a.curFreeReviveNum==a.userSelfInfo.FreeReviveNum then return end
local d=a.configData["free_life"]-a.userSelfInfo.FreeReviveNum
a.Label_schedule:setText(string.format("%s/%s",d,a.configData["free_life"]))
a.curFreeReviveNum=a.userSelfInfo.FreeReviveNum
end
_B(_M,"initSmallMap",5320,"regMapSca",6077)
function onStateChange(a,b)
local c=b.data.uid
local d=b.data.oldSt
local e=b.data.newSt
if e==g.superMapConst.EGuildWarUserState.GWUS_GAME_OVER then
a.Image_dingwei:setVisible(false)
end
end
_B(_M,"onUserPosChange",588)
function changePosNode(a)
local b=g.mainData.superMapMapData:getUserData()
local c=g.mainData.superMapMapData:getItemsData()
local d=b.userSelfInfo
local e=d.BaseUserWarInfo.State
local f=d.BaseUserWarInfo.BaseMarch.CurrentBuildId
local h=d.BaseUserWarInfo.BaseMarch.TargetBuildId
a.Image_dingwei:setVisible(false)
if e==g.superMapConst.EGuildWarUserState.GWUS_GAME_OVER then
return
end
if e==g.superMapConst.EGuildWarUserState.GWUS_MARCH then
local i=c:getItemTableByBuildId(h)
local j=a.mapInstance:getMap():getTilePos(i.coorId)
local k=ccp(j.x/a.scaFactor,j.y/a.scaFactor)
a.Image_dingwei:setPosition(k)
a.Image_dingwei:setVisible(true)
elseif e==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK then
local l=c:getItemTableByBuildId(f)
local m=a.mapInstance:getMap():getTilePos(l.coorId)
local n=ccp(m.x/a.scaFactor,m.y/a.scaFactor)
a.Image_dingwei:setPosition(n)
a.Image_dingwei:setVisible(true)
end
end
_B(_M,"dealPosVec",7276,"addTiledMapCamera",1784,"openZhankuang",928,"moveHide",4652,"playEffect",8116,"refreshEffect",6690) end)
_R("game/modules/superMap/mapView/maps/SuperMapTiledMap",function(...) module(...,_SU"tiledMap.TiledMap",_PS)
SuperMapUtil=_RM"superMap.mapView.mapUtil.SuperMapUtil"
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
SuperMapProxy=_RM"superMap.SuperMapProxy"
SuperMapItemFactory=_RM("superMap.mapView.mapItems.factory.SuperMapItemFactory"):ins()
RouteFinder=_RM"superMap.mapView.mapComponent.RouteFinder"
SuperMapTileColorCpt=_RM"superMap.mapView.mapComponent.SuperMapTileColorCpt"
SuperMapBuilderEffectCpt=_RM"superMap.mapView.mapComponent.SuperMapBuilderEffectCpt"
SuperMapItemInfoCpt=_RM"superMap.mapView.mapComponent.SuperMapItemInfoCpt"
function ctor(a)
super.ctor(a)
a._proxy=a.SuperMapProxy:ins()
a.routeDict={}
a:_addNoter()
end
_B(_M,"_addNoter",5549,"_removeNoter",4613,"initMapTiles",7190,"setBrightTileInfo",3424)
function _addConfigItem(a,b)
local c=g.databaseManager.superMapBuilderReader:getRowById(b:getPlaceItemId())
local d={
tileObjectDto=b,
isSmall=false,
imgName=c.build_res
}
local e=a.SuperMapItemFactory:createItem(d)
for f,h in pairs(e)do
if(h:isItemValid())then
a:createAndAddNewItemToMap(h,b)
a:setItemLocalZOrder(h,b.mapCoorDto)
else
h:dispose()
end
end
end
_B(_M,"createAndAddNewItemToMap",1264,"setItemLocalZOrder",103,"checkIsInterFace",5235)
function interfaceWithCoor(a,b,c)
local d=b.coor
local e=c.coor
local f=a:getItemFromMap(c.coor)
if not f then
f=a:getBigItemFromMap(c)
end
if not f then
Logger.showTrace("点击空地块")
a._map:sinkTileOnCoor(e,0,true)
return
else
a._map:sinkTileOnCoor(e,0,false)
end
for h,i in pairs(f)do
i:sinkTileOnCoor()
end
if not a:checkIsInterFace(f,c)then Logger.showTrace("没交互 & 不能走")return end
local j=f[1]:getMapCoorDto().coor
local k=g.mainData.superMapMapData.userData
local l=k.userSelfInfo.BaseUserInfo.GuildId
local m,n=a:getPath(d,e,nil,l)
if(not m)then
Logger.showTrace(string.format("起始地块:(%s,%s)->目标地块:(%s,%s)没有通路 ******实际地块:(%s,%s)",d.x,d.y,e.x,e.y,j.x,j.y))
end
a:onInterface(f,m)
end
_B(_M,"onInterface",5342)
function _dealPnFunc(a,b,c,d,e,f,g)a.SuperMapUtil:dealPathPn(a._map,b,c,d,e,f,g)end
_B(_M,"isBlokingExit",250,"getAdaptMapBound",7966)
function initBuilderInfoCpt(a)
local b=a:getAllItems()
local c={
smTiledMapIns=a,
builderItems=b
}
local d=a._map:getTileMaxZOrder()+g.superMapConst.ITEM_ZORDR_LV.builder
a.builderInfoCpt=a.SuperMapItemInfoCpt:new(c)
a._map:addChild(a.builderInfoCpt)
a._map:reorderChild(a.builderInfoCpt,d)
end
function initBuilderEffectCpt(a)
local b=a:getAllItems()
local c={
smTiledMapIns=a,
builderItems=b
}
local d=a._map:getTileMaxZOrder()+g.superMapConst.ITEM_ZORDR_LV.builder
a.builderEffectCpt=a.SuperMapBuilderEffectCpt:new(c)
a._map:addChild(a.builderEffectCpt)
a._map:reorderChild(a.builderEffectCpt,d)
end
_B(_M,"onMapScaling",3960)
function initTileColorCpt(a)
local b={
smTiledMapIns=a,
}
local c=a._map:getTileMaxZOrder()+g.superMapConst.ITEM_ZORDR_LV.mark
a.tileColorCpt=a.SuperMapTileColorCpt:new(b)
a._map:addChild(a.tileColorCpt)
a._map:reorderChild(a.tileColorCpt,c)
end
function initUserMarch(a)
local b=g.mainData.superMapMapData.userData:getMarchUsersData()
for c,d in pairs(b)do
if d.BaseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_MARCH then
local e={
data={
uid=c,
guildId=d.BaseUserInfo.GuildId,
marchDto=d.BaseUserWarInfo.BaseMarch
}
}
a:addRouteFinder(e)
end
end
end
function addRouteFinder(a,b)
a.routeDict=a.routeDict or{}
local c=b.data.marchDto
local d=b.data.uid
local e=b.data.guildId
local f=g.mainData.superMapMapData.builderData
local h=f:getItemTableByBuildId(c.CurrentBuildId).coor
local i=f:getItemTableByBuildId(c.TargetBuildId).coor
local j=c.MarchStartTime
local k=c.MarchEndTime-j
local l=g.timeManager:getServerTime()
local m=c.MarchNeedSec-(l-j)
local n=g.mainData.superMapMapData.userData
local o=e==n.userSelfInfo.BaseUserInfo.GuildId
local p=d==n.userSelfInfo.BaseUserInfo.Uid
if not a.routeDict[d]then
local q=function()
a:removeRouteFinder()
end
local r=a._map:getTileMaxZOrder()+g.superMapConst.ITEM_ZORDR_LV.route
local s=a._map:convertCoorGToP(h,ccp(0,0),true)
local t=a._map:convertCoorGToP(i,ccp(0,0),true)
local u={sp=s,ep=t,t=k,remTime=m,isSelf=p,isSelfGuild=o,callback=q}
local v=a.RouteFinder:new(u)
a._map:addChild(v)
v:getParent():reorderChild(v,r)
a.routeDict[d]=v
if d==n.userSelfInfo.BaseUserInfo.Uid then
AudioEngine.playEffectByID(787)
end
else
local w=a.routeDict[d]
w:startForward(m)
end
end
_B(_M,"onStateRmRouteFinder",5471,"removeRouteFinder",4646,"setlocalization",4138,"clearRouteFinders",4931,"dispose",6361) end)
_R("game/modules/superMap/mapView/panels/SuperMapClickBuildingInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapClickBuildingInfoCell=_RM"superMap.mapView.cells.SuperMapClickBuildingInfoCell"
SuperMapClickBuildingBattleCell=_RM"superMap.mapView.cells.SuperMapClickBuildingBattleCell"
SuperMapMapProxy=_RM"superMap.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"ctor",5339,"getName",475,"addNoter",6595,"removeNoter",7501,"initData",6404,"initLayout",8214,"tabsHandler",7348,"initList",4833,"_battleCellBenefitCreater",4091,"_cellBenefitCreater",4092,"gotoBattleList",1692,"refreshAllQuene",614,"dispose",4152) end)
_R("game/modules/superMap/mapView/panels/SuperMapClickBuildingPanel_2",function()return function(...)
module(...,seeall("ui.BasePanel"),package.seeall)LessTimeLabelAdapter=require("ui.LessTimeLabelAdapter")
SuperMapMapProxy=require("game.modules.superMap.mapView.mapProxy.SuperMapMapProxy")
ListViewWithBaseCellAdapter=require("ui.ListViewWithBaseCellAdapter")SuperMapClickBuildingCell_1=require("game.modules.superMap.mapView.cells.SuperMapClickBuildingCell1_2")
SuperMapClickBuildingCell_2=require("game.modules.superMap.mapView.cells.SuperMapClickBuildingCell2_2")
function ctor(self,options,data)super.ctor(self,options,data)self._proxy=SuperMapMapProxy:ins()self:initData(data)
self:initLayout()self:addNoter()self:setOutSideClose(true,true,true)sendNotification(g.superMapConst.CC_HIDE_MAP_ITEMS,false)
end function addNoter(self)regNotification(g.superMapConst.CC_PUSH_BUILD_GUILD_CHANGE,self.refreshAllQuene,self)
regNotification(g.superMapConst.CC_PUSH_USER_STATE_CHANGE,self.refreshAllQuene,self)regNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_BEGIN,self.battleBegin,self)
regNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_END,self.refreshAllQuene,self)regNotification(g.superMapConst.CC_PUSH_ENTER_MAP,self.refreshAllQuene,self)
regNotification(g.superMapConst.CC_PUSH_USER_POS_CHANGE,self.setButtonState,self)regNotification(g.superMapConst.CC_PUSH_BUILD_HP_CHANGE,self.updateBlood,self)
regNotification(g.superMapConst.CC_NOTE_GOTO_BATTLE_LIST,self.gotoBattleList,self)end
function removeNoter(self)if hasNotification(g.superMapConst.CC_PUSH_BUILD_GUILD_CHANGE,self)then
removeNotification(g.superMapConst.CC_PUSH_BUILD_GUILD_CHANGE,self)end if hasNotification(g.superMapConst.CC_PUSH_USER_STATE_CHANGE,self)then
removeNotification(g.superMapConst.CC_PUSH_USER_STATE_CHANGE,self)end if hasNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_BEGIN,self)then
removeNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_BEGIN,self)end if hasNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_END,self)then
removeNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_END,self)end if hasNotification(g.superMapConst.CC_PUSH_ENTER_MAP,self)then
removeNotification(g.superMapConst.CC_PUSH_ENTER_MAP,self)end if hasNotification(g.superMapConst.CC_PUSH_USER_POS_CHANGE,self)then
removeNotification(g.superMapConst.CC_PUSH_USER_POS_CHANGE,self)end if hasNotification(g.superMapConst.CC_PUSH_BUILD_HP_CHANGE,self)then
removeNotification(g.superMapConst.CC_PUSH_BUILD_HP_CHANGE,self)end if hasNotification(g.superMapConst.CC_NOTE_GOTO_BATTLE_LIST,self)then
removeNotification(g.superMapConst.CC_NOTE_GOTO_BATTLE_LIST,self)end end
function getName(self)return g.panelNameConst.superMapClickBuildingPanel_2 end
function initData(self,data)self.data=data self.userData=g.mainData.superMapMapData.userData self.selfInfo=self.userData:getSelfInfo()
self.tileObjectDto=data.tileObjectDto self.itemData=data.itemData self.isConnect=data.isConnect self.baseUserWarInfo=self._proxy.userData:getSelfBaseUserWarInfo()
self.configReader=g.databaseManager.clanContendReader:getRowById(1)end
function initLayout(self)self.panel=g.baseJsonUI:new("UI_clanContend_click_build2")self:addWidget(self.panel)
self.panel:addEvent(self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())self.Panel_touch=self.panel:getUIByName("Panel_touch")
self.Panel_attack=self.panel:getUIByName("Panel_attack")self.Panel_defense=self.panel:getUIByName("Panel_defense")
self.Panel_fight=self.panel:getUIByName("Panel_fight")self.Label_time=self.panel:getUIByName("Label_time")
self.Label_xue=self.panel:getUIByName("Label_xue")self.ProgressBar_xue=self.panel:getUIByName("ProgressBar_xue")
self.Label_fen=self.panel:getUIByName("Label_fen")self.Image_tipsBg=self.panel:getUIByName("Image_tipsBg")
self.Image_open=self.panel:getUIByName("Image_open")self.Button_jiasu=self.panel:getUIByName("Button_jiasu")
self.Button_attack=self.panel:getUIByName("Button_attack")self.Button_cd=self.panel:getUIByName("Button_cd")
self.Button_xingjun=self.panel:getUIByName("Button_xingjun")self.ListView_attack=self.panel:getUIByName("ListView_attack")
self.ListView_defense=self.panel:getUIByName("ListView_defense")self.ListView_fight=self.panel:getUIByName("ListView_fight")
self:initTime()self:updateTime()self:updateScore()self:updateBlood()self:attackList()self:defenseList()
self:fightList()self:setListData()self:setButtonState()self:setSelectBtnState()end
function initTime(self)local curBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId
local targetBuildId=self.itemData.BuildId if self.isConnect~=0 and curBuildId~=self.itemData.BuildId then
local isFight,BeginTime=self._proxy:getSelfIsFight()if self.baseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK and not isFight then
local cb=function(ret)if ret.MarchNeedSec and ret.MarchNeedSec~=0 then self.Label_time:setText(g.timeUtil:getTimeString(ret.MarchNeedSec))
end end self._proxy:sendGetMarchTime(targetBuildId,cb)end end end
function updateTime(self)local targetBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId
local currentBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId if targetBuildId==self.itemData.BuildId and self.baseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_MARCH then
local nowTime=g.timeManager:getServerTime()local residue_time=self.baseUserWarInfo.BaseMarch:getMarchResidue()
self:addTime(residue_time)elseif currentBuildId==self.itemData.BuildId and self.baseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK then
local isFight,BeginTime=self._proxy:getSelfIsFight()if isFight then local nowTime=g.timeManager:getServerTime()
local residue_time=BeginTime+self.configReader.attackBuild_time-nowTime self:addTime(residue_time)end end
end function addTime(self,residue_time)self:removeTime()self._timeLblAdapter=LessTimeLabelAdapter:new()
self._timeLblAdapter:regInfo(self.Label_time,self._lessTimerChangeFunc,self,self._lessTimerComplete,self)
self._timeLblAdapter:setLessTime(residue_time)end
function _lessTimerChangeFunc(self,sec)if not self.baseUserWarInfo.BaseMarch:isMarchCD()and not self.baseUserWarInfo.BaseMarch:isLimitMarch()then
self.Button_jiasu:setTouchEnabled(true)g.util:shader(self.Button_jiasu,0,true)else g.util:shader(self.Button_jiasu,1,true)
end return g.timeUtil:getTimeString(sec)end
function _lessTimerComplete(self)self:removeTime()end
function removeTime(self)if self._timeLblAdapter then self._timeLblAdapter:dispose()self._timeLblAdapter=nil
end end function updateScore(self)local db=self.itemData:getDb()self.Label_fen:setText(db.build_integral)
end function updateBlood(self)local curBlood=self.itemData.BuildHP local totalBlood=self.itemData:getDb().build_blood
self.Label_xue:setText(string.format("%s/%s",curBlood,totalBlood))self.ProgressBar_xue:setPercent(curBlood/totalBlood*100)
end function battleBegin(self,noter)local BattleArmy=noter.data if BattleArmy.DefUid==self.selfInfo.BaseUserInfo.Uid or BattleArmy.AtkUid==self.selfInfo.BaseUserInfo.Uid then
self:updateTime()end self:refreshAllQuene()end
function refreshAllQuene(self)self:setListData()self:setButtonState()end
function setListData(self)self.attQuene,self.defQuene=self._proxy:getAttackerAndDefanceQueneForThree(self.itemData)
self.fightQuene=self._proxy:getBuildFightQueneForTwo(self.itemData)self._proxy:setAutoAttackItemData(self.itemData,self.attQuene)
self.attack_listViewAdapter:resetData(self.attQuene)self.defense_listViewAdapter:resetData(self.defQuene)
self.fight_listViewAdapter:resetData(self.fightQuene)end
function attackList(self)self.attack_listViewAdapter=ListViewWithBaseCellAdapter:new()self.attack_listViewAdapter:regUI(self.ListView_attack,nil,124,5,1,366,0)
self.attack_listViewAdapter:regCellCreater(self.attackListCellBenefitCreater,self)end
function defenseList(self)self.defense_listViewAdapter=ListViewWithBaseCellAdapter:new()self.defense_listViewAdapter:regUI(self.ListView_defense,nil,124,5,1,366,0)
self.defense_listViewAdapter:regCellCreater(self.defenseListCellBenefitCreater,self)end
function fightList(self)self.fight_listViewAdapter=ListViewWithBaseCellAdapter:new()self.fight_listViewAdapter:regUI(self.ListView_fight,nil,124,5,1,366,0)
self.fight_listViewAdapter:regCellCreater(self.fightListCellBenefitCreater,self)end
function attackListCellBenefitCreater(self)local cell=self.attack_listViewAdapter:getCellByCellTypeFromPool("attackList")
if cell~=nil then return cell end cell=SuperMapClickBuildingCell_2:new()cell:setCellType("attackList")
return cell end function defenseListCellBenefitCreater(self)local cell=self.defense_listViewAdapter:getCellByCellTypeFromPool("defenseList")
if cell~=nil then return cell end cell=SuperMapClickBuildingCell_2:new()cell:setCellType("defenseList")
return cell end function fightListCellBenefitCreater(self)local cell=self.fight_listViewAdapter:getCellByCellTypeFromPool("fightList")
if cell~=nil then return cell end cell=SuperMapClickBuildingCell_1:new()cell:setCellType("fightList")
return cell end function gotoBattleList(self,noter)local data=self.data self:close()g.moduleManager.open(g.panelNameConst.superMapClickBuildingInfoPanel,{data=data,tabId=3})
end function createTabEvent(self)local tab={}tab["Panel_attack"]=function(...)local data=self.data self:close()
g.moduleManager.open(g.panelNameConst.superMapClickBuildingInfoPanel,{data=data,tabId=1})end tab["Panel_defense"]=function(...)
local data=self.data self:close()g.moduleManager.open(g.panelNameConst.superMapClickBuildingInfoPanel,{data=data,tabId=2})
end tab["Panel_fight"]=function(...)local data=self.data self:close()g.moduleManager.open(g.panelNameConst.superMapClickBuildingInfoPanel,{data=data,tabId=3})
end tab["Button_xingjun"]=function(...)if self.isConnect==0 then g.alertSuspend:showAlert(lang("translate_3662"))
return end local isFight=self._proxy:getSelfIsFight()local targetBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId
if self.baseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_MARCH then if targetBuildId==self.itemData.BuildId then
g.alertSuspend:showAlert(lang("translate_3662"))return end end if not(self.baseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK and not isFight)then
g.alertSuspend:showAlert(lang("translate_3662"))return end local cnFun=function()self:updateTime()end
self._proxy:sendMarch(self.itemData.BuildId,cnFun)end tab["Panel_touch"]=function(...)self._proxy:setAutoBattle(not self._proxy.isAutoBattle)
self:setSelectBtnState()end tab["Button_jiasu"]=function(...)if self.baseUserWarInfo.BaseMarch:isLimitMarch()then
local configReader=g.databaseManager.clanContendReader:getRowById(2)local text=string.format(lang("translate_3663"),configReader.minTime_walk)
g.alertSuspend:showAlert(text)return end if not self.baseUserWarInfo.BaseMarch:isMarchCD()then local configReader=g.databaseManager.clanContendReader:getRowById(2)
local walk_spend=g.mainData.superMapData:getSpeedUpCost()local text=string.format(lang("translate_3664"),walk_spend)
local confirmCallback=function()if self.baseUserWarInfo.BaseMarch:isLimitMarch()then local configReader=g.databaseManager.clanContendReader:getRowById(2)
local text=string.format(lang("translate_3663"),configReader.minTime_walk)g.alertSuspend:showAlert(text)
return end if not self:checkGoldNumFull(walk_spend)then return end g.util:shader(self.Button_jiasu,1,true)
local cbFun=function()g.mainData.userdata:delGoldRecharge(walk_spend)self:updateTime()g.alertSuspend:showAlert(lang("translate_3665"))
AudioEngine.playEffectByID(787)end self._proxy:sendMarchSpeedUp(cbFun)end local cancleCallback=function()
end local timeDes=lang("ui_4218")local time=self.baseUserWarInfo.BaseMarch:getMarchResidue()g.alertManager:showTimeAlerTips("functionKey_superMap_marchAcc_timeTips",text,confirmCallback,cancleCallback,timeDes,time)
else g.alertSuspend:showAlert(lang("translate_3642"))end end tab["Button_attack"]=function(...)if not self._proxy:checkIsAttack(self.itemData,self.attQuene,true)then return end
if self._proxy:getAutoCombat()then return end if self._proxy.isAutoBattle then self._proxy:setAutoAttackItemData(self.itemData,self.attQuene)
self:autoAttackHandler()else self:attackHandler()end end return tab end
function createTabSound(self)local tab={}tab["Panel_touch"]=g.soundConst.SOUND_CHAT_SEND_BTN tab["Panel_attack"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Panel_defense"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Panel_fight"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Button_jiasu"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_xingjun"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Button_attack"]=g.soundConst.SOUND_UI_NORMAL_CLICK return tab end
function autoAttackHandler(self)self.Button_attack:setVisible(true)g.util:shader(self.Button_attack,1,true)
self._proxy:autoAttackHandler()end
function attackHandler(self)local cbFun=function()AudioEngine.playEffectByID(785)self.Button_attack:setVisible(true)
g.util:shader(self.Button_attack,1,true)end self._proxy:sendChallenge(0,cbFun)end
function checkGoldNumFull(self,gold)if g.mainData.userdata.gold>=gold then return true else g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("buyCoin_4"),tip2=lang("buyCoin_5")})
return false end end function isSameGuildForAttackQuene(self,guildId)local guildId=self.userData.userSelfInfo.BaseUserInfo.GuildId
for i,data in ipairs(self.attQuene)do local userOtherInfo=data.user if userOtherInfo then if guildId~=userOtherInfo.BaseUserInfo.GuildId and userOtherInfo.BaseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK then
return false end end end return true end
function setButtonState(self)self.Button_xingjun:setVisible(false)self.Button_jiasu:setVisible(false)self.Button_attack:setVisible(false)
self.Button_cd:setVisible(false)self.Image_tipsBg:setVisible(false)local curBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId
local targetBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId if self.isConnect==0 then
self.Image_tipsBg:setVisible(true)self.Button_xingjun:setVisible(true)g.util:shader(self.Button_xingjun,1,true)
else local isFight=self._proxy:getSelfIsFight()if self.baseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_MARCH then
if targetBuildId==self.itemData.BuildId then if not self.baseUserWarInfo.BaseMarch:isMarchCD()and not self.baseUserWarInfo.BaseMarch:isLimitMarch()then
self.Button_jiasu:setVisible(true)self.Button_jiasu:setTouchEnabled(true)g.util:shader(self.Button_jiasu,0,true)
else self.Button_jiasu:setVisible(true)g.util:shader(self.Button_jiasu,1,true)end else self.Button_xingjun:setVisible(true)
g.util:shader(self.Button_xingjun,1,true)end elseif curBuildId==self.itemData.BuildId then local selfGuild=self.userData.userSelfInfo.BaseUserInfo.GuildId
if selfGuild~=self.itemData.GuildId then if not self.itemData:isOccupied()then if not self._proxy:getAutoCombat()and not isFight and self:isSameGuildForAttackQuene(selfGuild)and self.baseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK then
self.Button_attack:setVisible(true)self.Button_attack:setTouchEnabled(true)g.util:shader(self.Button_attack,0,true)
else self.Button_attack:setVisible(true)g.util:shader(self.Button_attack,1,true)end else local buildid=self.itemData.BuildId
local guildId=self.itemData.GuildId local isEmpty=self.userData:isEmptyForDefendQuene(buildid,guildId)if isEmpty and not isFight and not self._proxy:getAutoCombat()then
self.Button_attack:setVisible(true)self.Button_attack:setTouchEnabled(true)g.util:shader(self.Button_attack,0,true)
else self.Button_attack:setVisible(true)g.util:shader(self.Button_attack,1,true)end end else self.Button_attack:setVisible(true)
g.util:shader(self.Button_attack,1,true)end else if self.baseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK and not isFight then
self.Button_xingjun:setVisible(true)self.Button_xingjun:setTouchEnabled(true)g.util:shader(self.Button_xingjun,0,true)
else self.Button_xingjun:setVisible(true)g.util:shader(self.Button_xingjun,1,true)end end end end
function setSelectBtnState(self)if self._proxy.isAutoBattle then self.Image_open:setVisible(true)else
self.Image_open:setVisible(false)end end
function dispose(self)self:removeNoter()self.attack_listViewAdapter:dispose()self.defense_listViewAdapter:dispose()
self.fight_listViewAdapter:dispose()sendNotification(g.superMapConst.CC_HIDE_MAP_ITEMS,true)self._proxy=nil
self:removeTime()super.dispose(self)end
end end,true)
_R("game/modules/superMap/mapView/panels/SuperMapEnemyAttackPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapEnemyAttackCell=_RM"superMap.mapView.cells.SuperMapEnemyAttackCell"
_B(_M,"dispose",1271,"ctor",4957,"initLayout",3438,"initList",4836,"_cellBenefitCreater",4093,"getName",477) end)
_R("game/modules/superMap/mapView/panels/SuperMapFightReportPersonPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapMapProxy=_RM"superMap.mapView.mapProxy.SuperMapMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapFightReportPersonCell=_RM"superMap.mapView.cells.SuperMapFightReportPersonCell"
_B(_M,"dispose",1271,"ctor",5679,"initListData",6537,"initLayout",5354,"initlist",4834,"cellBenefitCreater",4094,"resetData",931,"createTabEvent",533,"createTabSound",533,"getName",479) end)
_R("game/modules/superMap/mapView/panels/SuperMapFightReportTeamPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapMapProxy=_RM"superMap.mapView.mapProxy.SuperMapMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapTimeUtil=_RM"superMap.enterView.SuperMapTimeUtil"
SuperMapFightReportTeamCell=_RM"superMap.mapView.cells.SuperMapFightReportTeamCell"
_B(_M,"dispose",1271,"ctor",6510,"initLayout",5358,"initlist",4835,"cellBenefitCreater",4095,"resetList",1800,"resetData",6947,"getUserKillNum",5283,"userExListSort",6214,"createTabEvent",533,"createTabSound",37,"getName",480) end)
_R("game/modules/superMap/mapView/panels/SuperMapGameOverPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapConst=_RC"SuperMapConst"
SuperMapTimeUtil=_RM"superMap.enterView.SuperMapTimeUtil"
SuperMapMapProxy=_RM"superMap.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"ctor",5183,"initLayput",5993,"setData",7475,"createTabEvent",6111,"backScene",2066,"createTabSound",3369,"getName",481,"dispose",959) end)
_R("game/modules/superMap/mapView/panels/SuperMapMapViewPanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"dispose",2,"ctor",1762,"initLayout",4908,"createTabEvent",2748,"createTabSound",1920,"getName",483) end)
