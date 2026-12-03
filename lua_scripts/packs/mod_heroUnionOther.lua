local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RM=_P.rm local _RU=_P.ru
_R("game/modules/heroUnionOther/HeroUnionEncourageInfo",function(...) module(...,seeall("lib.Class"),_PS)
FormationProxy=_RM"formation.FormationProxy"
gradeLevels=nil
expItemList=nil
function init(a,b,c)
a.heroFormationInfo=c
a.expItemList=g.databaseManager.currentConfigReader:getExpItem()
a.unlockLevel=b or 0
local d=g.databaseManager.heroUnionEncourageReader
d:heroEncourageInit()
a.gradeLevels={}
for e=1,d.maxId do
table.insert(a.gradeLevels,d:getRowById(e).openlevel)
end
a:refreshUnionData()
end
_B(_M,"quickLevelUp",7545,"onQuickLevelUp",5909,"unlockNextGrade",7185,"onUnlockNextGrade",6384,"refreshUnionData",8132,"setDirty",116,"refreshAttrs",4010,"getAttr",2775,"getCanUnlock",6801,"getPartnerHeroInfo",2870) end)
_R("game/modules/heroUnionOther/HeroUnionEncourageItem",function(...) module(...,_SU"BaseListViewCell",_PS)
FormationProxy=_RM"formation.FormationProxy"
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
function ctor(a,b)
super.ctor(a,b)
a:initHeroInfo()
a.panel=g.baseJsonUI:new("UI_heroEncourage_item")
a:addChild(a.panel)
a.touchPnl=a.panel:getUIByName("Panel_touch")
a.heroInfoPnl=a.panel:getUIByName("Panel_heroInfo")
a.nameLab=a.panel:getUIByName("Label_name")
a.levelLab=a.panel:getUIByName("Label_level")
a.levelProg=ProgressBarWithUI:new(a.panel:getUIByName("ProgressBar_level"))
a.heroPnl=a.panel:getUIByName("Panel_hero")
g.util.addLabelStrokeHex(a.levelLab,"000000",1)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.touchPnl:setTouchEnabled(false)
end
_B(_M,"createTabEvent",533,"createTabSound",533)
function setData(a,b,c)
a.index=c
a.data=b
local d,e
local f=g.databaseManager.heroUnionEncourageReader
local h
if a.heroUnionEncourageInfo.heroUnlockLevel<a.heroUnionEncourageInfo.unlockLevel then
h=a.heroUnionEncourageInfo.heroUnlockLevel
else
h=a.heroUnionEncourageInfo.unlockLevel
end
if h==f.maxId then
d=f:getRowById(h)
a.levelLab:setText(string.format("%d/%d",b.level,d.openlevel))
a.levelProg:setPercent(b.level/d.openlevel*100)
else
e=f:getRowById(h+1)
a.levelLab:setText(string.format("%d/%d",b.level,e.openlevel))
a.levelProg:setPercent(b.level/e.openlevel*100)
end
a.nameLab:setText(b.record.name)
a:addArmature(b.record)
end
function addArmature(a,b)
local c={type=g.modelConst.MT_NPC,motion_id=b.motion_id,npcData={},is_scale=b.is_scale}
a.armature=g.actionDisplayManager:getActionSprite(c)
a.heroPnl:addNode(a.armature,1)
end
_B(_M,"clearData",3918,"dispose",2951,"initHeroInfo",1276) end)
_R("game/modules/heroUnionOther/HeroUnionEncouragePanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BaseItemIcon=_RM"heroFormation.component.HeroLvUpItemIcon"
HeroUnionEncourageItem=_RM"heroUnionOther.HeroUnionEncourageItem"
UIEffectUtil=_RU"UIEffectUtil"
FormationProxy=_RM"formation.FormationProxy"
ARM_PATH="common/"
FRAME_FLASH_ARM="yaoqinahanTX_jiesuo"
_B(_M,"ctor",4314,"initPanel",4602,"initComp",8284)
function setDataToUI(a)
a:refreshUnionList()
local b,c
local d=g.databaseManager.heroUnionEncourageReader
local e=a.heroUnionEncourageInfo.trueUnlockLevel
local f=a.heroUnionEncourageInfo.heroUnlockLevel
local h=a.heroUnionEncourageInfo.unlockLevel
local i=g.mainData.userdata.union_open_num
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
_B(_M,"createTabEvent",2599,"createTabSound",1920,"getName",431,"clear",3595,"refreshUnionList",2195,"onUnlockGrade",3428,"regNote",2,"removeNote",2,"loadRes",1882,"removeRes",1884,"initItem",7494,"onTouchExpSlot",4017,"onBagChange",7970,"initHeroInfo",1276) end)
_R("game/modules/heroUnionOther/HeroUnionView",function()return function(...)
module(...,seeall("game.modules.heroUnion.HeroUnionView"),package.seeall)
function ctor(self)self.proxy=FormationProxy:ins()self:initLayout()end
function initLayout(self)super.initLayout(self)self.button_union:setVisible(false)self.encourageRedP:setVisible(false)
self._btn_auto_down:setVisible(false)end
function createEventTable(self)local t={}t["Button_encourage"]=function()g.moduleManager.open(g.panelNameConst.heroUnionOtherEncouragePanel)end
return t end function getHeroInfo(self,index)local info=self.proxy and self.proxy.heroFormationInfo local hid=info and info["position"]and info["position"][index]
return hid and info:getHeroInfo(hid)or nil end
function getPartnerHeroInfo(self,index)local info=self.proxy and self.proxy.heroFormationInfo local hid=info and info["partner"]and info["partner"][index]
return hid and info:getHeroInfo(hid)or nil end
function onTouchPos(self,index)end
function _creatHeroUnionItem(self)local HeroUnionItem=require("game.modules.heroUnionOther.component.HeroUnionItem")
return HeroUnionItem:new()end
function _creatHeroSlot(self)local HeroSlot=require("game.modules.heroUnionOther.component.HeroSlot")
return HeroSlot:new()end function refreshencourageRedP(self)self.encourageRedP:setVisible(false)end
function dispose(self)self.formationScene=nil self.ui:removeFromParentAndCleanup(true)end
end end,true)
_R("game/modules/heroUnionOther/component/HeroSlot",function()return function(...)
module(...,seeall("game.modules.heroUnion.component.HeroSlot"),package.seeall)
function isOpen(self)local info=self.proxy and self.proxy.heroFormationInfo local userInfo=info and info["userInfo"]
local level_user=(userInfo and tonumber(userInfo["level"]))or 0 local gold=g.mainData.userdata.hero_partner_gold[self.index]
if(gold==nil)then return level_user>=(self.openLevel or 0)else return(info and info.partner and info.partner[self.index])or false
end end function _addIconPlus(self)end
function setIndex(self,index)self.index=index self.openLevel=g.mainData.userdata.hero_partner_map[index]
if(self:isOpen()==false)then self:_addLock()else self:_addIconPlus()self.heroSlotView:hideGold()end end
end end,true)
_R("game/modules/heroUnionOther/component/HeroUnionItem",function()return function(...)
module(...,seeall("game.modules.heroUnion.component.HeroUnionItem"),package.seeall)
function updateUnion(self)local proxy=require("game.modules.formation.FormationProxy"):ins()local unionMap=proxy and proxy.heroFormationInfo and proxy.heroFormationInfo.unionMap
local state=true for htid,icon in pairs(self.icon_list)do local b=unionMap and unionMap[htid]or nil if(b==nil)then
icon:setOpacity(150)state=false else icon:setOpacity(255)end end self:setState(state)end
function setAttrs(self,list)end
end end,true)
