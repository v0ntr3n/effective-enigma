local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RC=_P.rc local _RU=_P.ru
_R("game/modules/superMapCopy/SuperMapCopyScene",function(...) module(...,_SU"BaseScene",_PS)
SuperMapMapProxy=_RM"superMapCopy.mapView.mapProxy.SuperMapMapProxy"
MapDataDto=_RU"tiledMap.mapDto.MapDataDto"
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
SuperMapSmallMapView=_RM"superMapCopy.mapView.maps.SuperMapSmallMapView"
SuperMapTiledMap=_RM"superMapCopy.mapView.maps.SuperMapTiledMap"
TiledMapCamera=_RU"tiledMap.TiledMapCamera"
SuperMapBtnsItem=_RM"superMapCopy.mapView.mapComponent.SuperMapBtnsItem"
SuperMapPriceItem=_RM"superMapCopy.mapView.mapComponent.SuperMapPriceItem"
SuperMapReviveItem=_RM"superMapCopy.mapView.mapComponent.SuperMapReviveItem"
SuperMapChatItem=_RM"superMapCopy.mapView.mapComponent.SuperMapChatItem"
function dispose(a)
a:_removeNoter()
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
if a.reviveItem then
a.reviveItem:dispose()
end
if a.chatItem then
a.chatItem:dispose()
end
if a.victoryTipsItem then
a.victoryTipsItem:dispose()
end
a:removeResCache()
a:stopBgMusic()
super.dispose(a)
end
function ctor(a)
super.ctor(a)
a.isWarnEnd=true
local b=function(b,c)
a:addResCache()
a:initTestData()
a:initLayout()
a:_addNoter()
end
g.mainData.superMapCopyData:resetState()
g.mainData.legionCrossServerData:resetState()
a._proxy=SuperMapMapProxy:ins()
a._proxy:checkDataAvialable(function(...)
a._proxy:sendEnterMap(b)
end)
end
function regPushAllData(a)
a.builderData=g.mainData.superMapCopyMapData.builderData
a.userData=g.mainData.superMapCopyMapData.userData
a.guildsData=g.mainData.superMapCopyMapData.guildsData
a._proxy.builderData=g.mainData.superMapCopyMapData.builderData
a._proxy.userData=g.mainData.superMapCopyMapData.userData
a._proxy.guildsData=g.mainData.superMapCopyMapData.guildsData
a:initScene()
a:sceneReady()
end
_B(_M,"addResCache",4978,"removeResCache",4979)
function _addNoter(a)
regNotification(g.superMapCopyConst.CC_NOTI_TOUCH_MAP,a.mapTouchHandler,a)
regNotification(g.superMapCopyConst.CC_HIDE_MAP_ITEMS,a.mapItemHideHandler,a)
regNotification(g.superMapCopyConst.CC_PUSH_USER_REVIVE_CHANGE,a.userReviveHandler,a)
regNotification(g.superMapCopyConst.CC_PUSH_USER_STATE_CHANGE,a.userStateHandler,a)
regNotification(g.superMapCopyConst.CC_SET_LOCALIZATION,a.setLocalizationHandler,a)
regNotification(g.superMapCopyConst.CC_PUSH_BUILD_BATTLE_END,a.onBattleEnd,a)
regNotification(g.superMapCopyConst.CC_PUSH_BUILD_GUILD_CHANGE,a.onBuildGuildChange,a)
regNotification(g.superMapCopyConst.CC_NOTI_PUSH_ALLDATA,a.regPushAllData,a)
regNotification(g.superMapCopyConst.CC_PUSH_BUILD_HP_CHANGE,a.regPushBuildListChange,a)
regNotification(g.superMapCopyConst.CC_PUSH_MEMBER_LEAVE_GUILD,a.regPushLeaveGuild,a)
end
function _removeNoter(a)
if hasNotification(g.superMapCopyConst.CC_PUSH_MEMBER_LEAVE_GUILD,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_MEMBER_LEAVE_GUILD,a)
end
if hasNotification(g.superMapCopyConst.CC_NOTI_TOUCH_MAP,a)then
removeNotification(g.superMapCopyConst.CC_NOTI_TOUCH_MAP,a)
end
if hasNotification(g.superMapCopyConst.CC_HIDE_MAP_ITEMS,a)then
removeNotification(g.superMapCopyConst.CC_HIDE_MAP_ITEMS,a)
end
if hasNotification(g.superMapCopyConst.CC_PUSH_USER_REVIVE_CHANGE,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_USER_REVIVE_CHANGE,a)
end
if hasNotification(g.superMapCopyConst.CC_PUSH_USER_STATE_CHANGE,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_USER_STATE_CHANGE,a)
end
if hasNotification(g.superMapCopyConst.CC_SET_LOCALIZATION,a)then
removeNotification(g.superMapCopyConst.CC_SET_LOCALIZATION,a)
end
if hasNotification(g.noteConst.NETWORK_CLOSE,a)then
removeNotification(g.noteConst.NETWORK_CLOSE,a)
end
if hasNotification(g.superMapCopyConst.CC_PUSH_BUILD_BATTLE_END,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_BUILD_BATTLE_END,a)
end
if hasNotification(g.superMapCopyConst.CC_PUSH_BUILD_GUILD_CHANGE,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_BUILD_GUILD_CHANGE,a)
end
if hasNotification(g.superMapCopyConst.CC_PUSH_BATTLE_RESULT,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_BATTLE_RESULT,a)
end
if hasNotification(g.superMapCopyConst.CC_NOTI_PUSH_ALLDATA,a)then
removeNotification(g.superMapCopyConst.CC_NOTI_PUSH_ALLDATA,a)
end
if hasNotification(g.superMapCopyConst.CC_PUSH_BUILD_HP_CHANGE,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_BUILD_HP_CHANGE,a)
end
end
_B(_M,"initTestData",2)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_crossServerCopy_fight_main")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
a.Button_start:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
g.util:adapterNodePosition(a.Button_shouhui,false)
g.util:adapterNodePosition2(a.Button_shouhui,false)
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
function regPushLeaveGuild(a)
a._proxy:sendLeaveMap(
function()
if not g.mainData.legionCrossServerData:getGuildID()then
g.moduleManager.open(g.sceneNameConst.mainScene)
else
g.moduleManager.backScene()
end
end
)
end
function createTabEvent(a)
local b={}
b["Button_back"]=function(...)
a:regPushLeaveGuild()
end
b["Button_juntuan"]=function(...)
local b=a._proxy:getMapStartPos()
a.sMap:setlocalization(b,true)
end
b["Button_shouhui"]=function(...)
a:moveHideItems()
end
b["Button_big"]=function(...)
local b=g.databaseManager.clanContendCopyReader:getRowById(1)
local c=0.2
a.sMap:setScaleAct(c)
end
b["Button_small"]=function(...)
local b=g.databaseManager.clanContendCopyReader:getRowById(1)
local c=0.2
a.sMap:setScaleAct(-c)
end
b["Button_start"]=function(...)
local b=function()
a.Button_start:setVisible(false)
a:showMask(false)
a.Button_chongsheng:setVisible(true)
end
a._proxy:justPlay(b)
end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_juntuan"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_shouhui"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_big"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_small"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_start"]=g.soundConst.SOUND_UI_NORMAL_OPEN
return b
end
_B(_M,"showMask",1595,"moveHideItems",7817,"mapItemHideHandler",6625)
function userReviveHandler(a)
a:showMask(false)
a.reviveItem:setVisible(false)
a.Button_chongsheng:setVisible(false)
end
function userStateHandler(a,b)
local c=b.data
if c.uid==a.userData.userSelfInfo.BaseUserInfo.Uid then
if c.oldSt==g.superMapCopyConst.EGuildWarUserState.GWUS_MARCH then
g.alertSuspend:showAlert(lang("translate_3608"))
AudioEngine.playEffectByID(93)
end
end
if a.userData.userSelfInfo.BaseUserWarInfo.State==g.superMapCopyConst.EGuildWarUserState.GWUS_DEAD then
local d=b.data
if d.uid==a.userData.userSelfInfo.BaseUserInfo.Uid then
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.superMapCopyClickBuildingPanel)then
g.moduleManager.close(g.panelNameConst.superMapCopyClickBuildingPanel)
end
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.superMapCopyClickBuildingInfoPanel)then
g.moduleManager.close(g.panelNameConst.superMapCopyClickBuildingInfoPanel)
end
a:showMask(true)
a.reviveItem:setData()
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
local d=Logger.showInfo("创建大地图-初始化地块时间消耗-scene:"..(CCDirector:getCurrentTime()-b))
end
function setItemsStateByPhase(a)a.phase,a.startTime,a.countTime=1,0,0 end
function initItems(a)
local b=function(b)
a:showMask(b)
end
a.btnsItem=SuperMapBtnsItem:new()
a.priceItem=SuperMapPriceItem:new()
a.reviveItem=SuperMapReviveItem:new(b)
a.chatItem=SuperMapChatItem:new()
a:addWidget(a.reviveItem)
a:addWidget(a.priceItem)
a.Panel_left_adapter:addChild(a.chatItem)
a.Panel_right_adapter:addChild(a.btnsItem)
g.util:adapterNodePosition(a.Panel_right_adapter,false)
g.util:adapterNodePosition2(a.priceItem,false)
g.util:adapterNodePosition(a.priceItem,true)
g.util:adapterNodePosition(a.btnsItem,true)
g.util:adapterNodePosition(a.chatItem,false)
a:userReviveHandler()
end
function addSuperMap(a)
local b=
MapDataDto:new({
mapType=g.tiledMapConst.HEXAGONAL_MAP,
filePath=string.format("%s%s.tmx",g.resPathConst.superMapPath,"crossServerCopy"),
mapInitPos=ccp(0,0),
mapId=1
})
local c=CCDirector:getCurrentTime()
a.sMap=SuperMapTiledMap:new()
local d=a:getTouchPriority()or-2
a.sMap:regMapData(b,a.Panel_map,g.superMapCopyConst.CC_NOTI_TOUCH_MAP,d)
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
local c=g.databaseManager.clanContendCopyReader:getRowById(1)
local d=c.free_life-a.userData.userSelfInfo.FreeReviveNum
local e,f=a.userData.userSelfInfo.BaseUserWarInfo:isTouchEnable(d<=0)
if not e then
g.alertSuspend:showAlert(f)
return
end
local h=b.data
local i=a._proxy:getMapStartPos()
local j=MapCoorDto:new(i)
a.sMap:interfaceWithCoor(j,h)
end
_B(_M,"mapMoveEvent",7934)
function onBattleEnd(a,b)
local c=b.data.dto
if c.AtkUid==a.userData.userSelfInfo.BaseUserInfo.Uid and c.DefUid==0 then
g.alertSuspend:showAlert(lang("translate_3611"))
if a._proxy.isAutoBattle then
a._proxy:autoAttackHandler(c.BuildId)
else
a._proxy:setAutoCombat(false)
end
end
end
_B(_M,"playBgMusic",1055,"stopBgMusic",200,"onBuildGuildChange",1516)
function pushMainPopData(a,b)
if not b or next(b)==nil then return end
for c,d in ipairs(b)do
local e=d.rm
local f=d.add
if e and f then
if e.guildId==a.userData.userSelfInfo.BaseUserInfo.GuildId then
local h=a.guildsData:getGuildInfoById(f.guildId)
local i=g.databaseManager.superMapCopyCityReader:getRowById(f.buildId)
local j={40,i.city_name,h.GuildName,h.ServerId}
sendNotification(g.noteConst.PALY_MAIN_POP,j)
elseif f.guildId==a.userData.userSelfInfo.BaseUserInfo.GuildId then
local k=a.guildsData:getGuildInfoById(e.guildId)
local l=g.databaseManager.superMapCopyCityReader:getRowById(f.buildId)
local m={39,k.GuildName,k.ServerId,l.city_name}
sendNotification(g.noteConst.PALY_MAIN_POP,m)
end
end
end
end
_B(_M,"upToTop",2,"regPushBuildListChange",7074,"testSpine",8276) end)
_R("game/modules/superMapCopy/mapView/cells/SuperMapBuildEffectCell",function(...) module(...,_SM"superMap.mapView.cells.BaseSuperMapBuildEffectCell",_PS)
SuperMapMapProxy=_RM"superMapCopy.mapView.mapProxy.SuperMapMapProxy"
_uiJsonName="UI_crossServerCopy_myEffect"
_constKey="superMapCopyConst"
_mapDataKey="superMapCopyMapData"
_proPhaseName="PROTECT_PHASE"
_refreshProOnSpine=false end)
_R("game/modules/superMapCopy/mapView/cells/SuperMapClickBuildingBattleCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
_B(_M,"ctor",1015)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_crossServerCopy_click_build_duilie_jiaozhan")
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
g.moduleManager.open(g.panelNameConst.superMapCopyRanklistInfoPanel,a.moreDto["left"])
end
b["Image_icon_right"]=function(...)
if not a.moreDto["right"]or a.userSelfInfo.BaseUserInfo.Uid==a.moreDto["right"].cg_uid then
return
end
g.moduleManager.open(g.panelNameConst.superMapCopyRanklistInfoPanel,a.moreDto["right"])
end
return b
end
_B(_M,"createTabSound",3381)
function setData(a,b,c)
super.setData(a,b,c)
a.buildInfo=b.buildInfo
a.doBattleBeginArmyDto=b.doBattleBeginArmyDto
a.guildsData=g.mainData.superMapCopyMapData.guildsData
a.userData=g.mainData.superMapCopyMapData.userData
a.userSelfInfo=a.userData:getSelfInfo()
a.leftUserData=a.userData:getUserData(a.doBattleBeginArmyDto.AtkUid)
a:setHeadImageLeft()
local d,e
if not a.doBattleBeginArmyDto:isPvE()then
local f=a.buildInfo.monsterList[a.doBattleBeginArmyDto.DefUid]
local h=g.databaseManager.monsterReader:getRowById(f)
local i=g.databaseManager.monsterTmplReader:getRowById(h.prototype_id)
a.Label_right_name:setText(i.name)
a.Label_right_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(i.init_quality)))
a.Label_right_tili_num:setText(a.buildInfo:getMonsterEnergy(a.doBattleBeginArmyDto.DefUid))
a.Label_right_zhanli_num:setText(g.util.dealNumToWanStr(a.buildInfo:getMonsterPower(a.doBattleBeginArmyDto.DefUid)))
a.Label_juntuan_right_name:setText("")
a.Label_right_tili:setVisible(true)
a.Label_right_zhanli:setVisible(true)
a:setMonsterHead(f)
else
local j=g.databaseManager.superMapCopyCityReader:getRowById(a.buildInfo.BuildId)
local k=j.defendName
a.Label_right_name:setText(k)
a.Label_juntuan_right_name:setText(j.city_name)
a.Label_right_tili_num:setText(" ")
a.Label_right_zhanli_num:setText(" ")
a.Label_right_tili:setVisible(false)
a.Label_right_zhanli:setVisible(false)
a:setCityHead(j)
end
if not a._timeLblAdapter then
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_32,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
end
a:addTime()
local l=a.leftUserData.BaseUserInfo
local m=a.guildsData:getGuildInfoById(l.GuildId).GuildName
local n=string.format("%s.s%s",l.RoleName,l.ServerId%10000)
a.Label_left_name:setText(n)
a.Label_left_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(l.Quality)))
a.Label_juntuan_left_name:setText(m)
a.Label_left_zhanli_num:setText(g.util.dealNumToWanStr(l.Power))
a.Label_left_tili_num:setText(a.leftUserData.BaseUserWarInfo.Energy)
a.Label_left_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(l.Quality)))
a:setMoreData(l,e)
end
function setMoreData(a,b,c)a.moreDto={}a.moreDto["left"]=a:setMoreDataDto(b)end
_B(_M,"setMoreDataDto",7409,"setCityHead",6684,"_removeCityHead",2241)
function setMonsterHead(a,b)
a:_removeHeadImageRight()
local c=g.priceIconFactory:createIconById(g.priceTypeConst.MONSTER,b,nil,g.priceTypeConst.TYPE_4)
c:setAnchorPoint(ccp(0.5,0.5))
a.Image_icon_right:addChild(c)
end
_B(_M,"setHeadImageLeft",6977,"setHeadImageRight",6978,"_removeHeadImage",2243,"_removeHeadImageRight",2244)
function addTime(a)
if a._timeLblAdapter then
local b=g.databaseManager.clanContendCopyReader:getRowById(1)
local c=g.timeManager:getServerTime()
local d=b.attackBuild_time
local e=a.doBattleBeginArmyDto.BeginTime+d-c
a.Label_32:setText(g.timeUtil:getTimeString(e))
a._timeLblAdapter:setLessTime(e)
end
end
_B(_M,"_lessTimerChangeFunc",1051,"_lessTimerComplete",168,"removeTime",2120,"dispose",2535) end)
_R("game/modules/superMapCopy/mapView/cells/SuperMapClickBuildingCell_1",function(...) module(...,_SU"BaseListViewCell",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",1015)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_crossServerCopy_click_build_cell1")
a:addChild(a.panel)
a.Image_tishi_left=a.panel:getUIByName("Image_tishi_left")
a.Image_tishi_right=a.panel:getUIByName("Image_tishi_right")
a.Label_time=a.panel:getUIByName("Label_time")
a.Image_right=a.panel:getUIByName("Image_right")
a.Image_left=a.panel:getUIByName("Image_left")
end
function setData(a,b,c)
super.setData(a,b,c)
a.buildInfo=b.buildInfo
a.doBattleBeginArmyDto=b.doBattleBeginArmyDto
a.userData=g.mainData.superMapCopyMapData.userData
a.selfInfo=a.userData:getSelfInfo()
a.userData=g.mainData.superMapCopyMapData.userData
a.leftUserData=a.userData:getUserData(a.doBattleBeginArmyDto.AtkUid)
a:setHeadImageLeft()
a.Image_tishi_left:setVisible(a.doBattleBeginArmyDto.AtkUid==a.selfInfo.BaseUserInfo.Uid)
a.Image_tishi_right:setVisible(false)
if not a.doBattleBeginArmyDto:isPvE()then
local d=a.buildInfo.monsterList[a.doBattleBeginArmyDto.DefUid]
a:setMonsterHead(d)
else
a:setCityHead()
end
if not a._timeLblAdapter then
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
end
a:addTime()
end
function setMonsterHead(a,b)
a:_removeHeadImage2()
a.headImage2=g.priceIconFactory:createIconById(g.priceTypeConst.MONSTER,b,nil,g.priceTypeConst.TYPE_3)
a.headImage2:setAnchorPoint(ccp(0.5,0.5))
a.Image_right:addChild(a.headImage2)
end
function setCityHead(a)
a:_removeCityHead()
local b=g.databaseManager.superMapCopyCityReader:getRowById(a.buildInfo.BuildId)
a.head=ImageView:create()
a.head:ignoreContentAdaptWithSize(false)
a.head:setAnchorPoint(CCPoint(0.5,0.5))
a.head:setSize(CCSizeMake(70,70))
local c=string.format("%sclanContend/%s.png",g.resPathConst.UiSource,b["cityHead"])
a.head:loadTexture(c)
a.Image_right:addChild(a.head)
end
_B(_M,"_removeCityHead",2241,"setHeadImageLeft",6995,"setHeadImageRight",6996,"_removeHeadImage",2243,"_removeHeadImage2",2244)
function addTime(a)
if a._timeLblAdapter then
local b=g.databaseManager.clanContendCopyReader:getRowById(1)
local c=g.timeManager:getServerTime()
local d=b.attackBuild_time
local e=a.doBattleBeginArmyDto.BeginTime+d-c
a.Label_time:setText(g.timeUtil:getTimeString(e))
a._timeLblAdapter:setLessTime(e)
end
end
_B(_M,"_lessTimerChangeFunc",1051,"_lessTimerComplete",168,"removeTime",2120,"dispose",2534) end)
_R("game/modules/superMapCopy/mapView/cells/SuperMapClickBuildingCell_2",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"dispose",970,"ctor",1015)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_crossServerCopy_click_build_cell2")
a:addChild(a.panel)
a.Image_tishi=a.panel:getUIByName("Image_tishi")
a.Image_tx=a.panel:getUIByName("Image_tx")
end
function setData(a,b,c)
super.setData(a,b,c)
a.userInfo=b.user
a:_removeHeadImage()
if not b.isMonster then
a.userData=g.mainData.superMapCopyMapData.userData
a.selfInfo=a.userData:getSelfInfo()
a.Image_tishi:setVisible(a.userInfo.BaseUserInfo.Uid==a.selfInfo.BaseUserInfo.Uid)
a:setHeadImage(a.userInfo.BaseUserInfo)
else
a.Image_tishi:setVisible(false)
a:setMonsterHead()
end
end
function setMonsterHead(a)
local b=g.priceIconFactory:createIconById(g.priceTypeConst.MONSTER,a.userInfo.monster,nil,g.priceTypeConst.TYPE_3)
b:setAnchorPoint(ccp(0.5,0.5))
a.Image_tx:addChild(b)
end
_B(_M,"_removeHeadImage",2243)
function setHeadImage(a,b)
a.headImage=HeadIcon:new()
local c={
utid=b.UtID,
size=66,
quality=b.Quality,
fashionId=b.DressID,
frameId=b.AvatarID or 0,
title_id=0,
}
a.headImage:setData(c)
a.Image_tx:addChild(a.headImage)
end end)
_R("game/modules/superMapCopy/mapView/cells/SuperMapClickBuildingInfoCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
SuperMapMapProxy=_RM"superMapCopy.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"dispose",970,"ctor",2397,"initLayout",7639)
function setData(a,b,c)
super.setData(a,b,c)
a.buildInfo=b.buildInfo
a.userOtherDto=b.user
a.isMonster=b.isMonster
a.id=b.user.id
a.userData=g.mainData.superMapCopyMapData.userData
a.guildsData=g.mainData.superMapCopyMapData.guildsData
a.userSelfInfo=a.userData:getSelfInfo()
local d,e=nil,nil
if a.userOtherDto then
d=a.userOtherDto.BaseUserInfo
e=a.userOtherDto.BaseUserWarInfo
end
local f=""
local h=""
local i=""
local j=0
local k=0
if a.isMonster then
local l=g.databaseManager.monsterReader:getRowById(a.userOtherDto.monster)
local m=g.databaseManager.monsterTmplReader:getRowById(l.prototype_id)
f=m.name
h=""
j=a.buildInfo:getMonsterPower(a.id)
k=a.buildInfo:getMonsterEnergy(a.id)
i=ccc3(g.qualityColourConst.getColourByQualityId(m.init_quality))
a:setMonsterHead(a.userOtherDto.monster)
else
f=string.format("%s.s%s",d.RoleName,d.ServerId%10000)
h=a.guildsData:getGuildInfoById(d.GuildId).GuildName
j=d.Power
k=e.Energy
i=ccc3(g.qualityColourConst.getColourByQualityId(d.Quality))
a:setMoreData(d)
a:setHeadImage(d)
end
a.Label_geren_name:setText(f)
a.Label_geren_name:setColor(i)
a.Label_juntuan_name:setText(h)
a.Label_zhanli_num:setText(g.util.dealNumToWanStr(j))
a.Label_tili_num:setText(k)
a:setUserState()
a:setBtnState(d,e)
end
function setUserState(a)
if a.isMonster then
a.Image_zhuangtai:setVisible(false)
a.Image_zhuangtai2:setVisible(true)
return
end
if a.userOtherDto.BaseUserWarInfo.State==g.superMapCopyConst.EGuildWarUserState.GWUS_MARCH then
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
if a.isMonster then
local d=a.userSelfInfo.BaseUserWarInfo.State==g.superMapCopyConst.EGuildWarUserState.GWUS_DEF_ATK and
a.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId==a.buildInfo.BuildId and not a.buildInfo:checkUserIsFight(a.id)
and not a.buildInfo:checkUserIsFight(a.userSelfInfo.BaseUserInfo.Uid)
a.Button_battle:setVisible(true)
a.Button_battle:setTouchEnabled(d)
if d then
g.util:shader(a.Button_battle,0,true)
else
g.util:shader(a.Button_battle,1,true)
end
else
local e=a.userSelfInfo.BaseUserInfo.Uid
local f=b.Uid
if a.userSelfInfo.BaseUserInfo.Uid==b.Uid then
return
end
if a.userSelfInfo.BaseUserInfo.GuildId==b.GuildId then
a.Image_same:setVisible(true)
else
a.Button_battle:setVisible(true)
if a.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId==a.buildInfo.BuildId and
not a.buildInfo:checkUserIsFight(f)
and not a.buildInfo:checkUserIsFight(e)
and c.State==g.superMapCopyConst.EGuildWarUserState.GWUS_DEF_ATK
and a.userSelfInfo.BaseUserWarInfo.State==g.superMapCopyConst.EGuildWarUserState.GWUS_DEF_ATK then
a.Button_battle:setTouchEnabled(true)
g.util:shader(a.Button_battle,0,true)
else
a.Button_battle:setTouchEnabled(false)
g.util:shader(a.Button_battle,1,true)
end
end
end
end
function setMonsterHead(a,b)
a:_removeHeadImage()
local c=g.priceIconFactory:createIconById(g.priceTypeConst.MONSTER,b,nil,g.priceTypeConst.TYPE_7)
c:setAnchorPoint(ccp(0.5,0.5))
a.Image_iconBg:addChild(c)
end
_B(_M,"setHeadImage",6285,"_removeHeadImage",2243)
function createTabEvent(a)
local b={}
b["Image_iconBg"]=function(...)
if a.isMonster then
return
end
if a.userSelfInfo.BaseUserInfo.Uid==a.moreDto.cg_uid then
return
end
g.moduleManager.open(g.panelNameConst.superMapRanklistInfoPanel,a.moreDto)
end
b["Button_battle"]=function(...)
local b=function()
g.util:shader(a.Button_battle,1,true)
sendNotification(g.superMapCopyConst.CC_NOTE_GOTO_BATTLE_LIST)
end
a._proxy:sendChallenge(a.buildInfo.BuildId,a.id,b)
end
return b
end
_B(_M,"setMoreData",7678,"createTabSound",3379) end)
_R("game/modules/superMapCopy/mapView/cells/SuperMapFightReportPersonCell",function(...) module(...,_SU"BaseListViewCell",_PS)HeadIcon=require"ui.headIcon.headIcon"SuperMapMapProxy=_RM"superMapCopy.mapView.mapProxy.SuperMapMapProxy"FightProxy=require"game.battle.fight.FightProxy":ins()
_B(_M,"ctor",2415)
function initLayout(a)a.panel=g.baseJsonUI:new"UI_crossServerCopy_geren_zhanbao_cell"a:addChild(a.panel)a:initWidgetVariables(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end
function createTabEvent(a)local b={}b.Image_iconBg2=function()end b.Panel_dianji=function()a:playFightReport{fightReportId=a.data.ReportId}end return b end
function playFightReport(a,b)local c=function(a)if a==""then g.alertSuspend:showAlert(lang"translate_664")return end local b={}b.battleRecord=a FightProxy:decodeFightReport(a)FightProxy:setFightOperateType{1}FightProxy:setFightBaseData{isJump=true}g.battleManager:creatFight(g.fightConst.NORMAL_REPORT,b)end g.network:sendMsg(g.netConst.CS_BATTLE_GETRECORD,function(a)c(a,b)end,{b.fightReportId})end
function playFightReport1(a,b)local c=function(b,c)if b==""then g.alertSuspend:showAlert(lang"legion_map_14")else local d={}d.fightReport=b d.myInfo={name=a.AtkData.RoleName,fc=a.AtkData.Power,htid=a.AtkData.UtID,quality=a.AtkData.Quality}d.oppoInfo={name=a.DefData.RoleName,fc=a.DefData.Power,htid=a.DefData.UtID,quality=a.DefData.Quality}g.battleManager:creatFight(g.fightConst.COPY_FRIEND,d)end end g.network:sendMsg(g.netConst.CS_BATTLE_GETRECORD,function(a)c(a,b)end,{b.fightReportId})end
function createTabSound(a)local b={}b.Image_iconBg2=2 return b end
function setData(a,b,c)super.setData(a,b,c)a:setAtkIsSelfData(b)local d=g.databaseManager.superMapCopyCityReader:getRowById(b.BuildId)a.Label_didian1:setText(d.city_name)a.Label_didian2:setText(d.city_name)local e=b.BattleTime-g.timeUtil:getToday0AmTimeStamp(b.BattleTime)a.Label_time1:setText(g.timeUtil:getTimeString(e))a.Label_time2:setText(g.timeUtil:getTimeString(e))end
function setAtkIsSelfData(a,b)a.AtkData=a.proxy:getBattleLogUserDataByUid(b.AtkUid)local c=g.databaseManager.superMapCopyCityReader:getRowById(b.BuildId).monster_team_id[b.DefUid]local d=g.databaseManager.teamReader:getRowById(c).monsters[1][1]local e=g.databaseManager.monsterReader:getRowById(d)a.DefData=g.databaseManager.monsterTmplReader:getRowById(e.prototype_id)local f=string.format(".s%s",a.AtkData.ServerId%10000)local h=""a.Label_name1:setText(string.format("%s%s",a.AtkData.RoleName,f))a.Label_name2:setText(string.format("%s%s",a.DefData.name,h))a.Label_type1:setText(a:getAttackerOrDefenderByType(1))a.Label_type2:setText(a:getAttackerOrDefenderByType(0))a.Label_num1:setText(g.util.dealNumToWanStr(a.AtkData.Power))a.Label_num2:setText(g.util.dealNumToWanStr(b.fightForce))local i,j=1,0 if b.IsAtkWin==0 then i,j=0,1 end a.Image_type1:loadTexture(a:getVictoryOrDefeatByType(i))a.Image_type2:loadTexture(a:getVictoryOrDefeatByType(j))a.Label_name1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.AtkData.Quality)))a.Label_name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.DefData.init_quality)))local k={}k.utid=a.AtkData.UtID k.quality=a.AtkData.Quality k.dress_id=a.AtkData.DressID k.title_id=a.AtkData.TitleID a:setHeadImage(a.headImage1,a.Image_iconBg1,k)a:setMonsterHead(a.headImage2,d)end
function setMonsterHead(a,b,c)a:_removeHeadImage(b)b=g.priceIconFactory:createIconById(g.priceTypeConst.MONSTER,c,nil,g.priceTypeConst.TYPE_7)b:setAnchorPoint(ccp(.5,.5))a.Image_iconBg2:addChild(b)end
_B(_M,"_removeHeadImage",1601)
function getAttackerOrDefenderByType(a,b)if b==1 then return lang"translate_3633"else return lang"translate_3634"end end
_B(_M,"getVictoryOrDefeatByType",3111)
function setHeadImage(a,b,c,d)a:_removeHeadImage(b)b=HeadIcon:new()local e={utid=d.utid,size=90,quality=d.quality,fashionId=d.dress_id,frameId=d.avatar_id or 0,title_id=d.title_id or 0}b:setData(e)c:addChild(b)end end)
_R("game/modules/superMapCopy/mapView/cells/SuperMapFightReportTeamCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",1015)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_crossServerCopy_juntuan_zhanbao_cell")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",6955)
function setHeadImage(a,b)
a:_removeHeadImage()
local c=b.UtID
local d=b.Quality
local e=b.DressID
local f=b.AvatarID or 0
local g=0
a.headImage=HeadIcon:new()
local h={
utid=c,
size=90,
quality=d,
fashionId=e,
frameId=f,
title_id=g,
}
a.headImage:setData(h)
a.Image_iconBg:addChild(a.headImage)
end
_B(_M,"_removeHeadImage",2243)
function createTabEvent(a)
local b={}
b["Button_xiangqing"]=function(...)g.moduleManager.open(g.panelNameConst.superMapCopyFightReportPersonPanel,a.data)end
return b
end
_B(_M,"createTabSound",1981) end)
_R("game/modules/superMapCopy/mapView/cells/SuperMapItemInfoCell",function(...) module(...,_SU"BaseUI",_PS)
SuperMapMapProxy=_RM"superMapCopy.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"createInstance",239,"ctor",2550,"getProxy",243,"createEventTable",533,"createTabSound",533,"loadRes",2,"removeRes",2)
function addNoter(a)
regNotification(g.superMapCopyConst.CC_PUSH_BUILD_HP_CHANGE,a.updateCityInfo,a)
regNotification(g.superMapCopyConst.CC_PUSH_BUILD_GUILD_CHANGE,a.updateCityInfo,a)
end
function removeNoter(a)
if hasNotification(g.superMapCopyConst.CC_PUSH_BUILD_HP_CHANGE,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_BUILD_HP_CHANGE,a)
end
if hasNotification(g.superMapCopyConst.CC_PUSH_BUILD_GUILD_CHANGE,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_BUILD_GUILD_CHANGE,a)
end
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_crossServerCopy_city")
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
a.itemData=a.item:getItemData()
a.userData=g.mainData.superMapCopyMapData.userData
a.guildsData=g.mainData.superMapCopyMapData.guildsData
a.cityDbReader=a.itemData:getCityDb()
a:initCell()
a:updateCell()
end
_B(_M,"initCell",2,"updateCell",180,"updateCityInfo",7734,"updateOccupied",7302,"updateBlood",5208,"dispose",1684) end)
_R("game/modules/superMapCopy/mapView/cells/SuperMapPassRewardViewCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapProxy=_RM"superMapCopy.mapView.mapProxy.SuperMapMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRewardViewItemCell=_RM"superMap.mapView.cells.SuperMapRewardViewItemCell"
_B(_M,"ctor",3058)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_crossServerCopy_reward_cell")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.Button_confirm=a.panel:getUIByName("Button_get")
a.Image_receive=a.panel:getUIByName("Image_receive")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"initList",4838,"_cellBenefitCreater",4097)
function setData(a,b,c)
super.setData(a,b,c)
a:_refreshContent()
a:refreshUI()
a._listViewAdapter:resetData(b.cityDb.level_reward)
end
_B(_M,"refreshUI",6438,"createTabSound",1945)
function createEventTable(a)
local b={}
b["Button_get"]=function()
a.proxy:getReceiveReward(a.data.BuildId,a.data.cityDb.level_reward)
end
return b
end
_B(_M,"dispose",224)
function _refreshContent(a)a.Label_place_num:setText(a.data.cityDb.city_name)end end)
_A("game/modules/superMapCopy/mapView/mapComponent/RouteFinder","game/modules/superMap/mapView/mapComponent/RouteFinder")
_R("game/modules/superMapCopy/mapView/mapComponent/SuperMapBtnsItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapProxy=_RM"superMapCopy.mapView.mapProxy.SuperMapMapProxy"
SuperMapConst=_RC"SuperMapCopyConst"
_B(_M,"createInstance",239,"dispose",973,"ctor",5091)
function _addNoter(a)
regNotification(g.superMapCopyConst.CC_NOTE_MAP_TASK_RP,a.setTaskRpState,a)
regNotification(g.superMapCopyConst.CC_PUSH_BUILD_RECERVE_REWARD,a.updateRed,a)
end
function _removeNoter(a)
if hasNotification(g.superMapCopyConst.CC_PUSH_BUILD_RECERVE_REWARD,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_BUILD_RECERVE_REWARD,a)
end
if hasNotification(g.superMapCopyConst.CC_NOTE_MAP_TASK_RP,a)then
removeNotification(g.superMapCopyConst.CC_NOTE_MAP_TASK_RP,a)
end
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_crossServerCopy_fight_main_cell1")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.Image_jiangli_red=a.panel:getUIByName("Image_jiangli_red")
a:updateRed()
a.sx,a.sy=a:getPosition()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function updateRed(a)a.Image_jiangli_red:setVisible(#a.proxy:canReceiveReward()>0)end
_B(_M,"setTaskRpState",1627,"setCurPhase",6297)
function createTabEvent(a)
local b={}
b["Button_buzhen"]=function(...)g.moduleManager.open(g.sceneNameConst.formationScene,nil,true)end
b["Button_zhanbao"]=function(...)g.moduleManager.open(g.panelNameConst.superMapCopyFightReportTeamPanel)end
b["Button_jiangli"]=function(...)g.moduleManager.open(g.panelNameConst.superMapCopyRewardViewPanel)end
b["Button_guize"]=function(...)g.moduleManager.open(g.panelNameConst.introductionPanel,114)end
return b
end
function createTabSound(a)
local b={}
b["Button_buzhen"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhanbao"]=g.soundConst.SOUND_TASK
b["Button_jiangli"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_guize"]=g.soundConst.SOUND_TASK
return b
end
_B(_M,"isShow",1343,"moveHide",6291) end)
_R("game/modules/superMapCopy/mapView/mapComponent/SuperMapBuilderEffectCpt",function(...) module(...,_SU"BaseUI",_PS)
SuperMapBuildEffectCell=_RM"superMapCopy.mapView.cells.SuperMapBuildEffectCell"
_B(_M,"ctor",2671,"initData",2765,"initCpt",150,"refreshCpt",2,"initEffectCell",7497,"onMapScaling",3644,"clearEffectNodes",3982,"dispose",977) end)
_R("game/modules/superMapCopy/mapView/mapComponent/SuperMapChatItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapConst=_RC"SuperMapCopyConst"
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
_B(_M,"createInstance",239,"dispose",1747,"ctor",7137,"setCurPhase",3649)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_crossServerCopy_fight_main_cell4")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.sx,a.sy=a:getPosition()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"onReceiveMainMSG",5712,"setChatInfo",6872,"setMessage",8009,"createTabEvent",4501,"createTabSound",1989,"isShow",1343,"moveHide",6294) end)
_R("game/modules/superMapCopy/mapView/mapComponent/SuperMapItemInfoCpt",function(...) module(...,_SU"BaseUI",_PS)
SuperMapItemInfoCell=_RM"superMapCopy.mapView.cells.SuperMapItemInfoCell"
_B(_M,"ctor",3843,"loadRes",2,"removeRes",2,"addNoter",2,"removeNoter",2,"initData",2766,"initCpt",151,"initItemInfo",7498,"clearItemInfoNodes",3983,"dispose",2532) end)
_R("game/modules/superMapCopy/mapView/mapComponent/SuperMapPriceItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapConst=_RC"SuperMapCopyConst"
_B(_M,"createInstance",239,"dispose",1004)
function ctor(a)
super.ctor(a)
a:setPosition(ccp(600,590))
a.isShowItem=true
a:initLayout()
a:addBindSetter()
a:_energyChange()
a:_goldChange()
a:_fcChange()
end
function addBindSetter(a)
g.mainData.superMapCopyData:bindSetter("energy",a._energyChange,a)
g.mainData.userdata:bindSetter("gold",a._goldChange,a)
g.mainData.superMapCopyData:bindSetter("power",a._fcChange,a)
end
function unbindSetter(a)
g.mainData.superMapCopyData:unbindSetter("energy",a)
g.mainData.userdata:unbindSetter("gold",a)
g.mainData.superMapCopyData:unbindSetter("power",a)
end
function _fcChange(a)
local b=g.mainData.superMapCopyData.power
b=g.util.dealNumToWanStr(b)
a["Label_ziyuan3"]:setText(b)
end
_B(_M,"_goldChange",3216,"setCurPhase",4415)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_crossServerCopy_fight_main_cell2")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.sx,a.sy=a:getPosition()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function _energyChange(a)
local b=g.databaseManager.clanContendCopyReader:getRowById(1)
local c=b["initial_energy"]
local d=b["min_energy"]
local e=g.mainData.superMapCopyData:getEnergy()
if e<d then
e=d
end
a["Label_ziyuan1"]:setText(string.format("%s/%s",e,c))
end
function createTabEvent(a)
local b={}
b["Button_jia2"]=function(...)g.moduleManager.open(g.panelNameConst.vipPanel)end
return b
end
function createTabSound(a)
local b={}
b["Button_jia2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"isShow",1343,"moveHide",6292) end)
_R("game/modules/superMapCopy/mapView/mapComponent/SuperMapReviveItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapMapProxy=_RM"superMapCopy.mapView.mapProxy.SuperMapMapProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
SuperMapConst=_RC"SuperMapCopyConst"
_B(_M,"createInstance",239,"dispose",998,"ctor",5570)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_crossServerCopy_fight_main_cell3")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.sx,a.sy=a:getPosition()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_fuhuo_time:setText("00,00,00")
end
function setData(a,b)
local c=g.mainData.superMapCopyMapData:getUserData()
local d=c.userSelfInfo
local e=g.databaseManager.clanContendCopyReader:getRowById(1)
local f=g.timeManager:getServerTime()
local h=d.LastDeadTime+e["reborn_CD"]-f
local i=e["free_life"]-d.FreeReviveNum
local j=c:getSelfBaseUserWarInfo()
local k=j.State
a.maskFun(k==g.superMapCopyConst.EGuildWarUserState.GWUS_DEAD)
a:setVisible(k==g.superMapCopyConst.EGuildWarUserState.GWUS_DEAD)
if h>0 then
a:addTime(h)
end
a.Image_di2:setVisible(i>0)
end
_B(_M,"addTime",5811,"_lessTimerChangeFunc",1051,"_lessTimerComplete",168,"removeTime",2120,"createTabEvent",533)
function userRevive(a)sendNotification(g.superMapCopyConst.CC_PUSH_USER_REVIVE_CHANGE)end
_B(_M,"createTabSound",1321,"setCurPhase",519) end)
_R("game/modules/superMapCopy/mapView/mapComponent/SuperMapSamllMapItem",function(...) module(...,_SU"BaseUI",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
SuperMapMapProxy=_RM"superMapCopy.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"createInstance",239,"dispose",1690)
function ctor(a)
super.ctor(a)
a.proxy=SuperMapMapProxy:ins()
a.iconPath={}
a.iconPath[g.superMapCopyConst.MAP_ACT_INFO.ENEMYATTACK_TYPE]={"clanContend_zhandou","clanContend_qianwang"}
a.iconPath[g.superMapCopyConst.MAP_ACT_INFO.REVIVING_TYPE]={"clanContend_qita","clanContend_zhushou"}
a.iconPath[g.superMapCopyConst.MAP_ACT_INFO.BATTLE_TYPE]={"clanContend_zhandou","clanContend_qianjin"}
a.iconPath[g.superMapCopyConst.MAP_ACT_INFO.MARCH_TYPE]={"clanContend_xingjunzhong","clanContend_qianjin"}
a.iconPath[g.superMapCopyConst.MAP_ACT_INFO.STATIONED_TYPE]={"clanContend_qita","clanContend_zhushou"}
a:initLayout()
a:initData()
a:addNoter()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_crossServerCopy_samll_map_cell1")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function addNoter(a)
regNotification(g.superMapCopyConst.CC_PUSH_USER_MARCH_SPEED_UP,a.marchSpeedUpHandler,a)
end
function removeNoter(a)
if hasNotification(g.superMapCopyConst.CC_PUSH_USER_MARCH_SPEED_UP,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_USER_MARCH_SPEED_UP,a)
end
end
function initData(a)
a.userdata=g.mainData.superMapCopyMapData:getUserData()
a.userSelfInfo=a.userdata.userSelfInfo
a.configData=g.databaseManager.clanContendCopyReader:getRowById(1)
end
_B(_M,"addTime",5813,"_lessTimerChangeFunc",3094,"_lessTimerComplete",168,"removeTime",2120,"isShow",2864)
function marchSpeedUpHandler(a)
if a.curType==g.superMapCopyConst.MAP_ACT_INFO.MARCH_TYPE then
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
a.builderData=g.mainData.superMapCopyMapData.builderData
local c=b.userInfo.BaseUserWarInfo.BaseMarch.TargetBuildId
local d=a.builderData:getItemTableByBuildId(c)
local e=d.coor
sendNotification(g.superMapCopyConst.CC_SET_LOCALIZATION,{coor=e})
else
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
a.Label_other_left:setText(lang("translate_3821"))
a.Label_other_right:setText(lang("translate_3822"))
end
a.ProgressBar_other:setPercent(a.curTime/a.totalTime*100)
a.clickFun=function()
local b=a.proxy:getMapStartPos()
sendNotification(g.superMapCopyConst.CC_SET_LOCALIZATION,{coor=b})
end
local d=ccc3(0x42,0xcd,0x46)
a.Label_other_left:setColor(d)
end
function resetUItype3(a)
a.Label_other_left:setText(lang("translate_3655"))
local b=g.databaseManager.clanContendCopyReader:getRowById(1)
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
sendNotification(g.superMapCopyConst.CC_SET_LOCALIZATION,{coor=b})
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
sendNotification(g.superMapCopyConst.CC_SET_LOCALIZATION,{coor=b})
end
local c=ccc3(0xff,0xf8,0xd0)
a.Label_other_left:setColor(c)
end
function resetUItype5(a)
a:removeTime()
a.Label_other_left:setText(lang("translate_3630"))
a.BaseMarch=a.userSelfInfo.BaseUserWarInfo.BaseMarch
local b=g.databaseManager.superMapCopyCityReader:getRowById(a.BaseMarch.CurrentBuildId)
a.Label_other_right:setText(b.city_name)
a.clickFun=function()
local b=a.proxy:getMapStartPos()
sendNotification(g.superMapCopyConst.CC_SET_LOCALIZATION,{coor=b})
end
local c=ccc3(0xff,0xf8,0xd0)
a.Label_other_left:setColor(c)
end
_B(_M,"createTabEvent",2755,"createTabSound",1959) end)
_R("game/modules/superMapCopy/mapView/mapComponent/SuperMapTileColorCpt",function(...) module(...,_SU"BaseUI",_PS)
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
ArcDto=_RM"superMapCopy.mapView.mapDto.tileGraph.ArcDto"
MGraphDto=_RM"superMapCopy.mapView.mapDto.tileGraph.MGraphDto"
SuperMapUtil=_RM"superMapCopy.mapView.mapUtil.SuperMapUtil"
_B(_M,"ctor",2671)
function initData(a,b)
a.guildsData=g.mainData.superMapCopyMapData.guildsData
a.builderData=g.mainData.superMapCopyMapData.builderData
a.color_graphs={}
a.smTiledMapIns=b.smTiledMapIns
a.hexTiledMapIns=b.hexTiledMapIns
a:initGuildGraphs()
end
_B(_M,"initGuildBuildIds",4742,"initGuildGraphs",6153,"produceGraphs",7452)
function createArc(a,b,c,d,e)
local f=a:checkAdj(b,c)
local h=nil
if f==g.superMapCopyConst.MGRAPH_WEIGHT.NORMAL then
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
local d=g.databaseManager.superMapCopyCityReader:getRowById(b)
if b==c then
return g.superMapCopyConst.MGRAPH_WEIGHT.NORMAL
end
for e,f in ipairs(d.city_connect)do
if f==c then
return g.superMapCopyConst.MGRAPH_WEIGHT.NORMAL
end
end
return g.superMapCopyConst.MGRAPH_WEIGHT.NO_WAY
end
function _getPath(a,b,c,d)
local e=a.smTiledMapIns:getItemByCityBuildId(b)[1]
local f=e:getMapCoorDto()
local h=a.smTiledMapIns:getItemByCityBuildId(c)[1]
local i=h:getMapCoorDto()
if b==c then
if h:isBigItem()then
local j=h:getTileObjectDto()
local k=j:getSubMapCoorDto()
local l={}
for m,n in ipairs(k)do
table.insert(l,n.coor)
end
return l
end
return{f.coor}
end
local o=g.tiledUtil:createRadiumRect(f.coor,i.coor,6,2)
local p,q=a.smTiledMapIns:getPath(f.coor,i.coor,o,d)
return p
end
_B(_M,"addVexByCityBuildId",8190,"removeVexByCityBuildId",7897,"getPathByCityBuildId",7636,"addResCache",830,"removeResCache",832)
function addNoter(a)
regNotification(g.superMapCopyConst.CC_PUSH_BUILD_GUILD_CHANGE,a.onPushBuildChange,a)
end
function removeNoter(a)
if hasNotification(g.superMapCopyConst.CC_PUSH_BUILD_GUILD_CHANGE,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_BUILD_GUILD_CHANGE,a)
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
if j.adj~=g.superMapCopyConst.MGRAPH_WEIGHT.NO_WAY then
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
_R("game/modules/superMapCopy/mapView/mapData/SuperMapCopyData",function(...) module(...,_SC"BindableData",_PS)
LegionCrossServerConst=_RC"LegionCrossServerConst"
_B(_M,"ctor",950)
function toString(a)return"SuperMapCopyData"end
function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_223}end
_B(_M,"isFunctionOpen",267)
function isOpen(a,b)
local c=g.timeManager:getServerTime()
a.clanConfig=g.databaseManager.clanContendCopyReader:getRowById(1)
if not g.mainData.legionCrossServerData:getGuildID()then
return false
end
local d=g.timeUtil:getSecondByString2(a.clanConfig.open_time)
if c<d then
if b then
g.alertSuspend:showAlert(lang("translate_3823"))
end
return false
end
local e=g.timeUtil:getToday0AmTimeStamp(c)
local f=tonumber(os.date("%w",c))
if f==1 and c>=e and c<e+3600 then
if b then
g.alertSuspend:showAlert(lang("translate_3819"))
end
return false
end
return true
end
function methodName(a)return g.netConst.CS_CROSSGUILDWAR_COPY_GETINFO end
_B(_M,"methodArgs",2)
function parseData(a,b)
if type(b)~="table"then return end
a:push2FixedTimeRefreshData()
a.canChallenge=b.canChallenge
a.canReceive=b.canReceiveCityId
a.receivedCityId=b.receivedCityId or{}
a.energy=b.energy
a.power=b.Power
a.deadNum=b.deadNum or 0
a.Uid=b.Uid
sendNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_LEGION_COPY_RED,{key=LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_COPY_ID,
isShow=a:isShowRed()})
end
function setPower(a,b)a.power=b end
function getPower(a)return a.power end
function setEnergy(a,b)a.energy=b end
function getEnergy(a)return a.energy end
function getUid(a)return a.Uid end
function setDeadNum(a,b)
a.deadNum=a.deadNum+1
if a.deadNum>a.clanConfig.free_life then
a.canChallenge=false
end
end
function getDeadNum(a)return a.deadNum end
function setCanChallenge(a,b)a.canChallenge=b end
function getCanChallenge(a)return a.canChallenge end
function setCanReceive(a,b)a.canReceive=b end
function getCanReceive(a)return a.canReceive end
function getReceivedCityId(a)return a.receivedCityId end
function setReceivedCityId(a,b)a.receivedCityId[tostring(b)]=1 end
function fixedTimeRefreshData(a)
local b=a.clanConfig.initial_energy
a.energy=a.energy+a.clanConfig.everyday_energy
if a.energy>=b then
a.energy=b
end
if a.deadNum>=a.clanConfig.everyday_free then
a.deadNum=a.deadNum-a.clanConfig.everyday_free
end
if not a:isOpen()then
sendNotification(g.superMapCopyConst.CC_PUSH_MEMBER_LEAVE_GUILD)
end
sendNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_LEGION_COPY_RED,{key=LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_COPY_ID,
isShow=a:isShowRed()})
end
function isShowRed(a)
if a.canReceive or a.canChallenge then
return true
end
return false
end end)
_R("game/modules/superMapCopy/mapView/mapData/SuperMapGuildsData",function(...) module(...,seeall("lib.Class"),_PS)
BaseGuildInfoDto=_RM"superMapCopy.mapView.mapDto.base.BaseGuildInfoDto"
SuperMapUtil=_RM"superMapCopy.mapView.mapUtil.SuperMapUtil"
_B(_M,"ctor",1511,"toString",22,"regPush",2,"parseData",6447,"getAllGuildInfoDtos",83,"getGuildInfoById",759,"removeGuildInfoById",3623)
function getTileColorByGuildId(a,b)
local c=g.mainData.superMapCopyMapData.userData
if b==c.userSelfInfo.BaseUserInfo.GuildId then
return"self"
end
for d,e in ipairs(a.guildIds)do
if e==b then
return d
end
end
end end)
_R("game/modules/superMapCopy/mapView/mapData/SuperMapItemsData",function(...) module(...,seeall("lib.Class"),_PS)
SuperMapUtil=_RM"superMapCopy.mapView.mapUtil.SuperMapUtil"
MapObjectsDto=_RU"tiledMap.mapDto.MapObjectsDto"
TileObjectDto=_RM"superMapCopy.mapView.mapDto.base.TileObjectDto"
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
BuildInfoDto=_RM"superMapCopy.mapView.mapDto.BuildInfoDto"
DoBattleBeginArmyDto=_RM"superMapCopy.mapView.mapDto.fight.DoBattleBeginArmyDto"
UserBattleLogDto=_RM"superMapCopy.mapView.mapDto.fight.UserBattleLogDto"
LegionCrossServerConst=_RC"LegionCrossServerConst"
_B(_M,"ctor",2296,"toString",23)
function regPush(a)
g.network:regPushCallback(g.netConst.SC_CC_BUILD_LIST_CHANGE_COPY,function(b)a:onPushBuildListChange(b)end)
g.network:regPushCallback(g.netConst.SC_CC_DOBATTLE_BEGIN_COPY,function(b)a:onPushDoBattleBegin(b)end)
g.network:regPushCallback(g.netConst.SC_CC_DOBATTLE_END_COPY,function(b)a:onPushDoBattleEnd(b)end)
end
function unRegPush(a)
g.network:removePushCallback(g.netConst.SC_CC_BUILD_LIST_CHANGE_COPY)
g.network:removePushCallback(g.netConst.SC_CC_DOBATTLE_BEGIN_COPY)
g.network:removePushCallback(g.netConst.SC_CC_DOBATTLE_END_COPY)
end
_B(_M,"parseData",7154,"getMapObjectsDto",92,"getAllItems",58,"getItemTableByCoor",2499,"getItemTableByCoorId",753,"getItemTableByBuildId",3106,"removeItemTableByCoor",5180,"setItemTableByCoor",2883,"getCityBuildIDsByGuildId",4657)
function getCityHomeInfoByGuildId(a,b)
for c,d in pairs(a._itemsData)do
if d:isHomeBuild()then
return d
end
end
end
function onPushBuildListChange(a,b)
local c=a:getItemTableByBuildId(b.BuildId)
local d=c
if b.MonsterInfo then
c.MonsterInfo=b.MonsterInfo
sendNotification(g.superMapCopyConst.CC_PUSH_BUILD_MONSTER_CHANGE,b)
end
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
sendNotification(g.superMapCopyConst.CC_PUSH_BUILD_GUILD_CHANGE,{e})
end
if b.BuildHP<=0 and c.cityDb.end_level then
g.mainData.superMapCopyData:setCanChallenge(false)
end
sendNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_LEGION_COPY_RED,{key=LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_COPY_ID,
isShow=g.mainData.superMapCopyData:isShowRed()})
if c.BuildHP~=b.BuildHP then
c.BuildHP=b.BuildHP
sendNotification(g.superMapCopyConst.CC_PUSH_BUILD_HP_CHANGE,b)
end
if b.BuildHP<=0 and not g.mainData.superMapCopyData:getReceivedCityId()[tostring(b.BuildId)]then
g.mainData.superMapCopyData:setCanReceive(true)
sendNotification(g.superMapCopyConst.CC_PUSH_BUILD_RECERVE_REWARD)
end
end
function onPushDoBattleBegin(a,b)
local c=a:getItemTableByBuildId(b.BuildId)
local d=DoBattleBeginArmyDto:new(b.BattleArmy)
c:insertDoBattle(d)
sendNotification(g.superMapCopyConst.CC_PUSH_BUILD_BATTLE_BEGIN,b.BattleArmy)
end
function onPushDoBattleEnd(a,b)
local c=UserBattleLogDto:new(b)
local d=a:getItemTableByBuildId(b.BuildId)
d:removeDoBattle(b.BattleTime)
if b.AtkUid==g.mainData.superMapCopyData:getUid()and b.IsAtkWin==0 then
g.mainData.superMapCopyData:setDeadNum()
sendNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_LEGION_COPY_RED,{key=LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_COPY_ID,
isShow=g.mainData.superMapCopyData:isShowRed()})
end
sendNotification(g.superMapCopyConst.CC_PUSH_BUILD_BATTLE_END,{dto=c})
end
_B(_M,"dispose",1003) end)
_R("game/modules/superMapCopy/mapView/mapData/SuperMapMapData",function(...) module(...,_SC"BindableData",_PS)
SuperMapUsersData=_RM"superMapCopy.mapView.mapData.SuperMapUsersData"
SuperMapItemsData=_RM"superMapCopy.mapView.mapData.SuperMapItemsData"
SuperMapGuildsData=_RM"superMapCopy.mapView.mapData.SuperMapGuildsData"
BaseGuildInfoDto=_RM"superMapCopy.mapView.mapDto.base.BaseGuildInfoDto"
_B(_M,"ctor",1619,"toString",24,"getOpenSwitchEnums",688,"isFunctionOpen",8)
function methodName(a)return g.netConst.CS_CC_USER_ENTER_COPY end
_B(_M,"methodArgs",2)
function regPush(a)
g.network:regPushCallback(g.netConst.SC_CC_USER_ALLDATA_COPY,function(b)a:onPushAllData(b)end)
end
function unRegPush(a)g.network:removePushCallback(g.netConst.SC_CC_USER_ALLDATA_COPY)end
_B(_M,"setLoginRet",581)
function onPushAllData(a,b)
a:parseData(b,a.loginRet)
sendNotification(g.superMapCopyConst.CC_NOTI_PUSH_ALLDATA)
end
function parseData(a,b,c)
a:push2FixedTimeRefreshData()
if type(b)~="table"or not b.BattleField then
return
end
local d=b
a.BattleField=d.BattleField
local e,f,g=d.SelfUserInfo,d.UserList,d.BuildList
local h=d.JoinGuildInfo or{}
a:_parseUserData(e,f or{}or{},nil)
a:_parseBuilderData(g or{})
a:_parseGuildInfo(h)
end
_B(_M,"_parseUserData",5086,"_parseBuilderData",4130,"_parseGuildInfo",1833,"getItemsData",77,"getUserData",97,"dispose",1003)
function fixedTimeRefreshData(a)
local b=a.userData:getUserData(a.userData.userSelfInfo.BaseUserInfo.Uid)
local c=g.mainData.superMapCopyData:getEnergy()
b.BaseUserWarInfo.Energy=c
a.userData.userSelfInfo.BaseUserWarInfo.Energy=c
a.userData.userSelfInfo.FreeReviveNum=g.mainData.superMapCopyData:getDeadNum()
sendNotification(g.superMapCopyConst.CC_PUSH_REFRESH_USER_INFO_CHANGE)
end end)
_R("game/modules/superMapCopy/mapView/mapData/SuperMapUsersData",function(...) module(...,seeall("lib.Class"),_PS)
BaseUserInfoDto=_RM"superMapCopy.mapView.mapDto.base.BaseUserInfoDto"
BaseUserWarInfoDto=_RM"superMapCopy.mapView.mapDto.base.BaseUserWarInfoDto"
UserOtherInfoDto=_RM"superMapCopy.mapView.mapDto.base.UserOtherInfoDto"
UserSelfInfoDto=_RM"superMapCopy.mapView.mapDto.base.UserSelfInfoDto"
_B(_M,"ctor",2296,"toString",25)
function regPush(a)
g.network:regPushCallback(g.netConst.SC_CC_USER_ENTER_MAP_COPY,function(b)a:onPushEnterMap(b)end)
g.network:regPushCallback(g.netConst.SC_CC_USER_CHANGE_POS_COPY,function(b)a:onPushChangePos(b)end)
g.network:regPushCallback(g.netConst.SC_CC_USER_STATE_CHANGE_COPY,function(b)a:onPushStateChange(b)end)
g.network:regPushCallback(g.netConst.SC_CC_USER_REVIVE_COPY,function(b)a:onPushRevive(b)end)
g.network:regPushCallback(g.netConst.SC_CC_USER_MARCH_COPY,function(b)a:onPushMarch(b)end)
g.network:regPushCallback(g.netConst.SC_CC_USER_ENERGY_CHANGE_COPY,function(b)a:onPushEnergyChange(b)end)
g.network:regPushCallback(g.netConst.SC_CC_USER_POINTS_CHANGE_COPY,function(b)a:onPushPointChange(b)end)
g.network:regPushCallback(g.netConst.SC_CC_USER_POWER_CHANGE_COPY,function(b)a:onPushPowerChange(b)end)
g.network:regPushCallback(g.netConst.SC_CC_BATTLE_RESULT_COPY,function(b)a:onPushBattleResult(b)end)
end
function unRegPush(a)
g.network:removePushCallback(g.netConst.SC_CC_USER_ENTER_MAP_COPY)
g.network:removePushCallback(g.netConst.SC_CC_USER_CHANGE_POS_COPY)
g.network:removePushCallback(g.netConst.SC_CC_USER_STATE_CHANGE_COPY)
g.network:removePushCallback(g.netConst.SC_CC_USER_REVIVE_COPY)
g.network:removePushCallback(g.netConst.SC_CC_USER_MARCH_COPY)
g.network:removePushCallback(g.netConst.SC_CC_USER_ENERGY_CHANGE_COPY)
g.network:removePushCallback(g.netConst.SC_CC_USER_POINTS_CHANGE_COPY)
g.network:removePushCallback(g.netConst.SC_CC_USER_POWER_CHANGE_COPY)
g.network:removePushCallback(g.netConst.SC_CC_BATTLE_RESULT_COPY)
end
_B(_M,"parseData",2768)
function initAllUserData(a,b)
a._allUserList={}
a._allUserDict={}
for c,d in ipairs(b)do
local e=UserOtherInfoDto:new(d)
table.insert(a._allUserList,e)
a._allUserDict[d.UserInfo.Uid]=e
end
end
_B(_M,"inserUserData",5619,"removeUserData",3954,"getUserData",752,"getAllUserListData",40)
function initSelfUserData(a,b,c)
local d={}
d.Uid=b.Uid
d.RoleName=g.mainData.userdata.uname
d.ServerId=g.mainData.userdata.server_id
d.Power=b.Power
d.GuildId=g.mainData.legionCrossServerData:getGuildID()
d.DressId=g.mainData.userdata.dress_id
d.TitleId=g.mainData.playerTitleData:getMyTitle()
d.AvatarId=g.mainData.userdata.avatar_id or 0
d.Quailty=g.mainData.herosData:getMajorHeroInfo():getQuality()
d.Utid=g.mainData.userdata.utid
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
local k=i.State==g.superMapCopyConst.EGuildWarUserState.GWUS_DEF_ATK
local l=j.GuildId==c
local m=i.BaseMarch.CurrentBuildId==b
local n=i.State==g.superMapCopyConst.EGuildWarUserState.GWUS_MARCH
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
local j=h.State==g.superMapCopyConst.EGuildWarUserState.GWUS_DEF_ATK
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
local j=h.State==g.superMapCopyConst.EGuildWarUserState.GWUS_DEF_ATK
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
if d.BaseUserWarInfo.State==g.superMapCopyConst.EGuildWarUserState.GWUS_MARCH then
b[c]=d
end
end
return b
end
function onPushEnterMap(a,b)
a:inserUserData(b)
sendNotification(g.superMapCopyConst.CC_PUSH_ENTER_MAP,b.UserInfo.Uid)
end
function onPushChangePos(a,b)
local c=a:getUserData(b.Uid)
if not c then
return
end
c.BaseUserWarInfo.BaseMarch.CurrentBuildId=b.CurrentBuildId
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId=b.CurrentBuildId
end
sendNotification(g.superMapCopyConst.CC_PUSH_USER_POS_CHANGE)
sendNotification(g.superMapCopyConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_CHANGE_POS})
end
function onPushStateChange(a,b)
local c=a:getUserData(b.Uid)
if not c then
return
end
local d=c.BaseUserWarInfo.State
local e=b.State
c.BaseUserWarInfo.State=b.State
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserWarInfo.State=b.State
end
if e==g.superMapCopyConst.EGuildWarUserState.GWUS_DEAD then
a.userSelfInfo.LastDeadTime=g.timeManager:getServerTime()
end
sendNotification(g.superMapCopyConst.CC_PUSH_USER_STATE_CHANGE,{uid=b.Uid,oldSt=d,newSt=e})
sendNotification(g.superMapCopyConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_STATE_CHANGE})
end
function onPushRevive(a,b)
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.DeadNum=b.DeadNum
a.userSelfInfo.FreeReviveNum=b.FreeReviveNum
sendNotification(g.superMapCopyConst.CC_PUSH_USER_REVIVE_CHANGE)
sendNotification(g.superMapCopyConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_REVIVE})
end
end
function onPushMarch(a,b)
local c=a:getUserData(b.Uid)
if not c then
return
end
c.BaseUserWarInfo:updateMarchDto(b.MarchData)
local d=c.BaseUserInfo.GuildId
local e=c.BaseUserWarInfo.BaseMarch
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserWarInfo:updateMarchDto(b.MarchData)
if a.userSelfInfo.BaseUserWarInfo.State==g.superMapCopyConst.EGuildWarUserState.GWUS_MARCH then
a.userSelfInfo.BaseUserWarInfo.BaseMarch.MarchTime=g.timeManager:getServerTime()
c.BaseUserWarInfo.BaseMarch.MarchTime=g.timeManager:getServerTime()
end
end
sendNotification(g.superMapCopyConst.CC_PUSH_MARCH_CHANGE,{uid=b.Uid,marchDto=e,guildId=d})
sendNotification(g.superMapCopyConst.CC_PUSH_USER_INFO_CHANGE,
{type=g.netConst.SC_CC_USER_MARCH,uid=b.Uid,marchDto=e})
end
function onPushEnergyChange(a,b)
local c=a:getUserData(b.Uid)
if not c then
return
end
c.BaseUserWarInfo.Energy=b.Energy
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserWarInfo.Energy=b.Energy
g.mainData.superMapCopyData:setEnergy(b.Energy)
end
sendNotification(g.superMapCopyConst.CC_PUSH_USER_ENERGY_CHANGE)
sendNotification(g.superMapCopyConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_ENERGY_CHANGE})
end
function onPushPointChange(a,b)
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.Points=b.Points
sendNotification(g.superMapCopyConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_POINTS_CHANGE})
end
end
function onPushPowerChange(a,b)
local c=a:getUserData(b.Uid)
if not c then
return
end
c.BaseUserInfo.Power=tonumber(b.Power)
if b.Uid==a.userSelfInfo.BaseUserInfo.Uid then
a.userSelfInfo.BaseUserInfo.Power=tonumber(b.Power)
g.mainData.superMapCopyData:setPower(b.Power)
end
sendNotification(g.superMapCopyConst.CC_PUSH_USER_POWER_CHANGE)
sendNotification(g.superMapCopyConst.CC_PUSH_USER_INFO_CHANGE,{type=g.netConst.SC_CC_USER_POWER_CHANGE})
end
function onPushBattleResult(a,b)
a.BattleResult=b
sendNotification(g.superMapCopyConst.CC_PUSH_BATTLE_RESULT,b)
end
_B(_M,"dispose",1003) end)
_R("game/modules/superMapCopy/mapView/mapDto/BuildInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
DoBattleBeginArmyDto=_RM"superMapCopy.mapView.mapDto.fight.DoBattleBeginArmyDto"
_B(_M,"ctor",1510,"getClassType",18)
function initData(a,b)
a.data=b
a.MonsterInfo=b.MonsterInfo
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
a.monsterList=a:_getAllMonsterInfo()or{}
end
function setMonsterPower(a,b,c)a.MonsterInfo[tostring(b)].Power=c end
function getMonsterPower(a,b)return a.MonsterInfo[tostring(b)].Power end
function getMonsterEnergy(a,b)return a.MonsterInfo[tostring(b)].energy end
function getMonsterDead(a)
for b,c in pairs(a.MonsterInfo)do
if not c.isDead then
return false
end
end
return true
end
function getMonsterInfo(a)
local b={}
for c,d in ipairs(a:getCityDb().monster_team_id)do
if a.MonsterInfo[tostring(c)]and not a.MonsterInfo[tostring(c)].isDead then
table.insert(b,{id=c,monster=g.databaseManager.teamReader:getRowById(d).monsters[1][1]})
end
end
return b
end
function _getAllMonsterInfo(a)
local b={}
for c,d in ipairs(a:getCityDb().monster_team_id)do
if a.MonsterInfo[tostring(c)]then
b[#b+1]=g.databaseManager.teamReader:getRowById(d).monsters[1][1]
end
end
return b
end
_B(_M,"insertDoBattle",1257,"getDoBattleIndex",3103,"removeDoBattle",2680,"getDoBattle",750,"getBuildFightQuene",39,"isBuildFighting",1224,"checkUserIsFight",4399)
function isHomeBuild(a)
local b=g.databaseManager.superMapCopyBuilderReader:getRowById(a.BuildTId)
if b.build_type==g.superMapCopyConst.CC_ITEM_TYPE.base_camp then
return true
end
return false
end
_B(_M,"isOccupied",249)
function getDb(a)
a.buildDb=a.buildDb or g.databaseManager.superMapCopyBuilderReader:getRowById(a.BuildTId)
return a.buildDb
end
function getCityDb(a)
a.cityDb=a.cityDb or g.databaseManager.superMapCopyCityReader:getRowById(a.BuildId)
return a.cityDb
end
_B(_M,"isSelfBuild",2,"dispose",2933) end)
_R("game/modules/superMapCopy/mapView/mapDto/base/BaseGuildInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",1510,"getClassType",14,"initData",709)
function updateData(a,b)
a.GuildId=b.GuildId
a.GuildName=b.GuildName
a.ServerId=tonumber(b.ServerId)or 0
end
_B(_M,"dispose",224) end)
_R("game/modules/superMapCopy/mapView/mapDto/base/BaseMarchDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",1510,"getClassType",15,"initData",709)
function updateData(a,b)
a.CurrentBuildId=b.CurrentBuildId
a.TargetBuildId=b.TargetBuildId
a.MarchStartTime=b.MarchStartTime
a.MarchEndTime=b.MarchEndTime
a.MarchTime=0
a.MarchNeedSec=b.MarchNeedSec
a.NeedGold=b.NeedGold
end
_B(_M,"getMarchResidue",3217)
function isMarchCD(a)
local b=g.databaseManager.clanContendCopyReader:getRowById(1)
local c=g.timeManager:getServerTime()
local d=a.MarchTime+b.walk_CD
return c<d
end
function isLimitMarch(a)
local b=g.databaseManager.clanContendCopyReader:getRowById(1)
local c=g.timeManager:getServerTime()
local d=a.MarchNeedSec-(c-a.MarchStartTime)
return d<=b.minTime_walk
end
_B(_M,"dispose",224) end)
_R("game/modules/superMapCopy/mapView/mapDto/base/BaseUserInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",1510,"getClassType",16,"initData",709)
function updateData(a,b)
a.Uid=b.Uid
a.RoleName=b.RoleName
a.ServerId=b.ServerId
a.Power=tonumber(b.Power)
a.GuildId=b.GuildId
a.UtID=b.Utid
a.DressID=b.DressId
a.TitleID=b.TitleId
a.AvatarID=b.AvatarId
a.Quality=b.Quailty
a.Level=b.Level
a.Vip=b.Vip
a.Pid=b.Pid
end
_B(_M,"dispose",224) end)
_R("game/modules/superMapCopy/mapView/mapDto/base/BaseUserWarInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
BaseMarchDto=_RM"superMapCopy.mapView.mapDto.base.BaseMarchDto"
_B(_M,"ctor",1510,"getClassType",17,"initData",709,"updateData",2979,"updateMarchDto",3398)
function isTouchEnable(a,b)
local c,d,e
c=a.State~=g.superMapCopyConst.EGuildWarUserState.GWUS_WATCH
d=a.State~=g.superMapCopyConst.EGuildWarUserState.GWUS_DEAD
e=a.State~=g.superMapCopyConst.EGuildWarUserState.GWUS_GAME_OVER
if not c then
return false,lang("translate_3666")
end
if not d and b then
return false,lang("translate_3824")
end
if not e then
return false,lang("translate_3668")
end
return true
end
function isGameOver(a)
if a.State==g.superMapCopyConst.EGuildWarUserState.GWUS_GAME_OVER then
return true
end
end
_B(_M,"dispose",2932) end)
_R("game/modules/superMapCopy/mapView/mapDto/base/TileObjectDto",function(...) module(...,_SU"tiledMap.mapDto.TileObjectDto",_PS)
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
_B(_M,"ctor",2798)
function getClassType(a)return"TileObjectDto"end
_B(_M,"initData",3014,"setId1",2466)
function getCityBuildId(a)return a.citybuildID end
_B(_M,"getId1",537,"getPlaceItemId",537)
function getConfigCoor(a)return a.mapCoorDto.coor end
function getConfigCoorId(a)return a.mapCoorDto.coorId end
function canInterface(a)
local b=a:getBuildDb()
for c,d in pairs(a.objectIds)do
if(b.build_type~=g.superMapCopyConst.CC_ITEM_TYPE.barrier and b.build_type~=g.superMapCopyConst.CC_ITEM_TYPE.barrier_tile)then return true end
end
return false
end
function isServerObject(a)
local b=a:getBuildDb()
for c,d in pairs(a.objectIds)do
if(b.build_type==g.superMapCopyConst.CC_ITEM_TYPE.base_camp)then return true end
end
return false
end
function getBuildDb(a)
if not a:getId1()then
local b=1
end
a.buildDb=a.buildDb or g.databaseManager.superMapCopyBuilderReader:getRowById(a:getId1())
return a.buildDb
end
function isBigItemConfig(a)
local b=a:getBuildDb()
if(b.specialBuild_type==g.superMapCopyConst.CC_ITEM_SPE_TYPE.big_item)then return true end
end
function isHomeBuild(a)
local b=a:getBuildDb()
if b.build_type==g.superMapBrawlConst.CC_ITEM_TYPE.base_camp then
return true
end
return false
end
function getSubMapCoorDto(a)
a.subCoorDto={}
if a:isBigItemConfig()then
local b=a:getBuildDb()
local c=b.sub_coors
for d,e in ipairs(c)do
local f=MapCoorDto:new(ccp(e[1],e[2]))
table.insert(a.subCoorDto,f)
end
return a.subCoorDto
end
return nil
end
_B(_M,"checkInclude",4951)
function getAllIds(a)return a.objectIds end
function getNumOfIds(a)local b=table.nums(a.objectIds)return b end end)
_R("game/modules/superMapCopy/mapView/mapDto/base/UserOtherInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
BaseUserWarInfoDto=_RM"superMapCopy.mapView.mapDto.base.BaseUserWarInfoDto"
BaseUserInfoDto=_RM"superMapCopy.mapView.mapDto.base.BaseUserInfoDto"
_B(_M,"ctor",1510,"getClassType",30,"initData",709,"updateData",5461,"dispose",4759) end)
_R("game/modules/superMapCopy/mapView/mapDto/base/UserSelfInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
BaseUserWarInfoDto=_RM"superMapCopy.mapView.mapDto.base.BaseUserWarInfoDto"
BaseUserInfoDto=_RM"superMapCopy.mapView.mapDto.base.BaseUserInfoDto"
_B(_M,"ctor",1510,"getClassType",31,"initData",709,"updateData",6546,"dispose",4759) end)
_A("game/modules/superMapCopy/mapView/mapDto/fight/DoBattleBeginArmyDto","game/modules/superMap/mapView/mapDto/fight/DoBattleBeginArmyDto")
_A("game/modules/superMapCopy/mapView/mapDto/fight/UserBattleLogDto","game/modules/fodderBattle/mapView/mapDto/fight/UserBattleLogDto")
_A("game/modules/superMapCopy/mapView/mapDto/tileGraph/ArcDto","game/modules/superMap/mapView/mapDto/tileGraph/ArcDto")
_A("game/modules/superMapCopy/mapView/mapDto/tileGraph/MGraphDto","game/modules/superMap/mapView/mapDto/tileGraph/MGraphDto")
_R("game/modules/superMapCopy/mapView/mapItems/SuperMapBarrierItem",function(...) module(...,_SM"superMapCopy.mapView.mapItems.SuperMapBaseItem",_PS)
function ctor(a,b)
super.ctor(a,b)
a._itemDataTable={}
a.zOrderLv=g.superMapCopyConst.ITEM_ZORDR_LV.barrier
end
_B(_M,"canWalk",2843,"isBarrierItem",545,"getTypeFlag",19) end)
_R("game/modules/superMapCopy/mapView/mapItems/SuperMapBaseItem",function(...) module(...,_SU"tiledMap.mapItems.BaseMapItem",_PS)
SuperMapMapProxy=_RM"superMapCopy.mapView.mapProxy.SuperMapMapProxy"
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
a.buildDb=g.databaseManager.superMapCopyBuilderReader:getRowById(a:getItemId())
end
end
_B(_M,"getItemData",57,"getTileObjectDto",74,"isBigItem",657,"isItemValid",2969,"updateValid",8)
function _getDb(a)
local b=a.buildDb or g.databaseManager.superMapCopyBuilderReader:getRowById(a:getItemId())
return b
end
_B(_M,"getItemId",5744,"getCityBuildID",5743,"_playAudio",2741,"resetInstance",6144,"_setInsOffset",7249,"getInsOffset",2731,"_setInsScale",3704,"_loadSpine",36,"getItemParticularZOrder",260,"canWalk",6,"canInterface",263,"_beforeInterface",8,"onInterface",36,"sinkTileOnCoor",5466,"getTypeFlag",20,"dispose",3209) end)
_R("game/modules/superMapCopy/mapView/mapItems/SuperMapBuilderItem",function(...) module(...,_SM"superMapCopy.mapView.mapItems.SuperMapBaseItem",_PS)
SuperMapBuilderEffectCpt=_RM"superMapCopy.mapView.mapComponent.SuperMapBuilderEffectCpt"
function ctor(a,b)super.ctor(a,b)a.zOrderLv=g.superMapCopyConst.ITEM_ZORDR_LV.builder end
_B(_M,"canInterface",8)
function canWalk(a,b,c)
local d=a:_getDb()
if b then
local e=g.mainData.superMapCopyMapData.userData
local f=e.userSelfInfo.BaseUserInfo.GuildId
c=f
end
if a:getCityBuildID()==100301 then
end
if(d.auto_pass==1)and a:isSameGuild(c)then
return true
else
return false
end
end
_B(_M,"isSameGuild",1846)
function isSelfGuild(a)
local b=g.mainData.superMapCopyMapData.userData
local c=b.userSelfInfo.BaseUserInfo.GuildId
return a:isSameGuild(c)
end
_B(_M,"isBarrierItem",1486,"getTypeFlag",21)
function onInterface(a,b,c)
local d=a:_beforeInterface()
if(not d)then
return
end
g.moduleManager.open(g.panelNameConst.superMapCopyClickBuildingPanel,{itemData=a._itemDataTable,tileObjectDto=a._tileObjectDto,isConnect=c})
end
_B(_M,"dispose",224) end)
_R("game/modules/superMapCopy/mapView/mapItems/factory/SuperMapItemFactory",function(...) module(...,seeall("lib.Class"),_PS)
SuperMapBarrierItem=_RM"superMapCopy.mapView.mapItems.SuperMapBarrierItem"
SuperMapBuilderItem=_RM"superMapCopy.mapView.mapItems.SuperMapBuilderItem"
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a._itemTypes={
[g.superMapCopyConst.CC_ITEM_TYPE.barrier]=SuperMapBarrierItem,
[g.superMapCopyConst.CC_ITEM_TYPE.normal_buider]=SuperMapBuilderItem,
[g.superMapCopyConst.CC_ITEM_TYPE.base_camp]=SuperMapBuilderItem,
}
end
_B(_M,"cloneItem",3425,"createItem",5473,"getObjIns",4675)
function getTmxObjectType(a,b)
local c=g.databaseManager.superMapCopyBuilderReader:getRowById(b).build_type
if(not c)then
Logger.showFatal(string.format("id为 %s 的cell没有找到对应的 cell_type",b))
return
end
return c
end end)
_R("game/modules/superMapCopy/mapView/mapProxy/SuperMapMapProxy",function(...) module(...,_SC"BaseProxy",_PS)
LegionCrossServerConst=_RC"LegionCrossServerConst"
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.network=g.network
a.isAutoBattle=false
a.configReader=g.databaseManager.clanContendCopyReader:getRowById(1)
end
function toString()return"SuperMapCopyMapProxy"end
function essentialData(a)
return{g.mainData.superMapCopyData,g.mainData.legionCrossServerData}
end
function sendEnterMap(a,b,c)
a.network:sendMsg(
g.netConst.CS_CC_USER_ENTER_COPY,
function(c,d)
if c.err==0 then
b(c)
else
a:dealRespErrCode(c.err)
end
end,
{})
end
function setMapIns(a,b)a._mapIns=b a._curMapData=g.mainData.superMapCopyMapData end
function getGuildBattleLog(a,b,c)
local d=function(c,d)
a.GuildUserList=c["GuildUserList"]
b(c,d)
end
g.network:sendMsg("crossGuildCopy.getGuildBattleLog",d,{})
end
function getBattleLogUserDataByUid(a,b)
for c,d in ipairs(a.GuildUserList)do
if d.Uid==b then
return d
end
end
end
_B(_M,"mergeTable",5228)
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
a.network:sendMsg(g.netConst.CS_CC_USER_REGISTER_COPY,c)
end
function sendLeaveMap(a,b)
a.network:sendMsg(
g.netConst.CS_CC_USER_LEAVE_COPY,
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
g.netConst.CS_CC_MARCH_COPY,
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
g.netConst.CS_CC_MARCH_SPEEDUP_COPY,
function(c,d)
if c.err==0 then
if b then
b(c)
sendNotification(g.superMapCopyConst.CC_PUSH_USER_MARCH_SPEED_UP)
end
else
a:dealRespErrCode(c.err)
end
end
)
end
function sendReborn(a,b)
a.network:sendMsg(
g.netConst.CS_CC_REBORN_COPY,
function(c,d)
if c.err==0 and b then
b()
else
a:dealRespErrCode(c.err)
end
end
)
end
function sendChallenge(a,b,c,d)
a.network:sendMsg(
g.netConst.CS_CC_CHALLENGE_COPY,
function(b,e)
if b.err==0 then
if d then
d()
end
if a.isAutoBattle and c==0 then
a:setAutoCombat(true)
else
a:setAutoCombat(false)
end
else
if a.isAutoBattle then
a:setAutoCombat(false)
end
a:dealRespErrCode(b.err)
end
end,
{b,c})
end
function sendRevive(a,b)
a.network:sendMsg(
g.netConst.CS_CC_REVIVE_COPY,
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
g.netConst.CS_CC_GET_MARCH_TIME_COPY,
function(b,d)
if b.err==0 and c then
c(b.ret)
else
a:dealRespErrCode(b.err)
end
end,
{b})
end
function dealRespErrCode(a,b)
local c=""
if b==g.superMapCopyConst.CC_ERR_CODE.ErrGuildWarSelfInBattle then
c=lang("translate_3635")
elseif b==g.superMapCopyConst.CC_ERR_CODE.ErrGuildWarTargetInBattle then
c=lang("translate_3636")
elseif b==g.superMapCopyConst.CC_ERR_CODE.ErrGuildWarInProtectTime then
c=lang("translate_3637")
elseif b==g.superMapCopyConst.CC_ERR_CODE.ErrGuildWarCanNotFindPath then
c=lang("translate_3638")
elseif b==g.superMapCopyConst.CC_ERR_CODE.ErrGuildWarSameGuild then
c=lang("translate_3639")
elseif b==g.superMapCopyConst.CC_ERR_CODE.ErrGuildWarCanPVP then
c=lang("translate_3816")
elseif b==g.superMapCopyConst.CC_ERR_CODE.ErrGuildWarBuildHPLimit then
c=lang("translate_3641")
elseif b==g.superMapCopyConst.CC_ERR_CODE.ErrGuildWarMarchSpeedUpCD then
c=lang("translate_3642")
elseif b==g.superMapCopyConst.CC_ERR_CODE.ErrGuildWarMarchMinWalkLimit then
local d=g.databaseManager.clanContendCopyReader:getRowById(1).minTime_walk
c=string.format(lang("translate_3643"),d)
elseif b==g.superMapCopyConst.CC_ERR_CODE.ErrGuildWarTargetInMarch then
c=lang("translate_3644")
elseif b==g.superMapCopyConst.CC_ERR_CODE.ErrGuildWarTargetGameOver then
c=lang("translate_3817")
elseif b==g.superMapCopyConst.CC_ERR_CODE.ErrGuildWarSelfGameOver then
c=lang("translate_3818")
elseif b==g.superMapCopyConst.CC_ERR_CODE.ErrGuildWarTargetChgPos then
c=lang("translate_3647")
elseif b==g.superMapCopyConst.CC_ERR_CODE.ErrGuildWarReset then
c=lang("translate_3819")
else
c=lang("activity_actCode_3")
end
if b~=0 then
g.alertSuspend:showAlert(c)
end
end
function getSmallMapScaFactor(a)return 14 end
_B(_M,"getWorldMapScaFactor",11,"getMapBoundSize",534)
function getSelfBuildInfo(a)
local b=a.userData.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId
if a.userData.userSelfInfo.BaseUserWarInfo.State==g.superMapCopyConst.EGuildWarUserState.GWUS_MARCH then
b=a.userData.userSelfInfo.BaseUserWarInfo.BaseMarch.TargetBuildId
end
local c=a.builderData:getItemTableByBuildId(b)
return c
end
function getMapStartPos(a)
if a.userData.userSelfInfo.BaseUserWarInfo:isGameOver()then
local b=g.databaseManager.clanContendCopyReader:getRowById(1)
local c=b.center
return ccp(c[1],c[2])
end
local d=a:getSelfBuildInfo()
return d.coor
end
_B(_M,"getSelfIsFight",3328,"getItemsMapObjectsDto",1217,"getItemsData",650)
function getAttackerAndDefanceQuene(a,b)
local c,d=b.BuildId,b.GuildId
local e,f=a.userData:getAttackerAndDefanceQuene(c,d)
local g=b:getMonsterDead()
local h,i={},{}
for j,k in pairs(e)do
local l={buildInfo=b,user=k}
table.insert(h,l)
end
if g then
for m,n in pairs(f)do
local o={buildInfo=b,user=n}
table.insert(i,o)
end
else
local p=b:getMonsterInfo()
for q,r in ipairs(p)do
local s={buildInfo=b,user=r,isMonster=true}
table.insert(i,s)
end
end
return h,i
end
_B(_M,"getBuildFightQuene",5178)
function getAttackerAndDefanceQueneForThree(a,b)
local c,d=b.BuildId,b.GuildId
local e,f=a.userData:getAttackerAndDefanceQuene(c,d)
local g=b:getMonsterDead()
local h,i={},{}
for j=1,4 do
if e and e[j]then
local k={buildInfo=b,user=e[j]}
table.insert(h,k)
end
if f and f[j]and g then
local l={buildInfo=b,user=f[j]}
table.insert(i,l)
end
end
local m=b:getMonsterInfo()
if not g then
for n=1,4 do
if m[n]then
local o={user=m[n],isMonster=true}
table.insert(i,o)
end
end
end
return h,i
end
_B(_M,"getBuildFightQueneForTwo",5620)
function getEnemyAttackInfo(a)
local b={}
b["type"]=g.superMapCopyConst.MAP_ACT_INFO.ENEMYATTACK_TYPE
local c=a.userData.userSelfInfo.BaseUserInfo.GuildId
local d=a:getItemsData()
local e=d:getCityBuildIDsByGuildId(c)
local f={}
for h,i in ipairs(e)do
f[i]=true
end
local j={}
for k,l in ipairs(a.userData:getAllUserListData())do
if l.BaseUserInfo.GuildId~=c and l.BaseUserWarInfo.State==g.superMapCopyConst.EGuildWarUserState.GWUS_MARCH then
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
if c==g.superMapCopyConst.EGuildWarUserState.GWUS_WATCH then
return a:_gwusWatch()
elseif c==g.superMapCopyConst.EGuildWarUserState.GWUS_MARCH then
return a:_gwusMarch()
elseif c==g.superMapCopyConst.EGuildWarUserState.GWUS_DEAD then
return a:_gwusDead()
elseif c==g.superMapCopyConst.EGuildWarUserState.GWUS_DEF_ATK then
return a:_gwusDefAtk()
else
return a:_gwusGameOver()
end
end
_B(_M,"_gwusWatch",2284)
function _gwusMarch(a)
local b={}
b["type"]=g.superMapCopyConst.MAP_ACT_INFO.MARCH_TYPE
return b
end
function _gwusDead(a)
local b={}
b["type"]=g.superMapCopyConst.MAP_ACT_INFO.REVIVING_TYPE
return b
end
function _gwusDefAtk(a)
local b={}
b["type"]=g.superMapCopyConst.MAP_ACT_INFO.STATIONED_TYPE
return b
end
_B(_M,"_gwusGameOver",2284,"setAutoBattle",580,"setAutoCombat",572)
function getAutoCombat(a)return a.autoCombat end
function autoAttackHandler(a,b)
local c=a:checkIsAttack(a.autoAttackItemData,a.autoAttackAttQuene)
if a.isAutoBattle and not c then
a:setAutoCombat(false)
end
if not c then return end
a:sendChallenge(b,0)
end
_B(_M,"setPersonFightInfoData",7009,"getPersonFightInfoByUid",2783,"setAutoAttackItemData",1525)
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
if a.userData.userSelfInfo.BaseUserWarInfo.State~=g.superMapCopyConst.EGuildWarUserState.GWUS_DEF_ATK then
i=false
end
if h then
if d then g.alertSuspend:showAlert(lang("translate_3648"))end
i=false
end
if not b:isOccupied()then
if not b:getMonsterDead()then
if d then g.alertSuspend:showAlert(lang("translate_3820"))end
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
if d~=h.BaseUserInfo.GuildId and h.BaseUserWarInfo.State==g.superMapCopyConst.EGuildWarUserState.GWUS_DEF_ATK then
return false
end
end
end
return true
end
function getDefQuene(a)
local b={}
local c=g.databaseManager.superMapCopyCityReader
local d=c:getAllIds()
for e,f in ipairs(d)do
local h=c:getRowById(f)
table.insert(b,{reward=h.level_reward,name=h.city_name,monster=monster_team_id})
end
return b
end
function getMonsterFightForce(a,b,c)
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_COPY_GETMONSTERFIGHT,function(d,e)
if d.err==0 then
for f,g in pairs(d.info)do
b:setMonsterPower(f,g)
end
if c then
c()
end
else
a:dealRespErrCode(d.err)
end
end,{b.BuildId})
end
function getReceiveReward(a,b,c)
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_COPY_RECEIVEREWARD,function(d,e)
if d.err==0 then
g.rewardManager:addRewardsByFixTb(c,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)
g.mainData.superMapCopyData:setReceivedCityId(b)
local f,h=a:canReceiveReward()
g.mainData.superMapCopyData:setCanReceive(#h>0)
sendNotification(g.superMapCopyConst.CC_PUSH_BUILD_RECERVE_REWARD)
sendNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_LEGION_COPY_RED,{key=LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_COPY_ID,
isShow=g.mainData.superMapCopyData:isShowRed()})
else
a:dealRespErrCode(d.err)
end
end,{b})
end
function getAllReceiveReward(a)
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_COPY_RECEIVEALL_REWARD,function(b,c)
if b.err==0 then
local d,e=a:canReceiveReward()
g.rewardManager:addRewardsByFixTb(d,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)
for f,h in ipairs(e)do
g.mainData.superMapCopyData:setReceivedCityId(h)
end
g.mainData.superMapCopyData:setCanReceive(false)
sendNotification(g.superMapCopyConst.CC_PUSH_BUILD_RECERVE_REWARD)
sendNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_LEGION_COPY_RED,{key=LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_COPY_ID,
isShow=g.mainData.superMapCopyData:isShowRed()})
else
a:dealRespErrCode(b.err)
end
end,{})
end
function canReceiveReward(a)
local b,c={},{}
for d,e in pairs(a._curMapData.builderData:getAllItems())do
if e.BuildHP==0 and e:getMonsterDead()and not e:isHomeBuild()
and not g.mainData.superMapCopyData:getReceivedCityId()[tostring(e.BuildId)]then
for f,h in ipairs(e.cityDb.level_reward)do
b[#b+1]=h
end
c[#c+1]=e.BuildId
end
end
return b,c
end
function getPassReward(a)
local b={}
for c,d in pairs(a._curMapData.builderData:getAllItems())do
if not d:isHomeBuild()then
b[#b+1]=d
end
end
table.sort(b,function(b,c)
local d=a:getRewardInfoState(b)
local e=a:getRewardInfoState(c)
if d==e then
return b.cityDb.reward_sort<c.cityDb.reward_sort
end
return d<e
end)
return b
end
function getRewardInfoState(a,b)
if g.mainData.superMapCopyData:getReceivedCityId()[tostring(b.BuildId)]then
return 3
end
if b.BuildHP==0 then
return 1
end
return 2
end end)
_R("game/modules/superMapCopy/mapView/mapUtil/SuperMapUtil",function(...) module(...,seeall("lib.Class"),_PS)
function dealPathPn(a,b,c,d,e,f,h,i)
if(h)then
for j,k in pairs(h)do
if(not k:canWalk(false,i))then
if(f.x==16 and f.y==20)then
end
e.noAcross=true
break
end
end
end
if(d.x==16 and f.y==20)then
end
local l=b:getTilePicIdOnCoor(f)
if l==0 then
e.noAcross=true
else
local m=g.databaseManager.superMapCopyBuilderReader:getRowById(l)
if not m or m.auto_pass==0 then
e.noAcross=true
end
end
end end)
_R("game/modules/superMapCopy/mapView/maps/SuperMapSmallMapView",function(...) module(...,_SU"BaseUI",_PS)
TiledMapCamera=_RU"tiledMap.TiledMapCamera"
SuperMapMapProxy=_RM"superMapCopy.mapView.mapProxy.SuperMapMapProxy"
SuperMapSamllMapItem=_RM"superMapCopy.mapView.mapComponent.SuperMapSamllMapItem"
_B(_M,"dispose",5790,"createInstance",239,"loadRes",617,"removeRes",626,"ctor",7050)
function initData(a)
a.userdata=g.mainData.superMapCopyMapData:getUserData()
a.itemsData=g.mainData.superMapCopyMapData:getItemsData()
a.userSelfInfo=a.userdata.userSelfInfo
a.configData=g.databaseManager.clanContendCopyReader:getRowById(1)
end
function addNoter(a)
regNotification(g.superMapCopyConst.CC_PUSH_MARCH_CHANGE,a.marchChangeHandler,a)
regNotification(g.superMapCopyConst.CC_PUSH_USER_INFO_CHANGE,a.refreshItem,a)
regNotification(g.superMapCopyConst.CC_PUSH_BUILD_BATTLE_BEGIN,a.battleBeginHandler,a)
regNotification(g.superMapCopyConst.CC_PUSH_BUILD_BATTLE_END,a.battleEndHandler,a)
regNotification(g.superMapCopyConst.CC_NOTE_MAP_SCALE,a.regMapSca,a)
regNotification(g.superMapCopyConst.CC_PUSH_USER_STATE_CHANGE,a.onUserPosChange,a)
regNotification(g.superMapCopyConst.CC_PUSH_USER_POS_CHANGE,a.onUserPosChange,a)
regNotification(g.superMapCopyConst.CC_PUSH_REFRESH_USER_INFO_CHANGE,a.refreshItem,a)
end
function removeNoter(a)
if hasNotification(g.superMapCopyConst.CC_PUSH_REFRESH_USER_INFO_CHANGE,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_REFRESH_USER_INFO_CHANGE,a)
end
if hasNotification(g.superMapCopyConst.CC_PUSH_MARCH_CHANGE,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_MARCH_CHANGE,a)
end
if hasNotification(g.superMapCopyConst.CC_PUSH_USER_INFO_CHANGE,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_USER_INFO_CHANGE,a)
end
if hasNotification(g.superMapCopyConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)
end
if hasNotification(g.superMapCopyConst.CC_PUSH_BUILD_BATTLE_END,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_BUILD_BATTLE_END,a)
end
if hasNotification(g.superMapCopyConst.CC_NOTE_MAP_SCALE,a)then
removeNotification(g.superMapCopyConst.CC_NOTE_MAP_SCALE,a)
end
if hasNotification(g.superMapCopyConst.CC_PUSH_USER_STATE_CHANGE,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_USER_STATE_CHANGE,a)
end
if hasNotification(g.superMapCopyConst.CC_PUSH_USER_POS_CHANGE,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_USER_POS_CHANGE,a)
end
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_crossServerCopy_samll_map")
a:addChild(a.panel)
a.Panel_small_map=a.panel:getUIByName("Panel_small_map")
a.Image_zhankuang=a.panel:getUIByName("Image_zhankuang")
a.Panel_info=a.panel:getUIByName("Panel_info")
a.Image_xiala=a.panel:getUIByName("Image_xiala")
a.Image_shouqi=a.panel:getUIByName("Image_shouqi")
a.Image_xiala1=a.panel:getUIByName("Image_xiala1")
a.Image_shouqi1=a.panel:getUIByName("Image_shouqi1")
a.Image_dingwei=a.panel:getUIByName("Image_dingwei")
a.Label_schedule=a.panel:getUIByName("Label_schedule")
a.Panel_small_screen=a.panel:getUIByName("Panel_small_screen")
a.Panel_effect=a.panel:getUIByName("Panel_effect")
a.Panel_9=a.panel:getUIByName("Panel_9")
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
end
_B(_M,"marchChangeHandler",6076)
function battleBeginHandler(a,b)
local c=a.userdata:getSelfBaseUserWarInfo()
local d=c.State
if d~=g.superMapCopyConst.EGuildWarUserState.GWUS_DEF_ATK then
return
end
if d==g.superMapCopyConst.EGuildWarUserState.GWUS_DEF_ATK and a.proxy:getSelfIsFight()then
local e=b.data
if e.AtkUid==a.userSelfInfo.BaseUserInfo.Uid or e.DefUid==a.userSelfInfo.BaseUserInfo.Uid then
a.infoItem2:setData(a:gwusFight(e))
end
end
end
function gwusFight(a,b)
local c={}
c["type"]=g.superMapCopyConst.MAP_ACT_INFO.BATTLE_TYPE
c["BeginTime"]=b.BeginTime
return c
end
_B(_M,"battleEndHandler",4562)
function createTabEvent(a)
local b={}
b["Button_world"]=function(...)
g.moduleManager.open(g.panelNameConst.superMapCopyMapViewPanel)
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
if b==g.superMapCopyConst.COMPETITION_PHASE.PROTECT_PHASE or b==g.superMapCopyConst.COMPETITION_PHASE.CONFUSED_PHASE then
a:setVisible(true)
else
a:setVisible(false)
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
if a.curFreeReviveNum==a.userSelfInfo.FreeReviveNum then return end
local c=a.configData["free_life"]-a.userSelfInfo.FreeReviveNum
a.Label_schedule:setText(string.format("%s/%s",c,a.configData["free_life"]))
a.curFreeReviveNum=a.userSelfInfo.FreeReviveNum
end
_B(_M,"initSmallMap",5320,"regMapSca",6077)
function onStateChange(a,b)
local c=b.data.uid
local d=b.data.oldSt
local e=b.data.newSt
if e==g.superMapCopyConst.EGuildWarUserState.GWUS_GAME_OVER then
a.Image_dingwei:setVisible(false)
end
end
_B(_M,"onUserPosChange",588)
function changePosNode(a)
local b=g.mainData.superMapCopyMapData:getUserData()
local c=g.mainData.superMapCopyMapData:getItemsData()
local d=b.userSelfInfo
local e=d.BaseUserWarInfo.State
local f=d.BaseUserWarInfo.BaseMarch.CurrentBuildId
local h=d.BaseUserWarInfo.BaseMarch.TargetBuildId
a.Image_dingwei:setVisible(false)
if e==g.superMapCopyConst.EGuildWarUserState.GWUS_GAME_OVER then
return
end
if e==g.superMapCopyConst.EGuildWarUserState.GWUS_MARCH then
local i=c:getItemTableByBuildId(h)
local j=a.mapInstance:getMap():getTilePos(i.coorId)
local k=ccp(j.x/a.scaFactor,j.y/a.scaFactor)
a.Image_dingwei:setPosition(k)
a.Image_dingwei:setVisible(true)
elseif e==g.superMapCopyConst.EGuildWarUserState.GWUS_DEF_ATK then
local l=c:getItemTableByBuildId(f)
local m=a.mapInstance:getMap():getTilePos(l.coorId)
local n=ccp(m.x/a.scaFactor,m.y/a.scaFactor)
a.Image_dingwei:setPosition(n)
a.Image_dingwei:setVisible(true)
end
end
_B(_M,"dealPosVec",7276,"addTiledMapCamera",1784,"openZhankuang",928,"moveHide",4652,"playEffect",8116,"refreshEffect",6690) end)
_R("game/modules/superMapCopy/mapView/maps/SuperMapTiledMap",function(...) module(...,_SU"tiledMap.TiledMap",_PS)
TileObjectDto=_RM"superMapCopy.mapView.mapDto.base.TileObjectDto"
SuperMapUtil=_RM"superMapCopy.mapView.mapUtil.SuperMapUtil"
MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
SuperMapItemFactory=_RM("superMapCopy.mapView.mapItems.factory.SuperMapItemFactory"):ins()
RouteFinder=_RM"superMapCopy.mapView.mapComponent.RouteFinder"
SuperMapTileColorCpt=_RM"superMapCopy.mapView.mapComponent.SuperMapTileColorCpt"
SuperMapBuilderEffectCpt=_RM"superMapCopy.mapView.mapComponent.SuperMapBuilderEffectCpt"
SuperMapItemInfoCpt=_RM"superMapCopy.mapView.mapComponent.SuperMapItemInfoCpt"
_B(_M,"_initMapObjectsDto",7712)
function ctor(a)
super.ctor(a)
a.routeDict={}
a:_addNoter()
end
function _addNoter(a)
regNotification(g.superMapCopyConst.CC_PUSH_USER_STATE_CHANGE,a.onStateRmRouteFinder,a)
regNotification(g.superMapCopyConst.CC_PUSH_MARCH_CHANGE,a.addRouteFinder,a)
regNotification(g.superMapCopyConst.CC_NOTE_NETWORKCLOSED,a.clearRouteFinders,a)
regNotification(g.noteConst.NETWORK_CLOSE,a.clearRouteFinders,a)
end
function _removeNoter(a)
removeNotification(g.superMapCopyConst.CC_PUSH_USER_STATE_CHANGE,a)
removeNotification(g.superMapCopyConst.CC_PUSH_MARCH_CHANGE,a)
removeNotification(g.superMapCopyConst.CC_NOTE_NETWORKCLOSED,a)
removeNotification(g.noteConst.NETWORK_CLOSE,a)
end
_B(_M,"initMapTiles",7190,"setBrightTileInfo",3424)
function _addConfigItem(a,b)
local c=g.databaseManager.superMapCopyBuilderReader:getRowById(b:getPlaceItemId())
local d={
tileObjectDto=b,
isSmall=false,
imgName=c.build_res
}
local e=SuperMapItemFactory:createItem(d)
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
local k=g.mainData.superMapCopyMapData.userData
local l=k.userSelfInfo.BaseUserInfo.GuildId
local m,n=a:getPath(d,e,nil,l)
if(not m)then
Logger.showTrace(string.format("起始地块:(%s,%s)->目标地块:(%s,%s)没有通路 ******实际地块:(%s,%s)",d.x,d.y,e.x,e.y,j.x,j.y))
end
a:onInterface(f,m)
end
_B(_M,"onInterface",5342,"_dealPnFunc",3968,"isBlokingExit",250,"getAdaptMapBound",7966)
function initBuilderInfoCpt(a)
local b=a:getAllItems()
local c={
smTiledMapIns=a,
builderItems=b
}
local d=a._map:getTileMaxZOrder()+g.superMapCopyConst.ITEM_ZORDR_LV.builder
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
local d=a._map:getTileMaxZOrder()+g.superMapCopyConst.ITEM_ZORDR_LV.builder
a.builderEffectCpt=SuperMapBuilderEffectCpt:new(c)
a._map:addChild(a.builderEffectCpt)
a._map:reorderChild(a.builderEffectCpt,d)
end
function onMapScaling(a,b,c)
a.builderEffectCpt:onMapScaling(b,c)
sendNotification(g.superMapCopyConst.CC_NOTE_MAP_SCALE,{oldSca=b,newSca=c})
end
function initTileColorCpt(a)
local b={
smTiledMapIns=a,
}
local c=a._map:getTileMaxZOrder()+g.superMapCopyConst.ITEM_ZORDR_LV.mark
a.tileColorCpt=SuperMapTileColorCpt:new(b)
a._map:addChild(a.tileColorCpt)
a._map:reorderChild(a.tileColorCpt,c)
end
function initUserMarch(a)
local b=g.mainData.superMapCopyMapData.userData:getMarchUsersData()
for c,d in pairs(b)do
if d.BaseUserWarInfo.State==g.superMapCopyConst.EGuildWarUserState.GWUS_MARCH then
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
local f=g.mainData.superMapCopyMapData.builderData
local h=f:getItemTableByBuildId(c.CurrentBuildId).coor
local i=f:getItemTableByBuildId(c.TargetBuildId).coor
local j=c.MarchStartTime
local k=c.MarchEndTime-j
local l=g.timeManager:getServerTime()
local m=c.MarchNeedSec-(l-j)
local n=g.mainData.superMapCopyMapData.userData
local o=e==n.userSelfInfo.BaseUserInfo.GuildId
local p=d==n.userSelfInfo.BaseUserInfo.Uid
if not a.routeDict[d]then
local q=function()
a:removeRouteFinder()
end
local r=a._map:getTileMaxZOrder()+g.superMapCopyConst.ITEM_ZORDR_LV.route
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
if d==g.superMapCopyConst.EGuildWarUserState.GWUS_MARCH and e~=g.superMapCopyConst.EGuildWarUserState.GWUS_MARCH then
a:removeRouteFinder(c)
end
end
_B(_M,"removeRouteFinder",4646,"setlocalization",4138,"clearRouteFinders",4931)
function dispose(a)
a:_removeNoter()
a:clearRouteFinders()
if a.tileColorCpt then
a.tileColorCpt:dispose()
a.tileColorCpt=nil
end
if a.builderEffectCpt then
a.builderEffectCpt:dispose()
a.builderEffectCpt=nil
end
if a.builderInfoCpt then
a.builderInfoCpt:dispose()
a.builderInfoCpt=nil
end
super.dispose(a)
end end)
_R("game/modules/superMapCopy/mapView/panels/SuperMapClickBuildingInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapClickBuildingInfoCell=_RM"superMapCopy.mapView.cells.SuperMapClickBuildingInfoCell"
SuperMapClickBuildingBattleCell=_RM"superMapCopy.mapView.cells.SuperMapClickBuildingBattleCell"
SuperMapMapProxy=_RM"superMapCopy.mapView.mapProxy.SuperMapMapProxy"
function ctor(a,b,c)
super.ctor(a)
a._proxy=SuperMapMapProxy:ins()
a:initData(c)
a:initLayout()
a:addNoter()
a:setOutSideClose(true)
sendNotification(g.superMapCopyConst.CC_HIDE_MAP_ITEMS,false)
end
function getName(a)return g.panelNameConst.superMapCopyClickBuildingInfoPanel end
function addNoter(a)
regNotification(g.superMapCopyConst.CC_PUSH_BUILD_GUILD_CHANGE,a.refreshAllQuene,a)
regNotification(g.superMapCopyConst.CC_PUSH_USER_STATE_CHANGE,a.refreshAllQuene,a)
regNotification(g.superMapCopyConst.CC_PUSH_BUILD_BATTLE_BEGIN,a.refreshAllQuene,a)
regNotification(g.superMapCopyConst.CC_PUSH_BUILD_BATTLE_END,a.refreshAllQuene,a)
regNotification(g.superMapCopyConst.CC_PUSH_ENTER_MAP,a.refreshAllQuene,a)
regNotification(g.superMapCopyConst.CC_NOTE_GOTO_BATTLE_LIST,a.gotoBattleList,a)
regNotification(g.superMapCopyConst.CC_PUSH_BUILD_MONSTER_CHANGE,a.refreshAllQuene,a)
regNotification(g.superMapCopyConst.CC_PUSH_REFRESH_USER_INFO_CHANGE,a.refreshAllQuene,a)
end
function removeNoter(a)
if hasNotification(g.superMapCopyConst.CC_PUSH_REFRESH_USER_INFO_CHANGE,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_REFRESH_USER_INFO_CHANGE,a)
end
if hasNotification(g.superMapCopyConst.CC_PUSH_BUILD_MONSTER_CHANGE,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_BUILD_MONSTER_CHANGE,a)
end
if hasNotification(g.superMapCopyConst.CC_PUSH_BUILD_GUILD_CHANGE,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_BUILD_GUILD_CHANGE,a)
end
if hasNotification(g.superMapCopyConst.CC_PUSH_USER_STATE_CHANGE,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_USER_STATE_CHANGE,a)
end
if hasNotification(g.superMapCopyConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)
end
if hasNotification(g.superMapCopyConst.CC_PUSH_BUILD_BATTLE_END,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_BUILD_BATTLE_END,a)
end
if hasNotification(g.superMapCopyConst.CC_PUSH_ENTER_MAP,a)then
removeNotification(g.superMapCopyConst.CC_PUSH_ENTER_MAP,a)
end
if hasNotification(g.superMapCopyConst.CC_NOTE_GOTO_BATTLE_LIST,a)then
removeNotification(g.superMapCopyConst.CC_NOTE_GOTO_BATTLE_LIST,a)
end
end
function initData(a,b)
local c=b.data
a.tabIndex=b.tabId or 2
a.userData=g.mainData.superMapCopyMapData.userData
a.tileObjectDto=c.tileObjectDto
a.itemData=c.itemData
a.isConnect=c.isConnect
a.baseUserWarInfo=a._proxy.userData:getSelfBaseUserWarInfo()
a.configReader=g.databaseManager.clanContendCopyReader:getRowById(1)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_crossServerCopy_click_build_duilie")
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
local e=g.databaseManager.superMapCopyCityReader:getRowById(a.itemData.BuildId)
a.Label_weizhi_title:setText(e.city_name)
end
_B(_M,"tabsHandler",7348,"initList",4833,"_battleCellBenefitCreater",4091,"_cellBenefitCreater",4092,"gotoBattleList",1692,"refreshAllQuene",614)
function dispose(a)
a.tabButtons:dispose()
a._listViewAdapter:dispose()
sendNotification(g.superMapCopyConst.CC_HIDE_MAP_ITEMS,true)
a:removeNoter()
super.dispose(a)
end end)
_R("game/modules/superMapCopy/mapView/panels/SuperMapClickBuildingPanel",function()return function(...)
module(...,seeall("ui.BasePanel"),package.seeall)LessTimeLabelAdapter=require("ui.LessTimeLabelAdapter")
SuperMapMapProxy=require("game.modules.superMapCopy.mapView.mapProxy.SuperMapMapProxy")
ListViewWithBaseCellAdapter=require("ui.ListViewWithBaseCellAdapter")SuperMapClickBuildingCell_1=require("game.modules.superMapCopy.mapView.cells.SuperMapClickBuildingCell_1")
SuperMapClickBuildingCell_2=require("game.modules.superMapCopy.mapView.cells.SuperMapClickBuildingCell_2")
function ctor(self,options,data)super.ctor(self,options,data)self._proxy=SuperMapMapProxy:ins()self:initData(data)
self:initLayout()self:addNoter()self:setOutSideClose(true,true,true)sendNotification(g.superMapCopyConst.CC_HIDE_MAP_ITEMS,false)
end function addNoter(self)regNotification(g.superMapCopyConst.CC_PUSH_BUILD_GUILD_CHANGE,self.refreshAllQuene,self)
regNotification(g.superMapCopyConst.CC_PUSH_USER_STATE_CHANGE,self.refreshAllQuene,self)regNotification(g.superMapCopyConst.CC_PUSH_BUILD_BATTLE_BEGIN,self.battleBegin,self)
regNotification(g.superMapCopyConst.CC_PUSH_BUILD_BATTLE_END,self.refreshAllQuene,self)regNotification(g.superMapCopyConst.CC_PUSH_ENTER_MAP,self.refreshAllQuene,self)
regNotification(g.superMapCopyConst.CC_PUSH_USER_POS_CHANGE,self.setButtonState,self)regNotification(g.superMapCopyConst.CC_PUSH_MARCH_CHANGE,self.updateTime,self)
regNotification(g.superMapCopyConst.CC_PUSH_BUILD_HP_CHANGE,self.updateBlood,self)regNotification(g.superMapCopyConst.CC_PUSH_BUILD_RECERVE_REWARD,self.updateRed,self)
regNotification(g.superMapCopyConst.CC_PUSH_BUILD_MONSTER_CHANGE,self.refreshAllQuene,self)end
function removeNoter(self)if hasNotification(g.superMapCopyConst.CC_PUSH_BUILD_MONSTER_CHANGE,self)then
removeNotification(g.superMapCopyConst.CC_PUSH_BUILD_MONSTER_CHANGE,self)end if hasNotification(g.superMapCopyConst.CC_PUSH_BUILD_RECERVE_REWARD,self)then
removeNotification(g.superMapCopyConst.CC_PUSH_BUILD_RECERVE_REWARD,self)end if hasNotification(g.superMapCopyConst.CC_PUSH_BUILD_GUILD_CHANGE,self)then
removeNotification(g.superMapCopyConst.CC_PUSH_BUILD_GUILD_CHANGE,self)end if hasNotification(g.superMapCopyConst.CC_PUSH_USER_STATE_CHANGE,self)then
removeNotification(g.superMapCopyConst.CC_PUSH_USER_STATE_CHANGE,self)end if hasNotification(g.superMapCopyConst.CC_PUSH_BUILD_BATTLE_BEGIN,self)then
removeNotification(g.superMapCopyConst.CC_PUSH_BUILD_BATTLE_BEGIN,self)end if hasNotification(g.superMapCopyConst.CC_PUSH_BUILD_BATTLE_END,self)then
removeNotification(g.superMapCopyConst.CC_PUSH_BUILD_BATTLE_END,self)end if hasNotification(g.superMapCopyConst.CC_PUSH_ENTER_MAP,self)then
removeNotification(g.superMapCopyConst.CC_PUSH_ENTER_MAP,self)end if hasNotification(g.superMapCopyConst.CC_PUSH_USER_POS_CHANGE,self)then
removeNotification(g.superMapCopyConst.CC_PUSH_USER_POS_CHANGE,self)end if hasNotification(g.superMapCopyConst.CC_PUSH_MARCH_CHANGE,self)then
removeNotification(g.superMapCopyConst.CC_PUSH_MARCH_CHANGE,self)end if hasNotification(g.superMapCopyConst.CC_PUSH_BUILD_HP_CHANGE,self)then
removeNotification(g.superMapCopyConst.CC_PUSH_BUILD_HP_CHANGE,self)end end
function getName(self)return g.panelNameConst.superMapCopyClickBuildingPanel end
function initData(self,data)self.data=data self.userData=g.mainData.superMapCopyMapData.userData self.selfInfo=self.userData:getSelfInfo()
self.tileObjectDto=data.tileObjectDto self.itemData=data.itemData self.isConnect=data.isConnect self.baseUserWarInfo=self._proxy.userData:getSelfBaseUserWarInfo()
self.configReader=g.databaseManager.clanContendCopyReader:getRowById(1)end
function initLayout(self)self.panel=g.baseJsonUI:new("UI_crossServerCopy_click_build")self:addWidget(self.panel)
self.panel:addEvent(self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())self.Panel_touch=self.panel:getUIByName("Panel_touch")
self.Panel_attack=self.panel:getUIByName("Panel_attack")self.Panel_defense=self.panel:getUIByName("Panel_defense")
self.Panel_fight=self.panel:getUIByName("Panel_fight")self.Panel_button=self.panel:getUIByName("Panel_button")
self.Button_reward=self.panel:getUIByName("Button_reward")self.Label_time=self.panel:getUIByName("Label_time")
self.Label_xue=self.panel:getUIByName("Label_xue")self.ProgressBar_xue=self.panel:getUIByName("ProgressBar_xue")
self.Label_fen=self.panel:getUIByName("Label_fen")self.Image_tipsBg=self.panel:getUIByName("Image_tipsBg")
self.Image_open=self.panel:getUIByName("Image_open")self.Button_jiasu=self.panel:getUIByName("Button_jiasu")
self.Button_attack=self.panel:getUIByName("Button_attack")self.Button_cd=self.panel:getUIByName("Button_cd")
self.Button_xingjun=self.panel:getUIByName("Button_xingjun")self.ListView_attack=self.panel:getUIByName("ListView_attack")
self.ListView_defense=self.panel:getUIByName("ListView_defense")self.ListView_fight=self.panel:getUIByName("ListView_fight")
self.Image_jiangli_red=self.panel:getUIByName("Image_reward_red")self:initTime()self:updateTime()self:updateScore()
self:updateBlood()self:attackList()self:defenseList()self:fightList()self:setListData()self:setButtonState()
self:setSelectBtnState()self:updateRed()end
function updateRed(self)self.Image_jiangli_red:setVisible(self._proxy:getRewardInfoState(self.itemData)==1)
end function initTime(self)local curBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId
local targetBuildId=self.itemData.BuildId if self.isConnect~=0 and curBuildId~=self.itemData.BuildId then
local isFight,BeginTime=self._proxy:getSelfIsFight()if self.baseUserWarInfo.State==g.superMapCopyConst.EGuildWarUserState.GWUS_DEF_ATK and not isFight then
local cb=function(ret)if ret.MarchNeedSec and ret.MarchNeedSec~=0 then self.Label_time:setText(g.timeUtil:getTimeString(ret.MarchNeedSec))
end end self._proxy:sendGetMarchTime(targetBuildId,cb)end end end
function updateTime(self)local targetBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId
local currentBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId if targetBuildId==self.itemData.BuildId and self.baseUserWarInfo.State==g.superMapCopyConst.EGuildWarUserState.GWUS_MARCH then
local nowTime=g.timeManager:getServerTime()local residue_time=self.baseUserWarInfo.BaseMarch:getMarchResidue()
self:addTime(residue_time)elseif currentBuildId==self.itemData.BuildId and self.baseUserWarInfo.State==g.superMapCopyConst.EGuildWarUserState.GWUS_DEF_ATK then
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
function refreshAllQuene(self)self:setListData()self:setButtonState()self:updateTime()end
function setListData(self)self.attQuene,self.defQuene=self._proxy:getAttackerAndDefanceQueneForThree(self.itemData)
self.fightQuene=self._proxy:getBuildFightQueneForTwo(self.itemData)self._proxy:setAutoAttackItemData(self.itemData,self.attQuene)
self.attack_listViewAdapter:resetData(self.attQuene)self.defense_listViewAdapter:resetData(self.defQuene)
self.fight_listViewAdapter:resetData(self.fightQuene)end
function attackList(self)self.attack_listViewAdapter=ListViewWithBaseCellAdapter:new()self.attack_listViewAdapter:regUI(self.ListView_attack,nil,84,5,4,84,0)
self.attack_listViewAdapter:regCellCreater(self.attackListCellBenefitCreater,self)end
function defenseList(self)self.defense_listViewAdapter=ListViewWithBaseCellAdapter:new()self.defense_listViewAdapter:regUI(self.ListView_defense,nil,84,5,4,84,0)
self.defense_listViewAdapter:regCellCreater(self.defenseListCellBenefitCreater,self)end
function fightList(self)self.fight_listViewAdapter=ListViewWithBaseCellAdapter:new()self.fight_listViewAdapter:regUI(self.ListView_fight,nil,84,0,1,84,0)
self.fight_listViewAdapter:regCellCreater(self.fightListCellBenefitCreater,self)end
function attackListCellBenefitCreater(self)local cell=self.attack_listViewAdapter:getCellByCellTypeFromPool("attackList")
if cell~=nil then return cell end cell=SuperMapClickBuildingCell_2:new()cell:setCellType("attackList")
return cell end function defenseListCellBenefitCreater(self)local cell=self.defense_listViewAdapter:getCellByCellTypeFromPool("defenseList")
if cell~=nil then return cell end cell=SuperMapClickBuildingCell_2:new()cell:setCellType("defenseList")
return cell end function fightListCellBenefitCreater(self)local cell=self.fight_listViewAdapter:getCellByCellTypeFromPool("fightList")
if cell~=nil then return cell end cell=SuperMapClickBuildingCell_1:new()cell:setCellType("fightList")
return cell end function openBuildingInfo(self,tag)local data=self.data self._proxy:getMonsterFightForce(self.itemData,function()
self:close()g.moduleManager.open(g.panelNameConst.superMapCopyClickBuildingInfoPanel,{data=data,tabId=tag})
end)end function createTabEvent(self)local tab={}tab["Button_reward"]=function(...)local itemData=self.itemData
self:close()g.moduleManager.open(g.panelNameConst.superMapCopyPassRewardPanel,{itemData})end tab["Panel_attack"]=function(...)
self:openBuildingInfo(1)end tab["Panel_defense"]=function(...)self:openBuildingInfo(2)end tab["Panel_fight"]=function(...)
self:openBuildingInfo(3)end tab["Button_xingjun"]=function(...)if self.isConnect==0 then g.alertSuspend:showAlert(lang("translate_3662"))
return end local isFight=self._proxy:getSelfIsFight()local targetBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId
if self.baseUserWarInfo.State==g.superMapCopyConst.EGuildWarUserState.GWUS_MARCH then if targetBuildId==self.itemData.BuildId then
g.alertSuspend:showAlert(lang("translate_3662"))return end end if not(self.baseUserWarInfo.State==g.superMapCopyConst.EGuildWarUserState.GWUS_DEF_ATK and not isFight)then
g.alertSuspend:showAlert(lang("translate_3662"))return end local cnFun=function()self:updateTime()end
self._proxy:sendMarch(self.itemData.BuildId,cnFun)end tab["Panel_touch"]=function(...)self._proxy:setAutoBattle(not self._proxy.isAutoBattle)
self:setSelectBtnState()end tab["Button_jiasu"]=function(...)if self.baseUserWarInfo.BaseMarch:isLimitMarch()then
local configReader=g.databaseManager.clanContendCopyReader:getRowById(1)local text=string.format(lang("translate_3663"),configReader.minTime_walk)
g.alertSuspend:showAlert(text)return end if not self.baseUserWarInfo.BaseMarch:isMarchCD()then local configReader=g.databaseManager.clanContendCopyReader:getRowById(1)
local jadeGiftLevel=#g.mainData.heroFormationData:getSoulJadePowGift()local consumeNum=0 if jadeGiftLevel>0 then
consumeNum=g.databaseManager.hunyuSoulGiftReader:getRowById(jadeGiftLevel).hunli_money/10000 end local goldNum=self.baseUserWarInfo.BaseMarch.NeedGold or 0
local text=string.format(lang("translate_3664"),goldNum)local confirmCallback=function()if self.baseUserWarInfo.BaseMarch:isLimitMarch()then
local configReader=g.databaseManager.clanContendCopyReader:getRowById(1)local text=string.format(lang("translate_3663"),configReader.minTime_walk)
g.alertSuspend:showAlert(text)return end if not self:checkGoldNumFull(goldNum)then return end g.util:shader(self.Button_jiasu,1,true)
local cbFun=function()g.mainData.userdata:delGoldRecharge(goldNum)self:updateTime()g.alertSuspend:showAlert(lang("translate_3665"))
AudioEngine.playEffectByID(787)end self._proxy:sendMarchSpeedUp(cbFun)end local cancleCallback=function()
end local timeDes=lang("ui_4218")local time=self.baseUserWarInfo.BaseMarch:getMarchResidue()g.alertManager:showTimeAlerTips("functionKey_superMap_marchAcc_timeTips",text,confirmCallback,cancleCallback,timeDes,time)
else g.alertSuspend:showAlert(lang("translate_3642"))end end tab["Button_attack"]=function(...)if not self._proxy:checkIsAttack(self.itemData,self.attQuene,true)then return end
if self._proxy:getAutoCombat()then return end if self._proxy.isAutoBattle then self._proxy:setAutoAttackItemData(self.itemData,self.attQuene)
self:autoAttackHandler()else self:attackHandler()end end return tab end
function createTabSound(self)local tab={}tab["Panel_touch"]=g.soundConst.SOUND_CHAT_SEND_BTN tab["Panel_attack"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Panel_defense"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Panel_fight"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Button_jiasu"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_xingjun"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Button_attack"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_reward"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return tab end function autoAttackHandler(self)self.Button_attack:setVisible(true)g.util:shader(self.Button_attack,1,true)
self._proxy:autoAttackHandler(self.itemData.BuildId)end
function attackHandler(self)local cbFun=function()AudioEngine.playEffectByID(785)self.Button_attack:setVisible(true)
g.util:shader(self.Button_attack,1,true)end self._proxy:sendChallenge(self.itemData.BuildId,0,cbFun)end
function checkGoldNumFull(self,gold)if g.mainData.userdata.gold>=gold then return true else g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("buyCoin_4"),tip2=lang("buyCoin_5")})
return false end end function isSameGuildForAttackQuene(self,guildId)local guildId=self.userData.userSelfInfo.BaseUserInfo.GuildId
for i,data in ipairs(self.attQuene)do local userOtherInfo=data.user if userOtherInfo then if guildId~=userOtherInfo.BaseUserInfo.GuildId and userOtherInfo.BaseUserWarInfo.State==g.superMapCopyConst.EGuildWarUserState.GWUS_DEF_ATK then
return false end end end return true end
function setButtonState(self)self.Button_xingjun:setVisible(false)self.Button_jiasu:setVisible(false)self.Button_attack:setVisible(false)
self.Button_cd:setVisible(false)self.Image_tipsBg:setVisible(false)local curBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId
local targetBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId if self.isConnect==0 then
self.Image_tipsBg:setVisible(true)self.Button_xingjun:setVisible(true)g.util:shader(self.Button_xingjun,1,true)
else local isFight=self._proxy:getSelfIsFight()if self.baseUserWarInfo.State==g.superMapCopyConst.EGuildWarUserState.GWUS_MARCH then
if targetBuildId==self.itemData.BuildId then if not self.baseUserWarInfo.BaseMarch:isMarchCD()and not self.baseUserWarInfo.BaseMarch:isLimitMarch()then
self.Button_jiasu:setVisible(true)self.Button_jiasu:setTouchEnabled(true)g.util:shader(self.Button_jiasu,0,true)
else self.Button_jiasu:setVisible(true)g.util:shader(self.Button_jiasu,1,true)end else self.Button_xingjun:setVisible(true)
g.util:shader(self.Button_xingjun,1,true)end elseif curBuildId==self.itemData.BuildId then local selfGuild=self.userData.userSelfInfo.BaseUserInfo.GuildId
if selfGuild~=self.itemData.GuildId then if not self.itemData:isOccupied()then if not self._proxy:getAutoCombat()and not isFight and self:isSameGuildForAttackQuene(selfGuild)and self.baseUserWarInfo.State==g.superMapCopyConst.EGuildWarUserState.GWUS_DEF_ATK and self.itemData:getMonsterDead()then
self.Button_attack:setVisible(true)self.Button_attack:setTouchEnabled(true)g.util:shader(self.Button_attack,0,true)
else self.Button_attack:setVisible(true)g.util:shader(self.Button_attack,1,true)end else local buildid=self.itemData.BuildId
local guildId=self.itemData.GuildId local isEmpty=self.userData:isEmptyForDefendQuene(buildid,guildId)if isEmpty and not isFight and not self._proxy:getAutoCombat()then
self.Button_attack:setVisible(true)self.Button_attack:setTouchEnabled(true)g.util:shader(self.Button_attack,0,true)
else self.Button_attack:setVisible(true)g.util:shader(self.Button_attack,1,true)end end else self.Button_attack:setVisible(true)
g.util:shader(self.Button_attack,1,true)end else if self.baseUserWarInfo.State==g.superMapCopyConst.EGuildWarUserState.GWUS_DEF_ATK and not isFight then
self.Button_xingjun:setVisible(true)self.Button_xingjun:setTouchEnabled(true)g.util:shader(self.Button_xingjun,0,true)
else self.Button_xingjun:setVisible(true)g.util:shader(self.Button_xingjun,1,true)end end end if self.itemData:isHomeBuild()then
self.Button_attack:setVisible(false)self.Panel_button:setVisible(false)self.Button_reward:setVisible(false)
end end function setSelectBtnState(self)if self._proxy.isAutoBattle then self.Image_open:setVisible(true)
else self.Image_open:setVisible(false)end end
function dispose(self)self:removeNoter()self.attack_listViewAdapter:dispose()self.defense_listViewAdapter:dispose()
self.fight_listViewAdapter:dispose()sendNotification(g.superMapCopyConst.CC_HIDE_MAP_ITEMS,true)self._proxy=nil
self:removeTime()super.dispose(self)end
end end,true)
_R("game/modules/superMapCopy/mapView/panels/SuperMapCopyFightReportTeamPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapMapProxy=_RM"superMapCopy.mapView.mapProxy.SuperMapMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapFightReportTeamCell=_RM"superMapCopy.mapView.cells.SuperMapFightReportTeamCell"
_B(_M,"dispose",1271)
function ctor(a,b,c)
super.ctor(a)
a._proxy=SuperMapMapProxy:ins()
local d=function(b,c)
a:initLayout()
a:initlist()
a:setOutSideClose(true)
a:resetData(b)
end
a._proxy:getGuildBattleLog(d)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_crossServerCopy_juntuan_zhanbao")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"initlist",4835,"cellBenefitCreater",4095,"resetList",1800,"resetData",6947,"getUserKillNum",5283)
function userExListSort(a,b)
table.sort(b,function(a,b)
if a.PvPKillNum~=b.PvPKillNum then
return a.PvPKillNum>b.PvPKillNum
end
if a.PvEKillNum~=b.PvEKillNum then
return a.PvEKillNum>b.PvEKillNum
end
if tonumber(a.Power)~=tonumber(b.Power)then
return tonumber(a.Power)>tonumber(b.Power)
end
end)
end
_B(_M,"createTabEvent",533,"createTabSound",37)
function getName(a)return g.panelNameConst.superMapCopyFightReportTeamPanel end end)
_R("game/modules/superMapCopy/mapView/panels/SuperMapCopyPassRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityVipItem=_RM"activity.actVip.ActivityVipItem"
SuperMapMapProxy=_RM"superMapCopy.mapView.mapProxy.SuperMapMapProxy"
function ctor(a,b,c)
super.ctor(a)
a.proxy=SuperMapMapProxy:ins()
a.data=c[1]
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
_B(_M,"dataReady",2525)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_crossServerCopy_level_reward")
a:addWidget(a.layout)
a.ListView_rank=a.layout:getUIByName("ListView_show")
a._listViewRankAdapter=ListViewWithBaseCellAdapter:new()
a._listViewRankAdapter:regUI(a.ListView_rank,ActivityVipItem,130,5,1,410,0)
a.rewrd=g.databaseManager.superMapCopyCityReader:getRowById(a.data.BuildId).level_reward
a._listViewRankAdapter:resetData(a.rewrd)
a._listViewRankAdapter:centeringContents()
a.Button_confirm=a.layout:getUIByName("Button_confirm")
a.Image_receive=a.layout:getUIByName("Image_receive")
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"addNoter",1470,"removeNoter",2833,"refreshUI",6438,"createTabSound",1933)
function createEventTable(a)
local b={}
b["Button_confirm"]=function()
a.proxy:getReceiveReward(a.data.BuildId,a.rewrd)
end
return b
end
_B(_M,"dispose",2805)
function getName(a)return g.panelNameConst.superMapCopyPassRewardPanel end end)
_R("game/modules/superMapCopy/mapView/panels/SuperMapCopyRewardViewPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRewardViewCell=_RM"superMapCopy.mapView.cells.SuperMapPassRewardViewCell"
SuperMapMapProxy=_RM"superMapCopy.mapView.mapProxy.SuperMapMapProxy"
function ctor(a)
super.ctor(a)
a.proxy=SuperMapMapProxy:ins()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
_B(_M,"dataReady",2525)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_crossServerCopy_reward")
a:addWidget(a.layout)
a.ListView_rank=a.layout:getUIByName("ListView_rank")
a._listViewRankAdapter=ListViewWithBaseCellAdapter:new()
a._listViewRankAdapter:regUI(a.ListView_rank,SuperMapRewardViewCell,131,5,1,697,0)
a.Button_get_all=a.layout:getUIByName("Button_get_all")
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"addNoter",1470,"removeNoter",2833)
function refreshUI(a)
a._listViewRankAdapter:resetData(a.proxy:getPassReward())
local b=#a.proxy:canReceiveReward()
if b>0 then
g.util:shader(a.Button_get_all,0,true)
else
g.util:shader(a.Button_get_all,1,true)
end
a.Button_get_all:setTouchEnabled(b>0)
end
_B(_M,"createTabSound",1947)
function createEventTable(a)
local b={}
b["Button_get_all"]=function()
a.proxy:getAllReceiveReward()
end
return b
end
_B(_M,"dispose",2805)
function getName(a)return g.panelNameConst.superMapCopyRewardViewPanel end end)
_R("game/modules/superMapCopy/mapView/panels/SuperMapFightReportPersonPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapMapProxy=_RM"superMapCopy.mapView.mapProxy.SuperMapMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapFightReportPersonCell=_RM"superMapCopy.mapView.cells.SuperMapFightReportPersonCell"
_B(_M,"dispose",1271,"ctor",5679,"initListData",6537)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_crossServerCopy_geren_zhanbao")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"initlist",4834,"cellBenefitCreater",4094,"resetData",931,"createTabEvent",533,"createTabSound",533)
function getName(a)return g.panelNameConst.superMapCopyFightReportPersonPanel end end)
_R("game/modules/superMapCopy/mapView/panels/SuperMapRanklistInfoPanel",function(...) module(...,_SM"friend.FriendMorePanel",_PS)
_B(_M,"ctor",5626,"dealButton",6804,"run",6997,"collection",6418,"_openFormation",6704,"friendAtk",5799)
function getName(a)return g.panelNameConst.superMapCopyRanklistInfoPanel end end)
