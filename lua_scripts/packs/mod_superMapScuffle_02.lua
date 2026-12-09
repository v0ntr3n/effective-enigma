local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RM=
_P.rm local _RU=_P.ru _R("game/modules/superMapScuffle/mapView/panels/SuperMapMapViewPanel",function(...)module(...,_SU
"BasePanel",_PS)_B(_M,"dispose",2,"ctor",1762,"initLayout",4908,"createTabEvent",2748,"createTabSound",1920)function getName(
a)return g.panelNameConst.superMapScuffleMapViewPanel end end)_R(
"game/modules/superMapScuffle/mapView/panels/SuperMapRandomBuildingPanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"SuperMapTimeUtil=_RM"superMapScuffle.enterView.SuperMapTimeUtil"
SuperMapRandomBuildingCell=_RM"superMapScuffle.mapView.cells.SuperMapRandomBuildingCell"function dispose(a)if
hasNotification(g.superMapScuffleConst.CC_NOTE_OPEN_RANDOM_BUILD,a)then removeNotification(g.superMapScuffleConst.
CC_NOTE_OPEN_RANDOM_BUILD,a)end if hasNotification(g.superMapScuffleConst.CC_NOTE_CLOSE_RANDOM_BUILD,a)then
removeNotification(g.superMapScuffleConst.CC_NOTE_CLOSE_RANDOM_BUILD,a)end super.dispose(a)end function ctor(a)super.ctor(a)if not g.mainData.superMapScuffleMapData:getItemsData()then a:abortCtor()return end a
:initLayout()a:resetData()a:setOutSideClose(true)regNotification(g.superMapScuffleConst.CC_NOTE_OPEN_RANDOM_BUILD,a.resetData
,a)regNotification(g.superMapScuffleConst.CC_NOTE_CLOSE_RANDOM_BUILD,a.resetData,a)end function resetData(a)local b=g.
mainData.superMapScuffleMapData:getItemsData()local c={}for d,e in ipairs(b:getOpenRandomData())do local f=b.mapObjectsDto:
getTileObjectDtoByCityBuildId(e.BuildId)if f:getShowOfRandomBuild()then table.insert(c,e)end end table.sort(c,function(b,c)
local d=a:getRandomTmpByBuildStartTime(b)local e=a:getRandomTmpByBuildStartTime(c)return d<e end)a._listViewAdapter:
resetData(c)end function getRandomTmpByBuildStartTime(a,b)local c,d=b:getRandomTmp()local e,f,h=SuperMapTimeUtil:
getcountDown()local i=g.timeUtil:getToday0AmTimeStamp(f)local j=i+c+d local k=g.timeManager:getServerTime()local l=(((j-k)>0)
and{j-k}or{0})[1]return l end function initLayout(a)a.panel=g.baseJsonUI:new("UI_clanContend_random")a:addWidget(a.panel)a:
initWidgetVariables(a.panel)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.ListView_qiangdi,
nil,100,5,1,550,0)a._listViewAdapter:regCellCreater(a._cellBenefitCreater,a)end function _cellBenefitCreater(a)local b=a.
_listViewAdapter:getCellByCellTypeFromPool("SuperMapRandomBuildingCell")if b~=nil then return b end b=
SuperMapRandomBuildingCell:new()b:setCellType("SuperMapRandomBuildingCell")return b end function getName(a)return g.
panelNameConst.superMapScuffleRandomBuildingPanel end end)_R("game/modules/superMapScuffle/mapView/panels/SuperMapRankPanel",
function(...)module(...,_SU"BasePanel",_PS)SuperMapProxy=_RM"superMapScuffle.SuperMapProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"SuperMapRankCell=_RM"superMapScuffle.mapView.cells.SuperMapRankCell"SuperMapRanklistTabCell=_RM
"superMapScuffle.mapView.cells.SuperMapRanklistTabCell"SuperMapRanklistSelfNormalItem=_RM
"superMapScuffle.mapView.mapComponent.SuperMapRanklistSelfNormalItem"UIEffectUtil=_RU"UIEffectUtil"_B(_M,"dispose",7500,
"clearData",3975,"ctor",7967,"_dataReady",1555,"addNoter",4754,"removeNoter",3680,"_initLayout",8316,"getButtonListData",6082
,"scrollingEvent",103,"_startMotion",4421,"updateContent",6754,"_onSelectTab",3730,"refreshrankTabIndex",2069,
"refreshContent",7210,"initSelfInfo",4629,"refreshSelfData",4486,"removeHeroArmature",3191,"updateHeroInfo",8235,
"updateSelectIndex",4719,"setHeadImage",7883,"addHeadHandler",1495,"addHeadImage",3775,"removeHeadImage",5955,
"_createTabEvent",2599,"_createTabSound",1920)function getName(a)return g.panelNameConst.superMapScuffleRankPanel end end)_R(
"game/modules/superMapScuffle/mapView/panels/SuperMapRanklistInfoPanel",function(...)module(...,_SM"friend.FriendMorePanel",
_PS)_B(_M,"ctor",5626,"dealButton",6804,"run",6997,"collection",6418,"_openFormation",6704,"friendAtk",5799)function getName(
a)return g.panelNameConst.superMapScuffleRanklistInfoPanel end end)_R(
"game/modules/superMapScuffle/mapView/panels/SuperMapRewardViewPanel",function(...)module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"SuperMapProxy=_RM"superMapScuffle.SuperMapProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"SuperMapRewardViewCell=_RM"superMapScuffle.mapView.cells.SuperMapRewardViewCell"WEEK_REWARD_TYPE
=3 MONTH_REWARD_TYPE=4 WEEK_GEREN_REWARD_TYPE=1 MONTH_GEREN_REWARD_TYPE=2 _B(_M,"dispose",1271,"ctor",3180,"initLayout",8202,
"initList",4837,"_cellBenefitCreater",4096,"tabsHandler",2676)function getName(a)return g.panelNameConst.
superMapScuffleRewardViewPanel end end)_R("game/modules/superMapScuffle/mapView/panels/SuperMapTaskPanel",function(...
)module(...,_SU"BasePanel",_PS)TabButtonList=_RU"TabButtonList"SuperMapProxy=_RM"superMapScuffle.SuperMapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"SuperMapTaskCell=_RM
"superMapScuffle.mapView.cells.SuperMapTaskCell"_B(_M,"dispose",973,"ctor",4255)function _addNoter(a)regNotification(g.
superMapScuffleConst.CC_NOTE_MAP_TASK_RP,a.setBtnRpState,a)end _B(_M,"_removeNoter",2835,"initLayout",8274,"createTabEvent",
2597,"createTabSound",1313,"getAllTaskReward",6105,"canGetReward",7049)function setBtnRpState(a)a.Image_personRed:setVisible(
g.mainData.superMapScuffleTaskData:getSuperMapTaskRpStateByType(1))a.Image_teamRed:setVisible(g.mainData.
superMapScuffleTaskData:getSuperMapTaskRpStateByType(2))a:setAllBtnState()end _B(_M,"setAllBtnState",5855,"initList",4839,
"_cellBenefitCreater",4098,"tabsHandler",4643,"sortByPriority",7887)function getName(a)return g.panelNameConst.
superMapScuffleTaskPanel end end)_R("game/modules/superMapScuffle/mapView/panels/SuperMapClickBuildingPanel",function()return
function(...)module(...,seeall("ui.BasePanel"),package.seeall)SuperMapTimeUtil=require(
"game.modules.superMapScuffle.enterView.SuperMapTimeUtil")LessTimeLabelAdapter=require("ui.LessTimeLabelAdapter")
SuperMapMapProxy=require("game.modules.superMapScuffle.mapView.mapProxy.SuperMapMapProxy")ListViewWithBaseCellAdapter=
require("ui.ListViewWithBaseCellAdapter")SuperMapClickBuildingCell_1=require(
"game.modules.superMapScuffle.mapView.cells.SuperMapClickBuildingCell_1")SuperMapClickBuildingCell_2=require(
"game.modules.superMapScuffle.mapView.cells.SuperMapClickBuildingCell_2")function ctor(self,options,data)super.ctor(self,
options,data) if not data then if self.abortCtor then self:abortCtor()else self._closedDuringCtor=true end return end self._proxy=SuperMapMapProxy:ins()self:initData(data)self:initLayout()self:addNoter()self:setOutSideClose(true,
true,true)sendNotification(g.superMapScuffleConst.CC_HIDE_MAP_ITEMS,false)end function addNoter(self)regNotification(g.
superMapScuffleConst.CC_PUSH_BUILD_GUILD_CHANGE,self.refreshAllQuene,self)regNotification(g.superMapScuffleConst.
CC_PUSH_USER_STATE_CHANGE,self.refreshAllQuene,self)regNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_BEGIN,self.
battleBegin,self)regNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_END,self.refreshAllQuene,self)regNotification(g.
superMapScuffleConst.CC_PUSH_ENTER_MAP,self.refreshAllQuene,self)regNotification(g.superMapScuffleConst.
CC_PUSH_USER_POS_CHANGE,self.setButtonState,self)regNotification(g.superMapScuffleConst.CC_PUSH_BUILD_HP_CHANGE,self.
updateBlood,self)regNotification(g.superMapScuffleConst.CC_NOTE_ENTER_BRAWL,self.updateBlood,self)end function removeNoter(
self)if hasNotification(g.superMapScuffleConst.CC_PUSH_BUILD_GUILD_CHANGE,self)then removeNotification(g.superMapScuffleConst
.CC_PUSH_BUILD_GUILD_CHANGE,self)end if hasNotification(g.superMapScuffleConst.CC_PUSH_USER_STATE_CHANGE,self)then
removeNotification(g.superMapScuffleConst.CC_PUSH_USER_STATE_CHANGE,self)end if hasNotification(g.superMapScuffleConst.
CC_PUSH_BUILD_BATTLE_BEGIN,self)then removeNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_BEGIN,self)end if
hasNotification(g.superMapScuffleConst.CC_PUSH_BUILD_BATTLE_END,self)then removeNotification(g.superMapScuffleConst.
CC_PUSH_BUILD_BATTLE_END,self)end if hasNotification(g.superMapScuffleConst.CC_PUSH_ENTER_MAP,self)then removeNotification(g.
superMapScuffleConst.CC_PUSH_ENTER_MAP,self)end if hasNotification(g.superMapScuffleConst.CC_PUSH_USER_POS_CHANGE,self)then
removeNotification(g.superMapScuffleConst.CC_PUSH_USER_POS_CHANGE,self)end if hasNotification(g.superMapScuffleConst.
CC_PUSH_BUILD_HP_CHANGE,self)then removeNotification(g.superMapScuffleConst.CC_PUSH_BUILD_HP_CHANGE,self)end if
hasNotification(g.superMapScuffleConst.CC_NOTE_ENTER_BRAWL,self)then removeNotification(g.superMapScuffleConst.
CC_NOTE_ENTER_BRAWL,self)end end function getName(self)return g.panelNameConst.superMapScuffleClickBuildingPanel end function
initData(self,data)self.data=data self.userData=g.mainData.superMapScuffleMapData.userData self.selfInfo=self.userData:
getSelfInfo()self.tileObjectDto=data.tileObjectDto self.itemData=data.itemData self.isConnect=data.isConnect self.
baseUserWarInfo=self._proxy.userData:getSelfBaseUserWarInfo()self.configReader=g.databaseManager.clanContendRobReader:
getRowById(1)end function initLayout(self)self.panel=g.baseJsonUI:new("UI_clanContend_click_build")self:addWidget(self.panel)
self.panel:addEvent(self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())self.Panel_touch=self.panel:
getUIByName("Panel_touch")self.Panel_attack=self.panel:getUIByName("Panel_attack")self.Panel_defense=self.panel:getUIByName(
"Panel_defense")self.Panel_fight=self.panel:getUIByName("Panel_fight")self.Label_time=self.panel:getUIByName("Label_time")
self.Label_xue=self.panel:getUIByName("Label_xue")self.ProgressBar_xue=self.panel:getUIByName("ProgressBar_xue")self.
Label_fen=self.panel:getUIByName("Label_fen")self.Image_tipsBg=self.panel:getUIByName("Image_tipsBg")self.Image_open=self.
panel:getUIByName("Image_open")self.Button_jiasu=self.panel:getUIByName("Button_jiasu")self.Button_attack=self.panel:
getUIByName("Button_attack")self.Button_cd=self.panel:getUIByName("Button_cd")self.Button_xingjun=self.panel:getUIByName(
"Button_xingjun")self.ListView_attack=self.panel:getUIByName("ListView_attack")self.ListView_defense=self.panel:getUIByName(
"ListView_defense")self.ListView_fight=self.panel:getUIByName("ListView_fight")self:initTime()self:updateTime()self:
updateScore()self:updateBlood()self:attackList()self:defenseList()self:fightList()self:setListData()self:setButtonState()self
:setSelectBtnState()end function initTime(self)local curBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.
CurrentBuildId local targetBuildId=self.itemData.BuildId if self.isConnect~=0 and curBuildId~=self.itemData.BuildId then
local isFight,BeginTime=self._proxy:getSelfIsFight()if self.baseUserWarInfo.State==g.superMapScuffleConst.EGuildWarUserState.
GWUS_DEF_ATK and not isFight then local cb=function(ret)if ret.MarchNeedSec and ret.MarchNeedSec~=0 then self.Label_time:
setText(g.timeUtil:getTimeString(ret.MarchNeedSec))end end self._proxy:sendGetMarchTime(targetBuildId,cb)end end end function
updateTime(self)local targetBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId local
currentBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId if targetBuildId==self.itemData.BuildId
and self.baseUserWarInfo.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_MARCH then local nowTime=g.timeManager:
getServerTime()local residue_time=self.baseUserWarInfo.BaseMarch:getMarchResidue()self:addTime(residue_time)elseif
currentBuildId==self.itemData.BuildId and self.baseUserWarInfo.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_DEF_ATK
then local isFight,BeginTime=self._proxy:getSelfIsFight()if isFight then local nowTime=g.timeManager:getServerTime()local
residue_time=BeginTime+self.configReader.attackBuild_time-nowTime self:addTime(residue_time)end end end function addTime(self
,residue_time)self:removeTime()self._timeLblAdapter=LessTimeLabelAdapter:new()self._timeLblAdapter:regInfo(self.Label_time,
self._lessTimerChangeFunc,self,self._lessTimerComplete,self)self._timeLblAdapter:setLessTime(residue_time)end function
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
superMapScuffleClickBuildingInfoPanel,{data=data,tabId=1})end tab["Panel_defense"]=function(...)local data=self.data self:
close()g.moduleManager.open(g.panelNameConst.superMapScuffleClickBuildingInfoPanel,{data=data,tabId=2})end tab["Panel_fight"]
=function(...)local data=self.data self:close()g.moduleManager.open(g.panelNameConst.superMapScuffleClickBuildingInfoPanel,{
data=data,tabId=3})end tab["Button_xingjun"]=function(...)if self.isConnect==0 then g.alertSuspend:showAlert(lang(
"translate_3662"))return end local isFight=self._proxy:getSelfIsFight()local targetBuildId=self._proxy.userData:
getSelfBaseUserWarInfo().BaseMarch.TargetBuildId if self.baseUserWarInfo.State==g.superMapScuffleConst.EGuildWarUserState.
GWUS_MARCH then if targetBuildId==self.itemData.BuildId then g.alertSuspend:showAlert(lang("translate_3662"))return end end
if not(self.baseUserWarInfo.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_DEF_ATK and not isFight)then g.alertSuspend
:showAlert(lang("translate_3662"))return end local cnFun=function()self:updateTime()end self._proxy:sendMarch(self.itemData.
BuildId,cnFun)end tab["Panel_touch"]=function(...)self._proxy:setAutoBattle(not self._proxy.isAutoBattle)self:
setSelectBtnState()end tab["Button_jiasu"]=function(...)if self.baseUserWarInfo.BaseMarch:isLimitMarch()then local
configReader=g.databaseManager.clanContendRobReader:getRowById(1)local text=string.format(lang("translate_3663"),configReader
.minTime_walk)g.alertSuspend:showAlert(text)return end if not self.baseUserWarInfo.BaseMarch:isMarchCD()then local
configReader=g.databaseManager.clanContendRobReader:getRowById(1)local text=string.format(lang("translate_3664"),configReader
.gold_walk)local confirmCallback=function()if self.baseUserWarInfo.BaseMarch:isLimitMarch()then local configReader=g.
databaseManager.clanContendRobReader:getRowById(1)local text=string.format(lang("translate_3663"),configReader.minTime_walk)g
.alertSuspend:showAlert(text)return end if not self:checkGoldNumFull(configReader.gold_walk)then return end g.util:shader(
self.Button_jiasu,1,true)local cbFun=function()g.mainData.userdata:delGoldRecharge(configReader.gold_walk)self:updateTime()g.
alertSuspend:showAlert(lang("translate_3665"))AudioEngine.playEffectByID(787)end self._proxy:sendMarchSpeedUp(cbFun)end local
cancleCallback=function()end local timeDes=lang("ui_4218")local time=self.baseUserWarInfo.BaseMarch:getMarchResidue()g.
alertManager:showTimeAlerTips("functionKey_superMap_marchAcc_timeTips",text,confirmCallback,cancleCallback,timeDes,time)else
g.alertSuspend:showAlert(lang("translate_3642"))end end tab["Button_attack"]=function(...)if not self._proxy:checkIsAttack(
self.itemData,self.attQuene,true)then return end if self._proxy:getAutoCombat()then return end if self._proxy.isAutoBattle
then self._proxy:setAutoAttackItemData(self.itemData,self.attQuene)self:autoAttackHandler()else self:attackHandler()end end
return tab end function createTabSound(self)local tab={}tab["Panel_touch"]=g.soundConst.SOUND_CHAT_SEND_BTN tab[
"Panel_attack"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Panel_defense"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Panel_fight"]
=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_jiasu"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_xingjun"]=g.soundConst
.SOUND_UI_NORMAL_CLICK tab["Button_attack"]=g.soundConst.SOUND_UI_NORMAL_CLICK return tab end function autoAttackHandler(self
)self.Button_attack:setVisible(true)g.util:shader(self.Button_attack,1,true)self._proxy:autoAttackHandler()end function
attackHandler(self)local cbFun=function()AudioEngine.playEffectByID(785)self.Button_attack:setVisible(true)g.util:shader(self
.Button_attack,1,true)end self._proxy:sendChallenge(0,cbFun)end function checkGoldNumFull(self,gold)if g.mainData.userdata.
gold>=gold then return true else g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("buyCoin_4"),tip2=lang(
"buyCoin_5")})return false end end function isSameGuildForAttackQuene(self,guildId)local guildId=self.userData.userSelfInfo.
BaseUserInfo.GuildId for i,data in ipairs(self.attQuene)do local userOtherInfo=data.user if userOtherInfo then if guildId~=
userOtherInfo.BaseUserInfo.GuildId and userOtherInfo.BaseUserWarInfo.State==g.superMapScuffleConst.EGuildWarUserState.
GWUS_DEF_ATK then return false end end end return true end function setButtonState(self)self.Button_xingjun:setVisible(false)
self.Button_jiasu:setVisible(false)self.Button_attack:setVisible(false)self.Button_cd:setVisible(false)self.Image_tipsBg:
setVisible(false)local curBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId local targetBuildId=
self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId if self.isConnect==0 then self.Image_tipsBg:setVisible(
true)self.Button_xingjun:setVisible(true)g.util:shader(self.Button_xingjun,1,true)else local isFight=self._proxy:
getSelfIsFight()if self.baseUserWarInfo.State==g.superMapScuffleConst.EGuildWarUserState.GWUS_MARCH then if targetBuildId==
self.itemData.BuildId then if not self.baseUserWarInfo.BaseMarch:isMarchCD()and not self.baseUserWarInfo.BaseMarch:
isLimitMarch()then self.Button_jiasu:setVisible(true)self.Button_jiasu:setTouchEnabled(true)g.util:shader(self.Button_jiasu,0
,true)else self.Button_jiasu:setVisible(true)g.util:shader(self.Button_jiasu,1,true)end else self.Button_xingjun:setVisible(
true)g.util:shader(self.Button_xingjun,1,true)end elseif curBuildId==self.itemData.BuildId then local selfGuild=self.userData
.userSelfInfo.BaseUserInfo.GuildId if selfGuild~=self.itemData.GuildId then if not self.itemData:isOccupied()then if not self
._proxy:getAutoCombat()and not isFight and self:isSameGuildForAttackQuene(selfGuild)and self.baseUserWarInfo.State==g.
superMapScuffleConst.EGuildWarUserState.GWUS_DEF_ATK then self.Button_attack:setVisible(true)self.Button_attack:
setTouchEnabled(true)g.util:shader(self.Button_attack,0,true)else self.Button_attack:setVisible(true)g.util:shader(self.
Button_attack,1,true)end else local buildid=self.itemData.BuildId local guildId=self.itemData.GuildId local isEmpty=self.
userData:isEmptyForDefendQuene(buildid,guildId)if isEmpty and not isFight and not self._proxy:getAutoCombat()then self.
Button_attack:setVisible(true)self.Button_attack:setTouchEnabled(true)g.util:shader(self.Button_attack,0,true)else self.
Button_attack:setVisible(true)g.util:shader(self.Button_attack,1,true)end end else self.Button_attack:setVisible(true)g.util:
shader(self.Button_attack,1,true)end else if self.baseUserWarInfo.State==g.superMapScuffleConst.EGuildWarUserState.
GWUS_DEF_ATK and not isFight then self.Button_xingjun:setVisible(true)self.Button_xingjun:setTouchEnabled(true)g.util:shader(
self.Button_xingjun,0,true)else self.Button_xingjun:setVisible(true)g.util:shader(self.Button_xingjun,1,true)end end end
local phase,startTime,countTime=SuperMapTimeUtil:getcountDown()if phase==g.superMapScuffleConst.COMPETITION_PHASE.
COMPETITION_BRAWL_PHASE then self.Button_attack:setVisible(false)end end function setSelectBtnState(self)if self._proxy.
isAutoBattle then self.Image_open:setVisible(true)else self.Image_open:setVisible(false)end end function dispose(self)self:
removeNoter()self.attack_listViewAdapter:dispose()self.defense_listViewAdapter:dispose()self.fight_listViewAdapter:dispose(
)sendNotification(g.superMapScuffleConst.CC_HIDE_MAP_ITEMS,true)self._proxy=nil self:removeTime()super.dispose(self)end end
end,true)
