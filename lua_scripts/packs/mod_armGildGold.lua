local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/armGildGold/ArmGildGoldGiftDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
AwakeGildGoldProxy=_RM"armGildGold.AwakeGildGoldProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",6036)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_arm_gildGold_gift_skill")
a:addWidget(a.panel)
a.labelName=a.panel:getUIByName("Label_skillname")
a.labelTips=a.panel:getUIByName("Label_tips")
a.labelLevel=a.panel:getUIByName("Label_skill")
a.listView=a.panel:getUIByName("ListView_des")
a.imageIcon=a.panel:getUIByName("Image_skillicon")
a.labelCost=a.panel:getUIByName("Label_cost")
a.labelLimit=a.panel:getUIByName("Label_active_limit")
a.labelLimitNum=a.panel:getUIByName("Label_limitnum")
g.util.addLabelStroke(a.labelName,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelTips,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelLevel,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelCost,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelLimit,ccc3(0x9e,0x29,0x1b))
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:updateUI(true)
end
_B(_M,"createEventTable",7103,"createTabSound",1979)
function updateUI(a,b)
local c=g.databaseManager.armGildGoldGiftReader:getRowById(a.gift)
a.imageIcon:loadTexture(string.format("%sarmGildGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.gildGoldGifts[a.gift]or 0
a.labelLevel:setText(d.."/"..c.level)
a.labelName:setText(c.name)
local e,f=a.proxy:isArmCanAddGift(a.arm,a.gift)
a.labelTips:setText(f~=lang("translate_3126")and f or"")
a.labelCost:setText((e or f==lang("translate_3126"))and lang("translate_3127")..c.cost[d+1]or"")
a:updateGift(b)
a:updateLimit()
end
function updateGift(a,b)
local c=g.databaseManager.armGildGoldGiftReader:getRowById(a.gift)
local d=a.arm.gildGoldGifts[a.gift]or 0
if not a.giftItem then
a.giftItem={}
for e,f in ipairs(c.giftid)do
local h=g.baseJsonUI:new("UI_arm_gildGold_gift_skill_cell")
table.insert(a.giftItem,h)
a.listView:pushBackCustomItem(h)
end
end
local i=#c.giftid
for j,k in ipairs(c.giftid)do
local l=a.giftItem[j]:getUIByName("Label_des")
local m=g.databaseManager.herogiftReader:getRowById(k)
l:setText(m.des..(i>1 and lang("translate_3128")..lang("number_"..j)..")"or""))
if j==d then
l:setColor(ccc3(0x42,0xcd,0x46))
else
l:setColor(ccc3(0x64,0x3d,0x27))
end
end
local n=0
if d==2 then
n=55
elseif d>2 then
n=100
end
if b then
g.uiEffectUtil:delayDoCallback(a.listView,0,function()
a.listView:jumpToPercentVertical(n)
end)
else
a.listView:jumpToPercentVertical(n)
end
end
function updateLimit(a)
local b=g.databaseManager.armGildGoldGiftReader:getRowById(a.gift)
local c=b.max_time
if not c then
a.labelLimit:setVisible(false)
a.labelLimitNum:setVisible(false)
return
end
local d=a.proxy:getFormationArmGildGoldGiftNum(a.gift)
a.labelLimitNum:setText(d.."/"..c)
if d>c then
a.labelLimitNum:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimitNum:setColor(ccc3(0x2f,0xf1,0x35))
end
end
function updateLimit1(a)
local b=g.databaseManager.armGildGoldGiftReader:getRowById(a.gift)
local c=b.general_max_limit
if not c then
a.labelLimit1:setVisible(false)
a.labelLimit1Num:setVisible(false)
return
end
local d=a.proxy:getPositionColorGoldGiftNum(a.arm,a.gift)
a.labelLimit1Num:setText(d.."/"..c)
if d>c then
a.labelLimit1Num:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimit1Num:setColor(ccc3(0x2f,0xf1,0x35))
end
end
function getName(a)return g.panelNameConst.armGildGoldGiftDetailPanel end end)
_R("game/modules/armGildGold/ArmGildGoldGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
AwakeGildGoldProxy=_RM"armGildGold.AwakeGildGoldProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",6409)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_arm_gildGold_gift")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_85")
a.labelPoint=a.panel:getUIByName("Label_giftpoint")
a.panel:getUIByName("Panel_top"):setTouchEnabled(false)
a.panelGift=g.baseJsonUI:new("UI_pet_gildGold_gift_cell")
a.listView:pushBackCustomItem(a.panelGift)
g.util.addLabelStroke(a.labelPoint,ccc3(0x9e,0x29,0x1b))
for b=1,17 do
a["skillIcon"..b]=a.panelGift:getUIByName("Image_skill"..b.."icon")
a["skillIcon"..b]:setTouchEnabled(true)
a["lbSkillLv"..b]=a.panelGift:getUIByName("Label_skill"..b)
g.util.addLabelStroke(a["lbSkillLv"..b])
end
a.panel:addEvent(a:createEventTable1())
a.panel:addTouchBeginSoundMap(a:createTabSound1())
a.panelGift:addEvent(a:createEventTable2())
a.panelGift:addTouchBeginSoundMap(a:createTabSound2())
a:updateUI()
end
function createEventTable1(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_reset"]=function()a:resetGift()end
b["Button_more"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,153)end
return b
end
_B(_M,"createTabSound1",4368,"createEventTable2",4112,"createTabSound2",3611)
function resetGift(a)
if a.preview then return end
g.moduleManager.open(g.panelNameConst.awakeGildGoldChangeRoutePanel,{a.arm,nil,function()
a.proxy:armResetGift(a.arm,function()
AudioEngine.playEffectByID(428)
g.alertSuspend:showAlert(lang("dota_reset_ok"))
FormationTipUtil:showFcTip()
a:close()
end)
end})
end
function onIcon(a,b)
g.moduleManager.open(g.panelNameConst.armGildGoldGiftDetailPanel,{a.arm,a.indexTab[b],a.preview,function()
a:updateUI()
end})
end
function updateUI(a)
a.labelPoint:setText(lang("translate_3129")..(a.arm._gildGoldGiftPoint-a.arm._gildGoldGiftPointUsed))
for b=1,17 do
local c=g.databaseManager.armGildGoldGiftReader:getRowById(a.indexTab[b])
a["skillIcon"..b]:loadTexture(string.format("%sarmGildGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.gildGoldGifts[a.indexTab[b]]or 0
a["lbSkillLv"..b]:setText(d.."/"..c.level)
g.util:shader(a["skillIcon"..b],(d>0 or a.proxy:isArmCanAddGift(a.arm,a.indexTab[b]))and 0 or 1,true)
end
end
function getName(a)return g.panelNameConst.armGildGoldGiftPanel end end)
_R("game/modules/armGildGold/ArmGildGoldPanel",function()return function(...) module(...,_SU"tierPromotion.BaseTierPromotionPanel",_PS)
_M=getfenv(1)
AwakeGildUtil=_RM"armGildGold.AwakeGildUtil"
AwakeGildGoldProxy=_RM"armGildGold.AwakeGildGoldProxy"
local _TierUtil=_RU"tierPromotion.BaseTierPromotionUtil"
_TierUtil.configurePanel(_M,_TierUtil.buildTierPanelConfig("gildGold","arm",{
jsonName="UI_arm_gildGold_main",
armBgAnchor={0,0.2},
})) end end,true)
_R("game/modules/armGildGold/ArmGildGoldRoutePanel",function(...) module(...,_SU"BasePanel",_PS)
AwakeGildGoldProxy=_RM"armGildGold.AwakeGildGoldProxy"
_B(_M,"dispose",224,"ctor",4574)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_arm_gildGold_giftintro")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:updateUI()
end
function createEventTable(a)
local b={}
b["Button_atk"]=function()
if a.arm.gildGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.awakeGildGoldChangeRoutePanel,{a.arm,1,function()
a.proxy:armChooseRoute(a.arm,1,function()
g.moduleManager.open(g.panelNameConst.armGildGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_def"]=function()
if a.arm.gildGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.awakeGildGoldChangeRoutePanel,{a.arm,2,function()
a.proxy:armChooseRoute(a.arm,2,function()
g.moduleManager.open(g.panelNameConst.armGildGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_nor"]=function()
if a.arm.gildGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.awakeGildGoldChangeRoutePanel,{a.arm,3,function()
a.proxy:armChooseRoute(a.arm,3,function()
g.moduleManager.open(g.panelNameConst.armGildGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_atkview"]=function()
if a.arm.gildGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armGildGoldGiftPanel,{a.arm,1})
end
end
b["Button_defview"]=function()
if a.arm.gildGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armGildGoldGiftPanel,{a.arm,2})
end
end
b["Button_norview"]=function()
if a.arm.gildGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armGildGoldGiftPanel,{a.arm,3})
end
end
return b
end
_B(_M,"createTabSound",6062,"updateUI",2)
function getName(a)return g.panelNameConst.armGildGoldRoutePanel end end)
_R("game/modules/armGildGold/ArmGildGoldSuitTipsPanel",function(...) module(...,_SU"tierPromotion.BaseTierPromotionUtil",_PS)
_M=getfenv(1)
ArmGildGoldSuitTipsSkillItem=_RM"armGildGold.component.ArmGildGoldSuitTipsSkillItem"
ArmGildGoldSuitTipsAttrItem=_RM"armGildGold.component.ArmGildGoldSuitTipsAttrItem"
_skillItemField="ArmGildGoldSuitTipsSkillItem"
_attrItemField="ArmGildGoldSuitTipsAttrItem"
_panelNameKey="armGildGoldSuitTipsPanel" end)
_R("game/modules/armGildGold/AwakeGildGoldAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmGildGoldAttrItemAttr=_RM"armGildGold.component.ArmGildGoldAttrItemAttr"
ArmGildGoldAttrItemCost=_RM"armGildGold.component.ArmGildGoldAttrItemCost"
AwakeGildGoldAttrItemCost=_RM"armGildGold.component.AwakeGildGoldAttrItemCost"
TreasureTrayGoldAttrItemCost=_RM"armGildGold.component.TreasureGildGoldAttrItemCost"
PetGildGoldAttrItemCost=_RM"armGildGold.component.PetGildGoldAttrItemCost"
GodArmGildGoldAttrItemCost=_RM"godArm.component.attr.GodArmGildGoldAttrItemCost"
ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"
ArmConst=_RC"ArmConst"
TabButtonList=_RU"TabButtonList"
_B(_M,"ctor",4225)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_jewel_gildGold_data")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_tupodesc")
a._btnAttr=a.panel:getUIByName("Button_shuxing")
a._btnCost=a.panel:getUIByName("Button_xiaohao")
local b=a.panel:getUIByName("Label_title")
end
function _onAttr(a)
a.listView:removeAllItems()
local b
b=ArmGildGoldAttrItemAttr:new()
b:setData(a.args)
a.listView:pushBackCustomItem(b)
if a.args["gildGold_union"]then
local c=ArmJiBanPanel:new()
c:setData(a.args["gildGold_union"],a.title)
a.listView:pushBackCustomItem(c)
end
end
function _onCost(a)
a.listView:removeAllItems()
local b=a.args.arm
if ArmConst.isArm(b.type)then
local c=ArmGildGoldAttrItemCost:new()
c:setData(a.args)
a.listView:pushBackCustomItem(c)
elseif ArmConst.isAwake(b.type)then
local d=AwakeGildGoldAttrItemCost:new()
d:setData(a.args)
a.listView:pushBackCustomItem(d)
elseif ArmConst.isTreasure(b.type)then
local e=TreasureTrayGoldAttrItemCost:new()
e:setData(a.args)
a.listView:pushBackCustomItem(e)
elseif ArmConst.isGodArm(b.type)then
local f=GodArmGildGoldAttrItemCost:new()
f:setData(a.args)
a.listView:pushBackCustomItem(f)
elseif ArmConst.isPet(b.type)then
local g=PetGildGoldAttrItemCost:new()
g:setData(a.args)
a.listView:pushBackCustomItem(g)
end
end
_B(_M,"_initButtons",7508)
function getName(a)return g.panelNameConst.awakeGildGoldAttrPanel end end)
_R("game/modules/armGildGold/AwakeGildGoldChangeRoutePanel",function(...) module(...,_SU"BasePanel",_PS)
NAME={lang("ui_1016"),lang("ui_791"),lang("translate_3123")}
function ctor(a,b,c)
super.ctor(a,b,c)
a.arm=c[1]
a.gildGoldRoute=c[2]
a.cb=c[3]
a:initLayout()
a:setOutSideClose(true)
a:initDes()
end
_B(_M,"initLayout",6489,"createEventTable",4189,"onConfirm",1776,"createTabSound",3341)
function getName(a)return g.panelNameConst.awakeGildGoldChangeRoutePanel end
_B(_M,"dispose",224)
function initDes(a)
if a.arm.gildGoldRoute>0 then
local b=lang("translate_3124")
local c=NAME[a.arm.gildGoldRoute]
a.labelDes:setText(string.format(b,c))
local d=g.mainData.userdata.currentConfig.jewel_gildGold_reset
a.labelGold:setText(d)
a.panelCost:setVisible(true)
elseif a.gildGoldRoute then
local e=lang("translate_2822")
local f=NAME[a.gildGoldRoute]
a.labelDes:setText(string.format(e,f))
a.panelCost:setVisible(false)
end
end end)
_R("game/modules/armGildGold/AwakeGildGoldGiftDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
AwakeGildGoldProxy=_RM"armGildGold.AwakeGildGoldProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",6036,"initLayout",8079,"createEventTable",7104,"createTabSound",1979)
function updateUI(a,b)
local c=g.databaseManager.awakeGildGoldGiftReader:getRowById(a.gift)
a.imageIcon:loadTexture(string.format("%sjewelTrayGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.gildGoldGifts[a.gift]or 0
a.labelLevel:setText(d.."/"..c.level)
a.labelName:setText(c.name)
local e,f=a.proxy:isAwakeCanAddGift(a.arm,a.gift)
a.labelTips:setText(f~=lang("translate_3126")and f or"")
a.labelCost:setText((e or f==lang("translate_3126"))and lang("translate_3127")..c.cost[d+1]or"")
a:updateGift(b)
a:updateLimit()
end
function updateGift(a,b)
local c=g.databaseManager.awakeGildGoldGiftReader:getRowById(a.gift)
local d=a.arm.gildGoldGifts[a.gift]or 0
if not a.giftItem then
a.giftItem={}
for e,f in ipairs(c.giftid)do
local h=g.baseJsonUI:new("UI_jewel_gildGold_gift_skill_cell")
table.insert(a.giftItem,h)
a.listView:pushBackCustomItem(h)
end
end
local i=#c.giftid
for j,k in ipairs(c.giftid)do
local l=a.giftItem[j]:getUIByName("Label_des")
local m=g.databaseManager.herogiftReader:getRowById(k)
l:setText(m.des..(i>1 and lang("translate_3128")..lang("number_"..j)..")"or""))
if j==d then
l:setColor(ccc3(0x42,0xcd,0x46))
else
l:setColor(ccc3(0x64,0x3d,0x27))
end
end
local n=0
if d==2 then
n=55
elseif d>2 then
n=100
end
if b then
g.uiEffectUtil:delayDoCallback(a.listView,0,function()
a.listView:jumpToPercentVertical(n)
end)
else
a.listView:jumpToPercentVertical(n)
end
end
function updateLimit(a)
local b=g.databaseManager.awakeGildGoldGiftReader:getRowById(a.gift)
local c=b.max_time
if not c then
a.labelLimit:setVisible(false)
a.labelLimitNum:setVisible(false)
return
end
local d=a.proxy:getFormationAwakeGildGoldGiftNum(a.gift)
a.labelLimitNum:setText(d.."/"..c)
if d>c then
a.labelLimitNum:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimitNum:setColor(ccc3(0x2f,0xf1,0x35))
end
end
function updateLimit1(a)
local b=g.databaseManager.awakeGildGoldGiftReader:getRowById(a.gift)
local c=b.general_max_limit
if not c then
a.labelLimit1:setVisible(false)
a.labelLimit1Num:setVisible(false)
return
end
local d=a.proxy:getPositionColorGoldGiftNum(a.arm,a.gift)
a.labelLimit1Num:setText(d.."/"..c)
if d>c then
a.labelLimit1Num:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimit1Num:setColor(ccc3(0x2f,0xf1,0x35))
end
end
function getName(a)return g.panelNameConst.awakeGildGoldGiftDetailPanel end end)
_R("game/modules/armGildGold/AwakeGildGoldGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
AwakeGildGoldProxy=_RM"armGildGold.AwakeGildGoldProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",6409)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_jewel_gildGold_gift")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_85")
a.labelPoint=a.panel:getUIByName("Label_giftpoint")
a.panel:getUIByName("Panel_top"):setTouchEnabled(false)
a.panelGift=g.baseJsonUI:new("UI_jewel_gildGold_gift_cell")
a.listView:pushBackCustomItem(a.panelGift)
g.util.addLabelStroke(a.labelPoint,ccc3(0x9e,0x29,0x1b))
for b=1,17 do
a["skillIcon"..b]=a.panelGift:getUIByName("Image_skill"..b.."icon")
a["skillIcon"..b]:setTouchEnabled(true)
a["lbSkillLv"..b]=a.panelGift:getUIByName("Label_skill"..b)
g.util.addLabelStroke(a["lbSkillLv"..b])
end
a.panel:addEvent(a:createEventTable1())
a.panel:addTouchBeginSoundMap(a:createTabSound1())
a.panelGift:addEvent(a:createEventTable2())
a.panelGift:addTouchBeginSoundMap(a:createTabSound2())
a:updateUI()
end
function createEventTable1(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_reset"]=function()a:resetGift()end
b["Button_more"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,139)end
return b
end
_B(_M,"createTabSound1",4368,"createEventTable2",4112,"createTabSound2",3611)
function resetGift(a)
if a.preview then return end
g.moduleManager.open(g.panelNameConst.awakeGildGoldChangeRoutePanel,{a.arm,nil,function()
a.proxy:awakeResetGift(a.arm,function()
AudioEngine.playEffectByID(428)
g.alertSuspend:showAlert(lang("dota_reset_ok"))
FormationTipUtil:showFcTip()
a:close()
end)
end})
end
function onIcon(a,b)
g.moduleManager.open(g.panelNameConst.awakeGildGoldGiftDetailPanel,{a.arm,a.indexTab[b],a.preview,function()
a:updateUI()
end})
end
function updateUI(a)
a.labelPoint:setText(lang("translate_3129")..(a.arm._gildGoldGiftPoint-a.arm._gildGoldGiftPointUsed))
for b=1,17 do
local c=g.databaseManager.awakeGildGoldGiftReader:getRowById(a.indexTab[b])
a["skillIcon"..b]:loadTexture(string.format("%sjewelTrayGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.gildGoldGifts[a.indexTab[b]]or 0
a["lbSkillLv"..b]:setText(d.."/"..c.level)
g.util:shader(a["skillIcon"..b],(d>0 or a.proxy:isAwakeCanAddGift(a.arm,a.indexTab[b]))and 0 or 1,true)
end
end
function getName(a)return g.panelNameConst.awakeGildGoldGiftPanel end end)
_R("game/modules/armGildGold/AwakeGildGoldNewArmPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmPurpleGoldAttrItemGift=_RM"armPurpleGold.component.ArmPurpleGoldAttrItemGift"
ArmDarkGoldAttrItemGift=_RM"armDarkGold.component.ArmDarkGoldAttrItemGift"
ArmGoldAttrItemGift=_RM"armGold.component.ArmGoldAttrItemGift"
ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"
GodArmInfoItemUnion=_RM"godArm.component.attr.GodArmInfoItemUnion"
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
ArmConst=_RC"ArmConst"
ArmFragmentDetailCell=_RU"itemsTipsUI.armFragment.components.ArmFragmentDetailCell"
ArmDetailSuitCell=_RU"itemsTipsUI.arm.components.ArmDetailSuitCell"
ArmDetailInfoCell=_RU"itemsTipsUI.arm.components.ArmDetailInfoCell"
ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"
ArmStarMasterCell=_RU"itemsTipsUI.arm.components.ArmStarMasterCell"
ArmStarGiftCell=_RU"itemsTipsUI.arm.components.ArmStarGiftCell"
TreasureGiftPanel=_RU"itemsTipsUI.arm.components.TreasureGiftPanel"
PetGildGoldItemSkill=_RM"armGildGold.component.PetGildGoldItemSkill"
TemplateItem=_RS"item.TemplateItem"
ArmPurpleGoldSuitTipsSkillItem=_RM"armPurpleGold.component.ArmPurpleGoldSuitTipsSkillItem"
ArmPurpleGoldSuitTipsAttrItem=_RM"armPurpleGold.component.ArmPurpleGoldSuitTipsAttrItem"
ArmColorGoldSuitTipsSkillItem=_RM"armColorGold.component.ArmColorGoldSuitTipsSkillItem"
ArmColorGoldSuitTipsAttrItem=_RM"armColorGold.component.ArmColorGoldSuitTipsAttrItem"
ArmTrayGoldSuitTipsSkillItem=_RM"armTrayGold.component.ArmTrayGoldSuitTipsSkillItem"
ArmTrayGoldSuitTipsAttrItem=_RM"armTrayGold.component.ArmTrayGoldSuitTipsAttrItem"
ArmGildGoldSuitTipsSkillItem=_RM"armGildGold.component.ArmGildGoldSuitTipsSkillItem"
ArmGildGoldSuitTipsAttrItem=_RM"armGildGold.component.ArmGildGoldSuitTipsAttrItem"
_B(_M,"dispose",3912,"ctor",3758)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_jewel_gildGold_preview")
a.panel:getUIByName("Panel_2"):setTouchEnabled(false)
a.panel:getUIByName("Image_bg2"):setTouchEnabled(true)
a:addWidget(a.panel)
a._lb_name=a.panel:getUIByName("Label_heroname")
a.listView=a.panel:getUIByName("ListView_newhero_des")
a._panel_arm=a.panel:getUIByName("Panel_hero")
local b=""
local c=0
local d=nil
if a.arm:isGildGoldMax()then
b=a.arm["dbItem"]["name"]
d=a.arm["dbItem"]["id"]
c=a.arm["dbItem"].item_class
else
local e=a.arm["dbItem"]["after_gildGold"]
local f=g.itemFactory:getRecord(e)
b=f["name"]
d=f["id"]
c=f.item_class
end
a._lb_name:setText(b)
local h=ccc3(g.qualityColourConst.getColourByQualityId(11))
a._lb_name:setColor(h)
g.util.addLabelStroke(a._lb_name,ccc3(0x29,0x1d,0x1d),2)
a:addArmIcon(d)
if ArmConst.isArm(a.arm.type)then
a:initArmAttr(d)
else
if(ArmConst.isPet(a.arm.type))then
local i=a.arm.dbItem.gildGold_skill
if i then
local j=PetGildGoldItemSkill:new()
j:setData({i})
a.listView:pushBackCustomItem(j)
end
end
local k=ArmJiBanPanel:new()
local l=lang("ui_226")
if(ArmConst.isAwake(a.arm.type))then
l=lang("arm_17")
local m=a.arm["dbItem"]["gildGold_union1"]
k:setData(m,l)
a.listView:pushBackCustomItem(k)
elseif(ArmConst.isTreasure(a.arm.type))then
l=lang("translate_642")
local n={}
if a.arm:isTrayGoldMax()then
gold_union=a.arm["dbItem"]["gildGold_union1"]
else
local o=g.itemFactory:getRecord(a.arm["dbItem"]["after_gildGold"])
gold_union=o["gildGold_union1"]
end
k:setData(gold_union,l)
a.listView:pushBackCustomItem(k)
elseif ArmConst.isGodArm(a.arm.type)then
local p=a.arm.dbItem
if not a.arm:isTrayGoldMax()then
p=g.itemFactory:getRecord(a.arm["dbItem"]["after_trayGold"])
end
k=GodArmInfoItemUnion:new()
k:setDbItem(p)
a.listView:pushBackCustomItem(k)
elseif ArmConst.isArm(a.arm.type)then
l=lang("translate_643")
local q={}
if a.arm:isPurpleGoldMax()then
gold_union=a.arm["dbItem"]["union_hero"]
else
local r=g.itemFactory:getRecord(a.arm["dbItem"]["after_purpleGold"])
gold_union=r["union_hero"]
end
k:setData(gold_union,l)
a.listView:pushBackCustomItem(k)
else
local s=g.itemFactory:getItemTypeByTid(a.arm.dbItem.id)
if g.itemConsts.ITEM_TYPE_BROCHURE==s then
if a.arm["dbItem"]["purpleGold_gift"..a.arm.route]and#a.arm["dbItem"]["purpleGold_gift"..a.arm.route]>0 then
local t=ArmPurpleGoldAttrItemGift:new()
t:setData(a.arm["dbItem"]["purpleGold_gift"..a.arm.route])
a.listView:pushBackCustomItem(t)
end
local u=a.arm.dbItem.trayGold_skill
if u then
local v=PetGoldItemSkill:new()
v:setData({u})
a.listView:pushBackCustomItem(v)
end
end
end
end
end
_B(_M,"addArmIcon",6581)
function addPurpleGoldSuit(a)
local b=g.itemFactory:getRecord(a.arm.dbItem.after_purpleGold or a.arm.dbItem.id)
local c=b.purpleGoldsuit_skill_id
local d=b.purpleGoldsuit_base_id
local e=4
local f=g.databaseManager.suitReader:getRowById(c)
local h=f.lock_num
local i=g.baseJsonUI:new("UI_arm_purpleGold_skill")
a.listView:pushBackCustomItem(i)
for j,k in ipairs(h)do
for l,m in ipairs(f["super_herogift"..j])do
local n=ArmPurpleGoldSuitTipsSkillItem:new()
n:setData({record=g.databaseManager.herogiftReader:getRowById(m),suitNum=k,isActivated=false})
a.listView:pushBackCustomItem(n)
end
end
c=b.colorGoldsuit_skill_id
f=g.databaseManager.suitReader:getRowById(c)
h=f.lock_num
for o,p in ipairs(h)do
for q,r in ipairs(f["super_herogift"..o])do
local s=ArmColorGoldSuitTipsSkillItem:new()
s:setData({record=g.databaseManager.herogiftReader:getRowById(r),suitNum=p,isActivated=false})
a.listView:pushBackCustomItem(s)
end
end
c=a.arm.dbItem.trayGoldsuit_skill_id
f=g.databaseManager.suitReader:getRowById(c)
h=f.lock_num
for t,u in ipairs(h)do
for v,w in ipairs(f["super_herogift"..t])do
local x=ArmTrayGoldSuitTipsSkillItem:new()
x:setData({record=g.databaseManager.herogiftReader:getRowById(w),suitNum=u,isActivated=false})
a.listView:pushBackCustomItem(x)
end
end
c=a.arm.dbItem.gildGoldsuit_skill_id
f=g.databaseManager.suitReader:getRowById(c)
h=f.lock_num
for y,z in ipairs(h)do
for A,B in ipairs(f["super_herogift"..y])do
local C=ArmGildGoldSuitTipsSkillItem:new()
C:setData({record=g.databaseManager.herogiftReader:getRowById(B),suitNum=z})
a.listView:pushBackCustomItem(C)
end
end
local D=g.databaseManager.suitReader:getRowById(d)
local E=D.lock_num
local F={}
for G,H in ipairs(E)do
F[H]={D["astAttr"..G],D["super_astAttr"..G]}
end
i=ArmPurpleGoldSuitTipsAttrItem:new()
i:setDataInfo(F,0,d)
a.listView:pushBackCustomItem(i)
d=b.colorGoldsuit_base_id
D=g.databaseManager.suitReader:getRowById(d)
E=D.lock_num
local I={}
for J,K in ipairs(E)do
I[K]={D["astAttr"..J],D["super_astAttr"..J]}
end
i=ArmColorGoldSuitTipsAttrItem:new()
i:setDataInfo(I,0,d)
a.listView:pushBackCustomItem(i)
d=a.arm.dbItem.trayGoldsuit_base_id
D=g.databaseManager.suitReader:getRowById(d)
E=D.lock_num
local L={}
for M,N in ipairs(E)do
L[N]={D["astAttr"..M],D["super_astAttr"..M],isActivated=false}
end
i=ArmTrayGoldSuitTipsAttrItem:new()
i:setDataInfo(L,0,d)
a.listView:pushBackCustomItem(i)
d=a.arm.dbItem.gildGoldsuit_base_id
D=g.databaseManager.suitReader:getRowById(d)
E=D.lock_num
local O={}
for P,Q in ipairs(E)do
O[Q]={D["astAttr"..P],D["super_astAttr"..P]}
end
i=ArmGildGoldSuitTipsAttrItem:new()
i:setDataInfo(O,e,d)
a.listView:pushBackCustomItem(i)
end
_B(_M,"initArmAttr",8402,"getSuitAttr",7221)
function getName(a)return g.panelNameConst.awakeGildGoldNewArmPanel end end)
_R("game/modules/armGildGold/AwakeGildGoldOkPanel",function(...) module(...,_SM"armRed.ArmToRedOkPanel",_PS)ArmConst=_RC"ArmConst"ArmRedProxy=_RM"armRed.ArmRedProxy"jinengjiesuoTX="common/jinengjiesuoTX"
_B(_M,"loadRes",2420,"removeRes",2423,"parseArgs",4940)
function updateValue(a)if ArmConst.isTreasure(a.arm.type)then a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_yuhuachenggong"))elseif ArmConst.isGodArm(a.arm.type)then a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_yuhuachenggong"))elseif ArmConst.isPet(a.arm.type)then a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_yuhuachenggong"))else a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_yuhuachenggong"))end local b if a.skill_id then skillId=a.skill_id a.haveGift=true a.isSkill=true local c=g.databaseManager.skillPetReader:getRowById(skillId)a.iconQuality=ImageView:create()a.iconQuality:ignoreContentAdaptWithSize(false)a.panel_skill:addChild(a.iconQuality)a._frame=g.util:getColorBgPathByQuality(c.quality)a.iconQuality:loadTexture(a._frame)a.iconQuality:setSize(CCSize(80,80))a.iconQuality:setAnchorPoint(ccp(.5,.5))a.iconQuality:setScale(0)a.imgSkill=ImageView:create()a.imgSkill:ignoreContentAdaptWithSize(false)a.imgSkill:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,c.icon))a.imgSkill:setSize(CCSize(80,80))a.iconQuality:addChild(a.imgSkill)a.imgSkill:setAnchorPoint(ccp(.5,.5))a.label_unlock:setText" "a.label_des:setText" "a.des=nil if c.add_trigger_skill then local d=g.databaseManager.skillReader:getRowById(c.add_trigger_skill)local e=a:getSkillDes(d,1)a.des=e else for f,h in ipairs(c.attri_ids)do local i=g.databaseManager.affixReader:getName(h[1])local j=g.databaseManager.affixReader:getShowValue(h[1],h[2])if a.des then a.des=string.format("%s,%s:+%s",a.des,i,j)else a.des=string.format("%s:+%s",i,j)end end end else if b then a.haveGift=true local k=g.databaseManager.herogiftReader:getRowById(b)a.label_unlock:setText(k.name)a.label_des:setText" "a.des=k.des else a.haveGift=false a.panel_gift:setVisible(false)end end local l=a.arm.gildGold_rank a.labelName1:setColor(ccc3(0xff,0x8a,0x00))a.labelName2:setColor(ccc3(0xff,0x8a,0x00))local m=lang"translate_4246"a.labelName1:setText(string.format(m,l-1))a.labelName2:setText(string.format(m,l))a.attr_add={}for n=1,4 do local o=a[string.format("label_attrName%s",n)]local p=a[string.format("label_attrBefore%s",n)]local q=a[string.format("label_attrAfter%s",n)]local r=a[string.format("label_num%s",n)]local s=a[string.format("image_point%s",n)]local t=a[string.format("image_add%s",n)]local u=a.attr_after[n]if u and u[1]<9999999 then local v=u[1]local w=g.databaseManager.affixReader:getName(v)local x=a.attr_before[v]or 0 local y=u[2]o:setText(w)p:setText(x)q:setText(y)r:setText(0)a.attr_add[n]=y-x s:setVisible(true)t:setVisible(true)else o:setText""p:setText""q:setText""r:setText""s:setVisible(false)t:setVisible(false)end end end
_B(_M,"getSkillDes",6091,"getSkillValue",4143,"playEffect",7469,"playSkillAction",7938)
function getName(a)return g.panelNameConst.awakeGildGoldOkPanel end
_B(_M,"close",2271) end)
_R("game/modules/armGildGold/AwakeGildGoldPanel",function()return function(...) module(...,_SU"tierPromotion.BaseTierPromotionPanel",_PS)
_M=getfenv(1)
AwakeGildUtil=_RM"armGildGold.AwakeGildUtil"
AwakeGildGoldProxy=_RM"armGildGold.AwakeGildGoldProxy"
local _TierUtil=_RU"tierPromotion.BaseTierPromotionUtil"
_TierUtil.configurePanel(_M,_TierUtil.buildTierPanelConfig("gildGold","awake",{
jsonName="UI_jewel_gildGold_main",
})) end end,true)
_R("game/modules/armGildGold/AwakeGildGoldProxy",function(...) module(...,_SC"BaseProxy",_PS)
ArmConst=_RC"ArmConst"
BagConsts=_RM"bag.BagConst.BagConsts"
_B(_M,"ins",951,"ctor",223)
function isAwakeCanEnterGildGold(a,b,c)
local d=b["dbItem"]["gildGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_4272"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_4273")))
end
return false
end
return true
end
function isTreasureCanEnterGildGold(a,b,c)
local d=b["dbItem"]["gildGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_4274"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_4275")))
end
return false
end
return true
end
_B(_M,"armChangeRoute",6538,"awakeChangeRoute",6539,"treasureChangeRoute",6541,"onArmChangeRoute",6511,"onAwakeChangeRoute",6511,"onTreasureChangeRoute",6511)
function awakeAddGift(a,b,c,d)
if(a:isAwakeCanAddGift(b,c)==false)then
return
end
g.network:sendMsg("forge.addNirvanaGoldAwakeGift",function(e,f)
a:onAwakeAddGift(b,c,d)
end,{b.id,c})
end
function onAwakeAddGift(a,b,c,d)
b.gildGoldGifts[c]=(b.gildGoldGifts[c]or 0)+1
local e=g.databaseManager.awakeGildGoldGiftReader:getRowById(c)
b._gildGoldGiftPointUsed=b._gildGoldGiftPointUsed+e.cost[b.gildGoldGifts[c]]
b:updateGildGoldGiftMap()
b:_calculateAttr()
b:_setCalculateFlag()
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
sendNotification(g.noteConst.TRAY_GOLD_GIFT_CHANGE)
if d then
d()
end
end
function isAwakeCanAddGift(a,b,c,d)
local e=g.databaseManager.awakeTrayGoldGiftReader:getRowById(c)
if b.trayGoldGifts[c]and b.trayGoldGifts[c]>=e.level then
return false,lang("translate_3140")
end
if b.trayGold_rank<e.limit then
return false,lang("translate_4258")..e.limit
end
local f=false
for h,i in ipairs(e.gift_limit)do
if b.trayGoldGifts[i]and b.trayGoldGifts[i]>0 then
f=true
end
end
if not f and next(e.gift_limit)then
return false,lang("translate_3142")
end
if b._trayGoldGiftPointUsed<(e.gift_point_limit or 0)then
return false,lang("translate_3143")..e.gift_point_limit
end
for j,k in ipairs(e.limitgift)do
if b.trayGoldGifts[k]and b.trayGoldGifts[k]>0 then
return false,lang("translate_3144")
end
end
local l=e.cost[(b.trayGoldGifts[c]or 0)+1]
if l+b._trayGoldGiftPointUsed>b._trayGoldGiftPoint then
return false,lang("translate_3126")
end
return true
end
_B(_M,"getFormationTrayGoldGiftNum",5666,"getFormationAwakeTrayGoldGiftNum",5673,"getFormationTreasureTrayGoldGiftNum",5677,"getPositionTrayGoldGiftNum",6321)
function sendAwakeToGildGold(a,b,c)
if(a:isAwakeCanToGildGold(b,true)==false)then
return
end
g.network:sendMsg(g.netConst.CS_FORGE_TOGILDGOLDAWAKE,function(d,e)
a:onToGildGold(d,e,b,c)
end,{b.id})
return true
end
function onToGildGold(a,b,c,d,e)
if b=="ok"then
if ArmConst.isArm(d.type)or ArmConst.isAwake(d.type)or ArmConst.isTreasure(d.type)or ArmConst.isPet(d.type)then
local f=d["dbItem"]["gildGold_cost_coin"]
g.mainData.userdata:delCopper(f)
d:gildGoldLevelUp()
end
if(d:isGildGoldMax())then
if d.formationPos then
local h=g.mainData.heroFormationData:updateArmUnionState(d.formationPos)
g.tipsManager:showAttributeChangeTips({["union"]=h,["gap"]=-50})
end
sendNotification(g.noteConst.ARM_TO_GOLD_OK,d)
d:initSuit()
d:setGildGoldGifts(d.gildGoldGifts)
end
if(e)then
e()
end
end
end
function awakeChooseRoute(a,b,c,d)
g.network:sendMsg(g.netConst.CS_FORGE_CHOOSEROUTEAWAKE,function(e,f)
a:onAwakeChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function onAwakeChooseRoute(a,b,c,d,e,f)
if(b=="ok")then
d.gildGoldRoute=e
d:_init()
d:_calculateAttr()
sendNotification(g.noteConst.ARM_TO_GOLD_OK,d)
if f then
f()
end
end
end
function awakeAddGift(a,b,c,d)
if(a:isAwakeCanAddGift(b,c)==false)then
return
end
g.network:sendMsg(g.netConst.CS_FORGE_GIFTAWAKE,function(e,f)
a:onAwakeAddGift(b,c,d)
end,{b.id,c})
end
function isAwakeCanAddGift(a,b,c,d)
local e=g.databaseManager.awakeGildGoldGiftReader:getRowById(c)
if b.gildGoldGifts[c]and b.gildGoldGifts[c]>=e.level then
return false,lang("translate_3140")
end
if b.gildGold_rank<e.limit then
return false,lang("translate_4258")..e.limit
end
local f=false
for h,i in ipairs(e.gift_limit)do
if b.gildGoldGifts[i]and b.gildGoldGifts[i]>0 then
f=true
end
end
if not f and next(e.gift_limit)then
return false,lang("translate_3142")
end
if b._gildGoldGiftPointUsed<(e.gift_point_limit or 0)then
return false,lang("translate_3143")..e.gift_point_limit
end
for j,k in ipairs(e.limitgift)do
if b.gildGoldGifts[k]and b.gildGoldGifts[k]>0 then
return false,lang("translate_3144")
end
end
local l=e.cost[(b.gildGoldGifts[c]or 0)+1]
if l+b._gildGoldGiftPointUsed>b._gildGoldGiftPoint then
return false,lang("translate_3126")
end
return true
end
function onAwakeAddGift(a,b,c,d)
b.gildGoldGifts[c]=(b.gildGoldGifts[c]or 0)+1
local e=g.databaseManager.awakeGildGoldGiftReader:getRowById(c)
b._gildGoldGiftPointUsed=b._gildGoldGiftPointUsed+e.cost[b.gildGoldGifts[c]]
b:updateGildGoldGiftMap()
b:_calculateAttr()
b:_setCalculateFlag()
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
sendNotification(g.noteConst.GILD_GOLD_GIFT_CHANGE)
if d then
d()
end
end
function awakeResetGift(a,b,c)
if(not b.gildGoldRoute or b.gildGoldRoute==0)then
return
end
local d=g.mainData.userdata.currentConfig.gildGold_reset
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then
return false
end
g.network:sendMsg(g.netConst.CS_FORGE_RESETGIFTAWAKE,function(d,e)
a:onAwakeResetGift(b,c)
end,{b.id})
end
_B(_M,"onAwakeResetGift",6629)
function isGiftRedPoint(a,b)
if ArmConst.isArm(b.type)then
if b.gildGoldRoute==0 then
return b:isUpGildGold()
end
for c,d in ipairs(b.dbItem.gildGoldgift[b.gildGoldRoute])do
if a:isArmCanAddGift(b,d)then
return true
end
end
return false
elseif ArmConst.isAwake(b.type)then
if b.gildGoldRoute==0 then
return b:isUpGildGold()
end
for e,f in ipairs(b.dbItem.gildGoldgift[b.gildGoldRoute])do
if a:isAwakeCanAddGift(b,f)then
return true
end
end
return false
elseif ArmConst.isTreasure(b.type)then
if b.gildGoldRoute==0 then
return b:isUpGildGold()
end
for g,h in ipairs(b.dbItem.gildGoldgift[b.gildGoldRoute])do
if a:isTreasureCanAddGift(b,h)then
return true
end
end
return false
elseif ArmConst.isPet(b.type)then
if b.gildGoldRoute==0 then
return b:isUpGildGold()
end
for i,j in ipairs(b.dbItem.gildGoldgift[b.gildGoldRoute])do
if a:isPetCanAddGift(b,j)then
return true
end
end
return false
end
end
function isAwakeCanToGildGold(a,b,c)
local d=b["dbItem"]["gildGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_4272"))
end
return false
end
if b:isGildGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_4276"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_4273")))
end
return false
end
local e=b.gildGold_level_attr_index+1
local f=b.dbItem.gildGold_cost_coin
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f or 0,c)then
return false
end
local h=b.dbItem
local i=h.gildGold_cost_item[1][1]
local j=h.gildGold_cost_num
local k=h.gildGold_cost_item[1][2]
local l=h.gildGold_cost_num
if i then
local m=i
local n=j[e][1]
if n>0 and n>g.mainData.bagData:getNumByTempId(m)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=m})
end
return false
end
end
if k then
local o=k
local p=l[e][2]
if p>0 and p>g.mainData.bagData:getNumByTempId(o)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=o})
end
return false
end
end
return true
end
function getFormationAwakeGildGoldGiftNum(a,b)
local c=g.mainData.heroFormationData:getAllAwakes()
local d=0
for e,f in ipairs(c)do
if f.gildGoldGifts and f.gildGoldGifts[b]and f.gildGoldGifts[b]>0 then
d=d+1
end
end
return d
end
_B(_M,"petChangeRoute",6540)
function petResetGift(a,b,c)
if(not b.gildGoldRoute or b.gildGoldRoute==0)then
return
end
local d=g.mainData.userdata.currentConfig.gildGold_reset
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then
return false
end
g.network:sendMsg(g.netConst.CS_FORGE_RESETGIFTPET,function(d,e)
a:onPetResetGift(b,c)
end,{b.id})
end
_B(_M,"petChooseRoute",5295,"petAddGift",5780,"onPetChangeRoute",6511,"onPetResetGift",6629,"onPetChooseRoute",4830)
function onPetAddGift(a,b,c,d)
b.gildGoldGifts[c]=(b.gildGoldGifts[c]or 0)+1
local e=g.databaseManager.petGildGoldGiftReader:getRowById(c)
b._gildGoldGiftPointUsed=b._gildGoldGiftPointUsed+e.cost[b.gildGoldGifts[c]]
b:updateGildGoldGiftMap()
b:_calculateAttr()
b:_setCalculateFlag()
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
sendNotification(g.noteConst.GILD_GOLD_GIFT_CHANGE)
if d then
d()
end
end
function isPetCanAddGift(a,b,c,d)
local e=g.databaseManager.petGildGoldGiftReader:getRowById(c)
if b.gildGoldGifts[c]and b.gildGoldGifts[c]>=e.level then
return false,lang("translate_3140")
end
if b.gildGold_rank<e.limit then
return false,lang("translate_4258")..e.limit
end
local f=false
for h,i in ipairs(e.gift_limit)do
if b.gildGoldGifts[i]and b.gildGoldGifts[i]>0 then
f=true
end
end
if not f and next(e.gift_limit)then
return false,lang("translate_3142")
end
if b._gildGoldGiftPointUsed<(e.gift_point_limit or 0)then
return false,lang("translate_3143")..e.gift_point_limit
end
for j,k in ipairs(e.limitgift)do
if b.gildGoldGifts[k]and b.gildGoldGifts[k]>0 then
return false,lang("translate_3144")
end
end
local l=e.cost[(b.gildGoldGifts[c]or 0)+1]
if l+b._gildGoldGiftPointUsed>b._gildGoldGiftPoint then
return false,lang("translate_3126")
end
return true
end
function getFormationPetGildGoldGiftNum(a,b)
local c=0
local d=g.mainData.heroFormationData:getAllPets()
for e,f in ipairs(d)do
if f.gildGoldGifts and f.gildGoldGifts[b]and f.gildGoldGifts[b]>0 then
c=c+1
end
end
return c
end
function sendPetToGildGold(a,b,c)
if(a:isPetCanToGildGold(b,true)==false)then
return
end
g.network:sendMsg(g.netConst.CS_FORGE_TOGILDGOLDPET,function(d,e)
a:onToGildGold(d,e,b,c)
end,{b.id})
return true
end
function isPetCanToGildGold(a,b,c)
local d=b["dbItem"]["gildGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_4314"))
end
return false
end
if b:isGildGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_4315"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_4316")))
end
return false
end
local e=g.mainData.userdata.currentConfig.pet_gildGold_limit
if(b.reinforce_level<e)then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_4317"),e))
end
return false
end
local f=b.gildGold_level_attr_index+1
local h=b.dbItem.gildGold_cost_coin
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,h or 0,c)then
return false
end
local i=b.dbItem
local j=i.gildGold_cost_item
local k=i.gildGold_cost_num
local l=i.gildGold_cost_item2
local m=i.gildGold_cost_item2
if j then
local n=j
local o=k[f]
if o>0 and o>g.mainData.bagData:getNumByTempId(n)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=n})
end
return false
end
end
if l then
local p=l[f][1]
local q=m[f][2]
if q>0 and g.itemFactory:getItemTypeByTid(p)~=g.itemConsts.ITEM_TYPE_PET and
q>g.mainData.bagData:getNumByTempId(p)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=p})
end
return false
elseif q>0 and g.itemFactory:getItemTypeByTid(p)==g.itemConsts.ITEM_TYPE_PET and
q>require("game.modules.pet.PetProxy"):ins():getPetItemMaterialNum(p,b)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=p})
end
return false
end
end
return true
end
function isPetCanEnterGildGold(a,b,c)
local d=b["dbItem"]["gildGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_4314"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_4316")))
end
return false
end
return true
end
function isTreasureCanToGildGold(a,b,c)
local d=b["dbItem"]["gildGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_4274"))
end
return false
end
if b:isGildGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_4352"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_4275")))
end
return false
end
local e=b.gildGold_level_attr_index+1
local f=b.dbItem.gildGold_cost_coin
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f or 0,c)then
return false
end
local h=b.dbItem
local i=h.gildGold_cost_item[1][1]
local j=h.gildGold_cost_num
local k=h.gildGold_cost_item[1][2]
local l=h.gildGold_cost_num
if i then
local m=i
local n=j[e][1]
if n>0 and n>g.mainData.bagData:getNumByTempId(m)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=m})
end
return false
end
end
if k then
local o=k
local p=l[e][2]
if p>0 and p>g.mainData.bagData:getNumByTempId(o)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=o})
end
return false
end
end
return true
end
function treasureResetGift(a,b,c)
if(not b.gildGoldRoute or b.gildGoldRoute==0)then
return
end
local d=g.mainData.userdata.currentConfig.gildGold_reset
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then
return false
end
g.network:sendMsg(g.netConst.CS_FORGE_RESETGIFTTREASURE,function(d,e)
a:onTreasureResetGift(b,c)
end,{b.id})
end
_B(_M,"onTreasureResetGift",6629,"treasureChooseRoute",5296,"onTreasureChooseRoute",4830)
function isTreasureCanAddGift(a,b,c,d)
local e=g.databaseManager.treasureGildGoldGiftReader:getRowById(c)
if b.gildGoldGifts[c]and b.gildGoldGifts[c]>=e.level then
return false,lang("translate_3140")
end
if b.gildGold_rank<e.limit then
return false,lang("translate_4258")..e.limit
end
local f=false
for h,i in ipairs(e.gift_limit)do
if b.gildGoldGifts[i]and b.gildGoldGifts[i]>0 then
f=true
end
end
if not f and next(e.gift_limit)then
return false,lang("translate_3142")
end
if b._gildGoldGiftPointUsed<(e.gift_point_limit or 0)then
return false,lang("translate_3143")..e.gift_point_limit
end
for j,k in ipairs(e.limitgift)do
if b.gildGoldGifts[k]and b.gildGoldGifts[k]>0 then
return false,lang("translate_3144")
end
end
local l=e.cost[(b.gildGoldGifts[c]or 0)+1]
if l+b._gildGoldGiftPointUsed>b._gildGoldGiftPoint then
return false,lang("translate_3126")
end
return true
end
_B(_M,"treasureAddGift",5781)
function onTreasureAddGift(a,b,c,d)
b.gildGoldGifts[c]=(b.gildGoldGifts[c]or 0)+1
local e=g.databaseManager.treasureGildGoldGiftReader:getRowById(c)
b._gildGoldGiftPointUsed=b._gildGoldGiftPointUsed+e.cost[b.gildGoldGifts[c]]
b:updateGildGoldGiftMap()
b:_calculateAttr()
b:_setCalculateFlag()
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
sendNotification(g.noteConst.GILD_GOLD_GIFT_CHANGE)
if d then
d()
end
end
function getFormationTreasureGildGoldGiftNum(a,b)
local c=g.mainData.heroFormationData:getAllTreasures()
local d=0
for e,f in ipairs(c)do
if f.gildGoldGifts and f.gildGoldGifts[b]and f.gildGoldGifts[b]>0 then
d=d+1
end
end
return d
end
function sendTreasureToGildGold(a,b,c)
if(a:isTreasureCanToGildGold(b,true)==false)then
return
end
g.network:sendMsg(g.netConst.CS_FORGE_TOGILDGOLDTREASURE,function(d,e)
a:onToGildGold(d,e,b,c)
end,{b.id})
return true
end
function isArmCanEnterGildGold(a,b,c)
local d=b["dbItem"]["gildGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_4270"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_4271")))
end
return false
end
local e=g.mainData.userdata.currentConfig.arm_gildGold_limit2
if b.progress_level<e then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_4436"),e))
end
return false
end
local f=g.mainData.userdata.currentConfig.arm_gildGold_limit
if b.reinforce_level<f then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_4437"),f))
end
return false
end
return true
end
function isArmCanToGildGold(a,b,c)
local d=b["dbItem"]["gildGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_4270"))
end
return false
end
if b:isGildGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_4438"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_4271")))
end
return false
end
local e=g.mainData.userdata.currentConfig.arm_gildGold_limit2
if b.progress_level<e then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_4436"),e))
end
return false
end
local f=g.mainData.userdata.currentConfig.arm_gildGold_limit
if b.reinforce_level<f then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_4437"),f))
end
return false
end
local h=b.gildGold_level_attr_index+1
local i=b.dbItem.gildGold_cost_coin
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,i or 0,c)then
return false
end
local j=b.dbItem
local k=j.gildGold_cost_item[1][1]
local l=j.gildGold_cost_num
local m=j.gildGold_cost_item[1][2]
local n=j.gildGold_cost_num
if k then
local o=k
local p=l[h][1]
if p>0 and p>g.mainData.bagData:getNumByTempId(o)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=o})
end
return false
end
end
if m then
local q=m
local r=n[h][2]
if r>0 and r>g.mainData.bagData:getNumByTempId(q)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=q})
end
return false
end
end
return true
end
function armResetGift(a,b,c)
if(not b.gildGoldRoute or b.gildGoldRoute==0)then
return
end
local d=g.mainData.userdata.currentConfig.gildGold_reset
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then
return false
end
g.network:sendMsg(g.netConst.CS_FORGE_RESETGIFTARM,function(d,e)
a:onArmResetGift(b,c)
end,{b.id})
end
_B(_M,"onArmResetGift",6629,"armChooseRoute",5294,"onArmChooseRoute",4830)
function isArmCanAddGift(a,b,c,d)
local e=g.databaseManager.armGildGoldGiftReader:getRowById(c)
if b.gildGoldGifts[c]and b.gildGoldGifts[c]>=e.level then
return false,lang("translate_3140")
end
if b.gildGold_rank<e.limit then
return false,lang("translate_4258")..e.limit
end
local f=false
for h,i in ipairs(e.gift_limit)do
if b.gildGoldGifts[i]and b.gildGoldGifts[i]>0 then
f=true
end
end
if not f and next(e.gift_limit)then
return false,lang("translate_3142")
end
if b._gildGoldGiftPointUsed<(e.gift_point_limit or 0)then
return false,lang("translate_3143")..e.gift_point_limit
end
for j,k in ipairs(e.limitgift)do
if b.gildGoldGifts[k]and b.gildGoldGifts[k]>0 then
return false,lang("translate_3144")
end
end
local l=e.cost[(b.gildGoldGifts[c]or 0)+1]
if l+b._gildGoldGiftPointUsed>b._gildGoldGiftPoint then
return false,lang("translate_3126")
end
return true
end
_B(_M,"armAddGift",5779)
function onArmAddGift(a,b,c,d)
b.gildGoldGifts[c]=(b.gildGoldGifts[c]or 0)+1
local e=g.databaseManager.armGildGoldGiftReader:getRowById(c)
b._gildGoldGiftPointUsed=b._gildGoldGiftPointUsed+e.cost[b.gildGoldGifts[c]]
b:updateGildGoldGiftMap()
b:_calculateAttr()
b:_setCalculateFlag()
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
sendNotification(g.noteConst.GILD_GOLD_GIFT_CHANGE)
if d then
d()
end
end
function getFormationArmGildGoldGiftNum(a,b)
local c=g.mainData.heroFormationData:getAllArms()
local d=0
for e,f in ipairs(c)do
if f.gildGoldGifts and f.gildGoldGifts[b]and f.gildGoldGifts[b]>0 then
d=d+1
end
end
return d
end
function sendArmToGildGold(a,b,c)
if(a:isArmCanToGildGold(b,true)==false)then
return
end
g.network:sendMsg(g.netConst.CS_FORGE_TOGILDGOLDARM,function(d,e)
a:onToGildGold(d,e,b,c)
end,{b.id})
return true
end
_B(_M,"getPetItemMaterialNum",7253) end)
_R("game/modules/armGildGold/AwakeGildGoldRoutePanel",function(...) module(...,_SU"BasePanel",_PS)
AwakeGildGoldProxy=_RM"armGildGold.AwakeGildGoldProxy"
_B(_M,"dispose",224,"ctor",4574)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_jewel_gildGold_giftintro")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:updateUI()
end
function createEventTable(a)
local b={}
b["Button_atk"]=function()
if a.arm.gildGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.awakeGildGoldChangeRoutePanel,{a.arm,1,function()
a.proxy:awakeChooseRoute(a.arm,1,function()
g.moduleManager.open(g.panelNameConst.awakeGildGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_def"]=function()
if a.arm.gildGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.awakeGildGoldChangeRoutePanel,{a.arm,2,function()
a.proxy:awakeChooseRoute(a.arm,2,function()
g.moduleManager.open(g.panelNameConst.awakeGildGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_nor"]=function()
if a.arm.gildGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.awakeGildGoldChangeRoutePanel,{a.arm,3,function()
a.proxy:awakeChooseRoute(a.arm,3,function()
g.moduleManager.open(g.panelNameConst.awakeGildGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_atkview"]=function()
if a.arm.gildGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.awakeGildGoldGiftPanel,{a.arm,1})
end
end
b["Button_defview"]=function()
if a.arm.gildGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.awakeGildGoldGiftPanel,{a.arm,2})
end
end
b["Button_norview"]=function()
if a.arm.gildGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.awakeGildGoldGiftPanel,{a.arm,3})
end
end
return b
end
_B(_M,"createTabSound",6062,"updateUI",2)
function getName(a)return g.panelNameConst.awakeGildGoldRoutePanel end end)
_R("game/modules/armGildGold/AwakeGildUtil",function(...) module(...,seeall("lib.Class"),_PS)ArmConst=_RC"ArmConst"
function getAttr(a,b,c,d)
local e=b["dbItem"]
local f={}
local h=b["type"]
if ArmConst.isAwake(h)then
local i=g.mainData.userdata.currentConfig["jewel_gildGold_number"]
if c==i[1]then
d=0
end
local j=c*(i[2])+d
for k=1,j do
local l=k
local m=g.databaseManager.awakeGildGoldUpReader:getRowById(l)
local n=m["gildGold_atts"]or{}
for o,p in pairs(n)do
a:_addValue(p[1],p[2],f)
end
local q=m["gildGold_all_atts"]or{}
for r,s in pairs(q)do
a:_addValue(s[1],s[2],f)
end
end
elseif ArmConst.isTreasure(h)then
local t=g.mainData.userdata.currentConfig["treasure_gildGold_number"]
if c==t[1]then
d=0
end
local u=c*(t[2])+d
for v=1,u do
local w=v
local x=g.databaseManager.treasureGildGoldUpReader:getRowById(w)
local y=x["gildGold_atts"]or{}
for z,A in pairs(y)do
a:_addValue(A[1],A[2],f)
end
local B=x["gildGold_all_atts"]or{}
for C,D in pairs(B)do
a:_addValue(D[1],D[2],f)
end
end
elseif ArmConst.isPet(h)then
local E=g.mainData.userdata.currentConfig["pet_gildGold_number"]
if c==E[1]then
d=0
end
local F=c*(E[2])+d
local G=b.route or 0
for H=1,F do
local I=H
local J=g.databaseManager.petGildGoldUpReader:getRowById(I)
local K=J["gildGold_atts"]or{}
for L,M in pairs(K)do
a:_addValue(M[1],M[2],f)
end
local N=J["gildGold_all_atts"]or{}
for O,P in pairs(N)do
a:_addValue(P[1],P[2],f)
end
end
elseif ArmConst.isArm(h)then
local Q=g.mainData.userdata.currentConfig["arm_gildGold_number"]
if c==Q[1]then
d=0
end
local R=c*(Q[2])+d
for S=1,R do
local T=S
local U=g.databaseManager.armGildGoldUpReader:getRowById(T)
local V=U["gildGold_atts"]or{}
for W,X in pairs(V)do
a:_addValue(X[1],X[2],f)
end
local Y=U["gildGold_all_atts"]or{}
for Z,aa in pairs(Y)do
a:_addValue(aa[1],aa[2],f)
end
end
elseif ArmConst.isGodArm(h)then
local ab=g.mainData.userdata.currentConfig["godarm_gildGold_number"]
if c==ab[1]then
d=0
end
local ac=c*(ab[2])+d
for ad=1,ac do
local ae=ad
local af=g.databaseManager.godArmGildGoldUpReader:getRowById(ae)
local ag=af["gildGold_atts"]or{}
for ah,ai in pairs(ag)do
a:_addValue(ai[1],ai[2],f)
end
local aj=af["gildGold_all_atts"]or{}
for ak,al in pairs(aj)do
a:_addValue(al[1],al[2],f)
end
end
end
local am={}
for an,ao in pairs(f)do
f[an]=math.floor(ao)
local ap={}
ap[1]=an
ap[2]=math.floor(ao)
table.insert(am,ap)
end
local aq=function(a,b)
return a[1]<=b[1]
end
table.sort(am,aq)
return am,f
end
_B(_M,"_addValue",2891) end)
_R("game/modules/armGildGold/PetGildGoldGiftDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
AwakeGildGoldProxy=_RM"armGildGold.AwakeGildGoldProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",6036,"initLayout",8079,"createEventTable",7106,"createTabSound",1979)
function updateUI(a,b)
local c=g.databaseManager.petGildGoldGiftReader:getRowById(a.gift)
a.imageIcon:loadTexture(string.format("%spetTrayGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.gildGoldGifts[a.gift]or 0
a.labelLevel:setText(d.."/"..c.level)
a.labelName:setText(c.name)
local e,f=a.proxy:isPetCanAddGift(a.arm,a.gift)
a.labelTips:setText(f~=lang("translate_3126")and f or"")
a.labelCost:setText((e or f==lang("translate_3126"))and lang("translate_3127")..c.cost[d+1]or"")
a:updateGift(b)
a:updateLimit()
end
function updateGift(a,b)
local c=g.databaseManager.petGildGoldGiftReader:getRowById(a.gift)
local d=a.arm.gildGoldGifts[a.gift]or 0
if not a.giftItem then
a.giftItem={}
for e,f in ipairs(c.giftid)do
local h=g.baseJsonUI:new("UI_pet_gildGold_gift_skill_cell")
table.insert(a.giftItem,h)
a.listView:pushBackCustomItem(h)
end
end
local i=#c.giftid
for j,k in ipairs(c.giftid)do
local l=a.giftItem[j]:getUIByName("Label_des")
local m=g.databaseManager.herogiftReader:getRowById(k)
l:setText(m.des..(i>1 and lang("translate_3128")..lang("number_"..j)..")"or""))
if j==d then
l:setColor(ccc3(0x42,0xcd,0x46))
else
l:setColor(ccc3(0x64,0x3d,0x27))
end
end
local n=0
if d==2 then
n=55
elseif d>2 then
n=100
end
if b then
g.uiEffectUtil:delayDoCallback(a.listView,0,function()
a.listView:jumpToPercentVertical(n)
end)
else
a.listView:jumpToPercentVertical(n)
end
end
function updateLimit(a)
local b=g.databaseManager.petGildGoldGiftReader:getRowById(a.gift)
local c=b.max_time
if not c then
a.labelLimit:setVisible(false)
a.labelLimitNum:setVisible(false)
return
end
local d=a.proxy:getFormationPetGildGoldGiftNum(a.gift)
a.labelLimitNum:setText(d.."/"..c)
if d>c then
a.labelLimitNum:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimitNum:setColor(ccc3(0x2f,0xf1,0x35))
end
end
function updateLimit1(a)
local b=g.databaseManager.petGildGoldGiftReader:getRowById(a.gift)
local c=b.general_max_limit
if not c then
a.labelLimit1:setVisible(false)
a.labelLimit1Num:setVisible(false)
return
end
local d=a.proxy:getPositionColorGoldGiftNum(a.arm,a.gift)
a.labelLimit1Num:setText(d.."/"..c)
if d>c then
a.labelLimit1Num:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimit1Num:setColor(ccc3(0x2f,0xf1,0x35))
end
end
function getName(a)return g.panelNameConst.petGildGoldGiftDetailPanel end end)
_R("game/modules/armGildGold/PetGildGoldGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
AwakeGildGoldProxy=_RM"armGildGold.AwakeGildGoldProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",6409)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_pet_gildGold_gift")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_85")
a.labelPoint=a.panel:getUIByName("Label_giftpoint")
a.panel:getUIByName("Panel_top"):setTouchEnabled(false)
a.panelGift=g.baseJsonUI:new("UI_pet_gildGold_gift_cell")
a.listView:pushBackCustomItem(a.panelGift)
g.util.addLabelStroke(a.labelPoint,ccc3(0x9e,0x29,0x1b))
for b=1,17 do
a["skillIcon"..b]=a.panelGift:getUIByName("Image_skill"..b.."icon")
a["skillIcon"..b]:setTouchEnabled(true)
a["lbSkillLv"..b]=a.panelGift:getUIByName("Label_skill"..b)
g.util.addLabelStroke(a["lbSkillLv"..b])
end
a.panel:addEvent(a:createEventTable1())
a.panel:addTouchBeginSoundMap(a:createTabSound1())
a.panelGift:addEvent(a:createEventTable2())
a.panelGift:addTouchBeginSoundMap(a:createTabSound2())
a:updateUI()
end
_B(_M,"createEventTable1",5654,"createTabSound1",4368,"createEventTable2",4112,"createTabSound2",3611)
function resetGift(a)
if a.preview then return end
g.moduleManager.open(g.panelNameConst.awakeGildGoldChangeRoutePanel,{a.arm,nil,function()
a.proxy:petResetGift(a.arm,function()
AudioEngine.playEffectByID(428)
g.alertSuspend:showAlert(lang("dota_reset_ok"))
FormationTipUtil:showFcTip()
a:close()
end)
end})
end
function onIcon(a,b)
g.moduleManager.open(g.panelNameConst.petGildGoldGiftDetailPanel,{a.arm,a.indexTab[b],a.preview,function()
a:updateUI()
end})
end
function updateUI(a)
a.labelPoint:setText(lang("translate_3129")..(a.arm._gildGoldGiftPoint-a.arm._gildGoldGiftPointUsed))
for b=1,17 do
local c=g.databaseManager.petGildGoldGiftReader:getRowById(a.indexTab[b])
a["skillIcon"..b]:loadTexture(string.format("%spetTrayGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.gildGoldGifts[a.indexTab[b]]or 0
a["lbSkillLv"..b]:setText(d.."/"..c.level)
g.util:shader(a["skillIcon"..b],(d>0 or a.proxy:isAwakeCanAddGift(a.arm,a.indexTab[b]))and 0 or 1,true)
end
end
function getName(a)return g.panelNameConst.petGildGoldGiftPanel end end)
_R("game/modules/armGildGold/PetGildGoldPanel",function()return function(...) module(...,_SU"tierPromotion.BaseTierPromotionPanel",_PS)
_M=getfenv(1)
AwakeGildUtil=_RM"armGildGold.AwakeGildUtil"
AwakeGildGoldProxy=_RM"armGildGold.AwakeGildGoldProxy"
local _TierUtil=_RU"tierPromotion.BaseTierPromotionUtil"
_TierUtil.configurePanel(_M,_TierUtil.buildTierPanelConfig("gildGold","pet",{
jsonName="UI_pet_gildGold_main",
})) end end,true)
_R("game/modules/armGildGold/PetGildGoldRoutePanel",function(...) module(...,_SU"BasePanel",_PS)
AwakeGildGoldProxy=_RM"armGildGold.AwakeGildGoldProxy"
_B(_M,"dispose",224,"ctor",4574)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_pet_gildGold_giftintro")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:updateUI()
end
function createEventTable(a)
local b={}
b["Button_atk"]=function()
if a.arm.gildGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.awakeGildGoldChangeRoutePanel,{a.arm,1,function()
a.proxy:petChooseRoute(a.arm,1,function()
g.moduleManager.open(g.panelNameConst.petGildGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_def"]=function()
if a.arm.gildGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.awakeGildGoldChangeRoutePanel,{a.arm,2,function()
a.proxy:petChooseRoute(a.arm,2,function()
g.moduleManager.open(g.panelNameConst.petGildGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_nor"]=function()
if a.arm.gildGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.awakeGildGoldChangeRoutePanel,{a.arm,3,function()
a.proxy:petChooseRoute(a.arm,3,function()
g.moduleManager.open(g.panelNameConst.petGildGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_atkview"]=function()
if a.arm.gildGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.petGildGoldGiftPanel,{a.arm,1})
end
end
b["Button_defview"]=function()
if a.arm.gildGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.petGildGoldGiftPanel,{a.arm,2})
end
end
b["Button_norview"]=function()
if a.arm.gildGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.petGildGoldGiftPanel,{a.arm,3})
end
end
return b
end
_B(_M,"createTabSound",6062,"updateUI",2)
function getName(a)return g.panelNameConst.petGildGoldRoutePanel end end)
_R("game/modules/armGildGold/TreasureGildGoldGiftDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
AwakeGildGoldProxy=_RM"armGildGold.AwakeGildGoldProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",6036)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_treasure_gildGold_gift_skill")
a:addWidget(a.panel)
a.labelName=a.panel:getUIByName("Label_skillname")
a.labelTips=a.panel:getUIByName("Label_tips")
a.labelLevel=a.panel:getUIByName("Label_skill")
a.listView=a.panel:getUIByName("ListView_des")
a.imageIcon=a.panel:getUIByName("Image_skillicon")
a.labelCost=a.panel:getUIByName("Label_cost")
a.labelLimit=a.panel:getUIByName("Label_active_limit")
a.labelLimitNum=a.panel:getUIByName("Label_limitnum")
g.util.addLabelStroke(a.labelName,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelTips,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelLevel,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelCost,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelLimit,ccc3(0x9e,0x29,0x1b))
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:updateUI(true)
end
_B(_M,"createEventTable",7107,"createTabSound",1979)
function updateUI(a,b)
local c=g.databaseManager.treasureGildGoldGiftReader:getRowById(a.gift)
a.imageIcon:loadTexture(string.format("%streasureGildGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.gildGoldGifts[a.gift]or 0
a.labelLevel:setText(d.."/"..c.level)
a.labelName:setText(c.name)
local e,f=a.proxy:isTreasureCanAddGift(a.arm,a.gift)
a.labelTips:setText(f~=lang("translate_3126")and f or"")
a.labelCost:setText((e or f==lang("translate_3126"))and lang("translate_3127")..c.cost[d+1]or"")
a:updateGift(b)
a:updateLimit()
end
function updateGift(a,b)
local c=g.databaseManager.treasureGildGoldGiftReader:getRowById(a.gift)
local d=a.arm.gildGoldGifts[a.gift]or 0
if not a.giftItem then
a.giftItem={}
for e,f in ipairs(c.giftid)do
local h=g.baseJsonUI:new("UI_treasure_gildGold_gift_skill_cell")
table.insert(a.giftItem,h)
a.listView:pushBackCustomItem(h)
end
end
local i=#c.giftid
for j,k in ipairs(c.giftid)do
local l=a.giftItem[j]:getUIByName("Label_des")
local m=g.databaseManager.herogiftReader:getRowById(k)
l:setText(m.des..(i>1 and lang("translate_3128")..lang("number_"..j)..")"or""))
if j==d then
l:setColor(ccc3(0x42,0xcd,0x46))
else
l:setColor(ccc3(0x64,0x3d,0x27))
end
end
local n=0
if d==2 then
n=55
elseif d>2 then
n=100
end
if b then
g.uiEffectUtil:delayDoCallback(a.listView,0,function()
a.listView:jumpToPercentVertical(n)
end)
else
a.listView:jumpToPercentVertical(n)
end
end
function updateLimit(a)
local b=g.databaseManager.treasureGildGoldGiftReader:getRowById(a.gift)
local c=b.max_time
if not c then
a.labelLimit:setVisible(false)
a.labelLimitNum:setVisible(false)
return
end
local d=a.proxy:getFormationTreasureGildGoldGiftNum(a.gift)
a.labelLimitNum:setText(d.."/"..c)
if d>c then
a.labelLimitNum:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimitNum:setColor(ccc3(0x2f,0xf1,0x35))
end
end
function updateLimit1(a)
local b=g.databaseManager.treasureGildGoldGiftReader:getRowById(a.gift)
local c=b.general_max_limit
if not c then
a.labelLimit1:setVisible(false)
a.labelLimit1Num:setVisible(false)
return
end
local d=a.proxy:getPositionColorGoldGiftNum(a.arm,a.gift)
a.labelLimit1Num:setText(d.."/"..c)
if d>c then
a.labelLimit1Num:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimit1Num:setColor(ccc3(0x2f,0xf1,0x35))
end
end
function getName(a)return g.panelNameConst.treasureGildGoldGiftDetailPanel end end)
_R("game/modules/armGildGold/TreasureGildGoldGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
AwakeGildGoldProxy=_RM"armGildGold.AwakeGildGoldProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",6409)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_treasure_gildGold_gift")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_85")
a.labelPoint=a.panel:getUIByName("Label_giftpoint")
a.panel:getUIByName("Panel_top"):setTouchEnabled(false)
a.panelGift=g.baseJsonUI:new("UI_pet_gildGold_gift_cell")
a.listView:pushBackCustomItem(a.panelGift)
g.util.addLabelStroke(a.labelPoint,ccc3(0x9e,0x29,0x1b))
for b=1,17 do
a["skillIcon"..b]=a.panelGift:getUIByName("Image_skill"..b.."icon")
a["skillIcon"..b]:setTouchEnabled(true)
a["lbSkillLv"..b]=a.panelGift:getUIByName("Label_skill"..b)
g.util.addLabelStroke(a["lbSkillLv"..b])
end
a.panel:addEvent(a:createEventTable1())
a.panel:addTouchBeginSoundMap(a:createTabSound1())
a.panelGift:addEvent(a:createEventTable2())
a.panelGift:addTouchBeginSoundMap(a:createTabSound2())
a:updateUI()
end
_B(_M,"createEventTable1",5654,"createTabSound1",4368,"createEventTable2",4112,"createTabSound2",3611)
function resetGift(a)
if a.preview then return end
g.moduleManager.open(g.panelNameConst.awakeGildGoldChangeRoutePanel,{a.arm,nil,function()
a.proxy:treasureResetGift(a.arm,function()
AudioEngine.playEffectByID(428)
g.alertSuspend:showAlert(lang("dota_reset_ok"))
FormationTipUtil:showFcTip()
a:close()
end)
end})
end
function onIcon(a,b)
g.moduleManager.open(g.panelNameConst.treasureGildGoldGiftDetailPanel,{a.arm,a.indexTab[b],a.preview,function()
a:updateUI()
end})
end
function updateUI(a)
a.labelPoint:setText(lang("translate_3129")..(a.arm._gildGoldGiftPoint-a.arm._gildGoldGiftPointUsed))
for b=1,17 do
local c=g.databaseManager.treasureGildGoldGiftReader:getRowById(a.indexTab[b])
a["skillIcon"..b]:loadTexture(string.format("%streasureGildGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.gildGoldGifts[a.indexTab[b]]or 0
a["lbSkillLv"..b]:setText(d.."/"..c.level)
g.util:shader(a["skillIcon"..b],(d>0 or a.proxy:isAwakeCanAddGift(a.arm,a.indexTab[b]))and 0 or 1,true)
end
end
function getName(a)return g.panelNameConst.treasureGildGoldGiftPanel end end)
_R("game/modules/armGildGold/TreasureGildGoldPanel",function()return function(...) module(...,_SU"tierPromotion.BaseTierPromotionPanel",_PS)
_M=getfenv(1)
AwakeGildUtil=_RM"armGildGold.AwakeGildUtil"
AwakeGildGoldProxy=_RM"armGildGold.AwakeGildGoldProxy"
local _TierUtil=_RU"tierPromotion.BaseTierPromotionUtil"
_TierUtil.configurePanel(_M,_TierUtil.buildTierPanelConfig("gildGold","treasure",{
jsonName="UI_treasure_gildGold_main",
armBgAnchor={0,0.2},
})) end end,true)
_R("game/modules/armGildGold/TreasureGildGoldRoutePanel",function(...) module(...,_SU"BasePanel",_PS)
AwakeGildGoldProxy=_RM"armGildGold.AwakeGildGoldProxy"
_B(_M,"dispose",224,"ctor",4574)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_treasure_gildGold_giftintro")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:updateUI()
end
function createEventTable(a)
local b={}
b["Button_atk"]=function()
if a.arm.gildGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.awakeGildGoldChangeRoutePanel,{a.arm,1,function()
a.proxy:treasureChooseRoute(a.arm,1,function()
g.moduleManager.open(g.panelNameConst.treasureGildGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_def"]=function()
if a.arm.gildGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.awakeGildGoldChangeRoutePanel,{a.arm,2,function()
a.proxy:treasureChooseRoute(a.arm,2,function()
g.moduleManager.open(g.panelNameConst.treasureGildGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_nor"]=function()
if a.arm.gildGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.awakeGildGoldChangeRoutePanel,{a.arm,3,function()
a.proxy:treasureChooseRoute(a.arm,3,function()
g.moduleManager.open(g.panelNameConst.treasureGildGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_atkview"]=function()
if a.arm.gildGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.treasureGildGoldGiftPanel,{a.arm,1})
end
end
b["Button_defview"]=function()
if a.arm.gildGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.treasureGildGoldGiftPanel,{a.arm,2})
end
end
b["Button_norview"]=function()
if a.arm.gildGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.treasureGildGoldGiftPanel,{a.arm,3})
end
end
return b
end
_B(_M,"createTabSound",6062,"updateUI",2)
function getName(a)return g.panelNameConst.treasureGildGoldRoutePanel end end)
_R("game/modules/armGildGold/component/ArmGildGoldAttrItemAttr",function(...) module(...,_SU"BaseUI",_PS)
AwakeGildUtil=_RM"armGildGold.AwakeGildUtil"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_jewel_gildGold_attr")
a.panel:getUIByName("Image_title1"):setVisible(false)
a.panel:getUIByName("Image_deco3"):setVisible(false)
a.panel:getUIByName("Image_deco4"):setVisible(false)
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
function setData(a,b)
local c=a.panel:getSize()
a.data=b
a.panel:getUIByName("Label_layer_before"):setText(string.format(lang("translate_1776"),b["rank"]-1))
a.panel:getUIByName("Label_layer_after"):setText(string.format(lang("translate_1776"),b["rank"]))
local d,e=AwakeGildUtil:getAttr(b.arm,b["rank"]-1,0)
local f=AwakeGildUtil:getAttr(b.arm,b["rank"],0)
for h=1,5 do
local i=f[h]
local j=a.panel:getUIByName("Image_jiantou"..h+2)
local k=a.panel:getUIByName("Label_attr_name"..h)
local l=a.panel:getUIByName("Label_attr_before"..h)
local m=a.panel:getUIByName("Label_attr_after"..h)
if i then
local n=i[1]
local o=i[2]
local p
if n==9999999 then
p=lang("translate_3134")
a.panel:getUIByName("Image_title1"):setVisible(true)
a.panel:getUIByName("Image_deco3"):setVisible(true)
a.panel:getUIByName("Image_deco4"):setVisible(true)
else
p=g.databaseManager.affixReader:getName(n)
end
k:setText(p)
l:setText(e[n]or 0)
m:setText(o)
j:setVisible(true)
else
k:setText("")
l:setText("")
m:setText("")
j:setVisible(false)
end
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/armGildGold/component/ArmGildGoldAttrItemCost",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152,"initLayout",6961,"setData",8144,"createInstance",239) end)
_R("game/modules/armGildGold/component/ArmGildGoldSuitTipsAttrItem",function(...) module(...,_SU"BaseUI",_PS)
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
_labelHeight=30
_titleHeight=30
_bottomHeight=0
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_arm_gildGold_suit")
a.panel_title=a.panel:getUIByName("Panel_4")
a:addChild(a.panel)
end
function setDataTips(a,b)
local c=0
for d,e in pairs(b)do
for f,h in pairs(e)do
local i=0
for j,k in pairs(h[1])do
i=i+1
end
for l,m in pairs(h[2])do
i=i+1
end
c=c+math.ceil((i)/2)+1
end
end
local n=c*_labelHeight+_titleHeight+_bottomHeight
local o=n-a.panel_title:getSize().height+10
a.panel_title:setPositionY(o)
a:setSize(CCSizeMake(a.panel:getSize().width,n))
a.panel:setSize(CCSizeMake(a.panel:getSize().width,n))
local p=o
for q,r in pairs(b)do
for s,t in ipairsByKey(r)do
local u=g.databaseManager.suitReader:getRowById(q)
local v=u.name..s..lang("translate_648")
local w=1
local x=Label:create()
x:setFontSize(22)
x:setColor(ccc3(0x2f,0xf1,0x35))
x:setAnchorPoint(ccp(0,0))
x:setSize(CCSizeMake(390,30))
x:setPosition(ccp(0,p-_labelHeight*w))
x:setText(v)
a:addChild(x)
for y=1,2 do
for z,A in ipairs(t[y])do
local B=Label:create()
B:setFontSize(22)
B:setColor(ccc3(0x2f,0xf1,0x35))
B:setAnchorPoint(ccp(0,0))
B:setSize(CCSizeMake(390,30))
v=(y==2 and lang("translate_1060")or"")..g.databaseManager.affixReader:getRowById(A[1])["display_name"]..": +"..g.databaseManager.affixReader:getShowValue(A[1],A[2]).."   "
B:setPosition(ccp((w+1)%2*200+30,p-_labelHeight*math.ceil((w)/2+1)))
B:setText(v)
a:addChild(B)
w=w+1
end
end
p=p-_labelHeight*math.ceil((w+1)/2)
end
end
end
_B(_M,"setDataPreview",8399)
function setDataInfo(a,b,c,d)
local e=g.databaseManager.suitReader:getRowById(d).name
local f=0
for h,i in pairs(b)do
local j=1
for k,l in pairs(i)do
j=j+1
end
f=f+j
end
local m=f*_labelHeight+_titleHeight+_bottomHeight
local n=m-a.panel_title:getSize().height+10
a.panel_title:setPositionY(n)
a:setSize(CCSizeMake(a.panel:getSize().width,m))
a.panel:setSize(CCSizeMake(a.panel:getSize().width,m))
local o=n
for p,q in ipairsByKey(b)do
local r=e..p..lang("translate_648")
local s=1
local t=Label:create()
t:setFontSize(22)
t:setColor(ccc3(0xce,0xba,0xad))
t:setAnchorPoint(ccp(0,0))
t:setSize(CCSizeMake(390,30))
t:setPosition(ccp(20,o-_labelHeight*1))
t:setText(r)
a:addChild(t)
local u
if type(c)=="number"then
u=c>=p
else
u=c[p]
end
if u then
t:setColor(ccc3(0x42,0xcd,0x46))
else
t:setColor(ccc3(0xce,0xba,0xad))
end
for v=1,2 do
for w,x in ipairs(q[v])do
s=s+1
local y=Label:create()
y:setFontSize(22)
y:setColor(ccc3(0xce,0xba,0xad))
y:setAnchorPoint(ccp(0,0))
y:setSize(CCSizeMake(390,30))
r=(v==2 and lang("translate_1060")or"")..g.databaseManager.affixReader:getRowById(x[1])["display_name"]..": +"..g.databaseManager.affixReader:getShowValue(x[1],x[2]).."   "
y:setPosition(ccp(70,o-_labelHeight*(s)))
y:setText(r)
a:addChild(y)
if u then
y:setColor(ccc3(0x42,0xcd,0x46))
else
y:setColor(ccc3(0xce,0xba,0xad))
end
end
end
o=o-_labelHeight*s
end
end end)
_R("game/modules/armGildGold/component/ArmGildGoldSuitTipsSkillItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152,"initLayout",7523)
function setData(a,b)
a.record=b.record
a.isActivated=b.isActivated
a.suitNum=b.suitNum
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a.record.icon))
a.icon:ignoreContentAdaptWithSize(false)
a.icon:setSize(CCSize(80,80))
local c=a.record.name
if a.suitNum then
c=c..lang("translate_2846")..a.suitNum..lang("translate_4435")
end
a.name:setText(c)
a.des:setText(a.record.des)
if a.isActivated==nil then
a.name:setColor(ccc3(0x2f,0xf1,0x35))
a.des:setColor(ccc3(0x2f,0xf1,0x35))
a.imageInActivated:setVisible(false)
a.imageActivated:setVisible(false)
elseif a.isActivated then
a.name:setColor(ccc3(0x2f,0xf1,0x35))
a.des:setColor(ccc3(0x2f,0xf1,0x35))
a.imageInActivated:setVisible(false)
a.imageActivated:setVisible(true)
else
a.name:setColor(ccc3(0xec,0xd7,0xb7))
a.des:setColor(ccc3(0xec,0xd7,0xb7))
a.imageInActivated:setVisible(true)
a.imageActivated:setVisible(false)
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/armGildGold/component/AwakeGildGoldAttrItemCost",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_jewel_gildGold_attr2")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
for b=1,8 do
a["_lblLevel"..b]=a.panel:getUIByName("Label_attr_name"..b)
end
for c=1,10 do
a["_lblItemName"..c]=a.panel:getUIByName("Label_attr_before"..c)
a["_lblNum"..c]=a.panel:getUIByName("Label_attr_after"..c)
end
end
_B(_M,"setData",8144,"createInstance",239) end)
_R("game/modules/armGildGold/component/PetGildGoldAttrItemCost",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152,"initLayout",6963)
function setData(a,b)
local c=a.panel:getSize()
a.data=b
a.rank=b.rank-1
a.arm=b.arm
local d=a.arm.dbItem["gildGold_cost_item"]
local e=a.arm.dbItem["gildGold_cost_num"]
local f=a.arm.dbItem["gildGold_cost_item2"]
for h=1,8 do
local i=f[a.rank*8+h][1]
local j=f[a.rank*8+h][2]
local k=a.rank
if h==8 then
k=k+1
end
a["_lblLevel"..h]:setText(string.format(lang("translate_2457"),k,h%8))
local l=h+(h-1-(h-1)%4)/4
a["_lblItemName"..l]:setText(g.itemFactory:getRecord(d).name)
a["_lblNum"..l]:setText("×"..e[a.rank*8+h])
if h%4==0 then
if i>0 then
a["_lblItemName"..l+1]:setText(g.itemFactory:getRecord(i).name)
a["_lblNum"..l+1]:setText("×"..j)
else
a["_lblItemName"..l+1]:setText("")
a["_lblNum"..l+1]:setText("")
end
end
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/armGildGold/component/PetGildGoldItemSkill",function(...) module(...,_SU"BaseUI",_PS)
PetGoldItemSkillItem=_RM"armPurpleGold.component.PetPurpleGoldItemSkillItem"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_pet_gildGold_panjin_skill_title")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.titlePanel=a.panel:getUIByName("Panel_4")
a._container=a.panel:getUIByName("Panel_container")
end
_B(_M,"createInstance",239,"setData",1265,"addSkillItem",7527,"update",2) end)
_R("game/modules/armGildGold/component/TreasureGildGoldAttrItemCost",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_treasure_gildGold_attr2")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
for b=1,8 do
a["_lblLevel"..b]=a.panel:getUIByName("Label_attr_name"..b)
end
for c=1,10 do
a["_lblItemName"..c]=a.panel:getUIByName("Label_attr_before"..c)
a["_lblNum"..c]=a.panel:getUIByName("Label_attr_after"..c)
end
end
_B(_M,"setData",8144,"createInstance",239) end)
