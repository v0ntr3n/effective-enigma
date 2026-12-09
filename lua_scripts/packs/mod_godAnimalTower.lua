local _P=require("packs.init")local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P
.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru _R("game/modules/godAnimalTower/GodAnimalTowerProxy",
function()return function(...)module(...,_SC"BaseProxy",_PS)CopyAccountDto=_RS"copy.CopyAccountDto"FightProxy=require
"game.battle.fight.FightProxy"GodAnimalTowerConst=_RC"GodAnimalTowerConst"CHECK_POINTS={[1]={4},[2]={5},[3]={6},[4]={5,7},[5]
={4,6,8},[6]={5,9},[7]={8,10},[8]={7,9,11},[9]={8,12},[10]={11},[11]={10,12},[12]={11}}GodAnimalNPCItem=_RM
"godAnimalTower.item.GodAnimalNPCItem"_B(_M,"ins",951)function ctor(a)super.ctor(a)a.canSweep=true if a._skipBattleScene==nil
then a._skipBattleScene=true end if a._autoClimbGodAnimal==nil then a._autoClimbGodAnimal=false end a._autoBusy=false a.
_autoBusySince=0 end function essentialData(a)return{g.mainData.userdata,g.mainData.godAnimalTowerData}end function
getLayerByChapter(a,b,c)local d=a:getLayerData(b)if d then c()else a:getLayerEnemy(b,c)end end function getLayerData(a,b)
return g.mainData.godAnimalTowerData.layer_map[b]end function checkNextLayer(a,b)if(b>g.mainData.godAnimalTowerData.
pass_layer+1)or g.mainData.godAnimalTowerData:getBoxGainByLayer(b-1)==false then return false else return true end end
function checkNPCPassByLayerAndPos(a,b,c)local d=a:getLayerData(b)return d[c].is_pass==1 end function checkGainBox(a,b)local
c=g.mainData.godAnimalTowerData.pass_layer if c>=b then return true else return false end end function getLayerEnemy(a,b,c)g.
network:sendMsg(a:onGetLayerEnemyMethodName(),function(d,e)a:onGetLayerEnemy(d,e,c,b)end,{b})end function onGetLayerEnemy(a,b
,c,d,e)if type(b)=="table"then local f={}for h,i in pairs(b)do local j=tonumber(h)f[j]=GodAnimalNPCItem:new()f[j]:createNPC(i
,j,e)if j<=3 then f[j]:setActivate(true)end end for k,l in pairs(f)do if l.is_pass==1 then for m,n in ipairs(CHECK_POINTS[k])
do f[n]:setActivate(true)end end end g.mainData.godAnimalTowerData.layer_map[e]=f if e>g.mainData.godAnimalTowerData.
cur_layer then g.mainData.godAnimalTowerData.cur_layer=e g.mainData.godAnimalTowerData.cur_pos=0 end if d then d()end end end
function onGetLayerEnemyMethodName(a)return g.netConst.CS_GODANIMAL_GETLAYERENEMY end function setNextPoint(a,b,c)local d=g.
mainData.godAnimalTowerData.layer_map[b]d[c].is_pass=1 d[c].cur_hp=0 for e,f in ipairs(CHECK_POINTS[c])do d[f]:setActivate(
true)end if c>=10 and g.mainData.godAnimalTowerData.pass_layer<b then g.mainData.godAnimalTowerData.pass_layer=b end end
function attack(a,b,c,d)g.network:sendMsg(g.netConst.CS_GODANIMAL_ATTACK,function(b,c)a:onAttack(b,c,d)end,{b,c})end function
onAttack(a,b,c,d)local e=c[1]local f=c[2]if type(b)=="table"and b.result~=nil then local h=(a._skipBattleScene~=false)if not
h then if g.mainData.godAnimalTowerData.is_skip==1 then FightProxy:ins():decodeFightReport(b.battleRecord)local i=g.mainData.
godAnimalTowerData.layer_map[e][f]local j=FightProxy:ins():getUserInfo()if b.result==1 then a:onAttackSuccess(i,j)elseif b.
result==0 then a:onAttackFail(j)end else g.battleManager:creatFight(g.fightConst.COPY_GOD_ANIMAL,{ret=b,data_info=g.mainData.
godAnimalTowerData.layer_map[e][f]})end end local k if b.result==0 then g.mainData.godAnimalTowerData.layer_map[e][f].cur_hp=
b.cur_hp elseif b.result==1 then local l=g.mainData.godAnimalTowerData.layer_map[e][f]local m=l.dbItem.drop_reward if g.
mainData.activityBackData:isBackOpen()then m=a:getAddBackReward(m)end g.rewardManager:addRewardsByFixTb(m,false)k=m a:
setNextPoint(e,f)end local n=g.mainData.godAnimalTowerData.layer_map[g.mainData.godAnimalTowerData.cur_layer]local o=n and n[
g.mainData.godAnimalTowerData.cur_pos]if o then if(not(g.mainData.godAnimalTowerData.cur_layer==e and g.mainData.
godAnimalTowerData.cur_pos==f))and o.is_pass==0 then o.cur_hp=o.max_hp end end g.mainData.godAnimalTowerData.cur_layer=e g.
mainData.godAnimalTowerData.cur_pos=f g.mainData.godAnimalTowerData.challenge_num=g.mainData.godAnimalTowerData.challenge_num
+1 a:_unlockAutoBusy()if d then d()end if h then g.timerManager:addTimer(.01,nil,function()if b.result==1 and k and#k>0 and g
.rewardListInfoManager then pcall(function()g.rewardListInfoManager:showInfo(k)end)elseif b.result==0 and not a.
_autoClimbGodAnimal then g.alertSuspend:showAlert
"Khiêu chiến chưa hạ gục mục tiêu, đã cập nhật lượng máu còn lại!"end sendNotification(g.noteConst.
NOTE_GOD_ANIMAL_TOWER_FIGHT_END,{layer=e})end,1)end else a:_unlockAutoBusy()end end function onAttackSuccess(a,b,c)local d=
CopyAccountDto:new()d.type=CopyAccountDto.TYPE_GOD_ANIMAL_TOWER d.drop={}d.copper=0 d.gold=0 d.godAnimalCoin=0 local function
e(a)local b={}local c=g.mainData.activityBackData:getBackPrivilegeById(g.activityBackConst.ACTIVITY_BACK_8)if c>0 then for d,
e in ipairs(a)do if e[1]==g.priceTypeConst.GODANIMAL_COIN then table.insert(b,{e[1],e[2],math.floor(e[3]*c)})else table.
insert(b,e)end end else b=a end return b end local f local h=b.dbItem.drop_reward if g.mainData.activityBackData:isBackOpen()
then h=e(h)end for i,j in ipairs(h)do if g.priceTypeConst.COPPER==j[1]or g.priceTypeConst.COPPER_LEVEL==j[1]then d.copper=g.
priceIconFactory:getIconNumByType(j[1],j[3])elseif g.priceTypeConst.GOLD==j[1]then d.gold=j[3]elseif g.priceTypeConst.
GODANIMAL_COIN==j[1]then d.godAnimalCoin=j[3]elseif g.priceTypeConst.ITEM==j[1]then f={j}end end d.drop=f d.myInfo={name=c[
"1"].uname,fc=c["1"].fight_force}d.friendInfo={name=c["2"].uname,fc=c["2"].fight_force}d.isHideShowData=true d.backCb=
function()g.moduleManager.close(g.panelNameConst.copySuccessPanel)sendNotification(g.noteConst.
NOTE_GOD_ANIMAL_TOWER_FIGHT_END)end g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=d})end function onAttackFail(
a,b)local c=b local d=CopyAccountDto:new()d.type=CopyAccountDto.TYPE_COPY d.isHideShowData=true d.isHideReplay=true d.
isHideLinkListMotion=true d.backCb=function()g.moduleManager.close(g.panelNameConst.copyFailPanel,{dto=d})sendNotification(g.
noteConst.NOTE_GOD_ANIMAL_TOWER_FIGHT_END)end g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=d})end function
getAddBackReward(a,b)local c={}local d=g.mainData.activityBackData:getBackPrivilegeById(g.activityBackConst.ACTIVITY_BACK_8)
if d>0 then for e,f in ipairs(b)do table.insert(c,{f[1],f[2],math.floor(f[3]*d)})end else c=b end return c end function
getOpenBoxGoldByLayerAndTimes(a,b,c)local d=g.databaseManager.godAnimalTowerChapterReader:getGoldNum(b)for e,f in ipairs(d)do
if c<f[1]then return f[2]end end end function getOpenBoxGoldByLayer(a,b)local c=g.databaseManager.godAnimalTowerChapterReader
:getGoldNum(b)local d=g.mainData.godAnimalTowerData.va_box[b]or 0 for e,f in ipairs(c)do if d<f[1]then return f[2]end end end
function getCanOpenTimesByLayer(a,b)local c=0 local d=g.mainData.godAnimalTowerData.va_box local e=g.databaseManager.
godAnimalTowerChapterReader:getOpenBoxTimes(b)local f=false if d[b]then c=d[b]end if c==0 then f=true end return e-c,f end
function openBox(a,b,c,d,e)g.network:sendMsg(g.netConst.CS_GODANIMAL_OPENBOX,function(b,f)a:onOpenBox(b,f,c,d,e)end,{b,d})end
function onOpenBox(a,b,c,d,e,f)local h=c[1]if b then local i=g.mainData.godAnimalTowerData.va_box if i[h]==nil then i[h]=e
else i[h]=i[h]+e end g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,g.util:parseDropsToTable(b))g.rewardManager:
addRewardsByFixTb(g.util:parseDropsToTable(b),false)if d then d(f)end end end function getCanResetTimes(a)local b=g.mainData.
godAnimalTowerData.reset_num local c=g.databaseManager.godAnimalTowerConfigReader:getResetTimes()return c-b end function
getResetGold(a)local b=g.databaseManager.godAnimalTowerConfigReader:getResetCost()local c=g.mainData.godAnimalTowerData.
reset_num for d,e in ipairs(b)do if c<e[1]then return e[2]end end end function reset(a,b)g.network:sendMsg(g.netConst.
CS_GODANIMAL_RESET,function(c,d)a:onReset(c,d,b)end,{})end function onReset(a,b,c,d)if b=="ok"then g.mainData.
godAnimalTowerData:reset()if d then d()end end end function getLeftBuyTimes(a)local b=g.databaseManager.vipReader:
getGodAnimalAttackTimes(g.mainData.userdata.vip)local c=a:getHaveBuyTimes()return b-c end function getHaveBuyTimes(a)return g
.mainData.godAnimalTowerData.challenge_buy_num end function isMaxAttackBuyTimes(a)local b=g.databaseManager.
godAnimalTowerConfigReader:getMaxAttackBuyTimes()local c=a:getHaveBuyTimes()return(b-c)==0 end function getCostBuyTimes(a,b)
local c=g.databaseManager.godAnimalTowerConfigReader:getAttackCost()for d,e in ipairs(c)do if b<=e[1]then return e[2]end end
end function sendBuyAttackTimes(a,b,c,d)if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,c,true)then return
end g.network:sendMsg(g.netConst.CS_GODANIMAL_BUYCHALLENGENUM,function(e,f)a:onSendBuyAttackTimes(e,f,b,c,d)end,{b})end
function onSendBuyAttackTimes(a,b,c,d,e,f)if b=="ok"then g.spendManager:spendByInfo(g.priceTypeConst.GOLD,e)g.mainData.
godAnimalTowerData:addBuyAttackTimes(d)if f then f()end end end function sendSetIsSkip(a,b,c)local d=g.databaseManager.
currentConfigReader:getRowById(1)local e=(d and d.godAnimalTower_skip_viplevel)or 5 if tonumber(g.mainData.userdata.vip or 0)
<e then g.mainData.godAnimalTowerData.is_skip=b if c then c()end return end g.network:sendMsg("animalCopy.setIsSkip",function
(d,e)a:onSetIsSkip(d,e,b,c)end,{b})end function onSetIsSkip(a,b,c,d,e)if b=="ok"then g.mainData.godAnimalTowerData.is_skip=d
if e then e()end end end function checkIsOver(a)local b=a:getCurrentLayer()local c=a:checkNextLayer(b+1)and b<g.
databaseManager.godAnimalTowerConfigReader:getMaxLayer()local d=a:getCanOpenTimesByLayer(b)return not(d>0 or c)end
ATTACK_TYPE_LINE={{1,4,7,10},{2,5,8,11},{3,6,9,12}}function getSweepNpcPosByType(a,b)for c,d in ipairs(ATTACK_TYPE_LINE[b]or{})do
if a:checkNPCPassByLayerAndPos(a:getCurrentLayer(),d)==false then return d end end end function getSweepState(a,b,c,d)local e
=a:getCurrentLayer()local f=a:getSweepNpcPosByType(b)if f then return GodAnimalTowerConst.STATE_1,f else if a:checkGainBox(e)
then if c<d then return GodAnimalTowerConst.STATE_2 else if a:checkNextLayer(e+1)and e<g.databaseManager.
godAnimalTowerConfigReader:getMaxLayer()then return GodAnimalTowerConst.STATE_3 else return GodAnimalTowerConst.STATE_4 end
end end end end function getQuickOpenTimesAndGold(a,b,c,d)local e=0 local f=0 local h=0 local i=g.mainData.userdata.gold for
j=c,d-1 do e=e+a:getOpenBoxGoldByLayerAndTimes(b,j)if e<=i then f=f+1 h=h+e else return f,h,false end end return d-c,e,true
end function sweep(a,b,c,d)local e=a:getCurrentLayer()local f=g.mainData.godAnimalTowerData.va_box[e]or 0 local h,i=a:
getSweepState(b,f,c)if h==GodAnimalTowerConst.STATE_1 then local j=i if a:getCanAttackTimes()>0 then local k=function(b,c)if
b==0 then a.canSweep=false g.alertSuspend:showAlert(lang"translate_1793")end d(GodAnimalTowerConst.STATE_1,b,c)end a:
quickAttack(e,j,k)else a.canSweep=false g.alertSuspend:showAlert(lang"translate_1651")d(GodAnimalTowerConst.STATE_4)end
elseif h==GodAnimalTowerConst.STATE_2 then local l,m,n=a:getQuickOpenTimesAndGold(e,f,c)if l>0 then local o=function(b)if not
n then a.canSweep=false g.alertSuspend:showAlert(lang"world_team_23")d(GodAnimalTowerConst.STATE_2,GodAnimalTowerConst.
BOX_STATE_2,b)else d(GodAnimalTowerConst.STATE_2,GodAnimalTowerConst.BOX_STATE_3,b)end end a:quickOpenBox(e,o,l,m)else a.
canSweep=false g.alertSuspend:showAlert(lang"world_team_23")d(GodAnimalTowerConst.STATE_2,GodAnimalTowerConst.BOX_STATE_1)end
elseif h==GodAnimalTowerConst.STATE_3 then local p=function()d(GodAnimalTowerConst.STATE_3)end a:getLayerEnemy(e+1,p)elseif h
==GodAnimalTowerConst.STATE_4 then a.canSweep=false g.alertSuspend:showAlert(lang"ui_525")d(GodAnimalTowerConst.STATE_4)end
end function quickAttack(a,b,c,d)g.network:sendMsg(g.netConst.CS_GODANIMAL_ATTACK,function(b,c)a:onQuickAttack(b,c,d)end,{b,c
},true)end function onQuickAttack(a,b,c,d)if type(b)~="table"then return end local e=c[1]local f=c[2]local h local i=g.
mainData.godAnimalTowerData.layer_map[e]local j=i and i[f]if j and b.result then if b.result==0 then j.cur_hp=b.cur_hp elseif
b.result==1 then h=j.dbItem.drop_reward if g.mainData.activityBackData:isBackOpen()then h=a:getAddBackReward(h)end g.
rewardManager:addRewardsByFixTb(h,false)a:setNextPoint(e,f)end local k=g.mainData.godAnimalTowerData.layer_map[g.mainData.
godAnimalTowerData.cur_layer][g.mainData.godAnimalTowerData.cur_pos]if k then if(not(g.mainData.godAnimalTowerData.cur_layer
==e and g.mainData.godAnimalTowerData.cur_pos==f))and k.is_pass==0 then k.cur_hp=k.max_hp end end g.mainData.
godAnimalTowerData.cur_layer=e g.mainData.godAnimalTowerData.cur_pos=f g.mainData.godAnimalTowerData.challenge_num=g.mainData
.godAnimalTowerData.challenge_num+1 if d then d(b.result,{j,h})end end end function quickOpenBox(a,b,c,d,e)g.network:sendMsg(
g.netConst.CS_GODANIMAL_OPENBOX,function(b,f)a:onQuickOpenBox(b,f,c,d,e)end,{b,d},true)end function onQuickOpenBox(a,b,c,d,e,
f)local h=c[1]if b then local i=g.mainData.godAnimalTowerData.va_box if i[h]==nil then i[h]=e else i[h]=i[h]+e end local j=g.
util:parseDropsToTable(b)g.rewardManager:addRewardsByFixTb(j,false)g.spendManager:spendByInfo(g.priceTypeConst.GOLD,f)if d
then d(j)end end end local function m()if not g or not g.timerManager or g.timerManager._fastRepeatingTimerShimmed then
return end g.timerManager._fastRepeatingTimerShimmed=true local a=g.timerManager.addTimer g.timerManager.addTimer=function(b,
c,d,e,f,g,h,i)if(f==nil or f==0)and d==nil and e~=nil then d=e if g==nil then g=h end end return a(b,c,d,e,f,g,h,i)end end
_B(_M,"_getNowSec",2424,"_lockAutoBusy",1386,"_unlockAutoBusy",777,"_checkAutoBusyWatchdog",4620)function setSkipBattleScene(
a,b)a._skipBattleScene=(b~=false)g.mainData.godAnimalTowerData.is_skip=a._skipBattleScene and 1 or 0 end _B(_M,
"getSkipBattleScene",1895)function setAutoClimb(a,b)m()a._autoClimbGodAnimal=(b==true)a:_unlockAutoBusy()if a.
_autoClimbTimerId then g.timerManager:removeTimer(a._autoClimbTimerId)a._autoClimbTimerId=nil end if a._autoClimbGodAnimal
then a:setSkipBattleScene(true)a._autoClimbTimerId=g.timerManager:addTimer(.12,nil,a._onAutoClimbTick,0,nil,a)a:
_onAutoClimbTick()end end function getAutoClimb(a)return a._autoClimbGodAnimal==true end function _onAutoClimbTick(a)if not a
._autoClimbGodAnimal then if a._autoClimbTimerId then g.timerManager:removeTimer(a._autoClimbTimerId)a._autoClimbTimerId=nil
end a:_unlockAutoBusy()return end a:_checkAutoBusyWatchdog()if a._autoBusy then return end pcall(function()a:stepAutoClimb()
end)end function _isNpcActive(a,b)if not b then return false end if b.activate~=nil then return b.activate==true end if type(
b.getActivate)=="function"then return b:getActivate()==true end return false end function _pickNextNpcPosOnLayer(a,b)local c=
a:getLayerData(b)if not c then return nil end local d=g.mainData.godAnimalTowerData.cur_pos or 0 if g.mainData.
godAnimalTowerData.cur_layer==b and d>0 then local e=c[d]if e and e.is_pass==0 and a:_isNpcActive(e)and e.cur_hp<e.max_hp
then return d end end local f local h=-1 local i for j=1,12 do local k=c[j]if k and k.is_pass==0 and a:_isNpcActive(k)then
local l=math.ceil(j/3)local m=tonumber((k.va_extra and k.va_extra.fight_force)or k.fight_force or 0)or 0 if l>h or(l==h and(i
==nil or m<i))then h=l i=m f=j end end end return f end function stepAutoClimb(a)if not a._autoClimbGodAnimal then return end
a:_checkAutoBusyWatchdog()if a._autoBusy then return end local b=a:getCurrentLayer()local c=a:getLayerData(b)if not c then a:
_lockAutoBusy()a:getLayerEnemy(b,function()a:_unlockAutoBusy()sendNotification(g.noteConst.NOTE_GOD_ANIMAL_TOWER_FIGHT_END,{
layer=b})end)return end if not a:checkGainBox(b)then if a:getCanAttackTimes()<=0 then a:setAutoClimb(false)g.alertSuspend:
showAlert(lang"translate_1651")sendNotification(g.noteConst.NOTE_GOD_ANIMAL_TOWER_FIGHT_END,{layer=b})return end local d=a:
_pickNextNpcPosOnLayer(b)if not d then a:setAutoClimb(false)sendNotification(g.noteConst.NOTE_GOD_ANIMAL_TOWER_FIGHT_END,{
layer=b})return end a._skipBattleScene=true a:_lockAutoBusy()a:attack(b,d)return end local e=g.mainData.godAnimalTowerData.
va_box[b]or 0 local f=a:getOpenBoxGoldByLayerAndTimes(b,e)or 0 local h=a:getCanOpenTimesByLayer(b)if e==0 and h>0 and f==0
then a:_lockAutoBusy()a:quickOpenBox(b,function(c)a:_unlockAutoBusy()if type(c)=="table"and#c>0 and g.rewardListInfoManager
then pcall(function()g.rewardListInfoManager:showInfo(c)end)end sendNotification(g.noteConst.NOTE_GOD_ANIMAL_TOWER_FIGHT_END,
{layer=b})end,1,0)return end local i=g.databaseManager.godAnimalTowerConfigReader:getMaxLayer()if b<i then if g.mainData.
godAnimalTowerData.va_box[b]==nil then g.mainData.godAnimalTowerData.va_box[b]=1 end if a:checkNextLayer(b+1)then a:
_lockAutoBusy()a:getLayerEnemy(b+1,function()g.mainData.godAnimalTowerData.cur_layer=b+1 g.mainData.godAnimalTowerData.
cur_pos=0 a:_unlockAutoBusy()sendNotification(g.noteConst.NOTE_GOD_ANIMAL_TOWER_FIGHT_END,{layer=b+1})sendNotification(g.
noteConst.NOTE_GOD_ANIMAL_TOWER_LAYER_SHOW)end)return end end a:setAutoClimb(false)g.alertSuspend:showAlert
"Đã hoàn thành Auto Leo Tháp Thần Thú!"sendNotification(g.noteConst.NOTE_GOD_ANIMAL_TOWER_FIGHT_END,{layer=b})end if
not _patchedRecheck5GatProxyV1 then _patchedRecheck5GatProxyV1=true local function b()local a=g and g.mainData and g.mainData
.godAnimalTowerData if type(a)=="table"then a.layer_map=a.layer_map or{}a.va_box=a.va_box or{}a.cur_layer=tonumber(a.
cur_layer)or 1 a.cur_pos=tonumber(a.cur_pos)or 0 a.pass_layer=tonumber(a.pass_layer)or 0 a.challenge_num=tonumber(a.
challenge_num)or 0 a.challenge_buy_num=tonumber(a.challenge_buy_num)or 0 end return a end function getCanAttackTimes(a)local
c=b()local d=tonumber(g and g.databaseManager and g.databaseManager.godAnimalTowerConfigReader and g.databaseManager.
godAnimalTowerConfigReader:getRoundTimes())or 0 return d+(tonumber(c and c.challenge_buy_num)or 0)-(tonumber(c and c.
challenge_num)or 0)end function getCurrentLayer(a)local c=b()return tonumber(c and c.cur_layer)or 1 end end end end,true)_R(
"game/modules/godAnimalTower/GodAnimalTowerScene",function()return function(...)module(...,_SU"BaseScene",_PS)
GodAnimalTowerProxy=_RM"godAnimalTower.GodAnimalTowerProxy"GodAnimalTowerLayer=_RM
"godAnimalTower.component.GodAnimalTowerLayer"ProgressBarWithUI=require"ui.progressBar.ProgressBarWithUI"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"BG_EFFECT="common/BG_shenshouTX"LIGHT_EFFECT=
"common/BG_shenshouTX_guang"BOX_EFFECT="common/BG_shenshouTX_baoxiang"ARROW_EFFECT="common/BG_shenshouTX_xian"LIZI_EFFECT=
"common/BG_shenshouTX_lizi"LAYER_EFFECT="common/chengbaofaguangTX"BAOXIANG_EFFECT="common/saodangbaoxiangjiangliTX"function
dispose(a)if a._sceneAutoClimbTimerId then g.timerManager:removeTimer(a._sceneAutoClimbTimerId)a._sceneAutoClimbTimerId=nil
end if a.proxy and a.proxy.setAutoClimb then a.proxy:setAutoClimb(false)end a:removeNoter()a:unloadEffect()a.proxy=nil a.
panel=nil if not tolua.isnull(a._bar_effect)then a._bar_effect:removeFromParentAndCleanup(true)a._bar_effect=nil end
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.CAMPAIGN_GODANIMAL})super.dispose(a)end function
ctor(a,b,c)super.ctor(a,b,c)a.proxy=GodAnimalTowerProxy:ins()a.proxy:checkDataAvialable(function(...)a:dataReady()end)end
function addNoter(a)if not hasNotification(g.noteConst.NOTE_GOD_ANIMAL_TOWER_FIGHT_END,a)then regNotification(g.noteConst.
NOTE_GOD_ANIMAL_TOWER_FIGHT_END,a._note_update,a)end regNotification(g.noteConst.NOTE_GOD_ANIMAL_TOWER_LAYER_SHOW,a.
_note_layer_show,a)regNotification(g.noteConst.NOTE_GOD_ANIMAL_TOWER_SCENE_MOVE,a._listview_move,a)if not hasNotification(g.
godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_RP,a)then regNotification(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_RP,
a.refreshExploreRp,a)end end function removeNoter(a)if hasNotification(g.noteConst.NOTE_GOD_ANIMAL_TOWER_FIGHT_END,a)then
removeNotification(g.noteConst.NOTE_GOD_ANIMAL_TOWER_FIGHT_END,a)end if hasNotification(g.noteConst.
NOTE_GOD_ANIMAL_TOWER_SCENE_MOVE,a)then removeNotification(g.noteConst.NOTE_GOD_ANIMAL_TOWER_SCENE_MOVE,a)end if
hasNotification(g.noteConst.NOTE_GOD_ANIMAL_TOWER_LAYER_SHOW,a)then removeNotification(g.noteConst.
NOTE_GOD_ANIMAL_TOWER_LAYER_SHOW,a)end if hasNotification(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_RP,a)then
removeNotification(g.godAnimalExploreConst.GODANIMAL_EXPLORE_ANIMAL_RP,a)end end function loadEffect(a)g.assetManager:
loadRes(BG_EFFECT)g.assetManager:loadRes(LIGHT_EFFECT)g.assetManager:loadRes(BOX_EFFECT)g.assetManager:loadRes(ARROW_EFFECT)g
.assetManager:loadRes(LIZI_EFFECT)g.assetManager:loadRes(LAYER_EFFECT)g.assetManager:loadRes(BAOXIANG_EFFECT)end function
unloadEffect(a)g.assetManager:removeRes(BG_EFFECT)g.assetManager:removeRes(LIGHT_EFFECT)g.assetManager:removeRes(BOX_EFFECT)g
.assetManager:removeRes(ARROW_EFFECT)g.assetManager:removeRes(LIZI_EFFECT)g.assetManager:removeRes(LAYER_EFFECT)g.
assetManager:removeRes(BAOXIANG_EFFECT)end function dataReady(a)a:addNoter()a:loadEffect()a:_initLayout()a:_initResUI()a:
_createStronghLayer()a:_update()a:btnExploreState()a:refreshExploreRp()a:sceneReady()end function _initResUI(a)a._resourcesUI
=ResourcesFreeCombineUI:new()a._resourcesUI:regInfo{g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.
GODANIMAL_COIN}a:addChild(a._resourcesUI)end function _initLayout(a)a.panel=g.baseJsonUI:new"UI_godAnimal_tower_scene"for b=1
,4 do a["img_layer"..b]=a.panel:getUIByName("Image_layerBg"..b)a["lb_layer"..b]=a.panel:getUIByName("Label_layer"..b)a[
"lb_layer"..b]:setText(string.format(lang"translate_1134",b))end a.lb_reset_times=a.panel:getUIByName"Label_resetTimes"a.
listview=a.panel:getUIByName"ListView_show"a.lb_remain=a.panel:getUIByName"Label_remain"a.lb_cost=a.panel:getUIByName
"Label_cost"a.lb_reset=a.panel:getUIByName"Label_reset"a.bt_reset=a.panel:getUIByName"Button_reset"a.panel_bottom=a.panel:
getUIByName"Panel_bottom"a.bar=ProgressBarWithUI:new(a.panel:getUIByName"ProgressBar_layer")a.explore_rp=a.panel:getUIByName
"Image_Redpoint"a.btn_explore=a.panel:getUIByName"Button_explore"a:addWidget(a.panel)g.util:adapterNodePosition(a.listview)
local c=g.config.designSize if g.layerManager.is_need_selfAdaptation_bg then local d=c.width*g.layerManager.
selfAdaptation_scaleX a.listview:setSize(CCSize(d,c.height))a.listview:setPositionX((c.width-d)/2)else a.listview:setSize(c)
end a:_effect_bar()a:updateLayerStatus()a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())
a:_initFastMenuBar()end function fixedTimeRefreshView(a)a:_update()end function updateLayerStatus(a)local b=g.mainData.
godAnimalTowerData.cur_layer-1 local c=g.databaseManager.godAnimalTowerConfigReader:getMaxLayer()local d=b/(c-1)if d>1 then a
.bar:setPercent(100)else a.bar:setPercent(d*100)end a._bar_effect:setPosition(ccp(a["img_layer"..(b+1)]:getPosition()))end
_B(_M,"_effect_bar",5032)function _createStronghLayer(a)a._stronghLayer=GodAnimalTowerLayer:new()a.listview:
pushBackCustomItem(a._stronghLayer)end function createTabEvent(a)local b={}b.Button_back=function()g.moduleManager.backScene(
)end b.Button_shuoming=function()g.moduleManager.open(g.panelNameConst.introductionPanel,27)end b.Button_reset=function()a:
reset()end b.Button_shop=function()g.shopManager:openShopById(g.shopConst.SHOP_TYPE_GOD_ANIMAL)end b.Button_explore=function(
)a:goExplore()end b.Button_embattle=function()g.moduleManager.open(g.panelNameConst.formationPanel)end b.Button_add=function(
)a:challenge_buy()end b.Button_sweep=function()a:sweep()end return b end function btnExploreState(a)if g.mainData.
godAnimalExploreData:godAnimalExploreIsOpen()then g.util:shader(a.btn_explore,0)else g.util:shader(a.btn_explore,1,true)end
end function goExplore(a)if not g.mainData.godAnimalExploreData:godAnimalExploreIsOpen()then local b=g.databaseManager.
openSwitchReader:getRowById(g.openSwitchConst.NODE_160).require_lv g.alertSuspend:showAlert(string.format(lang
"translate_2710",b))return end if g.moduleManager:checkHasOpenPanel(g.panelNameConst.godAnimalExploreMainPanel)then return
end g.moduleManager.open(g.panelNameConst.godAnimalExploreMainPanel)end _B(_M,"refreshExploreRp",1654)function
createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_reset=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_shuoming=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_embattle=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_shop=g.
soundConst.SOUND_SHOP b.Button_explore=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_add=g.soundConst.SOUND_UI_NORMAL_CLICK b.
Button_sweep=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function sweep(a)local b=g.databaseManager.currentConfigReader:
getGodAnimalTowerSweepLimit()local c,d=b[1],b[2]if true then if a.proxy:getCanAttackTimes()>0 then g.moduleManager.open(g.
panelNameConst.godAnimalSweepSelectPanel,{layer=a.proxy:getCurrentLayer()})else g.alertSuspend:showAlert(lang"translate_1788"
)end else g.alertSuspend:showAlert(string.format(lang"translate_256",c,d))end end function challenge_buy(a)local b=function()
g.alertSuspend:showAlert(lang"translate_1205")a.lb_remain:setText(string.format("%s",a.proxy:getCanAttackTimes()))end if a.
proxy:isMaxAttackBuyTimes()then g.alertSuspend:showAlert(lang"translate_1206")else if a.proxy:getLeftBuyTimes()>0 then g.
moduleManager.open(g.panelNameConst.godAnimalTowerAttackBuyPanelNew,{sureCb=b})else g.moduleManager.open(g.panelNameConst.
vipNotEnoughPanel,{tip1=lang"translate_1207",tip2=lang"shen_4"})end end end function reset(a)local b=a.proxy:getResetGold()if
a.proxy:getCanResetTimes()>0 then local c=function()a.proxy:reset(function()g.spendManager:spendByInfo(g.priceTypeConst.GOLD,
b)a:_update(1)a.listview:jumpToPercentHorizontal(0)end)end local d local e if b>0 then d=string.format(lang"translate_1135",b
)if a.proxy:getCanAttackTimes()>0 then e=lang"translate_1136"end else if a.proxy:getCanAttackTimes()>0 then d=lang
"translate_1137"e=nil else c()return end end local f={cancelCb=nil,sureCb=c,tip1=d,tip2=e,spendNum=b,title=lang"friend_20",
cancelBtnText=lang"friend_19",sureBtnText=lang"friend_18"}if g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,b,true)
then g.moduleManager.open(g.panelNameConst.spendGoldPanel,f)end else g.alertSuspend:showAlert(lang"translate_1138")end end
function backScene(a)a:_update()super.backScene(a)end function _note_update(a,b)if b.data and b.data.layer then a:_update(b.
data.layer)else a:_update()end end function _note_layer_show(a)a:updateLayerStatus()a.listview:jumpToPercentHorizontal(0)end
function _listview_move(a,b)local c=b.data.pos local d=g.config.visibleSize local e=a.listview:getInnerContainerSize()local f
=100 if c[1]<d.width/2 then f=0 else f=((c[1]-d.width/2)/(e.width-d.width))*100 end if f>100 then f=100 end a.listview:
jumpToPercentHorizontal(f)end function _update(a,b)a._stronghLayer:setStrongh(b)a._stronghLayer:changeBoxStatus()a:
updateLayerStatus()a:_refreshFastMenuBar()a.lb_reset_times:setText(string.format(lang"translate_1139",a.proxy:
getCanResetTimes()))a.lb_remain:setText(string.format("%s",a.proxy:getCanAttackTimes()))if a.proxy:getCanResetTimes()>0 then
local c=a.proxy:getResetGold()if c>0 then a.lb_reset:setVisible(true)a.lb_cost:setText(string.format("%s",c))a.bt_reset:
setTitleText""else a.lb_reset:setVisible(false)a.bt_reset:setTitleText(lang"dota_free_reset")end else a.lb_reset:setVisible(
false)a.bt_reset:setTitleText(lang"ui_2118")end end function getName(a)return g.sceneNameConst.godAnimalTowerScene end local
function f()if not g or not g.timerManager or g.timerManager._fastRepeatingTimerShimmed then return end g.timerManager.
_fastRepeatingTimerShimmed=true local a=g.timerManager.addTimer g.timerManager.addTimer=function(b,c,d,e,f,g,h,i)if(f==nil or
f==0)and d==nil and e~=nil then d=e if g==nil then g=h end end return a(b,c,d,e,f,g,h,i)end end _B(_M,"_onSceneAutoClimbTick"
,4863)function _initFastMenuBar(a)if not a.panel or not tolua.isnull(a._fastMenuNode)then return end f()if a.
_sceneAutoClimbTimerId then g.timerManager:removeTimer(a._sceneAutoClimbTimerId)a._sceneAutoClimbTimerId=nil end a.
_sceneAutoClimbTimerId=g.timerManager:addTimer(.12,nil,a._onSceneAutoClimbTick,0,nil,a)local b=Layout:create()b:setSize(
CCSize(440,44))b:setAnchorPoint(ccp(.5,.5))b:setPosition(ccp(568,544))b:setTouchEnabled(false)a.panel:addChild(b,999)a.
_fastMenuNode=b local function c(a,c)local d=Layout:create()d:setBackGroundColorType(1)d:setBackGroundColor(ccc3(25,35,50))d:
setBackGroundColorOpacity(210)d:setSize(CCSize(210,38))d:setAnchorPoint(ccp(0,0))d:setPosition(ccp(a,3))d:setTouchEnabled(
true)local e=Label:create()e:setFontSize(18)e:setPosition(ccp(105,19))g.util.addLabelStroke(e,ccc3(0,0,0))d:addChild(e)d:
addTouchEventListener(function(a,b)if b==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK
)c()end end)b:addChild(d)return d,e end a._btnAutoClimb,a._lblAutoClimb=c(0,function()local b=not a.proxy:getAutoClimb()if b
then a.proxy:setSkipBattleScene(true)end a.proxy:setAutoClimb(b)a:_refreshFastMenuBar()end)a._btnSkipBattle,a._lblSkipBattle=
c(220,function()local b=not a.proxy:getSkipBattleScene()a.proxy:setSkipBattleScene(b)if not b and a.proxy:getAutoClimb()then
a.proxy:setAutoClimb(false)end a:_refreshFastMenuBar()end)a:_refreshFastMenuBar()end _B(_M,"_refreshFastMenuBar",7476)if not
_patchedRecheck5GatSceneV1 then _patchedRecheck5GatSceneV1=true local b=dataReady function dataReady(a,...)if a._isDisposed
or tolua.isnull(a)or not a.proxy then return end return b(a,...)end local c=_update function _update(a,b)if a._isDisposed or
tolua.isnull(a)or not a._stronghLayer then return end return c(a,b)end local d=dispose function dispose(a,...)a._isDisposed=
true if a._resourcesUI and a._resourcesUI.dispose then pcall(a._resourcesUI.dispose,a._resourcesUI)a._resourcesUI=nil end
return d(a,...)end end end end,true)_R("game/modules/godAnimalTower/component/GodAnimalManPanel",function(...)module(...,_SU
"BasePanel",_PS)GodAnimalTowerProxy=_RM"godAnimalTower.GodAnimalTowerProxy"GodAnimalItemIcon=_RS"itemIcon.GodAnimalItemIcon"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"HeroIconInfo=_RS"heroIcon.HeroIconInfo"function ctor(a,b,c)super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.dataInfo
=c.info a:dataReady()a.proxy=GodAnimalTowerProxy:ins()a.proxy:checkDataAvialable(function(...)a:dataReady()end)end _B(_M,
"dataReady",129)function _initLayout(a)a.panel=g.baseJsonUI:new"UI_godAnimal_tower_man"a:addWidget(a.panel)a.lb_name=a.panel:
getUIByName"Label_name"a.lb_name:setText""a._nameTxt=a:createTipText(a.dataInfo.va_extra.uname,a.dataInfo.va_extra.quality,a.
dataInfo.va_extra.vip)a.lb_name:addChild(a._nameTxt)a.panel_fighting=a.panel:getUIByName"Panel_fighting"a.fc_text=g.
baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)a.fc_text:setText(tonumber(a.dataInfo.va_extra.fight_force))a.
panel_fighting:addChild(a.fc_text)a.img_godAnimal=a.panel:getUIByName"Image_godAnimal"a.lb_godAnimal=a.panel:getUIByName
"Label_godAnimal"a.lb_lv=a.panel:getUIByName"Label_lv"a.lb_lv:setText(a.dataInfo.va_extra.level)a.lb_sever=a.panel:
getUIByName"Label_sever"a.lb_sever:setText(a.dataInfo.server_name)local b=a.dataInfo.va_extra.formation local c={}for d,e in
ipairs(b)do if e.htid then local f=g.databaseManager.heroReader:getRowById(e.htid)if f.isProtagonist~=1 then table.insert(c,e
)end end end for h=1,5 do local i=a.panel:getUIByName("Image_hero"..h)local j=a.panel:getUIByName("Label_heroName"..h)if c[h]
then local k=HeroIconInfo:new()k:init(c[h])local l=BaseHeroIcon:new()l:setHeroInfo(k,100)i:addChild(l)l:refreshPlayerTitle()
local m=c[h].evolve_level>1 and"+"..c[h].evolve_level or""j:setText(l.record.name..m)j:setColor(ccc3(g.qualityColourConst.
getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(g.priceTypeConst.HERO,c[h].htid))))else i:setVisible(false
)j:setVisible(false)end end a.lb_reward1=a.panel:getUIByName"Label_reward1"a.lb_reward2=a.panel:getUIByName"Label_reward2"a.
img_reward1=a.panel:getUIByName"Image_rewardIcon1"a.img_reward2=a.panel:getUIByName"Image_rewardIcon2"for n,o in ipairs(a.
dataInfo.dbItem.drop_reward)do a["lb_reward"..n]:setVisible(true)a["img_reward"..n]:setVisible(true)a["lb_reward"..n]:
setText(g.priceIconFactory:getIconNumByType(o[1],o[3]))if o[1]==g.priceTypeConst.ITEM then local p=g.priceIconFactory:
createIconByTable(o,g.priceTypeConst.TYPE_6)a["img_reward"..n]:setVisible(false)a["img_reward"..n]:getParent():addChild(p)p:
setAnchorPoint(.5,.5)p:setPosition(ccp(a["img_reward"..n]:getPositionX(),a["img_reward"..n]:getPositionY()))else a[
"img_reward"..n]:loadTexture(g.priceIconFactory:getPriceIconPath(o[1]))end end local q=a.dataInfo.va_extra.god_animal if q
then a.img_godAnimal:setVisible(true)a:addGodAnimalIcon(q.tid,q.star_level,a.img_godAnimal)local r=g.itemFactory:getRecord(q.
tid)a.lb_godAnimal:setText(string.format("%s%s",r.name,(q.progress_level>0)and"+"..q.progress_level or""))a.lb_godAnimal:
setColor(ccc3(g.qualityColourConst.getColourByQualityId(r.quality)))else a.img_godAnimal:setVisible(false)end local s={}s.
type=g.modelConst.MT_NORMALEFFECT s.motion_id=a.dataInfo.motion_id s.path="hero/"local t=g.actionDisplayManager:
getActionSprite(s)t:playArmature(g.fightConst.STAND_)a.panel:addNode(t)t:setPosition(ccp(350,420))t:setScale(.9)a:
setOutSideClose(true)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:initCheckBox()end
function initCheckBox(a)a.checkBox_tiaoguo=a.panel:getUIByName"CheckBox_tiaoguo"local function b(b,c)if false then g.
alertSuspend:showAlert(string.format(lang"translate_1600",g.mainData.userdata.currentConfig.godAnimalTower_skip_viplevel))a:
updateCheckBox()return end AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)local d=a.checkBox_tiaoguo:
getSelectedState()local e if d==true then e=1 else e=0 end a.proxy:sendSetIsSkip(e,function()a:updateCheckBox()end)end a.
checkBox_tiaoguo:addEventListenerCheckBox(b)a:updateCheckBox()end function updateCheckBox(a)a.checkBox_tiaoguo:
setSelectedState(g.mainData.godAnimalTowerData.is_skip==1)end _B(_M,"addGodAnimalIcon",6354,"createTipText",7323)function
createTabEvent(a)local b={}b.Button_challenge=function()a:battle()end return b end function createTabSound(a)local b={}b.
Button_challenge=g.soundConst.SOUND_DAILY_COPY_FIGHT_BTN return b end function battle(a)if a.dataInfo.activate==true then if
a.proxy:getCanAttackTimes()>0 then local b=function()a.proxy:attack(a.dataInfo.layer,a.dataInfo.pos,function()a:close()end)
end local c=g.mainData.godAnimalTowerData.cur_layer local d=g.mainData.godAnimalTowerData.cur_pos if c==a.dataInfo.layer and
d==a.dataInfo.pos then b()else local e=a.proxy:getLayerData(c)[d]if not e then b()else if e.is_pass==1 then b()else if e.
cur_hp==e.max_hp then b()else local f={cancelCb=nil,sureCb=b,tip1=lang"translate_1126",tip2=nil,spendNum=0,title=lang
"friend_20",cancelBtnText=lang"friend_19",sureBtnText=lang"friend_18"}g.moduleManager.open(g.panelNameConst.spendGoldPanel,f)
end end end end else g.alertSuspend:showAlert(lang"translate_1127")end end end function dispose(a)if not(tolua.isnull(a.
godAnimalItemIcon))then a.godAnimalItemIcon:removeFromParentAndCleanup(true)a.godAnimalItemIcon=nil end a.proxy=nil super.
dispose(a)end function getName(a)return g.panelNameConst.godAnimalManPanel end end)_R(
"game/modules/godAnimalTower/component/GodAnimalNPC",function(...)module(...,_SU"BaseUI",_PS)ProgressBarWithUI=_RU
"progressBar.ProgressBarWithUI"GodAnimalTowerProxy=_RM"godAnimalTower.GodAnimalTowerProxy"GRAY_URL={
"jsonUI/uiSource/godAnimalTower/gray.png","jsonUI/uiSource/godAnimalTower/gray_nv.png"}_B(_M,"createInstance",239)function
ctor(a,b,...)super.ctor(a,b)a.proxy=GodAnimalTowerProxy:ins()a:_initLayout()end function _initLayout(a)a.panel=g.baseJsonUI:
new("UI_godAnimal_tower_npc")a.lb_name=a.panel:getUIByName("Label_name")a.panel_player=a.panel:getUIByName("Panel_player")a.
img_dizuo=a.panel:getUIByName("Image_dizuo")a.img_defeated=a.panel:getUIByName("Image_defeated")a.img_progressBg=a.panel:
getUIByName("Image_progressBg")a.img_gray=a.panel:getUIByName("Image_gray")a.img_fighting=a.panel:getUIByName(
"Image_fighting")a.lb_fighting=a.panel:getUIByName("Label_fighting")a:addChild(a.panel)a.bar=ProgressBarWithUI:new(a.panel:
getUIByName("ProgressBar_HP"))g.util.addLabelStroke(a.lb_name,ccc3(0x26,0x17,0x17))g.util.addLabelStroke(a.lb_fighting,ccc3(
0x26,0x17,0x17))a.img_gray:setScaleX(-1)a:setSize(a.panel:getSize())a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())a.lb_name:setText("")a:setVisible(false)end function setBarStatus(a,b)local c=b.
cur_hp/b.max_hp if c>=1 or c==0 then a.bar:setPercent(100)a.img_progressBg:setVisible(false)else a.bar:setPercent(c*100)a.
img_progressBg:setVisible(true)end end function setNpcStatus(a,b)if b.is_pass==1 then a.img_defeated:setVisible(true)a.
heroSprite:setVisible(false)a.img_dizuo:setVisible(false)a.img_gray:setVisible(false)a.lb_name:setVisible(false)a.
img_fighting:setVisible(false)a.lb_fighting:setVisible(false)else a.img_defeated:setVisible(false)a.img_dizuo:setVisible(true
)if b.activate==false then a.heroSprite:setVisible(false)a.img_gray:setVisible(true)a.lb_name:setVisible(false)a.img_fighting
:setVisible(false)a.lb_fighting:setVisible(false)a.img_gray:loadTexture(GRAY_URL[a._data.record.sex])else a.heroSprite:
setVisible(true)a.img_gray:setVisible(false)a.lb_name:setVisible(true)a.img_fighting:setVisible(true)a.lb_fighting:
setVisible(true)end end end function createTabEvent(a)local b={}b["Panel_player"]=function()a:selected()end return b end
function createTabSound(a)local b={}b["Panel_player"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function setCellInfo(a,
b)a._data=b a.lb_name:setText(b.va_extra.uname)a.lb_fighting:setText(b.va_extra.fight_force)local pos=(b.dbItem and b.dbItem[
"position"])or{0,0}a:setPosition(ccp(pos[1]or 0,pos[2]or 0))a:setVisible(((pos[1]or 0)~=0 or(pos[2]or 0)~=0))a:create_npc(b.
motion_id,a.img_dizuo)a:setNpcStatus(b)local c=g.mainData.godAnimalTowerData.cur_layer local d=g.mainData.godAnimalTowerData.
cur_pos if b.layer==c and b.pos==d then a:setBarStatus(b)else a.img_progressBg:setVisible(false)end end function create_npc(a
,b,c)if a._motion_id and a._motion_id==b then return else a._motion_id=b end a:clear_npc()local d={}d.type=g.modelConst.
MT_NORMALEFFECT d.motion_id=b d.path="hero/"a.heroSprite=g.actionDisplayManager:getActionSprite(d)a.heroSprite:playArmature(g
.fightConst.STAND_)a.heroSprite:setPosition(ccp(c:getPosition()))a.panel_player:addNode(a.heroSprite)a.heroSprite:setScaleX(-
0.45)a.heroSprite:setScaleY(0.45)end _B(_M,"clear_npc",3924)function selected(a)if a.proxy:getCanAttackTimes()<=0 then if a.
proxy:getLeftBuyTimes()>0 then g.alertSuspend:showAlert(lang("translate_1204"))else g.alertSuspend:showAlert(lang(
"translate_1127"))end return end if not a._data then return end if a._data.activate==false then g.alertSuspend:showAlert(
lang("translate_1128"))else if a._data.is_pass==0 then sendNotification(g.noteConst.NOTE_GOD_ANIMAL_TOWER_SCENE_MOVE,{pos=a.
_data.dbItem["position"]})g.moduleManager.open(g.panelNameConst.godAnimalManPanel,{info=a._data})elseif a._data.is_pass==1
then g.alertSuspend:showAlert(lang("ui_1032"))end end end _B(_M,"dispose",1669)end)_R(
"game/modules/godAnimalTower/component/GodAnimalTowerAttackBuyPanel",function(...)module(...,_SU"BasePanel",_PS)
GodAnimalTowerProxy=_RM"godAnimalTower.GodAnimalTowerProxy"_B(_M,"ctor",5825,"initLayout",7717,"updateBuyNum",7737,
"onButtonConfirm",5502,"onButtonChangeNum",1250,"onButtonCancel",143,"createEventTable",6019,"createTabSound",3834)function
getName(a)return g.panelNameConst.godAnimalTowerAttackBuyPanel end end)_R(
"game/modules/godAnimalTower/component/GodAnimalTowerAttackBuyPanelNew",function(...)module(...,_SU"BasePanel",_PS)
GodAnimalTowerProxy=_RM"godAnimalTower.GodAnimalTowerProxy"_B(_M,"ctor",5825,"initLayout",7716,"updateBuyNum",7737,
"onButtonConfirm",5502,"onButtonChangeNum",1250,"onButtonCancel",143,"createEventTable",6925,"createTabSound",4875)function
getName(a)return g.panelNameConst.godAnimalTowerAttackBuyPanelNew end end)_R(
"game/modules/godAnimalTower/component/GodAnimalTowerLayer",function(...)module(...,_SU"BaseUI",_PS)UIEffectUtil=_RU
"UIEffectUtil"GodAnimalNPC=_RM"godAnimalTower.component.GodAnimalNPC"GodAnimalTowerProxy=_RM
"godAnimalTower.GodAnimalTowerProxy"V_ARROW={{{1,2},{2,3}},{{4,5},{5,6}},{{7,8},{8,9}},{{10,11},{11,12}}}H_ARROW={{{1,4},{4,7
},{7,10}},{{2,5},{5,8},{8,11}},{{3,6},{6,9},{9,12}}}CHECK_POINTS={[1]={2,4},[2]={1,3,5},[3]={2,6},[4]={5,7},[5]={4,6,8},[6]={
5,9},[7]={8,10},[8]={7,9,11},[9]={8,12},[10]={11},[11]={10,12},[12]={11}}_B(_M,"createInstance",239)function ctor(a,b,...)
super.ctor(a,b)a.h_tb={}a.v_tb={}a.proxy=GodAnimalTowerProxy:ins()a._currentLayer=a.proxy:getCurrentLayer()a:_initLayout()end
function _initLayout(a)a.panel=g.baseJsonUI:new("UI_godAnimal_tower_layer")a.panel_box=a.panel:getUIByName("Panel_box")a.
panel_light=a.panel:getUIByName("Panel_light")a.panel_bg=a.panel:getUIByName("Panel_bg")a.panel_arrow=a.panel:getUIByName(
"Panel_arrow")a.img_box_arrow=a.panel:getUIByName("Image_arrow")a.panel_lizi=a.panel:getUIByName("Panel_lizi")a.bt_next=a.
panel:getUIByName("Button_next")a:addChild(a.panel)a:setSize(a.panel:getSize())a:createStrongh()a:_createBoxArmature()a:
_showEffects()a:changeBoxStatus()UIEffectUtil:playFloat(a.img_box_arrow,ccp(0,-10),ccp(0,10),1)UIEffectUtil:playFloat(a.
bt_next,ccp(-10,0),ccp(10,0),1)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end
function createTabEvent(a)local b={}b["Panel_touch"]=function()a:selected()end b["Button_next"]=function()a:nextLayer()end
return b end function nextLayer(a)local b=function()if a.proxy:checkNextLayer(a._currentLayer+1)then a._currentLayer=a.
_currentLayer+1 local b=function()a:changeBoxStatus()sendNotification(g.noteConst.NOTE_GOD_ANIMAL_TOWER_LAYER_SHOW)end a:
setStrongh(a._currentLayer,b)else g.alertSuspend:showAlert(lang("translate_1129"))end end local c={cancelCb=nil,sureCb=b,tip1
=string.format(lang("translate_1130")),tip2=nil,spendNum=0,title=lang("friend_20"),cancelBtnText=lang("friend_19"),
sureBtnText=lang("friend_18")}local d=a.proxy:getCanOpenTimesByLayer(a._currentLayer)if d<=0 then b()else g.moduleManager.
open(g.panelNameConst.spendGoldPanel,c)end end function createTabSound(a)local b={}b["Panel_touch"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_next"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function _createBoxArmature(a)a.
box_armature=CCArmature:create("BG_shenshouTX_baoxiang")a.panel_box:addNode(a.box_armature)a.box_armature:getAnimation():
play("BG_shenshouTX_baoxiang")end function changeBoxStatus(a)if a.proxy:checkNextLayer(a._currentLayer+1)and a._currentLayer<
g.databaseManager.godAnimalTowerConfigReader:getMaxLayer()then a.bt_next:setVisible(true)else a.bt_next:setVisible(false)end
local b,c=a.proxy:getCanOpenTimesByLayer(a._currentLayer)if a.proxy:checkGainBox(a._currentLayer)then if b>0 then a.
box_armature:getAnimation():play("BG_shenshouTX_baoxiang_faguang")a._box_effect:setVisible(true)a.img_box_arrow:setVisible(
true)else a.box_armature:getAnimation():play("BG_shenshouTX_baoxiang_dakai")a._box_effect:setVisible(false)a.img_box_arrow:
setVisible(false)end else a._box_effect:setVisible(false)a.box_armature:getAnimation():play("BG_shenshouTX_baoxiang")a.
img_box_arrow:setVisible(false)end end function _showEffects(a)local b="BG_shenshouTX"g.uiEffectUtil:playArmature(b,b,ccp(0,0
),1,a.panel_bg)local c="BG_shenshouTX_lizi"g.uiEffectUtil:playArmature(c,c,ccp(0,0),1,a.panel_lizi)a:_effect_light()end
function _effect_light(a)if a._box_effect==nil then a._box_effect=CCArmature:create("BG_shenshouTX_guang")a._box_effect:
getAnimation():play("BG_shenshouTX_guang",-1,-1,1)a.panel_light:addNode(a._box_effect)end a._box_effect:setVisible(false)end
function selected(a)if a.proxy:checkGainBox(a._currentLayer)then local b=a.proxy:getCanOpenTimesByLayer(a._currentLayer)if b>
0 then local c=function(b)a:changeBoxStatus()g.spendManager:spendByInfo(g.priceTypeConst.GOLD,b)end local d=function(
)sendNotification(g.noteConst.NOTE_GOD_ANIMAL_TOWER_SCENE_MOVE,{pos={1704,640}})local b={cost_arr=g.databaseManager.
godAnimalTowerChapterReader:getGoldNum(a._currentLayer),sureCb=function(b,d)if g.spendManager:checkIsEnoughByInfo(g.
priceTypeConst.GOLD,d,true)then a.proxy:openBox(a._currentLayer,c,b,d)end end,use_buy_num=g.mainData.godAnimalTowerData.
va_box[a._currentLayer]or 0,totle_num=g.databaseManager.godAnimalTowerChapterReader:getOpenBoxTimes(a._currentLayer),title=
lang("translate_1405"),content=lang("translate_1406")}g.moduleManager.open(g.panelNameConst.quickOpenBoxBuyPanel,b)end d()
else g.alertSuspend:showAlert(lang("translate_1132"))end else g.alertSuspend:showAlert(lang("translate_1133"))end end
function createStrongh(a)a.stronghTb={}for b=1,12 do a["strong"..b]=GodAnimalNPC:new()a:addChild(a["strong"..b])table.insert(
a.stronghTb,a["strong"..b])end end function setStrongh(a,b,c)if b then a._currentLayer=b end local d=function()local b=a.
proxy:getLayerData(a._currentLayer)for d=1,12 do a["strong"..d]:setCellInfo(b[d])end if not a.isCreateArrows then a:
_createArrows()end a:_updateArrows()if c then c()end end a.proxy:getLayerByChapter(a._currentLayer,d)end _B(_M,
"_clearStrongh",4619)function _createArrows(a)for b,c in ipairs(H_ARROW)do for d,e in ipairs(c)do local f,g=e[1],e[2]a["H"..f
..g]=a:_createArrow()a["H"..f..g]:setPosition(a:getArrowPositionByIndexAndFlag(f,g,"h"))a.panel_arrow:addNode(a["H"..f..g])
table.insert(a.h_tb,a["H"..f..g])end end for h,i in ipairs(V_ARROW)do for j,k in ipairs(i)do local l,m=k[1],k[2]a["V"..l..m]=
a:_createArrow()a["V"..l..m]:setPosition(a:getArrowPositionByIndexAndFlag(l,m,"v"))a["V"..l..m]:setRotation(90)a.panel_arrow:
addNode(a["V"..l..m])table.insert(a.h_tb,a["V"..l..m])end end a.isCreateArrows=true end function _hideArrows(a)for b,c in
ipairs(a.h_tb)do c:setVisible(false)end for d,e in ipairs(a.v_tb)do e:setVisible(false)end end function _updateArrows(a)a:
_hideArrows()local b=a.proxy:getLayerData(a._currentLayer)for c,d in pairs(b)do if d.is_pass==1 then for e,f in ipairs(
CHECK_POINTS[d.pos])do local g=b[f]local h=""local i=""if d.pos<g.pos then h=d.pos..g.pos else h=g.pos..d.pos end if math.
abs(d.pos-g.pos)>1 then i="H"else i="V"end a[i..h]:setVisible(true)a[i..h]:setPosition(a:getArrowPositionByIndexAndFlag(d.pos
,g.pos,"h"))a[i..h]:setRotation(a:getDegreeByPos(d.pos,g.pos,i))end end end end function _clearArrows(a)for b,c in ipairs(a.
h_tb)do if not tolua.isnull(c)then c:removeFromParentAndCleanup(true)c=nil end end for d,e in ipairs(a.v_tb)do if not tolua.
isnull(e)then e:removeFromParentAndCleanup(true)e=nil end end a.h_tb=nil a.v_tb=nil a.isCreateArrows=nil end function
_createArrow(a)local b=CCArmature:create("BG_shenshouTX_xian")local c=b:getAnimation()c:play("BG_shenshouTX_xian",-1,-1,1)b:
setAnchorPoint(ccp(0.5,0.5))return b end function getArrowPositionByIndexAndFlag(a,b,c,d)local e,f=0 local g=a.proxy:
getLayerData(a._currentLayer)local h=g[b].dbItem["position"][1]+60 local i=g[b].dbItem["position"][2]+35 local j=g[c].dbItem[
"position"][1]+60 local k=g[c].dbItem["position"][2]+35 e=(h+j)/2 f=(i+k)/2 return ccp(e,f)end function getDegreeByPos(a,b,c,
d)local e=a.proxy:getLayerData(a._currentLayer)local f=e[b].dbItem["position"]local g=e[c].dbItem["position"]local h=g[1]-f[1
]local i=g[2]-f[2]local j=math.atan2(i,h)/math.pi*180 print("degree ====  ",j)if d=="H"then if i>0 then return-j else return
math.abs(j)end elseif d=="V"then if i>0 then if h>0 then return-j else return j+180 end else return math.abs(j)end end end
function dispose(a)if not tolua.isnull(a._box_effect)then a._box_effect:removeFromParentAndCleanup(true)a._box_effect=nil end
a._currentLayer=nil a:_clearStrongh()a:_clearArrows()super.dispose(a)end end)_R(
"game/modules/godAnimalTower/item/GodAnimalNPCItem",function()return function(...)module(...,seeall("lib.Class"),package.
seeall)function ctor(self,...)super.ctor(self,...)end function createNPC(self,data,pos,layer)self.pos=data["pos"]or pos self.
layer=data["layer"]or layer self.is_pass=data["is_pass"]self.max_hp=data["max_hp"]self.cur_hp=data["cur_hp"]self.va_extra=
data["va_extra"]self.id=g.databaseManager.godAnimalTowerLayerReader:getIdByLayerAndPos(self.layer,self.pos)self.dbItem=g.
databaseManager.godAnimalTowerLayerReader:getRowById(self.id)self.record=g.databaseManager.heroReader:getRowById(self.
va_extra.utid)if tonumber(self.va_extra.dress_id)and tonumber(self.va_extra.dress_id)>0 then local isProtagonist=(self.record
["isProtagonist"]==1)if(isProtagonist)then local record=g.databaseManager.fashionReader:getRowById(self.va_extra.dress_id)if
record and record["model"]then self.motion_id=record["model"][self.record.sex]end end end self.activate=false self.
server_name=string.format("s.%s",self.va_extra["server_id"]%10000)end function setActivate(self,bool)self.activate=bool end
end end,true)_R("game/modules/godAnimalTower/sweep/GodAnimalSweepItemCell1",function(...)module(...,_SU"BaseListViewCell",_PS
)function ctor(a)super.ctor(a)a._item=g.baseJsonUI:new"UI_godAnimal_tower_saodangItem1"a:addChild(a._item)a.lb_times=a._item:
getUIByName"Label_saoDangItemCiShu"a.lb_name=a._item:getUIByName"Label_enemy"a.img_fc=a._item:getUIByName"Image_bg4"a.
lb_level=a._item:getUIByName"Label_level"a.lb_server=a._item:getUIByName"Label_server"a.panel_res1=a._item:getUIByName
"Panel_hunjingshi"a.lb_res_name1=a._item:getUIByName"Label_hunjingshi"a.img_icon1=a._item:getUIByName"Image_exp"a.lb_res1=a.
_item:getUIByName"Label_saoDangItemExpValue"a.panel_res2=a._item:getUIByName"Panel_yinbi"a.lb_res_name2=a._item:getUIByName
"Label_yinbi"a.img_icon2=a._item:getUIByName"Image_saoDangItemGold"a.lb_res2=a._item:getUIByName"Label_saoDangItemGold"a.
img_lose=a._item:getUIByName"Image_result"a:setSize(a._item:getSize())a.lb_name:setText" "a.panel_res1:setVisible(false)a.
panel_res2:setVisible(false)a.img_lose:setVisible(false)a.fc_text=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)a.
img_fc:addChild(a.fc_text)a.fc_text:setPositionY(a.fc_text:getPositionY()-12)end _B(_M,"createTipText",7323)function setData(
a,b,c)if a._lastDataRef==b and a._lastIndex==c and b~=nil then return end a._lastDataRef=b a._lastIndex=c super.setData(a,b,c
)if a._addedDropIcons then for d,e in ipairs(a._addedDropIcons)do if not tolua.isnull(e)then e:removeFromParentAndCleanup(
true)end end end a._addedDropIcons={}a._sweep_data=b._data a.lb_times:setText(string.format(lang"shen_63",a._sweep_data.num))
local f=a._sweep_data.info[1]if a._nameTxt then a._nameTxt:removeFromParentAndCleanup(true)a._nameTxt=nil end a._nameTxt=a:
createTipText(f.va_extra.uname,f.va_extra.quality,f.va_extra.vip)a.lb_name:addChild(a._nameTxt)a.lb_level:setText(string.
format(lang"translate_1789",f.va_extra.level))a.lb_server:setText(string.format(lang"translate_1790",f.server_name))a.fc_text
:setText(tonumber(f.va_extra.fight_force))local h=a._sweep_data.result if h==1 then a.img_lose:setVisible(false)a.panel_res1:
setVisible(true)a.panel_res2:setVisible(true)local i=a._sweep_data.info[2]for j,k in ipairs(i)do if k[1]==g.priceTypeConst.
ITEM then local l=g.priceIconFactory:createIconByTable(k,g.priceTypeConst.TYPE_6)a["img_icon"..j]:setVisible(false)a[
"img_icon"..j]:getParent():addChild(l)table.insert(a._addedDropIcons,l)l:setAnchorPoint(.5,.5)l:setPosition(ccp(a["img_icon"
..j]:getPositionX(),a["img_icon"..j]:getPositionY()))else a["img_icon"..j]:loadTexture(g.priceIconFactory:getPriceIconPath(k[
1]))end a["lb_res"..j]:setText(string.format("+%i",k[3]))end elseif h==0 then a.img_lose:setVisible(true)a.panel_res1:
setVisible(false)a.panel_res2:setVisible(false)end end _B(_M,"showMotion",558)function dispose(a)if a._nameTxt then a.
_nameTxt:removeFromParentAndCleanup(true)a._nameTxt=nil end super.dispose(a)end _B(_M,"clearData",2337)end)_R(
"game/modules/godAnimalTower/sweep/GodAnimalSweepItemCell2",function(...)module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"GodAnimalSweepItemIcon=_RM
"godAnimalTower.sweep.GodAnimalSweepItemIcon"function ctor(a)super.ctor(a)a._item=g.baseJsonUI:new
"UI_godAnimal_tower_saodangItem2"a:addChild(a._item)a._listview=a._item:getUIByName"ListView_saoDangItemItem"a._lb_baoxiang=a
._item:getUIByName"Label_saoDangItemCiShu"a:setSize(a._item:getSize())a._lb_baoxiang:setText""a._armatureName=
"saodangbaoxiangjiangliTX"a._armature=CCArmature:create(a._armatureName)a._armature:setPositionY(a._armature:getPositionY()-
62)a._lb_baoxiang:addNode(a._armature)a:_initListView()end function _initListView(a)a._listViewAdapter=
ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._listview,GodAnimalSweepItemIcon,100,0,1,550,0)a._listviewPosX=a.
_listview:getPositionX()end function setListViewPos(a,b)if#b<5 then a._listview:setPositionX(a._listviewPosX+(a._listview:
getSize().width-105*#b-20*(#b-1))/2)else a._listview:setPositionX(a._listviewPosX)end end function setData(a,b,c)if a.
_lastDataRef==b and a._lastIndex==c and b~=nil then return end a._lastDataRef=b a._lastIndex=c super.setData(a,b,c)a.reward=b
._data.reward a:setListViewPos(a.reward)a._listViewAdapter:resetData(a.reward)if a._armature then a._armature:getAnimation():
setSpeedScale(100)a._armature:getAnimation():play"baoxiangjiangli"end end _B(_M,"showMotion",558,"dispose",2232,"clearData",
2337)end)_A("game/modules/godAnimalTower/sweep/GodAnimalSweepItemIcon","game/modules/dota/dotaSweep/DotaSweepItemCell")_R(
"game/modules/godAnimalTower/sweep/GodAnimalSweepSelectPanel",function(...)module(...,_SU"BasePanel",_PS)GodAnimalTowerProxy=
_RM"godAnimalTower.GodAnimalTowerProxy"PageNavigator=_RU"PageNavigatorUI"function ctor(a,b,c)super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.proxy=
GodAnimalTowerProxy:ins()a._layer=c.layer a._max=g.databaseManager.godAnimalTowerChapterReader:getOpenBoxTimes(a._layer)a:
_initLayout()end function _initLayout(a)a._panel=g.baseJsonUI:new("UI_godAnimal_tower_saodangselect")a:addWidget(a._panel)a.
img_select1=a._panel:getUIByName("Image_topline_on")a.img_select2=a._panel:getUIByName("Image_midline_on")a.img_select3=a.
_panel:getUIByName("Image_bottomline_on")a.lb_num=a._panel:getUIByName("Label_num")a._pageNavigator=PageNavigator:new()a.
_pageNavigator:regUI(a._panel:getUIByName("Button_reduce"),a._panel:getUIByName("Button_add"),nil,true,g.soundConst.
SOUND_BAG_OPEN_GRID_BTN)a._pageNavigator:regPageInfo(a._max,1)a._pageNavigator:setCurrentPage(1)local b=function(b)a.lb_num:
setText(b)end a._pageNavigator:addPageChangeCb(b)a.lb_num:setText("1")a:setOutSideClose(true)a:select(a.proxy.select_index or
1)a._panel:addEvent(a:createTabEvent())a._panel:addTouchBeginSoundMap(a:createTabSound())end function select(a,b)a.
_select_index=b a.proxy.select_index=a._select_index for c=1,3 do if c==b then a["img_select"..c]:setVisible(true)else a[
"img_select"..c]:setVisible(false)end end end function min(a)a._pageNavigator:setCurrentPage(1)a.lb_num:setText(1)end
function max(a)a._pageNavigator:setCurrentPage(a._max)a.lb_num:setText(a._max)end function confirm(a)local b=a._pageNavigator
:getCurrentPage()local c=function()g.moduleManager.open(g.panelNameConst.godAnimalTowerSweepPanel,{attack_type=a.
_select_index,open_times=b})a:close()end if a.proxy:checkIsOver()then if a.proxy:getSweepNpcPosByType(a._select_index)then c(
)else g.alertSuspend:showAlert(lang("translate_1791"))a:close()end return end if b<a._max then local d={cancelCb=nil,sureCb=c
,tip1=lang("ui_2756"),tip2="",spendNum=0,title=lang("friend_20"),cancelBtnText=lang("friend_19"),sureBtnText=lang("friend_18"
)}g.moduleManager.open(g.panelNameConst.spendGoldPanel,d)else c()end end function createTabEvent(a)local b={}b[
"Image_topline_bg"]=function()a:select(1)end b["Image_midline_bg"]=function()a:select(2)end b["Image_bottomline_bg"]=function
()a:select(3)end b["Button_min"]=function()a:min()end b["Button_max"]=function()a:max()end b["Button_confirm"]=function()a:
confirm()end b["Button_cancel"]=function()a:close()end return b end function createTabSound(a)local b={}b["Image_topline_bg"]
=g.soundConst.SOUND_UI_NORMAL_CLICK b["Image_midline_bg"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Image_bottomline_bg"]=g.
soundConst.SOUND_UI_NORMAL_CLICK b["Button_min"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_max"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_cancel"]=g.soundConst.
SOUND_UI_NORMAL_CLICK return b end function dispose(a)a._select_index=nil a.proxy=nil super.dispose(a)end function getName(a)
return g.panelNameConst.godAnimalSweepSelectPanel end end)_R("game/modules/godAnimalTower/sweep/GodAnimalTowerSweepPanel",
function()return function(...)module(...,_SU"BasePanel",_PS)GodAnimalTowerProxy=_RM"godAnimalTower.GodAnimalTowerProxy"
ListViewUnfixedHeightAdapter=require"ui.listViewAdapter.listViewUnfixedHeightAdapter.ListViewUnfixedHeightAdapter"DTO=_RS
"ListViewUnfixedHeightDto"GodAnimalTowerConst=_RC"GodAnimalTowerConst"function ctor(a,b,c)super.ctor(a,b,c) if type(c)~="table"or not c.attack_type then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.proxy=
GodAnimalTowerProxy:ins()a._sweep_num=0 a.attack_type=c.attack_type a.open_times=c.open_times a._needAddNum=a.proxy:
getCanAttackTimes()+1 a:_initLayout()end function _initLayout(a)a._panel=g.baseJsonUI:new"UI_godAnimal_tower_saodang"a:
addWidget(a._panel)a._panel:addEvent(a:_createTabEvent())a._panel:addTouchBeginSoundMap(a:createTabSound())a._completeBtn=a.
_panel:getUIByName"Button_confirm"a._completeBtn:enableTitleStroke(ccc3(0,0,0),1,true)a._completeBtn:setVisible(false)a:
_initListView()a:setBlackBg()a:_startSweepingLblAction()a.canClick=true a:setOutSideClose(true,true)a:sweepTower()end
function _startSweepingLblAction(a)a._completeBtn:stopAllActions()a._completeBtn:setOpacity(255)a._completeBtn:setVisible(
true)a._completeBtn:setTitleText(lang"dota_sweep_panel_end_tip")a:setOutSideClose(true,true)end function _initListView(a)a.
_listViewUnfixedHeightAdapter=ListViewUnfixedHeightAdapter:new()a._listViewUnfixedHeightAdapter:regUI(a._panel:getUIByName
"ListView_main",nil,5,1)a._listViewUnfixedHeightAdapter:regCellCreater(a.cellCreater,a)a._dataLen=0 end _B(_M,
"checkCellMotion",948)function cellCreater(a,b,c)local d=c._data.type local e=a._listViewUnfixedHeightAdapter:
getCellByCellTypeFromPool(string.format("GodAnimalSweepItemCell%s",d))if e~=nil then a:checkCellMotion(b,e)return e end e=
require(string.format("game.modules.godAnimalTower.sweep.GodAnimalSweepItemCell%s",d)):new()e:setCellType(string.format(
"GodAnimalSweepItemCell%s",d))a:checkCellMotion(b,e)return e end function _addData(a,b)if not a._listViewUnfixedHeightAdapter
then return end a._dataLen=(a._dataLen or 0)+1 if a._dataLen>2 then a._listViewUnfixedHeightAdapter:addData(b,false)a.
_listViewUnfixedHeightAdapter:jumpToPercent(100)else a._listViewUnfixedHeightAdapter:addData(b)end end function
_recircleTimer(a)a:_clearTimer()if a._needAddNum>0 and a.proxy.canSweep then a:sweepTower()else a:_sweepEnd()end end function
_sweepEnd(a)AudioEngine.playEffectByID(481)g.alertSuspend:showAlert(lang"dota_sweep_panel_end_complete_tip")a._completeBtn:
stopAllActions()a._completeBtn:setOpacity(255)a._completeBtn:setVisible(true)a._completeBtn:setTitleText(lang
"dota_sweep_panel_end_complete_tip")a.canClick=true a:setOutSideClose(true,true)end function _createTabEvent(a)local b={}b.
Button_confirm=function(...)a:_click()end return b end _B(_M,"createTabSound",1820)function _click(a)if a.canClick then a:
close()end end function dispose(a)a.canClick=nil a:back_update()a:_clearTimer()if a._listViewUnfixedHeightAdapter then a.
_listViewUnfixedHeightAdapter:dispose()end a._listViewUnfixedHeightAdapter=nil a._panel=nil a.proxy.canSweep=true super.
dispose(a)end function back_update(a)sendNotification(g.noteConst.NOTE_GOD_ANIMAL_TOWER_FIGHT_END,{layer=a.proxy:
getCurrentLayer()})sendNotification(g.noteConst.NOTE_GOD_ANIMAL_TOWER_LAYER_SHOW)end function getName(a)return g.
panelNameConst.godAnimalTowerSweepPanel end if not _patchedRecheck5GatSweepV1 then _patchedRecheck5GatSweepV1=true local h=
ctor function ctor(a,b,c)c=type(c)=="table"and c or{}return h(a,b,c)end function _clearTimer(a)if a._timerId~=nil and a.
_timerId~=-1 then g.timerManager:removeTimer(a._timerId)a._timerId=-1 end if a._sweepWatchdogTimerId~=nil and a.
_sweepWatchdogTimerId~=-1 then g.timerManager:removeTimer(a._sweepWatchdogTimerId)a._sweepWatchdogTimerId=-1 end end function
sweepTower(a)a:_clearTimer()if a._isDisposed or tolua.isnull(a)then return end if(a._needAddNum or 0)<=0 or not(a.proxy and a
.proxy.canSweep)then a:_sweepEnd()return end local b=false if g and g.timerManager then a._sweepWatchdogTimerId=g.
timerManager:addTimer(3.0,nil,function()if b or a._isDisposed or tolua.isnull(a)then return end b=true a:_clearTimer()a:
_sweepEnd()end,1,nil,a)end local c=function(c,d,e)if b or a._isDisposed or tolua.isnull(a)then return end b=true a:
_clearTimer()if c==GodAnimalTowerConst.STATE_1 then a._sweep_num=(a._sweep_num or 0)+1 local f=DTO:new()f:setData{type=
GodAnimalTowerConst.STATE_1,result=d,info=e,num=a._sweep_num}f:setCellHeight(230)a:_addData(f)a._needAddNum=(a._needAddNum or
1)-1 a:_recircleTimer()elseif c==GodAnimalTowerConst.STATE_2 then if d==GodAnimalTowerConst.BOX_STATE_2 or d==
GodAnimalTowerConst.BOX_STATE_3 then local g=DTO:new()g:setData{type=GodAnimalTowerConst.STATE_2,reward=e}g:setCellHeight(184
)a:_addData(g)end a:_recircleTimer()elseif c==GodAnimalTowerConst.STATE_3 or c==GodAnimalTowerConst.STATE_4 then a:
_recircleTimer()else a:_sweepEnd()end end if a.proxy:sweep(a.attack_type,a.open_times,c)==false then b=true a:_clearTimer()a:
_sweepEnd()end end end end end,true)
