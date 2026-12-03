local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RM=_P.rm local _RU=_P.ru
_R("game/modules/superMapBrawl/mapView/panels/SuperMapGuidePanel",function(...) module(...,_SU"BasePanel",_PS)
module(...,_SU"BasePanel",_PS)
_template=nil
_bg=nil
_lbl=nil
_endCb=nil
module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
EnterViewProxy=_RM"smallGame.enterView.EnterViewProxy"
function getName(a)return g.panelNameConst.superMapBrawlGuidePanel end
_B(_M,"addNoter",2,"removeNoter",2)
function ctor(a,b,c)
super.ctor(a)
g.mainData.superMapBrawlData.isShowGuide=false
a:dataReady()
end
_B(_M,"dataReady",2357,"loadRes",2,"removeRes",2)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_clanContend_center_war")
a:initWidgetVariables(a.panel)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setOutSideClose(true)
a:initPanel()
end
_B(_M,"createTabEvent",533,"createTabSound",533,"initPanel",2,"dispose",1684) end)
_R("game/modules/superMapBrawl/mapView/panels/SuperMapMapViewPanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"dispose",2,"ctor",1762,"initLayout",4908,"createTabEvent",2748,"createTabSound",1920)
function getName(a)return g.panelNameConst.superMapBrawlMapViewPanel end end)
_R("game/modules/superMapBrawl/mapView/panels/SuperMapRankPanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapProxy=_RM"superMapBrawl.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRankCell=_RM"superMapBrawl.mapView.cells.SuperMapRankCell"
SuperMapRanklistTabCell=_RM"superMapBrawl.mapView.cells.SuperMapRanklistTabCell"
SuperMapRanklistSelfNormalItem=_RM"superMapBrawl.mapView.mapComponent.SuperMapRanklistSelfNormalItem"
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
function getName(a)return g.panelNameConst.superMapBrawlRankPanel end end)
_R("game/modules/superMapBrawl/mapView/panels/SuperMapRanklistInfoPanel",function(...) module(...,_SM"friend.FriendMorePanel",_PS)
_B(_M,"ctor",5626,"dealButton",6804,"run",6997,"collection",6418,"_openFormation",6704,"friendAtk",5799)
function getName(a)return g.panelNameConst.superMapBrawlRanklistInfoPanel end end)
_R("game/modules/superMapBrawl/mapView/panels/SuperMapRewardViewPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
SuperMapProxy=_RM"superMapBrawl.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRewardViewCell=_RM"superMapBrawl.mapView.cells.SuperMapRewardViewCell"
WEEK_REWARD_TYPE=3
MONTH_REWARD_TYPE=4
WEEK_GEREN_REWARD_TYPE=1
MONTH_GEREN_REWARD_TYPE=2
_B(_M,"dispose",1271,"ctor",3180,"initLayout",8202,"initList",4837,"_cellBenefitCreater",4096,"tabsHandler",2676)
function getName(a)return g.panelNameConst.superMapBrawlRewardViewPanel end end)
_R("game/modules/superMapBrawl/mapView/panels/SuperMapTaskPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
SuperMapProxy=_RM"superMapBrawl.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapTaskCell=_RM"superMapBrawl.mapView.cells.SuperMapTaskCell"
_B(_M,"dispose",973,"ctor",4255,"_addNoter",1465,"_removeNoter",2830,"initLayout",8274,"createTabEvent",2597,"createTabSound",1313,"getAllTaskReward",6105,"canGetReward",7049)
function setBtnRpState(a)
a.Image_personRed:setVisible(g.mainData.superMapBrawlTaskData:getSuperMapTaskRpStateByType(1))
a.Image_teamRed:setVisible(g.mainData.superMapBrawlTaskData:getSuperMapTaskRpStateByType(2))
a:setAllBtnState()
end
_B(_M,"setAllBtnState",5855,"initList",4839,"_cellBenefitCreater",4098,"tabsHandler",4643,"sortByPriority",7887)
function getName(a)return g.panelNameConst.superMapBrawlTaskPanel end end)
_R("game/modules/superMapBrawl/mapView/panels/SuperMapTransPanel",function(...) module(...,_SU"BasePanel",_PS)
module(...,_SU"BasePanel",_PS)
LabelTyperDecorate=_RU"LabelTyperDecorate"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
_template=nil
_bg=nil
_lbl=nil
_endCb=nil
function ctor(a,b,c)
super.ctor(a,b,c)
a:_initLayout()
a._endCb=c.cb
a:_resetData(c.dto)
a:setBlackBg(nil,255)
a:addEndTimer()
end
function _initLayout(a)
a._template=g.baseJsonUI:new("UI_clanContend_dialog")
a:addWidget(a._template)
a._bg=a._template:getUIByName("Image_bg")
a.Label_time=a._template:getUIByName("Label_time")
a._lbl=LabelTyperDecorate:new()
a._lbl:regLabel(a._template:getUIByName("Label_des"),function()a:_typerEnd()end)
end
function _typerEnd(a)a:_clearTyperEndTimer()end
function addEndTimer(a)
if a._dto.totalTime and a._dto.totalTime>0 then
a.totalTime=a._dto.totalTime
a.Label_time:setText(a.totalTime)
local b=function(a,b)
return b
end
a._timeLblAdapter=LessTimeLabelAdapter:new()
local c=function()
a:_lessTimerComplete()
a:_dialogEnd()
end
a._timeLblAdapter:regInfo(a.Label_time,b,a,c,a)
a._timeLblAdapter:setLessTime(a.totalTime)
else
a:_dialogEnd()
end
end
_B(_M,"_lessTimerComplete",2120,"_clearTyperEndTimer",3195)
function _dialogEnd(a)
if a._endCb then
a._endCb()
end
a:close()
end
function _resetData(a,b)
a._dto=b
local c=a._template:getUIByName("Label_des")
c:ignoreContentAdaptWithSize(true)
c:setText(b.text)
local d=c:getContentSize()
local e=d.width+40
local f=d.height+40
c:ignoreContentAdaptWithSize(false)
c:setSize(CCSize(e,f))
a._lbl:setText(b.text)
end
function getName(a)return g.panelNameConst.superMapTransPanel end
_B(_M,"dispose",3557) end)
