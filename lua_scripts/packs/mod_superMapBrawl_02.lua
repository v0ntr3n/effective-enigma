local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RM=
_P.rm local _RU=_P.ru _R("game/modules/superMapBrawl/mapView/panels/SuperMapGuidePanel",function(...)module(...,_SU
"BasePanel",_PS)module(...,_SU"BasePanel",_PS)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"EnterViewProxy=_RM"smallGame.enterView.EnterViewProxy"function getName(a)return g.panelNameConst
.superMapBrawlGuidePanel end _B(_M,"addNoter",2,"removeNoter",2)function ctor(a,b,c)super.ctor(a)g.mainData.superMapBrawlData
.isShowGuide=false a:dataReady()end _B(_M,"dataReady",2357,"loadRes",2,"removeRes",2)function _initLayout(a)a.panel=g.
baseJsonUI:new("UI_clanContend_center_war")a:initWidgetVariables(a.panel)a:addWidget(a.panel)a.panel:addEvent(a:
createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:setOutSideClose(true)if a.Label_part3 and a.Label_time3 then local ty=a.Label_time3:getPositionY()-(a.Label_time3:getContentSize().height*0.5)-6 a.Label_part3:setAnchorPoint(ccp(0.5,1))a.Label_part3:setPositionY(ty)end a:initPanel()end _B(_M,
"createTabEvent",533,"createTabSound",533,"initPanel",2,"dispose",1684)end)_R(
"game/modules/superMapBrawl/mapView/panels/SuperMapMapViewPanel",function(...)module(...,_SU"BasePanel",_PS)_B(_M,"dispose",2
,"ctor",1762,"initLayout",4908,"createTabEvent",2748,"createTabSound",1920)function getName(a)return g.panelNameConst.
superMapBrawlMapViewPanel end end)_R("game/modules/superMapBrawl/mapView/panels/SuperMapRankPanel",function(...)module(...,
_SU"BasePanel",_PS)SuperMapProxy=_RM"superMapBrawl.SuperMapProxy"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRankCell=_RM"superMapBrawl.mapView.cells.SuperMapRankCell"SuperMapRanklistTabCell=_RM
"superMapBrawl.mapView.cells.SuperMapRanklistTabCell"SuperMapRanklistSelfNormalItem=_RM
"superMapBrawl.mapView.mapComponent.SuperMapRanklistSelfNormalItem"UIEffectUtil=_RU"UIEffectUtil"_B(_M,"dispose",7500,
"clearData",3975,"ctor",7967,"_dataReady",1555,"addNoter",4754,"removeNoter",3680,"_initLayout",8316,"getButtonListData",6082
,"scrollingEvent",103,"_startMotion",4421,"updateContent",6754,"_onSelectTab",3730,"refreshrankTabIndex",2069,
"refreshContent",7210,"initSelfInfo",4629,"refreshSelfData",4486,"removeHeroArmature",3191,"updateHeroInfo",8235,
"updateSelectIndex",4719,"setHeadImage",7883,"addHeadHandler",1495,"addHeadImage",3775,"removeHeadImage",5955,
"_createTabEvent",2599,"_createTabSound",1920)function getName(a)return g.panelNameConst.superMapBrawlRankPanel end end)_R(
"game/modules/superMapBrawl/mapView/panels/SuperMapRanklistInfoPanel",function(...)module(...,_SM"friend.FriendMorePanel",_PS
)_B(_M,"ctor",5626,"dealButton",6804,"run",6997,"collection",6418,"_openFormation",6704,"friendAtk",5799)function getName(a)
return g.panelNameConst.superMapBrawlRanklistInfoPanel end end)_R(
"game/modules/superMapBrawl/mapView/panels/SuperMapRewardViewPanel",function(...)module(...,_SU"BasePanel",_PS)TabButtonList=
_RU"TabButtonList"SuperMapProxy=_RM"superMapBrawl.SuperMapProxy"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapRewardViewCell=_RM"superMapBrawl.mapView.cells.SuperMapRewardViewCell"WEEK_REWARD_TYPE=3 MONTH_REWARD_TYPE=4
WEEK_GEREN_REWARD_TYPE=1 MONTH_GEREN_REWARD_TYPE=2 _B(_M,"dispose",1271,"ctor",3180,"initLayout",8202,"initList",4837,
"_cellBenefitCreater",4096,"tabsHandler",2676)function getName(a)return g.panelNameConst.superMapBrawlRewardViewPanel end end
)_R("game/modules/superMapBrawl/mapView/panels/SuperMapTaskPanel",function(...)module(...,_SU"BasePanel",_PS)TabButtonList=
_RU"TabButtonList"SuperMapProxy=_RM"superMapBrawl.SuperMapProxy"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SuperMapTaskCell=_RM"superMapBrawl.mapView.cells.SuperMapTaskCell"_B(_M,"dispose",973,"ctor",4255,"_addNoter",1465,
"_removeNoter",2830,"initLayout",8274,"createTabEvent",2597,"createTabSound",1313,"getAllTaskReward",6105,"canGetReward",7049
)function setBtnRpState(a)a.Image_personRed:setVisible(g.mainData.superMapBrawlTaskData:getSuperMapTaskRpStateByType(1))a.
Image_teamRed:setVisible(g.mainData.superMapBrawlTaskData:getSuperMapTaskRpStateByType(2))a:setAllBtnState()end _B(_M,
"setAllBtnState",5855,"initList",4839,"_cellBenefitCreater",4098,"tabsHandler",4643,"sortByPriority",7887)function getName(a)
return g.panelNameConst.superMapBrawlTaskPanel end end)_R("game/modules/superMapBrawl/mapView/panels/SuperMapTransPanel",
function(...)module(...,_SU"BasePanel",_PS)module(...,_SU"BasePanel",_PS)LabelTyperDecorate=_RU"LabelTyperDecorate"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"function ctor(a,b,c)super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a:_initLayout()a._endCb=c.cb a:_resetData(
c.dto)a:setBlackBg(nil,255)a:addEndTimer()end function _initLayout(a)a._template=g.baseJsonUI:new("UI_clanContend_dialog")a:
addWidget(a._template)a._bg=a._template:getUIByName("Image_bg")a.Label_time=a._template:getUIByName("Label_time")a._lbl=
LabelTyperDecorate:new()a._lbl:regLabel(a._template:getUIByName("Label_des"),function()a:_typerEnd()end)end function
_typerEnd(a)a:_clearTyperEndTimer()end function addEndTimer(a)if a._dto.totalTime and a._dto.totalTime>0 then a.totalTime=a.
_dto.totalTime a.Label_time:setText(a.totalTime)local b=function(a,b)return b end a._timeLblAdapter=LessTimeLabelAdapter:new(
)local c=function()a:_lessTimerComplete()a:_dialogEnd()end a._timeLblAdapter:regInfo(a.Label_time,b,a,c,a)a._timeLblAdapter:
setLessTime(a.totalTime)else a:_dialogEnd()end end _B(_M,"_lessTimerComplete",2120,"_clearTyperEndTimer",3195)function
_dialogEnd(a)if a._endCb then a._endCb()end a:close()end function _resetData(a,b)a._dto=b local c=a._template:getUIByName(
"Label_des")c:ignoreContentAdaptWithSize(true)c:setText(b.text)local d=c:getContentSize()local e=d.width+40 local f=d.height+
40 c:ignoreContentAdaptWithSize(false)c:setSize(CCSize(e,f))a._lbl:setText(b.text)end function getName(a)return g.
panelNameConst.superMapTransPanel end _B(_M,"dispose",3557)end)_R(
"game/modules/superMapBrawl/mapView/panels/SuperMapClickBuildingPanel",function()return function(...)module(...,seeall(
"ui.BasePanel"),package.seeall)SuperMapTimeUtil=require("game.modules.superMapBrawl.enterView.SuperMapTimeUtil")
LessTimeLabelAdapter=require("ui.LessTimeLabelAdapter")SuperMapMapProxy=require(
"game.modules.superMapBrawl.mapView.mapProxy.SuperMapMapProxy")ListViewWithBaseCellAdapter=require(
"ui.ListViewWithBaseCellAdapter")SuperMapClickBuildingCell_1=require(
"game.modules.superMapBrawl.mapView.cells.SuperMapClickBuildingCell_1")SuperMapClickBuildingCell_2=require(
"game.modules.superMapBrawl.mapView.cells.SuperMapClickBuildingCell_2")function ctor(self,options,data)super.ctor(self,
options,data) if not data then if self.abortCtor then self:abortCtor()else self._closedDuringCtor=true end return end self._proxy=SuperMapMapProxy:ins()self:initData(data)self:initLayout()self:addNoter()self:setOutSideClose(true,
true,true)sendNotification(g.superMapBrawlConst.CC_HIDE_MAP_ITEMS,false)end function addNoter(self)regNotification(g.
superMapBrawlConst.CC_PUSH_BUILD_GUILD_CHANGE,self.refreshAllQuene,self)regNotification(g.superMapBrawlConst.
CC_PUSH_USER_STATE_CHANGE,self.refreshAllQuene,self)regNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_BEGIN,self.
battleBegin,self)regNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_END,self.refreshAllQuene,self)regNotification(g.
superMapBrawlConst.CC_PUSH_ENTER_MAP,self.refreshAllQuene,self)regNotification(g.superMapBrawlConst.CC_PUSH_USER_POS_CHANGE,
self.setButtonState,self)regNotification(g.superMapBrawlConst.CC_PUSH_BUILD_HP_CHANGE,self.updateBlood,self)regNotification(g
.superMapBrawlConst.CC_NOTE_ENTER_BRAWL,self.updateBlood,self)end function removeNoter(self)if hasNotification(g.
superMapBrawlConst.CC_PUSH_BUILD_GUILD_CHANGE,self)then removeNotification(g.superMapBrawlConst.CC_PUSH_BUILD_GUILD_CHANGE,
self)end if hasNotification(g.superMapBrawlConst.CC_PUSH_USER_STATE_CHANGE,self)then removeNotification(g.superMapBrawlConst.
CC_PUSH_USER_STATE_CHANGE,self)end if hasNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_BEGIN,self)then
removeNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_BEGIN,self)end if hasNotification(g.superMapBrawlConst.
CC_PUSH_BUILD_BATTLE_END,self)then removeNotification(g.superMapBrawlConst.CC_PUSH_BUILD_BATTLE_END,self)end if
hasNotification(g.superMapBrawlConst.CC_PUSH_ENTER_MAP,self)then removeNotification(g.superMapBrawlConst.CC_PUSH_ENTER_MAP,
self)end if hasNotification(g.superMapBrawlConst.CC_PUSH_USER_POS_CHANGE,self)then removeNotification(g.superMapBrawlConst.
CC_PUSH_USER_POS_CHANGE,self)end if hasNotification(g.superMapBrawlConst.CC_PUSH_BUILD_HP_CHANGE,self)then
removeNotification(g.superMapBrawlConst.CC_PUSH_BUILD_HP_CHANGE,self)end if hasNotification(g.superMapBrawlConst.
CC_NOTE_ENTER_BRAWL,self)then removeNotification(g.superMapBrawlConst.CC_NOTE_ENTER_BRAWL,self)end end function getName(self)
return g.panelNameConst.superMapBrawlClickBuildingPanel end function initData(self,data)self.data=data self.userData=g.
mainData.superMapBrawlMapData.userData self.selfInfo=self.userData:getSelfInfo()self.tileObjectDto=data.tileObjectDto self.
itemData=data.itemData self.isConnect=data.isConnect self.baseUserWarInfo=self._proxy.userData:getSelfBaseUserWarInfo()self.
configReader=g.databaseManager.clanContendReader:getRowById(1)end function initLayout(self)self.panel=g.baseJsonUI:new(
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
baseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK and not isFight then local cb=function(ret)if ret
.MarchNeedSec and ret.MarchNeedSec~=0 then self.Label_time:setText(g.timeUtil:getTimeString(ret.MarchNeedSec))end end self.
_proxy:sendGetMarchTime(targetBuildId,cb)end end end function updateTime(self)local targetBuildId=self._proxy.userData:
getSelfBaseUserWarInfo().BaseMarch.TargetBuildId local currentBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch
.CurrentBuildId if targetBuildId==self.itemData.BuildId and self.baseUserWarInfo.State==g.superMapBrawlConst.
EGuildWarUserState.GWUS_MARCH then local nowTime=g.timeManager:getServerTime()local residue_time=self.baseUserWarInfo.
BaseMarch:getMarchResidue()self:addTime(residue_time)elseif currentBuildId==self.itemData.BuildId and self.baseUserWarInfo.
State==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK then local isFight,BeginTime=self._proxy:getSelfIsFight()if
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
superMapBrawlClickBuildingInfoPanel,{data=data,tabId=1})end tab["Panel_defense"]=function(...)local data=self.data self:
close()g.moduleManager.open(g.panelNameConst.superMapBrawlClickBuildingInfoPanel,{data=data,tabId=2})end tab["Panel_fight"]=
function(...)local data=self.data self:close()g.moduleManager.open(g.panelNameConst.superMapBrawlClickBuildingInfoPanel,{data
=data,tabId=3})end tab["Button_xingjun"]=function(...)if self.isConnect==0 then g.alertSuspend:showAlert(lang(
"translate_3662"))return end local isFight=self._proxy:getSelfIsFight()local targetBuildId=self._proxy.userData:
getSelfBaseUserWarInfo().BaseMarch.TargetBuildId if self.baseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.
GWUS_MARCH then if targetBuildId==self.itemData.BuildId then g.alertSuspend:showAlert(lang("translate_3662"))return end end
if not(self.baseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK and not isFight)then g.alertSuspend:
showAlert(lang("translate_3662"))return end local cnFun=function()self:updateTime()end self._proxy:sendMarch(self.itemData.
BuildId,cnFun)end tab["Panel_touch"]=function(...)self._proxy:setAutoBattle(not self._proxy.isAutoBattle)self:
setSelectBtnState()end tab["Button_jiasu"]=function(...)if self.baseUserWarInfo.BaseMarch:isLimitMarch()then local
configReader=g.databaseManager.clanContendReader:getRowById(1)local text=string.format(lang("translate_3663"),configReader.
minTime_walk)g.alertSuspend:showAlert(text)return end if not self.baseUserWarInfo.BaseMarch:isMarchCD()then local
configReader=g.databaseManager.clanContendReader:getRowById(1)local text=string.format(lang("translate_3664"),configReader.
gold_walk)local confirmCallback=function()if self.baseUserWarInfo.BaseMarch:isLimitMarch()then local configReader=g.
databaseManager.clanContendReader:getRowById(1)local text=string.format(lang("translate_3663"),configReader.minTime_walk)g.
alertSuspend:showAlert(text)return end if not self:checkGoldNumFull(configReader.gold_walk)then return end g.util:shader(self
.Button_jiasu,1,true)local cbFun=function()g.mainData.userdata:delGoldRecharge(configReader.gold_walk)self:updateTime()g.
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
userOtherInfo.BaseUserInfo.GuildId and userOtherInfo.BaseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.
GWUS_DEF_ATK then return false end end end return true end function setButtonState(self)self.Button_xingjun:setVisible(false)
self.Button_jiasu:setVisible(false)self.Button_attack:setVisible(false)self.Button_cd:setVisible(false)self.Image_tipsBg:
setVisible(false)local curBuildId=self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId local targetBuildId=
self._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId if self.isConnect==0 then self.Image_tipsBg:setVisible(
true)self.Button_xingjun:setVisible(true)g.util:shader(self.Button_xingjun,1,true)else local isFight=self._proxy:
getSelfIsFight()if self.baseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_MARCH then if targetBuildId==self
.itemData.BuildId then if not self.baseUserWarInfo.BaseMarch:isMarchCD()and not self.baseUserWarInfo.BaseMarch:isLimitMarch()
then self.Button_jiasu:setVisible(true)self.Button_jiasu:setTouchEnabled(true)g.util:shader(self.Button_jiasu,0,true)else
self.Button_jiasu:setVisible(true)g.util:shader(self.Button_jiasu,1,true)end else self.Button_xingjun:setVisible(true)g.util:
shader(self.Button_xingjun,1,true)end elseif curBuildId==self.itemData.BuildId then local selfGuild=self.userData.
userSelfInfo.BaseUserInfo.GuildId if selfGuild~=self.itemData.GuildId then if not self.itemData:isOccupied()then if not self.
_proxy:getAutoCombat()and not isFight and self:isSameGuildForAttackQuene(selfGuild)and self.baseUserWarInfo.State==g.
superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK then self.Button_attack:setVisible(true)self.Button_attack:
setTouchEnabled(true)g.util:shader(self.Button_attack,0,true)else self.Button_attack:setVisible(true)g.util:shader(self.
Button_attack,1,true)end else local buildid=self.itemData.BuildId local guildId=self.itemData.GuildId local isEmpty=self.
userData:isEmptyForDefendQuene(buildid,guildId)if isEmpty and not isFight and not self._proxy:getAutoCombat()then self.
Button_attack:setVisible(true)self.Button_attack:setTouchEnabled(true)g.util:shader(self.Button_attack,0,true)else self.
Button_attack:setVisible(true)g.util:shader(self.Button_attack,1,true)end end else self.Button_attack:setVisible(true)g.util:
shader(self.Button_attack,1,true)end else if self.baseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_DEF_ATK
and not isFight then self.Button_xingjun:setVisible(true)self.Button_xingjun:setTouchEnabled(true)g.util:shader(self.
Button_xingjun,0,true)else self.Button_xingjun:setVisible(true)g.util:shader(self.Button_xingjun,1,true)end end end local
phase,startTime,countTime=SuperMapTimeUtil:getcountDown()if phase==g.superMapBrawlConst.COMPETITION_PHASE.
COMPETITION_BRAWL_PHASE then self.Button_attack:setVisible(false)end end function setSelectBtnState(self)if self._proxy.
isAutoBattle then self.Image_open:setVisible(true)else self.Image_open:setVisible(false)end end function dispose(self)self:
removeNoter()self.attack_listViewAdapter:dispose()self.defense_listViewAdapter:dispose()self.fight_listViewAdapter:dispose(
)sendNotification(g.superMapBrawlConst.CC_HIDE_MAP_ITEMS,true)self._proxy=nil self:removeTime()super.dispose(self)end end end
,true)
