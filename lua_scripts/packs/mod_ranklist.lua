local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/ranklist/RanklistPanel",function()return function(...)
module(...,seeall("ui.BasePanel"),package.seeall)ListViewWithBaseCellAdapter=require("ui.ListViewWithBaseCellAdapter")
RanklistNormalContentCell=require("game.modules.ranklist.components.RanklistNormalContentCell")
RebelRankListRewardItem=require("game.modules.rebel.rankList.RebelRankListRewardItem")
BrochureCopyRankListRewardItem=require("game.modules.brochure.copy.BrochureCopyRankListRewardItem")
RankListFiendRewardItem=require("game.modules.ranklist.components.RankListFiendRewardItem")
RankListFiendSumRewardItem=require("game.modules.ranklist.components.RankListFiendSumRewardItem")
RanklistTabCell=require("game.modules.ranklist.components.RanklistTabCell")RanklistSelfNormalItem=require("game.modules.ranklist.components.RanklistSelfNormalItem")
RanklistFiendItem=require("game.modules.ranklist.components.RanklistFiendItem")RebelRankListComp=require("game.modules.rebel.rankList.RebelRankListComp")
BrochureCopyRankListRewardComp=require("game.modules.brochure.copy.BrochureCopyRankListRewardComp")
RanklistProxy=require("game.modules.ranklist.RanklistProxy")UIEffectUtil=require("ui.UIEffectUtil")
TopKingRanklistCell=require("game.modules.topKing.rank.TopKingRanklistCell")TopKingRankSelftem=require("game.modules.topKing.rank.TopKingRankSelftem")
_motion_tags=nil _selected_index=nil _panel_myrank_item=nil _lst_tab_index=nil _hero_armature=nil
_self_hero_data=nil _note_head_icon=nil _have_played_sound=nil
function dispose(self)if self.guide_has_zan~=true then g.guideManager:nextStep(self._guideDto)end self._motion_tags=nil
self._selected_index=nil self._lst_tab_index=nil self._self_hero_data=nil self._have_played_sound=nil if self._soundId then
AudioEngine.stopEffect(self._soundId)end sendNotification(g.noteConst.MAIN_UI_VISIBLE,true)if self.tabList then self.tabList:dispose()end
if self.contentList then self.contentList:dispose()end if self._panel_myrank_item then self._panel_myrank_item:dispose()
end if self._list_send_server then self._list_send_server=nil end self._flag_scrolling=nil self._can_send=nil
self._panel_myrank_item=nil self.proxy:clearData()self:removeNoter()self:clearData()self:removeHeroArmature()
super.dispose(self)g.guideManager:unregister(self)end
function clearData(self)self:removeHeadImage()if self._note_head_icon and hasNotification(self._note_head_icon,self)then
removeNotification(self._note_head_icon,self)end self._note_head_icon=nil end
function ctor(self,options,args)super.ctor(self)self._can_send=true self._motion_tags={}self.proxy=RanklistProxy:ins()
self.proxy:initData()args=args or{}self.proxy.tabType=args[1]or g.ranklistConst.NORMAL if args[2]then
self.proxy.tabIndex=args[2]else local tabIndex=nil if g.ranklistConst.NORMAL==self.proxy.tabType then if g.mainData.userdata.level>=g.databaseManager.currentConfigReader:getAllRankLevel()then
tabIndex=g.ranklistConst.ALL_PLATFORM else tabIndex=g.ranklistConst.FIGHTING end elseif g.ranklistConst.LEGION_COPY==self.proxy.tabType then
tabIndex=g.ranklistConst.LEGION_MEMBER_ATTACK elseif g.ranklistConst.FIEND==self.proxy.tabType then
tabIndex=g.ranklistConst.FIEND_RANK elseif g.ranklistConst.REBEL==self.proxy.tabType then tabIndex=g.ranklistConst.REBEL_MAX_DAMAGE
elseif g.ranklistConst.LEGION_BATTLE==self.proxy.tabType then tabIndex=g.ranklistConst.LEGION_BATTLE_GONGXIAN
elseif g.ranklistConst.ARENACS==self.proxy.tabType then tabIndex=g.ranklistConst.ARENACS_PK elseif g.ranklistConst.TOP_KING==self.proxy.tabType then
tabIndex=g.ranklistConst.KING_BENFU elseif g.ranklistConst.ROB_GRAIN==self.proxy.tabType then tabIndex=g.ranklistConst.ROB_GRAIN_GUILD_GRAIN
elseif g.ranklistConst.KING_ROAD==self.proxy.tabType then tabIndex=g.ranklistConst.KING_ROAD_STAR elseif g.ranklistConst.BROCHURE_COPY==self.proxy.tabType then
tabIndex=g.ranklistConst.BROCHURE_COPY_SCORE elseif g.ranklistConst.WORLD_CHAMPION==self.proxy.tabType then
tabIndex=g.ranklistConst.WORLD_CHAMPION_1 end self.proxy.tabIndex=tabIndex end self._selected_index=self.proxy:getActualIndex()
self._lst_tab_index=self.proxy.tabIndex self._self_hero_data={}self._self_hero_data["uname"]=g.mainData.userdata.uname
self._self_hero_data["level"]=g.mainData.userdata.level self._self_hero_data["pid"]=g.pid self._self_hero_data["utid"]=g.mainData.userdata.utid
self._self_hero_data["htid"]=g.mainData.herosData:getMajorHeroInfo()["htid"]self._self_hero_data["fight_force_max"]=g.mainData.userdata.fc
self._self_hero_data["dress_id"]=g.mainData.userdata.dress_id local heroInfo=g.mainData.herosData:getMajorHeroInfo()
self._self_hero_data["quality"]=heroInfo["quality"]self.proxy:checkDataAvialable(function(...)self:_dataReady()end);
end function _dataReady(self)g.stat.sendStat(g.pointConst.POINT_RANKLIST)self:addNoter()self:_initLayout()
self:panelReady()end function addNoter(self)regNotification(g.noteConst.RANKLIST_SELECT_TAB,self._onSelectTab,self)
regNotification(g.noteConst.RANKLIST_CONTENT_READY,self._updataContentSuccessed,self)regNotification(g.noteConst.RANKLIST_SELECTED_USER,self.updateHeroInfo,self)
regNotification(g.noteConst.NOTE_RANKLISE_PRAISE,self.receivePraiseNoter,self)regNotification(g.noteConst.NOTE_FRESH_RANKLISE_PRAISE,self.updatePraiseNum,self)
regNotification(g.noteConst.NOTE_RANKLIST_SELECTED,self.updateSelectIndex,self)end
function removeNoter(self)removeNotification(g.noteConst.RANKLIST_SELECT_TAB,self)removeNotification(g.noteConst.RANKLIST_CONTENT_READY,self)
removeNotification(g.noteConst.RANKLIST_SELECTED_USER,self)removeNotification(g.noteConst.NOTE_RANKLISE_PRAISE,self)
removeNotification(g.noteConst.NOTE_FRESH_RANKLISE_PRAISE,self)removeNotification(g.noteConst.NOTE_RANKLIST_SELECTED,self)
end function _initLayout(self)sendNotification(g.noteConst.MAIN_UI_VISIBLE,false)self.ranklistPanel=g.baseJsonUI:new("UI_rankList")
self:addWidget(self.ranklistPanel)self.ranklistPanel:addEvent(self:_createTabEvent())self.ranklistPanel:addTouchBeginSoundMap(self:_createTabSound())
self._panel_normal_row=self.ranklistPanel:getUIByName("Panel_normal")self._panel_rebelreward_row=self.ranklistPanel:getUIByName("Panel_reward")
self._panel_normal_row:setVisible(false)self._panel_rebelreward_row:setVisible(false)local tabListUI=self.ranklistPanel:getUIByName("ListView_leftMeau")
self.tabList=ListViewWithBaseCellAdapter:new()self.tabList:regUI(tabListUI,RanklistTabCell,160)self.tabList:resetData(self.proxy.tabArray[self.proxy.tabType])
local contentListUI=self.ranklistPanel:getUIByName("ListView_rankList")self.contentList=ListViewWithBaseCellAdapter:new()
if g.ranklistConst.REBEL_REWARD==self.proxy.tabIndex then self.contentList:regUI(contentListUI,RebelRankListRewardItem,110,10)
elseif g.ranklistConst.BROCHURE_COPY_REWARD==self.proxy.tabIndex then self.contentList:regUI(contentListUI,BrochureCopyRankListRewardItem,110,10)
elseif g.ranklistConst.FIEND_REWARD==self.proxy.tabIndex then self.contentList:regUI(contentListUI,RankListFiendRewardItem,110,10)
elseif g.ranklistConst.FIEND_SUM_REWARD==self.proxy.tabIndex then self.contentList:regUI(contentListUI,RankListFiendSumRewardItem,110,10)
elseif g.ranklistConst.KING_BENFU==self.proxy.tabIndex then self.contentList:regUI(contentListUI,TopKingRanklistCell,120,10)
else self.contentList:regUI(contentListUI,RanklistNormalContentCell,110,10)end self._panel_myrank=self.ranklistPanel:getUIByName("Panel_myRank")
if g.ranklistConst.TOP_KING==self.proxy.tabType then self._panel_myrank=self.ranklistPanel:getUIByName("Panel_topKing")
end self._img_bg_icon=self.ranklistPanel:getUIByName("Image_icon")self._lb_hero_level=self.ranklistPanel:getUIByName("Label_level")
self._lb_hero_name=self.ranklistPanel:getUIByName("Label_name")self._panel_hero=self.ranklistPanel:getUIByName("Panel_hero")
local panel_fight=self.ranklistPanel:getUIByName("Panel_fightNum")local gap=0 self._lb_force=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,gap)
panel_fight:addChild(self._lb_force)self._lb_force:setPosition(ccp(0,0))self._img_bg_icon:setVisible(false)
g.util.addLabelStroke(self._lb_hero_level)g.util.addLabelStroke(self._lb_hero_name)self._lb_left_praise=self.ranklistPanel:getUIByName("Label_limit_number")
g.util.addLabelStroke(self._lb_left_praise)self._lb_left_praise:setText("")self._listview=contentListUI
self._list_send_server={}self:refreshTabIndex()self:updateContent()end
function getButtonListData(self,data)local _data={}for _,tag in ipairs(data)do if tag==g.ranklistConst.ALL_PLATFORM then
if g.mainData.userdata.level>=g.databaseManager.currentConfigReader:getAllRankLevel()then table.insert(_data,tag)
end else table.insert(_data,tag)end end return _data end
function scrollingEvent(self,sender,eventType)if g.ranklistConst.NORMAL==self.proxy.tabIndex and self.proxy:getActualIndex()==g.ranklistConst.ALL_PLATFORM then
local percent=self._listview:getScrollToPercentVertical()or 0 local offSet=self.proxy:getListOffSet()
local send=self._list_send_server[offSet]if percent and percent>=90 and not send and self._can_send then
self._can_send=false self._list_send_server[offSet]=true local cb=function(data)for _,var in ipairs(data)do
self.contentList:addData(var)end self._can_send=true end self.proxy:sendListServer(cb)end end end
function updateContentList(self)if g.ranklistConst.REBEL==self.proxy.tabType or g.ranklistConst.FIEND==self.proxy.tabType or g.ranklistConst.BROCHURE_COPY==self.proxy.tabType then
local contentListUI=self.ranklistPanel:getUIByName("ListView_rankList")local need_remove=false local cell_class=nil
if g.ranklistConst.REBEL_REWARD==self.proxy.tabIndex then need_remove=true cell_class=RebelRankListRewardItem
self:updateHeroInfo({["data"]=self._self_hero_data})elseif g.ranklistConst.BROCHURE_COPY_REWARD==self.proxy.tabIndex then
need_remove=true cell_class=BrochureCopyRankListRewardItem self:updateHeroInfo({["data"]=self._self_hero_data})
elseif g.ranklistConst.FIEND_REWARD==self.proxy.tabIndex then need_remove=true cell_class=self.RankListFiendRewardItem
self:updateHeroInfo({["data"]=self._self_hero_data})elseif g.ranklistConst.FIEND_SUM_REWARD==self.proxy.tabIndex then
need_remove=true cell_class=self.RankListFiendSumRewardItem self:updateHeroInfo({["data"]=self._self_hero_data})
else if g.ranklistConst.REBEL_REWARD==self._lst_tab_index or g.ranklistConst.BROCHURE_COPY_REWARD==self._lst_tab_index or g.ranklistConst.FIEND_REWARD==self._lst_tab_index
or g.ranklistConst.FIEND_SUM_REWARD==self._lst_tab_index then cell_class=self.RanklistNormalContentCell
need_remove=true end end if need_remove and cell_class then if self.contentList then self.contentList:dispose()
self.contentList=nil end self.contentList=ListViewWithBaseCellAdapter:new()self.contentList:regUI(contentListUI,cell_class,110)
end end self._lst_tab_index=self.proxy.tabIndex self:updatePraiseNum()end
function _startMotion(self)self.contentList:setTouchMovedEnabled(false)local function endCb()self.contentList:setTouchMovedEnabled(true)
local pd=g.mainData and g.mainData.praiseData if pd then local cur_num=pd:getPraiseNumber()local max_num=pd:getPraiseMaxNumber()
if g.ranklistConst.FIGHTING==self.proxy.tabIndex and(max_num-cur_num)>0 then g.guideManager:register(self)
end end end g.motionManager:showItemsByStep(self.contentList:getShowAllCell(),endCb)end
function _onSelectTab(self,noter)self.proxy.tabIndex=noter.data self._selected_index=self.proxy:getActualIndex()
self:refreshTabIndex()self:updateContent()end
function _updataContentSuccessed(self,noter)self:refreshContent();self:refreshSelfData();end
function updateContent(self)self.proxy:updateContentByTabIndex()end
function refreshTabIndex(self)g.guideManager:nextStep(self._guideDto)self.contentList:setTouchMovedEnabled(true)
self.tabList:selectedIndex(self._selected_index)end
function refreshContent(self)self:updateContentList()local datas=self.proxy:getContentData()self.contentList:resetData(datas)
local select_index=1 if#datas>0 then self._img_bg_icon:setVisible(true)self.contentList:selectedIndex(select_index)
else self._img_bg_icon:setVisible(false)self:removeHeroArmature()end local state=self._motion_tags[self._selected_index]
if not state then self:_startMotion()self._motion_tags[self._selected_index]=true end local cell=self.contentList:getCellByIndex(select_index)
if cell then cell:bgHandler(true)else self._have_played_sound=true end if not self._flag_scrolling then
self.contentList:regScorllViewEventCb(self.scrollingEvent,self)self._flag_scrolling=true end end
function initSelfInfo(self)local class=nil local pos=ccp(0,0)if g.ranklistConst.TOP_KING==self.proxy.tabType then
class=TopKingRankSelftem elseif g.ranklistConst.FIEND==self.proxy.tabType then class=self.RanklistFiendItem
elseif g.ranklistConst.REBEL==self.proxy.tabType then class=RebelRankListComp elseif g.ranklistConst.BROCHURE_COPY==self.proxy.tabType then
class=BrochureCopyRankListRewardComp else class=self.RanklistSelfNormalItem end if class then self._panel_myrank_item=class:new()
self._panel_myrank_item:setPosition(pos)self._panel_myrank:addChild(self._panel_myrank_item)end end
function refreshSelfData(self)if not self._panel_myrank_item then self:initSelfInfo()end if self._panel_myrank_item then
self._panel_myrank_item:setData(self.proxy.tabIndex,self.proxy:getSelfContent())end end
function receivePraiseNoter(self,noter)local data=noter.data if not data then return end local index=data["index"]
local is_self=data["is_self"]if index and index>0 then local datas=self.proxy:getContentData()local cur_data=datas[index]
self.contentList:changeDataAtIndex(index,cur_data)end if is_self then self:refreshSelfData()end self:updatePraiseNum()
local pd=g.mainData and g.mainData.praiseData if pd then local cur_num=pd:getPraiseNumber()local max_num=pd:getPraiseMaxNumber()
if math.max(max_num-cur_num,0)==0 or g.ranklistConst.WORLD_CHAMPION==self.proxy.tabType then self:_updataContentSuccessed()
end elseif g.ranklistConst.WORLD_CHAMPION==self.proxy.tabType then self:_updataContentSuccessed()end end
function updatePraiseNum(self)local show_prise=false if g.ranklistConst.LEVEL==self.proxy.tabIndex or g.ranklistConst.FIGHTING==self.proxy.tabIndex
or g.ranklistConst.ALL_PLATFORM==self.proxy.tabIndex then show_prise=true end local pd=g.mainData and g.mainData.praiseData
local show_praise_ui=show_prise and pd~=nil self._lb_left_praise:setVisible(show_praise_ui)if show_praise_ui then
local cur_num=pd:getPraiseNumber()local max_num=pd:getPraiseMaxNumber()local left_num=math.max(max_num-cur_num,0)
local str=string.format("%s:%d",lang("ranklist_left_praise"),left_num)self._lb_left_praise:setText(str)
end if g.ranklistConst.WORLD_CHAMPION==self.proxy.tabType and g.mainData and g.mainData.worldChampionData then
local cur_num=g.mainData.worldChampionData:getPraiseNumber()local max_num=g.mainData.worldChampionData:getPraiseMaxNumber()
local left_num=math.max(max_num-cur_num,0)local str=string.format("%s:%d",lang("ranklist_left_praise"),left_num)
self._lb_left_praise:setText(str)self._lb_left_praise:setVisible(true)end end
function removeHeroArmature(self)if self._lihui_sprite then self._lihui_sprite:dispose()self._lihui_sprite:removeFromParentAndCleanup(true)
end self._lihui_sprite=nil end
function updateHeroInfo(self,noter)local data=noter.data if not data then self._have_played_sound=true
return end self:removeHeroArmature()local name=data["uname"]local level=data["level"]local dress_id=data["dress_id"]
local server_id=data["server_id"]if server_id then local server_name=string.format(".s%s",server_id%10000)
name=name..server_name end if g.ranklistConst.WORLD_CHAMPION==self.proxy.tabType then local server_name=g.util:getPlatformNameByID_2(server_id)
name=name..server_name end self._lb_hero_level:setText(string.format("LV.%d",level))self._lb_hero_name:setText(name)
local quality=data["quality"]if not quality or quality==0 then quality=1 end local name_color=ccc3(g.qualityColourConst.getColourByQualityId(quality))
self._lb_hero_name:setColor(name_color)self._lb_force:setText(data["fight_force_max"])local htid=data["htid"]
if htid then local hero_reader=g.databaseManager.heroReader:getInfoById(htid)local lh_id=nil local sex=hero_reader["sex"]
if tonumber(dress_id)and tonumber(dress_id)>0 then local record=g.databaseManager.fashionReader:getRowById(dress_id)
lh_id=(record and record["lihui_id"]and record["lihui_id"][sex])or hero_reader["lh_id"]else lh_id=hero_reader["lh_id"]
end if lh_id then self._lihui_sprite=g.spineSpriteManager:getLihuiSprite(lh_id)self._lihui_sprite:setScale(0.9)
self._panel_hero:addChild(self._lihui_sprite)end if not self._have_played_sound then local sound_id=1008
if sex==2 then sound_id=1010 end self._soundId=AudioEngine.playEffectByID(sound_id)self._have_played_sound=true
end end self:setHeadImage(data)end
function updateSelectIndex(self,noter)if noter and noter["data"]then local data=noter["data"]local rank=data["rank"]
if rank and self.contentList then self.contentList:selectedIndex(rank)end end end
function setHeadImage(self,data)if not data then return end self:clearData()local pid=data["pid"]local utid=data["utid"]
local quality=data["quality"]local dress_id=data["dress_id"]local avatar_id=data["avatar_id"]or 0 local note_const="note_ranklist_user_head"
local note="note_ranklist_head_icon"self._note_head_icon=string.format("%s_%s_%s",note,pid,utid)if not hasNotification(self._note_head_icon,self)then
regNotification(self._note_head_icon,self.addHeadHandler,self)end self._img_head=g.userHeadManager:getUserHead(pid,nil,80,80,utid,self._note_head_icon,quality,dress_id)
self:addHeadImage()self._head_frame=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,avatar_id,
nil,g.priceTypeConst.TYPE_2)self._head_frame:setHeadFrameId(avatar_id,80)self._head_frame:setAnchorPoint(ccp(0.5,0.5))
self._img_bg_icon:addChild(self._head_frame)end
function addHeadHandler(self,noter)self._img_head=noter.data self:addHeadImage()end
function addHeadImage(self)self._img_head:ignoreAnchorPointForPosition(false)self._img_head:setAnchorPoint(ccp(0.5,0.5))
self._img_bg_icon:addNode(self._img_head)end
function removeHeadImage(self)if self._img_head and not tolua.isnull(self._img_head)then self._img_head:removeFromParentAndCleanup(true)
self._img_head=nil end if self._head_frame and not tolua.isnull(self._head_frame)then self._head_frame:dispose()
self._head_frame:removeFromParentAndCleanup(true)end self._head_frame=nil end
function _createTabEvent(self)local tab={}tab["Button_back"]=function()self:close()end return tab end
function _createTabSound(self)local tab={}tab["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK return tab
end function getName(self)return g.panelNameConst.ranklistPanel end
function getGuideName(self)return"RanklistPanel"end
function guideProcess(self,guideDto)self._guideDto=guideDto local nextStep=function()self.guide_has_zan=true
g.guideManager:nextStep(guideDto)self.contentList:setTouchMovedEnabled(true)end local btn=nil if guideDto.subFlag==2 then
self.contentList:setTouchMovedEnabled(false)local cell=self.contentList:getCellByIndex(1)btn=cell:getGuideBtn()
cell:regGuideNextStepCb(nextStep)self:_guideLogic(btn)elseif guideDto.subFlag==3 then g.guideManager:nextStep(guideDto)
end end function _guideLogic(self,btn)local _x,_y=btn:getPosition()local _size=btn:getSize()local pos=btn:getParent():convertToWorldSpace(ccp(_x,_y))
pos=g.util:adapterPosition(pos,false)if self._guideDto.isLock then g.guideUIManager:lockScreen(pos,_size.width/2,_size.height/2)
if self._guideDto.isBlackBg then g.guideUIManager:setBlack(pos,_size.width/2,_size.height/2)end end g.guideUIManager:showGuideFrame(pos,_size.width/2,_size.height/2)
end function guideClear(self)self._guideDto=nil end
end end,true)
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
_R("game/modules/ranklist/components/RanklistNormalContentCell",function()return function(...)
module(...,seeall("game.modules.ranklist.components.RanklistBaseContentCell"),package.seeall)
RanklistProxy=require("game.modules.ranklist.RanklistProxy");FormationProxy=require("game.modules.formation.FormationProxy"):ins()
HeroFormationInfo=require("game.struct.heroOther.HeroFormationInfo")HeadIcon=require("ui.headIcon.headIcon")
_lst_is_send=nil _show_praise=nil _ALLPLATFORM_FIGHT_FUNCTION=false
function dispose(self)self._lst_is_send=nil self._show_praise=nil self:clearData()self:removeNoter()super.dispose(self)
end function addNoter(self)regNotification(g.noteConst.NOTE_FRESH_RANKLISE_PRAISE,self.clearPraise,self)
end function removeNoter(self)removeNotification(g.noteConst.NOTE_FRESH_RANKLISE_PRAISE,self)end
function ctor(self)super.ctor(self)self._img_choose=self.contentPanel:getUIByName("Image_choose")self._img_choose:setVisible(false)
self._img_bg=self.contentPanel:getUIByName("Image_bg")self.headIcon=self.contentPanel:getUIByName("Image_iconBg")
self.nameLabel=self.contentPanel:getUIByName("Label_name")self.name2Label=self.contentPanel:getUIByName("Label_gangName")
self.numLabel=self.contentPanel:getUIByName("Label_number")self._lb_des=self.contentPanel:getUIByName("Label_rankName")
self.zhanLiImg=self.contentPanel:getUIByName("Image_word_zhanli")self.zhanLiPnl=self.contentPanel:getUIByName("Panel_zhanli")
self.ZDLLab=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)self.zhanLiPnl:addChild(self.ZDLLab)
self.panel_copy=self.contentPanel:getUIByName("Panel_fuben")self.starIcon=self.contentPanel:getUIByName("Image_star")
self.starLabel=self.contentPanel:getUIByName("Label_starNumber")self.copyLabel=self.contentPanel:getUIByName("Label_battle_name")
self.panel_legion_copy=self.contentPanel:getUIByName("Panel_fuben_clan")self.lb_copy_number=self.contentPanel:getUIByName("Label_copyNumber")
self.lb_copy_name=self.contentPanel:getUIByName("Label_copy_name")self._img_legion_head=self.contentPanel:getUIByName("Image_clan")
self._btn_praise=self.contentPanel:getUIByName("Button_praise")self._lb_praise=self.contentPanel:getUIByName("Label_praise_number")
g.util.addLabelStroke(self._lb_praise)self.contentPanel:addEvent(self:createEventTable())self.contentPanel:addTouchBeginSoundMap(self:createTabSound())
g.util.addLabelStroke(self.nameLabel)self:addNoter()Logger.showTrace("=================是这里么 = %s",self.proxy.tabType)
end function getContentPanel(self)return g.baseJsonUI:new("UI_rankList_ranking")end
function refreshContent(self)self:clearData()local default_color=ccc3(0x1d,0xd7,0xfd)self.nameLabel:setColor(default_color)
local quality=self.data.quality if quality==0 then quality=1 end local name_color=ccc3(g.qualityColourConst.getColourByQualityId(quality))
self.panel_copy:setVisible(false)self.panel_legion_copy:setVisible(false)local show_head=true local show_legion_head=false
local is_update=false local praise_show=false local legion_name_str=""if self.data["legion_name"]and string.len(self.data["legion_name"])>0 then
legion_name_str=string.format("[%s]",self.data["legion_name"])end local level_str=string.format("%s",self.data["level"])
local legion_level_str=string.format("LV.%s",self.data["legion_level"])if(g.ranklistConst.FIGHTING==self.proxy.tabIndex or
g.ranklistConst.ALL_PLATFORM==self.proxy.tabIndex or g.ranklistConst.LEGION_FIGHTING==self.proxy.tabIndex or
g.ranklistConst.ARENA==self.proxy.tabIndex or g.ranklistConst.LEGION_BATTLE_GONGXIAN==self.proxy.tabIndex or
g.ranklistConst.ARENACS_PK==self.proxy.tabIndex or g.ranklistConst.WORLD_CHAMPION_1==self.proxy.tabIndex or
g.ranklistConst.WORLD_CHAMPION_2==self.proxy.tabIndex or g.ranklistConst.WORLD_CHAMPION_3==self.proxy.tabIndex or
g.ranklistConst.WORLD_CHAMPION_4==self.proxy.tabIndex or g.ranklistConst.WORLD_CHAMPION_5==self.proxy.tabIndex or
g.ranklistConst.WORLD_CHAMPION_6==self.proxy.tabIndex)then self.zhanLiImg:setVisible(true)self.numLabel:setVisible(false)
local fight_pos=ccp(self.zhanLiPnl:getPosition())local pic_name="public_word_duel_zhanli"if g.ranklistConst.LEGION_BATTLE_GONGXIAN==self.proxy.tabIndex then
pic_name="public_word_zhougongxian"end local pic_path=string.format("%s%s.png",g.resPathConst.PublicWordSource,pic_name)
self.zhanLiImg:loadTexture(pic_path)fight_pos.x=self.zhanLiImg:getSize().width*0.5+5 self.zhanLiPnl:setPosition(fight_pos)
else self.zhanLiImg:setVisible(false)self.numLabel:setVisible(true)end local des_txt=""if g.ranklistConst.NORMAL==self.proxy.tabType then
if g.ranklistConst.LEGION_FIGHTING==self.proxy.tabIndex then self.nameLabel:setText(legion_name_str)self.name2Label:setText(legion_level_str)
self.ZDLLab:setText(self.data["legion_fighting"])show_head=false show_legion_head=true else if g.ranklistConst.ALL_PLATFORM==self.proxy.tabIndex then
local sid=tonumber(self.data["server_id"])or 0 local serverName=string.format(".s%s",sid%10000)self.nameLabel:setText(string.format("%s%s",tostring(self.data["uname"]or""),serverName))
else self.nameLabel:setText(tostring(self.data["uname"]or""))end self.nameLabel:setColor(name_color)self.name2Label:setText(legion_name_str)
if g.ranklistConst.LEVEL==self.proxy.tabIndex then self.numLabel:setText(level_str)praise_show=true
des_txt=lang("level")elseif g.ranklistConst.COPY==self.proxy.tabIndex then self.panel_copy:setVisible(true)
self.starLabel:setText(self.data["star_number"])self.copyLabel:setText(self.data["fortress_name"])self.numLabel:setText("")
elseif g.ranklistConst.TOWER==self.proxy.tabIndex then local str=string.format("%s",self.data["normal_layer"])
self.numLabel:setText(str)des_txt=lang("ranklist_tower_num")elseif g.ranklistConst.PASS_CITY==self.proxy.tabIndex then
local str=string.format("%s",self.data["pass_city_layer"])self.numLabel:setText(str)des_txt=lang("guangka")
elseif g.ranklistConst.ALL_PLATFORM==self.proxy.tabIndex then praise_show=true self.numLabel:setText(tostring(self.data["fighting"]))
self.ZDLLab:setText(self.data["fighting"])else if g.ranklistConst.FIGHTING==self.proxy.tabIndex then
praise_show=true end self.numLabel:setText(tostring(self.data["fighting"]))self.ZDLLab:setText(self.data["fighting"])
end end elseif g.ranklistConst.LEGION_COPY==self.proxy.tabType then if g.ranklistConst.LEGION_COPY_COPY==self.proxy.tabIndex then
self.panel_legion_copy:setVisible(true)self.nameLabel:setText(legion_name_str)self.name2Label:setText(self.data["fight_force"])
local copy_id=self.data["copy_far_id"]local db_reader=g.databaseManager.clanCopyReader:getChapterById(copy_id)
local chapter=""local name=""if db_reader then chapter=db_reader["chapter"]name=db_reader["name"]end self.lb_copy_number:setText(chapter)
self.lb_copy_name:setText(name)self.numLabel:setText(" ")show_head=false show_legion_head=true else self.nameLabel:setText(self.data["uname"])
self.nameLabel:setColor(name_color)self.name2Label:setText(level_str)self.numLabel:setText(self.data["atk_damage"])
if g.ranklistConst.LEGION_ATTACK==self.proxy.tabIndex then self.name2Label:setText(legion_name_str)end
des_txt=lang("ranklist_damage")end elseif g.ranklistConst.FIEND==self.proxy.tabType then self.nameLabel:setText(self.data["uname"])
self.nameLabel:setColor(name_color)self.numLabel:setText(self.data["atk_hp"])des_txt=lang("ranklist_damage")
self.name2Label:setText("")elseif g.ranklistConst.REBEL==self.proxy.tabType then self.nameLabel:setText(self.data["uname"])
self.nameLabel:setColor(name_color)self.name2Label:setText(self.data["fight_force_max"])if g.ranklistConst.REBEL_MAX_DAMAGE==self.proxy.tabIndex then
self.numLabel:setText(self.data["rebel_max_damage"])elseif g.ranklistConst.REBEL_DAMAGE==self.proxy.tabIndex then
self.numLabel:setText(self.data["rebel_damage"])end des_txt=lang("ranklist_damage")elseif g.ranklistConst.LEGION_BATTLE==self.proxy.tabType then
self.nameLabel:setText(legion_name_str)self.name2Label:setText(legion_level_str)self.ZDLLab:setText(self.data["legion_week_exp"])
show_head=false show_legion_head=true elseif g.ranklistConst.ARENACS==self.proxy.tabType then local name_str=string.format("%s[%s]",self.data["uname"],self.data["server_name"])
self.nameLabel:setText(name_str)self.nameLabel:setColor(name_color)self.name2Label:setText("")if g.ranklistConst.ARENACS_PK==self.proxy.tabIndex then
self.ZDLLab:setText(self.data["fighting"])elseif g.ranklistConst.ARENACS_KILL==self.proxy.tabIndex then
self.numLabel:setText(self.data["kill_num"])des_txt=lang("kill_hurt")elseif g.ranklistConst.ARENACS_STREAK==self.proxy.tabIndex then
self.numLabel:setText(self.data["max_conti_num"])des_txt=lang("streak")end elseif g.ranklistConst.ROB_GRAIN==self.proxy.tabType then
if g.ranklistConst.ROB_GRAIN_GUILD_GRAIN==self.proxy.tabIndex then self.nameLabel:setText(legion_name_str)
self.name2Label:setText(legion_level_str)self.numLabel:setText(self.data["legion_grain"])show_head=false
show_legion_head=true des_txt=lang("translate_1239")end elseif g.ranklistConst.KING_ROAD==self.proxy.tabType then
self.panel_copy:setVisible(true)self.nameLabel:setText(self.data["uname"])self.nameLabel:setColor(name_color)
self.name2Label:setText(legion_name_str)self.starLabel:setText(self.data["king_road_star_num"])self.copyLabel:setText(self.data["king_road_copy_name"])
self.numLabel:setText("")elseif g.ranklistConst.BROCHURE_COPY==self.proxy.tabType then self.nameLabel:setText(self.data["uname"])
self.nameLabel:setColor(name_color)self.name2Label:setText(legion_name_str)local str=string.format("%s",self.data["score"])
self.numLabel:setText(str)des_txt=lang("ui_556")elseif g.ranklistConst.WORLD_CHAMPION==self.proxy.tabType then
local sid=tonumber(self.data["server_id"])or 0 local serverName=g.util:getPlatformNameByID_2(sid)self.nameLabel:setText(string.format("%s%s",tostring(self.data["uname"]or""),tostring(serverName or"")))
self.nameLabel:setColor(name_color)self.name2Label:setText(" ")self.ZDLLab:setText(self.data["fighting"])
self.worldPraise_show=true end self._lb_des:setText(des_txt)self._show_praise=praise_show self._btn_praise:setVisible(praise_show)
if praise_show then local cur_num=g.mainData.praiseData:getPraiseNumber()local max_num=g.mainData.praiseData:getPraiseMaxNumber()
if cur_num>=max_num then g.util:shader(self._btn_praise,1)else g.util:shader(self._btn_praise,0)end local praised_num=self.data["praised_num"]
self._lb_praise:setText(string.format("%d%s",praised_num,lang("ranklist_praise")))elseif self.worldPraise_show then
local cur_num=g.mainData.worldChampionData:getPraiseNumber()local max_num=g.mainData.worldChampionData:getPraiseMaxNumber()
if cur_num>=max_num then g.util:shader(self._btn_praise,1)else g.util:shader(self._btn_praise,0)end local praised_num=self.data["praised_num"]
self._btn_praise:setVisible(true)self._lb_praise:setText(string.format("%d%s",praised_num,lang("ranklist_praise")))
end if show_head then if self.proxy:checkHeadCanClicked(self.contentIndex)then self.headIcon:setTouchEnabled(true)
else self.headIcon:setTouchEnabled(false)end self:setHeadImage()else self:_removeHeadImage()self.headIcon:setTouchEnabled(false)
end self._img_legion_head:setVisible(show_legion_head)if show_legion_head then local path=g.databaseManager.clanIconReader:getIconPathById(self.data["legion_icon"])
if path then self._img_legion_head:setScale(0.55)self._img_legion_head:loadTexture(path)end end local show_icon=show_head or show_legion_head
self.headIcon:setVisible(show_icon)self._lst_is_send=true end
function clearPraise(self)if self._show_praise then g.util:shader(self._btn_praise,0)end end
function setHeadImage(self)local quality=self.data.quality local dress_id=self.data.dress_id self:_removeHeadImage()
local avatar_id=self.data.avatar_id or 0 local title_id=self.data.title_id self.headImage=HeadIcon:new()
local t_data={utid=self.data.utid,size=80,quality=quality,fashionId=dress_id,frameId=avatar_id,title_id=title_id,
}self.headImage:setData(t_data)self.headIcon:addChild(self.headImage)end
function _removeHeadImage(self)if self.headImage then self.headImage:removeFromParentAndCleanup(true)self.headImage=nil
end end function clearData(self)self:_removeHeadImage()end
function headHanlder(self)if self.proxy:checkHeadCanClicked(self.contentIndex)then local frienddata=self.proxy:getFriendMoreData(self.contentIndex)
if g.ranklistConst.NORMAL==self.proxy.tabType and g.ranklistConst.ALL_PLATFORM==self.proxy.tabIndex then
if _ALLPLATFORM_FIGHT_FUNCTION then frienddata.server_id=self.data["server_id"]frienddata.panelType="all_platform"
g.network:sendMsg("top.getAttackNum",function(ret,args)frienddata.worldPkNum=ret g.moduleManager.open(g.panelNameConst.friendMorePanel,frienddata)
end,{})else local serverId,pid,uid=self.data["server_id"],self.data["pid"],self.data["uid"]g.network:sendMsg("top.getWorldFormation",
function(ret,args)self:onGetFormation(ret,args)end,{serverId,pid,uid})return end elseif g.ranklistConst.WORLD_CHAMPION==self.proxy.tabType then
g.moduleManager.open(g.panelNameConst.worldChampionPlayerInfoPanel,{npcData={extra=frienddata}})else g.moduleManager.open(g.panelNameConst.friendMorePanel,frienddata)
end end end function onGetFormation(self,ret,args,callback)local heroFormationInfo=HeroFormationInfo:new()
heroFormationInfo:init(ret)FormationProxy:ins().heroFormationInfo=heroFormationInfo g.moduleManager.open(g.sceneNameConst.formationSceneOther,{["ban_touch_all"]=true},true)
if(callback)then callback()end end
function setSelected(self)self._img_choose:setVisible(true)self._img_bg:setTouchEnabled(false)end
function cancelSelected(self)self._img_choose:setVisible(false)self._img_bg:setTouchEnabled(true)end
function bgHandler(self,not_play_sound)if not self.data then return end local show_hero=true if self.data.pid then
sendNotification(g.noteConst.RANKLIST_SELECTED_USER,self.data)else if g.ranklistConst.LEGION_FIGHTING==self.proxy.tabIndex or
g.ranklistConst.LEGION_COPY_COPY==self.proxy.tabIndex or g.ranklistConst.LEGION_BATTLE_GONGXIAN==self.proxy.tabIndex then
if self.data.legion_id then self.proxy:onSendGetGuildLeaderInfo(self.data.legion_id)end elseif g.ranklistConst.ROB_GRAIN_GUILD_GRAIN==self.proxy.tabIndex then
if self.data.legion_id then self.proxy:onSendGetCrossGuildLeaderInfo(self.data.server_id,self.data.legion_id)
end end end if not not_play_sound then AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)end
local noter={}noter["rank"]=self.contentIndex sendNotification(g.noteConst.NOTE_RANKLIST_SELECTED,noter)
end function createTabSound(self)local t={}t["Image_iconBg"]=g.soundConst.SOUND_UI_NORMAL_CLICK t["Button_praise"]=g.soundConst.SOUND_RANKLIST_PRAISE
return t end function praiseHandler(self)if self._lst_is_send then local is_send if g.ranklistConst.NORMAL==self.proxy.tabType and g.ranklistConst.ALL_PLATFORM==self.proxy.tabIndex then
is_send=self.proxy:onSendPraiseWFF(self.proxy.tabIndex,self.data.server_id,self.data.pid,self.rankIndex)
elseif g.ranklistConst.WORLD_CHAMPION==self.proxy.tabType then is_send=self.proxy:worldChampionPraise(self.data.server_id,self.data.pid,self.rankIndex)
else is_send=self.proxy:onSendPraise(self.proxy.tabIndex,self.data.uid,self.rankIndex)end if is_send then
self._lst_is_send=nil end self:guideNextStep()end end
function createEventTable(self)local t={}t["Image_iconBg"]=function()self:headHanlder()end t["Button_praise"]=function()self:praiseHandler()end
t["Image_bg"]=function()self:bgHandler()end return t end
function getGuideBtn(self)return self._btn_praise end
function regGuideNextStepCb(self,cb)self._nextStepGuideCb=cb end
function guideNextStep(self)if self._nextStepGuideCb~=nil then self._nextStepGuideCb()self._nextStepGuideCb=nil
end end
end end,true)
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
