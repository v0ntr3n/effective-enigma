local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/trialRoad/TrialRoadProxy",function(...) module(...,_SC"BaseProxy",_PS)
CopyAccountDto=_RS"copy.CopyAccountDto"
FormationProxy=_RM"formation.FormationProxy"
HeroFormationInfo=_RS"heroOther.HeroFormationInfo"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function getTaskDatasByType(a,b)
local c={}
local d=g.mainData.trialRoadData:getTaskData()
for e,f in pairs(d)do
if f.kind==b then
table.insert(c,f)
end
end
table.sort(c,function(a,b)
if a:isCanGetReward()and b:isCanGetReward()then return a.id<b.id end
if a:isCanGetReward()and not b:isCanGetReward()then return true end
if not a:isCanGetReward()and b:isCanGetReward()then return false end
if a:isGetReward()and b:isGetReward()then return a.id<b.id end
if not a:isGetReward()and b:isGetReward()then return true end
if a:isGetReward()and not b:isGetReward()then return false end
if not a:isGetReward()and not b:isGetReward()then return a.id<b.id end
end)
return c
end
function getRewardDatasByType(a,b)
if b==g.trialRoadConst.TRIALROAD_REWARD_LOCAL then
return g.mainData.trialRoadData:getRewardOfLocal()
elseif b==g.trialRoadConst.TRIALROAD_REWARD_FIGHT then
return g.mainData.trialRoadData:getRewardOfFight()
end
end
function csGetInfo(a,b)
g.network:sendMsg(g.netConst.CS_TRIALROAD_GETINFO,function(a,c)
g.mainData.trialRoadData:parseData(a)
if b then b()end
end,{})
end
function day0Tips(a)
local b=lang("translate_2523")
g.alertManager:showAlerTips(nil,b,function()
a:csGetInfo(function()
sendNotification(g.noteConst.NOTE_TRIALROAD_DAY0_FRESH)
end)
end,nil,lang("friend_20"),true)
end
function csEnemyInfo(a,b,c)
g.network:sendMsg(g.netConst.CS_TRIALROAD_GETENEMYINFO,function(a,d)
Logger.showTrace("===敌人详情=======%s",a)
if a.errCode=="err"then
return
elseif a.errCode=="ok"then
b:setInfo(a.data)
if c then c()end
end
end,{b.roadId,b.pos,b.serverId,b.pid})
end
function csDrinkBack(a)
if g.mainData.trialRoadData:getUsedDrinkBackNum()>=g.mainData.trialRoadData:getTotalDrinkBackNum()then
local b=g.mainData.trialRoadData:getUsedDrinkBackNum()-g.mainData.trialRoadData:getTotalDrinkBackNum()
local c=b+1
local d,e=a:getCostByTimes(c,g.databaseManager.trialRoadConfigReader:getDbByKey("reset_buy"))
if e then
g.alertSuspend:showAlert(lang("translate_2524"))
return
else
local f=string.format(lang("translate_2525"),d)
g.alertManager:showAlerTips("functionKey_trialRoad_buyRepelTips",f,function()
if d>g.mainData.userdata.gold then
g.alertSuspend:showAlert(lang("translate_2526"))
else
a:_goDrinkBack()
end
end)
end
else
local h=lang("translate_2527")
g.alertManager:showAlerTips("functionKey_trialRoad_RepelTips",h,function()
a:_goDrinkBack()
end,nil,lang("friend_20"))
end
end
function _goDrinkBack(a)
g.network:sendMsg(g.netConst.CS_TRIALROAD_REPEL,function(a,b)
Logger.showTrace("===喝退 刷新位置  人不变=======%s",a)
if a.errCode=="ok"then
g.mainData.trialRoadData.isAutoFight=false
g.alertSuspend:showAlert(lang("translate_2528"))
g.mainData.trialRoadData:drinkBackSuccess()
g.mainData.trialRoadData:freshEnemy(a.va_map)
sendNotification(g.noteConst.NOTE_TRIALRAOS_REPELENEMY_SUCCESS)
end
end,{})
end
function csFresh(a)a:_goFresh()end
function _goFresh(a)
g.network:sendMsg(g.netConst.CS_TRIALROAD_REFRESH,function(a,b)
Logger.showTrace("===刷新 只刷新人 不刷新位置=======%s",a)
if a.errCode=="cd"then
g.alertSuspend:showAlert(string.format(lang("translate_2529"),a.cdTime))
return
elseif a.errCode=="max"then
g.alertSuspend:showAlert(lang("translate_2530"))
return
elseif a.errCode=="ok"then
g.mainData.trialRoadData.isAutoFight=false
g.alertSuspend:showAlert(lang("translate_2531"))
g.mainData.trialRoadData:freshSuccess()
g.mainData.trialRoadData:freshEnemy(a.va_map)
sendNotification(g.noteConst.NOTE_TRIALRAOS_FRESHENEMY_SUCCESS)
end
end,{})
end
function csRank(a,b,c)
g.network:sendMsg(g.netConst.CS_TRIALROAD_RANK_INFO,function(a,b)
Logger.showTrace("===paiming=======%s",a)
g.mainData.trialRoadData:freshRankData(a)
if c then c()end
end,{ranktype})
end
function openBattleFormation(a,b,c)
if b==g.mainData.userdata.server_id and c==g.mainData.userdata.pid then
g.moduleManager.open(g.panelNameConst.formationPanel)
else
g.network:sendMsg(g.netConst.CS_TRIALROAD_OPENFORMATION,function(a,b)
FormationProxy:ins():onGetOtherPositionInfo(a.data)
end,{b,c})
end
end
function csGetTaskReward(a,b,c)
g.network:sendMsg(g.netConst.CS_TRIALROAD_RECIEVE_TASK_REWATD,function(a,d)
Logger.showTrace("===领取任务奖励任务=======%s",a)
if a=="ok"then
local e=b:getRewardDataList()
g.rewardManager:addRewardsByFixTb(e,false)
g.rewardListInfoManager:showInfo(e)
b:setGetReward(true)
if c then c()end
sendNotification(g.noteConst.NOTE_TRIALROAD_GETREWARD_SUCCESS)
g.trialRoadRedTree:freshNodeState(g.redDotNodeConst.RED_TRIALROAD_REWARD)
g.trialRoadRedTree:freshNodeState(g.redDotNodeConst.RED_TRIALROAD_DAY_REWARD)
g.trialRoadRedTree:freshNodeState(g.redDotNodeConst.RED_TRIALROAD_SAIJI_REWARD)
g.trialRoadRedTree:freshNodeState(g.redDotNodeConst.RED_TRIALROAD_DAN_REWARD)
end
end,{b.id})
end
function isFight(a)return a._trialRoadIsFight end
function csFight(a,b)
if g.mainData.trialRoadData.hp<=0 then
g.alertSuspend:showAlert(lang("translate_2513"))
g.mainData.trialRoadData.isAutoFight=false
return
end
a._trialRoadIsFight=true
g.network:sendMsg(g.netConst.CS_TRIALROAD_ATTACK,function(c,d)
Logger.showTrace("===请求战报=======%s",c)
if c.errCode=="err"then
a:_checkFinish()
a._trialRoadIsFight=false
return
end
g.moduleManager.close(g.panelNameConst.trialRoadHeroInfoPanel)
g.mainData.trialRoadData:removePosDtoBypos(b.roadId,b.pos)
g.mainData.trialRoadData:attackBackFreshEnemy(c)
g.mainData.trialRoadData:freshTaskData(c.va_task)
g.mainData.trialRoadData.hp=c.hp or 0
local e=g.mainData.configData:getConfig(g.trialRoadConst.TRIALROAD_PASS_FIGHT)
if e then
a:_fightEndCallBack(c,b)
return
end
local f=function()a:_fightEndCallBack(c,b)end
local h={}
h.record=c.battle
h.battleOperates={1}
h.fightBaseData={
["bgPic"]=g.databaseManager.trialRoadConfigReader:getFightScene(),
["isJump"]=true
}
h.endCallBack=f
g.battleManager:creatFight(g.fightConst.TRIALROAD_FIGHT,h)
end,{b.roadId,b.pos})
end
function _fightEndCallBack(a,b,c)
local d=g.mainData.configData:getConfig(g.trialRoadConst.TRIALROAD_PASS_FIGHT)
local e=CopyAccountDto:new()
e.type=CopyAccountDto.TYPE_TOP_KING
e.isHideShowData=d
e.isHideReplay=d
e.hideReplay=d
e.isNotShowSendBtn=true
e.fightReport=b.battle
e.fightReportId=b.brid
e.battleBg=g.databaseManager.trialRoadConfigReader:getFightScene()
e.battle_bg=g.databaseManager.trialRoadConfigReader:getFightScene()
e.myInfo={
name=g.mainData.userdata.uname,
quality=g.mainData.herosData:getMajorHeroInfo():getQuality(),
fc=g.mainData.heroFormationData:getFc(),
htid=g.mainData.userdata.utid
}
e.friendInfo={
name=c.name,
quality=c.quality,
fc=c.power,
htid=c.heroId,
dress_id=c.dressId,
score=c.score,
server_id=c.serverId
}
e.formationInfo={
myInfo=e.myInfo,
oppoInfo=e.friendInfo,
formation=c:getCopyFormationInfo(),
}
local f=string.format(".s%s",e.friendInfo.server_id%10000)
e.friendInfo.name=e.friendInfo.name..f
Logger.showTrace("++++++++++======搞笑 = %s",e.formationInfo)
local h=b.scoreChange or 0
if h>0 then
e.scoreTips=lang("translate_991")..h
else
e.scoreTips=lang("translate_992")..h
end
e.backCb=function()
local d=g.mainData.configData:getConfig(g.trialRoadConst.TRIALROAD_PASS_FIGHT)
if not d then
g.moduleManager.backScene()
else
g.moduleManager.close(g.panelNameConst.copySuccessPanel)
g.moduleManager.close(g.panelNameConst.copyFailPanel)
end
a:_fightOver(b,c)
end
e.auto_close=g.mainData.trialRoadData.isAutoFight
if b.result==1 then
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=e})
else
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=e})
end
end
function _fightOver(a,b,c)
Logger.showTrace("---------战斗结束，回到试炼之路界面 各种表现效果走起来！！！！！")
a:_checkFinish()
a._trialRoadIsFight=false
g.mainData.trialRoadData:alertScore(b.scoreChange)
sendNotification(g.noteConst.NOTE_TRIALROAD_FIGHT_OVER,{enemyDto=c})
g.trialRoadRedTree:freshNodeState(g.redDotNodeConst.RED_TRIALROAD_REWARD)
g.trialRoadRedTree:freshNodeState(g.redDotNodeConst.RED_TRIALROAD_DAY_REWARD)
g.trialRoadRedTree:freshNodeState(g.redDotNodeConst.RED_TRIALROAD_SAIJI_REWARD)
g.trialRoadRedTree:freshNodeState(g.redDotNodeConst.RED_TRIALROAD_DAN_REWARD)
end
function _checkFinish(a)
local b=g.mainData.trialRoadData:getTrialRoadState()
if b==g.trialRoadConst.TRIALROAD_REST then
g.moduleManager.backScene()
g.moduleManager.open(g.panelNameConst.trialRoadEndPanel)
end
end
function checkEnterAutoFight(a)
if not g.mainData.trialRoadData.isAutoFight then return end
local b=a:getMinPowerPosDto()
if tonumber(b.heroDto.power)>g.mainData.userdata.fc then
g.mainData.trialRoadData.isAutoFight=false
g.alertSuspend:showAlert(lang("translate_2600"))
return
end
g.moduleManager.close(g.panelNameConst.trialRoadDanChangePanel)
Logger.showTrace("=============")
a:csEnemyInfo(b.heroDto,function()
a:csFight(b.heroDto)
end)
end
function getMinPowerPosDto(a)
local b=g.mainData.trialRoadData:getRoadMap()
local c=nil
for d,e in pairs(b)do
for f,h in pairs(e)do
if c==nil then
c=h
elseif tonumber(h.heroDto.power)<tonumber(c.heroDto.power)then
c=h
end
end
end
return c
end
function getCostByTimes(a,b,c)
local d=#c
local e=d
for f=d,1,-1 do
local g=c[f]
if b>=g[1]then
e=f
break
end
end
return c[e][2],b>c[d][1]
end end)
_R("game/modules/trialRoad/TrialRoadReportProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function _moduleRequestMethodName(a)return g.netConst.CS_TRIALROAD_SCORE_RECORD end
function _onModuleDataAvailable(a,b)
a._reportData={}
if b==nil or next(b)==nil then return end
local c=b or{}
for d,e in pairs(c)do
local f={}
f.time=e.time
f.serverId=e.enemy_server_id
f.name=e.enemy_name
f.totalSocre=e.score_total
f.changeSocre=e.score_change
f.fightResult=e.result==1
table.insert(a._reportData,f)
end
end
function csGetInfo(a,b)
g.network:sendMsg(g.netConst.CS_TRIALROAD_SCORE_RECORD,function(c,d)
Logger.showTrace("===========记录=====%s",c)
a:_onModuleDataAvailable(c)
if b then b()end
end,{})
end
function getDataList(a)
table.sort(a._reportData,function(a,b)
return a.time>b.time
end)
local b={}
local c=#a._reportData
for d=1,c do
local e=d+1
local f=a._reportData[d]
if e<=c then
local h=a._reportData[e]
local i=g.databaseManager.trialRoadIntegralReader:getRowByIntegral(h.totalSocre)
local j=g.databaseManager.trialRoadIntegralReader:getRowByIntegral(f.totalSocre)
if j.id~=i.id then
local k=a:_clonData(f)
k.curDanReocrd=j
k.lastDanRecord=i
table.insert(b,k)
end
end
table.insert(b,f)
end
return b
end
_B(_M,"_clonData",3261) end)
_R("game/modules/trialRoad/TrialRoadScene",function()return function(...)
module(...,seeall("ui.BaseScene"),package.seeall)TrialRoadMapCompnent=require("game.modules.trialRoad.compnent.TrialRoadMapCompnent")
TrialRoadFunctionCompnent=require("game.modules.trialRoad.compnent.TrialRoadFunctionCompnent")
TrialRoadProxy=require("game.modules.trialRoad.TrialRoadProxy")
function getName(self)return g.sceneNameConst.trialRoadScene end
function getBgMusicId(self)return 120039 end
function addNote(self)g.mainData.trialRoadData:bindSetter("score",self._freshPoint,self)g.mainData.trialRoadData:bindSetter("isAutoFight",self._freshAutoFightView,self)
regNotification(g.noteConst.NOTE_TRIALRAOS_FRESHENEMY_SUCCESS,self._noteFreshEnemySuccessHandler,self)
regNotification(g.noteConst.NOTE_TRIALRAOS_REPELENEMY_SUCCESS,self._noteRepelEnemySuccessHandler,self)
regNotification(g.noteConst.NOTE_TRIALROAD_DAN_CHANGE,self._noteDanChangeHandler,self)regNotification(g.noteConst.NOTE_TRIALROAD_RED_CHANGE,self._freshRed,self)
regNotification(g.noteConst.NOTE_TRIALROAD_DAY0_FRESH,self._notefay0FreshHandler,self)regNotification(g.noteConst.NOE_TRIALROAD_DAYO,self._noteDay0Tips,self)
end function removeNote(self)g.mainData.trialRoadData:unbindSetter("score",self)g.mainData.trialRoadData:unbindSetter("isAutoFight",self)
removeNotification(g.noteConst.NOTE_TRIALRAOS_FRESHENEMY_SUCCESS,self)removeNotification(g.noteConst.NOTE_TRIALRAOS_REPELENEMY_SUCCESS,self)
removeNotification(g.noteConst.NOTE_TRIALROAD_DAN_CHANGE,self)removeNotification(g.noteConst.NOTE_TRIALROAD_RED_CHANGE,self)
removeNotification(g.noteConst.NOTE_TRIALROAD_DAY0_FRESH,self)removeNotification(g.noteConst.NOE_TRIALROAD_DAYO,self)
end function _loadRes(self)g.assetManager:loadRes("trialRoad/shilianTX_duanweitisheng")g.assetManager:loadRes("trialRoad/shilianTX_guang")
g.assetManager:loadRes("trialRoad/shilianTX_wujiangsiwang")g.assetManager:loadRes("trialRoad/shilianTX_duanweijiangji")
g.assetManager:loadRes("trialRoad/shilianTX_wujiangchuxian")g.assetManager:loadRes("trialRoad/shilianTX_jizhong")
end function _unloadRes(self)g.assetManager:loadRes("trialRoad/shilianTX_duanweitisheng")g.assetManager:loadRes("trialRoad/shilianTX_guang")
g.assetManager:loadRes("trialRoad/shilianTX_wujiangsiwang")g.assetManager:loadRes("trialRoad/shilianTX_duanweijiangji")
g.assetManager:loadRes("trialRoad/shilianTX_wujiangchuxian")g.assetManager:loadRes("trialRoad/shilianTX_jizhong")
end function dispose(self)self:removeNote()self._unloadRes()if self._trrigeTimer then g.timerManager:removeTimer(self._trrigeTimer)
self._trrigeTimer=nil end self._mapCompnent:dispose()self._mapCompnent=nil g.mainData.trialRoadData.isAutoFight=false
super.dispose(self)end function ctor(self)super.ctor(self)self._proxy=TrialRoadProxy:ins()end
function enterShow(self)self:_initLayout()self:_loadRes()self:_initScene()self:addNote()self:sceneReady()
end function _initLayout(self)self.panel=g.baseJsonUI:new("UI_TrialRoad_main")self:addWidget(self.panel)
self.panel:addEvent(self:_creatEventTb())self.panel:addTouchBeginSoundMap(self:_creatEventSoundTb())self.Label_jifen=self.panel:getUIByName("Label_jifen")
self.Label_dan_grading=self.panel:getUIByName("Label_dan_grading")self.Image_dan_grading=self.panel:getUIByName("Image_dan_grading")
self.Label_time=self.panel:getUIByName("Label_time")self.Label_freshNum=self.panel:getUIByName("Label_hetuiNum_2")
self.Label_hetuiNum=self.panel:getUIByName("Label_shuaxinNum")self.Panel_map=self.panel:getUIByName("Panel_map")
self.Panel_function=self.panel:getUIByName("Panel_gognneng_pos")self.Image_tsak_red=self.panel:getUIByName("Image_tsak_red")
self.Label_next_integral=self.panel:getUIByName("Label_next_integral")self.Label_dan_gradDes=self.panel:getUIByName("Label_dan_gradDes")
self.Label_dan_gradingDes=self.panel:getUIByName("Label_dan_gradingDes")self.Label_auto=self.panel:getUIByName("Label_auto")
local state=g.mainData.configData:getConfig(g.trialRoadConst.TRIALROAD_PASS_FIGHT)if state==nil then
state=false g.mainData.configData:setConfig(g.trialRoadConst.TRIALROAD_PASS_FIGHT,false)end self.CheckBox_4=self.panel:getUIByName("CheckBox_4")
local function callCheckBox(sender,eventType)if eventType==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
end if eventType==CHECKBOX_STATE_EVENT_SELECTED then g.mainData.configData:setConfig(g.trialRoadConst.TRIALROAD_PASS_FIGHT,true)
elseif eventType==CHECKBOX_STATE_EVENT_UNSELECTED then g.mainData.configData:setConfig(g.trialRoadConst.TRIALROAD_PASS_FIGHT,false)
end end self.CheckBox_4:setSelectedState(state)self.CheckBox_4:addEventListenerCheckBox(callCheckBox)end
function _initScene(self)self:_freshMapCompnent()self:_freshPoint()self:_freshTimes()self:_addTrrigerTimer()
self:_freshRed()self:_checkFistEnter()self:_freshAutoFightView()end
function _freshMapCompnent(self)if self._mapCompnent==nil then self._mapCompnent=TrialRoadMapCompnent:new()
self.Panel_map:addChild(self._mapCompnent)end self._mapCompnent:freshCompnent()end
function _freshTimes(self)local temp=g.mainData.trialRoadData:getTotalFreshNum()-g.mainData.trialRoadData:getUsedFreshNum()
if temp<0 then temp=0 end self.Label_freshNum:setText(temp.."/"..g.mainData.trialRoadData:getTotalFreshNum())
temp=g.mainData.trialRoadData:getTotalDrinkBackNum()-g.mainData.trialRoadData:getUsedDrinkBackNum()if temp<0 then
temp=0 end self.Label_hetuiNum:setText(temp.."/"..g.mainData.trialRoadData:getTotalDrinkBackNum())end
function _freshPoint(self)self.Label_jifen:setText(g.mainData.trialRoadData:getPointCount())local danRecord=g.mainData.trialRoadData:getCurDanRecord()
self.Label_dan_grading:setText(danRecord.dan_grading)self.Image_dan_grading:loadTexture(string.format("%s%s.png",g.resPathConst.trialRoad,danRecord.resource_di))
local nextId=nil local ids=g.databaseManager.trialRoadIntegralReader:getAllIds()for i,v in ipairs(ids)do
if v==danRecord.id and ids[i+1]then nextId=ids[i+1]break end end if g.databaseManager.trialRoadIntegralReader:isMaxDanById(danRecord.id)or not nextId then
self.Label_next_integral:setVisible(false)self.Label_dan_gradingDes:setText(lang("translate_2511"))else
self.Label_next_integral:setVisible(true)self.Label_dan_gradingDes:setText(lang("ui_3258"))local record=g.databaseManager.trialRoadIntegralReader:getRowById(nextId)
self.Label_next_integral:setText(record.integral-g.mainData.trialRoadData:getPointCount())end local protectDanTypes=g.databaseManager.trialRoadConfigReader:getDbByKey("protect_dan_grading")
self.Label_dan_gradDes:setVisible(false)for k,v in pairs(protectDanTypes)do if danRecord.dan_grading_type==v then
self.Label_dan_gradDes:setVisible(true)break end end end
function _freshAutoFightView(self)if g.mainData.trialRoadData.isAutoFight then self.Label_auto:setText(lang("boss_15"))
else self.Label_auto:setText(lang("ui_3338"))end end
function _addTrrigerTimer(self)if self._trrigeTimer then return end local cruTime=g.timeManager:getServerTime()
local finishTime=g.mainData.trialRoadData:getFinishTime()local leastTime=finishTime-cruTime if leastTime<=0 then return end
self.Label_time:setText(g.timeUtil:getTimeStringLongTime(leastTime))local perSecCb=function()leastTime=leastTime-1
self.Label_time:setText(g.timeUtil:getTimeStringLongTime(leastTime))end local finishCb=function()self:_trrigeTimeFinshHandler()end
self._trrigeTimer=g.timerManager:addTimer(1,perSecCb,finishCb,leastTime)end
function _trrigeTimeFinshHandler(self)g.timerManager:removeTimer(self._trrigeTimer)self._trrigeTimer=nil
if not self._proxy:isFight()then g.trialRoadRedTree:freshNodeState(g.redDotNodeConst.RED_TRIALROAD_REWARD)
g.trialRoadRedTree:freshNodeState(g.redDotNodeConst.RED_TRIALROAD_DAY_REWARD)g.trialRoadRedTree:freshNodeState(g.redDotNodeConst.RED_TRIALROAD_SAIJI_REWARD)
g.trialRoadRedTree:freshNodeState(g.redDotNodeConst.RED_TRIALROAD_DAN_REWARD)self:_btnbackHandler()g.moduleManager.open(g.panelNameConst.trialRoadEndPanel)
end end function _checkFistEnter(self)local lastEnterTime=g.mainData.configData:getConfig(g.trialRoadConst.TRIALROAD_ENTER_TIME)
local ctuTime=g.timeManager:getServerTime()if lastEnterTime==nil then g.mainData.configData:setConfig(g.trialRoadConst.TRIALROAD_ENTER_TIME,ctuTime)
return end g.mainData.configData:setConfig(g.trialRoadConst.TRIALROAD_ENTER_TIME,ctuTime)g.trialRoadRedTree:freshNodeState(g.redDotNodeConst.RED_TRIALROAD_SAIJI_DAYFIRST)
end function _playDanChangeAct(self,danChangeInfo)g.moduleManager.open(g.panelNameConst.trialRoadDanChangePanel,danChangeInfo)
end function _freshRed(self)g.trialRoadRedTree:freshUIState(self.Image_tsak_red,g.redDotNodeConst.RED_TRIALROAD_REWARD,g.redDotNodeConst.REDDOT_TYPE_NORMAL)
end function _noteDanChangeHandler(self,data)local danChangeInfo=data.data self:_playDanChangeAct(danChangeInfo)
end function _noteFreshEnemySuccessHandler(self)self._mapCompnent:freshCompnent(true)self:_freshTimes()
end function _noteRepelEnemySuccessHandler(self)self:_freshMapCompnent()self:_freshTimes()end
function _notefay0FreshHandler(self)self:_freshMapCompnent()self:_freshPoint()self:_freshTimes()self:_freshRed()
end function _noteDay0Tips(self)self._proxy:day0Tips()end
function _btnFreshHandler(self)if g.mainData.trialRoadData.hp<=0 then g.alertSuspend:showAlert(lang("translate_2513"))return end
self._proxy:csFresh()end function _btnDrinkBackHandler(self)if g.mainData.trialRoadData.hp<=0 then g.alertSuspend:showAlert(lang("translate_2513"))return end
self._proxy:csDrinkBack()end function _btnTaskHandler(self)g.moduleManager.open(g.panelNameConst.trialRoadTaskPanel)
end function _btnFunctionHandler(self)g.moduleManager.open(g.panelNameConst.trialRoadFunctionCompnent)end
function _btnbackHandler(self)g.moduleManager.backScene()end
function _btnAutoFightHandler(self)if g.mainData.userdata.vip<g.databaseManager.trialRoadConfigReader:getDbByKey("auto_vip")then
g.alertSuspend:showAlert(string.format(lang("translate_2599"),g.databaseManager.trialRoadConfigReader:getDbByKey("auto_vip")))
return end if g.mainData.trialRoadData.isAutoFight then g.mainData.trialRoadData.isAutoFight=false else g.mainData.trialRoadData.isAutoFight=true
self._proxy:checkEnterAutoFight()end end
function _creatEventTb(self)local t={}t.Button_return=function()self:_btnbackHandler()end t.Button_shuaxin=function()self:_btnFreshHandler()end
t.Button_task=function()self:_btnTaskHandler()end t.Button_hetui=function()self:_btnDrinkBackHandler()end
t.Button_function=function()self:_btnFunctionHandler()end t.Button_formation=function()g.moduleManager.open(g.panelNameConst.formationPanel)end
t.Button_auto=function()self:_btnAutoFightHandler()end return t end
function _creatEventSoundTb(self)local t={}t.Button_return=4 t.Button_shuaxin=2 t.Button_task=2 t.Button_hetui=2
t.Button_function=2 t.Button_formation=2 return t end
end end,true)
_R("game/modules/trialRoad/compnent/TrialRoadDanDownSprite",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",239,"dispose",1667,"ctor",3506)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_TrialRoad_down")
a:addChild(a.panel)
a.Image_before_grade=a.panel:getUIByName("Image_before_grade")
a.Image_after_grade=a.panel:getUIByName("Image_after_grade")
a.Label_before_grade=a.panel:getUIByName("Label_before_grade")
a.Label_after_grade=a.panel:getUIByName("Label_after_grade")
a.Image_bg=a.panel:getUIByName("Image_bg")
a.Panel_title_pos=a.panel:getUIByName("Panel_title_pos")
a.Panel_light=a.panel:getUIByName("Panel_light")
a.Image_light=a.panel:getUIByName("Image_light")
a.Image_beforeBg=a.panel:getUIByName("Image_beforeBg")
a.Image_afterBg=a.panel:getUIByName("Image_afterBg")
a.Image_arrow=a.panel:getUIByName("Image_arrow")
end
_B(_M,"_initPanel",6542)
function showPlay(a)
AudioEngine.playEffectByID(478)
a:_addArmature("shilianTX_duanweijiangji","shilianTX_duanweijiangji",a.Panel_title_pos,false,nil,11)
local b=60
a.Image_light:setOpacity(255*0.01)
local c=CCArray:create()
c:addObject(CCDelayTime:create(18/b))
c:addObject(CCFadeIn:create((37-18)/b))
a.Image_light:runAction(CCSequence:create(c))
a.Image_beforeBg:setOpacity(0)
local d,e=a.Image_beforeBg:getPosition()
a.Image_beforeBg:setPositionX(d-543)
local f=CCArray:create()
f:addObject(CCDelayTime:create(37/b))
f:addObject(CCSpawn:createWithTwoActions(
CCFadeIn:create(9/b),
CCMoveTo:create(9/b,ccp(d+61,e))
))
f:addObject(CCMoveTo:create(3/b,ccp(d,e)))
a.Image_beforeBg:runAction(CCSequence:create(f))
d,e=a.Image_before_grade:getPosition()
a.Image_before_grade:setOpacity(0)
a.Image_before_grade:setPositionX(d-543)
local g=CCArray:create()
g:addObject(CCDelayTime:create(46/b))
g:addObject(CCSpawn:createWithTwoActions(
CCFadeIn:create(9/b),
CCMoveTo:create(9/b,ccp(d+61,e))
))
g:addObject(CCMoveTo:create(3/b,ccp(d,e)))
a.Image_before_grade:runAction(CCSequence:create(g))
a.Image_afterBg:setOpacity(0)
d,e=a.Image_afterBg:getPosition()
a.Image_afterBg:setPositionX(d+480)
local h=CCArray:create()
h:addObject(CCDelayTime:create(70/b))
h:addObject(CCSpawn:createWithTwoActions(
CCFadeIn:create(4/b),
CCMoveTo:create(4/b,ccp(d-23,e))
))
h:addObject(CCMoveTo:create(2/b,ccp(d,e)))
a.Image_afterBg:runAction(CCSequence:create(h))
d,e=a.Image_after_grade:getPosition()
a.Image_after_grade:setOpacity(0)
a.Image_after_grade:setPositionX(d+480)
local i=CCArray:create()
i:addObject(CCDelayTime:create(77/b))
i:addObject(CCSpawn:createWithTwoActions(
CCFadeIn:create(4/b),
CCMoveTo:create(4/b,ccp(d-23,e))
))
i:addObject(CCMoveTo:create(2/b,ccp(d,e)))
a.Image_after_grade:runAction(CCSequence:create(i))
a.Image_arrow:setOpacity(0)
local j=CCArray:create()
j:addObject(CCDelayTime:create(58/b))
j:addObject(CCFadeIn:create(14/b))
a.Image_arrow:runAction(CCSequence:create(j))
end
_B(_M,"_addArmature",7823) end)
_R("game/modules/trialRoad/compnent/TrialRoadDanUpSprite",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",239,"dispose",1667,"ctor",3506)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_TrialRoad_up")
a:addChild(a.panel)
a.Image_before_grade=a.panel:getUIByName("Image_before_grade")
a.Image_after_grade=a.panel:getUIByName("Image_after_grade")
a.Label_before_grade=a.panel:getUIByName("Label_before_grade")
a.Label_after_grade=a.panel:getUIByName("Label_after_grade")
a.Image_bg=a.panel:getUIByName("Image_bg")
a.Panel_title_pos=a.panel:getUIByName("Panel_title_pos")
a.Panel_light=a.panel:getUIByName("Panel_light")
a.Image_light=a.panel:getUIByName("Image_light")
a.Image_beforeBg=a.panel:getUIByName("Image_beforeBg")
a.Image_afterBg=a.panel:getUIByName("Image_afterBg")
a.Image_arrow=a.panel:getUIByName("Image_arrow")
end
_B(_M,"_initPanel",6542)
function showPlay(a)
AudioEngine.playEffectByID(434)
a:_addArmature("shilianTX_duanweitisheng","shilianTX_duanweitisheng",a.Panel_title_pos,false,nil,11)
a:_addArmature("shilianTX_guang","shilianTX_guang",a.Panel_light,true,nil,18)
local b=60
a.Image_light:setOpacity(255*0.01)
local c=CCArray:create()
c:addObject(CCDelayTime:create(18/b))
c:addObject(CCFadeIn:create((37-18)/b))
a.Image_light:runAction(CCSequence:create(c))
a.Image_beforeBg:setOpacity(0)
local d,e=a.Image_beforeBg:getPosition()
a.Image_beforeBg:setPositionX(d-543)
local f=CCArray:create()
f:addObject(CCDelayTime:create(37/b))
f:addObject(CCSpawn:createWithTwoActions(
CCFadeIn:create(9/b),
CCMoveTo:create(9/b,ccp(d+61,e))
))
f:addObject(CCMoveTo:create(3/b,ccp(d,e)))
a.Image_beforeBg:runAction(CCSequence:create(f))
d,e=a.Image_before_grade:getPosition()
a.Image_before_grade:setOpacity(0)
a.Image_before_grade:setPositionX(d-543)
local g=CCArray:create()
g:addObject(CCDelayTime:create(46/b))
g:addObject(CCSpawn:createWithTwoActions(
CCFadeIn:create(9/b),
CCMoveTo:create(9/b,ccp(d+61,e))
))
g:addObject(CCMoveTo:create(3/b,ccp(d,e)))
a.Image_before_grade:runAction(CCSequence:create(g))
a.Image_afterBg:setOpacity(0)
d,e=a.Image_afterBg:getPosition()
a.Image_afterBg:setPositionX(d+480)
local h=CCArray:create()
h:addObject(CCDelayTime:create(70/b))
h:addObject(CCSpawn:createWithTwoActions(
CCFadeIn:create(4/b),
CCMoveTo:create(4/b,ccp(d-23,e))
))
h:addObject(CCMoveTo:create(2/b,ccp(d,e)))
a.Image_afterBg:runAction(CCSequence:create(h))
d,e=a.Image_after_grade:getPosition()
a.Image_after_grade:setOpacity(0)
a.Image_after_grade:setPositionX(d+480)
local i=CCArray:create()
i:addObject(CCDelayTime:create(77/b))
i:addObject(CCSpawn:createWithTwoActions(
CCFadeIn:create(4/b),
CCMoveTo:create(4/b,ccp(d-23,e))
))
i:addObject(CCMoveTo:create(2/b,ccp(d,e)))
a.Image_after_grade:runAction(CCSequence:create(i))
a.Image_arrow:setOpacity(0)
local j=CCArray:create()
j:addObject(CCDelayTime:create(58/b))
j:addObject(CCFadeIn:create(14/b))
a.Image_arrow:runAction(CCSequence:create(j))
end
_B(_M,"_addArmature",7823) end)
_R("game/modules/trialRoad/compnent/TrialRoadEnemySprite",function(...) module(...,_SU"BaseUI",_PS)
TrialRoadProxy=_RM"trialRoad.TrialRoadProxy"
_B(_M,"createInstance",239,"dispose",1667,"ctor",2399)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_TrialRoad_main_enemy_cell")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_power=a.panel:getUIByName("Label_zhanli")
a.Label_integral=a.panel:getUIByName("Label_integral")
a.Panel_hero=a.panel:getUIByName("Panel_position")
a.Panel_enemyEffect=a.panel:getUIByName("Panel_enemyEffect")
a.Panel_enemy=a.panel:getUIByName("Panel_enemy")
a.Panel_effectPos=a.panel:getUIByName("Panel_effectPos")
a.Panel_attribute=a.panel:getUIByName("Panel_attribute")
a.Label_attributeDes=a.panel:getUIByName("Label_attributeDes")
a.Image_showDown=a.panel:getUIByName("Image_showDown")
a.Image_showUp=a.panel:getUIByName("Image_showUp")
g.util.addLabelStroke(a.Label_attributeDes,ccc3(0,0,0))
end
function setData(a,b)
a._heroDto=b
a.Label_name:setText(a._heroDto.name.."."..g.util:getServerNameById(a._heroDto.serverId))
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._heroDto.quality)))
a.Label_power:setText(a._heroDto.power)
a.Label_integral:setText(a._heroDto.integral)
if a._heroDto.buffData then
a.Panel_attribute:setVisible(true)
local c=a._heroDto.buffData.num
if c>0 then
a.Image_showDown:setVisible(false)
a.Image_showUp:setVisible(true)
a.Label_attributeDes:setText(lang("translate_2514")..c/10000*100 .."%")
elseif c<0 then
a.Image_showDown:setVisible(true)
a.Image_showUp:setVisible(false)
a.Label_attributeDes:setText(lang("translate_2515")..c/10000*100 .."%")
else
a.Panel_attribute:setVisible(false)
end
else
a.Panel_attribute:setVisible(false)
end
a:_addHeroView()
end
function _addHeroView(a)
local b=a._heroDto:getMotionId()
if a._showMontionId and a._showMontionId==b then return end
a:_removeHeroView()
a:_loadHeroRes(b)
local c={type=g.modelConst.MT_NPC,motion_id=b,npcData={}}
a.armature=g.actionDisplayManager:creatActionSprite(c)
a.armature:setScale(0.6)
a.Panel_hero:addNode(a.armature)
end
_B(_M,"_removeHeroView",5156,"_loadHeroRes",4710,"_clearHeroRes",3784)
function showDisappera(a,b)
AudioEngine.playEffectByID(554)
g.uiEffectUtil:playArmatureOnce("shilianTX_wujiangsiwang","shilianTX_wujiangsiwang",ccp(0,0),1,a.Panel_enemyEffect,nil,function()
if b then b()end
end)
local c=CCArray:create()
c:addObject(CCDelayTime:create(6/60))
c:addObject(CCCallFunc:create(function()
a.Panel_enemy:setVisible(false)
end))
a.Panel_enemyEffect:runAction(CCSequence:create(c))
end
function showBeAddMotion(a,b)
a.Panel_enemy:setVisible(false)
AudioEngine.playEffectByID(19)
g.uiEffectUtil:playArmatureOnce("shilianTX_wujiangchuxian","shilianTX_wujiangchuxian",ccp(0,0),1,a.Panel_enemyEffect,nil,function()
if b then b()end
end)
local c=CCArray:create()
c:addObject(CCDelayTime:create(11/60))
c:addObject(CCCallFunc:create(function()
a.Panel_enemy:setVisible(true)
end))
a.Panel_enemy:runAction(CCSequence:create(c))
end
function getHeroDto(a)return a._heroDto end
function _btnClinckHeroHandler(a)
if g.mainData.trialRoadData.hp<=0 then g.alertSuspend:showAlert(lang("translate_2513"))return end
if a._openInfoTag then return end
a._openInfoTag=true
a._proxy:csEnemyInfo(a._heroDto,function()
AudioEngine.playEffectByID(553)
g.uiEffectUtil:playArmatureOnce("shilianTX_jizhong","shilianTX_jizhong",ccp(0,0),1,a.Panel_effectPos,nil,function()
g.moduleManager.open(g.panelNameConst.trialRoadHeroInfoPanel,{heroDto=a._heroDto})
a._openInfoTag=false
end)
end)
end
function _creatEventTb(a)
local b={}
b.Panel_touch=function()a:_btnClinckHeroHandler()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Panel_touch=58
return b
end end)
_R("game/modules/trialRoad/compnent/TrialRoadFunctionCompnent",function(...) module(...,_SU"BasePanel",_PS)
function getName(a)return g.panelNameConst.trialRoadFunctionCompnent end
_B(_M,"dispose",224)
function ctor(a)
super.ctor(a)
a:_initLayout()
a:setOutSideClose(true,true,true)
a:showAct()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_TrialRoad_gongneng_cell")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Image_bg=a.panel:getUIByName("Image_bg")
end
function showAct(a)
a._actTag=true
a.panel:setAnchorPoint(ccp(1,1))
a.panel:setPosition(ccp(1140,560))
a.panel:setScale(0.3)
a:setVisible(true)
local b=CCArray:create()
b:addObject(CCScaleTo:create(0.1,1))
b:addObject(CCCallFunc:create(function()
a._actTag=false
end))
a.panel:runAction(CCSequence:create(b))
end
function hidenAct(a)
a._actTag=true
local b=CCArray:create()
b:addObject(CCScaleTo:create(0.1,0.3))
b:addObject(CCCallFunc:create(function()
a:close()
end))
a.panel:runAction(CCSequence:create(b))
end
function clickOutSideHandler(a)
if not a._actTag then
a:hidenAct()
end
end
function getClickOutSideBegainEffectId(a)return 458 end
function _btnLogHandler(a)
local b=g.mainData.trialRoadData:trialRoadIsOpen(true)
if not b then return end
local c=g.mainData.trialRoadData:getTrialRoadState()
if c==g.trialRoadConst.TRIALROAD_REST then
g.alertSuspend:showAlert(lang("translate_2516"))
return
end
g.moduleManager.open(g.panelNameConst.trialRoadLogPanel)
end
function _creatEventTb(a)
local b={}
b.Button_zhanji=function()a:_btnLogHandler()end
b.Button_rank=function()g.moduleManager.open(g.panelNameConst.trialRoadRankPanel)end
b.Button_liucheng=function()g.moduleManager.open(g.panelNameConst.trialRoadRewardPreviewPanel)end
b.Button_explain=function()g.moduleManager.open(g.panelNameConst.introductionPanel,67)end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_zhanji=2
b.Button_rank=48
b.Button_liucheng=2
b.Button_explain=2
return b
end end)
_R("game/modules/trialRoad/compnent/TrialRoadLogCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_TrialRoad_log_cell")
a:addChild(a.panel)
a.Label_time=a.panel:getUIByName("Label_time")
a.Label_content=a.panel:getUIByName("Label_content")
end
function setData(a,b,c)
a.data=b
a.index=c
local d=g.timeUtil:getDateByTime(a.data.time)
local e=d.min
if e<10 then
e="0"..e
end
a.Label_time:setText(string.format("[%s/%s %s:%s]",d.month,d.day,d.hour,e))
a.Label_content:setText("")
local f=a.data.name.."."..g.util:getServerNameById(a.data.serverId)
local h=lang("translate_2517")
local i="8d8d8d"
if a.data.fightResult then
h=lang("success")
i="bfa275"
end
local j=a.data.changeSocre
if a.data.changeSocre>0 then
j="+"..a.data.changeSocre
end
local k=lang("translate_2518")
if a.data.curDanReocrd then
k=lang("translate_2519")
local l=lang("translate_2520")
if a.data.fightResult then
l=lang("translate_2521")
end
k=string.format(k,i,l,a.data.totalSocre,i,l,a.data.curDanReocrd.dan_grading)
else
k=string.format(k,f,i,h,j,a.data.totalSocre)
end
local m=a.Label_content:getSize()
local n,o=g.richTextUtil:hypertextToTable(k)
if a.Label_richText then
a.Label_richText:removeFromParentAndCleanup(true)
a.Label_richText=nil
end
a.Label_richText=g.richTextUtil:createRichTextFromTable(n,m,{fontSize=24})
a.Label_richText:setAnchorPoint(CCPoint(0,1))
a.Label_richText:setPosition(ccp(a.Label_content:getPosition()))
a.Label_content:setText("")
a.Label_content:getParent():addChild(a.Label_richText)
end end)
_R("game/modules/trialRoad/compnent/TrialRoadMapCompnent",function(...) module(...,_SU"BaseUI",_PS)TrialRoadEnemySprite=_RM"trialRoad.compnent.TrialRoadEnemySprite"TrialRoadPlayerSprite=_RM"trialRoad.compnent.TrialRoadPlayerSprite"TrialRoadProxy=_RM"trialRoad.TrialRoadProxy"
_B(_M,"createInstance",239)
function dispose(a)a:removeNote()if a._playerSprite then a._playerSprite:dispose()a.Panel_player:removeAllChildrenWithCleanup(true)a._playerSprite=nil end super.dispose(a)end
function addNote(a)regNotification(g.noteConst.NOTE_TRIALROAD_FIGHT_OVER,a._noteFightOverHandler,a)end
function removeNote(a)removeNotification(g.noteConst.NOTE_TRIALROAD_FIGHT_OVER,a)end
function ctor(a)super.ctor(a)a._proxy=TrialRoadProxy:ins()a:_initLayout()a:addNote()end
function _initLayout(a)a.panel=g.baseJsonUI:new"UI_TrialRoad_main_cell"a:addChild(a.panel)a.Panel_player=a.panel:getUIByName"Panel_0_0"a.Panel_mask=a.panel:getUIByName"Panel_mask"a.Panel_mask:setVisible(false)end
function freshCompnent(a,b)a:_freshPlayerSprite()a:_freshHeroItems(b)end
function freshAndCheckAct(a,b)a.Panel_mask:setVisible(true)a:_checkEnemyMoving(function()a:_checkEnemyAdding(function()a:_freshHeroItems()a.Panel_mask:setVisible(false)if b then b()end end)end)end
function _freshHeroItems(a,b)a:_cleanHeroItems()a._roadPosMap=g.mainData.trialRoadData:getRoadMap()a._heroSprites={}for c,d in pairs(a._roadPosMap)do if a._heroSprites[c]==nil then a._heroSprites[c]={}end for e,f in pairs(d)do local h=f.heroDto if h then local i=a.panel:getUIByName("Panel_"..c.."_"..e)local j=TrialRoadEnemySprite:new()j:setData(h)i:addChild(j)a._heroSprites[c][e]=j if b then j:showBeAddMotion()end end end end end
function _freshPlayerSprite(a)if a._playerSprite then a._playerSprite:dispose()a.Panel_player:removeAllChildrenWithCleanup(true)a._playerSprite=nil end a._playerSprite=TrialRoadPlayerSprite:new()a.Panel_player:addChild(a._playerSprite)end
function _cleanHeroItems(a)if a._heroSprites==nil then return end for b,c in pairs(a._heroSprites)do for d,e in pairs(c)do e:dispose()local f=a.panel:getUIByName("Panel_"..b.."_"..d)f:removeAllChildrenWithCleanup(true)end end a._heroSprites=nil a.Panel_mask:setVisible(false)end
function _checkEnemyMoving(a,b)local c=0 local d=g.trialRoadConst.getTotalNum()local e=function()c=c+1 if c==d then if b then b()end end end for f=1,g.trialRoadConst.TRIALROAD_NUM do for h=1,g.trialRoadConst.TRIALROAD_POSNUM do a:_enemyPlayMoveAct(f,h,e)end end end
function _enemyPlayMoveAct(a,b,c,d)local e if a._heroSprites[b]then e=a._heroSprites[b][c]end if e==nil then if d then d()end return end local f=a._roadPosMap[b][c]local h=e:getHeroDto()if f.playState==g.trialRoadConst.TRIALROAD_ENEMY_STATE_MOVE or f.playState==g.trialRoadConst.TRIALROAD_ENEMY_STATE_MOVEDEAD or f.playState==g.trialRoadConst.TRIALROAD_ENEMY_STATE_MOVE_ADD then local i=a.panel:getUIByName("Panel_"..b.."_"..c)local j,k=f.playerMovePos.road,f.playerMovePos.pos if k<0 then return end local l=a.panel:getUIByName("Panel_"..j.."_"..k)local m=l:convertToWorldSpace(ccp(0,0))local n=i:convertToNodeSpace(m)local o=function()if k==0 or f.playState==g.trialRoadConst.TRIALROAD_ENEMY_STATE_MOVEDEAD then a:_enemySpriteTouchDead(e)a._heroSprites[b][c]=nil a._playerSprite:playLoseHpAct(d)else if d then d()end end end a:_moveAct(e,n,o)elseif f.playState==g.trialRoadConst.TRIALROAD_ENEMY_STATE_DEAD then if d then d()end else if d then d()end return end end
function _moveAct(a,b,c,d)local e=CCArray:create()e:addObject(CCMoveTo:create(2/60,c))e:addObject(CCCallFunc:create(function()if d then d()end end))b:runAction(CCSequence:create(e))end
function _checkEnemyAdding(a,b)local c=0 local d=g.trialRoadConst.getTotalNum()local e=function()c=c+1 if c==d then if b then b()end end end for f=1,g.trialRoadConst.TRIALROAD_NUM do for h=1,g.trialRoadConst.TRIALROAD_POSNUM do a:_enemyPlayAddAct(f,h,e)end end end
function _enemyPlayAddAct(a,b,c,d)local e=a._roadPosMap[b]or{}local f=e[c]if f==nil then if d then d()end return end local h=f.extraHeroDto if h==nil then if d then d()end return end local i=a.panel:getUIByName("Panel_"..b.."_"..c)local j=TrialRoadEnemySprite:new()j:setData(h)i:addChild(j)if a._heroSprites[b]==nil then a._heroSprites[b]={}end a._heroSprites[b][c]=j if f.playState==g.trialRoadConst.TRIALROAD_ENEMY_STATE_ADD or f.playState==g.trialRoadConst.TRIALROAD_ENEMY_STATE_MOVE_ADD then a:_playAddEffect(j,function()if d then d()end end)elseif f.playState==g.trialRoadConst.TRIALROAD_ENEMY_STATE_ADDMOVE then local k,l=f.playerMovePos.road,f.playerMovePos.pos if l<0 then return end local m=a.panel:getUIByName("Panel_"..k.."_"..l)local n=m:convertToWorldSpace(ccp(0,0))local o=i:convertToNodeSpace(n)a:_playAddEffect(j,function()a:_moveAct(j,o,d)end)end end
function _playAddEffect(a,b,c)if b==nil then return end b:showBeAddMotion(c)end
function _enemySpriteTouchDead(a,b)b:showDisappera(function()b:removeFromParentAndCleanup(true)b=nil end)end
function _removeTargetSprite(a,b,c)local d=a._heroSprites[b][c]if d then d:removeFromParentAndCleanup(true)a._heroSprites[b][c]=nil end end
function _noteFightOverHandler(a,b)local c=b.data local d=c.enemyDto local e=d.roadId local f=d.pos local g=a._heroSprites[e][f]local h=function()a._proxy:checkEnterAutoFight()end if g then g:showDisappera(function()g:removeFromParentAndCleanup(true)a._heroSprites[e][f]=nil a:freshAndCheckAct(h)end)else a:freshAndCheckAct(h)end end
function test(a)a._playerSprite:_heroSpritePlayLoseHpAct()end end)
_R("game/modules/trialRoad/compnent/TrialRoadPlayerSprite",function()return function(...)
module(...,seeall("ui.BaseUI"),package.seeall)
function createInstance(self)return Layout:create()end
function dispose(self)g.mainData.userdata:unbindSetter("fc",self)self:_removeHeroView()self:_clearHeroRes()
super.dispose(self)end function ctor(self)super.ctor(self)self:_initLayout()self:setData()g.mainData.userdata:bindSetter("fc",self._fcChange,self)
end function _initLayout(self)self.panel=g.baseJsonUI:new("UI_TrialRoad_main_player_cell")self:addChild(self.panel)
self.panel:addEvent(self:_creatEventTb())self.panel:addTouchBeginSoundMap(self:_creatEventSoundTb())self.Label_name=self.panel:getUIByName("Label_name")
self.Label_power=self.panel:getUIByName("Label_zhanli")self.Panel_hero=self.panel:getUIByName("Panel_position")
end function setData(self)self.Label_name:setText(g.mainData.userdata.uname.."."..g.util:getServerNameById(g.mainData.userdata.server_id))
local record=g.databaseManager.heroReader:getRowById(g.mainData.userdata.utid)self.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(record.init_quality)))
self.Label_power:setText(g.mainData.userdata.fc)self:_addHeroView()self:freshLife()end
function _fcChange(self)self.Label_power:setText(g.mainData.userdata.fc)end
function freshLife(self)self._lifeHpTb={}local maxNum=g.databaseManager.trialRoadConfigReader:getDbByKey("life")
for i=1,maxNum do local node=self.panel:getUIByName("Image_life"..i)if i<=g.mainData.trialRoadData.hp then
g.util:shader(node,0)table.insert(self._lifeHpTb,{hpNode=node,actTag=false})else g.util:shader(node,1)end
end end function _addHeroView(self)local t_data=g.databaseManager.heroReader:getInfoById(g.mainData.userdata.utid)
local dress_id=tonumber(g.mainData.userdata.dress_id)local record=(dress_id and dress_id>0)and g.databaseManager.fashionReader:getRowById(dress_id)or nil
local montionId=(record and record["model"]and record["model"][t_data.sex])or t_data.motion_id if self._showMontionId and self._showMontionId==montionId then return end
self:_removeHeroView()self:_loadHeroRes(montionId)local data={type=g.modelConst.MT_NPC,motion_id=montionId,npcData={}}
self.armature=g.actionDisplayManager:creatActionSprite(data)self.armature:setScale(0.6)self.Panel_hero:addNode(self.armature)
end function _removeHeroView(self)if(self.armature)then if self.armature.class_name=="LihuiSprite"then
self.armature:dispose()end if self.armature:getParent()then self.armature:removeFromParentAndCleanup(true)
end self.armature=nil end end
function _loadHeroRes(self,id)self._loadMotionMap=self._loadMotionMap or{}if(self._loadMotionMap[id]==nil)then
g.assetManager:loadRoleRes(id)self._loadMotionMap[id]=true end end
function _clearHeroRes(self)self._loadMotionMap=self._loadMotionMap or{}for id,_ in pairs(self._loadMotionMap)do
g.assetManager:removeHeroRes(id)end end
function playLoseHpAct(self,endCallBack)if next(self._lifeHpTb)==nil then if endCallBack then endCallBack()end
return end local leng=#self._lifeHpTb local targetHpNode=nil for i=leng,1,-1 do local temp=self._lifeHpTb[i]
if not temp.actTag then targetHpNode=temp.hpNode temp.actTag=true break end end if targetHpNode then
targetHpNode:setOpacity(0)local arr=CCArray:create()arr:addObject(CCFadeTo:create(30/60,255))arr:addObject(CCFadeTo:create(30/60,0))
arr:addObject(CCFadeTo:create(30/60,255))arr:addObject(CCFadeTo:create(30/60,0))arr:addObject(CCCallFunc:create(function()
g.util:shader(targetHpNode,1)targetHpNode:setOpacity(255)if endCallBack then endCallBack()end end))
targetHpNode:runAction(CCSequence:create(arr))self:_heroSpritePlayLoseHpAct()else if endCallBack then endCallBack()end
end end function _heroSpritePlayLoseHpAct(self)if self._heroSpriteActTag then return end self._heroSpriteActTag=true
self.armature:setColor(ccc3(255,165,178))local arr=CCArray:create()local time=10 arr:addObject(CCCallFunc:create(function()
self.armature:setColor(ccc3(255,65,90))Logger.showTrace("=================1")end))arr:addObject(CCDelayTime:create(time/60))
arr:addObject(CCCallFunc:create(function()self.armature:setColor(ccc3(255,0,35))Logger.showTrace("=================2")
end))arr:addObject(CCDelayTime:create(time/60))arr:addObject(CCCallFunc:create(function()self.armature:setColor(ccc3(255,65,90))
Logger.showTrace("=================3")end))arr:addObject(CCDelayTime:create(time/60))arr:addObject(CCCallFunc:create(function()
self.armature:setColor(ccc3(255,165,178))Logger.showTrace("=================4")end))arr:addObject(CCDelayTime:create(time/60))
arr:addObject(CCCallFunc:create(function()self.armature:setColor(ccc3(255,255,255))Logger.showTrace("=================5")
end))arr:addObject(CCDelayTime:create(time/60))arr:addObject(CCCallFunc:create(function()self.armature:setColor(ccc3(255,165,178))
Logger.showTrace("=================6")end))arr:addObject(CCDelayTime:create(time/60))arr:addObject(CCCallFunc:create(function()
self.armature:setColor(ccc3(255,65,90))Logger.showTrace("=================7")end))arr:addObject(CCDelayTime:create(time/60))
arr:addObject(CCCallFunc:create(function()self.armature:setColor(ccc3(255,0,35))Logger.showTrace("=================8")
end))arr:addObject(CCDelayTime:create(time/60))arr:addObject(CCCallFunc:create(function()self.armature:setColor(ccc3(255,65,90))
Logger.showTrace("=================9")end))arr:addObject(CCDelayTime:create(time/60))arr:addObject(CCCallFunc:create(function()
self.armature:setColor(ccc3(255,165,178))Logger.showTrace("=================10")end))arr:addObject(CCDelayTime:create(time/60))
arr:addObject(CCCallFunc:create(function()self.armature:setColor(ccc3(255,255,255))self._heroSpriteActTag=false
Logger.showTrace("=================11")end))self.armature:runAction(CCSequence:create(arr))end
function _btnClinckHeroHandler(self)end
function _creatEventTb(self)local t={}return t end
function _creatEventSoundTb(self)local t={}return t end
end end,true)
_R("game/modules/trialRoad/compnent/TrialRoadRankCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
TrialRoadProxy=_RM"trialRoad.TrialRoadProxy"
_B(_M,"ctor",2399)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_TrialRoad_rank")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_name=a.panel:getUIByName("Label_name")
a.Image_choose=a.panel:getUIByName("Image_choose")
a.Image_choose:setVisible(false)
a.Image_iconBg=a.panel:getUIByName("Image_iconBg")
a.Label_rank_number=a.panel:getUIByName("Label_ranking")
a.Image_ranking=a.panel:getUIByName("Image_ranking")
a.Image_lvBg=a.panel:getUIByName("Image_lvBg")
a.Label_integral=a.panel:getUIByName("Label_integral")
a.Image_dan_grading=a.panel:getUIByName("Image_dan_grading")
a.Label_dan_grading=a.panel:getUIByName("Label_dan_grading")
a.Panel_zhanli=a.panel:getUIByName("Panel_zhanli")
a.powerNum=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.Panel_zhanli:addChild(a.powerNum)
end
function setData(a,b,c)
a.rankDto=b
a.index=c
a.Label_name:setText(a.rankDto.name.."."..g.util:getServerNameById(a.rankDto.serverId))
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.rankDto.quality)))
a.Label_integral:setText(a.rankDto.score)
a.Label_rank_number:setText(a.rankDto.rank)
a.powerNum:setText(a.rankDto.power)
local d=g.databaseManager.trialRoadIntegralReader:getRowByIntegral(a.rankDto.score)
a.Label_dan_grading:setText(d.dan_grading)
a.Image_dan_grading:loadTexture(string.format("%s%s.png",g.resPathConst.trialRoad,d.resource_di))
if a.rankDto.rank<=3 then
a.Image_lvBg:setVisible(false)
a.Label_rank_number:setVisible(false)
a.Image_ranking:setVisible(true)
a.Image_ranking:loadTexture(string.format("%spublic_icon_rank%s.png",g.resPathConst.PublicSourceIcon,a.rankDto.rank))
else
a.Image_lvBg:setVisible(a.rankDto.rank<11)
a.Label_rank_number:setVisible(true)
a.Image_ranking:setVisible(false)
end
local e=HeadIcon:new()
local f={}
f.utid=a.rankDto.heroId
f.size=80
f.quality=a.rankDto.quality
f.fashionId=a.rankDto.dressId
e:setData(f)
a.Image_iconBg:addChild(e)
end
function _creatEventTb(a)
local b={}
b.Image_iconBg=function()a._proxy:openBattleFormation(a.rankDto.serverId,a.rankDto.pid)end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Image_iconBg=2
return b
end end)
_R("game/modules/trialRoad/compnent/TrialRoadRewardPreviewcell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TrialRoasRewardItemCell=_RM"trialRoad.compnent.TrialRoasRewardItemCell"
function dispose(a)a._listView:dispose(a)super.dispose(a)end
_B(_M,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_TrialRoad_rankPreview_cell")
a:addChild(a.panel)
a.Label_rank=a.panel:getUIByName("Label_rank")
a.ListView_rewards=a.panel:getUIByName("ListView_rewards")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.ListView_rewards,TrialRoasRewardItemCell,100,0,1,100,0)
end
function setData(a,b,c)
a._data=b
a._index=c
local d=a._data.record.rank
if d[1]==d[2]then
a.Label_rank:setText(string.format(lang("armRecuit_5"),d[1]))
else
a.Label_rank:setText(string.format(lang("world_team_4"),d[1],d[2]))
end
local e=g.mainData.userdata.level
local f=nil
local h=nil
for i,j in pairs(a._data.record.task_level)do
if e<=j[2]then
f=j[1]
break
end
end
if f then
h=a._data.record["reward"..f]
else
h={}
end
a._listView:resetData(h)
end end)
_R("game/modules/trialRoad/compnent/TrialRoadSmalItemIcon",function(...) module(...,_SU"BaseUI",_PS)
TrialRoadProxy=_RM"trialRoad.TrialRoadProxy"
_B(_M,"createInstance",239,"dispose",224,"ctor",2399)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_TrialRoad_task_reward")
a:addChild(a.panel)
a.Panel_item=a.panel:getUIByName("Panel_item")
a.Label_itemNum=a.panel:getUIByName("Label_itemNum")
end
function setData(a,b)
a.Panel_item:removeAllChildrenWithCleanup(true)
local c=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_1,false)
c:setBgVisible(false)
a.Panel_item:addChild(c)
c:setPosition(ccp(-25,-25))
a.Label_itemNum:setText(b[3])
end end)
_R("game/modules/trialRoad/compnent/TrialRoadTaskCell",function(...) module(...,_SU"BaseListViewCell",_PS)
TrialRoadProxy=_RM"trialRoad.TrialRoadProxy"
TrialRoadSmalItemIcon=_RM"trialRoad.compnent.TrialRoadSmalItemIcon"
_B(_M,"ctor",2399)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_TrialRoad_task_cell")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_progress_num=a.panel:getUIByName("Label_progress_num")
a.Button_get=a.panel:getUIByName("Button_get")
a.Image_gotten=a.panel:getUIByName("Image_gotten")
a.Panel_position=a.panel:getUIByName("Panel_position")
a.Panel_reward=a.panel:getUIByName("Panel_reward")
end
function setData(a,b,c)
a.taskDto=b
a.index=c
a.Label_name:setText(a.taskDto.record.name)
a.Label_progress_num:setText("("..a.taskDto:getHasTargetNum().."/"..a.taskDto.record.num..")")
a.Image_gotten:setVisible(false)
a.Button_get:setVisible(false)
if a.taskDto:isGetReward()then
a.Image_gotten:setVisible(true)
else
a.Button_get:setVisible(true)
if a.taskDto:getHasTargetNum()>=a.taskDto.record.num then
a.Button_get:setTouchEnabled(true)
g.util:shader(a.Button_get,0)
else
g.util:shader(a.Button_get,1)
a.Button_get:setTouchEnabled(false)
end
end
a.Panel_position:removeAllChildrenWithCleanup(true)
a.itemIcon=nil
local d=a.taskDto:getShowIconDataLimitLevel()
if d then
a.itemIcon=g.priceIconFactory:createIconByTable(d,g.priceTypeConst.TYPE_7,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
end
if a.itemIcon then
a.Panel_position:addChild(a.itemIcon)
end
local e=a.taskDto:getRewardDataList()
a.Panel_reward:removeAllChildrenWithCleanup(true)
local f=a.Panel_reward:getSize()
local h=50
local i=80
local j=(f.width-(#e*i+(#e-1)*h))/2
local k=0
for l,m in pairs(e)do
local n=TrialRoadSmalItemIcon:new()
a.Panel_reward:addChild(n)
n:setData(m)
n:setPosition(ccp(j,k))
j=j+i+h
end
end
function _btnGetHandler(a)
if a.taskDto:getHasTargetNum()<a.taskDto.record.num then
g.alertSuspend:showAlert(lang("translate_2522"))
return
end
a._proxy:csGetTaskReward(a.taskDto,function()
a.Image_gotten:setVisible(true)
a.Button_get:setVisible(false)
end)
end
function _creatEventTb(a)
local b={}
b.Button_get=function()a:_btnGetHandler()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_get=2
return b
end end)
_A("game/modules/trialRoad/compnent/TrialRoasRewardItemCell","game/modules/chickenCity/compnent/ChickenCityRewardIconCell")
_R("game/modules/trialRoad/panel/TrialRoadDanChangePanel",function(...) module(...,_SU"BasePanel",_PS)
TrialRoadDanUpSprite=_RM"trialRoad.compnent.TrialRoadDanUpSprite"
TrialRoadDanDownSprite=_RM"trialRoad.compnent.TrialRoadDanDownSprite"
function getName(a)return g.panelNameConst.trialRoadDanChangePanel end
_B(_M,"dispose",224)
function ctor(a,b,c)
super.ctor(a,b)
a._danChangeInfo=c
a:_initLayout()
a:_initPanel()
end
function _initLayout(a)
a.Layer_bg=Layout:create()
a.Layer_bg:setSize(g.config.designSize)
g.selfAdaptationBgUtil.setLayoutScaleX(a.Layer_bg)
a.Layer_bg:setBackGroundColorType(LAYOUT_COLOR_SOLID)
a.Layer_bg:setBackGroundColor(ccc3(0,0,0))
a.Layer_bg:setBackGroundColorOpacity(255*0.5)
local b=CCArray:create()
a.Layer_bg:setOpacity(0)
b:addObject(CCFadeTo:create(10/60,255*0.5))
b:addObject(CCDelayTime:create(74/60))
b:addObject(CCCallFunc:create(function()
a:setOutSideClose(true,true,true)
end))
a.Layer_bg:runAction(CCSequence:create(b))
a:addChild(a.Layer_bg)
end
function _initPanel(a)
if a._danChangeInfo.beforeScore<a._danChangeInfo.afterScore then
a._changeSprite=TrialRoadDanUpSprite:new(a._danChangeInfo)
else
a._changeSprite=TrialRoadDanDownSprite:new(a._danChangeInfo)
end
a:addChild(a._changeSprite)
end
_B(_M,"_danDown",2,"_danUp",2) end)
_R("game/modules/trialRoad/panel/TrialRoadEndPanel",function(...) module(...,_SU"BasePanel",_PS)
TrialRoadFunctionCompnent=_RM"trialRoad.compnent.TrialRoadFunctionCompnent"
function getName(a)return g.panelNameConst.trialRoadEndPanel end
function getBgMusicId(a)return 120039 end
function dispose(a)
g.timerManager:removeTimer(a._trrigeTimer)
a._trrigeTimer=nil
if a._funCompnet then a._funCompnet:dispose()end
super.dispose(a)
end
function ctor(a)
super.ctor(a)
a:_initLayout()
a:_initPanel()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_TrialRoad_main_end")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_endDes=a.panel:getUIByName("Label_endDes")
a.Label_jifen=a.panel:getUIByName("Label_jifen")
a.Image_dan_grading=a.panel:getUIByName("Image_dan_grading")
a.Label_dan_grading=a.panel:getUIByName("Label_dan_grading")
a.Panel_map=a.panel:getUIByName("Panel_map")
a.Label_time=a.panel:getUIByName("Label_time")
a.Label_endDes=a.panel:getUIByName("Label_endDes")
end
function _initPanel(a)
a.Label_jifen:setText(g.mainData.trialRoadData:getPointCount())
local b=g.mainData.trialRoadData:getCurDanRecord()
a.Label_dan_grading:setText(b.dan_grading)
a.Image_dan_grading:loadTexture(string.format("%s%s.png",g.resPathConst.trialRoad,b.resource_di))
a:_addTrrigerTimer()
end
function _addTrrigerTimer(a)
if a._trrigeTimer then return end
local b=g.mainData.trialRoadData:getRestFnishTime()
local c=b-g.timeManager:getServerTime()+5
if c<=0 then return end
a.Label_time:setText(g.timeUtil:getTimeStringLongTime(c))
local d=function()
c=c-1
a.Label_time:setText(g.timeUtil:getTimeStringLongTime(c))
end
local e=function()a:_trrigeTimeFinshHandler()end
a._trrigeTimer=g.timerManager:addTimer(1,d,e,c)
end
function _trrigeTimeFinshHandler(a)
g.timerManager:removeTimer(a._trrigeTimer)
a._trrigeTimer=nil
a:close()
g.moduleManager.close(g.panelNameConst.trialRoadRankPanel)
g.moduleManager.close(g.panelNameConst.trialRoadFunctionCompnent)
g.moduleManager.close(g.panelNameConst.trialRoadLogPanel)
g.moduleManager.close(g.panelNameConst.trialRoadRewardPreviewPanel)
g.moduleManager.close(g.panelNameConst.introductionPanel)
g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TRIALROAD)
end
_B(_M,"_btnFuncHandler",1184)
function _creatEventTb(a)
local b={}
b.Button_return=function()a:close()end
b.Button_function=function()a:_btnFuncHandler()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_return=4
b.Button_function=2
return b
end end)
_R("game/modules/trialRoad/panel/TrialRoadHeroInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
HeadIcon=_RU"headIcon.headIcon"
TrialRoadProxy=_RM"trialRoad.TrialRoadProxy"
function getName(a)return g.panelNameConst.trialRoadHeroInfoPanel end
function dispose(a)
if a._iconTb then
for b,c in pairs(a._iconTb)do
c:dispose()
end
end
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a,b)
a._proxy=TrialRoadProxy:ins()
a._heroDto=c.heroDto
a:_initLayout()
a:_initPanel()
a:setOutSideClose(true)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_TrialRoad_enemyMessage")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_lv=a.panel:getUIByName("Label_lv")
a.Label_sever=a.panel:getUIByName("Label_sever")
a.Panel_fighting=a.panel:getUIByName("Panel_fighting")
a.Label_power=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.Panel_fighting:addChild(a.Label_power)
a.Panel_heroPosition=a.panel:getUIByName("Panel_heroPosition")
a.Label_reward2=a.panel:getUIByName("Label_reward2")
end
function _initPanel(a)
a.Label_name:setText(a._heroDto.name)
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._heroDto.quality)))
a.Label_lv:setText(a._heroDto.level)
a.Label_sever:setText(g.util:getServerNameById(a._heroDto.serverId))
a.Label_power:setText(a._heroDto.power)
a._iconTb={}
local b=HeadIcon:new()
local c={}
c.utid=a._heroDto.heroId
c.size=120
c.quality=g.databaseManager.heroReader:getRowById(c.utid).init_quality
c.fashionId=a._heroDto.dressId
b:setData(c)
a.Panel_heroPosition:addChild(b)
table.insert(a._iconTb,b)
a:_setBattleInfo()
a.Label_reward2:setText(a._heroDto.fightIntegral)
end
function _setBattleInfo(a)
local b=a._heroDto:getBattleDatas()
local c=1
for d,e in pairs(b)do
if e.heroId~=a._heroDto.heroId then
local f=a.panel:getUIByName("Image_hero"..c)
f:setVisible(true)
local h=g.databaseManager.heroReader:getRowById(e.heroId)
a.panel:getUIByName("Label_heroName"..c):setText(h.name.."+"..e.level)
a.panel:getUIByName("Label_heroName"..c):setColor(ccc3(g.qualityColourConst.getColourByQualityId(h.init_quality)))
local i=a:_createHeroIconByHtid(e)
table.insert(a._iconTb,i)
f:addChild(i)
c=c+1
end
end
for j=c,5 do
local k=a.panel:getUIByName("Image_hero"..j)
k:setVisible(false)
end
end
function _createHeroIconByHtid(a,b,c)
c=c or 100
local d=BaseHeroIcon:new()
d:setHtid(b.heroId,c,a._heroDto:getHeadPicByHtid(b.heroId,b.dressId))
return d
end
function _btnChallengeHandler(a)
Logger.showTrace("========挑战！！！！")
a._proxy:csFight(a._heroDto,function()
a:close()
end)
end
function _creatEventTb(a)
local b={}
b.Button_challenge=function()a:_btnChallengeHandler()end
return b
end
_B(_M,"_creatEventSoundTb",1215) end)
_R("game/modules/trialRoad/panel/TrialRoadLogPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TrialRoadLogCell=_RM"trialRoad.compnent.TrialRoadLogCell"
TrialRoadReportProxy=_RM"trialRoad.TrialRoadReportProxy"
function getName(a)return g.panelNameConst.trialRoadLogPanel end
_B(_M,"dispose",224)
function ctor(a)
super.ctor(a)
a._proxy=TrialRoadReportProxy:ins()
a._proxy:csGetInfo(function()
a:_initLayout()
a:_initPanel()
a:setOutSideClose(true)
end)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_TrialRoad_log")
a:addWidget(a.panel)
a.ListView_reward=a.panel:getUIByName("ListView_reward")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.ListView_reward,TrialRoadLogCell,80,5,1,180,0)
end
function _initPanel(a)local b=a._proxy:getDataList()a._listView:resetData(b)end
_B(_M,"_creatEventTb",533,"_creatEventSoundTb",533) end)
_R("game/modules/trialRoad/panel/TrialRoadRankPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TrialRoadRankCell=_RM"trialRoad.compnent.TrialRoadRankCell"
TrialRoadProxy=_RM"trialRoad.TrialRoadProxy"
HeadIcon=_RU"headIcon.headIcon"
function getName(a)return g.panelNameConst.trialRoadRankPanel end
function dispose(a)
a._listView:dispose()
if a._soundId then
AudioEngine.stopEffect(a._soundId)
end
super.dispose(a)
end
function ctor(a)
super.ctor(a)
a._proxy=TrialRoadProxy:ins()
a._proxy:csRank(g.trialRoadConst.TRIALROAD_RANK_LOCAL,function()
a:_initLayout()
a:_initPanel()
end)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_TrialRoad_rankMain")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.ListView_rankList=a.panel:getUIByName("ListView_rankList")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.ListView_rankList,TrialRoadRankCell,130,0,1,90,0)
a.Panel_hero=a.panel:getUIByName("Panel_hero")
a.Label_level=a.panel:getUIByName("Label_level")
a.Label_name=a.panel:getUIByName("Label_name")
a.Image_icon=a.panel:getUIByName("Image_icon")
a.Panel_fightNum=a.panel:getUIByName("Panel_fightNum")
a.Label_Power=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.Panel_fightNum:addChild(a.Label_Power)
a.Label_myName=a.panel:getUIByName("Label_myName")
a.myRank=g.baseNumberImage:new(g.numberImageConst.LV_BIG_TYPE,-2)
a.myRank:setScale(0.6)
a.myRank:setAnchorPoint(0.5,0)
a.myRank:setPosition(ccp(50,4))
a.panel:getUIByName("Panel_rankNumber"):addChild(a.myRank)
a.Image_word_ming=a.panel:getUIByName("Image_word_ming")
a.Image_weishangbang=a.panel:getUIByName("Image_weishangbang")
a.Label_number=a.panel:getUIByName("Label_number")
a.Image_myIcon=a.panel:getUIByName("Image_myIcon")
a.Label_integral=a.panel:getUIByName("Label_integral")
a.Label_dan_grading=a.panel:getUIByName("Label_dan_grading")
a.Image_dan_grading=a.panel:getUIByName("Image_dan_grading")
a._tabs={
[g.trialRoadConst.TRIALROAD_RANK_FIGHT]=a.panel:getUIByName("Button_zhanqu")
}
a.Panel_show=a.panel:getUIByName("Panel_show")
end
function _initPanel(a)a:_btnRankHandler(g.trialRoadConst.TRIALROAD_RANK_FIGHT)end
function _freshMyRankInfo(a)
a.Label_myName:setText(g.mainData.userdata.uname.."."..g.util:getServerNameById(g.mainData.userdata.server_id))
local b=g.databaseManager.heroReader:getRowById(g.mainData.userdata.utid)
a.Label_myName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.init_quality)))
a.Label_number:setText(g.mainData.userdata.fc)
a.Label_integral:setText(g.mainData.trialRoadData:getPointCount())
local c=g.mainData.trialRoadData:getCurDanRecord()
a.Label_dan_grading:setText(c.dan_grading)
a.Image_dan_grading:loadTexture(string.format("%s%s.png",g.resPathConst.trialRoad,c.resource_di))
if g.mainData.trialRoadData.myRank==0 then
a.Image_weishangbang:setVisible(true)
a.Image_word_ming:setVisible(false)
else
a.Image_word_ming:setVisible(true)
a.Image_weishangbang:setVisible(false)
a.myRank:setText(g.mainData.trialRoadData.myRank)
end
if a.headImage==nil then
a.headImage=HeadIcon:new()
local d={
utid=g.mainData.userdata.utid,
size=80,
quality=g.databaseManager.heroReader:getRowById(g.mainData.userdata.utid).init_quality,
fashionId=g.mainData.userdata.dress_id,
}
a.headImage:setData(d)
a.Image_myIcon:addChild(a.headImage)
end
end
function _freshNumOneInfo(a)
local b=a.dataList[1]
if b==nil then a.Panel_show:setVisible(false)return end
a.Panel_show:setVisible(true)
a.Label_name:setText(b.name.."."..g.util:getServerNameById(b.serverId))
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))
a.Label_level:setText("LV."..b.level)
a.Label_Power:setText(b.power)
local c=HeadIcon:new()
local d={
utid=b.heroId,
size=80,
quality=b.quality,
fashionId=b.dressId
}
c:setData(d)
a.Image_icon:removeAllChildren()
a.Image_icon:addChild(c)
a.Panel_hero:removeAllChildren()
a.spine=nil
local e=b:getLiHuiId()
a.spine=g.spineSpriteManager:getLihuiSprite(e)
a.Panel_hero:addChild(a.spine)
a.spine:setBgVisible(true)
a.spine:setScale(0.8)
a.spine:getSprite():playAnimation(g.spineConst.LIHUI,true)
if a._soundId then
AudioEngine.stopEffect(a._soundId)
end
local f=b:getDefaultSound()
if f then
a._soundId=AudioEngine.playEffectByID(f)
end
end
function _freshRankInfo(a)
a.dataList=g.mainData.trialRoadData:getRankData()
a._listView:resetData(a.dataList)
end
function _btnRankHandler(a,b)
if a._selectRankType and a._selectRankType==b then return end
local c=nil
if a._selectRankType then
c=a._tabs[a._selectRankType]
end
if c then
c:setBright(true)
c:setTouchEnabled(true)
end
a._selectRankType=b
c=a._tabs[a._selectRankType]
c:setBright(false)
c:setTouchEnabled(false)
a:_freshRankInfo()
a:_freshMyRankInfo()
a:_freshNumOneInfo()
end
function _creatEventTb(a)
local b={}
b.Button_back=function()a:close()end
b.Button_zhanqu=function()a:_btnRankHandler(g.trialRoadConst.TRIALROAD_RANK_FIGHT)end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_back=2
return b
end end)
_R("game/modules/trialRoad/panel/TrialRoadRewardPreviewPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TrialRoadRewardPreviewcell=_RM"trialRoad.compnent.TrialRoadRewardPreviewcell"
TrialRoadProxy=_RM"trialRoad.TrialRoadProxy"
function getName(a)return g.panelNameConst.trialRoadRewardPreviewPanel end
_B(_M,"dispose",1270)
function ctor(a)
super.ctor(a)
a._proxy=TrialRoadProxy:ins()
a:_initLayout()
a:_initPanel()
a:setOutSideClose(true)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_TrialRoad_rankPreview")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.ListView_show=a.panel:getUIByName("ListView_show")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.ListView_show,TrialRoadRewardPreviewcell,180,0,1,162,0)
a._btns={
[g.trialRoadConst.TRIALROAD_REWARD_FIGHT]=a.panel:getUIByName("Button_title")
}
end
function _initPanel(a)a:_btnHandler(g.trialRoadConst.TRIALROAD_REWARD_FIGHT)end
function _btnHandler(a,b)
if a._rewardType and a._rewardType==b then return end
if a._rewardType then
local c=a._btns[a._rewardType]
c:setBright(true)
c:setTouchEnabled(true)
end
a._rewardType=b
btn=a._btns[a._rewardType]
btn:setBright(false)
btn:setTouchEnabled(false)
local d=a._proxy:getRewardDatasByType(a._rewardType)
a._listView:resetData(d)
end
function _creatEventTb(a)
local b={}
b.Button_title=function()a:_btnHandler(g.trialRoadConst.TRIALROAD_REWARD_FIGHT)end
return b
end
_B(_M,"_creatEventSoundTb",533) end)
_R("game/modules/trialRoad/panel/TrialRoadTaskPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TrialRoadTaskCell=_RM"trialRoad.compnent.TrialRoadTaskCell"
TrialRoadProxy=_RM"trialRoad.TrialRoadProxy"
function getName(a)return g.panelNameConst.trialRoadTaskPanel end
function dispose(a)
a._listView:dispose()
a:removeNote()
super.dispose(a)
end
function addNote(a)
regNotification(g.noteConst.NOTE_TRIALROAD_RED_CHANGE,a._freshRed,a)
regNotification(g.noteConst.NOTE_TRIALROAD_GETREWARD_SUCCESS,a._getRewardSuccessHandler,a)
regNotification(g.noteConst.NOTE_TRIALROAD_DAY0_FRESH,a._notefay0FreshHandler,a)
end
function removeNote(a)
removeNotification(g.noteConst.NOTE_TRIALROAD_RED_CHANGE,a)
removeNotification(g.noteConst.NOTE_TRIALROAD_GETREWARD_SUCCESS,a)
removeNotification(g.noteConst.NOTE_TRIALROAD_DAY0_FRESH,a)
end
function ctor(a,b)super.ctor(a,b)a._proxy=TrialRoadProxy:ins()end
function showFinished(a)
a:_initLayout()
a:_initPanel()
a:addNote()
a:setOutSideClose(true)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_TrialRoad_task")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.ListView_reward=a.panel:getUIByName("ListView_reward")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.ListView_reward,TrialRoadTaskCell,155,10,1,90,0)
a._btns={
a.panel:getUIByName("Button_tab1"),
a.panel:getUIByName("Button_tab2"),
a.panel:getUIByName("Button_tab3")
}
a.Image_tab1_red=a.panel:getUIByName("Image_tab1_red")
a.Image_tab2_red=a.panel:getUIByName("Image_tab2_red")
a.Image_tab3_red=a.panel:getUIByName("Image_tab3_red")
a.Label_des2=a.panel:getUIByName("Label_des2")
a.desc={
{lang("translate_2508"),lang("ui_509")},
{lang("translate_2509"),lang("translate_1002")},
lang("translate_2510")
}
a.Label_integralDes=a.panel:getUIByName("Label_integralDes")
a.Label_integral=a.panel:getUIByName("Label_integral")
end
function _initPanel(a)a:_btnTabHandler(1)a:_freshRed()end
function _freshRed(a)
g.trialRoadRedTree:freshUIState(a.Image_tab1_red,g.redDotNodeConst.RED_TRIALROAD_DAY_REWARD,g.redDotNodeConst.REDDOT_TYPE_NORMAL)
g.trialRoadRedTree:freshUIState(a.Image_tab2_red,g.redDotNodeConst.RED_TRIALROAD_SAIJI_REWARD,g.redDotNodeConst.REDDOT_TYPE_NORMAL)
g.trialRoadRedTree:freshUIState(a.Image_tab3_red,g.redDotNodeConst.RED_TRIALROAD_DAN_REWARD,g.redDotNodeConst.REDDOT_TYPE_NORMAL)
end
function _getRewardSuccessHandler(a)
local b=a._proxy:getTaskDatasByType(a._selectIndex)
a._listView:resetData(b)
end
function _btnTabHandler(a,b)
if a._selectIndex and a._selectIndex==b then return end
if a._selectIndex then
local c=a._btns[a._selectIndex]
c:setBright(true)
c:setTouchEnabled(true)
end
a._selectIndex=b
btn=a._btns[a._selectIndex]
btn:setBright(false)
btn:setTouchEnabled(false)
a:_freshCruView()
end
function _freshCruView(a)
a.Label_des2:setText(a.desc[a._selectIndex][1])
if a.desc[a._selectIndex][2]then
a.Label_integral:setVisible(true)
a.Label_integralDes:setVisible(true)
a.Label_integralDes:setText(a.desc[a._selectIndex][2])
local b=g.mainData.trialRoadData:getTaskProDataByType(a._selectIndex)
a.Label_integral:setText(b.num)
else
a.Label_integral:setVisible(false)
a.Label_integralDes:setVisible(false)
end
local c=a._proxy:getTaskDatasByType(a._selectIndex)
a._listView:resetData(c)
end
function _notefay0FreshHandler(a)a:_freshCruView()a:_freshRed()end
function _creatEventTb(a)
local b={}
b.Button_tab1=function()a:_btnTabHandler(1)end
b.Button_tab2=function()a:_btnTabHandler(2)end
b.Button_tab3=function()a:_btnTabHandler(3)end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_tab1=5
b.Button_tab2=5
b.Button_tab3=5
return b
end end)
_R("game/modules/trialRoad/util/TrialRoadListener",function(...) module(...,seeall("lib.Class"),_PS)_ins=nil
_B(_M,"ins",951)
function openDanChangeListener(a)
if a._tagRegDanListener==true then return end
a._tagRegDanListener=true
a._danData={}
a:_freshDanData()
g.mainData.trialRoadData:bindSetter("score",a._scoreChangeHandler,a)
end
function _scoreChangeHandler(a)
if a._danData.score==g.mainData.trialRoadData.score then return end
local b=g.databaseManager.trialRoadIntegralReader:getRowByIntegral(g.mainData.trialRoadData.score)
if b.id==a._danData.record.id then return end
a._changeData={
beforeScore=a._danData.score,
beforeRecord=a._danData.record,
afterScore=g.mainData.trialRoadData.score,
afterRecord=b
}
a:_freshDanData()
sendNotification(g.noteConst.NOTE_TRIALROAD_DAN_CHANGE,a._changeData)
end
function _freshDanData(a)
a._danData.score=g.mainData.trialRoadData.score
a._danData.record=g.databaseManager.trialRoadIntegralReader:getRowByIntegral(a._danData.score)
end end)
