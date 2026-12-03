local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/armColorGold/ArmColorGoldAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmPurpleGoldAttrItemGift=_RM"armPurpleGold.component.ArmPurpleGoldAttrItemGift"
ArmColorGoldAttrItemAttr=_RM"armColorGold.component.ArmColorGoldAttrItemAttr"
GodArmPurpleGoldAttrItemAttr=_RM"godArm.component.attr.GodArmPurpleGoldAttrItemAttr"
ArmColorGoldAttrItemCost=_RM"armColorGold.component.ArmColorGoldAttrItemCost"
AwakeColorGoldAttrItemCost=_RM"armColorGold.component.AwakeColorGoldAttrItemCost"
TreasureColorGoldAttrItemCost=_RM"armColorGold.component.TreasureColorGoldAttrItemCost"
PetColorGoldAttrItemCost=_RM"armColorGold.component.PetColorGoldAttrItemCost"
GodArmColorGoldAttrItemCost=_RM"godArm.component.attr.GodArmColorGoldAttrItemCost"
ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"
ArmConst=_RC"ArmConst"
TabButtonList=_RU"TabButtonList"
_B(_M,"ctor",4225,"initLayout",7978)
function _onAttr(a)
a.listView:removeAllItems()
local b
b=ArmColorGoldAttrItemAttr:new()
b:setData(a.args)
a.listView:pushBackCustomItem(b)
if a.args["purpleGold_union"]then
local c=ArmJiBanPanel:new()
c:setData(a.args["purpleGold_union"],a.title)
a.listView:pushBackCustomItem(c)
end
end
function _onCost(a)
a.listView:removeAllItems()
local b=a.args.arm
if ArmConst.isArm(b.type)then
local c=ArmColorGoldAttrItemCost:new()
c:setData(a.args)
a.listView:pushBackCustomItem(c)
elseif ArmConst.isAwake(b.type)then
local d=AwakeColorGoldAttrItemCost:new()
d:setData(a.args)
a.listView:pushBackCustomItem(d)
elseif ArmConst.isTreasure(b.type)then
local e=TreasureColorGoldAttrItemCost:new()
e:setData(a.args)
a.listView:pushBackCustomItem(e)
elseif ArmConst.isGodArm(b.type)then
local f=GodArmColorGoldAttrItemCost:new()
f:setData(a.args)
a.listView:pushBackCustomItem(f)
elseif ArmConst.isPet(b.type)then
local g=PetColorGoldAttrItemCost:new()
g:setData(a.args)
a.listView:pushBackCustomItem(g)
end
end
_B(_M,"_initButtons",7508)
function getName(a)return g.panelNameConst.armColorGoldAttrPanel end end)
_R("game/modules/armColorGold/ArmColorGoldChangeRoutePanel",function(...) module(...,_SU"BasePanel",_PS)
NAME={lang("ui_1016"),lang("ui_791"),lang("translate_3123")}
_B(_M,"ctor",5479,"initLayout",6489,"createEventTable",4189,"onConfirm",1776,"createTabSound",3341,"getName",335,"dispose",224,"initDes",7262) end)
_R("game/modules/armColorGold/ArmColorGoldGiftDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmColorGoldProxy=_RM"armColorGold.ArmColorGoldProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",6034,"initLayout",8201,"createEventTable",7103,"createTabSound",1979,"updateUI",7743)
function updateGift(a,b)
local c=g.databaseManager.armColorGoldGiftReader:getRowById(a.gift)
local d=a.arm.colorGoldGifts[a.gift]or 0
if not a.giftItem then
a.giftItem={}
for e,f in ipairs(c.giftid)do
local h=g.baseJsonUI:new("UI_arm_colorgold_gift_skill_cell")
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
_B(_M,"updateLimit",7084,"updateLimit1",7149,"getName",336) end)
_R("game/modules/armColorGold/ArmColorGoldGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmColorGoldProxy=_RM"armColorGold.ArmColorGoldProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224)
function ctor(a,b,c)
super.ctor(a,b,c)
a.arm=c[1]
a.preview=c[2]
a.proxy=ArmColorGoldProxy:ins()
a.indexTab=a.arm.dbItem.colorgift[a.preview or a.arm.colorGoldRoute]
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_arm_colorgold_gift")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_85")
a.labelPoint=a.panel:getUIByName("Label_giftpoint")
a.panel:getUIByName("Panel_top"):setTouchEnabled(false)
a.panelGift=g.baseJsonUI:new("UI_arm_colorgold_gift_cell")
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
b["Button_more"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,90)end
return b
end
_B(_M,"createTabSound1",4368,"createEventTable2",4112,"createTabSound2",3611)
function resetGift(a)
if a.preview then return end
g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{a.arm,nil,function()
a.proxy:armResetGift(a.arm,function()
AudioEngine.playEffectByID(428)
g.alertSuspend:showAlert(lang("dota_reset_ok"))
FormationTipUtil:showFcTip()
a:close()
end)
end})
end
function onIcon(a,b)
g.moduleManager.open(g.panelNameConst.armColorGoldGiftDetailPanel,{a.arm,a.indexTab[b],a.preview,function()
a:updateUI()
end})
end
function updateUI(a)
a.labelPoint:setText(lang("translate_3129")..(a.arm._colorGoldGiftPoint-a.arm._colorGoldGiftPointUsed))
for b=1,17 do
local c=g.databaseManager.armColorGoldGiftReader:getRowById(a.indexTab[b])
a["skillIcon"..b]:loadTexture(string.format("%sarmColorGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.colorGoldGifts[a.indexTab[b]]or 0
a["lbSkillLv"..b]:setText(d.."/"..c.level)
g.util:shader(a["skillIcon"..b],(d>0 or a.proxy:isArmCanAddGift(a.arm,a.indexTab[b]))and 0 or 1,true)
end
end
function getName(a)return g.panelNameConst.armColorGoldGiftPanel end end)
_R("game/modules/armColorGold/ArmColorGoldNewArmPanel",function(...) module(...,_SU"BasePanel",_PS)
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
PetGoldItemSkill=_RM"armColorGold.component.PetColorGoldItemSkill"
TemplateItem=_RS"item.TemplateItem"
ArmPurpleGoldSuitTipsSkillItem=_RM"armPurpleGold.component.ArmPurpleGoldSuitTipsSkillItem"
ArmPurpleGoldSuitTipsAttrItem=_RM"armPurpleGold.component.ArmPurpleGoldSuitTipsAttrItem"
ArmColorGoldSuitTipsSkillItem=_RM"armColorGold.component.ArmColorGoldSuitTipsSkillItem"
ArmColorGoldSuitTipsAttrItem=_RM"armColorGold.component.ArmColorGoldSuitTipsAttrItem"
_B(_M,"dispose",3912,"ctor",3758,"initLayout",8430,"addArmIcon",6581,"addPurpleGoldSuit",8332,"initArmAttr",8402,"getSuitAttr",7221,"getName",337) end)
_R("game/modules/armColorGold/ArmColorGoldOkPanel",function(...) module(...,_SM"armRed.ArmToRedOkPanel",_PS)ArmConst=_RC"ArmConst"ArmRedProxy=_RM"armRed.ArmRedProxy"jinengjiesuoTX="common/jinengjiesuoTX"
_B(_M,"loadRes",2420,"removeRes",2423,"parseArgs",4940)
function updateValue(a)if ArmConst.isTreasure(a.arm.type)then a.title:loadTexture(string.format("%s%s.png",g.resPathConst.UiSource,"colorgold/xianhua"))elseif ArmConst.isGodArm(a.arm.type)then a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_tupochenggong"))elseif ArmConst.isPet(a.arm.type)then a.title:loadTexture(string.format("%s%s.png",g.resPathConst.UiSource,"colorgold/xianhua"))else a.title:loadTexture(string.format("%s%s.png",g.resPathConst.UiSource,"colorgold/xianhua"))end local b if a.skill_id then skillId=a.skill_id a.haveGift=true a.isSkill=true local c=g.databaseManager.skillPetReader:getRowById(skillId)a.iconQuality=ImageView:create()a.iconQuality:ignoreContentAdaptWithSize(false)a.panel_skill:addChild(a.iconQuality)a._frame=g.util:getColorBgPathByQuality(c.quality)a.iconQuality:loadTexture(a._frame)a.iconQuality:setSize(CCSize(80,80))a.iconQuality:setAnchorPoint(ccp(.5,.5))a.iconQuality:setScale(0)a.imgSkill=ImageView:create()a.imgSkill:ignoreContentAdaptWithSize(false)a.imgSkill:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,c.icon))a.imgSkill:setSize(CCSize(80,80))a.iconQuality:addChild(a.imgSkill)a.imgSkill:setAnchorPoint(ccp(.5,.5))a.label_unlock:setText" "a.label_des:setText" "a.des=nil if c.add_trigger_skill then local d=g.databaseManager.skillReader:getRowById(c.add_trigger_skill)local e=a:getSkillDes(d,1)a.des=e else for f,h in ipairs(c.attri_ids)do local i=g.databaseManager.affixReader:getName(h[1])local j=g.databaseManager.affixReader:getShowValue(h[1],h[2])if a.des then a.des=string.format("%s,%s:+%s",a.des,i,j)else a.des=string.format("%s:+%s",i,j)end end end else if b then a.haveGift=true local k=g.databaseManager.herogiftReader:getRowById(b)a.label_unlock:setText(k.name)a.label_des:setText" "a.des=k.des else a.haveGift=false a.panel_gift:setVisible(false)end end local l=a.arm.colorGold_rank a.labelName1:setColor(ccc3(0xff,0x8a,0x00))a.labelName2:setColor(ccc3(0xff,0x8a,0x00))local m=lang"translate_3131"a.labelName1:setText(string.format(m,l-1))a.labelName2:setText(string.format(m,l))a.attr_add={}for n=1,4 do local o=a[string.format("label_attrName%s",n)]local p=a[string.format("label_attrBefore%s",n)]local q=a[string.format("label_attrAfter%s",n)]local r=a[string.format("label_num%s",n)]local s=a[string.format("image_point%s",n)]local t=a[string.format("image_add%s",n)]local u=a.attr_after[n]if u and u[1]<9999999 then local v=u[1]local w=g.databaseManager.affixReader:getName(v)local x=a.attr_before[v]or 0 local y=u[2]o:setText(w)p:setText(x)q:setText(y)r:setText(0)a.attr_add[n]=y-x s:setVisible(true)t:setVisible(true)else o:setText""p:setText""q:setText""r:setText""s:setVisible(false)t:setVisible(false)end end end
_B(_M,"getSkillDes",6091,"getSkillValue",4143,"playEffect",7469,"playSkillAction",7938,"getName",338,"close",2271) end)
_R("game/modules/armColorGold/ArmColorGoldPanel",function()return function(...) module(...,_SU"tierPromotion.BaseTierPromotionPanel",_PS)
_M=getfenv(1)
ArmColorGoldUtil=_RM"armColorGold.ArmColorGoldUtil"
ArmColorGoldProxy=_RM"armColorGold.ArmColorGoldProxy"
FormationProxy=_RM"formation.FormationProxy"
local _TierUtil=_RU"tierPromotion.BaseTierPromotionUtil"
_TierUtil.configurePanel(_M,_TierUtil.buildTierPanelConfig("colorGold","arm",{
jsonName="UI_arm_colorGold_main",
resList={"common/zijin_baoshiTX","common/zijin_xuanwoTX","common/zijinpingTX_yan","common/zijin_mowangTX1","common/anjinTX_dianliang2","common/anjinTX_dianliang1","common/fushi_xin"},
hideStoneImage=true,
loadPiecePicIcons=true,
playRankEffectOnInit=false,
playRankEffectOnRankUp=false,
sufficientColor={0xce,0xba,0xad},
completeTitleLang="ui_3399",
qualityNameStroke={quality=9,color={0x66,0x2f,0x03},size=2},
reinforceLimitKey="arm_colorGold_limit",
reinforceLimitLang="translate_4192",
progressLimitKey="arm_colorGold_limit2",
progressLimitLang="translate_4189",
formationMaxCallback=true,
})) end end,true)
_R("game/modules/armColorGold/ArmColorGoldProxy",function(...) module(...,_SC"BaseProxy",_PS)
ArmConst=_RC"ArmConst"
BagConsts=_RM"bag.BagConst.BagConsts"
_B(_M,"ins",951,"ctor",223)
function sendArmToColorGold(a,b,c)
if(a:isArmCanToColorGold(b,true)==false)then
return
end
if b.formationPos then
local d=require("game.modules.formation.FormationProxy"):ins()
local e=b.formationPos
d:getCurrentArms(e)
end
g.network:sendMsg("forge.toColorGoldArm",function(d,e)
a:onToColorGold(d,e,b,c)
end,{b.id})
return true
end
function sendAwakeToColorGold(a,b,c)
if(a:isAwakeCanToColorGold(b,true)==false)then
return
end
g.network:sendMsg("forge.toColorGoldAwake",function(d,e)
a:onToColorGold(d,e,b,c)
end,{b.id})
return true
end
function sendTreasureToColorGold(a,b,c)
if(a:isTreasureCanToColorGold(b,true)==false)then
return
end
g.network:sendMsg("forge.toColorGoldTreasure",function(d,e)
a:onToColorGold(d,e,b,c)
end,{b.id})
return true
end
function sendPetToColorGold(a,b,c)
if(a:isPetCanToColorGold(b,true)==false)then
return
end
g.network:sendMsg("forge.toColorGoldPet",function(d,e)
a:onToColorGold(d,e,b,c)
end,{b.id})
return true
end
_B(_M,"isArmCanToColorGold",8346,"isAwakeCanToColorGold",8264,"isTreasureCanToColorGold",8265)
function isPetCanToColorGold(a,b,c)
local d=b["dbItem"]["colorGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_3506"))
end
return false
end
if b:isColorGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_3507"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3508")))
end
return false
end
local e=g.mainData.userdata.currentConfig.pet_colorGold_limit
if(b.reinforce_level<e)then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3509"),e))
end
return false
end
local f=b.colorGold_level_attr_index+1
local h=b.dbItem.colorGold_cost_coin
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,h or 0,c)then
return false
end
local i=b.dbItem
local j=i.colorGold_cost_item
local k=i.colorGold_cost_num
local l=i.colorGold_cost_item2
local m=i.colorGold_cost_item2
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
_B(_M,"isArmCanEnterColorGold",6555,"isAwakeCanEnterColorGold",6556,"isTreasureCanEnterColorGold",6557,"isPetCanEnterColorGold",6558,"onToColorGold",7739)
function armChangeRoute(a,b,c,d)
local e=b.dbItem.item_transfer_cost[1]
if not g.spendManager:checkIsEnoughByInfo(e[1],e[2],true)then
return false
end
g.network:sendMsg("forge.changeColorGoldArmRoute",function(e,f)
a:onArmChangeRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function awakeChangeRoute(a,b,c,d)
local e=b.dbItem.item_transfer_cost[1]
if not g.spendManager:checkIsEnoughByInfo(e[1],e[2],true)then
return false
end
g.network:sendMsg("forge.changeColorGoldAwakeRoute",function(e,f)
a:onAwakeChangeRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function treasureChangeRoute(a,b,c,d)
local e=b.dbItem.item_transfer_cost[1]
if not g.spendManager:checkIsEnoughByInfo(e[1],e[2],true)then
return false
end
g.network:sendMsg("forge.changeColorGoldTreasureRoute",function(e,f)
a:onTreasureChangeRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function petChangeRoute(a,b,c,d)
local e=b.dbItem.item_transfer_cost[1]
if not g.spendManager:checkIsEnoughByInfo(e[1],e[2],true)then
return false
end
g.network:sendMsg("forge.changeColorGoldPetRoute",function(e,f)
a:onPetChangeRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
_B(_M,"onArmChangeRoute",6511,"onAwakeChangeRoute",6511,"onTreasureChangeRoute",6511,"onPetChangeRoute",6511)
function armChooseRoute(a,b,c,d)
g.network:sendMsg("forge.chooseColorGoldArmRoute",function(e,f)
a:onArmChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function awakeChooseRoute(a,b,c,d)
g.network:sendMsg("forge.chooseColorGoldAwakeRoute",function(e,f)
a:onAwakeChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function treasureChooseRoute(a,b,c,d)
g.network:sendMsg("forge.chooseColorGoldTreasureRoute",function(e,f)
a:onTreasureChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function petChooseRoute(a,b,c,d)
g.network:sendMsg("forge.chooseColorGoldPetRoute",function(e,f)
a:onPetChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
_B(_M,"onArmChooseRoute",4829,"onTreasureChooseRoute",4829,"onAwakeChooseRoute",4829,"onPetChooseRoute",4829)
function armResetGift(a,b,c)
if(not b.colorGoldRoute or b.colorGoldRoute==0)then
return
end
local d=g.mainData.userdata.currentConfig.colorgold_reset
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then
return false
end
g.network:sendMsg("forge.resetColorGoldArmGift",function(d,e)
a:onArmResetGift(b,c)
end,{b.id})
end
function awakeResetGift(a,b,c)
if(not b.colorGoldRoute or b.colorGoldRoute==0)then
return
end
local d=g.mainData.userdata.currentConfig.colorgold_reset
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then
return false
end
g.network:sendMsg("forge.resetColorGoldAwakeGift",function(d,e)
a:onAwakeResetGift(b,c)
end,{b.id})
end
function treasureResetGift(a,b,c)
if(not b.colorGoldRoute or b.colorGoldRoute==0)then
return
end
local d=g.mainData.userdata.currentConfig.colorgold_reset
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then
return false
end
g.network:sendMsg("forge.resetColorGoldTreasureGift",function(d,e)
a:onTreasureResetGift(b,c)
end,{b.id})
end
function petResetGift(a,b,c)
if(not b.colorGoldRoute or b.colorGoldRoute==0)then
return
end
local d=g.mainData.userdata.currentConfig.colorgold_reset
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then
return false
end
g.network:sendMsg("forge.resetColorGoldPetGift",function(d,e)
a:onPetResetGift(b,c)
end,{b.id})
end
_B(_M,"onArmResetGift",6628,"onAwakeResetGift",6628,"onTreasureResetGift",6628,"onPetResetGift",6628)
function armAddGift(a,b,c,d)
if(a:isArmCanAddGift(b,c)==false)then
return
end
g.network:sendMsg("forge.addColorGoldArmGift",function(e,f)
a:onArmAddGift(b,c,d)
end,{b.id,c})
end
function awakeAddGift(a,b,c,d)
if(a:isAwakeCanAddGift(b,c)==false)then
return
end
g.network:sendMsg("forge.addColorGoldAwakeGift",function(e,f)
a:onAwakeAddGift(b,c,d)
end,{b.id,c})
end
function treasureAddGift(a,b,c,d)
if(a:isTreasureCanAddGift(b,c)==false)then
return
end
g.network:sendMsg("forge.addColorGoldTreasureGift",function(e,f)
a:onTreasureAddGift(b,c,d)
end,{b.id,c})
end
function petAddGift(a,b,c,d)
if(a:isPetCanAddGift(b,c)==false)then
return
end
g.network:sendMsg("forge.addColorGoldPetGift",function(e,f)
a:onPetAddGift(b,c,d)
end,{b.id,c})
end
_B(_M,"onArmAddGift",6900,"onAwakeAddGift",6901,"onTreasureAddGift",6903,"onPetAddGift",6902,"isArmCanAddGift",8041,"isAwakeCanAddGift",8043,"isTreasureCanAddGift",8047,"isPetCanAddGift",8045,"isGiftRedPoint",8072,"getFormationColorGoldGiftNum",5665,"getFormationAwakeColorGoldGiftNum",5672,"getFormationTreasureColorGoldGiftNum",5676,"getFormationPetColorGoldGiftNum",5674,"getPositionColorGoldGiftNum",6320) end)
_R("game/modules/armColorGold/ArmColorGoldRoutePanel",function(...) module(...,_SU"BasePanel",_PS)
ArmColorGoldProxy=_RM"armColorGold.ArmColorGoldProxy"
_B(_M,"dispose",224,"ctor",4572,"initLayout",5198)
function createEventTable(a)
local b={}
b["Button_atk"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{a.arm,1,function()
a.proxy:armChooseRoute(a.arm,1,function()
g.moduleManager.open(g.panelNameConst.armColorGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_def"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{a.arm,2,function()
a.proxy:armChooseRoute(a.arm,2,function()
g.moduleManager.open(g.panelNameConst.armColorGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_nor"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{a.arm,3,function()
a.proxy:armChooseRoute(a.arm,3,function()
g.moduleManager.open(g.panelNameConst.armColorGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_atkview"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armColorGoldGiftPanel,{a.arm,1})
end
end
b["Button_defview"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armColorGoldGiftPanel,{a.arm,2})
end
end
b["Button_norview"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armColorGoldGiftPanel,{a.arm,3})
end
end
return b
end
_B(_M,"createTabSound",6062,"updateUI",2)
function getName(a)return g.panelNameConst.armColorGoldRoutePanel end end)
_R("game/modules/armColorGold/ArmColorGoldSuitTipsPanel",function(...) module(...,_SU"tierPromotion.BaseTierPromotionUtil",_PS)
_M=getfenv(1)
ArmColorGoldSuitTipsSkillItem=_RM"armColorGold.component.ArmColorGoldSuitTipsSkillItem"
ArmColorGoldSuitTipsAttrItem=_RM"armColorGold.component.ArmColorGoldSuitTipsAttrItem"
_skillItemField="ArmColorGoldSuitTipsSkillItem"
_attrItemField="ArmColorGoldSuitTipsAttrItem"
_panelNameKey="armColorGoldSuitTipsPanel" end)
_R("game/modules/armColorGold/ArmColorGoldUtil",function(...) module(...,seeall("lib.Class"),_PS)ArmConst=_RC"ArmConst"
function getAttr(a,b,c,d)
local e=b["dbItem"]
local f={}
local h=b["type"]
if ArmConst.isAwake(h)then
local i=g.mainData.userdata.currentConfig["jewel_colorGold_number"]
if c==i[1]then
d=0
end
local j=c*(i[2])+d
for k=1,j do
local l=k
local m=g.databaseManager.awakeColorGoldUpReader:getRowById(l)
local n=m["colorGold_atts"]or{}
for o,p in pairs(n)do
a:_addValue(p[1],p[2],f)
end
local q=m["colorGold_all_atts"]or{}
for r,s in pairs(q)do
a:_addValue(s[1],s[2],f)
end
end
elseif ArmConst.isTreasure(h)then
local t=g.mainData.userdata.currentConfig["treasure_colorGold_number"]
if c==t[1]then
d=0
end
local u=c*(t[2])+d
for v=1,u do
local w=v
local x=g.databaseManager.treasureColorGoldUpReader:getRowById(w)
local y=x["colorGold_atts"]or{}
for z,A in pairs(y)do
a:_addValue(A[1],A[2],f)
end
local B=x["colorGold_all_atts"]or{}
for C,D in pairs(B)do
a:_addValue(D[1],D[2],f)
end
end
elseif ArmConst.isPet(h)then
local E=g.mainData.userdata.currentConfig["pet_colorGold_number"]
if c==E[1]then
d=0
end
local F=c*(E[2])+d
local G=b.route or 0
for H=1,F do
local I=H
local J=g.databaseManager.petColorGoldUpReader:getRowById(I)
local K=J["colorGold_atts"]or{}
for L,M in pairs(K)do
a:_addValue(M[1],M[2],f)
end
local N=J["colorGold_all_atts"]or{}
for O,P in pairs(N)do
a:_addValue(P[1],P[2],f)
end
end
elseif ArmConst.isArm(h)then
local Q=g.mainData.userdata.currentConfig["arm_colorGold_number"]
if c==Q[1]then
d=0
end
local R=c*(Q[2])+d
for S=1,R do
local T=S
local U=g.databaseManager.armColorGoldUpReader:getRowById(T)
local V=U["colorGold_atts"]or{}
for W,X in pairs(V)do
a:_addValue(X[1],X[2],f)
end
local Y=U["colorGold_all_atts"]or{}
for Z,aa in pairs(Y)do
a:_addValue(aa[1],aa[2],f)
end
end
elseif ArmConst.isGodArm(h)then
local ab=g.mainData.userdata.currentConfig["godarm_colorGold_number"]
if c==ab[1]then
d=0
end
local ac=c*(ab[2])+d
for ad=1,ac do
local ae=ad
local af=g.databaseManager.godArmColorGoldUpReader:getRowById(ae)
local ag=af["colorGold_atts"]or{}
for ah,ai in pairs(ag)do
a:_addValue(ai[1],ai[2],f)
end
local aj=af["colorGold_all_atts"]or{}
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
_R("game/modules/armColorGold/AwakeColorGoldGiftDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmColorGoldProxy=_RM"armColorGold.ArmColorGoldProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",6034,"initLayout",8078,"createEventTable",7104,"createTabSound",1979,"updateUI",7695)
function updateGift(a,b)
local c=g.databaseManager.awakeColorGoldGiftReader:getRowById(a.gift)
local d=a.arm.colorGoldGifts[a.gift]or 0
if not a.giftItem then
a.giftItem={}
for e,f in ipairs(c.giftid)do
local h=g.baseJsonUI:new("UI_arm_colorgold_gift_skill_cell")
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
_B(_M,"updateLimit",7085,"updateLimit1",7150,"getName",350) end)
_R("game/modules/armColorGold/AwakeColorGoldGiftPanel",function(...) module(...,_SM"armColorGold.ArmColorGoldGiftPanel",_PS)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_arm_colorgold_gift")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_85")
a.labelPoint=a.panel:getUIByName("Label_giftpoint")
a.panel:getUIByName("Panel_top"):setTouchEnabled(false)
a.panelGift=g.baseJsonUI:new("UI_jewel_colorgold_gift_cell")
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
_B(_M,"createEventTable1",5656)
function resetGift(a)
if a.preview then return end
g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{a.arm,nil,function()
a.proxy:awakeResetGift(a.arm,function()
AudioEngine.playEffectByID(428)
g.alertSuspend:showAlert(lang("dota_reset_ok"))
FormationTipUtil:showFcTip()
a:close()
end)
end})
end
function onIcon(a,b)
g.moduleManager.open(g.panelNameConst.awakeColorGoldGiftDetailPanel,{a.arm,a.indexTab[b],a.preview,function()
a:updateUI()
end})
end
function updateUI(a)
a.labelPoint:setText(lang("translate_3129")..(a.arm._colorGoldGiftPoint-a.arm._colorGoldGiftPointUsed))
for b=1,17 do
local c=g.databaseManager.awakeColorGoldGiftReader:getRowById(a.indexTab[b])
a["skillIcon"..b]:loadTexture(string.format("%sjewelColorGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.colorGoldGifts[a.indexTab[b]]or 0
a["lbSkillLv"..b]:setText(d.."/"..c.level)
g.util:shader(a["skillIcon"..b],(d>0 or a.proxy:isArmCanAddGift(a.arm,a.indexTab[b]))and 0 or 1,true)
end
end
function getName(a)return g.panelNameConst.awakeColorGoldGiftPanel end end)
_R("game/modules/armColorGold/AwakeColorGoldPanel",function()return function(...) module(...,_SU"tierPromotion.BaseTierPromotionPanel",_PS)
_M=getfenv(1)
ArmColorGoldUtil=_RM"armColorGold.ArmColorGoldUtil"
ArmColorGoldProxy=_RM"armColorGold.ArmColorGoldProxy"
local _TierUtil=_RU"tierPromotion.BaseTierPromotionUtil"
_TierUtil.configurePanel(_M,_TierUtil.buildTierPanelConfig("colorGold","awake",{
jsonName="UI_jewel_colorGold_main",
qualityNameStroke={quality=9,color={0x66,0x2f,0x03},size=2},
})) end end,true)
_R("game/modules/armColorGold/AwakeColorGoldRoutePanel",function(...) module(...,_SU"BasePanel",_PS)
ArmColorGoldProxy=_RM"armColorGold.ArmColorGoldProxy"
_B(_M,"dispose",224,"ctor",4572,"initLayout",5198)
function createEventTable(a)
local b={}
b["Button_atk"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{a.arm,1,function()
a.proxy:awakeChooseRoute(a.arm,1,function()
g.moduleManager.open(g.panelNameConst.awakeColorGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_def"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{a.arm,2,function()
a.proxy:awakeChooseRoute(a.arm,2,function()
g.moduleManager.open(g.panelNameConst.awakeColorGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_nor"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{a.arm,3,function()
a.proxy:awakeChooseRoute(a.arm,3,function()
g.moduleManager.open(g.panelNameConst.awakeColorGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_atkview"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.awakeColorGoldGiftPanel,{a.arm,1})
end
end
b["Button_defview"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.awakeColorGoldGiftPanel,{a.arm,2})
end
end
b["Button_norview"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.awakeColorGoldGiftPanel,{a.arm,3})
end
end
return b
end
_B(_M,"createTabSound",6062,"updateUI",2)
function getName(a)return g.panelNameConst.awakeColorGoldRoutePanel end end)
_R("game/modules/armColorGold/PetColorGoldGiftDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmColorGoldProxy=_RM"armColorGold.ArmColorGoldProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",6034)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_pet_colorgold_gift_skill")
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
_B(_M,"createEventTable",7106,"createTabSound",1979)
function updateUI(a,b)
local c=g.databaseManager.petColorGoldGiftReader:getRowById(a.gift)
a.imageIcon:loadTexture(string.format("%streasureColorGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.colorGoldGifts[a.gift]or 0
a.labelLevel:setText(d.."/"..c.level)
a.labelName:setText(c.name)
local e,f=a.proxy:isPetCanAddGift(a.arm,a.gift)
a.labelTips:setText(f~=lang("translate_3126")and f or"")
a.labelCost:setText((e or f==lang("translate_3126"))and lang("translate_3127")..c.cost[d+1]or"")
a:updateGift(b)
a:updateLimit()
end
function updateGift(a,b)
local c=g.databaseManager.petColorGoldGiftReader:getRowById(a.gift)
local d=a.arm.colorGoldGifts[a.gift]or 0
if not a.giftItem then
a.giftItem={}
for e,f in ipairs(c.giftid)do
local h=g.baseJsonUI:new("UI_arm_colorgold_gift_skill_cell")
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
local b=g.databaseManager.petColorGoldGiftReader:getRowById(a.gift)
local c=b.max_time
if not c then
a.labelLimit:setVisible(false)
a.labelLimitNum:setVisible(false)
return
end
local d=a.proxy:getFormationPetColorGoldGiftNum(a.gift)
a.labelLimitNum:setText(d.."/"..c)
if d>c then
a.labelLimitNum:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimitNum:setColor(ccc3(0x2f,0xf1,0x35))
end
end
function updateLimit1(a)
local b=g.databaseManager.petColorGoldGiftReader:getRowById(a.gift)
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
function getName(a)return g.panelNameConst.petColorGoldGiftDetailPanel end end)
_R("game/modules/armColorGold/PetColorGoldGiftPanel",function(...) module(...,_SM"armColorGold.ArmColorGoldGiftPanel",_PS)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_arm_colorgold_gift")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_85")
a.labelPoint=a.panel:getUIByName("Label_giftpoint")
a.panel:getUIByName("Panel_top"):setTouchEnabled(false)
a.panelGift=g.baseJsonUI:new("UI_pet_colorgold_gift_cell")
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
_B(_M,"createEventTable1",5656)
function resetGift(a)
if a.preview then return end
g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{a.arm,nil,function()
a.proxy:petResetGift(a.arm,function()
AudioEngine.playEffectByID(428)
g.alertSuspend:showAlert(lang("dota_reset_ok"))
FormationTipUtil:showFcTip()
a:close()
end)
end})
end
function onIcon(a,b)
g.moduleManager.open(g.panelNameConst.petColorGoldGiftDetailPanel,{a.arm,a.indexTab[b],a.preview,function()
a:updateUI()
end})
end
function updateUI(a)
a.labelPoint:setText(lang("translate_3129")..(a.arm._colorGoldGiftPoint-a.arm._colorGoldGiftPointUsed))
for b=1,17 do
local c=g.databaseManager.petColorGoldGiftReader:getRowById(a.indexTab[b])
a["skillIcon"..b]:loadTexture(string.format("%streasureColorGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.colorGoldGifts[a.indexTab[b]]or 0
a["lbSkillLv"..b]:setText(d.."/"..c.level)
g.util:shader(a["skillIcon"..b],(d>0 or a.proxy:isArmCanAddGift(a.arm,a.indexTab[b]))and 0 or 1,true)
end
end
function getName(a)return g.panelNameConst.petColorGoldGiftPanel end end)
_R("game/modules/armColorGold/PetColorGoldPanel",function()return function(...) module(...,_SU"tierPromotion.BaseTierPromotionPanel",_PS)
_M=getfenv(1)
ArmColorGoldUtil=_RM"armColorGold.ArmColorGoldUtil"
ArmColorGoldProxy=_RM"armColorGold.ArmColorGoldProxy"
local _TierUtil=_RU"tierPromotion.BaseTierPromotionUtil"
_TierUtil.configurePanel(_M,_TierUtil.buildTierPanelConfig("colorGold","pet",{
jsonName="UI_pet_colorGold_main",
togglePanelItem4=true,
qualityNameStroke={quality=9,color={0x66,0x2f,0x03},size=2},
prereqMaxMethod="isPurpleGoldMax",
reinforceLimitKey="pet_colorGold_limit",
reinforceLimitLang="translate_3505",
})) end end,true)
_R("game/modules/armColorGold/PetColorGoldRoutePanel",function(...) module(...,_SU"BasePanel",_PS)
ArmColorGoldProxy=_RM"armColorGold.ArmColorGoldProxy"
_B(_M,"dispose",224,"ctor",4572,"initLayout",5198)
function createEventTable(a)
local b={}
b["Button_atk"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{a.arm,1,function()
a.proxy:petChooseRoute(a.arm,1,function()
g.moduleManager.open(g.panelNameConst.petColorGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_def"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{a.arm,2,function()
a.proxy:petChooseRoute(a.arm,2,function()
g.moduleManager.open(g.panelNameConst.petColorGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_nor"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{a.arm,3,function()
a.proxy:petChooseRoute(a.arm,3,function()
g.moduleManager.open(g.panelNameConst.petColorGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_atkview"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.petColorGoldGiftPanel,{a.arm,1})
end
end
b["Button_defview"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.petColorGoldGiftPanel,{a.arm,2})
end
end
b["Button_norview"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.petColorGoldGiftPanel,{a.arm,3})
end
end
return b
end
_B(_M,"createTabSound",6062,"updateUI",2)
function getName(a)return g.panelNameConst.petColorGoldRoutePanel end end)
_R("game/modules/armColorGold/TreasureColorGoldGiftDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmColorGoldProxy=_RM"armColorGold.ArmColorGoldProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",6034,"initLayout",8080,"createEventTable",7107,"createTabSound",1979,"updateUI",7697)
function updateGift(a,b)
local c=g.databaseManager.treasureColorGoldGiftReader:getRowById(a.gift)
local d=a.arm.colorGoldGifts[a.gift]or 0
if not a.giftItem then
a.giftItem={}
for e,f in ipairs(c.giftid)do
local h=g.baseJsonUI:new("UI_arm_colorgold_gift_skill_cell")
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
_B(_M,"updateLimit",7087,"updateLimit1",7151,"getName",491) end)
_R("game/modules/armColorGold/TreasureColorGoldGiftPanel",function(...) module(...,_SM"armColorGold.ArmColorGoldGiftPanel",_PS)
_B(_M,"initLayout",8007,"createEventTable1",5656)
function resetGift(a)
if a.preview then return end
g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{a.arm,nil,function()
a.proxy:treasureResetGift(a.arm,function()
AudioEngine.playEffectByID(428)
g.alertSuspend:showAlert(lang("dota_reset_ok"))
FormationTipUtil:showFcTip()
a:close()
end)
end})
end
function onIcon(a,b)
g.moduleManager.open(g.panelNameConst.treasureColorGoldGiftDetailPanel,{a.arm,a.indexTab[b],a.preview,function()
a:updateUI()
end})
end
function updateUI(a)
a.labelPoint:setText(lang("translate_3129")..(a.arm._colorGoldGiftPoint-a.arm._colorGoldGiftPointUsed))
for b=1,17 do
local c=g.databaseManager.treasureColorGoldGiftReader:getRowById(a.indexTab[b])
a["skillIcon"..b]:loadTexture(string.format("%streasureColorGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.colorGoldGifts[a.indexTab[b]]or 0
a["lbSkillLv"..b]:setText(d.."/"..c.level)
g.util:shader(a["skillIcon"..b],(d>0 or a.proxy:isArmCanAddGift(a.arm,a.indexTab[b]))and 0 or 1,true)
end
end
function getName(a)return g.panelNameConst.treasureColorGoldGiftPanel end end)
_R("game/modules/armColorGold/TreasureColorGoldPanel",function()return function(...) module(...,_SU"tierPromotion.BaseTierPromotionPanel",_PS)
_M=getfenv(1)
ArmColorGoldUtil=_RM"armColorGold.ArmColorGoldUtil"
ArmColorGoldProxy=_RM"armColorGold.ArmColorGoldProxy"
local _TierUtil=_RU"tierPromotion.BaseTierPromotionUtil"
_TierUtil.configurePanel(_M,_TierUtil.buildTierPanelConfig("colorGold","treasure",{
jsonName="UI_treasure_colorGold_main",
qualityNameStroke={quality=9,color={0x66,0x2f,0x03},size=2},
})) end end,true)
_R("game/modules/armColorGold/TreasureColorGoldRoutePanel",function(...) module(...,_SU"BasePanel",_PS)
ArmColorGoldProxy=_RM"armColorGold.ArmColorGoldProxy"
_B(_M,"dispose",224,"ctor",4572,"initLayout",5198)
function createEventTable(a)
local b={}
b["Button_atk"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{a.arm,1,function()
a.proxy:treasureChooseRoute(a.arm,1,function()
g.moduleManager.open(g.panelNameConst.treasureColorGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_def"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{a.arm,2,function()
a.proxy:treasureChooseRoute(a.arm,2,function()
g.moduleManager.open(g.panelNameConst.treasureColorGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_nor"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{a.arm,3,function()
a.proxy:treasureChooseRoute(a.arm,3,function()
g.moduleManager.open(g.panelNameConst.treasureColorGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_atkview"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.treasureColorGoldGiftPanel,{a.arm,1})
end
end
b["Button_defview"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.treasureColorGoldGiftPanel,{a.arm,2})
end
end
b["Button_norview"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.treasureColorGoldGiftPanel,{a.arm,3})
end
end
return b
end
_B(_M,"createTabSound",6062,"updateUI",2)
function getName(a)return g.panelNameConst.treasureColorGoldRoutePanel end end)
_R("game/modules/armColorGold/component/ArmColorGoldAttrItemAttr",function(...) module(...,_SU"BaseUI",_PS)
ArmColorGoldUtil=_RM"armColorGold.ArmColorGoldUtil"
_B(_M,"ctor",152,"initLayout",6233)
function setData(a,b)
local c=a.panel:getSize()
a.data=b
a.panel:getUIByName("Label_layer_before"):setText(string.format(lang("translate_1776"),b["rank"]-1))
a.panel:getUIByName("Label_layer_after"):setText(string.format(lang("translate_1776"),b["rank"]))
local d,e=ArmColorGoldUtil:getAttr(b.arm,b["rank"]-1,0)
local f=ArmColorGoldUtil:getAttr(b.arm,b["rank"],0)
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
_R("game/modules/armColorGold/component/ArmColorGoldAttrItemCost",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152,"initLayout",7258)
function setData(a,b)
local c=a.panel:getSize()
a.data=b
a.rank=b.rank-1
a.arm=b.arm
local d=a.arm.dbItem["colorGold_cost_item"][1][1]
local e=a.arm.dbItem["colorGold_cost_num"]
local f=a.arm.dbItem["colorGold_cost_item"][1][2]
local h=a.arm.dbItem["colorGold_cost_num"]
for i=1,8 do
local j=a.rank
if i==8 then
j=j+1
end
a["_lblLevel"..i]:setText(string.format(lang("translate_2457"),j,i%8))
a["_lblItemName"..i]:setText(g.itemFactory:getRecord(d).name)
a["_lblNum"..i]:setText("×"..e[a.rank*8+i][1])
end
a["_lblItemName9"]:setText(g.itemFactory:getRecord(f).name)
a["_lblNum9"]:setText("×"..h[a.rank*8+8][2])
end
_B(_M,"createInstance",239) end)
_R("game/modules/armColorGold/component/ArmColorGoldSuitTipsAttrItem",function(...) module(...,_SU"BaseUI",_PS)
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
_labelHeight=30
_titleHeight=30
_bottomHeight=0
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_arm_colorGold_suit")
a.panel_title=a.panel:getUIByName("Panel_4")
a:addChild(a.panel)
end
_B(_M,"setDataTips",8379,"setDataPreview",8399,"setDataInfo",8382) end)
_R("game/modules/armColorGold/component/ArmColorGoldSuitTipsSkillItem",function(...) module(...,_SU"BaseUI",_PS)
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
c=c..lang("translate_2846")..a.suitNum..lang("translate_3145")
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
_R("game/modules/armColorGold/component/AwakeColorGoldAttrItemCost",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_jewel_colorGold_attr2")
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
_B(_M,"setData",8143,"createInstance",239) end)
_R("game/modules/armColorGold/component/PetColorGoldAttrItemCost",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152,"initLayout",6962)
function setData(a,b)
local c=a.panel:getSize()
a.data=b
a.rank=b.rank-1
a.arm=b.arm
local d=a.arm.dbItem["colorGold_cost_item"]
local e=a.arm.dbItem["colorGold_cost_num"]
local f=a.arm.dbItem["colorGold_cost_item2"]
local h=a.arm.dbItem["colorGold_cost_item2"]
for i=1,8 do
local j=a.rank
if i==8 then
j=j+1
end
a["_lblLevel"..i]:setText(string.format(lang("translate_2457"),j,i%8))
local k=i+(i-1-(i-1)%4)/4
a["_lblItemName"..k]:setText(g.itemFactory:getRecord(d).name)
a["_lblNum"..k]:setText("×"..e[a.rank*8+i])
if i%4==0 then
a["_lblItemName"..k+1]:setText(f[a.rank*8+i][1]<=0 and""or g.itemFactory:getRecord(f[a.rank*8+i][1]).name)
a["_lblNum"..k+1]:setText("×"..h[a.rank*8+i][2])
end
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/armColorGold/component/PetColorGoldItemSkill",function(...) module(...,_SU"BaseUI",_PS)
PetGoldItemSkillItem=_RM"armPurpleGold.component.PetPurpleGoldItemSkillItem"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_pet_colorGold_caijin_skill_title")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.titlePanel=a.panel:getUIByName("Panel_4")
a._container=a.panel:getUIByName("Panel_container")
end
_B(_M,"createInstance",239,"setData",1265,"addSkillItem",7527,"update",2) end)
_R("game/modules/armColorGold/component/TreasureColorGoldAttrItemCost",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_treasure_colorGold_attr2")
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
_B(_M,"setData",8143,"createInstance",239) end)
