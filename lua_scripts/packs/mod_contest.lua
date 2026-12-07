local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/contest/ContestEndPanel",function(...) module(...,_SU"BasePanel",_PS)
ContestEndHeroItem=_RM"contest.compnent.ContestEndHeroItem"
ContestProxy=_RM"contest.ContestProxy"
function getName(a)return g.panelNameConst.contestEndPanel end
function dispose(a)
if a._trrigeTimer then
g.timerManager:removeTimer(a._trrigeTimer)
a._trrigeTimer=nil
end
a:_removeNote()
super.dispose(a)
end
function _addNote(a)
regNotification(g.noteConst.NOTE_CONTEST_DELAY_FINISH,a._noteDelayFinishHandler,a)
end
function _removeNote(a)removeNotification(g.noteConst.NOTE_CONTEST_DELAY_FINISH,a)end
_B(_M,"ctor",2393)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_Contest_end")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_time=a.panel:getUIByName("Label_time")
a.Label_timeDes=a.panel:getUIByName("Label_timeDes")
a.Panel_champion=a.panel:getUIByName("Panel_champion")
end
function showFinished(a)
a._proxy:csRank(function()
a:_addTrigerTimer()
a:_setHeroShow()
a:_addNote()
a:panelReady()
end)
end
function _setHeroShow(a)
if not a._heroItem then
local b=ContestEndHeroItem:new()
a.Panel_champion:addChild(b)
a._heroItem=b
end
local c=g.mainData.contestData:getHeroRankDatas()or{}
a._heroItem:setData(c[1])
end
_B(_M,"_addTrigerTimer",4551,"_timerCallBack",4864)
function _noteDelayFinishHandler(a)
a:close()
g.moduleManager.close(g.panelNameConst.contestHuiGuPanel)
g.moduleManager.open(g.panelNameConst.contestGetMainPanel)
end
function _creatEventTb(a)
local b={}
b.Button_close=function()a._proxy:csExit(function()a:close()end)end
b.Button_huigu=function()g.moduleManager.open(g.panelNameConst.contestHuiGuPanel,{index=1,maxIndex=2,minIndex=1})end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_close=g.soundConst.SOUND_UI_NORMAL_BACK
b.Button_huigu=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/contest/ContestFightBasePanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
ContestGet32Item=_RM"contest.compnent.ContestGet32Item"
ContestGet4Item=_RM"contest.compnent.ContestGet4Item"
ContestProxy=_RM"contest.ContestProxy"
ContestConst=_RC"ContestConst"
function _getItemByTimeState(a,b)
if not a._itemMap then
a._itemMap={
[ContestConst.CONTEST_TIME_STATE_GET16]={class=ContestGet32Item,groupNum=4},
[ContestConst.CONTEST_TIME_STATE_GET8]={class=ContestGet32Item,groupNum=4},
[ContestConst.CONTEST_TIME_STATE_GET4]={class=ContestGet32Item,groupNum=4},
[ContestConst.CONTEST_TIME_STATE_GET2]={class=ContestGet4Item,groupNum=0},
[ContestConst.CONTEST_TIME_STATE_GET1]={class=ContestGet4Item,groupNum=0},
[ContestConst.CONTEST_TIME_STATE_END]={class=ContestGet4Item,groupNum=0},
}
end
return a._itemMap[b]
end
function getName(a)return g.panelNameConst.contestFightBasePanel end
function dispose(a)
if a._trrigeTimer then
g.timerManager:removeTimer(a._trrigeTimer)
a._trrigeTimer=nil
end
if a._fightItems then
for b,c in pairs(a._fightItems)do
c:dispose()
end
end
a._fightItems=nil
super.dispose(a)
end
function ctor(a,b)super.ctor(a,b)a._proxy=ContestProxy:ins()end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_Contest_promotion32qiang")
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
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.Button_group1]=function()a:_onTabCallback(1)end
b[a.Button_group2]=function()a:_onTabCallback(2)end
b[a.Button_group3]=function()a:_onTabCallback(3)end
b[a.Button_group4]=function()a:_onTabCallback(4)end
a.tabButtons:setButtons(b)
a._selectIdex=1
a.tabButtons:setDefaultSelect(a.Button_group1)
end
_B(_M,"_onTabCallback",3107,"_freshTabBtnVisible",4287,"freshHeroItem",5550,"_getFightItem",6072,"addTrigerTimer",4551,"_timerCallBack",4864)
function getState(a)return g.mainData.contestData:getCruStateDto().state end
_B(_M,"freshRedPoint",1282,"btnReturn",2,"btnZhuwei",2,"btnHuigu",36)
function btnUpdatePower(a)a._proxy:csUpdatePower()end
function btnShuoming(a)g.moduleManager.open(g.panelNameConst.introductionPanel,62)end
function _creatEventTb(a)
local b={}
b.Button_return=function()a:btnReturn()end
b.Button_zhuwei=function()a:btnZhuwei()end
b.Button_huigu=function()a:btnHuigu(ContestConst.CONTEST_TIME_STATE_GET16)end
b.Button_updateZhanli=function()a:btnUpdatePower()end
b.Button_intro=function()a:btnShuoming()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_return=g.soundConst.SOUND_UI_NORMAL_BACK
b.Button_zhuwei=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_huigu=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_updateZhanli=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_intro=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/contest/ContestGet32Panel",function(...) module(...,_SM"contest.ContestFightBasePanel",_PS)
ContestProxy=_RM"contest.ContestProxy"
ContestConst=_RC"ContestConst"
function getName(a)return g.panelNameConst.contestGet32Panel end
function _addNote(a)
regNotification(g.noteConst.NOTE_CONTEST_FINISH,a.freshHeroItem,a)
regNotification(g.noteConst.NOTE_CONTEST_DELAY_FINISH,a._noteDelayFinishHandler,a)
regNotification(g.noteConst.NOTE_CONTEST_SUPPORT_SUCCESS,a.freshRedPoint,a)
end
function _removeNote(a)
removeNotification(g.noteConst.NOTE_CONTEST_FINISH,a)
removeNotification(g.noteConst.NOTE_CONTEST_DELAY_FINISH,a)
removeNotification(g.noteConst.NOTE_CONTEST_SUPPORT_SUCCESS,a)
end
_B(_M,"dispose",972)
function showFinished(a)
a._proxy:csGetPromotionInfo(function()
a:_initLayout()
a:_freshPanel()
a:_addNote()
a:addTrigerTimer()
a:panelReady()
end)
end
function _freshPanel(a)
a.Button_huigu:setVisible(g.mainData.contestData:getCruStateDto().state<ContestConst.CONTEST_TIME_STATE_GET4)
a:freshHeroItem()
end
function _noteDelayFinishHandler(a)
local b=g.mainData.contestData:getCruStateDto()
if b.state==ContestConst.CONTEST_TIME_STATE_END then
a:close()
g.moduleManager.close(g.panelNameConst.contestHuiGuPanel)
g.moduleManager.open(g.panelNameConst.contestEndPanel)
else
a:_freshPanel()
end
end
function freshRedPoint(a)
a.panel:getUIByName("Image_zhuweiRedP"):setVisible(a._proxy:isHasSupportRedPoint())
end
function btnHuigu(a,b)
g.moduleManager.open(g.panelNameConst.contestHuiGuPanel,{index=2,maxIndex=2,minIndex=2})
end
_B(_M,"btnReturn",1649)
function btnZhuwei(a)
local b=g.mainData.contestData:getCruStateDto()
local c=b.state
if c>ContestConst.CONTEST_CAN_ZHUWEI[1]then
g.alertSuspend:showAlert(lang("translate_2407"),nil,1)
return
elseif c<=ContestConst.CONTEST_CAN_ZHUWEI[1]then
c=ContestConst.CONTEST_CAN_ZHUWEI[1]
end
g.moduleManager.open(g.panelNameConst.contestZhuWeiPanel,{state=c})
end
function btnUpdatePower(a)
local b=g.mainData.contestData:getCruStateDto()
a._proxy:csUpdatePower(b.state)
end end)
_R("game/modules/contest/ContestGetMainPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
ContestConst=_RC"ContestConst"
ContestHeroItem=_RM"contest.compnent.ContestHeroItem"
ContestProxy=_RM"contest.ContestProxy"
PAGE_NUM=4
PAGE_HASNUM=8
function getName(a)return g.panelNameConst.contestGetMainPanel end
function _addNote(a)
regNotification(g.noteConst.NOTE_CONTEST_FINISH,a._noteFinishHandler,a)
regNotification(g.noteConst.NOTE_CONTEST_DELAY_FINISH,a._noteDelayFinishHandler,a)
regNotification(g.noteConst.NOTE_CONTEST_FRESH32PAGEINFO,a._freshHeroShow,a)
regNotification(g.noteConst.NOTE_CONTEST_CHANGE_POS_SC,a._posChangeHandler,a)
end
function _removeNote(a)
removeNotification(g.noteConst.NOTE_CONTEST_FINISH,a)
removeNotification(g.noteConst.NOTE_CONTEST_DELAY_FINISH,a)
removeNotification(g.noteConst.NOTE_CONTEST_FRESH32PAGEINFO,a)
removeNotification(g.noteConst.NOTE_CONTEST_CHANGE_POS_SC,a)
end
function dispose(a)
a:_removeNote()
if a._trrigeTimer then
g.timerManager:removeTimer(a._trrigeTimer)
a._trrigeTimer=nil
end
if a._heroItemMap then
for b,c in pairs(a._heroItemMap)do
c:dispose()
end
end
a._heroItemMap=nil
super.dispose(a)
end
_B(_M,"ctor",2393)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_Contest_main")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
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
a._selectTb={a.Image_select1,a.Image_select2,a.Image_select3,a.Image_select4}
for b,c in pairs(a._selectTb)do
c:setVisible(false)
end
a.Label_fightCd=a.panel:getUIByName("Label_fightCd")
a.Image_fightCd=a.panel:getUIByName("Image_fightCd")
end
function showFinished(a)
a:_addTrigerTimer()
local b=1
local c=g.mainData.contestData:getMyPos()
if c and c>0 then
b=math.ceil(c/8)
end
a:_goTargetPage(b)
a:_addNote()
a:panelReady()
end
_B(_M,"_addTrigerTimer",4551)
function _timerCallBack(a)
local b,c=g.mainData.contestData:getTimerDesc()
a.Label_stateTimeDes:setText(((c and c.desc)or"")..":")
a.Label_stateTime:setText(g.timeUtil:getTimeStringLongTime(b,true))
local d=g.timeManager:getServerTime()-g.mainData.contestData:getFight32Time()
a.fightCd=a.fightCd or g.databaseManager.contestConfigReader:getDbByKey("fight_cd")
if d>a.fightCd then
a.Image_fightCd:setVisible(false)
else
a.Image_fightCd:setVisible(true)
a.Label_fightCd:setText(a.fightCd-d)
end
end
function _goTargetPage(a,b)
if a._cruPage and a._cruPage==b then return end
if a._cruPage then
a._selectTb[a._cruPage]:setVisible(false)
end
a._cruPage=b
a._selectTb[a._cruPage]:setVisible(true)
a:_freshBtnVisible()
a._proxy:csHeroDatasByPage(a._cruPage)
end
_B(_M,"_freshBtnVisible",2894)
function _freshHeroShow(a)
local b=(a._cruPage-1)*PAGE_HASNUM+1
local c=a._cruPage*PAGE_HASNUM
local d=g.mainData.contestData:getHeroData()
a:_crlaerHero()
a._heroItemMap={}
local e=0
for f=b,c do
local h=d[f]
local i=ContestHeroItem:new()
i:resetData(h)
e=e+1
local j=a.panel:getUIByName("Panel_order"..e)
j:addChild(i)
a._heroItemMap[f]=i
end
end
_B(_M,"_crlaerHero",5372,"_noteFinishHandler",2)
function _noteDelayFinishHandler(a)
g.moduleManager.open(g.panelNameConst.contestGet32Panel)
a:close()
end
function _posChangeHandler(a)
if g.mainData.contestData:getMyPos()==-1 then
local b=g.mainData.contestData.csChangePosData
if b then
local c=g.util:getPlatformNameByID(b.atkServerId)
local d=string.format(lang("translate_2411"),b.atkName..c)
local e=function()a._proxy:csHeroDatasByPage(a._cruPage)end
g.alertManager:showRichTextConfirmAlert(lang("friend_20"),d,nil,e)
end
end
end
function _btnUpdatePower(a)a._proxy:csUpdatePower()end
_B(_M,"btnReturn",1649)
function _creatEventTb(a)
local b={}
b.Button_close=function()a:btnReturn()end
b.Button_updateZhanli=function()a:_btnUpdatePower()end
b.Button_intro=function()g.moduleManager.open(g.panelNameConst.introductionPanel,62)end
b.Button_report=function()g.moduleManager.open(g.panelNameConst.contestZhanjiPanel)end
b.Button_backward=function()a:_goTargetPage(a._cruPage+1)end
b.Button_forward=function()a:_goTargetPage(a._cruPage-1)end
b.Image_bg1=function()a:_goTargetPage(1)end
b.Image_bg2=function()a:_goTargetPage(2)end
b.Image_bg3=function()a:_goTargetPage(3)end
b.Image_bg4=function()a:_goTargetPage(4)end
return b
end
function _creatEventSoundTb(a)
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
return b
end end)
_R("game/modules/contest/ContestHuiGuPanel",function(...) module(...,_SM"contest.ContestFightBasePanel",_PS)
HUIGULINKMAP={ContestConst.CONTEST_TIME_STATE_GET1,ContestConst.CONTEST_TIME_STATE_GET16}
function getName(a)return g.panelNameConst.contestHuiGuPanel end
_B(_M,"dispose",224)
function ctor(a,b,c)
super.ctor(a,b)
a._proxy=ContestProxy:ins()
a._index=c.index
a._maxIndex=c.maxIndex or#HUIGULINKMAP
a._minIndex=c.minIndex or 1
end
function showFinished(a)
a._proxy:csGetPromotionInfo(function()
a:_initLayout()
a:_initPanel()
a:freshHeroItem()
a:panelReady()
end)
end
function _initPanel(a)
a.Button_huigu:setVisible(a._index<a._maxIndex)
a.Button_zhuwei:setVisible(false)
a.Button_updateZhanli:setVisible(false)
a:addTrigerTimer()
end
_B(_M,"getState",535,"freshRedPoint",1282,"btnReturn",4927,"btnHuigu",4717) end)
_R("game/modules/contest/ContestProxy",function(...) module(...,_SC"BaseProxy",_PS)
FormationProxy=_RM"formation.FormationProxy"
FightProxy=require("game.battle.fight.FightProxy")
CopyAccountDto=_RS"copy.CopyAccountDto"
ContestConst=_RC"ContestConst"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.contestData}end
_B(_M,"getHerosOf32ByGroup",5678,"getHerosOf4",5210,"getAllZhuweiData",37,"getMyZhuweiData",37,"getUpdatePowerLeastTime",4363,"openBattleFormation",4014,"openPromotionReportPanel",7987,"isEnterByState",5519,"isHasSupportRedPoint",5605)
function csEnter(a,b)
g.network:sendMsg(g.netConst.CS_CONTEST_ENTER,function(a,c)
if b then b()end
end,{})
end
function csExit(a,b)
g.network:sendMsg(g.netConst.CS_CONTEST_EXIT,function(a,c)
if b then b()end
end,{})
end
function csUpdatePower(a,b,c)
if g.mainData.contestData:isPromotioning()then
g.alertSuspend:showAlert(lang("translate_2399"))
return
end
local d=a:getUpdatePowerLeastTime()
if d>=0 then
g.alertSuspend:showAlert(lang("translate_2284"))
return
end
if b then
if g.mainData.contestData:isEnterState(b)then
if b==ContestConst.CONTEST_TIME_STATE_GET32 then
local e=g.mainData.contestData:getMyHeroDto()
elseif b==ContestConst.CONTEST_TIME_STATE_END then
else
local f=g.mainData.contestData:getMyHeroDtoOfPromotion()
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
g.network:sendMsg(g.netConst.CS_CONTEST_UPDATEFIGHTINFO,function(a,b)
Logger.showTrace("====== 更新查立 = %s",a)
if a.err=="cd"then
local d=g.databaseManager.contestConfigReader:getDbByKey("no_update")
g.alertSuspend:showAlert(string.format(lang("translate_2401"),d))
return
end
g.alertSuspend:showAlert(lang("translate_2285"),nil,1)
g.mainData.contestData:updataPowerSuccess(a)
if c then c()end
end,{page})
end
function csHeroDatasByPage(a,b,c)
g.network:sendMsg(g.netConst.CS_CONTEST_GETPAGEINFO,function(a,b)
Logger.showTrace("====32强当前页数据 = %s",a)
g.mainData.contestData:setHeroData(a)
sendNotification(g.noteConst.NOTE_CONTEST_FRESH32PAGEINFO)
if c then c()end
end,{b})
end
function csGetBattle32Record(a,b)
g.network:sendMsg(g.netConst.CS_CONTEST_GETAUDITIONRECORD,function(a,c)
Logger.showTrace("====海选战绩 = %s",a)
g.mainData.contestData:setGet32RecordData(a)
if b then b()end
end,{})
end
_B(_M,"csCheckRecordByBrid",1504)
function csChallenge(a,b,c)
Logger.showTrace("============挑战伙伴信息 = %s",{b.pos,b.serverId,b.pid,b.npcId,b.name})
if b:isMe()then return end
if g.mainData.contestData:getTimeState()~=ContestConst.CONTEST_STATE_TIME2 then
g.alertSuspend:showAlert(lang("translate_2402"))
return
end
g.network:sendMsg(g.netConst.CS_CONTEST_CHALLENGE,function(d,e)
Logger.showTrace("====海选挑战 = %s",d)
if d.ret=="cd"then
g.alertSuspend:showAlert(lang("translate_2403"))
return
elseif d.ret=="lock"then
g.alertSuspend:showAlert(lang("translate_2404"))
a:csHeroDatasByPage(math.ceil(b.pos/8))
return
elseif d.ret=="ok"then
local f=function()
if d.result==1 then
if g.mainData.contestData:getMyPos()==-1 then
g.alertSuspend:showAlert(lang("translate_2405"))
else
g.alertSuspend:showAlert(lang("translate_2406"))
end
g.mainData.contestData:chllenge32Success(b.pos,d.challenge_time)
a:csHeroDatasByPage(math.ceil(b.pos/8))
end
if c then
c()
end
end
a:_gotoChanllenge(d,b,f)
end
end,{b.pos,b.serverId,b.pid,b.npcId})
end
_B(_M,"_gotoChanllenge",7145)
function _fightOver(a,b,c)
local d=c.enemyDto
local e=g.mainData.contestData:getMyHeroDto()
local f=CopyAccountDto:new()
f.type=CopyAccountDto.TYPE_FIGHT_REPORT
if e==nil then
local h=g.mainData.contestData.power
f.myInfo={name=g.mainData.userdata.uname,fc=h}
else
f.myInfo={name=g.mainData.userdata.uname,fc=e.power}
end
f.friendInfo={name=d.name,fc=d.power}
Logger.showTrace("===========什么鬼 myInfo= %s",f.myInfo)
Logger.showTrace("===========什么鬼 friendInfo= %s",f.friendInfo)
f.backCb=c.backCb
f.fightReport=c.record
if b==1 then
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=f})
elseif b==0 then
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=f})
end
end
function csGetPromotionInfo(a,b)
g.network:sendMsg(g.netConst.CS_CONTEST_GETPROMOTIONiNFO,function(a,c)
Logger.showTrace("====proxy 晋级赛伙伴详情数据 = %s",a)
g.mainData.contestData:resetPromotionHeroData(a)
if b then b()end
end,{})
end
function csCheckPromotionReport(a,b,c,d)
g.network:sendMsg(g.netConst.CS_CONTEST_GETPROMOTIONREPORT,function(a,b)
Logger.showTrace("==== 晋级赛战报 = %s",a)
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
end,{b,c})
end
function csSupport(a,b,c,d)
Logger.showTrace("=====satate = %s",c)
Logger.showTrace("=======zhichi = %s",g.mainData.contestData._supportMap)
if a._csSupportTag then return end
if not ContestConst.isSupportState(c)then
g.alertSuspend:showAlert(lang("translate_2407"),nil,1)
return
end
if g.mainData.contestData:isHasSupportByStatePos(c,b.pos)then
g.alertSuspend:showAlert(lang("translate_2408"),nil,1)
return
end
if not g.mainData.contestData:isCanSupport(c)then
g.alertSuspend:showAlert(lang("translate_2409"),nil,1)
return
end
a._csSupportTag=true
g.network:sendMsg(g.netConst.CS_CONTEST_SUPPORT,function(e,f)
a._csSupportTag=false
Logger.showTrace("==== 助威成功 = %s",e)
if e=="ok"then
g.alertSuspend:showAlert(lang("translate_2410"),nil,1)
g.mainData.contestData:supportSuccess(c,b.pos)
if d then d()end
sendNotification(g.noteConst.NOTE_CONTEST_SUPPORT_SUCCESS)
g.mainData.contestData:sendNoteToRoyalCity()
end
end,{b.pos})
end
function csGetMySupport(a,b)
g.network:sendMsg(g.netConst.CS_CONTEST_MYSUPPORT,function(a,c)
g.mainData.contestData:setMySupport(a)
if b then b()end
end,{pos})
return{}
end
function csRank(a,b)
g.network:sendMsg(g.netConst.CS_CONTEST_TEMPLEINFO,function(a,c)
Logger.showTrace("====上一届的排名 = %s",a)
g.mainData.contestData:setRankData(a)
if b then b()end
end,{})
end end)
_R("game/modules/contest/ContestReportPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ContestReportCell=_RM"contest.compnent.ContestReportCell"
function getName(a)return g.panelNameConst.contestReportPanel end
_B(_M,"dispose",1271,"ctor",4519,"_initLayout",5881,"showFinished",1666,"_initPanel",782) end)
_R("game/modules/contest/ContestZhanjiPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ContestZhanjiCell=_RM"contest.compnent.ContestZhanjiCell"
ContestProxy=_RM"contest.ContestProxy"
function getName(a)return g.panelNameConst.contestZhanjiPanel end
_B(_M,"dispose",1271)
function ctor(a)
super.ctor(a)
a._proxy=ContestProxy:ins()
a:_initLayout()
a:setOutSideClose(true)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_Contest_zhanJi")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.ListView_zhanji=a.panel:getUIByName("ListView_zhanji")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_zhanji,ContestZhanjiCell,90,5,1,842,10)
end
function showFinished(a)
a._proxy:csGetBattle32Record(function()
a:_initPanel()
a:panelReady()
end)
end
function _initPanel(a)
local b=g.mainData.contestData:get32RecordData()or{}
a._listViewAdapter:resetData(b)
end
_B(_M,"_creatEventTb",533,"_creatEventSoundTb",533) end)
_R("game/modules/contest/ContestZhuWeiPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ContestZhuweiCell=_RM"contest.compnent.ContestZhuweiCell"
ContestMySupportCell=_RM"contest.compnent.ContestMySupportCell"
ContestProxy=_RM"contest.ContestProxy"
function getName(a)return g.panelNameConst.contestZhuWeiPanel end
_B(_M,"dispose",224)
function ctor(a,b,c)
super.ctor(a,b)
a._proxy=ContestProxy:ins()
a._state=c.state
a:_initLayout()
a:setOutSideClose(true)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_Contest_promotionZhuwei")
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
function _cellCreater(a,b,c)
local d=nil
local e=nil
if a._cellType==1 then
d=a._listViewAdapter:getCellByCellTypeFromPool("ContestZhuweiCell")
elseif a._cellType==2 then
d=a._listViewAdapter:getCellByCellTypeFromPool("ContestMySupportCell")
end
if d~=nil then
return d
end
if a._cellType==1 then
d=ContestZhuweiCell:new()
d:setCellType("ContestZhuweiCell")
d.supportCb=function(b)a:_supportByIndex(b)end
elseif a._cellType==2 then
d=ContestMySupportCell:new()
d:setCellType("ContestMySupportCell")
end
return d
end
function _supportByIndex(a,b)a._proxy:csSupport(a._heroDataList[b],a._state,function()end)end
_B(_M,"showFinished",806,"_initPanel",121)
function _btnZhuwei(a)
a.Image_myzhuwei:setVisible(false)
a.Image_zhuwei:setVisible(true)
a._cellType=1
a._heroDataList=a._heroDataList or g.mainData.contestData:getSupportHerosBySatate(a._state)
a._listViewAdapter:resetData(a._heroDataList)
end
function _btnMyZhuwei(a)
a.Image_myzhuwei:setVisible(true)
a.Image_zhuwei:setVisible(false)
a._cellType=2
local b=g.mainData.contestData:getMySupportDataByState(a._state)
a._myDataLis={}
for c,d in pairs(b)do
table.insert(a._myDataLis,{state=a._state,heroDto=d})
end
a._listViewAdapter:resetData(a._myDataLis)
end
_B(_M,"_creatEventTb",533,"_creatEventSoundTb",533) end)
_R("game/modules/contest/compnent/ContestEndHeroItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",239,"dispose",971,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_Contest_endCell")
a:addChild(a.panel)
a.Label_name=a.panel:getUIByName("Label_name")
a.Panel_zhanli=a.panel:getUIByName("Panel_zhanli")
a.Panel_hero=a.panel:getUIByName("Panel_hero")
a.Label_empty=a.panel:getUIByName("Label_empty")
a.Label_power=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.Panel_zhanli:addChild(a.Label_power)
end
function setData(a,b)
if not b or next(b)==nil then
a.Panel_hero:setVisible(false)
a.Label_empty:setVisible(true)
return
end
a.Panel_hero:setVisible(true)
a.Label_empty:setVisible(false)
a:_removeHeroSpine()
a._heroDto=b
local c=g.util:getPlatformNameByID(a._heroDto.serverId)
a.Label_name:setText(a._heroDto.name..c)
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._heroDto.record.init_quality)))
a.Label_power:setText(a._heroDto.power)
local d=a._heroDto:getLiHuiId()
a.spine=g.spineSpriteManager:getLihuiSprite(d)
a.Panel_hero:addChild(a.spine)
a.spine:setBgVisible(true)
a.spine:setScale(0.8)
a.spine:getSprite():playAnimation(g.spineConst.LIHUI,true)
end
_B(_M,"_removeHeroSpine",4083) end)
_R("game/modules/contest/compnent/ContestGet32Item",function(...) module(...,_SU"BaseUI",_PS)
ContestHeroHeadItem=_RM"contest.compnent.ContestHeroHeadItem"
ContestProxy=_RM"contest.ContestProxy"
ContestConst=_RC"ContestConst"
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
_B(_M,"createInstance",239)
function dispose(a)a:_clearHero()super.dispose(a)end
_B(_M,"ctor",2393)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_Contest_promotion32qiang_cell")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a._heroNodes={}
for b=1,11 do
local c=a.panel:getUIByName("Image_photo_frame"..b)
table.insert(a._heroNodes,c)
end
end
function freshItem(a,b)
a._group=b
a._heroList=a._proxy:getHerosOf32ByGroup(b)
a._heroHeadItemMap=a._heroHeadItemMap or{}
a._heroDtoMap={}
for c=1,11 do
local d=a._heroHeadItemMap[c]
if not d then
d=ContestHeroHeadItem:new()
a._heroNodes[c]:addChild(d)
a._heroHeadItemMap[c]=d
end
d:setVisible(true)
local e=a:_getHeroDataByPos(c)
a._heroDtoMap[c]=e
d:setData(e,c,"fightItemTag32")
end
a:_freshLine()
end
function _getHeroDataByPos(a,b)
local c=1
local d=1
local e=ContestConst.CONTEST_TIME_STATE_GET16
if b<=8 then
return a._heroList[b]
elseif b==9 then
d=4
e=ContestConst.CONTEST_TIME_STATE_GET8
elseif b==10 then
c=5
d=8
e=ContestConst.CONTEST_TIME_STATE_GET8
elseif b==11 then
d=8
e=ContestConst.CONTEST_TIME_STATE_GET4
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
local d={ContestConst.CONTEST_TIME_STATE_GET16,ContestConst.CONTEST_TIME_STATE_GET8,ContestConst.CONTEST_TIME_STATE_GET4}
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
local d=ContestConst.CONTEST_TIME_STATE_GET16
if b<=4 then
d=ContestConst.CONTEST_TIME_STATE_GET16
c=(a._group-1)*4+(b-1)
elseif b<=6 then
d=ContestConst.CONTEST_TIME_STATE_GET8
c=(a._group-1)*2+(b-4-1)
elseif b==7 then
d=ContestConst.CONTEST_TIME_STATE_GET4
c=(a._group-1)*1+(b-6-1)
end
a._proxy:openPromotionReportPanel(d,c)
end
_B(_M,"_creatEventTb",3944,"_creatEventSoundTb",2855) end)
_R("game/modules/contest/compnent/ContestGet4Item",function(...) module(...,_SU"BaseUI",_PS)
ContestHeroHeadItem=_RM"contest.compnent.ContestHeroHeadItem"
ContestProxy=_RM"contest.ContestProxy"
ContestConst=_RC"ContestConst"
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
_B(_M,"createInstance",239)
function dispose(a)a:_clearHero()super.dispose(a)end
_B(_M,"ctor",2393)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_Contest_promotion4qiang_cell")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a._heroNodes={}
for b=1,5 do
local c=a.panel:getUIByName("Image_photo_frame"..b)
table.insert(a._heroNodes,c)
end
end
function freshItem(a,b,c)
a._heroList=a._proxy:getHerosOf4()
a._heroHeadMap=a._heroHeadMap or{}
a._heroDtoMap={}
local d=5
for e=1,d do
local f=a._heroHeadMap[e]
if not f then
f=ContestHeroHeadItem:new()
a._heroNodes[e]:addChild(f)
a._heroHeadMap[e]=f
end
local g=a:_getHeroDataByPos(e)
a._heroDtoMap[e]=g
f:setData(g,e,"fightItemTag4")
end
a:_freshLine()
end
function _getHeroDataByPos(a,b)
local c=1
local d=1
local e=ContestConst.CONTEST_TIME_STATE_GET1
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
local d={ContestConst.CONTEST_TIME_STATE_GET2,ContestConst.CONTEST_TIME_STATE_GET1}
local e=0
for f,g in pairs(d)do
for h=1,4 do
local i=a._heroList[h]
if i then
local j=i:isEnterState(g)
if j then
e=e+1
if e>6 then return end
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
local d=ContestConst.CONTEST_TIME_STATE_GET2
if b<=2 then
d=ContestConst.CONTEST_TIME_STATE_GET2
c=b-1
elseif b==3 then
d=ContestConst.CONTEST_TIME_STATE_GET1
c=b-2-1
end
a._proxy:openPromotionReportPanel(d,c)
end
_B(_M,"_creatEventTb",3943,"_creatEventSoundTb",2854) end)
_R("game/modules/contest/compnent/ContestHeroHeadItem",function(...) module(...,_SU"BaseUI",_PS)
ContestProxy=_RM"contest.ContestProxy"
ContestConst=_RC"ContestConst"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
_B(_M,"createInstance",239,"dispose",2912,"_removeNote",1090,"_addNote",1712,"ctor",3049)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_Contest_promotionheadFrame_cell")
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
a.Label_power=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.Panel_ZDL:addChild(a.Label_power)
end
function setData(a,b,c,d)
a._heroDto=b
if not a._heroDto or a._heroDto.isEmpty then
a.panel:setVisible(false)
return
end
a.panel:setVisible(true)
local e=g.util:getPlatformNameByID(a._heroDto.serverId)
a.Label_name:setText(a._heroDto.name..e)
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._heroDto.record.init_quality)))
a.Label_power:setText(a._heroDto.power)
a.Image_me:setVisible(a._heroDto:isMe())
a._heroIcon:setHtid(a._heroDto.utid,80,a:_getHeadPicByHtid(a._heroDto.utid,nil,a._heroDto.dressId))
a.Image_isWin:setVisible(false)
local f=function(b)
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
f(ContestConst.CONTEST_TIME_STATE_GET16)
elseif c<11 then
f(ContestConst.CONTEST_TIME_STATE_GET4)
end
elseif d=="fightItemTag4"then
if c<5 then
f(ContestConst.CONTEST_TIME_STATE_GET2)
end
end
end
_B(_M,"_freshPowerHandler",3205,"_getHeadPicByHtid",7254,"isWin",645,"_goFormation",2229,"_creatEventTb",2451,"_creatEventSoundTb",1826) end)
_R("game/modules/contest/compnent/ContestHeroItem",function(...) module(...,_SU"BaseUI",_PS)
ContestProxy=_RM"contest.ContestProxy"
_B(_M,"createInstance",239)
function dispose(a)
a:_removeNote()
a:_clearHeroRes()
super.dispose(a)
end
_B(_M,"_removeNote",1090,"_addNote",1712,"ctor",3049)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_Contest_mainItem")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Panel_hero=a.panel:getUIByName("Panel_hero")
a.Label_name=a.panel:getUIByName("Label_name")
a.Panel_zhanli=a.panel:getUIByName("Panel_zhanli")
a.Button_check=a.panel:getUIByName("Button_check")
a.Image_myself=a.panel:getUIByName("Image_myself")
a.Label_power=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.Panel_zhanli:addChild(a.Label_power)
end
function resetData(a,b)
a._heroDto=b
a.Label_power:setText(a._heroDto.power)
a.Label_name:setText(a._heroDto.name)
if a._heroDto.isNpc then
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(1)))
else
local c=g.util:getPlatformNameByID(a._heroDto.serverId)
a.Label_name:setText(a._heroDto.name..c)
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._heroDto.record.init_quality)))
end
a.Image_myself:setVisible(a._heroDto:isMe())
a:_addArmature()
a.Button_check:setVisible(not a._heroDto.isNpc)
end
function _freshPowerHandler(a)
Logger.showTrace("===================战力值 = %s",a._heroDto.power)
a.Label_power:setText(a._heroDto.power)
end
_B(_M,"_addArmature",7309,"_removeHeroView",5156,"_loadHeroRes",4710,"_clearHeroRes",3784)
function _btnCheck(a)a._proxy:openBattleFormation(a._heroDto)end
function _btnChallenge(a)a._proxy:csChallenge(a._heroDto)end
_B(_M,"_creatEventTb",4001,"_creatEventSoundTb",3091) end)
_R("game/modules/contest/compnent/ContestMySupportCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ContestProxy=_RM"contest.ContestProxy"
ContestConst=_RC"ContestConst"
_B(_M,"dispose",224,"ctor",2393)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_Contest_promotionWoDeZhuWei")
a:addChild(a.panel)
a.Label_game_name=a.panel:getUIByName("Label_game_name")
a.Label_rival_name=a.panel:getUIByName("Label_rival_name")
a.Image_state=a.panel:getUIByName("Image_state")
a.Image_zhichi=a.panel:getUIByName("Image_zhichi")
end
function setData(a,b,c)
super.setData(a,b,c)
a._heroDto=b.heroDto
a._state=b.state
a._index=c
a.Label_game_name:setText(ContestConst.CONTEST_STATE_TOSTRING[a._state])
local d=g.util:getPlatformNameByID(a._heroDto.serverId)
a.Label_rival_name:setText(a._heroDto.name..d)
local e,f=a._heroDto:isWinerByState(a._state)
if e then
a.Image_state:loadTexture(string.format("%spublic_word_legend_jinji.png",g.resPathConst.PublicWordSource))
else
if f==1 then
a.Image_state:loadTexture(string.format("%spublic_word_legend_taotai.png",g.resPathConst.PublicWordSource))
elseif f==0 then
a.Image_state:loadTexture(string.format("%spublic_word_legend_yizhuwei.png",g.resPathConst.PublicWordSource))
end
end
end end)
_R("game/modules/contest/compnent/ContestReportCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ContestProxy=_RM"contest.ContestProxy"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
_B(_M,"dispose",224,"ctor",2393,"_initLayout",7707,"setData",7976,"_getHeadPicByHtid",7180)
function _btnLookOver(a)a._proxy:csCheckRecordByBrid(a._data.result.recordId,function()end)end
_B(_M,"_creatEventTb",2448,"_creatEventSoundTb",1823) end)
_R("game/modules/contest/compnent/ContestZhanjiCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ContestProxy=_RM"contest.ContestProxy"
_B(_M,"dispose",224,"ctor",2393)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_Contest_zhanJiCell")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_battleName=a.panel:getUIByName("Label_battleName")
a.Label_rival_name=a.panel:getUIByName("Label_rival_name")
a.Image_state=a.panel:getUIByName("Image_state")
end
function setData(a,b,c)
super.setData(a,b,c)
a._heroDto=b
a._index=c
if a._heroDto.serverId~=0 then
local d=g.util:getPlatformNameByID(a._heroDto.serverId)
a.Label_rival_name:setText(a._heroDto.name..d)
else
a.Label_rival_name:setText(a._heroDto.name)
end
if a._heroDto.isWin then
a.Image_state:loadTexture(string.format("%spublic_word_sheng.png",g.resPathConst.PublicWordSource))
else
a.Image_state:loadTexture(string.format("%spublic_word_bai.png",g.resPathConst.PublicWordSource))
end
end
_B(_M,"_btnCheck",1067,"_creatEventTb",2444,"_creatEventSoundTb",1818) end)
_R("game/modules/contest/compnent/ContestZhuweiCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ContestProxy=_RM"contest.ContestProxy"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
_B(_M,"dispose",224,"ctor",2393)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_Contest_promotionZhuwei_cell")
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
a._heroIcon=BaseHeroIcon:new()
a.Image_group:addChild(a._heroIcon)
a._heroIcon:setPosition(ccp(-40,-40))
a.Panel_fightnum=a.panel:getUIByName("Panel_fightnum")
a.Label_power=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.Panel_fightnum:addChild(a.Label_power)
end
function setData(a,b,c)
super.setData(a,b,c)
a._heroDto=b
a._index=c
if a._index>3 then
a.Label_rank_number:setVisible(true)
a.Image_lvBg:setVisible(true)
a.Image_ranking:setVisible(false)
a.Label_ranking:setVisible(false)
else
a.Label_rank_number:setVisible(false)
a.Image_lvBg:setVisible(false)
a.Image_ranking:setVisible(true)
a.Image_ranking:loadTexture(string.format("%spublic_icon_rank%s.png",g.resPathConst.PublicSourceIcon,a._index))
end
a.Label_ranking:setText(a._index)
local d=g.util:getPlatformNameByID(a._heroDto.serverId)
a.Label_name:setText(a._heroDto.name..d)
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._heroDto.record.init_quality)))
a.Label_rank_number:setText(a._index)
a.Label_power:setText(a._heroDto.power)
a._heroIcon:setHtid(a._heroDto.utid,80,a:_getHeadPicByHtid(a._heroDto.utid,nil,a._heroDto.dressId))
end
_B(_M,"_getHeadPicByHtid",7180,"_creatEventTb",2852,"_creatEventSoundTb",1824) end)
