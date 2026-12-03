local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RT=_P.rt local _RC=_P.rc local _RU=_P.ru
_R("game/game_TM/modules_TM/armColorGold/ArmColorGoldChangeRoutePanel",function(...) module(...,_SU"BasePanel",_PS)
NAME={lang("ui_1016"),lang("ui_791"),lang("translate_3123")}
_B(_M,"ctor",5479,"initLayout",6490,"createEventTable",4189,"onConfirm",1776,"createTabSound",3341)
_BT(_M,"getName",335)
_B(_M,"dispose",224)
_BT(_M,"initDes",7262) end)
_R("game/game_TM/modules_TM/armColorGold/ArmColorGoldGiftDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmColorGoldProxy=_RT"armColorGold.ArmColorGoldProxy"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",6034,"initLayout",8201,"createEventTable",7103,"createTabSound",1979)
_BT(_M,"updateUI",7743)
function updateGift(a,b)
local c=g.databaseManager_TM.armColorGoldGiftReader:getRowById(a.gift)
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
_BT(_M,"updateLimit",7084,"updateLimit1",7149,"getName",336) end)
_R("game/game_TM/modules_TM/armColorGold/ArmColorGoldNewArmPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmPurpleGoldAttrItemGift=_RT"armPurpleGold.component.ArmPurpleGoldAttrItemGift"
ArmDarkGoldAttrItemGift=_RT"armDarkGold.component.ArmDarkGoldAttrItemGift"
ArmGoldAttrItemGift=_RT"armGold.component.ArmGoldAttrItemGift"
ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"
GodArmInfoItemUnion=_RT"godArm.component.attr.GodArmInfoItemUnion"
BaseItemBigIcon=require("game.game_TM.struct_TM.itemIcon.BaseItemBigIcon")
ArmConst=_RC"ArmConst"
ArmFragmentDetailCell=_RU"itemsTipsUI.armFragment.components.ArmFragmentDetailCell"
ArmDetailSuitCell=_RU"itemsTipsUI.arm.components.ArmDetailSuitCell"
ArmDetailInfoCell=_RU"itemsTipsUI.arm.components.ArmDetailInfoCell"
ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"
ArmStarMasterCell=_RU"itemsTipsUI.arm.components.ArmStarMasterCell"
ArmStarGiftCell=_RU"itemsTipsUI.arm.components.ArmStarGiftCell"
TreasureGiftPanel=_RU"itemsTipsUI.arm.components.TreasureGiftPanel"
PetGoldItemSkill=_RT"armColorGold.component.PetColorGoldItemSkill"
TemplateItem=require("game.game_TM.struct_TM.item.TemplateItem")
ArmPurpleGoldSuitTipsSkillItem=_RT"armPurpleGold.component.ArmPurpleGoldSuitTipsSkillItem"
ArmPurpleGoldSuitTipsAttrItem=_RT"armPurpleGold.component.ArmPurpleGoldSuitTipsAttrItem"
ArmColorGoldSuitTipsSkillItem=_RT"armColorGold.component.ArmColorGoldSuitTipsSkillItem"
ArmColorGoldSuitTipsAttrItem=_RT"armColorGold.component.ArmColorGoldSuitTipsAttrItem"
_B(_M,"dispose",3912,"ctor",3758)
_BT(_M,"initLayout",8430)
_B(_M,"addArmIcon",6581)
function addPurpleGoldSuit(a)
local b=g.itemFactory_TM:getRecord(a.arm.dbItem.after_purpleGold or a.arm.dbItem.id)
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
s:setData({record=g.databaseManager.herogiftReader:getRowById(r),suitNum=p})
a.listView:pushBackCustomItem(s)
end
end
local t=g.databaseManager.suitReader:getRowById(d)
local u=t.lock_num
local v={}
for w,x in ipairs(u)do
v[x]={t["astAttr"..w],t["super_astAttr"..w]}
end
i=ArmPurpleGoldSuitTipsAttrItem:new()
i:setDataInfo(v,0,d)
a.listView:pushBackCustomItem(i)
d=b.colorGoldsuit_base_id
t=g.databaseManager.suitReader:getRowById(d)
u=t.lock_num
local y={}
for z,A in ipairs(u)do
y[A]={t["astAttr"..z],t["super_astAttr"..z]}
end
i=ArmColorGoldSuitTipsAttrItem:new()
i:setDataInfo(y,e,d)
a.listView:pushBackCustomItem(i)
end
_B(_M,"initArmAttr",8403,"getSuitAttr",7222)
_BT(_M,"getName",337) end)
_R("game/game_TM/modules_TM/armColorGold/ArmColorGoldOkPanel",function(...) module(...,seeall"game.game_TM.modules_TM.armRed.ArmToRedOkPanel",_PS)ArmConst=_RC"ArmConst"ArmRedProxy=_RT"armRed.ArmRedProxy"jinengjiesuoTX="common/jinengjiesuoTX"
_B(_M,"loadRes",2420,"removeRes",2423,"parseArgs",5326)
function updateValue(a)if ArmConst.isTreasure(a.arm.type)then a.title:loadTexture(string.format("%s%s.png",g.resPathConst.UiSource,"colorgold/xianhua"))elseif ArmConst.isGodArm(a.arm.type)then a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_tupochenggong"))elseif ArmConst.isPet(a.arm.type)then a.title:loadTexture(string.format("%s%s.png",g.resPathConst.UiSource,"colorgold/xianhua"))else a.title:loadTexture(string.format("%s%s.png",g.resPathConst.UiSource,"colorgold/xianhua"))end local b if a.skill_id then skillId=a.skill_id a.haveGift=true a.isSkill=true local c=g.databaseManager.skillPetReader:getRowById(skillId)a.iconQuality=ImageView:create()a.iconQuality:ignoreContentAdaptWithSize(false)a.panel_skill:addChild(a.iconQuality)a._frame=g.util:getColorBgPathByQuality(c.quality)a.iconQuality:loadTexture(a._frame)a.iconQuality:setSize(CCSize(80,80))a.iconQuality:setAnchorPoint(ccp(.5,.5))a.iconQuality:setScale(0)a.imgSkill=ImageView:create()a.imgSkill:ignoreContentAdaptWithSize(false)a.imgSkill:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,c.icon))a.imgSkill:setSize(CCSize(80,80))a.iconQuality:addChild(a.imgSkill)a.imgSkill:setAnchorPoint(ccp(.5,.5))a.label_unlock:setText" "a.label_des:setText" "a.des=nil if c.add_trigger_skill then local d=g.databaseManager.skillReader:getRowById(c.add_trigger_skill)local e=a:getSkillDes(d,1)a.des=e else for f,h in ipairs(c.attri_ids)do local i=g.databaseManager.affixReader:getName(h[1])local j=g.databaseManager.affixReader:getShowValue(h[1],h[2])if a.des then a.des=string.format("%s,%s:+%s",a.des,i,j)else a.des=string.format("%s:+%s",i,j)end end end else if b then a.haveGift=true local k=g.databaseManager.herogiftReader:getRowById(b)a.label_unlock:setText(k.name)a.label_des:setText" "a.des=k.des else a.haveGift=false a.panel_gift:setVisible(false)end end local l=a.arm.colorGold_rank a.labelName1:setColor(ccc3(0xff,0x8a,0x00))a.labelName2:setColor(ccc3(0xff,0x8a,0x00))local m=lang"translate_3131"a.labelName1:setText(string.format(m,a.rank_before or(l-1)))a.labelName2:setText(string.format(m,l))a.attr_add={}for n=1,4 do local o=a[string.format("label_attrName%s",n)]local p=a[string.format("label_attrBefore%s",n)]local q=a[string.format("label_attrAfter%s",n)]local r=a[string.format("label_num%s",n)]local s=a[string.format("image_point%s",n)]local t=a[string.format("image_add%s",n)]local u=a.attr_after[n]if u and u[1]<9999999 then local v=u[1]local w=g.databaseManager.affixReader:getName(v)local x=a.attr_before[v]or 0 local y=u[2]o:setText(w)p:setText(x)q:setText(y)r:setText(0)a.attr_add[n]=y-x s:setVisible(true)t:setVisible(true)else o:setText""p:setText""q:setText""r:setText""s:setVisible(false)t:setVisible(false)end end end
_B(_M,"getSkillDes",6091,"getSkillValue",4143,"playEffect",7469,"playSkillAction",7938)
_BT(_M,"getName",338)
_B(_M,"close",2271) end)
_R("game/game_TM/modules_TM/armColorGold/ArmColorGoldPanel",function(...) module(...,_SM"armColorGold.ArmColorGoldPanel",_PS)
ResourcesUI=_RT"uiModule.ResourcesFreeCombineUI"
BaseItemBigIcon=require("game.game_TM.struct_TM.itemIcon.BaseItemBigIcon")
ArmColorGoldUtil=_RT"armColorGold.ArmColorGoldUtil"
HeroProgressItemSlot=_RT"heroFormation.component.HeroProgressItemSlot"
ArmColorGoldProxy=_RT"armColorGold.ArmColorGoldProxy"
ArmSucessEffectUtil=_RT"arm.ArmSucessEffectUtil"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
FormationProxy=_RT"formation.FormationProxy"
_B(_M,"initLayout",3184,"setCanColorGoldUp",2863,"setCanOperate",2169,"createTabSound",2588,"createEventTable",3087)
function showUpColorGoldOkPanelQuick(a,b)
local c={}
c["arm"]=a.arm
c["attr_before"]=a.attrMap_before_temp
c["attr_after"]=ArmColorGoldUtil:getAttr(a.arm,a.arm.colorGold_rank,a.arm.colorGold_level)
c["rank_before"]=b
c["id_before"]=a.arm["dbItem"]["before_colorGold"]or a.arm["dbItem"]["id"]
if a.arm.formationPos then
c["callback"]=function()
if a.arm:isColorGoldMax()then
local b=require("game.game_TM.modules_TM.formation.FormationProxy"):ins()
local c=a.arm.formationPos
local d=b.currentArms
b:getCurrentArms(c)
local e,f=b:getColorGoldSuitAdd(d,b.currentArms)
g.moduleManager.open(g.panelNameConst.armColorGoldSuitTipsPanel,{attrAdd=e,skillAdd=f})
end
end
end
g.moduleManager.open(g.panelNameConst.armColorGoldOkPanel,c)
a:setCanOperate(true)
end
function onButtonColorGoldQuick(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
a.rank_before=a.arm.colorGold_rank
local b=function(b)
a:updateValue()
a:updateLihuiSprite(b)
a:updateMaterials()
a:setCanOperate(a.isCanOperate)
end
local c=function()
print("self.arm.colorGold_level ~= 0",a.arm.colorGold_level~=0,a.arm.colorGold_level)
if a.arm.colorGold_level~=0 then
a.select_level=a.arm["colorGold_level"]+1
a:playUpLevelEffect(b)
else
a.select_level=a.arm["colorGold_level"]+1
b(true)
a:playUpRankEffect(function()
a:showUpColorGoldOkPanelQuick(a.rank_before)
end)
end
end
if a._proxy:sendArmToColorGoldQuick(a.arm,c)then
a:setCanOperate(false)
else
a:setCanOperate(true)
end
end end)
_R("game/game_TM/modules_TM/armColorGold/ArmColorGoldProxy",function(...) module(...,_SC"BaseProxy_TM",_PS)
ArmConst=_RC"ArmConst"
BagConsts=_RM"bag.BagConst.BagConsts"
_B(_M,"ins",951,"ctor",223)
function sendArmToColorGold(a,b,c)
if(a:isArmCanToColorGold(b,true)==false)then
return
end
if b.formationPos then
local d=require("game.game_TM.modules_TM.formation.FormationProxy"):ins()
local e=b.formationPos
d:getCurrentArms(e)
end
g.network:sendMsg("tmForge.toColorGoldArm",function(d,e)
a:onToColorGold(d,e,b,c)
end,{b.id})
return true
end
function sendArmToColorGoldQuick(a,b,c)
if(a:isArmCanToColorGold(b,true)==false)then
return
end
if b.formationPos then
local d=require("game.game_TM.modules_TM.formation.FormationProxy"):ins()
local e=b.formationPos
d:getCurrentArms(e)
end
g.network:sendMsg("tmForge.oneKeyToColorGoldArm",function(d,e)
a:onToColorGoldQuick(d,e,b,c)
end,{b.id})
return true
end
function sendAwakeToColorGold(a,b,c)
if(a:isAwakeCanToColorGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.toColorGoldAwake",function(d,e)
a:onToColorGold(d,e,b,c)
end,{b.id})
return true
end
function sendAwakeToColorGoldQuick(a,b,c)
if(a:isAwakeCanToColorGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.oneKeyToColorGoldAwake",function(d,e)
a:onToColorGoldQuick(d,e,b,c)
end,{b.id})
return true
end
function sendTreasureToColorGold(a,b,c)
if(a:isTreasureCanToColorGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.toColorGoldTreasure",function(d,e)
a:onToColorGold(d,e,b,c)
end,{b.id})
return true
end
function sendTreasureToColorGoldQuick(a,b,c)
if(a:isTreasureCanToColorGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.oneKeyToColorGoldTreasure",function(d,e)
a:onToColorGoldQuick(d,e,b,c)
end,{b.id})
return true
end
function sendPetToColorGold(a,b,c)
if(a:isPetCanToColorGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.toColorGoldPet",function(d,e)
a:onToColorGold(d,e,b,c)
end,{b.id})
return true
end
_BT(_M,"isArmCanToColorGold",8346,"isAwakeCanToColorGold",8264,"isTreasureCanToColorGold",8265)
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
local e=g.mainData_TM.userdata.currentConfig.pet_colorGold_limit
if(b.reinforce_level<e)then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3509"),e))
end
return false
end
local f=b.colorGold_level_attr_index+1
local h=b.dbItem.colorGold_cost_coin
if not g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.COPPER,h or 0,c)then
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
if o>0 and o>g.mainData_TM.bagData:getNumByTempId(n)then
if c then
g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=n})
end
return false
end
end
if l then
local p=l[f][1]
local q=m[f][2]
if q>0 and g.itemFactory_TM:getItemTypeByTid(p)~=g.itemConsts.ITEM_TYPE_PET and
q>g.mainData_TM.bagData:getNumByTempId(p)then
if c then
g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=p})
end
return false
elseif q>0 and g.itemFactory_TM:getItemTypeByTid(p)==g.itemConsts.ITEM_TYPE_PET and
q>require("game.game_TM.modules_TM.pet.PetProxy"):ins():getPetItemMaterialNum(p,b)then
if c then
g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=p})
end
return false
end
end
return true
end
_B(_M,"isArmCanEnterColorGold",6555,"isAwakeCanEnterColorGold",6556,"isTreasureCanEnterColorGold",6557,"isPetCanEnterColorGold",6558)
_BT(_M,"onToColorGold",7739)
function onToColorGoldQuick(a,b,c,d,e)
if(b)then
if ArmConst.isArm(d.type)or ArmConst.isAwake(d.type)or ArmConst.isTreasure(d.type)or ArmConst.isPet(d.type)then
local f=d["dbItem"]["colorGold_cost_coin"]
local h=d.colorGold_level_attr_index
d:colorGoldLevelUpQuick(b.color_gold_rank,b.color_gold_level)
local i=d.colorGold_level_attr_index
local j=i-h
g.mainData_TM.userdata:delCopper(f*j)
end
if(d:isColorGoldMax())then
if d.formationPos then
local k=g.mainData_TM.heroFormationData:updateArmUnionState(d.formationPos)
g.tipsManager:showAttributeChangeTips({["union"]=k,["gap"]=-50})
end
sendNotification(g.noteConst_TM.ARM_TO_GOLD_OK,d)
d:initSuit()
d:setColorGoldGifts(d.colorGoldGifts)
end
if(e)then
e()
end
end
end
function armChangeRoute(a,b,c,d)
local e=b.dbItem.item_transfer_cost[1]
if not g.spendManager_TM:checkIsEnoughByInfo(e[1],e[2],true)then
return false
end
g.network:sendMsg("tmForge.changeColorGoldArmRoute",function(e,f)
a:onArmChangeRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function awakeChangeRoute(a,b,c,d)
local e=b.dbItem.item_transfer_cost[1]
if not g.spendManager_TM:checkIsEnoughByInfo(e[1],e[2],true)then
return false
end
g.network:sendMsg("tmForge.changeColorGoldAwakeRoute",function(e,f)
a:onAwakeChangeRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function treasureChangeRoute(a,b,c,d)
local e=b.dbItem.item_transfer_cost[1]
if not g.spendManager_TM:checkIsEnoughByInfo(e[1],e[2],true)then
return false
end
g.network:sendMsg("tmForge.changeColorGoldTreasureRoute",function(e,f)
a:onTreasureChangeRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function petChangeRoute(a,b,c,d)
local e=b.dbItem.item_transfer_cost[1]
if not g.spendManager_TM:checkIsEnoughByInfo(e[1],e[2],true)then
return false
end
g.network:sendMsg("tmForge.changeColorGoldPetRoute",function(e,f)
a:onPetChangeRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
_BT(_M,"onArmChangeRoute",6511,"onAwakeChangeRoute",6511,"onTreasureChangeRoute",6511,"onPetChangeRoute",6511)
function armChooseRoute(a,b,c,d)
g.network:sendMsg("tmForge.chooseColorGoldArmRoute",function(e,f)
a:onArmChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function awakeChooseRoute(a,b,c,d)
g.network:sendMsg("tmForge.chooseColorGoldAwakeRoute",function(e,f)
a:onAwakeChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function treasureChooseRoute(a,b,c,d)
g.network:sendMsg("tmForge.chooseColorGoldTreasureRoute",function(e,f)
a:onTreasureChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
function petChooseRoute(a,b,c,d)
g.network:sendMsg("tmForge.chooseColorGoldPetRoute",function(e,f)
a:onPetChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
_BT(_M,"onArmChooseRoute",4829,"onTreasureChooseRoute",4829,"onAwakeChooseRoute",4829,"onPetChooseRoute",4829)
function armResetGift(a,b,c)
if(not b.colorGoldRoute or b.colorGoldRoute==0)then
return
end
local d=g.mainData_TM.userdata.currentConfig.colorgold_reset
if not g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.COPPER,d or 0,true)then
return false
end
g.network:sendMsg("tmForge.resetColorGoldArmGift",function(d,e)
a:onArmResetGift(b,c)
end,{b.id})
end
function awakeResetGift(a,b,c)
if(not b.colorGoldRoute or b.colorGoldRoute==0)then
return
end
local d=g.mainData_TM.userdata.currentConfig.colorgold_reset
if not g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.COPPER,d or 0,true)then
return false
end
g.network:sendMsg("tmForge.resetColorGoldAwakeGift",function(d,e)
a:onAwakeResetGift(b,c)
end,{b.id})
end
function treasureResetGift(a,b,c)
if(not b.colorGoldRoute or b.colorGoldRoute==0)then
return
end
local d=g.mainData_TM.userdata.currentConfig.colorgold_reset
if not g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.COPPER,d or 0,true)then
return false
end
g.network:sendMsg("tmForge.resetColorGoldTreasureGift",function(d,e)
a:onTreasureResetGift(b,c)
end,{b.id})
end
function petResetGift(a,b,c)
if(not b.colorGoldRoute or b.colorGoldRoute==0)then
return
end
local d=g.mainData_TM.userdata.currentConfig.colorgold_reset
if not g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.COPPER,d or 0,true)then
return false
end
g.network:sendMsg("tmForge.resetColorGoldPetGift",function(d,e)
a:onPetResetGift(b,c)
end,{b.id})
end
_BT(_M,"onArmResetGift",6627,"onAwakeResetGift",6627,"onTreasureResetGift",6627,"onPetResetGift",6627)
function armAddGift(a,b,c,d)
if(a:isArmCanAddGift(b,c)==false)then
return
end
g.network:sendMsg("tmForge.addColorGoldArmGift",function(e,f)
a:onArmAddGift(b,c,d)
end,{b.id,c})
end
function awakeAddGift(a,b,c,d)
if(a:isAwakeCanAddGift(b,c)==false)then
return
end
g.network:sendMsg("tmForge.addColorGoldAwakeGift",function(e,f)
a:onAwakeAddGift(b,c,d)
end,{b.id,c})
end
function treasureAddGift(a,b,c,d)
if(a:isTreasureCanAddGift(b,c)==false)then
return
end
g.network:sendMsg("tmForge.addColorGoldTreasureGift",function(e,f)
a:onTreasureAddGift(b,c,d)
end,{b.id,c})
end
function petAddGift(a,b,c,d)
if(a:isPetCanAddGift(b,c)==false)then
return
end
g.network:sendMsg("tmForge.addColorGoldPetGift",function(e,f)
a:onPetAddGift(b,c,d)
end,{b.id,c})
end
_BT(_M,"onArmAddGift",6900,"onAwakeAddGift",6901,"onTreasureAddGift",6903,"onPetAddGift",6902,"isArmCanAddGift",8041,"isAwakeCanAddGift",8043,"isTreasureCanAddGift",8047,"isPetCanAddGift",8045)
_B(_M,"isGiftRedPoint",8072)
_BT(_M,"getFormationColorGoldGiftNum",5665,"getFormationAwakeColorGoldGiftNum",5672,"getFormationTreasureColorGoldGiftNum",5676,"getFormationPetColorGoldGiftNum",5674)
_B(_M,"getPositionColorGoldGiftNum",6320) end)
_R("game/game_TM/modules_TM/armColorGold/AwakeColorGoldGiftDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmColorGoldProxy=_RT"armColorGold.ArmColorGoldProxy"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",6034,"initLayout",8078,"createEventTable",7104,"createTabSound",1979)
_BT(_M,"updateUI",7695)
function updateGift(a,b)
local c=g.databaseManager_TM.awakeColorGoldGiftReader:getRowById(a.gift)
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
_BT(_M,"updateLimit",7085,"updateLimit1",7150,"getName",350) end)
_R("game/game_TM/modules_TM/armColorGold/AwakeColorGoldPanel",function(...) module(...,_SM"armColorGold.AwakeColorGoldPanel",_PS)
ResourcesUI=_RT"uiModule.ResourcesFreeCombineUI"
BaseItemBigIcon=require("game.game_TM.struct_TM.itemIcon.BaseItemBigIcon")
ArmColorGoldUtil=_RT"armColorGold.ArmColorGoldUtil"
HeroProgressItemSlot=_RT"heroFormation.component.HeroProgressItemSlot"
ArmColorGoldProxy=_RT"armColorGold.ArmColorGoldProxy"
ArmSucessEffectUtil=_RT"arm.ArmSucessEffectUtil"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
function initLayout(a)
a._panel=g.baseJsonUI:new(a:getJsonName())
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a.panel_arm=a._panel:getUIByName("Panel_wujianglihui")
a._lb_heroname=a._panel:getUIByName("Label_heroname")
a._btn_complete=a._panel:getUIByName("Button_achievement_finish")
a._btn_complete:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._btn_complete:setVisible(false)
a._btn_type=a._panel:getUIByName("Button_yulan")
a._btn_type:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.label_num1=a._panel:getUIByName("Label_num1")
a.label_num2=a._panel:getUIByName("Label_num2")
a.panel_item1=a._panel:getUIByName("Panel_item1")
a.panel_item2=a._panel:getUIByName("Panel_item2")
a.image_itemBg=a._panel:getUIByName("Image_item_bg")
a.label_level_before=a._panel:getUIByName("Label_level_before")
a.label_level_after=a._panel:getUIByName("Label_level_after")
a.label_gold_condition=a._panel:getUIByName("Label_tipe")
a.panel_attr_after=a._panel:getUIByName("Panel_attr_after")
a.panel_attr_before=a._panel:getUIByName("Panel_attr_befor")
a.label_attr_all=a._panel:getUIByName("Label_attrs_all")
a.img_bottleEnd=a._panel:getUIByName("Image_bottleend")
a.label_bottle=a._panel:getUIByName("Label_exp")
a.label_bottle:setVisible(false)
a.label_num3=a._panel:getUIByName("Label_num3")
a._lb_copper=a._panel:getUIByName("Label_num4")
a._img_copper=a._panel:getUIByName("Image_coin")
a.panel_bottle=a._panel:getUIByName("Button_level")
a.button_back=a._panel:getUIByName("Button_back")
a._lb_class=a._panel:getUIByName("Label_pinji")
a._lb_gift=a._panel:getUIByName("Label_attr_name_gift")
a._lb_giftNum=a._panel:getUIByName("Label_attr_gift")
a.panelThree=a._panel:getUIByName("Panel_three")
a.giftRedPoint=a._panel:getUIByName("Image_redpoint")
a.buttonAuto=a._panel:getUIByName("Button_auto")
a.buttonAuto:setVisible(true)
a.labelUp=a._panel:getUIByName("Label_up")
g.util.addLabelStroke(a.labelUp,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.label_level_before)
g.util.addLabelStroke(a.label_level_after)
g.util.addLabelStroke(a._lb_gift)
g.util.addLabelStroke(a._lb_giftNum)
g.util.addLabelStroke(a.label_attr_all)
for b=1,5 do
a["label_attr_name"..b]=a._panel:getUIByName("Label_attr_name"..b)
a["label_attr_before"..b]=a._panel:getUIByName("Label_attr_before"..b)
a["label_attr_after"..b]=a._panel:getUIByName("Label_attr_after"..b)
g.util.addLabelStroke(a["label_attr_name"..b])
g.util.addLabelStroke(a["label_attr_before"..b])
g.util.addLabelStroke(a["label_attr_after"..b])
end
for c=1,3 do
a["panel_rank"..c]=a._panel:getUIByName("Panel_effect"..c)
a["image_rankBg2"..c]=a._panel:getUIByName("Image_heartbg2_stone"..c)
a["image_rankIcon2"..c]=a._panel:getUIByName("Image_"..c.."l")
a["image_rankBg3"..c]=a._panel:getUIByName("Image_heartbg3_stone"..c)
a["image_rankIcon3"..c]=a._panel:getUIByName("Image_"..c.."g")
UIEffectUtil:playFloat(a.panelThree,ccp(0,-5),ccp(0,5),2)
end
for d=1,a.arm["colorGold_rank"]do
local e=a["panel_rank"..d]
UIEffectUtil:playArmature("hero_colorgold_effect",nil,ccp(75,76),1,e,0,nil,nil,1.1)
end
end
function setCanColorGoldUp(a,b)
if b then
local c=g.mainData_TM.userdata.currentConfig["jewel_colorGold_number"]
local d=true
a.panel_item1:setVisible(d)
a.image_itemBg:setVisible(d)
a.label_num3:setVisible(not d)
else
a._btn_complete:setVisible(false)
a.panel_item1:setVisible(false)
a.panel_item2:setVisible(false)
a.image_itemBg:setVisible(false)
a.panel_bottle:setVisible(false)
a.buttonAuto:setVisible(false)
a.label_num3:setVisible(false)
end
end
_B(_M,"setCanOperate",4512)
_BT(_M,"showUpColorGoldOkPanelQuick",6951)
function onButtonColorGoldQuick(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
a.rank_before=a.arm.colorGold_rank
local b=function(b)
a:updateValue()
a:updateLihuiSprite(b)
a:updateMaterials()
a:setCanOperate(a.isCanOperate)
end
local c=function()
if a.arm.colorGold_level~=0 then
a.select_level=a.arm["colorGold_level"]+1
a:playUpLevelEffect(b)
for c=a.rank_before+1,a.arm["colorGold_rank"]do
local d=a["panel_rank"..c]
UIEffectUtil:playArmature("hero_colorgold_effect",nil,ccp(75,76),1,d,0,nil,nil,1.1)
end
else
for e=a.rank_before+1,a.arm["colorGold_rank"]-1 do
local f=a["panel_rank"..e]
UIEffectUtil:playArmature("hero_colorgold_effect",nil,ccp(75,76),1,f,0,nil,nil,1.1)
end
for g=1,3 do
if a.arm["colorGold_rank"]<g-1 then
a["image_rankBg3"..g]:setOpacity(255)
elseif a.arm["colorGold_rank"]==g-1 then
a["image_rankBg3"..g]:setOpacity(255*(1-a.arm["colorGold_level"]/12))
else
a["image_rankBg3"..g]:setOpacity(0)
end
end
a.select_level=a.arm["colorGold_level"]+1
b(true)
a:playUpRankEffect(function()
a:showUpColorGoldOkPanelQuick(a.rank_before)
end)
end
end
if a._proxy:sendAwakeToColorGoldQuick(a.arm,c)then
a:setCanOperate(false)
else
a:setCanOperate(true)
end
end
_B(_M,"createTabSound",7287)
function createEventTable(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_level"]=function()a:onButtonColorGold()end
b["Button_auto"]=function()a:onButtonColorGoldQuick()end
b["Button_gift"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst_TM.awakeColorGoldRoutePanel,a.arm)
else
g.moduleManager.open(g.panelNameConst_TM.awakeColorGoldGiftPanel,{a.arm})
end
end
b["Button_yulan"]=function()a:onButtonYulan()end
b["Panel_item1"]=function()a:onPanelItem1()end
b["Panel_item2"]=function()a:onPanelItem2()end
b["Panel_effect1"]=function()a:onPanelAttr(1)end
b["Panel_effect2"]=function()a:onPanelAttr(2)end
b["Panel_effect3"]=function()a:onPanelAttr(3)end
return b
end end)
_R("game/game_TM/modules_TM/armColorGold/TreasureColorGoldGiftDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmColorGoldProxy=_RT"armColorGold.ArmColorGoldProxy"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
_B(_M,"dispose",224,"ctor",6034,"initLayout",8080,"createEventTable",7107,"createTabSound",1979)
_BT(_M,"updateUI",7697)
function updateGift(a,b)
local c=g.databaseManager_TM.treasureColorGoldGiftReader:getRowById(a.gift)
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
_BT(_M,"updateLimit",7087,"updateLimit1",7151,"getName",491) end)
_R("game/game_TM/modules_TM/armColorGold/TreasureColorGoldPanel",function(...) module(...,_SM"armColorGold.TreasureColorGoldPanel",_PS)
_M=getfenv(1)
ResourcesUI=_RT"uiModule.ResourcesFreeCombineUI"
BaseItemBigIcon=require("game.game_TM.struct_TM.itemIcon.BaseItemBigIcon")
ArmColorGoldUtil=_RT"armColorGold.ArmColorGoldUtil"
HeroProgressItemSlot=_RT"heroFormation.component.HeroProgressItemSlot"
ArmColorGoldProxy=_RT"armColorGold.ArmColorGoldProxy"
ArmSucessEffectUtil=_RT"arm.ArmSucessEffectUtil"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
_B(_M,"initLayout",3184)
function setCanColorGoldUp(a,b)
if b then
local c=g.mainData_TM.userdata.currentConfig["treasure_colorGold_number"]
local d=true
a.panel_item1:setVisible(d)
a.image_itemBg:setVisible(d)
a.label_num3:setVisible(not d)
else
a._btn_complete:setVisible(false)
a.panel_item1:setVisible(false)
a.panel_item2:setVisible(false)
a.image_itemBg:setVisible(false)
a.panel_bottle:setVisible(false)
a.buttonAuto:setVisible(false)
a.label_num3:setVisible(false)
end
end
_B(_M,"setCanOperate",4512)
_BT(_M,"showUpColorGoldOkPanelQuick",6951)
function onButtonColorGoldQuick(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
a.rank_before=a.arm.colorGold_rank
local b=function(b)
a:updateValue()
a:updateLihuiSprite(b)
a:updateMaterials()
a:setCanOperate(a.isCanOperate)
end
local c=function()
if a.arm.colorGold_level~=0 then
a.select_level=a.arm["colorGold_level"]+1
a:playUpLevelEffect(b)
for c=a.rank_before+1,a.arm["colorGold_rank"]do
local d=a["panel_rank"..c]
UIEffectUtil:playArmature("hero_colorgold_effect",nil,ccp(75,76),1,d,0,nil,nil,1.1)
end
else
for e=a.rank_before+1,a.arm["colorGold_rank"]-1 do
local f=a["panel_rank"..e]
UIEffectUtil:playArmature("hero_colorgold_effect",nil,ccp(75,76),1,f,0,nil,nil,1.1)
end
for g=1,3 do
if a.arm["colorGold_rank"]<g-1 then
a["image_rankBg3"..g]:setOpacity(255)
elseif a.arm["colorGold_rank"]==g-1 then
a["image_rankBg3"..g]:setOpacity(255*(1-a.arm["colorGold_level"]/12))
else
a["image_rankBg3"..g]:setOpacity(0)
end
end
a.select_level=a.arm["colorGold_level"]+1
b(true)
a:playUpRankEffect(function()
a:showUpColorGoldOkPanelQuick(rank_before)
end)
end
end
if a._proxy:sendTreasureToColorGoldQuick(a.arm,c)then
a:setCanOperate(false)
else
a:setCanOperate(true)
end
end
_B(_M,"createTabSound",7287)
function createEventTable(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_level"]=function()a:onButtonColorGold()end
b["Button_auto"]=function()a:onButtonColorGoldQuick()end
b["Button_gift"]=function()
if a.arm.colorGoldRoute==0 then
g.moduleManager.open(g.panelNameConst_TM.treasureColorGoldRoutePanel,a.arm)
else
g.moduleManager.open(g.panelNameConst_TM.treasureColorGoldGiftPanel,{a.arm})
end
end
b["Button_yulan"]=function()a:onButtonYulan()end
b["Panel_item1"]=function()a:onPanelItem1()end
b["Panel_item2"]=function()a:onPanelItem2()end
b["Panel_effect1"]=function()a:onPanelAttr(1)end
b["Panel_effect2"]=function()a:onPanelAttr(2)end
b["Panel_effect3"]=function()a:onPanelAttr(3)end
return b
end end)
