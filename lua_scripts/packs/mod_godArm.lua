local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=
_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru _R("game/modules/godArm/GodArmBookAttrPanel",function(
...)module(...,_SU"BasePanel",_PS)GodArmBookData=g.mainData.godArmBookData GodArmBookInfoItemAttr=_RM
"godArm.component.attr.GodArmBookInfoItemAttr"GodArmBookInfoItemGift=_RM"godArm.component.attr.GodArmBookInfoItemGift"_B(_M,
"ctor",3268,"initLayout",3887)function addDataToUI(a)local b=GodArmBookData.attrMap for c,d in pairs(b)do local e=a:
createItem(c,d)a.listView:pushBackCustomItem(e)end end function addDataToUI(a)a:removeItem()a.godArmBookInfoItemAttr=
GodArmBookInfoItemAttr:new()a.godArmBookInfoItemAttr:setData()a.listView:pushBackCustomItem(a.godArmBookInfoItemAttr)a.
godArmBookInfoItemGift=GodArmBookInfoItemGift:new()a.godArmBookInfoItemGift:setData()a.listView:pushBackCustomItem(a.
godArmBookInfoItemGift)end _B(_M,"removeItem",1305,"getName",408)end)_R("game/modules/godArm/GodArmBookComp",function(...
)module(...,_SU"BaseUI",_PS)ListViewUnfixedWidthDto=_RS"ListViewUnfixedWidthDto"ListViewUnfixedWidthAdapter=_RU
"listViewAdapter.listViewUnfixedWidthAdapter.ListViewUnfixedWidthAdapter"GodArmBookItem=_RM"godArm.component.GodArmBookItem"
GodArmBookEmptyItem=_RM"godArm.component.GodArmBookEmptyItem"GodArmBookData=g.mainData.godArmBookData _B(_M,"ctor",3132)
function initLayout(a)a.panel=g.baseJsonUI:new("UI_godarm_handbook_comp")a:addChild(a.panel)a.panel:addEvent(a:
createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.bookLV=a.panel:getUIByName("ListView_book")a.
resetTimesLab=a.panel:getUIByName("Label_reset_times")a.left=a.panel:getUIByName("Image_left")a.right=a.panel:getUIByName(
"Image_right")end function init(a)local b=30 local c=50 local d=150 a.bookLVA=ListViewUnfixedWidthAdapter:new()a.bookLVA:
regUI(a.bookLV,nil,0,1)a.bookLVA:regCellCreater(a.unfixedCellCreater,a)local e=function(b,c)if c==SCROLLVIEW_EVENT_SCROLL_END
then if a.bookLVA:getPercent()<1 then a.left:setVisible(false)a.right:setVisible(true)elseif a.bookLVA:getPercent()>99 then a
.left:setVisible(true)a.right:setVisible(false)else a.left:setVisible(true)a.right:setVisible(true)end end end a.bookLVA:
regScorllViewEventCb(e)local f={}for g,h in ipairs(GodArmBookData._suitData)do local i=ListViewUnfixedWidthDto:new()local j=#
h.godArm_tid i:setData(h)i:setCellWidth((j-1)*b+d*j+c*2)table.insert(f,i)end local k=ListViewUnfixedWidthDto:new()k:setData({
})k:setCellWidth(444)table.insert(f,k)a.bookLVA:resetData(f)a.datalist=f a:refreshResetTimes()end function
unfixedCellCreater(a,b,c)local d if c._data.id then d=1 else d=2 end local e=a.bookLVA:getCellByCellTypeFromPool("type_"..d)
if e~=nil then return e end if d==1 then e=GodArmBookItem:new()else e=GodArmBookEmptyItem:new()end e:setCellType("type_"..d)
return e end _B(_M,"createEventTable",2598,"createTabSound",1314)function onButtonAttr(a)g.moduleManager.open(g.
panelNameConst.godArmBookAttrPanel)end _B(_M,"createInstance",239,"dispose",2807)function regNote(a)regNotification(g.
noteConst.GODARMBOOK_STARUP,a.onStarUp,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)regNotification(g.
noteConst.GODARM_BOOK_REFRESH_RESET_TIMES,a.refreshResetTimes,a)end function removeNote(a)removeNotification(g.noteConst.
GODARMBOOK_STARUP,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.
GODARM_BOOK_REFRESH_RESET_TIMES,a)end function onStarUp(a,b)local c=30 local d=50 local e=150 local f=ListViewUnfixedWidthDto
:new()local g=GodArmBookData._suitData[b.data]local h=#g.godArm_tid f:setData(g)f:setCellWidth((h-1)*c+e*h+d*2)a.bookLVA:
changeDataAtIndex(b.data,f)a:refreshResetTimes()end _B(_M,"bagUpdate",2726)function refreshResetTimes(a)local b=g.mainData.
userdata.currentConfig["godArm_book_reset_times"]a.resetTimesLab:setText(string.format("%d/%d",b-GodArmBookData._resetCount,b
))end end)_R("game/modules/godArm/GodArmBookResetPanel",function(...)module(...,_SU"BasePanel",_PS)DecomposeGainItemCell=_RM
"decompose.getRewardTip.DecomposeGainItemCell"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"GodArmBookUtil=_RM
"godArm.GodArmBookUtil"godArmBookData=g.mainData.godArmBookData _B(_M,"ctor",2789,"init",7834,"setDataToUI",5961,
"setListViewPos",6295,"createTabEvent",4774,"createTabSound",3342,"dispose",2,"getName",409)end)_R(
"game/modules/godArm/GodArmBookStarPreviewPanel",function(...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"GodArmBookStarPreviewItem=_RM"godArm.component.GodArmBookStarPreviewItem"_B(_M,"ctor",2790)
function initPanel(a)a.panel=g.baseJsonUI:new("UI_godarm_handbook_starPreview_panel")a:addWidget(a.panel)a:initComp()a:
setOutSideClose(true,false)end function initComp(a)local b=a.panel:getUIByName("ListView_starPreview")b:setDirection(1)b:
setTouchEnabled(true)b:setBounceEnabled(true)a.starPreviewLVA=ListViewWithBaseCellAdapter:new()a.starPreviewLVA:regUI(b,
GodArmBookStarPreviewItem,40,5,1,760,0)local c=g.databaseManager.godArmBookReader:getRowById(a.initData)a.starPreviewLVA:
resetData(c.godArm_star_consume)end function getName(a)return g.panelNameConst.godArmBookStarPreviewPanel end _B(_M,"clear",
2257)end)_R("game/modules/godArm/GodArmBookStarUpPanel",function(...)module(...,_SU"BasePanel",_PS)BaseItemIcon=_RS
"itemIcon.BaseItemIcon"GodArmBookData=g.mainData.godArmBookData PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"_B(_M
,"ctor",2503,"init",4909,"initPanel",8322)function setData(a,b)local c=clone(b.attrMap,true)local d=g.databaseManager.
godArmBookReader:getRowById(b.id)local e=g.databaseManager.godArmBookStarReader:getRowById(d.godArm_star_consume[b.star+1])
GodArmBookData:_addAttrs(e["star_suit_attr"],c)a.suitNameLab:setText(d.name)a.star1:setStarNum(b.star)a.star2:setStarNum(b.
star+1)local f=g.databaseManager.affixReader local h=GodArmBookData:createShowTable(c)for i=1,4 do local j=a.attrUI[i]if h[i]
then local k=h[i][1]j.bg:setVisible(true)j.attr:setText(f:getShowValue(k,b.attrMap[k]or 0))j.attrNext:setText(f:getShowValue(
k,h[i][2]))j.name:setText(f:getName(k))else j.bg:setVisible(false)end end a:refreshCostItem()local l=0 for m,n in ipairs(
GodArmBookData._suitData)do l=l+n.star end local o=GodArmBookData:getUnlockGift(l+1)if o then a.giftData=o a.giftImg:
setVisible(true)a.giftName:setText(o.name)a.giftDes:setText(o.des)else a.giftImg:setVisible(false)end local p=g.mainData.
heroFormationData:getAllOrangeGodItemUpgradeLevelSum()a.allFormationStarNum:setText(string.format("%d/%d",p,e.
formation_total_star_num))if p<e.formation_total_star_num then color=ccc3(0xff,0x00,0x00)else color=ccc3(0x00,0xff,0x00)end a
.allFormationStarNum:setColor(color)end _B(_M,"refreshCostItem",7937,"onStarUp",613,"createTabEvent",5421,"createTabSound",
4390,"onTouchCostSlot",6480,"regNote",3458,"removeNote",2381,"getName",410,"clear",3033)end)_R(
"game/modules/godArm/GodArmBookStarUpSuccessPanel",function(...)module(...,_SM"pet.component.PetAdvanceOkPanel",_PS)
GodArmBookData=g.mainData.godArmBookData _B(_M,"parseArgs",3501)function updateValue(a)a.star1:setStarNum(a.data.star-1)a.
star2:setStarNum(a.data.star)a.panel_gift:setVisible(false)local b=g.databaseManager.godArmBookReader:getRowById(a.data.id)
local c=g.databaseManager.godArmBookStarReader:getRowById(b.godArm_star_consume[a.data.star]).star_suit_attr local d={}for e,
f in ipairs(c)do d[f[1]]=f[2]end local h=a.data.attrMap local i={}for j,k in pairs(h)do table.insert(i,{j,k})end a.attr_add={
}for l=1,4 do local m=a[string.format("label_attrName%s",l)]local n=a[string.format("label_attrBefore%s",l)]local o=a[string.
format("label_attrAfter%s",l)]local p=a[string.format("label_num%s",l)]local q=a[string.format("image_point%s",l)]local r=a[
string.format("image_add%s",l)]local s=i[l]if(s)then local t=s[1]local u,v=s[2]-(d[t]or 0),s[2]local w=g.databaseManager.
affixReader:getName(t)m:setText(w)n:setText(u)o:setText(v)p:setText(0)a.attr_add[l]=v-u else m:setVisible(false)n:setVisible(
false)o:setVisible(false)p:setVisible(false)q:setVisible(false)r:setVisible(false)end end end _B(_M,"_creatImage",7658,
"createCell",4964,"addEffect",6813,"getName",411,"clear",4256,"close",1887)end)_R(
"game/modules/godArm/GodArmBookUnlockGiftPanel",function(...)module(...,_SU"BasePanel",_PS)UIEffectUtil=require
"ui.UIEffectUtil"TITLE_FLASH_1="jinjiechenggong_hengfuguangTX_1"TITLE_FLASH_2="jinjiechenggong_hengfuguangTX_2"_B(_M,"ctor",
3961)function initPanel(a)a.panel=g.baseJsonUI:new"UI_godarm_handbook_unlockGift"a:addWidget(a.panel)local b=a.panel:
getUIByName"Label_name"local c=a.panel:getUIByName"Label_des"local d=a.panel:getUIByName"Image_title"local e=g.
databaseManager.herogiftReader:getRowById(a.initData)b:setText(e.name)c:setText(e.des)UIEffectUtil:playArmature(TITLE_FLASH_1
,nil,ccp(0,0),10,d)UIEffectUtil:playArmature(TITLE_FLASH_1,nil,ccp(0,0),10,d)local f=function()a:setOutSideClose(true,true)
end f()end function getName(a)return g.panelNameConst.godArmBookUnlockGiftPanel end _B(_M,"loadRes",3670,"removeRes",3673,
"clear",995)end)_R("game/modules/godArm/GodArmBookUtil",function(...)module(...,seeall("lib.Class"),_PS)function
getAllStarRes(a,b)local c=g.databaseManager.godArmBookReader:getRowById(a).godArm_star_consume local d={}local e={}for f=1,b
do for h,i in ipairs(g.databaseManager.godArmBookStarReader:getRowById(c[f]).star_cost)do if e[i[1]]then e[i[1]]=e[i[1]]+i[2]
else e[i[1]]=i[2]end end end for j,k in pairs(e)do table.insert(d,{4,j,k})end function sort(a,b)return a[2]>b[2]end table.
sort(d,sort)return d end end)_R("game/modules/godArm/GodArmColorGoldGiftDetailPanel",function(...)module(...,_SU"BasePanel",
_PS)GodArmProxy=_RM"godArm.GodArmProxy"FormationTipUtil=_RM"heroFormation.FormationTipUtil"_B(_M,"dispose",224,"ctor",6039,
"initLayout",8080)function createEventTable(a)local b={}b["Button_upgrade"]=function()if a.ispreview then g.alertSuspend:
showAlert(lang("translate_3125"))return end local b,c=a.proxy:isGodArmCanAddGift(a.arm,a.gift)if b then a.proxy:
godArmAddGift(a.arm,a.gift,function()FormationTipUtil:showFcTip()a:updateUI()if a.cb then a.cb()end end)else g.alertSuspend:
showAlert(c)end end return b end _B(_M,"createTabSound",1979)function updateUI(a,b)local c=g.databaseManager.
godArmColorGoldGiftReader:getRowById(a.gift)a.imageIcon:loadTexture(string.format("%sgodarmColorGold/%s.png",g.resPathConst.
Icon,c.icon))local d=a.arm.colorGoldGifts[a.gift]or 0 a.labelLevel:setText(d.."/"..c.level)a.labelName:setText(c.name)local e
,f=a.proxy:isGodArmCanAddGift(a.arm,a.gift)a.labelTips:setText(f~=lang("translate_3126")and f or"")a.labelCost:setText((e or
f==lang("translate_3126"))and lang("translate_3127")..c.cost[d+1]or"")a:updateGift(b)a:updateLimit()end function updateGift(a
,b)local c=g.databaseManager.godArmColorGoldGiftReader:getRowById(a.gift)local d=a.arm.colorGoldGifts[a.gift]or 0 if not a.
giftItem then a.giftItem={}for e,f in ipairs(c.giftid)do local h=g.baseJsonUI:new("UI_arm_colorgold_gift_skill_cell")table.
insert(a.giftItem,h)a.listView:pushBackCustomItem(h)end end local i=#c.giftid for j,k in ipairs(c.giftid)do local l=a.
giftItem[j]:getUIByName("Label_des")local m=g.databaseManager.herogiftReader:getRowById(k)l:setText(m.des..(i>1 and lang(
"translate_3128")..lang("number_"..j)..")"or""))if j==d then l:setColor(ccc3(0x42,0xcd,0x46))else l:setColor(ccc3(0x64,0x3d,
0x27))end end local n=0 if d==2 then n=55 elseif d>2 then n=100 end if b then g.uiEffectUtil:delayDoCallback(a.listView,0,
function()a.listView:jumpToPercentVertical(n)end)else a.listView:jumpToPercentVertical(n)end end function updateLimit(a)local
b=g.databaseManager.godArmColorGoldGiftReader:getRowById(a.gift)local c=b.max_time if not c then a.labelLimit:setVisible(
false)a.labelLimitNum:setVisible(false)return end local d=a.proxy:getFormationColorGoldGiftNum(a.gift)a.labelLimitNum:
setText(d.."/"..c)if d>c then a.labelLimitNum:setColor(ccc3(0xdc,0x37,0x37))else a.labelLimitNum:setColor(ccc3(0x2f,0xf1,0x35
))end end function updateLimit1(a)local b=g.databaseManager.godArmColorGoldGiftReader:getRowById(a.gift)local c=b.
general_max_limit if not c then a.labelLimit1:setVisible(false)a.labelLimit1Num:setVisible(false)return end local d=a.proxy:
getPositionColorGoldGiftNum(a.arm,a.gift)a.labelLimit1Num:setText(d.."/"..c)if d>c then a.labelLimit1Num:setColor(ccc3(0xdc,
0x37,0x37))else a.labelLimit1Num:setColor(ccc3(0x2f,0xf1,0x35))end end function getName(a)return g.panelNameConst.
godArmColorGoldGiftDetailPanel end end)_R("game/modules/godArm/GodArmColorGoldGiftPanel",function(...)module(...,_SM
"armColorGold.ArmColorGoldGiftPanel",_PS)GodArmProxy=_RM"godArm.GodArmProxy"function ctor(a,b,c)super.super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.arm=
c[1]a.preview=c[2]a.proxy=GodArmProxy:ins()a.indexTab=a.arm.dbItem.colorgift[a.preview or a.arm.colorGoldRoute]a:initLayout()
end _B(_M,"initLayout",8007,"createEventTable1",5656)function resetGift(a)if a.preview then return end g.moduleManager.open(g
.panelNameConst.armColorGoldChangeRoutePanel,{a.arm,nil,function()a.proxy:godArmResetGift(a.arm,function()AudioEngine.
playEffectByID(428)g.alertSuspend:showAlert(lang("dota_reset_ok"))FormationTipUtil:showFcTip()a:close()end)end})end function
onIcon(a,b)g.moduleManager.open(g.panelNameConst.godArmColorGoldGiftDetailPanel,{a.arm,a.indexTab[b],a.preview,function()a:
updateUI()end})end function updateUI(a)a.labelPoint:setText(lang("translate_3129")..(a.arm._colorGoldGiftPoint-a.arm.
_colorGoldGiftPointUsed))for b=1,17 do local c=g.databaseManager.godArmColorGoldGiftReader:getRowById(a.indexTab[b])a[
"skillIcon"..b]:loadTexture(string.format("%sgodarmColorGold/%s.png",g.resPathConst.Icon,c.icon))local d=a.arm.colorGoldGifts
[a.indexTab[b]]or 0 a["lbSkillLv"..b]:setText(d.."/"..c.level)g.util:shader(a["skillIcon"..b],(d>0 or a.proxy:
isGodArmCanAddGift(a.arm,a.indexTab[b]))and 0 or 1,true)end end function getName(a)return g.panelNameConst.
godArmColorGoldGiftPanel end end)_R("game/modules/godArm/GodArmColorGoldPanel",function(...)module(...,_SU
"tierPromotion.BasePurpleDarkGoldPanel",_PS)arm=nil ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"BaseItemBigIcon=_RS
"itemIcon.BaseItemBigIcon"ArmColorGoldUtil=_RM"armColorGold.ArmColorGoldUtil"HeroProgressItemSlot=_RM
"heroFormation.component.HeroProgressItemSlot"GodArmProxy=_RM"godArm.GodArmProxy"ArmSucessEffectUtil=_RM
"arm.ArmSucessEffectUtil"FormationTipUtil=_RM"heroFormation.FormationTipUtil"UIEffectUtil=_RU"UIEffectUtil"is_level_up=nil
select_level=nil _tierMode="ctg"_proxyField="GodArmProxy"_utilField="ArmColorGoldUtil"_resList={"common/anjinTX_dianliang2",
"common/anjinTX_dianliang1"}_giftChangeNoteKey="COLOR_GOLD_GIFT_CHANGE"_closeFormationNoteKey="HERO_ARM_PANEL_CLOSE"
_lihuiOkNoteKey="ARM_TO_GOLD_OK"_typeBtnName="Button_yulan"_bottleWidgetName="Button_level"_strokeAttrLabels=true
_floatPanelThree=true _slotCount=2 _armBgPosY=150 _configNumKey="godarm_colorGold_number"_rankField="colorGold_rank"
_levelField="colorGold_level"_isMaxMethod="isColorGoldMax"_getRankLevelMethod="getColorGoldRankAndLevel"
_getNextRankLevelMethod="getNextColorGoldRankAndLevel"_maxLevelLangKey="ui_4383"_levelFmtLangKey="translate_3133"_upReaderKey
="godArmColorGoldUpReader"_giftPointField="colorGold_gift_point"_allAttrsField="colorGold_all_atts"_specialAttrLangKey=
"translate_3134"_condMaxLangKey="translate_3135"_condPrereqLangKey="translate_3136"_giftRedPointMethod="isGiftRedPoint"
_setCanUpMethod="setCanColorGoldUp"_showOkMethod="showUpColorGoldOkPanel"_onButtonUpMethod="onButtonColorGold"_sendUpMethod=
"sendGodArmToColorGold"_beforeIdField="before_colorGold"_okPanelNameKey="armColorGoldOkPanel"_yulanPanelNameKey=
"armColorGoldNewArmPanel"_attrPanelNameKey="armColorGoldAttrPanel"_attrUnionField="colorGold_union1"_attrUnionArgKey=
"colorGold_union"_routeValField="colorGoldRoute"_routePanelNameKey="godArmColorGoldRoutePanel"_giftPanelNameKey=
"godArmColorGoldGiftPanel"function getJsonName(a)return"UI_godarm_colorGold_main"end function getName(a)return g.
panelNameConst.godArmColorGoldPanel end _B(_M,"setCanColorGoldUp",697,"showUpColorGoldOkPanel",135,"onButtonColorGold",131,
"initJieItem",6639)function _resolveMaterialsSpec(a,b)local c=a.arm.dbItem local d=c["colorGold_cost_item"]local e=c.
colorGold_cost_num[b]return d[1][1],e[1],d[1][2],e[2],c["colorGold_cost_coin"]end end)_R(
"game/modules/godArm/GodArmColorGoldRoutePanel",function(...)module(...,_SU"BasePanel",_PS)GodArmProxy=_RM
"godArm.GodArmProxy"_B(_M,"dispose",224,"ctor",4577,"initLayout",5198)function createEventTable(a)local b={}b["Button_atk"]=
function()if a.arm.colorGoldRoute==0 then g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{a.arm,1,
function()a.proxy:godArmChooseRoute(a.arm,1,function()g.moduleManager.open(g.panelNameConst.godArmColorGoldGiftPanel,{a.arm})
a:close()end)end})end end b["Button_def"]=function()if a.arm.colorGoldRoute==0 then g.moduleManager.open(g.panelNameConst.
armColorGoldChangeRoutePanel,{a.arm,2,function()a.proxy:godArmChooseRoute(a.arm,2,function()g.moduleManager.open(g.
panelNameConst.godArmColorGoldGiftPanel,{a.arm})a:close()end)end})end end b["Button_nor"]=function()if a.arm.colorGoldRoute==
0 then g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{a.arm,3,function()a.proxy:godArmChooseRoute(a.arm,
3,function()g.moduleManager.open(g.panelNameConst.godArmColorGoldGiftPanel,{a.arm})a:close()end)end})end end b[
"Button_atkview"]=function()if a.arm.colorGoldRoute==0 then g.moduleManager.open(g.panelNameConst.godArmColorGoldGiftPanel,{a
.arm,1})end end b["Button_defview"]=function()if a.arm.colorGoldRoute==0 then g.moduleManager.open(g.panelNameConst.
godArmColorGoldGiftPanel,{a.arm,2})end end b["Button_norview"]=function()if a.arm.colorGoldRoute==0 then g.moduleManager.
open(g.panelNameConst.godArmColorGoldGiftPanel,{a.arm,3})end end return b end _B(_M,"createTabSound",6062,"updateUI",2)
function getName(a)return g.panelNameConst.godArmColorGoldRoutePanel end end)_R("game/modules/godArm/GodArmDarkGoldPanel",
function(...)module(...,_SM"armDarkGold.ArmDarkGoldPanel",_PS)GodArmProxy=_RM"godArm.GodArmProxy"arm=nil _proxyField=
"GodArmProxy"_resList={"common/anjinshenbingTX","common/anjinTX_dianliang2","common/anjinTX_dianliang1"}function getJsonName(
a)return"UI_godarm_darkGold_main"end function getName(a)return g.panelNameConst.godArmDarkGoldPanel end function
getDarkGoldRankMax(a)local b=g.mainData.userdata.currentConfig["god_arm_darkGold_number"]return b[1],b[2]end function
getDarkGoldUpReader(a)return g.databaseManager.godArmDarkGoldUpReader end function getEffectPos(a)return ccp(0,0)end function
_getDarkGoldAttrRowId(a,b)return a.arm.dbItem.darkGold_attrs[b]end function _sendToDarkGoldRpc(a,b)return a._proxy:
sendGodArmToDarkGold(a.arm,b)end function _initDarkGoldLayout(a)a.panel_arm=a._panel:getUIByName("Panel_wujianglihui")a.
_lb_name=a._panel:getUIByName("Label_heroname")a._lb_class=a._panel:getUIByName("Label_pinji")g.util.addLabelStroke(a.
_lb_class)g.util.addLabelStroke(a._lb_name)g.util.addLabelStroke(a._panel:getUIByName("Label_pinji_title"))a._btn_darkGold=a.
_panel:getUIByName("Button_achievement_finish")a._btn_darkGold:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.label_num1=a.
_panel:getUIByName("Label_num1")a.label_num2=a._panel:getUIByName("Label_num2")a.panel_item1=a._panel:getUIByName(
"Panel_item1")a.panel_item2=a._panel:getUIByName("Panel_item2")a._lb_gold_condition=a._panel:getUIByName("Label_tipe")a.
_lb_copper=a._panel:getUIByName("Label_num3")a._img_copper=a._panel:getUIByName("Image_coin")a.panel_gold_gift=a._panel:
getUIByName("Panel_awake_gift")a.label_level_before=a._panel:getUIByName("Label_level_before")a.label_level_after=a._panel:
getUIByName("Label_level_after")a.giftUnlockImg=a._panel:getUIByName("Image_giftUnlock")a.label_gift_name=a._panel:
getUIByName("Label_gift_name")a.label_gift_des=a._panel:getUIByName("Label_gift_des")a.panel_attr_after=a._panel:getUIByName(
"Panel_attr_after")a.panel_attr_before=a._panel:getUIByName("Panel_attr_befor")a.label_attr_all=a._panel:getUIByName(
"Label_attrs_all")a.panel_spine=a._panel:getUIByName("Panel_spine")for b=1,5 do a["label_attr_name"..b]=a._panel:getUIByName(
"Label_attr_name"..b)a["label_attr_before"..b]=a._panel:getUIByName("Label_attr_before"..b)a["label_attr_after"..b]=a._panel:
getUIByName("Label_attr_after"..b)end local c,d=a:getDarkGoldRankMax()for e=1,c do a["panel_rank"..e]=a._panel:getUIByName(
"Panel_big"..e)a["image_rank"..e]=a._panel:getUIByName("Image_big"..e.."_light")a["image_rank"..e]:setVisible(false)end for f
=1,d-1 do a["image_level_dark"..f]=a._panel:getUIByName("Image_stone"..f.."_dark")a["image_level_choose"..f]=a._panel:
getUIByName("Image_stone"..f.."_choose")end a._star=a.ArmRedStarView:new()for h=1,a.arm["darkGold_rank"]do a["image_rank"..h]
:setVisible(true)end a.amature=a.UIEffectUtil:playArmature("anjinshenbingTX",nil,ccp(0,0),1,a.panel_spine)a.panel_spine:
setVisible(false)a:initJieItem()a:initSlot()a:addArmBg()end function initJieItem(a)local b,c=a:getDarkGoldRankMax()for d=1,c
do a["item_jie"..d]=a["image_level_dark"..d]end end function updateCondition(a)if a.arm:isDarkGoldMax()then a.
_lb_gold_condition:setText(lang("translate_2396"))a._btn_darkGold:setVisible(false)elseif a.arm.dbItem.quality>=g.
itemQualityConst.ITEN_QUALITY_GOLD then a.can_up_darkGold=true a._btn_darkGold:setVisible(true)a._lb_gold_condition:setText(
"")else a._lb_gold_condition:setText(string.format(lang("translate_2492")))a._btn_darkGold:setVisible(false)end end function
onPanelIcon(a,b)local c=a.arm.dbItem if c then local d=c["darkGold_cost"..b.."_id"]if d then g.moduleManager.open(g.
panelNameConst.bagGuidePanel,{type="item",data=d})end end end function updateMaterials(a)if a.arm:isDarkGoldMax()then a.
panel_item1:setVisible(false)a.panel_item2:setVisible(false)a._lb_copper:setVisible(false)a._img_copper:setVisible(false)
return end local b,c=a:getDarkGoldRankMax()local d=a.arm.darkGold_rank*c+a.select_level local e=a.arm.dbItem local f=e[
"darkGold_cost1_id"]local h=f and e["darkGold_cost1_num"][d]or nil local i=(e["darkGold_cost2_id"]and c==a.select_level)and e
["darkGold_cost2_id"]or nil local j=i and e["darkGold_cost2_num"][a.arm.darkGold_rank+1]or nil a:_applyTwoSlotCosts(f,h,f and
g.mainData.bagData:getNumByTempId(f)or 0,i,j,i and#a._proxy:getNoOperationGodArm(i)or 0,e["darkGold_cost_coin"],"ui_1763",
true)end function updateValue(a)if a.arm:isDarkGoldMax()then a.label_level_before:setText(lang("ui_3892"))else a.
label_level_before:setText(string.format(lang("translate_2307"),a.arm.darkGold_rank,a.arm.darkGold_level))end a.
label_level_after:setText("")local b,c=a.arm:getDarkGoldRankAndLevel()local d,e=a.arm:getNextDarkGoldRankAndLevel()a.
is_level_up=e>c a:updateMidLayer()a:updateJieItem()a:updateMaterials()a:updateAttrValue()end function updateJieItem(a)local b
,c=a:getDarkGoldRankMax()if a.arm:isDarkGoldMax()then for d=1,c-1 do a["item_jie"..d]:setVisible(false)a["image_level_choose"
..d]:setVisible(false)end a.amature:getAnimation():play("anjinshenbingTX_5")a.panel_spine:setVisible(true)return end for e=1,
c-1 do local f=a["item_jie"..e]if e<=a.arm["darkGold_level"]then f:setVisible(false)a["image_level_choose"..e]:setVisible(
false)else f:setVisible(true)a["image_level_choose"..e]:setVisible(e==a.select_level)end end local g=a.arm["darkGold_level"]
if g==0 then a.amature:getAnimation():play("anjinshenbingTX_1")a.panel_spine:setVisible(false)elseif g==4 then a.amature:
getAnimation():play("anjinshenbingTX_5")a.panel_spine:setVisible(true)else a.amature:getAnimation():play("anjinshenbingTX_"..
g)a.panel_spine:setVisible(true)end end function playUpLevelEffect(a,b)local c=a._panel:getUIByName("Panel_stone"..a.arm[
"darkGold_level"])AudioEngine.playEffectByID(540)a.UIEffectUtil:playArmatureOnce("anjinTX_dianliang1",nil,ccp(0,0),1,c,1)a.
UIEffectUtil:delayDoCallback(c,10,function()a.FormationTipUtil:showFcTip()a:setCanOperate(true)if b then b()end end)end
function playUpRankEffect(a,b)local c=a["panel_rank"..a.arm["darkGold_rank"]]AudioEngine.playEffectByID(541)AudioEngine.
playEffectByID(542)a.UIEffectUtil:playArmatureOnce("anjinTX_dianliang2",nil,ccp(0,0),1,c,0,function()if b then b()end end)a.
UIEffectUtil:delayDoCallback(c,45,function()a["image_rank"..a.arm["darkGold_rank"]]:setVisible(true)end)a.UIEffectUtil:
delayDoCallback(c,10,function()a:updateJieItem()end)end function createEventTable(a)local b={Button_achievement_finish=
function()a:onButtonToDarkGold()end,Button_back=function()a:onButtonExit()end,Button_yulan=function()a:onButtonYulan()end,
Panel_item1=function()a:onPanelIcon(1)end,Panel_item2=function()a:onPanelIcon(2)end,}local c,d=a:getDarkGoldRankMax()for e=1,
c do b["Panel_touch"..e]=function()a:onPanelAttr(e)end end for f=1,d-1 do b["Image_stone"..f.."_dark"]=function()a:
onPanelLevel(f)end end return b end function createTabSound(a)local b={Button_achievement_finish=g.soundConst.
SOUND_UI_NORMAL_CLICK,Button_back=g.soundConst.SOUND_UI_NORMAL_BACK,Button_yulan=g.soundConst.SOUND_UI_NORMAL_CLICK,
Panel_item1=g.soundConst.SOUND_CHAT_SEND_BTN,Panel_item2=g.soundConst.SOUND_CHAT_SEND_BTN,}local c,d=a:getDarkGoldRankMax()
for e=1,c do b["Panel_touch"..e]=g.soundConst.SOUND_CHAT_SEND_BTN end for f=1,d-1 do b["Image_stone"..f.."_dark"]=g.
soundConst.SOUND_CHAT_SEND_BTN end return b end end)_R("game/modules/godArm/GodArmGildGoldGiftDetailPanel",function(...
)module(...,_SU"BasePanel",_PS)GodArmProxy=_RM"godArm.GodArmProxy"FormationTipUtil=_RM"heroFormation.FormationTipUtil"_B(_M,
"dispose",224,"ctor",6039)function initLayout(a)a.panel=g.baseJsonUI:new("UI_godarm_gildGold_gift_skill")a:addWidget(a.panel)
a.labelName=a.panel:getUIByName("Label_skillname")a.labelTips=a.panel:getUIByName("Label_tips")a.labelLevel=a.panel:
getUIByName("Label_skill")a.listView=a.panel:getUIByName("ListView_des")a.imageIcon=a.panel:getUIByName("Image_skillicon")a.
labelCost=a.panel:getUIByName("Label_cost")a.labelLimit=a.panel:getUIByName("Label_active_limit")a.labelLimitNum=a.panel:
getUIByName("Label_limitnum")g.util.addLabelStroke(a.labelName,ccc3(0x9e,0x29,0x1b))g.util.addLabelStroke(a.labelTips,ccc3(
0x9e,0x29,0x1b))g.util.addLabelStroke(a.labelLevel,ccc3(0x9e,0x29,0x1b))g.util.addLabelStroke(a.labelCost,ccc3(0x9e,0x29,0x1b
))g.util.addLabelStroke(a.labelLimit,ccc3(0x9e,0x29,0x1b))a.panel:addEvent(a:createEventTable())a.panel:
addTouchBeginSoundMap(a:createTabSound())a:updateUI(true)end function createEventTable(a)local b={}b["Button_upgrade"]=
function()if a.ispreview then g.alertSuspend:showAlert(lang("translate_3125"))return end local b,c=a.proxy:
isGodArmCanAddGildGoldGift(a.arm,a.gift)if b then a.proxy:godArmAddGildGoldGift(a.arm,a.gift,function()FormationTipUtil:
showFcTip()a:updateUI()if a.cb then a.cb()end end)else g.alertSuspend:showAlert(c)end end return b end _B(_M,"createTabSound"
,1979)function updateUI(a,b)local c=g.databaseManager.godArmGildGoldGiftReader:getRowById(a.gift)a.imageIcon:loadTexture(
string.format("%sgodarmGildGold/%s.png",g.resPathConst.Icon,c.icon))local d=a.arm.gildGoldGifts[a.gift]or 0 a.labelLevel:
setText(d.."/"..c.level)a.labelName:setText(c.name)local e,f=a.proxy:isGodArmCanAddGildGoldGift(a.arm,a.gift)a.labelTips:
setText(f~=lang("translate_3126")and f or"")a.labelCost:setText((e or f==lang("translate_3126"))and lang("translate_3127")..c
.cost[d+1]or"")a:updateGift(b)a:updateLimit()end function updateGift(a,b)local c=g.databaseManager.godArmGildGoldGiftReader:
getRowById(a.gift)local d=a.arm.gildGoldGifts[a.gift]or 0 if not a.giftItem then a.giftItem={}for e,f in ipairs(c.giftid)do
local h=g.baseJsonUI:new("UI_godarm_gildGold_gift_skill_cell")table.insert(a.giftItem,h)a.listView:pushBackCustomItem(h)end
end local i=#c.giftid for j,k in ipairs(c.giftid)do local l=a.giftItem[j]:getUIByName("Label_des")local m=g.databaseManager.
herogiftReader:getRowById(k)l:setText(m.des..(i>1 and lang("translate_3128")..lang("number_"..j)..")"or""))if j==d then l:
setColor(ccc3(0x42,0xcd,0x46))else l:setColor(ccc3(0x64,0x3d,0x27))end end local n=0 if d==2 then n=55 elseif d>2 then n=100
end if b then g.uiEffectUtil:delayDoCallback(a.listView,0,function()a.listView:jumpToPercentVertical(n)end)else a.listView:
jumpToPercentVertical(n)end end function updateLimit(a)local b=g.databaseManager.godArmGildGoldGiftReader:getRowById(a.gift)
local c=b.max_time if not c then a.labelLimit:setVisible(false)a.labelLimitNum:setVisible(false)return end local d=a.proxy:
getFormationGildGoldGiftNum(a.gift)a.labelLimitNum:setText(d.."/"..c)if d>c then a.labelLimitNum:setColor(ccc3(0xdc,0x37,0x37
))else a.labelLimitNum:setColor(ccc3(0x2f,0xf1,0x35))end end function updateLimit1(a)local b=g.databaseManager.
godArmGildGoldGiftReader:getRowById(a.gift)local c=b.general_max_limit if not c then a.labelLimit1:setVisible(false)a.
labelLimit1Num:setVisible(false)return end local d=a.proxy:getPositionGildGoldGiftNum(a.arm,a.gift)a.labelLimit1Num:setText(d
.."/"..c)if d>c then a.labelLimit1Num:setColor(ccc3(0xdc,0x37,0x37))else a.labelLimit1Num:setColor(ccc3(0x2f,0xf1,0x35))end
end function getName(a)return g.panelNameConst.godArmGildGoldGiftDetailPanel end end)_R(
"game/modules/godArm/GodArmGildGoldGiftPanel",function(...)module(...,_SM"armGildGold.ArmGildGoldGiftPanel",_PS)GodArmProxy=
_RM"godArm.GodArmProxy"function ctor(a,b,c)super.super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.arm=c[1]a.preview=c[2]a.proxy=GodArmProxy:ins()a.indexTab
=a.arm.dbItem.colorgift[a.preview or a.arm.gildGoldRoute]a:initLayout()end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_godarm_gildGold_gift")a:addWidget(a.panel)a.listView=a.panel:getUIByName("ListView_85")a.labelPoint=a.panel:getUIByName(
"Label_giftpoint")a.panel:getUIByName("Panel_top"):setTouchEnabled(false)a.panelGift=g.baseJsonUI:new(
"UI_godarm_gildGold_gift_cell")a.listView:pushBackCustomItem(a.panelGift)for b=1,17 do a["skillIcon"..b]=a.panelGift:
getUIByName("Image_skill"..b.."icon")a["skillIcon"..b]:setTouchEnabled(true)a["lbSkillLv"..b]=a.panelGift:getUIByName(
"Label_skill"..b)g.util.addLabelStroke(a["lbSkillLv"..b])end a.panel:addEvent(a:createEventTable1())a.panel:
addTouchBeginSoundMap(a:createTabSound1())a.panelGift:addEvent(a:createEventTable2())a.panelGift:addTouchBeginSoundMap(a:
createTabSound2())a:updateUI()end function createEventTable1(a)local b={}b["Button_back"]=function()a:close()end b[
"Button_reset"]=function()a:resetGift()end b["Button_more"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel
,161)end return b end function resetGift(a)if a.preview then return end g.moduleManager.open(g.panelNameConst.
awakeGildGoldChangeRoutePanel,{a.arm,nil,function()a.proxy:godArmResetGildGoldGift(a.arm,function()AudioEngine.
playEffectByID(428)g.alertSuspend:showAlert(lang("dota_reset_ok"))FormationTipUtil:showFcTip()a:close()end)end})end function
onIcon(a,b)g.moduleManager.open(g.panelNameConst.godArmGildGoldGiftDetailPanel,{a.arm,a.indexTab[b],a.preview,function()a:
updateUI()end})end function updateUI(a)a.labelPoint:setText(lang("translate_3129")..(a.arm._gildGoldGiftPoint-a.arm.
_gildGoldGiftPointUsed))for b=1,17 do local c=g.databaseManager.godArmGildGoldGiftReader:getRowById(a.indexTab[b])a[
"skillIcon"..b]:loadTexture(string.format("%sgodarmGildGold/%s.png",g.resPathConst.Icon,c.icon))local d=a.arm.gildGoldGifts[a
.indexTab[b]]or 0 a["lbSkillLv"..b]:setText(d.."/"..c.level)g.util:shader(a["skillIcon"..b],(d>0 or a.proxy:
isGodArmCanAddGildGoldGift(a.arm,a.indexTab[b]))and 0 or 1,true)end end function getName(a)return g.panelNameConst.
godArmGildGoldGiftPanel end end)_R("game/modules/godArm/GodArmGildGoldPanel",function(...)module(...,_SU
"tierPromotion.BasePurpleDarkGoldPanel",_PS)arm=nil ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"BaseItemBigIcon=_RS
"itemIcon.BaseItemBigIcon"ArmGildGoldUtil=_RM"armGildGold.AwakeGildUtil"HeroProgressItemSlot=_RM
"heroFormation.component.HeroProgressItemSlot"GodArmProxy=_RM"godArm.GodArmProxy"ArmSucessEffectUtil=_RM
"arm.ArmSucessEffectUtil"FormationTipUtil=_RM"heroFormation.FormationTipUtil"UIEffectUtil=_RU"UIEffectUtil"is_level_up=nil
select_level=nil _tierMode="ctg"_proxyField="GodArmProxy"_utilField="ArmGildGoldUtil"_resList={"common/hero_gildGold_effect",
"common/zijin_xuanwoTX","common/zijinpingTX_yan","common/zijin_mowangTX1","common/anjinTX_dianliang2",
"common/anjinTX_dianliang1","common/fushi_xin","common/liujinUI_bg_effect",}_giftChangeNoteKey="GILD_GOLD_GIFT_CHANGE"
_closeFormationNoteKey="HERO_ARM_PANEL_CLOSE"_lihuiOkNoteKey="ARM_TO_GOLD_OK"_typeBtnName="Button_yulan"_bottleWidgetName=
"Button_level"_strokeAttrLabels=true _hasRankIcon2=false _rankEffectName="hero_gildGold_effect"_rankEffectPos=ccp(70,70)
_rankEffectScale=1 _playRankEffectOnUp=true _bgEffectName="liujinUI_bg_effect"_slotCount=2 _armBgPosY=150 _cost1BaseColor=
ccc3(0xff,0xff,0xff)_cost2BaseColor=ccc3(0xff,0xff,0xff)_strokeQuality9=false _configNumKey="godarm_gildGold_number"
_rankField="gildGold_rank"_levelField="gildGold_level"_isMaxMethod="isGildGoldMax"_getRankLevelMethod=
"getGildGoldRankAndLevel"_getNextRankLevelMethod="getNextGildGoldRankAndLevel"_maxLevelLangKey="translate_4241"
_levelFmtLangKey="translate_4242"_upReaderKey="godArmGildGoldUpReader"_giftPointField="gildGold_gift_point"_giftPointOptional
=true _allAttrsField="gildGold_all_atts"_specialAttrLangKey="translate_4243"_condMaxLangKey="translate_4244"
_condPrereqLangKey="translate_4259"_giftRedPointMethod="isGildGoldGiftRedPoint"_setCanUpMethod="setCanGildGoldUp"
_showOkMethod="showUpGildGoldOkPanel"_onButtonUpMethod="onButtonGildGold"_sendUpMethod="sendGodArmToGildGold"_beforeIdField=
"before_gildGold"_okPanelNameKey="awakeGildGoldOkPanel"_yulanPanelNameKey="awakeGildGoldNewArmPanel"_attrPanelNameKey=
"armGildGoldAttrPanel"_attrUnionField="gildGold_union1"_attrUnionArgKey="gildGold_union"_routeValField="gildGoldRoute"
_routePanelNameKey="godArmGildGoldRoutePanel"_giftPanelNameKey="godArmGildGoldGiftPanel"function getJsonName(a)return
"UI_godarm_gildGold_main"end function getName(a)return g.panelNameConst.godArmGildGoldPanel end function _initCtgExtraUI(a)a.
panel_coin=a._panel:getUIByName("Panel_item4")a._label_pinji_title=a._panel:getUIByName("Label_pinji_title")a.panelBgEffect=a
._panel:getUIByName("Panel_3_effect")g.util.addLabelStroke(a._lb_heroname,ccc3(0x83,0x1c,0x78),2)g.util.addLabelStroke(a.
_label_pinji_title,ccc3(0x83,0x1c,0x78),2)g.util.addLabelStroke(a._lb_class)end function setCanGildGoldUp(a,b)a:
_setCanTierUp(b)if not b and a.panel_coin then a.panel_coin:setVisible(false)elseif b and a.panel_coin then a.panel_coin:
setVisible(a._img_copper:isVisible())end end _B(_M,"showUpGildGoldOkPanel",135,"onButtonGildGold",131)function initJieItem(a)
for b=1,3 do local c=HeroGildGoldJieItem:new()a["panel_rank"..b]:addChild(c,0)local d=a["panel_rank"..b]:getSize()c:
setAnchorPoint(ccp(0.5,0.5))c:setPosition(ccp(d.width/2,d.height/2))c:setScale(0.8)a["item_jie"..b]=c end end function
_resolveMaterialsSpec(a,b)local c=a.arm.dbItem local d=c["gildGold_cost_item"]local e=c.gildGold_cost_num[b]return d[1][1],e[
1],d[1][2],e[2],c["gildGold_cost_coin"]end end)_R("game/modules/godArm/GodArmGildGoldRoutePanel",function(...)module(...,_SU
"BasePanel",_PS)GodArmProxy=_RM"godArm.GodArmProxy"_B(_M,"dispose",224,"ctor",4577)function initLayout(a)a.panel=g.baseJsonUI
:new("UI_godarm_gildGold_giftintro")a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a
:createTabSound())a:updateUI()end function createEventTable(a)local b={}b["Button_atk"]=function()if a.arm.gildGoldRoute==0
then g.moduleManager.open(g.panelNameConst.awakeGildGoldChangeRoutePanel,{a.arm,1,function()a.proxy:
godArmChooseGildGoldRoute(a.arm,1,function()g.moduleManager.open(g.panelNameConst.godArmGildGoldGiftPanel,{a.arm})a:close()
end)end})end end b["Button_def"]=function()if a.arm.gildGoldRoute==0 then g.moduleManager.open(g.panelNameConst.
awakeGildGoldChangeRoutePanel,{a.arm,2,function()a.proxy:godArmChooseGildGoldRoute(a.arm,2,function()g.moduleManager.open(g.
panelNameConst.godArmGildGoldGiftPanel,{a.arm})a:close()end)end})end end b["Button_nor"]=function()if a.arm.gildGoldRoute==0
then g.moduleManager.open(g.panelNameConst.awakeGildGoldChangeRoutePanel,{a.arm,3,function()a.proxy:
godArmChooseGildGoldRoute(a.arm,3,function()g.moduleManager.open(g.panelNameConst.godArmGildGoldGiftPanel,{a.arm})a:close()
end)end})end end b["Button_atkview"]=function()if a.arm.gildGoldRoute==0 then g.moduleManager.open(g.panelNameConst.
godArmGildGoldGiftPanel,{a.arm,1})end end b["Button_defview"]=function()if a.arm.gildGoldRoute==0 then g.moduleManager.open(g
.panelNameConst.godArmGildGoldGiftPanel,{a.arm,2})end end b["Button_norview"]=function()if a.arm.gildGoldRoute==0 then g.
moduleManager.open(g.panelNameConst.godArmGildGoldGiftPanel,{a.arm,3})end end return b end _B(_M,"createTabSound",6062,
"updateUI",2)function getName(a)return g.panelNameConst.godArmGildGoldRoutePanel end end)_R(
"game/modules/godArm/GodArmMainPanel",function(...)module(...,_SU"BasePanel",_PS)GodArmInfoUIAdapter=_RM
"godArm.component.GodArmInfoUIAdapter"GodArmWashUIAdapter=_RM"godArm.component.GodArmWashUIAdapter"GodArmUpgradeUIAdapter=_RM
"godArm.component.GodArmUpgradeUIAdapter"GodArmRealWashUIAdapter=_RM"godArm.component.GodArmRealWashUIAdapter"
GodArmGoldUIAdapter=_RM"godArm.component.GodArmGoldUIAdapter"ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"FormationUtil=
_RM"heroFormation.FormationUtil"FormationProxy=_RM"formation.FormationProxy"GodArmProxy=_RM"godArm.GodArmProxy"TabButtonList=
require"ui.TabButtonList"UIEffectUtil=require"ui.UIEffectUtil"CircularQueue=require"lib.CircularQueue"PAGE_INFO=1 PAGE_WASH=2
PAGE_ADVANCE=3 PAGE_REAL_WASH=4 PAGE_GOLD=5 TYPE_DEFAULT=0 TYPE_FORMATION=1 adapterMap={}adapterMap[PAGE_INFO]=
GodArmInfoUIAdapter adapterMap[PAGE_WASH]=GodArmWashUIAdapter adapterMap[PAGE_ADVANCE]=GodArmUpgradeUIAdapter adapterMap[
PAGE_REAL_WASH]=GodArmRealWashUIAdapter adapterMap[PAGE_GOLD]=GodArmGoldUIAdapter resourcesUIMap={}resourcesUIMap[PAGE_INFO]=
{g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_WASH]={{g.priceTypeConst.ITEM,19007},g
.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_REAL_WASH]={g.priceTypeConst.FC,{g.priceTypeConst.ITEM,19011
},g.priceTypeConst.GOLD}resourcesUIMap[PAGE_GOLD]={g.priceTypeConst.FC,{g.priceTypeConst.ITEM,19011},g.priceTypeConst.GOLD}
_B(_M,"ctor",6875,"addNoter",6184,"removeNoter",5261,"dataReady",3664,"loadRes",3672,"removeRes",3675,"initLayout",7602,
"initQueue",3950,"touchChangeArm",3794,"createTabSound",4109,"createEventTable",5059,"leftHandler",4352,"rightHandler",4351,
"bagUpdate",7230,"updateRedPoint",6098)function updateAttr(a,b)a.item=b.data a:updateRedPoint()end _B(_M,"setItem",188,
"setPage",2913,"initTabButtons",8068,"_tabBtnsHandler",1503,"setTabBtnListVisible",6799,"isArmCanRealWash",2865,
"isArmCanGold",2487,"showUIAdapter",7073,"getUIAdapter",6889,"addResourceUI",5907,"sendRemoveArm",2132,"sendChangeArm",6820,
"getName",412,"closeHandler",143,"clear",6857,"onDarkGold",1565,"close",1471)end)_R("game/modules/godArm/GodArmProxy",
function()return function(...)module(...,_SC"BaseProxy",_PS)ItemFactory=_RS("item.ItemFactory"):ins()TemplateItem=_RS
"item.TemplateItem"FormationTipUtil=_RM"heroFormation.FormationTipUtil"attr_map={1,9,4}_B(_M,"ins",951,"ctor",1013)function
init(a)a.realwash_map=g.mainData.userdata.godArm_realwash_map a.godArm_realwash_config=g.mainData.userdata.
godArm_realwash_config end function getRealWashIndexOpenLevel(a,b,c)local d=a.realwash_map[b]if(d)then return d[c]end end
function redPointWash(a,b)if g.mainData.userdata.godArm_close==true then return false end local c,d=b:getMaxUpgradeLv()if d==
true then return false end local e,f,h=a:getWashAttrAndIfMax(b)if h==true then return false end local i=a:isGodArmCanWash(b,
is_ten,false)return i end function washGodArm(a,b,c,d)local e,f=b:getMaxUpgradeLv()if f==true then g.alertSuspend:showAlert(
lang("translate_851"))return end local h,i,j=a:getWashAttrAndIfMax(b)if j==true then g.alertSuspend:showAlert(lang(
"translate_852"))return end local k=a:isGodArmCanWash(b,c,true)if k==false then return end local l=function()local e=function
(e,f)a:onWashGodArm(e,f,b,d,c)end g.network:sendMsg(g.netConst.CS_GODARM_WASH,e,{b.id,c})end local m,n,o,p=a:
getWashAttrAndIfMax(b)if p==true then local q={cancelCb=nil,sureCb=l,tip1=lang("translate_853"),tip2="",spendNum=0,title=
lang("prompt"),cancelBtnText=lang("cancel"),sureBtnText=lang("ok")}g.moduleManager.open(g.panelNameConst.spendGoldPanel,q)
else l()end end function onWashGodArm(a,b,c,d,e,f)d:setLastWash(b)local h=1 if f==true then h=10 end d:addWashConsumeItem(d:
getWashCostItem()[1],d:getWashCostItem()[2]*h)if e then e(d,f)end sendNotification(g.noteConst.NOTE_WASH_OK,d)end function
washGodArmSave(a,b,c)local d=function(d,e)a:onWashGodArmSave(d,e,b,c)end g.network:sendMsg(g.netConst.CS_GODARM_WASH_SAVE,d,{
b.id})end function onWashGodArmSave(a,b,c,d,e)local f={}for h,i in ipairs(d.dbItem["wash_base"])do local j=nil if(type(i)==
"number")then j=i f[j]=h elseif(type(i)=="table")then for k,l in ipairs(i)do j=l f[j]=h end end end local m={}for n,o in
pairs(f)do table.insert(m,{n,d:getLastWashAttrByKey(n)})end d:setLastWash({0,0,0})d:setWash(b,m)if e then e(d,m)end
sendNotification(g.noteConst.NOTE_WASH_SAVE_OK,d)sendNotification(g.noteConst.ARM_DEVELOP_BAG_UPDATE)end function
washGodArmCancel(a,b,c)local d,e,f,h=a:getWashAttrAndIfMax(b)local i=function()local d=function(d,e)a:onWashGodArmCancel(d,e,
b,c)end g.network:sendMsg(g.netConst.CS_GODARM_WASH_CANCEL,d,{b.id})end if h==true then local j={cancelCb=nil,sureCb=i,tip1=
lang("translate_853"),tip2="",spendNum=0,title=lang("prompt"),cancelBtnText=lang("cancel"),sureBtnText=lang("ok")}g.
moduleManager.open(g.panelNameConst.spendGoldPanel,j)else i()end end function onWashGodArmCancel(a,b,c,d,e)d:setLastWash({0,0
,0})if e then e(d)end sendNotification(g.noteConst.NOTE_WASH_OK,d)end function washGodArmOneKey(a,b,c)local d,e=b:
getMaxUpgradeLv()if e==true then g.alertSuspend:showAlert(lang("translate_851"))return end local f,h,i=a:getWashAttrAndIfMax(
b)if i==true then g.alertSuspend:showAlert(lang("translate_852"))return end local j,k=a:getOneKeyVipLimit()if j==false then g
.alertSuspend:showAlert("vip"..k..lang("translate_854"))return end local l=a:isGodArmCanWash(b,false,true)if l==false then
return end local m=function(d,e)a:onWashGodArmOneKey(d,e,b,c)end g.network:sendMsg(g.netConst.CS_GODARM_WASH_ONEKEY,m,{b.id})
end function onWashGodArmOneKey(a,b,c,d,e)Logger.showInfo("onWashGodArmSave---%s",b)for f,h in pairs(b.cost)do d:
addWashConsumeItem(f,h)end local i={}for j,k in ipairs(d.dbItem["wash_base"])do local l=nil if(type(k)=="number")then l=k i[l
]=b.washInfo[j]elseif(type(k)=="table")then for m,n in ipairs(k)do l=n i[l]=b.washInfo[j]end end end local o={}for p,q in
pairs(i)do table.insert(o,{p,q-d:getWashAttrByKey(p)})end d:setLastWash({0,0,0})d:setWash(b.washInfo)if e then e(d,o)end
sendNotification(g.noteConst.NOTE_WASH_OK,d)sendNotification(g.noteConst.ARM_DEVELOP_BAG_UPDATE)end function isGodArmCanWash(
a,b,c,d)local e=1 if c==true then e=10 end local f=b:getWashCostItem()[1]local h=b:getWashCostItem()[2]local i=g.mainData.
bagData:getNumByTempId(f)Logger.showInfo("isGodArmCanWash--%s--%s",h,i)if h*e>i then if d==true then g.alertSuspend:
showAlert(lang("translate_855"))end return false else return true end end function getWashAttrAndIfMax(a,b)local c={}local d=
false local e=true local f=true for g=1,3 do c[g]={}c[g]["cur_attr"]=b:getWashAttrByIndex(g)c[g]["max_attr"]=b.dbItem[
"wash_max_value"][b["upgrade_level"]+1][g]if b["godArm_last_wash"][g]~=nil then c[g]["last_attr"]=b["godArm_last_wash"][g]if
c[g]["last_attr"]~=0 then d=true end else c[g]["last_attr"]=0 end if c[g]["last_attr"]<0 then f=false end if c[g]["cur_attr"]
>=c[g]["max_attr"]then c[g]["is_full"]=true else c[g]["is_full"]=false e=false end end f=f and d return c,d,e,f end function
getOneKeyVipLimit(a)if g.mainData.userdata.vip>=g.databaseManager.currentConfigReader:getOneKeyGodVipLimit()then return true,
g.databaseManager.currentConfigReader:getOneKeyGodVipLimit()else return false,g.databaseManager.currentConfigReader:
getOneKeyGodVipLimit()end end function redPointUpgrade(a,b)if g.mainData.userdata.godArm_close==true then return false end
local c=a:getUpCost(b)if c~=true then return false end local d,e,f=a:getWashAttrAndIfMax(b)return f end function getUpCost(a,
b)local c,d=b:getMaxUpgradeLv()if b.upgrade_level+1>b:getMaxUpgradeLv()then return-1,-1,-1 end local e=true local f={}for h,i
in pairs(b.dbItem["upgrade_item_cost_num"][b.upgrade_level+1])do if tonumber(i)~=0 then local j={}j["item_id"]=b.dbItem[
"upgrade_item_cost"][b.upgrade_level+1][h]j["need_num"]=tonumber(i)j["enough"]=true local k=a.TemplateItem:new()k:initData(j[
"item_id"],1)j["item_name"]=k.dbItem.name local l=0 local m=g.itemFactory:getItemTypeByTid(j["item_id"])if m==g.itemConsts.
ITEM_TYPE_GOD then l=a:getLuoArmNum(b,j["item_id"])else l=g.mainData.bagData:getNumByTempId(j["item_id"])end j["have_num"]=l
if l<j["need_num"]then j["enough"]=false e=false end table.insert(f,j)end end local n={}n["need_num"]=b.dbItem[
"upgrade_copper_cost"][b.upgrade_level+1]n["have_num"]=g.mainData.userdata:getCopper()n["enough"]=g.spendManager:
checkIsEnoughByFixTb({{g.priceTypeConst.COPPER,n["need_num"]}},isShowAlert)if n["enough"]==false then e=false end return e,f,
n end function getLuoArmNum(a,b,c)local d=g.mainData.bagData:getItemByTempId(c)if not d then return 0 end local e=0 for f,h
in pairs(d)do local i=true if b and b["id"]==h["id"]then i=false end if h:isHasWashed()==true or h.upgrade_level>0 or h:
isHaveRealWashed()then i=false end if i then e=e+1 end end return e end function upgradeGodArm(a,b,c)local d=a:getUpCost(b)if
d~=true then return end local e,f,h=a:getWashAttrAndIfMax(b)if h==false then g.alertSuspend:showAlert(lang("translate_856"))
return end local i=function(d,e)a:onUpgradeGodArm(d,e,b,c)end g.network:sendMsg(g.netConst.CS_GODARM_UPGRADE,i,{b.id})end
function onUpgradeGodArm(a,b,c,d,e)g.mainData.userdata:delCopper(d.dbItem["upgrade_copper_cost"][d.upgrade_level+1])d:
setUpgradeLevel(d:getUpgradeLevel()+1)d:setWash({0,0,0})if e then e(d)end sendNotification(g.noteConst.GODARM_ATTR_UPDATE,d
)sendNotification(g.noteConst.ARM_DEVELOP_BAG_UPDATE)end function isCanRealWash(a,b,c)local d=b["origin_quality"]local e=a.
realwash_map[d][c]if(not e)then return false end if(b["upgrade_level"]<e)then g.alertSuspend:showAlert(string.format(lang(
"translate_1085"),e,c))return false end local f=a.godArm_realwash_config["godarm_wash_item"][c]local h=a.
godArm_realwash_config["godarm_wash_money"][c]if(g.mainData.bagData:getNumByTempId(f[2])>=f[3])then return true,"use_item"
else if(g.spendManager:checkIsEnoughByInfo(h[1],h[3],true)==false)then return false else return true,"use_res"end end end
function sendGodArmOneKeyRealWash(a,b,c,d,e)local f,h=a:isCanRealWash(b,c)if(f==false)then return end g.network:sendMsg(
"forge.godArmOneKeyRealWash",function(d,f)a:onGodArmOneKeyRealWash(d,f,b,c,h,e)end,{b.id,c-1,d})end function
onGodArmOneKeyRealWash(a,b,c,d,e,f,h)if type(b)~="table"then return end d:setLastRealWashId(e,b["washId"])d:addRealWashCount(e)local i=b["cost"]if type(i)=="table"and i[1]
~=4 then g.spendManager:spendByInfo(i[1],i[3])end if(h)then h(b)end end function sendGodArmRealWash(a,b,c,d)local e,f=a:
isCanRealWash(b,c)if(e==false)then return end g.network:sendMsg("forge.godArmRealWash",function(e,g)a:onGodArmRealWash(e,g,b,
c,f,d)end,{b.id,c-1})end function onGodArmRealWash(a,b,c,d,e,f,h)if(f=="use_res")then local i=a.godArm_realwash_config[
"godarm_wash_money"][e]g.spendManager:spendByInfo(i[1],i[3])end d:setLastRealWashId(e,b)d:addRealWashCount(e)if(h)then h()end
end function sendGodArmRealWashSave(a,b,c,d)g.network:sendMsg("forge.godArmRealWashSave",function(e,f)a:onGodArmRealWashSave(
e,f,b,c,d)end,{b["id"],c-1})end function onGodArmRealWashSave(a,b,c,d,e,f)d:saveRealWashId(e)if(f)then f()end
sendNotification(g.noteConst.GODARM_ATTR_UPDATE,d)end function sendGodArmRealWashCancel(a,b,c,d)g.network:sendMsg(
"forge.godArmRealWashCancel",function(e,f)a:onGodArmRealWashCancel(e,f,b,c,d)end,{b["id"],c-1})end function
onGodArmRealWashCancel(a,b,c,d,e,f)d:setLastRealWashId(e,nil)if(f)then f()end end function sendGodArmLock(a,b,c)g.network:
sendMsg("forge.godArmLock",function(d,e)a:onGodArmLock(d,e,b,c)end,{b["id"]})end function onGodArmLock(a,b,c,d,e)d.
godArm_lock=1 g.alertSuspend:showAlert(lang("zyl_3"))if(e)then e()end end function sendGodArmUnLock(a,b,c)g.network:sendMsg(
"forge.godArmUnLock",function(d,e)a:onGodArmUnLock(d,e,b,c)end,{b["id"]})end function onGodArmUnLock(a,b,c,d,e)d.godArm_lock=
0 g.alertSuspend:showAlert(lang("zyl_4"))if(e)then e()end end function isRealWashWilldelAttr(a,b,c)if(b["realwash_attr_num"]>
c["realwash_attr_num"])then local d=b:getRealWashId(4)if(d)then return true end elseif(b["realwash_attr_num"]<c[
"realwash_attr_num"])then local e=c:getRealWashId(4)if(e)then return true end end return false end function
isCanRealWashSwap(a,b,c,d)if(b==nil or c==nil)then return false end local e=nil for f=1,4 do local h=b:getLastRealWashId(f)if
(h)then if(d)then g.alertSuspend:showAlert(lang("translate_1086"))end return false end local i=c:getLastRealWashId(f)if(i)
then if(d)then g.alertSuspend:showAlert(lang("translate_1086"))end return false end end for j=1,4 do local k=b:getRealWashId(
j)if(k)then return true end end for l=1,4 do local m=c:getRealWashId(l)if(m)then return true end end if(d)then g.alertSuspend
:showAlert(lang("translate_1087"))end return false end function sendGodArmRealWashSwap(a,b,c,d)local e=a.
godArm_realwash_config["realwash_change_use"][1]if(g.spendManager:checkIsEnoughByInfo(e[1],e[3],true)==false)then return end
g.network:sendMsg("forge.godArmRealWashSwap",function(e,f)a:onGodArmRealWashSwap(e,f,b,c,d)end,{b["id"],c["id"]})end function
onGodArmRealWashSwap(a,b,c,d,e,f)local h=a.godArm_realwash_config["realwash_change_use"][1]g.spendManager:spendByInfo(h[1],h[
3])for i=1,4 do local j=d:getRealWashId(i)local k=e:getRealWashId(i)d:setRealWashId(i,k)e:setRealWashId(i,j)end d:
swapSetCalculateFlag()e:swapSetCalculateFlag()if(f)then f()end sendNotification(g.noteConst.GODARM_REALWASH_SWAP_OK
)sendNotification(g.noteConst.GODARM_ATTR_UPDATE,d)end function redPointToRedGold(a,b)if g.mainData.userdata.godArm_close==
true then return false end if not b:getIsCanGold()then return false end if b:isGoldMax()then return false end local c=b:
getGoldGem()local d=0 for e,f in ipairs(c)do if not f.id or f.id==0 then if 0~=g.mainData.bagData:getNumByTempId(c[e].db_id)
then return true elseif a:getCanComposeGem(f.db_id)then return true end else d=d+1 end end if d==4 then if b["dbItem"][
"quality"]==6 then return a:getCanToGold(b)else return a:getCanToRed(b)end end return false end function getMaxRedGoldLevel(a
)local b=g.mainData.userdata.currentConfig["godarm_gold_number"]return b[1],b[2]end function getRedGoldCost(a,b)local c,d,e,f
=0,0,0,0 if b["dbItem"]["quality"]==5 then c=b["dbItem"]["red_cost_num"]d=b["dbItem"]["red_cost"]e=b:getRedRank()f=b["dbItem"
]["red_cost_coin_num"]elseif b["dbItem"]["quality"]==6 then d=b["dbItem"]["gold_cost"]c=b["dbItem"]["gold_cost_num"]e=b:
getGoldRank()f=b["dbItem"]["gold_cost_coin_num"]end local h=a:getNoOperationGodArm(d,b)local i={id=d,cost_num=c[e+1],have_num
=#h,cost_copper_num=f[e+1],have_copper_num=g.mainData.userdata:getCopper()}return i end function getGoldGem(a,b)local c=b:
getGoldGem()local d={}for e=1,4 do local f=g.databaseManager.itemGodarmGemReader:getRowById(c[e].db_id)local h=g.mainData.
bagData:getItemByTempId(c[e].db_id)d[e]={db_id=c[e].db_id,id=c[e].id or 0,icon=f["small_pic"],name=f["name"],des=f["des"],
quality=f["quality"],num=0,gem_id=0,red=false,before_id=f["before"],}if h[1]then d[e].num=h[1]["num"]d[e].gem_id=h[1]["id"]
end if 0==d[e].id then if b:getIsCanGold()then if d[e].num>=1 then d[e].red=true end if not d[e].red and a:getCanComposeGem(c
[e].db_id)then d[e].red=true end end end end return d end function getCanComposeGem(a,b)local c=g.databaseManager.
itemGodarmGemReader:getRowById(b)local d=c["before"]if d then local e=g.mainData.bagData:getItemByTempId(d)if e[1]then if e[1
]["num"]>=2 then return true end end return a:getCanComposeGem(d)else return false end end function getCanToRed(a,b,c)if 1~=b
["dbItem"]["red_open"]then if c then g.alertSuspend:showAlert(lang("translate_1895"))end return false end if b["dbItem"][
"quality"]>=6 then if c then g.alertSuspend:showAlert(lang("translate_1896"))end return false end local d=b:getGoldGem()for e
,f in ipairs(d)do if not f.id then if c then g.alertSuspend:showAlert(lang("translate_1897"))end return false end end local h
=b:getRedRank()local i=a:getNoOperationGodArm(b["dbItem"]["red_cost"],b)local j=b["dbItem"]["red_cost_num"][h+1]if not j or j
>#i then if c then g.alertSuspend:showAlert(lang("translate_1898"))end return false end local k=b["dbItem"][
"red_cost_coin_num"][h+1]if not k or k>g.mainData.userdata:getCopper()then if c then g.alertSuspend:showAlert(lang("pet_11"))
end return false end return true end function getNoOperationGodArm(a,b,c)local d=g.mainData.bagData:getGodArms()local e={}for
f,h in ipairs(d)do if(b==h["templateId"])and(not h:isHasWashed())and(not h:isHaveRealWashed())and(h["upgrade_level"]==0)then
if(not c)or h["id"]~=c["id"]then table.insert(e,h)end end end return e end function getCanToGold(a,b,c)if 1~=b["dbItem"][
"gold_open"]then if c then g.alertSuspend:showAlert(lang("translate_1899"))end return false end if b:isGoldMax()then if c
then g.alertSuspend:showAlert(lang("translate_1900"))end return false end local d=b:getGoldGem()for e,f in ipairs(d)do if not
f.id then if c then g.alertSuspend:showAlert(lang("translate_1897"))end return false end end local h=b:getGoldRank()local i=a
:getNoOperationGodArm(b["dbItem"]["gold_cost"])local j=b["dbItem"]["gold_cost_num"][h+1]if not j or j>#i then if c then g.
alertSuspend:showAlert(lang("translate_1898"))end return false end local k=b["dbItem"]["gold_cost_coin_num"][h+1]if not k or
k>g.mainData.userdata:getCopper()then if c then g.alertSuspend:showAlert(lang("pet_11"))end return false end return true end
function addGem(a,b,c,d,e)g.network:sendMsg("forge.attachGemToGodArm",function(f,g)a:onAddGem(f,g,b,c,d,e)end,{b["id"],c,d})
end function onAddGem(a,b,c,d,e,f,h)if"ok"==b then d:setGoldGem(f,e)if h then h()end sendNotification(g.noteConst.
GODARM_TOGOLD_ADDGEM,f)a.FormationTipUtil:showFcTip()end end function godArmToRed(a,b,c)g.network:sendMsg("forge.toRedGodArm"
,function(d,e)a:onGodArmToRed(d,e,b,c)end,{b["id"]})end function onGodArmToRed(a,b,c,d,e)if"ok"==b then local f=d:getRedRank(
)local h=d["dbItem"]["red_cost_coin_num"][f+1]g.mainData.userdata:delCopper(h)local i=d:setRedRank(f+1)if e then e(i)end if i
then sendNotification(g.noteConst.GODARM_TO_RED,d)end a.FormationTipUtil:showFcTip()end end function godArmToGold(a,b,c)g.
network:sendMsg("forge.toGoldGodArm",function(d,e)a:onGodArmToGold(d,e,b,c)end,{b["id"]})end function onGodArmToGold(a,b,c,d,
e)if"ok"==b then local f=d:getGoldRank()local h=d["dbItem"]["gold_cost_coin_num"][f+1]g.mainData.userdata:delCopper(h)local i
=d:setGoldRank(f+1)if e then e(i)end if i then sendNotification(g.noteConst.GODARM_TO_GOLD,d)end a.FormationTipUtil:
showFcTip()end end function sendGodArmToDarkGold(a,b,c)if(a:isGodArmCanToDarkGold(b,true)==false)then return end g.network:
sendMsg("forge.toDarkGoldGodArm",function(d,e)a:onToDarkGold(d,e,b,c)end,{b.id})return true end function
isGodArmCanToDarkGold(a,b,c)local d=b["dbItem"]["darkGold_open"]if not d or d~=1 then if(c)then g.alertSuspend:showAlert(
lang("translate_2493"))end return false end if b:isDarkGoldMax()then if(c)then g.alertSuspend:showAlert(lang("translate_2494"
))end return false end if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_GOLD then if(c)then g.alertSuspend:showAlert(
string.format(lang("translate_2495")))end return false end local e=b.darkGold_level_attr_index+1 local f=b.dbItem.
darkGold_cost_coin if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f or 0,c)then return false end local h=b
.dbItem local i=h.darkGold_cost1_id local j=h.darkGold_cost1_num local k=h.darkGold_cost2_id local l=h.darkGold_cost2_num if
i then local m=i local n=j[e]if n>g.mainData.bagData:getNumByTempId(m)then if c then g.moduleManager.open(g.panelNameConst.
bagGuidePanel,{type="item",data=m})end return false end end local o=g.mainData.userdata.currentConfig[
"god_arm_darkGold_number"][2]if k and e%o==0 then local p=k local q=l[b.darkGold_rank+1]if q>#a:getNoOperationGodArm(p)then
if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=p})end return false end end return true end
function isGodArmCanToPurpleGold(a,b,c)local d=1 if not d or d~=1 then if(c)then g.alertSuspend:showAlert(lang(
"translate_2925"))end return false end if b:isPurpleGoldMax()then if(c)then g.alertSuspend:showAlert(lang("translate_2926"))
end return false end if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then if(c)then g.alertSuspend:showAlert(
string.format(lang("translate_2927")))end return false end local e=b.purpleGold_level_attr_index+1 local f=b.dbItem.
purpleGold_cost_coin if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f or 0,c)then return false end local h
=b.dbItem local i=h.purpleGold_cost1_id local j=h.purpleGold_cost1_num local k=h.purpleGold_cost2_id local l=h.
purpleGold_cost2_num if i then local m=i local n=j[e]if n>g.mainData.bagData:getNumByTempId(m)then if c then g.moduleManager.
open(g.panelNameConst.bagGuidePanel,{type="item",data=m})end return false end end local o=g.mainData.userdata.currentConfig[
"godarm_purpleGold_number"][2]if k then local p=k local q=l[e]if q>#a:getNoOperationGodArm(p)then if c then g.moduleManager.
open(g.panelNameConst.bagGuidePanel,{type="item",data=p})end return false end end return true end function onToDarkGold(a,b,c
,d,e)if(b=="ok")then local f=d.darkGold_level_attr_index+1 local h=d.dbItem.darkGold_cost_coin g.mainData.userdata:delCopper(
h)d:darkGoldLevelUp()sendNotification(g.noteConst.GODARM_TO_DARK_GOLD,d)if(d:isDarkGoldMax())then if d.formationPos then
local i=g.mainData.heroFormationData:updateArmUnionState(d.formationPos)g.tipsManager:showAttributeChangeTips({["union"]=i,[
"gap"]=-50})end d:initSuit()end if(e)then e()end end end function sendGodArmToPurpleGold(a,b,c)if(a:isGodArmCanToPurpleGold(b
,true)==false)then return end g.network:sendMsg("forge.toPurpleGoldGodArm",function(d,e)a:onToPurpleGold(d,e,b,c)end,{b.id})
return true end function onToPurpleGold(a,b,c,d,e)if(b=="ok")then local f=d.purpleGold_level_attr_index+1 local h=d.dbItem.
purpleGold_cost_coin g.mainData.userdata:delCopper(h)d:purpleGoldLevelUp()sendNotification(g.noteConst.GODARM_TO_DARK_GOLD,d)
if(d:isPurpleGoldMax())then if d.formationPos then local i=g.mainData.heroFormationData:updateArmUnionState(d.formationPos)g.
tipsManager:showAttributeChangeTips({["union"]=i,["gap"]=-50})end end if(e)then e()end end end local TIER_SPECS={color={
openField="colorGold_open",isMax="isColorGoldMax",minQualTo="ITEN_QUALITY_PURPLE_GOLD",minQualEnter=
"ITEN_QUALITY_PURPLE_GOLD",langNotOpen="translate_3469",langMax="translate_3470",langQual="translate_3471",idxField=
"colorGold_level_attr_index",coinField="colorGold_cost_coin",costItemField="colorGold_cost_item",costNumField=
"colorGold_cost_num",levelUpMethod="colorGoldLevelUp",setGiftsMethod="setColorGoldGifts",giftsField="colorGoldGifts",
routeField="colorGoldRoute",usedField="_colorGoldGiftPointUsed",pointField="_colorGoldGiftPoint",updateMapMethod=
"updateColorGoldGiftMap",rankField="colorGold_rank",isUpMethod="isUpColorGold",addGiftReader="godArmColorGoldGiftReader",
checkGiftReader="godArmColorGoldGiftReader",langRankLimit="translate_3141",giftNote="COLOR_GOLD_GIFT_CHANGE",rpcTo=
"forge.toColorGoldGodArm",rpcChangeRoute="forge.changeColorGoldGodArmRoute",rpcChooseRoute="forge.chooseColorGoldGodArmRoute"
,rpcResetGift="forge.resetColorGoldGodArmGift",rpcAddGift="forge.addColorGoldGodArmGift",},tray={openField="trayGold_open",
isMax="isTrayGoldMax",minQualTo="ITEN_QUALITY_COLOR_GOLD",minQualEnter="ITEN_QUALITY_PURPLE_GOLD",langNotOpen=
"translate_3925",langMax="translate_3926",langQual="translate_3927",idxField="trayGold_level_attr_index",coinField=
"trayGold_cost_coin",costItemField="trayGold_cost_item",costNumField="trayGold_cost_num",levelUpMethod="trayGoldLevelUp",
setGiftsMethod="setTrayGoldGifts",giftsField="trayGoldGifts",routeField="trayGoldRoute",usedField="_trayGoldGiftPointUsed",
pointField="_trayGoldGiftPoint",updateMapMethod="updateTrayGoldGiftMap",rankField="trayGold_rank",isUpMethod="isUpTrayGold",
addGiftReader="godArmTrayGoldGiftReader",checkGiftReader="godArmTrayGoldGiftReader",langRankLimit="translate_3749",giftNote=
"COLOR_GOLD_GIFT_CHANGE",rpcTo="forge.toNirvanaGoldGodArm",rpcChangeRoute="forge.changeNirvanaGoldGodArmRoute",rpcChooseRoute
="forge.chooseNirvanaGoldGodArmRoute",rpcResetGift="forge.resetNirvanaGoldGodArmGift",rpcAddGift=
"forge.addNirvanaGoldGodArmGift",},gild={openField="gildGold_open",isMax="isGildGoldMax",minQualTo="ITEN_QUALITY_TRAY_GOLD",
minQualEnter="ITEN_QUALITY_PURPLE_GOLD",langNotOpen="translate_3925",langMax="translate_3926",langQual="translate_3927",
idxField="gildGold_level_attr_index",coinField="gildGold_cost_coin",costItemField="gildGold_cost_item",costNumField=
"gildGold_cost_num",levelUpMethod="gildGoldLevelUp",setGiftsMethod="setGildGoldGifts",giftsField="gildGoldGifts",routeField=
"gildGoldRoute",usedField="_gildGoldGiftPointUsed",pointField="_gildGoldGiftPoint",updateMapMethod="updateGildGoldGiftMap",
rankField="gildGold_rank",isUpMethod="isUpGildGold",addGiftReader="godArmGildGoldGiftReader",checkGiftReader=
"godArmGildGoldGiftReader",langRankLimit="translate_4258",giftNote="GILD_GOLD_GIFT_CHANGE",rpcTo="forge.toGildGoldGodArm",
rpcChangeRoute="forge.changeGildGoldGodArmRoute",rpcChooseRoute="forge.chooseGildGoldGodArmRoute",rpcResetGift=
"forge.resetGildGoldGodArmGift",rpcAddGift="forge.addGildGoldGodArmGift",},}function _isCanEnterTier(a,b,c,d)local e=c[
"dbItem"][b.openField]if not e or e~=1 then if d then g.alertSuspend:showAlert(lang(b.langNotOpen))end return false end if c.
dbItem.quality<g.itemQualityConst[b.minQualEnter]then if d then g.alertSuspend:showAlert(string.format(lang(b.langQual)))end
return false end return true end function _isCanToTier(a,b,c,d)local e=c["dbItem"][b.openField]if not e or e~=1 then if d
then g.alertSuspend:showAlert(lang(b.langNotOpen))end return false end if c[b.isMax](c)then if d then g.alertSuspend:
showAlert(lang(b.langMax))end return false end if c.dbItem.quality<g.itemQualityConst[b.minQualTo]then if d then g.
alertSuspend:showAlert(string.format(lang(b.langQual)))end return false end local f=c[b.idxField]+1 local h=c.dbItem[b.
coinField]if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,h or 0,d)then return false end local i=c.dbItem
local j=i[b.costItemField][1]local k=i[b.costNumField][f]for l=1,2 do local m=j[l]if m then local n=k[l]if n>0 and n>g.
mainData.bagData:getNumByTempId(m)then if d then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=m})end
return false end end end return true end function _onToTier(a,b,c,d,e,f)if c=="ok"then g.mainData.userdata:delCopper(e[
"dbItem"][b.coinField])e[b.levelUpMethod](e)if e[b.isMax](e)then if e.formationPos then local h=g.mainData.heroFormationData:
updateArmUnionState(e.formationPos)g.tipsManager:showAttributeChangeTips({["union"]=h,["gap"]=-50})end sendNotification(g.
noteConst.ARM_TO_GOLD_OK,e)e:initSuit()e[b.setGiftsMethod](e,e[b.giftsField])end if f then f()end end end function
_changeTierRoute(a,b,c,d,e,f)local h=d.dbItem.item_transfer_cost[1]if not g.spendManager:checkIsEnoughByInfo(h[1],h[2],true)
then return false end g.network:sendMsg(b.rpcChangeRoute,function(b,g)a[c](a,b,g,d,e,f)end,{d.id,e})return true end function
_onChangeTierRoute(a,b,c,d,e,f)d[b.routeField]=e local h=d.dbItem.item_transfer_cost2[1]g.spendManager:spendByInfo(h[1],h[2])d.super.
_init(d)d:_calculateAttr()g.alertSuspend:showAlert(lang("translate_2835"))sendNotification(g.noteConst.ARM_TO_GOLD_OK,d)if f
then f()end end function _onChooseTierRoute(a,b,c,d,e,f,h)e[b.routeField]=f e.super._init(e)e:_calculateAttr(
)sendNotification(g.noteConst.ARM_TO_GOLD_OK,e)if h then h()end end function _resetTierGift(a,b,c,d,e)if not d[b.routeField]
or d[b.routeField]==0 then return end local f=g.mainData.userdata.currentConfig.colorgold_reset if not g.spendManager:
checkIsEnoughByInfo(g.priceTypeConst.GOLD,f or 0,true)then return false end g.network:sendMsg(b.rpcResetGift,function(b,f)a[c
](a,d,e)end,{d.id})end function _onResetTierGift(a,b,c,d)local e=g.mainData.userdata.currentConfig.colorgold_reset g.
spendManager:spendByInfo(g.priceTypeConst.GOLD,e)c[b.routeField]=0 c[b.giftsField]={}c[b.usedField]=0 c[b.updateMapMethod](c)
c:_calculateAttr()c:_setCalculateFlag()g.mainData.heroFormationData:calculateArmAttrGiftAddAll()sendNotification(g.noteConst[
b.giftNote])if d then d()end end function _onAddTierGift(a,b,c,d,e)local f=c[b.giftsField]f[d]=(f[d]or 0)+1 local h=g.
databaseManager[b.addGiftReader]:getRowById(d)c[b.usedField]=c[b.usedField]+h.cost[f[d]]c[b.updateMapMethod](c)c:
_calculateAttr()c:_setCalculateFlag()g.mainData.heroFormationData:calculateArmAttrGiftAddAll()sendNotification(g.noteConst[b.
giftNote])if e then e()end end function _isCanAddTierGift(a,b,c,d)local e=g.databaseManager[b.checkGiftReader]:getRowById(d)
local f=c[b.giftsField]if f[d]and f[d]>=e.level then return false,lang("translate_3140")end if c[b.rankField]<e.limit then
return false,lang(b.langRankLimit)..e.limit end local h=false for i,j in ipairs(e.gift_limit)do if f[j]and f[j]>0 then h=true
end end if not h and next(e.gift_limit)then return false,lang("translate_3142")end if c[b.usedField]<(e.gift_point_limit or 0
)then return false,lang("translate_3143")..e.gift_point_limit end for k,l in ipairs(e.limitgift)do if f[l]and f[l]>0 then
return false,lang("translate_3144")end end local m=e.cost[(f[d]or 0)+1]if m+c[b.usedField]>c[b.pointField]then return false,
lang("translate_3126")end return true end function _isTierGiftRedPoint(a,b,c,d)local e=d[b.routeField]if e==0 then return d[b
.isUpMethod](d)end for f,g in ipairs(d.dbItem.colorgift[e])do if a[c](a,d,g)then return true end end return false end
function _getFormationTierGiftNum(a,b,c)local d=0 for e,f in ipairs(g.mainData.heroFormationData:getAllGodArms())do local h=f
[b.giftsField]if h and h[c]and h[c]>0 then d=d+1 end end return d end function sendGodArmToColorGold(a,b,c)if a:
isGodArmCanToColorGold(b,true)==false then return end g.network:sendMsg(TIER_SPECS.color.rpcTo,function(d,e)a:onToColorGold(d
,e,b,c)end,{b.id})return true end function isGodArmCanToColorGold(a,b,c)return a:_isCanToTier(TIER_SPECS.color,b,c)end
function isGodArmCanEnterColorGold(a,b,c)return a:_isCanEnterTier(TIER_SPECS.color,b,c)end function onToColorGold(a,b,c,d,e)a
:_onToTier(TIER_SPECS.color,b,c,d,e)end function godArmChangeRoute(a,b,c,d)return a:_changeTierRoute(TIER_SPECS.color,
"onGodArmChangeRoute",b,c,d)end _B(_M,"onGodArmChangeRoute",3016)function godArmChooseRoute(a,b,c,d)g.network:sendMsg(
TIER_SPECS.color.rpcChooseRoute,function(e,f)a:onGodArmChooseRoute(e,f,b,c,d)end,{b.id,c})return true end function
onGodArmChooseRoute(a,b,c,d,e,f)a:_onChooseTierRoute(TIER_SPECS.color,b,c,d,e,f)end function godArmResetGift(a,b,c)return a:
_resetTierGift(TIER_SPECS.color,"onGodArmResetGift",b,c)end function onGodArmResetGift(a,b,c)a:_onResetTierGift(TIER_SPECS.
color,b,c)end function godArmAddGift(a,b,c,d)if a:isGodArmCanAddGift(b,c)==false then return end g.network:sendMsg(TIER_SPECS
.color.rpcAddGift,function(e,f)a:onGodArmAddGift(b,c,d)end,{b.id,c})end function onGodArmAddGift(a,b,c,d)a:_onAddTierGift(
TIER_SPECS.color,b,c,d)end function isGodArmCanAddGift(a,b,c,d)return a:_isCanAddTierGift(TIER_SPECS.color,b,c)end function
isGiftRedPoint(a,b)return a:_isTierGiftRedPoint(TIER_SPECS.color,"isGodArmCanAddGift",b)end function
getFormationColorGoldGiftNum(a,b)return a:_getFormationTierGiftNum(TIER_SPECS.color,b)end function sendGodArmToTrayGold(a,b,c
)if a:isGodArmCanToTrayGold(b,true)==false then return end g.network:sendMsg(TIER_SPECS.tray.rpcTo,function(d,e)a:
onToTrayGold(d,e,b,c)end,{b.id})return true end function isGodArmCanToTrayGold(a,b,c)return a:_isCanToTier(TIER_SPECS.tray,b,
c)end function isGodArmCanEnterTrayGold(a,b,c)return a:_isCanEnterTier(TIER_SPECS.tray,b,c)end function onToTrayGold(a,b,c,d,
e)a:_onToTier(TIER_SPECS.tray,b,c,d,e)end function godArmChangeTrayGoldRoute(a,b,c,d)return a:_changeTierRoute(TIER_SPECS.
tray,"onGodArmChangeTrayGoldRoute",b,c,d)end _B(_M,"onGodArmChangeTrayGoldRoute",3016)function godArmChooseTrayGoldRoute(a,b,
c,d)g.network:sendMsg(TIER_SPECS.tray.rpcChooseRoute,function(e,f)a:onGodArmChooseTrayGoldRoute(e,f,b,c,d)end,{b.id,c})return
true end function onGodArmChooseTrayGoldRoute(a,b,c,d,e,f)a:_onChooseTierRoute(TIER_SPECS.tray,b,c,d,e,f)end function
godArmResetTrayGoldGift(a,b,c)return a:_resetTierGift(TIER_SPECS.tray,"onGodArmResetTrayGoldGift",b,c)end function
onGodArmResetTrayGoldGift(a,b,c)a:_onResetTierGift(TIER_SPECS.tray,b,c)end function godArmAddTrayGoldGift(a,b,c,d)if a:
isGodArmCanAddTrayGoldGift(b,c)==false then return end g.network:sendMsg(TIER_SPECS.tray.rpcAddGift,function(e,f)a:
onGodArmAddTrayGoldGift(b,c,d)end,{b.id,c})end function onGodArmAddTrayGoldGift(a,b,c,d)a:_onAddTierGift(TIER_SPECS.tray,b,c,
d)end function isGodArmCanAddTrayGoldGift(a,b,c,d)return a:_isCanAddTierGift(TIER_SPECS.tray,b,c)end function
isTrayGoldGiftRedPoint(a,b)return a:_isTierGiftRedPoint(TIER_SPECS.tray,"isGodArmCanAddTrayGoldGift",b)end function
getFormationTrayGoldGiftNum(a,b)return a:_getFormationTierGiftNum(TIER_SPECS.tray,b)end function sendGodArmToGildGold(a,b,c)
if a:isGodArmCanToGildGold(b,true)==false then return end g.network:sendMsg(TIER_SPECS.gild.rpcTo,function(d,e)a:
onToGildGold(d,e,b,c)end,{b.id})return true end function isGodArmCanToGildGold(a,b,c)return a:_isCanToTier(TIER_SPECS.gild,b,
c)end function isGodArmCanEnterGildGold(a,b,c)return a:_isCanEnterTier(TIER_SPECS.gild,b,c)end function onToGildGold(a,b,c,d,
e)a:_onToTier(TIER_SPECS.gild,b,c,d,e)end function godArmChangeGildGoldRoute(a,b,c,d)return a:_changeTierRoute(TIER_SPECS.
gild,"onGodArmChangeGildGoldRoute",b,c,d)end _B(_M,"onGodArmChangeGildGoldRoute",3016)function godArmChooseGildGoldRoute(a,b,
c,d)g.network:sendMsg(TIER_SPECS.gild.rpcChooseRoute,function(e,f)a:onGodArmChooseGildGoldRoute(e,f,b,c,d)end,{b.id,c})return
true end function onGodArmChooseGildGoldRoute(a,b,c,d,e,f)a:_onChooseTierRoute(TIER_SPECS.gild,b,c,d,e,f)end function
godArmResetGildGoldGift(a,b,c)return a:_resetTierGift(TIER_SPECS.gild,"onGodArmResetGildGoldGift",b,c)end function
onGodArmResetGildGoldGift(a,b,c)a:_onResetTierGift(TIER_SPECS.gild,b,c)end function godArmAddGildGoldGift(a,b,c,d)if a:
isGodArmCanAddGildGoldGift(b,c)==false then return end g.network:sendMsg(TIER_SPECS.gild.rpcAddGift,function(e,f)a:
onGodArmAddGildGoldGift(b,c,d)end,{b.id,c})end function onGodArmAddGildGoldGift(a,b,c,d)a:_onAddTierGift(TIER_SPECS.gild,b,c,
d)end function isGodArmCanAddGildGoldGift(a,b,c,d)return a:_isCanAddTierGift(TIER_SPECS.gild,b,c)end function
isGildGoldGiftRedPoint(a,b)return a:_isTierGiftRedPoint(TIER_SPECS.gild,"isGodArmCanAddGildGoldGift",b)end function
getFormationGildGoldGiftNum(a,b)return a:_getFormationTierGiftNum(TIER_SPECS.gild,b)end end end,true)_R(
"game/modules/godArm/GodArmPurpleGoldPanel",function(...)module(...,_SU"tierPromotion.BasePurpleDarkGoldPanel",_PS)arm=nil
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"ArmPurpleGoldUtil=_RM
"armPurpleGold.ArmPurpleGoldUtil"HeroProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"GodArmProxy=_RM
"godArm.GodArmProxy"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"FormationTipUtil=_RM"heroFormation.FormationTipUtil"
UIEffectUtil=_RU"UIEffectUtil"HeroPurpleGoldJieItem=_RM"heroPurpleGold.HeroPurpleGoldJieItem"ArmPurpleGoldConst=_RM
"armPurpleGold.ArmPurpleGoldConst"_showPurpleGoldMorale=true is_level_up=nil select_level=nil _tierMode="purple"_proxyField=
"GodArmProxy"_utilField="ArmPurpleGoldUtil"_hasBottle=true _hasImgType=true _hasRoute=false _slotCount=3 _jieItemScale=0.8
_armBgPosY=150 _hideCopperWhenCannotUp=true _lihuiOkNoteKey="ARM_TO_GOLD_OK"_configNumKey="godarm_purpleGold_number"
_rankField="purpleGold_rank"_levelField="purpleGold_level"_isMaxMethod="isPurpleGoldMax"_getRankLevelMethod=
"getPurpleGoldRankAndLevel"_getNextRankLevelMethod="getNextPurpleGoldRankAndLevel"_maxLevelLangKey="ui_4094"_levelFmtLangKey=
"translate_2704"_upReaderKey="godArmPurpleGoldUpReader"_allAttrsField="purpleGold_all_attr"_singleAttrsField=
"purpleGold_attr"_moraleLangKey="translate_2874"_checkMoraleFlag="_showPurpleGoldMorale"_condMaxLangKey="translate_2827"
_condPrereqLangKey="translate_2928"_setCanUpMethod="setCanPurpleGoldUp"_showOkMethod="showUpPurpleGoldOkPanel"_sendUpMethod=
"sendGodArmToPurpleGold"_beforeIdField="before_purpleGold"_okPanelNameKey="armPurpleGoldOkPanel"_yulanPanelNameKey=
"armPurpleGoldNewArmPanel"_attrPanelNameKey="armPurpleGoldAttrPanel"_attrGiftMapField="giftMap_purpleGold"_attrGiftArgKey=
"purpleGold_gift"_attrUnionField="purpleGold_union1"_attrUnionArgKey="purpleGold_union"function getJsonName(a)return
"UI_godarm_purplegold_main"end function getName(a)return g.panelNameConst.godArmPurpleGoldPanel end _B(_M,
"setCanPurpleGoldUp",697,"showUpPurpleGoldOkPanel",135,"onButtonPurpleGold",131,"updateRoute",4632)function
_getAttrReaderRow(a,b)local c=a.arm.dbItem.purpleGold_attrs[b]return g.databaseManager.godArmPurpleGoldUpReader:getRowById(c)
end function _getBagNumSlot2(a,b)return#a._proxy:getNoOperationGodArm(b)end function _resolveMaterialsSpec(a,b)local c=a.arm.
dbItem return c["purpleGold_cost1_id"],c.purpleGold_cost1_num[b],c.purpleGold_cost2_id,c.purpleGold_cost2_num[b],c[
"purpleGold_cost_coin"]end end)_R("game/modules/godArm/GodArmTrayGoldGiftDetailPanel",function(...)module(...,_SU"BasePanel",
_PS)GodArmProxy=_RM"godArm.GodArmProxy"FormationTipUtil=_RM"heroFormation.FormationTipUtil"_B(_M,"dispose",224,"ctor",6039,
"initLayout",8080)function createEventTable(a)local b={}b["Button_upgrade"]=function()if a.ispreview then g.alertSuspend:
showAlert(lang("translate_3125"))return end local b,c=a.proxy:isGodArmCanAddTrayGoldGift(a.arm,a.gift)if b then a.proxy:
godArmAddTrayGoldGift(a.arm,a.gift,function()FormationTipUtil:showFcTip()a:updateUI()if a.cb then a.cb()end end)else g.
alertSuspend:showAlert(c)end end return b end _B(_M,"createTabSound",1979)function updateUI(a,b)local c=g.databaseManager.
godArmTrayGoldGiftReader:getRowById(a.gift)a.imageIcon:loadTexture(string.format("%sgodarmTrayGold/%s.png",g.resPathConst.
Icon,c.icon))local d=a.arm.trayGoldGifts[a.gift]or 0 a.labelLevel:setText(d.."/"..c.level)a.labelName:setText(c.name)local e,
f=a.proxy:isGodArmCanAddTrayGoldGift(a.arm,a.gift)a.labelTips:setText(f~=lang("translate_3126")and f or"")a.labelCost:
setText((e or f==lang("translate_3126"))and lang("translate_3127")..c.cost[d+1]or"")a:updateGift(b)a:updateLimit()end
function updateGift(a,b)local c=g.databaseManager.godArmTrayGoldGiftReader:getRowById(a.gift)local d=a.arm.trayGoldGifts[a.
gift]or 0 if not a.giftItem then a.giftItem={}for e,f in ipairs(c.giftid)do local h=g.baseJsonUI:new(
"UI_arm_colorgold_gift_skill_cell")table.insert(a.giftItem,h)a.listView:pushBackCustomItem(h)end end local i=#c.giftid for j,
k in ipairs(c.giftid)do local l=a.giftItem[j]:getUIByName("Label_des")local m=g.databaseManager.herogiftReader:getRowById(k)l
:setText(m.des..(i>1 and lang("translate_3128")..lang("number_"..j)..")"or""))if j==d then l:setColor(ccc3(0x42,0xcd,0x46))
else l:setColor(ccc3(0x64,0x3d,0x27))end end local n=0 if d==2 then n=55 elseif d>2 then n=100 end if b then g.uiEffectUtil:
delayDoCallback(a.listView,0,function()a.listView:jumpToPercentVertical(n)end)else a.listView:jumpToPercentVertical(n)end end
function updateLimit(a)local b=g.databaseManager.godArmTrayGoldGiftReader:getRowById(a.gift)local c=b.max_time if not c then
a.labelLimit:setVisible(false)a.labelLimitNum:setVisible(false)return end local d=a.proxy:getFormationTrayGoldGiftNum(a.gift)
a.labelLimitNum:setText(d.."/"..c)if d>c then a.labelLimitNum:setColor(ccc3(0xdc,0x37,0x37))else a.labelLimitNum:setColor(
ccc3(0x2f,0xf1,0x35))end end function updateLimit1(a)local b=g.databaseManager.godArmTrayGoldGiftReader:getRowById(a.gift)
local c=b.general_max_limit if not c then a.labelLimit1:setVisible(false)a.labelLimit1Num:setVisible(false)return end local d
=a.proxy:getPositionTrayGoldGiftNum(a.arm,a.gift)a.labelLimit1Num:setText(d.."/"..c)if d>c then a.labelLimit1Num:setColor(
ccc3(0xdc,0x37,0x37))else a.labelLimit1Num:setColor(ccc3(0x2f,0xf1,0x35))end end function getName(a)return g.panelNameConst.
godArmTrayGoldGiftDetailPanel end end)_R("game/modules/godArm/GodArmTrayGoldGiftPanel",function(...)module(...,_SM
"armTrayGold.ArmTrayGoldGiftPanel",_PS)GodArmProxy=_RM"godArm.GodArmProxy"function ctor(a,b,c)super.super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.arm=c[
1]a.preview=c[2]a.proxy=GodArmProxy:ins()a.indexTab=a.arm.dbItem.colorgift[a.preview or a.arm.trayGoldRoute]a:initLayout()end
function initLayout(a)a.panel=g.baseJsonUI:new("UI_godarm_trayGold_gift")a:addWidget(a.panel)a.listView=a.panel:getUIByName(
"ListView_85")a.labelPoint=a.panel:getUIByName("Label_giftpoint")a.panel:getUIByName("Panel_top"):setTouchEnabled(false)a.
panelGift=g.baseJsonUI:new("UI_godarm_trayGold_gift_cell")a.listView:pushBackCustomItem(a.panelGift)for b=1,17 do a[
"skillIcon"..b]=a.panelGift:getUIByName("Image_skill"..b.."icon")a["skillIcon"..b]:setTouchEnabled(true)a["lbSkillLv"..b]=a.
panelGift:getUIByName("Label_skill"..b)g.util.addLabelStroke(a["lbSkillLv"..b])end a.panel:addEvent(a:createEventTable1())a.
panel:addTouchBeginSoundMap(a:createTabSound1())a.panelGift:addEvent(a:createEventTable2())a.panelGift:addTouchBeginSoundMap(
a:createTabSound2())a:updateUI()end _B(_M,"createEventTable1",5653)function resetGift(a)if a.preview then return end g.
moduleManager.open(g.panelNameConst.armTrayGoldChangeRoutePanel,{a.arm,nil,function()a.proxy:godArmResetTrayGoldGift(a.arm,
function()AudioEngine.playEffectByID(428)g.alertSuspend:showAlert(lang("dota_reset_ok"))FormationTipUtil:showFcTip()a:close()
end)end})end function onIcon(a,b)g.moduleManager.open(g.panelNameConst.godArmTrayGoldGiftDetailPanel,{a.arm,a.indexTab[b],a.
preview,function()a:updateUI()end})end function updateUI(a)a.labelPoint:setText(lang("translate_3129")..(a.arm.
_trayGoldGiftPoint-a.arm._trayGoldGiftPointUsed))for b=1,17 do local c=g.databaseManager.godArmTrayGoldGiftReader:getRowById(
a.indexTab[b])a["skillIcon"..b]:loadTexture(string.format("%sgodarmTrayGold/%s.png",g.resPathConst.Icon,c.icon))local d=a.arm
.trayGoldGifts[a.indexTab[b]]or 0 a["lbSkillLv"..b]:setText(d.."/"..c.level)g.util:shader(a["skillIcon"..b],(d>0 or a.proxy:
isGodArmCanAddTrayGoldGift(a.arm,a.indexTab[b]))and 0 or 1,true)end end function getName(a)return g.panelNameConst.
godArmTrayGoldGiftPanel end end)_R("game/modules/godArm/GodArmTrayGoldPanel",function(...)module(...,_SU
"tierPromotion.BasePurpleDarkGoldPanel",_PS)arm=nil ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"BaseItemBigIcon=_RS
"itemIcon.BaseItemBigIcon"ArmTrayGoldUtil=_RM"armTrayGold.ArmTrayGoldUtil"HeroProgressItemSlot=_RM
"heroFormation.component.HeroProgressItemSlot"GodArmProxy=_RM"godArm.GodArmProxy"ArmSucessEffectUtil=_RM
"arm.ArmSucessEffectUtil"FormationTipUtil=_RM"heroFormation.FormationTipUtil"UIEffectUtil=_RU"UIEffectUtil"is_level_up=nil
select_level=nil _tierMode="ctg"_proxyField="GodArmProxy"_utilField="ArmTrayGoldUtil"_resList={"common/anjinTX_dianliang2",
"common/anjinTX_dianliang1","common/hero_traygold_effect"}_giftChangeNoteKey="COLOR_GOLD_GIFT_CHANGE"_closeFormationNoteKey=
"HERO_ARM_PANEL_CLOSE"_lihuiOkNoteKey="ARM_TO_GOLD_OK"_typeBtnName="Button_yulan"_bottleWidgetName="Button_level"
_strokeAttrLabels=false _floatPanelThree=true _rankEffectName="hero_traygold_effect"_rankEffectPos=ccp(70,62)_rankEffectScale
=1.0 _playRankEffectOnUp=true _slotCount=2 _armBgPosY=-150 _cost1BaseColor=ccc3(0xff,0xff,0xff)_cost2BaseColor=ccc3(0xff,0xff
,0xff)_configNumKey="godarm_trayGold_number"_rankField="trayGold_rank"_levelField="trayGold_level"_isMaxMethod=
"isTrayGoldMax"_getRankLevelMethod="getTrayGoldRankAndLevel"_getNextRankLevelMethod="getNextTrayGoldRankAndLevel"
_maxLevelLangKey="ui_5779"_levelFmtLangKey="translate_3734"_upReaderKey="godArmTrayGoldUpReader"_giftPointField=
"trayGold_gift_point"_giftPointOptional=true _allAttrsField="trayGold_all_atts"_specialAttrLangKey="translate_3735"
_condMaxLangKey="translate_3736"_condPrereqLangKey="translate_3933"_giftRedPointMethod="isTrayGoldGiftRedPoint"
_setCanUpMethod="setCanTrayGoldUp"_showOkMethod="showUpTrayGoldOkPanel"_onButtonUpMethod="onButtonTrayGold"_sendUpMethod=
"sendGodArmToTrayGold"_beforeIdField="before_trayGold"_okPanelNameKey="armTrayGoldOkPanel"_yulanPanelNameKey=
"armTrayGoldNewArmPanel"_attrPanelNameKey="armTrayGoldAttrPanel"_attrUnionField="trayGold_union1"_attrUnionArgKey=
"trayGold_union"_routeValField="trayGoldRoute"_routePanelNameKey="godArmTrayGoldRoutePanel"_giftPanelNameKey=
"godArmTrayGoldGiftPanel"function getJsonName(a)return"UI_godarm_trayGold_main"end function getName(a)return g.panelNameConst
.godArmTrayGoldPanel end _B(_M,"setCanTrayGoldUp",697,"showUpTrayGoldOkPanel",135,"onButtonTrayGold",131,"initJieItem",6640)
function _resolveMaterialsSpec(a,b)local c=a.arm.dbItem local d=c["trayGold_cost_item"]local e=c.trayGold_cost_num[b]return d
[1][1],e[1],d[1][2],e[2],c["trayGold_cost_coin"]end end)_R("game/modules/godArm/GodArmTrayGoldRoutePanel",function(...
)module(...,_SU"BasePanel",_PS)GodArmProxy=_RM"godArm.GodArmProxy"_B(_M,"dispose",224,"ctor",4577)function initLayout(a)a.
panel=g.baseJsonUI:new("UI_godarm_trayGold_giftintro")a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.panel:
addTouchBeginSoundMap(a:createTabSound())a:updateUI()end function createEventTable(a)local b={}b["Button_atk"]=function()if a
.arm.trayGoldRoute==0 then g.moduleManager.open(g.panelNameConst.armTrayGoldChangeRoutePanel,{a.arm,1,function()a.proxy:
godArmChooseTrayGoldRoute(a.arm,1,function()g.moduleManager.open(g.panelNameConst.godArmTrayGoldGiftPanel,{a.arm})a:close()
end)end})end end b["Button_def"]=function()if a.arm.trayGoldRoute==0 then g.moduleManager.open(g.panelNameConst.
armTrayGoldChangeRoutePanel,{a.arm,2,function()a.proxy:godArmChooseTrayGoldRoute(a.arm,2,function()g.moduleManager.open(g.
panelNameConst.godArmTrayGoldGiftPanel,{a.arm})a:close()end)end})end end b["Button_nor"]=function()if a.arm.trayGoldRoute==0
then g.moduleManager.open(g.panelNameConst.armTrayGoldChangeRoutePanel,{a.arm,3,function()a.proxy:godArmChooseTrayGoldRoute(a
.arm,3,function()g.moduleManager.open(g.panelNameConst.godArmTrayGoldGiftPanel,{a.arm})a:close()end)end})end end b[
"Button_atkview"]=function()if a.arm.trayGoldRoute==0 then g.moduleManager.open(g.panelNameConst.godArmTrayGoldGiftPanel,{a.
arm,1})end end b["Button_defview"]=function()if a.arm.trayGoldRoute==0 then g.moduleManager.open(g.panelNameConst.
godArmTrayGoldGiftPanel,{a.arm,2})end end b["Button_norview"]=function()if a.arm.trayGoldRoute==0 then g.moduleManager.open(g
.panelNameConst.godArmTrayGoldGiftPanel,{a.arm,3})end end return b end _B(_M,"createTabSound",6062,"updateUI",2)function
getName(a)return g.panelNameConst.godArmTrayGoldRoutePanel end end)_R("game/modules/godArm/GodArmWashAttrResultPanel",
function(...)module(...,_SU"BasePanel",_PS)GodArmProxy=_RM"godArm.GodArmProxy"FormationTipUtil=_RM
"heroFormation.FormationTipUtil"_B(_M,"ctor",5246,"dataReady",152,"initLayout",8261,"getName",413,"closeHandler",811,
"dispose",1023)end)_R("game/modules/godArm/component/GodArmBookEmptyItem",function(...)module(...,_SU"BaseListViewCell",_PS
)_B(_M,"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new("UI_godarm_handbook_empty")a:addChild(a.panel)a:setSize(
CCSize(444,470))a.panel:getUIByName("Image_icon1"):loadTexture("gameImage/icon/fashion/fashion_book_0.png")a.panel:
getUIByName("Image_icon2"):loadTexture("gameImage/icon/fashion/fashion_book_0.png")end _B(_M,"refreshStarRedP",2)end)_R(
"game/modules/godArm/component/GodArmBookItem",function(...)module(...,_SU"BaseListViewCell",_PS)GodArmBookData=g.mainData.
godArmBookData PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"_B(_M,"ctor",152)function initLayout(a)a.panel=g.
baseJsonUI:new("UI_godarm_handbook_item")a:addChild(a.panel)a.titleLab=a.panel:getUIByName("Label_title")a.imagePnl=a.panel:
getUIByName("Panel_image")a.detailBtn=a.panel:getUIByName("Button_details")a.bgImg=a.panel:getUIByName("Image_bg")a.frameImg=
a.panel:getUIByName("Image_bg2")a.midPnl=a.panel:getUIByName("Panel_mid")a.starPnl=a.panel:getUIByName("Panel_stars")a.
starBtn=a.panel:getUIByName("Button_star")a.starRed=a.panel:getUIByName("Image_starRed")a.resetBtn=a.panel:getUIByName(
"Button_reset")a.starBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a.resetBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,
true)a.star=PetAdvanceStarView:new()a.star:regUI(a.starPnl,-15,nil,-12,-15,30,30)for b=1,4 do a["label_attr"..b]=a.panel:
getUIByName("Label_attr"..b)end a.bookCells={}a.effectSprites={}a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())end function setData(a,b,c)super.setData(a,b,c)local d=b._data a.logicData=d local e
=g.databaseManager.godArmBookReader local f=e:getRowById(d.id)a.titleLab:setText(f["name"])local h if not d.isAct then h=f[
"suit_attr"]else h=GodArmBookData:createShowTable(d.attrMap)end local i=e:getOutputData(d.id)local j=0 for k=1,4 do local l=a
["label_attr"..k]local m=h[k]if(m)then local n=string.format("%s+%s",g.databaseManager.affixReader:getAffixNameById(m[1]),g.
databaseManager.affixReader:getShowValue(m[1],m[2]))l:setText(n)j=k else break end end local o=j for p=1,4-o do local q=a[
"label_attr"..(p+o)]local r=i[p]if(r)then local s=string.format("%s+%d%%",g.bookBonusConst.OUTPUT_NAME[r[1]],r[2]/100)q:
setText(s)j=p else q:setText("")end end a:addCell()a.star:setStarNum(d.star)a:refreshStarRedP()end function refreshStarRedP(a
)a.starRed:setVisible(GodArmBookData._redPoint[a.data._data.id]:getState())end function createTabEvent(a)local b={}b[
"Button_star"]=function()local b=g.databaseManager.godArmBookReader:getRowById(a.logicData.id)if not a.logicData.isAct then g
.alertSuspend:showAlert(lang("translate_1116"))elseif a.logicData.star>=#(b.godArm_star_consume)then g.alertSuspend:
showAlert(lang("translate_1117"))else g.moduleManager.open(g.panelNameConst.godArmBookStarUpPanel,a.logicData)end end b[
"Button_details"]=function()g.moduleManager.open(g.panelNameConst.godArmBookStarPreviewPanel,a.logicData.id)end b[
"Button_reset"]=function()local b=g.mainData.userdata.currentConfig["godArm_book_reset_times"]if b-GodArmBookData._resetCount
<=0 then g.alertSuspend:showAlert(lang("translate_1587"))elseif a.logicData.star==0 then g.alertSuspend:showAlert(lang(
"translate_1588"))else g.moduleManager.open(g.panelNameConst.godArmBookResetPanel,a.logicData)end end return b end _B(_M,
"createTabSound",4389)function addCell(a)local b=30 local c=50 local d=c local e=150 local f=500 for h,i in ipairs(a.
logicData["godArm_tid"])do local j=g.itemFactory:getRecord(i)local k=a:createCell(h,j)table.insert(a.bookCells,k)k:
setPositionX(d)a.imagePnl:addChild(k)d=d+e+b local l=GodArmBookData._godArmData[i].isHave if(l)then k:setOpacity(255)k:
getUIByName("Image_jihuo"):setVisible(true)else k:setOpacity(150)k:getUIByName("Image_jihuo"):setVisible(false)end end local
m=#a.logicData["godArm_tid"]local n=(m-1)*b+e*m+c*2 a:setSize(CCSize(n,f))a.bgImg:setSize(CCSize(n-20,f-30))a.frameImg:
setSize(CCSize(n-40,322))a.midPnl:setPositionX(n/2)a.detailBtn:setPositionX(n-50)a.label_attr1:setPositionX(n/2-100)a.
label_attr2:setPositionX(n/2+100)a.label_attr3:setPositionX(n/2-100)a.label_attr4:setPositionX(n/2+100)end _B(_M,"createCell"
,4964,"addEffect",6813)function clearData(a)for b,c in ipairs(a.effectSprites)do c:dispose()c:removeFromParentAndCleanup(true
)end a.effectSprites={}for d,e in ipairs(a.bookCells)do e:removeFromParentAndCleanup(true)end a.bookCells={}super.clearData(a
)end _B(_M,"dispose",224)end)_R("game/modules/godArm/component/GodArmBookStarPreviewItem",function(...)module(...,_SU
"BaseListViewCell",_PS)_B(_M,"ctor",6972)function setData(a,b,c)super.setData(a,b,c)local d=g.databaseManager.affixReader
local e=g.databaseManager.godArmBookStarReader:getRowById(b)for f=1,4 do local h=e.star_suit_attr[f]if h then a.attrLab[f].
attrName:setVisible(true)a.starNumLab:setText("X"..c)a.attrLab[f].attrName:setText(d:getAffixNameById(h[1]))a.attrLab[f].attr
:setText(d:getShowValue(h[1],h[2]))else a.attrLab[f].attrName:setVisible(false)end end end end)_R(
"game/modules/godArm/component/GodArmGoldJieItem",function(...)module(...,_SU"BaseUI",_PS)UIEffectUtil=_RU"UIEffectUtil"_B(_M
,"dispose",224,"ctor",2323)function initLayout(a)a._panel=g.baseJsonUI:new("UI_godarm_gold_cell")a:setSize(a._panel:getSize()
)a:addChild(a._panel)a._img_ball=a._panel:getUIByName("Image_one")a._img_line=a._panel:getUIByName("Image_11")a._lb_att2=a.
_panel:getUIByName("Label_attr2")g.util.addLabelStroke(a._lb_att2,ccc3(0,0,0))end function setData(a,b,c)a._data=b a.index=c
a:updateLayout()end function updateLayout(a)if a._icon_armature then a._icon_armature:removeFromParentAndCleanup(true)end a.
_icon_armature=nil if not a._data then a._img_line:setVisible(false)return end local b=false local c=false if a._data and a.
_data~=""then c=true end a._lb_att2:setText(a._data)b=c if a.index==8 then a._img_ball:setVisible(false)b=nil else a.
_img_ball:setVisible(true)end a._img_line:setVisible(c)if b then local d=ccp(a._img_ball:getPosition())a._icon_armature=
CCArmature:create("tishidianliang")a._icon_armature:setPosition(d)a._panel:addNode(a._icon_armature)local e=a._icon_armature:
getAnimation()e:setSpeedScale(0.5)e:playWithIndex(0,-1,-1,1)end end _B(_M,"setImageBallGray",4218,"createInstance",239)end
)_R("game/modules/godArm/component/GodArmGoldOkPanel",function(...)module(...,_SU"tierPromotion.BaseUpgradeOkPanel",_PS)
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"AttrConst=_RC"AttrConst"_uiJson="UI_godarm_upgrade_sucess"_attrCount=5
_rollCount=4 _heroPosY=305 _titleWord="public_word_jinjiesuccess"_bigIconField="godArm"_closeCallbackField="callback"function
parseArgs(a,b)a.godArm=b["godArm"]a.callback=b["callback"]end function _afterInitLayout(a)a.panel:getUIByName("Label_xingji")
:setVisible(false)a.panel:getUIByName("Panel_gift"):setVisible(true)a.panel:getUIByName("Panel_stargift"):setVisible(false)a.
panel:getUIByName("Panel_red_gold_effect")local b=a.UIEffectUtil or UIEffectUtil a.effect_bg=b:playArmature(a.godArm["dbItem"
]["red_gold_effect"],nil,ccp(0,0),0,a.panel_red_gold_effect)end function updateValue(a)local b=a.godArm["dbItem"]["quality"]a
:_applyNameColors(b-1,b)local c,d,e,f=a:getShowInfo()a.labelName1:setText(c)a.labelName2:setText(d)a:_applyHeroGift(e,nil,
true)a.attr_add={}local h=g.databaseManager.affixReader for i=1,5 do local j=f[i]if j then local k=h:getShowValue(j[
"attr_type"],j["attr_before"])local l=h:getShowValue(j["attr_type"],j["attr_after"])a:_setAttrRow(i,h:getName(j["attr_type"])
,k,l)else a:_setAttrRow(i,nil)end end end function getShowInfo(a)local b=a.godArm["dbItem"]local c=g.mainData.userdata.
currentConfig["godarm_gold_number"]local d=(b["quality"]==6)local e=d and 1 or 2 local f=d and"before_red"or"before_gold"
local h=d and"translate_1911"or"translate_1908"local i=d and"translate_1910"or"translate_1912"local j=d and"gem_cost_red"or
"gem_cost_gold"local k=d and"red_gift"or"gold_gift"local l,m,n,o,p,q=nil,"","",{},{},{}if b["quality"]==6 or b["quality"]==7
then local r=g.itemFactory:getRecord(b[f])n=lang(h)o=r["base_ids"]p=b["base_ids"]q=b[j]m=string.format(lang(i),c[e]-1)l=b[k][
c[e]][2]end local s,t={},{}for u,v in ipairs(q)do for w,x in ipairs(v)do local y=g.databaseManager.itemGodarmGemReader:
getRowById(x)for z,A in ipairs(y["attr"])do t[A[1]]=A[2]+(t[A[1]]or 0)if u<#q then s[A[1]]=A[2]+(s[A[1]]or 0)end end end end
local B=a.AttrConst.per_final_map local C={}for D=1,4 do local E=o[D+1]local F=p[D+1]local G=s[F[1]]or s[B[F[1]]]or 0 local H
=t[F[1]]or t[B[F[1]]]or 0 C[D]={attr_type=E[1],attr_before=E[2]+G,attr_after=F[2]+H,}end return m,n,l,C end function getName(
a)return g.panelNameConst.godArmGoldOkPanel end end)_R("game/modules/godArm/component/GodArmGoldPreviewPanel",function(...
)module(...,_SU"BasePanel",_PS)BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"GodArmInfoItemAttr=_RM
"godArm.component.attr.GodArmInfoItemAttr"GodArmInfoItemWash=_RM"godArm.component.attr.GodArmInfoItemWash"
GodArmInfoItemUpgrade=_RM"godArm.component.attr.GodArmInfoItemUpgrade"GodArmInfoItemGift=_RM
"godArm.component.attr.GodArmInfoItemGift"GodArmInfoItemUnion=_RM"godArm.component.attr.GodArmInfoItemUnion"
GodArmInfoItemToRedGoldGift=_RM"godArm.component.attr.GodArmInfoItemToRedGoldGift"UIEffectUtil=_RU"UIEffectUtil"function
dispose(a)if a.red_gold_effect_bg then a.red_gold_effect_bg:removeFromParentAndCleanup(true)a.red_gold_effect_bg=nil end if a
.godArmBg then a.godArmBg:dispose()a.godArmBg:removeFromParentAndCleanup(true)end a.godArmBg=nil super.dispose(a)end function
ctor(a,b,c)super.ctor(a,b,c) if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.item=c a:initLayout()a:setOutSideClose(true)end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_godarm_gold_preview")a.panel:getUIByName("Panel_2"):setTouchEnabled(false)a.panel:getUIByName("Image_bg2"):
setTouchEnabled(true)a:addWidget(a.panel)a.panel_jewel=a.panel:getUIByName("Panel_jewel")a.lb_name=a.panel:getUIByName(
"Label_jewelname")a.listView=a.panel:getUIByName("ListView_newjewel_des")a.panel_red_gold_effect=a.panel:getUIByName(
"Panel_red_gold_effect")local b=lang("translate_1901")local c=a.panel:getUIByName("Label_title")c:setText(b)local d=""local e
=nil if a.item:isGoldMax()then d=a.item["dbItem"]["name"]e=a.item["dbItem"]["id"]a.new_recod=a.item["dbItem"]else local f=a.
item:getRedId()if f then local h=g.itemFactory:getRecord(f)f=h["gold_id"]else f=a.item["dbItem"]["gold_id"]end local i=g.
itemFactory:getRecord(f)d=i["name"]e=i["id"]a.new_recod=i end a.lb_name:setText(d)local j=ccc3(g.qualityColourConst.
getColourByQualityId(7))a.lb_name:setColor(j)a:addGodArmIcon(e)a:initArmAttr(e)end function addGodArmIcon(a,b)a.godArmBg=
BaseItemBigIcon:new()a.godArmBg:setTemplateId(b)a.panel_jewel:addChild(a.godArmBg,1)a.godArmBg:playFloat()if a.
red_gold_effect_bg then a.red_gold_effect_bg:removeFromParentAndCleanup(true)a.red_gold_effect_bg=nil end local c=a.new_recod
["red_gold_effect"]if c then a.red_gold_effect_bg=UIEffectUtil:playArmature(c,nil,ccp(0,0),0,a.panel_red_gold_effect)end end
_B(_M,"removeItem",1305)function initArmAttr(a,b)a:removeItem()local c=g.itemFactory:getRecord(b)a.godArmInfoItemAttr=
GodArmInfoItemAttr:new()a.godArmInfoItemAttr:setDbItem(c)a.listView:pushBackCustomItem(a.godArmInfoItemAttr)a.
godArmInfoItemUpgrade=GodArmInfoItemUpgrade:new()a.godArmInfoItemUpgrade:setDbItem(c)a.listView:pushBackCustomItem(a.
godArmInfoItemUpgrade)a.godArmInfoItemToRedGoldGift=GodArmInfoItemToRedGoldGift:new()a.godArmInfoItemToRedGoldGift:setDbItem(
c)a.listView:pushBackCustomItem(a.godArmInfoItemToRedGoldGift)end function getName(a)return g.panelNameConst.
godArmGoldPreviewPanel end end)_R("game/modules/godArm/component/GodArmGoldStoneComposeCell",function(...)module(...,_SU
"BaseListViewCell",_PS)GodArmGoldStoneComposeProxy=_RM"godArm.component.GodArmGoldStoneComposeProxy"BaseItemIcon=_RS
"itemIcon.BaseItemIcon"_B(_M,"createInstance",239)function ctor(a)super.ctor(a)regNotification(g.noteConst.
GODARM_TOGOLD_GEMSELECT,a.onGemSelected,a)a.proxy=GodArmGoldStoneComposeProxy:ins()a:setSize(CCSize(100,100))if a.
effectSprite==nil then a.effectSprite=a:createEffect("zhuangbeiTX_cheng_taozhuang","formation/")a.effectSprite:play()end a.
effectSprite:setPosition(ccp(50,50))a:addNode(a.effectSprite,2)a.effectSprite:setVisible(false)end _B(_M,"createEffect",4733,
"setData",4410)function addItemIcon(a,b)if a.itemIcon then a.itemIcon:removeFromParentAndCleanup(true)a.itemIcon=nil end a.
itemIcon=BaseItemIcon:new()a.itemIcon:setTemplateId(b.dbItem.id,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100,b.num)a:addChild(a
.itemIcon,1)a.itemIcon:setTouchEnabled(true)a.itemIcon:addTouchEventListener(function(b,c)a:iconSelected(b,c)end)end function
iconSelected(a,b,c)if c==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(58)if a.proxy.currentSelectItemTid==a._data.dbItem
.id then return end a.proxy.currentSelectItemTid=a._data.dbItem.id sendNotification(g.noteConst.GODARM_TOGOLD_GEMSELECT,{tid=
a._data.dbItem.id,num=a._data.num})a:checkSelected()end end _B(_M,"checkSelected",3988,"onGemSelected",139)function dispose(a
)if a.effectSprite then a.effectSprite:dispose()a.effectSprite=nil end if hasNotification(g.noteConst.GODARM_TOGOLD_GEMSELECT
,a)then removeNotification(g.noteConst.GODARM_TOGOLD_GEMSELECT,a)end super.dispose(a)end end)_R(
"game/modules/godArm/component/GodArmGoldStoneComposePanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"GodArmGoldStoneComposeProxy=_RM
"godArm.component.GodArmGoldStoneComposeProxy"TabButtonList=require"ui.TabButtonList"GodArmGoldStoneComposeCell=_RM
"godArm.component.GodArmGoldStoneComposeCell"BaseItemWithNameIcon=_RS"itemIcon.BaseItemWithNameIcon"ROW_HAS_NUM=4
COMPOSE_NEED_NUM=2 function ctor(a,b,c)super.ctor(a,b,c)g.assetManager:loadRes"formation/zhuangbeiTX_cheng_taozhuang"g.
assetManager:loadRes"common/baoshihechengTX_hebing2"a.proxy=GodArmGoldStoneComposeProxy:ins()if c then a.proxy.
currentSelectItemTid=c[1]end a._isOk=true a.proxy:checkDataAvialable(function(...)a:dataReady()end)end function dispose(a)a.
_isOk=nil a:removeNote()g.assetManager:removeRes"formation/zhuangbeiTX_cheng_taozhuang"g.assetManager:removeRes
"common/baoshihechengTX_hebing2"a.proxy.currentSelectItemTid=nil if a._listViewAdapter then a._listViewAdapter:dispose()a.
_listViewAdapter=nil end super.dispose(a)end function dataReady(a)a:regNote()a:initLayout()a:initListView()a:initBtnInfo()a:
initComposeIcons()a:onBtnCallback()a:updateComposeIcons()a:panelReady()end function regNote(a)regNotification(g.noteConst.
GODARM_TOGOLD_GEMSELECT,a.onSelected,a)end function removeNote(a)if hasNotification(g.noteConst.GODARM_TOGOLD_GEMSELECT,a)
then removeNotification(g.noteConst.GODARM_TOGOLD_GEMSELECT,a)end end function initLayout(a)a.panel=g.baseJsonUI:new
"UI_godarm_gold_composite"a.listview=a.panel:getUIByName"ListView_show"a.btnGemCompose=a.panel:getUIByName
"Button_gem_composite"a.panel_befor1=a.panel:getUIByName"Panel_befor1"a.panel_befor2=a.panel:getUIByName"Panel_befor2"a.
panel_after=a.panel:getUIByName"Panel_after"a.img_effect=a.panel:getUIByName"Image_34"a.bt_add=a.panel:getUIByName
"Button_add"a:addWidget(a.panel)a:setBlackBg()a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())a:initMultiComposeBtns()end function initMultiComposeBtns(a)if not a.bt_add then return end local p=a.bt_add:getParent()if not p then return end local bx,by=a.bt_add:getPosition()a.bt_add:setScale(0.82)a.bt_add:setPosition(ccp(bx-142,by))local function mk(nm,lbl,ox,times)local b=Button:create()b:loadTextures("jsonUI/publicSource/button/public_button_anniu5.png","jsonUI/publicSource/button/public_button_anniu5.png","jsonUI/publicSource/button/public_button_anniu5.png")b:setName(nm)b:setScale(0.82)b:setPosition(ccp(bx+ox,by))b:setTitleText(lbl)b:setTitleFontSize(22)b:setTitleColor(ccc3(255,255,255))if b.enableTitleStroke then b:enableTitleStroke(ccc3(0x5c,0x26,0x0a),2,true)end b:addTouchEventListener(function(_,ev)if ev==TOUCH_EVENT_ENDED then if AudioEngine and g.soundConst and g.soundConst.SOUND_UI_NORMAL_CLICK then pcall(AudioEngine.playEffectByID,g.soundConst.SOUND_UI_NORMAL_CLICK)end a:addMulti(times)end end)p:addChild(b,10)return b end a.bt_add10=mk("Button_add_10","Ghép 10 lần",0,10)a.bt_add100=mk("Button_add_100","Ghép 100 lần",142,100)end function addMulti(a,times)a._isOk=true local b=a.proxy.currentSelectItemTid local c=g.mainData.bagData:getNumByTempId(b)local rec=b and g.itemFactory:getRecord(b)local d=rec and rec.after local maxCnt=math.floor((c or 0)/COMPOSE_NEED_NUM)if maxCnt<1 or(not d)then a.proxy:select(function()a:_update()end)else local cnt=math.min(times or 1,maxCnt)local e=function()a:_update()a._isOk=true end a.proxy:composeGem(b,e,cnt)end end function initComposeIcons(a)a.icon_before1=BaseItemWithNameIcon:new()a.icon_before2=BaseItemWithNameIcon
:new()a.icon_after=BaseItemWithNameIcon:new()a.icon_before1:setPositionY(-20)a.icon_before2:setPositionY(-20)a.icon_after:
setPositionY(-20)a.panel_befor1:addChild(a.icon_before1)a.panel_befor2:addChild(a.icon_before2)a.panel_after:addChild(a.
icon_after)end _B(_M,"createTabEvent",4000,"createTabSound",3090,"initBtnInfo",6906)function initListView(a)a.
_listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listview,GodArmGoldStoneComposeCell,100,10,
ROW_HAS_NUM,100,10)end _B(_M,"onBtnCallback",1387)function hideIcons(a)a.icon_before1:setVisible(false)a.icon_before2:
setVisible(false)a.icon_after:setVisible(false)end function updateComposeIcons(a)if a.proxy.currentSelectItemTid then a:
onSelected()end end _B(_M,"onSelected",8083)function add(a)a._isOk=true local b=a.proxy.currentSelectItemTid local c=g.
mainData.bagData:getNumByTempId(b)local d=(b and g.itemFactory:getRecord(b).after)if c<COMPOSE_NEED_NUM or(not d)then a.proxy
:select(function()a:_update()end)else local e=function()a:_update()a._isOk=true end a.proxy:composeGem(a.proxy.
currentSelectItemTid,e)end end function _update(a)a._listViewAdapter:resetData(a.proxy:getGemData())a:onSelected()end
function getName(a)return g.panelNameConst.godArmGoldStoneComposePanel end end)_R(
"game/modules/godArm/component/GodArmGoldStoneComposeProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951,"ctor"
,1009,"essentialData",1494,"getGemData",5808,"sortGemData",6645,"select",6074,"composeGem",4313,"onComposeGem",3423)function composeGem(a,b,c,cnt)g.network:sendMsg("exchange.composeGem",function(r,d)a:onComposeGem(r,d,c)end,{b,cnt or 1})end end)_R(
"game/modules/godArm/component/GodArmGoldStonePanel",function(...)module(...,_SU"BasePanel",_PS)GodArmProxy=_RM
"godArm.GodArmProxy"function ctor(a,b,c)super.ctor(a,b) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.proxy=GodArmProxy:ins()a:initLayout()a:setStoneInfo(c.godarm,c.data,
c.pos)a:setOutSideClose(true)end function initLayout(a)a.panel=g.baseJsonUI:new("UI_godarm_gold_item")a.panel:addEvent(a:
createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.panel:getUIByName("Panel_2"):setTouchEnabled(false)a.
panel:getUIByName("Image_bg2"):setTouchEnabled(true)a:addWidget(a.panel)a.image_icon=a.panel:getUIByName("Image_icon")a.
image_icon_bg=a.panel:getUIByName("Image_icon_bg")a.label_title=a.panel:getUIByName("Label_title")a.label_name=a.panel:
getUIByName("Label_name")a.label_ownNum=a.panel:getUIByName("Label_ownNum")a.label_describe=a.panel:getUIByName(
"Label_describe")a.button_equip=a.panel:getUIByName("Button_equip")end function createEventTable(a)local b={}b["Button_equip"
]=function()a:onButtonequip()end return b end function createTabSound(a)local b={}b["Button_equip"]=g.soundConst.
SOUND_UI_NORMAL_CLICK return b end function onButtonequip(a)if a.data.num==0 then if a.proxy:getCanComposeGem(a.data["db_id"]
)then g.moduleManager.open(g.panelNameConst.godArmGoldStoneComposePanel,{a.data["before_id"]})a:close()else g.moduleManager.
open(g.panelNameConst.bagGuidePanel,{type="item",data=a.data["db_id"]})end else local b=function()a:close()end a.proxy:
addGem(a.godarm,a.data["gem_id"],a.pos,b)end end function setStoneInfo(a,b,c,d)a.data=c a.pos=d a.godarm=b a.image_icon:
loadTexture(g.resPathConst.Icon..c.icon..".png")a.image_icon:setScale(80/120)a.label_title:setText(lang("translate_1909"))a.
label_name:setText(c.name)a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(c.quality)))local e=g.
resPathConst.Frame..string.format("frame_%s.png",c.quality)a.image_icon_bg:loadTexture(e)a.label_ownNum:setText(c.num)a.
label_describe:setText(c.des)a.button_equip:setVisible(c.id==0)if c.num==0 then if a.proxy:getCanComposeGem(a.data["db_id"])
then a.button_equip:setTitleText(lang("ui_2597"))else a.button_equip:setTitleText(lang("ui_203"))end else a.button_equip:
setTitleText(lang("ui_2613"))end end function getName(a)return g.panelNameConst.godArmGoldStonePanel end end)_R(
"game/modules/godArm/component/GodArmGoldUIAdapter",function(...)module(...,seeall("lib.Class"),_PS)GodArmProxy=_RM
"godArm.GodArmProxy"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
GodArmGoldJieItem=_RM"godArm.component.GodArmGoldJieItem"UIEffectUtil=_RU"UIEffectUtil"function dispose(a)if a._effect_util
then a._effect_util:dispose()end if a.red_gold_effect_bg then a.red_gold_effect_bg:removeFromParentAndCleanup(true)end a:
removeNote()a:removeRes()a.panel:removeFromParentAndCleanup(true)a.proxy=nil super.dispose(a)end function ctor(a)a.proxy=
GodArmProxy:ins()a:initLayout()a:regNote()a:loadRes()end function regNote(a)regNotification(g.noteConst.GODARM_TOGOLD_ADDGEM,
a.onGemChange,a)regNotification(g.noteConst.GODARM_TO_RED,a.onShowToRedEffect,a)regNotification(g.noteConst.GODARM_TO_GOLD,a.
onShowToGoldEffect,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)end function removeNote(a
)removeNotification(g.noteConst.GODARM_TOGOLD_ADDGEM,a)removeNotification(g.noteConst.GODARM_TO_RED,a)removeNotification(g.
noteConst.GODARM_TO_GOLD,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end function loadRes(a)g.assetManager:loadRes(
"heroStar/tishidianliang")g.assetManager:loadRes("common/shenbingshengjinTX_da")g.assetManager:loadRes(
"common/UI_renwushengjinTX_xingxing")end function removeRes(a)g.assetManager:removeRes("heroStar/tishidianliang")g.
assetManager:removeRes("common/shenbingshengjinTX_da")g.assetManager:removeRes("common/UI_renwushengjinTX_xingxing")end
function initLayout(a)a.panel=g.baseJsonUI:new("UI_godarm_gold_main")a.panel:addEvent(a:createEventTable())a.panel:
addTouchBeginSoundMap(a:createTabSound())a.panel:getUIByName("Panel_1"):setTouchEnabled(false)a.panel:getUIByName(
"Image_bg_zuo"):setVisible(false)a.panel_bigIcon=a.panel:getUIByName("Panel_spine")a.panel_bigIcon:setZOrder(5)a._effect_util
=ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel_bigIcon)a.panel_jewel=a.panel:getUIByName("Panel_jewel")a.
panel_effect_bg=a.panel:getUIByName("Panel_efect_bg")a.lb_armtype=a.panel:getUIByName("Label_rank")a.panel_red_gold_effect=a.
panel:getUIByName("Panel_red_gold_effect")a.panel_cost_item1=a.panel:getUIByName("Panel_item1")a.lb_cost_item1=a.panel:
getUIByName("Label_num1")a.panel_cost_item2=a.panel:getUIByName("Panel_item2")a.panel_cost_item2:setVisible(false)a.
lb_cost_item2=a.panel:getUIByName("Label_num2")a.button_achievement=a.panel:getUIByName("Button_achievement_finish")if a.button_achievement and a.button_achievement.clone then local qb=a.button_achievement:clone()local px,py=a.button_achievement:getPosition()a.button_achievement:setPosition(ccp(px-95,py))qb:setName("Button_quickGold")qb:setPosition(ccp(px+95,py))qb:setTitleText("Tăng nhanh")qb:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)qb:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED then a:onQuickGold()end end)a.button_achievement:getParent():addChild(qb,10)a.btn_quickGold=qb local ab=a.button_achievement:clone()ab:setName("Button_autoInlayGem")ab:setPosition(ccp(px+95,py+62))ab:setTitleText("Tự ghép & khảm")ab:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)ab:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED then a:onAutoInlayGems()end end)a.button_achievement:getParent():addChild(ab,10)a.btn_autoInlayGem=ab end a.
image_achievement_finish_red=a.panel:getUIByName("Image_achievement_finish_red")a.button_yulan=a.panel:getUIByName(
"Button_yulan")a.panel_talent=a.panel:getUIByName("Panel_awake_gift")a.lb_talent_name=a.panel:getUIByName("Label_gift_name")a
.lb_talent_des=a.panel:getUIByName("Label_gift_des")a.label_level_before=a.panel:getUIByName("Label_level_before")a.
panel_stone=a.panel:getUIByName("Panel_stone")a.stone_list={}for b=1,4 do a.stone_list[b]={stone=a.panel:getUIByName(
"Button_stone"..b),red=a.panel:getUIByName("Image_stone"..b.."_red"),right_stone=a.panel:getUIByName("Image_show"..b),
right_attr=a.panel:getUIByName("Label_show"..b),}end a.lb_tips_gold=a.panel:getUIByName("Label_tipe")a.lb_name=a.panel:
getUIByName("Label_name")a.lb_wearer=a.panel:getUIByName("Label_equip")a.lb_grade=a.panel:getUIByName("Label_pinji")a.
panel_star=a.panel:getUIByName("Panel_star")a.image_cost=a.panel:getUIByName("Image_cost_coin")a.lb_cost=a.panel:getUIByName(
"Label_cost_coin")a:initJieItem()end function initJieItem(a)local b,c=a.proxy:getMaxRedGoldLevel()a.panel_red_jie=a.panel:
getUIByName("Panel_red_3")a.red_jie_list={}for d=1,b do local e=a.panel:getUIByName("Panel_red"..d)local f=GodArmGoldJieItem:
new()e:addChild(f,0)a.red_jie_list[d]={panel=e,item=f}end a.panel_gold_jie=a.panel:getUIByName("Panel_gold_5")a.gold_jie_list
={}for g=1,c do local h=a.panel:getUIByName("Panel_gold"..g)local i=GodArmGoldJieItem:new()h:addChild(i,0)a.gold_jie_list[g]=
{panel=h,item=i}end end function createEventTable(a)local b={}b["Button_achievement_finish"]=function()a:onButtonAchievement(
)end b["Button_yulan"]=function()a:onButtonPreview()end local c,d=a.proxy:getMaxRedGoldLevel()for e=1,d do b["Panel_touch"..e
]=function()a:onPanelLevel(e)end end for f=1,c do b["Panel_red_touch"..f]=function()a:onPanelLevel(f)end end return b end
function createTabSound(a)local b={}b["Button_achievement_finish"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_yulan"]=g.
soundConst.SOUND_UI_NORMAL_CLICK return b end function onButtonAchievement(a)local b=function(b)if not b then a:
playRankUpEffect()end a:update(a.item)end if a.item["dbItem"]["quality"]>=6 then if a.proxy:getCanToGold(a.item,true)then a.
proxy:godArmToGold(a.item,b)end else if a.proxy:getCanToRed(a.item,true)then a.proxy:godArmToRed(a.item,b)end end end function onQuickGold(a)if a._quickGold then return end if not a.item then return end a._quickGold=true a._quickGoldSteps=0 local function done()local n=a._quickGoldSteps or 0 a._quickGold=false if not tolua.isnull(a.panel)then a:update(a.item)end if n>0 then g.alertSuspend:showAlert("Đã tăng cấp nhanh +"..n.." bậc!")end end local function step()if tolua.isnull(a.panel)or not a.item or a._quickGoldSteps>=50 then done()return end local tip=(a._quickGoldSteps==0)local cb=function()a._quickGoldSteps=(a._quickGoldSteps or 0)+1 if not tolua.isnull(a.panel)then a:update(a.item)end step()end if a.item["dbItem"]["quality"]>=6 then if a.proxy:getCanToGold(a.item,tip)then a.proxy:godArmToGold(a.item,cb)else done()end else if a.proxy:getCanToRed(a.item,tip)then a.proxy:godArmToRed(a.item,cb)else done()end end end step()end function onAutoInlayGems(a)if a._autoInlay then return end if not a.item or a.item:isGoldMax()then return end if not a.item:getIsCanGold()then local f=g.mainData.userdata.currentConfig["godarm_gold_limit"]g.alertSuspend:showAlert(string.format(lang("translate_1902"),f[1],f[2]))return end a._autoInlay=true local inlaidCount=0 local slotPos=1 local function done()a._autoInlay=false if not tolua.isnull(a.panel)and a.item then a:update(a.item)end if inlaidCount>0 then g.alertSuspend:showAlert("Đã tự ghép & khảm thành công "..inlaidCount.." viên Tinh Thạch!")else g.alertSuspend:showAlert("Không đủ Tinh Thạch để ghép & khảm!")end end local function buildPlan(targetTid)local chain={}local cur=targetTid local gCount=0 while cur and gCount<16 do gCount=gCount+1 table.insert(chain,cur)local row=g.databaseManager.itemGodarmGemReader:getRowById(cur)cur=row and row["before"]or nil end local steps={}local need=1 local ok=false for i=1,#chain do local have=tonumber(g.mainData.bagData:getNumByTempId(chain[i]))or 0 if have>=need then ok=true break end local deficit=need-have if not chain[i+1]then ok=false break end table.insert(steps,1,{src=chain[i+1],cnt=deficit})need=deficit*2 end return ok,steps end local function processSlot()if tolua.isnull(a.panel)or not a.item or slotPos>4 then done()return end local slots=a.proxy:getGoldGem(a.item)local info=slots and slots[slotPos]if not info or info.id~=0 then slotPos=slotPos+1 processSlot()return end local targetTid=info.db_id local function doInlay()local bagItems=g.mainData.bagData:getItemByTempId(targetTid)if bagItems and bagItems[1]and bagItems[1].id then local curPos=slotPos a.proxy:addGem(a.item,bagItems[1].id,curPos,function()inlaidCount=inlaidCount+1 slotPos=slotPos+1 processSlot()end)else slotPos=slotPos+1 processSlot()end end if(tonumber(g.mainData.bagData:getNumByTempId(targetTid))or 0)>=1 then doInlay()return end local canCraft,plan=buildPlan(targetTid)if not canCraft or#plan==0 then slotPos=slotPos+1 processSlot()return end local pIdx=1 local function runCraft()if tolua.isnull(a.panel)or not a.item then done()return end if pIdx>#plan then doInlay()return end local st=plan[pIdx]pIdx=pIdx+1 g.network:sendMsg("exchange.composeGem",function(r)if r=="ok"then runCraft()else slotPos=slotPos+1 processSlot()end end,{st.src,st.cnt})end runCraft()end processSlot()end
function onButtonPreview(a)g.moduleManager.open(g.panelNameConst.godArmGoldPreviewPanel,a.item)end function onPanelLevel(a,b)
if a.item:getGoldRank()+1>=b then return end a.select_level=b a:updateJieItem()end _B(_M,"setItem",708)function update(a,b)a.
item=b if a.item["dbItem"]["quality"]>=6 then a.select_level=a.item:getGoldRank()+1 else a.select_level=a.item:getRedRank()+1
end a:updateCost()a:updateArm()a:updateStone()a:updateGift()a:updateJieItem()end function updateArm(a)if a.armBg then a.armBg
:removeFromParentAndCleanup(true)a.armBg=nil end if a.red_gold_effect_bg then a.red_gold_effect_bg:
removeFromParentAndCleanup(true)a.red_gold_effect_bg=nil end local b=a.item["dbItem"]["red_gold_effect"]if b then a.
red_gold_effect_bg=UIEffectUtil:playArmature(b,nil,ccp(0,0),0,a.panel_red_gold_effect)end a.armBg=BaseItemBigIcon:new()a.
armBg:setPosition(ccp(0,120))a.armBg:setItemInfo(a.item)a.armBg:playFloat()a.armBg:setScale(0.8)a.panel_jewel:addChild(a.
armBg)a.lb_name:setText(a.item:getNameWithUpgradeLevel())a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.
item.dbItem.quality)))local c=a.item:getHeroInfo()if(c)then a.lb_wearer:setText(string.format(lang("pet_8"),c:getName()))else
a.lb_wearer:setText(" ")end a.lb_grade:setText(a.item["dbItem"]["item_class"])a.lb_armtype:setText(g.armConst.
getGodArmNameByType(a.item.dbItem.godarm_class))end function updateStone(a)if not a.item:isGoldMax()then local b=a.proxy:
getGoldGem(a.item)for c,d in ipairs(a.stone_list)do a.stone_list[c].red:setVisible(b[c].red)a.stone_list[c].stone:setVisible(
true)a.stone_list[c].right_attr:setVisible(true)a.stone_list[c].right_stone:setVisible(true)a.stone_list[c].stone:
loadTextureNormal(g.resPathConst.Icon..b[c].icon..".png")a.stone_list[c].stone:loadTextureDisabled(g.resPathConst.Icon..b[c].
icon..".png")a.stone_list[c].right_attr:setText(b[c].name.." "..b[c].des)if 0==b[c].id then g.util:shader(a.stone_list[c].
stone,1,true)g.util:shader(a.stone_list[c].right_stone,1,true)a.stone_list[c].right_attr:setColor(ccc3(0xff,0xff,0xff))else g
.util:shader(a.stone_list[c].stone,0,true)g.util:shader(a.stone_list[c].right_stone,0,true)a.stone_list[c].right_attr:
setColor(ccc3(0x42,0xCD,0x46))end a.stone_list[c].stone:addTouchEventListener(function(d,e)if e==TOUCH_EVENT_ENDED then if a.
item:getIsCanGold()then g.moduleManager.open(g.panelNameConst.godArmGoldStonePanel,{godarm=a.item,data=b[c],pos=c})else local
f=g.mainData.userdata.currentConfig["godarm_gold_limit"]g.alertSuspend:showAlert(string.format(lang("translate_1902"),f[1],f[
2]))end end end)end else for e,f in ipairs(a.stone_list)do a.stone_list[e].stone:setVisible(false)a.stone_list[e].red:
setVisible(false)a.stone_list[e].right_attr:setVisible(false)a.stone_list[e].right_stone:setVisible(false)end end end
function updateCost(a)if a.cost_icon then a.cost_icon:removeFromParentAndCleanup(true)a.cost_icon=nil end if not a.item:
isGoldMax()then a.lb_cost:setVisible(true)a.image_cost:setVisible(true)a.panel_cost_item1:setVisible(true)if a.item:
getIsCanGold()then a.button_achievement:setVisible(true)if a.item["dbItem"]["quality"]>=6 then a.image_achievement_finish_red
:setVisible(a.proxy:getCanToGold(a.item))else a.image_achievement_finish_red:setVisible(a.proxy:getCanToRed(a.item))end a.
lb_tips_gold:setVisible(false)else a.button_achievement:setVisible(false)a.lb_tips_gold:setVisible(true)end local b=a.proxy:
getRedGoldCost(a.item)local c=g.mainData.userdata.currentConfig["godarm_gold_limit"]a.lb_tips_gold:setText(string.format(
lang("translate_1902"),c[1],c[2]))a.cost_icon=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,b["id"],1,g.
priceTypeConst.TYPE_3,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a.panel_cost_item1:addChild(a.cost_icon)a.
lb_cost_item1:setText(b["have_num"].."/"..b["cost_num"])a.lb_cost:setText(b["have_copper_num"].."/"..b["cost_copper_num"])if
b["have_num"]<b["cost_num"]then a.lb_cost_item1:setColor(ccc3(0xfe,0x1a,0x0e))else a.lb_cost_item1:setColor(ccc3(0xff,0xff,
0xff))end if b["have_copper_num"]<b["cost_copper_num"]then a.lb_cost:setColor(ccc3(0xfe,0x1a,0x0e))else a.lb_cost:setColor(
ccc3(0xff,0xff,0xff))end else a.panel_cost_item1:setVisible(false)a.image_cost:setVisible(false)a.lb_cost:setVisible(false)a.
button_achievement:setVisible(false)a.lb_tips_gold:setVisible(true)a.lb_tips_gold:setText(lang("ui_4020"))end end function
updateGift(a)a.label_level_before:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem.quality)))if not a.
item:isGoldMax()then local b,c=a.proxy:getMaxRedGoldLevel()local d,e,f=nil,nil,""if a.item["dbItem"]["quality"]>=6 then d,e=a
.item:getNextGoldGift()if e<c then f=lang("translate_1784")else f=lang("translate_1906")end a.label_level_before:setText(
string.format(lang("translate_1904"),a.item:getGoldRank()))else d,e=a.item:getNextRedGift()if e<b then f=lang(
"translate_1783")else f=lang("translate_1907")end a.label_level_before:setText(string.format(lang("translate_1905"),a.item:
getRedRank()))end if(d)then local h=g.databaseManager.herogiftReader:getRowById(d)a.panel_talent:setVisible(true)a.
lb_talent_name:setText(string.format(f,h["name"],e))a.lb_talent_des:setText(h["des"])else a.panel_talent:setVisible(false)end
else a.panel_talent:setVisible(true)a.label_level_before:setText(lang("translate_1908"))local i=a.item["dbItem"]["gold_gift"]
local j=i[#i][2]local k=g.databaseManager.herogiftReader:getRowById(j)a.lb_talent_name:setText(string.format("[%s]",k["name"]
))a.lb_talent_des:setText(k["des"])a.lb_talent_des:setColor(ccc3(0x42,0xCD,0x46))end end function updateJieItem(a)if a.item:
isGoldMax()then a.panel_red_jie:setVisible(false)a.panel_gold_jie:setVisible(false)return end local b,c=a.proxy:
getMaxRedGoldLevel()local d,e,f,h={},0,0,{}if a.item["dbItem"]["quality"]>=6 then a.panel_red_jie:setVisible(false)a.
panel_gold_jie:setVisible(true)d=a.item["dbItem"]["gold_gift"]e=a.item:getGoldRank()f=c h=a.gold_jie_list else a.
panel_red_jie:setVisible(true)a.panel_gold_jie:setVisible(false)d=a.item["dbItem"]["red_gift"]e=a.item:getRedRank()f=b h=a.
red_jie_list end for i=1,f do if d[i][1]<=e then h[i].item:setImageBallGray(false)h[i].item:setData("",i)else if i==a.
select_level then local j=g.databaseManager.herogiftReader:getRowById(d[i][2])local k=j["name"]..":"..j["des"]h[i].item:
setData(k,i)h[i].item:setImageBallGray(true)else h[i].item:setData("",i)h[i].item:setImageBallGray(true)end end end end _B(_M
,"onBagChange",615)function onGemChange(a,b)a:playAddGemEffect(b["data"])a:update(a.item)end function playAddGemEffect(a,b)
UIEffectUtil:playArmatureOnce("UI_renwushengjinTX_xingxing",nil,ccp(0,0),0,a.stone_list[b].stone)end function
playRankUpEffect(a,b)UIEffectUtil:playArmatureOnce("shenbingshengjinTX_da",nil,ccp(0,0),0,a.panel_jewel,10)end _B(_M,
"onShowToRedEffect",4291,"onShowToGoldEffect",4291)end)_R("game/modules/godArm/component/GodArmInfoUIAdapter",function(...
)module(...,seeall("lib.Class"),_PS)GodArmInfoItemAttr=_RM"godArm.component.attr.GodArmInfoItemAttr"GodArmInfoItemWash=_RM
"godArm.component.attr.GodArmInfoItemWash"GodArmInfoItemUpgrade=_RM"godArm.component.attr.GodArmInfoItemUpgrade"
GodArmInfoItemGift=_RM"godArm.component.attr.GodArmInfoItemGift"GodArmInfoItemUnion=_RM
"godArm.component.attr.GodArmInfoItemUnion"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"BagConsts=_RM"bag.BagConst.BagConsts"
FormationUtil=_RM"heroFormation.FormationUtil"GodArmInfoItemRealWash=_RM"godArm.component.attr.GodArmInfoItemRealWash"
GodArmProxy=_RM"godArm.GodArmProxy"UIEffectUtil=_RU"UIEffectUtil"function ctor(a)a.proxy=GodArmProxy:ins()a:initLayout(
)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)regNotification(g.noteConst.ARM_TO_GOLD_OK,a.bagUpdate,a
)regNotification(g.noteConst.COLOR_GOLD_GIFT_CHANGE,a.bagUpdate,a)regNotification(g.noteConst.GILD_GOLD_GIFT_CHANGE,a.
bagUpdate,a)end _B(_M,"initLayout",8331,"createTabSound",3355)function createEventTable(a)local b={}b["Button_genghuan"]=
function()a:onButtonChange()end b["Button_xiexia"]=function()a:onButtonTakeOff()end b["Button_dark_gold"]=function()g.
moduleManager.open(g.panelNameConst.godArmDarkGoldPanel,{a.item})end b["Button_purple_gold"]=function()g.moduleManager.open(g
.panelNameConst.godArmPurpleGoldPanel,{a.item})end b["Button_color_gold"]=function()if a.proxy:isGodArmCanEnterColorGold(a.
item,true)then g.moduleManager.open(g.panelNameConst.godArmColorGoldPanel,{a.item})end end b["Button_tray_gold"]=function()if
a.proxy:isGodArmCanEnterTrayGold(a.item,true)then g.moduleManager.open(g.panelNameConst.godArmTrayGoldPanel,{a.item})end end
b["Button_gildGold_gold"]=function()if a.proxy:isGodArmCanEnterGildGold(a.item,true)then g.moduleManager.open(g.
panelNameConst.godArmGildGoldPanel,{a.item})end end return b end _B(_M,"onButtonChange",1584,"onButtonTakeOff",3990)function
setItem(a,b)a.item=b a:removeItem()a.godArmInfoItemAttr=GodArmInfoItemAttr:new()a.godArmInfoItemAttr:setItem(b)a.listView:
pushBackCustomItem(a.godArmInfoItemAttr)a.godArmInfoItemWash=GodArmInfoItemWash:new()a.godArmInfoItemWash:setItem(b)a.
listView:pushBackCustomItem(a.godArmInfoItemWash)a.godArmInfoItemUpgrade=GodArmInfoItemUpgrade:new()a.godArmInfoItemUpgrade:
setItem(b)a.listView:pushBackCustomItem(a.godArmInfoItemUpgrade)if(b:isHaveRealWash())then a.godArmInfoItemRealWash=
GodArmInfoItemRealWash:new()a.godArmInfoItemRealWash:setItem(b)a.listView:pushBackCustomItem(a.godArmInfoItemRealWash)end if
a.item:isHasGift()==true then a.godArmInfoItemGift=GodArmInfoItemGift:new()a.godArmInfoItemGift:setItem(b,b["upgrade_level"])
a.listView:pushBackCustomItem(a.godArmInfoItemGift)end if a.item:isHasUnion()==true then a.godArmInfoItemUnion=
GodArmInfoItemUnion:new()a.godArmInfoItemUnion:setItem(b)a.listView:pushBackCustomItem(a.godArmInfoItemUnion)end if(a.
godArmMainPanel)then if a.godArmMainPanel.is_other_view==true or a.godArmMainPanel.type==0 then a.label_equip:setText(" ")a:
setBtnVisible(false)end end a:_addArmBg()local c=a.item:getHeroInfo()if(c)then a.label_equip:setText(string.format(lang(
"pet_8"),c:getName()))else a.label_equip:setText(" ")end if(a.godArmMainPanel.is_other_view)then a.label_equip:setText(" ")
end local d=false if(a.godArmMainPanel and a.godArmMainPanel.type==1)then d=FormationUtil:isHaveBetterArm(a.item["type"],a.
item,a.item:getHeroInfo())end a.red_change:setVisible(d)if(a.godArmMainPanel)then if g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_145)and a.item:isCanUpDarkGold()then a.darkGoldIcon:setVisible(true)a.darkGoldRed:setVisible(a.proxy:
isGodArmCanToDarkGold(a.item))else a.darkGoldIcon:setVisible(false)end if g.mainData.openSwitchData:isAlreadyOpen(g.
openSwitchConst.NODE_173)and a.item:isCanUpPurpleGold()then a.purpleGoldIcon:setVisible(true)a.purpleGoldRed:setVisible(a.
proxy:isGodArmCanToPurpleGold(a.item))else a.purpleGoldIcon:setVisible(false)end if g.mainData.openSwitchData:isAlreadyOpen(g
.openSwitchConst.NODE_198)and a.item:isCanUpColorGold()then a.colorGoldIcon:setVisible(true)a.colorGoldRed:setVisible(a.proxy
:isGodArmCanToColorGold(a.item)or a.proxy:isGiftRedPoint(a.item))else a.colorGoldIcon:setVisible(false)end if g.mainData.
openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_232)and a.item:isCanUpTrayGold()then a.trayGoldIcon:setVisible(true)a.
trayGoldRed:setVisible(a.proxy:isGodArmCanToTrayGold(a.item)or a.proxy:isTrayGoldGiftRedPoint(a.item))else a.trayGoldIcon:
setVisible(false)end if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_261)and a.item:isCanUpGildGold()then a
.gildGoldIcon:setVisible(true)a.gildGoldRed:setVisible(a.proxy:isGodArmCanToGildGold(a.item)or a.proxy:
isGildGoldGiftRedPoint(a.item))else a.gildGoldIcon:setVisible(false)end end end _B(_M,"setBtnVisible",2152,"setDbItem",5810,
"update",1346,"_addArmBg",8221,"removeItem",1305)function dispose(a)if a.red_gold_effect_bg then a.red_gold_effect_bg:
removeFromParentAndCleanup(true)a.red_gold_effect_bg=nil end if a.armBg~=nil then a.panel_bigIcon:removeChild(a.armBg)a.armBg
=nil end removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.ARM_TO_GOLD_OK,a)removeNotification(
g.noteConst.COLOR_GOLD_GIFT_CHANGE,a)removeNotification(g.noteConst.GILD_GOLD_GIFT_CHANGE,a)super.dispose(a)end _B(_M,
"bagUpdate",615)end)_R("game/modules/godArm/component/GodArmRealWashAttrItem",function(...)module(...,_SU"BaseUI",_PS)_B(_M,
"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new("UI_godarm_grow_realwash_attr")a:addChild(a.panel)a.label_name=a.
panel:getUIByName("Label_name")a.label_des=a.panel:getUIByName("Label_realwash_attr_desc")a.label_star=a.panel:getUIByName(
"Label_star")a.image_star=a.panel:getUIByName("Image_star")a.image_bg=a.panel:getUIByName("Image_bg")end function setWashId(a
,b,c)if(c)then g.util:shader(a.image_bg,0,true)else g.util:shader(a.image_bg,1,true)end if(b)then local d=g.databaseManager.
godArmRealwashReader:getRowById(b)local e=ccc3(g.qualityColourConst.getColourByQualityId(d["quality"]))a.label_name:setColor(
e)a.label_star:setColor(e)a.label_name:setText(d["name"])a.label_star:setText(d["star"])a.label_des:setText(d["des"])a.
image_star:setVisible(true)else a.label_name:setText(" ")a.label_des:setText(" ")a.label_star:setText(" ")a.image_star:
setVisible(false)end end _B(_M,"createInstance",239)end)_R("game/modules/godArm/component/GodArmRealWashAutoAlertPanel",
function(...)module(...,_SU"BasePanel",_PS)GodArmProxy=_RM"godArm.GodArmProxy"function ctor(a,b,c)super.ctor(a)a.proxy=
GodArmProxy:ins()c=c or{}a.callback=c["callback"]a.cost_type=c["cost_type"]a:initLayout()a:setOutSideClose(true)end function
initLayout(a)a.panel=g.baseJsonUI:new("UI_heroDetail_autowash_des")a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())a.image_choose=a.panel:getUIByName("Image_choose")a.image_choose:setVisible(
false)a._lb_tips=a.panel:getUIByName("Label_tips3")local b=""if a.cost_type=="item"then b=lang("translate_1725")else b=lang(
"translate_1190")a.panel:getUIByName("Image_bg_choose"):setVisible(false)a.panel:getUIByName("Label_tips2"):setVisible(false)
end a._lb_tips:setText(b)end _B(_M,"createEventTable",5222,"onImageBgChoose",3440,"onButtonUse",801,"createTabSound",533)
function getName(a)return g.panelNameConst.godArmRealWashAutoAlertPanel end end)_R(
"game/modules/godArm/component/GodArmRealWashAutoResultPanel",function()return function(...)module(...,seeall("ui.BasePanel")
,package.seeall)function ctor(self,options,args)super.ctor(self) if not args then if self.abortCtor then self:abortCtor()else self._closedDuringCtor=true end return end self.ret=args self:initLayout()self:setOutSideClose(true)end
function initLayout(self)self.panel=g.baseJsonUI:new("UI_heroDetail_autowash_result")self:addWidget(self.panel)self.panel:
getUIByName("Label_desc4"):setText(string.format(lang("translate_1025"),self.ret["refreshNum"]or 1))self.panel:getUIByName(
"Label_name"):setText(string.format(lang("translate_1025"),self.ret["refreshNum"]or 1))local record=g.databaseManager.
godArmRealwashReader:getRowById(self.ret["washId"])self.panel:getUIByName("Label_star"):setText(record["star"])self.panel:
getUIByName("Label_name"):setText(record["des"])local color=ccc3(g.qualityColourConst.getColourByQualityId(record["quality"])
)self.panel:getUIByName("Label_star"):setColor(color)self.panel:getUIByName("Label_name"):setColor(color)self.panel:
getUIByName("Label_star"):setPosition(ccp(80,-20))self.panel:getUIByName("Image_star"):setPosition(ccp(93,-20))for i=1,2 do
self["panel_cost"..i]=self.panel:getUIByName("Panel_cost"..i)self["label_cost"..i]=self.panel:getUIByName("Label_cost"..i)
self["Image_cost"..i]=self.panel:getUIByName("Image_cost"..i)end self.panel_cost1:setVisible(false)self.panel_cost2:
setVisible(false)local index=1 local info=self.ret["cost"]self["panel_cost"..index]:setVisible(true)local type,id,num=info[1]
,info[2],info[3]if(type==4)then local path=require("game.struct.itemIcon.BaseItemIcon").resolveSmallIconPath(id)if type(path)
=="string"and path~=""then self["Image_cost"..index]:loadTexture(path)end self["label_cost"..index]:setText(num)else self[
"Image_cost"..index]:loadTexture(g.priceIconFactory:getPriceIconPath(type))self["label_cost"..index]:setText(num)end end
function getName(self)return g.panelNameConst.godArmRealWashAutoResultPanel end end end,true)_R(
"game/modules/godArm/component/GodArmRealWashUIAdapter",function()return function(...)module(...,seeall("lib.Class"),package.
seeall)GodArmProxy=require("game.modules.godArm.GodArmProxy")TabButtonList=require("ui.TabButtonList")GodArmRealWashAttrItem=
require("game.modules.godArm.component.GodArmRealWashAttrItem")BaseItemBigIcon=require("game.struct.itemIcon.BaseItemBigIcon"
)FormationTipUtil=require("game.modules.heroFormation.FormationTipUtil")UIEffectUtil=require("ui.UIEffectUtil")
oneKeyIndex_quality_map={4,4,4,4}oneKeyIndex_des_map={lang("translate_1023"),lang("translate_1023"),lang("translate_1023"),
lang("translate_1023")}function ctor(self)self.proxy=GodArmProxy:ins()self.select_oneKeyIndex_map={}self:loadRes()self:
regNote()self:initLayout()end function dispose(self)if self.red_gold_effect_bg then self.red_gold_effect_bg:
removeFromParentAndCleanup(true)self.red_gold_effect_bg=nil end self.armBg=nil self:removeRes()self:removeNote()super.
dispose(self)end function loadRes(self)g.assetManager:loadRes("common/zhuangbeixilianTX")g.assetManager:loadRes(
"common/zhuangbeixilianTX_tihuan")end function removeRes(self)g.assetManager:removeRes("common/zhuangbeixilianTX")g.
assetManager:removeRes("common/zhuangbeixilianTX_tihuan")end function initLayout(self)self.panel=g.baseJsonUI:new(
"UI_godarm_grow_realwash")self.panel_attr1=self.panel:getUIByName("Panel_attr1")self.panel_attr3=self.panel:getUIByName(
"Panel_attr3")self.label_condition=self.panel:getUIByName("Label_condition")self.label_explain=self.panel:getUIByName(
"Label_explain")self.button_cancel=self.panel:getUIByName("Button_cancel")self.button_wash=self.panel:getUIByName(
"Button_wash")self.button_replace=self.panel:getUIByName("Button_replace")self.button_lock=self.panel:getUIByName(
"Button_lock")self.panel_shenbing_xianshi=self.panel:getUIByName("Panel_shenbing_xianshi")self.label_name=self.panel:
getUIByName("Label_name")self.label_equip=self.panel:getUIByName("Label_equip")self.label_class=self.panel:getUIByName(
"Label_class")self.label_type=self.panel:getUIByName("Label_type")self.label_class_name=self.panel:getUIByName(
"Label_class_name")self.image_bg_attrwash=self.panel:getUIByName("Image_bg_attrwash")self.label_cost=self.panel:getUIByName(
"Label_cost1")self.image_cost=self.panel:getUIByName("Image_cost1")self.label_desc1=self.panel:getUIByName("Label_desc1")self
.panel_red_gold_effect=self.panel:getUIByName("Panel_red_gold_effect")g.util.addLabelStroke(self.label_name,ccc3(0,0,0))g.
util.addLabelStroke(self.label_equip,ccc3(0,0,0))g.util.addLabelStroke(self.label_class,ccc3(0,0,0))g.util.addLabelStroke(
self.label_type,ccc3(0,0,0))g.util.addLabelStroke(self.label_class_name,ccc3(0,0,0))self.panel:addEvent(self:
createEventTable())self.panel:addTouchBeginSoundMap(self:createTabSound())self:initTabButtons(1)self:initAttrItem()self:
initOneKeyIndex()end function initOneKeyIndex(self)self["image_autowash_bg"]=self.panel:getUIByName("Image_autorewash_bg")
self["image_autowash_on"]=self.panel:getUIByName("Image_autorewash_on")self["label_autowash_des"]=self.panel:getUIByName(
"Label_autorewash")end function updateOneKeyIndex(self)self["label_autowash_des"]:setText(oneKeyIndex_des_map[self.attr_index
])local color=ccc3(g.qualityColourConst.getColourByQualityId(oneKeyIndex_quality_map[self.attr_index]))self[
"label_autowash_des"]:setColor(color)local b=self.select_oneKeyIndex_map[self.attr_index]self["image_autowash_on"]:
setVisible(b or false)end function regNote(self)regNotification(g.noteConst.BAG_DATA_CHANGE,self.onBagChange,self
)regNotification(g.noteConst.GODARM_REALWASH_SWAP_OK,self.onRealWashSwapOk,self)end function removeNote(self
)removeNotification(g.noteConst.BAG_DATA_CHANGE,self)removeNotification(g.noteConst.GODARM_REALWASH_SWAP_OK,self)end function
onRealWashSwapOk(self)self:updateAttrItem()end function onBagChange(self)self:updateUseRes()end function createEventTable(
self)local t={}t["Button_wash"]=function()self:onButtonWash()end t["Button_cancel"]=function()self:onButtonCancel()end t[
"Button_replace"]=function()self:onButtonReplace()end t["Button_lock"]=function()self:onButtonLock()end t["Button_attrshow"]=
function()self:onButtonAttrShow()end t["Button_attrchange"]=function()self:onButtonAttrchange()end t["Image_autorewash_bg"]=
function()self:onAutoWashBg()end return t end function createTabSound(self)local tab={}tab["Button_wash"]=58 tab[
"Button_cancel"]=58 tab["Button_replace"]=58 tab["Button_lock"]=58 tab["Button_attrchange"]=58 return tab end function
onAutoWashBg(self)local b=self.select_oneKeyIndex_map[self.attr_index]if(b)then self.select_oneKeyIndex_map[self.attr_index]=
nil else self.select_oneKeyIndex_map[self.attr_index]=true end self:updateOneKeyIndex()end function initAttrItem(self)self.
attr_item1=GodArmRealWashAttrItem:new()self.attr_item2=GodArmRealWashAttrItem:new()self.panel_attr1:addChild(self.attr_item1)
self.panel_attr3:addChild(self.attr_item2)end function initTabButtons(self,index)local btn1=self.panel:getUIByName(
"Button_realwash_attr1")local btn2=self.panel:getUIByName("Button_realwash_attr2")local btn3=self.panel:getUIByName(
"Button_realwash_attr3")local btn4=self.panel:getUIByName("Button_realwash_attr4")self.tabButtons=TabButtonList:new()self.
tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
self.tabButtons:setAllDefaultSound()local btnList={btn1,btn2,btn3,btn4}self.btnList=btnList local btnMap={}btnMap[btn1]=
function()self:_tabBtnsHandler(1)end btnMap[btn2]=function()self:_tabBtnsHandler(2)end btnMap[btn3]=function()self:
_tabBtnsHandler(3)end btnMap[btn4]=function()self:_tabBtnsHandler(4)end self.tabButtons:setButtons(btnMap)self.tabButtons:
setBtnList(btnList)end function setTabBtnListVisible(self)self.tabButtons:resetBtnVisible()local indexMap={}local
wash_attr_num=self.item["realwash_attr_num"]for index=1,4 do if(index>wash_attr_num)then indexMap[index]=true end end if(
next(indexMap))then self.tabButtons:setBtnVisible(indexMap)end end function _tabBtnsHandler(self,index)self.attr_index=index
self:updateAttrItem()self:updateUseRes()local des=string.format(lang("ui_2074"),self.proxy.godArm_realwash_config[
"wash_max_star"][self.attr_index],self.proxy.godArm_realwash_config["godarm_attr_name"][self.attr_index])self.label_desc1:
setText(des)local is_can_wash=self.item:isOpenRealWashAttr(index)self.button_wash:setTouchEnabled(is_can_wash)if(is_can_wash)
then g.util:shader(self.button_wash,0,true)else g.util:shader(self.button_wash,1,true)end self:updateOneKeyIndex()end
function checkLastWashId(self,callback)local last_wash_id=self.item:getLastRealWashId(self.attr_index)if last_wash_id then
local record=g.databaseManager.godArmRealwashReader:getRowById(last_wash_id)local wash_mind_level=self.proxy.
godArm_realwash_config["wash_mind_level"][self.attr_index]if record["star"]>=wash_mind_level then local data={cancelCb=nil,
sureCb=callback,tip1=string.format(lang("zyl_11"),record["star"]),tip2=nil,spendNum=0,title=lang("zyl_12"),cancelBtnText=
lang("zyl_13"),sureBtnText=lang("zyl_14")}g.moduleManager.open(g.panelNameConst.spendGoldPanel,data)else callback()end else
callback()end end function onButtonAttrchange(self)local wash_id=nil for i=1,4 do local last_wash_id=self.item:
getLastRealWashId(i)if(last_wash_id)then g.alertSuspend:showAlert(lang("translate_1086"))return end end g.moduleManager.open(
g.panelNameConst.godArmAttrTranslatePanel,self.item)end function onButtonAttrShow(self)g.moduleManager.open(g.panelNameConst.
godArmWashNotePanel)end function onButtonLock(self)local callback=function()self:updateLockButton()end if self.item:
getIsLock()then self.proxy:sendGodArmUnLock(self.item,callback)else self.proxy:sendGodArmLock(self.item,callback)end end
function updateLockButton(self)if not self.item:getIsLock()then self.button_lock:loadTextures(
"jsonUI/publicSource/button/public_button_realwash_lock1.png",nil,nil)else self.button_lock:loadTextures(
"jsonUI/publicSource/button/public_button_realwash_lock2.png",nil,nil)end end function onButtonWash(self)if(self.
is_ban_button)then return end local callback=nil local b=self.select_oneKeyIndex_map[self.attr_index]if(b)then local quality=
self.oneKeyIndex_quality_map[self.attr_index]callback=function()local fun=function()self.proxy:sendGodArmOneKeyRealWash(self.
item,self.attr_index,quality,function(ret)self:onWashFinish()g.moduleManager.open(g.panelNameConst.
godArmRealWashAutoResultPanel,ret)end)end if(self.useType=="item"and self.proxy.is_close_heroWashAutoAlert)then fun()else
local data={}data["callback"]=fun data["cost_type"]=self.useType g.moduleManager.open(g.panelNameConst.
godArmRealWashAutoAlertPanel,data)end end else callback=function()self.proxy:sendGodArmRealWash(self.item,self.attr_index,
function()self:onWashFinish()end)end end self:checkLastWashId(callback)end function onWashFinish(self)self.is_ban_button=true
if(g.openTest==false)then g.alertSuspend:showAlert(string.format(lang("shen_63"),self.item:getRealWashCount(self.attr_index))
)end self:updateAttrItem()g.uiEffectUtil:playArmature("zhuangbeixilianTX","zhuangbeixilianTX",ccp(0,0),1,self.
image_bg_attrwash)AudioEngine.playEffectByID(496)self.is_ban_button=nil end function onButtonCancel(self)if(self.
is_ban_button)then return end local last_wash_id=self.item:getLastRealWashId(self.attr_index)if(last_wash_id)then self.proxy:
sendGodArmRealWashCancel(self.item,self.attr_index,function()self:onWashFinish()end)end end function onButtonReplace(self)
local last_wash_id=self.item:getLastRealWashId(self.attr_index)if(last_wash_id)then self.proxy:sendGodArmRealWashSave(self.
item,self.attr_index,function()self:onWashSaveFinish()end)end end function onWashSaveFinish(self)self.is_ban_button=true
local finish_callback=function()FormationTipUtil:showFcTip()self:updateAttrItem()self.is_ban_button=nil end g.uiEffectUtil:
playArmature("zhuangbeixilianTX_tihuan",nil,ccp(0,0),1,self.image_bg_attrwash,nil,finish_callback)g.uiEffectUtil:
delayDoCallback(self.panel,1,function()AudioEngine.playEffectByID(497)end)g.uiEffectUtil:delayDoCallback(self.panel,40,
function()AudioEngine.playEffectByID(498)end)g.uiEffectUtil:delayDoCallback(self.panel,70,function()AudioEngine.
playEffectByID(499)end)end function updateAttrItem(self)local real_washId=self.item:getRealWashId(self.attr_index)local
last_real_washId=self.item:getLastRealWashId(self.attr_index)local open_wash_level=self.proxy.realwash_map[self.item[
"origin_quality"]][self.attr_index]local is_open_wash=self.item:isOpenRealWashAttr(self.attr_index)self.attr_item1:
setVisible(real_washId~=nil)self.attr_item1:setWashId(real_washId,is_open_wash)if(not is_open_wash and not real_washId)then
self.label_condition:setVisible(true)self.label_condition:setText(string.format(lang("ui_2075"),open_wash_level))else self.
label_condition:setVisible(false)end if(last_real_washId)then self.attr_item2:setVisible(true)self.label_explain:setVisible(
false)self.attr_item2:setWashId(last_real_washId,true)else self.attr_item2:setVisible(false)self.label_explain:setVisible(
true)end if(last_real_washId)then self.button_cancel:setVisible(true)self.button_replace:setVisible(true)else self.
button_cancel:setVisible(false)self.button_replace:setVisible(false)end end function update(self,item)self.item=item local
index=self:getFirstAttrIndex()self.tabButtons:setDefaultSelect(self.btnList[index])self:_tabBtnsHandler(index)self:
setTabBtnListVisible()self:updateLockButton()self:addArmBg()end function getFirstAttrIndex(self)for index=1,4 do local id=
self.item:getLastRealWashId(index)if(id)then return index end end return 1 end function setItem(self,item)self:update(item)
end function addArmBg(self)if self.red_gold_effect_bg then self.red_gold_effect_bg:removeFromParentAndCleanup(true)self.
red_gold_effect_bg=nil end local effect_name=self.item["dbItem"]["red_gold_effect"]if effect_name then self.
red_gold_effect_bg=UIEffectUtil:playArmature(effect_name,nil,ccp(0,0),0,self.panel_red_gold_effect)end if self.armBg then
self.armBg:removeFromParentAndCleanup(true)self.armBg=nil end self.armBg=BaseItemBigIcon:new()self.armBg:setPosition(ccp(100,
100))self.armBg:setItemInfo(self.item)self.armBg:playFloat()self.panel_shenbing_xianshi:addChild(self.armBg)self.label_name:
setText(self.item:getNameWithUpgradeLevel())self.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(self.item
.dbItem.quality)))local heroInfo=self.item:getHeroInfo()if(heroInfo)then self.label_equip:setText(string.format(lang("pet_8")
,heroInfo:getName()))else self.label_equip:setText(" ")end self.label_class:setText(self.item["dbItem"]["item_class"])self.
label_type:setText(g.armConst.getGodArmNameByType(self.item.dbItem.godarm_class))end function updateUseRes(self)local
wash_use=self.proxy.godArm_realwash_config["godarm_wash_money"][self.attr_index]local use_item=self.proxy.
godArm_realwash_config["godarm_wash_item"][self.attr_index]local has_num=g.mainData.bagData:getNumByTempId(use_item[2])local
path=require("game.struct.itemIcon.BaseItemIcon").resolveSmallIconPath(use_item[2])if has_num>=use_item[3]then self.useType=
"item"if type(path)=="string"and path~=""then self.image_cost:loadTexture(path)end self.label_cost:setText(use_item[3])else
self.useType="money"self.image_cost:loadTexture(g.priceIconFactory:getPriceIconPath(wash_use[1]))self.label_cost:setText(
wash_use[3])end end end end,true)_R("game/modules/godArm/component/GodArmUpgradeOkPanel",function(...)module(...,_SU
"tierPromotion.BaseUpgradeOkPanel",_PS)BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"_uiJson="UI_heroDetail_progressItem2"
_attrCount=5 _rollCount=5 _heroPosY=305 _titleWord="public_word_tupochenggong"_bigIconField="arm"function parseArgs(a,b)a.arm
=b["arm"]end function updateValue(a)a:_applyNameColors(a.arm["dbItem"]["quality"])local b=a.arm["upgrade_level"]a.labelName1:
setText(string.format(lang("translate_895"),b-1))a.labelName2:setText(string.format(lang("translate_895"),b))a:
_applyHeroGift(a.arm:getAdvancedGift(b))a.attr_add={}local c=g.databaseManager.affixReader for d=1,5 do local e=a.arm[
"dbItem"]["upgrade_add"][d]if e then local f=c:getShowValue(e[1],e[2]*(b-1))local h=c:getShowValue(e[1],e[2]*b)a:_setAttrRow(
d,c:getName(e[1]),f,h)else a:_setAttrRow(d,nil)end end end function getName(a)return g.panelNameConst.godArmUpgradeOkPanel
end end)_R("game/modules/godArm/component/GodArmUpgradeUIAdapter",function(...)module(...,seeall("lib.Class"),_PS)GodArmProxy
=_RM"godArm.GodArmProxy"TemplateItem=_RS"item.TemplateItem"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"UIEffectUtil=_RU
"UIEffectUtil"_B(_M,"ctor",2198,"regNote",1430,"removeNote",841,"initLayout",8358,"updateCost",8410,"createEventTable",2646,
"createTabSound",3377,"onButtonUpgrade",5057,"setItem",708,"update",5566,"onBagChange",181,"_addArmBg",8150)function
updateAttr(a)Logger.showInfo("maxlv--%s",a.item:getMaxUpgradeLv())local b=a.item:getUpgradeLevel()local c=a.item:
getUpgradeLevel()+1 a.tfd_name1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem.quality)))a.tfd_name2:
setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem.quality)))local d,e=a.item:getMaxUpgradeLv()local f=a.
item:getAdvancedGift(c)if f==nil or e==true then a.pl_gift:setVisible(false)else a.pl_gift:setVisible(true)local h=g.
databaseManager.herogiftReader:getRowById(f)a.tfd_gift:setText("["..h["name"].."]"..h["des"])end a.tfd_name1:setText(a.item:
getUpgradeName())a.tfd_name2:setText(a.item:getUpgradeName(a.item:getUpgradeLevel()+1))a.tfd_lv1:setText(a.item:
getUpgradeLevel())a.tfd_lv2:setText(a.item:getUpgradeLevel()+1)if e==true then a.tfd_name2:setText("MAX")a.tfd_lv2:setText(a.
item:getUpgradeLevel())c=b end for i,j in ipairs(a.item:getUpgradeAttrList(b))do local k=g.databaseManager.affixReader:
getName(j[1])a["label_attr"..i]:setText(string.format("%s",j[2]))a["label_name"..i]:setText(string.format("%s:",k))end for l,
m in ipairs(a.item:getUpgradeAttrList(c))do local n=g.databaseManager.affixReader:getName(m[1])a["label_attrAF"..l]:setText(
string.format("%s",m[2]))a["label_nameAF"..l]:setText(string.format("%s:",n))end end _B(_M,"dispose",7582)end)_R(
"game/modules/godArm/component/GodArmWashNotePanel",function(...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=
_RU"ListViewWithBaseCellAdapter"ArmWashNoteCell=_RM"arm.component.ArmWashNoteCell"TabButtonList=_RU"TabButtonList"GodArmProxy
=_RM"godArm.GodArmProxy"function ctor(a,b,c)super.ctor(a,b)a.proxy=GodArmProxy:ins()a:initLayout()end function initLayout(a)a
.panel=g.baseJsonUI:new("UI_godarm_grow_realwashattr_panel")a.listview=a.panel:getUIByName("ListView_show")a:addWidget(a.
panel)a:setOutSideClose(true)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listview,
ArmWashNoteCell,30,0,4,160,0)a:initTabButtons()end function initTabButtons(a,b)local c=a.panel:getUIByName(
"Button_realwashattr1")local d=a.panel:getUIByName("Button_realwashattr2")local e=a.panel:getUIByName("Button_realwashattr3")
local f=a.panel:getUIByName("Button_realwashattr4")a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(
ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local g=
{c,d,e,f}a.btnList=g local h={}h[c]=function()a:_tabBtnsHandler(1)end h[d]=function()a:_tabBtnsHandler(2)end h[e]=function()a
:_tabBtnsHandler(3)end h[f]=function()a:_tabBtnsHandler(4)end a.tabButtons:setButtons(h)a.tabButtons:setBtnList(g)a.
tabButtons:setDefaultSelect(a.btnList[1])a:_tabBtnsHandler(1)end function _tabBtnsHandler(a,b)local cfg=a.proxy and a.proxy.
godArm_realwash_config local c=(cfg and cfg["weapon_attr"]and cfg["weapon_attr"][b])or{}a._listViewAdapter:resetData(c)end _B(_M,"dispose",2114)function getName(a)return g.
panelNameConst.godArmWashNotePanel end end)_R("game/modules/godArm/component/GodArmWashUIAdapter",function(...)module(...,
seeall"lib.Class",_PS)GodArmProxy=_RM"godArm.GodArmProxy"TemplateItem=_RS"item.TemplateItem"BaseItemBigIcon=_RS
"itemIcon.BaseItemBigIcon"FormationTipUtil=_RM"heroFormation.FormationTipUtil"ArmSucessEffectUtil=_RM
"arm.ArmSucessEffectUtil"UIEffectUtil=require"ui.UIEffectUtil"STATE_NORMAL=1 STATE_WASHING_ONCE=2 STATE_WASHING_TEN=3
function ctor(a)a.proxy=GodArmProxy:ins()a.state=a.STATE_NORMAL a.touch_flag=true a:initLayout()a:regNote()a:loadRes()end _B(
_M,"regNote",1430,"removeNote",841)function loadRes(a)g.assetManager:loadRes"common/shenbingtihuanTX"g.assetManager:loadRes
"common/wjlihuisjTX_renwu"g.assetManager:loadRes"common/wujiangshengji_shengji_down"g.assetManager:loadRes
"common/wujiangshengji_shengji_up"end function removeRes(a)g.assetManager:removeRes"common/shenbingtihuanTX"g.assetManager:
removeRes"common/wjlihuisjTX_renwu"g.assetManager:removeRes"common/wujiangshengji_shengji_down"g.assetManager:removeRes
"common/wujiangshengji_shengji_up"end function initLayout(a)a.panel=g.baseJsonUI:new"UI_godarm_grow_wash"a.panel:addEvent(a:
createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.btn_left=a.panel:getUIByName"Button_wash_once"a.btn_mid
=a.panel:getUIByName"Button_wash_ten"a.btn_right=a.panel:getUIByName"Button_wash_tihuan"a.btn_onekey=a.panel:getUIByName
"Button_wash_vip"a.img_cost=a.panel:getUIByName"Panel_cost"a.panel_red_gold_effect=a.panel:getUIByName"Panel_red_gold_effect"
a.panel:getUIByName"Image_cost":setVisible(false)a.tfd_cost=a.panel:getUIByName"Label_cost"for b=1,3 do a["pr_attr"..b]=a.
panel:getUIByName("ProgressBar_jindu"..b)a["tfd_wash"..b]=a.panel:getUIByName("Label_shuzhi"..b)a["img_arrow"..b]=a.panel:
getUIByName("Image_shengjiang"..b)g.util.addLabelStroke(a["tfd_wash"..b],ccc3(0x9d,0x42,0x0))end a.pr_tfd1=a.panel:
getUIByName"Label_hp_value"a.pr_tfd2=a.panel:getUIByName"Label_atk_value"a.pr_tfd3=a.panel:getUIByName"Label_def_value"a.
panel_bigIcon=a.panel:getUIByName"Panel_shenbing_xianshi"a.panel_bigIcon:setZOrder(5)a.lb_name=a.panel:getUIByName"Label_37"a
.panel:getUIByName"Image_36":setZOrder(15)a.btn_mid:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)a.btn_right:
enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)a.btn_onekey:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)a.btn_left:
enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)a._effect_util=ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel_bigIcon
)a.touch_flag=true a.btn_left:setTouchEnabled(true)a.btn_mid:setTouchEnabled(true)a.btn_right:setTouchEnabled(false)a.
btn_onekey:setTouchEnabled(true)end function createEventTable(a)local b={}b.Button_wash_once=function()a:onButtonLeft()end b.
Button_wash_ten=function()a:onButtonMid()end b.Button_wash_tihuan=function()a:onButtonRight()end b.Button_wash_vip=function()
a:onButtonRight()end b.Button_sum_attr=function()a:onButtonAttr()end return b end function createTabSound(a)local b={}b.
Button_wash_once=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_wash_ten=58 b.Button_wash_tihuan=58 b.Button_wash_vip=58 b.
Button_sum_attr=58 return b end function onButtonLeft(a)a.touch_flag=true local b=function(b,c)a:updateAttrAndState(b,c)a:
armWash()end local c=function(b,c)a:updateAttrAndState(b,c)end if a.state==a.STATE_NORMAL then a.proxy:washGodArm(a.item,
false,b)else a.proxy:washGodArmCancel(a.item,c)end end function onButtonMid(a)a.touch_flag=true local b=function(b,c)a:
updateAttrAndState(b,c)a:armWash()end if a.state==a.STATE_NORMAL then a.proxy:washGodArm(a.item,true,b)else a.proxy:
washGodArm(a.item,a.state==a.STATE_WASHING_TEN,b)end end function onButtonRight(a)a.touch_flag=true local b=function(b,c)
FormationTipUtil:showFcTip()a:updateAttrAndState(b)a:updateCost()end local c=function(b,c)if c and#c>0 then a._effect_util:
playSucessEffect("cuilianchenggong",0,c,function()FormationTipUtil:showFcTip()end,false)else FormationTipUtil:showFcTip()end
a:updateAttrAndState(b)a:updateCost()end if a.state==a.STATE_NORMAL then a.proxy:washGodArmOneKey(a.item,c)else a.proxy:
washGodArmSave(a.item,b)end end function onButtonAttr(a)g.moduleManager.open(g.panelNameConst.godArmWashAttrResultPanel,{item
=a.item})end _B(_M,"setItem",708)function update(a,b)a.touch_flag=true a.item=b a.max_lv,a.is_max_lv=a.item:getMaxUpgradeLv()
if a.is_max_lv==true then a:resetState(a.STATE_NORMAL)else local c,d,e=a.proxy:getWashAttrAndIfMax(a.item)if d==true then a:
resetState(a.STATE_WASHING_ONCE)else a:resetState(a.STATE_NORMAL)end end a:updateValue()a:_addArmBg()a:updateCost()end
function updateAttrAndState(a,b,c)a.touch_flag=true a.item=b local d,e,f=a.proxy:getWashAttrAndIfMax(a.item)if e==true then
if c==true then a:resetState(a.STATE_WASHING_TEN)else a:resetState(a.STATE_WASHING_ONCE)end else a:resetState(a.STATE_NORMAL)
end a:updateValue()a:updateCost()end function armSave(a,b)a.touch_flag=true if b then b()end end function armWash(a)a.
touch_flag=true end _B(_M,"createArmature",7279,"onBagChange",181)function updateValue(a)if a.is_max_lv==true then for b=1,3
do a["pr_tfd"..b]:setText"0/0"a["pr_attr"..b]:setPercent(0)a["tfd_wash"..b]:setVisible(false)a["img_arrow"..b]:setVisible(
false)end return end local c=a.proxy:getWashAttrAndIfMax(a.item)for d=1,3 do a["pr_tfd"..d]:setText(c[d].cur_attr.."/"..c[d].
max_attr)a["pr_attr"..d]:setPercent(c[d].cur_attr/c[d].max_attr*100)if c[d].last_attr~=0 then a["tfd_wash"..d]:setVisible(
true)a["img_arrow"..d]:setVisible(true)if c[d].last_attr>0 then a["tfd_wash"..d]:setText("+"..c[d].last_attr)a["img_arrow"..d
]:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_pointUp2"))a["tfd_wash"..d]:setColor(
ccc3(0x2f,0xf1,0x35))else a["tfd_wash"..d]:setText(c[d].last_attr)a["img_arrow"..d]:loadTexture(string.format("%s%s.png",g.
resPathConst.PublicSourceIcon,"public_icon_pointDown"))a["tfd_wash"..d]:setColor(ccc3(0xff,0x1e,0x1e))end else a["tfd_wash"..
d]:setVisible(false)a["img_arrow"..d]:setVisible(false)end end end function updateCost(a)if not a.panel or(tolua and tolua.isnull and tolua.isnull(a.panel))or not a.item then return end if not a.img_cost or(tolua and tolua.isnull and tolua.isnull(a.img_cost))then return end local has_tfd=a.tfd_cost and not(tolua and tolua.isnull and tolua.isnull(a.tfd_cost))a.max_lv,a.is_max_lv=a.item:
getMaxUpgradeLv()if a.is_max_lv==true then a.img_cost:setVisible(false)if has_tfd then a.tfd_cost:setVisible(false)end return end a.img_cost:
setVisible(true)if has_tfd then a.tfd_cost:setVisible(true)end if a._costIcon and not(tolua and tolua.isnull and tolua.isnull(a._costIcon))then a._costIcon:removeFromParentAndCleanup(true)end a._costIcon=nil local b=TemplateItem:new(a.item:getWashCostItem()[1]
)local c=b:getDBTable()local d=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,b.dbItem.id,0,g.priceTypeConst.TYPE_6)
d:setBgVisible(false)d:setAnchorPoint(ccp(.5,.5))d:setPosition(ccp(20,35))a.img_cost:addChild(d)a._costIcon=d if has_tfd then a.tfd_cost:setText(a.item:
getWashCostItem()[2])end end function _addArmBg(a)a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem
.quality)))a.lb_name:setText(string.format("%s",a.item.dbItem.name))if a.armBg==nil then a.armBg=BaseItemBigIcon:new()a.armBg
:setPosition(ccp(100,100))a.armBg:setItemInfo(a.item)a.armBg:playFloat()a.panel_bigIcon:addChild(a.armBg)else a.panel_bigIcon
:removeChild(a.armBg)a.armBg=nil a:_addArmBg()end if a.red_gold_effect_bg then a.red_gold_effect_bg:
removeFromParentAndCleanup(true)a.red_gold_effect_bg=nil end local b=a.item.dbItem.red_gold_effect if b then a.
red_gold_effect_bg=UIEffectUtil:playArmature(b,nil,ccp(0,0),0,a.panel_red_gold_effect)end end function resetState(a,b)a.state
=b a.touch_flag=true if b==a.STATE_NORMAL then a.btn_left:setTitleText(lang"ui_1762")a.btn_mid:setTitleText(lang"ui_1801")a.
btn_left:setTouchEnabled(true)a.btn_mid:setTouchEnabled(true)a.btn_right:setVisible(false)a.btn_right:setTouchEnabled(false)a
.btn_onekey:setVisible(true)a.btn_onekey:setTouchEnabled(true)elseif b==a.STATE_WASHING_ONCE then a.btn_left:setTitleText(
lang"friend_19")a.btn_mid:setTitleText(lang"ui_1762")a.btn_right:setTitleText(lang"ui_1478")a.btn_left:setTouchEnabled(true)a
.btn_mid:setTouchEnabled(true)a.btn_right:setVisible(true)a.btn_right:setTouchEnabled(true)a.btn_onekey:setVisible(false)a.
btn_onekey:setTouchEnabled(false)elseif b==a.STATE_WASHING_TEN then a.btn_left:setTitleText(lang"friend_19")a.btn_mid:
setTitleText(lang"ui_1801")a.btn_right:setTitleText(lang"ui_1478")a.btn_left:setTouchEnabled(true)a.btn_mid:setTouchEnabled(
true)a.btn_right:setVisible(true)a.btn_right:setTouchEnabled(true)a.btn_onekey:setVisible(false)a.btn_onekey:setTouchEnabled(
false)end end function dispose(a)if a._costIcon and not(tolua and tolua.isnull and tolua.isnull(a._costIcon))then a._costIcon:removeFromParentAndCleanup(true)end a._costIcon=nil if a.red_gold_effect_bg then a.red_gold_effect_bg:removeFromParentAndCleanup(true)a.
red_gold_effect_bg=nil end if a._effect_util then a._effect_util:dispose()end a:removeNote()a:removeRes()a.panel:
removeFromParentAndCleanup(true)a.proxy=nil super.dispose(a)end end)_R(
"game/modules/godArm/component/attr/GodArmBookInfoItemAttr",function(...)module(...,_SU"BaseUI",_PS)GodArmBookData=g.mainData
.godArmBookData _B(_M,"ctor",152,"initLayout",6055,"createInstance",239,"setData",7448,"createItem",7815)end)_R(
"game/modules/godArm/component/attr/GodArmBookInfoItemGift",function(...)module(...,_SU"BaseUI",_PS)GodArmBookData=g.mainData
.godArmBookData _B(_M,"ctor",152,"initLayout",6054,"createInstance",239,"setData",8139,"createItem",8248)end)_R(
"game/modules/godArm/component/attr/GodArmColorGoldAttrItemCost",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152)
function initLayout(a)a.panel=g.baseJsonUI:new("UI_godarm_colorGold_attr2")a:addChild(a.panel)a:setSize(a.panel:getSize())for
b=1,8 do a["_lblLevel"..b]=a.panel:getUIByName("Label_attr_name"..b)end for c=1,10 do a["_lblItemName"..c]=a.panel:
getUIByName("Label_attr_before"..c)a["_lblNum"..c]=a.panel:getUIByName("Label_attr_after"..c)end end _B(_M,"setData",8143,
"createInstance",239)end)_R("game/modules/godArm/component/attr/GodArmDarkGoldAttrItemAttr",function(...)module(...,_SU
"BaseUI",_PS)ArmDarkGoldUtil=_RM"armDarkGold.ArmDarkGoldUtil"_B(_M,"ctor",152,"initLayout",3894)function setData(a,b)local c=
a.panel:getSize()a.data=b a.panel:getUIByName("Label_layer_before"):setText(string.format(lang("translate_1776"),b["rank"]-1)
)a.panel:getUIByName("Label_layer_after"):setText(string.format(lang("translate_1776"),b["rank"]))local d,e=ArmDarkGoldUtil:
getAttr(b.arm,b["rank"]-1,0)local f=ArmDarkGoldUtil:getAttr(b.arm,b["rank"],0)local h=#f if h<5 and f[h][1]==9999999 then f[5
]=f[h]f[h]=nil end for i=1,5 do local j=f[i]local k=a.panel:getUIByName("Image_jiantou"..i+2)local l=a.panel:getUIByName(
"Label_attr_name"..i)local m=a.panel:getUIByName("Label_attr_before"..i)local n=a.panel:getUIByName("Label_attr_after"..i)if
j then local o=j[1]local p=j[2]local q if o==9999999 then q=lang("translate_2327")l:setText("")m:setText("")n:setText("")k:
setVisible(false)else q=g.databaseManager.affixReader:getName(o)end l:setText(q)m:setText(e[o]or 0)n:setText(p)k:setVisible(
true)else l:setText("")m:setText("")n:setText("")k:setVisible(false)end end if h<5 then local r=a.panel:getUIByName(
"Image_deco3")r:setPositionY(r:getPositionY()-(h-5)*30)local s=a.panel:getUIByName("Image_title1")s:setPositionY(s:
getPositionY()-(h-5)*30)local t=a.panel:getUIByName("Image_deco4")t:setPositionY(t:getPositionY()-(h-5)*30)local u=a.panel:
getUIByName("Label_attr_name5")u:setPositionY(u:getPositionY()-(h-5)*30)local v=a.panel:getUIByName("Label_attr_before5")v:
setPositionY(v:getPositionY()-(h-5)*30)local w=a.panel:getUIByName("Image_jiantou7")w:setPositionY(w:getPositionY()-(h-5)*30)
local x=a.panel:getUIByName("Label_attr_after5")x:setPositionY(x:getPositionY()-(h-5)*30)end end _B(_M,"createInstance",239)
end)_R("game/modules/godArm/component/attr/GodArmDarkGoldAttrItemCost",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",
152)function initLayout(a)a.panel=g.baseJsonUI:new("UI_jewel_darkGold_attr2")a:addChild(a.panel)a:setSize(a.panel:getSize())
for b=1,8 do a["_lblLevel"..b]=a.panel:getUIByName("Label_attr_name"..b)a["_lblItemName"..b]=a.panel:getUIByName(
"Label_attr_before"..b)a["_lblNum"..b]=a.panel:getUIByName("Label_attr_after"..b)a["_lblLevel"..b]:setVisible(false)a[
"_lblItemName"..b]:setVisible(false)a["_lblNum"..b]:setVisible(false)end a._lblItemName9=a.panel:getUIByName(
"Label_attr_before9")a._lblNum9=a.panel:getUIByName("Label_attr_afte9")end function setData(a,b)local c=a.panel:getSize()a.
data=b a.rank=b.rank-1 a.arm=b.arm local d=a.arm.dbItem.darkGold_cost1_id local e=a.arm.dbItem.darkGold_cost1_num local f=a.
arm.dbItem.darkGold_cost2_id local h=a.arm.dbItem.darkGold_cost2_num local i=0 local j=g.mainData.userdata.currentConfig[
"god_arm_darkGold_number"][2]for k=1,j do local l=a.rank if k==j then l=l+1 end a["_lblLevel"..k]:setText(string.format(lang(
"translate_2457"),l,k%j))a["_lblItemName"..k]:setText(g.itemFactory:getRecord(d).name)a["_lblNum"..k]:setText("×"..e[a.rank*
j+k])a["_lblLevel"..k]:setVisible(true)a["_lblItemName"..k]:setVisible(true)a["_lblNum"..k]:setVisible(true)i=a["_lblNum"..k]
:getPositionY()end a["_lblItemName9"]:setText(g.itemFactory:getRecord(f).name)a["_lblNum9"]:setText("×"..h[a.rank+1])a[
"_lblItemName9"]:setPositionY(i)a["_lblNum9"]:setPositionY(i)end _B(_M,"createInstance",239)end)_R(
"game/modules/godArm/component/attr/GodArmGildGoldAttrItemCost",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152)
function initLayout(a)a.panel=g.baseJsonUI:new("UI_godarm_gildGold_attr2")a:addChild(a.panel)a:setSize(a.panel:getSize())for
b=1,8 do a["_lblLevel"..b]=a.panel:getUIByName("Label_attr_name"..b)end for c=1,10 do a["_lblItemName"..c]=a.panel:
getUIByName("Label_attr_before"..c)a["_lblNum"..c]=a.panel:getUIByName("Label_attr_after"..c)end end _B(_M,"setData",8144,
"createInstance",239)end)_R("game/modules/godArm/component/attr/GodArmInfoItemAttr",function(...)module(...,_SU"BaseUI",_PS
)_B(_M,"ctor",152,"initLayout",6330)function setItem(a,b)a.item=b for c,d in ipairs(a.item.dbItem.base_ids)do local e=g.
databaseManager.affixReader:getName(d[1])Logger.showInfo("PetInfoItemAttr--%s--%s",a.item.dbItem.base_ids,d)a["label_attr"..c
]:setText(string.format("%s",d[2]))a["label_name"..c]:setText(string.format("%s:",e))a["label_attr"..c]:setPositionX(a[
"label_name"..c]:getPositionX()+a["label_name"..c]:getSize().width+3)end end function setDbItem(a,b)for c,d in ipairs(b.
base_ids)do local e=g.databaseManager.affixReader:getName(d[1])a["label_attr"..c]:setText(string.format("%s",d[2]))a[
"label_name"..c]:setText(string.format("%s:",e))a["label_attr"..c]:setPositionX(a["label_name"..c]:getPositionX()+a[
"label_name"..c]:getSize().width+3)end end _B(_M,"update",706,"createInstance",239)end)_R(
"game/modules/godArm/component/attr/GodArmInfoItemGift",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152)function
initLayout(a)a.panel=g.baseJsonUI:new("UI_privateTreasure_talent")a:addChild(a.panel)a:setSize(a.panel:getSize())a.
panel_title=a.panel:getUIByName("Panel_title")a._container=a.panel:getUIByName("Panel_3")a.img_title=a.panel:getUIByName(
"Image_title")a.img_title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_godarmtalent"))
end function setItem(a,b,c)local d={}d=b.dbItem["strength_gift"]a._container:removeAllChildrenWithCleanup(true)local e=10
local f=140 if d==nil then return end for h=#d,1,-1 do local i=d[h]local j,k=i[1],i[2]local l=nil local m=nil if(j<=c)then l=
ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))m="42cd46"else l=ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe))m=
"bebebe"end local n=g.databaseManager.herogiftReader:getRowById(k)local o=Label:create()o:setColor(l)o:setFontSize(22)o:
setAnchorPoint(ccp(0,1))o:setPositionX(35)a._container:addChild(o)o:setText(n.name)local p=n.des or lang("zyl_bag_46")local q
=string.format("<tp=1,c=%s,fs=22,>%s@|",m,p)if(j>c)then q=string.format(lang("zyl_bag_58"),j)..q end q="<>"..q local r,s=g.
richTextUtil:hypertextToTable(q)a._descLbl=g.richTextUtil:createRichTextFromTable(r,CCSize(a._container:getSize().width-f,0),
s)a._descLbl:setAnchorPoint(ccp(0,0))a._container:addChild(a._descLbl)e=e+a._descLbl:getTextHeight()+5 o:setPositionY(e)a.
_descLbl:setPosition(ccp(f,e))end e=e+3 a.panel_title:setPositionY(e)local t=10 a.panel:setSize(CCSize(a.panel:getSize().
width,e+a.panel_title:getSize().height))a:setSize(CCSize(a.panel:getSize().width,e+a.panel_title:getSize().height+t))end
function setDbItem(a,b)if next(b["strength_gift"])==nil then a.panel:setVisible(false)end data=b["strength_gift"]
progress_level=0 a._container:removeAllChildrenWithCleanup(true)local c=0 local d=140 if data==nil then return end for e=#
data,1,-1 do local f=data[e]local h,i=f[1],f[2]local j=nil local k=nil if(h<=progress_level)then j=ccc3(g.colorConst.getRGB(g
.colorConst.color_42cd46))k="42cd46"else j=ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe))k="bebebe"end local l=g.
databaseManager.herogiftReader:getRowById(i)local m=Label:create()m:setColor(j)m:setFontSize(22)m:setAnchorPoint(ccp(0,1))m:
setPositionX(35)a._container:addChild(m)m:setText(l.name)local n=l.des or lang("zyl_bag_46")local o=string.format(
"<tp=1,c=%s,fs=22,>%s@|",k,n)if(h>progress_level)then o=string.format(lang("zyl_bag_58"),h)..o end o="<>"..o local p,q=g.
richTextUtil:hypertextToTable(o)a._descLbl=g.richTextUtil:createRichTextFromTable(p,CCSize(a._container:getSize().width-d,0),
q)a._descLbl:setAnchorPoint(ccp(0,0))a._container:addChild(a._descLbl)c=c+a._descLbl:getTextHeight()+5 m:setPositionY(c)a.
_descLbl:setPosition(ccp(d,c))end c=c+3 a.panel_title:setPositionY(c)local r=10 a.panel:setSize(CCSize(a.panel:getSize().
width,c+a.panel_title:getSize().height))a:setSize(CCSize(a.panel:getSize().width,c+a.panel_title:getSize().height+r))end _B(
_M,"update",706,"createInstance",239)end)_R("game/modules/godArm/component/attr/GodArmInfoItemRealWash",function(...)module(
...,_SU"BaseUI",_PS)_B(_M,"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new("UI_privateTreasure_talent")a:addChild(a.
panel)a:setSize(a.panel:getSize())a.panel_title=a.panel:getUIByName("Panel_title")a._container=a.panel:getUIByName("Panel_3")
a.img_title=a.panel:getUIByName("Image_title")a.img_title:loadTexture(string.format("%s%s.png",g.resPathConst.
PublicWordSource,"public_word_xilianshuxing"))end function setItem(a,b)a._container:removeAllChildrenWithCleanup(true)local c
=10 local d=150 for e=4,1,-1 do local f=b:getRealWashId(e)if(f and f>0)then local h=b:isOpenRealWashAttr(e)local i=g.
databaseManager.godArmRealwashReader:getRowById(f)local j=ccc3(g.qualityColourConst.getColourByQualityId(i["quality"]))local
k="ffffff"if(h==false)then k="bebebe"end local l=Label:create()l:setColor(j)l:setFontSize(22)l:setAnchorPoint(ccp(0,1))l:
setPositionX(35)a._container:addChild(l)l:setText(i.name)local m=i.des local n=string.format("<tp=1,c=%s,fs=22,>%s@|",k,m)n=
"<>"..n local o,p=g.richTextUtil:hypertextToTable(n)a._descLbl=g.richTextUtil:createRichTextFromTable(o,CCSize(a._container:
getSize().width-d,0),p)a._descLbl:setAnchorPoint(ccp(0,0))a._container:addChild(a._descLbl)c=c+a._descLbl:getTextHeight()+5 l
:setPositionY(c)a._descLbl:setPosition(ccp(d,c))end end c=c+3 a.panel_title:setPositionY(c)local q=10 a.panel:setSize(CCSize(
a.panel:getSize().width,c+a.panel_title:getSize().height))a:setSize(CCSize(a.panel:getSize().width,c+a.panel_title:getSize().
height+q))end _B(_M,"update",706,"createInstance",239)end)_R("game/modules/godArm/component/attr/GodArmInfoItemToRedGoldGift"
,function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_godarm_gold_gift")a:addChild(a.panel)a:setSize(a.panel:getSize())a.panel_title=a.panel:getUIByName("Panel_4")a.
panel_container=a.panel:getUIByName("Panel_container")end _B(_M,"setItem",36)function setDbItem(a,b)if next(b["gold_gift"])==
nil then a.panel:setVisible(false)end data=b["gold_gift"]progress_level=0 a.panel_container:removeAllChildrenWithCleanup(true
)local c=0 local d=100 if data==nil then return end for e=#data,1,-1 do local f=data[e]local h=f[2]local i=ccc3(g.colorConst.
getRGB(g.colorConst.color_52f91e))local j="52f91e"local k=g.databaseManager.herogiftReader:getRowById(h)local l=Label:create(
)l:setColor(i)l:setFontSize(22)l:setAnchorPoint(ccp(0.5,1))a.panel_container:addChild(l)l:setText(k.name)l:setPositionX(43)
local m=k.des or lang("zyl_bag_46")local n=string.format("<tp=1,c=%s,fs=22,>%s@|",j,m)n="<>"..n local o,p=g.richTextUtil:
hypertextToTable(n)a._descLbl=g.richTextUtil:createRichTextFromTable(o,CCSize(a.panel_container:getSize().width-d,0),p)a.
_descLbl:setAnchorPoint(ccp(0,0))a.panel_container:addChild(a._descLbl)c=c+a._descLbl:getTextHeight()+5 l:setPositionY(c)a.
_descLbl:setPosition(ccp(d,c))end c=c+3 a.panel_title:setPositionY(c)local q=10 a.panel:setSize(CCSize(a.panel:getSize().
width,c+a.panel_title:getSize().height))a:setSize(CCSize(a.panel:getSize().width,c+a.panel_title:getSize().height+q))end _B(
_M,"update",706,"createInstance",239)end)_R("game/modules/godArm/component/attr/GodArmInfoItemUnion",function(...)module(...,
_SU"BaseUI",_PS)GodArmJiBanCell=_RM"godArm.component.attr.GodArmJiBanCell"_cellHeight=104 _titleHeight=50 ImageArr={
"publicSource/word/public_word_baowujiban.png","publicSource/word/public_word_zhuangbeijiban.png",
"publicSource/word/public_word_peishijiban.png"}_B(_M,"createInstance",199,"ctor",1013,"init",6414,"setItem",7863,"setDbItem"
,7940)end)_R("game/modules/godArm/component/attr/GodArmInfoItemUpgrade",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",
152,"initLayout",6331)function setItem(a,b)a.item=b Logger.showInfo("getUpgradeAttrList--%s",b:getUpgradeAttrList(b:
getUpgradeLevel()))for c,d in ipairs(b:getUpgradeAttrList(b:getUpgradeLevel()))do local e=g.databaseManager.affixReader:
getName(d[1])a["label_attr"..c]:setText(string.format("%s",d[2]))a["label_name"..c]:setText(string.format("%s:",e))a[
"label_attr"..c]:setPositionX(a["label_name"..c]:getPositionX()+a["label_name"..c]:getSize().width+3)end end function
setDbItem(a,b)for c,d in ipairs(b["upgrade_add"])do local e=g.databaseManager.affixReader:getName(d[1])a["label_attr"..c]:
setText(string.format("%s",d[2]))a["label_name"..c]:setText(string.format("%s:",e))a["label_attr"..c]:setPositionX(a[
"label_name"..c]:getPositionX()+a["label_name"..c]:getSize().width+3)end end _B(_M,"update",706,"createInstance",239)end)_R(
"game/modules/godArm/component/attr/GodArmInfoItemWash",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152)function
initLayout(a)a.panel=g.baseJsonUI:new("UI_godarm_grow_wash_info")a:addChild(a.panel)a:setSize(a.panel:getSize())for b=1,4 do
a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)a["label_name"..b]=a.panel:getUIByName("Label_name"..b)end end
function setItem(a,b)a.item=b local c={}for d,e in ipairs(a.item.dbItem["wash_base"])do if(type(e)=="number")then table.
insert(c,e)elseif(type(e)=="table")then for f,h in ipairs(e)do table.insert(c,h)end end end for i,j in ipairs(c)do local k=g.
databaseManager.affixReader:getName(j)local l=a.item:getTotalWashAttrByKey(j)a["label_attr"..i]:setText(string.format("%s",l)
)a["label_name"..i]:setText(string.format("%s:",k))local nm,vl=a["label_name"..i],a["label_attr"..i]if nm and vl and nm.
getPositionX and nm.getContentSize then local nr=nm:getPositionX()+(1-(nm.getAnchorPoint and nm:getAnchorPoint().x or 0))*nm:
getContentSize().width+6 local vlL=vl:getPositionX()-(vl.getAnchorPoint and vl:getAnchorPoint().x or 0)*vl:getContentSize().
width if vlL<nr then vl:setPositionX(vl:getPositionX()+(nr-vlL))end end end end function setDbItem(a,b)print(
"return base_ids data = ",g.util:tableToString(b["base_ids"]))for c,d in ipairs(b["base_ids"])do local e=g.databaseManager.
affixReader:getName(d[1])a["label_attr"..c]:setText(string.format("%s",d[2]))a["label_name"..c]:setText(string.format("%s:",e
))end end _B(_M,"update",706,"createInstance",239)end)_R("game/modules/godArm/component/attr/GodArmJiBanCell",function(...
)module(...,_SU"BaseUI",_PS)_B(_M,"createInstance",199,"ctor",1013)function init(a)a.panel=g.baseJsonUI:new(
"UI_Tips_ArmJiBanCell")a.img_icon=a.panel:getUIByName("Image_frame")a.lb_title=a.panel:getUIByName("Label_title")a.lb_desc=a.
panel:getUIByName("Label_des")a.lb_name=a.panel:getUIByName("Label_name")a:addChild(a.panel)a:setSize(a.panel:getSize())end
function setData(a,b,c)local d=g.databaseManager.heroUnionReader:getRowById(b)a.lb_title:setText(d.name)local e=d["des"]or""
if d["des_name"]then e=string.gsub(e,"%[name%]",d["des_name"])end a.lb_desc:setText(e)local f=g.databaseManager.heroReader:
getRowById(c)a.lb_name:setText(f.name)a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(f.init_quality)))a:
addItemIcon(c)end _B(_M,"addItemIcon",6118)end)_R("game/modules/godArm/component/attr/GodArmPurpleGoldAttrItemAttr",function(
...)module(...,_SU"BaseUI",_PS)ArmPurpleGoldUtil=_RM"armPurpleGold.ArmPurpleGoldUtil"_B(_M,"ctor",152,"initLayout",3896)
function setData(a,b)local c=a.panel:getSize()a.data=b a.panel:getUIByName("Label_layer_before"):setText(string.format(lang(
"translate_1776"),b["rank"]-1))a.panel:getUIByName("Label_layer_after"):setText(string.format(lang("translate_1776"),b["rank"
]))local d,e=ArmPurpleGoldUtil:getAttr(b.arm,b["rank"]-1,0)local f=ArmPurpleGoldUtil:getAttr(b.arm,b["rank"],0)local h=#f if
h<5 and f[h][1]==9999999 then f[5]=f[h]f[h]=nil end for i=1,5 do local j=f[i]local k=a.panel:getUIByName("Image_jiantou"..i+2
)local l=a.panel:getUIByName("Label_attr_name"..i)local m=a.panel:getUIByName("Label_attr_before"..i)local n=a.panel:
getUIByName("Label_attr_after"..i)if j then local o=j[1]local p=j[2]local q if o==9999999 then q=lang("ui_3583")l:setText("")
m:setText("")n:setText("")k:setVisible(false)else q=g.databaseManager.affixReader:getName(o)end l:setText(q)m:setText(e[o]or
0)n:setText(p)k:setVisible(true)else l:setText("")m:setText("")n:setText("")k:setVisible(false)end end if h<5 then local r=a.
panel:getUIByName("Image_deco3")r:setPositionY(r:getPositionY()-(h-5)*30)local s=a.panel:getUIByName("Image_title1")s:
setPositionY(s:getPositionY()-(h-5)*30)local t=a.panel:getUIByName("Image_deco4")t:setPositionY(t:getPositionY()-(h-5)*30)
local u=a.panel:getUIByName("Label_attr_name5")u:setPositionY(u:getPositionY()-(h-5)*30)local v=a.panel:getUIByName(
"Label_attr_before5")v:setPositionY(v:getPositionY()-(h-5)*30)local w=a.panel:getUIByName("Image_jiantou7")w:setPositionY(w:
getPositionY()-(h-5)*30)local x=a.panel:getUIByName("Label_attr_after5")x:setPositionY(x:getPositionY()-(h-5)*30)end end _B(
_M,"createInstance",239)end)_R("game/modules/godArm/component/attr/GodArmPurpleGoldAttrItemCost",function(...)module(...,_SU
"BaseUI",_PS)_B(_M,"ctor",152,"initLayout",7260)function setData(a,b)local c=a.panel:getSize()a.data=b a.rank=b.rank-1 a.arm=
b.arm local d=a.arm.dbItem["purpleGold_cost1_id"]local e=a.arm.dbItem["purpleGold_cost1_num"]local f=a.arm.dbItem[
"purpleGold_cost2_id"]local h=a.arm.dbItem["purpleGold_cost2_num"]for i=1,8 do local j=a.rank if i==8 then j=j+1 end a[
"_lblLevel"..i]:setText(string.format(lang("translate_2457"),j,i%8))a["_lblItemName"..i]:setText(g.itemFactory:getRecord(d).
name)a["_lblNum"..i]:setText("×"..e[a.rank*8+i])end a["_lblItemName9"]:setText(g.itemFactory:getRecord(f).name)a["_lblNum9"]
:setText("×"..h[a.rank*8+8])end _B(_M,"createInstance",239)end)_R(
"game/modules/godArm/component/attr/GodArmTrayGoldAttrItemCost",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152)
function initLayout(a)a.panel=g.baseJsonUI:new("UI_godarm_trayGold_attr2")a:addChild(a.panel)a:setSize(a.panel:getSize())for
b=1,8 do a["_lblLevel"..b]=a.panel:getUIByName("Label_attr_name"..b)end for c=1,10 do a["_lblItemName"..c]=a.panel:
getUIByName("Label_attr_before"..c)a["_lblNum"..c]=a.panel:getUIByName("Label_attr_after"..c)end end _B(_M,"setData",8146,
"createInstance",239)end)_R("game/modules/godArm/component/attrTranslate/GodArmAttrTranslateChoosePanel",function(...)module(
...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"GodArmChooseItem=_RM
"godArm.component.attrTranslate.GodArmChooseItem"GodArmProxy=_RM"godArm.GodArmProxy"function ctor(a,b,c)super.ctor(a) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.
callback=c["callback"]a.item=c["item"]a.proxy=GodArmProxy:ins()a:initLayout()a:setOutSideClose(true)end function initLayout(a
)a.panel=g.baseJsonUI:new("UI_godarm_grow_godarmchange_bg")a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.
cell_list={}a.listView=ListViewWithBaseCellAdapter:new()a.listView:regUI(a.panel:getUIByName("ListView_show"),nil,195,0,2,535
)a.listView:regCellCreater(a.cellCreater,a)a.listView:resetData(a:getItemList())end function cellCreater(a,b,c)local d=a.
listView:getCellByCellTypeFromPool("GodArmChooseItem")if d==nil then d=GodArmChooseItem:new()d:setCellType("GodArmChooseItem"
)end d.onButtonCallback=function(b)a:onItemButtonTouch(b)end table.insert(a.cell_list,d)return d end _B(_M,"createEventTable"
,2618)function onButtonConfirm(a)if(a.proxy:isCanRealWashSwap(a.item,a.proxy.realwash_toitem_temp,true)==false)then return
end a.proxy.realwash_toitem=a.proxy.realwash_toitem_temp if(a.callback)then a.callback()end a:close()end function
onItemButtonTouch(a,b)for c,d in ipairs(a.cell_list)do d:setSelect(d==b)end a.proxy.realwash_toitem_temp=b.item end function
getItemList(a)local b={}local c=g.mainData.heroFormationData:getAllGodArms()for d,e in pairs(c)do if(e["dbItem"]["quality"]>=
5 and e~=a.item)then table.insert(b,e)end end local f={}local h=g.mainData.bagData:getEquipsByType(9)for i,j in pairs(h)do if
(j["dbItem"]["quality"]>=5 and j~=a.item)then table.insert(f,j)end end table.sort(f,sortArmAndUnion)for k,l in ipairs(f)do
table.insert(b,l)end return b end function sortArmAndUnion(a,b)if(a["dbItem"]["quality"]>b["dbItem"]["quality"])then return
true elseif(a["dbItem"]["quality"]<b["dbItem"]["quality"])then return false elseif(a["upgrade_level"]>b["upgrade_level"])then
return true elseif(a["upgrade_level"]<b["upgrade_level"])then return false elseif(a["dbItem"]["item_class"]>b["dbItem"][
"item_class"])then return true elseif(a["dbItem"]["item_class"]<b["dbItem"]["item_class"])then return false elseif(a["dbItem"
]["id"]>b["dbItem"]["id"])then return true elseif(a["dbItem"]["id"]<b["dbItem"]["id"])then return false end return false end
function getName(a)return g.panelNameConst.godArmAttrTranslateChoosePanel end end)_R(
"game/modules/godArm/component/attrTranslate/GodArmAttrTranslatePanel",function(...)module(...,_SU"BasePanel",_PS)
GodArmRealWashAttrItem=_RM"godArm.component.attrTranslate.GodArmRealWashAttrItem"GodArmProxy=_RM"godArm.GodArmProxy"
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"ARROWEFFECT="common/xilianzhuanhuanTX_jiantou"BAOEFFECT=
"common/xilianzhuanhuanTX_bao"function ctor(a,b,c)super.ctor(a) if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.item=c a.proxy=GodArmProxy:ins()a.proxy.realwash_toitem_temp
=nil a.proxy.realwash_toitem=nil a.is_ban_button=nil a:initLayout()a:setBlackBg(false,255)a:loadEffect()end function dispose(
a)a:unloadEffect()super.dispose(a)end function loadEffect(a)g.assetManager:loadRes(ARROWEFFECT)g.assetManager:loadRes(
BAOEFFECT)g.assetManager:loadRes("common/qianghuajinglianTX")end function unloadEffect(a)g.assetManager:removeRes(ARROWEFFECT
)g.assetManager:removeRes(BAOEFFECT)g.assetManager:removeRes("common/qianghuajinglianTX")end function initLayout(a)a.panel=g.
baseJsonUI:new("UI_godarm_grow_attrchange")a:addWidget(a.panel)a.panel_item1=a.panel:getUIByName("Panel_item1")a.panel_item2=
a.panel:getUIByName("Panel_item2")a.label_name1=a.panel:getUIByName("Label_name1")a.label_name2=a.panel:getUIByName(
"Label_name2")a.image_plus=a.panel:getUIByName("Image_plus")a.label_gold=a.panel:getUIByName("Label_gold")a.image_point1=a.
panel:getUIByName("Image_point1")a.image_point2=a.panel:getUIByName("Image_point2")a.panel_texiao=a.panel:getUIByName(
"Panel_texiao")a.image_fazhen=a.panel:getUIByName("Image_fazhen")a.image_fazhen2=a.panel:getUIByName("Image_fazhen2")a.
image_bg2=a.panel:getUIByName("Image_bg2")a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:
createTabSound())a:initAttrItem()a.label_name2:setText(" ")a:addItemView()a:addRightItemView()a:updateUseGold()end function
initAttrItem(a)for b=1,4 do a["item1_attrItem"..b]=GodArmRealWashAttrItem:new()a.panel:getUIByName("Panel_godarm1_attr"..b):
addChild(a["item1_attrItem"..b])a["item2_attrItem"..b]=GodArmRealWashAttrItem:new()a.panel:getUIByName("Panel_godarm2_attr"..
b):addChild(a["item2_attrItem"..b])a["item2_attrItem"..b]:setVisible(false)end end function createEventTable(a)local b={}b[
"Button_back"]=function()a:close()end b["Panel_plus"]=function()g.moduleManager.open(g.panelNameConst.
godArmAttrTranslateChoosePanel,{callback=function()a:onSelectItem()end,item=a.item})end b["Button_translate"]=function()a:
onButtonTranslate()end return b end function onButtonTranslate(a)if(a.is_ban_button)then return end if(a.proxy:
isCanRealWashSwap(a.item,a.proxy.realwash_toitem,true)==false)then return end if(a.proxy:isRealWashWilldelAttr(a.item,a.proxy
.realwash_toitem))then local b={cancelCb=nil,sureCb=function()a.proxy:sendGodArmRealWashSwap(a.item,a.proxy.realwash_toitem,
function()a:onTranslateOk()end)end,tip1=lang("translate_1088"),tip2=nil,spendNum=0,title=lang("friend_20"),cancelBtnText=
lang("friend_19"),sureBtnText=lang("friend_18")}g.moduleManager.open(g.panelNameConst.spendGoldPanel,b)return end a.proxy:
sendGodArmRealWashSwap(a.item,a.proxy.realwash_toitem,function()a:onTranslateOk()end)end function onTranslateOk(a)a.
is_ban_button=true local b=a.item["realwash_attr_num"]for c=1,4 do local d=a["item1_attrItem"..c]if(c>b)then d:setVisible(
false)else d:setData(a.item,c)d:setVisible(true)end end local e=a.proxy.realwash_toitem["realwash_attr_num"]for f=1,4 do
local g=a["item2_attrItem"..f]if(f>e)then g:setVisible(false)else g:setData(a.proxy.realwash_toitem,f)g:setVisible(true)end
end a:playEffect()end function updateUseGold(a)local b=a.proxy.godArm_realwash_config["realwash_change_use"][1][3]a.
label_gold:setText(b)end function onSelectItem(a)a:addRightItemView()end _B(_M,"createTabSound",533)function
addRightItemView(a)a.panel_item2:removeAllChildren()if(a.proxy.realwash_toitem)then a.label_name2:setText(a.proxy.
realwash_toitem:getNameWithUpgradeLevel())local b=ccc3(g.qualityColourConst.getColourByQualityId(a.proxy.realwash_toitem[
"dbItem"]["quality"]))a.label_name2:setColor(b)local c=BaseItemBigIcon:new()c:setPosition(ccp(50,50))c:setItemInfo(a.proxy.
realwash_toitem)c:setScale(0.5)a.panel_item2:addChild(c)a.image_plus:setVisible(false)local d=a.proxy.realwash_toitem[
"realwash_attr_num"]for e=1,4 do local f=a["item2_attrItem"..e]if(e>d)then f:setVisible(false)else f:setData(a.proxy.
realwash_toitem,e)f:setVisible(true)end end else a.label_name2:setText(" ")a.image_plus:setVisible(true)for h=1,4 do local i=
a["item2_attrItem"..h]i:setVisible(false)end end end function addItemView(a)a.label_name1:setText(a.item:
getNameWithUpgradeLevel())local b=ccc3(g.qualityColourConst.getColourByQualityId(a.item["dbItem"]["quality"]))a.label_name1:
setColor(b)a.armBg=BaseItemBigIcon:new()a.armBg:setPosition(ccp(50,50))a.armBg:setItemInfo(a.item)a.armBg:setScale(0.5)a.
panel_item1:addChild(a.armBg)local c=a.item["realwash_attr_num"]for d=1,4 do local e=a["item1_attrItem"..d]if(d>c)then e:
setVisible(false)else e:setData(a.item,d)e:setVisible(true)end end end function playEffect(a)a.image_point1:setVisible(false)
a.image_point2:setVisible(false)AudioEngine.playEffectByID(509)g.uiEffectUtil:playArmature("xilianzhuanhuanTX_jiantou",nil,
ccp(0,0),2,a.panel_texiao)g.uiEffectUtil:playArmature("xilianzhuanhuanTX_bao",nil,ccp(0,0),36,a.image_fazhen)g.uiEffectUtil:
playArmature("xilianzhuanhuanTX_bao",nil,ccp(0,0),36,a.image_fazhen2)local b=function()AudioEngine.playEffectByID(g.
soundConst.SOUND_LEVELUP_EFFECT)g.uiEffectUtil:playArmature("qianghuajinglianTX","zhuanyi",ccp(0,0),0,a.image_bg2,nil,
function()a.is_ban_button=nil a.image_point1:setVisible(true)a.image_point2:setVisible(true)end)end local c=a.item[
"realwash_attr_num"]for d=1,c do g.uiEffectUtil:playFadeIn(a["item1_attrItem"..d],47,53)end local e=a.proxy.realwash_toitem[
"realwash_attr_num"]for f=1,e do g.uiEffectUtil:playFadeIn(a["item2_attrItem"..f],54,60)end g.uiEffectUtil:delayDoCallback(a,
60,b)end function getName(a)return g.panelNameConst.godArmAttrTranslatePanel end end)_R(
"game/modules/godArm/component/attrTranslate/GodArmChooseItem",function(...)module(...,_SU"BaseListViewCell",_PS)BaseItemIcon
=_RS"itemIcon.BaseItemIcon"GodArmRealWashAttrItem=_RM"godArm.component.attrTranslate.GodArmRealWashAttrItem"GodArmProxy=_RM
"godArm.GodArmProxy"function ctor(a,b)super.ctor(a,b)a:setSize(CCSize(530,195))a.proxy=GodArmProxy:ins()a:init()end function
init(a)local b=g.baseJsonUI:new("UI_godarm_grow_godarmchange_item")a:addChild(b)b:addEvent(a:createEventTable())a.label_name=
b:getUIByName("Label_name")a.label_level=b:getUIByName("Label_level")a.label_upgrade_level=b:getUIByName(
"Label_upgrade_level")a.image_item=b:getUIByName("Image_item")a.image_gou=b:getUIByName("Image_gou")for c=1,4 do local d=b:
getUIByName("Panel_attr"..c)local e=GodArmRealWashAttrItem:new()d:addChild(e)a["attr_item"..c]=e end a:setSelect(false)end
_B(_M,"createEventTable",2656,"createTabSound",533,"onTouch",1483)function setSelect(a,b)a.image_gou:setVisible(b)end
function setData(a,b)a:clearData()a.item=b a.label_name:setText(a.item:getNameWithUpgradeLevel())a.label_level:setText(" ")
local c=a.item:getHeroInfo()if(c)then a.label_upgrade_level:setText(string.format(lang("pet_8"),c:getName()))else a.
label_upgrade_level:setText(" ")end local d,e,f=g.qualityColourConst.getColourByQualityId(a.item["dbItem"]["quality"])a.
label_name:setColor(ccc3(d,e,f))a.label_level:setColor(ccc3(d,e,f))local h=BaseItemIcon:new()h:setTemplateId(a.item["dbItem"]
["id"],100)a.item_icon=h a.image_item:addChild(h)local i=a.item["realwash_attr_num"]for j=1,4 do if(j>i)then a["attr_item"..j
]:setVisible(false)else a["attr_item"..j]:setData(a.item,j)a["attr_item"..j]:setVisible(true)end end a:setSelect(a.proxy.
realwash_toitem_temp==a.item)end function clearData(a)if(a.item_icon)then a.item_icon:removeFromParentAndCleanup(true)a.
item_icon=nil end end _B(_M,"createInstance",239)end)_R("game/modules/godArm/component/attrTranslate/GodArmRealWashAttrItem",
function(...)module(...,_SU"BaseUI",_PS)GodArmProxy=_RM"godArm.GodArmProxy"function ctor(a)a.proxy=GodArmProxy:ins()a:
initLayout()end function initLayout(a)a.panel=g.baseJsonUI:new("UI_godarm_grow_attrchange_attr")a:addChild(a.panel)a.
label_name=a.panel:getUIByName("Label_name")a.label_star=a.panel:getUIByName("Label_star")a.image_star=a.panel:getUIByName(
"Image_star")a.panel_attr=a.panel:getUIByName("Panel_attr_message")a.label_des=a.panel:getUIByName("Label_des")a.image_bg=a.
panel:getUIByName("Image_bg")end function setData(a,b,c)local d=a.proxy.realwash_map[b["origin_quality"]][c]a.is_open=b[
"upgrade_level"]>=d a.wash_id=b:getRealWashId(c)if(a.wash_id)then local e=g.databaseManager.godArmRealwashReader:getRowById(a
.wash_id)a.label_name:setText(e["name"])a.label_star:setText(e["star"])local f=ccc3(g.qualityColourConst.
getColourByQualityId(e["quality"]))a.label_name:setColor(f)a.image_star:setVisible(true)a.panel_attr:setVisible(true)a.
label_des:setVisible(false)if(a.is_open)then g.util:shader(a.image_bg,0,true)else g.util:shader(a.image_bg,1,true)end else a.
panel_attr:setVisible(a.is_open)a.label_name:setText(" ")a.label_star:setText(" ")a.image_star:setVisible(false)a.label_des:
setVisible(not a.is_open)a.label_des:setText(string.format(lang("ui_2075"),d))end end _B(_M,"createInstance",239)end)
