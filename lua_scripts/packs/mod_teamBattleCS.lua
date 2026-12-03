local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/teamBattleCS/TeamBattleCSBattleListPanel",function(...) module(...,_SU"BasePanel",_PS)
teamBattleCSData=g.mainData.teamBattleCSData
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TeamBattleCSBattleListItem=_RM"teamBattleCS.component.TeamBattleCSBattleListItem"
_B(_M,"ctor",2787)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_promotionZhanKuang")
a:addWidget(a.panel)
a:initComp()
a:setDataToUI()
a:setOutSideClose(true)
a:regNote()
end
function initComp(a)
a.player1Lab=a.panel:getUIByName("Label_player1")
a.player2Lab=a.panel:getUIByName("Label_player2")
a.scoreLab=a.panel:getUIByName("Label_score")
g.util.addLabelStroke(a.player1Lab,ccc3(0x00,0x00,0x00))
g.util.addLabelStroke(a.player2Lab,ccc3(0x00,0x00,0x00))
g.util.addLabelStroke(a.scoreLab,ccc3(0x00,0x00,0x00))
local b=a.panel:getUIByName("ListView_show")
b:setTouchEnabled(true)
a.reportLVA=ListViewWithBaseCellAdapter:new()
a.reportLVA:regUI(b,TeamBattleCSBattleListItem,140,0,1,770,0)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabEvent",533,"createTabSound",533)
function setDataToUI(a)
local b=a.data
if b.attack then
local c=#b.reports
a.player1Lab:setText(string.format("%s.S%d",b.attack.name,b.attack.server_id%10000))
a.player2Lab:setText(string.format("%s.S%d",b.defend.name,b.defend.server_id%10000))
a.scoreLab:setText(string.format("%d:%d",b.score[1],b.score[2]))
local d={}
for e=1,c do
d[e]=b
end
a.reportLVA:resetData(d)
else
a.player1Lab:setText("")
a.player2Lab:setText("")
a.scoreLab:setText("")
end
end
function getName(a)return g.panelNameConst.teamBattleCSBattleListPanel end
_B(_M,"clear",992,"regNote",2,"removeNote",2) end)
_R("game/modules/teamBattleCS/TeamBattleCSBetweenPanel",function(...) module(...,_SU"BasePanel",_PS)
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
teamBattleCSData=g.mainData.teamBattleCSData
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TeamBattleCSBetweenItem=_RM"teamBattleCS.component.TeamBattleCSBetweenItem"
TabButtonList=_RU"TabButtonList"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"ctor",3417)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_end")
a:addWidget(a.panel)
a:initComp()
a:setDataToUI()
end
function createTabEvent(a)
local b={}
b["Button_close"]=function()
a:close()
end
b["Button_intro"]=function()
g.moduleManager.open(g.panelNameConst.introductionPanel,48)
end
b["Button_rankList"]=function()
teamBattleCSProxy:getRankList()
end
b["Button_huigu"]=function()
teamBattleCSProxy:getLastPromotionInfo()
end
return b
end
function createTabSound(a)
local b={}
b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_intro"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_rankList"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_huigu"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function initComp(a)
a.teamIconImg=a.panel:getUIByName("Image_teamIcon")
a.nameLab=a.panel:getUIByName("Label_teamName")
a.timeLab=a.panel:getUIByName("Label_time")
a.armPnl=a.panel:getUIByName("Panel_texiao")
a.countDownTimer=LessTimeLabelAdapter:new()
a.countDownTimer:regInfo(a.timeLab,nil,nil,a.lessTimerComplete,a)
a.playerList={}
for b=1,3 do
a.playerList[b]=TeamBattleCSBetweenItem:new()
a.panel:getUIByName("Panel_player"..b):addChild(a.playerList[b])
end
UIEffectUtil:playArmature("sanguojidouguanjunTX",nil,ccp(0,0),0,a.armPnl)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function lessTimerComplete(a)a.timeLab:setVisible(false)end
function setDataToUI(a)
if teamBattleCSProxy.timeState==teamBattleCSData.TIME_BEFORE then
a.countDownTimer:setLessTime(teamBattleCSData.timeTb[teamBattleCSData.TIME_START]-g.timeManager:getServerTime())
else
a.timeLab:setVisible(false)
end
local b=teamBattleCSProxy.last_win_team
if b then
a.teamIconImg:setVisible(true)
for c=1,3 do
a.playerList[c]:setData(b.va_member[c])
end
a.teamIconImg:loadTexture(teamBattleCSProxy:getTeamIconById(b.team_icon))
a.nameLab:setText(string.format("%s.S%d",b.name,b.server_id%10000))
else
a.teamIconImg:setVisible(false)
for d=1,3 do
a.playerList[d]:setData()
end
end
end
function loadRes(a)g.assetManager:loadRes("common/sanguojidouguanjunTX")end
function removeRes(a)g.assetManager:removeRes("common/sanguojidouguanjunTX")end
function getName(a)return g.panelNameConst.teamBattleCSBetweenPanel end
function clear(a)
a:removeRes()
a.countDownTimer:dispose()
super.clear(a)
end end)
_R("game/modules/teamBattleCS/TeamBattleCSCheckFormationPanel",function(...) module(...,_SM"teamBattleCS.TeamBattleCSFormationPanel",_PS)
_B(_M,"getShelterEnable",8)
function getFormationData(a)return teamBattleCSProxy.otherTeamFormationData end
function initLayout(a)
super.initLayout(a)
a.panel:getUIByName("Button_update"):setVisible(false)
a.panel:getUIByName("Button_biandui"):setVisible(false)
a.panel:getUIByName("Label_des"):setVisible(false)
end
function setDataToUI(a)a:refreshTeam()end
function getName(a)return g.panelNameConst.teamBattleCSCheckFormationPanel end end)
_R("game/modules/teamBattleCS/TeamBattleCSFormationPanel",function(...) module(...,_SU"BasePanel",_PS)
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
TeamMemberSlot=_RM"teamBattleCS.drag.TeamMemberSlot"
TeamDragManager=_RM"teamBattleCS.drag.TeamDragManager"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b,c)
super.ctor(a)
a:loadRes()
a:initLayout()
a:setDataToUI()
a:regNote()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_biandui")
a:addWidget(a.panel)
a.updateLab=a.panel:getUIByName("Label_update_cd")
a.bianduiLab=a.panel:getUIByName("Label_biandui_cd")
a.updateTimerLab=LessTimeLabelAdapter:new()
a.updateTimerLab:regInfo(a.updateLab,nil,nil,function(...)a.updateLab:setVisible(false)end,a)
a.bianduiTimerLab=LessTimeLabelAdapter:new()
a.bianduiTimerLab:regInfo(a.bianduiLab,nil,nil,function(...)a.bianduiLab:setVisible(false)end,a)
a.shelterPnl=a.panel:getUIByName("Panel_shelter")
a.shelterPnl:setTouchEnabled(a:getShelterEnable())
local b={}
for c=1,3 do
local d=a.panel:getUIByName("Panel_zhanli"..c)
local e=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
d:addChild(e)
b[c]=e
end
a.teamFF=b
a:initTeamMemberView()
a:setLabelStroke()
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function refreshUpdateTimer(a)
local b=g.databaseManager.teamBattleCSConfigRD:getRowById(1)
local c=teamBattleCSProxy.update_fmt_time+b.update_cd-g.timeManager:getServerTime()
if c>0 then
a.updateLab:setVisible(true)
a.updateTimerLab:setLessTime(c)
else
a.updateLab:setVisible(false)
end
end
function refreshBianduiTimerLab(a)
local b=g.databaseManager.teamBattleCSConfigRD:getRowById(1)
local c=teamBattleCSProxy.update_team_time+b.update_cd-g.timeManager:getServerTime()
if c>0 then
a.bianduiLab:setVisible(true)
a.bianduiTimerLab:setLessTime(c)
else
a.bianduiLab:setVisible(false)
end
end
function refreshTeam(a)
local b=a:getFormationData()
for c=1,3 do
for d=1,6 do
a.slot_list[(c-1)*6+d]:setMemberInfo(b[c].arrHero[d])
end
end
for e=1,3 do
a.teamFF[e]:setText(math.floor(b[e].fight_force))
end
end
function setDataToUI(a)
a:refreshUpdateTimer()
a:refreshBianduiTimerLab()
a:refreshTeam()
end
_B(_M,"setLabelStroke",2)
function initTeamMemberView(a)
TeamDragManager:ins():clearSlotList()
a.slot_list={}
for b=1,3 do
for c=1,6 do
local d=TeamMemberSlot:new()
d:regUI(a.panel:getUIByName("Image_position"..b.."_"..c))
d:setIndex((b-1)*6+c)
a.slot_list[(b-1)*6+c]=d
end
end
end
_B(_M,"loadRes",619,"removeRes",628)
function regNote(a)
regNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_FORMATION,a.refreshTeam,a)
regNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_FORMATION_UPDATE_CD,a.refreshUpdateTimer,a)
regNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_FORMATION_BIANDUI_CD,a.refreshBianduiTimerLab,a)
end
function removeNote(a)
removeNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_FORMATION,a)
removeNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_FORMATION_UPDATE_CD,a)
removeNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_FORMATION_BIANDUI_CD,a)
end
function createEventTable(a)
local b={}
b["Button_close"]=function()
a:close()
end
b["Button_update"]=function()
teamBattleCSProxy:uploadNewForce()
end
b["Button_biandui"]=function()
teamBattleCSProxy:uploadNewFormation()
end
return b
end
function createTabSound(a)
local b={}
b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_update"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_biandui"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function clear(a)
a.updateTimerLab:dispose()
a.bianduiTimerLab:dispose()
a:removeNote()
a:removeRes()
end
function getName(a)return g.panelNameConst.teamBattleCSFormationPanel end
_B(_M,"getShelterEnable",6)
function getFormationData(a)return teamBattleCSProxy.teamFormationData end end)
_R("game/modules/teamBattleCS/TeamBattleCSInvitePanel",function(...) module(...,_SU"BasePanel",_PS)
teamBattleCSData=g.mainData.teamBattleCSData
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TeamBattleCSInviteItem=_RM"teamBattleCS.component.TeamBattleCSInviteItem"
_B(_M,"ctor",2049)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_invite")
a:addWidget(a.panel)
a:initComp()
a:setDataToUI()
a:setOutSideClose(true)
a:regNote()
end
function initComp(a)
local b=a.panel:getUIByName("ListView_report")
b:setTouchEnabled(true)
a.playerLVA=ListViewWithBaseCellAdapter:new()
a.playerLVA:regUI(b,TeamBattleCSInviteItem,130,0,1,580,0)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabEvent",533,"createTabSound",533)
function setDataToUI(a)a.playerLVA:resetData(teamBattleCSProxy.inviteList)end
function getName(a)return g.panelNameConst.teamBattleCSInvitePanel end
function clear(a)
a:removeNote()
teamBattleCSProxy.inviteList=nil
super.clear(a)
end
function regNote(a)
regNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_INVITE_CHG,a.setDataToUI,a)
end
function removeNote(a)removeNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_INVITE_CHG,a)end end)
_R("game/modules/teamBattleCS/TeamBattleCSNamePanel",function(...) module(...,_SU"BasePanel",_PS)
teamBattleCSData=g.mainData.teamBattleCSData
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TeamBattleCSNameItem=_RM"teamBattleCS.component.TeamBattleCSNameItem"
EditBox=_RU"EditBox"
MAX_LENGTH=6
_B(_M,"ctor",2049)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_teamFound")
a:addWidget(a.panel)
a:initComp()
a:setDataToUI()
a:setOutSideClose(true)
a:regNote()
end
function initComp(a)
a.inputImg=a.panel:getUIByName("Image_input")
local b=a.panel:getUIByName("ListView_9")
b:setTouchEnabled(true)
a.iconLVA=ListViewWithBaseCellAdapter:new()
a.iconLVA:regUI(b,TeamBattleCSNameItem,80,0,4,80,0)
a:createInputBox()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Button_confirm"]=
function()
local b=a.inputBox:getText()
if b==""then
g.alertSuspend:showAlert(lang("translate_1915"))
elseif g.stringUtil.utfStrLen(b)>MAX_LENGTH then
g.alertSuspend:showAlert(string.format(lang("translate_1916"),MAX_LENGTH))
elseif not a.iconLVA:getSelectedIndex()then
g.alertSuspend:showAlert(lang("translate_1917"))
elseif teamBattleCSProxy.timeState>=teamBattleCSData.TIME_SIGNUP_END then
g.alertSuspend:showAlert(lang("legion_battle_sign_is_end"))
teamBattleCSProxy.team=nil
sendNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_PANEL)
a:close()
else
teamBattleCSProxy:signUp(b,a.iconLVA:getSelectedIndex())
end
end
return b
end
_B(_M,"createTabSound",1933)
function setDataToUI(a)
local b={}
for c=1,8 do
b[c]=c
end
a.iconLVA:resetData(b)
end
function createInputBox(a)
local b=string.format("%sbg/public_bg_inputBg.png",g.resPathConst.PublicSource)
a.inputBox=EditBox:new(CCSizeMake(300,40),nil,true)
a.inputBox:setAnchorPoint(ccp(0.5,0.5))
a.inputBox:setPlaceHolder(lang("barrage_1"))
a.inputBox:setText("")
a.inputBox:setFont("FZY4JW--GB1-0.ttf",24)
a.inputBox:setFontColor(ccc3(0xff,0xc8,0x5c))
a.inputBox:setMaxLength(20)
a.inputBox:setInputMode(kEditBoxInputModeSingleLine)
a.inputBox:setReturnType(kKeyboardReturnTypeSend)
a.inputBox:setTouchPriority(a:getTouchPriority())
a.inputImg:addNode(a.inputBox)
end
function getName(a)return g.panelNameConst.teamBattleCSNamePanel end
_B(_M,"clear",992,"setTouchPriorityForSelf",3734,"regNote",2,"removeNote",2) end)
_R("game/modules/teamBattleCS/TeamBattleCSPanel",function(...) module(...,_SU"BasePanel",_PS)
teamBattleCSData=g.mainData.teamBattleCSData
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
BarrageProxy=_RM("barrage.BarrageProxy"):ins()
TeamBattleCSTeamPlayerItem=_RM"teamBattleCS.component.TeamBattleCSTeamPlayerItem"
TeamBattleCSStateProgress=_RM"teamBattleCS.component.TeamBattleCSStateProgress"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
LihuiSprite=_RU"lihui.LihuiSprite"
AUTO_NUM={50,10}
function ctor(a,b,c)
super.ctor(a,b)
a.autoChooseId=2
a:initPanel()
end
function initPanel(a)
if teamBattleCSProxy.tmpData.ret then
g.alertSuspend:showAlert(lang("translate_1963"))
return
end
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_main")
a:addWidget(a.panel)
a:initComp()
a:setDataToUI()
a:regNote()
end
function initComp(a)
a.closeBtn=a.panel:getUIByName("Button_close")
a.introBtn=a.panel:getUIByName("Button_intro")
a.rankList=a.panel:getUIByName("Button_rankList")
a.chatBtn=a.panel:getUIByName("Button_chat")
a.barrageBtn=a.panel:getUIByName("Button_danmu")
a.formationBtn=a.panel:getUIByName("Button_zhenrong")
a.teamListBtn=a.panel:getUIByName("Button_teamList")
a.teamListRedP=a.panel:getUIByName("Image_teamListRedP")
a.teamFormationBtn=a.panel:getUIByName("Button_teamFormation")
a.oneBtnInviteBtn=a.panel:getUIByName("Button_oneBtnInvite")
a.reportBtn=a.panel:getUIByName("Button_report")
a.createBtn=a.panel:getUIByName("Button_create")
a.matchBtn=a.panel:getUIByName("Button_match")
a.autoMatchBtn=a.panel:getUIByName("Button_autoMatch")
a.readyBtn=a.panel:getUIByName("Button_ready")
a.signUpBtn=a.panel:getUIByName("Button_signUp")
a.stateTimeImg=a.panel:getUIByName("Image_stateTime")
a.stateTimeLab=a.panel:getUIByName("Label_stateTime")
a.stateTimeDes=a.panel:getUIByName("Label_stateTimeDes")
a.sessLab=a.panel:getUIByName("Label_order")
a.orderImg=a.panel:getUIByName("Image_order")
a.matchNumLab=a.panel:getUIByName("Label_matchNum")
a.matchNumImg=a.panel:getUIByName("Image_matchNumBg")
a.autoChooseImg={}
a.autoChooseImg[1]=a.panel:getUIByName("Image_autoChooseNum1")
a.autoChooseImg[2]=a.panel:getUIByName("Image_autoChooseNum2")
a.panel:getUIByName("Label_autoChooseNum1"):setText(string.format(lang("translate_832"),AUTO_NUM[1]))
a.panel:getUIByName("Label_autoChooseNum2"):setText(string.format(lang("translate_832"),AUTO_NUM[2]))
a:chooseAutoNum(1)
a.tIconImg=a.panel:getUIByName("Image_teamIcon")
a.tNameLab=a.panel:getUIByName("Label_teamName")
a.heroPanel=a.panel:getUIByName("Panel_hero")
a.promotionBtn=a.panel:getUIByName("Button_goToPromotion")
a.teamBg=a.panel:getUIByName("Panel_2")
a.barrageBtn:setTouchEnabled(false)
local b={}
b[1]=a.createBtn
b[2]=a.readyBtn
b[3]=a.signUpBtn
b[4]=a.matchBtn
b[5]=a.promotionBtn
a.tabFuncBtn=b
a.lessTimer=LessTimeLabelAdapter:new()
a.lessTimer:regInfo(a.stateTimeLab,nil,nil,a.lessTimerComplete,a)
local c=teamBattleCSData.timeTb
a.timerTb={}
a.timerTb[teamBattleCSData.TIME_START]={txt=lang("translate_1964"),time=c[teamBattleCSData.TIME_START+1]}
a.timerTb[teamBattleCSData.TIME_SIGNUP]={txt=lang("translate_1965"),time=c[teamBattleCSData.TIME_SIGNUP+1]}
a.timerTb[teamBattleCSData.TIME_SIGNUP_END]={txt=lang("translate_1966"),time=c[teamBattleCSData.TIME_SIGNUP_END+1]}
a.timerTb[teamBattleCSData.TIME_SCORE]={txt=lang("translate_1967"),time=c[teamBattleCSData.TIME_SCORE+1]}
a.timerTb[teamBattleCSData.TIME_SCORE_END]={txt=lang("translate_1968"),time=c[teamBattleCSData.TIME_SCORE_END+2]}
a.timerTb[teamBattleCSData.TIME_PREPROMOTION]={txt=lang("translate_1968"),time=c[teamBattleCSData.TIME_SCORE_END+2]}
a.timerTb[teamBattleCSData.TIME_32TO16]={txt=lang("translate_1969"),time=c[teamBattleCSData.TIME_PROMOTION_END]}
a.timerTb[teamBattleCSData.TIME_16TO8]={txt=lang("translate_1969"),time=c[teamBattleCSData.TIME_PROMOTION_END]}
a.timerTb[teamBattleCSData.TIME_8TO4]={txt=lang("translate_1969"),time=c[teamBattleCSData.TIME_PROMOTION_END]}
a.timerTb[teamBattleCSData.TIME_4TO2]={txt=lang("translate_1969"),time=c[teamBattleCSData.TIME_PROMOTION_END]}
a.timerTb[teamBattleCSData.TIME_2TO1]={txt=lang("translate_1969"),time=c[teamBattleCSData.TIME_PROMOTION_END]}
a.timerTb[teamBattleCSData.TIME_PROMOTION_END]={txt=lang("translate_1970"),time=c[teamBattleCSData.TIME_END]}
a.stateProgress=TeamBattleCSStateProgress:new()
local d={}
local e={}
for f=1,6 do
d[f]=a.panel:getUIByName("Image_"..f)
end
for h=1,5 do
e[h]=a.panel:getUIByName("Label_desTime"..h)
end
a.stateProgress:regUI(d,e,a.panel:getUIByName("Image_point"),60)
a.stateProgress:setTimes()
local i={}
for j=1,3 do
local k={}
k.bg=a.panel:getUIByName("Image_order"..j)
k.add=a.panel:getUIByName("Image_add"..j)
k.item=TeamBattleCSTeamPlayerItem:new()
k.bg:addChild(k.item)
k.item:setPosition(ccp(-100,0))
table.insert(i,k)
end
a.teamMembers=i
a.panel:addEvent(a:createEventTab())
a.panel:addTouchBeginSoundMap(a:createSoundTab())
local l=function()
if not tolua.isnull(a.barrageBtn)then
a.barrageBtn:setTouchEnabled(true)
end
end
BarrageProxy:enterRoom(teamBattleCSProxy.barrageRoomId,l,true)
a.sessLab:setText(teamBattleCSProxy.sess)
g.util.addLabelStroke(a.tNameLab,ccc3(0x4d,0x00,0x00))
g.util.addLabelStroke(a.stateTimeLab,ccc3(0x4d,0x00,0x00))
g.util.addLabelStroke(a.stateTimeDes,ccc3(0x4d,0x00,0x00))
g.util.addLabelStroke(a.sessLab,ccc3(0x61,0x1b,0x02))
g.util.addLabelStroke(a.panel:getUIByName("Label_description"),ccc3(0x10,0x31,0x03))
g.util.addLabelStroke(a.panel:getUIByName("Label_autoChooseNum1"),ccc3(0x10,0x31,0x03))
g.util.addLabelStroke(a.panel:getUIByName("Label_autoChooseNum2"),ccc3(0x10,0x31,0x03))
end
_B(_M,"lessTimerComplete",2)
function startLessTimer(a,b,c)
local d=g.timeManager:getServerTime()
a.stateTimeDes:setText(b)
a.lessTimer:setLessTime(c-d)
a.stateTimeImg:setVisible(true)
end
function createEventTab(a)
local b
local c={}
c["Button_close"]=function()
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_LEAVE,function(b,c)a:close()end,nil)
end
c["Button_intro"]=function()
g.moduleManager.open(g.panelNameConst.introductionPanel,48)
end
c["Button_rankList"]=function()
teamBattleCSProxy:getRankList()
end
c["Button_chat"]=function()
g.moduleManager.open(g.panelNameConst.teamBattleCSSendMsgPanel)
end
c["Button_danmu"]=function()
g.moduleManager.open(g.panelNameConst.barragePanel,{roomId=teamBattleCSProxy.barrageRoomId})
end
c["Button_zhenrong"]=function()
g.moduleManager.open(g.sceneNameConst.formationScene,nil,true)
end
c["Button_teamList"]=function()
g.moduleManager.open(g.panelNameConst.teamBattleCSTeamListPanel)
end
c["Button_teamFormation"]=function()
teamBattleCSProxy:getTeamFormation()
end
c["Button_oneBtnInvite"]=function()
teamBattleCSProxy:oneBtnInvite()
end
c["Button_report"]=function()
teamBattleCSProxy:getReport()
end
c["Button_create"]=function()
teamBattleCSProxy:createTeam()
end
c["Button_match"]=function()
teamBattleCSProxy:match(false)
end
c["Button_autoMatch"]=function()
teamBattleCSProxy:setAutoNum(AUTO_NUM[a.autoChooseId])
teamBattleCSProxy:match(true)
end
c["Button_ready"]=function()
teamBattleCSProxy:ready()
end
c["Button_signUp"]=function()
local a=0
for b,c in ipairs(teamBattleCSProxy.team.va_member)do
if c.isleader==1 or c.isready==1 then
a=a+1
end
end
if a<3 then
g.alertSuspend:showAlert(lang("translate_1971"))
else
g.moduleManager.open(g.panelNameConst.teamBattleCSNamePanel)
end
end
c["Image_add1"]=function()
teamBattleCSProxy:getInviteList()
end
c["Image_add2"]=function()
teamBattleCSProxy:getInviteList()
end
c["Image_add3"]=function()
teamBattleCSProxy:getInviteList()
end
c["Button_goToPromotion"]=function()
teamBattleCSProxy:getPromotionInfo()
end
c["Panel_autoChoose1"]=function()
a:chooseAutoNum(1)
end
c["Panel_autoChoose2"]=function()
a:chooseAutoNum(2)
end
return c
end
function createSoundTab(a)
local b={}
b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_intro"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_rankList"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_chat"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_danmu"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhenrong"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_teamList"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_teamFormation"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_oneBtnInvite"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_report"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_create"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_match"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_autoMatch"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_ready"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_signUp"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_goToPromotion"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_autoChoose1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_autoChoose2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function setFuncBtn(a,b)
for c=1,#a.tabFuncBtn do
a.tabFuncBtn[c]:setVisible(false)
end
if b~=0 then
a.tabFuncBtn[b]:setVisible(true)
end
end
function setDataToUI(a)
local b=false
if teamBattleCSProxy.team then
if not tolua.isnull(a.orderImg)then
a.orderImg:setVisible(false)
end
if a.majorArm then
a.majorArm:setVisible(false)
end
a.teamBg:setVisible(true)
a:refreshTeamMem(teamBattleCSProxy.team.va_member)
if teamBattleCSProxy.team.name then
a.teamFormationBtn:setVisible(true)
a.tIconImg:setVisible(true)
a.tIconImg:loadTexture(teamBattleCSProxy:getTeamIconById(teamBattleCSProxy.team.team_icon))
a.tNameLab:setText(teamBattleCSProxy.team.name)
if teamBattleCSProxy.timeState==teamBattleCSData.TIME_SIGNUP then
a:setFuncBtn(3)
a.signUpBtn:setTouchEnabled(false)
g.util:shader(a.signUpBtn,1,true)
elseif teamBattleCSProxy.timeState==teamBattleCSData.TIME_SCORE then
b=true
if teamBattleCSProxy:getMyData().isleader==1 then
a:setFuncBtn(4)
else
a:setFuncBtn(0)
end
elseif teamBattleCSProxy.timeState>=teamBattleCSData.TIME_PREPROMOTION and teamBattleCSProxy.timeState<teamBattleCSData.TIME_END then
a:setFuncBtn(5)
else
a:setFuncBtn(0)
end
else
a.teamFormationBtn:setVisible(false)
a.tIconImg:setVisible(false)
local c=teamBattleCSProxy:getMyData()
if teamBattleCSProxy.timeState==teamBattleCSData.TIME_SIGNUP then
if c.isleader==1 then
a:setFuncBtn(3)
else
a:setFuncBtn(2)
if c.isready==1 then
a.readyBtn:setTitleText(lang("ui_3293"))
else
a.readyBtn:setTitleText(lang("ui_1548"))
end
end
else
a:setFuncBtn(0)
end
end
else
if not tolua.isnull(a.orderImg)then
a.orderImg:setVisible(true)
end
a.teamFormationBtn:setVisible(false)
a.tIconImg:setVisible(false)
a.teamBg:setVisible(false)
a:addMajorArm()
if teamBattleCSProxy.timeState==teamBattleCSData.TIME_SIGNUP then
a:setFuncBtn(1)
elseif teamBattleCSProxy.timeState>=teamBattleCSData.TIME_PREPROMOTION and teamBattleCSProxy.timeState<teamBattleCSData.TIME_END then
a:setFuncBtn(5)
else
a:setFuncBtn(0)
end
end
a.matchNumImg:setVisible(b)
if b then
a:refreshMatchNum()
end
a.stateProgress:setState(teamBattleCSProxy.timeState)
a:refreshInvite()
local d=a.timerTb[teamBattleCSProxy.timeState]
if d then
a:startLessTimer(d.txt,d.time)
else
a.stateTimeImg:setVisible(false)
end
end
function refreshMatchNum(a)
a.matchNumLab:setText(g.databaseManager.teamBattleCSConfigRD:getRowById(1).match_limit-teamBattleCSProxy.match_num)
end
function refreshInvite(a)
local b=false
if teamBattleCSProxy.timeState==teamBattleCSData.TIME_SIGNUP and teamBattleCSProxy.team and not teamBattleCSProxy.team.name then
local c=teamBattleCSProxy:getMyData()
if c.isleader==1 then
a.oneBtnInviteBtn:setVisible(true)
else
a.oneBtnInviteBtn:setVisible(false)
end
b=true
else
a.oneBtnInviteBtn:setVisible(false)
b=false
end
if teamBattleCSProxy.timeState==teamBattleCSData.TIME_SIGNUP and not teamBattleCSProxy.team then
b=true
end
a.teamListBtn:setVisible(b)
if b then
if#teamBattleCSData.invitedTb>0 then
a.teamListRedP:setVisible(true)
else
a.teamListRedP:setVisible(false)
end
end
end
function refreshTeamMem(a,b)
for c=1,3 do
local d=b[c]
local e=a.teamMembers[c]
if d then
e.add:setVisible(false)
e.item:setVisible(true)
else
e.add:setVisible(true)
e.item:setVisible(false)
end
e.item:setData(d,c,a)
end
end
_B(_M,"addMajorArm",6059,"chooseAutoNum",4397)
function getName(a)return g.panelNameConst.teamBattleCSPanel end
function backPanel(a)super.backPanel(a)BarrageProxy:showBarrageLayer(true)end
function clear(a)
a:removeNote()
a.lessTimer:dispose()
BarrageProxy:leaveRoom()
if a.majorArm then
a.majorArm:dispose()
end
teamBattleCSProxy:leave()
super.clear(a)
end
_B(_M,"playChat",3121)
function regNote(a)
regNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_CHAT,a.playChat,a)
regNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_PANEL,a.setDataToUI,a)
regNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_TIME_STATE_CHG,a.setDataToUI,a)
regNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_TEAM_LIST,a.refreshInvite,a)
regNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_MATCH_NUM,a.refreshMatchNum,a)
end
function removeNote(a)
removeNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_CHAT,a)
removeNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_PANEL,a)
removeNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_TIME_STATE_CHG,a)
removeNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_TEAM_LIST,a)
removeNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_MATCH_NUM,a)
end end)
_R("game/modules/teamBattleCS/TeamBattleCSPreFightPanel",function()return function(...)
module(...,seeall("ui.BasePanel"),package.seeall)teamBattleCSProxy=require("game.modules.teamBattleCS.TeamBattleCSProxy"):ins()
teamBattleCSData=g.mainData.teamBattleCSData ListViewWithBaseCellAdapter=require("ui.ListViewWithBaseCellAdapter")
TeamBattleCSZhuWeiItem=require("game.modules.teamBattleCS.component.TeamBattleCSZhuWeiItem")TabButtonList=require("ui.TabButtonList")
HeadIcon=require("ui.headIcon.headIcon")FAKE_TEAM={}FAKE_TEAM[1]={name="239",server_id=90030001,
fight_force=1800,team_icon=2,va_member={{name=lang("translate_1926"),utid=14,dress_id=6,quality=6,},{name=lang("translate_1927"),
utid=13,dress_id=6,quality=6,},{name=lang("translate_1928"),utid=13,dress_id=2,quality=6,},}}FAKE_TEAM[2]={
name=lang("translate_1929"),server_id=90030001,fight_force=1800,team_icon=1,va_member={{name=lang("translate_1930"),
utid=14,dress_id=11,quality=6,},{name=lang("translate_1931"),utid=14,dress_id=7,quality=6,},{name=lang("translate_1932"),
utid=13,dress_id=6,quality=6,},}}FAKE_TEAM[3]={name=lang("translate_1933"),server_id=90030001,fight_force=1800,
team_icon=7,va_member={{name=lang("translate_1934"),utid=14,dress_id=2,quality=6,},{name=lang("translate_1935"),
utid=11,dress_id=2,quality=6,},{name=lang("translate_1936"),utid=11,dress_id=7,quality=6,},}}FAKE_TEAM[4]={
name=lang("translate_1937"),server_id=90030001,fight_force=1800,team_icon=6,va_member={{name=lang("translate_1938"),
utid=14,dress_id=11,quality=6,},{name=lang("translate_1939"),utid=14,dress_id=7,quality=6,},{name=lang("translate_1940"),
utid=14,dress_id=2,quality=6,},}}FAKE_TEAM[5]={name=lang("translate_1927"),server_id=90030001,fight_force=1800,
team_icon=4,va_member={{name=lang("translate_1941"),utid=13,dress_id=2,quality=6,},{name=lang("translate_1942"),
utid=13,dress_id=7,quality=6,},{name=lang("translate_1943"),utid=13,dress_id=11,quality=6,},}}FAKE_TEAM[6]={
name=lang("translate_1944"),server_id=90030001,fight_force=1800,team_icon=3,va_member={{name=lang("translate_1945"),
utid=11,dress_id=7,quality=6,},{name=lang("translate_1946"),utid=14,dress_id=2,quality=6,},{name=lang("translate_1947"),
utid=13,dress_id=2,quality=6,},}}FAKE_TEAM[7]={name=lang("translate_1948"),server_id=90030001,fight_force=1800,
team_icon=8,va_member={{name=lang("translate_1949"),utid=14,dress_id=2,quality=6,},{name=lang("translate_1950"),
utid=14,dress_id=7,quality=6,},{name=lang("translate_1951"),utid=13,dress_id=2,quality=6,},}}FAKE_TEAM[8]={
name=lang("translate_1952"),server_id=90030001,fight_force=1800,team_icon=3,va_member={{name=lang("translate_1952"),
utid=14,dress_id=2,quality=6,},{name=lang("translate_1953"),utid=14,dress_id=2,quality=6,},{name=lang("translate_1954"),
utid=13,dress_id=7,quality=6,},}}FAKE_TEAM[9]={name=lang("translate_1955"),server_id=90030001,fight_force=1800,
team_icon=2,va_member={{name=lang("translate_1955"),utid=13,dress_id=23,quality=6,},{name=lang("translate_1956"),
utid=14,dress_id=6,quality=6,},{name=lang("translate_1957"),utid=13,dress_id=5,quality=6,},}}FAKE_TEAM[10]={
name=lang("translate_1958"),server_id=90030001,fight_force=1800,team_icon=6,va_member={{name=lang("translate_1959"),
utid=13,dress_id=11,quality=6,},{name=lang("translate_1960"),utid=14,dress_id=7,quality=6,},{name=lang("translate_1961"),
utid=13,dress_id=2,quality=6,},}}
function ctor(self,options,data)super.ctor(self,options)self.initData=data self:initPanel()end
function initPanel(self)self.panel=g.baseJsonUI:new("UI_CSTeamBattle_mate")self:addWidget(self.panel)self:initComp()
self:setDataToUI()end function initComp(self)self.cancelBtn=self.panel:getUIByName("Button_cancel")self.timeLab=self.panel:getUIByName("Label_time")
local teamComp1={}local teamComp2={}local heads={}local headIcons={}for i=1,3 do heads[i]=self.panel:getUIByName("Image_headMy"..i)
headIcons[i]=HeadIcon:new()heads[i]:addChild(headIcons[i])end teamComp1 .headIcons=headIcons teamComp1 .heads=heads
teamComp1 .name=self.panel:getUIByName("Label_name1")teamComp1 .fcLab=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
self.panel:getUIByName("Panel_zhanli1"):addChild(teamComp1 .fcLab)teamComp1 .teamIconImg=self.panel:getUIByName("Image_teamIcon1")
self.teamComp1=teamComp1 local heads={}local headIcons={}for i=1,3 do heads[i]=self.panel:getUIByName("Image_headMate"..i)
headIcons[i]=HeadIcon:new()heads[i]:addChild(headIcons[i])end teamComp2 .headIcons=headIcons teamComp2 .heads=heads
teamComp2 .name=self.panel:getUIByName("Label_name2")teamComp2 .fcLab=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
self.panel:getUIByName("Panel_zhanli2"):addChild(teamComp2 .fcLab)teamComp2 .teamIconImg=self.panel:getUIByName("Image_teamIcon2")
self.teamComp2=teamComp2 g.util.addLabelStroke(teamComp1 .name,ccc3(0x4d,0x00,0x00))g.util.addLabelStroke(teamComp2 .name,ccc3(0x4d,0x00,0x00))
self.panel:addEvent(self:createEventTab())self.panel:addTouchBeginSoundMap(self:createSoundTab())end
function setDataToUI(self)if teamBattleCSProxy.isAutoMatch then self.cancelBtn:setVisible(true)else self.cancelBtn:setVisible(false)
end local data=self.initData self.myFC=teamBattleCSProxy.team.fight_force self.time=data.time self.count=0
self.timer1=g.timerManager:addTimer(1,self.timerHandler,nil,self.time,self)self:setDataToComp(self.teamComp1,teamBattleCSProxy.team)
self.timeLab:setText(string.format("%ds",self.count))self:refreshFakeTeam2()end
function timerHandler(self)self.count=self.count+1 self.timeLab:setText(string.format("%ds",self.count))
if self.count>=self.time then self:setDataToComp(self.teamComp2,teamBattleCSProxy.tmpData.team)g.alertSuspend:showAlert(lang("translate_1962"))
AudioEngine.playEffectByID(428)local callback=function(...)local cb=self.initData and self.initData.cb
self:close()if type(cb)=="function"then cb()end end self.timer2=g.timerManager:addTimer(3,nil,callback,1,nil)
else self:refreshFakeTeam2()end end
function refreshFakeTeam2(self)local fakeTeam=FAKE_TEAM[math.random(10)]fakeTeam.fight_force=math.ceil(self.myFC*(1+(math.random(40)-20)/100))
for i=1,3 do fakeTeam.va_member[i].quality=4+math.random(2)end self:setDataToComp(self.teamComp2,fakeTeam)
end function setDataToComp(self,comp,data)local memData=data.va_member for i=1,3 do local tData=memData[i]
local data={utid=tData.utid,size=80,quality=tData.quality,fashionId=tData.dress_id,}comp.headIcons[i]:setData(data)
end comp.name:setText(string.format("%s.S%d",data.name,data.server_id%10000))comp.fcLab:setText(data.fight_force)
comp.teamIconImg:loadTexture(teamBattleCSProxy:getTeamIconById(data.team_icon))end
function createEventTab(self)local tab={}tab["Button_cancel"]=function()teamBattleCSProxy.isAutoMatch=false
self.cancelBtn:setVisible(false)end return tab end
function createSoundTab(self)local tab={}tab["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_BACK return tab
end function getName(self)return g.panelNameConst.teamBattleCSPreFightPanel end
function clear(self)for i=1,3 do self.teamComp1 .headIcons[i]:dispose()self.teamComp2 .headIcons[i]:dispose()
end g.timerManager:removeTimer(self.timer1)self.timer1=nil g.timerManager:removeTimer(self.timer2)self.timer2=nil
super.clear(self)end
end end,true)
_R("game/modules/teamBattleCS/TeamBattleCSPromotionPanel",function(...) module(...,_SU"BasePanel",_PS)
teamBattleCSData=g.mainData.teamBattleCSData
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
TeamBattleCSPromotionItem=_RM"teamBattleCS.component.TeamBattleCSPromotionItem"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
TabButtonList=_RU"TabButtonList"
UIEffectUtil=_RU"UIEffectUtil"
LINE_IMAGE_URL={"jsonUI/publicSource/line/public_line_legend_light1.png","jsonUI/publicSource/line/public_line_legend_light2.png","jsonUI/publicSource/line/public_line_legend_light3.png"}
LINE_IMAGE_GRAY_URL={"jsonUI/publicSource/line/public_line_legend_hui1.png","jsonUI/publicSource/line/public_line_legend_hui2.png","jsonUI/publicSource/line/public_line_legend_hui3.png"}
LINE_IMAGE={}
LINE_IMAGE[1]=LINE_IMAGE_URL
LINE_IMAGE[0]=LINE_IMAGE_GRAY_URL
TIME_CONST={}
TIME_CONST[teamBattleCSData.TIME_32TO16]=lang("ui_2448")
TIME_CONST[teamBattleCSData.TIME_16TO8]=lang("ui_1619")
TIME_CONST[teamBattleCSData.TIME_8TO4]=lang("translate_123")
TIME_CONST[teamBattleCSData.TIME_4TO2]=lang("ui_4856")
TIME_CONST[teamBattleCSData.TIME_2TO1]=lang("translate_1475")
TIME_CONST[teamBattleCSData.TIME_PROMOTION_END]=lang("translate_1914")
_B(_M,"ctor",3418,"initPanel",4149)
function initComp(a)
a.bgPnl=a.panel:getUIByName("Panel_bg")
a.timeLab=a.panel:getUIByName("Label_time")
a.timeDesLab=a.panel:getUIByName("Label_timeDes")
a.fightDesLab=a.panel:getUIByName("Label_fightDes")
a.zhuweiBtn=a.panel:getUIByName("Button_zhuwei")
a.zhuweiRedP=a.panel:getUIByName("Image_zhuweiRedP")
a.groupPnl=a.panel:getUIByName("Panel_group")
a.groupBtn1=a.panel:getUIByName("Button_group1")
a.groupBtn2=a.panel:getUIByName("Button_group2")
a.groupBtn3=a.panel:getUIByName("Button_group3")
a.groupBtn4=a.panel:getUIByName("Button_group4")
a.showBtn=a.panel:getUIByName("Button_huigu")
a.sessLab=a.panel:getUIByName("Label_order")
a.textBgImg=a.panel:getUIByName("Image_smallBg")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.roundTimer=LessTimeLabelAdapter:new()
a.roundTimer:regInfo(a.timeLab,nil,nil,a.lessTimerComplete,a)
a.matchComp1=g.baseJsonUI:new("UI_CSTeamBattle_promotion32qiang_cell")
a.bgPnl:addChild(a.matchComp1)
a.matchComp2=g.baseJsonUI:new("UI_CSTeamBattle_promotion4qiang_cell")
a.bgPnl:addChild(a.matchComp2)
a.playerUIList={{},{}}
a.reportUIList={{},{}}
a.lineUIList={{},{}}
for b=1,7 do
a.reportUIList[1][b]=a.matchComp1:getUIByName("Button_zhankuang"..b)
end
for c=1,3 do
a.reportUIList[2][c]=a.matchComp2:getUIByName("Button_zhankuang"..c)
end
for d=1,11 do
a.playerUIList[1][d]=TeamBattleCSPromotionItem:new(1)
a.matchComp1:getUIByName("Image_photo_frame"..d):addChild(a.playerUIList[1][d],1)
end
for e=1,5 do
a.playerUIList[2][e]=TeamBattleCSPromotionItem:new(2)
a.matchComp2:getUIByName("Image_photo_frame"..e):addChild(a.playerUIList[2][e],1)
end
for f=1,14 do
a.lineUIList[1][f]=a.matchComp1:getUIByName("Image_line"..f)
end
for h=1,6 do
a.lineUIList[2][h]=a.matchComp2:getUIByName("Image_line"..h)
end
UIEffectUtil:playArmature("qunxiongzhengbaTX_guanjun_1",nil,ccp(0,0),0,a.matchComp1:getUIByName("Image_photo_frame11"))
UIEffectUtil:playArmature("qunxiongzhengbaTX_guanjun_2",nil,ccp(0,0),0,a.matchComp2:getUIByName("Image_photo_frame5"))
g.util.addLabelStroke(a.sessLab,ccc3(0x61,0x1b,0x02))
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local i={}
i[a.groupBtn1]=function()a:tabsBtnHandler(1)end
i[a.groupBtn2]=function()a:tabsBtnHandler(2)end
i[a.groupBtn3]=function()a:tabsBtnHandler(3)end
i[a.groupBtn4]=function()a:tabsBtnHandler(4)end
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtons(i)
a.tabButtons:setDefaultSelect(a.groupBtn1)
a:tabsBtnHandler(1)
local j={}
for k=1,7 do
j["Button_zhankuang"..k]=
function()
a:checkReportHandler(1,k)
end
end
a.matchComp1:addEvent(j)
local l={}
for m=1,7 do
l["Button_zhankuang"..m]=g.soundConst.SOUND_UI_NORMAL_CLICK
end
a.matchComp1:addTouchBeginSoundMap(l)
local n={}
for o=1,3 do
n["Button_zhankuang"..o]=
function()
a:checkReportHandler(2,o)
end
end
a.matchComp2:addEvent(n)
local p={}
for q=1,3 do
p["Button_zhankuang"..q]=g.soundConst.SOUND_UI_NORMAL_CLICK
end
a.matchComp2:addTouchBeginSoundMap(p)
a.sessLab:setText(teamBattleCSProxy.sess)
end
function lessTimerComplete(a)
a.timeRound=a.timeRound+1
if a.timeRound<7 then
local b=teamBattleCSData.PROMOTION_TIME
local c=g.timeManager:getServerTime()
local d=teamBattleCSData.timeTb[teamBattleCSProxy.timeState]+a.timeRound*b-c
a.roundTimer:setLessTime(d)
else
a.roundTimer:regInfo(a.timeLab)
local e=g.timeManager:getServerTime()
local f=teamBattleCSData.timeTb[teamBattleCSProxy.timeState+1]-e
a.roundTimer:setLessTime(f)
end
a:refreshTimeRound()
end
function startTimer(a)
local b
a.timeRound,b=teamBattleCSProxy:getTimeRound()
if a.timeRound~=0 then
a.roundTimer:regInfo(a.timeLab,nil,nil,a.lessTimerComplete,a)
a.roundTimer:setLessTime(b)
end
end
_B(_M,"checkReportHandler",7110,"tabsBtnHandler",1249,"createTabEvent",5562,"createTabSound",4387)
function refreshPlayerData(a)
if teamBattleCSProxy.timeState<=teamBattleCSData.TIME_32TO16 then
a.groupPnl:setVisible(true)
a.matchComp1:setVisible(true)
a.matchComp2:setVisible(false)
for b=1,8 do
a.playerUIList[1][b]:setData(1,8*(a.tabIndex-1)+b)
end
elseif teamBattleCSProxy.timeState==teamBattleCSData.TIME_16TO8 then
a.groupPnl:setVisible(true)
a.matchComp1:setVisible(true)
a.matchComp2:setVisible(false)
for c=1,8 do
a.playerUIList[1][c]:setData(1,8*(a.tabIndex-1)+c)
end
if teamBattleCSProxy.promotionList[1][1]then
for d=1,8 do
a.lineUIList[1][d]:loadTexture(LINE_IMAGE[teamBattleCSProxy.promotionList[1][1][8*(a.tabIndex-1)+d]or 0][1])
end
end
elseif teamBattleCSProxy.timeState==teamBattleCSData.TIME_8TO4 then
a.groupPnl:setVisible(true)
a.matchComp1:setVisible(true)
a.matchComp2:setVisible(false)
for e=1,8 do
a.playerUIList[1][e]:setData(1,8*(a.tabIndex-1)+e)
end
if teamBattleCSProxy.promotionList[1][1]then
for f=1,8 do
a.lineUIList[1][f]:loadTexture(LINE_IMAGE[teamBattleCSProxy.promotionList[1][1][8*(a.tabIndex-1)+f]or 0][1])
end
end
if teamBattleCSProxy.promotionList[1][2]then
for g=1,4 do
a.lineUIList[1][8+g]:loadTexture(LINE_IMAGE[teamBattleCSProxy.promotionList[1][2][4*(a.tabIndex-1)+g]or 0][2])
end
end
for h=1,2 do
a.playerUIList[1][8+h]:setData(3,2*(a.tabIndex-1)+h)
end
elseif teamBattleCSProxy.timeState==teamBattleCSData.TIME_4TO2 then
a.groupPnl:setVisible(false)
a.matchComp1:setVisible(false)
a.matchComp2:setVisible(true)
for i=1,4 do
a.playerUIList[2][i]:setData(4,i)
end
elseif teamBattleCSProxy.timeState==teamBattleCSData.TIME_2TO1 then
a.groupPnl:setVisible(false)
a.matchComp1:setVisible(false)
a.matchComp2:setVisible(true)
for j=1,4 do
a.playerUIList[2][j]:setData(4,j)
end
if teamBattleCSProxy.promotionList[2][4]then
for k=1,4 do
a.lineUIList[2][k]:loadTexture(LINE_IMAGE[teamBattleCSProxy.promotionList[2][4][k]or 0][2])
end
end
elseif teamBattleCSProxy.timeState>teamBattleCSData.TIME_2TO1 then
a.groupPnl:setVisible(false)
a.matchComp1:setVisible(false)
a.matchComp2:setVisible(true)
for l=1,4 do
a.playerUIList[2][l]:setData(4,l)
end
if teamBattleCSProxy.promotionList[2][4]then
for m=1,4 do
a.lineUIList[2][m]:loadTexture(LINE_IMAGE[teamBattleCSProxy.promotionList[2][4][m]or 0][2])
end
end
for n=1,1 do
a.playerUIList[2][4+n]:setData(6,n)
end
if teamBattleCSProxy.promotionList[2][5]then
for o=1,2 do
a.lineUIList[2][4+o]:loadTexture(LINE_IMAGE[teamBattleCSProxy.promotionList[2][5][o]or 0][3])
end
end
end
a:refreshTimeRound()
end
function setDataToUI(a)a:startTimer()a:refreshPlayerData()end
function refreshZhuWeiRedP(a)
if a.isZhuWeiShow then
if teamBattleCSProxy:checkZhuWeiRedP()then
a.zhuweiRedP:setVisible(true)
else
a.zhuweiRedP:setVisible(false)
end
end
end
function refreshTimeRound(a)
local b=false
local c
if teamBattleCSProxy.timeState<teamBattleCSData.TIME_4TO2 then
c=false
else
c=true
end
if a.timeRound==0 then
a.textBgImg:setVisible(false)
else
a.textBgImg:setVisible(true)
if a.timeRound==5 then
if teamBattleCSProxy.pRound==a.timeRound then
a.timeLab:setVisible(true)
a.fightDesLab:setVisible(false)
a.timeDesLab:setText(lang("translate_2013"))
b=true
else
a.timeLab:setVisible(false)
a.fightDesLab:setVisible(true)
end
elseif a.timeRound==6 then
a.timeLab:setVisible(true)
a.fightDesLab:setVisible(false)
a.timeDesLab:setText(lang("translate_2014"))
b=true
elseif a.timeRound==7 then
a.timeLab:setVisible(true)
a.fightDesLab:setVisible(false)
if TIME_CONST[teamBattleCSProxy.timeState]then
a.timeDesLab:setText(string.format(lang("translate_2015"),TIME_CONST[teamBattleCSProxy.timeState+1]))
else
a.timeDesLab:setText("")
end
b=true
else
if teamBattleCSProxy.pRound==a.timeRound then
a.timeLab:setVisible(true)
a.fightDesLab:setVisible(false)
a.timeDesLab:setText(string.format(lang("translate_2016"),a.timeRound+1))
else
a.timeLab:setVisible(false)
a.fightDesLab:setVisible(true)
end
end
end
if b then
if teamBattleCSProxy.timeState==teamBattleCSData.TIME_32TO16 then
if teamBattleCSProxy.promotionList[1][1]then
for d=1,8 do
a.lineUIList[1][d]:loadTexture(LINE_IMAGE[teamBattleCSProxy.promotionList[1][1][8*(a.tabIndex-1)+d]or 0][1])
end
end
elseif teamBattleCSProxy.timeState==teamBattleCSData.TIME_16TO8 then
for e=1,2 do
a.playerUIList[1][8+e]:setData(3,2*(a.tabIndex-1)+e)
end
if teamBattleCSProxy.promotionList[1][2]then
for f=1,4 do
a.lineUIList[1][8+f]:loadTexture(LINE_IMAGE[teamBattleCSProxy.promotionList[1][2][4*(a.tabIndex-1)+f]or 0][2])
end
end
elseif teamBattleCSProxy.timeState==teamBattleCSData.TIME_8TO4 then
c=true
a.groupPnl:setVisible(false)
a.matchComp1:setVisible(false)
a.matchComp2:setVisible(true)
for g=1,4 do
a.playerUIList[2][g]:setData(4,g)
end
elseif teamBattleCSProxy.timeState==teamBattleCSData.TIME_4TO2 then
if teamBattleCSProxy.promotionList[2][4]then
for h=1,4 do
a.lineUIList[2][h]:loadTexture(LINE_IMAGE[teamBattleCSProxy.promotionList[2][4][h]or 0][2])
end
end
elseif teamBattleCSProxy.timeState==teamBattleCSData.TIME_2TO1 then
for i=1,1 do
a.playerUIList[2][4+i]:setData(6,i)
end
if teamBattleCSProxy.promotionList[2][5]then
for j=1,2 do
a.lineUIList[2][4+j]:loadTexture(LINE_IMAGE[teamBattleCSProxy.promotionList[2][5][j]or 0][3])
end
end
end
end
if teamBattleCSProxy.timeState<teamBattleCSData.TIME_PREPROMOTION or teamBattleCSProxy.timeState>teamBattleCSData.TIME_2TO1 then
a.zhuweiBtn:setVisible(false)
a.isZhuWeiShow=false
else
a.zhuweiBtn:setVisible(true)
a.isZhuWeiShow=true
a:refreshZhuWeiRedP()
end
a.showBtn:setVisible(c)
end
function getName(a)return g.panelNameConst.teamBattleCSPromotionPanel end
function clear(a)
a:removeNote()
a.roundTimer:dispose()
a:removeRes()
teamBattleCSProxy:leavePromotion()
super.clear(a)
end
function regNote(a)
regNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_TIME_STATE_CHG,a.setDataToUI,a)
regNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_PROMOTION_PANEL,a.setDataToUI,a)
regNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_ON_SHUWEI,a.refreshZhuWeiRedP,a)
end
function removeNote(a)
removeNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_TIME_STATE_CHG,a)
removeNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_PROMOTION_PANEL,a)
removeNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_ON_SHUWEI,a)
end
_B(_M,"removeRes",1707,"loadRes",1700) end)
_R("game/modules/teamBattleCS/TeamBattleCSPromotionShowPanel",function(...) module(...,_SU"BasePanel",_PS)
teamBattleCSData=g.mainData.teamBattleCSData
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
TeamBattleCSPromotionItem=_RM"teamBattleCS.component.TeamBattleCSPromotionItem"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
TabButtonList=_RU"TabButtonList"
UIEffectUtil=_RU"UIEffectUtil"
LINE_IMAGE_URL={"jsonUI/publicSource/line/public_line_legend_light1.png","jsonUI/publicSource/line/public_line_legend_light2.png","jsonUI/publicSource/line/public_line_legend_light3.png"}
LINE_IMAGE_GRAY_URL={"jsonUI/publicSource/line/public_line_legend_hui1.png","jsonUI/publicSource/line/public_line_legend_hui2.png","jsonUI/publicSource/line/public_line_legend_hui3.png"}
LINE_IMAGE={}
LINE_IMAGE[1]=LINE_IMAGE_URL
LINE_IMAGE[0]=LINE_IMAGE_GRAY_URL
TIME_CONST={}
TIME_CONST[teamBattleCSData.TIME_32TO16]=lang("translate_2017")
TIME_CONST[teamBattleCSData.TIME_16TO8]=lang("translate_2018")
TIME_CONST[teamBattleCSData.TIME_8TO4]=lang("translate_2019")
TIME_CONST[teamBattleCSData.TIME_4TO2]=lang("ui_4856")
TIME_CONST[teamBattleCSData.TIME_2TO1]=lang("translate_1475")
TIME_CONST[teamBattleCSData.TIME_PROMOTION_END]=lang("translate_1914")
_B(_M,"ctor",3418,"initPanel",4149,"initComp",8433,"checkReportHandler",7110,"tabsBtnHandler",1249,"createTabEvent",5562,"createTabSound",4387)
function refreshPlayerData(a)
a.groupPnl:setVisible(true)
a.matchComp1:setVisible(true)
a.matchComp2:setVisible(false)
for b=1,8 do
a.playerUIList[1][b]:setData(1,8*(a.tabIndex-1)+b)
end
if teamBattleCSProxy.promotionList[1][1]then
for c=1,8 do
a.lineUIList[1][c]:loadTexture(LINE_IMAGE[teamBattleCSProxy.promotionList[1][1][8*(a.tabIndex-1)+c]or 0][1])
end
end
if teamBattleCSProxy.promotionList[1][2]then
for d=1,4 do
a.lineUIList[1][8+d]:loadTexture(LINE_IMAGE[teamBattleCSProxy.promotionList[1][2][4*(a.tabIndex-1)+d]or 0][2])
end
end
for e=1,2 do
a.playerUIList[1][8+e]:setData(3,2*(a.tabIndex-1)+e)
end
a:refreshTimeRound()
end
function setDataToUI(a)
a:refreshPlayerData()
a.zhuweiBtn:setVisible(false)
a.showBtn:setVisible(false)
end
function refreshTimeRound(a)
a.textBgImg:setVisible(false)
for b=1,1 do
a.playerUIList[1][10+b]:setData(4,(a.tabIndex-1)+b)
end
if teamBattleCSProxy.promotionList[1][3]then
for c=1,2 do
a.lineUIList[1][12+c]:loadTexture(LINE_IMAGE[teamBattleCSProxy.promotionList[1][3][2*(a.tabIndex-1)+c]or 0][3])
end
end
end
function getName(a)return g.panelNameConst.teamBattleCSPromotionShowPanel end
_B(_M,"clear",1679,"regNote",2,"removeNote",2,"removeRes",1707,"loadRes",1700) end)
_R("game/modules/teamBattleCS/TeamBattleCSPromotionWinerShowPanel",function(...) module(...,_SU"BasePanel",_PS)
teamBattleCSData=g.mainData.teamBattleCSData
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
TeamBattleCSPromotionItem=_RM"teamBattleCS.component.TeamBattleCSPromotionItem"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
TabButtonList=_RU"TabButtonList"
UIEffectUtil=_RU"UIEffectUtil"
LINE_IMAGE_URL={"jsonUI/publicSource/line/public_line_legend_light1.png","jsonUI/publicSource/line/public_line_legend_light2.png","jsonUI/publicSource/line/public_line_legend_light3.png"}
LINE_IMAGE_GRAY_URL={"jsonUI/publicSource/line/public_line_legend_hui1.png","jsonUI/publicSource/line/public_line_legend_hui2.png","jsonUI/publicSource/line/public_line_legend_hui3.png"}
LINE_IMAGE={}
LINE_IMAGE[1]=LINE_IMAGE_URL
LINE_IMAGE[0]=LINE_IMAGE_GRAY_URL
TIME_CONST={}
TIME_CONST[teamBattleCSData.TIME_32TO16]=lang("ui_2448")
TIME_CONST[teamBattleCSData.TIME_16TO8]=lang("ui_1619")
TIME_CONST[teamBattleCSData.TIME_8TO4]=lang("translate_123")
TIME_CONST[teamBattleCSData.TIME_4TO2]=lang("ui_4856")
TIME_CONST[teamBattleCSData.TIME_2TO1]=lang("translate_1475")
TIME_CONST[teamBattleCSData.TIME_PROMOTION_END]=lang("translate_1914")
_B(_M,"ctor",3418,"initPanel",4149,"initComp",8433,"checkReportHandler",7110,"tabsBtnHandler",1249,"createTabEvent",5562,"createTabSound",4387)
function refreshPlayerData(a)
a.groupPnl:setVisible(false)
a.matchComp1:setVisible(false)
a.matchComp2:setVisible(true)
for b=1,4 do
a.playerUIList[2][b]:setData(4,b)
end
if teamBattleCSProxy.promotionList[2][4]then
for c=1,4 do
a.lineUIList[2][c]:loadTexture(LINE_IMAGE[teamBattleCSProxy.promotionList[2][4][c]or 0][2])
end
end
for d=1,1 do
a.playerUIList[2][4+d]:setData(6,d)
end
if teamBattleCSProxy.promotionList[2][5]then
for e=1,2 do
a.lineUIList[2][4+e]:loadTexture(LINE_IMAGE[teamBattleCSProxy.promotionList[2][5][e]or 0][3])
end
end
a:refreshTimeRound()
end
function setDataToUI(a)a:refreshPlayerData()a.showBtn:setVisible(true)end
function refreshTimeRound(a)
a.textBgImg:setVisible(false)
a.zhuweiBtn:setVisible(false)
a.isZhuWeiShow=false
end
function getName(a)return g.panelNameConst.teamBattleCSPromotionWinerShowPanel end
_B(_M,"clear",1679,"regNote",2,"removeNote",2,"removeRes",1707,"loadRes",1700) end)
_R("game/modules/teamBattleCS/TeamBattleCSProxy",function()return function(...) module(...,_SC"BaseProxy",_PS)
_ins=nil
FOUR_WINER_STATE=4
FightProxy=require("game.battle.fight.FightProxy"):ins()
FormationProxy=_RM("formation.FormationProxy"):ins()
teamBattleCSData=g.mainData.teamBattleCSData
teamBattleCSReportProxy=_RM("teamBattleCS.fight.TeamBattleCSReportProxy"):ins()
HeroFormationInfo=_RS"heroOther.HeroFormationInfo"
CHAT_CD=3
POS_LIST={3,6,9,2,5,8}
D_POS_LIST={}
for k,v in ipairs(POS_LIST)do
D_POS_LIST[v]=k
end
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.tmpData={}
a.inviteList={}
a.msgCDEnd=0
a.openSign="data_empty"
end
function _moduleRequestMethodName(a)return g.netConst.CS_TEAMBATTLE_CS_GET_BASE_INFO end
_B(_M,"_moduleRequestArgs",37)
function parseData(a,b)
a.sess=b.sess
a.openSign=b.ret
a.timeState=0
a:refreshState()
if b.ret=="ok"then
a.barrageRoomId=b.barrageRoomId
a.team=b.teamInfo
if a.team then
local c=g.mainData.userdata.uid
local d={}
for e,f in ipairs(a.team.va_member)do
d[f.pos]=f
end
a.team.va_member=d
for h,i in ipairs(d)do
if c==i.uid then
a.myPos=h
break
end
end
end
a.update_team_time=b.update_team_time or 0
a.update_fmt_time=b.update_fmt_time or 0
a.last_match_time=b.last_match_time or 0
a.match_num=b.match_num or 0
g.network:regPushCallback(g.netConst.SC_TEAMBATTLE_CS_READY,function(b)a:onMemReady(b)end)
g.network:regPushCallback(g.netConst.SC_TEAMBATTLE_CS_KICK_OUT,function(b)a:onMemKickOut(b)end)
g.network:regPushCallback(g.netConst.SC_TEAMBATTLE_CS_SIGN_UP,function(b)a:onMemSignUp(b)end)
g.network:regPushCallback(g.netConst.SC_TEAMBATTLE_CS_TEAM_CHAT,function(b)a:onReceiveChat(b)end)
g.network:regPushCallback(g.netConst.SC_TEAMBATTLE_CS_REFRESH_TEAM,function(b)a:onRefreshTeam(b)end)
a.isInModule=true
teamBattleCSData:setSignInNotice(false)
elseif b.ret=="not_open"then
if b.last_win_team then
local j={}
for k,l in ipairs(b.last_win_team.va_member)do
j[l.pos]=l
end
local m,n
for o,p in ipairs(j)do
if p.isleader==1 then
m=o
break
end
end
if m~=1 then
n=j[1]
j[1]=j[m]
j[m]=n
end
b.last_win_team.va_member=j
a.last_win_team=b.last_win_team
end
else
end
end
function refreshState(a)
local b=a.timeState
local c=g.timeManager:getServerTime()
a.timeState=teamBattleCSData:calculateState(c)
if b~=a.timeState then
a.pRound=0
a:onTimeChange()
sendNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_TIME_STATE_CHG)
end
if a.timeState<teamBattleCSData.TIME_END then
a.stateTimer=g.timerManager:addTimer(teamBattleCSData.timeTb[a.timeState+1]-c,nil,
function(...)
a:refreshState()
end
,1,nil,a)
end
end
function onTimeChange(a)
if a.timeState==teamBattleCSData.TIME_SCORE and a.team and not a.team.name then
if a.team then
g.alertSuspend:showAlert(lang("translate_1972"))
a.team=nil
end
end
end
function getMyData(a)return a.team.va_member[a.myPos]end
function onMemReady(a,b)
a.team.va_member[b.pos].isready=b.isready
sendNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_PANEL)
end
function onRefreshTeam(a,b)
local c={}
for d,e in pairs(b)do
c[tonumber(d)]=e
end
a.team={
va_member=c
}
local f=g.mainData.userdata.uid
for h,i in ipairs(c)do
if f==i.uid then
a.myPos=h
break
end
end
sendNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_PANEL)
end
function onMemKickOut(a,b)
a.team=nil
g.alertSuspend:showAlert(lang("translate_1973"))
sendNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_PANEL)
end
function onMemSignUp(a,b)
a.team.name=b.name
a.team.team_icon=b.team_icon
a.team.server_id=b.server_id
a.team.fight_force=b.fight_force
a.team.score=0
a.team.tid=b.tid
teamBattleCSData.haveTeam=true
g.alertSuspend:showAlert(lang("legion_battle_sign_suc"))
AudioEngine.playEffectByID(428)
sendNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_PANEL)
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_TEAMBATTLECS_SIGNIN})
end
function onReceiveChat(a,b)sendNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_CHAT,b)end
function leave(a)
if a.stateTimer then
g.timerManager:removeTimer(a.stateTimer)
a.stateTimer=nil
end
g.network:removePushCallback(g.netConst.SC_TEAMBATTLE_CS_READY)
g.network:removePushCallback(g.netConst.SC_TEAMBATTLE_CS_KICK_OUT)
g.network:removePushCallback(g.netConst.SC_TEAMBATTLE_CS_SIGN_UP)
g.network:removePushCallback(g.netConst.SC_TEAMBATTLE_CS_TEAM_CHAT)
g.network:removePushCallback(g.netConst.SC_TEAMBATTLE_CS_REFRESH_TEAM)
a.team=nil
a.isInModule=false
end
function essentialData(a)return{g.mainData.teamBattleCSData}end
function sendMsg(a,b)
local c=g.timeManager:getServerTime()
if c<=a.msgCDEnd then
g.alertSuspend:showAlert(lang("translate_1974"))
else
b=g.stringUtil.chatStringFilter(b)
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_TEAM_CHAT,function(c,d)a:onSendMsg(c,b)end,{b})
end
end
function onSendMsg(a,b,c)
local d=g.timeManager:getServerTime()
a.msgCDEnd=d+CHAT_CD
g.moduleManager.close(g.panelNameConst.teamBattleCSSendMsgPanel)
end
function getRankList(a)
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_GET_RANK_LIST,function(b,c)a:onGetRankList(b,cb,cost)end,{})
end
function onGetRankList(a,b)
for c,d in ipairs(b.rankList)do
d.rank_num=c
end
a.rankList=b.rankList
a.myRank=b.myRank
g.moduleManager.open(g.panelNameConst.teamBattleCSRankListPanel)
end
function getInviteList(a,b)
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_GET_INVITE_LIST,function(c,d)a:onGetInviteList(c,b)end,{})
end
function onGetInviteList(a,b,c)
a.inviteList=b
g.moduleManager.open(g.panelNameConst.teamBattleCSInvitePanel)
end
function setAutoNum(a,b)a.autoNum=b end
function match(a,b,c)
local d=g.databaseManager.teamBattleCSConfigRD:getRowById(1).auto_limit
local e=g.mainData.userdata
local f=g.databaseManager.teamBattleCSConfigRD:getRowById(1)
if b and(e.level<d[1]and e.vip<d[2])then
g.alertSuspend:showAlert(string.format(lang("translate_2054"),d[1],d[2]))
elseif g.timeManager:getServerTime()<a.last_match_time+f.matching_cd then
g.alertSuspend:showAlert(lang("translate_1975"))
elseif f.match_limit<=a.match_num then
g.alertSuspend:showAlert(lang("dota_strongh_cell_no_attack_times"))
elseif b and a.autoNum<=0 then
g.alertSuspend:showAlert(lang("translate_2073"))
else
a.isAutoMatch=b
a.isAutoProgress=b
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_MATCH,function(c,d)a:onMatched(c,b)end,{})
end
end
function onMatched(a,b,c)
if b.ret=="ok"then
if c then
a.autoNum=a.autoNum-1
end
a.tmpData.score=b.br.score
a.last_match_time=g.timeManager:getServerTime()
a.match_num=a.match_num+1
local d={}
for e,f in ipairs(b.enemy.va_member)do
d[f.pos]=f
end
b.enemy.va_member=d
a.tmpData.team=b.enemy
a.team.score=a.team.score+b.br.score
teamBattleCSReportProxy:parseData(b.br)
local h=function(...)
g.moduleManager.open(g.sceneNameConst.teamBattleCSReportScene,nil,true)
end
local i=math.random(5)+5
g.moduleManager.open(g.panelNameConst.teamBattleCSPreFightPanel,{cb=h,time=i})
sendNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_MATCH_NUM)
else
g.alertSuspend:showAlert(lang("translate_2055"))
end
end
function getReport(a,b)
if a.timeState>=teamBattleCSData.TIME_END then
g.alertSuspend:showAlert(lang("translate_1977"))
else
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_GET_MY_REPRORT,function(c,d)a:onGetReport(c,b,cost)end,{1})
end
end
function onGetReport(a,b,c)
for d,e in ipairs(b)do
local f={0,0}
for h,i in ipairs(e.reports)do
if i.winTeam==e.attack.tid then
i.result=1
else
i.result=0
end
if i.result==1 then
f[1]=f[1]+1
else
f[2]=f[2]+1
end
end
e.score=f
end
a.reportList=b
g.moduleManager.open(g.panelNameConst.teamBattleCSReportPanel)
end
function getReportByBrid(a,b)
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_GET_BATTLE_BY_ID,function(b,c)a:onGetReportByBrid(b)end,{b})
end
function onGetReportByBrid(a,b)
b.atkRet.isReport=true
teamBattleCSReportProxy:parseData(b)
g.moduleManager.open(g.sceneNameConst.teamBattleCSReportScene,nil,true)
end
function getTeamFormation(a)
if a.timeState>=teamBattleCSData.TIME_END then
g.alertSuspend:showAlert(lang("translate_1977"))
else
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_GET_FORMATION_TID,function(b,c)a:onGetTeamFormation(b)end,{a.team.tid})
end
end
function onGetTeamFormation(a,b)
a.teamFormationData=a:processTeamFormation(b)
g.moduleManager.open(g.panelNameConst.teamBattleCSFormationPanel)
end
function getTeamFormationByTid(a,b)
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_GET_FORMATION_TID,function(b,c)a:onGetTeamFormationByTid(b)end,{b})
end
function onGetTeamFormationByTid(a,b)
a.otherTeamFormationData=a:processTeamFormation(b)
g.moduleManager.open(g.panelNameConst.teamBattleCSCheckFormationPanel)
end
function processTeamFormation(a,b)
local c={}
for d,e in pairs(b)do
c[tonumber(d)]=e
local f={}
for h,i in pairs(e.arrHero)do
f[D_POS_LIST[i.position]]=i
i.hero_fight_force=i.hero_fight_force
end
e.fight_force=e.fight_force
e.arrHero=f
end
a.heroOwnerTb={}
for j,k in ipairs(c)do
a.heroOwnerTb[k.uid]={pos=j,uname=k.uname,quality=k.quality,dress_id=k.dress_id}
end
a.teamFormationTb={{},{},{}}
for l,m in ipairs(c)do
for n,o in pairs(m.arrHero)do
local p=g.databaseManager.heroReader:getRowById(o.htid)
if p.isProtagonist==1 then
a.teamFormationTb[l][1]=true
else
a.teamFormationTb[l][p.prototype]=true
end
end
end
return c
end
function exchangeFormation(a,b,c)
local d=a.teamFormationData
local e=a:formationIndexToPos(b)
local f=a:formationIndexToPos(c)
local h,i
local j,k
local l,m
local n
local o
if a.teamFormationData[e[1]].arrHero[e[2]]then
j=a.teamFormationData[e[1]].arrHero[e[2]]
n=g.databaseManager.heroReader:getRowById(j.htid)
if n.isProtagonist==1 then
l=1
else
l=n.prototype
end
h=j.hero_fight_force
else
h=0
end
if a.teamFormationData[f[1]].arrHero[f[2]]then
k=a.teamFormationData[f[1]].arrHero[f[2]]
n=g.databaseManager.heroReader:getRowById(k.htid)
if n.isProtagonist==1 then
m=1
else
m=n.prototype
end
i=k.hero_fight_force
else
i=0
end
if e[1]~=f[1]then
if l==m then
o=true
else
if not a.teamFormationTb[f[1]][l]and not a.teamFormationTb[e[1]][m]then
o=true
else
g.alertSuspend:showAlert(lang("translate_1978"))
o=false
end
end
else
o=true
end
if o then
local p=h-i
a.teamFormationData[e[1]].arrHero[e[2]]=k
a.teamFormationData[f[1]].arrHero[f[2]]=j
a.teamFormationData[e[1]].fight_force=a.teamFormationData[e[1]].fight_force-p
a.teamFormationData[f[1]].fight_force=a.teamFormationData[f[1]].fight_force+p
if l==1 then
p=a.teamFormationData[e[1]].godAnimal_fight_force-a.teamFormationData[f[1]].godAnimal_fight_force
a.teamFormationData[e[1]].fight_force=a.teamFormationData[e[1]].fight_force-p
a.teamFormationData[f[1]].fight_force=a.teamFormationData[f[1]].fight_force+p
end
if l then
a.teamFormationTb[e[1]][l]=nil
end
if m then
a.teamFormationTb[f[1]][m]=nil
end
if l then
a.teamFormationTb[f[1]][l]=true
end
if m then
a.teamFormationTb[e[1]][m]=true
end
sendNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_FORMATION)
end
end
function formationIndexToPos(a,b)local c=(b-1)%6+1 return{(b-c)/6+1,c}end
function uploadNewForce(a,b)
local c=g.timeManager:getServerTime()
local d=g.databaseManager.teamBattleCSConfigRD:getRowById(1)
if c>=a.update_fmt_time+d.update_cd then
local e=false
if a.timeState>=teamBattleCSData.TIME_32TO16 and a.timeState<=teamBattleCSData.TIME_2TO1 then
local f=teamBattleCSData.PROMOTION_TIME
local h=c-teamBattleCSData.timeTb[a.timeState]
local i=math.floor(h/f)+1
local j=f*i-h
if i>6 then
i=7
j=teamBattleCSData.timeTb[a.timeState+1]-c
end
if((i>=1 and i<=4)or i==7)and j<=d.no_update then
g.alertSuspend:showAlert(string.format(lang("translate_1979"),d.no_update))
else
e=true
end
elseif a.timeState==teamBattleCSData.TIME_PREPROMOTION and(teamBattleCSData.timeTb[a.timeState+1]-c)<=d.no_update then
g.alertSuspend:showAlert(string.format(lang("translate_1979"),d.no_update))
else
e=true
end
if e then
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_UPLOAD_FORMATION,function(b,c)a:onUploadNewForce(b)end,{})
end
else
g.alertSuspend:showAlert(lang("translate_1980"))
end
end
function onUploadNewForce(a,b)
if b.ret=="ok"then
AudioEngine.playEffectByID(428)
a.update_fmt_time=g.timeManager:getServerTime()
if a:getMyData().isleader==1 then
if b.change then
g.alertSuspend:showAlert(lang("translate_1981"))
else
g.alertSuspend:showAlert(lang("translate_1982"))
end
a.teamFormationData=a:processTeamFormation(b.formation)
sendNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_FORMATION)
else
g.alertSuspend:showAlert(lang("translate_1983"))
end
sendNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_FORMATION_UPDATE_CD)
elseif b.ret=="knock_out"then
g.alertSuspend:showAlert(lang("translate_1984"))
else
g.alertSuspend:showAlert(lang("translate_1985"))
end
end
function uploadNewFormation(a,b)
local c=g.timeManager:getServerTime()
local d=g.databaseManager.teamBattleCSConfigRD:getRowById(1)
if c>=a.update_team_time+d.update_cd then
local e=false
if a.timeState>=teamBattleCSData.TIME_32TO16 and a.timeState<=teamBattleCSData.TIME_2TO1 then
local f=teamBattleCSData.PROMOTION_TIME
local h=c-teamBattleCSData.timeTb[a.timeState]
local i=math.floor(h/f)+1
local j=f*i-h
if i>6 then
i=7
j=teamBattleCSData.timeTb[a.timeState+1]-c
end
if((i>=1 and i<=4)or i==7)and j<=d.no_update then
g.alertSuspend:showAlert(string.format(lang("translate_1986"),d.no_update))
else
e=true
end
elseif a.timeState==teamBattleCSData.TIME_PREPROMOTION and(teamBattleCSData.timeTb[a.timeState+1]-c)<=d.no_update then
g.alertSuspend:showAlert(string.format(lang("translate_1986"),d.no_update))
else
e=true
end
if e then
if a:getMyData().isleader==1 then
local k={{},{},{}}
for l,m in pairs(a.teamFormationData)do
for n,o in pairs(m.arrHero)do
k[l][POS_LIST[n]]=o.hid
end
end
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_CHANGE_FORMATION,function(b,c)a:onUploadNewFormation(b)end,{k})
else
g.alertSuspend:showAlert(lang("translate_1987"))
end
end
else
g.alertSuspend:showAlert(lang("translate_1980"))
end
end
function onUploadNewFormation(a,b)
if b.ret=="ok"then
AudioEngine.playEffectByID(428)
a.update_team_time=g.timeManager:getServerTime()
g.alertSuspend:showAlert(lang("translate_1988"))
sendNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_FORMATION_BIANDUI_CD)
elseif b.ret=="knock_out"then
g.alertSuspend:showAlert(lang("translate_1989"))
else
g.alertSuspend:showAlert(lang("translate_1990"))
end
end
function getPromotionReport(a,b,c)
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_GET_PROMOTION_REPORT,function(b,c)a:onGetPromotionReport(b,cb,cost)end,{b+4,c})
end
function onGetPromotionReport(a,b,c)
local d=b.report
if d.attack then
local e={0,0}
for f,h in ipairs(d.reports)do
if h.winTeam==d.attack.tid then
h.result=1
else
h.result=0
end
if h.result==1 then
e[1]=e[1]+1
else
e[2]=e[2]+1
end
end
d.score=e
end
a.promotionReportList=b.report
if next(a.promotionReportList)then
g.moduleManager.open(g.panelNameConst.teamBattleCSBattleListPanel,a.promotionReportList)
else
if b.noFight then
g.alertSuspend:showAlert(lang("translate_1991"))
else
g.alertSuspend:showAlert(lang("solo_zyl_31"))
end
end
end
function invitePlayer(a,b,c)
if a.timeState==teamBattleCSData.TIME_SIGNUP then
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_INVITE,function(b,d)a:onInvitePlayer(b,c)end,{b})
else
g.alertSuspend:showAlert(lang("translate_1992"))
end
end
function onInvitePlayer(a,b,c)
if b=="ok"then
g.alertSuspend:showAlert(lang("translate_1993"))
elseif b=="signed_up"then
g.alertSuspend:showAlert(lang("translate_1994"))
elseif b=="fail"then
g.alertSuspend:showAlert(lang("translate_1995"))
end
table.remove(a.inviteList,c)
sendNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_INVITE_CHG)
end
function kickOut(a,b)
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_KICK_OUT,function(c,d)a:onKickOut(c,b)end,{a.team.va_member[b].uid})
end
function onKickOut(a,b,c)
if b=="ok"then
a.team.va_member[c]=nil
sendNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_PANEL)
else
g.alertSuspend:showAlert(lang("translate_1996"))
end
end
function getMemberFormation(a,b)
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_GET_TEAMMEMBER_FORMATION,function(b,c)a:onGetMemberFormation(b)end,{b.uid})
end
_B(_M,"onGetMemberFormation",4401)
function ready(a,b)
local c
local d=a:getMyData()
if d.isready==1 then
c=0
else
c=1
end
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_READY,function(b,d)a:onReady(b,c)end,{c})
end
function onReady(a,b,c)
if b=="ok"then
a:getMyData().isready=c
sendNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_PANEL)
else
end
end
function createTeam(a)
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_CREATE_TEAM,function(b,c)a:onCreateTeam(b)end,{})
end
function onCreateTeam(a,b)
local c={}
for d,e in pairs(b)do
c[tonumber(d)]=e
end
a.team={
va_member=c
}
a.myPos=1
sendNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_PANEL)
end
function signUp(a,b,c)
local d=0
for e,f in ipairs(a.team.va_member)do
if f.isleader==1 or f.isready==1 then
d=d+1
end
end
if d<3 then
g.alertSuspend:showAlert(lang("translate_1971"))
else
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_SIGN_UP,function(d,e)a:onSignUp(d,b,c)end,{b,c})
end
end
function onSignUp(a,b,c,d)
if b.ret=="ok"then
teamBattleCSData:clearInvitedTb()
a.team.name=b.name
a.team.team_icon=b.team_icon
a.team.server_id=b.server_id
a.team.fight_force=b.fight_force
a.team.score=0
a.team.tid=b.tid
teamBattleCSData.haveTeam=true
g.alertSuspend:showAlert(lang("legion_battle_sign_suc"))
AudioEngine.playEffectByID(428)
sendNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_PANEL)
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_TEAMBATTLECS_SIGNIN})
g.moduleManager.close(g.panelNameConst.teamBattleCSNamePanel)
elseif b.ret=="used_name"then
g.alertSuspend:showAlert(lang("translate_1997"))
elseif b.ret=="harmony"then
g.alertSuspend:showAlert(lang("translate_1998"))
elseif b.ret=="input_length_over"then
g.alertSuspend:showAlert(lang("translate_1999"))
elseif b.ret=="blank"then
g.alertSuspend:showAlert(lang("translate_2000"))
elseif b.ret=="not_ready"then
g.alertSuspend:showAlert(lang("translate_1971"))
elseif b.ret=="not_full_team"then
g.alertSuspend:showAlert(lang("translate_2001"))
else
g.alertSuspend:showAlert(lang("translate_2002"))
end
end
function oneBtnInvite(a,b)
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_ONE_BTN_INVITE,function(b,c)a:onOneBtnInvite(b)end,{1})
end
function onOneBtnInvite(a,b,c,d)
if b=="fail"then
g.alertSuspend:showAlert(lang("translate_2003"))
else
AudioEngine.playEffectByID(708)
end
end
function leaveAndEnterTeam(a,b)
g.loadingManager:showDataLoading("leaveAndEnterTeam")
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_QUIT_TEAM,function(c,d)a:onLeaveAndEnterTeam(c,b)end,{})
end
function onLeaveAndEnterTeam(a,b,c)
if b=="ok"then
a.team=nil
sendNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_PANEL)
c()
else
g.alertSuspend:showAlert(lang("translate_2004"))
g.loadingManager:hideDataLoading("leaveAndEnterTeam")
end
end
function joinIn(a,b,c)
if teamBattleCSData.timeState==teamBattleCSData.TIME_SIGNUP then
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_ENTER_TEAM,function(d,e)a:onJoinIn(d,b,c)end,{c})
else
g.alertSuspend:showAlert(lang("translate_1992"))
g.loadingManager:hideDataLoading("leaveAndEnterTeam")
end
end
function onJoinIn(a,b,c,d)
table.remove(teamBattleCSData.invitedTb,c)
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_TEAMBATTLECS_INVITE})
sendNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_TEAM_LIST)
if b.ret=="ok"then
if a.isInModule then
g.moduleManager.close(g.panelNameConst.teamBattleCSTeamListPanel)
local e={}
for f,h in pairs(b.member)do
e[tonumber(f)]=h
end
a.team={
va_member=e
}
local i=g.mainData.userdata.uid
for j,k in ipairs(e)do
if i==k.uid then
a.myPos=j
break
end
end
sendNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_PANEL)
else
g.moduleManager.open(g.panelNameConst.teamBattleCSPanel)
end
elseif b.ret=="fail"then
g.alertSuspend:showAlert(lang("translate_2005"))
end
g.loadingManager:hideDataLoading("leaveAndEnterTeam")
end
function getZhuWeiList(a)
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_GET_ZHUWEI_LIST,function(b,c)a:onGetZhuWeiList(b,data,type,cost)end,{})
end
function onGetZhuWeiList(a,b)
for c,d in ipairs(b.supportList)do
d.state=a:processPState(d.state)
end
for e,f in ipairs(b.myList)do
f.state=a:processPState(f.state)
end
a.supportList=b.supportList
a.myList=b.myList
if not next(a.supportList)then
g.alertSuspend:showAlert(lang("translate_2006"))
end
g.moduleManager.open(g.panelNameConst.teamBattleCSZhuWeiListPanel)
end
function sendZhuWei(a,b,c,d)
if a:checkCanZhuWeiOne(b,c,d)then
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_SEND_ZHUWEI,function(e,f)a:onSendZhuWei(e,b,c,d)end,{b.tid,b.state+4,c})
end
end
function checkCanZhuWeiOne(a,b,c,d)
local e=false
if a.myPromotion>0 then
g.alertSuspend:showAlert(lang("translate_2007"))
elseif a.mySupport[b.state]then
g.alertSuspend:showAlert(lang("translate_2008"))
elseif not g.costManager:isCostEnoughByList({d})then
g.alertSuspend:showAlert(lang("translate_1595"))
elseif b.state~=a.timeState-5 then
g.alertSuspend:showAlert(lang("translate_2009"))
else
local f=a:getTimeRound()
if(a.timeState==teamBattleCSData.TIME_PREPROMOTION)or(a.timeState>=teamBattleCSData.TIME_32TO16 and a.timeState<=teamBattleCSData.TIME_4TO2)and f>6 then
e=true
else
g.alertSuspend:showAlert(lang("translate_2010"))
end
end
return e
end
function onSendZhuWei(a,b,c,d,e)
if b=="ok"then
c.isWin=2
table.insert(a.myList,c)
g.costManager:spendByList({e})
g.alertSuspend:showAlert(lang("translate_158"))
a.mySupport[c.state]=true
g.moduleManager.close(g.panelNameConst.teamBattleCSZhuWeiPanel)
sendNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_ON_SHUWEI)
elseif b=="time_out"then
g.alertSuspend:showAlert(lang("translate_2011"))
else
g.alertSuspend:showAlert(lang("translate_2012"))
end
end
function getPromotionInfo(a)
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_GET_PROMOTION_INFO,function(b,c)a:onGetPromotionInfo(b,cb)end,{})
end
function processPromotionInfo(a,b)
a.pRound=b.round
a.pPlayerLists={{},{}}
local c,d
local e=#b.playerLists
if e<FOUR_WINER_STATE then
c=e
d=0
else
c=FOUR_WINER_STATE
d=e-FOUR_WINER_STATE+1
end
for f=1,c do
a:processPromotionPlayerList(b.playerLists[f],f,1)
end
for g=FOUR_WINER_STATE,FOUR_WINER_STATE-1+d do
a:processPromotionPlayerList(b.playerLists[g],g,2)
end
if b.myPromotion==0 then
a.myPromotion=0
else
a.myPromotion=a:processPState(b.myPromotion)
end
a.mySupport={}
for h,i in ipairs(b.mySupport)do
a.mySupport[a:processPState(i)]=true
end
a.promotionList={{},{}}
local j=#b.playerLists
for k=1,j-1 do
a:processPromotionList(k)
end
end
function onGetPromotionInfo(a,b)
a:processPromotionInfo(b)
g.moduleManager.open(g.panelNameConst.teamBattleCSPromotionPanel)
g.network:regPushCallback(g.netConst.SC_TEAMBATTLE_CS_PROMOTION_STATE,function(b)a:onRefreshPromotion(b)end)
end
function getLastPromotionInfo(a)
g.network:sendMsg(g.netConst.CS_TEAMBATTLE_CS_GET_PROMOTION_INFO,function(b,c)a:onGetLastPromotionInfo(b)end,{})
end
function onGetLastPromotionInfo(a,b)
a:processPromotionInfo(b)
g.moduleManager.open(g.panelNameConst.teamBattleCSPromotionWinerShowPanel)
end
function onRefreshPromotion(a,b)
a.pRound=b.round
if a.pRound==5 then
local c=a:processPState(b.state)+1
local d
if c<FOUR_WINER_STATE then
d=1
a:processPromotionPlayerList(b.playerList,c,1)
elseif c>FOUR_WINER_STATE then
d=2
a:processPromotionPlayerList(b.playerList,c,2)
else
d=1
a:processPromotionPlayerList(b.playerList,c,1)
a:processPromotionPlayerList(b.playerList,c,2)
end
local e=c-1
a:processPromotionList(e)
if a.myPromotion==c-1 and a.team then
local f=a.team.tid
for h,i in pairs(a.pPlayerLists[d][c])do
if f==i.tid then
mySupport=c
break
end
end
end
end
sendNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_TIME_STATE_CHG)
end
function leavePromotion(a)
g.network:removePushCallback(g.netConst.SC_TEAMBATTLE_CS_PROMOTION_STATE)
end
function getTimeRound(a)
local b=teamBattleCSData.PROMOTION_TIME
if a.timeState>=teamBattleCSData.TIME_32TO16 and a.timeState<=teamBattleCSData.TIME_2TO1 then
local c=g.timeManager:getServerTime()
local d=c-teamBattleCSData.timeTb[a.timeState]
local e=math.floor(d/b)+1
local f=b*e-d
if e>6 then
e=7
f=teamBattleCSData.timeTb[a.timeState+1]-c
end
return e,f
else
return 0
end
g.timeManager:getServerTime()
end
function getPState(a)return a.timeState-6 end
function processPState(a,b)return b-4 end
function getTeamIconById(a,b)
return string.format("%steamBattleCS/clan_icon%d.png",g.resPathConst.GameImage,b)
end
function checkZhuWeiRedP(a)
local b=false
local c=a.timeState-5
if a.mySupport[c]then
elseif a.myPromotion>0 then
else
local d=a:getTimeRound()
if(a.timeState==teamBattleCSData.TIME_PREPROMOTION)or(a.timeState>=teamBattleCSData.TIME_32TO16 and a.timeState<=teamBattleCSData.TIME_4TO2)and d>6 then
b=true
end
end
return b
end
function processPromotionList(a,b)
local c
if b<FOUR_WINER_STATE then
c=1
elseif b>=FOUR_WINER_STATE then
c=2
end
a.promotionList[c][b]={}
local d=a.promotionList[c][b]
local e=2^(6-b)
for f=1,e do
if a.pPlayerLists[c][b][f]then
if a.pPlayerLists[c][b][f].tid==a.pPlayerLists[c][b+1][math.ceil(f/2)].tid then
d[f]=1
else
d[f]=0
end
else
d[f]=0
end
end
end
function processPromotionPlayerList(a,b,c,d)
local e
if d==1 then
e="pos"
else
e="fixed_pos"
end
local f=c-1
local g={}
for h,i in ipairs(b)do
g[math.ceil(i[e]/(2^f))]=i
end
a.pPlayerLists[d][c]=g
end end end,true)
_R("game/modules/teamBattleCS/TeamBattleCSRankListPanel",function(...) module(...,_SU"BasePanel",_PS)
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
teamBattleCSData=g.mainData.teamBattleCSData
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TeamBattleCSRankListItem=_RM"teamBattleCS.component.TeamBattleCSRankListItem"
TeamBattleCSScoreRewardItem=_RM"teamBattleCS.component.TeamBattleCSScoreRewardItem"
TeamBattleCSPromotionRewardItem=_RM"teamBattleCS.component.TeamBattleCSPromotionRewardItem"
TabButtonList=_RU"TabButtonList"
_B(_M,"ctor",2049)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_rankList")
a:addWidget(a.panel)
a:initComp()
a:setDataToUI()
a:setOutSideClose(true)
end
function initComp(a)
a.rankBtn=a.panel:getUIByName("Button_rankList")
a.scoreRewardBtn=a.panel:getUIByName("Button_scoreReward")
a.promotionRewardBtn=a.panel:getUIByName("Button_promotionReward")
a.scoreLab=a.panel:getUIByName("Label_jifenNum")
a.rankLab=a.panel:getUIByName("Label_rankNum")
a.ranktargetLab=a.panel:getUIByName("Label_rankNum_target")
local b=a.panel:getUIByName("ListView_show")
b:setDirection(SCROLLVIEW_DIR_VERTICAL)
b:setTouchEnabled(true)
b:setBounceEnabled(true)
a.rewardLV=b
a.rewardLVA=ListViewWithBaseCellAdapter:new()
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local c={}
c[a.rankBtn]=function()a:tabsBtnHandler(1)end
c[a.scoreRewardBtn]=function()a:tabsBtnHandler(2)end
c[a.promotionRewardBtn]=function()a:tabsBtnHandler(3)end
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(a.rankBtn)
a:tabsBtnHandler(1)
end
function setDataToUI(a)
local b=teamBattleCSProxy.myRank
if b then
a.scoreLab:setText(b.score)
a.rankLab:setText(b.rank_num)
local c
local d=g.databaseManager.teamBattleCSScoreRewardRD:getAllIds()
local e=#d
local f=e+1
for h=1,e do
local i=g.databaseManager.teamBattleCSScoreRewardRD:getRowById(h)
if b.rank_num<=i.rank[2]then
f=h
break
end
end
if f>1 then
c=f-1
else
c=1
end
a.ranktargetLab:setText(g.databaseManager.teamBattleCSScoreRewardRD:getRowById(c).rank[2])
else
a.scoreLab:setText("-")
a.rankLab:setText("-")
a.ranktargetLab:setText("-")
end
end
function tabsBtnHandler(a,b)
local c,d,e
if b==1 then
d=TeamBattleCSRankListItem
e={750,140}
c=teamBattleCSProxy.rankList
elseif b==2 then
d=TeamBattleCSScoreRewardItem
e={750,168}
c=g.databaseManager.teamBattleCSScoreRewardRD:getAllIds()
elseif b==3 then
d=TeamBattleCSPromotionRewardItem
e={750,168}
c=g.databaseManager.teamBattleCSPromotionRewardRD:getAllIds()
end
a.rewardLVA:regUI(a.rewardLV,d,e[2],0,1,e[1],0)
a.rewardLVA:resetData(c)
end
function getName(a)return g.panelNameConst.teamBattleCSRankListPanel end
_B(_M,"clear",2254) end)
_R("game/modules/teamBattleCS/TeamBattleCSReportPanel",function(...) module(...,_SU"BasePanel",_PS)
teamBattleCSData=g.mainData.teamBattleCSData
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TeamBattleCSReportItem=_RM"teamBattleCS.component.TeamBattleCSReportItem"
_B(_M,"ctor",2049)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_zhanJi")
a:addWidget(a.panel)
a:initComp()
a:setDataToUI()
a:setOutSideClose(true)
a:regNote()
end
function initComp(a)
local b=a.panel:getUIByName("ListView_zhanji")
b:setTouchEnabled(true)
a.reportLVA=ListViewWithBaseCellAdapter:new()
a.reportLVA:regUI(b,TeamBattleCSReportItem,80,0,1,842,0)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabEvent",533,"createTabSound",533)
function setDataToUI(a)a.reportLVA:resetData(teamBattleCSProxy.reportList)end
function getName(a)return g.panelNameConst.teamBattleCSReportPanel end
function clear(a)
a:removeNote()
teamBattleCSProxy.reportList=nil
super.clear(a)
end
_B(_M,"regNote",2,"removeNote",2) end)
_R("game/modules/teamBattleCS/TeamBattleCSSendMsgPanel",function(...) module(...,_SU"BasePanel",_PS)
EditBox=_RU"EditBox"
teamBattleCSData=g.mainData.teamBattleCSData
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
MAX_LENGTH=30
_B(_M,"ctor",2049)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_chat")
a:addWidget(a.panel)
a:initComp()
a:setDataToUI()
a:setOutSideClose(true)
a:regNote()
end
_B(_M,"createInputBox",7667,"initComp",5786)
function onButtonSend(a)
local b=a.inputBox:getText()
if(b=="")then
g.alertSuspend:showAlert(lang("barrage_2"))
return
end
if not g.stringUtil.utfStrCheck(b)then
g.alertSuspend:showAlert(lang("barrage_3"))
return
end
teamBattleCSProxy:sendMsg(b)
end
_B(_M,"createTabEvent",2638,"createTabSound",1969,"setDataToUI",5559)
function getName(a)return g.panelNameConst.teamBattleCSSendMsgPanel end
_B(_M,"setTouchPriorityForSelf",3734,"clear",992,"regNote",2,"removeNote",2) end)
_R("game/modules/teamBattleCS/TeamBattleCSTeamListPanel",function(...) module(...,_SU"BasePanel",_PS)
teamBattleCSData=g.mainData.teamBattleCSData
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TeamBattleCSTeamListItem=_RM"teamBattleCS.component.TeamBattleCSTeamListItem"
_B(_M,"ctor",2049,"initPanel",4685)
function initComp(a)
local b=a.panel:getUIByName("ListView_list")
b:setTouchEnabled(true)
a.playerLVA=ListViewWithBaseCellAdapter:new()
a.playerLVA:regUI(b,TeamBattleCSTeamListItem,130,0,1,580,0)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabEvent",533,"createTabSound",533)
function setDataToUI(a)a.playerLVA:resetData(teamBattleCSData.invitedTb)end
function getName(a)return g.panelNameConst.teamBattleCSTeamListPanel end
_B(_M,"clear",992)
function regNote(a)
regNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_TEAM_LIST,a.setDataToUI,a)
end
function removeNote(a)
removeNotification(g.noteConst.NOTE_TEAM_BATTLE_CS_REFRESH_TEAM_LIST,a)
end end)
_R("game/modules/teamBattleCS/TeamBattleCSZhuWeiListPanel",function(...) module(...,_SU"BasePanel",_PS)
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
teamBattleCSData=g.mainData.teamBattleCSData
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TeamBattleCSZhuWeiListItem=_RM"teamBattleCS.component.TeamBattleCSZhuWeiListItem"
TeamBattleCSMyZhuWeiListItem=_RM"teamBattleCS.component.TeamBattleCSMyZhuWeiListItem"
TabButtonList=_RU"TabButtonList"
_B(_M,"ctor",2049)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_promotionZhuwei")
a:addWidget(a.panel)
a:initComp()
a:setDataToUI()
a:setOutSideClose(true)
end
function initComp(a)
a.zhuweiBtn=a.panel:getUIByName("Button_zhuwei")
a.myzhuweiBtn=a.panel:getUIByName("Button_myzhuwei")
a.zhuweiImg=a.panel:getUIByName("Image_zhuwei")
a.myzhuweiImg=a.panel:getUIByName("Image_myzhuwei")
local b=a.panel:getUIByName("ListView_zhuwei")
b:setDirection(SCROLLVIEW_DIR_VERTICAL)
b:setTouchEnabled(true)
b:setBounceEnabled(true)
a.mainLV=b
a.mainLVA=ListViewWithBaseCellAdapter:new()
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local c={}
c[a.zhuweiBtn]=function()a:tabsBtnHandler(1)end
c[a.myzhuweiBtn]=function()a:tabsBtnHandler(2)end
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(a.zhuweiBtn)
a:tabsBtnHandler(1)
end
_B(_M,"setDataToUI",2)
function tabsBtnHandler(a,b)
local c,d,e
if b==1 then
a.zhuweiImg:setVisible(true)
a.myzhuweiImg:setVisible(false)
d=TeamBattleCSZhuWeiListItem
e={840,90}
c=teamBattleCSProxy.supportList
elseif b==2 then
a.zhuweiImg:setVisible(false)
a.myzhuweiImg:setVisible(true)
d=TeamBattleCSMyZhuWeiListItem
e={842,80}
c=teamBattleCSProxy.myList
end
a.mainLVA:regUI(a.mainLV,d,e[2],0,1,e[1],0)
a.mainLVA:resetData(c)
end
function getName(a)return g.panelNameConst.teamBattleCSZhuWeiListPanel end
_B(_M,"clear",2251) end)
_R("game/modules/teamBattleCS/TeamBattleCSZhuWeiPanel",function(...) module(...,_SU"BasePanel",_PS)
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
teamBattleCSData=g.mainData.teamBattleCSData
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TeamBattleCSZhuWeiItem=_RM"teamBattleCS.component.TeamBattleCSZhuWeiItem"
TabButtonList=_RU"TabButtonList"
_B(_M,"ctor",2790)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_promotionZhuwei2")
a:addWidget(a.panel)
a:initComp()
a:setDataToUI()
a:setOutSideClose(true)
end
function initComp(a)
local b=a.panel:getUIByName("ListView_show")
b:setTouchEnabled(true)
b:setBounceEnabled(true)
a.rewardLV=b
a.rewardLVA=ListViewWithBaseCellAdapter:new()
a.rewardLVA:regUI(a.rewardLV,TeamBattleCSZhuWeiItem,230,0,1,315,0)
end
function setDataToUI(a)local b=a.initData a.rewardLVA:resetData({{1,b},{2,b},{3,b}})end
function getName(a)return g.panelNameConst.teamBattleCSZhuWeiPanel end
_B(_M,"clear",2254) end)
_R("game/modules/teamBattleCS/component/TeamBattleCSBattleListItem",function(...) module(...,_SU"BaseListViewCell",_PS)
teamBattleCSData=g.mainData.teamBattleCSData
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
NAME_CONST={}
NAME_CONST[3]=lang("translate_1918")
NAME_CONST[4]=lang("translate_1919")
NAME_CONST[5]=lang("translate_1920")
NAME_CONST[6]=lang("translate_1921")
NAME_CONST[7]=lang("ui_4856")
NAME_CONST[8]=lang("translate_1475")
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_promotionZhanKuang_cell")
a:addChild(a.panel)
a.result1=a.panel:getUIByName("Image_tag1")
a.teamIcon1=a.panel:getUIByName("Image_teamIcon1")
a.teamName1=a.panel:getUIByName("Label_player1")
a.result2=a.panel:getUIByName("Image_tag2")
a.teamIcon2=a.panel:getUIByName("Image_teamIcon2")
a.teamName2=a.panel:getUIByName("Label_player2")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c,d)
a.data=b
a.index=c
local e=b.reports[c]
local f,h
if e.result==1 then
f="word/public_word_sheng"
h="word/public_word_bai"
else
f="word/public_word_bai"
h="word/public_word_sheng"
end
a.result1:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,f))
a.result2:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,h))
a.teamIcon1:loadTexture(teamBattleCSProxy:getTeamIconById(b.attack.team_icon))
a.teamName1:setText(string.format("%s.S%d",b.attack.name,b.attack.server_id%10000))
a.teamIcon2:loadTexture(teamBattleCSProxy:getTeamIconById(b.defend.team_icon))
a.teamName2:setText(string.format("%s.S%d",b.defend.name,b.defend.server_id%10000))
end
function createTabEvent(a)
local b={}
b["Button_check"]=
function()
teamBattleCSProxy:getReportByBrid(a.data.reports[a.index].brid)
end
return b
end
_B(_M,"createTabSound",1927,"clearData",222,"dispose",224) end)
_R("game/modules/teamBattleCS/component/TeamBattleCSBetweenItem",function(...) module(...,_SU"BaseUI",_PS)
teamBattleCSData=g.mainData.teamBattleCSData
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
FRAME_RATE=UIEffectUtil.FrameRate
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_endCell")
a:addChild(a.panel)
a.nameLab=a.panel:getUIByName("Label_name")
a.fcLab=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a.fcPnl=a.panel:getUIByName("Panel_zhanli")
a.fcPnl:addChild(a.fcLab)
a.heroPnl=a.panel:getUIByName("Panel_hero")
a.emptyLab=a.panel:getUIByName("Label_empty")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c,d)
a:clearData()
a.data=b
if b then
a.heroPnl:setVisible(true)
a.emptyLab:setVisible(false)
a.index=c
a.parent=d
a:addLihuiSprite()
a.nameLab:setText(b.uname)
a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))
a.fcLab:setText(b.fight_force)
else
a.heroPnl:setVisible(false)
a.emptyLab:setVisible(true)
end
end
_B(_M,"addLihuiSprite",7595,"clearData",3201,"createTabEvent",533,"createTabSound",533,"createInstance",199,"dispose",976) end)
_R("game/modules/teamBattleCS/component/TeamBattleCSFormationItem",function(...) module(...,_SU"BaseUI",_PS)
LihuiSprite=_RU"lihui.LihuiSprite"
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
HeroIconInfo=_RS"heroIcon.HeroIconInfo"
armature=nil
index=nil
member=nil
function ctor(a,b,c)
super.ctor(a,b,c)
a:setSize(CCSize(90,90))
a.armature=nil
a.member=nil
a:initLayout()
end
function initLayout(a)
a.ui=g.baseJsonUI:new("UI_CSTeamBattle_bianduiCell")
a:addChild(a.ui)
a.ui:addEvent(a:createEventTable())
a.nameLab=a.ui:getUIByName("Label_name")
a.zhanliLab=a.ui:getUIByName("Label_zhanli")
a.headImg=a.ui:getUIByName("Image_head")
a.newChooseImg=a.ui:getUIByName("Image_choose")
a.markImg=a.ui:getUIByName("Image_mark")
a.starPnl=a.ui:getUIByName("Panel_star")
a.newChooseImg:setVisible(false)
g.util.addLabelStrokeHex(a.nameLab,"000000")
end
_B(_M,"createEventTable",533,"onTouchPanel",2)
function setMemberInfo(a,b)
a.member=b
local c=g.databaseManager.heroReader:getRowById(b.htid)
local d=teamBattleCSProxy.heroOwnerTb[b.owner]
local e=b.awake_rank
a.zhanliLab:setText(g.util.dealNumToWanStr(math.floor(b.hero_fight_force)))
a.markImg:loadTexture(string.format("%spublic_icon_jidou_formation%d.png",g.resPathConst.PublicSourceIcon,d.pos))
local f=HeroIconInfo:new()
f:init(b)
local h=nil
if c.isProtagonist==1 then
h=d.uname
f.userInfo=d
else
h=c.name
end
local i=BaseHeroIcon:new()
i:setHeroInfo(f,80)
a.headImg:addChild(i)
i:setPosition(ccp(-40,-40))
local j=b.evolve_level>1 and"+"..b.evolve_level or""
a.nameLab:setText(h..j)
a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(g.priceTypeConst.HERO,b.htid))))
end
function onTouchOver(a,b)
a.newChooseImg:setVisible(b)
if b then
a.headImg:setOpacity(100)
else
a.headImg:setOpacity(255)
end
end
_B(_M,"dispose",2,"createInstance",239) end)
_R("game/modules/teamBattleCS/component/TeamBattleCSInviteItem",function(...) module(...,_SU"BaseListViewCell",_PS)
teamBattleCSData=g.mainData.teamBattleCSData
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
HeadIcon=_RU"headIcon.headIcon"
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_invite_item")
a:addChild(a.panel)
a.headPnl=a.panel:getUIByName("Panel_icon")
a.lvLab=a.panel:getUIByName("Label_level")
a.nameLab=a.panel:getUIByName("Label_name")
a.fcLab=a.panel:getUIByName("Label_ZhanDouLiNum")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",7453,"addUserHead",4298,"removeUserHead",3476)
function createTabEvent(a)
local b={}
b["Button_invite"]=
function()
teamBattleCSProxy:invitePlayer(a.data.uid,a.index)
end
return b
end
_B(_M,"createTabSound",1952,"clearData",1000,"dispose",224) end)
_R("game/modules/teamBattleCS/component/TeamBattleCSMyZhuWeiListItem",function(...) module(...,_SU"BaseListViewCell",_PS)
teamBattleCSData=g.mainData.teamBattleCSData
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
TIME_CONST={}
TIME_CONST[1]=lang("translate_1922")
TIME_CONST[2]=lang("translate_1923")
TIME_CONST[3]=lang("translate_1924")
TIME_CONST[4]=lang("ui_4856")
TIME_CONST[5]=lang("translate_1475")
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_promotionWoDeZhuWei")
a:addChild(a.panel)
a.gameLab=a.panel:getUIByName("Label_game_name")
a.nameLab=a.panel:getUIByName("Label_rival_name")
a.stateImg=a.panel:getUIByName("Image_state")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c,d)
super.setData(a,b,c)
a.gameLab:setText(TIME_CONST[b.state])
a.nameLab:setText(string.format("%s.S%d",b.name,b.server_id%10000))
if b.isWin==0 then
a.stateImg:loadTexture(string.format("%sword/public_word_legend_taotai.png",g.resPathConst.PublicSource))
elseif b.isWin==1 then
a.stateImg:loadTexture(string.format("%sword/public_word_legend_jinji.png",g.resPathConst.PublicSource))
else
a.stateImg:loadTexture(string.format("%sword/public_word_pre_fight.png",g.resPathConst.PublicSource))
end
end
_B(_M,"createTabEvent",533,"createTabSound",533,"clearData",222,"dispose",224) end)
_R("game/modules/teamBattleCS/component/TeamBattleCSNameItem",function(...) module(...,_SU"BaseListViewCell",_PS)
teamBattleCSData=g.mainData.teamBattleCSData
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_teamFoundCell")
a:addChild(a.panel)
a:setSize(CCSizeMake(80,80))
a.picImg=a.panel:getUIByName("Image_teamPic")
a.checkImg=a.panel:getUIByName("Image_gou")
a.checkImg:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c,d)
a.data=b
a.index=c
a.picImg:loadTexture(teamBattleCSProxy:getTeamIconById(b))
end
_B(_M,"createTabEvent",533,"createTabSound",533)
function setSelected(a,b)
Logger.showTrace("select================="..a.data)
AudioEngine.playEffectByID(58)
a.checkImg:setVisible(true)
end
function cancelSelected(a)
Logger.showTrace("cancel select=-==============")
a.checkImg:setVisible(false)
end
_B(_M,"clearData",222,"dispose",224) end)
_R("game/modules/teamBattleCS/component/TeamBattleCSPromotionItem",function(...) module(...,_SU"BaseUI",_PS)
teamBattleCSData=g.mainData.teamBattleCSData
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
function ctor(a,b)
super.ctor(a,b)
a.cellType=b
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_promotionheadFrame_cell")
a:addChild(a.panel)
a.teamIconImg=a.panel:getUIByName("Image_teamIcon")
a.frameImg=a.panel:getUIByName("Image_frame")
a.fcPnl=a.panel:getUIByName("Panel_ZDL")
a.nameLab=a.panel:getUIByName("Label_name")
a.touchPnl=a.panel:getUIByName("Panel_touch")
a.myTeamImg=a.panel:getUIByName("Image_myTeam")
a.isWinImg=a.panel:getUIByName("Image_isWin")
a.fcLab=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a.fcPnl:addChild(a.fcLab)
g.util.addLabelStroke(a.nameLab,ccc3(0x00,0x00,0x00))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setVisible(false)
end
function setData(a,b,c)
if teamBattleCSProxy.pPlayerLists[a.cellType][b]then
a.data=teamBattleCSProxy.pPlayerLists[a.cellType][b][c]
else
a.data=nil
end
if teamBattleCSProxy.promotionList[a.cellType][b]then
a.isWin=teamBattleCSProxy.promotionList[a.cellType][b][c]
else
a.isWin=2
end
local d=a.data
if d then
a:setVisible(true)
a.teamIconImg:loadTexture(teamBattleCSProxy:getTeamIconById(d.team_icon))
a.nameLab:setText(string.format("%s.S%d",d.name,d.server_id%10000))
a.fcLab:setText(d.fight_force)
if b==3 then
a.isWinImg:setVisible(true)
a.isWinImg:loadTexture(string.format("%spublic_icon_legend_success.png",g.resPathConst.PublicSourceIcon))
g.util:shader(a.teamIconImg,0,true)
g.util:shader(a.frameImg,0,true)
elseif b==4 and a.cellType==1 then
a.isWinImg:setVisible(true)
a.isWinImg:loadTexture(string.format("%spublic_icon_legend_success.png",g.resPathConst.PublicSourceIcon))
g.util:shader(a.teamIconImg,0,true)
g.util:shader(a.frameImg,0,true)
else
if a.isWin==2 then
a.isWinImg:setVisible(false)
g.util:shader(a.teamIconImg,0,true)
g.util:shader(a.frameImg,0,true)
elseif a.isWin==1 then
a.isWinImg:setVisible(true)
a.isWinImg:loadTexture(string.format("%spublic_icon_legend_success.png",g.resPathConst.PublicSourceIcon))
g.util:shader(a.teamIconImg,0,true)
g.util:shader(a.frameImg,0,true)
else
a.isWinImg:setVisible(true)
a.isWinImg:loadTexture(string.format("%spublic_icon_legend_fail.png",g.resPathConst.PublicSourceIcon))
g.util:shader(a.teamIconImg,1,true)
g.util:shader(a.frameImg,1,true)
end
end
if b>=4 then
a.frameImg:setVisible(false)
a.teamIconImg:setScale(1.3)
a.panel:setPosition(ccp(0,10))
else
a.frameImg:setVisible(true)
a.teamIconImg:setScale(1)
a.panel:setPosition(ccp(0,0))
end
local e=teamBattleCSProxy.team
if e then
if d.tid==e.tid then
a.myTeamImg:setVisible(true)
else
a.myTeamImg:setVisible(false)
end
else
a.myTeamImg:setVisible(false)
end
else
a:setVisible(false)
end
end
function createTabEvent(a)
local b={}
b["Panel_touch"]=
function()
teamBattleCSProxy:getTeamFormationByTid(a.data.tid)
end
return b
end
_B(_M,"createTabSound",2006,"createInstance",199,"dispose",976) end)
_R("game/modules/teamBattleCS/component/TeamBattleCSPromotionRewardItem",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",5265)
function setData(a,b,c)
super.setData(a,b,c)
local d=g.databaseManager.teamBattleCSPromotionRewardRD:getRowById(b)
local e=d.reward
for f,h in ipairs(e)do
rewardIcon=g.priceIconFactory:createIconByTable(h,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
local i=g.priceIconFactory:getNameByTable(h)
local j=g.priceIconFactory:getPriceQualityByTypeAndID(h[1],h[2])
a.rewardLV:pushBackCustomItem(rewardIcon)
end
a.rankLab:setText(d.des)
end
_B(_M,"clearData",1284,"dispose",224) end)
_R("game/modules/teamBattleCS/component/TeamBattleCSRankListItem",function(...) module(...,_SM"ranklist.components.RanklistBaseContentCell",_PS)
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
_B(_M,"ctor",6569)
function refreshContent(a)
a.groupImg:loadTexture(teamBattleCSProxy:getTeamIconById(a.data.team_icon))
a.nameLab:setText(string.format("%s.S%d",a.data.name,a.data.server_id%10000))
a.scoreLab:setText(a.data.score)
a.fcLab:setText(a.data.fight_force)
end
function getContentPanel(a)return g.baseJsonUI:new("UI_CSTeamBattle_rankListCell_team")end
_B(_M,"clearData",222,"dispose",224) end)
_R("game/modules/teamBattleCS/component/TeamBattleCSReportItem",function(...) module(...,_SU"BaseListViewCell",_PS)
teamBattleCSData=g.mainData.teamBattleCSData
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
NAME_CONST={}
NAME_CONST[3]=lang("translate_1918")
NAME_CONST[5]=lang("translate_1919")
NAME_CONST[6]=lang("translate_1920")
NAME_CONST[7]=lang("translate_1921")
NAME_CONST[8]=lang("ui_4856")
NAME_CONST[9]=lang("translate_1475")
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_zhanJiCell")
a:addChild(a.panel)
a.battleName=a.panel:getUIByName("Label_battleName")
a.rivalName=a.panel:getUIByName("Label_rival_name")
a.scoreLab=a.panel:getUIByName("Label_score")
a.stateImg=a.panel:getUIByName("Image_state")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c,d)
a.data=b
a.index=c
a.battleName:setText(NAME_CONST[b.type])
local e,f
local h,i
if b.attack.tid==teamBattleCSProxy.team.tid then
e=b.attack
h=1
f=b.defend
i=2
else
e=b.defend
h=2
f=b.attack
i=1
end
a.rivalName:setText(string.format("%s.S%d",f.name,f.server_id%10000))
a.scoreLab:setText(string.format("%d:%d",b.score[h],b.score[i]))
local j
if b.score[h]>b.score[i]then
j="word/public_word_sheng"
else
j="word/public_word_bai"
end
a.stateImg:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,j))
end
function createTabEvent(a)
local b={}
b["Button_check"]=
function()
if#a.data.reports>1 then
g.moduleManager.open(g.panelNameConst.teamBattleCSBattleListPanel,a.data)
else
teamBattleCSProxy:getReportByBrid(a.data.reports[1].brid)
end
end
return b
end
_B(_M,"createTabSound",1927,"clearData",222,"dispose",224) end)
_R("game/modules/teamBattleCS/component/TeamBattleCSScoreRewardItem",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",5265)
function setData(a,b,c)
super.setData(a,b,c)
local d=g.databaseManager.teamBattleCSScoreRewardRD:getRowById(b)
local e=d.reward
for f,h in ipairs(e)do
rewardIcon=g.priceIconFactory:createIconByTable(h,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
local i=g.priceIconFactory:getNameByTable(h)
local j=g.priceIconFactory:getPriceQualityByTypeAndID(h[1],h[2])
a.rewardLV:pushBackCustomItem(rewardIcon)
end
a.rankLab:setText(d.des)
end
_B(_M,"clearData",1284,"dispose",224) end)
_R("game/modules/teamBattleCS/component/TeamBattleCSStateProgress",function(...) module(...,seeall("lib.Class"),_PS)
teamBattleCSData=g.mainData.teamBattleCSData
PROGRESS={}
PROGRESS[teamBattleCSData.TIME_START]=0
PROGRESS[teamBattleCSData.TIME_SIGNUP]=1
PROGRESS[teamBattleCSData.TIME_SIGNUP_END]=2
PROGRESS[teamBattleCSData.TIME_SCORE]=3
PROGRESS[teamBattleCSData.TIME_SCORE_END]=5
PROGRESS[teamBattleCSData.TIME_PREPROMOTION]=5
PROGRESS[teamBattleCSData.TIME_32TO16]=7
PROGRESS[teamBattleCSData.TIME_16TO8]=7
PROGRESS[teamBattleCSData.TIME_8TO4]=7
PROGRESS[teamBattleCSData.TIME_4TO2]=7
PROGRESS[teamBattleCSData.TIME_2TO1]=7
PROGRESS[teamBattleCSData.TIME_PROMOTION_END]=9
PROGRESS[teamBattleCSData.TIME_END]=10
TIMES={}
TIMES[1]=teamBattleCSData.TIME_SIGNUP
TIMES[2]=teamBattleCSData.TIME_SCORE
TIMES[3]=teamBattleCSData.TIME_SCORE_END
TIMES[4]=teamBattleCSData.TIME_32TO16
TIMES[5]=teamBattleCSData.TIME_PROMOTION_END
function regUI(a,b,c,d,e)
a.pList=b
a.dTime=c
a.progress=d
a.gap=e
end
function setTimes(a)
for b=1,5 do
local c=os.date("*t",teamBattleCSData.timeTb[TIMES[b]])
a.dTime[b]:setText(string.format("%d.%d",c.month,c.day))
end
end
function setState(a,b)
local c=PROGRESS[b]
local d=math.floor(c/2)+1
for e=1,6 do
if e<=d then
a.pList[e]:loadTexture(string.format("%spublic_icon_got.png",g.resPathConst.PublicSourceIcon))
else
a.pList[e]:loadTexture(string.format("%spublic_icon_getting.png",g.resPathConst.PublicSourceIcon))
end
end
a.progress:setSize(CCSize(c*a.gap,2))
end
_B(_M,"dispose",224) end)
_R("game/modules/teamBattleCS/component/TeamBattleCSTeamListItem",function(...) module(...,_SU"BaseListViewCell",_PS)
teamBattleCSData=g.mainData.teamBattleCSData
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",7034,"setData",7453,"addUserHead",4298,"removeUserHead",3476)
function createTabEvent(a)
local b={}
b["Button_joinIn"]=
function()
if teamBattleCSProxy.team then
local b=function(...)
local b=function(...)
teamBattleCSProxy:joinIn(a.index,a.data.room_id)
end
teamBattleCSProxy:leaveAndEnterTeam(b)
end
g.alertManager:showAlert(lang("translate_1925"),b,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)
else
teamBattleCSProxy:joinIn(a.index,a.data.room_id)
end
end
return b
end
_B(_M,"createTabSound",1954,"clearData",1000,"dispose",224) end)
_R("game/modules/teamBattleCS/component/TeamBattleCSTeamPlayerItem",function(...) module(...,_SU"BaseUI",_PS)
teamBattleCSData=g.mainData.teamBattleCSData
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
FRAME_RATE=UIEffectUtil.FrameRate
READY_IMG_CONST={
"2","","1"
}
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_roomItem")
a:addChild(a.panel)
a.nameLab=a.panel:getUIByName("Label_name")
a.fcLab=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a.fcPnl=a.panel:getUIByName("Panel_zhanli")
a.fcPnl:addChild(a.fcLab)
a.dialogImg=a.panel:getUIByName("Image_chat")
a.dialogLab=a.panel:getUIByName("Label_chat")
a.checkBtn=a.panel:getUIByName("Button_check")
a.readyImg=a.panel:getUIByName("Image_ready")
a.leaderImg=a.panel:getUIByName("Image_leader")
a.kickBtn=a.panel:getUIByName("Button_delete")
a.heroPnl=a.panel:getUIByName("Panel_hero")
a.dialogImg:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c,d)
a:clearData()
a.data=b
if b then
a.index=c
a.parent=d
a.readyImg:loadTexture(string.format("%spublic_icon_ready%s.png",g.resPathConst.PublicSourceIcon,READY_IMG_CONST[c]))
a:addLihuiSprite()
a.nameLab:setText(b.uname)
a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))
a.fcLab:setText(b.fight_force)
if b.isleader==1 then
a.leaderImg:setVisible(true)
else
a.leaderImg:setVisible(false)
end
if b.isready==1 then
a.readyImg:setVisible(true)
else
a.readyImg:setVisible(false)
end
if teamBattleCSProxy:getMyData().isleader==1 and b.isleader==0 and teamBattleCSProxy.timeState==teamBattleCSData.TIME_SIGNUP and not teamBattleCSProxy.team.name then
a.kickBtn:setVisible(true)
else
a.kickBtn:setVisible(false)
end
end
end
_B(_M,"addLihuiSprite",7595,"clearData",3201)
function createTabEvent(a)
local b={}
b["Button_check"]=
function()
teamBattleCSProxy:getMemberFormation(a.data)
end
b["Button_delete"]=
function()
teamBattleCSProxy:kickOut(a.index)
end
return b
end
_B(_M,"playDialog",7420,"createTabSound",3344,"createInstance",199,"dispose",976) end)
_R("game/modules/teamBattleCS/component/TeamBattleCSZhuWeiItem",function(...) module(...,_SU"BaseListViewCell",_PS)
teamBattleCSData=g.mainData.teamBattleCSData
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
HeadIcon=_RU"headIcon.headIcon"
TemplateItem=_RS"item.TemplateItem"
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_promotionZhuwei2_cell")
a:addChild(a.panel)
a.titleImg=a.panel:getUIByName("Image_title")
a.iconImg=a.panel:getUIByName("Image_gu")
a.rewardIcon=a.panel:getUIByName("Image_get_icon")
a.rewardNum=a.panel:getUIByName("Label_money")
a.costIcon=a.panel:getUIByName("Image_icon")
a.costNum=a.panel:getUIByName("Label_consume")
a.NAME_PATH={"public_word_legend_chujizhuwei","public_word_legend_zhongjizhuwei","public_word_legend_gaojizhuwei"}
a.TAG_PATHS={"public_icon_legend_chuji","public_icon_legend_zhongji","public_icon_legend_gaoji"}
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c,d)
super.setData(a,b,c,d)
a.index=c
local e=g.databaseManager.teamBattleCSConfigRD:getRowById(1)
local f=e.cheer_cost[c]
local h=e.cheer_reward[c]
local i=a.NAME_PATH[a.index]
if i then
local j=string.format("%s%s%s.png",g.resPathConst.PublicSource,"word/",i)
a.titleImg:loadTexture(j)
end
local k=a.TAG_PATHS[a.index]
if k then
local l=string.format("%s%s.png",g.resPathConst.PublicSourceIcon,k)
a.iconImg:loadTexture(l)
end
local m=1
local n
if f[1]==g.priceTypeConst.ITEM then
local o=TemplateItem:new(f[2])
n=o.small_pic
m=0.3
else
n=g.priceIconFactory:getPriceIconPath(f[1])
end
if n then
a.costIcon:loadTexture(n)
a.costIcon:setScale(m)
end
a.costNum:setText(tostring(f[3]))
local p=1
local q
if h[1]==g.priceTypeConst.ITEM then
local r=TemplateItem:new(h[2])
q=r.small_pic
p=0.3
else
q=g.priceIconFactory:getPriceIconPath(h[1])
end
if q then
a.rewardIcon:loadTexture(q)
a.rewardIcon:setScale(p)
end
a.rewardNum:setText(tostring(h[3]))
a.costData=f
a.rewardData=h
end
function createTabEvent(a)
local b={}
b["Button_type"]=
function()
teamBattleCSProxy:sendZhuWei(a.data[2],a.index,a.costData)
end
return b
end
_B(_M,"createTabSound",1978,"clearData",222,"dispose",224) end)
_R("game/modules/teamBattleCS/component/TeamBattleCSZhuWeiListItem",function(...) module(...,_SM"ranklist.components.RanklistBaseContentCell",_PS)
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
function ctor(a)
super.ctor(a)
a.groupImg=a.contentPanel:getUIByName("Image_group")
a.nameLab=a.contentPanel:getUIByName("Label_name")
a.rateLab=a.contentPanel:getUIByName("Label_shenglv")
a.fcPnl=a.contentPanel:getUIByName("Panel_fightnum")
a.fcLab=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a.fcPnl:addChild(a.fcLab)
a.contentPanel:addEvent(a:createTabEvent())
a.contentPanel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Button_zhuwei"]=function()
if teamBattleCSProxy:checkCanZhuWeiOne(a.data,type,nil)then
g.moduleManager.open(g.panelNameConst.teamBattleCSZhuWeiPanel,a.data)
end
end
return b
end
function createTabSound(a)
local b={}
b["Button_zhuwei"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
function refreshContent(a)
a.groupImg:loadTexture(teamBattleCSProxy:getTeamIconById(a.data.team_icon))
a.nameLab:setText(a.data.name)
a.rateLab:setText(a.data.score)
a.fcLab:setText(a.data.fight_force)
end
function getContentPanel(a)return g.baseJsonUI:new("UI_CSTeamBattle_promotionZhuwei_cell")end
_B(_M,"clearData",222,"dispose",224) end)
_R("game/modules/teamBattleCS/drag/DragTeamBattleCSFormationItem",function(...) module(...,_SM"teamBattleCS.component.TeamBattleCSFormationItem",_PS)
TeamDragManager=_RM"teamBattleCS.drag.TeamDragManager"
TeamBattleCSFormationItem=_RM"teamBattleCS.component.TeamBattleCSFormationItem"
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
_sourceUI=nil
function ctor(a,b)
super.ctor(a,b)
a:setTouchEnabled(true)
a:regDrag()
end
_B(_M,"setSourceUI",567)
function regDrag(a)
local b=nil
local c=nil
a:addTouchEventListener(
function(d,e)
if(teamBattleCSProxy:getMyData().isleader==0)then
return
end
if e==TOUCH_EVENT_BEGAN then
c=TOUCH_EVENT_BEGAN
AudioEngine.playEffectByID(60)
b=d:convertToNodeSpace(tolua.cast(d:getTouchStartPos(),"CCPoint"))
local f=a:creatDragTemp()
TeamDragManager:ins():setSourceUI(a._sourceUI)
TeamDragManager:ins():addItem(f)
TeamDragManager:ins():moveItem(d:convertToWorldSpace(ccp(0,0)))
TeamDragManager:ins():checkTouchOverSlot()
a:hide(true)
elseif e==TOUCH_EVENT_MOVED then
c=TOUCH_EVENT_MOVED
local g=d:getParent()
local h=tolua.cast(d:getTouchMovePos(),"CCPoint")
local i=ccp(h.x-b.x,h.y-b.y)
TeamDragManager:ins():moveItem(i)
TeamDragManager:ins():checkTouchOverSlot()
elseif e==TOUCH_EVENT_CANCELED then
TeamDragManager:ins():checkTouchOverSlotEnd()
TeamDragManager:ins():removeItem()
a:hide(false)
c=nil
elseif e==TOUCH_EVENT_ENDED then
if(c==TOUCH_EVENT_BEGAN)then
a:onTouchPanel()
elseif(c==TOUCH_EVENT_MOVED)then
local j=tolua.cast(d:getTouchMovePos(),"CCPoint")
local k=tolua.cast(d:getTouchStartPos(),"CCPoint")
a:onTouchMoveEnd(k,j)
end
TeamDragManager:ins():checkTouchOverSlotEnd()
TeamDragManager:ins():removeItem()
a:hide(false)
c=nil
end
end
)
end
_B(_M,"onTouchMoveEnd",5345,"hide",745)
function creatDragTemp(a)
local b=TeamBattleCSFormationItem:new()
b:setMemberInfo(a.member)
return b
end end)
_R("game/modules/teamBattleCS/drag/TeamDragManager",function(...) module(...,seeall("lib.Class"),_PS)
_item=nil
_sourceUI=nil
_itemW=0
_itemH=0
_slotList=nil
_ins=nil
_B(_M,"ins",951,"ctor",209,"setSourceUI",567,"addItem",4999,"moveItem",5122,"removeItem",4547,"regSlot",1258,"clearSlotList",209,"checkTouchOverSlotEnd",5151,"checkTouchOverSlot",4159)
function isPointOutRect(a,b)
local c,d=a._item:getPosition()
local e,f=c+a._itemW/2,d+a._itemH/2
local g=e<b[1]or f<b[2]or e>b[3]or f>b[4]
return g
end end)
_R("game/modules/teamBattleCS/drag/TeamMemberSlot",function(...) module(...,_SU"DragSlot",_PS)
DragTeamBattleCSFormationItem=_RM"teamBattleCS.drag.DragTeamBattleCSFormationItem"
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
TeamDragManager=_RM"teamBattleCS.drag.TeamDragManager"
UIEffectUtil=_RU"UIEffectUtil"
proxy=nil
index=nil
function ctor(a)a.view=nil end
_B(_M,"setIndex",578,"regUI",6606)
function onTouchOver(a,b)
if(a.view)then
a.view:onTouchOver(b)
end
end
function onTouchOverEnd(a,b,c)
local d=b["member"]
if(c)then
if(a.view)then
a.view:onTouchOver(false)
end
if(a.member)then
if(d==a.member)then
return
end
local e=a.item
teamBattleCSProxy:exchangeFormation(c.index,a.index)
else
teamBattleCSProxy:exchangeFormation(c.index,a.index)
end
end
end
function setMemberInfo(a,b)
a:removeMember()
if(b)then
a.member=b
a.view=DragTeamBattleCSFormationItem:new()
a.view:setSourceUI(a)
a.view:setMemberInfo(b)
a.view.index=a.index
a.ui:addChild(a.view)
end
end
function removeMember(a)
a.member=nil
if(a.view)then
a.view:dispose()
a.view:removeFromParentAndCleanup(true)
a.view=nil
end
end
_B(_M,"regImagePlus",36,"playEffect",3540) end)
_R("game/modules/teamBattleCS/fight/TeamBattleCSEndPanel",function(...) module(...,_SU"BasePanel",_PS)
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
CopyAccountDto=_RS"copy.CopyAccountDto"
LEGION_END_TITLE="copy/zhandoushengliTX_hengfu_guang"
LEGION_END="common/juntuanzhandouTX_jiesuan"
LEGION_WINEFFECT="common/juntuanzhandouTX_jiesuan_sheng"
function ctor(a,b,c)
super.ctor(a)
a.dto=c
a:loadRes()
a:initLayout()
a:setBlackBg()
a:initData()
a:showEndEffect()
AudioEngine.playEffectByID(508)
end
function initData(a)
if(a.dto==nil)then
return
end
local b=a.dto["team_win"]
local c=a.dto["team_lose"]
local d=a.dto["winNumMap"]
local e=0
a.uuid_best=nil
a.name_best=nil
for f,h in pairs(d)do
if(h>e)then
e=h
a.uuid_best=f
end
end
for i=1,3 do
local j=b["va_member"][i]
if(j)then
local k=g.databaseManager.heroReader:getRowById(j["utid"])
local l=k["init_quality"]
a.panel:getUIByName("Label_winName"..i):setText(j["uname"])
a.panel:getUIByName("Label_winName"..i):setColor(ccc3(g.qualityColourConst.getColourByQualityId(l)))
a.panel:getUIByName("Label_winAttack"..i):setText(string.format(lang("world_team_9"),d[j["uid"]]or 0))
local m=a:createHeadIcon(j["utid"],j["dress_id"],l)
a.panel:getUIByName("Panel_winHead"..i):addNode(m)
if(j["uid"]==a.uuid_best)then
a.name_best=j["uname"]
end
end
local n=c["va_member"][i]
if(n)then
local o=g.databaseManager.heroReader:getRowById(n["utid"])
local p=o["init_quality"]
a.panel:getUIByName("Label_failName"..i):setText(n["uname"])
a.panel:getUIByName("Label_failName"..i):setColor(ccc3(g.qualityColourConst.getColourByQualityId(p)))
a.panel:getUIByName("Label_failAttack"..i):setText(string.format(lang("world_team_9"),d[n["uid"]]or 0))
local q=a:createHeadIcon(n["utid"],n["dress_id"],p)
a.panel:getUIByName("Panel_failHead"..i):addNode(q)
if(n["uid"]==a.uuid_best)then
a.name_best=n["uname"]
end
end
end
if teamBattleCSProxy.team then
a.is_win=b["tid"]==teamBattleCSProxy.team.tid
if(b["tid"]==teamBattleCSProxy.team.tid)then
a.panel:getUIByName("Image_word_win"):loadTexture("jsonUI/publicSource/word/public_word_wofang3.png")
a.panel:getUIByName("Image_word_fail"):loadTexture("jsonUI/publicSource/word/public_word_difang3.png")
else
a.panel:getUIByName("Image_word_win"):loadTexture("jsonUI/publicSource/word/public_word_difang3.png")
a.panel:getUIByName("Image_word_fail"):loadTexture("jsonUI/publicSource/word/public_word_wofang3.png")
end
else
a.panel:getUIByName("Image_word_win"):loadTexture("jsonUI/publicSource/word/public_word_wofang3.png")
a.panel:getUIByName("Image_word_fail"):loadTexture("jsonUI/publicSource/word/public_word_difang3.png")
end
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_jiesuan")
a:addWidget(a.panel)
a.img_win=a.panel:getUIByName("Image_bgWin")
a.img_lose=a.panel:getUIByName("Image_bgFail")
a.img_vs=a.panel:getUIByName("Image_vs")
a.panel_texiao2=a.panel:getUIByName("Panel_texiao2")
a.panel_win=a.panel:getUIByName("Panel_win")
a.panel_lose=a.panel:getUIByName("Panel_fail")
for b=1,3 do
a["img_win"..b]=a.panel:getUIByName("Image_winBg"..b)
a["img_lose"..b]=a.panel:getUIByName("Image_failBg"..b)
end
a.img_loseEffect=ImageView:create()
a.img_loseEffect:loadTexture("jsonUI/uiSource/clanBattle/clanBattle_bai.png")
a.img_loseEffect:setAnchorPoint(ccp(0,1))
a.panel_lose:addChild(a.img_loseEffect)
end
_B(_M,"createHeadIcon",5297)
function clear(a)a:removeRes()end
_B(_M,"loadRes",2921,"removeRes",2923,"showEndEffect",7918)
function _panelMove(a)
local b=CCArray:create()
b:addObject(CCDelayTime:create(21/60))
local c=CCCallFunc:create(function()
AudioEngine.playEffectByID(418)
end)
b:addObject(c)
a:runAction(CCSequence:create(b))
g.uiEffectUtil:playMoveToThenBack(a.img_win,21,26,-a.img_win:getSize().width,0,2,-22,0)
g.uiEffectUtil:playMoveToThenBack(a.img_lose,21,26,a.img_win:getSize().width,0,2,40,0)
g.uiEffectUtil:playMoveToThenBack(a.img_win1,30,35,-a.img_win1:getSize().width,0,2,-20,0)
g.uiEffectUtil:playMoveToThenBack(a.img_lose1,30,35,a.img_lose1:getSize().width,0,2,20,0)
g.uiEffectUtil:playMoveToThenBack(a.img_win2,32,37,-a.img_win2:getSize().width,0,2,-20,0)
g.uiEffectUtil:playMoveToThenBack(a.img_lose2,32,37,a.img_lose2:getSize().width,0,2,20,0)
g.uiEffectUtil:playMoveToThenBack(a.img_win3,34,39,-a.img_win3:getSize().width,0,2,-20,0)
g.uiEffectUtil:playMoveToThenBack(a.img_lose3,34,39,a.img_lose3:getSize().width,0,2,20,0)
g.uiEffectUtil:playFadeIn(a.img_vs,44,51)
local d=CCArray:create()
d:addObject(CCDelayTime:create(56/60))
local e=CCCallFunc:create(function()
AudioEngine.playEffectByID(415)
end)
d:addObject(e)
a:runAction(CCSequence:create(d))
local f="juntuanzhandouTX_jiesuan_sheng"
local h=g.uiEffectUtil:playArmature(f,f,ccp(0,0),56,a.panel_win)
local i=CCArray:create()
i:addObject(CCDelayTime:create(91/60))
local j=CCCallFunc:create(function()
AudioEngine.playEffectByID(478)
end)
i:addObject(j)
a:runAction(CCSequence:create(i))
local k=function()
local b=CCArray:create()
local c=CCRotateBy:create(6/60,10)
local d=CCRotateBy:create(3/60,5)
b:addObject(c)
b:addObject(d)
a.img_loseEffect:runAction(CCSequence:create(b))
end
g.uiEffectUtil:playFadeIn(a.img_loseEffect,91,101,k)
local l=function()
a:setBlackBg(true)
a:setOutSideClose(true)
end
g.uiEffectUtil:delayDoCallback(a,143,l)
local m=function()
if teamBattleCSProxy.isAutoProgress then
a:close()
end
end
g.uiEffectUtil:delayDoCallback(a,200,m)
end
function close(a)a:showRewardPanel()super.close(a)end
function showRewardPanel(a)
local b=teamBattleCSProxy.tmpData.score
if a.dto.isReport then
g.moduleManager.backScene()
else
local c=CopyAccountDto:new()
c.type=CopyAccountDto.TYPE_TEAM_BATTLE_CS
c.myInfo={name=a.name_best}
c.rewardArray={}
local d
if b>0 then
d="+"..b
else
d=tostring(b)
end
local e={title=lang("translate_1913"),rewardNum=d}
table.insert(c.rewardArray,e)
c.auto_close=teamBattleCSProxy.isAutoProgress
if teamBattleCSProxy.isAutoMatch then
c.backCb=function(...)
g.moduleManager.backScene()
teamBattleCSProxy:match(true)
end
end
if(a.is_win)then
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=c})
else
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=c})
end
end
end
function getName(a)return g.panelNameConst.teamBattleCSEndPanel end end)
_R("game/modules/teamBattleCS/fight/TeamBattleCSReportData",function(...) module(...,seeall("game.gamedata.LegionBattleReportData"),_PS)
_B(_M,"getNeedTeamInfoByData",7872) end)
_R("game/modules/teamBattleCS/fight/TeamBattleCSReportProxy",function(...) module(...,_SC"BaseProxy",_PS)
TeamBattleCSReportData=_RM"teamBattleCS.fight.TeamBattleCSReportData"
CITY_ID=1
ROUND=1
_B(_M,"ins",951)
function parseData(a,b)
local c=b["atkRet"]
local d={}
for e,f in pairs(c["attack_team"].va_member)do
d[tonumber(e)]=f
end
c["attack_team"].va_member=d
local g={}
for h,i in pairs(c["defend_team"].va_member)do
g[tonumber(h)]=i
end
c["defend_team"].va_member=g
a._city_id=CITY_ID
a._round=ROUND
a.battleReporteData=TeamBattleCSReportData:new()
a.battleReporteData:initTeamInfo(a._city_id,a._round,c["attack_team"])
a.battleReporteData:initTeamInfo(a._city_id,a._round,c["defend_team"],true)
a.battleReporteData:setAttackInfo(a._city_id,a._round,c["atkRet"])
a:setFightEndData(c)
end
function setFightEndData(a,b)
a.fightEndData={}
local c={}
for d,e in ipairs(b["atkRet"])do
local f=e[6]
c[f]=c[f]or 0
c[f]=c[f]+1
end
local g=b["winnerTeam"]
a.fightEndData["winNumMap"]=c
a.fightEndData["winnerTeam"]=g
if(b["attack_team"]["tid"]==g)then
a.fightEndData["team_win"]=b["attack_team"]
a.fightEndData["team_lose"]=b["defend_team"]
else
a.fightEndData["team_win"]=b["defend_team"]
a.fightEndData["team_lose"]=b["attack_team"]
end
a.fightEndData.isReport=b.isReport
end
_B(_M,"getCityId",45,"getRound",68,"getMaxFightNum",2970,"getFightEndData",81,"getUserInfoByUid",2885,"getUserInfoByIndex",2884,"getTeamNumber",2313,"getTeamKey",2784,"getStreakNumberByUid",3744,"getStreakData",1589,"getShowStreakRankData",8111,"getAttackInfoByFightNum",3114,"getKillDataByUid",3115) end)
_R("game/modules/teamBattleCS/fight/TeamBattleCSReportScene",function(...) module(...,_SM"legionBattle.fight.report.LegionBattleReportScene",_PS)
TeamBattleCSReportProxy=_RM"teamBattleCS.fight.TeamBattleCSReportProxy"
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
_B(_M,"removeNoter",2,"addNoter",2)
function ctor(a,b,c)
a:clearAllState()
a._is_team_battle_cs=true
a._proxy=TeamBattleCSReportProxy:ins()
a:dataReady()
end
_B(_M,"initLayout",7641)
function initData(a)super.initData(a)a._max_enter_number=5 end
_B(_M,"updateStreakLayer",2)
function showFightEndPanel(a)
local b=a._proxy:getFightEndData()
if a._bgSound then
AudioEngine.stopEffect(a._bgSound)
a._bgSound=nil
end
AudioEngine.pauseMusic()
local c=b
c.callback=function()
a:closeHandler()
teamBattleCSProxy.autoStartLock=false
sendNotification(g.noteConst.WORLD_TEAM_MATCH_CHECK_AUTO_BATTLE)
end
g.moduleManager.open(g.panelNameConst.teamBattleCSEndPanel,c)
end
function getName(a)return g.sceneNameConst.teamBattleCSReportScene end end)
