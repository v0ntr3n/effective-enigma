local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _RC=_P.rc _R(
"game/modules/superMapEmper/enterView/SuperMapTimeUtil",function(...)module(...,_PS)SuperMapEmperConst=_RC
"SuperMapEmperConst"SECONEDS_DAY=24*3600 clanConfig=nil config=nil phaseArry=nil sessionPhasesArry=nil function
getMatchConfigDB(a)local b={}b.function_begin=20240403 b.week_battle_day={6}b.last_days=7 b.process={{200000,204100}}b.
protected_mode=10 b.enter_battlefield=120 b.total_number=1 b.total_combat_power=100 b.sign_in_num=1000 b.stage1_time=600 b.
stage2_time=600 b.stage3_time={180,180,180,180,180,300}b.stage4_time=60 if not config then config=g.databaseManager.
clanContendEmperReader:getRowById(1)end end function getCleanConfigDB(a)if not clanConfig then clanConfig=g.festivalManager:
getDb(g.festivalConst.ACTIVITY_CLAN_BATTLE):getRowById(1)end end function cleanBattleIsOpen(a)if not g.festivalManager:
isOpen(g.festivalConst.ACTIVITY_CLAN_BATTLE)then return false end a:getMatchConfigDB()a:getCleanConfigDB()local b=g.
festivalManager:getDb(g.festivalConst.ACTIVITY_CLAN_BATTLE).startTime local c=clanConfig.activityPreviewTime local d=g.
timeUtil:getSecondByStr(c[1])local e=g.timeManager:getServerTime()return e>b+d end function getRoundAndBeiginTime(a,b)local c
=b or g.timeManager:getServerTime()local d=g.festivalManager:getDb(g.festivalConst.ACTIVITY_CLAN_BATTLE).startTime local e=
config.last_days*SECONEDS_DAY local f=clanConfig.activityPreviewTime local h=g.timeUtil:getSecondByStr(f[1])local i=math.
floor((c-d-h)/e)return i,d+i*e+h end _B(_M,"getTotalSession",195,"getIsMonthly",946)function getCurSessionPhases(a,b)b=b or 1
if not sessionPhasesArry then sessionPhasesArry=a:getSessionPhases()end return sessionPhasesArry[b]end function
getSessionPhases(a)local b={}local c=a:getAllPhases()for d=1,a:getTotalSession()do local e={}for f,g in ipairs(c)do table.
insert(e,g[3],{g[1],g[2]})end table.insert(b,d,e)end return b end _B(_M,"getCurPhases",5820,"getAllPhases",1481)function
reBuildPhase(a)local b=0 local c={}local d=nil local e=config.enter_battlefield local f=config.last_days local h=config.
week_battle_day[1]local i=SuperMapEmperConst.CLANBATTLE_PHASE g.util.dump(clanConfig,"clanConfigclanConfig==========")local j
=clanConfig.clanMateTime local k=clanConfig.rankShowTime local l=clanConfig.activityPreviewTime local m,n=a:_getPhaseRange({l
[1],l[2]},0)local o=m local p=f*SECONEDS_DAY-clanConfig.shifting_time table.insert(c,{b,n-m,i.PREPARATION_PHASE,1})b=n-m
table.insert(c,{b,b+j,i.MATCHING_PHASE,1})b=b+j m,n=a:_getPhaseRange(config.process[1],0)local q=n-m local r={i.
ACTIVITY1_PHASE,i.ACTIVITY2_PHASE,i.ACTIVITY3_PHASE,i.ACTIVITY4_PHASE,i.ACTIVITY5_PHASE,i.ACTIVITY6_PHASE}for s=1,clanConfig.
themeCount do if s==clanConfig.themeCount then table.insert(c,{b,b+m-e,r[s],s})b=b+m-e else n=b+SECONEDS_DAY table.insert(c,{
b,n,r[s],s})b=n end end n=b+e table.insert(c,{b,n,i.COMPETITION_PREPARE,h})table.insert(c,{n,n+config.stage1_time,i.
COMPETITION_BRAWL_PHASE,h})b=n+config.stage1_time table.insert(c,{b,b+config.stage2_time,i.COMPETITION_SECOND,h})b=b+config.
stage2_time local t={"COMPETITION_ROB1","COMPETITION_ROB2","COMPETITION_ROB3","COMPETITION_ROB4","COMPETITION_ROB5",
"COMPETITION_ROB6"}for u,v in ipairs(config.stage3_time)do table.insert(c,{b,b+config.stage3_time[u],i[t[u]],h})b=b+config.
stage3_time[u]end table.insert(c,{b,b+config.stage4_time,i.COMPETITION_REWARD,h})b=b+config.stage4_time table.insert(c,{b,p-k
,i.COMPETITION_BRAWL_DISPLAY_PHASE,h})b=p-k table.insert(c,{b,p,i.COMPETITION_DISPLAY_PHASE,h})table.insert(c,{p,f*
SECONEDS_DAY,i.COMPETITION_CLOSE_PHASE,h})return c end _B(_M,"_getPhaseRange",4965)function getBattleTime(a)local b,c=a:
getRoundAndBeiginTime()local d=a:getCurSessionPhases()[SuperMapEmperConst.CLANBATTLE_PHASE.COMPETITION_BRAWL_PHASE][1]local e
=a:getCurSessionPhases()[SuperMapEmperConst.CLANBATTLE_PHASE.COMPETITION_REWARD][2]return g.timeUtil:getSendTime1(c+d),g.
timeUtil:getSendTime1(c+e)end function getThemeEndTime(a)local b,c=a:getRoundAndBeiginTime()local d=a:getCurSessionPhases()
return d[SuperMapEmperConst.CLANBATTLE_PHASE.COMPETITION_BRAWL_DISPLAY_PHASE][2]+c end function getcountDown(a)local b,c=a:
getRoundAndBeiginTime()local d=a:getCurPhases()return d[3],d[1]+c,d[2]+c,d[4]end function getLastDaycountDown(a)local b,c=a:
getRoundAndBeiginTime()local d=SuperMapEmperConst.CLANBATTLE_PHASE.COMPETITION_BRAWL_DISPLAY_PHASE local e=a:
getCurSessionPhases()return e[d][2]+c end function getTimeByPhase(a,b)local c,d=a:getRoundAndBeiginTime()local e=a:
getCurSessionPhases()[b]return e[1]+d,e[2]+d end end)_R(
"game/modules/superMapEmper/mapView/panels/SuperMapClickBuildingPanel",function()return function(...)module(...,seeall(
"ui.BasePanel"),package.seeall)SuperMapTimeUtil=require("game.modules.superMapEmper.enterView.SuperMapTimeUtil")
LessTimeLabelAdapter=require("ui.LessTimeLabelAdapter")SuperMapMapProxy=require(
"game.modules.superMapEmper.mapView.mapProxy.SuperMapMapProxy")ListViewWithBaseCellAdapter=require(
"ui.ListViewWithBaseCellAdapter")SuperMapClickBuildingCell_1=require(
"game.modules.superMapEmper.mapView.cells.SuperMapClickBuildingCell_1")SuperMapClickBuildingCell_2=require(
"game.modules.superMapEmper.mapView.cells.SuperMapClickBuildingCell_2")function ctor(self,options,data)super.ctor(self,
options,data) if not data then if self.abortCtor then self:abortCtor()else self._closedDuringCtor=true end return end self._proxy=SuperMapMapProxy:ins()self:initData(data)self:initLayout()self:addNoter()self:setOutSideClose(true,
true,true)sendNotification(g.superMapEmperConst.CC_HIDE_MAP_ITEMS,false)end function addNoter(self)regNotification(g.
superMapEmperConst.CC_PUSH_BUILD_GUILD_CHANGE,self.refreshAllQuene,self)regNotification(g.superMapEmperConst.
CC_PUSH_USER_STATE_CHANGE,self.refreshAllQuene,self)regNotification(g.superMapEmperConst.CC_PUSH_BUILD_BATTLE_BEGIN,self.
battleBegin,self)regNotification(g.superMapEmperConst.CC_PUSH_BUILD_BATTLE_END,self.refreshAllQuene,self)regNotification(g.
superMapEmperConst.CC_PUSH_ENTER_MAP,self.refreshAllQuene,self)regNotification(g.superMapEmperConst.CC_PUSH_USER_POS_CHANGE,
self.setButtonState,self)regNotification(g.superMapEmperConst.CC_PUSH_BUILD_HP_CHANGE,self.updateBlood,self)regNotification(g
.superMapEmperConst.CC_NOTE_ENTER_BRAWL,self.updateBlood,self)end function removeNoter(self)if hasNotification(g.
superMapEmperConst.CC_PUSH_BUILD_GUILD_CHANGE,self)then removeNotification(g.superMapEmperConst.CC_PUSH_BUILD_GUILD_CHANGE,
self)end if hasNotification(g.superMapEmperConst.CC_PUSH_USER_STATE_CHANGE,self)then removeNotification(g.superMapEmperConst.
CC_PUSH_USER_STATE_CHANGE,self)end if hasNotification(g.superMapEmperConst.CC_PUSH_BUILD_BATTLE_BEGIN,self)then
removeNotification(g.superMapEmperConst.CC_PUSH_BUILD_BATTLE_BEGIN,self)end if hasNotification(g.superMapEmperConst.
CC_PUSH_BUILD_BATTLE_END,self)then removeNotification(g.superMapEmperConst.CC_PUSH_BUILD_BATTLE_END,self)end if
hasNotification(g.superMapEmperConst.CC_PUSH_ENTER_MAP,self)then removeNotification(g.superMapEmperConst.CC_PUSH_ENTER_MAP,
self)end if hasNotification(g.superMapEmperConst.CC_PUSH_USER_POS_CHANGE,self)then removeNotification(g.superMapEmperConst.
CC_PUSH_USER_POS_CHANGE,self)end if hasNotification(g.superMapEmperConst.CC_PUSH_BUILD_HP_CHANGE,self)then
removeNotification(g.superMapEmperConst.CC_PUSH_BUILD_HP_CHANGE,self)end if hasNotification(g.superMapEmperConst.
CC_NOTE_ENTER_BRAWL,self)then removeNotification(g.superMapEmperConst.CC_NOTE_ENTER_BRAWL,self)end end function getName(self)
return g.panelNameConst.superMapEmperClickBuildingPanel end function initData(self,data)self.data=data self.userData=g.
mainData.superMapEmperMapData.userData self.selfInfo=self.userData:getSelfInfo()self.tileObjectDto=data.tileObjectDto self.
itemData=data.itemData self.isConnect=data.isConnect self.baseUserWarInfo=self._proxy.userData:getSelfBaseUserWarInfo()self.
configReader=g.databaseManager.clanContendEmperReader:getRowById(1)end function initLayout(self)self.panel=g.baseJsonUI:new(
"UI_clanContend_click_build")self:addWidget(self.panel)self.panel:addEvent(self:createTabEvent())self.panel:
addTouchBeginSoundMap(self:createTabSound())self.Panel_touch=self.panel:getUIByName("Panel_touch")self.Panel_attack=self.
panel:getUIByName("Panel_attack")self.Panel_defense=self.panel:getUIByName("Panel_defense")self.Panel_fight=self.panel:
getUIByName("Panel_fight")self.Label_time=self.panel:getUIByName("Label_time")self.Label_xue=self.panel:getUIByName(
"Label_xue")self.ProgressBar_xue=self.panel:getUIByName("ProgressBar_xue")self.Label_fen=self.panel:getUIByName("Label_fen")
self.Image_tipsBg=self.panel:getUIByName("Image_tipsBg")self.Image_open=self.panel:getUIByName("Image_open")self.Button_jiasu
=self.panel:getUIByName("Button_jiasu")self.Button_attack=self.panel:getUIByName("Button_attack")self.Button_cd=self.panel:
getUIByName("Button_cd")self.Button_xingjun=self.panel:getUIByName("Button_xingjun")self.ListView_attack=self.panel:
getUIByName("ListView_attack")self.ListView_defense=self.panel:getUIByName("ListView_defense")self.ListView_fight=self.panel:
getUIByName("ListView_fight")self:initTime()self:updateTime()self:updateScore()self:updateBlood()self:attackList()self:
defenseList()self:fightList()self:setListData()self:setButtonState()self:setSelectBtnState()end function initTime(self)local
curBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId local targetBuildId=self.itemData.BuildId
if self.isConnect~=0 and curBuildId~=self.itemData.BuildId then local isFight,BeginTime=self._proxy:getSelfIsFight()if self.
baseUserWarInfo.State==g.superMapEmperConst.EGuildWarUserState.GWUS_DEF_ATK and not isFight then local cb=function(ret)if ret
.MarchNeedSec and ret.MarchNeedSec~=0 then self.Label_time:setText(g.timeUtil:getTimeString(ret.MarchNeedSec))end end self.
_proxy:sendGetMarchTime(targetBuildId,cb)end end end function updateTime(self)local targetBuildId=self._proxy.userData:
getSelfBaseUserWarInfo().BaseMarch.TargetBuildId local currentBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch
.CurrentBuildId if targetBuildId==self.itemData.BuildId and self.baseUserWarInfo.State==g.superMapEmperConst.
EGuildWarUserState.GWUS_MARCH then local nowTime=g.timeManager:getServerTime()local residue_time=self.baseUserWarInfo.
BaseMarch:getMarchResidue()self:addTime(residue_time)elseif currentBuildId==self.itemData.BuildId and self.baseUserWarInfo.
State==g.superMapEmperConst.EGuildWarUserState.GWUS_DEF_ATK then local isFight,BeginTime=self._proxy:getSelfIsFight()if
isFight then local nowTime=g.timeManager:getServerTime()local residue_time=BeginTime+self.configReader.attackBuild_time-
nowTime self:addTime(residue_time)end end end function addTime(self,residue_time)self:removeTime()self._timeLblAdapter=
LessTimeLabelAdapter:new()self._timeLblAdapter:regInfo(self.Label_time,self._lessTimerChangeFunc,self,self._lessTimerComplete
,self)self._timeLblAdapter:setLessTime(residue_time)end function _lessTimerChangeFunc(self,sec)if not self.baseUserWarInfo.
BaseMarch:isMarchCD()and not self.baseUserWarInfo.BaseMarch:isLimitMarch()then self.Button_jiasu:setTouchEnabled(true)g.util:
shader(self.Button_jiasu,0,true)else g.util:shader(self.Button_jiasu,1,true)end return g.timeUtil:getTimeString(sec)end
function _lessTimerComplete(self)self:removeTime()end function removeTime(self)if self._timeLblAdapter then self.
_timeLblAdapter:dispose()self._timeLblAdapter=nil end end function updateScore(self)local db=self.itemData:getDb()self.
Label_fen:setText(db.build_integral)end function updateBlood(self)local curBlood=self.itemData.BuildHP local totalBlood=self.
itemData:getDb().build_blood self.Label_xue:setText(string.format("%s/%s",curBlood,totalBlood))self.ProgressBar_xue:
setPercent(curBlood/totalBlood*100)end function battleBegin(self,noter)local BattleArmy=noter.data if BattleArmy.DefUid==self
.selfInfo.BaseUserInfo.Uid or BattleArmy.AtkUid==self.selfInfo.BaseUserInfo.Uid then self:updateTime()end self:
refreshAllQuene()end function refreshAllQuene(self)self:setListData()self:setButtonState()end function setListData(self)self.
attQuene,self.defQuene=self._proxy:getAttackerAndDefanceQueneForThree(self.itemData)self.fightQuene=self._proxy:
getBuildFightQueneForTwo(self.itemData)self._proxy:setAutoAttackItemData(self.itemData,self.attQuene)self.
attack_listViewAdapter:resetData(self.attQuene)self.defense_listViewAdapter:resetData(self.defQuene)self.
fight_listViewAdapter:resetData(self.fightQuene)end function attackList(self)self.attack_listViewAdapter=
ListViewWithBaseCellAdapter:new()self.attack_listViewAdapter:regUI(self.ListView_attack,nil,84,5,4,84,0)self.
attack_listViewAdapter:regCellCreater(self.attackListCellBenefitCreater,self)end function defenseList(self)self.
defense_listViewAdapter=ListViewWithBaseCellAdapter:new()self.defense_listViewAdapter:regUI(self.ListView_defense,nil,84,5,4,
84,0)self.defense_listViewAdapter:regCellCreater(self.defenseListCellBenefitCreater,self)end function fightList(self)self.
fight_listViewAdapter=ListViewWithBaseCellAdapter:new()self.fight_listViewAdapter:regUI(self.ListView_fight,nil,84,0,1,84,0)
self.fight_listViewAdapter:regCellCreater(self.fightListCellBenefitCreater,self)end function attackListCellBenefitCreater(
self)local cell=self.attack_listViewAdapter:getCellByCellTypeFromPool("attackList")if cell~=nil then return cell end cell=
SuperMapClickBuildingCell_2:new()cell:setCellType("attackList")return cell end function defenseListCellBenefitCreater(self)
local cell=self.defense_listViewAdapter:getCellByCellTypeFromPool("defenseList")if cell~=nil then return cell end cell=
SuperMapClickBuildingCell_2:new()cell:setCellType("defenseList")return cell end function fightListCellBenefitCreater(self)
local cell=self.fight_listViewAdapter:getCellByCellTypeFromPool("fightList")if cell~=nil then return cell end cell=
SuperMapClickBuildingCell_1:new()cell:setCellType("fightList")return cell end function createTabEvent(self)local tab={}tab[
"Panel_attack"]=function(...)local data=self.data self:close()g.moduleManager.open(g.panelNameConst.
superMapEmperClickBuildingInfoPanel,{data=data,tabId=1})end tab["Panel_defense"]=function(...)local data=self.data self:
close()g.moduleManager.open(g.panelNameConst.superMapEmperClickBuildingInfoPanel,{data=data,tabId=2})end tab["Panel_fight"]=
function(...)local data=self.data self:close()g.moduleManager.open(g.panelNameConst.superMapEmperClickBuildingInfoPanel,{data
=data,tabId=3})end tab["Button_xingjun"]=function(...)if self.isConnect==0 then g.alertSuspend:showAlert(lang(
"translate_3662"))return end local isFight=self._proxy:getSelfIsFight()local targetBuildId=self._proxy.userData:
getSelfBaseUserWarInfo().BaseMarch.TargetBuildId if self.baseUserWarInfo.State==g.superMapEmperConst.EGuildWarUserState.
GWUS_MARCH then if targetBuildId==self.itemData.BuildId then g.alertSuspend:showAlert(lang("translate_3662"))return end end
if not(self.baseUserWarInfo.State==g.superMapEmperConst.EGuildWarUserState.GWUS_DEF_ATK and not isFight)then g.alertSuspend:
showAlert(lang("translate_3662"))return end local cnFun=function()self:updateTime()end self._proxy:sendMarch(self.itemData.
BuildId,cnFun)end tab["Panel_touch"]=function(...)self._proxy:setAutoBattle(not self._proxy.isAutoBattle)self:
setSelectBtnState()end tab["Button_jiasu"]=function(...)if self.baseUserWarInfo.BaseMarch:isLimitMarch()then local
configReader=g.databaseManager.clanContendEmperReader:getRowById(1)local text=string.format(lang("translate_3663"),
configReader.minTime_walk)g.alertSuspend:showAlert(text)return end if not self.baseUserWarInfo.BaseMarch:isMarchCD()then
local configReader=g.databaseManager.clanContendEmperReader:getRowById(1)local text=string.format(lang("translate_3664"),
configReader.gold_walk)local confirmCallback=function()if self.baseUserWarInfo.BaseMarch:isLimitMarch()then local
configReader=g.databaseManager.clanContendEmperReader:getRowById(1)local text=string.format(lang("translate_3663"),
configReader.minTime_walk)g.alertSuspend:showAlert(text)return end if not self:checkGoldNumFull(configReader.gold_walk)then
return end g.util:shader(self.Button_jiasu,1,true)local cbFun=function()g.mainData.userdata:delGoldRecharge(configReader.
gold_walk)self:updateTime()g.alertSuspend:showAlert(lang("translate_3665"))AudioEngine.playEffectByID(787)end self._proxy:
sendMarchSpeedUp(cbFun)end local cancleCallback=function()end local timeDes=lang("ui_4218")local time=self.baseUserWarInfo.
BaseMarch:getMarchResidue()g.alertManager:showTimeAlerTips("functionKey_superMap_marchAcc_timeTips",text,confirmCallback,
cancleCallback,timeDes,time)else g.alertSuspend:showAlert(lang("translate_3642"))end end tab["Button_attack"]=function(...)if
not self._proxy:checkIsAttack(self.itemData,self.attQuene,true)then return end if self._proxy:getAutoCombat()then return end
if self._proxy.isAutoBattle then self._proxy:setAutoAttackItemData(self.itemData,self.attQuene)self:autoAttackHandler()else
self:attackHandler()end end return tab end function createTabSound(self)local tab={}tab["Panel_touch"]=g.soundConst.
SOUND_CHAT_SEND_BTN tab["Panel_attack"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Panel_defense"]=g.soundConst.
SOUND_UI_NORMAL_CLICK tab["Panel_fight"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_jiasu"]=g.soundConst.
SOUND_UI_NORMAL_CLICK tab["Button_xingjun"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_attack"]=g.soundConst.
SOUND_UI_NORMAL_CLICK return tab end function autoAttackHandler(self)self.Button_attack:setVisible(true)g.util:shader(self.
Button_attack,1,true)self._proxy:autoAttackHandler()end function attackHandler(self)local cbFun=function()AudioEngine.
playEffectByID(785)self.Button_attack:setVisible(true)g.util:shader(self.Button_attack,1,true)end self._proxy:sendChallenge(0
,cbFun)end function checkGoldNumFull(self,gold)if g.mainData.userdata.gold>=gold then return true else g.moduleManager.open(g
.panelNameConst.vipNotEnoughPanel,{tip1=lang("buyCoin_4"),tip2=lang("buyCoin_5")})return false end end function
isSameGuildForAttackQuene(self,guildId)local guildId=self.userData.userSelfInfo.BaseUserInfo.GuildId for i,data in ipairs(
self.attQuene)do local userOtherInfo=data.user if userOtherInfo then if guildId~=userOtherInfo.BaseUserInfo.GuildId and
userOtherInfo.BaseUserWarInfo.State==g.superMapEmperConst.EGuildWarUserState.GWUS_DEF_ATK then return false end end end
return true end function setButtonState(self)self.Button_xingjun:setVisible(false)self.Button_jiasu:setVisible(false)self.
Button_attack:setVisible(false)self.Button_cd:setVisible(false)self.Image_tipsBg:setVisible(false)local curBuildId=self.
_proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId local targetBuildId=self._proxy.userData:
getSelfBaseUserWarInfo().BaseMarch.TargetBuildId if self.isConnect==0 then self.Image_tipsBg:setVisible(true)self.
Button_xingjun:setVisible(true)g.util:shader(self.Button_xingjun,1,true)else local isFight=self._proxy:getSelfIsFight()if
self.baseUserWarInfo.State==g.superMapEmperConst.EGuildWarUserState.GWUS_MARCH then if targetBuildId==self.itemData.BuildId
then if not self.baseUserWarInfo.BaseMarch:isMarchCD()and not self.baseUserWarInfo.BaseMarch:isLimitMarch()then self.
Button_jiasu:setVisible(true)self.Button_jiasu:setTouchEnabled(true)g.util:shader(self.Button_jiasu,0,true)else self.
Button_jiasu:setVisible(true)g.util:shader(self.Button_jiasu,1,true)end else self.Button_xingjun:setVisible(true)g.util:
shader(self.Button_xingjun,1,true)end elseif curBuildId==self.itemData.BuildId then local selfGuild=self.userData.
userSelfInfo.BaseUserInfo.GuildId if selfGuild~=self.itemData.GuildId then if not self.itemData:isOccupied()then if not self.
_proxy:getAutoCombat()and not isFight and self:isSameGuildForAttackQuene(selfGuild)and self.baseUserWarInfo.State==g.
superMapEmperConst.EGuildWarUserState.GWUS_DEF_ATK then self.Button_attack:setVisible(true)self.Button_attack:
setTouchEnabled(true)g.util:shader(self.Button_attack,0,true)else self.Button_attack:setVisible(true)g.util:shader(self.
Button_attack,1,true)end else local buildid=self.itemData.BuildId local guildId=self.itemData.GuildId local isEmpty=self.
userData:isEmptyForDefendQuene(buildid,guildId)if isEmpty and not isFight and not self._proxy:getAutoCombat()then self.
Button_attack:setVisible(true)self.Button_attack:setTouchEnabled(true)g.util:shader(self.Button_attack,0,true)else self.
Button_attack:setVisible(true)g.util:shader(self.Button_attack,1,true)end end else self.Button_attack:setVisible(true)g.util:
shader(self.Button_attack,1,true)end else if self.baseUserWarInfo.State==g.superMapEmperConst.EGuildWarUserState.GWUS_DEF_ATK
and not isFight then self.Button_xingjun:setVisible(true)self.Button_xingjun:setTouchEnabled(true)g.util:shader(self.
Button_xingjun,0,true)else self.Button_xingjun:setVisible(true)g.util:shader(self.Button_xingjun,1,true)end end end local
phase,startTime,countTime=SuperMapTimeUtil:getcountDown()if phase==g.superMapEmperConst.COMPETITION_PHASE.
COMPETITION_BRAWL_PHASE then self.Button_attack:setVisible(false)end end function setSelectBtnState(self)if self._proxy.
isAutoBattle then self.Image_open:setVisible(true)else self.Image_open:setVisible(false)end end function dispose(self)self:
removeNoter()self.attack_listViewAdapter:dispose()self.defense_listViewAdapter:dispose()self.fight_listViewAdapter:dispose(
)sendNotification(g.superMapEmperConst.CC_HIDE_MAP_ITEMS,true)self._proxy=nil self:removeTime()super.dispose(self)end end end
,true)_R("game/modules/superMapEmper/mapView/panels/SuperMapClickBuildingPanel_2",function()return function(...)module(...,
seeall("ui.BasePanel"),package.seeall)LessTimeLabelAdapter=require("ui.LessTimeLabelAdapter")SuperMapMapProxy=require(
"game.modules.superMapEmper.mapView.mapProxy.SuperMapMapProxy")ListViewWithBaseCellAdapter=require(
"ui.ListViewWithBaseCellAdapter")SuperMapClickBuildingCell_1=require(
"game.modules.superMapEmper.mapView.cells.SuperMapClickBuildingCell1_2")SuperMapClickBuildingCell_2=require(
"game.modules.superMapEmper.mapView.cells.SuperMapClickBuildingCell2_2")SuperMapClickBuildingNpcCell=require(
"game.modules.superMapEmper.mapView.cells.SuperMapClickBuildingNpcCell")function ctor(self,options,data)super.ctor(self,
options,data) if not data then if self.abortCtor then self:abortCtor()else self._closedDuringCtor=true end return end self._proxy=SuperMapMapProxy:ins()self:initData(data)self:initLayout()self:addNoter()self:setOutSideClose(true,
true,true)sendNotification(g.superMapEmperConst.CC_HIDE_MAP_ITEMS,false)end function addNoter(self)regNotification(g.
superMapEmperConst.CC_PUSH_BUILD_GUILD_CHANGE,self.refreshAllQuene,self)regNotification(g.superMapEmperConst.
CC_PUSH_USER_STATE_CHANGE,self.refreshAllQuene,self)regNotification(g.superMapEmperConst.CC_PUSH_USER_GEMNUM_CHANGE,self.
refreshAllQuene,self)regNotification(g.superMapEmperConst.CC_PUSH_BUILD_BATTLE_BEGIN,self.battleBegin,self)regNotification(g.
superMapEmperConst.CC_PUSH_BUILD_BATTLE_END,self.refreshAllQuene,self)regNotification(g.superMapEmperConst.
CC_PUSH_NPC_LIST_CHANGE,self.refreshAllQuene,self)regNotification(g.superMapEmperConst.CC_PUSH_ENTER_MAP,self.refreshAllQuene
,self)regNotification(g.superMapEmperConst.CC_PUSH_USER_POS_CHANGE,self.setButtonState,self)regNotification(g.
superMapEmperConst.CC_PUSH_BUILD_HP_CHANGE,self.updateBlood,self)regNotification(g.superMapConst.CC_NOTE_GOTO_BATTLE_LIST,
self.gotoBattleList,self)end function removeNoter(self)if hasNotification(g.superMapEmperConst.CC_PUSH_BUILD_GUILD_CHANGE,
self)then removeNotification(g.superMapEmperConst.CC_PUSH_BUILD_GUILD_CHANGE,self)end if hasNotification(g.superMapEmperConst
.CC_PUSH_USER_STATE_CHANGE,self)then removeNotification(g.superMapEmperConst.CC_PUSH_USER_STATE_CHANGE,self)end if
hasNotification(g.superMapEmperConst.CC_PUSH_USER_GEMNUM_CHANGE,self)then removeNotification(g.superMapEmperConst.
CC_PUSH_USER_GEMNUM_CHANGE,self)end if hasNotification(g.superMapEmperConst.CC_PUSH_BUILD_BATTLE_BEGIN,self)then
removeNotification(g.superMapEmperConst.CC_PUSH_BUILD_BATTLE_BEGIN,self)end if hasNotification(g.superMapEmperConst.
CC_PUSH_BUILD_BATTLE_END,self)then removeNotification(g.superMapEmperConst.CC_PUSH_BUILD_BATTLE_END,self)end if
hasNotification(g.superMapEmperConst.CC_PUSH_NPC_LIST_CHANGE,self)then removeNotification(g.superMapEmperConst.
CC_PUSH_NPC_LIST_CHANGE,self)end if hasNotification(g.superMapEmperConst.CC_PUSH_ENTER_MAP,self)then removeNotification(g.
superMapEmperConst.CC_PUSH_ENTER_MAP,self)end if hasNotification(g.superMapEmperConst.CC_PUSH_USER_POS_CHANGE,self)then
removeNotification(g.superMapEmperConst.CC_PUSH_USER_POS_CHANGE,self)end if hasNotification(g.superMapEmperConst.
CC_PUSH_BUILD_HP_CHANGE,self)then removeNotification(g.superMapEmperConst.CC_PUSH_BUILD_HP_CHANGE,self)end if
hasNotification(g.superMapEmperConst.CC_NOTE_GOTO_BATTLE_LIST,self)then removeNotification(g.superMapEmperConst.
CC_NOTE_GOTO_BATTLE_LIST,self)end end function getName(self)return g.panelNameConst.superMapEmperClickBuildingPanel_2 end
function initData(self,data)self.data=data self.userData=g.mainData.superMapEmperMapData.userData self.selfInfo=self.userData
:getSelfInfo()self.tileObjectDto=data.tileObjectDto self.itemData=data.itemData self.isConnect=data.isConnect self.
baseUserWarInfo=self._proxy.userData:getSelfBaseUserWarInfo()self.configReader=g.databaseManager.clanContendEmperReader:
getRowById(1)end function initLayout(self)self.panel=g.baseJsonUI:new("UI_clanContend_click_build2_emper")self:addWidget(self
.panel)self.panel:addEvent(self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())self.Panel_touch=self
.panel:getUIByName("Panel_touch")self.Panel_attack=self.panel:getUIByName("Panel_attack")self.Panel_defense=self.panel:
getUIByName("Panel_defense")self.Panel_fight=self.panel:getUIByName("Panel_fight")self.Label_time=self.panel:getUIByName(
"Label_time")self.Label_xue=self.panel:getUIByName("Label_xue")self.ProgressBar_xue=self.panel:getUIByName("ProgressBar_xue")
self.Label_fen=self.panel:getUIByName("Label_fen")self.Image_tipsBg=self.panel:getUIByName("Image_tipsBg")self.Image_open=
self.panel:getUIByName("Image_open")self.Button_jiasu=self.panel:getUIByName("Button_jiasu")self.Button_attack=self.panel:
getUIByName("Button_attack")self.Button_cd=self.panel:getUIByName("Button_cd")self.Button_xingjun=self.panel:getUIByName(
"Button_xingjun")self.ListView_attack=self.panel:getUIByName("ListView_attack")self.ListView_defense=self.panel:getUIByName(
"ListView_defense")self.ListView_fight=self.panel:getUIByName("ListView_fight")self:initTime()self:updateTime()self:
updateScore()self:updateBlood()self:attackList()self:defenseList()self:fightList()self:setListData()self:setButtonState()self
:setSelectBtnState()end function initTime(self)local curBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.
CurrentBuildId local targetBuildId=self.itemData.BuildId if self.isConnect~=0 and curBuildId~=self.itemData.BuildId then
local isFight,BeginTime=self._proxy:getSelfIsFight()if self.baseUserWarInfo.State==g.superMapEmperConst.EGuildWarUserState.
GWUS_DEF_ATK and not isFight then local cb=function(ret)if ret.MarchNeedSec and ret.MarchNeedSec~=0 then self.Label_time:
setText(g.timeUtil:getTimeString(ret.MarchNeedSec))end end self._proxy:sendGetMarchTime(targetBuildId,cb)end end end function
updateTime(self)local targetBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId local
currentBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId if targetBuildId==self.itemData.BuildId
and self.baseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_MARCH then local nowTime=g.timeManager:getServerTime(
)local residue_time=self.baseUserWarInfo.BaseMarch:getMarchResidue()self:addTime(residue_time)elseif currentBuildId==self.
itemData.BuildId and self.baseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK then local isFight,BeginTime
=self._proxy:getSelfIsFight()if isFight then local nowTime=g.timeManager:getServerTime()local residue_time=BeginTime+self.
configReader.attackBuild_time-nowTime self:addTime(residue_time)end end end function addTime(self,residue_time)self:
removeTime()self._timeLblAdapter=LessTimeLabelAdapter:new()self._timeLblAdapter:regInfo(self.Label_time,self.
_lessTimerChangeFunc,self,self._lessTimerComplete,self)self._timeLblAdapter:setLessTime(residue_time)end function
_lessTimerChangeFunc(self,sec)if not self.baseUserWarInfo.BaseMarch:isMarchCD()and not self.baseUserWarInfo.BaseMarch:
isLimitMarch()then self.Button_jiasu:setTouchEnabled(true)g.util:shader(self.Button_jiasu,0,true)else g.util:shader(self.
Button_jiasu,1,true)end return g.timeUtil:getTimeString(sec)end function _lessTimerComplete(self)self:removeTime()end
function removeTime(self)if self._timeLblAdapter then self._timeLblAdapter:dispose()self._timeLblAdapter=nil end end function
updateScore(self)local db=self.itemData:getDb()self.Label_fen:setText(db.build_integral)end function updateBlood(self)local
curBlood=self.itemData.BuildHP local totalBlood=self.itemData:getDb().build_blood self.Label_xue:setText(string.format(
"%s/%s",curBlood,totalBlood))self.ProgressBar_xue:setPercent(curBlood/totalBlood*100)end function battleBegin(self,noter)
local BattleArmy=noter.data if BattleArmy.DefUid==self.selfInfo.BaseUserInfo.Uid or BattleArmy.AtkUid==self.selfInfo.
BaseUserInfo.Uid then self:updateTime()end self:refreshAllQuene()end function refreshAllQuene(self)self:setListData()self:
setButtonState()end function setListData(self)self.attQuene,self.defQuene=self._proxy:getAttackerAndDefanceQueneForThree(self
.itemData)self.fightQuene=self._proxy:getBuildFightQueneForTwo(self.itemData)self._proxy:setAutoAttackItemData(self.itemData,
self.attQuene)self.attack_listViewAdapter:resetData(self.attQuene)self.defense_listViewAdapter:resetData(self.defQuene)self.
fight_listViewAdapter:resetData(self.fightQuene)end function attackList(self)self.attack_listViewAdapter=
ListViewWithBaseCellAdapter:new()self.attack_listViewAdapter:regUI(self.ListView_attack,nil,124,5,1,366,0)self.
attack_listViewAdapter:regCellCreater(self.attackListCellBenefitCreater,self)end function defenseList(self)self.
defense_listViewAdapter=ListViewWithBaseCellAdapter:new()self.defense_listViewAdapter:regUI(self.ListView_defense,nil,124,5,1
,366,0)self.defense_listViewAdapter:regCellCreater(self.defenseListCellBenefitCreater,self)end function fightList(self)self.
fight_listViewAdapter=ListViewWithBaseCellAdapter:new()self.fight_listViewAdapter:regUI(self.ListView_fight,nil,124,5,1,366,0
)self.fight_listViewAdapter:regCellCreater(self.fightListCellBenefitCreater,self)end function attackListCellBenefitCreater(
self,index,data)if data.isNpc then local cell=self.attack_listViewAdapter:getCellByCellTypeFromPool(
"SuperMapClickBuildingNpcCell")if cell~=nil then return cell end cell=SuperMapClickBuildingNpcCell:new()cell:setCellType(
"SuperMapClickBuildingNpcCell")return cell else local cell=self.attack_listViewAdapter:getCellByCellTypeFromPool(
"SuperMapClickBuildingCell_2")if cell~=nil then return cell end cell=SuperMapClickBuildingCell_2:new()cell:setCellType(
"SuperMapClickBuildingCell_2")return cell end end function defenseListCellBenefitCreater(self)local cell=self.
defense_listViewAdapter:getCellByCellTypeFromPool("defenseList")if cell~=nil then return cell end cell=
SuperMapClickBuildingCell_2:new()cell:setCellType("defenseList")return cell end function fightListCellBenefitCreater(self)
local cell=self.fight_listViewAdapter:getCellByCellTypeFromPool("fightList")if cell~=nil then return cell end cell=
SuperMapClickBuildingCell_1:new()cell:setCellType("fightList")return cell end function gotoBattleList(self,noter)local data=
self.data self:close()g.moduleManager.open(g.panelNameConst.superMapEmperClickBuildingInfoPanel,{data=data,tabId=3})end
function createTabEvent(self)local tab={}tab["Panel_attack"]=function(...)local data=self.data self:close()g.moduleManager.
open(g.panelNameConst.superMapEmperClickBuildingInfoPanel,{data=data,tabId=1})end tab["Panel_defense"]=function(...)local
data=self.data self:close()g.moduleManager.open(g.panelNameConst.superMapEmperClickBuildingInfoPanel,{data=data,tabId=2})end
tab["Panel_fight"]=function(...)local data=self.data self:close()g.moduleManager.open(g.panelNameConst.
superMapEmperClickBuildingInfoPanel,{data=data,tabId=3})end tab["Button_xingjun"]=function(...)if self.isConnect==0 then g.
alertSuspend:showAlert(lang("translate_3662"))return end local isFight=self._proxy:getSelfIsFight()local targetBuildId=self.
_proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId if self.baseUserWarInfo.State==g.superMapEmperConst.
EGuildWarUserState.GWUS_MARCH then if targetBuildId==self.itemData.BuildId then g.alertSuspend:showAlert(lang(
"translate_3662"))return end end if not(self.baseUserWarInfo.State==g.superMapEmperConst.EGuildWarUserState.GWUS_DEF_ATK and
not isFight)then g.alertSuspend:showAlert(lang("translate_3662"))return end local isLimit,reduce_time=self.baseUserWarInfo.
BaseMarch:isLimitMarchToOther()if isLimit then g.alertSuspend:showAlert(string.format(lang("translate_4067"),reduce_time))
return end local cnFun=function()self:updateTime()end self._proxy:sendMarch(self.itemData.BuildId,cnFun)end tab["Panel_touch"
]=function(...)self._proxy:setAutoBattle(not self._proxy.isAutoBattle)self:setSelectBtnState()end tab["Button_jiasu"]=
function(...)if self.baseUserWarInfo.BaseMarch:isLimitMarch()then local configReader=g.databaseManager.clanContendEmperReader
:getRowById(1)local text=string.format(lang("translate_3663"),configReader.minTime_walk)g.alertSuspend:showAlert(text)return
end if not self.baseUserWarInfo.BaseMarch:isMarchCD()then local configReader=g.databaseManager.clanContendEmperReader:
getRowById(1)local text=string.format(lang("translate_3664"),configReader.gold_walk)local confirmCallback=function()if self.
baseUserWarInfo.BaseMarch:isLimitMarch()then local configReader=g.databaseManager.clanContendEmperReader:getRowById(1)local
text=string.format(lang("translate_3663"),configReader.minTime_walk)g.alertSuspend:showAlert(text)return end if not self:
checkGoldNumFull(configReader.gold_walk)then return end g.util:shader(self.Button_jiasu,1,true)local cbFun=function()g.
mainData.userdata:delGoldRecharge(configReader.gold_walk)self:updateTime()g.alertSuspend:showAlert(lang("translate_3665"))
AudioEngine.playEffectByID(787)end self._proxy:sendMarchSpeedUp(cbFun)end local cancleCallback=function()end local timeDes=
lang("ui_4218")local time=self.baseUserWarInfo.BaseMarch:getMarchResidue()g.alertManager:showTimeAlerTips(
"functionKey_superMap_marchAcc_timeTips",text,confirmCallback,cancleCallback,timeDes,time)else g.alertSuspend:showAlert(lang(
"translate_3642"))end end return tab end function createTabSound(self)local tab={}tab["Panel_touch"]=g.soundConst.
SOUND_CHAT_SEND_BTN tab["Panel_attack"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Panel_defense"]=g.soundConst.
SOUND_UI_NORMAL_CLICK tab["Panel_fight"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_jiasu"]=g.soundConst.
SOUND_UI_NORMAL_CLICK tab["Button_xingjun"]=g.soundConst.SOUND_UI_NORMAL_CLICK return tab end function attackHandler(self)
local cbFun=function()AudioEngine.playEffectByID(785)self.Button_attack:setVisible(true)g.util:shader(self.Button_attack,1,
true)end self._proxy:sendChallenge(0,cbFun)end function checkGoldNumFull(self,gold)if g.mainData.userdata.gold>=gold then
return true else g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("buyCoin_4"),tip2=lang("buyCoin_5")})
return false end end function isSameGuildForAttackQuene(self,guildId)local guildId=self.userData.userSelfInfo.BaseUserInfo.
GuildId for i,data in ipairs(self.attQuene)do local userOtherInfo=data.user if userOtherInfo then if guildId~=userOtherInfo.
BaseUserInfo.GuildId and userOtherInfo.BaseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK then return
false end end end return true end function setButtonState(self)self.Button_xingjun:setVisible(false)self.Button_jiasu:
setVisible(false)self.Button_attack:setVisible(false)self.Button_cd:setVisible(false)self.Image_tipsBg:setVisible(false)local
curBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId local targetBuildId=self._proxy.userData:
getSelfBaseUserWarInfo().BaseMarch.TargetBuildId if self.isConnect==0 then self.Image_tipsBg:setVisible(true)self.
Button_xingjun:setVisible(true)g.util:shader(self.Button_xingjun,1,true)else local isFight=self._proxy:getSelfIsFight()if
self.baseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_MARCH then if targetBuildId==self.itemData.BuildId then
if not self.baseUserWarInfo.BaseMarch:isMarchCD()and not self.baseUserWarInfo.BaseMarch:isLimitMarch()then self.Button_jiasu:
setVisible(true)self.Button_jiasu:setTouchEnabled(true)g.util:shader(self.Button_jiasu,0,true)else self.Button_jiasu:
setVisible(true)g.util:shader(self.Button_jiasu,1,true)end else self.Button_xingjun:setVisible(true)g.util:shader(self.
Button_xingjun,1,true)end elseif curBuildId==self.itemData.BuildId then else if self.baseUserWarInfo.State==g.
superMapEmperConst.EGuildWarUserState.GWUS_DEF_ATK and not isFight then self.Button_xingjun:setVisible(true)self.
Button_xingjun:setTouchEnabled(true)g.util:shader(self.Button_xingjun,0,true)else self.Button_xingjun:setVisible(true)g.util:
shader(self.Button_xingjun,1,true)end end end end function setSelectBtnState(self)if self._proxy.isAutoBattle then self.
Image_open:setVisible(true)else self.Image_open:setVisible(false)end end function dispose(self)self:removeNoter()self.
attack_listViewAdapter:dispose()self.defense_listViewAdapter:dispose()self.fight_listViewAdapter:dispose()sendNotification(g.
superMapEmperConst.CC_HIDE_MAP_ITEMS,true)self._proxy=nil self:removeTime()super.dispose(self)end end end,true)
