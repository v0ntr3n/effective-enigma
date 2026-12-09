local _P=require("packs.init")local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=
_P.su local _SC=_P.sc local _RM=_P.rm local _RT=_P.rt local _RC=_P.rc local _RU=_P.ru _R(
"game/game_TM/modules_TM/armPurpleGold/ArmPurpleGoldConst",function(...)module(...,const)NAME_ROUTE_1=lang("translate_2824")
NAME_ROUTE_2=lang("translate_2825")NAME_ROUTE_3=lang("translate_2826")NAME_ROUTE_PET_1=lang("translate_3150")NAME_ROUTE_PET_2
=lang("translate_3151")NAME_ROUTE_PET_3=lang("translate_3152")IMG_ROUTE_1="purpleGold_jewelgong"IMG_ROUTE_2=
"purpleGold_jewelfang"IMG_ROUTE_3="purpleGold_jeweltong"IMG_PET_ROUTE_1="purpleGold_petgong"IMG_PET_ROUTE_2=
"purpleGold_petfang"IMG_PET_ROUTE_3="purpleGold_pettong"ICON_ROUTE_1="purpleGold_jewelgong_icon"ICON_ROUTE_2=
"purpleGold_jewelfang_icon"ICON_ROUTE_3="purpleGold_jeweltong_icon"NAME_MA_ROUTE_1=lang("translate_2915")NAME_MA_ROUTE_2=
lang("translate_2916")NAME_MA_ROUTE_3=lang("translate_2917")NAME_YIN_ROUTE_1=lang("translate_2918")NAME_YIN_ROUTE_2=lang(
"ui_2914")NAME_YIN_ROUTE_3=lang("translate_2919")IMG_MA_ROUTE_1="purpleGold_horsegift_gongword"IMG_MA_ROUTE_2=
"purpleGold_horsegift_fangword"IMG_MA_ROUTE_3="purpleGold_horsegift_fuword"IMG_YIN_ROUTE_1="purpleGold_yingift_gongword"
IMG_YIN_ROUTE_2="purpleGold_yingift_fangword"IMG_YIN_ROUTE_3="purpleGold_yingift_fuword"ICON_MA_ROUTE_1=
"purpleGold_jewelgong_icon"ICON_MA_ROUTE_2="purpleGold_jewelfang_icon"ICON_MA_ROUTE_3="purpleGold_jeweltong_icon"
ICON_YIN_ROUTE_1="purpleGold_jewelgong_icon"ICON_YIN_ROUTE_2="purpleGold_jewelfang_icon"ICON_YIN_ROUTE_3=
"purpleGold_jeweltong_icon"IMG_BROCHURE_ROUTE_1="purpleGold_brochuregong"IMG_BROCHURE_ROUTE_2="purpleGold_brochurefang"
IMG_BROCHURE_ROUTE_3="purpleGold_brochuretong"NAME_BROCHURE_ROUTE_1=lang("translate_3020")NAME_BROCHURE_ROUTE_2=lang(
"translate_3021")NAME_BROCHURE_ROUTE_3=lang("translate_3022")IMG_GOD_ANIMAL_ROUTE_1="gongji"IMG_GOD_ANIMAL_ROUTE_2="fangyu"
IMG_GOD_ANIMAL_ROUTE_3="tongyong"NAME_GOD_ANIMAL_ROUTE_1=lang("translate_3100")NAME_GOD_ANIMAL_ROUTE_2=lang("translate_3101")
NAME_GOD_ANIMAL_ROUTE_3=lang("translate_3102")end)_R("game/game_TM/modules_TM/armPurpleGold/ArmPurpleGoldNewArmPanel",
function(...)module(...,_SM"armPurpleGold.ArmPurpleGoldNewArmPanel",_PS)super=super.super ArmPurpleGoldAttrItemGift=_RT
"armPurpleGold.component.ArmPurpleGoldAttrItemGift"ArmDarkGoldAttrItemGift=_RT"armDarkGold.component.ArmDarkGoldAttrItemGift"
ArmGoldAttrItemGift=_RT"armGold.component.ArmGoldAttrItemGift"ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"
BaseItemBigIcon=require("game.game_TM.struct_TM.itemIcon.BaseItemBigIcon")ArmJiBanPanel=_RU
"itemsTipsUI.arm.components.ArmJiBanPanel"PetGoldItemSkill=_RT"armPurpleGold.component.PetPurpleGoldItemSkill"TemplateItem=
require("game.game_TM.struct_TM.item.TemplateItem")ArmPurpleGoldSuitTipsSkillItem=_RT
"armPurpleGold.component.ArmPurpleGoldSuitTipsSkillItem"ArmPurpleGoldSuitTipsAttrItem=_RT
"armPurpleGold.component.ArmPurpleGoldSuitTipsAttrItem"_BT(_M,"initLayout",8436)_B(_M,"addArmIcon",6581)function
addPurpleGoldSuit(a)local b=g.itemFactory_TM:getRecord(a.arm.dbItem.after_purpleGold or a.arm.dbItem.id)local c=b.
purpleGoldsuit_skill_id local d=b.purpleGoldsuit_base_id local e=4 local f=4 local h=g.databaseManager.suitReader:getRowById(
c)local i=h.lock_num local j=g.baseJsonUI:new("UI_arm_purpleGold_skill")a.listView:pushBackCustomItem(j)for k,l in ipairs(i)
do for m,n in ipairs(h["super_herogift"..k])do local o=ArmPurpleGoldSuitTipsSkillItem:new()o:setData({record=g.
databaseManager.herogiftReader:getRowById(n),suitNum=l})a.listView:pushBackCustomItem(o)end end local p=g.databaseManager.
suitReader:getRowById(d)local q=p.lock_num local r={}for s,t in ipairs(q)do r[t]={p["astAttr"..s],p["super_astAttr"..s]}end j
=ArmPurpleGoldSuitTipsAttrItem:new()j:setDataInfo(r,f,d)a.listView:pushBackCustomItem(j)end _BT(_M,"initArmAttr",8403,
"getSuitAttr",7222)_BT(_M,"getName",344)end)_R("game/game_TM/modules_TM/armPurpleGold/ArmPurpleGoldOkPanel",function(...
)module(...,seeall"game.game_TM.modules_TM.armRed.ArmToRedOkPanel",_PS)ArmConst=_RC"ArmConst"ArmRedProxy=_RT
"armRed.ArmRedProxy"jinengjiesuoTX="common/jinengjiesuoTX"_B(_M,"loadRes",2420,"removeRes",2423,"parseArgs",5326)function
updateValue(a)if ArmConst.isTreasure(a.arm.type)then a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource
,"word/public_word_tupochenggong"))elseif ArmConst.isGodArm(a.arm.type)then a.title:loadTexture(string.format("%s%s.png",g.
resPathConst.PublicSource,"word/public_word_tupochenggong"))elseif ArmConst.isPet(a.arm.type)then a.title:loadTexture(string.
format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_tupochenggong"))else a.title:loadTexture(string.format(
"%s%s.png",g.resPathConst.PublicSource,"word/public_word_zijin2"))end local b if a.skill_id then skillId=a.skill_id a.
haveGift=true a.isSkill=true local c=g.databaseManager.skillPetReader:getRowById(skillId)a.iconQuality=ImageView:create()a.
iconQuality:ignoreContentAdaptWithSize(false)a.panel_skill:addChild(a.iconQuality)a._frame=g.util:getColorBgPathByQuality(c.
quality)a.iconQuality:loadTexture(a._frame)a.iconQuality:setSize(CCSize(80,80))a.iconQuality:setAnchorPoint(ccp(.5,.5))a.
iconQuality:setScale(0)a.imgSkill=ImageView:create()a.imgSkill:ignoreContentAdaptWithSize(false)a.imgSkill:loadTexture(string
.format("%s%s.png",g.resPathConst.Icon,c.icon))a.imgSkill:setSize(CCSize(80,80))a.iconQuality:addChild(a.imgSkill)a.imgSkill:
setAnchorPoint(ccp(.5,.5))a.label_unlock:setText" "a.label_des:setText" "a.des=nil if c.add_trigger_skill then local d=g.
databaseManager.skillReader:getRowById(c.add_trigger_skill)local e=a:getSkillDes(d,1)a.des=e else for f,h in ipairs(c.
attri_ids)do local i=g.databaseManager.affixReader:getName(h[1])local j=g.databaseManager.affixReader:getShowValue(h[1],h[2])
if a.des then a.des=string.format("%s,%s:+%s",a.des,i,j)else a.des=string.format("%s:+%s",i,j)end end end else local k=a.arm:
getPurpleGoldGift()if k then a.haveGift=true local l=g.databaseManager.herogiftReader:getRowById(k)a.label_unlock:setText(l.
name)a.label_des:setText" "a.des=l.des else a.haveGift=false a.panel_gift:setVisible(false)end end local m=a.arm.
purpleGold_rank a.labelName1:setColor(ccc3(0xff,0x8a,0x00))a.labelName2:setColor(ccc3(0xff,0x8a,0x00))local n=lang
"translate_2702"a.labelName1:setText(string.format(n,a.rank_before or(m-1)))a.labelName2:setText(string.format(n,m))a.
attr_add={}for o=1,4 do local p=a[string.format("label_attrName%s",o)]local q=a[string.format("label_attrBefore%s",o)]local r
=a[string.format("label_attrAfter%s",o)]local s=a[string.format("label_num%s",o)]local t=a[string.format("image_point%s",o)]
local u=a[string.format("image_add%s",o)]local v=a.attr_after[o]if v and v[1]<9999999 then local w=v[1]local x=g.
databaseManager.affixReader:getName(w)local y=a.attr_before[w]or 0 local z=v[2]p:setText(x)q:setText(y)r:setText(z)s:setText(
0)a.attr_add[o]=z-y t:setVisible(true)u:setVisible(true)else p:setText""q:setText""r:setText""s:setText""t:setVisible(false)u
:setVisible(false)end end end _B(_M,"getSkillDes",6091,"getSkillValue",4143,"playEffect",7469,"playSkillAction",7938)_BT(_M,
"getName",345)_B(_M,"close",2271)end)_R("game/game_TM/modules_TM/armPurpleGold/ArmPurpleGoldPanel",function(...)module(...,
_SM"armPurpleGold.ArmPurpleGoldPanel",_PS)ResourcesUI=_RT"uiModule.ResourcesFreeCombineUI"BaseItemBigIcon=require(
"game.game_TM.struct_TM.itemIcon.BaseItemBigIcon")ArmPurpleGoldUtil=_RT"armPurpleGold.ArmPurpleGoldUtil"HeroProgressItemSlot=
_RT"heroFormation.component.HeroProgressItemSlot"ArmPurpleGoldProxy=_RT"armPurpleGold.ArmPurpleGoldProxy"ArmSucessEffectUtil=
_RT"arm.ArmSucessEffectUtil"FormationTipUtil=_RT"heroFormation.FormationTipUtil"HeroPurpleGoldJieItem=_RT
"heroPurpleGold.HeroPurpleGoldJieItem"ArmPurpleGoldConst=_RT"armPurpleGold.ArmPurpleGoldConst"FormationProxy=_RT
"formation.FormationProxy"_showPurpleGoldMorale=false _B(_M,"initLayout",3183,"setCanPurpleGoldUp",2771,"createTabSound",2588
,"createEventTable",3088)function showUpPurpleGoldOkPanelQuick(a,b)local c={}c["arm"]=a.arm c["attr_before"]=a.
attrMap_before_temp c["attr_after"]=ArmPurpleGoldUtil:getAttr(a.arm,a.arm.purpleGold_rank,a.arm.purpleGold_level)c[
"rank_before"]=b c["id_before"]=a.arm["dbItem"]["before_purpleGold"]or a.arm["dbItem"]["id"]if a.arm.formationPos then c[
"callback"]=function()if a.arm:isPurpleGoldMax()then local b=require("game.game_TM.modules_TM.formation.FormationProxy"):ins(
)local c=a.arm.formationPos local d=b.currentArms b:getCurrentArms(c)local e,f=b:getPurpleGoldSuitAdd(d,b.currentArms)g.
moduleManager.open(g.panelNameConst.armPurpleGoldSuitTipsPanel,{attrAdd=e,skillAdd=f})end end end g.moduleManager.open(g.
panelNameConst.armPurpleGoldOkPanel,c)a:setCanOperate(true)end function onButtonPurpleGoldQuick(a)a.attrMap_before_temp=a.
attrMap_before a.attrMap_after_temp=a.attrMap_after a.rank_before=a.arm.purpleGold_rank local b=function(b)a:updateValue()a:
updateJieItem()a:updateLihuiSprite(b)a:updateMaterials()a:setCanOperate(a.isCanOperate)end local c=function()if a.arm.
purpleGold_level~=0 then a.select_level=a.arm["purpleGold_level"]+1 a:playUpLevelEffect(b)for c=a.rank_before+1,a.arm[
"purpleGold_rank"]do local d=a["panel_rank"..c]UIEffectUtil:playArmature("zijin_baoshiTX",nil,ccp(74,75),1,d,0,nil,nil,0.9)
end else a.select_level=a.arm["purpleGold_level"]+1 for e=a.rank_before+1,a.arm["purpleGold_rank"]-1 do local f=a[
"panel_rank"..e]UIEffectUtil:playArmature("zijin_baoshiTX",nil,ccp(74,75),1,f,0,nil,nil,0.9)end for g=1,3 do local h=a.arm.
purpleGold_rank-1 if h<g then a["image_rank"..g]:setOpacity(0)else a["image_rank"..g]:setOpacity(255)end a["item_jie"..g]:
setVisible(h==g-1)a["image_rankBg"..g]:setOpacity(h<g-1 and 255 or 0)a["image_rankBg2"..g]:setVisible(h>=g)a["image_rankBg3"
..g]:setVisible(h==g-1)end a:playUpRankEffect(function()a:showUpPurpleGoldOkPanelQuick(a.rank_before)a:updateSuitSkillStar(
)b(true)end)end end if a._proxy:sendArmToPurpleGoldQuick(a.arm,c)then a:setCanOperate(false)else a:setCanOperate(true)end end
end)_R("game/game_TM/modules_TM/armPurpleGold/ArmPurpleGoldProxy",function(...)module(...,_SM
"armPurpleGold.ArmPurpleGoldProxy",_PS)super=super.super _B(_M,"ins",951)_BT(_M,"ctor",4935)function sendArmToPurpleGold(a,b,
c)if(a:isArmCanToPurpleGold(b,true)==false)then return end if b.formationPos then local d=require(
"game.game_TM.modules_TM.formation.FormationProxy"):ins()local e=b.formationPos d:getCurrentArms(e)end g.network:sendMsg(
"tmForge.toPurpleGoldArm",function(d,e)a:onToPurpleGold(d,e,b,c)end,{b.id})return true end function sendArmToPurpleGoldQuick(
a,b,c)if(a:isArmCanToPurpleGold(b,true)==false)then return end if b.formationPos then local d=require(
"game.game_TM.modules_TM.formation.FormationProxy"):ins()local e=b.formationPos d:getCurrentArms(e)end g.network:sendMsg(
"tmForge.oneKeyToPurpleGoldArm",function(d,e)a:onToPurpleGoldQuick(d,e,b,c)end,{b.id})return true end _BT(_M,
"isArmCanToPurpleGold",8266,"isTreasureCanToGold",8368)function sendToGoldTreasure(a,b,c)if(a:isTreasureCanToGold(b,true)==
false)then return end g.network:sendMsg("tmForge.toGoldTreasure",function(d,e)a:onToGold(d,e,b,c)end,{b.id})return true end
function sendToGoldTreasure(a,b,c)if(a:isTreasureCanToGold(b,true)==false)then return end g.network:sendMsg(
"tmForge.toGoldTreasure",function(d,e)a:onToGold(d,e,b,c)end,{b.id})return true end _BT(_M,"isPetCanToGold",8326)function
isPetCanToPurpleGold(a,b,c)local d=b["dbItem"]["purpleGold_open"]if not d or d~=1 then if(c)then g.alertSuspend:showAlert(
lang("translate_3012"))end return false end if b:isPurpleGoldMax()then if(c)then g.alertSuspend:showAlert(lang(
"translate_3013"))end return false end local e=g.mainData_TM.userdata.currentConfig["pet_purpleGold_limit"]if b.dbItem.
quality<g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then if(c)then g.alertSuspend:showAlert(string.format(lang("translate_3014"
)))end return false end if(b.reinforce_level<e)then if(c)then g.alertSuspend:showAlert(string.format(lang("translate_3511"),e
))end return false end local f=b.purpleGold_level_attr_index+1 local h=b.dbItem.purpleGold_cost_coin if not g.spendManager_TM
:checkIsEnoughByInfo(g.priceTypeConst.COPPER,h or 0,c)then if(c)then g.alertSuspend:showAlert(lang("pet_11"))end return false
end local i=g.databaseManager.petPurpleGoldUpReader:getRowById(f)local j=i.feed_level if(b.reinforce_level<j)then if(c)then g
.alertSuspend:showAlert(string.format(lang("translate_2834"),j))end return false end local k=i.star_level if(b.progress_level
<k)then if(c)then g.alertSuspend:showAlert(string.format(lang("translate_3016"),k))end return false end local l=b.dbItem
local m=l.purpleGold_cost_item1 local n=l.purpleGold_cost_num1 local o=l.purpleGold_cost_item2 local p=l.purpleGold_cost_num2
if m then local q=m local r=n[f]if r>g.mainData_TM.bagData:getNumByTempId(q)then if c then g.moduleManager.open(g.
panelNameConst_TM.bagGuidePanel,{type="item",data=q})end return false end end local s=g.mainData_TM.userdata.currentConfig[
"pet_purpleGold_number"][2]if next(o)and f%s==0 then local t=o[b.purpleGold_rank+1]local u=p[b.purpleGold_rank+1]if u>
require("game.modules.pet.PetProxy"):ins():getPetItemMaterialNum(t,b)then if c then g.moduleManager.open(g.panelNameConst_TM.
bagGuidePanel,{type="item",data=t})end return false end end return true end _B(_M,"sendToGoldPet",5581)function
isAwakeCanToPurpleGold(a,b,c)local d=b["dbItem"]["purpleGold_open"]if not d or d~=1 then if(c)then g.alertSuspend:showAlert(
lang("translate_2831"))end return false end if b:isPurpleGoldMax()then if(c)then g.alertSuspend:showAlert(lang(
"translate_2833"))end return false end local e=g.mainData_TM.userdata.currentConfig["jewel_purpleGold_limit"]if b.dbItem.
quality<g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then if(c)then g.alertSuspend:showAlert(string.format(lang("translate_2832"
)))end return false end local f=b.purpleGold_level_attr_index+1 local h=g.databaseManager.awakePurpleGoldUpReader:getRowById(
f).coin if not g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.COPPER,h or 0,c)then if(c)then g.alertSuspend:
showAlert(lang("pet_11"))end return false end local i=g.databaseManager.awakePurpleGoldUpReader:getRowById(f)local j=i.
progress_level if(b.progress_level<j)then if(c)then g.alertSuspend:showAlert(string.format(lang("translate_2834"),j))end
return false end if i.cost1 and i.cost1[1]then local k=i.cost1[1][2]local l=i.cost1[1][3]if l>g.mainData_TM.bagData:
getNumByTempId(k)then if c then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=k})end return false
end end if i.cost2 and i.cost2[1]then local m=i.cost2[1][2]local n=i.cost2[1][3]if n>g.mainData_TM.bagData:getNumByTempId(m)
then if c then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=m})end return false end end return
true end function isTreasureCanToPurpleGold(a,b,c)local d=b["dbItem"]["purpleGold_open"]if not d or d~=1 then if(c)then g.
alertSuspend:showAlert(lang("translate_2471"))end return false end if b:isPurpleGoldMax()then if(c)then g.alertSuspend:
showAlert(lang("translate_2472"))end return false end if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then if(c
)then g.alertSuspend:showAlert(string.format(lang("translate_2473")))end return false end local e=b.
purpleGold_level_attr_index+1 local f=g.databaseManager.treasurePurpleGoldUpReader:getRowById(e).coin if not g.
spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f or 0,c)then return false end local h=g.databaseManager.
treasurePurpleGoldUpReader:getRowById(e)local i=h.progress_level if(b.progress_level<i)then if(c)then g.alertSuspend:
showAlert(string.format(lang("translate_2475"),i))end return false end if b.type==5 then if h.cost1_ma and h.cost1_ma[1]then
local j=h.cost1_ma[1][2]local k=h.cost1_ma[1][3]if k>g.mainData_TM.bagData:getNumByTempId(j)then if c then g.moduleManager.
open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=j})end return false end end else if h.cost1_yin and h.cost1_yin[1]
then local l=h.cost1_yin[1][2]local m=h.cost1_yin[1][3]if m>g.mainData_TM.bagData:getNumByTempId(l)then if c then g.
moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=l})end return false end end end if h.cost2 and h.cost2
[1]then local n=h.cost2[1][2]local o=h.cost2[1][3]if o>g.mainData_TM.bagData:getNumByTempId(n)then if c then g.moduleManager.
open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=n})end return false end end return true end function
sendAwakeToPurpleGold(a,b,c)if(a:isAwakeCanToPurpleGold(b,true)==false)then return end g.network:sendMsg(
"tmForge.toPurpleGoldAwake",function(d,e)a:onToPurpleGold(d,e,b,c)end,{b.id})return true end function
sendAwakeToPurpleGoldQuick(a,b,c)if(a:isAwakeCanToPurpleGold(b,true)==false)then return end g.network:sendMsg(
"tmForge.oneKeyToPurpleGoldAwake",function(d,e)a:onToPurpleGoldQuick(d,e,b,c)end,{b.id})return true end function
sendTreasureToPurpleGold(a,b,c)if(a:isTreasureCanToPurpleGold(b,true)==false)then return end g.network:sendMsg(
"tmForge.toPurpleGoldTreasure",function(d,e)a:onToPurpleGold(d,e,b,c)end,{b.id})return true end function
sendTreasureToPurpleGoldQuick(a,b,c)if(a:isTreasureCanToPurpleGold(b,true)==false)then return end g.network:sendMsg(
"tmForge.oneKeyToPurpleGoldTreasure",function(d,e)a:onToPurpleGoldQuick(d,e,b,c)end,{b.id})return true end function
sendPetToPurpleGold(a,b,c)if(a:isPetCanToPurpleGold(b,true)==false)then return end g.network:sendMsg(
"tmForge.toPurpleGoldPet",function(d,e)a:onToPurpleGold(d,e,b,c)end,{b.id})return true end function sendPetToPurpleGoldQuick(
a,b,c)if(a:isPetCanToPurpleGold(b,true)==false)then return end g.network:sendMsg("tmForge.oneKeyToPurpleGoldPet",function(d,e
)a:onToPurpleGoldQuick(d,e,b,c)end,{b.id})return true end function onToPurpleGold(a,b,c,d,e)if(b=="ok")then if(ArmConst.
isArm(d.type))then local f=d["dbItem"]["purpleGold_cost_coin"]g.mainData_TM.userdata:delCopper(f)d:purpleGoldLevelUp()elseif(
ArmConst.isAwake(d.type))then local h=d.purpleGold_level_attr_index+1 local i=g.databaseManager.awakePurpleGoldUpReader:
getRowById(h).coin g.mainData_TM.userdata:delCopper(i)d:purpleGoldLevelUp()elseif(ArmConst.isTreasure(d.type))then local j=d.
purpleGold_level_attr_index+1 local k=g.databaseManager.treasurePurpleGoldUpReader:getRowById(j).coin g.mainData_TM.userdata:
delCopper(k)d:purpleGoldLevelUp()elseif(ArmConst.isPet(d.type))then local l=d.dbItem.purpleGold_cost_coin g.mainData_TM.
userdata:delCopper(l)d:purpleGoldLevelUp()end if(d:isPurpleGoldMax())then if d.formationPos then local m=g.mainData_TM.
heroFormationData:updateArmUnionState(d.formationPos)g.tipsManager:showAttributeChangeTips({["union"]=m,["gap"]=-50})end
sendNotification(g.noteConst_TM.ARM_TO_GOLD_OK,d)d:initSuit()end if(e)then e()end end end function onToPurpleGoldQuick(a,b,c,
d,e)if(b)then if(ArmConst.isArm(d.type))then local f=d.purpleGold_level_attr_index d:purpleGoldLevelUpQuick(b.
arm_purple_gold_rank,b.arm_purple_gold_level)local h=d["dbItem"]["purpleGold_cost_coin"]local i=d.purpleGold_level_attr_index
local j=i-f g.mainData_TM.userdata:delCopper(h*j)elseif(ArmConst.isAwake(d.type))then local k=d.purpleGold_level_attr_index+1
d:purpleGoldLevelUpQuick(b.awake_purple_gold_rank,b.awake_purple_gold_level)local l=d.purpleGold_level_attr_index local m=0
for n=k,l do m=m+g.databaseManager_TM.awakePurpleGoldUpReader:getRowById(n).coin end g.mainData_TM.userdata:delCopper(m)
elseif(ArmConst.isTreasure(d.type))then local o=d.purpleGold_level_attr_index+1 d:purpleGoldLevelUpQuick(b.
treasure_purple_gold_rank,b.treasure_purple_gold_level)local p=d.purpleGold_level_attr_index local q=0 for r=o,p do q=q+g.
databaseManager_TM.treasurePurpleGoldUpReader:getRowById(r).coin end g.mainData_TM.userdata:delCopper(q)elseif(ArmConst.
isPet(d.type))then local s=d.purpleGold_level_attr_index d:purpleGoldLevelUpQuick(b.pet_purple_gold_rank,b.
pet_purple_gold_level)local t=d["dbItem"]["purpleGold_cost_coin"]local u=d.purpleGold_level_attr_index local v=u-s g.
mainData_TM.userdata:delCopper(t*v)end if(d:isPurpleGoldMax())then if d.formationPos then local w=g.mainData_TM.
heroFormationData:updateArmUnionState(d.formationPos)g.tipsManager:showAttributeChangeTips({["union"]=w,["gap"]=-50})end
sendNotification(g.noteConst_TM.ARM_TO_GOLD_OK,d)d:initSuit()end if(e)then e()end end end function awakeChangeRoute(a,b,c,d)
local e=b.dbItem.item_transfer_cost[1]if not g.spendManager_TM:checkIsEnoughByInfo(e[1],e[2],true)then return false end g.
network:sendMsg("tmForge.changePurpleGoldAwakeRoute",function(e,f)a:onAwakeChangeRoute(e,f,b,c,d)end,{b.id,c})return true end
_BT(_M,"onAwakeChangeRoute",7099)function awakeChooseRoute(a,b,c,d)g.network:sendMsg("tmForge.choosePurpleGoldAwakeRoute",
function(e,f)a:onAwakeChooseRoute(e,f,b,c,d)end,{b.id,c})return true end _BT(_M,"onAwakeChooseRoute",5298)function
treasureChangeRoute(a,b,c,d)local e=b.dbItem.equip_transfer_cost[1]if not g.spendManager_TM:checkIsEnoughByInfo(e[1],e[2],
true)then return false end g.network:sendMsg("tmForge.changePurpleGoldTreasureRoute",function(e,f)a:onTreasureChangeRoute(e,f
,b,c,d)end,{b.id,c})return true end _BT(_M,"onTreasureChangeRoute",7098)function treasureChooseRoute(a,b,c,d)g.network:
sendMsg("tmForge.choosePurpleGoldTreasureRoute",function(e,f)a:onTreasureChooseRoute(e,f,b,c,d)end,{b.id,c})return true end
_BT(_M,"onTreasureChooseRoute",5298)function petChangeRoute(a,b,c,d)local e=b.dbItem.item_transfer_cost[1]if not g.
spendManager_TM:checkIsEnoughByInfo(e[1],e[2],true)then return false end g.network:sendMsg("tmForge.changePurpleGoldPetRoute"
,function(e,f)a:onPetChangeRoute(e,f,b,c,d)end,{b.id,c})return true end _BT(_M,"onPetChangeRoute",7100)function
petChooseRoute(a,b,c,d)g.network:sendMsg("tmForge.choosePurpleGoldPetRoute",function(e,f)a:onPetChooseRoute(e,f,b,c,d)end,{b.
id,c})return true end _BT(_M,"onPetChooseRoute",5299)end)_R("game/game_TM/modules_TM/armPurpleGold/ArmPurpleGoldUtil",
function(...)module(...,_SM"armPurpleGold.ArmPurpleGoldUtil",_PS)super=super.super function getAttr(a,b,c,d)local e=b[
"dbItem"]local f={}local h=b["type"]if ArmConst.isAwake(h)then local i=g.mainData_TM.userdata.currentConfig[
"jewel_purpleGold_number"]if c==i[1]then d=0 end local j=c*(i[2])+d local k=b.route or 0 for l=1,j do local m=l local n=g.
databaseManager.awakePurpleGoldUpReader:getRowById(m)local o=n["purpleGold_atts"..k]or{}for p,q in pairs(o)do a:_addValue(q[1
],q[2],f)end local r=n["purpleGold_all_atts"..k]or{}for s,t in pairs(r)do a:_addValue(t[1],t[2],f)end end elseif ArmConst.
isTreasure(h)then local u=g.mainData_TM.userdata.currentConfig["treasure_purpleGold_number"]if c==u[1]then d=0 end local v=c*
(u[2])+d local w=b.route or 0 for x=1,v do local y=x local z=g.databaseManager.treasurePurpleGoldUpReader:getRowById(y)local
A=z["purpleGold_atts"..w]or{}for B,C in pairs(A)do a:_addValue(C[1],C[2],f)end local D=z["purpleGold_all_atts"..w]or{}for E,F
in pairs(D)do a:_addValue(F[1],F[2],f)end end elseif ArmConst.isPet(h)then local G=g.mainData_TM.userdata.currentConfig[
"pet_purpleGold_number"]if c==G[1]then d=0 end local H=c*(G[2])+d local I=b.route or 0 for J=1,H do local K=J local L=g.
databaseManager.petPurpleGoldUpReader:getRowById(K)local M=L["purpleGold_atts"..I]or{}for N,O in pairs(M)do a:_addValue(O[1],
O[2],f)end local P=L["purpleGold_all_atts"..I]or{}for Q,R in pairs(P)do a:_addValue(R[1],R[2],f)end end elseif ArmConst.
isArm(h)then local S=g.mainData_TM.userdata.currentConfig["arm_purpleGold_number"]if c==S[1]then d=0 end local T=c*(S[2])+d
for U=1,T do local V=b.dbItem.purpleGold_attrs[U]local W=g.databaseManager.armPurpleGoldUpReader:getRowById(V)local X=W[
"purpleGold_atts"]or{}for Y,Z in pairs(X)do a:_addValue(Z[1],Z[2],f)end local aa=W["purpleGold_all_atts"]or{}for ab,ac in
pairs(aa)do a:_addValue(ac[1],ac[2],f)end end elseif ArmConst.isGodArm(h)then local ad=g.mainData_TM.userdata.currentConfig[
"godarm_purpleGold_number"]if c==ad[1]then d=0 end local ae=c*(ad[2])+d for af=1,ae do local ag=b.dbItem.purpleGold_attrs[af]
local ah=g.databaseManager.godArmPurpleGoldUpReader:getRowById(ag)local ai=ah["purpleGold_attr"]or{}for aj,ak in pairs(ai)do
a:_addValue(ak[1],ak[2],f)end local al=ah["purpleGold_all_attr"]or{}for am,an in pairs(al)do a:_addValue(an[1],an[2],f)end
end end local ao={}for ap,aq in pairs(f)do f[ap]=math.floor(aq)local ar={}ar[1]=ap ar[2]=math.floor(aq)table.insert(ao,ar)end
local as=function(a,b)return a[1]<=b[1]end table.sort(ao,as)return ao,f end end)_R(
"game/game_TM/modules_TM/armPurpleGold/AwakePurpleGoldChangeRoutePanel",function(...)module(...,_SM
"armPurpleGold.AwakePurpleGoldChangeRoutePanel",_PS)super=super.super ArmPurpleGoldConst=_RT
"armPurpleGold.ArmPurpleGoldConst"_B(_M,"initLayout",6778)_BT(_M,"getName",353)function initDes(a)if not a.route then return
end if a.arm.route>0 then local b=lang("translate_2821")local c=ArmPurpleGoldConst["NAME_ROUTE_"..a.arm.route]local d=
ArmPurpleGoldConst["NAME_ROUTE_"..a.route]a.labelDes:setText(string.format(b,c,d))local e=a.arm.dbItem.item_transfer_cost[1][
2]a.labelGold:setText(e)a.panelCost:setVisible(true)local f=g.databaseManager.priceIconReader:getRowById(a.arm.dbItem.
item_transfer_cost[1][1])a.imgGold:loadTexture(string.format("gameImage/%s_6.png",f.pic_small))else local h=lang(
"translate_2822")local i=ArmPurpleGoldConst["NAME_ROUTE_"..a.route]a.labelDes:setText(string.format(h,i))a.panelCost:
setVisible(false)end end end)_R("game/game_TM/modules_TM/armPurpleGold/AwakePurpleGoldGiftDesPanel",function(...)module(...,
_SM"armPurpleGold.AwakePurpleGoldGiftDesPanel",_PS)super=super.super ArmPurpleGoldConst=_RT"armPurpleGold.ArmPurpleGoldConst"
_BT(_M,"getName",354)_BT(_M,"initGift",4180)end)_R("game/game_TM/modules_TM/armPurpleGold/AwakePurpleGoldPanel",function(...
)module(...,_SM"armPurpleGold.AwakePurpleGoldPanel",_PS)ResourcesUI=_RT"uiModule.ResourcesFreeCombineUI"BaseItemBigIcon=
require("game.game_TM.struct_TM.itemIcon.BaseItemBigIcon")ArmPurpleGoldUtil=_RT"armPurpleGold.ArmPurpleGoldUtil"
HeroProgressItemSlot=_RT"heroFormation.component.HeroProgressItemSlot"ArmPurpleGoldProxy=_RT
"armPurpleGold.ArmPurpleGoldProxy"ArmSucessEffectUtil=_RT"arm.ArmSucessEffectUtil"FormationTipUtil=_RT
"heroFormation.FormationTipUtil"HeroPurpleGoldJieItem=_RT"heroPurpleGold.HeroPurpleGoldJieItem"ArmPurpleGoldConst=_RT
"armPurpleGold.ArmPurpleGoldConst"function initLayout(a)a._panel=g.baseJsonUI:new(a:getJsonName())a:addWidget(a._panel)a.
_panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:createTabSound())a.panel_arm=a._panel:getUIByName(
"Panel_wujianglihui")a._lb_heroname=a._panel:getUIByName("Label_heroname")a._btn_auto=a._panel:getUIByName("Button_auto")a.
_btn_auto:setVisible(true)a._btn_complete=a._panel:getUIByName("Button_achievement_finish")a._btn_complete:enableTitleStroke(
ccc3(0x5c,0x33,0x20),1,true)a._btn_complete:setVisible(false)a._btn_type=a._panel:getUIByName("Button_type")a._btn_type:
enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.label_num1=a._panel:getUIByName("Label_num1")a.label_num2=a._panel:
getUIByName("Label_num2")a.panel_item1=a._panel:getUIByName("Panel_item1")a.panel_item2=a._panel:getUIByName("Panel_item2")a.
panel_item3=a._panel:getUIByName("Panel_item3")a.image_itemBg=a._panel:getUIByName("Image_item_bg")a.label_level_before=a.
_panel:getUIByName("Label_level_before")a.label_level_after=a._panel:getUIByName("Label_level_after")a.label_gold_condition=a
._panel:getUIByName("Label_tipe")a.panel_gold_gift=a._panel:getUIByName("Panel_awake_gift")a.label_gift_name=a._panel:
getUIByName("Label_gift_name")a.label_gift_des=a._panel:getUIByName("Label_gift_des")a.panel_attr_after=a._panel:getUIByName(
"Panel_attr_after")a.panel_attr_before=a._panel:getUIByName("Panel_attr_befor")a.label_attr_all=a._panel:getUIByName(
"Label_attrs_all")a.img_bottleEnd=a._panel:getUIByName("Image_bottleend")a.label_bottle=a._panel:getUIByName("Label_exp")a.
label_bottle:setVisible(false)a.label_num3=a._panel:getUIByName("Label_num3")a._lb_copper=a._panel:getUIByName("Label_num4")a
._img_copper=a._panel:getUIByName("Image_coin")a.panel_bottle=a._panel:getUIByName("Image_panel")a.button_back=a._panel:
getUIByName("Button_back")a.imgType=a._panel:getUIByName("Image_typenow")a._lb_class=a._panel:getUIByName("Label_pinji")for b
=1,5 do a["label_attr_name"..b]=a._panel:getUIByName("Label_attr_name"..b)a["label_attr_before"..b]=a._panel:getUIByName(
"Label_attr_before"..b)a["label_attr_after"..b]=a._panel:getUIByName("Label_attr_after"..b)end for c=1,3 do a._panel:
getUIByName("Image_stone"..c):setVisible(false)a["panel_rank"..c]=a._panel:getUIByName("Panel_effect"..c)a["image_rankBg"..c]
=UIEffectUtil:playArmature("zijin_xuanwoTX",nil,ccp(74,70),1,a["panel_rank"..c],0,nil,nil,0.8)a["image_rankBg2"..c]=a._panel:
getUIByName("Image_heartbg2_stone"..c)a["image_rankBg3"..c]=a._panel:getUIByName("Image_heartbg3_stone"..c)a["image_rank"..c]
=UIEffectUtil:playArmature("fushi_xin",nil,ccp(74,70),1,a["panel_rank"..c],0,nil,nil,0.9)end for d=1,a.arm["purpleGold_rank"]
do local e=a["panel_rank"..d]UIEffectUtil:playArmature("zijin_baoshiTX",nil,ccp(74,75),1,e,0,nil,nil,0.9)end end function
setCanPurpleGoldUp(a,b)if b then local c=g.mainData_TM.userdata.currentConfig["jewel_purpleGold_number"]local d=a.
select_level==c[2]a._btn_complete:setVisible(d)a.panel_item1:setVisible(d)a.panel_item2:setVisible(d)a.panel_item3:
setVisible(not d)a.image_itemBg:setVisible(d)a.panel_bottle:setVisible(not d)a.label_num3:setVisible(not d)a.img_bottleEnd:
setVisible(not d)a._btn_auto:setVisible(true)else a._btn_complete:setVisible(false)a.panel_item1:setVisible(false)a.
panel_item2:setVisible(false)a.panel_item3:setVisible(false)a.image_itemBg:setVisible(false)a.panel_bottle:setVisible(false)a
.label_num3:setVisible(false)a.img_bottleEnd:setVisible(false)a._btn_auto:setVisible(false)end end function updateAttrValue(a
)if a.arm:isPurpleGoldMax()then a:updateAttrLayer()a.label_attr_all:setText("")else local b,c=a.arm:
getNextPurpleGoldRankAndLevel()if b>=g.mainData_TM.userdata.currentConfig["jewel_purpleGold_number"][1]then a.
label_level_after:setText(lang("ui_4094"))elseif a.select_level==8 then a.label_level_after:setText(string.format(lang(
"translate_2704"),a.arm["purpleGold_rank"]+1,0))else a.label_level_after:setText(string.format(lang("translate_2704"),b,a.
select_level))end local d=g.mainData_TM.userdata.currentConfig["jewel_purpleGold_number"]local e=a.arm.purpleGold_rank*d[2]+a
.select_level local f=g.databaseManager.awakePurpleGoldUpReader:getRowById(e)local h=f["purpleGold_all_atts"..(a.arm.route or
0)]or{}if#h>0 then a.panel_attr_before:setVisible(false)a.panel_attr_after:setVisible(false)local i=lang("translate_1773")
local j=#h for k,l in pairs(h)do local m=g.databaseManager.affixReader:getName(l[1])i=i..m..": "..l[2]if k<j then i=i.."\n"
end end a.label_attr_all:setText(i)local n,o=a.arm:getPurpleGoldRankAndLevel()local p,q=ArmPurpleGoldUtil:getAttr(a.arm,n,o)a
.attrMap_before=q local r,s=a.arm:getNextPurpleGoldRankAndLevel()local t=ArmPurpleGoldUtil:getAttr(a.arm,r,s)a.attrMap_after=
t else a:updateAttrLayer()end end end _BT(_M,"showUpPurpleGoldOkPanelQuick",6952)function onButtonPurpleGoldQuick(a)a.
attrMap_before_temp=a.attrMap_before a.attrMap_after_temp=a.attrMap_after a.rank_before=a.arm.purpleGold_rank local b=
function(b)a:updateValue()a:updateJieItem()a:updateLihuiSprite(b)a:updateMaterials()a:setCanOperate(a.isCanOperate)end local
c=function()if a.arm.purpleGold_level~=0 then a.select_level=a.arm["purpleGold_level"]+1 a:playUpLevelEffect(b)a:
playUpLevelEffect(b)for c=a.rank_before+1,a.arm["purpleGold_rank"]do local d=a["panel_rank"..c]UIEffectUtil:playArmature(
"zijin_baoshiTX",nil,ccp(74,75),1,d,0,nil,nil,0.9)end else a.select_level=a.arm["purpleGold_level"]+1 for e=a.rank_before+1,a
.arm["purpleGold_rank"]-1 do local f=a["panel_rank"..e]UIEffectUtil:playArmature("zijin_baoshiTX",nil,ccp(74,75),1,f,0,nil,
nil,0.9)end for g=1,3 do local h=a.arm.purpleGold_rank-1 if h<g then a["image_rank"..g]:setOpacity(0)else a["image_rank"..g]:
setOpacity(255)end a["item_jie"..g]:setVisible(h==g-1)a["image_rankBg"..g]:setOpacity(h<g-1 and 255 or 0)a["image_rankBg2"..g
]:setVisible(h>=g)a["image_rankBg3"..g]:setVisible(h==g-1)end a:playUpRankEffect(function()a:showUpPurpleGoldOkPanelQuick(a.
rank_before)b(true)end)end end if a._proxy:sendAwakeToPurpleGoldQuick(a.arm,c)then a:setCanOperate(false)else a:
setCanOperate(true)end end _B(_M,"createTabSound",7288)function createEventTable(a)local b={}b["Button_back"]=function()a:
close()end b["Button_achievement_finish"]=function()a:onButtonPurpleGold()end b["Button_auto"]=function()a:
onButtonPurpleGoldQuick()end b["Button_type"]=function()g.moduleManager.open(g.panelNameConst_TM.awakePurpleGoldRoutePanel,{a
.arm,a.callback})end b["Image_panel"]=function()a:onBottle()end b["Button_yulan"]=function()a:onButtonYulan()end b[
"Panel_item1"]=function()a:onPanelItem1()end b["Panel_item2"]=function()a:onPanelItem2()end b["Panel_item3"]=function()a:
onPanelItem1()end b["Panel_effect1"]=function()a:onPanelAttr(1)end b["Panel_effect2"]=function()a:onPanelAttr(2)end b[
"Panel_effect3"]=function()a:onPanelAttr(3)end return b end end)_R(
"game/game_TM/modules_TM/armPurpleGold/TreasurePurpleGoldChangeRoutePanel",function(...)module(...,_SM
"armPurpleGold.TreasurePurpleGoldChangeRoutePanel",_PS)super=super.super ArmPurpleGoldConst=_RT
"armPurpleGold.ArmPurpleGoldConst"_B(_M,"initLayout",6778)_BT(_M,"getName",494)function initDes(a)if not a.route then return
end local b=a.arm.type==5 and"MA"or"YIN"if a.arm.route>0 then local c=lang("translate_2821")local d=ArmPurpleGoldConst[
"NAME_"..b.."_ROUTE_"..a.arm.route]local e=ArmPurpleGoldConst["NAME_"..b.."_ROUTE_"..a.route]a.labelDes:setText(string.
format(c,d,e))local f=a.arm.dbItem.equip_transfer_cost[1][2]a.labelGold:setText(f)a.panelCost:setVisible(true)local h=g.
databaseManager.priceIconReader:getRowById(a.arm.dbItem.equip_transfer_cost[1][1])a.imgGold:loadTexture(string.format(
"gameImage/%s_6.png",h.pic_small))else local i=lang("translate_2822")local j=ArmPurpleGoldConst["NAME_"..b.."_ROUTE_"..a.
route]a.labelDes:setText(string.format(i,j))a.panelCost:setVisible(false)end end end)_R(
"game/game_TM/modules_TM/armPurpleGold/TreasurePurpleGoldGiftDesPanel",function(...)module(...,_SM
"armPurpleGold.TreasurePurpleGoldGiftDesPanel",_PS)super=super.super ArmPurpleGoldConst=_RT"armPurpleGold.ArmPurpleGoldConst"
_BT(_M,"getName",495)_BT(_M,"initGift",4180)end)_R("game/game_TM/modules_TM/armPurpleGold/TreasurePurpleGoldPanel",function()
return function(...)module(...,_SM"armPurpleGold.TreasurePurpleGoldPanel",_PS)_M=getfenv(1)local _AwakePurpleGoldTM=_RT
"armPurpleGold.AwakePurpleGoldPanel"for _,_fn in ipairs({"addArmBg","addMoWangTX","hideUI","initBottle","initJieItem",
"initLayout","initSlot","reOpen","regNote","removeLihuiSprite","removeNote","setSmokeScale","showFinished",
"showUpPurpleGoldOkPanelQuick","updateAttrLayer","updateGift","updateLihuiSprite","updateSmoke","updateValue"})do if
_AwakePurpleGoldTM[_fn]~=nil then _M[_fn]=_AwakePurpleGoldTM[_fn]end end function ctor(a,b,c)_AwakePurpleGoldTM.ctor(a,b,c)
end function dispose(a)_AwakePurpleGoldTM.dispose(a)end ResourcesUI=_RT"uiModule.ResourcesFreeCombineUI"BaseItemBigIcon=
require("game.game_TM.struct_TM.itemIcon.BaseItemBigIcon")ArmPurpleGoldUtil=_RT"armPurpleGold.ArmPurpleGoldUtil"
HeroProgressItemSlot=_RT"heroFormation.component.HeroProgressItemSlot"ArmPurpleGoldProxy=_RT
"armPurpleGold.ArmPurpleGoldProxy"ArmSucessEffectUtil=_RT"arm.ArmSucessEffectUtil"FormationTipUtil=_RT
"heroFormation.FormationTipUtil"HeroPurpleGoldJieItem=_RT"heroPurpleGold.HeroPurpleGoldJieItem"ArmPurpleGoldConst=_RT
"armPurpleGold.ArmPurpleGoldConst"function setCanPurpleGoldUp(a,b)if b then local c=g.mainData_TM.userdata.currentConfig[
"treasure_purpleGold_number"]local d=a.select_level==c[2]a._btn_complete:setVisible(d)a.panel_item1:setVisible(d)a.
panel_item2:setVisible(d)a.panel_item3:setVisible(not d)a.image_itemBg:setVisible(d)a.panel_bottle:setVisible(not d)a.
label_num3:setVisible(not d)a.img_bottleEnd:setVisible(not d)a._btn_auto:setVisible(true)else a._btn_complete:setVisible(
false)a.panel_item1:setVisible(false)a.panel_item2:setVisible(false)a.panel_item3:setVisible(false)a.image_itemBg:setVisible(
false)a.panel_bottle:setVisible(false)a.label_num3:setVisible(false)a.img_bottleEnd:setVisible(false)a._btn_auto:setVisible(
false)a._lb_copper:setVisible(false)a._img_copper:setVisible(false)end end function updateAttrValue(a)if a.arm:
isPurpleGoldMax()then a:updateAttrLayer()a.label_attr_all:setText("")else local b,c=a.arm:getNextPurpleGoldRankAndLevel()if b
>=g.mainData_TM.userdata.currentConfig["treasure_purpleGold_number"][1]then a.label_level_after:setText(lang("ui_4094"))
elseif a.select_level==8 then a.label_level_after:setText(string.format(lang("translate_2704"),a.arm["purpleGold_rank"]+1,0))
else a.label_level_after:setText(string.format(lang("translate_2704"),b,a.select_level))end local d=g.mainData_TM.userdata.
currentConfig["treasure_purpleGold_number"]local e=a.arm.purpleGold_rank*d[2]+a.select_level local f=g.databaseManager.
treasurePurpleGoldUpReader:getRowById(e)local h=f["purpleGold_all_atts"..(a.arm.route or 0)]or{}if#h>0 then a.
panel_attr_before:setVisible(false)a.panel_attr_after:setVisible(false)local i=lang("translate_1773")local j=#h for k,l in
pairs(h)do local m=g.databaseManager.affixReader:getName(l[1])i=i..m..": "..l[2]if k<j then i=i.."\n"end end a.label_attr_all
:setText(i)local n,o=a.arm:getPurpleGoldRankAndLevel()local p,q=ArmPurpleGoldUtil:getAttr(a.arm,n,o)a.attrMap_before=q local
r,s=a.arm:getNextPurpleGoldRankAndLevel()local t=ArmPurpleGoldUtil:getAttr(a.arm,r,s)a.attrMap_after=t else a:
updateAttrLayer()end end end function showUpPurpleGoldOkPanel(a,b)local c={}c["arm"]=a.arm c["attr_before"]=a.
attrMap_before_temp c["attr_after"]=a.attrMap_after_temp c["rank_before"]=b c["id_before"]=a.arm["dbItem"][
"before_purpleGold"]or a.arm["dbItem"]["id"]g.moduleManager.open(g.panelNameConst_TM.armPurpleGoldOkPanel,c)a:setCanOperate(
true)end function onButtonPurpleGoldQuick(a)a.attrMap_before_temp=a.attrMap_before a.attrMap_after_temp=a.attrMap_after a.
rank_before=a.arm.purpleGold_rank local b=function(b)a:updateValue()a:updateJieItem()a:updateLihuiSprite(b)a:updateMaterials(
)a:setCanOperate(a.isCanOperate)end local c=function()if a.arm.purpleGold_level~=0 then a.select_level=a.arm[
"purpleGold_level"]+1 a:playUpLevelEffect(b)for c=a.rank_before+1,a.arm["purpleGold_rank"]do local d=a["panel_rank"..c]
UIEffectUtil:playArmature("zijin_baoshiTX",nil,ccp(74,75),1,d,0,nil,nil,0.9)end else a.select_level=a.arm["purpleGold_level"]
+1 for e=a.rank_before+1,a.arm["purpleGold_rank"]-1 do local f=a["panel_rank"..e]UIEffectUtil:playArmature("zijin_baoshiTX",
nil,ccp(74,75),1,f,0,nil,nil,0.9)end for g=1,3 do local h=a.arm.purpleGold_rank-1 if h<g then a["image_rank"..g]:setOpacity(0
)else a["image_rank"..g]:setOpacity(255)end a["item_jie"..g]:setVisible(h==g-1)a["image_rankBg"..g]:setOpacity(h<g-1 and 255
or 0)a["image_rankBg2"..g]:setVisible(h>=g)a["image_rankBg3"..g]:setVisible(h==g-1)end a:playUpRankEffect(function()a:
showUpPurpleGoldOkPanelQuick(a.rank_before)b(true)end)end end if a._proxy:sendTreasureToPurpleGoldQuick(a.arm,c)then a:
setCanOperate(false)else a:setCanOperate(true)end end _B(_M,"createTabSound",7288)function createEventTable(a)local b={}b[
"Button_back"]=function()a:close()end b["Button_achievement_finish"]=function()a:onButtonPurpleGold()end b["Button_auto"]=
function()a:onButtonPurpleGoldQuick()end b["Button_type"]=function()g.moduleManager.open(g.panelNameConst_TM.
treasurePurpleGoldRoutePanel,{a.arm,a.callback})end b["Image_panel"]=function()a:onBottle()end b["Button_yulan"]=function()a:
onButtonYulan()end b["Panel_item1"]=function()a:onPanelItem1()end b["Panel_item2"]=function()a:onPanelItem2()end b[
"Panel_item3"]=function()a:onPanelItem1()end b["Panel_effect1"]=function()a:onPanelAttr(1)end b["Panel_effect2"]=function()a:
onPanelAttr(2)end b["Panel_effect3"]=function()a:onPanelAttr(3)end return b end end end,true)_R(
"game/game_TM/modules_TM/armPurpleGold/component/ArmPurpleGoldAttrItemAttr",function(...)module(...,_SM
"armPurpleGold.component.ArmPurpleGoldAttrItemAttr",_PS)super=super.super ArmPurpleGoldUtil=_RT
"armPurpleGold.ArmPurpleGoldUtil"function setData(a,b)local c=a.panel:getSize()a.data=b a.panel:getUIByName(
"Label_layer_before"):setText(string.format(lang("translate_1776"),b["rank"]-1))a.panel:getUIByName("Label_layer_after"):
setText(string.format(lang("translate_1776"),b["rank"]))local d,e=ArmPurpleGoldUtil:getAttr(b.arm,b["rank"]-1,0)local f=
ArmPurpleGoldUtil:getAttr(b.arm,b["rank"],0)for h=1,5 do local i=f[h]local j=a.panel:getUIByName("Image_jiantou"..h+2)local k
=a.panel:getUIByName("Label_attr_name"..h)local l=a.panel:getUIByName("Label_attr_before"..h)local m=a.panel:getUIByName(
"Label_attr_after"..h)if i then local n=i[1]local o=i[2]local p if n==9999999 then p=lang("ui_3583")else p=g.databaseManager.
affixReader:getName(n)end k:setText(p)l:setText(e[n]or 0)m:setText(o)j:setVisible(true)else k:setText("")l:setText("")m:
setText("")j:setVisible(false)end k:setPositionY(k:getPositionY()-15*h)l:setPositionY(l:getPositionY()-15*h)m:setPositionY(m:
getPositionY()-15*h)j:setPositionY(j:getPositionY()-15*h)end a.panel:getUIByName("Image_deco3"):setVisible(false)a.panel:
getUIByName("Image_deco4"):setVisible(false)a.panel:getUIByName("Image_title1"):setVisible(false)end end)_R(
"game/game_TM/modules_TM/armPurpleGold/component/JewelPurpleGoldAttrItemCost",function(...)module(...,_SM
"armPurpleGold.component.JewelPurpleGoldAttrItemCost",_PS)super=super.super function setData(a,b)local c=a.panel:getSize()a.
data=b a.rank=b.rank-1 for d=1,8 do local e=g.databaseManager.awakePurpleGoldUpReader:getRowById(a.rank*8+d)local f=a.rank if
d==8 then f=f+1 end a["_lblLevel"..d]:setText(string.format(lang("translate_2457"),f,d%8))a["_lblItemName"..d]:setText(g.
itemFactory_TM:getRecord(e.cost1[1][2]).name)a["_lblNum"..d]:setText("×"..e.cost1[1][3])end local h=g.databaseManager.
awakePurpleGoldUpReader:getRowById(a.rank*8+8)a["_lblItemName9"]:setText(g.itemFactory_TM:getRecord(h.cost2[1][2]).name)a[
"_lblNum9"]:setText("×"..h.cost2[1][3])end end)_R(
"game/game_TM/modules_TM/armPurpleGold/component/TreasurePurpleGoldAttrItemCost",function(...)module(...,_SM
"armPurpleGold.component.TreasurePurpleGoldAttrItemCost",_PS)super=super.super function setData(a,b)local c=a.panel:getSize()
a.data=b a.rank=b.rank-1 for d=1,8 do local e=g.databaseManager.treasurePurpleGoldUpReader:getRowById(a.rank*8+d)local f=a.
rank if d==8 then f=f+1 end a["_lblLevel"..d]:setText(string.format(lang("translate_2457"),f,d%8))if a.data.arm.type==5 then
cost1=e["cost1_ma"]else cost1=e["cost1_yin"]end a["_lblItemName"..d]:setText(g.itemFactory_TM:getRecord(cost1[1][2]).name)a[
"_lblNum"..d]:setText("×"..cost1[1][3])end local h=g.databaseManager.treasurePurpleGoldUpReader:getRowById(a.rank*8+8)a[
"_lblItemName9"]:setText(g.itemFactory_TM:getRecord(h.cost2[1][2]).name)a["_lblNum9"]:setText("×"..h.cost2[1][3])end end)

_R("game/game_TM/modules_TM/armPurpleGold/ArmPurpleGoldSuitPreviewPanel",function(...)
module( ... , seeall("ui.BasePanel") , package.seeall)
ArmPurpleGoldSuitTipsSkillItem = require("game.game_TM.modules_TM.armPurpleGold.component.ArmPurpleGoldSuitTipsSkillItem")
ArmPurpleGoldSuitTipsAttrItem = require("game.game_TM.modules_TM.armPurpleGold.component.ArmPurpleGoldSuitTipsAttrItem")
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
local purpleGoldRecord = g.itemFactory_TM:getRecord(self.arm.dbItem.after_purpleGold or self.arm.dbItem.id)
local formationArms = {}
if self.arm.formationPos then
local armInfo = g.mainData_TM.heroFormationData:getArmInfo(self.arm.formationPos)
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
return g.panelNameConst_TM.armPurpleGoldSuitPreviewPanel
end
end)
