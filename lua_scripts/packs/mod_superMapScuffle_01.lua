local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/superMapScuffle/SuperMapNetwork",function(...) module(...,seeall("lib.Class"),_PS)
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
sendNotification(g.superMapScuffleConst.CC_NOTE_NETWORKCLOSED)
a.mConn=nil
a._timestamp_map={}
a._timestamp_last_send=nil
if a.mContext[kETClosedEvent]~=nil then
local b=a.mContext[kETClosedEvent]
b[1]()
end
end
_B(_M,"sendMsg",8022,"close",2953,"regPushCallback",4961,"removePushCallback",4217) end)
_R("game/modules/superMapScuffle/SuperMapProxy",function(...) module(...,_SC"BaseProxy",_PS)
SuperMapScuffleConst=_RC"SuperMapScuffleConst"
SuperMapTimeUtil=_RM"superMapScuffle.enterView.SuperMapTimeUtil"
SuperMapRankItemDto=_RM"superMapScuffle.mapView.mapDto.SuperMapRankItemDto"
_ins=nil
_B(_M,"ins",951,"ctor",5690,"toString",5,"essentialData",684,"parseData",2)
function getTeamRankListData(a,b,c)
local d=SuperMapTimeUtil:getCurPhases()[4]
local e=SuperMapTimeUtil:getcountDown()
local f=d
if e==SuperMapScuffleConst.COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE and SuperMapTimeUtil:getIsMonthly(f)then
f=f-1
end
if e==SuperMapScuffleConst.COMPETITION_PHASE.PREPARATION_PHASE and not SuperMapTimeUtil:getIsMonthly(f)then
f=f-1
end
g.network:sendMsg("crossCrazyWar.getGuildRankList",function(c)a:upDataSuccessed(c,b)end,{f})
end
function getPersonRankListData(a,b)
g.network:sendMsg("crossCrazyWar.getPersonalRankList",function(c)a:upDataSuccessed(c,b)end,{0,50})
end
function getSmashRankList(a,b)
local c=SuperMapTimeUtil:getCurPhases()[4]
local d=SuperMapTimeUtil:getcountDown()
local e=c
if d==SuperMapScuffleConst.COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE and SuperMapTimeUtil:getIsMonthly(e)then
e=e-1
end
if d==SuperMapScuffleConst.COMPETITION_PHASE.PREPARATION_PHASE and not SuperMapTimeUtil:getIsMonthly(e)then
e=e-1
end
g.network:sendMsg("crossCrazyWar.getSmashRankList",function(c)a:upDataSuccessed(c,b)end,{e})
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
a.guildsData=g.mainData.superMapScuffleMapData.guildsData
a.userData=g.mainData.superMapScuffleMapData.userData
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
print(a.rankTabIndex,"==========1==1",g.util:tableToString(a._rankDataMap[a.rankTabIndex]["self_data"]))
if c then
c()
end
end
_B(_M,"getRankListContentData",1311,"getSelfContent",1801,"onSendGetGuildLeaderInfo",7141,"getFriendMoreData",7749)
function getRewardViewDataByType(a,b)
if a._rewardDatas[b]then
return a._rewardDatas[b]
end
a._rewardDatas[b]={}
local c=g.databaseManager.superMapRobRewardReader:getIdsByConditionStr(string.format('reward_type = "%d"',b))
for d,e in pairs(c)do
local f=g.databaseManager.superMapRobRewardReader:getRowById(e)
table.insert(a._rewardDatas[b],f)
end
return a._rewardDatas[b]
end
function getTaskInfo(a,b)
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_SCUFFLE_GETTASKINFO,function(c)a:onGetTaskInfo(c,b)end)
end
function onGetTaskInfo(a,b,c)g.mainData.superMapScuffleTaskData:parseData(b)c()end
function recvTaskReward(a,b,c)
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_SCUFFLE_RECVTASKREWARD,function(d)a:onRecvTaskReward(d,b,c)end,{b})
end
function onRecvTaskReward(a,b,c,d)
if b=="ok"then
for e,f in pairs(c)do
a:getTaskDataByTaskId(f)[2]=g.timeManager:getServerTime()
end
d()
sendNotification(g.superMapScuffleConst.CC_NOTE_MAP_TASK_RP)
g.mainData.superMapScuffleTaskData:updateRedState()
end
end
function getTaskDataByTaskId(a,b)
return g.mainData.superMapScuffleTaskData:getTaskDataByTaskId(b)
end
function getTaskListByTargetType(a,b)
a._taskDatas[b]={}
local c=g.databaseManager.superMapRobTaskReader:getIdsByConditionStr(string.format('target_type = "%d"',b))
for d,e in pairs(c)do
local f=g.databaseManager.superMapRobTaskReader:getRowById(e)
table.insert(a._taskDatas[b],f)
end
return a._taskDatas[b]
end end)
_R("game/modules/superMapScuffle/SuperMapScene",function(...) module(...,_SU"BaseScene",_PS)
SuperMapTimeUtil=_RM"superMapScuffle.enterView.SuperMapTimeUtil"
SuperMapScuffleConst=_RC"SuperMapScuffleConst"
SuperMapMapProxy=_RM"superMapScuffle.mapView.mapProxy.SuperMapMapProxy"
MapDataDto=_RU"tiledMap.mapDto.MapDataDto"
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
SuperMapSmallMapView=_RM"superMapScuffle.mapView.maps.SuperMapSmallMapView"
SuperMapTiledMap=_RM"superMapScuffle.mapView.maps.SuperMapTiledMap"
SuperMapScuffleTiledMap=_RM"superMapScuffle.mapView.maps.SuperMapScuffleTiledMap"
TiledMapCamera=_RU"tiledMap.TiledMapCamera"
SuperMapBtnsItem=_RM"superMapScuffle.mapView.mapComponent.SuperMapBtnsItem"
SuperMapPriceItem=_RM"superMapScuffle.mapView.mapComponent.SuperMapPriceItem"
SuperMapReviveItem=_RM"superMapScuffle.mapView.mapComponent.SuperMapReviveItem"
SuperMapChatItem=_RM"superMapScuffle.mapView.mapComponent.SuperMapChatItem"
SuperMapTimeItem=_RM"superMapScuffle.mapView.mapComponent.SuperMapTimeItem"
SuperMapVictoryTipsItem=_RM"superMapScuffle.mapView.mapComponent.SuperMapVictoryTipsItem"
SuperMapUnLockTipsCpt=_RM"superMapScuffle.mapView.mapComponent.SuperMapUnLockTipsCpt"
function dispose(a)
a:_removeNoter()
a._proxy.network:close()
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
if a.countDown then
a.countDown:dispose()
a.countDown:removeFromParentAndCleanup(true)
a.countDown=nil
end
a:removePhaseTime()
a:removeResCache()
a:stopBgMusic()
super.dispose(a)
end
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
g.mainData.superMapScuffleMapData:setLoginRet(b)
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
a.builderData=g.mainData.superMapScuffleMapData.builderData
a.userData=g.mainData.superMapScuffleMapData.userData
a.guildsData=g.mainData.superMapScuffleMapData.guildsData
a._proxy.builderData=g.mainData.superMapScuffleMapData.builderData
a._proxy.userData=g.mainData.superMapScuffleMapData.userData
a._proxy.guildsData=g.mainData.superMapScuffleMapData.guildsData
a:initScene()
a:sceneReady()
end
_B(_M,"addResCache",4978,"removeResCache",4979)
function _addNoter(a)
regNotification(g.superMapScuffleConst.CC_NOTI_TOUCH_MAP,a.mapTouchHandler,a)
regNotification(g.superMapScuffleConst.CC_HIDE_MAP_ITEMS,a.mapItemHideHandler,a)
regNotification(g.superMapScuffleConst.CC_PUSH_USER_REVIVE_CHANGE,a.userReviveHandler,a)
regNotification(g.superMapScuffleConst.CC_PUSH_USER_STATE_CHANGE,a.userStateHandler,a)
regNotification(g.superMapScuffleConst.CC_SET_LOCALIZATION,a.setLocalizationHandler,a)
regNotification(g.noteConst.NETWORK_CLOSE,a.onClosedEvent,a)
regNotification(g.superMapScuffleConst.CC_NOTE_NETWORKCLOSED,a.onClosedEvent,a)
regNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_END,a.onBattleEnd,a)
regNotification(g.superMapScuffleConst.CC_PUSH_BUILD_GUILD_CHANGE,a.onBuildGuildChange,a)
regNotification(g.superMapScuffleConst.CC_PUSH_BATTLE_RESULT,a.onBattleResult,a)
regNotification(g.superMapScuffleConst.CC_NOTI_PUSH_ALLDATA,a.regPushAllData,a)
regNotification(g.superMapScuffleConst.CC_PUSH_BUILD_HP_CHANGE,a.regPushBuildListChange,a)
regNotification(g.superMapScuffleConst.CC_NOTE_CLOSE_RANDOM_BUILD_USER_RETURN,a.regPushUserReturn,a)
regNotification(g.superMapScuffleConst.CC_NOTE_OPEN_RANDOM_BUILD,a.regPushRandomMainPop,a)
end
function _removeNoter(a)
if hasNotification(g.superMapScuffleConst.CC_NOTI_TOUCH_MAP,a)then
removeNotification(g.superMapScuffleConst.CC_NOTI_TOUCH_MAP,a)
end
if hasNotification(g.superMapScuffleConst.CC_HIDE_MAP_ITEMS,a)then
removeNotification(g.superMapScuffleConst.CC_HIDE_MAP_ITEMS,a)
end
if hasNotification(g.superMapScuffleConst.CC_PUSH_USER_REVIVE_CHANGE,a)then
removeNotification(g.superMapScuffleConst.CC_PUSH_USER_REVIVE_CHANGE,a)
end
if hasNotification(g.superMapScuffleConst.CC_PUSH_USER_STATE_CHANGE,a)then
removeNotification(g.superMapScuffleConst.CC_PUSH_USER_STATE_CHANGE,a)
end
if hasNotification(g.superMapScuffleConst.CC_SET_LOCALIZATION,a)then
removeNotification(g.superMapScuffleConst.CC_SET_LOCALIZATION,a)
end
if hasNotification(g.superMapScuffleConst.CC_NOTE_NETWORKCLOSED,a)then
removeNotification(g.superMapScuffleConst.CC_NOTE_NETWORKCLOSED,a)
end
if hasNotification(g.noteConst.NETWORK_CLOSE,a)then
removeNotification(g.noteConst.NETWORK_CLOSE,a)
end
if hasNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_END,a)then
removeNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_END,a)
end
if hasNotification(g.superMapScuffleConst.CC_PUSH_BUILD_GUILD_CHANGE,a)then
removeNotification(g.superMapScuffleConst.CC_PUSH_BUILD_GUILD_CHANGE,a)
end
if hasNotification(g.superMapScuffleConst.CC_PUSH_BATTLE_RESULT,a)then
removeNotification(g.superMapScuffleConst.CC_PUSH_BATTLE_RESULT,a)
end
if hasNotification(g.superMapScuffleConst.CC_NOTI_PUSH_ALLDATA,a)then
removeNotification(g.superMapScuffleConst.CC_NOTI_PUSH_ALLDATA,a)
end
if hasNotification(g.superMapScuffleConst.CC_PUSH_BUILD_HP_CHANGE,a)then
removeNotification(g.superMapScuffleConst.CC_PUSH_BUILD_HP_CHANGE,a)
end
if hasNotification(g.superMapScuffleConst.CC_NOTE_CLOSE_RANDOM_BUILD_USER_RETURN,a)then
removeNotification(g.superMapScuffleConst.CC_NOTE_CLOSE_RANDOM_BUILD_USER_RETURN,a)
end
if hasNotification(g.superMapScuffleConst.CC_NOTE_OPEN_RANDOM_BUILD,a)then
removeNotification(g.superMapScuffleConst.CC_NOTE_OPEN_RANDOM_BUILD,a)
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
if b>=g.superMapScuffleConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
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
local b=g.databaseManager.clanContendRobReader:getRowById(1)
local c=0.2
a.sMap:setScaleAct(c)
end
b["Button_small"]=function(...)
local b=g.databaseManager.clanContendRobReader:getRowById(1)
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
_B(_M,"createTabSound",6422,"onClosedEvent",4703)
function clickRebornBtn(a)
if not a:checkIsCanReborn()then
return
end
local b=a.userData.userSelfInfo
local c=g.databaseManager.clanContendRobReader:getRowById(1)
local d=c["free_life"]-b.FreeReviveNum
local e=lang("translate_3603")
if d<=0 then
e=lang("translate_3604")
end
g.alertManager:showAlert(
e,
function(...)
if a:checkIsCanReborn()then
a:sendReborn()
end
end,
lang("friend_18"),
nil,
lang("ui_2568"),
lang("friend_20"),
true
)
end
function checkIsCanReborn(a)
local b=a.userData:getSelfBaseUserWarInfo()
local c=b.State
if c==g.superMapScuffleConst.EGuildWarUserState.GWUS_MARCH then
g.alertSuspend:showAlert(string.format(lang("translate_3605")))
return false
end
local d=a._proxy:getSelfIsFight()
if d then
g.alertSuspend:showAlert(string.format(lang("translate_3606")))
return false
end
if c==g.superMapScuffleConst.EGuildWarUserState.GWUS_GAME_OVER then
g.alertSuspend:showAlert(string.format(lang("translate_3607")))
return false
end
if c~=g.superMapScuffleConst.EGuildWarUserState.GWUS_DEF_ATK then
return false
end
return true
end
_B(_M,"sendReborn",2851,"showMask",1595,"moveHideItems",7817,"mapItemHideHandler",6931,"userReviveHandler",4338)
function userStateHandler(a,b)
local c=b.data
if c.uid==a.userData.userSelfInfo.BaseUserInfo.Uid then
if c.oldSt==g.superMapScuffleConst.EGuildWarUserState.GWUS_MARCH then
g.alertSuspend:showAlert(lang("translate_3608"))
AudioEngine.playEffectByID(93)
end
end
if a.userData.userSelfInfo.BaseUserWarInfo.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_DEAD then
local d=b.data
if d.uid==a.userData.userSelfInfo.BaseUserInfo.Uid then
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.superMapScuffleClickBuildingPanel_2)then
g.moduleManager.close(g.panelNameConst.superMapScuffleClickBuildingPanel_2)
end
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.superMapScuffleClickBuildingInfoPanel)then
g.moduleManager.close(g.panelNameConst.superMapScuffleClickBuildingInfoPanel)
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
a.notPlayGuide=true
a:addScuffleSuperMap()
a:addScuffleSuperMapSmallMapView()
local e=string.format("%s%s",g.resPathConst.UiSource,"clanContend/clanContend_title2.png")
a.Image_title:loadTexture(e)
a:initItems()
a.curPhase=0
a:setItemsStateByPhase()
a:setRoundState()
a:addPhaseTime()
end
function createCountDown(a)
local b=function()
a.countDown:dispose()
a.countDown:removeFromParentAndCleanup(true)
a.countDown=nil
end
local c={}
c.endCb=b
c.cur_round=a.curRound
a.countDown=SuperMapUnLockTipsCpt:new(c)
a.countDown:startTimer()
a.Panel_daojishi:addChild(a.countDown)
end
function setRoundState(a)
local b,c,d=SuperMapTimeUtil:getcountDown()
local e=g.databaseManager.clanContendRobReader:getRowById(1)
local f=c
local h=#e.openTime
for i,j in ipairs(e.openTime)do
f=f+j
local k=g.timeManager:getServerTime()
if k==f-5 then
a:createCountDown()
end
if k<=f then
h=i-1
break
end
end
if not a.curRound or h>a.curRound then
a.curRound=h
sendNotification(g.superMapScuffleConst.CC_NOTE_ROUND_CHANGE,{curRound=a.curRound,startTime=c})
end
end
function setItemsStateByPhase(a)
a.phase,a.startTime,a.countTime=SuperMapTimeUtil:getcountDown()
if a.curPhase==a.phase then
return
end
sendNotification(g.superMapScuffleConst.CC_NOTI_PHASE_CHANGE,{oldPhase=a.curPhase,nowPhase=a.phase})
a.curPhase=a.phase
if a.curPhase==SuperMapScuffleConst.COMPETITION_PHASE.PROTECT_PHASE or a.curPhase==g.superMapScuffleConst.COMPETITION_PHASE.CONFUSED_PHASE or a.curPhase==SuperMapScuffleConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
if not a.userData.userSelfInfo.BaseUserWarInfo:isGameOver()and a.userData.userSelfInfo.BaseUserWarInfo.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_WATCH then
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
if a.curPhase==SuperMapScuffleConst.COMPETITION_PHASE.COMPETITION_PREPARE then
a.Button_juntuan:setVisible(true)
a.Button_shouhui:setVisible(true)
a:showMask(true)
elseif a.curPhase==SuperMapScuffleConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
a.Button_juntuan:setVisible(true)
a.Button_shouhui:setVisible(true)
elseif a.curPhase==SuperMapScuffleConst.COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE then
a.Button_juntuan:setVisible(false)
a.Button_shouhui:setVisible(false)
else
a.Button_juntuan:setVisible(false)
a.Button_shouhui:setVisible(false)
end
end
function addPhaseTime(a)
local b=function()
a:setItemsStateByPhase()
a:setRoundState()
end
a.timerId=g.timerManager:addTimer(1,b)
end
_B(_M,"removePhaseTime",2580,"initItems",7900)
function mapTouchHandler(a,b)
local c,d,e=SuperMapTimeUtil:getcountDown()
if c<=g.superMapScuffleConst.COMPETITION_PHASE.COMPETITION_PREPARE then
g.alertSuspend:showAlert(string.format(lang("translate_3609")))
return
end
if c==g.superMapScuffleConst.COMPETITION_PHASE.CONFUSED_PHASE and g.timeManager:getServerTime()>=e then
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
_B(_M,"mapMoveEvent",7934,"onBattleEnd",6078,"playBgMusic",1055,"stopBgMusic",200,"onBuildGuildChange",1516)
function pushMainPopData(a,b)
if not b or next(b)==nil then return end
for c,d in ipairs(b)do
local e=d.rm
local f=d.add
if e and f then
if e.guildId==a.userData.userSelfInfo.BaseUserInfo.GuildId then
local h=a.guildsData:getGuildInfoById(f.guildId)
local i=g.databaseManager.superMapRobCityReader:getRowById(f.buildId)
local j={40,i.city_name,h.GuildName,h.ServerId}
sendNotification(g.noteConst.PALY_MAIN_POP,j)
elseif f.guildId==a.userData.userSelfInfo.BaseUserInfo.GuildId then
local k=a.guildsData:getGuildInfoById(e.guildId)
local l=g.databaseManager.superMapRobCityReader:getRowById(f.buildId)
local m={39,k.GuildName,k.ServerId,l.city_name}
sendNotification(g.noteConst.PALY_MAIN_POP,m)
end
end
end
end
function regPushRandomMainPop(a)local b={41}sendNotification(g.noteConst.PALY_MAIN_POP,b)end
function onBattleResult(a,b)
local c=b.data
sendNotification(g.superMapScuffleConst.CC_NOTI_GAME_OVER)
if a.Button_start then
a.Button_start:setVisible(false)
end
local d=g.moduleManager.getCurrentSceneName()
if d==g.sceneNameConst.superMapScuffleScene then
g.moduleManager.close(g.panelNameConst.superMapScuffleRankPanel)
g.moduleManager.open(g.panelNameConst.superMapScuffleGameOverPanel,c)
else
a.gameOverData=c
a.isOpenGameOverPanel=true
end
a.phase,a.startTime,a.countTime=SuperMapTimeUtil:getcountDown()
end
function upToTop(a)
if a.isOpenGameOverPanel then
g.moduleManager.open(g.panelNameConst.superMapScuffleGameOverPanel,a.gameOverData)
a.isOpenGameOverPanel=false
end
end
_B(_M,"regPushBuildListChange",7074,"testSpine",8276,"regStaySocket",1608)
function regEnterScuffle(a,b)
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
a:addScuffleSuperMap()
a:addScuffleSuperMapSmallMapView()
end
function addScuffleSuperMap(a)
local b=
MapDataDto:new(
{
mapType=g.tiledMapConst.HEXAGONAL_MAP,
filePath=string.format("%s%s.tmx",g.resPathConst.superMapPath,"clanContendRob_map"),
mapInitPos=ccp(0,0),
mapId=1
}
)
local c=CCDirector:getCurrentTime()
a.sMap=SuperMapScuffleTiledMap:new()
local d=a:getTouchPriority()or-2
a.sMap:regMapData(b,a.Panel_map,g.superMapScuffleConst.CC_NOTI_TOUCH_MAP,d)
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
end
_B(_M,"addScuffleSuperMapSmallMapView",6945)
function regPushUserReturn(a)g.alertSuspend:showAlert(lang("translate_3886"))end end)
_R("game/modules/superMapScuffle/enterView/SuperMapEnterPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapTimeUtil=_RM"superMapScuffle.enterView.SuperMapTimeUtil"
SuperMapEnterProxy=_RM"superMapScuffle.enterView.SuperMapEnterProxy"
SuperMapConst=_RC"SuperMapScuffleConst"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRankcell=_RM"superMapScuffle.enterView.cell.SuperMapRankcell"
SuperMapOpponentcell=_RM"superMapScuffle.enterView.cell.SuperMapOpponentcell"
function ctor(a)
super.ctor(a)
g.mainData.superMapScuffleData:resetState()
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
a.Image_onHook_red:setVisible(false)
a.Image_title=a.layout:getUIByName("Image_title")
a.Image_title:loadTexture("jsonUI/uiSource/clanContend/clanContend_title2.png")
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function refreshOnHookRed(a,b)
local c=b.data
a.Image_onHook_red=a.layout:getUIByName("Image_onHook_red")
a.Image_onHook_red:setVisible(g.mainData.superMapScuffleData:checkOnHookRedPoint(c))
end
function setSignInfo(a)
local b=g.mainData.superMapScuffleData:getMatchConfigDB()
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
i=lang("translate_3887")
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
local k=((b>=c.REGISTRATION_DISPLAY_PHASE and b<=c.COMPETITION_PREPARE)
or b==c.COMPETITION_BRAWL_PHASE)and#h==0
a.Panel_rule:setVisible((f or k)and d)
a:_updateTabState()
a.signBtn:setVisible(a.curPhase==c.REGISTRATION_PHASE and not a.proxy:isSign())
f=(a.curPhase>c.REGISTRATION_DISPLAY_PHASE and a.curPhase<=c.COMPETITION_PREPARE)
or a.curPhase==c.COMPETITION_BRAWL_PHASE
a.fightBtn:setVisible(f)
d=not a.proxy:getIsMonthly(a.proxy:getCurPhase()[4])
f=a.curPhase==c.REGISTRATION_PHASE or a.curPhase==c.REGISTRATION_DISPLAY_PHASE
a.isSign:setVisible(a.proxy:isSign()and f and d)
a:setSignInfo()
a.zhousaiPanel:setVisible(not a.proxy:getIsMonthly(a.curPage))
j=lang("ui_4209")
local l=g.mainData.superMapScuffleData:getBfIndex(a.curPage)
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
g.mainData.superMapScuffleData:setCurPage()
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
g.moduleManager.open(g.panelNameConst.superMapScuffleRewardViewPanel)
end
b["Button_back"]=function()
a:close()
end
b["Button_zhanbao"]=function()
g.moduleManager.open(g.panelNameConst.superMapScuffleFightReportTeamPanel,a.curPage)
end
b["Button_onHook"]=function()
a.proxy:getOnHookInfo(function(a)
g.moduleManager.open(g.panelNameConst.superMapScuffleOnHookPanel,a)
end)
end
for c=1,5 do
b[string.format("Button_week_%d",c)]=function()
a.curPage=c
g.mainData.superMapScuffleData:setCurPage(a.curPage)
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
_B(_M,"_updateTabState",6434,"initTimer",7229,"setTaskRpState",1626,"_addNoter",5547,"_removeNoter",4611,"removeListView",4259,"dispose",4350)
function getName(a)return g.panelNameConst.superMapScuffleEnterPanel end end)
_R("game/modules/superMapScuffle/enterView/SuperMapEnterProxy",function(...) module(...,_SC"BaseProxy",_PS)
SuperMapTimeUtil=_RM"superMapScuffle.enterView.SuperMapTimeUtil"
SuperMapConst=_RC"SuperMapScuffleConst"
LegionCrossServerConst=_RC"LegionCrossServerConst"
_ins=nil
_B(_M,"ins",951)
function essentialData(a)return{g.mainData.superMapScuffleData}end
_B(_M,"ctor",223,"getPageData",245,"getRoundSession",728,"getIsMonthly",749,"getPagePhase",4885,"getCurPhase",244)
function getSelfRankInfo(a,b)return g.mainData.superMapScuffleData:getSelfRankInfo(b)end
function getRankPlayers(a,b)return g.mainData.superMapScuffleData:getRankList(b)end
function getOpponentPlayers(a)return g.mainData.superMapScuffleData:getCondidateList()end
function getPromotedList(a)return g.mainData.superMapScuffleData:getromotedList()end
function getCondition(a)return g.mainData.superMapScuffleData:getCondition()end
function sendPromoted(a,b)
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_SCUFFLE_GRTPROMOTED,function(a,b)
g.moduleManager.open(g.panelNameConst.superMapScuffleSchedulePanel,a)
end,{})
end
function sendSign(a,b)
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_SCUFFLE_REGISTER,function(a,b)
if a.ret=="no_permission"then
return g.alertSuspend:showAlert(lang("translate_3612"))
end
g.mainData.superMapScuffleData:setCondition(a.limit)
if a.ret=="limit"then
return g.alertSuspend:showAlert(lang("translate_3613"))
end
if a.ret=="have_reg"then
g.alertSuspend:showAlert(lang("translate_3614"))
g.mainData.superMapScuffleData:setIsSign()
end
if a.ret=="ok"then
g.alertSuspend:showAlert(lang("translate_3615"))
g.mainData.superMapScuffleData:setIsSign()
end
sendNotification(g.noteConst.NOTE_CROSSGUILDWAR_RNTER_REFRESH)
end,{})
end
function sendMatch(a,b)
if not g.mainData.superMapScuffleData:canJoin()then
return g.alertSuspend:showAlert(lang("translate_3616"))
end
g.moduleManager.open(g.sceneNameConst.superMapScuffleScene,{isRequest=false},true)
end
function sendGuildRankList(a,b,c)
if#g.mainData.superMapScuffleData:getRankList(b)>0 then
c()
return
end
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_SCUFFLE_GUILDRANK,function(a,d)
g.mainData.superMapScuffleData:setRankList(a.rank_list,b)
g.mainData.superMapScuffleData:setBfIndex(a.bf_index,b)
c()
end,{tonumber(b)})
end
function sendGuildPromotedList(a,b)
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_SCUFFLE_GRTPROMOTED,function(a,c)
g.mainData.superMapScuffleData:setPromotedList(a)
b()
end,{})
end
function getOnHookInfo(a,b)
g.network:sendMsg(
g.netConst.CS_CC_GET_ONHOOK_INFO_SCUFFLE,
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
g.netConst.CS_CC_RECEIVE_PORCEED_SCUFFLE,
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
function isSign(a)return g.mainData.superMapScuffleData:getIsSign()end
function canJoin(a)return g.mainData.superMapScuffleData:canJoin()end
function openMapLegionInfo(a,b,c)
local d=g.mainData.superMapScuffleData:getMatchConfigDB()
local e,f=SuperMapTimeUtil:getRoundAndBeiginTime()
local h=g.mainData.superMapScuffleData:getCurPage()or SuperMapTimeUtil:getCurPhases()[4]
local i=a:getIsMonthly(h)
if c and i then
local j=SuperMapTimeUtil:getCurSessionPhases(h)
local k=SuperMapConst.COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE
if g.timeManager:getServerTime()<j[k][1]+f+d.reserveCount_time then
return g.alertSuspend:showAlert(lang("translate_3617"))
end
end
g.moduleManager.open(g.panelNameConst.superMapScuffleLegionInfoPanel,b)
end end)
_R("game/modules/superMapScuffle/enterView/SuperMapLegionInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapLegionInfoProxy=_RM"superMapScuffle.enterView.SuperMapLegionInfoProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapLegionInfocell=_RM"superMapScuffle.enterView.cell.SuperMapLegionInfocell"
SuperMapConst=_RC"SuperMapScuffleConst"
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
local j=g.mainData.superMapScuffleData:getLegionInfo()
for k,l in ipairs(j)do
l.guild_name=a.data.guild_name
end
a._listViewPlayerAdapter:resetData(j)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabSound",533,"createEventTable",533,"addNoter",2,"removeNoter",2,"dispose",2943)
function getName(a)return g.panelNameConst.superMapScuffleLegionInfoPanel end end)
_R("game/modules/superMapScuffle/enterView/SuperMapLegionInfoProxy",function(...) module(...,_SC"BaseProxy",_PS)
SuperMapTimeUtil=_RM"superMapScuffle.enterView.SuperMapTimeUtil"
SuperMapConst=_RC"SuperMapScuffleConst"
_ins=nil
_crossGuildId=nil
_B(_M,"ins",951,"ctor",223)
function _moduleRequestMethodName(a)
return g.netConst.CS_CROSSGUILDWAR_SCUFFLE_JOINMEMBERLIST
end
function parseData(a,b)g.mainData.superMapScuffleData:setLegionInfo(b)end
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
local e=g.mainData.superMapScuffleData:getCurPage()or d
return{e,a._crossGuildId}
end
_B(_M,"setRequestArgs",197) end)
_R("game/modules/superMapScuffle/enterView/SuperMapOnHookPanel",function(...) module(...,_SU"BasePanel",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapEnterProxy=_RM"superMapScuffle.enterView.SuperMapEnterProxy"
SuperMapOnHookCell=_RM"superMapScuffle.enterView.cell.SuperMapOnHookCell"
SuperMapOnHookRewardCell=_RM"superMapScuffle.enterView.cell.SuperMapOnHookRewardCell"
SuperMapTimeUtil=_RM"superMapScuffle.enterView.SuperMapTimeUtil"
function getName(a)return g.panelNameConst.superMapScuffleOnHookPanel end
_B(_M,"addNoter",2,"removeNoter",2)
function ctor(a,b,c)
super.ctor(a)
a.proxy=SuperMapEnterProxy:ins()
a.data=c
a.beginAccTime=a.data.start_time
a.buildInfo=a.data.build_info
local d=g.databaseManager.clanContendRobReader:getRowById(1)
a.maxAccTime=d.onHook_upperLimit
a.minAccTime=d.onHook_lowerLimit
a.stageChange=1
a:dataReady()
end
_B(_M,"dataReady",2357,"loadRes",2,"removeRes",2,"_initLayout",5882,"createTabEvent",7906,"createTabSound",1962,"initPanel",5026,"initReward",7164,"refreshPanel",159,"initListView",4534,"cellCreaterFunc",1796,"refreshListView",3705,"initRewardListView",4535,"cellCreaterRewardFunc",1797,"refreshRewardListView",6155,"updateTimer",3979,"updateTimeInfo",6421,"addTime",5568,"_lessTimerChangeFunc",8085,"_lessTimerComplete",168,"removeTime",2120,"dispose",5596) end)
_R("game/modules/superMapScuffle/enterView/SuperMapSchedulePanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapEnterProxy=_RM"superMapScuffle.enterView.SuperMapEnterProxy"
SuperMapTimeUtil=_RM"superMapScuffle.enterView.SuperMapTimeUtil"
_B(_M,"ctor",4812,"getProxy",241,"dataReady",1287,"initlayout",7899,"_createTitle",6740,"createTabSound",533,"createEventTable",533,"dispose",224)
function getName(a)return g.panelNameConst.superMapScuffleSchedulePanel end end)
_R("game/modules/superMapScuffle/enterView/SuperMapTimeUtil",function(...) module(...,_PS)
SuperMapScuffleConst=_RC"SuperMapScuffleConst"
config=g.mainData.superMapScuffleData:getMatchConfigDB()
SECONEDS_DAY=24*3600
phaseArry=nil
sessionPhasesArry=nil
_B(_M,"getRoundAndBeiginTime",5664,"getTotalSession",195,"getIsMonthly",946,"getCurSessionPhases",2305,"getSessionPhases",6620,"getCurPhases",5820,"getAllPhases",1481)
function reBuildPhase(a)
local b=0
local c={}
local d=nil
local e=config.enter_battlefield
local f=config.last_days
local g=SuperMapScuffleConst.COMPETITION_PHASE
local h,i=a:_getPhaseRange(config.process[1],1)
for j,k in ipairs(config.week_battle_day)do
h,i=a:_getPhaseRange(config.process[1],k)
if j<#config.week_battle_day then
table.insert(c,{b,h,g.PREPARATION_PHASE,j})
table.insert(c,{h,i,g.REGISTRATION_PHASE,j})
end
h,i=a:_getPhaseRange(config.process[2],k)
if j==#config.week_battle_day then
h=b
end
table.insert(c,{h,i-e,g.REGISTRATION_DISPLAY_PHASE,j})
table.insert(c,{i-e,i,g.COMPETITION_PREPARE,j})
h,i=a:_getPhaseRange(config.process[3],k)
table.insert(c,{h,i,g.COMPETITION_BRAWL_PHASE,j})
b=i
end
table.insert(c,{i,f*SECONEDS_DAY,g.COMPETITION_DISPLAY_PHASE,#config.week_battle_day})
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
if f==SuperMapScuffleConst.COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE then
g=SuperMapScuffleConst.COMPETITION_PHASE.COMPETITION_PREPARE
end
return e[3],h[g][1]+d,h[g][2]+d
end
return e[3],e[1]+d,e[2]+d
end
_B(_M,"getPageData",6244,"getOnhookPageData",7264) end)
_R("game/modules/superMapScuffle/enterView/cell/SuperMapLegionInfocell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapEnterProxy=_RM"superMapScuffle.enterView.SuperMapEnterProxy"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",2351,"setData",6991,"setHeadImage",7012,"initLayout",6775,"createTabSound",1987)
function createEventTable(a)
local b={}
b["Image_iconBg"]=function()
if g.mainData.userdata.server_id==a.data.server_id and g.mainData.userdata.pid==a.data.pid then
return
end
g.moduleManager.open(g.panelNameConst.superMapScuffleRanklistInfoPanel,a.data)
end
return b
end
_B(_M,"dispose",224) end)
_R("game/modules/superMapScuffle/enterView/cell/SuperMapOnHookCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapEnterProxy=_RM"superMapScuffle.enterView.SuperMapEnterProxy"
TemplateItem=_RS"item.TemplateItem"
_B(_M,"ctor",3061,"getProxy",241,"createEventTable",533,"createTabSound",533,"addResCache",2539,"removeResCache",2541,"initLayout",5362,"setData",2021,"updateCell",8063,"setReNodeState",2,"dispose",997) end)
_R("game/modules/superMapScuffle/enterView/cell/SuperMapOnHookRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapEnterProxy=_RM"superMapScuffle.enterView.SuperMapEnterProxy"
_B(_M,"ctor",3060,"getProxy",241,"addNoter",1467,"removeNoter",2831,"createEventTable",533,"createTabSound",533,"initLayout",6388)
function setData(a,b)
a.data=b
a.item=b.item
a.beginAccTime=b.beginAccTime
a.clanConfig=g.databaseManager.clanContendRobReader:getRowById(1)
a.maxAccTime=a.clanConfig.onHook_upperLimit
a.minAccTime=a.clanConfig.onHook_lowerLimit
a:initCell()
a:updateCell()
end
_B(_M,"initCell",6702,"updateItemNum",5700,"updateCell",5147,"dispose",3669) end)
_R("game/modules/superMapScuffle/enterView/cell/SuperMapOpponentcell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapEnterProxy=_RM"superMapScuffle.enterView.SuperMapEnterProxy"
_B(_M,"ctor",2351,"setData",7305,"_createTitle",6874,"initLayout",6774,"createTabSound",1987,"createEventTable",3497,"dispose",224) end)
_R("game/modules/superMapScuffle/enterView/cell/SuperMapRankcell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapEnterProxy=_RM"superMapScuffle.enterView.SuperMapEnterProxy"
_B(_M,"ctor",2351,"setData",7929,"_createTitle",6874,"initLayout",7273,"createTabSound",1987,"createEventTable",3222,"dispose",224) end)
_R("game/modules/superMapScuffle/mapView/cells/SuperMapBrawlItemInfoCell",function(...) module(...,_SU"BaseUI",_PS)
SuperMapMapProxy=_RM"superMapScuffle.mapView.mapProxy.SuperMapMapProxy"
SuperMapTimeUtil=_RM"superMapScuffle.enterView.SuperMapTimeUtil"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
_B(_M,"createInstance",239,"ctor",2550,"getProxy",243,"createEventTable",533,"createTabSound",533,"loadRes",2,"removeRes",2)
function addNoter(a)
regNotification(g.superMapScuffleConst.CC_PUSH_BUILD_HP_CHANGE,a.updateCityInfo,a)
regNotification(g.superMapScuffleConst.CC_NOTE_ROUND_CHANGE,a.onRoundChange,a)
regNotification(g.superMapScuffleConst.CC_PUSH_BUILD_GUILD_CHANGE,a.updateCityInfo,a)
regNotification(g.superMapScuffleConst.CC_NOTE_OPEN_RANDOM_BUILD,a.openRandomBuild,a)
regNotification(g.superMapScuffleConst.CC_NOTE_CLOSE_RANDOM_BUILD,a.closeRandomBuild,a)
end
function removeNoter(a)
if hasNotification(g.superMapScuffleConst.CC_PUSH_BUILD_HP_CHANGE,a)then
removeNotification(g.superMapScuffleConst.CC_PUSH_BUILD_HP_CHANGE,a)
end
if hasNotification(g.superMapScuffleConst.CC_NOTE_ROUND_CHANGE,a)then
removeNotification(g.superMapScuffleConst.CC_NOTE_ROUND_CHANGE,a)
end
if hasNotification(g.superMapScuffleConst.CC_PUSH_BUILD_GUILD_CHANGE,a)then
removeNotification(g.superMapScuffleConst.CC_PUSH_BUILD_GUILD_CHANGE,a)
end
if hasNotification(g.superMapScuffleConst.CC_NOTE_OPEN_RANDOM_BUILD,a)then
removeNotification(g.superMapScuffleConst.CC_NOTE_OPEN_RANDOM_BUILD,a)
end
if hasNotification(g.superMapScuffleConst.CC_NOTE_CLOSE_RANDOM_BUILD,a)then
removeNotification(g.superMapScuffleConst.CC_NOTE_CLOSE_RANDOM_BUILD,a)
end
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_city")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.Label_cityName=a.panel:getUIByName("Label_cityName")
a.Label_info=a.panel:getUIByName("Label_info")
a.ProgressBar_xue=a.panel:getUIByName("ProgressBar_xue")
a.Label_xue=a.panel:getUIByName("Label_xue")
a.Image_xuebg=a.panel:getUIByName("Image_xuebg")
a.Label_cityInfo=a.panel:getUIByName("Label_cityInfo")
a.Label_cityTime=a.panel:getUIByName("Label_cityTime")
end
_B(_M,"setData",5904,"initCell",2)
function updateCell(a)a:updateRandomInfo()end
function updateRandomInfo(a)
local b=a.item:getTileObjectDto()
if b:isRandomBuild()and b:getShowOfRandomBuild()then
local c=string.format(lang("translate_3890"),"00:00:00")
a.Label_cityTime:setText(c)
a.Label_cityTime:setVisible(true)
a.Label_cityInfo:setVisible(true)
local d,e=a.itemData:getRandomTmp()
local f,h,i=SuperMapTimeUtil:getcountDown()
if f==g.superMapScuffleConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
local j=g.timeUtil:getToday0AmTimeStamp(h)
local k=j+d+e
local l=g.timeManager:getServerTime()
local m=(((k-l)>0)and{k-l}or{0})[1]
local n=string.format(lang("translate_3890"),g.timeUtil:getTimeString(m))
a.Label_cityTime:setText(n)
a:addRandomTime(m)
end
elseif b:isRandomBuild()and not b:getShowOfRandomBuild()then
a.Label_cityTime:setVisible(false)
a.Label_cityInfo:setVisible(false)
else
a.Label_cityTime:setVisible(false)
a.Label_cityInfo:setVisible(true)
end
end
function updateCityInfo(a,b)
local c=a.itemData:defaultUnLock()
local d=a.itemData:isUnLock(a.curRound)
local e=a.cityDbReader.city_name
local f=lang("ui_4195")
if c and a.itemData:isHomeBuild()then
if a.itemData:isOccupied()then
local h=a.guildsData:getGuildInfoById(a.itemData.GuildId)
if not h then
local i=1
end
local j=h.GuildName or""
local k=h.ServerId%10000 or""
f=string.format("%s[s%s]",j,k)
if a.itemData.GuildId==a.userData.userSelfInfo.BaseUserInfo.GuildId then
a.Label_cityInfo:setColor(ccc3(255,252,0))
end
local l=string.format("%s\n%s",e,f)
a.Label_cityInfo:setText(l)
else
local m=string.format("%s\n%s",e,lang("translate_3891"))
a.Label_cityInfo:setText(m)
end
else
if d then
a.panel:setVisible(true)
a.Label_cityInfo:setColor(ccc3(255,255,255))
if a.itemData:isOccupied()then
local n=a.guildsData:getGuildInfoById(a.itemData.GuildId)
local o=n.GuildName or""
local p=n.ServerId%10000 or""
f=string.format("%s[s%s]",o,p)
if a.itemData.GuildId==a.userData.userSelfInfo.BaseUserInfo.GuildId then
a.Label_cityInfo:setColor(ccc3(255,252,0))
end
a.acc_time=g.timeManager:getServerTime()-a.itemData.OccupyTime
local q=string.format(lang("translate_3768"),e,f,a.acc_time)
a.Label_cityInfo:setText(q)
a:removeRoundTime()
a:addTime()
else
a:removeTime()
local r=string.format(lang("translate_3768"),e,f,"00:00:00")
a.Label_cityInfo:setText(r)
end
else
local s=g.timeManager:getServerTime()
local t=a.startTime+a.itemData:getRoundTmp()
local u=t-s
local v=string.format(lang("translate_3892"),u)
a.Label_cityInfo:setText(v)
a:addRoundTime(u)
end
end
end
function onRoundChange(a,b)
local c=b.data
a.curRound=c.curRound
a.startTime=c.startTime
a:updateCityInfo()
end
function addRoundTime(a,b)
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_cityInfo,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(b)
end
function _lessTimerChangeFunc(a,b)
return string.format(lang("translate_3892"),g.timeUtil:getTimeString(b))
end
_B(_M,"_lessTimerComplete",2,"removeRoundTime",2120)
function openRandomBuild(a,b)a:updateRandomInfo()end
function closeRandomBuild(a,b)a:updateRandomInfo()end
function addRandomTime(a,b)
a._timeRandomLblAdapter=LessTimeLabelAdapter:new()
a._timeRandomLblAdapter:regInfo(a.Label_cityTime,a._randomlessTimerChangeFunc,a,a._randomlessTimerComplete,a)
a._timeRandomLblAdapter:setLessTime(b)
end
function _randomlessTimerChangeFunc(a,b)
return string.format(lang("translate_3890"),g.timeUtil:getTimeString(b))
end
_B(_M,"_randomlessTimerComplete",2,"removeRandomTime",2123,"addTime",4541,"onTimer",7763,"removeTime",3698)
function dispose(a)
a:removeNoter()
a:removeRes()
a:removeTime()
a:removeRoundTime()
a:removeRandomTime()
super.dispose(a)
end end)
_R("game/modules/superMapScuffle/mapView/cells/SuperMapBuildEffectCell",function(...) module(...,_SM"superMap.mapView.cells.BaseSuperMapBuildEffectCell",_PS)
SuperMapMapProxy=_RM"superMapScuffle.mapView.mapProxy.SuperMapMapProxy"
SuperMapTimeUtil=_RM"superMapScuffle.enterView.SuperMapTimeUtil"
_uiJsonName="UI_clanContend_myEffect"
_constKey="superMapScuffleConst"
_mapDataKey="superMapScuffleMapData"
_proPhaseName="COMPETITION_BRAWL_PHASE"
_hasForbidRes=true
_hasFlagPanel=true
_hasLockPanel=true
_listenRoundChange=true
_listenPosChange=true
function onRoundChange(a,b)a:refreshRoundEffect(b.data.curRound)end
function refreshRoundEffect(a,b)
if not a.item:isUnLock({curRound=b})then
if not a.lockEffect then
a.lockEffect=g.uiEffectUtil:playArmature("clanContend_forbid","clanContend_forbid",ccp(0,0),0,a.Panel_lock,0)
a.Panel_lock:setVisible(true)
end
else
a.Panel_lock:setVisible(false)
end
end end)
_R("game/modules/superMapScuffle/mapView/cells/SuperMapClickBuildingBattleCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
_B(_M,"ctor",1015,"initLayout",7932)
function createTabEvent(a)
local b={}
b["Image_icon_left"]=function(...)
if a.userSelfInfo.BaseUserInfo.Uid==a.moreDto["left"].cg_uid then
return
end
g.moduleManager.open(g.panelNameConst.superMapScuffleRanklistInfoPanel,a.moreDto["left"])
end
b["Image_icon_right"]=function(...)
if not a.moreDto["right"]or a.userSelfInfo.BaseUserInfo.Uid==a.moreDto["right"].cg_uid then
return
end
g.moduleManager.open(g.panelNameConst.superMapScuffleRanklistInfoPanel,a.moreDto["right"])
end
return b
end
_B(_M,"createTabSound",3381)
function setData(a,b,c)
super.setData(a,b,c)
a.buildInfo=b.buildInfo
a.doBattleBeginArmyDto=b.doBattleBeginArmyDto
a.guildsData=g.mainData.superMapScuffleMapData.guildsData
a.userData=g.mainData.superMapScuffleMapData.userData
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
local i=g.databaseManager.superMapRobCityReader:getRowById(a.buildInfo.BuildId)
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
local b=g.databaseManager.clanContendRobReader:getRowById(1)
local c=g.timeManager:getServerTime()
local d=b.attackBuild_time
local e=a.doBattleBeginArmyDto.BeginTime+d-c
a.Label_32:setText(g.timeUtil:getTimeString(e))
a._timeLblAdapter:setLessTime(e)
end
end
_B(_M,"_lessTimerChangeFunc",1051,"_lessTimerComplete",168,"removeTime",2120,"dispose",2535) end)
_R("game/modules/superMapScuffle/mapView/cells/SuperMapClickBuildingCell1_2",function(...) module(...,_SU"BaseListViewCell",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",1015,"initLayout",6487)
function setData(a,b,c)
super.setData(a,b,c)
a.buildInfo=b.buildInfo
a.doBattleBeginArmyDto=b.doBattleBeginArmyDto
a.userData=g.mainData.superMapScuffleMapData.userData
a.selfInfo=a.userData:getSelfInfo()
a.userData=g.mainData.superMapScuffleMapData.userData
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
function setCityHead(a)
a:_removeCityHead()
local b=g.databaseManager.superMapRobCityReader:getRowById(a.buildInfo.BuildId)
a.head=ImageView:create()
a.head:ignoreContentAdaptWithSize(false)
a.head:setAnchorPoint(CCPoint(0.5,0.5))
a.head:setSize(CCSizeMake(65,65))
local c=string.format("%sclanContend/%s.png",g.resPathConst.UiSource,b["cityHead"])
a.head:loadTexture(c)
a.Image_right:addChild(a.head)
end
_B(_M,"_removeCityHead",2241,"setHeadImageLeft",6995,"setHeadImageRight",6996,"_removeHeadImage",2243,"_removeHeadImage2",2244)
function addTime(a)
if a._timeLblAdapter then
local b=g.databaseManager.clanContendRobReader:getRowById(1)
local c=g.timeManager:getServerTime()
local d=b.attackBuild_time
local e=a.doBattleBeginArmyDto.BeginTime+d-c
a.Label_time:setText(g.timeUtil:getTimeString(e))
a._timeLblAdapter:setLessTime(e)
end
end
_B(_M,"_lessTimerChangeFunc",1051,"_lessTimerComplete",168,"removeTime",2120,"dispose",2534) end)
_R("game/modules/superMapScuffle/mapView/cells/SuperMapClickBuildingCell2_2",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
SuperMapMapProxy=_RM"superMapScuffle.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"dispose",970,"ctor",2397,"initLayout",7742)
function createTabEvent(a)
local b={}
b["Button_fight"]=function(...)
local b=function()
g.util:shader(a.Button_fight,1,true)
sendNotification(g.superMapScuffleConst.CC_NOTE_GOTO_BATTLE_LIST)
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
a.userData=g.mainData.superMapScuffleMapData.userData
a.selfInfo=a.userData:getSelfInfo()
a.guildsData=g.mainData.superMapScuffleMapData.guildsData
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
_B(_M,"setBtnState",7904,"setUserState",6572,"_removeHeadImage",2243,"setHeadImage",6312) end)
_R("game/modules/superMapScuffle/mapView/cells/SuperMapClickBuildingInfoCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
SuperMapMapProxy=_RM"superMapScuffle.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"dispose",970,"ctor",2397,"initLayout",7639)
function setData(a,b,c)
super.setData(a,b,c)
a.buildInfo=b.buildInfo
a.userOtherDto=b.user
a.userData=g.mainData.superMapScuffleMapData.userData
a.guildsData=g.mainData.superMapScuffleMapData.guildsData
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
function setUserState(a)
if a.userOtherDto.BaseUserWarInfo.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_MARCH then
a.Image_zhuangtai:setVisible(true)
a.Image_zhuangtai2:setVisible(false)
else
a.Image_zhuangtai:setVisible(false)
a.Image_zhuangtai2:setVisible(true)
end
end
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
and c.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_DEF_ATK
and a.userSelfInfo.BaseUserWarInfo.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_DEF_ATK then
a.Button_battle:setTouchEnabled(true)
g.util:shader(a.Button_battle,0,true)
else
a.Button_battle:setTouchEnabled(false)
g.util:shader(a.Button_battle,1,true)
end
end
end
_B(_M,"setHeadImage",6285,"_removeHeadImage",2243)
function createTabEvent(a)
local b={}
b["Image_iconBg"]=function(...)
a.userData=g.mainData.superMapScuffleMapData.userData
a.userSelfInfo=a.userData:getSelfInfo()
if a.userSelfInfo.BaseUserInfo.Uid==a.moreDto.cg_uid then
return
end
g.moduleManager.open(g.panelNameConst.superMapScuffleRanklistInfoPanel,a.moreDto)
end
b["Button_battle"]=function(...)
local b=function()
g.util:shader(a.Button_battle,1,true)
sendNotification(g.superMapScuffleConst.CC_NOTE_GOTO_BATTLE_LIST)
end
a._proxy:sendChallenge(a.userOtherDto.BaseUserInfo.Uid,b)
end
return b
end
_B(_M,"setMoreData",7678,"createTabSound",3379) end)
_R("game/modules/superMapScuffle/mapView/cells/SuperMapEnemyAttackCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"dispose",970,"ctor",2719,"initLayout",5363)
function setData(a,b,c)
super.setData(a,b,c)
local d=b.userInfo.BaseUserInfo
local e=b.userInfo.BaseUserWarInfo
local f=b.guildInfo
a.Label_geren_name:setText(d.RoleName)
a.Label_juntuan_name:setText(f.GuildName)
a.Label_zhanli_num:setText(d.Power)
a.Label_tili_num:setText(e.Energy)
if e.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_MARCH then
a.Label_zhuangtai:setText(lang("translate_3629"))
else
a.Label_zhuangtai:setText(lang("translate_3630"))
end
local h=g.databaseManager.superMapRobCityReader:getRowById(e.BaseMarch.TargetBuildId)
a.Label_mubiao:setText(h.city_name)
a.BuildId=e.BaseMarch.TargetBuildId
a:setHeadImage(d)
end
_B(_M,"setHeadImage",6869,"_removeHeadImage",2243)
function createTabEvent(a)
local b={}
b["Button_chakan"]=function(...)
local b=a.builderData:getItemTableByBuildId(a.BuildId)
sendNotification(g.superMapScuffleConst.CC_SET_LOCALIZATION,{coor=b.coor})
g.moduleManager.close(g.panelNameConst.superMapScuffleEnemyAttackPanel)
end
return b
end
_B(_M,"createTabSound",1925) end)
_R("game/modules/superMapScuffle/mapView/cells/SuperMapFightReportPersonCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
SuperMapMapProxy=_RM"superMapScuffle.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"ctor",2415,"initLayout",5355,"createTabEvent",4553,"playFightReport",7720)
function createTabSound(a)
local b={}
b["Image_iconBg2"]=2
b["Panel_dianji"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function setData(a,b,c)
super.setData(a,b,c)
a:setAtkIsSelfData(b)
local d=g.databaseManager.superMapRobCityReader:getRowById(b.BuildId)
a.Label_didian1:setText(d.city_name)
a.Label_didian2:setText(d.city_name)
local e=b.BattleTime-g.timeUtil:getToday0AmTimeStamp(b.BattleTime)
a.Label_time1:setText(g.timeUtil:getTimeString(e))
a.Label_time2:setText(g.timeUtil:getTimeString(e))
end
_B(_M,"setAtkIsSelfData",8311,"_removeHeadImage",1601,"getAttackerOrDefenderByType",2304,"getVictoryOrDefeatByType",3111,"setHeadImage",6353) end)
_R("game/modules/superMapScuffle/mapView/cells/SuperMapFightReportTeamCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",1015,"initLayout",5359,"setData",6955,"setHeadImage",6869,"_removeHeadImage",2243)
function createTabEvent(a)
local b={}
b["Button_xiangqing"]=function(...)g.moduleManager.open(g.panelNameConst.superMapScuffleFightReportPersonPanel,a.data)end
return b
end
_B(_M,"createTabSound",1981) end)
_R("game/modules/superMapScuffle/mapView/cells/SuperMapItemInfoCell",function(...) module(...,_SU"BaseUI",_PS)
SuperMapMapProxy=_RM"superMapScuffle.mapView.mapProxy.SuperMapMapProxy"
SuperMapTimeUtil=_RM"superMapScuffle.enterView.SuperMapTimeUtil"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
_B(_M,"createInstance",239,"ctor",2550,"getProxy",243,"createEventTable",533,"createTabSound",533,"loadRes",2,"removeRes",2)
function addNoter(a)
regNotification(g.superMapScuffleConst.CC_PUSH_BUILD_HP_CHANGE,a.updateCityInfo,a)
regNotification(g.superMapScuffleConst.CC_PUSH_BUILD_GUILD_CHANGE,a.updateCityInfo,a)
end
function removeNoter(a)
if hasNotification(g.superMapScuffleConst.CC_PUSH_BUILD_HP_CHANGE,a)then
removeNotification(g.superMapScuffleConst.CC_PUSH_BUILD_HP_CHANGE,a)
end
if hasNotification(g.superMapScuffleConst.CC_PUSH_BUILD_GUILD_CHANGE,a)then
removeNotification(g.superMapScuffleConst.CC_PUSH_BUILD_GUILD_CHANGE,a)
end
end
_B(_M,"initLayout",7062,"setData",5904,"initCell",2,"updateCell",180,"updateCityInfo",7734,"updateOccupied",7302,"updateBlood",5208,"dispose",1684) end)
_R("game/modules/superMapScuffle/mapView/cells/SuperMapRandomBuildingCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapTimeUtil=_RM"superMapScuffle.enterView.SuperMapTimeUtil"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function dispose(a)a:removeRandomTime()super.dispose(a)end
_B(_M,"ctor",2719)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_random_cell")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Button_chakan"]=function(...)
sendNotification(g.superMapScuffleConst.CC_SET_LOCALIZATION,{coor=a.data.coor})
g.moduleManager.close(g.panelNameConst.superMapScuffleRandomBuildingPanel)
end
return b
end
function setData(a,b,c)
super.setData(a,b,c)
if b.GuildId~=0 then
a.guildsData=g.mainData.superMapScuffleMapData.guildsData
a.guildInfo=a.guildsData:getGuildInfoById(b.GuildId)
a.Label_juntuan_name:setText(a.guildInfo.GuildName)
a.Image_zhuangtai:setVisible(true)
else
a.Label_juntuan_name:setText(lang("ui_4491"))
a.Image_zhuangtai:setVisible(false)
end
local d=b:getDb()
local e=string.format("%s.png",d.build_res)
a.Image_iconBg:loadTexture(e)
local f=b:getCityDb()
a.Label_mubiao:setText(f.city_name)
a:setTime()
end
function setTime(a)
a:removeRandomTime()
local b,c=a.data:getRandomTmp()
local d,e,f=SuperMapTimeUtil:getcountDown()
local h=g.timeUtil:getToday0AmTimeStamp(e)
local i=h+b+c
local j=g.timeManager:getServerTime()
local k=(((i-j)>0)and{i-j}or{0})[1]
local l=g.timeUtil:getTimeString(k)
a.Label_time:setText(l)
a:addRandomTime(k)
end
function addRandomTime(a,b)
a._timeRandomLblAdapter=LessTimeLabelAdapter:new()
a._timeRandomLblAdapter:regInfo(a.Label_time,a._randomlessTimerChangeFunc,a,a._randomlessTimerComplete,a)
a._timeRandomLblAdapter:setLessTime(b)
end
_B(_M,"_randomlessTimerChangeFunc",1051,"_randomlessTimerComplete",2,"removeRandomTime",2123,"createTabSound",1925) end)
_R("game/modules/superMapScuffle/mapView/cells/SuperMapRankCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapProxy=_RM"superMapScuffle.SuperMapProxy"
FormationProxy=_RM("formation.FormationProxy"):ins()
HeroFormationInfo=_RS"heroOther.HeroFormationInfo"
SuperMapEnterProxy=_RM"superMapScuffle.enterView.SuperMapEnterProxy"
HeadIcon=_RU"headIcon.headIcon"
_lst_is_send=nil
_B(_M,"dispose",976,"ctor",8359,"setData",4317,"_refreshContent",7535,"getTexturePath",2045,"getRankIconPath",2044,"getContentPanel",733,"refreshContent",8407,"setHeadImage",6967,"_removeHeadImage",2243,"clearData",134)
function headHanlder(a)
if a.proxy.rankTabIndex==1 then
a.enterProxy:openMapLegionInfo(a.data)
elseif a.proxy.rankTabIndex==2 then
a.userData=g.mainData.superMapScuffleMapData.userData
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
_R("game/modules/superMapScuffle/mapView/cells/SuperMapRanklistTabCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapProxy=_RM"superMapScuffle.SuperMapProxy"
_B(_M,"ctor",4615,"init",6387,"setSelected",3787,"cancelSelected",3788,"setData",4316,"btnHandler",2955,"createEventTable",2629,"createTabSound",1958) end)
_R("game/modules/superMapScuffle/mapView/cells/SuperMapRewardViewCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapProxy=_RM"superMapScuffle.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRewardViewItemCell=_RM"superMapScuffle.mapView.cells.SuperMapRewardViewItemCell"
_B(_M,"ctor",3058,"initLayout",3439,"setData",4226,"initList",4838,"_cellBenefitCreater",4097,"_refreshContent",6922) end)
_A("game/modules/superMapScuffle/mapView/cells/SuperMapRewardViewItemCell","game/modules/fodderBattle/mapView/cells/SuperMapRewardViewItemCell")
_R("game/modules/superMapScuffle/mapView/cells/SuperMapTaskCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapProxy=_RM"superMapScuffle.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRewardViewItemCell=_RM"superMapScuffle.mapView.cells.SuperMapRewardViewItemCell"
_B(_M,"ctor",3059,"initlayout",7063,"setData",6974,"initList",4838,"_cellBenefitCreater",4097,"createTabEvent",6469,"createTabSound",1316,"setBtnState",7337) end)
_A("game/modules/superMapScuffle/mapView/mapComponent/RouteFinder","game/modules/superMap/mapView/mapComponent/RouteFinder")
_R("game/modules/superMapScuffle/mapView/mapComponent/SuperMapBtnsItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapProxy=_RM"superMapScuffle.SuperMapProxy"
SuperMapTimeUtil=_RM"superMapScuffle.enterView.SuperMapTimeUtil"
SuperMapScuffleConst=_RC"SuperMapScuffleConst"
_B(_M,"createInstance",239,"dispose",973)
function ctor(a)
super.ctor(a)
a.proxy=SuperMapProxy:ins()
a:setPosition(ccp(-60,190))
a:initLayout()
a.isShowItem=true
local b=function()
a:setTaskRpState()
a:_addNoter()
end
a.proxy:getTaskInfo(b)
end
function _addNoter(a)
regNotification(g.superMapScuffleConst.CC_NOTE_MAP_TASK_RP,a.setTaskRpState,a)
end
_B(_M,"_removeNoter",2835,"initLayout",5952,"setTaskRpState",1626)
function setCurPhase(a,b,c,d)
if b==SuperMapScuffleConst.COMPETITION_PHASE.COMPETITION_PREPARE then
a.Button_paihang:setVisible(false)
a.Button_zhanbao:setVisible(false)
a.Button_task:setVisible(false)
elseif b==SuperMapScuffleConst.COMPETITION_PHASE.PROTECT_PHASE or b==SuperMapScuffleConst.COMPETITION_PHASE.CONFUSED_PHASE or b==SuperMapScuffleConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
a.Button_paihang:setVisible(true)
a.Button_zhanbao:setVisible(true)
a.Button_task:setVisible(true)
else
a:isShow(false)
end
end
function createTabEvent(a)
local b={}
b["Button_buzhen"]=function(...)g.moduleManager.open(g.sceneNameConst.formationScene,nil,true)end
b["Button_paihang"]=function(...)g.moduleManager.open(g.panelNameConst.superMapScuffleRankPanel)end
b["Button_zhanbao"]=function(...)g.moduleManager.open(g.panelNameConst.superMapScuffleFightReportTeamPanel)end
b["Button_jiangli"]=function(...)g.moduleManager.open(g.panelNameConst.superMapScuffleRewardViewPanel)end
b["Button_guize"]=function(...)g.moduleManager.open(g.panelNameConst.introductionPanel,115)end
b["Button_task"]=function(...)g.moduleManager.open(g.panelNameConst.superMapScuffleTaskPanel)end
return b
end
function createTabSound(a)
local b={}
b["Button_buzhen"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_paihang"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhanbao"]=g.soundConst.SOUND_TASK
b["Button_jiangli"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_task"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_guize"]=g.soundConst.SOUND_TASK
return b
end
_B(_M,"isShow",1343,"moveHide",6291) end)
_R("game/modules/superMapScuffle/mapView/mapComponent/SuperMapBuilderEffectCpt",function(...) module(...,_SU"BaseUI",_PS)
SuperMapBuildEffectCell=_RM"superMapScuffle.mapView.cells.SuperMapBuildEffectCell"
_B(_M,"ctor",2671,"initData",2765,"initCpt",150,"refreshCpt",2)
function initEffectCell(a)
for b,c in pairs(a.builderItems)do
local d=c:getTileObjectDto()
if c:canInterface()then
local e={
item=c,
}
local f=SuperMapBuildEffectCell:new()
f:setData(e)
local g=c:getTileObjectDto()
local h=a.smTiledMapIns:getMap():convertCoorGToP(g.mapCoorDto.coor,ccp(0,0),true)
if not h then
h=ccp(c:getPosition())
end
local i=f:getSize()
f:setPosition(ccp(h.x-i.width/2,h.y))
a:addChild(f)
a.effectNodes[b]=f
end
end
end
_B(_M,"onMapScaling",3644,"clearEffectNodes",3982,"dispose",977) end)
_R("game/modules/superMapScuffle/mapView/mapComponent/SuperMapChatItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapScuffleConst=_RC"SuperMapScuffleConst"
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
if b==SuperMapScuffleConst.COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE then
a:isShow(false)
else
a:isShow(true)
end
end
_B(_M,"initLayout",5953,"onReceiveMainMSG",5712,"setChatInfo",6872,"setMessage",8009,"createTabEvent",4501,"createTabSound",1989,"isShow",1343,"moveHide",6294) end)
_R("game/modules/superMapScuffle/mapView/mapComponent/SuperMapItemInfoCpt",function(...) module(...,_SU"BaseUI",_PS)
SuperMapItemInfoCell=_RM"superMapScuffle.mapView.cells.SuperMapItemInfoCell"
SuperMapBrawlItemInfoCell=_RM"superMapScuffle.mapView.cells.SuperMapBrawlItemInfoCell"
SuperMapTimeUtil=_RM"superMapScuffle.enterView.SuperMapTimeUtil"
_B(_M,"ctor",3843,"loadRes",2,"removeRes",2,"addNoter",2,"removeNoter",2,"initData",2766,"initCpt",151)
function initItemInfo(a)
for b,c in pairs(a.builderItems)do
if c:canInterface()then
local d={
item=c,
}
local e=nil
local f,g,h=SuperMapTimeUtil:getcountDown()
e=SuperMapBrawlItemInfoCell:new()
e:setData(d)
local i=c:getTileObjectDto()
local j=a.smTiledMapIns:getMap():convertCoorGToP(i.mapCoorDto.coor,ccp(0,0),true)
if not j then
j=ccp(c:getPosition())
end
local k=e:getSize()
e:setPosition(ccp(j.x-k.width/2,j.y))
a:addChild(e)
a.itemInfoNodes[b]=e
end
end
end
_B(_M,"clearItemInfoNodes",3983,"dispose",2532) end)
_R("game/modules/superMapScuffle/mapView/mapComponent/SuperMapPriceItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapScuffleConst=_RC"SuperMapScuffleConst"
_B(_M,"createInstance",239,"dispose",1004,"ctor",5092)
function addBindSetter(a)
regNotification(g.superMapScuffleConst.CC_PUSH_USER_ENERGY_CHANGE,a._energyChange,a)
g.mainData.userdata:bindSetter("gold",a._goldChange,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a._itemChange,a)
end
function unbindSetter(a)
removeNotification(g.superMapScuffleConst.CC_PUSH_USER_ENERGY_CHANGE,a)
g.mainData.userdata:unbindSetter("gold",a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
_B(_M,"_goldChange",3216,"_itemChange",3515)
function getNumByTempId(a)
local b=g.databaseManager.clanContendRobReader:getRowById(1)
local c=b["free_life_item"][1][2]
return g.mainData.bagData:getNumByTempId(c),c
end
function setCurPhase(a,b,c,d)
if b==SuperMapScuffleConst.COMPETITION_PHASE.COMPETITION_PREPARE or b==SuperMapScuffleConst.COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE then
a:isShow(false)
else
a:isShow(true)
end
end
_B(_M,"initLayout",6814)
function _energyChange(a)
local b=g.databaseManager.clanContendRobReader:getRowById(1)
local c=b["initial_energy"]
local d=b["min_energy"]
local e=g.mainData.superMapScuffleMapData:getUserData()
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
b["Button_jia3"]=function(...)g.moduleManager.open(g.panelNameConst.superMapScuffleDirectRechargePanel)end
return b
end
_B(_M,"createTabSound",4383,"isShow",1343,"moveHide",6292) end)
_R("game/modules/superMapScuffle/mapView/mapComponent/SuperMapRanklistSelfNormalItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapProxy=_RM"superMapScuffle.SuperMapProxy"
HeadIcon=_RU"headIcon.headIcon"
_data=nil
_type=nil
_proxy=nil
_B(_M,"dispose",2514,"removeNoter",2,"addNoter",2,"ctor",3057,"initLayout",8222,"setData",2317,"updateView",8388,"setHeadImage",7307,"removeHeadImage",2230,"createInstance",239) end)
_R("game/modules/superMapScuffle/mapView/mapComponent/SuperMapReviveItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapMapProxy=_RM"superMapScuffle.mapView.mapProxy.SuperMapMapProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
SuperMapScuffleConst=_RC"SuperMapScuffleConst"
SuperMapTimeUtil=_RM"superMapScuffle.enterView.SuperMapTimeUtil"
_B(_M,"createInstance",239,"dispose",998,"ctor",5570,"initLayout",6815)
function setData(a,b)
local c=g.mainData.superMapScuffleMapData:getUserData()
local d=c.userSelfInfo
local e=g.databaseManager.clanContendRobReader:getRowById(1)
local f=g.timeManager:getServerTime()
local h=d.ReviveReduction or 0
local i=d.LastDeadTime+e["reborn_CD"]-h-f
i=((i>0)and{i}or{0})[1]
local j=e["free_life"]-d.FreeReviveNum
local k,l,m=SuperMapTimeUtil:getcountDown()
if k==g.superMapScuffleConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
j=99
end
a.reviveItem=e["free_life_item"]
local n=c:getSelfBaseUserWarInfo()
local o=n.State
a.maskFun(o==g.superMapScuffleConst.EGuildWarUserState.GWUS_DEAD)
a:setVisible(o==g.superMapScuffleConst.EGuildWarUserState.GWUS_DEAD)
if i>0 then
a:addTime(i)
end
local p=a.reviveItem[1][3]
a.Label_fuhuo_num:setText(p)
a.Image_di2:setVisible(j>0)
end
_B(_M,"addTime",5811,"_lessTimerChangeFunc",1051,"_lessTimerComplete",168,"removeTime",2120,"createTabEvent",6393)
function userRevive(a)sendNotification(g.superMapScuffleConst.CC_PUSH_USER_REVIVE_CHANGE)end
_B(_M,"createTabSound",1321,"setCurPhase",519) end)
_R("game/modules/superMapScuffle/mapView/mapComponent/SuperMapSamllMapItem",function(...) module(...,_SU"BaseUI",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
SuperMapMapProxy=_RM"superMapScuffle.mapView.mapProxy.SuperMapMapProxy"
SuperMapTimeUtil=_RM"superMapScuffle.enterView.SuperMapTimeUtil"
SuperMapScuffleConst=_RC"SuperMapScuffleConst"
_B(_M,"createInstance",239,"dispose",1690)
function ctor(a)
super.ctor(a)
a.proxy=SuperMapMapProxy:ins()
a.iconPath={}
a.iconPath[g.superMapScuffleConst.MAP_ACT_INFO.ENEMYATTACK_TYPE]={"clanContend_zhandou","clanContend_qianwang"}
a.iconPath[g.superMapScuffleConst.MAP_ACT_INFO.REVIVING_TYPE]={"clanContend_qita","clanContend_zhushou"}
a.iconPath[g.superMapScuffleConst.MAP_ACT_INFO.BATTLE_TYPE]={"clanContend_zhandou","clanContend_qianjin"}
a.iconPath[g.superMapScuffleConst.MAP_ACT_INFO.MARCH_TYPE]={"clanContend_xingjunzhong","clanContend_qianjin"}
a.iconPath[g.superMapScuffleConst.MAP_ACT_INFO.STATIONED_TYPE]={"clanContend_qita","clanContend_zhushou"}
a.iconPath[g.superMapScuffleConst.MAP_ACT_INFO.RANDOM_TYPE]={"clanContend_suiji","clanContend_qianwang"}
a:initLayout()
a:initData()
a:addNoter()
end
_B(_M,"initLayout",5364)
function addNoter(a)
regNotification(g.superMapScuffleConst.CC_PUSH_USER_MARCH_SPEED_UP,a.marchSpeedUpHandler,a)
end
function removeNoter(a)
if hasNotification(g.superMapScuffleConst.CC_PUSH_USER_MARCH_SPEED_UP,a)then
removeNotification(g.superMapScuffleConst.CC_PUSH_USER_MARCH_SPEED_UP,a)
end
end
function initData(a)
a.userdata=g.mainData.superMapScuffleMapData:getUserData()
a.userSelfInfo=a.userdata.userSelfInfo
a.configData=g.databaseManager.clanContendRobReader:getRowById(1)
end
_B(_M,"addTime",5813,"_lessTimerChangeFunc",3094,"_lessTimerComplete",168,"removeTime",2120,"isShow",2864)
function marchSpeedUpHandler(a)
if a.curType==g.superMapScuffleConst.MAP_ACT_INFO.MARCH_TYPE then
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
a.builderData=g.mainData.superMapScuffleMapData.builderData
local c=b.userInfo.BaseUserWarInfo.BaseMarch.TargetBuildId
local d=a.builderData:getItemTableByBuildId(c)
local e=d.coor
sendNotification(g.superMapScuffleConst.CC_SET_LOCALIZATION,{coor=e})
else
g.moduleManager.open(g.panelNameConst.superMapScuffleEnemyAttackPanel,a.data["listData"])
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
if a.phase==SuperMapScuffleConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
a.Label_other_left:setText(lang("translate_3774"))
end
a.ProgressBar_other:setPercent(a.curTime/a.totalTime*100)
a.clickFun=function()
local b=a.proxy:getMapStartPos()
sendNotification(g.superMapScuffleConst.CC_SET_LOCALIZATION,{coor=b})
end
local d=ccc3(0x42,0xcd,0x46)
a.Label_other_left:setColor(d)
end
function resetUItype3(a)
a.Label_other_left:setText(lang("translate_3655"))
local b=g.databaseManager.clanContendRobReader:getRowById(1)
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
sendNotification(g.superMapScuffleConst.CC_SET_LOCALIZATION,{coor=b})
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
sendNotification(g.superMapScuffleConst.CC_SET_LOCALIZATION,{coor=b})
end
local c=ccc3(0xff,0xf8,0xd0)
a.Label_other_left:setColor(c)
end
function resetUItype5(a)
a:removeTime()
a.Label_other_left:setText(lang("translate_3630"))
a.BaseMarch=a.userSelfInfo.BaseUserWarInfo.BaseMarch
local b=g.databaseManager.superMapRobCityReader:getRowById(a.BaseMarch.CurrentBuildId)
a.Label_other_right:setText(b.city_name)
a.clickFun=function()
local b=a.proxy:getMapStartPos()
sendNotification(g.superMapScuffleConst.CC_SET_LOCALIZATION,{coor=b})
end
local c=ccc3(0xff,0xf8,0xd0)
a.Label_other_left:setColor(c)
end
function resetUItype6(a)
a:removeTime()
a.Label_other_left:setText(lang("ui_4482"))
local b=g.timeManager:getServerTime()
local c,d=a.data.buildData:getRandomTmp()
local e,f,h=SuperMapTimeUtil:getcountDown()
local i=g.timeUtil:getToday0AmTimeStamp(f)
local j=i+c+d
a.totalTime=d
a.curTime=(((j-b)>0)and{j-b}or{0})[1]
if a.curTime>a.totalTime then
a.curTime=a.totalTime
end
a:addTime(a.curTime)
a.ProgressBar_other:setPercent(a.curTime/a.totalTime*100)
a.clickFun=function()
g.moduleManager.open(g.panelNameConst.superMapScuffleRandomBuildingPanel)
end
local k=ccc3(0xff,0xf8,0xd0)
a.Label_other_left:setColor(k)
end
_B(_M,"createTabEvent",2755,"createTabSound",1959) end)
_R("game/modules/superMapScuffle/mapView/mapComponent/SuperMapTileColorCpt",function(...) module(...,_SU"BaseUI",_PS)
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
ArcDto=_RM"superMapScuffle.mapView.mapDto.tileGraph.ArcDto"
MGraphDto=_RM"superMapScuffle.mapView.mapDto.tileGraph.MGraphDto"
SuperMapUtil=_RM"superMapScuffle.mapView.mapUtil.SuperMapUtil"
_B(_M,"ctor",2671)
function initData(a,b)
a.guildsData=g.mainData.superMapScuffleMapData.guildsData
a.builderData=g.mainData.superMapScuffleMapData.builderData
a.color_graphs={}
a.smTiledMapIns=b.smTiledMapIns
a.hexTiledMapIns=b.hexTiledMapIns
a:initGuildGraphs()
end
_B(_M,"initGuildBuildIds",4742,"initGuildGraphs",6153,"produceGraphs",7452)
function createArc(a,b,c,d,e)
local f=a:checkAdj(b,c)
local h=nil
if f==g.superMapScuffleConst.MGRAPH_WEIGHT.NORMAL then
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
local d=g.databaseManager.superMapRobCityReader:getRowById(b)
if b==c then
return g.superMapScuffleConst.MGRAPH_WEIGHT.NORMAL
end
for e,f in ipairs(d.city_connect)do
if f==c then
return g.superMapScuffleConst.MGRAPH_WEIGHT.NORMAL
end
end
return g.superMapScuffleConst.MGRAPH_WEIGHT.NO_WAY
end
_B(_M,"_getPath",7688,"addVexByCityBuildId",8190,"removeVexByCityBuildId",7897,"getPathByCityBuildId",7636,"addResCache",830,"removeResCache",832)
function addNoter(a)
regNotification(g.superMapScuffleConst.CC_PUSH_BUILD_GUILD_CHANGE,a.onPushBuildChange,a)
end
function removeNoter(a)
if hasNotification(g.superMapScuffleConst.CC_PUSH_BUILD_GUILD_CHANGE,a)then
removeNotification(g.superMapScuffleConst.CC_PUSH_BUILD_GUILD_CHANGE,a)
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
if j.adj~=g.superMapScuffleConst.MGRAPH_WEIGHT.NO_WAY then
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
_R("game/modules/superMapScuffle/mapView/mapComponent/SuperMapTimeItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapScuffleConst=_RC"SuperMapScuffleConst"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
_B(_M,"createInstance",239,"dispose",998,"ctor",1754,"initLayout",6717)
function setCurPhase(a,b,c,d)
a:setWatchFightStateShow()
a.Panel_tishi:setVisible(false)
a.Panel_start:setVisible(false)
a.Panel_end:setVisible(false)
a.Panel_moshi:setVisible(false)
a.phase=b
if b==SuperMapScuffleConst.COMPETITION_PHASE.COMPETITION_PREPARE then
a.Panel_start:setVisible(true)
a.timeLabel=a.Label_start_time
a.moshiFlag=true
elseif b==SuperMapScuffleConst.COMPETITION_PHASE.PROTECT_PHASE then
a.Label_tishi:setText(lang("translate_3656"))
a.Panel_tishi:setVisible(true)
a.timeLabel=a.Label_tishi_time
a.moshiFlag=true
elseif b==SuperMapScuffleConst.COMPETITION_PHASE.CONFUSED_PHASE then
a.Panel_tishi:setVisible(true)
a.Label_tishi:setText(lang("translate_3657"))
a.timeLabel=a.Label_tishi_time
a.moshiFlag=false
elseif b==SuperMapScuffleConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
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
if a.phase==SuperMapScuffleConst.COMPETITION_PHASE.COMPETITION_PREPARE then
a.Label_moshi:setText(lang("translate_3658"))
c=lang("translate_3659")
d=125
elseif a.phase==SuperMapScuffleConst.COMPETITION_PHASE.PROTECT_PHASE then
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
if a.phase==SuperMapScuffleConst.COMPETITION_PHASE.COMPETITION_PREPARE and b<61 then
a:showStartTimeTips(b)
elseif a.phase==SuperMapScuffleConst.COMPETITION_PHASE.CONFUSED_PHASE and b<61 then
elseif a.phase==SuperMapScuffleConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE and b<61 then
a:showEndTimeTips(b)
end
if a.moshiFlag and b<6 then
a:moshiTipsShow(b)
end
return g.timeUtil:getTimeString(b)
end
_B(_M,"_lessTimerComplete",168,"removeTime",2120)
function setWatchFightStateShow(a)
local b=g.mainData.superMapScuffleMapData:getUserData()
local c=b:getSelfBaseUserWarInfo()
local d=c.State
if d==g.superMapScuffleConst.EGuildWarUserState.GWUS_WATCH or d==g.superMapScuffleConst.EGuildWarUserState.GWUS_DEAD or d==g.superMapScuffleConst.EGuildWarUserState.GWUS_GAME_OVER then
a.Panel_guanzhan:setVisible(true)
else
a.Panel_guanzhan:setVisible(false)
end
a.Image_dieBg:setVisible(d==g.superMapScuffleConst.EGuildWarUserState.GWUS_GAME_OVER)
end
_B(_M,"isShow",1343,"moveHide",6293) end)
_R("game/modules/superMapScuffle/mapView/mapComponent/SuperMapUnLockTipsCpt",function(...) module(...,_SU"BaseUI",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b)
super.ctor(a)
a._timeLblAdapterPeriod=nil
a.count_down_time=b.time or 5
a.endCb=b.endCb
a.cur_round=b.cur_round
a:initlayout()
a:initComponent()
end
_B(_M,"createInstance",239)
function initlayout(a)
a.component=g.baseJsonUI:new("UI_clanContend_fightRob_tips")
a:initWidgetVariables(a.component)
a:addChild(a.component)
a:setSize(a.component:getSize())
if a.cur_round>0 then
local b={lang("translate_3893"),lang("translate_3894"),lang("translate_3895")}
local c=a.cur_round+1
a.Label_moshi:setText(b[c])
a.Label_des1:setText(b[c])
end
a.placeLab=Label:create()
a.placeLab:setVisible(false)
a.component:addChild(a.placeLab)
end
function initComponent(a)a:initDefaultEffect()a:initTimer()end
_B(_M,"initDefaultEffect",2931,"initTimer",4247,"startTimer",795,"_lessTimerChangeFuncPeriod",2670,"playAction",5333,"onTimerChangeSwitchTexture",5516,"playSound",3329)
function _lessTimerCompletePeriod(a)
if a.initDefaultEffect then
a:initDefaultEffect()
end
if a.endCb then
a.endCb()
end
end
_B(_M,"removeTimePeriod",2122,"dispose",999) end)
_R("game/modules/superMapScuffle/mapView/mapComponent/SuperMapVictoryTipsItem",function(...) module(...,_SU"BaseUI",_PS)HeadIcon=require"ui.headIcon.headIcon"
_B(_M,"dispose",2531,"ctor",4856,"loadRes",213,"removeRes",214)
function addNoter(a)regNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_END,a.battleEndPaly,a)end
function removeNoter(a)removeNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_END,a)end
function battleEndPaly(a,b)local c=b.data.dto if c.DefUid==0 then return end a.userData=g.mainData.superMapScuffleMapData.userData a.userSelfInfo=a.userData:getSelfInfo()if a.userSelfInfo.BaseUserInfo.Uid==c.DefUid or a.userSelfInfo.BaseUserInfo.Uid==c.AtkUid then table.insert(a.palyTab,c)if not a.isPaly and a.palyTab[1]~=nil then a:palyNext()end end end
_B(_M,"initLayout",4042,"palyNext",4450)
function setInfoData(a,b)if b.IsAtkWin==nil then return end a:_removeHeadImage()if b.IsAtkWin==1 then a.winUid=b.AtkUid a.loseUid=b.DefUid else a.winUid=b.DefUid a.loseUid=b.AtkUid end a.userData=g.mainData.superMapScuffleMapData.userData local c,d=a.userData:getUserData(a.winUid),a.userData:getUserData(a.loseUid)a.headImage1=a:getHeadImageByData(c.BaseUserInfo)a.headImage2=a:getHeadImageByData(d.BaseUserInfo)a.Image_left:addChild(a.headImage1)a.Image_right:addChild(a.headImage2)a.Label_left:setText(c.BaseUserInfo.RoleName)a.Label_right:setText(d.BaseUserInfo.RoleName)end
_B(_M,"_removeHeadImage",4448,"getHeadImageByData",5663,"setHeadImage",6160,"palyEffect",7257,"createInstance",239) end)
_R("game/modules/superMapScuffle/mapView/mapData/SuperMapGuildsData",function(...) module(...,seeall("lib.Class"),_PS)
BaseGuildInfoDto=_RM"superMapScuffle.mapView.mapDto.base.BaseGuildInfoDto"
SuperMapUtil=_RM"superMapScuffle.mapView.mapUtil.SuperMapUtil"
SuperMapNetwork=_RM("superMapScuffle.SuperMapNetwork"):ins()
_B(_M,"ctor",1511,"toString",22,"regPush",2,"parseData",6447,"getAllGuildInfoDtos",83,"getGuildInfoById",759,"removeGuildInfoById",3623)
function getTileColorByGuildId(a,b)
local c=g.mainData.superMapScuffleMapData.userData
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
_R("game/modules/superMapScuffle/mapView/mapData/SuperMapItemsData",function(...) module(...,seeall("lib.Class"),_PS)
SuperMapUtil=_RM"superMapScuffle.mapView.mapUtil.SuperMapUtil"
MapObjectsDto=_RU"tiledMap.mapDto.MapObjectsDto"
TileObjectDto=_RU"tiledMap.mapDto.mapDtoAdapter.TileObjectScuffleDto"
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
BuildInfoDto=_RM"superMapScuffle.mapView.mapDto.BuildInfoDto"
DoBattleBeginArmyDto=_RM"superMapScuffle.mapView.mapDto.fight.DoBattleBeginArmyDto"
UserBattleLogDto=_RM"superMapScuffle.mapView.mapDto.fight.UserBattleLogDto"
SuperMapNetwork=_RM("superMapScuffle.SuperMapNetwork"):ins()
_B(_M,"ctor",2296,"toString",23)
function regPush(a)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_BUILD_LIST_CHANGE_SCUFFLE,function(b)a:onPushBuildListChange(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_DOBATTLE_BEGIN_SCUFFLE,function(b)a:onPushDoBattleBegin(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_DOBATTLE_END_SCUFFLE,function(b)a:onPushDoBattleEnd(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_RANDOM_BUILD_OPEN_SCUFFLE,function(b)a:onPushRandomBuildOpen(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_RANDOM_BUILD_CLOSE_SCUFFLE,function(b)a:onPushRandomBuildClose(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_RANDOM_BUILD_CLOSE_UISER_RETURN_SCUFFLE,function(b)a:onPushRandomBuildCloseUserReturn(b)end)
end
function unRegPush(a)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_BUILD_LIST_CHANGE_SCUFFLE)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_DOBATTLE_BEGIN_SCUFFLE)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_DOBATTLE_END_SCUFFLE)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_RANDOM_BUILD_OPEN_SCUFFLE)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_RANDOM_BUILD_CLOSE_SCUFFLE)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_RANDOM_BUILD_CLOSE_UISER_RETURN_SCUFFLE)
end
function parseData(a,b)
a.buildInfo=b.buildInfo
a._itemsData={}
a.mapObjectsDto=MapObjectsDto:new()
a._guildInitHome={}
a._openRandomList={}
for c,d in pairs(a.buildInfo)do
local e=d.TiledPos
local f=g.tiledUtil:simplreKeyToCoor(e)
local h=MapCoorDto:new(f,e)
local i=BuildInfoDto:new(d)
a._itemsData[e]=i
local j=TileObjectDto:new(h,{d.BuildTId},d.BuildId)
if j:isRandomBuild()then
j:setShowOfRandomBuild(true)
table.insert(a._openRandomList,i)
end
a.mapObjectsDto:insertTileObject(j)
if i.InitGuildId and i.InitGuildId~=0 and i:isHomeBuild()then
a._guildInitHome[i.InitGuildId]={
buildId=i.BuildId,
coorId=e
}
end
end
end
function getOpenRandomData(a)return a._openRandomList end
function insertRandomBuildData(a,b)
local c={
BuildId=b.citybuildID,
TiledPos=b.mapCoorDto.coorId,
GuildId=0,
OccupyTime=0,
InitGuildId=0,
BuildHP=1,
BuildTId=b.objectIds[1],
}
local d=BuildInfoDto:new(c)
a._itemsData[b.mapCoorDto.coorId]=d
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
sendNotification(g.superMapScuffleConst.CC_PUSH_BUILD_GUILD_CHANGE,{e})
end
if c.BuildHP~=b.BuildHP then
c.BuildHP=b.BuildHP
sendNotification(g.superMapScuffleConst.CC_PUSH_BUILD_HP_CHANGE,b)
end
end
function onPushDoBattleBegin(a,b)
local c=a:getItemTableByBuildId(b.BuildId)
local d=DoBattleBeginArmyDto:new(b.BattleArmy)
c:insertDoBattle(d)
sendNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_BEGIN,b.BattleArmy)
end
function onPushDoBattleEnd(a,b)
local c=UserBattleLogDto:new(b)
local d=a:getItemTableByBuildId(b.BuildId)
d:removeDoBattle(b.BattleTime)
sendNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_END,{dto=c})
end
function onPushRandomBuildOpen(a,b)
local c=b.BuildList
local d={}
for e,f in ipairs(c)do
local h=f.TiledPos
local i=BuildInfoDto:new(f)
a._itemsData[h]=i
table.insert(a._openRandomList,i)
local j=a.mapObjectsDto:getTileObjectDtoByCityBuildId(f.BuildId)
j:setShowOfRandomBuild(true)
table.insert(d,i.BuildId)
end
sendNotification(g.superMapScuffleConst.CC_NOTE_OPEN_RANDOM_BUILD,{buildIds=d})
end
function onPushRandomBuildClose(a,b)
local c=b.BuildIdList
for d,e in ipairs(c)do
local f=a.mapObjectsDto:getTileObjectDtoByCityBuildId(e)
f:setShowOfRandomBuild(false)
end
sendNotification(g.superMapScuffleConst.CC_NOTE_CLOSE_RANDOM_BUILD,{buildIds=c})
end
function onPushRandomBuildCloseUserReturn(a,b)
sendNotification(g.superMapScuffleConst.CC_NOTE_CLOSE_RANDOM_BUILD_USER_RETURN)
end
_B(_M,"dispose",1003,"resetBuilderData",2108) end)
_R("game/modules/superMapScuffle/mapView/mapData/SuperMapMapData",function(...) module(...,_SC"BindableData",_PS)
SuperMapUsersData=_RM"superMapScuffle.mapView.mapData.SuperMapUsersData"
SuperMapItemsData=_RM"superMapScuffle.mapView.mapData.SuperMapItemsData"
SuperMapGuildsData=_RM"superMapScuffle.mapView.mapData.SuperMapGuildsData"
BaseGuildInfoDto=_RM"superMapScuffle.mapView.mapDto.base.BaseGuildInfoDto"
SuperMapNetwork=_RM("superMapScuffle.SuperMapNetwork"):ins()
_B(_M,"ctor",1619)
function toString(a)return"superMapScuffleMapData"end
_B(_M,"getOpenSwitchEnums",688,"isFunctionOpen",8,"methodName",13,"methodArgs",2)
function regPush(a)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_ALLDATA_SCUFFLE,function(b)a:onPushAllData(b)end)
end
function unRegPush(a)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_ALLDATA_SCUFFLE)
end
_B(_M,"setLoginRet",581)
function onPushAllData(a,b)
a:parseData(b,a.loginRet)
sendNotification(g.superMapScuffleConst.CC_NOTI_PUSH_ALLDATA)
end
_B(_M,"parseData",7017,"_parseUserData",5086,"_parseBuilderData",4130,"_parseGuildInfo",1833,"getItemsData",77,"getUserData",97,"dispose",1003)
function resetScuffleData(a)
local b=a.builderData:getGuildInitHome()
a.userData:resetScuffleData(b)
a.builderData:resetBuilderData()
a.guildsData:resetGuildInfo()
end
function onResetScuffleData(a)
sendNotification(g.superMapScuffleConst.CC_PUSH_USER_ENERGY_CHANGE)
sendNotification(g.superMapScuffleConst.CC_NOTE_ENTER_Scuffle)
end end)
_R("game/modules/superMapScuffle/mapView/mapData/SuperMapUsersData",function(...) module(...,seeall("lib.Class"),_PS)
SuperMapNetwork=_RM("superMapScuffle.SuperMapNetwork"):ins()
BaseUserInfoDto=_RM"superMapScuffle.mapView.mapDto.base.BaseUserInfoDto"
BaseUserWarInfoDto=_RM"superMapScuffle.mapView.mapDto.base.BaseUserWarInfoDto"
UserOtherInfoDto=_RM"superMapScuffle.mapView.mapDto.base.UserOtherInfoDto"
UserSelfInfoDto=_RM"superMapScuffle.mapView.mapDto.base.UserSelfInfoDto"
_B(_M,"ctor",2296,"toString",25)
function regPush(a)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_ENTER_MAP_SCUFFLE,function(b)a:onPushEnterMap(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_CHANGE_POS_SCUFFLE,function(b)a:onPushChangePos(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_STATE_CHANGE_SCUFFLE,function(b)a:onPushStateChange(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_REVIVE_SCUFFLE,function(b)a:onPushRevive(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_MARCH_SCUFFLE,function(b)a:onPushMarch(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_ENERGY_CHANGE_SCUFFLE,function(b)a:onPushEnergyChange(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_POINTS_CHANGE_SCUFFLE,function(b)a:onPushPointChange(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_POWER_CHANGE_SCUFFLE,function(b)a:onPushPowerChange(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_BATTLE_RESULT_SCUFFLE,function(b)a:onPushBattleResult(b)end)
end
function unRegPush(a)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_ENTER_MAP_SCUFFLE)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_CHANGE_POS_SCUFFLE)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_STATE_CHANGE_SCUFFLE)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_REVIVE_SCUFFLE)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_MARCH_SCUFFLE)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_ENERGY_CHANGE_SCUFFLE)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_POINTS_CHANGE_SCUFFLE)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_POWER_CHANGE_SCUFFLE)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_BATTLE_RESULT_SCUFFLE)
end
_B(_M,"parseData",2768,"initAllUserData",6020,"inserUserData",5619,"removeUserData",3954,"getUserData",752,"getAllUserListData",40,"initSelfUserData",7826,"getSelfInfo",98,"getSelfBaseUserWarInfo",259)
function getAttackerAndDefanceQuene(a,b,c)
local d={}
local e={}
for f,h in ipairs(a._allUserList)do
local i=h.BaseUserWarInfo
local j=h.BaseUserInfo
local k=i.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_DEF_ATK
local l=j.GuildId==c
local m=i.BaseMarch.CurrentBuildId==b
local n=i.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_MARCH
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
local j=h.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_DEF_ATK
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
local j=h.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_DEF_ATK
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
if d.BaseUserWarInfo.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_MARCH then
b[c]=d
end
end
return b
end
function onPushEnterMap(a,b)
a:inserUserData(b)
sendNotification(g.superMapScuffleConst.CC_PUSH_ENTER_MAP,b.UserInfo.Uid)
end
function onPushChangePos(a,b)
local c=a:getUserData(b.Uid)
c.BaseUserWarInfo.BaseMarch.CurrentBuildId=b.CurrentBuildId
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId=b.CurrentBuildId
end
sendNotification(g.superMapScuffleConst.CC_PUSH_USER_POS_CHANGE)
sendNotification(g.superMapScuffleConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_CHANGE_POS_SCUFFLE})
end
function onPushStateChange(a,b)
local c=a:getUserData(b.Uid)
local d=c.BaseUserWarInfo.State
local e=b.State
c.BaseUserWarInfo.State=b.State
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserWarInfo.State=b.State
end
if e==g.superMapScuffleConst.EGuildWarUserState.GWUS_DEAD then
a.userSelfInfo.LastDeadTime=g.timeManager:getServerTime()
end
sendNotification(g.superMapScuffleConst.CC_PUSH_USER_STATE_CHANGE,{uid=b.Uid,oldSt=d,newSt=e})
sendNotification(g.superMapScuffleConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_STATE_CHANGE_SCUFFLE})
end
function onPushRevive(a,b)
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.DeadNum=b.DeadNum
a.userSelfInfo.FreeReviveNum=b.FreeReviveNum
sendNotification(g.superMapScuffleConst.CC_PUSH_USER_REVIVE_CHANGE)
sendNotification(g.superMapScuffleConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_REVIVE_SCUFFLE})
end
end
function onPushMarch(a,b)
local c=a:getUserData(b.Uid)
c.BaseUserWarInfo:updateMarchDto(b.MarchData)
local d=c.BaseUserInfo.GuildId
local e=c.BaseUserWarInfo.BaseMarch
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserWarInfo:updateMarchDto(b.MarchData)
if a.userSelfInfo.BaseUserWarInfo.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_MARCH then
a.userSelfInfo.BaseUserWarInfo.BaseMarch.MarchTime=g.timeManager:getServerTime()
c.BaseUserWarInfo.BaseMarch.MarchTime=g.timeManager:getServerTime()
end
end
sendNotification(g.superMapScuffleConst.CC_PUSH_MARCH_CHANGE,{uid=b.Uid,marchDto=e,guildId=d})
sendNotification(g.superMapScuffleConst.CC_PUSH_USER_INFO_CHANGE,
{type=g.netConst.SC_CC_USER_MARCH_SCUFFLE,uid=b.Uid,marchDto=e})
end
function onPushEnergyChange(a,b)
local c=a:getUserData(b.Uid)
c.BaseUserWarInfo.Energy=b.Energy
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserWarInfo.Energy=b.Energy
end
sendNotification(g.superMapScuffleConst.CC_PUSH_USER_ENERGY_CHANGE)
sendNotification(g.superMapScuffleConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_ENERGY_CHANGE_SCUFFLE})
end
function onPushPointChange(a,b)
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.Points=b.Points
sendNotification(g.superMapScuffleConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_POINTS_CHANGE_SCUFFLE})
end
end
function onPushPowerChange(a,b)
local c=a:getUserData(b.Uid)
c.BaseUserInfo.Power=tonumber(b.Power)
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserInfo.Power=tonumber(b.Power)
end
sendNotification(g.superMapScuffleConst.CC_PUSH_USER_POWER_CHANGE)
sendNotification(g.superMapScuffleConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_POWER_CHANGE_SCUFFLE})
end
function onPushBattleResult(a,b)
a.BattleResult=b
sendNotification(g.superMapScuffleConst.CC_PUSH_BATTLE_RESULT,b)
end
_B(_M,"dispose",1003)
function resetScuffleData(a,b)
for c,d in pairs(a._allUserDict)do
local e=b[d.BaseUserInfo.GuildId]
d:resetScuffleData(e.buildId)
end
local f=b[a.userSelfInfo.BaseUserInfo.GuildId]
a.userSelfInfo:resetScuffleData(f.buildId)
end end)
_R("game/modules/superMapScuffle/mapView/mapDto/BuildInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
DoBattleBeginArmyDto=_RM"superMapScuffle.mapView.mapDto.fight.DoBattleBeginArmyDto"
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
if a.BuildId==100501 or a.BuildId=="100501"then
local f=1
end
a:initRoundNum()
end
_B(_M,"insertDoBattle",1257,"getDoBattleIndex",3103,"removeDoBattle",2680,"getDoBattle",750,"getBuildFightQuene",39,"isBuildFighting",1224,"checkUserIsFight",4399)
function getRandomTmp(a)
local b=a:getCityDb()
if b.begin_exist then
local c=g.timeUtil:getSecondByStr(b.begin_exist[1])
local d=b.begin_exist[2]
return c,d
end
end
function isHomeBuild(a)
local b=g.databaseManager.superMapRobBuilderReader:getRowById(a.BuildTId)
if b.build_type==g.superMapScuffleConst.CC_ITEM_TYPE.base_camp then
return true
end
return false
end
function initRoundNum(a)
a.roundNum=0
a.unlockTmp=0
local b={
"smallcity",
"middlecity",
"bigcity",
"centerCity",
}
local c=function(b,c)
local d=false
for e,f in ipairs(b)do
if f==a.BuildId then
d=true
break
end
end
return d
end
local d=g.databaseManager.clanContendRobReader:getRowById(1)
for e,f in ipairs(b)do
local h=d[f]
if h then
if c(h,a.BuildId)then
a.roundNum=e-1
break
end
end
end
for i=1,a.roundNum do
if d.openTime[i]then
a.unlockTmp=a.unlockTmp+d.openTime[i]
end
end
end
function isUnLock(a,b)return b>=a.roundNum end
function defaultUnLock(a)return a.roundNum==0 end
function getRoundNum(a)return a.roundNum end
function getRoundTmp(a)return a.unlockTmp end
_B(_M,"isOccupied",249)
function getDb(a)
a.buildDb=a.buildDb or g.databaseManager.superMapRobBuilderReader:getRowById(a.BuildTId)
return a.buildDb
end
function getCityDb(a)
a.cityDb=a.cityDb or g.databaseManager.superMapRobCityReader:getRowById(a.BuildId)
return a.cityDb
end
_B(_M,"isShowFlag",1212,"isSelfBuild",2,"dispose",2933,"resetData",5382) end)
_A("game/modules/superMapScuffle/mapView/mapDto/SuperMapRankItemDto","game/modules/superMapBrawl/mapView/mapDto/SuperMapRankItemDto")
_A("game/modules/superMapScuffle/mapView/mapDto/base/BaseGuildInfoDto","game/modules/superMap/mapView/mapDto/base/BaseGuildInfoDto")
_R("game/modules/superMapScuffle/mapView/mapDto/base/BaseMarchDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",1510,"getClassType",15,"initData",709,"updateData",4781,"getMarchResidue",3217)
function isMarchCD(a)
local b=g.databaseManager.clanContendRobReader:getRowById(1)
local c=g.timeManager:getServerTime()
local d=a.MarchTime+b.walk_CD
return c<d
end
function isLimitMarch(a)
local b=g.databaseManager.clanContendRobReader:getRowById(1)
local c=g.timeManager:getServerTime()
local d=a.MarchNeedSec-(c-a.MarchStartTime)
return d<=b.minTime_walk
end
_B(_M,"dispose",224,"resetData",546) end)
_A("game/modules/superMapScuffle/mapView/mapDto/base/BaseUserInfoDto","game/modules/superMap/mapView/mapDto/base/BaseUserInfoDto")
_R("game/modules/superMapScuffle/mapView/mapDto/base/BaseUserWarInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
BaseMarchDto=_RM"superMapScuffle.mapView.mapDto.base.BaseMarchDto"
_B(_M,"ctor",1510,"getClassType",17,"initData",709,"updateData",2979,"updateMarchDto",3398)
function isTouchEnable(a)
local b,c,d
b=a.State~=g.superMapScuffleConst.EGuildWarUserState.GWUS_WATCH
c=a.State~=g.superMapScuffleConst.EGuildWarUserState.GWUS_DEAD
d=a.State~=g.superMapScuffleConst.EGuildWarUserState.GWUS_GAME_OVER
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
if a.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_GAME_OVER then
return true
end
end
_B(_M,"dispose",2932)
function resetData(a,b)
a.State=g.superMapScuffleConst.EGuildWarUserState.GWUS_DEF_ATK
a.Energy=g.databaseManager.clanContendRobReader:getRowById(1).initial_energy
if a.BaseMarch then
a.BaseMarch:resetData(b)
end
end end)
_R("game/modules/superMapScuffle/mapView/mapDto/base/UserOtherInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
BaseUserWarInfoDto=_RM"superMapScuffle.mapView.mapDto.base.BaseUserWarInfoDto"
BaseUserInfoDto=_RM"superMapScuffle.mapView.mapDto.base.BaseUserInfoDto"
_B(_M,"ctor",1510,"getClassType",30,"initData",709,"updateData",5461,"dispose",4759)
function resetScuffleData(a,b)a.BaseUserWarInfo:resetData(b)end end)
_R("game/modules/superMapScuffle/mapView/mapDto/base/UserSelfInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
BaseUserWarInfoDto=_RM"superMapScuffle.mapView.mapDto.base.BaseUserWarInfoDto"
BaseUserInfoDto=_RM"superMapScuffle.mapView.mapDto.base.BaseUserInfoDto"
_B(_M,"ctor",1510,"getClassType",31,"initData",709,"updateData",6708,"dispose",4759,"resetScuffleData",2458) end)
_A("game/modules/superMapScuffle/mapView/mapDto/fight/DoBattleBeginArmyDto","game/modules/superMap/mapView/mapDto/fight/DoBattleBeginArmyDto")
_A("game/modules/superMapScuffle/mapView/mapDto/fight/UserBattleLogDto","game/modules/fodderBattle/mapView/mapDto/fight/UserBattleLogDto")
_A("game/modules/superMapScuffle/mapView/mapDto/tileGraph/ArcDto","game/modules/superMap/mapView/mapDto/tileGraph/ArcDto")
_A("game/modules/superMapScuffle/mapView/mapDto/tileGraph/MGraphDto","game/modules/superMap/mapView/mapDto/tileGraph/MGraphDto")
_R("game/modules/superMapScuffle/mapView/mapItems/SuperMapBarrierItem",function(...) module(...,_SM"superMapScuffle.mapView.mapItems.SuperMapBaseItem",_PS)
function ctor(a,b)
super.ctor(a,b)
a._itemDataTable={}
a.zOrderLv=g.superMapScuffleConst.ITEM_ZORDR_LV.barrier
end
_B(_M,"canWalk",2843,"isBarrierItem",545,"getTypeFlag",19) end)
_R("game/modules/superMapScuffle/mapView/mapItems/SuperMapBaseItem",function(...) module(...,_SU"tiledMap.mapItems.BaseMapItem",_PS)
SuperMapMapProxy=_RM"superMapScuffle.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"createInstance",2442)
function ctor(a,b)
super.ctor(a,b)
a._proxy=SuperMapMapProxy:ins()
a._sinkEnd=true
if(a._tileObjectDto)then
a:setMapCoorDto(a._tileObjectDto.mapCoorDto)
local c=a._proxy:getItemsData()
local d=a._tileObjectDto:getConfigCoorId()
a._itemDataTable=c:getItemTableByCoorId(d)
a.buildDb=g.databaseManager.superMapRobBuilderReader:getRowById(a:getItemId())
end
end
function injectItemData(a)
local b=a._proxy:getItemsData()
local c=a._tileObjectDto:getConfigCoorId()
a._itemDataTable=b:getItemTableByCoorId(c)
end
_B(_M,"getItemData",57,"getTileObjectDto",74,"isBigItem",657,"isHomeItem",658,"isItemValid",2969,"updateValid",8)
function _getDb(a)
local b=a.buildDb or g.databaseManager.superMapRobBuilderReader:getRowById(a:getItemId())
return b
end
_B(_M,"getItemId",5744,"getCityBuildID",5743,"_playAudio",2741,"resetInstance",6144,"_setInsOffset",7249,"getInsOffset",2731,"_setInsScale",3704,"_loadSpine",36,"getItemParticularZOrder",260,"canWalk",6,"canInterface",263)
function isUnLock(a,b)local c=a._itemDataTable:isUnLock(b.curRound)return c end
_B(_M,"_beforeInterface",8,"onInterface",36,"sinkTileOnCoor",5466,"getTypeFlag",20,"dispose",3209) end)
_R("game/modules/superMapScuffle/mapView/mapItems/SuperMapBuilderItem",function(...) module(...,_SM"superMapScuffle.mapView.mapItems.SuperMapBaseItem",_PS)
SuperMapBuilderEffectCpt=_RM"superMapScuffle.mapView.mapComponent.SuperMapBuilderEffectCpt"
function ctor(a,b)super.ctor(a,b)a.zOrderLv=g.superMapScuffleConst.ITEM_ZORDR_LV.builder end
_B(_M,"canInterface",8)
function canWalk(a,b,c)
local d=a:_getDb()
if b then
local e=g.mainData.superMapScuffleMapData.userData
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
local b=g.mainData.superMapScuffleMapData.userData
local c=b.userSelfInfo.BaseUserInfo.GuildId
return a:isSameGuild(c)
end
_B(_M,"isBarrierItem",1486,"getTypeFlag",21)
function onInterface(a,b,c)
local d=a:_beforeInterface()
if(not d)then
return
end
g.moduleManager.open(g.panelNameConst.superMapScuffleClickBuildingPanel_2,{itemData=a._itemDataTable,tileObjectDto=a._tileObjectDto,isConnect=c})
end
_B(_M,"dispose",224) end)
_R("game/modules/superMapScuffle/mapView/mapItems/factory/SuperMapItemFactory",function(...) module(...,seeall("lib.Class"),_PS)
SuperMapBarrierItem=_RM"superMapScuffle.mapView.mapItems.SuperMapBarrierItem"
SuperMapBuilderItem=_RM"superMapScuffle.mapView.mapItems.SuperMapBuilderItem"
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a._itemTypes={
[g.superMapScuffleConst.CC_ITEM_TYPE.barrier]=SuperMapBarrierItem,
[g.superMapScuffleConst.CC_ITEM_TYPE.normal_buider]=SuperMapBuilderItem,
[g.superMapScuffleConst.CC_ITEM_TYPE.base_camp]=SuperMapBuilderItem,
}
end
_B(_M,"cloneItem",3425,"createItem",5473,"getObjIns",4675)
function getTmxObjectType(a,b)
local c=g.databaseManager.superMapRobBuilderReader:getRowById(b).build_type
if(not c)then
Logger.showFatal(string.format("id为 %s 的cell没有找到对应的 cell_type",b))
return
end
return c
end end)
_R("game/modules/superMapScuffle/mapView/mapProxy/SuperMapMapProxy",function(...) module(...,_SC"BaseProxy",_PS)
SuperMapNetwork=_RM"superMapScuffle.SuperMapNetwork"
SpecialTextEventDto=_RS"story.storyEvents.SpecialTextEventDto"
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.network=SuperMapNetwork:ins()
a.isAutoBattle=false
a.configReader=g.databaseManager.clanContendRobReader:getRowById(1)
end
_B(_M,"loginSuperMap",1246)
function getHostInfo(a)
local b=function(b,c)
a:loginConnect(b)
end
g.network:sendMsg("crossCrazyWar.getHostInfo",b)
end
_B(_M,"loginConnect",3949)
function login(a)
if(a.login_result)then
local b=function(b,c)
a.loginCbFun(b,c)
end
local c=g.mainData.userdata.server_id
local d=g.mainData.userdata.pid
a.network:sendMsg("crossCrazyWar.login",b,{c,d})
else
g.alertSuspend:showAlert(lang("login_14"))
end
end
_B(_M,"toString",4)
function essentialData(a)return{g.mainData.superMapScuffleMapData}end
function sendEnterMap(a,b,c)
a.network:sendMsg(
g.netConst.CS_CC_USER_ENTER_SCUFFLE,
function(c,d)
if c.err==0 then
b(c)
else
a:dealRespErrCode(c.err)
end
end
)
end
function setMapIns(a,b)a._mapIns=b a._curMapData=g.mainData.superMapScuffleMapData end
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
g.network:sendMsg("crossCrazyWar.getGuildBattleLog",d,{c})
end
_B(_M,"getBattleLogUserDataByUid",5119,"mergeTable",5228)
function justPlay(a,b)
local c=function(c,d)
a.userData.userSelfInfo.ReviveReduction=c.ReviveReduction or 0
if c.err==0 then
if b then
b()
end
else
a:dealRespErrCode(c.err)
end
end
a.network:sendMsg(g.netConst.CS_CC_USER_REGISTER_SCUFFLE,c)
end
function sendLeaveMap(a,b)
a.network:sendMsg(
g.netConst.CS_CC_USER_LEAVE_SCUFFLE,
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
g.netConst.CS_CC_MARCH_SCUFFLE,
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
g.netConst.CS_CC_MARCH_SPEEDUP_SCUFFLE,
function(c,d)
if c.err==0 then
if b then
b(c)
sendNotification(g.superMapScuffleConst.CC_PUSH_USER_MARCH_SPEED_UP)
end
else
a:dealRespErrCode(c.err)
end
end
)
end
function sendReborn(a,b)
a.network:sendMsg(
g.netConst.CS_CC_REBORN_SCUFFLE,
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
g.netConst.CS_CC_CHALLENGE_SCUFFLE,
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
g.netConst.CS_CC_REVIVE_SCUFFLE,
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
g.netConst.CS_CC_GET_MARCH_TIME_SCUFFLE,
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
if b==g.superMapScuffleConst.CC_ERR_CODE.ErrGuildWarSelfInBattle then
c=lang("translate_3635")
elseif b==g.superMapScuffleConst.CC_ERR_CODE.ErrGuildWarTargetInBattle then
c=lang("translate_3636")
elseif b==g.superMapScuffleConst.CC_ERR_CODE.ErrGuildWarInProtectTime then
c=lang("translate_3637")
elseif b==g.superMapScuffleConst.CC_ERR_CODE.ErrGuildWarCanNotFindPath then
c=lang("translate_3638")
elseif b==g.superMapScuffleConst.CC_ERR_CODE.ErrGuildWarSameGuild then
c=lang("translate_3639")
elseif b==g.superMapScuffleConst.CC_ERR_CODE.ErrGuildWarCanPVP then
c=lang("translate_3640")
elseif b==g.superMapScuffleConst.CC_ERR_CODE.ErrGuildWarBuildHPLimit then
c=lang("translate_3641")
elseif b==g.superMapScuffleConst.CC_ERR_CODE.ErrGuildWarMarchSpeedUpCD then
c=lang("translate_3642")
elseif b==g.superMapScuffleConst.CC_ERR_CODE.ErrGuildWarMarchMinWalkLimit then
local d=g.databaseManager.clanContendRobReader:getRowById(1).minTime_walk
c=string.format(lang("translate_3643"),d)
elseif b==g.superMapScuffleConst.CC_ERR_CODE.ErrGuildWarTargetInMarch then
c=lang("translate_3644")
elseif b==g.superMapScuffleConst.CC_ERR_CODE.ErrGuildWarTargetGameOver then
c=lang("translate_3645")
elseif b==g.superMapScuffleConst.CC_ERR_CODE.ErrGuildWarSelfGameOver then
c=lang("translate_3646")
elseif b==g.superMapScuffleConst.CC_ERR_CODE.ErrGuildWarTargetChgPos then
c=lang("translate_3647")
elseif b==g.superMapScuffleConst.CC_ERR_CODE.ErrGuildWarInTransitionTime then
c=lang("translate_3772")
elseif b==g.superMapScuffleConst.CC_ERR_CODE.ErrGuildWarInCrazyTime then
c=lang("translate_3773")
else
c=lang("activity_actCode_3")
end
if b~=0 then
g.alertSuspend:showAlert(c)
end
end
_B(_M,"getSmallMapScaFactor",12,"getWorldMapScaFactor",11)
function getMapBoundSize(a)return CCSize(242,153)end
function getSelfBuildInfo(a)
local b=a.userData.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId
if a.userData.userSelfInfo.BaseUserWarInfo.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_MARCH then
b=a.userData.userSelfInfo.BaseUserWarInfo.BaseMarch.TargetBuildId
end
local c=a.builderData:getItemTableByBuildId(b)
return c
end
function getMapStartPos(a)
if a.userData.userSelfInfo.BaseUserWarInfo:isGameOver()then
local b=g.databaseManager.clanContendRobReader:getRowById(1)
local c=b.center
return ccp(c[1],c[2])
end
local d=a:getSelfBuildInfo()
return d.coor
end
_B(_M,"getSelfIsFight",3328,"getItemsMapObjectsDto",1217,"getItemsData",650,"getAttackerAndDefanceQuene",7090,"getBuildFightQuene",5178,"getAttackerAndDefanceQueneForThree",7266,"getBuildFightQueneForTwo",5620)
function getEnemyAttackInfo(a)
local b={}
b["type"]=g.superMapScuffleConst.MAP_ACT_INFO.ENEMYATTACK_TYPE
local c=a.userData.userSelfInfo.BaseUserInfo.GuildId
local d=a:getItemsData()
local e=d:getCityBuildIDsByGuildId(c)
local f={}
for h,i in ipairs(e)do
f[i]=true
end
local j={}
for k,l in ipairs(a.userData:getAllUserListData())do
if l.BaseUserInfo.GuildId~=c and l.BaseUserWarInfo.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_MARCH then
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
if c==g.superMapScuffleConst.EGuildWarUserState.GWUS_WATCH then
return a:_gwusWatch()
elseif c==g.superMapScuffleConst.EGuildWarUserState.GWUS_MARCH then
return a:_gwusMarch()
elseif c==g.superMapScuffleConst.EGuildWarUserState.GWUS_DEAD then
return a:_gwusDead()
elseif c==g.superMapScuffleConst.EGuildWarUserState.GWUS_DEF_ATK then
return a:_gwusDefAtk()
else
return a:_gwusGameOver()
end
end
_B(_M,"_gwusWatch",2286)
function _gwusMarch(a)
local b={}
b["type"]=g.superMapScuffleConst.MAP_ACT_INFO.MARCH_TYPE
return b
end
function _gwusDead(a)
local b={}
b["type"]=g.superMapScuffleConst.MAP_ACT_INFO.REVIVING_TYPE
return b
end
function _gwusDefAtk(a)
local b={}
b["type"]=g.superMapScuffleConst.MAP_ACT_INFO.STATIONED_TYPE
return b
end
_B(_M,"_gwusGameOver",2286,"setAutoBattle",580,"setAutoCombat",572)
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
if a.userData.userSelfInfo.BaseUserWarInfo.State~=g.superMapScuffleConst.EGuildWarUserState.GWUS_DEF_ATK then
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
if d~=h.BaseUserInfo.GuildId and h.BaseUserWarInfo.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_DEF_ATK then
return false
end
end
end
return true
end
function transScuffleScene(a)
local b=g.databaseManager.clanContendRobReader:getRowById(1)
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
_R("game/modules/superMapScuffle/mapView/mapUtil/SuperMapUtil",function(...) module(...,seeall("lib.Class"),_PS)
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
local m=g.databaseManager.superMapRobBuilderReader:getRowById(l)
if not m or m.auto_pass==0 then
e.noAcross=true
end
end
end end)
_R("game/modules/superMapScuffle/mapView/maps/SuperMapScuffleTiledMap",function(...) module(...,_SU"tiledMap.tiledMapAdapter.TiledMapScuffle",_PS)
SuperMapUtil=_RM"superMapScuffle.mapView.mapUtil.SuperMapUtil"
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
SuperMapProxy=_RM"superMapScuffle.SuperMapProxy"
SuperMapItemFactory=_RM("superMapScuffle.mapView.mapItems.factory.SuperMapItemFactory"):ins()
RouteFinder=_RM"superMapScuffle.mapView.mapComponent.RouteFinder"
SuperMapTileColorCpt=_RM"superMapScuffle.mapView.mapComponent.SuperMapTileColorCpt"
SuperMapBuilderEffectCpt=_RM"superMapScuffle.mapView.mapComponent.SuperMapBuilderEffectCpt"
SuperMapItemInfoCpt=_RM"superMapScuffle.mapView.mapComponent.SuperMapItemInfoCpt"
_B(_M,"ctor",3174)
function _addNoter(a)
regNotification(g.superMapScuffleConst.CC_PUSH_USER_STATE_CHANGE,a.onStateRmRouteFinder,a)
regNotification(g.superMapScuffleConst.CC_PUSH_MARCH_CHANGE,a.addRouteFinder,a)
regNotification(g.superMapScuffleConst.CC_NOTE_NETWORKCLOSED,a.clearRouteFinders,a)
regNotification(g.superMapScuffleConst.CC_NOTE_OPEN_RANDOM_BUILD,a.openRandomBuild,a)
regNotification(g.superMapScuffleConst.CC_NOTE_CLOSE_RANDOM_BUILD,a.closeRandomBuild,a)
regNotification(g.noteConst.NETWORK_CLOSE,a.clearRouteFinders,a)
regNotification(g.superMapScuffleConst.CC_NOTE_ROUND_CHANGE,a.onRoundChange,a)
end
function _removeNoter(a)
removeNotification(g.superMapScuffleConst.CC_PUSH_USER_STATE_CHANGE,a)
removeNotification(g.superMapScuffleConst.CC_PUSH_MARCH_CHANGE,a)
removeNotification(g.superMapScuffleConst.CC_NOTE_NETWORKCLOSED,a)
removeNotification(g.superMapScuffleConst.CC_NOTE_OPEN_RANDOM_BUILD,a)
removeNotification(g.superMapScuffleConst.CC_NOTE_CLOSE_RANDOM_BUILD,a)
removeNotification(g.noteConst.NETWORK_CLOSE,a)
removeNotification(g.superMapScuffleConst.CC_NOTE_ROUND_CHANGE,a)
end
_B(_M,"initMapTiles",7428,"setBrightTileInfo",3424,"_addConfigItem",6765,"createAndAddNewItemToMap",1264,"setItemLocalZOrder",103,"checkIsInterFace",5235)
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
for j,k in pairs(f)do
if k and k["isSelfGuild"]and not k:isSelfGuild()and k:isHomeItem()then
g.alertSuspend:showAlert(lang("translate_3888"))
return
end
end
if not a:checkIsInterFace(f,c)then Logger.showTrace("没交互 & 不能走")return end
a:onInterface(f)
end
function onRoundChange(a,b)local c=b.data a.curRound=c.curRound end
function onInterface(a,b)
for c,d in pairs(b)do
if not d:isUnLock({curRound=a.curRound})then
g.alertSuspend:showAlert(lang("translate_3889"))
return
end
local e=d:getTileObjectDto()
if e:isRandomBuild()and not e:getShowOfRandomBuild()then
return
end
if d:canInterface()then
local f=1
d:onInterface(nil,f)
return
end
end
end
_B(_M,"_dealPnFunc",3968,"isBlokingExit",250,"getAdaptMapBound",7966)
function initBuilderInfoCpt(a)
local b=a:getAllItems()
local c={
smTiledMapIns=a,
builderItems=b
}
local d=a._map:getTileMaxZOrder()+g.superMapScuffleConst.ITEM_ZORDR_LV.builder
a.builderInfoCpt=SuperMapItemInfoCpt:new(c)
a._map:addChild(a.builderInfoCpt)
a._map:reorderChild(a.builderInfoCpt,d)
end
function initBuilderEffectCpt(a)
local b=a:getAllItems()
local c={
smTiledMapIns=a,
builderItems=b
}
local d=a._map:getTileMaxZOrder()+g.superMapScuffleConst.ITEM_ZORDR_LV.builder
a.builderEffectCpt=SuperMapBuilderEffectCpt:new(c)
a._map:addChild(a.builderEffectCpt)
a._map:reorderChild(a.builderEffectCpt,d)
end
function onMapScaling(a,b,c)
a.builderEffectCpt:onMapScaling(b,c)
sendNotification(g.superMapScuffleConst.CC_NOTE_MAP_SCALE,{oldSca=b,newSca=c})
end
function initTileColorCpt(a)
local b={
smTiledMapIns=a,
}
local c=a._map:getTileMaxZOrder()+g.superMapScuffleConst.ITEM_ZORDR_LV.mark
a.tileColorCpt=SuperMapTileColorCpt:new(b)
a._map:addChild(a.tileColorCpt)
a._map:reorderChild(a.tileColorCpt,c)
end
function initUserMarch(a)
local b=g.mainData.superMapScuffleMapData.userData:getMarchUsersData()
for c,d in pairs(b)do
if d.BaseUserWarInfo.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_MARCH then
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
local f=g.mainData.superMapScuffleMapData.builderData
local h=f:getItemTableByBuildId(c.CurrentBuildId).coor
local i=f:getItemTableByBuildId(c.TargetBuildId).coor
local j=c.MarchStartTime
local k=c.MarchEndTime-j
local l=g.timeManager:getServerTime()
local m=c.MarchNeedSec-(l-j)
local n=g.mainData.superMapScuffleMapData.userData
local o=e==n.userSelfInfo.BaseUserInfo.GuildId
local p=d==n.userSelfInfo.BaseUserInfo.Uid
if not a.routeDict[d]then
local q=function()
a:removeRouteFinder()
end
local r=a._map:getTileMaxZOrder()+g.superMapScuffleConst.ITEM_ZORDR_LV.route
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
if d==g.superMapScuffleConst.EGuildWarUserState.GWUS_MARCH and e~=g.superMapScuffleConst.EGuildWarUserState.GWUS_MARCH then
a:removeRouteFinder(c)
end
end
_B(_M,"removeRouteFinder",4646,"setlocalization",4138,"clearRouteFinders",4931,"dispose",6361)
function _initMapObjectsDto(a,b)
a.mapObjectsDto=b
local c=a._map:getTileObjectsConfigs()
a.bigBuildDto=MapObjectsDto:new()
a.randomBuildDto=MapObjectsDto:new()
local d=c:count()
for e=0,c:count()-1 do
local f=c:objectAtIndex(e)
local h,i,j=a._map:parseObjectConfig(f)
local k=MapCoorDto:new(h,nil)
local l=TileObjectDto:new(k,i,j)
if l:isBigItemConfig()then
local m=MapCoorDto:new(h,nil)
local n=TileObjectDto:new(m,i,j)
a.bigBuildDto:insertTileObject(n)
end
if l:isRandomBuild()and not a.mapObjectsDto:getTileObjectDtoByCityBuildId(j)then
local o=g.mainData.superMapScuffleMapData.builderData
o:insertRandomBuildData(l)
l:setShowOfRandomBuild(false)
a.mapObjectsDto:insertTileObject(l)
end
if not l:canInterface()and not l:isServerObject()then
a.mapObjectsDto:insertTileObject(l)
end
end
end
function openRandomBuild(a,b)
local c=b.data.buildIds or{}
for d,e in ipairs(c)do
a:setShowOfItem(e,true)
end
end
function closeRandomBuild(a,b)
local c=b.data.buildIds
for d,e in ipairs(c)do
a:setShowOfItem(e,false)
end
end
function hideAllRandomItem(a)
if a.randomBuildDto then
local b=a.mapObjectsDto:getObjectsTable()or{}
for c,d in pairs(b)do
a:setShowOfItem(d)
end
end
end
function setShowOfItem(a,b,c)
local d=a:getItemByCityBuildId(b)
if d and d[1]then
if c then
d[1]:injectItemData()
end
d[1]:setVisible(c)
end
end end)
_R("game/modules/superMapScuffle/mapView/maps/SuperMapSmallMapView",function(...) module(...,_SU"BaseUI",_PS)
TiledMapCamera=_RU"tiledMap.TiledMapCamera"
SuperMapMapProxy=_RM"superMapScuffle.mapView.mapProxy.SuperMapMapProxy"
SuperMapSamllMapItem=_RM"superMapScuffle.mapView.mapComponent.SuperMapSamllMapItem"
SuperMapTimeUtil=_RM"superMapScuffle.enterView.SuperMapTimeUtil"
function dispose(a)
a:removeNoter()
if a.infoItem1 then
a.infoItem1:dispose()
end
if a.infoItem2 then
a.infoItem2:dispose()
end
if a.infoItem3 then
a.infoItem3:dispose()
end
if a.warnEffect then
a.warnEffect:removeFromParentAndCleanup(true)
a.warnEffect=nil
end
a:removeRes()
super.dispose(a)
end
_B(_M,"createInstance",239,"loadRes",617,"removeRes",626,"ctor",7050)
function initData(a)
a.userdata=g.mainData.superMapScuffleMapData:getUserData()
a.itemsData=g.mainData.superMapScuffleMapData:getItemsData()
a.userSelfInfo=a.userdata.userSelfInfo
a.configData=g.databaseManager.clanContendRobReader:getRowById(1)
end
function addNoter(a)
regNotification(g.superMapScuffleConst.CC_PUSH_MARCH_CHANGE,a.marchChangeHandler,a)
regNotification(g.superMapScuffleConst.CC_PUSH_USER_INFO_CHANGE,a.refreshItem,a)
regNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_BEGIN,a.battleBeginHandler,a)
regNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_END,a.battleEndHandler,a)
regNotification(g.superMapScuffleConst.CC_NOTE_MAP_SCALE,a.regMapSca,a)
regNotification(g.superMapScuffleConst.CC_PUSH_USER_STATE_CHANGE,a.onUserPosChange,a)
regNotification(g.superMapScuffleConst.CC_PUSH_USER_POS_CHANGE,a.onUserPosChange,a)
regNotification(g.superMapScuffleConst.CC_NOTE_OPEN_RANDOM_BUILD,a.openRandomBuildHandler,a)
regNotification(g.superMapScuffleConst.CC_NOTE_CLOSE_RANDOM_BUILD,a.closeRandomBuildHandler,a)
end
function removeNoter(a)
if hasNotification(g.superMapScuffleConst.CC_PUSH_MARCH_CHANGE,a)then
removeNotification(g.superMapScuffleConst.CC_PUSH_MARCH_CHANGE,a)
end
if hasNotification(g.superMapScuffleConst.CC_PUSH_USER_INFO_CHANGE,a)then
removeNotification(g.superMapScuffleConst.CC_PUSH_USER_INFO_CHANGE,a)
end
if hasNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)then
removeNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)
end
if hasNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_END,a)then
removeNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_END,a)
end
if hasNotification(g.superMapScuffleConst.CC_NOTE_MAP_SCALE,a)then
removeNotification(g.superMapScuffleConst.CC_NOTE_MAP_SCALE,a)
end
if hasNotification(g.superMapScuffleConst.CC_PUSH_USER_STATE_CHANGE,a)then
removeNotification(g.superMapScuffleConst.CC_PUSH_USER_STATE_CHANGE,a)
end
if hasNotification(g.superMapScuffleConst.CC_PUSH_USER_POS_CHANGE,a)then
removeNotification(g.superMapScuffleConst.CC_PUSH_USER_POS_CHANGE,a)
end
if hasNotification(g.superMapScuffleConst.CC_NOTE_OPEN_RANDOM_BUILD,a)then
removeNotification(g.superMapScuffleConst.CC_NOTE_OPEN_RANDOM_BUILD,a)
end
if hasNotification(g.superMapScuffleConst.CC_NOTE_CLOSE_RANDOM_BUILD,a)then
removeNotification(g.superMapScuffleConst.CC_NOTE_CLOSE_RANDOM_BUILD,a)
end
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_samll_map2")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.zkx1,a.zky1=a.Image_zhankuang:getPosition()
a.Panel_small_map:setScaleY(0)
a.Panel_info:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.num=10
a.mapSwitch=false
a.Image_xiala:setVisible(not a.mapSwitch)
a.Image_shouqi:setVisible(a.mapSwitch)
a.infoSwitch=false
a.Image_xiala1:setVisible(not a.infoSwitch)
a.Image_shouqi1:setVisible(a.infoSwitch)
a.Panel_info:setPosition(ccp(a.zkx1,a.zky1))
if a.mapInstance:getMapScaRatio()~=1 then
a.Panel_small_screen:setVisible(false)
else
a.Panel_small_screen:setVisible(true)
end
end
_B(_M,"marchChangeHandler",6076)
function battleBeginHandler(a,b)
local c=a.userdata:getSelfBaseUserWarInfo()
local d=c.State
if d~=g.superMapScuffleConst.EGuildWarUserState.GWUS_DEF_ATK then
return
end
if d==g.superMapScuffleConst.EGuildWarUserState.GWUS_DEF_ATK and a.proxy:getSelfIsFight()then
local e=b.data
if e.AtkUid==a.userSelfInfo.BaseUserInfo.Uid or e.DefUid==a.userSelfInfo.BaseUserInfo.Uid then
a.infoItem3:setData(a:gwusFight(e))
end
end
end
function gwusFight(a,b)
local c={}
c["type"]=g.superMapScuffleConst.MAP_ACT_INFO.BATTLE_TYPE
c["BeginTime"]=b.BeginTime
return c
end
_B(_M,"battleEndHandler",4562)
function createTabEvent(a)
local b={}
b["Button_world"]=function(...)
g.moduleManager.open(g.panelNameConst.superMapScuffleMapViewPanel)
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
if b==g.superMapScuffleConst.COMPETITION_PHASE.PROTECT_PHASE or b==g.superMapScuffleConst.COMPETITION_PHASE.CONFUSED_PHASE
or b==g.superMapScuffleConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
a:setVisible(true)
else
a:setVisible(false)
end
if a.phase==g.superMapScuffleConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
a.Label_schedule:setText(lang("ui_4325"))
else
if a.curFreeReviveNum==a.userSelfInfo.FreeReviveNum then return end
local e=a.configData["free_life"]-a.userSelfInfo.FreeReviveNum
a.Label_schedule:setText(string.format("%s/%s",e,a.configData["free_life"]))
a.curFreeReviveNum=a.userSelfInfo.FreeReviveNum
end
end
_B(_M,"openSmallMap",7055,"initView",1561)
function initInfoItem(a)
a.infoItem1=SuperMapSamllMapItem:new()
a.Panel_info:addChild(a.infoItem1)
a.infoItem2=SuperMapSamllMapItem:new()
a.Panel_info:addChild(a.infoItem2)
a.infoItem3=SuperMapSamllMapItem:new()
a.Panel_info:addChild(a.infoItem3)
end
function openRandomBuildHandler(a,b)a:refreshItem()print("=======开启随机建筑==1=====")end
function closeRandomBuildHandler(a,b)a:refreshItem()print("=======关闭随机建筑==1=====")end
function refreshItem(a)
local b=g.mainData.superMapScuffleMapData:getItemsData()
if a.userdata.userSelfInfo.BaseUserWarInfo:isGameOver()then
a.infoItem1:setData({type=0})
a.infoItem2:setData({type=0})
a.infoItem3:setData({type=0})
return
end
local c={}
local d=a.proxy:getEnemyAttackInfo()
if d["listData"][1]then
a.infoItem1:setData(d)
table.insert(c,1)
a.infoItem1:setVisible(true)
else
a.infoItem1:setVisible(false)
a.infoItem1:setData({type=0})
end
local e,f=a:isOpenRandomBuild()
if e then
table.insert(c,2)
a.infoItem2:setData({type=6,buildData=f})
a.infoItem2:setVisible(true)
else
a.infoItem2:setData({type=0})
a.infoItem2:setVisible(false)
end
if not a.proxy:getSelfIsFight()then
table.insert(c,3)
a.infoItem3:setData(a.proxy:getWarSituationInfo())
end
for h,i in ipairs(c)do
a["infoItem"..i]:setPositionY(-(55*h))
end
local j,k,l=SuperMapTimeUtil:getcountDown()
if j==g.superMapScuffleConst.COMPETITION_PHASE.COMPETITION_BRAWL_PHASE then
a.Label_schedule:setText(lang("ui_4325"))
else
if a.curFreeReviveNum==a.userSelfInfo.FreeReviveNum then return end
local m=a.configData["free_life"]-a.userSelfInfo.FreeReviveNum
a.Label_schedule:setText(string.format("%s/%s",m,a.configData["free_life"]))
a.curFreeReviveNum=a.userSelfInfo.FreeReviveNum
end
end
function isOpenRandomBuild(a)
local b=g.mainData.superMapScuffleMapData:getItemsData()
for c,d in ipairs(b:getOpenRandomData())do
local e=b.mapObjectsDto:getTileObjectDtoByCityBuildId(d.BuildId)
if e and e:getShowOfRandomBuild()then
return true,d
end
end
return false
end
_B(_M,"initSmallMap",5320,"regMapSca",6077)
function onStateChange(a,b)
local c=b.data.uid
local d=b.data.oldSt
local e=b.data.newSt
if e==g.superMapScuffleConst.EGuildWarUserState.GWUS_GAME_OVER then
a.Image_dingwei:setVisible(false)
end
end
_B(_M,"onUserPosChange",588)
function changePosNode(a)
local b=g.mainData.superMapScuffleMapData:getUserData()
local c=g.mainData.superMapScuffleMapData:getItemsData()
local d=b.userSelfInfo
local e=d.BaseUserWarInfo.State
local f=d.BaseUserWarInfo.BaseMarch.CurrentBuildId
local h=d.BaseUserWarInfo.BaseMarch.TargetBuildId
a.Image_dingwei:setVisible(false)
if e==g.superMapScuffleConst.EGuildWarUserState.GWUS_GAME_OVER then
return
end
if e==g.superMapScuffleConst.EGuildWarUserState.GWUS_MARCH then
local i=c:getItemTableByBuildId(h)
local j=a.mapInstance:getMap():getTilePos(i.coorId)
local k=ccp(j.x/a.scaFactor,j.y/a.scaFactor)
a.Image_dingwei:setPosition(k)
a.Image_dingwei:setVisible(true)
elseif e==g.superMapScuffleConst.EGuildWarUserState.GWUS_DEF_ATK then
local l=c:getItemTableByBuildId(f)
local m=a.mapInstance:getMap():getTilePos(l.coorId)
local n=ccp(m.x/a.scaFactor,m.y/a.scaFactor)
a.Image_dingwei:setPosition(n)
a.Image_dingwei:setVisible(true)
end
end
_B(_M,"dealPosVec",7276,"addTiledMapCamera",1784,"openZhankuang",928,"moveHide",4652,"playEffect",8116,"refreshEffect",6690) end)
_R("game/modules/superMapScuffle/mapView/maps/SuperMapTiledMap",function(...) module(...,_SU"tiledMap.TiledMap",_PS)
SuperMapUtil=_RM"superMapScuffle.mapView.mapUtil.SuperMapUtil"
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
SuperMapProxy=_RM"superMapScuffle.SuperMapProxy"
SuperMapItemFactory=_RM("superMapScuffle.mapView.mapItems.factory.SuperMapItemFactory"):ins()
RouteFinder=_RM"superMapScuffle.mapView.mapComponent.RouteFinder"
SuperMapTileColorCpt=_RM"superMapScuffle.mapView.mapComponent.SuperMapTileColorCpt"
SuperMapBuilderEffectCpt=_RM"superMapScuffle.mapView.mapComponent.SuperMapBuilderEffectCpt"
SuperMapItemInfoCpt=_RM"superMapScuffle.mapView.mapComponent.SuperMapItemInfoCpt"
_B(_M,"ctor",3174,"_addNoter",5549,"_removeNoter",4613,"initMapTiles",7190,"setBrightTileInfo",3424,"_addConfigItem",6765,"createAndAddNewItemToMap",1264,"setItemLocalZOrder",103,"checkIsInterFace",5235)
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
local k=g.mainData.superMapScuffleMapData.userData
local l=k.userSelfInfo.BaseUserInfo.GuildId
local m,n=a:getPath(d,e,nil,l)
if(not m)then
Logger.showTrace(string.format("起始地块:(%s,%s)->目标地块:(%s,%s)没有通路 ******实际地块:(%s,%s)",d.x,d.y,e.x,e.y,j.x,j.y))
end
a:onInterface(f,m)
end
_B(_M,"onInterface",5342,"_dealPnFunc",3968,"isBlokingExit",250,"getAdaptMapBound",7966,"initBuilderInfoCpt",6199,"initBuilderEffectCpt",6198,"onMapScaling",3960,"initTileColorCpt",5701)
function initUserMarch(a)
local b=g.mainData.superMapScuffleMapData.userData:getMarchUsersData()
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
local f=g.mainData.superMapScuffleMapData.builderData
local h=f:getItemTableByBuildId(c.CurrentBuildId).coor
local i=f:getItemTableByBuildId(c.TargetBuildId).coor
local j=c.MarchStartTime
local k=c.MarchEndTime-j
local l=g.timeManager:getServerTime()
local m=c.MarchNeedSec-(l-j)
local n=g.mainData.superMapScuffleMapData.userData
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
_R("game/modules/superMapScuffle/mapView/panels/SuperMapClickBuildingInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapClickBuildingInfoCell=_RM"superMapScuffle.mapView.cells.SuperMapClickBuildingInfoCell"
SuperMapClickBuildingBattleCell=_RM"superMapScuffle.mapView.cells.SuperMapClickBuildingBattleCell"
SuperMapMapProxy=_RM"superMapScuffle.mapView.mapProxy.SuperMapMapProxy"
function ctor(a,b,c)
super.ctor(a)
a._proxy=SuperMapMapProxy:ins()
a:initData(c)
a:initLayout()
a:addNoter()
a:setOutSideClose(true)
sendNotification(g.superMapScuffleConst.CC_HIDE_MAP_ITEMS,false)
end
function getName(a)return g.panelNameConst.superMapScuffleClickBuildingInfoPanel end
function addNoter(a)
regNotification(g.superMapScuffleConst.CC_PUSH_BUILD_GUILD_CHANGE,a.refreshAllQuene,a)
regNotification(g.superMapScuffleConst.CC_PUSH_USER_STATE_CHANGE,a.refreshAllQuene,a)
regNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_BEGIN,a.refreshAllQuene,a)
regNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_END,a.refreshAllQuene,a)
regNotification(g.superMapScuffleConst.CC_PUSH_ENTER_MAP,a.refreshAllQuene,a)
regNotification(g.superMapScuffleConst.CC_NOTE_GOTO_BATTLE_LIST,a.gotoBattleList,a)
end
function removeNoter(a)
if hasNotification(g.superMapScuffleConst.CC_PUSH_BUILD_GUILD_CHANGE,a)then
removeNotification(g.superMapScuffleConst.CC_PUSH_BUILD_GUILD_CHANGE,a)
end
if hasNotification(g.superMapScuffleConst.CC_PUSH_USER_STATE_CHANGE,a)then
removeNotification(g.superMapScuffleConst.CC_PUSH_USER_STATE_CHANGE,a)
end
if hasNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)then
removeNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)
end
if hasNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_END,a)then
removeNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_END,a)
end
if hasNotification(g.superMapScuffleConst.CC_PUSH_ENTER_MAP,a)then
removeNotification(g.superMapScuffleConst.CC_PUSH_ENTER_MAP,a)
end
if hasNotification(g.superMapScuffleConst.CC_NOTE_GOTO_BATTLE_LIST,a)then
removeNotification(g.superMapScuffleConst.CC_NOTE_GOTO_BATTLE_LIST,a)
end
end
function initData(a,b)
local c=b.data
a.tabIndex=b.tabId or 2
a.userData=g.mainData.superMapScuffleMapData.userData
a.tileObjectDto=c.tileObjectDto
a.itemData=c.itemData
a.isConnect=c.isConnect
a.baseUserWarInfo=a._proxy.userData:getSelfBaseUserWarInfo()
a.configReader=g.databaseManager.clanContendRobReader:getRowById(1)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_click_build_duilie")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0x65,0x46,0x16),nil,ccc3(0xff,0xff,0xff),nil)
local b={}
b[a.Button_attack]=function()a:tabsHandler(1)end
b[a.Button_defense]=function()a:tabsHandler(2)end
b[a.Button_battle]=function()a:tabsHandler(3)end
local c={}
c[a.Button_attack]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a.Button_defense]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a.Button_battle]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
a.tabButtons:setTouchBeginSoundMap(c)
local d={a.Button_attack,a.Button_defense,a.Button_battle}
a.Button_attack:setTitleOffsetPosition(ccp(0,-10))
a.Button_defense:setTitleOffsetPosition(ccp(0,-10))
a.Button_battle:setTitleOffsetPosition(ccp(0,-10))
a:initList()
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(d[a.tabIndex])
a:tabsHandler(a.tabIndex)
local e=g.databaseManager.superMapRobCityReader:getRowById(a.itemData.BuildId)
a.Label_weizhi_title:setText(e.city_name)
end
_B(_M,"tabsHandler",7348,"initList",4833,"_battleCellBenefitCreater",4091,"_cellBenefitCreater",4092,"gotoBattleList",1692,"refreshAllQuene",614)
function dispose(a)
a.tabButtons:dispose()
a._listViewAdapter:dispose()
sendNotification(g.superMapScuffleConst.CC_HIDE_MAP_ITEMS,true)
a:removeNoter()
super.dispose(a)
end end)
_R("game/modules/superMapScuffle/mapView/panels/SuperMapClickBuildingPanel_2",function()return function(...)
module(...,seeall("ui.BasePanel"),package.seeall)LessTimeLabelAdapter=require("ui.LessTimeLabelAdapter")
SuperMapMapProxy=require("game.modules.superMapScuffle.mapView.mapProxy.SuperMapMapProxy")
ListViewWithBaseCellAdapter=require("ui.ListViewWithBaseCellAdapter")SuperMapClickBuildingCell_1=require("game.modules.superMapScuffle.mapView.cells.SuperMapClickBuildingCell1_2")
SuperMapClickBuildingCell_2=require("game.modules.superMapScuffle.mapView.cells.SuperMapClickBuildingCell2_2")
function ctor(self,options,data)super.ctor(self,options,data)self._proxy=SuperMapMapProxy:ins()self:initData(data)
self:initLayout()self:addNoter()self:setOutSideClose(true,true,true)sendNotification(g.superMapScuffleConst.CC_HIDE_MAP_ITEMS,false)
end function addNoter(self)regNotification(g.superMapScuffleConst.CC_PUSH_BUILD_GUILD_CHANGE,self.refreshAllQuene,self)
regNotification(g.superMapScuffleConst.CC_PUSH_USER_STATE_CHANGE,self.refreshAllQuene,self)
regNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_BEGIN,self.battleBegin,self)regNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_END,self.refreshAllQuene,self)
regNotification(g.superMapScuffleConst.CC_PUSH_ENTER_MAP,self.refreshAllQuene,self)regNotification(g.superMapScuffleConst.CC_PUSH_USER_POS_CHANGE,self.setButtonState,self)
regNotification(g.superMapScuffleConst.CC_PUSH_BUILD_HP_CHANGE,self.updateBlood,self)regNotification(g.superMapConst.CC_NOTE_GOTO_BATTLE_LIST,self.gotoBattleList,self)
end function removeNoter(self)if hasNotification(g.superMapScuffleConst.CC_PUSH_BUILD_GUILD_CHANGE,self)then
removeNotification(g.superMapScuffleConst.CC_PUSH_BUILD_GUILD_CHANGE,self)end if hasNotification(g.superMapScuffleConst.CC_PUSH_USER_STATE_CHANGE,self)then
removeNotification(g.superMapScuffleConst.CC_PUSH_USER_STATE_CHANGE,self)end if hasNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_BEGIN,self)then
removeNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_BEGIN,self)end if hasNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_END,self)then
removeNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_END,self)end if hasNotification(g.superMapScuffleConst.CC_PUSH_ENTER_MAP,self)then
removeNotification(g.superMapScuffleConst.CC_PUSH_ENTER_MAP,self)end if hasNotification(g.superMapScuffleConst.CC_PUSH_USER_POS_CHANGE,self)then
removeNotification(g.superMapScuffleConst.CC_PUSH_USER_POS_CHANGE,self)end if hasNotification(g.superMapScuffleConst.CC_PUSH_BUILD_HP_CHANGE,self)then
removeNotification(g.superMapScuffleConst.CC_PUSH_BUILD_HP_CHANGE,self)end if hasNotification(g.superMapScuffleConst.CC_NOTE_GOTO_BATTLE_LIST,self)then
removeNotification(g.superMapScuffleConst.CC_NOTE_GOTO_BATTLE_LIST,self)end end
function getName(self)return g.panelNameConst.superMapScuffleClickBuildingPanel_2 end
function initData(self,data)self.data=data self.userData=g.mainData.superMapScuffleMapData.userData self.selfInfo=self.userData:getSelfInfo()
self.tileObjectDto=data.tileObjectDto self.itemData=data.itemData self.isConnect=data.isConnect self.baseUserWarInfo=self._proxy.userData:getSelfBaseUserWarInfo()
self.configReader=g.databaseManager.clanContendRobReader:getRowById(1)end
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
local isFight,BeginTime=self._proxy:getSelfIsFight()if self.baseUserWarInfo.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_DEF_ATK and not isFight then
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
return cell end function gotoBattleList(self,noter)local data=self.data self:close()g.moduleManager.open(g.panelNameConst.superMapScuffleClickBuildingInfoPanel,{data=data,tabId=3})
end function createTabEvent(self)local tab={}tab["Panel_attack"]=function(...)local data=self.data self:close()
g.moduleManager.open(g.panelNameConst.superMapScuffleClickBuildingInfoPanel,{data=data,tabId=1})end tab["Panel_defense"]=function(...)
local data=self.data self:close()g.moduleManager.open(g.panelNameConst.superMapScuffleClickBuildingInfoPanel,{data=data,tabId=2})
end tab["Panel_fight"]=function(...)local data=self.data self:close()g.moduleManager.open(g.panelNameConst.superMapScuffleClickBuildingInfoPanel,{data=data,tabId=3})
end tab["Button_xingjun"]=function(...)if self.isConnect==0 then g.alertSuspend:showAlert(lang("translate_3662"))
return end local isFight=self._proxy:getSelfIsFight()local targetBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId
if self.baseUserWarInfo.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_MARCH then if targetBuildId==self.itemData.BuildId then
g.alertSuspend:showAlert(lang("translate_3662"))return end end if not(self.baseUserWarInfo.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_DEF_ATK and not isFight)then
g.alertSuspend:showAlert(lang("translate_3662"))return end local cnFun=function()self:updateTime()end
self._proxy:sendMarch(self.itemData.BuildId,cnFun)end tab["Panel_touch"]=function(...)self._proxy:setAutoBattle(not self._proxy.isAutoBattle)
self:setSelectBtnState()end tab["Button_jiasu"]=function(...)if self.baseUserWarInfo.BaseMarch:isLimitMarch()then
local configReader=g.databaseManager.clanContendRobReader:getRowById(1)local text=string.format(lang("translate_3663"),configReader.minTime_walk)
g.alertSuspend:showAlert(text)return end if not self.baseUserWarInfo.BaseMarch:isMarchCD()then local configReader=g.databaseManager.clanContendRobReader:getRowById(1)
local text=string.format(lang("translate_3664"),configReader.gold_walk)local confirmCallback=function()if self.baseUserWarInfo.BaseMarch:isLimitMarch()then
local configReader=g.databaseManager.clanContendRobReader:getRowById(1)local text=string.format(lang("translate_3663"),configReader.minTime_walk)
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
g.util:shader(self.Button_attack,1,true)end else if self.baseUserWarInfo.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_DEF_ATK and not isFight then
self.Button_xingjun:setVisible(true)self.Button_xingjun:setTouchEnabled(true)g.util:shader(self.Button_xingjun,0,true)
else self.Button_xingjun:setVisible(true)g.util:shader(self.Button_xingjun,1,true)end end end end
function setSelectBtnState(self)if self._proxy.isAutoBattle then self.Image_open:setVisible(true)else
self.Image_open:setVisible(false)end end
function dispose(self)self:removeNoter()self.attack_listViewAdapter:dispose()self.defense_listViewAdapter:dispose()
self.fight_listViewAdapter:dispose()sendNotification(g.superMapScuffleConst.CC_HIDE_MAP_ITEMS,true)self._proxy=nil
self:removeTime()super.dispose(self)end
end end,true)
_R("game/modules/superMapScuffle/mapView/panels/SuperMapEnemyAttackPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapEnemyAttackCell=_RM"superMapScuffle.mapView.cells.SuperMapEnemyAttackCell"
_B(_M,"dispose",1271,"ctor",4957,"initLayout",3438,"initList",4836,"_cellBenefitCreater",4093)
function getName(a)return g.panelNameConst.superMapScuffleEnemyAttackPanel end end)
_R("game/modules/superMapScuffle/mapView/panels/SuperMapFightReportPersonPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapMapProxy=_RM"superMapScuffle.mapView.mapProxy.SuperMapMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapFightReportPersonCell=_RM"superMapScuffle.mapView.cells.SuperMapFightReportPersonCell"
_B(_M,"dispose",1271,"ctor",5679,"initListData",6537,"initLayout",5354,"initlist",4834,"cellBenefitCreater",4094,"resetData",931,"createTabEvent",533,"createTabSound",533)
function getName(a)return g.panelNameConst.superMapScuffleFightReportPersonPanel end end)
_R("game/modules/superMapScuffle/mapView/panels/SuperMapFightReportTeamPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapMapProxy=_RM"superMapScuffle.mapView.mapProxy.SuperMapMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapTimeUtil=_RM"superMapScuffle.enterView.SuperMapTimeUtil"
SuperMapFightReportTeamCell=_RM"superMapScuffle.mapView.cells.SuperMapFightReportTeamCell"
_B(_M,"dispose",1271,"ctor",6510,"initLayout",5358,"initlist",4835,"cellBenefitCreater",4095,"resetList",1800,"resetData",6947,"getUserKillNum",5283,"userExListSort",6214,"createTabEvent",533,"createTabSound",37)
function getName(a)return g.panelNameConst.superMapScuffleFightReportTeamPanel end end)
_R("game/modules/superMapScuffle/mapView/panels/SuperMapGameOverPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapScuffleConst=_RC"SuperMapScuffleConst"
SuperMapTimeUtil=_RM"superMapScuffle.enterView.SuperMapTimeUtil"
SuperMapMapProxy=_RM"superMapScuffle.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"ctor",5183,"initLayput",5993)
function setData(a)
a.guildsData=g.mainData.superMapScuffleMapData.guildsData
a.userData=g.mainData.superMapScuffleMapData.userData
a.userSelfInfo=a.userData:getSelfInfo()
a.guildInfo=a.guildsData:getGuildInfoById(a.userSelfInfo.BaseUserInfo.GuildId)
a.Label_name:setText(a.guildInfo.GuildName)
a.Label_juntuan_rank:setText(a.data.GuildRank)
a.Label_city_num:setText(a.data.GuildPoints)
a.Label_geren_num:setText(a.data.PvPKillNum)
if a.userData.userSelfInfo.BaseUserWarInfo.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_GAME_OVER then
a.Label_des:setVisible(true)
else
a.Label_des:setVisible(false)
end
end
function createTabEvent(a)
local b={}
b["Button_paihang"]=function(...)g.moduleManager.open(g.panelNameConst.superMapScuffleRankPanel)end
b["Button_back"]=function(...)
local b=SuperMapTimeUtil:getcountDown()
if b==SuperMapScuffleConst.COMPETITION_PHASE.PREPARATION_PHASE then
a:backScene()
else
a:close()
end
end
return b
end
_B(_M,"backScene",2066,"createTabSound",3369)
function getName(a)return g.panelNameConst.superMapScuffleGameOverPanel end
_B(_M,"dispose",959) end)
