local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _RM=_P.rm
_R("game/modules/heroFormationOther/FormationDetailView",function(...) module(...,_SM"heroFormation.FormationDetailView",_PS)
HeroBrochureSlotGroup=_RM"heroFormationOther.component.HeroBrochureSlotGroup"
ban_touch_hero=nil
_B(_M,"ctor",4726)
function initLayout(a)super.initLayout(a)a:hideUIs()end
function showFc(a)
a.image_fcBg=a.ui:getUIByName("Image_fcBg")
a.image_fcBg:setVisible(true)
local b=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
b:setText(a.proxy.heroFormationInfo.userInfo["fight_force"]or 0)
b:setPosition(ccp(-70,-12))
a.image_fcBg:addChild(b)
a.moraleLab:setText(a.proxy.heroFormationInfo["morale"]or 0)
end
function hideUIs(a)
local b={["Button_hero"]=true,
["Button_train"]=true,
["Button_equip"]=true,
["Button_fashionChange"]=true,
["Button_morale"]=true,
["Button_yanwu"]=true,
["Button_soulSkill"]=true,
["Button_heroSkin"]=true
}
for c,d in pairs(b)do
local e=a.ui:getUIByName(c)
e:setVisible(false)
end
g.util.addLabelStrokeHex(a.moraleLab,"000000",1)
a.moraleBg:setVisible(true)
end
_B(_M,"createEventTable",2641,"updateButtonFashionChange",1286,"onButtonSpirit",5687)
function _creatHeroArmSlotGroup(a)
local b=require("game.modules.heroFormationOther.component.HeroArmSlotGroup")
local c=b:new()
c.ban_touch_arm=a.ban_touch_arm
return c
end
function _creatHeroSpiritSlotGroup(a)
local b=require("game.modules.heroFormationOther.component.HeroSpiritSlotGroup")
local c=b:new()
c.ban_touch_spirit=a.ban_touch_spirit
return c
end
_B(_M,"_creatBrochureSlotGroup",1900)
function _creatBingFuSlotGroup(a)
local b=require("game.modules.heroFormationOther.component.HeroBingFuSlotGroup"):new()
return b
end
function _creatBingShuSlotGroup(a)
local b=require("game.modules.heroFormationOther.component.HeroBingShuSlotGroup"):new()
return b
end
function _creatJobSkillSlotGroup(a)
local b=require("game.modules.heroFormationOther.component.HeroJobSkillSlotGroup"):new()
return b
end
function _creatHunShiSlotGroup(a)
local b=require("game.modules.heroFormationOther.component.HeroSoulStoneSlotGroup"):new()
return b
end
function _creatHunYuSlotGroup(a)
local b=require("game.modules.heroFormationOther.component.HeroSoulJadeSlotGroup"):new()
return b
end
_B(_M,"_addDefaultArmature",1472,"onTouchPanelHero",6417)
function setCurrentPosition(a,b)
a.currentPosition=b
a.armSlotGroup:setCurrentPosition(b)
a.spiritSlotGroup:setCurrentPosition(b)
a.brochureSlotGroup:setCurrentPosition(b)
a.bingFuSlotGroup:setCurrentPosition(b)
a.bingShuSlotGroup:setCurrentPosition(b)
a.jobSkillSlotGroup:setCurrentPosition(b)
a.hunShiSlotGroup:setCurrentPosition(b)
a.hunYuSlotGroup:setCurrentPosition(b)
local c=a.proxy.heroFormationInfo["position"][b]
a:setHid(c)
end
_B(_M,"setHid",8230)
function updateRemindArrow(a)a:clearRemindArrow()end
_B(_M,"updateSpiritRed",610,"updateFashionRed",609)
function _getAttr(a,b)return a.heroInfo:getAttr(b)end
_B(_M,"initImageFc",2,"updateFc",2,"onTouchDetailAttrPanel",2,"onTouchUnionPanel",2,"onTouchAuraPanel",2,"updateLabelJob",7783) end)
_R("game/modules/heroFormationOther/FormationScene",function(...) module(...,_SM"heroFormation.FormationScene",_PS)
_B(_M,"enterShow",7038,"partnerShowUiPoint",608,"createEventTable",2620)
function _creatFormationSlotItem(a)
local b=require("game.modules.heroFormationOther.component.FormationSlotItem")
local c=b:new()
return c
end
function _creatHeroBuddyView(a)
local b=require("game.modules.heroFormationOther.component.HeroBuddyView")
return b:new()
end
_B(_M,"regNote",2,"removeNote",2,"addResourceUI",2)
function _creatFormationDetailView(a)
local b=require("game.modules.heroFormationOther.FormationDetailView")
local c=b:new(nil,{ban_touch_arm=a.ban_touch_arm,
ban_touch_spirit=a.ban_touch_spirit,ban_touch_brochure=a.ban_touch_brochure})
c.formationScene=a
c.ban_touch_hero=a.ban_touch_hero
return c
end
function _creatGodAnimalView(a)
GodAnimalView=require("game.modules.heroFormationOther.GodAnimalView")
return GodAnimalView:new()
end
function _creatTopAnimalView(a)
TopAnimalView=require("game.modules.heroFormationOther.TopAnimalView")
return TopAnimalView:new()
end
_B(_M,"_creatCounsellorView",1056)
function _creatHeroUnionView(a)
local b=require("game.modules.heroUnionOther.HeroUnionView")
return b:new()
end
function back(a)g.moduleManager:backScene()end end)
_R("game/modules/heroFormationOther/GodAnimalView",function(...) module(...,_SM"godAnimal.GodAnimalView",_PS)
_B(_M,"createEventTable",7574,"initLayout",3687,"createTabSound",6069,"update",7316)
function getItemData(a)return a.proxy.heroFormationInfo:getGodAnimalData()[a.index or 1]end
function updateIcon(a)
for b=1,#INDEXES do
local c=a.proxy.heroFormationInfo:getGodAnimalData()[b]
if c then
a["icon_head"..b]:setItemInfo(c,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
a["icon_head"..b]:setVisible(true)
a["image_add"..b]:setVisible(false)
else
a["icon_head"..b]:setVisible(false)
a["image_add"..b]:setVisible(true)
end
end
end end)
_R("game/modules/heroFormationOther/HeroDetailPanel",function(...) module(...,_SM"heroFormation.HeroDetailPanel",_PS)
_B(_M,"regNote",2,"removeNote",2)
function setHid(a,b)
super.setHid(a,b)
a.button_awake:setVisible(false)
a.button_dress:setVisible(false)
a.button_gold:setVisible(false)
a.button_darkGold:setVisible(false)
a.button_purpleGold:setVisible(false)
a.button_colorGold:setVisible(false)
a.button_trayGold:setVisible(false)
a.button_gildGold:setVisible(false)
a.button_ironGold:setVisible(false)
a.button_herobreach:setVisible(false)
a.button_pill:setVisible(false)
a.button_jointSkill:setVisible(false)
a.button_story_dress:setVisible(false)
a.button_group:setVisible(false)
a.button_zhankai:setVisible(false)
a.button_groupRed:setVisible(false)
a.image_zhankai:setVisible(false)
a.image_goldRed:setVisible(false)
end
_B(_M,"updateButtonGroup",2,"setRedPoint",2)
function showUIAdapter(a,b)
local c=require("game.modules.heroFormationOther.component.attr.HeroAttrUIAdapter")
if(a.uiAdapter)then
a.uiAdapter:dispose()
a.uiAdapter=nil
end
a.currentAdapterClass=c
a.uiAdapter=c:new()
a.uiAdapter:setHeroInfo(a.heroInfo)
a:addWidget(a.uiAdapter.panel)
end
_B(_M,"setTabBtnListVisible",4919,"addResourceUI",2,"updateButtonJointSkill",2,"updateButtonDarkGold",2,"updateButtonPurpleGold",2,"updateButtonColorGold",2,"updateButtonTrayGold",2,"updateButtonGildGold",2,"updateButtonIronGold",2,"updateSomeButtons",2,"updateButtonBreach",2)
function _getHeroInfo(a,b)
local c=require("game.modules.formation.FormationProxy"):ins()
return c.heroFormationInfo:getHeroInfo(b)
end
_B(_M,"getName",403,"showFinished",2)
function setFc(a)a.image_zhanli:setVisible(false)end end)
_R("game/modules/heroFormationOther/TopAnimalView",function(...) module(...,_SM"topAnimal.TopAnimalView",_PS)
_B(_M,"createEventTable",7574,"initLayout",3687,"createTabSound",6069,"update",7316)
function getItemData(a)return a.proxy.heroFormationInfo:getTopAnimalData()[a.index or 1]end
function updateIcon(a)
for b=1,#INDEXES do
local c=a.proxy.heroFormationInfo:getTopAnimalData()[b]
if c then
a["icon_head"..b]:setItemInfo(c,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
a["icon_head"..b]:setVisible(true)
a["image_add"..b]:setVisible(false)
else
a["icon_head"..b]:setVisible(false)
a["image_add"..b]:setVisible(true)
end
end
end end)
_R("game/modules/heroFormationOther/component/FormationSlotItem",function(...) module(...,_SM"heroFormation.component.FormationSlotItem",_PS)
_B(_M,"regNote",2,"removeNote",2)
function _creatHeroSlot(a)
local b=require("game.modules.heroFormationOther.component.HeroSlot")
local c=b:new()
return c
end
function addHero(a,b)
local c=require("game.modules.formation.FormationProxy"):ins()
local d=c.heroFormationInfo["position"][b]
local e=c.heroFormationInfo:getHeroInfo(d)
if(e)then
local f=a[string.format("slot_%s",b)]
f:addHero(e)
end
end
function updateGodAnimal(a)
local b=require("game.modules.formation.FormationProxy"):ins()
a.godAnimalSlot:setLock(false)
local c=b.heroFormationInfo:getGodAnimalData()[1]
a.godAnimalSlot:setData(c)
end
function updateTopAnimal(a)
local b=require("game.modules.formation.FormationProxy"):ins()
a.topAnimalSlot:setLock(false)
local c=b.heroFormationInfo:getTopAnimalData()[1]or b.heroFormationInfo:getTopAnimalData()[2]or
b.heroFormationInfo:getTopAnimalData()[3]or b.heroFormationInfo:getTopAnimalData()[4]
a.topAnimalSlot:setData(c)
end
function refreshGodAnimalRedP(a)a.godAnimalRedP:setVisible(false)end
function refreshTopAnimalRedP(a)a.topAnimalRedP:setVisible(false)end
function refreshCounsellorRedP(a)a.counsellorRedP:setVisible(false)end end)
_R("game/modules/heroFormationOther/component/HeroArmSlotGroup",function(...) module(...,_SM"heroFormation.component.HeroArmSlotGroup",_PS)
_B(_M,"regNote",2,"removeNote",2)
function setCurrentPosition(a,b)
if(a.currentPosition==b)then
return
end
a:slotClear()
a.currentPosition=b
local c=require("game.modules.formation.FormationProxy"):ins()
local d=c.heroFormationInfo["position"][b]
if(d)then
a.heroInfo=c.heroFormationInfo:getHeroInfo(d)
local e=c.heroFormationInfo:getArmInfo(a.currentPosition)["armingDetail"]
for f=1,SLOT_NUM do
local g=slot2Arm[f]
local h=e[tostring(g)]
if(h)then
a:slotAddArm(f,h)
end
end
end
end
_B(_M,"_creatArmSlot",5188)
function onTouchSlot(a,b)
if true then return end
if(a.ban_touch_arm)then
return
end
local c=require("game.modules.formation.FormationProxy"):ins()
local d=c.heroFormationInfo["position"][a.currentPosition]
if(d==nil)then
return
end
local e=slot2Arm[b]
if(e==9)then
a:showGodArmView(e)
elseif(e==8)then
a:showPetView(e)
else
a:showArmView(e)
end
end
function showGodArmView(a,b)
local c=require("game.modules.formation.FormationProxy"):ins()
local d=c.heroFormationInfo:getArmInfo(a.currentPosition):getArm(b)
if(d)then
g.moduleManager.open(g.panelNameConst.godArmMainPanel,{["item"]=d,["type"]=0,["is_other_view"]=true})
end
end
function showArmView(a,b)
local c=require("game.modules.formation.FormationProxy"):ins()
local d=c.heroFormationInfo:getArmInfo(a.currentPosition):getArm(b)
if(d)then
g.moduleManager.open(g.panelNameConst.armExtMain,{d,["only_show_armInfo"]=true,["hide_owner"]=true,["is_other_view"]=true})
end
end
function showPetView(a,b)
local c=require("game.modules.formation.FormationProxy"):ins()
local d=c.heroFormationInfo:getArmInfo(a.currentPosition):getArm(b)
if(d)then
g.moduleManager.open(g.panelNameConst.petMainPanel,{["item"]=d,["type"]=0,["is_other_view"]=true})
end
end
_B(_M,"initLayout",5318) end)
_R("game/modules/heroFormationOther/component/HeroBingFuSlotGroup",function(...) module(...,_SM"heroFormation.component.HeroBingFuSlotGroup",_PS)
_B(_M,"regNote",2,"removeNote",2,"checkSlot",2037)
function setCurrentPosition(a,b)
if(a.currentPosition==b)then
return
end
a:slotClear()
a.currentPosition=b
local c=require("game.modules.formation.FormationProxy"):ins()
local d=c.heroFormationInfo["position"][b]
if(d)then
local e=c.heroFormationInfo:getBingFuInfo(a.currentPosition)
for f=1,SLOT_NUM do
local g=e:getItem(f)
if(g)then
a:slotAddItem(f,g)
end
end
end
end
_B(_M,"onTouchSlot",598) end)
_R("game/modules/heroFormationOther/component/HeroBingShuSlotGroup",function(...) module(...,_SM"heroFormation.component.HeroBingShuSlotGroup",_PS)
_B(_M,"regNote",2,"removeNote",2,"checkSlot",2037)
function setCurrentPosition(a,b)
if(a.currentPosition==b)then
return
end
a:slotClear()
a.currentPosition=b
local c=require("game.modules.formation.FormationProxy"):ins()
local d=c.heroFormationInfo["position"][b]
if(d)then
local e=c.heroFormationInfo:getBingShuInfo(a.currentPosition)
for f=1,SLOT_NUM do
local g=e:getItem(f)
if(g)then
a:slotAddItem(f,g)
end
end
end
end
_B(_M,"onTouchSlot",598) end)
_R("game/modules/heroFormationOther/component/HeroBrochureSlotGroup",function(...) module(...,_SM"heroFormation.component.HeroBrochureSlotGroup",_PS)
_B(_M,"regNote",2,"removeNote",2,"checkSlot",2037)
function setCurrentPosition(a,b)
if(a.currentPosition==b)then
return
end
a:slotClear()
a.currentPosition=b
local c=require("game.modules.formation.FormationProxy"):ins()
local d=c.heroFormationInfo["position"][b]
if(d)then
local e=c.heroFormationInfo:getBrochureInfo(a.currentPosition)
for f=1,SLOT_NUM do
local g=e:getItem(f)
if(g)then
a:slotAddItem(f,g)
end
end
end
end
function onTouchSlot(a,b)
if true then return end
if a.ban_touch_brochure then
return
end
local c=require("game.modules.formation.FormationProxy"):ins()
local d=c.heroFormationInfo["position"][a.currentPosition]
if(d==nil)then
return
end
local e=c.heroFormationInfo:getBrochureInfo(a.currentPosition)
local f=e:getItem(b)
if(f)then
g.moduleManager.open(g.panelNameConst.brochureExtMainPanel,{item=f,["type"]=0,["is_other_view"]=true})
end
end end)
_R("game/modules/heroFormationOther/component/HeroBuddyView",function(...) module(...,_SM"heroBuddy.HeroBuddyView",_PS)
_B(_M,"regNote",2,"removeNote",2)
function getPageData(a)
local b={}
local c={}
for d,e in ipairs(g.mainData.heroFormationData.buddyRecordList)do
table.insert(c,e)
if#c==4 then
table.insert(b,{records=c,isShow=true})
c={}
end
end
return b
end
function setAttrShow(a)a.panel_allAttr:setVisible(false)a.panel_des:setVisible(true)end end)
_R("game/modules/heroFormationOther/component/HeroJobSkillSlotGroup",function(...) module(...,_SM"heroFormation.component.HeroJobSkillSlotGroup",_PS)
_B(_M,"regNote",2,"removeNote",2,"checkSlot",2037)
function setCurrentPosition(a,b)
if(a.currentPosition==b)then
return
end
a:slotClear()
a.currentPosition=b
local c=require("game.modules.formation.FormationProxy"):ins()
local d=c.heroFormationInfo["position"][b]
if(d)then
local e=c.heroFormationInfo:getJobSkillInfo(a.currentPosition)
for f=1,SLOT_NUM do
local g=e:getItem(f)
if(g)then
a:slotAddItem(f,g)
end
end
end
end
_B(_M,"onTouchSlot",598) end)
_R("game/modules/heroFormationOther/component/HeroSlot",function(...) module(...,_SM"heroFormation.component.HeroSlot",_PS)
function isOpen(a)
local b=a.proxy.heroFormationInfo["userInfo"]["level"]
return b>=a.openLevel
end
_B(_M,"_addIconPlus",2) end)
_R("game/modules/heroFormationOther/component/HeroSoulJadeSlotGroup",function(...) module(...,_SM"heroFormation.component.HeroSoulJadeSlotGroup",_PS)
_B(_M,"regNote",2,"removeNote",2,"checkSlot",2037)
function setCurrentPosition(a,b)
if(a.currentPosition==b)then
return
end
a:slotClear()
a.currentPosition=b
local c=require("game.modules.formation.FormationProxy"):ins()
local d=c.heroFormationInfo["position"][b]
if(d)then
local e=c.heroFormationInfo:getSoulJadeInfo(a.currentPosition)
a.heroInfo=c.heroFormationInfo:getHeroInfo(d)
for f=1,SLOT_NUM do
local g=e:getItem(f)
if(g)then
a:slotAddItem(f,g)
end
end
end
a:checkShowSlot()
end
function onTouchSlot(a,b)
if a.ban_touch_soulStone then
return
end
local c=require("game.modules.formation.FormationProxy"):ins()
local d=c.heroFormationInfo["position"][a.currentPosition]
if(d==nil)then
return
end
local e=c.heroFormationInfo:getSoulJadeInfo(a.currentPosition)
local f=e:getItem(b)
if(f)then
g.moduleManager.open(g.panelNameConst.soulJadeMainPanel,{item=f,["type"]=0,["is_other_view"]=true})
end
end
_B(_M,"checkShowSlot",5469) end)
_R("game/modules/heroFormationOther/component/HeroSoulStoneSlotGroup",function(...) module(...,_SM"heroFormation.component.HeroSoulStoneSlotGroup",_PS)
_B(_M,"regNote",2,"removeNote",2,"checkSlot",2037)
function setCurrentPosition(a,b)
if(a.currentPosition==b)then
return
end
a:slotClear()
a.currentPosition=b
local c=require("game.modules.formation.FormationProxy"):ins()
local d=c.heroFormationInfo["position"][b]
if(d)then
local e=c.heroFormationInfo:getSoulStoneInfo(a.currentPosition)
a.heroInfo=c.heroFormationInfo:getHeroInfo(d)
for f=1,SLOT_NUM do
local g=e:getItem(f)
if(g)then
a:slotAddItem(f,g)
end
end
end
a:checkShowSlot()
end
function onTouchSlot(a,b)
if a.ban_touch_soulStone then
return
end
local c=require("game.modules.formation.FormationProxy"):ins()
local d=c.heroFormationInfo["position"][a.currentPosition]
if(d==nil)then
return
end
local e=c.heroFormationInfo:getSoulStoneInfo(a.currentPosition)
local f=e:getItem(b)
if(f)then
g.moduleManager.open(g.panelNameConst.soulStoneMainPanel,{item=f,["type"]=0,["is_other_view"]=true})
end
end
_B(_M,"checkShowSlot",5469) end)
_R("game/modules/heroFormationOther/component/HeroSpiritSlot",function(...) module(...,_SM"heroFormation.component.HeroSpiritSlot",_PS)
function isOpen(a)
local b=require("game.modules.formation.FormationProxy"):ins()
return b.heroFormationInfo.userInfo["level"]>=a.openLevel
end end)
_R("game/modules/heroFormationOther/component/HeroSpiritSlotGroup",function(...) module(...,_SM"heroFormation.component.HeroSpiritSlotGroup",_PS)
HeroSpiritSlot=_RM"heroFormationOther.component.HeroSpiritSlot"
_B(_M,"regNote",2,"removeNote",2)
function setCurrentPosition(a,b)
if(a.currentPosition==b)then
return
end
a:slotClear()
a.currentPosition=b
local c=require("game.modules.formation.FormationProxy"):ins()
local d=c.heroFormationInfo["position"][b]
SLOT_NUM=g.mainData.userdata.currentConfig["spirit_open_num"]
if(d)then
a.heroInfo=c.heroFormationInfo:getHeroInfo(d)
local e=c.heroFormationInfo:getSpiritInfo(a.currentPosition)
for f=1,SLOT_NUM do
local h=e:getItem(f)
if(h)then
a:slotAddItem(f,h)
end
end
end
end
function onTouchSlot(a,b)
if true then return end
if(a.ban_touch_spirit)then
return
end
local c=a:getSlot(b)
if(c:isOpen()==false)then
return
end
local d=require("game.modules.formation.FormationProxy"):ins()
local e=d.heroFormationInfo["position"][a.currentPosition]
if(e==nil)then
g.alertSuspend:showAlert(lang("hero_formation_alert_1"))
return
end
local f=d.heroFormationInfo:getSpiritInfo(a.currentPosition)
local h=f:getItem(b)
if(h)then
g.moduleManager.open(g.panelNameConst.spiritMainPanel,{["item"]=h,["is_other_view"]=true})
end
end end)
_R("game/modules/heroFormationOther/component/attr/AttrItemAttr",function(...) module(...,_SM"heroFormation.component.attr.AttrItemAttr",_PS)
function setHeroInfo(a,b)
local c=b
local d=c:getShowBaseAttr()
for e=1,4 do
local f=d[e]
local h=g.databaseManager.affixReader:getName(f)
local i=c:getAttr(f)
a:setLabel(e,h,i)
end
local j=g.databaseManager.heroInterfaceReader:getRowById(1)["tri_attr_base"]
for k=1,3 do
local l=j[k]
local m=g.databaseManager.affixReader:getName(l)
local n=c:getAttr(l)
a:setLabel(k+4,m,n)
end
end end)
_R("game/modules/heroFormationOther/component/attr/AttrItemUnion",function(...) module(...,_SM"heroFormation.component.attr.AttrItemUnion",_PS)
function _creatAttrItemUnionItem(a)
local b=require("game.modules.heroFormationOther.component.attr.AttrItemUnionItem")
return b:new()
end
_B(_M,"_getArmUnionState",517,"_getHeroUnionState",101) end)
_R("game/modules/heroFormationOther/component/attr/AttrItemUnionItem",function(...) module(...,_SM"heroFormation.component.attr.AttrItemUnionItem",_PS)
function ctor(a)a.state_union=true super.ctor(a)end
function setState(a)super.setState(a,a.state_union)end
function _getHeroIconState(a,b)
local c=require("game.modules.formation.FormationProxy"):ins()
local d=c.heroFormationInfo.unionMap[b]or false
if(d==false)then a.state_union=false end
return d
end
_B(_M,"_getArmIconState",2686) end)
_R("game/modules/heroFormationOther/component/attr/HeroAttrUIAdapter",function(...) module(...,_SM"heroFormation.component.attr.HeroAttrUIAdapter",_PS)
function getClassList(a)
local b=require("game.modules.heroFormationOther.component.attr.AttrItemAttr")
local c=require("game.modules.heroFormationOther.component.attr.AttrItemUnion")
local d={}
if a.heroInfo:isCanUpGold()then
d={b,AttrItemSkill,AttrItemAwake,c,AttrItemGift,AttrItemAwakeGift,AttrItemGoldGift}
elseif(a.heroInfo:isCanAwake())then
d={b,AttrItemSkill,AttrItemAwake,c,AttrItemGift,AttrItemAwakeGift}
else
d={b,AttrItemSkill,AttrItemAwake,c,AttrItemGift}
end
if(#a.heroInfo.record["upgrade_gift"]>0)then
table.insert(d,AttrItemUpgradeGift)
end
local e={AttrItemDestinyDes,AttrItemWash,AttrItemDes}
for f,g in ipairs(e)do
table.insert(d,g)
end
return d
end end)
