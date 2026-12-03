local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SU=_P.su local _RT=_P.rt local _RU=_P.ru
_R("game/game_TM/modules_TM/heroUnionOther/HeroUnionEncourageInfo",function(...) module(...,seeall("lib.Class"),_PS)
FormationProxy=_RT"formation.FormationProxy"
gradeLevels=nil
expItemList=nil
function init(a,b,c)
a.heroFormationInfo=c
a.expItemList=g.databaseManager_TM.currentConfigReader:getExpItem()
a.unlockLevel=b or 0
local d=g.databaseManager.heroUnionEncourageReader
d:heroEncourageInit()
a.gradeLevels={}
for e=1,d.maxId do
table.insert(a.gradeLevels,d:getRowById(e).openlevel)
end
a:refreshUnionData()
end
_B(_M,"quickLevelUp",7546)
_BT(_M,"onQuickLevelUp",5909)
_B(_M,"unlockNextGrade",7186)
_BT(_M,"onUnlockNextGrade",6384,"refreshUnionData",8132)
_B(_M,"setDirty",116,"refreshAttrs",4010,"getAttr",2775)
_BT(_M,"getCanUnlock",6801)
_B(_M,"getPartnerHeroInfo",2870) end)
_R("game/game_TM/modules_TM/heroUnionOther/HeroUnionEncouragePanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BaseItemIcon=_RT"heroFormation.component.HeroLvUpItemIcon"
HeroUnionEncourageItem=_RT"heroUnionOther.HeroUnionEncourageItem"
UIEffectUtil=_RU"UIEffectUtil"
FormationProxy=_RT"formation.FormationProxy"
ARM_PATH="common/"
FRAME_FLASH_ARM="yaoqinahanTX_jiesuo"
_B(_M,"ctor",4314,"initPanel",4602,"initComp",8284)
function setDataToUI(a)
a:refreshUnionList()
local b,c
local d=g.databaseManager_TM.heroUnionEncourageReader
local e=a.heroUnionEncourageInfo.trueUnlockLevel
local f=a.heroUnionEncourageInfo.heroUnlockLevel
local h=a.heroUnionEncourageInfo.unlockLevel
local i=g.mainData_TM.userdata.union_open_num
if e==0 then
b=nil
c=d:getRowById(e+1)
elseif e==d.maxId then
b=d:getRowById(e)
c=nil
else
b=d:getRowById(e)
c=d:getRowById(e+1)
end
local j
if h==0 then
a.unlockLevel:setText(lang("translate_1039"))
else
a.unlockLevel:setText(string.format(lang("translate_1040"),d:getRowById(h).openlevel))
end
if b then
a.leftTitle:setText(string.format(lang("translate_1041"),i,b.openlevel))
for k=1,5 do
j=b.property[k]
if b.property[k]then
a.attrs[k]:setText(g.databaseManager.affixReader:getName(j[1]).."+"..g.databaseManager.affixReader:getShowValue(j[1],j[2]))
else
a.attrs[k]:setText("")
end
end
else
a.leftTitle:setText(lang("translate_1042"))
for l=1,5 do
a.attrs[l]:setText("")
end
end
if c then
a.rightTitle:setText(string.format(lang("translate_1041"),i,c.openlevel))
for m=1,5 do
j=c.property[m]
if c.property[m]then
a.nextAttrs[m]:setText(g.databaseManager.affixReader:getName(j[1]).."+"..g.databaseManager.affixReader:getShowValue(j[1],j[2]))
else
a.nextAttrs[m]:setText("")
end
end
if e<h then
a.unlockImg:setVisible(false)
else
a.unlockImg:setVisible(true)
end
else
a.rightTitle:setText(lang("translate_1043"))
for n=1,5 do
a.nextAttrs[n]:setText("")
end
a.unlockImg:setVisible(false)
end
a.quickUpgradePnl:setVisible(false)
a.unlockPnl:setVisible(false)
end
_B(_M,"createTabEvent",2599,"createTabSound",1920)
_BT(_M,"getName",431)
_B(_M,"clear",3595,"refreshUnionList",2195,"onUnlockGrade",3428,"regNote",2,"removeNote",2,"loadRes",1882,"removeRes",1884)
_BT(_M,"initItem",7494,"onTouchExpSlot",4017,"onBagChange",7970)
_B(_M,"initHeroInfo",1276) end)
_R("game/game_TM/modules_TM/heroUnionOther/HeroUnionView",function(...) module(...,seeall("game.game_TM.modules_TM.heroUnion.HeroUnionView"),_PS)
_B(_M,"ctor",1408,"initLayout",3686)
_BT(_M,"createEventTable",3494)
_B(_M,"getHeroInfo",3406,"getPartnerHeroInfo",3405,"onTouchPos",36)
function _creatHeroUnionItem(a)
local b=require("game.game_TM.modules_TM.heroUnionOther.component.HeroUnionItem")
return b:new()
end
function _creatHeroSlot(a)
local b=require("game.game_TM.modules_TM.heroUnionOther.component.HeroSlot")
return b:new()
end
function refreshencourageRedP(a)a.encourageRedP:setVisible(false)end
_B(_M,"dispose",1274) end)
_R("game/game_TM/modules_TM/heroUnionOther/component/HeroUnionItem",function(...) module(...,seeall("game.game_TM.modules_TM.heroUnion.component.HeroUnionItem"),_PS)
function updateUnion(a)
local b=require("game.game_TM.modules_TM.formation.FormationProxy"):ins()
local c=true
for d,e in pairs(a.icon_list)do
local f=b.heroFormationInfo.unionMap[d]
if(f==nil)then
e:setOpacity(150)
c=false
else
e:setOpacity(255)
end
end
a:setState(c)
end
_B(_M,"setAttrs",36) end)
