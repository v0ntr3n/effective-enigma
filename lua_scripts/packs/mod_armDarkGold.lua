local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=
_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru _R("game/modules/armDarkGold/ArmDarkGoldAttrPanel",
function(...)module(...,_SU"BasePanel",_PS)ArmDarkGoldAttrItemGift=_RM"armDarkGold.component.ArmDarkGoldAttrItemGift"
ArmDarkGoldAttrItemAttr=_RM"armDarkGold.component.ArmDarkGoldAttrItemAttr"GodArmDarkGoldAttrItemAttr=_RM
"godArm.component.attr.GodArmDarkGoldAttrItemAttr"ArmDarkGoldAttrItemCost=_RM"armDarkGold.component.ArmDarkGoldAttrItemCost"
JewelDarkGoldAttrItemCost=_RM"armDarkGold.component.JewelDarkGoldAttrItemCost"TreasureDarkGoldAttrItemCost=_RM
"armDarkGold.component.TreasureDarkGoldAttrItemCost"PetDarkGoldAttrItemCost=_RM
"armDarkGold.component.PetDarkGoldAttrItemCost"GodArmDarkGoldAttrItemCost=_RM
"godArm.component.attr.GodArmDarkGoldAttrItemCost"ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"ArmConst=_RC
"ArmConst"TabButtonList=_RU"TabButtonList"_B(_M,"ctor",4225)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_jewel_darkGold_data")a:addWidget(a.panel)a.listView=a.panel:getUIByName("ListView_tupodesc")a._btnAttr=a.panel:
getUIByName("Button_shuxing")a._btnCost=a.panel:getUIByName("Button_xiaohao")local b=a.panel:getUIByName("Label_title")local
c=a.args.arm local d=lang("ui_226")if ArmConst.isTreasure(c.type)then b:setText(lang("ui_2942"))d=lang("translate_642")elseif
ArmConst.isAwake(c.type)then b:setText(lang("ui_2737"))d=lang("arm_17")elseif ArmConst.isGodArm(c.type)then b:setText(lang(
"translate_2499"))d=lang("translate_2498")elseif ArmConst.isPet(c.type)then b:setText(lang("translate_2090"))d=lang(
"translate_2540")elseif ArmConst.isArm(c.type)then b:setText(lang("translate_2041"))end end function _onAttr(a)a.listView:
removeAllItems()local b if ArmConst.isGodArm(a.args.arm.type)then b=GodArmDarkGoldAttrItemAttr:new()else b=
ArmDarkGoldAttrItemAttr:new()end b:setData(a.args)a.listView:pushBackCustomItem(b)if a.args["darkGold_gift"]and a.args[
"darkGold_gift"][2]then local c=ArmDarkGoldAttrItemGift:new()c:setData({a.args["darkGold_gift"]})a.listView:
pushBackCustomItem(c)end if a.args["darkGold_union"]then local d=ArmJiBanPanel:new()d:setData(a.args["darkGold_union"],title)
a.listView:pushBackCustomItem(d)end end function _onCost(a)a.listView:removeAllItems()local b=a.args.arm if ArmConst.isArm(b.
type)then local c=ArmDarkGoldAttrItemCost:new()c:setData(a.args)a.listView:pushBackCustomItem(c)elseif ArmConst.isAwake(b.
type)then local d=JewelDarkGoldAttrItemCost:new()d:setData(a.args)a.listView:pushBackCustomItem(d)elseif ArmConst.isTreasure(
b.type)then local e=TreasureDarkGoldAttrItemCost:new()e:setData(a.args)a.listView:pushBackCustomItem(e)elseif ArmConst.
isGodArm(b.type)then local f=GodArmDarkGoldAttrItemCost:new()f:setData(a.args)a.listView:pushBackCustomItem(f)elseif ArmConst
.isPet(b.type)then local g=PetDarkGoldAttrItemCost:new()g:setData(a.args)a.listView:pushBackCustomItem(g)end end _B(_M,
"_initButtons",7508)function getName(a)return g.panelNameConst.armDarkGoldAttrPanel end end)_R(
"game/modules/armDarkGold/ArmDarkGoldNewArmPanel",function(...)module(...,_SU"BasePanel",_PS)ArmDarkGoldAttrItemGift=_RM
"armDarkGold.component.ArmDarkGoldAttrItemGift"ArmGoldAttrItemGift=_RM"armGold.component.ArmGoldAttrItemGift"ArmJiBanPanel=
_RU"itemsTipsUI.arm.components.ArmJiBanPanel"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"ArmConst=_RC"ArmConst"
GodArmInfoItemUnion=_RM"godArm.component.attr.GodArmInfoItemUnion"ArmFragmentDetailCell=_RU
"itemsTipsUI.armFragment.components.ArmFragmentDetailCell"ArmDetailSuitCell=_RU"itemsTipsUI.arm.components.ArmDetailSuitCell"
ArmDetailInfoCell=_RU"itemsTipsUI.arm.components.ArmDetailInfoCell"ArmJiBanPanel=_RU
"itemsTipsUI.arm.components.ArmJiBanPanel"ArmStarMasterCell=_RU"itemsTipsUI.arm.components.ArmStarMasterCell"ArmStarGiftCell=
_RU"itemsTipsUI.arm.components.ArmStarGiftCell"TreasureGiftPanel=_RU"itemsTipsUI.arm.components.TreasureGiftPanel"
PetGoldItemSkill=_RM"armDarkGold.component.PetDarkGoldItemSkill"TemplateItem=_RS"item.TemplateItem"_B(_M,"dispose",3912,
"ctor",3758,"initLayout",8426,"addArmIcon",6581,"initArmAttr",8380,"getSuitAttr",7221,"getName",339)end)_R(
"game/modules/armDarkGold/ArmDarkGoldOkPanel",function(...)module(...,_SM"armRed.ArmToRedOkPanel",_PS)ArmConst=_RC"ArmConst"
ArmRedProxy=_RM"armRed.ArmRedProxy"jinengjiesuoTX="common/jinengjiesuoTX"_B(_M,"loadRes",2420,"removeRes",2423,"parseArgs",
4940)function updateValue(a)if ArmConst.isTreasure(a.arm.type)then a.title:loadTexture(string.format("%s%s.png",g.
resPathConst.PublicSource,"word/public_word_tupochenggong"))elseif ArmConst.isGodArm(a.arm.type)then a.title:loadTexture(
string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_tupochenggong"))elseif ArmConst.isPet(a.arm.type)then
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_tupochenggong"))else a.title:
loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_anjin2"))end local b if a.skill_id then
skillId=a.skill_id a.haveGift=true a.isSkill=true local c=g.databaseManager.skillPetReader:getRowById(skillId)a.iconQuality=
ImageView:create()a.iconQuality:ignoreContentAdaptWithSize(false)a.panel_skill:addChild(a.iconQuality)a._frame=g.util:
getColorBgPathByQuality(c.quality)a.iconQuality:loadTexture(a._frame)a.iconQuality:setSize(CCSize(80,80))a.iconQuality:
setAnchorPoint(ccp(.5,.5))a.iconQuality:setScale(0)a.imgSkill=ImageView:create()a.imgSkill:ignoreContentAdaptWithSize(false)a
.imgSkill:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,c.icon))a.imgSkill:setSize(CCSize(80,80))a.iconQuality:
addChild(a.imgSkill)a.imgSkill:setAnchorPoint(ccp(.5,.5))a.label_unlock:setText" "a.label_des:setText" "a.des=nil if c.
add_trigger_skill then local d=g.databaseManager.skillReader:getRowById(c.add_trigger_skill)local e=a:getSkillDes(d,1)a.des=e
else for f,h in ipairs(c.attri_ids)do local i=g.databaseManager.affixReader:getName(h[1])local j=g.databaseManager.
affixReader:getShowValue(h[1],h[2])if a.des then a.des=string.format("%s,%s:+%s",a.des,i,j)else a.des=string.format("%s:+%s",
i,j)end end end else local k=a.arm:getDarkGoldGift()if k then a.haveGift=true local l=g.databaseManager.herogiftReader:
getRowById(k)a.label_unlock:setText(l.name)a.label_des:setText" "a.des=l.des else a.haveGift=false a.panel_gift:setVisible(
false)end end local m=a.arm.darkGold_rank a.labelName1:setColor(ccc3(0xff,0x8a,0x00))a.labelName2:setColor(ccc3(0xff,0x8a,
0x00))local n=lang"translate_2303"a.labelName1:setText(string.format(n,m-1))a.labelName2:setText(string.format(n,m))a.
attr_add={}for o=1,4 do local p=a[string.format("label_attrName%s",o)]local q=a[string.format("label_attrBefore%s",o)]local r
=a[string.format("label_attrAfter%s",o)]local s=a[string.format("label_num%s",o)]local t=a[string.format("image_point%s",o)]
local u=a[string.format("image_add%s",o)]local v=a.attr_after[o]if v and v[1]<9999999 then local w=v[1]local x=g.
databaseManager.affixReader:getName(w)local y=a.attr_before[w]or 0 local z=v[2]p:setText(x)q:setText(y)r:setText(z)s:setText(
0)a.attr_add[o]=z-y t:setVisible(true)u:setVisible(true)else p:setText""q:setText""r:setText""s:setText""t:setVisible(false)u
:setVisible(false)end end end _B(_M,"getSkillDes",6091,"getSkillValue",4143,"playEffect",7469,"playSkillAction",7938,
"getName",340,"close",2271)end)_R("game/modules/armDarkGold/ArmDarkGoldPanel",function(...)module(...,_SU
"tierPromotion.BasePurpleDarkGoldPanel",_PS)BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"ArmDarkGoldProxy=_RM
"armDarkGold.ArmDarkGoldProxy"UIEffectUtil=_RU"UIEffectUtil"ArmRedStarView=_RM"pet.component.PetAdvanceStarView"
HeroDarkGoldJieItem=_RM"heroDarkGold.HeroDarkGoldJieItem"ArmJiBanCell=_RU"itemsTipsUI.arm.components.ArmJiBanCell"
HeroProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"ArmConst=_RC"ArmConst"FormationTipUtil=_RM
"heroFormation.FormationTipUtil"ArmDarkGoldUtil=_RM"armDarkGold.ArmDarkGoldUtil"arm=nil can_up_darkGold=nil POSITION_BURST8=
POSITION_BURST8_DARK _tierMode="dark_gold"_proxyField="ArmDarkGoldProxy"_utilField="ArmDarkGoldUtil"_canUpField=
"can_up_darkGold"_useMasterLevel=true _armBgUseTemplateId=true _armBgPosY=150 _slotCount=2 _resList={"common/anjinTX_fazhen",
"common/anjinTX_dianliangxunhuan","common/anjinTX_dianliang2","common/anjinTX_dianliang1","common/anjinTX_dianliangtishi",}
_rankField="darkGold_rank"_levelField="darkGold_level"_isMaxMethod="isDarkGoldMax"_getRankLevelMethod=
"getDarkGoldRankAndLevel"_getNextRankLevelMethod="getNextDarkGoldRankAndLevel"_getNextGiftMethod="getNextDarkGoldGift"
_giftFmtLangKey="translate_2332"_specialAttrLangKey="translate_2327"_beforeIdField="before_darkGold"_okPanelNameKey=
"armDarkGoldOkPanel"_okPanelCallbackMode=true _yulanPanelNameKey="armDarkGoldNewArmPanel"_jieHintEffectName=
"anjinTX_dianliangtishi"function getStoneEffectName(a)return"anjinTX_dianliangxunhuan",nil end function getJsonName(a)return
"UI_arm_darkGold_main"end function getDarkGoldRankMax(a)local b=g.mainData.userdata.currentConfig["arm_dark_gold_num"]return
b[1],b[2]end function getDarkGoldUpReader(a)return g.databaseManager.armDarkGoldUpReader end _B(_M,"getEffectPos",543)
function getName(a)return g.panelNameConst.armDarkGoldPanel end function _initDarkGoldLayout(a)a.panel_arm=a._panel:
getUIByName("Panel_wujianglihui")a._lb_name=a._panel:getUIByName("Label_heroname")a._lb_class=a._panel:getUIByName(
"Label_pinji")g.util.addLabelStroke(a._lb_class)g.util.addLabelStroke(a._lb_name)g.util.addLabelStroke(a._panel:getUIByName(
"Label_pinji_title"))a._btn_darkGold=a._panel:getUIByName("Button_achievement_finish")a._btn_darkGold:enableTitleStroke(ccc3(
0x5c,0x33,0x20),1,true)if a._btn_darkGold and a._btn_darkGold.clone then local qb=a._btn_darkGold:clone()local px,py=a._btn_darkGold:getPosition()a._btn_darkGold:setPosition(ccp(px-95,py))qb:setName("Button_quickDarkGold")qb:setPosition(ccp(px+95,py))qb:setTitleText("Tăng nhanh")qb:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)qb:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED then a:onQuickDarkGold()end end)a._btn_darkGold:getParent():addChild(qb,10)a.btn_quickDarkGold=qb end a.label_num1=a._panel:getUIByName("Label_num1")a.label_num2=a._panel:getUIByName("Label_num2")a.
panel_item1=a._panel:getUIByName("Panel_item1")a.panel_item2=a._panel:getUIByName("Panel_item2")a._lb_gold_condition=a._panel
:getUIByName("Label_tipe")a._lb_copper=a._panel:getUIByName("Label_num3")a._img_copper=a._panel:getUIByName("Image_coin")a.
panel_gold_gift=a._panel:getUIByName("Panel_awake_gift")a.label_level_before=a._panel:getUIByName("Label_level_before")a.
label_level_after=a._panel:getUIByName("Label_level_after")a.giftUnlockImg=a._panel:getUIByName("Image_giftUnlock")a.
label_gift_name=a._panel:getUIByName("Label_gift_name")a.label_gift_des=a._panel:getUIByName("Label_gift_des")a.
panel_attr_after=a._panel:getUIByName("Panel_attr_after")a.panel_attr_before=a._panel:getUIByName("Panel_attr_befor")a.
label_attr_all=a._panel:getUIByName("Label_attrs_all")for b=1,5 do a["label_attr_name"..b]=a._panel:getUIByName(
"Label_attr_name"..b)a["label_attr_before"..b]=a._panel:getUIByName("Label_attr_before"..b)a["label_attr_after"..b]=a._panel:
getUIByName("Label_attr_after"..b)end local c=a:getDarkGoldRankMax()for d=1,c do a["image_rank"..d]=a._panel:getUIByName(
"Image_stone"..d)a["panel_rank"..d]=a._panel:getUIByName("Panel_effect"..d)end a._star=a.ArmRedStarView:new()local e=a:
getEffectPos()for f=1,a.arm["darkGold_rank"]do local h,i=a:getStoneEffectName()a.UIEffectUtil:playArmature(h,i,e,1,a[
"panel_rank"..f])end a.UIEffectUtil:playArmature("anjinTX_fazhen",nil,ccp(0,0),1,a._panel:getUIByName("Panel_spine"))a:
initJieItem()a:initSlot()a:addArmBg()end function initJieItem(a)local b=a:getDarkGoldRankMax()for c=1,b do local d=a.
HeroDarkGoldJieItem:new()a["panel_rank"..c]:addChild(d,0)local e=a["panel_rank"..c]:getSize()d:setAnchorPoint(ccp(0.5,0.5))d:
setPosition(ccp(e.width/2,e.height/2))a["item_jie"..c]=d end end function initData(a)a.select_level=a.arm["darkGold_level"]+1
a:updateDes()a:updateValue()end function updateDes(a)a._lb_name:setText(a.arm["dbItem"]["name"])local b=ccc3(g.
qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))a._lb_name:setColor(b)a._lb_class:setText(string.format("%s",a.
arm["dbItem"]["item_class"]))if a.ArmConst.isArm(a.arm.type)then a._star:setStarNum(a.arm["star_rank"])else a._star:
setStarNum(a.arm["star_level"])end a:updateCondition()if a.btn_quickDarkGold then a.btn_quickDarkGold:setVisible(a._btn_darkGold:isVisible())end end function updateCondition(a)if a.arm:isDarkGoldMax()then a.
_lb_gold_condition:setText(lang("translate_2394"))a._btn_darkGold:setVisible(false)elseif a.arm.dbItem["gold_id_upgread"]then
a._lb_gold_condition:setText(lang("translate_2556"))a._btn_darkGold:setVisible(false)else a._lb_gold_condition:setText("")a.
_btn_darkGold:setVisible(true)end end function updateValue(a)if a.arm:isDarkGoldMax()then a.label_level_before:setText(lang(
"ui_3892"))else a.label_level_before:setText(string.format(lang("translate_2307"),a.arm.darkGold_rank,a.arm.darkGold_level))
end a.label_level_after:setText("")local b,c=a.arm:getDarkGoldRankAndLevel()local d,e=a.arm:getNextDarkGoldRankAndLevel()a.
is_level_up=e>c local f=a:getDarkGoldRankMax()for g=1,f do local h=b>=g a["image_rank"..g]:setVisible(h)a["item_jie"..g]:
setVisible(not h)end a:updateMidLayer()a:updateJieItem()a:updateMaterials()a:updateAttrValue()end function updateMidLayer(a)a
:updateGift()end function _applyTwoSlotCosts(a,b,c,d,e,f,g,h,i,j)local k=false if b and c and c>0 then local l=ccc3(0xce,0xba
,0xad)a["slot_item1"]:addContent(b)if d<c then l=ccc3(0xdc,0x37,0x37)k=true end a.label_num1:setText(string.format("%s/%s",d,
c))a["panel_item1"]:setVisible(true)a.label_num1:setVisible(true)a.label_num1:setColor(l)else a.panel_item1:setVisible(false)
a.label_num1:setVisible(false)end if e and f and f>0 then local m=ccc3(0xce,0xba,0xad)a["slot_item2"]:addContent(e)if g<f
then m=ccc3(0xdc,0x37,0x37)k=true end a.label_num2:setText(string.format("%s/%s",g,f))a["panel_item2"]:setVisible(true)a.
label_num2:setVisible(true)a.label_num2:setColor(m)else a.panel_item2:setVisible(false)a.label_num2:setVisible(false)end if h
and h>0 then a._img_copper:setVisible(true)a._lb_copper:setVisible(true)a._lb_copper:setText(h)else a._img_copper:setVisible(
false)a._lb_copper:setVisible(false)end if j and a.can_up_darkGold then a._btn_darkGold:setVisible(a.select_level<=a.arm[
"darkGold_level"]+1)end a._btn_darkGold:setTitleText(lang(k and"ui_203"or i))if a.btn_quickDarkGold then a.btn_quickDarkGold:setVisible(a._btn_darkGold:isVisible())end end function updateMaterials(a)if a.ArmConst.
isArm(a.arm.type)then return a:updateMaterialsArm()end if a.arm:isDarkGoldMax()then a.panel_item1:setVisible(false)a.
panel_item2:setVisible(false)a._lb_copper:setVisible(false)a._img_copper:setVisible(false)return end local b,c=a:
getDarkGoldRankMax()local d=a.arm.darkGold_rank*c+a.select_level local e=a:getDarkGoldUpReader():getRowById(d)local f,h=e[
"cost1"],e["cost2"]local i=(f and f[1]and f[1][1]==g.priceTypeConst.ITEM)and f[1][2]or nil local j=i and f[1][3]or nil local
k=(h and h[1])and h[1][2]or nil local l=k and h[1][3]or nil a:_applyTwoSlotCosts(i,j,i and g.mainData.bagData:getNumByTempId(
i)or 0,k,l,k and g.mainData.bagData:getNumByTempId(k)or 0,e["coin"],"translate_2329",false)end function updateMaterialsArm(a)
if a.arm:isDarkGoldMax()then a.panel_item1:setVisible(false)a.panel_item2:setVisible(false)a._lb_copper:setVisible(false)a.
_img_copper:setVisible(false)return end local b,c=a:getDarkGoldRankMax()local d=a.arm.darkGold_rank*c+a.select_level local e=
a.arm.dbItem local f,h=e["darkGold_cost_item"][1][1],e["darkGold_cost_num"][d][1]local i,j=e["darkGold_cost_item"][1][2],e[
"darkGold_cost_num"][d][2]a:_applyTwoSlotCosts(f,h,f and g.mainData.bagData:getNumByTempId(f)or 0,i,j,i and g.mainData.
bagData:getNumByTempId(i)or 0,e["darkGold_cost_coin"],"ui_1763",true)end function _getDarkGoldAttrRowId(a,b)return b end
function updateJieItem(a)if a.arm:isDarkGoldMax()then if a._amature and not tolua.isnull(a._amature)then a._amature:getAnimation():stop()a._amature:
removeFromParentAndCleanup(true)end a._amature=nil return end local b=a:getDarkGoldUpReader()local c,d=a:getDarkGoldRankMax()local e=a.arm[
"darkGold_rank"]*d for f=1,d do local g=a["item_jie"..(a.arm["darkGold_rank"]+1)]local h=b:getRowById(e+f)if f<=a.arm[
"darkGold_level"]then g:setImageBallGray(false,f)g:setData({},f)elseif f==a.select_level then local i=h["darkGold_attrs"]
local j=false if#i<=0 then i=h["darkGold_attrs_all"]j=true end g:setData(i,f,j)g:setImageBallGray(true,f)if a._amature and not tolua.isnull(a._amature)then a
._amature:getAnimation():stop()a._amature:removeFromParentAndCleanup(true)end a._amature=nil a._amature=a.UIEffectUtil:playArmature(
"anjinTX_dianliangtishi",nil,POSITION8[f],1,a["panel_rank"..(a.arm["darkGold_rank"]+1)],5)a._amature:setAnchorPoint(ccp(1,1))
a._amature:setRotation(f*45+90)else g:setData({},f)g:setImageBallGray(true,f)end end end function updateAttrValue(a)if a.arm:
isDarkGoldMax()then a:updateAttrLayer()a.label_attr_all:setText("")return end local b=a.arm:getNextDarkGoldRankAndLevel()
local c=a:getDarkGoldUpReader()local d,e=a:getDarkGoldRankMax()if b>=d then a.label_level_after:setText(lang("ui_3892"))
elseif a.select_level==e then a.label_level_after:setText(string.format(lang("translate_2307"),a.arm["darkGold_rank"]+1,0))
else a.label_level_after:setText(string.format(lang("translate_2307"),b,a.select_level))end local f=a.arm.darkGold_rank*e+a.
select_level local h=c:getRowById(a:_getDarkGoldAttrRowId(f))local i=h["darkGold_attrs_all"]or{}if#i>0 then a.
panel_attr_before:setVisible(false)a.panel_attr_after:setVisible(false)local j=string.format(lang("translate_2395"),h.morale)
..lang("translate_1773")local k=#i for l,m in pairs(i)do local n=g.databaseManager.affixReader:getName(m[1])j=j..n..": "..m[2
]if l<k then j=j.."\n"end end a.label_attr_all:setText(j)local o,p=a.arm:getDarkGoldRankAndLevel()local q,r=a.ArmDarkGoldUtil
:getAttr(a.arm,o,p)a.attrMap_before=r local s,t=a.arm:getNextDarkGoldRankAndLevel()a.attrMap_after=a.ArmDarkGoldUtil:getAttr(
a.arm,s,t)else a:updateAttrLayer()end end _B(_M,"showUpDarkGoldOkPanel",135)function _sendToDarkGoldRpc(a,b)return a._proxy:
sendArmToDarkGold(a.arm,b)end function onButtonToDarkGold(a)a.attrMap_before_temp=a.attrMap_before a.attrMap_after_temp=a.
attrMap_after local b=function()a:updateValue()a:updateArmBg()if a.arm:isDarkGoldMax()then a._btn_darkGold:setVisible(false)a
._lb_name:setText(a.arm["dbItem"]["name"])local b=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))a.
_lb_name:setColor(b)a._lb_class:setText(string.format("%s",a.arm["dbItem"]["item_class"]))end end local c if a.is_level_up
then c=function()a.select_level=a.arm["darkGold_level"]+1 a:playUpLevelEffect(b)end else c=function()a.select_level=a.arm[
"darkGold_level"]+1 a:playUpRankEffect(function()a:showUpDarkGoldOkPanel()b()end)end end if a:_sendToDarkGoldRpc(c)then a:
setCanOperate(false)end end function onQuickDarkGold(a)if a._quickDarkGold then return end if not a.arm or a.arm:isDarkGoldMax()then return end a._quickDarkGold=true a._quickDarkGoldSteps=0 a:setCanOperate(false)local function done()local n=a._quickDarkGoldSteps or 0 a._quickDarkGold=false if not tolua.isnull(a._panel)then a:setCanOperate(true)a:updateValue()a:updateArmBg()if a.btn_quickDarkGold then a.btn_quickDarkGold:setVisible(a._btn_darkGold:isVisible())end if a.arm:isDarkGoldMax()then a._btn_darkGold:setVisible(false)if a.btn_quickDarkGold then a.btn_quickDarkGold:setVisible(false)end a._lb_name:setText(a.arm["dbItem"]["name"])local c=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))a._lb_name:setColor(c)a._lb_class:setText(string.format("%s",a.arm["dbItem"]["item_class"]))end end if n>0 then g.alertSuspend:showAlert("Đã tăng Ám Kim nhanh +"..n.." bậc!")end end local function step()if tolua.isnull(a._panel)or not a.arm or a.arm:isDarkGoldMax()or a._quickDarkGoldSteps>=50 then done()return end a.select_level=a.arm["darkGold_level"]+1 local ok=a:_sendToDarkGoldRpc(function()a._quickDarkGoldSteps=(a._quickDarkGoldSteps or 0)+1 if not tolua.isnull(a._panel)then a.select_level=a.arm["darkGold_level"]+1 a:updateValue()a:updateArmBg()end step()end)if not ok then done()end end step()end _B(_M,"onPanelAttr",5013)function onPanelLevel(a,b)if a.arm["darkGold_level"]>=b then return end
a.select_level=b a:updateMaterials()a:updateAttrValue()a:updateJieItem()a:updateMidLayer()end function onPanelIcon(a,b)if a.
ArmConst.isArm(a.arm.type)then return a:onPanelIconArm(b)end local c,d=a:getDarkGoldRankMax()local e=a.arm.darkGold_rank*d+a.
select_level local f=a:getDarkGoldUpReader():getRowById(e)if f then local h=f["cost"..b][1]if h and h[2]then g.moduleManager.
open(g.panelNameConst.bagGuidePanel,{type="item",data=h[2]})end end end function onPanelIconArm(a,b)local c=a.arm.dbItem if c
then local d=c["darkGold_cost_item"][1][b]if d then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=d})
end end end function createEventTable(a)local b={Button_achievement_finish=function()a:onButtonToDarkGold()end,Button_back=
function()a:onButtonExit()end,Button_yulan=function()a:onButtonYulan()end,Panel_item1=function()a:onPanelIcon(1)end,
Panel_item2=function()a:onPanelIcon(2)end,}local c=a:getDarkGoldRankMax()for d=1,c do b["Panel_effect"..d]=function()a:
onPanelAttr(d)end end return b end function createTabSound(a)local b={Button_achievement_finish=g.soundConst.
SOUND_UI_NORMAL_CLICK,Button_back=g.soundConst.SOUND_UI_NORMAL_BACK,Button_yulan=g.soundConst.SOUND_UI_NORMAL_CLICK,
Panel_item1=g.soundConst.SOUND_CHAT_SEND_BTN,Panel_item2=g.soundConst.SOUND_CHAT_SEND_BTN,}local c=a:getDarkGoldRankMax()for
d=1,c do b["Panel_effect"..d]=g.soundConst.SOUND_CHAT_SEND_BTN end return b end end)_R(
"game/modules/armDarkGold/ArmDarkGoldProxy",function(...)module(...,_SC"BaseProxy",_PS)ArmConst=_RC"ArmConst"BagConsts=_RM
"bag.BagConst.BagConsts"_B(_M,"ins",951,"ctor",4935,"isArmCanToGold",8369,"sendArmToGold",5578)function sendArmToDarkGold(a,b
,c)if(a:isArmCanToDarkGold(b,true)==false)then return end g.network:sendMsg("forge.toDarkGoldArm",function(d,e)a:
onToDarkGold(d,e,b,c)end,{b.id})return true end _B(_M,"isArmCanToDarkGold",8290,"isTreasureCanToGold",8368,
"sendToGoldTreasure",5582,"isPetCanToGold",8326,"isPetCanToDarkGold",8318,"sendToGoldPet",5580,"isAwakeCanToDarkGold",8350,
"isTreasureCanToDarkGold",8397)function sendAwakeToDarkGold(a,b,c)if(a:isAwakeCanToDarkGold(b,true)==false)then return end g.
network:sendMsg("forge.toDarkGoldAwake",function(d,e)a:onToDarkGold(d,e,b,c)end,{b.id})return true end function
sendTreasureToDarkGold(a,b,c)if(a:isTreasureCanToDarkGold(b,true)==false)then return end g.network:sendMsg(
"forge.toDarkGoldTreasure",function(d,e)a:onToDarkGold(d,e,b,c)end,{b.id})return true end function sendPetToDarkGold(a,b,c)if
(a:isPetCanToDarkGold(b,true)==false)then return end g.network:sendMsg("forge.toDarkGoldPet",function(d,e)a:onToDarkGold(d,e,
b,c)end,{b.id})return true end _B(_M,"onToDarkGold",8158)end)_R("game/modules/armDarkGold/ArmDarkGoldUtil",function(...
)module(...,seeall("lib.Class"),_PS)ArmConst=_RC"ArmConst"function getAttr(a,b,c,d)local e=b["dbItem"]local f={}local h=b[
"type"]if ArmConst.isAwake(h)then local i=g.mainData.userdata.currentConfig["jewel_darkGold_number"]if c==i[1]then d=0 end
local j=c*(i[2])+d for k=1,j do local l=k local m=g.databaseManager.awakeDarkGoldUpReader:getRowById(l)local n=m[
"darkGold_attrs"]or{}for o,p in pairs(n)do a:_addValue(p[1],p[2],f)end a:_addValue(9999999,m.morale,f)local q=m[
"darkGold_attrs_all"]or{}for r,s in pairs(q)do a:_addValue(s[1],s[2],f)end end elseif ArmConst.isTreasure(h)then local t=g.
mainData.userdata.currentConfig["treasure_darkGold_number"]if c==t[1]then d=0 end local u=c*(t[2])+d for v=1,u do local w=v
local x=g.databaseManager.treasureDarkGoldUpReader:getRowById(w)local y=x["darkGold_attrs"]or{}for z,A in pairs(y)do a:
_addValue(A[1],A[2],f)end a:_addValue(9999999,x.morale,f)local B=x["darkGold_attrs_all"]or{}for C,D in pairs(B)do a:
_addValue(D[1],D[2],f)end end elseif ArmConst.isPet(h)then local E=g.mainData.userdata.currentConfig["pet_darkGold_number"]if
c==E[1]then d=0 end local F=c*(E[2])+d for G=1,F do local H=e.darkGold_attrs[G]local I=g.databaseManager.petDarkGoldUpReader:
getRowById(H)local J=I["darkGold_attrs"]or{}for K,L in pairs(J)do a:_addValue(L[1],L[2],f)end a:_addValue(9999999,I.morale,f)
local M=I["darkGold_attrs_all"]or{}for N,O in pairs(M)do a:_addValue(O[1],O[2],f)end end elseif ArmConst.isArm(h)then local P
=g.mainData.userdata.currentConfig["arm_dark_gold_num"]if c==P[1]then d=0 end local Q=c*(P[2])+d for R=1,Q do local S=e.
darkGold_attrs[R]local T=g.databaseManager.armDarkGoldUpReader:getRowById(S)local U=T["darkGold_attrs"]or{}for V,W in pairs(U
)do a:_addValue(W[1],W[2],f)end a:_addValue(9999999,T.morale,f)local X=T["darkGold_attrs_all"]or{}for Y,Z in pairs(X)do a:
_addValue(Z[1],Z[2],f)end end elseif ArmConst.isGodArm(h)then local aa=g.mainData.userdata.currentConfig[
"god_arm_darkGold_number"]if c==aa[1]then d=0 end local ab=c*(aa[2])+d for ac=1,ab do local ad=e.darkGold_attrs[ac]local ae=g
.databaseManager.godArmDarkGoldUpReader:getRowById(ad)local af=ae["darkGold_attrs"]or{}for ag,ah in pairs(af)do a:_addValue(
ah[1],ah[2],f)end a:_addValue(9999999,ae.morale,f)local ai=ae["darkGold_attrs_all"]or{}for aj,ak in pairs(ai)do a:_addValue(
ak[1],ak[2],f)end end end local al={}for am,an in pairs(f)do f[am]=math.floor(an)local ao={}ao[1]=am ao[2]=math.floor(an)
table.insert(al,ao)end local ap=function(a,b)return a[1]<=b[1]end table.sort(al,ap)return al,f end _B(_M,"_addValue",2891)end
)_R("game/modules/armDarkGold/AwakeDarkGoldPanel",function(...)module(...,_SM"armDarkGold.ArmDarkGoldPanel",_PS)arm=nil
function getJsonName(a)return"UI_jewel_darkGold_main"end _B(_M,"getDarkGoldRankMax",2845,"getDarkGoldUpReader",271,
"getEffectPos",543)function updateCondition(a)if(a.arm:isDarkGoldMax())then a._lb_gold_condition:setText(lang(
"translate_2396"))a._btn_darkGold:setVisible(false)else local b=g.mainData.userdata.currentConfig["jewel_darkGold_limit"]if(a
.arm.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_GOLD and a.arm.progress_level>=b)then a.can_up_gold=true a._btn_darkGold
:setVisible(true)a._lb_gold_condition:setText("")else local c=string.format(lang("translate_2397"),b)a._lb_gold_condition:
setText(c)a._btn_darkGold:setVisible(false)end end end _B(_M,"onPanelAttr",5013)function onButtonToDarkGold(a)a.
attrMap_before_temp=a.attrMap_before a.attrMap_after_temp=a.attrMap_after local b=function()a:updateValue()a:updateArmBg()if
a.arm:isDarkGoldMax()then a._btn_darkGold:setVisible(false)a._lb_name:setText(a.arm["dbItem"]["name"])local b=ccc3(g.
qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))a._lb_name:setColor(b)local c=g.qualityColourConst.
getQualityNameById(a.arm.dbItem.quality)a._lb_class:setText(string.format("%s",a.arm["dbItem"]["item_class"]))end end local c
=nil if(a.is_level_up)then c=function()a.select_level=a.arm["darkGold_level"]+1 a:playUpLevelEffect(b)end else c=function()a.
select_level=a.arm["darkGold_level"]+1 a:playUpRankEffect(function()a:showUpDarkGoldOkPanel()b()end)end end if a._proxy:
sendAwakeToDarkGold(a.arm,c)then a:setCanOperate(false)end end function _sendToDarkGoldRpc(a,b)return a._proxy:sendAwakeToDarkGold(a.arm,b)end _B(_M,"getName",351)end)_R(
"game/modules/armDarkGold/PetDarkGoldJieItem",function(...)module(...,_SU"BaseUI",_PS)UIEffectUtil=_RU"UIEffectUtil"_B(_M,
"dispose",224,"ctor",2323)function initLayout(a)a._panel=g.baseJsonUI:new("UI_pet_darkGold_eight_cell")a:setSize(a._panel:
getSize())a:addChild(a._panel)a._labelAttr={{},{},{},{},{},{},{},{}}a._panelAttr={}a._imageDark={}a._imageLight={}for b=1,8
do a._imageDark[b]=a._panel:getUIByName("Image_dark"..b)a._imageLight[b]=a._panel:getUIByName("Image_light"..b)a._imageLight[
b]:setVisible(false)a._panelAttr[b]=a._panel:getUIByName("Panel_attr"..b)a._panelAttr[b]:setVisible(false)for c=1,4 do a.
_labelAttr[b][c]=a._panel:getUIByName("Label_attr"..b..c)g.util.addLabelStroke(a._labelAttr[b][c],ccc3(0,0,0))end end end _B(
_M,"setData",4030,"updateLayout",7829,"setImageBallGray",3414,"createInstance",239)end)_R(
"game/modules/armDarkGold/PetDarkGoldPanel",function(...)module(...,_SM"armDarkGold.ArmDarkGoldPanel",_PS)BaseItemBigIcon=_RS
"itemIcon.BaseItemBigIcon"PetDarkGoldJieItem=_RM"armDarkGold.PetDarkGoldJieItem"arm=nil function getJsonName(a)return
"UI_pet_darkGold_main"end _B(_M,"getDarkGoldRankMax",2847,"getDarkGoldUpReader",273,"getEffectPos",543,"addArmBg",5949,
"updateCondition",7675,"onPanelAttr",7342,"onButtonToDarkGold",8034,"getName",456,"updateMaterials",8394,"onPanelIcon",6847,
"initJieItem",6722,"updateJieItem",8241)function _sendToDarkGoldRpc(a,b)return a._proxy:sendPetToDarkGold(a.arm,b)end function updateAttrValue(a)if a.arm:isDarkGoldMax()then a:updateAttrLayer()a.
label_attr_all:setText("")else local b,c=a.arm:getNextDarkGoldRankAndLevel()local d=a:getDarkGoldUpReader()local e,f=a:
getDarkGoldRankMax()if b>=e then a.label_level_after:setText(lang("ui_3892"))elseif a.select_level==f then a.
label_level_after:setText(string.format(lang("translate_2307"),a.arm["darkGold_rank"]+1,0))else a.label_level_after:setText(
string.format(lang("translate_2307"),b,a.select_level))end local h=a.arm.darkGold_rank*f+a.select_level local i=a.arm.dbItem.
darkGold_attrs[h]local j=d:getRowById(i)local k=j["darkGold_attrs_all"]or{}if#k>0 then a.panel_attr_before:setVisible(false)a
.panel_attr_after:setVisible(false)local l=lang("translate_1773")l=string.format(lang("translate_2395"),j.morale)..l local m=
#k for n,o in pairs(k)do local p=g.databaseManager.affixReader:getName(o[1])l=l..p..": "..o[2]if n<m then l=l.."\n"end end a.
label_attr_all:setText(l)local q,r=a.arm:getDarkGoldRankAndLevel()local s,t=ArmDarkGoldUtil:getAttr(a.arm,q,r)a.
attrMap_before=t local u,v=a.arm:getNextDarkGoldRankAndLevel()local w=ArmDarkGoldUtil:getAttr(a.arm,u,v)a.attrMap_after=w
else a:updateAttrLayer()end end end function updateGift(a)if(a.arm:isDarkGoldMax())then a.panel_gold_gift:setVisible(false)
return end local b=g.mainData.userdata.currentConfig["pet_darkGold_number"]if a.arm.darkGold_rank==b[1]-1 then a.
giftUnlockImg:loadTexture(g.resPathConst.PublicSource.."word/".."public_word_jinengjiesuo.png")local c=a.arm["dbItem"].
darkGold_skill local d=g.databaseManager.skillPetReader:getRowById(c)a.panel_gold_gift:setVisible(true)a.label_gift_name:
setText(string.format(lang("translate_2332"),d["name"],b[1]))a.label_gift_des:setText(d["des"])else local e,f=a.arm:
getNextDarkGoldGift()if(e)then local h=g.databaseManager.herogiftReader:getRowById(e)a.panel_gold_gift:setVisible(true)a.
label_gift_name:setText(string.format(lang("translate_2332"),h["name"],f))a.label_gift_des:setText(h["des"])else a.
panel_gold_gift:setVisible(false)end end end _B(_M,"showUpDarkGoldOkPanel",7456)end)_R(
"game/modules/armDarkGold/SpiritDarkGoldPanel",function(...)module(...,_SU"BasePanel",_PS)BaseItemSlot=_RU"slot.BaseItemSlot"
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"SpiritProxy=_RM"heroSpirit.SpiritProxy"UIEffectUtil=_RU"UIEffectUtil"
SpiritItemIcon=_RS"itemIcon.SpiritItemIcon"SpiritUtil=_RM"heroSpirit.SpiritUtil"_B(_M,"ctor",6260,"clear",1679)function
loadRes(a)g.assetManager:loadRes("common/zhanhun_jinTX_bg_down")g.assetManager:loadRes("common/zhanhun_jinTX_bg_up")g.
assetManager:loadRes("common/zhanhun_anjinTX_bg_down")g.assetManager:loadRes("common/zhanhun_anjinTX_bg_up")end function
removeRes(a)g.assetManager:removeRes("common/zhanhun_jinTX_bg_down")g.assetManager:removeRes("common/zhanhun_jinTX_bg_up")g.
assetManager:removeRes("common/zhanhun_anjinTX_bg_down")g.assetManager:removeRes("common/zhanhun_anjinTX_bg_up")end _B(_M,
"regNote",1428,"removeNote",841)function initLayout(a)a.panel=g.baseJsonUI:new("UI_spirit_darkgold")a.panel:addEvent(a:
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
function initData(a)a.id_before=a.arm["dbItem"]["id"]local b=a.arm["dbItem"]["id"]if a.arm.darkGold_rank==g.mainData.userdata
.currentConfig["spirit_darkgold_num"]-1 then b=a.arm["dbItem"]["after_darkgold"]end a:addArmBg(a.arm["dbItem"]["id"],b)a:
addArmature(a.arm["dbItem"]["id"],b)a:addMaterial()local c=a.arm["dbItem"]["name"]if a.arm.darkGold_rank>0 and a.arm.dbItem.
quality<8 then c=c.."（"..lang("number_"..a.arm.darkGold_rank)..lang("translate_3093")end a.label_name1:setText(c)a.
label_name1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality)))local d=SpiritUtil.calculateAttr(a
.arm["dbItem"],a.arm.reinforce_level,a.arm.progress_level,a.arm.gold_rank,a.arm.darkGold_rank)a.beforeAttr=d for e=1,4 do if
d[e]then a["label_name_attr"..e]:setText(g.databaseManager.affixReader:getRowById(d[e][1])["display_name"]..":")a[
"label_attr_num"..e]:setText(d[e][2])else a["label_name_attr"..e]:setVisible(false)a["label_attr_num"..e]:setVisible(false)
end end for f=1,g.mainData.userdata.currentConfig["spirit_darkgold_num"]do a["image_level"..f]:setVisible(a.arm.darkGold_rank
>=f)end local h=g.itemFactory:getRecord(b)c=h["name"]if h.quality<8 then c=c.."（"..lang("number_"..a.arm.darkGold_rank+1)..
lang("translate_3093")end a.label_name2:setText(c)a.label_name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(h.
quality)))if a.arm.darkGold_rank>=g.mainData.userdata.currentConfig["spirit_darkgold_num"]then for i=1,4 do a[
"label_name_attrAfter"..i]:setVisible(false)a["label_attrAfter_num"..i]:setVisible(false)end a.imageGiftTitle1:setVisible(
true)a.labelGiftName1:setVisible(true)a.labelGiftDes1:setVisible(true)a.imageGiftTitle2:setVisible(false)a.labelGiftName2:
setVisible(false)a.labelGiftDes2:setVisible(false)a:setGift(a.labelGiftName1,a.labelGiftDes1,a.arm.dbItem.darkgold_gift)a.
label_lv:setText(a.arm["reinforce_level"])a.label_lvAfter2:setText("")a.label_name_lvAfter:setText(lang("translate_3094"))a.
label_name_lvAfter:setAnchorPoint(ccp(0.5,0.5))return else a.imageGiftTitle1:setVisible(false)a.labelGiftName1:setVisible(
false)a.labelGiftDes1:setVisible(false)end a.label_zizhi1:setText(a.arm.dbItem["quality"])a.label_zizhi2:setText(h["quality"]
)a.label_lv:setText(a.arm["reinforce_level"])a.label_lvAfter2:setText(a.arm["reinforce_level"])local j if a.arm.darkGold_rank
+1>=g.mainData.userdata.currentConfig["spirit_darkgold_num"]then a.imageGiftTitle2:setVisible(true)a.labelGiftName2:
setVisible(true)a.labelGiftDes2:setVisible(true)a:setGift(a.labelGiftName2,a.labelGiftDes2,a.arm.dbItem.darkgold_gift)j=
SpiritUtil.calculateAttr(g.itemFactory:getRecord(a.arm["dbItem"]["after_darkgold"]),a.arm.reinforce_level,a.arm.
progress_level,a.arm.gold_rank,g.mainData.userdata.currentConfig["spirit_darkgold_num"])else a.imageGiftTitle2:setVisible(
false)a.labelGiftName2:setVisible(false)a.labelGiftDes2:setVisible(false)j=SpiritUtil.calculateAttr(g.itemFactory:getRecord(a
.arm["dbItem"]["id"]),a.arm.reinforce_level,a.arm.progress_level,a.arm.gold_rank,a.arm.darkGold_rank+1)end a.afterAttr=j for
k=1,4 do if j[k]then a["label_name_attrAfter"..k]:setText(g.databaseManager.affixReader:getRowById(j[k][1])["display_name"]..
":")a["label_attrAfter_num"..k]:setText(j[k][2])else a["label_name_attrAfter"..k]:setVisible(false)a["label_attrAfter_num"..k
]:setVisible(false)end end end function createEventTable(a)local b={}b["Button_toRed"]=function()a:onButtonToDarkGold()end b[
"Button_exit"]=function()a:onButtonExit()end b["Panel_touch"]=function()a:onPanelTouch()end b["Panel_icon1"]=function()a:
onPanelIcon(1)end b["Panel_icon2"]=function()a:onPanelIcon(2)end b["Panel_icon3"]=function()a:onPanelIcon(3)end b[
"Panel_icon4"]=function()a:onPanelIcon(4)end return b end _B(_M,"createTabSound",5221)function onPanelIcon(a,b)local c=
SpiritUtil.calculateCostByDarkGoldRank(a.arm.darkGold_rank+1,a.arm["dbItem"])local d=c[b]if(d)then g.moduleManager.open(g.
panelNameConst.bagGuidePanel,{type="item",data=d[1]})end end function onPanelTouch(a)g.moduleManager.open(g.panelNameConst.
spiritPopPanel,{tid=a.arm["dbItem"]["after_darkgold"]or a.arm["dbItem"]["id"]})end _B(_M,"addArmBg",6736)function
addArmature(a,b,c)local d=g.itemFactory:getRecord(b)local e=g.itemFactory:getRecord(c)for f=1,4 do if a["eff"..f]then a["eff"
..f]:getAnimation():stop()a["eff"..f]:removeFromParentAndCleanup(true)end end if d.quality>=8 then a.eff1=UIEffectUtil:
playArmature("zhanhun_anjinTX_bg_down",nil,ccp(0,0),0,a.panelEffect1,nil,nil,nil,1)a.eff2=UIEffectUtil:playArmature(
"zhanhun_anjinTX_bg_up",nil,ccp(0,0),0,a.panelEffect1,nil,nil,nil,1)else a.eff1=UIEffectUtil:playArmature(
"zhanhun_jinTX_bg_down",nil,ccp(0,0),0,a.panelEffect1)a.eff2=UIEffectUtil:playArmature("zhanhun_jinTX_bg_up",nil,ccp(0,0),0,a
.panelEffect1)end if e.quality>=8 then a.eff3=UIEffectUtil:playArmature("zhanhun_anjinTX_bg_down",nil,ccp(0,0),0,a.
panelEffect2,nil,nil,nil,1)a.eff4=UIEffectUtil:playArmature("zhanhun_anjinTX_bg_up",nil,ccp(0,0),0,a.panelEffect2,nil,nil,nil
,1)else a.eff3=UIEffectUtil:playArmature("zhanhun_jinTX_bg_down",nil,ccp(0,0),0,a.panelEffect2)a.eff4=UIEffectUtil:
playArmature("zhanhun_jinTX_bg_up",nil,ccp(0,0),0,a.panelEffect2)end end _B(_M,"setGift",4416)function addMaterial(a)local b=
SpiritUtil.calculateCostByDarkGoldRank(a.arm.darkGold_rank+1,a.arm["dbItem"])for c=1,4 do local d=b[c]if d then a[
"panel_icon"..c]:setVisible(true)local e=g.itemFactory:getRecord(d[1])a["slot"..c]:addContent(d[1])local f local h=g.
itemFactory:getItemTypeByTid(d[1])if g.itemConsts.ITEM_TYPE_SPIRIT==h then f=a.proxy:getSpiritMaterialNum(d[1],a.arm,true)
else f=g.mainData.bagData:getNumByTempId(d[1])end a[string.format("label_icon%s_name",c)]:setText(e["name"])a[string.format(
"label_icon%s_num",c)]:setText(string.format("%s/%s",f,d[2]))local i=f<d[2]if(i)then a[string.format("label_icon%s_num",c)]:
setColor(ccc3(0xdc,0x37,0x37))else a[string.format("label_icon%s_num",c)]:setColor(ccc3(0xff,0xf8,0xd0))end else a[
"panel_icon"..c]:setVisible(false)end end if a.arm.darkGold_rank>=g.mainData.userdata.currentConfig["spirit_darkgold_num"]
then a.button_toRed:setVisible(false)a.label_cost_num:setVisible(false)return end a.label_cost_num:setText(a.arm["dbItem"][
"darkgold_cost_coin"])local j=g.mainData.userdata.copper<a.arm["dbItem"]["darkgold_cost_coin"]if(j)then a.label_cost_num:
setColor(ccc3(0xdc,0x37,0x37))else a.label_cost_num:setColor(ccc3(0xff,0xf8,0xd0))end end _B(_M,"onButtonExit",143)function
onButtonToDarkGold(a)local b=function()local b if a.arm.dbItem.quality==8 then b=a.arm.dbItem.darkgold_gift end g.
moduleManager.open(g.panelNameConst.spiritToRedOkPanel,{arm=a.arm,id_before=a.id_before,attrs={before=a.beforeAttr,after=a.
afterAttr},gift=b,callback=function(...)end})a:initData()end a.proxy:sendToDarkGold(a.arm,b)end function getName(a)return g.
panelNameConst.spiritDarkGoldPanel end end)_R("game/modules/armDarkGold/TreasureDarkGoldPanel",function(...)module(...,_SM
"armDarkGold.ArmDarkGoldPanel",_PS)BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"arm=nil function getJsonName(a)return
"UI_treasure_darkGold_main"end _B(_M,"getDarkGoldRankMax",2848,"getDarkGoldUpReader",275,"getEffectPos",543,"addArmBg",5949)
function updateCondition(a)if a.arm:isDarkGoldMax()then a._lb_gold_condition:setText(lang("translate_2396"))a._btn_darkGold:
setVisible(false)elseif a.arm.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_GOLD then a._lb_gold_condition:setText(lang(
"translate_2476"))a._btn_darkGold:setVisible(false)else local b=g.mainData.userdata.currentConfig["treasure_darkGold_limit"]
if a.arm.reinforce_level>=b[1]and a.arm.progress_level>=b[2]then a.can_up_gold=true a._btn_darkGold:setVisible(true)a.
_lb_gold_condition:setText("")else local c=lang("translate_2477")if a.arm.reinforce_level<b[1]then c=string.format(lang(
"translate_2478"),c,b[1])end if a.arm.progress_level<b[2]then c=string.format(lang("translate_2479"),c,b[2])end a.
_lb_gold_condition:setText(c)a._btn_darkGold:setVisible(false)end end end _B(_M,"onPanelAttr",7343,"onPanelAttrTest",7174)
function onButtonToDarkGold(a)a.attrMap_before_temp=a.attrMap_before a.attrMap_after_temp=a.attrMap_after local b=function()a
:updateValue()a:updateArmBg()if a.arm:isDarkGoldMax()then a._btn_darkGold:setVisible(false)a._lb_name:setText(a.arm["dbItem"]
["name"])local b=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))a._lb_name:setColor(b)local c=g.
qualityColourConst.getQualityNameById(a.arm.dbItem.quality)a._lb_class:setText(string.format("%s",a.arm["dbItem"][
"item_class"]))end end local c=nil if(a.is_level_up)then c=function()a.select_level=a.arm["darkGold_level"]+1 a:
playUpLevelEffect(b)end else c=function()a.select_level=a.arm["darkGold_level"]+1 a:playUpRankEffect(function()a:
showUpDarkGoldOkPanel()b()end)end end if a._proxy:sendTreasureToDarkGold(a.arm,c)then a:setCanOperate(false)end end _B(_M,
"getName",492,"updateMaterials",8391,"onPanelIcon",7401)function _sendToDarkGoldRpc(a,b)return a._proxy:sendTreasureToDarkGold(a.arm,b)end end)_R("game/modules/armDarkGold/component/ArmDarkGoldAttrItemAttr",
function(...)module(...,_SU"BaseUI",_PS)ArmDarkGoldUtil=_RM"armDarkGold.ArmDarkGoldUtil"_B(_M,"ctor",152,"initLayout",3894)
function setData(a,b)local c=a.panel:getSize()a.data=b a.panel:getUIByName("Label_layer_before"):setText(string.format(lang(
"translate_1776"),b["rank"]-1))a.panel:getUIByName("Label_layer_after"):setText(string.format(lang("translate_1776"),b["rank"
]))local d,e=ArmDarkGoldUtil:getAttr(b.arm,b["rank"]-1,0)local f=ArmDarkGoldUtil:getAttr(b.arm,b["rank"],0)for h=1,5 do local
i=f[h]local j=a.panel:getUIByName("Image_jiantou"..h+2)local k=a.panel:getUIByName("Label_attr_name"..h)local l=a.panel:
getUIByName("Label_attr_before"..h)local m=a.panel:getUIByName("Label_attr_after"..h)if i then local n=i[1]local o=i[2]local
p if n==9999999 then p=lang("translate_2327")else p=g.databaseManager.affixReader:getName(n)end k:setText(p)l:setText(e[n]or
0)m:setText(o)j:setVisible(true)else k:setText("")l:setText("")m:setText("")j:setVisible(false)end end end _B(_M,
"createInstance",239)end)_R("game/modules/armDarkGold/component/ArmDarkGoldAttrItemCost",function(...)module(...,_SU"BaseUI",
_PS)_B(_M,"ctor",152,"initLayout",7259)function setData(a,b)local c=a.panel:getSize()a.data=b a.rank=b.rank-1 a.arm=b.arm
local d=a.arm.dbItem["darkGold_cost_item"][1][1]local e=a.arm.dbItem["darkGold_cost_num"]local f=a.arm.dbItem[
"darkGold_cost_item"][1][2]local h=a.arm.dbItem["darkGold_cost_num"]for i=1,8 do local j=a.rank if i==8 then j=j+1 end a[
"_lblLevel"..i]:setText(string.format(lang("translate_2457"),j,i%8))a["_lblItemName"..i]:setText(g.itemFactory:getRecord(d).
name)a["_lblNum"..i]:setText("×"..e[a.rank*8+i][1])end a["_lblItemName9"]:setText(g.itemFactory:getRecord(f).name)a[
"_lblNum9"]:setText("×"..h[a.rank*8+8][2])end _B(_M,"createInstance",239)end)_R(
"game/modules/armDarkGold/component/ArmDarkGoldAttrItemGift",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152,
"initLayout",4912)function setData(a,b,c,d)local e=0 local f=150 c=c or 0 d=d or{}local h=nil local i=nil for j=#b,1,-1 do
local k=b[j]local l,m=k[1],k[2]if c>=l then if d[l]then h=ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe))i="bebebe"else
h=ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))i="42cd46"end else h=ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe
))i="bebebe"end local n=g.databaseManager.herogiftReader:getRowById(m)local o=a:_creatLabelName(h,n["name"])a._container:
addChild(o)local p=n.des or lang("heroFormation_2")local q if c>=l then q=string.format("<tp=1,c=%s,fs=22,>%s@|",i,p)else q=
string.format(lang("translate_2328"),l,i,p)end local r=a:_creatLabelDes(q)a._container:addChild(r)e=e+r:getTextHeight()+7 o:
setPosition(ccp(35,e))r:setPosition(ccp(f,e))end e=e+3 a.titlePanel:setPositionY(e)local s=10 a:setSize(CCSize(a.panel:
getSize().width,e+a.titlePanel:getSize().height+s))end _B(_M,"_creatLabelName",4894,"_creatLabelDes",6129,"createInstance",
239)end)_R("game/modules/armDarkGold/component/JewelDarkGoldAttrItemCost",function(...)module(...,_SU"BaseUI",_PS)_B(_M,
"ctor",152,"initLayout",7259)function setData(a,b)local c=a.panel:getSize()a.data=b a.rank=b.rank-1 for d=1,8 do local e=g.
databaseManager.awakeDarkGoldUpReader:getRowById(a.rank*8+d)local f=a.rank if d==8 then f=f+1 end a["_lblLevel"..d]:setText(
string.format(lang("translate_2457"),f,d%8))a["_lblItemName"..d]:setText(g.itemFactory:getRecord(e.cost1[1][2]).name)a[
"_lblNum"..d]:setText("×"..e.cost1[1][3])end local h=g.databaseManager.awakeDarkGoldUpReader:getRowById(a.rank*8+8)a[
"_lblItemName9"]:setText(g.itemFactory:getRecord(h.cost2[1][2]).name)a["_lblNum9"]:setText("×"..h.cost2[1][3])end _B(_M,
"createInstance",239)end)_R("game/modules/armDarkGold/component/PetDarkGoldAttrItemCost",function(...)module(...,_SU"BaseUI",
_PS)_B(_M,"ctor",152,"initLayout",7259)function setData(a,b)local c=a.panel:getSize()a.data=b a.rank=b.rank-1 a.arm=b.arm
local d=a.arm.dbItem.darkGold_cost_item1 local e=a.arm.dbItem.darkGold_cost_num1 local f=a.arm.dbItem.darkGold_cost_item2
local h=a.arm.dbItem.darkGold_cost_num2 for i=1,8 do local j=a.rank if i==8 then j=j+1 end a["_lblLevel"..i]:setText(string.
format(lang("translate_2457"),j,i%8))a["_lblItemName"..i]:setText(g.itemFactory:getRecord(d).name)a["_lblNum"..i]:setText(
"×"..e[a.rank*8+i])end a["_lblItemName9"]:setText(g.itemFactory:getRecord(f[a.rank+1]).name)a["_lblNum9"]:setText("×"..h[a.
rank+1])end _B(_M,"createInstance",239)end)_R("game/modules/armDarkGold/component/PetDarkGoldItemSkill",function(...)module(
...,_SU"BaseUI",_PS)PetGoldItemSkillItem=_RM"armDarkGold.component.PetDarkGoldItemSkillItem"_B(_M,"ctor",152)function
initLayout(a)a.panel=g.baseJsonUI:new("UI_pet_darkGold_anjin_skill_title")a:addChild(a.panel)a:setSize(a.panel:getSize())a.
titlePanel=a.panel:getUIByName("Panel_4")a._container=a.panel:getUIByName("Panel_container")end _B(_M,"createInstance",239,
"setData",1265,"addSkillItem",7527,"update",2)end)_R("game/modules/armDarkGold/component/PetDarkGoldItemSkillItem",function(
...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new("UI_pet_darkGold_skill_cell")a
:addChild(a.panel)a:setSize(a.panel:getSize())a.label_name=a.panel:getUIByName("Label_name")a.label_name2=a.panel:
getUIByName("Label_name2")a.label_des=a.panel:getUIByName("Label_des")a.panel_attr=a.panel:getUIByName("Panel_attr")a.
image_skill=a.panel:getUIByName("Image_skill")for b=1,4 do a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)a[
"label_attr"..b]:setText(" ")end end _B(_M,"creatStarLayer",7170,"setSkillId",8330,"getSkillValue",4143,"getSkillDes",6262,
"getSkillNextLevelRequire",3846,"createInstance",239)end)_R("game/modules/armDarkGold/component/SpiritDarkGoldAttrItem",
function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152,"initLayout",4912)function setData(a,b,c)local d=0 local e=30 local
f=g.mainData.userdata.currentConfig["spirit_darkgold_num"]local h=nil local i=nil local j=b.dbItem local k={}for l=1,f do
local m=function(a)return g.databaseManager.affixReader:getRowById(a)["display_name"]end if j["darkgold_add"..l]and j[
"darkgold_per_add"..l]then local n=""for o=1,#j["darkgold_add"..l]do n=n..string.format("%s+%s，%s+%s%%。",m(j[
"darkgold_add"..l][o][1]),j["darkgold_add"..l][o][2],m(j["darkgold_per_add"..l][o][1]),j["darkgold_per_add"..l][o][2]/100)end
table.insert(k,{l,n})end end table.insert(k,{f,lang("translate_2550")..g.databaseManager.herogiftReader:getRowById(j.
darkgold_gift).des})for p=c or f,1,-1 do local q=k[p]local r,s=q[1],q[2]if c and c>=r then h=ccc3(g.colorConst.getRGB(g.
colorConst.color_42cd46))i="42cd46"else h=ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe))i="bebebe"end local t if c and
c>=r then t=string.format("<tp=1,c=%s,fs=22,>%s@|",i,s)else t=string.format(lang("translate_3092"),r,i,s)end if c==nil or c>=
r then local u=a:_creatLabelDes(t)a._container:addChild(u)d=d+u:getTextHeight()+7 u:setPosition(ccp(e,d))end end d=d+3 a.
titlePanel:setPositionY(d)local v=10 a:setSize(CCSize(a.panel:getSize().width,d+a.titlePanel:getSize().height+v))end _B(_M,
"_creatLabelName",4894,"_creatLabelDes",6130,"createInstance",239)end)_R(
"game/modules/armDarkGold/component/TreasureDarkGoldAttrItemCost",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152,
"initLayout",7259)function setData(a,b)local c=a.panel:getSize()a.data=b a.rank=b.rank-1 local d if b.arm.type==5 then d=
"_ma"else d="_yin"end for e=1,8 do local f=g.databaseManager.treasureDarkGoldUpReader:getRowById(a.rank*8+e)local h=a.rank if
e==8 then h=h+1 end a["_lblLevel"..e]:setText(string.format(lang("translate_2457"),h,e%8))a["_lblItemName"..e]:setText(g.
itemFactory:getRecord(f["cost1"..d][1][2]).name)a["_lblNum"..e]:setText("×"..f["cost1"..d][1][3])end local i=g.
databaseManager.treasureDarkGoldUpReader:getRowById(a.rank*8+8)a["_lblItemName9"]:setText(g.itemFactory:getRecord(i.cost2[1][
2]).name)a["_lblNum9"]:setText("×"..i.cost2[1][3])end _B(_M,"createInstance",239)end)
