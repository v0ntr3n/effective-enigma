local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/ranklist/RanklistPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RanklistNormalContentCell=_RM"ranklist.components.RanklistNormalContentCell"
RebelRankListRewardItem=_RM"rebel.rankList.RebelRankListRewardItem"
BrochureCopyRankListRewardItem=_RM"brochure.copy.BrochureCopyRankListRewardItem"
RankListFiendRewardItem=_RM"ranklist.components.RankListFiendRewardItem"
RankListFiendSumRewardItem=_RM"ranklist.components.RankListFiendSumRewardItem"
RanklistTabCell=_RM"ranklist.components.RanklistTabCell"
RanklistSelfNormalItem=_RM"ranklist.components.RanklistSelfNormalItem"
RanklistFiendItem=_RM"ranklist.components.RanklistFiendItem"
RebelRankListComp=_RM"rebel.rankList.RebelRankListComp"
BrochureCopyRankListRewardComp=_RM"brochure.copy.BrochureCopyRankListRewardComp"
RanklistProxy=_RM"ranklist.RanklistProxy"
UIEffectUtil=_RU"UIEffectUtil"
TopKingRanklistCell=_RM"topKing.rank.TopKingRanklistCell"
TopKingRankSelftem=_RM"topKing.rank.TopKingRankSelftem"
_motion_tags=nil
_selected_index=nil
_panel_myrank_item=nil
_lst_tab_index=nil
_hero_armature=nil
_self_hero_data=nil
_note_head_icon=nil
_have_played_sound=nil
function dispose(a)
if a.guide_has_zan~=true then
g.guideManager:nextStep(a._guideDto)
end
a._motion_tags=nil
a._selected_index=nil
a._lst_tab_index=nil
a._self_hero_data=nil
a._have_played_sound=nil
if a._soundId then
AudioEngine.stopEffect(a._soundId)
end
sendNotification(g.noteConst.MAIN_UI_VISIBLE,true)
if a.tabList then a.tabList:dispose()end
if a.contentList then a.contentList:dispose()end
if a._panel_myrank_item then
a._panel_myrank_item:dispose()
end
if a._list_send_server then
a._list_send_server=nil
end
a._flag_scrolling=nil
a._can_send=nil
a._panel_myrank_item=nil
a.proxy:clearData()
a:removeNoter()
a:clearData()
a:removeHeroArmature()
super.dispose(a)
g.guideManager:unregister(a)
end
_B(_M,"clearData",3975)
function ctor(a,b,c)
super.ctor(a)
a._can_send=true
a._motion_tags={}
a.proxy=RanklistProxy:ins()
a.proxy:initData()
c=c or{}
a.proxy.tabType=c[1]or g.ranklistConst.NORMAL
if c[2]then
a.proxy.tabIndex=c[2]
else
local d=nil
if g.ranklistConst.NORMAL==a.proxy.tabType then
if g.mainData.userdata.level>=g.databaseManager.currentConfigReader:getAllRankLevel()then
d=g.ranklistConst.ALL_PLATFORM
else
d=g.ranklistConst.FIGHTING
end
elseif g.ranklistConst.LEGION_COPY==a.proxy.tabType then
d=g.ranklistConst.LEGION_MEMBER_ATTACK
elseif g.ranklistConst.FIEND==a.proxy.tabType then
d=g.ranklistConst.FIEND_RANK
elseif g.ranklistConst.REBEL==a.proxy.tabType then
d=g.ranklistConst.REBEL_MAX_DAMAGE
elseif g.ranklistConst.LEGION_BATTLE==a.proxy.tabType then
d=g.ranklistConst.LEGION_BATTLE_GONGXIAN
elseif g.ranklistConst.ARENACS==a.proxy.tabType then
d=g.ranklistConst.ARENACS_PK
elseif g.ranklistConst.TOP_KING==a.proxy.tabType then
d=g.ranklistConst.KING_BENFU
elseif g.ranklistConst.ROB_GRAIN==a.proxy.tabType then
d=g.ranklistConst.ROB_GRAIN_GUILD_GRAIN
elseif g.ranklistConst.KING_ROAD==a.proxy.tabType then
d=g.ranklistConst.KING_ROAD_STAR
elseif g.ranklistConst.BROCHURE_COPY==a.proxy.tabType then
d=g.ranklistConst.BROCHURE_COPY_SCORE
elseif g.ranklistConst.WORLD_CHAMPION==a.proxy.tabType then
d=g.ranklistConst.WORLD_CHAMPION_1
end
a.proxy.tabIndex=d
end
a._selected_index=a.proxy:getActualIndex()
a._lst_tab_index=a.proxy.tabIndex
a._self_hero_data={}
a._self_hero_data["uname"]=g.mainData.userdata.uname
a._self_hero_data["level"]=g.mainData.userdata.level
a._self_hero_data["pid"]=g.pid
a._self_hero_data["utid"]=g.mainData.userdata.utid
a._self_hero_data["htid"]=g.mainData.herosData:getMajorHeroInfo()["htid"]
a._self_hero_data["fight_force_max"]=g.mainData.userdata.fc
a._self_hero_data["dress_id"]=g.mainData.userdata.dress_id
local e=g.mainData.herosData:getMajorHeroInfo()
a._self_hero_data["quality"]=e["quality"]
a.proxy:checkDataAvialable(function(...)a:_dataReady()end);
end
function _dataReady(a)
g.stat.sendStat(g.pointConst.POINT_RANKLIST)
a:addNoter()
a:_initLayout()
a:panelReady()
end
function addNoter(a)
regNotification(g.noteConst.RANKLIST_SELECT_TAB,a._onSelectTab,a)
regNotification(g.noteConst.RANKLIST_CONTENT_READY,a._updataContentSuccessed,a)
regNotification(g.noteConst.RANKLIST_SELECTED_USER,a.updateHeroInfo,a)
regNotification(g.noteConst.NOTE_RANKLISE_PRAISE,a.receivePraiseNoter,a)
regNotification(g.noteConst.NOTE_FRESH_RANKLISE_PRAISE,a.updatePraiseNum,a)
regNotification(g.noteConst.NOTE_RANKLIST_SELECTED,a.updateSelectIndex,a)
end
function removeNoter(a)
removeNotification(g.noteConst.RANKLIST_SELECT_TAB,a)
removeNotification(g.noteConst.RANKLIST_CONTENT_READY,a)
removeNotification(g.noteConst.RANKLIST_SELECTED_USER,a)
removeNotification(g.noteConst.NOTE_RANKLISE_PRAISE,a)
removeNotification(g.noteConst.NOTE_FRESH_RANKLISE_PRAISE,a)
removeNotification(g.noteConst.NOTE_RANKLIST_SELECTED,a)
end
function _initLayout(a)
sendNotification(g.noteConst.MAIN_UI_VISIBLE,false)
a.ranklistPanel=g.baseJsonUI:new("UI_rankList")
a:addWidget(a.ranklistPanel)
a.ranklistPanel:addEvent(a:_createTabEvent())
a.ranklistPanel:addTouchBeginSoundMap(a:_createTabSound())
a._panel_normal_row=a.ranklistPanel:getUIByName("Panel_normal")
a._panel_rebelreward_row=a.ranklistPanel:getUIByName("Panel_reward")
a._panel_normal_row:setVisible(false)
a._panel_rebelreward_row:setVisible(false)
local b=a.ranklistPanel:getUIByName("ListView_leftMeau")
a.tabList=ListViewWithBaseCellAdapter:new()
a.tabList:regUI(b,RanklistTabCell,160)
a.tabList:resetData(a.proxy.tabArray[a.proxy.tabType])
local c=a.ranklistPanel:getUIByName("ListView_rankList")
a.contentList=ListViewWithBaseCellAdapter:new()
if g.ranklistConst.REBEL_REWARD==a.proxy.tabIndex then
a.contentList:regUI(c,RebelRankListRewardItem,110,10)
elseif g.ranklistConst.BROCHURE_COPY_REWARD==a.proxy.tabIndex then
a.contentList:regUI(c,BrochureCopyRankListRewardItem,110,10)
elseif g.ranklistConst.FIEND_REWARD==a.proxy.tabIndex then
a.contentList:regUI(c,RankListFiendRewardItem,110,10)
elseif g.ranklistConst.FIEND_SUM_REWARD==a.proxy.tabIndex then
a.contentList:regUI(c,RankListFiendSumRewardItem,110,10)
elseif g.ranklistConst.KING_BENFU==a.proxy.tabIndex then
a.contentList:regUI(c,TopKingRanklistCell,120,10)
else
a.contentList:regUI(c,RanklistNormalContentCell,110,10)
end
a._panel_myrank=a.ranklistPanel:getUIByName("Panel_myRank")
if g.ranklistConst.TOP_KING==a.proxy.tabType then
a._panel_myrank=a.ranklistPanel:getUIByName("Panel_topKing")
end
a._img_bg_icon=a.ranklistPanel:getUIByName("Image_icon")
a._lb_hero_level=a.ranklistPanel:getUIByName("Label_level")
a._lb_hero_name=a.ranklistPanel:getUIByName("Label_name")
a._panel_hero=a.ranklistPanel:getUIByName("Panel_hero")
local d=a.ranklistPanel:getUIByName("Panel_fightNum")
local e=0
a._lb_force=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,e)
d:addChild(a._lb_force)
a._lb_force:setPosition(ccp(0,0))
a._img_bg_icon:setVisible(false)
g.util.addLabelStroke(a._lb_hero_level)
g.util.addLabelStroke(a._lb_hero_name)
a._lb_left_praise=a.ranklistPanel:getUIByName("Label_limit_number")
g.util.addLabelStroke(a._lb_left_praise)
a._lb_left_praise:setText("")
a._listview=c
a._list_send_server={}
a:refreshTabIndex()
a:updateContent()
end
_B(_M,"getButtonListData",6082)
function scrollingEvent(a,b,c)
if g.ranklistConst.NORMAL==a.proxy.tabIndex and a.proxy:getActualIndex()==g.ranklistConst.ALL_PLATFORM then
local d=a._listview:getScrollToPercentVertical()or 0
local e=a.proxy:getListOffSet()
local f=a._list_send_server[e]
if d and d>=90 and not f and a._can_send then
a._can_send=false
a._list_send_server[e]=true
local h=function(b)
for c,d in ipairs(b)do
a.contentList:addData(d)
end
a._can_send=true
end
a.proxy:sendListServer(h)
end
end
end
function updateContentList(a)
if g.ranklistConst.REBEL==a.proxy.tabType or g.ranklistConst.FIEND==a.proxy.tabType or g.ranklistConst.BROCHURE_COPY==a.proxy.tabType then
local b=a.ranklistPanel:getUIByName("ListView_rankList")
local c=false
local d=nil
if g.ranklistConst.REBEL_REWARD==a.proxy.tabIndex then
c=true
d=RebelRankListRewardItem
a:updateHeroInfo({["data"]=a._self_hero_data})
elseif g.ranklistConst.BROCHURE_COPY_REWARD==a.proxy.tabIndex then
c=true
d=BrochureCopyRankListRewardItem
a:updateHeroInfo({["data"]=a._self_hero_data})
elseif g.ranklistConst.FIEND_REWARD==a.proxy.tabIndex then
c=true
d=a.RankListFiendRewardItem
a:updateHeroInfo({["data"]=a._self_hero_data})
elseif g.ranklistConst.FIEND_SUM_REWARD==a.proxy.tabIndex then
c=true
d=a.RankListFiendSumRewardItem
a:updateHeroInfo({["data"]=a._self_hero_data})
else
if g.ranklistConst.REBEL_REWARD==a._lst_tab_index or g.ranklistConst.BROCHURE_COPY_REWARD==a._lst_tab_index or g.ranklistConst.FIEND_REWARD==a._lst_tab_index
or g.ranklistConst.FIEND_SUM_REWARD==a._lst_tab_index then
d=a.RanklistNormalContentCell
c=true
end
end
if c and d then
if a.contentList then
a.contentList:dispose()
a.contentList=nil
end
a.contentList=ListViewWithBaseCellAdapter:new()
a.contentList:regUI(b,d,110)
end
end
a._lst_tab_index=a.proxy.tabIndex
a:updatePraiseNum()
end
function _startMotion(a)
a.contentList:setTouchMovedEnabled(false)
local function b()
a.contentList:setTouchMovedEnabled(true)
local b=g.mainData.praiseData:getPraiseNumber()
local c=g.mainData.praiseData:getPraiseMaxNumber()
if g.ranklistConst.FIGHTING==a.proxy.tabIndex and(c-b)>0 then
g.guideManager:register(a)
end
end
g.motionManager:showItemsByStep(a.contentList:getShowAllCell(),b)
end
function _onSelectTab(a,b)
a.proxy.tabIndex=b.data
a._selected_index=a.proxy:getActualIndex()
a:refreshTabIndex()
a:updateContent()
end
function _updataContentSuccessed(a,b)a:refreshContent();a:refreshSelfData();end
function updateContent(a)a.proxy:updateContentByTabIndex()end
function refreshTabIndex(a)
g.guideManager:nextStep(a._guideDto)
a.contentList:setTouchMovedEnabled(true)
a.tabList:selectedIndex(a._selected_index)
end
function refreshContent(a)
a:updateContentList()
local b=a.proxy:getContentData()
a.contentList:resetData(b)
local c=1
if#b>0 then
a._img_bg_icon:setVisible(true)
a.contentList:selectedIndex(c)
else
a._img_bg_icon:setVisible(false)
a:removeHeroArmature()
end
local d=a._motion_tags[a._selected_index]
if not d then
a:_startMotion()
a._motion_tags[a._selected_index]=true
end
local e=a.contentList:getCellByIndex(c)
if e then
e:bgHandler(true)
else
a._have_played_sound=true
end
if not a._flag_scrolling then
a.contentList:regScorllViewEventCb(a.scrollingEvent,a)
a._flag_scrolling=true
end
end
function initSelfInfo(a)
local b=nil
local c=ccp(0,0)
if g.ranklistConst.TOP_KING==a.proxy.tabType then
b=TopKingRankSelftem
elseif g.ranklistConst.FIEND==a.proxy.tabType then
b=a.RanklistFiendItem
elseif g.ranklistConst.REBEL==a.proxy.tabType then
b=RebelRankListComp
elseif g.ranklistConst.BROCHURE_COPY==a.proxy.tabType then
b=BrochureCopyRankListRewardComp
else
b=a.RanklistSelfNormalItem
end
if b then
a._panel_myrank_item=b:new()
a._panel_myrank_item:setPosition(c)
a._panel_myrank:addChild(a._panel_myrank_item)
end
end
function refreshSelfData(a)
if not a._panel_myrank_item then
a:initSelfInfo()
end
if a._panel_myrank_item then
a._panel_myrank_item:setData(a.proxy.tabIndex,a.proxy:getSelfContent())
end
end
function receivePraiseNoter(a,b)
local c=b.data
if not c then
return
end
local d=c["index"]
local e=c["is_self"]
if d and d>0 then
local f=a.proxy:getContentData()
local h=f[d]
a.contentList:changeDataAtIndex(d,h)
end
if e then
a:refreshSelfData()
end
a:updatePraiseNum()
local i=g.mainData.praiseData:getPraiseNumber()
local j=g.mainData.praiseData:getPraiseMaxNumber()
if math.max(j-i,0)==0 or g.ranklistConst.WORLD_CHAMPION==a.proxy.tabType then
a:_updataContentSuccessed()
end
end
function updatePraiseNum(a)
local b=false
if g.ranklistConst.LEVEL==a.proxy.tabIndex or g.ranklistConst.FIGHTING==a.proxy.tabIndex
or g.ranklistConst.ALL_PLATFORM==a.proxy.tabIndex then
b=true
end
a._lb_left_praise:setVisible(b)
if b then
local c=g.mainData.praiseData:getPraiseNumber()
local d=g.mainData.praiseData:getPraiseMaxNumber()
local e=math.max(d-c,0)
local f=string.format("%s:%d",lang("ranklist_left_praise"),e)
a._lb_left_praise:setText(f)
end
if g.ranklistConst.WORLD_CHAMPION==a.proxy.tabType then
local h=g.mainData.worldChampionData:getPraiseNumber()
local i=g.mainData.worldChampionData:getPraiseMaxNumber()
local j=math.max(i-h,0)
local k=string.format("%s:%d",lang("ranklist_left_praise"),j)
a._lb_left_praise:setText(k)
a._lb_left_praise:setVisible(true)
end
end
_B(_M,"removeHeroArmature",3191)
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
if g.ranklistConst.WORLD_CHAMPION==a.proxy.tabType then
local j=g.util:getPlatformNameByID_2(h)
d=d..j
end
a._lb_hero_level:setText(string.format("LV.%d",e))
a._lb_hero_name:setText(d)
local k=c["quality"]
if not k or k==0 then
k=1
end
local l=ccc3(g.qualityColourConst.getColourByQualityId(k))
a._lb_hero_name:setColor(l)
a._lb_force:setText(c["fight_force_max"])
local m=c["htid"]
if m then
local n=g.databaseManager.heroReader:getInfoById(m)
local o=nil
local p=n["sex"]
if f then
local q=g.databaseManager.fashionReader:getRowById(f)
o=q["lihui_id"][p]
else
o=n["lh_id"]
end
if o then
a._lihui_sprite=g.spineSpriteManager:getLihuiSprite(o)
a._lihui_sprite:setScale(0.9)
a._panel_hero:addChild(a._lihui_sprite)
end
if not a._have_played_sound then
local r=1008
if p==2 then
r=1010
end
a._soundId=AudioEngine.playEffectByID(r)
a._have_played_sound=true
end
end
a:setHeadImage(c)
end
_B(_M,"updateSelectIndex",4719,"setHeadImage",7883,"addHeadHandler",1495,"addHeadImage",3775,"removeHeadImage",5955,"_createTabEvent",2599,"_createTabSound",1920)
function getName(a)return g.panelNameConst.ranklistPanel end
function getGuideName(a)return"RanklistPanel"end
function guideProcess(a,b)
a._guideDto=b
local c=function()
a.guide_has_zan=true
g.guideManager:nextStep(b)
a.contentList:setTouchMovedEnabled(true)
end
local d=nil
if b.subFlag==2 then
a.contentList:setTouchMovedEnabled(false)
local e=a.contentList:getCellByIndex(1)
d=e:getGuideBtn()
e:regGuideNextStepCb(c)
a:_guideLogic(d)
elseif b.subFlag==3 then
g.guideManager:nextStep(b)
end
end
_B(_M,"_guideLogic",7382,"guideClear",108) end)
_R("game/modules/ranklist/RanklistProxy",function(...) module(...,_SC"BaseProxy",_PS)
RanklistListItemDto=_RS"ranklist.RanklistListItemDto"
tabType=0
tabIndex=0
contentIndex=0
tabArray=nil
tabNameArray=nil
rankBgArray=nil
rankIconArray=nil
_guild_leader_data=nil
_cross_guild_lead_data=nil
_ins=nil
_B(_M,"ins",951)
function essentialData(a)return{g.mainData.praiseData}end
_B(_M,"ctor",1760)
function initConfig(a)
a.tabNameArray={}
a.tabNameArray[g.ranklistConst.NORMAL]={
lang("translate_2030"),
lang("ranklist_fighting"),
lang("ranklist_level"),
lang("ranklist_legion"),
lang("ranklist_copy"),
lang("ranklist_arena"),
lang("ranklist_tower"),
lang("ranklist_pass_city")
}
a.tabNameArray[g.ranklistConst.LEGION_COPY]={
lang("ranklist_legion_copy_member"),
lang("ranklist_legion_copy_all"),
lang("ranklist_legion")
}
a.tabNameArray[g.ranklistConst.FIEND]={
lang("ranklist_fiend_rank"),
lang("ranklist_fiend_sum_rank"),
lang("ranklist_rebel_max_reward"),
lang("ranklist_rebel_sum_reward")
}
a.tabNameArray[g.ranklistConst.REBEL]={
lang("ranklist_rebel_max_damage"),
lang("ranklist_rebel_damage"),
lang("ranklist_rebel_reward")
}
a.tabNameArray[g.ranklistConst.LEGION_BATTLE]={
lang("ranklist_week_gongxian")
}
a.tabNameArray[g.ranklistConst.ARENACS]={
lang("ranklist_arenacs_pk"),
lang("ranklist_arenacs_kill"),
lang("ranklist_arenacs_streak")
}
a.tabNameArray[g.ranklistConst.TOP_KING]={
lang("translate_1020"),
lang("ui_2790"),
lang("translate_1110")
}
a.tabNameArray[g.ranklistConst.ROB_GRAIN]={
lang("translate_1237")
}
a.tabNameArray[g.ranklistConst.KING_ROAD]={
lang("translate_1238")
}
a.tabNameArray[g.ranklistConst.BROCHURE_COPY]={
lang("translate_1422"),
lang("ui_9")
}
a.tabNameArray[g.ranklistConst.WORLD_CHAMPION]={
lang("ui_3604"),
lang("ui_3605"),
lang("ui_3606"),
lang("ui_3607"),
lang("ui_3608"),
lang("ui_3609")
}
a.rankBgArray={"public_bg_l2_di","public_bg_l2_di","public_bg_l2_di","public_bg_l2_di"}
a.rankIconArray={"public_icon_rank1","public_icon_rank2","public_icon_rank3"}
a.tabArray={}
a.tabArray[g.ranklistConst.NORMAL]={
g.ranklistConst.ALL_PLATFORM,
g.ranklistConst.FIGHTING,
g.ranklistConst.LEVEL,
g.ranklistConst.LEGION_FIGHTING,
g.ranklistConst.COPY,
g.ranklistConst.ARENA,
g.ranklistConst.TOWER,
g.ranklistConst.PASS_CITY,
}
a.tabArray[g.ranklistConst.LEGION_COPY]={
g.ranklistConst.LEGION_MEMBER_ATTACK,
g.ranklistConst.LEGION_ATTACK,
g.ranklistConst.LEGION_COPY_COPY
}
a.tabArray[g.ranklistConst.FIEND]={
g.ranklistConst.FIEND_RANK,
g.ranklistConst.FIEND_SUM_RANK,
g.ranklistConst.FIEND_REWARD,
g.ranklistConst.FIEND_SUM_REWARD
}
a.tabArray[g.ranklistConst.REBEL]={
g.ranklistConst.REBEL_MAX_DAMAGE,
g.ranklistConst.REBEL_DAMAGE,
g.ranklistConst.REBEL_REWARD
}
a.tabArray[g.ranklistConst.LEGION_BATTLE]={
g.ranklistConst.LEGION_BATTLE_GONGXIAN,
}
a.tabArray[g.ranklistConst.ARENACS]={
g.ranklistConst.ARENACS_PK,
g.ranklistConst.ARENACS_KILL,
g.ranklistConst.ARENACS_STREAK,
}
a.tabArray[g.ranklistConst.TOP_KING]={
g.ranklistConst.KING_BENFU,
g.ranklistConst.KING_FIGHTFU,
g.ranklistConst.KING_ALLFU
}
a.tabArray[g.ranklistConst.ROB_GRAIN]={
g.ranklistConst.ROB_GRAIN_GUILD_GRAIN
}
a.tabArray[g.ranklistConst.KING_ROAD]={
g.ranklistConst.KING_ROAD_STAR
}
a.tabArray[g.ranklistConst.BROCHURE_COPY]={
g.ranklistConst.BROCHURE_COPY_SCORE,
g.ranklistConst.BROCHURE_COPY_REWARD
}
a.tabArray[g.ranklistConst.WORLD_CHAMPION]={
g.ranklistConst.WORLD_CHAMPION_1,
g.ranklistConst.WORLD_CHAMPION_2,
g.ranklistConst.WORLD_CHAMPION_3,
g.ranklistConst.WORLD_CHAMPION_4,
g.ranklistConst.WORLD_CHAMPION_5,
g.ranklistConst.WORLD_CHAMPION_6
}
a.netArray={}
a.netArray[g.ranklistConst.NORMAL]=g.netConst.CS_RANKLIST_LIST
a.netArray[g.ranklistConst.LEGION_COPY]=g.netConst.CS_LEGION_COPY_GET_ATK_RANK
a.netArray[g.ranklistConst.FIEND]={
g.netConst.CS_BOSS_GETMAXTOP,
g.netConst.CS_BOSS_GETTOTALTOP
}
a.netArray[g.ranklistConst.REBEL]=g.netConst.CS_GET_REBEL_RANK
a.netArray[g.ranklistConst.LEGION_BATTLE]=g.netConst.CS_LEGION_BATTLE_EXPRANK
a.netArray[g.ranklistConst.ARENACS]=g.netConst.CS_ARENACS_GET_RANK_LIST
a.netArray[g.ranklistConst.TOP_KING]=g.netConst.CS_TOPKING_RANK
a.netArray[g.ranklistConst.ROB_GRAIN]=g.netConst.CS_ROBGRAIN_GET_RANKLIST_INFO
a.netArray[g.ranklistConst.KING_ROAD]=g.netConst.CS_KINGROAD_GET_RANK
a.netArray[g.ranklistConst.BROCHURE_COPY]=g.netConst.CS_BROCHURECOPY_GETRANK
a.netArray[g.ranklistConst.WORLD_CHAMPION]="worldChampion.getFightForceRank"
a.net_guild_leader_array={}
a.net_guild_leader_array[g.ranklistConst.ROB_GRAIN_GUILD_GRAIN]=g.netConst.CS_ROBGRAIN_GET_GUILD_LEADER_INFO
end
function initData(a)
a._dataMap={}
a._dataMap[g.ranklistConst.NORMAL]={}
a._dataMap[g.ranklistConst.LEGION_COPY]={}
a._dataMap[g.ranklistConst.FIEND]={}
a._dataMap[g.ranklistConst.REBEL]={}
a._dataMap[g.ranklistConst.LEGION_BATTLE]={}
a._dataMap[g.ranklistConst.ARENACS]={}
a._dataMap[g.ranklistConst.TOP_KING]={}
a._dataMap[g.ranklistConst.ROB_GRAIN]={}
a._dataMap[g.ranklistConst.KING_ROAD]={}
a._dataMap[g.ranklistConst.BROCHURE_COPY]={}
a._dataMap[g.ranklistConst.WORLD_CHAMPION]={}
a._praise_tag_map=nil
a._guild_leader_data={}
a._add_one_limit=g.databaseManager.currentConfigReader:getAllRankNum()
a._list_Offset=g.databaseManager.currentConfigReader:getAllRankNum()
a._all_list_num=g.databaseManager.currentConfigReader:getAllRankNum()
end
function getTotalByTabtype(a,b)
if not b then
return
end
if g.ranklistConst.NORMAL==a.tabType then
return 0
elseif g.ranklistConst.LEGION_COPY==a.tabType then
return g.ranklistConst.TOTAL
elseif g.ranklistConst.FIEND==a.tabType then
return g.ranklistConst.TOTAL+g.ranklistConst.LEGION_TOTAL
elseif g.ranklistConst.REBEL==a.tabType then
return g.ranklistConst.TOTAL+g.ranklistConst.LEGION_TOTAL+g.ranklistConst.FIEND_TOTAL
elseif g.ranklistConst.LEGION_BATTLE==a.tabType then
return g.ranklistConst.TOTAL+g.ranklistConst.LEGION_TOTAL+g.ranklistConst.FIEND_TOTAL+
g.ranklistConst.REBEL_TOTAL
elseif g.ranklistConst.ARENACS==a.tabType then
return g.ranklistConst.TOTAL+g.ranklistConst.LEGION_TOTAL+g.ranklistConst.FIEND_TOTAL+
g.ranklistConst.REBEL_TOTAL+g.ranklistConst.LEGION_BATTLE_TOTAL
elseif g.ranklistConst.TOP_KING==a.tabType then
return g.ranklistConst.TOTAL+g.ranklistConst.LEGION_TOTAL+g.ranklistConst.FIEND_TOTAL+
g.ranklistConst.REBEL_TOTAL+g.ranklistConst.LEGION_BATTLE_TOTAL+g.ranklistConst.ARENACS_TOTAL
elseif g.ranklistConst.ROB_GRAIN==a.tabType then
return g.ranklistConst.TOTAL+g.ranklistConst.LEGION_TOTAL+g.ranklistConst.FIEND_TOTAL+
g.ranklistConst.REBEL_TOTAL+g.ranklistConst.LEGION_BATTLE_TOTAL+g.ranklistConst.ARENACS_TOTAL+
g.ranklistConst.KING_TOTAL
elseif g.ranklistConst.KING_ROAD==a.tabType then
return g.ranklistConst.TOTAL+g.ranklistConst.LEGION_TOTAL+g.ranklistConst.FIEND_TOTAL+
g.ranklistConst.REBEL_TOTAL+g.ranklistConst.LEGION_BATTLE_TOTAL+g.ranklistConst.ARENACS_TOTAL+
g.ranklistConst.KING_TOTAL+g.ranklistConst.ROB_GRAIN_TOTAL
elseif g.ranklistConst.BROCHURE_COPY==a.tabType then
return g.ranklistConst.TOTAL+g.ranklistConst.LEGION_TOTAL+g.ranklistConst.FIEND_TOTAL+
g.ranklistConst.REBEL_TOTAL+g.ranklistConst.LEGION_BATTLE_TOTAL+g.ranklistConst.ARENACS_TOTAL+
g.ranklistConst.KING_TOTAL+g.ranklistConst.ROB_GRAIN_TOTAL+g.ranklistConst.KING_ROAD_TOTAL
elseif g.ranklistConst.WORLD_CHAMPION==a.tabType then
return g.ranklistConst.TOTAL+g.ranklistConst.LEGION_TOTAL+g.ranklistConst.FIEND_TOTAL+
g.ranklistConst.REBEL_TOTAL+g.ranklistConst.LEGION_BATTLE_TOTAL+g.ranklistConst.ARENACS_TOTAL+
g.ranklistConst.KING_TOTAL+g.ranklistConst.ROB_GRAIN_TOTAL+g.ranklistConst.KING_ROAD_TOTAL+g.ranklistConst.BROCHURE_COPY_TOTAL
end
end
_B(_M,"getActualIndex",1904,"getTabIndexByIndex",2038)
function updateContentByTabIndex(a)
local b=a._dataMap[a.tabType][a.tabIndex]
if not b and g.ranklistConst.REBEL_REWARD==a.tabIndex then
a._dataMap[a.tabType][a.tabIndex]=a:getRebelRewardData()
a._dataMap[a.tabType][a.tabIndex]["self_data"]={}
b=a._dataMap[a.tabType][a.tabIndex]
end
if not b and g.ranklistConst.BROCHURE_COPY_REWARD==a.tabIndex then
a._dataMap[a.tabType][a.tabIndex]=a:getBrochureCopyRewardData()
a._dataMap[a.tabType][a.tabIndex]["self_data"]={}
b=a._dataMap[a.tabType][a.tabIndex]
end
if not b and(g.ranklistConst.FIEND_REWARD==a.tabIndex or
g.ranklistConst.FIEND_SUM_REWARD==a.tabIndex)then
a._dataMap[a.tabType][a.tabIndex]=a:getFiendRewardData()
a._dataMap[a.tabType][a.tabIndex]["self_data"]={}
b=a._dataMap[a.tabType][a.tabIndex]
end
if b and next(b)then
sendNotification(g.noteConst.RANKLIST_CONTENT_READY)
return
end
if a.tabType==g.ranklistConst.NORMAL and a:getActualIndex()==g.ranklistConst.ALL_PLATFORM then
g.network:sendMsg("top.getWorldFightForceRank",function(b)a:upDataSuccessed(b)end,{0,a._add_one_limit})
return
end
local c=nil
local d=a:getActualIndex()
local e=nil
if a.netArray[a.tabType]then
if type(a.netArray[a.tabType])=="string"then
if a.tabType==g.ranklistConst.NORMAL then
d=d-1
end
e=g.ranklistConst.NET_RANK_ARRAY[a.tabType][d]
c=a.netArray[a.tabType]
else
c=a.netArray[a.tabType][d]
end
end
if c then
g.network:sendMsg(c,function(b)a:upDataSuccessed(b)end,{e})
end
end
function upDataSuccessed(a,b)
a._dataMap[a.tabType][a.tabIndex]=a._dataMap[a.tabType][a.tabIndex]or{}
if b["rank"]then
local c=1
for d,e in pairs(b["rank"])do
local f=tonumber(d)
local h=RanklistListItemDto:new()
h:parseData(e,c,f,a.tabIndex)
table.insert(a._dataMap[a.tabType][a.tabIndex],c,h)
c=c+1
end
if a.tabIndex==g.ranklistConst.ARENA then
table.sort(a._dataMap[a.tabType][a.tabIndex],a.sortRankData)
for i,j in ipairs(a._dataMap[a.tabType][a.tabIndex])do j.index=i end
end
if a.tabType==g.ranklistConst.NORMAL and a:getActualIndex()==g.ranklistConst.ALL_PLATFORM then
table.sort(a._dataMap[a.tabType][a.tabIndex],a.sortRankData)
for k,l in ipairs(a._dataMap[a.tabType][a.tabIndex])do l.index=k end
end
if a.tabType==g.ranklistConst.WORLD_CHAMPION then
table.sort(a._dataMap[a.tabType][a.tabIndex],a.sortRankData)
for m,n in ipairs(a._dataMap[a.tabType][a.tabIndex])do n.index=m end
end
end
local o=RanklistListItemDto:new()
o.tabIndex=a.tabIndex
if b["self"]then
local p=b["self"]
local q=p["rank"]
o:parseData(p,1,q,a.tabIndex)
if not q then
o.uname=g.mainData.userdata.uname
o.legion_name=g.mainData.legionData:getGuildName()or""
end
end
a._dataMap[a.tabType][a.tabIndex]["self_data"]=o
sendNotification(g.noteConst.RANKLIST_CONTENT_READY)
end
_B(_M,"sortRankData",3118)
function checkHeadCanClicked(a,b)
if not b then
return
end
if a.tabType==g.ranklistConst.ARENACS then
return false
end
if a.tabIndex==g.ranklistConst.LEGION_FIGHTING or
a.tabIndex==g.ranklistConst.LEGION_COPY_COPY or
a.tabIndex==g.ranklistConst.REBEL_REWARD or
a.tabIndex==g.ranklistConst.FIEND_REWARD or
a.tabIndex==g.ranklistConst.FIEND_SUM_REWARD
then
return false
end
local c=a._dataMap[a.tabType][a.tabIndex]
if not c or not c[b]then
return false
end
if g.mainData.userdata.uid==c[b].uid then
return false
end
return true
end
_B(_M,"getContentData",7082,"getSelfContent",7032)
function _compoundRecordData(a,b)
local c=""
local d={}
local e=a:getActualIndex()
local f=nil
if a.netArray[a.tabType]then
if type(a.netArray[a.tabType])=="string"then
f=g.ranklistConst.NET_RANK_ARRAY[a.tabType][e]
end
end
d["net_tab_name"]=f
d["index_num"]=b.index
d["rank_num"]=b.rank
d["legion_name"]=b.legion_name or c
d["legion_id"]=b.legion_id or 0
d["legion_level"]=b.legion_level or 0
d["legion_icon"]=b.legion_icon or 1
d["legion_grain"]=b.legion_grain or 0
d["quality"]=b.quality or 0
d["fight_force"]=b.fight_force or 0
d["atk_hp"]=b.atk_hp or 0
d["fighting"]=b.fighting or 0
d["uname"]=b.uname or c
d["utid"]=b.utid
d["pid"]=b.pid
d["uid"]=b.uid
d["htid"]=b.htid
d["level"]=b.level
d["fight_force_max"]=b.fight_force_max
d["praised_num"]=b.praised_num
d["vip"]=b.vip or 0
d["dress_id"]=b.dress_id
d["avatar_id"]=b.avatar_id
d["title_id"]=b.title_id
if b.tabIndex==g.ranklistConst.LEGION_FIGHTING then
d["legion_fighting"]=b.legion_fighting or c
elseif b.tabIndex==g.ranklistConst.COPY then
d["star_number"]=b.star_number or 0
d["copy_name"]=b.copy_name or c
d["fortress_name"]=b.fortress_name or c
elseif b.tabIndex==g.ranklistConst.TOWER then
d["normal_layer"]=b.normal_layer or 0
elseif b.tabIndex==g.ranklistConst.LEGION_MEMBER_ATTACK then
d["atk_damage"]=b.atk_damage
elseif b.tabIndex==g.ranklistConst.LEGION_ATTACK then
d["atk_damage"]=b.atk_damage
elseif b.tabIndex==g.ranklistConst.LEGION_COPY_COPY then
d["copy_far_id"]=b.copy_far_id
elseif b.tabIndex==g.ranklistConst.REBEL_MAX_DAMAGE then
d["rebel_max_damage"]=b.rebel_max_damage
elseif b.tabIndex==g.ranklistConst.REBEL_DAMAGE then
d["rebel_damage"]=b.rebel_damage
elseif b.tabIndex==g.ranklistConst.LEGION_BATTLE_GONGXIAN then
d["legion_week_exp"]=b.legion_week_exp or 0
elseif b.tabIndex==g.ranklistConst.KING_BENFU or b.tabIndex==g.ranklistConst.KING_FIGHTFU
or b.tabIndex==g.ranklistConst.KING_ALLFU then
d["score"]=b.score or 0
d["server_id"]=b.server_id
d["serverName"]=b.serverName
d["htid"]=b.utid
elseif b.tabIndex==g.ranklistConst.KING_ROAD_STAR then
d["king_road_star_num"]=b.king_road_star_num
d["king_road_copy_name"]=b.king_road_copy_name
elseif b.tabIndex==g.ranklistConst.BROCHURE_COPY_SCORE then
d["score"]=b.score or 0
end
d["server_name"]=b.server_name
d["server_id"]=b.server_id
d["kill_num"]=b.kill_num
d["max_conti_num"]=b.max_conti_num
d["pass_city_layer"]=b.pass_city_layer or 0
return d
end
function getFriendMoreData(a,b)
if not b then
return
end
local c=a._dataMap[a.tabType][a.tabIndex]
if not c or not c[b]then
return
end
local d=c[b]
local e={}
e.uname=d.uname
e.utid=d.utid
e.guild_name=d.legion_name
e.fight_force=d.fight_force_max
e.level=d.level
e.uid=d.uid
e.pid=d.pid or 0
e.htid=d.htid
e.vip=d.vip or 0
e.dress_id=d.dress_id
e.quality=d.quality
e.avatar_id=d.avatar_id or 0
e.title_id=d.title_id or 0
e.server_id=d.server_id or 0
e.icuid=d.icuid or 25800
return e
end
_B(_M,"clearData",1543,"getRebelRewardData",5807,"getBrochureCopyRewardData",5805,"getFiendRewardData",5806,"sendGetPraiseInfoByType",4507,"checkCanPraise",5627)
function worldChampionPraise(a,b,c,d)
local e=g.mainData.worldChampionData:getPraiseNumber()
local f=g.mainData.worldChampionData:getPraiseMaxNumber()
if e>=f then
g.alertSuspend:showAlert(lang("vip_raffle_buy_null"))
return
end
local h=function(e)a:onWorldChampionPraise(e,d,b,c)end
g.network:sendMsg("worldChampion.doPraise",h,{b,c})
end
function onWorldChampionPraise(a,b,c,d,e)
if"ok"==b then
g.mainData.worldChampionData:setPraiseNumber(d,e)
local f=a._dataMap[a.tabType][a.tabIndex]
if f[c]then
local h=f[c]
h["praised_num"]=(h["praised_num"]or 0)+1
end
local i=(d==g.mainData.userdata.server_id and e==g.mainData.userdata.pid)
if i then
local j=a._dataMap[a.tabType][a.tabIndex]["self_data"]
j["praised_num"]=(j["praised_num"]or 0)+1
end
local k=g.databaseManager.worldChampionConfigReader:getDbByKey("favour_reward")
g.rewardManager:addRewardsByFixTb(k,false)
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
g.rewardListInfoManager:showInfo(k)
local l={}
l["index"]=c
l["is_self"]=i
sendNotification(g.noteConst.NOTE_RANKLISE_PRAISE,l)
end
end
_B(_M,"onSendPraise",6137)
function onSucessPraise(a,b,c,d)
if"ok"==b then
g.mainData.praiseData:addPraiseInfo(a.tabIndex,c)
local e=a._dataMap[a.tabType][a.tabIndex]
if e[d]then
local f=e[d]
f["praised_num"]=(f["praised_num"]or 0)+1
end
local h=false
if a.tabType==g.ranklistConst.NORMAL and a:getActualIndex()==g.ranklistConst.ALL_PLATFORM then
h=c==g.mainData.userdata.server_id..g.mainData.userdata.pid
else
h=c==g.mainData.userdata.uid
end
if h then
local i=a._dataMap[a.tabType][a.tabIndex]["self_data"]
i["praised_num"]=(i["praised_num"]or 0)+1
end
local j=g.databaseManager.currentConfigReader:getConfig()
local k=g.mainData.userdata.level
local l=j["praise_reward"]
for m,n in pairs(l)do
local o=n[1]
local p=n[2]
local q=n[3]*k
g.rewardManager:addRewardByInfo(o,p,q,false)
end
local r=""
for s,t in pairs(l)do
local u=t[1]
local v=t[2]
local w=t[3]*k
local x=g.priceIconFactory:getPriceNameByTypeAndID(u,v)
if x then
r=string.format(" %s %s%sx%d",r,lang("gain"),x,w)
end
end
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
g.rewardListInfoManager:showInfo(l)
local y={}
y["index"]=d
y["is_self"]=h
sendNotification(g.noteConst.NOTE_RANKLISE_PRAISE,y)
end
end
function onSendPraiseWFF(a,b,c,d,e)
local f=c..d
if a:checkCanPraise(b,f)then
g.network:sendMsg("praise.doPraiseWFF",
function(b,c)
a:onSucessPraise(b,f,e)
end,
{c,d})
return true
end
end
function onSendGetGuildLeaderInfo(a,b)
if not b then
return
end
if a._guild_leader_data and a._guild_leader_data[b]then
local c=a._guild_leader_data[b]
sendNotification(g.noteConst.RANKLIST_SELECTED_USER,c)
return
end
if not a._guild_leader_data then
a._guild_leader_data={}
end
g.network:sendMsg(g.netConst.CS_GET_GUILD_LEADER_INFO,
function(c,d)
local e=nil
for f,h in pairs(c)do
e=h
end
a._guild_leader_data[b]=e
sendNotification(g.noteConst.RANKLIST_SELECTED_USER,e)
end,
{b})
end
function onSendGetCrossGuildLeaderInfo(a,b,c)
if not c or not b then
return
end
if not a._cross_guild_lead_data then
a._cross_guild_lead_data={}
end
local d=c..b
if a._cross_guild_lead_data[d]then
local e=a._cross_guild_lead_data[d]
sendNotification(g.noteConst.RANKLIST_SELECTED_USER,e)
return
end
local f=a.net_guild_leader_array[a.tabIndex]
if f then
g.network:sendMsg(f,
function(c,e)
local f=nil
for h,i in pairs(c)do
f=i
end
f["server_id"]=b
a._cross_guild_lead_data[d]=f
sendNotification(g.noteConst.RANKLIST_SELECTED_USER,f)
end,
{b,c})
end
end
_B(_M,"getListOffSet",59,"sendListServer",5069,"listServeParse",7721) end)
_R("game/modules/ranklist/components/RankListFiendRewardItem",function(...) module(...,_SM"ranklist.components.RanklistBaseContentCell",_PS)
BossProxy=_RM"boss.BossProxy"
RanklistProxy=_RM"ranklist.RanklistProxy";
function ctor(a,b)
super.ctor(a)
a.fiendProxy=BossProxy:ins()
a.rewardRank=a.contentPanel:getUIByName("Label_rewardRank")
a.ranking=a.contentPanel:getUIByName("Label_ranking")
a.ranking:setVisible(false)
a:rankDamageRewardGrow()
end
_B(_M,"getContentPanel",735)
function refreshContent(a)
a:removeItems()
a.items={}
if a.contentIndex<4 then
a.rewardRank:setVisible(false)
else
a.rewardRank:setVisible(true)
a.rankBgIcon:setVisible(false)
end
local b=a.data["highest_damage_reward"]
local c=nil
local d=a:createLayer()
local e=#b
for f,g in ipairs(b)do
c=a:getRewardIcon(g)
c:setPosition(ccp(120*(f-1),0))
d:addChild(c)
table.insert(a.items,c)
end
d:setPosition(ccp(150,35))
a:addChild(d)
a.rewardRank:setText(string.format("%d~%d",a.data.rank[1],a.data.rank[2]))
end
_B(_M,"removeItems",4265)
function rankDamageRewardGrow(a)
a.coef={}
local b=nil
local c=a.fiendProxy.dbConfigData["rank_damage_reward_grow"]
local d=a.fiendProxy:get_magic()
local e=a.fiendProxy:get_fiend()
if d then
b=d["level"]-2
else
b=e["level"]-1
end
for f,g in ipairs(c)do
local h=g[3]*(b)
a.coef[g[1]]=h
end
end
_B(_M,"getRewardIcon",7369,"mergeTable",5249)
function mergeRewards(a,b)
local c={}
local d=nil
d=function(a)
local b=0
for d,e in ipairs(c)do
if e[1]==a[1]then
b=b+e[3]
return
end
end
b=b+a[3]
table.insert(c,{a[1],a[2],b})
end
for e,f in ipairs(b)do
local h=g.databaseManager.priceIconReader:getRowById(f[1])
if h and h["merge"]==1 then
d(f)
else
table.insert(c,f)
end
end
return c
end
_B(_M,"createLayer",1857) end)
_R("game/modules/ranklist/components/RankListFiendSumRewardItem",function(...) module(...,_SM"ranklist.components.RanklistBaseContentCell",_PS)
BossProxy=_RM"boss.BossProxy"
RanklistProxy=_RM"ranklist.RanklistProxy";
function ctor(a,b)
super.ctor(a)
a.fiendProxy=BossProxy:ins()
a.rewardRank=a.contentPanel:getUIByName("Label_rewardRank")
a.ranking=a.contentPanel:getUIByName("Label_ranking")
a.ranking:setVisible(false)
a:rankSumRewardGrow()
end
_B(_M,"getContentPanel",735)
function refreshContent(a)
a:removeItems()
a.items={}
if a.contentIndex<4 then
a.rewardRank:setVisible(false)
else
a.rewardRank:setVisible(true)
a.rankBgIcon:setVisible(false)
end
local b=a.data["sum_highest_damage_reward"]
local c=a:createLayer()
local d=#b
local e=nil
for f,g in ipairs(b)do
e=a:getRewardIcon(g,true)
e:setPosition(ccp(120*(f-1),0))
c:addChild(e)
table.insert(a.items,e)
end
c:setPosition(ccp(150,35))
a:addChild(c)
a.rewardRank:setText(string.format("%d~%d",a.data.rank[1],a.data.rank[2]))
end
_B(_M,"removeItems",4265)
function rankSumRewardGrow(a)
a.coef={}
local b=nil
local c=a.fiendProxy.dbConfigData["rank_sum_reward_grow"]
local d=a.fiendProxy:get_magic()
local e=a.fiendProxy:get_fiend()
if d then
b=d["level"]-2
else
b=e["level"]-1
end
for f,g in ipairs(c)do
local h=g[3]*(b)
a.coef[g[1]]=h
end
end
_B(_M,"getRewardIcon",7369,"createLayer",1857) end)
_R("game/modules/ranklist/components/RanklistBaseContentCell",function(...) module(...,_SU"BaseListViewCell",_PS)
RanklistProxy=_RM"ranklist.RanklistProxy";
function ctor(a)
super.ctor(a);
a.proxy=RanklistProxy:ins()
a.contentPanel=a:getContentPanel()
a:setSize(a.contentPanel:getSize())
a:addChild(a.contentPanel)
a.contentBg=a.contentPanel:getUIByName("Image_bg")
a.rankIcon=a.contentPanel:getUIByName("Image_ranking")
a._lb_rank=a.contentPanel:getUIByName("Label_rank_number")
a._lb_rank:setVisible(false)
a.rankBgIcon=a.contentPanel:getUIByName("Image_lvBg")
a.rankLabel=a.contentPanel:getUIByName("Label_ranking")
end
function setData(a,b,c)
super.setData(a,b,c)
a.contentIndex=c
a.rankIndex=b.rank_num
a:_refreshContent()
a:refreshContent()
end
_B(_M,"_refreshContent",7535,"getTexturePath",2045,"getRankIconPath",2044,"refreshContent",2,"getContentPanel",2)
function bgHandler(a,b)
if not b then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
end
local c={}
c["rank"]=a.contentIndex
sendNotification(g.noteConst.NOTE_RANKLIST_SELECTED,c)
end end)
_R("game/modules/ranklist/components/RanklistFiendInfoPanel",function(...) module(...,_SM"friend.FriendMorePanel",_PS)
_B(_M,"ctor",5626,"dealButton",6618,"run",4924,"collection",6418)
function _openFormation(a)
local b,c,d=a.friendData["server_id"],a.friendData["pid"],a.friendData["uid"]
g.network:sendMsg(g.netConst.CS_RANKLIST_FULL_FORMATION,function(a,b)
local c=HeroFormationInfo:new()
c:init(a)
FormationProxy:ins().heroFormationInfo=c
g.moduleManager.open(g.sceneNameConst.formationSceneOther,{["ban_touch_all"]=true},true)
end,{b,c,d})
end
_B(_M,"friendAtk",3294,"getName",465) end)
_R("game/modules/ranklist/components/RanklistFiendItem",function(...) module(...,_SU"BaseUI",_PS)BossProxy=_RM"boss.BossProxy"
function ctor(a)
super.ctor(a)
a.proxy=BossProxy:ins()
a:initLayout()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_rankList_devilsBoss")
a:addChild(a._panel)
a.label_rank_mine=a._panel:getUIByName("Label_rank_mine")
a.label_des=a._panel:getUIByName("Label_des")
a.label_des1=a._panel:getUIByName("Label_des1")
a.label_rank=a._panel:getUIByName("Label_rank")
a.label_des2=a._panel:getUIByName("Label_des2")
a.label_rankNumber_mine=a._panel:getUIByName("Label_rankNumber_mine")
a.panel_getRewardDes=a._panel:getUIByName("Panel_getRewardDes")
a.panel_reward=a._panel:getUIByName("Panel_reward")
a.label_firstDes=a._panel:getUIByName("Label_firstDes")
a.panel_getRewardDes:setVisible(false)
a.panel_reward:setVisible(false)
end
function setData(a,b,c)
a._type=b
a._data=c
a.rank=c["rank_num"]
a.isSum=a._type==g.ranklistConst.FIEND_SUM_RANK
a.isReward=a._type==g.ranklistConst.FIEND_REWARD
a.isSumReward=a._type==g.ranklistConst.FIEND_SUM_REWARD
a:updateView()
end
function updateView(a)
local b=a.isReward or a.isSumReward
a.panel_reward:setVisible(not b)
a.panel_getRewardDes:setVisible(b)
a.label_firstDes:setText(" ")
if a.isReward then
a.label_des:setText(lang("bossRank_1"))
return
end
local c=a.proxy:getRewardPreviewListData()
if a.isSumReward then
a.label_des:setText(string.format(lang("bossRank_2"),c[#c]["rank"][2]))
return
end
local d,e=a:getNextRankDataByRank(a.rank)
a.label_rank:setText(string.format(lang("bossRank_3"),e))
if not d then
a.label_rankNumber_mine:setText(a.rank)
a.label_firstDes:setText(lang("bossRank_4"))
a.label_firstDes:setVisible(true)
a.panel_reward:setVisible(false)
return
end
a.panel_reward:setVisible(true)
if a.rank~=0 and e>=a.rank then
a.label_rankNumber_mine:setText(a.rank)
else
a.label_rankNumber_mine:setText(lang("bossRank_5"))
end
a.label_firstDes:setText(" ")
a.label_firstDes:setVisible(false)
end
_B(_M,"createLayer",1857)
function getNextRankDataByRank(a,b)
local c=a.proxy:getRewardPreviewListData()
local d=#c
local e=c[d]
if b==0 then return e,c[d]["rank"][2]end
local f=nil
f=function()
if c[d]["rank"][1]<=b and c[d]["rank"][2]>=b then
e=c[d-1]
return
end
d=d-1
if d<=0 then
return
else
f()
end
end
f()
return e,c[#c]["rank"][2]
end
_B(_M,"createInstance",239)
function dispose(a)
a._type=nil
a._data=nil
a.proxy=nil
super.dispose(a)
end end)
_R("game/modules/ranklist/components/RanklistNormalContentCell",function(...) module(...,_SM"ranklist.components.RanklistBaseContentCell",_PS)
RanklistProxy=_RM"ranklist.RanklistProxy";
FormationProxy=_RM("formation.FormationProxy"):ins()
HeroFormationInfo=_RS"heroOther.HeroFormationInfo"
HeadIcon=_RU"headIcon.headIcon"
_lst_is_send=nil
_show_praise=nil
_ALLPLATFORM_FIGHT_FUNCTION=false
_B(_M,"dispose",3149,"addNoter",1452,"removeNoter",857)
function ctor(a)
super.ctor(a)
a._img_choose=a.contentPanel:getUIByName("Image_choose")
a._img_choose:setVisible(false)
a._img_bg=a.contentPanel:getUIByName("Image_bg")
a.headIcon=a.contentPanel:getUIByName("Image_iconBg")
a.nameLabel=a.contentPanel:getUIByName("Label_name")
a.name2Label=a.contentPanel:getUIByName("Label_gangName")
a.numLabel=a.contentPanel:getUIByName("Label_number")
a._lb_des=a.contentPanel:getUIByName("Label_rankName")
a.zhanLiImg=a.contentPanel:getUIByName("Image_word_zhanli")
a.zhanLiPnl=a.contentPanel:getUIByName("Panel_zhanli")
a.ZDLLab=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a.zhanLiPnl:addChild(a.ZDLLab)
a.panel_copy=a.contentPanel:getUIByName("Panel_fuben")
a.starIcon=a.contentPanel:getUIByName("Image_star")
a.starLabel=a.contentPanel:getUIByName("Label_starNumber")
a.copyLabel=a.contentPanel:getUIByName("Label_battle_name")
a.panel_legion_copy=a.contentPanel:getUIByName("Panel_fuben_clan")
a.lb_copy_number=a.contentPanel:getUIByName("Label_copyNumber")
a.lb_copy_name=a.contentPanel:getUIByName("Label_copy_name")
a._img_legion_head=a.contentPanel:getUIByName("Image_clan")
a._btn_praise=a.contentPanel:getUIByName("Button_praise")
a._lb_praise=a.contentPanel:getUIByName("Label_praise_number")
g.util.addLabelStroke(a._lb_praise)
a.contentPanel:addEvent(a:createEventTable())
a.contentPanel:addTouchBeginSoundMap(a:createTabSound())
g.util.addLabelStroke(a.nameLabel)
a:addNoter()
Logger.showTrace("=================是这里么 = %s",a.proxy.tabType)
end
_B(_M,"getContentPanel",734)
function refreshContent(a)
a:clearData()
local b=ccc3(0x1d,0xd7,0xfd)
a.nameLabel:setColor(b)
local c=a.data.quality
if c==0 then
c=1
end
local d=ccc3(g.qualityColourConst.getColourByQualityId(c))
a.panel_copy:setVisible(false)
a.panel_legion_copy:setVisible(false)
local e=true
local f=false
local h=false
local i=false
local j=""
if a.data["legion_name"]and string.len(a.data["legion_name"])>0 then
j=string.format("[%s]",a.data["legion_name"])
end
local k=string.format("%s",a.data["level"])
local l=string.format("LV.%s",a.data["legion_level"])
if(g.ranklistConst.FIGHTING==a.proxy.tabIndex or
g.ranklistConst.ALL_PLATFORM==a.proxy.tabIndex or
g.ranklistConst.LEGION_FIGHTING==a.proxy.tabIndex or
g.ranklistConst.ARENA==a.proxy.tabIndex or
g.ranklistConst.LEGION_BATTLE_GONGXIAN==a.proxy.tabIndex or
g.ranklistConst.ARENACS_PK==a.proxy.tabIndex or
g.ranklistConst.WORLD_CHAMPION_1==a.proxy.tabIndex or
g.ranklistConst.WORLD_CHAMPION_2==a.proxy.tabIndex or
g.ranklistConst.WORLD_CHAMPION_3==a.proxy.tabIndex or
g.ranklistConst.WORLD_CHAMPION_4==a.proxy.tabIndex or
g.ranklistConst.WORLD_CHAMPION_5==a.proxy.tabIndex or
g.ranklistConst.WORLD_CHAMPION_6==a.proxy.tabIndex
)then
a.zhanLiImg:setVisible(true)
a.numLabel:setVisible(false)
local m=ccp(a.zhanLiPnl:getPosition())
local n="public_word_duel_zhanli"
if g.ranklistConst.LEGION_BATTLE_GONGXIAN==a.proxy.tabIndex then
n="public_word_zhougongxian"
end
local o=string.format("%s%s.png",g.resPathConst.PublicWordSource,n)
a.zhanLiImg:loadTexture(o)
m.x=a.zhanLiImg:getSize().width*0.5+5
a.zhanLiPnl:setPosition(m)
else
a.zhanLiImg:setVisible(false)
a.numLabel:setVisible(true)
end
local p=""
if g.ranklistConst.NORMAL==a.proxy.tabType then
if g.ranklistConst.LEGION_FIGHTING==a.proxy.tabIndex then
a.nameLabel:setText(j)
a.name2Label:setText(l)
a.ZDLLab:setText(a.data["legion_fighting"])
e=false
f=true
else
if g.ranklistConst.ALL_PLATFORM==a.proxy.tabIndex then
local q=string.format(".s%s",a.data["server_id"]%10000)
a.nameLabel:setText(string.format("%s%s",a.data["uname"],q))
else
a.nameLabel:setText(a.data["uname"])
end
a.nameLabel:setColor(d)
a.name2Label:setText(j)
if g.ranklistConst.LEVEL==a.proxy.tabIndex then
a.numLabel:setText(k)
i=true
p=lang("level")
elseif g.ranklistConst.COPY==a.proxy.tabIndex then
a.panel_copy:setVisible(true)
a.starLabel:setText(a.data["star_number"])
a.copyLabel:setText(a.data["fortress_name"])
a.numLabel:setText("")
elseif g.ranklistConst.TOWER==a.proxy.tabIndex then
local r=string.format("%s",a.data["normal_layer"])
a.numLabel:setText(r)
p=lang("ranklist_tower_num")
elseif g.ranklistConst.PASS_CITY==a.proxy.tabIndex then
local s=string.format("%s",a.data["pass_city_layer"])
a.numLabel:setText(s)
p=lang("guangka")
elseif g.ranklistConst.ALL_PLATFORM==a.proxy.tabIndex then
i=true
a.numLabel:setText(tostring(a.data["fighting"]))
a.ZDLLab:setText(a.data["fighting"])
else
if g.ranklistConst.FIGHTING==a.proxy.tabIndex then
i=true
end
a.numLabel:setText(tostring(a.data["fighting"]))
a.ZDLLab:setText(a.data["fighting"])
end
end
elseif g.ranklistConst.LEGION_COPY==a.proxy.tabType then
if g.ranklistConst.LEGION_COPY_COPY==a.proxy.tabIndex then
a.panel_legion_copy:setVisible(true)
a.nameLabel:setText(j)
a.name2Label:setText(a.data["fight_force"])
local t=a.data["copy_far_id"]
local u=g.databaseManager.clanCopyReader:getChapterById(t)
local v=""
local w=""
if u then
v=u["chapter"]
w=u["name"]
end
a.lb_copy_number:setText(v)
a.lb_copy_name:setText(w)
a.numLabel:setText(" ")
e=false
f=true
else
a.nameLabel:setText(a.data["uname"])
a.nameLabel:setColor(d)
a.name2Label:setText(k)
a.numLabel:setText(a.data["atk_damage"])
if g.ranklistConst.LEGION_ATTACK==a.proxy.tabIndex then
a.name2Label:setText(j)
end
p=lang("ranklist_damage")
end
elseif g.ranklistConst.FIEND==a.proxy.tabType then
a.nameLabel:setText(a.data["uname"])
a.nameLabel:setColor(d)
a.numLabel:setText(a.data["atk_hp"])
p=lang("ranklist_damage")
a.name2Label:setText("")
elseif g.ranklistConst.REBEL==a.proxy.tabType then
a.nameLabel:setText(a.data["uname"])
a.nameLabel:setColor(d)
a.name2Label:setText(a.data["fight_force_max"])
if g.ranklistConst.REBEL_MAX_DAMAGE==a.proxy.tabIndex then
a.numLabel:setText(a.data["rebel_max_damage"])
elseif g.ranklistConst.REBEL_DAMAGE==a.proxy.tabIndex then
a.numLabel:setText(a.data["rebel_damage"])
end
p=lang("ranklist_damage")
elseif g.ranklistConst.LEGION_BATTLE==a.proxy.tabType then
a.nameLabel:setText(j)
a.name2Label:setText(l)
a.ZDLLab:setText(a.data["legion_week_exp"])
e=false
f=true
elseif g.ranklistConst.ARENACS==a.proxy.tabType then
local x=string.format("%s[%s]",a.data["uname"],a.data["server_name"])
a.nameLabel:setText(x)
a.nameLabel:setColor(d)
a.name2Label:setText("")
if g.ranklistConst.ARENACS_PK==a.proxy.tabIndex then
a.ZDLLab:setText(a.data["fighting"])
elseif g.ranklistConst.ARENACS_KILL==a.proxy.tabIndex then
a.numLabel:setText(a.data["kill_num"])
p=lang("kill_hurt")
elseif g.ranklistConst.ARENACS_STREAK==a.proxy.tabIndex then
a.numLabel:setText(a.data["max_conti_num"])
p=lang("streak")
end
elseif g.ranklistConst.ROB_GRAIN==a.proxy.tabType then
if g.ranklistConst.ROB_GRAIN_GUILD_GRAIN==a.proxy.tabIndex then
a.nameLabel:setText(j)
a.name2Label:setText(l)
a.numLabel:setText(a.data["legion_grain"])
e=false
f=true
p=lang("translate_1239")
end
elseif g.ranklistConst.KING_ROAD==a.proxy.tabType then
a.panel_copy:setVisible(true)
a.nameLabel:setText(a.data["uname"])
a.nameLabel:setColor(d)
a.name2Label:setText(j)
a.starLabel:setText(a.data["king_road_star_num"])
a.copyLabel:setText(a.data["king_road_copy_name"])
a.numLabel:setText("")
elseif g.ranklistConst.BROCHURE_COPY==a.proxy.tabType then
a.nameLabel:setText(a.data["uname"])
a.nameLabel:setColor(d)
a.name2Label:setText(j)
local y=string.format("%s",a.data["score"])
a.numLabel:setText(y)
p=lang("ui_556")
elseif g.ranklistConst.WORLD_CHAMPION==a.proxy.tabType then
local z=g.util:getPlatformNameByID_2(a.data["server_id"])
a.nameLabel:setText(string.format("%s%s",a.data["uname"],z))
a.nameLabel:setColor(d)
a.name2Label:setText(" ")
a.ZDLLab:setText(a.data["fighting"])
a.worldPraise_show=true
end
a._lb_des:setText(p)
a._show_praise=i
a._btn_praise:setVisible(i)
if i then
local A=g.mainData.praiseData:getPraiseNumber()
local B=g.mainData.praiseData:getPraiseMaxNumber()
if A>=B then
g.util:shader(a._btn_praise,1)
else
g.util:shader(a._btn_praise,0)
end
local C=a.data["praised_num"]
a._lb_praise:setText(string.format("%d%s",C,lang("ranklist_praise")))
elseif a.worldPraise_show then
local D=g.mainData.worldChampionData:getPraiseNumber()
local E=g.mainData.worldChampionData:getPraiseMaxNumber()
if D>=E then
g.util:shader(a._btn_praise,1)
else
g.util:shader(a._btn_praise,0)
end
local F=a.data["praised_num"]
a._btn_praise:setVisible(true)
a._lb_praise:setText(string.format("%d%s",F,lang("ranklist_praise")))
end
if e then
if a.proxy:checkHeadCanClicked(a.contentIndex)then
a.headIcon:setTouchEnabled(true)
else
a.headIcon:setTouchEnabled(false)
end
a:setHeadImage()
else
a:_removeHeadImage()
a.headIcon:setTouchEnabled(false)
end
a._img_legion_head:setVisible(f)
if f then
local G=g.databaseManager.clanIconReader:getIconPathById(a.data["legion_icon"])
if G then
a._img_legion_head:setScale(0.55)
a._img_legion_head:loadTexture(G)
end
end
local H=e or f
a.headIcon:setVisible(H)
a._lst_is_send=true
end
_B(_M,"clearPraise",2119,"setHeadImage",6967,"_removeHeadImage",2243,"clearData",134)
function headHanlder(a)
if a.proxy:checkHeadCanClicked(a.contentIndex)then
local b=a.proxy:getFriendMoreData(a.contentIndex)
if g.ranklistConst.NORMAL==a.proxy.tabType and g.ranklistConst.ALL_PLATFORM==a.proxy.tabIndex then
if _ALLPLATFORM_FIGHT_FUNCTION then
b.server_id=a.data["server_id"]
b.panelType="all_platform"
g.network:sendMsg("top.getAttackNum",function(a,c)
b.worldPkNum=a
g.moduleManager.open(g.panelNameConst.friendMorePanel,b)
end,{})
else
local c,d,e=a.data["server_id"],a.data["pid"],a.data["uid"]
g.network:sendMsg("top.getWorldFormation",
function(b,c)
a:onGetFormation(b,c)
end,{c,d,e})
return
end
elseif g.ranklistConst.WORLD_CHAMPION==a.proxy.tabType then
g.moduleManager.open(g.panelNameConst.worldChampionPlayerInfoPanel,{npcData={extra=b}})
else
g.moduleManager.open(g.panelNameConst.friendMorePanel,b)
end
end
end
_B(_M,"onGetFormation",5782,"setSelected",1641,"cancelSelected",1640)
function bgHandler(a,b)
if not a.data then
return
end
local c=true
if a.data.pid then
sendNotification(g.noteConst.RANKLIST_SELECTED_USER,a.data)
else
if g.ranklistConst.LEGION_FIGHTING==a.proxy.tabIndex or
g.ranklistConst.LEGION_COPY_COPY==a.proxy.tabIndex or
g.ranklistConst.LEGION_BATTLE_GONGXIAN==a.proxy.tabIndex then
if a.data.legion_id then
a.proxy:onSendGetGuildLeaderInfo(a.data.legion_id)
end
elseif g.ranklistConst.ROB_GRAIN_GUILD_GRAIN==a.proxy.tabIndex then
if a.data.legion_id then
a.proxy:onSendGetCrossGuildLeaderInfo(a.data.server_id,a.data.legion_id)
end
end
end
if not b then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
end
local d={}
d["rank"]=a.contentIndex
sendNotification(g.noteConst.NOTE_RANKLIST_SELECTED,d)
end
_B(_M,"createTabSound",3380)
function praiseHandler(a)
if a._lst_is_send then
local b
if g.ranklistConst.NORMAL==a.proxy.tabType and g.ranklistConst.ALL_PLATFORM==a.proxy.tabIndex then
b=a.proxy:onSendPraiseWFF(a.proxy.tabIndex,a.data.server_id,a.data.pid,a.rankIndex)
elseif g.ranklistConst.WORLD_CHAMPION==a.proxy.tabType then
b=a.proxy:worldChampionPraise(a.data.server_id,a.data.pid,a.rankIndex)
else
b=a.proxy:onSendPraise(a.proxy.tabIndex,a.data.uid,a.rankIndex)
end
if b then
a._lst_is_send=nil
end
a:guideNextStep()
end
end
_B(_M,"createEventTable",5225,"getGuideBtn",43,"regGuideNextStepCb",562,"guideNextStep",2117) end)
_R("game/modules/ranklist/components/RanklistSelfNormalItem",function(...) module(...,_SU"BaseUI",_PS)
RanklistProxy=_RM"ranklist.RanklistProxy"
HeadIcon=_RU"headIcon.headIcon"
_data=nil
_type=nil
_proxy=nil
_B(_M,"dispose",3153,"removeNoter",2,"addNoter",2,"ctor",3052,"initLayout",8222,"setData",2317)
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
if a._data["rank_num"]>0 then
a._panel_rank:setVisible(true)
a._lb_my_rank:setText(a._data["rank_num"])
a._img_no_rank:setVisible(false)
else
a._panel_rank:setVisible(false)
a._img_no_rank:setVisible(true)
end
local j=" "
local k=""
if a._data["legion_name"]and string.len(a._data["legion_name"])>0 then
k=string.format("[%s]",a._data["legion_name"])
end
local l=""
if a._data["level"]and a._data["level"]>0 then
l=string.format("%s",a._data["level"])
end
local m=""
if a._data["legion_level"]and a._data["legion_level"]>0 then
m=string.format("%s",a._data["legion_level"])
end
local n=""
if g.ranklistConst.NORMAL==a._proxy.tabType then
if g.ranklistConst.LEGION_FIGHTING==a._type then
a._lb_power:setText(tostring(a._data["legion_fighting"]))
a._lb_name:setText(k)
f=false
h=true
i=true
else
if g.ranklistConst.ALL_PLATFORM==a._proxy.tabIndex then
local o=string.format(".s%s",g.mainData.userdata.server_id%10000)
a._lb_name:setText(string.format("%s%s",a._data["uname"],o))
else
a._lb_name:setText(a._data["uname"])
end
a._lb_name:setColor(e)
if g.ranklistConst.LEVEL==a._type then
a._lb_power:setText(l)
j=string.format("%d%s",a._data["praised_num"],lang("ranklist_praise"))
n=lang("level")
elseif g.ranklistConst.COPY==a._type then
a._panel_copy:setVisible(true)
a._lb_star:setText(a._data["star_number"])
a._lb_battle_name:setText(a._data["fortress_name"])
a._lb_power:setText("")
elseif g.ranklistConst.TOWER==a._type then
local p=string.format("%s%s",a._data["normal_layer"],lang("ranklist_tower_cell"))
a._lb_power:setText(p)
n=lang("ranklist_tower_num")
elseif g.ranklistConst.PASS_CITY==a._type then
local q=string.format("%s",a._data["pass_city_layer"])
a._lb_power:setText(q)
n=lang("guangka")
elseif g.ranklistConst.ALL_PLATFORM==a._type then
j=string.format("%s%s",a._data["praised_num"],lang("ranklist_praise"))
h=true
if a._data["rank_num"]==0 then
a._panel_rank:setVisible(false)
a._img_no_rank:setVisible(true)
else
if a._data["rank_num"]<=g.databaseManager.currentConfigReader:getAllRankShowLimit()then
a._panel_rank:setVisible(true)
a._img_no_rank:setVisible(false)
else
a._panel_rank:setVisible(false)
a._img_no_rank:setVisible(true)
end
end
a._lb_power:setText(tostring(a._data["fighting"]))
else
if g.ranklistConst.FIGHTING==a._type then
j=string.format("%s%s",a._data["praised_num"],lang("ranklist_praise"))
end
h=true
a._lb_power:setText(tostring(a._data["fighting"]))
end
end
elseif g.ranklistConst.LEGION_COPY==a._proxy.tabType then
if g.ranklistConst.LEGION_COPY_COPY==a._type then
i=true
a._lb_name:setText(k)
a._panel_legion_copy:setVisible(true)
local r=a._data["copy_far_id"]
local s=g.databaseManager.clanCopyReader:getChapterById(r)
local t=""
local u=""
if s then
t=s["chapter"]
u=s["name"]
end
a._lb_copy_number:setText(t)
a._lb_copy_name:setText(u)
a._lb_power:setText(" ")
f=false
else
a._lb_name:setText(a._data["uname"])
a._lb_name:setColor(e)
a._lb_power:setText(a._data["atk_damage"])
n=lang("ranklist_damage")
if g.ranklistConst.LEGION_ATTACK==a._type then
end
end
elseif g.ranklistConst.FIEND==a._proxy.tabType then
a._lb_name:setText(a._data["uname"])
a._lb_name:setColor(e)
a._lb_power:setText(a._data["atk_hp"])
n=lang("ranklist_damage")
elseif g.ranklistConst.REBEL==a._proxy.tabType then
a._lb_name:setText(a._data["uname"])
a._lb_name:setColor(e)
if g.ranklistConst.REBEL_MAX_DAMAGE==a._type then
a._lb_power:setText(a._data["rebel_max_damage"])
elseif g.ranklistConst.REBEL_DAMAGE==a._type then
a._lb_power:setText(a._data["rebel_damage"])
end
n=lang("ranklist_damage")
elseif g.ranklistConst.LEGION_BATTLE==a._proxy.tabType then
a._lb_power:setText(tostring(a._data["legion_week_exp"]))
a._lb_name:setText(k)
f=false
h=true
i=true
elseif g.ranklistConst.ARENACS==a._proxy.tabType then
local v=string.format("%s",a._data["uname"])
a._lb_name:setText(v)
a._lb_name:setColor(e)
if g.ranklistConst.ARENACS_PK==a._proxy.tabIndex then
a._lb_power:setText(a._data["fight_force"])
h=true
elseif g.ranklistConst.ARENACS_KILL==a._proxy.tabIndex then
a._lb_power:setText(a._data["kill_num"])
n=lang("kill_hurt")
elseif g.ranklistConst.ARENACS_STREAK==a._proxy.tabIndex then
a._lb_power:setText(a._data["max_conti_num"])
n=lang("streak")
end
elseif g.ranklistConst.ROB_GRAIN==a._proxy.tabType then
if g.ranklistConst.ROB_GRAIN_GUILD_GRAIN==a._proxy.tabIndex then
a._lb_power:setText(tostring(a._data["legion_grain"]))
a._lb_name:setText(k)
f=false
i=true
n=lang("translate_1239")
end
elseif g.ranklistConst.KING_ROAD==a._proxy.tabType then
a._panel_copy:setVisible(true)
a._lb_name:setText(a._data["uname"])
a._lb_name:setColor(e)
a._lb_star:setText(a._data["king_road_star_num"])
a._lb_battle_name:setText(a._data["king_road_copy_name"])
a._lb_power:setText("")
elseif g.ranklistConst.BROCHURE_COPY==a._proxy.tabType then
a._lb_name:setText(a._data["uname"])
a._lb_name:setColor(e)
a._lb_power:setText(a._data["score"])
n=lang("ui_556")
elseif g.ranklistConst.WORLD_CHAMPION==a._proxy.tabType then
local w=g.util:getPlatformNameByID_2(a._data["server_id"])
a._lb_name:setText(a._data["uname"]..w)
a._lb_name:setColor(e)
a._lb_power:setText(a._data["fight_force"])
j=string.format("%s%s",a._data["praised_num"],lang("ranklist_praise"))
end
a._lb_des:setText(n)
a._lb_praise:setText(j)
a._img_force:setVisible(h)
if h then
local x="public_word_duel_zhanli"
if g.ranklistConst.LEGION_BATTLE_GONGXIAN==a._type then
x="public_word_zhougongxian"
end
local y=string.format("%s%s.png",g.resPathConst.PublicWordSource,x)
a._img_force:loadTexture(y)
end
if f then
a:setHeadImage()
else
a:removeHeadImage()
end
a._img_legion_head:setVisible(i)
if i then
local z=g.databaseManager.clanIconReader:getIconPathById(a._data["legion_icon"])
if z then
a._img_legion_head:setScale(0.55)
a._img_legion_head:loadTexture(z)
end
end
local A=f or i
a._img_icon:setVisible(A)
end
function updatePraiseNum(a)
local b=string.format("%d%s",a._data["praised_num"],lang("ranklist_praise"))
a._lb_praise:setText(b)
end
_B(_M,"setHeadImage",7307,"removeHeadImage",2230,"createInstance",239) end)
_R("game/modules/ranklist/components/RanklistTabCell",function(...) module(...,_SU"BaseListViewCell",_PS)
RanklistProxy=_RM"ranklist.RanklistProxy"
_B(_M,"ctor",2412,"init",6855,"onTouchEvent",3963,"setSelected",3787,"cancelSelected",3788,"setData",5017,"btnHandler",2956)
function createEventTable(a)
local b={}
b["Button_meau"]=function()
if a.proxy.tabType==g.ranklistConst.NORMAL and a.tabIndex==g.ranklistConst.ALL_PLATFORM then
local b=g.databaseManager.currentConfigReader:getAllRankLevel()
if g.mainData.userdata.level>=b then
a:btnHandler()
else
g.alertSuspend:showAlert(string.format(lang("translate_2031"),b))
end
else
a:btnHandler()
end
end
return b
end
_B(_M,"createTabSound",1958) end)
