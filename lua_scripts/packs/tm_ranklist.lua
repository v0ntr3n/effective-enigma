local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RT=_P.rt local _RS=_P.rs local _RU=_P.ru
_R("game/game_TM/modules_TM/ranklist/RanklistPanel",function()return function(...)
module(...,seeall("game.modules.ranklist.RanklistPanel"),package.seeall)RanklistNormalContentCell=require("game.game_TM.modules_TM.ranklist.components.RanklistNormalContentCell")
RankListFiendRewardItem=require("game.game_TM.modules_TM.ranklist.components.RankListFiendRewardItem")
RankListFiendSumRewardItem=require("game.game_TM.modules_TM.ranklist.components.RankListFiendSumRewardItem")
RanklistTabCell=require("game.game_TM.modules_TM.ranklist.components.RanklistTabCell")
RanklistSelfNormalItem=require("game.game_TM.modules_TM.ranklist.components.RanklistSelfNormalItem")
RanklistFiendItem=require("game.game_TM.modules_TM.ranklist.components.RanklistFiendItem")RanklistProxy=require("game.game_TM.modules_TM.ranklist.RanklistProxy")
function ctor(self,options,args)super.super.ctor(self)self._can_send=true self._motion_tags={}self.proxy=RanklistProxy:ins()
self.proxy:initData()args=args or{}self.proxy.tabType=args[1]or g.ranklistConst.NORMAL if args[2]then
self.proxy.tabIndex=args[2]else local tabIndex=nil if g.ranklistConst.NORMAL==self.proxy.tabType then
tabIndex=1 elseif g.ranklistConst.LEGION_COPY==self.proxy.tabType then tabIndex=g.ranklistConst.LEGION_MEMBER_ATTACK
elseif g.ranklistConst.FIEND==self.proxy.tabType then tabIndex=g.ranklistConst.FIEND_RANK elseif g.ranklistConst.REBEL==self.proxy.tabType then
tabIndex=g.ranklistConst.REBEL_MAX_DAMAGE elseif g.ranklistConst.LEGION_BATTLE==self.proxy.tabType then
tabIndex=g.ranklistConst.LEGION_BATTLE_GONGXIAN elseif g.ranklistConst.ARENACS==self.proxy.tabType then
tabIndex=g.ranklistConst.ARENACS_PK elseif g.ranklistConst.TOP_KING==self.proxy.tabType then tabIndex=g.ranklistConst.KING_BENFU
elseif g.ranklistConst.ROB_GRAIN==self.proxy.tabType then tabIndex=g.ranklistConst.ROB_GRAIN_GUILD_GRAIN
elseif g.ranklistConst.KING_ROAD==self.proxy.tabType then tabIndex=g.ranklistConst.KING_ROAD_STAR elseif g.ranklistConst.BROCHURE_COPY==self.proxy.tabType then
tabIndex=g.ranklistConst.BROCHURE_COPY_SCORE elseif g.ranklistConst.WORLD_CHAMPION==self.proxy.tabType then
tabIndex=g.ranklistConst.WORLD_CHAMPION_1 elseif g.ranklistConst.TM_WORLD_CHAMPION==self.proxy.tabType then
tabIndex=g.ranklistConst.WORLD_CHAMPION_TM elseif 2001==self.proxy.tabType then tabIndex=g.ranklistConst.WORLD_CHAMPION_TM
end self.proxy.tabIndex=tabIndex end self._selected_index=self.proxy:getActualIndex()self._lst_tab_index=self.proxy.tabIndex
self._self_hero_data={}self._self_hero_data["uname"]=g.mainData_TM.userdata.uname self._self_hero_data["level"]=g.mainData_TM.userdata.level
self._self_hero_data["pid"]=g.pid self._self_hero_data["utid"]=g.mainData_TM.userdata.utid self._self_hero_data["htid"]=g.mainData_TM.herosData:getMajorHeroInfo()["htid"]
self._self_hero_data["fight_force_max"]=g.mainData_TM.userdata.fc self._self_hero_data["dress_id"]=g.mainData_TM.userdata.dress_id
local heroInfo=g.mainData_TM.herosData:getMajorHeroInfo()self._self_hero_data["quality"]=heroInfo["quality"]
self.proxy:checkDataAvialable(function(...)self:_dataReady()end);end
function _dataReady(self)self:addNoter()self:_initLayout()self:panelReady()end
function _initLayout(self)self.ranklistPanel=g.baseJsonUI:new("UI_rankList")self:addWidget(self.ranklistPanel)
self.ranklistPanel:addEvent(self:_createTabEvent())self.ranklistPanel:addTouchBeginSoundMap(self:_createTabSound())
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
function refreshTabIndex(self)self.contentList:setTouchMovedEnabled(true)self.tabList:selectedIndex(self._selected_index)
end function updatePraiseNum(self)local show_prise=false local pd=g.mainData and g.mainData.praiseData
local show_praise_ui=show_prise and pd~=nil self._lb_left_praise:setVisible(show_praise_ui)if show_praise_ui then
local cur_num=pd:getPraiseNumber()local max_num=pd:getPraiseMaxNumber()local left_num=math.max(max_num-cur_num,0)
local str=string.format("%s:%d",lang("ranklist_left_praise"),left_num)self._lb_left_praise:setText(str)
end if g.ranklistConst.WORLD_CHAMPION==self.proxy.tabType and g.mainData and g.mainData.worldChampionData then
local cur_num=g.mainData.worldChampionData:getPraiseNumber()local max_num=g.mainData.worldChampionData:getPraiseMaxNumber()
local left_num=math.max(max_num-cur_num,0)local str=string.format("%s:%d",lang("ranklist_left_praise"),left_num)
self._lb_left_praise:setText(str)self._lb_left_praise:setVisible(true)end end
function updateHeroInfo(self,noter)local data=noter.data if not data then self._have_played_sound=true
return end self:removeHeroArmature()local name=data["uname"]local level=data["level"]local dress_id=data["dress_id"]
local server_id=data["server_id"]local plat=data["plat"]or""if server_id then local server_name=string.format(".s%s",server_id%10000)
name=name..server_name end if g.ranklistConst.WORLD_CHAMPION==self.proxy.tabType then local server_name=g.util:getPlatformNameByID_2(server_id)
name=name..server_name end if g.ranklistConst.NORMAL==self.proxy.tabType and self.proxy.tabIndex==g.ranklistConst.PASS_SERVER then
end self._lb_hero_level:setText(string.format("LV.%d",level))self._lb_hero_name:setText(name)local quality=data["quality"]
if not quality or quality==0 then quality=1 end local name_color=ccc3(g.qualityColourConst.getColourByQualityId(quality))
self._lb_hero_name:setColor(name_color)self._lb_force:setText(data["fight_force_max"])local htid=data["htid"]
if htid then local hero_reader=g.databaseManager.heroReader:getInfoById(htid)local lh_id=nil local sex=hero_reader["sex"]
local scale=0.9 if tonumber(dress_id)and tonumber(dress_id)>0 then local record=g.databaseManager.fashionReader:getRowById(dress_id)
lh_id=(record and record["lihui_id"]and record["lihui_id"][sex])or hero_reader["lh_id"]scale=(record and record["rank_scale"])or 0.9
else lh_id=hero_reader["lh_id"]end if lh_id then self._lihui_sprite=g.spineSpriteManager:getLihuiSprite(lh_id)
self._lihui_sprite:setScale(scale)self._panel_hero:addChild(self._lihui_sprite)end if not self._have_played_sound then
local sound_id=1008 if sex==2 then sound_id=1010 end self._soundId=AudioEngine.playEffectByID(sound_id)
self._have_played_sound=true end end self:setHeadImage(data)end
end end,true)
_R("game/game_TM/modules_TM/ranklist/RanklistProxy",function()return function(...)
module(...,seeall("core.BaseProxy"),package.seeall)RanklistListItemDto=require("game.game_TM.struct_TM.ranklist.RanklistListItemDto")
tabType=0 tabIndex=0 contentIndex=0 tabArray=nil tabNameArray=nil rankBgArray=nil rankIconArray=nil
_guild_leader_data=nil _cross_guild_lead_data=nil _ins=nil TIMEMACHINE_TAB_NORMAL={FIGHTFORCE=1,COPY=2,
TOWER=3,TMGUILD=4}TIMEMACHINE_RANK={COPY=2001,}TIMEMACHINE_RANK_ARR={[2001]=1,[1]=1}TIMEMACHINE_NET={[2001]={0,100},
[1]={0,100}}TABINDEXARGV={[TIMEMACHINE_TAB_NORMAL.TMGUILD]={0,20}}
function ins(self)_ins=_ins or self:new()return _ins end
function essentialData(self)return{}end
function ctor(self)super.ctor(self)self:initConfig()self:initData()end
function initConfig(self)self.tabNameArray={}self.tabNameArray[g.ranklistConst.NORMAL]={lang("ui_16"),
lang("ranklist_copy"),lang("ranklist_tower"),lang("translate_4425"),}self.tabNameArray[g.ranklistConst.LEGION_COPY]={
lang("ranklist_legion_copy_member"),lang("ranklist_legion_copy_all"),lang("ranklist_legion")}self.tabNameArray[g.ranklistConst.FIEND]={
lang("ranklist_fiend_rank"),lang("ranklist_fiend_sum_rank"),lang("ranklist_rebel_max_reward"),lang("ranklist_rebel_sum_reward")
}self.tabNameArray[g.ranklistConst.REBEL]={lang("ranklist_rebel_max_damage"),lang("ranklist_rebel_damage"),
lang("ranklist_rebel_reward")}self.tabNameArray[g.ranklistConst.LEGION_BATTLE]={lang("ranklist_week_gongxian")
}self.tabNameArray[g.ranklistConst.ARENACS]={lang("ranklist_arenacs_pk"),lang("ranklist_arenacs_kill"),
lang("ranklist_arenacs_streak")}self.tabNameArray[g.ranklistConst.TOP_KING]={lang("translate_1020"),lang("ui_2790"),
lang("translate_1110")}self.tabNameArray[g.ranklistConst.ROB_GRAIN]={lang("translate_1237")}self.tabNameArray[g.ranklistConst.KING_ROAD]={
lang("translate_1238")}self.tabNameArray[g.ranklistConst.BROCHURE_COPY]={lang("translate_1422"),lang("ui_9")
}self.tabNameArray[g.ranklistConst.WORLD_CHAMPION]={lang("ui_3604"),lang("ui_3605"),lang("ui_3606"),lang("ui_3607"),
lang("ui_3608"),lang("ui_3609")}self.tabNameArray[g.ranklistConst.TM_WORLD_CHAMPION]={lang("translate_740")
}self.tabNameArray[TIMEMACHINE_RANK.COPY]={lang("translate_740")}self.rankBgArray={"public_bg_l2_di","public_bg_l2_di","public_bg_l2_di","public_bg_l2_di"}
self.rankIconArray={"public_icon_rank1","public_icon_rank2","public_icon_rank3"}self.tabArray={}self.tabArray[g.ranklistConst.NORMAL]={
TIMEMACHINE_TAB_NORMAL.FIGHTFORCE,TIMEMACHINE_TAB_NORMAL.COPY,TIMEMACHINE_TAB_NORMAL.TOWER,
TIMEMACHINE_TAB_NORMAL.TMGUILD,}self.tabArray[g.ranklistConst.LEGION_COPY]={g.ranklistConst.LEGION_MEMBER_ATTACK,
g.ranklistConst.LEGION_ATTACK,g.ranklistConst.LEGION_COPY_COPY}self.tabArray[g.ranklistConst.FIEND]={g.ranklistConst.FIEND_RANK,
g.ranklistConst.FIEND_SUM_RANK,g.ranklistConst.FIEND_REWARD,g.ranklistConst.FIEND_SUM_REWARD}self.tabArray[g.ranklistConst.REBEL]={
g.ranklistConst.REBEL_MAX_DAMAGE,g.ranklistConst.REBEL_DAMAGE,g.ranklistConst.REBEL_REWARD}self.tabArray[g.ranklistConst.LEGION_BATTLE]={
g.ranklistConst.LEGION_BATTLE_GONGXIAN,}self.tabArray[g.ranklistConst.ARENACS]={g.ranklistConst.ARENACS_PK,
g.ranklistConst.ARENACS_KILL,g.ranklistConst.ARENACS_STREAK,}self.tabArray[g.ranklistConst.TOP_KING]={g.ranklistConst.KING_BENFU,
g.ranklistConst.KING_FIGHTFU,g.ranklistConst.KING_ALLFU}self.tabArray[g.ranklistConst.ROB_GRAIN]={g.ranklistConst.ROB_GRAIN_GUILD_GRAIN
}self.tabArray[g.ranklistConst.KING_ROAD]={g.ranklistConst.KING_ROAD_STAR}self.tabArray[g.ranklistConst.BROCHURE_COPY]={
g.ranklistConst.BROCHURE_COPY_SCORE,g.ranklistConst.BROCHURE_COPY_REWARD}self.tabArray[g.ranklistConst.WORLD_CHAMPION]={
g.ranklistConst.WORLD_CHAMPION_1,g.ranklistConst.WORLD_CHAMPION_2,g.ranklistConst.WORLD_CHAMPION_3,g.ranklistConst.WORLD_CHAMPION_4,
g.ranklistConst.WORLD_CHAMPION_5,g.ranklistConst.WORLD_CHAMPION_6}self.tabArray[g.ranklistConst.TM_WORLD_CHAMPION]={
g.ranklistConst.WORLD_CHAMPION_TM}self.tabArray[TIMEMACHINE_RANK.COPY]={TIMEMACHINE_RANK.COPY}self.netArray={}
self.netArray[g.ranklistConst.NORMAL]={[1]="tmTop.getWorldFightForceRank",[2]="tmTop.getWorldCopyStarRank",
[3]="tmTop.getWorldDotaLayerRank",[4]="tmTop.getTMCrossGuildFightForceRank",}self.netArray[g.ranklistConst.LEGION_COPY]=g.netConst.CS_LEGION_COPY_GET_ATK_RANK
self.netArray[g.ranklistConst.FIEND]={g.netConst.CS_BOSS_GETMAXTOP,g.netConst.CS_BOSS_GETTOTALTOP}self.netArray[g.ranklistConst.REBEL]=g.netConst.CS_GET_REBEL_RANK
self.netArray[g.ranklistConst.LEGION_BATTLE]=g.netConst.CS_LEGION_BATTLE_EXPRANK self.netArray[g.ranklistConst.ARENACS]=g.netConst.CS_ARENACS_GET_RANK_LIST
self.netArray[g.ranklistConst.TOP_KING]=g.netConst.CS_TOPKING_RANK self.netArray[g.ranklistConst.ROB_GRAIN]=g.netConst.CS_ROBGRAIN_GET_RANKLIST_INFO
self.netArray[g.ranklistConst.KING_ROAD]=g.netConst.CS_KINGROAD_GET_RANK self.netArray[g.ranklistConst.BROCHURE_COPY]=g.netConst.CS_BROCHURECOPY_GETRANK
self.netArray[g.ranklistConst.WORLD_CHAMPION]="worldChampion.getFightForceRank"self.netArray[g.ranklistConst.TM_WORLD_CHAMPION]=g.netConst_TM.CS_TM_WORLD_CHAMPION_GETFORCERANK
self.netArray[TIMEMACHINE_RANK.COPY]="tmTop.getWorldCopyStarRank"self.net_guild_leader_array={}self.net_guild_leader_array[g.ranklistConst.ROB_GRAIN_GUILD_GRAIN]=g.netConst.CS_ROBGRAIN_GET_GUILD_LEADER_INFO
end function initData(self)self._dataMap={}self._dataMap[g.ranklistConst.NORMAL]={}self._dataMap[g.ranklistConst.LEGION_COPY]={}
self._dataMap[g.ranklistConst.FIEND]={}self._dataMap[g.ranklistConst.REBEL]={}self._dataMap[g.ranklistConst.LEGION_BATTLE]={}
self._dataMap[g.ranklistConst.ARENACS]={}self._dataMap[g.ranklistConst.TOP_KING]={}self._dataMap[g.ranklistConst.ROB_GRAIN]={}
self._dataMap[g.ranklistConst.KING_ROAD]={}self._dataMap[g.ranklistConst.BROCHURE_COPY]={}self._dataMap[g.ranklistConst.WORLD_CHAMPION]={}
self._dataMap[g.ranklistConst.TM_WORLD_CHAMPION]={}self._dataMap[TIMEMACHINE_RANK.COPY]={}self._praise_tag_map=nil
self._guild_leader_data={}self._add_one_limit=g.databaseManager.currentConfigReader:getAllRankNum()self._list_Offset=g.databaseManager.currentConfigReader:getAllRankNum()
self._all_list_num=g.databaseManager.currentConfigReader:getAllRankNum()end
function getTotalByTabtype(self,tabType)if not tabType then return end if g.ranklistConst.NORMAL==self.tabType then
return 0 elseif g.ranklistConst.LEGION_COPY==self.tabType then return g.ranklistConst.TOTAL elseif g.ranklistConst.FIEND==self.tabType then
return g.ranklistConst.TOTAL+g.ranklistConst.LEGION_TOTAL elseif g.ranklistConst.REBEL==self.tabType then
return g.ranklistConst.TOTAL+g.ranklistConst.LEGION_TOTAL+g.ranklistConst.FIEND_TOTAL elseif g.ranklistConst.LEGION_BATTLE==self.tabType then
return g.ranklistConst.TOTAL+g.ranklistConst.LEGION_TOTAL+g.ranklistConst.FIEND_TOTAL+g.ranklistConst.REBEL_TOTAL
elseif g.ranklistConst.ARENACS==self.tabType then return g.ranklistConst.TOTAL+g.ranklistConst.LEGION_TOTAL+g.ranklistConst.FIEND_TOTAL+
g.ranklistConst.REBEL_TOTAL+g.ranklistConst.LEGION_BATTLE_TOTAL elseif g.ranklistConst.TOP_KING==self.tabType then
return g.ranklistConst.TOTAL+g.ranklistConst.LEGION_TOTAL+g.ranklistConst.FIEND_TOTAL+g.ranklistConst.REBEL_TOTAL+g.ranklistConst.LEGION_BATTLE_TOTAL+g.ranklistConst.ARENACS_TOTAL
elseif g.ranklistConst.ROB_GRAIN==self.tabType then return g.ranklistConst.TOTAL+g.ranklistConst.LEGION_TOTAL+g.ranklistConst.FIEND_TOTAL+
g.ranklistConst.REBEL_TOTAL+g.ranklistConst.LEGION_BATTLE_TOTAL+g.ranklistConst.ARENACS_TOTAL+g.ranklistConst.KING_TOTAL
elseif g.ranklistConst.KING_ROAD==self.tabType then return g.ranklistConst.TOTAL+g.ranklistConst.LEGION_TOTAL+g.ranklistConst.FIEND_TOTAL+
g.ranklistConst.REBEL_TOTAL+g.ranklistConst.LEGION_BATTLE_TOTAL+g.ranklistConst.ARENACS_TOTAL+g.ranklistConst.KING_TOTAL+g.ranklistConst.ROB_GRAIN_TOTAL
elseif g.ranklistConst.BROCHURE_COPY==self.tabType then return g.ranklistConst.TOTAL+g.ranklistConst.LEGION_TOTAL+g.ranklistConst.FIEND_TOTAL+
g.ranklistConst.REBEL_TOTAL+g.ranklistConst.LEGION_BATTLE_TOTAL+g.ranklistConst.ARENACS_TOTAL+g.ranklistConst.KING_TOTAL+g.ranklistConst.ROB_GRAIN_TOTAL+g.ranklistConst.KING_ROAD_TOTAL
elseif g.ranklistConst.WORLD_CHAMPION==self.tabType then return g.ranklistConst.TOTAL+g.ranklistConst.LEGION_TOTAL+g.ranklistConst.FIEND_TOTAL+
g.ranklistConst.REBEL_TOTAL+g.ranklistConst.LEGION_BATTLE_TOTAL+g.ranklistConst.ARENACS_TOTAL+g.ranklistConst.KING_TOTAL+g.ranklistConst.ROB_GRAIN_TOTAL+g.ranklistConst.KING_ROAD_TOTAL+g.ranklistConst.BROCHURE_COPY_TOTAL
elseif g.ranklistConst.TM_WORLD_CHAMPION==self.tabType then return 36 elseif TIMEMACHINE_RANK.COPY==self.tabType then
return 6 end end function getActualIndex(self)local total=self:getTotalByTabtype(self.tabType)return self.tabIndex-total
end function getTabIndexByIndex(self,index)local total=self:getTotalByTabtype(self.tabType)return index+total
end function updateContentByTabIndex(self)local curData=self._dataMap[self.tabType][self.tabIndex]if not curData and g.ranklistConst.REBEL_REWARD==self.tabIndex then
self._dataMap[self.tabType][self.tabIndex]=self:getRebelRewardData()self._dataMap[self.tabType][self.tabIndex]["self_data"]={}
curData=self._dataMap[self.tabType][self.tabIndex]end if not curData and g.ranklistConst.BROCHURE_COPY_REWARD==self.tabIndex then
self._dataMap[self.tabType][self.tabIndex]=self:getBrochureCopyRewardData()self._dataMap[self.tabType][self.tabIndex]["self_data"]={}
curData=self._dataMap[self.tabType][self.tabIndex]end if not curData and(g.ranklistConst.FIEND_REWARD==self.tabIndex or
g.ranklistConst.FIEND_SUM_REWARD==self.tabIndex)then self._dataMap[self.tabType][self.tabIndex]=self:getFiendRewardData()
self._dataMap[self.tabType][self.tabIndex]["self_data"]={}curData=self._dataMap[self.tabType][self.tabIndex]
end if curData and next(curData)then sendNotification(g.noteConst_TM.RANKLIST_CONTENT_READY)return end
local net_name=nil local actual_index=self:getActualIndex()local netNoteName=nil local mulNetName=false
if self.netArray[self.tabType]then if type(self.netArray[self.tabType])=="string"then if self.tabType==g.ranklistConst.NORMAL then
actual_index=actual_index-2 end if TIMEMACHINE_RANK_ARR[self.tabType]then mulNetName=true netNoteName=TIMEMACHINE_NET[self.tabType]
if TABINDEXARGV[self.tabIndex]then netNoteName=TABINDEXARGV[self.tabIndex]end else netNoteName=g.ranklistConst.NET_RANK_ARRAY[self.tabType][actual_index]
end net_name=self.netArray[self.tabType]else net_name=self.netArray[self.tabType][actual_index]if self.tabType==g.ranklistConst.NORMAL then
mulNetName=true netNoteName=TIMEMACHINE_NET[self.tabType]if TABINDEXARGV[self.tabIndex]then netNoteName=TABINDEXARGV[self.tabIndex]
end end end end if net_name then if mulNetName then g.network:sendMsg(net_name,function(res)self:upDataSuccessed(res)end,netNoteName)
else g.network:sendMsg(net_name,function(res)self:upDataSuccessed(res)end,{netNoteName})end end end
function upDataSuccessed(self,res)self._dataMap[self.tabType][self.tabIndex]=self._dataMap[self.tabType][self.tabIndex]or{}
if res["rank"]then local index_num=1 for k,d in pairs(res["rank"])do local rank_num=tonumber(k)local ranklistListItemDto=RanklistListItemDto:new()
ranklistListItemDto:parseData(d,index_num,rank_num,self.tabIndex)table.insert(self._dataMap[self.tabType][self.tabIndex],index_num,ranklistListItemDto)
index_num=index_num+1 end if self.tabIndex==g.ranklistConst.ARENA then table.sort(self._dataMap[self.tabType][self.tabIndex],self.sortRankData)
for i,v in ipairs(self._dataMap[self.tabType][self.tabIndex])do v.index=i end end if self.tabType==g.ranklistConst.NORMAL and self:getActualIndex()==g.ranklistConst.ALL_PLATFORM then
table.sort(self._dataMap[self.tabType][self.tabIndex],self.sortRankData)for i,v in ipairs(self._dataMap[self.tabType][self.tabIndex])do v.index=i end
end if self.tabType==g.ranklistConst.WORLD_CHAMPION then table.sort(self._dataMap[self.tabType][self.tabIndex],self.sortRankData)
for i,v in ipairs(self._dataMap[self.tabType][self.tabIndex])do v.index=i end end if self.tabType==g.ranklistConst.TM_WORLD_CHAMPION then
table.sort(self._dataMap[self.tabType][self.tabIndex],self.sortRankData)for i,v in ipairs(self._dataMap[self.tabType][self.tabIndex])do v.index=i end
end if self.tabType==g.ranklistConst.NORMAL and self:getActualIndex()==g.ranklistConst.PASS_SERVER then
table.sort(self._dataMap[self.tabType][self.tabIndex],self.sortRankData)for i,v in ipairs(self._dataMap[self.tabType][self.tabIndex])do v.index=i end
end end local self_ranklistListItemDto=RanklistListItemDto:new()self_ranklistListItemDto.tabIndex=self.tabIndex
g.util.dump(self._dataMap[self.tabType][self.tabIndex])if res["self"]then local self_d=res["self"]local self_rank=self_d["rank"]
self_ranklistListItemDto:parseData(self_d,1,self_rank,self.tabIndex)if not self_rank then
self_ranklistListItemDto.uname=g.mainData_TM.userdata.uname self_ranklistListItemDto.legion_name=(g.mainData_TM.legionCrossServerData and g.mainData_TM.legionCrossServerData:getGuildName())or(g.mainData and g.mainData.legionData and g.mainData.legionData:getGuildName())or""
end end self._dataMap[self.tabType][self.tabIndex]["self_data"]=self_ranklistListItemDto sendNotification(g.noteConst_TM.RANKLIST_CONTENT_READY)
end function sortRankData(volA,volB)local rankA=volA.rank local rankB=volB.rank if rankA<rankB then return true
else return false end end function checkHeadCanClicked(self,index)if not index then return end if self.tabType==g.ranklistConst.ARENACS then
return false end if self.tabIndex==g.ranklistConst.LEGION_FIGHTING or self.tabIndex==g.ranklistConst.LEGION_COPY_COPY or
self.tabIndex==g.ranklistConst.REBEL_REWARD or self.tabIndex==g.ranklistConst.FIEND_REWARD or self.tabIndex==g.ranklistConst.FIEND_SUM_REWARD or
self.tabIndex==g.ranklistConst.PASSLEGION_FIGHTING then return false end local cur_data=self._dataMap[self.tabType][self.tabIndex]
if not cur_data or not cur_data[index]then return false end if g.mainData_TM.userdata.uid==cur_data[index].uid and g.mainData.userdata.server_id==cur_data[index].server_id then
return false end return true end
function getContentData(self)local tData=self._dataMap[self.tabType][self.tabIndex]if g.ranklistConst.REBEL_REWARD==self.tabIndex then
return tData end if g.ranklistConst.BROCHURE_COPY_REWARD==self.tabIndex then return tData end if g.ranklistConst.FIEND_REWARD==self.tabIndex or g.ranklistConst.FIEND_SUM_REWARD==self.tabIndex then
return tData end local tem={}for k,d in ipairs(tData)do local record=self:_compoundRecordData(d)table.insert(tem,k,record)
end return tem end function getSelfContent(self)local d=self._dataMap[self.tabType][self.tabIndex]["self_data"]
if g.ranklistConst.REBEL_REWARD==self.tabIndex then return d end if g.ranklistConst.BROCHURE_COPY_REWARD==self.tabIndex then
return d end if g.ranklistConst.FIEND_REWARD==self.tabIndex or g.ranklistConst.FIEND_SUM_REWARD==self.tabIndex then
return d end local dto=self:_compoundRecordData(d)dto.level=d.level if dto.rank_num==nil then dto.rank_num=0 end
return dto end function _compoundRecordData(self,dto)local str_nothing=""local cdata={}local actual_index=self:getActualIndex()
local netNoteName=nil if self.netArray[self.tabType]then if type(self.netArray[self.tabType])=="string"then
if g.ranklistConst.NET_RANK_ARRAY[self.tabType]then netNoteName=g.ranklistConst.NET_RANK_ARRAY[self.tabType][actual_index]
else netNoteName=TIMEMACHINE_NET[self.tabType]end end end cdata["net_tab_name"]=netNoteName cdata["index_num"]=dto.index
cdata["rank_num"]=dto.rank cdata["legion_name"]=dto.legion_name or str_nothing cdata["legion_id"]=dto.legion_id or 0
cdata["legion_level"]=dto.legion_level or 0 cdata["legion_icon"]=dto.legion_icon or 1 cdata["legion_grain"]=dto.legion_grain or 0
cdata["quality"]=dto.quality or 0 cdata["fight_force"]=dto.fight_force or 0 cdata["atk_hp"]=dto.atk_hp or 0
cdata["fighting"]=dto.fighting or 0 cdata["uname"]=dto.uname or str_nothing cdata["utid"]=dto.utid cdata["pid"]=dto.pid
cdata["uid"]=dto.uid cdata["htid"]=dto.htid cdata["level"]=dto.level cdata["fight_force_max"]=dto.fight_force_max
cdata["praised_num"]=dto.praised_num cdata["vip"]=dto.vip or 0 cdata["dress_id"]=dto.dress_id cdata["avatar_id"]=dto.avatar_id
cdata["title_id"]=dto.title_id cdata["plat"]=dto.plat if dto.tabIndex==g.ranklistConst.LEGION_FIGHTING or dto.tabIndex==g.ranklistConst.PASSLEGION_FIGHTING then
cdata["legion_fighting"]=dto.legion_fighting or str_nothing elseif dto.tabIndex==g.ranklistConst.COPY or dto.tabIndex==TIMEMACHINE_TAB_NORMAL.COPY then
cdata["star_number"]=dto.star_number or 0 cdata["copy_name"]=dto.copy_name or str_nothing cdata["fortress_name"]=dto.fortress_name or str_nothing
elseif dto.tabIndex==g.ranklistConst.TOWER or dto.tabIndex==TIMEMACHINE_TAB_NORMAL.TOWER then cdata["normal_layer"]=dto.normal_layer or 0
elseif dto.tabIndex==g.ranklistConst.LEGION_MEMBER_ATTACK then cdata["atk_damage"]=dto.atk_damage elseif dto.tabIndex==g.ranklistConst.LEGION_ATTACK then
cdata["atk_damage"]=dto.atk_damage elseif dto.tabIndex==g.ranklistConst.LEGION_COPY_COPY then cdata["copy_far_id"]=dto.copy_far_id
elseif dto.tabIndex==g.ranklistConst.REBEL_MAX_DAMAGE then cdata["rebel_max_damage"]=dto.rebel_max_damage
elseif dto.tabIndex==g.ranklistConst.REBEL_DAMAGE then cdata["rebel_damage"]=dto.rebel_damage elseif dto.tabIndex==g.ranklistConst.LEGION_BATTLE_GONGXIAN then
cdata["legion_week_exp"]=dto.legion_week_exp or 0 elseif dto.tabIndex==g.ranklistConst.KING_BENFU or dto.tabIndex==g.ranklistConst.KING_FIGHTFU
or dto.tabIndex==g.ranklistConst.KING_ALLFU then cdata["score"]=dto.score or 0 cdata["server_id"]=dto.server_id
cdata["serverName"]=dto.serverName cdata["htid"]=dto.utid elseif dto.tabIndex==g.ranklistConst.KING_ROAD_STAR then
cdata["king_road_star_num"]=dto.king_road_star_num cdata["king_road_copy_name"]=dto.king_road_copy_name
elseif dto.tabIndex==g.ranklistConst.BROCHURE_COPY_SCORE then cdata["score"]=dto.score or 0 end cdata["server_name"]=dto.server_name
cdata["server_id"]=dto.server_id cdata["kill_num"]=dto.kill_num cdata["max_conti_num"]=dto.max_conti_num
cdata["pass_city_layer"]=dto.pass_city_layer or 0 return cdata end
function getFriendMoreData(self,index)if not index then return end local cur_data=self._dataMap[self.tabType][self.tabIndex]
if not cur_data or not cur_data[index]then return end local d=cur_data[index]local dto={}dto.uname=d.uname
dto.utid=d.utid dto.guild_name=d.legion_name dto.fight_force=d.fight_force_max dto.level=d.level dto.uid=d.uid
dto.pid=d.pid or 0 dto.htid=d.htid dto.vip=d.vip or 0 dto.dress_id=d.dress_id dto.quality=d.quality dto.avatar_id=d.avatar_id or 0
dto.title_id=d.title_id or 0 dto.server_id=d.server_id or 0 dto.icuid=d.icuid or 25800 dto.plat=d.plat
return dto end function clearData(self)self._mapData=nil self._guild_leader_data=nil self._cross_guild_lead_data=nil
end function getRebelRewardData(self)local rewardData={}local rewardIds=g.databaseManager.rebelRankRewardReader:getAllIds()
for k,v in ipairs(rewardIds)do local data=g.databaseManager.rebelRankRewardReader:getRowById(v)data["rank_num"]=k
data["index_num"]=k rewardData[k]=data end return rewardData end
function getBrochureCopyRewardData(self)local rewardData={}local rewardIds=g.databaseManager.brochureCopyRankListReader:getAllIds()
for k,v in ipairs(rewardIds)do local data=g.databaseManager.brochureCopyRankListReader:getRowById(v)data["rank_num"]=k
data["index_num"]=k rewardData[k]=data end return rewardData end
function getFiendRewardData(self)local rewardData={}local rewardIds=g.databaseManager.fiendRewardReader:getAllIds()
for k,v in ipairs(rewardIds)do local data=g.databaseManager.fiendRewardReader:getRowById(v)data["rank_num"]=k
data["index_num"]=k rewardData[k]=data end return rewardData end
function sendGetPraiseInfoByType(self,type)g.network:sendMsg(g.netConst.CS_RANKLST_PRAISE_INFO,
function(ret,args)if g.mainData and g.mainData.praiseData then g.mainData.praiseData:setPraiseInfoByType(type,ret)
end end,{type})end function checkCanPraise(self,tabIndex,uid)if not tabIndex or not uid then return end
local pd=g.mainData and g.mainData.praiseData if not pd then return end local cur_num=pd:getPraiseNumber()
local max_num=pd:getPraiseMaxNumber()if cur_num>=max_num then g.alertSuspend:showAlert(lang("ranklist_praise_max_limit"))
return end return true end function worldChampionPraise(self,serverId,pid,rankIndex)local cur_num=g.mainData.worldChampionData:getPraiseNumber()
local max_num=g.mainData.worldChampionData:getPraiseMaxNumber()if cur_num>=max_num then g.alertSuspend:showAlert(lang("vip_raffle_buy_null"))
return end local callBackFun=function(ret)self:onWorldChampionPraise(ret,rankIndex,serverId,pid)end g.network:sendMsg("tmWorldChampion.doPraise",callBackFun,{serverId,pid})
end function onWorldChampionPraise(self,ret,rankIndex,serverId,pid)if"ok"==ret then g.mainData.worldChampionData:setPraiseNumber(serverId,pid)
local cur_data=self._dataMap[self.tabType][self.tabIndex]if cur_data[rankIndex]then local dto=cur_data[rankIndex]
dto["praised_num"]=(dto["praised_num"]or 0)+1 end local is_self=(serverId==g.mainData_TM.userdata.server_id and pid==g.mainData_TM.userdata.pid)
if is_self then local self_data=self._dataMap[self.tabType][self.tabIndex]["self_data"]self_data["praised_num"]=(self_data["praised_num"]or 0)+1
end local get_reward=g.databaseManager.worldChampionConfigReader:getDbByKey("favour_reward")g.rewardManager_TM:addRewardsByFixTb(get_reward,false)
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)g.rewardListInfoManager:showInfo(get_reward)
local noter={}noter["index"]=rankIndex noter["is_self"]=is_self sendNotification(g.noteConst_TM.NOTE_RANKLISE_PRAISE,noter)
end end function worldChampionTMPraise(self,serverId,pid,rankIndex)local cur_num=g.mainData_TM.worldChampionData:getPraiseNumber()
local max_num=g.mainData_TM.worldChampionData:getPraiseMaxNumber()if cur_num>=max_num then g.alertSuspend:showAlert(lang("vip_raffle_buy_null"))
return end local callBackFun=function(ret)self:onWorldChampionTMPraise(ret,rankIndex,serverId,pid)end g.network:sendMsg("tmWorldChampion.doPraise",callBackFun,{serverId,pid})
end function onWorldChampionTMPraise(self,ret,rankIndex,serverId,pid)if"ok"==ret then g.mainData_TM.worldChampionData:setPraiseNumber(serverId,pid)
local cur_data=self._dataMap[self.tabType][self.tabIndex]if cur_data[rankIndex]then local dto=cur_data[rankIndex]
dto["praised_num"]=(dto["praised_num"]or 0)+1 end local is_self=(serverId==g.mainData_TM.userdata.server_id and pid==g.mainData_TM.userdata.pid)
if is_self then local self_data=self._dataMap[self.tabType][self.tabIndex]["self_data"]self_data["praised_num"]=(self_data["praised_num"]or 0)+1
end local get_reward=g.databaseManager_TM.worldChampionConfigReader:getDbByKey("favour_reward")g.rewardManager_TM:addRewardsByFixTb(get_reward,false)
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)g.rewardListInfoManager:showInfo(get_reward)
local noter={}noter["index"]=rankIndex noter["is_self"]=is_self sendNotification(g.noteConst_TM.NOTE_RANKLISE_PRAISE,noter)
end end function onSendPraise(self,tabIndex,uid,rankIndex)local pd=g.mainData and g.mainData.praiseData
if pd and self:checkCanPraise(tabIndex,uid)then local para_type=pd:getTypeByTabIndex(tabIndex)g.network:sendMsg(g.netConst.CS_RANKLIST_PRAISE,
function(ret,args)self:onSucessPraise(ret,uid,rankIndex)end,{para_type,uid})return true end end
function onSucessPraise(self,ret,uid,rankIndex)if"ok"==ret then if g.mainData and g.mainData.praiseData then
g.mainData.praiseData:addPraiseInfo(self.tabIndex,uid)end local cur_data=self._dataMap[self.tabType][self.tabIndex]
if cur_data[rankIndex]then local dto=cur_data[rankIndex]dto["praised_num"]=(dto["praised_num"]or 0)+1 end
local is_self=false if self.tabType==g.ranklistConst.NORMAL and(self:getActualIndex()==g.ranklistConst.ALL_PLATFORM
or self:getActualIndex()==g.ranklistConst.PASS_SERVER)then is_self=uid==g.mainData_TM.userdata.server_id..g.mainData_TM.userdata.pid
else is_self=uid==g.mainData_TM.userdata.uid end if is_self then local self_data=self._dataMap[self.tabType][self.tabIndex]["self_data"]
self_data["praised_num"]=(self_data["praised_num"]or 0)+1 end local config=g.databaseManager.currentConfigReader:getConfig()
local level=g.mainData_TM.userdata.level local get_reward=config["praise_reward"]for k,tab in pairs(get_reward)do
local item_type=tab[1]local id=tab[2]local num=tab[3]*level g.rewardManager_TM:addRewardByInfo(item_type,id,num,false)
end local curReward={}local item_str=""for _,tab in pairs(get_reward)do local type=tab[1]local id=tab[2]
local num=tab[3]*level local name_str=g.priceIconFactory:getPriceNameByTypeAndID(type,id)if name_str then
item_str=string.format(" %s %s%sx%d",item_str,lang("gain"),name_str,num)end curReward={type,id,num}end
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)g.rewardListInfoManager:showInfo({curReward})
local noter={}noter["index"]=rankIndex noter["is_self"]=is_self sendNotification(g.noteConst_TM.NOTE_RANKLISE_PRAISE,noter)
end end function onSendPraiseFPFF(self,tabIndex,server_id,pid,rankIndex)local key=server_id..pid if self:checkCanPraise(tabIndex,key)then
g.network:sendMsg(g.netConst.CS_RANKLIST_PRAISE_FPFF,
function(ret,args)self:onSucessPraise(ret,key,rankIndex)if g.mainData and g.mainData.rankPassServerData then
g.mainData.rankPassServerData:setPraiseNum(rankIndex)end end,{server_id,pid})return true end end
function onSendPraiseWFF(self,tabIndex,server_id,pid,rankIndex)local key=server_id..pid if self:checkCanPraise(tabIndex,key)then
g.network:sendMsg("tmPraise.doPraiseWFF",
function(ret,args)self:onSucessPraise(ret,key,rankIndex)end,{server_id,pid})return true end end
function onSendGetPassGuildLeaderInfo(self,guild_id)if not guild_id then return end if self._guild_leader_data and self._guild_leader_data[guild_id]then
local data=self._guild_leader_data[guild_id]sendNotification(g.noteConst_TM.RANKLIST_SELECTED_USER,data)
return end if not self._guild_leader_data then self._guild_leader_data={}end g.network:sendMsg(g.netConst_TM.CS_GET_PASS_GUILD_LEADER_INFO,
function(ret,args)self._guild_leader_data[guild_id]=ret sendNotification(g.noteConst_TM.RANKLIST_SELECTED_USER,ret)
end,{guild_id})end function onSendGetGuildLeaderInfo(self,guild_id)if not guild_id then return end if self._guild_leader_data and self._guild_leader_data[guild_id]then
local data=self._guild_leader_data[guild_id]sendNotification(g.noteConst_TM.RANKLIST_SELECTED_USER,data)
return end if not self._guild_leader_data then self._guild_leader_data={}end g.network:sendMsg(g.netConst.CS_GET_GUILD_LEADER_INFO,
function(ret,args)local data=nil for uid,tab in pairs(ret)do data=tab end self._guild_leader_data[guild_id]=data
sendNotification(g.noteConst_TM.RANKLIST_SELECTED_USER,data)end,{guild_id})end
function onSendGetCrossGuildLeaderInfo(self,server_id,guild_id)if not guild_id or not server_id then
return end if not self._cross_guild_lead_data then self._cross_guild_lead_data={}end local key=guild_id..server_id
if self._cross_guild_lead_data[key]then local data=self._cross_guild_lead_data[key]sendNotification(g.noteConst_TM.RANKLIST_SELECTED_USER,data)
return end local net_name=self.net_guild_leader_array[self.tabIndex]if net_name then g.network:sendMsg(net_name,
function(ret,args)local data=nil for uid,tab in pairs(ret)do data=tab end data["server_id"]=server_id
self._cross_guild_lead_data[key]=data sendNotification(g.noteConst_TM.RANKLIST_SELECTED_USER,data)end,{server_id,guild_id})
end end function getListOffSet(self)return self._list_Offset end
function sendListServer(self,cb)if self._list_Offset<self._all_list_num then g.network:sendMsg("top.getWorldFightForceRank",function(ret,args)
self:listServeParse(ret,cb)end,{self._list_Offset,self._add_one_limit})end end
function listServeParse(self,res,cb)self._list_Offset=self._list_Offset+self._add_one_limit local temp_data={}
local add_data={}if res["rank"]then for k,d in pairs(res["rank"])do local rank_num=tonumber(k)local ranklistListItemDto=RanklistListItemDto:new()
ranklistListItemDto:parseData(d,rank_num,rank_num,self.tabIndex)self._dataMap[self.tabType][self.tabIndex][rank_num]=ranklistListItemDto
table.insert(temp_data,ranklistListItemDto)end table.sort(self._dataMap[self.tabType][self.tabIndex],self.sortRankData)
table.sort(temp_data,self.sortRankData)for _,ranklistListItemDto in ipairs(temp_data)do table.insert(add_data,self:_compoundRecordData(ranklistListItemDto))
end end cb(add_data)end
end end,true)
_R("game/game_TM/modules_TM/ranklist/components/RanklistFiendInfoPanel",function()return function(...)
module(...,seeall("game.game_TM.modules_TM.friend.FriendMorePanel"),package.seeall)
function ctor(self,options,data)super.ctor(self,options,data)self.originalPosArr={ccp(self.Button_arrangement:getPosition()),
ccp(self.Button_chat:getPosition()),ccp(self.Button_mail:getPosition())}self:dealButton()end
function dealButton(self)local dealArr={self.Button_chat,self.Button_mail,self.Button_delete,self.Button_add,self.Button_blacklist}
for i,v in ipairs(dealArr)do v:setVisible(false)v:setTouchEnabled(false)end local buttonArr={self.Button_arrangement,self.Button_collection,self.Button_pk}
for i,v in ipairs(buttonArr)do v:setPosition(self.originalPosArr[i])end end
function run(self)super.run(self)local sid=tonumber(self.friendData.server_id)or 0 local serverName=string.format(".s%s",sid%10000)
self.Label_name:setText(string.format("%s%s",tostring(self.friendData.uname or""),serverName))end
function collection(self)local serverId,pid,uid=self.friendData["server_id"],self.friendData["pid"],self.friendData["uid"]
g.network:sendMsg(g.netConst_TM.CS_ALLPLATFORM_COLLECTION_GET_OTHER_INFO,function(ret,args)g.moduleManager.open(g.panelNameConst_TM.collectionMainOtherPanel,{data=ret,friendData=self.friendData})
end,{serverId,pid})end function _openFormation(self)local serverId,pid,uid=self.friendData["server_id"],self.friendData["pid"],self.friendData["uid"]
g.network:sendMsg(g.netConst_TM.CS_RANKLIST_FULL_FORMATION,function(ret,args)local heroFormationInfo=HeroFormationInfo:new()
heroFormationInfo:init(ret)FormationProxy:ins().heroFormationInfo=heroFormationInfo g.moduleManager.open(g.sceneNameConst_TM.formationSceneOther,{["ban_touch_all"]=true},true)
end,{serverId,pid,uid})end function friendAtk(self)self.proxy:onTestAllPlatformPk(self.friendData.server_id,self.friendData.pid,self.friendData,function()
end)end function getName(self)return g.panelNameConst_TM.ranklistFiendInfoPanel end
end end,true)
_R("game/game_TM/modules_TM/ranklist/components/RanklistNormalContentCell",function()return function(...)
module(...,seeall("game.game_TM.modules_TM.ranklist.components.RanklistBaseContentCell"),package.seeall)
RanklistProxy=require("game.game_TM.modules_TM.ranklist.RanklistProxy");FormationProxy=require("game.game_TM.modules_TM.formation.FormationProxy")
HeroFormationInfo=require("game.game_TM.struct_TM.heroOther.HeroFormationInfo")HeadIcon=require("ui.headIcon.headIcon")
_lst_is_send=nil _show_praise=nil _ALLPLATFORM_FIGHT_FUNCTION=false
function dispose(self)self._lst_is_send=nil self._show_praise=nil self:clearData()self:removeNoter()super.dispose(self)
end function addNoter(self)regNotification(g.noteConst_TM.NOTE_FRESH_RANKLISE_PRAISE,self.clearPraise,self)
end function removeNoter(self)removeNotification(g.noteConst_TM.NOTE_FRESH_RANKLISE_PRAISE,self)end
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
g.util.addLabelStroke(self._lb_praise)self._btn_praise:setVisible(false)self._lb_praise:setVisible(false)
self.contentPanel:addEvent(self:createEventTable())self.contentPanel:addTouchBeginSoundMap(self:createTabSound())
g.util.addLabelStroke(self.nameLabel)self:addNoter()Logger.showTrace("=================是这里么 = %s",self.proxy.tabType)
end function getContentPanel(self)return g.baseJsonUI:new("UI_rankList_ranking")end
function refreshContent(self)self:clearData()local default_color=ccc3(0x1d,0xd7,0xfd)self.nameLabel:setColor(default_color)
local quality=self.data.quality if quality==0 then quality=1 end local name_color=ccc3(g.qualityColourConst.getColourByQualityId(quality))
self.panel_copy:setVisible(false)self.panel_legion_copy:setVisible(false)local show_head=true local show_legion_head=false
local is_update=false local praise_show=false local legion_name_str=""if self.data["legion_name"]and string.len(self.data["legion_name"])>0 then
legion_name_str=string.format("[%s]",self.data["legion_name"])end local level_str=string.format("%s",self.data["level"])
local legion_level_str=string.format("LV.%s",self.data["legion_level"])if(g.ranklistConst.LEGION_FIGHTING==self.proxy.tabIndex or
g.ranklistConst.ARENA==self.proxy.tabIndex or g.ranklistConst.LEGION_BATTLE_GONGXIAN==self.proxy.tabIndex or
g.ranklistConst.ARENACS_PK==self.proxy.tabIndex or g.ranklistConst.WORLD_CHAMPION_1==self.proxy.tabIndex or
g.ranklistConst.WORLD_CHAMPION_2==self.proxy.tabIndex or g.ranklistConst.WORLD_CHAMPION_3==self.proxy.tabIndex or
g.ranklistConst.WORLD_CHAMPION_4==self.proxy.tabIndex or g.ranklistConst.WORLD_CHAMPION_5==self.proxy.tabIndex or
g.ranklistConst.WORLD_CHAMPION_6==self.proxy.tabIndex or g.ranklistConst.PASS_SERVER==self.proxy.tabIndex or
g.ranklistConst.PASSLEGION_FIGHTING==self.proxy.tabIndex or g.ranklistConst.WORLD_CHAMPION_TM==self.proxy.tabIndex
)then self.zhanLiImg:setVisible(true)self.numLabel:setVisible(false)local fight_pos=ccp(self.zhanLiPnl:getPosition())
local pic_name="public_word_duel_zhanli"if g.ranklistConst.LEGION_BATTLE_GONGXIAN==self.proxy.tabIndex then
pic_name="public_word_zhougongxian"end local pic_path=string.format("%s%s.png",g.resPathConst.PublicWordSource,pic_name)
self.zhanLiImg:loadTexture(pic_path)fight_pos.x=self.zhanLiImg:getSize().width*0.5+5 self.zhanLiPnl:setPosition(fight_pos)
else self.zhanLiImg:setVisible(false)self.numLabel:setVisible(true)end local des_txt=""if g.ranklistConst.NORMAL==self.proxy.tabType or self.proxy.tabType==2001 then
if g.ranklistConst.LEGION_FIGHTING==self.proxy.tabIndex or g.ranklistConst.PASSLEGION_FIGHTING==self.proxy.tabIndex then
self.nameLabel:setText(legion_name_str)self.name2Label:setText(legion_level_str)self.ZDLLab:setText(self.data["legion_fighting"])
show_head=false show_legion_head=true else if 1==self.proxy.tabIndex or 2==self.proxy.tabIndex or 3==self.proxy.tabIndex or 2001==self.proxy.tabIndex then
local sid=tonumber(self.data["server_id"])or 0 local serverName=string.format(".s%s",sid%10000)self.nameLabel:setText(string.format("%s%s",tostring(self.data["uname"]or""),serverName))
elseif g.ranklistConst.PASS_SERVER==self.proxy.tabIndex then local sid=tonumber(self.data["server_id"])or 0
local plat=tostring(self.data["plat"]or"")local serverName=string.format(".s%s.%s",sid%10000,plat)self.nameLabel:setText(string.format("%s%s",tostring(self.data["uname"]or""),serverName))
legion_name_str=""praise_show=true else self.nameLabel:setText(tostring(self.data["uname"]or""))end self.nameLabel:setColor(name_color)
self.name2Label:setText(legion_name_str)if g.ranklistConst.LEVEL==self.proxy.tabIndex then self.numLabel:setText(level_str)
praise_show=true des_txt=lang("level")elseif 2==self.proxy.tabIndex or g.ranklistConst.COPY==self.proxy.tabIndex then
self.panel_copy:setVisible(true)self.starLabel:setText(self.data["star_number"])self.copyLabel:setText(self.data["fortress_name"])
self.numLabel:setText("")elseif 3==self.proxy.tabIndex then local str=string.format("%s",self.data["normal_layer"])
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
self.worldPraise_show=true elseif g.ranklistConst.TM_WORLD_CHAMPION==self.proxy.tabType then local sid=tonumber(self.data["server_id"])or 0
local serverName=g.util:getPlatformNameByID_2(sid)self.nameLabel:setText(string.format("%s%s",tostring(self.data["uname"]or""),tostring(serverName or"")))
self.nameLabel:setColor(name_color)self.name2Label:setText(" ")self.ZDLLab:setText(self.data["fighting"])
self.worldPraise_show=false end self._lb_des:setText(des_txt)local pd=g.mainData and g.mainData.praiseData
local show_praise_ui=praise_show and pd~=nil self._show_praise=show_praise_ui if show_praise_ui then
local cur_num=pd:getPraiseNumber()local max_num=pd:getPraiseMaxNumber()if cur_num>=max_num then g.util:shader(self._btn_praise,1)
else g.util:shader(self._btn_praise,0)end local praised_num=self.data["praised_num"]self._lb_praise:setText(string.format("%d%s",praised_num,lang("ranklist_praise")))
elseif self.worldPraise_show and g.mainData and g.mainData.worldChampionData then local cur_num=g.mainData.worldChampionData:getPraiseNumber()
local max_num=g.mainData.worldChampionData:getPraiseMaxNumber()if cur_num>=max_num then g.util:shader(self._btn_praise,1)
else g.util:shader(self._btn_praise,0)end local praised_num=self.data["praised_num"]self._lb_praise:setText(string.format("%d%s",praised_num,lang("ranklist_praise")))
else self._btn_praise:setVisible(false)self._lb_praise:setVisible(false)end if show_head then if self.proxy:checkHeadCanClicked(self.contentIndex)then
self.headIcon:setTouchEnabled(true)else self.headIcon:setTouchEnabled(false)end self:setHeadImage()else
self:_removeHeadImage()self.headIcon:setTouchEnabled(false)end self._img_legion_head:setVisible(show_legion_head)
if show_legion_head then local path=g.databaseManager.clanIconReader:getIconPathById(self.data["legion_icon"])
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
if g.ranklistConst.NORMAL==self.proxy.tabType then g.moduleManager.open(g.panelNameConst_TM.ranklistFiendInfoPanel,frienddata)
elseif g.ranklistConst.WORLD_CHAMPION==self.proxy.tabType then g.moduleManager.open(g.panelNameConst.worldChampionPlayerInfoPanel,{npcData={extra=frienddata}})
elseif g.ranklistConst.TM_WORLD_CHAMPION==self.proxy.tabType then g.moduleManager.open(g.panelNameConst_TM.worldChampionPlayerInfoPanel,{npcData={extra=frienddata}})
elseif g.ranklistConst.NORMAL==self.proxy.tabType and g.ranklistConst.PASS_SERVER==self.proxy.tabIndex then
g.moduleManager.open(g.panelNameConst.ranklistFiendInfoPanel,frienddata)else g.moduleManager.open(g.panelNameConst_TM.ranklistFiendInfoPanel,frienddata)
end end end function onGetFormation(self,ret,args,callback)local heroFormationInfo=HeroFormationInfo:new()
heroFormationInfo:init(ret)FormationProxy:ins().heroFormationInfo=heroFormationInfo g.moduleManager.open(g.sceneNameConst_TM.formationSceneOther,{["ban_touch_all"]=true},true)
if(callback)then callback()end end
function setSelected(self)self._img_choose:setVisible(true)self._img_bg:setTouchEnabled(false)end
function cancelSelected(self)self._img_choose:setVisible(false)self._img_bg:setTouchEnabled(true)end
function bgHandler(self,not_play_sound)g.util.dump(self.data)if not self.data then return end local show_hero=true
if self.data.pid then sendNotification(g.noteConst_TM.RANKLIST_SELECTED_USER,self.data)else if g.ranklistConst.LEGION_FIGHTING==self.proxy.tabIndex or
g.ranklistConst.LEGION_COPY_COPY==self.proxy.tabIndex or g.ranklistConst.LEGION_BATTLE_GONGXIAN==self.proxy.tabIndex then
if self.data.legion_id then self.proxy:onSendGetGuildLeaderInfo(self.data.legion_id)end elseif g.ranklistConst.PASSLEGION_FIGHTING==self.proxy.tabIndex then
if self.data.legion_id then self.proxy:onSendGetPassGuildLeaderInfo(self.data.legion_id)end elseif g.ranklistConst.ROB_GRAIN_GUILD_GRAIN==self.proxy.tabIndex then
if self.data.legion_id then self.proxy:onSendGetCrossGuildLeaderInfo(self.data.server_id,self.data.legion_id)
end end end if not not_play_sound then AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)end
local noter={}noter["rank"]=self.contentIndex sendNotification(g.noteConst_TM.NOTE_RANKLIST_SELECTED,noter)
end function createTabSound(self)local t={}t["Image_iconBg"]=g.soundConst.SOUND_UI_NORMAL_CLICK t["Button_praise"]=g.soundConst.SOUND_RANKLIST_PRAISE
return t end function praiseHandler(self)if self._lst_is_send then local is_send if g.ranklistConst.NORMAL==self.proxy.tabType and g.ranklistConst.ALL_PLATFORM==self.proxy.tabIndex then
is_send=self.proxy:onSendPraiseWFF(self.proxy.tabIndex,self.data.server_id,self.data.pid,self.rankIndex)
elseif g.ranklistConst.NORMAL==self.proxy.tabType and g.ranklistConst.PASS_SERVER==self.proxy.tabIndex then
is_send=self.proxy:onSendPraiseFPFF(self.proxy.tabIndex,self.data.server_id,self.data.pid,self.rankIndex)
elseif g.ranklistConst.WORLD_CHAMPION==self.proxy.tabType then is_send=self.proxy:worldChampionPraise(self.data.server_id,self.data.pid,self.rankIndex)
elseif g.ranklistConst.TM_WORLD_CHAMPION==self.proxy.tabType then is_send=self.proxy:worldChampionTMPraise(self.data.server_id,self.data.pid,self.rankIndex)
else is_send=self.proxy:onSendPraise(self.proxy.tabIndex,self.data.uid,self.rankIndex)end if is_send then
self._lst_is_send=nil end self:guideNextStep()end end
function createEventTable(self)local t={}t["Image_iconBg"]=function()self:headHanlder()end t["Button_praise"]=function()self:praiseHandler()end
t["Image_bg"]=function()self:bgHandler()end return t end
function getGuideBtn(self)return self._btn_praise end
function regGuideNextStepCb(self,cb)self._nextStepGuideCb=cb end
function guideNextStep(self)if self._nextStepGuideCb~=nil then self._nextStepGuideCb()self._nextStepGuideCb=nil
end end
end end,true)
_R("game/game_TM/modules_TM/ranklist/components/RanklistSelfNormalItem",function(...) module(...,_SU"BaseUI",_PS)
RanklistProxy=_RT"ranklist.RanklistProxy"
HeadIcon=_RU"headIcon.headIcon"
_data=nil
_type=nil
_proxy=nil
_B(_M,"dispose",3153,"removeNoter",2,"addNoter",2,"ctor",3052)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_rankList_normal")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._img_icon=a._panel:getUIByName("Image_icon")
a._lb_name=a._panel:getUIByName("Label_name")
a._panel_rank=a._panel:getUIByName("Panel_rankNumber")
a._lb_my_rank=g.baseNumberImage:new(g.numberImageConst.LV_BIG_TYPE,-2)
a._lb_my_rank:setScale(0.6)
a._lb_my_rank:setAnchorPoint(0.5,0)
a._lb_my_rank:setPosition(ccp(50,4))
a._panel_rank:addChild(a._lb_my_rank)
a._img_ming=a._panel:getUIByName("Image_word_ming")
a._img_no_rank=a._panel:getUIByName("Image_weishangbang")
a._lb_des=a._panel:getUIByName("Label_rankName")
a._img_force=a._panel:getUIByName("Image_zhanli")
a._img_legion_head=a._panel:getUIByName("Image_clan")
a._img_star=a._panel:getUIByName("Image_star")
a._lb_star=a._panel:getUIByName("Label_starNumber")
a._lb_battle_name=a._panel:getUIByName("Label_battle_name")
a._lb_power=a._panel:getUIByName("Label_number")
a._lb_copy_number=a._panel:getUIByName("Label_copyNumber")
a._lb_copy_name=a._panel:getUIByName("Label_copy_name")
a._panel_copy=a._panel:getUIByName("Panel_fuben")
a._panel_legion_copy=a._panel:getUIByName("Panel_fuben_clan")
a._lb_praise=a._panel:getUIByName("Label_praise_number")
a._lb_praise:setVisible(false)
end
_B(_M,"setData",2317)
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
if g.ranklistConst.NORMAL==a._proxy.tabType or a._proxy.tabType==2001 then
if g.ranklistConst.LEGION_FIGHTING==a._type or g.ranklistConst.PASSLEGION_FIGHTING==a._type then
a._lb_power:setText(tostring(a._data["legion_fighting"]))
a._lb_name:setText(k)
f=false
h=true
i=true
else
if g.ranklistConst.ALL_PLATFORM==a._proxy.tabIndex then
local o=string.format(".s%s",g.mainData_TM.userdata.server_id%10000)
a._lb_name:setText(string.format("%s%s",a._data["uname"],o))
else
a._lb_name:setText(a._data["uname"])
end
a._lb_name:setColor(e)
if g.ranklistConst.LEVEL==a._type then
a._lb_power:setText(l)
j=string.format("%d%s",a._data["praised_num"],lang("ranklist_praise"))
n=lang("level")
elseif g.ranklistConst.COPY==a._type or a._type==2 then
a._panel_copy:setVisible(true)
a._lb_star:setText(a._data["star_number"])
a._lb_battle_name:setText(a._data["fortress_name"])
a._lb_power:setText("")
elseif g.ranklistConst.TOWER==a._type or a._type==3 then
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
if g.ranklistConst.FIGHTING==a._type or g.ranklistConst.PASS_SERVER==a._type then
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
elseif g.ranklistConst.TM_WORLD_CHAMPION==a._proxy.tabType then
local x=g.util:getPlatformNameByID_2(a._data["server_id"])
a._lb_name:setText(a._data["uname"]..x)
a._lb_name:setColor(e)
a._lb_power:setText(a._data["fight_force"])
j=string.format("%s%s",a._data["praised_num"],lang("ranklist_praise"))
end
a._lb_des:setText(n)
a._img_force:setVisible(h)
if h then
local y="public_word_duel_zhanli"
if g.ranklistConst.LEGION_BATTLE_GONGXIAN==a._type then
y="public_word_zhougongxian"
end
local z=string.format("%s%s.png",g.resPathConst.PublicWordSource,y)
a._img_force:loadTexture(z)
end
if f then
a:setHeadImage()
else
a:removeHeadImage()
end
a._img_legion_head:setVisible(i)
if i then
local A=g.databaseManager.clanIconReader:getIconPathById(a._data["legion_icon"])
if A then
a._img_legion_head:setScale(0.55)
a._img_legion_head:loadTexture(A)
end
end
local B=f or i
a._img_icon:setVisible(B)
end
_B(_M,"updatePraiseNum",2)
_BT(_M,"setHeadImage",7307)
_B(_M,"removeHeadImage",2230,"createInstance",239) end)
_R("game/game_TM/modules_TM/ranklist/components/RanklistTabCell",function(...) module(...,_SU"BaseListViewCell",_PS)
RanklistProxy=_RT"ranklist.RanklistProxy"
_B(_M,"ctor",2412,"init",6855)
_BT(_M,"onTouchEvent",3963)
_B(_M,"setSelected",3787,"cancelSelected",3788,"setData",5017)
_BT(_M,"btnHandler",2956)
function createEventTable(a)
local b={}
b["Button_meau"]=function()
if a.proxy.tabType==g.ranklistConst.NORMAL and a.tabIndex==g.ranklistConst.ALL_PLATFORM then
a:btnHandler()
else
a:btnHandler()
end
end
return b
end
_B(_M,"createTabSound",1958) end)
