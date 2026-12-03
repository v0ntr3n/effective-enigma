local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/armTrayGold/ArmTrayGoldAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmTrayGoldAttrItemAttr=_RM"armTrayGold.component.ArmTrayGoldAttrItemAttr"
ArmTrayGoldAttrItemCost=_RM"armTrayGold.component.ArmTrayGoldAttrItemCost"
AwakeTrayGoldAttrItemCost=_RM"armTrayGold.component.AwakeTrayGoldAttrItemCost"
TreasureTrayGoldAttrItemCost=_RM"armTrayGold.component.TreasureTrayGoldAttrItemCost"
PetTrayGoldAttrItemCost=_RM"armTrayGold.component.PetTrayGoldAttrItemCost"
GodArmTrayGoldAttrItemCost=_RM"godArm.component.attr.GodArmTrayGoldAttrItemCost"
ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"
ArmConst=_RC"ArmConst"
TabButtonList=_RU"TabButtonList"
_B(_M,"ctor",4225)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_arm_traygold_data")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_tupodesc")
a._btnAttr=a.panel:getUIByName("Button_shuxing")
a._btnCost=a.panel:getUIByName("Button_xiaohao")
local b=a.panel:getUIByName("Label_title")
local c=a.args.arm
a.title=lang("ui_226")
if ArmConst.isTreasure(c.type)then
b:setText(lang("ui_2942"))
a.title=lang("translate_642")
elseif ArmConst.isAwake(c.type)then
b:setText(lang("ui_2737"))
a.title=lang("arm_17")
elseif ArmConst.isGodArm(c.type)then
b:setText(lang("translate_2499"))
a.title=lang("translate_2498")
elseif ArmConst.isPet(c.type)then
b:setText(lang("translate_2090"))
a.title=lang("translate_2540")
elseif ArmConst.isArm(c.type)then
b:setText(lang("translate_2041"))
end
end
function _onAttr(a)
a.listView:removeAllItems()
local b
b=ArmTrayGoldAttrItemAttr:new()
b:setData(a.args)
a.listView:pushBackCustomItem(b)
if a.args["trayGold_union"]then
local c=ArmJiBanPanel:new()
c:setData(a.args["trayGold_union"],a.title)
a.listView:pushBackCustomItem(c)
end
end
function _onCost(a)
a.listView:removeAllItems()
local b=a.args.arm
if ArmConst.isArm(b.type)then
local c=ArmTrayGoldAttrItemCost:new()
c:setData(a.args)
a.listView:pushBackCustomItem(c)
elseif ArmConst.isAwake(b.type)then
local d=AwakeTrayGoldAttrItemCost:new()
d:setData(a.args)
a.listView:pushBackCustomItem(d)
elseif ArmConst.isTreasure(b.type)then
local e=TreasureTrayGoldAttrItemCost:new()
e:setData(a.args)
a.listView:pushBackCustomItem(e)
elseif ArmConst.isGodArm(b.type)then
local f=GodArmTrayGoldAttrItemCost:new()
f:setData(a.args)
a.listView:pushBackCustomItem(f)
elseif ArmConst.isPet(b.type)then
local g=PetTrayGoldAttrItemCost:new()
g:setData(a.args)
a.listView:pushBackCustomItem(g)
end
end
_B(_M,"_initButtons",7508)
function getName(a)return g.panelNameConst.armTrayGoldAttrPanel end end)
_R("game/modules/armTrayGold/ArmTrayGoldChangeRoutePanel",function(...) module(...,_SU"BasePanel",_PS)
NAME={lang("ui_1016"),lang("ui_791"),lang("translate_3123")}
_B(_M,"ctor",5481,"initLayout",6489,"createEventTable",4189,"onConfirm",1776,"createTabSound",3341)
function getName(a)return g.panelNameConst.armTrayGoldChangeRoutePanel end
_B(_M,"dispose",224)
function initDes(a)
if a.arm.trayGoldRoute>0 then
local b=lang("translate_3124")
local c=NAME[a.arm.trayGoldRoute]
a.labelDes:setText(string.format(b,c))
local d=g.mainData.userdata.currentConfig.trayGold_reset
a.labelGold:setText(d)
a.panelCost:setVisible(true)
elseif a.trayGoldRoute then
local e=lang("translate_2822")
local f=NAME[a.trayGoldRoute]
a.labelDes:setText(string.format(e,f))
a.panelCost:setVisible(false)
end
end end)
_R("game/modules/armTrayGold/ArmTrayGoldGiftDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmTrayGoldProxy=_RM"armTrayGold.ArmTrayGoldProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",6035)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_arm_traygold_gift_skill")
a:addWidget(a.panel)
a.labelName=a.panel:getUIByName("Label_skillname")
a.labelTips=a.panel:getUIByName("Label_tips")
a.labelLevel=a.panel:getUIByName("Label_skill")
a.listView=a.panel:getUIByName("ListView_des")
a.imageIcon=a.panel:getUIByName("Image_skillicon")
a.labelCost=a.panel:getUIByName("Label_cost")
a.labelLimit=a.panel:getUIByName("Label_active_limit")
a.labelLimitNum=a.panel:getUIByName("Label_limitnum")
a.labelLimit1=a.panel:getUIByName("Label_active_limit_1")
a.labelLimit1Num=a.panel:getUIByName("Label_limitnum_1")
g.util.addLabelStroke(a.labelName,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelTips,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelLevel,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelCost,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelLimit,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelLimit1,ccc3(0x9e,0x29,0x1b))
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:updateUI(true)
end
_B(_M,"createEventTable",7103,"createTabSound",1979)
function updateUI(a,b)
local c=g.databaseManager.armTrayGoldGiftReader:getRowById(a.gift)
a.imageIcon:loadTexture(string.format("%sarmTrayGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.trayGoldGifts[a.gift]or 0
a.labelLevel:setText(d.."/"..c.level)
a.labelName:setText(c.name)
local e,f=a.proxy:isArmCanAddGift(a.arm,a.gift)
a.labelTips:setText(f~=lang("translate_3126")and f or"")
a.labelCost:setText((e or f==lang("translate_3126"))and lang("translate_3127")..c.cost[d+1]or"")
a:updateGift(b)
a:updateLimit()
a:updateLimit1()
end
function updateGift(a,b)
local c=g.databaseManager.armTrayGoldGiftReader:getRowById(a.gift)
local d=a.arm.trayGoldGifts[a.gift]or 0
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
local b=g.databaseManager.armTrayGoldGiftReader:getRowById(a.gift)
local c=b.max_time
if not c then
a.labelLimit:setVisible(false)
a.labelLimitNum:setVisible(false)
return
end
local d=a.proxy:getFormationTrayGoldGiftNum(a.gift)
a.labelLimitNum:setText(d.."/"..c)
if d>c then
a.labelLimitNum:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimitNum:setColor(ccc3(0x2f,0xf1,0x35))
end
end
function updateLimit1(a)
local b=g.databaseManager.armTrayGoldGiftReader:getRowById(a.gift)
local c=b.general_max_limit
if not c then
a.labelLimit1:setVisible(false)
a.labelLimit1Num:setVisible(false)
return
end
local d=a.proxy:getPositionTrayGoldGiftNum(a.arm,a.gift)
a.labelLimit1Num:setText(d.."/"..c)
if d>c then
a.labelLimit1Num:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimit1Num:setColor(ccc3(0x2f,0xf1,0x35))
end
end
function getName(a)return g.panelNameConst.armTrayGoldGiftDetailPanel end end)
_R("game/modules/armTrayGold/ArmTrayGoldGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmTrayGoldProxy=_RM"armTrayGold.ArmTrayGoldProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224)
function ctor(a,b,c)
super.ctor(a,b,c)
a.arm=c[1]
a.preview=c[2]
a.proxy=ArmTrayGoldProxy:ins()
a.indexTab=(a.arm.dbItem.trayGoldgift or a.arm.dbItem.traygift)[a.preview or a.arm.trayGoldRoute]
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_arm_traygold_gift")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_85")
a.labelPoint=a.panel:getUIByName("Label_giftpoint")
a.panel:getUIByName("Panel_top"):setTouchEnabled(false)
a.panelGift=g.baseJsonUI:new("UI_jewel_trayGold_gift_cell")
a.listView:pushBackCustomItem(a.panelGift)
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
b["Button_more"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,128)end
return b
end
_B(_M,"createTabSound1",4368,"createEventTable2",4112,"createTabSound2",3611)
function resetGift(a)
if a.preview then return end
g.moduleManager.open(g.panelNameConst.armTrayGoldChangeRoutePanel,{a.arm,nil,function()
a.proxy:armResetGift(a.arm,function()
AudioEngine.playEffectByID(428)
g.alertSuspend:showAlert(lang("dota_reset_ok"))
FormationTipUtil:showFcTip()
a:close()
end)
end})
end
function onIcon(a,b)
g.moduleManager.open(g.panelNameConst.armTrayGoldGiftDetailPanel,{a.arm,a.indexTab[b],a.preview,function()
a:updateUI()
end})
end
function updateUI(a)
a.labelPoint:setText(lang("translate_3129")..(a.arm._trayGoldGiftPoint-a.arm._trayGoldGiftPointUsed))
for b=1,17 do
local c=g.databaseManager.armTrayGoldGiftReader:getRowById(a.indexTab[b])
a["skillIcon"..b]:loadTexture(string.format("%sarmTrayGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.trayGoldGifts[a.indexTab[b]]or 0
a["lbSkillLv"..b]:setText(d.."/"..c.level)
g.util:shader(a["skillIcon"..b],(d>0 or a.proxy:isArmCanAddGift(a.arm,a.indexTab[b]))and 0 or 1,true)
end
end
function getName(a)return g.panelNameConst.armTrayGoldGiftPanel end end)
_R("game/modules/armTrayGold/ArmTrayGoldNewArmPanel",function(...) module(...,_SU"BasePanel",_PS)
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
PetGoldItemSkill=_RM"armTrayGold.component.PetTrayGoldItemSkill"
TemplateItem=_RS"item.TemplateItem"
ArmPurpleGoldSuitTipsSkillItem=_RM"armPurpleGold.component.ArmPurpleGoldSuitTipsSkillItem"
ArmPurpleGoldSuitTipsAttrItem=_RM"armPurpleGold.component.ArmPurpleGoldSuitTipsAttrItem"
ArmColorGoldSuitTipsSkillItem=_RM"armColorGold.component.ArmColorGoldSuitTipsSkillItem"
ArmColorGoldSuitTipsAttrItem=_RM"armColorGold.component.ArmColorGoldSuitTipsAttrItem"
ArmTrayGoldSuitTipsSkillItem=_RM"armTrayGold.component.ArmTrayGoldSuitTipsSkillItem"
ArmTrayGoldSuitTipsAttrItem=_RM"armTrayGold.component.ArmTrayGoldSuitTipsAttrItem"
_B(_M,"dispose",3912,"ctor",3758)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_jewel_trayGold_preview")
a.panel:getUIByName("Panel_2"):setTouchEnabled(false)
a.panel:getUIByName("Image_bg2"):setTouchEnabled(true)
a:addWidget(a.panel)
a._lb_name=a.panel:getUIByName("Label_heroname")
a.listView=a.panel:getUIByName("ListView_newhero_des")
a._panel_arm=a.panel:getUIByName("Panel_hero")
local b=lang("ui_4344")
local c=a.panel:getUIByName("Label_title")
c:setText(b)
local d=""
local e=0
local f=nil
if a.arm:isTrayGoldMax()then
d=a.arm["dbItem"]["name"]
f=a.arm["dbItem"]["id"]
e=a.arm["dbItem"].item_class
else
local h=a.arm["dbItem"]["after_trayGold"]
local i=g.itemFactory:getRecord(h)
d=i["name"]
f=i["id"]
e=i.item_class
end
a._lb_name:setText(d)
local j=ccc3(g.qualityColourConst.getColourByQualityId(11))
a._lb_name:setColor(j)
g.util.addLabelStroke(a._lb_name,ccc3(0x29,0x1d,0x1d),2)
a:addArmIcon(f)
if ArmConst.isArm(a.arm.type)then
a:initArmAttr(f)
else
if(ArmConst.isPet(a.arm.type))then
local k=a.arm.dbItem.trayGold_skill
if k then
local l=PetGoldItemSkill:new()
l:setData({k})
a.listView:pushBackCustomItem(l)
end
end
local m=ArmJiBanPanel:new()
local n=lang("ui_226")
if(ArmConst.isAwake(a.arm.type))then
n=lang("arm_17")
local o=a.arm["dbItem"]["trayGold_union1"]
m:setData(o,n)
a.listView:pushBackCustomItem(m)
elseif(ArmConst.isTreasure(a.arm.type))then
n=lang("translate_642")
local p={}
if a.arm:isTrayGoldMax()then
gold_union=a.arm["dbItem"]["trayGold_union1"]
else
local q=g.itemFactory:getRecord(a.arm["dbItem"]["after_trayGold"])
gold_union=q["trayGold_union1"]
end
m:setData(gold_union,n)
a.listView:pushBackCustomItem(m)
elseif ArmConst.isGodArm(a.arm.type)then
local r=a.arm.dbItem
if not a.arm:isTrayGoldMax()then
r=g.itemFactory:getRecord(a.arm["dbItem"]["after_trayGold"])
end
m=GodArmInfoItemUnion:new()
m:setDbItem(r)
a.listView:pushBackCustomItem(m)
elseif ArmConst.isArm(a.arm.type)then
n=lang("translate_643")
local s={}
if a.arm:isPurpleGoldMax()then
gold_union=a.arm["dbItem"]["union_hero"]
else
local t=g.itemFactory:getRecord(a.arm["dbItem"]["after_purpleGold"])
gold_union=t["union_hero"]
end
m:setData(gold_union,n)
a.listView:pushBackCustomItem(m)
else
local u=g.itemFactory:getItemTypeByTid(a.arm.dbItem.id)
if g.itemConsts.ITEM_TYPE_BROCHURE==u then
if a.arm["dbItem"]["purpleGold_gift"..a.arm.route]and#a.arm["dbItem"]["purpleGold_gift"..a.arm.route]>0 then
local v=ArmPurpleGoldAttrItemGift:new()
v:setData(a.arm["dbItem"]["purpleGold_gift"..a.arm.route])
a.listView:pushBackCustomItem(v)
end
local w=a.arm.dbItem.trayGold_skill
if w then
local x=PetGoldItemSkill:new()
x:setData({w})
a.listView:pushBackCustomItem(x)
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
x:setData({record=g.databaseManager.herogiftReader:getRowById(w),suitNum=u})
a.listView:pushBackCustomItem(x)
end
end
local y=g.databaseManager.suitReader:getRowById(d)
local z=y.lock_num
local A={}
for B,C in ipairs(z)do
A[C]={y["astAttr"..B],y["super_astAttr"..B]}
end
i=ArmPurpleGoldSuitTipsAttrItem:new()
i:setDataInfo(A,0,d)
a.listView:pushBackCustomItem(i)
d=b.colorGoldsuit_base_id
y=g.databaseManager.suitReader:getRowById(d)
z=y.lock_num
local D={}
for E,F in ipairs(z)do
D[F]={y["astAttr"..E],y["super_astAttr"..E]}
end
i=ArmColorGoldSuitTipsAttrItem:new()
i:setDataInfo(D,0,d)
a.listView:pushBackCustomItem(i)
d=a.arm.dbItem.trayGoldsuit_base_id
y=g.databaseManager.suitReader:getRowById(d)
z=y.lock_num
local G={}
for H,I in ipairs(z)do
G[I]={y["astAttr"..H],y["super_astAttr"..H]}
end
i=ArmTrayGoldSuitTipsAttrItem:new()
i:setDataInfo(G,e,d)
a.listView:pushBackCustomItem(i)
end
_B(_M,"initArmAttr",8402,"getSuitAttr",7221)
function getName(a)return g.panelNameConst.armTrayGoldNewArmPanel end end)
_R("game/modules/armTrayGold/ArmTrayGoldOkPanel",function(...) module(...,_SM"armRed.ArmToRedOkPanel",_PS)ArmConst=_RC"ArmConst"ArmRedProxy=_RM"armRed.ArmRedProxy"jinengjiesuoTX="common/jinengjiesuoTX"
_B(_M,"loadRes",2420,"removeRes",2423,"parseArgs",4940)
function updateValue(a)if ArmConst.isTreasure(a.arm.type)then a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_zunhua"))elseif ArmConst.isGodArm(a.arm.type)then a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_zunhua"))elseif ArmConst.isPet(a.arm.type)then a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_zunhua"))else a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_zunhua"))end local b if a.skill_id then skillId=a.skill_id a.haveGift=true a.isSkill=true local c=g.databaseManager.skillPetReader:getRowById(skillId)a.iconQuality=ImageView:create()a.iconQuality:ignoreContentAdaptWithSize(false)a.panel_skill:addChild(a.iconQuality)a._frame=g.util:getColorBgPathByQuality(c.quality)a.iconQuality:loadTexture(a._frame)a.iconQuality:setSize(CCSize(80,80))a.iconQuality:setAnchorPoint(ccp(.5,.5))a.iconQuality:setScale(0)a.imgSkill=ImageView:create()a.imgSkill:ignoreContentAdaptWithSize(false)a.imgSkill:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,c.icon))a.imgSkill:setSize(CCSize(80,80))a.iconQuality:addChild(a.imgSkill)a.imgSkill:setAnchorPoint(ccp(.5,.5))a.label_unlock:setText" "a.label_des:setText" "a.des=nil if c.add_trigger_skill then local d=g.databaseManager.skillReader:getRowById(c.add_trigger_skill)local e=a:getSkillDes(d,1)a.des=e else for f,h in ipairs(c.attri_ids)do local i=g.databaseManager.affixReader:getName(h[1])local j=g.databaseManager.affixReader:getShowValue(h[1],h[2])if a.des then a.des=string.format("%s,%s:+%s",a.des,i,j)else a.des=string.format("%s:+%s",i,j)end end end else if b then a.haveGift=true local k=g.databaseManager.herogiftReader:getRowById(b)a.label_unlock:setText(k.name)a.label_des:setText" "a.des=k.des else a.haveGift=false a.panel_gift:setVisible(false)end end local l=a.arm.trayGold_rank a.labelName1:setColor(ccc3(0xff,0x8a,0x00))a.labelName2:setColor(ccc3(0xff,0x8a,0x00))local m=lang"translate_3726"a.labelName1:setText(string.format(m,l-1))a.labelName2:setText(string.format(m,l))a.attr_add={}for n=1,4 do local o=a[string.format("label_attrName%s",n)]local p=a[string.format("label_attrBefore%s",n)]local q=a[string.format("label_attrAfter%s",n)]local r=a[string.format("label_num%s",n)]local s=a[string.format("image_point%s",n)]local t=a[string.format("image_add%s",n)]local u=a.attr_after[n]if u and u[1]<9999999 then local v=u[1]local w=g.databaseManager.affixReader:getName(v)local x=a.attr_before[v]or 0 local y=u[2]o:setText(w)p:setText(x)q:setText(y)r:setText(0)a.attr_add[n]=y-x s:setVisible(true)t:setVisible(true)else o:setText""p:setText""q:setText""r:setText""s:setVisible(false)t:setVisible(false)end end end
_B(_M,"getSkillDes",6091,"getSkillValue",4143,"playEffect",7469,"playSkillAction",7938)
function getName(a)return g.panelNameConst.armTrayGoldOkPanel end
_B(_M,"close",2271) end)
_R("game/modules/armTrayGold/ArmTrayGoldPanel",function()return function(...) module(...,_SU"tierPromotion.BaseTierPromotionPanel",_PS)
_M=getfenv(1)
ArmTrayGoldUtil=_RM"armTrayGold.ArmTrayGoldUtil"
ArmTrayGoldProxy=_RM"armTrayGold.ArmTrayGoldProxy"
local _TierUtil=_RU"tierPromotion.BaseTierPromotionUtil"
_TierUtil.configurePanel(_M,_TierUtil.buildTierPanelConfig("trayGold","arm",{
jsonName="UI_arm_traygold_main",
resList={"common/zijin_baoshiTX","common/zijin_xuanwoTX","common/zijinpingTX_yan","common/zijin_mowangTX1","common/anjinTX_dianliang2","common/anjinTX_dianliang1","common/fushi_xin"},
hasItem2Bg=true,
hasCoinBg=true,
hideCopperOnCannotUp=true,
strokeGiftAndAttrRows=false,
playRankEffectOnInit=false,
playRankEffectOnRankUp=false,
armBgPos={0,-80},
sufficientColor={0xce,0xba,0xad},
completeTitleLang="ui_3399",
prereqFailLang="translate_4191",
reinforceLimitKey="arm_trayGold_limit",
reinforceLimitLang="translate_4188",
progressLimitKey="arm_trayGold_limit2",
progressLimitLang="translate_4190",
formationMaxCallback=true,
})) end end,true)
_R("game/modules/armTrayGold/ArmTrayGoldProxy",function(...) module(...,_SC"BaseProxy",_PS)
ArmConst=_RC"ArmConst"
BagConsts=_RM"bag.BagConst.BagConsts"
_B(_M,"ins",951,"ctor",223)
function sendArmToTrayGold(a,b,c)
if(a:isArmCanToTrayGold(b,true)==false)then
return
end
if b.formationPos then
local d=require("game.modules.formation.FormationProxy"):ins()
local e=b.formationPos
d:getCurrentArms(e)
end
g.network:sendMsg("forge.toNirvanaGoldArm",function(d,e)
a:onToTrayGold(d,e,b,c)
end,{b.id})
return true
end
function sendAwakeToTrayGold(a,b,c)
if(a:isAwakeCanToTrayGold(b,true)==false)then
return
end
g.network:sendMsg("forge.toNirvanaGoldAwake",function(d,e)
a:onToTrayGold(d,e,b,c)
end,{b.id})
return true
end
function sendTreasureToTrayGold(a,b,c)
if(a:isTreasureCanToTrayGold(b,true)==false)then
return
end
g.network:sendMsg("forge.toNirvanaGoldTreasure",function(d,e)
a:onToTrayGold(d,e,b,c)
end,{b.id})
return true
end
function sendPetToTrayGold(a,b,c)
if(a:isPetCanToTrayGold(b,true)==false)then
return
end
g.network:sendMsg("forge.toNirvanaGoldPet",function(d,e)
a:onToTrayGold(d,e,b,c)
end,{b.id})
return true
end
_B(_M,"isArmCanToTrayGold",8347,"isAwakeCanToTrayGold",8267,"isTreasureCanToTrayGold",8268,"isPetCanToTrayGold",8367,"isArmCanEnterTrayGold",6562,"isAwakeCanEnterTrayGold",6563,"isTreasureCanEnterTrayGold",6564,"isPetCanEnterTrayGold",6565,"onToTrayGold",7740,"armChangeRoute",6538,"awakeChangeRoute",6539,"treasureChangeRoute",6541,"petChangeRoute",6540,"onArmChangeRoute",6511,"onAwakeChangeRoute",6511,"onTreasureChangeRoute",6511,"onPetChangeRoute",6511)
function armChooseRoute(a,b,c,d)
g.network:sendMsg("forge.chooseNirvanaGoldArmRoute",function(e,f)
a:onArmChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function awakeChooseRoute(a,b,c,d)
g.network:sendMsg("forge.chooseNirvanaGoldAwakeRoute",function(e,f)
a:onAwakeChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function treasureChooseRoute(a,b,c,d)
g.network:sendMsg("forge.chooseNirvanaGoldTreasureRoute",function(e,f)
a:onTreasureChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function petChooseRoute(a,b,c,d)
g.network:sendMsg("forge.chooseNirvanaGoldPetRoute",function(e,f)
a:onPetChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
_B(_M,"onArmChooseRoute",4832,"onTreasureChooseRoute",4832,"onAwakeChooseRoute",4832,"onPetChooseRoute",4832)
function armResetGift(a,b,c)
if(not b.trayGoldRoute or b.trayGoldRoute==0)then
return
end
local d=g.mainData.userdata.currentConfig.trayGold_reset
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then
return false
end
g.network:sendMsg("forge.resetNirvanaGoldArmGift",function(d,e)
a:onArmResetGift(b,c)
end,{b.id})
end
function awakeResetGift(a,b,c)
if(not b.trayGoldRoute or b.trayGoldRoute==0)then
return
end
local d=g.mainData.userdata.currentConfig.trayGold_reset
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then
return false
end
g.network:sendMsg("forge.resetNirvanaGoldAwakeGift",function(d,e)
a:onAwakeResetGift(b,c)
end,{b.id})
end
function treasureResetGift(a,b,c)
if(not b.trayGoldRoute or b.trayGoldRoute==0)then
return
end
local d=g.mainData.userdata.currentConfig.trayGold_reset
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then
return false
end
g.network:sendMsg("forge.resetNirvanaGoldTreasureGift",function(d,e)
a:onTreasureResetGift(b,c)
end,{b.id})
end
function petResetGift(a,b,c)
if(not b.trayGoldRoute or b.trayGoldRoute==0)then
return
end
local d=g.mainData.userdata.currentConfig.trayGold_reset
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then
return false
end
g.network:sendMsg("forge.resetNirvanaGoldPetGift",function(d,e)
a:onPetResetGift(b,c)
end,{b.id})
end
_B(_M,"onArmResetGift",6631,"onAwakeResetGift",6631,"onTreasureResetGift",6631,"onPetResetGift",6631)
function armAddGift(a,b,c,d)
if(a:isArmCanAddGift(b,c)==false)then
return
end
g.network:sendMsg("forge.addNirvanaGoldArmGift",function(e,f)
a:onArmAddGift(b,c,d)
end,{b.id,c})
end
function awakeAddGift(a,b,c,d)
if(a:isAwakeCanAddGift(b,c)==false)then
return
end
g.network:sendMsg("forge.addNirvanaGoldAwakeGift",function(e,f)
a:onAwakeAddGift(b,c,d)
end,{b.id,c})
end
function treasureAddGift(a,b,c,d)
if(a:isTreasureCanAddGift(b,c)==false)then
return
end
g.network:sendMsg("forge.addNirvanaGoldTreasureGift",function(e,f)
a:onTreasureAddGift(b,c,d)
end,{b.id,c})
end
function petAddGift(a,b,c,d)
if(a:isPetCanAddGift(b,c)==false)then
return
end
g.network:sendMsg("forge.addNirvanaGoldPetGift",function(e,f)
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
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
sendNotification(g.noteConst.TRAY_GOLD_GIFT_CHANGE)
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
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
sendNotification(g.noteConst.TRAY_GOLD_GIFT_CHANGE)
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
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
sendNotification(g.noteConst.TRAY_GOLD_GIFT_CHANGE)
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
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
sendNotification(g.noteConst.TRAY_GOLD_GIFT_CHANGE)
if d then
d()
end
end
_B(_M,"isArmCanAddGift",8042,"isAwakeCanAddGift",8044,"isTreasureCanAddGift",8048,"isPetCanAddGift",8046,"isGiftRedPoint",8073,"getFormationTrayGoldGiftNum",5666,"getFormationAwakeTrayGoldGiftNum",5673,"getFormationTreasureTrayGoldGiftNum",5677,"getFormationPetTrayGoldGiftNum",5675,"getPositionTrayGoldGiftNum",6321) end)
_R("game/modules/armTrayGold/ArmTrayGoldRoutePanel",function(...) module(...,_SU"BasePanel",_PS)
ArmTrayGoldProxy=_RM"armTrayGold.ArmTrayGoldProxy"
_B(_M,"dispose",224,"ctor",4573,"initLayout",5199)
function createEventTable(a)
local b={}
b["Button_atk"]=function()
if a.arm.trayGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armTrayGoldChangeRoutePanel,{a.arm,1,function()
a.proxy:armChooseRoute(a.arm,1,function()
g.moduleManager.open(g.panelNameConst.armTrayGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_def"]=function()
if a.arm.trayGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armTrayGoldChangeRoutePanel,{a.arm,2,function()
a.proxy:armChooseRoute(a.arm,2,function()
g.moduleManager.open(g.panelNameConst.armTrayGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_nor"]=function()
if a.arm.trayGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armTrayGoldChangeRoutePanel,{a.arm,3,function()
a.proxy:armChooseRoute(a.arm,3,function()
g.moduleManager.open(g.panelNameConst.armTrayGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_atkview"]=function()
if a.arm.trayGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armTrayGoldGiftPanel,{a.arm,1})
end
end
b["Button_defview"]=function()
if a.arm.trayGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armTrayGoldGiftPanel,{a.arm,2})
end
end
b["Button_norview"]=function()
if a.arm.trayGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armTrayGoldGiftPanel,{a.arm,3})
end
end
return b
end
_B(_M,"createTabSound",6062,"updateUI",2)
function getName(a)return g.panelNameConst.armTrayGoldRoutePanel end end)
_R("game/modules/armTrayGold/ArmTrayGoldSuitTipsPanel",function(...) module(...,_SU"tierPromotion.BaseTierPromotionUtil",_PS)
_M=getfenv(1)
ArmTrayGoldSuitTipsSkillItem=_RM"armTrayGold.component.ArmTrayGoldSuitTipsSkillItem"
ArmTrayGoldSuitTipsAttrItem=_RM"armTrayGold.component.ArmTrayGoldSuitTipsAttrItem"
_skillItemField="ArmTrayGoldSuitTipsSkillItem"
_attrItemField="ArmTrayGoldSuitTipsAttrItem"
_panelNameKey="armTrayGoldSuitTipsPanel" end)
_R("game/modules/armTrayGold/ArmTrayGoldUtil",function(...) module(...,seeall("lib.Class"),_PS)ArmConst=_RC"ArmConst"
function getAttr(a,b,c,d)
local e=b["dbItem"]
local f={}
local h=b["type"]
if ArmConst.isAwake(h)then
local i=g.mainData.userdata.currentConfig["jewel_trayGold_number"]
if c==i[1]then
d=0
end
local j=c*(i[2])+d
for k=1,j do
local l=k
local m=g.databaseManager.awakeTrayGoldUpReader:getRowById(l)
local n=m["trayGold_atts"]or{}
for o,p in pairs(n)do
a:_addValue(p[1],p[2],f)
end
local q=m["trayGold_all_atts"]or{}
for r,s in pairs(q)do
a:_addValue(s[1],s[2],f)
end
end
elseif ArmConst.isTreasure(h)then
local t=g.mainData.userdata.currentConfig["treasure_trayGold_number"]
if c==t[1]then
d=0
end
local u=c*(t[2])+d
for v=1,u do
local w=v
local x=g.databaseManager.treasureTrayGoldUpReader:getRowById(w)
local y=x["trayGold_atts"]or{}
for z,A in pairs(y)do
a:_addValue(A[1],A[2],f)
end
local B=x["trayGold_all_atts"]or{}
for C,D in pairs(B)do
a:_addValue(D[1],D[2],f)
end
end
elseif ArmConst.isPet(h)then
local E=g.mainData.userdata.currentConfig["pet_trayGold_number"]
if c==E[1]then
d=0
end
local F=c*(E[2])+d
local G=b.route or 0
for H=1,F do
local I=H
local J=g.databaseManager.petTrayGoldUpReader:getRowById(I)
local K=J["trayGold_atts"]or{}
for L,M in pairs(K)do
a:_addValue(M[1],M[2],f)
end
local N=J["trayGold_all_atts"]or{}
for O,P in pairs(N)do
a:_addValue(P[1],P[2],f)
end
end
elseif ArmConst.isArm(h)then
local Q=g.mainData.userdata.currentConfig["arm_trayGold_number"]
if c==Q[1]then
d=0
end
local R=c*(Q[2])+d
for S=1,R do
local T=S
local U=g.databaseManager.armTrayGoldUpReader:getRowById(T)
local V=U["trayGold_atts"]or{}
for W,X in pairs(V)do
a:_addValue(X[1],X[2],f)
end
local Y=U["trayGold_all_atts"]or{}
for Z,aa in pairs(Y)do
a:_addValue(aa[1],aa[2],f)
end
end
elseif ArmConst.isGodArm(h)then
local ab=g.mainData.userdata.currentConfig["godarm_trayGold_number"]
if c==ab[1]then
d=0
end
local ac=c*(ab[2])+d
for ad=1,ac do
local ae=ad
local af=g.databaseManager.godArmTrayGoldUpReader:getRowById(ae)
local ag=af["trayGold_atts"]or{}
for ah,ai in pairs(ag)do
a:_addValue(ai[1],ai[2],f)
end
local aj=af["trayGold_all_atts"]or{}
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
_R("game/modules/armTrayGold/AwakeTrayGoldGiftDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmTrayGoldProxy=_RM"armTrayGold.ArmTrayGoldProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",6035)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_jewel_trayGold_gift_skill")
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
_B(_M,"createEventTable",7104,"createTabSound",1979)
function updateUI(a,b)
local c=g.databaseManager.awakeTrayGoldGiftReader:getRowById(a.gift)
a.imageIcon:loadTexture(string.format("%sjewelTrayGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.trayGoldGifts[a.gift]or 0
a.labelLevel:setText(d.."/"..c.level)
a.labelName:setText(c.name)
local e,f=a.proxy:isAwakeCanAddGift(a.arm,a.gift)
a.labelTips:setText(f~=lang("translate_3126")and f or"")
a.labelCost:setText((e or f==lang("translate_3126"))and lang("translate_3127")..c.cost[d+1]or"")
a:updateGift(b)
a:updateLimit()
end
function updateGift(a,b)
local c=g.databaseManager.awakeTrayGoldGiftReader:getRowById(a.gift)
local d=a.arm.trayGoldGifts[a.gift]or 0
if not a.giftItem then
a.giftItem={}
for e,f in ipairs(c.giftid)do
local h=g.baseJsonUI:new("UI_jewel_trayGold_gift_skill_cell")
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
local b=g.databaseManager.awakeTrayGoldGiftReader:getRowById(a.gift)
local c=b.max_time
if not c then
a.labelLimit:setVisible(false)
a.labelLimitNum:setVisible(false)
return
end
local d=a.proxy:getFormationAwakeTrayGoldGiftNum(a.gift)
a.labelLimitNum:setText(d.."/"..c)
if d>c then
a.labelLimitNum:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimitNum:setColor(ccc3(0x2f,0xf1,0x35))
end
end
function updateLimit1(a)
local b=g.databaseManager.awakeTrayGoldGiftReader:getRowById(a.gift)
local c=b.general_max_limit
if not c then
a.labelLimit1:setVisible(false)
a.labelLimit1Num:setVisible(false)
return
end
local d=a.proxy:getPositionTrayGoldGiftNum(a.arm,a.gift)
a.labelLimit1Num:setText(d.."/"..c)
if d>c then
a.labelLimit1Num:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimit1Num:setColor(ccc3(0x2f,0xf1,0x35))
end
end
function getName(a)return g.panelNameConst.awakeTrayGoldGiftDetailPanel end end)
_R("game/modules/armTrayGold/AwakeTrayGoldGiftPanel",function(...) module(...,_SM"armTrayGold.ArmTrayGoldGiftPanel",_PS)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_jewel_trayGold_gift")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_85")
a.labelPoint=a.panel:getUIByName("Label_giftpoint")
a.panel:getUIByName("Panel_top"):setTouchEnabled(false)
a.panelGift=g.baseJsonUI:new("UI_jewel_trayGold_gift_cell")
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
_B(_M,"createEventTable1",5652)
function resetGift(a)
if a.preview then return end
g.moduleManager.open(g.panelNameConst.armTrayGoldChangeRoutePanel,{a.arm,nil,function()
a.proxy:awakeResetGift(a.arm,function()
AudioEngine.playEffectByID(428)
g.alertSuspend:showAlert(lang("dota_reset_ok"))
FormationTipUtil:showFcTip()
a:close()
end)
end})
end
function onIcon(a,b)
g.moduleManager.open(g.panelNameConst.awakeTrayGoldGiftDetailPanel,{a.arm,a.indexTab[b],a.preview,function()
a:updateUI()
end})
end
function updateUI(a)
a.labelPoint:setText(lang("translate_3129")..(a.arm._trayGoldGiftPoint-a.arm._trayGoldGiftPointUsed))
for b=1,17 do
local c=g.databaseManager.awakeTrayGoldGiftReader:getRowById(a.indexTab[b])
a["skillIcon"..b]:loadTexture(string.format("%sjewelTrayGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.trayGoldGifts[a.indexTab[b]]or 0
a["lbSkillLv"..b]:setText(d.."/"..c.level)
g.util:shader(a["skillIcon"..b],(d>0 or a.proxy:isAwakeCanAddGift(a.arm,a.indexTab[b]))and 0 or 1,true)
end
end
function getName(a)return g.panelNameConst.awakeTrayGoldGiftPanel end end)
_R("game/modules/armTrayGold/AwakeTrayGoldPanel",function()return function(...) module(...,_SU"tierPromotion.BaseTierPromotionPanel",_PS)
_M=getfenv(1)
ArmTrayGoldUtil=_RM"armTrayGold.ArmTrayGoldUtil"
ArmTrayGoldProxy=_RM"armTrayGold.ArmTrayGoldProxy"
local _TierUtil=_RU"tierPromotion.BaseTierPromotionUtil"
_TierUtil.configurePanel(_M,_TierUtil.buildTierPanelConfig("trayGold","awake",{
jsonName="UI_jewel_trayGold_main",
qualityNameStroke={quality=9,color={0x66,0x2f,0x03},size=2},
})) end end,true)
_R("game/modules/armTrayGold/AwakeTrayGoldRoutePanel",function(...) module(...,_SU"BasePanel",_PS)
ArmTrayGoldProxy=_RM"armTrayGold.ArmTrayGoldProxy"
_B(_M,"dispose",224,"ctor",4573,"initLayout",5199)
function createEventTable(a)
local b={}
b["Button_atk"]=function()
if a.arm.trayGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armTrayGoldChangeRoutePanel,{a.arm,1,function()
a.proxy:awakeChooseRoute(a.arm,1,function()
g.moduleManager.open(g.panelNameConst.awakeTrayGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_def"]=function()
if a.arm.trayGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armTrayGoldChangeRoutePanel,{a.arm,2,function()
a.proxy:awakeChooseRoute(a.arm,2,function()
g.moduleManager.open(g.panelNameConst.awakeTrayGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_nor"]=function()
if a.arm.trayGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armTrayGoldChangeRoutePanel,{a.arm,3,function()
a.proxy:awakeChooseRoute(a.arm,3,function()
g.moduleManager.open(g.panelNameConst.awakeTrayGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_atkview"]=function()
if a.arm.trayGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.awakeTrayGoldGiftPanel,{a.arm,1})
end
end
b["Button_defview"]=function()
if a.arm.trayGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.awakeTrayGoldGiftPanel,{a.arm,2})
end
end
b["Button_norview"]=function()
if a.arm.trayGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.awakeTrayGoldGiftPanel,{a.arm,3})
end
end
return b
end
_B(_M,"createTabSound",6062,"updateUI",2)
function getName(a)return g.panelNameConst.awakeTrayGoldRoutePanel end end)
_R("game/modules/armTrayGold/PetTrayGoldGiftDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmTrayGoldProxy=_RM"armTrayGold.ArmTrayGoldProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",6035)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_pet_trayGold_gift_skill")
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
local c=g.databaseManager.petTrayGoldGiftReader:getRowById(a.gift)
a.imageIcon:loadTexture(string.format("%spetTrayGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.trayGoldGifts[a.gift]or 0
a.labelLevel:setText(d.."/"..c.level)
a.labelName:setText(c.name)
local e,f=a.proxy:isPetCanAddGift(a.arm,a.gift)
a.labelTips:setText(f~=lang("translate_3126")and f or"")
a.labelCost:setText((e or f==lang("translate_3126"))and lang("translate_3127")..c.cost[d+1]or"")
a:updateGift(b)
a:updateLimit()
end
function updateGift(a,b)
local c=g.databaseManager.petTrayGoldGiftReader:getRowById(a.gift)
local d=a.arm.trayGoldGifts[a.gift]or 0
if not a.giftItem then
a.giftItem={}
for e,f in ipairs(c.giftid)do
local h=g.baseJsonUI:new("UI_pet_trayGold_gift_skill_cell")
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
local b=g.databaseManager.petTrayGoldGiftReader:getRowById(a.gift)
local c=b.max_time
if not c then
a.labelLimit:setVisible(false)
a.labelLimitNum:setVisible(false)
return
end
local d=a.proxy:getFormationPetTrayGoldGiftNum(a.gift)
a.labelLimitNum:setText(d.."/"..c)
if d>c then
a.labelLimitNum:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimitNum:setColor(ccc3(0x2f,0xf1,0x35))
end
end
function updateLimit1(a)
local b=g.databaseManager.petTrayGoldGiftReader:getRowById(a.gift)
local c=b.general_max_limit
if not c then
a.labelLimit1:setVisible(false)
a.labelLimit1Num:setVisible(false)
return
end
local d=a.proxy:getPositionTrayGoldGiftNum(a.arm,a.gift)
a.labelLimit1Num:setText(d.."/"..c)
if d>c then
a.labelLimit1Num:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimit1Num:setColor(ccc3(0x2f,0xf1,0x35))
end
end
function getName(a)return g.panelNameConst.petTrayGoldGiftDetailPanel end end)
_R("game/modules/armTrayGold/PetTrayGoldGiftPanel",function(...) module(...,_SM"armTrayGold.ArmTrayGoldGiftPanel",_PS)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_pet_trayGold_gift")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_85")
a.labelPoint=a.panel:getUIByName("Label_giftpoint")
a.panel:getUIByName("Panel_top"):setTouchEnabled(false)
a.panelGift=g.baseJsonUI:new("UI_pet_trayGold_gift_cell")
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
_B(_M,"createEventTable1",5652)
function resetGift(a)
if a.preview then return end
g.moduleManager.open(g.panelNameConst.armTrayGoldChangeRoutePanel,{a.arm,nil,function()
a.proxy:petResetGift(a.arm,function()
AudioEngine.playEffectByID(428)
g.alertSuspend:showAlert(lang("dota_reset_ok"))
FormationTipUtil:showFcTip()
a:close()
end)
end})
end
function onIcon(a,b)
g.moduleManager.open(g.panelNameConst.petTrayGoldGiftDetailPanel,{a.arm,a.indexTab[b],a.preview,function()
a:updateUI()
end})
end
function updateUI(a)
a.labelPoint:setText(lang("translate_3129")..(a.arm._trayGoldGiftPoint-a.arm._trayGoldGiftPointUsed))
for b=1,17 do
local c=g.databaseManager.petTrayGoldGiftReader:getRowById(a.indexTab[b])
a["skillIcon"..b]:loadTexture(string.format("%spetTrayGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.trayGoldGifts[a.indexTab[b]]or 0
a["lbSkillLv"..b]:setText(d.."/"..c.level)
g.util:shader(a["skillIcon"..b],(d>0 or a.proxy:isPetCanAddGift(a.arm,a.indexTab[b]))and 0 or 1,true)
end
end
function getName(a)return g.panelNameConst.petTrayGoldGiftPanel end end)
_R("game/modules/armTrayGold/PetTrayGoldPanel",function()return function(...) module(...,_SU"tierPromotion.BaseTierPromotionPanel",_PS)
_M=getfenv(1)
ArmTrayGoldUtil=_RM"armTrayGold.ArmTrayGoldUtil"
ArmTrayGoldProxy=_RM"armTrayGold.ArmTrayGoldProxy"
local _TierUtil=_RU"tierPromotion.BaseTierPromotionUtil"
_TierUtil.configurePanel(_M,_TierUtil.buildTierPanelConfig("trayGold","pet",{
jsonName="UI_pet_trayGold_main",
hasImgItem2=true,
strokeGiftAndAttrRows=false,
qualityNameStroke={quality=11,color={0x29,0x1d,0x1d},size=2},
})) end end,true)
_R("game/modules/armTrayGold/PetTrayGoldRoutePanel",function(...) module(...,_SU"BasePanel",_PS)
ArmTrayGoldProxy=_RM"armTrayGold.ArmTrayGoldProxy"
_B(_M,"dispose",224,"ctor",4573)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_pet_trayGold_giftintro")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:updateUI()
end
function createEventTable(a)
local b={}
b["Button_atk"]=function()
if a.arm.trayGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armTrayGoldChangeRoutePanel,{a.arm,1,function()
a.proxy:petChooseRoute(a.arm,1,function()
g.moduleManager.open(g.panelNameConst.petTrayGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_def"]=function()
if a.arm.trayGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armTrayGoldChangeRoutePanel,{a.arm,2,function()
a.proxy:petChooseRoute(a.arm,2,function()
g.moduleManager.open(g.panelNameConst.petTrayGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_nor"]=function()
if a.arm.trayGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armTrayGoldChangeRoutePanel,{a.arm,3,function()
a.proxy:petChooseRoute(a.arm,3,function()
g.moduleManager.open(g.panelNameConst.petTrayGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_atkview"]=function()
if a.arm.trayGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.petTrayGoldGiftPanel,{a.arm,1})
end
end
b["Button_defview"]=function()
if a.arm.trayGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.petTrayGoldGiftPanel,{a.arm,2})
end
end
b["Button_norview"]=function()
if a.arm.trayGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.petTrayGoldGiftPanel,{a.arm,3})
end
end
return b
end
_B(_M,"createTabSound",6062,"updateUI",2)
function getName(a)return g.panelNameConst.petTrayGoldRoutePanel end end)
_R("game/modules/armTrayGold/TreasureTrayGoldGiftDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmTrayGoldProxy=_RM"armTrayGold.ArmTrayGoldProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",6035)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_treasure_traygold_gift_skill")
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
local c=g.databaseManager.treasureTrayGoldGiftReader:getRowById(a.gift)
a.imageIcon:loadTexture(string.format("%streasureTrayGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.trayGoldGifts[a.gift]or 0
a.labelLevel:setText(d.."/"..c.level)
a.labelName:setText(c.name)
local e,f=a.proxy:isTreasureCanAddGift(a.arm,a.gift)
a.labelTips:setText(f~=lang("translate_3126")and f or"")
a.labelCost:setText((e or f==lang("translate_3126"))and lang("translate_3127")..c.cost[d+1]or"")
a:updateGift(b)
a:updateLimit()
end
function updateGift(a,b)
local c=g.databaseManager.treasureTrayGoldGiftReader:getRowById(a.gift)
local d=a.arm.trayGoldGifts[a.gift]or 0
if not a.giftItem then
a.giftItem={}
for e,f in ipairs(c.giftid)do
local h=g.baseJsonUI:new("UI_treasure_traygold_gift_skill_cell")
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
local b=g.databaseManager.treasureTrayGoldGiftReader:getRowById(a.gift)
local c=b.max_time
if not c then
a.labelLimit:setVisible(false)
a.labelLimitNum:setVisible(false)
return
end
local d=a.proxy:getFormationTreasureTrayGoldGiftNum(a.gift)
a.labelLimitNum:setText(d.."/"..c)
if d>c then
a.labelLimitNum:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimitNum:setColor(ccc3(0x2f,0xf1,0x35))
end
end
function updateLimit1(a)
local b=g.databaseManager.treasureTrayGoldGiftReader:getRowById(a.gift)
local c=b.general_max_limit
if not c then
a.labelLimit1:setVisible(false)
a.labelLimit1Num:setVisible(false)
return
end
local d=a.proxy:getPositionTrayGoldGiftNum(a.arm,a.gift)
a.labelLimit1Num:setText(d.."/"..c)
if d>c then
a.labelLimit1Num:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimit1Num:setColor(ccc3(0x2f,0xf1,0x35))
end
end
function getName(a)return g.panelNameConst.treasureTrayGoldGiftDetailPanel end end)
_R("game/modules/armTrayGold/TreasureTrayGoldGiftPanel",function(...) module(...,_SM"armTrayGold.ArmTrayGoldGiftPanel",_PS)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_treasure_traygold_gift")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_85")
a.labelPoint=a.panel:getUIByName("Label_giftpoint")
a.panel:getUIByName("Panel_top"):setTouchEnabled(false)
a.panelGift=g.baseJsonUI:new("UI_treasure_traygold_gift_cell")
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
_B(_M,"createEventTable1",5653)
function resetGift(a)
if a.preview then return end
g.moduleManager.open(g.panelNameConst.armTrayGoldChangeRoutePanel,{a.arm,nil,function()
a.proxy:treasureResetGift(a.arm,function()
AudioEngine.playEffectByID(428)
g.alertSuspend:showAlert(lang("dota_reset_ok"))
FormationTipUtil:showFcTip()
a:close()
end)
end})
end
function onIcon(a,b)
g.moduleManager.open(g.panelNameConst.treasureTrayGoldGiftDetailPanel,{a.arm,a.indexTab[b],a.preview,function()
a:updateUI()
end})
end
function updateUI(a)
a.labelPoint:setText(lang("translate_3129")..(a.arm._trayGoldGiftPoint-a.arm._trayGoldGiftPointUsed))
for b=1,17 do
local c=g.databaseManager.treasureTrayGoldGiftReader:getRowById(a.indexTab[b])
a["skillIcon"..b]:loadTexture(string.format("%streasureTrayGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.trayGoldGifts[a.indexTab[b]]or 0
a["lbSkillLv"..b]:setText(d.."/"..c.level)
g.util:shader(a["skillIcon"..b],(d>0 or a.proxy:isTreasureCanAddGift(a.arm,a.indexTab[b]))and 0 or 1,true)
end
end
function getName(a)return g.panelNameConst.treasureTrayGoldGiftPanel end end)
_R("game/modules/armTrayGold/TreasureTrayGoldPanel",function()return function(...) module(...,_SU"tierPromotion.BaseTierPromotionPanel",_PS)
_M=getfenv(1)
ArmTrayGoldUtil=_RM"armTrayGold.ArmTrayGoldUtil"
ArmTrayGoldProxy=_RM"armTrayGold.ArmTrayGoldProxy"
local _TierUtil=_RU"tierPromotion.BaseTierPromotionUtil"
_TierUtil.configurePanel(_M,_TierUtil.buildTierPanelConfig("trayGold","treasure",{
jsonName="UI_treasure_traygold_main",
hasItem2Bg=true,
strokeGiftAndAttrRows=false,
armBgAnchor={0,0.2},
armBgPos=false,
qualityNameStroke={quality=9,color={0x66,0x2f,0x03},size=2},
})) end end,true)
_R("game/modules/armTrayGold/TreasureTrayGoldRoutePanel",function(...) module(...,_SU"BasePanel",_PS)
ArmTrayGoldProxy=_RM"armTrayGold.ArmTrayGoldProxy"
_B(_M,"dispose",224,"ctor",4573)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_treasure_traygold_giftintro")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:updateUI()
end
function createEventTable(a)
local b={}
b["Button_atk"]=function()
if a.arm.trayGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armTrayGoldChangeRoutePanel,{a.arm,1,function()
a.proxy:treasureChooseRoute(a.arm,1,function()
g.moduleManager.open(g.panelNameConst.treasureTrayGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_def"]=function()
if a.arm.trayGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armTrayGoldChangeRoutePanel,{a.arm,2,function()
a.proxy:treasureChooseRoute(a.arm,2,function()
g.moduleManager.open(g.panelNameConst.treasureTrayGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_nor"]=function()
if a.arm.trayGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.armTrayGoldChangeRoutePanel,{a.arm,3,function()
a.proxy:treasureChooseRoute(a.arm,3,function()
g.moduleManager.open(g.panelNameConst.treasureTrayGoldGiftPanel,{a.arm})
a:close()
end)
end})
end
end
b["Button_atkview"]=function()
if a.arm.trayGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.treasureTrayGoldGiftPanel,{a.arm,1})
end
end
b["Button_defview"]=function()
if a.arm.trayGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.treasureTrayGoldGiftPanel,{a.arm,2})
end
end
b["Button_norview"]=function()
if a.arm.trayGoldRoute==0 then
g.moduleManager.open(g.panelNameConst.treasureTrayGoldGiftPanel,{a.arm,3})
end
end
return b
end
_B(_M,"createTabSound",6062,"updateUI",2)
function getName(a)return g.panelNameConst.treasureTrayGoldRoutePanel end end)
_R("game/modules/armTrayGold/component/ArmTrayGoldAttrItemAttr",function(...) module(...,_SU"BaseUI",_PS)
ArmTrayGoldUtil=_RM"armTrayGold.ArmTrayGoldUtil"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_jewel_trayGold_attr")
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
local d,e=ArmTrayGoldUtil:getAttr(b.arm,b["rank"]-1,0)
local f=ArmTrayGoldUtil:getAttr(b.arm,b["rank"],0)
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
_R("game/modules/armTrayGold/component/ArmTrayGoldAttrItemCost",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152,"initLayout",7258)
function setData(a,b)
local c=a.panel:getSize()
a.data=b
a.rank=b.rank-1
a.arm=b.arm
local d=a.arm.dbItem["trayGold_cost_item"][1][1]
local e=a.arm.dbItem["trayGold_cost_num"]
local f=a.arm.dbItem["trayGold_cost_item"][1][2]
local h=a.arm.dbItem["trayGold_cost_num"]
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
_R("game/modules/armTrayGold/component/ArmTrayGoldSuitTipsAttrItem",function(...) module(...,_SU"BaseUI",_PS)
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
_labelHeight=30
_titleHeight=30
_bottomHeight=0
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_arm_traygold_suit")
a.panel_title=a.panel:getUIByName("Panel_4")
a:addChild(a.panel)
end
_B(_M,"setDataTips",8379,"setDataPreview",8399,"setDataInfo",8382) end)
_R("game/modules/armTrayGold/component/ArmTrayGoldSuitTipsSkillItem",function(...) module(...,_SU"BaseUI",_PS)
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
c=c..lang("translate_2846")..a.suitNum..lang("translate_4187")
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
_R("game/modules/armTrayGold/component/AwakeTrayGoldAttrItemCost",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_jewel_trayGold_attr2")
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
_B(_M,"setData",8146,"createInstance",239) end)
_R("game/modules/armTrayGold/component/PetTrayGoldAttrItemCost",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152,"initLayout",6963)
function setData(a,b)
local c=a.panel:getSize()
a.data=b
a.rank=b.rank-1
a.arm=b.arm
local d=a.arm.dbItem["trayGold_cost_item"]
local e=a.arm.dbItem["trayGold_cost_num"]
local f=a.arm.dbItem["trayGold_cost_item2"]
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
_R("game/modules/armTrayGold/component/PetTrayGoldItemSkill",function(...) module(...,_SU"BaseUI",_PS)
PetGoldItemSkillItem=_RM"armPurpleGold.component.PetPurpleGoldItemSkillItem"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_pet_trayGold_panjin_skill_title")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.titlePanel=a.panel:getUIByName("Panel_4")
a._container=a.panel:getUIByName("Panel_container")
end
_B(_M,"createInstance",239,"setData",1265,"addSkillItem",7527,"update",2) end)
_R("game/modules/armTrayGold/component/TreasureTrayGoldAttrItemCost",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_treasure_traygold_attr2")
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
_B(_M,"setData",8146,"createInstance",239) end)
