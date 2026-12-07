local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RT=_P.rt local _RU=_P.ru
_R("game/game_TM/modules_TM/dota/DotaConst/DotaConst",function(...) module(...,const)
NORMAL_PASS=0
NORMAL_CURRENT=1
NORMAL_UNOPEN=2
BOX_UNOPEN=0
BOX_OPEN=1
CELLTYPE_BOX="box"
CELLTYPE_STRONGH="strongh"
SWEEP_NO=0
SWEEP_ING=1
SWEEP_OK=2
RESET_MAX_TIMES=3 end)
_R("game/game_TM/modules_TM/dota/DotaProxy",function()return function(...)
module(...,seeall("game.modules.dota.DotaProxy"),package.seeall)_M=getfenv(1)local _BaseProxy_TM=require("core.BaseProxy_TM")
_getMainData=_BaseProxy_TM._getMainData _getDatabaseManager=_BaseProxy_TM._getDatabaseManager _getNetwork=_BaseProxy_TM._getNetwork
_getOpenSwitchData=_BaseProxy_TM._getOpenSwitchData _ins=nil
function ins()if not rawget(_M,"_ins")then rawset(_M,"_ins",_M:new())end return rawget(_M,"_ins")end
DotaConst=require("game.game_TM.modules_TM.dota.DotaConst.DotaConst")HeroFormationInfo=require("game.game_TM.struct_TM.heroOther.HeroFormationInfo")
FormationProxy=require("game.game_TM.modules_TM.formation.FormationProxy")
function essentialData(self)return{g.mainData_TM.userdata,g.mainData_TM.dotaData,g.mainData_TM.shopTowerData}
end function getLives(self)return g.mainData_TM.dotaData.normal_now_attack_num>0 and g.mainData_TM.dotaData.normal_now_attack_num or 0
end function getAddReward(self,data)local newRewardData={}newRewardData=data return newRewardData end
function getAddBackReward(self,rewardData)local newRewardData={}newRewardData=rewardData return newRewardData
end function normalAttack(self)g.network:sendMsg(self:normalAttackMethodName(),function(ret,args)if ret=="regroup"then
g.moduleManager.open(g.panelNameConst_TM.dotaRegroupTips)elseif ret=="current_notopen"then g.mainData_TM.dotaData._autoAtk=false
g.alertSuspend:showAlert(lang("zyl_dota_1"))else self:onNormalAttack(ret,args)end end,{self:getCurrentData().data.id})
end function onNormalAttack(self,ret,args)local copy=g.databaseManager_TM.copyReader:getCopyInfoById(self:getCurrentData().data.strongh_id)
FightProxy:clearData()local isJump=true FightProxy:setFightBaseData({bgPic=copy.pic,isHidePauseBtn=self:checkIsFirst(),isShowBarrage=false,isJump=isJump,isTimeMachineAtt=true,isJumpRound=true})
ret["isJump"]=isJump g.battleManager_TM:creatFight(g.fightConst.COPY_DOTA,ret)if args[1]>g.mainData_TM.dotaData.normal_max_attack_layer then
g.mainData_TM.dotaData.normal_max_attack_layer=args[1]end end
function normalAttackResult(self,callback,battleInfo,isWin)g.network:sendMsg(self:normalAttackResultMethodName(),function(ret,args)self:onNormalAttackResult(ret,args,callback)end,{self:getCurrentData().data.id,battleInfo,isWin})
end function getResetTimes(self)if g.databaseManager_TM.dotaConfigReader:getResetTimesLevel()<=g.mainData_TM.userdata.level then
local times=1 if times>DotaConst.RESET_MAX_TIMES then return DotaConst.RESET_MAX_TIMES end return times
else return 1 end end function resetDota(self,callback)g.network:sendMsg(self:resetDotaMethodName(),function(ret,args)
if ret=="regroup"then g.moduleManager.open(g.panelNameConst_TM.dotaRegroupTips)else self:onResetDota(ret,args,callback)
end end,{})end function sweep(self,callback)self._breakSweepCb=false g.network:sendMsg(self:sweepMethodName(),function(ret,args)
if ret=="regroup"then g.moduleManager.open(g.panelNameConst_TM.dotaRegroupTips)else self:onSweep(ret,args,callback)
end end,{})end function sendQuickSweep(self,callback)g.network:sendMsg(g.netConst_TM.CS_DOTA_QUICK_SWEEP,function(ret,args)
if ret=="regroup"then g.moduleManager.open(g.panelNameConst_TM.dotaRegroupTips)else self:onQuickSweep(ret,callback)
end end,{})end function getEliteDotaDataIndex(self)local data=self:getEliteDotaData()[self.index]local reward=data.dbItem.reward
if data.isPass==false then return reward,data.dbItem.first_reward end return reward end
function eliteDotaStatusUpdate(self)local data=self:getEliteDotaData()[self.index]local reward=data.dbItem.reward
g.rewardManager_TM:addRewardsByFixTb(reward,false)if data.isPass==false then g.rewardManager_TM:addRewardsByFixTb(data.dbItem.first_reward,false)
data:setPass()g.mainData_TM.dotaData:eliteDotaUp()local next_data=self:getEliteNextData()if next_data and not(next_data==-1)then
next_data:setCurrent()end end g.mainData_TM.dotaData:addEliteAttackNum()g.mainData_TM.dotaData:setEliteLayer(self.index)
end function eliteSweep(self)g.network:sendMsg(g.netConst_TM.CS_DOTA_SWEEP_ELITE,function(ret,args)self:onEliteSweep(ret,allNum,buyNum,cost)
end,{self.tmpData.eliteData.dbItem.id,1})end
function onEliteSweep(self)local tmpData=self.tmpData local noteData={}local data=self.tmpData.eliteData
local reward=data.dbItem.reward g.rewardManager_TM:addRewardsByFixTb(reward,false)g.mainData_TM.dotaData:addEliteAttackNum()
g.mainData_TM.dotaData:setEliteLayer(data.dbItem.id)noteData.id=tmpData.index noteData.type=1 noteData.reward=reward
sendNotification(g.noteConst_TM.DOTA_ELITE_SWEEP_STATE,noteData)sendNotification(g.noteConst_TM.DOTA_ELITE_ATTACK_TIMES_CHG)
tmpData.index=tmpData.index+1 if not tmpData.canEliteSweep then sendNotification(g.noteConst_TM.DOTA_ELITE_SWEEP_STATE,{type=3})
elseif tmpData.index>tmpData.allNum then sendNotification(g.noteConst_TM.DOTA_ELITE_SWEEP_STATE,{type=3})
else self:eliteSweep(self)end end
function onEliteAttack(self,ret,args)local elite local copy=g.databaseManager_TM.copyReader:getCopyInfoById(self:getEliteDotaData()[self.index].dbItem.strongh_id)
FightProxy:clearData()local isJump=self:getEliteDotaData()[self.index].dbItem.id<self:getEliteMaxLayer()
FightProxy:setFightBaseData({bgPic=copy.pic,isShowBarrage=false,isJump=isJump,isTimeMachineAtt=true})ret["isJump"]=isJump
g.battleManager_TM:creatFight(g.fightConst.COPY_DOTA_ELITE,ret)end
function onPurgatoryAttack(self,ret,args)if ret=="not_open"then g.alertSuspend:showAlert(lang("translate_2876"))
return end local purgatory=g.mainData_TM.dotaData.purgatoryData[self.index]local copy=g.databaseManager_TM.copyReader:getCopyInfoById(purgatory.dbItem.strongh_id)
FightProxy:clearData()local battleInfo=copy._fightInfo local isJump=purgatory.dbItem.id<self:getPurgatoryMaxLayer()
FightProxy:setFightBaseData({bgPic=copy.pic,isShowBarrage=false,isJump=isJump,fightCondition=battleInfo.judge,isTimeMachineAtt=true})
ret["isJump"]=isJump g.battleManager_TM:creatFight(g.fightConst.COPY_DOTA_PURGATORY,ret)end
function purgatoryAttackMethodName(self)return"tmPurgatory.attackPurgatory"end
function purgatoryAttackResultMethodName(self)return"tmPurgatory.passPurgatory"end
function purgatorySweep(self)g.network:sendMsg("tmPurgatory.sweepPurgatory",function(ret,args)self:onPurgatorySweep(ret)end,{self.tmpData.purgatoryData.dbItem.id,1})
end function getFormation(self,data)local serverId,pid=data["server_id"],data["pid"]g.network:sendMsg(g.netConst_TM.CS_TM_DOTA_GETFORMATION,
function(ret,args)self:onGetFormation(ret,args)end,{serverId,pid})end
function onGetFormation(self,ret,args,callback)local heroFormationInfo=HeroFormationInfo:new()
heroFormationInfo:init(ret)FormationProxy:ins().heroFormationInfo=heroFormationInfo g.moduleManager.open(g.sceneNameConst_TM.formationSceneOther,nil,true)
if(callback)then callback()end end
function getRankListData(self,rank_type,callback)if rank_type==1 then self:getRankUserData(callback)
elseif rank_type==2 then self:getRankResultData(callback)elseif rank_type==3 then end end
function getRewardListData(self,reward_type,callback)local listData=self:getRankRewradData(reward_type)if callback then callback(listData)end
end function getRankUserData(self,callback)local cb=function(ret)table.sort(ret,function(a,b)return a.rank<b.rank
end)if callback then callback(ret)end end self:sendRankUser(cb)end
function getRankResultData(self,callback)local cb=function(ret)local tb=ret table.sort(tb,function(a,b)if a.isRewardRec==true and b.isRewardRec==false then
return false elseif a.isRewardRec==false and b.isRewardRec==true then return true else return a.activityDay>b.activityDay
end end)for i,v in ipairs(tb)do local rewards=self:getResultReward(v.teamType,v.rank,v.isRewardRec)tb.reward=rewards
end if callback then callback(tb)end end self:sendResultUser(cb)end
function getRankRewradData(self,type)self.rewardData=self.rewardData or{}if self.rewardData[type]then return self.rewardData[type]end
local ids=g.databaseManager_TM.dotaRankReader:getAllIds()self.rewardData[type]={}for i,v in ipairs(ids)do
local db=g.databaseManager_TM.dotaRankReader:getRowById(v)if db.rank_type==type then table.insert(self.rewardData[type],db)
end end return self.rewardData[type]end
function getResultReward(self,stage,rank,isRewardRec)local rewardData=self:getRankRewradData(stage)local curStageReward={}
for i,v in ipairs(rewardData)do if#v.rank==1 then if rank==v.rank[1]then for j,k in ipairs(v.reward)do
local tb={}tb.isRewardRec=isRewardRec tb.reward=k table.insert(curStageReward,tb)end end else if rank>=v.rank[1]and rank<=v.rank[2]then
for j,k in ipairs(v.reward)do local tb={}tb.isRewardRec=isRewardRec tb.reward=k table.insert(curStageReward,tb)
end end end end return curStageReward end
function sendRankUser(self,cb)g.network:sendMsg(g.netConst_TM.CS_TIME_MACHINE_TOWER_GETLAYERRANK,
function(ret,args)if ret.err=="ok"then if cb then cb(ret)end elseif ret.err=="close"then elseif ret.err=="regroup"then
g.alertSuspend:showAlert(lang("translate_4286"))end end,{})end
function sendResultUser(self,cb)g.network:sendMsg(g.netConst_TM.CS_TIME_MACHINE_TOWER_GETHISTORYRANK,
function(ret,args)if ret.err=="ok"then g.mainData_TM.dotaData._rank_reward=false g.mainData_TM.dotaData.rankInfo=ret.rankInfo
if cb then cb(ret.rankInfo)end elseif ret.err=="close"then elseif ret.err=="regroup"then g.alertSuspend:showAlert(lang("translate_4286"))
end end,{})end function sendFreeReward(self,cb)g.network:sendMsg(g.netConst_TM.CS_TIME_MACHINE_TOWER_GETTDREWARD,
function(ret,args)if ret=="ok"then g.mainData_TM.dotaData.isRecDay=1 local get_reward=g.databaseManager_TM.dotaConfigReader:getRowById(1).freeGift_reward
g.rewardManager_TM:addRewardsByFixTb(get_reward,false)AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
g.rewardListInfoManager_TM:showInfo(get_reward)sendNotification(g.noteConst_TM.NOTE_TM_DOTA_REFRESHFREE)
if cb then cb()end elseif ret=="received"then g.alertSuspend:showAlert(lang("activity_binding_reward"))
end end,{})end function sendRankReward(self,activityDay,get_reward,cb)g.network:sendMsg(g.netConst_TM.CS_TIME_MACHINE_TOWER_RECRANKREWARD,
function(ret,args)if ret=="ok"then local reward={}g.mainData_TM.dotaData:recRankReward(activityDay)for k,v in pairs(get_reward)do
table.insert(reward,v.reward)end g.rewardManager_TM:addRewardsByFixTb(reward,false)AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
g.rewardListInfoManager_TM:showInfo(reward)sendNotification(g.noteConst_TM.NOTE_TM_DOTA_REFRESH_RANKREWARD)
if cb then cb()end end end,{activityDay})end
function sendRankInfo(self,cb)g.network:sendMsg(g.netConst_TM.CS_TM_DOTA_GETRANKINFO,
function(ret,args)if ret.err=="ok"then g.mainData_TM.dotaData:setRankData(ret)if cb then cb(ret)end
elseif ret.err=="close"then elseif ret.err=="no team"then elseif ret.err=="time out"then elseif ret.err=="regroup"then
end end)end function autoAttack(self,callback)if self:getLives()>0 then self:addRewards()self:dotaUp()
self:checkElite()self:checkPurgatory()sendNotification(g.shopConst.NOTE_SHOP_RED_POINT)local curData=g.mainData_TM.dotaData:getCurrentData()
if not curData or(curData.data and curData.data.id and curData.data.id>g.databaseManager_TM.currentConfigReader:getTowerOpenMaxId())then g.mainData_TM.dotaData._autoAtk=false return end
if curData:getType()==DotaConst.CELLTYPE_BOX then self:getBoxReward(function()curData.status=DotaConst.BOX_OPEN
curData.isCurrent=false self:openBox()local nextData=g.mainData_TM.dotaData:getCurrentData()if nextData then self:normalAttack()else g.mainData_TM.dotaData._autoAtk=false end end)else self:normalAttack()end else g.alertSuspend:showAlert(lang("translate_4344"))
g.mainData_TM.dotaData._autoAtk=false end end
function oneKeyPass(self,cb)g.network:sendMsg(g.netConst_TM.CS_DOTA_ONEKEY_PASS,function(ret)self:onOneKeyPass(ret,cb)end,{})
end function onOneKeyPass(self,ret)if ret=="regroup"then g.moduleManager.open(g.panelNameConst_TM.dotaRegroupTips)
return end local allReward=g.util:mergeRewards(ret.dota_reward)local dotaReward=g.util:mergeRewards(ret.dota_reward)
local boxReward=g.util:mergeRewards(ret.box_reward)for k,v in pairs(boxReward)do table.insert(allReward,v)
end allReward=g.util:mergeRewards(allReward)g.rewardManager_TM:addRewardsByFixTb(allReward,false)local sweepLayer=ret.layer-self:getNormalDota()
local _data={type=2,starNum=0,backCb=function()g.mainData_TM.dotaData:dotaUpToLayer(ret.layer)self:checkElite()
self:checkPurgatory()sendNotification(g.shopConst_TM.NOTE_SHOP_RED_POINT)end,motionEndCb=function()end,
resource=dotaReward,drop=boxReward,strongh_num=sweepLayer,}g.moduleManager.open(g.panelNameConst_TM.copyOneKeyPassPanel,_data)
end
end end,true)
_R("game/game_TM/modules_TM/dota/DotaRegroupTips",function(...) module(...,_SU"BasePanel",_PS)
function getName(a)return g.panelNameConst_TM.dotaRegroupTips end
_B(_M,"addNoter",2,"removeNoter",2,"ctor",1613,"dataReady",2357,"loadRes",2,"removeRes",2)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_dota_current_tips")
a:initWidgetVariables(a.panel)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initPanel()
end
_B(_M,"createTabEvent",2613,"createTabSound",1933,"initPanel",2,"dispose",1684) end)
_R("game/game_TM/modules_TM/dota/DotaScene",function()return function(...)
module(...,seeall("game.modules.dota.DotaScene"),package.seeall)_M=getfenv(1)DotaProxy=require("game.game_TM.modules_TM.dota.DotaProxy")
DotaStronghCell=require("game.game_TM.modules_TM.dota.components.DotaStronghCell")DotaBoxItemCell=require("game.game_TM.modules_TM.dota.components.DotaBoxItemCell")
DotaConst=require("game.game_TM.modules_TM.dota.DotaConst.DotaConst")ResourcesFreeCombineUI=require("game.game_TM.modules_TM.uiModule.ResourcesFreeCombineUI")
function ctor(self,options,args)super.ctor(self,options,args)end
function addNoter(self)regNotification(g.noteConst_TM.DOTA_BOX_OPEN,self.updateBoxInfo,self)
regNotification(g.noteConst_TM.DOTA_SWEEP_UPDATE,self.update,self)regNotification(g.noteConst_TM.DOTA_CHANGE_CHAPTER,self.chapterChange,self)
regNotification(g.shopConst.NOTE_SHOP_RED_POINT,self.updateRedPoint,self)regNotification(g.noteConst_TM.DOTA_ELITE_RED_POINT,self.checkEliteTimesPoint,self)
regNotification(g.noteConst_TM.NOTE_DOTA_PURGATORY_RED_POINT,self.checkPurgatoryTimesPoint,self)
regNotification(g.noteConst_TM.NOTE_DOTA_TIME_UPDATE_STATE,self.updateChangeTime,self)regNotification(g.noteConst_TM.NOTE_TM_DOTA_REFRESHFREE,self.updateRankRedPoint,self)
regNotification(g.noteConst_TM.NOTE_TM_DOTA_REFRESH_RANKREWARD,self.updateRankRedPoint,self)end
function removeNoter(self)if hasNotification(g.noteConst_TM.DOTA_BOX_OPEN,self)then removeNotification(g.noteConst_TM.DOTA_BOX_OPEN,self)
end if hasNotification(g.noteConst_TM.DOTA_SWEEP_UPDATE,self)then removeNotification(g.noteConst_TM.DOTA_SWEEP_UPDATE,self)
end if hasNotification(g.noteConst_TM.DOTA_CHANGE_CHAPTER,self)then removeNotification(g.noteConst_TM.DOTA_CHANGE_CHAPTER,self)
end if hasNotification(g.shopConst.NOTE_SHOP_RED_POINT,self)then removeNotification(g.shopConst.NOTE_SHOP_RED_POINT,self)
end if hasNotification(g.noteConst_TM.DOTA_ELITE_RED_POINT,self)then removeNotification(g.noteConst_TM.DOTA_ELITE_RED_POINT,self)
end if hasNotification(g.noteConst_TM.NOTE_DOTA_PURGATORY_RED_POINT,self)then removeNotification(g.noteConst_TM.NOTE_DOTA_PURGATORY_RED_POINT,self)
end if hasNotification(g.noteConst_TM.NOTE_DOTA_TIME_UPDATE_STATE,self)then removeNotification(g.noteConst_TM.NOTE_DOTA_TIME_UPDATE_STATE,self)
end if hasNotification(g.noteConst_TM.NOTE_TM_DOTA_REFRESHFREE,self)then removeNotification(g.noteConst_TM.NOTE_TM_DOTA_REFRESHFREE,self)
end if hasNotification(g.noteConst_TM.NOTE_TM_DOTA_REFRESH_RANKREWARD,self)then removeNotification(g.noteConst_TM.NOTE_TM_DOTA_REFRESH_RANKREWARD,self)
end end function dataReady(self)self:addNoter()self:setBind()self:loadEffect()self:_initLayout()self:update()
self:initResourcesUI()self:_addBgEffect()self:sceneReady()self:getRankInfo()self:setStarItems()self:updateRankRedPoint()
end function getRankInfo(self)self.proxy:sendRankInfo(function()self:updateRankRedPoint()end)end
function _initLayout(self)g.assetManager:addSpriteFrameByName("dota")self.panel=g.baseJsonUI:new("UI_timeMachine_dota_main")
self.lb_word1=self.panel:getUIByName("Label_word1")self.lb_word2=self.panel:getUIByName("Label_word2")
self.lb_resetPrice=self.panel:getUIByName("Label_resetPrice")self.lb_silver=self.panel:getUIByName("Label_silver")
self.lb_dotaCoin=self.panel:getUIByName("Label_xuanTie")self.lb_box=self.panel:getUIByName("Label_box")
self.lb_resetWord=self.panel:getUIByName("Label_resetWord")self.lb_resetTimes=self.panel:getUIByName("Label_resetTimes")
self.img_gold=self.panel:getUIByName("Image_gold")self.lb_hasDotaCoin=self.panel:getUIByName("Label_xuanTie2")
self.lb_resetLabel=self.panel:getUIByName("Label_resetLabel")self.lb_xuanTieName=self.panel:getUIByName("Label_xuanTieName")
self.bt_joss=self.panel:getUIByName("Button_joss")self.lb_attackNum=self.panel:getUIByName("Label_fight_num")
self.bt_reset=self.panel:getUIByName("Button_reset")self.bt_sweep=self.panel:getUIByName("Button_sweep")
self.bt_elite=self.panel:getUIByName("Button_elite")self.bt_purgatory=self.panel:getUIByName("Button_purgatory")
self.panel1=self.panel:getUIByName("Panel_1")self.panel2=self.panel:getUIByName("Panel_2")self.panel3=self.panel:getUIByName("Panel_3")
self.panel_reward=self.panel:getUIByName("Panel_reward")self.panel_reset=self.panel:getUIByName("Panel_reset")
self.bt_shop=self.panel:getUIByName("Button_shop")self.panel_bgEffect=self.panel:getUIByName("Panel_bgEffect")
self.bt_rank=self.panel:getUIByName("Button_rank")self._redRank=self.panel:getUIByName("Image_rank_red")
self:addWidget(self.panel)self.bt_reset:enableTitleStroke(ccc3(0x9a,0x32,0x1e),1,true)self.bt_sweep:enableTitleStroke(ccc3(0x9a,0x32,0x1e),1,true)
g.util.addLabelStroke(self.lb_resetWord,ccc3(0,0,0))g.util.addLabelStroke(self.lb_resetTimes,ccc3(0,0,0))
g.util.addLabelStroke(self.lb_resetLabel,ccc3(0,0,0))g.util.addLabelStroke(self.lb_resetPrice,ccc3(0,0,0))
self.panel:addEvent(self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())self.lb_xuanTieName:setText(lang("dota_source_tower_coin"))
self:checkRewardPoint()self:checkEliteTimesPoint()self:checkPurgatoryTimesPoint()self._isTmTower=true self:_initAutoTowerBtn()end
function _autoTowerKey(self)return"_autoTmTowerEnabled"end
function createTabEvent(self)local tab={}tab["Button_back"]=function()g._autoTmTowerEnabled=false g.moduleManager.backScene()end tab["Button_reset"]=function()self:reset()end
tab["Button_sweep"]=function()self:sweeping()end tab["Button_add"]=function()self:addAttackTimes()end tab["Button_joss"]=function()g.linkTargetManager:linkById(138)end
tab["Button_purgatory"]=function()self:purgatory()end tab["Button_elite"]=function()self:elite()end tab["Button_formation"]=function()g.moduleManager.open(g.panelNameConst_TM.formationPanel)end
tab["Button_shop"]=function()g.shopManager_TM:openShopById(g.shopConst.SHOP_TYPE_TOWER)end tab["Button_rank"]=function()
if g.mainData_TM.dotaData._isRegroup then g.alertSuspend:showAlert(lang("translate_4303"))else g.moduleManager.open(g.panelNameConst_TM.dotaRankPanel)
end end tab["Button_help"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,135)end
return tab end function createTabSound(self)local tab={}tab["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
tab["Button_sweep"]=g.soundConst.SOUND_TX_UI_FUBEN tab["Button_reset"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Button_joss"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_purgatory"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Button_shop"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG tab["Button_elite"]=g.soundConst.SOUND_JIAOFEI
tab["Button_rank"]=g.soundConst.SOUND_UI_PAIHANGBANG tab["Button_formation"]=g.soundConst.SOUND_TX_UI_BUZHEN
tab["Button_add"]=g.soundConst.SOUND_CHAT_SEND_BTN tab["Button_help"]=g.soundConst.SOUND_CHAT_SEND_BTN
return tab end function initResourcesUI(self)self._resourcesUI=ResourcesFreeCombineUI:new()self:addChild(self._resourcesUI)
self._resourcesUI:regInfo({g.priceTypeConst.EXECUTION,g.priceTypeConst.COPPER})end
function chapterChange(self)local name="chuchangyunTX"local armature=CCArmature:create(name)armature.name=name
armature:setPosition(ccp(568,320))self:addChild(armature)local callback=function()self.proxy.isAction=false
self:update()self._autoTowerInFlight=false self:_scheduleAutoTower(0.45)end self:_clearStrongh()g.util:armatureNamesPlayBackCall(armature,{{"chuchangyunTX_he",1000008},{"chuchangyunTX_kai",1000007}},callback)
end function updateResetTimes(self)if tolua.isnull(self.panel)then return end self.panel_reset:setVisible(true)
self.lb_resetPrice:setText("")self.lb_resetTimes:setText(self.proxy:getCanResetTimes())if self.proxy:getCanResetTimes()>0 then
if self.proxy:getResetGold()==0 then self.panel_reset:setVisible(false)self.bt_reset:setTitleText(lang("dota_free_reset"))
else self.bt_reset:setTitleText("")self.lb_resetLabel:setText(lang("dota_reset"))end else self.panel_reset:setVisible(false)
self.bt_reset:setTitleText(lang("dota_no_reset"))end end
function addAttackTimes(self)local canBuyTimes=self.proxy:getNormalCanBuyTimes()if canBuyTimes>0 then
local spendGold=self.proxy:getNormalCurrentBuyPrice()local callback=function()self.proxy:buyNormalDotaTimes(function()self:setAttackTimes()end)
end local data={cancelCb=nil,sureCb=callback,tip1=string.format(lang("dota_buy_attack_tip1"),spendGold),
tip2=string.format(lang("dota_buy_attack_tip2"),canBuyTimes),spendNum=spendGold,title=lang("dota_tip"),
cancelBtnText=lang("dota_cancel"),sureBtnText=lang("dota_confirm")}g.moduleManager.open(g.panelNameConst.spendGoldPanel,data)
else local cb=function()g.moduleManager.open(g.panelNameConst.vipPanel)end local tb={cancelCb=nil,sureCb=cb,
tip1=lang("dota_buy_attack_tip4"),tip2=string.format(lang("dota_buy_vip")),cancelBtnText=lang("dota_buy_vip_think"),
sureBtnText=lang("dota_buy_vip_recharge")}g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,tb)end
end function reset(self)local canResetTimes=self.proxy:getCanResetTimes()if canResetTimes>0 then if self.proxy:checkReset()then g.alertSuspend:showAlert(lang("dota_no_reset_tip"))return end
if not self.proxy:checkBoxIsOpen()then g.alertSuspend:showAlert(lang("dota_has_box_tip"))return else self:resetTip()
end else g.alertSuspend:showAlert(lang(lang("dota_no_reset")))end end
function sweeping(self)local canResetTimes=self.proxy:getLives()if canResetTimes<=0 then g.alertSuspend:showAlert(lang("dota_attack_times_no_enough"))
return end local level=g.mainData_TM.userdata.level local vip=g.mainData_TM.userdata.vip local openLevel=g.databaseManager_TM.dotaConfigReader:getSweepOpenLevel()
local quick_sweep=g.databaseManager_TM.dotaConfigReader:getQuickSweepOpenLevel()if level>=openLevel then
local normal_dota_max=self.proxy:getNormalDotaMax()local normal_dota=self.proxy:getNormalDota()if normal_dota_max<1 then
g.alertSuspend:showAlert(lang("dota_no_sweep_layer"))elseif normal_dota==normal_dota_max then g.alertSuspend:showAlert(lang("dota_no_sweep"))
else local callback=function()g.moduleManager.open(g.panelNameConst_TM.dotaSweepPanel)end local confirmCbFun=function()
if level>=quick_sweep then g.moduleManager.open(g.panelNameConst_TM.dotaQuickSweepPanel)else g.moduleManager.open(g.panelNameConst_TM.dotaSweepPanel)
end end local text=string.format(lang("dota_sweep_tip"),normal_dota_max)g.alertManager:showRichTextAlert(text,confirmCbFun)
end end end function backScene(self)self:_setLives()self:update_coin()super.backScene(self)self._autoTowerInFlight=false self:_refreshAutoTowerBtn()self:_scheduleAutoTower(0.45)end
function dispose(self)self:_clearScheduler()sendNotification(g.menuConst_TM.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.CAMPAIGN_TOWER})
super.dispose(self)end function _clearScheduler(self)if self._schedulerId and self._schedulerId~=-1 then g.timerManager:removeTimer(self._schedulerId)end
self._schedulerId=nil end function setStarItems(self,items)self:_clearScheduler()self._schedulerId=g.timerManager:addTimer(1,function(...)
self:updateTimeNum()end)end function updateChangeTime(self,note)self:setAttackTimes()end
function updateTimeNum(self)if g.mainData_TM.dotaData.normal_now_attack_num~=0 then return end local curTime=g.timeManager:getServerTime()
local normalTime=g.mainData_TM.dotaData.normal_now_attack_recover_time local nextTime=normalTime+g.mainData_TM.dotaData._normaleCDTime-curTime
self.lb_attackNum:setText(g.timeUtil:getTimeString(nextTime))end
function updateRankRedPoint(self)local isShow=false if g.mainData_TM.dotaData._isRegroup then isShow=false
else isShow=g.mainData_TM.dotaData:checkRankRedPoint()if not isShow then isShow=g.mainData_TM.dotaData:checkDayRedPoint()
end end self._redRank:setVisible(isShow)end
end end,true)
_R("game/game_TM/modules_TM/dota/box/DotaBoxRewardPanel",function(...) module(...,_SM"dota.box.DotaBoxRewardPanel",_PS)
DotaProxy=_RT"dota.DotaProxy"
DotaConst=_RT"dota.DotaConst.DotaConst"
DotaBoxRewardCell=_RT"dota.box.DotaBoxRewardCell"
function _init(a,b)
if a.proxy:getIsOpen()==DotaConst.BOX_UNOPEN then
local c=a.proxy:getOpenBoxNum()
local d=g.databaseManager.vipReader:getDotaBoxOpenTimes(0)
local e=a.proxy:getOpenBoxPrice(c)
if b==nil then
if c>0 then
b=a.proxy:getBoxDropItemsByIndex(c)
else
b={}
end
end
a.lb_left:setText(string.format(lang("translate_198"),d-c))
a.lb_gold:setText(e)
a.bt_open:setVisible(true)
a.bt_back:setVisible(true)
a.img_gold:setVisible(true)
a.lb_gold:setVisible(true)
a.img_box:setVisible(false)
a.listview:setVisible(true)
a:setListViewPos(b)
a._listViewAdapter:resetData(b)
if c==0 then
a.img_box:setVisible(true)
a.bt_back:setVisible(false)
a.img_gold:setVisible(false)
a.lb_gold:setVisible(false)
a.bt_open:setPositionX(a.openPosX-110)
a.listview:setVisible(false)
elseif c==d then
a.bt_open:setVisible(false)
a.img_gold:setVisible(false)
a.lb_gold:setVisible(false)
a.bt_back:setPositionX(a.backPosX+120)
else
a.bt_open:setPositionX(a.openPosX)
a.bt_back:setPositionX(a.backPosX)
end
else
Logger.showFatal("此宝箱已经开完了！！！")
end
end end)
_R("game/game_TM/modules_TM/dota/components/DotaStronghCell",function(...) module(...,_SU"BaseUI",_PS)DotaConst=_RT"dota.DotaConst.DotaConst"DotaProxy=_RT"dota.DotaProxy"DotaDialog=_RT"dota.components.DotaDialog"
_B(_M,"createInstance",239,"ctor",3287)
function _initLayout(a)a.panel=g.baseJsonUI:new"UI_timeMachine_dota_item"a.img_monster=a.panel:getUIByName"Image_monster"a.img_dead=a.panel:getUIByName"Image_dead"a.img_name=a.panel:getUIByName"Image_name"a.lb_name=a.panel:getUIByName"Label_name"a.lb_num=a.panel:getUIByName"Label_num"a.lb_combat_num=a.panel:getUIByName"Label_combat_num"g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))g.util.addLabelStroke(a.lb_num,ccc3(0,0,0))a:addChild(a.panel)a:setSize(a.panel:getSize())a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end
_B(_M,"createTabEvent",2450,"createTabSound",1825)
function setCellInfo(a,b,c)a._cellData=b a.img_dead:setVisible(true)a.img_monster:setVisible(true)local d=g.databaseManager.pictureOffsetReader:getPictureInfoById(b.data.pic_path)a.img_monster:loadTexture(d.url)local e=a.img_monster:getContentSize()a.img_monster:setTextureRect(CCRect(d.x,0,e.width-d.x,e.height-d.y))a.img_monster:setScaleX(d.scaleX)a.img_monster:setScaleY(d.scaleY)a.img_monster:setFlipX(d.flip==2)local f=ccp(d.anchorOffset[1]/e.width,d.anchorOffset[2]/e.height)a.img_monster:setAnchorPoint(f)g.uiEffectUtil:playBreathing(a.img_monster,1.5,1.03)g.util:shader(a.img_monster,0,false)a.img_monster:setTouchEnabled(true)a.lb_name:setText(b.data.name)a.lb_num:setText(string.format(lang"dota_strongh_cell",b.data.id))local h=g.databaseManager_TM.copyReader:getCopyInfoById(a._cellData.data.strongh_id)a.lb_combat_num:setText(h.combat)if b.status==DotaConst.NORMAL_PASS then a.img_monster:setVisible(false)a:setPosition(c)elseif b.status==DotaConst.NORMAL_CURRENT then a.img_dead:setVisible(false)a:action(c,true)elseif b.status==DotaConst.NORMAL_UNOPEN then a.img_dead:setVisible(false)g.util:shader(a.img_monster,1,true)a.img_monster:setTouchEnabled(false)a:action(c)end end
_B(_M,"_removeEffect",3197,"action",8126) _BT(_M,"_addEffect",7208)
function selected(a)if a._cellData.data.id>g.databaseManager_TM.currentConfigReader:getTowerOpenMaxId()then g.alertSuspend:showAlert(lang"zyl_dota_1")return end if a.proxy:getLives()>0 then if a._guideCb then local b=a._guideCb a._guideCb=nil b()end local function c()a.proxy:normalAttack()end local d=g.databaseManager_TM.copyReader:getCopyInfoById(a._cellData.data.strongh_id)if a:checkOneKeyPass()then local function e()a.proxy:oneKeyPass()end local f={cancelCb=c,sureCb=e,tip1=lang"translate_4431",tip2=lang"translate_4428",spendNum=0,title=lang"friend_20",cancelBtnText=lang"ui_474",sureBtnText=lang"translate_4429"}g.moduleManager.open(g.panelNameConst_TM.spendGoldPanel,f)else if d.dialogPrefight and a.proxy:checkPlayDialog()then c()else c()end end else g.alertSuspend:showAlert(lang"dota_strongh_cell_no_attack_times")end end
_B(_M,"addSwordArmature",4074,"createSwordArmature",4767)
_BT(_M,"_showDotaDialog",6707)
_B(_M,"_clearCopyDialog",3187,"dispose",2520)
function checkOneKeyPass(a)local b=g.databaseManager_TM.copyReader:getCopyInfoById(a._cellData.data.strongh_id)local c=b.combat or 0 local d=g.mainData_TM.heroFormationData:getFc()local e=g.databaseManager_TM.currentConfigReader:getOneKeyPassPer(2)/10000 if d>c*(1+e)then return true end return false end end)
_R("game/game_TM/modules_TM/dota/dotaElite/DotaElitePanel",function(...) module(...,_SM"dota.dotaElite.DotaElitePanel",_PS)
_M=getfenv(1)
DotaProxy=_RT"dota.DotaProxy"
DotaEliteHeroCell=_RT"dota.dotaElite.DotaEliteHeroCell"
DotaEliteRewardCell=_RT"dota.dotaElite.DotaEliteRewardCell"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function addNoter(a)
if not hasNotification(g.noteConst_TM.DOTA_ELITE_SELECTED,a)then
regNotification(g.noteConst_TM.DOTA_ELITE_SELECTED,a.onSelected,a)
end
if not hasNotification(g.noteConst_TM.DOTA_ELITE_ATTACK_TIMES_CHG,a)then
regNotification(g.noteConst_TM.DOTA_ELITE_ATTACK_TIMES_CHG,a.setAttackTimes,a)
end
if not hasNotification(g.noteConst_TM.NOTE_DOTA_TIME_UPDATE_STATE,a)then
regNotification(g.noteConst_TM.NOTE_DOTA_TIME_UPDATE_STATE,a.setAttackTimes,a)
end
end
function removeNoter(a)
if hasNotification(g.noteConst_TM.DOTA_ELITE_SELECTED,a)then
removeNotification(g.noteConst_TM.DOTA_ELITE_SELECTED,a)
end
if hasNotification(g.noteConst_TM.DOTA_ELITE_ATTACK_TIMES_CHG,a)then
removeNotification(g.noteConst_TM.DOTA_ELITE_ATTACK_TIMES_CHG,a)
end
if hasNotification(g.noteConst_TM.NOTE_DOTA_TIME_UPDATE_STATE,a)then
removeNotification(g.noteConst_TM.NOTE_DOTA_TIME_UPDATE_STATE,a)
end
end
function _initLayout(a)super._initLayout(a)a.bt_addition:setVisible(false)end
function initTimer(a)
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.lb_times,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
local b=g.mainData_TM.dotaData.elite_now_attack_recover_time+g.mainData_TM.dotaData._eliteCD
a._timeLblAdapter:setLessTime(b-g.timeManager:getServerTime())
end
function _lessTimerChangeFunc(a,b)
if g.mainData_TM.dotaData.elite_now_attack_num==0 then
return string.format("%s",g.timeUtil:getTimeString(b))
else
return string.format("%s",a.proxy:getEliteAttackTimes())
end
end
_B(_M,"_lessTimerComplete",2120)
function setFirstReward(a,b)
if tolua.isnull(a.panel)then
return
end
local c=b.dbItem.first_reward
local d=c[1][1]
local e=c[1][3]
a.img_gold:loadTexture(g.priceIconFactory_TM:getPriceIconPath(d))
if a.imageAct then
a.imageAct:removeFromParentAndCleanup(true)
a.imageAct=nil
end
a.lb_gold:setText(e)
if b.isPass then
a.lb_receive:setVisible(true)
else
a.lb_receive:setVisible(false)
end
a:battleButtonStatus(b)
end
function setAttackTimes(a)
if a.proxy:getEliteAttackTimes()==0 then
a:_lessTimerComplete()
a:initTimer()
else
a.lb_times:setText(a.proxy:getEliteAttackTimes())
end
end
function buyTimes(a)
local b=a.proxy:getCanBuyTimes()
if b>0 then
g.moduleManager.open(g.panelNameConst_TM.dotaEliteQuickBuyPanel,b)
else
local c=function()g.moduleManager.open(g.panelNameConst.vipPanel)end
local d={
cancelCb=nil,
sureCb=c,
tip1=lang("dota_buy_attack_tip4"),
tip2=string.format(lang("dota_buy_vip")),
cancelBtnText=lang("dota_buy_vip_think"),
sureBtnText=lang("dota_buy_vip_recharge")
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,d)
end
end
function dispose(a)
super.dispose(a)
a:removeNoter()
a:removeHeroSound()
a.dotaEliteData=nil
a.panel=nil
a._listViewHeroAdapter:dispose()
a._listViewRewardAdapter:dispose()
a.proxy=nil
if a.heroArmature then
a.heroArmature:dispose()
a.heroArmature:removeFromParentAndCleanup(true)
a.heroArmature=nil
end
a:_lessTimerComplete()
sendNotification(g.noteConst_TM.DOTA_ELITE_RED_POINT)
end end)
_R("game/game_TM/modules_TM/dota/dotaElite/DotaEliteQuickBuyPanel",function(...) module(...,_SU"BasePanel",_PS)
DotaData=g.mainData_TM.dotaData
DotaProxy=_RT("dota.DotaProxy"):ins()
PageNavigator=_RU"PageNavigatorUI"
_B(_M,"ctor",3263,"init",4329,"initPanel",8159,"initPanelData",2467)
_BT(_M,"setBuyNum",6682)
function createTabEvent(a)
local b={}
b["Button_buy"]=
function()
if a.tmpData.cost>g.mainData_TM.userdata.gold then
local b={
cancelCb=nil,
sureCb=function()g.moduleManager.open(g.panelNameConst.vipPanel)end,
tip1=lang("world_team_23"),
tip2=lang("translate_930"),
cancelBtnText=lang("ui_560"),
sureBtnText=lang("ui_1880")
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,b)
else
DotaProxy:buyDotaTimes(a.tmpData.addNum,a.tmpData.cost)
end
end
b["Button_cancel"]=
function()
a:close()
end
b["Button_add10"]=
function()
a:addTen()
end
b["Button_reduce10"]=
function()
a:reduceTen()
end
return b
end
_B(_M,"createTabSound",5112,"addTen",3436,"reduceTen",3437)
_BT(_M,"getName",393)
_B(_M,"clear",221) end)
_R("game/game_TM/modules_TM/dota/dotaElite/DotaEliteRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",223,"setData",2506)
function createIcon(a,b)
if a.icon==nil then
a.icon=g.priceIconFactory_TM:createIconByTable(b,g.priceTypeConst.TYPE_3,true)
a:addChild(a.icon)
a:setSize(a.icon:getSize())
if a.imageAct then
a.imageAct:removeFromParentAndCleanup(true)
a.imageAct=nil
end
else
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
a:createIcon(b)
end
end
_B(_M,"dispose",224) end)
_R("game/game_TM/modules_TM/dota/dotaElite/DotaEliteSweepChooseNumPanel",function(...) module(...,_SU"baseSweep.BaseSweepChooseNumPanel",_PS)
PageNavigator=_RU"PageNavigatorUI"
DotaProxy=_RT("dota.DotaProxy"):ins()
_BT(_M,"initData",4294)
_B(_M,"addNoter",2,"removeNoter",2,"getJsonName",27,"initExtendUI",7474,"initPanelData",3485,"setChooseNum",6867,"createTabEvent",3089,"createTabSound",2589,"checkHandler",2075)
function confirmHandler(a)
if a.tmpData.cost>g.mainData_TM.userdata.gold then
local b={
cancelCb=nil,
sureCb=function()g.moduleManager.open(g.panelNameConst.vipPanel)end,
tip1=lang("world_team_23"),
tip2=lang("translate_930"),
cancelBtnText=lang("ui_560"),
sureBtnText=lang("ui_1880")
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,b)
else
local c=0
if a.allNum>a.restNum then
c=a.allNum-a.restNum
end
if not a.isIgnoreGold and c>0 then
local d=
function()
DotaProxy:buyAndSweepElite(a.initData,a.allNum,c,a.tmpData.cost)
end
local e={sureCb=d,tip1=string.format(lang("translate_1193"),a.tmpData.cost),spendNum=a.tmpData.cost}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,e)
else
DotaProxy:buyAndSweepElite(a.initData,a.allNum,c,a.tmpData.cost)
end
end
end
_BT(_M,"getName",394,"clear",3045) end)
_R("game/game_TM/modules_TM/dota/dotaElite/DotaEliteSweepPanel",function(...) module(...,_SU"baseSweep.BaseSweepPanel",_PS)DotaProxy=_RT("dota.DotaProxy"):ins()
_B(_M,"initData",3028)
function initConst(a)local b={}b.LISTVIEW_LEN=150 b.LISTVIEW_GAP=3 b.BaseSweepItem=require"game.game_TM.modules_TM.dota.dotaElite.DotaEliteSweepItem"b.BaseSweepTotleItem=require"game.game_TM.modules_TM.dota.dotaElite.DotaEliteSweepItem"a.const=b end
_BT(_M,"addNoter",1437,"removeNoter",843)
_B(_M,"initExtendUI",2,"getJsonName",26,"onSweepStateChg",7559,"clear",4054)
_BT(_M,"getName",395) end)
_R("game/game_TM/modules_TM/dota/dotaRank/DotaRankPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HeadIcon=_RU"headIcon.headIcon"
dotaProxy=_RT"dota.DotaProxy"
RankAccountCell=_RT"dota.dotaRank.RankAccountCell"
RankUserCell=_RT"dota.dotaRank.RankUserCell"
RankRewardCell=_RT"dota.dotaRank.RankRewardCell"
function getName(a)return g.panelNameConst_TM.dotaRankPanel end
function addNoter(a)
regNotification(g.noteConst_TM.NOTE_TM_DOTA_REFRESHFREE,a.refreshRedPoint,a)
regNotification(g.noteConst_TM.NOTE_TM_DOTA_REFRESH_RANKREWARD,a.refreshRankReward,a)
regNotification(g.noteConst_TM.DOTA_STATE_REFRESH,a.refreshCurBtn,a)
end
function removeNoter(a)
if hasNotification(g.noteConst_TM.NOTE_TM_DOTA_REFRESHFREE,a)then
removeNotification(g.noteConst_TM.NOTE_TM_DOTA_REFRESHFREE,a)
end
if hasNotification(g.noteConst_TM.NOTE_TM_DOTA_REFRESH_RANKREWARD,a)then
removeNotification(g.noteConst_TM.NOTE_TM_DOTA_REFRESH_RANKREWARD,a)
end
if hasNotification(g.noteConst_TM.DOTA_STATE_REFRESH,a)then
removeNotification(g.noteConst_TM.DOTA_STATE_REFRESH,a)
end
end
function ctor(a,b,c)
super.ctor(a)
a.proxy=dotaProxy:ins()
a:dataReady()
end
_B(_M,"dataReady",2358,"loadRes",2,"removeRes",2)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_dota_function_total")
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
a:showTabRankView(c)
end
table.insert(a.tabButtons,d.btn)
g.util.addLabelStrokeHex(d.label,"5c3320")
d.panel:setVisible(false)
end
a.tabButtons:setAllDefaultSound()
a.tabButtons:setBtnList(a.buttonList)
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.tabBtns[a.tabEnum.OP_RANK_USER].btn)
a:showTabRankView(a.tabEnum.OP_RANK_USER)
end
function initUserView(a)
a:initFightForce()
a._listViewUserAdapter=ListViewWithBaseCellAdapter:new()
a._listViewUserAdapter:regUI(a.tabBtns[a.tabEnum.OP_RANK_USER].listView,nil,86,8,1)
a._listViewUserAdapter:regCellCreater(a.cellUserFunc,a)
a.tabBtns[a.tabEnum.OP_RANK_USER].listObj=a._listViewUserAdapter
end
function initFightForce(a)
a.zhandouliNumber=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.zhandouliNumber:setPosition(ccp(1,0))
a.Panel_ZDL:addChild(a.zhandouliNumber)
a.zhandouliNumber:setScale(0.8)
end
function _fcChange(a,b)a.zhandouliNumber:setText(b)end
function refreshUserView(a,b,c)
local d={
[1]="chuji",
[2]="zhongji",
[3]="gaoji",
}
local e=string.format("public_tm_%s.png",d[c or 1])
a.Image_groupName:loadTexture(g.resPathConst.PublicSourceIcon..e)
a.Label_player_name:setText(b.uname)
a.Label_name:setText(b.guild_name)
a.Label_score:setText(b.layer or 0)
a:_fcChange(b.fight_force)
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
end
_B(_M,"setHeadImage",6870,"_removeHeadImage",2243)
function initAccountView(a)
a._listViewResultAdapter=ListViewWithBaseCellAdapter:new()
a._listViewResultAdapter:regUI(a.tabBtns[a.tabEnum.OP_RANK_RESULT].listView,nil,98,8,1)
a._listViewResultAdapter:regCellCreater(a.cellAccountFunc,a)
a.tabBtns[a.tabEnum.OP_RANK_RESULT].listObj=a._listViewResultAdapter
end
function initRewardView(a)
a._listViewRewardAdapter=ListViewWithBaseCellAdapter:new()
a._listViewRewardAdapter:regUI(a.tabBtns[a.tabEnum.OP_RANK_REWARD].listView,nil,90,0,1)
a._listViewRewardAdapter:regCellCreater(a.cellRewardFunc,a)
a.tabBtns[a.tabEnum.OP_RANK_REWARD].listObj=a._listViewRewardAdapter
a:initRewardTab()
end
_B(_M,"initRewardTab",7630,"cellUserFunc",1795,"cellAccountFunc",1793,"cellRewardFunc",1794)
function showTabRankView(a,b)
if not a.tabBtns[b]then
return
end
a._curType=b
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
a:refreshUserView(d.self,d.teamType)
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
a.Image_red:setVisible(g.mainData_TM.dotaData:checkRankRedPoint())
a.Image_giftRed:setVisible(g.mainData_TM.dotaData:checkDayRedPoint())
end
_B(_M,"refreshRankReward",1562)
function refreshCurBtn(a)
local b=a.tabBtns[a._curType]
if a._curType==a.tabEnum.OP_RANK_REWARD then
a:showTabReward(a.curRewardType)
b.panel:setVisible(true)
else
local c=function(c)
if a._curType==a.tabEnum.OP_RANK_USER then
a:refreshUserView(c.self,c.teamType)
b.listObj:resetData(c.rank)
elseif a._curType==a.tabEnum.OP_RANK_RESULT then
b.listObj:resetData(c)
end
b.panel:setVisible(true)
end
a.proxy:getRankListData(a._curType,c)
end
end
_B(_M,"dispose",6568) end)
_R("game/game_TM/modules_TM/dota/dotaRank/MateriaCell",function(...) module(...,_SU"BaseListViewCell",_PS)
DotaProxy=_RT"dota.DotaProxy"
_B(_M,"ctor",1757)
function _initProxy(a)a.proxy=DotaProxy:ins()end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_dota_result_cell")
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
a.effectSprite:setScale(0.7)
a.effectSprite:setAnchorPoint(ccp(0.5,0.5))
a.itemIcon=g.priceIconFactory_TM:createIconByTable(a._data,g.priceTypeConst.TYPE_3,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.itemIcon:setScale(0.7)
a.itemIcon:setAnchorPoint(ccp(0,0))
a.Image_item:addChild(a.itemIcon)
a.Image_mask:setVisible(a.isRewardRec)
a.itemIcon:addNode(a.effectSprite)
a.effectSprite:setPosition(ccp(a.itemIcon:getSize().width/2,a.itemIcon:getSize().height/2))
a.effectSprite:setVisible(not a.isRewardRec)
end
_B(_M,"onTouchSlot",2,"dispose",4976) end)
_R("game/game_TM/modules_TM/dota/dotaRank/RankAccountCell",function(...) module(...,_SU"BaseListViewCell",_PS)
DotaProxy=_RT"dota.DotaProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
MateriaCell=_RT"dota.dotaRank.MateriaCell"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",2417,"getProxy",238)
function createEventTable(a)
local b={}
b["Panel_touch"]=function()
local b=a.proxy:getResultReward(a.data.teamType,a.data.rank,a.data.isRewardRec)
if g.mainData_TM.dotaData:getRankState(a.data.activityDay)then
return
end
a.proxy:sendRankReward(a.data.activityDay,b,function()
a:recRewardFunc()
end)
end
return b
end
_B(_M,"createTabSound",2006)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_dota_result")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",1238)
function initCell(a)
a.Label_levelNum:setText(a.data.layer)
a.Label_rank:setText(string.format(lang("translate_1264"),a.data.rank))
a.Label_date:setText(g.timeUtil:getSendTimeOnlyDay(a.data.activityDay))
a:initUserView()
end
function initUserView(a)
a._listViewUserAdapter=ListViewWithBaseCellAdapter:new()
a._listViewUserAdapter:regUI(a.ListView_rewardShow,nil,55,0,1)
a._listViewUserAdapter:regCellCreater(cellCreaterFunc,a)
local b=a.proxy:getResultReward(a.data.teamType,a.data.rank,a.data.isRewardRec)
a._listViewUserAdapter:resetData(b)
end
_B(_M,"cellCreaterFunc",1791)
function recRewardFunc(a)
a.Panel_touch:setVisible(false)
local b=a.proxy:getResultReward(a.data.teamType,a.data.rank,true)
a._listViewUserAdapter:resetData(b)
end
_B(_M,"updateCell",2)
function dispose(a)
if a._listViewUserAdapter then
a._listViewUserAdapter:dispose()
a._listViewUserAdapter=nil
end
super.dispose(a)
end end)
_R("game/game_TM/modules_TM/dota/dotaRank/RankRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
DotaProxy=_RT"dota.DotaProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
MateriaCell=_RT"dota.dotaRank.MateriaCell"
RewardCell=_RT"dota.dotaRank.RewardCell"
_B(_M,"ctor",2417,"getProxy",238,"createEventTable",533,"createTabSound",533,"initLayout",5353,"setData",1238)
function initCell(a)
a.Image_Rank1:setVisible(a.data.rank[1]==1)
a.Image_Rank2:setVisible(a.data.rank[1]==2)
a.Image_Rank3:setVisible(a.data.rank[1]==3)
a.Label_RankOther:setVisible(a.data.rank[1]>3)
if#a.data.rank==1 then
a.Label_RankOther:setText(string.format(lang("translate_2113"),a.data.rank[1]))
else
a.Label_RankOther:setText(string.format(lang("translate_4110"),a.data.rank[1],a.data.rank[2]))
end
a:initUserView()
end
function initUserView(a)
a._listViewUserAdapter=ListViewWithBaseCellAdapter:new()
a._listViewUserAdapter:regUI(a.ListView_reward,nil,85,0,1)
a._listViewUserAdapter:regCellCreater(a.cellCreater,a)
a._listViewUserAdapter:resetData(a.data.reward)
end
_B(_M,"cellCreater",4099,"updateCell",2,"dispose",224) end)
_R("game/game_TM/modules_TM/dota/dotaRank/RankUserCell",function(...) module(...,_SU"BaseListViewCell",_PS)
DotaProxy=_RT"dota.DotaProxy"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",2417,"getProxy",238)
_BT(_M,"createEventTable",6209)
_B(_M,"createTabSound",1999)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_dota_groupRank")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initFightForce()
end
_B(_M,"setData",1238)
function initCell(a)
a.Image_Rank1:setVisible(a.data.rank==1)
a.Image_Rank2:setVisible(a.data.rank==2)
a.Image_Rank3:setVisible(a.data.rank==3)
a.Label_RankOther:setVisible(a.data.rank>3)
a.Label_RankOther:setText(string.format(lang("translate_1264"),a.data.rank))
a.Label_player_name:setText(string.format("%s.s%s",a.data.uname,a.data.server_id%10000))
a.Label_clanName:setText(a.data.guild_name)
local b=ccc3(g.qualityColourConst.getColourByQualityId(a.data.quality))
a.Label_player_name:setColor(b)
a.Label_levelNum:setText(a.data.layer)
a:setHeadImage()
a:_fcChange()
end
function initFightForce(a)
a.zhandouliNumber=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.zhandouliNumber:setPosition(ccp(1,0))
a.Panel_combatNum:addChild(a.zhandouliNumber)
a.zhandouliNumber:setScale(0.8)
end
_B(_M,"_fcChange",2710,"setHeadImage",7045,"_removeHeadImage",2243,"updateCell",2,"dispose",970) end)
_R("game/game_TM/modules_TM/dota/dotaRank/RewardCell",function(...) module(...,_SM"activity.actVip.ActivityVipItem",_PS)
_B(_M,"ctor",223)
_BT(_M,"createIcon",6930) end)
_R("game/game_TM/modules_TM/dota/dotaSweep/DotaQuickSweepPanel",function(...) module(...,_SM"dota.dotaSweep.DotaQuickSweepPanel",_PS)
DotaProxy=_RT"dota.DotaProxy"
GainItemCell=_RT"uiModule.GainItemCell"
DotaConst=_RT"dota.DotaConst.DotaConst"
function updateList(a)
a._items=a._reward["items"]or{}
local b=#a._items
if b>0 and b<4 then
local c=a._list_view:getPositionX()+(a._list_view:getSize().width-130*b-30*(b-1))/2
a._list_view:setPositionX(c)
end
a._list_adapter:resetData(a._items)
if b>0 then
local d=a._list_adapter:getShowAllCell()
a:moveMotion(d)
else
a._btn_sure:setVisible(true)
end
end end)
_R("game/game_TM/modules_TM/dota/purgatory/DotaPurgatoryPanel",function(...) module(...,_SM"dota.purgatory.DotaPurgatoryPanel",_PS)
DotaPurgatoryHeroCell=_RT"dota.purgatory.DotaPurgatoryHeroCell"
DotaPurgatoryRewardCell=_RT"dota.purgatory.DotaPurgatoryRewardCell"
DotaProxy=_RT"dota.DotaProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function addNoter(a)
if not hasNotification(g.noteConst_TM.NOTE_DOTA_PURGATORY_SELECTED,a)then
regNotification(g.noteConst_TM.NOTE_DOTA_PURGATORY_SELECTED,a.onSelected,a)
end
if not hasNotification(g.noteConst_TM.NOTE_DOTA_PURGATORY_ATTACK_TIMES_CHG,a)then
regNotification(g.noteConst_TM.NOTE_DOTA_PURGATORY_ATTACK_TIMES_CHG,a.setAttackTimes,a)
end
if not hasNotification(g.noteConst_TM.NOTE_DOTA_TIME_UPDATE_STATE,a)then
regNotification(g.noteConst_TM.NOTE_DOTA_TIME_UPDATE_STATE,a.setAttackTimes,a)
end
end
function removeNoter(a)
if hasNotification(g.noteConst_TM.NOTE_DOTA_PURGATORY_SELECTED,a)then
removeNotification(g.noteConst_TM.NOTE_DOTA_PURGATORY_SELECTED,a)
end
if hasNotification(g.noteConst_TM.NOTE_DOTA_PURGATORY_ATTACK_TIMES_CHG,a)then
removeNotification(g.noteConst_TM.NOTE_DOTA_PURGATORY_ATTACK_TIMES_CHG,a)
end
if hasNotification(g.noteConst_TM.NOTE_DOTA_TIME_UPDATE_STATE,a)then
removeNotification(g.noteConst_TM.NOTE_DOTA_TIME_UPDATE_STATE,a)
end
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_dota_purgatory")
a.lb_title=a.panel:getUIByName("Label_title")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_condition=a.panel:getUIByName("Label_reward1")
a.lb_times=a.panel:getUIByName("Label_leftTimes")
a.bt_addition=a.panel:getUIByName("Button_plus")
a.bt_addition:setVisible(false)
a.listview_reward=a.panel:getUIByName("ListView_reward2")
a.bt_battle=a.panel:getUIByName("Button_battle")
a.pn_sweep=a.panel:getUIByName("Panel_sweep")
a.bt_battle2=a.panel:getUIByName("Button_battle2")
a.bt_sweep=a.panel:getUIByName("Button_sweep")
a.listview=a.panel:getUIByName("ListView_3")
a.img_down=a.panel:getUIByName("Image_down")
a.img_up=a.panel:getUIByName("Image_up")
a.panel_locatin=a.panel:getUIByName("Panel_locatin")
a.bt_battle:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.bt_battle2:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.bt_sweep:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
g.util.addLabelStroke(a.lb_title,ccc3(0x2d,0x1a,0x08))
a:addWidget(a.panel)
a:setOutSideClose(true)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initTimer()
end
function initTimer(a)
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.lb_times,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
local b=g.mainData_TM.dotaData.purgatory_now_attack_recover_time+g.mainData_TM.dotaData._purgatoryCD
a._timeLblAdapter:setLessTime(b-g.timeManager:getServerTime())
end
function _lessTimerChangeFunc(a,b)
if g.mainData_TM.dotaData.purgatory_now_attack_num==0 then
return string.format("%s",g.timeUtil:getTimeString(b))
else
return string.format("%s",a.proxy:getPurgatoryAttackTimes())
end
end
_B(_M,"_lessTimerComplete",2120)
function setAttackTimes(a)
if a.proxy:getPurgatoryAttackTimes()==0 then
a:_lessTimerComplete()
a:initTimer()
else
a.lb_times:setText(a.proxy:getPurgatoryAttackTimes())
end
end
function buyTimes(a)
local b=a.proxy:getPurgatoryCanBuyTimes()
if b>0 then
g.moduleManager.open(g.panelNameConst_TM.dotaPurgatoryQuickBuyPanel,b)
else
local c=function()g.moduleManager.open(g.panelNameConst.vipPanel)end
local d={
cancelCb=nil,
sureCb=c,
tip1=lang("dota_buy_attack_tip4"),
tip2=string.format(lang("dota_buy_vip")),
cancelBtnText=lang("dota_buy_vip_think"),
sureBtnText=lang("dota_buy_vip_recharge")
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,d)
end
end
function dispose(a)a:_lessTimerComplete()super.dispose(a)end end)
_R("game/game_TM/modules_TM/dota/purgatory/DotaPurgatoryQuickBuyPanel",function(...) module(...,_SU"BasePanel",_PS)
PageNavigator=_RU"PageNavigatorUI"
DotaProxy=_RT("dota.DotaProxy"):ins()
_B(_M,"ctor",3263,"init",4330,"initPanel",8159,"initPanelData",2467)
_BT(_M,"setBuyNum",6683)
function createTabEvent(a)
local b={}
b["Button_buy"]=
function()
if a.tmpData.cost>g.mainData_TM.userdata.gold then
local b={
cancelCb=nil,
sureCb=function()g.moduleManager.open(g.panelNameConst.vipPanel)end,
tip1=lang("world_team_23"),
tip2=lang("translate_930"),
cancelBtnText=lang("ui_560"),
sureBtnText=lang("ui_1880")
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,b)
else
DotaProxy:buyPurgatoryTimes(a.tmpData.addNum,a.tmpData.cost)
end
end
b["Button_cancel"]=
function()
a:close()
end
b["Button_add10"]=
function()
a:addTen()
end
b["Button_reduce10"]=
function()
a:reduceTen()
end
return b
end
_B(_M,"createTabSound",5112,"addTen",3436,"reduceTen",3437)
_BT(_M,"getName",396)
_B(_M,"clear",221) end)
_R("game/game_TM/modules_TM/dota/purgatory/DotaPurgatorySweepChooseNumPanel",function(...) module(...,_SU"baseSweep.BaseSweepChooseNumPanel",_PS)
PageNavigator=_RU"PageNavigatorUI"
DotaProxy=_RT("dota.DotaProxy"):ins()
_BT(_M,"initData",4295)
_B(_M,"addNoter",2,"removeNoter",2,"getJsonName",29,"initExtendUI",7474,"initPanel",3185,"initPanelData",3486,"setChooseNum",6868,"createTabEvent",3089,"createTabSound",1910,"checkHandler",2075)
function confirmHandler(a)
if a.tmpData.cost>g.mainData_TM.userdata.gold then
local b={
cancelCb=nil,
sureCb=function()g.moduleManager.open(g.panelNameConst.vipPanel)end,
tip1=lang("world_team_23"),
tip2=lang("translate_930"),
cancelBtnText=lang("ui_560"),
sureBtnText=lang("ui_1880")
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,b)
else
local c=0
if a.allNum>a.restNum then
c=a.allNum-a.restNum
end
if not a.isIgnoreGold and c>0 then
local d=
function()
DotaProxy:buyAndSweepPurgatory(a.initData,a.allNum,c,a.tmpData.cost)
end
local e={sureCb=d,tip1=string.format(lang("translate_1193"),a.tmpData.cost),spendNum=a.tmpData.cost}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,e)
else
DotaProxy:buyAndSweepPurgatory(a.initData,a.allNum,c,a.tmpData.cost)
end
end
end
_BT(_M,"getName",397,"clear",3046) end)
_R("game/game_TM/modules_TM/dota/purgatory/DotaPurgatorySweepPanel",function(...) module(...,_SU"baseSweep.BaseSweepPanel",_PS)DotaProxy=_RT("dota.DotaProxy"):ins()
_B(_M,"initData",3028)
function initConst(a)local b={}b.LISTVIEW_LEN=150 b.LISTVIEW_GAP=3 b.BaseSweepItem=require"game.game_TM.modules_TM.dota.purgatory.DotaPurgatorySweepItem"b.BaseSweepTotleItem=require"game.game_TM.modules_TM.dota.purgatory.DotaPurgatorySweepItem"a.const=b end
_BT(_M,"addNoter",1451,"removeNoter",856)
_B(_M,"initExtendUI",2,"getJsonName",28,"onSweepStateChg",7559,"clear",4054)
_BT(_M,"getName",398) end)
