local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SC=_P.sc local _RM=_P.rm local _RC=_P.rc
_R("game/game_TM/modules_TM/armTrayGold/ArmTrayGoldProxy",function(...) module(...,_SC"BaseProxy",_PS)
ArmConst=_RC"ArmConst"
BagConsts=_RM"bag.BagConst.BagConsts"
_B(_M,"ins",951,"ctor",223)
function sendArmToTrayGold(a,b,c)
if(a:isArmCanToTrayGold(b,true)==false)then
return
end
if b.formationPos then
local d=require("game.game_TM.modules_TM.formation.FormationProxy"):ins()
local e=b.formationPos
d:getCurrentArms(e)
end
g.network:sendMsg("tmForge.toNirvanaGoldArm",function(d,e)
a:onToTrayGold(d,e,b,c)
end,{b.id})
return true
end
function sendAwakeToTrayGold(a,b,c)
if(a:isAwakeCanToTrayGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.toNirvanaGoldAwake",function(d,e)
a:onToTrayGold(d,e,b,c)
end,{b.id})
return true
end
function sendTreasureToTrayGold(a,b,c)
if(a:isTreasureCanToTrayGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.toNirvanaGoldTreasure",function(d,e)
a:onToTrayGold(d,e,b,c)
end,{b.id})
return true
end
function sendPetToTrayGold(a,b,c)
if(a:isPetCanToTrayGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.toNirvanaGoldPet",function(d,e)
a:onToTrayGold(d,e,b,c)
end,{b.id})
return true
end
_BT(_M,"isArmCanToTrayGold",8347,"isAwakeCanToTrayGold",8267,"isTreasureCanToTrayGold",8268,"isPetCanToTrayGold",8367)
_B(_M,"isArmCanEnterTrayGold",6562,"isAwakeCanEnterTrayGold",6563,"isTreasureCanEnterTrayGold",6564,"isPetCanEnterTrayGold",6565)
_BT(_M,"onToTrayGold",7740)
function armChangeRoute(a,b,c,d)
local e=b.dbItem.item_transfer_cost[1]
if not g.spendManager_TM:checkIsEnoughByInfo(e[1],e[2],true)then
return false
end
g.network:sendMsg("tmForge.changeNirvanaGoldArmRoute",function(e,f)
a:onArmChangeRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function awakeChangeRoute(a,b,c,d)
local e=b.dbItem.item_transfer_cost[1]
if not g.spendManager_TM:checkIsEnoughByInfo(e[1],e[2],true)then
return false
end
g.network:sendMsg("tmForge.changeNirvanaGoldAwakeRoute",function(e,f)
a:onAwakeChangeRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function treasureChangeRoute(a,b,c,d)
local e=b.dbItem.item_transfer_cost[1]
if not g.spendManager_TM:checkIsEnoughByInfo(e[1],e[2],true)then
return false
end
g.network:sendMsg("tmForge.changeNirvanaGoldTreasureRoute",function(e,f)
a:onTreasureChangeRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function petChangeRoute(a,b,c,d)
local e=b.dbItem.item_transfer_cost[1]
if not g.spendManager_TM:checkIsEnoughByInfo(e[1],e[2],true)then
return false
end
g.network:sendMsg("tmForge.changeNirvanaGoldPetRoute",function(e,f)
a:onPetChangeRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
_BT(_M,"onArmChangeRoute",6511,"onAwakeChangeRoute",6511,"onTreasureChangeRoute",6511,"onPetChangeRoute",6511)
function armChooseRoute(a,b,c,d)
g.network:sendMsg("tmForge.chooseNirvanaGoldArmRoute",function(e,f)
a:onArmChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function awakeChooseRoute(a,b,c,d)
g.network:sendMsg("tmForge.chooseNirvanaGoldAwakeRoute",function(e,f)
a:onAwakeChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function treasureChooseRoute(a,b,c,d)
g.network:sendMsg("tmForge.chooseNirvanaGoldTreasureRoute",function(e,f)
a:onTreasureChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function petChooseRoute(a,b,c,d)
g.network:sendMsg("tmForge.chooseNirvanaGoldPetRoute",function(e,f)
a:onPetChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
_BT(_M,"onArmChooseRoute",4832,"onTreasureChooseRoute",4832,"onAwakeChooseRoute",4832,"onPetChooseRoute",4832)
function armResetGift(a,b,c)
if(not b.trayGoldRoute or b.trayGoldRoute==0)then
return
end
local d=g.mainData_TM.userdata.currentConfig.trayGold_reset
if not g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then
return false
end
g.network:sendMsg("tmForge.resetNirvanaGoldArmGift",function(d,e)
a:onArmResetGift(b,c)
end,{b.id})
end
function awakeResetGift(a,b,c)
if(not b.trayGoldRoute or b.trayGoldRoute==0)then
return
end
local d=g.mainData_TM.userdata.currentConfig.trayGold_reset
if not g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then
return false
end
g.network:sendMsg("tmForge.resetNirvanaGoldAwakeGift",function(d,e)
a:onAwakeResetGift(b,c)
end,{b.id})
end
function treasureResetGift(a,b,c)
if(not b.trayGoldRoute or b.trayGoldRoute==0)then
return
end
local d=g.mainData_TM.userdata.currentConfig.trayGold_reset
if not g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then
return false
end
g.network:sendMsg("tmForge.resetNirvanaGoldTreasureGift",function(d,e)
a:onTreasureResetGift(b,c)
end,{b.id})
end
function petResetGift(a,b,c)
if(not b.trayGoldRoute or b.trayGoldRoute==0)then
return
end
local d=g.mainData_TM.userdata.currentConfig.trayGold_reset
if not g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then
return false
end
g.network:sendMsg("tmForge.resetNirvanaGoldPetGift",function(d,e)
a:onPetResetGift(b,c)
end,{b.id})
end
_BT(_M,"onArmResetGift",6631,"onAwakeResetGift",6631,"onTreasureResetGift",6631,"onPetResetGift",6631)
function armAddGift(a,b,c,d)
if(a:isArmCanAddGift(b,c)==false)then
return
end
g.network:sendMsg("tmForge.addNirvanaGoldArmGift",function(e,f)
a:onArmAddGift(b,c,d)
end,{b.id,c})
end
function awakeAddGift(a,b,c,d)
if(a:isAwakeCanAddGift(b,c)==false)then
return
end
g.network:sendMsg("tmForge.addNirvanaGoldAwakeGift",function(e,f)
a:onAwakeAddGift(b,c,d)
end,{b.id,c})
end
function treasureAddGift(a,b,c,d)
if(a:isTreasureCanAddGift(b,c)==false)then
return
end
g.network:sendMsg("tmForge.addNirvanaGoldTreasureGift",function(e,f)
a:onTreasureAddGift(b,c,d)
end,{b.id,c})
end
function petAddGift(a,b,c,d)
if(a:isPetCanAddGift(b,c)==false)then
return
end
g.network:sendMsg("tmForge.addNirvanaGoldPetGift",function(e,f)
a:onPetAddGift(b,c,d)
end,{b.id,c})
end
function onArmAddGift(a,b,c,d)
b.trayGoldGifts[c]=(b.trayGoldGifts[c]or 0)+1
local e=g.databaseManager.armTrayGoldGiftReader:getRowById(c)
b._trayGoldGiftPointUsed=b._trayGoldGiftPointUsed+e.cost[b.trayGoldGifts[c]]
b:updateTrayGoldGiftMap()
b:_calculateAttr()
b:_setCalculateFlag()
g.mainData_TM.heroFormationData:calculateArmAttrGiftAddAll()
sendNotification(g.noteConst_TM.TRAY_GOLD_GIFT_CHANGE)
if d then
d()
end
end
function onAwakeAddGift(a,b,c,d)
b.trayGoldGifts[c]=(b.trayGoldGifts[c]or 0)+1
local e=g.databaseManager.awakeTrayGoldGiftReader:getRowById(c)
b._trayGoldGiftPointUsed=b._trayGoldGiftPointUsed+e.cost[b.trayGoldGifts[c]]
b:updateTrayGoldGiftMap()
b:_calculateAttr()
b:_setCalculateFlag()
g.mainData_TM.heroFormationData:calculateArmAttrGiftAddAll()
sendNotification(g.noteConst_TM.TRAY_GOLD_GIFT_CHANGE)
if d then
d()
end
end
function onTreasureAddGift(a,b,c,d)
b.trayGoldGifts[c]=(b.trayGoldGifts[c]or 0)+1
local e=g.databaseManager.treasureTrayGoldGiftReader:getRowById(c)
b._trayGoldGiftPointUsed=b._trayGoldGiftPointUsed+e.cost[b.trayGoldGifts[c]]
b:updateTrayGoldGiftMap()
b:_calculateAttr()
b:_setCalculateFlag()
g.mainData_TM.heroFormationData:calculateArmAttrGiftAddAll()
sendNotification(g.noteConst_TM.TRAY_GOLD_GIFT_CHANGE)
if d then
d()
end
end
function onPetAddGift(a,b,c,d)
b.trayGoldGifts[c]=(b.trayGoldGifts[c]or 0)+1
local e=g.databaseManager.petTrayGoldGiftReader:getRowById(c)
b._trayGoldGiftPointUsed=b._trayGoldGiftPointUsed+e.cost[b.trayGoldGifts[c]]
b:updateTrayGoldGiftMap()
b:_calculateAttr()
b:_setCalculateFlag()
g.mainData_TM.heroFormationData:calculateArmAttrGiftAddAll()
sendNotification(g.noteConst_TM.TRAY_GOLD_GIFT_CHANGE)
if d then
d()
end
end
_B(_M,"isGiftRedPoint",8073) _BT(_M,"isArmCanAddGift",8042,"isAwakeCanAddGift",8044,"isTreasureCanAddGift",8048,"isPetCanAddGift",8046)
_BT(_M,"getFormationTrayGoldGiftNum",5666,"getFormationAwakeTrayGoldGiftNum",5673,"getFormationTreasureTrayGoldGiftNum",5677,"getFormationPetTrayGoldGiftNum",5675)
_B(_M,"getPositionTrayGoldGiftNum",6321) end)
