local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/superMapBrawl/SuperMapNetwork",function(...) module(...,seeall("lib.Class"),_PS)
kETClosedEvent='SuperMapNetwork.onClosed'
mToken=nil
mOffset=nil
mId=nil
mContext=nil
mConn=nil
_ins=nil
_timestamp_map=nil
_timestamp_last_send=nil
log_print=nil
_B(_M,"ins",951,"ctor",3972,"connect",6484,"onBodyData",8352)
function onClosed(a)
sendNotification(g.superMapBrawlConst.CC_NOTE_NETWORKCLOSED)
a.mConn=nil
a._timestamp_map={}
a._timestamp_last_send=nil
if a.mContext[kETClosedEvent]~=nil then
local b=a.mContext[kETClosedEvent]
b[1]()
end
end
_B(_M,"sendMsg",8022,"close",2953,"regPushCallback",4961,"removePushCallback",4217) end)
_R("game/modules/superMapBrawl/SuperMapProxy",function(...) module(...,_SC"BaseProxy",_PS)
SuperMapBrawlConst=_RC"SuperMapBrawlConst"
SuperMapTimeUtil=_RM"superMapBrawl.enterView.SuperMapTimeUtil"
SuperMapRankItemDto=_RM"superMapBrawl.mapView.mapDto.SuperMapRankItemDto"
_ins=nil
_B(_M,"ins",951,"ctor",5690,"toString",5,"essentialData",684,"parseData",2)
function getTeamRankListData(a,b,c)
local d=SuperMapTimeUtil:getCurPhases()[4]
local e=SuperMapTimeUtil:getcountDown()
local f=d
if e==SuperMapBrawlConst.COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE and SuperMapTimeUtil:getIsMonthly(f)then
f=f-1
end
if e==SuperMapBrawlConst.COMPETITION_PHASE.PREPARATION_PHASE and not SuperMapTimeUtil:getIsMonthly(f)then
f=f-1
end
g.network:sendMsg("crossGuildWarDev.getGuildRankList",function(c)a:upDataSuccessed(c,b)end,{f})
end
function getPersonRankListData(a,b)
g.network:sendMsg("crossGuildWarDev.getPersonalRankList",function(c)a:upDataSuccessed(c,b)end,{0,50})
end
function getSmashRankList(a,b)
local c=SuperMapTimeUtil:getCurPhases()[4]
local d=SuperMapTimeUtil:getcountDown()
local e=c
if d==SuperMapBrawlConst.COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE and SuperMapTimeUtil:getIsMonthly(e)then
e=e-1
end
if d==SuperMapBrawlConst.COMPETITION_PHASE.PREPARATION_PHASE and not SuperMapTimeUtil:getIsMonthly(e)then
e=e-1
end
g.network:sendMsg("crossGuildWarDev.getSmashRankList",function(c)a:upDataSuccessed(c,b)end,{e})
end
function upDataSuccessed(a,b,c)
a._rankDataMap[a.rankTabIndex]={}
if b["rank_list"]then
local d=1
for e,f in pairs(b["rank_list"])do
local h=tonumber(e)
local i=SuperMapRankItemDto:new()
i:parseData(f,d,h,a.tabIndex)
table.insert(a._rankDataMap[a.rankTabIndex],d,i)
d=d+1
end
end
local j=SuperMapRankItemDto:new()
j.tabIndex=a.tabIndex
if b["self_rank"]==0 then
a.guildsData=g.mainData.superMapBrawlMapData.guildsData
a.userData=g.mainData.superMapBrawlMapData.userData
a.userSelfInfo=a.userData:getSelfInfo()
j.uname=g.mainData.userdata.uname
j.guild_name=a.guildsData:getGuildInfoById(a.userSelfInfo.BaseUserInfo.GuildId).GuildName or""
j.dress_id=g.mainData.userdata.dress_id
j.level=g.mainData.userdata.level
j.quality=g.mainData.herosData:getMajorHeroInfo():getQuality()
j.fighting=g.mainData.userdata.fc
j.server_id=g.mainData.userdata.server_id
j.avatar_id=g.mainData.userdata.avatar_id
j.rank=0
j.guild_icon=g.mainData.legionCrossServerData:getGuildIconId()or 1
else
local k=b["self_rank"]
j=a._rankDataMap[a.rankTabIndex][k]
end
a._rankDataMap[a.rankTabIndex]["self_data"]=j
if c then
c()
end
end
_B(_M,"getRankListContentData",1311,"getSelfContent",1801,"onSendGetGuildLeaderInfo",7141,"getFriendMoreData",7749,"getRewardViewDataByType",6759)
function recvTaskReward(a,b,c)
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_DEV_RECVTASKREWARD,function(d)a:onRecvTaskReward(d,b,c)end,{b})
end
function onRecvTaskReward(a,b,c,d)
if b=="ok"then
for e,f in pairs(c)do
a:getTaskDataByTaskId(f)[2]=g.timeManager:getServerTime()
end
d()
sendNotification(g.superMapBrawlConst.CC_NOTE_MAP_TASK_RP)
g.mainData.superMapBrawlTaskData:updateRedState()
end
end
function getTaskDataByTaskId(a,b)
return g.mainData.superMapBrawlTaskData:getTaskDataByTaskId(b)
end
_B(_M,"getTaskListByTargetType",6760) end)
_R("game/modules/superMapBrawl/SuperMapScene",function(...) module(...,_SU"BaseScene",_PS)
SuperMapTimeUtil=_RM"superMapBrawl.enterView.SuperMapTimeUtil"
SuperMapBrawlConst=_RC"SuperMapBrawlConst"
SuperMapMapProxy=_RM"superMapBrawl.mapView.mapProxy.SuperMapMapProxy"
MapDataDto=_RU"tiledMap.mapDto.MapDataDto"
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
SuperMapSmallMapView=_RM"superMapBrawl.mapView.maps.SuperMapSmallMapView"
SuperMapTiledMap=_RM"superMapBrawl.mapView.maps.SuperMapTiledMap"
SuperMapBrawlTiledMap=_RM"superMapBrawl.mapView.maps.SuperMapBrawlTiledMap"
TiledMapCamera=_RU"tiledMap.TiledMapCamera"
SuperMapBtnsItem=_RM"superMapBrawl.mapView.mapComponent.SuperMapBtnsItem"
SuperMapPriceItem=_RM"superMapBrawl.mapView.mapComponent.SuperMapPriceItem"
SuperMapReviveItem=_RM"superMapBrawl.mapView.mapComponent.SuperMapReviveItem"
SuperMapChatItem=_RM"superMapBrawl.mapView.mapComponent.SuperMapChatItem"
SuperMapTimeItem=_RM"superMapBrawl.mapView.mapComponent.SuperMapTimeItem"
SuperMapVictoryTipsItem=_RM"superMapBrawl.mapView.mapComponent.SuperMapVictoryTipsItem"
_B(_M,"dispose",7509)
function ctor(a)
super.ctor(a)
a.isWarnEnd=true
a._proxy=SuperMapMapProxy:ins()
a:addResCache()
a:initTestData()
a:initLayout()
a:_addNoter()
local b=function(b,c)
if b["ret"]=="ok"then
local d=function()
end
g.mainData.superMapBrawlMapData:setLoginRet(b)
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
a.builderData=g.mainData.superMapBrawlMapData.builderData
a.userData=g.mainData.superMapBrawlMapData.userData
a.guildsData=g.mainData.superMapBrawlMapData.guildsData
a._proxy.builderData=g.mainData.superMapBrawlMapData.builderData
a._proxy.userData=g.mainData.superMapBrawlMapData.userData
a._proxy.guildsData=g.mainData.superMapBrawlMapData.guildsData
if g.mainData.superMapBrawlData.isShowGuide then
g.moduleManager.open(g.panelNameConst.superMapBrawlGuidePanel)
end
a:initScene()
a:sceneReady()
end
_B(_M,"addResCache",4978,"removeResCache",4979)
function _addNoter(a)
regNotification(g.superMapBrawlConst.CC_NOTI_TOUCH_MAP,a.mapTouchHandler,a)
regNotification(g.superMapBrawlConst.CC_HIDE_MAP_ITEMS,a.mapItemHideHandler,a)
regNotification(g.superMapBrawlConst.CC_PUSH_USER_REVIVE_CHANGE,a.userReviveHandler,a)
regNotification(g.superMapBrawlConst.CC_PUSH_USER_STATE_CHANGE,a.userStateHandler,a)
regNotification(g.superMapBrawlConst.CC_SET_LOCALIZATION,a.setLocalizationHandler,a)
regNotification(g.noteConst.NETWORK_CLOSE,a.onClosedEvent,a)
regNotification(g.superMapBrawlConst.CC_NOTE_NETWORKCLOSED,a.onClosedEvent,a)
regNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_END,a.onBattleEnd,a)
regNotification(g.superMapBrawlConst.CC_PUSH_BUILD_GUILD_CHANGE,a.onBuildGuildChange,a)
regNotification(g.superMapBrawlConst.CC_PUSH_BATTLE_RESULT,a.onBattleResult,a)
regNotification(g.superMapBrawlConst.CC_NOTI_PUSH_ALLDATA,a.regPushAllData,a)
regNotification(g.superMapBrawlConst.CC_PUSH_BUILD_HP_CHANGE,a.regPushBuildListChange,a)
regNotification(g.superMapBrawlConst.CC_NOTE_STAY_SOCKET,a.regStaySocket,a)
regNotification(g.superMapBrawlConst.CC_NOTE_ENTER_BRAWL,a.regEnterBrawl,a)
end
function _removeNoter(a)
if hasNotification(g.superMapBrawlConst.CC_NOTI_TOUCH_MAP,a)then
removeNotification(g.superMapBrawlConst.CC_NOTI_TOUCH_MAP,a)
end
if hasNotification(g.superMapBrawlConst.CC_HIDE_MAP_ITEMS,a)then
removeNotification(g.superMapBrawlConst.CC_HIDE_MAP_ITEMS,a)
end
if hasNotification(g.superMapBrawlConst.CC_PUSH_USER_REVIVE_CHANGE,a)then
removeNotification(g.superMapBrawlConst.CC_PUSH_USER_REVIVE_CHANGE,a)
end
if hasNotification(g.superMapBrawlConst.CC_PUSH_USER_STATE_CHANGE,a)then
removeNotification(g.superMapBrawlConst.CC_PUSH_USER_STATE_CHANGE,a)
end
if hasNotification(g.superMapBrawlConst.CC_SET_LOCALIZATION,a)then
removeNotification(g.superMapBrawlConst.CC_SET_LOCALIZATION,a)
end
if hasNotification(g.superMapBrawlConst.CC_NOTE_NETWORKCLOSED,a)then
removeNotification(g.superMapBrawlConst.CC_NOTE_NETWORKCLOSED,a)
end
if hasNotification(g.noteConst.NETWORK_CLOSE,a)then
removeNotification(g.noteConst.NETWORK_CLOSE,a)
end
if hasNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_END,a)then
removeNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_END,a)
end
if hasNotification(g.superMapBrawlConst.CC_PUSH_BUILD_GUILD_CHANGE,a)then
removeNotification(g.superMapBrawlConst.CC_PUSH_BUILD_GUILD_CHANGE,a)
end
if hasNotification(g.superMapBrawlConst.CC_PUSH_BATTLE_RESULT,a)then
removeNotification(g.superMapBrawlConst.CC_PUSH_BATTLE_RESULT,a)
end
if hasNotification(g.superMapBrawlConst.CC_NOTI_PUSH_ALLDATA,a)then
removeNotification(g.superMapBrawlConst.CC_NOTI_PUSH_ALLDATA,a)
end
if hasNotification(g.superMapBrawlConst.CC_PUSH_BUILD_HP_CHANGE,a)then
removeNotification(g.superMapBrawlConst.CC_PUSH_BUILD_HP_CHANGE,a)
end
if hasNotification(g.superMapBrawlConst.CC_NOTE_STAY_SOCKET,a)then
removeNotification(g.superMapBrawlConst.CC_NOTE_STAY_SOCKET,a)
end
if hasNotification(g.superMapBrawlConst.CC_NOTE_ENTER_BRAWL,a)then
removeNotification(g.superMapBrawlConst.CC_NOTE_ENTER_BRAWL,a)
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
local b,c,d=SuperMapTimeUtil:getcountDown()
if b>=g.superMapBrawlConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
g.alertSuspend:showAlert(lang("translate_3758"))
return
else
a:clickRebornBtn()
end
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
if c==g.superMapBrawlConst.EGuildWarUserState.GWUS_MARCH then
g.alertSuspend:showAlert(string.format(lang("translate_3605")))
return false
end
local d=a._proxy:getSelfIsFight()
if d then
g.alertSuspend:showAlert(string.format(lang("translate_3606")))
return false
end
if c==g.superMapBrawlConst.EGuildWarUserState.GWUS_GAME_OVER then
g.alertSuspend:showAlert(string.format(lang("translate_3607")))
return false
end
if c~=g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK then
return false
end
return true
end
_B(_M,"sendReborn",2851,"showMask",1595,"moveHideItems",7817,"mapItemHideHandler",6931,"userReviveHandler",4338)
function userStateHandler(a,b)
local c=b.data
if c.uid==a.userData.userSelfInfo.BaseUserInfo.Uid then
if c.oldSt==g.superMapBrawlConst.EGuildWarUserState.GWUS_MARCH then
g.alertSuspend:showAlert(lang("translate_3608"))
AudioEngine.playEffectByID(93)
end
end
if a.userData.userSelfInfo.BaseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEAD then
local d=b.data
if d.uid==a.userData.userSelfInfo.BaseUserInfo.Uid then
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.superMapBrawlClickBuildingPanel_2)then
g.moduleManager.close(g.panelNameConst.superMapBrawlClickBuildingPanel_2)
end
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.superMapBrawlClickBuildingInfoPanel)then
g.moduleManager.close(g.panelNameConst.superMapBrawlClickBuildingInfoPanel)
end
a:showMask(true)
a.reviveItem:setData()
a.timeItem:setWatchFightStateShow()
end
end
end
_B(_M,"setLocalizationHandler",2496)
function initScene(a)
local b,c,d=SuperMapTimeUtil:getcountDown()
if b>=SuperMapBrawlConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
a.notPlayGuide=true
a:addBrawlSuperMap()
a:addBrawlSuperMapSmallMapView()
else
a:addSuperMap()
a:addSuperMapSmallMapView()
end
local e=string.format("%s%s",g.resPathConst.UiSource,"clanContend/clanContend_title2.png")
a.Image_title:loadTexture(e)
a:initItems()
a.curPhase=0
a:setItemsStateByPhase()
a:addPhaseTime()
end
function setItemsStateByPhase(a)
a.phase,a.startTime,a.countTime=SuperMapTimeUtil:getcountDown()
if a.curPhase==a.phase then
return
end
sendNotification(g.superMapBrawlConst.CC_NOTI_PHASE_CHANGE,{oldPhase=a.curPhase,nowPhase=a.phase})
if a.curPhase==SuperMapBrawlConst.COMPETITION_PHASE.CONFUSED_PHASE and a.phase==SuperMapBrawlConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
g.mainData.superMapBrawlMapData:resetBrawlData()
end
a.curPhase=a.phase
if a.curPhase==SuperMapBrawlConst.COMPETITION_PHASE.PROTECT_PHASE or a.curPhase==g.superMapBrawlConst.COMPETITION_PHASE.CONFUSED_PHASE or a.curPhase==SuperMapBrawlConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
if not a.userData.userSelfInfo.BaseUserWarInfo:isGameOver()and a.userData.userSelfInfo.BaseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_WATCH then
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
if a.curPhase==SuperMapBrawlConst.COMPETITION_PHASE.COMPETITION_PREPARE then
a.Button_juntuan:setVisible(true)
a.Button_shouhui:setVisible(true)
a:showMask(true)
elseif a.curPhase==SuperMapBrawlConst.COMPETITION_PHASE.PROTECT_PHASE then
a.Button_juntuan:setVisible(true)
a.Button_shouhui:setVisible(true)
elseif a.curPhase==SuperMapBrawlConst.COMPETITION_PHASE.CONFUSED_PHASE then
a.Button_juntuan:setVisible(true)
a.Button_shouhui:setVisible(true)
elseif a.curPhase==SuperMapBrawlConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
print("&&&&&&&&&&&&&&&&",g.timeManager:getServerTime())
a.Button_juntuan:setVisible(true)
a.Button_shouhui:setVisible(true)
if not a.notPlayGuide then
a._proxy:transBrawlScene()
end
elseif a.curPhase==SuperMapBrawlConst.COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE then
a.Button_juntuan:setVisible(false)
a.Button_shouhui:setVisible(false)
else
a.Button_juntuan:setVisible(false)
a.Button_shouhui:setVisible(false)
end
end
_B(_M,"addPhaseTime",3219,"removePhaseTime",2580,"initItems",7900)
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
a.sMap:regMapData(b,a.Panel_map,g.superMapBrawlConst.CC_NOTI_TOUCH_MAP,d)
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
_B(_M,"addSuperMapSmallMapView",6945)
function mapTouchHandler(a,b)
local c,d,e=SuperMapTimeUtil:getcountDown()
if c<=g.superMapBrawlConst.COMPETITION_PHASE.COMPETITION_PREPARE then
g.alertSuspend:showAlert(string.format(lang("translate_3609")))
return
end
if c==g.superMapBrawlConst.COMPETITION_PHASE.CONFUSED_PHASE and g.timeManager:getServerTime()>=e then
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
sendNotification(g.superMapBrawlConst.CC_NOTI_GAME_OVER)
if a.Button_start then
a.Button_start:setVisible(false)
end
local d=g.moduleManager.getCurrentSceneName()
if d==g.sceneNameConst.superMapBrawlScene then
g.moduleManager.open(g.panelNameConst.superMapBrawlGameOverPanel,c)
else
a.gameOverData=c
a.isOpenGameOverPanel=true
end
a.phase,a.startTime,a.countTime=SuperMapTimeUtil:getcountDown()
end
function upToTop(a)
if a.isOpenGameOverPanel then
g.moduleManager.open(g.panelNameConst.superMapBrawlGameOverPanel,a.gameOverData)
a.isOpenGameOverPanel=false
end
end
_B(_M,"regPushBuildListChange",7074,"testSpine",8276,"regStaySocket",1608)
function regEnterBrawl(a,b)
if a.sMap then
a.sMap:dispose()
a.sMap:removeFromParentAndCleanup(true)
a.sMap=nil
end
if a.smView then
a.smView:dispose()
a.smView:removeFromParentAndCleanup(true)
a.smView=nil
end
g.moduleManager.forceCloseAllPanel()
if a.reviveItem then
a.reviveItem:setData()
end
a:addBrawlSuperMap()
a:addBrawlSuperMapSmallMapView()
end
function addBrawlSuperMap(a)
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
a.sMap=SuperMapBrawlTiledMap:new()
local d=a:getTouchPriority()or-2
a.sMap:regMapData(b,a.Panel_map,g.superMapBrawlConst.CC_NOTI_TOUCH_MAP,d)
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
local j=a._proxy:getMapStartPos()
a.sMap:setlocalization(j,true)
a.sMap:setScaleAct(-0.4)
end
_B(_M,"addBrawlSuperMapSmallMapView",6945) end)
_R("game/modules/superMapBrawl/enterView/SuperMapEnterPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapTimeUtil=_RM"superMapBrawl.enterView.SuperMapTimeUtil"
SuperMapEnterProxy=_RM"superMapBrawl.enterView.SuperMapEnterProxy"
SuperMapConst=_RC"SuperMapBrawlConst"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRankcell=_RM"superMapBrawl.enterView.cell.SuperMapRankcell"
SuperMapOpponentcell=_RM"superMapBrawl.enterView.cell.SuperMapOpponentcell"
function ctor(a)
super.ctor(a)
g.mainData.superMapBrawlData:resetState()
a.proxy=a:getProxy()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
_B(_M,"getProxy",241,"dataReady",5846,"initData",4240)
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
a.onHookBtn:setVisible(false)
a.zhousaiPanel=a.layout:getUIByName("Panel_zhousai")
a.label_court=a.layout:getUIByName("Label_court")
a.Image_red=a.layout:getUIByName("Image_red")
a.Image_onHook_red=a.layout:getUIByName("Image_onHook_red")
a.Image_onHook_red:setVisible(g.mainData.superMapBrawlData:checkOnHookRedPoint())
a.Image_title=a.layout:getUIByName("Image_title")
a.Image_title:loadTexture("jsonUI/uiSource/clanContend/clanContend_title2.png")
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function refreshOnHookRed(a,b)
local c=b.data
a.Image_onHook_red=a.layout:getUIByName("Image_onHook_red")
a.Image_onHook_red:setVisible(g.mainData.superMapBrawlData:checkOnHookRedPoint(c))
end
function setSignInfo(a)
local b=g.mainData.superMapBrawlData:getMatchConfigDB()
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
if d and b==c.COMPETITION_BRAWL_PHASE then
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
local k=((b>=c.REGISTRATION_DISPLAY_PHASE and b<=c.CONFUSED_PHASE)
or b==c.COMPETITION_BRAWL_PHASE)and#h==0
a.Panel_rule:setVisible((f or k)and d)
a:_updateTabState()
a.signBtn:setVisible(a.curPhase==c.REGISTRATION_PHASE and not a.proxy:isSign())
f=(a.curPhase>c.REGISTRATION_DISPLAY_PHASE and a.curPhase<=c.CONFUSED_PHASE)
or a.curPhase==c.COMPETITION_BRAWL_PHASE
a.fightBtn:setVisible(f)
d=not a.proxy:getIsMonthly(a.proxy:getCurPhase()[4])
f=a.curPhase==c.REGISTRATION_PHASE or a.curPhase==c.REGISTRATION_DISPLAY_PHASE
a.isSign:setVisible(a.proxy:isSign()and f and d)
a:setSignInfo()
a.zhousaiPanel:setVisible(not a.proxy:getIsMonthly(a.curPage))
j=lang("ui_4209")
local l=g.mainData.superMapBrawlData:getBfIndex(a.curPage)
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
g.mainData.superMapBrawlData:setCurPage()
a.proxy:sendMatch()
a.curPage=a.proxy:getRoundSession()
a:refreshUI()
end
b["Button_shuoming"]=function()
g.moduleManager.open(g.panelNameConst.introductionPanel,115)
end
b["Button_liucheng"]=function()
a.proxy:sendPromoted()
end
b["Button_rewardPreview"]=function()
g.moduleManager.open(g.panelNameConst.superMapBrawlRewardViewPanel)
end
b["Button_back"]=function()
a:close()
end
b["Button_zhanbao"]=function()
g.moduleManager.open(g.panelNameConst.superMapBrawlFightReportTeamPanel,a.curPage)
end
b["Button_onHook"]=function()
a.proxy:getOnHookInfo(function(a)
g.moduleManager.open(g.panelNameConst.superMapBrawlOnHookPanel,a)
end)
end
for c=1,5 do
b[string.format("Button_week_%d",c)]=function()
a.curPage=c
g.mainData.superMapBrawlData:setCurPage(a.curPage)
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
_B(_M,"_updateTabState",6434,"initTimer",7229,"setTaskRpState",1623,"_addNoter",5547,"_removeNoter",4611,"removeListView",4259,"dispose",4350)
function getName(a)return g.panelNameConst.superMapBrawlEnterPanel end end)
_R("game/modules/superMapBrawl/enterView/SuperMapEnterProxy",function(...) module(...,_SC"BaseProxy",_PS)
SuperMapTimeUtil=_RM"superMapBrawl.enterView.SuperMapTimeUtil"
SuperMapConst=_RC"SuperMapBrawlConst"
LegionCrossServerConst=_RC"LegionCrossServerConst"
_ins=nil
_B(_M,"ins",951)
function essentialData(a)return{g.mainData.superMapBrawlData}end
_B(_M,"ctor",223,"getPageData",245,"getRoundSession",728,"getIsMonthly",749,"getPagePhase",4885,"getCurPhase",244)
function getSelfRankInfo(a,b)return g.mainData.superMapBrawlData:getSelfRankInfo(b)end
function getRankPlayers(a,b)return g.mainData.superMapBrawlData:getRankList(b)end
function getOpponentPlayers(a)return g.mainData.superMapBrawlData:getCondidateList()end
function getPromotedList(a)return g.mainData.superMapBrawlData:getromotedList()end
function getCondition(a)return g.mainData.superMapBrawlData:getCondition()end
function sendPromoted(a,b)
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_DEV_GRTPROMOTED,function(a,b)
g.moduleManager.open(g.panelNameConst.superMapBrawlSchedulePanel,a)
end,{})
end
function sendSign(a,b)
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_DEV_REGISTER,function(a,b)
if a.ret=="no_permission"then
return g.alertSuspend:showAlert(lang("translate_3612"))
end
g.mainData.superMapBrawlData:setCondition(a.limit)
if a.ret=="limit"then
return g.alertSuspend:showAlert(lang("translate_3613"))
end
if a.ret=="have_reg"then
g.alertSuspend:showAlert(lang("translate_3614"))
g.mainData.superMapBrawlData:setIsSign()
end
if a.ret=="ok"then
g.alertSuspend:showAlert(lang("translate_3615"))
g.mainData.superMapBrawlData:setIsSign()
end
sendNotification(g.noteConst.NOTE_CROSSGUILDWAR_RNTER_REFRESH)
end,{})
end
function sendMatch(a,b)
if not g.mainData.superMapBrawlData:canJoin()then
return g.alertSuspend:showAlert(lang("translate_3616"))
end
g.moduleManager.open(g.sceneNameConst.superMapBrawlScene,{isRequest=false},true)
end
function sendGuildRankList(a,b,c)
if#g.mainData.superMapBrawlData:getRankList(b)>0 then
c()
return
end
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_DEV_GUILDRANK,function(a,d)
g.mainData.superMapBrawlData:setRankList(a.rank_list,b)
g.mainData.superMapBrawlData:setBfIndex(a.bf_index,b)
c()
end,{tonumber(b)})
end
function sendGuildPromotedList(a,b)
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_DEV_GRTPROMOTED,function(a,c)
g.mainData.superMapBrawlData:setPromotedList(a)
b()
end,{})
end
function getOnHookInfo(a,b)
g.network:sendMsg(
g.netConst.CS_CC_GET_ONHOOK_INFO_DEV,
function(a,c)
if a.build_code==3 then
if b then b(a)end
else
if a.build_code==1 then
g.alertSuspend:showAlert(lang("translate_3763"))
elseif a.build_code==2 then
g.alertSuspend:showAlert(lang("translate_3764"))
end
end
end
)
end
_B(_M,"getOnHookSortData",5977)
function sendReceiveOnHook(a,b)
g.network:sendMsg(
g.netConst.CS_CC_RECEIVE_PORCEED_DEV,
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
_B(_M,"getOnHookRewardData",8136)
function isSign(a)return g.mainData.superMapBrawlData:getIsSign()end
function canJoin(a)return g.mainData.superMapBrawlData:canJoin()end
function openMapLegionInfo(a,b,c)
local d=g.mainData.superMapBrawlData:getMatchConfigDB()
local e,f=SuperMapTimeUtil:getRoundAndBeiginTime()
local h=g.mainData.superMapBrawlData:getCurPage()or SuperMapTimeUtil:getCurPhases()[4]
local i=a:getIsMonthly(h)
if c and i then
local j=SuperMapTimeUtil:getCurSessionPhases(h)
local k=SuperMapConst.COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE
if g.timeManager:getServerTime()<j[k][1]+f+d.reserveCount_time then
return g.alertSuspend:showAlert(lang("translate_3617"))
end
end
g.moduleManager.open(g.panelNameConst.superMapBrawlLegionInfoPanel,b)
end end)
_R("game/modules/superMapBrawl/enterView/SuperMapLegionInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapLegionInfoProxy=_RM"superMapBrawl.enterView.SuperMapLegionInfoProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapLegionInfocell=_RM"superMapBrawl.enterView.cell.SuperMapLegionInfocell"
SuperMapConst=_RC"SuperMapBrawlConst"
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
local j=g.mainData.superMapBrawlData:getLegionInfo()
for k,l in ipairs(j)do
l.guild_name=a.data.guild_name
end
a._listViewPlayerAdapter:resetData(j)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabSound",533,"createEventTable",533,"addNoter",2,"removeNoter",2,"dispose",2943)
function getName(a)return g.panelNameConst.superMapBrawlLegionInfoPanel end end)
_R("game/modules/superMapBrawl/enterView/SuperMapLegionInfoProxy",function(...) module(...,_SC"BaseProxy",_PS)
SuperMapTimeUtil=_RM"superMapBrawl.enterView.SuperMapTimeUtil"
SuperMapConst=_RC"SuperMapBrawlConst"
_ins=nil
_crossGuildId=nil
_B(_M,"ins",951,"ctor",223)
function _moduleRequestMethodName(a)return g.netConst.CS_CROSSGUILDWAR_DEV_JOINMEMBERLIST end
function parseData(a,b)g.mainData.superMapBrawlData:setLegionInfo(b)end
function _moduleRequestArgs(a)
local b=SuperMapTimeUtil:getCurPhases()[4]
local c=SuperMapTimeUtil:getcountDown()
local d=b
if c==SuperMapConst.COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE and SuperMapTimeUtil:getIsMonthly(round)then
d=d-1
end
if c==SuperMapConst.COMPETITION_PHASE.PREPARATION_PHASE and not SuperMapTimeUtil:getIsMonthly(round)then
d=d-1
end
local e=g.mainData.superMapBrawlData:getCurPage()or d
return{e,a._crossGuildId}
end
_B(_M,"setRequestArgs",197) end)
_R("game/modules/superMapBrawl/enterView/SuperMapOnHookPanel",function(...) module(...,_SU"BasePanel",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapEnterProxy=_RM"superMapBrawl.enterView.SuperMapEnterProxy"
SuperMapOnHookCell=_RM"superMapBrawl.enterView.cell.SuperMapOnHookCell"
SuperMapOnHookRewardCell=_RM"superMapBrawl.enterView.cell.SuperMapOnHookRewardCell"
SuperMapTimeUtil=_RM"superMapBrawl.enterView.SuperMapTimeUtil"
function getName(a)return g.panelNameConst.superMapBrawlOnHookPanel end
_B(_M,"addNoter",2,"removeNoter",2,"ctor",6485,"dataReady",2357,"loadRes",2,"removeRes",2,"_initLayout",5882,"createTabEvent",7906,"createTabSound",1962,"initPanel",5026,"initReward",7164,"refreshPanel",159,"initListView",4534,"cellCreaterFunc",1796,"refreshListView",3705,"initRewardListView",4535,"cellCreaterRewardFunc",1797,"refreshRewardListView",6155,"updateTimer",3979,"updateTimeInfo",6421,"addTime",5568,"_lessTimerChangeFunc",8085,"_lessTimerComplete",168,"removeTime",2120,"dispose",5596) end)
_R("game/modules/superMapBrawl/enterView/SuperMapSchedulePanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapEnterProxy=_RM"superMapBrawl.enterView.SuperMapEnterProxy"
SuperMapTimeUtil=_RM"superMapBrawl.enterView.SuperMapTimeUtil"
_B(_M,"ctor",4812,"getProxy",241,"dataReady",1287,"initlayout",7899,"_createTitle",6740,"createTabSound",533,"createEventTable",533,"dispose",224)
function getName(a)return g.panelNameConst.superMapBrawlSchedulePanel end end)
_R("game/modules/superMapBrawl/enterView/SuperMapTimeUtil",function(...) module(...,_PS)
SuperMapBrawlConst=_RC"SuperMapBrawlConst"
config=g.mainData.superMapBrawlData:getMatchConfigDB()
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
local g=config.stage2Time
local h=config.last_days
local i=SuperMapBrawlConst.COMPETITION_PHASE
local j,k=a:_getPhaseRange(config.process[1],1)
for l,m in ipairs(config.week_battle_day)do
j,k=a:_getPhaseRange(config.process[1],m)
if l<#config.week_battle_day then
table.insert(c,{b,j,i.PREPARATION_PHASE,l})
table.insert(c,{j,k,i.REGISTRATION_PHASE,l})
end
j,k=a:_getPhaseRange(config.process[2],m)
if l==#config.week_battle_day then
j=b
end
table.insert(c,{j,k-e,i.REGISTRATION_DISPLAY_PHASE,l})
table.insert(c,{k-e,k,i.COMPETITION_PREPARE,l})
j,k=a:_getPhaseRange(config.process[3],m)
table.insert(c,{j,j+f,i.PROTECT_PHASE,l})
table.insert(c,{j+f,k-g,i.CONFUSED_PHASE,l})
table.insert(c,{k-g,k,i.COMPETITION_BRAWL_PHASE,l})
b=k
end
table.insert(c,{k,h*SECONEDS_DAY,i.COMPETITION_DISPLAY_PHASE,#config.week_battle_day})
return c
end
_B(_M,"_getPhaseRange",4965)
function getcountDown(a,b)
local c,d=a:getRoundAndBeiginTime()
local e=a:getCurPhases()
local f=e[3]
local g=f
local h=a:getCurSessionPhases(e[4])
if b then
if f==SuperMapBrawlConst.COMPETITION_PHASE.PROTECT_PHASE or f==SuperMapBrawlConst.COMPETITION_PHASE.CONFUSED_PHASE
or f==SuperMapBrawlConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
g=SuperMapBrawlConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE
end
if f==SuperMapBrawlConst.COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE then
g=SuperMapBrawlConst.COMPETITION_PHASE.COMPETITION_PREPARE
end
return e[3],h[g][1]+d,h[g][2]+d
end
return e[3],e[1]+d,e[2]+d
end
_B(_M,"getPageData",6244,"getOnhookPageData",7264) end)
_R("game/modules/superMapBrawl/enterView/cell/SuperMapLegionInfocell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapEnterProxy=_RM"superMapBrawl.enterView.SuperMapEnterProxy"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",2351,"setData",6991,"setHeadImage",7012,"initLayout",6775,"createTabSound",1987)
function createEventTable(a)
local b={}
b["Image_iconBg"]=function()
if g.mainData.userdata.server_id==a.data.server_id and g.mainData.userdata.pid==a.data.pid then
return
end
g.moduleManager.open(g.panelNameConst.superMapBrawlRanklistInfoPanel,a.data)
end
return b
end
_B(_M,"dispose",224) end)
_R("game/modules/superMapBrawl/enterView/cell/SuperMapOnHookCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapEnterProxy=_RM"superMapBrawl.enterView.SuperMapEnterProxy"
TemplateItem=_RS"item.TemplateItem"
_B(_M,"ctor",3061,"getProxy",241,"createEventTable",533,"createTabSound",533,"addResCache",2539,"removeResCache",2541,"initLayout",5362,"setData",2021,"updateCell",8063,"setReNodeState",2,"dispose",997) end)
_R("game/modules/superMapBrawl/enterView/cell/SuperMapOnHookRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapEnterProxy=_RM"superMapBrawl.enterView.SuperMapEnterProxy"
_B(_M,"ctor",3060,"getProxy",241,"addNoter",1467,"removeNoter",2831,"createEventTable",533,"createTabSound",533,"initLayout",6388,"setData",5901,"initCell",6702,"updateItemNum",5700,"updateCell",5147,"dispose",3669) end)
_R("game/modules/superMapBrawl/enterView/cell/SuperMapOpponentcell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapEnterProxy=_RM"superMapBrawl.enterView.SuperMapEnterProxy"
_B(_M,"ctor",2351,"setData",7305,"_createTitle",6874,"initLayout",6774,"createTabSound",1987,"createEventTable",3497,"dispose",224) end)
_R("game/modules/superMapBrawl/enterView/cell/SuperMapRankcell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapEnterProxy=_RM"superMapBrawl.enterView.SuperMapEnterProxy"
_B(_M,"ctor",2351,"setData",7929,"_createTitle",6874,"initLayout",7273,"createTabSound",1987,"createEventTable",3222,"dispose",224) end)
_R("game/modules/superMapBrawl/mapView/cells/SuperMapBrawlClickBuildingCell2_2",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
SuperMapMapProxy=_RM"superMapBrawl.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"dispose",970,"ctor",2397,"initLayout",7742,"createTabEvent",5862,"createTabSound",1941,"setData",8066)
function setBtnState(a,b,c)
a.Button_fight:setVisible(false)
a.Label_tips:setVisible(false)
local d=a.selfInfo.BaseUserInfo.Uid
local e=b.Uid
if a.selfInfo.BaseUserInfo.Uid==b.Uid then
return
end
if a.selfInfo.BaseUserInfo.GuildId==b.GuildId then
a.Label_tips:setVisible(true)
else
a.Button_fight:setVisible(true)
if a.selfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId==a.buildInfo.BuildId and
not a.buildInfo:checkUserIsFight(e)
and not a.buildInfo:checkUserIsFight(d)
and c.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK
and a.selfInfo.BaseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK then
if a.selfInfo.BaseUserInfo.GuildId~=a.buildInfo.GuildId and b.GuildId~=a.buildInfo.GuildId then
a.Button_fight:setTouchEnabled(false)
g.util:shader(a.Button_fight,1,true)
else
a.Button_fight:setTouchEnabled(true)
g.util:shader(a.Button_fight,0,true)
end
else
a.Button_fight:setTouchEnabled(false)
g.util:shader(a.Button_fight,1,true)
end
end
end
_B(_M,"setUserState",6571,"_removeHeadImage",2243,"setHeadImage",6312) end)
_R("game/modules/superMapBrawl/mapView/cells/SuperMapBrawlClickBuildingInfoCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
SuperMapMapProxy=_RM"superMapBrawl.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"dispose",970,"ctor",2397,"initLayout",7639,"setData",7930,"setUserState",5314)
function setBtnState(a,b,c)
a.Button_battle:setVisible(false)
a.Image_same:setVisible(false)
local d=a.userSelfInfo.BaseUserInfo.Uid
local e=b.Uid
if a.userSelfInfo.BaseUserInfo.Uid==b.Uid then
return
end
if a.userSelfInfo.BaseUserInfo.GuildId==b.GuildId then
a.Image_same:setVisible(true)
else
a.Button_battle:setVisible(true)
if a.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId==a.buildInfo.BuildId and
not a.buildInfo:checkUserIsFight(e)
and not a.buildInfo:checkUserIsFight(d)
and c.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK
and a.userSelfInfo.BaseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK then
if a.userSelfInfo.BaseUserInfo.GuildId~=a.buildInfo.GuildId and b.GuildId~=a.buildInfo.GuildId then
a.Button_battle:setTouchEnabled(false)
g.util:shader(a.Button_battle,1,true)
else
a.Button_battle:setTouchEnabled(true)
g.util:shader(a.Button_battle,0,true)
end
else
a.Button_battle:setTouchEnabled(false)
g.util:shader(a.Button_battle,1,true)
end
end
end
_B(_M,"setHeadImage",6285,"_removeHeadImage",2243,"createTabEvent",7396,"setMoreData",7678,"createTabSound",3379) end)
_R("game/modules/superMapBrawl/mapView/cells/SuperMapBrawlItemInfoCell",function(...) module(...,_SU"BaseUI",_PS)
SuperMapMapProxy=_RM"superMapBrawl.mapView.mapProxy.SuperMapMapProxy"
SuperMapTimeUtil=_RM"superMapBrawl.enterView.SuperMapTimeUtil"
_B(_M,"createInstance",239,"ctor",2550,"getProxy",243,"createEventTable",533,"createTabSound",533,"loadRes",2,"removeRes",2,"addNoter",3465,"removeNoter",5040,"initLayout",7062,"setData",5902,"initCell",2,"updateCell",180)
function updateCityInfo(a)
local b=a.cityDbReader.city_name
local c=lang("ui_4195")
a.Label_cityInfo:setColor(ccc3(255,255,255))
if a.itemData:isOccupied()then
local d=a.guildsData:getGuildInfoById(a.itemData.GuildId)
local e=d.GuildName or""
local f=d.ServerId%10000 or""
c=string.format("%s[s%s]",e,f)
if a.itemData.GuildId==a.userData.userSelfInfo.BaseUserInfo.GuildId then
a.Label_cityInfo:setColor(ccc3(255,252,0))
end
a.acc_time=g.timeManager:getServerTime()-a.itemData.OccupyTime
local h=string.format(lang("translate_3768"),b,c,a.acc_time)
a.Label_cityInfo:setText(h)
a:addTime()
else
a.acc_time="00:00:00"
local i=string.format(lang("translate_3768"),b,c,a.acc_time)
end
end
_B(_M,"addTime",4541,"onTimer",7763,"removeTime",3698)
function dispose(a)
a:removeNoter()
a:removeRes()
a:removeTime()
super.dispose(a)
end end)
_R("game/modules/superMapBrawl/mapView/cells/SuperMapBuildEffectCell",function(...) module(...,_SM"superMap.mapView.cells.BaseSuperMapBuildEffectCell",_PS)
SuperMapMapProxy=_RM"superMapBrawl.mapView.mapProxy.SuperMapMapProxy"
SuperMapTimeUtil=_RM"superMapBrawl.enterView.SuperMapTimeUtil"
_uiJsonName="UI_clanContend_myEffect"
_constKey="superMapBrawlConst"
_mapDataKey="superMapBrawlMapData"
_proPhaseName="PROTECT_PHASE"
_hasFlagPanel=true end)
_R("game/modules/superMapBrawl/mapView/cells/SuperMapClickBuildingBattleCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
_B(_M,"ctor",1015,"initLayout",7932)
function createTabEvent(a)
local b={}
b["Image_icon_left"]=function(...)
if a.userSelfInfo.BaseUserInfo.Uid==a.moreDto["left"].cg_uid then
return
end
g.moduleManager.open(g.panelNameConst.superMapBrawlRanklistInfoPanel,a.moreDto["left"])
end
b["Image_icon_right"]=function(...)
if not a.moreDto["right"]or a.userSelfInfo.BaseUserInfo.Uid==a.moreDto["right"].cg_uid then
return
end
g.moduleManager.open(g.panelNameConst.superMapBrawlRanklistInfoPanel,a.moreDto["right"])
end
return b
end
_B(_M,"createTabSound",3381)
function setData(a,b,c)
super.setData(a,b,c)
a.buildInfo=b.buildInfo
a.doBattleBeginArmyDto=b.doBattleBeginArmyDto
a.guildsData=g.mainData.superMapBrawlMapData.guildsData
a.userData=g.mainData.superMapBrawlMapData.userData
a.userSelfInfo=a.userData:getSelfInfo()
a.leftUserData=a.userData:getUserData(a.doBattleBeginArmyDto.AtkUid)
a:setHeadImageLeft()
local d,e
if not a.doBattleBeginArmyDto:isPvE()then
a.rightUserData=a.userData:getUserData(a.doBattleBeginArmyDto.DefUid)
a:setHeadImageRight()
e=a.rightUserData.BaseUserInfo
local f=a.guildsData:getGuildInfoById(a.rightUserData.BaseUserInfo.GuildId).GuildName
local h=string.format("%s.s%s",a.rightUserData.BaseUserInfo.RoleName,a.rightUserData.BaseUserInfo.ServerId%10000)
a.Label_right_name:setText(h)
a.Label_right_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.rightUserData.BaseUserInfo.Quality)))
a.Label_right_tili_num:setText(a.rightUserData.BaseUserWarInfo.Energy)
a.Label_right_zhanli_num:setText(g.util.dealNumToWanStr(a.rightUserData.BaseUserInfo.Power))
a.Label_juntuan_right_name:setText(f)
a.Label_right_tili:setVisible(true)
a.Label_right_zhanli:setVisible(true)
else
local i=g.databaseManager.superMapCityReader:getRowById(a.buildInfo.BuildId)
local j=i.defendName
a.Label_right_name:setText(j)
a.Label_juntuan_right_name:setText(i.city_name)
a.Label_right_tili_num:setText(" ")
a.Label_right_zhanli_num:setText(" ")
a.Label_right_tili:setVisible(false)
a.Label_right_zhanli:setVisible(false)
a:setCityHead(i)
end
if not a._timeLblAdapter then
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_32,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
end
a:addTime()
local k=a.leftUserData.BaseUserInfo
local l=a.guildsData:getGuildInfoById(k.GuildId).GuildName
local m=string.format("%s.s%s",k.RoleName,k.ServerId%10000)
a.Label_left_name:setText(m)
a.Label_left_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(k.Quality)))
a.Label_juntuan_left_name:setText(l)
a.Label_left_zhanli_num:setText(g.util.dealNumToWanStr(k.Power))
a.Label_left_tili_num:setText(a.leftUserData.BaseUserWarInfo.Energy)
a.Label_left_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(k.Quality)))
d=a.leftUserData.BaseUserInfo
a:setMoreData(d,e)
end
_B(_M,"setMoreData",4658,"setMoreDataDto",7409,"setCityHead",6684,"_removeCityHead",2241,"setHeadImageLeft",6977,"setHeadImageRight",6978,"_removeHeadImage",2243,"_removeHeadImageRight",2244)
function addTime(a)
if a._timeLblAdapter then
local b=g.databaseManager.clanContendReader:getRowById(2)
local c=g.timeManager:getServerTime()
local d=b.attackBuild_time
local e=a.doBattleBeginArmyDto.BeginTime+d-c
a.Label_32:setText(g.timeUtil:getTimeString(e))
a._timeLblAdapter:setLessTime(e)
end
end
_B(_M,"_lessTimerChangeFunc",1051,"_lessTimerComplete",168,"removeTime",2120,"dispose",2535) end)
_R("game/modules/superMapBrawl/mapView/cells/SuperMapClickBuildingCell1_2",function(...) module(...,_SU"BaseListViewCell",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",1015,"initLayout",6487)
function setData(a,b,c)
super.setData(a,b,c)
a.buildInfo=b.buildInfo
a.doBattleBeginArmyDto=b.doBattleBeginArmyDto
a.userData=g.mainData.superMapBrawlMapData.userData
a.selfInfo=a.userData:getSelfInfo()
a.userData=g.mainData.superMapBrawlMapData.userData
a.leftUserData=a.userData:getUserData(a.doBattleBeginArmyDto.AtkUid)
a:setHeadImageLeft()
a.Image_tishi_left:setVisible(a.doBattleBeginArmyDto.AtkUid==a.selfInfo.BaseUserInfo.Uid)
if not a.doBattleBeginArmyDto:isPvE()then
a.rightUserData=a.userData:getUserData(a.doBattleBeginArmyDto.DefUid)
a:setHeadImageRight()
a.Image_tishi_right:setVisible(a.doBattleBeginArmyDto.DefUid==a.selfInfo.BaseUserInfo.Uid)
else
a:setCityHead()
a.Image_tishi_right:setVisible(false)
end
if not a._timeLblAdapter then
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
end
a:addTime()
end
_B(_M,"setCityHead",7044,"_removeCityHead",2241,"setHeadImageLeft",6995,"setHeadImageRight",6996,"_removeHeadImage",2243,"_removeHeadImage2",2244,"addTime",6189,"_lessTimerChangeFunc",1051,"_lessTimerComplete",168,"removeTime",2120,"dispose",2534) end)
_R("game/modules/superMapBrawl/mapView/cells/SuperMapClickBuildingCell2_2",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
SuperMapMapProxy=_RM"superMapBrawl.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"dispose",970,"ctor",2397,"initLayout",7742,"createTabEvent",5862,"createTabSound",1941,"setData",8066)
function setBtnState(a,b,c)
a.Button_fight:setVisible(false)
a.Label_tips:setVisible(false)
local d=a.selfInfo.BaseUserInfo.Uid
local e=b.Uid
if a.selfInfo.BaseUserInfo.Uid==b.Uid then
return
end
if a.selfInfo.BaseUserInfo.GuildId==b.GuildId then
a.Label_tips:setVisible(true)
else
a.Button_fight:setVisible(true)
if a.selfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId==a.buildInfo.BuildId and
not a.buildInfo:checkUserIsFight(e)
and not a.buildInfo:checkUserIsFight(d)
and c.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK
and a.selfInfo.BaseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK then
a.Button_fight:setTouchEnabled(true)
g.util:shader(a.Button_fight,0,true)
else
a.Button_fight:setTouchEnabled(false)
g.util:shader(a.Button_fight,1,true)
end
end
end
_B(_M,"setUserState",6571,"_removeHeadImage",2243,"setHeadImage",6312) end)
_R("game/modules/superMapBrawl/mapView/cells/SuperMapClickBuildingInfoCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
SuperMapMapProxy=_RM"superMapBrawl.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"dispose",970,"ctor",2397,"initLayout",7639,"setData",7930,"setUserState",5314)
function setBtnState(a,b,c)
a.Button_battle:setVisible(false)
a.Image_same:setVisible(false)
local d=a.userSelfInfo.BaseUserInfo.Uid
local e=b.Uid
if a.userSelfInfo.BaseUserInfo.Uid==b.Uid then
return
end
if a.userSelfInfo.BaseUserInfo.GuildId==b.GuildId then
a.Image_same:setVisible(true)
else
a.Button_battle:setVisible(true)
if a.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId==a.buildInfo.BuildId and
not a.buildInfo:checkUserIsFight(e)
and not a.buildInfo:checkUserIsFight(d)
and c.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK
and a.userSelfInfo.BaseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK then
a.Button_battle:setTouchEnabled(true)
g.util:shader(a.Button_battle,0,true)
else
a.Button_battle:setTouchEnabled(false)
g.util:shader(a.Button_battle,1,true)
end
end
end
_B(_M,"setHeadImage",6285,"_removeHeadImage",2243,"createTabEvent",7396,"setMoreData",7678,"createTabSound",3379) end)
_R("game/modules/superMapBrawl/mapView/cells/SuperMapEnemyAttackCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"dispose",970)
function ctor(a)
super.ctor(a)
a.builderData=g.mainData.superMapBrawlMapData.builderData
a:initLayout()
end
_B(_M,"initLayout",5363)
function setData(a,b,c)
super.setData(a,b,c)
local d=b.userInfo.BaseUserInfo
local e=b.userInfo.BaseUserWarInfo
local f=b.guildInfo
a.Label_geren_name:setText(d.RoleName)
a.Label_juntuan_name:setText(f.GuildName)
a.Label_zhanli_num:setText(d.Power)
a.Label_tili_num:setText(e.Energy)
if e.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_MARCH then
a.Label_zhuangtai:setText(lang("translate_3629"))
else
a.Label_zhuangtai:setText(lang("translate_3630"))
end
local h=g.databaseManager.superMapCityReader:getRowById(e.BaseMarch.TargetBuildId)
a.Label_mubiao:setText(h.city_name)
a.BuildId=e.BaseMarch.TargetBuildId
a:setHeadImage(d)
end
_B(_M,"setHeadImage",6869,"_removeHeadImage",2243)
function createTabEvent(a)
local b={}
b["Button_chakan"]=function(...)
local b=a.builderData:getItemTableByBuildId(a.BuildId)
sendNotification(g.superMapBrawlConst.CC_SET_LOCALIZATION,{coor=b.coor})
g.moduleManager.close(g.panelNameConst.superMapBrawlEnemyAttackPanel)
end
return b
end
_B(_M,"createTabSound",1925) end)
_R("game/modules/superMapBrawl/mapView/cells/SuperMapFightReportPersonCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
SuperMapMapProxy=_RM"superMapBrawl.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"ctor",2415,"initLayout",5355,"createTabEvent",4553,"playFightReport",7720,"createTabSound",1327,"setData",7040,"setAtkIsSelfData",8311,"_removeHeadImage",1601,"getAttackerOrDefenderByType",2304,"getVictoryOrDefeatByType",3111,"setHeadImage",6353) end)
_R("game/modules/superMapBrawl/mapView/cells/SuperMapFightReportTeamCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",1015,"initLayout",5359,"setData",6955,"setHeadImage",6869,"_removeHeadImage",2243)
function createTabEvent(a)
local b={}
b["Button_xiangqing"]=function(...)g.moduleManager.open(g.panelNameConst.superMapBrawlFightReportPersonPanel,a.data)end
return b
end
_B(_M,"createTabSound",1981) end)
_R("game/modules/superMapBrawl/mapView/cells/SuperMapItemInfoCell",function(...) module(...,_SU"BaseUI",_PS)
SuperMapMapProxy=_RM"superMapBrawl.mapView.mapProxy.SuperMapMapProxy"
SuperMapTimeUtil=_RM"superMapBrawl.enterView.SuperMapTimeUtil"
_B(_M,"createInstance",239,"ctor",2550,"getProxy",243,"createEventTable",533,"createTabSound",533,"loadRes",2,"removeRes",2,"addNoter",3465,"removeNoter",5040,"initLayout",7062,"setData",5902,"initCell",2,"updateCell",180,"updateCityInfo",7734,"updateOccupied",7302,"updateBlood",5208,"dispose",1684) end)
_R("game/modules/superMapBrawl/mapView/cells/SuperMapRankCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapProxy=_RM"superMapBrawl.SuperMapProxy"
FormationProxy=_RM("formation.FormationProxy"):ins()
HeroFormationInfo=_RS"heroOther.HeroFormationInfo"
SuperMapEnterProxy=_RM"superMapBrawl.enterView.SuperMapEnterProxy"
HeadIcon=_RU"headIcon.headIcon"
_lst_is_send=nil
_B(_M,"dispose",976,"ctor",8359,"setData",4317,"_refreshContent",7535,"getTexturePath",2045,"getRankIconPath",2044,"getContentPanel",733,"refreshContent",8407,"setHeadImage",6967,"_removeHeadImage",2243,"clearData",134)
function headHanlder(a)
if a.proxy.rankTabIndex==1 then
a.enterProxy:openMapLegionInfo(a.data)
elseif a.proxy.rankTabIndex==2 then
a.userData=g.mainData.superMapBrawlMapData.userData
a.userSelfInfo=a.userData:getSelfInfo()
local b=a.proxy:getFriendMoreData(a.contentIndex)
if a.userSelfInfo.BaseUserInfo.Uid==b.cg_uid then
return
end
g.moduleManager.open(g.panelNameConst.superMapRanklistInfoPanel,b)
else
a.enterProxy:openMapLegionInfo(a.data)
end
end
_B(_M,"onGetFormation",5782,"setSelected",1641,"cancelSelected",1640,"bgHandler",7192,"createTabSound",1987,"createEventTable",4207,"regGuideNextStepCb",562,"guideNextStep",2117) end)
_R("game/modules/superMapBrawl/mapView/cells/SuperMapRanklistTabCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapProxy=_RM"superMapBrawl.SuperMapProxy"
_B(_M,"ctor",4615,"init",6387,"setSelected",3787,"cancelSelected",3788,"setData",4316,"btnHandler",2955,"createEventTable",2629,"createTabSound",1958) end)
_R("game/modules/superMapBrawl/mapView/cells/SuperMapRewardViewCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapProxy=_RM"superMapBrawl.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRewardViewItemCell=_RM"superMapBrawl.mapView.cells.SuperMapRewardViewItemCell"
_B(_M,"ctor",3058,"initLayout",3439,"setData",4226,"initList",4838,"_cellBenefitCreater",4097,"_refreshContent",6922) end)
_A("game/modules/superMapBrawl/mapView/cells/SuperMapRewardViewItemCell","game/modules/fodderBattle/mapView/cells/SuperMapRewardViewItemCell")
_R("game/modules/superMapBrawl/mapView/cells/SuperMapTaskCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapProxy=_RM"superMapBrawl.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRewardViewItemCell=_RM"superMapBrawl.mapView.cells.SuperMapRewardViewItemCell"
_B(_M,"ctor",3059,"initlayout",7063,"setData",6974,"initList",4838,"_cellBenefitCreater",4097,"createTabEvent",6469,"createTabSound",1316,"setBtnState",7337) end)
_A("game/modules/superMapBrawl/mapView/mapComponent/RouteFinder","game/modules/superMap/mapView/mapComponent/RouteFinder")
_R("game/modules/superMapBrawl/mapView/mapComponent/SuperMapBtnsItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapProxy=_RM"superMapBrawl.SuperMapProxy"
SuperMapTimeUtil=_RM"superMapBrawl.enterView.SuperMapTimeUtil"
SuperMapBrawlConst=_RC"SuperMapBrawlConst"
_B(_M,"createInstance",239,"dispose",973,"ctor",5091)
function _addNoter(a)
regNotification(g.superMapBrawlConst.CC_NOTE_MAP_TASK_RP,a.setTaskRpState,a)
end
function _removeNoter(a)
if hasNotification(g.superMapBrawlConst.CC_NOTE_MAP_TASK_RP,a)then
removeNotification(g.superMapBrawlConst.CC_NOTE_MAP_TASK_RP,a)
end
end
_B(_M,"initLayout",5952,"setTaskRpState",1623)
function setCurPhase(a,b,c,d)
if b==SuperMapBrawlConst.COMPETITION_PHASE.COMPETITION_PREPARE then
a.Button_paihang:setVisible(false)
a.Button_zhanbao:setVisible(false)
elseif b==SuperMapBrawlConst.COMPETITION_PHASE.PROTECT_PHASE or b==SuperMapBrawlConst.COMPETITION_PHASE.CONFUSED_PHASE or b==SuperMapBrawlConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
a.Button_paihang:setVisible(true)
a.Button_zhanbao:setVisible(true)
else
a:isShow(false)
end
end
function createTabEvent(a)
local b={}
b["Button_buzhen"]=function(...)g.moduleManager.open(g.sceneNameConst.formationScene,nil,true)end
b["Button_paihang"]=function(...)g.moduleManager.open(g.panelNameConst.superMapBrawlRankPanel)end
b["Button_zhanbao"]=function(...)g.moduleManager.open(g.panelNameConst.superMapBrawlFightReportTeamPanel)end
b["Button_jiangli"]=function(...)g.moduleManager.open(g.panelNameConst.superMapBrawlRewardViewPanel)end
b["Button_guize"]=function(...)g.moduleManager.open(g.panelNameConst.introductionPanel,109)end
b["Button_task"]=function(...)g.moduleManager.open(g.panelNameConst.superMapBrawlTaskPanel)end
return b
end
_B(_M,"createTabSound",5609,"isShow",1343,"moveHide",6291) end)
_R("game/modules/superMapBrawl/mapView/mapComponent/SuperMapBuilderEffectCpt",function(...) module(...,_SU"BaseUI",_PS)
SuperMapBuildEffectCell=_RM"superMapBrawl.mapView.cells.SuperMapBuildEffectCell"
_B(_M,"ctor",2671,"initData",2765,"initCpt",150,"refreshCpt",2,"initEffectCell",7497,"onMapScaling",3644,"clearEffectNodes",3982,"dispose",977) end)
_R("game/modules/superMapBrawl/mapView/mapComponent/SuperMapChatItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapBrawlConst=_RC"SuperMapBrawlConst"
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
_B(_M,"createInstance",239,"dispose",1747,"ctor",7137)
function setCurPhase(a,b,c,d)
if b==SuperMapBrawlConst.COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE then
a:isShow(false)
else
a:isShow(true)
end
end
_B(_M,"initLayout",5953,"onReceiveMainMSG",5712,"setChatInfo",6872,"setMessage",8009,"createTabEvent",4501,"createTabSound",1989,"isShow",1343,"moveHide",6294) end)
_R("game/modules/superMapBrawl/mapView/mapComponent/SuperMapItemInfoCpt",function(...) module(...,_SU"BaseUI",_PS)
SuperMapItemInfoCell=_RM"superMapBrawl.mapView.cells.SuperMapItemInfoCell"
SuperMapBrawlItemInfoCell=_RM"superMapBrawl.mapView.cells.SuperMapBrawlItemInfoCell"
SuperMapTimeUtil=_RM"superMapBrawl.enterView.SuperMapTimeUtil"
_B(_M,"ctor",3843,"loadRes",2,"removeRes",2,"addNoter",2,"removeNoter",2,"initData",2766,"initCpt",151)
function initItemInfo(a)
for b,c in pairs(a.builderItems)do
if c:canInterface()then
local d={
item=c,
}
local e=nil
local f,h,i=SuperMapTimeUtil:getcountDown()
if f>=g.superMapBrawlConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
e=SuperMapBrawlItemInfoCell:new()
e:setData(d)
else
e=SuperMapItemInfoCell:new()
e:setData(d)
end
local j=c:getTileObjectDto()
local k=a.smTiledMapIns:getMap():convertCoorGToP(j.mapCoorDto.coor,ccp(0,0),true)
if not k then
k=ccp(c:getPosition())
end
local l=e:getSize()
e:setPosition(ccp(k.x-l.width/2,k.y))
a:addChild(e)
a.itemInfoNodes[b]=e
end
end
end
_B(_M,"clearItemInfoNodes",3983,"dispose",2532) end)
_R("game/modules/superMapBrawl/mapView/mapComponent/SuperMapPriceItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapBrawlConst=_RC"SuperMapBrawlConst"
_B(_M,"createInstance",239,"dispose",1004,"ctor",5092)
function addBindSetter(a)
regNotification(g.superMapBrawlConst.CC_PUSH_USER_ENERGY_CHANGE,a._energyChange,a)
g.mainData.userdata:bindSetter("gold",a._goldChange,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a._itemChange,a)
end
function unbindSetter(a)
removeNotification(g.superMapBrawlConst.CC_PUSH_USER_ENERGY_CHANGE,a)
g.mainData.userdata:unbindSetter("gold",a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
_B(_M,"_goldChange",3216,"_itemChange",3515)
function getNumByTempId(a)
local b=g.databaseManager.clanContendReader:getRowById(2)
local c=b["free_life_item"][1][2]
return g.mainData.bagData:getNumByTempId(c),c
end
function setCurPhase(a,b,c,d)
if b==SuperMapBrawlConst.COMPETITION_PHASE.COMPETITION_PREPARE or b==SuperMapBrawlConst.COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE then
a:isShow(false)
else
a:isShow(true)
end
end
_B(_M,"initLayout",6814)
function _energyChange(a)
local b=g.databaseManager.clanContendReader:getRowById(1)
local c=b["initial_energy"]
local d=b["min_energy"]
local e=g.mainData.superMapBrawlMapData:getUserData()
local f=e.userSelfInfo
local h=f.BaseUserWarInfo.Energy
if h<d then
h=d
end
a["Label_ziyuan1"]:setText(string.format("%s/%s",h,c))
end
function createTabEvent(a)
local b={}
b["Button_jia1"]=function(...)g.moduleManager.open(g.panelNameConst.buyItemPopupPanel,{id=22102})end
b["Button_jia2"]=function(...)g.moduleManager.open(g.panelNameConst.vipPanel)end
b["Button_jia3"]=function(...)g.moduleManager.open(g.panelNameConst.superMapBrawlDirectRechargePanel)end
return b
end
_B(_M,"createTabSound",4383,"isShow",1343,"moveHide",6292) end)
_R("game/modules/superMapBrawl/mapView/mapComponent/SuperMapRanklistSelfNormalItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapProxy=_RM"superMapBrawl.SuperMapProxy"
HeadIcon=_RU"headIcon.headIcon"
_data=nil
_type=nil
_proxy=nil
_B(_M,"dispose",2514,"removeNoter",2,"addNoter",2,"ctor",3057,"initLayout",8222,"setData",2317,"updateView",8388,"setHeadImage",7307,"removeHeadImage",2230,"createInstance",239) end)
_R("game/modules/superMapBrawl/mapView/mapComponent/SuperMapReviveItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapMapProxy=_RM"superMapBrawl.mapView.mapProxy.SuperMapMapProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
SuperMapBrawlConst=_RC"SuperMapBrawlConst"
SuperMapTimeUtil=_RM"superMapBrawl.enterView.SuperMapTimeUtil"
_B(_M,"createInstance",239,"dispose",998,"ctor",5570,"initLayout",6815)
function setData(a,b)
local c=g.mainData.superMapBrawlMapData:getUserData()
local d=c.userSelfInfo
local e=g.databaseManager.clanContendReader:getRowById(2)
local f=g.timeManager:getServerTime()
local h=d.LastDeadTime+e["reborn_CD"]-f
local i=e["free_life"]-d.FreeReviveNum
local j,k,l=SuperMapTimeUtil:getcountDown()
if j==g.superMapBrawlConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
i=99
end
a.reviveItem=e["free_life_item"]
local m=c:getSelfBaseUserWarInfo()
local n=m.State
a.maskFun(n==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEAD)
a:setVisible(n==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEAD)
if h>0 then
a:addTime(h)
end
local o=a.reviveItem[1][3]
a.Label_fuhuo_num:setText(o)
a.Image_di2:setVisible(i>0)
end
_B(_M,"addTime",5811,"_lessTimerChangeFunc",1051,"_lessTimerComplete",168,"removeTime",2120,"createTabEvent",6393)
function userRevive(a)sendNotification(g.superMapBrawlConst.CC_PUSH_USER_REVIVE_CHANGE)end
_B(_M,"createTabSound",1321,"setCurPhase",519) end)
_R("game/modules/superMapBrawl/mapView/mapComponent/SuperMapSamllMapItem",function(...) module(...,_SU"BaseUI",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
SuperMapMapProxy=_RM"superMapBrawl.mapView.mapProxy.SuperMapMapProxy"
SuperMapTimeUtil=_RM"superMapBrawl.enterView.SuperMapTimeUtil"
SuperMapBrawlConst=_RC"SuperMapBrawlConst"
_B(_M,"createInstance",239,"dispose",1690)
function ctor(a)
super.ctor(a)
a.proxy=SuperMapMapProxy:ins()
a.iconPath={}
a.iconPath[g.superMapBrawlConst.MAP_ACT_INFO.ENEMYATTACK_TYPE]={"clanContend_zhandou","clanContend_qianwang"}
a.iconPath[g.superMapBrawlConst.MAP_ACT_INFO.REVIVING_TYPE]={"clanContend_qita","clanContend_zhushou"}
a.iconPath[g.superMapBrawlConst.MAP_ACT_INFO.BATTLE_TYPE]={"clanContend_zhandou","clanContend_qianjin"}
a.iconPath[g.superMapBrawlConst.MAP_ACT_INFO.MARCH_TYPE]={"clanContend_xingjunzhong","clanContend_qianjin"}
a.iconPath[g.superMapBrawlConst.MAP_ACT_INFO.STATIONED_TYPE]={"clanContend_qita","clanContend_zhushou"}
a:initLayout()
a:initData()
a:addNoter()
end
_B(_M,"initLayout",5364)
function addNoter(a)
regNotification(g.superMapBrawlConst.CC_PUSH_USER_MARCH_SPEED_UP,a.marchSpeedUpHandler,a)
end
function removeNoter(a)
if hasNotification(g.superMapBrawlConst.CC_PUSH_USER_MARCH_SPEED_UP,a)then
removeNotification(g.superMapBrawlConst.CC_PUSH_USER_MARCH_SPEED_UP,a)
end
end
function initData(a)
a.userdata=g.mainData.superMapBrawlMapData:getUserData()
a.userSelfInfo=a.userdata.userSelfInfo
a.configData=g.databaseManager.clanContendReader:getRowById(2)
end
_B(_M,"addTime",5813,"_lessTimerChangeFunc",3094,"_lessTimerComplete",168,"removeTime",2120,"isShow",2864)
function marchSpeedUpHandler(a)
if a.curType==g.superMapBrawlConst.MAP_ACT_INFO.MARCH_TYPE then
a:resetUItype4()
end
end
_B(_M,"setData",7599)
function resetUItype1(a)
a.Label_other_left:setText(lang("ui_4250"))
local b=a.data["listData"][1]
local c=g.timeManager:getServerTime()
a.BaseMarch=b.userInfo.BaseUserWarInfo.BaseMarch
a.totalTime=a.BaseMarch.MarchEndTime-a.BaseMarch.MarchStartTime
a.curTime=a.BaseMarch.MarchNeedSec-(c-a.BaseMarch.MarchStartTime)
a:addTime(a.curTime)
a.clickFun=function()
if#a.data["listData"]==1 then
a.builderData=g.mainData.superMapBrawlMapData.builderData
local c=b.userInfo.BaseUserWarInfo.BaseMarch.TargetBuildId
local d=a.builderData:getItemTableByBuildId(c)
local e=d.coor
sendNotification(g.superMapBrawlConst.CC_SET_LOCALIZATION,{coor=e})
else
g.moduleManager.open(g.panelNameConst.superMapBrawlEnemyAttackPanel,a.data["listData"])
end
end
local d=ccc3(0xdc,0x37,0x37)
a.Label_other_left:setColor(d)
end
function resetUItype2(a)
local b=g.timeManager:getServerTime()
a.totalTime=a.configData["reborn_CD"]
a.curTime=a.userSelfInfo.LastDeadTime+a.configData["reborn_CD"]-b
local c=a.configData["free_life"]-a.userSelfInfo.FreeReviveNum
if c>0 then
a.Label_other_left:setText(string.format(lang("translate_3652"),c,a.configData["free_life"]))
a:addTime(a.curTime)
else
a.Label_other_left:setText(lang("translate_3653"))
a.Label_other_right:setText(lang("translate_3654"))
end
a.phase,a.startTime,a.countTime=SuperMapTimeUtil:getcountDown()
if a.phase==SuperMapBrawlConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
a.Label_other_left:setText(lang("translate_3774"))
end
a.ProgressBar_other:setPercent(a.curTime/a.totalTime*100)
a.clickFun=function()
local b=a.proxy:getMapStartPos()
sendNotification(g.superMapBrawlConst.CC_SET_LOCALIZATION,{coor=b})
end
local d=ccc3(0x42,0xcd,0x46)
a.Label_other_left:setColor(d)
end
function resetUItype3(a)
a.Label_other_left:setText(lang("translate_3655"))
local b=g.databaseManager.clanContendReader:getRowById(2)
local c=g.timeManager:getServerTime()
a.totalTime=b.attackBuild_time
a.curTime=a.data.BeginTime+a.totalTime-c
if a.curTime>a.totalTime then
a.curTime=a.totalTime
end
a:addTime(a.curTime)
a.ProgressBar_other:setPercent(a.curTime/a.totalTime*100)
a.clickFun=function()
local b=a.proxy:getMapStartPos()
sendNotification(g.superMapBrawlConst.CC_SET_LOCALIZATION,{coor=b})
end
local d=ccc3(0xff,0xc8,0x5c)
a.Label_other_left:setColor(d)
end
function resetUItype4(a)
a.Label_other_left:setText(lang("translate_3629"))
local b=g.timeManager:getServerTime()
a.BaseMarch=a.userSelfInfo.BaseUserWarInfo.BaseMarch
a.totalTime=a.BaseMarch.MarchEndTime-a.BaseMarch.MarchStartTime
a.curTime=a.BaseMarch.MarchNeedSec-(b-a.BaseMarch.MarchStartTime)
a:addTime(a.curTime)
a.ProgressBar_other:setPercent(a.curTime/a.totalTime*100)
a.clickFun=function()
local b=a.proxy:getMapStartPos()
sendNotification(g.superMapBrawlConst.CC_SET_LOCALIZATION,{coor=b})
end
local c=ccc3(0xff,0xf8,0xd0)
a.Label_other_left:setColor(c)
end
function resetUItype5(a)
a:removeTime()
a.Label_other_left:setText(lang("translate_3630"))
a.BaseMarch=a.userSelfInfo.BaseUserWarInfo.BaseMarch
local b=g.databaseManager.superMapCityReader:getRowById(a.BaseMarch.CurrentBuildId)
a.Label_other_right:setText(b.city_name)
a.clickFun=function()
local b=a.proxy:getMapStartPos()
sendNotification(g.superMapBrawlConst.CC_SET_LOCALIZATION,{coor=b})
end
local c=ccc3(0xff,0xf8,0xd0)
a.Label_other_left:setColor(c)
end
_B(_M,"createTabEvent",2755,"createTabSound",1959) end)
_R("game/modules/superMapBrawl/mapView/mapComponent/SuperMapTileColorCpt",function(...) module(...,_SU"BaseUI",_PS)
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
ArcDto=_RM"superMapBrawl.mapView.mapDto.tileGraph.ArcDto"
MGraphDto=_RM"superMapBrawl.mapView.mapDto.tileGraph.MGraphDto"
SuperMapUtil=_RM"superMapBrawl.mapView.mapUtil.SuperMapUtil"
_B(_M,"ctor",2671)
function initData(a,b)
a.guildsData=g.mainData.superMapBrawlMapData.guildsData
a.builderData=g.mainData.superMapBrawlMapData.builderData
a.color_graphs={}
a.smTiledMapIns=b.smTiledMapIns
a.hexTiledMapIns=b.hexTiledMapIns
a:initGuildGraphs()
end
_B(_M,"initGuildBuildIds",4742,"initGuildGraphs",6153,"produceGraphs",7452)
function createArc(a,b,c,d,e)
local f=a:checkAdj(b,c)
local h=nil
if f==g.superMapBrawlConst.MGRAPH_WEIGHT.NORMAL then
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
return g.superMapBrawlConst.MGRAPH_WEIGHT.NORMAL
end
for e,f in ipairs(d.city_connect)do
if f==c then
return g.superMapBrawlConst.MGRAPH_WEIGHT.NORMAL
end
end
return g.superMapBrawlConst.MGRAPH_WEIGHT.NO_WAY
end
_B(_M,"_getPath",7688,"addVexByCityBuildId",8190,"removeVexByCityBuildId",7897,"getPathByCityBuildId",7636,"addResCache",830,"removeResCache",832)
function addNoter(a)
regNotification(g.superMapBrawlConst.CC_PUSH_BUILD_GUILD_CHANGE,a.onPushBuildChange,a)
end
function removeNoter(a)
if hasNotification(g.superMapBrawlConst.CC_PUSH_BUILD_GUILD_CHANGE,a)then
removeNotification(g.superMapBrawlConst.CC_PUSH_BUILD_GUILD_CHANGE,a)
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
if j.adj~=g.superMapBrawlConst.MGRAPH_WEIGHT.NO_WAY then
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
_R("game/modules/superMapBrawl/mapView/mapComponent/SuperMapTimeItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapBrawlConst=_RC"SuperMapBrawlConst"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
_B(_M,"createInstance",239,"dispose",998,"ctor",1754,"initLayout",6717)
function setCurPhase(a,b,c,d)
a:setWatchFightStateShow()
a.Panel_tishi:setVisible(false)
a.Panel_start:setVisible(false)
a.Panel_end:setVisible(false)
a.Panel_moshi:setVisible(false)
a.phase=b
if b==SuperMapBrawlConst.COMPETITION_PHASE.COMPETITION_PREPARE then
a.Panel_start:setVisible(true)
a.timeLabel=a.Label_start_time
a.moshiFlag=true
elseif b==SuperMapBrawlConst.COMPETITION_PHASE.PROTECT_PHASE then
a.Label_tishi:setText(lang("translate_3656"))
a.Panel_tishi:setVisible(true)
a.timeLabel=a.Label_tishi_time
a.moshiFlag=true
elseif b==SuperMapBrawlConst.COMPETITION_PHASE.CONFUSED_PHASE then
a.Panel_tishi:setVisible(true)
a.Label_tishi:setText(lang("translate_3657"))
a.timeLabel=a.Label_tishi_time
a.moshiFlag=false
elseif b==SuperMapBrawlConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
a.Label_tishi:setText(lang("translate_3775"))
a.Panel_tishi:setVisible(true)
a.timeLabel=a.Label_tishi_time
a.moshiFlag=false
else
a.timeLabel=a.Label_tishi_time
a.moshiFlag=false
end
local e=g.timeManager:getServerTime()
if d-e>0 then
a:addTime(d-e)
end
end
function moshiTipsShow(a,b)
if a.Panel_moshi:isVisible()==false then
a.Panel_moshi:setVisible(true)
local c=" "
local d=55
if a.phase==SuperMapBrawlConst.COMPETITION_PHASE.COMPETITION_PREPARE then
a.Label_moshi:setText(lang("translate_3658"))
c=lang("translate_3659")
d=125
elseif a.phase==SuperMapBrawlConst.COMPETITION_PHASE.PROTECT_PHASE then
a.Label_moshi:setText(lang("translate_3660"))
c=lang("translate_3661")
else
end
if a.label then
a.label:removeFromParentAndCleanup(true)
a.label=nil
end
local e,f=g.richTextUtil:hypertextToTable(c)
a.label=g.richTextUtil:createRichTextFromTable(e,CCSize(600,35),f)
a.label:setAnchorPoint(CCPoint(0.5,0.5))
a.Panel_jianyi:addChild(a.label)
a.label:setPosition(ccp(d,0))
end
a.Panel_start:setVisible(false)
a.Panel_end:setVisible(false)
a.timeNumber:setText(b)
end
_B(_M,"showStartTimeTips",2461,"showEndTimeTips",2460,"addTime",5812)
function _lessTimerChangeFunc(a,b)
if a.phase==SuperMapBrawlConst.COMPETITION_PHASE.COMPETITION_PREPARE and b<61 then
a:showStartTimeTips(b)
elseif a.phase==SuperMapBrawlConst.COMPETITION_PHASE.CONFUSED_PHASE and b<61 then
elseif a.phase==SuperMapBrawlConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE and b<61 then
a:showEndTimeTips(b)
end
if a.moshiFlag and b<6 then
a:moshiTipsShow(b)
end
return g.timeUtil:getTimeString(b)
end
_B(_M,"_lessTimerComplete",168,"removeTime",2120)
function setWatchFightStateShow(a)
local b=g.mainData.superMapBrawlMapData:getUserData()
local c=b:getSelfBaseUserWarInfo()
local d=c.State
if d==g.superMapBrawlConst.EGuildWarUserState.GWUS_WATCH or d==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEAD or d==g.superMapBrawlConst.EGuildWarUserState.GWUS_GAME_OVER then
a.Panel_guanzhan:setVisible(true)
else
a.Panel_guanzhan:setVisible(false)
end
a.Image_dieBg:setVisible(d==g.superMapBrawlConst.EGuildWarUserState.GWUS_GAME_OVER)
end
_B(_M,"isShow",1343,"moveHide",6293) end)
_R("game/modules/superMapBrawl/mapView/mapComponent/SuperMapVictoryTipsItem",function(...) module(...,_SU"BaseUI",_PS)HeadIcon=require"ui.headIcon.headIcon"
_B(_M,"dispose",2531,"ctor",4856,"loadRes",213,"removeRes",214)
function addNoter(a)regNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_END,a.battleEndPaly,a)end
function removeNoter(a)removeNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_END,a)end
function battleEndPaly(a,b)local c=b.data.dto if c.DefUid==0 then return end a.userData=g.mainData.superMapBrawlMapData.userData a.userSelfInfo=a.userData:getSelfInfo()if a.userSelfInfo.BaseUserInfo.Uid==c.DefUid or a.userSelfInfo.BaseUserInfo.Uid==c.AtkUid then table.insert(a.palyTab,c)if not a.isPaly and a.palyTab[1]~=nil then a:palyNext()end end end
_B(_M,"initLayout",4042,"palyNext",4450)
function setInfoData(a,b)if b.IsAtkWin==nil then return end a:_removeHeadImage()if b.IsAtkWin==1 then a.winUid=b.AtkUid a.loseUid=b.DefUid else a.winUid=b.DefUid a.loseUid=b.AtkUid end a.userData=g.mainData.superMapBrawlMapData.userData local c,d=a.userData:getUserData(a.winUid),a.userData:getUserData(a.loseUid)a.headImage1=a:getHeadImageByData(c.BaseUserInfo)a.headImage2=a:getHeadImageByData(d.BaseUserInfo)a.Image_left:addChild(a.headImage1)a.Image_right:addChild(a.headImage2)a.Label_left:setText(c.BaseUserInfo.RoleName)a.Label_right:setText(d.BaseUserInfo.RoleName)end
_B(_M,"_removeHeadImage",4448,"getHeadImageByData",5663,"setHeadImage",6160,"palyEffect",7257,"createInstance",239) end)
_R("game/modules/superMapBrawl/mapView/mapData/SuperMapGuildsData",function(...) module(...,seeall("lib.Class"),_PS)
BaseGuildInfoDto=_RM"superMapBrawl.mapView.mapDto.base.BaseGuildInfoDto"
SuperMapUtil=_RM"superMapBrawl.mapView.mapUtil.SuperMapUtil"
SuperMapNetwork=_RM("superMapBrawl.SuperMapNetwork"):ins()
_B(_M,"ctor",1511,"toString",22,"regPush",2,"parseData",6447,"getAllGuildInfoDtos",83,"getGuildInfoById",759,"removeGuildInfoById",3623)
function getTileColorByGuildId(a,b)
local c=g.mainData.superMapBrawlMapData.userData
if b==c.userSelfInfo.BaseUserInfo.GuildId then
return"self"
end
for d,e in ipairs(a.guildIds)do
if e==b then
return d
end
end
end
_B(_M,"resetGuildInfo",2) end)
_R("game/modules/superMapBrawl/mapView/mapData/SuperMapItemsData",function(...) module(...,seeall("lib.Class"),_PS)
SuperMapUtil=_RM"superMapBrawl.mapView.mapUtil.SuperMapUtil"
MapObjectsDto=_RU"tiledMap.mapDto.MapObjectsDto"
TileObjectDto=_RU"tiledMap.mapDto.TileObjectDto"
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
BuildInfoDto=_RM"superMapBrawl.mapView.mapDto.BuildInfoDto"
DoBattleBeginArmyDto=_RM"superMapBrawl.mapView.mapDto.fight.DoBattleBeginArmyDto"
UserBattleLogDto=_RM"superMapBrawl.mapView.mapDto.fight.UserBattleLogDto"
SuperMapNetwork=_RM("superMapBrawl.SuperMapNetwork"):ins()
_B(_M,"ctor",2296,"toString",23,"regPush",5984,"unRegPush",3651)
function parseData(a,b)
a.buildInfo=b.buildInfo
a._itemsData={}
a.mapObjectsDto=MapObjectsDto:new()
a._guildInitHome={}
for c,d in pairs(a.buildInfo)do
local e=d.TiledPos
local f=g.tiledUtil:simplreKeyToCoor(e)
local h=MapCoorDto:new(f,e)
local i=TileObjectDto:new(h,{d.BuildTId},d.BuildId)
a.mapObjectsDto:insertTileObject(i)
local j=BuildInfoDto:new(d)
a._itemsData[e]=j
if j.InitGuildId and j.InitGuildId~=0 and j:isHomeBuild()then
a._guildInitHome[j.InitGuildId]={
buildId=j.BuildId,
coorId=e
}
end
end
end
function getGuildInitHome(a)return a._guildInitHome or{}end
_B(_M,"getMapObjectsDto",92,"getAllItems",58,"getItemTableByCoor",2499,"getItemTableByCoorId",753,"getItemTableByBuildId",3106,"removeItemTableByCoor",5180,"setItemTableByCoor",2883,"getCityBuildIDsByGuildId",4657,"getCityHomeInfoByGuildId",4880)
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
c.OccupyTime=b.OccupyTime
sendNotification(g.superMapBrawlConst.CC_PUSH_BUILD_GUILD_CHANGE,{e})
end
if c.BuildHP~=b.BuildHP then
c.BuildHP=b.BuildHP
sendNotification(g.superMapBrawlConst.CC_PUSH_BUILD_HP_CHANGE,b)
end
end
function onPushDoBattleBegin(a,b)
local c=a:getItemTableByBuildId(b.BuildId)
local d=DoBattleBeginArmyDto:new(b.BattleArmy)
c:insertDoBattle(d)
sendNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_BEGIN,b.BattleArmy)
end
function onPushDoBattleEnd(a,b)
local c=UserBattleLogDto:new(b)
local d=a:getItemTableByBuildId(b.BuildId)
d:removeDoBattle(b.BattleTime)
sendNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_END,{dto=c})
end
_B(_M,"dispose",1003,"resetBuilderData",2108) end)
_R("game/modules/superMapBrawl/mapView/mapData/SuperMapMapData",function(...) module(...,_SC"BindableData",_PS)
SuperMapUsersData=_RM"superMapBrawl.mapView.mapData.SuperMapUsersData"
SuperMapItemsData=_RM"superMapBrawl.mapView.mapData.SuperMapItemsData"
SuperMapGuildsData=_RM"superMapBrawl.mapView.mapData.SuperMapGuildsData"
BaseGuildInfoDto=_RM"superMapBrawl.mapView.mapDto.base.BaseGuildInfoDto"
SuperMapNetwork=_RM("superMapBrawl.SuperMapNetwork"):ins()
_B(_M,"ctor",1619)
function toString(a)return"superMapBrawlMapData"end
_B(_M,"getOpenSwitchEnums",688,"isFunctionOpen",8,"methodName",13,"methodArgs",2)
function regPush(a)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_ALLDATA,function(b)a:onPushAllData(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_SWITCH_BRAWL,function(b)a:onResetBrawlData(b)end)
end
function unRegPush(a)SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_ALLDATA)end
_B(_M,"setLoginRet",581)
function onPushAllData(a,b)
a:parseData(b,a.loginRet)
sendNotification(g.superMapBrawlConst.CC_NOTI_PUSH_ALLDATA)
end
_B(_M,"parseData",7017,"_parseUserData",5086,"_parseBuilderData",4130,"_parseGuildInfo",1833,"getItemsData",77,"getUserData",97,"dispose",1003)
function resetBrawlData(a)
local b=a.builderData:getGuildInitHome()
a.userData:resetBrawlData(b)
a.builderData:resetBuilderData()
a.guildsData:resetGuildInfo()
end
function onResetBrawlData(a)
sendNotification(g.superMapBrawlConst.CC_PUSH_USER_ENERGY_CHANGE)
sendNotification(g.superMapBrawlConst.CC_NOTE_ENTER_BRAWL)
end end)
_R("game/modules/superMapBrawl/mapView/mapData/SuperMapUsersData",function(...) module(...,seeall("lib.Class"),_PS)
SuperMapNetwork=_RM("superMapBrawl.SuperMapNetwork"):ins()
BaseUserInfoDto=_RM"superMapBrawl.mapView.mapDto.base.BaseUserInfoDto"
BaseUserWarInfoDto=_RM"superMapBrawl.mapView.mapDto.base.BaseUserWarInfoDto"
UserOtherInfoDto=_RM"superMapBrawl.mapView.mapDto.base.UserOtherInfoDto"
UserSelfInfoDto=_RM"superMapBrawl.mapView.mapDto.base.UserSelfInfoDto"
_B(_M,"ctor",2296,"toString",25,"regPush",7917,"unRegPush",6716,"parseData",2768,"initAllUserData",6020,"inserUserData",5619,"removeUserData",3954,"getUserData",752,"getAllUserListData",40)
function initSelfUserData(a,b,c)
if type(b)~="table"then return end
local d={}
d.Uid=c
d.RoleName=g.mainData.userdata.uname
d.ServerId=g.mainData.userdata.server_id
d.Power=b.Power
d.GuildId=g.mainData.legionCrossServerData:getGuildID()
d.DressID=g.mainData.userdata.dress_id
d.TitleID=g.mainData.playerTitleData:getMyTitle()
d.AvatarID=g.mainData.userdata.avatar_id or 0
d.Quality=g.mainData.herosData:getMajorHeroInfo():getQuality()
d.UtID=g.mainData.userdata.utid
b.UserInfo=d
a.userSelfInfo=UserSelfInfoDto:new(b)
local e=b.UserWarInfo
local f={
UserWarInfo=e,
UserInfo=d
}
a:inserUserData(f)
end
_B(_M,"getSelfInfo",98,"getSelfBaseUserWarInfo",259)
function getAttackerAndDefanceQuene(a,b,c)
local d={}
local e={}
for f,h in ipairs(a._allUserList)do
local i=h.BaseUserWarInfo
local j=h.BaseUserInfo
local k=i.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK
local l=j.GuildId==c
local m=i.BaseMarch.CurrentBuildId==b
local n=i.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_MARCH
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
local j=h.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK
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
local j=h.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK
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
if d.BaseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_MARCH then
b[c]=d
end
end
return b
end
function onPushEnterMap(a,b)
a:inserUserData(b)
sendNotification(g.superMapBrawlConst.CC_PUSH_ENTER_MAP,b.UserInfo.Uid)
end
function onPushChangePos(a,b)
local c=a:getUserData(b.Uid)
c.BaseUserWarInfo.BaseMarch.CurrentBuildId=b.CurrentBuildId
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId=b.CurrentBuildId
end
sendNotification(g.superMapBrawlConst.CC_PUSH_USER_POS_CHANGE)
sendNotification(g.superMapBrawlConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_CHANGE_POS})
end
function onPushStateChange(a,b)
local c=a:getUserData(b.Uid)
local d=c.BaseUserWarInfo.State
local e=b.State
c.BaseUserWarInfo.State=b.State
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserWarInfo.State=b.State
end
if e==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEAD then
a.userSelfInfo.LastDeadTime=g.timeManager:getServerTime()
end
sendNotification(g.superMapBrawlConst.CC_PUSH_USER_STATE_CHANGE,{uid=b.Uid,oldSt=d,newSt=e})
sendNotification(g.superMapBrawlConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_STATE_CHANGE})
end
function onPushRevive(a,b)
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.DeadNum=b.DeadNum
a.userSelfInfo.FreeReviveNum=b.FreeReviveNum
sendNotification(g.superMapBrawlConst.CC_PUSH_USER_REVIVE_CHANGE)
sendNotification(g.superMapBrawlConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_REVIVE})
end
end
function onPushMarch(a,b)
local c=a:getUserData(b.Uid)
c.BaseUserWarInfo:updateMarchDto(b.MarchData)
local d=c.BaseUserInfo.GuildId
local e=c.BaseUserWarInfo.BaseMarch
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserWarInfo:updateMarchDto(b.MarchData)
if a.userSelfInfo.BaseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_MARCH then
a.userSelfInfo.BaseUserWarInfo.BaseMarch.MarchTime=g.timeManager:getServerTime()
c.BaseUserWarInfo.BaseMarch.MarchTime=g.timeManager:getServerTime()
end
end
sendNotification(g.superMapBrawlConst.CC_PUSH_MARCH_CHANGE,{uid=b.Uid,marchDto=e,guildId=d})
sendNotification(g.superMapBrawlConst.CC_PUSH_USER_INFO_CHANGE,
{type=g.netConst.SC_CC_USER_MARCH,uid=b.Uid,marchDto=e})
end
function onPushEnergyChange(a,b)
local c=a:getUserData(b.Uid)
c.BaseUserWarInfo.Energy=b.Energy
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserWarInfo.Energy=b.Energy
end
sendNotification(g.superMapBrawlConst.CC_PUSH_USER_ENERGY_CHANGE)
sendNotification(g.superMapBrawlConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_ENERGY_CHANGE})
end
function onPushPointChange(a,b)
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.Points=b.Points
sendNotification(g.superMapBrawlConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_POINTS_CHANGE})
end
end
function onPushPowerChange(a,b)
local c=a:getUserData(b.Uid)
c.BaseUserInfo.Power=tonumber(b.Power)
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserInfo.Power=tonumber(b.Power)
end
sendNotification(g.superMapBrawlConst.CC_PUSH_USER_POWER_CHANGE)
sendNotification(g.superMapBrawlConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_POWER_CHANGE})
end
function onPushBattleResult(a,b)
a.BattleResult=b
sendNotification(g.superMapBrawlConst.CC_PUSH_BATTLE_RESULT,b)
end
_B(_M,"dispose",1003)
function resetBrawlData(a,b)
for c,d in pairs(a._allUserDict)do
local e=b[d.BaseUserInfo.GuildId]
d:resetBrawlData(e.buildId)
end
local f=b[a.userSelfInfo.BaseUserInfo.GuildId]
a.userSelfInfo:resetBrawlData(f.buildId)
end end)
_R("game/modules/superMapBrawl/mapView/mapDto/BuildInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
DoBattleBeginArmyDto=_RM"superMapBrawl.mapView.mapDto.fight.DoBattleBeginArmyDto"
_B(_M,"ctor",1510,"getClassType",18)
function initData(a,b)
a.BuildId=b.BuildId
a.BuildHP=b.BuildHP
a.GuildId=b.GuildId
a.BuildTId=b.BuildTId
a.InitGuildId=b.InitGuildId
a.OccupyTime=b.OccupyTime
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
if b.build_type==g.superMapBrawlConst.CC_ITEM_TYPE.base_camp then
return true
end
return false
end
_B(_M,"isOccupied",249,"getDb",2899,"getCityDb",2900,"isShowFlag",1212,"isSelfBuild",2,"dispose",2933,"resetData",5382) end)
_R("game/modules/superMapBrawl/mapView/mapDto/SuperMapRankItemDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",2)
function parseData(a,b,c,d,e)
a.index=c
a.rank=d
a.uid=b.uid
a.pid=b.pid
a.uname=b.uname
a.plat=b.plat
a.quality=tonumber(b.quality or 1)
a.vip=b.vip
a.dress_id=b.dress_id
a.avatar_id=b.avatar_id or 0
a.title_id=b.title_id or 0
a.htid=b.htid
a.utid=b.utid
a.level=b.level
a.fight_force_max=b.fight_force
a.fighting=b.fight_force
a.server_id=b.server_id
a.cg_uid=b.cg_uid
a.points=b.points
a.cross_guild_id=b.cross_guild_id
a.guild_name=b.guild_name
a.guild_level=b.guild_level
a.fight_force=b.fight_force
a.grain_num=b.grain_num
a.guild_icon=b.guild_icon
a.guild_sid=b.guild_sid
a.duration=b.duration
a.smash_points=b.smash_points
a.total_points=b.total_points
a.tabIndex=e
end end)
_A("game/modules/superMapBrawl/mapView/mapDto/base/BaseGuildInfoDto","game/modules/superMap/mapView/mapDto/base/BaseGuildInfoDto")
_R("game/modules/superMapBrawl/mapView/mapDto/base/BaseMarchDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",1510,"getClassType",15,"initData",709,"updateData",4781,"getMarchResidue",3217,"isMarchCD",4362,"isLimitMarch",4870,"dispose",224,"resetData",546) end)
_A("game/modules/superMapBrawl/mapView/mapDto/base/BaseUserInfoDto","game/modules/superMap/mapView/mapDto/base/BaseUserInfoDto")
_R("game/modules/superMapBrawl/mapView/mapDto/base/BaseUserWarInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
BaseMarchDto=_RM"superMapBrawl.mapView.mapDto.base.BaseMarchDto"
_B(_M,"ctor",1510,"getClassType",17,"initData",709,"updateData",2979,"updateMarchDto",3398)
function isTouchEnable(a)
local b,c,d
b=a.State~=g.superMapBrawlConst.EGuildWarUserState.GWUS_WATCH
c=a.State~=g.superMapBrawlConst.EGuildWarUserState.GWUS_DEAD
d=a.State~=g.superMapBrawlConst.EGuildWarUserState.GWUS_GAME_OVER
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
if a.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_GAME_OVER then
return true
end
end
_B(_M,"dispose",2932)
function resetData(a,b)
if a.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_GAME_OVER then
a.State=g.superMapBrawlConst.EGuildWarUserState.GWUS_WATCH
elseif a.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_WATCH then
a.State=g.superMapBrawlConst.EGuildWarUserState.GWUS_WATCH
else
a.State=g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK
end
a.Energy=g.databaseManager.clanContendReader:getRowById(1).initial_energy
if a.BaseMarch then
a.BaseMarch:resetData(b)
end
end end)
_R("game/modules/superMapBrawl/mapView/mapDto/base/UserOtherInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
BaseUserWarInfoDto=_RM"superMapBrawl.mapView.mapDto.base.BaseUserWarInfoDto"
BaseUserInfoDto=_RM"superMapBrawl.mapView.mapDto.base.BaseUserInfoDto"
_B(_M,"ctor",1510,"getClassType",30,"initData",709,"updateData",5461,"dispose",4759)
function resetBrawlData(a,b)a.BaseUserWarInfo:resetData(b)end end)
_R("game/modules/superMapBrawl/mapView/mapDto/base/UserSelfInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
BaseUserWarInfoDto=_RM"superMapBrawl.mapView.mapDto.base.BaseUserWarInfoDto"
BaseUserInfoDto=_RM"superMapBrawl.mapView.mapDto.base.BaseUserInfoDto"
_B(_M,"ctor",1510,"getClassType",31,"initData",709,"updateData",6546,"dispose",4759,"resetBrawlData",2458) end)
_A("game/modules/superMapBrawl/mapView/mapDto/fight/DoBattleBeginArmyDto","game/modules/superMap/mapView/mapDto/fight/DoBattleBeginArmyDto")
_A("game/modules/superMapBrawl/mapView/mapDto/fight/UserBattleLogDto","game/modules/fodderBattle/mapView/mapDto/fight/UserBattleLogDto")
_A("game/modules/superMapBrawl/mapView/mapDto/tileGraph/ArcDto","game/modules/superMap/mapView/mapDto/tileGraph/ArcDto")
_A("game/modules/superMapBrawl/mapView/mapDto/tileGraph/MGraphDto","game/modules/superMap/mapView/mapDto/tileGraph/MGraphDto")
_R("game/modules/superMapBrawl/mapView/mapItems/SuperMapBarrierItem",function(...) module(...,_SM"superMapBrawl.mapView.mapItems.SuperMapBaseItem",_PS)
function ctor(a,b)
super.ctor(a,b)
a._itemDataTable={}
a.zOrderLv=g.superMapBrawlConst.ITEM_ZORDR_LV.barrier
end
_B(_M,"canWalk",2843,"isBarrierItem",545,"getTypeFlag",19) end)
_R("game/modules/superMapBrawl/mapView/mapItems/SuperMapBaseItem",function(...) module(...,_SU"tiledMap.mapItems.BaseMapItem",_PS)
SuperMapMapProxy=_RM"superMapBrawl.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"createInstance",2442,"ctor",6729,"getItemData",57,"getTileObjectDto",74,"isBigItem",657)
function isHomeItem(a)a._tileObjectDto:isHomeBuild()end
_B(_M,"isItemValid",2969,"updateValid",8,"_getDb",2842,"getItemId",5744,"getCityBuildID",5743,"_playAudio",2741,"resetInstance",6144,"_setInsOffset",7249,"getInsOffset",2731,"_setInsScale",3704,"_loadSpine",36,"getItemParticularZOrder",260,"canWalk",6,"canInterface",263,"_beforeInterface",8,"onInterface",36,"sinkTileOnCoor",5466,"getTypeFlag",20,"dispose",3209) end)
_R("game/modules/superMapBrawl/mapView/mapItems/SuperMapBuilderItem",function(...) module(...,_SM"superMapBrawl.mapView.mapItems.SuperMapBaseItem",_PS)
SuperMapBuilderEffectCpt=_RM"superMapBrawl.mapView.mapComponent.SuperMapBuilderEffectCpt"
function ctor(a,b)super.ctor(a,b)a.zOrderLv=g.superMapBrawlConst.ITEM_ZORDR_LV.builder end
_B(_M,"canInterface",8)
function canWalk(a,b,c)
local d=a:_getDb()
if b then
local e=g.mainData.superMapBrawlMapData.userData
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
local b=g.mainData.superMapBrawlMapData.userData
local c=b.userSelfInfo.BaseUserInfo.GuildId
return a:isSameGuild(c)
end
_B(_M,"isBarrierItem",1486,"getTypeFlag",21)
function onInterface(a,b,c)
local d=a:_beforeInterface()
if(not d)then
return
end
g.moduleManager.open(g.panelNameConst.superMapBrawlClickBuildingPanel_2,{itemData=a._itemDataTable,tileObjectDto=a._tileObjectDto,isConnect=c})
end
_B(_M,"dispose",224) end)
_R("game/modules/superMapBrawl/mapView/mapItems/factory/SuperMapItemFactory",function(...) module(...,seeall("lib.Class"),_PS)
SuperMapBarrierItem=_RM"superMapBrawl.mapView.mapItems.SuperMapBarrierItem"
SuperMapBuilderItem=_RM"superMapBrawl.mapView.mapItems.SuperMapBuilderItem"
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a._itemTypes={
[g.superMapBrawlConst.CC_ITEM_TYPE.barrier]=SuperMapBarrierItem,
[g.superMapBrawlConst.CC_ITEM_TYPE.normal_buider]=SuperMapBuilderItem,
[g.superMapBrawlConst.CC_ITEM_TYPE.base_camp]=SuperMapBuilderItem,
}
end
_B(_M,"cloneItem",3425,"createItem",5473,"getObjIns",4675,"getTmxObjectType",4655) end)
_R("game/modules/superMapBrawl/mapView/mapProxy/SuperMapMapProxy",function(...) module(...,_SC"BaseProxy",_PS)
SuperMapNetwork=_RM"superMapBrawl.SuperMapNetwork"
SpecialTextEventDto=_RS"story.storyEvents.SpecialTextEventDto"
_ins=nil
_B(_M,"ins",951,"ctor",4062,"loginSuperMap",1246)
function getHostInfo(a)
local b=function(b,c)
a:loginConnect(b)
end
g.network:sendMsg("crossGuildWarDev.getHostInfo",b)
end
_B(_M,"loginConnect",3949)
function login(a)
if(a.login_result)then
local b=function(b,c)
a.loginCbFun(b,c)
end
local c=g.mainData.userdata.server_id
local d=g.mainData.userdata.pid
a.network:sendMsg("crossGuildWarDev.login",b,{c,d})
else
g.alertSuspend:showAlert(lang("login_14"))
end
end
_B(_M,"toString",4)
function essentialData(a)return{g.mainData.superMapBrawlMapData}end
function sendEnterMap(a,b,c)
a.network:sendMsg(
g.netConst.CS_CC_USER_ENTER_DEV,
function(c,d)
if c.err==0 then
b(c)
else
a:dealRespErrCode(c.err)
end
end
)
end
function setMapIns(a,b)a._mapIns=b a._curMapData=g.mainData.superMapBrawlMapData end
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
g.network:sendMsg("crossGuildWarDev.getGuildBattleLog",d,{c})
end
_B(_M,"getBattleLogUserDataByUid",5119,"mergeTable",5228)
function justPlay(a,b)
local c=function(c,d)
if c.err==0 then
if b then
b()
end
else
a:dealRespErrCode(c.err)
end
end
a.network:sendMsg(g.netConst.CS_CC_USER_REGISTER_DEV,c)
end
function sendLeaveMap(a,b)
a.network:sendMsg(
g.netConst.CS_CC_USER_LEAVE_DEV,
function(c,d)
if c.err==0 then
b()
if a.isAutoBattle then
a:setAutoCombat(false)
end
else
a:dealRespErrCode(c.err)
end
end
)
end
function sendMarch(a,b,c)
local d=a.userData.userSelfInfo.BaseUserInfo.Uid
local e={b}
a.network:sendMsg(
g.netConst.CS_CC_MARCH_DEV,
function(b,d)
if b.err==0 then
if c then c()end
else
a:dealRespErrCode(b.err)
end
end,
e
)
end
function sendMarchSpeedUp(a,b)
a.network:sendMsg(
g.netConst.CS_CC_MARCH_SPEEDUP_DEV,
function(c,d)
if c.err==0 then
if b then
b(c)
sendNotification(g.superMapBrawlConst.CC_PUSH_USER_MARCH_SPEED_UP)
end
else
a:dealRespErrCode(c.err)
end
end
)
end
function sendReborn(a,b)
a.network:sendMsg(
g.netConst.CS_CC_REBORN_DEV,
function(c,d)
if c.err==0 and b then
b()
else
a:dealRespErrCode(c.err)
end
end
)
end
function sendChallenge(a,b,c)
a.network:sendMsg(
g.netConst.CS_CC_CHALLENGE_DEV,
function(d,e)
if d.err==0 then
if c then
c()
end
if a.isAutoBattle and b==0 then
a:setAutoCombat(true)
else
a:setAutoCombat(false)
end
else
if a.isAutoBattle then
a:setAutoCombat(false)
end
a:dealRespErrCode(d.err)
end
end,
{b}
)
end
function sendRevive(a,b)
a.network:sendMsg(
g.netConst.CS_CC_REVIVE_DEV,
function(c,d)
if c.err==0 and b then
b(c)
else
a:dealRespErrCode(c.err)
end
end
)
end
function sendGetMarchTime(a,b,c)
a.network:sendMsg(
g.netConst.CS_CC_GET_MARCH_TIME_DEV,
function(b,d)
if b.err==0 and c then
c(b.ret)
else
a:dealRespErrCode(b.err)
end
end,
{b}
)
end
function dealRespErrCode(a,b)
local c=""
if b==g.superMapBrawlConst.CC_ERR_CODE.ErrGuildWarSelfInBattle then
c=lang("translate_3635")
elseif b==g.superMapBrawlConst.CC_ERR_CODE.ErrGuildWarTargetInBattle then
c=lang("translate_3636")
elseif b==g.superMapBrawlConst.CC_ERR_CODE.ErrGuildWarInProtectTime then
c=lang("translate_3637")
elseif b==g.superMapBrawlConst.CC_ERR_CODE.ErrGuildWarCanNotFindPath then
c=lang("translate_3638")
elseif b==g.superMapBrawlConst.CC_ERR_CODE.ErrGuildWarSameGuild then
c=lang("translate_3639")
elseif b==g.superMapBrawlConst.CC_ERR_CODE.ErrGuildWarCanPVP then
c=lang("translate_3640")
elseif b==g.superMapBrawlConst.CC_ERR_CODE.ErrGuildWarBuildHPLimit then
c=lang("translate_3641")
elseif b==g.superMapBrawlConst.CC_ERR_CODE.ErrGuildWarMarchSpeedUpCD then
c=lang("translate_3642")
elseif b==g.superMapBrawlConst.CC_ERR_CODE.ErrGuildWarMarchMinWalkLimit then
local d=g.databaseManager.clanContendReader:getRowById(1).minTime_walk
c=string.format(lang("translate_3643"),d)
elseif b==g.superMapBrawlConst.CC_ERR_CODE.ErrGuildWarTargetInMarch then
c=lang("translate_3644")
elseif b==g.superMapBrawlConst.CC_ERR_CODE.ErrGuildWarTargetGameOver then
c=lang("translate_3645")
elseif b==g.superMapBrawlConst.CC_ERR_CODE.ErrGuildWarSelfGameOver then
c=lang("translate_3646")
elseif b==g.superMapBrawlConst.CC_ERR_CODE.ErrGuildWarTargetChgPos then
c=lang("translate_3647")
elseif b==g.superMapBrawlConst.CC_ERR_CODE.ErrGuildWarInTransitionTime then
c=lang("translate_3772")
elseif b==g.superMapBrawlConst.CC_ERR_CODE.ErrGuildWarInCrazyTime then
c=lang("translate_3773")
else
c=lang("activity_actCode_3")
end
if b~=0 then
g.alertSuspend:showAlert(c)
end
end
_B(_M,"getSmallMapScaFactor",12,"getWorldMapScaFactor",11,"getMapBoundSize",534)
function getSelfBuildInfo(a)
local b=a.userData.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId
if a.userData.userSelfInfo.BaseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_MARCH then
b=a.userData.userSelfInfo.BaseUserWarInfo.BaseMarch.TargetBuildId
end
local c=a.builderData:getItemTableByBuildId(b)
return c
end
_B(_M,"getMapStartPos",5639,"getSelfIsFight",3328,"getItemsMapObjectsDto",1217,"getItemsData",650,"getAttackerAndDefanceQuene",7090,"getBuildFightQuene",5178,"getAttackerAndDefanceQueneForThree",7266,"getBuildFightQueneForTwo",5620)
function getEnemyAttackInfo(a)
local b={}
b["type"]=g.superMapBrawlConst.MAP_ACT_INFO.ENEMYATTACK_TYPE
local c=a.userData.userSelfInfo.BaseUserInfo.GuildId
local d=a:getItemsData()
local e=d:getCityBuildIDsByGuildId(c)
local f={}
for h,i in ipairs(e)do
f[i]=true
end
local j={}
for k,l in ipairs(a.userData:getAllUserListData())do
if l.BaseUserInfo.GuildId~=c and l.BaseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_MARCH then
if f[l.BaseUserWarInfo.BaseMarch.TargetBuildId]then
local m=a.guildsData:getGuildInfoById(l.BaseUserInfo.GuildId)
table.insert(j,{userInfo=l,guildInfo=m})
end
end
end
b["listData"]=j
return b
end
function getWarSituationInfo(a)
local b=a.userData:getSelfBaseUserWarInfo()
local c=b.State
if c==g.superMapBrawlConst.EGuildWarUserState.GWUS_WATCH then
return a:_gwusWatch()
elseif c==g.superMapBrawlConst.EGuildWarUserState.GWUS_MARCH then
return a:_gwusMarch()
elseif c==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEAD then
return a:_gwusDead()
elseif c==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK then
return a:_gwusDefAtk()
else
return a:_gwusGameOver()
end
end
_B(_M,"_gwusWatch",2279)
function _gwusMarch(a)
local b={}
b["type"]=g.superMapBrawlConst.MAP_ACT_INFO.MARCH_TYPE
return b
end
function _gwusDead(a)
local b={}
b["type"]=g.superMapBrawlConst.MAP_ACT_INFO.REVIVING_TYPE
return b
end
function _gwusDefAtk(a)
local b={}
b["type"]=g.superMapBrawlConst.MAP_ACT_INFO.STATIONED_TYPE
return b
end
_B(_M,"_gwusGameOver",2279,"setAutoBattle",580,"setAutoCombat",572)
function getAutoCombat(a)return a.autoCombat end
_B(_M,"autoAttackHandler",4768,"setPersonFightInfoData",7009,"getPersonFightInfoByUid",2783,"setAutoAttackItemData",1525)
function checkIsAttack(a,b,c,d)
local e=a.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId
local f=a.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId
local h=a:getSelfIsFight()
local i=true
if b.BuildHP<=0 then
if d then g.alertSuspend:showAlert(lang("translate_3641"))end
i=false
else
if e==b.BuildId then
local j=a.userData.userSelfInfo.BaseUserInfo.GuildId
if j~=b.GuildId then
if a.userData.userSelfInfo.BaseUserWarInfo.State~=g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK then
i=false
end
if h then
if d then g.alertSuspend:showAlert(lang("translate_3648"))end
i=false
end
if not b:isOccupied()then
if not a:isSameGuildForAttackQuene(j,c)then
if d then g.alertSuspend:showAlert(lang("translate_3640"))end
i=false
end
else
local k=b.BuildId
local l=b.GuildId
local m=a.userData:isEmptyForDefendQuene(k,l)
if not m then
if d then g.alertSuspend:showAlert(lang("translate_3649"))end
i=false
end
end
else
if d then g.alertSuspend:showAlert(lang("translate_3650"))end
i=false
end
end
end
return i
end
function getAutoCombat(a)return a.isAutoBattle and a.autoCombat end
function isSameGuildForAttackQuene(a,b,c)
local d=a.userData.userSelfInfo.BaseUserInfo.GuildId
for e,f in ipairs(c)do
local h=f.user
if h then
if d~=h.BaseUserInfo.GuildId and h.BaseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK then
return false
end
end
end
return true
end
function transBrawlScene(a)
local b=g.databaseManager.clanContendReader:getRowById(2)
local c=b.content
local
d=string.gsub(c,"\\n","\n")
local e={d}
local f=0
local h=3
if b.endDelay then
h=b.endDelay/1000
end
local function i()
f=f+1
if f>#e then
g.moduleManager.close(g.panelNameConst.superMapTransPanel)
else
g.moduleManager.close(g.panelNameConst.superMapTransPanel)
local a=SpecialTextEventDto:new()
a.text=e[f]
a.endDelay=h
a.totalTime=b.transitionTime
g.moduleManager.open(g.panelNameConst.superMapTransPanel,{dto=a,cb=i})
end
end
i()
end end)
_A("game/modules/superMapBrawl/mapView/mapUtil/SuperMapUtil","game/modules/superMap/mapView/mapUtil/SuperMapUtil")
_R("game/modules/superMapBrawl/mapView/maps/SuperMapBrawlTiledMap",function(...) module(...,_SU"tiledMap.TiledMap",_PS)
SuperMapUtil=_RM"superMapBrawl.mapView.mapUtil.SuperMapUtil"
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
SuperMapProxy=_RM"superMapBrawl.SuperMapProxy"
SuperMapItemFactory=_RM("superMapBrawl.mapView.mapItems.factory.SuperMapItemFactory"):ins()
RouteFinder=_RM"superMapBrawl.mapView.mapComponent.RouteFinder"
SuperMapTileColorCpt=_RM"superMapBrawl.mapView.mapComponent.SuperMapTileColorCpt"
SuperMapBuilderEffectCpt=_RM"superMapBrawl.mapView.mapComponent.SuperMapBuilderEffectCpt"
SuperMapItemInfoCpt=_RM"superMapBrawl.mapView.mapComponent.SuperMapItemInfoCpt"
_B(_M,"ctor",3174)
function _addNoter(a)
regNotification(g.superMapBrawlConst.CC_PUSH_USER_STATE_CHANGE,a.onStateRmRouteFinder,a)
regNotification(g.superMapBrawlConst.CC_PUSH_MARCH_CHANGE,a.addRouteFinder,a)
regNotification(g.superMapBrawlConst.CC_NOTE_NETWORKCLOSED,a.clearRouteFinders,a)
regNotification(g.noteConst.NETWORK_CLOSE,a.clearRouteFinders,a)
end
function _removeNoter(a)
removeNotification(g.superMapBrawlConst.CC_PUSH_USER_STATE_CHANGE,a)
removeNotification(g.superMapBrawlConst.CC_PUSH_MARCH_CHANGE,a)
removeNotification(g.superMapBrawlConst.CC_NOTE_NETWORKCLOSED,a)
removeNotification(g.noteConst.NETWORK_CLOSE,a)
end
_B(_M,"initMapTiles",7428,"setBrightTileInfo",3424,"_addConfigItem",6764,"createAndAddNewItemToMap",1264,"setItemLocalZOrder",103,"checkIsInterFace",5235)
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
local j=false
for k,l in pairs(f)do
if l and l["isSelfGuild"]and l:isSelfGuild()then
j=true
end
end
local m=a:getBigItemFromMap(c)
if not m then
g.alertSuspend:showAlert(lang("translate_3767"))
return
end
if not a:checkIsInterFace(m,c)then Logger.showTrace("没交互 & 不能走")return end
a:onInterface(m)
end
function onInterface(a,b)
for c,d in pairs(b)do
if d:canInterface()then
local e=1
d:onInterface(nil,e)
return
end
end
end
_B(_M,"_dealPnFunc",3968,"isBlokingExit",250,"getAdaptMapBound",7966)
function initBuilderInfoCpt(a)
local b=a.bigItems
local c={
smTiledMapIns=a,
builderItems=b
}
local d=a._map:getTileMaxZOrder()+g.superMapBrawlConst.ITEM_ZORDR_LV.builder
a.builderInfoCpt=SuperMapItemInfoCpt:new(c)
a._map:addChild(a.builderInfoCpt)
a._map:reorderChild(a.builderInfoCpt,d)
end
function initBuilderEffectCpt(a)
local b=a.homeItems
local c={
smTiledMapIns=a,
builderItems=b
}
local d=a._map:getTileMaxZOrder()+g.superMapBrawlConst.ITEM_ZORDR_LV.builder
a.builderEffectCpt=SuperMapBuilderEffectCpt:new(c)
a._map:addChild(a.builderEffectCpt)
a._map:reorderChild(a.builderEffectCpt,d)
end
function onMapScaling(a,b,c)
a.builderEffectCpt:onMapScaling(b,c)
sendNotification(g.superMapBrawlConst.CC_NOTE_MAP_SCALE,{oldSca=b,newSca=c})
end
function initTileColorCpt(a)
local b={
smTiledMapIns=a,
}
local c=a._map:getTileMaxZOrder()+g.superMapBrawlConst.ITEM_ZORDR_LV.mark
a.tileColorCpt=SuperMapTileColorCpt:new(b)
a._map:addChild(a.tileColorCpt)
a._map:reorderChild(a.tileColorCpt,c)
end
function initUserMarch(a)
local b=g.mainData.superMapBrawlMapData.userData:getMarchUsersData()
for c,d in pairs(b)do
if d.BaseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_MARCH then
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
local f=g.mainData.superMapBrawlMapData.builderData
local h=f:getItemTableByBuildId(c.CurrentBuildId).coor
local i=f:getItemTableByBuildId(c.TargetBuildId).coor
local j=c.MarchStartTime
local k=c.MarchEndTime-j
local l=g.timeManager:getServerTime()
local m=c.MarchNeedSec-(l-j)
local n=g.mainData.superMapBrawlMapData.userData
local o=e==n.userSelfInfo.BaseUserInfo.GuildId
local p=d==n.userSelfInfo.BaseUserInfo.Uid
if not a.routeDict[d]then
local q=function()
a:removeRouteFinder()
end
local r=a._map:getTileMaxZOrder()+g.superMapBrawlConst.ITEM_ZORDR_LV.route
local s=a._map:convertCoorGToP(h,ccp(0,0),true)
local t=a._map:convertCoorGToP(i,ccp(0,0),true)
local u={sp=s,ep=t,t=k,remTime=m,isSelf=p,isSelfGuild=o,callback=q}
local v=RouteFinder:new(u)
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
function onStateRmRouteFinder(a,b)
local c=b.data.uid
local d=b.data.oldSt
local e=b.data.newSt
if d==g.superMapBrawlConst.EGuildWarUserState.GWUS_MARCH and e~=g.superMapBrawlConst.EGuildWarUserState.GWUS_MARCH then
a:removeRouteFinder(c)
end
end
_B(_M,"removeRouteFinder",4646,"setlocalization",4138,"clearRouteFinders",4931,"dispose",6361) end)
_R("game/modules/superMapBrawl/mapView/maps/SuperMapSmallMapView",function(...) module(...,_SU"BaseUI",_PS)
TiledMapCamera=_RU"tiledMap.TiledMapCamera"
SuperMapMapProxy=_RM"superMapBrawl.mapView.mapProxy.SuperMapMapProxy"
SuperMapSamllMapItem=_RM"superMapBrawl.mapView.mapComponent.SuperMapSamllMapItem"
SuperMapTimeUtil=_RM"superMapBrawl.enterView.SuperMapTimeUtil"
_B(_M,"dispose",5790,"createInstance",239,"loadRes",617,"removeRes",626,"ctor",7050)
function initData(a)
a.userdata=g.mainData.superMapBrawlMapData:getUserData()
a.itemsData=g.mainData.superMapBrawlMapData:getItemsData()
a.userSelfInfo=a.userdata.userSelfInfo
a.configData=g.databaseManager.clanContendReader:getRowById(1)
end
function addNoter(a)
regNotification(g.superMapBrawlConst.CC_PUSH_MARCH_CHANGE,a.marchChangeHandler,a)
regNotification(g.superMapBrawlConst.CC_PUSH_USER_INFO_CHANGE,a.refreshItem,a)
regNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_BEGIN,a.battleBeginHandler,a)
regNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_END,a.battleEndHandler,a)
regNotification(g.superMapBrawlConst.CC_NOTE_MAP_SCALE,a.regMapSca,a)
regNotification(g.superMapBrawlConst.CC_PUSH_USER_STATE_CHANGE,a.onUserPosChange,a)
regNotification(g.superMapBrawlConst.CC_PUSH_USER_POS_CHANGE,a.onUserPosChange,a)
end
function removeNoter(a)
if hasNotification(g.superMapBrawlConst.CC_PUSH_MARCH_CHANGE,a)then
removeNotification(g.superMapBrawlConst.CC_PUSH_MARCH_CHANGE,a)
end
if hasNotification(g.superMapBrawlConst.CC_PUSH_USER_INFO_CHANGE,a)then
removeNotification(g.superMapBrawlConst.CC_PUSH_USER_INFO_CHANGE,a)
end
if hasNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)then
removeNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)
end
if hasNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_END,a)then
removeNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_END,a)
end
if hasNotification(g.superMapBrawlConst.CC_NOTE_MAP_SCALE,a)then
removeNotification(g.superMapBrawlConst.CC_NOTE_MAP_SCALE,a)
end
if hasNotification(g.superMapBrawlConst.CC_PUSH_USER_STATE_CHANGE,a)then
removeNotification(g.superMapBrawlConst.CC_PUSH_USER_STATE_CHANGE,a)
end
if hasNotification(g.superMapBrawlConst.CC_PUSH_USER_POS_CHANGE,a)then
removeNotification(g.superMapBrawlConst.CC_PUSH_USER_POS_CHANGE,a)
end
end
_B(_M,"initLayout",7673,"marchChangeHandler",6076)
function battleBeginHandler(a,b)
local c=a.userdata:getSelfBaseUserWarInfo()
local d=c.State
if d~=g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK then
return
end
if d==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK and a.proxy:getSelfIsFight()then
local e=b.data
if e.AtkUid==a.userSelfInfo.BaseUserInfo.Uid or e.DefUid==a.userSelfInfo.BaseUserInfo.Uid then
a.infoItem2:setData(a:gwusFight(e))
end
end
end
function gwusFight(a,b)
local c={}
c["type"]=g.superMapBrawlConst.MAP_ACT_INFO.BATTLE_TYPE
c["BeginTime"]=b.BeginTime
return c
end
_B(_M,"battleEndHandler",4562)
function createTabEvent(a)
local b={}
b["Button_world"]=function(...)
g.moduleManager.open(g.panelNameConst.superMapBrawlMapViewPanel)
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
a.phase=b
if b==g.superMapBrawlConst.COMPETITION_PHASE.PROTECT_PHASE or b==g.superMapBrawlConst.COMPETITION_PHASE.CONFUSED_PHASE
or b==g.superMapBrawlConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
a:setVisible(true)
else
a:setVisible(false)
end
if a.phase==g.superMapBrawlConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
a.Label_schedule:setText(lang("ui_4325"))
else
if a.curFreeReviveNum==a.userSelfInfo.FreeReviveNum then return end
local e=a.configData["free_life"]-a.userSelfInfo.FreeReviveNum
a.Label_schedule:setText(string.format("%s/%s",e,a.configData["free_life"]))
a.curFreeReviveNum=a.userSelfInfo.FreeReviveNum
end
end
_B(_M,"openSmallMap",7055,"initView",1561,"initInfoItem",5533)
function refreshItem(a)
if a.userdata.userSelfInfo.BaseUserWarInfo:isGameOver()then
a.infoItem1:setData({type=0})
a.infoItem2:setData({type=0})
return
end
local b=a.proxy:getEnemyAttackInfo()
if b["listData"][1]then
a.infoItem1:setData(b)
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
local c,d,e=SuperMapTimeUtil:getcountDown()
if c==g.superMapBrawlConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
a.Label_schedule:setText(lang("ui_4325"))
else
if a.curFreeReviveNum==a.userSelfInfo.FreeReviveNum then return end
local f=a.configData["free_life"]-a.userSelfInfo.FreeReviveNum
a.Label_schedule:setText(string.format("%s/%s",f,a.configData["free_life"]))
a.curFreeReviveNum=a.userSelfInfo.FreeReviveNum
end
end
_B(_M,"initSmallMap",5320,"regMapSca",6077)
function onStateChange(a,b)
local c=b.data.uid
local d=b.data.oldSt
local e=b.data.newSt
if e==g.superMapBrawlConst.EGuildWarUserState.GWUS_GAME_OVER then
a.Image_dingwei:setVisible(false)
end
end
_B(_M,"onUserPosChange",588)
function changePosNode(a)
local b=g.mainData.superMapBrawlMapData:getUserData()
local c=g.mainData.superMapBrawlMapData:getItemsData()
local d=b.userSelfInfo
local e=d.BaseUserWarInfo.State
local f=d.BaseUserWarInfo.BaseMarch.CurrentBuildId
local h=d.BaseUserWarInfo.BaseMarch.TargetBuildId
a.Image_dingwei:setVisible(false)
if e==g.superMapBrawlConst.EGuildWarUserState.GWUS_GAME_OVER then
return
end
if e==g.superMapBrawlConst.EGuildWarUserState.GWUS_MARCH then
local i=c:getItemTableByBuildId(h)
local j=a.mapInstance:getMap():getTilePos(i.coorId)
local k=ccp(j.x/a.scaFactor,j.y/a.scaFactor)
a.Image_dingwei:setPosition(k)
a.Image_dingwei:setVisible(true)
elseif e==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK then
local l=c:getItemTableByBuildId(f)
local m=a.mapInstance:getMap():getTilePos(l.coorId)
local n=ccp(m.x/a.scaFactor,m.y/a.scaFactor)
a.Image_dingwei:setPosition(n)
a.Image_dingwei:setVisible(true)
end
end
_B(_M,"dealPosVec",7276,"addTiledMapCamera",1784,"openZhankuang",928,"moveHide",4652,"playEffect",8116,"refreshEffect",6690) end)
_R("game/modules/superMapBrawl/mapView/maps/SuperMapTiledMap",function(...) module(...,_SU"tiledMap.TiledMap",_PS)
SuperMapUtil=_RM"superMapBrawl.mapView.mapUtil.SuperMapUtil"
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
SuperMapProxy=_RM"superMapBrawl.SuperMapProxy"
SuperMapItemFactory=_RM("superMapBrawl.mapView.mapItems.factory.SuperMapItemFactory"):ins()
RouteFinder=_RM"superMapBrawl.mapView.mapComponent.RouteFinder"
SuperMapTileColorCpt=_RM"superMapBrawl.mapView.mapComponent.SuperMapTileColorCpt"
SuperMapBuilderEffectCpt=_RM"superMapBrawl.mapView.mapComponent.SuperMapBuilderEffectCpt"
SuperMapItemInfoCpt=_RM"superMapBrawl.mapView.mapComponent.SuperMapItemInfoCpt"
_B(_M,"ctor",3174,"_addNoter",5549,"_removeNoter",4613,"initMapTiles",7190,"setBrightTileInfo",3424,"_addConfigItem",6764,"createAndAddNewItemToMap",1264,"setItemLocalZOrder",103,"checkIsInterFace",5235)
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
local k=g.mainData.superMapBrawlMapData.userData
local l=k.userSelfInfo.BaseUserInfo.GuildId
local m,n=a:getPath(d,e,nil,l)
if(not m)then
Logger.showTrace(string.format("起始地块:(%s,%s)->目标地块:(%s,%s)没有通路 ******实际地块:(%s,%s)",d.x,d.y,e.x,e.y,j.x,j.y))
end
a:onInterface(f,m)
end
_B(_M,"onInterface",5342,"_dealPnFunc",3968,"isBlokingExit",250,"getAdaptMapBound",7966,"initBuilderInfoCpt",6199,"initBuilderEffectCpt",6198,"onMapScaling",3960,"initTileColorCpt",5701)
function initUserMarch(a)
local b=g.mainData.superMapBrawlMapData.userData:getMarchUsersData()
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
local f=g.mainData.superMapBrawlMapData.builderData
local h=f:getItemTableByBuildId(c.CurrentBuildId).coor
local i=f:getItemTableByBuildId(c.TargetBuildId).coor
local j=c.MarchStartTime
local k=c.MarchEndTime-j
local l=g.timeManager:getServerTime()
local m=c.MarchNeedSec-(l-j)
local n=g.mainData.superMapBrawlMapData.userData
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
local v=RouteFinder:new(u)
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
_R("game/modules/superMapBrawl/mapView/panels/SuperMapClickBuildingInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapClickBuildingInfoCell=_RM"superMapBrawl.mapView.cells.SuperMapClickBuildingInfoCell"
SuperMapBrawlClickBuildingInfoCell=_RM"superMapBrawl.mapView.cells.SuperMapBrawlClickBuildingInfoCell"
SuperMapClickBuildingBattleCell=_RM"superMapBrawl.mapView.cells.SuperMapClickBuildingBattleCell"
SuperMapMapProxy=_RM"superMapBrawl.mapView.mapProxy.SuperMapMapProxy"
SuperMapTimeUtil=_RM"superMapBrawl.enterView.SuperMapTimeUtil"
function ctor(a,b,c)
super.ctor(a)
a._proxy=SuperMapMapProxy:ins()
a:initData(c)
a:initLayout()
a:addNoter()
a:setOutSideClose(true)
sendNotification(g.superMapBrawlConst.CC_HIDE_MAP_ITEMS,false)
end
function getName(a)return g.panelNameConst.superMapBrawlClickBuildingInfoPanel end
function addNoter(a)
regNotification(g.superMapBrawlConst.CC_PUSH_BUILD_GUILD_CHANGE,a.refreshAllQuene,a)
regNotification(g.superMapBrawlConst.CC_PUSH_USER_STATE_CHANGE,a.refreshAllQuene,a)
regNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_BEGIN,a.refreshAllQuene,a)
regNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_END,a.refreshAllQuene,a)
regNotification(g.superMapBrawlConst.CC_PUSH_ENTER_MAP,a.refreshAllQuene,a)
regNotification(g.superMapBrawlConst.CC_NOTE_GOTO_BATTLE_LIST,a.gotoBattleList,a)
end
function removeNoter(a)
if hasNotification(g.superMapBrawlConst.CC_PUSH_BUILD_GUILD_CHANGE,a)then
removeNotification(g.superMapBrawlConst.CC_PUSH_BUILD_GUILD_CHANGE,a)
end
if hasNotification(g.superMapBrawlConst.CC_PUSH_USER_STATE_CHANGE,a)then
removeNotification(g.superMapBrawlConst.CC_PUSH_USER_STATE_CHANGE,a)
end
if hasNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)then
removeNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)
end
if hasNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_END,a)then
removeNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_END,a)
end
if hasNotification(g.superMapBrawlConst.CC_PUSH_ENTER_MAP,a)then
removeNotification(g.superMapBrawlConst.CC_PUSH_ENTER_MAP,a)
end
if hasNotification(g.superMapBrawlConst.CC_NOTE_GOTO_BATTLE_LIST,a)then
removeNotification(g.superMapBrawlConst.CC_NOTE_GOTO_BATTLE_LIST,a)
end
end
function initData(a,b)
local c=b.data
a.tabIndex=b.tabId or 2
a.userData=g.mainData.superMapBrawlMapData.userData
a.tileObjectDto=c.tileObjectDto
a.itemData=c.itemData
a.isConnect=c.isConnect
a.baseUserWarInfo=a._proxy.userData:getSelfBaseUserWarInfo()
a.configReader=g.databaseManager.clanContendReader:getRowById(1)
end
_B(_M,"initLayout",8214,"tabsHandler",7348,"initList",4833,"_battleCellBenefitCreater",4091)
function _cellBenefitCreater(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("SuperMapClickBuildingInfoCell")
if b~=nil then
return b
end
local c=SuperMapTimeUtil:getcountDown()
if c==g.superMapBrawlConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
b=SuperMapBrawlClickBuildingInfoCell:new()
b:setCellType("SuperMapBrawlClickBuildingInfoCell")
else
b=SuperMapClickBuildingInfoCell:new()
b:setCellType("SuperMapClickBuildingInfoCell")
end
return b
end
_B(_M,"gotoBattleList",1692,"refreshAllQuene",614)
function dispose(a)
a.tabButtons:dispose()
a._listViewAdapter:dispose()
sendNotification(g.superMapBrawlConst.CC_HIDE_MAP_ITEMS,true)
a:removeNoter()
super.dispose(a)
end end)
_R("game/modules/superMapBrawl/mapView/panels/SuperMapClickBuildingPanel_2",function()return function(...)
module(...,seeall("ui.BasePanel"),package.seeall)SuperMapTimeUtil=require("game.modules.superMapBrawl.enterView.SuperMapTimeUtil")
LessTimeLabelAdapter=require("ui.LessTimeLabelAdapter")SuperMapMapProxy=require("game.modules.superMapBrawl.mapView.mapProxy.SuperMapMapProxy")
ListViewWithBaseCellAdapter=require("ui.ListViewWithBaseCellAdapter")SuperMapClickBuildingCell1_2=require("game.modules.superMapBrawl.mapView.cells.SuperMapClickBuildingCell1_2")
SuperMapClickBuildingCell2_2=require("game.modules.superMapBrawl.mapView.cells.SuperMapClickBuildingCell2_2")
SuperMapBrawlClickBuildingCell2_2=require("game.modules.superMapBrawl.mapView.cells.SuperMapBrawlClickBuildingCell2_2")
function ctor(self,options,data)super.ctor(self,options,data)self._proxy=SuperMapMapProxy:ins()self:initData(data)
self:initLayout()self:addNoter()self:setOutSideClose(true,true,true)sendNotification(g.superMapBrawlConst.CC_HIDE_MAP_ITEMS,false)
end function addNoter(self)regNotification(g.superMapBrawlConst.CC_PUSH_BUILD_GUILD_CHANGE,self.refreshAllQuene,self)
regNotification(g.superMapBrawlConst.CC_PUSH_USER_STATE_CHANGE,self.refreshAllQuene,self)regNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_BEGIN,self.battleBegin,self)
regNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_END,self.refreshAllQuene,self)regNotification(g.superMapBrawlConst.CC_PUSH_ENTER_MAP,self.refreshAllQuene,self)
regNotification(g.superMapBrawlConst.CC_PUSH_USER_POS_CHANGE,self.setButtonState,self)regNotification(g.superMapBrawlConst.CC_PUSH_BUILD_HP_CHANGE,self.updateBlood,self)
regNotification(g.superMapBrawlConst.CC_NOTE_GOTO_BATTLE_LIST,self.gotoBattleList,self)end
function removeNoter(self)if hasNotification(g.superMapBrawlConst.CC_PUSH_BUILD_GUILD_CHANGE,self)then
removeNotification(g.superMapBrawlConst.CC_PUSH_BUILD_GUILD_CHANGE,self)end if hasNotification(g.superMapBrawlConst.CC_PUSH_USER_STATE_CHANGE,self)then
removeNotification(g.superMapBrawlConst.CC_PUSH_USER_STATE_CHANGE,self)end if hasNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_BEGIN,self)then
removeNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_BEGIN,self)end if hasNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_END,self)then
removeNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_END,self)end if hasNotification(g.superMapBrawlConst.CC_PUSH_ENTER_MAP,self)then
removeNotification(g.superMapBrawlConst.CC_PUSH_ENTER_MAP,self)end if hasNotification(g.superMapBrawlConst.CC_PUSH_USER_POS_CHANGE,self)then
removeNotification(g.superMapBrawlConst.CC_PUSH_USER_POS_CHANGE,self)end if hasNotification(g.superMapBrawlConst.CC_PUSH_BUILD_HP_CHANGE,self)then
removeNotification(g.superMapBrawlConst.CC_PUSH_BUILD_HP_CHANGE,self)end if hasNotification(g.superMapBrawlConst.CC_NOTE_GOTO_BATTLE_LIST,self)then
removeNotification(g.superMapBrawlConst.CC_NOTE_GOTO_BATTLE_LIST,self)end end
function getName(self)return g.panelNameConst.superMapBrawlClickBuildingPanel_2 end
function initData(self,data)self.data=data self.userData=g.mainData.superMapBrawlMapData.userData self.selfInfo=self.userData:getSelfInfo()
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
local isFight,BeginTime=self._proxy:getSelfIsFight()if self.baseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK and not isFight then
local cb=function(ret)if ret.MarchNeedSec and ret.MarchNeedSec~=0 then self.Label_time:setText(g.timeUtil:getTimeString(ret.MarchNeedSec))
end end self._proxy:sendGetMarchTime(targetBuildId,cb)end end end
function updateTime(self)local targetBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId
local currentBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId if targetBuildId==self.itemData.BuildId and self.baseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_MARCH then
local nowTime=g.timeManager:getServerTime()local residue_time=self.baseUserWarInfo.BaseMarch:getMarchResidue()
self:addTime(residue_time)elseif currentBuildId==self.itemData.BuildId and self.baseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK then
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
function fightList(self)self.fight_listViewAdapter=ListViewWithBaseCellAdapter:new()self.fight_listViewAdapter:regUI(self.ListView_fight,nil,124,0,1,366,0)
self.fight_listViewAdapter:regCellCreater(self.fightListCellBenefitCreater,self)end
function attackListCellBenefitCreater(self)local cell=self.attack_listViewAdapter:getCellByCellTypeFromPool("attackList")
if cell~=nil then return cell end local curPhase=SuperMapTimeUtil:getcountDown()if curPhase==g.superMapBrawlConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
cell=SuperMapBrawlClickBuildingCell2_2:new()cell:setCellType("SuperMapBrawlClickBuildingInfoCell_attackList")
else cell=SuperMapClickBuildingCell2_2:new()cell:setCellType("SuperMapClickBuildingInfoCell_attackList")
end return cell end function defenseListCellBenefitCreater(self)local cell=self.defense_listViewAdapter:getCellByCellTypeFromPool("defenseList")
if cell~=nil then return cell end local curPhase=SuperMapTimeUtil:getcountDown()if curPhase==g.superMapBrawlConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
cell=SuperMapBrawlClickBuildingCell2_2:new()cell:setCellType("SuperMapBrawlClickBuildingInfoCell_defenseList")
else cell=SuperMapClickBuildingCell2_2:new()cell:setCellType("SuperMapClickBuildingInfoCell_defenseList")
end return cell end function fightListCellBenefitCreater(self)local cell=self.fight_listViewAdapter:getCellByCellTypeFromPool("fightList")
if cell~=nil then return cell end cell=SuperMapClickBuildingCell1_2:new()cell:setCellType("fightList")
return cell end function gotoBattleList(self,noter)local data=self.data self:close()g.moduleManager.open(g.panelNameConst.superMapBrawlClickBuildingInfoPanel,{data=data,tabId=3})
end function createTabEvent(self)local tab={}tab["Panel_attack"]=function(...)local data=self.data self:close()
g.moduleManager.open(g.panelNameConst.superMapBrawlClickBuildingInfoPanel,{data=data,tabId=1})end tab["Panel_defense"]=function(...)
local data=self.data self:close()g.moduleManager.open(g.panelNameConst.superMapBrawlClickBuildingInfoPanel,{data=data,tabId=2})
end tab["Panel_fight"]=function(...)local data=self.data self:close()g.moduleManager.open(g.panelNameConst.superMapBrawlClickBuildingInfoPanel,{data=data,tabId=3})
end tab["Button_xingjun"]=function(...)if self.isConnect==0 then g.alertSuspend:showAlert(lang("translate_3662"))
return end local isFight=self._proxy:getSelfIsFight()local targetBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId
if self.baseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_MARCH then if targetBuildId==self.itemData.BuildId then
g.alertSuspend:showAlert(lang("translate_3662"))return end end if not(self.baseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK and not isFight)then
g.alertSuspend:showAlert(lang("translate_3662"))return end local cnFun=function()self:updateTime()end
self._proxy:sendMarch(self.itemData.BuildId,cnFun)end tab["Panel_touch"]=function(...)self._proxy:setAutoBattle(not self._proxy.isAutoBattle)
self:setSelectBtnState()end tab["Button_jiasu"]=function(...)if self.baseUserWarInfo.BaseMarch:isLimitMarch()then
local configReader=g.databaseManager.clanContendReader:getRowById(2)local text=string.format(lang("translate_3663"),configReader.minTime_walk)
g.alertSuspend:showAlert(text)return end if not self.baseUserWarInfo.BaseMarch:isMarchCD()then local configReader=g.databaseManager.clanContendReader:getRowById(2)
local text=string.format(lang("translate_3664"),configReader.gold_walk)local confirmCallback=function()if self.baseUserWarInfo.BaseMarch:isLimitMarch()then
local configReader=g.databaseManager.clanContendReader:getRowById(2)local text=string.format(lang("translate_3663"),configReader.minTime_walk)
g.alertSuspend:showAlert(text)return end if not self:checkGoldNumFull(configReader.gold_walk)then return
end g.util:shader(self.Button_jiasu,1,true)local cbFun=function()g.mainData.userdata:delGoldRecharge(configReader.gold_walk)
self:updateTime()g.alertSuspend:showAlert(lang("translate_3665"))AudioEngine.playEffectByID(787)end self._proxy:sendMarchSpeedUp(cbFun)
end local cancleCallback=function()end local timeDes=lang("ui_4218")local time=self.baseUserWarInfo.BaseMarch:getMarchResidue()
g.alertManager:showTimeAlerTips("functionKey_superMap_marchAcc_timeTips",text,confirmCallback,cancleCallback,timeDes,time)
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
for i,data in ipairs(self.attQuene)do local userOtherInfo=data.user if userOtherInfo then if guildId~=userOtherInfo.BaseUserInfo.GuildId and userOtherInfo.BaseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK then
return false end end end return true end
function setButtonState(self)self.Button_xingjun:setVisible(false)self.Button_jiasu:setVisible(false)self.Button_attack:setVisible(false)
self.Button_cd:setVisible(false)self.Image_tipsBg:setVisible(false)local curBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId
local targetBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId if self.isConnect==0 then
self.Image_tipsBg:setVisible(true)self.Button_xingjun:setVisible(true)g.util:shader(self.Button_xingjun,1,true)
else local isFight=self._proxy:getSelfIsFight()if self.baseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_MARCH then
if targetBuildId==self.itemData.BuildId then if not self.baseUserWarInfo.BaseMarch:isMarchCD()and not self.baseUserWarInfo.BaseMarch:isLimitMarch()then
self.Button_jiasu:setVisible(true)self.Button_jiasu:setTouchEnabled(true)g.util:shader(self.Button_jiasu,0,true)
else self.Button_jiasu:setVisible(true)g.util:shader(self.Button_jiasu,1,true)end else self.Button_xingjun:setVisible(true)
g.util:shader(self.Button_xingjun,1,true)end elseif curBuildId==self.itemData.BuildId then local selfGuild=self.userData.userSelfInfo.BaseUserInfo.GuildId
if selfGuild~=self.itemData.GuildId then if not self.itemData:isOccupied()then if not self._proxy:getAutoCombat()and not isFight and self:isSameGuildForAttackQuene(selfGuild)and self.baseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK then
self.Button_attack:setVisible(true)self.Button_attack:setTouchEnabled(true)g.util:shader(self.Button_attack,0,true)
else self.Button_attack:setVisible(true)g.util:shader(self.Button_attack,1,true)end else local buildid=self.itemData.BuildId
local guildId=self.itemData.GuildId local isEmpty=self.userData:isEmptyForDefendQuene(buildid,guildId)if isEmpty and not isFight and not self._proxy:getAutoCombat()then
self.Button_attack:setVisible(true)self.Button_attack:setTouchEnabled(true)g.util:shader(self.Button_attack,0,true)
else self.Button_attack:setVisible(true)g.util:shader(self.Button_attack,1,true)end end else self.Button_attack:setVisible(true)
g.util:shader(self.Button_attack,1,true)end else if self.baseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK and not isFight then
self.Button_xingjun:setVisible(true)self.Button_xingjun:setTouchEnabled(true)g.util:shader(self.Button_xingjun,0,true)
else self.Button_xingjun:setVisible(true)g.util:shader(self.Button_xingjun,1,true)end end end local phase,startTime,countTime=SuperMapTimeUtil:getcountDown()
if phase==g.superMapBrawlConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then self.Button_attack:setVisible(false)
end end function setSelectBtnState(self)if self._proxy.isAutoBattle then self.Image_open:setVisible(true)
else self.Image_open:setVisible(false)end end
function dispose(self)self:removeNoter()self.attack_listViewAdapter:dispose()self.defense_listViewAdapter:dispose()
self.fight_listViewAdapter:dispose()sendNotification(g.superMapBrawlConst.CC_HIDE_MAP_ITEMS,true)self._proxy=nil
self:removeTime()super.dispose(self)end
end end,true)
_R("game/modules/superMapBrawl/mapView/panels/SuperMapEnemyAttackPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapEnemyAttackCell=_RM"superMapBrawl.mapView.cells.SuperMapEnemyAttackCell"
_B(_M,"dispose",1271,"ctor",4957,"initLayout",3438,"initList",4836,"_cellBenefitCreater",4093)
function getName(a)return g.panelNameConst.superMapBrawlEnemyAttackPanel end end)
_R("game/modules/superMapBrawl/mapView/panels/SuperMapFightReportPersonPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapMapProxy=_RM"superMapBrawl.mapView.mapProxy.SuperMapMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapFightReportPersonCell=_RM"superMapBrawl.mapView.cells.SuperMapFightReportPersonCell"
_B(_M,"dispose",1271,"ctor",5679,"initListData",6537,"initLayout",5354,"initlist",4834,"cellBenefitCreater",4094,"resetData",931,"createTabEvent",533,"createTabSound",533)
function getName(a)return g.panelNameConst.superMapBrawlFightReportPersonPanel end end)
_R("game/modules/superMapBrawl/mapView/panels/SuperMapFightReportTeamPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapMapProxy=_RM"superMapBrawl.mapView.mapProxy.SuperMapMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapTimeUtil=_RM"superMapBrawl.enterView.SuperMapTimeUtil"
SuperMapFightReportTeamCell=_RM"superMapBrawl.mapView.cells.SuperMapFightReportTeamCell"
_B(_M,"dispose",1271,"ctor",6510,"initLayout",5358,"initlist",4835,"cellBenefitCreater",4095,"resetList",1800,"resetData",6947,"getUserKillNum",5283,"userExListSort",6214,"createTabEvent",533,"createTabSound",37)
function getName(a)return g.panelNameConst.superMapBrawlFightReportTeamPanel end end)
_R("game/modules/superMapBrawl/mapView/panels/SuperMapGameOverPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapBrawlConst=_RC"SuperMapBrawlConst"
SuperMapTimeUtil=_RM"superMapBrawl.enterView.SuperMapTimeUtil"
SuperMapMapProxy=_RM"superMapBrawl.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"ctor",5183,"initLayput",5993)
function setData(a)
a.guildsData=g.mainData.superMapBrawlMapData.guildsData
a.userData=g.mainData.superMapBrawlMapData.userData
a.userSelfInfo=a.userData:getSelfInfo()
a.guildInfo=a.guildsData:getGuildInfoById(a.userSelfInfo.BaseUserInfo.GuildId)
a.Label_name:setText(a.guildInfo.GuildName)
a.Label_juntuan_rank:setText(a.data.GuildRank)
a.Label_city_num:setText(a.data.GuildPoints)
a.Label_geren_num:setText(a.data.PvPKillNum)
if a.userData.userSelfInfo.BaseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_GAME_OVER then
a.Label_des:setVisible(true)
else
a.Label_des:setVisible(false)
end
end
function createTabEvent(a)
local b={}
b["Button_paihang"]=function(...)g.moduleManager.open(g.panelNameConst.superMapBrawlRankPanel)end
b["Button_back"]=function(...)
local b=SuperMapTimeUtil:getcountDown()
if b==SuperMapBrawlConst.COMPETITION_PHASE.PREPARATION_PHASE then
a:backScene()
else
a:close()
end
end
return b
end
_B(_M,"backScene",2066,"createTabSound",3369)
function getName(a)return g.panelNameConst.superMapBrawlGameOverPanel end
_B(_M,"dispose",959) end)
