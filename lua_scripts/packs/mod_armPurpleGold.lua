local _P=require("packs.init")local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P
.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru _R(
"game/modules/armPurpleGold/ArmPurpleGoldAttrPanel",function(...)module(...,_SU"BasePanel",_PS)ArmPurpleGoldAttrItemGift=_RM
"armPurpleGold.component.ArmPurpleGoldAttrItemGift"ArmPurpleGoldAttrItemAttr=_RM
"armPurpleGold.component.ArmPurpleGoldAttrItemAttr"GodArmPurpleGoldAttrItemAttr=_RM
"godArm.component.attr.GodArmPurpleGoldAttrItemAttr"ArmPurpleGoldAttrItemCost=_RM
"armPurpleGold.component.ArmPurpleGoldAttrItemCost"JewelPurpleGoldAttrItemCost=_RM
"armPurpleGold.component.JewelPurpleGoldAttrItemCost"TreasurePurpleGoldAttrItemCost=_RM
"armPurpleGold.component.TreasurePurpleGoldAttrItemCost"PetPurpleGoldAttrItemCost=_RM
"armPurpleGold.component.PetPurpleGoldAttrItemCost"GodArmPurpleGoldAttrItemCost=_RM
"godArm.component.attr.GodArmPurpleGoldAttrItemCost"ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"ArmConst=_RC
"ArmConst"TabButtonList=_RU"TabButtonList"_B(_M,"ctor",4225,"initLayout",7978)function _onAttr(a)a.listView:removeAllItems()
local b if ArmConst.isGodArm(a.args.arm.type)then b=GodArmPurpleGoldAttrItemAttr:new()else b=ArmPurpleGoldAttrItemAttr:new()
end b:setData(a.args)a.listView:pushBackCustomItem(b)if a.args["purpleGold_gift"]and a.args["purpleGold_gift"][2]then local c
=ArmPurpleGoldAttrItemGift:new()c:setData({a.args["purpleGold_gift"]})a.listView:pushBackCustomItem(c)end if a.args[
"purpleGold_union"]then local d=ArmJiBanPanel:new()d:setData(a.args["purpleGold_union"],a.title)a.listView:
pushBackCustomItem(d)end end function _onCost(a)a.listView:removeAllItems()local b=a.args.arm if ArmConst.isArm(b.type)then
local c=ArmPurpleGoldAttrItemCost:new()c:setData(a.args)a.listView:pushBackCustomItem(c)elseif ArmConst.isAwake(b.type)then
local d=JewelPurpleGoldAttrItemCost:new()d:setData(a.args)a.listView:pushBackCustomItem(d)elseif ArmConst.isTreasure(b.type)
then local e=TreasurePurpleGoldAttrItemCost:new()e:setData(a.args)a.listView:pushBackCustomItem(e)elseif ArmConst.isGodArm(b.
type)then local f=GodArmPurpleGoldAttrItemCost:new()f:setData(a.args)a.listView:pushBackCustomItem(f)elseif ArmConst.isPet(b.
type)then local g=PetPurpleGoldAttrItemCost:new()g:setData(a.args)a.listView:pushBackCustomItem(g)end end _B(_M,
"_initButtons",7508)function getName(a)return g.panelNameConst.armPurpleGoldAttrPanel end end)_R(
"game/modules/armPurpleGold/ArmPurpleGoldConst",function(...)module(...,const)NAME_ROUTE_1=lang("translate_2824")NAME_ROUTE_2
=lang("translate_2825")NAME_ROUTE_3=lang("translate_2826")NAME_ROUTE_PET_1=lang("translate_3150")NAME_ROUTE_PET_2=lang(
"translate_3151")NAME_ROUTE_PET_3=lang("translate_3152")IMG_ROUTE_1="purpleGold_jewelgong"IMG_ROUTE_2="purpleGold_jewelfang"
IMG_ROUTE_3="purpleGold_jeweltong"IMG_PET_ROUTE_1="purpleGold_petgong"IMG_PET_ROUTE_2="purpleGold_petfang"IMG_PET_ROUTE_3=
"purpleGold_pettong"ICON_ROUTE_1="purpleGold_jewelgong_icon"ICON_ROUTE_2="purpleGold_jewelfang_icon"ICON_ROUTE_3=
"purpleGold_jeweltong_icon"NAME_MA_ROUTE_1=lang("translate_2915")NAME_MA_ROUTE_2=lang("translate_2916")NAME_MA_ROUTE_3=lang(
"translate_2917")NAME_YIN_ROUTE_1=lang("translate_2918")NAME_YIN_ROUTE_2=lang("ui_2914")NAME_YIN_ROUTE_3=lang(
"translate_2919")IMG_MA_ROUTE_1="purpleGold_horsegift_gongword"IMG_MA_ROUTE_2="purpleGold_horsegift_fangword"IMG_MA_ROUTE_3=
"purpleGold_horsegift_fuword"IMG_YIN_ROUTE_1="purpleGold_yingift_gongword"IMG_YIN_ROUTE_2="purpleGold_yingift_fangword"
IMG_YIN_ROUTE_3="purpleGold_yingift_fuword"ICON_MA_ROUTE_1="purpleGold_jewelgong_icon"ICON_MA_ROUTE_2=
"purpleGold_jewelfang_icon"ICON_MA_ROUTE_3="purpleGold_jeweltong_icon"ICON_YIN_ROUTE_1="purpleGold_jewelgong_icon"
ICON_YIN_ROUTE_2="purpleGold_jewelfang_icon"ICON_YIN_ROUTE_3="purpleGold_jeweltong_icon"IMG_BROCHURE_ROUTE_1=
"purpleGold_brochuregong"IMG_BROCHURE_ROUTE_2="purpleGold_brochurefang"IMG_BROCHURE_ROUTE_3="purpleGold_brochuretong"
NAME_BROCHURE_ROUTE_1=lang("translate_3020")NAME_BROCHURE_ROUTE_2=lang("translate_3021")NAME_BROCHURE_ROUTE_3=lang(
"translate_3022")IMG_GOD_ANIMAL_ROUTE_1="gongji"IMG_GOD_ANIMAL_ROUTE_2="fangyu"IMG_GOD_ANIMAL_ROUTE_3="tongyong"
NAME_GOD_ANIMAL_ROUTE_1=lang("translate_3100")NAME_GOD_ANIMAL_ROUTE_2=lang("translate_3101")NAME_GOD_ANIMAL_ROUTE_3=lang(
"translate_3102")end)_R("game/modules/armPurpleGold/ArmPurpleGoldNewArmPanel",function(...)module(...,_SU"BasePanel",_PS)
ArmPurpleGoldAttrItemGift=_RM"armPurpleGold.component.ArmPurpleGoldAttrItemGift"ArmDarkGoldAttrItemGift=_RM
"armDarkGold.component.ArmDarkGoldAttrItemGift"ArmGoldAttrItemGift=_RM"armGold.component.ArmGoldAttrItemGift"ArmJiBanPanel=
_RU"itemsTipsUI.arm.components.ArmJiBanPanel"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"ArmConst=_RC"ArmConst"
GodArmInfoItemUnion=_RM"godArm.component.attr.GodArmInfoItemUnion"ArmFragmentDetailCell=_RU
"itemsTipsUI.armFragment.components.ArmFragmentDetailCell"ArmDetailSuitCell=_RU"itemsTipsUI.arm.components.ArmDetailSuitCell"
ArmDetailInfoCell=_RU"itemsTipsUI.arm.components.ArmDetailInfoCell"ArmJiBanPanel=_RU
"itemsTipsUI.arm.components.ArmJiBanPanel"ArmStarMasterCell=_RU"itemsTipsUI.arm.components.ArmStarMasterCell"ArmStarGiftCell=
_RU"itemsTipsUI.arm.components.ArmStarGiftCell"TreasureGiftPanel=_RU"itemsTipsUI.arm.components.TreasureGiftPanel"
PetGoldItemSkill=_RM"armPurpleGold.component.PetPurpleGoldItemSkill"TemplateItem=_RS"item.TemplateItem"
ArmPurpleGoldSuitTipsSkillItem=_RM"armPurpleGold.component.ArmPurpleGoldSuitTipsSkillItem"ArmPurpleGoldSuitTipsAttrItem=_RM
"armPurpleGold.component.ArmPurpleGoldSuitTipsAttrItem"_B(_M,"dispose",3912,"ctor",3758,"initLayout",8436,"addArmIcon",6581)
function addPurpleGoldSuit(a)local b=g.itemFactory:getRecord(a.arm.dbItem.after_purpleGold or a.arm.dbItem.id)local c=b.
purpleGoldsuit_skill_id local d=b.purpleGoldsuit_base_id local e=4 local f=4 local h=g.databaseManager.suitReader:getRowById(
c)local i=h.lock_num local j=g.baseJsonUI:new("UI_arm_purpleGold_skill")a.listView:pushBackCustomItem(j)for k,l in ipairs(i)
do for m,n in ipairs(h["super_herogift"..k])do local o=ArmPurpleGoldSuitTipsSkillItem:new()o:setData({record=g.
databaseManager.herogiftReader:getRowById(n),suitNum=l})a.listView:pushBackCustomItem(o)end end local p=g.databaseManager.
suitReader:getRowById(d)local q=p.lock_num local r={}for s,t in ipairs(q)do r[t]={p["astAttr"..s],p["super_astAttr"..s]}end j
=ArmPurpleGoldSuitTipsAttrItem:new()j:setDataInfo(r,f,d)a.listView:pushBackCustomItem(j)end _B(_M,"initArmAttr",8402,
"getSuitAttr",7221,"getName",344)end)_R("game/modules/armPurpleGold/ArmPurpleGoldOkPanel",function(...)module(...,_SM
"armRed.ArmToRedOkPanel",_PS)ArmConst=_RC"ArmConst"ArmRedProxy=_RM"armRed.ArmRedProxy"jinengjiesuoTX="common/jinengjiesuoTX"
_B(_M,"loadRes",2420,"removeRes",2423,"parseArgs",4940)function updateValue(a)if ArmConst.isTreasure(a.arm.type)then a.title:
loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_tupochenggong"))elseif ArmConst.isGodArm(a
.arm.type)then a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_tupochenggong"))
elseif ArmConst.isPet(a.arm.type)then a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,
"word/public_word_tupochenggong"))else a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,
"word/public_word_zijin2"))end local b if a.skill_id then skillId=a.skill_id a.haveGift=true a.isSkill=true local c=g.
databaseManager.skillPetReader:getRowById(skillId)a.iconQuality=ImageView:create()a.iconQuality:ignoreContentAdaptWithSize(
false)a.panel_skill:addChild(a.iconQuality)a._frame=g.util:getColorBgPathByQuality(c.quality)a.iconQuality:loadTexture(a.
_frame)a.iconQuality:setSize(CCSize(80,80))a.iconQuality:setAnchorPoint(ccp(.5,.5))a.iconQuality:setScale(0)a.imgSkill=
ImageView:create()a.imgSkill:ignoreContentAdaptWithSize(false)a.imgSkill:loadTexture(string.format("%s%s.png",g.resPathConst.
Icon,c.icon))a.imgSkill:setSize(CCSize(80,80))a.iconQuality:addChild(a.imgSkill)a.imgSkill:setAnchorPoint(ccp(.5,.5))a.
label_unlock:setText" "a.label_des:setText" "a.des=nil if c.add_trigger_skill then local d=g.databaseManager.skillReader:
getRowById(c.add_trigger_skill)local e=a:getSkillDes(d,1)a.des=e else for f,h in ipairs(c.attri_ids)do local i=g.
databaseManager.affixReader:getName(h[1])local j=g.databaseManager.affixReader:getShowValue(h[1],h[2])if a.des then a.des=
string.format("%s,%s:+%s",a.des,i,j)else a.des=string.format("%s:+%s",i,j)end end end else local k=a.arm:getPurpleGoldGift()
if k then a.haveGift=true local l=g.databaseManager.herogiftReader:getRowById(k)a.label_unlock:setText(l.name)a.label_des:
setText" "a.des=l.des else a.haveGift=false a.panel_gift:setVisible(false)end end local m=a.arm.purpleGold_rank a.labelName1:
setColor(ccc3(0xff,0x8a,0x00))a.labelName2:setColor(ccc3(0xff,0x8a,0x00))local n=lang"translate_2702"a.labelName1:setText(
string.format(n,m-1))a.labelName2:setText(string.format(n,m))a.attr_add={}for o=1,4 do local p=a[string.format(
"label_attrName%s",o)]local q=a[string.format("label_attrBefore%s",o)]local r=a[string.format("label_attrAfter%s",o)]local s=
a[string.format("label_num%s",o)]local t=a[string.format("image_point%s",o)]local u=a[string.format("image_add%s",o)]local v=
a.attr_after[o]if v and v[1]<9999999 then local w=v[1]local x=g.databaseManager.affixReader:getName(w)local y=a.attr_before[w
]or 0 local z=v[2]p:setText(x)q:setText(y)r:setText(z)s:setText(0)a.attr_add[o]=z-y t:setVisible(true)u:setVisible(true)else
p:setText""q:setText""r:setText""s:setText""t:setVisible(false)u:setVisible(false)end end end _B(_M,"getSkillDes",6091,
"getSkillValue",4143,"playEffect",7469,"playSkillAction",7938,"getName",345,"close",2271)end)_R(
"game/modules/armPurpleGold/ArmPurpleGoldPanel",function(...)module(...,_SU"tierPromotion.BasePurpleDarkGoldPanel",_PS)arm=
nil ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"ArmPurpleGoldUtil=_RM
"armPurpleGold.ArmPurpleGoldUtil"HeroProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"ArmPurpleGoldProxy=_RM
"armPurpleGold.ArmPurpleGoldProxy"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"FormationTipUtil=_RM
"heroFormation.FormationTipUtil"UIEffectUtil=_RU"UIEffectUtil"HeroPurpleGoldJieItem=_RM"heroPurpleGold.HeroPurpleGoldJieItem"
ArmPurpleGoldConst=_RM"armPurpleGold.ArmPurpleGoldConst"FormationProxy=_RM"formation.FormationProxy"_showPurpleGoldMorale=
true is_level_up=nil select_level=nil _tierMode="purple"_proxyField="ArmPurpleGoldProxy"_utilField="ArmPurpleGoldUtil"
_hasBottle=true _hasSuitStar=true _suitAfterField="after_purpleGold"_suitSkillIdField="purpleGoldsuit_skill_id"
_suitMinQuality=9 _typeBtnName="Button_type"_slotCount=3 _jieItemScale=0.8 _armBgPosY=150 _hideCopperWhenCannotUp=true
_closeFormationNoteKey="HERO_ARM_PANEL_CLOSE"_lihuiOkNoteKey="ARM_TO_GOLD_OK"_configNumKey="arm_purpleGold_number"_rankField=
"purpleGold_rank"_levelField="purpleGold_level"_isMaxMethod="isPurpleGoldMax"_getRankLevelMethod="getPurpleGoldRankAndLevel"
_getNextRankLevelMethod="getNextPurpleGoldRankAndLevel"_maxLevelLangKey="ui_4094"_levelFmtLangKey="translate_2704"
_upReaderKey="armPurpleGoldUpReader"_allAttrsField="purpleGold_all_atts"_singleAttrsField="purpleGold_atts"_moraleLangKey=
"translate_2875"_checkMoraleFlag="_showPurpleGoldMorale"_condMaxLangKey="translate_2827"_condPrereqLangKey="translate_2920"
_setCanUpMethod="setCanPurpleGoldUp"_showOkMethod="showUpPurpleGoldOkPanel"_sendUpMethod="sendArmToPurpleGold"_beforeIdField=
"before_purpleGold"_okPanelNameKey="armPurpleGoldOkPanel"_yulanPanelNameKey="armPurpleGoldNewArmPanel"_attrPanelNameKey=
"armPurpleGoldAttrPanel"_attrGiftMapField="giftMap_purpleGold"_attrGiftArgKey="purpleGold_gift"_attrUnionField=
"purpleGold_union1"_attrUnionArgKey="purpleGold_union"function getJsonName(a)return"UI_arm_purpleGold_main"end function
getName(a)return g.panelNameConst.armPurpleGoldPanel end _B(_M,"setCanPurpleGoldUp",697,"showUpPurpleGoldOkPanel",135,
"onButtonPurpleGold",131)function _getAttrReaderRow(a,b)local c=a.arm.dbItem.purpleGold_attrs[b]return g.databaseManager.
armPurpleGoldUpReader:getRowById(c)end function _resolveMaterialsSpec(a,b)local c=a.arm.dbItem local d=c[
"purpleGold_cost_item"]local e=c.purpleGold_cost_num[b]return d[1][1],e[1],d[1][2],e[2],c["purpleGold_cost_coin"]end function
createEventTable(a)local b=super.createEventTable(a)b["Button_type"]=function()g.moduleManager.open(g.panelNameConst.
armPurpleGoldSuitTipsPanel,{a.arm})end return b end end)_R("game/modules/armPurpleGold/ArmPurpleGoldProxy",function(...
)module(...,_SC"BaseProxy",_PS)ArmConst=_RC"ArmConst"BagConsts=_RM"bag.BagConst.BagConsts"_B(_M,"ins",951,"ctor",4935)
function sendArmToPurpleGold(a,b,c)if(a:isArmCanToPurpleGold(b,true)==false)then return end if b.formationPos then local d=
require("game.modules.formation.FormationProxy"):ins()local e=b.formationPos d:getCurrentArms(e)end g.network:sendMsg(
"forge.toPurpleGoldArm",function(d,e)a:onToPurpleGold(d,e,b,c)end,{b.id})return true end _B(_M,"isArmCanToPurpleGold",8266,
"isTreasureCanToGold",8368,"sendToGoldTreasure",5582,"isPetCanToGold",8326)function isPetCanToPurpleGold(a,b,c)local d=b[
"dbItem"]["purpleGold_open"]if not d or d~=1 then if(c)then g.alertSuspend:showAlert(lang("translate_3012"))end return false
end if b:isPurpleGoldMax()then if(c)then g.alertSuspend:showAlert(lang("translate_3013"))end return false end local e=g.
mainData.userdata.currentConfig["pet_purpleGold_limit"]if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then if(
c)then g.alertSuspend:showAlert(string.format(lang("translate_3014")))end return false end if(b.reinforce_level<e)then if(c)
then g.alertSuspend:showAlert(string.format(lang("translate_3511"),e))end return false end local f=b.
purpleGold_level_attr_index+1 local h=b.dbItem.purpleGold_cost_coin if not g.spendManager:checkIsEnoughByInfo(g.
priceTypeConst.COPPER,h or 0,c)then if(c)then g.alertSuspend:showAlert(lang("pet_11"))end return false end local i=g.
databaseManager.petPurpleGoldUpReader:getRowById(f)local j=i.feed_level if(b.reinforce_level<j)then if(c)then g.alertSuspend:
showAlert(string.format(lang("translate_2834"),j))end return false end local k=i.star_level if(b.progress_level<k)then if(c)
then g.alertSuspend:showAlert(string.format(lang("translate_3016"),k))end return false end local l=b.dbItem local m=l.
purpleGold_cost_item1 local n=l.purpleGold_cost_num1 local o=l.purpleGold_cost_item2 local p=l.purpleGold_cost_num2 if m then
local q=m local r=n[f]if r>g.mainData.bagData:getNumByTempId(q)then if c then g.moduleManager.open(g.panelNameConst.
bagGuidePanel,{type="item",data=q})end return false end end local s=g.mainData.userdata.currentConfig["pet_purpleGold_number"
][2]if next(o)and f%s==0 then local t=o[b.purpleGold_rank+1]local u=p[b.purpleGold_rank+1]if u>require(
"game.modules.pet.PetProxy"):ins():getPetItemMaterialNum(t,b)then if c then g.moduleManager.open(g.panelNameConst.
bagGuidePanel,{type="item",data=t})end return false end end return true end _B(_M,"sendToGoldPet",5580,
"isAwakeCanEnterPurpleGold",6559,"isArmCanEnterPurpleGold",6560,"isTreasureCanEnterPurpleGold",6561)function
isAwakeCanToPurpleGold(a,b,c)local d=b["dbItem"]["purpleGold_open"]if not d or d~=1 then if(c)then g.alertSuspend:showAlert(
lang("translate_2831"))end return false end if b:isPurpleGoldMax()then if(c)then g.alertSuspend:showAlert(lang(
"translate_2833"))end return false end local e=g.mainData.userdata.currentConfig["jewel_purpleGold_limit"]if b.dbItem.quality
<g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then if(c)then g.alertSuspend:showAlert(string.format(lang("translate_2832")))end
return false end local f=b.purpleGold_level_attr_index+1 local h=g.databaseManager.awakePurpleGoldUpReader:getRowById(f).coin
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,h or 0,c)then if(c)then g.alertSuspend:showAlert(lang(
"pet_11"))end return false end local i=g.databaseManager.awakePurpleGoldUpReader:getRowById(f)local j=i.progress_level if(b.
progress_level<j)then if(c)then g.alertSuspend:showAlert(string.format(lang("translate_2834"),j))end return false end if i.
cost1 and i.cost1[1]then local k=i.cost1[1][2]local l=i.cost1[1][3]if l>g.mainData.bagData:getNumByTempId(k)then if c then g.
moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=k})end return false end end if i.cost2 and i.cost2[1]then
local m=i.cost2[1][2]local n=i.cost2[1][3]if n>g.mainData.bagData:getNumByTempId(m)then if c then g.moduleManager.open(g.
panelNameConst.bagGuidePanel,{type="item",data=m})end return false end end return true end function
isTreasureCanToPurpleGold(a,b,c)local d=b["dbItem"]["purpleGold_open"]if not d or d~=1 then if(c)then g.alertSuspend:
showAlert(lang("translate_2471"))end return false end if b:isPurpleGoldMax()then if(c)then g.alertSuspend:showAlert(lang(
"translate_2472"))end return false end if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then if(c)then g.
alertSuspend:showAlert(string.format(lang("translate_2473")))end return false end local e=b.purpleGold_level_attr_index+1
local f=g.databaseManager.treasurePurpleGoldUpReader:getRowById(e).coin if not g.spendManager:checkIsEnoughByInfo(g.
priceTypeConst.COPPER,f or 0,c)then return false end local h=g.databaseManager.treasurePurpleGoldUpReader:getRowById(e)local
i=h.progress_level if(b.progress_level<i)then if(c)then g.alertSuspend:showAlert(string.format(lang("translate_2475"),i))end
return false end if b.type==5 then if h.cost1_ma and h.cost1_ma[1]then local j=h.cost1_ma[1][2]local k=h.cost1_ma[1][3]if k>g
.mainData.bagData:getNumByTempId(j)then if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=j})
end return false end end else if h.cost1_yin and h.cost1_yin[1]then local l=h.cost1_yin[1][2]local m=h.cost1_yin[1][3]if m>g.
mainData.bagData:getNumByTempId(l)then if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=l})end
return false end end end if h.cost2 and h.cost2[1]then local n=h.cost2[1][2]local o=h.cost2[1][3]if o>g.mainData.bagData:
getNumByTempId(n)then if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=n})end return false end
end return true end function sendAwakeToPurpleGold(a,b,c)if(a:isAwakeCanToPurpleGold(b,true)==false)then return end g.network
:sendMsg("forge.toPurpleGoldAwake",function(d,e)a:onToPurpleGold(d,e,b,c)end,{b.id})return true end function
sendTreasureToPurpleGold(a,b,c)if(a:isTreasureCanToPurpleGold(b,true)==false)then return end g.network:sendMsg(
"forge.toPurpleGoldTreasure",function(d,e)a:onToPurpleGold(d,e,b,c)end,{b.id})return true end function sendPetToPurpleGold(a,
b,c)if(a:isPetCanToPurpleGold(b,true)==false)then return end g.network:sendMsg("forge.toPurpleGoldPet",function(d,e)a:
onToPurpleGold(d,e,b,c)end,{b.id})return true end function onToPurpleGold(a,b,c,d,e)if(b=="ok")then if(ArmConst.isArm(d.type)
)then local f=d["dbItem"]["purpleGold_cost_coin"]g.mainData.userdata:delCopper(f)d:purpleGoldLevelUp()elseif(ArmConst.
isAwake(d.type))then local h=d.purpleGold_level_attr_index+1 local i=g.databaseManager.awakePurpleGoldUpReader:getRowById(h).
coin g.mainData.userdata:delCopper(i)d:purpleGoldLevelUp()elseif(ArmConst.isTreasure(d.type))then local j=d.
purpleGold_level_attr_index+1 local k=g.databaseManager.treasurePurpleGoldUpReader:getRowById(j).coin g.mainData.userdata:
delCopper(k)d:purpleGoldLevelUp()elseif(ArmConst.isPet(d.type))then local l=d.dbItem.purpleGold_cost_coin g.mainData.userdata
:delCopper(l)d:purpleGoldLevelUp()end if(d:isPurpleGoldMax())then if d.formationPos then local m=g.mainData.heroFormationData
:updateArmUnionState(d.formationPos)g.tipsManager:showAttributeChangeTips({["union"]=m,["gap"]=-50})end sendNotification(g.
noteConst.ARM_TO_GOLD_OK,d)d:initSuit()end if(e)then e()end end end function awakeChangeRoute(a,b,c,d)local e=b.dbItem.
item_transfer_cost[1]if not g.spendManager:checkIsEnoughByInfo(e[1],e[2],true)then return false end g.network:sendMsg(
"forge.changePurpleGoldAwakeRoute",function(e,f)a:onAwakeChangeRoute(e,f,b,c,d)end,{b.id,c})return true end _B(_M,
"onAwakeChangeRoute",7099)function awakeChooseRoute(a,b,c,d)g.network:sendMsg("forge.choosePurpleGoldAwakeRoute",function(e,f
)a:onAwakeChooseRoute(e,f,b,c,d)end,{b.id,c})return true end _B(_M,"onAwakeChooseRoute",5298)function treasureChangeRoute(a,b
,c,d)local e=b.dbItem.equip_transfer_cost[1]if not g.spendManager:checkIsEnoughByInfo(e[1],e[2],true)then return false end g.
network:sendMsg("forge.changePurpleGoldTreasureRoute",function(e,f)a:onTreasureChangeRoute(e,f,b,c,d)end,{b.id,c})return true
end _B(_M,"onTreasureChangeRoute",7098)function treasureChooseRoute(a,b,c,d)g.network:sendMsg(
"forge.choosePurpleGoldTreasureRoute",function(e,f)a:onTreasureChooseRoute(e,f,b,c,d)end,{b.id,c})return true end _B(_M,
"onTreasureChooseRoute",5298)function petChangeRoute(a,b,c,d)local e=b.dbItem.item_transfer_cost[1]if not g.spendManager:
checkIsEnoughByInfo(e[1],e[2],true)then return false end g.network:sendMsg("forge.changePurpleGoldPetRoute",function(e,f)a:
onPetChangeRoute(e,f,b,c,d)end,{b.id,c})return true end _B(_M,"onPetChangeRoute",7100)function petChooseRoute(a,b,c,d)g.
network:sendMsg("forge.choosePurpleGoldPetRoute",function(e,f)a:onPetChooseRoute(e,f,b,c,d)end,{b.id,c})return true end _B(_M
,"onPetChooseRoute",5299)end)_R("game/modules/armPurpleGold/ArmPurpleGoldSuitTipsPanel",function(...)module(...,_SU
"BasePanel",_PS)ArmPurpleGoldSuitTipsSkillItem=_RM"armPurpleGold.component.ArmPurpleGoldSuitTipsSkillItem"
ArmPurpleGoldSuitTipsAttrItem=_RM"armPurpleGold.component.ArmPurpleGoldSuitTipsAttrItem"_B(_M,"ctor",5435)function
initLayout(a)a.panel=g.baseJsonUI:new("UI_arm_purpleGold_activate")a:addWidget(a.panel)a.listView=a.panel:getUIByName(
"ListView_head")a.bg1=a.panel:getUIByName("Image_bg_left")a.bg2=a.panel:getUIByName("Image_bg_right")a.title=a.panel:
getUIByName("Image_active")a.listViewSize=CCSize(a.listView:getSize().width,a.listView:getSize().height)a.itemHeight=0 end
function initData(a)local b=false if a.skillAdd and next(a.skillAdd)then for c,d in pairs(a.skillAdd)do for e,f in
ipairsByKey(d)do for h,i in ipairs(f)do if not b then local j=g.baseJsonUI:new("UI_arm_purpleGold_skill")a.listView:
pushBackCustomItem(j)a.itemHeight=a.itemHeight+j:getSize().height b=true end local k=ArmPurpleGoldSuitTipsSkillItem:new()k:
setData({record=g.databaseManager.herogiftReader:getRowById(i),suitNum=e})a.listView:pushBackCustomItem(k)a.itemHeight=a.
itemHeight+k:getSize().height end end end end if a.attrAdd and next(a.attrAdd)then local l=ArmPurpleGoldSuitTipsAttrItem:new(
)l:setDataTips(a.attrAdd)a.listView:pushBackCustomItem(l)a.itemHeight=a.itemHeight+l:getSize().height end if a.itemHeight<=0
then a.itemHeight=10 end a.listView:setSize(CCSize(a.listViewSize.width,a.itemHeight))local m=(a.bg1:getSize().height*a.bg1:
getScaleY()+a.itemHeight-a.listViewSize.height)/a.bg1:getSize().height local n=(a.bg2:getSize().height*a.bg2:getScaleY()+a.
itemHeight-a.listViewSize.height)/a.bg2:getSize().height local o=1.2 local p=o*m+(1-o)*a.bg1:getScaleY()local q=o*n+(1-o)*a.
bg2:getScaleY()a.bg1:setScaleY(p>0 and p or 0.1)a.bg2:setScaleY(q>0 and q or 0.1)a.title:setPositionY(a.title:getPositionY()+
(a.itemHeight-a.listViewSize.height)/2)a.listView:setPositionY(a.listView:getPositionY()-(a.itemHeight-a.listViewSize.height)
/2)end _B(_M,"play",4223)function getName(a)return g.panelNameConst.armPurpleGoldSuitTipsPanel end end)_R(
"game/modules/armPurpleGold/ArmPurpleGoldUtil",function(...)module(...,seeall("lib.Class"),_PS)ArmConst=_RC"ArmConst"function
getAttr(a,b,c,d)local e=b["dbItem"]local f={}local h=b["type"]if ArmConst.isAwake(h)then local i=g.mainData.userdata.
currentConfig["jewel_purpleGold_number"]if c==i[1]then d=0 end local j=c*(i[2])+d local k=b.route or 0 for l=1,j do local m=l
local n=g.databaseManager.awakePurpleGoldUpReader:getRowById(m)local o=n["purpleGold_atts"..k]or{}for p,q in pairs(o)do a:
_addValue(q[1],q[2],f)end a:_addValue(9999999,n.purpleGold_morale,f)local r=n["purpleGold_all_atts"..k]or{}for s,t in pairs(r
)do a:_addValue(t[1],t[2],f)end end elseif ArmConst.isTreasure(h)then local u=g.mainData.userdata.currentConfig[
"treasure_purpleGold_number"]if c==u[1]then d=0 end local v=c*(u[2])+d local w=b.route or 0 for x=1,v do local y=x local z=g.
databaseManager.treasurePurpleGoldUpReader:getRowById(y)local A=z["purpleGold_atts"..w]or{}for B,C in pairs(A)do a:_addValue(
C[1],C[2],f)end a:_addValue(9999999,z.purpleGold_morale,f)local D=z["purpleGold_all_atts"..w]or{}for E,F in pairs(D)do a:
_addValue(F[1],F[2],f)end end elseif ArmConst.isPet(h)then local G=g.mainData.userdata.currentConfig["pet_purpleGold_number"]
if c==G[1]then d=0 end local H=c*(G[2])+d local I=b.route or 0 for J=1,H do local K=J local L=g.databaseManager.
petPurpleGoldUpReader:getRowById(K)local M=L["purpleGold_atts"..I]or{}for N,O in pairs(M)do a:_addValue(O[1],O[2],f)end a:
_addValue(9999999,L.purpleGold_morale,f)local P=L["purpleGold_all_atts"..I]or{}for Q,R in pairs(P)do a:_addValue(R[1],R[2],f)
end end elseif ArmConst.isArm(h)then local S=g.mainData.userdata.currentConfig["arm_purpleGold_number"]if c==S[1]then d=0 end
local T=c*(S[2])+d for U=1,T do local V=b.dbItem.purpleGold_attrs[U]local W=g.databaseManager.armPurpleGoldUpReader:
getRowById(V)local X=W["purpleGold_atts"]or{}for Y,Z in pairs(X)do a:_addValue(Z[1],Z[2],f)end a:_addValue(9999999,W.
purpleGold_morale,f)local aa=W["purpleGold_all_atts"]or{}for ab,ac in pairs(aa)do a:_addValue(ac[1],ac[2],f)end end elseif
ArmConst.isGodArm(h)then local ad=g.mainData.userdata.currentConfig["godarm_purpleGold_number"]if c==ad[1]then d=0 end local
ae=c*(ad[2])+d for af=1,ae do local ag=b.dbItem.purpleGold_attrs[af]local ah=g.databaseManager.godArmPurpleGoldUpReader:
getRowById(ag)local ai=ah["purpleGold_attr"]or{}for aj,ak in pairs(ai)do a:_addValue(ak[1],ak[2],f)end a:_addValue(9999999,ah
.purpleGold_morale,f)local al=ah["purpleGold_all_attr"]or{}for am,an in pairs(al)do a:_addValue(an[1],an[2],f)end end end
local ao={}for ap,aq in pairs(f)do f[ap]=math.floor(aq)local ar={}ar[1]=ap ar[2]=math.floor(aq)table.insert(ao,ar)end local
as=function(a,b)return a[1]<=b[1]end table.sort(ao,as)return ao,f end _B(_M,"_addValue",2891)end)_R(
"game/modules/armPurpleGold/AwakePurpleGoldChangeRoutePanel",function(...)module(...,_SU"BasePanel",_PS)ArmPurpleGoldConst=
_RM"armPurpleGold.ArmPurpleGoldConst"_B(_M,"ctor",5480,"initLayout",6488,"createEventTable",4189,"onConfirm",1776,
"createTabSound",3341,"getName",353,"dispose",224)function initDes(a)if not a.route then return end if a.arm.route>0 then
local b=lang("translate_2821")local c=ArmPurpleGoldConst["NAME_ROUTE_"..a.arm.route]local d=ArmPurpleGoldConst["NAME_ROUTE_"
..a.route]a.labelDes:setText(string.format(b,c,d))local e=a.arm.dbItem.item_transfer_cost[1][2]a.labelGold:setText(e)a.
panelCost:setVisible(true)else local f=lang("translate_2822")local g=ArmPurpleGoldConst["NAME_ROUTE_"..a.route]a.labelDes:
setText(string.format(f,g))a.panelCost:setVisible(false)end end end)_R(
"game/modules/armPurpleGold/AwakePurpleGoldGiftDesPanel",function(...)module(...,_SU"BasePanel",_PS)ArmPurpleGoldConst=_RM
"armPurpleGold.ArmPurpleGoldConst"_B(_M,"ctor",5681,"initLayout",6358,"getName",354,"dispose",224,"initGift",4180)end)_R(
"game/modules/armPurpleGold/AwakePurpleGoldPanel",function(...)module(...,_SU"tierPromotion.BasePurpleDarkGoldPanel",_PS)arm=
nil ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"ArmPurpleGoldUtil=_RM
"armPurpleGold.ArmPurpleGoldUtil"HeroProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"ArmPurpleGoldProxy=_RM
"armPurpleGold.ArmPurpleGoldProxy"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"FormationTipUtil=_RM
"heroFormation.FormationTipUtil"UIEffectUtil=_RU"UIEffectUtil"HeroPurpleGoldJieItem=_RM"heroPurpleGold.HeroPurpleGoldJieItem"
ArmPurpleGoldConst=_RM"armPurpleGold.ArmPurpleGoldConst"is_level_up=nil select_level=nil _tierMode="purple"_proxyField=
"ArmPurpleGoldProxy"_utilField="ArmPurpleGoldUtil"_hasBottle=true _hasImgType=true _hasRoute=true _typeBtnName="Button_type"
_slotCount=3 _jieItemScale=0.8 _armBgPosY=150 _closeFormationNoteKey="HERO_AWAKE_PANEL_CLOSE"_lihuiOkNoteKey="ARM_TO_GOLD_OK"
_configNumKey="jewel_purpleGold_number"_rankField="purpleGold_rank"_levelField="purpleGold_level"_isMaxMethod=
"isPurpleGoldMax"_getRankLevelMethod="getPurpleGoldRankAndLevel"_getNextRankLevelMethod="getNextPurpleGoldRankAndLevel"
_maxLevelLangKey="ui_4094"_levelFmtLangKey="translate_2704"_upReaderKey="awakePurpleGoldUpReader"_allAttrsByRoute=true
_singleAttrsByRoute=true _moraleLangKey="translate_2874"_condMaxLangKey="translate_2827"_condPrereqLangKey="translate_2828"
_setCanUpMethod="setCanPurpleGoldUp"_showOkMethod="showUpPurpleGoldOkPanel"_sendUpMethod="sendAwakeToPurpleGold"
_beforeIdField="before_purpleGold"_okPanelNameKey="armPurpleGoldOkPanel"_yulanPanelNameKey="armPurpleGoldNewArmPanel"
_routePanelNameKey="awakePurpleGoldRoutePanel"_attrPanelNameKey="armPurpleGoldAttrPanel"_attrGiftMapField=
"giftMap_purpleGold"_attrGiftArgKey="purpleGold_gift"_attrUnionField="purpleGold_union1"_attrUnionArgKey="purpleGold_union"
function getJsonName(a)return"UI_jewel_purpleGold_main"end function getName(a)return g.panelNameConst.awakePurpleGoldPanel
end _B(_M,"setCanPurpleGoldUp",697,"showUpPurpleGoldOkPanel",135,"onButtonPurpleGold",131,"updateRoute",4632)function
_resolveMaterialsSpec(a,b)local c=g.databaseManager.awakePurpleGoldUpReader:getRowById(b)local d=c["cost1"]local e,f if d and
d[1]and d[1][1]==g.priceTypeConst.ITEM then e,f=d[1][2],d[1][3]end local h=c["cost2"]local i,j if h and h[1]then i,j=h[1][2],
h[1][3]end return e,f,i,j,c["coin"]end end)_R("game/modules/armPurpleGold/AwakePurpleGoldRoutePanel",function(...)module(...,
_SU"BasePanel",_PS)ArmPurpleGoldProxy=_RM"armPurpleGold.ArmPurpleGoldProxy"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
function ctor(a,b,c)super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.arm=c[1]a.cb=c[2]a.proxy=ArmPurpleGoldProxy:ins()a:initLayout()a:initRoutes()a:
addArmBg()end function initLayout(a)a.panel=g.baseJsonUI:new("UI_jewel_purpleGold_select")a:addWidget(a.panel)a.panelEffect=a
.panel:getUIByName("Panel_effect")a._lb_heroname=a.panel:getUIByName("Label_jeweldes")a._lb_class=a.panel:getUIByName(
"Label_jewellevel")for b=1,3 do a["icon1"..b]=a.panel:getUIByName("Image_attack"..b)a["icon2"..b]=a.panel:getUIByName(
"Image_defend"..b)a["icon3"..b]=a.panel:getUIByName("Image_common"..b)a["label1"..b]=a.panel:getUIByName("Label_attack_level"
..b)a["label2"..b]=a.panel:getUIByName("Label_defend_level"..b)a["label3"..b]=a.panel:getUIByName("Label_common_level"..b)end
a["line11"]=a.panel:getUIByName("Image_light_line0")a["line21"]=a.panel:getUIByName("Image_light_line0_2")a["line31"]=a.panel
:getUIByName("Image_light_line0_1")for c=1,3 do a["btnRoute"..c]=a.panel:getUIByName("Button_type_"..c)a["btnRoute"..c]:
enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a["line"..c.."2"]=a.panel:getUIByName("Image_light_line"..c)a["line"..c.."3"]=a
.panel:getUIByName("Image_light_line"..c.."_0")a["imgSelect"..c]=a.panel:getUIByName("Image_select"..c)end a._lb_heroname:
setText(a.arm["dbItem"]["name"])g.util.addLabelStroke(a._lb_heroname,ccc3(0,0,0))g.util.addLabelStroke(a._lb_class,ccc3(0,0,0
))a._lb_class:setText(string.format(lang("translate_2823"),a.arm["dbItem"]["item_class"]))local d=ccc3(g.qualityColourConst.
getColourByQualityId(a.arm.dbItem["quality"]))a._lb_heroname:setColor(d)a.panel:addEvent(a:createEventTable())a.panel:
addTouchBeginSoundMap(a:createTabSound())end _B(_M,"createEventTable",6756)function onIcon(a,b)local c=(b-1)%3+1 local d=(b-c
)/3+1 local e=ccp(a["icon"..d..c]:getPosition())local f=a.arm.dbItem local h=f["purpleGold_gift"..d][c][2]g.moduleManager.
open(g.panelNameConst.awakePurpleGoldGiftDesPanel,{e,h,c})end function onBtn(a,b)if b==a.arm.route then g.moduleManager.open(
g.panelNameConst.awakePurpleGoldPanel,{a.arm,a.cb})a:close()elseif a.arm.route and a.arm.route>0 then g.moduleManager.open(g.
panelNameConst.awakePurpleGoldChangeRoutePanel,{a.arm,b,function()a.proxy:awakeChangeRoute(a.arm,b,function()g.moduleManager.
open(g.panelNameConst.awakePurpleGoldPanel,{a.arm,a.cb})AudioEngine.playEffectByID(428)a:close()end)end})else g.moduleManager
.open(g.panelNameConst.awakePurpleGoldChangeRoutePanel,{a.arm,b,function()a.proxy:awakeChooseRoute(a.arm,b,function()g.
moduleManager.open(g.panelNameConst.awakePurpleGoldPanel,{a.arm,a.cb})a:close()end)end})end end function addArmBg(a)a.armBg=
BaseItemBigIcon:new()a.armBg:setItemInfo(a.arm)a.panelEffect:addChild(a.armBg,1)a.armBg:setPosition(ccp(0,0))a.armBg:
playFloat()end function initRoutes(a)local b=a.arm.route local c=g.mainData.userdata.currentConfig["jewel_purpleGold_number"]
local d=g.mainData.userdata.currentConfig["jewel_purpleGold_typeNum"]for e=1,d do if b==e then a["btnRoute"..e]:setTitleText(
lang("ui_3611"))a["imgSelect"..e]:setVisible(true)local f,h=a.arm:getPurpleGoldRankAndLevel()for i=1,c[1]do a["label"..e..i]:
setVisible(true)if i<=f then g.util:shader(a["icon"..e..i],0,true)a["label"..e..i]:setText(string.format("Lv%s/%s",c[2],c[2])
)a["line"..e..i]:setVisible(true)else g.util:shader(a["icon"..e..i],1,true)if i==f+1 then a["label"..e..i]:setText(string.
format("Lv%s/%s",h,c[2]))a["line"..e..i]:setVisible(true)else a["label"..e..i]:setText(string.format("Lv%s/%s",0,c[2]))a[
"line"..e..i]:setVisible(false)end end end else a["btnRoute"..e]:setTitleText(lang("ui_577"))a["imgSelect"..e]:setVisible(
false)for j=1,c[1]do g.util:shader(a["icon"..e..j],1,true)a["label"..e..j]:setVisible(false)a["line"..e..j]:setVisible(false)
end end end end _B(_M,"createTabSound",5891)function getName(a)return g.panelNameConst.awakePurpleGoldRoutePanel end _B(_M,
"dispose",988,"removeLihuiSprite",4490)end)_R("game/modules/armPurpleGold/PetPurpleGoldChangeRoutePanel",function(...)module(
...,_SU"BasePanel",_PS)ArmPurpleGoldConst=_RM"armPurpleGold.ArmPurpleGoldConst"_B(_M,"ctor",5480,"initLayout",6489,
"createEventTable",4189,"onConfirm",1776,"createTabSound",3341)function getName(a)return g.panelNameConst.
petPurpleGoldChangeRoutePanel end _B(_M,"dispose",224)function initDes(a)if not a.route then return end if a.arm.route>0 then
local b=lang("translate_3011")local c=ArmPurpleGoldConst["NAME_ROUTE_PET_"..a.arm.route]local d=ArmPurpleGoldConst[
"NAME_ROUTE_PET_"..a.route]a.labelDes:setText(string.format(b,c,d))local e=a.arm.dbItem.item_transfer_cost[1][2]a.labelGold:
setText(e)a.panelCost:setVisible(true)else local f=lang("translate_2822")local g=ArmPurpleGoldConst["NAME_ROUTE_PET_"..a.
route]a.labelDes:setText(string.format(f,g))a.panelCost:setVisible(false)end end end)_R(
"game/modules/armPurpleGold/PetPurpleGoldGiftDesPanel",function(...)module(...,_SU"BasePanel",_PS)_B(_M,"ctor",5681)function
initLayout(a)a.panel=g.baseJsonUI:new("UI_pet_purpleGold_tips")a:addWidget(a.panel)a.panel:setAnchorPoint(ccp(0.5*(a.type-1),
0))a.panel:setPosition(a.pos)a.labelTitle=a.panel:getUIByName("Label_title")a.labelDes=a.panel:getUIByName("Label_explain")
end function getName(a)return g.panelNameConst.petPurpleGoldGiftDesPanel end _B(_M,"dispose",224,"initGift",4180)end)_R(
"game/modules/armPurpleGold/PetPurpleGoldPanel",function(...)module(...,_SU"tierPromotion.BasePurpleDarkGoldPanel",_PS)arm=
nil ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"ArmPurpleGoldUtil=_RM
"armPurpleGold.ArmPurpleGoldUtil"HeroProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"ArmPurpleGoldProxy=_RM
"armPurpleGold.ArmPurpleGoldProxy"FormationTipUtil=_RM"heroFormation.FormationTipUtil"UIEffectUtil=_RU"UIEffectUtil"
HeroPurpleGoldJieItem=_RM"heroPurpleGold.HeroPurpleGoldJieItem"ArmPurpleGoldConst=_RM"armPurpleGold.ArmPurpleGoldConst"
is_level_up=nil select_level=nil _tierMode="purple"_proxyField="ArmPurpleGoldProxy"_utilField="ArmPurpleGoldUtil"
_useEffectUtil=false _hasBottle=true _hasImgType=true _hasRoute=true _typeBtnName="Button_type"_slotCount=3 _jieItemScale=0.8
_armBgPosY=150 _closeFormationNoteKey="HERO_AWAKE_PANEL_CLOSE"_lihuiOkNoteKey="ARM_TO_GOLD_OK"_configNumKey=
"pet_purpleGold_number"_rankField="purpleGold_rank"_levelField="purpleGold_level"_isMaxMethod="isPurpleGoldMax"
_getRankLevelMethod="getPurpleGoldRankAndLevel"_getNextRankLevelMethod="getNextPurpleGoldRankAndLevel"_maxLevelLangKey=
"ui_4094"_levelFmtLangKey="translate_2704"_upReaderKey="petPurpleGoldUpReader"_allAttrsByRoute=true _singleAttrsByRoute=true
_moraleLangKey="translate_2874"_condMaxLangKey="translate_2827"_condPrereqLangKey="translate_2828"_fallbackCanUpMethod=
"isCanUpPurpleGold"_setCanUpMethod="setCanPurpleGoldUp"_showOkMethod="showUpPurpleGoldOkPanel"_sendUpMethod=
"sendPetToPurpleGold"_beforeIdField="before_purpleGold"_okPanelNameKey="petPurpleGoldOkPanel"_yulanPanelNameKey=
"armPurpleGoldNewArmPanel"_routePanelNameKey="petPurpleGoldRoutePanel"_attrPanelNameKey="petPurpleGoldAttrPanel"
_attrGiftMapField="giftMap_purpleGold"_attrGiftArgKey="purpleGold_gift"_attrUnionField="purpleGold_union1"_attrUnionArgKey=
"purpleGold_union"function getJsonName(a)return"UI_pet_purpleGold_main"end function getName(a)return g.panelNameConst.
petPurpleGoldPanel end _B(_M,"setCanPurpleGoldUp",697,"onButtonPurpleGold",131)function showUpPurpleGoldOkPanel(a)local b={
arm=a.arm,attr_before=a.attrMap_before_temp,attr_after=a.attrMap_after_temp,id_before=a.arm["dbItem"]["id"],}g.moduleManager.
open(g.panelNameConst.petPurpleGoldOkPanel,b)a:setCanOperate(true)end function updateRoute(a)local b=a.arm.route local c=
string.format("%spet_purpleGold/%s.png",g.resPathConst.UiSource,a.ArmPurpleGoldConst["IMG_PET_ROUTE_"..b])a.imgType:
loadTexture(c)end function _getBagNumSlot2(a,b)return require("game.modules.pet.PetProxy"):ins():getPetItemMaterialNum(b,a.
arm)end function _resolveMaterialsSpec(a,b)local c=g.databaseManager.petPurpleGoldUpReader:getRowById(b)local d=a.arm.
purpleGold_level_attr_index+1 local e=a.arm.dbItem.purpleGold_cost_item1 local f=a.arm.dbItem.purpleGold_cost_num1[d]local h=
a.arm.dbItem.purpleGold_cost_item2 local i=a.arm.dbItem.purpleGold_cost_num2[a.arm.purpleGold_rank+1]local j,k if h and next(
h)and i and i>0 then j=h[a.arm.purpleGold_rank+1]k=i end return e,f,j,k,c["coin"]end end)_R(
"game/modules/armPurpleGold/PetPurpleGoldRoutePanel",function(...)module(...,_SU"BasePanel",_PS)ArmPurpleGoldProxy=_RM
"armPurpleGold.ArmPurpleGoldProxy"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"function ctor(a,b,c)super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.pet=c[1
]a.cb=c[2]a.proxy=ArmPurpleGoldProxy:ins()a:initLayout()a:initRoutes()a:addArmBg()end function initLayout(a)a.panel=g.
baseJsonUI:new("UI_pet_purpleGold_select")a:addWidget(a.panel)a.panelEffect=a.panel:getUIByName("Panel_effect")a._lb_heroname
=a.panel:getUIByName("Label_jeweldes")a._lb_class=a.panel:getUIByName("Label_jewellevel")for b=1,3 do a["icon1"..b]=a.panel:
getUIByName("Image_attack"..b)a["icon2"..b]=a.panel:getUIByName("Image_defend"..b)a["icon3"..b]=a.panel:getUIByName(
"Image_common"..b)a["label1"..b]=a.panel:getUIByName("Label_attack_level"..b)a["label2"..b]=a.panel:getUIByName(
"Label_defend_level"..b)a["label3"..b]=a.panel:getUIByName("Label_common_level"..b)end a["line11"]=a.panel:getUIByName(
"Image_light_line0")a["line21"]=a.panel:getUIByName("Image_light_line0_2")a["line31"]=a.panel:getUIByName(
"Image_light_line0_1")for c=1,3 do a["btnRoute"..c]=a.panel:getUIByName("Button_type_"..c)a["btnRoute"..c]:enableTitleStroke(
ccc3(0x5c,0x33,0x20),1,true)a["line"..c.."2"]=a.panel:getUIByName("Image_light_line"..c)a["line"..c.."3"]=a.panel:
getUIByName("Image_light_line"..c.."_0")a["imgSelect"..c]=a.panel:getUIByName("Image_select"..c)end a._lb_heroname:setText(a.
pet["dbItem"]["name"])g.util.addLabelStroke(a._lb_heroname,ccc3(0,0,0))g.util.addLabelStroke(a._lb_class,ccc3(0,0,0))a.
_lb_class:setText(string.format(lang("translate_2823"),a.pet["dbItem"]["item_class"]))local d=ccc3(g.qualityColourConst.
getColourByQualityId(a.pet.dbItem["quality"]))a._lb_heroname:setColor(d)a.panel:addEvent(a:createEventTable())a.panel:
addTouchBeginSoundMap(a:createTabSound())end _B(_M,"createEventTable",6756)function onIcon(a,b)local c=(b-1)%3+1 local d=(b-c
)/3+1 local e=ccp(a["icon"..d..c]:getPosition())local f=a.pet.dbItem local h=f["purpleGold_gift"..d][c][2]g.moduleManager.
open(g.panelNameConst.petPurpleGoldGiftDesPanel,{e,h,c})end function onBtn(a,b)if b==a.pet.route then g.moduleManager.open(g.
panelNameConst.petPurpleGoldPanel,{a.pet,a.cb})a:close()elseif a.pet.route and a.pet.route>0 then g.moduleManager.open(g.
panelNameConst.petPurpleGoldChangeRoutePanel,{a.pet,b,function()a.proxy:petChangeRoute(a.pet,b,function()g.moduleManager.
open(g.panelNameConst.petPurpleGoldPanel,{a.pet,a.cb})AudioEngine.playEffectByID(428)a:close()end)end})else g.moduleManager.
open(g.panelNameConst.petPurpleGoldChangeRoutePanel,{a.pet,b,function()a.proxy:petChooseRoute(a.pet,b,function()g.
moduleManager.open(g.panelNameConst.petPurpleGoldPanel,{a.pet,a.cb})a:close()end)end})end end function addArmBg(a)a.armBg=
BaseItemBigIcon:new()a.armBg:setItemInfo(a.pet)a.panelEffect:addChild(a.armBg,1)a.armBg:setPosition(ccp(0,0))a.armBg:
playFloat()end function initRoutes(a)local b=a.pet.route local c=g.mainData.userdata.currentConfig["pet_purpleGold_number"]
local d=g.mainData.userdata.currentConfig["pet_purpleGold_typeNum"]for e=1,d do if b==e then a["btnRoute"..e]:setTitleText(
lang("ui_3611"))a["imgSelect"..e]:setVisible(true)local f,h=a.pet:getPurpleGoldRankAndLevel()for i=1,c[1]do a["label"..e..i]:
setVisible(true)if i<=f then g.util:shader(a["icon"..e..i],0,true)a["label"..e..i]:setText(string.format("Lv%s/%s",c[2],c[2])
)a["line"..e..i]:setVisible(true)else g.util:shader(a["icon"..e..i],1,true)if i==f+1 then a["label"..e..i]:setText(string.
format("Lv%s/%s",h,c[2]))a["line"..e..i]:setVisible(true)else a["label"..e..i]:setText(string.format("Lv%s/%s",0,c[2]))a[
"line"..e..i]:setVisible(false)end end end else a["btnRoute"..e]:setTitleText(lang("ui_577"))a["imgSelect"..e]:setVisible(
false)for j=1,c[1]do g.util:shader(a["icon"..e..j],1,true)a["label"..e..j]:setVisible(false)a["line"..e..j]:setVisible(false)
end end end end _B(_M,"createTabSound",5891)function getName(a)return g.panelNameConst.petPurpleGoldRoutePanel end _B(_M,
"dispose",988,"removeLihuiSprite",4490)end)_R("game/modules/armPurpleGold/SpiritPurpleGoldPanel",function(...)module(...,_SU
"BasePanel",_PS)BaseItemSlot=_RU"slot.BaseItemSlot"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"SpiritProxy=_RM
"heroSpirit.SpiritProxy"UIEffectUtil=_RU"UIEffectUtil"SpiritItemIcon=_RS"itemIcon.SpiritItemIcon"SpiritUtil=_RM
"heroSpirit.SpiritUtil"_B(_M,"ctor",6260,"clear",1679)function loadRes(a)g.assetManager:loadRes(
"common/zhanhun_anjinTX_bg_down")g.assetManager:loadRes("common/zhanhun_anjinTX_bg_up")g.assetManager:loadRes(
"common/zhanhun_zijinTX_bg_down")g.assetManager:loadRes("common/zhanhun_zijinTX_bg_up")end function removeRes(a)g.
assetManager:removeRes("common/zhanhun_anjinTX_bg_down")g.assetManager:removeRes("common/zhanhun_anjinTX_bg_up")g.
assetManager:removeRes("common/zhanhun_zijinTX_bg_down")g.assetManager:removeRes("common/zhanhun_zijinTX_bg_up")end _B(_M,
"regNote",1428,"removeNote",841)function initLayout(a)a.panel=g.baseJsonUI:new("UI_spirit_purpleGold")a.panel:addEvent(a:
createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a:addWidget(a.panel)a.panel_arm1=a.panel:getUIByName(
"Panel_arm1")a.panel_arm2=a.panel:getUIByName("Panel_arm2")a.label_name1=a.panel:getUIByName("Label_name1")a.label_name2=a.
panel:getUIByName("Label_name2")a.label_zizhi1=a.panel:getUIByName("Label_zizhi1")a.label_zizhi2=a.panel:getUIByName(
"Label_zizhi2")a.panel_icon1=a.panel:getUIByName("Panel_icon1")a.panel_icon2=a.panel:getUIByName("Panel_icon2")a.panel_icon3=
a.panel:getUIByName("Panel_icon3")a.panel_icon4=a.panel:getUIByName("Panel_icon4")a.label_icon1_name=a.panel:getUIByName(
"Label_icon1_name")a.label_icon2_name=a.panel:getUIByName("Label_icon2_name")a.label_icon3_name=a.panel:getUIByName(
"Label_icon3_name")a.label_icon4_name=a.panel:getUIByName("Label_icon4_name")a.label_icon1_num=a.panel:getUIByName(
"Label_icon1_num")a.label_icon2_num=a.panel:getUIByName("Label_icon2_num")a.label_icon3_num=a.panel:getUIByName(
"Label_icon3_num")a.label_icon4_num=a.panel:getUIByName("Label_icon4_num")a.label_lv=a.panel:getUIByName("Label_lv")a.
label_lvAfter2=a.panel:getUIByName("Label_lvAfter2")a.label_name_lv=a.panel:getUIByName("Label_name_lv")a.label_name_lvAfter=
a.panel:getUIByName("Label_name_lvAfter")a.image_level1=a.panel:getUIByName("Image_level1")a.image_level2=a.panel:
getUIByName("Image_level2")a.image_level3=a.panel:getUIByName("Image_level3")a.label_name_attr1=a.panel:getUIByName(
"Label_name_attr1")a.label_attr_num1=a.panel:getUIByName("Label_attr_num1")a.label_name_attr2=a.panel:getUIByName(
"Label_name_attr2")a.label_attr_num2=a.panel:getUIByName("Label_attr_num2")a.label_name_attr3=a.panel:getUIByName(
"Label_name_attr3")a.label_attr_num3=a.panel:getUIByName("Label_attr_num3")a.label_name_attr4=a.panel:getUIByName(
"Label_name_attr4")a.label_attr_num4=a.panel:getUIByName("Label_attr_num4")a.label_name_attrAfter1=a.panel:getUIByName(
"Label_name_attrAfter1")a.label_attrAfter_num1=a.panel:getUIByName("Label_attrAfter_num1")a.label_name_attrAfter2=a.panel:
getUIByName("Label_name_attrAfter2")a.label_attrAfter_num2=a.panel:getUIByName("Label_attrAfter_num2")a.label_name_attrAfter3
=a.panel:getUIByName("Label_name_attrAfter3")a.label_attrAfter_num3=a.panel:getUIByName("Label_attrAfter_num3")a.
label_name_attrAfter4=a.panel:getUIByName("Label_name_attrAfter4")a.label_attrAfter_num4=a.panel:getUIByName(
"Label_attrAfter_num4")a.label_cost_num=a.panel:getUIByName("Label_cost_num")a.panel_cost=a.panel:getUIByName("Panel_cost")a.
button_toRed=a.panel:getUIByName("Button_toRed")a.button_toRed:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)a.image_yulan=a.
panel:getUIByName("Image_yulan")a.image_title=a.panel:getUIByName("Image_title")a.imageGiftTitle1=a.panel:getUIByName(
"Image_37")a.labelGiftName1=a.panel:getUIByName("Label_38")a.labelGiftDes1=a.panel:getUIByName("Label_38_0")a.imageGiftTitle2
=a.panel:getUIByName("Image_37_0")a.labelGiftName2=a.panel:getUIByName("Label_38_1")a.labelGiftDes2=a.panel:getUIByName(
"Label_38_0_1")a.panelEffect1=a.panel:getUIByName("Panel_arm1_effect")a.panelEffect2=a.panel:getUIByName("Panel_arm2_effect")
a.slot1=BaseItemSlot:new()a.slot1:regUi(a.panel_icon1)a.slot2=BaseItemSlot:new()a.slot2:regUi(a.panel_icon2)a.slot3=
BaseItemSlot:new()a.slot3:regUi(a.panel_icon3)a.slot4=BaseItemSlot:new()a.slot4:regUi(a.panel_icon4)a.panel:getUIByName(
"Image_zizhi1"):setVisible(false)a.panel:getUIByName("Image_zizhi2"):setVisible(false)a.label_name_attr4:setVisible(false)a.
label_attr_num4:setVisible(false)a.label_name_attrAfter4:setVisible(false)a.label_attrAfter_num4:setVisible(false)end
function initData(a)a.id_before=a.arm["dbItem"]["id"]local b=a.arm["dbItem"]["id"]if a.arm.purpleGold_rank==g.mainData.
userdata.currentConfig["spirit_purpleGold_num"]-1 then b=a.arm["dbItem"]["after_purpleGold"]end a:addArmBg(a.arm["dbItem"][
"id"],b)a:addArmature(a.arm["dbItem"]["id"],b)a:addMaterial()local c=a.arm["dbItem"]["name"]if a.arm.purpleGold_rank>0 and a.
arm.dbItem.quality<8 then c=c.."（"..lang("number_"..a.arm.purpleGold_rank)..lang("translate_3093")end a.label_name1:
setText(c)a.label_name1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality)))local d=SpiritUtil.
calculateAttr(a.arm["dbItem"],a.arm.reinforce_level,a.arm.progress_level,a.arm.gold_rank,a.arm.purpleGold_rank)a.beforeAttr=d
for e=1,4 do if d[e]then a["label_name_attr"..e]:setText(g.databaseManager.affixReader:getRowById(d[e][1])["display_name"]..
":")a["label_attr_num"..e]:setText(d[e][2])else a["label_name_attr"..e]:setVisible(false)a["label_attr_num"..e]:setVisible(
false)end end for f=1,g.mainData.userdata.currentConfig["spirit_purpleGold_num"]do a["image_level"..f]:setVisible(a.arm.
purpleGold_rank>=f)end local h=g.itemFactory:getRecord(b)c=h["name"]if h.quality<8 then c=c.."（"..lang("number_"..a.arm.
purpleGold_rank+1)..lang("translate_3093")end a.label_name2:setText(c)a.label_name2:setColor(ccc3(g.qualityColourConst.
getColourByQualityId(h.quality)))if a.arm.purpleGold_rank>=g.mainData.userdata.currentConfig["spirit_purpleGold_num"]then for
i=1,4 do a["label_name_attrAfter"..i]:setVisible(false)a["label_attrAfter_num"..i]:setVisible(false)end a.imageGiftTitle1:
setVisible(true)a.labelGiftName1:setVisible(true)a.labelGiftDes1:setVisible(true)a.imageGiftTitle2:setVisible(false)a.
labelGiftName2:setVisible(false)a.labelGiftDes2:setVisible(false)a:setGift(a.labelGiftName1,a.labelGiftDes1,a.arm.dbItem.
purpleGold_gift)a.label_lv:setText(a.arm["reinforce_level"])a.label_lvAfter2:setText("")a.label_name_lvAfter:setText(lang(
"translate_3094"))a.label_name_lvAfter:setAnchorPoint(ccp(0.5,0.5))return else a.imageGiftTitle1:setVisible(false)a.
labelGiftName1:setVisible(false)a.labelGiftDes1:setVisible(false)end a.label_zizhi1:setText(a.arm.dbItem["quality"])a.
label_zizhi2:setText(h["quality"])a.label_lv:setText(a.arm["reinforce_level"])a.label_lvAfter2:setText(a.arm[
"reinforce_level"])local j if a.arm.purpleGold_rank+1>=g.mainData.userdata.currentConfig["spirit_purpleGold_num"]then a.
imageGiftTitle2:setVisible(true)a.labelGiftName2:setVisible(true)a.labelGiftDes2:setVisible(true)a:setGift(a.labelGiftName2,a
.labelGiftDes2,a.arm.dbItem.purpleGold_gift)j=SpiritUtil.calculateAttr(g.itemFactory:getRecord(a.arm["dbItem"][
"after_purpleGold"]),a.arm.reinforce_level,a.arm.progress_level,a.arm.gold_rank,g.mainData.userdata.currentConfig[
"spirit_purpleGold_num"])else a.imageGiftTitle2:setVisible(false)a.labelGiftName2:setVisible(false)a.labelGiftDes2:
setVisible(false)j=SpiritUtil.calculateAttr(g.itemFactory:getRecord(a.arm["dbItem"]["id"]),a.arm.reinforce_level,a.arm.
progress_level,a.arm.gold_rank,a.arm.purpleGold_rank+1)end a.afterAttr=j for k=1,4 do if j[k]then a["label_name_attrAfter"..k
]:setText(g.databaseManager.affixReader:getRowById(j[k][1])["display_name"]..":")a["label_attrAfter_num"..k]:setText(j[k][2])
else a["label_name_attrAfter"..k]:setVisible(false)a["label_attrAfter_num"..k]:setVisible(false)end end end function
createEventTable(a)local b={}b["Button_toRed"]=function()a:onButtonToPurpleGold()end b["Button_exit"]=function()a:
onButtonExit()end b["Panel_touch"]=function()a:onPanelTouch()end b["Panel_icon1"]=function()a:onPanelIcon(1)end b[
"Panel_icon2"]=function()a:onPanelIcon(2)end b["Panel_icon3"]=function()a:onPanelIcon(3)end b["Panel_icon4"]=function()a:
onPanelIcon(4)end return b end _B(_M,"createTabSound",5221)function onPanelIcon(a,b)local c=SpiritUtil.
calculateCostByPurpleGoldRank(a.arm.purpleGold_rank+1,a.arm["dbItem"])local d=c[b]if(d)then g.moduleManager.open(g.
panelNameConst.bagGuidePanel,{type="item",data=d[1]})end end function onPanelTouch(a)g.moduleManager.open(g.panelNameConst.
spiritPopPanel,{tid=a.arm["dbItem"]["after_purpleGold"]or a.arm["dbItem"]["id"]})end _B(_M,"addArmBg",6736)function
addArmature(a,b,c)local d=g.itemFactory:getRecord(b)local e=g.itemFactory:getRecord(c)for f=1,4 do if a["eff"..f]then a["eff"
..f]:getAnimation():stop()a["eff"..f]:removeFromParentAndCleanup(true)end end if d.quality>=9 then a.eff1=UIEffectUtil:
playArmature("zhanhun_zijinTX_bg_down",nil,ccp(0,0),0,a.panelEffect1)a.eff2=UIEffectUtil:playArmature("zhanhun_zijinTX_bg_up"
,nil,ccp(0,0),0,a.panelEffect1)else a.eff1=UIEffectUtil:playArmature("zhanhun_anjinTX_bg_down",nil,ccp(0,0),0,a.panelEffect1)
a.eff2=UIEffectUtil:playArmature("zhanhun_anjinTX_bg_up",nil,ccp(0,0),0,a.panelEffect1)end if e.quality>=9 then a.eff3=
UIEffectUtil:playArmature("zhanhun_zijinTX_bg_down",nil,ccp(0,0),0,a.panelEffect2)a.eff4=UIEffectUtil:playArmature(
"zhanhun_zijinTX_bg_up",nil,ccp(0,0),0,a.panelEffect2)else a.eff3=UIEffectUtil:playArmature("zhanhun_anjinTX_bg_down",nil,
ccp(0,0),0,a.panelEffect2)a.eff4=UIEffectUtil:playArmature("zhanhun_anjinTX_bg_up",nil,ccp(0,0),0,a.panelEffect2)end end _B(
_M,"setGift",4416)function addMaterial(a)local b=SpiritUtil.calculateCostByPurpleGoldRank(a.arm.purpleGold_rank+1,a.arm[
"dbItem"])for c=1,4 do local d=b[c]if d then a["panel_icon"..c]:setVisible(true)local e=g.itemFactory:getRecord(d[1])a["slot"
..c]:addContent(d[1])local f local h=g.itemFactory:getItemTypeByTid(d[1])if g.itemConsts.ITEM_TYPE_SPIRIT==h then f=a.proxy:
getSpiritMaterialNum(d[1],a.arm,true)else f=g.mainData.bagData:getNumByTempId(d[1])end a[string.format("label_icon%s_name",c)
]:setText(e["name"])a[string.format("label_icon%s_num",c)]:setText(string.format("%s/%s",f,d[2]))local i=f<d[2]if(i)then a[
string.format("label_icon%s_num",c)]:setColor(ccc3(0xdc,0x37,0x37))else a[string.format("label_icon%s_num",c)]:setColor(ccc3(
0xff,0xf8,0xd0))end else a["panel_icon"..c]:setVisible(false)end end if a.arm.purpleGold_rank>=g.mainData.userdata.
currentConfig["spirit_purpleGold_num"]then a.button_toRed:setVisible(false)a.label_cost_num:setVisible(false)return end a.
label_cost_num:setText(a.arm["dbItem"]["purpleGold_cost_coin"])local j=g.mainData.userdata.copper<a.arm["dbItem"][
"purpleGold_cost_coin"]if(j)then a.label_cost_num:setColor(ccc3(0xdc,0x37,0x37))else a.label_cost_num:setColor(ccc3(0xff,0xf8
,0xd0))end end _B(_M,"onButtonExit",143)function onButtonToPurpleGold(a)local b=function()local b if a.arm.dbItem.quality==9
then b=a.arm.dbItem.purpleGold_gift end g.moduleManager.open(g.panelNameConst.spiritToRedOkPanel,{arm=a.arm,id_before=a.
id_before,attrs={before=a.beforeAttr,after=a.afterAttr},gift=b,callback=function(...)end})a:initData()end a.proxy:
sendToPurpleGold(a.arm,b)end function getName(a)return g.panelNameConst.spiritPurpleGoldPanel end end)_R(
"game/modules/armPurpleGold/TreasurePurpleGoldChangeRoutePanel",function(...)module(...,_SU"BasePanel",_PS)ArmPurpleGoldConst
=_RM"armPurpleGold.ArmPurpleGoldConst"_B(_M,"ctor",5480,"initLayout",6488,"createEventTable",4189,"onConfirm",1776,
"createTabSound",3341,"getName",494,"dispose",224)function initDes(a)if not a.route then return end local b=a.arm.type==5 and
"MA"or"YIN"if a.arm.route>0 then local c=lang("translate_2821")local d=ArmPurpleGoldConst["NAME_"..b.."_ROUTE_"..a.arm.route]
local e=ArmPurpleGoldConst["NAME_"..b.."_ROUTE_"..a.route]a.labelDes:setText(string.format(c,d,e))local f=a.arm.dbItem.
equip_transfer_cost[1][2]a.labelGold:setText(f)a.panelCost:setVisible(true)else local g=lang("translate_2822")local h=
ArmPurpleGoldConst["NAME_"..b.."_ROUTE_"..a.route]a.labelDes:setText(string.format(g,h))a.panelCost:setVisible(false)end end
end)_R("game/modules/armPurpleGold/TreasurePurpleGoldGiftDesPanel",function(...)module(...,_SU"BasePanel",_PS)
ArmPurpleGoldConst=_RM"armPurpleGold.ArmPurpleGoldConst"_B(_M,"ctor",5681,"initLayout",6360,"getName",495,"dispose",224,
"initGift",4180)end)_R("game/modules/armPurpleGold/TreasurePurpleGoldPanel",function(...)module(...,_SM
"armPurpleGold.AwakePurpleGoldPanel",_PS)arm=nil ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"BaseItemBigIcon=_RS
"itemIcon.BaseItemBigIcon"ArmPurpleGoldUtil=_RM"armPurpleGold.ArmPurpleGoldUtil"HeroProgressItemSlot=_RM
"heroFormation.component.HeroProgressItemSlot"ArmPurpleGoldProxy=_RM"armPurpleGold.ArmPurpleGoldProxy"ArmSucessEffectUtil=_RM
"arm.ArmSucessEffectUtil"FormationTipUtil=_RM"heroFormation.FormationTipUtil"UIEffectUtil=_RU"UIEffectUtil"
HeroPurpleGoldJieItem=_RM"heroPurpleGold.HeroPurpleGoldJieItem"ArmPurpleGoldConst=_RM"armPurpleGold.ArmPurpleGoldConst"
is_level_up=nil select_level=nil _configNumKey="treasure_purpleGold_number"_upReaderKey="treasurePurpleGoldUpReader"
_moraleLangKey="translate_2875"_condPrereqLangKey="translate_2923"_hideCopperWhenCannotUp=true _sendUpMethod=
"sendTreasureToPurpleGold"_routePanelNameKey="treasurePurpleGoldRoutePanel"function getJsonName(a)return
"UI_treasure_purpleGold_main"end function getName(a)return g.panelNameConst.treasurePurpleGoldPanel end function updateRoute(
a)local b=a.arm.route local c=a.arm.type==5 and"MA"or"YIN"local d=string.format("%streasure_purpleGold/%s.png",g.resPathConst
.UiSource,a.ArmPurpleGoldConst["IMG_"..c.."_ROUTE_"..b])a.imgType:loadTexture(d)end function _checkExtraUpLimit(a)local b=g.
databaseManager.treasurePurpleGoldUpReader local c=b:getRowById(a.arm.purpleGold_level_attr_index+1).progress_level if a.arm.
progress_level<c then a:setCanPurpleGoldUp(false)a.label_gold_condition:setText(string.format(lang("translate_2922"),c))
return false end return true end function _resolveMaterialsSpec(a,b)local c=g.databaseManager.treasurePurpleGoldUpReader:
getRowById(b)local d=(a.arm.type==5)and c["cost1_ma"]or c["cost1_yin"]local e,f if d and d[1]and d[1][1]==g.priceTypeConst.
ITEM then e,f=d[1][2],d[1][3]end local h=c["cost2"]local i,j if h and h[1]then i,j=h[1][2],h[1][3]end return e,f,i,j,c["coin"
]end end)_R("game/modules/armPurpleGold/TreasurePurpleGoldRoutePanel",function(...)module(...,_SM
"armPurpleGold.AwakePurpleGoldRoutePanel",_PS)ArmPurpleGoldConst=_RM"armPurpleGold.ArmPurpleGoldConst"_B(_M,"ctor",1528)
function initLayout(a)a.panel=g.baseJsonUI:new("UI_treasure_purpleGold_select")a:addWidget(a.panel)a.panelEffect=a.panel:
getUIByName("Panel_effect")a._lb_heroname=a.panel:getUIByName("Label_jeweldes")a._lb_class=a.panel:getUIByName(
"Label_jewellevel")for b=1,3 do a["icon1"..b]=a.panel:getUIByName("Image_attack"..b)a["icon2"..b]=a.panel:getUIByName(
"Image_defend"..b)a["icon3"..b]=a.panel:getUIByName("Image_common"..b)a["label1"..b]=a.panel:getUIByName("Label_attack_level"
..b)a["label2"..b]=a.panel:getUIByName("Label_defend_level"..b)a["label3"..b]=a.panel:getUIByName("Label_common_level"..b)end
a.iconName1=a.panel:getUIByName("Image_attack")a.iconName2=a.panel:getUIByName("Image_defend")a.iconName3=a.panel:
getUIByName("Image_common")a["line11"]=a.panel:getUIByName("Image_light_line0")a["line21"]=a.panel:getUIByName(
"Image_light_line0_2")a["line31"]=a.panel:getUIByName("Image_light_line0_1")for c=1,3 do a["btnRoute"..c]=a.panel:
getUIByName("Button_type_"..c)a["btnRoute"..c]:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a["line"..c.."2"]=a.panel:
getUIByName("Image_light_line"..c)a["line"..c.."3"]=a.panel:getUIByName("Image_light_line"..c.."_0")a["imgSelect"..c]=a.panel
:getUIByName("Image_select"..c)end a._lb_heroname:setText(a.arm["dbItem"]["name"])g.util.addLabelStroke(a._lb_heroname,ccc3(0
,0,0))g.util.addLabelStroke(a._lb_class,ccc3(0,0,0))a._lb_class:setText(string.format(lang("translate_2823"),a.arm["dbItem"][
"item_class"]))local d=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem["quality"]))a._lb_heroname:setColor(d)a.
panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())end _B(_M,"createEventTable",6756)
function onIcon(a,b)local c=(b-1)%3+1 local d=(b-c)/3+1 local e=ccp(a["icon"..d..c]:getPosition())local f=a.arm.dbItem local
h=f["purpleGold_gift"..d][c][2]g.moduleManager.open(g.panelNameConst.treasurePurpleGoldGiftDesPanel,{e,h,c})end function
onBtn(a,b)if b==a.arm.route then g.moduleManager.open(g.panelNameConst.treasurePurpleGoldPanel,{a.arm,a.cb})a:close()elseif a
.arm.route and a.arm.route>0 then g.moduleManager.open(g.panelNameConst.treasurePurpleGoldChangeRoutePanel,{a.arm,b,function(
)a.proxy:treasureChangeRoute(a.arm,b,function()g.moduleManager.open(g.panelNameConst.treasurePurpleGoldPanel,{a.arm,a.cb})
AudioEngine.playEffectByID(428)a:close()end)end})else g.moduleManager.open(g.panelNameConst.
treasurePurpleGoldChangeRoutePanel,{a.arm,b,function()a.proxy:treasureChooseRoute(a.arm,b,function()g.moduleManager.open(g.
panelNameConst.treasurePurpleGoldPanel,{a.arm,a.cb})a:close()end)end})end end function initRoutes(a)local b=a.arm.route local
c=g.mainData.userdata.currentConfig["treasure_purpleGold_number"]local d=g.mainData.userdata.currentConfig[
"treasure_purpleGold_typeNum"]local e=a.arm.type==5 and"MA"or"YIN"for f=1,d do local h=string.format(
"%streasure_purpleGold/%s.png",g.resPathConst.UiSource,ArmPurpleGoldConst["IMG_"..e.."_ROUTE_"..f])a["iconName"..f]:
loadTexture(h)for i=1,3 do local j=a.arm.dbItem["purpleGold_gift_icon"..f][i]a["icon"..f..i]:loadTexture(string.format(
"%streasure_purpleGold/%s.png",g.resPathConst.UiSource,j))end if b==f then a["btnRoute"..f]:setTitleText(lang("ui_3611"))a[
"imgSelect"..f]:setVisible(true)local k,l=a.arm:getPurpleGoldRankAndLevel()for m=1,c[1]do a["label"..f..m]:setVisible(true)if
m<=k then g.util:shader(a["icon"..f..m],0,true)a["label"..f..m]:setText(string.format("Lv%s/%s",c[2],c[2]))a["line"..f..m]:
setVisible(true)else g.util:shader(a["icon"..f..m],1,true)if m==k+1 then a["label"..f..m]:setText(string.format("Lv%s/%s",l,c
[2]))a["line"..f..m]:setVisible(true)else a["label"..f..m]:setText(string.format("Lv%s/%s",0,c[2]))a["line"..f..m]:
setVisible(false)end end end else a["btnRoute"..f]:setTitleText(lang("ui_577"))a["imgSelect"..f]:setVisible(false)for n=1,c[1
]do g.util:shader(a["icon"..f..n],1,true)a["label"..f..n]:setVisible(false)a["line"..f..n]:setVisible(false)end end end end
_B(_M,"createTabSound",5891)function getName(a)return g.panelNameConst.treasurePurpleGoldRoutePanel end _B(_M,"dispose",224)
end)_R("game/modules/armPurpleGold/component/ArmPurpleGoldAttrItemAttr",function(...)module(...,_SU"BaseUI",_PS)
ArmPurpleGoldUtil=_RM"armPurpleGold.ArmPurpleGoldUtil"_B(_M,"ctor",152,"initLayout",3896)function setData(a,b)local c=a.panel
:getSize()a.data=b a.panel:getUIByName("Label_layer_before"):setText(string.format(lang("translate_1776"),b["rank"]-1))a.
panel:getUIByName("Label_layer_after"):setText(string.format(lang("translate_1776"),b["rank"]))local d,e=ArmPurpleGoldUtil:
getAttr(b.arm,b["rank"]-1,0)local f=ArmPurpleGoldUtil:getAttr(b.arm,b["rank"],0)for h=1,5 do local i=f[h]local j=a.panel:
getUIByName("Image_jiantou"..h+2)local k=a.panel:getUIByName("Label_attr_name"..h)local l=a.panel:getUIByName(
"Label_attr_before"..h)local m=a.panel:getUIByName("Label_attr_after"..h)if i then local n=i[1]local o=i[2]local p if n==
9999999 then p=lang("ui_3583")else p=g.databaseManager.affixReader:getName(n)end k:setText(p)l:setText(e[n]or 0)m:setText(o)j
:setVisible(true)else k:setText("")l:setText("")m:setText("")j:setVisible(false)end end end _B(_M,"createInstance",239)end
)_R("game/modules/armPurpleGold/component/ArmPurpleGoldAttrItemCost",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152
,"initLayout",7260)function setData(a,b)local c=a.panel:getSize()a.data=b a.rank=b.rank-1 a.arm=b.arm local d=a.arm.dbItem[
"purpleGold_cost_item"][1][1]local e=a.arm.dbItem["purpleGold_cost_num"]local f=a.arm.dbItem["purpleGold_cost_item"][1][2]
local h=a.arm.dbItem["purpleGold_cost_num"]for i=1,8 do local j=a.rank if i==8 then j=j+1 end a["_lblLevel"..i]:setText(
string.format(lang("translate_2457"),j,i%8))a["_lblItemName"..i]:setText(g.itemFactory:getRecord(d).name)a["_lblNum"..i]:
setText("×"..e[a.rank*8+i][1])end a["_lblItemName9"]:setText(g.itemFactory:getRecord(f).name)a["_lblNum9"]:setText("×"..h[a
.rank*8+8][2])end _B(_M,"createInstance",239)end)_R("game/modules/armPurpleGold/component/ArmPurpleGoldAttrItemGift",function
(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152,"initLayout",4914,"setData",8209,"_creatLabelName",4894,"_creatLabelDes",
6129,"createInstance",239)end)_R("game/modules/armPurpleGold/component/ArmPurpleGoldSuitTipsAttrItem",function(...)module(...
,_SU"BaseUI",_PS)BaseItemIcon=_RS"itemIcon.BaseItemIcon"_labelHeight=30 _titleHeight=30 _bottomHeight=0 _B(_M,
"createInstance",199,"ctor",1013)function init(a)a.panel=g.baseJsonUI:new("UI_arm_purpleGold_suit")a.panel_title=a.panel:
getUIByName("Panel_4")a:addChild(a.panel)end _B(_M,"setDataTips",8379,"setDataPreview",8399,"setDataInfo",8382)end)_R(
"game/modules/armPurpleGold/component/ArmPurpleGoldSuitTipsSkillItem",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",
152)function initLayout(a)a.panel=g.baseJsonUI:new("UI_arm_purpleGold_activate_cell")a:addChild(a.panel)a:setSize(a.panel:
getSize())a.icon=a.panel:getUIByName("Image_skillicon")a.imageIconFrame=a.panel:getUIByName("Image_purpleGoldsuit_bg")a.
imageIconFrame:ignoreContentAdaptWithSize(false)a.name=a.panel:getUIByName("Label_skill_name")a.des=a.panel:getUIByName(
"Label_skill_des")a.imageInActivated=a.panel:getUIByName("Image_skill_dark")a.imageActivated=a.panel:getUIByName(
"Image_skill_light")a.imageIconFrame:loadTexture(string.format("gameImage/frame/frame_%s.png",9))a.imageIconFrame:setSize(
CCSize(82,82))end function setData(a,b)a.record=b.record a.isActivated=b.isActivated a.suitNum=b.suitNum a.icon:loadTexture(
string.format("%s%s.png",g.resPathConst.Icon,a.record.icon))a.icon:ignoreContentAdaptWithSize(false)a.icon:setSize(CCSize(80,
80))local c=a.record.name if a.suitNum then c=c..lang("translate_2846")..a.suitNum..lang("translate_2847")end a.name:setText(
c)a.des:setText(a.record.des)if a.isActivated==nil then a.name:setColor(ccc3(0x2f,0xf1,0x35))a.des:setColor(ccc3(0x2f,0xf1,
0x35))a.imageInActivated:setVisible(false)a.imageActivated:setVisible(false)elseif a.isActivated then a.name:setColor(ccc3(
0x2f,0xf1,0x35))a.des:setColor(ccc3(0x2f,0xf1,0x35))a.imageInActivated:setVisible(false)a.imageActivated:setVisible(true)else
a.name:setColor(ccc3(0xec,0xd7,0xb7))a.des:setColor(ccc3(0xec,0xd7,0xb7))a.imageInActivated:setVisible(true)a.imageActivated:
setVisible(false)end end _B(_M,"createInstance",239)end)_R("game/modules/armPurpleGold/component/JewelPurpleGoldAttrItemCost"
,function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152,"initLayout",7260)function setData(a,b)local c=a.panel:getSize()a.
data=b a.rank=b.rank-1 for d=1,8 do local e=g.databaseManager.awakePurpleGoldUpReader:getRowById(a.rank*8+d)local f=a.rank if
d==8 then f=f+1 end a["_lblLevel"..d]:setText(string.format(lang("translate_2457"),f,d%8))a["_lblItemName"..d]:setText(g.
itemFactory:getRecord(e.cost1[1][2]).name)a["_lblNum"..d]:setText("×"..e.cost1[1][3])end local h=g.databaseManager.
awakePurpleGoldUpReader:getRowById(a.rank*8+8)a["_lblItemName9"]:setText(g.itemFactory:getRecord(h.cost2[1][2]).name)a[
"_lblNum9"]:setText("×"..h.cost2[1][3])end _B(_M,"createInstance",239)end)_R(
"game/modules/armPurpleGold/component/PetPurpleGoldAttrItemCost",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152)
function initLayout(a)a.panel=g.baseJsonUI:new("UI_pet_purpleGold_attr2")a:addChild(a.panel)a:setSize(a.panel:getSize())for b
=1,8 do a["_lblLevel"..b]=a.panel:getUIByName("Label_attr_name"..b)a["_lblItemName"..b]=a.panel:getUIByName(
"Label_attr_before"..b)a["_lblNum"..b]=a.panel:getUIByName("Label_attr_after"..b)end a._lblItemName9=a.panel:getUIByName(
"Label_attr_before9")a._lblNum9=a.panel:getUIByName("Label_attr_afte9")end function setData(a,b)local c=a.panel:getSize()a.
data=b a.rank=b.rank-1 a.arm=b.arm local d=a.arm.dbItem["purpleGold_cost_item1"]local e=a.arm.dbItem["purpleGold_cost_num1"]
local f=a.arm.dbItem["purpleGold_cost_item2"]local h=a.arm.dbItem["purpleGold_cost_num2"]for i=1,8 do local j=a.rank if i==8
then j=j+1 end a["_lblLevel"..i]:setText(string.format(lang("translate_2457"),j,i%8))a["_lblItemName"..i]:setText(g.
itemFactory:getRecord(d).name)a["_lblNum"..i]:setText("×"..e[a.rank*8+i])end a["_lblItemName9"]:setText(g.itemFactory:
getRecord(f[a.rank+1]).name)a["_lblNum9"]:setText("×"..h[a.rank+1])end _B(_M,"createInstance",239)end)_R(
"game/modules/armPurpleGold/component/PetPurpleGoldAttrItemGift",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152)
function initLayout(a)a.panel=g.baseJsonUI:new("UI_pet_purpleGold_gift")a:addChild(a.panel)a.titlePanel=a.panel:getUIByName(
"Panel_4")a._container=a.panel:getUIByName("Panel_container")end _B(_M,"setData",8209,"_creatLabelName",4894,"_creatLabelDes"
,6129,"createInstance",239)end)_R("game/modules/armPurpleGold/component/PetPurpleGoldItemSkill",function(...)module(...,_SU
"BaseUI",_PS)PetGoldItemSkillItem=_RM"armPurpleGold.component.PetPurpleGoldItemSkillItem"_B(_M,"ctor",152)function
initLayout(a)a.panel=g.baseJsonUI:new("UI_pet_purpleGold_zijin_skill_title")a:addChild(a.panel)a:setSize(a.panel:getSize())a.
titlePanel=a.panel:getUIByName("Panel_4")a._container=a.panel:getUIByName("Panel_container")end _B(_M,"createInstance",239,
"setData",1265,"addSkillItem",7527,"update",2)end)_A("game/modules/armPurpleGold/component/PetPurpleGoldItemSkillItem",
"game/modules/armDarkGold/component/PetDarkGoldItemSkillItem")_R(
"game/modules/armPurpleGold/component/SpiritPurpleGoldAttrItem",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152,
"initLayout",4914)function setData(a,b,c)local d=0 local e=30 local f=g.mainData.userdata.currentConfig[
"spirit_purpleGold_num"]local h=nil local i=nil local j=b.dbItem local k={}for l=1,f do local m=function(a)return g.
databaseManager.affixReader:getRowById(a)["display_name"]end if j["purpleGold_add"..l]and j["purpleGold_per_add"..l]then
local n=""for o=1,#j["purpleGold_add"..l]do n=n..string.format("%s+%s，%s+%s%%。",m(j["purpleGold_add"..l][o][1]),j[
"purpleGold_add"..l][o][2],m(j["purpleGold_per_add"..l][o][1]),j["purpleGold_per_add"..l][o][2]/100)end table.insert(k,{l,n})
end end table.insert(k,{f,lang("translate_2550")..g.databaseManager.herogiftReader:getRowById(j.purpleGold_gift).des})for p=c
or f,1,-1 do local q=k[p]local r,s=q[1],q[2]if c and c>=r then h=ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))i=
"42cd46"else h=ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe))i="bebebe"end local t if c and c>=r then t=string.format(
"<tp=1,c=%s,fs=22,>%s@|",i,s)else t=string.format(lang("translate_4475"),r,i,s)end if c==nil or c>=r then local u=a:
_creatLabelDes(t)a._container:addChild(u)d=d+u:getTextHeight()+7 u:setPosition(ccp(e,d))end end d=d+3 a.titlePanel:
setPositionY(d)local v=10 a:setSize(CCSize(a.panel:getSize().width,d+a.titlePanel:getSize().height+v))end _B(_M,
"_creatLabelName",4894,"_creatLabelDes",6130,"createInstance",239)end)_R(
"game/modules/armPurpleGold/component/TreasurePurpleGoldAttrItemCost",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",
152,"initLayout",7260)function setData(a,b)local c=a.panel:getSize()a.data=b a.rank=b.rank-1 for d=1,8 do local e=g.
databaseManager.treasurePurpleGoldUpReader:getRowById(a.rank*8+d)local f=a.rank if d==8 then f=f+1 end a["_lblLevel"..d]:
setText(string.format(lang("translate_2457"),f,d%8))if a.data.arm.type==5 then cost1=e["cost1_ma"]else cost1=e["cost1_yin"]
end a["_lblItemName"..d]:setText(g.itemFactory:getRecord(cost1[1][2]).name)a["_lblNum"..d]:setText("×"..cost1[1][3])end
local h=g.databaseManager.treasurePurpleGoldUpReader:getRowById(a.rank*8+8)a["_lblItemName9"]:setText(g.itemFactory:
getRecord(h.cost2[1][2]).name)a["_lblNum9"]:setText("×"..h.cost2[1][3])end _B(_M,"createInstance",239)end)

_R("game/modules/armPurpleGold/ArmPurpleGoldSuitPreviewPanel",function(...)
module( ... , seeall("ui.BasePanel") , package.seeall)
ArmPurpleGoldSuitTipsSkillItem = require("game.modules.armPurpleGold.component.ArmPurpleGoldSuitTipsSkillItem")
ArmPurpleGoldSuitTipsAttrItem = require("game.modules.armPurpleGold.component.ArmPurpleGoldSuitTipsAttrItem")
function ctor(self, options,args)
super.ctor(self, options,args) if type(args)~="table"or not args.arm then if self.abortCtor then self:abortCtor()else self._closedDuringCtor=true end return end
self.arm = args.arm
self:initLayout()
self:setOutSideClose(true)
self:initData()
end
function initLayout(self)
self.panel = g.baseJsonUI:new("UI_arm_purpleGold_suit_preview")
self:addWidget(self.panel)
self.listView = self.panel:getUIByName("ListView_display")
end
function initData(self)
local purpleGoldRecord = g.itemFactory:getRecord(self.arm.dbItem.after_purpleGold or self.arm.dbItem.id)
local formationArms = {}
if self.arm.formationPos then
local armInfo = g.mainData.heroFormationData:getArmInfo(self.arm.formationPos)
for i = 1,4 do
local arm = armInfo:getArm(i)
if arm then
table.insert(formationArms,{dbItem=arm.dbItem})
end
end
end
local suitSkill = purpleGoldRecord.purpleGoldsuit_skill_id
local suitAttr = purpleGoldRecord.purpleGoldsuit_base_id
local suitSkillNum = 0
local suitAttrNum = 0
for k,v in ipairs(formationArms)do
if v.dbItem.purpleGoldsuit_skill_id==suitSkill and v.dbItem.quality>=9 then
suitSkillNum = suitSkillNum + 1
end
if v.dbItem.purpleGoldsuit_base_id==suitAttr and v.dbItem.quality>=9 then
suitAttrNum = suitAttrNum + 1
end
end
local record = g.databaseManager.suitReader:getRowById(suitSkill)
local lock = record.lock_num
local item = g.baseJsonUI:new("UI_arm_purpleGold_skill")
self.listView:pushBackCustomItem(item)
for k,v in ipairs(lock)do
for kk,vv in ipairs(record["super_herogift"..k])do
local item = ArmPurpleGoldSuitTipsSkillItem:new()
item:setData({record=g.databaseManager.herogiftReader:getRowById(vv),isActivated = suitSkillNum >= v,suitNum = v})
self.listView:pushBackCustomItem(item)
end
end
local record = g.databaseManager.suitReader:getRowById(suitAttr)
local lock = record.lock_num
local attrs = {}
for k,v in ipairs(lock)do
attrs[v] = {record["astAttr"..k],record["super_astAttr"..k]}
end
item = ArmPurpleGoldSuitTipsAttrItem:new()
item:setDataPreview(attrs,suitAttrNum,suitAttr)
self.listView:pushBackCustomItem(item)
end
function getName(self)
return g.panelNameConst.armPurpleGoldSuitPreviewPanel
end
end)
