local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RM=_P.rm local _RU=_P.ru
_R("game/modules/superMapScuffle/mapView/panels/SuperMapMapViewPanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"dispose",2,"ctor",1762,"initLayout",4908,"createTabEvent",2748,"createTabSound",1920)
function getName(a)return g.panelNameConst.superMapScuffleMapViewPanel end end)
_R("game/modules/superMapScuffle/mapView/panels/SuperMapRandomBuildingPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapTimeUtil=_RM"superMapScuffle.enterView.SuperMapTimeUtil"
SuperMapRandomBuildingCell=_RM"superMapScuffle.mapView.cells.SuperMapRandomBuildingCell"
function dispose(a)
if hasNotification(g.superMapScuffleConst.CC_NOTE_OPEN_RANDOM_BUILD,a)then
removeNotification(g.superMapScuffleConst.CC_NOTE_OPEN_RANDOM_BUILD,a)
end
if hasNotification(g.superMapScuffleConst.CC_NOTE_CLOSE_RANDOM_BUILD,a)then
removeNotification(g.superMapScuffleConst.CC_NOTE_CLOSE_RANDOM_BUILD,a)
end
super.dispose(a)
end
function ctor(a)
super.ctor(a)
a:initLayout()
a:resetData()
a:setOutSideClose(true)
regNotification(g.superMapScuffleConst.CC_NOTE_OPEN_RANDOM_BUILD,a.resetData,a)
regNotification(g.superMapScuffleConst.CC_NOTE_CLOSE_RANDOM_BUILD,a.resetData,a)
end
function resetData(a)
local b=g.mainData.superMapScuffleMapData:getItemsData()
local c={}
for d,e in ipairs(b:getOpenRandomData())do
local f=b.mapObjectsDto:getTileObjectDtoByCityBuildId(e.BuildId)
if f:getShowOfRandomBuild()then
table.insert(c,e)
end
end
table.sort(c,function(b,c)
local d=a:getRandomTmpByBuildStartTime(b)
local e=a:getRandomTmpByBuildStartTime(c)
return d<e
end)
a._listViewAdapter:resetData(c)
end
function getRandomTmpByBuildStartTime(a,b)
local c,d=b:getRandomTmp()
local e,f,h=SuperMapTimeUtil:getcountDown()
local i=g.timeUtil:getToday0AmTimeStamp(f)
local j=i+c+d
local k=g.timeManager:getServerTime()
local l=(((j-k)>0)and{j-k}or{0})[1]
return l
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_random")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_qiangdi,nil,100,5,1,550,0)
a._listViewAdapter:regCellCreater(a._cellBenefitCreater,a)
end
function _cellBenefitCreater(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("SuperMapRandomBuildingCell")
if b~=nil then
return b
end
b=SuperMapRandomBuildingCell:new()
b:setCellType("SuperMapRandomBuildingCell")
return b
end
function getName(a)return g.panelNameConst.superMapScuffleRandomBuildingPanel end end)
_R("game/modules/superMapScuffle/mapView/panels/SuperMapRankPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapProxy=_RM"superMapScuffle.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRankCell=_RM"superMapScuffle.mapView.cells.SuperMapRankCell"
SuperMapRanklistTabCell=_RM"superMapScuffle.mapView.cells.SuperMapRanklistTabCell"
SuperMapRanklistSelfNormalItem=_RM"superMapScuffle.mapView.mapComponent.SuperMapRanklistSelfNormalItem"
UIEffectUtil=_RU"UIEffectUtil"
_motion_tags=nil
_selected_index=nil
_panel_myrank_item=nil
_lst_tab_index=nil
_hero_armature=nil
_self_hero_data=nil
_note_head_icon=nil
_have_played_sound=nil
_B(_M,"dispose",7500,"clearData",3975,"ctor",7967,"_dataReady",1555,"addNoter",4754,"removeNoter",3680,"_initLayout",8316,"getButtonListData",6082,"scrollingEvent",103,"_startMotion",4421,"updateContent",6754,"_onSelectTab",3730,"refreshrankTabIndex",2069,"refreshContent",7210,"initSelfInfo",4629,"refreshSelfData",4486,"removeHeroArmature",3191,"updateHeroInfo",8235,"updateSelectIndex",4719,"setHeadImage",7883,"addHeadHandler",1495,"addHeadImage",3775,"removeHeadImage",5955,"_createTabEvent",2599,"_createTabSound",1920)
function getName(a)return g.panelNameConst.superMapScuffleRankPanel end end)
_R("game/modules/superMapScuffle/mapView/panels/SuperMapRanklistInfoPanel",function(...) module(...,_SM"friend.FriendMorePanel",_PS)
_B(_M,"ctor",5626,"dealButton",6804,"run",6997,"collection",6418,"_openFormation",6704,"friendAtk",5799)
function getName(a)return g.panelNameConst.superMapScuffleRanklistInfoPanel end end)
_R("game/modules/superMapScuffle/mapView/panels/SuperMapRewardViewPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
SuperMapProxy=_RM"superMapScuffle.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRewardViewCell=_RM"superMapScuffle.mapView.cells.SuperMapRewardViewCell"
WEEK_REWARD_TYPE=3
MONTH_REWARD_TYPE=4
WEEK_GEREN_REWARD_TYPE=1
MONTH_GEREN_REWARD_TYPE=2
_B(_M,"dispose",1271,"ctor",3180,"initLayout",8202,"initList",4837,"_cellBenefitCreater",4096,"tabsHandler",2676)
function getName(a)return g.panelNameConst.superMapScuffleRewardViewPanel end end)
_R("game/modules/superMapScuffle/mapView/panels/SuperMapTaskPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
SuperMapProxy=_RM"superMapScuffle.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapTaskCell=_RM"superMapScuffle.mapView.cells.SuperMapTaskCell"
_B(_M,"dispose",973,"ctor",4255)
function _addNoter(a)
regNotification(g.superMapScuffleConst.CC_NOTE_MAP_TASK_RP,a.setBtnRpState,a)
end
_B(_M,"_removeNoter",2835,"initLayout",8274,"createTabEvent",2597,"createTabSound",1313,"getAllTaskReward",6105,"canGetReward",7049)
function setBtnRpState(a)
a.Image_personRed:setVisible(g.mainData.superMapScuffleTaskData:getSuperMapTaskRpStateByType(1))
a.Image_teamRed:setVisible(g.mainData.superMapScuffleTaskData:getSuperMapTaskRpStateByType(2))
a:setAllBtnState()
end
_B(_M,"setAllBtnState",5855,"initList",4839,"_cellBenefitCreater",4098,"tabsHandler",4643,"sortByPriority",7887)
function getName(a)return g.panelNameConst.superMapScuffleTaskPanel end end)
