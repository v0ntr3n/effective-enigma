local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RM=_P.rm local _RU=_P.ru
_R("game/modules/superMap/mapView/panels/SuperMapRankPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapProxy=_RM"superMap.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRankCell=_RM"superMap.mapView.cells.SuperMapRankCell"
SuperMapRanklistTabCell=_RM"superMap.mapView.cells.SuperMapRanklistTabCell"
SuperMapRanklistSelfNormalItem=_RM"superMap.mapView.mapComponent.SuperMapRanklistSelfNormalItem"
UIEffectUtil=_RU"UIEffectUtil"
_motion_tags=nil
_selected_index=nil
_panel_myrank_item=nil
_lst_tab_index=nil
_hero_armature=nil
_self_hero_data=nil
_note_head_icon=nil
_have_played_sound=nil
_B(_M,"dispose",7500,"clearData",3975,"ctor",7967,"_dataReady",1555,"addNoter",4754,"removeNoter",3680,"_initLayout",8302,"getButtonListData",6082,"scrollingEvent",103,"_startMotion",4421)
function updateContent(a)
local b=function()
a._selected_index=a.proxy.rankTabIndex
a:refreshrankTabIndex()
a:refreshContent();
a:refreshSelfData();
end
if a.proxy.rankTabIndex==1 then
a.proxy:getTeamRankListData(b)
elseif a.proxy.rankTabIndex==2 then
a.proxy:getPersonRankListData(b)
else
a.proxy:getTeamRankListData(b)
end
end
_B(_M,"_onSelectTab",1835,"refreshrankTabIndex",2069,"refreshContent",7210,"initSelfInfo",4629,"refreshSelfData",4486,"removeHeroArmature",3191,"updateHeroInfo",8235,"updateSelectIndex",4719,"setHeadImage",7883,"addHeadHandler",1495,"addHeadImage",3775,"removeHeadImage",5955,"_createTabEvent",2599,"_createTabSound",1920,"getName",485) end)
_R("game/modules/superMap/mapView/panels/SuperMapRanklistInfoPanel",function(...) module(...,_SM"friend.FriendMorePanel",_PS)
_B(_M,"ctor",5626,"dealButton",6804,"run",6997,"collection",6418,"_openFormation",6704,"friendAtk",5799,"getName",486) end)
_R("game/modules/superMap/mapView/panels/SuperMapRewardViewPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
SuperMapProxy=_RM"superMap.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRewardViewCell=_RM"superMap.mapView.cells.SuperMapRewardViewCell"
WEEK_REWARD_TYPE=3
MONTH_REWARD_TYPE=4
WEEK_GEREN_REWARD_TYPE=1
MONTH_GEREN_REWARD_TYPE=2
_B(_M,"dispose",1271,"ctor",3180,"initLayout",8202,"initList",4837,"_cellBenefitCreater",4096,"tabsHandler",2676,"getName",487) end)
_R("game/modules/superMap/mapView/panels/SuperMapTaskPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
SuperMapProxy=_RM"superMap.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapTaskCell=_RM"superMap.mapView.cells.SuperMapTaskCell"
_B(_M,"dispose",973,"ctor",4255,"_addNoter",1465,"_removeNoter",2830,"initLayout",8274,"createTabEvent",2597,"createTabSound",1313,"getAllTaskReward",6105,"canGetReward",7049,"setBtnRpState",4531,"setAllBtnState",5855,"initList",4839,"_cellBenefitCreater",4098,"tabsHandler",4643,"sortByPriority",7887,"getName",489) end)
