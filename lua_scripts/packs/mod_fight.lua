local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _RM=_P.rm local _RT=_P.rt local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/fight/scene/ActMonsterNianCopyFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
actMonsterNianCopyProxy=_RM("actMonsterNian.actMonsterNianCopyPanel.ActMonsterNianCopyProxy"):ins()
_B(_M,"dispose",224)
function ctor(a,b)
local c=b
if type(b)=="table"then
c=b.isReport
a._copyId=b.id
a._chapter_id=b.chapter_id
end
super.ctor(a,c)
a:sceneReady()
end
function fightSuccess(a,b)
actMonsterNianCopyProxy:fightSuccess(b.fightReport,a._chapter_id,a._copyId)
end
function fightFailed(a,b)
actMonsterNianCopyProxy:fightFailed(b.fightReport,a._chapter_id,a._copyId)
end
_B(_M,"fightDraw",702,"fightTimeout",702,"closeHandler",1294) end)
_R("game/modules/fight/scene/ArenaCsFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
ArenaCsProxy=_RM("arenaCs.ArenaCsProxy"):ins()
PVPFightStartUI=_RU"fightStartUI.PVPFightStartUI"
_B(_M,"ctor",3393,"closeHandler",1888)
function getName(a)return g.sceneNameConst.arenaCsFightScene end
_B(_M,"fightSuccess",700,"fightFailed",699,"fightDraw",699)
function endCallback(a,b)ArenaCsProxy._mainData.battleCB(b)end
_B(_M,"showFightBeginIcon",5131,"removeFightBeginUI",4270,"onJumpFight",164,"dispose",1745) end)
_R("game/modules/fight/scene/ArenaFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
ArenaProxy=_RM("arena.ArenaProxy"):ins()
PVPFightStartUI=_RU"fightStartUI.PVPFightStartUI"
_B(_M,"ctor",3393,"closeHandler",1888)
function getName(a)return g.sceneNameConst.arenaFightScene end
_B(_M,"fightSuccess",700,"fightFailed",699,"fightDraw",699)
function endCallback(a,b)ArenaProxy._mainData.battleCB(b)end
_B(_M,"showFightBeginIcon",5131,"removeFightBeginUI",4270,"onJumpFight",164,"dispose",1745) end)
_R("game/modules/fight/scene/AventureFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
AventureProxy=_RM"aventure.AventureProxy"
CopyAccountDto=_RS"copy.CopyAccountDto"
_proxy=nil
_B(_M,"dispose",959)
function ctor(a,b)
super.ctor(a,false)
a._data=b
a._proxy=AventureProxy:ins()
end
_B(_M,"closeHandler",531,"fightSuccess",4887,"fightFailed",4887)
function handlerFightResult(a,b)
if not b then
return
end
local c=CopyAccountDto:new()
c.type=CopyAccountDto.TYPE_COPY_ELITE
if b["fail"]then
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=c})
else
c.starNum=0
c.exp=b["exp"]
c.copper=b["copper"]
c.drop=b["drop"]
c.motionEndCb=b["motionEndCb"]
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=c})
end
end
_B(_M,"fightDraw",702,"fightTimeout",701)
function getName(a)return g.sceneNameConst.aventureFightScene end end)
_R("game/modules/fight/scene/BabelTowerFightScene",function(...) module(...,seeall"game.battle.fight.FightScene_h",_PS)CopyAccountDto=_RS"copy.CopyAccountDto"
function ctor(a,b)super.ctor(a,false)a._users=FightProxy:getUserInfo()a.reward=b.reward a.result=b.result a.npc=b.npc LuaAssert(a.npc,"****初始***npc_data*为空******")a:sceneReady()end
_B(_M,"closeHandler",1291)
function fightSuccess(a,b)if a.result=="success"then local c=CopyAccountDto:new()c.score=a.npc:getScore()if a.npc.type_id==1 or a.npc.type_id==10 then c.type=CopyAccountDto.TYPE_BABEL_TOWER_PVP c.myInfo={name=a._users["1"].uname,fc=a._users["1"].fight_force}c.friendInfo={name=a._users["2"].uname,fc=a._users["2"].fight_force}elseif a.npc.type_id==2 then c.type=CopyAccountDto.TYPE_BABEL_TOWER_PVE end c.drop=g.util:parseDropsToTable(a.reward)g.rewardManager:addRewardsByFixTb(c.drop,false)c.backCb=function()g.moduleManager.close(g.panelNameConst.copySuccessPanel)a:closeHandler()sendNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE)end g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=c})else a:_fail()end end
function fightFailed(a,b)a:_fail()end
function _fail(a)local b=FightProxy:getUserInfo()local c=CopyAccountDto:new()c.type=CopyAccountDto.TYPE_COPY LuaAssert(a.npc,"***失败****npc_data*为空******")c.backCb=function()g.moduleManager.close(g.panelNameConst.copyFailPanel,{dto=c})a:closeHandler()g.moduleManager.open(g.panelNameConst.babelTowerAddBuff,{npc_data=a.npc})end g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=c})end
function getName(a)return g.sceneNameConst.babelTowerFightScene end
_B(_M,"dispose",224) end)
_R("game/modules/fight/scene/BrochureCopyFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
brochureCopyProxy=_RM("brochure.copy.BrochureCopyProxy"):ins()
function ctor(a,b)
super.ctor(a)
a.data=b
a:sceneReady()
end
_B(_M,"closeHandler",1204)
function getName(a)return g.sceneNameConst.brochureCopyFightScene end
_B(_M,"fightSuccess",700,"fightFailed",699,"fightDraw",699)
function endCallback(a,b)brochureCopyProxy.battleCB(b)end
_B(_M,"dispose",224) end)
_R("game/modules/fight/scene/ChessFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
_B(_M,"dispose",224)
function ctor(a,b)
super.ctor(a,true)
a._endCallBack=b.endCallBack
a._lesatTime=b.lesatTime
a._myName=b.myName
a._overTimeNum=2
a:sceneReady()
end
function sceneReady(a)
super.sceneReady(a)
a:_updateOverTime()
a:_updatePlayerName()
end
function _updateOverTime(a)super.updateOverTime(a,a._lesatTime-a._overTimeNum)end
function _updatePlayerName(a)
local b=a.fightlogic.teamArrayData.ret.userInfo
local c={
playerName1=b["1"]["uname"],
playerName2=b["2"]["uname"],
oneSelf=a._myName==b["1"]["uname"],
}
super.updatePlayerName(a,c)
end
function closeHandler(a)super.closeHandler(a)end
_B(_M,"fightSuccess",596,"fightFailed",596)
function settlement(a)
a._overTimerId=g.timerManager:addTimer(1,nil,function()a:_overTimeLblComplete()end,a._overTimeNum,nil,a)
end
_B(_M,"fightDraw",596,"fightTimeout",596)
function _overTimeLblComplete(a)
if a._overTimerId then
g.timerManager:removeTimer(a._overTimerId)
a._overTimerId=nil
end
g.moduleManager.backScene()
a._endCallBack()
end
function getName(a)return g.sceneNameConst.chessFightScene end end)
_R("game/modules/fight/scene/ChickenCityFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
_B(_M,"dispose",224)
function ctor(a,b)
super.ctor(a,true)
a._fightData=b
a._endCallBack=b.endCallBack
a:sceneReady()
end
_B(_M,"fightSuccess",1830,"fightFailed",1829,"fightDraw",694,"fightTimeout",694,"closeHandler",2190) end)
_R("game/modules/fight/scene/ClanBattleBossFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
CopyAccountDto=_RS"copy.CopyAccountDto"
CleanBattleBossProxy=_RM"clanBattle.clanBattleBoss.CleanBattleBossProxy"
PVPFightStartUI=_RU"fightStartUI.PVPFightStartUI"
_B(_M,"ctor",4504,"showFightBeginIcon",6534,"removeFightBeginUI",4270)
function closeHandler(a)super.closeHandler(a)a:settlement()end
function fightSuccess(a,b)a:settlement(b,1)end
function fightFailed(a,b)a:settlement(b,2)end
function fightDraw(a,b)a:settlement(b,3)end
function fightTimeout(a,b)a:settlement(b,4)end
function settlement(a,b,c)
if a.fightType==1 then
local d=b and b.fightReport
if a._proxy and a._proxy.challengeFightEndCallback then a._proxy:challengeFightEndCallback(c,d)end
else
if a._proxy and a._proxy.tBattleCB then a._proxy.tBattleCB(c)end
end
end
_B(_M,"getName",505) end)
_R("game/modules/fight/scene/CopyDailyFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
DailyCopyFightSceneTips=_RM"copy.common.DailyCopyFightSceneTips"
CopyAccountDto=_RS"copy.CopyAccountDto"
function ctor(a,b)
regNotification(g.fightNote.FN_HEALTHCHANGE,a._healthChangeHandler,a)
super.ctor(a,false)
a._successCb=b.successCb
a._dailyCopyId=b.dto.copyIds[b.index]
a:_initFightTips()
a:sceneReady()
end
_B(_M,"updataNumOfBallet",6373)
function _initFightTips(a)
local b=DailyCopyFightSceneTips:new()
a:addWidget(b)
b:setData({copyId=a._dailyCopyId},a)
b:setPosition(ccp(0,475))
g.util:adapterNodePosition(b,true)
a._tips_daily=b
a._tips_daily:refreshLayout()
end
_B(_M,"_healthChangeHandler",4715,"getDemagePercent_daily",675,"getLessBleedPercent_daily",254,"getEnemyLessBleedPercent_daily",253,"getCurRound_daily",251,"getMaxRound_daily",60,"closeHandler",531)
function fightSuccess(a,b)
if a._successCb then
a._successCb(nil,b.fightReport,a._tips_daily:getTipsTypeAndValue())
end
end
function fightFailed(a,b)a:fightSuccess(b)end
_B(_M,"fightDraw",702,"fightTimeout",701)
function dispose(a)
removeNotification(g.fightNote.FN_HEALTHCHANGE,a)
if a._tips_daily then
a._tips_daily:dispose()
a._tips_daily=nil
end
super.dispose(a)
end end)
_A("game/modules/fight/scene/CopyDailyTimeFightScene","game/modules/fight/scene/CopyDailyFightScene")
_R("game/modules/fight/scene/CrossBattleFightScene",function(...) module(...,seeall"game.battle.fight.FightScene_h",_PS)CopyAccountDto=_RS"copy.CopyAccountDto"PVPFightStartUI=require"ui.fightStartUI.PVPFightStartUI"CrossBattleProxy=_RM"crossBattle.CrossBattleProxy"
_B(_M,"ctor",2481)
function showFightBeginIcon(a,b)local c=function(...)a:removeFightBeginUI()b()end local d=a.data.myFightData d.cb=c a.ui=PVPFightStartUI:new(d)a:addWidget(a.ui)end
_B(_M,"removeFightBeginUI",4270,"closeHandler",531)
function fightSuccess(a,b)local c=CopyAccountDto:new()c.type=CopyAccountDto.TYPE_WORLD_CROSS_BATTLE c.resource={{g.priceTypeConst.CROSS_COIN,0,a.data.score}}c.formationInfo=a.data.formationInfo c.backCb=function()a:closeHandler()local b=CrossBattleProxy:ins()local c=b:getIsShowWinBoxReward()local d,e=b:checkCanGetWinBoxReward()if c and d then b:sendGetWinBox(function()local a=b._call_back if a then a()end end)end end g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=c})end
function fightFailed(a,b)local c=CopyAccountDto:new()c.type=CopyAccountDto.TYPE_WORLD_CROSS_BATTLE c.resource={{g.priceTypeConst.CROSS_COIN,0,a.data.score}}c.formationInfo=a.data.formationInfo c.backCb=function()a:closeHandler()end g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=c})end
function settlement(a)if a.data.addRewardCbFun then a.data.addRewardCbFun()end local b=CopyAccountDto:new()b.type=CopyAccountDto.TYPE_WORLD_BOSS b.isLastShot=a.data.ret==2 b.prestige=a.data.rebel_coin b.drop=a.data.drop b.damage=a.data.atk_hp g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=b})end
_B(_M,"fightDraw",596,"fightTimeout",596)
function getName(a)return g.sceneNameConst.crossBattleFightScene end end)
_R("game/modules/fight/scene/DarkGoldCopyFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
DarkGoldCopyStronghProxy=_RM"darkGoldCopy.strongh.DarkGoldCopyStronghProxy"
_B(_M,"dispose",965)
function ctor(a,b)
a.proxy=DarkGoldCopyStronghProxy:ins()
local c=b
if type(b)=="table"then
c=b.isReport
a._copyId=b.id
a._chapter_id=b.chapter_id
end
super.ctor(a,c)
a:sceneReady()
end
_B(_M,"fightSuccess",2469,"fightFailed",2468,"fightDraw",702,"fightTimeout",702,"closeHandler",2387) end)
_R("game/modules/fight/scene/DevilCopyFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
DevilCopyProxy=_RM"devilCopy.DevilCopyProxy"
_B(_M,"dispose",965)
function ctor(a,b)
a.proxy=DevilCopyProxy:ins()
local c=b
if type(b)=="table"then
c=b.isReport
a._copyId=b.copyId
end
super.ctor(a,c)
a:sceneReady()
end
_B(_M,"fightSuccess",1837,"fightFailed",1836,"fightDraw",702,"fightTimeout",702,"closeHandler",1294) end)
_R("game/modules/fight/scene/DiscoverBossFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
CopyAccountDto=_RS"copy.CopyAccountDto"
DiscoverAttackProxy=_RM"discover.attack.DiscoverAttackProxy"
_proxy=nil
_B(_M,"dispose",959)
function ctor(a,b)
super.ctor(a,false)
a._data=b
a._proxy=DiscoverAttackProxy:ins()
end
_B(_M,"closeHandler",531)
function fightSuccess(a,b)
local c=function(b)
a:handlerFightResult(b)
end
local d=b.fightReport
a._proxy:sendDiscoverBossFightEnd(a._data,d,c)
end
function fightFailed(a,b)
local c={}
c["fail"]=true
a:handlerFightResult(c)
end
function handlerFightResult(a,b)
if not b then
return
end
if b["fail"]then
local c=CopyAccountDto:new()
c.type=CopyAccountDto.TYPE_COPY_ELITE
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=c})
else
local d=b["drop"]
local e=CopyAccountDto:new()
e.type=CopyAccountDto.TYPE_COPY_ELITE
e.drop=d
e.starNum=0
e.exp=0
e.copper=0
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=e})
end
end
_B(_M,"fightDraw",702,"fightTimeout",701)
function getName(a)return g.sceneNameConst.discoverBossFightScene end end)
_R("game/modules/fight/scene/DiscoverEliteFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
DiscoverCopyFightSceneTips=_RM"discover.elite.fight.DiscoverCopyFightSceneTips"
CopyAccountDto=_RS"copy.CopyAccountDto"
proxy=_RM("discover.DiscoverProxy"):ins()
function ctor(a)
regNotification(g.fightNote.FN_HEALTHCHANGE,a._healthChangeHandler,a)
super.ctor(a,false)
regNotification(g.fightNote.FN_HERODEATH,a._heroNumChangeHandler,a)
regNotification(g.fightNote.FN_HEROREVIVE,a._heroNumChangeHandler,a)
a.elite_data=proxy:getSelectEliteData()
a:_initFightTips()
a:sceneReady()
end
_B(_M,"closeHandler",531,"updataNumOfBallet",6373)
function _initFightTips(a)
local b=DiscoverCopyFightSceneTips:new()
a:addWidget(b)
b:setData({elite_data=a.elite_data},a)
b:setPosition(ccp(0,475))
g.util:adapterNodePosition(b,true)
a._tips_daily=b
a._tips_daily:refreshLayout()
end
_B(_M,"_healthChangeHandler",4715)
function _heroNumChangeHandler(a,b)
local c={}
for d,e in pairs(a.fightlogic.corpseArray)do
if(not e.isEnemy)then
table.insert(c,e)
end
end
a._selfLessHeroNum_daily=#c
if a._tips_daily and(not tolua.isnull(a._tips_daily))then a._tips_daily:refreshLayout()end
end
_B(_M,"getLessHeroNum_daily",255,"getDemagePercent_daily",675,"getLessBleedPercent_daily",254,"getEnemyLessBleedPercent_daily",253,"getCurRound_daily",251,"getMaxRound_daily",60,"fightSuccess",4888,"fightFailed",590)
function win(a)
local b=CopyAccountDto:new()
b.type=CopyAccountDto.TYPE_DISCOVER_ELITE
b.drop=a.elite_data.dbItem.reward
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=b})
a.proxy:eliteDiscoverStatusUpdate()
b.backCb=function()
g.moduleManager.close(g.panelNameConst.copySuccessPanel)
a:closeHandler()
end
end
function fail(a)
local b=CopyAccountDto:new()
b.type=CopyAccountDto.TYPE_DISCOVER_ELITE
b.des=string.format(lang("translate_1818"),a.elite_data.condition_str)
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=b})
b.backCb=function()
g.moduleManager.close(g.panelNameConst.copyFailPanel)
a:closeHandler()
end
end
_B(_M,"fightDraw",702,"fightTimeout",701,"dispose",5447) end)
_R("game/modules/fight/scene/DotaEliteFightScene",function(...) module(...,seeall"game.battle.fight.FightScene_h",_PS)proxy=_RM("dota.DotaProxy"):ins()CopyAccountDto=_RS"copy.CopyAccountDto"
_B(_M,"ctor",1022,"closeHandler",1568,"fightSuccess",4888,"fightFailed",590)
function win(a)local b=CopyAccountDto:new()b.type=CopyAccountDto.TYPE_TOWER_ELITE local c,d=a.proxy:getEliteDotaDataIndex()if d then b.resource=d b.isFirstReward=true end b.drop=c local e=function()a.proxy:eliteDotaStatusUpdate()b.backCb=function()g.moduleManager.close(g.panelNameConst.copySuccessPanel)a:closeHandler()end g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=b})end if d then g.moduleManager.open(g.panelNameConst.dotaEliteFirstRewardPanel,{data=b.resource[1],cb=function()e()end})else e()end end
_B(_M,"fail",5645,"fightDraw",702,"fightTimeout",701) end)
_R("game/modules/fight/scene/DotaEliteFightTimeScene",function(...) module(...,seeall"game.battle.fight.FightScene_h",_PS)proxy=_RT("dota.DotaProxy"):ins()CopyAccountDto=_RS"copy.CopyAccountDto"
_B(_M,"ctor",1022,"closeHandler",1568,"fightSuccess",4888,"fightFailed",590)
function win(a)local b=CopyAccountDto:new()b.type=CopyAccountDto.TYPE_TOWER_ELITE local c,d=a.proxy:getEliteDotaDataIndex()if d then b.resource=d b.isFirstReward=true end b.drop=c local e=function()a.proxy:eliteDotaStatusUpdate()b.backCb=function()g.moduleManager.close(g.panelNameConst_TM.copySuccessPanel)a:closeHandler()end g.moduleManager.open(g.panelNameConst_TM.copySuccessPanel,{dto=b})end if d then g.moduleManager.open(g.panelNameConst_TM.dotaEliteFirstRewardPanel,{data=b.resource[1],cb=function()e()end})else e()end end
_B(_M,"fail",5646,"fightDraw",702,"fightTimeout",701) end)
_R("game/modules/fight/scene/DotaFightScene",function()return function(...)
module(...,seeall("game.battle.fight.FightScene_h"),package.seeall)proxy=require("game.modules.dota.DotaProxy"):ins()
CopyAccountDto=require("game.struct.copy.CopyAccountDto")
function ctor(self)super.ctor(self)self:sceneReady()
if g._autoTowerEnabled then local tries=0 local function trySkip()tries=tries+1 if not g._autoTowerEnabled or not self or(tolua and tolua.isnull and tolua.isnull(self))then return end local fl=_G._FIGHTLOGIC if fl and fl.allfight_over then return end if self.menulayer and self.menulayer.gotoEndEvent and fl and fl.currentEnemyTeam and fl.currentEnemyTeam>=1 and fl.round and fl.round>=1 and fl.roleArray and next(fl.roleArray)then pcall(function()self.menulayer:gotoEndEvent()end)return end if tries<25 then g.util:performWithDelay(self,trySkip,0.25)end end g.util:performWithDelay(self,trySkip,0.35)end end
function closeHandler(self)if self.proxy then self.proxy:delLives()end g.moduleManager.backScene()end
function fightSuccess(self,data)local callback=function(ret)if ret=="fail"then self:fail()elseif ret=="ok"then
self:win()end end self.proxy:normalAttackResult(callback,data.fightReport,true)end
function fightFailed(self,data)local callback=function(ret)if ret=="fail"then self:fail()end end self.proxy:normalAttackResult(callback,{},false)
end function win(self)local dto=CopyAccountDto:new()dto.type=CopyAccountDto.TYPE_TOWER dto.resource=self.proxy:getAddReward(self.proxy:getCurrentData().data.reward)
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=dto})local proxy=self.proxy dto.backCb=function()
g.moduleManager.close(g.panelNameConst.copySuccessPanel)if proxy then proxy:addLives()end self:closeHandler()
if proxy then proxy:addRewards()proxy:dotaUp()proxy:checkElite()proxy:checkPurgatory()end
sendNotification(g.shopConst.NOTE_SHOP_RED_POINT)end end
function fail(self)local dto=CopyAccountDto:new()dto.type=CopyAccountDto.TYPE_COPY g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=dto})
if self.proxy then self.proxy:delLives()end end function enterFight(self)if not self.proxy.currentTower.isCurrent then if self.proxy:getCanAttackTimes()<=0 then g.alertSuspend:showAlert(lang("dota_strongh_cell_no_attack_times"))return end
end local pre_id=self.proxy.currentTower.dbItem.pre_id if pre_id then local pre_tower=self.proxy:getTowerDataById(pre_id)
if pre_tower.isPass then self.proxy:normalAttack()else g.alertSuspend:showAlert(string.format(lang("translate_821"),pre_id))
end else self.proxy:normalAttack()end end
function fightDraw(self,data)self:fightFailed(data)end
function fightTimeout(self,data)self:fightDraw(data)end
end end,true)
_R("game/modules/fight/scene/DotaFightTimeScene",function(...) module(...,seeall"game.battle.fight.FightScene_h",_PS)proxy=_RT("dota.DotaProxy"):ins()CopyAccountDto=_RS"copy.CopyAccountDto"
_B(_M,"closeHandler",1405,"fightSuccess",5012,"fightFailed",4134)
function ctor(a)super.ctor(a)a:sceneReady()if g._autoTmTowerEnabled then local tries=0 local function trySkip()tries=tries+1 if not g._autoTmTowerEnabled or not a or(tolua and tolua.isnull and tolua.isnull(a))then return end local fl=_G._FIGHTLOGIC if fl and fl.allfight_over then return end if a.menulayer and a.menulayer.gotoEndEvent and fl and fl.currentEnemyTeam and fl.currentEnemyTeam>=1 and fl.round and fl.round>=1 and fl.roleArray and next(fl.roleArray)then pcall(function()a.menulayer:gotoEndEvent()end)return end if tries<25 then g.util:performWithDelay(a,trySkip,0.25)end end g.util:performWithDelay(a,trySkip,0.35)end end
function win(a)local b=CopyAccountDto:new()b.type=CopyAccountDto.TYPE_TOWER b.resource=a.proxy:getAddReward(a.proxy:getCurrentData().data.reward)local proxy=a.proxy b.backCb=function()g.moduleManager.close(g.panelNameConst_TM.copySuccessPanel)if proxy then proxy:addLives()end a:closeHandler()if proxy then proxy:addRewards()proxy:dotaUp()proxy:checkElite()proxy:checkPurgatory()end sendNotification(g.shopConst.NOTE_SHOP_RED_POINT)end g.moduleManager.open(g.panelNameConst_TM.copySuccessPanel,{dto=b})end
_B(_M,"fail",5646,"enterFight",6941,"fightDraw",702,"fightTimeout",701) end)
_R("game/modules/fight/scene/DotaPurgatoryFightScene",function(...) module(...,seeall"game.battle.fight.FightScene_h",_PS)DotaPurgatoryCopyFightSceneTips=_RM"dota.purgatory.fight.DotaPurgatoryCopyFightSceneTips"CopyAccountDto=_RS"copy.CopyAccountDto"proxy=_RM("dota.DotaProxy"):ins()
_B(_M,"ctor",6147,"closeHandler",531,"updataNumOfBallet",6373,"_initFightTips",5800,"_healthChangeHandler",4715,"_heroNumChangeHandler",6132,"getLessHeroNum_daily",255,"getDemagePercent_daily",675,"getLessBleedPercent_daily",254,"getEnemyLessBleedPercent_daily",253,"getCurRound_daily",251,"getMaxRound_daily",60,"fightSuccess",4889,"fightFailed",590)
function win(a)local b=CopyAccountDto:new()b.type=CopyAccountDto.TYPE_DISCOVER_ELITE b.drop=a.elite_data.dbItem.reward a.proxy:purgatoryStatusUpdate()b.backCb=function()g.moduleManager.close(g.panelNameConst.copySuccessPanel)a:closeHandler()end g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=b})end
function fail(a)local b=CopyAccountDto:new()b.type=CopyAccountDto.TYPE_DISCOVER_ELITE b.des=string.format(lang"translate_1818",a.elite_data.condition_str)b.backCb=function()g.moduleManager.close(g.panelNameConst.copyFailPanel)a:closeHandler()end g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=b})end
_B(_M,"fightDraw",702,"fightTimeout",701,"dispose",5447) end)
_R("game/modules/fight/scene/DotaPurgatoryFightTimeScene",function(...) module(...,seeall"game.battle.fight.FightScene_h",_PS)DotaPurgatoryCopyFightSceneTips=_RM"dota.purgatory.fight.DotaPurgatoryCopyFightSceneTips"CopyAccountDto=_RS"copy.CopyAccountDto"proxy=_RT("dota.DotaProxy"):ins()
_B(_M,"ctor",6147,"closeHandler",531,"updataNumOfBallet",6373,"_initFightTips",5800,"_healthChangeHandler",4715,"_heroNumChangeHandler",6132,"getLessHeroNum_daily",255,"getDemagePercent_daily",675,"getLessBleedPercent_daily",254,"getEnemyLessBleedPercent_daily",253,"getCurRound_daily",251,"getMaxRound_daily",60,"fightSuccess",4889,"fightFailed",590)
function win(a)local b=CopyAccountDto:new()b.type=CopyAccountDto.TYPE_DISCOVER_ELITE b.drop=a.elite_data.dbItem.reward a.proxy:purgatoryStatusUpdate()b.backCb=function()g.moduleManager.close(g.panelNameConst_TM.copySuccessPanel)a:closeHandler()end g.moduleManager.open(g.panelNameConst_TM.copySuccessPanel,{dto=b})end
function fail(a)local b=CopyAccountDto:new()b.type=CopyAccountDto.TYPE_DISCOVER_ELITE b.des=string.format(lang"translate_1818",a.elite_data.condition_str)b.backCb=function()g.moduleManager.close(g.panelNameConst_TM.copyFailPanel)a:closeHandler()end g.moduleManager.open(g.panelNameConst_TM.copyFailPanel,{dto=b})end
_B(_M,"fightDraw",702,"fightTimeout",701,"dispose",5447) end)
_R("game/modules/fight/scene/FiendFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
CopyAccountDto=_RS"copy.CopyAccountDto"
_B(_M,"ctor",2481)
function closeHandler(a)super.closeHandler(a)a:settlement()end
_B(_M,"fightSuccess",596,"fightFailed",596)
function settlement(a)
if a.data["addRewardCbFun"]then
a.data["addRewardCbFun"]()
end
local b=CopyAccountDto:new()
b.type=CopyAccountDto.TYPE_WORLD_BOSS
b.isLastShot=a.data["ret"]==2
b.prestige=a.data["rebel_coin"]
b.drop=a.data["drop"]
b.damage=a.data["atk_hp"]
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=b})
end
_B(_M,"fightDraw",596,"fightTimeout",596)
function getName(a)return g.sceneNameConst.fiendFightScene end end)
_R("game/modules/fight/scene/FightReportScene",function(...) module(...,seeall("game.battle.fight.FightScene"),_PS)
function ctor(a,b)super.ctor(a,true)a.data=b end
_B(_M,"closeHandler",531,"fightSuccess",596,"fightFailed",596)
function settlement(a)
if a.data.isSuccess then
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=a.data.dto})
else
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=a.data.dto})
end
end
_B(_M,"fightDraw",596,"fightTimeout",596)
function getName(a)return g.sceneNameConst.fightReportScene end end)
_R("game/modules/fight/scene/FightTimeReportScene",function(...) module(...,seeall("game.battle.fight.FightScene"),_PS)
function ctor(a,b)super.ctor(a,true)a.data=b end
_B(_M,"closeHandler",531,"fightSuccess",596,"fightFailed",596)
function settlement(a)
if a.data.isSuccess then
g.moduleManager.open(g.panelNameConst_TM.copySuccessPanel,{dto=a.data.dto})
else
g.moduleManager.open(g.panelNameConst_TM.copyFailPanel,{dto=a.data.dto})
end
end
_B(_M,"fightDraw",596,"fightTimeout",596)
function getName(a)return g.sceneNameConst_TM.fightReportScene end end)
_R("game/modules/fight/scene/FirstRideFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
ArenaProxy=_RM("arena.ArenaProxy"):ins()
PVPFightStartUI=_RU"fightStartUI.PVPFightStartUI"
_B(_M,"ctor",2480,"closeHandler",1888,"removeFightBeginUI",4270)
function getName(a)return g.sceneNameConst.firstRideFightScene end
_B(_M,"fightSuccess",700,"fightFailed",699,"fightDraw",699,"dispose",1745) end)
_R("game/modules/fight/scene/FriendFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
CopyAccountDto=_RS"copy.CopyAccountDto"
PVPFightStartUI=_RU"fightStartUI.PVPFightStartUI"
_B(_M,"ctor",7169,"_onJumpfight",169,"showFightBeginIcon",6608,"closeHandler",2082,"removeUI",4270,"fightSuccess",3946,"fightFailed",3945,"fightDraw",3945,"fightTimeout",3945)
function getName(a)return g.sceneNameConst.friendFightScene end
_B(_M,"dispose",2537) end)
_R("game/modules/fight/scene/FriendFightTimeScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
CopyAccountDto=_RS"copy.CopyAccountDto"
PVPFightStartUI=_RU"fightStartUI.PVPFightStartUI"
_B(_M,"ctor",7169,"_onJumpfight",169,"showFightBeginIcon",6608,"closeHandler",2082,"removeUI",4270)
function fightSuccess(a,b)
a.dto.fightReport=b["fightReport"]
g.moduleManager.open(g.panelNameConst_TM.copySuccessPanel,{dto=a.dto})
end
_B(_M,"fightFailed",3947,"fightDraw",3947,"fightTimeout",3947)
function getName(a)return g.sceneNameConst_TM.friendFightScene end
_B(_M,"dispose",2537) end)
_R("game/modules/fight/scene/GodAnimalFightScene",function(...) module(...,seeall"game.battle.fight.FightScene_h",_PS)CopyAccountDto=_RS"copy.CopyAccountDto"
function ctor(a,b)super.ctor(a,false)a._users=FightProxy:getUserInfo()a.dataInfo=b.data_info a.result=b.result a:sceneReady()end
_B(_M,"closeHandler",1291)
function fightSuccess(a,b)if a.result==1 then local c=CopyAccountDto:new()c.type=CopyAccountDto.TYPE_GOD_ANIMAL_TOWER c.drop={}c.copper=0 c.gold=0 c.godAnimalCoin=0 local d local e=a.dataInfo.dbItem.drop_reward if g.mainData.activityBackData:isBackOpen()then e=a:getAddBackReward(e)end for f,h in ipairs(e)do if g.priceTypeConst.COPPER==h[1]or g.priceTypeConst.COPPER_LEVEL==h[1]then c.copper=g.priceIconFactory:getIconNumByType(h[1],h[3])elseif g.priceTypeConst.GOLD==h[1]then c.gold=h[3]elseif g.priceTypeConst.GODANIMAL_COIN==h[1]then c.godAnimalCoin=h[3]elseif g.priceTypeConst.ITEM==h[1]then d={h}end end c.drop=d c.myInfo={name=a._users["1"].uname,fc=a._users["1"].fight_force}c.friendInfo={name=a._users["2"].uname,fc=a._users["2"].fight_force}c.backCb=function()g.moduleManager.close(g.panelNameConst.copySuccessPanel)sendNotification(g.noteConst.NOTE_GOD_ANIMAL_TOWER_FIGHT_END)a:closeHandler()end g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=c})else a:_gdAnimalFail()end end
function getAddBackReward(a,b)local c={}local d=g.mainData.activityBackData:getBackPrivilegeById(g.activityBackConst.ACTIVITY_BACK_8)if d>0 then for e,f in ipairs(b)do if f[1]==g.priceTypeConst.GODANIMAL_COIN then table.insert(c,{f[1],f[2],math.floor(f[3]*d)})else table.insert(c,f)end end else c=b end return c end
function fightFailed(a,b)a:_gdAnimalFail()end
function _gdAnimalFail(a)local b=FightProxy:getUserInfo()local c=CopyAccountDto:new()c.type=CopyAccountDto.TYPE_COPY c.backCb=function()g.moduleManager.close(g.panelNameConst.copyFailPanel,{dto=c})sendNotification(g.noteConst.NOTE_GOD_ANIMAL_TOWER_FIGHT_END)g.moduleManager.backScene()end g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=c})end
function getName(a)return g.sceneNameConst.godAnimalFightScene end
_B(_M,"dispose",224) end)
_R("game/modules/fight/scene/GodArmCopyFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
function ctor(a,b)
super.ctor(a)
a._successCb=b.successCb
a._failCb=b.failCb
a:sceneReady()
end
_B(_M,"closeHandler",531,"fightSuccess",1848,"fightFailed",1349,"fightDraw",702,"fightTimeout",701) end)
_R("game/modules/fight/scene/HeroLegendCopyFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
HeroLegendStronghProxy=_RM"heroLegend.copy.strongh.HeroLegendStronghProxy"
_B(_M,"dispose",965)
function ctor(a,b)
a.proxy=HeroLegendStronghProxy:ins()
local c=b
if type(b)=="table"then
c=b.isReport
a._copyId=b.id
a._chapter_id=b.chapter_id
end
super.ctor(a,c)
a:sceneReady()
end
_B(_M,"fightSuccess",2469,"fightFailed",2468,"fightDraw",702,"fightTimeout",702,"closeHandler",2387) end)
_R("game/modules/fight/scene/HuntDeerFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
CopyAccountDto=_RS"copy.CopyAccountDto"
function ctor(a,b)
super.ctor(a)
a._data=b
a._call_back=a._data.call_back
a:sceneReady()
end
function fightSuccess(a,b)
local c=CopyAccountDto:new()
c.type=CopyAccountDto.TYPE_HUNT_DEER
c.fightReport=a._data["battleRecord"]
c.battleBg=a._data["battle_bg"]
c.fightReportId=a._data["fightReportId"]
c.friend={myInfo=a._data["myFightData"]["myInfo"],friendInfo=a._data["myFightData"]["oppoInfo"]}
c.city_name=a._data["city_name"]
c.score=a._data["score"]
c.legion_score=a._data["legion_score"]
c.trace_reward=a._data["trace_reward"]
c.trace_score=a._data["trace_score"]
c.quality=a._data["quality"]
c.backCb=function()
g.moduleManager.backScene()
end
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=c})
end
function fightFailed(a,b)
local c=CopyAccountDto:new()
c.type=CopyAccountDto.TYPE_HUNT_DEER
c.fightReport=a._data["battleRecord"]
c.battleBg=a._data["battle_bg"]
c.fightReportId=a._data["fightReportId"]
c.friend={myInfo=a._data["myFightData"]["myInfo"],friendInfo=a._data["myFightData"]["oppoInfo"]}
c.backCb=function()
g.moduleManager.backScene()
end
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=c})
end
_B(_M,"fightDraw",702,"closeHandler",531,"fightTimeout",701) end)
_R("game/modules/fight/scene/JointSkillCopyFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
JointSkillCopyStronghProxy=_RM"jointSkillCopy.strongh.JointSkillCopyStronghProxy"
_B(_M,"dispose",965)
function ctor(a,b)
a.proxy=JointSkillCopyStronghProxy:ins()
local c=b
if type(b)=="table"then
c=b.isReport
a._copyId=b.id
a._chapter_id=b.chapter_id
end
super.ctor(a,c)
a:sceneReady()
end
_B(_M,"fightSuccess",2469,"fightFailed",2468,"fightDraw",702,"fightTimeout",702,"closeHandler",2387) end)
_R("game/modules/fight/scene/KingRoadCopyFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
KingRoadCopyProxy=_RM"kingRoad.kingRoadCopyPanel.KingRoadCopyProxy"
_B(_M,"dispose",965)
function ctor(a,b)
a.proxy=KingRoadCopyProxy:ins()
local c=b
if type(b)=="table"then
c=b.isReport
a._copyId=b.id
a._chapter_id=b.chapter_id
end
super.ctor(a,c)
a:sceneReady()
end
_B(_M,"fightSuccess",2469,"fightFailed",2468,"fightDraw",702,"fightTimeout",702,"closeHandler",1294) end)
_R("game/modules/fight/scene/LegionCopyFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
CopyAccountDto=_RS"copy.CopyAccountDto"
LegionCopyProxy=_RM"legion.copy.LegionCopyProxy"
_proxy=nil
_strongh_id=nil
_B(_M,"dispose",959)
function ctor(a,b)
super.ctor(a,false)
a._proxy=LegionCopyProxy:ins()
a._data=b
a._strongh_id=a._data["strongh_id"]
end
function closeHandler(a)super.closeHandler(a)a:fightSuccess()end
function fightSuccess(a)a:handlerFightEnd()end
function fightFailed(a)a:handlerFightEnd()end
function handlerFightEnd(a,b)
local c=g.databaseManager.clanStronghReader:getStronghById(a._strongh_id)
local d=c["base_reward"]
local e=function(a)
local b=0
local c=0
for d,e in pairs(a)do
local f=e[1]
if f==g.priceTypeConst.COPPER then
b=b+e[3]
elseif f==g.priceTypeConst.GUILD_CONTRIBUTION then
c=c+e[3]
end
end
return b,c
end
local f,h=e(d)
local i=CopyAccountDto:new()
i.type=CopyAccountDto.TYPE_GUILD_FIGHT
i.damage=g.mainData.legionCopyData:getDamage()
if a._data["is_kill"]then
local j=c["kill_reward"]
local k,l=e(j)
f=f+k
h=h+l
end
if f>0 then
i.copper=f
end
if h>0 then
i.contribution=h
end
if a._data["atk_drop_reward"]then
local m=g.util:parseDropsToTable(a._data["atk_drop_reward"])
i.drop=m
end
i.backCb=function()
if g.mainData.legionData:getGuildID()then
g.moduleManager.close(g.panelNameConst.legionBattleEndPanel)
g.moduleManager.backScene()
else
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
g.moduleManager.openScene(g.sceneNameConst.mainScene)
end
end
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=i})
end
_B(_M,"fightDraw",702,"fightTimeout",701)
function getName(a)return g.sceneNameConst.legionCopyFightScene end end)
_R("game/modules/fight/scene/LegionCrossFreightPersonalRobFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
LegionCrossFreightProxy=_RM("legionCrossFreight.LegionCrossFreightProxy"):ins()
PVPFightStartUI=_RU"fightStartUI.PVPFightStartUI"
FightProxy=require("game.battle.fight.FightProxy"):ins()
function ctor(a,b)
super.ctor(a)
a._proxy=LegionCrossFreightProxy:ins()
a.startData=b.startData
a.data=b.startData
a:sceneReady()
end
function getName(a)return g.sceneNameConst.legionCrossFreightPersonalRobFightScene end
_B(_M,"fightSuccess",700,"fightFailed",699)
function endCallback(a,b)a._proxy.tBattleCB(b)end
_B(_M,"showFightBeginIcon",6534,"removeFightBeginUI",4270,"onJumpFight",164) end)
_R("game/modules/fight/scene/LegionManFightScene",function()return function(...) module(...,seeall"game.battle.fight.FightScene_h",_PS)CopyAccountDto=_RS"copy.CopyAccountDto"ManPVPProxy=_RM"legionBattle.map.man.ManPVPProxy"local d=g.databaseManager.randArmyConfigReader:getRowById(1).battle_cd
function ctor(a,b)super.ctor(a,false)a.dataInfo=b a._users=FightProxy:getUserInfo()a.pvpProxy=ManPVPProxy:ins()sendNotification(g.fightNote.FN_ADJUSTBUTTONPOSITION,{id=3})a:sceneReady()end
_B(_M,"closeHandler",1291)
function fightSuccess(a,b)a.pvpProxy:attackResult(function(b)if type(b)=="table"and b.battle_result==1 then local c=CopyAccountDto:new()c.type=CopyAccountDto.TYPE_LEGION_MAN c.copper=0 c.gold=0 c.fame=0 local e for f,h in ipairs(a.pvpProxy:getReward(a.dataInfo.rewardId))do if g.priceTypeConst.COPPER==h[1]or g.priceTypeConst.COPPER_LEVEL==h[1]then c.copper=g.priceIconFactory:getIconNumByType(h[1],h[3])elseif g.priceTypeConst.GOLD==h[1]then c.gold=h[3]elseif g.priceTypeConst.FAME==h[1]then c.fame=h[3]elseif g.priceTypeConst.ITEM==h[1]then e={h}end end c.drop=e c.myInfo={name=a._users["1"].uname,fc=a._users["1"].fight_force}c.friendInfo={name=a._users["2"].uname,fc=a._users["2"].fight_force}a.pvpProxy:addRewards(a.dataInfo.rewardId)a.pvpProxy:addPoint()a.pvpProxy:clearManMapByKey(a.dataInfo.key)g.mainData.mapManData:addAutoRefreshTimer()sendNotification(g.noteConst.NOTE_LEGION_BATTLE_MAN_NUM,{key="man",isShow=g.mainData.mapManData:checkManRed()})c.backCb=function()sendNotification(g.noteConst.NOTE_LEGION_BATTLE_CLEAR_MAN,{old_key=a.dataInfo.key})g.moduleManager.close(g.panelNameConst.copySuccessPanel)a:closeHandler()end g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=c})else a.pvpProxy:insertCDTimer(a.dataInfo.key,d)a:_manFail()end end,{a.dataInfo.pid,a.dataInfo.serverid,b.fightReport})end
function fightFailed(a,b)a.pvpProxy:attackResult(function(b)a.pvpProxy:insertCDTimer(a.dataInfo.key,d)a:_manFail()end,{a.dataInfo.pid,a.dataInfo.serverid,{}})end
function _manFail(a)local b=FightProxy:getUserInfo()local c=CopyAccountDto:new()c.type=CopyAccountDto.TYPE_LEGION_MAN c.copper=0 c.gold=0 c.fame=0 c.myInfo={name=a._users["1"].uname,fc=a._users["1"].fight_force}c.friendInfo={name=a._users["2"].uname,fc=a._users["2"].fight_force}a.dataInfo.isFirst=false c.backCb=function()g.moduleManager.close(g.panelNameConst.copyFailPanel,{dto=c})a:closeHandler()end g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=c})end
function updataNumOfBallet(a,b)super.updataNumOfBallet(a,b)local c=g.databaseManager.randArmyConfigReader:getRowById(1)local d=b.data.round if d==c.skip_round then sendNotification(g.fightNote.FN_ADJUSTBUTTONPOSITION,{id=2})end end
function getName(a)return g.sceneNameConst.legionManFightScene end
_B(_M,"dispose",224) end end,true)
_R("game/modules/fight/scene/MineCsFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
MineCsProxy=_RM("mineCs.MineCsProxy"):ins()
PVPFightStartUI=_RU"fightStartUI.PVPFightStartUI"
_B(_M,"ctor",1348)
function getName(a)return g.sceneNameConst.mineCsFightScene end
function fightSuccess(a,b)a:endCallback({result=1,data=b})end
function fightFailed(a,b)a:endCallback({result=0,data=b})end
function endCallback(a,b)MineCsProxy._tmpData.battleCB(b)end
_B(_M,"showFightBeginIcon",6319,"removeFightBeginUI",4270,"onJumpFight",164) end)
_R("game/modules/fight/scene/MineFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
MineProxy=_RM("mine.MineProxy"):ins()
PVPFightStartUI=_RU"fightStartUI.PVPFightStartUI"
_B(_M,"ctor",1348)
function getName(a)return g.sceneNameConst.mineFightScene end
function fightSuccess(a,b)a:endCallback({result=1,data=b})end
function fightFailed(a,b)a:endCallback({result=0,data=b})end
function endCallback(a,b)MineProxy._tmpData.battleCB(b)end
_B(_M,"showFightBeginIcon",6319,"removeFightBeginUI",4270,"onJumpFight",164) end)
_R("game/modules/fight/scene/NormalFightReportScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
FightProxy=require("game.battle.fight.FightProxy"):ins()
CopyAccountDto=_RS"copy.CopyAccountDto"
_B(_M,"ctor",1348,"closeHandler",1008,"getName",510,"fightSuccess",700,"fightFailed",699)
function endCallback(a,b)
print("endCallback ",b)
local c=FightProxy:getUserInfo()
if c then
local d=c["1"]
local e=c["2"]
local f=CopyAccountDto:new()
f.type=CopyAccountDto.TYPE_FIGHT_REPORT
f.myInfo={name=d.uname,fc=d.fight_force,quality=d.fight_force}
f.friendInfo={name=e.uname,fc=e.fight_force,quality=e.fight_force}
f.fightReport=a.data.battleRecord
if b==1 then
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=f})
else
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=f})
end
else
g.moduleManager.backScene()
end
end end)
_R("game/modules/fight/scene/NormalFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
GuideConst=_RC"GuideConst"
BattleGuideManager=require("game.battle.battleGuide.BattleGuideManager")
proxy=_RM("copy.CopyProxy"):ins()
function ctor(a,b)
local c=b
local d=false
if type(b)=="table"then
c=b.isReport
a._copyId=b.id
d=b.isFirstFight
end
a.is_before_login_fight=a._copyId==GuideConst.FIRST_COPY_ID
super.ctor(a,c)
if a._copyId and a._copyId==GuideConst.FIRST_COPY_ID then
BattleGuideManager:ins():initByCopyId(a._copyId)
a.menulayer:initGuide(BattleGuideManager:ins())
a.fightlogic:regBattleGuide(BattleGuideManager:ins())
end
if a._copyId==100202 and g.guideManager:getOnceGuideRunningState()==true then
a.menulayer:initGuideCopyStatus()
end
if g.guideManager:checkIsGuide()then
if d and a._copyId==GuideConst.NORMAL_FIRST_COPY_ID then
a.menulayer:initNormalLeadGuide()
end
local e=GuideConst.GUIDE_COPY_IDS
for f,h in ipairs(e)do
if h==a._copyId and d then
a.menulayer:initGuideCopyStatus()
end
end
end
a:sceneReady()
if(g._autoCopyEnabled or g._autoTmCopyEnabled)and a._copyId~=GuideConst.FIRST_COPY_ID then
local tries=0
local function trySkip()
tries=tries+1
if not(g._autoCopyEnabled or g._autoTmCopyEnabled)or not a or(tolua and tolua.isnull and tolua.isnull(a))then return end
local fl=_G._FIGHTLOGIC
if fl and fl.allfight_over then return end
if a.menulayer and a.menulayer.gotoEndEvent and fl and fl.currentEnemyTeam and fl.currentEnemyTeam>=1 and fl.round and fl.round>=1 and fl.roleArray and next(fl.roleArray)then
pcall(function()a.menulayer:gotoEndEvent()end)
return
end
if tries<25 then g.util:performWithDelay(a,trySkip,0.25)end
end
g.util:performWithDelay(a,trySkip,0.35)
end
end
_B(_M,"closeHandler",1197,"fightSuccess",2878,"fightFailed",2312,"fightDraw",702,"fightTimeout",701) end)
_R("game/modules/fight/scene/NormalFightTimeReportScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
FightProxy=require("game.battle.fight.FightProxy"):ins()
CopyAccountDto=_RS"copy.CopyAccountDto"
_B(_M,"ctor",1348,"closeHandler",1008,"getName",510,"fightSuccess",700,"fightFailed",699)
function endCallback(a,b)
print("endCallback ",b)
local c=FightProxy:getUserInfo()
if c then
local d=c["1"]
local e=c["2"]
local f=CopyAccountDto:new()
f.type=CopyAccountDto.TYPE_FIGHT_REPORT
f.myInfo={name=d.uname,fc=d.fight_force,quality=d.fight_force}
f.friendInfo={name=e.uname,fc=e.fight_force,quality=e.fight_force}
f.fightReport=a.data.battleRecord
if b==1 then
g.moduleManager.open(g.panelNameConst_TM.copySuccessPanel,{dto=f})
else
g.moduleManager.open(g.panelNameConst_TM.copyFailPanel,{dto=f})
end
else
g.moduleManager.backScene()
end
end end)
_R("game/modules/fight/scene/NormalTimeFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
GuideConst=_RC"GuideConst"
BattleGuideManager=require("game.battle.battleGuide.BattleGuideManager")
proxy=_RT("copy.CopyProxy"):ins()
function ctor(a,b)
local c=b
local d=false
if type(b)=="table"then
c=b.isReport
a._copyId=b.id
d=b.isFirstFight
end
a.is_before_login_fight=false
super.ctor(a,c)
a:sceneReady()
if g._autoTmCopyEnabled then
local tries=0
local function trySkip()
tries=tries+1
if not g._autoTmCopyEnabled or not a or(tolua and tolua.isnull and tolua.isnull(a))then return end
local fl=_G._FIGHTLOGIC
if fl and fl.allfight_over then return end
if a.menulayer and a.menulayer.gotoEndEvent and fl and fl.currentEnemyTeam and fl.currentEnemyTeam>=1 and fl.round and fl.round>=1 and fl.roleArray and next(fl.roleArray)then
pcall(function() a.menulayer:gotoEndEvent() end)
return
end
if tries<25 then
g.util:performWithDelay(a,trySkip,0.25)
end
end
g.util:performWithDelay(a,trySkip,0.35)
end
end
_B(_M,"closeHandler",1197,"fightSuccess",2878,"fightFailed",2312,"fightDraw",702,"fightTimeout",701) end)
_R("game/modules/fight/scene/PassCityEliteFightScene",function(...) module(...,seeall"game.battle.fight.FightScene_h",_PS)proxy=_RM("passCity.PassCityProxy"):ins()CopyAccountDto=_RS"copy.CopyAccountDto"
_B(_M,"ctor",1022,"closeHandler",531,"fightSuccess",4888,"fightFailed",590)
function win(a)local b=CopyAccountDto:new()b.type=CopyAccountDto.TYPE_TOWER_ELITE b.backType="passCityElite"b.drop=a.proxy:getRewardData()a.proxy:updateStatus()b.backCb=function()g.moduleManager.close(g.panelNameConst.copySuccessPanel)a:closeHandler()end g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=b})end
function fail(a)local b=CopyAccountDto:new()b.type=CopyAccountDto.TYPE_TOWER_ELITE b.backCb=function()g.moduleManager.close(g.panelNameConst.copyFailPanel)a:closeHandler()end g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=b})end
_B(_M,"fightDraw",702,"fightTimeout",701) end)
_R("game/modules/fight/scene/PassCityFightScene",function(...) module(...,seeall"game.battle.fight.FightScene_h",_PS)PassCityFightSceneTips=_RM"passCity.PassCityFightSceneTips"PassCityProxy=_RM"passCity.PassCityProxy"CopyAccountDto=_RS"copy.CopyAccountDto"
function ctor(a,b)regNotification(g.fightNote.FN_HEALTHCHANGE,a._healthChangeHandler,a)super.ctor(a,false)a._proxy=PassCityProxy:ins()a.pointInfo=b.pointInfo a.enemyInfo=b.enemyInfo a:_initFightTips()a:sceneReady()end
function updataNumOfBallet(a,b)super.updataNumOfBallet(a,b)b=b.data local c=b.string local d=g.util:split(c,"/")a._curRound=d[1]a._maxRound=d[2]if a._tips_pass and(not tolua.isnull(a._tips_pass))then a._tips_pass:refreshLayout()end end
function _initFightTips(a)local b=PassCityFightSceneTips:new()a:addWidget(b)b:setData(a.pointInfo,a,a.enemyInfo)b:setPosition(ccp(0,0))a._tips_pass=b a._tips_pass:refreshLayout()sendNotification(g.fightNote.FN_ADJUSTBUTTONPOSITION,{id=1,position=ccp(50,g.config.fixSize.height-90-50)})sendNotification(g.fightNote.FN_ADJUSTBUTTONPOSITION,{id=4,position=ccp(9950,9950)})sendNotification(g.fightNote.FN_ADJUSTBUTTONPOSITION,{id=5,position=ccp(9950,9950)})sendNotification(g.fightNote.FN_ADJUSTBUTTONPOSITION,{id=6,position=ccp(g.config.fixSize.width-50,g.config.fixSize.height-90-50)})end
function _healthChangeHandler(a,b)b=b.data if b.isEnemy then a._enemyBleedPercent_pass=b.percent else a._selfBleedPercent_pass=b.percent end if a._tips_pass then a._tips_pass:refreshLayout()end end
function getDemagePercent_pass(a)return 100-a:getEnemyLessBleedPercent_pass()end
function getLessBleedPercent_pass(a)return a._selfBleedPercent_pass or 100 end
function getEnemyLessBleedPercent_pass(a)return a._enemyBleedPercent_pass or 100 end
function getCurRound_pass(a)return a._curRound or 1 end
function getMaxRound_pass(a)return a._maxRound end
function closeHandler(a)g.mainData.passCityData:delHpOfPause()g.moduleManager.backScene()end
_B(_M,"closeHandler_pass",531)
function fightSuccess(a,b)local c=function(b)if type(b)=="table"and b.battle_Result==1 then a:win(b)elseif b.battle_Result==0 then a:fail(b)end end a._proxy:fightResultCb(c,b.fightReport)end
function fightFailed(a,b)a:fightSuccess(b)end
_B(_M,"fightDraw",702,"fightTimeout",701)
function win(a,b)local c=CopyAccountDto:new()c.type=CopyAccountDto.TYPE_PASS_CITY local d=g.mainData.passCityData:getCurPointInfo().reward local e=#(d)local f={}local h=g.mainData.passCityData:getActMultiple()for i=1,e do f[i]={}f[i][1]=d[i][1]f[i][2]=d[i][2]f[i][3]=g.util:safeFloor(d[i][3]*h*g.mainData.passCityData:bookAdd(d[i][1]))end c.resource=f g.rewardManager:addRewardsByFixTb(c.resource,false)local j=g.util:parseDropsToTable(b.drop)c.drop=j local k,l,m,n=g.util:parseDrops(b.drop)local o=g.util:mergeTable(k,l)local p=g.util:mergeTable(m,n)local q=g.util:mergeTable(o,p)g.rewardManager:addRewardsByFixTb(l,false)a._proxy:updateHpAndRage(b.state)a._proxy:passCitySuc()g.mainData.passCityData:resetOnteamHeroAfterBattle()c.backCb=function()a:closeHandler_pass()end g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=c})end
function fail(a,b)a._proxy:updateHpAndRage(b.state)g.mainData.passCityData:resetOnteamHeroAfterBattle()local c=CopyAccountDto:new()c.type=CopyAccountDto.TYPE_COPY c.backCb=function()a:closeHandler_pass()end g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=c})end
function dispose(a)removeNotification(g.fightNote.FN_HEALTHCHANGE,a)if a._tips_pass then a._tips_pass:dispose()a._tips_pass=nil end super.dispose(a)end end)
_R("game/modules/fight/scene/PillCopyFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
PillCopyStronghProxy=_RM"pillCopy.strongh.PillCopyStronghProxy"
_B(_M,"dispose",965)
function ctor(a,b)
a.proxy=PillCopyStronghProxy:ins()
local c=b
if type(b)=="table"then
c=b.isReport
a._copyId=b.id
a._chapter_id=b.chapter_id
end
super.ctor(a,c)
a:sceneReady()
end
_B(_M,"fightSuccess",2469,"fightFailed",2468,"fightDraw",702,"fightTimeout",702,"closeHandler",2387) end)
_R("game/modules/fight/scene/PlunderFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
function closeHandler(a)
g.moduleManager.open(g.sceneNameConst.townScene,{isPlunderBack=true})
end
_B(_M,"fightSuccess",589,"fightFailed",589,"fightDraw",589,"fightTimeout",589) end)
_R("game/modules/fight/scene/PreySpiritFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
function ctor(a,b)
super.ctor(a,false)
a._successCb=b.successCb
a._failCb=b.failCb
a._backCb=b.backCb
a:sceneReady()
if b.isNotShowBackBtn then
a.menulayer:setFirstPreySpiritFight()
end
end
function closeHandler(a)
if a._backCb then
a._backCb()
else
g.moduleManager.backScene()
end
end
_B(_M,"fightSuccess",1848,"fightFailed",1349,"fightDraw",702,"fightTimeout",701) end)
_R("game/modules/fight/scene/RebelFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
RebelProxy=_RM("rebel.RebelProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
function ctor(a,b)
super.ctor(a)
regNotification(g.fightNote.FN_REFREHEROICON,a.onFightStart,a)
a.data=b
end
_B(_M,"closeHandler",1204)
function getName(a)return g.sceneNameConst.rebelFightScene end
_B(_M,"fightSuccess",700,"fightFailed",699,"fightDraw",699,"fightTimeout",699)
function endCallback(a,b)RebelProxy._mainData.battleCB(b)end
function showFightBeginIcon(a,b,c)
UIEffectUtil:delayDoCallback(a,100,b)
local d=a.data
local e=d.sAttackBuff*d.eLevelBuff
effectCB=function()
a:showDeclareCharacter(e)
end
UIEffectUtil:delayDoCallback(a,70,effectCB)
end
function onFightStart(a)a:showFightBuff()end
function showFightBuff(a,b)
local c
local d=a.data
local e=0
local f=90
a.damageBuffPanel=g.baseJsonUI:new("UI_rebel_attackDamageBuff")
a.bgImg=a.damageBuffPanel:getUIByName("Image_bg")
a.evolvePnl=a.damageBuffPanel:getUIByName("Panel_evolve")
a.sAttackPnl=a.damageBuffPanel:getUIByName("Panel_strongAttack")
a.evolveLevelLab=a.damageBuffPanel:getUIByName("Label_evolveLevel")
a.evolveBuffLab=a.damageBuffPanel:getUIByName("Label_evolveBuff")
local h=a.damageBuffPanel:getUIByName("Image_jinjie")
local i=h:getPositionX()
local j=h:getSize()
local k=a.damageBuffPanel:getUIByName("Label_evolveLevel")
k:setPositionX(i+j.width/2+15)
local l=a.damageBuffPanel:getUIByName("Image_11")
i=l:getPositionX()
j=l:getSize()
local m=a.damageBuffPanel:getUIByName("Label_evolveBuff")
m:setPositionX(i+j.width/2+15)
a:addWidget(a.damageBuffPanel)
a.evolveLevelLab:setText(d.eLevelSum)
a.evolveBuffLab:setText(d.eLevelBuff)
AudioEngine.playEffectByID(g.soundConst.SOUND_COPY_NEW_CHAPTER)
UIEffectUtil:playFadeInAndMoveBy(a.bgImg,10,20,-100,0)
UIEffectUtil:playFadeOutAndMoveBy(a.bgImg,110,130,-100,0)
if d.sAttackBuff==1 then
a.sAttackPnl:setVisible(false)
end
end
function dispose(a)removeNotification(g.fightNote.FN_REFREHEROICON,a)super.dispose(a)end end)
_R("game/modules/fight/scene/RobGrainFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
RobGrainProxy=_RM"robGrain.RobGrainProxy"
PVPFightStartUI=_RU"fightStartUI.PVPFightStartUI"
function ctor(a,b)
super.ctor(a)
a.robGrainProxy=RobGrainProxy:ins()
a.data=b
end
function getName(a)return g.sceneNameConst.robGrainFightScene end
_B(_M,"fightSuccess",700,"fightFailed",699)
function endCallback(a)a.robGrainProxy.tBattleCB()end
_B(_M,"showFightBeginIcon",6319,"removeFightBeginUI",4270,"onJumpFight",164) end)
_R("game/modules/fight/scene/RobTreasureFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
RobTreasureProxy=_RM("robTreasure.RobTreasureProxy"):ins()
function closeHandler(a)a.fightlogic:directToEnd(false)end
function getName(a)return g.sceneNameConst.robTreasureFightScene end
_B(_M,"fightSuccess",700,"fightFailed",699,"fightDraw",699,"fightTimeout",699)
function endCallback(a,b)RobTreasureProxy._tmpData.battleCB(b)end end)
_R("game/modules/fight/scene/RoyalCityFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
CopyAccountDto=_RS"copy.CopyAccountDto"
PVPFightStartUI=_RU"fightStartUI.PVPFightStartUI"
function ctor(a,b)
super.ctor(a,false)
a.dto=CopyAccountDto:new()
a.dto.type=CopyAccountDto.TYPE_ROYALCITY
a.data=b
a.dto.myInfo={name=b["myInfo"]["name"],fc=b["myInfo"]["fc"]}
a.dto.friendInfo={name=b["oppoInfo"]["name"],fc=b["oppoInfo"]["fc"]}
a.dto.fightReportId=b["fightReportId"]
a.dto.battle_bg=b.battle_bg
regNotification(g.fightNote.FN_JUMPFIGHT,a._onJumpfight,a)
end
_B(_M,"_onJumpfight",169,"showFightBeginIcon",6608,"closeHandler",2082,"removeUI",4270,"fightSuccess",3946,"fightFailed",4711,"fightDraw",4711,"fightTimeout",4711)
function getName(a)return g.sceneNameConst.royalCityFightScene end
_B(_M,"dispose",2537) end)
_R("game/modules/fight/scene/SixYearBossCopyFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
SixYearBossCopyProxy=_RM"activity.actSixyear.actSixYearBoss.ActSixYearBossProxy"
_B(_M,"dispose",965)
function ctor(a,b)
a.proxy=SixYearBossCopyProxy:ins()
local c=b
if type(b)=="table"then
c=b.isReport
a._copyId=b.copyId
end
super.ctor(a,c)
a:sceneReady()
end
_B(_M,"fightSuccess",1837,"fightFailed",1836,"fightDraw",702,"fightTimeout",702,"closeHandler",1294) end)
_R("game/modules/fight/scene/SoaringCopyFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
SoaringCopyProxy=_RM"soaringCopy.SoaringCopyProxy"
_B(_M,"dispose",965)
function ctor(a,b)
a.proxy=SoaringCopyProxy:ins()
local c=b
if type(b)=="table"then
c=b.isReport
a._copyId=b.copyId
end
super.ctor(a,c)
a:sceneReady()
end
_B(_M,"fightSuccess",1837,"fightFailed",1836,"fightDraw",702,"fightTimeout",702,"closeHandler",1294) end)
_R("game/modules/fight/scene/StatueCopyFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
StatueCopyStronghProxy=_RM"statueCopy.strongh.StatueCopyStronghProxy"
_B(_M,"dispose",965)
function ctor(a,b)
a.proxy=StatueCopyStronghProxy:ins()
local c=b
if type(b)=="table"then
c=b.isReport
a._copyId=b.id
a._chapter_id=b.chapter_id
end
super.ctor(a,c)
a:sceneReady()
end
_B(_M,"fightSuccess",2469,"fightFailed",2468,"fightDraw",702,"fightTimeout",702,"closeHandler",2387) end)
_R("game/modules/fight/scene/TestFightScene",function()return function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
FightProxy=require("game.battle.fight.FightProxy"):ins()
Amf3Util=require("utils.Amf3Util")
function closeHandler(a)g.moduleManager.openScene(g.sceneNameConst.mainScene)end
local inputString="eJy9mQtUFNcZx3fgA3nISyC8RCBBS1NqF0LthlCLZsNBDzGbFQjHmsiwM7CLu7Ob2VmycoiH4SngOzGCDzTxlRiSaKJRa48aPSaeSmq0aY/RJNrE+EjSmDYxnqOm9ps7M8uurDxy2p4Dl+9+c+/M7P39v+9+lw0Lp0KreAsDx/f8Korm+dksy4QGUtD4w46+GJeT5Wdw1fawcCowB5uEakuNWZhXbedNLCxdfzsi3MXRNjZ44pU1yy/s7/ls3cuXV/Z8sWzzpaVdUU+7aKtFWADBMQzPOp3z8BFhVGAu3iUEltzafyHMa9alvhWXu5Zcen5DJARHQxRFRdHC/FIXzwEVX0ULgpVV3iIG37CUpW05+IrYTa2xM9M4i422zp5vsVpDgyj8gaY3F8eDaiUDleIZpdwlyiKwNumFlnXtnp1BOvjrsNICK3k3X1wQQ5ycywZUrHzdYmODpv3N8o+vCjUa2VVl4Rigkuroecod3ALeO41nLRxZoHlWto61ApM64DHZnQJoUgYcrNsBnXs/WZ7q4O01ZJnkSZFJHoc0pPH61xvjnQLNK5eBiqq2cLS12AHtbdkxxJ4mzAdxc0gK6TzKWllWz1aDuKtA8dA1FpPioSTQxSxvD42QVnGMGT/06m+2PRtqFtCKiHHYnRbBYucgIlx+nhgYZbK7OIFfABoJgbzaqJxwXONCXGuKUtZe7D7eBxrF2oHWvdKYdXVDjskm9vervlW836/6XrZubNRBQLjJxeMHbXz/6g/hNtqtmFHoNdI1LIgxUeiVzXtiZ9hsLo6dwTjxcbEOVpjnlF5VYv4bbU6eVqsFioqnn6Hns/N4mpsPQQlyR/6cmmjQRJgd02knC7tWOpJs0jLiwhLHB4FJNmkR1f7aYvk6Lirpt/QFyAM8jqWmGCtLM6QzJ5YQJzafYuEE1mplTYJ8LbWG5VieMCSOtiXTY80OA4sTOAHEjsg09Umq70himvosj6vwvoHbeOa2ViYQ/nraJi3RIUUOZRwjOw5qEb8ArxeHmnj8u70h3IGAF8DiwnDGzuCA7op46YqRdVpQvFszJ5Lr6nwjjUKBbSFp0hi9j2sieWffgS35E8lr+3qbhTST3YZvLd9gGsPAi8n3yS51pORsqcjgJdN7YKd7ouLzHrm6Nr6KfdjFy+u9qyRF7qmr0hwdRXOC5QnWAgyxZptdIN4fQZxoFRPn4y4OWgtiMcUpI5pA6UhXmoUkR51j4EV6mFTse7/EJnc+iGem6GBxp7EAxO/mTkVpW1KcFivLYezz0orCipnxTpa2Kr128wMo2lLeUlPD8gbebrNjSnKoby3kDFw0sozL5H3tFxz7jJ+VaKmQQnw6dK+7mKWH6iIILgYxYCZQJRj8UmyemIOxGUgC87mOXanYCSWdxne2VUKIbL1aLFtid3+0Grn9cWp0i93fJXnu0fjpt4sgeDT3yJannb8MYXL095xW80DPxx7rAmhmQeOZ9/IMpDWCOLYUA74c47wCf+cCPAWAN66EfXviq+BVloGDmO1adteaoWUHWwtVVniMg4UOaPtnLQ/imgopOErqsBHcIG4YVw/7Ehvgbc1COJwiamC7VQTonSEGw2tZYgjKWQzDJkOOQy/tLirJkAPRxyeOhdYJYiSuvhgNL2nFcahTMQ6WZIr3oDZTvSJSYtRakOETlLJPTEThJpi8ZSuIyahdcTww4gTUq5iOUhXvlcZmojjFSdKILFSieD8+FMXXATrouOlG8V3IRfF9/kgCzaF2PGITtdKMXKnJ81LK9uV6WFReBGNRKoFEKlFEKuKG5npvsYRCgCel+xNG42cnNTg++26DFPLt0SgYtH5s1CgSGUoCX77bbiCtjwSUDJ8jZ/i5EPQUSeaVcLCFkdVwOKMaWjeBGVo7c2uhnKhBDMEN9HQcyqGvFOXQ7kY5LEpHOTRNqIfdelkOe8pQDq8VoBw2PoJy2FGSQDKgkhCRsEcd4hQJve5O/hvSkf8yA/JfXIj811eI+dA+RSyADi1hjFBXTR051J2TddB5Ph2hnipAqCcfEwvvjvKb9xCloQjCB6HER1CIKdQ/GtkaL1uNN1Y1oqUE+I0j3TBGuUfGQNx/3nwMx4zidjL9s9c2Qqi61wcNS/9a14cG0vqjrx1E/8iJpwdyQWv/I0i/v7QWnrCCEekHOWDR1um8VBIh/S0GpL9Wg/TXNwzQPxqC9HcD0n+1AenvKRwW98sGxL2mGHGvrFRxP5+FuLFJhlZu5KT7kpF0XwWSfj8LSfc/FG/FbKBEb9dcmftkSV/+4V/MQfjGIhjjSfmxKvwvCfyhghcHXRkqeFU1/MstR2/j2SuXlVx/bpNBzuWN57bpZOtWpxlgWLqnrnxmIK0fulrdILq79tMDdJtvmzHTd8yuBcYKZRzUY6ZfVyll+kkCnEG2Z9xuuF1YD288IJN9vRjJbopDsuuikezWTB+yuJQ6qRmLNQuSRUsJ5IFEvqYeoSLBRNj521Em5mUlmJiPaXH6pWAkezFJzJZZrph5N5Y/0wNbBCGeOI6XUfbe/sF3/4bQGNK5sSNEAXPzAwXCoMJbtvaqYdkDHitYtboLPILovX2NCCL8J9xfSfW3CmWJ3D6Upe72g6t+tG4pj/+8q1u1Xj+kWssaJbGILV+/aSCtP7HgT46vWI4f08liWVtcDW1v/tYMbdvdtWDC000qB6UO6OjJR7Xs1QpwXV8H162YCPrz68HdAGKekgfey0O1vOZGtRwwD5sH+vSoFoz5OOgtQLXguHxYrUPJYJMs0R6xWjbqdNB1UYNquc6jWq4HxTvtLrVkxI1lsp/87zkq58pH5fH+DscpQE3Aa+mw/MtPX7hXOvhmAjUJz7mvVDx+SKPJAup+vJwNzGTQaPGg+tHLuRCXB03rd+6YAkGUDtrPTsH3+/ND+GpHp06VGqpQPlROh9Xfnpmoh4giiEDNhs0EjVpxkhOjl2ID73YupKgRHB6bjESN3QY1v9xNUJhfzh2ONZAWJRPjLZk5vlrZc35aFZyKZmD7g1hC3pyJieXqr2thDmolgoNKLBp6s1ArvYIAf9XUwUmpZHgpsh4OZjXAvrSF8BaNYnlbLwZIOz7AiyypG3wUgxLRSc1YqYmUZBMNvZyaX1Y0kEIRFYPdAqlJhLck2eDg8dAyCXXTxKNuGJRNU7ZyKiHHGSKhGMXhgrZ0lFNTNsrpkBXldDAzH5rXcTpYdbWhAJr3/XIqNL8bogoIm1ypQcLZat75w3g9NKeSYwM1E6BEPfUfLveGGIEQxwy39TfNkmeW4UykNvx447AbxpHTCwykNcIcb55iEQGqUYG+deKBKngjUwbaujgSgV5PrwWjXAXG4lbxxZM8nM8T4Ki2Dt4xuOFmsCf0DwDS3FuMIDfHIcj9FcODLFBDX6n4EeSScgSJzWB8olHBJpZ68TqYqfBq+o7XwfOLApDX2p8jr61hZONPq7JaOIaT/kXkSQT+ER4NGCjnw4Yo51NHDlGp7EdOcdRV/pIyA2n9JfcHB1f572d48T2LAdt69HFS5Zcpdd7qeCVgxdV5WOc9V4oh21nuh/F2s8xYf2dp7w80OdqRWm9piAqa1HoYwEpVP1raXxl18FxvGNJe/iTSXjtVLe/9of0Eo1N8gpT3GJ0BanSK2xbeWRSM8Z89B3ZoGay47Vlfrncfbxw23f7lwMcG0t4ZnSW+0bn3/BgveucykN5HSK8M020GB9WYbk/l8XBrnACno+vgQ60brs71kHsnDskhL/8bM5bbOqkZKzWR0JbnE50vlCK0F5O9NubR87oRjNHZLvFam4q8tiwUZ3ntyf6gXW0fKMvDBpflCGKEUaiU6B7OE/A8PuzU/0XdfuFmloG0Q+2rQZXwx78nyaBPjkPQGyMQ9J8eJQX77zFMQxH0v50YpuuzBfhaVweXKzBIV071oCbbKjmJb0kd7Y5KEnFvmNeOmizhHD3vK3U6WPlFLfJeRiHvniq5dPeP+tgJ3D0TSdnus3seqPqJ8dl0gP7vxefxLVEG0t4Rn8p/UnJ8o/TtHwu9onRnHMJ7JY2cpUWQo3T973j4Ctl9kFUH/cVuuJY4wigdeg/9P0cplcS6BZ5+1M45BZbHJclguToLb+dsLCfI33xQVALPOqy0iXwvFSpN4ZiH7RxDvjbBfprFOYtlGaPdxTF6WqADwi1OQ7khMNbE253O0gUONpgKr6oxWEzSd2044T+SC/cz"
function getDefFightData(a)
local b=io.open(CCFileUtils:sharedFileUtils():getWritablePath().."/log.json","rb")
if(b)then
local c=b:read("*a")
a.fightData=GameUtil:zipData(c)
b:close()
return a.fightData
end
if(a.fightData)then
a.fightData=GameUtil:zipData(amf3 .encode(a.fightData))
print("读取配置文件战报",CCFileUtils:sharedFileUtils():getWritablePath())
else
a.fightData=CCCrypto:decodeBase64(fightString)
print("读取默认字符串战报")
end
return a.fightData
end
function ctor(a)
_G.ISFIGHTDEBUG=true
a:initUI()
a._fightInput=amf3 .decode(GameUtil:unzipData(CCCrypto:decodeBase64(inputString)))
a:simulateServerByInput(a._fightInput)
a:client(GameUtil:zipData(amf3 .encode(FightReportCreater:getReport())))
super.ctor(a,true)
end
function save_table(a,b,c)
local function d(a)
return string.format("%q",a)
end
local e,f="   ","\n"
local g,h=io.open(c,"wb")
if h then return h end
local i,j={b},{[b]=1}
g:write("return {"..f)
for k,l in ipairs(i)do
g:write("-- Table: {"..k.."}"..f)
g:write("{"..f)
local m={}
for n,o in ipairs(l)do
m[n]=true
local p=type(o)
if p=="table"then
if not j[o]then
table.insert(i,o)
j[o]=#i
end
g:write(e.."{"..j[o].."},"..f)
elseif p=="string"then
g:write(e..d(o)..","..f)
elseif p=="number"then
g:write(e..tostring(o)..","..f)
end
end
for q,r in pairs(l)do
if(not m[q])then
local s=""
local t=type(q)
if t=="table"then
if not j[q]then
table.insert(i,q)
j[q]=#i
end
s=e.."[{"..j[q].."}]="
elseif t=="string"then
s=e.."["..d(q).."]="
elseif t=="number"then
s=e.."["..tostring(q).."]="
end
if s~=""then
t=type(r)
if t=="table"then
if not j[r]then
table.insert(i,r)
j[r]=#i
end
g:write(s.."{"..j[r].."},"..f)
elseif t=="string"then
g:write(s..d(r)..","..f)
elseif t=="number"then
g:write(s..tostring(r)..","..f)
end
end
end
end
g:write("},"..f)
end
g:write("}")
g:close()
end
function client(a,b)FightProxy:decodeFightReport(b)end
function simulateServerFun(a)
local b=amf3 .decode(GameUtil:unzipData(a:getDefFightData()))
b.fightBaseData.isJump=true
FightProxy:setFightBaseData(b.fightBaseData)
FightProxy:setFightData(b.serverData)
a:simulateServer()
a:outPutLog(FightUtils.FightLogInfo,"/Users/zhangyuliang/Desktop/battle_log/模拟后端校验版本.lua","模拟后端校验版本")
end
function simulateServerByInput(a,b)
local c=collectgarbage("count")
print("1==fightBeginMemory(MB): "..c/1024)
local d={
fightCondition=b.endCondition and b.endCondition or{},
bgPic=b.bgPic,
isNeedRoundData=b.isNeedRoundData
}
FightProxy:setFightBaseData(d)
FightProxy:setFightData(b)
a:simulateServer()
end
_B(_M,"simulateServerAndShowFun",2)
function outPutLog(a,b,c,d)
local e=g.util:tableToString(b,true)
local f=io.open(c,"w")
if(f)then
f:write(e)
f:close()
print(d)
end
end
function initUI(a)
local b=CCLabelTTF:create("输出战斗日志","","26")
local c=CCMenuItemLabel:create(b)
a.debugBtn=CCMenu:createWithItem(c);
c:registerScriptTapHandler(function()
a:outPutLog(FightUtils.FightLogInfo,"/Users/zhangyuliang/Desktop/battle_log/校验版本.lua","存储转换后的当前校验日志")
a:outPutLog(_G.fightRandomSeed.randomSeed_list,"/Users/zhangyuliang/Desktop/battle_log/client_seed.lua","存储转换后的当前校验日志")
end)
a.debugBtn:setPosition(ccp(568,320))
a:addChild(a.debugBtn)
end
function simulateServer(a)
local b=g.timeManager:getServerTime()
_G.IS_SERVER=true
_G.IS_CLIENTTEST=true
a.oldSendNotification=sendNotification
_G.sendNotification=function()end
local c=require("game.battle.fight.FightOperateLogic"):new()
_G._FIGHTLOGIC=c
c:start()
c:stop()
_G.IS_SERVER=false
_G.IS_CLIENTTEST=false
_G.sendNotification=a.oldSendNotification
local d=g.timeManager:getServerTime()-b
local e=collectgarbage("count")
print("2==fightOverMemory(MB): "..e/1024)
print("run time: "..d)
end
function simulatePVP(a)
a.inputData=CCCrypto:decodeBase64(inputString)
a:outPutLog(a.inputData,"/Users/zhangyuliang/Desktop/battle_log/input.lua","input object")
FightProxy:clearData()
FightProxy:setFightData(a.inputData)
FightProxy._isPVP=true
FightProxy:setFightOperateType({1,1,1,1,1,1})
end
function fightSuccess(a,b)
g.moduleManager.openScene(g.sceneNameConst.mainTestScene)
CCMessageBox("战斗胜利！","战况")
end
function fightFailed(a,b)CCMessageBox("战斗失败！","战况")end
function fightDraw(a,b)
g.moduleManager.openScene(g.sceneNameConst.mainTestScene)
CCMessageBox("平局","战况")
end
function fightTimeout(a,b)
g.moduleManager.openScene(g.sceneNameConst.mainTestScene)
CCMessageBox("进攻超时","战况")
end end end,true)
_R("game/modules/fight/scene/TmArenaFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
ArenaProxy=_RM("arena.ArenaProxy"):ins()
PVPFightStartUI=_RU"fightStartUI.PVPFightStartUI"
_B(_M,"ctor",2480,"closeHandler",1888,"removeFightBeginUI",4270)
function getName(a)return g.sceneNameConst.tmArenaFightScene end
_B(_M,"fightSuccess",700,"fightFailed",699,"fightDraw",699,"dispose",1745) end)
_R("game/modules/fight/scene/TmFriendFightScene",function(...) module(...,seeall"game.battle.fight.FightScene_h",_PS)CopyAccountDto=_RS"copy.CopyAccountDto"PVPFightStartUI=require"ui.fightStartUI.PVPFightStartUI"
function ctor(a,b)super.ctor(a,false)a.dto=CopyAccountDto:new()a.dto.type=CopyAccountDto.TYPE_FRIEND a.data=b a.dto.myInfo={name=b.myInfo.name,fc=b.myInfo.fc}a.dto.friendInfo={name=b.oppoInfo.name,fc=b.oppoInfo.fc}a.dto.battle_bg=b.battle_bg regNotification(g.fightNote.FN_JUMPFIGHT,a._onJumpfight,a)end
_B(_M,"_onJumpfight",169)
function showFightBeginIcon(a,b)local c={}c.myInfo=a.data.myInfo c.oppoInfo=a.data.oppoInfo c.cb=function()b()a:removeUI()end c.bOppoStart=c.myInfo.fc<c.oppoInfo.fc a.ui=PVPFightStartUI:new(c)a:addChild(a.ui)end
_B(_M,"closeHandler",2082,"removeUI",4270)
function fightSuccess(a,b)a.dto.fightReport=b.fightReport g.moduleManager.open(g.panelNameConst_TM.copySuccessPanel,{dto=a.dto})end
_B(_M,"fightFailed",3839,"fightDraw",3839,"fightTimeout",3839)
function getName(a)return g.sceneNameConst.tmFriendFightScene end
_B(_M,"dispose",2537) end)
_R("game/modules/fight/scene/TopKingFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
CopyAccountDto=_RS"copy.CopyAccountDto"
PVPFightStartUI=_RU"fightStartUI.PVPFightStartUI"
function ctor(a,b)
super.ctor(a)
a.data=b
a._call_back=a.data.call_back
a:sceneReady()
end
_B(_M,"showFightBeginIcon",5285)
function removeFightBeginUI(a)
if a.ui then
a.ui:dispose()
if a.ui:getParent()then
a.ui:removeFromParentAndCleanup(true)
end
end
a.ui=nil
end
function fightSuccess(a,b)
local c=CopyAccountDto:new()
c.type=CopyAccountDto.TYPE_TOP_KING
c.fightReport=a.data["battleRecord"]
c.battleBg=a.data["battle_bg"]
c.fightReportId=a.data["fightReportId"]
c.myInfo=a.data["myFightData"]["myInfo"]
c.friendInfo=a.data["myFightData"]["oppoInfo"]
c.formationInfo=a.data["formationInfo"]
local d=a.data["myFightData"]["oppoInfo"]["server_id"]
local e=string.format(".s%s",d%10000)
c.friendInfo.name=c.friendInfo.name..e
c.auto_close=a.data["auto_close"]
local f=a.data["percentScore"]or 0
local h=g.mainData.topKingData:getLstScore()
local i=g.mainData.topKingData:getScore()
local j=i-h-f
if j>0 then
c.scoreTips=lang("translate_991")..j
else
c.scoreTips=lang("translate_992")..j
end
if f>0 then
c.addScoreTips="+"..f..lang("translate_1084")
end
local k=a._call_back
c.backCb=function()
g.moduleManager.backScene()
if k then
k()
end
end
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=c})
end
function fightFailed(a,b)
local c=CopyAccountDto:new()
c.type=CopyAccountDto.TYPE_TOP_KING
c.fightReport=a.data["battleRecord"]
c.battleBg=a.data["battle_bg"]
c.fightReportId=a.data["fightReportId"]
c.myInfo=a.data["myFightData"]["myInfo"]
c.friendInfo=a.data["myFightData"]["oppoInfo"]
c.formationInfo=a.data["formationInfo"]
local d=a.data["myFightData"]["oppoInfo"]["server_id"]
local e=string.format(".s%s",d%10000)
c.friendInfo.name=c.friendInfo.name..e
c.auto_close=a.data["auto_close"]
local f=a.data["percentScore"]or 0
local h=g.mainData.topKingData:getLstScore()
local i=g.mainData.topKingData:getScore()
local j=i-h-f
if j>0 then
c.scoreTips=lang("translate_991")..j
else
c.scoreTips=lang("translate_992")..j
end
if f>0 then
c.addScoreTips="+"..f..lang("translate_1084")
end
local k=a._call_back
c.backCb=function()
g.moduleManager.backScene()
if k then
k()
end
end
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=c})
end
_B(_M,"fightDraw",702,"closeHandler",531,"fightTimeout",701) end)
_R("game/modules/fight/scene/TradeFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
function closeHandler(a)g.moduleManager.openScene(g.sceneNameConst.tradeScene)end
_B(_M,"fightSuccess",589,"fightFailed",589,"fightDraw",589,"fightTimeout",589) end)
_R("game/modules/fight/scene/TrialRoadFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
_B(_M,"dispose",224)
function ctor(a,b)
super.ctor(a,true)
a._endCallBack=b
a:sceneReady()
end
_B(_M,"fightSuccess",1830,"fightFailed",1829,"fightDraw",694,"fightTimeout",694,"closeHandler",2190) end)
_R("game/modules/fight/scene/TwinsBattleFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
PVPFightStartUI=_RU"fightStartUI.PVPFightStartUI"
twinsBattleProxy=_RM("twinsBattle.TwinsBattleProxy"):ins()
function ctor(a,b)
super.ctor(a,true)
a.data=b
Logger.showInfo("self.data---%s",a.data)
a:sceneReady()
end
_B(_M,"showFightBeginIcon",5285,"removeFightBeginUI",4270,"closeHandler",531,"fightSuccess",700,"fightFailed",699)
function endCallback(a,b)twinsBattleProxy:battleCB(b)end
_B(_M,"fightDraw",699,"fightTimeout",699)
function getName(a)return g.sceneNameConst.twinsBattleFightScene end end)
_R("game/modules/fight/scene/UnifyWorldFightScene",function(...) module(...,seeall("game.battle.fight.FightScene_h"),_PS)
UnifyWorldProxy=_RM("unifyWorld.UnifyWorldProxy"):ins()
UnifyWorldFightStartUI=_RM"unifyWorld.fight.UnifyWorldFightStartUI"
function ctor(a,b)
super.ctor(a)
regNotification(g.fightNote.FN_JUMPFIGHT,a.onJumpFight,a)
a.data=b
a.endCallback=b.endCallBack
end
_B(_M,"closeHandler",1888)
function getName(a)return g.sceneNameConst.unifyWorldFightScene end
_B(_M,"fightSuccess",700,"fightFailed",699,"fightDraw",699)
function showFightBeginIcon(a,b)
local c=function(...)
a:removeFightBeginUI()
b()
end
local d=a.data
d.cb=c
a.ui=UnifyWorldFightStartUI:new(d)
a:addWidget(a.ui)
end
_B(_M,"removeFightBeginUI",4270,"onJumpFight",164,"dispose",1745) end)
