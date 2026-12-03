local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/fodderBattle/SuperMapNetwork",function(...) module(...,seeall("lib.Class"),_PS)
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
_B(_M,"ins",951,"ctor",3972,"connect",6484)
function onBodyData(a,b,c)
local d=b
local e,f=string.byte(c,6,7);
if e~=0 then
d=GameUtil:unzipData(b)
end
d=amf3 .decode(d)
local h={}
if f~=0 then
for i=1,#d.ret do
if(type(d.ret[i])=="table")then
h[i]=d.ret[i]
else
h[i]=amf3 .decode(d.ret[i])
end
end
else
h[1]=d
end
if(d.token~=nil)then
a.mToken=d.token
end
if(#h==0)then
Logger.showFatal("onBodyData rets 不合法")
end
for j=1,#h do
Logger.showTrace("this is ret:")
local k=h[j]
if g.isDebug then
end
if k.err~="ping"then
a._timestamp_last_send=nil
local l=k.callback.callbackName
local m=a.mContext[l]
if k.err=="ok"and m~=nil then
if g.isQASimulation then
table.insert(a.log_print,{callbackName=k})
end
local n=m[1]
local o=m[2]
if m and m[3]==nil then
a.mContext[l]=nil
a._timestamp_map[l]=nil
if g.isDebug then print("server =======SuperMapNetwork=========> clint",l)end
end
n(k.ret,o)
g.loadingManager:hideDataLoading(l)
print("Loading+=========2",l)
else
print(string.format("callbackName:%s, err:%s",l,k.err))
if(k.err~="ok")then
g.loadingManager:hideDataLoading(l)
local p=string.format("SuperMapNetwork==callbackName: %s\nhost:%s\npid:%s\ntoken:%s\nerr: %s",l,a.host,g.pid,a.mToken,k.err)
CCMessageBox(p,lang("translate_1295")..k.err)
if m and m[3]==nil then
a.mContext[l]=nil
a._timestamp_map[l]=nil
end
end
end
end
end
end
function onClosed(a)
sendNotification(g.superMapFodderConst.CC_NOTE_NETWORKCLOSED)
a.mConn=nil
a._timestamp_map={}
a._timestamp_last_send=nil
if a.mContext[kETClosedEvent]~=nil then
local b=a.mContext[kETClosedEvent]
b[1]()
end
end
_B(_M,"sendMsg",8022,"close",2953,"regPushCallback",4961,"removePushCallback",4217) end)
_R("game/modules/fodderBattle/SuperMapProxy",function(...) module(...,_SC"BaseProxy",_PS)
SuperMapFodderConst=_RC"SuperMapFodderConst"
SuperMapTimeUtil=_RM"fodderBattle.enterView.SuperMapTimeUtil"
SuperMapRankItemDto=_RM"fodderBattle.mapView.mapDto.SuperMapRankItemDto"
_ins=nil
_B(_M,"ins",951,"ctor",5690,"toString",5)
function essentialData(a)
return{g.mainData.fodderBattleData,g.mainData.superMapFodderTaskData}
end
_B(_M,"parseData",2)
function getTeamRankListData(a,b,c)
local d=SuperMapTimeUtil:getCurPhases()[4]
local e=SuperMapTimeUtil:getcountDown()
local f=d
if e==SuperMapFodderConst.COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE and SuperMapTimeUtil:getIsMonthly(f)then
f=f-1
end
if e==SuperMapFodderConst.COMPETITION_PHASE.PREPARATION_PHASE and not SuperMapTimeUtil:getIsMonthly(f)then
f=f-1
end
g.network:sendMsg("crossGuildWar.getGuildRankList",function(c)a:upDataSuccessed(c,b)end,{f})
end
_B(_M,"getPersonRankListData",3732,"getSourceRankListData",3732)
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
if b["self_rank"]>=100 then
a.guildsData=g.mainData.superMapMapFodderData.guildsData
a.userData=g.mainData.superMapMapFodderData.userData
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
local d=SuperMapTimeUtil:getCurPhases().phases
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_RECVTASKREWARD_FODDER,function(d)
a:onRecvTaskReward(d,b,c)
end,{d,b})
end
function onRecvTaskReward(a,b,c,d)
if b=="ok"then
a:getTaskDataByTaskId(c)[2]=g.timeManager:getServerTime()
d()
sendNotification(g.superMapFodderConst.CC_NOTE_MAP_TASK_RP)
g.mainData.superMapFodderTaskData:updateRedState()
end
end
function recvAllTaskReward(a,b,c)
local d=SuperMapTimeUtil:getCurPhases().phases
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_RECVTASKREWARD_ALL_FODDER,function(d)
a:onRecvAllTaskReward(d,b,c)
end,{d})
end
function onRecvAllTaskReward(a,b,c,d)
if b=="ok"then
for e,f in pairs(c)do
a:getTaskDataByTaskId(f)[2]=g.timeManager:getServerTime()
end
d()
sendNotification(g.superMapFodderConst.CC_NOTE_MAP_TASK_RP)
g.mainData.superMapFodderTaskData:updateRedState()
end
end
function getTaskDataByTaskId(a,b)
return g.mainData.superMapFodderTaskData:getTaskDataByTaskId(b)
end
function getTaskListByTargetType(a,b)
if a._taskDatas[b]then
return a._taskDatas[b]
end
a._taskDatas[b]={}
local c=g.databaseManager.superMapFodderTaskReader:getIdsByConditionStr(string.format('target_type = "%d"',b))
for d,e in pairs(c)do
local f=g.databaseManager.superMapFodderTaskReader:getRowById(e)
table.insert(a._taskDatas[b],f)
end
return a._taskDatas[b]
end end)
_R("game/modules/fodderBattle/SuperMapScene",function(...) module(...,_SU"BaseScene",_PS)
QuickWindow=_RM"quicken.QuickWindow"
SuperMapTimeUtil=_RM"fodderBattle.enterView.SuperMapTimeUtil"
SuperMapFodderConst=_RC"SuperMapFodderConst"
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
MapDataDto=_RU"tiledMap.mapDto.MapDataDto"
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
SuperMapSmallMapView=_RM"fodderBattle.mapView.maps.SuperMapSmallMapView"
SuperMapTiledMap=_RM"fodderBattle.mapView.maps.SuperMapTiledMap"
TiledMapCamera=_RU"tiledMap.TiledMapCamera"
SuperMapBtnsItem=_RM"fodderBattle.mapView.mapComponent.SuperMapBtnsItem"
SuperMapPriceItem=_RM"fodderBattle.mapView.mapComponent.SuperMapPriceItem"
SuperMapReviveItem=_RM"fodderBattle.mapView.mapComponent.SuperMapReviveItem"
SuperMapChatItem=_RM"fodderBattle.mapView.mapComponent.SuperMapChatItem"
SuperMapTimeItem=_RM"fodderBattle.mapView.mapComponent.SuperMapTimeItem"
SuperMapVictoryTipsItem=_RM"fodderBattle.mapView.mapComponent.SuperMapVictoryTipsItem"
SuperMapRangeMapEnemyCpt=_RM"fodderBattle.mapView.mapComponent.SuperMapRangeMapEnemyCpt"
SuperMapClickTiledCpt=_RM"fodderBattle.mapView.mapComponent.SuperMapClickTiledCpt"
SuperMapTilePickUpCpt=_RM"fodderBattle.mapView.mapComponent.SuperMapTilePickUpCpt"
SuperMapTileBranchCpt=_RM"fodderBattle.mapView.mapComponent.SuperMapTileBranchCpt"
SuperMapMainMessageItem=_RM"fodderBattle.mapView.mapComponent.SuperMapMainMessageItem"
SuperMapChallengeTipsItem=_RM"fodderBattle.mapView.mapComponent.SuperMapChallengeTipsItem"
FodderEntitySystem=_RM"fodderBattle.mapView.mapComponent.fodderRoute.FodderEntitySystem"
function dispose(a)
a:_removeNoter()
a._proxy.network:close()
if a.tilePickUpCpt then
a.tilePickUpCpt:dispose()
end
if a.tileBranchCpt then
a.tileBranchCpt:dispose()
end
if a.sMap then
a.sMap:dispose()
end
if a.smView then
a.smView:dispose()
end
if a.priceItem then
a.priceItem:dispose()
end
if a.btnsItem then
a.btnsItem:dispose()
end
if a.timeItem then
a.timeItem:dispose()
end
if a.reviveItem then
a.reviveItem:dispose()
end
if a.chatItem then
a.chatItem:dispose()
end
if a.victoryTipsItem then
a.victoryTipsItem:dispose()
end
if a.superMapChallengeTipsItem then
a.superMapChallengeTipsItem:dispose()
end
if a.superMapMainMessageItem then
a.superMapMainMessageItem:dispose()
end
if a.fodderSystem then
a.fodderSystem:dispose()
a.fodderSystem=nil
end
a:removePhaseTime()
a:removeResCache()
a:stopBgMusic()
a:timeScaleRefresh()
super.dispose(a)
end
_B(_M,"timeScaleClose",4234,"timeScaleRefresh",7126)
function backScene(a)a:timeScaleClose()super.backScene(a)end
function ctor(a)
super.ctor(a)
a:timeScaleClose()
a.isWarnEnd=true
a._proxy=SuperMapMapProxy:ins()
a:addResCache()
a:initTestData()
a:initLayout()
a:_addNoter()
local b=function(b,c)
if b["ret"]=="ok"then
local d=function(b)
a:initScene()
a:sceneReady()
end
g.mainData.superMapMapFodderData:setLoginRet(b)
a._proxy:sendEnterMap(d,b)
elseif b["ret"]=="end"then
local e=function()
g.moduleManager.backScene()
end
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_4664"),lang("friend_18"),e)
a:sceneReady()
else
local f=function()
g.moduleManager.backScene()
end
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_4562"),lang("friend_18"),f)
a:sceneReady()
end
end
a._proxy:loginSuperMap(b)
end
function regPushAllData(a)
a.builderData=g.mainData.superMapMapFodderData.builderData
a.userData=g.mainData.superMapMapFodderData.userData
a.guildsData=g.mainData.superMapMapFodderData.guildsData
a._proxy.builderData=g.mainData.superMapMapFodderData.builderData
a._proxy.userData=g.mainData.superMapMapFodderData.userData
a._proxy.guildsData=g.mainData.superMapMapFodderData.guildsData
end
function addResCache(a)
g.assetManager:addSpriteFrame(string.format("%s%s",g.resPathConst.superMapFodderBuildPath,"tileBuildFodder"))
g.assetManager:loadRes("clanContend/clanContend_warn_shanping")
g.assetManager:loadRes("clanContend/clanContend_warn_gongjiwenzi")
g.assetManager:loadRes("clanContend/clanContend_warn_fangkuanghuiju")
g.assetManager:loadRes("common/fodderBattle_cartMessage")
g.assetManager:loadRes("common/fodderBattle_win")
g.assetManager:loadRes("common/fodderBattle_enemy")
end
function removeResCache(a)
g.assetManager:removeSpriteFrame(string.format("%s%s",g.resPathConst.superMapFodderBuildPath,"tileBuildFodder"))
g.assetManager:removeRes("clanContend/clanContend_warn_shanping")
g.assetManager:removeRes("clanContend/clanContend_warn_gongjiwenzi")
g.assetManager:removeRes("clanContend/clanContend_warn_fangkuanghuiju")
g.assetManager:removeRes("common/fodderBattle_cartMessage")
g.assetManager:removeRes("common/fodderBattle_win")
g.assetManager:removeRes("common/fodderBattle_enemy")
end
function _addNoter(a)
regNotification(g.superMapFodderConst.CC_NOTE_MAP_SCALE,a.regMapSca,a)
regNotification(g.superMapFodderConst.CC_NOTI_TOUCH_MAP,a.mapTouchHandler,a)
regNotification(g.noteConst.NOTE_TOUCH_FODDER_MAP,a.mapTouchBeginHandler,a)
regNotification(g.superMapFodderConst.CC_HIDE_MAP_ITEMS,a.mapItemHideHandler,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_REVIVE_CHANGE,a.userReviveHandler,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a.userStateHandler,a)
regNotification(g.superMapFodderConst.CC_SET_LOCALIZATION,a.setLocalizationHandler,a)
regNotification(g.noteConst.NETWORK_CLOSE,a.onClosedEvent,a)
regNotification(g.superMapFodderConst.CC_NOTE_NETWORKCLOSED,a.onClosedEvent,a)
regNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_END,a.onBattleEnd,a)
regNotification(g.superMapFodderConst.CC_PUSH_BUILD_GUILD_CHANGE,a.onBuildGuildChange,a)
regNotification(g.superMapFodderConst.CC_PUSH_BATTLE_RESULT,a.onBattleResult,a)
regNotification(g.superMapFodderConst.CC_NOTI_PUSH_ALLDATA,a.regPushAllData,a)
regNotification(g.superMapFodderConst.CC_PUSH_BUILD_HP_CHANGE,a.regPushBuildListChange,a)
regNotification(g.superMapFodderConst.CC_PUSH_CAR_ACCOUNT,a.regPushUpdateGuildScore,a)
regNotification(g.superMapFodderConst.CC_NOTE_REFRESH_ENEMY_VISION,a.refreshEnemyList,a)
end
function _removeNoter(a)
if hasNotification(g.superMapFodderConst.CC_NOTE_MAP_SCALE,a)then
removeNotification(g.superMapFodderConst.CC_NOTE_MAP_SCALE,a)
end
if hasNotification(g.superMapFodderConst.CC_NOTI_TOUCH_MAP,a)then
removeNotification(g.superMapFodderConst.CC_NOTI_TOUCH_MAP,a)
end
if hasNotification(g.superMapFodderConst.CC_HIDE_MAP_ITEMS,a)then
removeNotification(g.superMapFodderConst.CC_HIDE_MAP_ITEMS,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_REVIVE_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_REVIVE_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_SET_LOCALIZATION,a)then
removeNotification(g.superMapFodderConst.CC_SET_LOCALIZATION,a)
end
if hasNotification(g.superMapFodderConst.CC_NOTE_NETWORKCLOSED,a)then
removeNotification(g.superMapFodderConst.CC_NOTE_NETWORKCLOSED,a)
end
if hasNotification(g.noteConst.NETWORK_CLOSE,a)then
removeNotification(g.noteConst.NETWORK_CLOSE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_END,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_END,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_BUILD_GUILD_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_BUILD_GUILD_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_BATTLE_RESULT,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_BATTLE_RESULT,a)
end
if hasNotification(g.superMapFodderConst.CC_NOTI_PUSH_ALLDATA,a)then
removeNotification(g.superMapFodderConst.CC_NOTI_PUSH_ALLDATA,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_BUILD_HP_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_BUILD_HP_CHANGE,a)
end
if hasNotification(g.noteConst.NOTE_TOUCH_FODDER_MAP,a)then
removeNotification(g.noteConst.NOTE_TOUCH_FODDER_MAP,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_CAR_ACCOUNT,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_CAR_ACCOUNT,a)
end
if hasNotification(g.superMapFodderConst.CC_NOTE_REFRESH_ENEMY_VISION,a)then
removeNotification(g.superMapFodderConst.CC_NOTE_REFRESH_ENEMY_VISION,a)
end
end
_B(_M,"initTestData",2)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fight_main_fb")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
a.Button_start:setVisible(false)
a.Button_juntuan:setVisible(false)
a.Button_chongsheng:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
g.util:adapterNodePosition(a.Button_shouhui,false)
g.util:adapterNodePosition2(a.Button_shouhui,false)
g.util:adapterNodePosition2(a.Panel_top,true)
local function b(b,c)
if c==TOUCH_EVENT_BEGAN then
a.sMap:setClickSwitch(true)
elseif c==TOUCH_EVENT_ENDED then
local d=function()
a.sMap:setClickSwitch(false)
end
g.uiEffectUtil:delayDoCallback(a.Panel_mengban,1,d)
elseif c==TOUCH_EVENT_MOVED then
elseif c==TOUCH_EVENT_CANCELED then
a.sMap:setClickSwitch(false)
end
end
a.Panel_click:addTouchEventListener(b)
a.lx,a.ly=a.Panel_left_adapter:getPosition()
end
function createTabEvent(a)
local b={}
b["Button_back"]=function(...)
g.moduleManager.backScene()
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
if c==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH then
g.alertSuspend:showAlert(string.format(lang("translate_3605")))
return false
end
local d=a._proxy:getSelfIsFight()
if d then
g.alertSuspend:showAlert(string.format(lang("translate_3606")))
return false
end
if c==g.superMapFodderConst.EGuildWarUserState.GWUS_GAME_OVER then
g.alertSuspend:showAlert(string.format(lang("translate_3607")))
return false
end
if c~=g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK then
return false
end
return true
end
_B(_M,"sendReborn",2851,"showMask",1595)
function moveHideItems(a)
a.isSMViewHide=not a.isSMViewHide
local b="clanContend_shouqi"
if a.isSMViewHide then
b="clanContend_shouqi2"
end
a.Button_shouhui:loadTextures(string.format("%s%s%s.png",g.resPathConst.UiSource,"clanContend/",b),"","",UI_TEX_TYPE_LOCAL)
a.btnsItem:moveHide(a.isSMViewHide)
a.smView:moveHide(a.isSMViewHide)
a.superMapMainMessageItem:moveHide(a.isSMViewHide)
local c=nil
if a.isSMViewHide then
c=function()
a.Panel_left_adapter:setVisible(false)
a.Panel_right_adapter:setVisible(false)
a.smView:refreshEffect(true)
end
g.uiEffectUtil:playMoveTo(a.Panel_left_adapter,1,10,ccp(-400,0),c)
else
a.Panel_left_adapter:setVisible(true)
a.Panel_right_adapter:setVisible(true)
g.uiEffectUtil:playMoveTo(a.Panel_left_adapter,1,10,ccp(a.lx,a.ly))
end
end
_B(_M,"mapItemHideHandler",6625)
function regPushUpdateGuildScore(a,b)a.timeItem:updatePlayerScore(b.data)end
_B(_M,"userReviveHandler",4338)
function userStateHandler(a,b)
local c=b.data
if a.userData.userSelfInfo.BaseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEAD then
local d=b.data
if d.uid==a.userData.userSelfInfo.BaseUserInfo.Uid then
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.superMapFodderBattleClickBuildingPanel)then
g.moduleManager.close(g.panelNameConst.superMapFodderBattleClickBuildingPanel)
end
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.superMapFodderBattleClickBuildingInfoPanel)then
g.moduleManager.close(g.panelNameConst.superMapFodderBattleClickBuildingInfoPanel)
end
a:showMask(true)
a.reviveItem:setData()
a.timeItem:setWatchFightStateShow()
a.superMapMainMessageItem:hideUI()
end
end
end
_B(_M,"setLocalizationHandler",2496)
function initScene(a)
local b=CCDirector:getCurrentTime()
a:addSuperMap()
local c=Logger.showInfo("创建大地图-初始化地块时间消耗-map:"..(CCDirector:getCurrentTime()-b))
a:addSuperMapSmallMapView()
a:showMask(false)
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
sendNotification(g.superMapFodderConst.CC_NOTI_PHASE_CHANGE,{oldPhase=a.curPhase,nowPhase=a.phase})
a.curPhase=a.phase
if a.curPhase==g.superMapFodderConst.COMPETITIONFB_STATE.FIGHT then
if not a.userData.userSelfInfo.BaseUserWarInfo:isGameOver()and a.userData.userSelfInfo.BaseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_WATCH then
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
if a.curPhase==g.superMapFodderConst.COMPETITIONFB_STATE.SPECTATE then
a.Button_juntuan:setVisible(true)
a.Button_shouhui:setVisible(true)
a:showMask(true)
elseif a.curPhase==g.superMapFodderConst.COMPETITIONFB_STATE.FIGHT then
a.Button_juntuan:setVisible(true)
a.Button_shouhui:setVisible(true)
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
a.btnsItem=SuperMapBtnsItem:new()
a.priceItem=SuperMapPriceItem:new()
a.reviveItem=SuperMapReviveItem:new(b)
a.chatItem=SuperMapChatItem:new()
a.timeItem=SuperMapTimeItem:new()
a.victoryTipsItem=SuperMapVictoryTipsItem:new()
a.superMapChallengeTipsItem=SuperMapChallengeTipsItem:new()
local c={
mapScene=a
}
a.superMapMainMessageItem=SuperMapMainMessageItem:new(c)
a:addWidget(a.superMapMainMessageItem)
a:addWidget(a.reviveItem)
a:addWidget(a.timeItem)
a:addWidget(a.priceItem)
a:addWidget(a.victoryTipsItem)
a:addWidget(a.superMapChallengeTipsItem)
a.Panel_left_adapter:addChild(a.chatItem)
a.Panel_right_adapter:addChild(a.btnsItem)
a:initClickTiledCpt()
a:initTilePickUpCpt()
a:initTileBranchCpt()
a:initEnemyListCpt()
g.util:adapterNodePosition(a.Panel_right_adapter,false)
g.util:adapterNodePosition2(a.priceItem,false)
g.util:adapterNodePosition(a.timeItem,true)
g.util:adapterNodePosition(a.priceItem,true)
g.util:adapterNodePosition(a.btnsItem,true)
g.util:adapterNodePosition(a.chatItem,false)
g.util:adapterNodePosition(a.superMapMainMessageItem,false)
end
function addSuperMap(a)
local b=
MapDataDto:new(
{
mapType=g.tiledMapConst.HEXAGONAL_MAP,
filePath=string.format("%s%s.tmx",g.resPathConst.superMapPath,"peach"),
mapInitPos=ccp(0,0),
mapId=1,
buildPath=string.format("%s%s",g.resPathConst.superMapFodderBuildPath,"tileBuildFodder")
}
)
local c=CCDirector:getCurrentTime()
a.sMap=SuperMapTiledMap:new()
local d=a:getTouchPriority()or-2
a.sMap:regMapData(b,a.Panel_map,g.superMapFodderConst.CC_NOTI_TOUCH_MAP,d,a)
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
function initFodderEntitySystem(a)
local b={
mapIns=a.sMap,
mapScene=a
}
a.fodderSystem=FodderEntitySystem:new(b)
a:addChild(a.fodderSystem)
end
_B(_M,"addSuperMapSmallMapView",6945)
function regMapSca(a,b)
a:hideClickTiledCpt()
a:hideTileBranchCpt()
a.sMap.userSystem._marchRouteManager:removePreviewRoute(a.userData.userSelfInfo.BaseUserInfo.Uid,true)
end
function mapTouchHandler(a,b)
local c,d,e=SuperMapTimeUtil:getcountDown()
local f=g.mainData.superMapMapFodderData:getUserData()
local h=f:getSelfBaseUserWarInfo()
local i=h.State
if i==g.superMapFodderConst.EGuildWarUserState.GWUS_WATCH or i==g.superMapFodderConst.EGuildWarUserState.GWUS_DEAD or i==g.superMapFodderConst.EGuildWarUserState.GWUS_GAME_OVER then
g.alertSuspend:showAlert(lang("ui_4290"))
return
end
if c==g.superMapFodderConst.COMPETITIONFB_STATE.SPECTATE then
g.alertSuspend:showAlert(lang("translate_4563"))
return
end
if c==g.superMapFodderConst.COMPETITION_PHASE.CONFUSED_PHASE and g.timeManager:getServerTime()>=e then
g.alertSuspend:showAlert(string.format(lang("translate_3610")))
return
end
local j,k=a.userData.userSelfInfo.BaseUserWarInfo:isTouchEnable()
if not j then
g.alertSuspend:showAlert(k)
return
end
local l=b.data
local m,n=a:getPath(l)
if m then
a:onInterfaceNormal(l,n)
end
end
function getPath(a,b)
local c=b
local d=a._proxy:getMapStartPos()
local e=MapCoorDto:new(d)
local f,g=a.sMap:interfaceWithCoor(e,c)
return f,g
end
function mapTouchBeginHandler(a)
a:hideClickTiledCpt()
a:hideTileBranchCpt()
a.sMap.userSystem._marchRouteManager:removePreviewRoute(a.userData.userSelfInfo.BaseUserInfo.Uid,true)
end
function onInterfaceNormal(a,b,c)
local d,e=g.mainData.superMapMapFodderData.fodderData:isCartTile(b.coorId)
if d then
end
local f=g.mainData.superMapMapFodderData.propData:getItemByCoorID(b.coorId)
if f and f.ItemBaseInfo.ItemId then
a.superMapMainMessageItem:openPickUpItemUI(b.coorId)
else
a.superMapMainMessageItem:hideUseTips()
end
local h,i,j=a._proxy:isDaochaTile(b.coor)
if h then
a.tileBranchCpt:setData(b.coorId,b.coor,i,j)
else
a.tileBranchCpt:setHideNode()
end
local k=a.sMap:getMap():convertCoorGToP(b.coor,ccp(0,0),true)
local l=a.sMap:getMap():convertToWorldSpace(k)
local m=a.Panel_tile_detail:convertToNodeSpace(l)
a.clickTiledCpt:setPosition(m)
a.clickTiledCpt:setData({destCoorDto=b})
a:clickTiledCptEffect()
a.sMap.userSystem._marchRouteManager:createPreviewRoute(a.userData.userSelfInfo.BaseUserInfo.Uid,c)
sendNotification(g.superMapFodderConst.CC_NOTE_ONINTERFACE_NORMAL)
end
function clickTiledCptEffect(a)
g.uiEffectUtil:playScaleToAndFadeInThenScaleTo(a.clickTiledCpt,1,8,0.1,1,15,1)
end
_B(_M,"mapMoveEvent",7934,"onBattleEnd",6078,"playBgMusic",1055,"stopBgMusic",200,"onBuildGuildChange",1516)
function pushMainPopData(a,b)
if not b or next(b)==nil then return end
for c,d in ipairs(b)do
local e=d.rm
local f=d.add
if e and f then
if e.guildId==a.userData.userSelfInfo.BaseUserInfo.GuildId then
local h=a.guildsData:getGuildInfoById(f.guildId)
local i=g.databaseManager.superMapFodderCityReader:getRowById(f.buildId)
local j={40,i.city_name,h.GuildName,h.ServerId}
sendNotification(g.noteConst.PALY_MAIN_POP,j)
elseif f.guildId==a.userData.userSelfInfo.BaseUserInfo.GuildId then
local k=a.guildsData:getGuildInfoById(e.guildId)
local l=g.databaseManager.superMapFodderCityReader:getRowById(f.buildId)
local m={39,k.GuildName,k.ServerId,l.city_name}
sendNotification(g.noteConst.PALY_MAIN_POP,m)
end
end
end
end
function onBattleResult(a,b)
local c=b.data
sendNotification(g.superMapFodderConst.CC_NOTI_GAME_OVER)
if a.Button_start then
a.Button_start:setVisible(false)
end
local d=g.moduleManager.getCurrentSceneName()
if d==g.sceneNameConst.superMapFodderBattleScene then
g.moduleManager.open(g.panelNameConst.superMapFodderBattleGameOverPanel,c)
else
a.gameOverData=c
a.isOpenGameOverPanel=true
end
a.phase,a.startTime,a.countTime=SuperMapTimeUtil:getcountDown()
end
function upToTop(a)
if a.isOpenGameOverPanel then
g.moduleManager.open(g.panelNameConst.superMapFodderBattleGameOverPanel,a.gameOverData)
a.isOpenGameOverPanel=false
end
end
_B(_M,"regPushBuildListChange",7074,"testSpine",8276)
function refreshEnemyList(a,b)
if not a.enemyListCpt then a:initEnemyListCpt()end
local c=g.mainData.superMapMapFodderData.userData.userSelfInfo.BaseUserInfo.Uid
local d=a.sMap.userSystem._visionManager:getVisionByUid(c)
local e=a.sMap.userSystem._visionManager:getCoorIdsFromVisionTb(d.coors)
local f,h=a._proxy:getRangeMapAttackerAndDefanceQuene(e,true)
if f and#f>0 then
if a.enemyListCpt then
a.enemyListCpt:setVisible(true)
a.enemyListCpt:refreshCpt(f)
if b and b.data then
local i={}
i.coorId=b.data
a.enemyListCpt:setData({destCoorDto=i})
end
end
else
if a.enemyListCpt then
a.enemyListCpt:setVisible(false)
end
end
end
function initEnemyListCpt(a)
local b={
mapScene=a
}
a.enemyListCpt=SuperMapRangeMapEnemyCpt:new(b)
a.Panel_enemy:addChild(a.enemyListCpt)
a:refreshEnemyList()
end
function initClickTiledCpt(a)
local b={
mapScene=a
}
a.clickTiledCpt=SuperMapClickTiledCpt:new(b)
a.Panel_tile_detail:addChild(a.clickTiledCpt)
a.clickTiledCpt:setVisible(false)
end
function hideClickTiledCpt(a)
if a.clickTiledCpt then
a.clickTiledCpt:setVisible(false)
end
end
function initTilePickUpCpt(a)
local b={
mapScene=a
}
a.tilePickUpCpt=SuperMapTilePickUpCpt:new(b)
a.Panel_tile_info:addChild(a.tilePickUpCpt)
end
function initTileBranchCpt(a)
local b={
mapScene=a
}
a.tileBranchCpt=SuperMapTileBranchCpt:new(b)
a.Panel_tile_info:addChild(a.tileBranchCpt)
end
function hideTileBranchCpt(a)
if a.tileBranchCpt then
a.tileBranchCpt:setHideNode()
end
end end)
_R("game/modules/fodderBattle/enterView/SuperMapEnterPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapTimeUtil=_RM"fodderBattle.enterView.SuperMapTimeUtil"
SuperMapEnterProxy=_RM"fodderBattle.enterView.SuperMapEnterProxy"
SuperMapFodderConst=_RC"SuperMapFodderConst"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRankcell=_RM"fodderBattle.enterView.cell.SuperMapRankcell"
SuperMapOpponentcell=_RM"fodderBattle.enterView.cell.SuperMapOpponentcell"
function ctor(a)
super.ctor(a)
g.mainData.superMapFodderData:resetState()
a.proxy=a:getProxy()
a.proxy:checkDataAvialable(function()
a:dataReady()
end,true)
end
_B(_M,"getProxy",241)
function dataReady(a)
a:initData()
a:initlayout()
a:refreshUI()
a:_addNoter()
a:initTimer()
a.timeId=g.timerManager:addTimer(1,function()
a:initTimer()
end)
a:initTimer()
a:setTaskRpState()
end
function initData(a)
a.pageData=a.proxy:getPageData()
a.curPageData=a.proxy:getCurPhase()
a.curPhase=a.proxy:getCurPhase()
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_clanContend_main_fb")
a:addWidget(a.layout)
a.lable_week={}
a.label_jieduan={}
for b=1,6 do
a.lable_week[b]=a.layout:getUIByName(string.format("Label_week_%d",b))
a.lable_week[b]:setText(a.pageData[b])
a.label_jieduan[b]=a.layout:getUIByName(string.format("Label_jieduan%d",b))
g.util.addLabelStrokeHex(a.label_jieduan[b],"5c3320",2)
end
a.label_jieduan[0]=a.layout:getUIByName("Label_jieduan0")
g.util.addLabelStrokeHex(a.label_jieduan[0],"5c3320",2)
a.lable_week[0]=a.layout:getUIByName("Label_week_0",i)
a.lable_week[0]:setText(string.format("%s.%s",a.proxy:getApplyPhase().beginTimeDate.month,a.proxy:getApplyPhase().beginTimeDate.day))
a.buttonArry={}
for c=0,6 do
a.buttonArry[c]=a.layout:getUIByName(string.format("Button_week_%d",c))
local d=a.layout:getUIByName(string.format("Image_tishi%d",c))
d:setVisible(c==a.curPageData.phases)
end
a.Panel_rule=a.layout:getUIByName("Panel_rule")
a.Panel_rule:setVisible(false)
a.ruleArry={}
for e=1,3 do
a.ruleArry[e]=a.layout:getUIByName(string.format("Label_rule_%d",e))
a.ruleArry[e]:setText("")
end
a.resultPanel=a.layout:getUIByName("Panel_ifUpGrade")
a.notMatchPanel=a.layout:getUIByName("Image_top_xinxi")
a.image_upGrade=a.layout:getUIByName("Image_upGrade")
a.image_lunkong=a.layout:getUIByName("Image_lunkong")
a.image_failed=a.layout:getUIByName("Image_fail")
a.Label_rank=a.layout:getUIByName("Label_rank")
a.Panel_opponent=a.layout:getUIByName("Panel_opponent")
a.Panel_wo=a.layout:getUIByName("Panel_wo")
a.Image_woImage=a.layout:getUIByName("Image_woImage")
a.Label_clanwo_name=a.layout:getUIByName("Label_clanwo_name")
a.Label_clanwo_zhanli=a.layout:getUIByName("Label_clanwo_zhanli")
a.Panel_he=a.layout:getUIByName("Panel_he")
a.Image_heImage=a.layout:getUIByName("Image_heImage")
a.Label_clanhe_name=a.layout:getUIByName("Label_clanhe_name")
a.Label_clanhe_zhanli=a.layout:getUIByName("Label_clanhe_zhanli")
a.notQualified=a.layout:getUIByName("Label_bottom_xinxi")
a.notQualified:setVisible(false)
a.countdown=a.layout:getUIByName("Label_daojishi")
a.signBtn=a.layout:getUIByName("Button_baoming")
a.isSign=a.layout:getUIByName("Image_yibaoming")
a.fightBtn=a.layout:getUIByName("Button_fight")
a._image_guanjun=a.layout:getUIByName("Image_guanjun")
a._image_yajun=a.layout:getUIByName("Image_yajun")
a.Image_red=a.layout:getUIByName("Image_red")
a.Label_center_xinxi=a.layout:getUIByName("Label_center_xinxi")
g.util.addLabelStrokeHex(a.Label_center_xinxi,"ff6000")
a.Label_center_xinxi2=a.layout:getUIByName("Label_center_xinxi2")
g.util.addLabelStrokeHex(a.Label_center_xinxi2,"ff6000")
local f=a.layout:getUIByName("Label_rule")
g.util.addLabelStrokeHex(f,"FFC85C")
g.util.addLabelStrokeHex(a.Label_clanwo_name,"601303")
g.util.addLabelStrokeHex(a.Label_clanhe_name,"25262b")
g.util.addLabelStrokeHex(a.Label_rank,"ff6000")
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function setSignInfo(a)
local b=g.mainData.superMapFodderData:getMatchConfigDB()
local c=a.proxy:getCondition()
local d={b.total_number,b.total_combat_power,b.sign_in_num}
local e={lang("translate_3618"),lang("translate_3619"),lang("translate_3620")}
for f=1,3 do
a.ruleArry[f]:setText(string.format(e[f],f,c[f],d[f]))
a.layout:getUIByName(string.format("Image_yes_%d",f)):setVisible(c[f]>=d[f])
a.layout:getUIByName(string.format("Image_no_%d",f)):setVisible(c[f]<d[f])
end
end
function refreshUI(a)
local b=SuperMapFodderConst.COMPETITIONFB_STATE
local c=a.proxy:getOpponentPlayers()
local d=false
local e=""
a:_updateTabState()
a.fightBtn:setVisible(a.curPageData.state==b.FIGHT or a.curPageData.state==b.SPECTATE)
a:updateCurrentCourtInfo()
a:updateBtnState()
end
function _updateTabState(a)
for b=0,6 do
a.buttonArry[b]:setBright(b~=a.curPageData.phases)
a.buttonArry[b]:setTouchEnabled(b~=a.curPageData.phases)
end
for c=0,6 do
local d=a.layout:getUIByName(string.format("Image_tishi%d",c))
d:setVisible(c==a.curPhase.phases)
end
end
function initTimer(a)
local b,c,d=a.curPhase.state,a.curPhase.beginTimeStr,a.curPhase.endTimeStr
if d-g.timeManager:getServerTime()<0 then
if a.timeId then
g.timerManager:removeTimer(a.timeId)
a.timeId=nil
end
if a.curPhase.state~=SuperMapFodderConst.COMPETITIONFB_STATE.END then
a.curPhase=a.proxy:getCurPhase()
a.curPageData=a.curPhase
a.proxy:updateCurInfo()
a.timeId=g.timerManager:addTimer(1,function()
a:initTimer()
end)
else
if SuperMapTimeUtil:isFodderOpen()then
a.curPhase=a.proxy:getCurPhase()
a.curPageData=a.curPhase
a.proxy:updateCurInfo()
a.timeId=g.timerManager:addTimer(1,function()
a:initTimer()
end)
else
a:close()
return
end
end
end
local e=g.timeUtil:getDayTimeStringBySecond(d-g.timeManager:getServerTime(),true)
a.countdown:setText(string.format("%s%s",SuperMapFodderConst.COMPETITIONFB_PHASE_DES[a.curPhase.state].dec,e))
end
_B(_M,"setTaskRpState",1625)
function updateCurrentCourtInfo(a)
a.notMatchPanel:setVisible(false)
a.resultPanel:setVisible(false)
a.Panel_opponent:setVisible(false)
a.Panel_wo:setVisible(false)
a.notQualified:setVisible(false)
a.Panel_rule:setVisible(false)
a.Label_center_xinxi:setVisible(false)
a.Label_center_xinxi2:setVisible(false)
a.image_upGrade:setVisible(false)
a.image_lunkong:setVisible(false)
a.image_failed:setVisible(false)
a._image_guanjun:setVisible(false)
a._image_yajun:setVisible(false)
a.Label_rank:setVisible(true)
if a.curPageData.state==SuperMapFodderConst.COMPETITIONFB_STATE.NOT_START
or a.curPageData.state==SuperMapFodderConst.COMPETITIONFB_STATE.ON_SIGNING
or a.curPageData.state==SuperMapFodderConst.COMPETITIONFB_STATE.ON_MATCH then
a.Panel_rule:setVisible(true)
a:setSignInfo()
return
end
if a.curPageData.state>SuperMapFodderConst.COMPETITIONFB_STATE.ON_MATCH then
if a.proxy:isSign()then
if a.proxy:checkNotHasEndInfo()and a.curPhase.state>SuperMapFodderConst.COMPETITIONFB_STATE.ON_MATCH then
a.resultPanel:setVisible(true)
a.image_failed:setVisible(true)
a.Label_rank:setText(a:getCurPageWinStr(1))
return
end
else
a.notMatchPanel:setVisible(true)
a.Label_center_xinxi2:setVisible(true)
return
end
end
if a.curPageData.phases>a.curPhase.phases then
a.notMatchPanel:setVisible(true)
a.Label_center_xinxi:setVisible(true)
return
end
local b=a.proxy:getOpponentPlayers(a.curPageData.phases)
if a.curPageData.state==SuperMapFodderConst.COMPETITIONFB_STATE.GAP
and a.curPageData.phases==SuperMapFodderConst.COMPETITIONFB.ATK64
and g.util:tableIsNil(b)then
a.Panel_rule:setVisible(true)
a:setSignInfo()
return
end
if a.curPageData.state==SuperMapFodderConst.COMPETITIONFB_STATE.GAP then
if not g.util:tableIsNil(b)then
a.Panel_opponent:setVisible(true)
a.Panel_wo:setVisible(true)
a.Panel_he:setVisible(true)
a:setOppoentView(b)
else
local c,d=a:getIsWinOrFailOrLunkong()
if c==-1 then
a.resultPanel:setVisible(true)
a.image_failed:setVisible(true)
a.Label_rank:setText(a:getCurPageWinStr(d))
elseif c==3 then
a.notMatchPanel:setVisible(true)
a.Label_center_xinxi:setVisible(true)
end
end
end
if a.curPageData.state==SuperMapFodderConst.COMPETITIONFB_STATE.SPECTATE then
if not g.util:tableIsNil(b)then
a.Panel_opponent:setVisible(true)
a.Panel_wo:setVisible(true)
a.Panel_he:setVisible(true)
a:setOppoentView(b)
else
local e,f=a:getIsWinOrFailOrLunkong()
if e==3 then
a.resultPanel:setVisible(true)
a.image_lunkong:setVisible(true)
local h=lang("translate_4572")..a:getCurPageWinStr(a.curPageData.phases+1)
a.Label_rank:setText(h)
return
elseif e==-1 then
a.resultPanel:setVisible(true)
a.image_failed:setVisible(true)
a.Label_rank:setText(a:getCurPageWinStr(f))
end
return
end
end
if a.curPageData.state==SuperMapFodderConst.COMPETITIONFB_STATE.FIGHT or a.curPageData.state==SuperMapFodderConst.COMPETITIONFB_STATE.END then
local i,j=a:getIsWinOrFailOrLunkong()
if i==3 then
a.resultPanel:setVisible(true)
a.image_lunkong:setVisible(true)
local k=lang("translate_4572")..a:getCurPageWinStr(a.curPageData.phases+1)
a.Label_rank:setText(k)
return
elseif i==-1 then
a.resultPanel:setVisible(true)
a.image_failed:setVisible(true)
a.Label_rank:setText(a:getCurPageWinStr(j))
if j+1==SuperMapFodderConst.COMPETITIONFB.ATK1 then
a.Label_rank:setVisible(false)
a.image_failed:setVisible(false)
a._image_yajun:setVisible(true)
end
else
if i==0 or i==1 then
a.resultPanel:setVisible(true)
a.image_upGrade:setVisible(b.res==1)
a.image_failed:setVisible(b.res==0)
a.Label_rank:setText(a:getCurPageWinStr(b.res==1 and a.curPageData.phases+1 or a.curPageData.phases,b.res==1))
if a.curPageData.phases+1==SuperMapFodderConst.COMPETITIONFB.ATK1 then
a.Label_rank:setVisible(false)
a.image_upGrade:setVisible(false)
a.image_failed:setVisible(false)
a._image_guanjun:setVisible(b.res==1)
a._image_yajun:setVisible(b.res==0)
end
else
a.Panel_opponent:setVisible(true)
a.Panel_wo:setVisible(true)
a.Panel_he:setVisible(true)
if(a.curPageData.phases==a.curPhase.phases and not g.mainData.superMapFodderData:isRoundOver(a.curPageData.phases))then
a.fightBtn:setVisible(true)
end
a:setOppoentView(b)
end
end
end
end
function getIsWinOrFailOrLunkong(a)
local b=2
local c=999
local d=g.mainData.superMapFodderData:getOverRound()
if d>a.curPageData.phases then
local e=a.proxy:getOpponentPlayers(a.curPageData.phases)
if g.util:tableIsNil(e)then
b=3
else
b=e.res
end
else
b=-1
end
return b,d
end
function getCurPageWinStr(a,b,c)
local d=b or a.curPageData.phases
if d==SuperMapFodderConst.COMPETITIONFB.ATK1 then
return c and lang("translate_125")or lang("translate_4573")
else
return SuperMapFodderConst.COMPETITIONFB_DES[b]
end
end
function updateBtnState(a)
a.signBtn:setVisible(false)
a.fightBtn:setVisible(false)
a.isSign:setVisible(false)
if a.curPhase.state==SuperMapFodderConst.COMPETITIONFB_STATE.ON_SIGNING
or a.curPhase.state==SuperMapFodderConst.COMPETITIONFB_STATE.ON_MATCH then
a.signBtn:setVisible(true)
if a.proxy:isSign()then
a.signBtn:setVisible(false)
a.isSign:setVisible(a.proxy:isSign())
end
g.util:shader(a.signBtn,a.proxy:isSign()and 1 or 0,true)
end
if a.curPhase.state==SuperMapFodderConst.COMPETITIONFB_STATE.SPECTATE
or a.curPhase.state==SuperMapFodderConst.COMPETITIONFB_STATE.FIGHT then
local b=a.proxy:getOpponentPlayers(a.curPhase.phases)
if(b=={}or g.util:tableIsNil(b))then
return
end
if b.res==2 then
if(not g.mainData.superMapFodderData:isRoundOver(a.curPhase.phases))then
a.fightBtn:setVisible(true)
end
end
end
end
function setOppoentView(a,b)
local c=g.mainData.superMapFodderData:getSelfGuildInfo()
local d=g.databaseManager.clanIconReader:getIconPathById(c.guild_icon or 1)
a.Image_woImage:loadTexture(d)
a.Label_clanwo_name:setText(c.guildName..".s"..g.mainData.userdata.server_id%10000)
a.Label_clanwo_zhanli:setText(g.util.dealNumToWanStr(c.guild_fightForce))
a.Label_clanwo_zhanli:setScale(0.8)
local e=g.databaseManager.clanIconReader:getIconPathById(b.icon or 1)
a.Image_heImage:loadTexture(e)
a.Label_clanhe_name:setText(b.name..".s"..b.server%10000)
a.Label_clanhe_zhanli:setText(g.util.dealNumToWanStr(b.fight_force))
a.Label_clanhe_zhanli:setScale(0.8)
end
function createTabSound(a)
local b={}
b["Button_baoming"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_fight"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_shuoming"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_liucheng"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_rewardPreview"]=g.soundConst.SOUND_UI_NORMAL_CLICK
for c=0,6 do
b[string.format("Button_week_%d",c)]=g.soundConst.SOUND_UI_NORMAL_CLICK
end
return b
end
function createEventTable(a)
local b={}
b["Button_baoming"]=function()
local b={lang("translate_4574"),lang("translate_4575"),lang("translate_4576")}
local c=g.mainData.superMapFodderData:getMatchConfigDB()
local d=g.mainData.superMapFodderData:getCondition()
local e={c.total_number,c.total_combat_power,c.sign_in_num}
for f=1,3 do
if d[f]<e[f]then
g.alertSuspend:showAlert(b[f])
return
end
end
a.proxy:sendSign()
end
b["Button_fight"]=function()
a.proxy:updateCurInfo()
if not g.mainData.superMapFodderData:isBattleMember()then
g.alertSuspend:showAlert(lang("translate_4577"))
return
end
if not g.mainData.superMapFodderData:isRoundOver(a.curPhase.phases)then
g.mainData.superMapFodderData:setCurPage()
a.proxy:resetTaskData()
a.proxy:sendMatch()
end
a:refreshUI()
end
b["Button_shuoming"]=function()
g.moduleManager.open(g.panelNameConst.introductionPanel,164)
end
b["Button_liucheng"]=function()
if a.curPhase.phases<SuperMapFodderConst.COMPETITIONFB.ATK64 then
g.alertSuspend:showAlert(lang("translate_4578"))
return
end
a.proxy:sendPromoted()
end
b["Button_rewardPreview"]=function()
g.moduleManager.open(g.panelNameConst.superMapFodderBattleRewardViewPanel)
end
b["Button_back"]=function()
a:close()
end
for c=0,6 do
b[string.format("Button_week_%d",c)]=function()
if c==0 then
a.curPageData=a.proxy:getApplyPhase()
else
if c==a.curPhase.phases then
a.curPageData=a.curPhase
else
a.curPageData=a.proxy:getFightPhaseByPage(c)
end
g.mainData.superMapFodderData:setCurPage(a.curPageData.phases)
end
a:refreshUI()
end
end
return b
end
function _addNoter(a)
regNotification(g.noteConst.NOTE_CROSSGUILDWAR_RNTER_REFRESH,a.refreshUI,a)
regNotification(g.superMapFodderConst.CC_NOTI_GAME_OVER,a.close,a)
regNotification(g.superMapFodderConst.CC_NOTE_MAP_TASK_RP,a.setTaskRpState,a)
end
function _removeNoter(a)
removeNotification(g.noteConst.NOTE_CROSSGUILDWAR_RNTER_REFRESH,a)
removeNotification(g.superMapFodderConst.CC_NOTI_GAME_OVER,a)
removeNotification(g.superMapFodderConst.CC_NOTE_MAP_TASK_RP,a)
end
function dispose(a)
if a.timeId then
g.timerManager:removeTimer(a.timeId)
a.timeId=nil
end
a:_removeNoter()
super.dispose(a)
end
function getName(a)return g.panelNameConst.superMapFodderBattleEnterPanel end end)
_R("game/modules/fodderBattle/enterView/SuperMapEnterProxy",function(...) module(...,_SC"BaseProxy",_PS)
SuperMapTimeUtil=_RM"fodderBattle.enterView.SuperMapTimeUtil"
SuperMapFodderConst=_RC"SuperMapFodderConst"
LegionCrossServerConst=_RC"LegionCrossServerConst"
_ins=nil
_B(_M,"ins",951)
function checkDataAvialable(a,b,c)
if c then
g.mainData.superMapFodderData.isok=false
end
super.checkDataAvialable(a,b)
end
function essentialData(a)return{g.mainData.superMapFodderData}end
_B(_M,"ctor",223,"getPageData",245)
function getRoundSession(a)return a:getCurPhase()end
_B(_M,"getCurPhase",244)
function getCurFightSeesion(a)return SuperMapTimeUtil:getCurFightLevelState()end
function getPagePhase(a,b)
local c=a:getRoundSession()
if b<c then
return SuperMapFodderConst.COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE
end
if b==c then
return a:getCurPhase()[3]
end
return SuperMapFodderConst.COMPETITION_PHASE.NONE_PHASE
end
function getFightPhaseByPage(a,b)return SuperMapTimeUtil:getFightSessionByPage(b)end
function getApplyPhase(a)return SuperMapTimeUtil:getApplySeesion(1)end
function getSelfRankInfo(a,b)return g.mainData.superMapFodderData:getSelfRankInfo(b)end
function getRankPlayers(a,b)return g.mainData.superMapFodderData:getRankList(b)end
function getOpponentPlayers(a,b)
return g.mainData.superMapFodderData:getFightResultByRound(b)
end
function getPromotedList(a)return g.mainData.superMapFodderData:getromotedList()end
function getCondition(a)return g.mainData.superMapFodderData:getCondition()end
function updateCurInfo(a)
g.network:sendMsg(g.netConst.CS_FODDERBATTLE_GETINFO,function(a,b)
g.util.dump(a,"CS_CROSSGUILDWAR_GRTPROMOTEDCS_CROSSGUILDWAR_GRTPROMOTED==========")
if a.err=="ok"then
g.mainData.superMapFodderData:parseData(a)
sendNotification(g.noteConst.NOTE_CROSSGUILDWAR_RNTER_REFRESH)
elseif a.err=="close"then
g.moduleManager.close(g.panelNameConst.superMapFodderBattleEnterPanel)
g.alertSuspend:showAlert(lang("translate_3373"))
elseif a.err=="no_guild"then
g.alertSuspend:showAlert(lang("translate_4566"))
end
end,{})
end
function sendPromoted(a,b)
g.network:sendMsg(g.netConst.CS_FODDERBATTLE_GET_SCHEDULE,function(b,c)
if b.err~="close"then
local d=a:getCurPhase()
if d.phases>=SuperMapFodderConst.COMPETITIONFB.ATK8 then
g.moduleManager.open(g.panelNameConst.superMapFodderBattleSchedulePanel,b)
else
g.moduleManager.open(g.panelNameConst.superMapFodderBattleSchedulePanel64,b)
end
else
g.alertSuspend:showAlert(lang("translate_3373"))
end
end,{})
end
function sendSign(a,b)
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_REGISTER_FODDER,function(a,b)
if a=="previlige"then
return g.alertSuspend:showAlert(lang("translate_3612"))
end
if a=="close"then
return g.alertSuspend:showAlert(lang("translate_4285"))
end
if a=="wrong stage"then
return g.alertSuspend:showAlert(lang("translate_4567"))
end
if a=="member num limit"then
return g.alertSuspend:showAlert(lang("translate_4568"))
end
if a=="fight force limit"then
return g.alertSuspend:showAlert(lang("translate_4569"))
end
if a=="sign num"then
return g.alertSuspend:showAlert(lang("translate_4570"))
end
if a=="limit"then
return g.alertSuspend:showAlert(lang("translate_3613"))
end
if a=="registered"then
g.alertSuspend:showAlert(lang("translate_4571"))
g.mainData.superMapFodderData:setIsSign()
end
if a=="ok"then
g.alertSuspend:showAlert(lang("translate_3615"))
g.mainData.superMapFodderData:setIsSign()
end
sendNotification(g.noteConst.NOTE_CROSSGUILDWAR_RNTER_REFRESH)
end,{})
end
function sendMatch(a,b)
if not g.mainData.superMapFodderData:canJoin()then
return g.alertSuspend:showAlert(lang("translate_3616"))
end
g.moduleManager.open(g.sceneNameConst.superMapFodderBattleScene,nil,true)
end
function sendGuildRankList(a,b,c)
if#g.mainData.superMapFodderData:getRankList(b)>0 then
c()
return
end
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_GUILDRANK,function(a,d)
g.mainData.superMapFodderData:setRankList(a.rank_list,b)
g.mainData.superMapFodderData:setBfIndex(a.bf_index,b)
c()
end,{tonumber(b)})
end
function sendGuildPromotedList(a,b)
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_GRTPROMOTED,function(a,c)
g.mainData.superMapFodderData:setPromotedList(a)
b()
end,{})
end
_B(_M,"getOnHookInfo",6397,"getOnHookSortData",5977)
function isSign(a)return g.mainData.superMapFodderData:getIsSign()end
function checkNotHasEndInfo(a)
return g.util:tableIsNil(g.mainData.superMapFodderData.endInfo)
end
function canJoin(a)return g.mainData.superMapFodderData:canJoin()end
function resetTaskData(a)
if SuperMapTimeUtil:isFodderOpen()then
g.mainData.superMapFodderTaskData:updateTaskData()
end
end
function openMapLegionInfo(a,b,c)
g.network:sendMsg(g.netConst.CS_FODDERBATTLE_GET_SCHEDULE_GUILDINFO,function(a,c)
if a.err~="close"then
local d={}
d.guild_name=b.name
d.fight_force=b.fight_force
d.guild_sid=b.server
d.guild_icon=b.icon
d.rank=b.rank
d.legionInfo=a
g.moduleManager.open(g.panelNameConst.superMapFodderBattleLegionInfoPanel,d)
end
end,{b.cg_id})
end
function getGuildBattleLog(a,b,c,d)
local e=function(c,d)
if c.err==0 then
a.RivalUserList=c.ret["RivalUserList"]
a.GuildUserList=c.ret["GuildUserList"]
b(c,d)
else
g.moduleManager.close(g.panelNameConst.superMapFodderBattleEnterReportTeamPanel)
end
end
g.network:sendMsg(g.netConst.CS_CC_GET_BATTLE_LOG_FODDER_OTHER,e,{c,d})
end
_B(_M,"setPersonFightInfoData",7009,"getPersonFightInfoByUid",2783,"getBattleLogUserDataByUid",5119) end)
_R("game/modules/fodderBattle/enterView/SuperMapEnterReportTeamPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapEnterProxy=_RM"fodderBattle.enterView.SuperMapEnterProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapTimeUtil=_RM"fodderBattle.enterView.SuperMapTimeUtil"
SuperMapFightReportTeamCell=_RM"fodderBattle.enterView.cell.SuperMapEnterReportTeamCell"
_B(_M,"dispose",1271)
function ctor(a,b,c)
local d=SuperMapTimeUtil:getCurPhases().phases
local e=c.round or d
super.ctor(a)
a._proxy=SuperMapEnterProxy:ins()
local f=function(b,c)
a:initLayout()
a:initlist()
a:setOutSideClose(true)
a:resetData(b["ret"])
end
a._proxy:getGuildBattleLog(f,c.guildId,c.round)
end
_B(_M,"initLayout",5361,"initlist",4835,"cellBenefitCreater",4095,"resetList",1800,"resetData",6806,"getUserKillNum",5283,"userExListSort",6214,"createTabEvent",533,"createTabSound",37)
function getName(a)return g.panelNameConst.superMapFodderBattleEnterReportTeamPanel end end)
_R("game/modules/fodderBattle/enterView/SuperMapFightReportPersonPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapMapProxy=_RM"fodderBattle.enterView.SuperMapEnterProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapFightReportPersonCell=_RM"fodderBattle.enterView.cell.SuperMapEnterReportPersonCell"
_B(_M,"dispose",1271,"ctor",5679,"initListData",6537,"initLayout",5357,"initlist",4834,"cellBenefitCreater",4094,"resetData",931,"createTabEvent",533,"createTabSound",533)
function getName(a)return g.panelNameConst.superMapFodderBattleEnterReportPersonPanel end end)
_R("game/modules/fodderBattle/enterView/SuperMapLegionInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapLegionInfocell=_RM"fodderBattle.enterView.cell.SuperMapLegionInfocell"
SuperMapFodderConst=_RC"SuperMapFodderConst"
function ctor(a,b,c)
super.ctor(a,b)
a.data=c
a:dataReady()
end
_B(_M,"getProxy",242,"dataReady",1287)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_clanContend_paihang_juntuan_xiangqing_fb")
a:addWidget(a.layout)
local b=a.layout:getUIByName("Label_name_zhi")
b:setText(a.data.guild_name)
local c=a.layout:getUIByName("Label_zhanli_zhi")
c:setText(g.util.dealNumToWanStr(tonumber(a.data.fight_force)))
local d=a.layout:getUIByName("Label_qufu")
d:setText(string.format("[s%d]",a.data.guild_sid%10000))
local e=a.layout:getUIByName("Image_juntuan_tx")
local f=a.data.guild_icon or 0
local h=g.databaseManager.clanIconReader:getIconPathById(f)
e:loadTexture(h)
a.ListView_player=a.layout:getUIByName("ListView_juntuan_chengyuan")
a._listViewPlayerAdapter=ListViewWithBaseCellAdapter:new()
a._listViewPlayerAdapter:regUI(a.ListView_player,SuperMapLegionInfocell,80,10,1,400,0)
local i=a.data.legionInfo
for j,k in ipairs(i)do
k.guild_name=a.data.guild_name
end
a:sortByFc(i)
a._listViewPlayerAdapter:resetData(i)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function sortByFc(a,b)
table.sort(b,function(a,b)
if tonumber(a.fight_force)~=tonumber(b.fight_force)then
return tonumber(a.fight_force)>tonumber(b.fight_force)
end
end)
end
_B(_M,"createTabSound",533,"createEventTable",533,"addNoter",2,"removeNoter",2,"dispose",2943)
function getName(a)return g.panelNameConst.superMapFodderBattleLegionInfoPanel end end)
_R("game/modules/fodderBattle/enterView/SuperMapReportPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ContestReportCell=_RM"contest.compnent.ContestReportCell"
function getName(a)return g.panelNameConst.superMapFodderReportPanel end
_B(_M,"dispose",1271,"ctor",4519,"_initLayout",5881,"showFinished",1666,"_initPanel",782) end)
_R("game/modules/fodderBattle/enterView/SuperMapSchedulePanel",function(...) module(...,_SM"fodderBattle.enterView.SuperMapSchedulePanel64",_PS)
ROUND_SHOW_NUM=3
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_clanContend_8qiang_cell_fb")
a:addWidget(a.layout)
a.Btn_zhanKuangArray={}
for b=1,14 do
a.Btn_zhanKuangArray[b]=a.layout:getUIByName(string.format("Button_zhankuang%d",b))
end
a.Img_photoArray={}
for c=1,11 do
a.Img_photoArray[c]=a.layout:getUIByName(string.format("Image_photo_frame%d",c))
end
a.Image_lineArray={}
for d=1,14 do
a.Image_lineArray[d]=a.layout:getUIByName(string.format("Image_line%d",d))
end
a:updateView()
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function initData(a,b)
a._selfData=g.mainData.superMapFodderData:getSelfGuildInfo()
a._roundWinData=b.round
a._roundWinNum=0
for c,d in pairs(b.guild_list)do
if d and d.rank<=8 then
a._guildData[d.pos]=d
for e=1,ROUND_SHOW_NUM do
if a._roundWinData then
if not a._roundWinData[tostring(e+3)]then
a._guildData[d.pos]["winState"..e]=WIN_STATE.DEFAULT
else
a._guildData[d.pos]["winState"..e]=WIN_STATE.LOSE
end
else
a._guildData[d.pos]["winState"..e]=WIN_STATE.DEFAULT
end
end
end
end
for f=1,ROUND_SHOW_NUM do
if a._roundWinData and a._roundWinData[tostring(f+3)]then
local h=a._roundWinData[tostring(f+3)]
a._roundWinNum=a._roundWinNum+1
for i=1,2^(ROUND_SHOW_NUM-f)do
if h[i]and h[i].pos then
a._guildData[h[i].pos]["winState"..f]=WIN_STATE.WIN
end
end
end
end
end
function getCurGroupWinner(a,b)
local c=(b-1)*8+1
local d=c+7
for e,f in pairs(a._guildData)do
if e>=c and e<=d then
return f
end
end
return{}
end
function updateDataBySelect(a)
a._curPageData={}
for b=1,8 do
a._curPageData[b]=a:getCurGroupWinner(b)
end
end
function onZhanKuangHandle(a,b,c)
if SuperMapTimeUtil:isFodderOpen()then
g.moduleManager.open(g.panelNameConst.superMapFodderBattleEnterReportTeamPanel,{guildId=b,round=c+3})
else
a:close()
end
end
function getName(a)return g.panelNameConst.superMapFodderBattleSchedulePanel end end)
_R("game/modules/fodderBattle/enterView/SuperMapSchedulePanel64",function(...) module(...,_SU"BasePanel",_PS)
SuperMapEnterProxy=_RM"fodderBattle.enterView.SuperMapEnterProxy"
SuperMapTimeUtil=_RM"fodderBattle.enterView.SuperMapTimeUtil"
SuperMapScheduleCell=_RM"fodderBattle.enterView.cell.SuperMapScheduleCell"
SuperMapScheduleHeadItem=_RM"fodderBattle.enterView.cell.SuperMapScheduleHeadItem"
SuperMapFodderConst=_RC"SuperMapFodderConst"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
WIN_STATE={
DEFAULT=0,
WIN=1,
LOSE=2
}
ROUND_SHOW_NUM=6
LINE_IMAGE_LIGHT_URL={{path="jsonUI/publicSource/line/public_line_legend_light1.png",direction={}},
{path="jsonUI/publicSource/line/public_line_legend_light1.png",direction={2}},
{path="jsonUI/publicSource/line/public_line_legend_light1.png",direction={}},
{path="jsonUI/publicSource/line/public_line_legend_light1.png",direction={2}},
{path="jsonUI/publicSource/line/public_line_legend_light1.png",direction={1}},
{path="jsonUI/publicSource/line/public_line_legend_light1.png",direction={2,1}},
{path="jsonUI/publicSource/line/public_line_legend_light1.png",direction={1}},
{path="jsonUI/publicSource/line/public_line_legend_light1.png",direction={2,1}},
{path="jsonUI/publicSource/line/public_line_legend_light2.png",direction={}},
{path="jsonUI/publicSource/line/public_line_legend_light2.png",direction={2}},
{path="jsonUI/publicSource/line/public_line_legend_light2.png",direction={1}},
{path="jsonUI/publicSource/line/public_line_legend_light2.png",direction={2,1}},
{path="jsonUI/publicSource/line/public_line_legend_light3.png",direction={}},
{path="jsonUI/publicSource/line/public_line_legend_light3.png",direction={}},
}
LINE_IMAGE_GRAY_URL={{path="jsonUI/publicSource/line/public_line_legend_hui1.png",direction={}},
{path="jsonUI/publicSource/line/public_line_legend_hui1.png",direction={2}},
{path="jsonUI/publicSource/line/public_line_legend_hui1.png",direction={}},
{path="jsonUI/publicSource/line/public_line_legend_hui1.png",direction={2}},
{path="jsonUI/publicSource/line/public_line_legend_hui1.png",direction={1}},
{path="jsonUI/publicSource/line/public_line_legend_hui1.png",direction={2,1}},
{path="jsonUI/publicSource/line/public_line_legend_hui1.png",direction={1}},
{path="jsonUI/publicSource/line/public_line_legend_hui1.png",direction={2,1}},
{path="jsonUI/publicSource/line/public_line_legend_hui2.png",direction={}},
{path="jsonUI/publicSource/line/public_line_legend_hui2.png",direction={2}},
{path="jsonUI/publicSource/line/public_line_legend_hui2.png",direction={1}},
{path="jsonUI/publicSource/line/public_line_legend_hui2.png",direction={2,1}},
{path="jsonUI/publicSource/line/public_line_legend_hui3.png",direction={}},
{path="jsonUI/publicSource/line/public_line_legend_hui3.png",direction={}},
}
function ctor(a,b,c,d)
super.ctor(a,b)
a._guildData={}
a._roundWinData={}
a._curRoundWinData={}
a.page=1
a._roundWinNum=0
a._heroHeadMap={}
a._groupArray={}
a._curPageData={}
a.proxy=a:getProxy()
a.proxy:checkDataAvialable(function()
a:dataReady(c,d)
end)
end
_B(_M,"getProxy",241)
function dataReady(a,b)
a:initData(b)
a:updateDataBySelect()
a:initlayout()
end
function initData(a,b)
a._selfData=g.mainData.superMapFodderData:getSelfGuildInfo()
a._roundWinData=b.round
a._roundWinNum=0
for c,d in pairs(b.guild_list)do
a._guildData[d.pos]=d
a._guildData[d.pos].curPos=d.pos
if d and d.cg_id and d.cg_id==a._selfData.guildId then
a.page=math.floor(d.pos/8)+1
end
for e=1,ROUND_SHOW_NUM do
if a._roundWinData then
if not a._roundWinData[tostring(e)]then
a._guildData[d.pos]["winState"..e]=WIN_STATE.DEFAULT
else
a._guildData[d.pos]["winState"..e]=WIN_STATE.LOSE
end
else
a._guildData[d.pos]["winState"..e]=WIN_STATE.DEFAULT
end
end
end
for f=1,ROUND_SHOW_NUM do
if a._roundWinData and a._roundWinData[tostring(f)]then
a._roundWinNum=a._roundWinNum+1
local h=a._roundWinData[tostring(f)]
for i=1,2^(ROUND_SHOW_NUM-f)do
if h[i]and h[i].pos then
a._guildData[h[i].pos]["winState"..f]=WIN_STATE.WIN
end
end
end
end
end
function updateDataBySelect(a)
a._curPageData={}
for b=1,8 do
a._curPageData[b]=a._guildData[a.page*8-8+b]or{}
end
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_clanContend_64qiang_cell_fb")
a:addWidget(a.layout)
a.Btn_zhanKuangArray={}
for b=1,14 do
a.Btn_zhanKuangArray[b]=a.layout:getUIByName(string.format("Button_zhankuang%d",b))
end
a.Img_photoArray={}
for c=1,11 do
a.Img_photoArray[c]=a.layout:getUIByName(string.format("Image_photo_frame%d",c))
end
a.Image_lineArray={}
for d=1,14 do
a.Image_lineArray[d]=a.layout:getUIByName(string.format("Image_line%d",d))
end
a:initList()
a:updateView()
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function updateView(a)
for b=1,11 do
local c=a:_getHeroDataByPos(b)or{}
a._groupArray[b]=c
local d=a._heroHeadMap[b]
if not d then
d=SuperMapScheduleHeadItem:new()
a.Img_photoArray[b]:addChild(d)
a._heroHeadMap[b]=d
end
d:setData(c,b,"fightItemTag64")
if b<=8 then
g.util:shader(a.Img_photoArray[b],(not a._groupArray[b].cg_id or(a._groupArray[b]["winState"..SuperMapFodderConst.COMPETITIONFB.ATK64]==WIN_STATE.LOSE))and 1 or 0,true)
elseif b==9 and c.pos then
for e=1,4 do
g.util:shader(a._heroHeadMap[e],(a._groupArray[e]["winState"..SuperMapFodderConst.COMPETITIONFB.ATK32]==WIN_STATE.LOSE)and 1 or 0,true)
end
elseif b==10 and c.pos then
for f=5,8 do
g.util:shader(a._heroHeadMap[f],(a._groupArray[f]["winState"..SuperMapFodderConst.COMPETITIONFB.ATK32]==WIN_STATE.LOSE)and 1 or 0,true)
end
elseif b==11 and c.pos then
for h=1,11 do
g.util:shader(a._heroHeadMap[h],(a._groupArray[h]["winState"..SuperMapFodderConst.COMPETITIONFB.ATK16]==WIN_STATE.LOSE)and 1 or 0,true)
end
end
end
a:_freshLine()
a:_freshReport()
end
function _getHeroDataByPos(a,b)
local c=1
local d=1
local e=16
local f="winState2"
if b<=8 then
return a._curPageData[b]or{}
elseif b==9 then
d=4
elseif b==10 then
c=5
d=8
f="winState2"
elseif b==11 then
d=8
f="winState3"
end
for g=c,d do
local h=a._curPageData[g]
if h and h[f]==WIN_STATE.WIN then
return h or{}
end
end
end
_B(_M,"_clearHero",2937)
function initList(a)
a.ListView_group=a.layout:getUIByName("ListView_group")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_group,nil,150,5,1,100,0)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
a._listViewAdapter:regCellSelectedCallBack(a._pageSelected,a)
local b={}
for c=1,8 do
local d={}
d.desc=string.format(string.char(64+c)..lang("translate_4564"))
d.page=c
b[c]=d
end
a._listViewAdapter:resetData(b)
a._listViewAdapter:selectedIndex(a.page or 1)
end
function cellCreater(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("SuperMapScheduleCell")
if b~=nil then
return b
end
b=SuperMapScheduleCell:new()
b:setCellType("SuperMapScheduleCell")
return b
end
function _pageSelected(a,b,c)
if a.page~=b.page then
a.page=b.page
a:updateDataBySelect()
a:updateView()
end
end
function _freshLine(a)
for b=1,14 do
local c=a.layout:getUIByName("Image_line"..b)
a:_setLine(c,LINE_IMAGE_GRAY_URL[b])
end
local d={SuperMapFodderConst.COMPETITIONFB.ATK64,SuperMapFodderConst.COMPETITIONFB.ATK32,SuperMapFodderConst.COMPETITIONFB.ATK16}
local e=0
local f=8
local g=function(b,c,d,e)
for f=b,c do
local g=a._curPageData[f]
local h=a.layout:getUIByName("Image_line"..d)
local i,j=g["winState"..e]==WIN_STATE.WIN
if i then
a:_setLine(h,LINE_IMAGE_LIGHT_URL[d])
return
end
end
end
for h,i in pairs(d)do
for j=1,f do
e=e+1
local k=(j-1)*(8/f)+1
local l=j*(8/f)
g(k,l,e,i)
end
f=f/2
end
end
_B(_M,"_setLine",5774)
function _freshReport(a)
for b=1,14 do
local c,d=a:_getZhankuangIdByIndex(b)
if b<=8 then
a.Btn_zhanKuangArray[b]:setVisible(a._roundWinNum>=1 and a._selfData.guildId==c)
end
if b>=9 and b<=12 then
a.Btn_zhanKuangArray[b]:setVisible(a._roundWinNum>=2 and a._selfData.guildId==c)
end
if b>12 then
a.Btn_zhanKuangArray[b]:setVisible(a._roundWinNum>=3 and a._selfData.guildId==c)
end
end
end
function _getZhankuangIdByIndex(a,b)
local c=0
local d,e=1,2
local f=SuperMapFodderConst.COMPETITIONFB.ATK64
local g="winState"..SuperMapFodderConst.COMPETITIONFB.ATK32
local h=function(b,c,d)
for e=b,c do
local f=a._curPageData[e]
if f and f[d]==WIN_STATE.WIN then
return f.cg_id
end
end
end
if b<=8 then
f=SuperMapFodderConst.COMPETITIONFB.ATK64
c=a._curPageData[b].cg_id
elseif b<=12 then
f=SuperMapFodderConst.COMPETITIONFB.ATK32
d=(b-9)*2+1
e=d+1
g="winState"..SuperMapFodderConst.COMPETITIONFB.ATK64
c=h(d,e,g)
elseif b<=14 then
f=SuperMapFodderConst.COMPETITIONFB.ATK16
d=(b-13)*4+1
e=d+3
g="winState"..SuperMapFodderConst.COMPETITIONFB.ATK32
c=h(d,e,g)
end
return c,f
end
function getOppoIndex(a,b)
local c=b%2==1 and b+1 or b-1
local d,e=a:_getZhankuangIdByIndex(c)
return d,e
end
function _btnZhankuang(a,b)
local c,d=a:_getZhankuangIdByIndex(b)
local e,f=a:getOppoIndex(b)
if not e then
g.alertSuspend:showAlert(lang("translate_4565"))
return
end
a:onZhanKuangHandle(c,f)
end
function onZhanKuangHandle(a,b,c)
if SuperMapTimeUtil:isFodderOpen()then
g.moduleManager.open(g.panelNameConst.superMapFodderBattleEnterReportTeamPanel,{guildId=b,round=c})
else
a:close()
end
end
function createEventTable(a)
local b={}
for c=1,14 do
b["Button_zhankuang"..c]=function()a:_btnZhankuang(c)end
end
b["Button_back"]=function()
a:close()
end
return b
end
function createTabSound(a)
local b={}
for c=1,14 do
b["Button_zhankuang"..c]=2
end
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function dispose(a)a:_clearHero(a)super.dispose(a)end
function getName(a)return g.panelNameConst.superMapFodderBattleSchedulePanel64 end end)
_R("game/modules/fodderBattle/enterView/SuperMapTimeUtil",function(...) module(...,_PS)
SuperMapFodderConst=_RC"SuperMapFodderConst"
config=g.mainData.superMapFodderData:getMatchConfigDB()
SECONEDS_DAY=24*3600
phaseArry=nil
sessionPhasesArry=nil
function_beginStr=(config and config.function_begin)and g.timeUtil:getSecondByString3(config.function_begin)or 0
function getFightSession(a)
local b=a:getActivityBeginTime()
if a._fightSession and a._fightSessionRoundBeginTime then
if a._fightSessionRoundBeginTime==b then
return a._fightSession
end
end
a._fightSession={}
a._fightSessionRoundBeginTime=b
for c,d in pairs(config)do
if string.find(c,"battle_time",1,true)then
local e={}
e.phases=SuperMapFodderConst.COMPETITIONFB["ATK"..tonumber(string.sub(c,string.len("battle_time")+1))]
e.state=SuperMapFodderConst.COMPETITIONFB_STATE.FIGHT
e.beginTimeStr=b+d[1]*SECONEDS_DAY+g.timeUtil:getSecondByStr(d[2])
e.beginTimeDate=g.timeUtil:getDateByTime(e.beginTimeStr)
e.endTimeStr=b+d[1]*SECONEDS_DAY+g.timeUtil:getSecondByStr(d[3])
e.endTimeDate=g.timeUtil:getDateByTime(e.endTimeStr)
a._fightSession[e.phases]=e
end
end
return a._fightSession
end
function getActivityEndTime(a)
local b=g.timeManager:getServerTime()
local c=b-function_beginStr
local d=config.last_days*SECONEDS_DAY
if c<0 then
return function_beginStr+d
end
local e=math.floor(c/d)
return function_beginStr+(e+1)*d
end
function getActivityBeginTime(a)
local b=g.timeManager:getServerTime()
local c=b-function_beginStr
local d=config.last_days*SECONEDS_DAY
if c<0 then
return function_beginStr
end
local e=math.floor(c/d)
return function_beginStr+e*d
end
function isFodderOpen(a)
local b=g.timeManager:getServerTime()
if b>=function_beginStr then
return true
end
return false
end
function clearAllCache(a)
a._allSeesion=nil
a._applySession=nil
a._fightSession=nil
a._allSeesionRoundBeginTime=nil
end
function getApplySeesion(a,b)
if not a._applySession then
a._applySession={}
end
if a._applySession[b]then
return a._applySession[b]
end
local c=a:getActivityBeginTime()
a._applySession[b]={}
a._applySession[b].phases=SuperMapFodderConst.COMPETITIONFB.APPLY
a._applySession[b].state=b==1 and SuperMapFodderConst.COMPETITIONFB_STATE.ON_SIGNING or SuperMapFodderConst.COMPETITIONFB_STATE.ON_MATCH
local d=c+config.apply_time[1]*SECONEDS_DAY+g.timeUtil:getSecondByStr(config.apply_time[2])
local e=c+config.apply_time[1]*SECONEDS_DAY+g.timeUtil:getSecondByStr(config.apply_time[3])
if b==2 then
d=c+config.apply_time[1]*SECONEDS_DAY+g.timeUtil:getSecondByStr(config.apply_time[3])
e=d+config.reserveCount_time
end
a._applySession[b].beginTimeStr=d
a._applySession[b].beginTimeDate=g.timeUtil:getDateByTime(d)
a._applySession[b].endTimeStr=e
a._applySession[b].endTimeDate=g.timeUtil:getDateByTime(e)
return a._applySession[b]
end
function getAllPhases(a)
local b=a:getActivityBeginTime()
if a._allSeesion and a._allSeesionRoundBeginTime then
if a._allSeesionRoundBeginTime==b then
return a._allSeesion
end
end
a._allSeesion=nil
a._applySession=nil
a._fightSession=nil
a._allSeesionRoundBeginTime=b
local c=function(a,b,c)
local d={}
d.phases=c
d.state=SuperMapFodderConst.COMPETITIONFB_STATE.GAP
d.beginTimeStr=a
d.beginTimeDate=g.timeUtil:getDateByTime(a)
d.endTimeStr=b
d.endTimeDate=g.timeUtil:getDateByTime(b)
return d
end
a._allSeesion={}
local d={}
d.phases=SuperMapFodderConst.COMPETITIONFB.NOT_START
d.state=SuperMapFodderConst.COMPETITIONFB_STATE.NOT_START
local e=a:getActivityBeginTime()
local f=e+config.apply_time[1]*SECONEDS_DAY+g.timeUtil:getSecondByStr(config.apply_time[2])
d.beginTimeStr=e
d.beginTimeDate=g.timeUtil:getDateByTime(e)
d.endTimeStr=f
d.endTimeDate=g.timeUtil:getDateByTime(f)
table.insert(a._allSeesion,d)
table.insert(a._allSeesion,a:getApplySeesion(1))
table.insert(a._allSeesion,a:getApplySeesion(2))
for h=1,#a:getFightSession()do
local i=a:getFightSession()[h]
local j=c(a._allSeesion[#a._allSeesion].endTimeStr,i.beginTimeStr-config.enter_battlefield,i.phases)
table.insert(a._allSeesion,j)
local k={}
k.phases=i.phases
k.state=SuperMapFodderConst.COMPETITIONFB_STATE.SPECTATE
k.nextSeesion=i
k.beginTimeStr=i.beginTimeStr-config.enter_battlefield
k.beginTimeDate=g.timeUtil:getDateByTime(k.beginTimeStr)
k.endTimeStr=i.beginTimeStr
k.endTimeDate=g.timeUtil:getDateByTime(k.endTimeStr)
table.insert(a._allSeesion,k)
table.insert(a._allSeesion,clone(i,true))
end
local l={}
local m=a:getFightSession()[#a:getFightSession()]
l.phases=a:getFightSession()[#a:getFightSession()].phases
l.state=SuperMapFodderConst.COMPETITIONFB_STATE.END
l.beginTimeStr=m.endTimeStr
l.beginTimeDate=g.timeUtil:getDateByTime(l.beginTimeStr)
l.endTimeStr=a:getActivityEndTime()
l.endTimeDate=g.timeUtil:getDateByTime(l.endTimeStr)
table.insert(a._allSeesion,l)
return a._allSeesion
end
function getCurSeesionData(a)
local b=g.timeManager:getServerTime()
for c=1,#a:getAllPhases()do
local d=a:getAllPhases()[c]
if b>=d.beginTimeStr and b<d.endTimeStr then
return d
end
end
end
function getCurFightSeesion(a)
local b=a:getCurPhases()
return a:getFightSession()[b.phases or 1]
end
function getFightSessionByPage(a,b)return a:getFightSession()[b]end
function getRoundAndBeiginTime(a,b)
local c=b or g.timeManager:getServerTime()
for d,e in pairs(a:getFightSession())do
if c>=e.beginTimeStr and c<e.endTimeStr then
return e.phases,e.beginTime
end
end
end
function getTotalSessionNum(a)return#a:getFightSession()end
function getCurPhases(a,b)
local c=g.timeManager:getServerTime()
local d=a:getAllPhases()
for e,f in ipairs(d)do
if c>=f.beginTimeStr and c<=f.endTimeStr then
return f
end
end
end
function getIsMonthly(a,b)return b==a:getTotalSessionNum()end
_B(_M,"getCurSessionPhases",2305)
function getSessionPhases(a)
local b={}
local c=a:getAllPhases()
for d=1,a:getTotalSessionNum()do
local e={}
for f,g in ipairs(c)do
if d==g[4]then
table.insert(e,g[3],{g[1],g[2]})
end
end
table.insert(b,d,e)
end
return b
end
function reBuildPhase(a)
local b=0
local c={}
local d=nil
local e=config.enter_battlefield
local f=config.protected_mode
local g=config.last_days
local h=SuperMapFodderConst.COMPETITION_PHASE
local i,j=a:_getPhaseRange(config.process[1],1)
end
_B(_M,"_getPhaseRange",4965)
function getcountDown(a,b)
local c,d=a:getRoundAndBeiginTime()
local e=a:getCurPhases()
return e.state,e.beginTimeStr,e.endTimeStr
end
function getPageData(a)
local b={}
local c=a:getFightSession()
for d=1,a:getTotalSessionNum()do
local e=c[d]
if e then
b[d]=string.format("%s.%s",e.beginTimeDate.month,e.beginTimeDate.day)
end
end
return b
end
function getOnhookPageData(a)
local b=""
local c=a:getCurPhases()
local d,e=a:getRoundAndBeiginTime()
if c[4]==1 and d>1 then
local f=e+(config.week_battle_day[1]-7)*SECONEDS_DAY
f=g.timeUtil:getDateByTime(f)
b=string.format("%s.%s",f.month,f.day)
end
if c[4]>1 and c[4]<=a:getTotalSessionNum()then
b=a:getPageData()[c[4]-1]
end
return b
end
function getReviveList(a)
local b=a:getCurFightSeesion()
local c=b.beginTimeStr
local d=b.endTimeStr
local e={c}
function _calculateGap(a)
local b={c,d-(config.all_reborn3[1]+config.all_reborn2[1])*60,d-config.all_reborn3[1]*60,d}
local e={config.all_reborn,config.all_reborn2[2],config.all_reborn3[2]}
for f=1,#b-1 do
if a>=b[f]and a<b[f+1]then
return e[f]
end
end
end
function _getReviveTimes(a)
if a>=d then
return
end
a=a+_calculateGap(a)
e[#e+1]=a
_getReviveTimes(a)
end
_getReviveTimes(c)
return e
end end)
_R("game/modules/fodderBattle/enterView/cell/SuperMapEnterReportPersonCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
SuperMapMapProxy=_RM"fodderBattle.enterView.SuperMapEnterProxy"
_B(_M,"ctor",2415,"initLayout",5356,"createTabEvent",4553,"playFightReport",7720,"createTabSound",1327,"setData",6087,"setAtkIsSelfData",8311,"_removeHeadImage",1601,"getAttackerOrDefenderByType",2304,"getVictoryOrDefeatByType",3111,"setHeadImage",6353) end)
_R("game/modules/fodderBattle/enterView/cell/SuperMapEnterReportTeamCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",1015,"initLayout",5360,"setData",6654,"setHeadImage",6869,"_removeHeadImage",2243)
function createTabEvent(a)
local b={}
b["Button_xiangqing"]=function(...)g.moduleManager.open(g.panelNameConst.superMapFodderBattleEnterReportPersonPanel,a.data)end
return b
end
_B(_M,"createTabSound",1981) end)
_R("game/modules/fodderBattle/enterView/cell/SuperMapLegionInfocell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapEnterProxy=_RM"fodderBattle.enterView.SuperMapEnterProxy"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",2351,"setData",6991,"setHeadImage",7012)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_paihang_juntuan_xiangqing_cell_fb")
a:addChild(a.panel)
a.lable_fight=a.panel:getUIByName("Label_zhanli_num")
a.lable_name=a.panel:getUIByName("Label_name")
a.image_Icon=a.panel:getUIByName("Image_iconBg")
g.util.addLabelStrokeHex(a.lable_name,"000000")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabSound",1987,"createEventTable",5899,"dispose",224) end)
_R("game/modules/fodderBattle/enterView/cell/SuperMapOpponentcell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapEnterProxy=_RM"fodderBattle.enterView.SuperMapEnterProxy"
_B(_M,"ctor",2351,"setData",7305,"_createTitle",6874,"initLayout",6774,"createTabSound",1987,"createEventTable",3497,"dispose",224) end)
_R("game/modules/fodderBattle/enterView/cell/SuperMapRankcell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapEnterProxy=_RM"fodderBattle.enterView.SuperMapEnterProxy"
_B(_M,"ctor",2351,"setData",7929,"_createTitle",6874,"initLayout",7273,"createTabSound",1987,"createEventTable",3222,"dispose",224) end)
_R("game/modules/fodderBattle/enterView/cell/SuperMapRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardCell=_RM"fodderBattle.enterView.cell.SuperMapRewardItemCell"
_B(_M,"ctor",1015,"createEventTable",533,"createTabSound",533)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_reward_cell_fb")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._listViewUserAdapter=ListViewWithBaseCellAdapter:new()
a._listViewUserAdapter:regUI(a.ListView_reward,nil,80,5,1)
a._listViewUserAdapter:regCellCreater(a.cellCreater,a)
end
function setData(a,b)
a.data=b
a.Label_place_num:setText(a.data.record.title)
a._listViewUserAdapter:resetData(a.data.rewardList)
end
_B(_M,"cellCreater",4099,"updateCell",2,"dispose",224) end)
_R("game/modules/fodderBattle/enterView/cell/SuperMapRewardItemCell",function(...) module(...,_SM"activity.actVip.ActivityVipItem",_PS)
_B(_M,"ctor",223,"createIcon",6930) end)
_R("game/modules/fodderBattle/enterView/cell/SuperMapScheduleCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1019)
function setData(a,b,c)
super.setData(a,b,c)
a._index=c
a.data=b
a:updateShow()
end
function initlayout(a)
local b=g.baseJsonUI:new("UI_clanContend_64qiangGroup_cell_fb")
b:addEvent(a:createTabEvent())
b:addTouchBeginSoundMap(a:createTabSound())
a:addChild(b)
a.Button_group=b:getUIByName("Button_group")
end
function updateShow(a)a.Button_group:setTitleText(a:getGroupName()..lang("translate_4564"))end
function getGroupName(a)return string.char(64+a._index)end
function createTabEvent(a)
local b={}
b["Button_group"]=function()
a:cellSelectedBySelf()
end
return b
end
function createTabSound(a)
local b={}
b["Button_group"]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
return b
end
function setSelected(a)
if a.isSelect then return end
a.isSelect=true
a.Button_group:setBright(false)
end
function cancelSelected(a)a.isSelect=false a.Button_group:setBright(true)end
_B(_M,"dispose",224) end)
_R("game/modules/fodderBattle/enterView/cell/SuperMapScheduleHeadItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapEnterProxy=_RM"fodderBattle.enterView.SuperMapEnterProxy"
SuperMapFodderConst=_RC"SuperMapFodderConst"
SuperMapTimeUtil=_RM"fodderBattle.enterView.SuperMapTimeUtil"
_B(_M,"dispose",972,"createInstance",239,"_addNote",2,"_removeNote",1097)
function ctor(a)
super.ctor(a)
a._proxy=SuperMapEnterProxy:ins()
a:_initLayout()
a:_addNote()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_champion_promotionheadFrame_cell")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Panel_hero=a.panel:getUIByName("Image_headIcon")
a.Panel_hero:setVisible(false)
a.Image_me=a.panel:getUIByName("Image_me")
a.Image_isWin=a.panel:getUIByName("Image_isWin")
a.Panel_ZDL=a.panel:getUIByName("Panel_ZDL")
a.Label_name=a.panel:getUIByName("Label_name")
a.Image_channel=a.panel:getUIByName("Image_channel")
a.Label_power=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.Panel_ZDL:addChild(a.Label_power)
end
function updateGroupImg(a)
local b=g.databaseManager.clanIconReader:getIconPathById(a.data.icon or 1)
if a.icon then
a.icon:loadTexture(b)
else
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0,0));
a.icon:loadTexture(b)
a.icon:setScale(0.65)
a.icon:setPosition(ccp(-50,-50))
a.panel:addChild(a.icon)
end
end
function setData(a,b,c,d)
a.data=b
if not a.data or g.util:tableIsNil(a.data)then
a.panel:setVisible(false)
return
end
a.panel:setVisible(true)
a.Label_name:setText(a.data.name..".s"..a.data.server%10000)
a:updateGroupImg()
a.Label_power:setText(g.util.dealNumToWanStr(a.data.fight_force))
a.Label_power:setScale(0.8)
local e=g.mainData.superMapFodderData:getSelfGuildInfo()
a.Image_channel:setVisible(false)
a.Image_me:setVisible(a.data.cg_id==e.guildId)
a.Image_isWin:setVisible(false)
end
_B(_M,"isWin",645)
function _goFormation(a)
if not SuperMapTimeUtil:isFodderOpen()then return end
if a.data.isNpc then return end
a._proxy:openMapLegionInfo(a.data)
end
_B(_M,"_creatEventTb",2451,"_creatEventSoundTb",1826) end)
_R("game/modules/fodderBattle/mapView/cells/SuperMapBuildEffectCell",function(...) module(...,_SU"BaseUI",_PS)
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
SuperMapTimeUtil=_RM"fodderBattle.enterView.SuperMapTimeUtil"
_B(_M,"createInstance",239,"ctor",2550,"getProxy",243,"createEventTable",533,"createTabSound",533)
function loadRes(a)
g.assetManager:loadRes("clanContend/clanContend_dabenying1")
g.assetManager:loadRes("clanContend/clanContend_dabenying2")
g.assetManager:loadRes("clanContend/clanContend_fanghuzhao")
g.assetManager:loadRes("clanContend/clanContend_dadou")
g.assetManager:loadRes("clanContend/clanContend_xjmudidi1")
g.assetManager:loadRes("clanContend/clanContend_xjmudidi2")
g.assetManager:loadRes("clanContend/clanContend_shengli")
end
function removeRes(a)
g.assetManager:removeRes("clanContend/clanContend_dabenying1")
g.assetManager:removeRes("clanContend/clanContend_dabenying2")
g.assetManager:removeRes("clanContend/clanContend_fanghuzhao")
g.assetManager:removeRes("clanContend/clanContend_dadou")
g.assetManager:removeRes("clanContend/clanContend_xjmudidi1")
g.assetManager:removeRes("clanContend/clanContend_xjmudidi2")
g.assetManager:removeRes("clanContend/clanContend_shengli")
end
function addNoter(a)
regNotification(g.superMapFodderConst.CC_NOTI_PHASE_CHANGE,a.onPhaseChange,a)
regNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_BEGIN,a.onBattleChange,a)
regNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_END,a.onBattleChange,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a.onStateChange,a)
regNotification(g.superMapFodderConst.CC_PUSH_BUILD_GUILD_CHANGE,a.onBuildListChange,a)
end
function removeNoter(a)
if hasNotification(g.superMapFodderConst.CC_NOTI_PHASE_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_NOTI_PHASE_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_END,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_END,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_BUILD_GUILD_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_BUILD_GUILD_CHANGE,a)
end
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_myEffect")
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
end
_B(_M,"setData",3728,"updateCell",161)
function createSpine(a)
local b=a.itemData:getDb()
local c=b.build_spine
if b.build_spine then
local d=string.format("%s/superMap/%s.json",g.resPathConst.SpineRes,c)
local e=string.format("%s/superMap/%s.atlas",g.resPathConst.SpineRes,c)
a.build_spine=g.spineSpriteManager:_getSpineSprite(d,e,1)
a.Panel_build_spine:addChild(a.build_spine)
a.build_spine:playAnimation("LIHUI",true)
end
end
_B(_M,"onPhaseChange",1855)
function onBattleChange(a)a:refreshFightEffect()end
function onStateChange(a,b)
local c=b.data.uid
local d=b.data.oldSt
local e=b.data.newSt
if d==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH
or e==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH
or e==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK
then
local f=g.mainData.superMapMapFodderData:getUserData()
if c==f.userSelfInfo.BaseUserInfo.Uid then
a:refreshMarchEffect(e)
end
end
end
function onBuildListChange(a,b)
local c=b.data
local d={}
for e,f in ipairs(c)do
if f.add and next(f.add)then
local g=f.add.buildId
local h=f.add.guildId
if h==a.itemData.GuildId and g==a.itemData.BuildId then
a:refreshVictoryEffect()
a:refreshHomeEffect()
end
end
end
end
function refreshSpine(a)
a:refreshHomeEffect()
local b=SuperMapTimeUtil:getcountDown()
a:refreshProEffect(b)
a:refreshFightEffect()
local c=g.mainData.superMapMapFodderData:getUserData()
local d=c.userSelfInfo.BaseUserWarInfo.State
a:refreshMarchEffect(d)
end
_B(_M,"refreshVictoryEffect",6486)
function refreshMarchEffect(a,b)
local c,d=false,false
local e=g.mainData.superMapMapFodderData:getUserData()
local f=g.mainData.superMapMapFodderData:getItemsData()
local h=e.userSelfInfo
local i=h.BaseUserWarInfo.BaseMarch.CurrentBuildId
local j=h.BaseUserWarInfo.BaseMarch.TargetBuildId
if b==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH and j==a.itemData.BuildId then
c=true
d=a.itemData.GuildId==h.BaseUserInfo.GuildId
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
if b==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK and i==a.itemData.BuildId then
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
local c=b==g.superMapFodderConst.COMPETITION_PHASE.PROTECT_PHASE
if c then
if not a.proEffect then
a.proEffect=g.uiEffectUtil:playArmature("clanContend_fanghuzhao","clanContend_fanghuzhao",ccp(0,0),0,a.Panel_baohuzhao,0)
end
else
if a.proEffect then
a.proEffect:removeFromParentAndCleanup(true)
a.proEffect=nil
end
end
a.Panel_baohuzhao:setVisible(c)
end
end
function refreshHomeEffect(a)
a.Panel_dabenying_all:setVisible(false)
a.Panel_dabenyingMy_all:setVisible(false)
if a.itemData:isHomeBuild()and a.itemData.InitGuildId==a.itemData.GuildId and a.itemData.InitGuildId~=0 then
a.guildsData=g.mainData.superMapMapFodderData.guildsData
local b=a.guildsData:getGuildInfoById(a.itemData.GuildId).GuildName or""
local c=a.guildsData:getGuildInfoById(a.itemData.GuildId).ServerId%10000 or""
local d=string.format("%s[s%s]",b,c)
if a.item:isSelfGuild()then
if not a.homeEffectSelf then
a.homeEffectSelf=g.uiEffectUtil:playArmature("clanContend_dabenying1","clanContend_dabenying1",ccp(0,0),0,a.Panel_dabenyingMy,0)
end
a.Panel_dabenyingMy_all:setVisible(true)
a.Panel_dabenying_all:setVisible(false)
a.Label_desMy:setText(d)
else
if not a.homeEffectOther then
a.homeEffectOther=g.uiEffectUtil:playArmature("clanContend_dabenying2","clanContend_dabenying2",ccp(0,0),0,a.Panel_dabenying,0)
end
a.Panel_dabenyingMy_all:setVisible(false)
a.Panel_dabenying_all:setVisible(true)
a.Label_des:setText(d)
end
end
end
_B(_M,"onMapScaling",3770,"disposeEffect",2245,"disposeSpine",1303,"dispose",2533) end)
_R("game/modules/fodderBattle/mapView/cells/SuperMapClickBuildingBattleCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
_B(_M,"ctor",1015)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_click_build_duilie_jiaozhan_fb")
a:addChild(a.panel)
a.Label_right_name=a.panel:getUIByName("Label_right_name")
a.Label_right_tili_num=a.panel:getUIByName("Label_right_tili_num")
a.Label_right_zhanli_num=a.panel:getUIByName("Label_right_zhanli_num")
a.Label_juntuan_right_name=a.panel:getUIByName("Label_juntuan_right_name")
a.Label_right_tili=a.panel:getUIByName("Label_right_tili")
a.Label_right_zhanli=a.panel:getUIByName("Label_right_zhanli")
a.Label_left_name=a.panel:getUIByName("Label_left_name")
a.Label_juntuan_left_name=a.panel:getUIByName("Label_juntuan_left_name")
a.Label_left_zhanli_num=a.panel:getUIByName("Label_left_zhanli_num")
a.Label_left_tili_num=a.panel:getUIByName("Label_left_tili_num")
a.Image_icon_left=a.panel:getUIByName("Image_icon_left")
a.Image_icon_right=a.panel:getUIByName("Image_icon_right")
a.Label_32=a.panel:getUIByName("Label_32")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Image_icon_left"]=function(...)
if a.userSelfInfo.BaseUserInfo.Uid==a.moreDto["left"].cg_uid then
return
end
end
b["Image_icon_right"]=function(...)
if not a.moreDto["right"]or a.userSelfInfo.BaseUserInfo.Uid==a.moreDto["right"].cg_uid then
return
end
end
return b
end
_B(_M,"createTabSound",3381)
function setData(a,b,c)
super.setData(a,b,c)
a.buildInfo=b.buildInfo
a.doBattleBeginArmyDto=b
a.guildsData=g.mainData.superMapMapFodderData.guildsData
a.userData=g.mainData.superMapMapFodderData.userData
a.userSelfInfo=a.userData:getSelfInfo()
a.leftUserData=a.userData:getUserData(a.doBattleBeginArmyDto.AtkUid)
a:setHeadImageLeft()
local d,e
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
if not a._timeLblAdapter then
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_32,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
end
a:addTime()
local i=a.leftUserData.BaseUserInfo
local j=a.guildsData:getGuildInfoById(i.GuildId).GuildName
local k=string.format("%s.s%s",i.RoleName,i.ServerId%10000)
a.Label_left_name:setText(k)
a.Label_left_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(i.Quality)))
a.Label_juntuan_left_name:setText(j)
a.Label_left_zhanli_num:setText(g.util.dealNumToWanStr(i.Power))
a.Label_left_tili_num:setText(a.leftUserData.BaseUserWarInfo.Energy)
a.Label_left_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(i.Quality)))
d=a.leftUserData.BaseUserInfo
a:setMoreData(d,e)
end
_B(_M,"setMoreData",4658,"setMoreDataDto",7409,"setCityHead",6684,"_removeCityHead",2241,"setHeadImageLeft",6977,"setHeadImageRight",6978,"_removeHeadImage",2243,"_removeHeadImageRight",2244)
function addTime(a)
if a._timeLblAdapter then
local b=g.mainData.superMapFodderData:getMatchConfigDB()
local c=g.timeManager:getServerTime()
local d=b.attackEnemy_time
local e=a.doBattleBeginArmyDto.BeginTime+d-c
a.Label_32:setText(g.timeUtil:getTimeString(e))
a._timeLblAdapter:setLessTime(e)
end
end
_B(_M,"_lessTimerChangeFunc",1051,"_lessTimerComplete",168,"removeTime",2120,"dispose",2535) end)
_R("game/modules/fodderBattle/mapView/cells/SuperMapClickBuildingCell1_2",function(...) module(...,_SU"BaseListViewCell",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",1015,"initLayout",6487)
function setData(a,b,c)
super.setData(a,b,c)
a.doBattleBeginArmyDto=b.doBattleBeginArmyDto
a.userData=g.mainData.superMapMapFodderData.userData
a.selfInfo=a.userData:getSelfInfo()
a.userData=g.mainData.superMapMapFodderData.userData
a.leftUserData=a.userData:getUserData(a.doBattleBeginArmyDto.AtkUid)
a:setHeadImageLeft()
a.Image_tishi_left:setVisible(a.doBattleBeginArmyDto.AtkUid==a.selfInfo.BaseUserInfo.Uid)
if not a.doBattleBeginArmyDto:isPvE()then
a.rightUserData=a.userData:getUserData(a.doBattleBeginArmyDto.DefUid)
a:setHeadImageRight()
a.Image_tishi_right:setVisible(a.doBattleBeginArmyDto.DefUid==a.selfInfo.BaseUserInfo.Uid)
else
a.Image_tishi_right:setVisible(false)
end
if not a._timeLblAdapter then
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
end
a:addTime()
end
_B(_M,"_removeCityHead",2241,"setHeadImageLeft",6995,"setHeadImageRight",6996,"_removeHeadImage",2243,"_removeHeadImage2",2244,"addTime",6148,"_lessTimerChangeFunc",1051,"_lessTimerComplete",168,"removeTime",2120,"dispose",2534) end)
_R("game/modules/fodderBattle/mapView/cells/SuperMapClickBuildingCell2_2",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"dispose",970,"ctor",2397,"initLayout",7850)
function createTabEvent(a)
local b={}
b["Button_fight"]=function(...)
local b=function()
g.util:shader(a.Button_fight,1,true)
sendNotification(g.superMapFodderConst.CC_NOTE_GOTO_BATTLE_LIST)
end
a._proxy:sendChallenge(a.userInfo.BaseUserInfo.Uid,b)
end
return b
end
_B(_M,"createTabSound",1941)
function setData(a,b,c)
super.setData(a,b,c)
a.buildInfo=b.buildInfo
a.userInfo=b.user
a.userData=g.mainData.superMapMapFodderData.userData
a.selfInfo=a.userData:getSelfInfo()
a.guildsData=g.mainData.superMapMapFodderData.guildsData
a.Image_tishi:setVisible(a.userInfo.BaseUserInfo.Uid==a.selfInfo.BaseUserInfo.Uid)
a:setHeadImage(a.userInfo.BaseUserInfo)
local d=string.format("%s.s%s",a.userInfo.BaseUserInfo.RoleName,a.userInfo.BaseUserInfo.ServerId%10000)
a.Label_geren_name:setText(d)
local e=a.guildsData:getGuildInfoById(a.userInfo.BaseUserInfo.GuildId).GuildName
a.Label_juntuan_name:setText(e)
a.Label_zhanli_num:setText(g.util.dealNumToWanStr(a.userInfo.BaseUserInfo.Power))
a.Label_tili_num:setText(a.userInfo.BaseUserWarInfo.Energy)
a.Label_geren_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.userInfo.BaseUserInfo.Quality)))
a:setBtnState(a.userInfo.BaseUserInfo,a.userInfo.BaseUserWarInfo)
a:setUserState()
end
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
and c.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK
and a.selfInfo.BaseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK then
a.Button_fight:setTouchEnabled(true)
g.util:shader(a.Button_fight,0,true)
else
a.Button_fight:setTouchEnabled(false)
g.util:shader(a.Button_fight,1,true)
end
end
end
function setUserState(a)
if a.userInfo.BaseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH then
a.Image_zhuangtai:setVisible(true)
a.Image_zhuangtai2:setVisible(false)
elseif a.buildInfo:checkUserIsFight(a.userInfo.BaseUserInfo.Uid)then
a.Image_zhuangtai:setVisible(false)
a.Image_zhuangtai2:setVisible(true)
else
a.Image_zhuangtai:setVisible(false)
a.Image_zhuangtai2:setVisible(false)
end
end
_B(_M,"_removeHeadImage",2243,"setHeadImage",6312) end)
_R("game/modules/fodderBattle/mapView/cells/SuperMapClickBuildingCell_1",function(...) module(...,_SU"BaseListViewCell",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",1015)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_click_build_cell1_fb")
a:addChild(a.panel)
a.Image_tishi_left=a.panel:getUIByName("Image_tishi_left")
a.Image_tishi_right=a.panel:getUIByName("Image_tishi_right")
a.Label_time=a.panel:getUIByName("Label_time")
a.Image_right=a.panel:getUIByName("Image_right")
a.Image_left=a.panel:getUIByName("Image_left")
end
function setData(a,b,c)
super.setData(a,b,c)
a.doBattleBeginArmyDto=b.doBattleBeginArmyDto
a.userData=g.mainData.superMapMapFodderData.userData
a.selfInfo=a.userData:getSelfInfo()
a.userData=g.mainData.superMapMapFodderData.userData
a.leftUserData=a.userData:getUserData(a.doBattleBeginArmyDto.AtkUid)
a:setHeadImageLeft()
a.Image_tishi_left:setVisible(a.doBattleBeginArmyDto.AtkUid==a.selfInfo.BaseUserInfo.Uid)
a.rightUserData=a.userData:getUserData(a.doBattleBeginArmyDto.DefUid)
a:setHeadImageRight()
a.Image_tishi_right:setVisible(a.doBattleBeginArmyDto.DefUid==a.selfInfo.BaseUserInfo.Uid)
if not a._timeLblAdapter then
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
end
a:addTime()
end
_B(_M,"_removeCityHead",2241,"setHeadImageLeft",6995,"setHeadImageRight",6996,"_removeHeadImage",2243,"_removeHeadImage2",2244,"addTime",6148,"_lessTimerChangeFunc",1051,"_lessTimerComplete",168,"removeTime",2120,"dispose",2534) end)
_R("game/modules/fodderBattle/mapView/cells/SuperMapClickBuildingCell_2",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"dispose",970,"ctor",1015)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_click_build_cell2_fb")
a:addChild(a.panel)
a.Image_tishi=a.panel:getUIByName("Image_tishi")
a.Image_tx=a.panel:getUIByName("Image_tx")
end
function setData(a,b,c)
super.setData(a,b,c)
a.userInfo=b.user
a.userData=g.mainData.superMapMapFodderData.userData
a.selfInfo=a.userData:getSelfInfo()
a.Image_tishi:setVisible(a.userInfo.BaseUserInfo.Uid==a.selfInfo.BaseUserInfo.Uid)
a:setHeadImage(a.userInfo.BaseUserInfo)
end
_B(_M,"_removeHeadImage",2243,"setHeadImage",6312) end)
_R("game/modules/fodderBattle/mapView/cells/SuperMapClickBuildingInfoCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"dispose",970,"ctor",2397)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_click_build_duilie_cell_fb")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_geren_name=a.panel:getUIByName("Label_geren_name")
a.Label_juntuan_name=a.panel:getUIByName("Label_juntuan_name")
a.Label_tili_num=a.panel:getUIByName("Label_tili_num")
a.Label_zhanli_num=a.panel:getUIByName("Label_zhanli_num")
a.Image_zhuangtai=a.panel:getUIByName("Image_zhuangtai")
a.Image_zhuangtai2=a.panel:getUIByName("Image_zhuangtai2")
a.Button_battle=a.panel:getUIByName("Button_battle")
a.Image_same=a.panel:getUIByName("Image_same")
a.Image_iconBg=a.panel:getUIByName("Image_iconBg")
end
function setData(a,b,c)
super.setData(a,b,c)
a.userOtherDto=b
a.userData=g.mainData.superMapMapFodderData.userData
a.guildsData=g.mainData.superMapMapFodderData.guildsData
a.userSelfInfo=a.userData:getSelfInfo()
local d=a.userOtherDto.BaseUserInfo
local e=a.userOtherDto.BaseUserWarInfo
local f=string.format("%s.s%s",d.RoleName,d.ServerId%10000)
a.Label_geren_name:setText(f)
local h=a.guildsData:getGuildInfoById(d.GuildId).GuildName
a.Label_juntuan_name:setText(h)
a.Label_zhanli_num:setText(g.util.dealNumToWanStr(d.Power))
a.Label_tili_num:setText(e.Energy)
a.Label_geren_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d.Quality)))
a:setUserState()
a:setBtnState(d,e)
a:setHeadImage(d)
a:setMoreData(d)
end
_B(_M,"setUserState",5316)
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
if not g.mainData.superMapMapFodderData.battleData:checkUserIsFight(e)
and not g.mainData.superMapMapFodderData.battleData:checkUserIsFight(d)
and c.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK
and a.userSelfInfo.BaseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK
and(a.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId==a.userOtherDto.BaseUserWarInfo.BaseMarch.CurrentBuildId
or(a.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentCartId>0
and(a.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentCartId==a.userOtherDto.BaseUserWarInfo.BaseMarch.CurrentCartId and
g.mainData.superMapMapFodderData.fodderData:getFodderData(a.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentCartId).CartState==g.superMapFodderConst.FODDERSTATE.FBCART_MARCH)))
then
a.Button_battle:setTouchEnabled(true)
g.util:shader(a.Button_battle,0,true)
else
a.Button_battle:setTouchEnabled(false)
g.util:shader(a.Button_battle,1,true)
end
end
end
_B(_M,"setHeadImage",6285,"_removeHeadImage",2243,"createTabEvent",7187)
function setMoreData(a,b,c)
a.moreDto={}
a.moreDto.uname=b.RoleName
a.moreDto.utid=b.UtID
a.moreDto.guild_name=a.guildsData:getGuildInfoById(b.GuildId).GuildName
a.moreDto.fight_force=b.Power
a.moreDto.level=b.Level or 0
a.moreDto.htid=b.UtID
a.moreDto.vip=b.Vip or 0
a.moreDto.dress_id=b.DressID
a.moreDto.quality=b.Quality
a.moreDto.avatar_id=b.AvatarID or 0
a.moreDto.title_id=b.TitleID or 0
a.moreDto.server_id=b.ServerId or 0
a.moreDto.cg_uid=b.Uid
a.moreDto.pid=b.Pid or 0
a.moreDto.energy=b.Energy or 0
end
_B(_M,"createTabSound",3379) end)
_R("game/modules/fodderBattle/mapView/cells/SuperMapClickBuildingInfoRangeMapCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
UserEntityVisionManager=_RM"fodderBattle.mapView.mapComponent.route.UserEntityVisionManager"
_B(_M,"dispose",970)
function ctor(a)
super.ctor(a)
a.visionIns=UserEntityVisionManager:ins()
a._proxy=SuperMapMapProxy:ins()
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_click_build_duilie_cell_fb_range")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_geren_name=a.panel:getUIByName("Label_geren_name")
a.Label_juntuan_name=a.panel:getUIByName("Label_juntuan_name")
a.Label_tili_num=a.panel:getUIByName("Label_tili_num")
a.Label_zhanli_num=a.panel:getUIByName("Label_zhanli_num")
a.Image_zhuangtai=a.panel:getUIByName("Image_zhuangtai")
a.Image_zhuangtai2=a.panel:getUIByName("Image_zhuangtai2")
a.Button_battle=a.panel:getUIByName("Button_battle")
a.Image_same=a.panel:getUIByName("Image_same")
a.Image_iconBg=a.panel:getUIByName("Image_iconBg")
end
function setData(a,b,c)
super.setData(a,b,c)
a.userOtherDto=b
a.userData=g.mainData.superMapMapFodderData.userData
a.guildsData=g.mainData.superMapMapFodderData.guildsData
a.userSelfInfo=a.userData:getSelfInfo()
local d=a.userOtherDto.BaseUserInfo
local e=a.userOtherDto.BaseUserWarInfo
local f=string.format("%s.s%s",d.RoleName,d.ServerId%10000)
a.Label_geren_name:setText(f)
local h=a.guildsData:getGuildInfoById(d.GuildId).GuildName
a.Label_juntuan_name:setText(h)
a.Label_zhanli_num:setText(g.util.dealNumToWanStr(d.Power))
a.Label_tili_num:setText(e.Energy)
a.Label_geren_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d.Quality)))
a:setUserState()
a:setBtnState(d,e)
a:setHeadImage(d)
a:setMoreData(d,e)
end
_B(_M,"setUserState",5316)
function setBtnState(a,b,c)
a.Button_battle:setVisible(false)
a.Image_same:setVisible(false)
local d=a.userSelfInfo.BaseUserInfo.Uid
local e=b.Uid
local f=a.userOtherDto.BaseUserWarInfo.BaseMarch.CurrentBuildId
if a.userSelfInfo.BaseUserInfo.Uid==b.Uid then
return
end
if a.userSelfInfo.BaseUserInfo.GuildId==b.GuildId then
a.Image_same:setVisible(true)
else
a.Button_battle:setVisible(true)
local h=a.visionIns:isInVisionUid(d,f)
local i=not g.mainData.superMapMapFodderData.battleData:checkUserIsFight(e)
local j=not g.mainData.superMapMapFodderData.battleData:checkUserIsFight(d)
local k=c.State==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK or c.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH
if i and j and k and h then
a.Button_battle:setTouchEnabled(true)
g.util:shader(a.Button_battle,0,true)
else
a.Button_battle:setTouchEnabled(false)
g.util:shader(a.Button_battle,1,true)
end
end
end
_B(_M,"setHeadImage",6285,"_removeHeadImage",2243,"createTabEvent",7187)
function setMoreData(a,b,c)
a.moreDto={}
a.moreDto.uname=b.RoleName
a.moreDto.utid=b.UtID
a.moreDto.guild_name=a.guildsData:getGuildInfoById(b.GuildId).GuildName
a.moreDto.fight_force=b.Power
a.moreDto.level=b.Level or 0
a.moreDto.htid=b.UtID
a.moreDto.vip=b.Vip or 0
a.moreDto.dress_id=b.DressID
a.moreDto.quality=b.Quality
a.moreDto.avatar_id=b.AvatarID or 0
a.moreDto.title_id=b.TitleID or 0
a.moreDto.server_id=b.ServerId or 0
a.moreDto.cg_uid=b.Uid
a.moreDto.pid=b.Pid or 0
a.moreDto.energy=c.Energy or 0
end
_B(_M,"createTabSound",3379) end)
_R("game/modules/fodderBattle/mapView/cells/SuperMapEnemyAttackCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"dispose",970)
function ctor(a)
super.ctor(a)
a.builderData=g.mainData.superMapMapFodderData.builderData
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
if e.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH then
a.Label_zhuangtai:setText(lang("translate_3629"))
else
a.Label_zhuangtai:setText(lang("translate_3630"))
end
local h=g.databaseManager.superMapFodderCityReader:getRowById(e.BaseMarch.TargetBuildId)
a.Label_mubiao:setText(h.city_name)
a.BuildId=e.BaseMarch.TargetBuildId
a:setHeadImage(d)
end
_B(_M,"setHeadImage",6869,"_removeHeadImage",2243)
function createTabEvent(a)
local b={}
b["Button_chakan"]=function(...)
local b=a.builderData:getItemTableByBuildId(a.BuildId)
sendNotification(g.superMapFodderConst.CC_SET_LOCALIZATION,{coor=b.coor})
g.moduleManager.close(g.panelNameConst.superMapEnemyAttackPanel)
end
return b
end
_B(_M,"createTabSound",1925) end)
_R("game/modules/fodderBattle/mapView/cells/SuperMapFightReportPersonCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"ctor",2415,"initLayout",5356,"createTabEvent",4553,"playFightReport",7720,"createTabSound",1327,"setData",6087,"setAtkIsSelfData",8311,"_removeHeadImage",1601,"getAttackerOrDefenderByType",2304,"getVictoryOrDefeatByType",3111,"setHeadImage",6353) end)
_R("game/modules/fodderBattle/mapView/cells/SuperMapFightReportTeamCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",1015,"initLayout",5360,"setData",6654,"setHeadImage",6869,"_removeHeadImage",2243)
function createTabEvent(a)
local b={}
b["Button_xiangqing"]=function(...)g.moduleManager.open(g.panelNameConst.superMapFodderBattleFightReportPersonPanel,a.data)end
return b
end
_B(_M,"createTabSound",1981) end)
_R("game/modules/fodderBattle/mapView/cells/SuperMapItemInfoCell",function(...) module(...,_SU"BaseUI",_PS)
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
SuperMapTimeUtil=_RM"fodderBattle.enterView.SuperMapTimeUtil"
_B(_M,"createInstance",239,"ctor",2550,"getProxy",243,"createEventTable",533,"createTabSound",533,"loadRes",2,"removeRes",2,"addNoter",2,"removeNoter",2)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_city_fb")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.Label_cityName=a.panel:getUIByName("Label_cityName")
a.Label_info=a.panel:getUIByName("Label_info")
a.ProgressBar_xue=a.panel:getUIByName("ProgressBar_xue")
a.Label_xue=a.panel:getUIByName("Label_xue")
a.Image_xuebg=a.panel:getUIByName("Image_xuebg")
a.Label_cityInfo=a.panel:getUIByName("Label_cityInfo")
end
function setData(a,b)
a.item=b.item
a.userData=g.mainData.superMapMapFodderData.userData
a.guildsData=g.mainData.superMapMapFodderData.guildsData
a:initCell()
a:updateCell()
end
function initCell(a)
a.Label_cityName:setVisible(false)
a.Label_info:setVisible(false)
a.ProgressBar_xue:setVisible(false)
a.Label_xue:setVisible(false)
a.Image_xuebg:setVisible(false)
end
function updateCell(a)
if a.item:isHomeBuild()then
a:updateCityInfo()
elseif a.item:isBranchBuild()then
a:updateBranchInfo()
elseif a.item:isItemBuild()then
a:updateItemInfoBuild()
end
end
_B(_M,"updateItemInfoBuild",4867,"updateBranchInfo",4867)
function updateCityInfo(a)
local b=a.guildsData:getSelfGuildInfo()
local c=a.guildsData:getEnemyGuildInfo()
local d=a.item:getItemId()
local e=""
if b.buildId==d then
a.Label_cityInfo:setColor(ccc3(60,205,70))
local f=b.GuildName or""
local g=b.ServerId%10000 or""
e=string.format("%s[s%s]",f,g)
else
a.Label_cityInfo:setColor(ccc3(244,0,0))
local h=c.GuildName or""
local i=c.ServerId%10000 or""
e=string.format("%s[s%s]",h,i)
end
a.Label_cityInfo:setVisible(true)
a.Label_cityInfo:setText(e)
end
_B(_M,"dispose",1684) end)
_R("game/modules/fodderBattle/mapView/cells/SuperMapMapCarUsedItemcell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
function ctor(a)
a._proxy=SuperMapMapProxy:ins()
a:initLayout()
super.ctor(a)
end
function setData(a,b,c)
super.setData(a,b)
a.Image_choose:setVisible(b.CartId==a._proxy.selectCarId)
a.Label_car_name:setText(b.BaseMarch:getFodderName())
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_mainMessage_itemCar_cell_fb")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabSound(a)
local b={}
b["Panel_20"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Panel_20"]=function()
a._proxy.selectCarId=a.data.CartId
sendNotification(g.superMapFodderConst.CC_NOTE_MESSAGE_ITEM_CAR_SELECT)
end
return b
end
_B(_M,"dispose",224) end)
_R("game/modules/fodderBattle/mapView/cells/SuperMapMapUsedItemcell",function(...) module(...,_SU"BaseListViewCell",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a)
a:initLayout()
a:initTimer()
super.ctor(a)
end
function setData(a,b,c)
super.setData(a,b)
local d=b.ItemDb
a.data=b.ItemBaseInfo
a.Image_time:setVisible(d.item_type2==2)
a.Image_huihe:setVisible(d.item_type2==3 or d.item_type==5)
local e=d.item_icon
a.Image_time_icon:loadTexture(string.format("jsonUI/uiSource/fodderBattle/%s.png",e))
a.Image_huihe_icon:loadTexture(string.format("jsonUI/uiSource/fodderBattle/%s.png",e))
for f=1,5 do
a[string.format("Image_line%d",f)]:setVisible(false)
a[string.format("Image_end%d",f)]:setVisible(false)
end
for h=1,d.item_effect_num do
a[string.format("Image_line%d",h)]:setVisible(true)
a[string.format("Image_end%d",h)]:setVisible(a.data.UseNum>=h)
end
local i=0
if d.item_time then
i=d.item_time+a.data.UseTime-g.timeManager:getServerTime()
end
print("time=========",i)
if a._timeLblAdapter then
a._timeLblAdapter:setLessTime(i)
end
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_mainMessage_cell_fb")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.Image_time_icon:setScale(0.7)
a.Image_huihe_icon:setScale(0.7)
end
function initTimer(a)
a:removeTime()
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(g.timeManager:getServerTime())
end
function _lessTimerChangeFunc(a,b)local c=""return(c..g.timeUtil:getTimeString(b))end
_B(_M,"_lessTimerComplete",2,"removeTime",2120,"createTabSound",533,"createEventTable",533,"dispose",998) end)
_R("game/modules/fodderBattle/mapView/cells/SuperMapRangeMapEnemyCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
function ctor(a)
a:initLayout()
a._proxy=SuperMapMapProxy:ins()
super.ctor(a)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fodder_enemy_cell")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Image_head"]=function()
local b=a.data.BaseUserInfo
a.moreDto={}
a.moreDto.uname=b.RoleName
a.moreDto.utid=b.UtID
a.moreDto.fight_force=b.Power
a.moreDto.level=b.Level or 0
a.moreDto.htid=b.UtID
a.moreDto.vip=b.Vip or 0
a.moreDto.dress_id=b.DressID
a.moreDto.quality=b.Quality
a.moreDto.avatar_id=b.AvatarID or 0
a.moreDto.title_id=b.TitleID or 0
a.moreDto.server_id=b.ServerId or 0
a.moreDto.cg_uid=b.Uid
a.moreDto.pid=b.Pid or 0
a.moreDto.energy=a.data.BaseUserWarInfo.Energy or 0
a._proxy:openUserFormationInfo(a.moreDto)
end
return b
end
function createTabSound(a)
local b={}
b["Image_head"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function setData(a,b,c)
super.setData(a,b,c)
a.data=b
a:initCell()
end
function initCell(a)a:setHeadIcon()a:setHeadFrame()end
_B(_M,"setHeadFrame",2)
function setHeadIcon(a)
local b=a.data.BaseUserInfo:getHeadIcon()or"pj_nanzhu"
b=b..".png"
if b then
a.Image_icon:loadTexture(b,1)
end
end
_B(_M,"dispose",998) end)
_R("game/modules/fodderBattle/mapView/cells/SuperMapRankCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapProxy=_RM"fodderBattle.SuperMapProxy"
FormationProxy=_RM("formation.FormationProxy"):ins()
HeroFormationInfo=_RS"heroOther.HeroFormationInfo"
SuperMapEnterProxy=_RM"fodderBattle.enterView.SuperMapEnterProxy"
HeadIcon=_RU"headIcon.headIcon"
_lst_is_send=nil
_B(_M,"dispose",976,"ctor",8361,"setData",4317,"_refreshContent",7535,"getTexturePath",2045,"getRankIconPath",2044,"getContentPanel",734,"refreshContent",8373,"setHeadImage",6967,"_removeHeadImage",2243,"clearData",134)
function headHanlder(a)
if a.proxy.rankTabIndex==1 then
a.enterProxy:openMapLegionInfo(a.data)
elseif a.proxy.rankTabIndex==2 then
a.userData=g.mainData.superMapMapFodderData.userData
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
_B(_M,"onGetFormation",5782,"setSelected",1641,"cancelSelected",1640,"bgHandler",7192,"createTabSound",1987,"createEventTable",4207,"getGuideBtn",43,"regGuideNextStepCb",562,"guideNextStep",2117) end)
_R("game/modules/fodderBattle/mapView/cells/SuperMapRanklistTabCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapProxy=_RM"fodderBattle.SuperMapProxy"
_B(_M,"ctor",4616,"init",6387,"setSelected",3787,"cancelSelected",3788,"setData",4316,"btnHandler",2955,"createEventTable",2629,"createTabSound",1958) end)
_R("game/modules/fodderBattle/mapView/cells/SuperMapRewardViewCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapProxy=_RM"fodderBattle.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRewardViewItemCell=_RM"fodderBattle.mapView.cells.SuperMapRewardViewItemCell"
_B(_M,"ctor",3058,"initLayout",3439,"setData",4226,"initList",4838,"_cellBenefitCreater",4097,"_refreshContent",6922) end)
_R("game/modules/fodderBattle/mapView/cells/SuperMapRewardViewItemCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",223,"setData",2506)
function createIcon(a,b)
if a._icon==nil then
local c=g.priceTypeConst.TYPE_4
a._icon=g.priceIconFactory:createIconByTable(b,c,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a._icon)
a._icon:setPosition(ccp(0,0))
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b,false)
end
end
_B(_M,"dispose",3070) end)
_R("game/modules/fodderBattle/mapView/cells/SuperMapTaskCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapProxy=_RM"fodderBattle.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRewardViewItemCell=_RM"fodderBattle.mapView.cells.SuperMapRewardViewItemCell"
_B(_M,"ctor",3059,"initlayout",7063,"setData",6974,"initList",4838,"_cellBenefitCreater",4097)
function createTabEvent(a)
local b={}
b["Button_battle"]=function()
local b=function()
g.rewardManager:addRewardsByFixTb(a.data["task_reward_item"],false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.data["task_reward_item"])
a:setBtnState()
end
a.proxy:recvTaskReward(a.data["id"],b)
end
return b
end
_B(_M,"createTabSound",1316,"setBtnState",7337) end)
_R("game/modules/fodderBattle/mapView/mapAlgo/route/PathTargetBuilder",function(...) module(...,seeall("lib.Class"),_PS)
PathTargetStrategyBase=_RM"fodderBattle.mapView.mapAlgo.route.PathTargetStrategyBase"
PathTargetHexStrategy=_RM"fodderBattle.mapView.mapAlgo.route.PathTargetHexStrategy"
function ctor(a,b)
a.mapIns=b and b.mapIns
if b and b.strategy then
a:setStrategy(b.strategy)
end
end
function setStrategy(a,b)a.strategy=b end
function setMapIns(a,b)
a.mapIns=b
if a.strategy and a.strategy.setMapIns then
a.strategy:setMapIns(b)
end
end
function build(a,b)
if not a.strategy then
error("PathTargetBuilder strategy not set")
end
return a.strategy:build(b)
end end)
_R("game/modules/fodderBattle/mapView/mapAlgo/route/PathTargetHexStrategy",function(...) module(...,seeall("lib.Class"),_PS)
PathTargetStrategyBase=_RM"fodderBattle.mapView.mapAlgo.route.PathTargetStrategyBase"
function ctor(a,b)a.mapIns=b.mapIns a.baseMapIns=a.mapIns:getMap()end
function build(a,b)
local c={}
for d,e in ipairs(b)do
c[d]=a:_coorIdToWorldPos(e)
end
local f=a:_buildEdgeMidTargets(b,c)
return c,f
end
function _buildEdgeMidTargets(a,b,c)
local d={}
for e,f in ipairs(c)do
local g=b[e]
local h=b[e+1]
local i=c[e+1]
if h and i then
d[e]=a:_getEdgeMidPos(g,h,f,i)
else
d[e]=f
end
end
for j,k in ipairs(d)do
print(string.format("PathTargetHexStrategy: targets[%d]: x=%s, y=%s",j,tostring(k.x),tostring(k.y)))
end
return d
end
function _getEdgeMidPos(a,b,c,d,e)
local f=a.baseMapIns and a.baseMapIns.getTilePSize and a.baseMapIns:getTilePSize()
if not(f and d and e)then
return e or d
end
local g=a:_getHexEdgeMidPoints(d,f)
local h=a:_getNeighborDirByCenters(d,e,f)
local i=g[h]
return i or e
end
function _getHexEdgeMidPoints(a,b,c)
local d,e=c.width,c.height
local f=d/2
local g={
ccp(f*math.cos(math.rad(0)),f*math.sin(math.rad(0))),
ccp(f*math.cos(math.rad(60)),f*math.sin(math.rad(60))),
ccp(f*math.cos(math.rad(120)),f*math.sin(math.rad(120))),
ccp(f*math.cos(math.rad(180)),f*math.sin(math.rad(180))),
ccp(f*math.cos(math.rad(240)),f*math.sin(math.rad(240))),
ccp(f*math.cos(math.rad(300)),f*math.sin(math.rad(300))),
}
print("=== Flat-Top Hexagon Vertices (Counter-clockwise) ===")
print(string.format("outerRadius: %.2f",f))
local h={"1.E","2.NE","3.NW","4.W","5.SW","6.SE"}
local i={0,60,120,180,240,300}
for j,k in ipairs(g)do
print(string.format("%s(%d°): (%.2f, %.2f)",h[j],i[j],k.x,k.y))
end
print("===================================")
local l={
NE=ccpMidpoint(g[1],g[2]),
N=ccpMidpoint(g[2],g[3]),
NW=ccpMidpoint(g[3],g[4]),
SW=ccpMidpoint(g[4],g[5]),
S=ccpMidpoint(g[5],g[6]),
SE=ccpMidpoint(g[6],g[1]),
}
local m={}
for n,o in pairs(l)do
m[n]=ccpAdd(b,o)
end
for p,q in pairs(m)do
print(string.format("edgeMids[%s]: x=%s, y=%s",tostring(p),tostring(q.x),tostring(q.y)))
end
return m
end
function _getNeighborDirByCenters(a,b,c,d)
local e=c.x-b.x
local f=c.y-b.y
if e==0 then
if f>0 then
return"N"
elseif f<0 then
return"S"
end
elseif f==0 then
if e>0 then
return"E"
elseif e<0 then
return"W"
end
else
if e>0 and f>0 then
return"NE"
elseif e>0 and f<0 then
return"SE"
elseif e<0 and f>0 then
return"NW"
elseif e<0 and f<0 then
return"SW"
end
end
end
function _coorIdToWorldPos(a,b)
local c=g.tiledUtil:simplreKeyToCoor(b)
if not a.mapIns then
return ccp(0,0)
end
if a.baseMapIns and a.baseMapIns.convertCoorGToP then
return a.baseMapIns:convertCoorGToP(c,ccp(0,0),true)
end
local d=a.baseMapIns.getTilePos and a.baseMapIns:getTilePos(b)
if not d then
return ccp(0,0)
end
local e=(a.baseMapIns.getFixedOffset and a.baseMapIns:getFixedOffset())or ccp(0,0)
local f=a.baseMapIns.getTilePSize and a.baseMapIns:getTilePSize()
if f then
return ccp(d.x+e.x+f.width*0.5,d.y+e.y+f.height*0.5)
end
return ccp(d.x+e.x,d.y+e.y)
end end)
_R("game/modules/fodderBattle/mapView/mapAlgo/route/PathTargetStrategyBase",function(...) module(...,seeall("lib.Class"),_PS)
function build(a,b)error("PathTargetStrategyBase.build must be overridden")end end)
_R("game/modules/fodderBattle/mapView/mapComponent/SuperMapBtnsItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapProxy=_RM"fodderBattle.SuperMapProxy"
SuperMapTimeUtil=_RM"fodderBattle.enterView.SuperMapTimeUtil"
SuperMapFodderConst=_RC"SuperMapFodderConst"
_B(_M,"createInstance",239,"dispose",973,"ctor",5091)
function _addNoter(a)
regNotification(g.superMapFodderConst.CC_NOTE_MAP_TASK_RP,a.setTaskRpState,a)
end
_B(_M,"_removeNoter",2834)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fight_main_cell1_fb")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.sx,a.sy=a:getPosition()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setTaskRpState",1625)
function setCurPhase(a,b,c,d)
if b==SuperMapFodderConst.COMPETITION_PHASE.COMPETITION_PREPARE then
a.Button_paihang:setVisible(false)
a.Button_zhanbao:setVisible(false)
elseif b==SuperMapFodderConst.COMPETITION_PHASE.PROTECT_PHASE or b==SuperMapFodderConst.COMPETITION_PHASE.CONFUSED_PHASE then
a.Button_paihang:setVisible(true)
a.Button_zhanbao:setVisible(true)
else
a:isShow(false)
end
end
function createTabEvent(a)
local b={}
b["Button_buzhen"]=function(...)g.moduleManager.open(g.sceneNameConst.formationScene,nil,true)end
b["Button_paihang"]=function(...)g.moduleManager.open(g.panelNameConst.superMapFodderBattleRankPanel)end
b["Button_zhanbao"]=function(...)g.moduleManager.open(g.panelNameConst.superMapFodderBattleFightReportTeamPanel)end
b["Button_jiangli"]=function(...)g.moduleManager.open(g.panelNameConst.superMapFodderBattleRewardViewPanel)end
b["Button_guize"]=function(...)g.moduleManager.open(g.panelNameConst.introductionPanel,164)end
b["Button_task"]=function(...)g.moduleManager.open(g.panelNameConst.superMapFodderBattleTaskPanel)end
return b
end
_B(_M,"createTabSound",5609,"isShow",1343,"moveHide",6291) end)
_R("game/modules/fodderBattle/mapView/mapComponent/SuperMapBuilderEffectCpt",function(...) module(...,_SU"BaseUI",_PS)
SuperMapBuildEffectCell=_RM"fodderBattle.mapView.cells.SuperMapBuildEffectCell"
_B(_M,"ctor",2671,"initData",2765,"initCpt",150,"refreshCpt",2,"initEffectCell",7497,"onMapScaling",3644,"clearEffectNodes",3982,"dispose",977) end)
_R("game/modules/fodderBattle/mapView/mapComponent/SuperMapChallengeTipsItem",function(...) module(...,_SU"BaseUI",_PS)HeadIcon=require"ui.headIcon.headIcon"
_B(_M,"dispose",2531)
function ctor(a)super.ctor(a)a:initLayout()a.isPaly=false a.palyTab={}a:addNoter()a:loadRes()end
function loadRes(a)g.assetManager:loadRes"common/fodderBattle_jiantou"end
function removeRes(a)g.assetManager:removeRes"common/fodderBattle_jiantou"end
function addNoter(a)regNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_BEGIN,a.battleBeginPaly,a)end
function removeNoter(a)removeNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)end
function battleBeginPaly(a,b)local c=b.data if c.DefUid==0 then return end a.userData=g.mainData.superMapMapFodderData.userData a.userSelfInfo=a.userData:getSelfInfo()if a.userSelfInfo.BaseUserInfo.Uid==c.DefUid and c.BattleType==1 then table.insert(a.palyTab,c)if not a.isPaly and a.palyTab[1]~=nil then a:palyNext()end end end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_clanContend_fodder_challenged"a:addChild(a.panel)a:initWidgetVariables(a.panel)a.Panel_1:setVisible(false)end
_B(_M,"palyNext",4450)
function setInfoData(a,b)if b.DefUid==nil then return end a.Panel_1:setVisible(true)a:_removeHeadImage()a.DefUid=b.DefUid a.AtkUid=b.AtkUid a.userData=g.mainData.superMapMapFodderData.userData local c,d=a.userData:getUserData(a.DefUid),a.userData:getUserData(a.AtkUid)a.headImage1=a:getHeadImageByData(d.BaseUserInfo)a.headImage2=a:getHeadImageByData(c.BaseUserInfo)a.Image_enemyIcon:addChild(a.headImage1)a.Image_meIcon:addChild(a.headImage2)a.Label_name:setText(string.format("%s.s%s",d.BaseUserInfo.RoleName,d.BaseUserInfo.ServerId%10000))end
_B(_M,"_removeHeadImage",4448,"getHeadImageByData",5663,"setHeadImage",6160)
function palyEffect(a)a.isPaly=true a.Panel_effect:stopAllActions()AudioEngine.playEffectByID(1000017)g.uiEffectUtil:playArmatureOnce("fodderBattle_jiantou",nil,ccp(0,0),1,a.Panel_effect,0)g.uiEffectUtil:playScaleToAndFadeInThenScaleTo(a.Panel_effect,1,8,.1,1.1,15,1)g.uiEffectUtil:playScaleToAndFadeOutThenScaleTo(a.Panel_effect,70,75,1,1.1,84,0)g.util:performWithDelay(a.Panel_effect,function()a.isPaly=false a.Panel_1:setVisible(false)a:palyNext()end,1.2)end
_B(_M,"createInstance",239) end)
_R("game/modules/fodderBattle/mapView/mapComponent/SuperMapChatItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapFodderConst=_RC"SuperMapFodderConst"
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
_B(_M,"createInstance",239)
function dispose(a)removeNotification(g.noteConst.CHAT_SUPER_MAP_MSG,a)super.dispose(a)end
function ctor(a)
super.ctor(a)
a:setPosition(ccp(0,-10))
a.isShowItem=true
a.chatTime=0
ChatProxy:fodderBattleGet(function()
a:initPanel()
end)
end
function initPanel(a)
a:initLayout()
local b=ChatProxy._fodderBattleData or{}
local c=nil
for d=#b,1,-1 do
if b[d]and b[d].message.type~=g.chatConst.CS_FREIGHT_MSG then
c=b[d]
break
else
end
end
a:setChatInfo(c)
regNotification(g.noteConst.CHAT_SUPER_MAP_MSG,a.onReceiveMainMSG,a)
end
function setCurPhase(a,b,c,d)
if b==SuperMapFodderConst.COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE then
a:isShow(false)
else
a:isShow(true)
end
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fight_main_cell4_fb")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.sx,a.sy=a:getPosition()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function onReceiveMainMSG(a,b)
local c=b.data.data
local d=c.message.channel
if d==g.chatConst.CHAT_TAB_FODDER_BATTLE then
local e=g.timeManager:getServerTime()
if e-a.chatTime>1 then
a.chatTime=e
a:setChatInfo(c)
end
end
end
_B(_M,"setChatInfo",6872,"setMessage",8009)
function createTabEvent(a)
local b={}
b["Image_liaotian_bg"]=function()g.moduleManager.open(g.panelNameConst.chatPanel,{channel=g.chatConst.CHAT_TAB_FODDER_BATTLE})end
return b
end
_B(_M,"createTabSound",1989,"isShow",1343,"moveHide",6294) end)
_R("game/modules/fodderBattle/mapView/mapComponent/SuperMapClickTiledCpt",function(...) module(...,_SU"BaseUI",_PS)
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
SuperMapTimeUtil=_RM"fodderBattle.enterView.SuperMapTimeUtil"
_B(_M,"createInstance",239)
function ctor(a,b)
super.ctor(a,b)
a:initLayout()
a:initData(b)
a:initCpt()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_avatar_fb")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Button_detail"]=function()
local b=g.mainData.superMapMapFodderData:getUserData()
local c=b:getSelfBaseUserWarInfo()
local d=c.State
if d==g.superMapFodderConst.EGuildWarUserState.GWUS_WATCH or d==g.superMapFodderConst.EGuildWarUserState.GWUS_DEAD or d==g.superMapFodderConst.EGuildWarUserState.GWUS_GAME_OVER then
g.alertSuspend:showAlert(lang("ui_4290"))
return
end
a.phase,a.startTime,a.countTime=SuperMapTimeUtil:getcountDown()
if a.phase==g.superMapFodderConst.COMPETITIONFB_STATE.SPECTATE then
g.alertSuspend:showAlert(lang("translate_4563"))
return
end
g.moduleManager.open(g.panelNameConst.superMapFodderBattleClickBuildingInfoRangeMapPanel,{coorId=a.destCoorDto.coorId,tabId=1,isCoor=true})
end
b["Button_go"]=function()
local b=a._proxy:checkGoToTile(a.destCoorDto)
if not b then return end
local c=g.mainData.superMapMapFodderData.userData
local d=c.userSelfInfo.BaseUserInfo.Uid
local e=c.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId
a._proxy:sendMoveToTile(d,a.destCoorDto,a.mapScene)
a:setVisible(false)
end
return b
end
function createTabSound(a)
local b={}
b["Button_detail"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_go"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"initData",3725)
function setData(a,b)a.destCoorDto=b.destCoorDto end
_B(_M,"initCpt",2,"refreshCpt",2,"dispose",224) end)
_R("game/modules/fodderBattle/mapView/mapComponent/SuperMapItemInfoCpt",function(...) module(...,_SU"BaseUI",_PS)
SuperMapItemInfoCell=_RM"fodderBattle.mapView.cells.SuperMapItemInfoCell"
_B(_M,"ctor",3843,"loadRes",2,"removeRes",2,"addNoter",2,"removeNoter",2,"initData",2766,"initCpt",151)
function initItemInfo(a)
for b,c in pairs(a.builderItems)do
if c:isHomeBuild()or c:isBranchBuild()or c:isItemBuild()then
local d={
item=c,
}
local e=SuperMapItemInfoCell:new()
e:setData(d)
local f=c:getTileObjectDto()
local g=a.smTiledMapIns:getMap():convertCoorGToP(f.mapCoorDto.coor,ccp(0,0),true)
if not g then
g=ccp(c:getPosition())
end
local h=e:getSize()
e:setPosition(ccp(g.x-h.width/2,g.y))
a:addChild(e)
a.itemInfoNodes[b]=e
end
end
end
_B(_M,"clearItemInfoNodes",3983,"dispose",2532) end)
_R("game/modules/fodderBattle/mapView/mapComponent/SuperMapMainMessageItem",function(...) PICKSTATE={
GO_PICK=1,
MARCH=2,
PICK=3,
PICKING=4,
USED=5
}
module(...,_SU"BaseUI",_PS)
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapMapUsedItemcell=_RM"fodderBattle.mapView.cells.SuperMapMapUsedItemcell"
SuperMapMapCarUsedItemcell=_RM"fodderBattle.mapView.cells.SuperMapMapCarUsedItemcell"
SuperMapTimeUtil=_RM"fodderBattle.enterView.SuperMapTimeUtil"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
function ctor(a,b,c)
super.ctor(a,b,c)
a.data=c or{}
a._proxy=SuperMapMapProxy:ins()
a:_initData(b)
a:initLayout()
a:initTimer()
a:addNoter()
a:updateUsedItem()
a:updateItemIcon()
a:updateAliveNum()
end
function removeNoter(a)
removeNotification(g.superMapFodderConst.CC_NOTE_MESSAGE_ITEM_LIMIT,a)
removeNotification(g.superMapFodderConst.CC_NOTE_MESSAGE_ITEM_CAR_SELECT,a)
removeNotification(g.superMapFodderConst.CC_PUSH_USER_MARCH_CHANGE,a)
removeNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a)
removeNotification(g.superMapFodderConst.CC_PUSH_ITEM_USE_SUCCESS_EVENT,a)
removeNotification(g.superMapFodderConst.CC_PUSH_ITEM_PICK_SUCCESS_EVENT,a)
removeNotification(g.superMapFodderConst.CC_PUSH_ITEM_DROP_SUCCESS_EVENT,a)
removeNotification(g.superMapFodderConst.CC_PUSH_ITEM_APPEAR_EVENT,a)
removeNotification(g.superMapFodderConst.CC_PUSH_ITEM_START_PICK_EVENT,a)
removeNotification(g.superMapFodderConst.CC_PUSH_USER_MARCH_CANCEL,a)
removeNotification(g.superMapFodderConst.CC_PUSH_CAR_ACCOUNT,a)
removeNotification(g.superMapFodderConst.CC_PUSH_ITEM_USE_SHOW_EVENT,a)
removeNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,a)
removeNotification(g.superMapFodderConst.CC_PUSH_CART_PATH_CHANGE,a)
removeNotification(g.superMapFodderConst.CC_PUSH_MARCH_RATE_CHANGE,a)
removeNotification(g.superMapFodderConst.CC_PUSH_CART_OCCUPYINFO,a)
end
function addNoter(a)
regNotification(g.superMapFodderConst.CC_NOTE_MESSAGE_ITEM_LIMIT,a.updateUsedItem,a)
regNotification(g.superMapFodderConst.CC_NOTE_MESSAGE_ITEM_CAR_SELECT,a.updateSelectItem,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_MARCH_CHANGE,a.updateMarchState,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_MARCH_CANCEL,a.updateCancelMarch,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a.updateAliveNum,a)
regNotification(g.superMapFodderConst.CC_PUSH_ITEM_USE_SHOW_EVENT,a.updateUsedItemMsg,a)
regNotification(g.superMapFodderConst.CC_PUSH_ITEM_PICK_SUCCESS_EVENT,a.updateItemState,a)
regNotification(g.superMapFodderConst.CC_PUSH_ITEM_DROP_SUCCESS_EVENT,a.onDropItem,a)
regNotification(g.superMapFodderConst.CC_PUSH_ITEM_APPEAR_EVENT,a.appearItemTip,a)
regNotification(g.superMapFodderConst.CC_PUSH_ITEM_START_PICK_EVENT,a.setItemState,a)
regNotification(g.superMapFodderConst.CC_PUSH_CAR_ACCOUNT,a.doActionCarTimeTip,a)
regNotification(g.superMapFodderConst.CC_PUSH_ITEM_USE_SUCCESS_EVENT,a.updateUsedItem,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,a.OnMarchArrive,a)
regNotification(g.superMapFodderConst.CC_PUSH_CART_PATH_CHANGE,a.carMarchChange,a)
regNotification(g.superMapFodderConst.CC_PUSH_MARCH_RATE_CHANGE,a.updateMarchState,a)
regNotification(g.superMapFodderConst.CC_PUSH_CART_OCCUPYINFO,a.updateSelectItem,a)
end
function hideUI(a)
a.Panel_item_useTips:setVisible(false)
a.Panel_banchesuo_useTips:setVisible(false)
for b,c in pairs(a.pickList)do
c=false
end
end
function setItemState(a,b)
local c=b.data
if a.itemID==c.ItemBaseInfo.ItemId then
a.state=PICKSTATE.PICKING
a:pickButtonState()
end
end
function onDropItem(a,b)a.Panel_item_useTips:setVisible(false)end
function appearItemTip(a,b)
a.Panel_item_show:setVisible(true)
a.Panel_item_show:stopAllActions()
local c=b.data.newItemInfo.ItemTpl
local d=g.databaseManager.superMapFodderBattleItemReader:getRowById(c)
a.Label_item_show:setText(string.format(lang("translate_4601"),d.item_name))
a.Image_itemShow_icon:loadTexture(string.format("jsonUI/uiSource/fodderBattle/%s.png",d.item_icon))
local e=CCArray:create()
e:addObject(CCDelayTime:create(3))
e:addObject(CCCallFunc:create(function()
a.Panel_item_show:setVisible(false)
end))
a.Panel_item_show:runAction(CCSequence:create(e))
a.Panel_item_useTips:setVisible(false)
end
function pickButtonState(a,b)
a.Button_shiqu_go:setVisible(a.state==PICKSTATE.GO_PICK)
a.Button_shiqu:setVisible(a.state==PICKSTATE.PICK or a.state==PICKSTATE.PICKING)
a.Button_shiqu:setTouchEnabled(a.state==PICKSTATE.PICK)
a.Label_shiqu:setVisible(a.state==PICKSTATE.PICK)
a.Label_shiquzhong:setVisible(a.state==PICKSTATE.PICKING)
a.Button_shiqu_xingjunzhong:setVisible(a.state==PICKSTATE.MARCH)
a.Button_use:setVisible(a.state==PICKSTATE.USED)
a.Panel_no_item:setVisible(false)
a.Panel_item2:setVisible(true)
a.Panel_item_useTips:setVisible(true)
a.Panel_banchesuo_useTips:setVisible(false)
a.Panel_daocha:setVisible(false)
if not b then
if not a.itemID or not g.mainData.superMapMapFodderData.propData:getPropData(a.itemID)then
return
end
b=g.mainData.superMapMapFodderData.propData:getPropData(a.itemID).ItemBaseInfo.ItemTpl
end
a:_creatItemDes(b)
if a.state==PICKSTATE.USED then
local c=g.databaseManager.superMapFodderBattleItemReader:getRowById(b)
if c.item_type==1 or c.item_type==3 then
a.item_type=c.item_type
a._proxy.selectCarId=nil
a.Panel_item_useTips:setVisible(false)
a.Panel_banchesuo_useTips:setVisible(true)
end
end
end
function updateItemState(a,b)
a:updateUsedItemMsg(b,true,false)
local c=b.data
a.pickList[c.ItemId]=false
if c.Uid==a.selfUid and c.ItemState==1 then
a.Panel_pickUp_tips:setVisible(true)
local d=g.databaseManager.superMapFodderBattleItemReader:getRowById(c.ItemTpl)
a.Label_pickUp:setText(string.format(lang("translate_4602"),d.item_name))
local e=CCArray:create()
e:addObject(CCDelayTime:create(3))
e:addObject(CCCallFunc:create(function()
a.Panel_pickUp_tips:setVisible(false)
end))
a.Panel_pickUp_tips:runAction(CCSequence:create(e))
a._proxy:setNewItem(c.ItemId)
a.newItem=a._proxy:getNewItem()
a:updateItemIcon()
a.Panel_item_useTips:setVisible(false)
a.Panel_banchesuo_useTips:setVisible(false)
elseif a.itemID==c.ItemId then
a.Panel_item_useTips:setVisible(true)
a.Panel_no_item:setVisible(true)
a.Panel_item2:setVisible(false)
g.util:shader(a.Button_shiqu2,1)
a.Button_shiqu2:setTouchEnabled(false)
a.state=PICKSTATE.GO_PICK
end
end
function carMarchChange(a,b)a:updateUsedItemMsg(b,false,true)end
function updateItemIcon(a)
if a.newItem then
local b=a.newItem.ItemDb
a.Label_itemName:setText(b.item_name)
a.Image_itemIcon:setVisible(true)
a.Image_itemIcon:loadTexture(string.format("jsonUI/uiSource/fodderBattle/%s.png",b.item_icon))
else
a.Image_itemIcon:loadTexture("")
a.Image_itemIcon:setVisible(false)
a.Label_itemName:setText(lang("ui_5176"))
end
end
function updateMarchState(a,b)
local c=b.data
if c and c.uid==a.selfUid then
local d=c.marchDto.ServerMarchTimeArr
local e=d[#d]-g.timeManager:getServerTime()
a._timeLblAdapter:setLessTime(e)
a.coorID=c.marchDto.TargetBuildId
local f=g.mainData.superMapMapFodderData.propData:getItemByCoorID(a.coorID)
if f then
a.itemID=f.ItemBaseInfo.ItemId
a.state=PICKSTATE.MARCH
a:pickButtonState()
else
a.itemID=nil
end
a.Panel_cancel_xingjun:setVisible(true)
end
end
function updateCancelMarch(a,b)
local c=b.data
if c.Uid==a.selfUid then
a.Panel_cancel_xingjun:setVisible(false)
a.Panel_item_useTips:setVisible(false)
a.coorID=nil
a.itemID=nil
a._timeLblAdapter:setLessTime(0)
end
end
function updateAliveNum(a,b)
a.aliveNum=g.mainData.superMapMapFodderData.userData:getAliveNum()
a.Label_num:setText(a.aliveNum)
a:updateSelectItem()
a:updateUsedItem()
local c=g.mainData.superMapMapFodderData.userData:getSelfBaseUserWarInfo()
if g.superMapFodderConst.EGuildWarUserState.GWUS_DEAD==c.State and b
and b.data.uid==a.selfUid then
a._proxy:setNewItem(nil)
a.newItem=nil
a:updateItemIcon()
end
end
function updateSelectItem(a)
local b,c=a._proxy:getCarList()
local d=c
if a.item_type==3 then
d=b
end
a._listViewCarAdapter:resetData(d)
a._listViewCarAdapter:resetData(d)
a.Label_banchesuo_tips:setVisible(#d<=0)
a.Button_use_banchesuo:setVisible(#d>0)
end
function updateUsedItem(a)
a.Panel_use_item:setVisible(true)
local b=g.mainData.superMapMapFodderData.propData:getUseItemList(a.selfUid)
a._listViewAdapter:resetData(b)
end
function updateUsedItemMsg(a,b,c,d)
local e=b.data
if d then
e.Uid=e.ChangeUid
end
local f="40C942"
local h=g.mainData.superMapMapFodderData.userData:getUserData(e.Uid).BaseUserInfo.RoleName
local i=nil
if d then
i=g.mainData.superMapMapFodderData.fodderData:getFodderData(e.CartInfo.CartId).BaseMarch:getFodderName()..lang("translate_4603")
else
i=g.mainData.superMapMapFodderData.propData:getPropData(e.ItemId).ItemDb.item_name
end
local j=lang("translate_4604")
if c then
j=lang("translate_4605")
end
if d then
j=lang("translate_4606")
end
local k=g.mainData.legionCrossServerData:getGuildID()
if g.mainData.superMapMapFodderData.userData:getUserData(e.Uid).BaseUserInfo.GuildId~=k then
f="D9001B"
end
local l=g.mainData.superMapMapFodderData.userData:getUserData(e.Uid).BaseUserInfo.Quality
table.insert(a.useItemMsg,{h,j,i,l,f})
if not a.isMsgAction then
a:doActionItemMsg()
end
if e.Uid==a.selfUid and not c and not d then
a:updateUsedItem()
a._proxy:setNewItem(nil)
a.newItem=nil
a:updateItemIcon()
end
end
function doActionItemMsg(a)
a.isMsgAction=true
a.Panel_message:setVisible(a.count<=#a.useItemMsg)
if a.count>#a.useItemMsg then
a.isMsgAction=false
return
end
a.Panel_message_pos:removeAllChildrenWithCleanup(true)
a:_createTitle(a.Panel_message_pos,a.useItemMsg[a.count])
local b=CCArray:create()
b:addObject(CCDelayTime:create(3))
b:addObject(CCCallFunc:create(function()
a.count=a.count+1
a:doActionItemMsg()
end))
a.Panel_message_pos:runAction(CCSequence:create(b))
end
function _createTitle(a,b,c)
local d={["type"]=2,["fontSize"]=24,["isStroke"]=false,["StrokeSize"]=1,["StrokeColor"]=ccc3(0,0,0)}
local e=a:_getTitleStr(c)
local f,h=g.richTextUtil:hypertextToTable(e)
local i=g.richTextUtil:createRichTextFromTable(f,nil,d)
i:setAnchorPoint(CCPoint(1,0))
b:addChild(i)
end
function _getTitleStr(a,b)
local c=g.qualityColourConst.getColorStrByQid(b[4])
return string.format("<tp=2,c=%s,>%s@|<tp=2,c=%s,>%s@|<tp=2,c=fff60c,> %s@|",c,b[1],b[5],b[2],b[3])
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_mainMessage_fb")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.Label_count_down=a.panel:getUIByName("Label_count_down")
a.Panel_grainCar_notice:setVisible(false)
local b=g.mainData.superMapMapFodderData.userData:getSelfBaseUserWarInfo()
a.Panel_cancel_xingjun:setVisible(g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH==b.State)
a.Panel_message:setVisible(false)
a.Panel_item_useTips:setVisible(false)
a.Panel_no_item:setVisible(false)
a.Panel_pickUp_tips:setVisible(false)
a.Panel_banchesuo_useTips:setVisible(false)
a.Label_banchesuo_tips:setVisible(false)
a.Panel_item_show:setVisible(false)
a.Panel_daocha:setVisible(false)
a.Panel_grainCar_notice:setVisible(false)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_show,nil,90,0,1,96,0)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
a._listViewCarAdapter=ListViewWithBaseCellAdapter:new()
a._listViewCarAdapter:regUI(a.ListView_banchesuo,nil,172,1,1,157,0)
a._listViewCarAdapter:regCellCreater(a.carCellCreater,a)
a.timeId=g.timerManager:addTimer(1/60,function()
a:_linAction()
end)
g.util:adapterNodePosition2(a.Panel_figure,false)
g.util:adapterNodePosition2(a.Panel_cancel_xingjun,false)
g.util:adapterNodePosition2(a.Panel_item,false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function _linAction(a)
local b,c,d=SuperMapTimeUtil:getcountDown()
local e=g.timeManager:getServerTime()
for f,h in ipairs(a.config.cart_begin_time)do
local i=h-a.config.cart_preview_time
if b==g.superMapFodderConst.COMPETITIONFB_STATE.FIGHT and e==c+i and a.timeFlag[f]then
a:doActionCarTimeTip({data={isNobattle=true}})
a.timeFlag[f]=false
end
end
end
function doActionCarTimeTip(a,b)
local c=b.data
local d=a.config.cart_preview_time
function doCountDown()
a.Label_count_down:stopAllActions()
a.Panel_grainCar_notice:stopAllActions()
a.Panel_grainCar_notice:setVisible(true)
a.Label_count_down:setText(d)
local b=CCArray:create()
b:addObject(CCDelayTime:create(1))
b:addObject(CCCallFunc:create(function()
d=d-1
a.Label_count_down:setText(d)
if d<=0 then
a.Panel_grainCar_notice:setVisible(false)
a.Label_count_down:stopAllActions()
end
end))
a.Label_count_down:runAction(CCRepeatForever:create(CCSequence:create(b)))
end
if c.isNobattle then
doCountDown()
elseif c.CartId and c.CartId>=3 then
local e=CCArray:create()
e:addObject(CCDelayTime:create(a.config.cart_later_time-d))
e:addObject(CCCallFunc:create(function()
doCountDown()
end))
a.Panel_grainCar_notice:runAction(CCSequence:create(e))
end
end
function carCellCreater(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("SuperMapMapCarUsedItemcell")
if b~=nil then
return b
end
b=SuperMapMapCarUsedItemcell:new()
b:setCellType("SuperMapMapCarUsedItemcell")
return b
end
function cellCreater(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("SuperMapMapUsedItemcell")
if b~=nil then
return b
end
b=SuperMapMapUsedItemcell:new()
b:setCellType("SuperMapMapUsedItemcell")
return b
end
_B(_M,"setData",2)
function _initData(a,b)
a.mapScene=b.mapScene
a.isShowItem=true
a.selfUid=g.mainData.superMapMapFodderData.userData.userSelfInfo.BaseUserInfo.Uid
a.newItem=a._proxy:getNewItem()
a.aliveNum=10
a.useItemMsg={}
a.count=1
a.isMsgAction=false
a.coorID=nil
a.itemID=nil
a.isMarch=false
a.state=PICKSTATE.GO_PICK
a.item_type=1
a.branchCoorId=nil
a.timeFlag={true,true,true}
a.pickList={}
a.config=g.mainData.superMapFodderData:getMatchConfigDB()
end
function initTimer(a)
a:removeTime()
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_xingjun_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
local b=0
local c=g.mainData.superMapMapFodderData.userData:getSelfBaseUserWarInfo()
if g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH==c.State then
local d=g.mainData.superMapMapFodderData.userData:getSelfBaseUserWarInfo().BaseMarch.MarchTimeArr
b=d[#d]-g.timeManager:getServerTime()
end
a._timeLblAdapter:setLessTime(b)
end
function _lessTimerChangeFunc(a,b)local c=""return(c..g.timeUtil:getTimeString(b,true))end
function OnMarchArrive(a,b)
local c=b.data
if c.uid==a.selfUid then
a:marchArrive()
end
a:updateSelectItem()
end
function marchArrive(a)
a.Panel_cancel_xingjun:setVisible(false)
local b=g.mainData.superMapMapFodderData.userData.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId
local c=g.mainData.superMapMapFodderData.userData:getSelfBaseUserWarInfo()
if a.coorID and a.itemID and b==a.coorID
and g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK==c.State then
local d=g.mainData.superMapMapFodderData.propData:getPropData(a.itemID)
if d and d.ItemBaseInfo.ItemState==0 then
a.state=PICKSTATE.PICK
a:pickButtonState()
end
end
end
function _lessTimerComplete(a)a:marchArrive()end
_B(_M,"removeTime",2120)
function _creatItemDes(a,b)
local c=g.databaseManager.superMapFodderBattleItemReader:getRowById(b)
a.Label_item_name:setText(c.item_name)
a.Label_banchesuo_name:setText(c.item_name)
a.Label_item_des:setText(c.item_des)
a.Label_banchesuo_des:setText(c.item_des)
a.Image_item_icon:loadTexture(string.format("jsonUI/uiSource/fodderBattle/%s.png",c.item_icon))
a.Image_banchesuo_icon:loadTexture(string.format("jsonUI/uiSource/fodderBattle/%s.png",c.item_icon))
end
function openPickUpItemUI(a,b)
a.coorID=b
local c=g.mainData.superMapMapFodderData.propData:getItemByCoorID(a.coorID)
if c then
a.itemID=c.ItemBaseInfo.ItemId
else
a.itemID=nil
end
local d=g.mainData.superMapMapFodderData.userData:getSelfBaseUserWarInfo()
local e=d.BaseMarch.CurrentBuildId
local f=d.BaseMarch.TargetBuildId
local h=d.State
a.state=PICKSTATE.GO_PICK
if a.pickList[a.itemID]then
a.state=PICKSTATE.PICKING
elseif e~=a.coorID then
if h==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH and f==a.coorID then
a.state=PICKSTATE.MARCH
end
elseif a.itemID then
if h==g.superMapFodderConst.EGuildWarUserState.GWUS_DEF_ATK then
a.state=PICKSTATE.PICK
end
end
local i=a.Panel_item_useTips:isVisible()
a.Panel_item_useTips:setVisible(not i)
a:pickButtonState()
end
function hideUseTips(a)a.Panel_item_useTips:setVisible(false)end
function showChangeRoute(a,b)
a.branchCoorId=b
local c=a.Panel_daocha:isVisible()
a.Panel_daocha:setVisible(not c)
local d=g.mainData.superMapFodderData:getMatchConfigDB().item_edit_energy
a.Label_jingli:setText(d)
end
_B(_M,"backScene",531)
function createTabSound(a)
local b={}
b["Button_shiqu"]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Image_itemIcon"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_use"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_shiqu_go"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_close3"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_use_banchesuo"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_switch"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
function createTabEvent(a)
local b={}
b["Button_shiqu"]=function(...)
local b=g.mainData.superMapMapFodderData.userData:getSelfBaseUserWarInfo()
if g.superMapFodderConst.EGuildWarUserState.GWUS_DEAD==b.State or
g.superMapFodderConst.EGuildWarUserState.GWUS_WATCH==b.State then
g.alertSuspend:showAlert(lang("translate_4607"))
return
end
a.state=PICKSTATE.PICKING
a.pickList[a.itemID]=true
a:pickButtonState()
a._proxy:sendPickUp(a.itemID)
end
b["Button_close"]=function(...)
a.Panel_item_useTips:setVisible(false)
end
b["Button_close3"]=function(...)
a.Panel_banchesuo_useTips:setVisible(false)
end
b["Image_itemIcon"]=function(...)
a.state=PICKSTATE.USED
if a.newItem then
a:pickButtonState(a.newItem.ItemBaseInfo.ItemTpl)
end
a:updateSelectItem()
end
b["Button_use"]=function(...)
a._proxy:sendUseItem(a.newItem,nil,function(...)
a.Panel_item_useTips:setVisible(false)
end)
end
b["Button_use_banchesuo"]=function(...)
a._proxy:sendUseItem(a.newItem,a._proxy.selectCarId,function(...)
a.Panel_banchesuo_useTips:setVisible(false)
end)
end
b["Button_shiqu_go"]=function(...)
local b=g.tiledUtil:simplreKeyToCoor(a.coorID)
local c=MapCoorDto:new(b)
local d=a._proxy:checkGoToTile(c)
if not d then return end
local e,f=a.mapScene:getPath(c)
if e and f then
local h=g.mainData.superMapMapFodderData.userData
local i=h.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId
a._proxy:sendMoveToTile(a.selfUid,c,a.mapScene)
end
end
b["Button_switch"]=function(...)
local b=g.mainData.superMapFodderData:getMatchConfigDB().item_edit_energy
local c=g.mainData.superMapMapFodderData:getUserData()
local d=c.userSelfInfo
local e=d.BaseUserWarInfo.Energy or 0
if e<b then
g.alertSuspend:showAlert(lang("translate_4608"))
return
end
a.Panel_daocha:setVisible(false)
a._proxy:sendChangeBranch(a.branchCoorId)
end
b["Button_cancel"]=function(...)
a._proxy:sendCancelMarch()
end
return b
end
_B(_M,"isShow",1343)
function moveHide(a,b)
a:setVisible(true)
if b then
a:setVisible(false)
end
end
_B(_M,"createInstance",239)
function dispose(a)
a._proxy=nil
a.Panel_item_show:stopAllActions()
a.Label_count_down:stopAllActions()
a.Panel_grainCar_notice:stopAllActions()
if a.timeId then
g.timerManager:removeTimer(a.timeId)
a.timeId=nil
end
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
if a._listViewCarAdapter then
a._listViewCarAdapter:dispose()
a._listViewCarAdapter=nil
end
a:removeNoter()
a:removeTime()
super.dispose(a)
end end)
_R("game/modules/fodderBattle/mapView/mapComponent/SuperMapPriceItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapFodderConst=_RC"SuperMapFodderConst"
_B(_M,"createInstance",239,"dispose",1686)
function ctor(a)
super.ctor(a)
a:setPosition(ccp(600,590))
a.isShowItem=true
a:initLayout()
a:addBindSetter()
a:_energyChange()
a:setReNodeState()
a:addNoter()
end
_B(_M,"addNoter",1458,"removeNoter",2827)
function addBindSetter(a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_ENERGY_CHANGE,a._energyChange,a)
end
function unbindSetter(a)
removeNotification(g.superMapFodderConst.CC_PUSH_USER_ENERGY_CHANGE,a)
end
function setCurPhase(a,b,c,d)
if b==SuperMapFodderConst.COMPETITION_PHASE.COMPETITION_PREPARE or b==SuperMapFodderConst.COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE then
a:isShow(false)
else
a:isShow(true)
end
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fight_main_cell2_fb")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.sx,a.sy=a:getPosition()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function _energyChange(a)
local b=g.databaseManager.clanContendReader:getRowById(1)
local c=b["initial_energy"]
local d=b["min_energy"]
local e=g.mainData.superMapMapFodderData:getUserData()
local f=e.userSelfInfo
local h=f.BaseUserWarInfo.Energy or 0
if h<d then
h=d
end
a["Label_ziyuan1"]:setText(string.format("%s/%s",h,c))
end
function createTabEvent(a)
local b={}
b["Button_jia1"]=function(...)g.moduleManager.open(g.panelNameConst.buyItemPopupPanel,{id=22102})end
return b
end
function createTabSound(a)
local b={}
b["Button_jia1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"isShow",1343,"moveHide",6292,"setReNodeState",2) end)
_R("game/modules/fodderBattle/mapView/mapComponent/SuperMapRangeMapEnemyCpt",function(...) module(...,_SU"BaseUI",_PS)
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
SuperMapTimeUtil=_RM"fodderBattle.enterView.SuperMapTimeUtil"
SuperMapRangeMapEnemyCell=_RM"fodderBattle.mapView.cells.SuperMapRangeMapEnemyCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"createInstance",239)
function ctor(a,b)
super.ctor(a,b)
a:addResCache()
a:initLayout()
a:initData(b)
a:initCpt()
a:addNoter()
end
_B(_M,"addResCache",2540,"removeResCache",2542,"addNoter",2,"removeNoter",2)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fodder_enemy")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Button_attack"]=function()
if a.attQuene and#a.attQuene>0 then
local b=function()
a:setVisible(false)
g.moduleManager.open(g.panelNameConst.superMapFodderBattleClickBuildingInfoRangeMapPanel,{coorId=a.destCoorDto.coorId,tabId=3,isCoor=true})
end
a._proxy:sendChallenge(a.attQuene[1].BaseUserInfo.Uid,b)
end
end
return b
end
_B(_M,"createTabSound",1919,"initData",3725)
function setData(a,b)a.destCoorDto=b.destCoorDto end
_B(_M,"initCpt",153)
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_enemy,nil,60,8,1,60,0)
a._listViewAdapter:regCellCreater(a._cellBenefitCreater,a)
end
function _cellBenefitCreater(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("SuperMapRangeMapEnemyCell")
if b~=nil then
return b
end
b=SuperMapRangeMapEnemyCell:new()
b:setCellType("SuperMapRangeMapEnemyCell")
return b
end
function refreshCpt(a,b)
a.attQuene=b
local c=g.mainData.superMapMapFodderData.userData.userSelfInfo.BaseUserInfo.Uid
local d=not g.mainData.superMapMapFodderData.battleData:checkUserIsFight(c)
a.Button_attack:setVisible(d)
a:refreshListView(b)
end
_B(_M,"refreshListView",931)
function dispose(a)
a:removeNoter()
a:removeResCache()
super.dispose(a)
end end)
_R("game/modules/fodderBattle/mapView/mapComponent/SuperMapRanklistSelfNormalItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapProxy=_RM"fodderBattle.SuperMapProxy"
HeadIcon=_RU"headIcon.headIcon"
_data=nil
_type=nil
_proxy=nil
_B(_M,"dispose",2514,"removeNoter",2,"addNoter",2,"ctor",3057,"initLayout",8222,"setData",2317,"updateView",8375,"setHeadImage",7307,"removeHeadImage",2230,"createInstance",239) end)
_R("game/modules/fodderBattle/mapView/mapComponent/SuperMapReviveItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
SuperMapFodderConst=_RC"SuperMapFodderConst"
SuperMapTimeUtil=_RM"fodderBattle.enterView.SuperMapTimeUtil"
_B(_M,"createInstance",239,"dispose",998)
function ctor(a,b)
super.ctor(a)
a._proxy=SuperMapMapProxy:ins()
a:setPosition(ccp(450,120))
a:initLayout()
a.sx,a.sy=a:getPosition()
a.maskFun=b
a.timelist=SuperMapTimeUtil:getReviveList()
a:setData()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fight_main_cell3_fb")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.sx,a.sy=a:getPosition()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_fuhuo_time:setText("00,00,00")
end
function setData(a,b)
local c=g.mainData.superMapMapFodderData:getUserData().userSelfInfo
local d=g.mainData.superMapFodderData:getMatchConfigDB()
local e=g.timeManager:getServerTime()
local f=tonumber(c.LastDeadTime)
local h=f+d["reborn_CD"]
for i,j in ipairs(a.timelist)do
if f<=j and h>j then
h=j
break
end
end
local k=h-e
k=((k>0)and{k}or{0})[1]
a:hideSelf()
if k>0 then
a:addTime(k)
end
a.Image_di2:setVisible(true)
end
function hideSelf(a)
local b=g.mainData.superMapMapFodderData:getUserData():getSelfBaseUserWarInfo()
local c=b.State
a.maskFun(c==g.superMapFodderConst.EGuildWarUserState.GWUS_DEAD)
a:setVisible(c==g.superMapFodderConst.EGuildWarUserState.GWUS_DEAD)
end
_B(_M,"addTime",5811,"_lessTimerChangeFunc",1051)
function _lessTimerComplete(a)
a:removeTime()
a:userRevive()
a:hideSelf()
end
_B(_M,"removeTime",2120,"createTabEvent",6393,"userRevive",2,"createTabSound",1321,"setCurPhase",519) end)
_R("game/modules/fodderBattle/mapView/mapComponent/SuperMapTileBranchCpt",function(...) module(...,_SU"BaseUI",_PS)
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
SuperMapTimeUtil=_RM"fodderBattle.enterView.SuperMapTimeUtil"
_B(_M,"createInstance",239)
function _addNoter(a)
regNotification(g.superMapFodderConst.CC_NOTE_BRANCH_CHANGE,a.onBranchChange,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,a._onUserPosChange,a)
end
function _removeNoter(a)
if hasNotification(g.superMapFodderConst.CC_NOTE_BRANCH_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_NOTE_BRANCH_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,a)
end
end
_B(_M,"_onUserPosChange",36)
function onBranchChange(a,b)
local c=b.data.BranchInfo
local d=g.mainData.superMapMapFodderData.userData
local e=c.ChangeInfo.PickTime==0
local f=c.ChangeInfo.Uid==d.userSelfInfo.BaseUserInfo.Uid
local h=c.CoorId==a.coorId
if e and f and h then
a:timerCb()
end
end
_B(_M,"ctor",3230)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fodder_daocha")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
g.util.addLabelStroke(a.Label_num,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_time,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_des,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_des2,ccc3(0,0,0))
a.Label_des2:setText(lang("translate_4609"))
a.Button_qiehuan:setVisible(false)
a.Panel_pickUp_progressBar:setVisible(false)
end
function createTabEvent(a)
local b={}
b["Button_qiehuan"]=function()
if not a.pathId then return end
local b=g.mainData.superMapMapFodderData:getUserData()
local c=b:getSelfBaseUserWarInfo()
local d=c.State
a.phase,a.startTime,a.countTime=SuperMapTimeUtil:getcountDown()
if a.phase==g.superMapFodderConst.COMPETITIONFB_STATE.SPECTATE then
g.alertSuspend:showAlert(lang("translate_4563"))
return
end
if d==g.superMapFodderConst.EGuildWarUserState.GWUS_GAME_OVER then
g.alertSuspend:showAlert(lang("finished"))
return
end
if d==g.superMapFodderConst.EGuildWarUserState.GWUS_WATCH or d==g.superMapFodderConst.EGuildWarUserState.GWUS_DEAD or d==g.superMapFodderConst.EGuildWarUserState.GWUS_GAME_OVER then
g.alertSuspend:showAlert(lang("ui_4290"))
return
end
if a.coorId~=b.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId then
g.alertSuspend:showAlert(lang("translate_4610"))
return
end
if d==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH then
g.alertSuspend:showAlert(lang("translate_4611"))
return
end
if b.userSelfInfo.BaseUserWarInfo.Energy<=5 then
g.alertSuspend:showAlert(lang("translate_4612"))
return
end
local e=g.databaseManager.superMapFodderRoadPathReader:getRowById(a.pathId)
if e then
local f=g.mainData.superMapMapFodderData.fodderData:getCartByPathId(e.switchID)
local h=g.databaseManager.superMapFodderRoadPathReader:getRowById(e.switchID)
if f and h.type==0 then
g.alertSuspend:showAlert(lang("translate_4613"))
return
end
end
local i=g.mainData.superMapMapFodderData.fodderData:getCartByPathId(a.pathId)
if not i then
g.alertSuspend:showAlert(lang("translate_4614"))
return
end
if i and i.BaseMarch:isPass()then
g.alertSuspend:showAlert(lang("translate_4585"))
return
end
local j,k=a._proxy:getAttackerAndDefanceQuene(a.coorId,a.isCoor)
if#j>0 then
g.alertSuspend:showAlert(lang("translate_4615"))
return
end
a._proxy:sendChangeBranch(a.coorId,function()
a:useBranchCb()
end)
end
return b
end
function createTabSound(a)
local b={}
b["Button_qiehuan"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"initData",3096)
function setData(a,b,c,d,e)
if c then
a.coorId=b
local f=a.mapScene.sMap:getMap():convertCoorGToP(c,ccp(0,0),true)
local g=a.mapScene.sMap:getMap():convertToWorldSpace(f)
local h=a.mapScene:convertToNodeSpace(g)
if f then
a:setPosition(h)
end
a.coor=c
a.pathId=d
a.type=e
a.Button_qiehuan:setVisible(true)
end
end
function setHideNode(a)a.Button_qiehuan:setVisible(false)end
function useBranchCb(a)
local b=g.databaseManager.clanContendFodderReader:getRowById(1)
local c=b.item_edit_time
local d=g.timeManager:getServerTime()
a.accTime=0
a.pickUpTime=c
a:refreshProgressBar(c)
end
_B(_M,"refreshProgressBar",4008,"addTimer",3803)
function timerCb(a)
a.Panel_pickUp_progressBar:setVisible(false)
a:removeTimer()
a.accTime=0
end
function onTimer(a)
a.accTime=a.accTime+0.1
if a.accTime>=a.pickUpTime then
a:timerCb()
end
local b=(a.pickUpTime-a.accTime)%a.pickUpTime*100
a.Label_time:setText((a.pickUpTime-string.format("%.1f",a.accTime)).."s")
a.ProgressBar_bar:setPercent(b)
end
_B(_M,"removeTimer",2579,"dispose",2711) end)
_R("game/modules/fodderBattle/mapView/mapComponent/SuperMapTilePickUpCpt",function(...) module(...,_SU"BaseUI",_PS)
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"createInstance",239)
function _addNoter(a)
regNotification(g.superMapFodderConst.CC_PUSH_ITEM_START_PICK_EVENT,a.onPickUpItem,a)
end
function _removeNoter(a)
if hasNotification(g.superMapFodderConst.CC_PUSH_ITEM_START_PICK_EVENT,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_ITEM_START_PICK_EVENT,a)
end
end
_B(_M,"ctor",3230)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fodder_daocha")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
g.util.addLabelStroke(a.Label_time,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_num,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_des,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_des2,ccc3(0,0,0))
a.Button_qiehuan:setVisible(false)
a.Panel_pickUp_progressBar:setVisible(false)
end
_B(_M,"createTabEvent",533,"createTabSound",533,"initData",3096)
function refreshShowByType(a,b,c)a.Panel_pickUp_progressBar:setVisible(c)end
function onPickUpItem(a,b)
local c=b.data
local d=g.mainData.superMapMapFodderData.userData
local e=d.userSelfInfo
if e.BaseUserWarInfo.BaseMarch.CurrentBuildId~=c.ItemBaseInfo.CoorId then
return
end
local f=c.ItemBaseInfo.CoorId
if f then
local h=g.tiledUtil:simplreKeyToCoor(f)
local i=a.mapScene.sMap:getMap():convertCoorGToP(h,ccp(0,0),true)
local j=a.mapScene.sMap:getMap():convertToWorldSpace(i)
local k=a.mapScene:convertToNodeSpace(j)
if i then
a:setPosition(k)
end
end
local l=c.ItemDb
local m=l.item_pickUp_time
local n=g.timeManager:getServerTime()
a.accTime=0
a.pickUpTime=m
a:refreshProgressBar(m)
end
_B(_M,"refreshProgressBar",4008,"addTimer",3803)
function onTimer(a)
a.accTime=a.accTime+0.1
if a.accTime>=a.pickUpTime then
a.Panel_pickUp_progressBar:setVisible(false)
a.accTime=0
a:removeTimer()
end
local b=(a.pickUpTime-a.accTime)%a.pickUpTime*100
a.Label_time:setText((a.pickUpTime-string.format("%.1f",a.accTime)).."s")
a.ProgressBar_bar:setPercent(b)
end
_B(_M,"removeTimer",2579,"dispose",2711) end)
_R("game/modules/fodderBattle/mapView/mapComponent/SuperMapTimeItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapFodderConst=_RC"SuperMapFodderConst"
config=g.mainData.superMapFodderData:getMatchConfigDB()
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
SuperMapTimeUtil=_RM"fodderBattle.enterView.SuperMapTimeUtil"
_B(_M,"createInstance",239,"dispose",998)
function ctor(a)
super.ctor(a)
a.isShowItem=true
a.timelist=SuperMapTimeUtil:getReviveList()
a:initLayout()
a:updatePlayerScore()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fight_main_cell5_fb")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.sx,a.sy=a:getPosition()
a.timeNumber=g.baseNumberImage:new(g.numberImageConst.LV_BIG_TYPE,0)
a.timeNumber:setAnchorPoint(CCPoint(0.5,0.5))
a.timeNumber:setScale(1.2)
a.Panel_moshi_time:addChild(a.timeNumber)
a.Label_tishi:setText(lang("ui_50"))
a.Panel_tishi:setVisible(true)
a:initTimer()
a.timeId=g.timerManager:addTimer(1/30,function()
a:initTimer()
end)
end
function initTimer(a)
a.phase,a.startTime,a.countTime=SuperMapTimeUtil:getcountDown()
local b=g.timeManager:getServerTime()
local c=a.countTime-b
local d=g.timeUtil:getTimeString(c)
if a.phase==SuperMapFodderConst.COMPETITIONFB_STATE.FIGHT then
a.Label_tishi:setText(lang("ui_50"))
end
if a.phase==SuperMapFodderConst.COMPETITIONFB_STATE.SPECTATE then
a.Label_tishi:setText(lang("translate_4616"))
end
a.Label_tishi_time:setText(d)
if a.phase==SuperMapFodderConst.COMPETITIONFB_STATE.END and c<=0 then
a.Panel_tishi:setVisible(false)
end
a.Panel_guanzhan:setVisible(a.phase==SuperMapFodderConst.COMPETITIONFB_STATE.SPECTATE)
if a.countTime then
local e=a.countTime-b
if a.phase==SuperMapFodderConst.COMPETITIONFB_STATE.SPECTATE and e<=config.begin_countdown then
a:showStartTimeTips(e)
elseif a.phase==SuperMapFodderConst.COMPETITIONFB_STATE.FIGHT and e<=config.end_countdown then
a:showEndTimeTips(e)
end
if a.phase==SuperMapFodderConst.COMPETITIONFB_STATE.SPECTATE and e<6 then
a:moshiTipsShow(e)
end
end
local f=b
for h,i in ipairs(a.timelist)do
if b<=i then
f=i
break
end
end
a.Label_daojishi:setVisible(false)
a.Label_daojishi:setText(string.format(lang("translate_4617"),f-b))
end
function updatePlayerScore(a)
local b=g.mainData.superMapMapFodderData:gerGuildWarScore()
local c=g.mainData.superMapMapFodderData.userData.userSelfInfo.BaseUserInfo.GuildId
local d=nil
local e=b[tostring(c)]or 0
for f,h in pairs(b)do
if tonumber(f)~=tonumber(c)then
d=f
end
end
local i=b[tostring(d)]or 0
local j=config.cart_integral_win
a.Label_wofang_score:setText(e)
a.Label_difang_score:setText(i)
a.Label_score:setText(j)
a.ProgressBar_difangjindu:setPercent(i/j*100)
a.ProgressBar_wofangfangjindu:setPercent(e/j*100)
end
function setCurPhase(a,b,c,d)
a:setWatchFightStateShow()
a.Panel_start:setVisible(false)
a.Panel_end:setVisible(false)
a.Panel_moshi:setVisible(false)
end
function moshiTipsShow(a,b)
a.Panel_moshi:setVisible(b>0)
a.Panel_start:setVisible(false)
a.Panel_end:setVisible(false)
a.timeNumber:setText(b)
end
function showStartTimeTips(a,b)
a.Panel_start:setVisible(b>0)
a.Label_start_time:setText(g.timeUtil:getTimeString(b))
end
function showEndTimeTips(a,b)
a.Panel_end:setVisible(b>0)
a.Label_end_time:setText(g.timeUtil:getTimeString(b))
end
function addTime(a,b)
a:removeTime()
a.Label_start_time:setText(g.timeUtil:getTimeString(b))
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_start_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(b)
end
_B(_M,"_lessTimerChangeFunc",1051,"_lessTimerComplete",168,"removeTime",2578)
function setWatchFightStateShow(a)
local b=g.mainData.superMapMapFodderData:getUserData()
local c=b:getSelfBaseUserWarInfo()
local d=c.State
if d==g.superMapFodderConst.EGuildWarUserState.GWUS_WATCH or d==g.superMapFodderConst.EGuildWarUserState.GWUS_DEAD or d==g.superMapFodderConst.EGuildWarUserState.GWUS_GAME_OVER then
a.Panel_guanzhan:setVisible(true)
else
a.Panel_guanzhan:setVisible(false)
end
end
_B(_M,"isShow",1343,"moveHide",6293) end)
_R("game/modules/fodderBattle/mapView/mapComponent/SuperMapVictoryTipsItem",function(...) module(...,_SU"BaseUI",_PS)HeadIcon=require"ui.headIcon.headIcon"
_B(_M,"dispose",2531,"ctor",4856,"loadRes",213,"removeRes",214)
function addNoter(a)regNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_END,a.battleEndPaly,a)end
function removeNoter(a)removeNotification(g.superMapFodderConst.CC_PUSH_BUILD_BATTLE_END,a)end
function battleEndPaly(a,b)local c=b.data.dto if c.DefUid==0 then return end a.userData=g.mainData.superMapMapFodderData.userData a.userSelfInfo=a.userData:getSelfInfo()if a.userSelfInfo.BaseUserInfo.Uid==c.DefUid or a.userSelfInfo.BaseUserInfo.Uid==c.AtkUid then table.insert(a.palyTab,c)if not a.isPaly and a.palyTab[1]~=nil then a:palyNext()end end end
_B(_M,"initLayout",4042,"palyNext",4450)
function setInfoData(a,b)if b.IsAtkWin==nil then return end a:_removeHeadImage()if b.IsAtkWin==1 then a.winUid=b.AtkUid a.loseUid=b.DefUid else a.winUid=b.DefUid a.loseUid=b.AtkUid end a.userData=g.mainData.superMapMapFodderData.userData local c,d=a.userData:getUserData(a.winUid),a.userData:getUserData(a.loseUid)a.headImage1=a:getHeadImageByData(c.BaseUserInfo)a.headImage2=a:getHeadImageByData(d.BaseUserInfo)a.Image_left:addChild(a.headImage1)a.Image_right:addChild(a.headImage2)a.Label_left:setText(c.BaseUserInfo.RoleName)a.Label_right:setText(d.BaseUserInfo.RoleName)end
_B(_M,"_removeHeadImage",4448,"getHeadImageByData",5663,"setHeadImage",6160,"palyEffect",7257,"createInstance",239) end)
_R("game/modules/fodderBattle/mapView/mapComponent/fodderRoute/FodderEntity",function(...) module(...,_SU"BaseUI",_PS)
SuperMapFodderConst=_RC"SuperMapFodderConst"
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
PathTargetBuilder=_RM"fodderBattle.mapView.mapAlgo.route.PathTargetBuilder"
PathTargetHexStrategy=_RM"fodderBattle.mapView.mapAlgo.route.PathTargetHexStrategy"
FodderEntityStateMachineCpt=_RM"fodderBattle.mapView.mapComponent.fodderRoute.FodderEntityStateMachineCpt"
FodderEntityTouchCpt=_RM"fodderBattle.mapView.mapComponent.fodderRoute.FodderEntityTouchCpt"
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
function dispose(a)
a:stopMarchState()
if a.stateMachine then
a.stateMachine:dispose()
a.stateMachine=nil
end
if a.fodderTouchLayer then
a.fodderTouchLayer:dispose()
a.fodderTouchLayer=nil
end
a._targetBuilder=nil
a.marchData=nil
a._centerPath=nil
a._worldPath=nil
super.dispose(a)
end
function ctor(a,b)
super.ctor(a)
b=b or{}
if not b.mapIns then
print("Warning: UserEntity requires mapIns parameter")
return
end
a._proxy=SuperMapMapProxy:ins()
a.data={}
a.mapIns=b.mapIns
a.mapScene=b.mapScene
a.fodderNode=nil
a.fodderAniNode=nil
a:initLayout()
a.marchData=nil
a._running=false
a._targetBuilder=nil
end
function setData(a,b)
a.data=b or{}
a.marchData=a.data.BaseMarch
a.fodderConfig=g.databaseManager.clanContendFodderReader:getRowById(1)
a:createTouchLayer()
a:changeStateMachineState()
local c=a.marchData:getFodderName()or""
a.Label_name:setText(c)
a:refreshInfoUI()
a:setEntityPosition()
end
function setMarchColorManager(a,b)a._marchColorManager=b end
function setFodderRouteManager(a,b)a._fodderRouteManager=b end
_B(_M,"createTabEvent",533,"createTabSound",533)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_cartMessage_cell")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:createFodderAni()
end
function _updateCarRate(a,b)
if not a.data and not a.data.CartId then
return
end
local c=a.Panel_jindu:getContentSize().width
local d=g.databaseManager.clanContendFodderReader:getRowById(1)
local e=g.mainData.superMapMapFodderData.fodderData:getFodderData(a.data.CartId).OccupyPos
a.Image_jindu:setPositionX(c/2+e*d.ratio[2]/100)
end
function createFodderAni(a)
a.fodderAniNode=a:createSpine("fodderBattle_cartSpine")
a:addStateMachine(a.fodderAniNode)
end
function createSpine(a,b)
local c=string.format("%ssuperMap/fodderBattle/cartSpine/%s.json",g.resPathConst.SpineRes,b)
local d=string.format("%ssuperMap/fodderBattle/cartSpine/%s.atlas",g.resPathConst.SpineRes,b)
local e=g.spineSpriteManager:_getSpineSprite(c,d,1)
a.Panel_5:addChild(e)
e:playAnimation("LIHUI",true)
return e
end
function addStateMachine(a,b)
a.stateMachine=FodderEntityStateMachineCpt:new(
{
fodderAniNode=a.fodderAniNode,
fodderInfoDto=a.data
}
)
end
function changeStateMachineState(a)
if a.stateMachine then
local b=a.data:getFodderAniState()
a.stateMachine:changeState(b)
end
end
function createTouchLayer(a)
if a.fodderTouchLayer then
a.fodderTouchLayer:initData({
fodderInfoDto=a.data,
mapIns=a.mapIns
})
return
end
a.fodderTouchLayer=FodderEntityTouchCpt:new(
{
fodderInfoDto=a.data,
mapIns=a.mapIns
}
)
a.mapScene.Panel_cart_touch:addChild(a.fodderTouchLayer)
a.fodderTouchLayer:setVisible(false)
end
function updateFodderTouchLayerPos(a)
if not a.fodderTouchLayer or not a.mapScene then return end
local b=ccp(a:getPosition())
local c=a.mapIns:getMap():convertToWorldSpace(b)
local d=ccp(0,0)
local e=ccpAdd(c,d)
local f=a.mapScene.Panel_cart_touch:convertToNodeSpace(e)
a.fodderTouchLayer:setPosition(f)
end
function setEntityPosition(a)
if not a.marchData or not a.mapIns then
return
end
local b=a._proxy:getFodderCurrentBuildId(a.data)
if b then
local c=g.tiledUtil:simplreKeyToCoor(b)
local d=a.mapIns:getMap():convertCoorGToP(c,ccp(0,0),true)
if d then
a:setPosition(d)
if a._marchColorManager then a._marchColorManager:updateColorPosition(a.data.CartId,d)end
end
end
end
function _getFoddersData(a)
if g.mainData and g.mainData.superMapMapFodderData then
return g.mainData.superMapMapFodderData:getFodderData()
end
return nil
end
function isMarching(a)
local b=a.data
return b and b.State==SuperMapFodderConst.FODDERSTATE.FBCART_MARCH
end
_B(_M,"getMarchProgress",3224)
function startMarchState(a)a._running=true end
function stopMarchState(a)a._running=false end
function startMarchMove(a)
a:stopMarchState()
a:initMarchData()
a:setEntityPosition()
a:initMarchColor(true,a._centerPath[a.curIndex])
a.fodderTouchLayer:setVisible(true)
a:updateFodderTouchLayerPos()
a:updateMarchSpeed2()
a:calculateRotationAngle()
a:startMarchState()
end
function resetMarchMove(a)
a:stopMarchState()
a:initMarchData()
a:initMarchColor(true,a._centerPath[a.curIndex])
a:updateMarchSpeed2()
a:calculateRotationAngle()
a:startMarchState()
end
function getCurrentMarchRateSegment(a)
local b=g.timeManager:getServerTime()
local c=a.marchData:getMarchRateInfo()
for d,e in ipairs(c)do
local f=e.MarchRateStartTime or 0
local h=e.MarchRateEndTime or f
if b>=f and b<h then
return e
end
end
return{MarchRate=a.defaultMarchRate[1]}
end
_B(_M,"initMarchData",3034,"_ensureTargetBuilder",4487)
function _initMarchPathData(a)a.path=a.marchData.MarchPath end
function _initMarchTimingData(a)
a.defaultMarchRate=a.fodderConfig.cart_time
local b=a.marchData:getCurrentIndexAndSegmentTime()
a.times=a.marchData:getMarchInfo()
a.curIndex=b.currentIndex
a.marchData.CurrentBuildId=a.path[a.curIndex]
a.segmentElapsedTime=b.segmentElapsedTime
local c=a.times and a.times[a.curIndex]or 0
a.remainTime=c-a.segmentElapsedTime
a._accTime=0
a.rateSegment=a:getCurrentMarchRateSegment()
a.curIndexRemainRateTime=a:getSegmentElapsedTime()
end
_B(_M,"getSegmentElapsedTime",5888,"_rebuildPath",7242)
function _addRoute(a)
local b=a.data.CartId
a._fodderRouteManager:createCurrentRoute(b,a._centerPath,a.curIndex)
end
function changeMarchRate(a)
local b=a:getCurrentMarchRateSegment()
if b.MarchRate==a.rateSegment.MarchRate then
return
end
local c=a.rateSegment
local d=a.curSpeedX
local e=a.curSpeedY
a.rateSegment=a:getCurrentMarchRateSegment()
a.curSpeedX=a.curSpeedX*c.MarchRate/(a.rateSegment.MarchRate)
a.curSpeedY=a.curSpeedY*c.MarchRate/(a.rateSegment.MarchRate)
a:fixOffset(c,a.rateSegment,d,a.curSpeedX,e,a.curSpeedY)
end
_B(_M,"fixOffset",5493)
function calculateRotationAngle(a)
if a.curIndex==a._pathSize then return end
local b=a.curIndex or 1
local c,d
if a.curIndex==1 then
c=a._centerPath and a._centerPath[1]
d=a._worldPath and a._worldPath[1]
elseif a.curIndex==a._pathSize-1 then
c=a._worldPath and a._worldPath[b-1]
d=a._worldPath and a._worldPath[b]
else
c=a._worldPath and a._worldPath[b-1]
d=a._worldPath and a._worldPath[b]
end
if c and(not d)and a._centerPath then
d=a._centerPath[#a._centerPath]
end
if not(c and d)then
return 0
end
local e=d.x-c.x
local f=d.y-c.y
local g=math.atan2(f,e)
if a.fodderAniNode and a.fodderAniNode.setRotation then
a.fodderAniNode:setRotation(-math.deg(g))
a.fodderTouchLayer:setRotation(-math.deg(g))
local h=1
local i=0
if d.x<c.x then
h=-1
end
a.fodderAniNode:setScaleY(h)
a.fodderTouchLayer:onSetScaleY(h)
end
end
function updateMarchSpeed2(a)
if a._pathSize==0 or a.curIndex>=a._pathSize then
return
end
local b=ccp(a:getPosition())
local c=a._worldPath[a.curIndex]
if a.curIndex==a._pathSize-1 then
c=a._centerPath[a._pathSize]
end
if not c then
return
end
local d=c.x-b.x
local e=c.y-b.y
if not a.curIndexRemainRateTime then
local f=1
end
if not a.curIndexRemainRateTime or a.curIndexRemainRateTime==0 then
a.curIndexRemainRateTime=1
end
local g=a.marchData:getCurrentIndexAndSegmentTime()
a.segmentElapsedTime=g.segmentElapsedTime
local h=a.times and a.times[a.curIndex]or 0
local i=h-a.segmentElapsedTime
if a.curIndexRemainRateTime<i then
local j=(a.curIndexRemainRateTime/i)
d=d*j
e=e*j
end
a.curSpeedX=d/(a.curIndexRemainRateTime)
a.curSpeedY=e/(a.curIndexRemainRateTime)
end
function update(a,b)
if not a._running then
return
end
a:_updateCarRate(b)
a:changeStateMachineState()
a:updateFodderTouchLayerPos()
if a.curIndex==a._pathSize then
a._running=false
return
end
a:changeMarchRate()
a:_updatePosition(b)
a._accTime=a._accTime+b
if not a._accTime or not a.times[a.curIndex]then
local c=1
return
end
local d=g.timeManager:getServerTime()
if a.curIndex+1>#a.marchData.MarchTimeArr then
local e=1
a:stopMarchState()
return
end
if not d or not a.marchData.MarchTimeArr[a.curIndex+1]then
local f=1
end
if d>=tonumber(a.marchData.MarchTimeArr[a.curIndex+1])then
a:_onMoveStepComplete()
end
end
_B(_M,"_updatePosition",5173)
function _onMoveStepComplete(a)
a._accTime=0
a.curIndex=a.curIndex+1
if a._marchColorManager then
a._marchColorManager:updateColorPosition(a.data.CartId,a._centerPath[a.curIndex])
end
if a._fodderRouteManager and a.path[a.curIndex]then
a._fodderRouteManager:onNewStep(a.data.CartId,a.curIndex,a.path[a.curIndex])
end
local b=a.rateSegment
a.curIndexRemainRateTime=b.MarchRate
a:updateMarchSpeed2()
a:calculateRotationAngle()
if a._onMarchStep then
a:_onMarchStep(a.path[a.curIndex],a.curIndex)
end
if a.curIndex==a._pathSize then
if a._onMarchDone then
a:_onMarchDone()
end
end
end
function _onMarchStep(a,b,c)
local d=g.mainData.superMapMapFodderData.fodderData
if b then
if a.data and a.data.BaseMarch then
a.data.BaseMarch.CurrentBuildId=b
end
end
sendNotification(g.superMapFodderConst.CC_PUSH_CART_COORID_CHANGE,{cartId=a.data.CartId})
end
_B(_M,"_onMarchDone",2)
function initMarchColor(a,b,c)
if not a._marchColorManager then return end
local d=a.data.CartId
a.colorCpt=a._marchColorManager:createColor(d,{
position=c,
visible=b
})
a.colorCpt:setColor("landframe_2.png")
end
function refreshInfoUI(a)
local b,c=g.mainData.superMapMapFodderData.userData:getCarListByID(a.data.CartId)
local d=#c
local e=#b
a.Label_wofang:setText(e)
a.Label_difang:setText(d)
end
function removeCallBack(a)
if a._marchColorManager then
a._marchColorManager:setColorsVisible(a.data.CartId,false)
end
if a.fodderTouchLayer then
a.fodderTouchLayer:setVisible(false)
end
end end)
_R("game/modules/fodderBattle/mapView/mapComponent/fodderRoute/FodderEntityBatchManager",function(...) module(...,seeall("lib.Class"),_PS)
FodderEntity=_RM"fodderBattle.mapView.mapComponent.fodderRoute.FodderEntity"
function ctor(a,b)
super.ctor(a)
a:addResCache()
b=b or{}
a.parent=b.parent
a.mapIns=b.mapIns
a.mapScene=b.mapScene
a.batchNode=nil
a.entities={}
a.entityPool={}
a.poolSize=b.poolSize or 50
a:initBatchNode()
a:initEntityPool()
end
_B(_M,"addResCache",2,"removeResCache",2)
function initBatchNode(a)
if not a.parent then return end
a.batchNode=CCNode:create()
if a.batchNode then
local b=1
if a.mapIns and a.mapIns:getMap()then
b=a.mapIns:getMap():getTileMaxZOrder()+(g.superMapFodderConst and g.superMapFodderConst.ITEM_ZORDR_LV and g.superMapFodderConst.ITEM_ZORDR_LV.route_fodder or 20010)
end
a.batchNode:setZOrder(b)
a.parent:addChild(a.batchNode)
end
end
function initEntityPool(a)
for b=1,a.poolSize do
local c=FodderEntity:new({mapIns=a.mapIns,mapScene=a.mapScene})
c:setVisible(false)
if a.batchNode then
a.batchNode:addChild(c)
end
table.insert(a.entityPool,c)
end
end
function getEntityFromPool(a,b)
if#a.entityPool>0 then
local c=table.remove(a.entityPool,#a.entityPool)
if b then
c:setData(b)
end
return c
else
local d=FodderEntity:new({mapIns=a.mapIns,mapScene=a.mapScene})
if b then
d:setData(b)
end
if a.batchNode then
a.batchNode:addChild(d)
end
return d
end
end
_B(_M,"returnEntityToPool",6220)
function addEntity(a,b)
if not b then return nil end
local c=b.CartId
if not c then return nil end
if a.entities[c]then
a:removeEntity(c)
end
local d=a:getEntityFromPool(b)
if not d then return nil end
d:setData(b)
d:setVisible(true)
a.entities[c]=d
return d
end
function removeEntity(a,b)
local c=a.entities[b]
if not c then return end
c:removeCallBack()
a.entities[b]=nil
a:returnEntityToPool(c)
end
_B(_M,"getEntity",758,"getAllEntities",80)
function setEntitiesVisible(a,b)
local c={}
for d,e in ipairs(b or{})do
c[e]=true
end
for f,g in pairs(a.entities)do
local h=c[cartId]or false
g:setVisible(h)
end
end
_B(_M,"updateEntitiesPosition",5391,"updateEntityPosition",4142,"clearAllEntities",3065,"getPoolStatus",4552,"dispose",5366) end)
_R("game/modules/fodderBattle/mapView/mapComponent/fodderRoute/FodderEntityStateMachineCpt",function()return function(...) module(...,seeall("lib.Class"),_PS)
local STATE_ANIMATIONS={
[g.superMapFodderConst.FODDER_ANI_STATE.MARCH]="LIHUI",
[g.superMapFodderConst.FODDER_ANI_STATE.BATTLE]="LIHUI_ATK",
[g.superMapFodderConst.FODDER_ANI_STATE.DEAD]="LIHUI",
}
function ctor(a,b)
super.ctor(a)
b=b or{}
a.fodderAniNode=b.fodderAniNode
a.fodderInfoDto=b.fodderInfoDto
end
function getCurrentState(a)return a.currentState end
function changeState(a,b,c)
if not b then return end
if a.currentState==b and not c then
return
end
local d=a.currentState
a.currentState=b
a:playStateAnimation()
if a.onStateChanged then
a:onStateChanged(d,b)
end
end
function setSelected(a,b)
if a.isSelected==b then
return
end
a.isSelected=b
if b then
a:showHighlightBorder()
else
a:hideHighlightBorder()
end
end
function playStateAnimation(a)
if not a.fodderAniNode then
print("Warning: fodderAniNode is nil in FodderEntityStateMachineCpt")
return
end
local b=STATE_ANIMATIONS[a.currentState]
if not b then
print("Warning: No animation defined for state:",a.currentState)
return
end
a.fodderAniNode:playAnimation(b,true)
a.currentAnimation=b
print(string.format("FodderEntityStateMachine: Playing animation '%s' for state %d",b,a.currentState))
end
_B(_M,"stopAnimation",2)
function setStateChangedCallback(a,b)a.onStateChanged=b end
function dispose(a)a:stopAnimation()super.dispose(a)end end end,true)
_R("game/modules/fodderBattle/mapView/mapComponent/fodderRoute/FodderEntitySystem",function()return function(...) module(...,_SU"BaseUI",_PS)
SuperMapFodderConst=_RC"SuperMapFodderConst"
FodderEntity=_RM"fodderBattle.mapView.mapComponent.fodderRoute.FodderEntity"
FodderEntityBatchManager=_RM"fodderBattle.mapView.mapComponent.fodderRoute.FodderEntityBatchManager"
FodderMarchMoveManager=_RM"fodderBattle.mapView.mapComponent.fodderRoute.FodderMarchMoveManager"
FodderRouteManager=_RM"fodderBattle.mapView.mapComponent.route.FodderRouteManager"
MarchColorManager=_RM"fodderBattle.mapView.mapComponent.route.MarchColorManager"
local DEFAULT_VISION_RANGE=2
function _addNoter(a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,a._onUserPosChange,a)
regNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a._onUserStateChange,a)
regNotification(g.superMapFodderConst.CC_PUSH_CART_MARCH_CHANGE,a._onMarchChange,a)
regNotification(g.superMapFodderConst.CC_PUSH_NEW_CART,a._onNewCart,a)
regNotification(g.superMapFodderConst.CC_PUSH_CART_MARCH_RATE_CHANGE,a._onMarchRateChange,a)
regNotification(g.superMapFodderConst.CC_PUSH_CAR_ACCOUNT,a._onMarchCartAccount,a)
regNotification(g.superMapFodderConst.CC_PUSH_CART_PATH_CHANGE,a._onMarchPathChange,a)
regNotification(g.noteConst.NOTE_BACKTO_GAME,a.onBackGame,a)
end
function _removeNoter(a)
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_POS_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_USER_STATE_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_CART_MARCH_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_CART_MARCH_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_CART_MARCH_RATE_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_CART_MARCH_RATE_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_CAR_ACCOUNT,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_CAR_ACCOUNT,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_NEW_CART,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_NEW_CART,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_CART_PATH_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_CART_PATH_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.NOTE_BACKTO_GAME,a)then
removeNotification(g.superMapFodderConst.NOTE_BACKTO_GAME,a)
end
end
function onBackGame(a,b)
local c=a._entityBatchManager:getAllEntities()
for d,e in pairs(c)do
if e then
e:refreshInfoUI()
e:setEntityPosition()
end
end
end
_B(_M,"_onUserStateChange",3958,"_onUserPosChange",3958)
function _onNewCart(a,b)local c=b.data.fodderInfoDto a:addEntity(c)end
function _onMarchChange(a,b)
local c=g.mainData.superMapMapFodderData.fodderData:getFodderData(b.data.CartId)
if c.BaseMarch.MarchStartTime==c.BaseMarch.MarchEndTime then
local d=a._entityBatchManager:getEntity(b.data.CartId)
d:setEntityPosition()
return
end
a:startEntityMove(b.data.CartId)
end
function _onMarchRateChange(a,b)a:changeEntityRate(b.data.uid)end
_B(_M,"_onMarchPathChange",36)
function _onMarchCartAccount(a,b)local c=b.data.CartId a:removeEntity(c)end
function ctor(a,b)
super.ctor(a)
a:_initData(b)
a:_addNoter()
end
function _initData(a,b)
b=b or{}
a.mapIns=b.mapIns
a.mapScene=b.mapScene
a._foddersData=b.data or g.mainData.superMapMapFodderData:getFodderData()
a._marchColorManager=MarchColorManager:new({
parent=a.mapIns:getMap(),
mapIns=a.mapIns
})
a._entityBatchManager=FodderEntityBatchManager:new({
parent=a,
mapIns=a.mapIns,
poolSize=5,
mapScene=a.mapScene
})
a._marchRouteManager=a.mapIns.marchRouteManager
a._marchRouteManager.fodderEntitySystem=a
a._marchMoveManager=FodderMarchMoveManager:new({
entityBatchManager=a._entityBatchManager
})
a._fodderRouteManager=FodderRouteManager:new({
parent=a.mapIns:getMap(),
mapIns=a.mapIns,
systemIns=a
})
a:initSystem()
end
_B(_M,"_updateAllEntities",4788)
function initSystem(a)
a:scheduleUpdateWithPriorityLua(function(b)
a:_updateAllEntities(b)
end,0)
a:createAllUserEntities()
end
function _getFoddersData(a)
if a._foddersData then return a._foddersData end
if g.mainData and g.mainData.superMapMapFodderData then
return g.mainData.superMapMapFodderData:getFodderData()
end
return nil
end
function createAllUserEntities(a)
local b=a:_getFoddersData()
if not b then return end
local c=b:getAllUserListData()
for d,e in ipairs(c)do
a:addEntity(e)
end
end
function addEntity(a,b)
if b.CartId and b.CartState==g.superMapFodderConst.FODDERSTATE.FBCART_MARCH then
local c=a._entityBatchManager:addEntity(b)
if c then
c:setVisible(true)
c:setMarchColorManager(a._marchColorManager)
c:setFodderRouteManager(a._fodderRouteManager)
if b.CartState==g.superMapFodderConst.FODDERSTATE.FBCART_MARCH then
a._marchMoveManager:startEntityMove(b.CartId,c)
end
end
end
end
function removeEntity(a,b)a:stopEntityMove(b)a._entityBatchManager:removeEntity(b)end
function startEntityMove(a,b)return a._marchMoveManager:startEntityMove(b)end
_B(_M,"changeEntityRate",1042,"stopEntityMove",1044,"isEntityMoving",1043,"_coorIdToWorldPos",7926)
function dispose(a)
a:_removeNoter()
if a._marchMoveManager then
a._marchMoveManager:stopAllMoves()
a._marchMoveManager=nil
end
if a._marchColorManager then
a._marchColorManager:dispose()
a._marchColorManager=nil
end
if a._entityBatchManager then
a._entityBatchManager:dispose()
a._entityBatchManager=nil
end
if a._fodderRouteManager then
a._fodderRouteManager:dispose()
a._fodderRouteManager=nil
end
super.dispose(a)
end end end,true)
_R("game/modules/fodderBattle/mapView/mapComponent/fodderRoute/FodderEntityTouchCpt",function(...) module(...,_SU"BaseUI",_PS)
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
SuperMapTimeUtil=_RM"fodderBattle.enterView.SuperMapTimeUtil"
_B(_M,"createInstance",239,"ctor",3230)
function _addNoter(a)
regNotification(g.superMapFodderConst.CC_PUSH_CART_COORID_CHANGE,a._onCartCoorIdChange,a)
regNotification(g.superMapFodderConst.CC_NOTE_MAP_SCALE,a._onMapScale,a)
regNotification(g.superMapFodderConst.CC_NOTE_ONINTERFACE_NORMAL,a._onInterfaceNormal,a)
regNotification(g.superMapFodderConst.CC_PUSH_CAR_ACCOUNT,a._onMarchCartAccount,a)
end
function _removeNoter(a)
if hasNotification(g.superMapFodderConst.CC_PUSH_CART_COORID_CHANGE,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_CART_COORID_CHANGE,a)
end
if hasNotification(g.superMapFodderConst.CC_NOTE_MAP_SCALE,a)then
removeNotification(g.superMapFodderConst.CC_NOTE_MAP_SCALE,a)
end
if hasNotification(g.superMapFodderConst.CC_NOTE_ONINTERFACE_NORMAL,a)then
removeNotification(g.superMapFodderConst.CC_NOTE_ONINTERFACE_NORMAL,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_CAR_ACCOUNT,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_CAR_ACCOUNT,a)
end
end
function _onMarchCartAccount(a,b)
if not a.fodderInfoDto or not a.fodderInfoDto.CartId then return end
local c=b.data.CartId
if c~=a.fodderInfoDto.CartId then return end
local d=g.mainData.superMapMapFodderData.userData.userSelfInfo.BaseUserInfo.Uid
if a.mapIns.userSystem._marchRouteManager:getPreviewRoute(d,a.fodderInfoDto.CartId)then
a.mapIns.userSystem._marchRouteManager:removePreviewRoute(d,true)
end
end
function _onInterfaceNormal(a)
if not a.fodderInfoDto or not a.fodderInfoDto.CartId then return end
local b=g.mainData.superMapMapFodderData.userData.userSelfInfo.BaseUserInfo.Uid
if a.mapIns.userSystem._marchRouteManager:getPreviewRoute(b,a.fodderInfoDto.CartId)then
a.mapIns.userSystem._marchRouteManager:removePreviewRoute(b,true)
end
end
function initMapScale(a)
local b=a.mapIns:getMapScaRatio()
a:setScale(b)
a:onSetScaleY(a.isFlipY)
end
function _onMapScale(a,b)
local c=b.data
local d=c.newSca
a:setScale(d)
a:onSetScaleY(a.isFlipY)
end
function onSetScaleY(a,b)
a.isFlipY=b
if a.isFlipY then
local c=math.abs(a:getScaleY())
a:setScaleY(-c)
end
end
function _onCartCoorIdChange(a,b)
if not a.fodderInfoDto or not a.fodderInfoDto.CartId then return end
local c=g.mainData.superMapMapFodderData.userData.userSelfInfo.BaseUserInfo.Uid
if a.mapIns.userSystem._marchRouteManager:getPreviewRoute(c,a.fodderInfoDto.CartId)then
a:refreshPreviewRoute()
end
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fodder_touch")
a.panel:setAnchorPoint(1,0.5)
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Button_1"]=function()
local b=g.mainData.superMapMapFodderData:getUserData()
local c=b:getSelfBaseUserWarInfo()
local d=c.State
if d==g.superMapFodderConst.EGuildWarUserState.GWUS_WATCH or d==g.superMapFodderConst.EGuildWarUserState.GWUS_DEAD or d==g.superMapFodderConst.EGuildWarUserState.GWUS_GAME_OVER then
return
end
a.phase,a.startTime,a.countTime=SuperMapTimeUtil:getcountDown()
if a.phase==g.superMapFodderConst.COMPETITIONFB_STATE.SPECTATE then
return
end
a:refreshPreviewRoute()
g.moduleManager.open(g.panelNameConst.superMapFodderBattleClickBuildingPanel,{cartId=a.fodderInfoDto.CartId,mapIns=a.mapIns})
end
return b
end
_B(_M,"createTabSound",1912)
function initData(a,b)
a._proxy=SuperMapMapProxy:ins()
a.fodderInfoDto=b.fodderInfoDto
a.mapIns=b.mapIns
a.isFlipY=false
a:initMapScale()
end
function refreshPreviewRoute(a)
local b=a.fodderInfoDto.BaseMarch.CurrentBuildId
local c=g.tiledUtil:simplreKeyToCoor(b)
local d=MapCoorDto:new(c)
local e,f=a._proxy:getPath(d,a.mapIns)
local h=g.mainData.superMapMapFodderData.userData.userSelfInfo.BaseUserInfo.Uid
a.mapIns.userSystem._marchRouteManager:createPreviewRoute(h,f,{cartId=a.fodderInfoDto.CartId})
end
_B(_M,"dispose",973) end)
_R("game/modules/fodderBattle/mapView/mapComponent/fodderRoute/FodderMarchMoveManager",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",3392)
function startEntityMove(a,b)
local c=a._entityBatchManager:getEntity(b)
if not c then
return false
end
a:stopEntityMove(b)
c:startMarchMove()
return true
end
function changeEntityPath(a,b)
if not b then
return false
end
local c=a._entityBatchManager:getEntity(b)
if not c then
return false
end
a:stopEntityMove(b)
c:resetMarchMove()
return true
end
function changeEntityRate(a,b)
if not b then
return false
end
local c=a._entityBatchManager:getEntity(b)
if not c then
return false
end
c:changeMarchRate()
end
_B(_M,"stopEntityMove",2781,"stopAllMoves",2,"isEntityMoving",2869,"getEntityMoveStatus",36,"getAllMovingEntities",2,"cleanupInvalidMoves",2)
function dispose(a)a:stopAllMoves()super.dispose(a)end end)
_R("game/modules/fodderBattle/mapView/mapComponent/prop/PropEntity",function(...) module(...,_SU"BaseUI",_PS)
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
function createInstance(a)return CCSprite:createWithSpriteFrameName("item_banchesuo.png")end
function dispose(a)
if a.headFrame then
a.headFrame:removeFromParentAndCleanup(true)
a.headFrame=nil
end
super.dispose(a)
end
function ctor(a,b)
super.ctor(a)
b=b or{}
if not b.mapIns then
print("Warning: UserEntity requires mapIns parameter")
return
end
a.data={}
a.headFrame=nil
a.mapIns=b.mapIns
a._floatingAction=nil
a._originalY=nil
a._originalScale=1.0
a._isFloating=false
a._floatHeight=5
a._floatDuration=1.0
a._rotateAngle=3
a._scaleFactor=0.1
end
function setData(a,b)
a.propDto=b or{}
a:setHeadIcon()
a:setEntityPosition()
a:startFloatingAnimation()
end
function setHeadIcon(a)
local b=a.propDto:getDb()
local c=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(b.item_spine..".png")
if c then
a:setDisplayFrame(c)
end
end
function setEntityPosition(a)
local b=a.propDto.ItemBaseInfo.CoorId
local c=g.tiledUtil:simplreKeyToCoor(b)
local d=ccp(0,50)
if b then
local e=a.mapIns:getMap():convertCoorGToP(c,ccp(0,0),true)
local f=ccpAdd(e,d)
if f then
a:setPosition(f)
end
end
end
function startFloatingAnimation(a)
if a._isFloating then
return
end
a._isFloating=true
a._originalY=a:getPositionY()
a._originalScale=a:getScale()
local b=CCMoveBy:create(a._floatDuration,ccp(0,a._floatHeight))
local c=CCMoveBy:create(a._floatDuration,ccp(0,-a._floatHeight))
b=CCEaseSineInOut:create(b)
c=CCEaseSineInOut:create(c)
local d=CCSequence:createWithTwoActions(b,c)
local e=CCRepeatForever:create(d)
local f=CCRotateBy:create(a._floatDuration,a._rotateAngle)
local g=CCRotateBy:create(a._floatDuration,-a._rotateAngle)
f=CCEaseSineInOut:create(f)
g=CCEaseSineInOut:create(g)
local h=CCSequence:createWithTwoActions(f,g)
local i=CCRepeatForever:create(h)
local j=CCScaleTo:create(a._floatDuration,
a._originalScale+a._scaleFactor)
local k=CCScaleTo:create(a._floatDuration,
a._originalScale-a._scaleFactor)
j=CCEaseSineInOut:create(j)
k=CCEaseSineInOut:create(k)
local l=CCSequence:createWithTwoActions(j,k)
local m=CCRepeatForever:create(l)
a:runAction(e)
a:runAction(i)
a:runAction(m)
a._verticalAction=e
a._rotateAction=i
a._scaleAction=m
end
function stopFloatingAnimation(a)
if a._verticalAction then
a:stopAction(a._verticalAction)
a._verticalAction=nil
end
if a._rotateAction then
a:stopAction(a._rotateAction)
a._rotateAction=nil
end
if a._scaleAction then
a:stopAction(a._scaleAction)
a._scaleAction=nil
end
if a._originalY then
local b=a:getPositionX()
a:setPositionY(a._originalY)
end
if a._originalScale then
a:setScale(a._originalScale)
a:setRotation(0)
end
a._isFloating=false
end end)
_R("game/modules/fodderBattle/mapView/mapComponent/prop/PropEntityBatchManager",function(...) module(...,seeall("lib.Class"),_PS)
PropEntity=_RM"fodderBattle.mapView.mapComponent.prop.PropEntity"
_B(_M,"ctor",6163)
function addResCache(a)
g.assetManager:addSpriteFrame(string.format("%s%s",g.resPathConst.fodderPropPath,"prop/prop"))
end
function removeResCache(a)
g.assetManager:removeSpriteFrame(string.format("%s%s",g.resPathConst.fodderPropPath,"prop/prop"))
end
function initBatchNode(a)
if not a.parent then return end
a.batchNode=CCSpriteBatchNode:create(string.format("%s%s.pvr.ccz",g.resPathConst.fodderPropPath,"prop/prop"),1000)
if a.batchNode then
local b=1
if a.mapIns and a.mapIns:getMap()then
b=a.mapIns:getMap():getTileMaxZOrder()+(g.superMapFodderConst and g.superMapFodderConst.ITEM_ZORDR_LV and g.superMapFodderConst.ITEM_ZORDR_LV.prop or 20001)
end
a.batchNode:setZOrder(b)
a.parent:addChild(a.batchNode)
end
end
function initEntityPool(a)
for b=1,a.poolSize do
local c=PropEntity:new({mapIns=a.mapIns})
c:setVisible(false)
if a.batchNode then
a.batchNode:addChild(c)
end
table.insert(a.entityPool,c)
end
end
function getEntityFromPool(a,b)
if#a.entityPool>0 then
local c=table.remove(a.entityPool,#a.entityPool)
return c
else
local d=PropEntity:new({mapIns=a.mapIns})
if a.batchNode then
a.batchNode:addChild(d)
end
return d
end
end
_B(_M,"returnEntityToPool",6220)
function addEntity(a,b)
if not b then return nil end
local c=b.ItemBaseInfo and b.ItemBaseInfo.ItemId
if not c then return nil end
if a.entities[c]then
a:removeEntity(c)
end
local d=a:getEntityFromPool(b)
if not d then return nil end
d:setData(b)
d:setVisible(true)
a.entities[c]=d
return d
end
_B(_M,"removeEntity",3857,"getEntity",758,"getAllEntities",80,"setEntitiesVisible",5522,"updateEntitiesPosition",5391,"updateEntityPosition",4142,"clearAllEntities",3065,"getPoolStatus",4552,"dispose",5366) end)
_R("game/modules/fodderBattle/mapView/mapComponent/prop/PropEntitySystem",function(...) module(...,_SU"BaseUI",_PS)
PropEntity=_RM"fodderBattle.mapView.mapComponent.prop.PropEntity"
PropEntityBatchManager=_RM"fodderBattle.mapView.mapComponent.prop.PropEntityBatchManager"
SuperMapMapProxy=_RM"superMapCopy.mapView.mapProxy.SuperMapMapProxy"
function _addNoter(a)
regNotification(g.superMapFodderConst.CC_PUSH_ITEM_APPEAR_EVENT,a.onNewItem,a)
regNotification(g.superMapFodderConst.CC_PUSH_ITEM_PICK_SUCCESS_EVENT,a._onItemPickUpEnd,a)
regNotification(g.superMapFodderConst.CC_PUSH_ITEM_DROP_SUCCESS_EVENT,a.onItemDrop,a)
end
function _removeNoter(a)
if hasNotification(g.superMapFodderConst.CC_PUSH_ITEM_APPEAR_EVENT,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_ITEM_APPEAR_EVENT,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_ITEM_PICK_SUCCESS_EVENT,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_ITEM_PICK_SUCCESS_EVENT,a)
end
if hasNotification(g.superMapFodderConst.CC_PUSH_ITEM_DROP_SUCCESS_EVENT,a)then
removeNotification(g.superMapFodderConst.CC_PUSH_ITEM_DROP_SUCCESS_EVENT,a)
end
end
_B(_M,"onItemDrop",5822,"onNewItem",5822)
function _onItemPickUpEnd(a,b)local c=b.data a:removeEntity(c.ItemId)end
_B(_M,"ctor",3507)
function _initData(a,b)
b=b or{}
a.mapIns=b.mapIns
a._propData=g.mainData.superMapMapFodderData.propData
a._entityBatchManager=PropEntityBatchManager:new({
parent=a,
mapIns=a.mapIns,
poolSize=20
})
a:initSystem()
end
function initSystem(a)a:createAllPropEntities()end
function createAllPropEntities(a)
local b=a._propData:getAllPickableProp()
for c,d in ipairs(b)do
local e=a._entityBatchManager:addEntity(d)
if e then
e:setVisible(true)
end
end
end
function addEntity(a,b)
local c=a._entityBatchManager:addEntity(b)
if c then
c:setVisible(true)
end
end
function removeEntity(a,b)a._entityBatchManager:removeEntity(b)end
function dispose(a)
a:_removeNoter()
if a._entityBatchManager then
a._entityBatchManager:dispose()
a._entityBatchManager=nil
end
super.dispose(a)
end end)
_R("game/modules/fodderBattle/mapView/mapComponent/route/FodderRouteCpt",function(...) module(...,_SU"BaseUI",_PS)
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
PathTargetBuilder=_RM"fodderBattle.mapView.mapAlgo.route.PathTargetBuilder"
function ctor(a,b)super.ctor(a,b)a:initData(b)end
_B(_M,"createInstance",239)
function initData(a,b)
a.path=b.path
a.cartId=b.cartId
a.stepIndex=b.stepIndex or 1
a.isReady=false
a:createCurrentRoute(a.cartId,a.path,a.stepIndex)
end
function createCurrentRoute(a,b,c,d)
a.effects={}
local e=#c-1
for f=d,e do
local h=c[f]
local i=c[f+1]
if d==1 then
g.uiEffectUtil:delayDoCallback(a,10*(f-1),function()
local b=g.uiEffectUtil:playArmature("fodderBattle_path","fodderBattle_path",ccp(0,0),0,a)
b:setAnchorPoint(ccp(0.55,1.0))
a.effects[f]=b
local c=math.atan2(i.y-h.y,i.x-h.x)
b:setPosition(h)
b:setRotation(90-c/math.pi*180)
end)
else
local j=g.uiEffectUtil:playArmature("fodderBattle_path","fodderBattle_path",ccp(0,0),0,a)
j:setAnchorPoint(ccp(0.55,1.0))
a.effects[f]=j
local k=math.atan2(i.y-h.y,i.x-h.x)
j:setPosition(h)
j:setRotation(90-k/math.pi*180)
end
end
local l=#c
if d==1 then
g.uiEffectUtil:delayDoCallback(a,20*(l-1),function()
a.isReady=true
end)
else
a.isReady=true
end
end
function onNewStep(a,b)
for c,d in pairs(a.effects)do
if c<b then
d:removeFromParentAndCleanup(true)
a.effects[c]=nil
end
end
end
_B(_M,"resetRoute",6089,"_rebuildPath",4713,"_calcDuration",6289,"startRoute",4990,"_runNext",7729,"stop",2067)
function dispose(a)
for b,c in pairs(a.effects)do
c:removeFromParentAndCleanup(true)
end
a.effects={}
a:removeFromParentAndCleanup(true)
end end)
_R("game/modules/fodderBattle/mapView/mapComponent/route/FodderRouteManager",function(...) module(...,seeall("lib.Class"),_PS)
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
FodderRouteCpt=_RM"fodderBattle.mapView.mapComponent.route.FodderRouteCpt"
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
function ctor(a,b)
super.ctor(a)
a:addResCache()
b=b or{}
a.proxy=SuperMapMapProxy:ins()
a.parent=b.parent
a.mapIns=b.mapIns
a.batchRouteNode=nil
a.fodderRoutes={}
a.timer=g.timerManager:addTimer(32/g.uiEffectUtil.FrameRate,a.onTimer,nil,0,a)
a:initBatchRouteNode()
a:regNote()
end
function addResCache(a)g.assetManager:loadRes("common/fodderBattle_path")end
function removeResCache(a)g.assetManager:removeRes("common/fodderBattle_path")end
function initBatchRouteNode(a)
if not a.parent then return end
a.batchRouteNode=Layout:create()
if a.batchRouteNode then
local b=1
if a.mapIns and a.mapIns:getMap()then
b=a.mapIns:getMap():getTileMaxZOrder()+(g.superMapFodderConst and g.superMapFodderConst.ITEM_ZORDR_LV and g.superMapFodderConst.ITEM_ZORDR_LV.route or 20001)
end
a.batchRouteNode:setZOrder(b-1)
a.parent:addChild(a.batchRouteNode)
end
end
function onTimer(a)
a.flag=((a.flag or 0)+1)%2
if not a.batchRouteNode then
g.timerManager:removeTimer(a.timer)
return
end
if a.flag==0 then
for b,c in pairs(a.fodderRoutes)do
if c.isReady then
c:runAction(CCFadeTo:create((30)/60,255))
end
end
else
for d,e in pairs(a.fodderRoutes)do
if e.isReady then
e:runAction(CCFadeTo:create((30)/60,0))
end
end
end
end
function createCurrentRoute(a,b,c,d)
if not b or not c then
print("Warning: Invalid parameters for createCurrentRoute")
return nil
end
local e=d
a:ensureUidEntry(b)
if a.fodderRoutes[b]then
a:removeCurrentRoute(b)
end
local f=FodderRouteCpt:new({path=c,cartId=b,stepIndex=e})
a.fodderRoutes[b]=f
a.batchRouteNode:addChild(f)
end
_B(_M,"ensureUidEntry",36)
function getCurrentRoute(a,b)
if a.fodderRoutes[b]then
return a.fodderRoutes[b]
end
return nil
end
function getFodderRoutes(a,b)return a.fodderRoutes[b]end
function getAllRoutes(a)return a.fodderRoutes end
function removeCurrentRoute(a,b)
if not a.fodderRoutes[b]then return end
local c=a.fodderRoutes[b]
if c then
c:dispose()
end
a.fodderRoutes[b]=nil
end
function clearAllRoutes(a)a.fodderRoutes={}end
function onNewStep(a,b,c,d)
if a.fodderRoutes[b]then
a.fodderRoutes[b]:onNewStep(c)
end
end
function regNote(a)
regNotification(g.superMapFodderConst.CC_PUSH_CAR_ACCOUNT,a.onCancelRoute,a)
end
function removeNote(a)removeNotification(g.superMapFodderConst.CC_PUSH_CAR_ACCOUNT,a)end
function onCancelRoute(a,b)
if not b or not b.data then
return
end
local c=b.data.CartId
a:removeCurrentRoute(c)
end
function dispose(a)
a:removeNote()
g.timerManager:removeTimer(a.timer)
a:clearAllRoutes()
if a.batchRouteNode then
if a.batchRouteNode:getParent()then
a.batchRouteNode:removeFromParentAndCleanup(true)
end
a.batchRouteNode=nil
end
a:removeResCache()
a.fodderRoutes=nil
a.parent=nil
a.mapIns=nil
super.dispose(a)
end end)
_R("game/modules/fodderBattle/mapView/mapComponent/route/FogOfWarCpt",function(...) module(...,_SU"BaseUI",_PS)
SuperMapMapProxy=_RM"fodderBattle.mapView.mapProxy.SuperMapMapProxy"
function createInstance(a)return CCSprite:createWithSpriteFrameName("landframe_zhezhao.png")end
function ctor(a,b)
super.ctor(a,b)
b=b or{}
a._proxy=SuperMapMapProxy:ins()
a._mapIns=b.mapIns
a._coorId=nil
a:setVisible(true)
a:setAnchorPoint(ccp(0.5,0.5))
end
function setMapIns(a,b)a._mapIns=b end
function setCoorId(a,b,c)a._coorId=b a:setNodePosition(c)end
function setNodePosition(a,b)
if not a._coorId then return end
local c=g.tiledUtil:simplreKeyToCoor(a._coorId)
if not c then return end
if a._mapIns and a._mapIns:getMap()and a._mapIns:getMap().convertCoorGToP then
local d=a._mapIns:getMap():convertCoorGToP(c,ccp(0,0),true)
if d then
a:setPosition(d)
return
end
end
end
function setFogVisible(a,b)a:setVisible(b and true or false)end
function dispose(a)
a._mapIns=nil
a._coorId=nil
a:removeFromParentAndCleanup(true)
end end)
_R("game/modules/fodderBattle/mapView/mapComponent/route/FogOfWarManager",function(...) module(...,seeall("lib.Class"),_PS)
FogOfWarCpt=_RM"fodderBattle.mapView.mapComponent.route.FogOfWarCpt"
function ctor(a,b)
super.ctor(a)
a:addResCache()
b=b or{}
a._mapIns=b.mapIns
a.parent=b.parent or a._mapIns
a.visionManager=b.visionManager
a._fogNodes={}
a:initBatchNode()
a:_initFogNodes()
end
_B(_M,"addResCache",2540,"removeResCache",2542)
function initBatchNode(a)
if not a.parent then return end
local b=string.format("%s%s",g.resPathConst.superMapColorPath,"tileColor")
a.batchNode=CCSpriteBatchNode:create(string.format("%s.pvr.ccz",b))
if a.batchNode then
local c=1
if a._mapIns and a._mapIns:getMap()then
c=a._mapIns:getMap():getTileMaxZOrder()+(g.superMapFodderConst and g.superMapFodderConst.ITEM_ZORDR_LV and g.superMapFodderConst.ITEM_ZORDR_LV.vision or 30001)
end
a.batchNode:setZOrder(c)
a.parent:addChild(a.batchNode)
end
end
function _initFogNodes(a)
if not a._mapIns or not a._mapIns:getMap().applyFuncOnAllGrids then
return
end
a._mapIns:getMap():applyFuncOnAllGrids(function(b)
local c=a._mapIns:getMap():getTileOnCoor(b)
if(c)then
local d=a._mapIns:getMap():getCoorId(b)
local e=g.tiledUtil:simplreCoorToKey(b)
local f=FogOfWarCpt:new({
mapIns=a._mapIns,
})
f:setCoorId(e)
f:setVisible(true)
if a.batchNode then
a.batchNode:addChild(f)
end
a._fogNodes[e]=f
end
end)
local b=g.mainData.superMapMapFodderData.guildsData
local c=b:getSelfGuildInfo()
local d=c:getGuildHomeCoorArr()
for e,f in ipairs(d)do
local h=g.tiledUtil:simplreCoorToKey(f)
local i=a._fogNodes[h]
if i then i:removeFromParentAndCleanup(true)end
a._fogNodes[h]=nil
end
end
function _showFog(a,b)
if not b then return end
local c=a._fogNodes[b]
if not c then return end
c:setVisible(true)
end
function _hideFog(a,b)
local c=a._fogNodes[b]
if not c then return end
c:setVisible(false)
end
function refreshByVisionSet(a)
for b,c in pairs(a._fogNodes)do
if not a.visionManager._banVisionCoorIds[b]and a.visionManager._visionCoorIds[b]and a.visionManager._visionCoorIds[b]>0 then
a:_hideFog(b)
else
a:_showFog(b)
end
end
end
function clearAll(a)
for b,c in pairs(a._fogNodes)do
if c then
c:setFogVisible(false)
end
end
a._lastVisibleSet={}
end
function dispose(a)
for b,c in pairs(a._fogNodes)do
if c then
c:dispose()
end
a._fogNodes[b]=nil
end
super.dispose(a)
end end)
_R("game/modules/fodderBattle/mapView/mapComponent/route/MarchColorCpt",function(...) module(...,_SU"BaseUI",_PS)
function createInstance(a)return CCSprite:createWithSpriteFrameName("landframe_self.png")end
function ctor(a,b)super.ctor(a)end
function updatePosition(a,b,c)a:setPosition(ccp(b,c))end
function setColor(a,b)
local c=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(b)
if c then
a:setDisplayFrame(c)
else
print("Warning: Default avatar frame not found:",b)
end
end
function dispose(a)
if a.sprite then
a.sprite:removeFromParentAndCleanup(true)
a.sprite=nil
end
super.dispose(a)
end end)
_R("game/modules/fodderBattle/mapView/mapComponent/route/MarchColorManager",function(...) module(...,seeall("lib.Class"),_PS)
MarchColorCpt=_RM"fodderBattle.mapView.mapComponent.route.MarchColorCpt"
function ctor(a,b)
super.ctor(a)
a:addResCache()
b=b or{}
a.parent=b.parent
a.mapIns=b.mapIns
a.batchColorNode=nil
a.activeColors={}
a:initBatchColorNode()
end
function addResCache(a)
g.assetManager:addSpriteFrame(string.format("%s%s",g.resPathConst.superMapPath,"tileColor/tileColor"))
end
function removeResCache(a)
g.assetManager:removeSpriteFrame(string.format("%s%s",g.resPathConst.superMapPath,"tileColor/tileColor"))
end
function initBatchColorNode(a)
if not a.parent then return end
a.batchColorNode=CCSpriteBatchNode:create("tiledMap/tileColor/tileColor.pvr.ccz",1000)
if a.batchColorNode then
local b=1
if a.mapIns and a.mapIns:getMap()then
b=a.mapIns:getMap():getTileMaxZOrder()+(g.superMapFodderConst and g.superMapFodderConst.ITEM_ZORDR_LV and g.superMapFodderConst.ITEM_ZORDR_LV.route_color or 20001)
end
a.batchColorNode:setZOrder(b)
a.parent:addChild(a.batchColorNode)
end
end
function createColor(a,b,c)
if not b then return nil end
c=c or{}
local d=a.activeColors[b]
if not d then
d=MarchColorCpt:new()
if not d then
print("Warning: Failed to create MarchColorCpt instance for uid:",b)
return nil
end
if a.batchColorNode then
a.batchColorNode:addChild(d)
end
a.activeColors[b]=d
end
if c.position then
d:updatePosition(c.position.x,c.position.y)
else
d:updatePosition(0,0)
end
if c.color then
d:setColor(c.color)
end
if c.visible~=nil then
d:setVisible(c.visible)
else
d:setVisible(false)
end
return d
end
function getColor(a,b)return a.activeColors[b]end
function removeColor(a,b)
local c=a.activeColors[b]
if not c then return end
a.activeColors[b]=nil
if c.dispose then
c:dispose()
end
end
function getAllColors(a)return a.activeColors end
function setColorsVisible(a,b,c)
local d=a.activeColors[b]
if d then
d:setVisible(c)
end
end
function updateColorsPosition(a,b)
for c,d in pairs(b or{})do
local e=a.activeColors[c]
if e and d.x and d.y then
e:updatePosition(d.x,d.y)
end
end
end
function updateColorPosition(a,b,c)
local d=a.activeColors[b]
if d and c then
d:updatePosition(c.x,c.y)
end
end
function clearAllColors(a)
for b,c in pairs(a.activeColors)do
if c.dispose then
c:dispose()
end
end
a.activeColors={}
end
function dispose(a)
a:clearAllColors()
if a.batchColorNode then
end
a:removeResCache()
super.dispose(a)
end end)
_R("game/modules/fodderBattle/mapView/mapComponent/route/MarchMoveManager",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",3392)
function startEntityMove(a,b,c)
local d=a._entityBatchManager:getEntity(b)
if not d then
return false
end
d:setEntityPosition()
if(c~=nil)then
d:setEntityVisible(c)
else
d:setEntityVisible(true)
end
a:stopEntityMove(b)
d:startMarchMove()
return true
end
function changeEntityRate(a,b)
local c=a._entityBatchManager:getEntity(b)
if not c then
return false
end
c:changeMarchRate()
end
_B(_M,"stopEntityMove",2781,"stopAllMoves",2,"isEntityMoving",2869,"getEntityMoveStatus",36,"getAllMovingEntities",2,"cleanupInvalidMoves",2)
function dispose(a)a:stopAllMoves()super.dispose(a)end end)
