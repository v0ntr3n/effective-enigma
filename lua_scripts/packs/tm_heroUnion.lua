local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RT=_P.rt local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/game_TM/modules_TM/heroUnion/HeroUnionEncourageInfo",function(...) module(...,seeall("lib.Class"),_PS)
FormationProxy=_RT"formation.FormationProxy"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
gradeLevels=nil
expItemList=nil
function init(a,b)
a.formationProxy=FormationProxy:ins()
a.expItemList=g.databaseManager_TM.currentConfigReader:getExpItem()
a.unlockLevel=b or 0
local c=g.databaseManager.heroUnionEncourageReader
c:heroEncourageInit()
a.gradeLevels={}
for d=1,c.maxId do
table.insert(a.gradeLevels,c:getRowById(d).openlevel)
end
a:refreshUnionData()
end
_B(_M,"quickLevelUp",7546)
_BT(_M,"onQuickLevelUp",5909)
_B(_M,"unlockNextGrade",7186)
_BT(_M,"onUnlockNextGrade",6697,"refreshUnionData",8133)
_B(_M,"setDirty",116,"refreshAttrs",4010,"getAttr",2775)
_BT(_M,"getCanUnlock",7616,"getPartnerHeroInfo",1369) end)
_R("game/game_TM/modules_TM/heroUnion/HeroUnionEncouragePanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BaseItemIcon=_RT"heroFormation.component.HeroLvUpItemIcon"
HeroUnionEncourageItem=_RT"heroUnion.HeroUnionEncourageItem"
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
if#a.heroUnionEncourageInfo.unionDatas~=i then
a.quickUpgradePnl:setVisible(true)
a.unlockPnl:setVisible(false)
g.util:shader(a.quickUpgradeBtn,1,true)
a.quickUpgradeBtn:setTouchEnabled(false)
elseif f<=h then
a.quickUpgradePnl:setVisible(true)
a.unlockPnl:setVisible(false)
if c then
g.util:shader(a.quickUpgradeBtn,0,true)
a.quickUpgradeBtn:setTouchEnabled(true)
else
g.util:shader(a.quickUpgradeBtn,1,true)
a.quickUpgradeBtn:setTouchEnabled(false)
end
else
a.tmpCost=c.consume
local o,p=c.consume[1][3],g.mainData_TM.userdata.gold
a.goldLab:setText(string.format("%s/%s",o,p))
if p>=o then
a.goldLab:setColor(ccc3(0xFF,0xF8,0xD0))
else
a.goldLab:setColor(ccc3(0xFF,0x1E,0x1E))
end
o,p=c.consume[2][3],g.mainData_TM.bagData:getNumByTempId(10010)
a.jinjieLab:setText(string.format("%s/%s",o,p))
if p>=o then
a.jinjieLab:setColor(ccc3(0xFF,0xF8,0xD0))
else
a.jinjieLab:setColor(ccc3(0xFF,0x1E,0x1E))
end
a.quickUpgradePnl:setVisible(false)
a.unlockPnl:setVisible(true)
end
end
_BT(_M,"createTabEvent",7946)
_B(_M,"createTabSound",5608)
_BT(_M,"getName",430)
_B(_M,"clear",3595,"refreshUnionList",2195,"onUnlockGrade",3428)
_BT(_M,"regNote",6183,"removeNote",5259)
_B(_M,"loadRes",1882,"removeRes",1884)
_BT(_M,"initItem",7494,"onTouchExpSlot",4017,"onBagChange",7970,"initHeroInfo",963) end)
_R("game/game_TM/modules_TM/heroUnion/HeroUnionView",function(...) module(...,seeall("lib.Class"),_PS)
FormationProxy=_RT"formation.FormationProxy"
HeroSlot=_RT"heroUnion.component.HeroSlot"
HeroUnionItem=_RT"heroUnion.component.HeroUnionItem"
HeroUnionTitleItem=_RT"heroUnion.component.HeroUnionTitleItem"
ListViewWithTitleLineAdapter=_RU"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"
ListViewTitleDto=_RS"ListViewTitleDto"
formationScene=nil
currentPosition=nil
isAttrMode=nil
cellHeight=180
titleCellHeight=40
_B(_M,"ctor",2909)
_BT(_M,"regNote",6182,"removeNote",5258)
_B(_M,"sendPartnerOn",2683,"onPartnerOnOK",5008,"initLayout",8065,"cellCreater",4527)
function _creatHeroUnionItem(a)return HeroUnionItem:new()end
function onTouchAutoDown(a)a.proxy:sendSetPartnersDown()end
_BT(_M,"createEventTable",5563)
_B(_M,"createTabSound",3093,"onTouchButtonUnion",5024)
_BT(_M,"onTouchPos",8124)
function onOpenPartnerOk(a,b)
g.alertSuspend:showAlert(lang("heroUnion_11"))
local c=a[string.format("slot_%s",b)]
c:openSlot()
AudioEngine.playEffectByID(428)
end
_BT(_M,"initHeroSlot",4638)
_B(_M,"_creatSlot",6122)
function _creatHeroSlot(a)return HeroSlot:new()end
function updateListView(a)a.listView:resetData(a:getList())end
_BT(_M,"getHeroInfo",1368,"getPartnerHeroInfo",1369)
_B(_M,"getList",7289,"updateUnion",185)
_BT(_M,"updateHero",2975)
_B(_M,"addHero",4884)
function update(a)a:updateListView()a:updateHero()end
_BT(_M,"refreshEncourageRedP",2743)
_B(_M,"dispose",2072) end)
_R("game/game_TM/modules_TM/heroUnion/component/HeroSlot",function(...) module(...,_SM"heroUnion.component.HeroSlot",_PS)
BaseHeroIcon=require("game.game_TM.struct_TM.heroIcon.BaseHeroIcon")
HeroSlotLock=_RT"heroUnion.component.HeroSlotLock"
FormationProxy=_RT"formation.FormationProxy"
HeroSlotView=_RT"heroUnion.component.HeroSlotView" end)
_R("game/game_TM/modules_TM/heroUnion/component/HeroUnionItem",function(...) module(...,_SU"BaseListViewCell",_PS)
AttrCalculateUtil=_RT"heroFormation.AttrCalculateUtil"
HeroIcon=_RT"heroUnion.component.HeroIcon"
AttrConst=_RC"AttrConst"
HeroUtil=_RT"hero.HeroUtil"
icon_list=nil
_B(_M,"ctor",152,"initLayout",7593,"showPanelAttr",5116) _BT(_M,"setAttrs",7484)
_BT(_M,"setId",6623)
_B(_M,"setData",5179,"initAddAttrs",4238,"_createIcon",3516,"_createConditionIcon",5412) _BT(_M,"getAttrList",6296)
_BT(_M,"addIconEvnet",6698)
_B(_M,"addHero",7837)
_BT(_M,"updateUnion",7274)
_B(_M,"setState",6932,"clearIcon",2344,"dispose",141) end)
