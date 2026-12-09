local _P=require("packs.init")local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P
.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru _R(
"game/modules/brochure/gildGold/BrochureGildGoldGiftPanel",function(...)module(...,_SU"BasePanel",_PS)BrochureProxy=_RM
"brochure.ext.BrochureProxy"FormationTipUtil=_RM"heroFormation.FormationTipUtil"_B(_M,"dispose",224)function ctor(a,b,c) super.ctor(a)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end super
.ctor(a,b,c)a.arm=c[1]a.preview=c[2]a.proxy=BrochureProxy:ins()a.indexTab=(a.arm.dbItem.gildGoldgift or a.arm.dbItem.gildgift
)[a.preview or a.arm.gildGoldRoute]a:initLayout()end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_brochure_gildGold_gift")a:addWidget(a.panel)a.listView=a.panel:getUIByName("ListView_85")a.labelPoint=a.panel:
getUIByName("Label_giftpoint")a.panel:getUIByName("Panel_top"):setTouchEnabled(false)a.panelGift=g.baseJsonUI:new(
"UI_pet_gildGold_gift_cell")a.listView:pushBackCustomItem(a.panelGift)g.util.addLabelStroke(a.labelPoint,ccc3(0x9e,0x29,0x1b)
)for b=1,17 do a["skillIcon"..b]=a.panelGift:getUIByName("Image_skill"..b.."icon")a["skillIcon"..b]:setTouchEnabled(true)a[
"lbSkillLv"..b]=a.panelGift:getUIByName("Label_skill"..b)g.util.addLabelStroke(a["lbSkillLv"..b])end a.panel:addEvent(a:
createEventTable1())a.panel:addTouchBeginSoundMap(a:createTabSound1())a.panelGift:addEvent(a:createEventTable2())a.panelGift:
addTouchBeginSoundMap(a:createTabSound2())a:updateUI()end _B(_M,"createEventTable1",5654,"createTabSound1",4368,
"createEventTable2",4112,"createTabSound2",3611)function resetGift(a)if a.preview then return end g.moduleManager.open(g.
panelNameConst.brochureGildGoldChangeRoutePanel,{a.arm,nil,function()a.proxy:brochureResetGildGoldGift(a.arm,function()
AudioEngine.playEffectByID(428)g.alertSuspend:showAlert(lang("dota_reset_ok"))FormationTipUtil:showFcTip()a:close()end)end})
end function onIcon(a,b)g.moduleManager.open(g.panelNameConst.brochureGildGoldGiftDetailPanel,{a.arm,a.indexTab[b],a.preview,
function()a:updateUI()end})end function updateUI(a)a.labelPoint:setText(lang("translate_3129")..(a.arm._gildGoldGiftPoint-a.
arm._gildGoldGiftPointUsed))for b=1,17 do local c=g.databaseManager.brochureGildGoldGiftReader:getRowById(a.indexTab[b])a[
"skillIcon"..b]:loadTexture(string.format("%sbrochureGildGold/%s.png",g.resPathConst.Icon,c.icon))local d=a.arm.gildGoldGifts
[a.indexTab[b]]or 0 a["lbSkillLv"..b]:setText(d.."/"..c.level)g.util:shader(a["skillIcon"..b],(d>0 or a.proxy:
isBrochureCanAddGildGoldGift(a.arm,a.indexTab[b]))and 0 or 1,true)end end function getName(a)return g.panelNameConst.
brochureGildGoldGiftPanel end end)_R("game/modules/brochure/gildGold/BrochureGildGoldNewArmCell",function(...)module(...,_SU
"BaseUI",_PS)BaseItemWithNameIcon=_RS"itemIcon.BaseItemWithNameIcon"HalidomConst=_RC"HalidomConst"BrochureProxy=_RM
"brochure.ext.BrochureProxy"_B(_M,"createInstance",199,"ctor",3537)function _initLayout(a)a.panel=g.baseJsonUI:new(
"UI_brochure_gildgold_tianfu_cell")a:addChild(a.panel)a.img_gem=a.panel:getUIByName("Image_gem")a.panel_attrs=a.panel:
getUIByName("Panel_attrs")a.Label_att_name=a.panel:getUIByName("Label_att_name")a.Label_att_name:setVisible(false)a.lbName=
Label:create()a.lbName:setFontSize(18)a.lbName:setColor(ccc3(0xff,0xff,0xff))a.lbName:setAnchorPoint(CCPoint(0.5,0))a.lbName:
setText(" ")a.lbName:setPosition(ccp(0,-60))a.img_gem:addChild(a.lbName)g.util.addLabelStrokeHex(a.lbName,"000000")a.img_gem:
setPositionX(a.img_gem:getPositionX()+10)a.panel_attrs:setPositionX(a.panel_attrs:getPositionX()+10)a:setSize(CCSize(a.panel:
getSize().width,a.panel:getSize().height+10))end function setData(a,b,c,d)a.item=b a.gift_id=d local e=g.databaseManager.
brochureGildGoldGiftReader:getRowById(d)a.img_gem:loadTexture(string.format("%sbrochureGildGold/%s.png",g.resPathConst.Icon,e
.icon))a.lbName:setText(e.name)a:addAttr()end _B(_M,"addAttr",3208,"createAttribute",6807)function createLabel(a)local b={}
local c=a.item.gildGoldGifts[a.gift_id]or 0 local d=g.databaseManager.brochureGildGoldGiftReader:getRowById(a.gift_id)if c<=0
and a.proxy:isBrochureCanAddGildGoldGift(a.item,a.gift_id)==false then local e=d.groupid local f=d.limit local h={[1]=lang(
"ui_1016"),[2]=lang("ui_791"),[3]=lang("translate_3123"),}local i=h[e]local j={}j.text=string.format(lang("translate_4524"),f
,i)j.color=ccc3(0xff,0xc8,0x5c)table.insert(b,j)end local k={}k.text=g.databaseManager.herogiftReader:getRowById(d.giftid[1])
.des k.color=ccc3(0xff,0xff8,0xd0)table.insert(b,k)local l={["type"]=1,["fontSize"]=22}local m=g.richTextUtil:
createRichTextFromTable(b,CCSize(300,100),l)m:setAnchorPoint(ccp(0,0))return m end _B(_M,"dispose",224)end)_R(
"game/modules/brochure/gildGold/BrochureGildGoldNewArmPanel",function(...)module(...,_SU"BasePanel",_PS)
ArmPurpleGoldAttrItemGift=_RM"armPurpleGold.component.ArmPurpleGoldAttrItemGift"ArmDarkGoldAttrItemGift=_RM
"armDarkGold.component.ArmDarkGoldAttrItemGift"ArmGoldAttrItemGift=_RM"armGold.component.ArmGoldAttrItemGift"ArmJiBanPanel=
_RU"itemsTipsUI.arm.components.ArmJiBanPanel"GodArmInfoItemUnion=_RM"godArm.component.attr.GodArmInfoItemUnion"
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"ArmConst=_RC"ArmConst"ArmFragmentDetailCell=_RU
"itemsTipsUI.armFragment.components.ArmFragmentDetailCell"ArmDetailSuitCell=_RU"itemsTipsUI.arm.components.ArmDetailSuitCell"
ArmDetailInfoCell=_RU"itemsTipsUI.arm.components.ArmDetailInfoCell"ArmJiBanPanel=_RU
"itemsTipsUI.arm.components.ArmJiBanPanel"ArmStarMasterCell=_RU"itemsTipsUI.arm.components.ArmStarMasterCell"ArmStarGiftCell=
_RU"itemsTipsUI.arm.components.ArmStarGiftCell"TreasureGiftPanel=_RU"itemsTipsUI.arm.components.TreasureGiftPanel"
PetGoldItemSkill=_RM"armTrayGold.component.PetTrayGoldItemSkill"TemplateItem=_RS"item.TemplateItem"
ArmPurpleGoldSuitTipsSkillItem=_RM"armPurpleGold.component.ArmPurpleGoldSuitTipsSkillItem"ArmPurpleGoldSuitTipsAttrItem=_RM
"armPurpleGold.component.ArmPurpleGoldSuitTipsAttrItem"ArmTrayGoldSuitTipsSkillItem=_RM
"armTrayGold.component.ArmTrayGoldSuitTipsSkillItem"ArmTrayGoldSuitTipsAttrItem=_RM
"armTrayGold.component.ArmTrayGoldSuitTipsAttrItem"BrochureGildGoldNewArmCell=_RM
"brochure.gildGold.BrochureGildGoldNewArmCell"BrochureGildGoldNewArmTitle=_RM"brochure.gildGold.BrochureGildGoldNewArmTitle"
_B(_M,"dispose",3912,"ctor",3758)function initLayout(a)a.panel=g.baseJsonUI:new("UI_jewel_gildGold_preview")a.panel:
getUIByName("Panel_2"):setTouchEnabled(false)a.panel:getUIByName("Image_bg2"):setTouchEnabled(true)a:addWidget(a.panel)a.
_lb_name=a.panel:getUIByName("Label_heroname")a.listView=a.panel:getUIByName("ListView_newhero_des")a._panel_arm=a.panel:
getUIByName("Panel_hero")local b=""local c=0 local d=nil if a.arm:isGildGoldMax()then b=a.arm["dbItem"]["name"]d=a.arm[
"dbItem"]["id"]c=a.arm["dbItem"].item_class else local e=a.arm["dbItem"]["after_gildGold"]local f=g.itemFactory:getRecord(e)b
=f["name"]d=f["id"]c=f.item_class end a._lb_name:setText(b)local h=ccc3(g.qualityColourConst.getColourByQualityId(11))a.
_lb_name:setColor(h)a:addArmIcon(d)local i={[1]=16,[2]=23,[3]=30,}local j=BrochureGildGoldNewArmTitle:new()a.listView:
pushBackCustomItem(j)for k,l in ipairs(i)do local m=BrochureGildGoldNewArmCell:new()m:setData(a.arm,k,l)a.listView:
pushBackCustomItem(m)end end _B(_M,"addArmIcon",6581,"addPurpleGoldSuit",8333,"initArmAttr",8402,"getSuitAttr",7221)function
getName(a)return g.panelNameConst.brochureGildGoldNewArmPanel end end)_R(
"game/modules/brochure/gildGold/BrochureGildGoldNewArmTitle",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"createInstance",
199,"ctor",2331)function _initLayout(a)a.panel=g.baseJsonUI:new("UI_treasure_gildgold_tianfu_title")a:addChild(a.panel)a:
setSize(a.panel:getSize())end _B(_M,"setData",36,"dispose",224)end)_R("game/modules/brochure/gildGold/BrochureGildGoldPanel",
function(...)module(...,_SU"tierPromotion.BasePurpleDarkGoldPanel",_PS)heroInfo=nil ResourcesUI=_RM
"uiModule.ResourcesFreeCombineUI"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"HeroProgressItemSlot=_RM
"heroFormation.component.HeroProgressItemSlot"BrochureProxy=_RM"brochure.ext.BrochureProxy"ArmSucessEffectUtil=_RM
"arm.ArmSucessEffectUtil"FormationTipUtil=_RM"heroFormation.FormationTipUtil"UIEffectUtil=_RU"UIEffectUtil"is_level_up=nil
select_level=nil _tierMode="ctg"_proxyField="BrochureProxy"_proxyAttrMethod="getGildGoldAttr"_usePanelHero=true
_useArmatureField=true _resList={"common/hero_gildGold_effect","common/zijin_xuanwoTX","common/zijinpingTX_yan",
"common/zijin_mowangTX1","common/anjinTX_dianliang2","common/anjinTX_dianliang1","common/fushi_xin",
"common/liujinUI_bg_effect",}_giftChangeNoteKey="GILD_GOLD_GIFT_CHANGE"_closeFormationNoteKey="HERO_ARM_PANEL_CLOSE"
_lihuiOkNoteKey="BROCHURE_PROGRESS_OK"_typeBtnName="Button_yulan"_bottleWidgetName="Button_level"_copperImgName="Panel_item4"
_strokeAttrLabels=true _hasRankIcon2=false _rankEffectName="hero_gildGold_effect"_rankEffectPos=ccp(70,70)_rankEffectScale=1
_playRankEffectOnUp=true _bgEffectName="liujinUI_bg_effect"_slotCount=2 _armBgPosY=150 _cost1BaseColor=ccc3(0xff,0xff,0xff)
_cost2BaseColor=ccc3(0xff,0xff,0xff)_strokeQuality9=false _upBtnLangKey="translate_3164"_configNumKey=
"brochure_gildGold_number"_rankField="gildGold_rank"_levelField="gildGold_level"_isMaxMethod="isGildGoldMax"
_getRankLevelMethod="getGildGoldRankAndLevel"_getNextRankLevelMethod="getNextGildGoldRankAndLevel"_maxLevelLangKey=
"translate_4241"_levelFmtLangKey="translate_4242"_upReaderKey="brochureGildGoldUpReader"_giftPointField="gildGold_gift_point"
_giftPointOptional=true _allAttrsField="gildGold_all_atts"_specialAttrLangKey="translate_4243"_condMaxLangKey=
"translate_4244"_condPrereqLangKey="translate_4245"_giftRedPointMethod="isGildGoldGiftRedPoint"_setCanUpMethod=
"setCanGildGoldUp"_showOkMethod="showUpGildGoldOkPanel"_onButtonUpMethod="onButtonGildGold"_sendUpMethod=
"sendBrochureToGildGold"_beforeIdField="before_gildGold"_okPanelNameKey="awakeGildGoldOkPanel"_yulanPanelNameKey=
"brochureGildGoldNewArmPanel"_attrPanelNameKey="brochureGildGoldAttrPanel"_attrUnionField="gildGold_union1"_attrUnionArgKey=
"gildGold_union"_routeValField="gildGoldRoute"_routePanelNameKey="brochureGildGoldRoutePanel"_giftPanelNameKey=
"brochureGildGoldGiftPanel"function getJsonName(a)return"UI_brochure_gildGold_main"end function getName(a)return g.
panelNameConst.brochureGildGoldPanel end function _initCtgExtraUI(a)a._label_pinji_title=a._panel:getUIByName(
"Label_pinji_title")a.panelBgEffect=a._panel:getUIByName("Panel_3_effect")g.util.addLabelStroke(a._lb_heroname,ccc3(0x83,0x1c
,0x78),2)g.util.addLabelStroke(a._label_pinji_title,ccc3(0x83,0x1c,0x78),2)g.util.addLabelStroke(a._lb_class)end _B(_M,
"setCanGildGoldUp",697,"showUpGildGoldOkPanel",135,"onButtonGildGold",131,"_getBagNumSlot2",1611)function
_resolveMaterialsSpec(a,b)local c=a.arm.dbItem return c["gildGold_cost_item"],c.gildGold_cost_num[b],c["gildGold_cost_item2"]
,c.gildGold_cost_num2[b],c["gildGold_cost_coin"]end function createTabSound(a)local b=super.createTabSound(a)b[
"Button_achievement_finish"]=nil b["Panel_item3"]=nil return b end end)_R(
"game/modules/brochure/gildGold/BrochureGildGoldRoutePanel",function(...)module(...,_SU"BasePanel",_PS)BrochureProxy=_RM
"brochure.ext.BrochureProxy"_B(_M,"dispose",224,"ctor",4575)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_brochure_gildGold_giftintro")a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:
createTabSound())a:updateUI()end function createEventTable(a)local b={}b["Button_atk"]=function()if a.arm.gildGoldRoute==0
then g.moduleManager.open(g.panelNameConst.brochureGildGoldChangeRoutePanel,{a.arm,1,function()a.proxy:
brochureGildChooseRoute(a.arm,1,function()g.moduleManager.open(g.panelNameConst.brochureGildGoldGiftPanel,{a.arm})a:close()
end)end})end end b["Button_def"]=function()if a.arm.gildGoldRoute==0 then g.moduleManager.open(g.panelNameConst.
brochureGildGoldChangeRoutePanel,{a.arm,2,function()a.proxy:brochureGildChooseRoute(a.arm,2,function()g.moduleManager.open(g.
panelNameConst.brochureGildGoldGiftPanel,{a.arm})a:close()end)end})end end b["Button_nor"]=function()if a.arm.gildGoldRoute==
0 then g.moduleManager.open(g.panelNameConst.brochureGildGoldChangeRoutePanel,{a.arm,3,function()a.proxy:
brochureGildChooseRoute(a.arm,3,function()g.moduleManager.open(g.panelNameConst.brochureGildGoldGiftPanel,{a.arm})a:close()
end)end})end end b["Button_atkview"]=function()if a.arm.gildGoldRoute==0 then g.moduleManager.open(g.panelNameConst.
brochureGildGoldGiftPanel,{a.arm,1})end end b["Button_defview"]=function()if a.arm.gildGoldRoute==0 then g.moduleManager.
open(g.panelNameConst.brochureGildGoldGiftPanel,{a.arm,2})end end b["Button_norview"]=function()if a.arm.gildGoldRoute==0
then g.moduleManager.open(g.panelNameConst.brochureGildGoldGiftPanel,{a.arm,3})end end return b end _B(_M,"createTabSound",
6062,"updateUI",2)function getName(a)return g.panelNameConst.brochureGildGoldRoutePanel end end)_R(
"game/modules/brochure/purpleGold/BrochurePurpleGoldAttrItemAttr",function(...)module(...,_SU"BaseUI",_PS)
BrochurePurpleGoldUtil=_RM"brochure.purpleGold.BrochurePurpleGoldUtil"_B(_M,"ctor",152,"initLayout",3896)function setData(a,b
)local c=a.panel:getSize()a.data=b a.panel:getUIByName("Label_layer_before"):setText(string.format(lang("translate_1776"),b[
"rank"]-1))a.panel:getUIByName("Label_layer_after"):setText(string.format(lang("translate_1776"),b["rank"]))local d,e=
BrochurePurpleGoldUtil:getAttr(b.arm,b["rank"]-1,0)local f=BrochurePurpleGoldUtil:getAttr(b.arm,b["rank"],0)for h=1,5 do
local i=f[h]local j=a.panel:getUIByName("Image_jiantou"..h+2)local k=a.panel:getUIByName("Label_attr_name"..h)local l=a.panel
:getUIByName("Label_attr_before"..h)local m=a.panel:getUIByName("Label_attr_after"..h)if i then local n=i[1]local o=i[2]local
p if n==9999999 then p=lang("ui_3583")else p=g.databaseManager.affixReader:getName(n)end k:setText(p)l:setText(e[n]or 0)m:
setText(o)j:setVisible(true)else k:setText("")l:setText("")m:setText("")j:setVisible(false)end end end _B(_M,"createInstance"
,239)end)_R("game/modules/brochure/purpleGold/BrochurePurpleGoldAttrItemCost",function(...)module(...,_SU"BaseUI",_PS)_B(_M,
"ctor",152,"initLayout",7260)function setData(a,b)local c=a.panel:getSize()a.data=b a.arm=b.arm a.rank=b.rank-1 for d=1,8 do
local e=a.arm.dbItem local f=a.rank if d==8 then f=f+1 end a["_lblLevel"..d]:setText(string.format(lang("translate_2457"),f,d
%8))if e.purpleGold_cost_num1[a.rank*8+d]then a["_lblItemName"..d]:setText(g.itemFactory:getRecord(e.purpleGold_cost_item1).
name)a["_lblNum"..d]:setText("×"..e.purpleGold_cost_num1[a.rank*8+d])end end a["_lblItemName9"]:setText(g.itemFactory:
getRecord(a.arm.dbItem.purpleGold_cost_item2).name)a["_lblNum9"]:setText("×"..a.arm.dbItem.purpleGold_cost_num2[a.rank+1])
end _B(_M,"createInstance",239)end)_R("game/modules/brochure/purpleGold/BrochurePurpleGoldAttrPanel",function(...)module(...,
_SU"BasePanel",_PS)ArmPurpleGoldAttrItemGift=_RM"armPurpleGold.component.ArmPurpleGoldAttrItemGift"
BrochurePurpleGoldAttrItemAttr=_RM"brochure.purpleGold.BrochurePurpleGoldAttrItemAttr"BrochurePurpleGoldAttrItemCost=_RM
"brochure.purpleGold.BrochurePurpleGoldAttrItemCost"ArmConst=_RC"ArmConst"TabButtonList=_RU"TabButtonList"_B(_M,"ctor",4225)
function initLayout(a)a.panel=g.baseJsonUI:new("UI_jewel_purpleGold_data")a:addWidget(a.panel)a.listView=a.panel:getUIByName(
"ListView_tupodesc")a._btnAttr=a.panel:getUIByName("Button_shuxing")a._btnCost=a.panel:getUIByName("Button_xiaohao")local b=a
.panel:getUIByName("Label_title")b:setText(lang("translate_2228"))end function _onAttr(a)a.listView:removeAllItems()local b=
BrochurePurpleGoldAttrItemAttr:new()b:setData(a.args)a.listView:pushBackCustomItem(b)if a.args["purpleGold_gift"]and a.args[
"purpleGold_gift"][2]then local c=ArmPurpleGoldAttrItemGift:new()c:setData({a.args["purpleGold_gift"]})a.listView:
pushBackCustomItem(c)end end function _onCost(a)a.listView:removeAllItems()local b=a.args.arm local c=
BrochurePurpleGoldAttrItemCost:new()c:setData(a.args)a.listView:pushBackCustomItem(c)end _B(_M,"_initButtons",7508)function
getName(a)return g.panelNameConst.brochurePurpleGoldAttrPanel end end)_R(
"game/modules/brochure/purpleGold/BrochurePurpleGoldChangeRoutePanel",function(...)module(...,_SU"BasePanel",_PS)
ArmPurpleGoldConst=_RM"armPurpleGold.ArmPurpleGoldConst"_B(_M,"ctor",5480)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_brochure_purpleGold_selecttips")a:addWidget(a.panel)a.labelDes=a.panel:getUIByName("Label_des")a.labelGold=a.panel:
getUIByName("Label_goldNum")a.panelCost=a.panel:getUIByName("Panel_show")a.panel:addEvent(a:createEventTable())a.panel:
addTouchBeginSoundMap(a:createTabSound())end _B(_M,"createEventTable",4189,"onConfirm",1776,"createTabSound",3341)function
getName(a)return g.panelNameConst.brochurePurpleGoldChangeRoutePanel end _B(_M,"dispose",224)function initDes(a)if not a.
route then return end if a.arm.route>0 then local b=lang("translate_3029")local c=ArmPurpleGoldConst["NAME_BROCHURE_ROUTE_"..
a.arm.route]local d=ArmPurpleGoldConst["NAME_BROCHURE_ROUTE_"..a.route]a.labelDes:setText(string.format(b,c,d))local e=a.arm.
dbItem.item_transfer_cost[1][2]a.labelGold:setText(e)a.panelCost:setVisible(true)else local f=lang("translate_2822")local g=
ArmPurpleGoldConst["NAME_BROCHURE_ROUTE_"..a.route]a.labelDes:setText(string.format(f,g))a.panelCost:setVisible(false)end end
end)_R("game/modules/brochure/purpleGold/BrochurePurpleGoldGiftPanel",function(...)module(...,_SU"BaseUI",_PS)_labelHeight=30
_titleHeight=50 _B(_M,"createInstance",199,"ctor",1013)function init(a)a.panel=g.baseJsonUI:new("UI_jewel_purpleGold_gift")a.
panel_title=a.panel:getUIByName("Panel_4")a._container=a.panel:getUIByName("Panel_container")a:addChild(a.panel)end function
setDbItem(a,b)local c=b["purpleGold_gift"..b.route]a:setData(c,0)end function setItem(a,b)local c=b["dbItem"][
"purpleGold_gift"..b.route]local d=b.purpleGold_rank a:setData(c,d)end function setData(a,b,c)a._container:
removeAllChildrenWithCleanup(true)local d=0 local e=120 if b==nil then return end for f=#b,1,-1 do local h=b[f]local i,j=h[1]
,h[2]local k=nil local l=nil if(i<=c)then k=ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))l="42cd46"else k=ccc3(g.
colorConst.getRGB(g.colorConst.color_bebebe))l="bebebe"end local m=g.databaseManager.herogiftReader:getRowById(j)local n=
Label:create()n:setColor(k)n:setFontSize(22)n:setAnchorPoint(ccp(0,1))n:setPositionX(15)a._container:addChild(n)n:setText(m.
name)local o=m.des or lang("zyl_bag_46")local p=string.format("<tp=1,c=%s,fs=22,>%s@|",l,o)if(i>c)then p=string.format(lang(
"translate_3030"),i)..p end p="<>"..p local q,r=g.richTextUtil:hypertextToTable(p)a._descLbl=g.richTextUtil:
createRichTextFromTable(q,CCSize(a._container:getSize().width-e-20,0),r)a._descLbl:setAnchorPoint(ccp(0,0))a._container:
addChild(a._descLbl)d=d+a._descLbl:getTextHeight()+5 n:setPositionY(d)a._descLbl:setPosition(ccp(e,d))end d=d+3 a.panel_title
:setPositionY(d)local s=10 a.panel:setSize(CCSize(a.panel:getSize().width,d+a.panel_title:getSize().height))a:setSize(CCSize(
a.panel:getSize().width,d+a.panel_title:getSize().height+s))end end)_R(
"game/modules/brochure/purpleGold/BrochurePurpleGoldPanel",function(...)module(...,_SU"tierPromotion.BasePurpleDarkGoldPanel"
,_PS)arm=nil ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
BrochurePurpleDarkGoldUtil=_RM"brochure.purpleGold.BrochurePurpleGoldUtil"HeroProgressItemSlot=_RM
"heroFormation.component.HeroProgressItemSlot"BrochureProxy=_RM"brochure.ext.BrochureProxy"FormationTipUtil=_RM
"heroFormation.FormationTipUtil"UIEffectUtil=_RU"UIEffectUtil"HeroPurpleGoldJieItem=_RM"heroPurpleGold.HeroPurpleGoldJieItem"
ArmPurpleGoldConst=_RM"armPurpleGold.ArmPurpleGoldConst"is_level_up=nil select_level=nil _tierMode="purple"_proxyField=
"BrochureProxy"_utilField="BrochurePurpleDarkGoldUtil"_useEffectUtil=false _hasBottle=true _hasImgType=true _hasRoute=true
_typeBtnName="Button_type"_slotCount=3 _jieItemScale=0.8 _armBgPosY=150 _closeFormationNoteKey="HERO_AWAKE_PANEL_CLOSE"
_lihuiOkNoteKey="BROCHURE_PROGRESS_OK"_configNumKey="brochure_purpleGold_number"_rankField="purpleGold_rank"_levelField=
"purpleGold_level"_isMaxMethod="isPurpleGoldMax"_getRankLevelMethod="getPurpleGoldRankAndLevel"_getNextRankLevelMethod=
"getNextPurpleGoldRankAndLevel"_maxLevelLangKey="ui_4094"_levelFmtLangKey="translate_2704"_upReaderKey=
"brochurePurpleGoldUpReader"_allAttrsByRoute=true _singleAttrsByRoute=true _moraleLangKey="translate_2875"_condMaxLangKey=
"translate_2827"_condPrereqLangKey="translate_3033"_fallbackCanUpMethod="isCanUpPurpleGold"_setCanUpMethod=
"setCanPurpleGoldUp"_showOkMethod="showUpPurpleGoldOkPanel"_sendUpMethod="sendBrochureToPurpleGold"_beforeIdField=
"before_purpleGold"_okPanelNameKey="brochurePurpleGoldOkPanel"_yulanPanelNameKey="armPurpleGoldNewArmPanel"_routePanelNameKey
="brochurePurpleGoldRoutePanel"_attrPanelNameKey="brochurePurpleGoldAttrPanel"_attrGiftMapField="giftMap_purpleGold"
_attrGiftArgKey="purpleGold_gift"_attrUnionField="purpleGold_union1"_attrUnionArgKey="purpleGold_union"function getJsonName(a
)return"UI_brochure_purpleGold_main"end function getName(a)return g.panelNameConst.brochurePurpleGoldPanel end _B(_M,
"setCanPurpleGoldUp",697,"onButtonPurpleGold",131)function showUpPurpleGoldOkPanel(a)local b={arm=a.arm,attr_before=a.
attrMap_before_temp,attr_after=a.attrMap_after_temp,id_before=a.arm["dbItem"]["id"],}g.moduleManager.open(g.panelNameConst.
brochurePurpleGoldOkPanel,b)a:setCanOperate(true)end function updateRoute(a)local b=a.arm.route local c=string.format(
"%sbrochure_purpleGold/%s.png",g.resPathConst.UiSource,a.ArmPurpleGoldConst["IMG_BROCHURE_ROUTE_"..b])a.imgType:loadTexture(c
)end function _checkExtraUpLimit(a)local b=g.databaseManager.brochurePurpleGoldUpReader:getRowById(a.arm.
purpleGold_level_attr_index+1)if a.arm.progress_level<b.star_level then a:setCanPurpleGoldUp(false)a.label_gold_condition:
setText(string.format(lang("translate_3031"),b.star_level))return false elseif a.arm.reinforce_level<b.up_level then a:
setCanPurpleGoldUp(false)a.label_gold_condition:setText(string.format(lang("translate_3032"),b.up_level))return false end
return true end _B(_M,"_getBagNumSlot2",1611)function _resolveMaterialsSpec(a,b)local c=a.arm.dbItem local d=a.arm.
purpleGold_level_attr_index+1 return c.purpleGold_cost_item1,c.purpleGold_cost_num1[d],c.purpleGold_cost_item2,c.
purpleGold_cost_num2[a.arm.purpleGold_rank+1],c["purpleGold_cost_coin"]end end)_R(
"game/modules/brochure/purpleGold/BrochurePurpleGoldRoutePanel",function(...)module(...,_SU"BasePanel",_PS)BrochureProxy=_RM
"brochure.ext.BrochureProxy"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"function ctor(a,b,c)super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.brochure=c[1]
a.cb=c[2]a.proxy=BrochureProxy:ins()a:initLayout()a:initRoutes()a:addArmBg()end function initLayout(a)a.panel=g.baseJsonUI:
new("UI_brochure_purpleGold_select")a:addWidget(a.panel)a.panelEffect=a.panel:getUIByName("Panel_effect")a._lb_heroname=a.
panel:getUIByName("Label_jeweldes")a._lb_class=a.panel:getUIByName("Label_jewellevel")for b=1,3 do a["icon1"..b]=a.panel:
getUIByName("Image_attack"..b)a["icon2"..b]=a.panel:getUIByName("Image_defend"..b)a["icon3"..b]=a.panel:getUIByName(
"Image_common"..b)a["label1"..b]=a.panel:getUIByName("Label_attack_level"..b)a["label2"..b]=a.panel:getUIByName(
"Label_defend_level"..b)a["label3"..b]=a.panel:getUIByName("Label_common_level"..b)end a["line11"]=a.panel:getUIByName(
"Image_light_line0")a["line21"]=a.panel:getUIByName("Image_light_line0_2")a["line31"]=a.panel:getUIByName(
"Image_light_line0_1")for c=1,3 do a["btnRoute"..c]=a.panel:getUIByName("Button_type_"..c)a["btnRoute"..c]:enableTitleStroke(
ccc3(0x5c,0x33,0x20),1,true)a["line"..c.."2"]=a.panel:getUIByName("Image_light_line"..c)a["line"..c.."3"]=a.panel:
getUIByName("Image_light_line"..c.."_0")a["imgSelect"..c]=a.panel:getUIByName("Image_select"..c)end a._lb_heroname:setText(a.
brochure["dbItem"]["name"])g.util.addLabelStroke(a._lb_heroname,ccc3(0,0,0))g.util.addLabelStroke(a._lb_class,ccc3(0,0,0))a.
_lb_class:setText(string.format(lang("translate_2823"),a.brochure["dbItem"]["item_class"]))local d=ccc3(g.qualityColourConst.
getColourByQualityId(a.brochure.dbItem["quality"]))a._lb_heroname:setColor(d)a.panel:addEvent(a:createEventTable())a.panel:
addTouchBeginSoundMap(a:createTabSound())end _B(_M,"createEventTable",6756,"onIcon",6669)function onBtn(a,b)if b==a.brochure.
route then g.moduleManager.open(g.panelNameConst.brochurePurpleGoldPanel,{a.brochure,a.cb})a:close()elseif a.brochure.route
and a.brochure.route>0 then g.moduleManager.open(g.panelNameConst.brochurePurpleGoldChangeRoutePanel,{a.brochure,b,function()
a.proxy:brochureChangeRoute(a.brochure,b,function()g.moduleManager.open(g.panelNameConst.brochurePurpleGoldPanel,{a.brochure,
a.cb})AudioEngine.playEffectByID(428)a:close()end)end})else g.moduleManager.open(g.panelNameConst.
brochurePurpleGoldChangeRoutePanel,{a.brochure,b,function()a.proxy:brochureChooseRoute(a.brochure,b,function()g.moduleManager
.open(g.panelNameConst.brochurePurpleGoldPanel,{a.brochure,a.cb})a:close()end)end})end end _B(_M,"addArmBg",5301)function
initRoutes(a)local b=a.brochure.route local c=g.mainData.userdata.currentConfig["brochure_purpleGold_number"]local d=g.
mainData.userdata.currentConfig["brochure_purpleGold_typeNum"]for e=1,d do if b==e then a["btnRoute"..e]:setTitleText(lang(
"ui_3611"))a["imgSelect"..e]:setVisible(true)local f,h=a.brochure:getPurpleGoldRankAndLevel()for i=1,c[1]do a["label"..e..i]:
setVisible(true)if i<=f then g.util:shader(a["icon"..e..i],0,true)a["label"..e..i]:setText(string.format("Lv%s/%s",c[2],c[2])
)a["line"..e..i]:setVisible(true)else g.util:shader(a["icon"..e..i],1,true)if i==f+1 then a["label"..e..i]:setText(string.
format("Lv%s/%s",h,c[2]))a["line"..e..i]:setVisible(true)else a["label"..e..i]:setText(string.format("Lv%s/%s",0,c[2]))a[
"line"..e..i]:setVisible(false)end end end else a["btnRoute"..e]:setTitleText(lang("ui_577"))a["imgSelect"..e]:setVisible(
false)for j=1,c[1]do g.util:shader(a["icon"..e..j],1,true)a["label"..e..j]:setVisible(false)a["line"..e..j]:setVisible(false)
end end end end _B(_M,"createTabSound",5891)function getName(a)return g.panelNameConst.brochurePurpleGoldRoutePanel end _B(_M
,"dispose",988,"removeLihuiSprite",4490)end)_R("game/modules/brochure/purpleGold/BrochurePurpleGoldUtil",function(...)module(
...,seeall("lib.Class"),_PS)function getAttr(a,b,c,d)local e=b["dbItem"]local f={}local h=g.mainData.userdata.currentConfig[
"brochure_purpleGold_number"]if c==h[1]then d=0 end local i=c*(h[2])+d local j=b.route or 0 for k=1,i do local l=k local m=g.
databaseManager.brochurePurpleGoldUpReader:getRowById(l)local n=m["purpleGold_atts"..j]or{}for o,p in pairs(n)do a:_addValue(
p[1],p[2],f)end a:_addValue(9999999,m.purpleGold_morale,f)local q=m["purpleGold_all_atts"..j]or{}for r,s in pairs(q)do a:
_addValue(s[1],s[2],f)end end local t={}for u,v in pairs(f)do f[u]=math.floor(v)local w={}w[1]=u w[2]=math.floor(v)table.
insert(t,w)end local x=function(a,b)return a[1]<b[1]end table.sort(t,x)return t,f end _B(_M,"_addValue",2891)end)_R(
"game/modules/brochure/shop/BrochureShopBuyPanel",function(...)module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
BrochureShopProxy=_RM"brochure.shop.BrochureShopProxy"function ctor(a,b,...)super.ctor(a,b,...)a.proxy=BrochureShopProxy:ins(
)a:initLayout()local c={...}a.iteminfo=c[1]a:setBuyInfo(a.iteminfo)end _B(_M,"dispose",1024)function getName(a)return g.
panelNameConst.brochureShopBuyPanel end end)_A("game/modules/brochure/shop/BrochureShopItemCell",
"game/modules/bingfu/shop/BingFuShopItemCell")_R("game/modules/brochure/shop/BrochureShopPanel",function(...)module(...,_SM
"shop.BaseShopPanel",_PS)BrochureShopView=_RM"brochure.shop.BrochureShopView"function ctor(a,b)super.ctor(a,b)a.panel=
BrochureShopView:new({closeCb=function()a:close()end,flag=true})a:addWidget(a.panel)a:setBlackBg()a:playShopSound()a:
panelReady()end _B(_M,"dispose",2076)function getName(a)return g.panelNameConst.brochureShopPanel end end)_R(
"game/modules/brochure/shop/BrochureShopProxy",function(...)module(...,_SM"shop.BaseShopProxy",_PS)_B(_M,"ins",951)function
ctor(a)super.ctor(a)a.shopType=g.shopConst.SHOP_TYPE_BROCHURE a.bindableData=g.mainData.shopBrochureData a.isShowTip=true a.
isShowBuyTip=true a.select=true a:readQuickBuyData()end end)_R("game/modules/brochure/shop/BrochureShopView",function(...
)module(...,_SM"shop.BaseShopView",_PS)BrochureShopProxy=_RM"brochure.shop.BrochureShopProxy"BrochureShopItemCell=_RM
"brochure.shop.BrochureShopItemCell"function ctor(a,b)super.ctor(a,b)a.proxy=BrochureShopProxy:ins()a:_initShopConfig()a:
_initLayout()a:check()a.proxy:checkDataAvialable(function(...)a:init()end)end function _addNoter(a)super._addNoter(a
)regNotification(g.shopConst.NOTE_SHOP_BROCHURE_BUY,a._buy,a)regNotification(g.shopConst.NOTE_SHOP_BROCHURE_REFRESH,a.
_refresh,a)end function _removeNoter(a)super._removeNoter(a)removeNotification(g.shopConst.NOTE_SHOP_BROCHURE_BUY,a
)removeNotification(g.shopConst.NOTE_SHOP_BROCHURE_REFRESH,a)end _B(_M,"_initListView",4842)function cellCreater(a,b,c)local
d=a._listViewAdapter:getCellByCellTypeFromPool("BrochureShopItemCell")if d~=nil then return d end d=BrochureShopItemCell:new(
)d:setCellType("BrochureShopItemCell")d:setCallBack(function(b)a:_shopSelect(b)end)return d end _B(_M,"_shopSelect",7914,
"dispose",1024)end)_R("game/modules/brochure/tip/BrochureFragmentTips",function(...)module(...,_SU"BasePanel",_PS)ArmConst=
_RC"ArmConst"ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"TabButtonList=_RU"TabButtonList"BaseItemBigIcon=_RS
"itemIcon.BaseItemBigIcon"BrochureGuideUIAdapter=_RM"brochure.tip.component.BrochureGuideUIAdapter"BrochureInfoUIAdapter=_RM
"brochure.ext.component.BrochureInfoUIAdapter"TAG_GUIDE=101 TAG_BROCHUREINFO=102 function ctor(a,b,c)super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.
_brochureFragmentId=c.brochureFragmentId a:regNote()a:_initLayout()end _B(_M,"regNote",3483,"removeNote",2825)function
_initLayout(a,b)a.panel=g.baseJsonUI:new("UI_brochure_FragmentInfo")a.lb_name=a.panel:getUIByName("Label_name")a.bt_guide=a.
panel:getUIByName("Button_get")a.bt_brochureInfo=a.panel:getUIByName("Button_fragmentDes")a.panel_own=a.panel:getUIByName(
"Panel_own")a.panel_bigIcon=a.panel:getUIByName("Panel_bigIcon")a.lb_own=a.panel:getUIByName("Label_own")a.lb_type=a.panel:
getUIByName("Label_pinzhi")g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))g.util.addLabelStroke(a.lb_own,ccc3(0x1f,0x22,0x22))a.
bt_guide:setTag(TAG_GUIDE)a.bt_brochureInfo:setTag(TAG_BROCHUREINFO)a:addWidget(a.panel)a._brochureFragmentDbItem=g.
databaseManager.brochureFragmentInfoReader:getRowById(a._brochureFragmentId)a._brochureDbItem=g.databaseManager.
brochureInfoReader:getRowById(a._brochureFragmentDbItem.composit_id)a:setOutSideClose(false)a:setBlackBg()a.panel:addEvent(a:
createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.bar=ProgressBarWithUI:new(a.panel:getUIByName(
"ProgressBar_bar"))a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,
0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local c={}c[a.bt_guide]=function()a:
_initGuide()end c[a.bt_brochureInfo]=function()a:_initAttr()end a.tabButtons:setButtons(c)a.tabButtons:setDefaultSelect(a.
bt_brochureInfo)a:refresh()a:panelReady()end function refresh(a)a:_initLeft()a:_barStatus()a:_initAttr()end _B(_M,
"createTabEvent",2636,"createTabSound",1966,"_initLeft",6543,"_addBrochureBg",6336)function _initGuide(a)a:clearPanel()if a.
panel_guide==nil then a.panel_guide=BrochureGuideUIAdapter:new()a.panel_guide:setDbItem(a._brochureFragmentDbItem)a:
addWidget(a.panel_guide.panel)end a.panel_guide.panel:setVisible(true)end _B(_M,"_initAttr",5367,"clearGuide",1781,
"clearAttr",1780,"clearPanel",810,"disposePanel",4268)function _barStatus(a)local b=a._brochureFragmentDbItem.frag_count
local c=g.mainData.bagData:getNumByTempId(a._brochureFragmentDbItem.id)local d=c/b if d>1 then a.bar:setPercent(100)else a.
bar:setPercent(d*100)end a.lb_own:setText(string.format("%s/%s",c,b))end _B(_M,"closePanel",143,"dispose",4050)function
getName(a)return g.panelNameConst.brochureFragmentTips end end)_R("game/modules/brochure/tip/BrochureInfoTips",function(...
)module(...,_SU"BasePanel",_PS)TabButtonList=_RU"TabButtonList"TAG_GUIDE=101 TAG_BROCHUREINFO=102 ArmConst=_RC"ArmConst"
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"BrochureGuideUIAdapter=_RM"brochure.tip.component.BrochureGuideUIAdapter"
BrochureInfoUIAdapter=_RM"brochure.ext.component.BrochureInfoUIAdapter"function ctor(a,b,c)super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a:regNote()a.
_brochureId=c.brochureId a._isNotOpenOtherModule=c.isNotOpenOtherModule a:_initLayout(a._brochureId)end _B(_M,"regNote",3483,
"removeNote",2825)function _initLayout(a,b)a.panel=g.baseJsonUI:new("UI_brochure_FragmentInfo")a:addWidget(a.panel)a.lb_name=
a.panel:getUIByName("Label_name")a.bt_guide=a.panel:getUIByName("Button_get")a.bt_brochureInfo=a.panel:getUIByName(
"Button_fragmentDes")a.panel_own=a.panel:getUIByName("Panel_own")a.panel_bigIcon=a.panel:getUIByName("Panel_bigIcon")a.lb_own
=a.panel:getUIByName("Label_own")a.lb_type=a.panel:getUIByName("Label_pinzhi")a.bt_brochureInfo:setTitleText(lang("ui_178"))g
.util.addLabelStroke(a.lb_name,ccc3(0,0,0))g.util.addLabelStroke(a.lb_own,ccc3(0x1f,0x22,0x22))a.bt_guide:setTag(TAG_GUIDE)a.
bt_brochureInfo:setTag(TAG_BROCHUREINFO)a._brochureDbItem=g.databaseManager.brochureInfoReader:getRowById(a._brochureId)a:
setOutSideClose(false)a:setBlackBg()a.panel_own:setVisible(false)a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,
0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local c={}c[a.
bt_guide]=function()a:_initGuide()end c[a.bt_brochureInfo]=function()a:_initAttr()end a.tabButtons:setButtons(c)a.tabButtons:
setDefaultSelect(a.bt_brochureInfo)a:refresh()a:panelReady()end _B(_M,"createTabEvent",2636,"createTabSound",1966)function
refresh(a)a:_initLeft()a:_initAttr()end _B(_M,"_initLeft",6543,"_addBrochureBg",6336)function _initGuide(a)a:clearPanel()if a
.panel_guide==nil then a.panel_guide=BrochureGuideUIAdapter:new()a.panel_guide:setDbItem(a._brochureDbItem)a:addWidget(a.
panel_guide.panel)end a.panel_guide.panel:setVisible(true)end _B(_M,"_initAttr",5367,"clearGuide",1781,"clearAttr",1780,
"clearPanel",810,"disposePanel",4268,"closePanel",143,"dispose",4050)function getName(a)return g.panelNameConst.
brochureInfoTips end end)_A("game/modules/brochure/tip/component/BrochureGuideUIAdapter",
"game/modules/bingShu/component/BingShuGuideUIAdapter")_R("game/modules/brochure/trayGold/BrochureTrayGoldAttrItemAttr",
function(...)module(...,_SU"BaseUI",_PS)BrochureUtil=_RM"brochure.BrochureUtil"_B(_M,"ctor",152,"initLayout",6234)function
setData(a,b)local c=a.panel:getSize()a.data=b a.panel:getUIByName("Label_layer_before"):setText(string.format(lang(
"translate_1776"),b["rank"]-1))a.panel:getUIByName("Label_layer_after"):setText(string.format(lang("translate_1776"),b["rank"
]))local d,e=BrochureUtil:getTrayGoldAttr(b.arm,b["rank"]-1,0)local f=BrochureUtil:getTrayGoldAttr(b.arm,b["rank"],0)for h=1,
5 do local i=f[h]local j=a.panel:getUIByName("Image_jiantou"..h+2)local k=a.panel:getUIByName("Label_attr_name"..h)local l=a.
panel:getUIByName("Label_attr_before"..h)local m=a.panel:getUIByName("Label_attr_after"..h)if i then local n=i[1]local o=i[2]
local p if n==9999999 then p=lang("translate_3134")a.panel:getUIByName("Image_title1"):setVisible(true)a.panel:getUIByName(
"Image_deco3"):setVisible(true)a.panel:getUIByName("Image_deco4"):setVisible(true)else p=g.databaseManager.affixReader:
getName(n)end k:setText(p)l:setText(e[n]or 0)m:setText(o)j:setVisible(true)else k:setText("")l:setText("")m:setText("")j:
setVisible(false)end end end _B(_M,"createInstance",239)end)_R("game/modules/brochure/trayGold/BrochureTrayGoldAttrItemCost",
function(...)module(...,_SU"BaseUI",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BrochureTrayGoldAttrItemCostCell=_RM"brochure.trayGold.BrochureTrayGoldAttrItemCostCell"_B(_M,"ctor",152,"initLayout",4906)
function setData(a,b)local c=a.panel:getSize()a.data=b a.rank=b.rank-1 a.arm=b.arm local d=a.arm.dbItem["trayGold_cost_item"]
local e=a.arm.dbItem["trayGold_cost_num"]local f=a.arm.dbItem["trayGold_cost_item2"]local g=a.arm.dbItem["trayGold_cost_num2"
]for h=1,8 do local i=a.rank if h==8 then i=i+1 end local j=BrochureTrayGoldAttrItemCostCell:new()j:setData({index=h,
cost_type=1,self_rank=a.rank,rank=i,item1Id=d,item1Num=e,item2Id=f,item2Num=g})a.list:pushBackCustomItem(j)if f and g and g[a
.rank*8+h]and g[a.rank*8+h]>0 then local k=BrochureTrayGoldAttrItemCostCell:new()k:setData({index=h,cost_type=2,self_rank=a.
rank,rank=i,item1Id=d,item1Num=e,item2Id=f,item2Num=g})a.list:pushBackCustomItem(k)end end end _B(_M,"createInstance",239)end
)_A("game/modules/brochure/trayGold/BrochureTrayGoldAttrItemCostCell",
"game/modules/brochure/colorGold/BrochureColorGoldAttrItemCostCell")_R(
"game/modules/brochure/trayGold/BrochureTrayGoldAttrPanel",function(...)module(...,_SU"BasePanel",_PS)
BrochureTrayGoldAttrItemAttr=_RM"brochure.trayGold.BrochureTrayGoldAttrItemAttr"BrochureTrayGoldAttrItemCost=_RM
"brochure.trayGold.BrochureTrayGoldAttrItemCost"TabButtonList=_RU"TabButtonList"_B(_M,"ctor",4225)function initLayout(a)a.
panel=g.baseJsonUI:new("UI_brochure_traygold_data")a:addWidget(a.panel)a.listView=a.panel:getUIByName("ListView_tupodesc")a.
_btnAttr=a.panel:getUIByName("Button_shuxing")a._btnCost=a.panel:getUIByName("Button_xiaohao")local b=a.panel:getUIByName(
"Label_title")local c=a.args.arm a.title=lang("ui_226")b:setText(lang("translate_2228"))end function _onAttr(a)a.listView:
removeAllItems()local b b=BrochureTrayGoldAttrItemAttr:new()b:setData(a.args)a.listView:pushBackCustomItem(b)end function
_onCost(a)a.listView:removeAllItems()local b=a.args.arm local c=BrochureTrayGoldAttrItemCost:new()c:setData(a.args)a.listView
:pushBackCustomItem(c)end _B(_M,"_initButtons",7508)function getName(a)return g.panelNameConst.brochureTrayGoldAttrPanel end
end)_R("game/modules/brochure/trayGold/BrochureTrayGoldChangeRoutePanel",function(...)module(...,_SM
"armTrayGold.ArmTrayGoldChangeRoutePanel",_PS)function initDes(a)if a.arm.trayGoldRoute>0 then local b=lang("translate_4525")
local c=NAME[a.arm.trayGoldRoute]a.labelDes:setText(string.format(b,c))local d=a.arm.dbItem.item_transfer_cost3[1][2]a.
labelGold:setText(d)a.panelCost:setVisible(true)elseif a.trayGoldRoute then local e=lang("translate_2822")local f=NAME[a.
trayGoldRoute]a.labelDes:setText(string.format(e,f))a.panelCost:setVisible(false)end end _B(_M,"ctor",1528)function getName(a
)return g.panelNameConst.brochureTrayGoldChangeRoutePanel end _B(_M,"dispose",224)end)_R(
"game/modules/brochure/trayGold/BrochureTrayGoldGiftDetailPanel",function(...)module(...,_SU"BasePanel",_PS)BrochureProxy=_RM
"brochure.ext.BrochureProxy"FormationTipUtil=_RM"heroFormation.FormationTipUtil"_B(_M,"dispose",224,"ctor",6037)function
initLayout(a)a.panel=g.baseJsonUI:new("UI_brochure_traygold_gift_skill")a:addWidget(a.panel)a.labelName=a.panel:getUIByName(
"Label_skillname")a.labelTips=a.panel:getUIByName("Label_tips")a.labelLevel=a.panel:getUIByName("Label_skill")a.listView=a.
panel:getUIByName("ListView_des")a.imageIcon=a.panel:getUIByName("Image_skillicon")a.labelCost=a.panel:getUIByName(
"Label_cost")a.labelLimit=a.panel:getUIByName("Label_active_limit")a.labelLimitNum=a.panel:getUIByName("Label_limitnum")g.
util.addLabelStroke(a.labelName,ccc3(0x9e,0x29,0x1b))g.util.addLabelStroke(a.labelTips,ccc3(0x9e,0x29,0x1b))g.util.
addLabelStroke(a.labelLevel,ccc3(0x9e,0x29,0x1b))g.util.addLabelStroke(a.labelCost,ccc3(0x9e,0x29,0x1b))g.util.
addLabelStroke(a.labelLimit,ccc3(0x9e,0x29,0x1b))a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:
createTabSound())a:updateUI(true)end function createEventTable(a)local b={}b["Button_upgrade"]=function()if a.ispreview then
g.alertSuspend:showAlert(lang("translate_3125"))return end local b,c=a.proxy:isBrochureCanAddTrayGoldGift(a.arm,a.gift)if b
then a.proxy:brochureAddTrayGoldGift(a.arm,a.gift,function()FormationTipUtil:showFcTip()a:updateUI()if a.cb then a.cb()end
end)else g.alertSuspend:showAlert(c)end end return b end _B(_M,"createTabSound",1979)function updateUI(a,b)local c=g.
databaseManager.brochureTrayGoldGiftReader:getRowById(a.gift)a.imageIcon:loadTexture(string.format(
"%sbrochureTrayGold/%s.png",g.resPathConst.Icon,c.icon))local d=a.arm.trayGoldGifts[a.gift]or 0 a.labelLevel:setText(d.."/"..
c.level)a.labelName:setText(c.name)local e,f=a.proxy:isBrochureCanAddTrayGoldGift(a.arm,a.gift)a.labelTips:setText(f~=lang(
"translate_3126")and f or"")a.labelCost:setText((e or f==lang("translate_3126"))and lang("translate_3127")..c.cost[d+1]or"")a
:updateGift(b)a:updateLimit()end function updateGift(a,b)local c=g.databaseManager.brochureTrayGoldGiftReader:getRowById(a.
gift)local d=a.arm.trayGoldGifts[a.gift]or 0 if not a.giftItem then a.giftItem={}for e,f in ipairs(c.giftid)do local h=g.
baseJsonUI:new("UI_brochure_traygold_gift_skill_cell")table.insert(a.giftItem,h)a.listView:pushBackCustomItem(h)end end local
i=#c.giftid for j,k in ipairs(c.giftid)do local l=a.giftItem[j]:getUIByName("Label_des")local m=g.databaseManager.
herogiftReader:getRowById(k)l:setText(m.des..(i>1 and lang("translate_3128")..lang("number_"..j)..")"or""))if j==d then l:
setColor(ccc3(0x42,0xcd,0x46))else l:setColor(ccc3(0x64,0x3d,0x27))end end local n=0 if d==2 then n=55 elseif d>2 then n=100
end if b then g.uiEffectUtil:delayDoCallback(a.listView,0,function()a.listView:jumpToPercentVertical(n)end)else a.listView:
jumpToPercentVertical(n)end end function updateLimit(a)local b=g.databaseManager.brochureTrayGoldGiftReader:getRowById(a.gift
)local c=b.max_time if not c then a.labelLimit:setVisible(false)a.labelLimitNum:setVisible(false)return end local d=a.proxy:
getFormationTrayGoldGiftNum(a.gift)a.labelLimitNum:setText(d.."/"..c)if d>c then a.labelLimitNum:setColor(ccc3(0xdc,0x37,0x37
))else a.labelLimitNum:setColor(ccc3(0x2f,0xf1,0x35))end end function updateLimit1(a)local b=g.databaseManager.
brochureTrayGoldGiftReader:getRowById(a.gift)local c=b.general_max_limit if not c then a.labelLimit1:setVisible(false)a.
labelLimit1Num:setVisible(false)return end local d=a.proxy:getPositionTrayGoldGiftNum(a.arm,a.gift)a.labelLimit1Num:setText(d
.."/"..c)if d>c then a.labelLimit1Num:setColor(ccc3(0xdc,0x37,0x37))else a.labelLimit1Num:setColor(ccc3(0x2f,0xf1,0x35))end
end function getName(a)return g.panelNameConst.brochureTrayGoldGiftDetailPanel end end)_R(
"game/modules/brochure/trayGold/BrochureTrayGoldGiftPanel",function(...)module(...,_SU"BasePanel",_PS)BrochureProxy=_RM
"brochure.ext.BrochureProxy"FormationTipUtil=_RM"heroFormation.FormationTipUtil"_B(_M,"dispose",224)function ctor(a,b,c) super.ctor(a)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end super
.ctor(a,b,c)a.arm=c[1]a.preview=c[2]a.proxy=BrochureProxy:ins()a.indexTab=a.arm.dbItem.colorgift[a.preview or a.arm.
trayGoldRoute]a:initLayout()end function initLayout(a)a.panel=g.baseJsonUI:new("UI_arm_traygold_gift")a:addWidget(a.panel)a.
listView=a.panel:getUIByName("ListView_85")a.labelPoint=a.panel:getUIByName("Label_giftpoint")a.panel:getUIByName("Panel_top"
):setTouchEnabled(false)a.panelGift=g.baseJsonUI:new("UI_treasure_traygold_gift_cell")a.listView:pushBackCustomItem(a.
panelGift)for b=1,17 do a["skillIcon"..b]=a.panelGift:getUIByName("Image_skill"..b.."icon")a["skillIcon"..b]:setTouchEnabled(
true)a["lbSkillLv"..b]=a.panelGift:getUIByName("Label_skill"..b)g.util.addLabelStroke(a["lbSkillLv"..b])end a.panel:addEvent(
a:createEventTable1())a.panel:addTouchBeginSoundMap(a:createTabSound1())a.panelGift:addEvent(a:createEventTable2())a.
panelGift:addTouchBeginSoundMap(a:createTabSound2())a:updateUI()end _B(_M,"createEventTable1",5653,"createTabSound1",4368,
"createEventTable2",4112,"createTabSound2",3611)function resetGift(a)if a.preview then return end g.moduleManager.open(g.
panelNameConst.brochureTrayGoldChangeRoutePanel,{a.arm,nil,function()a.proxy:brochureResetTrayGoldGift(a.arm,function()
AudioEngine.playEffectByID(428)g.alertSuspend:showAlert(lang("dota_reset_ok"))FormationTipUtil:showFcTip()a:close()end)end})
end function onIcon(a,b)g.moduleManager.open(g.panelNameConst.brochureTrayGoldGiftDetailPanel,{a.arm,a.indexTab[b],a.preview,
function()a:updateUI()end})end function updateUI(a)a.labelPoint:setText(lang("translate_3129")..(a.arm._trayGoldGiftPoint-a.
arm._trayGoldGiftPointUsed))for b=1,17 do local c=g.databaseManager.brochureTrayGoldGiftReader:getRowById(a.indexTab[b])a[
"skillIcon"..b]:loadTexture(string.format("%sbrochureTrayGold/%s.png",g.resPathConst.Icon,c.icon))local d=a.arm.trayGoldGifts
[a.indexTab[b]]or 0 a["lbSkillLv"..b]:setText(d.."/"..c.level)g.util:shader(a["skillIcon"..b],(d>0 or a.proxy:
isBrochureCanAddTrayGoldGift(a.arm,a.indexTab[b]))and 0 or 1,true)end end function getName(a)return g.panelNameConst.
brochureTrayGoldGiftPanel end end)_R("game/modules/brochure/trayGold/BrochureTrayGoldNewArmCell",function(...)module(...,_SU
"BaseUI",_PS)BaseItemWithNameIcon=_RS"itemIcon.BaseItemWithNameIcon"HalidomConst=_RC"HalidomConst"BrochureProxy=_RM
"brochure.ext.BrochureProxy"_B(_M,"createInstance",199,"ctor",3537,"_initLayout",7992)function setData(a,b,c,d)a.item=b a.
gift_id=d local e=g.databaseManager.brochureTrayGoldGiftReader:getRowById(d)a.img_gem:loadTexture(string.format(
"%sbrochureTrayGold/%s.png",g.resPathConst.Icon,e.icon))a.lbName:setText(e.name)a:addAttr()end _B(_M,"addAttr",3208,
"createAttribute",6807)function createLabel(a)local b={}local c=a.item.trayGoldGifts[a.gift_id]or 0 local d=g.databaseManager
.brochureTrayGoldGiftReader:getRowById(a.gift_id)if c<=0 and a.proxy:isBrochureCanAddTrayGoldGift(a.item,a.gift_id)==false
then local e=d.groupid local f=d.limit local h={[1]=lang("ui_1016"),[2]=lang("ui_791"),[3]=lang("translate_3123"),}local i=h[
e]local j={}j.text=string.format(lang("translate_4218"),f,i)j.color=ccc3(0xff,0xc8,0x5c)table.insert(b,j)end local k={}k.text
=g.databaseManager.herogiftReader:getRowById(d.giftid[1]).des k.color=ccc3(0xff,0xff8,0xd0)table.insert(b,k)local l={["type"]
=1,["fontSize"]=22}local m=g.richTextUtil:createRichTextFromTable(b,CCSize(300,100),l)m:setAnchorPoint(ccp(0,0))return m end
_B(_M,"dispose",224)end)_R("game/modules/brochure/trayGold/BrochureTrayGoldNewArmPanel",function(...)module(...,_SU
"BasePanel",_PS)ArmPurpleGoldAttrItemGift=_RM"armPurpleGold.component.ArmPurpleGoldAttrItemGift"ArmDarkGoldAttrItemGift=_RM
"armDarkGold.component.ArmDarkGoldAttrItemGift"ArmGoldAttrItemGift=_RM"armGold.component.ArmGoldAttrItemGift"ArmJiBanPanel=
_RU"itemsTipsUI.arm.components.ArmJiBanPanel"GodArmInfoItemUnion=_RM"godArm.component.attr.GodArmInfoItemUnion"
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"ArmConst=_RC"ArmConst"ArmFragmentDetailCell=_RU
"itemsTipsUI.armFragment.components.ArmFragmentDetailCell"ArmDetailSuitCell=_RU"itemsTipsUI.arm.components.ArmDetailSuitCell"
ArmDetailInfoCell=_RU"itemsTipsUI.arm.components.ArmDetailInfoCell"ArmJiBanPanel=_RU
"itemsTipsUI.arm.components.ArmJiBanPanel"ArmStarMasterCell=_RU"itemsTipsUI.arm.components.ArmStarMasterCell"ArmStarGiftCell=
_RU"itemsTipsUI.arm.components.ArmStarGiftCell"TreasureGiftPanel=_RU"itemsTipsUI.arm.components.TreasureGiftPanel"
PetGoldItemSkill=_RM"armTrayGold.component.PetTrayGoldItemSkill"TemplateItem=_RS"item.TemplateItem"
ArmPurpleGoldSuitTipsSkillItem=_RM"armPurpleGold.component.ArmPurpleGoldSuitTipsSkillItem"ArmPurpleGoldSuitTipsAttrItem=_RM
"armPurpleGold.component.ArmPurpleGoldSuitTipsAttrItem"ArmTrayGoldSuitTipsSkillItem=_RM
"armTrayGold.component.ArmTrayGoldSuitTipsSkillItem"ArmTrayGoldSuitTipsAttrItem=_RM
"armTrayGold.component.ArmTrayGoldSuitTipsAttrItem"BrochureTrayGoldNewArmCell=_RM
"brochure.trayGold.BrochureTrayGoldNewArmCell"BrochureTrayGoldNewArmTitle=_RM"brochure.trayGold.BrochureTrayGoldNewArmTitle"
_B(_M,"dispose",3912,"ctor",3758)function initLayout(a)a.panel=g.baseJsonUI:new("UI_brochure_traygold_preview")a.panel:
getUIByName("Panel_2"):setTouchEnabled(false)a.panel:getUIByName("Image_bg2"):setTouchEnabled(true)a:addWidget(a.panel)a.
_lb_name=a.panel:getUIByName("Label_heroname")a.listView=a.panel:getUIByName("ListView_newhero_des")a._panel_arm=a.panel:
getUIByName("Panel_hero")local b=lang("ui_4344")local c=a.panel:getUIByName("Label_title")c:setText(b)local d=""local e=0
local f=nil if a.arm:isTrayGoldMax()then d=a.arm["dbItem"]["name"]f=a.arm["dbItem"]["id"]e=a.arm["dbItem"].item_class else
local h=a.arm["dbItem"]["after_trayGold"]local i=g.itemFactory:getRecord(h)d=i["name"]f=i["id"]e=i.item_class end a._lb_name:
setText(d)local j=ccc3(g.qualityColourConst.getColourByQualityId(10))a._lb_name:setColor(j)a:addArmIcon(f)local k={[1]=16,[2]
=23,[3]=30,}local l=BrochureTrayGoldNewArmTitle:new()a.listView:pushBackCustomItem(l)for m,n in ipairs(k)do local o=
BrochureTrayGoldNewArmCell:new()o:setData(a.arm,m,n)a.listView:pushBackCustomItem(o)end end _B(_M,"addArmIcon",6581,
"addPurpleGoldSuit",8333,"initArmAttr",8402,"getSuitAttr",7221)function getName(a)return g.panelNameConst.
brochureTrayGoldNewArmPanel end end)_A("game/modules/brochure/trayGold/BrochureTrayGoldNewArmTitle",
"game/modules/brochure/colorGold/BrochureColorGoldNewArmTitle")_R("game/modules/brochure/trayGold/BrochureTrayGoldPanel",
function(...)module(...,_SU"tierPromotion.BasePurpleDarkGoldPanel",_PS)arm=nil ResourcesUI=_RM
"uiModule.ResourcesFreeCombineUI"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"HeroProgressItemSlot=_RM
"heroFormation.component.HeroProgressItemSlot"BrochureProxy=_RM"brochure.ext.BrochureProxy"ArmSucessEffectUtil=_RM
"arm.ArmSucessEffectUtil"FormationTipUtil=_RM"heroFormation.FormationTipUtil"UIEffectUtil=_RU"UIEffectUtil"is_level_up=nil
select_level=nil _tierMode="ctg"_proxyField="BrochureProxy"_proxyAttrMethod="getTrayGoldAttr"_resList={
"common/hero_traygold_effect","common/zijin_xuanwoTX","common/zijinpingTX_yan","common/zijin_mowangTX1",
"common/anjinTX_dianliang2","common/anjinTX_dianliang1","common/fushi_xin",}_giftChangeNoteKey="COLOR_GOLD_GIFT_CHANGE"
_closeFormationNoteKey="HERO_ARM_PANEL_CLOSE"_lihuiOkNoteKey="BROCHURE_PROGRESS_OK"_typeBtnName="Button_yulan"
_bottleWidgetName="Button_level"_copperImgName="Panel_item4"_strokeAttrLabels=false _floatPanelThree=true _rankEffectName=
"hero_traygold_effect"_rankEffectPos=ccp(75,76)_rankEffectScale=1.1 _playRankEffectOnUp=true _slotCount=2 _armBgPosY=-150
_cost1BaseColor=ccc3(0xff,0xff,0xff)_cost2BaseColor=ccc3(0xff,0xff,0xff)_upBtnLangKey="translate_3164"_configNumKey=
"brochure_trayGold_number"_rankField="trayGold_rank"_levelField="trayGold_level"_isMaxMethod="isTrayGoldMax"
_getRankLevelMethod="getTrayGoldRankAndLevel"_getNextRankLevelMethod="getNextTrayGoldRankAndLevel"_maxLevelLangKey="ui_5779"
_levelFmtLangKey="translate_3734"_upReaderKey="brochureTrayGoldUpReader"_giftPointField="trayGold_gift_point"
_giftPointOptional=true _allAttrsField="trayGold_all_atts"_singleAttrsField="trayGold_atts"_specialAttrLangKey=
"translate_3735"_condMaxLangKey="translate_3736"_condPrereqLangKey="translate_3934"_giftRedPointMethod=
"isTrayGoldGiftRedPoint"_setCanUpMethod="setCanTrayGoldUp"_showOkMethod="showUpTrayGoldOkPanel"_onButtonUpMethod=
"onButtonTrayGold"_sendUpMethod="sendBrochureToTrayGold"_beforeIdField="before_trayGold"_okPanelNameKey="armTrayGoldOkPanel"
_yulanPanelNameKey="brochureTrayGoldNewArmPanel"_attrPanelNameKey="brochureTrayGoldAttrPanel"_routeValField="trayGoldRoute"
_routePanelNameKey="brochureTrayGoldRoutePanel"_giftPanelNameKey="brochureTrayGoldGiftPanel"_suitAfterField="after_trayGold"
_suitSkillIdField="trayGoldsuit_skill_id"function getJsonName(a)return"UI_brochure_traygold_main"end function getName(a)
return g.panelNameConst.brochureTrayGoldPanel end function _initCtgExtraUI(a)a.imgBg2=a._panel:getUIByName("Image_item_bg2")
if a.imgBg2 then a.imgBg2:setVisible(false)end end _B(_M,"setCanTrayGoldUp",697,"showUpTrayGoldOkPanel",135,
"onButtonTrayGold",131,"initJieItem",6640,"_getBagNumSlot2",1611)function _resolveMaterialsSpec(a,b)local c=a.arm.dbItem
return c["trayGold_cost_item"],c.trayGold_cost_num[b],c["trayGold_cost_item2"],c.trayGold_cost_num2[b],c["trayGold_cost_coin"
]end end)_R("game/modules/brochure/trayGold/BrochureTrayGoldRoutePanel",function(...)module(...,_SU"BasePanel",_PS)
BrochureProxy=_RM"brochure.ext.BrochureProxy"_B(_M,"dispose",224,"ctor",4575)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_brochure_traygold_giftintro")a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:
createTabSound())a:updateUI()end function createEventTable(a)local b={}b["Button_atk"]=function()if a.arm.trayGoldRoute==0
then g.moduleManager.open(g.panelNameConst.armTrayGoldChangeRoutePanel,{a.arm,1,function()a.proxy:
brochureTrayGoldChooseRoute(a.arm,1,function()g.moduleManager.open(g.panelNameConst.brochureTrayGoldGiftPanel,{a.arm})a:
close()end)end})end end b["Button_def"]=function()if a.arm.trayGoldRoute==0 then g.moduleManager.open(g.panelNameConst.
armTrayGoldChangeRoutePanel,{a.arm,2,function()a.proxy:brochureTrayGoldChooseRoute(a.arm,2,function()g.moduleManager.open(g.
panelNameConst.brochureTrayGoldGiftPanel,{a.arm})a:close()end)end})end end b["Button_nor"]=function()if a.arm.trayGoldRoute==
0 then g.moduleManager.open(g.panelNameConst.armTrayGoldChangeRoutePanel,{a.arm,3,function()a.proxy:
brochureTrayGoldChooseRoute(a.arm,3,function()g.moduleManager.open(g.panelNameConst.brochureTrayGoldGiftPanel,{a.arm})a:
close()end)end})end end b["Button_atkview"]=function()if a.arm.trayGoldRoute==0 then g.moduleManager.open(g.panelNameConst.
brochureTrayGoldGiftPanel,{a.arm,1})end end b["Button_defview"]=function()if a.arm.trayGoldRoute==0 then g.moduleManager.
open(g.panelNameConst.brochureTrayGoldGiftPanel,{a.arm,2})end end b["Button_norview"]=function()if a.arm.trayGoldRoute==0
then g.moduleManager.open(g.panelNameConst.brochureTrayGoldGiftPanel,{a.arm,3})end end return b end _B(_M,"createTabSound",
6062,"updateUI",2)function getName(a)return g.panelNameConst.brochureTrayGoldRoutePanel end end)_R(
"game/modules/brochure/upgrade/BrochureUpgradeProxy",function(...)module(...,_SC"BaseProxy",_PS)AttrCalculateUtil=_RM
"heroFormation.AttrCalculateUtil"FormationTipUtil=_RM"heroFormation.FormationTipUtil"_B(_M,"ins",951)function ctor(a)super.
ctor(a)a._config=g.databaseManager.brochureStrengthenConfigReader end function essentialData(a)return{g.mainData.userdata,g.
mainData.brochureUpgradeData}end function getUpgradeLevel(a)return g.mainData.brochureUpgradeData.brochure_upgrade_level end
function upgradeIsMax(a)return a:getUpgradeLevel()>=a._config:getConfig()["upgrade_limit"]end function getExpData(a)local b=a
:getUpgradeLevel()local c={}local d=a._config:getBaseIds()for e,f in ipairs(d)do local h=a._config:
getStrengthenAddByLevelAndIndex(b,e)local i=a._config:getStrengthenMaxAddByLevelAndIndex(b,e)local j=g.mainData.
brochureUpgradeData.brochure_upgrade_map[e]table.insert(c,{type=f,value=j,index=e,max=i,add=h})end return c end function
getStrengthenInfoByIndex(a,b)return a:getExpData()[b]end _B(_M,"getUpgradeStatus",3996)function auto_select(a)local b=a:
getExpData()for c,d in ipairs(b)do if d.value<d.max then a.choose_index=c return end end end function
getStrengthenCostByLevel(a,b)return a._config:getStrengthenCostByLevel(b)end function getUpgradeCostByLevel(a,b)return a.
_config:getUpgradeCostByLevel(b)end function getAttrData(a)return g.mainData.brochureUpgradeData:getAttrData()end function
getUpgradeAttrData(a)return g.mainData.brochureUpgradeData:getUpgradeAttrData()end function getBeforeUpgradeAttrData(a)return
g.mainData.brochureUpgradeData:getBeforeUpgradeAttrData()end function strengthen(a,b,c)if a:upgradeIsMax()then g.alertSuspend
:showAlert(lang("translate_1572"))return end if a:checkIsFull(b)then g.alertSuspend:showAlert(lang("translate_1573"))return
end local d=a:getStrengthenCostByLevel(a:getUpgradeLevel())if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.
BROCHURE_POINT,d,false)then g.alertSuspend:showAlert(lang("translate_1574"))return end g.network:sendMsg(
"brochureStrategy.evolve",function(d)a:onStrengthen(d,b,c)end,{b-1})end function checkIsFull(a,b)local c=a:getExpData()[b]
return c["value"]>=c["max"]end function onStrengthen(a,b,c,d)if b=="ok"then local e,f=AttrCalculateUtil:getTotalFc()local h=g
.mainData.brochureUpgradeData.brochure_upgrade_map h[c]=h[c]+a:getExpData()[c]["add"]local i=a:getStrengthenCostByLevel(a:
getUpgradeLevel())g.spendManager:spendByInfo(g.priceTypeConst.BROCHURE_POINT,i)g.mainData.brochureUpgradeData:
setCalculateFlag()local j,k=AttrCalculateUtil:getTotalFc()local l=AttrCalculateUtil:getAttrMapDis(f,k,{1,9,4,5})g.tipsManager
:showAttributeChangeTips({["attr"]=l,["gap"]=-50})FormationTipUtil:showFcTip()if d then d()end end end function
quickStrengthen(a,b,c)if a:upgradeIsMax()then g.alertSuspend:showAlert(lang("translate_1572"))return end if a:checkIsFull(b)
then g.alertSuspend:showAlert(lang("translate_1573"))return end local d,e=a._config:getOpenQuickNeed()if g.mainData.userdata.
level<d and g.mainData.userdata.vip<e then g.alertSuspend:showAlert(string.format(lang("translate_1575"),d,e))return end
local f=a:getStrengthenCostByLevel(a:getUpgradeLevel())if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.
BROCHURE_POINT,f,false)then g.alertSuspend:showAlert(lang("translate_1574"))return end g.network:sendMsg(
"brochureStrategy.oneKeyEvolve",function(d)a:onQuickStrengthen(d,b,c)end,{b-1})end function onQuickStrengthen(a,b,c,d)if b
then local e,f=AttrCalculateUtil:getTotalFc()local h=g.mainData.brochureUpgradeData.brochure_upgrade_map h[c]=b["attr"]local
i=g.mainData.userdata:getBrochurePoint()-b["strategy"]g.spendManager:spendByInfo(g.priceTypeConst.BROCHURE_POINT,i)g.mainData
.brochureUpgradeData:setCalculateFlag()local j,k=AttrCalculateUtil:getTotalFc()local l=AttrCalculateUtil:getAttrMapDis(f,k,{1
,9,4,5})g.tipsManager:showAttributeChangeTips({["attr"]=l,["gap"]=-50})FormationTipUtil:showFcTip()if d then d()end end end
function upgrade(a,b)if a:upgradeIsMax()then g.alertSuspend:showAlert(lang("translate_1572"))return end local c=a:
getUpgradeCostByLevel(a:getUpgradeLevel())if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.BROCHURE_POINT,c,false)
then g.alertSuspend:showAlert(lang("translate_1574"))return end g.network:sendMsg("brochureStrategy.upgrade",function(d)a:
onUpgrade(d,b,c)end,{})end function onUpgrade(a,b,c,d)if b=="ok"then g.spendManager:spendByInfo(g.priceTypeConst.
BROCHURE_POINT,d)g.mainData.brochureUpgradeData:upgradeLevel()if c then c()end end end end)_R(
"game/modules/brochure/upgrade/BrochureUpgradeScene",function(...)module(...,_SU"BaseScene",_PS)BrochureUpgradeProxy=_RM
"brochure.upgrade.BrochureUpgradeProxy"ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"ResourcesFreeCombineUI=_RM
"uiModule.ResourcesFreeCombineUI"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"BrochureUpgradeIcon=_RM
"brochure.upgrade.components.BrochureUpgradeIcon"UIEffectUtil=_RU"UIEffectUtil"MAX_NUM=5 function dispose(a)if a._resourcesUI
then a._resourcesUI:dispose()a._resourcesUI=nil end if a._effect_util then a._effect_util:dispose()a._effect_util=nil end a.
proxy.choose_index=nil if a._icon then a._icon:dispose()a._icon:removeFromParentAndCleanup(true)a._icon=nil end end function
ctor(a,b,c)super.ctor(a,b,c)a.proxy=BrochureUpgradeProxy:ins()end _B(_M,"enterShow",2989)function dataReady(a)a:_initLayout()
a:_initResUI()a:_initStatus()a:sceneReady()end function _initResUI(a)a._resourcesUI=ResourcesFreeCombineUI:new()a:addChild(a.
_resourcesUI)a._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.BROCHURE_POINT,g.priceTypeConst.GOLD})end function
_initLayout(a)a.panel=g.baseJsonUI:new("UI_brochure_strategyMain")a.panel_strengthen=a.panel:getUIByName("Panel_strengthen")a
.panel_upgrade=a.panel:getUIByName("Panel_upgrade")a.panel_pic=a.panel:getUIByName("Panel_pic")a.panel_choose=a.panel:
getUIByName("Panel_choose")for b=1,MAX_NUM do a["lb_exp"..b]=a.panel:getUIByName("Label_exp"..b)a["progressbar_exp"..b]=
ProgressBarWithUI:new(a.panel:getUIByName("ProgressBar_exp"..b))a["progressbar_add"..b]=ProgressBarWithUI:new(a.panel:
getUIByName("ProgressBar_add"..b))a["lb_attr"..b]=a.panel:getUIByName("Label_attr"..b)a["img_gou"..b]=a.panel:getUIByName(
"Image_gou"..b)a["lb_add"..b]=a.panel:getUIByName("Label_add"..b)end a.lb_cost1=a.panel:getUIByName("Label_cost1")a.img_cost1
=a.panel:getUIByName("Image_cost1")a.lb_cost2=a.panel:getUIByName("Label_cost2")a.img_cost2=a.panel:getUIByName("Image_cost2"
)a.lb_upgrade=a.panel:getUIByName("Label_pinzhi")a.bt_add=a.panel:getUIByName("Button_add")a.bt_strengthen=a.panel:
getUIByName("Button_strengthen")a.bt_upgrade=a.panel:getUIByName("Button_upgrade")a:addWidget(a.panel)a.bt_add:
enableTitleStroke(ccc3(0x5c,0x33,0x22),1,true)a.bt_strengthen:enableTitleStroke(ccc3(0x5c,0x33,0x22),1,true)a.bt_upgrade:
enableTitleStroke(ccc3(0x5c,0x33,0x22),1,true)g.util.addLabelStroke(a.lb_upgrade,ccc3(0,0,0))a._effect_util=
ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel)a:addUpgradeIcon()a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())end function addUpgradeIcon(a)if a._icon then a._icon:dispose()a._icon:
removeFromParentAndCleanup(true)a._icon=nil end a._icon=BrochureUpgradeIcon:new()a._icon:setIconByIndex(a.proxy:
getUpgradeLevel())a.panel_pic:addChild(a._icon)end function _initExpStatus(a)local b=a.proxy:getExpData()for c,d in ipairs(b)
do a["lb_exp"..c]:setText(string.format("%s/%s",d["value"],d["max"]))a["lb_attr"..c]:setText(string.format(lang(
"translate_1576"),g.databaseManager.affixReader:getName(d["type"])))a:_barStatus(a["progressbar_exp"..c],d["value"],d["max"])
a:_barStatus(a["progressbar_add"..c],0,d["max"])a["lb_add"..c]:setVisible(false)end end function _initStatus(a)a.lb_upgrade:
setText(string.format(lang("translate_1577"),g.util:getChineseByNum(a.proxy:getUpgradeLevel())))a:addUpgradeIcon()if a.proxy:
upgradeIsMax()then a.panel_strengthen:setVisible(true)a.panel_upgrade:setVisible(false)a.lb_cost1:setVisible(false)a.lb_cost2
:setVisible(false)a.img_cost1:setVisible(false)a.img_cost2:setVisible(false)a.panel_choose:setVisible(false)for b,c in
ipairs(g.databaseManager.brochureStrengthenConfigReader:getBaseIds())do a:_barStatus(a["progressbar_exp"..b],0,1)a:
_barStatus(a["progressbar_add"..b],0,1)a["lb_add"..b]:setVisible(false)a["lb_exp"..b]:setText(string.format("%s/%s",0,0))a[
"lb_attr"..b]:setText(string.format(lang("translate_1576"),g.databaseManager.affixReader:getName(c)))end return else a.
lb_cost1:setText(a.proxy:getStrengthenCostByLevel(a.proxy:getUpgradeLevel()))a.lb_cost2:setText(a.proxy:
getUpgradeCostByLevel(a.proxy:getUpgradeLevel()))end a:_initExpStatus()if a.proxy:getUpgradeStatus()then a:_initUpgradeShow()
else a:_initStrengthenShow()a.proxy:auto_select()a:choose(a.proxy.choose_index,true)end end function _initStrengthenShow(a)a.
panel_upgrade:setVisible(false)a.panel_strengthen:setVisible(true)a.panel_choose:setVisible(true)a.lb_cost1:setVisible(true)a
.img_cost1:setVisible(true)end function _initUpgradeShow(a)a.panel_upgrade:setVisible(true)a.panel_strengthen:setVisible(
false)a.panel_choose:setVisible(false)a:clearAddBarStatus()end function _barStatus(a,b,c,d)local e=c/d if e>1 then b:
setPercent(100)else b:setPercent(e*100)end end function _updateChooseStatus(a)a:clearAddBarStatus()local b=a.proxy.
choose_index local c=a.proxy:getStrengthenInfoByIndex(b)a["lb_exp"..b]:setText(string.format("%s/%s",c["value"],c["max"]))a[
"lb_attr"..b]:setText(string.format(lang("translate_1576"),g.databaseManager.affixReader:getName(c["type"])))a:_barStatus(a[
"progressbar_exp"..b],c["value"],c["max"])a:_barStatus(a["progressbar_add"..b],c["value"]+c["add"],c["max"])a["lb_add"..b]:
setVisible(true)a["lb_add"..b]:setText(string.format("+%s",c["add"]))UIEffectUtil:playFadeOutAndFadeIn(a["progressbar_add"..b
],1.5,1.5)UIEffectUtil:playFadeOutAndFadeIn(a["lb_add"..b],1.5,1.5)end function clearAddBarStatus(a)for b=1,MAX_NUM do a:
_barStatus(a["progressbar_add"..b],0,1)a["lb_add"..b]:setVisible(false)end end function createTabSound(a)local b={}b[
"Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_intro"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_attr"]=g.
soundConst.SOUND_UI_NORMAL_CLICK b["Button_add"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_strengthen"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_upgrade"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Image_show"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Image_choose1"]=g.soundConst.SOUND_SELECTED b["Image_choose2"]=g.soundConst.SOUND_SELECTED b[
"Image_choose3"]=g.soundConst.SOUND_SELECTED b["Image_choose4"]=g.soundConst.SOUND_SELECTED b["Image_choose5"]=g.soundConst.
SOUND_SELECTED return b end function createTabEvent(a)local b={}b["Button_back"]=function()g.moduleManager.backScene()end b[
"Button_intro"]=function()g.moduleManager.open(g.panelNameConst.brochureUpgradeNotePanel)end b["Button_attr"]=function()g.
moduleManager.open(g.panelNameConst.brochureUpgradeAttrPanel)end b["Button_add"]=function()a:strengthen()end b[
"Button_strengthen"]=function()a:quickStrengthen()end b["Button_upgrade"]=function()a:upgrade()end b["Image_choose1"]=
function()a:choose(1)end b["Image_choose2"]=function()a:choose(2)end b["Image_choose3"]=function()a:choose(3)end b[
"Image_choose4"]=function()a:choose(4)end b["Image_choose5"]=function()a:choose(5)end b["Image_show"]=function()a:
showUpgradeInfo()end return b end function showUpgradeInfo(a)if a.proxy:upgradeIsMax()then g.alertSuspend:showAlert(lang(
"translate_1572"))return end g.moduleManager.open(g.panelNameConst.brochureUpgradeShowPanel)end function strengthen(a)local b
=function()a:_updateChooseStatus()if a.proxy:getUpgradeStatus()then a:_initUpgradeShow()end a._effect_util:playSucessEffect(
"qianghua",0)end a.proxy:strengthen(a.proxy.choose_index,b)end function quickStrengthen(a)local b=function()a:
_updateChooseStatus()if a.proxy:getUpgradeStatus()then a:_initUpgradeShow()end a._effect_util:playSucessEffect("qianghua",0)
end a.proxy:quickStrengthen(a.proxy.choose_index,b)end function upgrade(a)local b=function()a:_initStatus()g.moduleManager.
open(g.panelNameConst.brochureUpgradeOkPanel)end a.proxy:upgrade(b)end function choose(a,b,c)if a.proxy.choose_index==b and(
not c)then return end for d=1,MAX_NUM do if d==b then a["img_gou"..d]:setVisible(true)else a["img_gou"..d]:setVisible(false)
end end a.proxy.choose_index=b a:_updateChooseStatus()end function getName(a)return g.sceneNameConst.brochureUpgradeScene end
end)_R("game/modules/brochure/upgrade/components/BrochureAttrDetailCell",function(...)module(...,_SU"BaseUI",_PS)_labelHeight
=30 _titleHeight=50 ImageArr={"publicSource/word/public_word_jichushuxing.png",
"publicSource/word/public_word_tuposhuxing.png"}_B(_M,"createInstance",199,"ctor",1013,"init",4907)function setData(a,b,c)if
c==nil then return end if b==1 then a.img_title:loadTexture(ImageArr[1])else a.img_title:loadTexture(ImageArr[2])end local d=
#c local e=d*_labelHeight+_titleHeight local f=0 for h=d,1,-1 do local i=c[h][1]local j=c[h][2]f=f+1 local k=Label:create()k:
setFontSize(22)k:setColor(ccc3(0xce,0xba,0xad))k:setAnchorPoint(ccp(0,0))if b==1 then k:setText(string.format(lang(
"translate_1576"),g.databaseManager.affixReader:getRowById(i)["display_name"]..":"))else if c[h][4]then k:setText(string.
format(lang("translate_1578"),g.databaseManager.affixReader:getRowById(i)["display_name"]..":"))else k:setText(g.
databaseManager.affixReader:getRowById(i)["display_name"]..":")end end local l=Label:create()l:setFontSize(22)l:setColor(
ccc3(0xce,0xba,0xad))l:setAnchorPoint(ccp(0,0))if c[h][4]then l:setText(string.format("%s%%",j/100))else l:setText(g.
databaseManager.affixReader:getShowValue(i,j))end local m=Layout:create()m:setSize(CCSizeMake(200,30))m:addChild(k)l:
setPositionX(140)m:setColor(ccc3(0,0,0))m:addChild(l)m:setPosition(ccp(100,_labelHeight*(f-1)+5))a:addChild(m)end a.
panel_title:setPositionY(30*d+5)a.panel:setSize(CCSizeMake(a.panel:getSize().width,e))a:setSize(CCSizeMake(a.panel:getSize().
width,e))end end)_R("game/modules/brochure/upgrade/components/BrochureNoteDetailCell",function(...)module(...,_SU"BaseUI",_PS
)BrochureUpgradeConst=_RC"BrochureUpgradeConst"_labelHeight=30 _titleHeight=50 ImageArr={
"publicSource/word/public_word_jinnangshengji.png","publicSource/word/public_word_jinnangshengxing.png",
"publicSource/word/public_word_jinnnangtujian.png"}_B(_M,"createInstance",199,"ctor",1013,"init",4907)function setData(a,b,c)
if c==nil then return end if b==BrochureUpgradeConst.TYPE_LEVEL then a.img_title:loadTexture(ImageArr[1])elseif b==
BrochureUpgradeConst.TYPE_STAR then a.img_title:loadTexture(ImageArr[2])elseif b==BrochureUpgradeConst.TYPE_BOOK then a.
img_title:loadTexture(ImageArr[3])end local d=#c local e=d*_labelHeight+_titleHeight local f=0 for g=d,1,-1 do local h=c[g][1
]local i=c[g][2]f=f+1 local j=Label:create()j:setFontSize(22)j:setAnchorPoint(ccp(0,0))j:setText(h)j:setPositionX(-80)local k
=Label:create()k:setFontSize(22)k:setAnchorPoint(ccp(0,0))k:setText(string.format(lang("translate_1570"),i))local l=c[g][3]if
l then j:setColor(ccc3(0x42,0xcd,0x46))k:setColor(ccc3(0x42,0xcd,0x46))else j:setColor(ccc3(0xce,0xba,0xad))k:setColor(ccc3(
0xce,0xba,0xad))end local m=Layout:create()m:setSize(CCSizeMake(200,30))m:addChild(j)k:setPositionX(200)m:setColor(ccc3(0,0,0
))m:addChild(k)m:setPosition(ccp(100,_labelHeight*(f-1)+5))a:addChild(m)end a.panel_title:setPositionY(30*d+5)a.panel:
setSize(CCSizeMake(a.panel:getSize().width,e))a:setSize(CCSizeMake(a.panel:getSize().width,e))end end)_R(
"game/modules/brochure/upgrade/components/BrochureUpgradeAttrPanel",function(...)module(...,_SU"BasePanel",_PS)
BrochureUpgradeProxy=_RM"brochure.upgrade.BrochureUpgradeProxy"BrochureAttrDetailCell=_RM
"brochure.upgrade.components.BrochureAttrDetailCell"_B(_M,"ctor",4578,"dataReady",1553)function _initLayout(a,b)a.panel=g.
baseJsonUI:new("UI_brochure_strategyAttr")a.listview=a.panel:getUIByName("ListView_resonate")a:addWidget(a.panel)a:
setOutSideClose(true)end function _setData(a)local b=BrochureAttrDetailCell:new()b:setData(1,a:getBaseData())a.listview:
pushBackCustomItem(b)local c=BrochureAttrDetailCell:new()c:setData(2,a.proxy:getUpgradeAttrData())a.listview:
pushBackCustomItem(c)end function getBaseData(a)local b={}for c,d in ipairs(a.proxy:getAttrData())do table.insert(b,{d[1],g.
mainData.brochureUpgradeData:getAttr(d[1]),d[3]})end return b end _B(_M,"dispose",224)function getName(a)return g.
panelNameConst.brochureUpgradeAttrPanel end end)_R("game/modules/brochure/upgrade/components/BrochureUpgradeIcon",function(
...)module(...,_SU"BaseUI",_PS)_B(_M,"createInstance",199,"ctor",1532,"addEffect",6092)function setScaleIcon(a,b)if a.icon
then a.icon:setScale(b)end if a.effectSprite then a.effectSprite:setScale(b)end end function setIconByIndex(a,b)local c=g.
databaseManager.brochureStrengthenConfigReader:getConfig()local d=c["pic"]local e=c["effect"]if not(e[b]==0)then if a.
effectSprite==nil then a:addEffect(e[b],"common/")end else if a.icon==nil then a.icon=ImageView:create()a.icon:loadTexture(
string.format("gameImage/icon/BrochureStrategy/%s.png",d[b]))a:addChild(a.icon)end a:setSize(a.icon:getSize())end end
function dispose(a)if a.effectSprite then a.effectSprite:dispose()a.effectSprite=nil end end end)_R(
"game/modules/brochure/upgrade/components/BrochureUpgradeNotePanel",function(...)module(...,_SU"BasePanel",_PS)
BrochureUpgradeProxy=_RM"brochure.upgrade.BrochureUpgradeProxy"BrochureNoteDetailCell=_RM
"brochure.upgrade.components.BrochureNoteDetailCell"BrochureUpgradeConst=_RC"BrochureUpgradeConst"_B(_M,"ctor",4578,
"dataReady",1553)function _initLayout(a,b)a.panel=g.baseJsonUI:new("UI_brochure_strategyIntro")a.listview=a.panel:
getUIByName("ListView_resonate")a:addWidget(a.panel)a:setOutSideClose(true)end function _setData(a)local b=
BrochureNoteDetailCell:new()b:setData(BrochureUpgradeConst.TYPE_LEVEL,a:getData(BrochureUpgradeConst.TYPE_LEVEL))a.listview:
pushBackCustomItem(b)local c=BrochureNoteDetailCell:new()c:setData(BrochureUpgradeConst.TYPE_STAR,a:getData(
BrochureUpgradeConst.TYPE_STAR))a.listview:pushBackCustomItem(c)local d=BrochureNoteDetailCell:new()d:setData(
BrochureUpgradeConst.TYPE_BOOK,a:getData(BrochureUpgradeConst.TYPE_BOOK))a.listview:pushBackCustomItem(d)end function
getData(a,b)local c={}for d,e in ipairs(a:getDbData()[b])do local f=g.databaseManager.brochureStrengthenConfigReader:
getNoteByType(b)local h=string.format("%s%s",f,e.need)local i=false for j,k in ipairs(g.mainData.brochureUpgradeData.
brochure_upgrade_ids)do if k==e.id then i=true end end table.insert(c,{h,e.strategy,i})end return c end function getDbData(a)
if a._dbData then return a._dbData end a._dbData={}local b=g.databaseManager.brochureStrengthenReader:getAllIds()for c,d in
ipairs(b)do local e=g.databaseManager.brochureStrengthenReader:getRowById(d)if a._dbData[e["type"]]==nil then a._dbData[e[
"type"]]={}end table.insert(a._dbData[e["type"]],e)end return a._dbData end function dispose(a)super.dispose(a)a._dbData=nil
end function getName(a)return g.panelNameConst.brochureUpgradeNotePanel end end)_R(
"game/modules/brochure/upgrade/components/BrochureUpgradeOkPanel",function(...)module(...,_SU
"tierPromotion.BaseUpgradeOkPanel",_PS)BrochureUpgradeProxy=_RM"brochure.upgrade.BrochureUpgradeProxy"BrochureUpgradeIcon=_RM
"brochure.upgrade.components.BrochureUpgradeIcon"_uiJson="UI_brochure_strategyUpgradeSucess"_attrCount=7 _rollCount=7
_fixedAction12Frames=260 _giftEffectMode="no_gift"function parseArgs(a,b)a.proxy=a.BrochureUpgradeProxy:ins()end function
updateValue(a)local b=a.proxy:getUpgradeLevel()-1 a.title:loadTexture(string.format("%s%s.png",g.resPathConst.
PublicWordSource,"public_word_tupochenggong"))a.panel_gift:setVisible(false)a.labelName1:setText(string.format(lang(
"translate_1577"),g.util:getChineseByNum(b)))a.labelName2:setText(string.format(lang("translate_1577"),g.util:
getChineseByNum(b+1)))a.attr_add={}local c=g.databaseManager.brochureStrengthenConfigReader local d=g.databaseManager.
affixReader for e,f in ipairs(a.proxy:getBeforeUpgradeAttrData())do local h=a[string.format("label_attrName%s",e)]h:
setPositionX(h:getPositionX()-60)local i,j,k,l=f[1],f[2],f[3],f[4]local m=d:getName(i)if l then local n=c:
getPreUpgradeAddByLevelAndIndex(b,k)local o=j+n local p=string.format("%s%%",n/100)a:_setAttrRow(e,string.format(lang(
"translate_1578"),m),string.format("%s%%",j/100),string.format("%s%%",o/100),tonumber(p),p)else local q=c:
getUpgradeAddByLevelAndIndex(b,k)local r=j+q local s=d:getShowValue(i,q)a:_setAttrRow(e,tostring(m),d:getShowValue(i,j),d:
getShowValue(i,r),tonumber(s),s)end end end function _creatImage(a)local b=a.BrochureUpgradeIcon:new()b:setScaleIcon(0.7)b:
setIconByIndex(a.proxy:getUpgradeLevel())return b end function getName(a)return g.panelNameConst.brochureUpgradeOkPanel end
end)_R("game/modules/brochure/upgrade/components/BrochureUpgradeShowPanel",function(...)module(...,_SU"BasePanel",_PS)
BrochureUpgradeProxy=_RM"brochure.upgrade.BrochureUpgradeProxy"BrochureUpgradeIcon=_RM
"brochure.upgrade.components.BrochureUpgradeIcon"COMPOSE_LANGUANG="decompose/baowuhecheng_languang_1"COMPOSE_FAZHEN=
"decompose/baowuhecheng_fazhen_1"_B(_M,"ctor",4578)function dataReady(a)a:loadRes()a:_initLayout()a:_setData()a:panelReady()
end function loadRes(a)g.assetManager:loadRes(COMPOSE_LANGUANG)g.assetManager:loadRes(COMPOSE_FAZHEN)end function unloadRes(a
)g.assetManager:removeRes(COMPOSE_LANGUANG)g.assetManager:removeRes(COMPOSE_FAZHEN)end function _initLayout(a,b)a.panel=g.
baseJsonUI:new("UI_brochure_strategyUpgradeShow")a.panel_pic1=a.panel:getUIByName("Panel_pic1")a.panel_pic2=a.panel:
getUIByName("Panel_pic2")a.img_fazhen=a.panel:getUIByName("Image_fazhen")a.img_fazhen2=a.panel:getUIByName("Image_fazhen2")a.
lb_name1=a.panel:getUIByName("Label_name1")a.lb_name2=a.panel:getUIByName("Label_name2")for c=1,7 do a["lb_num"..c]=a.panel:
getUIByName("Label_num"..c)a["lb_attr"..c]=a.panel:getUIByName("Label_attrName"..c)a["lb_attrBefore"..c]=a.panel:getUIByName(
"Label_attrBefore"..c)a["lb_attrAfter"..c]=a.panel:getUIByName("Label_attrAfter"..c)end a:addWidget(a.panel)a:
setOutSideClose(true)local d=g.uiEffectUtil:playArmature("baowuhecheng_fazhen_1",nil,ccp(0,0),0,a.img_fazhen)d:setScale(0.55)
local e=g.uiEffectUtil:playArmature("baowuhecheng_languang_1",nil,ccp(0,0),0,a.img_fazhen)e:setScale(0.8)local f=g.
uiEffectUtil:playArmature("baowuhecheng_fazhen_1",nil,ccp(0,0),0,a.img_fazhen2)f:setScale(0.55)local h=g.uiEffectUtil:
playArmature("baowuhecheng_languang_1",nil,ccp(0,0),0,a.img_fazhen2)h:setScale(0.8)end function _setData(a)local b=a.proxy:
getUpgradeLevel()a.lb_name1:setText(string.format(lang("translate_1577"),g.util:getChineseByNum(b)))a.lb_name2:setText(string
.format(lang("translate_1577"),g.util:getChineseByNum(b+1)))a._icon1=BrochureUpgradeIcon:new()a._icon1:setIconByIndex(b)a.
_icon1:setScaleIcon(0.7)a.panel_pic1:addChild(a._icon1)a._icon2=BrochureUpgradeIcon:new()a._icon2:setIconByIndex(b+1)a._icon2
:setScaleIcon(0.7)a.panel_pic2:addChild(a._icon2)for c,d in ipairs(a.proxy:getUpgradeAttrData())do local e=d[3]local f=d[4]
local h=0 if f then h=g.databaseManager.brochureStrengthenConfigReader:getPreUpgradeAddByLevelAndIndex(b,e)a["lb_attr"..c]:
setText(string.format(lang("translate_1578"),g.databaseManager.affixReader:getName(d[1])))else h=g.databaseManager.
brochureStrengthenConfigReader:getUpgradeAddByLevelAndIndex(b,e)a["lb_attr"..c]:setText(string.format("%s",g.databaseManager.
affixReader:getName(d[1])))end local i=d[2]+h if f then a["lb_attrBefore"..c]:setText(string.format("%s%%",d[2]/100))a[
"lb_attrAfter"..c]:setText(string.format("%s%%",i/100))a["lb_num"..c]:setText(string.format("%s%%",h/100))else a[
"lb_attrBefore"..c]:setText(g.databaseManager.affixReader:getShowValue(d[1],d[2]))a["lb_attrAfter"..c]:setText(g.
databaseManager.affixReader:getShowValue(d[1],i))a["lb_num"..c]:setText(g.databaseManager.affixReader:getShowValue(d[1],h))
end end end function dispose(a)super.dispose(a)a:unloadRes()if a._icon1 then a._icon1:dispose()a._icon1=nil end if a._icon2
then a._icon2:dispose()a._icon2=nil end end function getName(a)return g.panelNameConst.brochureUpgradeShowPanel end end)

_R("game/modules/brochure/purpleGold/BrochurePurpleGoldGiftDesPanel",function(...)
module( ... , seeall("ui.BasePanel") , package.seeall)
function ctor(self, options,args)
super.ctor(self, options,args) if type(args)~="table"then if self.abortCtor then self:abortCtor()else self._closedDuringCtor=true end return end
self.pos = args[1]
self.gift = args[2]
self.type = args[3]
self:initLayout()
self:setOutSideClose(true,true,true)
self:initGift()
end
function initLayout(self)
self.panel = g.baseJsonUI:new("UI_pet_purpleGold_tips")
self:addWidget(self.panel)
self.panel:setAnchorPoint(ccp(0.5*(self.type-1),0))
self.panel:setPosition(self.pos)
self.labelTitle = self.panel:getUIByName("Label_title")
self.labelDes = self.panel:getUIByName("Label_explain")
end
function getName(self)
return g.panelNameConst.petPurpleGoldGiftDesPanel
end
function dispose(self)
super.dispose(self)
end
function initGift(self)
local record = g.databaseManager.herogiftReader:getRowById(self.gift)
self.labelTitle:setText(record.name)
self.labelDes:setText(record.des)
end
end)
