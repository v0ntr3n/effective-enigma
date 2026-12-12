local _P=require("packs.init")local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=
_P.su local _SC=_P.sc local _RM=_P.rm local _RT=_P.rt local _RS=_P.rs local _RU=_P.ru local function _wcExitTMIfNonTMScene(selfPanel)local ok,TMContext=pcall(require,"core.TMContext")local active=(ok and type(TMContext)=="table")and((TMContext.isInTM and TMContext.isInTM())or(TMContext.isActive and TMContext.isActive()))or(g and g.isTM==true)if not active then return end local mm=g and g.moduleManager local sc=(mm and mm._nextSceneName)or(mm and mm.getCurrentSceneName and mm:getCurrentSceneName())or""if type(sc)=="string"and(string.find(sc,"game_TM",1,true)or string.find(sc,"^game%.modules%.fight%.scene%..*Time.*Scene$"))then return end local pm=mm and mm.moduleManagerController and mm.moduleManagerController.panelManager if pm and type(pm.panelMap)=="table"then for pName,entry in pairs(pm.panelMap)do local pObj=type(entry)=="table"and entry.panel or nil if pObj~=nil and pObj~=selfPanel and not(tolua and tolua.isnull and tolua.isnull(pObj))then if type(pName)=="string"and string.find(pName,"game_TM",1,true)then return end end end end if type(_G.exitTimeMachine)=="function"then _G.exitTimeMachine()end if ok and type(TMContext)=="table"and type(TMContext.exit)=="function"then TMContext.exit()end end _R(
"game/game_TM/modules_TM/worldChampion/EnWorldChampionProxy",function(...)module(...,_SC"BaseProxy_TM",_PS)POP_DATA_LEN=20 _B(_M
,"ins",951)WorldChampionConst=require("game.game_TM.consts_TM.WorldChampionConst")WorldChampionProxy=_RT(
"worldChampion.WorldChampionProxy"):ins()function enterEndPanel(a,b)g.moduleManager.open(g.panelNameConst_TM.
worldChampionEndPanel_Show)if not b then a:showFashionPanel()end end function enterPanel(a,b)if b then g.mainData_TM.
worldChampionData:setShowStage(b)end if not g.mainData_TM.worldChampionData:contestIsOpen(true,b)then return end
WorldChampionProxy:checkDataAvialable(function(...)if not g.mainData_TM.worldChampionData:getDataState()then return end
WorldChampionProxy:setCurGrade(WorldChampionProxy:getMyRankId())a:enterContest(b)end)end function enterContest(a,b)if not g.
mainData_TM.worldChampionData:contestIsOpen(true,b)then return end WorldChampionProxy:checkDataAvialable(function(...)if not
g.mainData_TM.worldChampionData:getDataState()then return end a:dataReady(b)end)end function dataReady(a,b)if not b then
local c=g.mainData_TM.configData:getConfig("open_worldchampion_time")if not c or not g.timeUtil:checkTimeIsToday(c)then g.
mainData_TM.configData:setConfig("open_worldchampion_time",g.timeManager:getServerTime())end end g.mainData_TM.
worldChampionData:sendNoteToRoyalCity()local d=g.mainData_TM.worldChampionData:getCruStateDto()if d.state==WorldChampionConst
.CONTEST_TIME_STATE_GET32 then g.moduleManager.open(g.panelNameConst_TM.worldChampionGetMainPanel)elseif d.state==
WorldChampionConst.CONTEST_TIME_STATE_END then g.moduleManager.open(g.panelNameConst_TM.worldChampionEndPanel)else g.
moduleManager.open(g.panelNameConst_TM.worldChampionGet32Panel)end if not b then a:showFashionPanel()end end function
showFashionPanel(a)local b=g.localDataManager:getString(g.localDataConst.worldChampionFashionAutoPopDate)if b~=""then a.
AutoPopData=cjson.decode(b)else a.AutoPopData={}end local c=g.mainData_TM.userdata.pid..g.mainData_TM.userdata.server_id
local d=a.AutoPopData[c]local e=false if not d then e=true else if d==a:getDateString()then e=false else e=true end end if e
then g.moduleManager.open(g.panelNameConst_TM.worldChampionPreViewFashionPanel)end end _B(_M,"getDateString",3931)function
savePopDate(a)local b=a:getDateString()local c=g.mainData_TM.userdata.pid..g.mainData_TM.userdata.server_id if not a.
AutoPopData[c]then local d=0 for e,f in pairs(a.AutoPopData)do d=d+1 end if d>=POP_DATA_LEN then local h for i,j in pairs(a.
AutoPopData)do h=i break end a.AutoPopData[h]=nil end end a.AutoPopData[c]=b g.localDataManager:setString(g.localDataConst.
worldChampionFashionAutoPopDate,cjson.encode(a.AutoPopData))end end)_R(
"game/game_TM/modules_TM/worldChampion/WorldChampionEndPanel",function(...)module(...,_SU"BasePanel",_PS)
WorldChampionEndHeroItem=_RT"worldChampion.compnent.WorldChampionEndHeroItem"WorldChampionProxy=_RT
"worldChampion.WorldChampionProxy"WorldChampionHeroDto=require("game.game_TM.struct_TM.worldChampion.WorldChampionHeroDto"
)_BT(_M,"getName",497)function dispose(a)if a._timerId then g.timerManager:removeTimer(a._timerId)a._timerId=nil end a:_removeNote()if a.rankListItem then a.rankListItem:dispose()end super.dispose(a)_wcExitTMIfNonTMScene(a)end _B(_M,"_addNote",835,"_removeNote",217,"ctor",2400)_BT(_M,"_initLayout",8232)_B(_M,
"initRankListItem",3030,"setMenuOutSideClose",7588,"clearMenuRootLayout",2234,"showFinished",4324,"_refreshPanel",6496,
"resetBtnPraisestate",2,"_setHeroShow",7114,"_addTimer",3604)_BT(_M,"setPlayerTitle",8057)_BT(_M,"_timerCallBack",4865)_B(_M,
"moveRankListItem",7408)function _creatEventTb(a)local b={}b.Button_close=function()_wcExitTMIfNonTMScene(a)a:close()end b.Button_huigu=function()g.
moduleManager.open(g.panelNameConst_TM.worldChampionHuiGuPanel,{index=1,maxIndex=2,minIndex=1})end b.Button_reward=function()
g.moduleManager.open(g.panelNameConst_TM.worldChampionPreRewardTMViewPanel)end b.Button_rank_list=function()a:
moveRankListItem(true)a.panel_seat:setVisible(true)end b.Button_rank_listup=function()a:moveRankListItem(false)end b.
Button_treasure_shop=function()a:onTreasureShop()end b.Button_juncang=function()a:onJuncang()end return b end _BT(_M,
"onTreasureShop",1183,"onJuncang",1121)_B(_M,"doPraise",5749,"_creatEventSoundTb",6203)end)_R(
"game/game_TM/modules_TM/worldChampion/WorldChampionEndPanel_Show",function(...)module(...,_SU"BasePanel",_PS)
WorldChampionEndHeroItem=_RT"worldChampion.compnent.WorldChampionEndHeroItem"WorldChampionProxy=_RT
"worldChampion.WorldChampionProxy"WorldChampionHeroDto=require("game.game_TM.struct_TM.worldChampion.WorldChampionHeroDto")
function getName(a)return g.panelNameConst_TM.worldChampionEndPanel_Show end function dispose(a)if a._timerId then g.timerManager:removeTimer(a._timerId)a._timerId=nil end a:_removeNote()if a.rankListItem then a.rankListItem:dispose()end super.dispose(a)_wcExitTMIfNonTMScene(a)end _B(_M,"_addNote",835,
"_removeNote",217,"ctor",2400)_BT(_M,"_initLayout",8232)_B(_M,"initRankListItem",3030,"setMenuOutSideClose",7588,
"clearMenuRootLayout",2234,"showFinished",4324,"_refreshPanel",6496,"resetBtnPraisestate",2,"_setHeroShow",7114,"_addTimer",
3604)_BT(_M,"setPlayerTitle",8057)function _timerCallBack(a)local b=g.mainData.timeMachineData:getTmEndTime()local c=g.
timeManager:getServerTime()local d=b-c local e={}e.desc=lang("translate_4324")a.Label_timeDes:setText(e.desc..":")a.
Label_time:setText(g.timeUtil:getTimeStringLongTime(d,true))end _B(_M,"moveRankListItem",7408)function _creatEventTb(a)local
b={}b.Button_close=function()_wcExitTMIfNonTMScene(a)a:close()end b.Button_huigu=function()if not g.mainData_TM.worldChampionData:contestIsOpen()and
g.mainData_TM.worldChampionData:getShowStage()then g.alertSuspend:showAlert(lang("translate_4381"))return end g.moduleManager
.open(g.panelNameConst_TM.worldChampionHuiGuPanel,{index=1,maxIndex=2,minIndex=1})end b.Button_reward=function()g.
moduleManager.open(g.panelNameConst_TM.worldChampionPreRewardTMViewPanel)end b.Button_rank_list=function()a:moveRankListItem(
true)a.panel_seat:setVisible(true)end b.Button_rank_listup=function()a:moveRankListItem(false)end b.Button_treasure_shop=
function()a:onTreasureShop()end b.Button_juncang=function()a:onJuncang()end return b end _BT(_M,"onTreasureShop",1183,
"onJuncang",1121)_B(_M,"doPraise",5749,"_creatEventSoundTb",6203)end)_R(
"game/game_TM/modules_TM/worldChampion/WorldChampionFightBasePanel",function(...)module(...,seeall(
"game.game_TM.modules_TM.worldChampion.WorldChampionPanelBase"),_PS)TabButtonList=_RU"TabButtonList"WorldChampionGet32Item=
_RT"worldChampion.compnent.WorldChampionGet32Item"WorldChampionGet8Item=_RT"worldChampion.compnent.WorldChampionGet8Item"
WorldChampionConst=require("game.game_TM.consts_TM.WorldChampionConst")function _getItemByTimeState(a,b)if not a._itemMap
then local c=a.WorldChampionConst a._itemMap={[c.CONTEST_TIME_STATE_GET32_1]={class=a.WorldChampionGet32Item,groupNum=8},[c.
CONTEST_TIME_STATE_GET16]={class=a.WorldChampionGet32Item,groupNum=8},[c.CONTEST_TIME_STATE_GET8]={class=a.
WorldChampionGet32Item,groupNum=8},[c.CONTEST_TIME_STATE_GET4]={class=a.WorldChampionGet8Item,groupNum=0},[c.
CONTEST_TIME_STATE_GET2]={class=a.WorldChampionGet8Item,groupNum=0},[c.CONTEST_TIME_STATE_GET1]={class=a.
WorldChampionGet8Item,groupNum=0},[c.CONTEST_TIME_STATE_END]={class=a.WorldChampionGet8Item,groupNum=0},}end return a.
_itemMap[b]end function dispose(a)if a._fightItems then for b,c in pairs(a._fightItems)do c:dispose()end end a._fightItems=
nil super.dispose(a)_wcExitTMIfNonTMScene(a)end function ctor(a)super.ctor(a)a._proxy=a.WorldChampionProxy:ins()a._curGrade=a._proxy:getCurGrade()end
_B(_M,"_addNote",2,"_removeNote",2)function _initLayout(a)a.panel=g.baseJsonUI:new("UI_world_champion_promotion32qiang_tm")a:
addWidget(a.panel)a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())a.Button_zhuwei=a.
panel:getUIByName("Button_zhuwei")a.Button_huigu=a.panel:getUIByName("Button_huigu")a.Button_updateZhanli=a.panel:
getUIByName("Button_updateZhanli")a.Label_time=a.panel:getUIByName("Label_time")a.Label_fightDes=a.panel:getUIByName(
"Label_fightDes")a.Label_fightDes:setVisible(false)a.Label_timeDes=a.panel:getUIByName("Label_timeDes")a.Panel_bg=a.panel:
getUIByName("Panel_bg")a.Button_rank_list=a.panel:getUIByName("Button_rank_list")a:_bindRankSeatWidgets()a.tabButtons=a.
TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),
ccc3(0x5c,0x33,0x20),ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:
setAllDefaultSound()local b={}for c=1,8 do local d=a.panel:getUIByName("Button_group"..c)a["Button_group"..c]=d local e=c b[d
]=function()a:_onTabCallback(e)end end a.tabButtons:setButtons(b)a.Label_rank_name:setText(a._proxy:getGradeDataByID(a.
_curGrade)["rank_name"])end _B(_M,"setDefaultSelect",3434)function _freshTabBtnVisible(a)local b=a:_getItemByTimeState(a:
getState())for c=1,8 do a["Button_group"..c]:setVisible(c<=b.groupNum)end end _B(_M,"freshHeroItem",5550)function
_getFightItem(a,b)a._fightItems=a._fightItems or{}if not a._fightItems[b]then local c=a:_getItemByTimeState(b).class:new()a.
Panel_bg:addChild(c)a._fightItems[b]=c end return a._fightItems[b]end function addTimer(a)a:_startSecTimer()end function
_timerCallBack(a)a:_updateScheduleTimerLabels(a.Label_timeDes,a.Label_time)end _BT(_M,"getState",1223)function btnReturn(a)_wcExitTMIfNonTMScene(a)a:close()end _B(_M,
"btnZhuwei",2,"btnHuigu",2,"btnUpdatePower",2)function btnShuoming(a)g.moduleManager.open(g.panelNameConst_TM.
introductionPanel,138)end _B(_M,"freshRedPoint",1282)function _creatEventTb(a)return{Button_return=function()a:btnReturn()end
,Button_zhuwei=function()a:btnZhuwei()end,Button_huigu=function()a:btnHuigu(a.WorldChampionConst.CONTEST_TIME_STATE_GET16)end
,Button_updateZhanli=function()a:btnUpdatePower()end,Button_intro=function()a:btnShuoming()end,Button_reward=function()g.
moduleManager.open(g.panelNameConst_TM.worldChampionPreRewardTMViewPanel)end,Button_rank_list=function()a:moveRankListItem(
true);a.panel_seat:setVisible(true)end,Button_rank_listup=function()a:moveRankListItem(false)end,}end function
_creatEventSoundTb(a)local b=g.soundConst.SOUND_UI_NORMAL_CLICK return{Button_return=g.soundConst.SOUND_UI_NORMAL_BACK,
Button_zhuwei=b,Button_huigu=b,Button_updateZhanli=b,Button_intro=b,Button_reward=b,Button_rank_list=b,Button_rank_listup=b,}
end _B(_M,"_onTabCallback",3107)_BT(_M,"getName",498)end)_R("game/game_TM/modules_TM/worldChampion/WorldChampionGet32Panel",
function(...)module(...,seeall("game.game_TM.modules_TM.worldChampion.WorldChampionFightBasePanel"),_PS)_B(_M,"dispose",972,
"ctor",223)_BT(_M,"getName",499)function _addNote(a)regNotification("tm_note_worldchampion_finish",a.freshHeroItem,a
)regNotification("tm_note_worldChampion_delay_finish",a._noteDelayFinishHandler,a)regNotification(
"tm_worldChampion.refreshGetMainPanel",a._refreshPanel,a)regNotification("tm_worldChampion.note_contest_support_success",a.
freshRedPoint,a)super._addNote(a)end function _removeNote(a)removeNotification("tm_note_worldchampion_finish",a
)removeNotification("tm_note_worldChampion_delay_finish",a)removeNotification("tm_worldChampion.refreshGetMainPanel",a
)removeNotification("tm_worldChampion.note_contest_support_success",a)super._removeNote(a)end _B(_M,"showFinished",4681,
"_refreshPanel",6249)_BT(_M,"_freshPanel",3288,"_noteDelayFinishHandler",5606,"btnZhuwei",6523,"btnUpdatePower",3998)_B(_M,
"freshRedPoint",3811)_BT(_M,"btnHuigu",3504)end)_R("game/game_TM/modules_TM/worldChampion/WorldChampionGetMainPanel",function
(...)module(...,seeall("game.game_TM.modules_TM.worldChampion.WorldChampionPanelBase"),_PS)WorldChampionHeroItem=_RT
"worldChampion.compnent.WorldChampionHeroItem"PAGE_NUM=8 PAGE_HASNUM=8 function dispose(a)a.proxy=nil a:_removeNote()a:
_crlaerHero()super.dispose(a)_wcExitTMIfNonTMScene(a)end function ctor(a,b,c)super.ctor(a,b,c)a.proxy=a.WorldChampionProxy:ins()a.proxy:
checkDataAvialable(function(...)a:dataReady()end)end _B(_M,"dataReady",3653)function _addNote(a)regNotification(
"tm_note_worldChampion_delay_finish",a._noteDelayFinishHandler,a)regNotification("tm_worldChampion.refreshGetMainPanel",a.
_refreshPanel,a)regNotification("tm_note_worldchampion_frseh32pageinfo",a._freshHeroShow,a)g.network:regPushCallback(
"re.tmWorldChampion.challenge",function(b)a:outContest(b)end)end function _removeNote(a)removeNotification(
"tm_note_worldChampion_delay_finish",a)removeNotification("tm_worldChampion.refreshGetMainPanel",a)removeNotification(
"tm_note_worldchampion_frseh32pageinfo",a)g.network:removePushCallback("re.tmWorldChampion.challenge")end function
outContest(a,b)local c=g.mainData_TM.worldChampionData c:_posOf32ChangeHandler(b)if c:getMyPos()==-1 and c.csChangePosData
then local d=c.csChangePosData local e=string.format(lang("translate_2411"),d.atkName..g.util:getPlatformNameByID_2(d.
atkServerId))g.alertManager:showRichTextConfirmAlert(lang("friend_20"),e,nil,function()a.proxy:getPageInfo(a._cruPage)end)end
end function showFinished(a)a:_refreshPanel()end function initLayout(a)a.panel=g.baseJsonUI:new("UI_world_champion_main_tm")a
:addWidget(a.panel)a.Button_backward=a.panel:getUIByName("Button_backward")a.Button_forward=a.panel:getUIByName(
"Button_forward")a.Label_stateTime=a.panel:getUIByName("Label_stateTime")a.Label_stateTimeDes=a.panel:getUIByName(
"Label_stateTimeDes")for b=1,4 do a["Image_bg"..b]=a.panel:getUIByName("Image_bg"..b)end a._selectTb={}for c=1,8 do local d=a
.panel:getUIByName(string.format("Image_bg%d_%d",c,c))a["Image_select"..c]=d d:setVisible(false)a._selectTb[c]=d end a.
Label_fightCd=a.panel:getUIByName("Label_fightCd")a.Image_fightCd=a.panel:getUIByName("Image_fightCd")a:_bindRankSeatWidgets(
)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end function _addTimer(a)a:
_startSecTimer()end function _timerCallBack(a)a:_updateScheduleTimerLabels(a.Label_stateTimeDes,a.Label_stateTime)local b=g.
timeManager:getServerTime()-g.mainData_TM.worldChampionData:getFight32Time()a.fightCd=a.fightCd or g.databaseManager.
worldChampionConfigReader:getDbByKey("fight_cd")if b>a.fightCd then a.Image_fightCd:setVisible(false)else a.Image_fightCd:
setVisible(true)a.Label_fightCd:setText(a.fightCd-b)end end function _refreshPanel(a)if not a.panel then return end if a._curGrade==a.proxy:getCurGrade()
then return end a._curGrade=a.proxy:getCurGrade()a._selectIdex=a.proxy:getMainGetPos()or 1 a:_goTargetPage(a._selectIdex,true
)a.Label_rank_name:setText(a.proxy:getGradeDataByID(a._curGrade)["rank_name"])end function _goTargetPage(a,b,c)if a._cruPage
and a._cruPage==b and not c then return end if a._cruPage and a._selectTb and a._selectTb[a._cruPage]then a._selectTb[a._cruPage]:setVisible(false)end a._cruPage=b if a._selectTb and a._selectTb[a._cruPage]then a.
_selectTb[a._cruPage]:setVisible(true)end a:_freshBtnVisible()a.proxy:getPageInfo(a._cruPage,function()a:_freshHeroShow()end)end
_B(_M,"_freshBtnVisible",2894)function _freshHeroShow(a)local b=(a._cruPage-1)*PAGE_HASNUM+1 local c=a._cruPage*PAGE_HASNUM
local d=g.mainData_TM.worldChampionData:getHeroData()a:_crlaerHero()a._heroItemMap={}local e=0 for f=b,c do local h=a.
WorldChampionHeroItem:new()h:resetData(d[f])e=e+1 a.panel:getUIByName("Panel_order"..e):addChild(h)a._heroItemMap[f]=h end
end _B(_M,"_crlaerHero",5372,"_btnUpdatePower",2808)_BT(_M,"_noteDelayFinishHandler",1886)function createTabEvent(a)local b={
Button_close=function()_wcExitTMIfNonTMScene(a)a:close()end,Button_updateZhanli=function()a:_btnUpdatePower()end,Button_intro=function()g.
moduleManager.open(g.panelNameConst_TM.introductionPanel,138)end,Button_report=function()g.moduleManager.open(g.
panelNameConst_TM.worldChampionZhanjiPanel)end,Button_backward=function()a:_goTargetPage(a._cruPage+1)end,Button_forward=
function()a:_goTargetPage(a._cruPage-1)end,Button_rank=function()a:rankList()end,Button_rank_list=function()a:
moveRankListItem(true);a.panel_seat:setVisible(true)end,Button_rank_listup=function()a:moveRankListItem(false)end,
Button_reward=function()g.moduleManager.open(g.panelNameConst_TM.worldChampionPreRewardTMViewPanel)end,}for c=1,8 do local d=
c b["Image_bg"..c]=function()a:_goTargetPage(d)end end return b end function rankList(a)g.moduleManager.open(g.
panelNameConst_TM.ranklistPanel,{g.ranklistConst.TM_WORLD_CHAMPION,g.ranklistConst.WORLD_CHAMPION_TM})end function
createTabSound(a)local b=g.soundConst.SOUND_UI_NORMAL_CLICK local c={Button_close=g.soundConst.SOUND_UI_NORMAL_BACK,
Button_updateZhanli=b,Button_intro=b,Button_backward=g.soundConst.SOUND_CHANGE_PAGE_BTN,Button_forward=g.soundConst.
SOUND_CHANGE_PAGE_BTN,Button_report=g.soundConst.SOUND_BATTLE_RECORD,Button_rank_list=b,Button_rank_listup=b,Button_rank=b,
Button_reward=b,}for d=1,8 do c["Image_bg"..d]=b end return c end _BT(_M,"getName",500)end)_R(
"game/game_TM/modules_TM/worldChampion/WorldChampionHuiGuPanel",function(...)module(...,seeall(
"game.game_TM.modules_TM.worldChampion.WorldChampionFightBasePanel"),_PS)HUIGULINKMAP={WorldChampionConst.
CONTEST_TIME_STATE_GET1,WorldChampionConst.CONTEST_TIME_STATE_GET16}_BT(_M,"getName",501)_B(_M,"dispose",972,"ctor",4518)
function _addNote(a)regNotification("tm_worldChampion.refreshGetMainPanel",a._refreshPanel,a)super._addNote(a)end function
_removeNote(a)removeNotification("tm_worldChampion.refreshGetMainPanel",a)super._removeNote(a)end _B(_M,"showFinished",4682,
"_refreshPanel",5997,"_initPanel",4145,"getState",535,"freshRedPoint",1282,"btnHuigu",4717)function btnReturn(a)if a._index==a._minIndex then _wcExitTMIfNonTMScene(a)a:close()else a._index=a._index-1 a:freshHeroItem()a.Button_huigu:setVisible(a._index<a._maxIndex)end end end)_R(
"game/game_TM/modules_TM/worldChampion/WorldChampionPanelBase",function(...)module(...,_SU"BasePanel",_PS)WorldChampionProxy=
_RT"worldChampion.WorldChampionProxy"WorldChampionRankListItem=_RT"worldChampion.compnent.WorldChampionRankListItem"function
_bindRankSeatWidgets(a)a.Button_rank_listup=a.panel:getUIByName("Button_rank_listup")a.Button_rank_listup:setVisible(false)a.
Label_rank_name=a.panel:getUIByName("Label_rank_name")a.panel_seat=a.panel:getUIByName("Panel_seat")a.panel_return=a.panel:
getUIByName("Panel_return")a.panel_seat_init_pos_y=a.panel_seat:getPositionY()end function setMenuOutSideClose(a,b,c)if b
then if a._rootLayout then Logger.showTrace("这里重复添加了。。。。。。。");return end a._rootLayout=Layout:
create()a._rootLayout:setSize(g.config.designSize)a._rootLayout:setBackGroundColorType(LAYOUT_COLOR_SOLID)a._rootLayout:
setBackGroundColor(ccc3(0,0,0))a._rootLayout:setTouchEnabled(true)a._rootLayout:setBackGroundColorOpacity(0)g.util:
adapterNodePosition(a._rootLayout,false)a._rootLayout:addTouchEventListener(function(b,d)if d==2 then if c then c()end a:
clearMenuRootLayout()end end)a.panel_return:addChild(a._rootLayout,-1)else a:clearMenuRootLayout()end end _B(_M,
"clearMenuRootLayout",2234)function initRankListItem(a)a.rankListItem=a.WorldChampionRankListItem:new()a.panel_seat:addChild(
a.rankListItem)a:moveRankListItem(false)end function moveRankListItem(a,b)if a.isListItemMove then return end a.
isListItemMove=true a.Button_rank_listup:setVisible(b)local c=function()a.isListItemMove=false a.panel_seat:setVisible(b)end
local d=b and(a.panel_seat_init_pos_y-240)or a.panel_seat_init_pos_y if b then a:setMenuOutSideClose(true,function()a:
moveRankListItem(false)end)end g.uiEffectUtil:playMoveTo(a.panel_seat,1,10,ccp(a.panel_seat:getPositionX(),d),c)end _B(_M,
"_startSecTimer",3604)function _updateScheduleTimerLabels(a,b,c)local d,e=g.mainData_TM.worldChampionData:getTimerDesc()b:
setText(e.desc..":")c:setText(g.timeUtil:getTimeStringLongTime(d,true))end function dispose(a)if a._timerId then g.
timerManager:removeTimer(a._timerId)a._timerId=nil end if a.rankListItem then a.rankListItem:dispose()end super.dispose(a)_wcExitTMIfNonTMScene(a)end
end)_R("game/game_TM/modules_TM/worldChampion/WorldChampionPreRewardTMViewPanel",function(...)module(...,_SU"BasePanel",_PS)
WorldChampionPreRewardTMCell=_RT"worldChampion.compnent.WorldChampionPreRewardTMCell"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"function ctor(a,b,c)super.ctor(a)a:_initData()a:_initLayout()a:setOutSideClose(true)a:
setBlackBg()end _B(_M,"addNoter",2,"removeNoter",2)function _initData(a)a._data={}local b=g.databaseManager_TM.
worldChampionRewardReader:getAllIds()for c,d in pairs(b)do local e=g.databaseManager_TM.worldChampionRewardReader:getRowById(
d)a._data[c]=e end end function _initLayout(a)a.panel=g.baseJsonUI:new("UI_world_champion_reward_preview_tm")a:addWidget(a.
panel)a.panel:addEvent(a:_createEventTab())a.listView_title=a.panel:getUIByName("ListView_rewards")a._listViewAdapter=
ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listView_title,nil,168,0,1)a._listViewAdapter:regCellCreater(a.
cellCreater,a)a._listViewAdapter:resetData(a._data)end function cellCreater(a,b,c)local d=WorldChampionPreRewardTMCell:new()d
:setCellType("WorldChampionPreRewardTMCell")return d end _B(_M,"_createEventTab",533)function getName(a)return g.
panelNameConst_TM.worldChampionPreRewardTMViewPanel end _B(_M,"dispose",1025)end)_R(
"game/game_TM/modules_TM/worldChampion/WorldChampionPreViewFashionPanel",function(...)module(...,_SU"BasePanel",_PS)
WorldChampionProxy=_RT"worldChampion.WorldChampionProxy"TabButtonList=_RU"TabButtonList"function ctor(a,b,c)super.ctor(a)a:
_initLayout()end function _initLayout(a)a.panel=g.baseJsonUI:new("UI_world_champion_show_tm")a:addWidget(a.panel)a.panel:
addEvent(a:_createEventTab())a:initWidgetVariables(a.panel)a:initPanel()end _B(_M,"addNoter",2,"removeNoter",2)function
initPanel(a)a._isSelect=false a.Image_select:setVisible(a._isSelect)a:initTabBtns()end function initTabBtns(a)local b={}a.
buttonList={}a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,
0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20),ccc3(0x5c,0x33,0x20))local c={}c[a.Button_nan]=function()a:showSubPanel(1)end
c[a.Button_nv]=function()a:showSubPanel(2)end a.buttonList={a.Button_nan,a.Button_nv}a.tabButtons:setAllDefaultSound()a.
tabButtons:setBtnList(a.buttonList)a.tabButtons:setButtons(c)a.tabButtons:setDefaultSelect(a.Button_nan)a:showSubPanel(1)g.
util.addLabelStrokeHex(a.panel:getUIByName("Label_nan"),"9e5322",1)g.util.addLabelStrokeHex(a.panel:getUIByName("Label_nv"),
"9e5322",1)end function showSubPanel(a,b)if b==1 then a:showLihui(1857)a.Image_nan:setVisible(true)a.Image_nan1:setVisible(
true)a.Image_nv:setVisible(false)a.Image_nv1:setVisible(false)else a:showLihui(1858)a.Image_nan:setVisible(false)a.Image_nan1
:setVisible(false)a.Image_nv:setVisible(true)a.Image_nv1:setVisible(true)end end function showLihui(a,b)a.Panel_pos:
removeAllChildrenWithCleanup(true)if b then a._lihui_sprite=g.spineSpriteManager:getLihuiSprite(b)a._lihui_sprite:setScale(1)
a.Panel_pos:addChild(a._lihui_sprite)end end function _createEventTab(a)local b={}b["Image_bgSelect"]=function()a:selected()
end b["Button_close"]=function()a:close()end b["Button_in"]=function()a:close()end return b end function _createTabSound(a)
local b={}b["Image_bgSelect"]=g.soundConst.SOUND_SELECTED b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_BACK b[
"Button_close"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_in"]=g.soundConst.SOUND_UI_NORMAL_BACK return b end function
selected(a)a._isSelect=not a._isSelect a.Image_select:setVisible(a._isSelect)end function getName(a)return g.
panelNameConst_TM.worldChampionPreViewFashionPanel end function dispose(a)a:removeNoter()if a._isSelect then
EnWorldChampionProxy=require("game.game_TM.modules_TM.worldChampion.EnWorldChampionProxy"):ins()EnWorldChampionProxy:
savePopDate()end a._isSelect=nil super.dispose(a)_wcExitTMIfNonTMScene(a)end end)_R("game/game_TM/modules_TM/worldChampion/WorldChampionProxy",
function(...)module(...,_SC"BaseProxy_TM",_PS)CopyAccountDto=_RS"copy.CopyAccountDto"WorldChampionConst=require(
"game.game_TM.consts_TM.WorldChampionConst")FormationProxy=_RT"formation.FormationProxy"_B(_M,"ins",951)_BT(_M,
"essentialData",686)function ctor(a)super.ctor(a)a.isShowEnterPanel=false a.curGrade=nil end _BT(_M,"setCurGrade",2018)
function getCurGrade(a)return a.curGrade or 1 end _BT(_M,"getGradeReaderData",6103,"getMyRankId",674)_B(_M,"getGradeDataByID"
,1605)function getPageInfo(a,b,c)local d=function(b,d)a:onGetPageInfo(b,d,c)end g.network:sendMsg(g.netConst_TM.
CS_TM_WORLD_CHAMPION_GETPAGEINFO,d,{1,b})end function onGetPageInfo(a,b,c,d)g.mainData_TM.worldChampionData:setHeroData(b
)sendNotification("tm_note_worldchampion_frseh32pageinfo")end function challenge(a,b,c)if b:isMe()then return end if g.
mainData_TM.worldChampionData:getTimeState()~=WorldChampionConst.CONTEST_STATE_TIME2 then g.alertSuspend:showAlert(lang(
"translate_2402"))return end local d=function(d,e)a:onChallenge(d,b,c)end g.network:sendMsg(g.netConst_TM.
CS_TM_WORLD_CHAMPION_CHALLENGE,d,{1,b.pos,b.serverId,b.pid,b.npcId})end function onChallenge(a,b,c,d)if b.ret=="cd"then g.
alertSuspend:showAlert(lang("translate_2403"))return elseif b.ret=="lock"then g.alertSuspend:showAlert(lang("translate_2404")
)a:getPageInfo(math.ceil(c.pos/8))return elseif b.ret=="grade"then g.alertSuspend:showAlert(lang("translate_2902"))return
elseif b.ret=="noTicket"then g.alertSuspend:showAlert(lang("translate_4282"))return elseif b.ret=="ok"then local e=function()
if b.result==1 then if g.mainData_TM.worldChampionData:getMyPos()==-1 then g.alertSuspend:showAlert(lang("translate_2405"))
else g.alertSuspend:showAlert(lang("translate_2406"))end g.mainData_TM.worldChampionData:chllenge32Success(c.pos,b.
challenge_time)end a:getPageInfo(math.ceil(c.pos/8))if d then d()end end a:_gotoChanllenge(b,c,e)end end _BT(_M,
"_gotoChanllenge",7145,"_fightOver",7799)function getPromotionInfo(a,b)local c=function(c,d)g.mainData_TM.worldChampionData:
resetPromotionHeroData(c,a.curGrade)if b then b(c)end end g.network:sendMsg(g.netConst_TM.
CS_TM_WORLD_CHAMPION_GETPROMOTIONINFO,c,{1})end function get32Pos(a)local b=g.mainData_TM.worldChampionData:
getMyHeroDtoOfPromotion(1)if b then return math.ceil(b.pos/8)end return 1 end _BT(_M,"getMainGetPos",3330)function
updateFightInfo(a,b,c)if g.mainData_TM.worldChampionData:isPromotioning()then g.alertSuspend:showAlert(lang("translate_2399")
)return end local d=a:getUpdatePowerLeastTime()if d>=0 then g.alertSuspend:showAlert(lang("translate_2284"))return end if b
then if g.mainData_TM.worldChampionData:isEnterState(b,a.curGrade)then if b==WorldChampionConst.CONTEST_TIME_STATE_GET32 then
local e=g.mainData_TM.worldChampionData:getMyHeroDto()elseif b==WorldChampionConst.CONTEST_TIME_STATE_END then else local f=g
.mainData_TM.worldChampionData:getMyHeroDtoOfPromotion(a.curGrade)local h,i=f:isWinerByState(b)if not h and i==1 then g.
alertSuspend:showAlert(lang("translate_2400"))return end end else g.alertSuspend:showAlert(lang("translate_2400"))return end
end local j=function(a,b)if a.err=="cd"then local d=g.databaseManager_TM.worldChampionConfigReader:getDbByKey("no_update")g.
alertSuspend:showAlert(string.format(lang("translate_2401"),d))return elseif a.err=="wrong time"then g.alertSuspend:
showAlert(lang("translate_4320"))return end g.alertSuspend:showAlert(lang("translate_2285"),nil,1)g.mainData_TM.
worldChampionData:updataPowerSuccess(a)if c then c()end end g.network:sendMsg(g.netConst_TM.
CS_TM_WORLD_CHAMPION_UPDATEFIGHTINFO,j)end _BT(_M,"getUpdatePowerLeastTime",4365)function getAuditionRecord(a,b)local c=
function(a,c)g.mainData_TM.worldChampionData:setGet32RecordData(a)if b then b(a)end end g.network:sendMsg(g.netConst_TM.
CS_TM_WORLD_CHAMPION_GETAUDITIONRECORD,c)end function getTempleInfo(a,b)local c=function(a,c)if b then b(a)end end g.network:
sendMsg(g.netConst_TM.CS_TM_WORLD_CHAMPION_GETTEMPLEINFO,c)end function getBattleRecordByRecordId(a,b,c)local d=function(a,b)
if c then c(a)end end g.network:sendMsg(g.netConst_TM.CS_TM_WORLD_CHAMPION_GETBATTLERECORDBYRECORDID,d,{b})end _BT(_M,
"csCheckRecordByBrid",1504)function support(a,b,c,d)if a._csSupportTag then return end if not WorldChampionConst.
isSupportState(c)then g.alertSuspend:showAlert(lang("translate_2407"),nil,1)return end if g.mainData_TM.worldChampionData:
isHasSupportByStatePos(c,b.pos,a.curGrade)then g.alertSuspend:showAlert(lang("translate_2408"),nil,1)return end if not g.
mainData_TM.worldChampionData:isCanSupport(c)then g.alertSuspend:showAlert(lang("translate_2409"),nil,1)return end a.
_csSupportTag=true local e=function(e,f)a._csSupportTag=false if e=="ok"then g.alertSuspend:showAlert(lang("translate_2410"),
nil,1)g.mainData_TM.worldChampionData:supportSuccess(c,b.pos,a.curGrade)sendNotification(
"tm_worldChampion.note_contest_support_success")if d then d(e)end end end g.network:sendMsg(g.netConst_TM.
CS_TM_WORLD_CHAMPION_SUPPORT,e,{1,b.pos})end function openBattleFormation(a,b)if b.isNpc then return end if b:isMe()then g.
linkTargetManager_TM:link(g.linkTargetTypeConst_TM.TARGET_TYPE_FORMATION)else FormationProxy:ins():
sendGetOtherPositionInfoByMethod(g.netConst_TM.CS_TM_WORLD_CHAMPION_GETBATTLEDATAOFUSER,{b.serverId,b.pid})end end function
openPromotionReportPanel(a,b,c)local d=9-b a:csCheckPromotionReport(d,c,function(a)local b={name=a.def.name,serverId=a.def.
server_id,pid=a.def.pid,power=a.def.fight_force,utid=a.def.utid,dressId=a.def.dress_id}local c={name=a.atk.name,serverId=a.
atk.server_id,pid=a.atk.pid,power=a.atk.fight_force,utid=a.atk.utid,dressId=a.atk.dress_id}local d={}for e,f in pairs(a.
reports)do local h={atk=c,def=b,result={isWin=(f.res==1),recordId=f.replyId}}table.insert(d,h)end g.moduleManager.open(g.
panelNameConst_TM.contestReportPanel,{reports=d,atk=c,def=b})end)end function csCheckPromotionReport(a,b,c,d)local e=function
(a,b)if next(a.report)then if d then d(a.report)end else if a.noFight then g.alertSuspend:showAlert(lang("translate_1991"))
return else g.alertSuspend:showAlert(lang("solo_zyl_31"))return end end end g.network:sendMsg(g.netConst_TM.
CS_TM_WORLD_CHAMPION_GETPROMOTIONREPORT,e,{1,b,c})end function getHerosOf32ByGroup(a,b)local c=(b-1)*8+1 local d=b*8 local e=
g.mainData_TM.worldChampionData:getPromotionHeroData(1)local f={}for h=c,d do table.insert(f,e[h])end return f end function
getHerosOf4(a)local b=g.mainData_TM.worldChampionData:getPromotionHeroData(1)local c={}for d,e in pairs(b)do if e:
isWinerByState(WorldChampionConst.CONTEST_TIME_STATE_GET4)then c[math.ceil(e.pos/8)]=e end end return c end function
getHerosOf8(a)local b=g.mainData_TM.worldChampionData:getPromotionHeroData(1)local c={}for d,e in pairs(b)do if e:
isWinerByState(WorldChampionConst.CONTEST_TIME_STATE_GET8)then c[math.ceil(e.pos/8)]=e end end return c end _BT(_M,
"isHasSupportRedPoint",5801)function doPraise(a,b,c,d)local e=g.mainData_TM.worldChampionData:getPraiseNumber()local f=g.
mainData_TM.worldChampionData:getPraiseMaxNumber()if e>=f then g.alertSuspend:showAlert(lang("vip_raffle_buy_null"))return
end local h=function(a)if a=="ok"then g.mainData_TM.worldChampionData:setPraiseNumber(b,c)local e=g.databaseManager_TM.
worldChampionConfigReader:getDbByKey("favour_reward")g.rewardManager_TM:addRewardsByFixTb(e,false)AudioEngine.playEffectByID(
g.soundConst.SOUND_MISSION_GAIN)g.rewardListInfoManager_TM:showInfo(e)if d then d()end end end g.network:sendMsg(g.
netConst_TM.CS_TM_WORLD_CHAMPION_DOPRAISE,h,{b,c})end function userAttack(a,b,c,d)local e=function(b,c)a:onTestAtk(b,c,d)end
g.network:sendMsg(g.netConst_TM.CS_TM_WORLD_CHAMPION_USERATTACK,e,{b,c})end _BT(_M,"onTestAtk",7334)end)_R(
"game/game_TM/modules_TM/worldChampion/WorldChampionZhanjiPanel",function(...)module(...,_SM
"worldChampion.WorldChampionZhanjiPanel",_PS)super=super.super WorldChampionZhanjiCell=_RT
"worldChampion.compnent.WorldChampionZhanjiCell"WorldChampionProxy=_RT"worldChampion.WorldChampionProxy"_BT(_M,"getName",502
)_B(_M,"ctor",3175)function _initLayout(a)a.panel=g.baseJsonUI:new("UI_world_champion_zhanJi_tm")a:addWidget(a.panel)a.
ListView_zhanji=a.panel:getUIByName("ListView_zhanji")a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:
regUI(a.ListView_zhanji,WorldChampionZhanjiCell,90,5,1,842,10)end _BT(_M,"_initPanel",2850)end)_R(
"game/game_TM/modules_TM/worldChampion/WorldChampionZhuWeiPanel",function(...)module(...,_SM
"worldChampion.WorldChampionZhuWeiPanel",_PS)super=super.super WorldChampionZhuweiCell=_RT
"worldChampion.compnent.WorldChampionZhuweiCell"WorldChampionMySupportCell=_RT
"worldChampion.compnent.WorldChampionMySupportCell"WorldChampionProxy=_RT"worldChampion.WorldChampionProxy"_B(_M,"ctor",4571)
function _initLayout(a)a.panel=g.baseJsonUI:new("UI_world_champion_promotion_Zhuwei_tm")a:addWidget(a.panel)a.panel:addEvent(
a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())a.Button_zhuwei=a.panel:getUIByName("Button_zhuwei")a.
Button_myzhuwei=a.panel:getUIByName("Button_myzhuwei")a.Image_zhuwei=a.panel:getUIByName("Image_zhuwei")a.Image_myzhuwei=a.
panel:getUIByName("Image_myzhuwei")a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,
0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local b={}b[a.
Button_zhuwei]=function()a:_btnZhuwei()end b[a.Button_myzhuwei]=function()a:_btnMyZhuwei()end a.tabButtons:setButtons(b)a.
_selectIdex=1 a.tabButtons:setDefaultSelect(a.Button_zhuwei)a.ListView_zhuwei=a.panel:getUIByName("ListView_zhuwei")a.
_listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.ListView_zhuwei,nil,122,5,1,466,10)a.
_listViewAdapter:regCellCreater(a._cellCreater,a)a.Image_myzhuwei:setVisible(false)end _B(_M,"_cellCreater",7241)_BT(_M,
"_btnZhuwei",5590,"_btnMyZhuwei",7201)function _creatEventTb(a)local b={}b["Button_yulan"]=function()g.moduleManager.open(g.
panelNameConst_TM.worldChampionZhuWeiPreRewardPanel)end return b end function _creatEventSoundTb(a)local b={}b["Button_yulan"
]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end _BT(_M,"getName",503)end)_R(
"game/game_TM/modules_TM/worldChampion/WorldChampionZhuWeiPreRewardPanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"WorldChampionProxy=_RT"worldChampion.WorldChampionProxy"
RewardCell=_RT"worldChampion.compnent.RewardCell"function getName(a)return g.panelNameConst_TM.
worldChampionZhuWeiPreRewardPanel end _B(_M,"_addNoter",2,"_removeNoter",2)function ctor(a,b,c)super.ctor(a)a.proxy=
WorldChampionProxy:ins()a:dataReady()end _B(_M,"dataReady",2356,"loadRes",2,"removeRes",2)function _initLayout(a)a.panel=g.
baseJsonUI:new("UI_world_champion_zhuweiyulan_tm")a:initWidgetVariables(a.panel)a:addWidget(a.panel)a.panel:addEvent(a:
createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:setOutSideClose(true)a:initPanel()end _B(_M,
"createTabEvent",533,"createTabSound",533,"initPanel",153)function initListView(a)a._listViewAdapter=
ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.ListView_show,nil,100,8,1)a._listViewAdapter:regCellCreater(a.
cellCreater,a)a:refreshListView()end _B(_M,"cellCreater",4087)function refreshListView(a)local b=g.databaseManager_TM.
worldChampionConfigReader:getDbByKey("cheer_reward")a._listViewAdapter:resetData(b)end _B(_M,"dispose",4046)end)_R(
"game/game_TM/modules_TM/worldChampion/compnent/RewardCell",function(...)module(...,_SM"activity.actVip.ActivityVipItem",_PS
)_B(_M,"ctor",223)function createIcon(a,b)if a._icon==nil then if b[1]==26 then a._icon=g.priceIconFactory:createIconByTable(
b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)else a._icon=g.priceIconFactory_TM:
createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)end a:addChild(a._icon)a._icon:
setPosition(ccp(0,11))if a._icon.setNumFontSize then a._icon:setNumFontSize(14)end else a._icon:removeFromParentAndCleanup(
true)a._icon=nil a:createIcon(b)end end end)_R("game/game_TM/modules_TM/worldChampion/compnent/WorldChampionEndHeroItem",
function(...)module(...,_SM"worldChampion.compnent.WorldChampionEndHeroItem",_PS)super=super.super function _initLayout(a)a.
panel=g.baseJsonUI:new("UI_world_champion_end_cell_tm")a:addChild(a.panel)a.Label_name=a.panel:getUIByName("Label_name")a.
Panel_zhanli=a.panel:getUIByName("Panel_zhanli")a.Panel_hero=a.panel:getUIByName("Panel_hero")a.Label_empty=a.panel:
getUIByName("Label_empty")a.Image_channel=a.panel:getUIByName("Image_channel")a.Label_power=g.baseNumberImage:new(g.
numberImageConst.BATTLE_TYPE,0)a.Panel_zhanli:addChild(a.Label_power)end end)_R(
"game/game_TM/modules_TM/worldChampion/compnent/WorldChampionGet32Item",function(...)module(...,_SM
"worldChampion.compnent.WorldChampionGet32Item",_PS)super=super.super WorldChampionHeroHeadItem=_RT
"worldChampion.compnent.WorldChampionHeroHeadItem"WorldChampionProxy=_RT"worldChampion.WorldChampionProxy"WorldChampionConst=
require("game.game_TM.consts_TM.WorldChampionConst")LINE_IMAGE_LIGHT_URL={{path=
"jsonUI/publicSource/line/public_line_legend_light1.png",direction={}},{path=
"jsonUI/publicSource/line/public_line_legend_light1.png",direction={2}},{path=
"jsonUI/publicSource/line/public_line_legend_light1.png",direction={}},{path=
"jsonUI/publicSource/line/public_line_legend_light1.png",direction={2}},{path=
"jsonUI/publicSource/line/public_line_legend_light1.png",direction={1}},{path=
"jsonUI/publicSource/line/public_line_legend_light1.png",direction={2,1}},{path=
"jsonUI/publicSource/line/public_line_legend_light1.png",direction={1}},{path=
"jsonUI/publicSource/line/public_line_legend_light1.png",direction={2,1}},{path=
"jsonUI/publicSource/line/public_line_legend_light2.png",direction={}},{path=
"jsonUI/publicSource/line/public_line_legend_light2.png",direction={2}},{path=
"jsonUI/publicSource/line/public_line_legend_light2.png",direction={1}},{path=
"jsonUI/publicSource/line/public_line_legend_light2.png",direction={2,1}},{path=
"jsonUI/publicSource/line/public_line_legend_light3.png",direction={}},{path=
"jsonUI/publicSource/line/public_line_legend_light3.png",direction={}},}LINE_IMAGE_GRAY_URL={{path=
"jsonUI/publicSource/line/public_line_legend_hui1.png",direction={}},{path=
"jsonUI/publicSource/line/public_line_legend_hui1.png",direction={2}},{path=
"jsonUI/publicSource/line/public_line_legend_hui1.png",direction={}},{path=
"jsonUI/publicSource/line/public_line_legend_hui1.png",direction={2}},{path=
"jsonUI/publicSource/line/public_line_legend_hui1.png",direction={1}},{path=
"jsonUI/publicSource/line/public_line_legend_hui1.png",direction={2,1}},{path=
"jsonUI/publicSource/line/public_line_legend_hui1.png",direction={1}},{path=
"jsonUI/publicSource/line/public_line_legend_hui1.png",direction={2,1}},{path=
"jsonUI/publicSource/line/public_line_legend_hui2.png",direction={}},{path=
"jsonUI/publicSource/line/public_line_legend_hui2.png",direction={2}},{path=
"jsonUI/publicSource/line/public_line_legend_hui2.png",direction={1}},{path=
"jsonUI/publicSource/line/public_line_legend_hui2.png",direction={2,1}},{path=
"jsonUI/publicSource/line/public_line_legend_hui3.png",direction={}},{path=
"jsonUI/publicSource/line/public_line_legend_hui3.png",direction={}},}_B(_M,"ctor",2400)function _initLayout(a)a.panel=g.
baseJsonUI:new("UI_world_champion_promotion32qiang_cell_tm")a:addChild(a.panel)a.panel:addEvent(a:_creatEventTb())a.panel:
addTouchBeginSoundMap(a:_creatEventSoundTb())a._heroNodes={}for b=1,11 do local c=a.panel:getUIByName("Image_photo_frame"..b)
table.insert(a._heroNodes,c)end end _B(_M,"freshItem",7330)function _getHeroDataByPos(a,b)local c=1 local d=1 local e=
WorldChampionConst.CONTEST_TIME_STATE_GET32_1 if b<=8 then return a._heroList[b]elseif b==9 then d=4 e=WorldChampionConst.
CONTEST_TIME_STATE_GET16 elseif b==10 then c=5 d=8 e=WorldChampionConst.CONTEST_TIME_STATE_GET16 elseif b==11 then d=8 e=
WorldChampionConst.CONTEST_TIME_STATE_GET8 end for f=c,d do local g=a._heroList[f]if g and g:isWinerByState(e)then return g,e
end end end function _freshLine(a)for b=1,14 do local c=a.panel:getUIByName("Image_line"..b)a:_setLine(c,LINE_IMAGE_GRAY_URL[
b])end local d={WorldChampionConst.CONTEST_TIME_STATE_GET32_1,WorldChampionConst.CONTEST_TIME_STATE_GET16,WorldChampionConst.
CONTEST_TIME_STATE_GET8}local e=0 local f=8 local g=function(b,c,d,e)for f=b,c do local g=a._heroList[f]if not g.isEmpty then
local h=g:isEnterState(e)if h then local i=a.panel:getUIByName("Image_line"..d)local j,k=g:isWinerByState(e)if j then a:
_setLine(i,LINE_IMAGE_LIGHT_URL[d])return end end end end end for h,i in pairs(d)do for j=1,f do e=e+1 local k=(j-1)*(8/f)+1
local l=j*(8/f)g(k,l,e,i)end f=f/2 end end function _btnZhankuang(a,b)local c=0 local d=WorldChampionConst.
CONTEST_TIME_STATE_GET32_1 if b<=4 then d=WorldChampionConst.CONTEST_TIME_STATE_GET32_1 c=(a._group-1)*4+(b-1)elseif b<=6
then d=WorldChampionConst.CONTEST_TIME_STATE_GET16 c=(a._group-1)*2+(b-4-1)elseif b==7 then d=WorldChampionConst.
CONTEST_TIME_STATE_GET8 c=(a._group-1)*1+(b-6-1)end a._proxy:openPromotionReportPanel(d,c)end end)_R(
"game/game_TM/modules_TM/worldChampion/compnent/WorldChampionGet8Item",function(...)module(...,_SU"BaseUI",_PS)
WorldChampionHeroHeadItem=_RT"worldChampion.compnent.WorldChampionHeroHeadItem"WorldChampionProxy=_RT
"worldChampion.WorldChampionProxy"WorldChampionConst=require("game.game_TM.consts_TM.WorldChampionConst")LINE_IMAGE_LIGHT_URL
={{path="jsonUI/publicSource/line/public_line_legend_light1.png",direction={}},{path=
"jsonUI/publicSource/line/public_line_legend_light1.png",direction={2}},{path=
"jsonUI/publicSource/line/public_line_legend_light1.png",direction={}},{path=
"jsonUI/publicSource/line/public_line_legend_light1.png",direction={2}},{path=
"jsonUI/publicSource/line/public_line_legend_light1.png",direction={1}},{path=
"jsonUI/publicSource/line/public_line_legend_light1.png",direction={2,1}},{path=
"jsonUI/publicSource/line/public_line_legend_light1.png",direction={1}},{path=
"jsonUI/publicSource/line/public_line_legend_light1.png",direction={2,1}},{path=
"jsonUI/publicSource/line/public_line_legend_light2.png",direction={}},{path=
"jsonUI/publicSource/line/public_line_legend_light2.png",direction={2}},{path=
"jsonUI/publicSource/line/public_line_legend_light2.png",direction={1}},{path=
"jsonUI/publicSource/line/public_line_legend_light2.png",direction={2,1}},{path=
"jsonUI/publicSource/line/public_line_legend_light3.png",direction={}},{path=
"jsonUI/publicSource/line/public_line_legend_light3.png",direction={}},}LINE_IMAGE_GRAY_URL={{path=
"jsonUI/publicSource/line/public_line_legend_hui1.png",direction={}},{path=
"jsonUI/publicSource/line/public_line_legend_hui1.png",direction={2}},{path=
"jsonUI/publicSource/line/public_line_legend_hui1.png",direction={}},{path=
"jsonUI/publicSource/line/public_line_legend_hui1.png",direction={2}},{path=
"jsonUI/publicSource/line/public_line_legend_hui1.png",direction={1}},{path=
"jsonUI/publicSource/line/public_line_legend_hui1.png",direction={2,1}},{path=
"jsonUI/publicSource/line/public_line_legend_hui1.png",direction={1}},{path=
"jsonUI/publicSource/line/public_line_legend_hui1.png",direction={2,1}},{path=
"jsonUI/publicSource/line/public_line_legend_hui2.png",direction={}},{path=
"jsonUI/publicSource/line/public_line_legend_hui2.png",direction={2}},{path=
"jsonUI/publicSource/line/public_line_legend_hui2.png",direction={1}},{path=
"jsonUI/publicSource/line/public_line_legend_hui2.png",direction={2,1}},{path=
"jsonUI/publicSource/line/public_line_legend_hui3.png",direction={}},{path=
"jsonUI/publicSource/line/public_line_legend_hui3.png",direction={}},}_B(_M,"createInstance",239,"ctor",2400)function
_initLayout(a)a.panel=g.baseJsonUI:new("UI_world_champion_promotion8qiang_cell_tm")a:addChild(a.panel)a.panel:addEvent(a:
_creatEventTb())a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())a._heroNodes={}for b=1,11 do local c=a.panel:
getUIByName("Image_photo_frame"..b)table.insert(a._heroNodes,c)end end _BT(_M,"setPlayerTitle",8074)function freshItem(a,b)a.
_group=b a._heroList=a._proxy:getHerosOf8()a._heroHeadMap=a._heroHeadMap or{}a._heroDtoMap={}local c=11 for d=1,c do local e=
a._heroHeadMap[d]if not e then e=WorldChampionHeroHeadItem:new()a._heroNodes[d]:addChild(e)a._heroHeadMap[d]=e end local f=a:
_getHeroDataByPos(d)a._heroDtoMap[d]=f e:setData(f,d,"fightItemTag8")end a:_freshLine()end function _getHeroDataByPos(a,b)
local c=1 local d=1 local e=WorldChampionConst.CONTEST_TIME_STATE_GET4 if b<=8 then return a._heroList[b],e elseif b==9 then
d=4 e=WorldChampionConst.CONTEST_TIME_STATE_GET2 elseif b==10 then c=5 d=8 e=WorldChampionConst.CONTEST_TIME_STATE_GET2
elseif b==11 then d=8 e=WorldChampionConst.CONTEST_TIME_STATE_GET1 end for f=c,d do local g=a._heroList[f]if g and g:
isWinerByState(e)then return g,e end end end _B(_M,"_clearHero",2937)function _freshLine(a)for b=1,14 do local c=a.panel:
getUIByName("Image_line"..b)a:_setLine(c,LINE_IMAGE_GRAY_URL[b])end local d={WorldChampionConst.CONTEST_TIME_STATE_GET4,
WorldChampionConst.CONTEST_TIME_STATE_GET2,WorldChampionConst.CONTEST_TIME_STATE_GET1}local e=0 local f=8 local g=function(b,
c,d,e)for f=b,c do local g=a._heroList[f]if g and not g.isEmpty then local h=g:isEnterState(e)if h then local i=a.panel:
getUIByName("Image_line"..d)local j,k=g:isWinerByState(e)if j then a:_setLine(i,LINE_IMAGE_LIGHT_URL[d])return end end end
end end for h,i in pairs(d)do for j=1,f do e=e+1 local k=(j-1)*(8/f)+1 local l=j*(8/f)g(k,l,e,i)end f=f/2 end end _B(_M,
"_setLine",5774)function _btnZhankuang(a,b)local c=0 local d=WorldChampionConst.CONTEST_TIME_STATE_GET4 if b<=4 then d=
WorldChampionConst.CONTEST_TIME_STATE_GET4 c=(b-1)elseif b<=6 then d=WorldChampionConst.CONTEST_TIME_STATE_GET2 c=(b-4-1)
elseif b==7 then d=WorldChampionConst.CONTEST_TIME_STATE_GET1 c=(b-6-1)end a._proxy:openPromotionReportPanel(d,c)end _B(_M,
"_creatEventTb",3944,"_creatEventSoundTb",2855)end)_R(
"game/game_TM/modules_TM/worldChampion/compnent/WorldChampionHeroHeadItem",function(...)module(...,_SM
"worldChampion.compnent.WorldChampionHeroHeadItem",_PS)super=super.super WorldChampionProxy=_RT
"worldChampion.WorldChampionProxy"WorldChampionConst=require("game.game_TM.consts_TM.WorldChampionConst")BaseHeroIcon=
require("game.game_TM.struct_TM.heroIcon.BaseHeroIcon")_BT(_M,"_addNote",1718,"_removeNote",1097)_B(_M,"ctor",3053)function
_initLayout(a)a.panel=g.baseJsonUI:new("UI_world_champion_promotionheadFrame_cell_tm")a:addChild(a.panel)a.panel:addEvent(a:
_creatEventTb())a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())a.Panel_hero=a.panel:getUIByName("Image_headIcon")a.
_heroIcon=BaseHeroIcon:new()a.Panel_hero:addChild(a._heroIcon)a._heroIcon:setPosition(ccp(-40,-40))a.Image_me=a.panel:
getUIByName("Image_me")a.Image_isWin=a.panel:getUIByName("Image_isWin")a.Panel_ZDL=a.panel:getUIByName("Panel_ZDL")a.
Label_name=a.panel:getUIByName("Label_name")a.Image_channel=a.panel:getUIByName("Image_channel")a.Label_power=g.
baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)a.Panel_ZDL:addChild(a.Label_power)end function _getHeadPicByHtid(a,b,c,
d)local e=g.databaseManager_TM.heroReader:getRowById(b)if d then local f=g.databaseManager_TM.fashionReader:getRowById(d)
return f["head_pic"][e.sex]elseif c and c>0 then local h=g.databaseManager.heroDressReader:getRowById(c)return h["head_pic"]
else local i=math.floor(b/1000)if i==0 then return e["head_pic"]elseif i==1 then return e["awake_head_pic"]elseif i==2 then
return e["head_pic"]end end end function setData(a,b,c,d)a._heroDto=b if not a._heroDto or a._heroDto.isEmpty then a.panel:
setVisible(false)return end a.panel:setVisible(true)local e,f,h=g.util:getPlatformNameByID_2(a._heroDto.serverId)a.
Image_channel:loadTexture(f)a.Label_name:setText(a._heroDto.name..h)a.Label_name:setColor(ccc3(g.qualityColourConst.
getColourByQualityId(a._heroDto.record.init_quality)))a.Label_power:setText(a._heroDto.power)a.Image_me:setVisible(a._heroDto
:isMe())a._heroIcon:setHtid(a._heroDto.utid,80,a:_getHeadPicByHtid(a._heroDto.utid,nil,a._heroDto.dressId))a.Image_isWin:
setVisible(false)local i=function(b)local c,d=a._heroDto:isWinerByState(b)if c then a.Image_isWin:setVisible(true)g.util:
shader(a,0,true)else a.Image_isWin:setVisible(false)g.util:shader(a,d,true)end end if d=="fightItemTag64"then if c<9 then i(
WorldChampionConst.CONTEST_TIME_STATE_GET32_1)elseif c<11 then i(WorldChampionConst.CONTEST_TIME_STATE_GET8)end elseif d==
"fightItemTag8"then if c<9 then i(WorldChampionConst.CONTEST_TIME_STATE_GET4)elseif c<11 then i(WorldChampionConst.
CONTEST_TIME_STATE_GET2)end end end end)_R("game/game_TM/modules_TM/worldChampion/compnent/WorldChampionHeroItem",function(
...)module(...,_SM"worldChampion.compnent.WorldChampionHeroItem",_PS)_M=getfenv(1)WorldChampionProxy=_RT
"worldChampion.WorldChampionProxy"function _initLayout(a)a.panel=g.baseJsonUI:new("UI_world_champion_mainItem_tm")a:addChild(
a.panel)a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())a.Panel_hero=a.panel:
getUIByName("Panel_hero")a.Label_name=a.panel:getUIByName("Label_name")a.Panel_zhanli=a.panel:getUIByName("Panel_zhanli")a.
Button_check=a.panel:getUIByName("Button_check")a.Image_myself=a.panel:getUIByName("Image_myself")a.Image_channel=a.panel:
getUIByName("Image_channel")a.Label_power=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)a.Panel_zhanli:addChild(a.
Label_power)end end)_R("game/game_TM/modules_TM/worldChampion/compnent/WorldChampionMySupportCell",function(...)module(...,
_SM"worldChampion.compnent.WorldChampionMySupportCell",_PS)super=super.super WorldChampionConst=require(
"game.game_TM.consts_TM.WorldChampionConst")function _initLayout(a)a.panel=g.baseJsonUI:new(
"UI_world_championpromotion_myZhuWei_tm")a:addChild(a.panel)a.Label_game_name=a.panel:getUIByName("Label_game_name")a.
Label_rival_name=a.panel:getUIByName("Label_rival_name")a.Image_state=a.panel:getUIByName("Image_state")a.Image_zhichi=a.
panel:getUIByName("Image_zhichi")end _B(_M,"setData",7769)end)_R(
"game/game_TM/modules_TM/worldChampion/compnent/WorldChampionPreRewardTMCell",function(...)module(...,_SU"BaseListViewCell",
_PS)RewardCell=_RT"worldChampion.compnent.RewardCell"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"function
ctor(a,b,c)super.ctor(a)end function setData(a,b,c)super.setData(a,b,c)a.data=b a:initLayout()end function initLayout(a)a.
panel=g.baseJsonUI:new("UI_world_champion_reward_preview_cell_tm")a:addChild(a.panel)a:setSize(a.panel:getSize())a:
initWidgetVariables(a.panel)a.panel:addEvent(a:createEventTable())a.Label_rank:setText(a.data.title)a._listViewAdapter=
ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.ListView_rewards,nil,100,10,1)a._listViewAdapter:regCellCreater(
cellCreater,a)a._listViewAdapter:resetData(a.data.rank_reward_review)end _B(_M,"cellCreater",4087,"createTabSound",533,
"createEventTable",533,"dispose",224)end)_R("game/game_TM/modules_TM/worldChampion/compnent/WorldChampionRankListItem",
function(...)module(...,_SM"worldChampion.compnent.WorldChampionRankListItem",_PS)super=super.super function _initLayout(a)a.
panel=g.baseJsonUI:new("UI_world_champion_rank_list_tm")a:addChild(a.panel)print("======WorldChampionRankListItem===0",a.
_proxy:getCurGrade())a.showLVA=ListViewWithBaseCellAdapter:new()a.showLV=a.panel:getUIByName("ListView_ranklist")a.showLVA:
regUI(a.showLV,WorldChampionRankListItemCell,50,5,1,380)a.showLVA:resetData(a._proxy:getGradeReaderData())a.showLVA:
selectedIndex(a._proxy:getCurGrade())end end)_R("game/game_TM/modules_TM/worldChampion/compnent/WorldChampionZhanjiCell",
function(...)module(...,_SM"worldChampion.compnent.WorldChampionZhanjiCell",_PS)super=super.super WorldChampionProxy=_RT
"worldChampion.WorldChampionProxy"_B(_M,"ctor",2400)function _initLayout(a)a.panel=g.baseJsonUI:new(
"UI_world_champion_zhanJi_cell_tm")a:addChild(a.panel)a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:
_creatEventSoundTb())a.Label_battleName=a.panel:getUIByName("Label_battleName")a.Label_rival_name=a.panel:getUIByName(
"Label_rival_name")a.Image_state=a.panel:getUIByName("Image_state")end end)_R(
"game/game_TM/modules_TM/worldChampion/compnent/WorldChampionZhuweiCell",function(...)module(...,_SM
"worldChampion.compnent.WorldChampionZhuweiCell",_PS)super=super.super BaseHeroIcon=require(
"game.game_TM.struct_TM.heroIcon.BaseHeroIcon")function _initLayout(a)a.panel=g.baseJsonUI:new(
"UI_world_champion_promotion_Zhuwei_cell_tm")a:addChild(a.panel)a.panel:addEvent(a:_creatEventTb())a.panel:
addTouchBeginSoundMap(a:_creatEventSoundTb())a.Image_ranking=a.panel:getUIByName("Image_ranking")a.Label_ranking=a.panel:
getUIByName("Label_ranking")a.Label_ranking:setVisible(false)a.Label_rank_number=a.panel:getUIByName("Label_rank_number")a.
Image_lvBg=a.panel:getUIByName("Image_lvBg")a.Label_name=a.panel:getUIByName("Label_name")a.Image_group=a.panel:getUIByName(
"Image_group")a.Image_channel=a.panel:getUIByName("Image_channel")a._heroIcon=BaseHeroIcon:new()a.Image_group:addChild(a.
_heroIcon)a._heroIcon:setPosition(ccp(-40,-40))a.Panel_fightnum=a.panel:getUIByName("Panel_fightnum")a.Label_power=g.
baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)a.Panel_fightnum:addChild(a.Label_power)end _BT(_M,"_getHeadPicByHtid",
7180)end)
