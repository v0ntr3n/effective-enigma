local _P=require("packs.init")local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P
.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru _R("game/modules/dota/DotaConst/DotaConst",function(...)module(...,const)
NORMAL_PASS=0 NORMAL_CURRENT=1 NORMAL_UNOPEN=2 BOX_UNOPEN=0 BOX_OPEN=1 CELLTYPE_BOX="box"CELLTYPE_STRONGH="strongh"SWEEP_NO=0
SWEEP_ING=1 SWEEP_OK=2 RESET_MAX_TIMES=3 end)_R("game/modules/dota/DotaProxy",function(...)module(...,_SC"BaseProxy",_PS)
FightProxy=require("game.battle.fight.FightProxy"):ins()DotaConst=_RM"dota.DotaConst.DotaConst"DTO=_RS
"ListViewUnfixedHeightDto"_B(_M,"ins",951)function ctor(a)super.ctor(a)a.isAction=false end function essentialData(a)return{g
.mainData.userdata,g.mainData.dotaData,g.mainData.shopTowerData,g.mainData.petBookData}end function getStronghData(a)local md=(a._getMainData and a:_getMainData())or g.mainData return md.dotaData.normalData end function dotaUp(a,b)local md=(a._getMainData and a:_getMainData())or g.mainData md.dotaData:dotaUp(b)end function checkElite(a)local md=(a._getMainData and a:_getMainData())or g.mainData md.dotaData:checkElite()end function delLives(a)local md=(a._getMainData and a:_getMainData())or g.mainData md.dotaData:delLives()end function addLives(a)local md=(a._getMainData and a:_getMainData())or g.mainData md.dotaData:addLives()end function getCurrentData(a)local md=(a._getMainData and a:_getMainData())or g.mainData return md.dotaData:getCurrentData()end function openBox(a,b)local md=(a._getMainData and a:_getMainData())or g.mainData md.dotaData:openBox(b)end function getIsOpen(a)local md=(a._getMainData and a:_getMainData())or g.mainData return(md and md.dotaData and md.dotaData.is_open)or 0 end function getOpenBoxNum(a)return a._openBoxNum or 0 end function getOpenBoxPrice(a,b)local db=(a._getDatabaseManager and a:_getDatabaseManager())or g.databaseManager local arr=db.dotaConfigReader:getOpenBoxPrice()return a:getCurrentTowerGold(tonumber(b)or 0,arr)or 0 end function getBoxDropItemsByIndex(a,b)return(a._boxDropItems and a._boxDropItems[b])or{}end function getAllBoxDrop(a)return a._allBoxDrops or{}end function openBoxReward(a,b)g.network:sendMsg(a:boxRewardMethodName(),function(c,d)a._openBoxNum=(a._openBoxNum or 0)+1 local cur=a:getCurrentData()local items=(cur and type(cur.data)=="table"and cur.data)or{}a._boxDropItems=a._boxDropItems or{}a._boxDropItems[a._openBoxNum]=items a._allBoxDrops=a._allBoxDrops or{}for _,it in ipairs(items)do table.insert(a._allBoxDrops,it)end if b then b(items)end end,{})end function closeBoxReward(a,b)a._openBoxNum=0 if b then b()end end function checkPlayDialog(a)local b=a:
getCurrentData()if b:getType()==a.DotaConst.CELLTYPE_STRONGH then local md=(a._getMainData and a:_getMainData())or g.mainData if b.data.id>md.dotaData.normal_max_attack_layer
then return true else return false end else return false end end function setBoxOpen(a)local b=a:getCurrentData()local rm=(a._getMainData and a:_getMainData()==g.mainData_TM and g.rewardManager_TM)or g.rewardManager
rm:addRewardsByFixTb(b.data,false)b.status=a.DotaConst.BOX_OPEN b.isCurrent=false a:openBox(true)end function
getLives(a)local md=(a._getMainData and a:_getMainData())or g.mainData local db=(a._getDatabaseManager and a:_getDatabaseManager())or g.databaseManager return db.dotaConfigReader:getDefeatTimes()-md.dotaData.lose_times+md.dotaData.
normal_buy_attack_num-md.dotaData.normal_buy_attack_num_used end function getNormalDota(a)local md=(a._getMainData and a:_getMainData())or g.mainData return md.dotaData.
normal_layer end function getNormalDotaMax(a)local md=(a._getMainData and a:_getMainData())or g.mainData return md.dotaData.normal_max_layer end function addRewards(a)local rm=(a._getMainData and a:_getMainData()==g.mainData_TM and g.rewardManager_TM)or g.rewardManager
rm:addRewardsByFixTb(a:getAddReward(a:getCurrentData().data.reward),false)end _B(_M,"getAddReward",7321,
"getAddBackReward",6431)function normalAttack(a)g.network:sendMsg(a:normalAttackMethodName(),function(b,c)a:onNormalAttack(b,
c)end,{a:getCurrentData().data.id})end function onNormalAttack(a,b,c)g.guideManager:register(a)local d=g.databaseManager.
copyReader:getCopyInfoById(a:getCurrentData().data.strongh_id)FightProxy:clearData()local e=a:getCurrentData().data.id<=a:
getNormalDotaMax()FightProxy:setFightBaseData({bgPic=d.pic,isHidePauseBtn=a:checkIsFirst(),isShowBarrage=true,isJump=e})b[
"isJump"]=e g.battleManager:creatFight(g.fightConst.COPY_DOTA,b)if c[1]>g.mainData.dotaData.normal_max_attack_layer then g.
mainData.dotaData.normal_max_attack_layer=c[1]end end function checkIsFirst(a)local b=a:getCurrentData()if b and b:getType()
==a.DotaConst.CELLTYPE_STRONGH then if b.data.id==1 then return true end end return false end function
normalAttackMethodName(a)return g.netConst.CS_DOTA_ATTACK_NORMAL_TOWER end function normalAttackResult(a,b,c,d)g.guideManager
:nextStep(a._guideDto)g.network:sendMsg(a:normalAttackResultMethodName(),function(c,d)a:onNormalAttackResult(c,d,b)end,{a:
getCurrentData().data.id,c,d})end _B(_M,"onNormalAttackResult",2699)function normalAttackResultMethodName(a)return g.netConst
.CS_DOTA_RESULT_NORMAL_TOWER end function getNormalCanBuyTimes(a)local md=(a._getMainData and a:_getMainData())or g.mainData return md.dotaData:getNormalCanBuyTimes()end
function getNormalCurrentBuyPrice(a)local md=(a._getMainData and a:_getMainData())or g.mainData return a:getNormalPriceByTimes(md.dotaData.normal_buy_attack_num)end function
getNormalPriceByTimes(a,b)local db=(a._getDatabaseManager and a:_getDatabaseManager())or g.databaseManager local c=db.dotaConfigReader:getNormalTimesPrice()local d=a:getCurrentTowerGold(b,c)
return d end function buyNormalDotaTimes(a,b)g.network:sendMsg(a:buyNormalDotaTimesMethodName(),function(c,d)a:
onBuyNormalDotaTimes(c,d,b)end,{1})end function onBuyNormalDotaTimes(a,b,c,d)if b=="ok"then local md=(a._getMainData and a:_getMainData())or g.mainData local sm=(md==g.mainData_TM and g.spendManager_TM)or g.spendManager sm:spendByInfo(g.
priceTypeConst.GOLD,a:getNormalCurrentBuyPrice())md.dotaData:addNormalAttackBuyTimes(1)d()end end function
buyNormalDotaTimesMethodName(a)return g.netConst.CS_DOTA_NORMAL_BUY_TIMES end function checkReset(a)local b=a:getCurrentData(
)if not b then return false end if b:getType()==a.DotaConst.CELLTYPE_BOX then return false end local c=b.data.id if c==1 and
a:getLives()>0 then return true end return false end function checkBoxIsOpen(a)local b=a:getCurrentData()if not b then return
true end if b:getType()==a.DotaConst.CELLTYPE_BOX then return b.status==a.DotaConst.BOX_OPEN else return true end end
function getCanResetTimes(a)local md=(a._getMainData and a:_getMainData())or g.mainData return math.max(0,a:getResetTimes()-(md.dotaData.normal_reset or 0))end function getResetTimes(a)local md=(a._getMainData and a:_getMainData())or g.mainData local db=(a._getDatabaseManager and a:_getDatabaseManager())or g.databaseManager if db.dotaConfigReader:getResetTimesLevel()<=md.userdata.level then local b=1+db.vipReader:
getDotaResetTimes(md.userdata.vip)if b>a.DotaConst.RESET_MAX_TIMES then return a.DotaConst.RESET_MAX_TIMES end return
b else return db.vipReader:getDotaResetTimes(md.userdata.vip)end end function getResetGold(a)local md=(a._getMainData and a:_getMainData())or g.mainData local db=(a._getDatabaseManager and a:_getDatabaseManager())or g.databaseManager local b=md.dotaData.normal_reset local c=db.dotaConfigReader:getResetGold()for d,e in ipairs(c)do if b<e[1]then
return e[2]end end return 0 end function resetDota(a,b)g.network:sendMsg(a:resetDotaMethodName(),function(c,d)a:onResetDota(c,d,b)end,
{})end function onResetDota(a,b,c,d)if b=="ok"then local md=(a._getMainData and a:_getMainData())or g.mainData local sm=(md==g.mainData_TM and g.spendManager_TM)or g.spendManager sm:spendByInfo(g.priceTypeConst.GOLD,a:getResetGold())md.dotaData:resetNormalDota()d()else Logger.showFatal("试练塔重置发送请求没通过")end end function
resetDotaMethodName(a)return g.netConst.CS_DOTA_RESET end _B(_M,"breakSweepCb",105)function sweep(a,b)a._breakSweepCb=false g
.network:sendMsg(a:sweepMethodName(),function(c,d)a:onSweep(c,d,b)end,{})end function onSweep(a,b,c,d)if b=="ok"then a:
addRewards()if not a._breakSweepCb and d~=nil then d(a:getRewardData())end a:dotaUp(true)if a:getCurrentData():getType()==a.
DotaConst.CELLTYPE_BOX then a:setBoxOpen()end else Logger.showFatal("试练塔发送请求没通过")end end function
sendQuickSweep(a,b)g.network:sendMsg(g.netConst.CS_DOTA_QUICK_SWEEP,function(c,d)a:onQuickSweep(c,b)end,{})end function
onQuickSweep(a,b,c)if b~="ok"then Logger.showFatal("扫荡失败")return end local d=a:getNormalDotaMax()-a:getNormalDota()
local e={}local f={}for h=1,d do a:addRewards()local i=a:getAddReward(a:getCurrentData().data.reward or{})for j,k in pairs(i)
do table.insert(e,k)end a:dotaUp(true)local l=a:getCurrentData()if l:getType()==a.DotaConst.CELLTYPE_BOX then a:setBoxOpen()
for m,n in pairs(l.data)do local o=n[1]local p=n[2]local q=n[3]if o==g.priceTypeConst.ITEM then if f[o]and f[o][p]then f[o][p
]=f[o][p]+q else if not f[o]then f[o]={}end f[o][p]=(f[o][p]or 0)+q end else table.insert(e,n)end end end end if c then local
r={}local s=g.util:mergeRewards(e)r["coins"]=s local t={}for u,v in pairs(f)do for w,x in pairs(v)do local y={u,w,x}table.
insert(t,y)end end r["items"]=t c(r)end end function sweepMethodName(a)return g.netConst.CS_DOTA_SWEEP end function
getRewardData(a)local b=DTO:new()b:setData({type=1,reward=a:getCurrentData()})b:setCellHeight(160)return b end function
getChapter(a)local md=(a._getMainData and a:_getMainData())or g.mainData return md.dotaData.chapter end function checkBox(a)local md=(a._getMainData and a:_getMainData())or g.mainData return md.dotaData:checkBox()end function
getEliteDotaTb(a)local b={}for c,d in pairs(a:getEliteDotaData())do if not(d==-1)then table.insert(b,d)end end return b end
function getEliteDotaData(a)local md=(a._getMainData and a:_getMainData())or g.mainData return md.dotaData.eliteData end function getEliteCurrent(a)local md=(a._getMainData and a:_getMainData())or g.mainData return md.dotaData:
getEliteLayer()end function getEliteMaxLayer(a)local md=(a._getMainData and a:_getMainData())or g.mainData return md.dotaData.elite_max_layer+1 end function getEliteCurrentData(
a)local b=a:getEliteCurrent()local c=a:getEliteDotaData()return c[b]end function getEliteNextData(a)local b=a:
getEliteMaxLayer()local c=a:getEliteDotaData()return c[b]end function getEliteDotaDataIndex(a)local b=a:getEliteDotaData()[a.
index]local c=b.dbItem.reward if g.mainData.activityBackData:isBackOpen()then c=a:getAddBackReward(c)end if b.isPass==false
then return c,b.dbItem.first_reward end return c end function eliteDotaStatusUpdate(a)local b=a:getEliteDotaData()[a.index]
local c=b.dbItem.reward if g.mainData.activityBackData:isBackOpen()then c=a:getAddBackReward(c)end g.rewardManager:
addRewardsByFixTb(c,false)if b.isPass==false then g.rewardManager:addRewardsByFixTb(b.dbItem.first_reward,false)b:setPass()g.
mainData.dotaData:eliteDotaUp()local d=a:getEliteNextData()if d and not(d==-1)then d:setCurrent()end end g.mainData.dotaData:
addEliteAttackNum()g.mainData.dotaData:setEliteLayer(a.index)end function getEliteAttackTimes(a)return g.mainData.dotaData:
getEliteAttackTimes()end function getCanBuyTimes(a)return g.mainData.dotaData:getCanBuyTimes()end function
getCurrentBuyPrice(a,b)return a:getPriceByTimes(g.mainData.dotaData.elite_buy_attack_num,b)end function getPriceByTimes(a,b,c
)local d=g.databaseManager.dotaConfigReader:getEliteTimesPrice()local e=a:getCurrentTowerGold(b,d,c)return e end _B(_M,
"getCurrentTowerGold",5783)function buyDotaTimes(a,b,c,d)g.network:sendMsg(a:buyDotaTimesMethodName(),function(d,e)a:
onBuyDotaTimes(d,b,c)end,{b})end function onBuyDotaTimes(a,b,c,d)if b=="ok"then g.spendManager:spendByInfo(g.priceTypeConst.
GOLD,d)g.mainData.dotaData:addEliteAttackBuyTimes(c)sendNotification(g.noteConst.DOTA_ELITE_ATTACK_TIMES_CHG)g.moduleManager.
close(g.panelNameConst.dotaEliteQuickBuyPanel)g.tipsManager:showTextTips(lang("arenaCs_41"))AudioEngine.playEffectByID(428)
else g.tipsManager:showTextTips(lang("translate_893"))end end function buyDotaTimesMethodName(a)return g.netConst.
CS_DOTA_BUY_TIMES end function buyAndSweepElite(a,b,c,d,e)a.tmpData={eliteData=b}if d==0 then a:initEliteSweep(c)else g.
network:sendMsg(a:buyDotaTimesMethodName(),function(b,f)a:onSweepBuyDotaTimes(b,c,d,e)end,{d})end end function
onSweepBuyDotaTimes(a,b,c,d,e)if b=="ok"then g.spendManager:spendByInfo(g.priceTypeConst.GOLD,e)g.mainData.dotaData:
addEliteAttackBuyTimes(d)sendNotification(g.noteConst.DOTA_ELITE_ATTACK_TIMES_CHG)a:initEliteSweep(c)else g.tipsManager:
showTextTips(lang("translate_893"))end end function initEliteSweep(a,b)g.moduleManager.close(g.panelNameConst.
dotaEliteSweepChooseNumPanel)g.moduleManager.open(g.panelNameConst.dotaEliteSweepPanel)a.tmpData.allNum=b a.tmpData.index=1 a
.tmpData.canEliteSweep=true a:eliteSweep(a)end function eliteSweep(a)g.network:sendMsg(g.netConst.CS_DOTA_SWEEP_ELITE,
function(b,c)a:onEliteSweep(b,allNum,buyNum,cost)end,{a.tmpData.eliteData.dbItem.id,1})end function onEliteSweep(a)local b=a.
tmpData local c={}local d=a.tmpData.eliteData local e=d.dbItem.reward if g.mainData.activityBackData:isBackOpen()then e=a:
getAddBackReward(e)end g.rewardManager:addRewardsByFixTb(e,false)g.mainData.dotaData:addEliteAttackNum()g.mainData.dotaData:
setEliteLayer(d.dbItem.id)c.id=b.index c.type=1 c.reward=e sendNotification(g.noteConst.DOTA_ELITE_SWEEP_STATE,c
)sendNotification(g.noteConst.DOTA_ELITE_ATTACK_TIMES_CHG)b.index=b.index+1 if not b.canEliteSweep then sendNotification(g.
noteConst.DOTA_ELITE_SWEEP_STATE,{type=3})elseif b.index>b.allNum then sendNotification(g.noteConst.DOTA_ELITE_SWEEP_STATE,{
type=3})else a:eliteSweep(a)end end function stopSweep(a)if a.tmpData then a.tmpData.canEliteSweep=false end end _B(_M,"eliteAttack",4712)function
onEliteAttack(a,b,c)if a._eliteAutoNext then if type(b)=="table"and b.is_win==false then a._eliteAutoNext=false g.alertSuspend:showAlert("Tự đánh dừng do thất bại!")return end a:eliteAttackSuccess(function()a:eliteStatusUpdate()sendNotification(g.noteConst.DOTA_ELITE_ATTACK_TIMES_CHG)end,(type(b)=="table"and b.fightRet)or"")return end local d local e=g.databaseManager.copyReader:getCopyInfoById(a:getEliteDotaData()[a.index].dbItem.
strongh_id)FightProxy:clearData()local f=true FightProxy:
setFightBaseData({bgPic=e.pic,isShowBarrage=true,isJump=f})b["isJump"]=f g.battleManager:creatFight(g.fightConst.
COPY_DOTA_ELITE,b)end function eliteAttackMethodName(a)return g.netConst.CS_DOTA_ATTACK_ELITE end _B(_M,"eliteAttackSuccess",
4810,"onEliteAttackSuccess",2699)function eliteAttackResultMethodName(a)return g.netConst.CS_DOTA_PASS_ELITE end function
getGuideName(a)return"DotaProxy"end _B(_M,"guideProcess",556,"guideClear",2226)function getBoxReward(a,b)g.network:sendMsg(a:
boxRewardMethodName(),function(c,d)a:onBoxReward(c,d,b)end,{})end function onBoxReward(a,b,c,d)if b=="ok"then g.rewardManager
:addRewardsByFixTb(a:getCurrentData().data,false)d()else Logger.showFatal("试练塔发送请求没通过")end end function
boxRewardMethodName(a)return g.netConst.CS_DOTA_OPEN_BOX end function getDotaPurgatoryData(a)local b={}for c,d in pairs(g.
mainData.dotaData.purgatoryData)do if not(d==-1)then table.insert(b,d)end end return b end function getPurgatoryCurrentData(a
)local b=a:getPurgatoryCurrent()local c=g.mainData.dotaData.purgatoryData return c[b]end function getSelectPurgatoryData(a)
return g.mainData.dotaData.purgatoryData[a.index]end function getPurgatoryCurrent(a)return g.mainData.dotaData.
purgatory_cur_layer end function getPurgatoryAttackTimes(a)return g.mainData.dotaData:getPurgatoryAttackTimes()end function
getPurgatoryMaxLayer(a)return g.mainData.dotaData.purgatory_max_layer+1 end function getPurgatoryCanBuyTimes(a)return g.
mainData.dotaData:getPurgatoryCanBuyTimes()end function getPurgatoryCurrentBuyPrice(a,b)return a:getPurgatoryPriceByTimes(g.
mainData.dotaData.purgatory_buy_attack_num,b)end function getPurgatoryPriceByTimes(a,b,c)local d=g.databaseManager.
dotaConfigReader:getPurgatoryTimesPrice()local e=a:getPurgatoryCurrentTowerGold(b,d,c)return e end _B(_M,
"getPurgatoryCurrentTowerGold",5783)function buyPurgatoryTimes(a,b,c,d)g.network:sendMsg(a:buyPurgatoryTimesMethodName(),
function(d,e)a:onBuyPurgatoryTimes(d,b,c)end,{b})end function onBuyPurgatoryTimes(a,b,c,d)if b=="ok"then g.spendManager:
spendByInfo(g.priceTypeConst.GOLD,d)g.mainData.dotaData:addPurgatoryAttackBuyTimes(c)sendNotification(g.noteConst.
NOTE_DOTA_PURGATORY_ATTACK_TIMES_CHG)g.moduleManager.close(g.panelNameConst.dotaPurgatoryQuickBuyPanel)g.tipsManager:
showTextTips(lang("arenaCs_41"))AudioEngine.playEffectByID(428)else g.tipsManager:showTextTips(lang("translate_893"))end end
function purgatoryAttack(a,b)a.index=b g.network:sendMsg(a:purgatoryAttackMethodName(),function(b,c)a:onPurgatoryAttack(b,c)
end,{a.index})end function onPurgatoryAttack(a,b,c)if b=="not_open"then a._purgAutoNext=false g.alertSuspend:showAlert(lang("translate_2876"))
return end if a._purgAutoNext then if type(b)=="table"and b.is_win==false then a._purgAutoNext=false g.alertSuspend:showAlert("Tự đánh dừng do thất bại!")return end a:purgatoryAttackSuccess(function()a:purgatoryStatusUpdate()sendNotification(g.noteConst.NOTE_DOTA_PURGATORY_ATTACK_TIMES_CHG)end,(type(b)=="table"and b.fightRet)or"")return end local d=g.mainData.dotaData.purgatoryData[a.index]local e=g.databaseManager.copyReader:getCopyInfoById(d.dbItem.
strongh_id)FightProxy:clearData()local f=e._fightInfo local h=true FightProxy:
setFightBaseData({bgPic=e.pic,isShowBarrage=true,isJump=h,fightCondition=f.judge})b["isJump"]=h g.battleManager:creatFight(g.
fightConst.COPY_DOTA_PURGATORY,b)end function purgatoryAttackMethodName(a)return"purgatory.attackPurgatory"end function
purgatoryAttackSuccess(a,b,c)g.network:sendMsg(a:purgatoryAttackResultMethodName(),function(c,d)a:onPurgatoryAttackSuccess(c,
d,b)end,{a.index,c})end function onPurgatoryAttackSuccess(a,b,c,d)if b=="not_open"then g.alertSuspend:showAlert(lang(
"translate_2876"))return end if b then d(b)end end function purgatoryAttackResultMethodName(a)return"purgatory.passPurgatory"
end function purgatoryStatusUpdate(a)local b=a:getSelectPurgatoryData()local c=b.dbItem.reward g.rewardManager:
addRewardsByFixTb(c,false)if b.isPass==false then b:setPass()g.mainData.dotaData:dotaPurgatoryUp()local d=a:
getPurgatoryNextData()if d and not(d==-1)then d:setCurrent()end end g.mainData.dotaData:addPurgatoryAttackNum()g.mainData.
dotaData:setPurgatoryLayer(a.index)end function getPurgatoryNextData(a)local b=a:getPurgatoryMaxLayer()local c=g.mainData.
dotaData.purgatoryData return c[b]end function buyAndSweepPurgatory(a,b,c,d,e)a.tmpData={purgatoryData=b}if d==0 then a:
initPurgatorySweep(c)else g.network:sendMsg(a:buyPurgatoryTimesMethodName(),function(b,f)a:onSweepBuyPurgatoryTimes(b,c,d,e)
end,{d})end end function buyPurgatoryTimesMethodName(a)return"purgatory.buyPurgatoryNum"end function
onSweepBuyPurgatoryTimes(a,b,c,d,e)if b=="ok"then g.spendManager:spendByInfo(g.priceTypeConst.GOLD,e)g.mainData.dotaData:
addPurgatoryAttackBuyTimes(d)sendNotification(g.noteConst.NOTE_DOTA_PURGATORY_ATTACK_TIMES_CHG)a:initPurgatorySweep(c)else g.
tipsManager:showTextTips(lang("translate_893"))end end function initPurgatorySweep(a,b)g.moduleManager.close(g.panelNameConst
.dotaPurgatorySweepChooseNumPanel)g.moduleManager.open(g.panelNameConst.dotaPurgatorySweepPanel)a.tmpData.allNum=b a.tmpData.
index=1 a.tmpData.canPurgatorySweep=true a:purgatorySweep(a)end function purgatorySweep(a)g.network:sendMsg(
"purgatory.sweepPurgatory",function(b,c)a:onPurgatorySweep(b)end,{a.tmpData.purgatoryData.dbItem.id,1})end function
onPurgatorySweep(a,b)if b=="not_open"then g.alertSuspend:showAlert(lang("translate_2876"))return end local c=a.tmpData local
d={}local e=a.tmpData.purgatoryData local f=e.dbItem.reward g.rewardManager:addRewardsByFixTb(f,false)g.mainData.dotaData:
addPurgatoryAttackNum()g.mainData.dotaData:setPurgatoryLayer(e.dbItem.id)d.id=c.index d.type=1 d.reward=f sendNotification(g.
noteConst.NOTE_DOTA_PURGATORY_SWEEP_STATE,d)sendNotification(g.noteConst.NOTE_DOTA_PURGATORY_ATTACK_TIMES_CHG)c.index=c.index
+1 if not c.canPurgatorySweep then sendNotification(g.noteConst.NOTE_DOTA_PURGATORY_SWEEP_STATE,{type=3})elseif c.index>c.
allNum then sendNotification(g.noteConst.NOTE_DOTA_PURGATORY_SWEEP_STATE,{type=3})else a:purgatorySweep(a)end end function
checkPurgatory(a)g.mainData.dotaData:checkPurgatory()end end)_R("game/modules/dota/DotaScene",function()return function(...
)module(...,seeall("ui.BaseScene"),package.seeall)DotaProxy=require("game.modules.dota.DotaProxy")DotaStronghCell=require(
"game.modules.dota.components.DotaStronghCell")DotaBoxItemCell=require("game.modules.dota.components.DotaBoxItemCell")
DotaConst=require("game.modules.dota.DotaConst.DotaConst")LessTimeLabelAdapter=require("ui.LessTimeLabelAdapter")
ResourcesFreeCombineUI=require("game.modules.uiModule.ResourcesFreeCombineUI")enDialogProxy=require(
"game.modules.dialog.EnDialogProxy"):ins()COPY_SWORD_ARMATURE_URL="copy/fubenjian"ARMATURE_URL="common/chuchangyunTX"
DOTA_BG_EFFECT="common/yinnibaoxiangTX_changjing"BOX_SHOW_EFFECT="dota/yinnibaoxiangTX_changtai"BOX_OPEN_EFFECT=
"dota/yinnibaoxiangTX_open"BAOXIANG_EFFECT="common/saodangbaoxiangjiangliTX"dangewupinhuode="gainItem/dangewupinhuode"
UIEffectUtil=require("ui.UIEffectUtil")function ctor(self,options,args)super.ctor(self,options,args)self.stronghTb={}self.
proxy=self.DotaProxy:ins()self.proxy:checkDataAvialable(function(...)self:dataReady()end)end function addNoter(self
)regNotification(g.noteConst.DOTA_BOX_OPEN,self.updateBoxInfo,self)regNotification(g.noteConst.DOTA_SWEEP_UPDATE,self.update,
self)regNotification(g.noteConst.DOTA_CHANGE_CHAPTER,self.chapterChange,self)regNotification(g.shopConst.NOTE_SHOP_RED_POINT,
self.updateRedPoint,self)regNotification(g.noteConst.DOTA_ELITE_RED_POINT,self.checkEliteTimesPoint,self)regNotification(g.
noteConst.NOTE_DOTA_PURGATORY_RED_POINT,self.checkPurgatoryTimesPoint,self)end function removeNoter(self)if hasNotification(g
.noteConst.DOTA_BOX_OPEN,self)then removeNotification(g.noteConst.DOTA_BOX_OPEN,self)end if hasNotification(g.noteConst.
DOTA_SWEEP_UPDATE,self)then removeNotification(g.noteConst.DOTA_SWEEP_UPDATE,self)end if hasNotification(g.noteConst.
DOTA_CHANGE_CHAPTER,self)then removeNotification(g.noteConst.DOTA_CHANGE_CHAPTER,self)end if hasNotification(g.shopConst.
NOTE_SHOP_RED_POINT,self)then removeNotification(g.shopConst.NOTE_SHOP_RED_POINT,self)end if hasNotification(g.noteConst.
DOTA_ELITE_RED_POINT,self)then removeNotification(g.noteConst.DOTA_ELITE_RED_POINT,self)end if hasNotification(g.noteConst.
NOTE_DOTA_PURGATORY_RED_POINT,self)then removeNotification(g.noteConst.NOTE_DOTA_PURGATORY_RED_POINT,self)end end function
setBind(self)g.mainData.userdata:bindSetter("tower_coin",self.update_coin,self)end function unBind(self)g.mainData.userdata:
unbindSetter("tower_coin",self)end function loadEffect(self)g.assetManager:loadRes(COPY_SWORD_ARMATURE_URL)g.assetManager:
loadRes(ARMATURE_URL)g.assetManager:loadRes(DOTA_BG_EFFECT)g.assetManager:loadRes(BOX_SHOW_EFFECT)g.assetManager:loadRes(
BOX_OPEN_EFFECT)g.assetManager:loadRes(BAOXIANG_EFFECT)g.assetManager:loadRes(dangewupinhuode)end function unloadEffect(self)
g.assetManager:removeRes(COPY_SWORD_ARMATURE_URL)g.assetManager:removeRes(ARMATURE_URL)g.assetManager:removeRes(
DOTA_BG_EFFECT)g.assetManager:removeRes(BOX_SHOW_EFFECT)g.assetManager:removeRes(BOX_OPEN_EFFECT)g.assetManager:removeRes(
BAOXIANG_EFFECT)g.assetManager:removeRes(dangewupinhuode)end function updateRedPoint(self)if not tolua.isnull(self)then self:
checkRewardPoint()end end function dataReady(self)self:addNoter()self:setBind()self:loadEffect()self:_initLayout()self:
update()self:initResourcesUI()self:_addBgEffect()self:sceneReady()self:regGuide()if not self:_isAutoDotaOn()then self:checkChapterDialog()end self:_scheduleAutoDota(0.25)end function
_initLayout(self)g.assetManager:addSpriteFrameByName("dota")self.panel=g.baseJsonUI:new("UI_dota_main")self.lb_word1=self.
panel:getUIByName("Label_word1")self.lb_word2=self.panel:getUIByName("Label_word2")self.lb_resetPrice=self.panel:getUIByName(
"Label_resetPrice")self.lb_silver=self.panel:getUIByName("Label_silver")self.lb_dotaCoin=self.panel:getUIByName(
"Label_xuanTie")self.lb_box=self.panel:getUIByName("Label_box")self.lb_resetWord=self.panel:getUIByName("Label_resetWord")
self.lb_resetTimes=self.panel:getUIByName("Label_resetTimes")self.img_gold=self.panel:getUIByName("Image_gold")self.
lb_hasDotaCoin=self.panel:getUIByName("Label_xuanTie2")self.lb_resetLabel=self.panel:getUIByName("Label_resetLabel")self.
lb_xuanTieName=self.panel:getUIByName("Label_xuanTieName")self.bt_joss=self.panel:getUIByName("Button_joss")self.lb_attackNum
=self.panel:getUIByName("Label_fight_num")self.bt_reset=self.panel:getUIByName("Button_reset")self.bt_sweep=self.panel:
getUIByName("Button_sweep")self.bt_elite=self.panel:getUIByName("Button_elite")self.bt_purgatory=self.panel:getUIByName(
"Button_purgatory")self.panel1=self.panel:getUIByName("Panel_1")self.panel2=self.panel:getUIByName("Panel_2")self.panel3=self
.panel:getUIByName("Panel_3")self.panel_reward=self.panel:getUIByName("Panel_reward")self.panel_reset=self.panel:getUIByName(
"Panel_reset")self.bt_shop=self.panel:getUIByName("Button_shop")self.panel_bgEffect=self.panel:getUIByName("Panel_bgEffect")
self:addWidget(self.panel)self.bt_reset:enableTitleStroke(ccc3(0x9a,0x32,0x1e),1,true)self.bt_sweep:enableTitleStroke(ccc3(
0x9a,0x32,0x1e),1,true)g.util.addLabelStroke(self.lb_resetWord,ccc3(0,0,0))g.util.addLabelStroke(self.lb_resetTimes,ccc3(0,0,
0))g.util.addLabelStroke(self.lb_resetLabel,ccc3(0,0,0))g.util.addLabelStroke(self.lb_resetPrice,ccc3(0,0,0))self.panel:
addEvent(self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())self.lb_xuanTieName:setText(lang(
"dota_source_tower_coin"))self:checkRewardPoint()self:checkEliteTimesPoint()self:checkPurgatoryTimesPoint()self.bt_joss:
setVisible(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_101,false))self:_initAutoDotaBtn()end function createTabEvent(self)local
tab={}tab["Button_back"]=function()g.moduleManager.backScene()end tab["Button_reset"]=function()self:reset()end tab[
"Button_sweep"]=function()self:sweeping()end tab["Button_add"]=function()self:addAttackTimes()end tab["Button_joss"]=function
()g.linkTargetManager:linkById(138)end tab["Button_purgatory"]=function()self:purgatory()end tab["Button_elite"]=function()
self:elite()end tab["Button_formation"]=function()g.moduleManager.open(g.panelNameConst.formationPanel)end tab["Button_shop"]
=function()g.shopManager:openShopById(g.shopConst.SHOP_TYPE_TOWER);self:nextGuide()end tab["Button_rank"]=function()g.
moduleManager.open(g.panelNameConst.ranklistPanel,{g.ranklistConst.NORMAL,g.ranklistConst.TOWER})end return tab end function
createTabSound(self)local tab={}tab["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK tab["Button_sweep"]=g.soundConst.
SOUND_TX_UI_FUBEN tab["Button_reset"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_joss"]=g.soundConst.
SOUND_UI_NORMAL_CLICK tab["Button_purgatory"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_shop"]=g.soundConst.
SOUND_UI_DIANJIBAOXIANG tab["Button_elite"]=g.soundConst.SOUND_JIAOFEI tab["Button_rank"]=g.soundConst.SOUND_UI_PAIHANGBANG
tab["Button_formation"]=g.soundConst.SOUND_TX_UI_BUZHEN tab["Button_add"]=g.soundConst.SOUND_CHAT_SEND_BTN return tab end
function purgatory(self)if g.mainData.dotaData:isOpen()then g.moduleManager.open(g.panelNameConst.dotaPurgatoryPanel,nil,true
)else local need_level=g.databaseManager.dotaConfigReader:getPurgatoryOpenLv()g.alertSuspend:showAlert(string.format(lang(
"translate_357"),need_level))end end function initResourcesUI(self)self._resourcesUI=self.ResourcesFreeCombineUI:new()self:
addChild(self._resourcesUI)self._resourcesUI:regInfo()end function _addBgEffect(self)if self.bgArmature==nil then self.
bgArmature=self:createBgArmature()self.panel_bgEffect:addNode(self.bgArmature)end end function createBgArmature(self)local
tmpa=CCArmature:create("yinnibaoxiangTX_changjing")local anima=tmpa:getAnimation()anima:play("yinnibaoxiangTX_changjing",-1,-
1,1)tmpa:setAnchorPoint(ccp(0.5,0.5))return tmpa end function checkRewardPoint(self)local red=g.mainData.shopTowerData:check(
)if self.redRewardIcon==nil and red then self.redRewardIcon=self:createRedIcon()self.bt_shop:addChild(self.redRewardIcon)self
.redRewardIcon:setPosition(ccp(self.bt_shop:getSize().width-30,self.bt_shop:getSize().height-10))elseif(not tolua.isnull(self
.redRewardIcon))and red==false then self.redRewardIcon:removeFromParentAndCleanup(true)self.redRewardIcon=nil end end
function checkEliteTimesPoint(self)local red=g.mainData.dotaData:checkEliteAttackTimes()if self.redEliteTimesIcon==nil and
red then self.redEliteTimesIcon=self:createRedIcon()self.bt_elite:addChild(self.redEliteTimesIcon)self.redEliteTimesIcon:
setPosition(ccp(self.bt_elite:getSize().width-30,self.bt_elite:getSize().height-10))elseif self.redEliteTimesIcon and red==
false then self.redEliteTimesIcon:removeFromParentAndCleanup(true)self.redEliteTimesIcon=nil end end function
checkPurgatoryTimesPoint(self)local red=g.mainData.dotaData:checkPurgatoryAttackTimes()if self.redPurgatoryTimesIcon==nil and
red then self.redPurgatoryTimesIcon=self:createRedIcon()self.bt_purgatory:addChild(self.redPurgatoryTimesIcon)self.
redPurgatoryTimesIcon:setPosition(ccp(self.bt_purgatory:getSize().width-30,self.bt_purgatory:getSize().height-10))elseif self
.redPurgatoryTimesIcon and red==false then self.redPurgatoryTimesIcon:removeFromParentAndCleanup(true)self.
redPurgatoryTimesIcon=nil end end function createRedIcon(self)local iconPath=g.resPathConst.PublicSource..
"icon/public_icon_redPoint.png"local icon=ImageView:create()icon:setAnchorPoint(CCPoint(0,0));icon:loadTexture(iconPath)icon:
setPosition(ccp(10,-5))return icon end function fixedTimeRefreshView(self)self:_setLives()self:_updateButtons()end function
chapterChange(self)if self:_isAutoDotaOn()then self.proxy.isAction=false self:update()self:_scheduleAutoDota(0.15)return end local name="chuchangyunTX"local armature=CCArmature:create(name)armature.name=name armature:setPosition(
ccp(568,320))self:addChild(armature)local callback=function()self.proxy.isAction=false self:update()self:checkChapterDialog()
end self:_clearStrongh()g.util:armatureNamesPlayBackCall(armature,{{"chuchangyunTX_he",1000008},{"chuchangyunTX_kai",1000007}
},callback)end function checkChapterDialog(self)if self.proxy:checkPlayDialog()then local id=self.currentData.data.dialog_id
if id then enDialogProxy:showDialog(id)end end end function _setStrongh(self)self:_clearStrongh()local stronghData=self.proxy
:getStronghData()for index,strongh in ipairs(stronghData)do local pos1=self["panel"..index]:getParent():convertToWorldSpace(
ccp(self["panel"..index]:getPosition()))local pos2=self.panel:convertToNodeSpace(pos1)if strongh:getType()==self.DotaConst.
CELLTYPE_STRONGH then local stronghCell=self.DotaStronghCell:new()stronghCell:setCellInfo(strongh,pos2)self:addWidget(
stronghCell)table.insert(self.stronghTb,stronghCell)elseif strongh:getType()==self.DotaConst.CELLTYPE_BOX then local boxCell=
self.DotaBoxItemCell:new()boxCell:setCellInfo(strongh,pos2)self:addWidget(boxCell)table.insert(self.stronghTb,boxCell)end end
self.currentData=self.proxy:getCurrentData()self:_updateReward()end function _updateReward(self)if not self.currentData then
self.panel_reward:setVisible(false)self.lb_box:setVisible(true)self.lb_box:setText(lang("dota_normal_tower_end"))return end
if self.currentData:getType()==self.DotaConst.CELLTYPE_BOX then self.panel_reward:setVisible(false)self.lb_box:setVisible(
true)self.lb_box:setText(lang("dota_box_reward_tip"))elseif self.currentData:getType()==self.DotaConst.CELLTYPE_STRONGH then
self.panel_reward:setVisible(true)self.lb_box:setVisible(false)for _,reward in ipairs(self.proxy:getAddReward(self.
currentData.data.reward))do if reward[1]==g.priceTypeConst.COPPER then self.lb_silver:setText(reward[3])elseif reward[1]==g.
priceTypeConst.TOWER_COIN then self.lb_dotaCoin:setText(reward[3])end end end end function _clearStrongh(self)if not self.
stronghTb then return end for index,cell in ipairs(self.stronghTb)do if cell:getParent()then cell:dispose()cell:
removeFromParentAndCleanup(true)self.stronghTb[index]=nil end end end function updateResetTimes(self)if tolua.isnull(self.
panel)then return end self.panel_reset:setVisible(true)self.lb_resetPrice:setText(self.proxy:getResetGold())self.
lb_resetTimes:setText(self.proxy:getCanResetTimes())if self.proxy:getCanResetTimes()>0 then if self.proxy:getResetGold()==0
then self.panel_reset:setVisible(false)self.bt_reset:setTitleText(lang("dota_free_reset"))else self.bt_reset:setTitleText("")
self.lb_resetLabel:setText(lang("dota_reset"))end else self.panel_reset:setVisible(false)self.bt_reset:setTitleText(lang(
"dota_no_reset"))end end function _updateButtons(self)self:updateResetTimes()end function addAttackTimes(self)local
canBuyTimes=self.proxy:getNormalCanBuyTimes()if canBuyTimes>0 then local spendGold=self.proxy:getNormalCurrentBuyPrice()local
callback=function()self.proxy:buyNormalDotaTimes(function()self:setAttackTimes()end)end local data={cancelCb=nil,sureCb=
callback,tip1=string.format(lang("dota_buy_attack_tip1"),spendGold),tip2=string.format(lang("dota_buy_attack_tip2"),
canBuyTimes),spendNum=spendGold,title=lang("dota_tip"),cancelBtnText=lang("dota_cancel"),sureBtnText=lang("dota_confirm")}g.
moduleManager.open(g.panelNameConst.spendGoldPanel,data)else if g.mainData.userdata.vip==g.databaseManager.vipReader:
getMaxVipLevel()then g.alertSuspend:showAlert(lang("dota_buy_attack_tip3"))return end local cb=function()g.moduleManager.
open(g.panelNameConst.vipPanel)end local tb={cancelCb=nil,sureCb=cb,tip1=lang("dota_buy_attack_tip4"),tip2=string.format(
lang("dota_buy_vip")),cancelBtnText=lang("dota_buy_vip_think"),sureBtnText=lang("dota_buy_vip_recharge")}g.moduleManager.
open(g.panelNameConst.vipNotEnoughPanel,tb)end end function setAttackTimes(self)if self.lb_attackNum then self.lb_attackNum:
setText(self.proxy:getLives())end end function reset(self)local canResetTimes=self.proxy:getCanResetTimes()if canResetTimes>0
then if self.proxy:checkReset()then g.alertSuspend:showAlert(lang("dota_no_reset_tip"))return end if not self.proxy:
checkBoxIsOpen()then g.alertSuspend:showAlert(lang("dota_has_box_tip"))return else self:resetTip()end else if g.mainData.
userdata.vip==g.databaseManager.vipReader:getMaxVipLevel()or g.mainData.dotaData.normal_reset>=self.DotaConst.RESET_MAX_TIMES
then g.alertSuspend:showAlert(lang("dota_reset_times_no_enough"))return end local cb=function()g.moduleManager.open(g.
panelNameConst.vipPanel)end local tb={cancelCb=nil,sureCb=cb,tip1=nil,tip2=string.format(lang("dota_buy_vip_reset")),
cancelBtnText=lang("dota_buy_vip_think"),sureBtnText=lang("dota_buy_vip_recharge")}g.moduleManager.open(g.panelNameConst.
vipNotEnoughPanel,tb)end end function resetTip(self)local spendGold=self.proxy:getResetGold()local callback=function()self.
proxy:resetDota(function()g.alertSuspend:showAlert(lang("dota_reset_ok"))AudioEngine.playEffectByID(g.soundConst.
SOUND_MISSION_GAIN)self:update()end)end local data={cancelCb=nil,sureCb=callback,tip1=string.format(lang(
"dota_reset_attack_tip")),spendNum=spendGold,title=lang("dota_tip"),cancelBtnText=lang("dota_cancel"),sureBtnText=lang(
"dota_confirm")}g.moduleManager.open(g.panelNameConst.spendGoldPanel,data)end function sweeping(self)local canResetTimes=self
.proxy:getLives()if canResetTimes<=0 then g.alertSuspend:showAlert(lang("dota_attack_times_no_enough"))return end local level
=g.mainData.userdata.level local vip=g.mainData.userdata.vip local openLevel=g.databaseManager.dotaConfigReader:
getSweepOpenLevel()local quick_sweep=g.databaseManager.dotaConfigReader:getQuickSweepOpenLevel()if level>=openLevel or g.
databaseManager.vipReader:getDotaSweepOpen(vip)==1 then local normal_dota_max=self.proxy:getNormalDotaMax()local normal_dota=
self.proxy:getNormalDota()if normal_dota_max<1 then g.alertSuspend:showAlert(lang("dota_no_sweep_layer"))elseif normal_dota==
normal_dota_max then g.alertSuspend:showAlert(lang("dota_no_sweep"))else local callback=function()g.moduleManager.open(g.
panelNameConst.dotaSweepPanel)end local confirmCbFun=function()if level>=quick_sweep then g.moduleManager.open(g.
panelNameConst.dotaQuickSweepPanel)else g.moduleManager.open(g.panelNameConst.dotaSweepPanel)end end local text=string.
format(lang("dota_sweep_tip"),normal_dota_max)g.alertManager:showRichTextAlert(text,confirmCbFun)end else local vipTip=g.
databaseManager.vipReader:getDotaSweepLv()g.alertSuspend:showAlert(string.format(lang("dota_sweep_vip_tip"),openLevel,vipTip)
)end end function _setLives(self)self:setAttackTimes()end function update(self)self:_updateButtons()self:_setLives()self:
_setStrongh()self:update_coin()end function update_coin(self)if not tolua.isnull(self.lb_hasDotaCoin)then self.lb_hasDotaCoin
:setText(g.mainData.userdata:getTowerCoin())end end function updateBoxInfo(self)self.proxy:openBox()end function elite(self)g
.moduleManager.open(g.panelNameConst.dotaElitePanel)end function backScene(self)self:regGuide()self:_setLives()self:
update_coin()super.backScene(self)end function _isAutoDotaOn(self)local adh=require("core.AutoDungeonHelper")if adh.isInTM()then return g._autoTmDotaEnabled==true end return g._autoDotaEnabled==true end function _setAutoDotaOn(self,v)local adh=require("core.AutoDungeonHelper")if adh.isInTM()then g._autoTmDotaEnabled=(v==true)else g._autoDotaEnabled=(v==true)end end function _initAutoDotaBtn(self)if not self.panel or(tolua and tolua.isnull and tolua.isnull(self.panel))then return end local adh=require("core.AutoDungeonHelper")self._autoDotaBtn,self._autoDotaLbl,self._autoDotaRefreshFn=adh.createToggleButton(self.panel,{name="Button_autoDota",x=430,y=598,width=162,height=34,zOrder=120,labelOn="Auto Tháp: BẬT",labelOff="Auto Tháp: TẮT",getState=function()return self:_isAutoDotaOn()end,onToggle=function(nv)self:_setAutoDotaOn(nv)self._autoDotaInFlight=false if nv then g.alertSuspend:showAlert("Đã BẬT Auto Tháp (Tự mở rương & leo tầng kế)")self:_scheduleAutoDota(0.15)else g.alertSuspend:showAlert("Đã TẮT Auto Tháp")end end})end function _refreshAutoDotaBtn(self)if self._autoDotaRefreshFn then self._autoDotaRefreshFn()end end function _scheduleAutoDota(self,delay)if not self:_isAutoDotaOn()or self._autoDotaInFlight then return end if not self.panel or(tolua and tolua.isnull and tolua.isnull(self.panel))then return end if self._autoDotaScheduled then return end self._autoDotaScheduled=true g.util:performWithDelay(self.panel,function()self._autoDotaScheduled=false if not self:_isAutoDotaOn()or self._autoDotaInFlight then return end if not self.panel or(tolua and tolua.isnull and tolua.isnull(self.panel))or not self.proxy then return end self:_runAutoDotaStep()end,delay or 0.22)end function _runAutoDotaStep(self)if not self:_isAutoDotaOn()or self._autoDotaInFlight or not self.proxy or not self.panel or(tolua and tolua.isnull and tolua.isnull(self.panel))then return end local adh=require("core.AutoDungeonHelper")local inTM=adh.isInTM()local curData=self.proxy:getCurrentData()if not curData then local dd=inTM and g.mainData_TM.dotaData or g.mainData.dotaData if dd and dd.checkNextChapter and dd:checkNextChapter()then self:update()self:_scheduleAutoDota(0.15)return end self:_setAutoDotaOn(false)self:_refreshAutoDotaBtn()g.alertSuspend:showAlert("Auto Tháp: Đã chinh phục tầng cao nhất!")return end if curData:getType()==self.DotaConst.CELLTYPE_BOX then if curData.status==self.DotaConst.BOX_OPEN then curData.isCurrent=false self.proxy:openBox()self:update()self:_scheduleAutoDota(0.15)return end self._autoDotaInFlight=true self.proxy:getBoxReward(function()if not self or(tolua and tolua.isnull and tolua.isnull(self))or not self.proxy then return end self._autoDotaInFlight=false local rMgr=inTM and g.rewardListInfoManager_TM or g.rewardListInfoManager if rMgr and curData.data then pcall(function()rMgr:showInfo(curData.data)end)end curData.status=self.DotaConst.BOX_OPEN curData.isCurrent=false self.proxy:openBox()self:update()self:_scheduleAutoDota(0.18)end)return end if(tonumber(self.proxy:getLives())or 0)<=0 then self:_setAutoDotaOn(false)self:_refreshAutoDotaBtn()g.alertSuspend:showAlert("Auto Tháp dừng: Đã hết lượt khiêu chiến!")return end local layerId=curData.data and curData.data.id if not layerId then self:_setAutoDotaOn(false)self:_refreshAutoDotaBtn()return end self._autoDotaInFlight=true g.network:sendMsg(self.proxy:normalAttackMethodName(),function(ret,args)if not self or(tolua and tolua.isnull and tolua.isnull(self))or not self.proxy then return end if ret=="regroup"or ret=="current_notopen"or type(ret)~="table"then self._autoDotaInFlight=false self:_setAutoDotaOn(false)self:_refreshAutoDotaBtn()if ret=="regroup"and g.panelNameConst_TM then g.moduleManager.open(g.panelNameConst_TM.dotaRegroupTips)else g.alertSuspend:showAlert("Auto Tháp dừng: Tầng hiện tại chưa mở!")end return end local dd=inTM and g.mainData_TM.dotaData or g.mainData.dotaData if dd and type(args)=="table"and tonumber(args[1])and tonumber(args[1])>(tonumber(dd.normal_max_attack_layer)or 0)then dd.normal_max_attack_layer=tonumber(args[1])end local fp=require("game.battle.fight.FightProxy"):ins()local simOk,simRep,simZip,isWin=adh.simulateBattleInPlace(fp,ret,{isJump=true,hideFightEffect=true,isShowBarrage=false,isTimeMachineAtt=inTM,isJumpRound=true},nil)local repPayload=(isWin and(simZip or simRep))or{}self.proxy:normalAttackResult(function(resRet)if not self or(tolua and tolua.isnull and tolua.isnull(self))or not self.proxy then return end self._autoDotaInFlight=false if resRet=="ok"and isWin then local rData=self.proxy:getAddReward(curData.data.reward or{})local rMgr=inTM and g.rewardListInfoManager_TM or g.rewardListInfoManager if rMgr and rData then pcall(function()rMgr:showInfo(rData)end)end self.proxy:addRewards()self.proxy:dotaUp()self.proxy:checkElite()self.proxy:checkPurgatory()sendNotification(g.shopConst.NOTE_SHOP_RED_POINT)self:update()self:_scheduleAutoDota(0.18)else self.proxy:delLives()self:update()self:_setAutoDotaOn(false)self:_refreshAutoDotaBtn()g.alertSuspend:showAlert("Auto Tháp dừng: Khiêu chiến tầng "..tostring(layerId).." thất bại!")end end,repPayload,isWin)end,{layerId})end function dispose(self)self._autoDotaInFlight=false self:_setAutoDotaOn(false)self:unregGuide()g.assetManager:removeSpriteFrameByName("dota")
self:_clearStrongh()if self.proxy then self.proxy.isAction=false end self:unloadEffect()self:removeNoter()self:unBind()self.
stronghTb=nil self.currentData=nil self.proxy=nil self.panel=nil if(not tolua.isnull(self.redRewardIcon))then self.
redRewardIcon:removeFromParentAndCleanup(true)self.redRewardIcon=nil end if self.redEliteTimesIcon then self.
redEliteTimesIcon:removeFromParentAndCleanup(true)self.redEliteTimesIcon=nil end sendNotification(g.menuConst.
NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.CAMPAIGN_TOWER})super.dispose(self)end function getName(self)return g.
sceneNameConst.dotaScene end function getGuideName(self)return"DotaScene"end function unregGuide(self)g.guideManager:
unregister(self)end function nextGuide(self)g.guideManager:nextStep(self._guideDto)end function regGuide(self)g.guideManager:
register(self)end function guideProcess(self,guideDto)self._guideDto=guideDto if guideDto.subFlag==2 then g.guideUIManager:
lockScreen(ccp(0,0),0,0)g.guideUIManager:setBlack(ccp(0,0),0,0)local cell=self.stronghTb[1]local cb=function()g.
guideUIManager:hideBlack()g.guideUIManager:unlockScreen()cell:regNextGuideCb(function()local temp=self._guideDto self:
unregGuide()g.guideManager:nextStep(temp)end)self:_guideLogic(cell:getGuideBtn(),true)end cb()elseif guideDto.subFlag==3 then
g.guideUIManager:lockScreen(ccp(0,0),0,0)local callback=function()g.guideUIManager:unlockScreen()self:_guideLogic(self.panel:
getUIByName("Button_shop"),nil,true)end UIEffectUtil:delayDoCallback(self.panel,10,callback)elseif guideDto.subFlag==5 then
if g.mainData.dotaData:normalTowerIsNew()==false then g.guideManager:jump(self._guideDto)return end g.guideManager:nextStep(
self._guideDto)end end function _guideLogic(self,btn,isScale,isMid)local _x,_y=btn:getPosition()local _size=btn:getSize()
local pos=btn:getParent():convertToWorldSpace(ccp(_x,_y))if isScale then _size=CCSize(_size.width*btn:getScaleX(),_size.
height*btn:getScaleY())pos=btn:getParent():convertToWorldSpace(ccp(_x,_y+_size.height/2))end if isMid then pos=btn:getParent(
):convertToWorldSpace(ccp(_x+_size.width/2,_y+_size.height/2))end pos=g.util:adapterPosition(pos,false)if self._guideDto.
isLock then g.guideUIManager:lockScreen(pos,_size.width/2,_size.height/2)if self._guideDto.isBlackBg then g.guideUIManager:
setBlack(pos,_size.width/2,_size.height/2)end end g.guideUIManager:showGuideFrame(pos,_size.width/2,_size.height/2)end
function guideClear(self)self._guideDto=nil end end end,true)_R("game/modules/dota/box/DotaBoxRewardCell",function(...
)module(...,_SU"BaseListViewCell",_PS)_B(_M,"ctor",223,"setData",2506)function createIcon(a,b)if a.icon==nil then a.icon=g.
priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true,nil,true)a:addChild(a.icon)a:setSize(a.icon:getSize())else
a.icon:removeFromParentAndCleanup(true)a.icon=nil a:createIcon(b)end a.icon:setAnchorPoint(ccp(0.5,0.5))a.icon:setPosition(
ccp(a:getSize().width/2,a:getSize().height/2))end _B(_M,"setSelected",2,"cancelSelected",2,"dispose",224)end)_R(
"game/modules/dota/box/DotaBoxRewardPanel",function(...)module(...,_SU"BasePanel",_PS)DotaProxy=_RM"dota.DotaProxy"DotaConst=
_RM"dota.DotaConst.DotaConst"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"DotaBoxRewardCell=_RM
"dota.box.DotaBoxRewardCell"UIEffectUtil=_RU"UIEffectUtil"function ctor(a,b,c)super.ctor(a,b,c)if c then a._isSweep=c.isSweep
end a.proxy=a.DotaProxy:ins()a:addNoter()a:_initLayout()a:_init()end function _initLayout(a)a.panel=g.baseJsonUI:new(
"UI_dota_openBox")a.listview=a.panel:getUIByName("ListView_item")a.lb_left=a.panel:getUIByName("Label_left")a.bt_open=a.panel
:getUIByName("Button_open")a.bt_back=a.panel:getUIByName("Button_back")a.img_gold=a.panel:getUIByName("Image_gold")a.img_box=
a.panel:getUIByName("Image_box")a.lb_gold=a.panel:getUIByName("Label_gold")a.openPosX=a.bt_open:getPositionX()a.backPosX=a.
bt_back:getPositionX()a:addWidget(a.panel)a:_initListView()a:setBlackBg()a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())end function _initListView(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a.
_listViewAdapter:regUI(a.listview,a.DotaBoxRewardCell,120,30,1,100,0)a.listviewPosX=a.listview:getPositionX()end _B(_M,
"setListViewPos",5662)function _init(a,b)if a.proxy:getIsOpen()==DotaConst.BOX_UNOPEN then local c=a.proxy:getOpenBoxNum()
local d=g.databaseManager.vipReader:getDotaBoxOpenTimes(g.mainData.userdata.vip)local e=a.proxy:getOpenBoxPrice(c)if b==nil
then if c>0 then b=a.proxy:getBoxDropItemsByIndex(c)else b={}end end a.lb_left:setText(string.format(lang("translate_198"),d-
c))a.lb_gold:setText(e)a.bt_open:setVisible(true)a.bt_back:setVisible(true)a.img_gold:setVisible(true)a.lb_gold:setVisible(
true)a.img_box:setVisible(false)a.listview:setVisible(true)a:setListViewPos(b)a._listViewAdapter:resetData(b)if c==0 then a.
img_box:setVisible(true)a.bt_back:setVisible(false)a.img_gold:setVisible(false)a.lb_gold:setVisible(false)a.bt_open:
setPositionX(a.openPosX-110)a.listview:setVisible(false)elseif c==d then a.bt_open:setVisible(false)a.img_gold:setVisible(
false)a.lb_gold:setVisible(false)a.bt_back:setPositionX(a.backPosX+120)else a.bt_open:setPositionX(a.openPosX)a.bt_back:
setPositionX(a.backPosX)end else Logger.showFatal("此宝箱已经开完了！！！")end end function createTabEvent(a)local
b={}b["Button_back"]=function()a:back()end b["Button_open"]=function()a:open()end return b end function createTabSound(a)
local b={}b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_open"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b
end function addBoxArmature(a,b)local c=a:createBoxArmature()a:addChild(c)c:setPosition(a.img_box:getPosition())a.img_box:
setVisible(false)a.listview:setVisible(false)a.delay=0.2 local d if a.proxy:getOpenBoxNum()==1 then d=69/60-a.delay else d=1/
60 end g.util:armaturesPlayBackCall({c},function()end)g.util:performWithDelay(a,function()AudioEngine.playEffectByID(g.
soundConst.SOUND_DOTA_BOX_OPEN)a:_init(b)a:cellEffect(function()a.bt_open:setTouchEnabled(true)a.listview:setTouchEnabled(
true)end)end,d)end function cellEffect(a,b)local c=a._listViewAdapter:getShowAllCell()local d=#c local e=a.delay if c and d>0
then local f=function(a)a:setVisible(true)UIEffectUtil:playScaleToAndFadeInThenScaleTo(a.icon,1,7,0.1,1.2,9,1)end for h=1,d-1
do local i=c[h]i:setVisible(false)g.util:performWithDelay(i,function()f(i)end,e*h)end local j=c[d]j:setVisible(false)g.util:
performWithDelay(j,function()f(j)b()end,e*d)else b()end end function createBoxArmature(a)local b=CCArmature:create(
"yinnibaoxiangTX_open")local c=b:getAnimation()if a.proxy:getOpenBoxNum()==1 then b.name="yinnibaoxiangTX_open_A"else b.name=
"yinnibaoxiangTX_open_B"end return b end function open(a)local b=a.proxy:getOpenBoxPrice(a.proxy:getOpenBoxNum())local c=
function(c)g.spendManager:spendByInfo(g.priceTypeConst.GOLD,b)a:addBoxArmature(c)end if g.spendManager:checkIsEnoughByInfo(g.
priceTypeConst.GOLD,b,true)then a.proxy:openBoxReward(c)a.bt_open:setTouchEnabled(false)a.listview:setTouchEnabled(false)end
end function back(a)local b=function()if a._isSweep then g.moduleManager.open(g.panelNameConst.dotaSweepPanel,{data=a.proxy:
getAllBoxDrop()})a.proxy:setBoxOpen()else sendNotification(g.noteConst.DOTA_BOX_CLOSE)end a:close()end a.proxy:
closeBoxReward(b)end function dispose(a)a.proxy=nil a._isSweep=nil if a._listViewAdapter then a._listViewAdapter:dispose()end
super.dispose(a)end function getName(a)return g.panelNameConst.dotaBoxRewardPanel end end)_R(
"game/modules/dota/components/DotaBoxCell",function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M,"ctor",223,"setData",2506)
function createIcon(a,b)if a.icon==nil then a.icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true,g.
priceTypeConst.TIPS_TYPE_CLICK,true,true)a:addChild(a.icon)a:setSize(a.icon:getSize())else a.icon:removeFromParentAndCleanup(
true)a.icon=nil a:createIcon(b)end end _B(_M,"dispose",224)end)_R("game/modules/dota/components/DotaBoxItem",function(...
)module(...,seeall("lib.Class"),_PS)DotaConst=_RM"dota.DotaConst.DotaConst"_B(_M,"ctor",950)function setData(a,b,c,d)a.data=b
.box_reward a.dota_id=b.id a.status=c a.isCurrent=d end function getType(a)return DotaConst.CELLTYPE_BOX end end)_R(
"game/modules/dota/components/DotaBoxItemCell",function(...)module(...,_SU"BaseUI",_PS)DotaConst=_RM
"dota.DotaConst.DotaConst"DotaProxy=_RM"dota.DotaProxy"UIEffectUtil=require"ui.UIEffectUtil"_B(_M,"createInstance",239)
function ctor(a,b,...)super.ctor(a,b)a.proxy=DotaProxy:ins()a:addNoter()a:_initLayout()end function _initLayout(a)a.panel=g.
baseJsonUI:new"UI_dota_item2"a.img_monster=a.panel:getUIByName"Image_monster"a.img_point=a.panel:getUIByName"Image_point"a.
lb_name=a.panel:getUIByName"Label_name"a:addChild(a.panel)a:setSize(a.panel:getSize())a.panel:addEvent(a:createTabEvent())end
_B(_M,"createTabEvent",2450)function addNoter(a)regNotification(g.noteConst.NOTE_CLOSE_GAIN_PANEL,a.updateStatus,a)end
function removeNoter(a)if hasNotification(g.noteConst.NOTE_CLOSE_GAIN_PANEL,a)then removeNotification(g.noteConst.
NOTE_CLOSE_GAIN_PANEL,a)end end function setCellInfo(a,b,c)a._boxData=b a.lb_name:setText(lang"dota_box_item_cell")if b.
isCurrent then a.img_monster:setTouchEnabled(true)a.img_point:setVisible(true)a.img_monster:loadTexture(string.format(
"%s%s.png",g.resPathConst.PublicSourceBox,"public_box_4_full"))a:action(c,true)a:addBoxArmature()else a.img_point:setVisible(
false)if b.status==DotaConst.BOX_OPEN then a.img_monster:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceBox,
"public_box_4_open"))a:setPosition(c)elseif b.status==DotaConst.BOX_UNOPEN then a.img_monster:loadTexture(string.format(
"%s%s.png",g.resPathConst.PublicSourceBox,"public_box_4_close"))a:action(c)a.img_monster:setTouchEnabled(true)end end end
function addBoxArmature(a)if a.boxArmature==nil then a.boxArmature=a:createBoxArmature()a:addNode(a.boxArmature)a.boxArmature
:setPosition(a.img_monster:getPosition())end end function createBoxArmature(a)local b=CCArmature:create
"yinnibaoxiangTX_changtai"local c=b:getAnimation()c:play("yinnibaoxiangTX_changtai",-1,-1,1)return b end function selected(a)
local b=function()g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a._boxData.data)end if a._boxData.isCurrent
then AudioEngine.playEffectByID(g.soundConst.SOUND_UI_DIANJIBAOXIANG)a.proxy:getBoxReward(b)else g.moduleManager.open(g.
panelNameConst.dotaBoxPanel,{dota_id=a._boxData.dota_id,data=a._boxData.data})end end function addSwordAction(a)UIEffectUtil:
playFloat(a.img_point,ccp(0,-10),ccp(0,10),.5)end function action(a,b,c)a.proxy.isAction=true if a.lb_name then a.lb_name:
setOpacity(255)end if true then a:setPosition(b)if c then a:addSwordAction()end return end a.lb_name:setOpacity(0)a:
setPosition(ccp(b.x,640))local d=CCMoveTo:create(.3,b)local e=CCEaseIn:create(d,10)local f=CCCallFunc:create(function()a.
proxy.isAction=true a.lb_name:runAction(CCFadeIn:create(3/60))local b=CCDelayTime:create(10/60)local d=CCCallFunc:create(
function()if c then a:addSwordAction()end end)a:runAction(CCSequence:createWithTwoActions(b,d))end)a:runAction(CCSequence:
createWithTwoActions(e,f))end function updateStatus(a)if a._boxData and a._boxData.isCurrent then a._boxData.status=DotaConst
.BOX_OPEN a._boxData.isCurrent=false sendNotification(g.noteConst.DOTA_BOX_OPEN)end end function dispose(a)a:removeNoter()a.
proxy=nil a._boxData=nil super.dispose(a)end end)_R("game/modules/dota/components/DotaBoxPanel",function(...)module(...,_SU
"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"DotaBoxCell=_RM"dota.components.DotaBoxCell"
function ctor(a,b,c)super.ctor(a,b,c)a._data=c and c.data or{}a._dota_id=c and c.dota_id or 1 a:_initLayout()end function
_initLayout(a)a.panel=g.baseJsonUI:new("UI_dota_box")a.listview=a.panel:getUIByName("ListView_6")a.lb_note=a.panel:
getUIByName("Label_tongguan")a:addWidget(a.panel)a.listviewPosX=a.listview:getPositionX()a:setOutSideClose(true)a:_init()end
_B(_M,"createTabEvent",533,"createTabSound",533)function _init(a)a._listViewRewardAdapter=ListViewWithBaseCellAdapter:new()a.
_listViewRewardAdapter:regUI(a.listview,DotaBoxCell,100,30,0,120,0)a._listViewRewardAdapter:resetData(a._data)a:
setListViewPos(a._data)a.lb_note:setText(string.format(lang("dota_box_panel_tip"),a._dota_id))end _B(_M,"setListViewPos",5662
)function dispose(a)if a._listViewRewardAdapter then a._listViewRewardAdapter:dispose()a._listViewRewardAdapter=nil end super
.dispose(a)end function getName(a)return g.panelNameConst.dotaBoxPanel end end)_R("game/modules/dota/components/DotaDialog",
function(...)module(...,_SU"BaseUI",_PS)HAS_MOTION=true LabelTyperDecorate=_RU"LabelTyperDecorate"function ctor(a)a._timeGap=
g.databaseManager.currentConfigReader:getConfig()["copy_interval"]+3 a._timerId=-1 a:initlayout()end _B(_M,"initlayout",5351)
function setFlip(a)a._bgImg:setFlipX(true)end _B(_M,"setDialogStr",5523)function _playMotion(a)a._dialogLbl:setText("")a.
_typerLbl=LabelTyperDecorate:new()a._typerLbl:regLabel(a._dialogLbl)local b=a._layout local c=-1 b:setAnchorPoint(ccp(1,0.5))
b:setPositionX(b:getPositionX()+b:getContentSize().width)b:setOpacity(0)b:setRotation(-30*c)local d=CCArray:create()local e=
CCRotateTo:create(7/60,c*5.2)local f=CCFadeIn:create(7/60)d:addObject(CCSpawn:createWithTwoActions(f,e))d:addObject(
CCRotateTo:create(3/60,0))local g=CCCallFunc:create(function()a._typerLbl:setText(a._dialogStr)end)d:addObject(g)b:runAction(
CCSequence:create(d))end _B(_M,"startTimer",3974,"_onTimer",5495,"clearTimer",3074,"clearTimer_lblHide",3076,"createInstance"
,239,"dispose",3593)end)_R("game/modules/dota/components/DotaStronghCell",function(...)module(...,_SU"BaseUI",_PS)DotaConst=
_RM"dota.DotaConst.DotaConst"DotaProxy=_RM"dota.DotaProxy"enDialogProxy=_RM("dialog.EnDialogProxy"):ins()DotaDialog=_RM
"dota.components.DotaDialog"_B(_M,"createInstance",239,"ctor",3287)function _initLayout(a)a.panel=g.baseJsonUI:new
"UI_dota_item"a.img_monster=a.panel:getUIByName"Image_monster"a.img_dead=a.panel:getUIByName"Image_dead"a.img_name=a.panel:
getUIByName"Image_name"a.lb_name=a.panel:getUIByName"Label_name"a.lb_num=a.panel:getUIByName"Label_num"g.util.addLabelStroke(
a.lb_name,ccc3(0,0,0))g.util.addLabelStroke(a.lb_num,ccc3(0,0,0))a:addChild(a.panel)a:setSize(a.panel:getSize())a.panel:
addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end _B(_M,"createTabEvent",2450,"createTabSound"
,1825)function setCellInfo(a,b,c)a._cellData=b a.img_dead:setVisible(true)a.img_monster:setVisible(true)local d=g.
databaseManager.pictureOffsetReader:getPictureInfoById(b.data.pic_path)a.img_monster:loadTexture(d.url)local e=a.img_monster:
getContentSize()a.img_monster:setTextureRect(CCRect(d.x,0,e.width-d.x,e.height-d.y))a.img_monster:setScaleX(d.scaleX)a.
img_monster:setScaleY(d.scaleY)a.img_monster:setFlipX(d.flip==2)local f=ccp(d.anchorOffset[1]/e.width,d.anchorOffset[2]/e.
height)a.img_monster:setAnchorPoint(f)g.uiEffectUtil:playBreathing(a.img_monster,1.5,1.03)g.util:shader(a.img_monster,0,false
)a.img_monster:setTouchEnabled(true)a.lb_name:setText(b.data.name)a.lb_num:setText(string.format(lang"dota_strongh_cell",b.
data.id))if b.status==DotaConst.NORMAL_PASS then a.img_monster:setVisible(false)a:setPosition(c)elseif b.status==DotaConst.
NORMAL_CURRENT then a.img_dead:setVisible(false)a:action(c,true)elseif b.status==DotaConst.NORMAL_UNOPEN then a.img_dead:
setVisible(false)g.util:shader(a.img_monster,1,true)a.img_monster:setTouchEnabled(false)a:action(c)end end _B(_M,"_addEffect"
,7208,"_removeEffect",3197,"action",8126)function selected(a)if a._cellData.data.id>g.databaseManager.currentConfigReader:
getTowerOpenMaxId()then g.alertSuspend:showAlert(lang"zyl_dota_1")return end if a.proxy:getLives()>0 then if a._guideCb then
local b=a._guideCb a._guideCb=nil b()end local function c()a.proxy:normalAttack()end local d=g.databaseManager.copyReader:
getCopyInfoById(a._cellData.data.strongh_id)if d.dialogPrefight and a.proxy:checkPlayDialog()then enDialogProxy:showDialog(d.
dialogPrefight,c)else c()end else g.alertSuspend:showAlert(lang"dota_strongh_cell_no_attack_times")end end _B(_M,
"addSwordArmature",4074,"createSwordArmature",4767,"_showDotaDialog",6707,"_clearCopyDialog",3187,"dispose",2520,
"regNextGuideCb",555)function getGuideBtn(a)return a.img_monster end function regGuideMotionEndCb(a,b)a._guideMotionEndCb=b
end end)_R("game/modules/dota/components/DotaStronghItem",function(...)module(...,seeall("lib.Class"),_PS)DotaConst=_RM
"dota.DotaConst.DotaConst"_B(_M,"ctor",950)function setData(a,b,c)a.status=b a.data=c end function getType(a)return DotaConst
.CELLTYPE_STRONGH end end)_R("game/modules/dota/dotaElite/DotaEliteFirstRewardPanel",function(...)module(...,_SU"BasePanel",
_PS)function ctor(a,b,c)super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._data=c.data a._cb=c.cb a._soundId=c.soundId or 201 a:_init()end function _init(a)
a:_initLayout()a:_initData()end function _initLayout(a)a.panel=g.baseJsonUI:new("UI_dota_shousheng")a:addWidget(a.panel)a.
panel_icon=a.panel:getUIByName("Panel_icon")a.lb_note=a.panel:getUIByName("Label_6")a:setOutSideClose(true)g.util.
addLabelStroke(a.lb_note,ccc3(0,0,0))AudioEngine.playEffectByID(a._soundId)end _B(_M,"_initData",4905,"close",1893,"dispose",
954)function getName(a)return g.panelNameConst.dotaEliteFirstRewardPanel end end)_R(
"game/modules/dota/dotaElite/DotaEliteHeroCell",function(...)module(...,_SU"BaseListViewCell",_PS)function ctor(a)super.ctor(
a)a.panel=g.baseJsonUI:new("UI_dota_eliteItem")a.img_choose=a.panel:getUIByName("Image_choose")a.lb_name=a.panel:getUIByName(
"Label_name")a.img_icon=a.panel:getUIByName("Image_frame")a.img_lock=a.panel:getUIByName("Image_lock")a.lb_lock=a.panel:
getUIByName("Label_lock")g.util.addLabelStroke(a.lb_lock,ccc3(0,0,0))a:addChild(a.panel)a:setSize(a.panel:getSize())a.
img_choose:setVisible(false)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end _B(_M,
"createTabEvent",2663,"createTabSound",1996,"setData",3635)function setStatus(a)a.lb_name:setText(a._data.name)a.lb_name:
setColor(ccc3(0xfe,0xe5,0xb7))a:addItemIcon(a._data.dbItem.hero_id)g.util:shader(a.img_icon,0,true)a.img_lock:setVisible(true
)if a._data.isActivate==true then if a._data.isOpen==true then if a._data.isPass==true then a.img_lock:setVisible(false)
elseif a._data.isCurrent==true then a.img_lock:setVisible(false)end else local b=g.databaseManager.dotaEliteReader:
getRowById(a._data.dbItem.pre_elite_id)local c=g.databaseManager.heroReader:getRowById(b.hero_id).name a.lb_lock:setText(
string.format(lang("dota_tip_1"),c))a.lb_name:setColor(ccc3(0xbe,0xbe,0xbe))g.util:shader(a.img_icon,1,true)end else a.
lb_lock:setText(string.format(lang("dota_tip_2"),a._data.dbItem.pre_id))a.lb_name:setColor(ccc3(0xbe,0xbe,0xbe))g.util:
shader(a.img_icon,1,true)end end _B(_M,"addItemIcon",6025)function setSelected(a)a.img_choose:setVisible(true
)sendNotification(g.noteConst.DOTA_ELITE_SELECTED,a._data)end _B(_M,"cancelSelected",611,"dispose",224)end)_R(
"game/modules/dota/dotaElite/DotaEliteItem",function(...)module(...,seeall("lib.Class"),_PS)_B(_M,"ctor",950)function
initData(a,b,c,d,e,f)a.dbItem=b a.isPass=c a.isCurrent=d a.isOpen=e a.isActivate=f a.heroDb=g.databaseManager.heroReader:
getRowById(b.hero_id)a.name=a.heroDb.name a.all_pic=a.heroDb.all_pic end _B(_M,"setPass",802,"setCurrent",2515)end)_R(
"game/modules/dota/dotaElite/DotaElitePanel",function(...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"DotaProxy=_RM"dota.DotaProxy"DotaEliteHeroCell=_RM"dota.dotaElite.DotaEliteHeroCell"
DotaEliteRewardCell=_RM"dota.dotaElite.DotaEliteRewardCell"_B(_M,"ctor",4813,"dataReady",2353)function addNoter(a)if not
hasNotification(g.noteConst.DOTA_ELITE_SELECTED,a)then regNotification(g.noteConst.DOTA_ELITE_SELECTED,a.onSelected,a)end if
not hasNotification(g.noteConst.DOTA_ELITE_ATTACK_TIMES_CHG,a)then regNotification(g.noteConst.DOTA_ELITE_ATTACK_TIMES_CHG,a.
setAttackTimes,a)end end function removeNoter(a)if hasNotification(g.noteConst.DOTA_ELITE_SELECTED,a)then removeNotification(
g.noteConst.DOTA_ELITE_SELECTED,a)end if hasNotification(g.noteConst.DOTA_ELITE_ATTACK_TIMES_CHG,a)then removeNotification(g.
noteConst.DOTA_ELITE_ATTACK_TIMES_CHG,a)end end function _initLayout(a)a.panel=g.baseJsonUI:new("UI_dota_elite")a.lb_title=a.
panel:getUIByName("Label_title")a.lb_name=a.panel:getUIByName("Label_name")a.img_gold=a.panel:getUIByName("Image_reward1")a.
lb_gold=a.panel:getUIByName("Label_reward1")a.lb_times=a.panel:getUIByName("Label_leftTimes")a.bt_addition=a.panel:
getUIByName("Button_plus")a.listview_reward=a.panel:getUIByName("ListView_reward2")a.bt_battle=a.panel:getUIByName(
"Button_battle")a.pn_sweep=a.panel:getUIByName("Panel_sweep")a.bt_battle2=a.panel:getUIByName("Button_battle2")a.bt_sweep=a.
panel:getUIByName("Button_sweep")a.listview=a.panel:getUIByName("ListView_3")a.img_down=a.panel:getUIByName("Image_down")a.
img_up=a.panel:getUIByName("Image_up")a.lb_receive=a.panel:getUIByName("Label_receive")a.panel_locatin=a.panel:getUIByName(
"Panel_locatin")a.bt_battle:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.bt_battle2:enableTitleStroke(ccc3(0x5c,0x33,0x20)
,1,true)a.bt_sweep:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)g.util.addLabelStroke(a.lb_title,ccc3(0x2d,0x1a,0x08))a:
addWidget(a.panel)a:setOutSideClose(true)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound()
)a:_initEliteAutoNextBtn()end function _initEliteAutoNextBtn(a)if not a.bt_battle then return end local p=a.bt_battle:getParent()if not p then return end local bx,by=a.bt_battle:getPosition()local b=Button:create()b:loadTextures("jsonUI/publicSource/button/public_button_anniu5.png","jsonUI/publicSource/button/public_button_anniu5.png","jsonUI/publicSource/button/public_button_anniu5.png")b:setName("Button_autoNext")b:setScale(0.92)b:setPosition(ccp(bx-215,by))b:setTitleText("Tự đánh tiếp")b:setTitleFontSize(20)b:setTitleColor(ccc3(255,255,255))if b.enableTitleStroke then b:enableTitleStroke(ccc3(0x5c,0x26,0x0a),2,true)end b:addTouchEventListener(function(_,ev)if ev==TOUCH_EVENT_ENDED then a:_toggleEliteAutoNext()end end)p:addChild(b,20)a._autoNextBtn=b a:_updateEliteAutoNextBtn()end function _updateEliteAutoNextBtn(a)if not a._autoNextBtn or(tolua and tolua.isnull and tolua.isnull(a._autoNextBtn))then return end local on=a.proxy and a.proxy._eliteAutoNext==true a._autoNextBtn:setTitleText(on and"Dừng tự đánh"or"Tự đánh tiếp")a._autoNextBtn:setColor(on and ccc3(140,255,140)or ccc3(255,255,255))end function _toggleEliteAutoNext(a)if not a.proxy then return end a.proxy._eliteAutoNext=not(a.proxy._eliteAutoNext==true)a:_updateEliteAutoNextBtn()if a.proxy._eliteAutoNext and a.dotaEliteData and a.dotaEliteData.isOpen then a:battle()end end function createTabEvent(a)local b={}b["Button_plus"]=function()a:buyTimes()end b["Button_battle"]=function()a:battle()
end b["Button_battle2"]=function()a:battle()end b["Button_sweep"]=function()if a.proxy:getEliteAttackTimes()+a.proxy:
getCanBuyTimes()>0 then g.moduleManager.open(g.panelNameConst.dotaEliteSweepChooseNumPanel,a.dotaEliteData)else g.
alertSuspend:showAlert(lang("translate_1189"))end end return b end _B(_M,"createTabSound",5103)function _init(a)a.
_listViewHeroAdapter=ListViewWithBaseCellAdapter:new()a._listViewHeroAdapter:regUI(a.listview,a.DotaEliteHeroCell,150,0,0,135
,0)a._listViewHeroAdapter:regScorllViewEventCb(a.heroCellArrow,a)a._listViewRewardAdapter=ListViewWithBaseCellAdapter:new()a.
_listViewRewardAdapter:regUI(a.listview_reward,a.DotaEliteRewardCell,70,0,0,70,0)end function _update(a)a:setAttackTimes()a.
_listViewHeroAdapter:resetData(a.proxy:getEliteDotaTb())a:selectedCurrent()if a.proxy and a.proxy._eliteAutoNext then g.timerManager:addTimer(0.5,nil,function()if a.proxy and a.proxy._eliteAutoNext and a.panel and not tolua.isnull(a.panel)and a.dotaEliteData and a.dotaEliteData.isOpen and not a.dotaEliteData.isPass then a:battle()elseif a.proxy and a.proxy._eliteAutoNext then a.proxy._eliteAutoNext=false a:_updateEliteAutoNextBtn()end end,1)end end _B(_M,"fixedTimeRefreshView",177,
"selectedCurrent",6391)function onSelected(a,b)local c=b.data a:setFirstReward(c)if a.dotaEliteData then if a.dotaEliteData.
dbItem.id==c.dbItem.id then return end end a.dotaEliteData=c a:setHeroBg(c.dbItem.hero_id)a.lb_name:setText(c.name)a.
_listViewRewardAdapter:resetData(c.dbItem.reward)a:removeHeroSound()a:playHeroSound(c.dbItem.hero_id)end _B(_M,
"getDefaultSound",5428,"playHeroSound",3407,"removeHeroSound",2585)function setFirstReward(a,b)if tolua.isnull(a.panel)then
return end local c=b.dbItem.first_reward local d=c[1][1]local e=c[1][3]a.img_gold:loadTexture(g.priceIconFactory:
getPriceIconPath(d))a.lb_gold:setText(e)if b.isPass then a.lb_receive:setVisible(true)else a.lb_receive:setVisible(false)end
a:battleButtonStatus(b)end function setHeroBg(a,b)if a.heroArmature==nil then local c=g.databaseManager.heroReader:
getRowById(b)if a.dotaEliteData.dbItem.spine_offset_id then a.heroArmature=g.spineSpriteManager:getLihuiOffsetSprite(a.
dotaEliteData.dbItem.spine_offset_id)a.panel_locatin:addChild(a.heroArmature)else local d={type=g.modelConst.MT_NPC,motion_id
=c.motion_id,npcData={},is_scale=c.is_scale}a.heroArmature=g.actionDisplayManager:getActionSprite(d)a.panel_locatin:addNode(a
.heroArmature)a.heroArmature:setScale(1.5)end else a.heroArmature:dispose()a.heroArmature:removeFromParentAndCleanup(true)a.
heroArmature=nil a:setHeroBg(b)end end _B(_M,"setAttackTimes",1401)function battleButtonStatus(a,b)if b.isOpen then if b.
isPass then a.pn_sweep:setVisible(true)a.bt_battle:setVisible(false)else a.pn_sweep:setVisible(false)a.bt_battle:setVisible(
true)a.bt_battle:setTouchEnabled(true)g.util:shader(a.bt_battle,0,false)end else a.pn_sweep:setVisible(false)a.bt_battle:
setVisible(true)a.bt_battle:setTouchEnabled(false)g.util:shader(a.bt_battle,1,false)end end _B(_M,"heroCellArrow",5556)
function battle(a)if a.proxy:getEliteAttackTimes()>0 then a:removeHeroSound()a.proxy:eliteAttack(a.dotaEliteData.dbItem.id)
else g.alertSuspend:showAlert(lang("dota_strongh_cell_no_attack_times"))end end function buyTimes(a)local b=a.proxy:
getCanBuyTimes()if b>0 then g.moduleManager.open(g.panelNameConst.dotaEliteQuickBuyPanel,b)else if g.mainData.userdata.vip==g
.databaseManager.vipReader:getMaxVipLevel()then g.alertSuspend:showAlert(lang("dota_tip_4"))return end local c=function()g.
moduleManager.open(g.panelNameConst.vipPanel)end local d={cancelCb=nil,sureCb=c,tip1=lang("dota_buy_attack_tip4"),tip2=string
.format(lang("dota_buy_vip")),cancelBtnText=lang("dota_buy_vip_think"),sureBtnText=lang("dota_buy_vip_recharge")}g.
moduleManager.open(g.panelNameConst.vipNotEnoughPanel,d)end end _B(_M,"backPanel",1006)function dispose(a)if a.proxy then a.proxy._eliteAutoNext=false end super.dispose(a)a:
removeNoter()a:removeHeroSound()a.dotaEliteData=nil a.panel=nil a._listViewHeroAdapter:dispose()a._listViewRewardAdapter:
dispose()a.proxy=nil if a.heroArmature then a.heroArmature:dispose()a.heroArmature:removeFromParentAndCleanup(true)a.
heroArmature=nil end sendNotification(g.noteConst.DOTA_ELITE_RED_POINT)end function getName(a)return g.panelNameConst.
dotaElitePanel end end)_R("game/modules/dota/dotaElite/DotaEliteQuickBuyPanel",function(...)module(...,_SU"BasePanel",_PS)
DotaData=g.mainData.dotaData DotaProxy=_RM("dota.DotaProxy"):ins()PageNavigator=_RU"PageNavigatorUI"_B(_M,"ctor",3263,"init",
4329,"initPanel",8159,"initPanelData",2467,"setBuyNum",6682)function createTabEvent(a)local b={}b["Button_buy"]=function()if
a.tmpData.cost>g.mainData.userdata.gold then local b={cancelCb=nil,sureCb=function()g.moduleManager.open(g.panelNameConst.
vipPanel)end,tip1=lang("world_team_23"),tip2=lang("translate_930"),cancelBtnText=lang("ui_560"),sureBtnText=lang("ui_1880")}g
.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,b)else DotaProxy:buyDotaTimes(a.tmpData.addNum,a.tmpData.cost)end end
b["Button_cancel"]=function()a:close()end b["Button_add10"]=function()a:addTen()end b["Button_reduce10"]=function()a:
reduceTen()end return b end _B(_M,"createTabSound",5112,"addTen",3436,"reduceTen",3437,"getName",393,"clear",221)end)_R(
"game/modules/dota/dotaElite/DotaEliteRewardCell",function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M,"ctor",223,
"setData",2506)function createIcon(a,b)if a.icon==nil then a.icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.
TYPE_3,true)a:addChild(a.icon)a:setSize(a.icon:getSize())else a.icon:removeFromParentAndCleanup(true)a.icon=nil a:createIcon(
b)end end _B(_M,"dispose",224)end)_R("game/modules/dota/dotaElite/DotaEliteSweepChooseNumPanel",function(...)module(...,_SU
"baseSweep.BaseSweepChooseNumPanel",_PS)PageNavigator=_RU"PageNavigatorUI"DotaProxy=_RM("dota.DotaProxy"):ins()_B(_M,
"initData",4294,"addNoter",2,"removeNoter",2,"getJsonName",27,"initExtendUI",5023,"initPanelData",3485,"setChooseNum",6867,
"createTabEvent",3089,"createTabSound",2589,"checkHandler",2075)function confirmHandler(a)if a.tmpData.cost>g.mainData.
userdata.gold then local b={cancelCb=nil,sureCb=function()g.moduleManager.open(g.panelNameConst.vipPanel)end,tip1=lang(
"world_team_23"),tip2=lang("translate_930"),cancelBtnText=lang("ui_560"),sureBtnText=lang("ui_1880")}g.moduleManager.open(g.
panelNameConst.vipNotEnoughPanel,b)else local c=0 if a.allNum>a.restNum then c=a.allNum-a.restNum end if not a.isIgnoreGold
and c>0 then local d=function()DotaProxy:buyAndSweepElite(a.initData,a.allNum,c,a.tmpData.cost)end local e={sureCb=d,tip1=
string.format(lang("translate_1193"),a.tmpData.cost),spendNum=a.tmpData.cost}g.moduleManager.open(g.panelNameConst.
spendGoldPanel,e)else DotaProxy:buyAndSweepElite(a.initData,a.allNum,c,a.tmpData.cost)end end end _B(_M,"getName",394,"clear"
,3045)end)_R("game/modules/dota/dotaElite/DotaEliteSweepItem",function(...)module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"DropItemCell_sweep=_RM"copy.common.DropItemCell_sweep"function
ctor(a,b)super.ctor(a,b)a.panel=g.baseJsonUI:new("UI_dota_elite_sweep_item")a:addChild(a.panel)a.orderLab=a.panel:
getUIByName("Label_order")a.itemLVA=ListViewWithBaseCellAdapter:new()a.itemLVA:regUI(a.panel:getUIByName("ListView_item"),
DropItemCell_sweep,80,20)g.util.addLabelStrokeHex(a.orderLab,"7a0700",1)end _B(_M,"setData",5404,"clearData",222,"dispose",
2249)end)_R("game/modules/dota/dotaElite/DotaEliteSweepPanel",function(...)module(...,_SU"baseSweep.BaseSweepPanel",_PS)
DotaProxy=_RM("dota.DotaProxy"):ins()_B(_M,"initData",3028,"initConst",3936,"addNoter",1437,"removeNoter",843,"initExtendUI",
2,"getJsonName",26,"onSweepStateChg",7559,"clear",4054,"getName",395)end)_R("game/modules/dota/dotaSweep/DotaQuickSweepPanel"
,function(...)module(...,_SU"BasePanel",_PS)DotaProxy=_RM"dota.DotaProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"GainItemCell=_RM"uiModule.GainItemCell"UIEffectUtil=_RU"UIEffectUtil"DotaConst=_RM
"dota.DotaConst.DotaConst"function dispose(a)a:dotaBackUpdate()super.dispose(a)end function ctor(a,b,c)super.ctor(a,b,c)a.
_proxy=a.DotaProxy:ins()a.chapter=a._proxy:getChapter()local d=a._proxy:getNormalDotaMax()-a._proxy:getNormalDota()if d<=0
then g.alertSuspend:showAlert(lang("translate_1524"))a:close()return end a._proxy:sendQuickSweep(function(b)a:dataReady(b)end
)end function dataReady(a,b)a:initLayout()a:updateLayout(b)end function initLayout(a)a._panel=g.baseJsonUI:new(
"UI_dota_sweep")a:addWidget(a._panel)a._panel:addEvent(a:createTabEvent())a._panel:addTouchBeginSoundMap(a:createTabSound())a
._btn_sure=a._panel:getUIByName("Button_confirm")a._btn_sure:enableTitleStroke(ccc3(0,0,0),1,true)a._btn_sure:setVisible(
true)a:setOutSideClose(true,true)a._list_view=a._panel:getUIByName("ListView_main")a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:
regUI(a._list_view,a.GainItemCell,130,10,4,130,20)a:setBlackBg()end function updateLayout(a,b)a._reward=b or{}local c=2 local
d=a._reward["coins"]or{}for e=1,c do local f=a._panel:getUIByName("Image_reward"..e)local h=a._panel:getUIByName(
"Label_reward"..e)if d[e]then f:setVisible(true)local i=g.priceIconFactory:getPriceIconPath(d[e][1],g.priceTypeConst.TYPE_6)f
:loadTexture(i)h:setText(d[e][3])else f:setVisible(false)h:setText("")end end a:updateList()end function updateList(a)a.
_items=a._reward["items"]or{}local b=#a._items if b>0 and b<4 then local c=a._list_view:getPositionX()+(a._list_view:getSize(
).width-130*b-30*(b-1))/2 a._list_view:setPositionX(c)end a._list_adapter:resetData(a._items)if b>0 then local d=a.
_list_adapter:getShowAllCell()a:moveMotion(d)else a._btn_sure:setVisible(true)end end function moveMotion(a,b)a._list_adapter:setTouchMovedEnabled(true)a:showItemsByStep(b,nil,0)a._btn_sure:setVisible(true)a:setOutSideClose(true,true)end function showItemsByStep(a,b,c,d)local f=b and#b or 0 if f>0 then for h=1,f do local i=b[h]if i and not tolua.isnull(i)then i:setVisible(true)if i.setOpacity then i:setOpacity(255)end end end AudioEngine.playEffectByID(400)end if#a._items>10 then a._list_view:setTouchEnabled(true)else a._list_view:setTouchEnabled(false)end if c then c()end end function dotaBackUpdate(a)local nc=(_G.TMContext and _G.TMContext.isActive and _G.TMContext.isActive()and g.noteConst_TM)or g.noteConst if a.chapter<a._proxy:getChapter()then if
a._proxy:getCurrentData():getType()==a.DotaConst.CELLTYPE_BOX then if a._proxy:checkBox()then sendNotification(nc.
DOTA_CHANGE_CHAPTER)else sendNotification(nc.DOTA_SWEEP_UPDATE)end else sendNotification(nc.
DOTA_CHANGE_CHAPTER)end else sendNotification(nc.DOTA_SWEEP_UPDATE)end end _B(_M,"createTabEvent",2752,
"createTabSound",1933)function getName(a)return g.panelNameConst.dotaQuickSweepPanel end end)_R(
"game/modules/dota/dotaSweep/DotaSweepItemCell",function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M,"ctor",223,"setData",
2506)function createIcon(a,b)if a.icon==nil then a.icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true)a
:addChild(a.icon)a:setSize(a.icon:getSize())else a.icon:removeFromParentAndCleanup(true)a.icon=nil a:createIcon(b)end end _B(
_M,"setSelected",2,"cancelSelected",2,"dispose",224)end)_R("game/modules/dota/dotaSweep/DotaSweepItemCell1",function(...
)module(...,_SU"BaseListViewCell",_PS)function ctor(a)super.ctor(a)a._item=g.baseJsonUI:new"UI_dota_saoDangItem1"a:addChild(a
._item)a._timesLbl=a._item:getUIByName"Label_saoDangItemCiShu"a._towerCoinLbl=a._item:getUIByName"Label_saoDangItemExpValue"a
._copperLbl=a._item:getUIByName"Label_saoDangItemGold"a.panel_hunjingshi=a._item:getUIByName"Panel_hunjingshi"a.panel_yinbi=a
._item:getUIByName"Panel_yinbi"a:setSize(a._item:getSize())a.panel_yinbi:setVisible(false)a.panel_hunjingshi:setVisible(false
)a._item:setVisible(false)end _B(_M,"getAddReward",7321,"getAddBackReward",6431)function setData(a,b,c)if a._lastDataRef==b
and a._lastIndex==c and b~=nil then return end a._lastDataRef=b a._lastIndex=c super.setData(a,b,c)a._timesLbl:setText(string
.format(lang"dota_sweep_item_cell1_tip",b._data.reward.data.id))local d=a:getAddReward(b._data.reward.data.reward)for e,f in
ipairs(d)do if f[1]==g.priceTypeConst.TOWER_COIN then a._towerCoinLbl:setText(string.format("+%i",f[3]))elseif f[1]==g.
priceTypeConst.COPPER then a._copperLbl:setText(string.format("+%i",f[3]))end end if a._item then a._item:stopAllActions()a.
panel_hunjingshi:stopAllActions()a.panel_yinbi:stopAllActions()a.panel_yinbi:setVisible(true)a.panel_hunjingshi:setVisible(
true)a._item:setVisible(true)end local h=false if a._isShowMotion and h then a._isShowMotion=false a:rewardAction()end end
_B(_M,"showMotion",558)function rewardAction(a)if a._item then a._item:stopAllActions()a._item:setOpacity(255)a._item:
setVisible(true)end if a.panel_hunjingshi then a.panel_hunjingshi:stopAllActions()a.panel_hunjingshi:setOpacity(255)a.
panel_hunjingshi:setVisible(true)end if a.panel_yinbi then a.panel_yinbi:stopAllActions()a.panel_yinbi:setOpacity(255)a.
panel_yinbi:setVisible(true)end end _B(_M,"dispose",957,"clearData",2337)end)_R(
"game/modules/dota/dotaSweep/DotaSweepItemCell2",function(...)module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"DotaSweepItemCell=_RM"dota.dotaSweep.DotaSweepItemCell"function
ctor(a)super.ctor(a)a._item=g.baseJsonUI:new("UI_dota_saoDangItem2")a:addChild(a._item)a._listview=a._item:getUIByName(
"ListView_saoDangItemItem")a._lb_baoxiang=a._item:getUIByName("Label_saoDangItemCiShu")a:setSize(a._item:getSize())a.
_lb_baoxiang:setText("")a._armatureName="saodangbaoxiangjiangliTX"a._armature=CCArmature:create(a._armatureName)a._armature:
setPositionY(a._armature:getPositionY()-62)a._lb_baoxiang:addNode(a._armature)a:_initListView()end function _initListView(a)a
._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._listview,DotaSweepItemCell,100,20,1,600,0)a.
_listviewPosX=a._listview:getPositionX()end function setListViewPos(a,b)if#b<5 then a._listview:setPositionX(a._listviewPosX+
(a._listview:getSize().width-105*#b-20*(#b-1))/2)end end function setData(a,b,c)super.setData(a,b,c)a:setListViewPos(b._data.
drop)a._listViewAdapter:resetData(b._data.drop)local d=a._listViewAdapter:getShowAllCell()local e={}for f,h in ipairs(d)do
local i=h.icon i:setVisible(true)i:stopAllActions()e[f]=i end if a._item then a._item:stopAllActions()a._item:setVisible(true
)end if a._armature then a._armature:getAnimation():setSpeedScale(100)a._armature:getAnimation():play("baoxiangjiangli")end
local j=g.mainData.userdata.level<g.databaseManager.currentConfigReader:getTowerSpeedUp()if a._isShowMotion and j then a.
_isShowMotion=false a:rewardAction()end end function rewardAction(a)local b=a._listViewAdapter:getShowAllCell()local c={}for
d,e in ipairs(b)do c[d]=e.icon end for f,h in pairs(c)do h:setVisible(false)end local function i()g.motionManager:
showAndScaleToItemsByStep(c,nil,7/60,nil,nil,nil,nil,g.soundConst.SOUND_ITEM_SHOW)end local function j()AudioEngine.
playEffectByID(g.soundConst.SOUND_MISSION_GAIN)local b=a._armature:getAnimation()b:setSpeedScale(1)b:play("saodangtubiaoTX")b
:setMovementEventCallFunc(function(a,c)if tonumber(c)==1 then if b:getSpeedScale()==1 then end end end)g.uiEffectUtil:
delayDoCallback(a,20,i)end g.uiEffectUtil:playFadeIn(a._item,1,10,j)end function showMotion(a,b)a._isShowMotion=b if b then
end end _B(_M,"dispose",2232)end)_R("game/modules/dota/dotaSweep/DotaSweepItemCell3",function(...)module(...,_SU
"BaseListViewCell",_PS)function ctor(a)super.ctor(a)a._item=g.baseJsonUI:new("UI_dota_saoDangItem3")a:addChild(a._item)a:
setSize(a._item:getSize())end function createTabEvent(a)local b={}b["Panel_10"]=function()g.moduleManager.open(g.
panelNameConst.dotaBoxRewardPanel)end return b end function setData(a,b,c)super.setData(a,b,c)end _B(_M,"dispose",224)end)_R(
"game/modules/dota/dotaSweep/DotaSweepPanel",function(...)module(...,_SU"BasePanel",_PS)DotaProxy=_RM"dota.DotaProxy"
ListViewUnfixedHeightAdapter=_RU"listViewAdapter.listViewUnfixedHeightAdapter.ListViewUnfixedHeightAdapter"DotaConst=_RM
"dota.DotaConst.DotaConst"DTO=_RS"ListViewUnfixedHeightDto"function ctor(a,b,c)super.ctor(a,b,c)a.proxy=DotaProxy:ins()a.
_speed_up=g.mainData.userdata.level>=g.databaseManager.currentConfigReader:getTowerSpeedUp()a.chapter=a.proxy:getChapter()a.
_needAddNum=a.proxy:getNormalDotaMax()-a.proxy:getNormalDota()a:_initLayout()end function _initLayout(a)a._panel=g.baseJsonUI
:new("UI_dota_saoDang")a:addWidget(a._panel)a._panel:addEvent(a:_createTabEvent())a._panel:addTouchBeginSoundMap(a:
createTabSound())a._completeBtn=a._panel:getUIByName("Button_done")a._completeBtn:enableTitleStroke(ccc3(0,0,0),1,true)a.
_completeBtn:setVisible(false)a._sweepingLbl=a._panel:getUIByName("Label_saoDang")a._sweepingLbl:setVisible(false)a:
_initListView()a:setBlackBg()a:_startSweepingLblAction()a:checkIsBox()end function checkIsBox(a)local b=a.proxy:
getCurrentData()if b:getType()==DotaConst.CELLTYPE_BOX then local c=function()a:showBoxReward(b.data)a.proxy:setBoxOpen()end
g.uiEffectUtil:delayDoCallback(a,40,c)else a:_recircleTimer()end end function _startSweepingLblAction(a)a._completeBtn:
setOpacity(0)local b=CCArray:create()b:addObject(CCFadeIn:create(0.5))a._completeBtn:runAction(CCSequence:create(b))a.
_completeBtn:setVisible(true)a._completeBtn:setTitleText(lang("dota_sweep_panel_end_tip"))end function _recircleTimer(a)a:
_clearTimer()if a._needAddNum>0 then local b=0.5 if a._speed_up then b=0.1 end a._timerId=g.timerManager:addTimer(b,nil,a.
_reSweep,1,nil,a)else a:_sweepEnd()end end function _sweepEnd(a)AudioEngine.playEffectByID(481)g.alertSuspend:showAlert(lang(
"dota_sweep_panel_end_complete_tip"))a._completeBtn:setOpacity(0)local b=CCArray:create()b:addObject(CCFadeIn:create(0.5))a.
_completeBtn:runAction(CCSequence:create(b))a._completeBtn:setVisible(true)a._completeBtn:setTitleText(lang(
"dota_sweep_panel_end_complete_tip"))end _B(_M,"_clearTimer",3074)function _reSweep(a)a:_clearTimer()local function b(b)a:
_addData(b)a._needAddNum=a._needAddNum-1 local c=a.proxy:getCurrentData()if c.data.is_box==1 then local d=function()a:
showBoxReward(c.data.box_reward)end if a._speed_up then d()else g.uiEffectUtil:delayDoCallback(a,40,d)end else a:
_recircleTimer()end end a.proxy:sweep(b)end function showBoxReward(a,b)local c=DTO:new()c:setData({type=2,drop=b})c:
setCellHeight(184)a:_addData(c)local d=function()a:_recircleTimer()end if a._speed_up then d()else g.uiEffectUtil:
delayDoCallback(a,30,d)end end _B(_M,"_addData",4396)function _initListView(a)a._listViewUnfixedHeightAdapter=
ListViewUnfixedHeightAdapter:new()a._listViewUnfixedHeightAdapter:regUI(a._panel:getUIByName("ListView_saoDang"),nil,5,1)a.
_listViewUnfixedHeightAdapter:regCellCreater(a.cellCreater,a)a._dataLen=0 end _B(_M,"checkCellMotion",1527)function
cellCreater(a,b,c)local d=c._data.type local e=a._listViewUnfixedHeightAdapter:getCellByCellTypeFromPool(string.format(
"DotaSweepItemCell%s",d))if e~=nil then a:checkCellMotion(b,e)return e end e=require(string.format(
"game.modules.dota.dotaSweep.DotaSweepItemCell%s",d)):new()e:setCellType(string.format("DotaSweepItemCell%s",d))a:
checkCellMotion(b,e)return e end function _createTabEvent(a)local b={}b["Button_done"]=function(...)a:_click()end return b
end _B(_M,"createTabSound",1937,"_click",143)function dota_back_update(a)if a.chapter<a.proxy:getChapter()then if a.proxy:
getCurrentData():getType()==DotaConst.CELLTYPE_BOX then if a.proxy:checkBox()then sendNotification(g.noteConst.
DOTA_CHANGE_CHAPTER)else sendNotification(g.noteConst.DOTA_SWEEP_UPDATE)end else sendNotification(g.noteConst.
DOTA_CHANGE_CHAPTER)end else sendNotification(g.noteConst.DOTA_SWEEP_UPDATE)end end function dispose(a)a.proxy:breakSweepCb()
a:dota_back_update()a:_clearTimer()a.chapter=nil if a._listViewUnfixedHeightAdapter then a._listViewUnfixedHeightAdapter:
dispose()end a._listViewUnfixedHeightAdapter=nil a._panel=nil super.dispose(a)end function getName(a)return g.panelNameConst.
dotaSweepPanel end end)_R("game/modules/dota/purgatory/DotaPurgatoryHeroCell",function(...)module(...,_SU"BaseListViewCell",
_PS)_B(_M,"ctor",7615,"createTabEvent",2663,"createTabSound",1996,"setData",3635)function setStatus(a)a.lb_name:setText(a.
_data.name)a.lb_name:setColor(ccc3(0xfe,0xe5,0xb7))a:addItemIcon(a._data.dbItem.hero_id)g.util:shader(a.img_icon,0,true)a.
img_lock:setVisible(true)if not g.mainData.dotaData:isLevelReachById(a._data.dbItem.id)then a.lb_lock:setText(string.format(
lang("translate_714"),a._data.dbItem.open_level))a.lb_name:setColor(ccc3(0xbe,0xbe,0xbe))g.util:shader(a.img_icon,1,true)
return end if a._data.isActivate==true then if a._data.isOpen==true then if a._data.isPass==true then a.img_lock:setVisible(
false)elseif a._data.isCurrent==true then a.img_lock:setVisible(false)end else local b=g.databaseManager.dotaPurgatoryReader:
getRowById(a._data.dbItem.pre_purgatory_id)local c=g.databaseManager.heroReader:getRowById(b.hero_id).name a.lb_lock:setText(
string.format(lang("dota_tip_1"),c))a.lb_name:setColor(ccc3(0xbe,0xbe,0xbe))g.util:shader(a.img_icon,1,true)end else a.
lb_lock:setText(string.format(lang("dota_tip_2"),a._data.dbItem.pre_id))a.lb_name:setColor(ccc3(0xbe,0xbe,0xbe))g.util:
shader(a.img_icon,1,true)end end _B(_M,"addItemIcon",6025)function setSelected(a)a.img_choose:setVisible(true
)sendNotification(g.noteConst.NOTE_DOTA_PURGATORY_SELECTED,a._data)end _B(_M,"cancelSelected",611,"dispose",224)end)_R(
"game/modules/dota/purgatory/DotaPurgatoryItem",function(...)module(...,seeall("lib.Class"),_PS)_B(_M,"ctor",950)function
initData(a,b,c,d,e,f)a.dbItem=b a.isPass=c a.isCurrent=d a.isOpen=e a.isActivate=f a.heroDb=g.databaseManager.heroReader:
getRowById(b.hero_id)a.name=a.heroDb.name a.all_pic=a.heroDb.all_pic a.condition_str=a:getConditionStr()end _B(_M,
"getConditionStr",7119,"setPass",802,"setCurrent",2515)end)_R("game/modules/dota/purgatory/DotaPurgatoryPanel",function(...
)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"DotaPurgatoryHeroCell=_RM
"dota.purgatory.DotaPurgatoryHeroCell"DotaPurgatoryRewardCell=_RM"dota.purgatory.DotaPurgatoryRewardCell"DotaProxy=_RM
"dota.DotaProxy"_B(_M,"ctor",4813,"dataReady",2353)function addNoter(a)if not hasNotification(g.noteConst.
NOTE_DOTA_PURGATORY_SELECTED,a)then regNotification(g.noteConst.NOTE_DOTA_PURGATORY_SELECTED,a.onSelected,a)end if not
hasNotification(g.noteConst.NOTE_DOTA_PURGATORY_ATTACK_TIMES_CHG,a)then regNotification(g.noteConst.
NOTE_DOTA_PURGATORY_ATTACK_TIMES_CHG,a.setAttackTimes,a)end end function removeNoter(a)if hasNotification(g.noteConst.
NOTE_DOTA_PURGATORY_SELECTED,a)then removeNotification(g.noteConst.NOTE_DOTA_PURGATORY_SELECTED,a)end if hasNotification(g.
noteConst.NOTE_DOTA_PURGATORY_ATTACK_TIMES_CHG,a)then removeNotification(g.noteConst.NOTE_DOTA_PURGATORY_ATTACK_TIMES_CHG,a)
end end function _initLayout(a)a.panel=g.baseJsonUI:new("UI_dota_purgatory")a.lb_title=a.panel:getUIByName("Label_title")a.
lb_name=a.panel:getUIByName("Label_name")a.lb_condition=a.panel:getUIByName("Label_reward1")a.lb_times=a.panel:getUIByName(
"Label_leftTimes")a.bt_addition=a.panel:getUIByName("Button_plus")a.listview_reward=a.panel:getUIByName("ListView_reward2")a.
bt_battle=a.panel:getUIByName("Button_battle")a.pn_sweep=a.panel:getUIByName("Panel_sweep")a.bt_battle2=a.panel:getUIByName(
"Button_battle2")a.bt_sweep=a.panel:getUIByName("Button_sweep")a.listview=a.panel:getUIByName("ListView_3")a.img_down=a.panel
:getUIByName("Image_down")a.img_up=a.panel:getUIByName("Image_up")a.panel_locatin=a.panel:getUIByName("Panel_locatin")a.
bt_battle:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.bt_battle2:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.bt_sweep
:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)g.util.addLabelStroke(a.lb_title,ccc3(0x2d,0x1a,0x08))a:addWidget(a.panel)a:
setOutSideClose(true)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:_initPurgAutoNextBtn()end function _initPurgAutoNextBtn(a)if not a.bt_battle then return end local p=a.bt_battle:getParent()if not p then return end local bx,by=a.bt_battle:getPosition()local b=Button:create()b:loadTextures("jsonUI/publicSource/button/public_button_anniu5.png","jsonUI/publicSource/button/public_button_anniu5.png","jsonUI/publicSource/button/public_button_anniu5.png")b:setName("Button_autoNext")b:setScale(0.92)b:setPosition(ccp(bx-215,by))b:setTitleText("Tự đánh tiếp")b:setTitleFontSize(20)b:setTitleColor(ccc3(255,255,255))if b.enableTitleStroke then b:enableTitleStroke(ccc3(0x5c,0x26,0x0a),2,true)end b:addTouchEventListener(function(_,ev)if ev==TOUCH_EVENT_ENDED then a:_togglePurgAutoNext()end end)p:addChild(b,20)a._autoNextBtn=b a:_updatePurgAutoNextBtn()end function _updatePurgAutoNextBtn(a)if not a._autoNextBtn or(tolua and tolua.isnull and tolua.isnull(a._autoNextBtn))then return end local on=a.proxy and a.proxy._purgAutoNext==true a._autoNextBtn:setTitleText(on and"Dừng tự đánh"or"Tự đánh tiếp")a._autoNextBtn:setColor(on and ccc3(140,255,140)or ccc3(255,255,255))end function _togglePurgAutoNext(a)if not a.proxy then return end a.proxy._purgAutoNext=not(a.proxy._purgAutoNext==true)a:_updatePurgAutoNextBtn()if a.proxy._purgAutoNext and a.dotaPurgatoryData and a.dotaPurgatoryData.isOpen then a:battle()end end function
createTabEvent(a)local b={}b["Button_plus"]=function()a:buyTimes()end b["Button_battle"]=function()a:battle()end b[
"Button_battle2"]=function()a:battle()end b["Button_sweep"]=function()if a.proxy:getPurgatoryAttackTimes()+a.proxy:
getPurgatoryCanBuyTimes()>0 then g.moduleManager.open(g.panelNameConst.dotaPurgatorySweepChooseNumPanel,a.dotaPurgatoryData)
else g.alertSuspend:showAlert(lang("translate_1189"))end end return b end _B(_M,"createTabSound",5103)function _init(a)a.
_listViewHeroAdapter=ListViewWithBaseCellAdapter:new()a._listViewHeroAdapter:regUI(a.listview,a.DotaPurgatoryHeroCell,150,0,0
,135,0)a._listViewHeroAdapter:regScorllViewEventCb(a.heroCellArrow,a)a._listViewRewardAdapter=ListViewWithBaseCellAdapter:
new()a._listViewRewardAdapter:regUI(a.listview_reward,a.DotaPurgatoryRewardCell,70,0,0,70,0)end function _update(a)a:
setAttackTimes()a._listViewHeroAdapter:resetData(a.proxy:getDotaPurgatoryData())a:selectedCurrent()if a.proxy and a.proxy._purgAutoNext then g.timerManager:addTimer(0.5,nil,function()if a.proxy and a.proxy._purgAutoNext and a.panel and not tolua.isnull(a.panel)and a.dotaPurgatoryData and a.dotaPurgatoryData.isOpen and not a.dotaPurgatoryData.isPass then a:battle()elseif a.proxy and a.proxy._purgAutoNext then a.proxy._purgAutoNext=false a:_updatePurgAutoNextBtn()end end,1)end end _B(_M,
"fixedTimeRefreshView",177)function selectedCurrent(a)local b=a.proxy:getPurgatoryCurrent()local c=a.proxy:
getPurgatoryCurrentData()if c==-1 then a._listViewHeroAdapter:selectedIndex(b-1)else if c.isOpen then a._listViewHeroAdapter:
selectedIndex(b)else local d=b-1 if d==0 then d=1 end a._listViewHeroAdapter:selectedIndex(d)end end end function onSelected(
a,b)local c=b.data a:battleButtonStatus(c)if a.dotaPurgatoryData then if a.dotaPurgatoryData.dbItem.id==c.dbItem.id then
return end end a.dotaPurgatoryData=c a:setHeroBg(c.dbItem.hero_id)a.lb_name:setText(c.name)a._listViewRewardAdapter:
resetData(c.dbItem.reward)a.lb_condition:setText(c.condition_str)a:removeHeroSound()a:playHeroSound(c.dbItem.hero_id)end _B(
_M,"getDefaultSound",5428,"playHeroSound",3407,"removeHeroSound",2585)function setHeroBg(a,b)if a.heroArmature==nil then
local c=g.databaseManager.heroReader:getRowById(b)if a.dotaPurgatoryData.dbItem.spine_offset_id then a.heroArmature=g.
spineSpriteManager:getLihuiOffsetSprite(a.dotaPurgatoryData.dbItem.spine_offset_id)a.panel_locatin:addChild(a.heroArmature)
else local d={type=g.modelConst.MT_NPC,motion_id=c.motion_id,npcData={},is_scale=c.is_scale}a.heroArmature=g.
actionDisplayManager:getActionSprite(d)a.panel_locatin:addNode(a.heroArmature)a.heroArmature:setScale(1.5)end else a.
heroArmature:dispose()a.heroArmature:removeFromParentAndCleanup(true)a.heroArmature=nil a:setHeroBg(b)end end function
setAttackTimes(a)a.lb_times:setText(a.proxy:getPurgatoryAttackTimes())end function battleButtonStatus(a,b)if not g.mainData.
dotaData:isLevelReachById(b.dbItem.id)then a.pn_sweep:setVisible(false)a.bt_battle:setVisible(true)a.bt_battle:
setTouchEnabled(false)g.util:shader(a.bt_battle,1,false)return end if b.isOpen then if b.isPass then a.pn_sweep:setVisible(
true)a.bt_battle:setVisible(false)else a.pn_sweep:setVisible(false)a.bt_battle:setVisible(true)a.bt_battle:setTouchEnabled(
true)g.util:shader(a.bt_battle,0,false)end else a.pn_sweep:setVisible(false)a.bt_battle:setVisible(true)a.bt_battle:
setTouchEnabled(false)g.util:shader(a.bt_battle,1,false)end end _B(_M,"heroCellArrow",5556)function battle(a)if a.proxy:
getPurgatoryAttackTimes()>0 then a:removeHeroSound()a.proxy:purgatoryAttack(a.dotaPurgatoryData.dbItem.id)else g.alertSuspend
:showAlert(lang("dota_strongh_cell_no_attack_times"))end end function buyTimes(a)local b=a.proxy:getPurgatoryCanBuyTimes()if
b>0 then g.moduleManager.open(g.panelNameConst.dotaPurgatoryQuickBuyPanel,b)else if g.mainData.userdata.vip==g.
databaseManager.vipReader:getMaxVipLevel()then g.alertSuspend:showAlert(lang("dota_tip_4"))return end local c=function()g.
moduleManager.open(g.panelNameConst.vipPanel)end local d={cancelCb=nil,sureCb=c,tip1=lang("dota_buy_attack_tip4"),tip2=string
.format(lang("dota_buy_vip")),cancelBtnText=lang("dota_buy_vip_think"),sureBtnText=lang("dota_buy_vip_recharge")}g.
moduleManager.open(g.panelNameConst.vipNotEnoughPanel,d)end end _B(_M,"backPanel",1006)function dispose(a)if a.proxy then a.proxy._purgAutoNext=false end super.dispose(a)a:
removeNoter()a:removeHeroSound()a.dotaPurgatoryData=nil a.panel=nil a._listViewHeroAdapter:dispose()a._listViewRewardAdapter:
dispose()a.proxy=nil if a.heroArmature then a.heroArmature:dispose()a.heroArmature:removeFromParentAndCleanup(true)a.
heroArmature=nil end sendNotification(g.noteConst.NOTE_DOTA_PURGATORY_RED_POINT)end function getName(a)return g.
panelNameConst.dotaPurgatoryPanel end end)_R("game/modules/dota/purgatory/DotaPurgatoryQuickBuyPanel",function(...)module(...
,_SU"BasePanel",_PS)PageNavigator=_RU"PageNavigatorUI"DotaProxy=_RM("dota.DotaProxy"):ins()_B(_M,"ctor",3263,"init",4330,
"initPanel",8159,"initPanelData",2467,"setBuyNum",6683)function createTabEvent(a)local b={}b["Button_buy"]=function()if a.
tmpData.cost>g.mainData.userdata.gold then local b={cancelCb=nil,sureCb=function()g.moduleManager.open(g.panelNameConst.
vipPanel)end,tip1=lang("world_team_23"),tip2=lang("translate_930"),cancelBtnText=lang("ui_560"),sureBtnText=lang("ui_1880")}g
.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,b)else DotaProxy:buyPurgatoryTimes(a.tmpData.addNum,a.tmpData.cost)end
end b["Button_cancel"]=function()a:close()end b["Button_add10"]=function()a:addTen()end b["Button_reduce10"]=function()a:
reduceTen()end return b end _B(_M,"createTabSound",5112,"addTen",3436,"reduceTen",3437,"getName",396,"clear",221)end)_A(
"game/modules/dota/purgatory/DotaPurgatoryRewardCell","game/modules/discover/elite/DiscoverEliteRewardCell")_R(
"game/modules/dota/purgatory/DotaPurgatorySweepChooseNumPanel",function(...)module(...,_SU"baseSweep.BaseSweepChooseNumPanel"
,_PS)PageNavigator=_RU"PageNavigatorUI"DotaProxy=_RM("dota.DotaProxy"):ins()_B(_M,"initData",4295,"addNoter",2,"removeNoter",
2,"getJsonName",29,"initExtendUI",5023,"initPanel",3185,"initPanelData",3486,"setChooseNum",6868,"createTabEvent",3089,
"createTabSound",1910,"checkHandler",2075)function confirmHandler(a)if a.tmpData.cost>g.mainData.userdata.gold then local b={
cancelCb=nil,sureCb=function()g.moduleManager.open(g.panelNameConst.vipPanel)end,tip1=lang("world_team_23"),tip2=lang(
"translate_930"),cancelBtnText=lang("ui_560"),sureBtnText=lang("ui_1880")}g.moduleManager.open(g.panelNameConst.
vipNotEnoughPanel,b)else local c=0 if a.allNum>a.restNum then c=a.allNum-a.restNum end if not a.isIgnoreGold and c>0 then
local d=function()DotaProxy:buyAndSweepPurgatory(a.initData,a.allNum,c,a.tmpData.cost)end local e={sureCb=d,tip1=string.
format(lang("translate_1193"),a.tmpData.cost),spendNum=a.tmpData.cost}g.moduleManager.open(g.panelNameConst.spendGoldPanel,e)
else DotaProxy:buyAndSweepPurgatory(a.initData,a.allNum,c,a.tmpData.cost)end end end _B(_M,"getName",397,"clear",3046)end)_A(
"game/modules/dota/purgatory/DotaPurgatorySweepItem","game/modules/discover/elite/DiscoverEliteSweepItem")_R(
"game/modules/dota/purgatory/DotaPurgatorySweepPanel",function(...)module(...,_SU"baseSweep.BaseSweepPanel",_PS)DotaProxy=
_RM("dota.DotaProxy"):ins()_B(_M,"initData",3028,"initConst",3937,"addNoter",1451,"removeNoter",856,"initExtendUI",2,
"getJsonName",28,"onSweepStateChg",7559,"clear",4054,"getName",398)end)_A(
"game/modules/dota/purgatory/fight/DotaPurgatoryCopyFightSceneTips",
"game/modules/discover/elite/fight/DiscoverCopyFightSceneTips")
