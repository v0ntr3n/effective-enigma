local _P=require("packs.init")local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local
_SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru _R("game/modules/pet/PetBookAttrPanel",
function(...)module(...,_SU"BasePanel",_PS)PetBookData=g.mainData.petBookData PetBookInfoItemAttr=_RM
"pet.component.attr.PetBookInfoItemAttr"PetBookInfoItemGift=_RM"pet.component.attr.PetBookInfoItemGift"_B(_M,"ctor",3268)
function initLayout(a)a.panel=g.baseJsonUI:new("UI_pet_handbook_attr")a:addWidget(a.panel)a.listView=a.panel:getUIByName(
"ListView_attr")end function addDataToUI(a)local b=PetBookData.attrMap for c,d in pairs(b)do local e=a:createItem(c,d)a.listView:pushBackCustomItem(
e)end end function addDataToUI(a)a:removeItem()a.petBookInfoItemAttr=PetBookInfoItemAttr:new()a.petBookInfoItemAttr:setData()
a.listView:pushBackCustomItem(a.petBookInfoItemAttr)a.petBookInfoItemGift=PetBookInfoItemGift:new()a.petBookInfoItemGift:setData()
a.listView:pushBackCustomItem(a.petBookInfoItemGift)end _B(_M,"removeItem",1305)function getName(a)return g.panelNameConst.petBookAttrPanel
end end)_R("game/modules/pet/PetBookComp",function(...)module(...,_SU"BaseUI",_PS)ListViewUnfixedWidthDto=_RS
"ListViewUnfixedWidthDto"ListViewUnfixedWidthAdapter=_RU
"listViewAdapter.listViewUnfixedWidthAdapter.ListViewUnfixedWidthAdapter"PetBookItem=_RM"pet.component.PetBookItem"
PetBookEmptyItem=_RM"pet.component.PetBookEmptyItem"PetBookData=g.mainData.petBookData _B(_M,"ctor",3754)function
initLayout(a)a.panel=g.baseJsonUI:new("UI_pet_handbook_comp")a:addChild(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(
a:createTabSound())a.bookLV=a.panel:getUIByName("ListView_book")a.resetTimesLab=a.panel:getUIByName("Label_reset_times")
a.left=a.panel:getUIByName("Image_left")a.right=a.panel:getUIByName("Image_right")a.label_all_star=a.panel:getUIByName(
"Label_all_star")end function init(a)local b=30 local c=50 local d=150 a.bookLVA=ListViewUnfixedWidthAdapter:new()a.bookLVA:regUI(
a.bookLV,nil,0,1)a.bookLVA:regCellCreater(a.unfixedCellCreater,a)local e=function(b,c)if c==SCROLLVIEW_EVENT_SCROLL_END
then if a.bookLVA:getPercent()<1 then a.left:setVisible(false)a.right:setVisible(true)elseif a.bookLVA:getPercent()>99
then a.left:setVisible(true)a.right:setVisible(false)else a.left:setVisible(true)a.right:setVisible(true)end end end a.bookLVA:regScorllViewEventCb(
e)local f={}for g,h in ipairs(PetBookData._suitData)do local i=ListViewUnfixedWidthDto:new()local j=#h.pet_tid i:setData(
h)i:setCellWidth((j-1)*b+d*j+c*2)table.insert(f,i)end local k=ListViewUnfixedWidthDto:new()k:setData({})k:setCellWidth(
444)table.insert(f,k)a.bookLVA:resetData(f)a.datalist=f a:refreshResetTimes()end function unfixedCellCreater(a,b,c)local
d if c._data.id then d=1 else d=2 end local e=a.bookLVA:getCellByCellTypeFromPool("type_"..d)if e~=nil then return e end
if d==1 then e=PetBookItem:new()else e=PetBookEmptyItem:new()end e:setCellType("type_"..d)return e end _B(_M,
"createEventTable",2598,"createTabSound",1314)function onButtonAttr(a)g.moduleManager.open(g.panelNameConst.petBookAttrPanel)
end _B(_M,"createInstance",239,"dispose",2807)function regNote(a)regNotification(g.noteConst.PETBOOK_STARUP,a.onStarUp,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)regNotification(g.noteConst.PETBOOK_REFRESH_RESET_TIMES,a.refreshResetTimes,
a)end function removeNote(a)removeNotification(g.noteConst.PETBOOK_STARUP,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,
a)removeNotification(g.noteConst.PETBOOK_REFRESH_RESET_TIMES,a)end function onStarUp(a,b)local c=30 local d=50 local e=
150 local f=ListViewUnfixedWidthDto:new()local g=PetBookData._suitData[b.data]local h=#g.pet_tid f:setData(g)f:setCellWidth((
h-1)*c+e*h+d*2)a.bookLVA:changeDataAtIndex(b.data,f)a:refreshResetTimes()a:setAllStar()end function setAllStar(a)local b
=0 a.label_all_star:setText(b)if not PetBookData._suitData then return end for c,d in ipairs(PetBookData._suitData)do b=
b+d.star end a.label_all_star:setText(b)end _B(_M,"bagUpdate",2726)function refreshResetTimes(a)local b=g.mainData.userdata.currentConfig[
"pet_book_reset_times"]a.resetTimesLab:setText(string.format("%d/%d",b-PetBookData._resetCount,b))end end)_R(
"game/modules/pet/PetBookResetPanel",function(...)module(...,_SU"BasePanel",_PS)DecomposeGainItemCell=_RM
"decompose.getRewardTip.DecomposeGainItemCell"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"PetBookUtil=
_RM"pet.PetBookUtil"PetBookData=g.mainData.petBookData _B(_M,"ctor",2789)function init(a)a.panel=g.baseJsonUI:new(
"UI_pet_handbook_reset")a.listview=a.panel:getUIByName("ListView_reset")a.costLab=a.panel:getUIByName("Label_cost")a.cancelBtn
=a.panel:getUIByName("Button_cancel")a.confirmBtn=a.panel:getUIByName("Button_confirm")a:addWidget(a.panel)a.cancelBtn:enableTitleStroke(
ccc3(0x5c,0x33,0x20),1,true)a.confirmBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a:setOutSideClose(true)a._listViewAdapter
=ListViewWithBaseCellAdapter:new()a.listview:setDirection(1)a._listViewAdapter:regUI(a.listview,DecomposeGainItemCell,
130,0,4,110,20)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:setDataToUI()end
function setDataToUI(a)local b=a.initData local c=g.databaseManager.petBookReader:getRowById(b.id)a.costLab:setText(c.reset_cost[
1][3])local d=PetBookUtil.getAllStarRes(b.id,b.star)a.resList=d a._listViewAdapter:resetData(d)end _B(_M,
"setListViewPos",6295)function createTabEvent(a)local b={}b["Button_cancel"]=function()a:close()end b["Button_confirm"]=
function()PetBookData:sendResetStar(a.initData,a.resList)end return b end _B(_M,"createTabSound",3342,"dispose",2)
function getName(a)return g.panelNameConst.petBookResetPanel end end)_R("game/modules/pet/PetBookStarPreviewPanel",
function(...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
PetBookStarPreviewItem=_RM"pet.component.PetBookStarPreviewItem"_B(_M,"ctor",2790)function initPanel(a)a.panel=g.baseJsonUI:new(
"UI_pet_handbook_starPreview_panel")a:addWidget(a.panel)a:initComp()a:setOutSideClose(true,false)end function initComp(a)
local b=a.panel:getUIByName("ListView_starPreview")b:setDirection(1)b:setTouchEnabled(true)b:setBounceEnabled(true)a.starPreviewLVA
=ListViewWithBaseCellAdapter:new()a.starPreviewLVA:regUI(b,PetBookStarPreviewItem,40,5,1,760,0)local c=g.databaseManager.petBookReader:getRowById(
a.initData)a.starPreviewLVA:resetData(c.pet_star_consume)end function getName(a)return g.panelNameConst.petBookStarPreviewPanel
end _B(_M,"clear",2257)end)_R("game/modules/pet/PetBookStarUpPanel",function(...)module(...,_SU"BasePanel",_PS)
BaseItemIcon=_RS"itemIcon.BaseItemIcon"PetBookData=g.mainData.petBookData PetAdvanceStarView=_RM
"pet.component.PetAdvanceStarView"_B(_M,"ctor",2503)function init(a)a.panel=g.baseJsonUI:new(
"UI_pet_handbook_starUp_panel")a:addWidget(a.panel)a:initPanel()a:setData(a.initData)a:setOutSideClose(true)a:regNote()
end _B(_M,"initPanel",8322)function setData(a,b)local c=clone(b.attrMap,true)local d=g.databaseManager.petBookReader:getRowById(
b.id)local e=g.databaseManager.petBookStarReader:getRowById(d.pet_star_consume[b.star+1])PetBookData:_addAttrs(e[
"star_suit_attr"],c)a.suitNameLab:setText(d.name)a.star1:setStarNum(b.star)a.star2:setStarNum(b.star+1)local f=g.databaseManager.affixReader
local h=PetBookData:createShowTable(c)for i=1,4 do local j=a.attrUI[i]if h[i]then local k=h[i][1]j.bg:setVisible(true)j.attr:setText(
f:getShowValue(k,b.attrMap[k]or 0))j.attrNext:setText(f:getShowValue(k,h[i][2]))j.name:setText(f:getName(k))else j.bg:setVisible(
false)end end a:refreshCostItem()local l=0 for m,n in ipairs(PetBookData._suitData)do l=l+n.star end local o=PetBookData:getUnlockGift(
l+1)if o then a.giftData=o a.giftImg:setVisible(true)a.giftName:setText(o.name)a.giftDes:setText(o.des)else a.giftImg:setVisible(
false)end local p=g.mainData.heroFormationData:getAllOrangePetStarLevelSum()a.allFormationStarNum:setText(string.format(
"%d/%d",p,e.formation_total_star_num))if p<e.formation_total_star_num then color=ccc3(0xff,0x00,0x00)else color=ccc3(
0x00,0xff,0x00)end a.allFormationStarNum:setColor(color)end function refreshCostItem(a)local b=a.initData local c=g.databaseManager.petBookReader:getRowById(
b.id)local d=g.databaseManager.petBookStarReader:getRowById(c.pet_star_consume[b.star+1])local e=d.star_cost for f=1,4
do local h=a.costUI[f]if e[f]then h.frame:setVisible(true)h.icon:setTemplateId(e[f][1],g.itemIconSizeTypeConst.ITEM_ICON_TYPE_77)
local i=PetBookData:getAvailableNum(e[f][1])local j if i<e[f][2]then j=ccc3(0xff,0x00,0x00)else j=ccc3(0xff,0xff,0xff)
end h.num:setText(string.format("%d/%d",i,e[f][2]))h.num:setColor(j)h.plus:setVisible(i<1)else h.frame:setVisible(false)
end end end _B(_M,"onStarUp",613)function createTabEvent(a)local b={}b["Button_starUp"]=function()PetBookData:starUp(a.initData,
a.giftData)end for c=1,4 do b["Image_frame"..c]=function()a:onTouchCostSlot(c)end end return b end _B(_M,
"createTabSound",4390)function onTouchCostSlot(a,b)local c=a.initData local d=g.databaseManager.petBookReader:getRowById(
c.id)local e=g.databaseManager.petBookStarReader:getRowById(d.pet_star_consume[c.star+1])local f=e.star_cost[b][1]g.moduleManager.open(
g.panelNameConst.bagGuidePanel,{type="item",data=f})end function regNote(a)regNotification(g.noteConst.PETBOOK_STARUP,a.onStarUp,
a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.refreshCostItem,a)end _B(_M,"removeNote",2385)function getName(a)return
g.panelNameConst.petBookStarUpPanel end _B(_M,"clear",3033)end)_R("game/modules/pet/PetBookStarUpSuccessPanel",function(
...)module(...,_SM"pet.component.PetAdvanceOkPanel",_PS)PetBookData=g.mainData.petBookData _B(_M,"parseArgs",2760)
function updateValue(a)a.star1:setStarNum(a.data.star-1)a.star2:setStarNum(a.data.star)a.panel_gift:setVisible(false)
local b=g.databaseManager.petBookReader:getRowById(a.data.id)local c=g.databaseManager.petBookStarReader:getRowById(b.pet_star_consume[
a.data.star]).star_suit_attr local d={}for e,f in ipairs(c)do d[f[1]]=f[2]end local h=a.data.attrMap local i={}for j,k
in pairs(h)do table.insert(i,{j,k})end a.attr_add={}for l=1,4 do local m=a[string.format("label_attrName%s",l)]local n=a[
string.format("label_attrBefore%s",l)]local o=a[string.format("label_attrAfter%s",l)]local p=a[string.format(
"label_num%s",l)]local q=a[string.format("image_point%s",l)]local r=a[string.format("image_add%s",l)]local s=i[l]if(s)
then local t=s[1]local u,v=s[2]-(d[t]or 0),s[2]local w=g.databaseManager.affixReader:getName(t)m:setText(w)n:setText(u)o:setText(
v)p:setText(0)a.attr_add[l]=v-u else m:setVisible(false)n:setVisible(false)o:setVisible(false)p:setVisible(false)q:setVisible(
false)r:setVisible(false)end end end function _creatImage(a)local b=Layout:create()local c=20 local d=40 local e=152
local f=470 local h=g.databaseManager.petBookReader:getRowById(a.data.id)local i=#h["pet_tid"]local j=(i-1)*c+e*i local
k=-j/2 for l,m in ipairs(h["pet_tid"])do local n=g.databaseManager.petInfoReader:getRowById(m)local o=a:createCell(n)
table.insert(a.bookCells,o)o:setPositionX(k)o:setPositionY(-50)b:addChild(o)k=k+e+c o:getUIByName("Image_jihuo"):setVisible(
false)end return b end function createCell(a,b)local c=g.baseJsonUI:new("UI_pet_handbook_imageCell")c:getUIByName(
"Label_name"):setText(b["name"])c:getUIByName("Image_icon"):loadTexture(string.format("gameImage/icon/%s.png",b[
"book_icon"]))return c end function getName(a)return g.panelNameConst.petBookStarUpSuccessPanel end _B(_M,"clear",221,
"close",1887)end)_R("game/modules/pet/PetBookUnlockGiftPanel",function(...)module(...,_SU"BasePanel",_PS)UIEffectUtil=
require"ui.UIEffectUtil"TITLE_FLASH_1="jinjiechenggong_hengfuguangTX_1"TITLE_FLASH_2="jinjiechenggong_hengfuguangTX_2"_B(
_M,"ctor",3961)function initPanel(a)a.panel=g.baseJsonUI:new"UI_pet_handbook_unlockGift"a:addWidget(a.panel)local b=a.panel:getUIByName
"Label_name"local c=a.panel:getUIByName"Label_des"local d=a.panel:getUIByName"Image_title"local e=g.databaseManager.herogiftReader:getRowById(
a.initData)b:setText(e.name)c:setText(e.des)UIEffectUtil:playArmature(TITLE_FLASH_1,nil,ccp(0,0),10,d)UIEffectUtil:playArmature(
TITLE_FLASH_1,nil,ccp(0,0),10,d)local f=function()a:setOutSideClose(true,true)end f()end function getName(a)return g.panelNameConst.petBookUnlockGiftPanel
end _B(_M,"loadRes",3670,"removeRes",3673,"clear",995)end)_R("game/modules/pet/PetBookUtil",function(...)module(...,
seeall("lib.Class"),_PS)function getAllStarRes(a,b)local c=g.databaseManager.petBookReader:getRowById(a).pet_star_consume
local d={}local e={}for f=1,b do for h,i in ipairs(g.databaseManager.petBookStarReader:getRowById(c[f]).star_cost)do if
e[i[1]]then e[i[1]]=e[i[1]]+i[2]else e[i[1]]=i[2]end end end for j,k in pairs(e)do table.insert(d,{4,j,k})end function
sort(a,b)return a[2]>b[2]end table.sort(d,sort)return d end end)_R("game/modules/pet/PetMainPanel",function(...)module(
...,_SU"BasePanel",_PS)PetInfoUIAdapter=_RM"pet.component.PetInfoUIAdapter"PetStrengthUIAdapter=_RM
"pet.component.PetStrengthUIAdapter"PetAdvanceUIAdapter=_RM"pet.component.PetAdvanceUIAdapter"PetGuideUIAdapter=_RM
"pet.component.PetGuideUIAdapter"ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"PetArmatureView=_RM
"pet.component.PetArmatureView"FormationProxy=_RM"formation.FormationProxy"PetProxy=_RM"pet.PetProxy"FormationUtil=_RM
"heroFormation.FormationUtil"TabButtonList=require"ui.TabButtonList"CircularQueue=require"lib.CircularQueue"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"FormationTipUtil=_RM"heroFormation.FormationTipUtil"UIEffectUtil=require
"ui.UIEffectUtil"armGoldProxy=_RM("armGold.ArmGoldProxy"):ins()armDarkGoldProxy=_RM("armDarkGold.ArmDarkGoldProxy"):ins()
armPurpleGoldProxy=_RM("armPurpleGold.ArmPurpleGoldProxy"):ins()ArmColorGoldProxy=_RM("armColorGold.ArmColorGoldProxy"):ins()
ArmTrayGoldProxy=_RM("armTrayGold.ArmTrayGoldProxy"):ins()AwakeGildGoldProxy=_RM"armGildGold.AwakeGildGoldProxy"
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"PAGE_INFO=1 PAGE_STRENGTH=2 PAGE_ADVANCE=3 PAGE_GUIDE=4
TYPE_DEFAULT=0 TYPE_FORMATION=1 adapterMap={}adapterMap[PAGE_INFO]=PetInfoUIAdapter adapterMap[PAGE_STRENGTH]=
PetStrengthUIAdapter adapterMap[PAGE_ADVANCE]=PetAdvanceUIAdapter adapterMap[PAGE_GUIDE]=PetGuideUIAdapter
resourcesUIMap={}resourcesUIMap[PAGE_INFO]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
resourcesUIMap[PAGE_STRENGTH]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[
PAGE_ADVANCE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_GUIDE]={g.priceTypeConst.FC,
g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}function ctor(a,b,c)super.ctor(a,b,c)if type(c)~="table"then if a.abortCtor
then a:abortCtor()else a._closedDuringCtor=true end return end a._resourcesUI=nil a.isShowBreak=false a.adapterInsMap={}
a.item=c.item a.page=c.page or PAGE_INFO a.type=c.type or TYPE_DEFAULT a.is_other_view=c.is_other_view or false a:initQueue(
c.itemList)a.formationProxy=FormationProxy:ins()a.petProxy=PetProxy:ins()a:dataReady()end _B(_M,"dataReady",3664)
function initLayout(a)a.panel=g.baseJsonUI:new"UI_petDetail_main"a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_name=a.panel:getUIByName"Label_name"a.label_pinji=a.panel:getUIByName
"Label_pinji"a.label_equip=a.panel:getUIByName"Label_equip"a.button_change=a.panel:getUIByName"Button_change"a.button_takeOff
=a.panel:getUIByName"Button_takeOff"a.panel_pet=a.panel:getUIByName"Panel_pet"a.image_level_redpoint=a.panel:getUIByName
"Image_level_redpoint"a.image_jinjie_redpoint=a.panel:getUIByName"Image_jinjie_redpoint"a.image_break_redpoint=a.panel:getUIByName
"Image_break_redpoint"a.panel_star=a.panel:getUIByName"Panel_star"a.image_change_redpoint=a.panel:getUIByName
"Image_change_redpoint"a.petBookBtn=a.panel:getUIByName"Button_petBook"a.breakBtn=a.panel:getUIByName"Button_break"a.goldBtn
=a.panel:getUIByName"Button_gold"a.goldRedP=a.panel:getUIByName"Image_gold_redpoint"a.darkGoldBtn=a.panel:getUIByName
"Button_darkGold"a.darkGoldRedP=a.panel:getUIByName"Image_darkGold_redpoint"a.petArmatrueView=PetArmatureView:new()a.panel_pet:addChild(
a.petArmatrueView)a._effect_util=ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel)a._star=PetAdvanceStarView:new()
a._star:regUI(a.panel_star,260)a._star:setStarNum(a.item.progress_level)a._button_purple=a.panel:getUIByName
"Button_purpleGold"a._purpleGoldRedP=a.panel:getUIByName"Image_purpleGold_redpoint"a._button_colorGold=a.panel:getUIByName
"Button_colorGold"a._colorGoldRedP=a.panel:getUIByName"Image_colorGold_redpoint"a._button_trayGold=a.panel:getUIByName
"Button_trayGold"a._trayGoldRedP=a.panel:getUIByName"Image_trayGold_redpoint"a._button_gildGold=a.panel:getUIByName
"Button_gildGold"a._gildGoldRedP=a.panel:getUIByName"Image_gildGold_redpoint"if a.queue==nil then a.panel:getUIByName
"Button_left":setVisible(false)a.panel:getUIByName"Button_right":setVisible(false)end end _B(_M,"initQueue",3950,
"touchChangePet",3156)function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_change
=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_takeOff=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_petBook=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_left=g.soundConst.SOUND_CHANGE_PAGE_BTN b.Button_right=g.soundConst.SOUND_CHANGE_PAGE_BTN b.Button_break=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_gold=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_darkGold=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_purpleGold
=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_colorGold=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_trayGold=g.soundConst.SOUND_UI_NORMAL_CLICK
return b end function createEventTable(a)local b={}b.Button_back=function()a:close()end b.Button_change=function()a:onButtonChange()
end b.Button_takeOff=function()a:onButtonTakeOff()end b.Button_petBook=function()a:onButtonPetBook()end b.Button_left=
function()a:leftHandler()end b.Button_right=function()a:rightHandler()end b.Button_break=function()g.moduleManager.open(
g.panelNameConst.petBreakPanel,a.item)end b.Button_gold=function()local b=function(...)a:setItem()a.uiAdapter:update(a.item)
end g.moduleManager.open(g.panelNameConst.petGoldPanel,{a.item,b})end b.Button_darkGold=function()local b=function(...)a:setItem()
a.uiAdapter:update(a.item)end g.moduleManager.open(g.panelNameConst.petDarkGoldPanel,{a.item,b})end b.Button_purpleGold=
function()a:onButtonPurpl()end b.Button_colorGold=function()a:onButtonColorGold()end b.Button_trayGold=function()a:onButtonTrayGold()
end b.Button_gildGold=function()a:onButtonGildGold()end return b end function addNoter(a)regNotification(g.noteConst.HERO_REMOVE_ARMING_OK,
a.close,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)regNotification(g.noteConst.PET_BREAK_OK,a.onBreak,a)
end function removeNoter(a)removeNotification(g.noteConst.HERO_REMOVE_ARMING_OK,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,
a)removeNotification(g.noteConst.PET_BREAK_OK,a)end _B(_M,"bagUpdate",7230)function onBreak(a,b)a.item=b.data a:setItem()
a.uiAdapter:update(a.item)end _B(_M,"leftHandler",2960,"rightHandler",2958)function onButtonChange(a)if a.type==
TYPE_FORMATION then local b,c=FormationUtil:getToFitArms(a.item.type)local d=a.item.formationPos local e={d,b,c,a.item,
type=a.item.type}if#b>0 or#c>1 then g.moduleManager.open(g.panelNameConst.armSelect,e)a:closeHandler()else g.alertSuspend:showAlert(
lang"pet_7")end end end _B(_M,"onButtonTakeOff",2132,"onButtonPetBook",2098)function onButtonPurpl(a)if a.item.dbItem.quality
<g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then g.alertSuspend:showAlert(lang"translate_3010")return end local b=
function(...)a:setItem()a.uiAdapter:update(a.item)end if a.item.route>0 then g.moduleManager.open(g.panelNameConst.petPurpleGoldPanel,{
a.item,b})else g.moduleManager.open(g.panelNameConst.petPurpleGoldRoutePanel,{a.item,b})end end function
onButtonColorGold(a)local b=function(...)a:setItem()a.uiAdapter:update(a.item)end if ArmColorGoldProxy:ins():isPetCanEnterColorGold(
a.item,true)then g.moduleManager.open(g.panelNameConst.petColorGoldPanel,{a.item,b})end end function onButtonTrayGold(a)
local b=function(...)a:setItem()a.uiAdapter:update(a.item)end if ArmTrayGoldProxy:ins():isPetCanEnterTrayGold(a.item,
true)then g.moduleManager.open(g.panelNameConst.petTrayGoldPanel,{a.item,b})end end function onButtonGildGold(a)local b=
function(...)a:setItem()a.uiAdapter:update(a.item)end if AwakeGildGoldProxy:ins():isPetCanEnterGildGold(a.item,true)then
g.moduleManager.open(g.panelNameConst.petGildGoldPanel,{a.item,b})end end function setItem(a)if a.type==TYPE_DEFAULT
then a.button_change:setVisible(false)a.button_takeOff:setVisible(false)else a.button_change:setVisible(true)a.button_takeOff:setVisible(
true)end a.label_name:setText(a.item.dbItem.name)local b=ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem.quality))
a.label_name:setColor(b)a.label_pinji:setText(a.item.dbItem.item_class)local c=a.item:getHeroInfo()if c then a.label_equip:setText(
string.format(lang"pet_8",c:getName()))else a.label_equip:setText" "end if a.is_other_view then a.label_equip:setText" "
end if not a.is_other_view and g.mainData.userdata.level>=g.databaseManager.currentConfigReader:getConfig().pet_break_level
and a.item.dbItem.quality>=5 then a.isShowBreak=true a.breakBtn:setVisible(true)else a.isShowBreak=false a.breakBtn:setVisible(
false)end a:addPetView()a:updateRedPoint()a:updateChangeRedPoint()a:updatePetAdvanceStarView()end _B(_M,"setPage",2913,
"initTabButtons",7975,"_tabBtnsHandler",1503)function setTabBtnListVisible(a)a.tabButtons:resetBtnVisible()local b={}if
a.type==TYPE_DEFAULT then end if a.is_other_view then b[PAGE_STRENGTH]=true b[PAGE_ADVANCE]=true b[PAGE_GUIDE]=true end
if next(b)then a.tabButtons:setBtnVisible(b)end end _B(_M,"showUIAdapter",5010)function getUIAdapter(a,b)local c=a.adapterInsMap[
b]if c==nil then local d=adapterMap[b]c=d:new()a.adapterInsMap[b]=c a.panel:addChild(c.panel)c.is_other_view=a.is_other_view
c:setItem(a.item)c.petMainPanel=a else c:update(a.item)end c.panel:setVisible(true)return c end _B(_M,"addResourceUI",
4511)function addPetView(a)if a.item.dbItem.lh_id then a.petArmatrueView:addLihui(a.item.dbItem.lh_id)else a.petArmatrueView:addArmature(
a.item.dbItem.motion_id)end end function updateRedPoint(a)a.image_level_redpoint:setVisible(false)a.image_jinjie_redpoint:setVisible(
false)local b=a.petProxy:isPetCanLevelUp(a.item)local c=a.petProxy:isPetCanProgress(a.item)a.image_level_redpoint:setVisible(
b)a.image_jinjie_redpoint:setVisible(c)if a.isShowBreak then a.image_break_redpoint:setVisible(false)local d=a.petProxy:isPetCanBreak(
a.item)a.image_break_redpoint:setVisible(d)end if a.item.dbItem.gold_open==1 then a.goldBtn:setVisible(true)if
armGoldProxy:isPetCanToGold(a.item)then a.goldRedP:setVisible(true)else a.goldRedP:setVisible(false)end else a.goldBtn:setVisible(
false)end if a.item:isCanUpDarkGold()then a.darkGoldBtn:setVisible(true)if armDarkGoldProxy:isPetCanToDarkGold(a.item)
then a.darkGoldRedP:setVisible(true)else a.darkGoldRedP:setVisible(false)end else a.darkGoldBtn:setVisible(false)end if
a.item:isCanUpPurpleGold()then a._button_purple:setVisible(true)if armPurpleGoldProxy:isPetCanToPurpleGold(a.item)then a._purpleGoldRedP:setVisible(
true)else a._purpleGoldRedP:setVisible(false)end else a._button_purple:setVisible(false)end if a.item:isCanUpColorGold()
then a._button_colorGold:setVisible(true)if ArmColorGoldProxy:isPetCanToColorGold(a.item)or ArmColorGoldProxy:isGiftRedPoint(
a.item)then a._colorGoldRedP:setVisible(true)else a._colorGoldRedP:setVisible(false)end else a._button_colorGold:setVisible(
false)end if a.item:isCanUpTrayGold()then a._button_trayGold:setVisible(true)if ArmTrayGoldProxy:isPetCanToTrayGold(a.item)
or ArmTrayGoldProxy:isGiftRedPoint(a.item)then a._trayGoldRedP:setVisible(true)else a._trayGoldRedP:setVisible(false)end
else a._button_trayGold:setVisible(false)end if a.item:isCanUpGildGold()then a._button_gildGold:setVisible(true)if
AwakeGildGoldProxy:isPetCanToGildGold(a.item)or AwakeGildGoldProxy:isGiftRedPoint(a.item)then a._gildGoldRedP:setVisible(
true)else a._gildGoldRedP:setVisible(false)end else a._button_gildGold:setVisible(false)end end function
updateChangeRedPoint(a)local b=false if a.type==TYPE_FORMATION then b=FormationUtil:isHaveBetterArm(a.item.type,a.item,a.item:getHeroInfo())
end a.image_change_redpoint:setVisible(b)end _B(_M,"onLevelUp",2785,"playLvUpEffect",774,"updatePetAdvanceStarView",1068)
function getName(a)return g.panelNameConst.petMainPanel end _B(_M,"closeHandler",143)function backPanel(a)super.backPanel(
a)a:setItem()a.uiAdapter:update(a.item)end function clear(a)a.petArmatrueView:dispose()a._star:dispose()a:removeNoter()a:removeRes()
if a._resourcesUI then a._resourcesUI:dispose()a._resourcesUI=nil end a.currentAdapterClass=nil a.uiAdapter=nil for b,c
in pairs(a.adapterInsMap)do c:dispose()end a.adapterInsMap=nil if a._effect_util then a._effect_util:dispose()a._effect_util
=nil end end function loadRes(a)g.assetManager:loadRes"common/wujiangshengji_shengji_down"g.assetManager:loadRes
"common/wujiangshengji_shengji_up"g.assetManager:loadRes"common/wjlihuisjTX_renwu"end function removeRes(a)g.assetManager:removeRes
"common/wujiangshengji_shengji_down"g.assetManager:removeRes"common/wujiangshengji_shengji_up"g.assetManager:removeRes
"common/wjlihuisjTX_renwu"end end)_R("game/modules/pet/PetProxy",function(...)module(...,_SC"BaseProxy",_PS)ItemFactory=
_RS("item.ItemFactory"):ins()_B(_M,"ins",951)function ctor(a)super.ctor(a)a:initConfig()a.expItemList=g.databaseManager.currentConfigReader:getConfig()[
"pet_level_up_use"]end function initConfig(a)local b=g.databaseManager.currentConfigReader:getConfig()a.upgrade_limit={}
a.upgrade_limit[5]=b["pet_upgrade_limit1"]a.upgrade_limit[6]=b["pet_upgrade_limit2"]end function reinforcePet(a,b,c,d)
local e=function(c,e)a:onReinforcePet(c,e,b,d)end g.network:sendMsg(g.netConst.CS_FORGE_REINFORCE_PET,e,{b.id,c})end
function onReinforcePet(a,b,c,d,e)local f=b["exp"]local h=b["newlv"]d:setReinforceLevel(h,f)if e then e(b)end
sendNotification(g.noteConst.PET_REINFORCE_OK,d)end function upgradePet(a,b,c,d)local e=function(e,f)a:onUpgradePet(e,f,
b,c,d)end g.network:sendMsg(g.netConst.CS_FORGE_UPGRADE_PET,e,{b.id})end function onUpgradePet(a,b,c,d,e,f)local h,i,j=d:getReinforceExp()
d:setProgressLevel(b)g.spendManager:spendByInfo(g.priceTypeConst.COPPER,f)if e then e(b)end sendNotification(g.noteConst.PET_PROGRESS_OK,
d)end function sendBreakPet(a,b,c)g.network:sendMsg(g.netConst.CS_FORGE_BREAK_PET,function(d,e)a:onSendBreakPet(d,e,b,c)
end,{b.id})end function onSendBreakPet(a,b,c,d,e)local f=d.dbItem["break_level"]local h=d.break_level local i=d.dbItem[
"after_id"]if h+1==f and i then d:breakRed(i)else d:setBreakLevel(h+1)end g.mainData.heroFormationData:setAttrPetGiftAddAllCalculateFlag()
if e then if h+1==f and i then e(i)else e()end end sendNotification(g.noteConst.PET_BREAK_OK,d)end _B(_M,
"isPetCanLevelUp",7351)function isPetCanProgress(a,b,c)if(b.progress_level>=b:getProgressMax())then if(c)then g.alertSuspend:showAlert(
lang("pet_9"))end return false end if b.reinforce_level<b["dbItem"]["progress_need_level"][b.progress_level]then if(c)
then g.alertSuspend:showAlert(lang("pet_10"))end return false end local d=b.dbItem local e=b.progress_level if d[
"progress_use_copper"][e]>g.mainData.userdata.copper then if(c)then g.alertSuspend:showAlert(lang("pet_11"))end return
false end local f,h=d["progress_use_item"][e][1],d["progress_use_item"][e][2]local i,j=d["progress_use_item_num"][e][1],
d["progress_use_item_num"][e][2]local k=g.mainData.bagData:getNumByTempId(f)local l=a:getPetItemMaterialNum(h,b)local m=
i<=k and j<=l if(c)and not m then g.alertSuspend:showAlert(lang("pet_12"))end return m end function isPetCanBreak(a,b,c)
local d=b:getBreakMax()if not d then if(c)then g.alertSuspend:showAlert(lang("translate_1583"))end return false end
local e=b.break_level+1 if(b.break_level>=d)then if(c)then g.alertSuspend:showAlert(lang("translate_1584"))end return
false end local f=true local h=b.dbItem.break_cost1[e]local i,j=h[1],h[2]local k=g.mainData.bagData:getNumByTempId(i)if
k<j then f=false end local l=b.dbItem.break_cost2[e]local m,n=l[1],l[2]local o=a:getPetItemMaterialNum(m,b)if o<n then f
=false end if not f then if(c)then g.alertSuspend:showAlert(lang("translate_1585"))end return false end if a.upgrade_limit[
b.dbItem.quality]then local p=a.upgrade_limit[b.dbItem.quality][e]if(b["reinforce_level"]<p[1]or b["progress_level"]<p[2])
then if c then g.alertSuspend:showAlert(string.format(lang("translate_1586"),p[1],p[2]))end return end end return true
end _B(_M,"getPetItemMaterialNum",7253)end)_R("game/modules/pet/component/PetAdvanceOkPanel",function(...)module(...,_SM
"uiModule.BaseUpgradeOkPanel",_PS)PetArmatureView=_RM"pet.component.PetArmatureView"PetAdvanceStarView=_RM
"pet.component.PetAdvanceStarView"function initLayout(a)a:_initCommonProgressWidgets("UI_petDetail_progressItem")a.pl_star2
=a.panel:getUIByName("Panel_star2")a.pl_star1=a.panel:getUIByName("Panel_star1")a.img_pointBig=a.panel:getUIByName(
"Image_pointBig")a.pl_star1_out=a.panel:getUIByName("Panel_panelStar1_out")a.title:loadTexture(string.format("%s%s.png",
g.resPathConst.PublicSource,"word/public_word_shengxingchenggong"))a.star1=PetAdvanceStarView:new()a.star2=
PetAdvanceStarView:new()a.star1:regUI(a.pl_star2,200)a.star2:regUI(a.pl_star1,200)end function updateValue(a)local b=a.item[
"progress_level"]a.star1:setStarNum(b-1)a.star2:setStarNum(b)local c=a.item:getUnlockSkill(b)if c then a.haveGift=true
local d=g.databaseManager.skillPetReader:getRowById(c)a:buildSkillIconQuality(d)a.label_unlock:setText(d["name"])a.label_des:setText(
" ")a.des=a:buildGiftRecordDesc(d)else a.panel_gift:setVisible(false)end local e=a.item:getProgressAdd(1)a:fillAttrRows(
function(b)local c=a.item.attrMap[b]if c then return c[1],c[2]-e[b][2],c[2]end return nil end,false)end function
addArmatureFirst(a)local b=a:_creatArmture()b:setAnchorPoint(ccp(0.5,0.5))runDelayedFirstArmature(a,b,ccp(160,-120),nil,
ccp(160,-20))end function addArmature(a)local b=a:_creatImage()b:setPosition(ccp(160,-120))b:setAnchorPoint(ccp(0.5,0.5))
a.panel_hero:addChild(b)b:setVisible(false)local c=CCArray:create()c:addObject(CCDelayTime:create(UIEffectUtil.effSec(62)))c:addObject(
CCCallFunc:create(function()if b and not tolua.isnull(b)then b:setVisible(true)b:setScale(0.52)end end))c:addObject(CCScaleTo:create(UIEffectUtil.effSec(3),1))c:addObject(
CCScaleTo:create(UIEffectUtil.effSec(43),1.3))c:addObject(CCScaleTo:create(UIEffectUtil.effSec(4),0.52))c:addObject(CCCallFunc:create(function()if b and not tolua.isnull(b)then b:setVisible(
false)end if a.armature and not tolua.isnull(a.armature)then a.armature:setVisible(true)end end))b:runAction(CCSequence:create(c))end function _creatImage(a)local b=
PetArmatureView:new()if a.item["dbItem"]["lh_id"]then b:addLihui(a.item["dbItem"]["lh_id"])else b:addArmature(a.item[
"dbItem"]["motion_id"])end return b end function playAction(a)UIEffectUtil:playScaleToAndFadeIn(a.title,134,143,2.7)if a.haveGift
then UIEffectUtil:playFadeIn(a.image_bg_des,316,321)UIEffectUtil:playFadeIn(a.label_unlock,316,321)UIEffectUtil:delayDoCallback(
a.label_des,321,function()if not a._isClosing and a._dialogLbl then a._dialogLbl:setText(a.des)end end)end UIEffectUtil:playFadeIn(a.image_bg_attr,146,175,nil)
UIEffectUtil:playFadeIn(a.labelName1,160,166)a.pl_star2:setVisible(false)a.img_pointBig:setVisible(false)a.pl_star1_out:setVisible(
false)UIEffectUtil:delayDoCallback(a.pl_star2,160,function()a.pl_star2:setVisible(true)local b=function()UIEffectUtil:playArmatureOnce(
"chongwushengxingTX_bomb",nil,ccp(0,-10),23,a.pl_star1_out)UIEffectUtil:playScaleTo2(a.pl_star1_out,0.1,2.7,1,0,12,24)
AudioEngine.playEffectByID(488)a:playActionAttr()end a.star1:playScaleTo(function()UIEffectUtil:playFadeIn(a.img_pointBig,
1,5,b)end)AudioEngine.playEffectByID(487)end)for b=1,4 do a["panel_attr"..b]:setVisible(false)end a.panel_add:setVisible(
false)local c,d=a.panel_add:getPosition()a.panel_add:setPosition(ccp(c,d-40))UIEffectUtil:delayDoCallback(a.panel,112,
function()g.motionManager:shakeScreen(a.panel)end)end function getName(a)return g.panelNameConst.petAdvanceOkPanel end
function clearAdditionComp(a)a.star1:dispose()a.star2:dispose()end end)_A(
"game/modules/pet/component/PetAdvanceStarView","game/modules/godAnimal/component/GodAnimalAdvanceStarView")_R(
"game/modules/pet/component/PetAdvanceUIAdapter",function(...)module(...,seeall("lib.Class"),_PS)PetProgressItemSlot=_RM
"heroFormation.component.HeroProgressItemSlot"PetProxy=_RM"pet.PetProxy"PetAdvanceStarView=_RM
"pet.component.PetAdvanceStarView"function ctor(a)a.proxy=PetProxy:ins()a:initLayout()a:regNote()end _B(_M,"regNote",
1430,"removeNote",841)function initLayout(a)a.panel=g.baseJsonUI:new("UI_pet_advanced")a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())a.pl_star=a.panel:getUIByName("Panel_star")a.pl_starNext=a.panel:getUIByName(
"Panel_starNext")a.label_name1=a.panel:getUIByName("Label_name1")a.label_num1=a.panel:getUIByName("Label_num1")a.label_name2
=a.panel:getUIByName("Label_name2")a.label_num2=a.panel:getUIByName("Label_num2")a.label_des=a.panel:getUIByName(
"Label_max")a.label_cost=a.panel:getUIByName("Label_cost")a.image_silver=a.panel:getUIByName("Image_cost")a.image_talent
=a.panel:getUIByName("Image_talent")a.label_talent=a.panel:getUIByName("Label_skillName")a.image_point=a.panel:getUIByName(
"Image_point")a.panel_cost=a.panel:getUIByName("Panel_cost")a.label_levelRequire=a.panel:getUIByName(
"Label_levelRequire")a.img_jinengshengji=a.panel:getUIByName("Image_jinengshengji")a.lb_skillLv=a.panel:getUIByName(
"Label_skillName_0")a.label_name1:setText(" ")a.label_name2:setText(" ")a.label_num1:setText(" ")a.label_num2:setText(
" ")g.util.addLabelStrokeHex(a.label_cost,"5c3320")for b=1,4 do a[string.format("label_attrName%s",b)]=a.panel:getUIByName(
string.format("Label_att_name%s",b))a[string.format("label_att_old%s",b)]=a.panel:getUIByName(string.format(
"Label_att_old%s",b))a[string.format("label_att_new%s",b)]=a.panel:getUIByName(string.format("Label_att_new%s",b))a[
string.format("image_point%s",b)]=a.panel:getUIByName(string.format("Image_point%s",b))end a.button_progress=a.panel:getUIByName(
"Button_progress")a.button_progress:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)if a.button_progress and a.button_progress.clone then local qb=a.button_progress:clone()local px,py=a.button_progress:getPosition()a.button_progress:setPosition(ccp(px-95,py))qb:setName("Button_quickProgress")qb:setPosition(ccp(px+95,py))qb:setTitleText("Tăng nhanh")qb:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)qb:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED and a.onButtonProgress then for _=1,10 do if a.item and a.item.progress_level<a.item:getProgressMax()then a:onButtonProgress()else break end end end end)a.button_progress:getParent():addChild(qb,10)a.btn_quickProgress=qb end a:initSlot()a.star1=PetAdvanceStarView:new()
a.star2=PetAdvanceStarView:new()a.star1:regUI(a.pl_star,180,nil,-12,nil,30,30)a.star2:regUI(a.pl_starNext,180,nil,-12,
nil,30,30)end _B(_M,"createEventTable",5218,"createTabSound",3607,"setItem",1243,"update",1243)function onBagChange(a)
local b=a.item.progress_level if a.item:getProgressMax()==b then a.label_num1:setVisible(false)a.label_num2:setVisible(
false)a["slot_1"]._ui:setVisible(false)a["slot_2"]._ui:setVisible(false)return end a.item_id_1,a.item_id_2=a.record[
"progress_use_item"][b][1],a.record["progress_use_item"][b][2]local c,d=a.record["progress_use_item_num"][b][1],a.record[
"progress_use_item_num"][b][2]a["slot_1"]:addContent(a.item_id_1)a.label_name1:setText(" ")local e=g.mainData.bagData:getNumByTempId(
a.item_id_1)a.label_num1:setText(string.format("%s/%s",e,c))local f=e<c a["slot_1"]:setIconOpacity(f)if(f)then a.label_num1:setColor(
ccc3(0xdc,0x37,0x37))else a.label_num1:setColor(ccc3(0xce,0xba,0xad))end if(d>0)then a["slot_2"]:addContent(a.item_id_2)
a.label_name2:setText(" ")a["slot_2"]._ui:setVisible(true)local h=a.proxy:getPetItemMaterialNum(a.item_id_2,a.item)a.label_num2:setText(
string.format("%s/%s",h,d))local i=h<d a.label_num2:setVisible(true)a["slot_2"]:setIconOpacity(i)a["slot_2"]._ui:setVisible(
true)if(i)then a.label_num2:setColor(ccc3(0xdc,0x37,0x37))else a.label_num2:setColor(ccc3(0xce,0xba,0xad))end else a[
"slot_2"]._ui:setVisible(false)a.label_num2:setVisible(false)end end _B(_M,"updateValue",5143)function updateGift(a)
local b=false local c=a.item.progress_level local d=a.item:getUnlockSkill(c+1)if d then local e=g.databaseManager.skillPetReader:getRowById(
d)local f=string.format(lang("pet_3"),e["name"],1,c+1)a.label_talent:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
e["quality"])))a.label_talent:setText(f)a.image_talent:setVisible(true)else a.image_talent:setVisible(false)end a.img_jinengshengji:setVisible(
b and a.item:getProgressMax()>a.item.progress_level)if b and d then a.img_jinengshengji:setPosition(ccp(62,171))a.image_talent:setPosition(
ccp(62,140))else a.img_jinengshengji:setPosition(ccp(62,151))a.image_talent:setPosition(ccp(62,151))end end function
updateValue_max(a)local b=a.item.progress_level if a.item:getProgressMax()==b then a.label_num1:setVisible(false)a.label_num2:setVisible(
false)a["slot_1"]._ui:setVisible(false)a["slot_2"]._ui:setVisible(false)end a.star1:setStarNum(a.item.progress_level)a.label_des:setVisible(
a.isProgressMax)a:updateCopper(0)a.image_point:setVisible(false)a.pl_starNext:setVisible(false)local c=a.item:getProgressAdd(
1)for d=1,4 do local e=a[string.format("label_attrName%s",d)]local f=a[string.format("label_att_old%s",d)]local h=a[
string.format("label_att_new%s",d)]local i=a[string.format("image_point%s",d)]local j=a.item:getProgressMax()>b h:setVisible(
j)i:setVisible(j)local k=a.item.attrMap[d]local l=c[d]if k then local m=g.databaseManager.affixReader:getName(k[1])local
n=k[2]+l[2]e:setText(m)f:setText(k[2]or 0)h:setText(n or 0)else e:setText(" ")f:setText(" ")h:setText(" ")end end a.label_levelRequire:setText(
"")end function updateValue_normal(a)a.label_des:setVisible(a.isProgressMax)a.label_cost:setVisible(not a.isProgressMax)
a.image_silver:setVisible(not a.isProgressMax)local b=a.item.progress_level+1 if b>=a.item:getProgressMax()then b=a.item:getProgressMax()
end local c=a.item.progress_level a.item_id_1,a.item_id_2=a.record["progress_use_item"][c][1],a.record[
"progress_use_item"][c][2]local d,e=a.record["progress_use_item_num"][c][1],a.record["progress_use_item_num"][c][2]a[
"slot_1"]:addContent(a.item_id_1)a["slot_1"]._ui:setVisible(true)a.label_num1:setVisible(true)a.label_name1:setText(" ")
local f=g.mainData.bagData:getNumByTempId(a.item_id_1)a.label_num1:setText(string.format("%s/%s",f,d))local h=f<d a[
"slot_1"]:setIconOpacity(h)if(h)then a.label_num1:setColor(ccc3(0xdc,0x37,0x37))else a.label_num1:setColor(ccc3(0xce,
0xba,0xad))end if(e>0)then a["slot_2"]._ui:setVisible(true)a["slot_2"]:addContent(a.item_id_2)a.label_name2:setText(" ")
local i=a.proxy:getPetItemMaterialNum(a.item_id_2,a.item)a.label_num2:setText(string.format("%s/%s",i,e))local j=i<e a.label_num2:setVisible(
true)a["slot_2"]:setIconOpacity(j)a["slot_2"]._ui:setVisible(true)if(j)then a.label_num2:setColor(ccc3(0xdc,0x37,0x37))
else a.label_num2:setColor(ccc3(0xce,0xba,0xad))end else a["slot_2"]._ui:setVisible(false)a.label_num2:setVisible(false)
end a.star1:setStarNum(a.item.progress_level)a.star2:setStarNum(b)a:updateCopper(a.record["progress_use_copper"][c]or 0)
a.image_point:setVisible(true)a.pl_starNext:setVisible(true)local k=a.item:getProgressAdd(1)for l=1,4 do local m=a[
string.format("label_attrName%s",l)]local n=a[string.format("label_att_old%s",l)]local o=a[string.format(
"label_att_new%s",l)]local p=a[string.format("image_point%s",l)]o:setVisible(true)p:setVisible(true)local q=a.item.attrMap[
l]local r=k[l]if q then local s=g.databaseManager.affixReader:getName(q[1])local t=q[2]+r[2]m:setText(s)n:setText(q[2]or
0)o:setText(t or 0)else m:setText(" ")n:setText(" ")o:setText(" ")end end if a.item.reinforce_level>=a.item["dbItem"][
"progress_need_level"][a.item.progress_level]then a.label_levelRequire:setColor(ccc3(0x2f,0xf1,0x35))a.panel_cost:setVisible(
true)a.label_levelRequire:setText("")else a.label_levelRequire:setColor(ccc3(0xff,0x1e,0x1e))a.panel_cost:setVisible(
false)a.label_levelRequire:setText(string.format(lang("pet_4"),a.item["dbItem"]["progress_need_level"][a.item.progress_level]))
end end _B(_M,"updateCopper",5567)function onButtonProgress(a)if(a.proxy:isPetCanProgress(a.item,true)==false)then
return end local b=function(b)a:updateValue()a.petMainPanel:updatePetAdvanceStarView()g.moduleManager.open(g.panelNameConst.petAdvanceOkPanel,{
item=a.item})end a.proxy:upgradePet(a.item,b,a.cost_copper)end _B(_M,"onTouchSlot1",2928,"onTouchSlot2",2929,"initSlot",
5858,"dispose",4428)end)_R("game/modules/pet/component/PetBookEmptyItem",function(...)module(...,_SU"BaseListViewCell",
_PS)_B(_M,"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new("UI_pet_handbook_empty")a:addChild(a.panel)a:setSize(
CCSize(444,470))a.panel:getUIByName("Image_icon1"):loadTexture("gameImage/icon/fashion/fashion_book_0.png")a.panel:getUIByName(
"Image_icon2"):loadTexture("gameImage/icon/fashion/fashion_book_0.png")end _B(_M,"refreshStarRedP",2)end)_R(
"game/modules/pet/component/PetBookItem",function(...)module(...,_SU"BaseListViewCell",_PS)PetBookData=g.mainData.petBookData
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"_B(_M,"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_pet_handbook_item")a:addChild(a.panel)a.titleLab=a.panel:getUIByName("Label_title")a.imagePnl=a.panel:getUIByName(
"Panel_image")a.detailBtn=a.panel:getUIByName("Button_details")a.bgImg=a.panel:getUIByName("Image_bg")a.frameImg=a.panel:getUIByName(
"Image_bg2")a.midPnl=a.panel:getUIByName("Panel_mid")a.starPnl=a.panel:getUIByName("Panel_stars")a.starBtn=a.panel:getUIByName(
"Button_star")a.starRed=a.panel:getUIByName("Image_starRed")a.resetBtn=a.panel:getUIByName("Button_reset")a.starBtn:enableTitleStroke(
ccc3(0x82,0x24,0x0f),1,true)a.resetBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a.star=PetAdvanceStarView:new()a.star:regUI(
a.starPnl,-15,nil,-12,-15,30,30)for b=1,4 do a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)end a.bookCells={}a.panel:addEvent(
a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end function setData(a,b,c)super.setData(a,b,c)local
d=(type(b)=="table"and(b._data or b))or nil if not d or not d.id then return end a.logicData=d local e=g.databaseManager.petBookReader local f=e:getRowById(d.id)if not f then return end a.titleLab:setText(f["name"])
local h if not d.isAct then h=f["suit_attr"]else h=PetBookData:createShowTable(d.attrMap)end local i=e:getOutputData(d.id)
local j=0 for k=1,4 do local l=a["label_attr"..k]local m=h[k]if(m)then local n=string.format("%s+%s",g.databaseManager.affixReader:getAffixNameById(
m[1]),g.databaseManager.affixReader:getShowValue(m[1],m[2]))l:setText(n)j=k else break end end local o=j for p=1,4-o do
local q=a["label_attr"..(p+o)]local r=i[p]if(r)then local s=string.format("%s+%d%%",g.bookBonusConst.OUTPUT_NAME[r[1]],r[
2]/100)q:setText(s)j=p else q:setText("")end end a:addCell()a.star:setStarNum(d.star)a:refreshStarRedP()end function
refreshStarRedP(a)local rid=(a.logicData and a.logicData.id)or(a.data and a.data._data and a.data._data.id)or(a.data and a.data.id)local rp=rid and PetBookData and PetBookData._redPoint and PetBookData._redPoint[rid]a.starRed:setVisible(rp and rp:getState()or false)end function createTabEvent(a)
local b={}b["Button_star"]=function()local b=g.databaseManager.petBookReader:getRowById(a.logicData.id)if not a.logicData.isAct
then g.alertSuspend:showAlert(lang("translate_1116"))elseif a.logicData.star>=#(b.pet_star_consume)then g.alertSuspend:showAlert(
lang("translate_1117"))else g.moduleManager.open(g.panelNameConst.petBookStarUpPanel,a.logicData)end end b[
"Button_details"]=function()g.moduleManager.open(g.panelNameConst.petBookStarPreviewPanel,a.logicData.id)end b[
"Button_reset"]=function()local b=g.mainData.userdata.currentConfig["pet_book_reset_times"]if b-PetBookData._resetCount
<=0 then g.alertSuspend:showAlert(lang("translate_1587"))elseif a.logicData.star==0 then g.alertSuspend:showAlert(lang(
"translate_1588"))else g.moduleManager.open(g.panelNameConst.petBookResetPanel,a.logicData)end end return b end _B(_M,
"createTabSound",4389)function addCell(a)local b=30 local c=50 local d=c local e=150 local f=500 for h,i in ipairs(a.logicData[
"pet_tid"])do local j=g.databaseManager.petInfoReader:getRowById(i)local k=a:createCell(j)table.insert(a.bookCells,k)k:setPositionX(
d)a.imagePnl:addChild(k)d=d+e+b local l=PetBookData._petData[i].isHave if(l)then k:setOpacity(255)k:getUIByName(
"Image_jihuo"):setVisible(true)else k:setOpacity(150)k:getUIByName("Image_jihuo"):setVisible(false)end end local m=#a.logicData[
"pet_tid"]local n=(m-1)*b+e*m+c*2 a:setSize(CCSize(n,f))a.bgImg:setSize(CCSize(n-20,f-30))a.frameImg:setSize(CCSize(n-40,
322))a.midPnl:setPositionX(n/2)a.detailBtn:setPositionX(n-50)a.label_attr1:setPositionX(n/2-100)a.label_attr2:setPositionX(
n/2+100)a.label_attr3:setPositionX(n/2-100)a.label_attr4:setPositionX(n/2+100)end function createCell(a,b)local c=g.baseJsonUI:new(
"UI_pet_handbook_imageCell")c:getUIByName("Label_name"):setText(b["name"])c:getUIByName("Label_name"):setVisible(false)c:getUIByName(
"Image_name"):setVisible(false)c:getUIByName("Image_icon"):loadTexture(string.format("gameImage/icon/%s.png",b[
"book_icon"]))return c end _B(_M,"clearData",3818,"dispose",224)end)_R(
"game/modules/pet/component/PetBookStarPreviewItem",function(...)module(...,_SU"BaseListViewCell",_PS)function ctor(a,b)
super.ctor(a,b)a.panel=g.baseJsonUI:new("UI_pet_handbook_starPreview_item")a:addChild(a.panel)a.starNumLab=a.panel:getUIByName(
"Label_starNum")a.attrLab={}for c=1,4 do local d={}d.attrName=a.panel:getUIByName("Label_attrName"..c)d.attr=a.panel:getUIByName(
"Label_attr"..c)table.insert(a.attrLab,d)end end function setData(a,b,c)super.setData(a,b,c)local d=g.databaseManager.affixReader
local e=g.databaseManager.petBookStarReader:getRowById(b)for f=1,4 do local h=e.star_suit_attr[f]if h then a.attrLab[f].attrName:setVisible(
true)a.starNumLab:setText("X"..c)a.attrLab[f].attrName:setText(d:getAffixNameById(h[1]))a.attrLab[f].attr:setText(d:getShowValue(
h[1],h[2]))else a.attrLab[f].attrName:setVisible(false)end end end end)_A("game/modules/pet/component/PetGuideUIAdapter",
"game/modules/bingShu/component/BingShuGuideUIAdapter")_R("game/modules/pet/component/PetInfoUIAdapter",function(...)
module(...,seeall("lib.Class"),_PS)PetInfoItemAttr=_RM"pet.component.attr.PetInfoItemAttr"PetInfoItemSkill=_RM
"pet.component.attr.PetInfoItemSkill"PetInfoItemGift=_RM"pet.component.attr.PetInfoItemGift"ArmGoldAttrItemGift=_RM
"armGold.component.ArmGoldAttrItemGift"ArmDarkGoldAttrItemGift=_RM"armDarkGold.component.ArmDarkGoldAttrItemGift"
PetPurpleGoldAttrItemGift=_RM"armPurpleGold.component.PetPurpleGoldAttrItemGift"PetGoldItemSkill=_RM
"armGold.component.PetGoldItemSkill"PetDarkGoldItemSkill=_RM"armDarkGold.component.PetDarkGoldItemSkill"
PetPurpleGoldItemSkill=_RM"armPurpleGold.component.PetPurpleGoldItemSkill"PetColorGoldItemSkill=_RM
"armColorGold.component.PetColorGoldItemSkill"PetTrayGoldItemSkill=_RM"armTrayGold.component.PetTrayGoldItemSkill"
function ctor(a,b)a.type=b a:initLayout()end function initLayout(a)a.panel=g.baseJsonUI:new("UI_petDetail_detailBg")a.listView
=a.panel:getUIByName("ListView_3")end function setItem(a,b)a:removeItem()a.petInfoItemAttr=PetInfoItemAttr:new()a.petInfoItemAttr:setItem(
b)a.listView:pushBackCustomItem(a.petInfoItemAttr)a.petInfoItemSkill=PetInfoItemSkill:new()a.petInfoItemSkill:setItem(b)
a.listView:pushBackCustomItem(a.petInfoItemSkill)if b.dbItem.quality>=6 then a.petInfoItemGift=PetInfoItemGift:new()a.petInfoItemGift:setItem(
b)a.listView:pushBackCustomItem(a.petInfoItemGift)end if b.dbItem.gold_open==1 then local c=b.dbItem.gold_gift if(c and#
c>0)then a.armGoldAttrItemGift=ArmGoldAttrItemGift:new()a.armGoldAttrItemGift:setData(c,b.gold_rank)a.listView:pushBackCustomItem(
a.armGoldAttrItemGift)end a.petGoldItemSkill=PetGoldItemSkill:new()local d if b:isGoldMax()then d=1 else d=0 end a.petGoldItemSkill:setData({
b.dbItem["gold_skill"]},{d})a.listView:pushBackCustomItem(a.petGoldItemSkill)end if b.dbItem.darkGold_open==1 then local
e=b.dbItem.darkGold_gift if(e and#e>0)then a.armDarkGoldAttrItemGift=ArmDarkGoldAttrItemGift:new()a.armDarkGoldAttrItemGift:setData(
e,b.darkGold_rank)a.listView:pushBackCustomItem(a.armDarkGoldAttrItemGift)end a.petDarkGoldItemSkill=
PetDarkGoldItemSkill:new()local f if b:isDarkGoldMax()then f=1 else f=0 end a.petDarkGoldItemSkill:setData({b.dbItem[
"darkGold_skill"]},{f})a.listView:pushBackCustomItem(a.petDarkGoldItemSkill)end if b.dbItem.purpleGold_open==1 then
local g=b.dbItem["purpleGold_gift"..b.route]if(g and#g>0)then a.purplDarkGoldAttrItemGift=PetPurpleGoldAttrItemGift:new()
a.purplDarkGoldAttrItemGift:setData(g,b.purpleGold_rank)a.listView:pushBackCustomItem(a.purplDarkGoldAttrItemGift)end if
b.dbItem["purpleGold_skill"]then a.petPurpleGoldItemSkill=PetPurpleGoldItemSkill:new()local h if b:isPurpleGoldMax()then
h=1 else h=0 end a.petPurpleGoldItemSkill:setData({b.dbItem["purpleGold_skill"]},{h})a.listView:pushBackCustomItem(a.petPurpleGoldItemSkill)
end end if b.dbItem.colorGold_open==1 then if b.dbItem["colorGold_skill"]then a.petColorGoldItemSkill=
PetColorGoldItemSkill:new()local i if b:isColorGoldMax()then i=1 else i=0 end a.petColorGoldItemSkill:setData({b.dbItem[
"colorGold_skill"]},{i})a.listView:pushBackCustomItem(a.petColorGoldItemSkill)end end if b.dbItem.trayGold_open==1 then
if b.dbItem["trayGold_skill"]then a.petTrayGoldItemSkill=PetTrayGoldItemSkill:new()local j if b:isTrayGoldMax()then j=1
else j=0 end a.petTrayGoldItemSkill:setData({b.dbItem["trayGold_skill"]},{j})a.listView:pushBackCustomItem(a.petTrayGoldItemSkill)
end end end function setDbItem(a,b)a:removeItem()if a.type==2 then a.petInfoItemGift=PetInfoItemGift:new()a.petInfoItemGift:setDbItem(
b)a.listView:pushBackCustomItem(a.petInfoItemGift)else a.petInfoItemAttr=PetInfoItemAttr:new()a.petInfoItemAttr:setDbItem(
b)a.listView:pushBackCustomItem(a.petInfoItemAttr)a.petInfoItemSkill=PetInfoItemSkill:new()a.petInfoItemSkill:setDbItem(
b)a.listView:pushBackCustomItem(a.petInfoItemSkill)if b.quality>=6 then a.petInfoItemGift=PetInfoItemGift:new()a.petInfoItemGift:setDbItem(
b)a.listView:pushBackCustomItem(a.petInfoItemGift)end end end _B(_M,"update",1346,"removeItem",1305,"dispose",1402)end)
_R("game/modules/pet/component/PetStrengthUIAdapter",function(...)module(...,seeall"lib.Class",_PS)BaseItemIcon=_RM
"heroFormation.component.HeroLvUpItemIcon"AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"ProgressBarAdapter=
require"ui.progressBar.ProgressBarAdapter"ItemFactory=_RS("item.ItemFactory"):ins()PetProxy=_RM"pet.PetProxy"
UIEffectUtil=require"ui.UIEffectUtil"function ctor(a)a.proxy=PetProxy:ins()a.isBtnAvailable=true a.itemList=a.proxy.expItemList
a:initLayout()a:initItem()a:regNote()a:loadRes()end function initLayout(a)a.panel=g.baseJsonUI:new"UI_pet_stength"a.panel:addEvent(
a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_level=a.panel:getUIByName"Label_level"a.label_exp
=a.panel:getUIByName"Label_exp"a.bar=a.panel:getUIByName"ProgressBar_7"for b=1,4 do a[string.format("label_attrName%s",b)]
=a.panel:getUIByName(string.format("Label_attrName%s",b))a[string.format("label_attr%s",b)]=a.panel:getUIByName(string.format(
"Label_attr%s",b))a[string.format("label_attrAdd%s",b)]=a.panel:getUIByName(string.format("Label_attrAdd%s",b))a[string.format(
"image_plus%s",b)]=a.panel:getUIByName(string.format("Image_plus%s",b))end a.panel:getUIByName"Button_levelUpFive":enableTitleStroke(
ccc3(0x5c,0x33,0x20),1,true)a.panel:getUIByName"Button_levelUp":enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.panel:getUIByName
"Button_levelUpFive":setTitleOffsetPosition(ccp(0,2))a.panel:getUIByName"Button_levelUp":setTitleOffsetPosition(ccp(0,2))
a.progressBarAdapter=ProgressBarAdapter:new()a.progressBarAdapter:regUI{label_level=a.label_level,bar=a.bar,label_per=a.label_exp}
end _B(_M,"initItem",7543,"createEventTable",6755,"createTabSound",4995,"regNote",1430,"removeNote",841,"onBagChange",
5202)function checkPetLevelUpRequest(a,b)local c,d=a.proxy:isPetCanLevelUp(b)if d=="level_limit"then g.alertSuspend:showAlert(
lang"pet_5")elseif d=="no_item"then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a.itemList[1]})
end return c end _B(_M,"playEffect",1859)function onButtonLvUp(a,b)if a.isBtnAvailable==true then if a:checkPetLevelUpRequest(
a.item)==false then return end local c,d,e=a.item:getReinforceExp()if d>=e then b=0 end local f=function(b)a:onLvUp(b)
end a.proxy:reinforcePet(a.item,b,f)a.isBtnAvailable=false end end function onLvUp(a,b)a.isBtnAvailable=true local c=b.newlv
-a.v1 local d=b.itemCost local e={}local f=a.item:getReinforceExp()local g=a.item:getReinforceAdd(f)local h=a.item:getReinforceAdd(
f-c)for i,j in ipairs(a.item.attrMap)do g[i][2]=g[i][2]-h[i][2]table.insert(e,g[i])end local k=function()a.petMainPanel:onLevelUp(
c,e)end a:playEffect(k,d)a:updateValue(true)end _B(_M,"onTouchSlot",4017,"setItem",2762,"update",3615,
"setHistoryExpInfo",2204,"getHistoryExpInfo",1221)function updateValue(a,b)if false and b then local c,d,e=a:getHistoryExpInfo()
local f,h,i=a.item:getReinforceExp()local j=a:getProgressExpMap(c,f)local k={lv=c,exp=d,total_exp=e}local l={lv=f,exp=h,
total_exp=i}a.progressBarAdapter:play(k,l,j)a.label_exp:setText(string.format("%s/%s",h,i))a:setHistoryExpInfo()else
local m,n,o=a.item:getReinforceExp()a:setHistoryExpInfo()a.label_level:setText(m)a.label_exp:setText(string.format(
"%s/%s",n,o))a.bar:setPercent(n/o*100)end local p if not a.item:isReinforceLimit()then p=a.item:getReinforceAdd(1)else a.label_exp:setText(
lang"pet_6")end for q,r in ipairs(a.item.attrMap)do local s=a[string.format("label_attrName%s",q)]local t=a[string.format(
"label_attr%s",q)]local u=a[string.format("label_attrAdd%s",q)]local v=g.databaseManager.affixReader:getName(r[1])s:setText(
string.format("%s:",v))t:setText(r[2])if p then u:setText(string.format("+%s",p[q][2]))else u:setText" "end end end _B(
_M,"getUnlockSkillIsShow",5409,"getProgressExpMap",3966,"dispose",4241)function loadRes(a)g.assetManager:loadRes
"common/wujiangshengji_bao"end function removeRes(a)g.assetManager:removeRes"common/wujiangshengji_bao"end end)_R(
"game/modules/pet/component/attr/PetBookInfoItemAttr",function(...)module(...,_SU"BaseUI",_PS)PetBookData=g.mainData.petBookData
_B(_M,"ctor",152,"initLayout",6056,"createInstance",239)function setData(a,b)a.items={}local c=0 local d=PetBookData.attrMap
for e,f in pairs(d)do c=c+1 local g=a:createItem(e,f)a.panel:addChild(g)a.items[c]=g end local h=c a:setSize(CCSize(a.panel:getSize().width,
50*(h+1)))for i,j in ipairs(a.items)do j:setPosition(ccp(0,-50*i))end a.panel:setPosition(ccp(0,50*h))end _B(_M,
"createItem",7815)end)_R("game/modules/pet/component/attr/PetBookInfoItemGift",function(...)module(...,_SU"BaseUI",_PS)
PetBookData=g.mainData.petBookData _B(_M,"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_pet_handbook_attrTitle")a:addChild(a.panel)a:setSize(a.panel:getSize())a.titlePnl=a.panel:getUIByName("Panel_title")
a.titleLab=a.panel:getUIByName("Label_title")a.titleLab:setText(lang("translate_1118"))end _B(_M,"createInstance",239)
function setData(a,b)a.items={}local c=0 local d=0 for e,f in ipairs(PetBookData._suitData)do d=d+f.star end local h=g.databaseManager.petBookGiftReader:getRowById(
1)local i=0 for j=1,#h.star_num do if d<h.star_num[j]then break end i=j end local k={}for l=1,#h.star_gift do if l<=i
then k[l]={h.star_gift[l],h.star_num[l],true}else k[l]={h.star_gift[l],h.star_num[l],false}end end for m,n in pairs(k)do
c=c+1 local o=a:createItem(m,n)a.panel:addChild(o)a.items[c]=o end local p=c a:setSize(CCSize(a.panel:getSize().width,
100*p+50))for q,r in ipairs(a.items)do r:setPosition(ccp(0,-100*q))end a.panel:setPosition(ccp(0,100*p))end _B(_M,
"createItem",8248)end)_R("game/modules/pet/component/attr/PetInfoItemAttr",function(...)module(...,_SU"BaseUI",_PS)_B(_M,
"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new("UI_petDetail_attr")a:addChild(a.panel)a:setSize(a.panel:getSize())
for b=1,4 do a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)a["label_name"..b]=a.panel:getUIByName("Label_name"
..b)end end function setItem(a,b)a.item=b for c,d in ipairs(a.item.attrMap)do local e=g.databaseManager.affixReader:getName(
d[1])a["label_attr"..c]:setText(string.format("%s",d[2]))a["label_name"..c]:setText(string.format("%s:",e))end end
function setDbItem(a,b)for c,d in ipairs(b["base_ids"])do local e=g.databaseManager.affixReader:getName(d[1])a[
"label_attr"..c]:setText(string.format("%s",d[2]))a["label_name"..c]:setText(string.format("%s:",e))end end _B(_M,
"update",706,"createInstance",239)end)_R("game/modules/pet/component/attr/PetInfoItemGift",function(...)module(...,_SU
"BaseUI",_PS)PetInfoItemGiftItem=_RM"pet.component.attr.PetInfoItemGiftItem"_B(_M,"ctor",152)function initLayout(a)a.panel
=g.baseJsonUI:new("UI_petDetail_gift")a:addChild(a.panel)a:setSize(a.panel:getSize())a.titlePanel=a.panel:getUIByName(
"Panel_4")a._container=a.panel:getUIByName("Panel_container")end _B(_M,"createInstance",239)function setItem(a,b)a.item=
b a:addSkillItem(b["dbItem"],b["skills"])end function setDbItem(a,b)a:addSkillItem(b)end function addSkillItem(a,b,c)
local d=b.break_skills a._container:removeAllChildrenWithCleanup(true)local e=#d local f=0 for g=e,1,-1 do local h=d[g]
local i=PetInfoItemGiftItem:new()local j=0 if(c)then j=c[h]end i:setSkillId(h,j,b.quality)i:setPosition(ccp(0,f))f=f+135
a._container:addChild(i)end a.titlePanel:setPositionY(f)local k=10 a:setSize(CCSize(a.panel:getSize().width,f+a.titlePanel:getSize().height
+k))end end)_R("game/modules/pet/component/attr/PetInfoItemGiftItem",function(...)module(...,_SU"BaseUI",_PS)_B(_M,
"ctor",152,"initLayout",4915)function setSkillId(a,b,c,d)a.record=g.databaseManager.skillPetReader:getRowById(b)local e=
nil if(c>0)then e=ccc3(0x2f,0xf1,0x35)else e=ccc3(0xff,0xf8,0xd0)end a.titleLab:setColor(e)a.titleLab:setText(a.record[
"name"])local f=g.richTextConst local h={}local i local j if d==5 then j=lang("translate_1589")elseif d==6 then j=lang(
"translate_1590")else j=lang("translate_1590")end if(c==0)then local k=a.record["skill_level_up_require"][1]i={type=f.TYPE_NORMAL_TEXT,
text=string.format(j,k[2]),color=ccc3(0xec,0xd7,0xb7)}table.insert(h,i)end local l local m if(c==0)then m=1 else m=c end
if(a.record["add_trigger_skill"])then local n=g.databaseManager.skillReader:getRowById(a.record["add_trigger_skill"])l=a:getSkillDes(
n,m)else l=a.record["des"]end i={type=f.TYPE_NORMAL_TEXT,text=l,color=e}table.insert(h,i)local o={fontSize=18}local p=g.richTextUtil:createRichTextFromTable(
h,CCSize(425,0),o)p:setAnchorPoint(ccp(0,0))p:setPosition(ccp(15,90))a:addChild(p)end _B(_M,"getSkillValue",4143,
"getSkillDes",6262,"createInstance",239)end)_R("game/modules/pet/component/attr/PetInfoItemSkill",function(...)module(
...,_SU"BaseUI",_PS)PetInfoItemSkillItem=_RM"pet.component.attr.PetInfoItemSkillItem"_B(_M,"ctor",152)function
initLayout(a)a.panel=g.baseJsonUI:new("UI_petDetail_skill")a:addChild(a.panel)a:setSize(a.panel:getSize())a.titlePanel=a.panel:getUIByName(
"Panel_4")a._container=a.panel:getUIByName("Panel_container")end _B(_M,"createInstance",239)function setItem(a,b)a.item=
b a:addSkillItem(b["dbItem"]["skills"],b["skills"])end function setDbItem(a,b)a:addSkillItem(b["skills"])end function
addSkillItem(a,b,c)a._container:removeAllChildrenWithCleanup(true)local d=#b local e=0 for f=d,1,-1 do local g=0 local h
=b[f]local i=PetInfoItemSkillItem:new()local j=0 if(c)then j=c[h]end i:setSkillId(h,j)local k=i:getIsLangDes()g=(k and
85 or 0)i:setPosition(ccp(0,e+(k and 75 or 0)))e=e+135+g a._container:addChild(i)end a.titlePanel:setPositionY(e)local l
=10 a:setSize(CCSize(a.panel:getSize().width,e+a.titlePanel:getSize().height+l))end _B(_M,"update",2)end)_R(
"game/modules/pet/component/attr/PetInfoItemSkillItem",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152)function
initLayout(a)a.panel=g.baseJsonUI:new("UI_petDetail_skillItem")a:addChild(a.panel)a:setSize(a.panel:getSize())a.label_name
=a.panel:getUIByName("Label_name")a.label_name2=a.panel:getUIByName("Label_name2")a.label_des=a.panel:getUIByName(
"Label_des")a.panel_attr=a.panel:getUIByName("Panel_attr")a.image_skill=a.panel:getUIByName("Image_skill")a._langDes=
false for b=1,4 do a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)a["label_attr"..b]:setText(" ")end end _B(_M,
"creatStarLayer",7170)function setSkillId(a,b,c)a.record=g.databaseManager.skillPetReader:getRowById(b)a._langDes=false
local d=ImageView:create()d:ignoreContentAdaptWithSize(false)d:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,
a.record["icon"]))d:setSize(CCSize(80,80))a.image_skill:addChild(d)a.image_skill:loadTexture(string.format(
"gameImage/frame/frame_%s.png",a.record["quality"]))d:setAnchorPoint(ccp(0.5,0.5))local e=nil if(c>0)then e=ccc3(0x2f,
0xf1,0x35)else e=ccc3(0xff,0xf8,0xd0)d:setOpacity(150)end a.label_name:setColor(e)a.label_des:setColor(e)a.label_name2:setColor(
e)for f=1,4 do a["label_attr"..f]:setColor(e)end if(c>0)then local h=a:getSkillNextLevelRequire(c)if(h)then a.label_name:setText(
string.format("%s Lv.%s(",a.record["name"],c))a.label_name2:setText(lang("pet_1"))local i=a.label_name:getSize().width
local j=a:creatStarLayer(h[2])j:setPositionX(i)a.label_name:addChild(j)local k=j:getSize().width a.label_name2:setPositionX(
i+k+a.label_name:getPositionX())else a.label_name:setText(string.format("%s Lv.%s",a.record["name"],c))a.label_name2:setText(
" ")end else local l=a.record["skill_level_up_require"][1]a.label_name:setText(string.format("%s(",a.record["name"]))a.label_name2:setText(
lang("pet_2"))local m=a.label_name:getSize().width local n=a:creatStarLayer(l[2])n:setPositionX(m)a.label_name:addChild(
n)local o=n:getSize().width a.label_name2:setPositionX(m+o+a.label_name:getPositionX())end a.panel_attr:setVisible(#a.record[
"attri_ids"]>0)a.label_des:setVisible(a.record["add_trigger_skill"]~=nil)if(c==0)then c=1 end for p,q in ipairs(a.record[
"attri_ids"])do local r=g.databaseManager.affixReader:getName(q[1])local s=q[2]+a.record["level_attri_ids"][p][2]*(c-1)s
=g.databaseManager.affixReader:getShowValue(q[1],s)a["label_attr"..p]:setText(string.format("%s:+%s",r,s))end if(a.record[
"add_trigger_skill"])then local t=g.databaseManager.skillReader:getRowById(a.record["add_trigger_skill"])local u=a:getSkillDes(
t,c)if g.util:getRealStringLength(u)>80 then a._langDes=true end a.label_des:setText(u)end end function getIsLangDes(a)
return a._langDes end _B(_M,"getSkillValue",4143,"getSkillDes",6262,"getSkillNextLevelRequire",3846,"createInstance",239)
end)_R("game/modules/pet/petBreak/PetBreakAttrPanel",function(...)module(...,_SU"BasePanel",_PS)PetBreakAttrItemPinzhi=
_RM"pet.petBreak.component.PetBreakAttrItemPinzhi"PetBreakAttrItemAttr=_RM"pet.petBreak.component.PetBreakAttrItemAttr"
PetBreakAttrItemSkill=_RM"pet.petBreak.component.PetBreakAttrItemSkill"PetBreakAttrItemGift=_RM
"pet.petBreak.component.PetBreakAttrItemGift"_B(_M,"ctor",3757)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_pet_breach_tupodesc")a:addWidget(a.panel)a.listView=a.panel:getUIByName("ListView_tupodesc")local b=a.args[
"itemInfo"]local c=a.args["break_after_id"]if(c)then local d=PetBreakAttrItemPinzhi:new()d:setData(a.args)a.listView:pushBackCustomItem(
d)end local e=PetBreakAttrItemAttr:new()e:setData(a.args)a.listView:pushBackCustomItem(e)if(c)then local f=g.databaseManager.petInfoReader:getRowById(
c)local h=f.break_skills[1]if h then local i=PetBreakAttrItemGift:new()i:setId(h,f.quality)a.listView:pushBackCustomItem(
i)end else local j=b:getBreakUnlockSkill(a.args["level"]+1)if j then local k=PetBreakAttrItemGift:new()k:setId(j,6)a.listView:pushBackCustomItem(
k)end end end function getName(a)return g.panelNameConst.petBreakAttrPanel end end)_R(
"game/modules/pet/petBreak/PetBreakOkPanel",function(...)module(...,_SM"pet.component.PetAdvanceOkPanel",_PS)function
parseArgs(a,b)local c=b.item b.item=nil b.item=c a.item=b.item a.break_after_id=b.break_after_id a.quality=b.quality a.level
=b.level a.attr_before=b.attr_before a.attr_after=b.attr_after local d if a.break_after_id then d=g.databaseManager.petInfoReader:getRowById(
a.item.dbItem.befor_id)else d=a.item.dbItem end a.dbItem=d end function initLayout(a)a.panel=g.baseJsonUI:new
"UI_pet_breach_breakItem"a:addWidget(a.panel)a.Image_xuhua=a.panel:getUIByName"Image_xuhua"a.breakLevel1=a.panel:getUIByName
"Label_breakLevel1"a.breakLevel2=a.panel:getUIByName"Label_breakLevel2"a.img_pointBig=a.panel:getUIByName
"Image_pointBig"a.title=a.panel:getUIByName"Image_title"a.image_bg_attr=a.panel:getUIByName"Image_bg_attr"a.image_shadow
=a.panel:getUIByName"Image_shadow"a.label_unlock=a.panel:getUIByName"Label_unlock"a.image_bg_des=a.panel:getUIByName
"Image_bg_des"a.label_des=a.panel:getUIByName"Label_des"a.panel_hero=a.panel:getUIByName"Panel_hero"a.panel_up=a.panel:getUIByName
"Panel_up"a.panel_gift=a.panel:getUIByName"Panel_gift"a.panel_skill=a.panel:getUIByName"Panel_skill"g.util.addLabelStrokeHex(
a.label_unlock,"5c3320")a._dialogLbl=DialogTyper:new()a._dialogLbl:regLabel(a.label_des)for b=1,4 do a[string.format(
"label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_attrName%s",b))a[string.format("label_attrBefore%s",b)]=
a.panel:getUIByName(string.format("Label_attrBefore%s",b))a[string.format("label_attrAfter%s",b)]=a.panel:getUIByName(
string.format("Label_attrAfter%s",b))a[string.format("image_point%s",b)]=a.panel:getUIByName(string.format(
"Image_point%s",b))a[string.format("label_num%s",b)]=a.panel:getUIByName(string.format("Label_num%s",b))a[string.format(
"image_add%s",b)]=a.panel:getUIByName(string.format("Image_add%s",b))end a.panel_attr1=a.panel:getUIByName"Panel_attr1"a.panel_attr2
=a.panel:getUIByName"Panel_attr2"a.panel_attr3=a.panel:getUIByName"Panel_attr3"a.panel_attr4=a.panel:getUIByName
"Panel_attr4"a.panel_add=a.panel:getUIByName"Panel_add"a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,
"word/public_word_tupochenggong"))end function updateValue(a)local b,c,d=g.qualityColourConst.getColourByQualityId(a.quality)
a.breakLevel1:setColor(ccc3(b,c,d))a.breakLevel2:setColor(ccc3(b,c,d))local e if a.quality==5 then e=lang"translate_863"
elseif a.quality==6 then e=lang"translate_864"end a.breakLevel1:setText(string.format(e,a.level))a.breakLevel2:setText(
string.format(e,a.level+1))local f if not a.break_after_id then f=a.item:getBreakUnlockSkill(a.level+1)end if f then a.haveGift
=true local h=g.databaseManager.skillPetReader:getRowById(f)a.label_unlock:setText(h.name)a.label_des:setText" "a.des=h.des
else a.panel_gift:setVisible(false)end local i=a.item:getShowBaseAttr()a.attr_add={}for j=1,4 do local k=a[string.format(
"label_attrName%s",j)]local l=a[string.format("label_attrBefore%s",j)]local m=a[string.format("label_attrAfter%s",j)]
local n=a[string.format("label_num%s",j)]local o=i[j]local p=g.databaseManager.affixReader:getName(o)local q=a.attr_before[
o]local r=a.attr_after[o]k:setText(p)l:setText(q)m:setText(r)n:setText(0)a.attr_add[j]=r-q end end function _creatImage(
a)local b=PetArmatureView:new()local c=a.dbItem if c.lh_id then b:addLihui(c.lh_id)else b:addArmature(c.motion_id)end
return b end function playEffect(a)AudioEngine.playEffectByID(10)UIEffectUtil:playArmatureOnce(
"chongwushengxingTX_juanzhou",nil,ccp(g.config.fixSize.width/2,768/2),1,a.panel,1)UIEffectUtil:playArmatureOnce(
"jinjiechenggong_xuanwoTX_2",nil,ccp(g.config.fixSize.width/2-402,768/2-356),1,a.panel_hero,-1)UIEffectUtil:playArmatureOnce(
"baowuhuodeTX_up",nil,ccp(160,20),62,a.panel_up)UIEffectUtil:playArmature("jinjiechenggong_guangTX",nil,ccp(160,100),113,
a.panel_hero)UIEffectUtil:playArmatureOnce("jinjiechenggong_hengfuguangTX_1",nil,ccp(0,0),140,a.title)local b=
UIEffectUtil:playArmatureOnce("jinjiechenggong_hengfuguangTX_2",nil,ccp(0,0),140,a.title,-100)b:setScale(1.4)local c=
function()end local d=function()end UIEffectUtil:playArmature("tianfujiesuoTX","tianfujiesuoTX_changtai",ccp(167,90),241,
a.panel_gift,nil,c,d)if a.haveGift then local e=function()a:playSkillAction()AudioEngine.playEffectByID(23)end e()end
end function playAction(a)UIEffectUtil:playScaleToAndFadeIn(a.title,134,143,2.7)if a.haveGift then UIEffectUtil:playFadeIn(
a.image_bg_des,316,321)UIEffectUtil:playFadeIn(a.label_unlock,316,321)local b=function()a._dialogLbl:setText(a.des)end b()
end UIEffectUtil:playFadeIn(a.image_bg_attr,146,175,nil)a.breakLevel1:setVisible(false)a.img_pointBig:setVisible(false)a.breakLevel2:setVisible(
false)UIEffectUtil:delayDoCallback(a.breakLevel2,1,function()UIEffectUtil:playArmatureOnce("chongwushengxingTX_bomb",nil,
ccp(0,-10),23,a.breakLevel1)a.breakLevel1:setVisible(true)UIEffectUtil:playScaleTo2(a.breakLevel1,.1,2.7,1,0,12,24)
AudioEngine.playEffectByID(487)local b=function()UIEffectUtil:playArmatureOnce("chongwushengxingTX_bomb",nil,ccp(0,-10),
23,a.breakLevel2)a.breakLevel2:setVisible(true)UIEffectUtil:playScaleTo2(a.breakLevel2,.1,2.7,1,0,12,24)AudioEngine.playEffectByID(
488)a:playActionAttr()end UIEffectUtil:delayDoCallback(a.breakLevel2,1,function()UIEffectUtil:playFadeIn(a.img_pointBig,
1,5,b)end)end)for c=1,4 do a["panel_attr"..c]:setVisible(false)end a.panel_add:setVisible(false)local d,e=a.panel_add:getPosition()
a.panel_add:setPosition(ccp(d,e-40))UIEffectUtil:delayDoCallback(a.panel,112,function()g.motionManager:shakeScreen(a.panel)
end)end _B(_M,"playSkillAction",2)function getName(a)return g.panelNameConst.petBreakOkPanel end _B(_M,
"clearAdditionComp",2)end)_R("game/modules/pet/petBreak/PetBreakPanel",function(...)module(...,_SU"BasePanel",_PS)
LihuiSprite=require"ui.lihui.LihuiSprite"HeroProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"PetProxy=
_RM"pet.PetProxy"BaseRotateList=require"ui.rotateList.BaseRotateList"PetBreakRotateItem=_RM
"pet.petBreak.PetBreakRotateItem"PetBreakUtil=_RM"pet.petBreak.PetBreakUtil"UIEffectUtil=require"ui.UIEffectUtil"
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"wujiangshenghongqiuTX="common/wujiangshenghongqiuTX"PetArmatureView=_RM
"pet.component.PetArmatureView"function ctor(a,b,c)super.ctor(a,b,c)if not c then if a.abortCtor then a:abortCtor()else
a._closedDuringCtor=true end return end a.proxy=PetProxy:ins()a.item=c a:initLayout()a:regNote()a:loadRes()end _B(_M,
"showFinished",2552)function addResourceUI(a,b)if a._resourcesUI==nil then a._resourcesUI=ResourcesUI:new()a:addChild(a._resourcesUI)
a._resourcesUI:regInfo{g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,{g.priceTypeConst.ITEM,10037}}end end function
dispose(a)if a._resourcesUI then a._resourcesUI:dispose()a._resourcesUI=nil end a.petArmatrueView:dispose()a._astrolabeListItemAdapter:dispose()
a:removeNote()a:removeRes()sendNotification(g.noteConst.HERO_UPGRADE_PANEL_CLOSE)super.dispose(a)end function loadRes(a)
g.assetManager:loadRes(wujiangshenghongqiuTX)g.assetManager:loadRes"common/wjlihuisjTX_renwu"end function removeRes(a)g.assetManager:removeRes(
wujiangshenghongqiuTX)g.assetManager:removeRes"common/wjlihuisjTX_renwu"end _B(_M,"regNote",1430,"removeNote",841,
"onBagChange",187)function initLayout(a)a.panel=g.baseJsonUI:new"UI_pet_breach"a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_heroname=a.panel:getUIByName"Label_heroname"a.panel_wujianglihui
=a.panel:getUIByName"Panel_wujianglihui"a.panel_attr_after=a.panel:getUIByName"Panel_attr_after"a.button_breach=a.panel:getUIByName
"Button_breach"a.button_breach:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)if a.button_breach and a.button_breach.clone then local qb=a.button_breach:clone()local px,py=a.button_breach:getPosition()a.button_breach:setPosition(ccp(px-95,py))qb:setName("Button_quickBreach")qb:setPosition(ccp(px+95,py))qb:setTitleText("Tăng nhanh")qb:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)qb:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED then a:onQuickBreach()end end)a.button_breach:getParent():addChild(qb,10)a.btn_quickBreach=qb end a.button_yulan=a.panel:getUIByName
"Button_yulan"a.panel_cover=a.panel:getUIByName"Panel_cover"a.panel_des=a.panel:getUIByName"Panel_des"a.label_tupojiedian
=a.panel:getUIByName"Label_tupojiedian"a.label_jiediandesc=a.panel:getUIByName"Label_jiediandesc"g.util.addLabelStrokeHex(
a.label_tupojiedian,"000000")g.util.addLabelStrokeHex(a.label_jiediandesc,"000000")a.label_num1=a.panel:getUIByName
"Label_num1"a.label_num2=a.panel:getUIByName"Label_num2"a.panel_item1=a.panel:getUIByName"Panel_item1"a.panel_item2=a.panel:getUIByName
"Panel_item2"a.label_level_before=a.panel:getUIByName"Label_level_before"a.label_level_after=a.panel:getUIByName
"Label_level_after"a.label_upgrade_condition=a.panel:getUIByName"Label_upgrade_condition"for b=1,4 do a[
"label_attr_name"..b]=a.panel:getUIByName("Label_attr_name"..b)a["label_attr_before"..b]=a.panel:getUIByName(
"Label_attr_before"..b)a["label_attr_after"..b]=a.panel:getUIByName("Label_attr_after"..b)end a:initSlot()a:updateValue()
a:updateMaterials()end function initSlot(a)local b=HeroProgressItemSlot:new()b:regUi(a.panel_item1)a.slot_item=b local c
=HeroProgressItemSlot:new()c:regUi(a.panel_item2)a.slot_item2=c end function initRotateList(a)local b=a.item.dbItem.break_level
a.astrolabeListLen=b a._astrolabeListItemAdapter=BaseRotateList:new(a:getTouchPriority()-1,{240,125,350,350})a.panel_wujianglihui:addChild(
a._astrolabeListItemAdapter)a._astrolabeListItemAdapter:setScrollingScale(.6,1)a._astrolabeListItemAdapter:setScrollingReSpeed(
10)a._astrolabeListItemAdapter:setScrollingMoveMultipleAngle(true)a._astrolabeListItemAdapter:setIsCirculation(true)a._astrolabeListItemAdapter:regCb(
a._moveCb,a,a._moveEndCb,a)a._astrolabeListItemAdapter:regUI(PetBreakRotateItem,360/b,220,80)local c={}for d=1,b do
table.insert(c,{level=d,itemInfo=a.item})end a._astrolabeListItemAdapter:resetData(c)local e=a.item.break_level local f=
math.min(a.item.break_level+1,b)a._astrolabeListItemAdapter:jumpToIndex(f)end function updateMaterials(a)local b=a.item.dbItem.break_level
local c=a.item.break_level local d=c+1 local e local f=true if d<=a.item.dbItem.break_level then e=d end if e then local
h=a.item.dbItem.break_cost1[e]local i,j=h[1],h[2]local k=g.mainData.bagData:getNumByTempId(i)a.slot_item:addContent(i)a.label_num1:setText(
string.format("%s/%s",k,j))if k<j then a.label_num1:setColor(ccc3(0xdc,0x37,0x37))f=false else a.label_num1:setColor(
ccc3(0xce,0xba,0xad))end local l=a.item.dbItem.break_cost2[e]local m,n=l[1],l[2]local o=a.proxy:getPetItemMaterialNum(m,
a.item)a.slot_item2:addContent(m)a.label_num2:setText(string.format("%s/%s",o,n))if o<n then a.label_num2:setColor(ccc3(
0xdc,0x37,0x37))f=false else a.label_num2:setColor(ccc3(0xce,0xba,0xad))end else a.panel_item1:setVisible(false)a.panel_item2:setVisible(
false)end a.materialOk=f end function updateValue(a)a.label_heroname:setText(a.item.dbItem.name)local b=a.item.dbItem.quality
if b>6 then b=6 end local c=ccc3(g.qualityColourConst.getColourByQualityId(b))a.label_heroname:setColor(c)a.label_level_before:setColor(
c)a.label_level_after:setColor(c)local d=a.item.dbItem.break_level local e=a.item.break_level local f=e+1 local h if f<=
d then h=f end local i=PetBreakUtil:getAttr(a.item.dbItem,a.item,e)a.attrMap_before=i local j=a.item:getShowBaseAttr()
for k=1,4 do local l=j[k]local m=g.databaseManager.affixReader:getName(l)a["label_attr_name"..k]:setText(m)a[
"label_attr_before"..k]:setText(i[l])end local n if e+1>=d then n=a.item.dbItem.after_id end if h then local o if n then
local p=g.databaseManager.petInfoReader:getRowById(n)o=PetBreakUtil:getAttr(p,a.item,0)else o=PetBreakUtil:getAttr(a.item.dbItem,
a.item,e+1)end a.attrMap_after=o for q=1,4 do local r=j[q]a["label_attr_after"..q]:setText(o[r])end local s=(a.proxy.upgrade_limit[
a.item.dbItem.quality]or{})[f]or{0,0}if a.item.reinforce_level>=s[1]and a.item.progress_level>=s[2]then a.label_upgrade_condition:setText
" "else a.label_upgrade_condition:setText(string.format(lang"translate_1591",s[1],s[2]))end else a.panel_attr_after:setVisible(
false)a.label_upgrade_condition:setText(lang"translate_869")a.label_upgrade_condition:setColor(ccc3(0xce,0xba,0xad))end
local t=a.item.dbItem.quality local u if t==5 then u=lang"translate_863"elseif t>=6 then u=lang"translate_864"end a.label_level_before:setText(
string.format(u,e))a.label_level_after:setText(string.format(u,e+1))a:updateButtonYulan()a:updateDes()end function
updateButtonYulan(a)if a.item.dbItem.after_id then a.button_yulan:setVisible(true)else a.button_yulan:setVisible(false)
end end function updateDes(a)local b=a.item.dbItem.quality local c=a.item.break_level+1 if b==5 then a.label_tupojiedian:setText(
lang"translate_1592")a.label_jiediandesc:setText(lang"translate_1593")elseif b==6 then local d=g.util.getYByX(a.item.dbItem.break_des,
c)if d then a.label_tupojiedian:setText(string.format(lang"translate_1594",d[1]))a.label_jiediandesc:setText(d[2])else a.label_tupojiedian:setText
""a.label_jiediandesc:setText""end end end function addLihuiSprite(a)a.petArmatrueView=PetArmatureView:new()if a.item.dbItem.lh_id
then a.petArmatrueView:addLihui(a.item.dbItem.lh_id)else a.petArmatrueView:addArmature(a.item.dbItem.motion_id)end a.petArmatrueView:setPositionY(
-20)a._astrolabeListItemAdapter:insertFixedCell(a.petArmatrueView)end function createTabSound(a)local b={}b.Button_back=
g.soundConst.SOUND_UI_NORMAL_BACK b.Button_breach=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_state=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_yulan=g.soundConst.SOUND_UI_NORMAL_CLICK b.Panel_item1=58 b.Panel_item2=58 return b end function
createEventTable(a)local b={}b.Button_back=function()a:close()end b.Button_breach=function()a:onButtonBreach()end b.Button_state
=function()g.moduleManager.open(g.panelNameConst.introductionPanel,43)end b.Button_yulan=function()a:onButtonYulan()end
b.Panel_item1=function()a:onPanelItem1()end b.Panel_item2=function()a:onPanelItem2()end return b end function
onPanelItem1(a)local b=a.item.break_level g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a.item.dbItem.break_cost1[
b+1][1]})end function onPanelItem2(a)local b=a.item.break_level g.moduleManager.open(g.panelNameConst.bagGuidePanel,{
type="item",data=a.item.dbItem.break_cost2[b+1][1]})end function setCanOperate(a,b)b=true a._astrolabeListItemAdapter:setTouchEnabled(
b)a.button_breach:setTouchEnabled(b)end function onButtonYulan(a)if a.item.dbItem.after_id then g.moduleManager.open(g.panelNameConst.petInfoTips,{
petId=a.item.dbItem.after_id,type=2})end end function onButtonBreach(a)local b=a.item.break_level local c=b+1 local d if
c<=a.item.dbItem.break_level then d=c end if not d then g.alertSuspend:showAlert(lang"translate_869")return end if not a.materialOk
then g.alertSuspend:showAlert(lang"translate_1595")return end local e=a.proxy.upgrade_limit[a.item.dbItem.quality][c]if
a.item.reinforce_level<e[1]then g.alertSuspend:showAlert(string.format(lang"translate_720",e[1]))return end if a.item.progress_level
<e[2]then g.alertSuspend:showAlert(string.format(lang"translate_1596",e[2]))return end a.quality_old=a.item.dbItem.quality
a.level_old=a.item.break_level a.attrMap_before_temp=a.attrMap_before a.attrMap_after_temp=a.attrMap_after a:setCanOperate(
false)local f=function(b)a:showRotateItemOK(a.level_old+1,b)a:updateValue()end a.proxy:sendBreakPet(a.item,f)end function onQuickBreach(a)if a._quickBreach then return end if not a.item then return end a._quickBreach=true a._quickBreachSteps=0 a:setCanOperate(false)local function done()local n=a._quickBreachSteps or 0 a._quickBreach=false if not tolua.isnull(a.panel)then a:setCanOperate(true)a:updateValue()end if n>0 then g.alertSuspend:showAlert("Đã đột phá nhanh +"..n.." bậc!")end end local function step()if tolua.isnull(a.panel)or not a.item or a._quickBreachSteps>=30 then done()return end local b=a.item.break_level local c=b+1 if c>a.item.dbItem.break_level then if a._quickBreachSteps==0 then g.alertSuspend:showAlert(lang"translate_869")end done()return end if not a.materialOk then if a._quickBreachSteps==0 then g.alertSuspend:showAlert(lang"translate_1595")end done()return end local e=a.proxy.upgrade_limit[a.item.dbItem.quality][c]if a.item.reinforce_level<e[1]then if a._quickBreachSteps==0 then g.alertSuspend:showAlert(string.format(lang"translate_720",e[1]))end done()return end if a.item.progress_level<e[2]then if a._quickBreachSteps==0 then g.alertSuspend:showAlert(string.format(lang"translate_1596",e[2]))end done()return end a.proxy:sendBreakPet(a.item,function(chg)a._quickBreachSteps=(a._quickBreachSteps or 0)+1 if not tolua.isnull(a.panel)then if chg then if a.petArmatrueView then a.petArmatrueView:dispose()end if a._astrolabeListItemAdapter then a._astrolabeListItemAdapter:dispose()a._astrolabeListItemAdapter:removeFromParentAndCleanup(true)end a:initRotateList()a:addLihuiSprite()end a:updateValue()end step()end)end step()end
function showRotateItemOK(a,b,c)local d=a.astrolabeListLen or(a.item and a.item.dbItem and a.item.dbItem.break_level)or
1 for e=1,d do local f=a._astrolabeListItemAdapter:getCellByIndex(e)if f then f:updateState(b>=e)end end a:showUpgradeOkPanel(
c)if c then if a.petArmatrueView then a.petArmatrueView:dispose()end if a._astrolabeListItemAdapter then a._astrolabeListItemAdapter:dispose()
a._astrolabeListItemAdapter:removeFromParentAndCleanup(true)end a:initRotateList()a:addLihuiSprite()else a._astrolabeListItemAdapter:jumpToIndex(
math.min(b+1,d))end a:setCanOperate(true)end function onScrollFinish(a,b,c)local d=a.astrolabeListLen local e=function()
a:showUpgradeOkPanel(c)if c then a.petArmatrueView:dispose()a._astrolabeListItemAdapter:dispose()a._astrolabeListItemAdapter:removeFromParentAndCleanup(
true)a:initRotateList()a:addLihuiSprite()else a._astrolabeListItemAdapter:jumpToIndex(math.min(b+1,d))end a:setCanOperate(
true)end local f=function()UIEffectUtil:playArmatureOnce("wjlihuisjTX_renwu",nil,ccp(20,140),1,a.petArmatrueView,1,e)
AudioEngine.playEffectByID(507)for c=1,d do local f=a._astrolabeListItemAdapter:getCellByIndex(c)f:updateState(b>=c)end
end UIEffectUtil:playArmatureOnce("wujiangshenghongqiuTX",nil,ccp(0,-30),1,a.panel_wujianglihui,2,f)AudioEngine.playEffectByID(
437)end function showUpgradeOkPanel(a,b)local c={}c.item=a.item c.break_after_id=b c.attr_before=a.attrMap_before_temp c.attr_after
=a.attrMap_after_temp c.level=a.level_old c.quality=a.quality_old local d=c.item c.item=nil c.item=d g.moduleManager.open(
g.panelNameConst.petBreakOkPanel,c)end function getName(a)return g.panelNameConst.petBreakPanel end end)_R(
"game/modules/pet/petBreak/PetBreakRotateItem",function(...)module(...,_SU"BaseListViewCell",_PS)PetBreakUtil=_RM
"pet.petBreak.PetBreakUtil"UIEffectUtil=_RU"UIEffectUtil"_B(_M,"ctor",1015)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_pet_breach_rotate_item")a:addChild(a.panel)a.label_des=a.panel:getUIByName("Label_des")a.image_ball=a.panel:getUIByName(
"Image_ball")a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())g.util.addLabelStrokeHex(
a.label_des,"11223b")UIEffectUtil:playFloat(a.image_ball,ccp(0,-5),ccp(0,5),0.85)end function setData(a,b,c)super.setData(
a,b,c)a.itemInfo=b["itemInfo"]a.level=b["level"]local d=nil local e=a.itemInfo.dbItem["quality"]if e>6 then e=6 end if(e
==5)then d=lang("translate_863")elseif(e>=6)then d=lang("translate_864")end a.label_des:setText(string.format(d,b[
"level"]))local f=ccc3(g.qualityColourConst.getColourByQualityId(e))a.label_des:setColor(f)if(e==5)then a.image_ball:loadTexture(
"jsonUI/publicSource/button/public_button_chengtupo.png")elseif(e==6)then a.image_ball:loadTexture(
"jsonUI/publicSource/button/public_button_hongtupo.png")end if(a.itemInfo["break_level"]<b["level"])then g.util:shader(a.panel,
1,true)else g.util:shader(a.panel,0,true)a.label_des:setVisible(true)end end _B(_M,"updateState",5071,"createTabSound",
1982,"createEventTable",2650)function onImage(a)local b=a.itemInfo.dbItem.break_level local c=a.level-1 local d=c+1
local e=d local f=a.itemInfo:getShowBaseAttr()local h=PetBreakUtil:getAttr(a.itemInfo.dbItem,a.itemInfo,c)local i=nil
local j=nil if(a.level>=b)then j=a.itemInfo.dbItem["after_id"]end if(j)then local k=g.databaseManager.petInfoReader:getRowById(
j)i=PetBreakUtil:getAttr(k,a.itemInfo,0)else i=PetBreakUtil:getAttr(a.itemInfo.dbItem,a.itemInfo,c+1)end local l={
attrMap_before=h,attrMap_after=i,level=c,itemInfo=a.itemInfo,break_after_id=j}g.moduleManager.open(g.panelNameConst.petBreakAttrPanel,
l)end end)_R("game/modules/pet/petBreak/PetBreakUtil",function(...)module(...,seeall("lib.Class"),_PS)ATTR_PARSE={}
ATTR_PARSE[9]=1 ATTR_PARSE[4]=2 ATTR_PARSE[5]=3 ATTR_PARSE[1]=4 function getAttr(a,b,c,d)local e={}for f,g in ipairs(b[
"base_ids"])do local h=g[1]e[h]=a:calculateAttrBase(b,h,c.reinforce_level,c.progress_level,d)end return e end function
calculateAttrBase(a,b,c,d,e,f)local g=b["attrBaseMap"][c]or 0 local h if b["quality"]==5 and f~=0 then h=b[
"break_grow_add"][f][ATTR_PARSE[c]]or 0 else h=b["attrGrowMap"][c]or 0 end local i=b["attrProgressAddMap"][c]or 0 local
j=(g+(d-1)*h+(e-1)*i)if b["quality"]==6 and f~=0 then j=j+f*b["attrBreakMap"][c]end return j end end)_R(
"game/modules/pet/petBreak/component/PetBreakAttrItemAttr",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152)
function initLayout(a)a.panel=g.baseJsonUI:new("UI_pet_breach_tupodesc_attr")a:addChild(a.panel)a:setSize(a.panel:getSize())
end function setData(a,b)a.data=b a.panel:getUIByName("Label_level_before"):setText(b["level"])a.panel:getUIByName(
"Label_level_after"):setText(b["level"]+1)local c=a.data.itemInfo:getShowBaseAttr()for d=1,4 do local e=c[d]local f=g.databaseManager.affixReader:getName(
e)a.panel:getUIByName("Label_attr_name"..d):setText(f)a.panel:getUIByName("Label_attr_before"..d):setText(a.data[
"attrMap_before"][e])a.panel:getUIByName("Label_attr_after"..d):setText(a.data["attrMap_after"][e])end end _B(_M,
"createInstance",239)end)_R("game/modules/pet/petBreak/component/PetBreakAttrItemGift",function(...)module(...,_SU
"BaseUI",_PS)PetBreakInfoItemGiftItem=_RM"pet.petBreak.component.PetBreakInfoItemGiftItem"_B(_M,"ctor",152)function
initLayout(a)a.panel=g.baseJsonUI:new("UI_pet_breach_tupodesc_tianfu")a:addChild(a.panel)a.titlePanel=a.panel:getUIByName(
"Panel_4")a._container=a.panel:getUIByName("Panel_container")end _B(_M,"createInstance",239)function setId(a,b,c)a._container:removeAllChildrenWithCleanup(
true)local d=1 local e=0 local f=PetBreakInfoItemGiftItem:new()local g=0 f:setSkillId(b,g,c)f:setPosition(ccp(0,e))e=e+
135 a._container:addChild(f)a.titlePanel:setPositionY(e)local h=10 a:setSize(CCSize(a.panel:getSize().width,e+a.titlePanel:getSize().height
+h))end end)_R("game/modules/pet/petBreak/component/PetBreakAttrItemPinzhi",function(...)module(...,_SU"BaseUI",_PS)
BaseItemIcon=_RS"itemIcon.MaterialIcon"_B(_M,"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_pet_breach_tupodesc_pinzhi")a:addChild(a.panel)a:setSize(a.panel:getSize())end function setData(a,b)a.data=b local c
=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,b.itemInfo.templateId,1,g.priceTypeConst.TYPE_4,false,g.priceTypeConst.TIPS_TYPE_CLICK,
true)a.panel:getUIByName("Panel_hero_before"):addChild(c)local d=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,
b.break_after_id,1,g.priceTypeConst.TYPE_4,false,g.priceTypeConst.TIPS_TYPE_CLICK,true)a.panel:getUIByName(
"Panel_hero_after"):addChild(d)end _B(_M,"createInstance",239)end)_R(
"game/modules/pet/petBreak/component/PetBreakAttrItemSkill",function(...)module(...,_SM
"pet.component.attr.PetInfoItemSkill",_PS)function setDbItem(a,b)local c=b["skills"][1]local d={}d[c]=1 a:addSkillItem({
c},d)end end)_R("game/modules/pet/petBreak/component/PetBreakInfoItemGiftItem",function(...)module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152,"initLayout",4915)function setSkillId(a,b,c,d)a.record=g.databaseManager.skillPetReader:getRowById(b)
local e=nil if(c>0)then e=ccc3(0x2f,0xf1,0x35)else e=ccc3(0xff,0xf8,0xd0)end a.titleLab:setColor(e)a.titleLab:setText(a.record[
"name"])local f=g.richTextConst local h={}local i local j if d==5 then j=lang("translate_1589")elseif d==6 then j=lang(
"translate_1590")elseif d==7 then j=lang("translate_2547")elseif d==8 then j=lang("translate_2548")end if(c==0)then
local k=a.record["skill_level_up_require"][1]i={type=f.TYPE_NORMAL_TEXT,text=string.format(j,k[2]),color=ccc3(0xec,0xd7,
0xb7)}table.insert(h,i)end i={type=f.TYPE_NORMAL_TEXT,text=a.record["des"],color=e}table.insert(h,i)local l={fontSize=22}
local m=g.richTextUtil:createRichTextFromTable(h,CCSize(425,0),l)m:setAnchorPoint(ccp(0,0))m:setPosition(ccp(15,90))a:addChild(
m)end _B(_M,"getSkillValue",4143,"getSkillDes",6262,"createInstance",239)end)_R("game/modules/pet/PetBookPanel",function(
...)module(...,seeall("ui.BasePanel"),package.seeall)PetBookItem=require("game.modules.pet.component.PetBookItem")
PetBookEmptyItem=require("game.modules.pet.component.PetBookEmptyItem")PetBookData=g.mainData.petBookData function ctor(
self,options,args)super.ctor(self)self:initLayout()self:init()end function initLayout(self)self.panel=g.baseJsonUI:new(
"UI_pet_handbook")self:addWidget(self.panel)self.panel:addEvent(self:createEventTable())self.panel:addTouchBeginSoundMap(
self:createTabSound())self.listView=self.panel:getUIByName("ListView_pet")end function init(self)local list=(PetBookData
and PetBookData._suitData)or(g.mainData and g.mainData.petBookData and g.mainData.petBookData._suitData)or{}for _,record
in ipairs(list)do local item=PetBookItem:new()item:setData(record)self.listView:pushBackCustomItem(item)end self.listView:pushBackCustomItem(
PetBookEmptyItem:new())end function createEventTable(self)local t={}t["Button_exit"]=function()self:close()end t[
"Button_attr"]=function()self:onButtonAttr()end return t end function createTabSound(self)local t={}t["Button_exit"]=4 t[
"Button_attr"]=2 return t end function onButtonAttr(self)g.moduleManager.open(g.panelNameConst.petBookAttrPanel)end
function getName(self)return g.panelNameConst.petBookPanel end end)
