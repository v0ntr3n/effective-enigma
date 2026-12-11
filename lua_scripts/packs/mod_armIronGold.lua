local _P=require("packs.init")local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P
.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru _R(
"game/modules/armIronGold/ArmIronGoldAttrPanel",function(...)module(...,_SU"BasePanel",_PS)ArmIronGoldAttrItemAttr=_RM
"armIronGold.component.ArmIronGoldAttrItemAttr"ArmIronGoldAttrItemCost=_RM"armIronGold.component.ArmIronGoldAttrItemCost"
AwakeIronGoldAttrItemCost=_RM"armIronGold.component.AwakeIronGoldAttrItemCost"ArmJiBanPanel=_RU
"itemsTipsUI.arm.components.ArmJiBanPanel"ArmConst=_RC"ArmConst"TabButtonList=_RU"TabButtonList"_B(_M,"ctor",4225)function
initLayout(a)a.panel=g.baseJsonUI:new("UI_jewel_ironGold_data")a:addWidget(a.panel)a.listView=a.panel:getUIByName(
"ListView_tupodesc")a._btnAttr=a.panel:getUIByName("Button_shuxing")a._btnCost=a.panel:getUIByName("Button_xiaohao")local b=a
.panel:getUIByName("Label_title")end function _onAttr(a)a.listView:removeAllItems()local b b=ArmIronGoldAttrItemAttr:new()b:
setData(a.args)a.listView:pushBackCustomItem(b)if a.args["ironGold_union"]then local c=ArmJiBanPanel:new()c:setData(a.args[
"ironGold_union"],a.title)a.listView:pushBackCustomItem(c)end end function _onCost(a)a.listView:removeAllItems()local b=a.
args.arm if ArmConst.isArm(b.type)then local c=ArmIronGoldAttrItemCost:new()c:setData(a.args)a.listView:pushBackCustomItem(c)
elseif ArmConst.isAwake(b.type)then local d=AwakeIronGoldAttrItemCost:new()d:setData(a.args)a.listView:pushBackCustomItem(d)
elseif ArmConst.isTreasure(b.type)then local e=TreasureTrayGoldAttrItemCost:new()e:setData(a.args)a.listView:
pushBackCustomItem(e)elseif ArmConst.isGodArm(b.type)then local f=GodArmIronGoldAttrItemCost:new()f:setData(a.args)a.listView
:pushBackCustomItem(f)elseif ArmConst.isPet(b.type)then local g=PetIronGoldAttrItemCost:new()g:setData(a.args)a.listView:
pushBackCustomItem(g)end end _B(_M,"_initButtons",7508)function getName(a)return g.panelNameConst.armIronGoldAttrPanel end
end)_R("game/modules/armIronGold/ArmIronGoldChangeRoutePanel",function(...)module(...,_SU"BasePanel",_PS)NAME={lang("ui_1016"
),lang("ui_791"),lang("translate_3123")}function ctor(a,b,c)super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.arm=c[1]a.ironGoldRoute=c[2]a.cb=c[3]a:
initLayout()a:setOutSideClose(true)a:initDes()end _B(_M,"initLayout",6489,"createEventTable",4189,"onConfirm",1776,
"createTabSound",3341)function getName(a)return g.panelNameConst.armIronGoldChangeRoutePanel end _B(_M,"dispose",224)function
initDes(a)local b=lang("translate_4556")a.labelDes:setText(b)local c=g.mainData.userdata.currentConfig.jewel_ironGold_reset a
.labelGold:setText(c)a.panelCost:setVisible(true)end end)_R("game/modules/armIronGold/ArmIronGoldNewArmPanel",function(...
)module(...,_SU"BasePanel",_PS)ArmPurpleGoldAttrItemGift=_RM"armPurpleGold.component.ArmPurpleGoldAttrItemGift"
ArmDarkGoldAttrItemGift=_RM"armDarkGold.component.ArmDarkGoldAttrItemGift"ArmGoldAttrItemGift=_RM
"armGold.component.ArmGoldAttrItemGift"ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"GodArmInfoItemUnion=_RM
"godArm.component.attr.GodArmInfoItemUnion"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"ArmConst=_RC"ArmConst"
ArmFragmentDetailCell=_RU"itemsTipsUI.armFragment.components.ArmFragmentDetailCell"ArmDetailSuitCell=_RU
"itemsTipsUI.arm.components.ArmDetailSuitCell"ArmDetailInfoCell=_RU"itemsTipsUI.arm.components.ArmDetailInfoCell"
ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"ArmStarMasterCell=_RU
"itemsTipsUI.arm.components.ArmStarMasterCell"ArmStarGiftCell=_RU"itemsTipsUI.arm.components.ArmStarGiftCell"
TreasureGiftPanel=_RU"itemsTipsUI.arm.components.TreasureGiftPanel"PetGildGoldItemSkill=_RM
"armGildGold.component.PetGildGoldItemSkill"TemplateItem=_RS"item.TemplateItem"ArmPurpleGoldSuitTipsSkillItem=_RM
"armPurpleGold.component.ArmPurpleGoldSuitTipsSkillItem"ArmPurpleGoldSuitTipsAttrItem=_RM
"armPurpleGold.component.ArmPurpleGoldSuitTipsAttrItem"ArmColorGoldSuitTipsSkillItem=_RM
"armColorGold.component.ArmColorGoldSuitTipsSkillItem"ArmColorGoldSuitTipsAttrItem=_RM
"armColorGold.component.ArmColorGoldSuitTipsAttrItem"ArmTrayGoldSuitTipsSkillItem=_RM
"armTrayGold.component.ArmTrayGoldSuitTipsSkillItem"ArmTrayGoldSuitTipsAttrItem=_RM
"armTrayGold.component.ArmTrayGoldSuitTipsAttrItem"ArmIronGildSuitTipsSkillItem=_RM
"armGildGold.component.ArmGildGoldSuitTipsSkillItem"ArmGildGoldSuitTipsAttrItem=_RM
"armGildGold.component.ArmGildGoldSuitTipsAttrItem"ArmIronGoldSuitTipsSkillItem=_RM
"armIronGold.component.ArmIronGoldSuitTipsSkillItem"ArmIronGoldSuitTipsAttrItem=_RM
"armIronGold.component.ArmIronGoldSuitTipsAttrItem"_B(_M,"dispose",3912,"ctor",3758)function initLayout(a)a.panel=g.
baseJsonUI:new("UI_jewel_ironGold_preview")a.panel:getUIByName("Panel_2"):setTouchEnabled(false)a.panel:getUIByName(
"Image_bg2"):setTouchEnabled(true)a:addWidget(a.panel)a._lb_name=a.panel:getUIByName("Label_heroname")a.listView=a.panel:
getUIByName("ListView_newhero_des")a._panel_arm=a.panel:getUIByName("Panel_hero")local b=""local c=0 local d=nil if a.arm:
isIronGoldMax()then b=a.arm["dbItem"]["name"]d=a.arm["dbItem"]["id"]c=a.arm["dbItem"].item_class else local e=a.arm["dbItem"]
["after_ironGold"]local f=g.itemFactory:getRecord(e)b=f["name"]d=f["id"]c=f.item_class end a._lb_name:setText(b)local h=ccc3(
g.qualityColourConst.getColourByQualityId(13))a._lb_name:setColor(h)g.util.addLabelStroke(a._lb_name,ccc3(0x88,0x34,0x32),2)a
:addArmIcon(d)if ArmConst.isArm(a.arm.type)then a:initArmAttr(d)else if(ArmConst.isPet(a.arm.type))then local i=a.arm.dbItem.
ironGold_skill if i then local j=PetIronGoldItemSkill:new()j:setData({i})a.listView:pushBackCustomItem(j)end end local k=
ArmJiBanPanel:new()local l=lang("ui_226")if(ArmConst.isAwake(a.arm.type))then l=lang("arm_17")local m=a.arm["dbItem"][
"ironGold_union1"]k:setData(m,l)a.listView:pushBackCustomItem(k)elseif(ArmConst.isTreasure(a.arm.type))then l=lang(
"translate_642")local n={}if a.arm:isTrayGoldMax()then gold_union=a.arm["dbItem"]["ironGold_union1"]else local o=g.
itemFactory:getRecord(a.arm["dbItem"]["after_ironGold"])gold_union=o["ironGold_union1"]end k:setData(gold_union,l)a.listView:
pushBackCustomItem(k)elseif ArmConst.isGodArm(a.arm.type)then local p=a.arm.dbItem if not a.arm:isTrayGoldMax()then p=g.
itemFactory:getRecord(a.arm["dbItem"]["after_trayGold"])end k=GodArmInfoItemUnion:new()k:setDbItem(p)a.listView:
pushBackCustomItem(k)elseif ArmConst.isArm(a.arm.type)then l=lang("translate_643")local q={}if a.arm:isPurpleGoldMax()then
gold_union=a.arm["dbItem"]["union_hero"]else local r=g.itemFactory:getRecord(a.arm["dbItem"]["after_purpleGold"])gold_union=r
["union_hero"]end k:setData(gold_union,l)a.listView:pushBackCustomItem(k)else local s=g.itemFactory:getItemTypeByTid(a.arm.
dbItem.id)if g.itemConsts.ITEM_TYPE_BROCHURE==s then if a.arm["dbItem"]["purpleGold_gift"..a.arm.route]and#a.arm["dbItem"][
"purpleGold_gift"..a.arm.route]>0 then local t=ArmPurpleGoldAttrItemGift:new()t:setData(a.arm["dbItem"]["purpleGold_gift"..a.
arm.route])a.listView:pushBackCustomItem(t)end local u=a.arm.dbItem.trayGold_skill if u then local v=PetGoldItemSkill:new()v:
setData({u})a.listView:pushBackCustomItem(v)end end end end end _B(_M,"addArmIcon",6581)function addPurpleGoldSuit(a)local b=
g.itemFactory:getRecord(a.arm.dbItem.after_purpleGold or a.arm.dbItem.id)local c=b.purpleGoldsuit_skill_id local d=b.
purpleGoldsuit_base_id local e=4 local f=g.databaseManager.suitReader:getRowById(c)local h=f.lock_num local i=g.baseJsonUI:
new("UI_arm_purpleGold_skill")a.listView:pushBackCustomItem(i)for j,k in ipairs(h)do for l,m in ipairs(f["super_herogift"..j]
)do local n=ArmPurpleGoldSuitTipsSkillItem:new()n:setData({record=g.databaseManager.herogiftReader:getRowById(m),suitNum=k,
isActivated=false})a.listView:pushBackCustomItem(n)end end c=b.colorGoldsuit_skill_id f=g.databaseManager.suitReader:
getRowById(c)h=f.lock_num for o,p in ipairs(h)do for q,r in ipairs(f["super_herogift"..o])do local s=
ArmColorGoldSuitTipsSkillItem:new()s:setData({record=g.databaseManager.herogiftReader:getRowById(r),suitNum=p,isActivated=
false})a.listView:pushBackCustomItem(s)end end c=a.arm.dbItem.trayGoldsuit_skill_id f=g.databaseManager.suitReader:
getRowById(c)h=f.lock_num for t,u in ipairs(h)do for v,w in ipairs(f["super_herogift"..t])do local x=
ArmTrayGoldSuitTipsSkillItem:new()x:setData({record=g.databaseManager.herogiftReader:getRowById(w),suitNum=u,isActivated=
false})a.listView:pushBackCustomItem(x)end end c=a.arm.dbItem.ironGoldsuit_skill_id f=g.databaseManager.suitReader:
getRowById(c)h=f.lock_num for y,z in ipairs(h)do for A,B in ipairs(f["super_herogift"..y])do local C=
ArmIronGoldSuitTipsSkillItem:new()C:setData({record=g.databaseManager.herogiftReader:getRowById(B),suitNum=z})a.listView:
pushBackCustomItem(C)end end local D=g.databaseManager.suitReader:getRowById(d)local E=D.lock_num local F={}for G,H in
ipairs(E)do F[H]={D["astAttr"..G],D["super_astAttr"..G]}end i=ArmPurpleGoldSuitTipsAttrItem:new()i:setDataInfo(F,0,d)a.
listView:pushBackCustomItem(i)d=b.colorGoldsuit_base_id D=g.databaseManager.suitReader:getRowById(d)E=D.lock_num local I={}
for J,K in ipairs(E)do I[K]={D["astAttr"..J],D["super_astAttr"..J]}end i=ArmColorGoldSuitTipsAttrItem:new()i:setDataInfo(I,0,
d)a.listView:pushBackCustomItem(i)d=a.arm.dbItem.trayGoldsuit_base_id D=g.databaseManager.suitReader:getRowById(d)E=D.
lock_num local L={}for M,N in ipairs(E)do L[N]={D["astAttr"..M],D["super_astAttr"..M],isActivated=false}end i=
ArmTrayGoldSuitTipsAttrItem:new()i:setDataInfo(L,0,d)a.listView:pushBackCustomItem(i)d=a.arm.dbItem.ironGoldsuit_base_id D=g.
databaseManager.suitReader:getRowById(d)E=D.lock_num local O={}for P,Q in ipairs(E)do O[Q]={D["astAttr"..P],D["super_astAttr"
..P]}end i=ArmIronGoldSuitTipsAttrItem:new()i:setDataInfo(O,e,d)a.listView:pushBackCustomItem(i)end _B(_M,"initArmAttr",8402,
"getSuitAttr",7221)function getName(a)return g.panelNameConst.armIronGoldNewArmPanel end end)_R(
"game/modules/armIronGold/ArmIronGoldOkPanel",function(...)module(...,_SM"armRed.ArmToRedOkPanel",_PS)ArmConst=_RC"ArmConst"
ArmRedProxy=_RM"armRed.ArmRedProxy"jinengjiesuoTX="common/jinengjiesuoTX"_B(_M,"loadRes",2420,"removeRes",2423,"parseArgs",
4940)function updateValue(a)if ArmConst.isTreasure(a.arm.type)then a.title:loadTexture(string.format("%s%s.png",g.
resPathConst.PublicSource,"word/public_word_zhouhua"))elseif ArmConst.isGodArm(a.arm.type)then a.title:loadTexture(string.
format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_zhouhua"))elseif ArmConst.isPet(a.arm.type)then a.title:
loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_zhouhua"))else a.title:loadTexture(string.
format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_zhouhua"))end local b if a.skill_id then skillId=a.skill_id a
.haveGift=true a.isSkill=true local c=g.databaseManager.skillPetReader:getRowById(skillId)a.iconQuality=ImageView:create()a.
iconQuality:ignoreContentAdaptWithSize(false)a.panel_skill:addChild(a.iconQuality)a._frame=g.util:getColorBgPathByQuality(c.
quality)a.iconQuality:loadTexture(a._frame)a.iconQuality:setSize(CCSize(80,80))a.iconQuality:setAnchorPoint(ccp(.5,.5))a.
iconQuality:setScale(0)a.imgSkill=ImageView:create()a.imgSkill:ignoreContentAdaptWithSize(false)a.imgSkill:loadTexture(string
.format("%s%s.png",g.resPathConst.Icon,c.icon))a.imgSkill:setSize(CCSize(80,80))a.iconQuality:addChild(a.imgSkill)a.imgSkill:
setAnchorPoint(ccp(.5,.5))a.label_unlock:setText" "a.label_des:setText" "a.des=nil if c.add_trigger_skill then local d=g.
databaseManager.skillReader:getRowById(c.add_trigger_skill)local e=a:getSkillDes(d,1)a.des=e else for f,h in ipairs(c.
attri_ids)do local i=g.databaseManager.affixReader:getName(h[1])local j=g.databaseManager.affixReader:getShowValue(h[1],h[2])
if a.des then a.des=string.format("%s,%s:+%s",a.des,i,j)else a.des=string.format("%s:+%s",i,j)end end end else if b then a.
haveGift=true local k=g.databaseManager.herogiftReader:getRowById(b)a.label_unlock:setText(k.name)a.label_des:setText" "a.des
=k.des else a.haveGift=false a.panel_gift:setVisible(false)end end local l=a.arm.ironGold_rank a.labelName1:setColor(ccc3(
0xff,0x8a,0x00))a.labelName2:setColor(ccc3(0xff,0x8a,0x00))local m=lang"translate_4555"a.labelName1:setText(string.format(m,l
-1))a.labelName2:setText(string.format(m,l))a.attr_add={}for n=1,4 do local o=a[string.format("label_attrName%s",n)]local p=a
[string.format("label_attrBefore%s",n)]local q=a[string.format("label_attrAfter%s",n)]local r=a[string.format("label_num%s",n
)]local s=a[string.format("image_point%s",n)]local t=a[string.format("image_add%s",n)]local u=a.attr_after[n]if u and u[1]<
9999999 then local v=u[1]local w=g.databaseManager.affixReader:getName(v)local x=a.attr_before[v]or 0 local y=u[2]o:setText(w
)p:setText(x)q:setText(y)r:setText(0)a.attr_add[n]=y-x s:setVisible(true)t:setVisible(true)else o:setText""p:setText""q:
setText""r:setText""s:setVisible(false)t:setVisible(false)end end end _B(_M,"getSkillDes",6091,"getSkillValue",4143,
"playEffect",7469,"playSkillAction",7938)function getName(a)return g.panelNameConst.armIronGoldOkPanel end _B(_M,"close",2271
)end)_R("game/modules/armIronGold/ArmIronGoldProxy",function(...)module(...,_SC"BaseProxy",_PS)ArmConst=_RC"ArmConst"
BagConsts=_RM"bag.BagConst.BagConsts"_B(_M,"ins",951,"ctor",223)function isAwakeCanEnterIronGold(a,b,c)local d=b["dbItem"][
"ironGold_open"]if not d or d~=1 then if(c)then g.alertSuspend:showAlert(lang("translate_4551"))end return false end if b.
dbItem.quality<g.itemQualityConst.ITEN_QUALITY_GILD_GOLD then if(c)then g.alertSuspend:showAlert(string.format(lang(
"translate_4552")))end return false end return true end function isTreasureCanEnterIronGold(a,b,c)local d=b["dbItem"][
"ironGold_open"]if not d or d~=1 then if(c)then g.alertSuspend:showAlert(lang("translate_4274"))end return false end if b.
dbItem.quality<g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD then if(c)then g.alertSuspend:showAlert(string.format(lang(
"translate_4275")))end return false end return true end function _onIronChangeRoute(a,b,c,d,e,f)d.ironGoldRoute=e local h=d.dbItem.item_transfer_cost[1]g.spendManager:spendByInfo(h[1],h[2])d:_init()d:_calculateAttr()g.alertSuspend:showAlert(lang("translate_2835"))sendNotification(g.noteConst.ARM_TO_GOLD_OK,d)if f then f()end end function armChangeRoute(a,b,c,d)local e=b.dbItem.item_transfer_cost[1]if not g.spendManager:checkIsEnoughByInfo(e[1],e[2],true)then return false end g.network:sendMsg("forge.changeIronGoldArmRoute",function(e,f)a:_onIronChangeRoute(e,f,b,c,d)end,{b.id,c})return true end function awakeChangeRoute(a,b,c,d)local e=b.dbItem.item_transfer_cost[1]if not g.spendManager:checkIsEnoughByInfo(e[1],e[2],true)then return false end g.network:sendMsg("forge.changeIronGoldAwakeRoute",function(e,f)a:_onIronChangeRoute(e,f,b,c,d)end,{b.id,c})return true end function treasureChangeRoute(a,b,c,d)local e=b.dbItem.item_transfer_cost[1]if not g.spendManager:checkIsEnoughByInfo(e[1],e[2],true)then return false end g.network:sendMsg("forge.changeIronGoldTreasureRoute",function(e,f)a:_onIronChangeRoute(e,f,b,c,d)end,{b.id,c})return true end _B(_M,
"getFormationTrayGoldGiftNum",5666,"getFormationAwakeTrayGoldGiftNum",5673,"getFormationTreasureTrayGoldGiftNum",5677,
"getPositionTrayGoldGiftNum",6321)function sendAwakeToIronGold(a,b,c)if(a:isAwakeCanToIronGold(b,true)==false)then return end
g.network:sendMsg(g.netConst.CS_FORGE_TOIRONGOLDAWAKE,function(d,e)a:onToIronGold(d,e,b,c)end,{b.id})return true end function
onToIronGold(a,b,c,d,e)if b=="ok"then if ArmConst.isArm(d.type)or ArmConst.isAwake(d.type)or ArmConst.isTreasure(d.type)or
ArmConst.isPet(d.type)then local f=d["dbItem"]["ironGold_cost_coin"]g.mainData.userdata:delCopper(f)d:ironGoldLevelUp()end if
(d:isIronGoldMax())then if d.formationPos then local h=g.mainData.heroFormationData:updateArmUnionState(d.formationPos)g.
tipsManager:showAttributeChangeTips({["union"]=h,["gap"]=-50})end sendNotification(g.noteConst.ARM_TO_GOLD_OK,d)d:initSuit()d
:setIronGoldGifts(d.ironGoldGifts)end if(e)then e()end end end function awakeChooseRoute(a,b,c,d)g.network:sendMsg(g.netConst
.CS_FORGE_CHOOSEIRONROUTEAWAKE,function(e,f)a:onAwakeChooseRoute(e,f,b,c,d)end,{b.id,c})return true end function
onAwakeChooseRoute(a,b,c,d,e,f)if(b=="ok")then d.ironGoldRoute=e d:_init()d:_calculateAttr()sendNotification(g.noteConst.
ARM_TO_GOLD_OK,d)if f then f()end end end function awakeAddGift(a,b,c,d)if(a:isAwakeCanAddGift(b,c)==false)then return end g.
network:sendMsg(g.netConst.CS_FORGE_IRONGIFTAWAKE,function(e,f)a:onAwakeAddGift(b,c,d)end,{b.id,c})end function
isAwakeCanAddGift(a,b,c,d)local e=g.databaseManager.awakeIronGoldGiftReader:getRowById(c)if b.ironGoldGifts[c]and b.
ironGoldGifts[c]>=e.level then return false,lang("translate_3140")end if b.ironGold_rank<e.limit then return false,lang(
"translate_4553")..e.limit end local f=false for h,i in ipairs(e.gift_limit)do if b.ironGoldGifts[i]and b.ironGoldGifts[i]>0
then f=true end end if not f and next(e.gift_limit)then return false,lang("translate_3142")end if b._ironGoldGiftPointUsed<(e
.gift_point_limit or 0)then return false,lang("translate_3143")..e.gift_point_limit end for j,k in ipairs(e.limitgift)do if b
.ironGoldGifts[k]and b.ironGoldGifts[k]>0 then return false,lang("translate_3144")end end local l=e.cost[(b.ironGoldGifts[c]
or 0)+1]if l+b._ironGoldGiftPointUsed>b._ironGoldGiftPoint then return false,lang("translate_3126")end return true end
function onAwakeAddGift(a,b,c,d)b.ironGoldGifts[c]=(b.ironGoldGifts[c]or 0)+1 local e=g.databaseManager.
awakeIronGoldGiftReader:getRowById(c)b._ironGoldGiftPointUsed=b._ironGoldGiftPointUsed+e.cost[b.ironGoldGifts[c]]b:
updateIronGoldGiftMap()b:_calculateAttr()b:_setCalculateFlag()g.mainData.heroFormationData:calculateArmAttrGiftAddAll(
)sendNotification(g.noteConst.GILD_GOLD_GIFT_CHANGE)if d then d()end end function awakeResetGift(a,b,c)if(not b.ironGoldRoute
or b.ironGoldRoute==0)then return end local d=g.mainData.userdata.currentConfig.ironGold_reset if not g.spendManager:
checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then return false end g.network:sendMsg(g.netConst.
CS_FORGE_RESETIRONGIFTAWAKE,function(d,e)a:onAwakeResetGift(b,c)end,{b.id})end function onAwakeResetGift(a,b,c)local d=g.
mainData.userdata.currentConfig.jewel_ironGold_reset g.spendManager:spendByInfo(g.priceTypeConst.GOLD,d)b.ironGoldRoute=1 b.
ironGoldGifts={}b._ironGoldGiftPointUsed=0 b:updateIronGoldGiftMap()b:_calculateAttr()b:_setCalculateFlag()g.mainData.
heroFormationData:calculateArmAttrGiftAddAll()sendNotification(g.noteConst.GILD_GOLD_GIFT_CHANGE)if c then c()end end
function isGiftRedPoint(a,b)if ArmConst.isArm(b.type)then if b.ironGoldRoute==0 then return b:isUpIronGold()end for c,d in
ipairs(b.dbItem.ironGoldgift[b.ironGoldRoute])do if a:isArmCanAddGift(b,d)then return true end end return false elseif
ArmConst.isAwake(b.type)then b.ironGoldRoute=1 for e,f in ipairs(b.dbItem.ironGoldgift[b.ironGoldRoute])do if a:
isAwakeCanAddGift(b,f)then return true end end return false elseif ArmConst.isTreasure(b.type)then if b.ironGoldRoute==0 then
return b:isUpIronGold()end for g,h in ipairs(b.dbItem.ironGoldgift[b.ironGoldRoute])do if a:isTreasureCanAddGift(b,h)then
return true end end return false elseif ArmConst.isPet(b.type)then if b.ironGoldRoute==0 then return b:isUpIronGold()end for
i,j in ipairs(b.dbItem.ironGoldgift[b.ironGoldRoute])do if a:isPetCanAddGift(b,j)then return true end end return false end
end function isAwakeCanToIronGold(a,b,c)local d=b["dbItem"]["ironGold_open"]if not d or d~=1 then if(c)then g.alertSuspend:
showAlert(lang("translate_4551"))end return false end if b:isIronGoldMax()then if(c)then g.alertSuspend:showAlert(lang(
"translate_4554"))end return false end if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_GILD_GOLD then if(c)then g.
alertSuspend:showAlert(string.format(lang("translate_4552")))end return false end local e=b.ironGold_level_attr_index+1 local
f=b.dbItem.ironGold_cost_coin if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f or 0,c)then return false
end local h=b.dbItem local i=h.ironGold_cost_item[1][1]local j=h.ironGold_cost_num local k=h.ironGold_cost_item[1][2]local l=
h.ironGold_cost_num if i then local m=i local n=j[e][1]if n>0 and n>g.mainData.bagData:getNumByTempId(m)then if c then g.
moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=m})end return false end end if k then local o=k local p=l
[e][2]if p>0 and p>g.mainData.bagData:getNumByTempId(o)then if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{
type="item",data=o})end return false end end return true end function getFormationAwakeIronGoldGiftNum(a,b)local c=g.mainData
.heroFormationData:getAllAwakes()local d=0 for e,f in ipairs(c)do if f.ironGoldGifts and f.ironGoldGifts[b]and f.
ironGoldGifts[b]>0 then d=d+1 end end return d end function petChangeRoute(a,b,c,d)local e=b.dbItem.item_transfer_cost[1]if not g.spendManager:checkIsEnoughByInfo(e[1],e[2],true)then return false end g.network:sendMsg("forge.changeIronGoldPetRoute",function(e,f)a:_onIronChangeRoute(e,f,b,c,d)end,{b.id,c})return true end function petResetGift(a,b,c)if(not b.
ironGoldRoute or b.ironGoldRoute==0)then return end local d=g.mainData.userdata.currentConfig.ironGold_reset if not g.
spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then return false end g.network:sendMsg(g.netConst.
CS_FORGE_RESETIRONGIFTPET,function(d,e)a:onPetResetGift(b,c)end,{b.id})end function petChooseRoute(a,b,c,d)g.network:sendMsg(g.netConst.CS_FORGE_CHOOSEIRONROUTEPET,function(e,f)a:onPetChooseRoute(e,f,b,c,d)end,{b.id,c})return true end function petAddGift(a,b,c,d)if(a:isPetCanAddGift(b,c)==false)then return end g.network:sendMsg(g.netConst.CS_FORGE_IRONGIFTPETE,function(e,f)a:onPetAddGift(b,c,d)end,{b.id,c})end _B(_M,"onPetResetGift",6630,"onPetChooseRoute",4831)function onPetAddGift(a,b,c,d)b.ironGoldGifts[c]=(b.
ironGoldGifts[c]or 0)+1 local e=g.databaseManager.petIronGoldGiftReader:getRowById(c)b._ironGoldGiftPointUsed=b.
_ironGoldGiftPointUsed+e.cost[b.ironGoldGifts[c]]b:updateIronGoldGiftMap()b:_calculateAttr()b:_setCalculateFlag()g.mainData.
heroFormationData:calculateArmAttrGiftAddAll()sendNotification(g.noteConst.GILD_GOLD_GIFT_CHANGE)if d then d()end end
function isPetCanAddGift(a,b,c,d)local e=g.databaseManager.petIronGoldGiftReader:getRowById(c)if b.ironGoldGifts[c]and b.
ironGoldGifts[c]>=e.level then return false,lang("translate_3140")end if b.ironGold_rank<e.limit then return false,lang(
"translate_4258")..e.limit end local f=false for h,i in ipairs(e.gift_limit)do if b.ironGoldGifts[i]and b.ironGoldGifts[i]>0
then f=true end end if not f and next(e.gift_limit)then return false,lang("translate_3142")end if b._ironGoldGiftPointUsed<(e
.gift_point_limit or 0)then return false,lang("translate_3143")..e.gift_point_limit end for j,k in ipairs(e.limitgift)do if b
.ironGoldGifts[k]and b.ironGoldGifts[k]>0 then return false,lang("translate_3144")end end local l=e.cost[(b.ironGoldGifts[c]
or 0)+1]if l+b._ironGoldGiftPointUsed>b._ironGoldGiftPoint then return false,lang("translate_3126")end return true end
function getFormationPetIronGoldGiftNum(a,b)local c=0 local d=g.mainData.heroFormationData:getAllPets()for e,f in ipairs(d)do
if f.ironGoldGifts and f.ironGoldGifts[b]and f.ironGoldGifts[b]>0 then c=c+1 end end return c end function sendPetToIronGold(
a,b,c)if(a:isPetCanToIronGold(b,true)==false)then return end g.network:sendMsg(g.netConst.CS_FORGE_TOIRONGOLDPET,function(d,e
)a:onToIronGold(d,e,b,c)end,{b.id})return true end function isPetCanToIronGold(a,b,c)local d=b["dbItem"]["ironGold_open"]if
not d or d~=1 then if(c)then g.alertSuspend:showAlert(lang("translate_4314"))end return false end if b:isIronGoldMax()then if
(c)then g.alertSuspend:showAlert(lang("translate_4315"))end return false end if b.dbItem.quality<g.itemQualityConst.
ITEN_QUALITY_TRAY_GOLD then if(c)then g.alertSuspend:showAlert(string.format(lang("translate_4316")))end return false end
local e=g.mainData.userdata.currentConfig.pet_ironGold_limit if(b.reinforce_level<e)then if(c)then g.alertSuspend:showAlert(
string.format(lang("translate_4317"),e))end return false end local f=b.ironGold_level_attr_index+1 local h=b.dbItem.
ironGold_cost_coin if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,h or 0,c)then return false end local i=b
.dbItem local j=i.ironGold_cost_item local k=i.ironGold_cost_num local l=i.ironGold_cost_item2 local m=i.ironGold_cost_item2
if j then local n=j local o=k[f]if o>0 and o>g.mainData.bagData:getNumByTempId(n)then if c then g.moduleManager.open(g.
panelNameConst.bagGuidePanel,{type="item",data=n})end return false end end if l then local p=l[f][1]local q=m[f][2]if q>0 and
g.itemFactory:getItemTypeByTid(p)~=g.itemConsts.ITEM_TYPE_PET and q>g.mainData.bagData:getNumByTempId(p)then if c then g.
moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=p})end return false elseif q>0 and g.itemFactory:
getItemTypeByTid(p)==g.itemConsts.ITEM_TYPE_PET and q>require("game.modules.pet.PetProxy"):ins():getPetItemMaterialNum(p,b)
then if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=p})end return false end end return true
end function isPetCanEnterIronGold(a,b,c)local d=b["dbItem"]["ironGold_open"]if not d or d~=1 then if(c)then g.alertSuspend:
showAlert(lang("translate_4314"))end return false end if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD then if(c
)then g.alertSuspend:showAlert(string.format(lang("translate_4316")))end return false end return true end function
isTreasureCanToIronGold(a,b,c)local d=b["dbItem"]["ironGold_open"]if not d or d~=1 then if(c)then g.alertSuspend:showAlert(
lang("translate_4274"))end return false end if b:isIronGoldMax()then if(c)then g.alertSuspend:showAlert(lang("translate_4352"
))end return false end if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD then if(c)then g.alertSuspend:showAlert(
string.format(lang("translate_4275")))end return false end local e=b.ironGold_level_attr_index+1 local f=b.dbItem.
ironGold_cost_coin if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f or 0,c)then return false end local h=b
.dbItem local i=h.ironGold_cost_item[1][1]local j=h.ironGold_cost_num local k=h.ironGold_cost_item[1][2]local l=h.
ironGold_cost_num if i then local m=i local n=j[e][1]if n>0 and n>g.mainData.bagData:getNumByTempId(m)then if c then g.
moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=m})end return false end end if k then local o=k local p=l
[e][2]if p>0 and p>g.mainData.bagData:getNumByTempId(o)then if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{
type="item",data=o})end return false end end return true end function treasureResetGift(a,b,c)if(not b.ironGoldRoute or b.
ironGoldRoute==0)then return end local d=g.mainData.userdata.currentConfig.ironGold_reset if not g.spendManager:
checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then return false end g.network:sendMsg(
"forge.resetIronGoldTreasureGift",function(d,e)a:onTreasureResetGift(b,c)end,{b.id})end function treasureChooseRoute(a,b,c,d)g.network:sendMsg("forge.chooseIronGoldTreasureRoute",function(e,f)a:onTreasureChooseRoute(e,f,b,c,d)end,{b.id,c})return true end _B(_M,"onTreasureResetGift",6630,"onTreasureChooseRoute",4831)function isTreasureCanAddGift(a,b,c,d)local e=g.databaseManager.
treasureIronGoldGiftReader:getRowById(c)if b.ironGoldGifts[c]and b.ironGoldGifts[c]>=e.level then return false,lang(
"translate_3140")end if b.ironGold_rank<e.limit then return false,lang("translate_4258")..e.limit end local f=false for h,i
in ipairs(e.gift_limit)do if b.ironGoldGifts[i]and b.ironGoldGifts[i]>0 then f=true end end if not f and next(e.gift_limit)
then return false,lang("translate_3142")end if b._ironGoldGiftPointUsed<(e.gift_point_limit or 0)then return false,lang(
"translate_3143")..e.gift_point_limit end for j,k in ipairs(e.limitgift)do if b.ironGoldGifts[k]and b.ironGoldGifts[k]>0 then
return false,lang("translate_3144")end end local l=e.cost[(b.ironGoldGifts[c]or 0)+1]if l+b._ironGoldGiftPointUsed>b.
_ironGoldGiftPoint then return false,lang("translate_3126")end return true end function treasureAddGift(a,b,c,d)if(a:isTreasureCanAddGift(b,c)==false)then return end g.network:sendMsg("forge.addIronGoldTreasureGift",function(e,f)a:onTreasureAddGift(b,c,d)end,{b.id,c})end function
onTreasureAddGift(a,b,c,d)b.ironGoldGifts[c]=(b.ironGoldGifts[c]or 0)+1 local e=g.databaseManager.treasureIronGoldGiftReader:
getRowById(c)b._ironGoldGiftPointUsed=b._ironGoldGiftPointUsed+e.cost[b.ironGoldGifts[c]]b:updateIronGoldGiftMap()b:
_calculateAttr()b:_setCalculateFlag()g.mainData.heroFormationData:calculateArmAttrGiftAddAll()sendNotification(g.noteConst.
GILD_GOLD_GIFT_CHANGE)if d then d()end end function getFormationTreasureIronGoldGiftNum(a,b)local c=g.mainData.
heroFormationData:getAllTreasures()local d=0 for e,f in ipairs(c)do if f.ironGoldGifts and f.ironGoldGifts[b]and f.
ironGoldGifts[b]>0 then d=d+1 end end return d end function sendTreasureToIronGold(a,b,c)if(a:isTreasureCanToIronGold(b,true)
==false)then return end g.network:sendMsg("forge.toIronGoldTreasure",function(d,e)a:onToIronGold(d,e,b,c)end,{b.
id})return true end function isArmCanEnterIronGold(a,b,c)local d=b["dbItem"]["ironGold_open"]if not d or d~=1 then if(c)then
g.alertSuspend:showAlert(lang("translate_4270"))end return false end if b.dbItem.quality<g.itemQualityConst.
ITEN_QUALITY_TRAY_GOLD then if(c)then g.alertSuspend:showAlert(string.format(lang("translate_4271")))end return false end
local e=g.mainData.userdata.currentConfig.arm_ironGold_limit2 if b.progress_level<e then if(c)then g.alertSuspend:showAlert(
string.format(lang("translate_4436"),e))end return false end local f=g.mainData.userdata.currentConfig.arm_ironGold_limit if
b.reinforce_level<f then if(c)then g.alertSuspend:showAlert(string.format(lang("translate_4437"),f))end return false end
return true end function isArmCanToIronGold(a,b,c)local d=b["dbItem"]["ironGold_open"]if not d or d~=1 then if(c)then g.
alertSuspend:showAlert(lang("translate_4270"))end return false end if b:isIronGoldMax()then if(c)then g.alertSuspend:
showAlert(lang("translate_4438"))end return false end if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD then if(c
)then g.alertSuspend:showAlert(string.format(lang("translate_4271")))end return false end local e=g.mainData.userdata.
currentConfig.arm_ironGold_limit2 if b.progress_level<e then if(c)then g.alertSuspend:showAlert(string.format(lang(
"translate_4436"),e))end return false end local f=g.mainData.userdata.currentConfig.arm_ironGold_limit if b.reinforce_level<f
then if(c)then g.alertSuspend:showAlert(string.format(lang("translate_4437"),f))end return false end local h=b.
ironGold_level_attr_index+1 local i=b.dbItem.ironGold_cost_coin if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.
COPPER,i or 0,c)then return false end local j=b.dbItem local k=j.ironGold_cost_item[1][1]local l=j.ironGold_cost_num local m=
j.ironGold_cost_item[1][2]local n=j.ironGold_cost_num if k then local o=k local p=l[h][1]if p>0 and p>g.mainData.bagData:
getNumByTempId(o)then if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=o})end return false end
end if m then local q=m local r=n[h][2]if r>0 and r>g.mainData.bagData:getNumByTempId(q)then if c then g.moduleManager.open(g
.panelNameConst.bagGuidePanel,{type="item",data=q})end return false end end return true end function armResetGift(a,b,c)if(
not b.ironGoldRoute or b.ironGoldRoute==0)then return end local d=g.mainData.userdata.currentConfig.ironGold_reset if not g.
spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then return false end g.network:sendMsg(
"forge.resetIronGoldArmGift",function(d,e)a:onArmResetGift(b,c)end,{b.id})end function armChooseRoute(a,b,c,d)g.network:sendMsg("forge.chooseIronGoldArmRoute",function(e,f)a:onArmChooseRoute(e,f,b,c,d)end,{b.id,c})return true end _B(_M,"onArmResetGift",6630,"onArmChooseRoute",4831)function isArmCanAddGift(a,b,c,d)local e=g.databaseManager.armIronGoldGiftReader:getRowById(c)if b.
ironGoldGifts[c]and b.ironGoldGifts[c]>=e.level then return false,lang("translate_3140")end if b.ironGold_rank<e.limit then
return false,lang("translate_4258")..e.limit end local f=false for h,i in ipairs(e.gift_limit)do if b.ironGoldGifts[i]and b.
ironGoldGifts[i]>0 then f=true end end if not f and next(e.gift_limit)then return false,lang("translate_3142")end if b.
_ironGoldGiftPointUsed<(e.gift_point_limit or 0)then return false,lang("translate_3143")..e.gift_point_limit end for j,k in
ipairs(e.limitgift)do if b.ironGoldGifts[k]and b.ironGoldGifts[k]>0 then return false,lang("translate_3144")end end local l=e
.cost[(b.ironGoldGifts[c]or 0)+1]if l+b._ironGoldGiftPointUsed>b._ironGoldGiftPoint then return false,lang("translate_3126")
end return true end function armAddGift(a,b,c,d)if(a:isArmCanAddGift(b,c)==false)then return end g.network:sendMsg("forge.addIronGoldArmGift",function(e,f)a:onArmAddGift(b,c,d)end,{b.id,c})end function onArmAddGift(a,b,c,d)b.ironGoldGifts[c]=(b.ironGoldGifts[c]or 0)+1 local
e=g.databaseManager.armIronGoldGiftReader:getRowById(c)b._ironGoldGiftPointUsed=b._ironGoldGiftPointUsed+e.cost[b.
ironGoldGifts[c]]b:updateIronGoldGiftMap()b:_calculateAttr()b:_setCalculateFlag()g.mainData.heroFormationData:
calculateArmAttrGiftAddAll()sendNotification(g.noteConst.GILD_GOLD_GIFT_CHANGE)if d then d()end end function
getFormationArmIronGoldGiftNum(a,b)local c=g.mainData.heroFormationData:getAllArms()local d=0 for e,f in ipairs(c)do if f.
ironGoldGifts and f.ironGoldGifts[b]and f.ironGoldGifts[b]>0 then d=d+1 end end return d end function sendArmToIronGold(a,b,c
)if(a:isArmCanToIronGold(b,true)==false)then return end g.network:sendMsg("forge.toIronGoldArm",function(d,e)a:
onToIronGold(d,e,b,c)end,{b.id})return true end _B(_M,"getPetItemMaterialNum",7253)end)_R(
"game/modules/armIronGold/ArmIronGoldUtil",function(...)module(...,seeall("lib.Class"),_PS)ArmConst=_RC"ArmConst"function
getAttr(a,b,c,d)local e=b["dbItem"]local f={}local h=b["type"]if ArmConst.isAwake(h)then local i=g.mainData.userdata.
currentConfig["jewel_ironGold_number"]if c==i[1]then d=0 end local j=c*(i[2])+d for k=1,j do local l=k local m=g.
databaseManager.awakeIronGoldUpReader:getRowById(l)local n=m["ironGold_atts"]or{}for o,p in pairs(n)do a:_addValue(p[1],p[2],
f)end local q=m["ironGold_all_atts"]or{}for r,s in pairs(q)do a:_addValue(s[1],s[2],f)end end elseif ArmConst.isTreasure(h)
then local t=g.mainData.userdata.currentConfig["treasure_ironGold_number"]if c==t[1]then d=0 end local u=c*(t[2])+d for v=1,u
do local w=v local x=g.databaseManager.treasureIronGoldUpReader:getRowById(w)local y=x["ironGold_atts"]or{}for z,A in pairs(y
)do a:_addValue(A[1],A[2],f)end local B=x["ironGold_all_atts"]or{}for C,D in pairs(B)do a:_addValue(D[1],D[2],f)end end
elseif ArmConst.isPet(h)then local E=g.mainData.userdata.currentConfig["pet_ironGold_number"]if c==E[1]then d=0 end local F=c
*(E[2])+d local G=b.route or 0 for H=1,F do local I=H local J=g.databaseManager.petIronGoldUpReader:getRowById(I)local K=J[
"ironGold_atts"]or{}for L,M in pairs(K)do a:_addValue(M[1],M[2],f)end local N=J["ironGold_all_atts"]or{}for O,P in pairs(N)do
a:_addValue(P[1],P[2],f)end end elseif ArmConst.isArm(h)then local Q=g.mainData.userdata.currentConfig["arm_ironGold_number"]
if c==Q[1]then d=0 end local R=c*(Q[2])+d for S=1,R do local T=S local U=g.databaseManager.armIronGoldUpReader:getRowById(T)
local V=U["ironGold_atts"]or{}for W,X in pairs(V)do a:_addValue(X[1],X[2],f)end local Y=U["ironGold_all_atts"]or{}for Z,aa in
pairs(Y)do a:_addValue(aa[1],aa[2],f)end end elseif ArmConst.isGodArm(h)then local ab=g.mainData.userdata.currentConfig[
"godarm_ironGold_number"]if c==ab[1]then d=0 end local ac=c*(ab[2])+d for ad=1,ac do local ae=ad local af=g.databaseManager.
godArmIronGoldUpReader:getRowById(ae)local ag=af["ironGold_atts"]or{}for ah,ai in pairs(ag)do a:_addValue(ai[1],ai[2],f)end
local aj=af["ironGold_all_atts"]or{}for ak,al in pairs(aj)do a:_addValue(al[1],al[2],f)end end end local am={}for an,ao in
pairs(f)do f[an]=math.floor(ao)local ap={}ap[1]=an ap[2]=math.floor(ao)table.insert(am,ap)end local aq=function(a,b)return a[
1]<=b[1]end table.sort(am,aq)return am,f end _B(_M,"_addValue",2891)end)_R(
"game/modules/armIronGold/AwakeIronGoldGiftDetailPanel",function(...)module(...,_SU"BasePanel",_PS)ArmIronGoldProxy=_RM
"armIronGold.ArmIronGoldProxy"FormationTipUtil=_RM"heroFormation.FormationTipUtil"_B(_M,"dispose",224)function ctor(a,b,c)
super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.arm=c[1]a.gift=c[2]a.ispreview=c[3]a.cb=c[4]a.proxy=ArmIronGoldProxy:ins()a:initLayout()a:setOutSideClose(
true)end function initLayout(a)a.panel=g.baseJsonUI:new("UI_jewel_ironGold_gift_skill")a:addWidget(a.panel)a.labelName=a.
panel:getUIByName("Label_skillname")a.labelTips=a.panel:getUIByName("Label_tips")a.labelLevel=a.panel:getUIByName(
"Label_skill")a.listView=a.panel:getUIByName("ListView_des")a.imageIcon=a.panel:getUIByName("Image_skillicon")a.labelCost=a.
panel:getUIByName("Label_cost")a.labelLimit=a.panel:getUIByName("Label_active_limit")a.labelLimitNum=a.panel:getUIByName(
"Label_limitnum")g.util.addLabelStroke(a.labelName,ccc3(0x9e,0x29,0x1b))g.util.addLabelStroke(a.labelTips,ccc3(0x9e,0x29,0x1b
))g.util.addLabelStroke(a.labelLevel,ccc3(0x9e,0x29,0x1b))g.util.addLabelStroke(a.labelCost,ccc3(0x9e,0x29,0x1b))g.util.
addLabelStroke(a.labelLimit,ccc3(0x9e,0x29,0x1b))a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:
createTabSound())a:updateUI(true)end _B(_M,"createEventTable",7104,"createTabSound",1979)function updateUI(a,b)local c=g.
databaseManager.awakeIronGoldGiftReader:getRowById(a.gift)a.imageIcon:loadTexture(string.format("%sjewelIronGold/%s.png",g.
resPathConst.Icon,c.icon))local d=a.arm.ironGoldGifts[a.gift]or 0 a.labelLevel:setText(d.."/"..c.level)a.labelName:setText(c.
name)local e,f=a.proxy:isAwakeCanAddGift(a.arm,a.gift)a.labelTips:setText(f~=lang("translate_3126")and f or"")a.labelCost:
setText((e or f==lang("translate_3126"))and lang("translate_3127")..c.cost[d+1]or"")a:updateGift(b)a:updateLimit()end
function updateGift(a,b)local c=g.databaseManager.awakeIronGoldGiftReader:getRowById(a.gift)local d=a.arm.ironGoldGifts[a.
gift]or 0 if not a.giftItem then a.giftItem={}for e,f in ipairs(c.giftid)do local h=g.baseJsonUI:new(
"UI_jewel_ironGold_gift_skill_cell")table.insert(a.giftItem,h)a.listView:pushBackCustomItem(h)end end local i=#c.giftid for j
,k in ipairs(c.giftid)do local l=a.giftItem[j]:getUIByName("Label_des")local m=g.databaseManager.herogiftReader:getRowById(k)
l:setText(m.des..(i>1 and lang("translate_3128")..lang("number_"..j)..")"or""))if j==d then l:setColor(ccc3(0x42,0xcd,0x46))
else l:setColor(ccc3(0x64,0x3d,0x27))end end local n=0 if d==2 then n=55 elseif d>2 then n=100 end if b then g.uiEffectUtil:
delayDoCallback(a.listView,0,function()a.listView:jumpToPercentVertical(n)end)else a.listView:jumpToPercentVertical(n)end end
function updateLimit(a)local b=g.databaseManager.awakeIronGoldGiftReader:getRowById(a.gift)local c=b.max_time if not c then a
.labelLimit:setVisible(false)a.labelLimitNum:setVisible(false)return end local d=a.proxy:getFormationAwakeIronGoldGiftNum(a.
gift)a.labelLimitNum:setText(d.."/"..c)if d>c then a.labelLimitNum:setColor(ccc3(0xdc,0x37,0x37))else a.labelLimitNum:
setColor(ccc3(0x2f,0xf1,0x35))end end function updateLimit1(a)local b=g.databaseManager.awakeIronGoldGiftReader:getRowById(a.
gift)local c=b.general_max_limit if not c then a.labelLimit1:setVisible(false)a.labelLimit1Num:setVisible(false)return end
local d=a.proxy:getPositionColorGoldGiftNum(a.arm,a.gift)a.labelLimit1Num:setText(d.."/"..c)if d>c then a.labelLimit1Num:
setColor(ccc3(0xdc,0x37,0x37))else a.labelLimit1Num:setColor(ccc3(0x2f,0xf1,0x35))end end function getName(a)return g.
panelNameConst.awakeIronGoldGiftDetailPanel end end)_R("game/modules/armIronGold/AwakeIronGoldGiftPanel",function(...)module(
...,_SU"BasePanel",_PS)ArmIronGoldProxy=_RM"armIronGold.ArmIronGoldProxy"FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"dispose",224)function ctor(a,b,c)super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.arm=c[1]a.preview=c[2]a.proxy=ArmIronGoldProxy:ins()a.indexTab=(a.
arm.dbItem.ironGoldgift or a.arm.dbItem.gildgift)[a.preview or a.arm.ironGoldRoute]a:initLayout()end function initLayout(a)a.
panel=g.baseJsonUI:new("UI_jewel_ironGold_gift")a:addWidget(a.panel)a.listView=a.panel:getUIByName("ListView_85")a.labelPoint
=a.panel:getUIByName("Label_giftpoint")a.panel:getUIByName("Panel_top"):setTouchEnabled(false)a.panelGift=g.baseJsonUI:new(
"UI_jewel_ironGold_gift_cell")a.listView:pushBackCustomItem(a.panelGift)g.util.addLabelStroke(a.labelPoint,ccc3(0x9e,0x29,
0x1b))for b=1,17 do a["skillIcon"..b]=a.panelGift:getUIByName("Image_skill"..b.."icon")a["skillIcon"..b]:setTouchEnabled(true
)a["lbSkillLv"..b]=a.panelGift:getUIByName("Label_skill"..b)g.util.addLabelStroke(a["lbSkillLv"..b])end a.panel:addEvent(a:
createEventTable1())a.panel:addTouchBeginSoundMap(a:createTabSound1())a.panelGift:addEvent(a:createEventTable2())a.panelGift:
addTouchBeginSoundMap(a:createTabSound2())a:updateUI()end function createEventTable1(a)local b={}b["Button_back"]=function()a
:close()end b["Button_reset"]=function()a:resetGift()end b["Button_more"]=function()g.moduleManager.open(g.panelNameConst.
introductionPanel,174)end return b end _B(_M,"createTabSound1",4368,"createEventTable2",4112,"createTabSound2",3611)function
resetGift(a)if a.preview then return end if not a.arm:isAddIronGoldGift()then g.alertSuspend:showAlert(lang("translate_3163")
)return end g.moduleManager.open(g.panelNameConst.armIronGoldChangeRoutePanel,{a.arm,nil,function()a.proxy:awakeResetGift(a.
arm,function()AudioEngine.playEffectByID(428)g.alertSuspend:showAlert(lang("dota_reset_ok"))FormationTipUtil:showFcTip()a:
close()end)end})end function onIcon(a,b)g.moduleManager.open(g.panelNameConst.awakeIronGoldGiftDetailPanel,{a.arm,a.indexTab[
b],a.preview,function()a:updateUI()end})end function updateUI(a)a.labelPoint:setText(lang("translate_3129")..(a.arm.
_ironGoldGiftPoint-a.arm._ironGoldGiftPointUsed))for b=1,17 do local c=g.databaseManager.awakeIronGoldGiftReader:getRowById(a
.indexTab[b])a["skillIcon"..b]:loadTexture(string.format("%sjewelIronGold/%s.png",g.resPathConst.Icon,c.icon))local d=a.arm.
ironGoldGifts[a.indexTab[b]]or 0 a["lbSkillLv"..b]:setText(d.."/"..c.level)g.util:shader(a["skillIcon"..b],(d>0 or a.proxy:
isAwakeCanAddGift(a.arm,a.indexTab[b]))and 0 or 1,true)end end function getName(a)return g.panelNameConst.
awakeIronGoldGiftPanel end end)_R("game/modules/armIronGold/AwakeIronGoldPanel",function(...)module(...,_SU"BasePanel",_PS)
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"ArmIronGoldUtil=_RM
"armIronGold.ArmIronGoldUtil"HeroProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"ArmIronGoldProxy=_RM
"armIronGold.ArmIronGoldProxy"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"FormationTipUtil=_RM
"heroFormation.FormationTipUtil"UIEffectUtil=_RU"UIEffectUtil"OFFSET={ccp(355,262),ccp(145,82),ccp(-130,84),}function
getJsonName(a)return"UI_jewel_ironGold_main"end function dispose(a)a:removeNote()a:removeRes()if a._effect_util then a.
_effect_util:dispose()a._effect_util=nil end if a._spine_bg then a._spine_bg:dispose()end a._spine_bg=nil a.select_level=nil
a.is_level_up=nil a:removeLihuiSprite()if a.callback then a.callback()end super.dispose(a)end function regNote(a
)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)regNotification(g.noteConst.GILD_GOLD_GIFT_CHANGE,a.updateValue,
a)end function removeNote(a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.
GILD_GOLD_GIFT_CHANGE,a)end function loadRes(a)g.assetManager:loadRes("common/zijin_mowangTX1")g.assetManager:loadRes(
"common/anjinTX_dianliang2")g.assetManager:loadRes("common/anjinTX_dianliang1")g.assetManager:loadRes(
"common/liujinUI_bg_effect")g.assetManager:loadRes("common/jewel_ironGold_TX_bg")g.assetManager:loadRes(
"common/jewel_ironGold_TX_dianliang")g.assetManager:loadRes("common/jewel_ironGold_TX_fully")end function removeRes(a)g.
assetManager:removeRes("common/zijin_mowangTX1")g.assetManager:removeRes("common/anjinTX_dianliang2")g.assetManager:
removeRes("common/anjinTX_dianliang1")g.assetManager:removeRes("common/liujinUI_bg_effect")g.assetManager:removeRes(
"common/jewel_ironGold_TX_bg")g.assetManager:removeRes("common/jewel_ironGold_TX_dianliang")g.assetManager:removeRes(
"common/jewel_ironGold_TX_fully")end _B(_M,"removeLihuiSprite",4491)function ctor(a,b,c)super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._proxy=
ArmIronGoldProxy:ins()a:regNote()a:loadRes()a.arm=c[1]a.callback=c[2]or a.callback a:initLayout()a._effect_util=
ArmSucessEffectUtil:new()a._effect_util:regPanel(a._panel)a:hideUI()a:panelReady()end function initLayout(a)a._panel=g.
baseJsonUI:new(a:getJsonName())a:addWidget(a._panel)a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:
createTabSound())a._panel_hero=a._panel:getUIByName("Panel_spine")a._lb_heroname=a._panel:getUIByName("Label_heroname")a.
_btn_complete=a._panel:getUIByName("Button_level")a._btn_complete:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a._btn_type=a
._panel:getUIByName("Button_yulan")a._btn_type:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.label_num1=a._panel:
getUIByName("Label_num1")a.label_num2=a._panel:getUIByName("Label_num2")a.panel_item1=a._panel:getUIByName("Panel_item1")a.
panel_item2=a._panel:getUIByName("Panel_item2")a.image_itemBg=a._panel:getUIByName("Image_item_bg")a.label_level_before=a.
_panel:getUIByName("Label_level_before")a.label_level_after=a._panel:getUIByName("Label_level_after")a.label_gold_condition=a
._panel:getUIByName("Label_tipe")a.panel_attr_after=a._panel:getUIByName("Panel_attr_after")a.panel_attr_before=a._panel:
getUIByName("Panel_attr_befor")a.label_attr_all=a._panel:getUIByName("Label_attrs_all")a.img_bottleEnd=a._panel:getUIByName(
"Image_bottleend")a.label_bottle=a._panel:getUIByName("Label_exp")a.label_bottle:setVisible(false)a.label_num3=a._panel:
getUIByName("Label_num3")a.panel_item4=a._panel:getUIByName("Panel_item4")a.panel_item4:setVisible(true)a._lb_copper=a._panel
:getUIByName("Label_num4")a._img_copper=a._panel:getUIByName("Image_coin")a.panel_bottle=a._panel:getUIByName("Button_level")
a.button_back=a._panel:getUIByName("Button_back")a._lb_class=a._panel:getUIByName("Label_pinji")a._label_pinji_title=a._panel
:getUIByName("Label_pinji_title")a._lb_gift=a._panel:getUIByName("Label_attr_name_gift")a._lb_giftNum=a._panel:getUIByName(
"Label_attr_gift")a.panelThree=a._panel:getUIByName("Panel_three")a.giftRedPoint=a._panel:getUIByName("Image_redpoint")a.
panelBgEffect=a._panel:getUIByName("Panel_efect_bg")g.util.addLabelStroke(a._lb_heroname,ccc3(0x83,0x1c,0x78),2)g.util.
addLabelStroke(a._label_pinji_title,ccc3(0x64,0x12,0x5b),2)g.util.addLabelStroke(a._lb_class)g.util.addLabelStroke(a.
_lb_class,ccc3(0x4f,0x2c,0x23),2)for b=1,5 do a["label_attr_name"..b]=a._panel:getUIByName("Label_attr_name"..b)a[
"label_attr_before"..b]=a._panel:getUIByName("Label_attr_before"..b)a["label_attr_after"..b]=a._panel:getUIByName(
"Label_attr_after"..b)end for c=1,3 do a["panel_rank"..c]=a._panel:getUIByName("Panel_effect"..c)a["panel_"..c]=a._panel:
getUIByName("Panel_"..c)a["image_rankBg2"..c]=a._panel:getUIByName("Image_heartbg2_stone"..c)a["image_rankBg3"..c]=a._panel:
getUIByName("Image_heartbg3_stone"..c)a["image_rankIcon3"..c]=a._panel:getUIByName("Image_"..c.."g")a["effect"..c]=
UIEffectUtil:playArmature("jewel_ironGold_TX_dianliang","jewel_ironGold_TX_dianliang_"..c,OFFSET[c],1,a["panel_"..c],0,nil,
nil,1)a["effect"..c]:setOpacity(0)end for d=1,a.arm["ironGold_rank"]do local e=a["panel_rank"..d]UIEffectUtil:playArmature(
"jewel_ironGold_TX_fully",nil,ccp(70,70),1,e,0,nil,nil,1)a["effect"..d]:setOpacity(255)end UIEffectUtil:playArmature(
"jewel_ironGold_TX_bg",nil,ccp(0,0),1,a.panelBgEffect)end function hideUI(a)a.select_level=a.arm["ironGold_level"]+1 a:
initSlot()a:updateMaterials()a:updateValue()end _B(_M,"reOpen",827,"showFinished",1030,"initSlot",4161)function addArmBg(a)a.
armBg=BaseItemBigIcon:new()a.armBg:setItemInfo(a.arm)a._panel_hero:addChild(a.armBg,1)if a.armBg.effectTreasureSpriteDown then a.armBg.effectTreasureSpriteDown:
setVisible(false)end if a.armBg.effectTreasureSpriteUp then a.armBg.effectTreasureSpriteUp:setVisible(false)end a.armBg:playFloat()end function updateLihuiSprite(a,b)if b
then sendNotification(g.noteConst.ARM_TO_GOLD_OK,a.arm)end if(b or a.arm:isIronGoldMax())then if a.armBg then a.armBg:
dispose()a.armBg:removeFromParentAndCleanup(true)a.armBg=nil end a.armBg=nil a:addArmBg()end end function updateMaterials(a)
if(a.arm:isIronGoldMax())then a.panel_item1:setVisible(false)a.label_num1:setVisible(false)a.panel_item2:setVisible(false)a.
label_num2:setVisible(false)a._lb_copper:setVisible(false)a._img_copper:setVisible(false)return end local b=g.mainData.
userdata.currentConfig["jewel_ironGold_number"]local c=a.arm.ironGold_rank*b[2]+a.select_level a.is_less=false if c then
local d=a.arm.dbItem local e=d["ironGold_cost_item"]local f=e[1][1]local h=d.ironGold_cost_num[c][1]if f and h>0 then local i
=ccc3(0x79,0x57,0x04)local j,k=f,h a["slot_item1"]:addContent(j)local l=g.mainData.bagData:getNumByTempId(j)if(l<k)then i=
ccc3(0xdc,0x37,0x37)a.is_less=true end a.label_num1:setText(string.format("%s/%s",l,k))a["panel_item1"]:setVisible(true)a.
label_num1:setVisible(true)a.label_num1:setColor(i)else a.panel_item1:setVisible(false)a.label_num1:setVisible(false)end
local m=e[1][2]local n=d.ironGold_cost_num[c][2]if m and n>0 then local o=ccc3(0x79,0x57,0x04)local p,q=m,n a["slot_item2"]:
addContent(p)local r=g.mainData.bagData:getNumByTempId(p)if(r<q)then o=ccc3(0xdc,0x37,0x37)a.is_less=true end a.label_num2:
setText(string.format("%s/%s",r,q))a["panel_item2"]:setVisible(true)a.label_num2:setVisible(true)a.label_num2:setColor(o)else
a.panel_item2:setVisible(false)a.label_num2:setVisible(false)end local s=d["ironGold_cost_coin"]if s and s>0 then a.
_img_copper:setVisible(true)a._lb_copper:setVisible(true)a._lb_copper:setText(s)else a._img_copper:setVisible(false)a.
_lb_copper:setVisible(false)end else a.panel_item1:setVisible(false)a.label_num1:setVisible(false)a.panel_item2:setVisible(
false)a.label_num2:setVisible(false)a._img_copper:setVisible(false)a._lb_copper:setVisible(false)end if a.select_level==a.arm
.ironGold_level+1 then end a:setCanIronGoldUp(true)end function setCanIronGoldUp(a,b)if b then local c=g.mainData.userdata.
currentConfig["jewel_ironGold_number"]local d=true a.panel_item1:setVisible(d)a.image_itemBg:setVisible(d)a.label_num3:
setVisible(not d)else a._btn_complete:setVisible(false)a.panel_item1:setVisible(false)a.panel_item2:setVisible(false)a.
image_itemBg:setVisible(false)a.panel_bottle:setVisible(false)a.label_num3:setVisible(false)end end function updateValue(a)a.
_lb_heroname:setText(a.arm.dbItem.name)a._lb_class:setText(string.format("%s",a.arm.dbItem.item_class))local b=ccc3(g.
qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))a._lb_heroname:setColor(b)if a.arm.quality==13 then g.util.
addLabelStroke(a._lb_heroname,ccc3(0x88,0x34,0x32),2)else g.util.addLabelStroke(a._lb_heroname,ccc3(0x83,0x1c,0x78),2)end
local c,d=a.arm:getIronGoldRankAndLevel()local e,f=a.arm:getNextIronGoldRankAndLevel()a.is_level_up=f>d if a.arm:
isIronGoldMax()then a.label_level_before:setText(lang("translate_4519"))else a.label_level_before:setText(string.format(lang(
"translate_4547"),c,d))end for h=1,3 do if c<h-1 then a["image_rankBg3"..h]:setOpacity(255)elseif c==h-1 then a[
"image_rankBg3"..h]:setOpacity(255*(1-d/8))else a["image_rankBg3"..h]:setOpacity(0)end end a:updateAttrValue()a:updateDes()a.
giftRedPoint:setVisible(a._proxy:isGiftRedPoint(a.arm))end function updateAttrValue(a)if a.arm:isIronGoldMax()then a:
updateAttrLayer()a.label_attr_all:setText("")a._lb_gift:setText("")a._lb_giftNum:setText("")else local b,c=a.arm:
getNextIronGoldRankAndLevel()if b>=g.mainData.userdata.currentConfig["jewel_ironGold_number"][1]then a.label_level_after:
setText(lang("translate_4519"))elseif a.select_level==8 then a.label_level_after:setText(string.format(lang("translate_4547")
,a.arm["ironGold_rank"]+1,0))else a.label_level_after:setText(string.format(lang("translate_4547"),b,a.select_level))end
local d=g.mainData.userdata.currentConfig["jewel_ironGold_number"]local e=a.arm.ironGold_rank*d[2]+a.select_level local f=g.
databaseManager.awakeIronGoldUpReader:getRowById(e)a._lb_giftNum:setText(f["ironGold_gift_point"]and("+"..f[
"ironGold_gift_point"])or"")a._lb_gift:setVisible(f["ironGold_gift_point"]and true)local h=f["ironGold_all_atts"]or{}if#h>0
then a.panel_attr_before:setVisible(false)a.panel_attr_after:setVisible(false)local i=lang("translate_1773")local j=#h for k,
l in pairs(h)do local m=g.databaseManager.affixReader:getName(l[1])i=i..m..": "..l[2]if k<j then i=i.."\n"end end a.
label_attr_all:setText(i)local n,o=a.arm:getIronGoldRankAndLevel()local p,q=ArmIronGoldUtil:getAttr(a.arm,n,o)a.
attrMap_before=q local r,s=a.arm:getNextIronGoldRankAndLevel()local t=ArmIronGoldUtil:getAttr(a.arm,r,s)a.attrMap_after=t
else a:updateAttrLayer()end end end function updateAttrLayer(a)a.panel_attr_before:setVisible(true)a.label_attr_all:setText(
"")local b,c=a.arm:getIronGoldRankAndLevel()local d,e=ArmIronGoldUtil:getAttr(a.arm,b,c)a.attrMap_before=e if(a.arm:
isIronGoldMax())then a.label_level_after:setText(" ")a.panel_attr_after:setVisible(false)a._panel:getUIByName(
"Image_jiantou1"):setVisible(false)for f=1,5 do local h=d[f]if h then local i=h[1]local j=h[2]local k local l if i~=9999999
then k=g.databaseManager.affixReader:getName(i)l=g.databaseManager.affixReader:getShowValue(i,j)else k=lang("translate_4548")
l=j end a["label_attr_name"..f]:setText(k)a["label_attr_before"..f]:setText(l)else a["label_attr_name"..f]:setText("")a[
"label_attr_before"..f]:setText("")end end return end a.panel_attr_after:setVisible(true)local m=ArmIronGoldUtil:getAttr(a.
arm,b,a.select_level)a.attrMap_after=m for n=1,5 do local o=m[n]local p=a._panel:getUIByName("Image_jiantou2_"..n)if o then
local q=o[1]local r=o[2]local s if q==9999999 then a["label_attr_after"..n]:setText(r)a["label_attr_name"..n]:setText(lang(
"translate_4548"))local t=e[q]if t then a["label_attr_before"..n]:setText(t)else a["label_attr_before"..n]:setText("0")end
else s=g.databaseManager.affixReader:getShowValue(q,r)a["label_attr_after"..n]:setText(s)local u=g.databaseManager.
affixReader:getName(q)a["label_attr_name"..n]:setText(u)local v=e[q]if v then local w=g.databaseManager.affixReader:
getShowValue(q,v)a["label_attr_before"..n]:setText(w)else a["label_attr_before"..n]:setText("0")end end p:setVisible(true)
else a["label_attr_name"..n]:setText("")a["label_attr_before"..n]:setText("")a["label_attr_after"..n]:setText("")p:
setVisible(false)end end end function updateDes(a)if(a.arm:isIronGoldMax())then a.label_gold_condition:setText(lang(
"translate_4549"))a:setCanIronGoldUp(false)else if a.arm:isGildGoldMax()then if a.select_level>a.arm["ironGold_level"]+1 then
a:setCanIronGoldUp(false)else a.label_gold_condition:setText("")a:setCanIronGoldUp(true)end else a.label_gold_condition:
setText(lang("translate_4550"))a:setCanIronGoldUp(false)end end end _B(_M,"onBagChange",1289,"setCanOperate",3741)function
playUpLevelEffect(a,b)local c=a.arm.ironGold_level local d=nil local e=nil local f="anjinTX_dianliang1"local g=10 if c==0
then d=a["panel_rank"..a.arm["ironGold_rank"]]e=ccp(70,70)else d=a["panel_rank"..a.arm["ironGold_rank"]+1]e=ccp(70,70)end
AudioEngine.playEffectByID(540)local h=UIEffectUtil:playArmatureOnce(f,nil,e,1,d,1,nil,nil,1.8)local i=function()
FormationTipUtil:showFcTip()a:setCanOperate(true)if b then b()end end UIEffectUtil:delayDoCallback(d,g,i)end function
playUpRankEffect(a,b)local c=a["panel_rank"..a.arm["ironGold_rank"]]local d="anjinTX_dianliang1"local e=10 AudioEngine.
playEffectByID(541)UIEffectUtil:playArmatureOnce(d,nil,ccp(70,70),1,c,0,function()local d=a["panel_rank"..a.arm[
"ironGold_rank"]]AudioEngine.playEffectByID(542)UIEffectUtil:playFadeIn(a["effect"..a.arm["ironGold_rank"]],0,10)UIEffectUtil
:playArmatureOnce("anjinTX_dianliang2",nil,ccp(70,70),1,d,0,function()if b then b()end end)UIEffectUtil:delayDoCallback(c,45,
function()UIEffectUtil:playArmature("jewel_ironGold_TX_fully",nil,ccp(70,70),1,d,0,nil,nil,1)end)end,nil,1.2)UIEffectUtil:
delayDoCallback(c,e,function()end)end function showUpIronGoldOkPanel(a)local b={}b["arm"]=a.arm b["attr_before"]=a.
attrMap_before_temp b["attr_after"]=a.attrMap_after_temp b["id_before"]=a.arm["dbItem"]["before_ironGold"]or a.arm["dbItem"][
"id"]g.moduleManager.open(g.panelNameConst.armIronGoldOkPanel,b)a:setCanOperate(true)end function onButtonYulan(a)g.
moduleManager.open(g.panelNameConst.armIronGoldNewArmPanel,a.arm)end function onButtonIronGold(a)a.attrMap_before_temp=a.
attrMap_before a.attrMap_after_temp=a.attrMap_after local b=function(b)a:updateValue()a:updateLihuiSprite(b)a:
updateMaterials()a:setCanOperate(a.isCanOperate)end local c=nil if a.is_level_up then c=function()a.select_level=a.arm[
"ironGold_level"]+1 a:playUpLevelEffect(b)end else c=function()a.select_level=a.arm["ironGold_level"]+1 a:playUpRankEffect(
function()a:showUpIronGoldOkPanel()b(true)end)end end if a._proxy:sendAwakeToIronGold(a.arm,c)then a:setCanOperate(false)else
a:setCanOperate(true)end end function onPanelItem1(a)local b=g.mainData.userdata.currentConfig["jewel_ironGold_number"]local
c=a.arm.ironGold_rank*b[2]+a.select_level local d=c local e=a.arm.dbItem local f=e["ironGold_cost_item"]or{}if f[1]and f[1][1
]then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=f[1][1]})end end function onPanelItem2(a)local b=
g.mainData.userdata.currentConfig["jewel_ironGold_number"]local c=a.arm.ironGold_rank*b[2]+a.select_level local d=c local e=a
.arm.dbItem local f=e["ironGold_cost_item"]or{}if f[1]and f[1][2]then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{
type="item",data=f[1][2]})end end function onPanelAttr(a,b)local c=g.mainData.userdata.currentConfig["jewel_ironGold_number"]
local d=nil if b==c[1]then d=a.arm.dbItem.ironGold_union1 end g.moduleManager.open(g.panelNameConst.armIronGoldAttrPanel,{
rank=b,arm=a.arm,trayGold_gift=gift,ironGold_union=d})end function createTabSound(a)local b={}b["Button_back"]=g.soundConst.
SOUND_UI_NORMAL_BACK b["Button_gift"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Panel_item1"]=g.soundConst.SOUND_CHAT_SEND_BTN b[
"Panel_item2"]=g.soundConst.SOUND_CHAT_SEND_BTN b["Panel_effect1"]=g.soundConst.SOUND_CHAT_SEND_BTN b["Panel_effect2"]=g.
soundConst.SOUND_CHAT_SEND_BTN b["Panel_effect3"]=g.soundConst.SOUND_CHAT_SEND_BTN b["Button_yulan"]=g.soundConst.
SOUND_UI_NORMAL_CLICK return b end function createEventTable(a)local b={}b["Button_back"]=function()a:close()end b[
"Button_level"]=function()a:onButtonIronGold()end b["Button_gift"]=function()g.moduleManager.open(g.panelNameConst.
awakeIronGoldGiftPanel,{a.arm})end b["Button_yulan"]=function()a:onButtonYulan()end b["Panel_item1"]=function()a:
onPanelItem1()end b["Panel_item2"]=function()a:onPanelItem2()end b["Panel_effect1"]=function()a:onPanelAttr(1)end b[
"Panel_effect2"]=function()a:onPanelAttr(2)end b["Panel_effect3"]=function()a:onPanelAttr(3)end return b end function
getName(a)return g.panelNameConst.awakeIronGoldPanel end end)_R("game/modules/armIronGold/component/ArmIronGoldAttrItemAttr",
function(...)module(...,_SU"BaseUI",_PS)ArmIronGoldUtil=_RM"armIronGold.ArmIronGoldUtil"_B(_M,"ctor",152)function initLayout(
a)a.panel=g.baseJsonUI:new("UI_jewel_ironGold_attr")a.panel:getUIByName("Image_title1"):setVisible(false)a.panel:getUIByName(
"Image_deco3"):setVisible(false)a.panel:getUIByName("Image_deco4"):setVisible(false)a:addChild(a.panel)a:setSize(a.panel:
getSize())end function setData(a,b)local c=a.panel:getSize()a.data=b a.panel:getUIByName("Label_layer_before"):setText(string
.format(lang("translate_1776"),b["rank"]-1))a.panel:getUIByName("Label_layer_after"):setText(string.format(lang(
"translate_1776"),b["rank"]))local d,e=ArmIronGoldUtil:getAttr(b.arm,b["rank"]-1,0)local f=ArmIronGoldUtil:getAttr(b.arm,b[
"rank"],0)for h=1,5 do local i=f[h]local j=a.panel:getUIByName("Image_jiantou"..h+2)local k=a.panel:getUIByName(
"Label_attr_name"..h)local l=a.panel:getUIByName("Label_attr_before"..h)local m=a.panel:getUIByName("Label_attr_after"..h)if
i then local n=i[1]local o=i[2]local p if n==9999999 then p=lang("translate_3134")a.panel:getUIByName("Image_title1"):
setVisible(true)a.panel:getUIByName("Image_deco3"):setVisible(true)a.panel:getUIByName("Image_deco4"):setVisible(true)else p=
g.databaseManager.affixReader:getName(n)end k:setText(p)l:setText(e[n]or 0)m:setText(o)j:setVisible(true)else k:setText("")l:
setText("")m:setText("")j:setVisible(false)end end end _B(_M,"createInstance",239)end)_R(
"game/modules/armIronGold/component/ArmIronGoldAttrItemCost",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152,
"initLayout",6961,"setData",8145,"createInstance",239)end)_A("game/modules/armIronGold/component/ArmIronGoldSuitTipsAttrItem"
,"game/modules/armGildGold/component/ArmGildGoldSuitTipsAttrItem")_A(
"game/modules/armIronGold/component/ArmIronGoldSuitTipsSkillItem",
"game/modules/armGildGold/component/ArmGildGoldSuitTipsSkillItem")_R(
"game/modules/armIronGold/component/AwakeIronGoldAttrItemCost",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152)
function initLayout(a)a.panel=g.baseJsonUI:new("UI_jewel_ironGold_attr2")a:addChild(a.panel)a:setSize(a.panel:getSize())for b
=1,8 do a["_lblLevel"..b]=a.panel:getUIByName("Label_attr_name"..b)end for c=1,10 do a["_lblItemName"..c]=a.panel:
getUIByName("Label_attr_before"..c)a["_lblNum"..c]=a.panel:getUIByName("Label_attr_after"..c)end end _B(_M,"setData",8145,
"createInstance",239)end)
