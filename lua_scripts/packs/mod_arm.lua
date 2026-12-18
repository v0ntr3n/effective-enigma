local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local
_SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru _R("game/modules/arm/ArmExtMainPanel",function(
...)module(...,_SU"BasePanel",_PS)ArmInfoUIAdapter=_RM"arm.component.ArmInfoUIAdapter"ArmStrengthUIAdapter=_RM
"arm.component.ArmStrengthUIAdapter"ArmAdvanceUIAdapter=_RM"arm.component.ArmAdvanceUIAdapter"ArmWashUIAdapter=_RM
"arm.component.ArmWashUIAdapter"ArmRuneUIAdapter=_RM"arm.component.ArmRuneUIAdapter"BaoWuAdvanceUIAdapter=_RM
"arm.component.BaoWuAdvanceUIAdapter"BaoWuStrengthUIAdapter=_RM"arm.component.BaoWuStrengthUIAdapter"AwakeInfoUIAdapter=
_RM"arm.component.AwakeInfoUIAdapter"AwakeAdvanceUIAdapter=_RM"arm.component.AwakeAdvanceUIAdapter"ArmProxy=_RM
"arm.ArmProxy"FormationTipUtil=_RM"heroFormation.FormationTipUtil"TabButtonList=_RU"TabButtonList"ArmConst=_RC"ArmConst"
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"FormationUtil=_RM"heroFormation.FormationUtil"UIEffectUtil=_RU
"UIEffectUtil"ArmRedStarView=_RM"pet.component.PetAdvanceStarView"ArmRedProxy=_RM"armRed.ArmRedProxy"ArmGoldProxy=_RM
"armGold.ArmGoldProxy"ArmDarkGoldProxy=_RM"armDarkGold.ArmDarkGoldProxy"ArmPurpleGoldProxy=_RM
"armPurpleGold.ArmPurpleGoldProxy"ArmColorGoldProxy=_RM"armColorGold.ArmColorGoldProxy"ArmTrayGoldProxy=_RM
"armTrayGold.ArmTrayGoldProxy"AwakeGildGoldProxy=_RM"armGildGold.AwakeGildGoldProxy"ArmIronGoldProxy=_RM
"armIronGold.ArmIronGoldProxy"FormationProxy=_RM"formation.FormationProxy"ArmEvolveProxy=_RM"armEvolve.ArmEvolveProxy"
_enableGildAndIronGold=true function addNoter(a)regNotification(g.noteConst.HERO_REMOVE_ARMING_OK,a.receiveArmFormationNoter,
a)regNotification(g.noteConst.HERO_ADD_ARMING_OK,a.receiveArmFormationNoter,a)regNotification(g.noteConst.HERO_TRANSFER_ARMING_OK,
a.receiveArmFormationNoter,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)end function removeNoter(a)
removeNotification(g.noteConst.HERO_REMOVE_ARMING_OK,a)removeNotification(g.noteConst.HERO_ADD_ARMING_OK,a)
removeNotification(g.noteConst.HERO_TRANSFER_ARMING_OK,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end _B(_M,
"loadRes",6678,"removeRes",6679)function dispose(a)a:unregGuide()a._resourcesUI:dispose()g.bezierGrainUtil:clearAll()if
a.armBg and not tolua.isnull(a.armBg)then a.armBg:dispose()end a.armBg=nil if a._effect_util then a._effect_util:dispose()
end a._effect_util=nil a.arm=nil a._type=nil a.tabButtons=nil a._last_master_level=nil a._list_data=nil a._list_index=
nil a._list_max_num=nil a._arm_icon_x=nil a._lst_hero_name=nil a._is_show_change=nil a._is_show_page=nil a._panel_data=
nil a._open_data=nil a.guide_flag=nil a._is_play_effect=nil a._tab_Index_Map=nil local b,c,d=a.proxy:getFormationAddAtt()
sendNotification(g.noteConst.NOTE_FC_AND_ATTR_ADD,{b,c,d})a.proxy=nil a:removeNoter()a:removeSubPanel()a:removeRes()
super.dispose(a)end function ctor(a,b,c)super.ctor(a,b,c)a.proxy=a.ArmProxy:ins()a.proxy:setOriginalFormationAddAtt()if
type(c)~="table"or not c[1]then return end a.arm=c[1]a.arm_type=a.arm["type"]a._arm_icon_x=0 a._bagArms=c["bagArms"]a._heroArms
=c["heroArms"]a._is_show_change=c["show_change"]or false a._is_show_page=c["show_page"]or false a._type=c[2]or ArmConst.OP_INFO
a._is_only_show_armInfo=c["only_show_armInfo"]or false a._is_show_page_armMaster=c["show_page_armMaster"]or false a._is_hide_owner
=c["hide_owner"]or false a._is_other_view=c["is_other_view"]or false a.guide_flag=false a:dataReady()end _B(_M,
"dataReady",3039)function initLayout(a)a.panel=g.baseJsonUI:new("UI_armAndTreasure_main")a:addWidget(a.panel)a.panel:addEvent(
a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a._backBtn=a.panel:getUIByName("Button_back")a._layer
=a.panel:getUIByName("Panel_layer")a._layer_icon=a.panel:getUIByName("Panel_icon")a._label_name=a.panel:getUIByName(
"Label_name")a._panel_touch=a.panel:getUIByName("Panel_touch")a._lb_owner=a.panel:getUIByName("Label_owner")a._img_left=
a.panel:getUIByName("Image_left")a._img_right=a.panel:getUIByName("Image_right")a._img_title=a.panel:getUIByName(
"Image_title")a._panel_class=a.panel:getUIByName("Panel_grade")a._lb_quality=a.panel:getUIByName("Label_pinzhi")a._lb_class
=a.panel:getUIByName("Label_grade")a._lb_classNum=a.panel:getUIByName("Label_gradeNum")a._img_change_red=a.panel:getUIByName(
"Image_red")a._btn_change=a.panel:getUIByName("Button_change")a._btn_disboard=a.panel:getUIByName("Button_discharge")a._panel_wash
=a.panel:getUIByName("Panel_wash")a._bt_attr=a.panel:getUIByName("Button_attr")a._bt_attrChange=a.panel:getUIByName(
"Button_attrChange")a._bt_lock=a.panel:getUIByName("Button_lock")a._img_change_red:setVisible(false)a._panel_cover_tab=a.panel:getUIByName(
"Panel_cover_tab")a._panel_cover_tab:setVisible(false)a._btn_change:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a._btn_disboard:enableTitleStroke(
ccc3(0x5c,0x33,0x20),1,true)g.util.addLabelStroke(a._lb_owner,ccc3(0,0,0))g.util.addLabelStroke(a._label_name,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_quality,ccc3(0,0,0))g.util.addLabelStroke(a._lb_class,ccc3(0,0,0))g.util.addLabelStroke(a._lb_classNum,
ccc3(0,0,0))a._img_second_red=a.panel:getUIByName("Image_label1Red")a._img_third_red=a.panel:getUIByName(
"Image_label2Red")a._runeRed=a.panel:getUIByName("Image_label5")a._runeRed:setVisible(false)a._img_four_red=a.panel:getUIByName(
"Image_label4")a._img_four_red:setVisible(false)a.button_toRed=a.panel:getUIByName("Button_toRed")a.button_star=a.panel:getUIByName(
"Button_star")a.image_redpoint=a.panel:getUIByName("Image_redpoint")a.image_redpoint:setVisible(false)a.image_redpoint_star
=a.panel:getUIByName("Image_redpoint_star")a.image_redpoint_star:setVisible(false)a._btn_evolve=a.panel:getUIByName(
"Button_evolve")a._img_evolve_red=a.panel:getUIByName("Image_redpoint_evolve")a._btn_evolve:setVisible(false)a._img_evolve_red:setVisible(
false)a._btn_gold=a.panel:getUIByName("Button_gold")a._btn_gold:setVisible(false)a._img_gold_red=a.panel:getUIByName(
"Image_redpoint_gold")a._img_gold_red:setVisible(false)a._btn_darkGold=a.panel:getUIByName("Button_darkGold")a._btn_darkGold:setVisible(
false)a._img_darkGold_red=a.panel:getUIByName("Image_redpoint_darkGold")a._img_darkGold_red:setVisible(false)a._btn_purpleGold
=a.panel:getUIByName("Button_purpleGold")a._btn_purpleGold:setVisible(false)a._img_purpleGold_red=a.panel:getUIByName(
"Image_redpoint_purpleGold")a._img_purpleGold_red:setVisible(false)a._btn_colorGold=a.panel:getUIByName(
"Button_colorGold")a._btn_colorGold:setVisible(false)a._img_colorGold_red=a.panel:getUIByName("Image_redpoint_colorGold")
a._img_colorGold_red:setVisible(false)a._btn_trayGold=a.panel:getUIByName("Button_trayGold")a._btn_trayGold:setVisible(
false)a._img_trayGold_red=a.panel:getUIByName("Image_redpoint_trayGold")a._img_trayGold_red:setVisible(false)a._btn_gildGold
=a.panel:getUIByName("Button_gildGold")a._img_gildGold_red=a.panel:getUIByName("Image_redpoint_gildGold")a._btn_ironGold
=a.panel:getUIByName("Button_ironGold")a._btn_ironGold:setVisible(false)a._img_ironGold_red=a.panel:getUIByName(
"Image_redpoint_ironGold")a._img_ironGold_red:setVisible(false)a._btn_runeReborn=a.panel:getUIByName("Button_rune_reset")
a._effect_util=a.ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel)a:initListData()a:initImageTitle()a:_setLockButtonStatus()
a:initButtons(a._type)local b=false if a._list_data and a._list_index and a._list_max_num>1 then b=true end a._img_left:setVisible(
b)a._img_left:setTouchEnabled(b)a._img_right:setVisible(b)a._img_right:setTouchEnabled(b)if ArmConst.isTreasure(a.arm_type)
then a._layer_icon=a.panel:getUIByName("Panel_peishi")end a._star=ArmRedStarView:new()a._star:regUI(a.panel:getUIByName(
"Panel_star"),260)if ArmConst.isArm(a.arm_type)then local c=g.resPathConst.PublicSource..
"button/public_button_zhuangbeishengjin.png"a._btn_gold:loadTextures(c,c,c)elseif ArmConst.isTreasure(a.arm_type)then a._btn_darkGold:loadTextures(
"jsonUI/publicSource/button/public_button_peishianjin.png",nil,nil)end a:updateArm()end function initImageTitle(a)local
b=nil local c="jsonUI/publicSource/button/public_button_hongzhuangjinjie.png"if(ArmConst.isAwake(a.arm_type))then b=
"jsonUI/publicSource/word/public_word_title_zhenbao.png"c="jsonUI/publicSource/button/public_button_baowushenghong.png"
elseif(ArmConst.isTreasure(a.arm_type))then b="jsonUI/publicSource/word/public_word_title_baowu.png"elseif(ArmConst.isArm(
a.arm_type))then b="jsonUI/publicSource/word/public_word_title_zhuangbei.png"end a.button_toRed:loadTextureNormal(c)a._img_title:loadTexture(
b)end function initListData(a)local b=function(a,b)if a and b then for c,d in pairs(a)do if d==b then return c end end
end end if a.arm["formationPos"]and a._is_show_page then if(a.arm["type"]==7)then a._list_data=g.mainData.heroFormationData:getAllAwakes()
elseif(a.arm["type"]==5 or a.arm["type"]==6)then a._list_data=g.mainData.heroFormationData:getAllTreasures()else a._list_data
=g.mainData.heroFormationData:getAllArms()end a._list_max_num=#a._list_data a._list_index=b(a._list_data,a.arm)end if a.arm[
"formationPos"]and a._is_show_page_armMaster then local c=a.arm:getArmInfo()if(ArmConst.isTreasure(a.arm_type))then a._list_data
=c:getTreasureTemp()elseif(ArmConst.isArm(a.arm_type))then a._list_data=c:getArmsTemp()end a._list_max_num=#a._list_data
a._list_index=b(a._list_data,a.arm)end end function initResouceUI(a)a._resourcesUI=a.ResourcesFreeCombineUI:new()if(
ArmConst.isAwake(a.arm_type))then a._resourcesUI:regInfo({{g.priceTypeConst.ITEM,305001},g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
else a._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})end local b=a._resourcesUI:getOriginalY()
a._resourcesUI:setPositionY(b+10)a:addChild(a._resourcesUI)end function changeResouceUI(a,b)if(ArmConst.isAwake(a.arm_type))
then a._resourcesUI:regInfo({{g.priceTypeConst.ITEM,305001},g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})else a._resourcesUI:regInfo({
g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})end if b==1 and(ArmConst.isArm(a.arm_type))then a._resourcesUI:regInfo({
g.priceTypeConst.FC,g.priceTypeConst.GOLD,g.priceTypeConst.TOWER_COIN,{g.priceTypeConst.ITEM,15103}})end end function
initButtons(a,b)a._btn_info=a.panel:getUIByName("Button_label3")a._btn_strength=a.panel:getUIByName("Button_label1")a._btn_advance
=a.panel:getUIByName("Button_label2")a._btn_wash=a.panel:getUIByName("Button_label4")a._btn_rune=a.panel:getUIByName(
"Button_label5")a._btn_info:setTitleText(lang("legion_info"))a._btn_strength:setTitleText(lang("strength"))a._btn_advance:setTitleText(
lang("advance"))a._btn_wash:setTitleText(lang("wash"))a._btn_info:setVisible(false)a._btn_strength:setVisible(false)a._btn_advance:setVisible(
false)a._btn_wash:setVisible(false)a._btn_rune:setVisible(false)a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(
ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))local c=nil local d={}if(ArmConst.isAwake(
a.arm_type))then a._btn_strength:setTitleText(lang("hero_jinjie"))c={a._btn_info,a._btn_strength}a._btn_info:setVisible(
true)a._btn_strength:setVisible(true)d[a._btn_info]=function()a:showSubPanel(ArmConst.OP_INFO)end d[a._btn_strength]=
function()a:showSubPanel(ArmConst.OP_PROGRESS)a:nextGuide()end elseif(ArmConst.isArm(a.arm_type))then a._btn_info:setVisible(
true)a._btn_strength:setVisible(true)a._btn_advance:setVisible(true)a._btn_wash:setVisible(true)a._btn_rune:setVisible(
true)c={a._btn_info,a._btn_strength,a._btn_advance,a._btn_wash,a._btn_rune}d[a._btn_info]=function()a:showSubPanel(
ArmConst.OP_INFO)end d[a._btn_strength]=function()a:changeResouceUI()a:showSubPanel(ArmConst.OP_STRENGTH)a:nextGuide()
end d[a._btn_advance]=function()a:changeResouceUI()a:showSubPanel(ArmConst.OP_PROGRESS)end d[a._btn_wash]=function()a:changeResouceUI(
1)a:showSubPanel(ArmConst.OP_WASH)end d[a._btn_rune]=function()a:changeResouceUI()a:showSubPanel(ArmConst.OP_RUNE)end
else a._btn_info:setVisible(true)a._btn_strength:setVisible(true)a._btn_advance:setVisible(true)c={a._btn_info,a._btn_strength,
a._btn_advance}d[a._btn_info]=function()a:showSubPanel(ArmConst.OP_INFO)end d[a._btn_strength]=function()a:showSubPanel(
ArmConst.OP_STRENGTH)a:nextGuide()end d[a._btn_advance]=function()a:showSubPanel(ArmConst.OP_PROGRESS)end end a.tabButtons:setBtnList(
c)a.tabButtons:setButtons(d)a.tabButtons:setDefaultSelect(c[b])a.tabButtons:setAllDefaultSound()end function updateArm(a)
if(ArmConst.isAwake(a.arm_type))then a:initPanelData_awake()else a:initPanelData()end a:updateBaseInfo()a:addArmBg()if a._open_data[
a._type]then a:showSubPanel(a._type)else a.tabButtons:setDefaultSelect(a._btn_info)a:showSubPanel(ArmConst.OP_INFO)end a:updateTabRedState()
if(a._is_only_show_armInfo)then a.button_toRed:setVisible(false)a.button_star:setVisible(false)a._btn_gold:setVisible(
false)a._btn_darkGold:setVisible(false)a._btn_purpleGold:setVisible(false)a._btn_colorGold:setVisible(false)a._btn_trayGold:setVisible(
false)a._btn_gildGold:setVisible(false)if a._btn_ironGold then a._btn_ironGold:setVisible(false)end return end if(g.mainData.userdata.red_arm_close)
then a.button_toRed:setVisible(false)else a.button_toRed:setVisible(a.arm["dbItem"]["if_red"]==1)if(a.FormationUtil:isArmCanToRed(
a.arm))then a.image_redpoint:setVisible(true)end end if(ArmConst.isArm(a.arm_type)and a.arm["dbItem"]["quality"]>=6 and
g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_89))then a.button_star:setVisible(true)a.image_redpoint_star:setVisible(
a.ArmRedProxy:ins():isCanUpgradeStar(a.arm))a._btn_darkGold:loadTextures(
"jsonUI/publicSource/button/public_button_zhuangbeianjin.png",nil,nil)elseif(ArmConst.isTreasure(a.arm_type)and a.arm[
"dbItem"]["quality"]>=6 and g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_91))then a.button_star:setVisible(
true)a._btn_gold:loadTextures("jsonUI/publicSource/button/public_button_peishishengjin.png",nil,nil)a._btn_darkGold:loadTextures(
"jsonUI/publicSource/button/public_button_peishianjin.png",nil,nil)a.image_redpoint_star:setVisible(a.ArmRedProxy:ins():isTreasureCanUpgradeStar(
a.arm))elseif(ArmConst.isAwake(a.arm_type)and a.arm["dbItem"]["quality"]>=6 and g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_92))then a.button_star:setVisible(true)a.image_redpoint_star:setVisible(a.ArmRedProxy:ins():isAwakeCanUpgradeStar(
a.arm))else a.button_star:setVisible(false)end a._btn_gold:setVisible(a.arm:isCanUpGold())a._btn_darkGold:setVisible(a.arm:isCanUpDarkGold())
a._btn_purpleGold:setVisible(a.arm:isCanUpPurpleGold()and ArmConst.OP_WASH~=a._type and ArmConst.OP_RUNE~=a._type)a._btn_colorGold:setVisible(
a.arm:isCanUpColorGold()and ArmConst.OP_WASH~=a._type and ArmConst.OP_RUNE~=a._type)a._btn_trayGold:setVisible(a.arm:isCanUpTrayGold()
and ArmConst.OP_WASH~=a._type and ArmConst.OP_RUNE~=a._type)if a._enableGildAndIronGold then a._btn_gildGold:setVisible(
a.arm:isCanUpGildGold()and ArmConst.OP_WASH~=a._type and ArmConst.OP_RUNE~=a._type)a._btn_ironGold:setVisible(a.arm:isCanUpIronGold()
and ArmConst.OP_WASH~=a._type and ArmConst.OP_RUNE~=a._type)else a._btn_gildGold:setVisible(false)if a._btn_ironGold
then a._btn_ironGold:setVisible(false)end end if a.arm:isCanUpGold()then local b=a.ArmGoldProxy:ins()if ArmConst.isAwake(
a.arm_type)then a._img_gold_red:setVisible(b:isAwakeCanToGold(a.arm))elseif ArmConst.isTreasure(a.arm_type)then a._img_gold_red:setVisible(
b:isTreasureCanToGold(a.arm))elseif ArmConst.isArm(a.arm_type)then a._img_gold_red:setVisible(b:isArmCanToGold(a.arm))
end else a._img_gold_red:setVisible(false)end a._btn_evolve:setVisible(a.arm["dbItem"]["if_upgrade"]==1)a._img_evolve_red:setVisible(
a.FormationUtil:isArmCanEvolve(a.arm))if ArmConst.isArm(a.arm_type)then local c=ccp(a._btn_gold:getPositionX(),313)local
d=ccp(a._btn_darkGold:getPositionX(),402)if(a.arm["dbItem"]["if_upgrade"]==1)then a._btn_gold:setPosition(ccp(c.x,c.y+95))
a._btn_darkGold:setPosition(ccp(d.x,d.y+95))else a._btn_gold:setPosition(c)a._btn_darkGold:setPosition(d)end end if
ArmConst.isArm(a.arm_type)and a.arm:isCanUpDarkGold()then a._btn_purpleGold:loadTextures(
"jsonUI/publicSource/button/purpleGold_armenter.png",nil,nil)a._img_darkGold_red:setVisible(a.ArmDarkGoldProxy:ins():isArmCanToDarkGold(
a.arm))elseif ArmConst.isAwake(a.arm_type)and a.arm:isCanUpDarkGold()then a._img_darkGold_red:setVisible(a.ArmDarkGoldProxy:ins():isAwakeCanToDarkGold(
a.arm))elseif ArmConst.isTreasure(a.arm_type)and a.arm:isCanUpDarkGold()then a._btn_purpleGold:loadTextures(
"jsonUI/publicSource/button/purpleGold_treasureenter.png",nil,nil)a._img_darkGold_red:setVisible(a.ArmDarkGoldProxy:ins():isTreasureCanToDarkGold(
a.arm))end if ArmConst.isAwake(a.arm_type)and a.arm:isCanUpPurpleGold()then a._img_purpleGold_red:setVisible(a.ArmPurpleGoldProxy:ins():isAwakeCanToPurpleGold(
a.arm))elseif ArmConst.isTreasure(a.arm_type)and a.arm:isCanUpPurpleGold()then a._img_purpleGold_red:setVisible(a.ArmPurpleGoldProxy:ins():isTreasureCanToPurpleGold(
a.arm))elseif ArmConst.isArm(a.arm_type)and a.arm:isCanUpPurpleGold()then a._img_purpleGold_red:setVisible(a.ArmPurpleGoldProxy:ins():isArmCanToPurpleGold(
a.arm))end if ArmConst.isArm(a.arm_type)and a.arm:isCanUpColorGold()then a._img_colorGold_red:setVisible(a.ArmColorGoldProxy:ins():isArmCanToColorGold(
a.arm)or a.ArmColorGoldProxy:ins():isGiftRedPoint(a.arm))elseif ArmConst.isAwake(a.arm_type)and a.arm:isCanUpColorGold()
then a._btn_colorGold:loadTextures("jsonUI/uiSource/colorgold/colorgold_jewel.png",nil,nil)a._img_colorGold_red:setVisible(
a.ArmColorGoldProxy:ins():isAwakeCanToColorGold(a.arm)or a.ArmColorGoldProxy:ins():isGiftRedPoint(a.arm))elseif ArmConst.isTreasure(
a.arm_type)and a.arm:isCanUpColorGold()then a._btn_colorGold:loadTextures(
"jsonUI/uiSource/colorgold/colorgold_treasure.png",nil,nil)a._img_colorGold_red:setVisible(a.ArmColorGoldProxy:ins():isTreasureCanToColorGold(
a.arm)or a.ArmColorGoldProxy:ins():isGiftRedPoint(a.arm))end if ArmConst.isArm(a.arm_type)and a.arm:isCanUpTrayGold()
then a._btn_trayGold:loadTextures("jsonUI/uiSource/arm_traygold/traygold_arm.png",nil,nil)a._img_trayGold_red:setVisible(
a.ArmTrayGoldProxy:ins():isArmCanToTrayGold(a.arm)or a.ArmTrayGoldProxy:ins():isGiftRedPoint(a.arm))elseif ArmConst.isAwake(
a.arm_type)and a.arm:isCanUpTrayGold()then a._img_trayGold_red:setVisible(a.ArmTrayGoldProxy:ins():isAwakeCanToTrayGold(
a.arm)or a.ArmTrayGoldProxy:ins():isGiftRedPoint(a.arm))elseif ArmConst.isTreasure(a.arm_type)and a.arm:isCanUpTrayGold()
then a._btn_trayGold:loadTextures("jsonUI/uiSource/traygold/traygold_treasure.png",nil,nil)a._img_trayGold_red:setVisible(
a.ArmTrayGoldProxy:ins():isTreasureCanToTrayGold(a.arm)or a.ArmTrayGoldProxy:ins():isGiftRedPoint(a.arm))end if a._enableGildAndIronGold
then if ArmConst.isArm(a.arm_type)and a.arm:isCanUpGildGold()then a._btn_gildGold:loadTextures(
"jsonUI/publicSource/button/public_button_armliujin.png",nil,nil)a._img_gildGold_red:setVisible(a.AwakeGildGoldProxy:ins():isArmCanToGildGold(
a.arm)or a.AwakeGildGoldProxy:ins():isGiftRedPoint(a.arm))elseif ArmConst.isAwake(a.arm_type)and a.arm:isCanUpGildGold()
then a._img_gildGold_red:setVisible(a.AwakeGildGoldProxy:ins():isAwakeCanToGildGold(a.arm)or a.AwakeGildGoldProxy:ins():isGiftRedPoint(
a.arm))elseif ArmConst.isTreasure(a.arm_type)and a.arm:isCanUpGildGold()then a._btn_gildGold:loadTextures(
"jsonUI/publicSource/button/public_button_treasuregild.png",nil,nil)a._img_gildGold_red:setVisible(a.AwakeGildGoldProxy:ins():isTreasureCanToGildGold(
a.arm)or a.AwakeGildGoldProxy:ins():isGiftRedPoint(a.arm))end if ArmConst.isArm(a.arm_type)and a.arm:isCanUpIronGold()
then a._btn_ironGold:loadTextures("jsonUI/publicSource/button/public_button_armliujin.png",nil,nil)a._img_ironGold_red:setVisible(
a.ArmIronGoldProxy:ins():isArmCanToIronGold(a.arm)or a.ArmIronGoldProxy:ins():isGiftRedPoint(a.arm))elseif ArmConst.isAwake(
a.arm_type)and a.arm:isCanUpIronGold()then a._img_ironGold_red:setVisible(a.ArmIronGoldProxy:ins():isAwakeCanToIronGold(
a.arm)or a.ArmIronGoldProxy:ins():isGiftRedPoint(a.arm))elseif ArmConst.isTreasure(a.arm_type)and a.arm:isCanUpIronGold()
then a._btn_ironGold:loadTextures("jsonUI/publicSource/button/public_button_treasuregild.png",nil,nil)a._img_ironGold_red:setVisible(
a.ArmIronGoldProxy:ins():isTreasureCanToIronGold(a.arm)or a.ArmIronGoldProxy:ins():isGiftRedPoint(a.arm))end else a._btn_trayGold:setVisible(
false)a._btn_gildGold:setVisible(false)if a._btn_ironGold then a._btn_ironGold:setVisible(false)end end end function
initPanelData_awake(a)a._panel_data={}a._panel_data[ArmConst.OP_INFO]={}a._panel_data[ArmConst.OP_INFO]["class_name"]=a.AwakeInfoUIAdapter
a._panel_data[ArmConst.OP_PROGRESS]={}a._panel_data[ArmConst.OP_PROGRESS]["class_name"]=a.AwakeAdvanceUIAdapter a._panel_data[
"default_btn"]={}local function b(a)g.mainData.openSwitchData:isAlreadyOpen(a,true)end local c={}local d,e=a:checkOpenAdvance()
local f=a:checkCanAdvance()if not f then c[ArmConst.OP_STRENGTH]=true elseif not d then a._panel_data["default_btn"][a._btn_strength]
=function()b(e)end end local h=a._panel_data["default_btn"]or{}if a.tabButtons then a.tabButtons:setDefaultBan(h)end a.tabButtons:resetBtnVisible()
if(a._is_only_show_armInfo)then c[ArmConst.OP_PROGRESS]=true c[ArmConst.OP_STRENGTH]=true end if a.tabButtons and next(c)
then a.tabButtons:setBtnVisible(c)end a._open_data={}a._open_data[ArmConst.OP_INFO]=true a._open_data[ArmConst.OP_PROGRESS]
=d and f end function initPanelData(a)a._panel_data={}a._panel_data[ArmConst.OP_INFO]={}a._panel_data[ArmConst.OP_INFO][
"class_name"]=a.ArmInfoUIAdapter a._panel_data[ArmConst.OP_STRENGTH]={}a._panel_data[ArmConst.OP_PROGRESS]={}a._panel_data[
ArmConst.OP_WASH]={}a._panel_data[ArmConst.OP_RUNE]={}a._panel_data["default_btn"]={}local b={}local function c(a)g.mainData.openSwitchData:isAlreadyOpen(
a,true)end local d=lang("cannot_strength")local e=lang("cannot_advance")local f=a:checkCanStrength()local h=a:checkCanAdvance()
local i,j=a:checkOpenRune()local k=a:checkCanRune()if not k then b[ArmConst.OP_RUNE]=true elseif not i then a._panel_data[
"default_btn"][a._btn_rune]=function()if j then c(j)end end end local l,m=a:checkOpenStrength()local n,o=a:checkOpenAdvance()
local p=lang("cannot_wash")local q,r=a:checkOpenWash()local s=a:checkCanWash()if not s then b[ArmConst.OP_WASH]=true
elseif not q then a._panel_data["default_btn"][a._btn_wash]=function()c(r)end end if not f then b[ArmConst.OP_STRENGTH]=
true elseif not l then a._panel_data["default_btn"][a._btn_strength]=function()c(m)end end if not h then b[ArmConst.OP_PROGRESS]
=true elseif not n then a._panel_data["default_btn"][a._btn_advance]=function()c(o)end end if(ArmConst.isTreasure(a.arm_type))
then a._panel_data[ArmConst.OP_STRENGTH]["class_name"]=a.BaoWuStrengthUIAdapter a._panel_data[ArmConst.OP_PROGRESS][
"class_name"]=a.BaoWuAdvanceUIAdapter elseif(ArmConst.isArm(a.arm_type))then a._panel_data[ArmConst.OP_STRENGTH][
"class_name"]=a.ArmStrengthUIAdapter a._panel_data[ArmConst.OP_PROGRESS]["class_name"]=a.ArmAdvanceUIAdapter a._panel_data[
ArmConst.OP_WASH]["class_name"]=a.ArmWashUIAdapter a._panel_data[ArmConst.OP_RUNE]["class_name"]=a.ArmRuneUIAdapter else
a._panel_data[ArmConst.OP_STRENGTH]["class_name"]=a.ArmStrengthUIAdapter a._panel_data[ArmConst.OP_PROGRESS][
"class_name"]=a.ArmAdvanceUIAdapter end local t=a._panel_data["default_btn"]or{}if a.tabButtons then a.tabButtons:setDefaultBan(
t)end if(a._is_only_show_armInfo)then b[ArmConst.OP_PROGRESS]=true b[ArmConst.OP_STRENGTH]=true b[ArmConst.OP_WASH]=true
b[ArmConst.OP_RUNE]=true end a.tabButtons:resetBtnVisible()if a.tabButtons and next(b)then a.tabButtons:setBtnVisible(b)
end a._open_data={}a._open_data[ArmConst.OP_INFO]=true a._open_data[ArmConst.OP_STRENGTH]=l and f a._open_data[ArmConst.OP_PROGRESS]
=n and h a._open_data[ArmConst.OP_WASH]=q and s a._open_data[ArmConst.OP_RUNE]=i and k end _B(_M,"checkOpenWash",4771,
"checkCanWash",5560,"checkCanRune",4288)function checkOpenStrength(a)local b=nil local c=nil if ArmConst.isTreasure(a.arm_type)
then c=g.openSwitchConst.NODE_24 else c=g.openSwitchConst.NODE_3 end b=g.mainData.openSwitchData:isAlreadyOpen(c)return
b,c end function checkOpenRune(a)local b=nil local c=nil if ArmConst.isArm(a.arm_type)then c=g.openSwitchConst.NODE_144
end if c then b=g.mainData.openSwitchData:isAlreadyOpen(c)end return b,c end function checkOpenAdvance(a)local b=nil
local c=nil if(ArmConst.isAwake(a.arm_type))then c=g.openSwitchConst.NODE_55 elseif(ArmConst.isTreasure(a.arm_type))then
c=g.openSwitchConst.NODE_23 elseif(ArmConst.isArm(a.arm_type))then c=g.openSwitchConst.NODE_22 end b=g.mainData.openSwitchData:isAlreadyOpen(
c)return b,c end function checkCanStrength(a)local b=true if ArmConst.isTreasure(a.arm_type)then if a.arm.dbItem.if_exp
==1 or a.arm.dbItem.en_id==nil then b=false end else if a.arm.dbItem.en_id==nil then b=false end end return b end
function checkCanAdvance(a)if(a.arm.dbItem.if_progress or 0)==1 then return true end return false end function
showSubPanel(a,b)if not a._sub_panel_data then a._sub_panel_data={}end local c=a._panel_data[a._type]["class_name"]local
d=a._sub_panel_data[c]if d then d.panel:setVisible(false)end a._type=b local e=a._panel_data[b]["class_name"]local f=a._sub_panel_data[
e]if not f then f=e:new()a._layer:addChild(f.panel)a._sub_panel_data[e]=f f.armExtMainPanel=a f._is_other_view=a._is_other_view
end f.panel:setVisible(true)f:setArm(a.arm)a:resetLastMasterLevel()a:resetLastGiftNeedLevel()a:updateShowChange()end _B(
_M,"removeSubPanel",4077)function addArmBg(a)if not a.armBg or tolua.isnull(a.armBg)then a.armBg=a.BaseItemBigIcon:new()
a.armBg:setItemInfo(a.arm)a._layer_icon:addChild(a.armBg,1)a.armBg:playFloat()if(ArmConst.isArm(a.arm_type))then a.armBg:setScale(
0.9)else a.armBg:setScale(1)end else a.armBg:dispose()a.armBg:removeFromParentAndCleanup(true)a.armBg=nil a:addArmBg()
end end function updateBaseInfo(a)a._label_name:setText(a.arm["dbItem"]["name"])a._label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
a.arm.dbItem.quality)))a._lb_quality:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality)))a._lb_classNum:setText(
a.arm.dbItem["item_class"])a._lb_quality:setText(string.format(lang("arm_19"),g.qualityColourConst.getQualityNameById(a.arm.dbItem.quality)))
if(a._is_hide_owner)then a._lb_owner:setText(" ")return end local b=a.arm:getHeroInfo()if b then local c=b:getName()
local d=string.format(lang("arm_equiped_hero"),c)a._lb_owner:setText(d)if a._lst_hero_name and a._lst_hero_name~=c then
local e=lang("equip")if ArmConst.isTreasure(a.arm_type)then e=lang("treasure")elseif ArmConst.isAwake(a.arm_type)then e=
lang("item_jewel")end local f=string.format(lang("arm_have_change_hero_tips"),c,e)g.alertSuspend:showAlert(f)end a._lst_hero_name
=c else a._lb_owner:setText(" ")end if(ArmConst.isArm(a.arm.type))then a._star:setStarNum(a.arm["star_rank"])else a._star:setStarNum(
a.arm["star_level"])end end function updateShowChange(a)local b=false local c=false local d=false local e=false if
ArmConst.OP_INFO==a._type then local f=a.arm:getHeroInfo()if a._is_show_change and f then b=true c=a.FormationUtil:isHaveBetterArm(
a.arm_type,a.arm,f)end d=true elseif ArmConst.OP_WASH==a._type then e=true end a._panel_class:setVisible(d)a._btn_change:setVisible(
b)a._btn_disboard:setVisible(b)a._img_change_red:setVisible(c)a._panel_wash:setVisible(e)a._btn_runeReborn:setVisible(
ArmConst.OP_RUNE==a._type)a._btn_purpleGold:setVisible(a.arm:isCanUpPurpleGold()and not e and ArmConst.OP_RUNE~=a._type)
a._btn_colorGold:setVisible(a.arm:isCanUpColorGold()and not e and ArmConst.OP_RUNE~=a._type)a._btn_trayGold:setVisible(a.arm:isCanUpTrayGold()
and not e and ArmConst.OP_RUNE~=a._type)a._btn_gildGold:setVisible(a._enableGildAndIronGold and a.arm:isCanUpGildGold()
and not e and ArmConst.OP_RUNE~=a._type)if a._btn_ironGold then a._btn_ironGold:setVisible(a._enableGildAndIronGold and
a.arm:isCanUpIronGold()and not e and ArmConst.OP_RUNE~=a._type)end end function addEventPanelTouch(a)local b=nil local c
=nil local function d(d,e)if e==TOUCH_EVENT_BEGAN then b=TOUCH_EVENT_BEGAN elseif e==TOUCH_EVENT_ENDED then if b==
TOUCH_EVENT_MOVED then a:onTouchMoveEnd()end b=nil c=nil elseif e==TOUCH_EVENT_MOVED then b=TOUCH_EVENT_MOVED local f=
tolua.cast(d:getTouchMovePos(),"CCPoint")local g=0 if(c)then g=f.x-c a:updateBigArmIconPos(g)end c=f.x else if b==
TOUCH_EVENT_MOVED then a:onTouchMoveEnd()end b=nil c=nil end end a._panel_touch:addTouchEventListener(d)end function
updateBigArmIconPos(a,b)local c=a.armBg:getPosition()a.armBg:setPositionX(c+b)local d=a.armBg:getPosition()if d-a._arm_icon_x
>150 then a.armBg:setPositionX(150+a._arm_icon_x)elseif d-a._arm_icon_x<-150 then a.armBg:setPositionX(-150+a._arm_icon_x)
end end function onTouchMoveEnd(a)local b=a.armBg:getPosition()a.armBg:setPositionX(a._arm_icon_x)if b-a._arm_icon_x<-
130 then local c=a._list_index+1 a:updateSelectIndex(c)elseif b-a._arm_icon_x>130 then local d=a._list_index-1 a:updateSelectIndex(
d)end end _B(_M,"updateSelectIndex",5900,"receiveArmFormationNoter",1894)function updateTabRedState(a)a._img_second_red:setVisible(
false)a._img_third_red:setVisible(false)if ArmConst.isArm(a.arm_type)then a._runeRed:setVisible(a.proxy:isCanRuneUp(a.arm))
end if a._is_show_page then local b=a.FormationUtil:isArmCanProgress(a.arm)if ArmConst.isAwake(a.arm_type)then a._img_second_red:setVisible(
b)else a._img_third_red:setVisible(b)end end end function bagUpdate(a)a:updateTabRedState()end function
checkIsOpenMaster(a)local b,c=a:getMasterLevel()local d=function()g.moduleManager.open(g.panelNameConst.armMasterOk,{[
"level"]=b-1,["id"]=c})end if a._last_master_level and b and b>a._last_master_level then return true,d end end function
resetLastMasterLevel(a)a._last_master_level=a:getMasterLevel()end function getMasterLevel(a)local b=a.arm:getArmInfo()
local c=false if b and g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_44)then c=true end if c then if
ArmConst.isTreasure(a.arm_type)then if b:isTreasureFull()then if ArmConst.OP_STRENGTH==a._type then return b:getMasterLevelTreasureReinforce(),
ArmConst.ARM_MASTER_TR else return b:getMasterLevelTreasureProgress(),ArmConst.ARM_MASTER_TP end end else if b:isArmFull()
then if ArmConst.OP_STRENGTH==a._type then return b:getMasterLevelArmReinforce(),ArmConst.ARM_MASTER_AR else return b:getMasterLevelArmProgress(),
ArmConst.ARM_MASTER_AP end end end end end _B(_M,"resetLastGiftNeedLevel",2431)function checkIsOpenNewGift(a)if ArmConst.isAwake(
a.arm_type)then return end local b=nil local c=nil if ArmConst.OP_STRENGTH==a._type then b=a.arm["reinforce_level"]c=a.arm:getCurStrengthGiftByLevel(
b)elseif ArmConst.OP_PROGRESS==a._type then b=a.arm["progress_level"]c=a.arm:getCurAdvancedGiftByLevel(b)end if a._last_gift_need_level
and b>=a._last_gift_need_level then return true,a._type,c end end function getCurGiftNeedLevel(a)local b=nil local c=nil
if ArmConst.isAwake(a.arm_type)then return end if ArmConst.OP_STRENGTH==a._type then b,c=a.arm:getNextStrengthGift()
elseif ArmConst.OP_PROGRESS==a._type then b,c=a.arm:getNextAdvancedGift()end return b,c end _B(_M,"playStrengthEffect",
6318,"playStrengthSucessEffect",3772)function playArmWashSucessEffect(a,b,c,d,e)if a._effect_util then a._effect_util:playSucessEffect(
"xilianchenggong",b,c,d,e)a.FormationTipUtil:showFcTip()end end _B(_M,"playAdvanceEffect",7270,"playAdvanceSucessEffect",
5140,"playArmAdvanceClickEffect",3100)function playShowGiftAndMaster(a,b,c,d,e)local f,h,i=a:checkIsOpenNewGift()local j,
k=a:checkIsOpenMaster()local l=function()if f then a:resetLastGiftNeedLevel()end if j then local b=function()local b=0
if c and d and c==d then a:resetLastMasterLevel()if k then k()b=0.5 end end local f=CCDelayTime:create(b)local g=
CCCallFunc:create(function()if e then e()end end)if a.panel and not tolua.isnull(a.panel)then local h=CCSequence:createWithTwoActions(
f,g)a.panel:runAction(h)end end b()else if e then e()end a.FormationTipUtil:showFcTip()end end if f then local m=
function()if c and d and c==d then local e={}e["arm"]=a.arm e["type"]=h e["call_back"]=l e["gift_id"]=i e["up_level"]=b
g.moduleManager.open(g.panelNameConst.armUnlockGiftOkPanel,e)end end m()else l()end end _B(_M,"playArmFloatEffect",7117,
"playArmShakeEffect",7768,"createArmature",7279,"setIsPlayEffect",3397,"leftHandler",2564,"rightHandler",2563)function
changeArmHanlder(a)local b=a.arm:getHeroInfo()if b then local c=a._bagArms local d=a._heroArms if not c then c,d=a.FormationUtil:getToFitArms(
a.arm.type)end local e=b["formationPos"]local f={e,c,d,a.arm,["type"]=a.arm.type}if(#c>0 or#d>1)then g.moduleManager.open(
g.panelNameConst.armSelect,f)a:closeHandler()else g.alertSuspend:showAlert(lang("arm_18"))end end end function
disChangeArmHandler(a)local b=a.arm:getHeroInfo()if b then local c=a.FormationProxy:ins()c:sendRemoveArmingRequest(a.arm)
end end function closeHandler(a)if a._is_play_effect then return end if a.proxy:getIsArmUpdate()or a.proxy:setIsTreasureUpdate()
then sendNotification(g.noteConst.ARM_DEVELOP_BAG_UPDATE)end a.proxy:setIsArmUpdate(false)a.proxy:setIsTreasureUpdate(
false)sendNotification(g.noteConst.ARM_EXT_MAIN_PANEL_CLOSE)a:removeRes()a:nextGuide()if a.guide_flag==true then g.moduleManager.backScene()
end a:close()end function createTabSound(a)local b={}b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK b[
"Button_change"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_discharge"]=g.soundConst.SOUND_UI_NORMAL_CLICK b[
"Image_left"]=g.soundConst.SOUND_CHANGE_PAGE_BTN b["Image_right"]=g.soundConst.SOUND_CHANGE_PAGE_BTN b["Button_attr"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_attrChange"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_lock"]=g.soundConst.SOUND_UI_NORMAL_CLICK b[
"Button_toRed"]=2 b["Button_star"]=2 b["Button_gold"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_darkGold"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_purpleGold"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_colorGold"]=g.soundConst.SOUND_UI_NORMAL_CLICK b[
"Button_trayGold"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_rune_reset"]=g.soundConst.SOUND_UI_NORMAL_CLICK b[
"Button_gildGold"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function createEventTable(a)local b={}b["Button_back"]
=function()a:closeHandler()end b["Image_left"]=function()a:leftHandler()end b["Image_right"]=function()a:rightHandler()
end b["Button_change"]=function()a:changeArmHanlder()end b["Button_discharge"]=function()a:disChangeArmHandler()end b[
"Panel_cover_tab"]=function()end b["Button_attr"]=function()g.moduleManager.open(g.panelNameConst.armWashNotePanel,{data
=a:getWashNoteData()})end b["Button_attrChange"]=function()a:armTranslate()end b["Button_lock"]=function()a:armLock()end
b["Button_toRed"]=function()a:onButtonToRed()end b["Button_star"]=function()a:onButtonStar()end b["Button_evolve"]=
function()a:onButtonEvolve()end b["Button_gold"]=function()a:onButtonGold()end b["Button_darkGold"]=function()a:onButtonDarkGold()
end b["Button_purpleGold"]=function()a:onButtonPurpleGold()end b["Button_colorGold"]=function()a:onButtonColorGold()end
b["Button_trayGold"]=function()a:onButtonTrayGold()end b["Button_rune_reset"]=function()a:onButtonRuneReset()end b[
"Button_gildGold"]=function()a:onButtonGildGold()end b["Button_ironGold"]=function()a:onButtonIronGold()end return b end
function onButtonGold(a)local b=function()a:updateArm()end if ArmConst.isArm(a.arm_type)then g.moduleManager.open(g.panelNameConst.armGoldPanel,{
a.arm,b})elseif ArmConst.isTreasure(a.arm_type)then g.moduleManager.open(g.panelNameConst.treasureGoldPanel,{a.arm,b})
elseif ArmConst.isAwake(a.arm_type)then g.moduleManager.open(g.panelNameConst.awakeGoldPanel,{a.arm,b})end end function
onButtonDarkGold(a)local b=function()a:updateArm()end if ArmConst.isArm(a.arm_type)then g.moduleManager.open(g.panelNameConst.armDarkGoldPanel,{
a.arm,b})elseif ArmConst.isTreasure(a.arm_type)then g.moduleManager.open(g.panelNameConst.treasureDarkGoldPanel,{a.arm,b})
elseif ArmConst.isAwake(a.arm_type)then g.moduleManager.open(g.panelNameConst.awakeDarkGoldPanel,{a.arm,b})end end
function onButtonPurpleGold(a)local b=function()a:updateArm()end if ArmConst.isAwake(a.arm_type)then if a.ArmPurpleGoldProxy:ins():isAwakeCanEnterPurpleGold(
a.arm,true)then if a.arm.route>0 then g.moduleManager.open(g.panelNameConst.awakePurpleGoldPanel,{a.arm,b})else g.moduleManager.open(
g.panelNameConst.awakePurpleGoldRoutePanel,{a.arm,b})end end elseif ArmConst.isArm(a.arm_type)then if a.ArmPurpleGoldProxy:ins():isArmCanEnterPurpleGold(
a.arm,true)then g.moduleManager.open(g.panelNameConst.armPurpleGoldPanel,{a.arm,b})end elseif ArmConst.isTreasure(a.arm_type)
then if a.ArmPurpleGoldProxy:ins():isTreasureCanEnterPurpleGold(a.arm,true)then if a.arm.route>0 then g.moduleManager.open(
g.panelNameConst.treasurePurpleGoldPanel,{a.arm,b})else g.moduleManager.open(g.panelNameConst.treasurePurpleGoldRoutePanel,{
a.arm,b})end end end end function onButtonColorGold(a)local b=function()a:updateArm()end if ArmConst.isArm(a.arm_type)
then if a.ArmColorGoldProxy:ins():isArmCanEnterColorGold(a.arm,true)then g.moduleManager.open(g.panelNameConst.armColorGoldPanel,{
a.arm,b})end elseif ArmConst.isAwake(a.arm_type)then if a.ArmColorGoldProxy:ins():isAwakeCanEnterColorGold(a.arm,true)
then g.moduleManager.open(g.panelNameConst.awakeColorGoldPanel,{a.arm,b})end elseif ArmConst.isTreasure(a.arm_type)then
if a.ArmColorGoldProxy:ins():isTreasureCanEnterColorGold(a.arm,true)then g.moduleManager.open(g.panelNameConst.treasureColorGoldPanel,{
a.arm,b})end end end function onButtonGildGold(a)local b=function()a:updateArm()end if ArmConst.isArm(a.arm_type)then if
a.AwakeGildGoldProxy:ins():isArmCanEnterGildGold(a.arm,true)then g.moduleManager.open(g.panelNameConst.armGildGoldPanel,{
a.arm,b})end elseif ArmConst.isAwake(a.arm_type)then if a.AwakeGildGoldProxy:ins():isAwakeCanEnterGildGold(a.arm,true)
then g.moduleManager.open(g.panelNameConst.awakeGildGoldPanel,{a.arm,b})end elseif ArmConst.isTreasure(a.arm_type)then
if a.AwakeGildGoldProxy:ins():isTreasureCanEnterGildGold(a.arm,true)then g.moduleManager.open(g.panelNameConst.treasureGildGoldPanel,{
a.arm,b})end end end function onButtonTrayGold(a)local b=function()a:updateArm()end if ArmConst.isArm(a.arm_type)then if
a.ArmTrayGoldProxy:ins():isArmCanEnterTrayGold(a.arm,true)then g.moduleManager.open(g.panelNameConst.armTrayGoldPanel,{a.arm,
b})end elseif ArmConst.isAwake(a.arm_type)then if a.ArmTrayGoldProxy:ins():isAwakeCanEnterTrayGold(a.arm,true)then g.moduleManager.open(
g.panelNameConst.awakeTrayGoldPanel,{a.arm,b})end elseif ArmConst.isTreasure(a.arm_type)then if a.ArmTrayGoldProxy:ins():isTreasureCanEnterTrayGold(
a.arm,true)then g.moduleManager.open(g.panelNameConst.treasureTrayGoldPanel,{a.arm,b})end end end function
onButtonIronGold(a)if not g.panelNameConst.armIronGoldPanel then return end local b=function()a:updateArm()end if
ArmConst.isArm(a.arm_type)then if a.ArmIronGoldProxy:ins():isArmCanEnterIronGold(a.arm,true)then g.moduleManager.open(g.panelNameConst.armIronGoldPanel,{
a.arm,b})end elseif ArmConst.isAwake(a.arm_type)and g.panelNameConst.awakeIronGoldPanel then if a.ArmIronGoldProxy:ins():isAwakeCanEnterIronGold(
a.arm,true)then g.moduleManager.open(g.panelNameConst.awakeIronGoldPanel,{a.arm,b})end elseif ArmConst.isTreasure(a.arm_type)
and g.panelNameConst.treasureIronGoldPanel then if a.ArmIronGoldProxy:ins():isTreasureCanEnterIronGold(a.arm,true)then g.moduleManager.open(
g.panelNameConst.treasureIronGoldPanel,{a.arm,b})end end end function onButtonRuneReset(a)if ArmConst.isArm(a.arm_type)
then a.proxy:checkRuneReset(a.arm)end end function onButtonStar(a)local b=function()a:updateArm()end if ArmConst.isArm(a.arm_type)
then g.moduleManager.open(g.panelNameConst.armRedUpgradeStarPanel,{a.arm,b})elseif ArmConst.isTreasure(a.arm_type)then g.moduleManager.open(
g.panelNameConst.treasureRedUpgradeStarPanel,{a.arm,b})elseif ArmConst.isAwake(a.arm_type)then g.moduleManager.open(g.panelNameConst.awakeRedUpgradeStarPanel,{
a.arm,b})end end function onButtonToRed(a)local b=g.databaseManager.currentConfigReader:getConfig()local c=b[
"redArm_lv_limit"]local d=b["redTreasure_lv_limit"]local e=b["redJewel_lv_limit"]local f=b["redJewel_progress_lv_init"]
if(a.arm["dbItem"]["if_red"]==1)then if(ArmConst.isAwake(a.arm_type))then if(g.mainData.userdata.level<e)then g.alertSuspend:showAlert(
string.format(lang("translate_4322"),e))return end if(a.arm.progress_level<f)then g.alertSuspend:showAlert(string.format(
lang("armRed_17"),f))return end g.moduleManager.open(g.panelNameConst.awakeToRedPanel,{a.arm})elseif(ArmConst.isTreasure(
a.arm_type))then if(g.mainData.userdata.level<d)then g.alertSuspend:showAlert(string.format(lang("translate_4321"),d))
return end g.moduleManager.open(g.panelNameConst.treasureToRedPanel,{a.arm})elseif(ArmConst.isArm(a.arm_type))then if(g.mainData.userdata.level
<c)then g.alertSuspend:showAlert(string.format(lang("armRed_8"),c))return end g.moduleManager.open(g.panelNameConst.armToRedPanel,{
a.arm})end end a:close()end function onButtonEvolve(a)local b=a.ArmEvolveProxy:ins()local c=function()a:updateArm()end
if ArmConst.isArm(a.arm_type)then if a.arm.to_evolve_tid then g.alertSuspend:showAlert(lang("translate_1601"))return end
if b:checkArmFitEvolveCondition(a.arm,true)then g.moduleManager.open(g.panelNameConst.armEvolvePanel,{a.arm,c})end end
end function armTranslate(a)if a.arm.refreshWashId then g.alertSuspend:showAlert(lang("zyl_1"))return end g.moduleManager.open(
g.panelNameConst.armTranslateAttrPanel,{data=a.arm})end function armLock(a)if a.arm.refineryLock==false then local b=
function()a.arm.refineryLock=true a:_setLockButtonStatus()g.alertSuspend:showAlert(lang("zyl_3"))end a.proxy:armLock(a.arm.id,
b)else local c=function()a.arm.refineryLock=false a:_setLockButtonStatus()g.alertSuspend:showAlert(lang("zyl_4"))end a.proxy:armUnLock(
a.arm.id,c)end end function _setLockButtonStatus(a)if a.arm.refineryLock==false then a._bt_lock:loadTextures(
"jsonUI/uiSource/armAndTreasure/armAndTreasure_lock2.png",nil,nil)else a._bt_lock:loadTextures(
"jsonUI/uiSource/armAndTreasure/armAndTreasure_lock1.png",nil,nil)end end function getWashNoteData(a)return g.databaseManager.armWashConfigReader:getNoteByType(
a.arm.type)end _B(_M,"backPanel",1272)function setWashButtons(a,b)a._bt_attr:setTouchEnabled(b)a._bt_attrChange:setTouchEnabled(
b)a._bt_lock:setTouchEnabled(b)end function getName(a)return g.panelNameConst.armExtMain end function showFinished(a)a:regGuide()
super.showFinished(a)end function getGuideName(a)return"ArmExtMainPanel"end _B(_M,"unregGuide",635,"nextGuide",833,
"regGuide",634)function guideProcess(a,b)a._guideDto=b local function c()a:nextGuide()end if b.subFlag==2 then if a.panelAdapter:checkCanStrength_guide()
then local d=a.panelAdapter:getGuideBtn()a.panelAdapter:regNextStep(c)a:_guideLogic(d)else g.guideManager:jump(a._guideDto)
end elseif b.subFlag==3 then local e=a.panel:getUIByName("Button_label1")a:_guideLogic(e)elseif b.subFlag==1 then a.guide_flag
=true local f=a._backBtn a:_guideLogic(f,true)end end _B(_M,"_guideLogic",7722,"guideClear",108)end)_R(
"game/modules/arm/ArmProxy",function(...)module(...,_SC"BaseProxy",_PS)FormationTipUtil=_RM
"heroFormation.FormationTipUtil"ItemFactory=_RS"item.ItemFactory"BagConsts=_RM"bag.BagConst.BagConsts"_B(_M,"ins",951)
function setIsArmUpdate(a,b)a._is_arm_update=b end function getIsArmUpdate(a)return a._is_arm_update end function
setIsTreasureUpdate(a,b)a._is_treasure_update=b end function getIsTtreasureUpdate(a)return a._is_treasure_update end
function checkReinforceRequest(a,b,c,d)d=d or false if b.dbItem.en_id==nil then if d then g.alertSuspend:showAlert(lang(
"cannot_strength"))end return end if(b:isReinforceLimit())then if not d then g.alertSuspend:showAlert(lang(
"arm_strength_limit_level_tip"))end return false end local e=g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,
c,not d)if not e then return false end return true end function getReinforceCost(a,b)local c=g.databaseManager.equipLvUpReader:getCopper(
b["dbItem"]["en_id"],b["reinforce_level"])return c end function checkCanReinforce(a,b)local c=a:getReinforceCost(b)
return a:checkReinforceRequest(b,c,true)end function sendReinforceRequest(a,b)local c=a:getReinforceCost(b)if(a:checkReinforceRequest(
b,c)==false)then return end local d=0 if(b.heroInfo)then d=b.heroInfo.hid end g.network:sendMsg(g.netConst.CS_FORGE_REINFORCE,
function(d,e)a:onReinforceResponse(d,e,b,c)end,{b.id,true})end function sendRuneUpRequest(a,b,c,d)if not a:isCanRuneUp(b,
c)then return end g.network:sendMsg("forge.upgradeRune",function(a)b.runeId=b.runeId+1 b:_calculateAttr()b:_setCalculateFlag()
FormationTipUtil:showFcTip()sendNotification(g.noteConst.NOTE_RUNE_ARM_CHANGE,b)d()end,{b.id})end function isCanRuneUp(a,
b,c)local d=g.mainData.userdata.currentConfig.rune_arm_limit local e={}for f,h in ipairs(d)do e[h[1]]=h[2]end if not(e[b.dbItem.quality]
and b.runeId<e[b.dbItem.quality])then if c then g.alertSuspend:showAlert(lang("translate_2489"))end return false else
local i=g.databaseManager.runeArmReader:getRowById(b.runeId+1)for j=1,#i.rune_cost_item do if i.rune_cost_num[j]>g.mainData.bagData:getNumByTempId(
i.rune_cost_item[j])then if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=i.rune_cost_item[
j]})end return false end end end return true end function checkRuneReset(a,b)if b.runeId<=0 then g.alertSuspend:showAlert(
lang("translate_2490"))return end local c=b.runeId local d={}local e=g.databaseManager.runeArmReader:getAllIds()for f,h
in ipairs(e)do local i=g.databaseManager.runeArmReader:getRowById(h)if h<=c then local j=i.rune_cost_item for k=1,#j do
d[j[k]]=(d[j[k]]or 0)+i.rune_cost_num[k]end end end local l={}for m,n in pairs(d)do table.insert(l,{g.priceTypeConst.ITEM,
m,n})end local o={type=4,quality=nil}local p=function()g.network:sendMsg("refinery.rebornRune",function(a)b.runeId=0 b:_calculateAttr()
b:_setCalculateFlag()if b:getArmInfo()then b:getArmInfo():_calculateAttr()end FormationTipUtil:showFcTip()g.moduleManager.open(
g.panelNameConst.gainItemListInfoPanel,l)sendNotification(g.noteConst.NOTE_RUNE_ARM_RESET)sendNotification(g.noteConst.NOTE_RUNE_ARM_CHANGE,
b)end,{b.id})end g.moduleManager.open(g.panelNameConst.getRewardTip,{l,p,o})end function onReinforceResponse(a,b,c,d,e)g.mainData.userdata:delCopper(
e)local f=b["upLevel"]local h=b["level"]d:setReinforceLevel(h)d:addReinforceCost(e)local i={}i["arm"]=d i["up_level"]=f
sendNotification(g.noteConst.ARM_REINFORCE_OK,i)end function sendMultiTimesReinforceRequest(a,b)if(b==nil)then return
end local c=g.databaseManager.equipLvUpReader:getCopper(b["dbItem"]["en_id"],b["reinforce_level"])if(a:checkReinforceRequest(
b,c)==false)then return end g.network:sendMsg(g.netConst.CS_FORGE_REINFORCE,function(c,d)a:onMultiTimesReinforceResponse(
c,d,b)end,{b.id,false})end function onMultiTimesReinforceResponse(a,b,c,d)if(d==nil)then return end g.guideManager:register(
a)local e=b["level"]local f=b["upLevel"]local h=d["reinforce_level"]local i=f local j=0 while(i>0)do local k=g.databaseManager.equipLvUpReader:getCopper(
d["dbItem"]["en_id"],h)j=j+k i=i-1 h=h+1 end g.mainData.userdata:delCopper(j)d:setReinforceLevel(e)d:addReinforceCost(j)
local l={}l["arm"]=d l["up_level"]=f sendNotification(g.noteConst.ARM_REINFORCE_OK,l)end function checkArmUpgradeRequest(
a,b,c)if not b then return end if(b.dbItem.if_progress or 0)<1 then return false end local d=b["progress_level"]local e=
b:getProgressMax()if(d>=e)then return false end if c then local f=false for h,i in pairs(c)do f=true local j=g.mainData.bagData:getNumByTempId(
h)if j<i then return false end end if not f then return false end else return false end return true end function
sendArmUpgradeRequest(a,b,c)if(b==nil)then return end if(not a:checkArmUpgradeRequest(b,c))then return end g.network:sendMsg(
g.netConst.CS_FORGE_UPGRADE,function(c,d)a:onArmUpgradeResponse(c,d,b)end,{b.id,c})end function
checkArmUpgradeLevelRequest(a,b,c)if not b then return end if(b.dbItem.if_progress or 0)<1 then g.alertSuspend:showAlert(
lang("cannot_advance"))return false end local d=b["progress_level"]local e=b:getProgressMax()if(d>=e)then g.alertSuspend:showAlert(
lang("arm_advance_limit_level_tip"))return false end if c>1 then local f=g.mainData.userdata.vip local h=g.databaseManager.vipReader:getArmAdvacneMutiTimesLv()
if h>f then local i=string.format(lang("advance_open_level_limit_tip"),h,c)g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{
tip1=lang("arm_20"),tip2=i})return false end else local j=g.databaseManager.currentConfigReader:getArmAdvanceOnce()local
k=g.mainData.userdata.level if j>k then local l=string.format(lang("advance_open_level_limit_tip"),j,c)g.alertSuspend:showAlert(
l)return false end end local m=g.databaseManager.normalInfoReader:getIdsByType(g.itemConsts.NORMAL_ARM_EXP)local n=false
local o=nil local p=nil for q,r in pairs(m)do local s=g.mainData.bagData:getNumByTempId(r)if s and s>0 then n=true break
end local t=g.databaseManager.normalInfoReader:getProgressExpById(r)if not p then p=t o=r elseif p>t then p=t o=r end
end if not n then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=o})end return n end function
sendArmUpgradeLevelRequest(a,b,c)if(b==nil)then return end if(not a:checkArmUpgradeLevelRequest(b,c))then return end g.network:sendMsg(
g.netConst.CS_FORGE_UPGRADE_LEVEL,function(c,d)a:onArmUpgradeResponse(c,d,b)end,{b.id,c})return true end function
onArmUpgradeResponse(a,b,c,d)local e=b["level"]local f=b["exp"]d:setProgressLevel(e,f)local h={}h["arm"]=d h["level"]=e
h["consume"]=b["consume"]sendNotification(g.noteConst.ARM_ADVANCE_OK,h)end _B(_M,"sortTreasures",6848)function
getTreasureStrengthMatrialsItems(a,b,c)local d=nil if b then d=b["id"]end local e={}local f={}local h=g.mainData.bagData:getBagByItemType(
g.itemConsts.ITEM_TYPE_TREASURE)local i=g.itemQualityConst.ITEN_QUALITY_GREEN for j,k in pairs(h)do local l=true local m
=false local n=k["id"]if d and d==n then l=false end local o=k.dbItem.if_exp if o and o>0 then m=true end if l then
local p=k:isReinforced()local q=k:isProgressed()if q then l=false end if l and c then if p then l=false end local r=k.dbItem.quality
local s=k.dbItem.if_exp if not m then if r and r>i then l=false end end end end if l then if m then local t=k["num"]for
u=1,t do table.insert(f,k)end else table.insert(e,k)end end end local v={}local w=5 local x=0 table.sort(f,a.sortTreasures)
for y,z in pairs(f)do if c and x>=w then break end table.insert(v,z)x=x+1 end if c and x>=w then return v else table.sort(
e,a.sortTreasures)for A,B in pairs(e)do if c and x>=w then break end table.insert(v,B)x=x+1 end return v end end
function checkTreasureReinforceRequest(a,b)if b.dbItem.if_exp==1 or b.dbItem.en_id==nil then g.alertSuspend:showAlert(
lang("cannot_strength"))return end if(b:isReinforceLimit())then g.alertSuspend:showAlert(lang(
"arm_strength_limit_level_tip"))return false end local c=0 local d=0 for e,f in pairs(a.baoWuMatrialMap)do for h=1,f do
c=c+1 d=d+e["dbItem"]["enhance_provide_cost_copper"]end end if(c==0)then g.alertSuspend:showAlert(lang(
"arm_empty_items_tip"))return false end local i=g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,d,true)if not
i then return false end return true end function sendTreasureReinforceRequest(a,b)if(b==nil)then return end if(a:checkTreasureReinforceRequest(
b)==false)then return end local c={}local d=0 for e,f in pairs(a.baoWuMatrialMap)do for h=1,f do table.insert(c,e["id"])
local i=e["dbItem"]["enhance_provide_cost_copper"]d=d+i or 0 end end g.network:sendMsg(g.netConst.CS_FORGE_REINFORCE_TREASURE,
function(c,e)a:onTreasureReinforceResponse(c,e,b,d)end,{b.id,c})return true end function onTreasureReinforceResponse(a,b,
c,d,e)local f,h=b["level"],b["exp"]d:setReinforceLevel(f,h)local i=e or 0 g.mainData.userdata:delCopper(i)d:addReinforceCost(
i)local j=b["upLevel"]a.baoWuMatrialMap={}a.baoWuMatrialIndex={}local k={}k["arm"]=d k["up_level"]=j sendNotification(g.noteConst.ARM_REINFORCE_OK,
k)end function resetBaowoAdvanceCostItems(a)a._baowu_advance_cost_items={}end function getTreasureMaterialNum(a,b,c,d)if
not b then return 0 end if d then a:resetBaowoAdvanceCostItems()else if not a._baowu_advance_cost_items then a:resetBaowoAdvanceCostItems()
end end local e=a._baowu_advance_cost_items[b]local f=g.itemFactory:getItemTypeByTid(b)if g.itemConsts.ITEM_TYPE_NORMAL
==f then local h=g.mainData.bagData:getNumByTempId(b)if not e then e=h end a._baowu_advance_cost_items[b]=math.min(h,e)
return a._baowu_advance_cost_items[b]end local i=g.mainData.bagData:getItemByTempId(b)if not i then return 0 end local j
=0 for k,l in pairs(i)do local m=l["progress_level"]local n=l["reinforce_level"]local o=l["dbItem"]["id"]local p=true if
c and c["id"]==l["id"]then p=false end if p then local q=l["dbItem"]["if_exp"]if 0==tonumber(q)then local r=l:isReinforced()
local s=l:isProgressed()if r or s then p=false end end end if p then j=j+1 end end if not e then e=j end a._baowu_advance_cost_items[
b]=math.min(e,j)return a._baowu_advance_cost_items[b]end function checkTreasureAdvanceRequest(a,b,c,d)if not b then
return end if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_23)then return false end if(b.dbItem.if_progress
or 0)<1 then if c then g.alertSuspend:showAlert(lang("cannot_advance"))end return false end local e=b["progress_level"]
local f=b:getProgressMax()if e>=f then if c then g.alertSuspend:showAlert(lang("arm_advance_limit_level_tip"))end return
false end local h=true local i=g.databaseManager.treasureInfoReader:getTreasureAdvanceItems(b["templateId"],e)for j,k in
pairs(i)do if h then local l=k["id"]local m=k["num"]local n=a:getTreasureMaterialNum(l,b,d)if m>n then if c then g.moduleManager.open(
g.panelNameConst.bagGuidePanel,{type="item",data=l})end return false end end end local o=g.databaseManager.treasureInfoReader:getTreasureAdvanceCoin(
b["templateId"],e)local p=g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,o,c)if not p then return false end
return true end function sendTreasureAdvanceRequest(a,b)if(b==nil)then return end if not a:checkTreasureAdvanceRequest(b,
true)then return end g.network:sendMsg(g.netConst.CS_FORGE_UPGRADE_TREASURE,function(c,d)a:onTreasureUpgradeResponse(c,d,
b)end,{b.id})return true end function onTreasureUpgradeResponse(a,b,c,d)local e=d["templateId"]local f=d[
"progress_level"]local h=g.databaseManager.treasureInfoReader:getTreasureAdvanceCoin(e,f)g.mainData.userdata:delCopper(h)
local i=g.databaseManager.treasureInfoReader:getTreasureAdvanceItems(e,f)for j,k in pairs(i)do local l=k["id"]local m=k[
"num"]a._baowu_advance_cost_items=a._baowu_advance_cost_items or{}local n=a._baowu_advance_cost_items[l]if not n then n=(
a.getTreasureMaterialNum and a:getTreasureMaterialNum(l,d))or g.mainData.bagData:getNumByTempId(l)or 0 end a._baowu_advance_cost_items[
l]=math.max(n-m,0)end local o=b["level"]d:setProgressLevel(o)sendNotification(g.noteConst.ARM_ADVANCE_OK,d)end function
checkAutoReinforce(a,b)local c=g.databaseManager.currentConfigReader:getConfig()["auto_enhance_open_lv"]if(g.mainData.userdata.level
<c)then g.alertSuspend:showAlert(string.format(lang("arm_21"),c))return false end local d=b:getArmInfo()if(d:getArmNum()
==0)then g.alertSuspend:showAlert(lang("arm_22"))return false elseif(d:isReinforceLimit())then g.alertSuspend:showAlert(
lang("arm_23"))return false end return true end function sendAutoReinforceArmRequest(a,b,c)g.network:sendMsg(g.netConst.CS_FORGE_AUTO_REINFORCE,
function(d,e)a:onAutoReinforceArmResponse(d,e,b,c)end,{b})end function onAutoReinforceArmResponse(a,b,c,d,e)local f=g.mainData.heroFormationData:getArmInfo(
d)local h=f:setReinforceMap(b)local i=0 local j={}local k={}for l,m in pairs(b)do local n=f:getArmById(l)local o=m[
"level"]-m["upLevel"]for p,q in pairs(n.dbItem["attrGrowMap"])do a:addAttr(j,p,q*m["upLevel"])end i=i+g.databaseManager.equipLvUpReader:getTotalCopper(
n["dbItem"]["en_id"],o,m["level"])table.insert(k,n["type"])end local r={}local s,t=f:checkEnableArmMaster(1)if(s)then
table.insert(r,{1,s})table.insert(r,{2,t})end local u={}for v,w in pairs(j)do table.insert(u,{v,w})end g.mainData.userdata:delCopper(
i)sendNotification(g.noteConst.ARM_REINFORCE_OK)if(e)then e({["attr"]=u,["level"]=s,["type_list"]=k,["gift_list"]=h})end
end _B(_M,"addAttr",2890)function getAwakeArmUpgradeMaterialNum(a,b,c)local d=g.itemFactory:getItemTypeByTid(b)if(d==g.itemConsts.ITEM_TYPE_AWAKE)
then local e=0 local f=0 local h=g.mainData.bagData:getItemByTempId(b)for i,j in ipairs(h)do if(j~=a.arm and(j[
"progress_level"]==0))then e=e+1 end end local k=c["universal_awake_id"][1]if(k)then local l,m=k[1],k[2]f=math.floor(g.mainData.bagData:getNumByTempId(
l)/m)end return e+f,e else return g.mainData.bagData:getNumByTempId(b)end end function checkAwakeArmUpgradeRequest(a,b,c)
if(b:isProgressLimit())then return false end local d=b["progress_level"]+1 local e=b["dbItem"]["progress_item_cost"][d]
local f=b["dbItem"]["progress_item_cost_number"][d]local h=b["dbItem"]["progress_copper_cost"][d]local i={}if(f[1]>0)
then table.insert(i,{e[1],f[1]})end if(f[2]>0)then table.insert(i,{e[2],f[2]})end for j,k in ipairs(i)do local l,m=k[1],
k[2]local n=a:getAwakeArmUpgradeMaterialNum(l,b["dbItem"])if(m>n)then if(c)then local o=g.itemFactory:getItemTypeByTid(l)
if(o==g.itemConsts.ITEM_TYPE_AWAKE)then local p=b["dbItem"]["universal_awake_id"][1]if(p)then local q=p[1]local r=g.mainData.bagData:getNumByTempId(
q)if(r>0)then g.moduleManager.open(g.panelNameConst.awakeAdvanceTip2,{r,(m-n)*p[2]})else g.moduleManager.open(g.panelNameConst.bagGuidePanel,{
type="item",data=l})end else g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=l})end else g.moduleManager.open(
g.panelNameConst.bagGuidePanel,{type="item",data=l})end end return false end end if(g.spendManager:checkIsEnoughByFixTb({{
g.priceTypeConst.COPPER,h}},c)==false)then return false end return true end function sendAwakeArmUpgradeRequest(a,b,c)g.network:sendMsg(
g.netConst.CS_FORGE_UPGRADE_AWAKE,function(d,e)a:onAwakeArmUpgradeResponse(d,e,b,c)end,{b.id})end function
onAwakeArmUpgradeResponse(a,b,c,d,e)local f=b["level"]d:setProgressLevel(f)g.mainData.userdata:delCopper(e)
sendNotification(g.noteConst.AWAKE_ARM_ADVANCE_OK,d)end function getFormationAddAtt(a)local b,c=g.mainData.heroFormationData:getFc()
local d={}for e,f in pairs(c)do local h=a._original_att[e]if h and f>h then local i={}i[1]=e i[2]=f-h table.insert(d,i)
end end return b,a._original_power,d end function setOriginalFormationAddAtt(a)a._original_att=nil a._original_power=nil
local b,c=g.mainData.heroFormationData:getFc()a._original_power=b a._original_att=c end function
sendExchangeAwakeRequest(a,b,c,d)g.network:sendMsg(g.netConst.CS_EXCHANGE_EXCHANGEAWAKE,function(b,c)a:onExchangeAwakeResponse(
b,c,d)end,{b,c})end function onExchangeAwakeResponse(a,b,c,d)if(d)then d()end end function wash(a,b,c,d)g.network:sendMsg(
g.netConst.CS_ARM_WASH,function(b,c)a:onWash(b,c,d)end,{b,c-1})end _B(_M,"onWash",1530)function washConfirm(a,b,c)g.network:sendMsg(
g.netConst.CS_ARM_WASH_APPLY,function(b,d)a:onWashConfirm(b,d,c)end,{b})end _B(_M,"onWashConfirm",1616)function
washCancel(a,b,c)g.network:sendMsg(g.netConst.CS_ARM_WASH_CANCEL,function(b,d)a:onWashCancel(b,d,c)end,{b})end _B(_M,
"onWashCancel",1616)function sendAutoWash(a,b,c,d,e)g.network:sendMsg(g.netConst.CS_ARM_AUTO_WASH,function(b,c)a:onWash(
b,c,e)end,{b,c,d-1})end _B(_M,"successAutowash",1530)function armLock(a,b,c)g.network:sendMsg(g.netConst.CS_ARM_LOCK,
function(b,d)a:onArmLock(b,d,c)end,{b})end _B(_M,"onArmLock",1616)function armUnLock(a,b,c)g.network:sendMsg(g.netConst.CS_ARM_UNLOCK,
function(b,d)a:onArmUnLock(b,d,c)end,{b})end _B(_M,"onArmUnLock",1616)function armTranslate(a,b,c,d)g.network:sendMsg(g.netConst.CS_ARM_TRANSLATE,
function(b,c)a:onArmTranslate(b,c,d)end,{b,c})end function onArmTranslate(a,b,c,d)if b=="ok"then local e=a:getArmInfoById(
c[1])local f=a:getArmInfoById(c[2])local g,h=e.currentWashId,e.washNum e:exchangeArmWashAttr(f.currentWashId,f.washNum)f:exchangeArmWashAttr(
g,h)d()end end function setWashArmSelectType(a,b)a._armWashArmSelectType=b end function clearWashArmSelectType(a)a._armWashArmSelectType
=nil end function setCurrentWashArm(a,b)a._currentWashArmId=b end function clearCurrentWashArm(a)a._currentWashArmId=nil
end function setWashArmSelect(a,b)a._armWashExchangeItemId=b end function clearWashArmSelect(a)a._armWashExchangeItemId=
nil end function getWashArmSelectInfo(a)return a:getArmInfoById(a._armWashExchangeItemId)end function getSelectArmData(a)
local b={}for c,d in ipairs(a:getArmsByType(a._armWashArmSelectType))do if not(d.id==a._currentWashArmId)and d.dbItem.quality
>g.itemQualityConst.ITEN_QUALITY_PURPLE then table.insert(b,d)end end return b end function getArmInfoById(a,b)for c,d
in ipairs(a:getArmsByType(a._armWashArmSelectType))do if d.id==b then return d end end end function getArmsByType(a,b)if
b==nil then return{}end local c={}local d=a:getAllArms()for e,f in ipairs(d)do if f.type==b then table.insert(c,f)end
end return c end function getAllArms(a)local b={}for c,d in ipairs(g.mainData.heroFormationData:getAllArms())do table.insert(
b,d)end for e,f in pairs(g.mainData.bagData.bagItemsData[BagConsts.BAG_ARM])do table.insert(b,f)end return b end
function getGuideName(a)return"ArmProxy"end _B(_M,"guideProcess",1592,"guideClear",2226)function getCloseAutoWashTipTag(
a)return a._close_auto_wash_tip_tag end function setCloseAutoWashTipTag(a,b)a._close_auto_wash_tip_tag=b end end)_R(
"game/modules/arm/ArmSelectAwakeItem",function(...)module(...,_SM"arm.ArmSelectItem",_PS)BagConsts=_RM
"bag.BagConst.BagConsts"_B(_M,"ctor",2672,"initLayout",7486,"setArmLabelLevel",2158)function addArmHandler(a)if(a.arm[
"dbItem"]==nil)then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a.arm["id"]})if(a.callback_close)
then a.callback_close()end return end local b=a.arm.type if(b==1 or b==2 or b==3 or b==4)then if(g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_3,true)==false)then return end elseif(b==5 or b==6)then if(g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_56,true)==false)then return end elseif(b==7)then if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_55,
true)==false)then return end end if(a.arm["formationPos"]==nil)then a:_nextGuideStep()a.proxy:sendAddArmingRequest(a.formationPos,
a.arm.type,a.arm)else if g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_AWAKE)then return true end a.proxy:sendTransferArmingRequset(
a.arm["formationPos"],a.formationPos,a.arm.type)end end end)_R("game/modules/arm/ArmSelectGodItem",function(...)module(
...,_SM"arm.ArmSelectAwakeItem",_PS)function createAttribute(a,b)a._attrPanel=Layout:create()a._attrPanel:setSize(a.image_bg:getSize())
for c=1,4 do local d=b[c]if(d)then local e=a:createLabel(d[1],d[2])e:setPosition(ccp(130,a.image_bg:getSize().height-40-
30*c))a._attrPanel:addChild(e)end end a.image_bg:addChild(a._attrPanel)end function setArmLabelLevel(a,b)a.label_level:setText(
b["upgrade_level"]..lang("arm_26"))end function onTouchIcon(a)AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
if(a.arm["dbItem"])then g.moduleManager.open(g.panelNameConst.godArmMainPanel,{["item"]=a.arm,["is_other_view"]=true})
end end end)_R("game/modules/arm/ArmSelectItem",function(...)module(...,_SU"BaseListViewCell",_PS)BaseItemIcon=_RS
"itemIcon.BaseItemIcon"FormationProxy=_RM"formation.FormationProxy"ArmUtil=_RM"arm.ArmUtil"_B(_M,"ctor",4943,
"initLayout",7596,"createEventTable",4194,"createTabSound",1319,"onTouchIcon",4356)function addArmHandler(a)if(a.arm[
"dbItem"]==nil)then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a.arm["id"]})if(a.callback_close)
then a.callback_close()end return end local b=a.arm.type if(b==1 or b==2 or b==3 or b==4)then if(g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_3,true)==false)then return end elseif(b==5 or b==6)then if(g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_56,true)==false)then return end elseif(b==7)then if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_55,
true)==false)then return end end if(a.arm["formationPos"]==nil)then a:_nextGuideStep()a.proxy:sendAddArmingRequest(a.formationPos,
a.arm.type,a.arm)else a.proxy:sendTransferArmingRequset(a.arm["formationPos"],a.formationPos,a.arm.type)end end _B(_M,
"setLinkData",7513,"setRecordLabelLevel",36,"setArmLabelLevel",4296,"setData",8117,"addIcon",5617,"addAttr",3627,
"createAttribute",6882)function createLabel(a,b,c)local d=Label:create()d:setFontSize(22)d:setColor(ccc3(0xff,0xc8,0x5c))
d:setAnchorPoint(ccp(0,0))d:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")local e=Label:create()
e:setFontSize(22)e:setColor(ccc3(0xff,0xf8,0xd0))e:setAnchorPoint(ccp(0,0))e:setText(g.databaseManager.affixReader:getShowValue(
b,c))local f=Layout:create()f:setSize(CCSizeMake(100,24))f:addChild(d)e:setPositionX(d:getSize().width+10)f:addChild(e)
return f end _B(_M,"dispose",1546,"createInstance",239,"getGuideEquipBtn",78,"_nextGuideStep",1772,"regNextStep",561)end)
_R("game/modules/arm/ArmSelectPanel",function(...)module(...,_SU"BasePanel",_PS)ArmUtil=_RM"arm.ArmUtil"ArmSelectItem=
_RM"arm.ArmSelectItem"ArmSelectAwakeItem=_RM"arm.ArmSelectAwakeItem"ArmSelectPetItem=_RM"arm.ArmSelectPetItem"
ArmSelectGodItem=_RM"arm.ArmSelectGodItem"ArmSelectTitleItem=_RM"arm.ArmSelectTitleItem"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"ListViewWithTitleLineAdapter=_RU
"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"ListViewTitleDto=_RS"ListViewTitleDto"
FormationProxy=_RM"formation.FormationProxy"titleCellHeight=30 function ctor(a,b,c)super.ctor(a,b,c)if type(c)~="table"
then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.formationPos,a.bagArms,a.heroArms=c[
1],c[2],c[3]FormationProxy:ins().armSelectPanel_formationPos=a.formationPos a.type=c["type"]if(a.type==9)then a.cellClass
=ArmSelectGodItem a.cellHeight=165 elseif(a.type==8)then a.cellClass=ArmSelectPetItem a.cellHeight=170 elseif(a.type==7)
then a.cellClass=ArmSelectAwakeItem a.cellHeight=165 else a.cellClass=ArmSelectItem a.cellHeight=140 end a.heroInfo=g.mainData.heroFormationData:getHeroInfo(
a.formationPos)a:regNote()a:initLayout()a:setOutSideClose(true)end function regNote(a)regNotification(g.noteConst.HERO_ADD_ARMING_OK,
a.close,a)regNotification(g.noteConst.HERO_TRANSFER_ARMING_OK,a.close,a)end function removeNote(a)removeNotification(g.noteConst.HERO_ADD_ARMING_OK,
a)removeNotification(g.noteConst.HERO_TRANSFER_ARMING_OK,a)end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_heroFormation_armChoose")a.panel:addEvent(a:createEventTable())a:addWidget(a.panel)a.checkBox=a.panel:getUIByName(
"CheckBox_12")a.checkBox:setSelectedState(false)a.listView=ListViewWithTitleLineAdapter:new()a.listView:regUI(a.panel:getUIByName(
"ListView_10"),a.cellClass,a.cellHeight,ArmSelectTitleItem,titleCellHeight,0,2,468)a.listView:regCellCreater(a.cellCreater,
a)a.listView:resetData(a:getArms())g.guideManager:register(a)end _B(_M,"cellCreater",5439,"setArms",4772)function
getBagArms(a)local b={}if(a.bagArms)then for c,d in pairs(a.bagArms)do d:setToAddUnionNum(a.heroInfo)table.insert(b,d)
end end table.sort(b,ArmUtil.sortArmAndUnion)local e=ListViewTitleDto:new()e:setData(lang("arm_32"))table.insert(b,1,e)
return b end function getArms(a)local b={}local c={}local d={}if(a.heroArms)then for e,f in pairs(a.heroArms)do if(f.formationPos
~=a.formationPos)then f:setToAddUnionNum(a.heroInfo)table.insert(c,f)end end end if(a.bagArms)then for g,h in pairs(a.bagArms)
do h:setToAddUnionNum(a.heroInfo)table.insert(d,h)end end table.sort(c,ArmUtil.sortArmAndUnion)table.sort(d,ArmUtil.sortArmAndUnion)
if(#d==0)then local i=ListViewTitleDto:new()i:setData(lang("arm_33"))table.insert(b,i)local j=a:getLinkArm()if(j)then
table.insert(b,j)end end local k=ListViewTitleDto:new()k:setData(lang("arm_32"))table.insert(b,k)for l,m in ipairs(d)do
table.insert(b,m)end local n=ListViewTitleDto:new()n:setData(lang("arm_34"))table.insert(b,n)for o,p in ipairs(c)do
table.insert(b,p)end return b end function getLinkArm(a)local b=g.databaseManager.heroEquipLinkReader:getRecordByLevel(g.mainData.userdata.level)
local c=b["arm_ids"]if(a.type==7)then local d=a.heroInfo["record"]["awake_arm"][1]if(d)then local e=g.itemFactory:getRecord(
d)return e end end if(a.type==5 or a.type==6)then local f=a.heroInfo["unionInfo"]["union_arm_list_type"][a.type]if(f and
#f>0)then local h=g.itemFactory:getRecord(f[1]["record"]["use_ids"][1])return h end end for i,j in ipairs(c)do if(j[1]==
a.type)then local k=g.itemFactory:getRecord(j[2])return k end end end _B(_M,"createEventTable",2649)function onCheckBox(
a)a:setArms()end _B(_M,"dispose",1290)function getName(a)return g.panelNameConst.armSelect end function getGuideName(a)
return"ArmSelectPanel"end _B(_M,"unregGuide",635,"nextGuide",833,"regGuide",634,"guideProcess",7502,"_guideLogic",7382,
"guideClear",108)end)_R("game/modules/arm/ArmSelectPetItem",function(...)module(...,_SM"arm.ArmSelectItem",_PS)
PetItemIcon=_RS"itemIcon.PetItemIcon"_B(_M,"ctor",2672)function initLayout(a)local b=g.baseJsonUI:new(
"UI_heroFormation_petChooseItem")b:addEvent(a:createEventTable())b:addTouchBeginSoundMap(a:createTabSound())a:addChild(b)
a.itemName=b:getUIByName("Label_name")a.label_level=b:getUIByName("Label_level")a.label_hero=b:getUIByName("Label_hero")
a.image_frame=b:getUIByName("Image_frame")a.image_bg=b:getUIByName("Image_bg")a.button_equip=b:getUIByName(
"Button_equip")a.button_equip:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)b:getUIByName("Image_frame"):setTouchEnabled(
true)end function setLinkData(a,b)a.itemName:setText(b["name"])a.itemName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
b["quality"])))a.label_hero:setText(" ")a.button_equip:setTitleText(lang("arm_24"))a.button_equip:loadTextureNormal(g.resPathConst.PublicSource
.."button/public_button_normal_press.png")a:addIconById(b["id"])a:addAttr(b["base_ids"])a.label_level:setText(" ")end
function setData(a,b)if(b["dbItem"]==nil)then a.arm=b a:setLinkData(b)return end a.itemName:setText(b["dbItem"]["name"])
a.itemName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b["dbItem"]["quality"])))a.label_level:setText("LV."
..b["reinforce_level"])a:addIcon(b)local c=b:getHeroInfo()local d=nil if(c)then d=string.format(lang("arm_28"),c:getName())
else d=" "end a.label_hero:setText(d)a.arm=b a:addAttr(a.arm["attrMap"])if(a.arm["formationPos"])then a.button_equip:setTitleText(
lang("arm_30"))a.button_equip:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal.png")else a.button_equip:setTitleText(
lang("arm_31"))a.button_equip:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal_press.png")end
end function onTouchIcon(a)if(a.arm["dbItem"])then g.moduleManager.open(g.panelNameConst.petMainPanel,{["item"]=a.arm,[
"is_other_view"]=true})end end function addIconById(a,b)if(a._itemIcon)then a._itemIcon:removeFromParentAndCleanup(true)
a._itemIcon=nil end local c=PetItemIcon:new()c:setTemplateId(b,100)a._itemIcon=c a.image_frame:addChild(c)end function
addIcon(a,b)if(a._itemIcon)then a._itemIcon:removeFromParentAndCleanup(true)a._itemIcon=nil end local c=PetItemIcon:new()
c:setItemInfo(b,100)c:showNewTip()c:showStar()a._itemIcon=c a.image_frame:addChild(c)end end)_R(
"game/modules/arm/ArmSelectTitleItem",function(...)module(...,_SU
"listViewAdapter.listViewWithTitleLineAdapter.BaseListViewTitleCell",_PS)_data=nil _label=nil _B(_M,"dispose",1633)
function ctor(a)super.ctor(a)a._panel=g.baseJsonUI:new("UI_heroFormation_armChooseItem_title")a:addChild(a._panel)a._label
=a._panel:getUIByName("Label_title")g.util.addLabelStrokeHex(a._label,"421f1b",1)end _B(_M,"setData",1849,"updateCell",
2425)end)_R("game/modules/arm/ArmSucessEffectUtil",function(...)module(...,seeall("lib.Class"),_PS)function dispose(a)a._size
=nil a._speed_scale=nil a._armature_pos=nil a:removeRes()super.dispose(a)end function removeRes(a)g.assetManager:removeRes(
"common/qianghuajinglianTX")g.assetManager:removeRes("common/tishengdengjiTX")end function ctor(a)super.ctor(a)a:loadRes()
a._speed_scale=1 end function loadRes(a)g.assetManager:loadRes("common/qianghuajinglianTX")g.assetManager:loadRes(
"common/tishengdengjiTX")end function regPanel(a,b)a._panel=b if a._panel then a._size=a._panel:getSize()end end
function setSpeedScale(a,b)a._speed_scale=b end function setArmaturePos(a,b)a._armature_pos=b end function
playSucessEffect(a,b,c,d,e,f,h,i)if c and a._panel then h=h or 0 local j=g.baseNumberImage:new(g.numberImageConst.STRENGTH_LEVEL,
0)j:setText(c)local k=ccp(0,-100)local l=nil local m=nil g.util:performWithDelay(a._panel,function()l=a:showAddAttPanel(
d,f)m=a:showMidTipPanel(i)if l and m then local b=ccp(l:getPosition())b.y=b.y-30 l:setPosition(b)end end,0.2)local n=
function()if l then l:removeFromParentAndCleanup(true)end if m then m:removeFromParentAndCleanup(true)end a._speed_scale
=1 end local o=a._armature_pos if not o then if c<=0 then o=ccp(a._size.width*0.5,a._size.height*0.5)else o=ccp(a._size.width
*0.5,a._size.height*0.5+60)end end a._show_pos=o if b then AudioEngine.playEffectByID(g.soundConst.SOUND_LEVELUP_EFFECT)
end local p=CCArmature:create("qianghuajinglianTX")p:setScale(0.9)p:setPosition(o)a._panel:addNode(p,h)local q=p:getAnimation()
q:setSpeedScale((a._speed_scale or 1)*g.uiEffectUtil.getSpeedScale())q:play(b or"")q:setMovementEventCallFunc(function(a,b,c)if 1==b then p:removeFromParentAndCleanup(
true)n()if e then e()end end end)a:playUpLevelEffect(c,h)end end function playUpLevelEffect(a,b,c)if b and b>0 and a._panel
then c=c or 0 local d=g.baseNumberImage:new(g.numberImageConst.STRENGTH_LEVEL,0)d:setText(b)local e=1 if b>=10 then e=
0.6 d:setGap(-10)d:setScale(e)end local f=CCArmature:create("tishengdengjiTX")f:setScale(0.9)a._show_pos=ccp(a._show_pos.x,
a._show_pos.y-40)f:setPosition(a._show_pos)a._panel:addNode(f,c)local h=f:getBone("shuziceng")local i=d:getSize()local j
=-i.width*e*0.5 local k=-i.height*e*0.5 d:setPosition(ccp(j,k))h:addDisplay(d,0)h:changeDisplayWithIndex(0,false)local l
=f:getAnimation()l:setSpeedScale((a._speed_scale or 1)*g.uiEffectUtil.getSpeedScale())l:playWithIndex(0)l:setMovementEventCallFunc(function(a,b,c)if 1==b then
f:removeFromParentAndCleanup(true)end end)end end function showAddAttPanel(a,b,c)if not b then return end if not a._panel
then return end local d=g.resPathConst.PublicSource.."title/public_title_black_di.png"local e=ImageView:create()e:loadTexture(
d)e:setScale9Enabled(true)e:ignoreContentAdaptWithSize(false)e:setAnchorPoint(ccp(0.5,0))e:setCapInsets(CCRect(78,14,2,2))
local f=15 local h=CCSize(285,0)local i=28 local j=f local k=0 local l=5 local m=#b local n={}local o=0 for p=m,1,-1 do
local q=b[p]local r=""local s=0 if c then r=q else local t=q["not_att"]if t then r=q["des"]else local u=g.databaseManager.affixReader:getAffixNameById(
q[1])s=g.databaseManager.affixReader:getShowValue(q[1],q[2])if type(s)=="number"and s<0 then r=u..s else r=u.." + "..s
end end end local v=Label:create()v:setFontSize(i)if type(s)=="number"and s<0 then v:setColor(ccc3(0xff,0x00,0x00))else
v:setColor(ccc3(0x42,0xcd,0x46))end v:setText(r)local w=v:getContentSize()if m==p then k=w.height j=j+k*0.5 else j=j+k+l
end if m>1 then v:setAnchorPoint(ccp(0,0.5))v:setPosition(ccp(-65,j))else v:setAnchorPoint(ccp(0.5,0.5))v:setPosition(
ccp(0,j))end e:addChild(v)h.width=math.max(h.width,w.width+120)o=math.max(o,w.width)table.insert(n,v)end if m>1 and h.width
>300 then local x=-o*0.5 for y,z in pairs(n)do z:setPositionX(x)end end h.height=j+k*0.5+f e:setSize(h)local A=ccp(a._show_pos.x,
a._show_pos.y-40-h.height)e:setPosition(A)a._panel:addChild(e,3)return e end function showMidTipPanel(a,b)if not b then
return end if not a._panel then return end local c=28 local d=g.richTextUtil:createRichTextFromTable(b)local e=ccp(a._show_pos.x,
a._show_pos.y-50)d:setPosition(e)a._panel:addChild(d,3)return d end end)_R("game/modules/arm/ArmUtil",function(...)
module(...,seeall("lib.Class"),_PS)_B(_M,"sortArm",7131)function getArmUnionNum(a,b,c)if not b or not c or not c[
"unionInfo"]or not c["unionInfo"]["union_arm_list_type"]then return 0 end local d=b.type local e=0 local f=c["unionInfo"][
"union_arm_list_type"][d]if(f)then for g,h in ipairs(f)do for i,j in ipairs(h["record"]["use_ids"])do if(b["templateId"]
==j and b:isCanActivateUnion(g))then e=e+1 end end end end return e end function sortArmAndUnion(a,b)if(a["dbItem"][
"quality"]>b["dbItem"]["quality"])then return true elseif(a["dbItem"]["quality"]<b["dbItem"]["quality"])then return
false elseif(a["toAddUnionNum"]>b["toAddUnionNum"])then return true elseif(a["toAddUnionNum"]<b["toAddUnionNum"])then
return false elseif(a["progress_level"]>b["progress_level"])then return true elseif(a["progress_level"]<b[
"progress_level"])then return false elseif(a["reinforce_level"]>b["reinforce_level"])then return true elseif(a[
"reinforce_level"]<b["reinforce_level"])then return false elseif(a["dbItem"]["item_class"]>b["dbItem"]["item_class"])
then return true elseif(a["dbItem"]["item_class"]<b["dbItem"]["item_class"])then return false elseif(a["dbItem"]["id"]>b[
"dbItem"]["id"])then return true elseif(a["dbItem"]["id"]<b["dbItem"]["id"])then return false end return false end
function sortArmAndUnion2(a,b)if(a["dbItem"]["quality"]>b["dbItem"]["quality"])then return true elseif(a["dbItem"][
"quality"]<b["dbItem"]["quality"])then return false elseif(a["toAddUnionNum"]>b["toAddUnionNum"])then return true elseif(
a["toAddUnionNum"]<b["toAddUnionNum"])then return false elseif(a["progress_level"]>b["progress_level"])then return true
elseif(a["progress_level"]<b["progress_level"])then return false elseif(a["reinforce_level"]>b["reinforce_level"])then
return true elseif(a["reinforce_level"]<b["reinforce_level"])then return false elseif(a["dbItem"]["item_class"]>b[
"dbItem"]["item_class"])then return true elseif(a["dbItem"]["item_class"]<b["dbItem"]["item_class"])then return false
end return false end end)_R("game/modules/arm/BaoWuQuickStrengthPanel",function()return function(...)module(...,_SU
"BasePanel",_PS)ArmProxy=_RM"arm.ArmProxy"FormationUtil=_RM"heroFormation.FormationUtil"SpiritItemIcon=_RS
"itemIcon.SpiritItemIcon"_B(_M,"ctor",6714,"initMateril",4424,"initLayout",8335,"createEventTable",7286,"createTabSound",
6466,"onButtonConfirm",5695,"onButtonCancel",143,"onButtonChgMax",1802,"onButtonChgMin",1902,"onButtonChg",7830,
"updateMaterilaNum",2764,"getNum",3259,"getName",367,"calNum",4560,"calOnceExpLimit",6276,"clear",2)do local type,
tonumber,tostring,pairs,ipairs,next,pcall=_G.type,_G.tonumber,_G.tostring,_G.pairs,_G.ipairs,_G.next,_G.pcall function
updateSelectMaterial(a)local b,c=a:calNum(a.select_num or 0)a.label_num1:setText(string.format("%s/%s",b,a.itemMax1 or 0))
a.label_num2:setText(string.format("%s/%s",c,a.itemMax2 or 0))local d={}if b~=0 then local e=g.mainData.bagData:getItemByTempId(
181001)or{}local f=b for h,i in ipairs(e)do if f<=i.num then d[i]=f break else d[i]=i.num f=f-i.num end end end if c~=0
then local j=g.mainData.bagData:getItemByTempId(181002)or{}local k=c for l,m in ipairs(j)do if k<=m.num then d[m]=k
break else d[m]=m.num k=k-m.num end end end a._add_level=0 local n=0 local o=0 for p,q in pairs(d)do for r=1,q do local
s=p and p.dbItem or{}local t=tonumber(s.enhance_provide_cost_copper)or 0 n=n+t local u=tonumber(s.enhance_provide_exp)or
0 local v=tonumber(p.reinforce_exp)or 0 o=o+u+v end end a.label_cost:setText(tostring(n))a.label_exp:setText(o)if a._arm
==nil then a.baoWuMatrialMap=d return end local w,x=a._arm:getReinforceExp()if o>0 then local y=a._arm:getReinforceMax()
local z=a._arm.dbItem.en_id local A=w local B=g.databaseManager.levelUpExpReader local C=o while C>0 do local D=tonumber(
B:getNextLevelNeedExpById(z,A))or 0 if D<=0 then break end if x+C>=D then C=C+x-D if A>=y then A=y C=0 else A=A+1 end x=
0 else C=0 end end a._add_level=A-w a.label_level2:setText(string.format("%d",A))else a.label_level2:setText(string.format(
"%d",w))end a.baoWuMatrialMap=d end end end end,true)_R("game/modules/arm/TreasureMaterialPanel",function(...)module(...,
_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"TreasureMaterialItem=_RM
"arm.component.TreasureMaterialItem"ArmProxy=_RM"arm.ArmProxy"_selectCellMax=5 _B(_M,"dispose",3544)function ctor(a,b,c)
super.ctor(a)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end super.ctor(
a,b,c)a._arm=c[1]a._addMaterialCallback=c[2]a._proxy=ArmProxy:ins()a._itemTemp={}for d,e in pairs(a._proxy.baoWuMatrialMap)
do a._itemTemp[d]=e end a._indexTemp={}for f,g in pairs(a._proxy.baoWuMatrialIndex)do a._indexTemp[f]=g end a:initLayout()
end _B(_M,"initLayout",8263)function refreshItems(a)local b=a._proxy:getTreasureStrengthMatrialsItems(a._arm)or{}a._list_adapter:resetData(
b)end function cellCreater(a,b,c)local d="item"local e=a._list_adapter:getCellByCellTypeFromPool(d)if e then return e
end local f=TreasureMaterialItem:new()f:setCellType(d)local g=function(b,c,d)if(b)then a._selectCellNum=a._selectCellNum
+1 else a._selectCellNum=a._selectCellNum-1 end local e=a._selectCellNum<=a._selectCellMax if(e)then a:fixItemMap(b,c,d)
end a:_fixSelectCellNum()a:updateExp()return e end f:regCallback(g)f:regMapItem(a._itemTemp,a._indexTemp)return f end _B(
_M,"updateExp",6416,"fixItemMap",7714,"_fixSelectCellNum",2263,"onButtonConfirm",2806,"close",952,"createEventTable",
4183,"createTabSound",3336)function getName(a)return g.panelNameConst.baoWuMaterial end end)_R(
"game/modules/arm/component/ArmAdvanceExpCell",function(...)module(...,_SU"BaseListViewCell",_PS)BaseItemIcon=_RS
"itemIcon.MaterialIcon"TemplateItem=_RS"item.TemplateItem"function dispose(a)a._data=nil a._item=nil a._cur_num=nil a._last_time
=nil a._need_time=nil a._speed=nil super.dispose(a)end function ctor(a)super.ctor(a)a._need_time=2 a._speed=3 a._size=
CCSize(77,77)a:setSize(a._size)a:setTouchEnabled(true)end _B(_M,"setData",3007)function updateCell(a)if a._item then a._item:removeFromParentAndCleanup(
true)a.item=nil end if a._data then local b=a._data["id"]local c=a._data["num"]local d=TemplateItem:new()d:initData(b)a._item
=BaseItemIcon:new()a._item:setItemInfo(d,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_80)a._item:setLabel(tostring(c))a:addChild(
a._item)end end end)_R("game/modules/arm/component/ArmAdvanceUIAdapter",function(...)module(...,seeall"lib.Class",_PS)
ArmProxy=_RM"arm.ArmProxy"BaseItemIcon=_RS"itemIcon.MaterialIcon"TemplateItem=_RS"item.TemplateItem"
ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"ArmAttCell=_RM"arm.component.ArmAttCell"
ArmAdvanceExpCell=_RM"arm.component.ArmAdvanceExpCell"LayerManager=require"game.manager.LayerManager"FormationTipUtil=
_RM"heroFormation.FormationTipUtil"ProgressBarAdapter=require"ui.progressBar.ProgressBarAdapter"UIEffectUtil=require
"ui.UIEffectUtil"_B(_M,"addNoter",3448,"removeNoter",2372,"dispose",6356)function ctor(a)a._proxy=ArmProxy:ins()a._multimes_times
=5 a._cur_click_tag=0 a._bag_is_update=true a._lst_send_success=true a:addNoter()a:initLayout()end _B(_M,"initLayout",
8337,"setArm",1227,"removeArm",6635,"addArm",5192,"updateBaseInfoLayer",8169,"getNeedAttData",7552,"setAttr",4084,
"refreshMaterial",6271,"initMaterialItems",8383,"updateMaterialItems",7218,"onAdvanceOk",8305,"playProgressEffect",598,
"getAdvanceExpByLevel",4529,"playAdvanceCostFlyEffect",1860,"bagUpdate",1644,"startSendServer",2934,
"onAdvanceBtnHandler",5204,"onAdvanceTimesBtnHandler",4068,"createEventTable",4002,"createTabSound",3092,
"playMaterialEffect",2,"playMaterialIconEffect",36,"playBlightAction",2,"playFlyExpEffect",1385,"showMultiClickTip",5697,
"updateExp",7328,"updateAttr",4548,"timeUpdate",8366,"endTimeUpdate",6057,"timeFinished",3194)end)_R(
"game/modules/arm/component/ArmAttCell",function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M,"addNoter",3447,
"removeNoter",2371,"dispose",3146,"ctor",6939,"setData",3007,"updateCell",7308,"setAddAttVisible",1847,
"playAddAttAction",5998,"stopAddAttAnction",2565,"receiveVisibleNoter",1609,"receivePlayNoter",2997)end)_R(
"game/modules/arm/component/ArmInfoUIAdapter",function(...)module(...,seeall("lib.Class"),_PS)ArmProxy=_RM"arm.ArmProxy"
ArmStarMasterCell=_RU"itemsTipsUI.arm.components.ArmStarMasterCell"ArmDetailCell=_RU
"itemsTipsUI.arm.components.ArmDetailCell"ArmRuneInfoCell=_RU"itemsTipsUI.arm.components.ArmRuneInfoCell"ArmRuneSuitCell
=_RU"itemsTipsUI.arm.components.ArmRuneSuitCell"ArmDetailSuitCell=_RU"itemsTipsUI.arm.components.ArmDetailSuitCell"
ArmDetailInfoCell=_RU"itemsTipsUI.arm.components.ArmDetailInfoCell"ArmJiBanPanel=_RU
"itemsTipsUI.arm.components.ArmJiBanPanel"TreasureGiftPanel=_RU"itemsTipsUI.arm.components.TreasureGiftPanel"
ArmWashInfoPanel=_RU"itemsTipsUI.arm.components.ArmWashInfoPanel"ArmStarGiftCell=_RU
"itemsTipsUI.arm.components.ArmStarGiftCell"ArmMasterGongmingCell=_RU"itemsTipsUI.arm.components.ArmMasterGongmingCell"
ArmConst=_RC"ArmConst"FormationProxy=_RM"formation.FormationProxy"ArmGoldAttrItemGift=_RM
"armGold.component.ArmGoldAttrItemGift"ArmDarkGoldAttrItemGift=_RM"armDarkGold.component.ArmDarkGoldAttrItemGift"
ArmPurpleGoldAttrItemGift=_RM"armPurpleGold.component.ArmPurpleGoldAttrItemGift"ArmPurpleGoldSuitTipsSkillItem=_RM
"armPurpleGold.component.ArmPurpleGoldSuitTipsSkillItem"ArmPurpleGoldSuitTipsAttrItem=_RM
"armPurpleGold.component.ArmPurpleGoldSuitTipsAttrItem"ArmColorGoldSuitTipsSkillItem=_RM
"armColorGold.component.ArmColorGoldSuitTipsSkillItem"ArmColorGoldSuitTipsAttrItem=_RM
"armColorGold.component.ArmColorGoldSuitTipsAttrItem"ArmTrayGoldSuitTipsSkillItem=_RM
"armTrayGold.component.ArmTrayGoldSuitTipsSkillItem"ArmTrayGoldSuitTipsAttrItem=_RM
"armTrayGold.component.ArmTrayGoldSuitTipsAttrItem"ArmGildGoldSuitTipsSkillItem=_RM
"armGildGold.component.ArmGildGoldSuitTipsSkillItem"ArmGildGoldSuitTipsAttrItem=_RM
"armGildGold.component.ArmGildGoldSuitTipsAttrItem"_B(_M,"dispose",2193,"ctor",1394,"initLayout",2903,"setArm",1227,
"removeArm",1301,"addArm",2526)function updateListView(a)local b,c if a._arm.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE
then b=ArmConst.ARM_MASTER_TR c=ArmConst.ARM_MASTER_TP elseif a._arm.tempItemType==g.itemConsts.ITEM_TYPE_ARM then b=
ArmConst.ARM_MASTER_AR c=ArmConst.ARM_MASTER_AP end a._baseCell=ArmDetailCell:new()local d=string.format("%s:",lang(
"strength_level"))a._baseCell:setButtonStatus(true)if a._arm.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE and a._arm.dbItem.en_id
==nil then a._baseCell:setData(a._arm["attrMap"],nil,d,0,a._arm:getArmInfo(),b)else local e=nil if(a._is_other_view)then
e=string.format("%s/%s",a._arm.reinforce_level,FormationProxy:ins().heroFormationInfo:getArmReinforceMax(a._arm["type"]))
else e=string.format("%s/%s",a._arm.reinforce_level,a._arm:getReinforceMax())end a._baseCell:setData(a._arm["attrMap"],
nil,d,e,a._arm:getArmInfo(),b)end a._list_view:pushBackCustomItem(a._baseCell)if(a._arm.dbItem.if_progress or 0)==1 then
local f=string.format("%s%s",lang("advance"),lang("hero_shuxing"))local h=string.format("%s:",lang("advance_level"))
local i=ArmDetailCell:new()i:setButtonStatus(true)local j=nil if(a._is_other_view)then j=string.format("%s/%s",a._arm.progress_level,
FormationProxy:ins().heroFormationInfo:getArmProgressMax(a._arm["type"]))else j=string.format("%s/%s",a._arm.progress_level,
a._arm:getProgressMax())end i:setData(a._arm["progress_attrMap"],f,h,j,a._arm:getArmInfo(),c)a._list_view:pushBackCustomItem(
i)end if(ArmConst.isArm(a._arm["type"])and a._arm["dbItem"]["quality"]>=6)then local k=ArmStarMasterCell:new()k:setData(
a._arm:getArmInfo(),5)a._list_view:pushBackCustomItem(k)local l=ArmMasterGongmingCell:new()l:setData(a._arm:getArmInfo(),
9)a._list_view:pushBackCustomItem(l)if(a._arm["dbItem"]["quality"]>=7)then local m=ArmMasterGongmingCell:new()m:setData(
a._arm:getArmInfo(),15)a._list_view:pushBackCustomItem(m)end elseif(ArmConst.isTreasure(a._arm.dbItem["type"])and a._arm[
"dbItem"]["quality"]>=6)then local n=ArmStarMasterCell:new()n:setData(a._arm:getArmInfo(),6)a._list_view:pushBackCustomItem(
n)local o=ArmMasterGongmingCell:new()o:setData(a._arm:getArmInfo(),10)a._list_view:pushBackCustomItem(o)if(a._arm[
"dbItem"]["quality"]>=7)then local p=ArmMasterGongmingCell:new()p:setData(a._arm:getArmInfo(),14)a._list_view:pushBackCustomItem(
p)end end if(ArmConst.isArm(a._arm["type"]))then local q=ArmMasterGongmingCell:new()q:setData(a._arm:getArmInfo(),8)a._list_view:pushBackCustomItem(
q)elseif(ArmConst.isTreasure(a._arm.dbItem["type"]))then local r=ArmMasterGongmingCell:new()r:setData(a._arm:getArmInfo(),
11)a._list_view:pushBackCustomItem(r)end if(false)then if(a._arm.dbItem["star_add"]and#a._arm.dbItem["star_add"]>0)then
local s=lang("armRed_3")local t=lang("armRed_3")local u=ArmDetailCell:new()u:setButtonStatus(true)local v=string.format(
"%s/%s",a._arm.star_level,#a._arm["dbItem"]["star_cost"])u:setData(a._arm["star_attrMap"],s,t,v)a._list_view:pushBackCustomItem(
u)end end if a._arm.currentWashId then local w=ArmWashInfoPanel:new()w:setData(a._arm.currentWashId,a._arm:canWash())a._list_view:pushBackCustomItem(
w)end if a._arm.dbItem.suit_id then local x,y=a._arm:getCurSuit()local z=ArmDetailSuitCell:new()if g.armConst.ARMSUIT_COMPAT_ISOPEN
then local A,B,C=a._arm:getCurSuitOfCompat()z:setDataOfCompat(A,B,C)else z:setData(a._arm:getSuitAttr(),a._arm.suit_record.suit_items,
x,y)end a._list_view:pushBackCustomItem(z)end if#a._arm.dbItem.strength_gift>0 then local D=TreasureGiftPanel:new()D:setData(
a._arm.dbItem.strength_gift,lang("arm_1"),a._arm.reinforce_level,lang("arm_3"))a._list_view:pushBackCustomItem(D)end if#
a._arm.dbItem.advanced_gift>0 then local E=TreasureGiftPanel:new()E:setData(a._arm.dbItem.advanced_gift,lang("arm_2"),a._arm.progress_level,
lang("arm_3"))a._list_view:pushBackCustomItem(E)end if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_89))
then if ArmConst.isArm(a._arm.dbItem["type"])then if a._arm["dbItem"]["star_gift"]and#a._arm["dbItem"]["star_gift"]>0
then local F=ArmStarGiftCell:new()F:setData(a._arm.dbItem,a._arm.star_rank)a._list_view:pushBackCustomItem(F)end end end
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_91))then if ArmConst.isTreasure(a._arm.dbItem["type"])
then if a._arm["dbItem"]["star_gift"]and#a._arm["dbItem"]["star_gift"]>0 then local G=ArmStarGiftCell:new()G:setDataByTreasure(
a._arm.dbItem,a._arm.star_level,a._arm.progress_level)a._list_view:pushBackCustomItem(G)end end end local H=a._arm.dbItem.gold_gift
if(H and#H>0)then local I=ArmGoldAttrItemGift:new()I:setData(H,a._arm.gold_rank)a._list_view:pushBackCustomItem(I)end
local J=a._arm.dbItem.darkGold_gift if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_143)and J and#J>0)
then local K=ArmDarkGoldAttrItemGift:new()local L K:setData(J,a._arm.darkGold_rank,L)a._list_view:pushBackCustomItem(K)
end if ArmConst.isArm(a._arm["type"])then local M=a._arm.dbItem.purpleGold_gift if(g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_166)and M and#M>0)then local N=ArmPurpleGoldAttrItemGift:new()N:setData(M,a._arm.purpleGold_rank)
a._list_view:pushBackCustomItem(N)end elseif ArmConst.isTreasure(a._arm["type"])then local O=a._arm.route local P=a._arm.dbItem[
"purpleGold_gift"..O]if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_170)and P and#P>0)then local Q=
ArmPurpleGoldAttrItemGift:new()Q:setData(P,a._arm.purpleGold_rank)a._list_view:pushBackCustomItem(Q)end end if g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_185)and a._arm.dbItem.after_purpleGold and g.itemFactory:getRecord(a._arm.dbItem.after_purpleGold).colorGoldsuit_skill_id
then a:addSuperSuit()elseif g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_166)and a._arm.dbItem.after_purpleGold
and g.itemFactory:getRecord(a._arm.dbItem.after_purpleGold).purpleGoldsuit_base_id then a:addPurpleGoldSuit()end if a._arm:isTrayGoldMax()
and a._arm.dbItem.trayGold_union1 and#a._arm.dbItem.trayGold_union1>0 then local R=ArmJiBanPanel:new()local S=lang(
"jiban")if a._arm.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE then S=string.format("%s%s",lang("treasure"),S)elseif a._arm.tempItemType
==g.itemConsts.ITEM_TYPE_ARM then S=string.format("%s%s",lang("equip"),S)end R:setData(a._arm.dbItem.trayGold_union1,S)a._list_view:pushBackCustomItem(
R)elseif a._arm:isColorGoldMax()and a._arm.dbItem.colorGold_union1 and#a._arm.dbItem.colorGold_union1>0 then local T=
ArmJiBanPanel:new()local U=lang("jiban")if a._arm.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE then U=string.format(
"%s%s",lang("treasure"),U)elseif a._arm.tempItemType==g.itemConsts.ITEM_TYPE_ARM then U=string.format("%s%s",lang(
"equip"),U)end T:setData(a._arm.dbItem.colorGold_union1,U)a._list_view:pushBackCustomItem(T)elseif a._arm:isPurpleGoldMax()
and a._arm.dbItem.purpleGold_union1 and#a._arm.dbItem.purpleGold_union1>0 then local V=ArmJiBanPanel:new()local W=lang(
"jiban")if a._arm.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE then W=string.format("%s%s",lang("treasure"),W)elseif a._arm.tempItemType
==g.itemConsts.ITEM_TYPE_ARM then W=string.format("%s%s",lang("equip"),W)end V:setData(a._arm.dbItem.purpleGold_union1,W)
a._list_view:pushBackCustomItem(V)elseif a._arm:isDarkGoldMax()and a._arm.dbItem.darkGold_union and#a._arm.dbItem.darkGold_union
>0 then local X=ArmJiBanPanel:new()local Y=lang("jiban")if a._arm.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE then Y=
string.format("%s%s",lang("treasure"),Y)elseif a._arm.tempItemType==g.itemConsts.ITEM_TYPE_ARM then Y=string.format(
"%s%s",lang("equip"),Y)end X:setData(a._arm.dbItem.darkGold_union,Y)a._list_view:pushBackCustomItem(X)elseif#a._arm.dbItem.union_hero
>0 then local Z=ArmJiBanPanel:new()local aa=lang("jiban")if a._arm.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE then aa
=string.format("%s%s",lang("treasure"),aa)elseif a._arm.tempItemType==g.itemConsts.ITEM_TYPE_ARM then aa=string.format(
"%s%s",lang("equip"),aa)end Z:setData(a._arm.dbItem.union_hero,aa)a._list_view:pushBackCustomItem(Z)end if g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_144)and ArmConst.isArm(a._arm["type"])and a._arm.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_ORANGE
then local ab=ArmRuneInfoCell:new()ab:setData(a._arm)a._list_view:pushBackCustomItem(ab)if a._arm.formationPos then
local ac=ArmRuneSuitCell:new()ac:setData(a._arm,a._arm:getArmInfo())a._list_view:pushBackCustomItem(ac)end end local ad=
ArmDetailInfoCell:new()ad:setData(a._arm.dbItem.des or"")a._list_view:pushBackCustomItem(ad)end _B(_M,
"addPurpleGoldSuit",8293)function addSuperSuit(a)local b=g.itemFactory:getRecord(a._arm.dbItem.after_purpleGold or a._arm.dbItem.id)
local c={}local d=g.mainData.heroFormationData:getArmInfo(a._arm.formationPos)local e=b.purpleGoldsuit_skill_id local f=
b.purpleGoldsuit_base_id local h=g.baseJsonUI:new("UI_arm_purpleGold_skill")a._list_view:pushBackCustomItem(h)local i=g.databaseManager.suitReader:getRowById(
e)local j=i.lock_num for k,l in ipairs(j)do for m,n in ipairs(i["super_herogift"..k])do local o=
ArmPurpleGoldSuitTipsSkillItem:new()local p=d and d.superSuitSkillMap[l]and d.superSuitSkillMap[l][1]==e o:setData({
record=g.databaseManager.herogiftReader:getRowById(n),suitNum=l,isActivated=p==true})a._list_view:pushBackCustomItem(o)
end end e=b.colorGoldsuit_skill_id i=g.databaseManager.suitReader:getRowById(e)j=i.lock_num for q,r in ipairs(j)do for s,
t in ipairs(i["super_herogift"..q])do local u=ArmColorGoldSuitTipsSkillItem:new()local v=d and d.superSuitSkillMap[r]and
d.superSuitSkillMap[r][1]==e u:setData({record=g.databaseManager.herogiftReader:getRowById(t),suitNum=r,isActivated=v==
true})a._list_view:pushBackCustomItem(u)end end if a._arm:isColorGoldMax()then e=a._arm.dbItem.trayGoldsuit_skill_id i=g.databaseManager.suitReader:getRowById(
e)j=i.lock_num for w,x in ipairs(j)do for y,z in ipairs(i["super_herogift"..w])do local A=ArmTrayGoldSuitTipsSkillItem:new()
local B=d and d.superSuitSkillMap[x]and d.superSuitSkillMap[x][1]==e A:setData({record=g.databaseManager.herogiftReader:getRowById(
z),suitNum=x,isActivated=B==true})a._list_view:pushBackCustomItem(A)end end end if a._arm:isTrayGoldMax()then e=a._arm.dbItem.gildGoldsuit_skill_id
i=g.databaseManager.suitReader:getRowById(e)j=i.lock_num for C,D in ipairs(j)do for E,F in ipairs(i["super_herogift"..C])
do local G=ArmGildGoldSuitTipsSkillItem:new()local H=d and d.superSuitSkillMap[D]and d.superSuitSkillMap[D][1]==e G:setData({
record=g.databaseManager.herogiftReader:getRowById(F),suitNum=D,isActivated=H==true})a._list_view:pushBackCustomItem(G)
end end end local I=g.databaseManager.suitReader:getRowById(f)local J=I.lock_num local K={}for L,M in ipairs(J)do K[M]={
I["astAttr"..L],I["super_astAttr"..L]}end local N={}if d then for O=1,4 do local P=false for Q,R in pairs(d.superSuitAttrMap)
do if R[O]and R[O][1]==f then P=true break end end N[O]=P end end h=ArmPurpleGoldSuitTipsAttrItem:new()h:setDataInfo(K,N,
f)a._list_view:pushBackCustomItem(h)f=b.colorGoldsuit_base_id I=g.databaseManager.suitReader:getRowById(f)J=I.lock_num
local S={}for T,U in ipairs(J)do S[U]={I["astAttr"..T],I["super_astAttr"..T]}end local V={}if d then for W=1,4 do local
X=false for Y,Z in pairs(d.superSuitAttrMap)do if Z[W]and Z[W][1]==f then X=true break end end V[W]=X end end h=
ArmColorGoldSuitTipsAttrItem:new()h:setDataInfo(S,V,f)a._list_view:pushBackCustomItem(h)if a._arm:isColorGoldMax()then f
=a._arm.dbItem.trayGoldsuit_base_id I=g.databaseManager.suitReader:getRowById(f)J=I.lock_num local aa={}for ab,ac in
ipairs(J)do aa[ac]={I["astAttr"..ab],I["super_astAttr"..ab]}end local ad={}if d then for ae=1,4 do local af=false for ag,
ah in pairs(d.superSuitAttrMap)do if ah[ae]and ah[ae][1]==f then af=true break end end ad[ae]=af end end h=
ArmTrayGoldSuitTipsAttrItem:new()h:setDataInfo(aa,ad,f)a._list_view:pushBackCustomItem(h)end if a._arm:isTrayGoldMax()
then f=a._arm.dbItem.gildGoldsuit_base_id I=g.databaseManager.suitReader:getRowById(f)J=I.lock_num local ai={}for aj,ak
in ipairs(J)do ai[ak]={I["astAttr"..aj],I["super_astAttr"..aj]}end local al={}if d then for am=1,4 do local an=false for
ao,ap in pairs(d.superSuitAttrMap)do if ap[am]and ap[am][1]==f then an=true break end end al[am]=an end end h=
ArmGildGoldSuitTipsAttrItem:new()h:setDataInfo(ai,al,f)a._list_view:pushBackCustomItem(h)end end end)_R(
"game/modules/arm/component/ArmRunePreviewCell",function(...)module(...,_SU"BaseListViewCell",_PS)function ctor(a)super.ctor(
a)a._panel=g.baseJsonUI:new("UI_armAndTreasure_rune_arm_check_cell")a:addChild(a._panel)a:setSize(a._panel:getSize())a._imageIcon
=a._panel:getUIByName("Image_icon")a._panelAttrs=a._panel:getUIByName("Panel_attrs")a._imageAttrs=a._panel:getUIByName(
"Image_attr_bg")a.line1=a._panel:getUIByName("Image_line_left")a.line2=a._panel:getUIByName("Image_line_right")a._panel:addEvent({
Image_icon=function()sendNotification(g.noteConst.NOTE_RUNE_PREVIEW_SELECT,a._index)end})a._panel:addTouchBeginSoundMap({
Image_icon=g.soundConst.SOUND_UI_NORMAL_CLICK})a._panelAttrs:removeAllChildrenWithCleanup(true)end function setData(a,b,
c)super.setData(a,b,c)a.record=b.record a.armInfo=b.armInfo a._index=c a:_update()a:setChosen(c==b.id)print(c,"=",b.id)a.line2:setVisible(
c~=b.maxId)a.line1:setVisible(c~=1)end function setLit(a,b)if b then g.util:shader(a._imageIcon,0,true)else g.util:shader(
a._imageIcon,1,true)end end function setChosen(a,b)a._imageAttrs:setVisible(b)a._panelAttrs:setVisible(b)end function
_update(a)local b=g.databaseManager.runeArmReader:getRowById(a._index)a._imageIcon:loadTexture(g.resPathConst.Icon..b.rune_icon
..".png")a._panelAttrs:removeAllChildrenWithCleanup(true)local c=a._panelAttrs:getSize().height for d,e in ipairs(a.record.rune_suit_num)
do local f=a.armInfo and a.armInfo.runeSuitMap2[e]or 0 local h="<>"..e..lang("translate_2488")for i,j in ipairs(a.record[
"rune_suit"..e])do if i>1 and i%2==1 then local k=f==a._index and"52f91e"or"ffffff"h=string.format(
"<tp=1,c=%s,fs=18,>%s@|",k,h)local l,m=g.richTextUtil:hypertextToTable(h)local n=g.richTextUtil:createRichTextFromTable(
l,CCSize(244,0),m)n:setAnchorPoint(ccp(0,0))a._panelAttrs:addChild(n)n:setPosition(ccp(0,c-7))c=c-n:getTextHeight()h=
"<>"end h=h..g.databaseManager.affixReader:getRowById(j[1])["display_name"]..":"..g.databaseManager.affixReader:getShowValue(
j[1],j[2])if i~=#a.record["rune_suit"..e]and i%2~=0 then h=h.." "end end local o=f==a._index and"52f91e"or"ffffff"h=
string.format("<tp=1,c=%s,fs=18,>%s@|",o,h)local p,q=g.richTextUtil:hypertextToTable(h)local r=g.richTextUtil:createRichTextFromTable(
p,CCSize(244,0),q)r:setAnchorPoint(ccp(0,0))a._panelAttrs:addChild(r)r:setPosition(ccp(0,c-7))c=c-r:getTextHeight()end a._imageAttrs:setVisible(
false)a._panelAttrs:setVisible(false)local s=a.record.rune_suit_num[#a.record.rune_suit_num]local t=false if a.armInfo
then for u=2,4 do if a.armInfo.runeSuitMap2 and a.armInfo.runeSuitMap2[u]==a._index then t=true end end end a:setLit(t)
if a._index%2==1 then a._imageIcon:setPosition(ccp(130,230))a.line1:setPositionY(295)a.line2:setPositionY(295)a.line1:setRotation(
math.asin(0.5)*180/math.pi)a.line2:setRotation(-math.asin(0.5)*180/math.pi)else a._imageIcon:setPosition(ccp(130,360))a.line1:setPositionY(
295)a.line2:setPositionY(295)a.line1:setRotation(-math.asin(0.5)*180/math.pi)a.line2:setRotation(math.asin(0.5)*180/math.pi)
end end end)_R("game/modules/arm/component/ArmRunePreviewPanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ArmRunePreviewCell=_RM"arm.component.ArmRunePreviewCell"
function ctor(a,b,c)super.ctor(a,b,c)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=
true end return end a:initLayout()a.index=c.index a.armInfo=c.armInfo a:_initData()a:setOutSideClose(true)
regNotification(g.noteConst.NOTE_RUNE_PREVIEW_SELECT,a.onCellSelect,a)end function getName(a)return g.panelNameConst.armRunePreviewPanel
end function initLayout(a)a._panel=g.baseJsonUI:new("UI_armAndTreasure_rune_arm_check")a:addWidget(a._panel)a._listView=
a._panel:getUIByName("ListView_rune_arm_check")a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(
a._listView,nil,260,0,1,430,0)a._listViewAdapter:regCellCreater(a._cellCreater,a)end function onCellSelect(a,b)if a.index
then local c=a._listViewAdapter._datas[a.index]c.id=b.data if a._listViewAdapter:getCellByIndex(a.index)then a._listViewAdapter:getCellByIndex(
a.index):setChosen(false)end end local d=a._listViewAdapter._datas[b.data]d.id=b.data a._listViewAdapter:getCellByIndex(
b.data):setChosen(true)a.index=b.data end function _cellCreater(a)local b=a._listViewAdapter:getCellByCellTypeFromPool(
"ArmRunePreviewCell")if b~=nil then return b end b=ArmRunePreviewCell:new()b:setCellType("ArmRunePreviewCell")return b
end function _initData(a)local b=g.databaseManager.runeArmSuitReader local c=b:getAllIds()local d={}for e,f in ipairs(c)
do table.insert(d,{id=a.index,armInfo=a.armInfo,record=b:getRowById(f),maxId=#c})end a._listViewAdapter:resetData(d)a._listViewAdapter:selectedIndex(
a.index)end function dispose(a)removeNotification(g.noteConst.NOTE_RUNE_PREVIEW_SELECT,a)super.dispose(a)end end)_R(
"game/modules/arm/component/ArmRuneUIAdapter",function(...)module(...,seeall("lib.Class"),_PS)ArmProxy=_RM"arm.ArmProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ArmAttCell=_RM"arm.component.ArmAttCell"BaseItemIcon=_RS
"itemIcon.BaseItemIcon"FormationTipUtil=_RM"heroFormation.FormationTipUtil"UIEffectUtil=_RU"UIEffectUtil"BaseItemIcon=
_RS"itemIcon.BaseItemIcon"function addNoter(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.updateUI,a)end _B(_M,
"removeNoter",841)function dispose(a)a._arm=nil a._proxy=nil a._multimes_times=nil a._is_play_effect=nil a._cur_click_tag
=nil if a._list_adapter then a._list_adapter:dispose()end a._list_adapter=nil a._chui_zi_is_speed=nil a:removeNoter()a.panel:removeFromParentAndCleanup(
true)removeNotification(g.noteConst.NOTE_RUNE_ARM_RESET,a)end function ctor(a)a._proxy=ArmProxy:ins()a:addNoter()a._multimes_times
=5 a._cur_click_tag=0 a:initLayout()a:initCostIcons()regNotification(g.noteConst.NOTE_RUNE_ARM_RESET,a.onRuneReset,a)end
function onRuneReset(a)a:updateUI()a.armExtMainPanel:updateArm()end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_armAndTreasure_rune_arm")a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.imageIconNow
=a.panel:getUIByName("Image_rune_now")a.imageIconNext=a.panel:getUIByName("Image_rune_next")a.imageCost1=a.panel:getUIByName(
"Image_cost1")a.imageCost2=a.panel:getUIByName("Image_cost2")a.panelSuit=a.panel:getUIByName("Panel_rune_suit")a.labelAttrDes1
=a.panel:getUIByName("Label_attr_title")a.labelAttrVal1=a.panel:getUIByName("Label_attr_now")a.labelAttrDes2=a.panel:getUIByName(
"Label_attr_next")a.labelAttrVal2=a.panel:getUIByName("Label_attr_add")a.imageIconNow:setTouchEnabled(true)a.imageIconNext:setTouchEnabled(
true)end function setArm(a,b)a._arm=b a:updateUI()end _B(_M,"addArm",8056,"removeArm",4533,"setAttr",7439)function
onReinforceOk(a,b)local c=b["data"]local d=c["arm"]local e=c["up_level"]a._arm=d a._cur_click_tag=a._cur_click_tag+1 a._proxy:setIsArmUpdate(
true)local f=function(b)a.btn_one_time:setTouchEnabled(true)if a.armExtMainPanel then local c=function()local c=function()
a._is_play_effect=nil a.armExtMainPanel:setIsPlayEffect()end a.armExtMainPanel:playShowGiftAndMaster(e,b,a._cur_click_tag,
c)end local f=d:getReinforceAdd(e)a.armExtMainPanel:playStrengthSucessEffect(e,f,c)end a:addArm()end local h=function(b,
c)AudioEngine.playEffectByID(g.soundConst.SOUND_TX_ARM_STRENGTH)local d=CCArmature:create("zhuangbeiQH_1")d:setPosition(
ccp(310,300))a.panel:addNode(d,2)local e=d:getAnimation()e:setSpeedScale(3.0)e:playWithIndex(0)e:setMovementEventCallFunc(function(a,e,g)d:removeFromParentAndCleanup(
true)if c<=0 then f(b)end end)if a.armExtMainPanel then local h=function()g.util:performWithDelay(a.panel,function()a.armExtMainPanel:playArmFloatEffect()
end,0.2)end a.armExtMainPanel:playArmShakeEffect(h)end end local i=a._cur_click_tag a._chui_zi_is_speed=false if e>2
then a._chui_zi_is_speed=true end a:playChuiZiEffect(h,i,e)if a.armExtMainPanel then a.armExtMainPanel:setIsPlayEffect(
true)end end _B(_M,"playChuiZiEffect",8285)function onStrengthBtnHandler(a)a._proxy:sendRuneUpRequest(a._arm,true,
function()a:updateUI()end)end function initCostIcons(a)a.iconCost1=BaseItemIcon:new()a.iconCost2=BaseItemIcon:new()a.imageCost1:addChild(
a.iconCost1)a.imageCost1:addChild(a.iconCost2)a.iconCost1:setAnchorPoint(ccp(0.5,0.5))a.iconCost2:setAnchorPoint(ccp(0.5,
0.5))end function updateUI(a)local b if a._arm.runeId<=0 then b=1 a.labelAttrDes1:setText("")a.labelAttrVal1:setText(
lang("ui_2017"))a.nowLevel=1 a.panelSuit:setVisible(false)a.imageIconNow:loadTexture(g.resPathConst.Icon..g.databaseManager.runeArmReader:getRowById(
1).rune_icon..".png")g.util:shader(a.imageIconNow,1,true)else local c=g.databaseManager.runeArmReader:getRowById(a._arm.runeId)
local d=c["rune_attr_"..a._arm.type][1][1]a.labelAttrDes1:setText(g.databaseManager.affixReader:getRowById(d)[
"display_name"]..":")a.labelAttrVal1:setText(g.databaseManager.affixReader:getShowValue(d,c["rune_attr_"..a._arm.type][1][
2]))b=c.rune_after a.nowLevel=a._arm.runeId a:updateSuitDes(g.databaseManager.runeArmSuitReader:getRowById(a._arm.runeId))
a.imageIconNow:loadTexture(g.resPathConst.Icon..c.rune_icon..".png")g.util:shader(a.imageIconNow,0,true)end if b then
local e=g.databaseManager.runeArmReader:getRowById(b)local f=e["rune_attr_"..a._arm.type][1][1]a.labelAttrDes2:setText(g.databaseManager.affixReader:getRowById(
f)["display_name"]..":")a.labelAttrVal2:setText(g.databaseManager.affixReader:getShowValue(f,e["rune_attr_"..a._arm.type][
1][2]))a.costs=e.rune_cost_item local h=e.rune_cost_num if a.costs[1]then a.iconCost1:setTemplateId(a.costs[1],100)local
i=g.mainData.bagData:getNumByTempId(a.costs[1])a.imageCost1:setVisible(true)a.iconCost1.lblIconNum:setText(i.."/"..h[1])
a.iconCost1.lblIconNum:setVisible(true)if h[1]<=i then a.iconCost1.lblIconNum:setColor(ccc3(255,255,255))else a.iconCost1.lblIconNum:setColor(
ccc3(255,0,0))end else a.imageCost1:setVisible(false)end if a.costs[2]then a.iconCost2:setTemplateId(a.costs[2],100)
local j=g.mainData.bagData:getNumByTempId(a.costs[2])a.imageCost2:setVisible(true)a.iconCost2.lblIconNum:setText(j.."/"
..h[2])a.iconCost2.lblIconNum:setVisible(true)if h[2]<=j then a.iconCost2.lblIconNum:setColor(ccc3(255,255,255))else a.iconCost2.lblIconNum:setColor(
ccc3(255,0,0))end else a.imageCost2:setVisible(false)end a.nextLevel=b a.imageIconNext:loadTexture(g.resPathConst.Icon..
e.rune_icon..".png")else a.labelAttrDes2:setText("Max")a.labelAttrVal2:setText("")a.imageCost1:setVisible(false)a.imageCost2:setVisible(
false)a.nextLevel=a._arm.runeId a.imageIconNext:loadTexture(g.resPathConst.Icon..g.databaseManager.runeArmReader:getRowById(
a.nextLevel).rune_icon..".png")end end function updateSuitDes(a,b)a.panelSuit:removeAllChildrenWithCleanup(true)a.panelSuit:setVisible(
true)local c=a.panelSuit:getSize().height desc=string.format("<tp=1,c=%s,fs=24,>%s@|","ffffff",b.rune_suit_name..":")
local d,e=g.richTextUtil:hypertextToTable(desc)local f=g.richTextUtil:createRichTextFromTable(d,CCSize(180,0),e)f:setAnchorPoint(
ccp(0,0))a.panelSuit:addChild(f)f:setPosition(ccp(0,c-7))c=c-f:getTextHeight()for h,i in ipairs(b.rune_suit_num)do local
j="<>"..i..lang("translate_2488")for k,l in ipairs(b["rune_suit"..i])do j=j..g.databaseManager.affixReader:getRowById(l[
1])["display_name"]..":"..g.databaseManager.affixReader:getShowValue(l[1],l[2])if k~=#b["rune_suit"..i]then j=j.." "end
end local m if a._arm.formationPos then m=a._arm:getArmInfo().runeSuitMap2[i]end local n=m==a._arm.runeId and"52f91e"or
"ffffff"j=string.format("<tp=1,c=%s,fs=18,>%s@|",n,j)local o,p=g.richTextUtil:hypertextToTable(j)local q=g.richTextUtil:createRichTextFromTable(
o,CCSize(360,0),p)q:setAnchorPoint(ccp(0,0))a.panelSuit:addChild(q)q:setPosition(ccp(30,c-7))c=c-q:getTextHeight()end
end function createEventTable(a)local b={}b["Button_strength"]=function()a:onStrengthBtnHandler()end b["Image_cost1"]=
function()g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a.costs[1]})end b["Image_cost2"]=
function()g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a.costs[2]})end b["Image_rune_now"]=
function()g.moduleManager.open(g.panelNameConst.armRunePreviewPanel,{index=a.nowLevel,armInfo=a._arm:getArmInfo()})end b[
"Image_rune_next"]=function()g.moduleManager.open(g.panelNameConst.armRunePreviewPanel,{index=a.nextLevel,armInfo=a._arm:getArmInfo()})
end return b end function createTabSound(a)local b={}b["Button_strength"]=g.soundConst.SOUND_UI_NORMAL_CLICK b[
"Image_cost1"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Image_cost2"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Image_rune_now"]
=g.soundConst.SOUND_UI_NORMAL_CLICK b["Image_rune_next"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end end)_R(
"game/modules/arm/component/ArmStrengthUIAdapter",function(...)module(...,seeall("lib.Class"),_PS)ArmProxy=_RM
"arm.ArmProxy"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ArmAttCell=_RM"arm.component.ArmAttCell"
BaseItemIcon=_RS"itemIcon.BaseItemIcon"FormationTipUtil=_RM"heroFormation.FormationTipUtil"UIEffectUtil=_RU
"UIEffectUtil"function addNoter(a)regNotification(g.noteConst.ARM_REINFORCE_OK,a.onReinforceOk,a)end function
removeNoter(a)removeNotification(g.noteConst.ARM_REINFORCE_OK,a)end function dispose(a)a._arm=nil a._proxy=nil a._multimes_times
=nil a._is_play_effect=nil a._cur_click_tag=nil if a._list_adapter then a._list_adapter:dispose()end a._list_adapter=nil
a._chui_zi_is_speed=nil a:removeNoter()a.panel:removeFromParentAndCleanup(true)g.guideManager:unregister(a)end function
ctor(a)a._proxy=ArmProxy:ins()a:addNoter()a._multimes_times=5 a._cur_click_tag=0 a:initLayout()end function initLayout(a)
a.panel=g.baseJsonUI:new("UI_armAndTreasure_strength")a.panel:addEvent(a:createEventTable())local b=a.panel:getUIByName(
"Label_level_name")b:setText(lang("strength_level")..":")a.panel:getUIByName("Label_cost_name"):setText(lang("spend")..
":")a._btn_multile_times=a.panel:getUIByName("Button_multile_times")a._btn_multile_times:setTitleText(string.format(lang(
"strength_multile_times"),a._multimes_times))a._btn_multile_times:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.btn_one_time
=a.panel:getUIByName("Button_one_times")a.btn_one_time:setTitleText(lang("strength"))a.btn_one_time:enableTitleStroke(
ccc3(0x5c,0x33,0x20),1,true)a._lb_level=a.panel:getUIByName("Label_level")a._lb_next_level=a.panel:getUIByName(
"Label_next_level")a._lb_cost=a.panel:getUIByName("Label_cost")a._img_cost_icon=a.panel:getUIByName("Image_cost")a._list_view
=a.panel:getUIByName("ListView_att")a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(a._list_view,
ArmAttCell,45,5,1,260,0)a._img_arrow=a.panel:getUIByName("Image_point")a.panel:addTouchBeginSoundMap(a:createTabSound())
a._img_gift=a.panel:getUIByName("Image_talent")a._lb_arm_gift=a.panel:getUIByName("Label_talent")end function setArm(a,b)
a._arm=b a:addArm()UIEffectUtil:delayDoCallback(a.panel,5/60,function()g.guideManager:register(a)end)end _B(_M,"addArm",
8056,"removeArm",4533,"setAttr",7439)function onReinforceOk(a,b)local c=b["data"]local d=c["arm"]local e=c["up_level"]a._arm
=d a._cur_click_tag=a._cur_click_tag+1 a._proxy:setIsArmUpdate(true)local f=function(b)a:nextGuide()a.btn_one_time:setTouchEnabled(
true)if a.armExtMainPanel then local c=function()local c=function()a._is_play_effect=nil a.armExtMainPanel:setIsPlayEffect()
end a.armExtMainPanel:playShowGiftAndMaster(e,b,a._cur_click_tag,c)end local f=d:getReinforceAdd(e)a.armExtMainPanel:playStrengthSucessEffect(
e,f,c)end a:addArm()end local h=function(b,c)AudioEngine.playEffectByID(g.soundConst.SOUND_TX_ARM_STRENGTH)local d=
CCArmature:create("zhuangbeiQH_1")d:setPosition(ccp(310,300))a.panel:addNode(d,2)local e=d:getAnimation()e:setSpeedScale(3.0)e:playWithIndex(
0)e:setMovementEventCallFunc(function(a,e,g)d:removeFromParentAndCleanup(true)if c<=0 then f(b)end end)if a.armExtMainPanel
then local h=function()g.util:performWithDelay(a.panel,function()a.armExtMainPanel:playArmFloatEffect()end,0.2)end a.armExtMainPanel:playArmShakeEffect(
h)end end local i=a._cur_click_tag a._chui_zi_is_speed=false if e>2 then a._chui_zi_is_speed=true end a:playChuiZiEffect(
h,i,e)if a.armExtMainPanel then a.armExtMainPanel:setIsPlayEffect(true)end end _B(_M,"playChuiZiEffect",8285)function
onStrengthBtnHandler(a)if g.guideManager:getCurStepName()=="ArmStrengthUIAdapter"then a.btn_one_time:setTouchEnabled(
false)end if a._is_play_effect then return end a._proxy:sendReinforceRequest(a._arm)end function onAutoBtnHandler(a)if a._is_play_effect
then return end a:_nextGuideStep()a._proxy:sendMultiTimesReinforceRequest(a._arm)end function createEventTable(a)local b
={}b["Button_one_times"]=function()a:onStrengthBtnHandler()end b["Button_multile_times"]=function()a:onAutoBtnHandler()
end return b end _B(_M,"createTabSound",3368)function getGuideBtn(a)return a._btn_multile_times end _B(_M,
"_nextGuideStep",1772)function checkCanStrength_guide(a)return a._proxy:checkCanReinforce(a._arm)end _B(_M,"regNextStep",
561)function getGuideName(a)return"ArmStrengthUIAdapter"end _B(_M,"nextGuide",833)function guideProcess(a,b)a._guideDto=
b local function c()a:nextGuide()end if b.subFlag==2 or b.subFlag==3 then if tonumber(a._arm["reinforce_level"])<10 then
local d=nil if b.subFlag==2 then d=a.btn_one_time else d=a._btn_multile_times end a:_guideLogic(d)else g.guideManager:jump(
a._guideDto)end elseif b.subFlag==1 then local e=a._backBtn a:_guideLogic(e)end end _B(_M,"_guideLogic",7382,
"guideClear",108)end)_R("game/modules/arm/component/ArmUnlockGiftOkPanel",function(...)module(...,_SM
"arm.component.AwakeArmAdvanceOkPanel",_PS)BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"ArmConst=_RC"ArmConst"arm=nil
_type=nil _call_back=nil _gift_id=nil function dispose(a)super.dispose(a)a.arm=nil a._type=nil a._call_back=nil end
function parseArgs(a,b)a.arm=b["arm"]a._type=b["type"]a.arm_type=a.arm["type"]a._call_back=b["call_back"]a._gift_id=b[
"gift_id"]a._up_level=math.max(b["up_level"]or 1,1)end function updateValue(a)local b,c,d=g.qualityColourConst.getColourByQualityId(
a.arm["dbItem"]["quality"])a.labelName1:setColor(ccc3(b,c,d))a.labelName2:setColor(ccc3(b,c,d))local e=0 local f=false
local h=false if ArmConst.isArm(a.arm_type)then f=true elseif ArmConst.isTreasure(a.arm_type)then h=true end local i=""
local j=""local k=nil if ArmConst.OP_STRENGTH==a._type then e=a.arm["reinforce_level"]i=lang("strength")j="attrMap"k=
"public_word_qianghua"elseif ArmConst.OP_PROGRESS==a._type then e=a.arm["progress_level"]i=lang("advance")j=
"progress_attrMap"k="public_word_jinglian"end a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,
k))if a._gift_id then a.haveGift=true local l=g.databaseManager.herogiftReader:getRowById(a._gift_id)a.label_unlock:setText(
l["name"])a.label_des:setText(" ")a.des=l["des"]or"des"else a.label_unlock:setText(" ")a.label_des:setText(" ")end a.labelName1:setText(
string.format("%s+%s",i,e-a._up_level))a.labelName2:setText(string.format("%s+%s",i,e))local m=a:getNeedData(a.arm[j],e)
or{}a.attr_add={}for n=1,4 do local o=a[string.format("label_attrName%s",n)]local p=a[string.format("label_attrBefore%s",
n)]local q=a[string.format("label_attrAfter%s",n)]local r=a[string.format("label_num%s",n)]local s=a[string.format(
"image_point%s",n)]local t=a[string.format("image_add%s",n)]local u=m[n]if(u)then local v=u["att_before"]local w=g.databaseManager.affixReader:getAffixNameById(
u["att_name"])o:setText(w)p:setText(v or"0")q:setText(u["att_num"])r:setText("0")if type(u["add_value"])=="number"then a.attr_add[
n]=u["add_value"]else r:setText(u["add_value"])end else o:setVisible(false)p:setVisible(false)q:setVisible(false)r:setVisible(
false)s:setVisible(false)t:setVisible(false)end end end function getNeedData(a,b)if not b then return end local c={}for
d,e in ipairs(b)do if e and"table"==type(e)then local f={}f["att_name"]=e[1]f["att_num"]=g.databaseManager.affixReader:getShowValue(
e[1],e[2])local h=e[3]if h then local i=(h-e[2])*a._up_level f["add_value"]=g.databaseManager.affixReader:getShowValue(e[
1],i)local j=e[2]-i f["att_before"]=g.databaseManager.affixReader:getShowValue(e[1],j)end table.insert(c,f)end end
return c end function addArmature(a)local b=a:_creatImage()b:setPosition(ccp(160,120))a.panel_hero:addChild(b)b:setVisible(
false)local c=function()b:setVisible(true)b:setScale(0.4)end local d=function()b:setVisible(false)a.armature:setVisible(
true)end local e=CCArray:create()e:addObject(CCDelayTime:create(0.35))e:addObject(CCCallFunc:create(c))e:addObject(
CCScaleTo:create(0.05,1))e:addObject(CCScaleTo:create(0.25,1.3))e:addObject(CCScaleTo:create(0.05,0.4))e:addObject(
CCCallFunc:create(d))b:runAction(CCSequence:create(e))end function _creatImage(a)local b=BaseItemBigIcon:new()b:setItemInfo(
a.arm)if b.icon then b.icon:setScale(0.8)end return b end _B(_M,"close",2269,"playFcTip",2)function getName(a)return g.panelNameConst.armUnlockGiftOkPanel
end end)_R("game/modules/arm/component/ArmWashItemCell",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"createInstance",
239,"ctor",2055)function _initLayout(a)a.panel=g.baseJsonUI:new("UI_armAndTreasure_washItem")a.lb_name=a.panel:getUIByName(
"Label_name")a.lb_value=a.panel:getUIByName("Label_value")a.lb_star=a.panel:getUIByName("Label_star")a:addChild(a.panel)
a:setSize(a.panel:getSize())end function setCellInfo(a,b,c)local d=b["star"]local e=b["name"]local f=a:getAttrValue(b)a.lb_name:setText(
e)a.lb_value:setText(string.format("+%s",f))a.lb_star:setText(string.format("%s",d))if c then a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
b["quality"])))a.lb_value:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b["quality"])))a.lb_star:setColor(ccc3(
g.qualityColourConst.getColourByQualityId(b["quality"])))else a.lb_name:setColor(ccc3(0xc8,0xc8,0xc8))a.lb_value:setColor(
ccc3(0xc8,0xc8,0xc8))a.lb_star:setColor(ccc3(0xc8,0xc8,0xc8))end end _B(_M,"getAttrValue",5425,"dispose",224)end)_R(
"game/modules/arm/component/ArmWashNoteCell",function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M,"ctor",5266)
function setData(a,b,c)super.setData(a,b,c)a._data=b a.lb_word:setText(a._data)end _B(_M,"setSelected",2,
"cancelSelected",2,"dispose",2)end)_R("game/modules/arm/component/ArmWashNotePanel",function(...)module(...,_SU
"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ArmWashNoteCell=_RM
"arm.component.ArmWashNoteCell"function ctor(a,b,c)super.ctor(a,b)if type(c)~="table"then if a.abortCtor then a:abortCtor()
else a._closedDuringCtor=true end return end a._data=c.data a:_init()end _B(_M,"_init",805)function _initLayout(a)a.panel
=g.baseJsonUI:new("UI_armAndTreasure_explain")a.lb_title=a.panel:getUIByName("Label_tGmdj")a.listview=a.panel:getUIByName(
"ListView_show")a:addWidget(a.panel)a:setOutSideClose(true)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(
a.listview,ArmWashNoteCell,30,0,4,160,0)end _B(_M,"_setLayout",781,"dispose",2803)function getName(a)return g.panelNameConst.armWashNotePanel
end end)_R("game/modules/arm/component/ArmWashResultPanel",function()return function(...)module(...,seeall(
"ui.BasePanel"),package.seeall)ArmProxy=require("game.modules.arm.ArmProxy")function dispose(self)self._proxy=nil self._data
=nil super.dispose(self)end function ctor(self,options,args)super.ctor(self)if not args then if self.abortCtor then self:abortCtor()
else self._closedDuringCtor=true end return end self._proxy=ArmProxy:ins()self._data=args self:dataReady()end function
dataReady(self)self:initLayout()self:updateLayout()self:setOutSideClose(true)end function initLayout(self)self._panel=g.baseJsonUI:new(
"UI_armAndTreasure_autowash_result")self:addWidget(self._panel)local array={"Label_desc2","Label_desc4","Label_desc5",
"Label_cost1","Label_cost2","Label_attr","Label_name","Label_star"}for _,name in pairs(array)do local lb_des=self._panel:getUIByName(
name)g.util.addLabelStroke(lb_des)end self._lb_wash_times=self._panel:getUIByName("Label_desc4")self._img_cost_1=self._panel:getUIByName(
"Image_cost1")self._img_cost_2=self._panel:getUIByName("Image_cost2")self._lb_cost_1=self._panel:getUIByName(
"Label_cost1")self._lb_cost_2=self._panel:getUIByName("Label_cost2")self._lb_attr=self._panel:getUIByName("Label_name")
self._lb_star=self._panel:getUIByName("Label_star")end function updateLayout(self)local wash_num=self._data.washNum self._lb_wash_times:setText(
wash_num..lang("translate_440"))local id=self._data.lastWashId local db_reader=g.databaseManager.armWashReader:getRowById(
id)local value=""if#db_reader["attr"]>0 then value=g.databaseManager.affixReader:getShowValue(db_reader["attr"][1][1],
db_reader["attr"][1][2])elseif#db_reader["per_attr"]>0 then value=string.format("%s%%",db_reader["per_attr"][1][2]/100)
end local str=string.format("%s + %s",db_reader["name"],value)self._lb_attr:setText(str)local starNum=db_reader["star"]
self._lb_star:setText(starNum)local color=ccc3(g.qualityColourConst.getColourByQualityId(db_reader["quality"]))self._lb_star:setColor(
color)self._lb_attr:setColor(color)local cost=self._data["cost"]local img_array={self._img_cost_1,self._img_cost_2}local
label_array={self._lb_cost_1,self._lb_cost_2}local length=2 local index=1 for type,info in pairs(cost)do local cost_type
=tonumber(type)for key,value in pairs(info)do if index<=length then local label=label_array[index]local img=img_array[
index]img:setVisible(true)if cost_type==g.priceTypeConst.ITEM then local item_id=tonumber(key)local path=require(
"game.struct.itemIcon.BaseItemIcon").resolveSmallIconPath(item_id)if type(path)=="string"and path~=""then img:loadTexture(
path)end else img:loadTexture(g.priceIconFactory:getPriceIconPath(cost_type))end label:setText(value)index=index+1 end
end end if index<=length then for i=index,length do local label=label_array[index]local img=img_array[index]img:setVisible(
false)label:setText(" ")end end end function clickOutSideHandler(self)self:close()end function createEventTable(self)
local t={}return t end function createTabSound(self)local t={}return t end function getName(self)return g.panelNameConst.armWashResultPanel
end end end,true)_R("game/modules/arm/component/ArmWashTipsPanel",function(...)module(...,_SU"BasePanel",_PS)ArmProxy=
_RM"arm.ArmProxy"COST_ITEM=1 COST_GOLD=2 function dispose(a)a._proxy=nil a._sure_back=nil a._cancel_back=nil super.dispose(
a)end function ctor(a,b,c)super.ctor(a)a._proxy=ArmProxy:ins()c=c or{}a._sure_back=c["sure_call"]a._cancel_back=c[
"cancel_call"]a._cost_type=c["cost_type"]or COST_ITEM a:dataReady()end _B(_M,"dataReady",979)function initLayout(a)a._panel
=g.baseJsonUI:new("UI_armAndTreasure_autowash_des")a:addWidget(a._panel)a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(
a:createTabSound())a._img_choose_tag=a._panel:getUIByName("Image_choose")a._close_tag=a._proxy:getCloseAutoWashTipTag()a._img_choose_tag:setVisible(
a._close_tag)a._lb_tips=a._panel:getUIByName("Label_tips3")local b=""if a._cost_type==COST_ITEM then b=lang("ui_2034")
else b=lang("translate_1190")end a._lb_tips:setText(b)a._panel:getUIByName("Button_back"):enableTitleStroke(ccc3(0x82,
0x24,0x0f),1,true)a._panel:getUIByName("Button_use"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)end function
chooseHandler(a)a._close_tag=not a._close_tag a._img_choose_tag:setVisible(a._close_tag)end function clickOutSideHandler(
a)a:cancelHandler()end function sureHandler(a)a._proxy:setCloseAutoWashTipTag(a._close_tag)if a._sure_back then a._sure_back()
end a:close()end function cancelHandler(a)if a._cancel_back then a._cancel_back()end a:close()end function
createEventTable(a)local b={}b["Image_bg_choose"]=function()a:chooseHandler()end b["Button_back"]=function()a:cancelHandler()
end b["Button_use"]=function()a:sureHandler()end return b end function createTabSound(a)local b={}b["Image_bg_choose"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_use"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function getName(a)return g.panelNameConst.armWashTipsPanel end end)_R("game/modules/arm/component/ArmWashUIAdapter",
function()return function(...)module(...,seeall("lib.Class"),package.seeall)ArmProxy=require("game.modules.arm.ArmProxy")
ArmConst=require("game.consts.ArmConst")PetAdvanceStarView=require("game.modules.pet.component.PetAdvanceStarView")
ArmWashItemCell=require("game.modules.arm.component.ArmWashItemCell")COST_ITEM=1 COST_GOLD=2 function dispose(self)self._arm
=nil self._proxy=nil self.useType=nil self._first_cost_type=nil if hasNotification(g.noteConst.ARM_WASH_ATTR_CHANGE,self)
then removeNotification(g.noteConst.ARM_WASH_ATTR_CHANGE,self)end self:removeNoter()if not tolua.isnull(self.attr1)then
self.attr1:dispose()self.attr1=nil end if not tolua.isnull(self.attr2)then self.attr2:dispose()self.attr2=nil end self._select_auto_index
=nil self._select_cost_type=nil end function addNoter(self)if not hasNotification(g.noteConst.BAG_DATA_CHANGE,self)then
regNotification(g.noteConst.BAG_DATA_CHANGE,self.onBagChange,self)end end function removeNoter(self)if hasNotification(g.noteConst.BAG_DATA_CHANGE,
self)then removeNotification(g.noteConst.BAG_DATA_CHANGE,self)end end function ctor(self)self._proxy=ArmProxy:ins()self:addNoter()
if not hasNotification(g.noteConst.ARM_WASH_ATTR_CHANGE,self)then regNotification(g.noteConst.ARM_WASH_ATTR_CHANGE,self._setLayout,
self)end self:initLayout()end function initLayout(self)self.panel=g.baseJsonUI:new("UI_armAndTreasure_wash")self.panel:addEvent(
self:createEventTable())self.panel:addTouchBeginSoundMap(self:createTabSound())self.img_cost1=self.panel:getUIByName(
"Image_cost1")self.lb_cost1=self.panel:getUIByName("Label_cost1")self.img_cost2=self.panel:getUIByName("Image_cost2")
self.lb_cost2=self.panel:getUIByName("Label_cost2")self.bt_cancel=self.panel:getUIByName("Button_cancel")self.bt_wash=
self.panel:getUIByName("Button_wash")self.bt_replace=self.panel:getUIByName("Button_replace")self.lb_explain=self.panel:getUIByName(
"Label_explain")self.panel_attr1=self.panel:getUIByName("Panel_attr1")self.panel_attr2=self.panel:getUIByName(
"Panel_attr2")self.img_bg2=self.panel:getUIByName("Image_bg2")self.img_wash_on1=self.panel:getUIByName(
"Image_autowash_on1")self.img_wash_on2=self.panel:getUIByName("Image_autowash_on2")self.img_wash_on1:setVisible(false)
self.img_wash_on2:setVisible(false)self.img_cost_on1=self.panel:getUIByName("Image_dian1")self.img_cost_on2=self.panel:getUIByName(
"Image_dian2")self.img_cost_on1:setVisible(true)self.img_cost_on2:setVisible(false)self._select_auto_index=nil self._select_cost_type
=COST_ITEM self.attr1=ArmWashItemCell:new()self.attr2=ArmWashItemCell:new()self.panel_attr1:addChild(self.attr1)self.panel_attr2:addChild(
self.attr2)end function setArm(self,arm)self._arm=arm self:_setLayout()end function washUseRes(self)local res=self:getSpendRes()
local item_res_id=self:getSpendItemRes()local has_num=g.mainData.bagData:getNumByTempId(item_res_id)local path=require(
"game.struct.itemIcon.BaseItemIcon").resolveSmallIconPath(item_res_id)if has_num>0 then self._first_cost_type="item"if
type(path)=="string"and path~=""then self.img_cost1:loadTexture(path)end self.lb_cost1:setText(1)else self._first_cost_type
="money"self.img_cost1:loadTexture(g.priceIconFactory:getPriceIconPath(res[1][1]))self.lb_cost1:setText(res[1][3])end
local cost_gold=self:getSpendGold()self.img_cost2:loadTexture(g.priceIconFactory:getPriceIconPath(cost_gold[1][1]))self.lb_cost2:setText(
cost_gold[1][3])if self._select_cost_type==COST_ITEM then self.useType=self._first_cost_type else self.useType="money"
end end function onBagChange(self)self.bt_wash:setTouchEnabled(true)self:washUseRes()end function _setLayout(self)self.bt_cancel:setVisible(
true)self.bt_replace:setVisible(true)self.lb_explain:setVisible(true)self.panel_attr1:setVisible(true)self.panel_attr2:setVisible(
true)self:washUseRes()if self._arm.currentWashId==nil then self.bt_cancel:setVisible(false)self.bt_replace:setVisible(
false)self.panel_attr1:setVisible(false)else self.lb_explain:setVisible(false)self:addAttrPanel1()end if self._arm.refreshWashId
==nil then self.bt_cancel:setVisible(false)self.bt_replace:setVisible(false)self.panel_attr2:setVisible(false)else self.bt_cancel:setVisible(
true)self.bt_replace:setVisible(true)self:addAttrPanel2()end if self:checkCanWash()then if self._arm.refreshWashId==nil
then self.lb_explain:setVisible(true)self.lb_explain:setText(lang("zyl_9"))else self.lb_explain:setVisible(false)end
self.bt_wash:setTouchEnabled(true)g.util:shader(self.bt_wash,0)else self.lb_explain:setText(string.format(lang("zyl_10"),
g.databaseManager.armWashConfigReader:getLevelRequire()))self.bt_wash:setTouchEnabled(false)g.util:shader(self.bt_wash,1)
end end function checkCanWash(self)local requireProgress=g.databaseManager.armWashConfigReader:getLevelRequire()local
progress=self._arm.progress_level return progress>=requireProgress end function getAttrById(self,id,key)local _data={}
local washData=self:getWashDataById(id)if washData[key]then for _,attr in ipairs(washData[key])do table.insert(_data,
attr)end end return _data end function addAttrPanel1(self)self.attr1:setCellInfo(self:getWashDataById(self._arm.currentWashId),
self._arm:canWash())end function addAttrPanel2(self)self.attr2:setCellInfo(self:getWashDataById(self._arm.refreshWashId),
self._arm:canWash())end function getSpendRes(self)return g.databaseManager.armWashConfigReader:getWashUse()end function
getSpendItemRes(self)return g.databaseManager.armWashConfigReader:getWashItemUse()end function getSpendGold(self)return
g.databaseManager.armWashConfigReader:getWashGoldUse()end function getWashDataById(self,id)return g.databaseManager.armWashReader:getRowById(
id)end function _setButtonsStatus(self,bool)self.bt_cancel:setTouchEnabled(bool)self.bt_replace:setTouchEnabled(bool)
self.bt_wash:setTouchEnabled(bool)end function armWash(self)local can_wash=false local spend_res=nil if self._select_cost_type
==COST_ITEM then local item_res_id=self:getSpendItemRes()local has_num=g.mainData.bagData:getNumByTempId(item_res_id)
local res=self:getSpendRes()if has_num>0 or g.spendManager:checkIsEnoughByInfo(res[1][1],res[1][3],true)then can_wash=
true end spend_res=res elseif self._select_cost_type==COST_GOLD then local gold=self:getSpendGold()if g.spendManager:checkIsEnoughByInfo(
gold[1][1],gold[1][3],true)then can_wash=true end spend_res=gold end if can_wash then local cb=function(id)if self.useType
=="money"then g.spendManager:spendByInfo(spend_res[1][1],spend_res[1][3])end self._arm:addRefreshWashCost()self._arm:setRefreshWashId(
id)self:_setLayout()self.armExtMainPanel:setIsPlayEffect(true)self:_setButtonsStatus(false)self.armExtMainPanel:setWashButtons(
false)local name="zhuangbeixilianTX"g.uiEffectUtil:playArmature(name,name,ccp(0,0),1,self.img_bg2,nil,function()self.armExtMainPanel:setIsPlayEffect()
self:_setButtonsStatus(true)self.armExtMainPanel:setWashButtons(true)end)AudioEngine.playEffectByID(496)if g.openTest==
false then g.alertSuspend:showAlert(string.format(lang("shen_63"),self._arm.washNum))end end local autoCb=function(ret)
local cost=ret["cost"]or{}for index,info in pairs(cost)do local cost_type=tonumber(index)if cost_type~=g.priceTypeConst.ITEM
then for key,value in pairs(info)do g.spendManager:spendByInfo(cost_type,value)end end end local washNum=ret.washNum
self._arm.washNum=self._arm.washNum+washNum local id=ret.lastWashId self._arm:setRefreshWashId(id)self:_setLayout()self.armExtMainPanel:setIsPlayEffect(
true)self:_setButtonsStatus(false)self.armExtMainPanel:setWashButtons(false)local name="zhuangbeixilianTX"g.uiEffectUtil:playArmature(
name,name,ccp(0,0),1,self.img_bg2,nil,function()self.armExtMainPanel:setIsPlayEffect()self:_setButtonsStatus(true)self.armExtMainPanel:setWashButtons(
true)end)AudioEngine.playEffectByID(496)if g.openTest==false then g.alertSuspend:showAlert(string.format(lang("shen_63"),
self._arm.washNum))end g.moduleManager.open(g.panelNameConst.armWashResultPanel,ret)end local clickCall=function()if
self._select_auto_index then local sure_call=function()self._proxy:sendAutoWash(self._arm.id,self._select_auto_index,
self._select_cost_type,autoCb)end local cancel_call=function()self:_setButtonsStatus(true)end if self._proxy:getCloseAutoWashTipTag()
then sure_call()else local data={}data["sure_call"]=sure_call data["cancel_call"]=cancel_call data["cost_type"]=self._select_cost_type
g.moduleManager.open(g.panelNameConst.armWashTipsPanel,data)end else self._proxy:wash(self._arm.id,self._select_cost_type,
cb)end self:_setButtonsStatus(false)end if self._arm.refreshWashId then local washMindLevel=g.databaseManager.armWashConfigReader:getWashMindLevel()
local starNum=self:getWashDataById(self._arm.refreshWashId)["star"]if starNum>=washMindLevel then local data={cancelCb=
nil,sureCb=function()clickCall()end,tip1=string.format(lang("zyl_11"),starNum),tip2=nil,spendNum=0,title=lang("zyl_12"),
cancelBtnText=lang("zyl_13"),sureBtnText=lang("zyl_14")}g.moduleManager.open(g.panelNameConst.spendGoldPanel,data)else
clickCall()end else clickCall()end end end function armWashCancel(self)local cb=function()self._arm:setRefreshWashId(nil)
self:_setLayout()end self._proxy:washCancel(self._arm.id,cb)end function armWashConfirm(self)if self._arm.refreshWashId
==nil then return end local cb=function()self._arm:setCurrentWashId(self._arm.refreshWashId)self._arm.refreshWashId=nil
local finish_callback=function()local sucess_call_back=function()self.armExtMainPanel:setIsPlayEffect()self.armExtMainPanel:setWashButtons(
true)self:_setButtonsStatus(true)end local tip_data=self:getShowAttrData(self:getWashDataById(self._arm.currentWashId))
self.armExtMainPanel:playArmWashSucessEffect(0,tip_data,sucess_call_back,true)end self.armExtMainPanel:setIsPlayEffect(
true)self.armExtMainPanel:setWashButtons(false)self:_setButtonsStatus(false)local name="zhuangbeixilianTX_tihuan"g.uiEffectUtil:playArmature(
name,name,ccp(0,0),1,self.img_bg2,nil,finish_callback)g.uiEffectUtil:delayDoCallback(self.panel,1,function()AudioEngine.playEffectByID(
497)end)g.uiEffectUtil:delayDoCallback(self.panel,40,function()AudioEngine.playEffectByID(498)end)g.uiEffectUtil:delayDoCallback(
self.panel,70,function()self:_setLayout()AudioEngine.playEffectByID(499)end)end self._proxy:washConfirm(self._arm.id,cb)
end function getShowAttrData(self,washData)if#washData["attr"]>0 then return{string.format("%s + %s",washData["name"],g.databaseManager.affixReader:getShowValue(
washData["attr"][1][1],washData["attr"][1][2]))}end if#washData["per_attr"]>0 then return{string.format("%s + %s%%",
washData["name"],washData["per_attr"][1][2]/100)}end end function autoWashHandler(self,index)local img_array={self.img_wash_on1,
self.img_wash_on2}for _,img in pairs(img_array)do img:setVisible(false)end if self._select_auto_index and self._select_auto_index
==index then self._select_auto_index=nil else self._select_auto_index=index img_array[index-3]:setVisible(true)end end
function washCostHandler(self,index)local img_array={self.img_cost_on1,self.img_cost_on2}for _,img in pairs(img_array)do
img:setVisible(false)end self._select_cost_type=index img_array[index]:setVisible(true)if self._select_cost_type==
COST_ITEM then self.useType=self._first_cost_type else self.useType="money"end end function createEventTable(self)local
t={}t["Button_cancel"]=function()self:armWashCancel()end t["Button_wash"]=function()self:armWash()end t["Button_replace"]
=function()self:armWashConfirm()end t["Image_autowash_bg1"]=function()self:autoWashHandler(4)end t["Image_autowash_bg2"]
=function()self:autoWashHandler(5)end t["Panel_choose1"]=function()self:washCostHandler(1)end t["Panel_choose2"]=
function()self:washCostHandler(2)end return t end function createTabSound(self)local t={}t["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK
t["Button_wash"]=g.soundConst.SOUND_UI_NORMAL_CLICK t["Button_replace"]=g.soundConst.SOUND_UI_NORMAL_CLICK t[
"Image_autowash_bg1"]=g.soundConst.SOUND_UI_NORMAL_CLICK t["Image_autowash_bg2"]=g.soundConst.SOUND_UI_NORMAL_CLICK t[
"Panel_choose1"]=g.soundConst.SOUND_UI_NORMAL_CLICK t["Panel_choose2"]=g.soundConst.SOUND_UI_NORMAL_CLICK return t end
function _setMinMax(self,data,_map)for _,attr in ipairs(data)do if _map[attr[1]]==nil then _map[attr[1]]={["min"]=attr[2],[
"max"]=attr[2]}else if _map[attr[1]]["min"]>attr[2]then _map[attr[1]]["min"]=attr[2]end if _map[attr[1]]["max"]<attr[2]
then _map[attr[1]]["max"]=attr[2]end end end end end end,true)_R("game/modules/arm/component/AwakeAdvanceTip",function(
...)module(...,_SU"BasePanel",_PS)ArmProxy=_RM"arm.ArmProxy"function ctor(a,b,c)super.ctor(a,b,c)if type(c)~="table"then
if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.proxy=ArmProxy:ins()a.awake=c["awake"]a.item
=c["item"]a.num=c["num"]a.callback=c["callback"]a:initLayout()end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_armAndTreasure_Tips")a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a:addWidget(
a.panel)a.image_gou=a.panel:getUIByName("Image_gou")a.image_gou:setVisible(a.proxy.hide_awakeAdvanceTip)a.label_tip2=a.panel:getUIByName(
"Label_tips2")a.label_tip3=a.panel:getUIByName("Label_tips3")a.label_num=a.panel:getUIByName("Label_num")a.label_tip2:setText(
string.format(lang("arm_5"),a.item["name"],a.num))if(a.awake["universal_awake_id"][1][2]>1)then a.label_tip3:setVisible(
true)a.label_tip3:setText(string.format(lang("arm_6"),a.awake["universal_awake_id"][1][2]))a.label_num:setVisible(true)a.label_num:setText(
string.format("%s/%s",g.mainData.bagData:getNumByTempId(a.awake["universal_awake_id"][1][1]),a.num))else a.label_tip3:setVisible(
false)a.label_num:setVisible(false)end a:setOutSideClose(true)end _B(_M,"createEventTable",5459,"createTabSound",2278)
function onImage(a)AudioEngine.playEffectByID(65)a.proxy.hide_awakeAdvanceTip=not a.proxy.hide_awakeAdvanceTip a.image_gou:setVisible(
a.proxy.hide_awakeAdvanceTip)end function getName(a)return g.panelNameConst.awakeAdvanceTip end end)_R(
"game/modules/arm/component/AwakeAdvanceTip2",function(...)module(...,_SU"BasePanel",_PS)function ctor(a,b,c)super.ctor(
a,b,c)if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.args=c a:initLayout()
end function initLayout(a)a.panel=g.baseJsonUI:new("UI_armAndTreasure_Tips2")a.panel:addEvent(a:createEventTable())a:addWidget(
a.panel)a:setOutSideClose(true)a.label_num=a.panel:getUIByName("Label_num")a.label_num:setText(a.args[1].."/"..a.args[2])
a.label_tips2=a.panel:getUIByName("Label_tips2")a.label_tips2:setText(string.format(lang("arm_7"),a.args[2]))end
function createEventTable(a)local b={}b["Button_use"]=function()a:close()end return b end function getName(a)return g.panelNameConst.awakeAdvanceTip2
end end)_R("game/modules/arm/component/AwakeAdvanceUIAdapter",function(...)module(...,seeall"lib.Class",_PS)BaseItemSlot
=require"ui.slot.BaseItemSlot"ArmProxy=_RM"arm.ArmProxy"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"UIEffectUtil=
require"ui.UIEffectUtil"FormationTipUtil=_RM"heroFormation.FormationTipUtil"AttrCalculateUtil=_RM
"heroFormation.AttrCalculateUtil"baowujinglian_1="common/baowujinglian_1"baowujinglian_ui_1="common/baowujinglian_ui_1"
_B(_M,"ctor",5287)function setArm(a,b)a.arm=b a:update()end function initLayout(a)a.panel=g.baseJsonUI:new
"UI_armAndTreasure_awakeArm"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_level
=a.panel:getUIByName"Label_level"a.label_next_level=a.panel:getUIByName"Label_next_level"a.label_talent=a.panel:getUIByName
"Label_talent"a.image_frame1=a.panel:getUIByName"Image_frame1"a.image_frame2=a.panel:getUIByName"Image_frame2"a.label_name1
=a.panel:getUIByName"Label_name1"a.label_name2=a.panel:getUIByName"Label_name2"a.label_num1=a.panel:getUIByName
"Label_num1"a.label_num2=a.panel:getUIByName"Label_num2"a.label_cost=a.panel:getUIByName"Label_cost"a.label_attr_name1=a.panel:getUIByName
"Label_att_name1"a.label_attr_value1=a.panel:getUIByName"Label_att_value1"a.label_attr_add1=a.panel:getUIByName
"Label_att_add1"a.label_attr_name2=a.panel:getUIByName"Label_att_name2"a.label_attr_value2=a.panel:getUIByName
"Label_att_value2"a.label_attr_add2=a.panel:getUIByName"Label_att_add2"local pb=a.panel:getUIByName"Button_progress"pb:enableTitleStroke(
ccc3(0x82,0x3d,0x0f),1,true)if pb and pb.clone then local qb=pb:clone()local px,py=pb:getPosition()pb:setPosition(ccp(px-95,py))qb:setName("Button_quickProgress")qb:setPosition(ccp(px+95,py))qb:setTitleText("Tăng nhanh")qb:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)qb:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED then a:onQuickProgress()end end)pb:getParent():addChild(qb,10)a.btn_quickProgress=qb end for b=1,4 do a["label_attr_name"..b]=a.panel:getUIByName("Label_att_name"..b)a[
"label_attr_value"..b]=a.panel:getUIByName("Label_att_value"..b)a["label_attr_add"..b]=a.panel:getUIByName(
"Label_att_add"..b)end a.panel_talent=a.panel:getUIByName"Panel_talent"a.label_max=a.panel:getUIByName"Label_max"a.label_max:setVisible(
false)a.slot1=BaseItemSlot:new()a.slot1:regUi(a.image_frame1)a.slot2=BaseItemSlot:new()a.slot2:regUi(a.image_frame2)end
_B(_M,"updateMax",2708,"updateNormal",7555,"update",4854,"isProgressLimit",3601,"clearAttr",4162,"updateAttr",7482,
"updateCost",7812,"updateItemCost",7965,"updateLabelNum",7689)function createEventTable(a)local b={}b.Button_progress=
function()a:onButtonProgress()end b.Image_frame1=function()a:onTouchSlot(1)end b.Image_frame2=function()a:onTouchSlot(2)
end b.Button_shuoming=function()a:onButtonShuoming()end return b end function createTabSound(a)local b={}b.Button_progress
=2 b.Image_frame1=58 b.Image_frame2=58 b.Button_shuoming=58 return b end _B(_M,"regNote",3452,"removeNote",2375,
"onButtonShuoming",1417,"updateButtonChange",2,"onButtonChange",7694)function onQuickProgress(a)if a._quickAwake then return end if not a.arm or a:isProgressLimit()then return end a._quickAwake=true a._quickAwakeSteps=0 a._quickAwakeLastLv=a.arm.progress_level a:onButtonProgress()if a.arm.progress_level==a._quickAwakeLastLv and a.isBtnClickValid then a._quickAwake=false end end function onAdvanceOK(a)a:update()if a._quickAwake then a._quickAwakeSteps=(a._quickAwakeSteps or 0)+1 a.isBtnClickValid=true if not a:isProgressLimit()and a._quickAwakeSteps<50 and not tolua.isnull(a.panel)then local prev=a.arm.progress_level a:onButtonProgress()if a.arm.progress_level==prev and a.isBtnClickValid then a._quickAwake=false g.alertSuspend:showAlert("Đã tiến cấp nhanh +"..a._quickAwakeSteps.." bậc!")end return end a._quickAwake=false g.alertSuspend:showAlert("Đã tiến cấp nhanh +"..a._quickAwakeSteps.." bậc!")return end local b=a.arm:getAdvancedGift(
a.arm.progress_level)if b then g.moduleManager.open(g.panelNameConst.awakeArmAdvanceOk,{arm=a.arm,type=1})a.isBtnClickValid
=true elseif a.arm.progress_level==a.arm.dbItem.exclusive_level then g.moduleManager.open(g.panelNameConst.awakeArmAdvanceOk,{
arm=a.arm,type=2})a.isBtnClickValid=true else a:playBezier()end end function playBezier(a,b)a:playEffect(b)end _B(_M,
"playEffect",4556,"onTouchSlot",5334,"onBagChange",181,"dispose",2106,"onButtonProgress",8050)function loadRes(a)g.assetManager:loadRes
"common/baowujinglian_1"g.assetManager:loadRes"common/baowujinglian_ui_1"end function removeRes(a)g.assetManager:removeRes
"common/baowujinglian_1"g.assetManager:removeRes"common/baowujinglian_ui_1"end end)_R(
"game/modules/arm/component/AwakeArmAdvanceOkPanel",function(...)module(...,_SU"tierPromotion.BaseUpgradeOkPanel",_PS)
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"TYPE_GIFT=1 TYPE_AWAKE=2 _bigIconField="arm"function parseArgs(a,b)a.arm=b[
"arm"]a.type=b["type"]end function updateValue(a)a:_applyNameColors(a.arm["dbItem"]["quality"])local b=a.arm[
"progress_level"]a.labelName1:setText(string.format(lang("arm_10"),b-1))a.labelName2:setText(string.format(lang("arm_10"),
b))a.haveGift=true if a.type==TYPE_GIFT then a:_applyHeroGift(a.arm:getAdvancedGift(b))elseif a.type==TYPE_AWAKE then
local c=a.arm["dbItem"]["exclusive_ids"]local d=math.min(5,#c)local e={}for f=1,d do e[f]=g.databaseManager.heroReader:getRowById(
c[f])["name"]end a.label_unlock:setText(lang("arm_11"))a.des=table.concat(e,"、")a.label_des:setText(" ")end a.attr_add={}
local h=g.databaseManager.affixReader local i=a.arm["value_per"]for j=1,4 do local k=a.arm["dbItem"]["progress_add"][j]
if k then local l=h:getShowValue(k[1],k[2]*(b-1)*i)local m=h:getShowValue(k[1],k[2]*b*i)a:_setAttrRow(j,h:getName(k[1]),
l,m)else a:_setAttrRow(j,nil)end end end function getName(a)return g.panelNameConst.awakeArmAdvanceOk end end)_R(
"game/modules/arm/component/AwakeExchangePanel",function(...)module(...,_SU"BasePanel",_PS)ArmProxy=_RM"arm.ArmProxy"
BaseSlotAdapter=_RU"BaseSlotAdapter"BaseItemIcon=_RS"itemIcon.BaseItemIcon"function ctor(a,b,c)super.ctor(a,b,c)if type(
c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.arm=c["arm"]a.record=c[
"record"]a.num=c["num"]a.record_universal=g.itemFactory:getRecord(a.record["universal_awake_id"])a.proxy=ArmProxy:ins()a:regNote()
a:initLayout()a.is_btn_available=true end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_armAndTreasure_awakeArmChange")a.panel:addEvent(a:createEventTable())a:addWidget(a.panel)local b=a.panel:getUIByName(
"Panel_5")local c=a.panel:getUIByName("Image_bg")a.label_itemName=a.panel:getUIByName("Label_itemName")a.label_beforeName
=a.panel:getUIByName("Label_beforeName")a.label_afterName=a.panel:getUIByName("Label_afterName")a.label_num=a.panel:getUIByName(
"Label_num")a.label_beforeNum=a.panel:getUIByName("Label_beforeNum")a.label_afterNum=a.panel:getUIByName(
"Label_afterNum")a.progressBar=a.panel:getUIByName("ProgressBar_have")b:setTouchEnabled(false)c:setTouchEnabled(true)a:setOutSideClose(
true)a:initSlots()a:update()end _B(_M,"regNote",1430,"removeNote",841,"onBagChange",179)function onButtonChange(a)if(a.is_btn_available
==false)then return end local b=g.mainData.bagData:getNumByTempId(a.record_universal["id"])if(b<=0)then g.moduleManager.open(
g.panelNameConst.bagGuidePanel,{type="item",data=a.record_universal["id"]})return end if(g.mainData.bagData:checkBagIsFullByTid(
a.record["id"]))then return end a.proxy:sendExchangeAwakeRequest(a.record["id"],a.record_universal["id"],function()a:onChangeOk()
end)a.is_btn_available=false end function onChangeOk(a)local b={}b["type"]=g.priceTypeConst.ITEM b["id"]=a.record["id"]g.moduleManager.open(
g.panelNameConst.gainSignalItemShowPanel,b)a.is_btn_available=true end function initSlots(a)a.slot=BaseSlotAdapter:new()
a.slot:regUi(a.panel:getUIByName("Image_item"))a.slot:regCreatIconCallback(function(b)return a:creatIcon(b,100)end)a.slot_before
=BaseSlotAdapter:new()a.slot_before:regUi(a.panel:getUIByName("Image_itemBefore"))a.slot_before:regCreatIconCallback(
function(b)return a:creatIcon(b,80)end)a.slot_after=BaseSlotAdapter:new()a.slot_after:regUi(a.panel:getUIByName(
"Image_itemAfter"))a.slot_after:regCreatIconCallback(function(b)return a:creatIcon(b,80)end)a.slot:addContent(a.record[
"id"])a.slot_before:addContent(a.record_universal["id"])a.slot_after:addContent(a.record["id"])a.label_itemName:setText(
a.record["name"])a.label_beforeName:setText(a.record_universal["name"])a.label_afterName:setText(a.record["name"])local
b=ccc3(g.qualityColourConst.getColourByQualityId(a.record["quality"]))a.label_itemName:setColor(b)a.label_afterName:setColor(
b)local c=ccc3(g.qualityColourConst.getColourByQualityId(a.record_universal["quality"]))a.label_beforeName:setColor(c)
end function update(a)local b=a:getNumByTempId(a.record["id"])local c=g.mainData.bagData:getNumByTempId(a.record_universal[
"id"])a.label_num:setText(string.format("%s/%s",b,a.num))a.label_beforeNum:setText(c)a.label_afterNum:setText(b)a.progressBar:setPercent(
b/a.num*100)end function getNumByTempId(a,b)local c=g.mainData.bagData:getNumByTempId(b)if(a.arm["formationPos"]==nil
and a.arm["dbItem"]["id"]==b)then c=c-1 end return c end function creatIcon(a,b,c)local d=BaseItemIcon:new()d:setTemplateId(
b,c)return d end function createEventTable(a)local b={}b["Button_change"]=function()a:onButtonChange()end return b end
_B(_M,"clear",166)function getName(a)return g.panelNameConst.awakeExchange end end)_R(
"game/modules/arm/component/AwakeInfoUIAdapter",function(...)module(...,_SM"arm.component.ArmInfoUIAdapter",_PS)
ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"AwakeDetailProgressCell=_RU
"itemsTipsUI.awake.components.AwakeDetailProgressCell"AwakeDetailCell=_RU"itemsTipsUI.awake.components.AwakeDetailCell"
AwakeDetailInfoCell=_RU"itemsTipsUI.awake.components.AwakeDetailInfoCell"AwakeArmPanel=_RU
"itemsTipsUI.awake.components.AwakeArmPanel"AwakeGiftPanel=_RU"itemsTipsUI.awake.components.AwakeGiftPanel"
FormationProxy=_RM"formation.FormationProxy"ArmStarGiftCell=_RU"itemsTipsUI.arm.components.ArmStarGiftCell"
ArmGoldAttrItemGift=_RM"armGold.component.ArmGoldAttrItemGift"ArmDarkGoldAttrItemGift=_RM
"armDarkGold.component.ArmDarkGoldAttrItemGift"ArmPurpleGoldAttrItemGift=_RM
"armPurpleGold.component.ArmPurpleGoldAttrItemGift"function updateListView(a)a._baseCell=AwakeDetailCell:new()a._baseCell:setData(
a._arm["attrMap"])a._list_view:pushBackCustomItem(a._baseCell)local b=a._arm.dbItem.if_progress or 0 if b>0 then local c
=AwakeDetailProgressCell:new()c:setCallback(function(b)a:onJump(b)end)local d=nil if(a._is_other_view)then d=string.format(
"%s/%s",a._arm.progress_level,FormationProxy:ins().heroFormationInfo:getArmProgressMax(a._arm["type"]))else d=string.format(
"%s/%s",a._arm.progress_level,a._arm:getProgressMax())end c:setData(a._arm["progress_attrMap"],lang("arm_15"),d)a._list_view:pushBackCustomItem(
c)c:setButtonStatus(true)end if#a._arm.dbItem.exclusive_ids>0 then local e=AwakeArmPanel:new()e:setData(a._arm.dbItem.exclusive_ids,
a._arm.progress_level,a._arm:isEnableAwakeArm())a._list_view:pushBackCustomItem(e)end if#a._arm.dbItem.advanced_gift>0
then local f=AwakeGiftPanel:new()f:setData(a._arm.dbItem.advanced_gift,lang("arm_16"),a._arm.progress_level)a._list_view:pushBackCustomItem(
f)end if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_92))then if a._arm["dbItem"]["star_gift"]and#a._arm[
"dbItem"]["star_gift"]>0 then local h=ArmStarGiftCell:new()h:setDataByAwake(a._arm.dbItem,a._arm.star_level,a._arm.progress_level)
a._list_view:pushBackCustomItem(h)end end if(a._arm["dbItem"]["quality"]==6)then local i=ArmMasterGongmingCell:new()i:setData(
a._arm:getArmInfo(),12)a._list_view:pushBackCustomItem(i)end local j=a._arm.dbItem.gold_gift if(j and#j>0)then local k=
ArmGoldAttrItemGift:new()k:setData(j,a._arm.gold_rank)a._list_view:pushBackCustomItem(k)end local l=a._arm.dbItem.darkGold_gift
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_140)and a._arm.dbItem.darkGold_open==1 and l and#l>0)
then local m=ArmDarkGoldAttrItemGift:new()m:setData(l,a._arm.darkGold_rank)a._list_view:pushBackCustomItem(m)end local n
=a._arm.route local o=a._arm.dbItem["purpleGold_gift"..n]if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_164)
and o and#o>0)then local p=ArmPurpleGoldAttrItemGift:new()p:setData(o,a._arm.purpleGold_rank)a._list_view:pushBackCustomItem(
p)end if a._arm:isIronGoldMax()and a._arm.dbItem.ironGold_union1 and#a._arm.dbItem.ironGold_union1>0 then local q=
ArmJiBanPanel:new()q:setData(a._arm.dbItem.ironGold_union1,lang("arm_17"))a._list_view:pushBackCustomItem(q)elseif a._arm:isGildGoldMax()
and a._arm.dbItem.gildGold_union1 and#a._arm.dbItem.gildGold_union1>0 then local r=ArmJiBanPanel:new()r:setData(a._arm.dbItem.gildGold_union1,
lang("arm_17"))a._list_view:pushBackCustomItem(r)elseif a._arm:isTrayGoldMax()and a._arm.dbItem.trayGold_union1 and#a._arm.dbItem.trayGold_union1
>0 then local s=ArmJiBanPanel:new()s:setData(a._arm.dbItem.trayGold_union1,lang("arm_17"))a._list_view:pushBackCustomItem(
s)elseif a._arm:isColorGoldMax()and a._arm.dbItem.colorGold_union1 and#a._arm.dbItem.colorGold_union1>0 then local t=
ArmJiBanPanel:new()t:setData(a._arm.dbItem.colorGold_union1,lang("arm_17"))a._list_view:pushBackCustomItem(t)elseif a._arm:isPurpleGoldMax()
and a._arm.dbItem.purpleGold_union1 and#a._arm.dbItem.purpleGold_union1>0 then local u=ArmJiBanPanel:new()u:setData(a._arm.dbItem.purpleGold_union1,
lang("arm_17"))a._list_view:pushBackCustomItem(u)elseif a._arm:isDarkGoldMax()and a._arm.dbItem.darkGold_union and#a._arm.dbItem.darkGold_union
>0 then local v=ArmJiBanPanel:new()v:setData(a._arm.dbItem.darkGold_union,lang("arm_17"))a._list_view:pushBackCustomItem(
v)elseif#a._arm.dbItem.union_hero>0 then local w=ArmJiBanPanel:new()w:setData(a._arm.dbItem.union_hero,lang("arm_17"))a._list_view:pushBackCustomItem(
w)end local x=AwakeDetailInfoCell:new()x:setData(a._arm.dbItem.des or"")a._list_view:pushBackCustomItem(x)end end)_R(
"game/modules/arm/component/BaoWuAdvanceUIAdapter",function(...)module(...,seeall"lib.Class",_PS)ArmProxy=_RM
"arm.ArmProxy"BaseItemIcon=_RS"itemIcon.MaterialIcon"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"
ArmAttCell=_RM"arm.component.ArmAttCell"BaseItemIcon=_RS"itemIcon.MaterialIcon"TemplateItem=_RS"item.TemplateItem"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"UIEffectUtil=require"ui.UIEffectUtil"_B(_M,"addNoter",3448,
"removeNoter",2372,"dispose",6771,"ctor",5289)function initLayout(a)a.panel=g.baseJsonUI:new
"UI_armAndTreasure_treasureStrength_0"a.panel:addEvent(a:createEventTable())local b=a.panel:getUIByName"Button_advance"b:setTitleText(
lang"advance")b:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)if b and b.clone then local qb=b:clone()local px,py=b:getPosition()b:setPosition(ccp(px-95,py))qb:setName("Button_quickAdvance")qb:setPosition(ccp(px+95,py))qb:setTitleText("Tăng nhanh")qb:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)qb:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED then a:onQuickAdvance()end end)b:getParent():addChild(qb,10)a.btn_quickAdvance=qb end local c=a.panel:getUIByName"Label_level_name"c:setText(
lang"advance_level"..":")local d=a.panel:getUIByName"Label_levelMax"d:setText(lang"advance_limit_level")a.panel:getUIByName
"Label_cost_name":setText(lang"consume")a._lb_level=a.panel:getUIByName"Label_level"a._lb_next_level=a.panel:getUIByName
"Label_next_level"a._lb_cost=a.panel:getUIByName"Label_cost"a._img_cost_icon=a.panel:getUIByName"Image_cost"a._list_view
=a.panel:getUIByName"ListView_att"a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(a._list_view,
ArmAttCell,45,5,1,200,0)a._img_arrow=a.panel:getUIByName"Image_point"a.panel:addTouchBeginSoundMap(a:createTabSound())a._img_gift
=a.panel:getUIByName"Image_talent"a._lb_arm_gift=a.panel:getUIByName"Label_talent"end _B(_M,"removeArm",5496,
"cleanCostItems",5203,"setArm",1227,"addArm",5141,"updateBaseInfoLayer",8102,"initCostItems",8405,"setAttr",7711,
"bagUpdate",5785)function onAdvanceOk(a,b)a._in_advance_req=nil a._is_play_effect=true for c,d in pairs(a._cost_item_nums)
do local e=a._forhead_item_nums[c]a._forhead_item_nums[c]=e-d end a._arm=b.data a._proxy:setIsTreasureUpdate(true)local
f={}for h,i in pairs(a._cost_icons)do table.insert(f,i)end local j=function()if a.armExtMainPanel then local b=function()
if a.armExtMainPanel then local b=a._arm:getProgressAdd(1)a.armExtMainPanel:playAdvanceSucessEffect(1,b,function()local
b=function()a.armExtMainPanel:setIsPlayEffect()end a.armExtMainPanel:playShowGiftAndMaster(1,0,0,b)end)end end a.armExtMainPanel:playAdvanceEffect(
b)AudioEngine.playEffectByID(g.soundConst.SOUND_HERO_LV_UP)end a:addArm()a._is_play_effect=nil end if a.armExtMainPanel
then a.armExtMainPanel:setIsPlayEffect(true)end j()if a.armExtMainPanel then a.armExtMainPanel:setIsPlayEffect(false)end
a._is_play_effect=nil a._lst_send_success=true a._bag_is_update=true if a._quickAdv then a._quickAdvSteps=(a._quickAdvSteps or 0)+1 if a._quickAdvSteps<50 and not tolua.isnull(a.panel)then a:onButtonAdvance()if not a._in_advance_req then a._quickAdv=false g.alertSuspend:showAlert("Đã tinh luyện nhanh +"..a._quickAdvSteps.." bậc!")end return end a._quickAdv=false g.alertSuspend:showAlert("Đã tinh luyện nhanh +"..a._quickAdvSteps.." bậc!")end end function onQuickAdvance(a)if a._quickAdv then return end a._quickAdv=true a._quickAdvSteps=0 a:onButtonAdvance()if not a._in_advance_req then a._quickAdv=false end end _B(_M,"playMaterialEffect",7089,
"playAdvanceCostFlyEffect",7942,"playArrowEffect",6048,"onButtonAdvance",5634)function createEventTable(a)local b={}b.Button_advance
=function()a:onButtonAdvance()end return b end _B(_M,"createTabSound",1816)end)_R(
"game/modules/arm/component/BaoWuStrengthUIAdapter",function(...)module(...,seeall"lib.Class",_PS)ArmProxy=_RM
"arm.ArmProxy"TreasureMaterialSlot=_RM"arm.component.TreasureMaterialSlot"ListViewWithBaseCellAdapter=require
"ui.ListViewWithBaseCellAdapter"ArmAttCell=_RM"arm.component.ArmAttCell"FormationTipUtil=_RM
"heroFormation.FormationTipUtil"ProgressBarAdapter=require"ui.progressBar.ProgressBarAdapter"UIEffectUtil=require
"ui.UIEffectUtil"_max_matrial_num=5 _B(_M,"addNoter",3449,"removeNoter",2374,"dispose",7271,"ctor",5946,"initLayout",
8289,"getMaterialSlot",2178,"creatMaterialSlot",3629,"initMaterialSlot",4593,"removeArm",6230,"setArm",1227)function
addArm(a)a._is_play_effect=nil a._lst_send_success=true a._bag_is_update=true a:removeArm()if not a._arm then return end
local b,c,d=a._arm:getReinforceExp()c=math.max(0,tonumber(c)or 0)d=math.max(1,tonumber(d)or 1)a._lst_exp_info={}a._lst_exp_info[
1]=b a._lst_exp_info[2]=c a._lst_exp_info[3]=d a._lb_level:setText(string.format("%d",b))a._lb_cost:setText"0"local e=c
.."/"..d a._progress_bar:setPercent(math.min(100,c/d*100))a._lb_exp:setText(e)a._progress_add_bar:setPercent(0)local f,h
=a._arm:getNextStrengthGift()if f then a._img_gift:setVisible(true)local i=g.databaseManager.herogiftReader:getRowById(f)
local j=string.format(lang"arm_gift_lock_level",h)local k=string.format("【%s】 %s (%s)",i.name,i.des,j)a._lb_arm_gift:setText(
k)else a._img_gift:setVisible(false)end a:playPlusAction(true)a:setAttr()sendNotification(g.noteConst.ARM_ADD_ATT_VISIBLE,
false)end _B(_M,"setAttr",7586,"addMateril",7333,"removeMateril",7016,"clearMaterial",4859,"calculateMaterilCost",8210,
"setMaterialCloseVisible",4137,"onReinforceOk",8256,"bagUpdate",104,"playProgressEffect",598,"getStrengthExpByLevel",
4530,"onButtonStrengthHandler",4928,"quickLevelup",7751,"autoAddMaterial",7943,"mSlotHandler",7265,"createEventTable",
7275,"createTabSound",6468,"stopAnimation",6140,"startAnimation",3914,"getAddAnimation",5457,"playPlusAction",36,
"playMaterialEffect",2,"playAdvanceCostFlyEffect",746,"refreshStrengthButton",5100)end)_R(
"game/modules/arm/component/TreasureMaterialItem",function(...)module(...,_SU"BaseListViewCell",_PS)ArmProxy=_RM
"arm.ArmProxy"BaseItemIcon=_RS"itemIcon.BaseItemIcon"_att_num=3 _B(_M,"createInstance",239)function dispose(a)a._callback
=nil a._proxy=nil a._att_num=nil a.item=nil if(a.icon)then a.icon:removeFromParentAndCleanup(true)a.icon=nil end super.dispose(
a)end function ctor(a,b)super.ctor(a,b)a:setSize(CCSize(468,140))a._proxy=ArmProxy:ins()a:initLayout()end _B(_M,
"initLayout",7003,"regCallback",550)function regMapItem(a,b,c)a._map_item=b a._index_map=c end _B(_M,"setData",3001,
"updateCell",8362,"clearData",6325,"onclickbgHandler",5887,"createEventTable",2652,"createTabSound",1983)end)_R(
"game/modules/arm/component/TreasureMaterialSlot",function(...)module(...,_SU"BaseSlotAdapter",_PS)BaseItemIcon=_RS
"itemIcon.BaseItemIcon"function _createIcon(a)local b=BaseItemIcon:new()b:setItemInfo(a._data,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_77)
b:updateNums(0)local c=b:getSize()local d=ccp(-c.width*0.5,-c.height*0.5)b:setPosition(d)return b end end)_R(
"game/modules/arm/component/translate/ArmTranslateAttrCell",function(...)module(...,_SU"BaseUI",_PS)_B(_M,
"createInstance",239,"ctor",2055)function _initLayout(a)a.panel=g.baseJsonUI:new("UI_armAndTreasure_washItem2")a.lb_name
=a.panel:getUIByName("Label_name")a.lb_value=a.panel:getUIByName("Label_value")a.lb_star=a.panel:getUIByName(
"Label_star")a.image_bg=a.panel:getUIByName("Image_bg")a:addChild(a.panel)a:setSize(a.panel:getSize())end function
setCellInfo(a,b,c)local d=b["star"]local e=b["name"]local f=a:getAttrValue(b)a.lb_name:setText(e)a.lb_value:setText(
string.format("+%s",f))a.lb_star:setText(string.format("%s",d))a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
b["quality"])))a.lb_value:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b["quality"])))a.is_open=c if(a.is_open)
then g.util:shader(a.image_bg,0,true)else g.util:shader(a.image_bg,1,true)end end _B(_M,"getAttrValue",5425,"dispose",
224)end)_R("game/modules/arm/component/translate/ArmTranslateAttrPanel",function(...)module(...,_SU"BasePanel",_PS)
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"ArmTranslateAttrCell=_RM"arm.component.translate.ArmTranslateAttrCell"
ArmProxy=_RM"arm.ArmProxy"ARROWEFFECT="common/xilianzhuanhuanTX_jiantou"BAOEFFECT="common/xilianzhuanhuanTX_bao"function
ctor(a,b,c)super.ctor(a,b)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end
return end a._proxy=ArmProxy:ins()a._data=c.data a._proxy:setCurrentWashArm(a._data.id)a._proxy:setWashArmSelectType(a._data.type)
a._oldId=a._data.currentWashId a:_init()end function _init(a)a:loadEffect()a:_initLayout()a:_setLayout()a:plusAction()a:panelReady()
end _B(_M,"loadEffect",1695,"unloadEffect",1702)function _initLayout(a)a.panel=g.baseJsonUI:new(
"UI_armAndTreasure_washScan")a.lb_name1=a.panel:getUIByName("Label_name1")a.lb_name2=a.panel:getUIByName("Label_name2")a.img_plus
=a.panel:getUIByName("Image_plus")a.img_point1=a.panel:getUIByName("Image_point1")a.img_point2=a.panel:getUIByName(
"Image_point2")a.panel_attr1=a.panel:getUIByName("Panel_attr1")a.panel_attr2=a.panel:getUIByName("Panel_attr2")a.panel_item1
=a.panel:getUIByName("Panel_item1")a.panel_item2=a.panel:getUIByName("Panel_item2")a.img_gold=a.panel:getUIByName(
"Image_gold")a.lb_gold=a.panel:getUIByName("Label_gold")a.img_fazhen=a.panel:getUIByName("Image_fazhen")a.img_fazhen2=a.panel:getUIByName(
"Image_fazhen2")a.panel_texiao=a.panel:getUIByName("Panel_texiao")a.bt_translate=a.panel:getUIByName("Button_translate")
a.bt_back=a.panel:getUIByName("Button_back")a.panel_plus=a.panel:getUIByName("Panel_plus")a.img_bg2=a.panel:getUIByName(
"Image_bg2")a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.attr1
=ArmTranslateAttrCell:new()a.attr2=ArmTranslateAttrCell:new()a.panel_attr1:addChild(a.attr1)a.panel_attr2:addChild(a.attr2)
end function _setButtonEnabled(a,b)a.bt_translate:setTouchEnabled(b)a.bt_back:setTouchEnabled(b)a.panel_plus:setTouchEnabled(
b)end function _setLayout(a)a:_setLeftArm()a:_setRightArm()local b=a:getTranslateUse()a.img_gold:loadTexture(g.priceIconFactory:getPriceIconPath(
b[1][1]))a.lb_gold:setText(b[1][3])end function _setLeftArm(a)a.lb_name1:setText(a._data.dbItem.name)a.lb_name1:setColor(
ccc3(g.qualityColourConst.getColourByQualityId(a._data.dbItem["quality"])))if not tolua.isnull(a.img_big_item1)then a.img_big_item1:dispose()
a.img_big_item1:removeFromParentAndCleanup(true)a.img_big_item1=nil end a.img_big_item1=BaseItemBigIcon:new()a.img_big_item1:setItemInfo(
a._data)a.panel_item1:addChild(a.img_big_item1)a.img_big_item1:setScale(0.6)a.img_big_item1:playFloat()if a._data.currentWashId
then a.panel_attr1:setVisible(true)a.attr1:setCellInfo(a:getWashDataById(a._data.currentWashId),a._data:isWashAttrOpen())
else a.panel_attr1:setVisible(false)end end function _setRightArm(a)a.lb_name2:setVisible(false)a.panel_attr2:setVisible(
false)a.img_plus:setVisible(true)if not tolua.isnull(a.img_big_item2)then a.img_big_item2:dispose()a.img_big_item2:removeFromParentAndCleanup(
true)a.img_big_item2=nil end if a._selectArm then a.lb_name2:setVisible(true)a.lb_name2:setText(a._selectArm.dbItem.name)
a.lb_name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._selectArm.dbItem["quality"])))a.img_big_item2=
BaseItemBigIcon:new()a.img_big_item2:setItemInfo(a._selectArm)a.panel_item2:addChild(a.img_big_item2)a.img_big_item2:setScale(
0.6)a.img_big_item2:playFloat()a.img_big_item2:setTouchEnabled(true)a.img_plus:setVisible(false)if a._selectArm.currentWashId
then a.panel_attr2:setVisible(true)a.attr2:setCellInfo(a:getWashDataById(a._selectArm.currentWashId),a._selectArm:isWashAttrOpen())
else a.panel_attr2:setVisible(false)end end end function selected(a,b,c)if c==TOUCH_EVENT_ENDED then g.moduleManager.open(
g.panelNameConst.armTranslateSelectPanel,{cb=function()a:_setSelectArm()end})end end function getTranslateUse(a)return g.databaseManager.armWashConfigReader:getTranslateUse()
end _B(_M,"getWashDataById",1356)function plusAction(a)local b=CCFadeTo:create(1.5,128)local c=CCFadeTo:create(1.5,255)
local d=CCArray:create()d:addObject(b)d:addObject(c)a.img_plus:runAction(CCRepeatForever:create(CCSequence:create(d)))
end function createTabEvent(a)local b={}b["Button_back"]=function()a:close()end b["Button_translate"]=function()a:armTranslate()
end b["Panel_plus"]=function()g.moduleManager.open(g.panelNameConst.armTranslateSelectPanel,{cb=function()a:_setSelectArm()
end,item=a._data})end return b end function _setSelectArm(a)local b=a._proxy._armWashExchangeItemId if a._selectArm and
a._selectArm.id==b then return end a._selectArm=a._proxy:getWashArmSelectInfo()a:_setRightArm()end function
createTabSound(a)local b={}b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_translate"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_plus"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function armTranslate(a)if a._selectArm==nil then g.alertSuspend:showAlert(
lang("zyl_6"))return end if a._data.refreshWashId then g.alertSuspend:showAlert(lang("zyl_1"))return end if a._selectArm.refreshWashId
then g.alertSuspend:showAlert(lang("zyl_7"))return end local b=a:getTranslateUse()if g.spendManager:checkIsEnoughByInfo(
b[1][1],b[1][3],true)then local c=function()g.spendManager:spendByInfo(b[1][1],b[1][3])a:_setLayout()a:playEffect()end a._proxy:armTranslate(
a._data.id,a._selectArm.id,c)end end function playEffect(a)a.img_point1:setVisible(false)a.img_point2:setVisible(false)a:_setButtonEnabled(
false)AudioEngine.playEffectByID(509)local b="xilianzhuanhuanTX_jiantou"g.uiEffectUtil:playArmature(b,b,ccp(0,0),2,a.panel_texiao)
local c="xilianzhuanhuanTX_bao"g.uiEffectUtil:playArmature(c,c,ccp(0,0),36,a.img_fazhen)g.uiEffectUtil:playArmature(c,c,
ccp(0,0),36,a.img_fazhen2)local d=function()AudioEngine.playEffectByID(g.soundConst.SOUND_LEVELUP_EFFECT)g.uiEffectUtil:playArmature(
"qianghuajinglianTX","zhuanyi",ccp(0,0),0,a.img_bg2,nil,function()a:_setButtonEnabled(true)a.img_point1:setVisible(true)
a.img_point2:setVisible(true)end)end if a._data.currentWashId then g.uiEffectUtil:playFadeIn(a.panel_attr1,47,53)end if
a._selectArm.currentWashId then g.uiEffectUtil:playFadeIn(a.panel_attr2,47,53)end g.uiEffectUtil:delayDoCallback(a,60,d)
end function dispose(a)if a._data.currentWashId~=a._oldId then sendNotification(g.noteConst.ARM_WASH_ATTR_CHANGE)end a._proxy:clearCurrentWashArm()
a._proxy:clearWashArmSelectType()a._proxy:clearWashArmSelect()a._proxy=nil a._data=nil a._oldId=nil a:unloadEffect()if
not tolua.isnull(a.img_big_item1)then a.img_big_item1:dispose()a.img_big_item1:removeFromParentAndCleanup(true)end a.img_big_item1
=nil if not tolua.isnull(a.img_big_item2)then a.img_big_item2:dispose()a.img_big_item2:removeFromParentAndCleanup(true)
end a.img_big_item2=nil a._selectArm=nil end function getName(a)return g.panelNameConst.armTranslateAttrPanel end end)_R(
"game/modules/arm/component/translate/ArmTranslateSelectCell",function(...)module(...,_SU"BaseListViewCell",_PS)ArmProxy
=_RM"arm.ArmProxy"BaseItemIcon=_RS"itemIcon.BaseItemIcon"function ctor(a)super.ctor(a)a.proxy=ArmProxy:ins()a:initLayout()
end function regNote(a)regNotification(g.noteConst.ARM_TRANSLATE_CELL_SELECTED,a.initSelected,a)end function removeNote(
a)if hasNotification(g.noteConst.ARM_TRANSLATE_CELL_SELECTED,a)then removeNotification(g.noteConst.ARM_TRANSLATE_CELL_SELECTED,
a)end end function initLayout(a)a.panel=g.baseJsonUI:new("UI_armAndTreasure_SelectCell")a.img_slot=a.panel:getUIByName(
"Image_item")a.lb_name=a.panel:getUIByName("Label_name")a.lb_attr=a.panel:getUIByName("Label_attr")a.lb_star=a.panel:getUIByName(
"Label_star")a.lb_level=a.panel:getUIByName("Label_level")a.lb_break=a.panel:getUIByName("Label_jinglian")a.img_right=a.panel:getUIByName(
"Image_gou")a.img_star=a.panel:getUIByName("Image_star")a:addChild(a.panel)g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))a:setSize(
CCSize(a.panel:getSize().width,a.panel:getSize().height))a.panel:addTouchEventListener(function(b,c)a:selected(b,c)end)
end function selected(a,b,c)if c==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)if a._isSelect
==false then a._isSelect=true a.img_right:setVisible(true)a.proxy._armWashTempSelect=a._data.id else a._isSelect=false a.img_right:setVisible(
false)a.proxy._armWashTempSelect=nil end sendNotification(g.noteConst.ARM_TRANSLATE_CELL_SELECTED)end end function
setData(a,b,c)super.setData(a,b,c)a:regNote()a._data=b a:setCellInfo(b)a:initSelected()end function setCellInfo(a,b)a:addItemIcon(
b)a.lb_name:setText(b.dbItem.name)a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))a.lb_level:setText(
string.format("LV.%s",b.reinforce_level))a.lb_break:setText(string.format(lang("zyl_5"),b.progress_level))a.lb_attr:setVisible(
false)a.img_star:setVisible(false)a.lb_star:setVisible(false)if b.currentWashId then a.lb_attr:setVisible(true)a.img_star:setVisible(
true)a.lb_star:setVisible(true)if(b:isWashAttrOpen())then g.util:shader(a.img_star,0,true)else g.util:shader(a.img_star,
1,true)end local c=g.databaseManager.armWashReader:getRowById(b.currentWashId)local d=c["star"]local e=c["name"]local f=
a:getAttrValue(c)a.lb_attr:setText(string.format("%s+%s",e,f))a.lb_star:setText(string.format("%s",d))a.lb_attr:setColor(
ccc3(g.qualityColourConst.getColourByQualityId(c["quality"])))a.lb_star:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
c["quality"])))end end function initSelected(a)if a.proxy._armWashTempSelect==a._data.id then a._isSelect=true else a._isSelect
=false end if a._isSelect==false then a.img_right:setVisible(false)else a.img_right:setVisible(true)end end _B(_M,
"getAttrValue",5425,"addItemIcon",6845,"clearData",1541,"dispose",3027)end)_R(
"game/modules/arm/component/translate/ArmTranslateSelectPanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ArmTranslateSelectCell=_RM
"arm.component.translate.ArmTranslateSelectCell"ArmProxy=_RM"arm.ArmProxy"function ctor(a,b,c)super.ctor(a,b)if type(c)
~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._proxy=ArmProxy:ins()a._proxy._armWashTempSelect
=a._proxy._armWashExchangeItemId a._cb=c.cb a.item=c.item a:_init()end _B(_M,"_init",805)function _initLayout(a)a.panel=
g.baseJsonUI:new("UI_armAndTreasure_SelectPanel")a._listView=a.panel:getUIByName("ListView_show")a:addWidget(a.panel)a._list_adapter
=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(a._listView,ArmTranslateSelectCell,135,5,2,460,5)a:setOutSideClose(
true)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end function _setLayout(a)a._list_adapter:resetData(
a._proxy:getSelectArmData())end _B(_M,"createTabEvent",2618,"createTabSound",1933)function onButtonConfirm(a)if(a._proxy._armWashTempSelect)
then local b=a._proxy:getArmInfoById(a._proxy._armWashTempSelect)if(not a.item.currentWashId and not b.currentWashId)
then g.alertSuspend:showAlert(lang("translate_1142"))return end if a.item.refreshWashId then g.alertSuspend:showAlert(
lang("zyl_1"))return end if b.refreshWashId then g.alertSuspend:showAlert(lang("zyl_7"))return end end a._proxy:setWashArmSelect(
a._proxy._armWashTempSelect)a._cb()a:close()end function dispose(a)if a._list_adapter then a._list_adapter:dispose()a._list_adapter
=nil end a._proxy._armWashTempSelect=nil a._proxy=nil a._data=nil end function getName(a)return g.panelNameConst.armTranslateSelectPanel
end end)_R("game/modules/arm/component/AwakeArmAdvancePanel",function(...)module(...,_SU"BasePanel",_PS)function ctor(a,
b,c)super.ctor(a,b,c)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return
end a:close()end function getName(a)return g.panelNameConst.awakeArmAdvance end end)_R("game/modules/arm/ArmDetailPanel",
function(...)module(...,seeall("ui.BasePanel"),package.seeall)FormationProxy=require(
"game.modules.formation.FormationProxy")ArmInfoPanel=require("ui.itemsTipsUI.arm.ArmInfoPanel")AwakeInfoPanel=require(
"ui.itemsTipsUI.awake.AwakeInfoPanel")args=nil arm=nil function ctor(self,options,args)super.ctor(self,options,args)if
type(args)~="table"or not args[4]then if self.abortCtor then self:abortCtor()else self._closedDuringCtor=true end return
end self.args=args self.arm=args[4]self.currentPosition=args[1]self.isHideBtns=args["isHideBtns"]self.isShowRedPoint=
args["isShowRedPoint"]or false self.proxy=FormationProxy:ins()self:regNote()self:setBlackBg()self:initLayout()self:setOutSideClose(
true)self:hideBtns()end function initLayout(self)self.panel=g.baseJsonUI:new("UI_heroFormation_armChange")self.panel:addEvent(
self:createEventTable())self.panel:addTouchBeginSoundMap(self:createTabSound())self:addWidget(self.panel)self.bg=self.panel:getUIByName(
"Panel_7")self.image_red=self.panel:getUIByName("Image_red")self.image_red:setVisible(self.isShowRedPoint)local
infoPanelClass=nil if(self.arm.type==7)then infoPanelClass=AwakeInfoPanel else infoPanelClass=ArmInfoPanel end self.panelArmInfo
=infoPanelClass:new({data=self.arm,closeCb=self.close,closeCbParam=self,isHideBtns=self.isHideBtns})self.bg:addChild(
self.panelArmInfo)self.button_change=self.panel:getUIByName("Button_change")self.button_discharge=self.panel:getUIByName(
"Button_discharge")self.button_change:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)self.button_discharge:enableTitleStroke(
ccc3(0x5c,0x33,0x20),1,true)end function hideBtns(self)local b=self.isHideBtns if(b)then local btn1=self.panel:getUIByName(
"Button_change")local btn2=self.panel:getUIByName("Button_discharge")btn1:setVisible(false)btn2:setVisible(false)end end
function createEventTable(self)local t={}t["Button_change"]=function()self:changeArmHandler()end t["Button_discharge"]=
function()self:removeArmHandler()end return t end function createTabSound(self)local tab={}tab["Button_change"]=410 tab[
"Button_discharge"]=2 return tab end function regNote(self)regNotification(g.noteConst.HERO_REMOVE_ARMING_OK,self.close,
self)regNotification(g.noteConst.HERO_ADD_ARMING_OK,self.close,self)regNotification(g.noteConst.HERO_TRANSFER_ARMING_OK,
self.close,self)end function removeNote(self)removeNotification(g.noteConst.HERO_REMOVE_ARMING_OK,self)
removeNotification(g.noteConst.HERO_ADD_ARMING_OK,self)removeNotification(g.noteConst.HERO_TRANSFER_ARMING_OK,self)end
function changeArmHandler(self)local bagArms=self.args[2]local heroArms=self.args[3]if(#bagArms>0 or#heroArms>1)then g.moduleManager.open(
g.panelNameConst.armSelect,self.args)else g.alertSuspend:showAlert(lang("arm_18"))end end function removeArmHandler(self)
self.proxy:sendRemoveArmingRequest(self.arm)end function dispose(self)self:unregGuide()self:removeNote()self.panelArmInfo:dispose()
end function getName(self)return g.panelNameConst.armDetail end function showFinished(self)self:regGuide()super.showFinished(
self)end function getGuideName(self)return"ArmDetailPanel"end function unregGuide(self)g.guideManager:unregister(self)
end function nextGuide(self)g.guideManager:nextStep(self._guideDto)end function regGuide(self)g.guideManager:register(
self)end function guideProcess(self,guideDto)self._guideDto=guideDto local noter={}noter["flag"]=false sendNotification(
g.noteConst.NOTE_ARMINFO_MOVE_ENABLE,noter)local function nextStep()local noter={}noter["flag"]=true sendNotification(g.noteConst.NOTE_ARMINFO_MOVE_ENABLE,
noter)self:nextGuide()end if guideDto.subFlag==2 then g.guideUIManager:lockScreen(ccp(0,0),0,0)g.guideUIManager:setBlack(
ccp(0,0),0,0)local delay=CCDelayTime:create(1/60)local cb=CCCallFunc:create(function()g.guideUIManager:hideBlack()g.guideUIManager:unlockScreen()
local btn=self.panelArmInfo:getGuideBtn()self.panelArmInfo:regNextStep(nextStep)self:_guideLogic(btn)end)self:runAction(
CCSequence:createWithTwoActions(delay,cb))end end function _guideLogic(self,btn)local _x,_y=btn:getPosition()local _size
=btn:getSize()local pos=btn:getParent():convertToWorldSpace(ccp(_x,_y))pos=g.util:adapterPosition(pos,false)if self._guideDto.isLock
then g.guideUIManager:lockScreen(pos,_size.width/2,_size.height/2)if self._guideDto.isBlackBg then g.guideUIManager:setBlack(
pos,_size.width/2,_size.height/2)end end g.guideUIManager:showGuideFrame(pos,_size.width/2,_size.height/2)end function
guideClear(self)self._guideDto=nil end end)
