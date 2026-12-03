local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/counsellorArm/CounsellorArmFragmentPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmItem=_RS"item.ArmItem"
CounsellorArmItem=_RS"item.CounsellorArmItem"
CounsellorArmFragmentItem=_RS"item.CounsellorArmFragmentItem"
TreasureItem=_RS"item.TreasureItem"
TabButtonList=_RU"TabButtonList"
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
ArmFragmentDetailCell=_RU"itemsTipsUI.armFragment.components.ArmFragmentDetailCell"
CounsellorArmStarGiftCell=_RM"counsellorArm.component.CounsellorArmStarGiftCell"
CounsellorArmResonCell=_RM"counsellorArm.component.CounsellorArmResonCell"
ArmDetailSuitCell=_RU"itemsTipsUI.arm.components.ArmDetailSuitCell"
ArmDetailInfoCell=_RU"itemsTipsUI.arm.components.ArmDetailInfoCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ArmFragmentGuideCell=_RU"itemsTipsUI.armFragment.components.ArmFragmentGuideCell"
ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"
TreasureGiftPanel=_RU"itemsTipsUI.arm.components.TreasureGiftPanel"
copyInfoDataController=_RM("copy.copyPanel.CopyInfoDataController"):ins()
LinkDto=_RS"link.LinkDto"
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
_data=nil
_armData=nil
_B(_M,"ctor",2786)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_Tips_ArmFragmentPanel")
a.panel_bigIcon=a.panel:getUIByName("Panel_bigIcon")
a.panel_show=a.panel:getUIByName("Panel_show")
a.listview=a.panel:getUIByName("ListView_show")
a.listview_guide=a.panel:getUIByName("ListView_guide")
a.img_name_bg=a.panel:getUIByName("Image_levelBg")
a.imgBg=a.panel:getUIByName("Image_floorBg")
a.lb_armFragmentTip=a.panel:getUIByName("Label_zhuangbei")
a.lb_class=a.panel:getUIByName("Label_quality")
a.lb_classNum=a.panel:getUIByName("Label_qualityNum")
a.bt_from=a.panel:getUIByName("Button_get")
a.bt_info=a.panel:getUIByName("Button_fragmentDes")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_own=a.panel:getUIByName("Label_own")
a.lb_quality=a.panel:getUIByName("Label_pinzhi")
a.lb_class:setText(lang("zyl_bag_29"))
g.util.addLabelStroke(a.lb_class,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_classNum,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_quality,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:addWidget(a.panel)
a._armData=CounsellorArmItem:new()
a._armData:initDataByTid(a._data.dbItem.composit_id)
a.bt_from:setTitleText(lang("zyl_bag_30"))
a.bt_info:setTitleText(lang("zyl_bag_31"))
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.bt_from]=function()
a.panel_show:setVisible(true)
a.listview:setVisible(false)
end
b[a.bt_info]=function()
a.panel_show:setVisible(false)
a.listview:setVisible(true)
end
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.bt_info)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview_guide,nil,102,2,1,420,2)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
a.listview:setItemsMargin(10)
a.bar=ProgressBarWithUI:new(a.panel:getUIByName("ProgressBar_bar"))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:refresh()
end
_B(_M,"cellCreater",5081)
function refresh(a)
a:_initBigIcon()
a:_addArmBg()
a:_initAttr()
a:_initGuide()
a:_barStatus()
a.panel_show:setVisible(false)
a.listview:setVisible(true)
end
function _barStatus(a)
local b=a._data.dbItem.frag_count
local c=g.mainData.bagData:getNumByTempId(a._data.templateId)
local d=c/b
if d>1 then
a.bar:setPercent(100)
else
a.bar:setPercent(d*100)
end
a.lb_own:setText(string.format("%s/%s",c,b))
a.lb_armFragmentTip:setText(lang("bag_equipment_fragment"))
end
function _initBigIcon(a)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._data.dbItem.quality)))
a.lb_quality:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._data.dbItem.quality)))
a.lb_name:setText(string.format("%s",a._data["dbItem"]["name"]))
a.lb_classNum:setText(a._armData.dbItem["item_class"])
a.lb_quality:setText(string.format(lang("zyl_bag_32"),g.qualityColourConst.getQualityNameById(a._data.dbItem.quality)))
a.bt_info:setTitleText(lang("zyl_bag_18"))
end
_B(_M,"_addArmBg",6273)
function _initAttr(a)
local b=ArmFragmentDetailCell:new()
b:setData(a._armData.dbItem["base_ids"])
a.listview:pushBackCustomItem(b)
local c=g.databaseManager.counsellorArmResonReader:getMaxLevel()
local d=g.databaseManager.counsellorArmResonReader:getGiftByLevel(0,c)
local e=CounsellorArmResonCell:new()
e:setData(d)
a.listview:pushBackCustomItem(e)
local f=CounsellorArmStarGiftCell:new()
f:setData(a._armData.dbItem,0)
a.listview:pushBackCustomItem(f)
local h=ArmDetailInfoCell:new()
h:setData(a._armData.dbItem.des or"")
a.listview:pushBackCustomItem(h)
end
_B(_M,"checkCopyData",6458,"checkStronghLink",7198,"sortCopy",7014,"_initGuide",4430,"createTabEvent",2636,"createTabSound",1966,"dispose",4762)
function getName(a)return g.panelNameConst.counsellorArmFragmentPanel end end)
_R("game/modules/counsellorArm/CounsellorArmInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
ArmFragmentDetailCell=_RU"itemsTipsUI.armFragment.components.ArmFragmentDetailCell"
CounsellorArmStarGiftCell=_RM"counsellorArm.component.CounsellorArmStarGiftCell"
ArmDetailSuitCell=_RU"itemsTipsUI.arm.components.ArmDetailSuitCell"
ArmDetailInfoCell=_RU"itemsTipsUI.arm.components.ArmDetailInfoCell"
ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ArmFragmentGuideCell=_RU"itemsTipsUI.armFragment.components.ArmFragmentGuideCell"
TreasureGiftPanel=_RU"itemsTipsUI.arm.components.TreasureGiftPanel"
copyInfoDataController=_RM("copy.copyPanel.CopyInfoDataController"):ins()
LinkDto=_RS"link.LinkDto"
ArmStarMasterCell=_RU"itemsTipsUI.arm.components.ArmStarMasterCell"
ArmConst=_RC"ArmConst"
ArmStarGiftCell=_RU"itemsTipsUI.arm.components.ArmStarGiftCell"
_data=nil
_B(_M,"ctor",2786)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_Tips_ArmFragmentPanel")
a.panel_bigIcon=a.panel:getUIByName("Panel_bigIcon")
a.panel_show=a.panel:getUIByName("Panel_show")
a.panel_own=a.panel:getUIByName("Panel_own")
a.listview=a.panel:getUIByName("ListView_show")
a.listview_guide=a.panel:getUIByName("ListView_guide")
a.img_name_bg=a.panel:getUIByName("Image_levelBg")
a.lb_class=a.panel:getUIByName("Label_quality")
a.lb_classNum=a.panel:getUIByName("Label_qualityNum")
a.bt_from=a.panel:getUIByName("Button_get")
a.bt_info=a.panel:getUIByName("Button_fragmentDes")
a.lb_quality=a.panel:getUIByName("Label_pinzhi")
a.lb_fragment=a.panel:getUIByName("Label_des3")
a.lb_percent=a.panel:getUIByName("Label_fragmentCount")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_class:setText(lang("zyl_bag_29"))
g.util.addLabelStroke(a.lb_class,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_classNum,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_quality,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a.lb_fragment:setVisible(false)
a.lb_percent:setVisible(false)
a.panel_own:setVisible(false)
a:addWidget(a.panel)
a.bt_from:setTitleText(lang("zyl_bag_30"))
a.bt_info:setTitleText(lang("zyl_bag_31"))
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.bt_from]=function()a.panel_show:setVisible(true)a.listview:setVisible(false)end
b[a.bt_info]=function()a.panel_show:setVisible(false)a.listview:setVisible(true)end
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.bt_info)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview_guide,nil,102,2,1,420,2)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
a.listview:setItemsMargin(10)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:refresh()
end
_B(_M,"cellCreater",5081)
function refresh(a)
a:_setButton(a._data.tempItemType)
a:_initBigIcon()
a:_addArmBg()
a:_initAttr()
a:_initGuide()
a.panel_show:setVisible(false)
a.listview:setVisible(true)
end
function _setButton(a,b)a.bt_info:setTitleText(lang("zyl_bag_31"))end
function _initBigIcon(a)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._data.dbItem.quality)))
a.lb_quality:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._data.dbItem.quality)))
a.lb_name:setText(string.format("%s",a._data["dbItem"]["name"]))
a.lb_classNum:setText(a._data.dbItem["item_class"])
a.lb_quality:setText(string.format(lang("zyl_bag_32"),g.qualityColourConst.getQualityNameById(a._data.dbItem.quality)))
end
_B(_M,"_addArmBg",6273)
function _initAttr(a)
local b=ArmFragmentDetailCell:new()
b:setData(a._data.dbItem["base_ids"])
a.listview:pushBackCustomItem(b)
local c=CounsellorArmStarGiftCell:new()
c:setData(a._data.dbItem,0)
a.listview:pushBackCustomItem(c)
local d=ArmDetailInfoCell:new()
d:setData(a._data.dbItem.des or"")
a.listview:pushBackCustomItem(d)
end
function getSuitAttr(a,b)
local c={}
if(b)then
for d,e in ipairs(b["lock_num"])do
local f="astAttr"..d
table.insert(c,{num=e,attr=b[f]})
end
end
return c
end
_B(_M,"checkCopyData",6458,"checkStronghLink",7198,"sortCopy",7014,"_initGuide",4430,"createTabEvent",2636,"createTabSound",1966,"dispose",4762)
function getName(a)return g.panelNameConst.counsellorArmInfoPanel end end)
_R("game/modules/counsellorArm/CounsellorArmMainPanel",function(...) module(...,_SU"BasePanel",_PS)
CounsellorArmInfoUIAdapter=_RM"counsellorArm.component.CounsellorArmInfoUIAdapter"
CounsellorArmStrengthUIAdapter=_RM"counsellorArm.component.CounsellorArmStrengthUIAdapter"
CounsellorArmAdvanceUIAdapter=_RM"counsellorArm.component.CounsellorArmAdvanceUIAdapter"
CounsellorArmProxy=_RM"counsellorArm.CounsellorArmProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
TabButtonList=_RU"TabButtonList"
ArmConst=_RC"ArmConst"
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
FormationUtil=_RM"heroFormation.FormationUtil"
UIEffectUtil=_RU"UIEffectUtil"
CounsellorAdvanceStarView=_RM"counsellor.component.CounsellorAdvanceStarView"
arm=nil
arm_type=nil
_type=nil
_bagArms=nil
_heroArms=nil
_panel_data=nil
_open_data=nil
panelAdapter=nil
_effect_util=nil
_last_master_level=nil
_last_gift_need_level=nil
_last_gift_id=nil
_list_data=nil
_list_index=nil
_list_max_num=nil
_arm_icon_x=nil
_sub_panel_data=nil
_lst_hero_name=nil
_is_show_change=nil
_is_show_page=nil
_is_only_show_armInfo=nil
_is_show_page_armMaster=nil
_is_hide_owner=nil
_is_play_effect=nil
_is_other_view=nil
function addNoter(a)
regNotification(g.noteConst.COUNSELLOR_ARM_UPDATE,a.updateArm,a)
regNotification(g.noteConst.COUNSELLOR_ADD_ARMING_OK,a.receiveArmFormationNoter,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)
end
function removeNoter(a)
removeNotification(g.noteConst.COUNSELLOR_ARM_UPDATE,a)
removeNotification(g.noteConst.COUNSELLOR_ADD_ARMING_OK,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
_B(_M,"loadRes",6678,"removeRes",6679)
function dispose(a)
a._resourcesUI:dispose()
g.bezierGrainUtil:clearAll()
if a.armBg and not tolua.isnull(a.armBg)then
a.armBg:dispose()
end
a.armBg=nil
if a._effect_util then
a._effect_util:dispose()
end
a._effect_util=nil
a.arm=nil
a._type=nil
a.tabButtons=nil
a._last_master_level=nil
a._list_data=nil
a._list_index=nil
a._list_max_num=nil
a._arm_icon_x=nil
a._lst_hero_name=nil
a._is_show_change=nil
a._is_show_page=nil
a._panel_data=nil
a._open_data=nil
a._is_play_effect=nil
a._tab_Index_Map=nil
a.proxy=nil
a:removeNoter()
a:removeSubPanel()
a:removeRes()
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=CounsellorArmProxy:ins()
a.arm=c[1]
a.arm_type=a.arm["type"]
a._arm_icon_x=0
a._bagArms=c["bagArms"]
a._heroArms=c["heroArms"]
a._is_show_change=c["show_change"]or false
a._is_show_page=c["show_page"]or false
a._type=c[2]or ArmConst.OP_INFO
a._is_only_show_armInfo=c["only_show_armInfo"]or false
a._is_show_page_armMaster=false
a._is_hide_owner=c["hide_owner"]or false
a._is_other_view=c["is_other_view"]or false
a:dataReady()
end
_B(_M,"dataReady",3039)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_cuonsellor_equip_main")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._backBtn=a.panel:getUIByName("Button_back")
a._layer=a.panel:getUIByName("Panel_layer")
a._layer_icon=a.panel:getUIByName("Panel_icon")
a._label_name=a.panel:getUIByName("Label_name")
a._panel_touch=a.panel:getUIByName("Panel_touch")
a._lb_owner=a.panel:getUIByName("Label_owner")
a._img_left=a.panel:getUIByName("Image_left")
a._img_right=a.panel:getUIByName("Image_right")
a._img_title=a.panel:getUIByName("Image_title")
a._panel_class=a.panel:getUIByName("Panel_grade")
a._lb_quality=a.panel:getUIByName("Label_pinzhi")
a._lb_class=a.panel:getUIByName("Label_grade")
a._lb_classNum=a.panel:getUIByName("Label_gradeNum")
a._img_change_red=a.panel:getUIByName("Image_red")
a._btn_change=a.panel:getUIByName("Button_change")
a._btn_disboard=a.panel:getUIByName("Button_discharge")
a._img_change_red:setVisible(false)
a._panel_cover_tab=a.panel:getUIByName("Panel_cover_tab")
a._panel_cover_tab:setVisible(false)
a._btn_change:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._btn_disboard:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
g.util.addLabelStroke(a._lb_owner,ccc3(0,0,0))
g.util.addLabelStroke(a._label_name,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_quality,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_class,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_classNum,ccc3(0,0,0))
a._img_second_red=a.panel:getUIByName("Image_label1Red")
a._img_third_red=a.panel:getUIByName("Image_label2Red")
a._effect_util=ArmSucessEffectUtil:new()
a._effect_util:regPanel(a.panel)
a:initListData()
a:initButtons(a._type)
local b=false
if a._list_data and a._list_index and a._list_max_num>1 then
b=true
end
a._img_left:setVisible(b)
a._img_left:setTouchEnabled(b)
a._img_right:setVisible(b)
a._img_right:setTouchEnabled(b)
a._star=CounsellorAdvanceStarView:new()
a._star:regUI(a.panel:getUIByName("Panel_star"),260)
a:updateArm()
end
_B(_M,"initImageTitle",2)
function initListData(a)
local b=function(a,b)
if a and b then
for c,d in pairs(a)do
if d==b then
return c
end
end
end
end
if a.arm["formationPos"]and a._is_show_page then
a._list_data=g.mainData.heroFormationData:getAllCounsellorArms()
a._list_max_num=#a._list_data
a._list_index=b(a._list_data,a.arm)
end
end
function initResouceUI(a)
a._resourcesUI=ResourcesFreeCombineUI:new()
a._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
local b=a._resourcesUI:getOriginalY()
a._resourcesUI:setPositionY(b+10)
a:addChild(a._resourcesUI)
end
function changeResouceUI(a,b)
a._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
end
function initButtons(a,b)
a._btn_info=a.panel:getUIByName("Button_label3")
a._btn_strength=a.panel:getUIByName("Button_label1")
a._btn_advance=a.panel:getUIByName("Button_label2")
a._btn_info:setTitleText(lang("legion_info"))
a._btn_strength:setTitleText(lang("strength"))
a._btn_advance:setTitleText(lang("armRed_6"))
a._btn_info:setVisible(false)
a._btn_strength:setVisible(false)
a._btn_advance:setVisible(false)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),
ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local c=nil
local d={}
a._btn_info:setVisible(true)
a._btn_strength:setVisible(true)
a._btn_advance:setVisible(true)
c={a._btn_info,a._btn_strength,a._btn_advance,a._btn_wash,a._btn_rune}
d[a._btn_info]=function()a:showSubPanel(ArmConst.OP_INFO)end
d[a._btn_strength]=function()a:changeResouceUI()a:showSubPanel(ArmConst.OP_STRENGTH)end
d[a._btn_advance]=function()a:changeResouceUI()a:showSubPanel(ArmConst.OP_PROGRESS)end
a.tabButtons:setBtnList(c)
a.tabButtons:setButtons(d)
a.tabButtons:setDefaultSelect(c[b])
a.tabButtons:setAllDefaultSound()
end
function updateArm(a)
a:initPanelData()
a:updateBaseInfo()
a:addArmBg()
if a._open_data[a._type]then
a:showSubPanel(a._type)
else
a.tabButtons:setDefaultSelect(a._btn_info)
a:showSubPanel(ArmConst.OP_INFO)
end
a:updateTabRedState()
if(a._is_only_show_armInfo)then
return
end
end
function initPanelData(a)
a._panel_data={}
a._panel_data[ArmConst.OP_INFO]={}
a._panel_data[ArmConst.OP_INFO]["class_name"]=CounsellorArmInfoUIAdapter
a._panel_data[ArmConst.OP_STRENGTH]={}
a._panel_data[ArmConst.OP_PROGRESS]={}
a._panel_data["default_btn"]={}
local b={}
local function c(a)
g.mainData.openSwitchData:isAlreadyOpen(a,true)
end
local d=lang("cannot_strength")
local e=lang("cannot_advance")
a._panel_data[ArmConst.OP_STRENGTH]["class_name"]=CounsellorArmStrengthUIAdapter
a._panel_data[ArmConst.OP_PROGRESS]["class_name"]=CounsellorArmAdvanceUIAdapter
local f=a._panel_data["default_btn"]or{}
if a.tabButtons then
a.tabButtons:setDefaultBan(f)
end
if(a._is_only_show_armInfo)then
b[ArmConst.OP_PROGRESS]=true
b[ArmConst.OP_STRENGTH]=true
end
a.tabButtons:resetBtnVisible()
if a.tabButtons and next(b)then
a.tabButtons:setBtnVisible(b)
end
a._open_data={}
a._open_data[ArmConst.OP_INFO]=true
a._open_data[ArmConst.OP_STRENGTH]=true
a._open_data[ArmConst.OP_PROGRESS]=true
end
_B(_M,"checkOpenWash",4771,"checkCanWash",5560,"checkCanRune",4288)
function showSubPanel(a,b)
if not a._sub_panel_data then
a._sub_panel_data={}
end
local c=a._panel_data[a._type]["class_name"]
local d=a._sub_panel_data[c]
if d then
d.panel:setVisible(false)
end
a._type=b
local e=a._panel_data[b]["class_name"]
local f=a._sub_panel_data[e]
if not f then
f=e:new()
a._layer:addChild(f.panel)
a._sub_panel_data[e]=f
f.armExtMainPanel=a
f._is_other_view=a._is_other_view
end
f.panel:setVisible(true)
f:setArm(a.arm)
a:updateShowChange()
end
_B(_M,"removeSubPanel",4077)
function addArmBg(a)
if not a.armBg or tolua.isnull(a.armBg)then
a.armBg=BaseItemBigIcon:new()
a.armBg:setItemInfo(a.arm)
a._layer_icon:addChild(a.armBg,1)
a.armBg:playFloat()
a.armBg:setScale(1.2)
else
a.armBg:dispose()
a.armBg:removeFromParentAndCleanup(true)
a.armBg=nil
a:addArmBg()
end
end
function updateBaseInfo(a)
a._label_name:setText(a.arm["dbItem"]["name"])
a._label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality)))
a._lb_quality:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality)))
a._lb_classNum:setText(a.arm.dbItem["item_class"])
a._lb_quality:setText(string.format(lang("arm_19"),g.qualityColourConst.getQualityNameById(a.arm.dbItem.quality)))
if(a._is_hide_owner)then
a._lb_owner:setText(" ")
return
end
local b=a.arm:getCounsellorItem()
if b then
local c=b:getName()
local d=string.format(lang("arm_equiped_hero"),c)
a._lb_owner:setText(d)
if a._lst_hero_name and a._lst_hero_name~=c then
local e=lang("equip")
local f=string.format(lang("arm_have_change_hero_tips"),c,e)
g.alertSuspend:showAlert(f)
end
a._lst_hero_name=c
else
a._lb_owner:setText(" ")
end
a._star:setStarNum(a.arm["advance_level"])
end
function updateShowChange(a)
local b=false
local c=false
local d=false
local e=false
if ArmConst.OP_INFO==a._type then
local f=a.arm:getCounsellorItem()
if a._is_show_change and f then
b=true
end
d=true
end
a._panel_class:setVisible(d)
a._btn_change:setVisible(b)
a._btn_disboard:setVisible(b)
a._img_change_red:setVisible(c)
end
_B(_M,"updateSelectIndex",5900,"receiveArmFormationNoter",1894)
function updateTabRedState(a)
a._img_second_red:setVisible(false)
a._img_third_red:setVisible(false)
local b=a.arm:isCanUpLevel()
local c=a.arm:isCanUpStar()
a._img_second_red:setVisible(b)
a._img_third_red:setVisible(c)
end
function bagUpdate(a)a:updateTabRedState()end
_B(_M,"playStrengthEffect",6318,"playStrengthSucessEffect",3772)
function playArmWashSucessEffect(a,b,c,d,e)
if a._effect_util then
a._effect_util:playSucessEffect("xilianchenggong",b,c,d,e)
FormationTipUtil:showFcTip()
end
end
_B(_M,"playAdvanceEffect",7270,"playAdvanceSucessEffect",5140,"playArmAdvanceClickEffect",3100,"playArmFloatEffect",7117,"playArmShakeEffect",7768,"createArmature",7279,"setIsPlayEffect",3397,"leftHandler",2564,"rightHandler",2563)
function changeArmHanlder(a)
local b=a.arm:getCounsellorItem()
if b then
local c=a._bagArms
local d=a._heroArms
if not c then
c=g.mainData.bagData:getCounsellorArmsByType(a.arm.type)
d={}
for e,f in pairs(g.mainData.heroFormationData.counsellor)do
table.insert(d,f:getArm(a.arm.type))
end
end
local h=b["formationPos"]
local i={h,c,d,a.arm,["type"]=a.arm.type}
if(#c>0 or#d>1)then
g.moduleManager.open(g.panelNameConst.counsellorArmSelectPanel,i)
a:closeHandler()
else
g.alertSuspend:showAlert(lang("arm_18"))
end
end
end
function disChangeArmHandler(a)
local b=a.arm:getCounsellorItem()
if b then
a.proxy:sendRemoveCounsellorArm(a.arm.formationPos,a.arm.type)
end
end
function closeHandler(a)
if a._is_play_effect then
return
end
sendNotification(g.noteConst.ARM_DEVELOP_BAG_UPDATE)
sendNotification(g.noteConst.COUNSELLOR_PANEL_CLOSE)
a:removeRes()
a:close()
end
_B(_M,"createTabSound",5607)
function createEventTable(a)
local b={}
b["Button_back"]=function()a:closeHandler()end
b["Image_left"]=function()a:leftHandler()end
b["Image_right"]=function()a:rightHandler()end
b["Button_change"]=function()a:changeArmHanlder()end
b["Button_discharge"]=function()a:disChangeArmHandler()end
b["Panel_cover_tab"]=function()end
return b
end
_B(_M,"backPanel",1272)
function getName(a)return g.panelNameConst.counsellorArmMainPanel end end)
_R("game/modules/counsellorArm/CounsellorArmProxy",function(...) module(...,_SC"BaseProxy",_PS)
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function toString()return"CounsellorProxy"end
_B(_M,"essentialData",37)
function levelUp(a,b,c,d)
if b:isCanUpLevel(true)then
local e=b.reinforce_level
g.network:sendMsg("forge.upgradeCounsellorEquip",function(a)
local c=a["level"]
b:setReinforceLevel(c)
if b.formationPos then
local f=b:getCounsellorInfo()
f:setCalculateFlag()
f:_calculateAttr()
end
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.COUNSELLOR_ARM_UPDATE)
if d then d(c-e)end
end,{b.id,c})
return true
end
end
function starUp(a,b,c)
if b:isCanUpStar(true)then
g.network:sendMsg("forge.upgradeCounsellorEquipStar",function(a)
local d,e,f=nil,0,nil
if b.formationPos then
d=b:getCounsellorInfo()
e=d:getMinStarOfArms()
f=g.databaseManager.counsellorArmResonReader:getCurLv(e)
end
b:setAdvanceLevel(b.advance_level+1)
if b.formationPos then
local h=b:getCounsellorInfo()
h:setCalculateFlag()
h:_calculateAttr()
local i=h and h:getArmNum()or 0
if i==4 then
local j=h:getMinStarOfArms()
local k=g.databaseManager.counsellorArmResonReader:getCurLv(j)
if k>f then
local l=g.databaseManager.counsellorArmResonReader:getGiftIdByLevel(k)
local m=l[2]
local n=l[1]
g.moduleManager.open(g.panelNameConst.counsellorResonDonePanel,
{info={
unLockGiftId=m,
unLockArmLv=n,
oldLv=f,
newLv=k
}})
end
end
end
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.COUNSELLOR_ARM_UPDATE)
if c then c()end
end,{b.id})
return true
end
end
function sendAddCounsellorArm(a,b,c)
local d=g.mainData.heroFormationData.counsellor[b]
if not d or not d:getCounsellorItem()then
return
end
g.network:sendMsg("counsellor.addEquip",function(a,b)
d:addArm(c)
sendNotification(g.noteConst.COUNSELLOR_ADD_ARMING_OK)
sendNotification(g.noteConst.FORMATION_COUNSELLOR_CHG_OK)
FormationTipUtil:showFcTip()
end,{d:getCounsellorItem().id,c.type,c["id"]})
end
function sendGrabCounsellorArm(a,b,c)
local d=g.mainData.heroFormationData.counsellor[b]
if not d or not d:getCounsellorItem()then
return
end
local e=g.mainData.heroFormationData.counsellor[c.formationPos]
if not e or not e:getCounsellorItem()then
return
end
g.network:sendMsg("counsellor.transferEquip",function(a,b)
e:removeArm(c.type)
d:addArm(c)
sendNotification(g.noteConst.COUNSELLOR_ADD_ARMING_OK)
sendNotification(g.noteConst.FORMATION_COUNSELLOR_CHG_OK)
FormationTipUtil:showFcTip()
end,{d:getCounsellorItem().id,e:getCounsellorItem().id,c.type})
end
function sendRemoveCounsellorArm(a,b,c)
local d=g.mainData.heroFormationData.counsellor[b]
if not d or not d:getCounsellorItem()or not d:getArm(c)then
return
end
local e=d:getArm(c)
if(g.mainData.bagData:checkBagIsFullByTid(e["dbItem"]["id"]))then
return
end
g.network:sendMsg("counsellor.removeEquip",function(a,b)
d:removeArm(e.type)
sendNotification(g.noteConst.COUNSELLOR_ADD_ARMING_OK)
sendNotification(g.noteConst.FORMATION_COUNSELLOR_CHG_OK)
FormationTipUtil:showFcTip()
end,{d:getCounsellorItem().id,e.type})
end end)
_R("game/modules/counsellorArm/CounsellorArmSelectItem",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
CounsellorArmItemIcon=_RS"itemIcon.CounsellorArmItemIcon"
CounsellorArmProxy=_RM"counsellorArm.CounsellorArmProxy"
ArmUtil=_RM"arm.ArmUtil"
arm=nil
formationPos=nil
callback_close=nil
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSize(468,140))
a.proxy=CounsellorArmProxy:ins()
a.formationPos=a.proxy.armSelectPanel_formationPos
a:initLayout()
end
function initLayout(a)
local b=g.baseJsonUI:new("UI_heroFormation_counsellor_equipChooseItem")
b:addEvent(a:createEventTable())
b:addTouchBeginSoundMap(a:createTabSound())
a:addChild(b)
a.itemName=b:getUIByName("Label_name")
a.label_level=b:getUIByName("Label_level")
a.label_hero=b:getUIByName("Label_hero")
a.image_frame=b:getUIByName("Image_frame")
a.image_bg=b:getUIByName("Image_bg")
a.button_equip=b:getUIByName("Button_equip")
a.button_equip:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
b:getUIByName("Image_frame"):setTouchEnabled(true)
end
_B(_M,"createEventTable",4194,"createTabSound",1319)
function onTouchIcon(a)
if(a.arm["dbItem"])then
g.moduleManager.open(g.panelNameConst.counsellorArmMainPanel,{a.arm,nil,["only_show_armInfo"]=true})
end
end
function addArmHandler(a)
if(a.arm["dbItem"]==nil)then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a.arm["id"]})
if(a.callback_close)then a.callback_close()end
return
end
local b=a.arm.type
if(b==1 or b==2 or b==3 or b==4)then
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_207,true)==false)then
return
end
end
if not a.arm["formationPos"]then
a.proxy:sendAddCounsellorArm(a.formationPos,a.arm)
else
a.proxy:sendGrabCounsellorArm(a.formationPos,a.arm)
end
end
function setLinkData(a,b)
a.itemName:setText(b["name"])
a.itemName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b["quality"])))
a.label_hero:setText(" ")
a.button_equip:setTitleText(lang("arm_24"))
a.button_equip:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal_press.png")
a:addIcon(b["id"])
a:addAttr(b["base_ids"])
if(b["type"]==7 or b["type"]==9)then
a.label_level:setText(lang("arm_25"))
else
a.label_level:setText("LV.1")
end
end
_B(_M,"setRecordLabelLevel",36)
function setArmLabelLevel(a,b)a.label_level:setText("LV."..b["reinforce_level"])end
function setData(a,b)
if(b["dbItem"]==nil)then
a.arm=b
a:setLinkData(b)
return
end
a.itemName:setText(b["dbItem"]["name"])
a.itemName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b["dbItem"]["quality"])))
a:setArmLabelLevel(b)
a:addIcon(b)
local c=b:getCounsellorItem()
local d=nil
if(c)then
d=string.format(lang("arm_28"),c:getName())
else
d=" "
end
a.label_hero:setText(d)
a.arm=b
a:addAttr(a.arm["attrList"])
if(a.arm["formationPos"])then
a.button_equip:setTitleText(lang("arm_30"))
a.button_equip:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal.png")
else
a.button_equip:setTitleText(lang("arm_31"))
a.button_equip:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal_press.png")
end
end
function addIcon(a,b)
if type(b)=="number"then
return
end
if(a._itemIcon)then
a._itemIcon:removeFromParentAndCleanup(true)
a._itemIcon=nil
end
local c=CounsellorArmItemIcon:new()
c:setItemInfo(b,100)
c:showNewTip()
c:showStar()
a._itemIcon=c
a.image_frame:addChild(c)
end
_B(_M,"addAttr",3627,"createAttribute",6882)
function createLabel(a,b,c)
local d=Label:create()
d:setFontSize(22)
d:setColor(ccc3(0xff,0xc8,0x5c))
d:setAnchorPoint(ccp(0,0))
d:setText(lang("translate_1060")..g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
local e=Label:create()
e:setFontSize(22)
e:setColor(ccc3(0xff,0xf8,0xd0))
e:setAnchorPoint(ccp(0,0))
e:setText(g.databaseManager.affixReader:getShowValue(b,c))
local f=Layout:create()
f:setSize(CCSizeMake(130,24))
f:addChild(d)
e:setPositionX(110)
f:addChild(e)
return f
end
_B(_M,"dispose",1546,"createInstance",239) end)
_R("game/modules/counsellorArm/CounsellorArmSelectPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmUtil=_RM"arm.ArmUtil"
CounsellorArmSelectItem=_RM"counsellorArm.CounsellorArmSelectItem"
ArmSelectTitleItem=_RM"arm.ArmSelectTitleItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ListViewWithTitleLineAdapter=_RU"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"
ListViewTitleDto=_RS"ListViewTitleDto"
CounsellorArmProxy=_RM"counsellorArm.CounsellorArmProxy"
cellClass=nil
cellHeight=nil
titleCellHeight=30
function ctor(a,b,c)
super.ctor(a,b,c)
a.formationPos,a.bagArms,a.heroArms=c[1],c[2],c[3]
CounsellorArmProxy:ins().armSelectPanel_formationPos=a.formationPos
a.type=c["type"]
a.cellClass=CounsellorArmSelectItem
a.cellHeight=165
a.heroInfo=g.mainData.heroFormationData:getHeroInfo(a.formationPos)
a:regNote()
a:initLayout()
a:setOutSideClose(true)
end
function regNote(a)
regNotification(g.noteConst.COUNSELLOR_ADD_ARMING_OK,a.close,a)
regNotification(g.noteConst.HERO_TRANSFER_ARMING_OK,a.close,a)
end
function removeNote(a)
removeNotification(g.noteConst.COUNSELLOR_ADD_ARMING_OK,a)
removeNotification(g.noteConst.HERO_TRANSFER_ARMING_OK,a)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_armChoose")
a.panel:addEvent(a:createEventTable())
a:addWidget(a.panel)
a.checkBox=a.panel:getUIByName("CheckBox_12")
a.checkBox:setSelectedState(false)
a.listView=ListViewWithTitleLineAdapter:new()
a.listView:regUI(a.panel:getUIByName("ListView_10"),a.cellClass,a.cellHeight,ArmSelectTitleItem,titleCellHeight,0,2,468)
a.listView:regCellCreater(a.cellCreater,a)
a.listView:resetData(a:getArms())
end
function cellCreater(a,b,c)
local d=a.listView:getCellByCellTypeFromPool("CounsellorArmSelectItem")
if d~=nil then
return d
end
d=a.cellClass:new()
d:setCellType("CounsellorArmSelectItem")
d.callback_close=function()a:close()end
return d
end
_B(_M,"setArms",4772)
function sortArm(a,b)
if(a["dbItem"]["quality"]>b["dbItem"]["quality"])then
return true
elseif(a["dbItem"]["quality"]<b["dbItem"]["quality"])then
return false
elseif(a["advance_level"]>b["advance_level"])then
return true
elseif(a["advance_level"]<b["advance_level"])then
return false
elseif(a["reinforce_level"]>b["reinforce_level"])then
return true
elseif(a["reinforce_level"]<b["reinforce_level"])then
return false
end
return false
end
function getBagArms(a)
local b={}
if(a.bagArms)then
for c,d in pairs(a.bagArms)do
table.insert(b,d)
end
end
table.sort(b,a.sortArm)
local e=ListViewTitleDto:new()
e:setData(lang("arm_32"))
table.insert(b,1,e)
return b
end
function getArms(a)
local b={}
local c={}
local d={}
if(a.heroArms)then
for e,f in pairs(a.heroArms)do
if(f.formationPos~=a.formationPos)then
table.insert(c,f)
end
end
end
if(a.bagArms)then
for g,h in pairs(a.bagArms)do
table.insert(d,h)
end
end
table.sort(c,a.sortArm)
table.sort(d,a.sortArm)
local i=ListViewTitleDto:new()
i:setData(lang("arm_32"))
table.insert(b,i)
for j,k in ipairs(d)do
table.insert(b,k)
end
local l=ListViewTitleDto:new()
l:setData(lang("arm_34"))
table.insert(b,l)
for m,n in ipairs(c)do
table.insert(b,n)
end
return b
end
function getLinkArm(a)
local b=g.databaseManager.heroEquipLinkReader:getRecordByLevel(g.mainData.userdata.level)
local c=b["arm_ids"]
if(a.type==7)then
local d=a.heroInfo["record"]["awake_arm"][1]
if(d)then
local e=g.itemFactory:getRecord(d)
return e
end
end
for f,h in ipairs(c)do
if(h[1]==a.type)then
local i=g.itemFactory:getRecord(h[2])
return i
end
end
end
_B(_M,"createEventTable",2649)
function onCheckBox(a)a:setArms()end
_B(_M,"dispose",166)
function getName(a)return g.panelNameConst.counsellorArmSelectPanel end end)
_R("game/modules/counsellorArm/CounsellorArmStarOkPanel",function(...) module(...,_SM"pet.component.PetAdvanceOkPanel",_PS)
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
CounsellorAdvanceStarView=_RM"counsellor.component.CounsellorAdvanceStarView"
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_petDetail_progressItem")
a:addWidget(a.panel)
a.labelName1=a.panel:getUIByName("Label_name1")
a.Image_xuhua=a.panel:getUIByName("Image_xuhua")
a.pl_star2=a.panel:getUIByName("Panel_star2")
a.pl_star1=a.panel:getUIByName("Panel_star1")
a.img_pointBig=a.panel:getUIByName("Image_pointBig")
a.pl_star1_out=a.panel:getUIByName("Panel_panelStar1_out")
g.util.addLabelStrokeHex(a.labelName1,"000000")
a.title=a.panel:getUIByName("Image_title")
a.image_bg_attr=a.panel:getUIByName("Image_bg_attr")
a.image_shadow=a.panel:getUIByName("Image_shadow")
a.label_unlock=a.panel:getUIByName("Label_unlock")
a.image_bg_des=a.panel:getUIByName("Image_bg_des")
a.label_des=a.panel:getUIByName("Label_des")
a.panel_hero=a.panel:getUIByName("Panel_hero")
a.panel_up=a.panel:getUIByName("Panel_up")
a.panel_gift=a.panel:getUIByName("Panel_gift")
a.panel_skill=a.panel:getUIByName("Panel_skill")
g.util.addLabelStrokeHex(a.label_unlock,"5c3320")
a._dialogLbl=DialogTyper:new()
a._dialogLbl:regLabel(a.label_des)
for b=1,4 do
a[string.format("label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_attrName%s",b))
a[string.format("label_attrBefore%s",b)]=a.panel:getUIByName(string.format("Label_attrBefore%s",b))
a[string.format("label_attrAfter%s",b)]=a.panel:getUIByName(string.format("Label_attrAfter%s",b))
a[string.format("image_point%s",b)]=a.panel:getUIByName(string.format("Image_point%s",b))
a[string.format("label_num%s",b)]=a.panel:getUIByName(string.format("Label_num%s",b))
a[string.format("image_add%s",b)]=a.panel:getUIByName(string.format("Image_add%s",b))
end
a.panel_attr1=a.panel:getUIByName("Panel_attr1")
a.panel_attr2=a.panel:getUIByName("Panel_attr2")
a.panel_attr3=a.panel:getUIByName("Panel_attr3")
a.panel_attr4=a.panel:getUIByName("Panel_attr4")
a.panel_add=a.panel:getUIByName("Panel_add")
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_shengxingchenggong"))
a.star1=CounsellorAdvanceStarView:new()
a.star2=CounsellorAdvanceStarView:new()
a.star1:regUI(a.pl_star2,200)
a.star2:regUI(a.pl_star1,200)
end
_B(_M,"parseArgs",936)
function _creatImage(a)
local b=BaseItemBigIcon:new()
b:setItemInfo(a.item)
return b
end
_B(_M,"addArmatureFirst",6828)
function addArmature(a)
local b=a:_creatImage()
b:setPosition(ccp(170,80))
a.panel_hero:addChild(b)
b:setVisible(false)
local c=function()
b:setVisible(true)
b:setScale(0.52)
end
local d=function()
b:setVisible(false)
local c=BaseItemBigIcon:new()
c:setItemInfo(a.item)
c:setScale(1.15)
c:setPosition(ccp(160,100))
a.panel_hero:addChild(c)
end
local e=CCArray:create()
e:addObject(CCDelayTime:create(62/60))
e:addObject(CCCallFunc:create(c))
e:addObject(CCScaleTo:create(8/60,2))
e:addObject(CCScaleTo:create(33/60,2.5))
e:addObject(CCScaleTo:create(6/60,1))
e:addObject(CCCallFunc:create(d))
b:runAction(CCSequence:create(e))
end
function updateValue(a)
local b=a.item.advance_level
local c=a.item.dbItem
local d=g.databaseManager.affixReader
a.star1:setStarNum(b-1)
a.star2:setStarNum(b)
local e
local f=c.star_gift[b+1]
if f and f~=0 then
e={}
e={type=1}
e.gift_id=f
else
end
if(e)then
a.haveGift=true
local h
h=g.databaseManager.herogiftReader:getRowById(e.gift_id)
a.des=h["des"]
a.label_unlock:setText(h["name"])
a.label_des:setText(" ")
else
a.panel_gift:setVisible(false)
end
local i=c.star_att
local j=g.databaseManager.counsellorArmInfoReader:getStarAttr(i,b)
local k=g.databaseManager.counsellorArmInfoReader:getStarAttr(i,b-1)
local l=a.item.attrList
a.attr_add={}
for m=1,4 do
local n=a[string.format("label_attrName%s",m)]
local o=a[string.format("label_attrBefore%s",m)]
local p=a[string.format("label_attrAfter%s",m)]
local q=a[string.format("label_num%s",m)]
local r=a[string.format("image_point%s",m)]
local s=a[string.format("image_add%s",m)]
local t=l[m]
if(t)then
local u=t[1]
local v=(j[u]or 0)-(k[u]or 0)
local w=t[2]
local x=w-v
local y=lang("translate_1060")..d:getName(u)
n:setText(y)
o:setText(x)
p:setText(w)
q:setText(0)
a.attr_add[m]=v
else
n:setVisible(false)
o:setVisible(false)
p:setVisible(false)
q:setVisible(false)
r:setVisible(false)
s:setVisible(false)
end
end
end
_B(_M,"playSkillAction",2)
function playEffect(a)super.super.playEffect(a)end
function getName(a)return g.panelNameConst.counsellorArmStarOkPanel end end)
_R("game/modules/counsellorArm/bag/BagCounsellorArmCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ArmConst=_RC"ArmConst"
CounsellorArmItemIcon=_RS"itemIcon.CounsellorArmItemIcon"
BagCounsellorArmProxy=_RM"counsellorArm.bag.BagCounsellorArmProxy"
_data=nil
function ctor(a)
super.ctor(a)
a.proxy=BagCounsellorArmProxy:ins()
a.panel=g.baseJsonUI:new("UI_cuonsellor_equip_bag_cell")
a.panel_attr=a.panel:getUIByName("Panel_attribute")
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_level=a.panel:getUIByName("Label_level")
a.lb_owner=a.panel:getUIByName("Label_tips")
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a.lb_name:setText(b.dbItem.name)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a.lb_level:setText(string.format("LV.%s",b.reinforce_level))
local d=a._data:getCounsellorItem()
if d then
a.lb_owner:setVisible(true)
a.lb_owner:setText(string.format(lang("bag_equip"),d:getName()))
else
a.lb_owner:setVisible(false)
end
a:addAttrPanel()
a:addItemIcon(b)
end
function addAttrPanel(a)
if a._attrPanel==nil then
a:createAttribute(a._data["attrList"])
else
a:clearAttrPanel()
a:addAttrPanel()
end
end
function addItemIcon(a,b)
if a.itemIcon==nil then
a.itemIcon=CounsellorArmItemIcon:new()
a.itemIcon:setItemInfo(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
a.itemIcon:setPosition(ccp(a.img_icon:getPositionX(),a.img_icon:getPositionY()))
a.itemIcon:showNewTip()
a.itemIcon:showStar()
a:addChild(a.itemIcon)
a.itemIcon:setTouchEnabled(true)
a.itemIcon:addTouchEventListener(function(b,c)a:iconSelected(b,c)end)
else
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
a:addItemIcon(b)
end
end
function iconSelected(a,b,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
g.moduleManager.open(g.panelNameConst.counsellorArmMainPanel,{a._data})
end
end
_B(_M,"clearAttrPanel",1548,"createAttribute",7234,"createLabel",7738,"setSelected",2,"cancelSelected",2) end)
_R("game/modules/counsellorArm/bag/BagCounsellorArmFragmentCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BagCounsellorArmProxy=_RM"counsellorArm.bag.BagCounsellorArmProxy"
BagConsts=_RM"bag.BagConst.BagConsts"
_data=nil
function ctor(a)
super.ctor(a)
a.proxy=BagCounsellorArmProxy:ins()
a.panel=g.baseJsonUI:new("UI_cuonsellor_equip_fragment_cell")
a.img_icon=a.panel:getUIByName("Image_item")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_notenough=a.panel:getUIByName("Label_tips")
a.lb_num=a.panel:getUIByName("Label_num")
a.bt_show=a.panel:getUIByName("Button_show")
a.lb_count=a.panel:getUIByName("Label_count")
a.bt_show:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.lb_num:setColor(ccc3(0xff,0xff,0xff))
a.lb_count:setColor(ccc3(0xbf,0xa2,0x75))
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addEvent(a:createEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",6587,"addArmature",3318,"removeArmature",2235,"createArmature",4933,"composeStatus",7692,"createEvent",2640,"createTabSound",1971)
function btCallBack(a)
if a.bt_show:getTitleText()==lang("zyl_bag_8")then
a:compose(1)
elseif a.bt_show:getTitleText()==lang("zyl_bag_9")then
a:go()
elseif a.bt_show:getTitleText()==lang("zyl_bag_7")then
g.moduleManager.open(g.panelNameConst.bagFragmentCompose,{data=a._data,composeData=a._data.counsellorArmDbItem,cb=function(b)a:compose(b)end})
end
end
function compose(a,b)
if g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_COUNSELLOR_ARM)==false then
a.proxy:composeArm(a._data.templateId,b,a._data.dbItem.composit_id)
end
end
_B(_M,"go",2927,"addItemIcon",7191,"setSelected",2,"cancelSelected",2) end)
_R("game/modules/counsellorArm/bag/BagCounsellorArmPanel",function(...) module(...,_SM"bag.BaseBagPanel",_PS)
BagCounsellorArmProxy=_RM"counsellorArm.bag.BagCounsellorArmProxy"
BagCounsellorArmCell=_RM"counsellorArm.bag.BagCounsellorArmCell"
BagCounsellorArmFragmentCell=_RM"counsellorArm.bag.BagCounsellorArmFragmentCell"
armFlag=nil
armFragmentFlag=nil
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=BagCounsellorArmProxy:ins()
a._index=c and c.index or 1
a:initLayout()
a.armFlag=true
a.armFragmentFlag=true
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_cuonsellor_equip_bag")
a.listview=a.panel:getUIByName("ListView_show")
a.listview2=a.panel:getUIByName("ListView_show1")
a.btnEquipment=a.panel:getUIByName("Button_arm")
a.btnFragment=a.panel:getUIByName("Button_armFragment")
a.panel_openGrid=a.panel:getUIByName("Panel_openGrid")
a.lb_limit=a.panel:getUIByName("Label_limit")
a.lb_limit_has=a.panel:getUIByName("Label_limitNum1")
a.lb_limit_max=a.panel:getUIByName("Label_limitNum2")
a.bt_refinery=a.panel:getUIByName("Button_refinery")
a.bt_cell=a.panel:getUIByName("Button_sell")
a.bt_add=a.panel:getUIByName("Button_addLimit")
g.util.addLabelStroke(a.lb_limit,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_limit_has,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_limit_max,ccc3(0,0,0))
a.bt_refinery:enableTitleStroke(ccc3(0x5c,0x33,0x22),1,true)
a:addWidget(a.panel)
a:setBlackBg()
a.bt_refinery:setTitleOffsetPosition(ccp(20,0))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:panelReady()
a._bt_refinery_posX=a.bt_refinery:getPositionX()
a._bt_add_posX=a.bt_add:getPositionX()
a._bt_cell_posX=a.bt_cell:getPositionX()
a:change_bt()
end
function change_bt(a)
a.bt_add:setPositionX(a._bt_add_posX)
a.bt_refinery:setPositionX(a._bt_refinery_posX)
a.bt_cell:setPositionX(a._bt_cell_posX)
a.bt_refinery:setVisible(false)
a.bt_cell:setVisible(false)
end
_B(_M,"createTabEvent",5896,"createTabSound",5110,"initOthers",4844,"onButtonCompose",6662)
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,BagCounsellorArmCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
a._listViewAdapter2=ListViewWithBaseCellAdapter:new()
a._listViewAdapter2:regUI(a.listview2,BagCounsellorArmFragmentCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
end
_B(_M,"regNote",226,"removeNote",227)
function initBtnInfo(a)
a.btnEquipment:setTitleText(lang("ui_4152"))
a.btnEquipment:setTag(BagConsts.BUTTONCOUNSELLORARM)
a.btnFragment:setTitleText(lang("ui_4153"))
a.btnFragment:setTag(BagConsts.BUTTONCOUNSELLORARMFRAGMENT)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.btnEquipment]=function()a:onBtnCallback()end
b[a.btnFragment]=function()a:onBtnCallback()end
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.btnEquipment)
a:updateGridStatus()
end
_B(_M,"changeSelectedBt",4165)
function updateGridStatus(a)
local b=a.tabButtons.currentBtn:getTag()
if b==BagConsts.BUTTONCOUNSELLORARM then
local c=a.proxy:getCurrentGridNumByBagType(BagConsts.BAG[b])
local d=a.proxy:getGridMaxNum(BagConsts.BAG[b])
a.lb_limit_has:setText(c)
a.lb_limit_max:setText("/"..d)
if c<d then
a.lb_limit_has:setColor(ccc3(0x42,0xcd,0x46))
else
a.lb_limit_has:setColor(ccc3(0xdc,0x37,0x37))
end
end
end
function updateRedPoint(a)
local b=g.mainData.bagData:checkCounsellorArmFragmentPoint()
if a.redIcon==nil and b then
a.redIcon=a:createRedIcon()
a.btnFragment:addChild(a.redIcon)
a.redIcon:setPositionX(a.redIcon:getPositionX()+61)
a.redIcon:setPositionY(a.redIcon:getPositionY()-25)
elseif a.redIcon and b==false then
a.redIcon:removeFromParentAndCleanup(true)
a.redIcon=nil
end
end
function onBtnCallback(a)
local b=a.tabButtons.currentBtn:getTag()
if b==BagConsts.BUTTONCOUNSELLORARMFRAGMENT then
a.panel_openGrid:setVisible(false)
a.bt_refinery:setVisible(false)
a.bt_cell:setVisible(false)
a.bt_add:setVisible(false)
a.listview:setVisible(false)
a.listview2:setVisible(true)
else
a.panel_openGrid:setVisible(true)
a.bt_cell:setVisible(false)
a.bt_refinery:setVisible(false)
a.bt_add:setVisible(true)
a.listview:setVisible(true)
a.listview2:setVisible(false)
end
a:updateRedPoint()
if b==BagConsts.BUTTONCOUNSELLORARM then
a._listViewAdapter:resetData(a:updateData())
a.armFlag=false
a:_startMotion()
elseif b==BagConsts.BUTTONCOUNSELLORARMFRAGMENT then
a._listViewAdapter2:resetData(a:updateData())
a.armFragmentFlag=false
a:_startMotion()
else
a:updateData()
end
end
_B(_M,"updateData",4633)
function update_Items(a)
local b=a.tabButtons.currentBtn:getTag()
if b==BagConsts.BUTTONCOUNSELLORARMFRAGMENT then
a._listViewAdapter2:resetData(a:updateData())
a._listViewAdapter:resetData(a.proxy:getItemTbByBagType("counsellor_equip"))
else
a._listViewAdapter:resetData(a:updateData())
a._listViewAdapter2:resetData(a.proxy:getItemTbByBagType("counsellor_equip_fragment"))
end
a:updateGridStatus()
end
_B(_M,"dispose",4745)
function getName(a)return g.panelNameConst.bagCounsellorArmPanel end end)
_R("game/modules/counsellorArm/bag/BagCounsellorArmProxy",function(...) module(...,_SM"bag.BaseBagProxy",_PS)
RaffleConst=_RC"RaffleConst"
currentSelectedCellId=nil
currentSelectedCell=nil
_ins=nil
_B(_M,"ins",951,"ctor",223,"composeArm",4820,"onComposeArm",5586)
function composeArmMethodName(a)return"exchange.composeCounsellorEquip"end
_B(_M,"isOpenQuickComposeArm",6) end)
_R("game/modules/counsellorArm/component/CounsellorArmAdvanceUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
GodAnimalProgressItemSlot=_RM"godAnimal.component.GodAnimalProgressItemSlot"
GodAnimalProxy=_RM"godAnimal.GodAnimalProxy"
CounsellorArmStarGiftDesItem=_RM"counsellorArm.component.CounsellorArmStarGiftDesItem"
CounsellorAdvanceStarView=_RM"counsellor.component.CounsellorAdvanceStarView"
CounsellorArmProxy=_RM"counsellorArm.CounsellorArmProxy"
godAnimalMainPanel=nil
panel=nil
function ctor(a)
a.proxy=CounsellorArmProxy:ins()
a:initLayout()
a:regNote()
end
_B(_M,"regNote",1430,"removeNote",841)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_cuonsellor_equip_star")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.pl_star=a.panel:getUIByName("Panel_star")
a.label_num1=a.panel:getUIByName("Label_num1")
a.label_des=a.panel:getUIByName("Label_max")
a.image_skill=a.panel:getUIByName("Image_unlockSkill")
a.label_skillName=a.panel:getUIByName("Label_skillName")
a.label_levelRequire=a.panel:getUIByName("Label_levelRequire")
a.label_levelRequire:setVisible(true)
a.listViewDes=a.panel:getUIByName("ListView_skill_show")
a.giftDes=CounsellorArmStarGiftDesItem:new()
a.giftDes:setText("")
a.listViewDes:pushBackCustomItem(a.giftDes)
a.label_num1:setText(" ")
for b=1,4 do
a[string.format("label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_att_name%s",b))
a[string.format("label_att_old%s",b)]=a.panel:getUIByName(string.format("Label_att_old%s",b))
a[string.format("label_att_new%s",b)]=a.panel:getUIByName(string.format("Label_att_new%s",b))
a[string.format("image_point%s",b)]=a.panel:getUIByName(string.format("Image_point%s",b))
end
a.button_starUp=a.panel:getUIByName("Button_starUp")
a.button_starUp:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a:initSlot()
a.star1=CounsellorAdvanceStarView:new()
a.star2=CounsellorAdvanceStarView:new()
a.star1:regUI(a.pl_star,180)
end
function createEventTable(a)
local b={}
b["Button_starUp"]=function()a:onButtonStarUp()end
b["Image_star_frame1"]=function()a:onTouchSlot1()end
return b
end
function createTabSound(a)
local b={}
b["Button_starUp"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_star_frame1"]=58
return b
end
_B(_M,"setArm",1243,"update",1243)
function onBagChange(a)
local b=a.item.advance_level+1
if a.item:starLimit()==a.item.advance_level then
a.label_num1:setVisible(false)
a["slot_1"]._ui:setVisible(false)
return
end
local c=a.record["star_cost"][b][2]
a["slot_1"]:addContent(a.item_id_1)
a["slot_1"]._ui:setVisible(true)
a.label_num1:setVisible(true)
local d=g.mainData.bagData:getNumByTempId(a.item_id_1)
a.label_num1:setText(string.format("%s/%s",d,c))
local e=d<c
a["slot_1"]:setIconOpacity(e)
if(e)then
a.label_num1:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_num1:setColor(ccc3(0xce,0xba,0xad))
end
end
function updateValue(a)
a.record=a.item.dbItem
a.isStarMax=a.item.advance_level>=a.item:starLimit()
if a.isStarMax then
a:updateValue_max()
else
a:updateValue_normal()
end
a:updateGift()
end
_B(_M,"updateGift",2)
function updateValue_max(a)
local b=a.item.advance_level
if a.item:starLimit()==b then
a.label_num1:setVisible(false)
a["slot_1"]._ui:setVisible(false)
end
a.star1:setStarNum(a.item.advance_level)
a.label_des:setVisible(a.isStarMax)
for c=1,4 do
local d=a[string.format("label_attrName%s",c)]
local e=a[string.format("label_att_old%s",c)]
local f=a[string.format("label_att_new%s",c)]
local h=a[string.format("image_point%s",c)]
local i=a.item:starLimit()>b
f:setVisible(i)
h:setVisible(i)
local j=a.item.attrListStar[c]
if j then
local k=g.databaseManager.affixReader:getName(j[1])
local l=a.item:getNextStarAttr(j[1])
d:setText(k)
e:setText(g.databaseManager.affixReader:getShowValue(j[1],j[2]))
f:setText("")
else
d:setText(" ")
e:setText(" ")
f:setText(" ")
end
end
a.label_levelRequire:setText("")
a.image_skill:setVisible(false)
a.giftDes:setText("")
end
function updateValue_normal(a)
local b=a.item["dbItem"]
a.label_des:setVisible(a.isStarMax)
local c=a.item.advance_level+1
if c>=a.item:starLimit()then
c=a.item:starLimit()
end
a.item_id_1=a.record["star_cost"][c][1]
local d=a.record["star_cost"][c][2]
a["slot_1"]:addContent(a.item_id_1)
a["slot_1"]._ui:setVisible(true)
a.label_num1:setVisible(true)
local e=g.mainData.bagData:getNumByTempId(a.item_id_1)
a.label_num1:setText(string.format("%s/%s",e,d))
local f=e<d
a["slot_1"]:setIconOpacity(f)
if(f)then
a.label_num1:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_num1:setColor(ccc3(0xce,0xba,0xad))
end
a.star1:setStarNum(a.item.advance_level)
local h=a.record.lv_up_att
local i=g.databaseManager.counsellorArmInfoReader:getStarAttr(h,c)
local j=g.attrUtil:getAttrList(i)
table.sort(j,function(a,b)
if(a[1]>101)and(b[1]>101)and(a[1]<120)and(b[1]<120)then
return(a[1]%10%7)<(b[1]%10%7)
elseif(a[1]<=101 or a[1]>=120)and(b[1]<=100 or b[1]>=120)then
return a[1]<b[1]
else
return(a[1]>101)and(a[1]<120)
end
end)
for k=1,4 do
local l=a[string.format("label_attrName%s",k)]
local m=a[string.format("label_att_old%s",k)]
local n=a[string.format("label_att_new%s",k)]
local o=a[string.format("image_point%s",k)]
n:setVisible(true)
o:setVisible(true)
local p=j[k]
if p then
local q=g.databaseManager.affixReader:getName(p[1])
local r=a.item:getNextStarAttr(p[1])
l:setText(q)
m:setText(g.databaseManager.affixReader:getShowValue(p[1],(a.item.attrMapStar[p[1]]or 0)))
n:setText(g.databaseManager.affixReader:getShowValue(p[1],(r or 0)+(a.item.attrMapStar[p[1]]or 0)))
else
l:setText(" ")
m:setText(" ")
n:setText(" ")
end
end
if a.item.reinforce_level>=a.item["dbItem"]["star_need_level"][c]then
a.label_levelRequire:setColor(ccc3(0x2f,0xf1,0x35))
a.label_levelRequire:setText("")
else
a.label_levelRequire:setColor(ccc3(0xff,0x1e,0x1e))
a.label_levelRequire:setText(string.format(lang("pet_4"),a.item["dbItem"]["star_need_level"][c]))
end
local s=a.record.star_gift[c+1]
if s==0 then
s=a.record.star_gift_new[c+1]
end
a.image_skill:setVisible(true)
local t=g.databaseManager.herogiftReader:getRowById(s)
a.label_skillName:setText(t.name)
a.giftDes:setText(t.des)
end
function updateCopper(a,b)
a.cost_copper=b
if(b==0)then
else
end
end
function onButtonStarUp(a)
a.proxy:starUp(a.item,function()
a:onStarUp()
end)
end
function onStarUp(a,b)
a:updateValue()
a.armExtMainPanel:updateBaseInfo()
g.moduleManager.open(g.panelNameConst.counsellorArmStarOkPanel,{item=a.item})
end
_B(_M,"onTouchSlot1",2928,"onTouchSlot2",2929)
function initSlot(a)
local b=GodAnimalProgressItemSlot:new()
local c=a.panel:getUIByName("Image_star_frame1")
b:regUi(c)
a["slot_1"]=b
end
function dispose(a)
a.star1:dispose()
a:removeNote()
a.panel:removeFromParentAndCleanup(true)
a.proxy=nil
super.dispose(a)
end end)
_R("game/modules/counsellorArm/component/CounsellorArmInfoUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
ArmStarMasterCell=_RU"itemsTipsUI.arm.components.ArmStarMasterCell"
ArmDetailCell=_RU"itemsTipsUI.arm.components.ArmDetailCell"
ArmRuneInfoCell=_RU"itemsTipsUI.arm.components.ArmRuneInfoCell"
ArmRuneSuitCell=_RU"itemsTipsUI.arm.components.ArmRuneSuitCell"
ArmDetailSuitCell=_RU"itemsTipsUI.arm.components.ArmDetailSuitCell"
ArmDetailInfoCell=_RU"itemsTipsUI.arm.components.ArmDetailInfoCell"
ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"
TreasureGiftPanel=_RU"itemsTipsUI.arm.components.TreasureGiftPanel"
ArmWashInfoPanel=_RU"itemsTipsUI.arm.components.ArmWashInfoPanel"
CounsellorArmResonCell=_RM"counsellorArm.component.CounsellorArmResonCell"
CounsellorArmStarGiftCell=_RM"counsellorArm.component.CounsellorArmStarGiftCell"
ArmMasterGongmingCell=_RU"itemsTipsUI.arm.components.ArmMasterGongmingCell"
ArmConst=_RC"ArmConst"
FormationProxy=_RM"formation.FormationProxy"
ArmGoldAttrItemGift=_RM"armGold.component.ArmGoldAttrItemGift"
ArmDarkGoldAttrItemGift=_RM"armDarkGold.component.ArmDarkGoldAttrItemGift"
ArmPurpleGoldAttrItemGift=_RM"armPurpleGold.component.ArmPurpleGoldAttrItemGift"
ArmPurpleGoldSuitTipsSkillItem=_RM"armPurpleGold.component.ArmPurpleGoldSuitTipsSkillItem"
ArmPurpleGoldSuitTipsAttrItem=_RM"armPurpleGold.component.ArmPurpleGoldSuitTipsAttrItem"
ArmColorGoldSuitTipsSkillItem=_RM"armColorGold.component.ArmColorGoldSuitTipsSkillItem"
ArmColorGoldSuitTipsAttrItem=_RM"armColorGold.component.ArmColorGoldSuitTipsAttrItem"
_arm=nil
_proxy=nil
_B(_M,"dispose",1402,"ctor",152,"initLayout",2903,"setArm",1227,"removeArm",1301,"addArm",2526)
function updateListView(a)
a._baseCell=ArmDetailCell:new()
local b=string.format("%s:",lang("strength_level"))
a._baseCell:setButtonStatus(true)
local c=string.format("%s/%s",a._arm.reinforce_level,a._arm:levelLimit())
a._baseCell:setData(a._arm["attrListLevel"],nil,b,c)
a._list_view:pushBackCustomItem(a._baseCell)
a.counsellorInfo=g.mainData.heroFormationData.counsellor[a._arm.formationPos]
local d=a.counsellorInfo and a.counsellorInfo:getArmNum()or 0
local e=0
if d>=4 then
e=a.counsellorInfo:getMinStarOfArms()
end
local f=g.databaseManager.counsellorArmResonReader:getCurLv(e)
local h=g.databaseManager.counsellorArmResonReader:getMaxLevel()
local i=g.databaseManager.counsellorArmResonReader:getGiftByLevel(f,h)
local j=CounsellorArmResonCell:new()
j:setData(i)
a._list_view:pushBackCustomItem(j)
a._advanceCell=ArmDetailCell:new()
local k=string.format("%s:",lang("strength_level"))
a._advanceCell:setButtonStatus(true)
local l=string.format("%s/%s",a._arm.advance_level,a._arm:starLimit())
a._advanceCell:setData(a._arm["attrListStar"],lang("armRed_3"),k,l)
a._list_view:pushBackCustomItem(a._advanceCell)
local m=CounsellorArmStarGiftCell:new()
m:setData(a._arm.dbItem,a._arm.advance_level)
a._list_view:pushBackCustomItem(m)
local n=ArmDetailInfoCell:new()
n:setData(a._arm.dbItem.des or"")
a._list_view:pushBackCustomItem(n)
do return end
if(a._arm.dbItem.if_progress or 0)==1 then
local o=string.format("%s%s",lang("advance"),lang("hero_shuxing"))
local p=string.format("%s:",lang("advance_level"))
local q=ArmDetailCell:new()
q:setButtonStatus(true)
local r=nil
if(a._is_other_view)then
r=string.format("%s/%s",a._arm.progress_level,FormationProxy:ins().heroFormationInfo:getArmProgressMax(a._arm["type"]))
else
r=string.format("%s/%s",a._arm.progress_level,a._arm:getProgressMax())
end
q:setData(a._arm["progress_attrMap"],o,p,r,
a._arm:getArmInfo(),master_id2)
a._list_view:pushBackCustomItem(q)
end
if(ArmConst.isArm(a._arm["type"])and a._arm["dbItem"]["quality"]>=6)then
local s=ArmStarMasterCell:new()
s:setData(a._arm:getArmInfo(),5)
a._list_view:pushBackCustomItem(s)
local t=ArmMasterGongmingCell:new()
t:setData(a._arm:getArmInfo(),9)
a._list_view:pushBackCustomItem(t)
if(a._arm["dbItem"]["quality"]>=7)then
local u=ArmMasterGongmingCell:new()
u:setData(a._arm:getArmInfo(),15)
a._list_view:pushBackCustomItem(u)
end
elseif(ArmConst.isTreasure(a._arm.dbItem["type"])and a._arm["dbItem"]["quality"]>=6)then
local v=ArmStarMasterCell:new()
v:setData(a._arm:getArmInfo(),6)
a._list_view:pushBackCustomItem(v)
local w=ArmMasterGongmingCell:new()
w:setData(a._arm:getArmInfo(),10)
a._list_view:pushBackCustomItem(w)
if(a._arm["dbItem"]["quality"]>=7)then
local x=ArmMasterGongmingCell:new()
x:setData(a._arm:getArmInfo(),14)
a._list_view:pushBackCustomItem(x)
end
end
if(ArmConst.isArm(a._arm["type"]))then
local y=ArmMasterGongmingCell:new()
y:setData(a._arm:getArmInfo(),8)
a._list_view:pushBackCustomItem(y)
elseif(ArmConst.isTreasure(a._arm.dbItem["type"]))then
local z=ArmMasterGongmingCell:new()
z:setData(a._arm:getArmInfo(),11)
a._list_view:pushBackCustomItem(z)
end
if(false)then
if(a._arm.dbItem["star_add"]and#a._arm.dbItem["star_add"]>0)then
local A=lang("armRed_3")
local B=lang("armRed_3")
local C=ArmDetailCell:new()
C:setButtonStatus(true)
local D=string.format("%s/%s",a._arm.star_level,#a._arm["dbItem"]["star_cost"])
C:setData(a._arm["star_attrMap"],A,B,D)
a._list_view:pushBackCustomItem(C)
end
end
if a._arm.currentWashId then
local E=ArmWashInfoPanel:new()
E:setData(a._arm.currentWashId,a._arm:canWash())
a._list_view:pushBackCustomItem(E)
end
if a._arm.dbItem.suit_id then
local F,G=a._arm:getCurSuit()
local H=ArmDetailSuitCell:new()
if g.armConst.ARMSUIT_COMPAT_ISOPEN then
local I,J,K=a._arm:getCurSuitOfCompat()
H:setDataOfCompat(I,J,K)
else
H:setData(a._arm:getSuitAttr(),a._arm.suit_record.suit_items,F,G)
end
a._list_view:pushBackCustomItem(H)
end
if#a._arm.dbItem.strength_gift>0 then
local L=TreasureGiftPanel:new()
L:setData(a._arm.dbItem.strength_gift,lang("arm_1"),a._arm.reinforce_level,lang("arm_3"))
a._list_view:pushBackCustomItem(L)
end
if#a._arm.dbItem.advanced_gift>0 then
local M=TreasureGiftPanel:new()
M:setData(a._arm.dbItem.advanced_gift,lang("arm_2"),a._arm.progress_level,lang("arm_3"))
a._list_view:pushBackCustomItem(M)
end
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_89))then
if ArmConst.isArm(a._arm.dbItem["type"])then
if a._arm["dbItem"]["star_gift"]and#a._arm["dbItem"]["star_gift"]>0 then
local N=ArmStarGiftCell:new()
N:setData(a._arm.dbItem,a._arm.star_rank)
a._list_view:pushBackCustomItem(N)
end
end
end
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_91))then
if ArmConst.isTreasure(a._arm.dbItem["type"])then
if a._arm["dbItem"]["star_gift"]and#a._arm["dbItem"]["star_gift"]>0 then
local O=ArmStarGiftCell:new()
O:setDataByTreasure(a._arm.dbItem,a._arm.star_level,a._arm.progress_level)
a._list_view:pushBackCustomItem(O)
end
end
end
local P=a._arm.dbItem.gold_gift
if(P and#P>0)then
local Q=ArmGoldAttrItemGift:new()
Q:setData(P,a._arm.gold_rank)
a._list_view:pushBackCustomItem(Q)
end
local R=a._arm.dbItem.darkGold_gift
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_143)and R and#R>0)then
local S=ArmDarkGoldAttrItemGift:new()
local T
S:setData(R,a._arm.darkGold_rank,T)
a._list_view:pushBackCustomItem(S)
end
if ArmConst.isArm(a._arm["type"])then
local U=a._arm.dbItem.purpleGold_gift
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_166)and U and#U>0)then
local V=ArmPurpleGoldAttrItemGift:new()
V:setData(U,a._arm.purpleGold_rank)
a._list_view:pushBackCustomItem(V)
end
elseif ArmConst.isTreasure(a._arm["type"])then
local W=a._arm.route
local X=a._arm.dbItem["purpleGold_gift"..W]
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_170)and X and#X>0)then
local Y=ArmPurpleGoldAttrItemGift:new()
Y:setData(X,a._arm.purpleGold_rank)
a._list_view:pushBackCustomItem(Y)
end
end
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_185)and a._arm.dbItem.after_purpleGold
and g.itemFactory:getRecord(a._arm.dbItem.after_purpleGold).colorGoldsuit_skill_id then
a:addSuperSuit()
elseif g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_166)and a._arm.dbItem.after_purpleGold
and g.itemFactory:getRecord(a._arm.dbItem.after_purpleGold).purpleGoldsuit_base_id then
a:addPurpleGoldSuit()
end
if a._arm:isColorGoldMax()and a._arm.dbItem.colorGold_union1 and#a._arm.dbItem.colorGold_union1>0 then
local Z=ArmJiBanPanel:new()
local aa=lang("jiban")
if a._arm.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE then
aa=string.format("%s%s",lang("treasure"),aa)
elseif a._arm.tempItemType==g.itemConsts.ITEM_TYPE_ARM then
aa=string.format("%s%s",lang("equip"),aa)
end
Z:setData(a._arm.dbItem.colorGold_union1,aa)
a._list_view:pushBackCustomItem(Z)
elseif a._arm:isPurpleGoldMax()and a._arm.dbItem.purpleGold_union1 and#a._arm.dbItem.purpleGold_union1>0 then
local ab=ArmJiBanPanel:new()
local ac=lang("jiban")
if a._arm.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE then
ac=string.format("%s%s",lang("treasure"),ac)
elseif a._arm.tempItemType==g.itemConsts.ITEM_TYPE_ARM then
ac=string.format("%s%s",lang("equip"),ac)
end
ab:setData(a._arm.dbItem.purpleGold_union1,ac)
a._list_view:pushBackCustomItem(ab)
elseif a._arm:isDarkGoldMax()and a._arm.dbItem.darkGold_union and#a._arm.dbItem.darkGold_union>0 then
local ad=ArmJiBanPanel:new()
local ae=lang("jiban")
if a._arm.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE then
ae=string.format("%s%s",lang("treasure"),ae)
elseif a._arm.tempItemType==g.itemConsts.ITEM_TYPE_ARM then
ae=string.format("%s%s",lang("equip"),ae)
end
ad:setData(a._arm.dbItem.darkGold_union,ae)
a._list_view:pushBackCustomItem(ad)
elseif#a._arm.dbItem.union_hero>0 then
local af=ArmJiBanPanel:new()
local ag=lang("jiban")
if a._arm.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE then
ag=string.format("%s%s",lang("treasure"),ag)
elseif a._arm.tempItemType==g.itemConsts.ITEM_TYPE_ARM then
ag=string.format("%s%s",lang("equip"),ag)
end
af:setData(a._arm.dbItem.union_hero,ag)
a._list_view:pushBackCustomItem(af)
end
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_144)and ArmConst.isArm(a._arm["type"])and a._arm.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_ORANGE then
local ah=ArmRuneInfoCell:new()
ah:setData(a._arm)
a._list_view:pushBackCustomItem(ah)
if a._arm.formationPos then
local ai=ArmRuneSuitCell:new()
ai:setData(a._arm,a._arm:getArmInfo())
a._list_view:pushBackCustomItem(ai)
end
end
local aj=ArmDetailInfoCell:new()
aj:setData(a._arm.dbItem.des or"")
a._list_view:pushBackCustomItem(aj)
end
_B(_M,"addPurpleGoldSuit",8293)
function addSuperSuit(a)
local b=g.itemFactory:getRecord(a._arm.dbItem.after_purpleGold or a._arm.dbItem.id)
local c={}
local d=g.mainData.heroFormationData:getArmInfo(a._arm.formationPos)
local e=b.purpleGoldsuit_skill_id
local f=b.purpleGoldsuit_base_id
local h=g.baseJsonUI:new("UI_arm_purpleGold_skill")
a._list_view:pushBackCustomItem(h)
local i=g.databaseManager.suitReader:getRowById(e)
local j=i.lock_num
for k,l in ipairs(j)do
for m,n in ipairs(i["super_herogift"..k])do
local o=ArmPurpleGoldSuitTipsSkillItem:new()
local p=d and d.superSuitSkillMap[l]and d.superSuitSkillMap[l][1]==e
o:setData({record=g.databaseManager.herogiftReader:getRowById(n),suitNum=l,isActivated=p==true})
a._list_view:pushBackCustomItem(o)
end
end
e=b.colorGoldsuit_skill_id
i=g.databaseManager.suitReader:getRowById(e)
j=i.lock_num
for q,r in ipairs(j)do
for s,t in ipairs(i["super_herogift"..q])do
local u=ArmColorGoldSuitTipsSkillItem:new()
local v=d and d.superSuitSkillMap[r]and d.superSuitSkillMap[r][1]==e
u:setData({record=g.databaseManager.herogiftReader:getRowById(t),suitNum=r,isActivated=v==true})
a._list_view:pushBackCustomItem(u)
end
end
local w=g.databaseManager.suitReader:getRowById(f)
local x=w.lock_num
local y={}
for z,A in ipairs(x)do
y[A]={w["astAttr"..z],w["super_astAttr"..z]}
end
local B={}
if d then
for C=1,4 do
local D=false
for E,F in pairs(d.superSuitAttrMap)do
if F[C]and F[C][1]==f then
D=true
break
end
end
B[C]=D
end
end
h=ArmPurpleGoldSuitTipsAttrItem:new()
h:setDataInfo(y,B,f)
a._list_view:pushBackCustomItem(h)
f=b.colorGoldsuit_base_id
w=g.databaseManager.suitReader:getRowById(f)
x=w.lock_num
local G={}
for H,I in ipairs(x)do
G[I]={w["astAttr"..H],w["super_astAttr"..H]}
end
local J={}
if d then
for K=1,4 do
local L=false
for M,N in pairs(d.superSuitAttrMap)do
if N[K]and N[K][1]==f then
L=true
break
end
end
J[K]=L
end
end
h=ArmColorGoldSuitTipsAttrItem:new()
h:setDataInfo(G,J,f)
a._list_view:pushBackCustomItem(h)
end end)
_R("game/modules/counsellorArm/component/CounsellorArmResonCell",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=30 _titleHeight=50
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_cuonsellor_equip_star_master")
a.panel_title=a.panel:getUIByName("Panel_title_bg")
a._container=a.panel:getUIByName("Panel_container")
a:addChild(a.panel)
end
function setData(a,b)
a._container:removeAllChildrenWithCleanup(true)
local c=0
local d=140
for e=1,#b do
local f=b[e]
local h,i=f.isUnlock,f.giftId
local j=nil
local k=nil
if(h)then
j=ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))
k="42cd46"
else
j=ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe))
k="bebebe"
end
local l=g.databaseManager.herogiftReader:getRowById(i)
local m=Label:create()
m:setColor(j)
m:setFontSize(22)
m:setAnchorPoint(ccp(0,1))
m:setPositionX(15)
a._container:addChild(m)
m:setText(l.name)
local n=l.des or""
local o=string.format("<tp=1,c=%s,fs=22,>%s@|",k,n)
local p=g.databaseManager.counsellorArmResonReader:getGiftIdByLevel(#b-e+1)
local q=p[1]
if(not h)then
o=string.format(lang("armRed_12"),q)..o
end
o="<>"..o
local r,s=g.richTextUtil:hypertextToTable(o)
a._descLbl=g.richTextUtil:createRichTextFromTable(r,CCSize(a._container:getSize().width-d-50,0),s)
a._descLbl:setAnchorPoint(ccp(0,0))
a._container:addChild(a._descLbl)
c=c+a._descLbl:getTextHeight()+5
m:setPositionY(c)
a._descLbl:setPosition(ccp(d,c))
end
c=c+3
a.panel_title:setPositionY(c)
local t=10
a.panel:setSize(CCSize(a.panel:getSize().width,c+a.panel_title:getSize().height))
a:setSize(CCSize(a.panel:getSize().width,c+a.panel_title:getSize().height+t))
end end)
_R("game/modules/counsellorArm/component/CounsellorArmStarGiftCell",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=30 _titleHeight=50
_B(_M,"createInstance",199,"ctor",1013,"init",5534)
function setData(a,b,c)
a._container:removeAllChildrenWithCleanup(true)
c=c or 0
local d=0
local e=140
if b==nil then return end
local f=b["star_gift"]
a.img_title:loadTexture("publicSource/word/public_word_shengxingtianfu.png")
for h=#f,1,-1 do
local i=f[h]
if f[h]==0 then
i=b["star_gift_new"][h]
end
local j,k=h-1,i
local l=nil
local m=nil
local n=j<=c
if(n)then
l=ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))
m="42cd46"
else
l=ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe))
m="bebebe"
end
local o=g.databaseManager.herogiftReader:getRowById(k)
local p=Label:create()
p:setColor(l)
p:setFontSize(22)
p:setAnchorPoint(ccp(0,1))
p:setPositionX(15)
a._container:addChild(p)
p:setText(o.name)
local q=o.des or""
local r=string.format("<tp=1,c=%s,fs=22,>%s@|",m,q)
if(not n)then
r=string.format(lang("armRed_12"),j)..r
end
r="<>"..r
local s,t=g.richTextUtil:hypertextToTable(r)
a._descLbl=g.richTextUtil:createRichTextFromTable(s,CCSize(a._container:getSize().width-e,0),t)
a._descLbl:setAnchorPoint(ccp(0,0))
a._container:addChild(a._descLbl)
d=d+a._descLbl:getTextHeight()+5
p:setPositionY(d)
a._descLbl:setPosition(ccp(e,d))
end
d=d+3
a.panel_title:setPositionY(d)
local u=10
a.panel:setSize(CCSize(a.panel:getSize().width,d+a.panel_title:getSize().height))
a:setSize(CCSize(a.panel:getSize().width,d+a.panel_title:getSize().height+u))
end
function setDataByTreasure(a,b,c,d)
a._container:removeAllChildrenWithCleanup(true)
c=c or 0
d=d or 0
local e=0
local f=140
if b==nil then return end
local h=b["star_gift"]
a.img_title:loadTexture("publicSource/word/public_word_shengxingtianfu.png")
for i=#h,1,-1 do
local j=h[i]
local k,l,m=j[1],j[2],j[3]
local n=nil
local o=nil
local p=k<=c and(l<=d)
if(k==c)then
n=ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))
o="42cd46"
else
n=ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe))
o="bebebe"
end
local q=g.databaseManager.herogiftReader:getRowById(m)
local r=Label:create()
r:setColor(n)
r:setFontSize(22)
r:setAnchorPoint(ccp(0,1))
r:setPositionX(15)
a._container:addChild(r)
r:setText(q.name)
local s=q.des or""
local t=string.format("<tp=1,c=%s,fs=22,>%s@|",o,s)
if(not p)then
t=string.format(lang("armRed_13"),k,l)..t
end
t="<>"..t
local u,v=g.richTextUtil:hypertextToTable(t)
a._descLbl=g.richTextUtil:createRichTextFromTable(u,CCSize(a._container:getSize().width-f,0),v)
a._descLbl:setAnchorPoint(ccp(0,0))
a._container:addChild(a._descLbl)
e=e+a._descLbl:getTextHeight()+5
r:setPositionY(e)
a._descLbl:setPosition(ccp(f,e))
end
e=e+3
a.panel_title:setPositionY(e)
local w=10
a.panel:setSize(CCSize(a.panel:getSize().width,e+a.panel_title:getSize().height))
a:setSize(CCSize(a.panel:getSize().width,e+a.panel_title:getSize().height+w))
end end)
_R("game/modules/counsellorArm/component/CounsellorArmStarGiftDesItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_cuonsellor_equip_star_skill_cell")
a:addChild(a.panel)
a.des=a.panel:getUIByName("Label_skill_des")
a:setSize(a.panel:getSize())
end
function setText(a,b)a.des:setText(b)end
_B(_M,"update",2,"createInstance",239) end)
_R("game/modules/counsellorArm/component/CounsellorArmStrengthUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
CounsellorArmProxy=_RM"counsellorArm.CounsellorArmProxy"
HeroProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ArmAttCell=_RM"arm.component.ArmAttCell"
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
UIEffectUtil=_RU"UIEffectUtil"
arm=nil
_proxy=nil
_multimes_times=nil
armExtMainPanel=nil
_is_play_effect=nil
_cur_click_tag=nil
_chui_zi_is_speed=nil
_B(_M,"addNoter",2,"removeNoter",2)
function dispose(a)
a._arm=nil
a._proxy=nil
a._multimes_times=nil
a._is_play_effect=nil
a._cur_click_tag=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._chui_zi_is_speed=nil
a:removeNoter()
a.panel:removeFromParentAndCleanup(true)
end
function ctor(a)
a._proxy=CounsellorArmProxy:ins()
a:addNoter()
a._multimes_times=5
a._cur_click_tag=0
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_cuonsellor_equip_strength")
a.panel:addEvent(a:createEventTable())
local b=a.panel:getUIByName("Label_level_name")
b:setText(lang("strength_level")..":")
a._btn_multile_times=a.panel:getUIByName("Button_multile_times")
a._btn_multile_times:setTitleText(string.format(lang("strength_multile_times"),a._multimes_times))
a._btn_multile_times:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.btn_one_time=a.panel:getUIByName("Button_one_times")
a.btn_one_time:setTitleText(lang("strength"))
a.btn_one_time:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._lb_level=a.panel:getUIByName("Label_level")
a._lb_next_level=a.panel:getUIByName("Label_next_level")
a._lb_cost=a.panel:getUIByName("Label_cost")
a._img_cost_icon=a.panel:getUIByName("Image_cost")
a.imageLevelUpItemPlus=a.panel:getUIByName("Image_plus1")
a.levelUpItem=HeroProgressItemSlot:new()
a.levelUpItem:regUi(a["_img_cost_icon"])
a.image_cost_all=a.panel:getUIByName("Image_consume_bg")
a._list_view=a.panel:getUIByName("ListView_att")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,ArmAttCell,45,5,1,260,0)
a._img_arrow=a.panel:getUIByName("Image_point")
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setArm",1227)
function addArm(a)
a:removeArm()
if(a._arm==nil)then return end
local b=tonumber(a._arm["reinforce_level"])
local c=a._arm:levelLimit()
local d=b+1
local e=b.."/"..c
a._lb_level:setText(e)
local f=d.."/"..c
a._lb_next_level:setText(f)
if b>=c then
a._lb_next_level:setColor(ccc3(255,0,0))
a.image_cost_all:setVisible(false)
else
a._lb_next_level:setColor(ccc3(0x42,0xcd,0x46))
local h=g.databaseManager.counsellorArmLevelCostReader:getRowById(a._arm.reinforce_level+1)
local i=h["cost_"..a._arm.dbItem.lv_up_cost][1]
a.levelUpItem:addContent(i[1])
local j=g.mainData.bagData:getNumByTempId(i[1])
a.levelUpItem._icon.lblIconNum:setVisible(false)
local k
if j>=i[2]then
a.imageLevelUpItemPlus:setVisible(false)
a.levelUpItem:setIconOpacity(false)
k=ccc3(0xce,0xba,0xad)
else
a.imageLevelUpItemPlus:setVisible(true)
a.levelUpItem:setIconOpacity(true)
k=ccc3(0xdc,0x37,0x37)
end
a._lb_cost:setText(string.format("%s/%s",j,i[2]))
a._lb_cost:setColor(k)
end
a:setAttr()
end
_B(_M,"removeArm",4533)
function setAttr(a)
local b={}
for c,d in ipairs(a._arm["attrList"])do
if d and"table"==type(d)then
local e={}
e["att_name"]=d[1]
e["att_num"]=g.databaseManager.affixReader:getShowValue(d[1],d[2])
local f=a._arm:getNextLevelAttr(d[1])
if f then
local h=f
e["add_value"]=g.databaseManager.affixReader:getShowValue(d[1],h)
end
table.insert(b,e)
end
end
if a._list_adapter then
a._list_adapter:resetData(b)
end
end
function onReinforceOk(a,b)
a._is_play_effect=true
local c=b
a._cur_click_tag=a._cur_click_tag+1
local d=function(b)
a.btn_one_time:setTouchEnabled(true)
if a.armExtMainPanel then
local d=function()
local b=function()
a._is_play_effect=nil
a.armExtMainPanel:setIsPlayEffect()
end
b()
end
local e=a._arm:getReinforceAdd(c)
a.armExtMainPanel:playStrengthSucessEffect(c,e,d)
end
a:addArm()
end
local e=function(b,c)
AudioEngine.playEffectByID(g.soundConst.SOUND_TX_ARM_STRENGTH)
local e=CCArmature:create("zhuangbeiQH_1")
e:setPosition(ccp(310,300))
a.panel:addNode(e,2)
local f=e:getAnimation()
f:playWithIndex(0)
f:setMovementEventCallFunc(function(a,f,g)
e:removeFromParentAndCleanup(true)
if c<=0 then
d(b)
end
end)
if a.armExtMainPanel then
local h=function()
g.util:performWithDelay(a.panel,function()a.armExtMainPanel:playArmFloatEffect()end,0.5)
end
a.armExtMainPanel:playArmShakeEffect(h)
end
end
local f=a._cur_click_tag
a._chui_zi_is_speed=false
if c>2 then
a._chui_zi_is_speed=true
end
a:playChuiZiEffect(e,f,c)
if a.armExtMainPanel then
a.armExtMainPanel:setIsPlayEffect(true)
end
end
_B(_M,"playChuiZiEffect",8285)
function onStrengthBtnHandler(a,b)
if a._is_play_effect then
return
end
a._proxy:levelUp(a._arm,b,function(b)
a:onReinforceOk(b)
end)
end
function createEventTable(a)
local b={}
b["Button_one_times"]=function()a:onStrengthBtnHandler(1)end
b["Button_multile_times"]=function()a:onStrengthBtnHandler(5)end
b["Image_cost"]=function()
local b=g.databaseManager.counsellorArmLevelCostReader:getRowById(a._arm.reinforce_level+1)
local c=b["cost_"..a._arm.dbItem.lv_up_cost][1]
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=c[1]})
end
return b
end
_B(_M,"createTabSound",3368) end)
