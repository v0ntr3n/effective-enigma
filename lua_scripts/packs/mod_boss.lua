local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=
_P.rm local _RU=_P.ru _R("game/modules/boss/BossChallengeItem",function()return function(...)module(...,_SU"BaseUI",_PS)
BossProxy=_RM"boss.BossProxy"LessTimeLabelAdapter=require"ui.LessTimeLabelAdapter"function dispose(a)a:closeTime()a:
removeAttackFailTime()a.proxy=nil a:closeAllTime()a:closeCdTime()super.dispose(a)end function closeAllTime(a)if a.
_timeLblAdapter then a._timeLblAdapter:dispose()a._timeLblAdapter=nil end if a._cdTimeLblAdapter then a._cdTimeLblAdapter:
dispose()a._cdTimeLblAdapter=nil end if a._openFiendTimeLblAdapter then a._openFiendTimeLblAdapter:dispose()a.
_openFiendTimeLblAdapter=nil end end function ctor(a)a.textTips={}a.textTips[1]=lang"boss_15"a.textTips[2]=string.format(
"%s%s",lang"boss_15",".")a.textTips[3]=string.format("%s%s",lang"boss_15","..")a.textTips[4]=string.format("%s%s",lang
"boss_15","...")a.timeId=-1 a.tipsIdx=1 a.attackFailTimeId=1 a.cdTime=-1 a.isAuto=false a.proxy=BossProxy:ins()a.auto_attack,
a.auto_attack_lv,a.autoAttack_hint=a.proxy:getAutoAttackAndHint()a:initlayout()a.attacklimit=a.proxy:getAttackNumCdByUserLv()
a:run()end function initlayout(a)a.panel=g.baseJsonUI:new"UI_boss_challenge"a:addChild(a.panel)a.panel:addEvent(a:
createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.panel_notOpen=a.panel:getUIByName"Panel_noOpen"a.
panel_challenge=a.panel:getUIByName"Panel_challenge"a.Label_directions1=a.panel:getUIByName"Label_directions1"a.
Label_directions2=a.panel:getUIByName"Label_directions2"a.Label_directions3=a.panel:getUIByName"Label_directions3"a.
label_times=a.panel:getUIByName"Label_times"a.Label_countdown=a.panel:getUIByName"Label_countdown"a.btn_challenge1=a.panel:
getUIByName"Button_challenge1"a.btn_autoAttack=a.panel:getUIByName"Button_autoAttack"a.btn_cancel=a.panel:getUIByName
"Button_cancel"a.btn_clearCD=a.panel:getUIByName"Button_clearCD"a.label_vip=a.panel:getUIByName"Label_vip"a.label_attackCD=a.
panel:getUIByName"Label_attackCD"a.label_cost=a.panel:getUIByName"Label_cost"a.label_life_des=a.panel:getUIByName
"Label_life_des"a.label_life_num=a.panel:getUIByName"Label_life_num"g.util.addLabelStroke(a.label_life_num,ccc3(0,0,0))g.util
.addLabelStroke(a.label_life_des,ccc3(0,0,0))g.util.addLabelStroke(a.label_vip,ccc3(0,0,0))g.util.addLabelStroke(a.
label_attackCD,ccc3(0,0,0))g.util.addLabelStroke(a.label_cost,ccc3(0x9e,0x29,0x1b))g.util.addLabelStroke(a.label_times,ccc3(0
,0,0))g.util.addLabelStroke(a.Label_countdown,ccc3(0,0,0))g.util.addLabelStroke(a.Label_directions1,ccc3(0,0,0))g.util.
addLabelStroke(a.Label_directions2,ccc3(0,0,0))g.util.addLabelStroke(a.Label_directions3,ccc3(0,0,0))a:setAutoBtnState()end
function setAutoBtnState(a)a.btn_autoAttack:setVisible(not a.isAuto)a.btn_cancel:setVisible(a.isAuto)a:closeTime()if a.isAuto
then a.tipsIdx=1 a.label_vip:setText(a.textTips[a.tipsIdx])local b=function()a.tipsIdx=a.tipsIdx+1 if a.tipsIdx>4 then a.
tipsIdx=1 end a.label_vip:setText(a.textTips[a.tipsIdx])end a.timeId=g.timerManager:addTimer(1,b)else if false then a.
label_vip:setText(a.autoAttack_hint)else a.label_vip:setText""end end end function setAttackBtnState(a)a.btn_challenge1:
setVisible(not a.isCD)a.btn_clearCD:setVisible(a.isCD)end function run(a)a:closeAllTime()a:closeCdTime()local b=g.mainData.
bossData:checkBossOpenTime()if b then a:openBoss()else a:notOpenBoss()end end function runOpenBoss(a)a:closeAllTime()a:
closeCdTime()local b=true if b then a:openBoss()else a:notOpenBoss()end end function setShowTipsFn(a,b)a.showTipsFun=b end
function openBoss(a)a.panel_notOpen:setVisible(false)a.panel_challenge:setVisible(true)local b=a.proxy:get_atker()if b then a
:setCDTime()end a:setTime()a:resetLifeNum()a:setResetCDCost()end function resetLifeNum(a)local b=a.proxy:get_atker()local c=a
.proxy.buyMax-b.cd_num a.label_life_num:setText(c)end function notOpenBoss(a)a.panel_notOpen:setVisible(true)a.
panel_challenge:setVisible(false)local b=a.proxy.dbConfigData.exist_time[1]local c=tonumber(string.sub(b,1,2))local d=
tonumber(string.sub(b,3,4))a.Label_directions2:setText(string.format("%02d:%02d",c,d))a.label_times:setText(lang"boss_16")a:
setFiendOpenTime()end function createTabEvent(a)local b={}b.Button_challenge1=function(...)if a.proxy:getOffLineState()then g
.tipsManager:showAlertSuspend(lang"boss_6")return end if not a.isCD then a:attack()end end b.Button_autoAttack=function(...)
if a.proxy:getOffLineState()then g.tipsManager:showAlertSuspend(lang"boss_6")return end if not a:checkAttackNumIsFull()then g
.tipsManager:showAlertSuspend(lang"boss_17")return end if true then a.isAuto=true a:setAutoBtnState()if not a.isCD then a:
attack()end else g.tipsManager:showAlertSuspend(a.autoAttack_hint)end end b.Button_cancel=function(...)if a.proxy:
getOffLineState()then g.tipsManager:showAlertSuspend(lang"boss_6")return end a.isAuto=false a:setAutoBtnState()end b.
Button_clearCD=function(...)if a.proxy:getOffLineState()then g.tipsManager:showAlertSuspend(lang"boss_6")return end if not a:
checkAttackNumIsFull()then g.tipsManager:showAlertSuspend(lang"boss_17")return end if a.isCD then if a.isAuto then a:
resetAutoCdTime()else a:resetCdTime()end end end return b end function checkAttackNumIsFull(a)local b=a.proxy:get_atker()if a
.attacklimit<=b.attack_num then return false end return true end function resetCdTime(a)local b=a.proxy:get_atker()if a.proxy
.buyMax<=b.cd_num then local c=function()g.moduleManager.open(g.panelNameConst.vipPanel)end local d={cancelCb=nil,sureCb=c,
tip1=nil,tip2=lang"boss_18",cancelBtnText=lang"shop_item_ui_bt_tip1",sureBtnText=lang"shop_item_ui_bt_tip2"}g.moduleManager.
open(g.panelNameConst.vipNotEnoughPanel,d)return end local e=a.proxy:resetCdpriceByNum()local f=function()if not g.
spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,e,true)then return end a.proxy:resetCdTime(function()g.spendManager:
spendByInfo(g.priceTypeConst.GOLD,e)if a._cdTimeLblAdapter then a._cdTimeLblAdapter:dispose()a._cdTimeLblAdapter=nil end a.
label_attackCD:setVisible(false)a.isCD=false a:setResetCDCost()a:resetLifeNum()a:setAttackBtnState()if not a.proxy.
isSpendTips then g.tipsManager:showAlertSuspend(string.format(lang"boss_19",e))end end)end if a.proxy.isSpendTips then g.
moduleManager.open(g.panelNameConst.bossSpendTipsPanel,{gold=e,fun=f})else f()end end function stopAutoAttack(a)if a.isAuto
then a.isAuto=false a:setAutoBtnState()end a:removeAttackFailTime()end function checkInvalidAttack(a,b)if b==0 or b==3 then
return true end return false end function resetAutoCdTime(a)local b=a.proxy:get_atker()if a.proxy.buyMax<=b.cd_num then local
c=function()g.moduleManager.open(g.panelNameConst.vipPanel)end local d={cancelCb=nil,sureCb=c,tip1=nil,tip2=lang"boss_18",
cancelBtnText=lang"shop_item_ui_bt_tip1",sureBtnText=lang"shop_item_ui_bt_tip2"}g.moduleManager.open(g.panelNameConst.
vipNotEnoughPanel,d)return end local e=a.proxy:resetCdpriceByNum()local f=function()a:resetCdAndAttack()end if a.proxy.
isSpendTips then g.moduleManager.open(g.panelNameConst.bossSpendTipsPanel,{gold=e,fun=f})else f()end end function
resetCdAndAttack(a)a:removeAttackFailTime()if a:getLessTime()<=0 then g.tipsManager:showAlertSuspend(lang"boss_9")return end
if not a:checkAttackNumIsFull()then g.tipsManager:showAlertSuspend(lang"boss_20")return end local b=a.proxy:
resetCdpriceByNum()if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,b,true)then return end if a.
_cdTimeLblAdapter then a._cdTimeLblAdapter:dispose()a._cdTimeLblAdapter=nil end a.isCD=false local c=function(c,d,e)if not c
or a:checkInvalidAttack(c)then a:stopAutoAttack()a:setAttackBtnState()return end g.spendManager:spendByInfo(g.priceTypeConst.
GOLD,b)a:setCDTime()a:setResetCDCost()if a.showTipsFun then local f={}f[1]=g.mainData.userdata.uname local h=g.mainData.
herosData:getMajorHeroInfo()f[2]=h:getQuality()f[3]=c.atk_hp f[4]=d.hp f[5]=d.boss_id a.showTipsFun(f)a:resetLifeNum()end end
a.proxy:resetCdAndAttack(c)end function setResetCDCost(a)local b=a.proxy:resetCdpriceByNum()a.label_cost:setText(b)end
function createTabSound(a)local b={}b.Button_challenge1=g.soundConst.SOUND_DAILY_COPY_FIGHT_BTN b.Button_autoAttack=g.
soundConst.SOUND_DAILY_COPY_FIGHT_BTN b.Button_cancel=g.soundConst.SOUND_DAILY_COPY_FIGHT_BTN b.Button_clearCD=g.soundConst.
SOUND_DAILY_COPY_FIGHT_BTN return b end function _lessCDTimerChangeFunc(a,b)return string.format(lang"boss_21",g.timeUtil:
getTimeMinuteString(b,true))end function setFiendOpenTime(a)if a._openFiendTimeLblAdapter then a._openFiendTimeLblAdapter:
dispose()a._openFiendTimeLblAdapter=nil end a._openFiendTimeLblAdapter=LessTimeLabelAdapter:new()a._openFiendTimeLblAdapter:
regInfo(a.label_times,a._lessOpenFiendTimerChangeFunc,a,a._lessOpenFiendTimerComplete,a)a._openFiendTimeLblAdapter:
setLessTime(a:getFiendOpenLessTime())a.label_times:setVisible(true)end function getFiendOpenLessTime(a)local b=a.proxy.
dbConfigData local c=g.timeUtil:getToday0AmTimeStamp(g.timeManager:getServerTime())local d=c+g.timeUtil:getSecondByStr(b.
exist_time[1])-g.timeManager:getServerTime()if d<=0 then d=c+g.timeUtil:getSecondByStr(b.exist_time[1])+86400-g.timeManager:
getServerTime()end return d+math.random(3)end function _lessOpenFiendTimerChangeFunc(a,b)return string.format(lang"boss_22",g
.timeUtil:getTimeString(b))end function _lessOpenFiendTimerComplete(a)a.label_times:setText(string.format(lang"boss_22",
"00:00:00"))if a._openFiendTimeLblAdapter then a._openFiendTimeLblAdapter:dispose()a._openFiendTimeLblAdapter=nil end end
function setTime(a)if a._timeLblAdapter then a._timeLblAdapter:dispose()a._timeLblAdapter=nil end a.Label_countdown:setText(
string.format(lang"boss_23","00:00:00"))a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a.
Label_countdown,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)a._timeLblAdapter:setLessTime(a:getLessTime())end function
getLessTime(a)local b=a.proxy.dbConfigData local c=g.timeUtil:getToday0AmTimeStamp(g.timeManager:getServerTime())local d=c+g.
timeUtil:getSecondByStr(b.exist_time[2])-g.timeManager:getServerTime()if d<0 then d=0 end return d+math.random(3)end function
_lessTimerChangeFunc(a,b)return string.format(lang"boss_23",g.timeUtil:getTimeString(b))end function _lessTimerComplete(a)a.
Label_countdown:setText(string.format(lang"boss_23","00:00:00"))if a._timeLblAdapter then a._timeLblAdapter:dispose()a.
_timeLblAdapter=nil end end _B(_M,"createInstance",239)local e=setAutoBtnState function setAutoBtnState(a,...)if e then e(a,
...)end pcall(function()local a=g.moduleManager and g.moduleManager.moduleManagerController and(g.moduleManager.
moduleManagerController.curScene or(g.moduleManager.moduleManagerController.sceneManager and g.moduleManager.
moduleManagerController.sceneManager:getCurrentScene()))if a and a._updateAutoBossBtn then a:_updateAutoBossBtn()end end)end
function closeTime(a)if not a.timeId or a.timeId==-1 then a.timeId=-1 return end pcall(function()g.timerManager:removeTimer(a
.timeId)end)a.timeId=-1 end function removeAttackFailTime(a)if not a.attackFailTimeId or a.attackFailTimeId==-1 then a.
attackFailTimeId=-1 return end pcall(function()g.timerManager:removeTimer(a.attackFailTimeId)end)a.attackFailTimeId=-1 end
function closeCdTime(a)if not a.cdTime or a.cdTime==-1 then a.cdTime=-1 return end pcall(function()g.timerManager:
removeTimer(a.cdTime)end)a.cdTime=-1 end function getLessCDTime(a)local b=a.proxy and a.proxy:get_atker()local c=a.proxy and
a.proxy.dbConfigData if not b or not c then return 0 end local d=(tonumber(b.attack_time)or 0)+(tonumber(c.challenge_cd)or 0)
-g.timeManager:getServerTime()if d<=0 then return 0 end return math.ceil(d)end function setCDTime(a)a:closeCdTime()local b=
math.floor(a:getLessCDTime()or 0)if b>=1 then a.isCD=true if a._cdTimeLblAdapter then a._cdTimeLblAdapter:dispose()a.
_cdTimeLblAdapter=nil end a._cdTimeLblAdapter=LessTimeLabelAdapter:new()a._cdTimeLblAdapter:regInfo(a.label_attackCD,a.
_lessCDTimerChangeFunc,a,a._lessCDTimerComplete,a)a._cdTimeLblAdapter:setLessTime(b)a.label_attackCD:setVisible(true)a.
label_attackCD:setText(string.format(lang"boss_21",g.timeUtil:getTimeMinuteString(b,true)))a:setAttackBtnState()else a.isCD=
false if a._cdTimeLblAdapter then a._cdTimeLblAdapter:dispose()a._cdTimeLblAdapter=nil end a.label_attackCD:setText(string.
format(lang"boss_21",g.timeUtil:getTimeMinuteString(0,true)))a.label_attackCD:setVisible(false)a:setAttackBtnState()if a.
isAuto then if not a:checkAttackNumIsFull()or a:getLessTime()<=0 then a:stopAutoAttack()else a.cdTime=g.timerManager:
addTimer(.05,nil,function()a.cdTime=-1 if a.isAuto and not a.isCD then a:attack()end end,1)end end end end function
_lessCDTimerComplete(a)if a._cdTimeLblAdapter then a._cdTimeLblAdapter:dispose()a._cdTimeLblAdapter=nil end a:closeCdTime()a.
label_attackCD:setText(string.format(lang"boss_21",g.timeUtil:getTimeMinuteString(0,true)))a.label_attackCD:setVisible(false)
a.isCD=false if not a:checkAttackNumIsFull()or a:getLessTime()<=0 then a:stopAutoAttack()a:setAttackBtnState()return end if a
.isAuto then local b=math.floor(a:getLessCDTime()or 0)if b>=1 then a.cdTime=g.timerManager:addTimer(b,nil,function()a.cdTime=
-1 if a.isAuto then a:attack()end end,1)return end a:attack()else a:setAttackBtnState()end end function attack(a)a:
removeAttackFailTime()a:closeCdTime()if a:getLessTime()<=0 then a:stopAutoAttack()g.tipsManager:showAlertSuspend(lang"boss_9"
)return end if not a:checkAttackNumIsFull()then a:stopAutoAttack()g.tipsManager:showAlertSuspend(lang"boss_20")return end
local b=a.isAuto or(a.proxy and a.proxy.isSkipFightScene and a.proxy:isSkipFightScene())local c=function(c,d)if a.
checkInvalidAttack and a:checkInvalidAttack(c)then if c==3 then a:stopAutoAttack()return end if a.isAuto then a.
attackFailTimeId=g.timerManager:addTimer(.3,nil,function()a.attackFailTimeId=-1 if a.isAuto then a:attack()end end,1)end
return end if b then a.proxy.isFight=false if type(c)=="table"and type(c.addRewardCbFun)=="function"then c.addRewardCbFun()
end if a.showTipsFun and d and type(c)=="table"then local e={}e[1]=g.mainData.userdata.uname local f=g.mainData.herosData:
getMajorHeroInfo()e[2]=f and f:getQuality()or 2 e[3]=tonumber(c.atk_hp)or 0 e[4]=tonumber(d.hp)or 0 e[5]=d.boss_id a.
showTipsFun(e)end pcall(function()local a=g.moduleManager and g.moduleManager.moduleManagerController and(g.moduleManager.
moduleManagerController.curScene or(g.moduleManager.moduleManagerController.sceneManager and g.moduleManager.
moduleManagerController.sceneManager:getCurrentScene()))if a and(g.moduleManager.getCurrentSceneName and g.moduleManager:
getCurrentSceneName()or(g.moduleManager.moduleManagerController and g.moduleManager.moduleManagerController:getCurSceneName()
))==g.sceneNameConst.bossScene then if a.setActtackNum then a:setActtackNum()end if a.resetRankHurt then a:resetRankHurt()end
if a._updateAutoBossBtn then a:_updateAutoBossBtn()end end end)a:resetLifeNum()a:setResetCDCost()if type(c)=="table"and type(
c.drop)=="table"and#c.drop>0 then pcall(function()g.rewardListInfoManager:showInfo(c.drop)end)end a:setCDTime()else a.proxy.
isFight=true g.battleManager:creatFight(g.fightConst.COPY_FIEND,c)end end a.proxy:attack(c,b)end end end,true)_R(
"game/modules/boss/BossInfoItem",function(...)module(...,_SU"BaseUI",_PS)BossProxy=_RM"boss.BossProxy"molongTX_xuetiao=
"common/molongTX_xuetiao"UIEffectUtil=_RU"UIEffectUtil"function dispose(a)if a.panel then a.panel:removeFromParentAndCleanup(
true)a.panel=nil end a:removeRes()super.dispose(a)end function ctor(a)super.ctor(a)a.proxy=BossProxy:ins()a:initlayout()a:
run()a:loadRes()end function loadRes(a)g.assetManager:loadRes(molongTX_xuetiao)end function removeRes(a)g.assetManager:
removeRes(molongTX_xuetiao)end function initlayout(a)a.panel=g.baseJsonUI:new("UI_boss_bossinfo")a:addChild(a.panel)a.
label_lv=a.panel:getUIByName("Label_lv")a.image_hpBg=a.panel:getUIByName("Image_hpBg")a.progressBar_hp=a.panel:getUIByName(
"ProgressBar_hp")a.label_blood=a.panel:getUIByName("Label_blood")g.util.addLabelStroke(a.label_lv,ccc3(0,0,0))g.util.
addLabelStroke(a.label_blood,ccc3(0,0,0))end function run(a)local b=a.proxy:get_fiend()if not b then return end local c=g.
mainData.bossData:checkBossOpenTime()a.image_hpBg:setVisible(c)a.label_blood:setVisible(c)a.label_lv:setText(string.format(
lang("boss_14"),b["level"]))if c and tonumber(b["hp"])>0 then a:setBossHp()end end function runOpenBoss(a)local b=a.proxy:
get_fiend()if not b then return end local c=true a.image_hpBg:setVisible(c)a.label_blood:setVisible(c)a.label_lv:setText(
string.format(lang("boss_14"),b["level"]))if c and b["hp"]>0 then a:setBossHp()end end function resetHpData(a)a.image_hpBg:
runAction(CCSequence:create(a:actonScaleArray()))end function setBossHp(a)local b=a.proxy:get_fiend()if not b then return end
if not b["hp"]then return end local c=tonumber(b["hp"])/b["max_hp"]*100 a.progressBar_hp:setPercent(c)a.label_blood:setText(
string.format("%s/%s",g.util.dealNumToWanStr(b["hp"]),g.util.dealNumToWanStr(b["max_hp"])))end function actonScaleArray(a)
local b=CCCallFunc:create(function()a:setBossHp()end)local c=CCScaleTo:create(.1,1.1)local d=CCScaleTo:create(.1,1)local e=
CCArray:create()e:addObject(c)e:addObject(b)e:addObject(d)return e end function openBoss(a,b)local c=a.proxy:get_fiend()if
not c then return end a.label_lv:setText(string.format(lang("boss_14"),c["level"]))end function playArmature(a)UIEffectUtil:
playArmatureOnce("molongTX_xuetiao",nil,ccp(0,0),16,a.image_hpBg,0)end function notOpenBoss(a)local b=a.proxy:get_fiend()if
not b then return end end _B(_M,"createInstance",239)end)_R("game/modules/boss/BossProxy",function()return function(...
)module(...,seeall("core.BaseProxy"),package.seeall)function ins(self)_ins=_ins or self:new()return _ins end function
essentialData(self)return{g.mainData.bossData}end function ctor(self)super.ctor(self)self.buyMax=0 self.isSpendTips=true self
.dbConfigData=g.databaseManager.fiendConfigReader:getRowById(1)end function get_isOpenBox(self)local isopen=g.mainData.
bossData:checkIsOpenBoxTime()return isopen end function getAutoAttackAndHint(self)return self.dbConfigData["auto_attack"],
self.dbConfigData["auto_attack_lv"],self.dbConfigData["autoAttack_hint"]end function getOpenBoxLimitNumByRank(self)return g.
mainData.bossData:getOpenBoxLimitNumByRank()end function _moduleRequestMethodName(self)return g.netConst.
CS_BOSS_GET_FIEND_INFO end function parseData(self,ret)local boss=ret["boss"]or{}local atker=ret["atker"]or{}self:set_fiend(
boss)self:set_atker(atker)self.box_record=boss["va_box_record"]or{}self:set_kid(boss["va_kill_uid"])self.yesterday_list=ret[
"yesterday_list"]self.open_envelope=atker["va_open_envelope"]self.isNotRank=false self.is_out_line=atker["is_out_line"]self.
envelope_close=ret["envelope_close"]self.open_gold_list=ret["open_gold_list"]self.open_gold_min=ret["open_gold_min"]self:
initKillInfoData()end function setIsOutLine(self,state,fn)local callBackFun=function(ret,args)self:onSetIsOutLine(ret,args,
state,fn)end g.network:sendMsg(g.netConst.CS_BOSS_SET_OFFLINE,callBackFun,{state})end function onSetIsOutLine(self,ret,args,
state,fn)self.is_out_line=state local atker=self:get_atker()atker["rank"]=ret if fn then fn()end end function
getOffLineState(self)return self.is_out_line==1 end function checkSelectedOffLineByTimeAndLV(self,isTips)if self.dbConfigData
["off_line_lv"]>g.mainData.userdata.level then if isTips then g.tipsManager:showAlertSuspend(self.dbConfigData["off_line_des"
])end return false end local dbdata=self.dbConfigData if not dbdata then return false end local today0AmTimeStamp=g.timeUtil:
getToday0AmTimeStamp(g.timeManager:getServerTime())local num1=g.timeUtil:getSecondByStr(dbdata["show_off_line"][1])local num2
=g.timeUtil:getSecondByStr(dbdata["show_off_line"][2])local openTime=today0AmTimeStamp+num1 local endTime=today0AmTimeStamp+
num1+num2 if openTime<=g.timeManager:getServerTime()and endTime>g.timeManager:getServerTime()then return true else g.
tipsManager:showAlertSuspend(lang("boss_7"))return false end end function initKillInfoData(self)self.killInfoTads={}for k,
data in pairs(self:get_kid())do local temp={}if data["is_send"]==0 then temp[1]=data["uname"]temp[2]=data["kill_time"]temp[3]
=data["quality"]table.insert(self.killInfoTads,temp)end end if#self.killInfoTads>1 then self:sortByGet(self.killInfoTads)end
end function sortByGet(self,tab)table.sort(tab,function(target1,target2)if tonumber(target1[2])~=tonumber(target2[2])then
return tonumber(target1[2])<tonumber(target2[2])end end)end function enter(self,fn)local callBackFun=function(ret,args)self:
onEnter(ret,args,fn)end g.network:sendMsg(g.netConst.CS_BOSS_ENTER,callBackFun)end function onEnter(self,ret,args,fn)if fn
then fn()end end function leave(self,fn)local callBackFun=function(ret,args)self:onLeave(ret,args,fn)end g.network:sendMsg(g.
netConst.CS_BOSS_LEAVE,callBackFun)end function onLeave(self,ret,args,fn)if fn then fn()end end function attack(self,fn,
isAuto)local callBackFun=function(ret,args)self:onAttack(ret,args,fn,isAuto)end local boss=self:get_fiend()g.network:sendMsg(
g.netConst.CS_BOSS_ATTACK,callBackFun,{not isAuto})end function onAttack(self,ret,args,cbfn,isAuto)local data=ret if data[
"ret"]==0 then g.tipsManager:showAlertSuspend(lang("boss_8"))if cbfn then cbfn(0)end return end if data["ret"]==3 then g.
tipsManager:showAlertSuspend(lang("boss_9"))if cbfn then cbfn(3)end return end local fiend=self:get_fiend()local atker=self:
get_atker()if data["ret"]==2 then local tab={}tab["kill_uid"]=g.mainData.userdata.uid tab["is_send"]=0 tab["bossId"]=fiend[
"boss_id"]table.insert(self:get_kid(),tab)sendNotification(g.noteConst.NOTE_BOSS_SEND_ENVELOPE_BTN_STATE)end atker[
"attack_time"]=data["attack_time"]g.mainData.bossData:startTime(self.dbConfigData["challenge_cd"])if isAuto then self:
addFrindReward(data,fiend,atker,data["ret"],isAuto)else data["battle_bg"]=self.dbConfigData["battle_background"]data[
"addRewardCbFun"]=function()self:addFrindReward(data,fiend,atker,data["ret"])end end atker["attack_num"]=atker["attack_num"]+
1 if cbfn then cbfn(data,fiend,atker)end end function addFrindReward(self,data,fiend,atker,kill,isAuto)self.coef={}if next(
self.dbConfigData["attack_grow_reward"])then for k,v in pairs(self.dbConfigData["attack_grow_reward"])do self.coef[v[1]]=self
.coef["level"]*v[3]end end local num1=0 if self.coef[self.dbConfigData["attack_reward"][1][1]]then num1=self.coef[self.
dbConfigData["attack_reward"][1][1]]end data["rebel_coin"]=self.dbConfigData["attack_reward"][1][3]+num1 local itemreward={}
local num=0 for i=2,#self.dbConfigData["attack_reward"]do local data=self.dbConfigData["attack_reward"][i]if self.coef[data[1
]]then num=self.coef[data[1]]end table.insert(itemreward,{data[1],data[2],data[3]+num})end g.rewardManager:addRewardsByFixTb(
self.dbConfigData["attack_reward"],false)if kill==2 then g.rewardManager:addRewardsByFixTb(self.dbConfigData["kill_reward"],
false)for k,v in ipairs(self.dbConfigData["kill_reward"])do table.insert(itemreward,v)end end if data["drop"]then local
petDrop=g.util:parseDropsToTable(data["drop"])for k,v in pairs(petDrop)do table.insert(itemreward,v)if isAuto and v[1]==g.
priceTypeConst.ITEM then if g.itemFactory:getItemTypeByTid(v[2])==g.itemConsts.ITEM_TYPE_PET then local data={}data["type"]=g
.priceTypeConst.ITEM data["id"]=v[2]data["call_back"]=function()end g.moduleManager.open(g.panelNameConst.
gainSignalItemShowPanel,data)end end end end data["drop"]=itemreward data["atk_hp"]=tonumber(data["atk_hp"])atker[
"total_atk_hp"]=tonumber(atker["total_atk_hp"])atker["total_atk_hp"]=atker["total_atk_hp"]+data["atk_hp"]if fiend and fiend[
"hp"]then fiend["hp"]=fiend["hp"]-data["atk_hp"]end atker["rank"]=data["rank"]g.mainData.bossData:updateMaxDamage(data[
"atk_hp"])end function resetCdTime(self,fn)local callBackFun=function(ret,args)self:onResetCdTime(ret,args,fn)end g.network:
sendMsg(g.netConst.CS_BOSS_RESETCDTIME,callBackFun)end function onResetCdTime(self,ret,args,fn)if ret=="ok"then local atker=
self:get_atker()atker["cd_num"]=atker["cd_num"]+1 g.mainData.bossData:stopTime()g.mainData.bossData.isAtkCd=false g.mainData.
bossData.atker["attack_time"]=0 if fn then fn()end end end function resetCdAndAttack(self,fn)local callBackFun=function(ret,
args)self:onResetCdAndAttack(ret,args,fn)end g.network:sendMsg(g.netConst.CS_BOSS_ATTACK_AND_RESETCD,callBackFun)end function
onResetCdAndAttack(self,ret,args,fn)local data=ret if data["ret"]==0 then g.tipsManager:showAlertSuspend(lang("boss_8"))if fn
then fn(0)end return end if data["ret"]==3 then g.tipsManager:showAlertSuspend(lang("boss_9"))if fn then fn(3)end return end
local atker=self:get_atker()local fiend=self:get_fiend()if data["ret"]==2 then local tab={}tab["kill_uid"]=g.mainData.
userdata.uid tab["is_send"]=0 tab["bossId"]=fiend["boss_id"]table.insert(self:get_kid(),tab)sendNotification(g.noteConst.
NOTE_BOSS_SEND_ENVELOPE_BTN_STATE)end atker["cd_num"]=atker["cd_num"]+1 atker["attack_time"]=data["attack_time"]g.mainData.
bossData:startTime(self.dbConfigData["challenge_cd"])self:addFrindReward(data,fiend,atker,data["ret"],true)atker["attack_num"
]=atker["attack_num"]+1 if fn then fn(data,fiend,atker)end end function sendKillEnvelope(self,fn)local callBackFun=function(
ret,args)self:onSendKillEnvelope(ret,args,fn)end g.network:sendMsg(g.netConst.CS_BOSS_SEND_KILL_ENVELOPE,callBackFun)end
function onSendKillEnvelope(self,ret,args,fn)if ret=="auto"then g.tipsManager:showAlertSuspend(lang("boss_10"))return end
self:sendEnvelopeByBossId()sendNotification(g.noteConst.NOTE_BOSS_SEND_ENVELOPE_BTN_STATE)if fn then fn()end if self:
checkOpenEnvelopelimit()then g.tipsManager:showAlertSuspend(lang("boss_11"))else g.tipsManager:showAlertSuspend(lang(
"boss_12"))end end function sendEnvelopeByBossId(self)local isSelfSend=false for k,data in ipairs(self:get_kid())do if data[
"kill_uid"]and tonumber(data["kill_uid"])==g.mainData.userdata.uid then if data["is_send"]==0 and not isSelfSend then data[
"is_send"]=1 isSelfSend=true end end end end function openKillEnvelope(self,bossId,fn)local callBackFun=function(ret,args)
self:onOpenKillEnvelope(ret,args,fn,bossId)end g.network:sendMsg(g.netConst.CS_BOSS_OPEN_KILL_ENVELOPE,callBackFun,{bossId})
end function onOpenKillEnvelope(self,ret,args,fn,bossId)if ret~="empty"and ret~="time_over"then table.insert(self.
open_envelope,bossId)end if fn then fn(ret)end end function checkSelfSendKillEnvelope(self)if self.envelope_close then return
false end for k,data in pairs(self:get_kid())do if data["kill_uid"]and tonumber(data["kill_uid"])==g.mainData.userdata.uid
then if data["is_send"]==0 then return true end end end return false end function getSelfOpenEnvelopeData(self)local bossIds=
{}for k,data in pairs(self:get_kid())do if data["is_send"]==1 and data["open_num"]<data["envelope_sum"]then local isopen=self
:getOpenEnvelopeBuyBossId(data["bossId"])if not isopen then local temp={}temp["uname"]=data["uname"]temp["bossId"]=data[
"bossId"]table.insert(bossIds,temp)end end end return bossIds end function checkOpenEnvelopelimit(self)local limit=self.
dbConfigData["receive_red_packet_num"]local num=0 for k,data in pairs(self.open_envelope)do num=num+1 end return limit<=num
end function getOpenEnvelopeBuyBossId(self,bossId)for k,data in pairs(self.open_envelope)do if data==bossId then return true
end end return false end function openBox(self,isAll,fn)local callBackFun=function(ret,args)self:onOpenBox(ret,args,isAll,fn)
end g.network:sendMsg(g.netConst.CS_BOSS_OPENBOX,callBackFun,{isAll})end function onOpenBox(self,ret,args,isAll,fn)if type(
ret)=="string"and ret=="time_over"then if fn then fn(0)end return end local atker=self:get_atker()if atker==nil then atker={}
self:set_atker(atker)end atker["rank"]=ret["rank"]if ret and ret["ret"]=="notRank"then local rank=ret["rank"]atker["rank"]=
rank g.tipsManager:showAlertSuspend(lang("boss_13"))sendNotification(g.noteConst.NOTE_FIEND_RESET_RANK)self.isNotRank=true if
fn then fn(0)end return end if isAll then atker["open_box_num"]=self:getOpenBoxLimitNumByRank()else atker["open_box_num"]=
atker["open_box_num"]+1 end local rewards={}for k,v in ipairs(ret["reward"])do local temp=g.util:parseDropsToTable(v)rewards=
g.util:mergeTable(rewards,temp)end g.rewardManager:addRewardsByFixTb(rewards,false)local cbFun=function()g.moduleManager.
open(g.panelNameConst.gainItemListInfoPanel,rewards)end for k,v in ipairs(rewards)do self:checkSpecialItem(v,cbFun)end if fn
then fn(rewards)end end function checkSpecialItem(self,itemData,cb)self.specialID=5 local specialData=g.databaseManager.
specialReader:getRowById(self.specialID)for k,v in ipairs(specialData["id_array"])do if itemData[2]==v then local data={}data
["type"]=g.priceTypeConst.ITEM data["id"]=v g.moduleManager.open(g.panelNameConst.gainSignalItemShowPanel,data)return end end
cb()end function resetCdpriceByNum(self)local atker=self:get_atker()return g.util.getCostByTimes(self.dbConfigData["price_cd"
],atker["cd_num"])end function getAttackNumCdByUserLv(self)return g.util.getCostByTimes(self.dbConfigData["attack_num"],g.
mainData.userdata.level)end function getRewardPreviewListData(self)if self.rListData then return self.rListData end local ids
=g.databaseManager.fiendRewardReader:getAllIds()self.rListData={}for k,v in ipairs(ids)do local data=g.databaseManager.
fiendRewardReader:getRowById(v)table.insert(self.rListData,data)end return self.rListData end function set_kid(self,kid)g.
mainData.bossData.kill_uid=kid end function get_kid(self)return g.mainData.bossData.kill_uid end function set_atker(self,
atker)atker["total_atk_hp"]=tonumber(atker["total_atk_hp"])g.mainData.bossData.atker=atker end function get_atker(self)return
g.mainData.bossData.atker end function set_fiend(self,fiend)fiend["hp"]=tonumber(fiend["hp"])fiend["max_hp"]=tonumber(fiend[
"max_hp"])g.mainData.bossData.boss=fiend end function get_fiend(self)return g.mainData.bossData.boss end function set_magic(
self,magic)g.mainData.bossData.magic=magic end function get_magic(self)return g.mainData.bossData.magic end end end,true)_R(
"game/modules/boss/BossRankingMessage",function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M,"dispose",964,"ctor",1019)
function initlayout(a)a.panel=g.baseJsonUI:new("UI_boss_rankingMessage")a:addChild(a.panel)a.label_ranking=a.panel:
getUIByName("Label_ranking")a.label_name=a.panel:getUIByName("Label_name")a.label_damage=a.panel:getUIByName("Label_damage")g
.util.addLabelStroke(a.label_ranking,ccc3(0,0,0))g.util.addLabelStroke(a.label_name,ccc3(0,0,0))g.util.addLabelStroke(a.
label_damage,ccc3(0,0,0))end function setData(a,b)b=b or{}local c=b[1]or""local d=string.format("(%s)",g.util.
dealNumToWanStr(tonumber(b[3]))or 0)local e=b[2]or 2 a.label_ranking:setText(string.format("%s.",b[6]))a.label_name:setText(c
)a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(tonumber(e))))a.label_damage:setText(d)end end)_R(
"game/modules/boss/BossScene",function()return function(...)module(...,_SU"BaseScene",_PS)BossProxy=_RM"boss.BossProxy"
BossInfoItem=_RM"boss.BossInfoItem"BossChallengeItem=_RM"boss.BossChallengeItem"BossGiftItem=_RM"boss.bossGift.BossGiftItem"
BossTipsItem=_RM"boss.tips.BossTipsItem"BossBloodTipsItem=_RM"boss.tips.BossBloodTipsItem"BossLevelUpTipsItem=_RM
"boss.tips.BossLevelUpTipsItem"BarrageProxy=_RM("barrage.BarrageProxy"):ins()ResourcesFreeCombineUI=_RM
"uiModule.ResourcesFreeCombineUI"BroadcastView=_RM"main.broadcast.BroadcastView"BossRankingMessage=_RM
"boss.BossRankingMessage"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"BossOpenEnvelopeTipsItem=_RM
"boss.tips.BossOpenEnvelopeTipsItem"BossSendEnvelopeTipsItem=_RM"boss.tips.BossSendEnvelopeTipsItem"UIEffectUtil=require
"ui.UIEffectUtil"molongTX_chuxian="common/molongTX_chuxian"shuitan3="common/shuitan3"TabButtonList=require"ui.TabButtonList"
TAB_BTN_TYPE_1=1 TAB_BTN_TYPE_2=2 function dispose(a)a:removeRes()a:stopMusic()a:removeNoter()a:removeBindable()a:
removePushCallback()a._resourcesUI:dispose()a.bossLevelUpTipsItem:dispose()a.broadcastView:dispose()if a._listViewAdapter
then a._listViewAdapter:dispose()a._listViewAdapter=nil end if a._listEnvelopeViewAdapter then a._listEnvelopeViewAdapter:
dispose()a._listEnvelopeViewAdapter=nil end if a.sprite then a.sprite:dispose()a.sprite=nil end if a.infoItem then a.infoItem
:dispose()end if a.challengeItem then a.challengeItem:dispose()end if a.bossGiftItem then a.bossGiftItem:dispose()end if a.
bossBloodTipsItem then a.bossBloodTipsItem:dispose()end sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.
menuConst.CAMPAIGN_BOSS})a:closeTime()if hasNotification(g.noteConst.NETWORK_RECONNECT,a)then removeNotification(g.noteConst.
NETWORK_RECONNECT,a)end a.proxy=nil a.panel=nil a.effect:dispose()a.sendEnvelopeTipsItem:dispose()super.dispose(a)end
function enterShow(a,b)a:loadRes()a.sounds={1000041,1000042}a.motion_id_map={}a.fightMusic=120014 a.notOpenMusic=120005 a.
openEnvelopeTipsItems={}a.tipsTab={}a.timeId=-1 a.enterTimeId=-1 a.proxy=BossProxy:ins()g.backKeyManager:pause()a.proxy:
checkDataAvialable(function(...)a.proxy:enter(function()a:dataReady()g.backKeyManager:continue()end)end)end function loadRes(
a)g.assetManager:loadRes(molongTX_chuxian)g.assetManager:loadRes(shuitan3)end function removeRes(a)g.assetManager:removeRes(
molongTX_chuxian)g.assetManager:removeRes(shuitan3)end function dataReady(a)a.proxy.buyMax=g.databaseManager.vipReader:
getBossBuyLifeNum(g.mainData.userdata.vip)a.proxy.isNotRank=false BarrageProxy:enterRoom(1,function()a:enterRoom()end)end
function enterRoom(a)a.topLists={}a:initlayout()a:addBossSprite()a:run()a:addNoter()a:addBindable()a:regPushCallback()a:
sceneReady()a:initResources()a:initBroadcastView()a:addTime()a:initOpenEnvelopeBtnItem()regNotification(g.noteConst.
NETWORK_RECONNECT,a.networkReconnect,a)end function playMusic(a)AudioEngine.playMusicByID(a.curMusic,true)end function
stopMusic(a)AudioEngine.stopMusic()end function getBgMusicId(a)local b=g.mainData.bossData:checkBossOpenTime()if b then a.
curMusic=a.fightMusic else a.curMusic=a.notOpenMusic end return a.curMusic end function initBroadcastView(a)a.broadcastView=
BroadcastView:new{scene=g.sceneNameConst.bossScene}a.broadcastView:setPosition(ccp(218,475))a:addWidget(a.broadcastView)end
_B(_M,"initResources",4146)function addTime(a)local b=a:getLessTime()if b>0 then local c=function()a:closeTime()a.proxy:
checkDataAvialable(function(...)if a.challengeItem and not tolua.isnull(a.challengeItem)then a.challengeItem:stopAutoAttack()
end local b=g.mainData.bossData:checkBossOpenTime()local c=a:checkFiendGiftOpen()if b or c then g.moduleManager.close(g.
panelNameConst.bossSpendTipsPanel)local d={}d.cbFun=function()a:run()a:stopMusic()a:playMusic()g.loadingManager:
hideSwitchLoading()end g.loadingManager:showSwitchLoading(d.cbFun)else a:run()end end)end a.timeId=g.timerManager:addTimer(b,
c)end end _B(_M,"closeTime",2964)function getLessTime(a)local b=a.proxy.dbConfigData local c=g.timeUtil:getToday0AmTimeStamp(
g.timeManager:getServerTime())local d=c+g.timeUtil:getSecondByStr(b.exist_time[2])-g.timeManager:getServerTime()d=d+math.
random(2)if d<0 then d=0 end return d end function networkReconnect(a)if a.proxy then a.proxy:checkDataAvialable(function(...
)if not tolua.isnull(a)and a.run then g.util:performWithDelay(a,function()a:run()end,.1)end end)end end _B(_M,"addBindable",
1716,"removeBindable",1096)function regPushCallback(a)local b=function(b)a:onBossMsg(b)end g.network:regPushCallback(g.
netConst.SC_BOSS_MSG,b)local c=function(b)a:onTopFiveRank(b)end g.network:regPushCallback(g.netConst.SC_BOSS_TOP_FIVE,c)local
d=function(b)a:onSendEnvelope(b)end g.network:regPushCallback(g.netConst.SC_BOSS_SENDENVELOPE,d)local e=function(b)a:
onAutoSendEnvelope(b)end g.network:regPushCallback(g.netConst.SC_BOSS_SEND_ENVELOPE_AUTO,e)local f=function(b)a:
onOpenGoldRank(b)end g.network:regPushCallback(g.netConst.SC_BOSS_OPEN_GOLD,f)local h=function(b)a:onOpenLastKillInfo(b)end g
.network:regPushCallback(g.netConst.SC_BOSS_KILL_INFO,h)end function removePushCallback(a)g.network:removePushCallback(g.
netConst.SC_BOSS_MSG)g.network:removePushCallback(g.netConst.SC_BOSS_TOP_FIVE)g.network:removePushCallback(g.netConst.
SC_BOSS_SENDENVELOPE)g.network:removePushCallback(g.netConst.SC_BOSS_SEND_ENVELOPE_AUTO)g.network:removePushCallback(g.
netConst.SC_BOSS_OPEN_GOLD)g.network:removePushCallback(g.netConst.SC_BOSS_KILL_INFO)end function addNoter(a)regNotification(
g.shopConst.NOTE_SHOP_RED_POINT,a._updateShopRp,a)regNotification(g.noteConst.NOTE_BOSS_SEND_ENVELOPE_BTN_STATE,a.
setSendKillEnvelopeBtnState,a)regNotification(g.netConst.SC_BOSS_OPEN_BOSS,a.onBossOpen,a)end function removeNoter(a)if
hasNotification(g.shopConst.NOTE_SHOP_RED_POINT,a)then removeNotification(g.shopConst.NOTE_SHOP_RED_POINT,a)end
removeNotification(g.netConst.SC_BOSS_OPEN_BOSS,a)removeNotification(g.noteConst.NOTE_BOSS_SEND_ENVELOPE_BTN_STATE,a)end
function onAutoSendEnvelope(a,b)a.proxy:sendEnvelopeByBossId()a:setSendKillEnvelopeBtnState()a.sendEnvelopeTipsItem:stopTime(
)end function onOpenLastKillInfo(a,b)table.insert(a.proxy.killInfoTads,b)local c=a.proxy.killInfoTads[1]a.
sendEnvelopeTipsItem:setData{uname=c[1],time=c[2],quality=c[3]}end function onSendEnvelope(a,b)local c={}c.is_send=0 c.bossId
=b[1]c.uname=b[2]table.insert(a.proxy:get_kid(),c)a.sendEnvelopeTipsItem:stopTime(b[2])c.fun=function(b,c,d)local e=a:
removeOpenEnvelopeTipsItemByBossId(b)if e>0 then a._listEnvelopeViewAdapter:removeDataAt(e)end if c then a.
_listEnvelopeViewAdapter:resetData{}a.image_redPacketBg:setVisible(false)return end if d then a.goldRankList=a.goldRankList
or{}for f,h in ipairs(a.goldRankList)do if h[1]==g.mainData.userdata.uname then h[3]=h[3]+d a:resetGoldRank()end end end a:
setListViewPos(a.openEnvelopeTipsItems)end table.insert(a.openEnvelopeTipsItems,c)a._listEnvelopeViewAdapter:addData(c)
AudioEngine.playEffectByID(483)a.image_redPacketBg:setVisible(#a.openEnvelopeTipsItems>0)a:setListViewPos(a.
openEnvelopeTipsItems)end function resetGoldRank(a)table.sort(a.goldRankList,function(a,b)if tonumber(a[3])~=tonumber(b[3])
then return tonumber(a[3])<tonumber(b[3])end end)for b,c in ipairs(a.goldRankList)do c[6]=b end if a.curTabType==
TAB_BTN_TYPE_2 then a._listViewAdapter:resetData(a.goldRankList)end end function removeOpenEnvelopeTipsItemByBossId(a,b)for c
,d in ipairs(a.openEnvelopeTipsItems)do if d.bossId==b then table.remove(a.openEnvelopeTipsItems,c)return c end end return 0
end function initOpenEnvelopeBtnItem(a)if a.proxy:checkOpenEnvelopelimit()then a.image_redPacketBg:setVisible(false)return
end local b=a.proxy:getSelfOpenEnvelopeData()for c,d in ipairs(b)do d.fun=function(b,c)if c then a._listEnvelopeViewAdapter:
resetData{}a.image_redPacketBg:setVisible(false)return end local d=a:removeOpenEnvelopeTipsItemByBossId(b)if d>0 then a.
_listEnvelopeViewAdapter:removeDataAt(d)end a:setListViewPos(a.openEnvelopeTipsItems)end table.insert(a.openEnvelopeTipsItems
,d)end a._listEnvelopeViewAdapter:resetData(b)a.image_redPacketBg:setVisible(#a.openEnvelopeTipsItems>0)a:setListViewPos(a.
openEnvelopeTipsItems)end function setSendKillEnvelopeBtnState(a,b)if a.btn_sendEnvelope then local c=a.proxy:
checkSelfSendKillEnvelope()local d=a:checkFiendGiftOpen()local e=g.mainData.bossData:checkBossOpenTime()if not e and not d
then c=false end a.btn_sendEnvelope:setVisible(c)end end function onBossOpen(a,b)if a.bossLevelUpTipsItem and b.data.
isNewBoss then if not a.proxy.isFight then if a.sprite then a.sprite:playAnimation("BAOQI",false)a.sprite:addEventListener(g.
spineEventConst.COMPLETE_EVENT,function()a.sprite:playAnimation("STAND",true)end)end a.bossLevelUpTipsItem:showTips()a.
infoItem:playArmature()local c=function()a:run()g.motionManager:shakeScreen(a.panel,5)end UIEffectUtil:delayDoCallback(a.
panel,1,c)a.isShouJi=false end else a:openBossScene()a:stopMusic()a:playMusic()end end function openBossScene(a)a:
resetRankHurt()a:_prestigeChange()a:_updateShopRp()if a.infoItem then a.infoItem:runOpenBoss()end if a.challengeItem then a.
challengeItem:runOpenBoss()end local b=a:checkFiendGiftOpen()local c=true a.Image_des:setVisible(c)a.Image_des2:setVisible(
not c)a.panel_show:setVisible(c or b)a.panel_show2:setVisible(c)a.img_desBg:setVisible(not c and not b)if not a.proxy.
envelope_close then a.listView_envelope:setVisible(c or b)end if not c and not b then a.image_redPacketBg:setVisible(false)
end a.Image_rankingBg:setVisible(c)if c then a.curMusic=a.fightMusic else a.curMusic=a.notOpenMusic end a.panel_ranking3:
setVisible(not c)if b then a.bossGiftItem:setTimeOverCbFun(function()a:run()end)a.bossGiftItem:run()a:showBossGift()a.
panel_ranking3:setVisible(false)a.tipsTab={}else a:showBoss()end a:setRankName()a.attacklimit=a.proxy:getAttackNumCdByUserLv(
)a:setActtackNum()if a.proxy:getOffLineState()then a:offLine()else a:resetRankHurt()a:onLine()end end function initlayout(a)a
.panel=g.baseJsonUI:new"UI_boss_main"a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())a.panel_top=a.panel:getUIByName"Panel_top"a.panel_bottom=a.panel:getUIByName"Panel_bottom"a.btn_close=a.
panel:getUIByName"Button_close"a.image_hurtBg=a.panel:getUIByName"Image_hurtBg"a.label_token=a.panel:getUIByName"Label_token"
a.label_token_value=a.panel:getUIByName"Label_token_value"a.label_hurtValue=a.panel:getUIByName"Label_hurtValue"a.label_rank=
a.panel:getUIByName"Label_rank"a.panel_pos=a.panel:getUIByName"Panel_location"a.image_red=a.panel:getUIByName"Image_red"a.
img_desBg=a.panel:getUIByName"Image_desBg"a.Image_des=a.panel:getUIByName"Image_des"a.Image_des2=a.panel:getUIByName
"Image_des2"a.Image_bg=a.panel:getUIByName"Image_bg"a.Label_reward=a.panel:getUIByName"Label_reward"a.Label_goalRanking=a.
panel:getUIByName"Label_goalRanking"a.Label_goalReward=a.panel:getUIByName"Label_goalReward"a.img_attackDes=a.panel:
getUIByName"Image_attackDes"a.lb_attackNum=a.panel:getUIByName"Label_attackNum"a.panel_show=a.panel:getUIByName"Panel_show"a.
panel_show2=a.panel:getUIByName"Panel_show2"a.panel_box=a.panel:getUIByName"Panel_box"a.panel_ranking3=a.panel:getUIByName
"Panel_ranking3"a.label_rankDes=a.panel:getUIByName"Label_rankDes"a.Image_rankingBg=a.panel:getUIByName"Image_rankingBg"a.
ListView_show=a.panel:getUIByName"ListView_show"a.btn_sendEnvelope=a.panel:getUIByName"Button_red_packet"a.listView_envelope=
a.panel:getUIByName"ListView_redPacket"a.image_redPacketBg=a.panel:getUIByName"Image_redPacketBg"a.Image_redPacketShow=a.
panel:getUIByName"Image_redPacketShow"a.Label_name=a.panel:getUIByName"Label_name"a.Label_time=a.panel:getUIByName
"Label_time"a.checkBox_choose=a.panel:getUIByName"CheckBox_2"a.label_off_line=a.panel:getUIByName"Label_off_line"local
function b(b,c)AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)if not a.proxy:checkSelectedOffLineByTimeAndLV(true)
then a.checkBox_choose:setSelectedState(a.proxy:getOffLineState())return end if c==TOUCH_EVENT_BEGAN then AudioEngine.
playEffectByID(g.soundConst.SOUND_SELECTED)end if c==CHECKBOX_STATE_EVENT_SELECTED then a.proxy:setIsOutLine(1)elseif c==
CHECKBOX_STATE_EVENT_UNSELECTED then a.proxy:setIsOutLine(0)end end a.checkBox_choose:setSelectedState(a.proxy:
getOffLineState())a.checkBox_choose:addEventListenerCheckBox(b)a.label_des=a.panel:getUIByName"Label_des"a.image_reward=a.
panel:getUIByName"Image_reward"a.label_hurtValue=a.panel:getUIByName"Label_hurtValue"a.sendEnvelopeTipsItem=
BossSendEnvelopeTipsItem:new()a.sendEnvelopeTipsItem:regUI(a.Image_redPacketShow,a.Label_name,a.Label_time)a.Button_addUp=a.
panel:getUIByName"Button_addUp"a.Button_luckRedPacket=a.panel:getUIByName"Button_luckRedPacket"a.image_red_packet_worst=a.
panel:getUIByName"Image_red_packet_worst"a.label_wasterDes=a.panel:getUIByName"Label_wasterDes"a.label_wasterName=a.panel:
getUIByName"Label_wasterName"a.label_wasterNum=a.panel:getUIByName"Label_wasterNum"g.util.addLabelStroke(a.label_off_line,
ccc3(0,0,0))g.util.addLabelStroke(a.label_wasterDes,ccc3(0,0,0))g.util.addLabelStroke(a.label_wasterName,ccc3(0,0,0))g.util.
addLabelStroke(a.label_wasterNum,ccc3(0,0,0))if a.proxy.envelope_close then a.listView_envelope:setVisible(false)end a:
setSendKillEnvelopeBtnState()g.util.addLabelStroke(a.label_rankDes,ccc3(0,0,0))for c=1,3 do a["label_NO"..c]=a.panel:
getUIByName("Label_NO"..c)g.util.addLabelStroke(a["label_NO"..c],ccc3(0,0,0))end g.util.addLabelStroke(a.lb_attackNum,ccc3(0,
0,0))a.Image_des2:setVisible(false)a.infoItem=BossInfoItem:new()a:addChild(a.infoItem)a.infoItem:setPosition(ccp(390,552))a.
challengeItem=BossChallengeItem:new()a.challengeItem:setShowTipsFn(function(b)a:setActtackNum()a:resetRankHurt()a:showTips(b,
true)end)a:addWidget(a.challengeItem)a.challengeItem:setPosition(ccp(300,18))a.bossBloodTipsItem=BossBloodTipsItem:new()a.
panel_box:addChild(a.bossBloodTipsItem)a.bossBloodTipsItem:setPosition(ccp(300,100))a.bossGiftItem=BossGiftItem:new()a.
panel_box:addChild(a.bossGiftItem)a.bossLevelUpTipsItem=BossLevelUpTipsItem:new()a.bossLevelUpTipsItem:setVisible(false)a:
addWidget(a.bossLevelUpTipsItem)a:initList()a:initEnvelopeList()local d={}d.type=g.modelConst.MT_NORMALEFFECT d.motion_id=
"shuitan3"d.path="common/"a.effect=g.actionDisplayManager:getActionSprite(d)a.effect:setPosition(ccp(10,-140))a.Image_bg:
addNode(a.effect)a.effect:play()a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75
),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))local e={}e[a.Button_addUp]=function()a:tabsHandler(
TAB_BTN_TYPE_1)end e[a.Button_luckRedPacket]=function()a:tabsHandler(TAB_BTN_TYPE_2)end a.tabButtons:setButtons(e)a.
tabButtons:setDefaultSelect(a.Button_addUp)local f={}f[a.Button_addUp]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON f[a.
Button_luckRedPacket]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON a.tabButtons:setTouchBeginSoundMap(f)a.Button_addUp:
setTitleOffsetPosition(ccp(0,-2))a.Button_luckRedPacket:setTitleOffsetPosition(ccp(0,-2))for h,i in ipairs(a.proxy.
open_gold_list or{})do i[6]=h end a.goldRankList=a.proxy.open_gold_list or{}a.minOpenGoldData=a.proxy.open_gold_min or{}a:
tabsHandler(TAB_BTN_TYPE_1)local j=a.proxy.killInfoTads[1]if j then a.sendEnvelopeTipsItem:setData{uname=j[1],time=j[2],
quality=j[3]}end end function onLine(a)a.label_des:setVisible(true)a.image_reward:setVisible(true)a.Label_reward:setVisible(
true)a.label_rank:setVisible(true)end function offLine(a)a.panel_show2:setVisible(false)a.label_des:setVisible(false)a.
image_reward:setVisible(false)a.Label_reward:setVisible(false)a.label_rank:setVisible(false)a.label_hurtValue:setText(lang
"boss_1")end function tabsHandler(a,b)a.curTabType=b if b==TAB_BTN_TYPE_1 then a._listViewAdapter:resetData(a.rankList or{})a
.image_red_packet_worst:setVisible(false)else a._listViewAdapter:resetData(a.goldRankList)a.label_wasterName:setText(a.
minOpenGoldData[1]or lang"boss_2")local c=a.minOpenGoldData[2]or 2 a.label_wasterName:setColor(ccc3(g.qualityColourConst.
getColourByQualityId(tonumber(c))))a.label_wasterNum:setText(string.format("(%s)",g.util.dealNumToWanStr(a.minOpenGoldData[3]
)or 0))local d=false if a.minOpenGoldData[1]then d=true end a.image_red_packet_worst:setVisible(d)end end function initList(a
)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.ListView_show,BossRankingMessage,28,5,1,205,0
)end function initEnvelopeList(a)a._listEnvelopeViewAdapter=ListViewWithBaseCellAdapter:new()a._listEnvelopeViewAdapter:
regUI(a.listView_envelope,BossOpenEnvelopeTipsItem,150,5,1,200,0)a.listX=a.listView_envelope:getPositionX()a.listBgX=a.
image_redPacketBg:getPositionX()a.listBgWidth=a.image_redPacketBg:getSize().width a.listBgHeight=a.image_redPacketBg:getSize(
).height end function setListViewPos(a,b)if#b<3 then a.listView_envelope:setPositionX(a.listX+(a.listView_envelope:getSize().
width-105*#b-30*(#b-1))/2)a.image_redPacketBg:setSize(CCSizeMake(#b*220,a.listBgHeight))local c=10 if#b==2 then c=50 end a.
image_redPacketBg:setPositionX(a.listView_envelope:getPositionX()+#b*220/2-c)else a.listView_envelope:setPositionX(a.listX)a.
image_redPacketBg:setPositionX(a.listBgX)a.image_redPacketBg:setSize(CCSizeMake(a.listBgWidth,a.listBgHeight))end end
function onTopFiveRank(a,b)for c=1,10 do if b[c]then b[c][6]=c b[c][7]=1 if c<5 then a.topLists[c]=b[c]end if b[c][1]==g.
mainData.userdata.uname then local d=a.proxy:get_atker()if d and d.rank then d.rank=c a.label_rank:setText(string.format(lang
"boss_3",d.rank))end end end end a.rankList=b if a.curTabType==TAB_BTN_TYPE_1 then a._listViewAdapter:resetData(a.rankList)
end end function onOpenGoldRank(a,b)for c,d in ipairs(b.top)do d[6]=c end a.goldRankList=b.top a.minOpenGoldData=b.min if a.
curTabType==TAB_BTN_TYPE_2 then a._listViewAdapter:resetData(a.goldRankList)a.label_wasterName:setText(a.minOpenGoldData[1])
local e=a.minOpenGoldData[2]or 2 a.label_wasterName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(tonumber(e))))a.
label_wasterNum:setText(string.format("(%s)",g.util.dealNumToWanStr(a.minOpenGoldData[3])or 0))local f=false if a.
minOpenGoldData[1]then f=true end a.image_red_packet_worst:setVisible(f)end end function setRankName(a)local b=a.proxy.
yesterday_list local c for d,e in ipairs(b)do a["label_NO"..d]:setText(e.uname)a["label_NO"..d]:setColor(ccc3(g.
qualityColourConst.getColourByQualityId(e.quality)))end end function resetRankHurt(a)local b=a.proxy:get_atker()if not b or b
.rank==0 then a.label_rank:setText(lang"boss_4")else a.label_rank:setText(string.format(lang"boss_3",b.rank))end if b and b.
total_atk_hp then a.label_hurtValue:setText(b.total_atk_hp)else a.label_hurtValue:setText(0)end a.coef={}local c=0 local d=a.
proxy.dbConfigData.rank_sum_reward_grow local e=a.proxy:get_fiend()if e then if e.level then c=e.level-1 end end for f,h in
ipairs(d)do local i=h[3]*(c)a.coef[h[1]]=i end local j,k,l=a:getNextRankDataByRank(b.rank)local m=g.rewardManager:
getNumByTable(k.sum_highest_damage_reward[1])local n=g.rewardManager:getNumByTable(j.sum_highest_damage_reward[1])local o=a.
coef[k.sum_highest_damage_reward[1][1]]or 0 m=m+o n=n+o if b.rank<=l then a.Label_reward:setText(m)a.Label_goalRanking:
setText(string.format(lang"boss_5",j.rank[2]))a.Label_goalReward:setText(n)else a.Label_reward:setText(0)a.Label_goalRanking:
setText(string.format(lang"boss_5",l))a.Label_goalReward:setText(n)end end function getNextRankDataByRank(a,b)local c=a.proxy
:getRewardPreviewListData()local d=#c local e=c[d]local f=c[d]if b==0 then return e,f,c[d].rank[2]end local g g=function()if
c[d].rank[1]<=b and c[d].rank[2]>=b then e=c[d-1]if not e then e=c[1]end f=c[d]return end d=d-1 if d>0 then g()end end g()
return e,f,c[#c].rank[2]end function run(a)a:_prestigeChange()a:_updateShopRp()if a.infoItem then a.infoItem:run()end if a.
challengeItem then a.challengeItem:run()end local b=a:checkFiendGiftOpen()local c=g.mainData.bossData:checkBossOpenTime()a.
Image_des:setVisible(c)a.Image_des2:setVisible(not c)a.panel_show:setVisible(c or b)a.panel_show2:setVisible(c)a.img_desBg:
setVisible(not c and not b)a.checkBox_choose:setVisible(not c and not b)if not a.proxy.envelope_close then a.
listView_envelope:setVisible(c or b)end if not c and not b then a.image_redPacketBg:setVisible(false)end a.Image_rankingBg:
setVisible(c)if c then a.curMusic=a.fightMusic else a.curMusic=a.notOpenMusic end a.panel_ranking3:setVisible(not c)if b then
a.bossGiftItem:setTimeOverCbFun(function()a:run()end)a.bossGiftItem:run()a:showBossGift()a.panel_ranking3:setVisible(false)a.
tipsTab={}else a:showBoss()end a:setRankName()a.attacklimit=a.proxy:getAttackNumCdByUserLv()a:setActtackNum()if a.proxy:
getOffLineState()then a:offLine()else a:resetRankHurt()a:onLine()end end function setActtackNum(a)local b=a.proxy:get_atker()
a.lb_attackNum:setText(a.attacklimit-b.attack_num)end function backScene(a)a.isShouJi=false super.backScene(a)if a.infoItem
then a.infoItem:run()end if a.challengeItem then a.challengeItem:run()end local b=a:checkFiendGiftOpen()local c=g.mainData.
bossData:checkBossOpenTime()a.Image_des:setVisible(c)a.Image_des2:setVisible(not c)a.panel_show:setVisible(c or b)a.
panel_show2:setVisible(c)a.img_desBg:setVisible(not c and not b)a.Image_rankingBg:setVisible(c)a.checkBox_choose:setVisible(
not c and not b)if c then a.curMusic=a.fightMusic else a.curMusic=a.notOpenMusic end if b then a.bossGiftItem:
setTimeOverCbFun(function()a:run()end)a.bossGiftItem:run()a:showBossGift()else a:showBoss()end a:setActtackNum()a.
_resourcesUI:backShow()a.proxy.isFight=false if a.proxy:getOffLineState()then a:offLine()else a:resetRankHurt()a:onLine()end
end function hideScene(a)a.tipsTab={}super.hideScene(a)end function showBoss(a)a.bossGiftItem:setVisible(false)a.effect:
setVisible(false)a.infoItem:setVisible(true)a.challengeItem:setVisible(true)a.sprite:setVisible(true)a.bossBloodTipsItem:
setVisible(true)a.img_attackDes:setVisible(false)a.lb_attackNum:setVisible(false)local b=string.format("%sbig/%s.jpg",g.
resPathConst.PublicSource,"big_bg_boss")a.Image_bg:loadTexture(b)end function showBossGift(a)a.bossGiftItem:setVisible(true)a
.effect:setVisible(true)a.infoItem:setVisible(false)a.challengeItem:setVisible(false)a.sprite:setVisible(false)a.
bossBloodTipsItem:setVisible(false)a.img_attackDes:setVisible(false)a.lb_attackNum:setVisible(false)a.image_red_packet_worst:
setVisible(false)local b=string.format("%sbig/%s.jpg",g.resPathConst.PublicSource,"big_bg_bossmibao")a.Image_bg:loadTexture(b
)a.sendEnvelopeTipsItem:setType"closeShow"if#a.proxy.killInfoTads==0 then a.sendEnvelopeTipsItem:setItemVisible(false)end end
_B(_M,"_updateShopRp",2155)function checkFiendGiftOpen(a)local b=a.proxy:get_isOpenBox()return b end _B(_M,"_prestigeChange",
1398,"addBossSprite",5145)function createTabEvent(a)local b={}b.Button_close=function(...)if hasNotification(g.noteConst.
NETWORK_RECONNECT,a)then removeNotification(g.noteConst.NETWORK_RECONNECT,a)end a.proxy:leave(function()BarrageProxy:
leaveRoom(function()g.moduleManager.backScene()end)end)end b.Button_rank=function(...)if a.proxy:getOffLineState()then g.
tipsManager:showAlertSuspend(lang"boss_6")return end g.moduleManager.open(g.panelNameConst.ranklistPanel,{g.ranklistConst.
FIEND,g.ranklistConst.FIEND_RANK})end b.Button_shop=function(...)g.shopManager:openShopById(g.shopConst.SHOP_TYPE_ARENA)end b
.Button_rule=function(...)g.moduleManager.open(g.panelNameConst.introductionPanel,3)end b.Button_formation=function(...)g.
moduleManager.open(g.panelNameConst.formationPanel)end b.Button_barrage=function(...)g.moduleManager.open(g.panelNameConst.
barragePanel)end b.Button_red_packet=function(...)g.moduleManager.open(g.panelNameConst.bossSendEnvelopePanel)end return b
end function createTabSound(a)local b={}b.Button_close=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_rank=g.soundConst.
SOUND_UI_PAIHANGBANG b.Button_shop=g.soundConst.SOUND_SHOP b.Button_rule=g.soundConst.SOUND_UI_NORMAL_CLICK b.
Button_formation=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_barrage=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_red_packet=g
.soundConst.SOUND_UI_NORMAL_CLICK return b end function onBossMsg(a,b)if b[1]==g.mainData.userdata.uname then return end a:
resetBossHP(b[4],b[5])if a.proxy.isFight then return end if#a.tipsTab>200 then a.tipsTab={}end table.insert(a.tipsTab,b)local
c c=function()a.isTips=true if a.tipsTab and a.tipsTab[1]then a:showTips(a.tipsTab[1])table.remove(a.tipsTab,1)g.util:
performWithDelay(a.panel,c,.05)else a.isTips=false end end if not a.isTips then c()end end function onOverRank(a,b)a:
closeTime()a.tipsTab={}g.moduleManager.close(g.panelNameConst.bossSpendTipsPanel)if a.challengeItem then a.challengeItem:
stopAutoAttack()end if not a.proxy:getOffLineState()then local c=a.proxy:get_atker()c.rank=b[1]else a:run()a:stopMusic()a:
playMusic()return end local d={}d.cbFun=function()a:run()a:stopMusic()a:playMusic()g.loadingManager:hideSwitchLoading()end g.
loadingManager:showSwitchLoading(d.cbFun)end function resetBossHP(a,b,c)local d=a.proxy:get_fiend()if d and d.boss_id~=c then
return end if d and d.hp then d.hp=tonumber(b)end end function removeTips(a,b)if b then b:dispose()if b then b:
removeFromParentAndCleanup(true)end end end function _initAutoBossBtn(a)if a._autoBossBtn and not tolua.isnull(a._autoBossBtn
)and a._skipBossSceneBtn and not tolua.isnull(a._skipBossSceneBtn)then a:_updateAutoBossBtn()return end if not a.panel or
tolua.isnull(a.panel)then return end if not a._autoBossBtn or tolua.isnull(a._autoBossBtn)then local b=Layout:create()b:
setSize(CCSize(196,32))b:setBackGroundColorType(LAYOUT_COLOR_SOLID)b:setBackGroundColor(ccc3(22,28,42))b:
setBackGroundColorOpacity(235)b:setTouchEnabled(true)b:setPosition(ccp(264,600))b:setZOrder(999)local c=CCLayerColor:create(
ccc4(235,190,60,240),200,36)c:setPosition(ccp(-2,-2))c:setZOrder(-2)b:addNode(c,-2)local d=CCLayerColor:create(ccc4(22,28,42,
235),196,32)d:setPosition(ccp(0,0))d:setZOrder(-1)b:addNode(d,-1)local e=Label:create()e:setFontSize(15)e:setAnchorPoint(ccp(
.5,.5))e:setPosition(ccp(98,16))e:setZOrder(10)pcall(function()g.util.addLabelStroke(e,ccc3(0,0,0))end)b:addChild(e)a.
_autoBossBtn=b a._autoBossLbl=e a._autoBossBgNode=d a._autoBossBorderNode=c a.panel:addChild(b)b:addTouchEventListener(
function(b,c)if c==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)if a.challengeItem
and not tolua.isnull(a.challengeItem)then if a.challengeItem.isAuto then a.challengeItem:stopAutoAttack()else a.challengeItem
.isAuto=true if a.challengeItem.setAutoBtnState then a.challengeItem:setAutoBtnState()end if not a.challengeItem.isCD and a.
challengeItem.attack then a.challengeItem:attack()end end end a:_updateAutoBossBtn()end end)end if not a._skipBossSceneBtn or
tolua.isnull(a._skipBossSceneBtn)then local f=Layout:create()f:setSize(CCSize(196,32))f:setBackGroundColorType(
LAYOUT_COLOR_SOLID)f:setBackGroundColor(ccc3(22,28,42))f:setBackGroundColorOpacity(235)f:setTouchEnabled(true)f:setPosition(
ccp(264,560))f:setZOrder(999)local h=CCLayerColor:create(ccc4(90,210,255,240),200,36)h:setPosition(ccp(-2,-2))h:setZOrder(-2)
f:addNode(h,-2)local i=CCLayerColor:create(ccc4(18,48,68,235),196,32)i:setPosition(ccp(0,0))i:setZOrder(-1)f:addNode(i,-1)
local j=Label:create()j:setFontSize(15)j:setAnchorPoint(ccp(.5,.5))j:setPosition(ccp(98,16))j:setZOrder(10)pcall(function()g.
util.addLabelStroke(j,ccc3(0,0,0))end)f:addChild(j)a._skipBossSceneBtn=f a._skipBossSceneLbl=j a._skipBossSceneBgNode=i a.
_skipBossSceneBorderNode=h a.panel:addChild(f)f:addTouchEventListener(function(b,c)if c==TOUCH_EVENT_ENDED then AudioEngine.
playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)if a.proxy and a.proxy.isSkipFightScene and a.proxy.setSkipFightScene then
a.proxy:setSkipFightScene(not a.proxy:isSkipFightScene())end a:_updateAutoBossBtn()end end)end a:_updateAutoBossBtn()end
function _updateAutoBossBtn(a)if a._autoBossLbl and not tolua.isnull(a._autoBossLbl)then local b=(a.challengeItem and not
tolua.isnull(a.challengeItem)and a.challengeItem.isAuto)and true or false if b then a._autoBossLbl:setText
"[Auto Đánh Boss: BẬT]"a._autoBossLbl:setColor(ccc3(80,255,80))if a._autoBossBgNode and not tolua.isnull(a.
_autoBossBgNode)then a._autoBossBgNode:setColor(ccc3(15,75,25))end if a._autoBossBorderNode and not tolua.isnull(a.
_autoBossBorderNode)then a._autoBossBorderNode:setColor(ccc3(80,255,80))end else a._autoBossLbl:setText
"[Auto Đánh Boss: TẮT]"a._autoBossLbl:setColor(ccc3(255,225,60))if a._autoBossBgNode and not tolua.isnull(a.
_autoBossBgNode)then a._autoBossBgNode:setColor(ccc3(22,28,42))end if a._autoBossBorderNode and not tolua.isnull(a.
_autoBossBorderNode)then a._autoBossBorderNode:setColor(ccc3(235,190,60))end end end if a._skipBossSceneLbl and not tolua.
isnull(a._skipBossSceneLbl)then local c=(a.proxy and a.proxy.isSkipFightScene)and a.proxy:isSkipFightScene()or true if c then
a._skipBossSceneLbl:setText"[Skip Màn Đánh 0s: BẬT]"a._skipBossSceneLbl:setColor(ccc3(100,240,255))if a.
_skipBossSceneBgNode and not tolua.isnull(a._skipBossSceneBgNode)then a._skipBossSceneBgNode:setColor(ccc3(16,62,84))end if a
._skipBossSceneBorderNode and not tolua.isnull(a._skipBossSceneBorderNode)then a._skipBossSceneBorderNode:setColor(ccc3(90,
220,255))end else a._skipBossSceneLbl:setText"[Skip Màn Đánh 0s: TẮT]"a._skipBossSceneLbl:setColor(ccc3(210,210,210))if
a._skipBossSceneBgNode and not tolua.isnull(a._skipBossSceneBgNode)then a._skipBossSceneBgNode:setColor(ccc3(36,36,44))end if
a._skipBossSceneBorderNode and not tolua.isnull(a._skipBossSceneBorderNode)then a._skipBossSceneBorderNode:setColor(ccc3(140,
140,155))end end end end local c=initlayout function initlayout(a,...)if c then c(a,...)end a:_initAutoBossBtn()end local d=
run function run(a,...)if d then d(a,...)end a:_initAutoBossBtn()a:_updateAutoBossBtn()end local e=backScene function
backScene(a,...)if e then e(a,...)end a:_initAutoBossBtn()a:_updateAutoBossBtn()end local f=dispose function dispose(a,...)a.
_autoBossBtn=nil a._autoBossLbl=nil a._autoBossBgNode=nil a._autoBossBorderNode=nil a._skipBossSceneBtn=nil a.
_skipBossSceneLbl=nil a._skipBossSceneBgNode=nil a._skipBossSceneBorderNode=nil if f then return f(a,...)end end if not
_patchedV1192_6_BossScene then _patchedV1192_6_BossScene=true local k,l,m,n,o,p,q=_G.type,_G.tonumber,_G.tostring,_G.pairs,_G
.ipairs,_G.next,_G.pcall function showTips(a,b,c)if a.infoItem then a.infoItem:resetHpData()end if a.bossBloodTipsItem then a
.bossBloodTipsItem:showItem(b,c)end if a.sprite and not a.isShouJi then local d=a.proxy and a.proxy:get_fiend()if not d or
not d.hp or not d.max_hp or d.max_hp<=0 then return end if(d.hp/d.max_hp)*100>5 then return end a.isShouJi=true a.sprite:
playAnimation("SHOUJI",false)if a.sounds and#a.sounds>=2 then AudioEngine.playEffectByID(a.sounds[math.random(2)])end if a.
panel and not(tolua and tolua.isnull and tolua.isnull(a.panel))then g.motionManager:shakeScreen(a.panel,5)end if a.sprite.
animation and not(tolua and tolua.isnull and tolua.isnull(a.sprite.animation))then a.sprite.animation:setColor(ccc3(255,0,0))
local e=CCArray:create()e:addObject(CCTintTo:create(.4,255,255,255))a.sprite.animation:runAction(CCSequence:create(e))g.
motionManager:shakeScreen(a.sprite,1)a.sprite:addEventListener(g.spineEventConst.COMPLETE_EVENT,function()if not(tolua and
tolua.isnull and tolua.isnull(a.sprite))then a.sprite:playAnimation("STAND",true)end if a.panel and not(tolua and tolua.
isnull and tolua.isnull(a.panel))then g.util:performWithDelay(a.panel,function()a.isShouJi=false end,.2)else a.isShouJi=false
end end)else if _G.__scheduleDummyTimerV1192_6 then _G.__scheduleDummyTimerV1192_6(.2,function()a.isShouJi=false end,a.panel)
else a.isShouJi=false end end end end end end end,true)_R("game/modules/boss/bossGift/BossGiftItem",function(...)module(...,
_SU"BaseUI",_PS)BossGiftListCell=_RM"boss.bossGift.BossGiftListCell"BossProxy=_RM"boss.BossProxy"LessTimeLabelAdapter=require
"ui.LessTimeLabelAdapter"UIEffectUtil=require"ui.UIEffectUtil"ListViewWithBaseCellAdapter=require
"ui.ListViewWithBaseCellAdapter"molongbaoxiangTX="common/molongbaoxiangTX"function ctor(a)super.ctor(a)a.tipsTab={}a.proxy=
BossProxy:ins()a:loadRes()a:initlayout()a:initList()a:run()g.network:regPushCallback(g.netConst.SC_BOSS_GET_GOOD_ITEM,
function(b)if g.mainData.userdata.uname~=b[3]then a:onMsg(b)end end)end function loadRes(a)g.assetManager:loadRes(
molongbaoxiangTX)end function removeRes(a)g.assetManager:removeRes(molongbaoxiangTX)end function initlayout(a)a.panel=g.
baseJsonUI:new"UI_boss_treasuresBox"a:addChild(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())a.label_title=a.panel:getUIByName"Label_title"a.label_name=a.panel:getUIByName"Label_name"a.label_num=a.
panel:getUIByName"Label_num"a.img_box=a.panel:getUIByName"Image_box"a.armature=UIEffectUtil:playArmature("molongbaoxiangTX",
nil,ccp(0,0),0,a.img_box)a.label_des3=a.panel:getUIByName"Label_des3"a.label_des4=a.panel:getUIByName"Label_des4"a.
label_rewardDes=a.panel:getUIByName"Label_rewardDes"a.image_explain=a.panel:getUIByName"Image_explain"a.image_info=a.panel:
getUIByName"Image_info"a.image_titleBg=a.panel:getUIByName"Image_titleBg"a.image_numBg=a.panel:getUIByName"Image_numBg"a.
label_name=a.panel:getUIByName"Label_name"a.label_num=a.panel:getUIByName"Label_num"a.image_info:setVisible(false)a.
image_titleBg:setVisible(false)a.label_name:setVisible(false)a.label_num:setVisible(false)a.image_numBg:setVisible(false)g.
util.addLabelStroke(a.label_num,ccc3(0,0,0))g.util.addLabelStroke(a.label_des3,ccc3(0,0,0))g.util.addLabelStroke(a.label_des4
,ccc3(0,0,0))g.util.addLabelStroke(a.label_name,ccc3(0,0,0))g.util.addLabelStroke(a.label_title,ccc3(0,0,0))g.util.
addLabelStroke(a.label_rewardDes,ccc3(0,0,0))a.listView_list=a.panel:getUIByName"ListView_show"end function run(a)a.atker=a.
proxy:get_atker()a:setTime()a.limitNum=a.proxy:getOpenBoxLimitNumByRank()end function setTimeOverCbFun(a,b)a.timeOverFun=b
end function setOpenNum(a)local b=a.limitNum-a.atker.open_box_num a.label_num:setText(string.format("%s/%s",b,a.limitNum))if
b==0 then a.armature:setVisible(false)end end function initList(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a.
_listViewAdapter:regUI(a.listView_list,nil,36,5,1)a._listViewAdapter:regCellCreater(a.cellCreater,a)a:sort(a.proxy.box_record
)a._listViewAdapter:resetData(a.proxy.box_record)a._listViewAdapter:jumpToPercent(100)end function sort(a,b)table.sort(b,
function(a,b)if a[5]~=b[5]then return a[5]<b[5]end end)end function onMsg(a,b)if#a.tipsTab>300 then a.tipsTab={}end table.
insert(a.tipsTab,b)if a.isTips then return end local c c=function()a.isTips=true local b=a.tipsTab[1]if b then if#a.proxy.
box_record>=20 then table.remove(a.proxy.box_record,1)a._listViewAdapter:removeDataAt(1)end table.insert(a.proxy.box_record,b
)a._listViewAdapter:addData(b)a._listViewAdapter:scrollToPercent(100,.05)table.remove(a.tipsTab,1)g.util:performWithDelay(a.
panel,c,.05)else a.isTips=false end end if not a.isTips then c()end a.image_info:setVisible(true)a.image_titleBg:setVisible(
true)end _B(_M,"setTime",5794)function getLessTime(a)local b=a.proxy.dbConfigData local c=g.timeUtil:getToday0AmTimeStamp(g.
timeManager:getServerTime())local d=b.box_exist_cd local e=g.timeUtil:getSecondByStr(b.exist_time[2])local f=c+d+e-g.
timeManager:getServerTime()if f<0 then f=0 end return f end function _lessTimerChangeFunc(a,b)return string.format(lang
"boss_31",g.timeUtil:getTimeString(b))end function _lessTimerComplete(a)if a._timeLblAdapter then a._timeLblAdapter:dispose()
a._timeLblAdapter=nil end if a.timeOverFun then a.timeOverFun()end a.tipsTab={}end function cellCreater(a)local b=a.
_listViewAdapter:getCellByCellTypeFromPool"BossGiftListCell"if b~=nil then return b end b=BossGiftListCell:new()b:setCellType
"BossGiftListCell"return b end function createTabEvent(a)local b={}b.Button_challenge2=function(...)a:openBox(false)end b.
Image_explain=function(...)g.moduleManager.open(g.panelNameConst.introductionPanel,5)end b.Button_receiveAll=function(...)a:
openBox(true)end return b end function openBox(a,b)if a.proxy.isNotRank then g.tipsManager:showAlertSuspend(lang"boss_32")
return end if a.atker.open_box_num>=a.limitNum then g.tipsManager:showAlertSuspend(lang"boss_33")return end if g.mainData.
bagData:checkBagIsFull()then return end local c=function(b)if b==0 then a.label_num:setText(string.format("%s/%s",b,b))else a
:setOpenNum()a:showSelfGetItem(b)end a.label_name:setVisible(true)a.label_num:setVisible(true)a.image_info:setVisible(true)a.
image_titleBg:setVisible(true)a.image_numBg:setVisible(true)end a.proxy:openBox(b,c)end function showSelfGetItem(a,b)local c=
g.mainData.userdata.uname for d,e in ipairs(b)do local f=e[1]if f==g.priceTypeConst.ITEM then local h=e[2]local i=e[3]local j
=g.priceIconFactory:getPriceQualityByTypeAndID(g.priceTypeConst.ITEM,h)if j>3 then local k=g.mainData.herosData:
getMajorHeroInfo()local l=k:getQuality()local m={h,i,c,l}a:onMsg(m)end end end end function createTabSound(a)local b={}b.
Button_challenge2=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_receiveAll=g.soundConst.SOUND_UI_NORMAL_CLICK return b end _B(
_M,"createInstance",239)function dispose(a)a:removeRes()g.network:removePushCallback(g.netConst.SC_BOSS_GET_GOOD_ITEM)if a.
_timeLblAdapter then a._timeLblAdapter:dispose()a._timeLblAdapter=nil end super.dispose(a)end end)_R(
"game/modules/boss/bossGift/BossGiftListCell",function(...)module(...,_SU"BaseListViewCell",_PS)function ctor(a)a.panel=g.
baseJsonUI:new("UI_boss_treasureMessage")a:addChild(a.panel)a.Label_name=a.panel:getUIByName("Label_name")a.Label_des=a.panel
:getUIByName("Label_des")a.Label_item=a.panel:getUIByName("Label_damage")a.Panel_icon=a.panel:getUIByName("Panel_icon")g.util
.addLabelStroke(a.Label_name,ccc3(0,0,0))g.util.addLabelStroke(a.Label_des,ccc3(0,0,0))g.util.addLabelStroke(a.Label_item,
ccc3(0,0,0))end function setData(a,b)local c=b a.itemId=c[1]a.itemNum=c[2]a.uname=c[3]a.uquality=c[4]a.Label_name:setText(a.
uname)a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.uquality)))local d=g.priceIconFactory:
getPriceQualityByTypeAndID(g.priceTypeConst.ITEM,a.itemId)a.Label_item:setText(string.format("x%s",a.itemNum))a.Label_item:
setColor(ccc3(g.qualityColourConst.getColourByQualityId(d or 1)))local e=a.Label_name:getSize()a.Label_des:setPosition(ccp(e.
width+1,6))local f=a.Label_des:getSize()a.Panel_icon:setPosition(ccp(a.Label_des:getPositionX()+f.width+1,1))local h=a.
Panel_icon:getSize()a.Label_item:setPosition(ccp(a.Panel_icon:getPositionX()+h.width+1,6))a:createIcon({g.priceTypeConst.ITEM
,a.itemId,a.itemNum})end function createIcon(a,b)if a._icon==nil then a._icon=g.priceIconFactory:createIconByTable(b,g.
priceTypeConst.TYPE_6,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a._icon:setBgVisible(false)a.Panel_icon:addChild(a.
_icon)else a._icon:removeFromParentAndCleanup(true)a._icon=nil a:createIcon(b)end end _B(_M,"dispose",3081)end)_R(
"game/modules/boss/panel/BossOpenEnvelope",function(...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=require
"ui.ListViewWithBaseCellAdapter"BossProxy=_RM"boss.BossProxy"UIEffectUtil=require"ui.UIEffectUtil"EnvelopeFetchItem=_RM
"envelope.EnvelopeFetchItem"POSCONST_ENVELOPE_UP={x=-239,y=-65,w=478,h=198,yDiff=150}POSCONST_ENVELOPE_DOWN={x=0,y=-65,yDiff=
150}FrameRate=UIEffectUtil.FrameRate ARM_PATH="envelope/"ENVELOPE_OPEN_ARM="qianghongbaoTX_kaiqi"_B(_M,"dispose",965)function
ctor(a,b,c)super.ctor(a,b,c) if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.initData=c a.isPlayMotion=true a.proxy=BossProxy:ins()a:initlayout()a:setOutSideClose(true)end
_B(_M,"initlayout",4431)function initComp(a)local b=a.initData a.envelopeBackPnl=a.panel:getUIByName"Panel_envelopeBack"a.
envelopeUpImg=a.panel:getUIByName"Image_envelopeUp"a.envelopeUpPnl=a.panel:getUIByName"Panel_envelopeUp"a.envelopeDownImg=a.
panel:getUIByName"Image_envelopeDown"a.headPnl=a.panel:getUIByName"Panel_head"a.nameLab=a.panel:getUIByName"Label_name"a.
label_lGotten=a.panel:getUIByName"Label_lGotten"a.getNumLab=a.panel:getUIByName"Label_getNumber"a.getNumLab:setVisible(false)
a.label_lGotten:setVisible(false)a.goldLab=a.panel:getUIByName"Label_gold"a.zeroGoldLab=a.panel:getUIByName"Label_zero"a.
recordLV=a.panel:getUIByName"ListView_record"a.confirmBtn=a.panel:getUIByName"Button_confirm"a.touchPnl=a.panel:getUIByName
"Panel_touch"a.lGetListLab=a.panel:getUIByName"Label_lGetList"g.util.addLabelStrokeHex(a.nameLab,"000000",1)a.confirmBtn:
enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)a.recordLVA=ListViewWithBaseCellAdapter:new()a.recordLVA:regUI(a.recordLV,
EnvelopeFetchItem,100,0,1,478,0)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())local c=
b.info a.nameLab:setText(c.uname)a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(c.quality)))if b.gold==0
then a.zeroGoldLab:setVisible(true)a.goldLab:setVisible(false)else a.zeroGoldLab:setVisible(false)a.goldLab:setVisible(true)a
.goldLab:setText(string.format(lang"boss_29",b.gold))end local d=g.priceIconFactory:createIconById(g.priceTypeConst.HERO,c.
utid,1,g.priceTypeConst.TYPE_5,false,g.priceTypeConst.TIPS_TYPE_NONE)a:addUserHead(d)a:setListData(b)if a.isPlayMotion then a
.touchPnl:setTouchEnabled(true)a:playMotion()end end function setListData(a,b)table.sort(b.list,function(a,b)if tonumber(a.
gold)~=tonumber(b.gold)then return tonumber(a.gold)>tonumber(b.gold)end end)a.recordLVA:resetData(b.list)end function
playMotion(a)a.envelopeBackPnl:setScale(1)a.lGetListLab:setVisible(true)a.confirmBtn:setVisible(true)a.touchPnl:
setTouchEnabled(false)if true then return end end _B(_M,"initMotion",6772)function playEnvelopeExtend(a,b)if a.
envelopeExtendTimer~=-1 then g.timerManager:removeTimer(a.envelopeExtendTimer)a.envelopeExtendTimer=-1 end local c=0 local d=
15 local function e()c=c+1 if a.envelopeUpPnl and tolua.isnull(a.envelopeUpPnl)then return end a.envelopeUpPnl:setSize(
CCSizeMake(POSCONST_ENVELOPE_UP.w,POSCONST_ENVELOPE_UP.h+POSCONST_ENVELOPE_UP.yDiff*c/d*2))a.envelopeUpPnl:setPosition(ccp(
POSCONST_ENVELOPE_UP.x,POSCONST_ENVELOPE_UP.y-POSCONST_ENVELOPE_UP.yDiff*c/d))a.envelopeUpImg:setPosition(ccp(
POSCONST_ENVELOPE_UP.w/2,POSCONST_ENVELOPE_UP.h/2-POSCONST_ENVELOPE_UP.yDiff+POSCONST_ENVELOPE_UP.yDiff*c/d*2))a.
envelopeDownImg:setPosition(ccp(POSCONST_ENVELOPE_DOWN.x,POSCONST_ENVELOPE_DOWN.y-POSCONST_ENVELOPE_UP.yDiff*c/d))end a.
envelopeExtendTimer=g.timerManager:addTimer(1/20,e,b,d)end _B(_M,"createTabEvent",2445,"createTabSound",1819,"addUserHead",
2859,"addOpenArm",5197)function clear(a)a:removeRes()if a.envelopeExtendTimer~=-1 then g.timerManager:removeTimer(a.
envelopeExtendTimer)a.envelopeExtendTimer=-1 end super.clear(a)end _B(_M,"loadRes",1881,"removeRes",1883)function getName(a)
return g.panelNameConst.bossOpenEnvelope end end)_R("game/modules/boss/panel/BossSendEnvelopePanel",function(...)module(...,
_SU"BasePanel",_PS)BossProxy=_RM"boss.BossProxy"_B(_M,"dispose",965)function ctor(a)super.ctor(a)a.proxy=BossProxy:ins()a:
initlayout()a:setOutSideClose(true)end function initlayout(a)a.panel=g.baseJsonUI:new("UI_boss_grant_redPacket")a:addWidget(a
.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.Button_send=a.panel:
getUIByName("Button_send")a.Button_send:enableTitleStroke(ccc3(0xbe,0x36,0),2,true)end function createTabEvent(a)local b={}b[
"Button_send"]=function(...)local b=function()if a.close then a:close()end end a.proxy:sendKillEnvelope(b)end return b end
function createTabSound(a)local b={}b["Button_send"]=g.soundConst.SOUND_UI_NORMAL_BACK return b end function getName(a)return
g.panelNameConst.bossSendEnvelopePanel end end)_R("game/modules/boss/tips/BossBloodTipsItem",function(...)module(...,_SU
"BaseUI",_PS)BossProxy=_RM"boss.BossProxy"function ctor(a)super.ctor(a)a.armatures={}a.proxy=BossProxy:ins()a.motion_id_map={
}a.sounds={1000037,1000038,1000039}a.areaX=50 a.areaY=50 end _B(_M,"initlayout",2)function showItem(a,b,c)local d=a:
_newBloodItem(b,c)a:_palyArmature(d)end function _newBloodItem(a,b,c)local d=g.baseJsonUI:new("UI_boss_message")a:addChild(d)
d.label_name=d:getUIByName("Label_name")d.panel_position=d:getUIByName("Panel_position")g.util.addLabelStroke(d.label_name,
ccc3(0,0,0))local e=nil if c then AudioEngine.playEffectByID(1000040)e=g.baseNumberImage:new(g.numberImageConst.BOSS_TYPE,0)
else AudioEngine.playEffectByID(a.sounds[math.random(3)])e=g.baseNumberImage:new(g.numberImageConst.FIGHT_PUGONG,0)end e:
setPosition(ccp(1,0))e:setAnchorPoint(CCPoint(0.5,0))d.panel_position:addChild(e)d.label_name:setText(b[1])d.label_name:
setColor(ccc3(g.qualityColourConst.getColourByQualityId(tonumber(b[2]))))e:setText(string.format("-%s",b[3]))return d end
function _palyArmature(a,b)local c=math.random(0,50)*8 local d=math.random(0,50)*8 a:addAttackEffect(b)b:setPosition(ccp(c,d)
)b.panel_position:setScale(.4)b.label_name:setScale(.3)local e=CCArray:create()e:addObject(CCScaleTo:create(3/60,1.5))e:
addObject(CCScaleTo:create(9/60,1))e:addObject(CCDelayTime:create(43/60))e:addObject(CCScaleTo:create(2/60,.35))e:addObject(
CCCallFunc:create(function()b:removeFromParentAndCleanup(true)end))b.panel_position:runAction(CCSequence:create(e))local f=
CCArray:create()f:addObject(CCScaleTo:create(3/60,1.2))f:addObject(CCScaleTo:create(9/60,1))f:addObject(CCDelayTime:create(43
/60))f:addObject(CCScaleTo:create(2/60,.3))b.label_name:runAction(CCSequence:create(f))end function addAttackEffect(a,b)local
c=#a.proxy.dbConfigData["hit_effect"]local d=math.random(c)local e=a.proxy.dbConfigData["hit_effect"][d]local f=g.
databaseManager.effectReader:getRowById(e)local h=f.effect a:loadArmatureRes(string.format("MagicEffect/%s",h))local i={}i.
type=g.modelConst.MT_EFFECT i.motion_id=h local j=g.actionDisplayManager:creatActionSprite(i)j:setEffectInfo(f.id)j:
setCallBack(function()j:removeFromParentAndCleanup(true)end)j:play()j:setPosition(ccp(100,10))b:addNode(j,-3)end function
loadArmatureRes(a,b)if(a.motion_id_map[b]==nil)then g.assetManager:loadRes(b)a.motion_id_map[b]=true end end function
clearArmatureRes(a)for b,c in pairs(a.motion_id_map)do g.assetManager:removeRes(b)end end _B(_M,"createInstance",239)function
dispose(a)a:clearArmatureRes()a.proxy=nil super.dispose(a)end end)_R("game/modules/boss/tips/BossLevelUpTipsItem",function(
...)module(...,_SU"BaseUI",_PS)UIEffectUtil=_RU"UIEffectUtil"molongTX_shengji="common/molongTX_shengji"function ctor(a)a:
initlayout()a:loadRes()end function initlayout(a)a:addTransparentBlock()end function loadRes(a)g.assetManager:loadRes(
molongTX_shengji)end function removeRes(a)g.assetManager:removeRes(molongTX_shengji)end function addTransparentBlock(a)a.
_basePanelLayoutBg=Layout:create()a._basePanelLayoutBg:setSize(g.config.designSize);a._basePanelLayoutBg:
setBackGroundColorType(LAYOUT_COLOR_SOLID)a._basePanelLayoutBg:setBackGroundColor(ccc3(0,0,0))a._basePanelLayoutBg:
setBackGroundColorOpacity(0)a._basePanelLayoutBg:setTouchEnabled(true)a:addChild(a._basePanelLayoutBg);a._basePanelLayoutBg:
setZOrder(-2);g.util:adapterNodePosition(a._basePanelLayoutBg,false)end _B(_M,"setBlackBg",3647)function initIcon(a)local b=g
.resPathConst.PublicSource.."word/public_word_dengjitisheng.png"a.icon=ImageView:create()a.icon:setAnchorPoint(CCPoint(0.5,
0.5));a.icon:loadTexture(b)a:addChild(a.icon)a.icon:setVisible(false)end function showTips(a)a:setVisible(true)AudioEngine.
playEffectByID(477)local b=function()a:moveEnd()end local c=g.config.fixSize.width/2+20 local d=g.config.fixSize.height/2
UIEffectUtil:playArmatureOnce("molongTX_shengji",nil,ccp(c,d-200),16,a,0,b)end _B(_M,"createInstance",239)function moveEnd(a)
a:setVisible(false)end function dispose(a)a._basePanelLayoutBg=nil a:removeRes()super.dispose(a)end end)_R(
"game/modules/boss/tips/BossOpenEnvelopeTipsItem",function(...)module(...,_SU"BaseListViewCell",_PS)BossProxy=_RM
"boss.BossProxy"function ctor(a)a.proxy=BossProxy:ins()super.ctor(a)a:initlayout()end function initlayout(a)a.panel=g.
baseJsonUI:new("UI_boss_redPacket_entrance")a:addChild(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())end function createTabEvent(a)local b={}b["Button_rob_redPacket"]=function(...)if a.
proxy:getOffLineState()then g.tipsManager:showAlertSuspend(lang("boss_6"))if a.closeSelfFun then a.closeSelfFun(a.data[
"bossId"],true)end return end if a.proxy:checkOpenEnvelopelimit()then g.tipsManager:showAlertSuspend(lang("boss_24"))if a.
closeSelfFun then a.closeSelfFun(a.data["bossId"],true)end return end local b=function(b)if b=="empty"then g.tipsManager:
showAlertSuspend(lang("boss_25"))elseif b=="time_over"then g.tipsManager:showAlertSuspend(lang("boss_26"))else g.mainData.
userdata:addGoldRecharge(b.gold)g.moduleManager.open(g.panelNameConst.bossOpenEnvelope,b)if b.pet[1]then local c=g.
databaseManager.petFragmentInfoReader:getRowById(b.pet[2])local d=g.qualityColourConst.getColorStrByQid(c["quality"])local e=
string.format(lang("boss_27"),d,c["name"],b.pet[3])g.alertSuspend:showRichTextAlert(e)g.moduleManager.open(g.panelNameConst.
gainItemListInfoPanel,{b.pet})g.rewardManager:addRewardsByFixTb({b.pet},false)end end if a.closeSelfFun then a.closeSelfFun(a
.data["bossId"],false,b.gold)end end a.proxy:openKillEnvelope(a.data["bossId"],b)end return b end function createTabSound(a)
local b={}b["Button_rob_redPacket"]=g.soundConst.SOUND_RANKLIST_PRAISE return b end function setData(a,b)a.data=b a.
closeSelfFun=b["fun"]end _B(_M,"dispose",965)end)_R("game/modules/boss/tips/BossSendEnvelopeTipsItem",function(...)module(...
,seeall("lib.Class"),_PS)LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"BossProxy=_RM"boss.BossProxy"function ctor(a)a.proxy=
BossProxy:ins()super.ctor(a)end function regUI(a,b,c,d)a.item=b a.nameLb=c a.timeLb=d a.type=""a:setItemVisible(false)end
function setType(a,b)a.type=b end function setData(a,b)a.uname=b["uname"]a.quality=b["quality"]a.nameLb:setText(a.uname)a.
nameLb:setColor(ccc3(g.qualityColourConst.getColourByQualityId(tonumber(a.quality))))a.time=b["time"]+60-g.timeManager:
getServerTime()if a.time>0 then a:setTime()else a.timeLb:setText(string.format(lang("boss_28"),"00:00"))end a:setItemVisible(
true)end function stopTime(a,b)if a._timeLblAdapter then a._timeLblAdapter:dispose()a._timeLblAdapter=nil end a.timeLb:
setText(string.format(lang("boss_28"),"00:00"))if b then local c=false for d,e in ipairs(a.proxy.killInfoTads)do if e[1]==b
and not c then table.remove(a.proxy.killInfoTads,d)c=true end end else table.remove(a.proxy.killInfoTads,1)end local f=a.
proxy.killInfoTads[1]if f then a:setData({uname=f[1],time=f[2],quality=f[3]})else a:setItemVisible(false)end if a.type==
"closeShow"then a:setItemVisible(false)end end function setTime(a)if a._timeLblAdapter then a._timeLblAdapter:dispose()a.
_timeLblAdapter=nil end a.timeLb:setText(string.format(lang("boss_28"),"00:00"))a._timeLblAdapter=LessTimeLabelAdapter:new()a
._timeLblAdapter:regInfo(a.timeLb,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)a._timeLblAdapter:setLessTime(a:
getLessTime())end function getLessTime(a)return a.time end function _lessTimerChangeFunc(a,b)return string.format(lang(
"boss_28"),g.timeUtil:getTimeMinuteString(b))end function _lessTimerComplete(a)a.timeLb:setText(string.format(lang("boss_28")
,"00:00"))if a._timeLblAdapter then a._timeLblAdapter:dispose()a._timeLblAdapter=nil end end function setItemVisible(a,b)a.
item:setVisible(b)end function dispose(a)a.proxy=nil if a._timeLblAdapter then a._timeLblAdapter:dispose()a._timeLblAdapter=
nil end end end)_R("game/modules/boss/tips/BossSpendTipsPanel",function(...)module(...,_SU"BasePanel",_PS)BossProxy=_RM
"boss.BossProxy"function ctor(a,b,c,d)super.ctor(a,b,c,d) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.proxy=BossProxy:ins()a.goldNum=c["gold"]a.fun=c["fun"]a:
initlayout()a:setOutSideClose(true)end function initlayout(a)a.panel=g.baseJsonUI:new("UI_boss_hint")a:addWidget(a.panel)a.
panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_des=a.panel:getUIByName(
"Label_des")a.label_num=a.panel:getUIByName("Label_num")a.label_des2=a.panel:getUIByName("Label_des2")a.label_title=a.panel:
getUIByName("Label_title")a.label_des3=a.panel:getUIByName("Label_des3")a.checkBox_choose=a.panel:getUIByName(
"CheckBox_choose")local function b(b,c)if c==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
end if c==CHECKBOX_STATE_EVENT_SELECTED then a.proxy.isSpendTips=false elseif c==CHECKBOX_STATE_EVENT_UNSELECTED then a.proxy
.isSpendTips=true end end a.checkBox_choose:addEventListenerCheckBox(b)a.button_confirm=a.panel:getUIByName("Button_confirm")
a.button_cancel=a.panel:getUIByName("Button_cancel")a.button_confirm:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)a.
button_cancel:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)a.label_num:setText(a.goldNum)local c=a.label_num:getSize()a.
label_des2:setPosition(ccp(c.width+25,-2))end _B(_M,"createTabEvent",5167,"createTabSound",3349)function getName(a)return g.
panelNameConst.bossSpendTipsPanel end function dispose(a)a.proxy=nil end end)_R("game/modules/boss/tips/BossTipsItem",
function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",2295)function setEndFunc(a,b)a.fn=b end _B(_M,"initlayout",7836,
"setData",5171,"actonScaleArray",7404,"actonScaleArray2",3326)function actonMoveArray(a)local b=CCCallFunc:create(function()a
:dispose()if a.fn then a.fn()end end)local c=CCMoveTo:create(.2,ccp(220,150))local d=CCArray:create()d:addObject(c)d:
addObject(b)return d end _B(_M,"actionFadeArray",3083,"createInstance",239,"dispose",3081)end)_R(
"game/modules/boss/panel/BossOverRankPanel",function()return function(...)module(...,seeall("ui.BasePanel"),package.seeall)
ListViewWithBaseCellAdapter=require("ui.ListViewWithBaseCellAdapter")BossOverRankCell=require(
"game.modules.boss.panel.BossOverRankCell")UIEffectUtil=require("ui.UIEffectUtil")juntianzhanTX_gerenjiesuan=
"common/juntianzhanTX_gerenjiesuan"function ctor(self,options,data)super.ctor(self) if type(data)~="table"then if self.abortCtor then self:abortCtor()else self._closedDuringCtor=true end return end self:loadRes()self:initlayout()self.
closeFunc=data["cbFun"]self:setData(data)self:setBlackBg()end function loadRes(self)g.assetManager:loadRes(
juntianzhanTX_gerenjiesuan)end function removeRes(self)g.assetManager:removeRes(juntianzhanTX_gerenjiesuan)end function
initlayout(self)self.panel=g.baseJsonUI:new("UI_boss_account")self:addWidget(self.panel)self.label_name=self.panel:
getUIByName("Label_name")self.panel_position=self.panel:getUIByName("Panel_position")self.Label_des=self.panel:getUIByName(
"Label_des")self.Label_des_2=self.panel:getUIByName("Label_des_2")self.panel_hero=self.panel:getUIByName("Panel_hero")self.
image_bg=self.panel:getUIByName("Image_bg")self.image_des3=self.panel:getUIByName("Image_des3")self.Image_title1=self.panel:
getUIByName("Image_title1")self.Image_title2=self.panel:getUIByName("Image_title2")self.Image_title=self.panel:getUIByName(
"Image_title")self.panel_hurt=self.panel:getUIByName("Panel_hurt")self.panel_rank=self.panel:getUIByName("Panel_rank")self.
panel_hurtPosition=self.panel:getUIByName("Panel_hurtPosition")self.panel_rankingPosition=self.panel:getUIByName(
"Panel_rankingPosition")self.listView_show=self.panel:getUIByName("ListView_show")self.hurtImg=g.baseNumberImage:new(g.
numberImageConst.STRENGTH_LEVEL,-10)self.hurtImg:setPosition(ccp(0,0))self.hurtImg:setAnchorPoint(CCPoint(1,0))self.
panel_hurtPosition:addChild(self.hurtImg)self.rankImg=g.baseNumberImage:new(g.numberImageConst.LV_BIG_TYPE,0)self.rankImg:
setPosition(ccp(0,0))self.rankImg:setAnchorPoint(CCPoint(1,0))self.panel_rankingPosition:addChild(self.rankImg)self.rankImg:
setScale(0.6)self.listAdapter=ListViewWithBaseCellAdapter:new()self.listAdapter:regUI(self.listView_show,BossOverRankCell,65,
10,1,518,0)end function setData(self,data)local dress_id=tonumber(g.mainData.userdata.dress_id)local record=(dress_id and
dress_id>0)and g.databaseManager.fashionReader:getRowById(dress_id)or nil if record and record["bossAccount_fashion"]and
record["bossAccount_fashion"][g.mainData.userdata.sex]then local iconPath=string.format("%s%s.png",g.resPathConst.Icon,record
["bossAccount_fashion"][g.mainData.userdata.sex])self.heroIcon=ImageView:create()self.heroIcon:loadTexture(iconPath)self.
panel_position:addChild(self.heroIcon)end local heroInfo=g.mainData.herosData:getMajorHeroInfo()local quality=heroInfo:
getQuality()self.label_name:setText(g.mainData.userdata.uname)self.label_name:setColor(ccc3(g.qualityColourConst.
getColourByQualityId(quality)))self.hurtNum=math.floor(data["selfdata"]["atk_hp"])self.rankImg:setText(data["selfdata"][
"rank"])self.listAdapter:resetData(data["list"])local items=self.listAdapter:getShowAllCell()for k,v in ipairs(items)do v:
setVisible(false)end self:moveMotion(items)end function moveMotion(self,items)UIEffectUtil:playFadeInAndMoveToThenBack(self.
image_bg,17,25,772,0,1,55,0)UIEffectUtil:delayPlaySound(self.panel_hero,17,80)UIEffectUtil:playFadeInAndMoveToThenBack(self.
panel_hero,17,25,-463,0,1,-41,0)local callback=function()if g.mainData.userdata.sex==1 then AudioEngine.playEffectByID(1008)
else AudioEngine.playEffectByID(1010)end end UIEffectUtil:delayDoCallback(self.Image_title,25,callback)local cb=function()
self:moveListMotion(items)end UIEffectUtil:playFadeIn(self.Image_title,24,26,cb)UIEffectUtil:playFadeIn(self.Image_title1,24,
26)UIEffectUtil:playFadeIn(self.Image_title2,24,26)local cb1=function()self:playNumberRollAction()end UIEffectUtil:
delayPlaySound(self.panel_hurt,36,476)UIEffectUtil:playFadeIn(self.panel_hurt,32,36,cb1)UIEffectUtil:
playFadeInAndMoveToThenBack(self.panel_rank,64,74,200,0,1,20,0)local armature=UIEffectUtil:playArmatureOnce(
"juntianzhanTX_gerenjiesuan",nil,ccp(50,432),31,self.image_bg)armature:getAnimation():setSpeedScale(0.5)end function
playNumberRollAction(self)local cur_value=0 local end_value=tonumber(math.floor(self.hurtNum/10000))local data={label=self.
hurtImg,startNumber=cur_value,endNumber=end_value,motionTime=0.5,motionSection=3,maxScale=1,strfmt=nil,callback=function()
self.hurtImg:setText(string.format("%s",math.floor(self.hurtNum/10000)))g.util:performWithDelay(self,function()self:
setOutSideClose(true,true)end,0.15)end}g.numberUtil:numberMotion(data)end function moveListMotion(self,items)self.listAdapter
:setTouchMovedEnabled(false)local endCbFn=function()self.listAdapter:setTouchMovedEnabled(true)end self:showItemsByStep(items
,endCbFn,0.15)end function showItemsByStep(self,items,endCbFn,delay)local leng=#items if leng==0 then endCbFn()end local show
=function(item,index)if index==leng then endCbFn()end item:setVisible(true)local armature=UIEffectUtil:
playFadeInAndMoveToThenBack(item,1,8,630,0,2,48,0)end for i=1,leng do local item=items[i]g.util:performWithDelay(item,
function()show(item,i)end,(delay*(i-1))+0.1)end end function clickOutSideHandler(self)self:fadeOutMoveMotion()AudioEngine.
playEffectByID(417)end function fadeOutMoveMotion(self)UIEffectUtil:playFadeOutAndMoveBy(self.panel_hurt,0,9,200,0)
UIEffectUtil:playFadeOutAndMoveBy(self.panel_rank,0,5,200,0)UIEffectUtil:playFadeOutAndMoveBy(self.image_bg,1,10,772,0)local
finish_callback=function()self:close()end UIEffectUtil:playFadeOutAndMoveTo(self.panel_hero,10,13,-463,0,nil,finish_callback)
local items=self.listAdapter:getShowAllCell()local endCbFn=function()end self:fadeOutMoveList(items,endCbFn,1/60)end function
fadeOutMoveList(self,items,endCbFn,delay)local leng=#items if leng==0 then endCbFn()end local show=function(item,index)if
index==1 then endCbFn()end local armature=UIEffectUtil:playFadeOutAndMoveBy(item,1,5,630,0)end for i=1,leng do local item=
items[i]g.util:performWithDelay(item,function()show(item,i)end,(delay*(i-1))+0.01)end end function getName(self)return g.
panelNameConst.bossOverRankPanel end function dispose(self)self:removeRes()if self.closeFunc then self.closeFunc()end super.
dispose(self)end end end,true)
