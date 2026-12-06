local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RT=_P.rt local _RS=_P.rs local _RU=_P.ru
_R("game/game_TM/modules_TM/superMap/SuperMapNetwork",function(...) module(...,_SM"superMap.SuperMapNetwork",_PS)
_ins=nil
_debugDumpBody=false
_B(_M,"ins",3539) end)
_R("game/game_TM/modules_TM/superMap/SuperMapProxy",function()return function(...) module(...,_SM"superMap.SuperMapProxy",_PS)
_M=getfenv(1)
local _BaseProxy_TM=require("core.BaseProxy_TM")
toString=_BaseProxy_TM.toString
_getMainData=_BaseProxy_TM._getMainData
_getDatabaseManager=_BaseProxy_TM._getDatabaseManager
_getNetwork=_BaseProxy_TM._getNetwork
_getOpenSwitchData=_BaseProxy_TM._getOpenSwitchData
_ins=nil
_B(_M,"ins",3539)
SuperMapConst=require("game.game_TM.consts_TM.SuperMapConst")
SuperMapTimeUtil=_RT"superMap.enterView.SuperMapTimeUtil"
SuperMapRankItemDto=_RT"superMap.mapView.mapDto.SuperMapRankItemDto"
function ctor(a)super.ctor(a)a.rewardTabIndex=1 end
function getTeamRankListData(a,b,c)
local d=SuperMapTimeUtil:getCurPhases()[4]
local e=SuperMapTimeUtil:getcountDown()
local f=d
if e==SuperMapConst.COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE and SuperMapTimeUtil:getIsMonthly(f)then
f=f-1
end
if e==SuperMapConst.COMPETITION_PHASE.PREPARATION_PHASE and not SuperMapTimeUtil:getIsMonthly(f)then
f=f-1
end
g.network:sendMsg("tmCrossGuildWar.getGuildRankList",function(c)a:upDataSuccessed(c,b)end,{f})
end
_B(_M,"getPersonRankListData",3733,"getSourceRankListData",3733)
function onSendGetGuildLeaderInfo(a,b)
if not b then
return
end
if a._guild_leader_data and a._guild_leader_data[b]then
local c=a._guild_leader_data[b]
sendNotification(g.noteConst_TM.RANKLIST_SELECTED_USER,c)
return
end
if not a._guild_leader_data then
a._guild_leader_data={}
end
if a._guild_leader_data[b]then return a._guild_leader_data[b]end
g.network:sendMsg("tmTop.getCrossGuildPresidentInfo",
function(c,d)
a._guild_leader_data[b]=c
sendNotification(g.noteConst_TM.RANKLIST_SELECTED_USER,c)
end,
{b})
end end end,true)
_R("game/game_TM/modules_TM/superMap/SuperMapScene",function(...) module(...,_SM"superMap.SuperMapScene",_PS)
_M=getfenv(1)
SuperMapTimeUtil=_RT"superMap.enterView.SuperMapTimeUtil"
SuperMapConst=require("game.game_TM.consts_TM.SuperMapConst")
SuperMapMapProxy=_RT"superMap.mapView.mapProxy.SuperMapMapProxy"
SuperMapSmallMapView=_RT"superMap.mapView.maps.SuperMapSmallMapView"
SuperMapTiledMap=_RT"superMap.mapView.maps.SuperMapTiledMap"
SuperMapBtnsItem=_RT"superMap.mapView.mapComponent.SuperMapBtnsItem"
SuperMapPriceItem=_RT"superMap.mapView.mapComponent.SuperMapPriceItem"
SuperMapReviveItem=_RT"superMap.mapView.mapComponent.SuperMapReviveItem"
SuperMapChatItem=_RT"superMap.mapView.mapComponent.SuperMapChatItem"
SuperMapTimeItem=_RT"superMap.mapView.mapComponent.SuperMapTimeItem"
SuperMapVictoryTipsItem=_RT"superMap.mapView.mapComponent.SuperMapVictoryTipsItem"
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fight_main_tm")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
a.Button_start:setVisible(false)
a.Button_juntuan:setVisible(false)
a.Button_chongsheng:setVisible(false)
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
function setItemsStateByPhase(a)
a.phase,a.startTime,a.countTime=SuperMapTimeUtil:getcountDown()
if a.curPhase==a.phase then
return
end
sendNotification(g.superMapConst_TM.CC_NOTI_PHASE_CHANGE,{oldPhase=a.curPhase,nowPhase=a.phase})
a.curPhase=a.phase
if a.curPhase==g.superMapConst_TM.COMPETITION_PHASE.PROTECT_PHASE or a.curPhase==g.superMapConst_TM.COMPETITION_PHASE.CONFUSED_PHASE then
if not a.userData.userSelfInfo.BaseUserWarInfo:isGameOver()and a.userData.userSelfInfo.BaseUserWarInfo.State==g.superMapConst_TM.EGuildWarUserState.GWUS_WATCH then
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
if a.curPhase==g.superMapConst_TM.COMPETITION_PHASE.COMPETITION_PREPARE then
a.Button_juntuan:setVisible(true)
a.Button_shouhui:setVisible(true)
a:showMask(true)
elseif a.curPhase==g.superMapConst_TM.COMPETITION_PHASE.PROTECT_PHASE then
a.Button_juntuan:setVisible(true)
a.Button_shouhui:setVisible(true)
elseif a.curPhase==g.superMapConst_TM.COMPETITION_PHASE.CONFUSED_PHASE then
a.Button_juntuan:setVisible(true)
a.Button_shouhui:setVisible(true)
elseif a.curPhase==g.superMapConst_TM.COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE then
a.Button_juntuan:setVisible(false)
a.Button_shouhui:setVisible(false)
else
a.Button_juntuan:setVisible(false)
a.Button_shouhui:setVisible(false)
end
end
function addSuperMap(a)
local b=
MapDataDto:new(
{
mapType=g.tiledMapConst.HEXAGONAL_MAP,
filePath=string.format("%s%s.tmx",g.resPathConst.superMapPath,"tmMapMap"),
mapInitPos=ccp(0,0),
mapId=1
}
)
local c=CCDirector:getCurrentTime()
a.sMap=SuperMapTiledMap:new()
local d=a:getTouchPriority()or-2
a.sMap:regMapData(b,a.Panel_map,g.superMapConst_TM.CC_NOTI_TOUCH_MAP,d)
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
_B(_M,"testSpine",8276) end)
_R("game/game_TM/modules_TM/superMap/enterView/SuperMapEnterPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapTimeUtil=_RT"superMap.enterView.SuperMapTimeUtil"
SuperMapEnterProxy=_RT"superMap.enterView.SuperMapEnterProxy"
SuperMapConst=require("game.game_TM.consts_TM.SuperMapConst")
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRankcell=_RT"superMap.enterView.cell.SuperMapRankcell"
SuperMapOpponentcell=_RT"superMap.enterView.cell.SuperMapOpponentcell"
_BT(_M,"ctor",4617)
_B(_M,"getProxy",241,"dataReady",5846,"initData",4240)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_clanContend_main_tm")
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
a.Button_yuesaishuoming=a.layout:getUIByName("Button_yuesaishuoming")
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"refreshOnHookRed",36)
function setSignInfo(a)
local b=g.mainData_TM.superMapData:getMatchConfigDB()
local c=a.proxy:getCondition()
local d={b.total_number,b.total_combat_power,b.sign_in_num}
local e={lang("translate_4386"),lang("translate_4387"),lang("translate_4388")}
for f=1,3 do
a.ruleArry[f]:setText(string.format(e[f],f,c[f],d[f]))
a.layout:getUIByName(string.format("Image_yes_%d",f)):setVisible(c[f]>=d[f])
a.layout:getUIByName(string.format("Image_no_%d",f)):setVisible(c[f]<d[f])
end
end
_B(_M,"setListView",7336,"_createTitle",6874) _BT(_M,"setSelfRankInfo",7846)
function refreshUI(a)
local b=a.proxy:getPagePhase(a.curPage)
local c=SuperMapConst.COMPETITION_PHASE
local d=not a.proxy:getIsMonthly(a.curPage)
a.Button_yuesaishuoming:setVisible(false)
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
i=lang("translate_4389")
f=true
end
if#e==0 and not d and b==c.COMPETITION_DISPLAY_PHASE then
i=lang("translate_4390")
f=true
end
if#e==0 and d and b==c.COMPETITION_DISPLAY_PHASE then
i=lang("translate_4391")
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
a.Button_yuesaishuoming:setVisible(true)
end
if d and b>c.REGISTRATION_PHASE and b<c.COMPETITION_DISPLAY_PHASE then
f=true
end
end
a.panel_opponent:setVisible(f)
a._listViewOpponentAdapter:resetData(h)
local j=lang("ui_4938")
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
local l=g.mainData_TM.superMapData:getBfIndex(a.curPage)
if l then
j=string.format(lang("translate_3626"),l)
end
a.label_court:setText(j)
end
function createTabSound(a)
local b={}
b["Button_baoming"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_fight"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_shuoming"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_liucheng"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_rewardPreview"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_iconBg"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhanbao"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_onHook"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_yuesaishuoming"]=g.soundConst.SOUND_UI_NORMAL_CLICK
for c=1,5 do
b[string.format("Button_week_%d",c)]=g.soundConst.SOUND_UI_NORMAL_CLICK
end
return b
end
function createEventTable(a)
local b={}
b["Button_baoming"]=function()
a.proxy:sendSign()
end
b["Button_fight"]=function()
g.mainData_TM.superMapData:setCurPage()
a.proxy:sendMatch()
a.curPage=a.proxy:getRoundSession()
a:refreshUI()
end
b["Button_yuesaishuoming"]=function()
g.moduleManager.open(g.panelNameConst_TM.introductionPanel,133)
end
b["Button_shuoming"]=function()
g.moduleManager.open(g.panelNameConst_TM.introductionPanel,148)
end
b["Button_liucheng"]=function()
a.proxy:sendPromoted()
end
b["Button_rewardPreview"]=function()
g.moduleManager.open(g.panelNameConst_TM.superMapRewardViewPanel)
end
b["Button_back"]=function()
a:close()
end
b["Button_zhanbao"]=function()
g.moduleManager.open(g.panelNameConst_TM.superMapFightReportTeamPanel,a.curPage)
end
b["Button_onHook"]=function()
a.proxy:getOnHookInfo(function(a)
g.moduleManager.open(g.panelNameConst_TM.superMapOnHookPanel,a)
end)
end
for c=1,5 do
b[string.format("Button_week_%d",c)]=function()
a.curPage=c
g.mainData_TM.superMapData:setCurPage(a.curPage)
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
_B(_M,"_updateTabState",6434,"initTimer",7229)
_BT(_M,"setTaskRpState",1627)
function _addNoter(a)
regNotification(g.noteConst_TM.NOTE_CROSSGUILDWAR_RNTER_REFRESH,a.refreshUI,a)
regNotification(g.superMapConst_TM.CC_NOTI_GAME_OVER,a.close,a)
regNotification(g.superMapConst_TM.CC_NOTE_MAP_TASK_RP,a.setTaskRpState,a)
end
function _removeNoter(a)
removeNotification(g.noteConst_TM.NOTE_CROSSGUILDWAR_RNTER_REFRESH,a)
removeNotification(g.superMapConst_TM.CC_NOTI_GAME_OVER,a)
removeNotification(g.superMapConst_TM.CC_NOTE_MAP_TASK_RP,a)
end
_B(_M,"removeListView",4259,"dispose",4350)
_BT(_M,"getName",478) end)
_R("game/game_TM/modules_TM/superMap/enterView/SuperMapEnterProxy",function()return function(...)
module(...,seeall("core.BaseProxy_TM"),package.seeall)SuperMapTimeUtil=require("game.game_TM.modules_TM.superMap.enterView.SuperMapTimeUtil")
SuperMapConst=require("game.game_TM.consts_TM.SuperMapConst")LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")
_ins=nil function ins(self)_ins=_ins or self:new()return _ins end
function essentialData(self)return{g.mainData_TM.superMapData}end
function ctor(self)super.ctor(self)end
function getPageData(self)return SuperMapTimeUtil:getPageData()end
function getRoundSession(self)return self:getCurPhase()[4]end
function getIsMonthly(self,session)return SuperMapTimeUtil:getIsMonthly(session)end
function getPagePhase(self,page)local session=self:getRoundSession()if page<session then return SuperMapConst.COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE
end if page==session then return self:getCurPhase()[3]end return SuperMapConst.COMPETITION_PHASE.NONE_PHASE
end function getCurPhase(self)return SuperMapTimeUtil:getCurPhases()end
function getSelfRankInfo(self,page)return g.mainData_TM.superMapData:getSelfRankInfo(page)end
function getRankPlayers(self,page)return g.mainData_TM.superMapData:getRankList(page)end
function getOpponentPlayers(self)return g.mainData_TM.superMapData:getCondidateList()end
function getPromotedList(self)return g.mainData_TM.superMapData:getromotedList()end
function getCondition(self)return g.mainData_TM.superMapData:getCondition()end
function sendPromoted(self,data)g.network:sendMsg(g.netConst_TM.CS_CROSSGUILDWAR_GRTPROMOTED,function(ret,args)
g.moduleManager.open(g.panelNameConst_TM.superMapSchedulePanel,ret)end,{})end
function sendSign(self,data)g.network:sendMsg(g.netConst_TM.CS_CROSSGUILDWAR_REGISTER,function(ret,args)
if ret.ret=="no_permission"then return g.alertSuspend:showAlert(lang("translate_3612"))end g.mainData_TM.superMapData:setCondition(ret.limit)
if ret.ret=="limit"then return g.alertSuspend:showAlert(lang("translate_4382"))end if ret.ret=="have_reg"then
g.alertSuspend:showAlert(lang("translate_4383"))g.mainData_TM.superMapData:setIsSign()end if ret.ret=="ok"then
g.alertSuspend:showAlert(lang("translate_3615"))g.mainData_TM.superMapData:setIsSign()end
sendNotification(g.noteConst_TM.NOTE_CROSSGUILDWAR_RNTER_REFRESH)end,{})end
function sendMatch(self,data)if not g.mainData_TM.superMapData:canJoin()then return g.alertSuspend:showAlert(lang("translate_3616"))
end g.moduleManager.open(g.sceneNameConst_TM.superMapScene,nil,true)end
function sendGuildRankList(self,round,fun)if#g.mainData_TM.superMapData:getRankList(round)>0 then fun()
return end g.network:sendMsg(g.netConst_TM.CS_CROSSGUILDWAR_GUILDRANK,function(ret,args)g.mainData_TM.superMapData:setRankList(ret.rank_list,round)
g.mainData_TM.superMapData:setBfIndex(ret.bf_index,round)fun()end,{tonumber(round)})end
function sendGuildPromotedList(self,fun)g.network:sendMsg(g.netConst_TM.CS_CROSSGUILDWAR_GRTPROMOTED,function(ret,args)
g.mainData_TM.superMapData:setPromotedList(ret)fun()end,{})end
function getOnHookInfo(self,cbFun)g.network:sendMsg(g.netConst_TM.CS_CC_GET_ONHOOK_INFO,
function(ret,args)if ret.build_code==3 then if cbFun then cbFun(ret)end else if ret.build_code==1 then g.alertSuspend:showAlert(lang("translate_4384"))
elseif ret.build_code==2 then g.alertSuspend:showAlert(lang("translate_3764"))end end end)end
function getOnHookSortData(self,obj)local onHookTb={}for k,v in pairs(obj)do local tb={}tb.buildtID=k tb.num=v
table.insert(onHookTb,tb)end table.sort(onHookTb,function(v1,v2)return v1 .buildtID>v2 .buildtID end)
return onHookTb end function sendReceiveOnHook(self,cbFun)g.network:sendMsg(g.netConst_TM.CS_CC_RECEIVE_PORCEED,
function(ret,args)if ret.build_code==3 then if cbFun then cbFun(ret)end else if ret.build_code==1 then g.alertSuspend:showAlert(lang("translate_4385"))
elseif ret.build_code==2 then g.alertSuspend:showAlert(lang("translate_3766"))end end end)end
function getOnHookRewardData(self,buildInfo)local hash_id={}if buildInfo and next(buildInfo)~=nil then
for id,num in pairs(buildInfo)do local hookDb=g.databaseManager_TM.superMapOnHookReader:getRowById(tonumber(id))
local buildNum=math.min(hookDb.build_num,num)for k,reward in ipairs(hookDb.onHook)do local reward_id=reward[2]
local tb={reward[1],reward[2],reward[3]*buildNum}if hash_id[reward_id]and hash_id[reward_id][2]==reward[2]and reward[1]==hash_id[reward_id][1]then
hash_id[reward_id][3]=hash_id[reward_id][3]+reward[3]*buildNum tb[3]=hash_id[reward_id][3]+reward[3]*buildNum
else hash_id[reward_id]={reward[1],reward[2],reward[3]*buildNum}end end end end local items={}for reward_id,v in pairs(hash_id)do
local tb={v[1],v[2],v[3]}table.insert(items,tb)end local onHookTb=g.util:mergeRewards(items)or{}return onHookTb
end function isSign(self)return g.mainData_TM.superMapData:getIsSign()end
function canJoin(self)return g.mainData_TM.superMapData:canJoin()end
function openMapLegionInfo(self,data,isOpp)local db=g.mainData_TM.superMapData:getMatchConfigDB()local curRound,beginTime=SuperMapTimeUtil:getRoundAndBeiginTime()
local round=g.mainData_TM.superMapData:getCurPage()or SuperMapTimeUtil:getCurPhases()[4]local isMonth=self:getIsMonthly(round)
if isOpp and isMonth then local curSessionPhases=SuperMapTimeUtil:getCurSessionPhases(round)local phase=SuperMapConst.COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE
if g.timeManager:getServerTime()<curSessionPhases[phase][1]+beginTime+db.reserveCount_time then return g.alertSuspend:showAlert(lang("translate_3617"))
end end g.moduleManager.open(g.panelNameConst_TM.superMapLegionInfoPanel,data)end
function setPreviewPass(self)end
end end,true)
_R("game/game_TM/modules_TM/superMap/enterView/SuperMapLegionInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapLegionInfoProxy=_RT"superMap.enterView.SuperMapLegionInfoProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapLegionInfocell=_RT"superMap.enterView.cell.SuperMapLegionInfocell"
SuperMapConst=require("game.game_TM.consts_TM.SuperMapConst")
_B(_M,"ctor",5477,"getProxy",242,"dataReady",1287)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_clanContend_paihang_juntuan_xiangqing_tm")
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
local j=g.mainData_TM.superMapData:getLegionInfo()
for k,l in ipairs(j)do
l.guild_name=a.data.guild_name
end
a._listViewPlayerAdapter:resetData(j)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabSound",533,"createEventTable",533,"addNoter",2,"removeNoter",2,"dispose",2943)
_BT(_M,"getName",482) end)
_R("game/game_TM/modules_TM/superMap/enterView/SuperMapOnHookPanel",function(...) module(...,_SU"BasePanel",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapEnterProxy=_RT"superMap.enterView.SuperMapEnterProxy"
SuperMapOnHookCell=_RT"superMap.enterView.cell.SuperMapOnHookCell"
SuperMapOnHookRewardCell=_RT"superMap.enterView.cell.SuperMapOnHookRewardCell"
SuperMapTimeUtil=_RT"superMap.enterView.SuperMapTimeUtil"
_BT(_M,"getName",484)
_B(_M,"addNoter",2,"removeNoter",2)
_BT(_M,"ctor",6485)
_B(_M,"dataReady",2357,"loadRes",2,"removeRes",2)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_onHook_tm")
a:initWidgetVariables(a.panel)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setOutSideClose(true)
a:initPanel()
end
_BT(_M,"createTabEvent",7906)
_B(_M,"createTabSound",1962,"initPanel",5026,"initReward",7164,"refreshPanel",159,"initListView",4534,"cellCreaterFunc",1796,"refreshListView",3705,"initRewardListView",4535,"cellCreaterRewardFunc",1797,"refreshRewardListView",6155,"updateTimer",3979,"updateTimeInfo",6421,"addTime",5568)
_BT(_M,"_lessTimerChangeFunc",8085)
_B(_M,"_lessTimerComplete",168,"removeTime",2120,"dispose",5596) end)
_R("game/game_TM/modules_TM/superMap/enterView/SuperMapSchedulePanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapEnterProxy=_RT"superMap.enterView.SuperMapEnterProxy"
SuperMapTimeUtil=_RT"superMap.enterView.SuperMapTimeUtil"
function ctor(a,b,c)
super.ctor(a,b)
a.proxy=a:getProxy()
a.proxy:checkDataAvialable(function()
a:dataReady(c)
end)
end
_B(_M,"getProxy",241)
function dataReady(a,b)
a:initData(b)
a:initlayout()
a:setOutSideClose(true,false)
end
function initData(a,b)
a.data=b
a.page=1
local c=g.mainData_TM.legionCrossServerData:getGuildID()
for d,e in pairs(a.data)do
for f,h in pairs(e)do
for i,j in ipairs(h)do
if tonumber(c)==tonumber(j.cross_guild_id)then
a.page=tonumber(d)
break
end
end
end
end
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_clanContend_main_liucheng_cell_tm")
a:addWidget(a.layout)
local b=a.proxy:getPageData()
a.timeLabel=a.layout:getUIByName("Label_time")
a.timeLabel:setText(string.format(lang("translate_3627"),b[SuperMapTimeUtil:getTotalSession()]))
a.button_qiehuan1=a.layout:getUIByName("Button_qiehuan1")
a.button_qiehuan2=a.layout:getUIByName("Button_qiehuan2")
a:initTitle()
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function initTitle(a)
local b=a.data[tostring(a.page)]
for c=1,4 do
for d=1,5 do
local e=a.layout:getUIByName(string.format("Label_opponent_%d_%d",c,d))
e:removeAllChildrenWithCleanup(true)
local f=lang("translate_3628")
local g=b[tostring(c)]
if g and g[d]then
f=string.format("<tp=1,c=813d25,>%s@|<tp=2,c=9c7d43,>[@|<tp=2,c=9c7d43,>s%d@|<tp=2,c=9c7d43,>]@|",g[d].guild_name,g[d].guild_sid%10000)
end
e:setText("")
a:_createTitle(e,f)
end
end
a.button_qiehuan1:setVisible(a.page>1)
a.button_qiehuan2:setVisible(a.page<2)
end
_B(_M,"_createTitle",6740)
function createTabSound(a)
local b={}
b["Button_qiehuan1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_qiehuan2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_qiehuan1"]=function()
if a.page>1 then
a.page=a.page-1
a:initTitle()
end
end
b["Button_qiehuan2"]=function()
if a.page<2 then
a.page=a.page+1
a:initTitle()
end
end
return b
end
_B(_M,"dispose",224)
_BT(_M,"getName",488) end)
_R("game/game_TM/modules_TM/superMap/enterView/SuperMapTimeUtil",function(...) module(...,_PS)
SuperMapConst=require("game.game_TM.consts_TM.SuperMapConst")
config=g.mainData_TM.superMapData:getMatchConfigDB()
SECONEDS_DAY=24*3600
phaseArry=nil
sessionPhasesArry=nil
function getRoundAndBeiginTime(a,b)
local c=g.mainData.timeMachineData:getTmShowTime()
local d=1
return d,c
end
function isOpen(a)local b,c=a:getRoundAndBeiginTime()return g.timeManager:getServerTime()>c end
_B(_M,"getTotalSession",195,"getIsMonthly",101,"getCurSessionPhases",2305,"getSessionPhases",6620,"getCurPhases",5820,"getAllPhases",1481)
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
table.insert(c,{b,i,h.PREPARATION_PHASE,k})
table.insert(c,{i,j,h.REGISTRATION_PHASE,k})
i,j=a:_getPhaseRange(config.process[2],l)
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
_R("game/game_TM/modules_TM/superMap/enterView/cell/SuperMapLegionInfocell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapEnterProxy=_RT"superMap.enterView.SuperMapEnterProxy"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",2351,"setData",6991,"setHeadImage",7012)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_paihang_juntuan_xiangqing_cell_tm")
a:addChild(a.panel)
a.lable_fight=a.panel:getUIByName("Label_zhanli_num")
a.lable_name=a.panel:getUIByName("Label_name")
a.image_Icon=a.panel:getUIByName("Image_iconBg")
g.util.addLabelStrokeHex(a.lable_name,"000000")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabSound",1987)
_BT(_M,"createEventTable",5899)
_B(_M,"dispose",224) end)
_R("game/game_TM/modules_TM/superMap/enterView/cell/SuperMapOnHookCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapEnterProxy=_RT"superMap.enterView.SuperMapEnterProxy"
TemplateItem=_RS"item.TemplateItem"
_B(_M,"ctor",3061,"getProxy",241,"createEventTable",533,"createTabSound",533,"addResCache",2539,"removeResCache",2541)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_onHook_cell_tm")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",2021)
function updateCell(a)
local b=g.databaseManager_TM.superMapOnHookReader:getRowById(a.data.buildtID)
a.Label_name:setText(b.build_name)
local c=math.min(b.build_num,a.data.num)
a.Label_num:setText(string.format("x%s",c))
local d=string.format("%s.png",b.build_res)
a.Image_build:loadTexture(d)
a.Image_build:setScale(b.build_scale)
local e=b.onHook[1][3]
a.Label_reward1:setText(string.format(lang("translate_3762"),e))
if b.onHook[1]then
if b.onHook[1][1]==g.priceTypeConst.ITEM or b.onHook[1][1]==g.priceTypeConst.ITEM_11 then
local f=TemplateItem:new(b.onHook[1][2])
a.Image_reward1:loadTexture(f.small_pic)
a.Image_reward1:setScale(0.35)
else
local h=g.priceIconFactory:getPriceIconPath(b.onHook[1][1])
a.Image_reward1:loadTexture(h)
a.Image_reward1:setScale(1)
end
end
end
_B(_M,"setReNodeState",2,"dispose",997) end)
_R("game/game_TM/modules_TM/superMap/enterView/cell/SuperMapOnHookRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapEnterProxy=_RT"superMap.enterView.SuperMapEnterProxy"
_B(_M,"ctor",3060,"getProxy",241)
_BT(_M,"addNoter",1467,"removeNoter",2831)
_B(_M,"createEventTable",533,"createTabSound",533)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_onHook_item_tm")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Panel_itemPos:setVisible(false)
a.Label_num:setVisible(false)
a.Image_icon:setVisible(false)
end
_BT(_M,"setData",5901)
_B(_M,"initCell",6702,"updateItemNum",5700,"updateCell",5147,"dispose",3669) end)
_R("game/game_TM/modules_TM/superMap/enterView/cell/SuperMapOpponentcell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapEnterProxy=_RT"superMap.enterView.SuperMapEnterProxy"
_B(_M,"ctor",2351,"_createTitle",6874) _BT(_M,"setData",7305)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_ListView_opponent_cell_tm")
a:addChild(a.panel)
a.lable_fighting=a.panel:getUIByName("Label_num")
a.lable_name=a.panel:getUIByName("Label_name")
a.image_Icon=a.panel:getUIByName("Image_iconBg")
a.image_choose=a.panel:getUIByName("Image_choose")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabSound",1987,"createEventTable",3497,"dispose",224) end)
_R("game/game_TM/modules_TM/superMap/enterView/cell/SuperMapRankcell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapEnterProxy=_RT"superMap.enterView.SuperMapEnterProxy"
_B(_M,"ctor",2351,"_createTitle",6874) _BT(_M,"setData",7929)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_ListView_rank_cell_tm")
a:addChild(a.panel)
a.lable_rank=a.panel:getUIByName("Label_place_num")
a.image_place=a.panel:getUIByName("Image_place_1")
a.lable_name=a.panel:getUIByName("Label_name")
a.lable_num=a.panel:getUIByName("Label_num")
a.image_Icon=a.panel:getUIByName("Image_iconBg")
a.image_choose=a.panel:getUIByName("Image_choose")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabSound",1987,"createEventTable",3222,"dispose",224) end)
_R("game/game_TM/modules_TM/superMap/mapView/cells/SuperMapBarrierEffectCell",function(...) module(...,_SU"BaseUI",_PS)
SuperMapMapProxy=_RT"superMap.mapView.mapProxy.SuperMapMapProxy"
SuperMapTimeUtil=_RT"superMap.enterView.SuperMapTimeUtil"
_B(_M,"createInstance",239,"ctor",2550,"getProxy",243,"createEventTable",533,"createTabSound",533)
function loadRes(a)g.assetManager:loadRes("clanContend/tm_clanContend_fire")end
function removeRes(a)g.assetManager:removeRes("clanContend/tm_clanContend_fire")end
function addNoter(a)
regNotification(g.superMapConst_TM.CC_NOTI_PHASE_CHANGE,a.onPhaseChange,a)
end
function removeNoter(a)
if hasNotification(g.superMapConst_TM.CC_NOTI_PHASE_CHANGE,a)then
removeNotification(g.superMapConst_TM.CC_NOTI_PHASE_CHANGE,a)
end
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_barrier_myEffect_tm")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.Panel_fire=a.panel:getUIByName("Panel_fire")
end
function setData(a,b)a.item=b.item a:updateCell()end
_B(_M,"updateCell",161,"onPhaseChange",1855)
function refreshSpine(a)local b=SuperMapTimeUtil:getcountDown()a:refreshProEffect(b)end
function refreshProEffect(a,b)
a.Panel_fire:setVisible(false)
local c=a.item:getTileObjectDto()
if c:isShowEffect()then
local d=c:getShowEffectName()
local e=b==g.superMapConst_TM.COMPETITION_PHASE.CONFUSED_PHASE
if e then
if not a.proEffect then
a.proEffect=g.uiEffectUtil:playArmature("tm_clanContend_fire","tm_clanContend_fire",ccp(0,0),0,a.Panel_fire,0)
end
else
if a.proEffect then
a.proEffect:removeFromParentAndCleanup(true)
a.proEffect=nil
end
end
a.Panel_fire:setVisible(e)
end
end
_B(_M,"onMapScaling",2,"disposeEffect",2,"dispose",2533) end)
_R("game/game_TM/modules_TM/superMap/mapView/cells/SuperMapBuildEffectCell",function(...) module(...,_SM"superMap.mapView.cells.SuperMapBuildEffectCell",_PS)
SuperMapMapProxy=_RT"superMap.mapView.mapProxy.SuperMapMapProxy"
SuperMapTimeUtil=_RT"superMap.enterView.SuperMapTimeUtil"
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_myEffect_tm")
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
end end)
_R("game/game_TM/modules_TM/superMap/mapView/cells/SuperMapClickBuildingBattleCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
_B(_M,"ctor",1015)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_click_build_duilie_jiaozhan_tm")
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
_BT(_M,"createTabEvent",7233)
_B(_M,"createTabSound",3381)
_BT(_M,"setData",8396)
_B(_M,"setMoreData",4658,"setMoreDataDto",7409,"setCityHead",6684,"_removeCityHead",2241,"setHeadImageLeft",6977,"setHeadImageRight",6978,"_removeHeadImage",2243,"_removeHeadImageRight",2244)
_BT(_M,"addTime",6188)
_B(_M,"_lessTimerChangeFunc",1051,"_lessTimerComplete",168,"removeTime",2120,"dispose",2535) end)
_R("game/game_TM/modules_TM/superMap/mapView/cells/SuperMapClickBuildingCell1_2",function(...) module(...,_SU"BaseListViewCell",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",1015)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_click_build_cell1_2_tm")
a:addChild(a.panel)
a.Image_tishi_left=a.panel:getUIByName("Image_tishi_left")
a.Image_tishi_right=a.panel:getUIByName("Image_tishi_right")
a.Label_time=a.panel:getUIByName("Label_time")
a.Image_right=a.panel:getUIByName("Image_right")
a.Image_left=a.panel:getUIByName("Image_left")
end
_BT(_M,"setData",7981,"setCityHead",7044)
_B(_M,"_removeCityHead",2241,"setHeadImageLeft",6995,"setHeadImageRight",6996,"_removeHeadImage",2243,"_removeHeadImage2",2244)
function addTime(a)
if a._timeLblAdapter then
local b=g.databaseManager_TM.clanContendReader:getRowById(1)
local c=g.timeManager:getServerTime()
local d=b.attackBuild_time
local e=a.doBattleBeginArmyDto.BeginTime+d-c
a.Label_time:setText(g.timeUtil:getTimeString(e))
a._timeLblAdapter:setLessTime(e)
end
end
_B(_M,"_lessTimerChangeFunc",1051,"_lessTimerComplete",168,"removeTime",2120,"dispose",2534) end)
_R("game/game_TM/modules_TM/superMap/mapView/cells/SuperMapClickBuildingCell2_2",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
SuperMapMapProxy=_RT"superMap.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"dispose",970,"ctor",2397)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_click_build_cell2_2_tm")
a:addChild(a.panel)
a.Image_tishi=a.panel:getUIByName("Image_tishi")
a.Image_tx=a.panel:getUIByName("Image_tx")
a.Label_geren_name=a.panel:getUIByName("Label_geren_name")
a.Label_juntuan_name=a.panel:getUIByName("Label_juntuan_name")
a.Label_zhanli_num=a.panel:getUIByName("Label_zhanli_num")
a.Label_tili_num=a.panel:getUIByName("Label_tili_num")
a.Image_zhuangtai=a.panel:getUIByName("Image_zhuangtai")
a.Image_zhuangtai2=a.panel:getUIByName("Image_zhuangtai2")
a.Button_fight=a.panel:getUIByName("Button_fight")
a.Label_tips=a.panel:getUIByName("Label_tips")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
g.util.addLabelStroke(a["Label_geren_name"],ccc3(0,0,0))
end
_BT(_M,"createTabEvent",5863)
_B(_M,"createTabSound",1941)
_BT(_M,"setData",8067,"setBtnState",7904,"setUserState",6572)
_B(_M,"_removeHeadImage",2243,"setHeadImage",6312) end)
_R("game/game_TM/modules_TM/superMap/mapView/cells/SuperMapClickBuildingInfoCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
SuperMapMapProxy=_RT"superMap.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"dispose",970,"ctor",2397)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_click_build_duilie_cell_tm")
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
_BT(_M,"setData",7931,"setUserState",5315,"setBtnState",7903)
_B(_M,"setHeadImage",6285,"_removeHeadImage",2243)
_BT(_M,"createTabEvent",7397)
_B(_M,"setMoreData",7678,"createTabSound",3379) end)
_R("game/game_TM/modules_TM/superMap/mapView/cells/SuperMapEnemyAttackCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"dispose",970)
_BT(_M,"ctor",2718)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_qiangdi_cell_tm")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_BT(_M,"setData",7663)
_B(_M,"setHeadImage",6869,"_removeHeadImage",2243)
_BT(_M,"createTabEvent",5657)
_B(_M,"createTabSound",1925) end)
_R("game/game_TM/modules_TM/superMap/mapView/cells/SuperMapFightReportPersonCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
SuperMapMapProxy=_RT"superMap.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"ctor",2415)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_geren_zhanbao_cell_tm")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabEvent",4553)
function playFightReport(a,b)
local c=function(b,c)
if b==""then
g.alertSuspend:showAlert(lang("legion_map_14"))
else
local d={}
d["fightReport"]=b
d["myInfo"]={name=a.AtkData.RoleName,
fc=a.AtkData.Power,
htid=a.AtkData.UtID,
quality=a.AtkData.Quality
}
d["oppoInfo"]={name=a.DefData.RoleName,
fc=a.DefData.Power,
htid=a.DefData.UtID,
quality=a.DefData.Quality
}
g.battleManager_TM:creatFight(g.fightConst.COPY_FRIEND,d)
end
end
g.network:sendMsg(g.netConst_TM.CS_BATTLE_GETRECORD,function(a)c(a,b)end,{b.fightReportId})
end
_B(_M,"createTabSound",1327)
_BT(_M,"setData",7040)
_B(_M,"setAtkIsSelfData",8311,"_removeHeadImage",1601,"getAttackerOrDefenderByType",2304,"getVictoryOrDefeatByType",3111,"setHeadImage",6353) end)
_R("game/game_TM/modules_TM/superMap/mapView/cells/SuperMapFightReportTeamCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",1015)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_juntuan_zhanbao_cell_tm")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",6955,"setHeadImage",6869,"_removeHeadImage",2243)
_BT(_M,"createTabEvent",4003)
_B(_M,"createTabSound",1981) end)
_R("game/game_TM/modules_TM/superMap/mapView/cells/SuperMapHeroIconCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapMapProxy=_RT"superMap.mapView.mapProxy.SuperMapMapProxy"
BaseHeroIcon=require("game.game_TM.struct_TM.heroIcon.BaseHeroIcon")
function ctor(a)
a.proxy=SuperMapMapProxy:ins()
a:initLayout()
super.ctor(a)
end
function setData(a,b,c)
super.setData(a,b)
a.data=b
a.panel_icon:removeAllChildrenWithCleanup(true)
a._heroIcon=BaseHeroIcon:new()
a.panel_icon:addChild(a._heroIcon)
a._heroIcon:setHtid(a.data,60,a:_getHeadPicByHtid(a.data))
end
_BT(_M,"_getHeadPicByHtid",7180)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_samll_map_cell2_tm")
a:addChild(a.panel)
a.panel_icon=a.panel:getUIByName("Panel_14")
end
function dispose(a)
if a._heroIcon then
a._heroIcon:dispose()
end
super.dispose(a)
end end)
_R("game/game_TM/modules_TM/superMap/mapView/cells/SuperMapItemInfoCell",function(...) module(...,_SU"BaseUI",_PS)
SuperMapMapProxy=_RT"superMap.mapView.mapProxy.SuperMapMapProxy"
SuperMapTimeUtil=_RT"superMap.enterView.SuperMapTimeUtil"
_B(_M,"createInstance",239,"ctor",2550,"getProxy",243,"createEventTable",533,"createTabSound",533,"loadRes",2,"removeRes",2)
_BT(_M,"addNoter",3466,"removeNoter",5041)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_city_tm")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.Label_cityName=a.panel:getUIByName("Label_cityName")
a.Label_info=a.panel:getUIByName("Label_info")
a.ProgressBar_xue=a.panel:getUIByName("ProgressBar_xue")
a.Label_xue=a.panel:getUIByName("Label_xue")
a.Image_xuebg=a.panel:getUIByName("Image_xuebg")
a.Label_cityInfo=a.panel:getUIByName("Label_cityInfo")
end
_BT(_M,"setData",5903)
_B(_M,"initCell",2,"updateCell",180,"updateCityInfo",7734,"updateOccupied",7302,"updateBlood",5208,"dispose",1684) end)
_R("game/game_TM/modules_TM/superMap/mapView/cells/SuperMapRankCell",function()return function(...)
module(...,seeall("ui.BaseListViewCell"),package.seeall)SuperMapProxy=require("game.game_TM.modules_TM.superMap.SuperMapProxy")
FormationProxy=require("game.game_TM.modules_TM.formation.FormationProxy")HeroFormationInfo=require("game.game_TM.struct_TM.heroOther.HeroFormationInfo")
SuperMapEnterProxy=require("game.game_TM.modules_TM.superMap.enterView.SuperMapEnterProxy")HeadIcon=require("ui.headIcon.headIcon")
_lst_is_send=nil function dispose(self)self:clearData()super.dispose(self)end
function ctor(self)super.ctor(self)self.proxy=SuperMapProxy:ins()self.enterProxy=SuperMapEnterProxy:ins()
self.contentPanel=self:getContentPanel()self:setSize(self.contentPanel:getSize())self:addChild(self.contentPanel)
self.contentBg=self.contentPanel:getUIByName("Image_bg")self.rankIcon=self.contentPanel:getUIByName("Image_ranking")
self._lb_rank=self.contentPanel:getUIByName("Label_rank_number")self._lb_rank:setVisible(false)self.rankBgIcon=self.contentPanel:getUIByName("Image_lvBg")
self.rankLabel=self.contentPanel:getUIByName("Label_ranking")self._img_choose=self.contentPanel:getUIByName("Image_choose")
self._img_choose:setVisible(false)self._img_bg=self.contentPanel:getUIByName("Image_bg")self.headIcon=self.contentPanel:getUIByName("Image_iconBg")
self.nameLabel=self.contentPanel:getUIByName("Label_name")self.name2Label=self.contentPanel:getUIByName("Label_gangName")
self.numLabel=self.contentPanel:getUIByName("Label_number")self._lb_des=self.contentPanel:getUIByName("Label_rankName")
self.zhanLiImg=self.contentPanel:getUIByName("Image_word_zhanli")self.zhanLiPnl=self.contentPanel:getUIByName("Panel_zhanli")
self.ZDLLab=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)self.zhanLiPnl:addChild(self.ZDLLab)
self.panel_copy=self.contentPanel:getUIByName("Panel_fuben")self.starIcon=self.contentPanel:getUIByName("Image_star")
self.starLabel=self.contentPanel:getUIByName("Label_starNumber")self.copyLabel=self.contentPanel:getUIByName("Label_battle_name")
self.panel_legion_copy=self.contentPanel:getUIByName("Panel_fuben_clan")self.lb_copy_number=self.contentPanel:getUIByName("Label_copyNumber")
self.lb_copy_name=self.contentPanel:getUIByName("Label_copy_name")self._img_legion_head=self.contentPanel:getUIByName("Image_clan")
self._btn_praise=self.contentPanel:getUIByName("Button_praise")self._lb_praise=self.contentPanel:getUIByName("Label_praise_number")
self._btn_praise:setVisible(false)self._lb_praise:setVisible(false)self.contentPanel:addEvent(self:createEventTable())
self.contentPanel:addTouchBeginSoundMap(self:createTabSound())g.util.addLabelStroke(self.nameLabel)end
function setData(self,data,index)super.setData(self,data,index)self.contentIndex=index self.rankIndex=data.rank
self:_refreshContent()self:refreshContent()end
function _refreshContent(self)local bgTexturePath=nil local iconTexturePath=nil if self.rankIndex>3 then
self.rankIcon:setVisible(false)if self.rankIndex>10 then self.rankBgIcon:setVisible(false)else self.rankBgIcon:setVisible(true)
end bgTexturePath=self:getTexturePath(self.proxy.rankBgArray[4])self.rankLabel:setText(self.rankIndex)
else bgTexturePath=self:getTexturePath(self.proxy.rankBgArray[self.rankIndex])iconTexturePath=self:getRankIconPath(self.proxy.rankIconArray[self.rankIndex])
self.rankIcon:setVisible(true)self.rankBgIcon:setVisible(false)self.rankIcon:loadTexture(iconTexturePath)
self.rankLabel:setText(" ")end end
function getTexturePath(self,textureName)return string.format("%sbg/%s.png",g.resPathConst.PublicSource,textureName)
end function getRankIconPath(self,textureName)return string.format("%s%s.png",g.resPathConst.PublicSourceIcon,textureName)
end function getContentPanel(self)return g.baseJsonUI:new("UI_rankList_ranking")end
function refreshContent(self)self:clearData()local default_color=ccc3(0x1d,0xd7,0xfd)self.nameLabel:setColor(default_color)
local quality=self.data.quality if quality==0 then quality=1 end local name_color=ccc3(g.qualityColourConst.getColourByQualityId(quality))
self.panel_copy:setVisible(false)self.panel_legion_copy:setVisible(false)local show_head=true local show_legion_head=false
local is_update=false local praise_show=false local legion_name_str=""if self.data["guild_name"]and string.len(self.data["guild_name"])>0 then
legion_name_str=string.format("[%s]",self.data["guild_name"])end local des_txt=""if self.proxy.rankTabIndex==1 then
self.zhanLiImg:setVisible(false)self.numLabel:setVisible(true)self.nameLabel:setText(legion_name_str)self.name2Label:setText(" ")
des_txt=lang("translate_3631")self.numLabel:setText(self.data.points)show_head=false show_legion_head=true
elseif self.proxy.rankTabIndex==2 then local serverName=g.util:getPlatformNameByID_2(self.data["server_id"])
self.nameLabel:setText(string.format("%s%s",self.data["uname"],serverName))des_txt=lang("translate_3632")
self.name2Label:setText(" ")self.numLabel:setText(self.data.points)self.zhanLiImg:setVisible(false)self.numLabel:setVisible(true)
self.nameLabel:setColor(name_color)else self.zhanLiImg:setVisible(false)self.numLabel:setVisible(true)
self.nameLabel:setText(legion_name_str)self.name2Label:setText(lang("translate_3811"))des_txt=lang("translate_3812")
self.numLabel:setText(self.data.points)show_head=false show_legion_head=true end self._lb_des:setText(des_txt)
self._lb_des:setPositionX(198)self.numLabel:setPositionX(250)if show_head then self:setHeadImage()else
self:_removeHeadImage()end self._img_legion_head:setVisible(show_legion_head)if show_legion_head then
local path=g.databaseManager.clanIconReader:getIconPathById(self.data["guild_icon"])if path then self._img_legion_head:setScale(0.55)
self._img_legion_head:loadTexture(path)end end local show_icon=show_head or show_legion_head self.headIcon:setVisible(show_icon)
self._lst_is_send=true end function setHeadImage(self)local quality=self.data.quality local dress_id=self.data.dress_id
self:_removeHeadImage()local avatar_id=self.data.avatar_id or 0 local title_id=self.data.title_id self.headImage=HeadIcon:new()
local t_data={utid=self.data.utid,size=80,quality=quality,fashionId=dress_id,frameId=avatar_id,title_id=title_id,
}self.headImage:setData(t_data)self.headIcon:addChild(self.headImage)end
function _removeHeadImage(self)if self.headImage then self.headImage:removeFromParentAndCleanup(true)self.headImage=nil
end end function clearData(self)self:_removeHeadImage()end
function headHanlder(self)if self.proxy.rankTabIndex==1 then self.enterProxy:openMapLegionInfo(self.data)
elseif self.proxy.rankTabIndex==2 then self.userData=g.mainData_TM.superMapMapData.userData self.userSelfInfo=self.userData:getSelfInfo()
local frienddata=self.proxy:getFriendMoreData(self.contentIndex)if self.userSelfInfo.BaseUserInfo.Uid==frienddata.cg_uid then
return end g.moduleManager.open(g.panelNameConst_TM.superMapRanklistInfoPanel,frienddata)else self.enterProxy:openMapLegionInfo(self.data)
end end function onGetFormation(self,ret,args,callback)local heroFormationInfo=HeroFormationInfo:new()
heroFormationInfo:init(ret)FormationProxy:ins().heroFormationInfo=heroFormationInfo g.moduleManager.open(g.sceneNameConst_TM.formationSceneOther,{["ban_touch_all"]=true},true)
if(callback)then callback()end end
function setSelected(self)self._img_choose:setVisible(true)self._img_bg:setTouchEnabled(false)end
function cancelSelected(self)self._img_choose:setVisible(false)self._img_bg:setTouchEnabled(true)end
function bgHandler(self,not_play_sound)if not self.data then return end local show_hero=true if self.data.cg_uid then
sendNotification(g.noteConst_TM.RANKLIST_SELECTED_USER,self.data)else if self.proxy.rankTabIndex==1 or self.proxy.rankTabIndex==3 then
if self.data.cross_guild_id then self.proxy:onSendGetGuildLeaderInfo(self.data.cross_guild_id)end end end
if not not_play_sound then AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)end local noter={}
noter["rank"]=self.contentIndex sendNotification(g.noteConst_TM.NOTE_RANKLIST_SELECTED,noter)end
function createTabSound(self)local t={}t["Image_iconBg"]=g.soundConst.SOUND_UI_NORMAL_CLICK return t end
function createEventTable(self)local t={}t["Image_iconBg"]=function()self:headHanlder()end t["Image_bg"]=function()self:bgHandler()end
return t end function getGuideBtn(self)return self._btn_praise end
function regGuideNextStepCb(self,cb)self._nextStepGuideCb=cb end
function guideNextStep(self)if self._nextStepGuideCb~=nil then self._nextStepGuideCb()self._nextStepGuideCb=nil
end end
end end,true)
_R("game/game_TM/modules_TM/superMap/mapView/cells/SuperMapRanklistTabCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapProxy=_RT"superMap.SuperMapProxy"
_B(_M,"ctor",4616,"init",6387,"setSelected",3787,"cancelSelected",3788,"setData",4316)
_BT(_M,"btnHandler",2955)
_B(_M,"createEventTable",2629,"createTabSound",1958) end)
_R("game/game_TM/modules_TM/superMap/mapView/cells/SuperMapRewardViewBtnCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapProxy=_RT"superMap.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRewardViewItemCell=_RT"superMap.mapView.cells.SuperMapRewardViewItemCell"
function ctor(a)
super.ctor(a)
a.proxy=SuperMapProxy:ins()
a:initLayout()
end
function createEventTable(a)
local b={}
b["Button_tab"]=function()
a:bgHandler()
end
return b
end
function createTabSound(a)
local b={}
b["Button_tab"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_reward_cell2_tm")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.Button_tab=a.panel:getUIByName("Button_tab")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c)
super.setData(a,b,c)
a.Button_tab:setTitleText(c)
a.index=c
a.Button_tab:setTouchEnabled(a.proxy.rewardTabIndex~=a.index)
a.Button_tab:setBright(a.proxy.rewardTabIndex~=a.index)
end
function bgHandler(a)
local b={}
b=a.index
a.proxy.rewardTabIndex=a.index
sendNotification(g.superMapConst_TM.CC_NOTE_SELECT_TAB,b)
end end)
_R("game/game_TM/modules_TM/superMap/mapView/cells/SuperMapRewardViewCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapProxy=_RT"superMap.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRewardViewItemCell=_RT"traderShop.cell.TraderShopGiftItem"
_B(_M,"ctor",3058)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_reward_cell_tm")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
end
function setData(a,b,c)
super.setData(a,b,c)
a.rankIndex=c
local d=a.data["reward"..a.proxy.rewardTabIndex]
a._listViewAdapter:resetData(d)
a:_refreshContent()
end
function initList(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_reward,nil,60,5,1,60,0)
a._listViewAdapter:regCellCreater(a._cellBenefitCreater,a)
end
_B(_M,"_cellBenefitCreater",4097)
function _refreshContent(a)
local b=nil
local c=nil
if not a.data["rankShow"][2]then
a.rankStr=string.format(lang("armRecuit_5"),a.data["rankShow"][1])
else
a.rankStr=string.format(lang("world_team_4"),a.data["rankShow"][1],a.data["rankShow"][2])
end
a.Label_place_num:setText(a.rankStr)
end end)
_R("game/game_TM/modules_TM/superMap/mapView/cells/SuperMapTaskCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapProxy=_RT"superMap.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRewardViewItemCell=_RT"superMap.mapView.cells.SuperMapRewardViewItemCell"
_B(_M,"ctor",3059)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_task_cell_tm")
a:addChild(a.panel)
a.Button_battle=a.panel:getUIByName("Button_battle")
a.Label_geren_name=a.panel:getUIByName("Label_geren_name")
a.Label_zhanli=a.panel:getUIByName("Label_zhanli")
a.ListView_reward=a.panel:getUIByName("ListView_reward")
a.Image_received=a.panel:getUIByName("Image_received")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",6974,"initList",4838,"_cellBenefitCreater",4097)
_BT(_M,"createTabEvent",6469)
_B(_M,"createTabSound",1316,"setBtnState",7337) end)
_R("game/game_TM/modules_TM/superMap/mapView/mapComponent/RouteFinder",function(...) module(...,_SU"BaseUI",_PS)
MAP_NPC="common/qimaxiaobing_wu"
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
c={"qimaxiaobing_wu","clanContend_xjdian2"}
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
_R("game/game_TM/modules_TM/superMap/mapView/mapComponent/SuperMapBtnsItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapProxy=_RT"superMap.SuperMapProxy"
SuperMapTimeUtil=_RT"superMap.enterView.SuperMapTimeUtil"
SuperMapConst=require("game.game_TM.consts_TM.SuperMapConst")
_B(_M,"createInstance",239,"dispose",973,"ctor",5091)
_BT(_M,"_addNoter",1466,"_removeNoter",2830)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fight_main_cell1_tm")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.sx,a.sy=a:getPosition()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_BT(_M,"setTaskRpState",1627)
_B(_M,"setCurPhase",6297)
function createTabEvent(a)
local b={}
b["Button_buzhen"]=function(...)g.moduleManager.open(g.sceneNameConst_TM.formationScene,nil,true)end
b["Button_paihang"]=function(...)g.moduleManager.open(g.panelNameConst_TM.superMapRankPanel)end
b["Button_zhanbao"]=function(...)g.moduleManager.open(g.panelNameConst_TM.superMapFightReportTeamPanel)end
b["Button_jiangli"]=function(...)g.moduleManager.open(g.panelNameConst_TM.superMapRewardViewPanel)end
b["Button_guize"]=function(...)g.moduleManager.open(g.panelNameConst_TM.introductionPanel,148)end
b["Button_task"]=function(...)g.moduleManager.open(g.panelNameConst_TM.superMapTaskPanel)end
return b
end
_B(_M,"createTabSound",5609,"isShow",1343,"moveHide",6291) end)
_R("game/game_TM/modules_TM/superMap/mapView/mapComponent/SuperMapBuilderEffectCpt",function(...) module(...,_SU"BaseUI",_PS)
SuperMapBuildEffectCell=_RT"superMap.mapView.cells.SuperMapBuildEffectCell"
SuperMapBarrierEffectCell=_RT"superMap.mapView.cells.SuperMapBarrierEffectCell"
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
elseif d:isShowEffect()then
local j={
item=c,
}
local k=SuperMapBarrierEffectCell:new()
k:setData(j)
local l=c:getTileObjectDto()
local m=a.smTiledMapIns:getMap():convertCoorGToP(l.mapCoorDto.coor,ccp(0,0),true)
if not m then
m=ccp(c:getPosition())
end
local n=k:getSize()
k:setPosition(ccp(m.x-n.width/2,m.y))
a:addChild(k)
a.effectNodes[b]=k
end
end
end
function onMapScaling(a,b,c)
for d,e in pairs(a.effectNodes)do
if e and e["onMapScaling"]then
e:onMapScaling(b,c)
end
end
end
_B(_M,"clearEffectNodes",3982,"dispose",977) end)
_R("game/game_TM/modules_TM/superMap/mapView/mapComponent/SuperMapChatItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapConst=require("game.game_TM.consts_TM.SuperMapConst")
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
_BT(_M,"dispose",1747,"ctor",7137)
_B(_M,"setCurPhase",3649)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fight_main_cell4_tm")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.sx,a.sy=a:getPosition()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"onReceiveMainMSG",5712,"setChatInfo",6872,"setMessage",8009)
function createTabEvent(a)
local b={}
b["Image_liaotian_bg"]=function()g.moduleManager.open(g.panelNameConst.chatPanel,{channel=g.chatConst.CHAT_TAB_TIMEMACHINE})end
return b
end
_B(_M,"createTabSound",1989,"isShow",1343,"moveHide",6294) end)
_R("game/game_TM/modules_TM/superMap/mapView/mapComponent/SuperMapPriceItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapConst=require("game.game_TM.consts_TM.SuperMapConst")
_B(_M,"createInstance",239,"dispose",1686,"ctor",5597)
_BT(_M,"addNoter",1458,"removeNoter",2827)
function addBindSetter(a)
regNotification(g.superMapConst_TM.CC_PUSH_USER_ENERGY_CHANGE,a._energyChange,a)
g.mainData_TM.userdata:bindSetter("copper",a._goldChange,a)
regNotification(g.noteConst_TM.BAG_DATA_CHANGE,a._itemChange,a)
end
function unbindSetter(a)
removeNotification(g.superMapConst_TM.CC_PUSH_USER_ENERGY_CHANGE,a)
g.mainData_TM.userdata:unbindSetter("copper",a)
removeNotification(g.noteConst_TM.BAG_DATA_CHANGE,a)
end
function _goldChange(a)
local b=g.mainData_TM.userdata.copper
a["Label_ziyuan2"]:setText(g.util.convertNumToShortStr(b))
end
_B(_M,"_itemChange",3515)
_BT(_M,"getNumByTempId",4549)
_B(_M,"setCurPhase",4415)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fight_main_cell2_tm")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.sx,a.sy=a:getPosition()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_BT(_M,"_energyChange",6506)
function createTabEvent(a)
local b={}
b["Button_jia1"]=function(...)g.moduleManager.open(g.panelNameConst_TM.buyItemPopupPanel,{id=22102})end
b["Button_jia3"]=function(...)g.moduleManager.open(g.panelNameConst_TM.superMapDirectRechargePanel)end
return b
end
function createTabSound(a)
local b={}
b["Button_jia1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_jia3"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"isShow",1343,"moveHide",6292)
_BT(_M,"setReNodeState",1624) end)
_R("game/game_TM/modules_TM/superMap/mapView/mapComponent/SuperMapRanklistSelfNormalItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapProxy=_RT"superMap.SuperMapProxy"
HeadIcon=_RU"headIcon.headIcon"
_data=nil
_type=nil
_proxy=nil
_B(_M,"dispose",2514,"removeNoter",2,"addNoter",2,"ctor",3057,"initLayout",8222,"setData",2317) _BT(_M,"updateView",8375)
_BT(_M,"setHeadImage",7307)
_B(_M,"removeHeadImage",2230,"createInstance",239) end)
_R("game/game_TM/modules_TM/superMap/mapView/mapComponent/SuperMapReviveItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapMapProxy=_RT"superMap.mapView.mapProxy.SuperMapMapProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
SuperMapConst=require("game.game_TM.consts_TM.SuperMapConst")
_B(_M,"createInstance",239,"dispose",998,"ctor",5570)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fight_main_cell3_tm")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.sx,a.sy=a:getPosition()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_fuhuo_time:setText("00,00,00")
end
_BT(_M,"setData",7879)
_B(_M,"addTime",5811,"_lessTimerChangeFunc",1051,"_lessTimerComplete",168,"removeTime",2120)
_BT(_M,"createTabEvent",6393,"userRevive",640)
_B(_M,"createTabSound",1321,"setCurPhase",519) end)
_R("game/game_TM/modules_TM/superMap/mapView/mapComponent/SuperMapSamllMapItem",function(...) module(...,_SU"BaseUI",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
SuperMapMapProxy=_RT"superMap.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"createInstance",239,"dispose",1690)
_BT(_M,"ctor",7378)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_samll_map_cell1_tm")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_BT(_M,"addNoter",1469,"removeNoter",2832,"initData",4243)
_B(_M,"addTime",5813,"_lessTimerChangeFunc",3094,"_lessTimerComplete",168,"removeTime",2120,"isShow",2864)
_BT(_M,"marchSpeedUpHandler",2239)
_B(_M,"setData",7599)
_BT(_M,"resetUItype1",7924,"resetUItype2",8112,"resetUItype3",7601,"resetUItype4",7531,"resetUItype5",7076)
_B(_M,"createTabEvent",2755,"createTabSound",1959) end)
_R("game/game_TM/modules_TM/superMap/mapView/mapComponent/SuperMapTimeItem",function(...) module(...,_SU"BaseUI",_PS)
SuperMapConst=require("game.game_TM.consts_TM.SuperMapConst")
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
_B(_M,"createInstance",239,"dispose",998,"ctor",1754)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fight_main_cell5_tm")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.sx,a.sy=a:getPosition()
a.timeNumber=g.baseNumberImage:new(g.numberImageConst.LV_BIG_TYPE,0)
a.timeNumber:setAnchorPoint(CCPoint(0.5,0.5))
a.timeNumber:setScale(1.2)
a.Panel_moshi_time:addChild(a.timeNumber)
end
_B(_M,"setCurPhase",7916,"moshiTipsShow",7954,"showStartTimeTips",2461,"showEndTimeTips",2460,"addTime",5812,"_lessTimerChangeFunc",6217,"_lessTimerComplete",168,"removeTime",2120)
_BT(_M,"setWatchFightStateShow",6753)
_B(_M,"isShow",1343,"moveHide",6293) end)
_R("game/game_TM/modules_TM/superMap/mapView/mapComponent/SuperMapVictoryTipsItem",function(...) module(...,_SU"BaseUI",_PS)HeadIcon=require"ui.headIcon.headIcon"
_B(_M,"dispose",2531,"ctor",4856,"loadRes",213,"removeRes",214)
_BT(_M,"addNoter",1468,"removeNoter",869,"battleEndPaly",6950)
function initLayout(a)a.panel=g.baseJsonUI:new"UI_clanContend_win_tishi_tm"a:addChild(a.panel)a:initWidgetVariables(a.panel)a.Image_bg:setVisible(false)end
_B(_M,"palyNext",4450)
_BT(_M,"setInfoData",7685)
_B(_M,"_removeHeadImage",4448,"getHeadImageByData",5663,"setHeadImage",6160,"palyEffect",7257,"createInstance",239) end)
_R("game/game_TM/modules_TM/superMap/mapView/mapData/SuperMapMapData",function(...) module(...,_SC"BindableData",_PS)
SuperMapUsersData=_RT"superMap.mapView.mapData.SuperMapUsersData"
SuperMapItemsData=_RT"superMap.mapView.mapData.SuperMapItemsData"
SuperMapGuildsData=_RT"superMap.mapView.mapData.SuperMapGuildsData"
BaseGuildInfoDto=_RT"superMap.mapView.mapDto.base.BaseGuildInfoDto"
GiftDto=_RT"superMap.mapView.mapDto.giftDto.GiftDto"
SuperMapNetwork=_RT("superMap.SuperMapNetwork"):ins()
_B(_M,"ctor",1619,"toString",24)
_BT(_M,"getOpenSwitchEnums",687)
_B(_M,"isFunctionOpen",8,"methodName",13,"methodArgs",2)
_BT(_M,"regPush",4900,"unRegPush",2335)
_B(_M,"setLoginRet",581)
_BT(_M,"onPushAllData",2471,"onPushBuyGuildGift",7806)
_B(_M,"_parseUserData",5086,"_parseBuilderData",4130,"_parseGuildInfo",1833,"getItemsData",77,"getUserData",97,"dispose",1003) _BT(_M,"parseData",7017) end)
_R("game/game_TM/modules_TM/superMap/mapView/mapProxy/SuperMapMapProxy",function(...) module(...,_SC"BaseProxy_TM",_PS)
SuperMapNetwork=_RT"superMap.SuperMapNetwork"
_ins=nil
_B(_M,"ins",951)
_BT(_M,"ctor",4062)
_B(_M,"loginSuperMap",1246)
function getHostInfo(a)
local b=function(b,c)
a:loginConnect(b)
end
g.network:sendMsg("tmCrossGuildWar.getHostInfo",b)
end
_B(_M,"loginConnect",3949)
function login(a)
if(a.login_result)then
local b=function(b,c)
a.loginCbFun(b,c)
end
local c=g.mainData_TM.userdata.server_id
local d=g.mainData_TM.userdata.pid
a.network:sendMsg("tmCrossGuildWar.login",b,{c,d})
else
g.alertSuspend:showAlert(lang("login_14"))
end
end
_B(_M,"toString",4)
function essentialData(a)return{g.mainData_TM.superMapMapData}end
_BT(_M,"sendEnterMap",5823)
function sendReceiveGuildGift(a,b,c,d)
local e={b,c}
g.network:sendMsg(
g.netConst_TM.CS_CROSSGUILDWAR_RECVGUILDGIFT,
function(a,e)
if a=="ok"then
g.mainData_TM.superMapData:setGainSt(b,c)
local f=g.databaseManager_TM.directRechargReader:getRowById(b)
local h=f.free_reward
g.rewardManager_TM:addRewardsByFixTb(h,false)
g.moduleManager.open(g.panelNameConst_TM.gainItemListInfoPanel,h)
g.mainData_TM.superMapData:refreshStage()
sendNotification(g.noteConst_TM.NOTE_CLANGIFT_DIRECT_RECHARGE_REFRESH)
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
g.network:sendMsg(
g.netConst_TM.CS_CROSSGUILDWAR_TRYBUYGUILDGIFT,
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
_BT(_M,"setMapIns",1832)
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
g.network:sendMsg("tmCrossGuildWar.getGuildBattleLog",d,{c})
end
_B(_M,"getBattleLogUserDataByUid",5119,"mergeTable",5228)
_BT(_M,"justPlay",6379,"sendLeaveMap",5464,"sendMarch",6135,"sendMarchSpeedUp",5514,"sendReborn",4941,"sendChallenge",6671,"sendRevive",4998,"sendGetMarchTime",5434,"dealRespErrCode",8168)
_B(_M,"getSmallMapScaFactor",12,"getWorldMapScaFactor",11,"getMapBoundSize",534)
_BT(_M,"getSelfBuildInfo",5746,"getMapStartPos",5639)
_B(_M,"getSelfIsFight",3328,"getItemsMapObjectsDto",1217,"getItemsData",650,"getAttackerAndDefanceQuene",7090,"getBuildFightQuene",5178,"getAttackerAndDefanceQueneForThree",7266,"getBuildFightQueneForTwo",5620)
_BT(_M,"getEnemyAttackInfo",7753,"getWarSituationInfo",6781,"_gwusWatch",2281,"_gwusMarch",2280,"_gwusDead",2282,"_gwusDefAtk",2283,"_gwusGameOver",2281)
_B(_M,"setAutoBattle",580,"setAutoCombat",572)
function getAutoCombat(a)return a.autoCombat end
_B(_M,"autoAttackHandler",4768,"setPersonFightInfoData",7009,"getPersonFightInfoByUid",2783,"setAutoAttackItemData",1525)
_BT(_M,"checkIsAttack",8131)
function getAutoCombat(a)return a.isAutoBattle and a.autoCombat end
_BT(_M,"isSameGuildForAttackQuene",5980) end)
_R("game/game_TM/modules_TM/superMap/mapView/maps/SuperMapSmallMapView",function(...) module(...,_SM"superMap.mapView.maps.SuperMapSmallMapView",_PS)
SuperMapMapProxy=_RT"superMap.mapView.mapProxy.SuperMapMapProxy"
SuperMapSamllMapItem=_RT"superMap.mapView.mapComponent.SuperMapSamllMapItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapHeroIconCell=_RT"superMap.mapView.cells.SuperMapHeroIconCell"
function dispose(a)
if a._listView_heroAdapter then
a._listView_heroAdapter:dispose()
a._listView_heroAdapter=nil
end
super.dispose(a)
end
function createTabEvent(a)
local b=super.createTabEvent(a)
b["Image_hero"]=function(...)
a.isOpenHero=not a.isOpenHero
a:openHero(a.isOpenHero)
a.heroSwitch=not a.heroSwitch
a.Image_hero_xiala1:setVisible(not a.heroSwitch)
a.Image_hero_shouqi1:setVisible(a.heroSwitch)
end
b["Button_shuoming"]=function(...)
local b=a.Panel_shuoming:isVisible()
a.Panel_shuoming:setVisible(not b)
end
return b
end
function createTabSound(a)
local b=super.createTabSound(a)
b["Image_hero"]=70
b["Button_shuoming"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_samll_map_tm")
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
a.Panel_hero=a.panel:getUIByName("Panel_hero")
a.Image_hero=a.panel:getUIByName("Image_hero")
a.Panel_heroShow=a.panel:getUIByName("Panel_heroShow")
a.Image_hero_xiala1=a.panel:getUIByName("Image_hero_xiala1")
a.Image_hero_shouqi1=a.panel:getUIByName("Image_hero_shouqi1")
a.heroX,a.heroY=a.Panel_hero:getPosition()
a.Panel_heroShow:setVisible(false)
a.heroSwitch=false
a.Image_hero_xiala1:setVisible(not a.heroSwitch)
a.Image_hero_shouqi1:setVisible(a.heroSwitch)
a.ListView_hero=a.panel:getUIByName("ListView_hero")
a.ListView_tianfu=a.panel:getUIByName("ListView_tianfu")
a.Panel_shuoming=a.panel:getUIByName("Panel_shuoming")
a.Panel_shuoming:setVisible(false)
a._listView_heroAdapter=ListViewWithBaseCellAdapter:new()
a._listView_heroAdapter:regUI(a.ListView_hero,SuperMapHeroIconCell,60,5,1,60,0)
local b=g.databaseManager.clanContendReader:getRowById(1)
a._listView_heroAdapter:resetData(b.choose_hero)
a:createTalentAttribute(b.hero_buff)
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
function createTalentAttribute(a,b)
local c=Layout:create()
local d=0
for e,f in ipairs(b)do
local h=g.databaseManager.herogiftReader:getRowById(f)
local i=CCLabelTTF:create("","",20)
i:setFontSize(20)
i:setHorizontalAlignment(kCCTextAlignmentLeft)
i:ignoreAnchorPointForPosition(false)
i:setColor(ccc3(191,162,117))
i:setAnchorPoint(CCPoint(0,0))
i:setDimensions(CCSizeMake(290,0))
i:setString(string.format("%s:%s",h.name,h.des))
c:addNode(i)
i:setPositionY(d+5)
d=d+i:getContentSize().height+5
end
c:setSize(CCSize(a.Panel_shuoming:getSize().width,d))
a.ListView_tianfu:pushBackCustomItem(c)
end
function battleBeginHandler(a,b)
local c=a.userdata:getSelfBaseUserWarInfo()
local d=c.State
if d~=g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK then
return
end
if d==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK and a.proxy:getSelfIsFight()then
local e=b.data
if e.AtkUid==a.userSelfInfo.BaseUserInfo.Uid or e.DefUid==a.userSelfInfo.BaseUserInfo.Uid then
local f=a:gwusFight(e)
if f.type==1 or f.type==2 or f.type==3 or f.type==4 or f.type==5 then
a.zkHeight=a.zkHeight+65
end
a.infoItem2:setData(f)
end
end
end
function openSmallMap(a,b)
local c=((b)and{1}or{0})[1]
a.Panel_small_map:setScaleY(c)
if b then
local d=a.Panel_small_map:getContentSize()
a.Image_zhankuang:setPositionY(a.zky1-d.height-10)
a.Panel_info:setPositionY(a.zky1-d.height-10)
if a.isOpenZK then
a.Panel_hero:setPositionY(a.heroY-d.height-a.zkHeight-10)
else
a.Panel_hero:setPositionY(a.heroY-d.height-10)
end
else
a.Image_zhankuang:setPosition(ccp(a.zkx1,a.zky1))
a.Panel_info:setPositionY(a.zky1)
if a.isOpenZK then
a.Panel_hero:setPositionY(a.heroY-a.zkHeight-10)
else
a.Panel_hero:setPositionY(a.heroY)
end
end
end
function refreshItem(a)
a.zkHeight=0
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
if c.type==1 or c.type==2 or c.type==3 or c.type==4 or c.type==5 then
a.zkHeight=a.zkHeight+65
end
a.infoItem1:setData(c)
a.infoItem2:setPositionY(-110)
a.infoItem1:setVisible(true)
else
a.infoItem1:setVisible(false)
a.infoItem1:setData({type=0})
a.infoItem2:setPositionY(-55)
end
if not a.proxy:getSelfIsFight()then
local d=a.proxy:getWarSituationInfo()
if d.type==1 or d.type==2 or d.type==3 or d.type==4 or d.type==5 then
a.zkHeight=a.zkHeight+65
end
a.infoItem2:setData(d)
end
if a.curFreeReviveNum==a.userSelfInfo.FreeReviveNum then return end
local e=a.configData["free_life"]-a.userSelfInfo.FreeReviveNum
a.Label_schedule:setText(string.format("%s/%s",e,a.configData["free_life"]))
a.curFreeReviveNum=a.userSelfInfo.FreeReviveNum
end
function openZhankuang(a,b)
a.Panel_info:setVisible(b)
if b then
if a.isOpenMap then
local c=a.Panel_small_map:getContentSize()
a.Image_zhankuang:setPositionY(a.zky1-c.height-10)
a.Panel_info:setPositionY(a.zky1-c.height-10)
a.Panel_hero:setPositionY(a.heroY-c.height-a.zkHeight-10)
else
a.Panel_hero:setPositionY(a.heroY-a.zkHeight)
end
else
if a.isOpenMap then
local d=a.Panel_small_map:getContentSize()
a.Panel_hero:setPositionY(a.heroY-d.height-10)
else
a.Image_zhankuang:setPosition(ccp(a.zkx1,a.zky1))
a.Panel_info:setPositionY(a.zky1)
a.Panel_hero:setPositionY(a.heroY)
end
end
end
function openHero(a,b)
a.Panel_heroShow:setVisible(b)
local c=0
if a.isOpenMap then
local d=a.Panel_small_map:getContentSize()
c=c+d.height+10
end
if a.isOpenZK then
c=c+a.zkHeight
end
a.Panel_hero:setPositionY(a.heroY-c)
end end)
_R("game/game_TM/modules_TM/superMap/mapView/maps/SuperMapTiledMap",function(...) module(...,_SM"superMap.mapView.maps.SuperMapTiledMap",_PS)
SuperMapUtil=_RT"superMap.mapView.mapUtil.SuperMapUtil"
SuperMapProxy=_RT"superMap.SuperMapProxy"
SuperMapItemFactory=_RT("superMap.mapView.mapItems.factory.SuperMapItemFactory"):ins()
RouteFinder=_RT"superMap.mapView.mapComponent.RouteFinder"
SuperMapTileColorCpt=_RT"superMap.mapView.mapComponent.SuperMapTileColorCpt"
SuperMapBuilderEffectCpt=_RT"superMap.mapView.mapComponent.SuperMapBuilderEffectCpt"
SuperMapItemInfoCpt=_RT"superMap.mapView.mapComponent.SuperMapItemInfoCpt"
TileObjectDto=_RU"tiledMap.mapDto.mapDtoAdapter.TileObjectTmDto"
MapObjectsDto=_RU"tiledMap.mapDto.MapObjectsDto"
_B(_M,"_initMapObjectsDto",7712) end)
_R("game/game_TM/modules_TM/superMap/mapView/panels/SuperMapClickBuildingInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapClickBuildingInfoCell=_RT"superMap.mapView.cells.SuperMapClickBuildingInfoCell"
SuperMapClickBuildingBattleCell=_RT"superMap.mapView.cells.SuperMapClickBuildingBattleCell"
SuperMapMapProxy=_RT"superMap.mapView.mapProxy.SuperMapMapProxy"
_BT(_M,"ctor",5339,"getName",475,"addNoter",6595,"removeNoter",7501,"initData",6404)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_click_build_duilie_tm")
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
local e=g.databaseManager_TM.superMapCityReader:getRowById(a.itemData.BuildId)
a.Label_weizhi_title:setText(e.city_name)
end
_B(_M,"tabsHandler",7348,"initList",4833,"_battleCellBenefitCreater",4091,"_cellBenefitCreater",4092,"gotoBattleList",1692,"refreshAllQuene",614)
_BT(_M,"dispose",4152) end)
_R("game/game_TM/modules_TM/superMap/mapView/panels/SuperMapClickBuildingPanel_2",function()return function(...)
module(...,seeall("ui.BasePanel"),package.seeall)LessTimeLabelAdapter=require("ui.LessTimeLabelAdapter")
SuperMapMapProxy=require("game.game_TM.modules_TM.superMap.mapView.mapProxy.SuperMapMapProxy")
ListViewWithBaseCellAdapter=require("ui.ListViewWithBaseCellAdapter")SuperMapClickBuildingCell_1=require("game.game_TM.modules_TM.superMap.mapView.cells.SuperMapClickBuildingCell1_2")
SuperMapClickBuildingCell_2=require("game.game_TM.modules_TM.superMap.mapView.cells.SuperMapClickBuildingCell2_2")
function ctor(self,options,data)super.ctor(self,options,data)self._proxy=SuperMapMapProxy:ins()self:initData(data)
self:initLayout()self:addNoter()self:setOutSideClose(true,true,true)sendNotification(g.superMapConst_TM.CC_HIDE_MAP_ITEMS,false)
end function addNoter(self)regNotification(g.superMapConst_TM.CC_PUSH_BUILD_GUILD_CHANGE,self.refreshAllQuene,self)
regNotification(g.superMapConst_TM.CC_PUSH_USER_STATE_CHANGE,self.refreshAllQuene,self)regNotification(g.superMapConst_TM.CC_PUSH_BUILD_BATTLE_BEGIN,self.battleBegin,self)
regNotification(g.superMapConst_TM.CC_PUSH_BUILD_BATTLE_END,self.refreshAllQuene,self)regNotification(g.superMapConst_TM.CC_PUSH_ENTER_MAP,self.refreshAllQuene,self)
regNotification(g.superMapConst_TM.CC_PUSH_USER_POS_CHANGE,self.setButtonState,self)regNotification(g.superMapConst_TM.CC_PUSH_BUILD_HP_CHANGE,self.updateBlood,self)
regNotification(g.superMapConst_TM.CC_NOTE_GOTO_BATTLE_LIST,self.gotoBattleList,self)end
function removeNoter(self)if hasNotification(g.superMapConst_TM.CC_PUSH_BUILD_GUILD_CHANGE,self)then
removeNotification(g.superMapConst_TM.CC_PUSH_BUILD_GUILD_CHANGE,self)end if hasNotification(g.superMapConst_TM.CC_PUSH_USER_STATE_CHANGE,self)then
removeNotification(g.superMapConst_TM.CC_PUSH_USER_STATE_CHANGE,self)end if hasNotification(g.superMapConst_TM.CC_PUSH_BUILD_BATTLE_BEGIN,self)then
removeNotification(g.superMapConst_TM.CC_PUSH_BUILD_BATTLE_BEGIN,self)end if hasNotification(g.superMapConst_TM.CC_PUSH_BUILD_BATTLE_END,self)then
removeNotification(g.superMapConst_TM.CC_PUSH_BUILD_BATTLE_END,self)end if hasNotification(g.superMapConst_TM.CC_PUSH_ENTER_MAP,self)then
removeNotification(g.superMapConst_TM.CC_PUSH_ENTER_MAP,self)end if hasNotification(g.superMapConst_TM.CC_PUSH_USER_POS_CHANGE,self)then
removeNotification(g.superMapConst_TM.CC_PUSH_USER_POS_CHANGE,self)end if hasNotification(g.superMapConst_TM.CC_PUSH_BUILD_HP_CHANGE,self)then
removeNotification(g.superMapConst_TM.CC_PUSH_BUILD_HP_CHANGE,self)end if hasNotification(g.superMapConst_TM.CC_NOTE_GOTO_BATTLE_LIST,self)then
removeNotification(g.superMapConst_TM.CC_NOTE_GOTO_BATTLE_LIST,self)end end
function getName(self)return g.panelNameConst_TM.superMapClickBuildingPanel_2 end
function initData(self,data)self.data=data self.userData=g.mainData_TM.superMapMapData.userData self.selfInfo=self.userData:getSelfInfo()
self.tileObjectDto=data.tileObjectDto self.itemData=data.itemData self.isConnect=data.isConnect self.baseUserWarInfo=self._proxy.userData:getSelfBaseUserWarInfo()
self.configReader=g.databaseManager_TM.clanContendReader:getRowById(1)end
function initLayout(self)self.panel=g.baseJsonUI:new("UI_clanContend_click_build2_tm")self:addWidget(self.panel)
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
local isFight,BeginTime=self._proxy:getSelfIsFight()if self.baseUserWarInfo.State==g.superMapConst_TM.EGuildWarUserState.GWUS_DEF_ATK and not isFight then
local cb=function(ret)if ret.MarchNeedSec and ret.MarchNeedSec~=0 then self.Label_time:setText(g.timeUtil:getTimeString(ret.MarchNeedSec))
end end self._proxy:sendGetMarchTime(targetBuildId,cb)end end end
function updateTime(self)local targetBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId
local currentBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId if targetBuildId==self.itemData.BuildId and self.baseUserWarInfo.State==g.superMapConst_TM.EGuildWarUserState.GWUS_MARCH then
local nowTime=g.timeManager:getServerTime()local residue_time=self.baseUserWarInfo.BaseMarch:getMarchResidue()
self:addTime(residue_time)elseif currentBuildId==self.itemData.BuildId and self.baseUserWarInfo.State==g.superMapConst_TM.EGuildWarUserState.GWUS_DEF_ATK then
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
return cell end function gotoBattleList(self,noter)local data=self.data self:close()g.moduleManager.open(g.panelNameConst_TM.superMapClickBuildingInfoPanel,{data=data,tabId=3})
end function createTabEvent(self)local tab={}tab["Panel_attack"]=function(...)local data=self.data self:close()
g.moduleManager.open(g.panelNameConst_TM.superMapClickBuildingInfoPanel,{data=data,tabId=1})end tab["Panel_defense"]=function(...)
local data=self.data self:close()g.moduleManager.open(g.panelNameConst_TM.superMapClickBuildingInfoPanel,{data=data,tabId=2})
end tab["Panel_fight"]=function(...)local data=self.data self:close()g.moduleManager.open(g.panelNameConst_TM.superMapClickBuildingInfoPanel,{data=data,tabId=3})
end tab["Button_xingjun"]=function(...)if self.isConnect==0 then g.alertSuspend:showAlert(lang("translate_3662"))
return end local isFight=self._proxy:getSelfIsFight()local targetBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId
if self.baseUserWarInfo.State==g.superMapConst_TM.EGuildWarUserState.GWUS_MARCH then if targetBuildId==self.itemData.BuildId then
g.alertSuspend:showAlert(lang("translate_3662"))return end end if not(self.baseUserWarInfo.State==g.superMapConst_TM.EGuildWarUserState.GWUS_DEF_ATK and not isFight)then
g.alertSuspend:showAlert(lang("translate_3662"))return end local cnFun=function()self:updateTime()end
self._proxy:sendMarch(self.itemData.BuildId,cnFun)end tab["Panel_touch"]=function(...)self._proxy:setAutoBattle(not self._proxy.isAutoBattle)
self:setSelectBtnState()end tab["Button_jiasu"]=function(...)if self.baseUserWarInfo.BaseMarch:isLimitMarch()then
local configReader=g.databaseManager_TM.clanContendReader:getRowById(1)local text=string.format(lang("translate_3663"),configReader.minTime_walk)
g.alertSuspend:showAlert(text)return end if not self.baseUserWarInfo.BaseMarch:isMarchCD()then local configReader=g.databaseManager_TM.clanContendReader:getRowById(1)
local walk_spend=g.mainData_TM.superMapData:getSpeedUpCost()local text=string.format(lang("translate_4393"),walk_spend)
local confirmCallback=function()if self.baseUserWarInfo.BaseMarch:isLimitMarch()then local configReader=g.databaseManager_TM.clanContendReader:getRowById(1)
local text=string.format(lang("translate_3663"),configReader.minTime_walk)g.alertSuspend:showAlert(text)
return end if not self:checkGoldNumFull(walk_spend)then return end g.util:shader(self.Button_jiasu,1,true)
local cbFun=function()g.mainData_TM.userdata:delCopper(walk_spend)self:updateTime()g.alertSuspend:showAlert(lang("translate_3665"))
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
function checkGoldNumFull(self,copper)if g.mainData_TM.userdata.copper>=copper then return true else g.alertSuspend:showAlert(lang("translate_4394"))
return false end end function isSameGuildForAttackQuene(self,guildId)local guildId=self.userData.userSelfInfo.BaseUserInfo.GuildId
for i,data in ipairs(self.attQuene)do local userOtherInfo=data.user if userOtherInfo then if guildId~=userOtherInfo.BaseUserInfo.GuildId and userOtherInfo.BaseUserWarInfo.State==g.superMapConst_TM.EGuildWarUserState.GWUS_DEF_ATK then
return false end end end return true end
function setButtonState(self)self.Button_xingjun:setVisible(false)self.Button_jiasu:setVisible(false)self.Button_attack:setVisible(false)
self.Button_cd:setVisible(false)self.Image_tipsBg:setVisible(false)local curBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId
local targetBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId if self.isConnect==0 then
self.Image_tipsBg:setVisible(true)self.Button_xingjun:setVisible(true)g.util:shader(self.Button_xingjun,1,true)
else local isFight=self._proxy:getSelfIsFight()if self.baseUserWarInfo.State==g.superMapConst_TM.EGuildWarUserState.GWUS_MARCH then
if targetBuildId==self.itemData.BuildId then if not self.baseUserWarInfo.BaseMarch:isMarchCD()and not self.baseUserWarInfo.BaseMarch:isLimitMarch()then
self.Button_jiasu:setVisible(true)self.Button_jiasu:setTouchEnabled(true)g.util:shader(self.Button_jiasu,0,true)
else self.Button_jiasu:setVisible(true)g.util:shader(self.Button_jiasu,1,true)end else self.Button_xingjun:setVisible(true)
g.util:shader(self.Button_xingjun,1,true)end elseif curBuildId==self.itemData.BuildId then local selfGuild=self.userData.userSelfInfo.BaseUserInfo.GuildId
if selfGuild~=self.itemData.GuildId then if not self.itemData:isOccupied()then if not self._proxy:getAutoCombat()and not isFight and self:isSameGuildForAttackQuene(selfGuild)and self.baseUserWarInfo.State==g.superMapConst_TM.EGuildWarUserState.GWUS_DEF_ATK then
self.Button_attack:setVisible(true)self.Button_attack:setTouchEnabled(true)g.util:shader(self.Button_attack,0,true)
else self.Button_attack:setVisible(true)g.util:shader(self.Button_attack,1,true)end else local buildid=self.itemData.BuildId
local guildId=self.itemData.GuildId local isEmpty=self.userData:isEmptyForDefendQuene(buildid,guildId)if isEmpty and not isFight and not self._proxy:getAutoCombat()then
self.Button_attack:setVisible(true)self.Button_attack:setTouchEnabled(true)g.util:shader(self.Button_attack,0,true)
else self.Button_attack:setVisible(true)g.util:shader(self.Button_attack,1,true)end end else self.Button_attack:setVisible(true)
g.util:shader(self.Button_attack,1,true)end else if self.baseUserWarInfo.State==g.superMapConst_TM.EGuildWarUserState.GWUS_DEF_ATK and not isFight then
self.Button_xingjun:setVisible(true)self.Button_xingjun:setTouchEnabled(true)g.util:shader(self.Button_xingjun,0,true)
else self.Button_xingjun:setVisible(true)g.util:shader(self.Button_xingjun,1,true)end end end end
function setSelectBtnState(self)if self._proxy.isAutoBattle then self.Image_open:setVisible(true)else
self.Image_open:setVisible(false)end end
function dispose(self)self:removeNoter()self.attack_listViewAdapter:dispose()self.defense_listViewAdapter:dispose()
self.fight_listViewAdapter:dispose()sendNotification(g.superMapConst_TM.CC_HIDE_MAP_ITEMS,true)self._proxy=nil
self:removeTime()super.dispose(self)end
end end,true)
_R("game/game_TM/modules_TM/superMap/mapView/panels/SuperMapEnemyAttackPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapEnemyAttackCell=_RT"superMap.mapView.cells.SuperMapEnemyAttackCell"
_B(_M,"dispose",1271,"ctor",4957)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_qiangdi_tm")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
end
_B(_M,"initList",4836,"_cellBenefitCreater",4093)
_BT(_M,"getName",477) end)
_R("game/game_TM/modules_TM/superMap/mapView/panels/SuperMapFightReportPersonPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapMapProxy=_RT"superMap.mapView.mapProxy.SuperMapMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapFightReportPersonCell=_RT"superMap.mapView.cells.SuperMapFightReportPersonCell"
_B(_M,"dispose",1271,"ctor",5679,"initListData",6537)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_geren_zhanbao_tm")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"initlist",4834,"cellBenefitCreater",4094,"resetData",931,"createTabEvent",533,"createTabSound",533)
_BT(_M,"getName",479) end)
_R("game/game_TM/modules_TM/superMap/mapView/panels/SuperMapFightReportTeamPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapMapProxy=_RT"superMap.mapView.mapProxy.SuperMapMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapTimeUtil=_RT"superMap.enterView.SuperMapTimeUtil"
SuperMapFightReportTeamCell=_RT"superMap.mapView.cells.SuperMapFightReportTeamCell"
_B(_M,"dispose",1271,"ctor",6510)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_juntuan_zhanbao_tm")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"initlist",4835,"cellBenefitCreater",4095,"resetList",1800,"resetData",6947,"getUserKillNum",5283,"userExListSort",6214,"createTabEvent",533,"createTabSound",37)
_BT(_M,"getName",480) end)
_R("game/game_TM/modules_TM/superMap/mapView/panels/SuperMapGameOverPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapConst=require("game.game_TM.consts_TM.SuperMapConst")
SuperMapTimeUtil=_RT"superMap.enterView.SuperMapTimeUtil"
SuperMapMapProxy=_RT"superMap.mapView.mapProxy.SuperMapMapProxy"
_B(_M,"ctor",5183)
function initLayput(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fight_main_cell6_tm")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_des:setVisible(false)
a:setBlackBg(false)
end
_BT(_M,"setData",7475,"createTabEvent",6111)
_B(_M,"backScene",2066,"createTabSound",3369)
_BT(_M,"getName",481)
_B(_M,"dispose",959) end)
_R("game/game_TM/modules_TM/superMap/mapView/panels/SuperMapMapViewPanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"dispose",2,"ctor",1762)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_world_map_tm")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabEvent",2748,"createTabSound",1920)
_BT(_M,"getName",483) end)
_R("game/game_TM/modules_TM/superMap/mapView/panels/SuperMapRankPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapProxy=_RT"superMap.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRankCell=_RT"superMap.mapView.cells.SuperMapRankCell"
SuperMapRanklistTabCell=_RT"superMap.mapView.cells.SuperMapRanklistTabCell"
SuperMapRanklistSelfNormalItem=_RT"superMap.mapView.mapComponent.SuperMapRanklistSelfNormalItem"
UIEffectUtil=_RU"UIEffectUtil"
_motion_tags=nil
_selected_index=nil
_panel_myrank_item=nil
_lst_tab_index=nil
_hero_armature=nil
_self_hero_data=nil
_note_head_icon=nil
_have_played_sound=nil
_B(_M,"dispose",7500,"clearData",3975)
_BT(_M,"ctor",7967)
_B(_M,"_dataReady",1555)
_BT(_M,"addNoter",4754,"removeNoter",3680)
_B(_M,"_initLayout",8302)
_BT(_M,"getButtonListData",6082)
_B(_M,"scrollingEvent",103,"_startMotion",4421,"updateContent",6831,"_onSelectTab",1835,"refreshrankTabIndex",2069,"refreshContent",7210,"initSelfInfo",4629,"refreshSelfData",4486,"removeHeroArmature",3191)
function updateHeroInfo(a,b)
local c=b.data
if not c then
a._have_played_sound=true
return
end
a:removeHeroArmature()
local d=c["uname"]
local e=c["level"]
local f=c["dress_id"]
local h=c["server_id"]
if h then
local i=string.format(".s%s",h%10000)
d=d..i
end
a._lb_hero_level:setText(string.format("LV.%d",e))
a._lb_hero_name:setText(d)
local j=c["quality"]
if not j or j==0 then
j=1
end
local k=ccc3(g.qualityColourConst.getColourByQualityId(j))
a._lb_hero_name:setColor(k)
a._lb_force:setText(g.util.dealNumToWanStr(c["fight_force_max"]))
local l=c["utid"]
if l then
local m=g.databaseManager_TM.heroReader:getInfoById(l)
local n=nil
local o=m["sex"]
if f then
local p=g.databaseManager_TM.fashionReader:getRowById(f)
n=p["lihui_id"][o]
else
n=m["lh_id"]
end
if n then
a._lihui_sprite=g.spineSpriteManager:getLihuiSprite(n)
a._lihui_sprite:setScale(0.7)
a._panel_hero:addChild(a._lihui_sprite)
end
if not a._have_played_sound then
local q=1008
if o==2 then
q=1010
end
a._soundId=AudioEngine.playEffectByID(q)
a._have_played_sound=true
end
end
a:setHeadImage(c)
end
_B(_M,"updateSelectIndex",4719)
function setHeadImage(a,b)
if not b then
return
end
a:clearData()
local c=b["pid"]
local d=b["utid"]
local e=b["quality"]
local f=b["dress_id"]
local h=b["avatar_id"]or 0
local i="note_ranklist_user_head"
local j="note_ranklist_head_icon"
a._note_head_icon=string.format("%s_%s_%s",j,c,d)
if not hasNotification(a._note_head_icon,a)then
regNotification(a._note_head_icon,a.addHeadHandler,a)
end
a._img_head=g.userHeadManager_TM:getUserHead(c,nil,80,80,d,a._note_head_icon,e,f)
a:addHeadImage()
a._head_frame=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,h,
nil,g.priceTypeConst.TYPE_2)
a._head_frame:setHeadFrameId(h,80)
a._head_frame:setAnchorPoint(ccp(0.5,0.5))
a._img_bg_icon:addChild(a._head_frame)
end
_B(_M,"addHeadHandler",1495,"addHeadImage",3775,"removeHeadImage",5955,"_createTabEvent",2599,"_createTabSound",1920)
_BT(_M,"getName",485) end)
_R("game/game_TM/modules_TM/superMap/mapView/panels/SuperMapRanklistInfoPanel",function(...) module(...,seeall("game.game_TM.modules_TM.friend.FriendMorePanel"),_PS)
_B(_M,"ctor",5626,"dealButton",6804)
function run(a)
super.run(a)
local b=g.util:getPlatformNameByID_2(a.friendData.server_id)
a.Label_name:setText(string.format("%s%s",a.friendData.uname,b))
a.panel:getUIByName("Label_gongHui1"):setText(lang("translate_4392"))
a.panel:getUIByName("Label_gongHui1"):setPositionX(589-22)
a.Label_fcV:setText(g.util.dealNumToWanStr(tonumber(a.friendData["fight_force"]))or lang("friend_16"))
end
function collection(a)
local b,c,d=a.friendData["server_id"],a.friendData["pid"],a.friendData["uid"]
g.network:sendMsg(g.netConst_TM.CS_RANKLIST_COLLECT_INFO,function(b,c)
g.moduleManager.open(g.panelNameConst_TM.collectionMainOtherPanel,{data=b,friendData=a.friendData})
end,{b,c})
end
function _openFormation(a)
local b,c=a.friendData["server_id"],a.friendData["pid"]
g.network:sendMsg(g.netConst_TM.CS_RANKLIST_FULL_FORMATION,function(a,b)
local c=HeroFormationInfo:new()
c:init(a)
FormationProxy:ins().heroFormationInfo=c
g.moduleManager.open(g.sceneNameConst_TM.formationSceneOther,{["ban_touch_all"]=true},true)
end,{b,c})
end
_BT(_M,"friendAtk",5799,"getName",486) end)
_R("game/game_TM/modules_TM/superMap/mapView/panels/SuperMapRewardViewPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapProxy=_RT"superMap.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRewardViewCell=_RT"superMap.mapView.cells.SuperMapRewardViewCell"
SuperMapRewardViewBtnCell=_RT"superMap.mapView.cells.SuperMapRewardViewBtnCell"
function dispose(a)
a._listViewAdapter:dispose()
a:_removeNoter()
super.dispose(a)
end
function _addNoter(a)regNotification(g.superMapConst_TM.CC_NOTE_SELECT_TAB,a._onSelectTab,a)end
function _removeNoter(a)
if hasNotification(g.superMapConst_TM.CC_NOTE_SELECT_TAB,a)then
removeNotification(g.superMapConst_TM.CC_NOTE_SELECT_TAB,a)
end
end
function ctor(a)
super.ctor(a)
a.proxy=SuperMapProxy:ins()
a._selected_index=1
a:initLayout()
a:setOutSideClose(true)
a:_addNoter()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_reward_tm")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
a.Button_clan=a.panel:getUIByName("Button_clan")
a.Button_person=a.panel:getUIByName("Button_person")
a:initBtnList()
a:initList()
a:tabsHandler()
a:refreshrankTabIndex()
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabSound(a)
local b={}
b["Button_clan"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_person"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_clan"]=function()
a._selected_index=1
a:tabsHandler()
end
b["Button_person"]=function()
a._selected_index=2
a:tabsHandler()
end
return b
end
function initBtnList(a)
a._listViewAdapter_btn=ListViewWithBaseCellAdapter:new()
a._listViewAdapter_btn:regUI(a.ListView_tabs,nil,65,5,1,40,0)
a._listViewAdapter_btn:regCellCreater(a._cellBtnCreater,a)
end
function _cellBtnCreater(a)
local b=a._listViewAdapter_btn:getCellByCellTypeFromPool("SuperMapRewardViewBtnCell")
if b~=nil then
return b
end
b=SuperMapRewardViewBtnCell:new()
b:setCellType("SuperMapRewardViewBtnCell")
return b
end
_B(_M,"initList",4837,"_cellBenefitCreater",4096)
function tabsHandler(a)
local b={3,1}
local c=a.proxy:getRewardViewDataByType(b[a._selected_index])
a._listViewAdapter:resetData(c)
local d={lang("ui_3646"),lang("number_2"),lang("number_3"),lang("number_4"),lang("number_5"),lang("number_6"),lang("number_7"),lang("number_8"),lang("number_9"),lang("translate_1230")}
a._listViewAdapter_btn:resetData(d)
a._listViewAdapter_btn:selectedIndex(a.proxy.rewardTabIndex)
a.Button_clan:setTouchEnabled(a._selected_index==2)
a.Button_clan:setBright(a._selected_index==2)
a.Button_person:setTouchEnabled(a._selected_index==1)
a.Button_person:setBright(a._selected_index==1)
end
function _onSelectTab(a,b)a.proxy.rewardTabIndex=b.data a:updateContent()end
function updateContent(a)a:refreshrankTabIndex()a:tabsHandler()end
function refreshrankTabIndex(a)a._listViewAdapter_btn:selectedIndex(a._selected_index)end
_BT(_M,"getName",487) end)
_R("game/game_TM/modules_TM/superMap/mapView/panels/SuperMapTaskPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
SuperMapProxy=_RT"superMap.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapTaskCell=_RT"superMap.mapView.cells.SuperMapTaskCell"
_B(_M,"dispose",973)
function ctor(a)
super.ctor(a)
a.proxy=SuperMapProxy:ins()
g.mainData_TM.superMapTaskData:resetState()
g.mainData_TM.superMapTaskData:initdata(function()
a:initLayout()
a:setOutSideClose(true)
a:setBtnRpState()
a:_addNoter()
end)
end
_BT(_M,"_addNoter",1465,"_removeNoter",2830)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_task_tm")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Image_bg=a.panel:getUIByName("Image_bg")
a.Image_personRed=a.panel:getUIByName("Image_personRed")
a.Button_person=a.panel:getUIByName("Button_person")
a.Image_teamRed=a.panel:getUIByName("Image_teamRed")
a.Button_team=a.panel:getUIByName("Button_team")
a.ListView_show=a.panel:getUIByName("ListView_show")
a.Button_all=a.panel:getUIByName("Button_all")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0x65,0x46,0x16),nil,ccc3(0xff,0xff,0xff),nil)
local b={}
b[a.Button_person]=function()a:tabsHandler(1)end
b[a.Button_team]=function()a:tabsHandler(2)end
local c={}
c[a.Button_person]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a.Button_team]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
a.tabButtons:setTouchBeginSoundMap(c)
a.Button_person:setTitleOffsetPosition(ccp(0,-10))
a.Button_team:setTitleOffsetPosition(ccp(0,-10))
a:initList()
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.Button_person)
a:tabsHandler(1)
local d,e=a:canGetReward()
if d[1]then
a.Image_bg:setTouchEnabled(true)
else
a.Image_bg:setTouchEnabled(false)
end
end
_B(_M,"createTabEvent",2597,"createTabSound",1313)
_BT(_M,"getAllTaskReward",6105)
_B(_M,"canGetReward",7049)
_BT(_M,"setBtnRpState",4531)
_B(_M,"setAllBtnState",5855,"initList",4839,"_cellBenefitCreater",4098,"tabsHandler",4643,"sortByPriority",7887)
_BT(_M,"getName",489) end)
_R("game/game_TM/modules_TM/superMap/mapView/panels/SuperMapClickBuildingPanel",function()return function(...)
module(...,seeall("ui.BasePanel"),package.seeall)LessTimeLabelAdapter=require("ui.LessTimeLabelAdapter")
SuperMapMapProxy=require("game.game_TM.modules_TM.superMap.mapView.mapProxy.SuperMapMapProxy")
ListViewWithBaseCellAdapter=require("ui.ListViewWithBaseCellAdapter")SuperMapClickBuildingCell_1=require("game.game_TM.modules_TM.superMap.mapView.cells.SuperMapClickBuildingCell_1")
SuperMapClickBuildingCell_2=require("game.game_TM.modules_TM.superMap.mapView.cells.SuperMapClickBuildingCell_2")
function ctor(self,options,data)super.ctor(self,options,data)self._proxy=SuperMapMapProxy:ins()self:initData(data)
self:initLayout()self:addNoter()self:setOutSideClose(true,true,true)sendNotification(g.superMapConst_TM.CC_HIDE_MAP_ITEMS,false)
end function addNoter(self)regNotification(g.superMapConst_TM.CC_PUSH_BUILD_GUILD_CHANGE,self.refreshAllQuene,self)
regNotification(g.superMapConst_TM.CC_PUSH_USER_STATE_CHANGE,self.refreshAllQuene,self)regNotification(g.superMapConst_TM.CC_PUSH_BUILD_BATTLE_BEGIN,self.battleBegin,self)
regNotification(g.superMapConst_TM.CC_PUSH_BUILD_BATTLE_END,self.refreshAllQuene,self)regNotification(g.superMapConst_TM.CC_PUSH_ENTER_MAP,self.refreshAllQuene,self)
regNotification(g.superMapConst_TM.CC_PUSH_USER_POS_CHANGE,self.setButtonState,self)regNotification(g.superMapConst_TM.CC_PUSH_BUILD_HP_CHANGE,self.updateBlood,self)
end function removeNoter(self)if hasNotification(g.superMapConst_TM.CC_PUSH_BUILD_GUILD_CHANGE,self)then
removeNotification(g.superMapConst_TM.CC_PUSH_BUILD_GUILD_CHANGE,self)end if hasNotification(g.superMapConst_TM.CC_PUSH_USER_STATE_CHANGE,self)then
removeNotification(g.superMapConst_TM.CC_PUSH_USER_STATE_CHANGE,self)end if hasNotification(g.superMapConst_TM.CC_PUSH_BUILD_BATTLE_BEGIN,self)then
removeNotification(g.superMapConst_TM.CC_PUSH_BUILD_BATTLE_BEGIN,self)end if hasNotification(g.superMapConst_TM.CC_PUSH_BUILD_BATTLE_END,self)then
removeNotification(g.superMapConst_TM.CC_PUSH_BUILD_BATTLE_END,self)end if hasNotification(g.superMapConst_TM.CC_PUSH_ENTER_MAP,self)then
removeNotification(g.superMapConst_TM.CC_PUSH_ENTER_MAP,self)end if hasNotification(g.superMapConst_TM.CC_PUSH_USER_POS_CHANGE,self)then
removeNotification(g.superMapConst_TM.CC_PUSH_USER_POS_CHANGE,self)end if hasNotification(g.superMapConst_TM.CC_PUSH_BUILD_HP_CHANGE,self)then
removeNotification(g.superMapConst_TM.CC_PUSH_BUILD_HP_CHANGE,self)end end
function getName(self)return g.panelNameConst_TM.superMapClickBuildingPanel end
function initData(self,data)self.data=data self.userData=g.mainData_TM.superMapMapData.userData self.selfInfo=self.userData:getSelfInfo()
self.tileObjectDto=data.tileObjectDto self.itemData=data.itemData self.isConnect=data.isConnect self.baseUserWarInfo=self._proxy.userData:getSelfBaseUserWarInfo()
self.configReader=g.databaseManager_TM.clanContendReader:getRowById(1)end
function initLayout(self)self.panel=g.baseJsonUI:new("UI_clanContend_click_build_tm")self:addWidget(self.panel)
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
local isFight,BeginTime=self._proxy:getSelfIsFight()if self.baseUserWarInfo.State==g.superMapConst_TM.EGuildWarUserState.GWUS_DEF_ATK and not isFight then
local cb=function(ret)if ret.MarchNeedSec and ret.MarchNeedSec~=0 then self.Label_time:setText(g.timeUtil:getTimeString(ret.MarchNeedSec))
end end self._proxy:sendGetMarchTime(targetBuildId,cb)end end end
function updateTime(self)local targetBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId
local currentBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId if targetBuildId==self.itemData.BuildId and self.baseUserWarInfo.State==g.superMapConst_TM.EGuildWarUserState.GWUS_MARCH then
local nowTime=g.timeManager:getServerTime()local residue_time=self.baseUserWarInfo.BaseMarch:getMarchResidue()
self:addTime(residue_time)elseif currentBuildId==self.itemData.BuildId and self.baseUserWarInfo.State==g.superMapConst_TM.EGuildWarUserState.GWUS_DEF_ATK then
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
return cell end function createTabEvent(self)local tab={}tab["Panel_attack"]=function(...)local data=self.data
self:close()g.moduleManager.open(g.panelNameConst_TM.superMapClickBuildingInfoPanel,{data=data,tabId=1})
end tab["Panel_defense"]=function(...)local data=self.data self:close()g.moduleManager.open(g.panelNameConst_TM.superMapClickBuildingInfoPanel,{data=data,tabId=2})
end tab["Panel_fight"]=function(...)local data=self.data self:close()g.moduleManager.open(g.panelNameConst_TM.superMapClickBuildingInfoPanel,{data=data,tabId=3})
end tab["Button_xingjun"]=function(...)if self.isConnect==0 then g.alertSuspend:showAlert(lang("translate_3662"))
return end local isFight=self._proxy:getSelfIsFight()local targetBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId
if self.baseUserWarInfo.State==g.superMapConst_TM.EGuildWarUserState.GWUS_MARCH then if targetBuildId==self.itemData.BuildId then
g.alertSuspend:showAlert(lang("translate_3662"))return end end if not(self.baseUserWarInfo.State==g.superMapConst_TM.EGuildWarUserState.GWUS_DEF_ATK and not isFight)then
g.alertSuspend:showAlert(lang("translate_3662"))return end local cnFun=function()self:updateTime()end
self._proxy:sendMarch(self.itemData.BuildId,cnFun)end tab["Panel_touch"]=function(...)self._proxy:setAutoBattle(not self._proxy.isAutoBattle)
self:setSelectBtnState()end tab["Button_jiasu"]=function(...)if self.baseUserWarInfo.BaseMarch:isLimitMarch()then
local configReader=g.databaseManager_TM.clanContendReader:getRowById(1)local text=string.format(lang("translate_3663"),configReader.minTime_walk)
g.alertSuspend:showAlert(text)return end if not self.baseUserWarInfo.BaseMarch:isMarchCD()then local walk_spend=g.mainData_TM.superMapData:getSpeedUpCost()
local text=string.format(lang("translate_4393"),walk_spend)local confirmCallback=function()if self.baseUserWarInfo.BaseMarch:isLimitMarch()then
local configReader=g.databaseManager_TM.clanContendReader:getRowById(1)local text=string.format(lang("translate_3663"),configReader.minTime_walk)
g.alertSuspend:showAlert(text)return end if not self:checkGoldNumFull(walk_spend)then return end g.util:shader(self.Button_jiasu,1,true)
local cbFun=function()g.mainData_TM.userdata:delCopper(walk_spend)self:updateTime()g.alertSuspend:showAlert(lang("translate_3665"))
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
function checkGoldNumFull(self,copper)if g.mainData_TM.userdata.copper>=copper then return true else g.alertSuspend:showAlert(lang("translate_4394"))
return false end end function isSameGuildForAttackQuene(self,guildId)local guildId=self.userData.userSelfInfo.BaseUserInfo.GuildId
for i,data in ipairs(self.attQuene)do local userOtherInfo=data.user if userOtherInfo then if guildId~=userOtherInfo.BaseUserInfo.GuildId and userOtherInfo.BaseUserWarInfo.State==g.superMapConst_TM.EGuildWarUserState.GWUS_DEF_ATK then
return false end end end return true end
function setButtonState(self)self.Button_xingjun:setVisible(false)self.Button_jiasu:setVisible(false)self.Button_attack:setVisible(false)
self.Button_cd:setVisible(false)self.Image_tipsBg:setVisible(false)local curBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId
local targetBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId if self.isConnect==0 then
self.Image_tipsBg:setVisible(true)self.Button_xingjun:setVisible(true)g.util:shader(self.Button_xingjun,1,true)
else local isFight=self._proxy:getSelfIsFight()if self.baseUserWarInfo.State==g.superMapConst_TM.EGuildWarUserState.GWUS_MARCH then
if targetBuildId==self.itemData.BuildId then if not self.baseUserWarInfo.BaseMarch:isMarchCD()and not self.baseUserWarInfo.BaseMarch:isLimitMarch()then
self.Button_jiasu:setVisible(true)self.Button_jiasu:setTouchEnabled(true)g.util:shader(self.Button_jiasu,0,true)
else self.Button_jiasu:setVisible(true)g.util:shader(self.Button_jiasu,1,true)end else self.Button_xingjun:setVisible(true)
g.util:shader(self.Button_xingjun,1,true)end elseif curBuildId==self.itemData.BuildId then local selfGuild=self.userData.userSelfInfo.BaseUserInfo.GuildId
if selfGuild~=self.itemData.GuildId then if not self.itemData:isOccupied()then if not self._proxy:getAutoCombat()and not isFight and self:isSameGuildForAttackQuene(selfGuild)and self.baseUserWarInfo.State==g.superMapConst_TM.EGuildWarUserState.GWUS_DEF_ATK then
self.Button_attack:setVisible(true)self.Button_attack:setTouchEnabled(true)g.util:shader(self.Button_attack,0,true)
else self.Button_attack:setVisible(true)g.util:shader(self.Button_attack,1,true)end else local buildid=self.itemData.BuildId
local guildId=self.itemData.GuildId local isEmpty=self.userData:isEmptyForDefendQuene(buildid,guildId)if isEmpty and not isFight and not self._proxy:getAutoCombat()then
self.Button_attack:setVisible(true)self.Button_attack:setTouchEnabled(true)g.util:shader(self.Button_attack,0,true)
else self.Button_attack:setVisible(true)g.util:shader(self.Button_attack,1,true)end end else self.Button_attack:setVisible(true)
g.util:shader(self.Button_attack,1,true)end else if self.baseUserWarInfo.State==g.superMapConst_TM.EGuildWarUserState.GWUS_DEF_ATK and not isFight then
self.Button_xingjun:setVisible(true)self.Button_xingjun:setTouchEnabled(true)g.util:shader(self.Button_xingjun,0,true)
else self.Button_xingjun:setVisible(true)g.util:shader(self.Button_xingjun,1,true)end end end end
function setSelectBtnState(self)if self._proxy.isAutoBattle then self.Image_open:setVisible(true)else
self.Image_open:setVisible(false)end end
function dispose(self)self:removeNoter()self.attack_listViewAdapter:dispose()self.defense_listViewAdapter:dispose()
self.fight_listViewAdapter:dispose()sendNotification(g.superMapConst_TM.CC_HIDE_MAP_ITEMS,true)self._proxy=nil
self:removeTime()super.dispose(self)end
end end,true)
