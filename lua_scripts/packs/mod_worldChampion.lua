local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/worldChampion/EnWorldChampionProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
WorldChampionConst=_RC"WorldChampionConst"
WorldChampionProxy=_RM("worldChampion.WorldChampionProxy"):ins()
function enterPanel(a)
WorldChampionProxy:checkDataAvialable(function(...)
if not g.mainData.worldChampionData:contestIsOpen()then
g.alertSuspend:showAlert(lang("translate_1839"),nil,1)
return
end
if WorldChampionProxy.isShowEnterPanel then
g.moduleManager.open(g.panelNameConst.worldChampionEnterPanel)
else
WorldChampionProxy:setCurGrade(WorldChampionProxy:getMyRankId())
a:enterContest()
end
end)
end
function enterContest(a)
if not g.mainData.worldChampionData:contestIsOpen()then
g.alertSuspend:showAlert(lang("translate_1839"),nil,1)
return
end
WorldChampionProxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)
local b=g.mainData.configData:getConfig("open_worldchampion_time")
if not b or not g.timeUtil:checkTimeIsToday(b)then
g.mainData.configData:setConfig("open_worldchampion_time",g.timeManager:getServerTime())
end
g.mainData.worldChampionData:sendNoteToRoyalCity()
local c=g.mainData.worldChampionData:getCruStateDto()
if c.state==WorldChampionConst.CONTEST_TIME_STATE_GET32 then
g.moduleManager.open(g.panelNameConst.worldChampionGetMainPanel)
elseif c.state==WorldChampionConst.CONTEST_TIME_STATE_END then
g.moduleManager.open(g.panelNameConst.worldChampionEndPanel)
else
g.moduleManager.open(g.panelNameConst.worldChampionGet32Panel)
end
end end)
_R("game/modules/worldChampion/WorldChampionEndPanel",function(...) module(...,_SU"BasePanel",_PS)
WorldChampionEndHeroItem=_RM"worldChampion.compnent.WorldChampionEndHeroItem"
WorldChampionProxy=_RM"worldChampion.WorldChampionProxy"
WorldChampionHeroDto=_RS"worldChampion.WorldChampionHeroDto"
WorldChampionRankListItem=_RM"worldChampion.compnent.WorldChampionRankListItem"
_B(_M,"getName",497,"dispose",4983)
function _addNote(a)regNotification("worldChampion.refreshGetMainPanel",a._refreshPanel,a)end
function _removeNote(a)removeNotification("worldChampion.refreshGetMainPanel",a)end
_B(_M,"ctor",2400)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_champion_end")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_time=a.panel:getUIByName("Label_time")
a.Label_timeDes=a.panel:getUIByName("Label_timeDes")
a.Panel_champion=a.panel:getUIByName("Panel_champion")
a.Label_praise_number=a.panel:getUIByName("Label_praise_number")
a.Button_praise=a.panel:getUIByName("Button_praise")
a.Label_praise_des=a.panel:getUIByName("Label_praise_des")
a.Button_praise:setVisible(false)
a.Label_praise_des:setVisible(false)
a.Label_rank_name=a.panel:getUIByName("Label_rank_name")
a.Button_rank_list=a.panel:getUIByName("Button_rank_list")
a.Button_rank_listup=a.panel:getUIByName("Button_rank_listup")
a.Button_rank_listup:setVisible(false)
a.panel_seat=a.panel:getUIByName("Panel_seat")
a.panel_seat_init_pos_y=a.panel_seat:getPositionY()
a.profileImg=a.panel:getUIByName("Image_profile")
a.profileLab=a.panel:getUIByName("Label_title")
a.armaturePnl=a.panel:getUIByName("Panel_armature")
a.panel_return=a.panel:getUIByName("Panel_return")
a:initRankListItem()
end
_B(_M,"initRankListItem",3030,"setMenuOutSideClose",7588,"clearMenuRootLayout",2234,"showFinished",4324)
function _refreshPanel(a)
if a._curGrade==a._proxy:getCurGrade()then return end
a._curGrade=a._proxy:getCurGrade()
local b=a._proxy:getGradeDataByID(a._curGrade)["rank_name"]
a.Label_rank_name:setText(b)
a:_setHeroShow()
local c=a._proxy:getGradeDataByID(a._curGrade)["player_title_id"][1]
a:setPlayerTitle(c)
a:resetBtnPraisestate()
end
_B(_M,"setPlayerTitle",8057)
function resetBtnPraisestate(a)
local b=g.mainData.worldChampionData:getPraiseNumber()
local c=g.mainData.worldChampionData:getPraiseMaxNumber()
if b>=c then
g.util:shader(a.Button_praise,1)
else
g.util:shader(a.Button_praise,0)
end
a.Label_praise_des:setText(string.format(lang("translate_2903"),c-b))
end
function _setHeroShow(a)
a.dataTb=a.data[tostring(a._curGrade)]
if not a._heroItem then
local b=WorldChampionEndHeroItem:new()
a.Panel_champion:addChild(b)
a._heroItem=b
end
if a.dataTb~=nil then
a.Button_praise:setVisible(true)
a.Label_praise_des:setVisible(true)
a.Label_praise_number:setText(a.dataTb["praised_num"])
a.dto=WorldChampionHeroDto:new()
a.dto:setDataForRank(a.dataTb)
else
a.Button_praise:setVisible(false)
a.Label_praise_des:setVisible(false)
a.Label_praise_number:setText("")
a.dto=nil
end
a._heroItem:setData(a.dto)
end
_B(_M,"_addTimer",3604,"_timerCallBack",4865,"moveRankListItem",7408)
function _creatEventTb(a)
local b={}
b.Button_close=function()a:close()end
b.Button_praise=function()a:doPraise()end
b.Button_huigu=function()g.moduleManager.open(g.panelNameConst.worldChampionHuiGuPanel,{index=1,maxIndex=2,minIndex=1})end
b.Button_reward=function()g.moduleManager.open(g.panelNameConst.worldChampionPreRewardViewPanel)end
b.Button_rank_list=function()a:moveRankListItem(true)a.panel_seat:setVisible(true)end
b.Button_rank_listup=function()a:moveRankListItem(false)end
return b
end
_B(_M,"doPraise",5749)
function _creatEventSoundTb(a)
local b={}
b.Button_close=g.soundConst.SOUND_UI_NORMAL_BACK
b.Button_huigu=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_praise=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_reward=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_rank_list=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_rank_listup=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/worldChampion/WorldChampionEnterPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
WorldChampionEnterCell=_RM"worldChampion.compnent.WorldChampionEnterCell"
WorldChampionProxy=_RM"worldChampion.WorldChampionProxy"
_B(_M,"dispose",965)
function ctor(a)
super.ctor(a)
a.proxy=WorldChampionProxy:ins()
a.proxy:checkDataAvialable(function(...)a:initLayout()end)
a:setBlackBg()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_champion_rank")
a:addWidget(a.panel)
a.checkBox_choose=a.panel:getUIByName("CheckBox_choose")
local function b(b,c)
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
if c==CHECKBOX_STATE_EVENT_SELECTED then
a.proxy.isShowEnterPanel=false
elseif c==CHECKBOX_STATE_EVENT_UNSELECTED then
a.proxy.isShowEnterPanel=true
end
end
a.checkBox_choose:setSelectedState(not a.proxy.isShowEnterPanel)
a.checkBox_choose:addEventListenerCheckBox(b)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.showLVA=ListViewWithBaseCellAdapter:new()
a.showLV=a.panel:getUIByName("ListView_show")
a.showLVA:regUI(a.showLV,WorldChampionEnterCell,186,3,1,400)
a.showLVA:resetData(a.proxy:getGradeReaderData())
a.showLVA:selectedIndex(a.proxy:getMyRankId())
end
_B(_M,"createTabEvent",2609,"createTabSound",1930)
function getName(a)return g.panelNameConst.worldChampionEnterPanel end end)
_R("game/modules/worldChampion/WorldChampionFightBasePanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
WorldChampionGet32Item=_RM"worldChampion.compnent.WorldChampionGet32Item"
WorldChampionGet4Item=_RM"worldChampion.compnent.WorldChampionGet4Item"
WorldChampionProxy=_RM"worldChampion.WorldChampionProxy"
WorldChampionConst=_RC"WorldChampionConst"
WorldChampionRankListItem=_RM"worldChampion.compnent.WorldChampionRankListItem"
function _getItemByTimeState(a,b)
if not a._itemMap then
a._itemMap={
[WorldChampionConst.CONTEST_TIME_STATE_GET16]={class=WorldChampionGet32Item,groupNum=4},
[WorldChampionConst.CONTEST_TIME_STATE_GET8]={class=WorldChampionGet32Item,groupNum=4},
[WorldChampionConst.CONTEST_TIME_STATE_GET4]={class=WorldChampionGet32Item,groupNum=4},
[WorldChampionConst.CONTEST_TIME_STATE_GET2]={class=WorldChampionGet4Item,groupNum=0},
[WorldChampionConst.CONTEST_TIME_STATE_GET1]={class=WorldChampionGet4Item,groupNum=0},
[WorldChampionConst.CONTEST_TIME_STATE_END]={class=WorldChampionGet4Item,groupNum=0},
}
end
return a._itemMap[b]
end
function dispose(a)
if a._timerId then
g.timerManager:removeTimer(a._timerId)
a._timerId=nil
end
if a._fightItems then
for b,c in pairs(a._fightItems)do
c:dispose()
end
end
a._fightItems=nil
if a.rankListItem then a.rankListItem:dispose()end
super.dispose(a)
end
function ctor(a)
super.ctor(a)
a._proxy=WorldChampionProxy:ins()
a._curGrade=a._proxy:getCurGrade()
end
_B(_M,"_addNote",2,"_removeNote",2)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_champion_promotion32qiang")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Button_zhuwei=a.panel:getUIByName("Button_zhuwei")
a.Button_huigu=a.panel:getUIByName("Button_huigu")
a.Button_updateZhanli=a.panel:getUIByName("Button_updateZhanli")
a.Label_time=a.panel:getUIByName("Label_time")
a.Label_fightDes=a.panel:getUIByName("Label_fightDes")
a.Label_fightDes:setVisible(false)
a.Label_timeDes=a.panel:getUIByName("Label_timeDes")
a.Button_group1=a.panel:getUIByName("Button_group1")
a.Button_group2=a.panel:getUIByName("Button_group2")
a.Button_group3=a.panel:getUIByName("Button_group3")
a.Button_group4=a.panel:getUIByName("Button_group4")
a.Panel_bg=a.panel:getUIByName("Panel_bg")
a.Label_rank_name=a.panel:getUIByName("Label_rank_name")
a.Button_rank_list=a.panel:getUIByName("Button_rank_list")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.Button_group1]=function()a:_onTabCallback(1)end
b[a.Button_group2]=function()a:_onTabCallback(2)end
b[a.Button_group3]=function()a:_onTabCallback(3)end
b[a.Button_group4]=function()a:_onTabCallback(4)end
a.tabButtons:setButtons(b)
local c=a._proxy:getGradeDataByID(a._curGrade)["rank_name"]
a.Label_rank_name:setText(c)
a.Button_rank_listup=a.panel:getUIByName("Button_rank_listup")
a.Button_rank_listup:setVisible(false)
a.Label_rank_name=a.panel:getUIByName("Label_rank_name")
a.panel_seat=a.panel:getUIByName("Panel_seat")
a.panel_return=a.panel:getUIByName("Panel_return")
a.panel_seat_init_pos_y=a.panel_seat:getPositionY()
a:initRankListItem()
end
_B(_M,"setMenuOutSideClose",7588,"clearMenuRootLayout",2234,"initRankListItem",3030,"moveRankListItem",7408,"setDefaultSelect",3434,"_freshTabBtnVisible",4287,"freshHeroItem",5550,"_getFightItem",6072,"addTimer",3604,"_timerCallBack",4865,"getState",1223,"btnReturn",143,"btnZhuwei",2,"btnHuigu",2,"btnUpdatePower",2)
function btnShuoming(a)g.moduleManager.open(g.panelNameConst.introductionPanel,82)end
_B(_M,"freshRedPoint",1282)
function _creatEventTb(a)
local b={}
b.Button_return=function()a:btnReturn()end
b.Button_zhuwei=function()a:btnZhuwei()end
b.Button_huigu=function()a:btnHuigu(WorldChampionConst.CONTEST_TIME_STATE_GET16)end
b.Button_updateZhanli=function()a:btnUpdatePower()end
b.Button_intro=function()a:btnShuoming()end
b.Button_reward=function()g.moduleManager.open(g.panelNameConst.worldChampionPreRewardViewPanel)end
b.Button_rank_list=function()a:moveRankListItem(true)a.panel_seat:setVisible(true)end
b.Button_rank_listup=function()a:moveRankListItem(false)end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_return=g.soundConst.SOUND_UI_NORMAL_BACK
b.Button_zhuwei=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_huigu=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_updateZhanli=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_intro=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_reward=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_rank_list=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_rank_listup=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"_onTabCallback",3107,"getName",498) end)
_R("game/modules/worldChampion/WorldChampionGet32Panel",function(...) module(...,_SM"worldChampion.WorldChampionFightBasePanel",_PS)
_B(_M,"dispose",972,"ctor",223,"getName",499)
function _addNote(a)
regNotification("note_worldchampion_finish",a.freshHeroItem,a)
regNotification("note_worldChampion_delay_finish",a._noteDelayFinishHandler,a)
regNotification("worldChampion.refreshGetMainPanel",a._refreshPanel,a)
regNotification("worldChampion.note_contest_support_success",a.freshRedPoint,a)
super._addNote(a)
end
function _removeNote(a)
removeNotification("note_worldchampion_finish",a)
removeNotification("note_worldChampion_delay_finish",a)
removeNotification("worldChampion.refreshGetMainPanel",a)
removeNotification("worldChampion.note_contest_support_success",a)
super._removeNote(a)
end
_B(_M,"showFinished",4681,"_refreshPanel",6249,"_freshPanel",3288,"_noteDelayFinishHandler",5606,"btnZhuwei",6523,"btnUpdatePower",3998,"freshRedPoint",3811,"btnHuigu",3504) end)
_R("game/modules/worldChampion/WorldChampionGetMainPanel",function(...) module(...,_SU"BasePanel",_PS)
WorldChampionProxy=_RM"worldChampion.WorldChampionProxy"
WorldChampionHeroItem=_RM"worldChampion.compnent.WorldChampionHeroItem"
WorldChampionRankListItem=_RM"worldChampion.compnent.WorldChampionRankListItem"
PAGE_NUM=4
PAGE_HASNUM=8
function dispose(a)
a.proxy=nil
if a._timerId then
g.timerManager:removeTimer(a._timerId)
a._timerId=nil
end
a:_removeNote()
a:_crlaerHero()
if a.rankListItem then a.rankListItem:dispose()end
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=WorldChampionProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
_B(_M,"dataReady",3653)
function _addNote(a)
regNotification("note_worldChampion_delay_finish",a._noteDelayFinishHandler,a)
regNotification("worldChampion.refreshGetMainPanel",a._refreshPanel,a)
regNotification("note_worldchampion_frseh32pageinfo",a._freshHeroShow,a)
local b=function(b)a:outContest(b)end
g.network:regPushCallback("worldChampion.re.worldChampion.challenge",b)
end
function _removeNote(a)
removeNotification("note_worldChampion_delay_finish",a)
removeNotification("worldChampion.refreshGetMainPanel",a)
removeNotification("note_worldchampion_frseh32pageinfo",a)
g.network:removePushCallback("worldChampion.re.worldChampion.challenge")
end
function outContest(a,b)
if g.mainData.worldChampionData:getMyPos()==-1 then
local c=g.mainData.worldChampionData.csChangePosData
if c then
local d=g.util:getPlatformNameByID_2(c.atkServerId)
local e=string.format(lang("translate_2411"),c.atkName..d)
local f=function()a._proxy:csHeroDatasByPage(a._cruPage)end
g.alertManager:showRichTextConfirmAlert(lang("friend_20"),e,nil,f)
end
end
end
function showFinished(a)a:_refreshPanel()end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_champion_main")
a:addWidget(a.panel)
a.Button_backward=a.panel:getUIByName("Button_backward")
a.Button_forward=a.panel:getUIByName("Button_forward")
a.Label_stateTime=a.panel:getUIByName("Label_stateTime")
a.Label_stateTimeDes=a.panel:getUIByName("Label_stateTimeDes")
a.Image_bg1=a.panel:getUIByName("Image_bg1")
a.Image_bg2=a.panel:getUIByName("Image_bg2")
a.Image_bg3=a.panel:getUIByName("Image_bg3")
a.Image_bg4=a.panel:getUIByName("Image_bg4")
a.Image_select1=a.panel:getUIByName("Image_bg1_1")
a.Image_select2=a.panel:getUIByName("Image_bg2_2")
a.Image_select3=a.panel:getUIByName("Image_bg3_3")
a.Image_select4=a.panel:getUIByName("Image_bg4_4")
a.Label_fightCd=a.panel:getUIByName("Label_fightCd")
a.Image_fightCd=a.panel:getUIByName("Image_fightCd")
a.Button_rank_listup=a.panel:getUIByName("Button_rank_listup")
a.Button_rank_listup:setVisible(false)
a.Label_rank_name=a.panel:getUIByName("Label_rank_name")
a.panel_seat=a.panel:getUIByName("Panel_seat")
a.panel_return=a.panel:getUIByName("Panel_return")
a.panel_seat_init_pos_y=a.panel_seat:getPositionY()
a._selectTb={a.Image_select1,a.Image_select2,a.Image_select3,a.Image_select4}
for b,c in pairs(a._selectTb)do
c:setVisible(false)
end
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initRankListItem()
end
_B(_M,"initRankListItem",3030,"setMenuOutSideClose",7588,"clearMenuRootLayout",2234,"_addTimer",3604)
function _timerCallBack(a)
local b,c=g.mainData.worldChampionData:getTimerDesc()
a.Label_stateTimeDes:setText(c.desc..":")
a.Label_stateTime:setText(g.timeUtil:getTimeStringLongTime(b,true))
local d=g.timeManager:getServerTime()-g.mainData.worldChampionData:getFight32Time()
a.fightCd=a.fightCd or g.databaseManager.worldChampionConfigReader:getDbByKey("fight_cd")
if d>a.fightCd then
a.Image_fightCd:setVisible(false)
else
a.Image_fightCd:setVisible(true)
a.Label_fightCd:setText(a.fightCd-d)
end
end
function _refreshPanel(a)
if a._curGrade==a.proxy:getCurGrade()then return end
a._curGrade=a.proxy:getCurGrade()
a._selectIdex=a.proxy:getMainGetPos()or 1
a:_goTargetPage(a._selectIdex,true)
local b=a.proxy:getGradeDataByID(a._curGrade)["rank_name"]
a.Label_rank_name:setText(b)
end
function _goTargetPage(a,b,c)
if a._cruPage and a._cruPage==b and not c then return end
if a._cruPage then
a._selectTb[a._cruPage]:setVisible(false)
end
a._cruPage=b
a._selectTb[a._cruPage]:setVisible(true)
a:_freshBtnVisible()
local d=function()a:_freshHeroShow()end
a.proxy:getPageInfo(a._cruPage,d)
end
_B(_M,"_freshBtnVisible",2894)
function _freshHeroShow(a)
local b=(a._cruPage-1)*PAGE_HASNUM+1
local c=a._cruPage*PAGE_HASNUM
local d=g.mainData.worldChampionData:getHeroData()
a:_crlaerHero()
a._heroItemMap={}
local e=0
for f=b,c do
local h=d[f]
local i=WorldChampionHeroItem:new()
i:resetData(h)
e=e+1
local j=a.panel:getUIByName("Panel_order"..e)
j:addChild(i)
a._heroItemMap[f]=i
end
end
_B(_M,"_crlaerHero",5372,"_btnUpdatePower",2808,"_noteDelayFinishHandler",1886)
function createTabEvent(a)
local b={}
b.Button_close=function()a:close()end
b.Button_updateZhanli=function()a:_btnUpdatePower()end
b.Button_intro=function()g.moduleManager.open(g.panelNameConst.introductionPanel,82)end
b.Button_report=function()g.moduleManager.open(g.panelNameConst.worldChampionZhanjiPanel)end
b.Button_backward=function()a:_goTargetPage(a._cruPage+1)end
b.Button_forward=function()a:_goTargetPage(a._cruPage-1)end
b.Image_bg1=function()a:_goTargetPage(1)end
b.Image_bg2=function()a:_goTargetPage(2)end
b.Image_bg3=function()a:_goTargetPage(3)end
b.Image_bg4=function()a:_goTargetPage(4)end
b.Button_rank=function()a:rankList()end
b.Button_rank_list=function()a:moveRankListItem(true)a.panel_seat:setVisible(true)end
b.Button_rank_listup=function()a:moveRankListItem(false)end
b.Button_reward=function()g.moduleManager.open(g.panelNameConst.worldChampionPreRewardViewPanel)end
return b
end
_B(_M,"moveRankListItem",7408)
function rankList(a)
local b={g.ranklistConst.WORLD_CHAMPION_1,g.ranklistConst.WORLD_CHAMPION_2,g.ranklistConst.WORLD_CHAMPION_3,g.ranklistConst.WORLD_CHAMPION_4,g.ranklistConst.WORLD_CHAMPION_5,g.ranklistConst.WORLD_CHAMPION_6}
g.moduleManager.open(g.panelNameConst.ranklistPanel,{g.ranklistConst.WORLD_CHAMPION,b[a._curGrade]})
end
function createTabSound(a)
local b={}
b.Button_close=g.soundConst.SOUND_UI_NORMAL_BACK
b.Button_updateZhanli=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_intro=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_backward=g.soundConst.SOUND_CHANGE_PAGE_BTN
b.Button_forward=g.soundConst.SOUND_CHANGE_PAGE_BTN
b.Image_bg1=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Image_bg2=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Image_bg3=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Image_bg4=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_report=g.soundConst.SOUND_BATTLE_RECORD
b.Button_rank_list=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_rank_listup=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_rank=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_reward=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"getName",500) end)
_R("game/modules/worldChampion/WorldChampionHuiGuPanel",function(...) module(...,_SM"worldChampion.WorldChampionFightBasePanel",_PS)
HUIGULINKMAP={WorldChampionConst.CONTEST_TIME_STATE_GET1,WorldChampionConst.CONTEST_TIME_STATE_GET16}
_B(_M,"getName",501,"dispose",972,"ctor",4518)
function _addNote(a)
regNotification("worldChampion.refreshGetMainPanel",a._refreshPanel,a)
super._addNote(a)
end
function _removeNote(a)
removeNotification("worldChampion.refreshGetMainPanel",a)
super._removeNote(a)
end
_B(_M,"showFinished",4682,"_refreshPanel",5997,"_initPanel",4145,"getState",535,"freshRedPoint",1282,"btnReturn",4927,"btnHuigu",4717) end)
_R("game/modules/worldChampion/WorldChampionPlayerInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
HeadIcon=_RU"headIcon.headIcon"
WorldChampionProxy=_RM"worldChampion.WorldChampionProxy"
function ctor(a,b,c)
super.ctor(a,b)
a.proxy=WorldChampionProxy:ins()
a.data=c
a.npcData=a.data.npcData
a.extra=a.data.npcData["extra"]
a.heroInfo=a.data.heroInfo or g.databaseManager.heroReader:getRowById(a.extra["utid"])
a.uid=a.extra["uid"]
a:initPanel()
a:setData(c)
a:setOutSideClose(true)
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_royalCity_playerInfo")
a:addWidget(a.panel)
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_level=a.panel:getUIByName("Label_level")
a.lb_power=a.panel:getUIByName("Label_zhanDouLi")
a.lb_team=a.panel:getUIByName("Label_gongHui")
a.Image_icon=a.panel:getUIByName("Image_icon")
a.btn_invite=a.panel:getUIByName("Button_invite")
a.btn_arrangement=a.panel:getUIByName("Button_arrangement")
a.btn_chat=a.panel:getUIByName("Button_chat")
a.pl_num=a.panel:getUIByName("Panel_num")
a.btn_invite:setPositionX(a.btn_chat:getPositionX())
a.btn_invite:setTitleText(lang("ui_304"))
a.btn_invite:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.btn_arrangement:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.btn_chat:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
g.util.addLabelStroke(a.panel:getUIByName("Label_title"),ccc3(0x2d,0x1a,0x08))
a.vipNumber=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,-3)
a.pl_num:addChild(a.vipNumber)
a.vipNumber:setPosition(ccp(1,0))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b)
local c=g.util:getPlatformNameByID(a.extra.server_id)
a.lb_name:setText(a.extra["uname"]..c)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.extra.quality or a.heroInfo["init_quality"])))
a.lb_level:setText(a.extra["level"])
a.lb_power:setText(a.extra["fight_force"])
a.lb_team:setText(a.extra["guild_name"]or lang("friend_3"))
a.vipNumber:setText(a.extra["vip"])
local d=(g.mainData.userdata["pid"]~=a.extra.pid)or(g.mainData.userdata["server_id"]~=a.extra.server_id)
a.btn_invite:setVisible(d)
a.btn_arrangement:setVisible(d)
a.btn_chat:setVisible(false)
a:setUserHead()
end
_B(_M,"setUserHead",6659)
function createTabEvent(a)
local b={}
b["Button_chat"]=function()
g.moduleManager.open(g.panelNameConst.chatPanel,{channel=g.chatConst.CHAT_TAB_PRIVATE,toName=a.extra.uname,quality=a.extra.quality})a:close()
end
b["Button_arrangement"]=function()
a.proxy:openBattleFormation({isMe=function()return false end,serverId=a.extra.server_id,pid=a.extra.pid})
end
b["Button_invite"]=function()
a.proxy:userAttack(a.extra.server_id,a.extra.pid,a.extra)
end
return b
end
_B(_M,"createTabSound",4374)
function getName(a)return g.panelNameConst.worldChampionPlayerInfoPanel end
_B(_M,"dispose",965) end)
_R("game/modules/worldChampion/WorldChampionPreRewardViewPanel",function()return function(...) module(...,_SU"BasePanel",_PS)
worldChampionPreRewardCell=_RM"worldChampion.compnent.WorldChampionPreRewardCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TabButtonList=_RU"TabButtonList"
local MAX_TAB_NUM=6
function ctor(a,b,c)
super.ctor(a)
a._allType=nil
a._cur_type_index=1
a._btnList={}
Logger.showInfo("self._data---%s",a._data)
a:_initData()
a:_initLayout()
a:setOutSideClose(true)
a:setBlackBg()
end
_B(_M,"addNoter",2,"removeNoter",2)
function _initData(a)
a._data={}
local b=g.databaseManager.worldChampionGradeReader:getAllIds()
for c,d in pairs(b)do
local e=g.databaseManager.worldChampionGradeReader:getRowById(d)
a._data[c]=e
end
end
function getTypeDataByIndex(a,b)return a._data[b]end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_champion_reward_preview")
a:addWidget(a.panel)
a.panel:addEvent(a:_createEventTab())
local b={}
for c=1,MAX_TAB_NUM do
a["Button_tab"..c]=a.panel:getUIByName("Button_tab_rank"..c)
b[a["Button_tab"..c]]=function()
a:listButtonCallback(c)
end
a["tab_red_point"..c]=a.panel:getUIByName("Image_redPoint"..c)
a["tab_red_point"..c]:setVisible(false)
end
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.Button_tab1)
a.listView_title=a.panel:getUIByName("ListView_main")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_title,nil,140,1,1,100,0)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
a:updateRechargeList()
end
_B(_M,"listButtonCallback",1230)
function updateRechargeList(a)
local b=a:getTypeDataByIndex(a._cur_type_index)
if b then
a._listViewAdapter:resetData(b.player_title_id)
end
end
function cellCreater(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("worldChampionPreRewardCell")
if b~=nil then
return b
end
b=worldChampionPreRewardCell:new()
b:setCellType("worldChampionPreRewardCell")
return b
end
_B(_M,"_createEventTab",533,"setCurIndex",554)
function getName(a)return g.panelNameConst.worldChampionPreRewardViewPanel end
_B(_M,"dispose",1025) end end,true)
_R("game/modules/worldChampion/WorldChampionProxy",function(...) module(...,_SC"BaseProxy",_PS)
CopyAccountDto=_RS"copy.CopyAccountDto"
WorldChampionConst=_RC"WorldChampionConst"
FormationProxy=_RM"formation.FormationProxy"
_ins=nil
_B(_M,"ins",951,"essentialData",686)
function ctor(a)
super.ctor(a)
a.isShowEnterPanel=true
a.curGrade=nil
end
_B(_M,"setCurGrade",2018)
function getCurGrade(a)return a.curGrade or 1 end
_B(_M,"getGradeReaderData",6103,"getMyRankId",674,"getGradeDataByID",1605)
function getPageInfo(a,b,c)
local d=function(b,d)a:onGetPageInfo(b,d,c)end
g.network:sendMsg("worldChampion.getPageInfo",d,{a.curGrade,b})
end
function onGetPageInfo(a,b,c,d)
g.mainData.worldChampionData:setHeroData(b)
sendNotification("note_worldchampion_frseh32pageinfo")
end
function challenge(a,b,c)
if b:isMe()then return end
if g.mainData.worldChampionData:getTimeState()~=WorldChampionConst.CONTEST_STATE_TIME2 then
g.alertSuspend:showAlert(lang("translate_2402"))
return
end
local d=function(d,e)a:onChallenge(d,b,c)end
g.network:sendMsg("worldChampion.challenge",d,{b.grade,b.pos,b.serverId,b.pid,b.npcId})
end
function onChallenge(a,b,c,d)
if b.ret=="cd"then
g.alertSuspend:showAlert(lang("translate_2403"))
return
elseif b.ret=="lock"then
g.alertSuspend:showAlert(lang("translate_2404"))
a:getPageInfo(math.ceil(c.pos/8))
return
elseif b.ret=="grade"then
g.alertSuspend:showAlert(lang("translate_2902"))
return
elseif b.ret=="ok"then
local e=function()
if b.result==1 then
if g.mainData.worldChampionData:getMyPos()==-1 then
g.alertSuspend:showAlert(lang("translate_2405"))
else
g.alertSuspend:showAlert(lang("translate_2406"))
end
g.mainData.worldChampionData:chllenge32Success(c.pos,b.challenge_time)
a:getPageInfo(math.ceil(c.pos/8))
end
if d then
d()
end
end
a:_gotoChanllenge(b,c,e)
end
end
_B(_M,"_gotoChanllenge",7145,"_fightOver",7799)
function getPromotionInfo(a,b)
local c=function(c,d)
g.mainData.worldChampionData:resetPromotionHeroData(c,a.curGrade)
if b then b(c)end end
g.network:sendMsg("worldChampion.getPromotionInfo",c,{a.curGrade})
end
function get32Pos(a)
local b=g.mainData.worldChampionData:getMyHeroDtoOfPromotion(a.curGrade)
if b then
return math.ceil(b.pos/8)
end
return 1
end
_B(_M,"getMainGetPos",3330)
function updateFightInfo(a,b,c)
if g.mainData.worldChampionData:isPromotioning()then
g.alertSuspend:showAlert(lang("translate_2399"))
return
end
local d=a:getUpdatePowerLeastTime()
if d>=0 then
g.alertSuspend:showAlert(lang("translate_2284"))
return
end
if b then
if g.mainData.worldChampionData:isEnterState(b,a.curGrade)then
if b==WorldChampionConst.CONTEST_TIME_STATE_GET32 then
local e=g.mainData.worldChampionData:getMyHeroDto()
elseif b==WorldChampionConst.CONTEST_TIME_STATE_END then
else
local f=g.mainData.worldChampionData:getMyHeroDtoOfPromotion(a.curGrade)
local h,i=f:isWinerByState(b)
if not h and i==1 then
g.alertSuspend:showAlert(lang("translate_2400"))
return
end
end
else
g.alertSuspend:showAlert(lang("translate_2400"))
return
end
end
local j=function(a,b)if a.err=="cd"then
local d=g.databaseManager.worldChampionConfigReader:getDbByKey("no_update")
g.alertSuspend:showAlert(string.format(lang("translate_2401"),d))
return
end
g.alertSuspend:showAlert(lang("translate_2285"),nil,1)
g.mainData.worldChampionData:updataPowerSuccess(a)
if c then c()end
end
g.network:sendMsg("worldChampion.updateFightInfo",j)
end
_B(_M,"getUpdatePowerLeastTime",4365)
function getAuditionRecord(a,b)
local c=function(a,c)
g.mainData.worldChampionData:setGet32RecordData(a)
if b then b(a)end end
g.network:sendMsg("worldChampion.getAuditionRecord",c)
end
function getTempleInfo(a,b)
local c=function(a,c)if b then b(a)end end
g.network:sendMsg("worldChampion.getTempleInfo",c)
end
function getBattleRecordByRecordId(a,b,c)
local d=function(a,b)if c then c(a)end end
g.network:sendMsg("worldChampion.getBattleRecordByRecordId",d,{b})
end
_B(_M,"csCheckRecordByBrid",1504)
function support(a,b,c,d)
if a._csSupportTag then return end
if not WorldChampionConst.isSupportState(c)then
g.alertSuspend:showAlert(lang("translate_2407"),nil,1)
return
end
if g.mainData.worldChampionData:isHasSupportByStatePos(c,b.pos,a.curGrade)then
g.alertSuspend:showAlert(lang("translate_2408"),nil,1)
return
end
if not g.mainData.worldChampionData:isCanSupport(c)then
g.alertSuspend:showAlert(lang("translate_2409"),nil,1)
return
end
a._csSupportTag=true
local e=function(e,f)
a._csSupportTag=false
if e=="ok"then
g.alertSuspend:showAlert(lang("translate_2410"),nil,1)
g.mainData.worldChampionData:supportSuccess(c,b.pos,a.curGrade)
sendNotification("worldChampion.note_contest_support_success")
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_WENDINGTIANXIA_CHEER})
if d then d(e)end
end
end
g.network:sendMsg("worldChampion.support",e,{a.curGrade,b.pos})
end
function openBattleFormation(a,b)
if b.isNpc then
return
end
if b:isMe()then
g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_FORMATION)
else
FormationProxy:ins():sendGetOtherPositionInfoByMethod("worldChampion.getBattleDataOfUser",{b.serverId,b.pid})
end
end
_B(_M,"openPromotionReportPanel",7987)
function csCheckPromotionReport(a,b,c,d)
local e=function(a,b)
if next(a.report)then
if d then d(a.report)end
else
if a.noFight then
g.alertSuspend:showAlert(lang("translate_1991"))
return
else
g.alertSuspend:showAlert(lang("solo_zyl_31"))
return
end
end
end
g.network:sendMsg("worldChampion.getPromotionReport",e,{a.curGrade,b,c})
end
function getHerosOf32ByGroup(a,b)
local c=(b-1)*8+1
local d=b*8
local e=g.mainData.worldChampionData:getPromotionHeroData(a.curGrade)
local f={}
for h=c,d do
table.insert(f,e[h])
end
return f
end
function getHerosOf4(a)
local b=g.mainData.worldChampionData:getPromotionHeroData(a.curGrade)
local c={}
for d,e in pairs(b)do
if e:isWinerByState(WorldChampionConst.CONTEST_TIME_STATE_GET4)then
c[math.ceil(e.pos/8)]=e
end
end
return c
end
_B(_M,"isHasSupportRedPoint",5801)
function doPraise(a,b,c,d)
local e=g.mainData.worldChampionData:getPraiseNumber()
local f=g.mainData.worldChampionData:getPraiseMaxNumber()
if e>=f then
g.alertSuspend:showAlert(lang("vip_raffle_buy_null"))
return
end
local h=function(a)
if a=="ok"then
g.mainData.worldChampionData:setPraiseNumber(b,c)
local e=g.databaseManager.worldChampionConfigReader:getDbByKey("favour_reward")
g.rewardManager:addRewardsByFixTb(e,false)
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
g.rewardListInfoManager:showInfo(e)
if d then d()end
end
end
g.network:sendMsg("worldChampion.doPraise",h,{b,c})
end
function userAttack(a,b,c,d)
local e=function(b,c)a:onTestAtk(b,c,d)
end
g.network:sendMsg("worldChampion.userAttack",e,{b,c})
end
_B(_M,"onTestAtk",7334) end)
_R("game/modules/worldChampion/WorldChampionZhanjiPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
WorldChampionZhanjiCell=_RM"worldChampion.compnent.WorldChampionZhanjiCell"
WorldChampionProxy=_RM"worldChampion.WorldChampionProxy"
_B(_M,"getName",502,"dispose",1271,"ctor",3175)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_champion_zhanJi")
a:addWidget(a.panel)
a.ListView_zhanji=a.panel:getUIByName("ListView_zhanji")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_zhanji,WorldChampionZhanjiCell,90,5,1,842,10)
end
_B(_M,"showFinished",2507,"_initPanel",2850) end)
_R("game/modules/worldChampion/WorldChampionZhuWeiPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
WorldChampionZhuweiCell=_RM"worldChampion.compnent.WorldChampionZhuweiCell"
WorldChampionMySupportCell=_RM"worldChampion.compnent.WorldChampionMySupportCell"
WorldChampionProxy=_RM"worldChampion.WorldChampionProxy"
_B(_M,"dispose",224,"ctor",4571,"showFinished",806,"_initPanel",121)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_champion_promotion_Zhuwei")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Button_zhuwei=a.panel:getUIByName("Button_zhuwei")
a.Button_myzhuwei=a.panel:getUIByName("Button_myzhuwei")
a.Image_zhuwei=a.panel:getUIByName("Image_zhuwei")
a.Image_myzhuwei=a.panel:getUIByName("Image_myzhuwei")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.Button_zhuwei]=function()a:_btnZhuwei()end
b[a.Button_myzhuwei]=function()a:_btnMyZhuwei()end
a.tabButtons:setButtons(b)
a._selectIdex=1
a.tabButtons:setDefaultSelect(a.Button_zhuwei)
a.ListView_zhuwei=a.panel:getUIByName("ListView_zhuwei")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_zhuwei,nil,122,5,1,466,10)
a._listViewAdapter:regCellCreater(a._cellCreater,a)
a.Image_myzhuwei:setVisible(false)
end
_B(_M,"_cellCreater",7241,"_supportByIndex",2980,"_btnZhuwei",5590,"_btnMyZhuwei",7201,"_creatEventTb",533,"_creatEventSoundTb",533,"getName",503) end)
_R("game/modules/worldChampion/compnent/WorldChampionEndHeroItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"dispose",971,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_champion_end_cell")
a:addChild(a.panel)
a.Label_name=a.panel:getUIByName("Label_name")
a.Panel_zhanli=a.panel:getUIByName("Panel_zhanli")
a.Panel_hero=a.panel:getUIByName("Panel_hero")
a.Label_empty=a.panel:getUIByName("Label_empty")
a.Image_channel=a.panel:getUIByName("Image_channel")
a.Label_power=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.Panel_zhanli:addChild(a.Label_power)
end
_B(_M,"setData",7935,"_removeHeroSpine",4083,"createInstance",239) end)
_R("game/modules/worldChampion/compnent/WorldChampionEnterCell",function(...) module(...,_SU"BaseListViewCell",_PS)
WorldChampionProxy=_RM"worldChampion.WorldChampionProxy"
EnWorldChampionProxy=_RM("worldChampion.EnWorldChampionProxy"):ins()
function ctor(a)
a.proxy=WorldChampionProxy:ins()
a.isNow=false
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_champion_rank_cell")
a:addChild(a.panel)
a.pl_rank_icon=a.panel:getUIByName("Panel_rank_icon")
a.img_now_rank=a.panel:getUIByName("Image_now_rank")
a.btn_check=a.panel:getUIByName("Button_check")
a.btn_join=a.panel:getUIByName("Button_join")
a.label_title=a.panel:getUIByName("Label_title")
a.Panel_zhanli=a.panel:getUIByName("Panel_zhanli")
a.Label_power=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.Panel_zhanli:addChild(a.Label_power)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Button_join"]=function()a:join()end
b["Button_check"]=function()a:check()end
return b
end
function createTabSound(a)
local b={}
b["Button_join"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_check"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function join(a)a:enterContest()end
function check(a)a:enterContest()end
function enterContest(a)
a.proxy:setCurGrade(a.data["id"])
EnWorldChampionProxy:enterContest()
g.moduleManager.close(g.panelNameConst.worldChampionEnterPanel)
end
function setData(a,b)
super.setData(a,b)
a.isNow=b["id"]==a.proxy:getMyRankId()
a.img_now_rank:setVisible(a.isNow)
a.btn_check:setVisible(not a.isNow)
a.btn_join:setVisible(a.isNow)
a.label_title:setText(b["rank_name"])
a.level=b["fighting_lvl"]
local c=string.format("%s-%s",g.util.convertNumToShortStr_2(a.level[1]),g.util.convertNumToShortStr_2(a.level[2]))
a.Label_power:setText(c)
a.Label_power:setAnchorPoint(CCPoint(0.5,0))
a:addEffect(b["resource_effect"])
end
function addEffect(a,b)
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=b
c.path="common/"
a._effect_sprite=g.actionDisplayManager:getActionSprite(c)
a.pl_rank_icon:addNode(a._effect_sprite)
a._effect_sprite:play()
a:setSize(a._effect_sprite:getContentSize())
end end)
_R("game/modules/worldChampion/compnent/WorldChampionGet32Item",function(...) module(...,_SU"BaseUI",_PS)
WorldChampionHeroHeadItem=_RM"worldChampion.compnent.WorldChampionHeroHeadItem"
WorldChampionProxy=_RM"worldChampion.WorldChampionProxy"
WorldChampionConst=_RC"WorldChampionConst"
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
_B(_M,"createInstance",239,"ctor",2400)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_champion_promotion32qiang_cell")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a._heroNodes={}
for b=1,11 do
local c=a.panel:getUIByName("Image_photo_frame"..b)
table.insert(a._heroNodes,c)
end
end
_B(_M,"freshItem",7330)
function _getHeroDataByPos(a,b)
local c=1
local d=1
local e=WorldChampionConst.CONTEST_TIME_STATE_GET16
if b<=8 then
return a._heroList[b]
elseif b==9 then
d=4
e=WorldChampionConst.CONTEST_TIME_STATE_GET8
elseif b==10 then
c=5
d=8
e=WorldChampionConst.CONTEST_TIME_STATE_GET8
elseif b==11 then
d=8
e=WorldChampionConst.CONTEST_TIME_STATE_GET4
end
for f=c,d do
local g=a._heroList[f]
if g and g:isWinerByState(e)then
return g,e
end
end
end
_B(_M,"_clearHero",2936)
function _freshLine(a)
for b=1,14 do
local c=a.panel:getUIByName("Image_line"..b)
a:_setLine(c,LINE_IMAGE_GRAY_URL[b])
end
local d={WorldChampionConst.CONTEST_TIME_STATE_GET16,WorldChampionConst.CONTEST_TIME_STATE_GET8,WorldChampionConst.CONTEST_TIME_STATE_GET4}
local e=0
local f=8
local g=function(b,c,d,e)
for f=b,c do
local g=a._heroList[f]
if not g.isEmpty then
local h=g:isEnterState(e)
if h then
local i=a.panel:getUIByName("Image_line"..d)
local j,k=g:isWinerByState(e)
if j then
a:_setLine(i,LINE_IMAGE_LIGHT_URL[d])
return
end
end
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
function _btnZhankuang(a,b)
local c=0
local d=WorldChampionConst.CONTEST_TIME_STATE_GET16
if b<=4 then
d=WorldChampionConst.CONTEST_TIME_STATE_GET16
c=(a._group-1)*4+(b-1)
elseif b<=6 then
d=WorldChampionConst.CONTEST_TIME_STATE_GET8
c=(a._group-1)*2+(b-4-1)
elseif b==7 then
d=WorldChampionConst.CONTEST_TIME_STATE_GET4
c=(a._group-1)*1+(b-6-1)
end
a._proxy:openPromotionReportPanel(d,c)
end
_B(_M,"_creatEventTb",3944,"_creatEventSoundTb",2855) end)
_R("game/modules/worldChampion/compnent/WorldChampionGet4Item",function(...) module(...,_SU"BaseUI",_PS)
WorldChampionHeroHeadItem=_RM"worldChampion.compnent.WorldChampionHeroHeadItem"
WorldChampionProxy=_RM"worldChampion.WorldChampionProxy"
WorldChampionConst=_RC"WorldChampionConst"
LINE_IMAGE_LIGHT_URL={{path="jsonUI/publicSource/line/public_line_legend_light2.png",direction={}},
{path="jsonUI/publicSource/line/public_line_legend_light2.png",direction={2}},
{path="jsonUI/publicSource/line/public_line_legend_light2.png",direction={1}},
{path="jsonUI/publicSource/line/public_line_legend_light2.png",direction={2,1}},
{path="jsonUI/publicSource/line/public_line_legend_light3.png",direction={}},
{path="jsonUI/publicSource/line/public_line_legend_light3.png",direction={}},
}
LINE_IMAGE_GRAY_URL={{path="jsonUI/publicSource/line/public_line_legend_hui2.png",direction={}},
{path="jsonUI/publicSource/line/public_line_legend_hui2.png",direction={2}},
{path="jsonUI/publicSource/line/public_line_legend_hui2.png",direction={1}},
{path="jsonUI/publicSource/line/public_line_legend_hui2.png",direction={2,1}},
{path="jsonUI/publicSource/line/public_line_legend_hui3.png",direction={}},
{path="jsonUI/publicSource/line/public_line_legend_hui3.png",direction={}},
}
_B(_M,"createInstance",239,"ctor",2400)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_champion_promotion4qiang_cell")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.profileImg=a.panel:getUIByName("Image_profile")
a.profileLab=a.panel:getUIByName("Label_title")
a.armaturePnl=a.panel:getUIByName("Panel_armature")
a._heroNodes={}
for b=1,5 do
local c=a.panel:getUIByName("Image_photo_frame"..b)
table.insert(a._heroNodes,c)
end
end
_B(_M,"setPlayerTitle",8074)
function freshItem(a)
a._heroList=a._proxy:getHerosOf4()
a._heroHeadMap=a._heroHeadMap or{}
a._heroDtoMap={}
local b=5
for c=1,b do
local d=a._heroHeadMap[c]
if not d then
d=WorldChampionHeroHeadItem:new()
a._heroNodes[c]:addChild(d)
a._heroHeadMap[c]=d
end
local e=a:_getHeroDataByPos(c)
a._heroDtoMap[c]=e
d:setData(e,c,"fightItemTag4")
end
local f=a._proxy:getGradeDataByID(a._proxy:getCurGrade())["player_title_id"][1]
a:setPlayerTitle(f)
a:_freshLine()
end
function _getHeroDataByPos(a,b)
local c=1
local d=1
local e=WorldChampionConst.CONTEST_TIME_STATE_GET1
if b<=4 then
return a._heroList[b]
elseif b==5 then
d=4
end
for f=c,d do
local g=a._heroList[f]
if g and g:isWinerByState(e)then
return g
end
end
end
_B(_M,"_clearHero",2937)
function _freshLine(a)
for b=1,6 do
local c=a.panel:getUIByName("Image_line"..b)
a:_setLine(c,LINE_IMAGE_GRAY_URL[b])
end
local d={WorldChampionConst.CONTEST_TIME_STATE_GET2,WorldChampionConst.CONTEST_TIME_STATE_GET1}
local e=0
for f,g in pairs(d)do
for h=1,4 do
local i=a._heroList[h]
if g==WorldChampionConst.CONTEST_TIME_STATE_GET2 then
e=e+1
elseif i and i:isEnterState(g)then
e=e+1
end
if e>6 then return end
if i then
local j=i:isEnterState(g)
if j then
local k=a.panel:getUIByName("Image_line"..e)
local l,m=i:isWinerByState(g)
if l then
a:_setLine(k,LINE_IMAGE_LIGHT_URL[e])
else
if m==1 then
a:_setLine(k,LINE_IMAGE_GRAY_URL[e])
elseif m==0 then
a:_setLine(k,LINE_IMAGE_GRAY_URL[e])
end
end
end
end
end
end
end
_B(_M,"_setLine",5774)
function _btnZhankuang(a,b)
local c=0
local d=WorldChampionConst.CONTEST_TIME_STATE_GET2
if b<=2 then
d=WorldChampionConst.CONTEST_TIME_STATE_GET2
c=b-1
elseif b==3 then
d=WorldChampionConst.CONTEST_TIME_STATE_GET1
c=b-2-1
end
a._proxy:openPromotionReportPanel(d,c)
end
_B(_M,"_creatEventTb",3943,"_creatEventSoundTb",2854) end)
_R("game/modules/worldChampion/compnent/WorldChampionHeroHeadItem",function(...) module(...,_SU"BaseUI",_PS)
WorldChampionProxy=_RM"worldChampion.WorldChampionProxy"
WorldChampionConst=_RC"WorldChampionConst"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
_B(_M,"dispose",2912,"createInstance",239,"_addNote",1718,"_removeNote",1097,"ctor",3053)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_champion_promotionheadFrame_cell")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Panel_hero=a.panel:getUIByName("Image_headIcon")
a._heroIcon=BaseHeroIcon:new()
a.Panel_hero:addChild(a._heroIcon)
a._heroIcon:setPosition(ccp(-40,-40))
a.Image_me=a.panel:getUIByName("Image_me")
a.Image_isWin=a.panel:getUIByName("Image_isWin")
a.Panel_ZDL=a.panel:getUIByName("Panel_ZDL")
a.Label_name=a.panel:getUIByName("Label_name")
a.Image_channel=a.panel:getUIByName("Image_channel")
a.Label_power=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.Panel_ZDL:addChild(a.Label_power)
end
_B(_M,"_freshPowerHandler",3205,"_getHeadPicByHtid",7254)
function setData(a,b,c,d)
a._heroDto=b
if not a._heroDto or a._heroDto.isEmpty then
a.panel:setVisible(false)
return
end
a.panel:setVisible(true)
local e,f,h=g.util:getPlatformNameByID_2(a._heroDto.serverId)
a.Image_channel:loadTexture(f)
a.Label_name:setText(a._heroDto.name..h)
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._heroDto.record.init_quality)))
a.Label_power:setText(a._heroDto.power)
a.Image_me:setVisible(a._heroDto:isMe())
a._heroIcon:setHtid(a._heroDto.utid,80,a:_getHeadPicByHtid(a._heroDto.utid,nil,a._heroDto.dressId))
a.Image_isWin:setVisible(false)
local i=function(b)
local c,d=a._heroDto:isWinerByState(b)
if c then
a.Image_isWin:setVisible(true)
g.util:shader(a,0,true)
else
a.Image_isWin:setVisible(false)
g.util:shader(a,d,true)
end
end
if d=="fightItemTag32"then
if c<9 then
i(WorldChampionConst.CONTEST_TIME_STATE_GET16)
elseif c<11 then
i(WorldChampionConst.CONTEST_TIME_STATE_GET4)
end
elseif d=="fightItemTag4"then
if c<5 then
i(WorldChampionConst.CONTEST_TIME_STATE_GET2)
end
end
end
_B(_M,"isWin",645,"_goFormation",2229,"_creatEventTb",2451,"_creatEventSoundTb",1826) end)
_R("game/modules/worldChampion/compnent/WorldChampionHeroItem",function(...) module(...,_SU"BaseUI",_PS)
WorldChampionProxy=_RM"worldChampion.WorldChampionProxy"
function dispose(a)a:_clearHeroRes()super.dispose(a)end
function ctor(a)
super.ctor(a)
a.proxy=a.WorldChampionProxy:ins()
a:_initLayout()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_champion_mainItem")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Panel_hero=a.panel:getUIByName("Panel_hero")
a.Label_name=a.panel:getUIByName("Label_name")
a.Panel_zhanli=a.panel:getUIByName("Panel_zhanli")
a.Button_check=a.panel:getUIByName("Button_check")
a.Image_myself=a.panel:getUIByName("Image_myself")
a.Image_channel=a.panel:getUIByName("Image_channel")
a.Label_power=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.Panel_zhanli:addChild(a.Label_power)
end
function _btnCheck(a)local b=function()end a.proxy:openBattleFormation(a._heroDto)end
function _btnChallenge(a)local b=function()end a.proxy:challenge(a._heroDto,b)end
_B(_M,"_creatEventTb",4001,"_creatEventSoundTb",3091)
function resetData(a,b)
a._heroDto=b
a.Label_power:setText(a._heroDto.power)
a.Label_name:setText(a._heroDto.name)
if a._heroDto.isNpc then
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(1)))
else
local c,d,e=g.util:getPlatformNameByID_2(a._heroDto.serverId)
a.Image_channel:loadTexture(d)
a.Label_name:setText(a._heroDto.name..e)
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._heroDto.record.init_quality)))
end
a.Image_myself:setVisible(a._heroDto:isMe())
a:_addArmature()
a.Button_check:setVisible(not a._heroDto.isNpc)
end
_B(_M,"_addArmature",7309,"_removeHeroView",5156,"_loadHeroRes",4710,"_clearHeroRes",3784,"createInstance",239) end)
_R("game/modules/worldChampion/compnent/WorldChampionMySupportCell",function(...) module(...,_SU"BaseListViewCell",_PS)
WorldChampionConst=_RC"WorldChampionConst"
function dispose(a)a._proxy=nil end
_B(_M,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_championpromotion_myZhuWei")
a:addChild(a.panel)
a.Label_game_name=a.panel:getUIByName("Label_game_name")
a.Label_rival_name=a.panel:getUIByName("Label_rival_name")
a.Image_state=a.panel:getUIByName("Image_state")
a.Image_zhichi=a.panel:getUIByName("Image_zhichi")
end
_B(_M,"setData",7769) end)
_R("game/modules/worldChampion/compnent/WorldChampionPreRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a,b)
a.data={}
a._callBack=nil
a._isSelect=false
a:initLayout()
end
function setData(a,b,c)
super.setData(a,b,c)
local d=g.databaseManager.playerTitleReader:getRowById(b)
a.nameLab:setText(d.des)
local e=ccc3(g.qualityColourConst.getColourByQualityId(d.quality))
a.nameLab:setColor(e)
if d.show_type==1 then
a.profileLab:setVisible(true)
a.profileImg:setVisible(false)
a.profileLab:setText(d.name)
a.profileLab:setColor(g.util.getColorByString(d.colour))
elseif d.show_type==2 then
a.profileLab:setVisible(false)
a.profileImg:setVisible(true)
a.profileImg:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,d.large_pic))
elseif d.show_type==3 then
a.profileLab:setVisible(false)
a.profileImg:setVisible(false)
local f={}
f.type=g.modelConst.MT_NORMALEFFECT
f.motion_id=d.arma_file
f.path="common/"
if a.armature then
a.armature:dispose()
a.armature:removeFromParentAndCleanup(true)
a.armature=nil
end
a.armature=g.actionDisplayManager:getActionSprite(f)
a.armature:setScale(d.scale or 1)
a.armaturePnl:addNode(a.armature)
a.armature:playArmature(d.large_pic)
end
if d.is_infinite==1 then
a.restLab:setVisible(false)
a.infiniteLab:setText(lang("translate_1196"))
else
a.restLab:setVisible(true)
a.infiniteLab:setText(lang("ui_2189"))
end
a.infiniteLab:setColor(e)
local h=""
if d.equip_all==1 then
h=lang("translate_1251")
else
h=lang("translate_1252")
end
a.equipAttrLab:setText(string.format("%s %s",a:getStrByAttrList(d.equip_attr),h))
a.openAttrLab:setText(a:getStrByAttrList(d.open_attr))
if d.is_infinite==0 then
a.restTimeLab:setText(g.timeUtil:getTimeStringLongTime(d.time))
else
a.restTimeLab:setText(lang("translate_1197"))
end
end
_B(_M,"getStrByAttrList",6346)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_champion_reward_preview_cell")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.profileImg=a.panel:getUIByName("Image_profile")
a.profileLab=a.panel:getUIByName("Label_specialProfile")
a.armaturePnl=a.panel:getUIByName("Panel_armature")
a.nameLab=a.panel:getUIByName("Label_name")
a.infiniteLab=a.panel:getUIByName("Label_isInfinite")
a.equipAttrLab=a.panel:getUIByName("Label_equipAttr")
a.openAttrLab=a.panel:getUIByName("Label_openAttr")
a.restLab=a.panel:getUIByName("Label_rest")
a.restTimeLab=a.panel:getUIByName("Label_restTime")
a.progressLab=a.panel:getUIByName("Label_progress")
g.util.addLabelStrokeHex(a.profileLab,"000000",1)
a.panel:addEvent(a:createEventTable())
end
_B(_M,"createTabSound",1915)
function createEventTable(a)
local b={}
b["Button_activate"]=function()
g.bindableDataChecker:checkDataAvialable(
function()g.moduleManager.open(g.panelNameConst.playerTitlePanel)end,
{g.mainData.playerTitleData}
)
end
return b
end
_B(_M,"dispose",224) end)
_R("game/modules/worldChampion/compnent/WorldChampionRankListItem",function(...) module(...,_SU"BaseUI",_PS)
WorldChampionProxy=_RM"worldChampion.WorldChampionProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
WorldChampionRankListItemCell=_RM"worldChampion.compnent.WorldChampionRankListItemCell"
_B(_M,"createInstance",239,"ctor",2400)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_champion_rank_list")
a:addChild(a.panel)
print("======WorldChampionRankListItem===0",a._proxy:getCurGrade())
a.showLVA=ListViewWithBaseCellAdapter:new()
a.showLV=a.panel:getUIByName("ListView_ranklist")
a.showLVA:regUI(a.showLV,WorldChampionRankListItemCell,50,5,1,380)
a.showLVA:resetData(a._proxy:getGradeReaderData())
a.showLVA:selectedIndex(a._proxy:getCurGrade())
end
_B(_M,"dispose",2962) end)
_R("game/modules/worldChampion/compnent/WorldChampionRankListItemCell",function(...) module(...,_SU"BaseListViewCell",_PS)
WorldChampionProxy=_RM"worldChampion.WorldChampionProxy"
_B(_M,"dispose",959,"ctor",2400)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_champion_rank_list_cell")
a:addChild(a.panel)
a.Image_rankname_bg=a.panel:getUIByName("Image_rankname_bg")
a.Label_rank_name=a.panel:getUIByName("Label_rank_name")
a.Image_select=a.panel:getUIByName("Image_select")
a.Image_select:setVisible(false)
a.Image_rankname_bg:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b.Panel_click=function()a:cellSelectedBySelf()end
return b
end
function createTabSound(a)
local b={}
b.Panel_click=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function setData(a,b,c)super.setData(a,b,c)a.Label_rank_name:setText(b["rank_name"])end
function setSelected(a)
if a._isSclected then return end
a._isSelected=true
a.Image_select:setVisible(true)
a.Image_rankname_bg:setVisible(true)
a._proxy:setCurGrade(a.data["id"])
sendNotification("worldChampion.refreshGetMainPanel")
end
function cancelSelected(a)
a._isSelected=false
a.Image_select:setVisible(false)
a.Image_rankname_bg:setVisible(false)
end end)
_R("game/modules/worldChampion/compnent/WorldChampionZhanjiCell",function(...) module(...,_SU"BaseListViewCell",_PS)
WorldChampionProxy=_RM"worldChampion.WorldChampionProxy"
_B(_M,"ctor",2400)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_champion_zhanJi_cell")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_battleName=a.panel:getUIByName("Label_battleName")
a.Label_rival_name=a.panel:getUIByName("Label_rival_name")
a.Image_state=a.panel:getUIByName("Image_state")
end
_B(_M,"setData",7353,"_btnCheck",1067,"_creatEventTb",2444,"_creatEventSoundTb",1818) end)
_R("game/modules/worldChampion/compnent/WorldChampionZhuweiCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
_B(_M,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_world_champion_promotion_Zhuwei_cell")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Image_ranking=a.panel:getUIByName("Image_ranking")
a.Label_ranking=a.panel:getUIByName("Label_ranking")
a.Label_ranking:setVisible(false)
a.Label_rank_number=a.panel:getUIByName("Label_rank_number")
a.Image_lvBg=a.panel:getUIByName("Image_lvBg")
a.Label_name=a.panel:getUIByName("Label_name")
a.Image_group=a.panel:getUIByName("Image_group")
a.Image_channel=a.panel:getUIByName("Image_channel")
a._heroIcon=BaseHeroIcon:new()
a.Image_group:addChild(a._heroIcon)
a._heroIcon:setPosition(ccp(-40,-40))
a.Panel_fightnum=a.panel:getUIByName("Panel_fightnum")
a.Label_power=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.Panel_fightnum:addChild(a.Label_power)
end
_B(_M,"setData",8086,"_getHeadPicByHtid",7180,"_creatEventTb",2852,"_creatEventSoundTb",1824) end)
