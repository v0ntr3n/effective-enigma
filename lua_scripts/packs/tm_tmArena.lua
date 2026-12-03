local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RT=_P.rt local _RS=_P.rs local _RU=_P.ru
_R("game/game_TM/modules_TM/tmArena/TmArenaChallengePanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TmArenaProxy=_RT"tmArena.TmArenaProxy"
ChallengeCell=_RT"tmArena.cell.ChallengeCell"
function getName(a)return g.panelNameConst_TM.tmArenaChallengePanel end
function _addNoter(a)
regNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHWINNER,a.refreshListView,a)
regNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHFREE_CHALLENGE,a.refreshListView,a)
regNotification(g.noteConst_TM.BAG_DATA_CHANGE,a.onBagChange,a)
end
function _removeNoter(a)
if hasNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHWINNER,a)then
removeNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHWINNER,a)
end
if hasNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHFREE_CHALLENGE,a)then
removeNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHFREE_CHALLENGE,a)
end
if hasNotification(g.noteConst_TM.BAG_DATA_CHANGE,a)then
removeNotification(g.noteConst_TM.BAG_DATA_CHANGE,a)
end
end
_B(_M,"ctor",3006,"dataReady",2356,"loadRes",2,"removeRes",2)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_challenge_defender")
a:initWidgetVariables(a.panel)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setOutSideClose(true)
a:initPanel()
end
_B(_M,"createTabEvent",533,"createTabSound",533)
function initPanel(a)a:initListView()a:refreshListView()end
_B(_M,"refreshPanel",159)
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_show,nil,130,8,1)
a._listViewAdapter:regCellCreater(a.cellCreaterFunc,a)
end
function cellCreaterFunc(a)
local b=ChallengeCell:new()
b:setCellType("ChallengeCell")
return b
end
function refreshListView(a)
local b=g.mainData_TM.tmArenaData:getAllUserDto()
a._listViewAdapter:resetData(b)
end
_B(_M,"onBagChange",159,"dispose",4046) end)
_R("game/game_TM/modules_TM/tmArena/TmArenaPanel",function(...) module(...,_SU"BasePanel",_PS)
TmArenaProxy=_RT"tmArena.TmArenaProxy"
WinnerCell=_RT"tmArena.cell.WinnerCell"
ChallengeRewardCell=_RT"tmArena.cell.ChallengeRewardCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ResourcesUI=_RT"uiModule.ResourcesFreeCombineUI"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function getName(a)return g.panelNameConst_TM.tmArenaPanel end
function _addNoter(a)
regNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHWINNER,a.refreshWinner,a)
regNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHFREE,a.setReNodeState,a)
regNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESH_RANKREWARD,a.setReNodeState,a)
regNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHFREE_CHALLENGE,a.refreshFreeChallenge,a)
regNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHCHALLENGE,a.refreshChallengeReward,a)
regNotification(g.noteConst_TM.BAG_DATA_CHANGE,a.onBagChange,a)
end
function _removeNoter(a)
if hasNotification(g.noteConst_TM.NOTE_TM_ARENA_CLOSE,a)then
removeNotification(g.noteConst_TM.NOTE_TM_ARENA_CLOSE,a)
end
if hasNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHWINNER,a)then
removeNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHWINNER,a)
end
if hasNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHFREE,a)then
removeNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHFREE,a)
end
if hasNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESH_RANKREWARD,a)then
removeNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESH_RANKREWARD,a)
end
if hasNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHFREE_CHALLENGE,a)then
removeNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHFREE_CHALLENGE,a)
end
if hasNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHCHALLENGE,a)then
removeNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHCHALLENGE,a)
end
if hasNotification(g.noteConst_TM.BAG_DATA_CHANGE,a)then
removeNotification(g.noteConst_TM.BAG_DATA_CHANGE,a)
end
end
function ctor(a,b,c)
super.ctor(a)
a.proxy=TmArenaProxy:ins()
a.proxy:checkDataAvialable(function()
local b=function()
a:dataReady()
end
a.proxy:sendEnter(b)
end)
end
_B(_M,"dataReady",2356,"loadRes",2,"removeRes",2)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_challenge_main")
a:initWidgetVariables(a.panel)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initData()
a:initPanel()
a:setReNodeState()
end
function createTabEvent(a)
local b={}
b["Button_return"]=function()
a:onClose()
end
b["Button_explain"]=function()
g.moduleManager.open(g.panelNameConst.introductionPanel,137)
end
b["Button_rank"]=function()
if g.mainData_TM.tmArenaData:isSubGroup()then
return
end
g.moduleManager.open(g.panelNameConst_TM.tmArenaRankPanel)
end
b["Button_zhenfa"]=function()
if g.mainData_TM.tmArenaData:isSubGroup()then
return
end
g.moduleManager.open(g.panelNameConst_TM.formationPanel)
end
b["Button_exercise"]=function()
if g.mainData_TM.tmArenaData:isSubGroup()then
return
end
g.moduleManager.open(g.panelNameConst_TM.tmArenaPracticePanel)
end
b["Button_challenge"]=function()
if g.mainData_TM.tmArenaData:isSubGroup()then
return
end
g.moduleManager.open(g.panelNameConst_TM.tmArenaChallengePanel)
end
b["Panel_touch1"]=function()
a:scanHanlder(1)
end
b["Panel_touch2"]=function()
a:scanHanlder(2)
end
b["Panel_touch3"]=function()
a:scanHanlder(3)
end
b["Panel_get"]=function()
if g.mainData_TM.tmArenaData:isSubGroup()then
return
end
a:gainReward()
end
return b
end
function createTabSound(a)
local b={}
b["Button_return"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_explain"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_rank"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhenfa"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_exercise"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_challenge"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_touch1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_touch2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_touch3"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function initData(a)a.winnerArr={}end
function initPanel(a)
local b=g.mainData_TM.tmArenaData:getCurStage()
local c=string.format("challenge_big_%d.png",b)
a.Image_group:loadTexture(string.format("%schallenge/%s",g.resPathConst.UiSource,c))
a:addResourceUI()
a:initChallengeReward()
a:initEndTime()
a:refreshNum()
a:refreshWinner()
end
function addResourceUI(a,b)
if(a._resourcesUI==nil)then
a._resourcesUI=ResourcesUI:new()
a:addChild(a._resourcesUI)
a._resourcesUI:regInfo({{g.priceTypeConst.ITEM,19186}})
end
end
function initChallengeReward(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_reward,nil,100,8,1)
a._listViewAdapter:regCellCreater(a.cellCreaterFunc,a)
a:refreshChallengeReward()
end
function refreshChallengeReward(a)
a.Image_challenge_red:setVisible(g.mainData_TM.tmArenaData:checkRpNode3())
a.Panel_get:setVisible(false)
local b,c=g.mainData_TM.tmArenaData:getFreeNum()
local d=g.mainData_TM.tmArenaData:getArenaConfigDb()
local e=d.freeChallenge_reward
a.Panel_get:setVisible(g.mainData_TM.tmArenaData:checkRpNode3())
local f={}
for h=1,#e do
local i={}
i.isCanReward=c<=0
i.isRewardRec=g.mainData_TM.tmArenaData.isRecClg==1
i.reward=e[h]
table.insert(f,i)
end
a._listViewAdapter:resetData(f)
a._listViewAdapter:centeringContents()
end
function cellCreaterFunc(a)
local b=ChallengeRewardCell:new()
b:setCellType("ChallengeRewardCell")
return b
end
function initEndTime(a)a:addTime()end
function addTime(a,b)
a:removeTime()
local c=g.timeManager:getServerTime()
local d=g.timeUtil:getToday0AmTimeStamp(c)
local e=d+24*60*60
local f=e-c
a.Label_begin_time:setText(g.timeUtil:getTimeString(f))
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_begin_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(f)
end
_B(_M,"_lessTimerChangeFunc",1051)
function _lessTimerComplete(a)a:removeTime()a.proxy:exitTmArena()end
_B(_M,"removeTime",2120)
function refreshNum(a)
local b,c=g.mainData_TM.tmArenaData:getFreeNum()
if c>0 then
a.Panel_free:setVisible(true)
a.Panel_itemFree:setVisible(false)
a.Label_freeName:setText(c)
else
local d=g.mainData_TM.tmArenaData:getItemCost()
local e=g.mainData_TM.bagData:getNumByTempId(d[2])
a.Panel_free:setVisible(false)
a.Panel_itemFree:setVisible(true)
a.Label_itemName:setText(e)
end
end
function refreshWinner(a)
local b=g.mainData_TM.tmArenaData:getAllUserDto()
for c,d in ipairs(b)do
if c>3 then return end
if a.winnerArr[c]then
local e=a.winnerArr[c]
e:updateCell(d)
else
local f=WinnerCell:new()
f:setData(d)
a.winnerArr[c]=f
a["Panel_pos"..c]:addChild(f)
end
end
end
_B(_M,"createLH",36,"refreshPanel",2)
function setReNodeState(a)
a.Image_challengeRed:setVisible(g.mainData_TM.tmArenaData:checkRpNode1())
a.Image_red:setVisible(g.mainData_TM.tmArenaData:checkRpNode2())
end
function refreshFreeChallenge(a)
a:refreshNum()
a.Image_challengeRed:setVisible(g.mainData_TM.tmArenaData:checkRpNode1())
a:refreshChallengeReward()
end
function onClose(a)
local b=function()
a:close()
end
a.proxy:sendLeave(b)
end
function scanHanlder(a,b)
if g.mainData_TM.tmArenaData:isSubGroup()then
return
end
local c=g.mainData_TM.tmArenaData:getAllUserDto()
if c[b]then
a.proxy:getFormation(c[b])
end
end
function gainReward(a)
if g.mainData_TM.tmArenaData:checkRpNode3()then
local b=function()
a:refreshChallengeReward()
end
a.proxy:sendChallengeReward(b)
end
end
function onBagChange(a)a:refreshFreeChallenge()end
function dispose(a)
a:removeTime()
a:_removeNoter()
a:removeRes()
if a._resourcesUI and a._resourcesUI["dispose"]then a._resourcesUI:dispose()end
super.dispose(a)
end end)
_R("game/game_TM/modules_TM/tmArena/TmArenaPracticePanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TmArenaProxy=_RT"tmArena.TmArenaProxy"
PracticeCell=_RT"tmArena.cell.PracticeCell"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function getName(a)return g.panelNameConst_TM.tmArenaPracticePanel end
_B(_M,"_addNoter",2,"_removeNoter",2,"ctor",3006,"dataReady",2356,"loadRes",2,"removeRes",2)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_challenge_practice")
a:initWidgetVariables(a.panel)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setOutSideClose(true)
a.Button_refresh:setVisible(false)
a.Label_cd:setVisible(false)
a:initPanel()
end
function createTabEvent(a)
local b={}
b["Button_refresh"]=function()
a:requestGetInfo()
end
return b
end
function createTabSound(a)
local b={}
b["Button_refresh"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function initPanel(a)a:initListView()a:requestGetInfo()end
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_show,nil,100,8,1)
a._listViewAdapter:regCellCreater(a.cellCreaterFunc,a)
end
function cellCreaterFunc(a)
local b=PracticeCell:new()
b:setCellType("PracticeCell")
return b
end
_B(_M,"refreshListView",931)
function refreshCdBtn(a,b)
b=b or 0
a.Button_refresh:setVisible(true)
local c=g.databaseManager_TM.tmArenaConfigReader:getRowById(1).refresh_cd
if b<=0 then
a.Label_cd:setVisible(false)
a.Button_refresh:setTouchEnabled(true)
g.util:shader(a.Button_refresh,0)
else
a.Button_refresh:setTouchEnabled(false)
g.util:shader(a.Button_refresh,1,true)
a.Label_cd:setVisible(true)
a.Label_cd:setText(string.format(lang("translate_4292"),b))
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_cd,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(b)
end
end
function _lessTimerChangeFunc(a,b)return string.format(lang("translate_4292"),b)end
function _lessTimerComplete(a)
if a["removeTime"]and a["refreshCdBtn"]then
a:removeTime()
a:refreshCdBtn(0)
end
end
_B(_M,"removeTime",2120)
function requestGetInfo(a,b)
local c=function(b)
a:refreshCdBtn(b.matchRefreshTime)
a._listViewAdapter:resetData(b.playerInfo)
end
a.proxy:sendGetMatch(c)
end
function dispose(a)
a:_removeNoter()
a:removeRes()
a:removeTime()
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
super.dispose(a)
end end)
_R("game/game_TM/modules_TM/tmArena/TmArenaProxy",function(...) module(...,_SC"BaseProxy",_PS)
FightProxy=require("game.battle.fight.FightProxy"):ins()
CopyAccountDto=_RS"copy.CopyAccountDto"
FormationProxy=_RT"formation.FormationProxy"
HeroFormationInfo=require("game.game_TM.struct_TM.heroOther.HeroFormationInfo")
BarrageProxy=_RM("barrage.BarrageProxy"):ins()
_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData_TM.tmArenaData}end
function sendEnter(a,b)
g.network:sendMsg(
g.netConst_TM.CS_TM_ARENA_ENTER,
function(a,c)
if a=="ok"then
if b then b()end
end
end,
{}
)
end
function sendLeave(a,b)
g.network:sendMsg(
g.netConst_TM.CS_TM_ARENA_LEAVE,
function(a,c)
if a=="ok"then
if b then b()end
end
end,
{}
)
end
function sendFreeReward(a,b)
g.network:sendMsg(
g.netConst_TM.CS_TM_ARENA_RECTODAYREWARD,
function(a,c)
if a=="ok"then
g.mainData_TM.tmArenaData.isRecDay=1
local d=g.databaseManager_TM.tmArenaConfigReader:getRowById(1).freeGift_reward
g.rewardManager_TM:addRewardsByFixTb(d,false)
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
g.rewardListInfoManager_TM:showInfo(d)
g.mainData_TM.tmArenaData:refreshStage()
sendNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHFREE)
if b then b()end
elseif a=="received"then
g.alertSuspend:showAlert(lang("activity_binding_reward"))
end
end,
{}
)
end
function sendChallengeReward(a,b)
g.network:sendMsg(
g.netConst_TM.CS_TM_ARENA_CHALLENGEREWARD,
function(a,c)
if a=="ok"then
g.mainData_TM.tmArenaData.isRecClg=1
local d=g.databaseManager_TM.tmArenaConfigReader:getRowById(1).freeChallenge_reward
g.rewardManager_TM:addRewardsByFixTb(d,false)
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
g.rewardListInfoManager_TM:showInfo(d)
g.mainData_TM.tmArenaData:refreshStage()
sendNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHCHALLENGE)
if b then b()end
elseif a=="received"then
g.alertSuspend:showAlert(lang("activity_binding_reward"))
end
end,
{}
)
end
function sendRankReward(a,b,c,d)
g.network:sendMsg(
g.netConst_TM.CS_TM_ARENA_RECRANKREWARD,
function(a,e)
if a=="ok"then
for f,h in pairs(g.mainData_TM.tmArenaData.rankInfo or{})do
if h.activityDay==b then
h.isRewardRec=true
end
end
local i={}
for j,k in pairs(c)do
table.insert(i,k.reward)
end
g.rewardManager_TM:addRewardsByFixTb(i,false)
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
g.rewardListInfoManager_TM:showInfo(i)
g.mainData_TM.tmArenaData:refreshStage()
sendNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESH_RANKREWARD)
if d then d()end
end
end,
{b}
)
end
function sendRankUser(a,b)
g.network:sendMsg(
g.netConst_TM.CS_TM_ARENA_GETDEFENDRANK,
function(a,c)
if a.err=="ok"then
if b then b(a)end
elseif a.err=="close"then
g.alertSuspend:showAlert(lang("translate_4285"))
elseif a.err=="regroup"then
g.alertSuspend:showAlert(lang("translate_4286"))
end
end,
{}
)
end
function sendGetMatch(a,b)
g.network:sendMsg(
g.netConst_TM.CS_TM_ARENA_GETMATCHPLAYER,
function(a,c)
if a.err=="ok"or a.err=="incd"then
if b then b(a)end
elseif a.err=="close"then
g.alertSuspend:showAlert(lang("translate_4285"))
elseif a.err=="regroup"then
g.alertSuspend:showAlert(lang("translate_4286"))
end
end,
{}
)
end
function sendResultUser(a,b)
g.network:sendMsg(
g.netConst_TM.CS_TM_ARENA_RESULTRANK,
function(a,c)
if a.err=="ok"then
if b then b(a.rankInfo)end
elseif a.err=="close"then
g.alertSuspend:showAlert(lang("translate_4285"))
elseif a.err=="regroup"then
g.alertSuspend:showAlert(lang("translate_4286"))
end
end,
{}
)
end
function sendAttackMatchPlayer(a,b,c,d)
g.network:sendMsg(
g.netConst_TM.CS_TM_ARENA_ATTACKMATCHPLAYER,
function(b,c)
local e=b.err
if e=="ok"then
local f=b.battleRecord
local h={
isWin=b.isWin,
}
a:onTestAtk(f,h,d)
elseif e=='not winner'then
g.alertSuspend:showAlert(lang("translate_4287"))
elseif e=='close'then
g.alertSuspend:showAlert(lang("translate_4285"))
elseif e=='regroup'then
g.alertSuspend:showAlert(lang("translate_4286"))
elseif e=='in battle'then
g.alertSuspend:showAlert(lang("translate_4288"))
elseif e=='no item'then
g.alertSuspend:showAlert(lang("translate_4289"))
end
end,
{c,b}
)
end
function onTestAtk(a,b,c,d)
local e={}
e["fightReport"]=b
local f=g.mainData_TM.herosData:getMajorHeroInfo()
e["myInfo"]={name=g.mainData_TM.userdata.uname,
fc=g.mainData_TM.userdata.fc,
htid=g.mainData_TM.userdata.utid,
quality=f:getQuality()
}
e["oppoInfo"]={name=d["uname"],
fc=d["fight_force"],
htid=d["utid"],
quality=d["quality"]
}
g.battleManager_TM:creatFight(g.fightConst.TM_COPY_FRIEND,e)
end
function sendChallengeWinner(a,b,c)
g.network:sendMsg(
g.netConst_TM.CS_TM_ARENA_CHALLENGEWINNER,
function(b,c)
local d=b.err
if d=="ok"then
local e,f=g.mainData_TM.tmArenaData:getFreeNum()
local h=g.mainData_TM.tmArenaData:getArenaConfigDb()
local i=nil
if f>0 then
if b.isWin then
i=h.is_win_drop_free
else
i=h.is_loss_drop_free
end
else
if b.isWin then
i=h.is_win_drop
else
i=h.is_loss_drop
end
end
local j=b.battleRecord
local k={
isWin=b.isWin,
drop=i,
}
g.mainData_TM.tmArenaData:addChallengeNum(1)
g.mainData_TM.tmArenaData:refreshStage()
sendNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHFREE_CHALLENGE)
a:onChallenge(j,k)
elseif d=='not winner'then
g.alertSuspend:showAlert(lang("translate_4287"))
elseif d=='close'then
g.alertSuspend:showAlert(lang("translate_4285"))
elseif d=='regroup'then
g.alertSuspend:showAlert(lang("translate_4286"))
elseif d=='in battle'then
g.alertSuspend:showAlert(lang("translate_4288"))
elseif d=='no item'then
g.alertSuspend:showAlert(lang("translate_4289"))
end
end,
{c,b}
)
end
function onChallenge(a,b,c)
BarrageProxy:showBarrageLayer(false)
FightProxy:decodeFightReport(b)
FightProxy:setFightOperateType({1})
FightProxy:setFightBaseData({
bgPic=g.databaseManager.arenaConfigReader:getRowById(1).arena_pic,
isJump=true,
isforceTimeScale1=false,
isTimeMachineAtt=true
})
local d={}
d.battleRecord=b
d.isWin=c.isWin
if c.drop then
d.drop=c.drop
end
d.endCallBack=function(...)
a:fightEndProcess(b,d)
end
g.battleManager_TM:creatFight(g.fightConst.TM_ARENA_FIGHT,d)
end
function fightEndProcess(a,b,c,d)
local e=FightProxy:getUserInfo()
if e then
local f=e["1"]
local h=e["2"]
if c.isWin then
local i=CopyAccountDto:new()
i.type=CopyAccountDto.TYPE_TM_ARENA_COPY
i.myInfo={name=f.uname,fc=f.fight_force,quality=f.fight_force}
i.friendInfo={name=h.uname,fc=h.fight_force,quality=h.fight_force}
i.fightReport=b
i.isHideReplay=true
i.drop=c.drop
i.failLinkedCb=nil
g.moduleManager.open(g.panelNameConst_TM.copySuccessPanel,{dto=i})
else
local j=CopyAccountDto:new()
j.type=CopyAccountDto.TYPE_TM_ARENA_COPY
j.myInfo={name=f.uname,fc=f.fight_force,quality=f.fight_force}
j.friendInfo={name=h.uname,fc=h.fight_force,quality=h.fight_force}
j.fightReport=b
j.isHideReplay=true
j.drop=c.drop
g.moduleManager.open(g.panelNameConst_TM.copyFailPanel,{dto=j})
end
else
g.moduleManager.backScene()
end
end
function getFormation(a,b)
local c,d=b["server_id"],b["pid"]
g.network:sendMsg(g.netConst_TM.CS_TM_ARENA_GETFORMATION,
function(b,c)
a:onGetFormation(b,c)
end,
{c,d}
)
end
_BT(_M,"onGetFormation",5489)
_B(_M,"getRankListData",3962,"getRewardListData",2695)
function getRankUserData(a,b)
local c=function(a)
table.sort(a.rank,function(a,b)
return a.rank<b.rank
end)
if b then b(a)end
end
a:sendRankUser(c)
end
function getRankResultData(a,b)
local c=function(c)
local d=c
table.sort(d,function(a,b)
if a.isRewardRec==true and b.isRewardRec==false then
return false
elseif a.isRewardRec==false and b.isRewardRec==true then
return true
else
return a.activityDay>b.activityDay
end
end)
for e,f in ipairs(d)do
local g=a:getResultReward(f.teamType,f.rank,f.isRewardRec)
f.reward=g
end
if b then b(d)end
end
c(g.mainData_TM.tmArenaData.rankInfo)
end
function getRankRewradData(a,b)
a.rewardData=a.rewardData or{}
if a.rewardData[b]then return a.rewardData[b]end
local c=g.databaseManager_TM.tmArenaRewardReader:getAllIds()
a.rewardData[b]={}
for d,e in ipairs(c)do
local f=g.databaseManager_TM.tmArenaRewardReader:getRowById(e)
if f.rank_type==b then
table.insert(a.rewardData[b],f)
end
end
return a.rewardData[b]
end
function getResultReward(a,b,c,d)
local e=a:getRankRewradData(b)
local f={}
for g,h in ipairs(e)do
if c>=h.rank[1]and c<=h.rank[2]then
for i,j in ipairs(h.reward)do
local k={}
k.isRewardRec=d
k.reward=j
table.insert(f,k)
end
end
end
return f
end
function exitTmArena(a)
sendNotification(g.menuConst_TM.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst_TM.CAMPAIGN_TM_ARENA})
if g.moduleManager.getCurrentSceneName()==g.sceneNameConst_TM.formationScene or g.moduleManager.getCurrentSceneName()==g.sceneNameConst_TM.formationSceneOther then
g.moduleManager.backScene()
g.moduleManager.forceCloseAllPanel()
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_4426"),lang("friend_18"),nil)
elseif g.moduleManager.getCurrentSceneName()==g.sceneNameConst.mainScene_TM then
g.moduleManager.forceCloseAllPanel()
g.moduleManager.open(g.sceneNameConst.mainScene_TM)
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_4426"),lang("friend_18"),nil)
else
g.moduleManager.forceCloseAllPanelByName(g.sceneNameConst.mainScene_TM)
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_4426"),lang("friend_18"),nil)
end
end
function addStarTimer(a)
if a.startTimer then
a.startTimer=g.timerManager:removeTimer(a.startTimer)
a.startTimer=nil
end
local b=g.timeManager:getServerTime()
local c=g.timeUtil:getToday0AmTimeStamp(b)
local d=c+1*60*60
if b<d then
local e=d-b
local f=function(...)
if a.startTimer then
a.startTimer=g.timerManager:removeTimer(a.startTimer)
a.startTimer=nil
end
g.mainData_TM.tmArenaData:resetState()
a:checkDataAvialable(function(...)
end)
a:addStarTimer()
end
if e>=0 then
a.startTimer=g.timerManager:addTimer(e,nil,f,1,nil,nil,0)
else
end
else
local h=c+24*60*60-b
local i=function(...)
if a.startTimer then
a.startTimer=g.timerManager:removeTimer(a.startTimer)
a.startTimer=nil
end
g.mainData_TM.tmArenaData:refreshStage()
a:addStarTimer()
end
if h>=0 then
a.startTimer=g.timerManager:addTimer(h,nil,i,1,nil,nil,0)
else
end
end
end end)
_R("game/game_TM/modules_TM/tmArena/TmArenaRankPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HeadIcon=_RU"headIcon.headIcon"
TmArenaProxy=_RT"tmArena.TmArenaProxy"
RankAccountCell=_RT"tmArena.cell.RankAccountCell"
RankUserCell=_RT"tmArena.cell.RankUserCell"
RankRewardCell=_RT"tmArena.cell.RankRewardCell"
function getName(a)return g.panelNameConst_TM.tmArenaRankPanel end
function addNoter(a)
regNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHFREE,a.refreshRedPoint,a)
regNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESH_RANKREWARD,a.refreshRankReward,a)
end
function removeNoter(a)
if hasNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHFREE,a)then
removeNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHFREE,a)
end
if hasNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESH_RANKREWARD,a)then
removeNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESH_RANKREWARD,a)
end
end
_B(_M,"ctor",3006,"dataReady",2358,"loadRes",2,"removeRes",2)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_challenge_function_total")
a:initWidgetVariables(a.panel)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setOutSideClose(true)
a:initData()
a:initPanel()
a:refreshRedPoint()
end
_B(_M,"createTabEvent",2853,"createTabSound",1948,"initData",8104,"initPanel",3040,"refreshPanel",2)
function initTabBtns(a)
local b={}
a.buttonList={}
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff))
for c,d in pairs(a.tabBtns)do
b[d.btn]=function()
for b,e in pairs(a.tabBtns)do
e.label:setColor(ccc3(191,162,117))
end
d.label:setColor(ccc3(255,255,255))
a:showTabRankView(c)
end
table.insert(a.tabButtons,d.btn)
d.panel:setVisible(false)
end
a.tabButtons:setAllDefaultSound()
a.tabButtons:setBtnList(a.buttonList)
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.tabBtns[a.tabEnum.OP_RANK_USER].btn)
a.tabBtns[a.tabEnum.OP_RANK_USER].label:setColor(ccc3(255,255,255))
a:showTabRankView(a.tabEnum.OP_RANK_USER)
end
function initUserView(a)
a._listViewUserAdapter=ListViewWithBaseCellAdapter:new()
a._listViewUserAdapter:regUI(a.tabBtns[a.tabEnum.OP_RANK_USER].listView,nil,86,8,1)
a._listViewUserAdapter:regCellCreater(a.cellUserFunc,a)
a.tabBtns[a.tabEnum.OP_RANK_USER].listObj=a._listViewUserAdapter
a:initFightForce()
end
function refreshUserView(a,b)
local c=string.format("challenge_small_%d.png",b.teamType or 1)
a.Image_groupName:loadTexture(string.format("%schallenge/%s",g.resPathConst.UiSource,c))
a.Label_player_name:setText(b.uname)
a.Label_name:setText(b.guild_name)
a.Label_score:setText(b.defend_num or 0)
a.Label_title:setVisible(b.rank>3 or b.rank==0)
a.Label_RankOther:setVisible(b.rank>3 or b.rank==0)
a.Image_Rank1:setVisible(b.rank==1)
a.Image_Rank2:setVisible(b.rank==2)
a.Image_Rank3:setVisible(b.rank==3)
if b.rank==0 then
a.Label_RankOther:setText(lang("armRecuit_9"))
else
a.Label_RankOther:setText(b.rank)
end
a:setHeadImage(b)
a:_fcChange(b.fight_force)
end
function initFightForce(a)
a.zhandouliNumber=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.zhandouliNumber:setPosition(ccp(1,0))
a.Panel_ZDL:addChild(a.zhandouliNumber)
a.zhandouliNumber:setScale(1)
end
function _fcChange(a,b)a.zhandouliNumber:setText(g.util.convertNumToShortStr(tonumber(b)))end
_B(_M,"setHeadImage",6870,"_removeHeadImage",2243)
function initAccountView(a)
a._listViewResultAdapter=ListViewWithBaseCellAdapter:new()
a._listViewResultAdapter:regUI(a.tabBtns[a.tabEnum.OP_RANK_RESULT].listView,nil,104,8,1)
a._listViewResultAdapter:regCellCreater(a.cellAccountFunc,a)
a.tabBtns[a.tabEnum.OP_RANK_RESULT].listObj=a._listViewResultAdapter
end
function initRewardView(a)
a._listViewRewardAdapter=ListViewWithBaseCellAdapter:new()
a._listViewRewardAdapter:regUI(a.tabBtns[a.tabEnum.OP_RANK_REWARD].listView,nil,86,8,1)
a._listViewRewardAdapter:regCellCreater(a.cellRewardFunc,a)
a.tabBtns[a.tabEnum.OP_RANK_REWARD].listObj=a._listViewRewardAdapter
end
_B(_M,"initRewardTab",7630,"cellUserFunc",1795,"cellAccountFunc",1793,"cellRewardFunc",1794)
function showTabRankView(a,b)
if not a.tabBtns[b]then
return
end
if a.curRankType and a.tabBtns[a.curRankType]then
a.tabBtns[a.curRankType].panel:setVisible(false)
end
local c=a.tabBtns[b]
if b==a.tabEnum.OP_RANK_REWARD then
a:showTabReward(a.curRewardType)
c.panel:setVisible(true)
else
local d=function(d)
if b==a.tabEnum.OP_RANK_USER then
a:refreshUserView(d.self)
c.listObj:resetData(d.rank)
elseif b==a.tabEnum.OP_RANK_RESULT then
c.listObj:resetData(d)
end
c.panel:setVisible(true)
end
a.proxy:getRankListData(b,d)
end
a.curRankType=b
end
_B(_M,"showTabReward",5517)
function refreshRedPoint(a)
a.Image_red:setVisible(g.mainData_TM.tmArenaData:checkRankRedPoint())
a.Image_giftRed:setVisible(g.mainData_TM.tmArenaData:checkDayRedPoint())
end
_B(_M,"refreshRankReward",1562,"dispose",6568) end)
_R("game/game_TM/modules_TM/tmArena/cell/ChallengeCell",function(...) module(...,_SU"BaseListViewCell",_PS)
TmArenaProxy=_RT"tmArena.TmArenaProxy"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",2417,"getProxy",246)
function createEventTable(a)
local b={}
b["Button_100"]=function()
if not a.data or a.data:isSelf()then
return
end
local b,c=g.mainData_TM.tmArenaData:getFreeNum()
if c<=0 then
local d=g.mainData_TM.tmArenaData:getItemCost()
local e=g.mainData_TM.bagData:getNumByTempId(d[2])
if e<=0 then
g.alertSuspend:showAlert(lang("translate_4291"))
return
end
end
a.proxy:sendChallengeWinner(a.data.pid,a.data.server_id)
end
b["Panel_click"]=function()
if a.data.server_id==g.mainData_TM.userdata.server_id and a.data.pid==g.mainData_TM.userdata.pid then
return
end
a.data.panelType="all_platform"
g.moduleManager.open(g.panelNameConst_TM.ranklistFiendInfoPanel,a.data)
end
return b
end
_B(_M,"createTabSound",3334)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_challenge_defender_cell")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",2020)
function initCell(a)
a:setHeadImage()
a:initFightForce()
a.Label_name:setText(string.format("%s.s%s",a.data.uname,a.data.server_id%10000))
a:refreshBtn()
end
function updateCell(a,b)
a.data=b
a:setHeadImage()
a:_fcChange()
a.Label_name:setText(string.format("%s.s%s",a.data.uname,a.data.server_id%10000))
a:refreshBtn()
end
function refreshBtn(a)
if a.data:isSelf()then
a.Label_101:setVisible(true)
a.Label_free:setVisible(false)
a.Panel_itemFree:setVisible(false)
a.Button_100:setTouchEnabled(false)
g.util:shader(a.Button_100,1,true)
else
a.Label_101:setVisible(false)
a.Label_free:setVisible(true)
a.Panel_itemFree:setVisible(true)
a.Button_100:setTouchEnabled(true)
g.util:shader(a.Button_100,0,true)
a:refreshNum()
end
end
function refreshNum(a)
local b,c=g.mainData_TM.tmArenaData:getFreeNum()
if c>0 then
a.Label_free:setVisible(true)
a.Panel_itemFree:setVisible(false)
else
a.Label_free:setVisible(false)
a.Panel_itemFree:setVisible(true)
local d=g.mainData_TM.tmArenaData:getItemCost()
local e=g.mainData_TM.bagData:getNumByTempId(d[2])
a.Label_freeName:setText(string.format("%d/%d",e,d[3]))
end
end
_B(_M,"initFightForce",5445,"_fcChange",2710)
function setHeadImage(a)
a:_removeHeadImage()
local b=a.data:getShowHeadData()
local c=b.utid
local d=b.quality
local e=b.dress_id
local f=b.avatar_id or 0
local g=b.title_id
a.headImage=HeadIcon:new()
local h={
utid=c,
size=90,
quality=d,
fashionId=e,
frameId=f,
title_id=g,
}
a.headImage:setData(h)
a.Panel_head:addChild(a.headImage)
end
_B(_M,"_removeHeadImage",2243,"setReNodeState",2,"dispose",970) end)
_R("game/game_TM/modules_TM/tmArena/cell/ChallengeRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
UIEffectUtil=_RU"UIEffectUtil"
TmArenaProxy=_RT"tmArena.TmArenaProxy"
_B(_M,"ctor",1757)
function _initProxy(a)a.proxy=TmArenaProxy:ins()end
function _initLayout(a)
g.assetManager:loadRes("common/anjinzhuangbeiTX_saoguang")
a.panel=g.baseJsonUI:new("UI_challenge_item_cell")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
end
function createEventTable(a)
local b={}
b["Panel_50"]=function()
a:onTouchSlot()
end
return b
end
_B(_M,"createTabSound",1995)
function setData(a,b,c)
super.setData(a,b)
a._data=b.reward
a.isRewardRec=b.isRewardRec
a.isCanReward=b.isCanReward
a:initCell()
end
function initCell(a)
if a.itemIcon then
if a.itemIcon["dispose"]then a.itemIcon:dispose()end
a.Image_cost:removeAllChildren()
a.itemIcon=nil
end
a.itemIcon=g.priceIconFactory_TM:createIconByTable(a._data,g.priceTypeConst.TYPE_3,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.Image_item:addChild(a.itemIcon)
a.itemIcon:setAnchorPoint(ccp(0,0))
a.Image_mask:setVisible(a.isRewardRec)
if not a.isRewardRec then
if a.isCanReward then
UIEffectUtil:playArmature("anjinzhuangbeiTX_saoguang",nil,ccp(0,0),0,a.Panel_effect,1,nil,nil,0.70)
else
a.Panel_effect:removeAllChildrenWithCleanup(true)
end
end
end
_B(_M,"onTouchSlot",3298)
function dispose(a)
g.assetManager:removeRes("common/anjinzhuangbeiTX_saoguang")
a.panel=nil
if a.itemIcon then
if a.itemIcon["dispose"]then a.itemIcon:dispose()end
a.Image_item:removeAllChildren()
a.itemIcon=nil
end
super.dispose(a)
end end)
_R("game/game_TM/modules_TM/tmArena/cell/MateriaCell",function(...) module(...,_SU"BaseListViewCell",_PS)
TmArenaProxy=_RT"tmArena.TmArenaProxy"
_B(_M,"ctor",1757)
function _initProxy(a)a.proxy=TmArenaProxy:ins()end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_challenge_result_cell")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
end
_B(_M,"createEventTable",533,"createTabSound",1995,"setData",3867)
function initCell(a)
if a.itemIcon then
if a.itemIcon["dispose"]then a.itemIcon:dispose()end
a.Image_cost:removeAllChildren()
a.itemIcon=nil
end
if a.effectSprite then
a.effectSprite:dispose()
a.effectSprite:removeFromParentAndCleanup(true)
a.effectSprite=nil
end
local b={}
b.type=g.modelConst.MT_NORMALEFFECT
b.motion_id="touxiangkuang_up"
b.path="MagicEffect/"
a.effectSprite=g.actionDisplayManager:getActionSprite(b)
a.effectSprite:playArmature("touxiangkuang_up")
a.effectSprite:playArmatureWithIndex(0)
a.effectSprite:play()
a.effectSprite:setScale(0.8)
a.effectSprite:setAnchorPoint(ccp(0.5,0.5))
a.itemIcon=g.priceIconFactory_TM:createIconByTable(a._data,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.itemIcon:setScale(0.8)
a.itemIcon:setAnchorPoint(ccp(0,0))
a.Image_item:addChild(a.itemIcon)
a.Image_mask:setVisible(a.isRewardRec)
a.itemIcon:addNode(a.effectSprite)
a.effectSprite:setPosition(ccp(a.itemIcon:getSize().width/2,a.itemIcon:getSize().height/2))
a.effectSprite:setVisible(not a.isRewardRec)
end
_B(_M,"onTouchSlot",2,"dispose",4976) end)
_R("game/game_TM/modules_TM/tmArena/cell/PracticeCell",function(...) module(...,_SU"BaseListViewCell",_PS)
TmArenaProxy=_RT"tmArena.TmArenaProxy"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",2417,"getProxy",246)
function createEventTable(a)
local b={}
b["Button_100"]=function()
a.proxy:sendAttackMatchPlayer(a.data.pid,a.data.server_id,a.data)
end
b["Panel_click"]=function()
if a.data.server_id==g.mainData_TM.userdata.server_id and a.data.pid==g.mainData_TM.userdata.pid then
return
end
a.data.panelType="all_platform"
g.moduleManager.open(g.panelNameConst_TM.ranklistFiendInfoPanel,a.data)
end
return b
end
_B(_M,"createTabSound",3334)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_challenge_practice_cell")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",2020)
function initCell(a)
a:setHeadImage()
a:initFightForce()
a.Label_name:setText(string.format("%s.s%s",a.data.uname,a.data.server_id%10000))
end
function updateCell(a)
a:setHeadImage()
a:_fcChange()
a.Label_name:setText(string.format("%s.s%s",a.data.uname,a.data.server_id%10000))
end
_B(_M,"initFightForce",5445,"_fcChange",2710,"setHeadImage",7045,"_removeHeadImage",2243,"setReNodeState",2,"dispose",970) end)
_R("game/game_TM/modules_TM/tmArena/cell/RankAccountCell",function(...) module(...,_SU"BaseListViewCell",_PS)
TmArenaProxy=_RT"tmArena.TmArenaProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
MateriaCell=_RT"tmArena.cell.MateriaCell"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",3060,"getProxy",246,"addNoter",2,"removeNoter",2)
function createEventTable(a)
local b={}
b["Panel_8"]=function()
if a.data.isRewardRec then
return
end
local b=a.proxy:getResultReward(a.data.teamType,a.data.rank,a.data.isRewardRec)
a.proxy:sendRankReward(a.data.activityDay,b)
end
return b
end
_B(_M,"createTabSound",1997)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_challenge_result")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",1238)
function initCell(a)
a.Label_levelNum:setText(a.data.defendNum)
a.Label_rank:setText(string.format(lang("translate_2113"),a.data.rank))
local b=g.timeUtil:getDateByTime(a.data.activityDay)
local c=string.format("%d/%d/%d",b.year,b.month,b.day)
a.Label_date:setText(c)
a:initUserView()
end
function initUserView(a)
a._listViewUserAdapter=ListViewWithBaseCellAdapter:new()
a._listViewUserAdapter:regUI(a.ListView_rewardShow,nil,62,5,1)
a._listViewUserAdapter:regCellCreater(cellCreaterFunc,a)
local b=a.proxy:getResultReward(a.data.teamType,a.data.rank,a.data.isRewardRec)
a._listViewUserAdapter:resetData(b)
end
_B(_M,"cellCreaterFunc",1791,"updateCell",2)
function dispose(a)
if a._listViewUserAdapter then
a._listViewUserAdapter:dispose()
a._listViewUserAdapter=nil
end
a:removeNoter()
super.dispose(a)
end end)
_R("game/game_TM/modules_TM/tmArena/cell/RankRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
TmArenaProxy=_RT"tmArena.TmArenaProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
MateriaCell=_RT"tmArena.cell.MateriaCell"
RewardCell=_RT"tmArena.cell.RewardCell"
_B(_M,"ctor",2417,"getProxy",246,"createEventTable",533,"createTabSound",533,"initLayout",5353,"setData",1238)
function initCell(a)
a.Image_Rank1:setVisible(a.data.rank[1]==1)
a.Image_Rank2:setVisible(a.data.rank[1]==2)
a.Image_Rank3:setVisible(a.data.rank[1]==3)
a.Label_RankOther:setVisible(a.data.rank[1]>3)
if a.data.rank[1]==a.data.rank[2]then
a.Label_RankOther:setText(string.format(lang("translate_2113"),a.data.rank[1]))
else
a.Label_RankOther:setText(string.format(lang("translate_4110"),a.data.rank[1],a.data.rank[2]))
end
a:initUserView()
end
function initUserView(a)
a._listViewUserAdapter=ListViewWithBaseCellAdapter:new()
a._listViewUserAdapter:regUI(a.ListView_reward,nil,80,5,1)
a._listViewUserAdapter:regCellCreater(a.cellCreater,a)
a._listViewUserAdapter:resetData(a.data.reward)
end
_B(_M,"cellCreater",4099,"updateCell",2,"dispose",224) end)
_R("game/game_TM/modules_TM/tmArena/cell/RankUserCell",function(...) module(...,_SU"BaseListViewCell",_PS)
TmArenaProxy=_RT"tmArena.TmArenaProxy"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",2417,"getProxy",246)
_BT(_M,"createEventTable",6209)
_B(_M,"createTabSound",1999)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_challenge_groupRank")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",1238)
function initCell(a)
a.Image_Rank1:setVisible(a.data.rank==1)
a.Image_Rank2:setVisible(a.data.rank==2)
a.Image_Rank3:setVisible(a.data.rank==3)
a.Label_RankOther:setVisible(a.data.rank>3)
a.Label_RankOther:setText(string.format(lang("translate_2113"),a.data.rank))
a.Label_player_name:setText(string.format("%s.s%s",a.data.uname,a.data.server_id%10000))
a.Label_clanName:setText(a.data.guild_name)
a.Label_levelNum:setText(a.data.defend_num)
a:setHeadImage()
a:initFightForce()
end
function initFightForce(a)
a.zhandouliNumber=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.zhandouliNumber:setPosition(ccp(1,0))
a.Panel_combatNum:addChild(a.zhandouliNumber)
a.zhandouliNumber:setScale(1)
a:_fcChange()
end
_B(_M,"_fcChange",2710,"setHeadImage",7045,"_removeHeadImage",2243,"updateCell",2,"dispose",970) end)
_A("game/game_TM/modules_TM/tmArena/cell/RewardCell","game/game_TM/modules_TM/dota/dotaRank/RewardCell")
_R("game/game_TM/modules_TM/tmArena/cell/WinnerCell",function()return function(...)
module(...,seeall("ui.BaseListViewCell"),package.seeall)TmArenaProxy=require("game.game_TM.modules_TM.tmArena.TmArenaProxy")
LihuiSprite=require("ui.lihui.LihuiSprite")
function ctor(self)super.ctor(self)self.proxy=self:getProxy()self:initLayout()end
function getProxy(self)return TmArenaProxy:ins()end
function createEventTable(self)local tab={}return tab end
function createTabSound(self)local tab={}return tab end
function initLayout(self)self.panel=g.baseJsonUI:new("UI_challenge_main_cell")self:initWidgetVariables(self.panel)
self:addChild(self.panel)self.panel:addEvent(self:createEventTable())self.panel:addTouchBeginSoundMap(self:createTabSound())
end function setData(self,data)self.data=data self:initCell()end
function initCell(self)self:refreshName()self:initFightForce()self:addHeroView()end
function updateCell(self,data)self.data=data self:refreshName()self:_fcChange()self:addHeroView()end
function refreshName(self)self.Label_name:setText(string.format("%s.s%s",self.data.uname,self.data.server_id%10000))
end function addHeroView(self)local heroDb=g.databaseManager_TM.heroReader:getRowById(self.data.utid)self:removeHeroArmature()
if(heroDb["lh_id"])then self:addLihuiSprite()else end end
function addLihuiSprite(self)local hero_reader=g.databaseManager.heroReader:getInfoById(self.data.utid)
local lh_id=nil local sex=hero_reader["sex"]if tonumber(self.data.dress_id)and tonumber(self.data.dress_id)>0 then
local record=g.databaseManager.fashionReader:getRowById(self.data.dress_id)lh_id=(record and record["lihui_id"]and record["lihui_id"][sex])or hero_reader["lh_id"]
else lh_id=hero_reader["lh_id"]end if lh_id then self._lihui_sprite=g.spineSpriteManager:getLihuiSprite(lh_id)
self._lihui_sprite:setScale(0.7)self.Panel_hero_position:addChild(self._lihui_sprite)end end
function removeHeroView(self)if(self.armature)then if self.armature.class_name=="LihuiSprite"then self.armature:dispose()
end if self.armature:getParent()then self.armature:removeFromParentAndCleanup(true)end self.armature=nil
end end function addArmature(self)local name=self.heroInfo:getMotionId()self:loadHeroRes(name)local is_dress=self.heroInfo:getIsDress()
local body_effect_list=self.heroInfo["record"]["spine_effect"]local motion_effect=self.heroInfo:getMotionEffect()
if self.heroInfo.isProtagonist then motion_effect=g.databaseManager.heroModelReader:getRowById(name)["motion_effect"]
end if is_dress then body_effect_list=nil end local data={type=g.modelConst.MT_NPC,motion_id=name,npcData={},is_scale=self.heroInfo["record"]["is_scale"],body_effect=body_effect_list,motion_effect=motion_effect}
self.armature=g.actionDisplayManager:creatActionSprite(data)self.armature:setPosition(ccp(165,12))self.armature:setScale(1.25)
self.panel_hero:addNode(self.armature)end
function initFightForce(self)self.zhandouliNumber=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
self.zhandouliNumber:setPosition(ccp(1,0))self.Panel_ZDL:addChild(self.zhandouliNumber)self.zhandouliNumber:setScale(1.2)
self:_fcChange()end function _fcChange(self)self.zhandouliNumber:setText(g.util.convertNumToShortStr(tonumber(self.data.fight_force)))
end function removeHeroArmature(self)if self._lihui_sprite then self._lihui_sprite:dispose()self._lihui_sprite:removeFromParentAndCleanup(true)
end self._lihui_sprite=nil end
function dispose(self)self:removeHeroArmature()self.zhandouliNumber:dispose()super.dispose(self)end
end end,true)
