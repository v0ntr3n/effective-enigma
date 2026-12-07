local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/heroSpirit/SpiritAutoStrengthPanel",function(...) module(...,_SU"BasePanel",_PS)SpiritProxy=_RM"heroSpirit.SpiritProxy"FormationUtil=_RM"heroFormation.FormationUtil"SpiritItemIcon=_RS"itemIcon.SpiritItemIcon"SpiritUtil=_RM"heroSpirit.SpiritUtil"item=nil is_select_zi=nil is_select_cheng=nil material_num=nil select_material=nil
function ctor(a,b,c)super.ctor(a,b,c)a.item=c a.proxy=SpiritProxy:ins()a:initMateril()a:initLayout()local d=a.item:getReinforceMax()local e=g.costManager:getNumByType(g.priceTypeConst.SPIRIT_COIN)local f=g.databaseManager.levelUpExpReader:getLevelByTotalExp(e+a.item.reinforce_exp,a.item.reinforce_level,a.item.dbItem.en_id)local h=math.min(d,f)if h>a.item.reinforce_level then a._toLevel=h a:_freshView()end end
function initMateril(a)a._toLevel=a.item.reinforce_level end
function updateQualitySelectNum(a,b)if b<=4 then a["num_select"..b]=a["num_select"..b]+1 end end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_spirit_BatchChoice"a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.image_icon=a.panel:getUIByName"Image_icon"a.label_level1=a.panel:getUIByName"Label_level1"a.label_level2=a.panel:getUIByName"Label_level2"a.label_name=a.panel:getUIByName"Label_name"a.label_exp=a.panel:getUIByName"Label_exp"a.label_num=a.panel:getUIByName"Label_num"a.image_select_zi=a.panel:getUIByName"Image_6"a:setOutSideClose(true)a.label_name:setText(a.item.dbItem.name)local b=ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem.quality))a.label_name:setColor(b)a.label_level1:setText(a.item.reinforce_level)a.label_level2:setText(a.item.reinforce_level)a.label_exp:setText(0)a.label_num:setText(0)a.panel:getUIByName"Label_spiritexp":setText(g.mainData.userdata:getSpiritCoin())local c=SpiritItemIcon:new()c:setItemInfo(a.item,120)a.image_icon:addChild(c)a.is_select_zi=false a.is_select_cheng=false a.image_select_zi:setVisible(a.is_select_zi)for d=1,4 do a.panel:getUIByName("Label_num"..d):setText(a["num_"..d])end end
function createEventTable(a)local b={}b.Button_add=function()a:onButtonAdd(1)end b.Button_add10=function()a:onButtonAdd(10)end b.Button_reduce=function()a:onButtonReduce(1)end b.Button_reduce10=function()a:onButtonReduce(10)end b.Button_cancel=function()a:onButtonCancel()end b.Button_confirm=function()a:onButtonConfirm()end return b end
function createTabSound(a)local b={}b.Button_add=64 b.Button_add10=64 b.Button_reduce=64 b.Button_reduce10=64 b.Button_cancel=2 b.Button_confirm=2 return b end
function onButtonConfirm(a)local b=a._toLevel-a.item.reinforce_level a.proxy:sendOneKeyReinforceSpirit(a.item,b)a:close()end
_B(_M,"onButtonCancel",143)
function onButtonAdd(a,b)local c=a.item:getReinforceMax()if a._toLevel==c then g.alertSuspend:showAlert(lang"translate_2188")return end local d=a._toLevel+b d=math.min(d,c)local e=g.costManager:getNumByType(g.priceTypeConst.SPIRIT_COIN)local f=g.databaseManager.levelUpExpReader:getLevelByTotalExp(e+a.item.reinforce_exp,a.item.reinforce_level,a.item.dbItem.en_id)d=math.min(d,f)if d==a._toLevel then g.alertSuspend:showAlert(lang"translate_2189")return end a._toLevel=d a:_freshView()end
function onButtonReduce(a,b)a._toLevel=a._toLevel-b if a._toLevel<=a.item.reinforce_level then a._toLevel=a.item.reinforce_level end a:_freshView()end
function _freshView(a)a.label_level2:setText(a._toLevel)local b=g.databaseManager.levelUpExpReader:getTotalExpByIdAndLevel(a.item.dbItem.en_id,a._toLevel)-a.item.reinforce_exp if b<0 then b=0 end a.label_exp:setText(b)a.label_num:setText(a._toLevel-a.item.reinforce_level)end
function getName(a)return g.panelNameConst.spiritAutoStrengthPanel end
_B(_M,"clear",2) end)
_R("game/modules/heroSpirit/SpiritBookAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
SpiritBookData=g.mainData.spiritBookData
SpiritBookInfoItemAttr=_RM"heroSpirit.component.attr.SpiritBookInfoItemAttr"
SpiritBookInfoItemGift=_RM"heroSpirit.component.attr.SpiritBookInfoItemGift"
SpiritBookInfoLvLimit=_RM"heroSpirit.component.attr.SpiritBookInfoLvLimit"
_B(_M,"ctor",3268)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_spirit_handbook_attr")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_attr")
end
function addDataToUI(a)
local b=SpiritBookData.attrMap
for c,d in pairs(b)do
local e=a:createItem(c,d)
a.listView:pushBackCustomItem(e)
end
end
function addDataToUI(a)
a:removeItem()
a.spiritBookInfoItemAttr=SpiritBookInfoItemAttr:new()
a.spiritBookInfoItemAttr:setData()
a.listView:pushBackCustomItem(a.spiritBookInfoItemAttr)
a.spiritBookInfoItemGift=SpiritBookInfoItemGift:new()
a.spiritBookInfoItemGift:setData()
a.listView:pushBackCustomItem(a.spiritBookInfoItemGift)
a.spiritBookInfoLvLimit=SpiritBookInfoLvLimit:new()
a.spiritBookInfoLvLimit:setData()
a.listView:pushBackCustomItem(a.spiritBookInfoLvLimit)
end
_B(_M,"removeItem",1305)
function getName(a)return g.panelNameConst.spiritBookAttrPanel end end)
_R("game/modules/heroSpirit/SpiritBookComp",function(...) module(...,_SU"BaseUI",_PS)
ListViewUnfixedWidthDto=_RS"ListViewUnfixedWidthDto"
ListViewUnfixedWidthAdapter=_RU"listViewAdapter.listViewUnfixedWidthAdapter.ListViewUnfixedWidthAdapter"
SpiritBookItem=_RM"heroSpirit.component.SpiritBookItem"
SpiritBookEmptyItem=_RM"heroSpirit.component.SpiritBookEmptyItem"
SpiritBookData=g.mainData.spiritBookData
_B(_M,"ctor",3754)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_spirit_handbook_comp")
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.bookLV=a.panel:getUIByName("ListView_book")
a.resetTimesLab=a.panel:getUIByName("Label_reset_times")
a.left=a.panel:getUIByName("Image_left")
a.right=a.panel:getUIByName("Image_right")
a.label_all_star=a.panel:getUIByName("Label_all_star")
end
function init(a)
local b=30
local c=50
local d=150
a.bookLVA=ListViewUnfixedWidthAdapter:new()
a.bookLVA:regUI(a.bookLV,nil,0,1)
a.bookLVA:regCellCreater(a.unfixedCellCreater,a)
local e=function(b,c)
if c==SCROLLVIEW_EVENT_SCROLL_END then
if a.bookLVA:getPercent()<1 then
a.left:setVisible(false)
a.right:setVisible(true)
elseif a.bookLVA:getPercent()>99 then
a.left:setVisible(true)
a.right:setVisible(false)
else
a.left:setVisible(true)
a.right:setVisible(true)
end
end
end
a.bookLVA:regScorllViewEventCb(e)
local f={}
for g,h in ipairs(SpiritBookData._suitData)do
local i=ListViewUnfixedWidthDto:new()
local j=#h.spirit_tid
i:setData(h)
i:setCellWidth((j-1)*b+d*j+c*2)
table.insert(f,i)
end
local k=ListViewUnfixedWidthDto:new()
k:setData({})
k:setCellWidth(444)
table.insert(f,k)
a.bookLVA:resetData(f)
a.datalist=f
a:refreshResetTimes()
end
function unfixedCellCreater(a,b,c)
local d
if c._data.id then
d=1
else
d=2
end
local e=a.bookLVA:getCellByCellTypeFromPool("type_"..d)
if e~=nil then
return e
end
if d==1 then
e=SpiritBookItem:new()
else
e=SpiritBookEmptyItem:new()
end
e:setCellType("type_"..d)
return e
end
_B(_M,"createEventTable",2598,"createTabSound",1314,"onButtonAttr",1175,"createInstance",239,"dispose",2807)
function regNote(a)
regNotification(g.noteConst.SPIRITBOOK_STARUP,a.onStarUp,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)
regNotification(g.noteConst.SPIRITBOOK_REFRESH_RESET_TIMES,a.refreshResetTimes,a)
end
function removeNote(a)
removeNotification(g.noteConst.SPIRITBOOK_STARUP,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
removeNotification(g.noteConst.SPIRITBOOK_REFRESH_RESET_TIMES,a)
end
function onStarUp(a,b)
local c=30
local d=50
local e=150
local f=ListViewUnfixedWidthDto:new()
local g=SpiritBookData._suitData[b.data]
local h=#g.spirit_tid
f:setData(g)
f:setCellWidth((h-1)*c+e*h+d*2)
a.bookLVA:changeDataAtIndex(b.data,f)
a:refreshResetTimes()
a:setAllStar()
end
function setAllStar(a)
local b=0
a.label_all_star:setText(b)
if not SpiritBookData._suitData then
return
end
for c,d in ipairs(SpiritBookData._suitData)do
b=b+d.star
end
a.label_all_star:setText(b)
end
_B(_M,"bagUpdate",2726)
function refreshResetTimes(a)
local b=g.mainData.userdata.currentConfig["spirit_book_reset_times"]
a.resetTimesLab:setText(string.format("%d/%d",b-SpiritBookData._resetCount,b))
end end)
_R("game/modules/heroSpirit/SpiritBookPanel",function(...) module(...,_SU"BasePanel",_PS)
SpiritBookItem=_RM"heroSpirit.component.SpiritBookItem"
SpiritBookEmptyItem=_RM"heroSpirit.component.SpiritBookEmptyItem"
SpiritBookData=g.mainData.spiritBookData
_B(_M,"ctor",2504)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_spirit_handbook")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.listView=a.panel:getUIByName("ListView_spirit")
end
function init(a)
local b=(SpiritBookData and SpiritBookData._suitData)or{}
for c,d in ipairs(b)do
local e=SpiritBookItem:new()
e:setData(d)
a.listView:pushBackCustomItem(e)
end
a.listView:pushBackCustomItem(SpiritBookEmptyItem:new())
end
_B(_M,"createEventTable",4197,"createTabSound",2275,"onButtonAttr",1175)
function getName(a)return g.panelNameConst.spiritBookPanel end end)
_R("game/modules/heroSpirit/SpiritBookResetPanel",function(...) module(...,_SU"BasePanel",_PS)
DecomposeGainItemCell=_RM"decompose.getRewardTip.DecomposeGainItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SpiritBookUtil=_RM"heroSpirit.SpiritBookUtil"
SpiritBookData=g.mainData.spiritBookData
_B(_M,"ctor",2789)
function init(a)
a.panel=g.baseJsonUI:new("UI_spirit_handbook_reset")
a.listview=a.panel:getUIByName("ListView_reset")
a.costLab=a.panel:getUIByName("Label_cost")
a.cancelBtn=a.panel:getUIByName("Button_cancel")
a.confirmBtn=a.panel:getUIByName("Button_confirm")
a:addWidget(a.panel)
a.cancelBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.confirmBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a:setOutSideClose(true)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a.listview:setDirection(1)
a._listViewAdapter:regUI(a.listview,DecomposeGainItemCell,130,0,4,110,20)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setDataToUI()
end
function setDataToUI(a)
local b=a.initData
local c=g.databaseManager.spiritBookReader:getRowById(b.id)
a.costLab:setText(c.reset_cost[1][3])
local d=SpiritBookUtil.getAllStarRes(b.id,b.star)
a.resList=d
a._listViewAdapter:resetData(d)
end
_B(_M,"setListViewPos",6295)
function createTabEvent(a)
local b={}
b["Button_cancel"]=function()a:close()end
b["Button_confirm"]=function()
SpiritBookData:sendResetStar(a.initData,a.resList)
end
return b
end
_B(_M,"createTabSound",3342,"dispose",2)
function getName(a)return g.panelNameConst.spiritBookResetPanel end end)
_R("game/modules/heroSpirit/SpiritBookStarPreviewPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SpiritBookStarPreviewItem=_RM"heroSpirit.component.SpiritBookStarPreviewItem"
_B(_M,"ctor",2790)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_spirit_handbook_starPreview_panel")
a:addWidget(a.panel)
a:initComp()
a:setOutSideClose(true,false)
end
function initComp(a)
local b=a.panel:getUIByName("ListView_starPreview")
b:setDirection(1)
b:setTouchEnabled(true)
b:setBounceEnabled(true)
a.starPreviewLVA=ListViewWithBaseCellAdapter:new()
a.starPreviewLVA:regUI(b,SpiritBookStarPreviewItem,40,5,1,760,0)
local c=g.databaseManager.spiritBookReader:getRowById(a.initData)
a.starPreviewLVA:resetData(c.spirit_star_consume)
end
function getName(a)return g.panelNameConst.spiritBookStarPreviewPanel end
_B(_M,"clear",2257) end)
_R("game/modules/heroSpirit/SpiritBookStarUpPanel",function(...) module(...,_SU"BasePanel",_PS)
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
SpiritBookData=g.mainData.spiritBookData
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
_B(_M,"ctor",2503)
function init(a)
a.panel=g.baseJsonUI:new("UI_spirit_handbook_starUp_panel")
a:addWidget(a.panel)
a:initPanel()
a:setData(a.initData)
a:setOutSideClose(true)
a:regNote()
end
function initPanel(a)
a.starPnl=a.panel:getUIByName("Panel_star")
a.starNextPnl=a.panel:getUIByName("Panel_starNext")
a.allFormationStarNum=a.panel:getUIByName("Label_formationStarNum")
a.starUpBtn=a.panel:getUIByName("Button_starUp")
a.suitNameLab=a.panel:getUIByName("Label_suit_name")
a.giftImg=a.panel:getUIByName("Image_giftUnlock")
a.giftName=a.panel:getUIByName("Label_giftName")
a.giftDes=a.panel:getUIByName("Label_giftDes")
a.lvLimitImg=a.panel:getUIByName("Image_lvLimit")
a.lvLimitLv=a.panel:getUIByName("Label_lvLimitLv")
a.starUpBtn:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.attrUI={}
a.costUI={}
for b=1,3 do
local c={}
c.bg=a.panel:getUIByName(string.format("Image_attr%d_bg",b))
c.attr=a.panel:getUIByName("Label_attr"..b)
c.attrNext=a.panel:getUIByName("Label_attrNext"..b)
c.name=a.panel:getUIByName("Label_attrName"..b)
table.insert(a.attrUI,c)
end
for d=1,4 do
local e={}
e.costPnl=a.panel:getUIByName("Panel_cost"..d)
e.num=a.panel:getUIByName("Label_num"..d)
table.insert(a.costUI,e)
end
a.star1=PetAdvanceStarView:new()
a.star2=PetAdvanceStarView:new()
a.star1:regUI(a.starPnl,-15,nil,-12,-15,30,30)
a.star2:regUI(a.starNextPnl,-15,nil,-12,-15,30,30)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b)
local c=clone(b.attrMap,true)
local d=g.databaseManager.spiritBookReader:getRowById(b.id)
local e=g.databaseManager.spiritBookStarReader:getRowById(d.spirit_star_consume[b.star+1])
SpiritBookData:_addAttrs(e["star_suit_attr"],c)
a.suitNameLab:setText(d.name)
a.star1:setStarNum(b.star)
a.star2:setStarNum(b.star+1)
local f=g.databaseManager.affixReader
local h=SpiritBookData:createShowTable(c)
for i=1,3 do
local j=a.attrUI[i]
if h[i]then
local k=h[i][1]
j.bg:setVisible(true)
j.attr:setText(string.format("%s%%",(b.attrMap[k]or 0)/100))
j.attrNext:setText(string.format("%s%%",h[i][2]/100))
j.name:setText(lang("ui_1165")..f:getName(k))
else
j.bg:setVisible(false)
end
end
a:refreshCostItem()
local l=SpiritBookData.totalStar
local m=SpiritBookData:getUnlockGift(l+1)
if m then
a.giftData=m
a.giftImg:setVisible(true)
a.giftName:setText(m.name)
a.giftDes:setText(m.des)
else
a.giftImg:setVisible(false)
end
local n=SpiritBookData.lvLimitMap[l+1]
if n then
a.lvLimit=n
a.lvLimitImg:setVisible(true)
a.lvLimitLv:setText(n)
else
a.lvLimitImg:setVisible(false)
end
local o=g.mainData.heroFormationData:getAllOrangeSpiritProgressLevelSum()
a.allFormationStarNum:setText(string.format("%d/%d",o,e.formation_total_star_num))
local p=ccc3(0x00,0xff,0x00)
if o<e.formation_total_star_num then
p=ccc3(0xff,0x00,0x00)
end
a.allFormationStarNum:setColor(p)
end
function refreshCostItem(a)
local b=a.initData
local c=g.databaseManager.spiritBookReader:getRowById(b.id)
local d=g.databaseManager.spiritBookStarReader:getRowById(c.spirit_star_consume[b.star+1])
local e=d.star_cost
for f=1,4 do
local h=a.costUI[f]
if e[f]then
h.costPnl:setVisible(true)
itemId=e[f][1]
local i=g.priceIconFactory:createIconById_revert(g.priceTypeConst.ITEM,itemId,1,g.priceTypeConst.TYPE_4)
h.costPnl:addChild(i)
i:setAnchorPoint(ccp(0.5,0.5))
local j=40
local k=40
if g.itemFactory:getItemTypeByTid(itemId)==g.itemConsts.ITEM_TYPE_SPIRIT then
k=30
end
i:setPosition(ccp(j,k))
local l=SpiritBookData:getAvailableNum(itemId)
local m
if l<e[f][2]then
m=ccc3(0xff,0x00,0x00)
else
m=ccc3(0xff,0xff,0xff)
end
h.num:setText(string.format("%d/%d",l,e[f][2]))
h.num:setColor(m)
else
h.costPnl:setVisible(false)
end
end
end
_B(_M,"onStarUp",613)
function createTabEvent(a)
local b={}
b["Button_starUp"]=
function()
SpiritBookData:starUp(a.initData,a.giftData,a.lvLimit)
end
for c=1,4 do
b["Panel_cost"..c]=function()a:onTouchCostSlot(c)end
end
return b
end
function createTabSound(a)
local b={}
b["Button_starUp"]=g.soundConst.SOUND_UI_NORMAL_CLICK
for c=1,4 do
b["Panel_cost"..c]=g.soundConst.SOUND_UI_NORMAL_CLICK
end
return b
end
function onTouchCostSlot(a,b)
local c=a.initData
local d=g.databaseManager.spiritBookReader:getRowById(c.id)
local e=g.databaseManager.spiritBookStarReader:getRowById(d.spirit_star_consume[c.star+1])
local f=e.star_cost[b][1]
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=f})
end
function regNote(a)
regNotification(g.noteConst.SPIRITBOOK_STARUP,a.onStarUp,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.refreshCostItem,a)
end
function removeNote(a)
removeNotification(g.noteConst.SPIRITBOOK_STARUP,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
function getName(a)return g.panelNameConst.spiritBookStarUpPanel end
_B(_M,"clear",3033) end)
_R("game/modules/heroSpirit/SpiritBookStarUpSuccessPanel",function(...) module(...,_SM"pet.component.PetAdvanceOkPanel",_PS)
SpiritBookData=g.mainData.spiritBookData
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
_B(_M,"parseArgs",2760)
function updateValue(a)
a.star1:setStarNum(a.data.star-1)
a.star2:setStarNum(a.data.star)
a.panel_gift:setVisible(false)
local b=g.databaseManager.spiritBookReader:getRowById(a.data.id)
local c=g.databaseManager.spiritBookStarReader:getRowById(b.spirit_star_consume[a.data.star]).star_suit_attr
local d={}
for e,f in ipairs(c)do
d[f[1]]=f[2]
end
local h=a.data.attrMap
local i={}
for j,k in pairs(h)do
table.insert(i,{j,k})
end
for l=1,4 do
local m=a[string.format("label_attrName%s",l)]
local n=a[string.format("label_attrBefore%s",l)]
local o=a[string.format("label_attrAfter%s",l)]
local p=a[string.format("label_num%s",l)]
local q=a[string.format("image_point%s",l)]
local r=a[string.format("image_add%s",l)]
local s=i[l]
if(s)then
local t=s[1]
local u,v=s[2]-(d[t]or 0),s[2]
local w=g.databaseManager.affixReader:getName(t)
m:setText(string.format(lang("translate_1233"),w))
n:setText(string.format("%s%%",u/100))
o:setText(string.format("%s%%",v/100))
p:setText(0)
else
m:setVisible(false)
n:setVisible(false)
o:setVisible(false)
p:setVisible(false)
q:setVisible(false)
r:setVisible(false)
end
end
end
function _creatImage(a)
local b=Layout:create()
local c=20
local d=40
local e=152
local f=470
local h=g.databaseManager.spiritBookReader:getRowById(a.data.id)
local i=#h["spirit_tid"]
local j=(i-1)*c+e*i
local k=-j/2
for l,m in ipairs(h["spirit_tid"])do
local n=g.databaseManager.spiritInfoReader:getRowById(m)
local o=a:createCell(n)
table.insert(a.bookCells,o)
o:setPositionX(k)
o:setPositionY(-50)
b:addChild(o)
k=k+e+c
o:getUIByName("Image_jihuo"):setVisible(false)
end
return b
end
function createCell(a,b)
local c=g.baseJsonUI:new("UI_spirit_handbook_imageCell")
c:getUIByName("Label_name"):setText(b["name"])
c:getUIByName("Image_jihuo"):setVisible(false)
local d=BaseItemBigIcon:new()
d:setTemplateId(b["id"])
d:setScale(0.9)
c:getUIByName("Panel_location"):addChild(d)
return c
end
function getName(a)return g.panelNameConst.spiritBookStarUpSuccessPanel end
_B(_M,"clear",221,"close",1887) end)
_R("game/modules/heroSpirit/SpiritBookUnlockGiftPanel",function(...) module(...,_SU"BasePanel",_PS)UIEffectUtil=require"ui.UIEffectUtil"TITLE_FLASH_1="jinjiechenggong_hengfuguangTX_1"TITLE_FLASH_2="jinjiechenggong_hengfuguangTX_2"
_B(_M,"ctor",3961)
function initPanel(a)a.panel=g.baseJsonUI:new"UI_spirit_handbook_unlockGift"a:addWidget(a.panel)local b=a.panel:getUIByName"Image_title"local c=a.panel:getUIByName"Image_lvLimit"local d=a.panel:getUIByName"Label_lv"local e=a.panel:getUIByName"Image_unlockGift"local f=a.panel:getUIByName"Label_name"local h=a.panel:getUIByName"Label_des"local i=a.initData.lvLimit local j=a.initData.giftData if i then d:setText(i)end if j then f:setText(j.name)h:setText(j.des)end if i and j then elseif j then c:setVisible(false)e:setPosition(ccp(288,303))else e:setVisible(false)c:setPosition(ccp(288,303))end UIEffectUtil:playArmature(TITLE_FLASH_1,nil,ccp(0,0),10,b)UIEffectUtil:playArmature(TITLE_FLASH_2,nil,ccp(0,0),10,b)local k=function()a:setOutSideClose(true,true)end k()end
function getName(a)return g.panelNameConst.spiritBookUnlockGiftPanel end
_B(_M,"loadRes",3670,"removeRes",3673,"clear",995) end)
_R("game/modules/heroSpirit/SpiritBookUtil",function(...) module(...,seeall("lib.Class"),_PS)
function getAllStarRes(a,b)
local c=g.databaseManager.spiritBookReader:getRowById(a).spirit_star_consume
local d={}
local e={}
for f=1,b do
for h,i in ipairs(g.databaseManager.spiritBookStarReader:getRowById(c[f]).star_cost)do
if e[i[1]]then
e[i[1]]=e[i[1]]+i[2]
else
e[i[1]]=i[2]
end
end
end
for j,k in pairs(e)do
table.insert(d,{4,j,k})
end
function sort(a,b)
return a[2]>b[2]
end
table.sort(d,sort)
return d
end end)
_R("game/modules/heroSpirit/SpiritMainPanel",function(...) module(...,_SU"BasePanel",_PS)SpiritInfoUIAdapter=_RM"heroSpirit.component.SpiritInfoUIAdapter"SpiritStrengthUIAdapter=_RM"heroSpirit.component.SpiritStrengthUIAdapter"SpiritRefineUIAdapter=_RM"heroSpirit.component.SpiritRefineUIAdapter"ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"TabButtonList=require"ui.TabButtonList"CircularQueue=require"lib.CircularQueue"SpiritProxy=_RM"heroSpirit.SpiritProxy"FormationUtil=_RM"heroFormation.FormationUtil"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"HeroConst=_RC"HeroConst"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"PAGE_INFO=1 PAGE_STRENGTH=2 PAGE_REFINE=3 page=nil TYPE_DEFAULT=0 TYPE_FORMATION=1 type=nil adapterMap={}adapterMap[PAGE_INFO]=SpiritInfoUIAdapter adapterMap[PAGE_STRENGTH]=SpiritStrengthUIAdapter adapterMap[PAGE_REFINE]=SpiritRefineUIAdapter resourcesUIMap={}resourcesUIMap[PAGE_INFO]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_STRENGTH]={g.priceTypeConst.SPIRIT_COIN,g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_REFINE]={{g.priceTypeConst.ITEM,19005},g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}currentAdapterClass=nil adapterInsMap=nil itemList=nil item_index=nil is_can_operate=nil is_item_levelUp=nil
_B(_M,"upToTopLayer",3699)
function ctor(a,b,c)super.ctor(a,b,c)a._resourcesUI=nil a.adapterInsMap={}a.item=c.item a.page=c.page or PAGE_INFO a.type=c.type or TYPE_DEFAULT a.is_other_view=c.is_other_view or false a.is_item_levelUp=false a.proxy=SpiritProxy:ins()a:dataReady()end
_B(_M,"dataReady",3036)
function initLayout(a)a.panel=g.baseJsonUI:new"UI_spirit_main"a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_name=a.panel:getUIByName"Label_name"a.label_owner=a.panel:getUIByName"Label_owner"a.label_type=a.panel:getUIByName"Label_type"g.util.addLabelStrokeHex(a.label_type,"000000")a.image_typeBg=a.panel:getUIByName"Image_typeBg"a.label_grade=a.panel:getUIByName"Label_gradeNum"a.panel_cover_tab=a.panel:getUIByName"Panel_cover_tab"a.panel_cover_tab:setVisible(false)a.button_change=a.panel:getUIByName"Button_change"a.button_discharge=a.panel:getUIByName"Button_discharge"a.breakBtn=a.panel:getUIByName"Button_break"a.breakRedP=a.panel:getUIByName"Image_breakRedP"a.goldBtn=a.panel:getUIByName"Button_gold"a.goldRedP=a.panel:getUIByName"Image_goldRedP"a.darkGoldBtn=a.panel:getUIByName"Button_drakgold"a.darkGoldRedP=a.panel:getUIByName"Image_darkgoldRedP"a.purpleGoldBtn=a.panel:getUIByName"Button_purpleGold"a.purpleGoldRedP=a.panel:getUIByName"Image_purpleGoldRedP"a.panel_icon=a.panel:getUIByName"Panel_icon"a.image_red=a.panel:getUIByName"Image_red"a.image_left=a.panel:getUIByName"Image_left"a.image_right=a.panel:getUIByName"Image_right"a:initItemList()a._effect_util=ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel)local b=a.panel:getUIByName"Button_label3"a._refineRedPoint=a:_creatRedPoint(b)end
function initItemList(a)if a.type==TYPE_FORMATION then a.itemList=g.mainData.heroFormationData:getAllSpirits()for b,c in ipairs(a.itemList)do if a.item==c then a.item_index=b break end end a.queue=CircularQueue:new()a.queue:init(a.itemList,a.item)end if a.itemList==nil then a.image_left:setVisible(false)a.image_right:setVisible(false)end end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_change=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_discharge=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_break=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_gold=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_drakgold=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_purpleGold=g.soundConst.SOUND_UI_NORMAL_CLICK b.Image_left=g.soundConst.SOUND_CHANGE_PAGE_BTN b.Image_right=g.soundConst.SOUND_CHANGE_PAGE_BTN return b end
function createEventTable(a)local b={}b.Button_back=function()a:closeHandler()end b.Image_left=function()a:leftHandler()end b.Image_right=function()a:rightHandler()end b.Button_change=function()a:onButtonChange()end b.Button_discharge=function()a:onButtonDischarge()end b.Button_break=function()a:onButtonBreak()end b.Button_gold=function()a:onButtonGold()end b.Button_drakgold=function()a:onButtonDarkGold()end b.Button_purpleGold=function()a:onButtonPurpleGold()end b.Panel_cover_tab=function()end b.Image_left=function()a:leftHandler()end b.Image_right=function()a:rightHandler()end return b end
function addNoter(a)regNotification(g.noteConst.HERO_ADD_SPIRIT_OK,a.closeHandler,a)regNotification(g.noteConst.HERO_REMOVE_SPIRIT_OK,a.closeHandler,a)regNotification(g.noteConst.HERO_TRANSFER_SPIRIT_OK,a.closeHandler,a)regNotification(g.noteConst.SPIRIT_REINFORCE_OK,a.onReinforceOk,a)regNotification(g.noteConst.SPIRIT_TO_RED_OK,a.toRedSetItem,a)end
_B(_M,"onReinforceOk",122)
function removeNoter(a)removeNotification(g.noteConst.HERO_ADD_SPIRIT_OK,a)removeNotification(g.noteConst.HERO_REMOVE_SPIRIT_OK,a)removeNotification(g.noteConst.HERO_TRANSFER_SPIRIT_OK,a)removeNotification(g.noteConst.SPIRIT_REINFORCE_OK,a)removeNotification(g.noteConst.SPIRIT_TO_RED_OK,a)end
_B(_M,"closeHandler",143,"leftHandler",2959,"rightHandler",2957,"toRedSetItem",2538)
function changeItem(a)local b if a.item then b=a.item.formationPos end a.item=a.queue.currentItem.value if a.item.formationPos~=b then local c=a.item:getHeroInfo()if c then g.alertSuspend:showAlert(string.format(lang"hero_spirit_8",c:getName()))end end a:setItem()if a.currentAdapterPage==PAGE_REFINE and a.item.dbItem.if_progress==0 then a:showUIAdapter(PAGE_INFO)a:addResourceUI(PAGE_INFO)a.tabButtons:setDefaultSelect(a.btnList[1])else if a.uiAdapter then a.uiAdapter:update(a.item)end end a:setTabBtnListVisible()end
function onButtonChange(a)if a.type==TYPE_FORMATION then local b=a.item:getHeroInfo()if b then local c,d=FormationUtil:getToFitSpirits(a.item.formationPos,a.item.spiritPos)if#c>0 or#d then local e={}e.formationPos=a.item.formationPos e.spiritPos=a.item.spiritPos e.bagItems=c e.heroItems=d g.moduleManager.open(g.panelNameConst.spiritSelect,e)a:closeHandler()else g.alertSuspend:showAlert(lang"hero_spirit_9")end end end end
function onButtonDischarge(a)if a.type==TYPE_FORMATION then a.proxy:sendRemoveSpirit(a.item.formationPos,a.item.spiritPos)end end
function onButtonBreak(a)local b=g.mainData.userdata local c=b.currentConfig.spirit_limit_lv local d=b.currentConfig.spirit_limit_progressLv if b.level>=c and a.item.progress_level>=d then g.moduleManager.open(g.panelNameConst.spiritToRedPanel,{a.item})else g.alertSuspend:showAlert(string.format(lang"translate_1618",c,d))end end
function onButtonGold(a)if a.item.dbItem.quality>=6 then g.moduleManager.open(g.panelNameConst.spiritGoldPanel,{a.item})else g.alertSuspend:showAlert(lang"translate_2546")end end
function onButtonDarkGold(a)if a.item.dbItem.quality>=7 then g.moduleManager.open(g.panelNameConst.spiritDarkGoldPanel,{a.item})else g.alertSuspend:showAlert(lang"translate_3096")end end
function onButtonPurpleGold(a)if a.item.dbItem.quality>=8 then g.moduleManager.open(g.panelNameConst.spiritPurpleGoldPanel,{a.item})else g.alertSuspend:showAlert(lang"translate_4474")end end
_B(_M,"showUIAdapter",5010)
function getUIAdapter(a,b)local c=a.adapterInsMap[b]if c==nil then local d=adapterMap[b]c=d:new()a.adapterInsMap[b]=c a.panel:addChild(c.panel)c.is_other_view=a.is_other_view c:setItem(a.item)c.spiritMainPanel=a else c:update(a.item)end c.panel:setVisible(true)return c end
function setItem(a)local b=a.item.dbItem if a.type==TYPE_DEFAULT then a.button_change:setVisible(false)a.button_discharge:setVisible(false)a.image_red:setVisible(false)else a.button_change:setVisible(true)a.button_discharge:setVisible(true)local c=FormationUtil:isHaveBetterSpirit(a.item.formationPos,a.item.spiritPos)a.image_red:setVisible(c)end a.label_name:setText(b.name)local d=ccc3(g.qualityColourConst.getColourByQualityId(b.quality))a.label_name:setColor(d)a.label_grade:setText(b.item_class)local e=b.affix_type if b.if_exp==0 then a.image_typeBg:setVisible(true)local f=HeroConst.spiritAffixTypeMap[b.affix_type]a.label_type:setText(f.name)a.label_type:setColor(g.util.getColorByString(f.color))else a.image_typeBg:setVisible(false)end if a.is_other_view then a.label_owner:setText" "else local h=a.item:getHeroInfo()if h then local i=h:getName()a.label_owner:setText(string.format(lang"arm_equiped_hero",i))else a.label_owner:setText" "end if a.item.dbItem.if_red==1 then a.breakBtn:setVisible(true)else a.breakBtn:setVisible(false)end if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_148)and a.item.dbItem.gold_open==1 then a.goldBtn:setVisible(true)else a.goldBtn:setVisible(false)end if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_181)and a.item.dbItem.darkgold_open==1 then a.darkGoldBtn:setVisible(true)else a.darkGoldBtn:setVisible(false)end if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_260)and a.item.dbItem.purpleGold_open==1 then a.purpleGoldBtn:setVisible(true)else a.purpleGoldBtn:setVisible(false)end end a:addSpiritBg()a:_checkRedPoint()end
function addSpiritBg(a)local b=a.item and a.item.templateId or nil if a.spiritBg and not tolua.isnull(a.spiritBg)and a._lastBgTemplateId==b then a.spiritBg:setItemInfo(a.item)return end a:clearSpiritBg()a._lastBgTemplateId=b a.spiritBg=BaseItemBigIcon:new()a.spiritBg:setItemInfo(a.item)a.panel_icon:addChild(a.spiritBg,1)a.spiritBg:playFloat()end
function clearSpiritBg(a)a._lastBgTemplateId=nil if a.spiritBg then if not tolua.isnull(a.spiritBg)then a.spiritBg:dispose()a.spiritBg:removeFromParentAndCleanup(true)end a.spiritBg=nil end end
_B(_M,"setPage",2913)
function initTabButtons(a,b)local c=a.panel:getUIByName"Button_label1"local d=a.panel:getUIByName"Button_label2"local e=a.panel:getUIByName"Button_label3"a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local f={c,d,e}a.btnList=f local h={}h[c]=function()a:_tabBtnsHandler(1)end h[d]=function()a:_tabBtnsHandler(2)end h[e]=function()a:_tabBtnsHandler(3)end a.tabButtons:setButtons(h)a.tabButtons:setDefaultSelect(f[b])if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_86,false)then local i={}i[e]=function()g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_86,true)end a.tabButtons:setDefaultBan(i)end a.tabButtons:setBtnList(f)a:setTabBtnListVisible()end
function _checkRedPoint(a)if a._refineRedPoint then a._refineRedPoint:setVisible(a.proxy:checkCanRefineSpirit(a.item,false))end a.breakRedP:setVisible(a.proxy:isCanToRedForRedP(a.item))a.goldRedP:setVisible(a.proxy:isCanToGoldForRedP(a.item))a.darkGoldRedP:setVisible(a.proxy:isCanToDarkGoldForRedP(a.item))a.purpleGoldRedP:setVisible(a.proxy:isCanToPurpleGoldForRedP(a.item))end
_B(_M,"_tabBtnsHandler",1503)
function setTabBtnListVisible(a)a.tabButtons:resetBtnVisible()local b={}if a.type==TYPE_DEFAULT then end if a.is_other_view then b[PAGE_STRENGTH]=true b[PAGE_REFINE]=true end if a.item.dbItem.if_exp==1 then b[PAGE_STRENGTH]=true end if a.item.dbItem.if_progress==0 then b[PAGE_REFINE]=true end if next(b)then a.tabButtons:setBtnVisible(b)end end
_B(_M,"addResourceUI",4511)
function getName(a)return g.panelNameConst.spiritMainPanel end
function clear(a)if a.is_item_levelUp then sendNotification(g.noteConst.ARM_DEVELOP_BAG_UPDATE)end a:clearSpiritBg()a:removeNoter()if a._resourcesUI then a._resourcesUI:dispose()a._resourcesUI=nil end a.currentAdapterClass=nil a.uiAdapter=nil for b,c in pairs(a.adapterInsMap)do c:dispose()end a.adapterInsMap=nil end
_B(_M,"playAdvanceEffect",2050)
function playAdvanceSucessEffect(a,b,c,d,e,f)if a._effect_util then local g=function()if d then d(e)end a:_checkRedPoint()end a._effect_util:playSucessEffect("jinglian",b,c,g,f)end end
_B(_M,"createArmature",3142,"_creatRedPoint",5973) end)
_R("game/modules/heroSpirit/SpiritMaterialPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SpiritMaterialItem=_RM"heroSpirit.component.SpiritMaterialItem"
SpiritProxy=_RM"heroSpirit.SpiritProxy"
item=nil
_selectCellNum=nil
_selectCellMax=5
materials_temp=nil
_B(_M,"dispose",224)
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=SpiritProxy:ins()
a.item=c["item"]
a.close_callback=c["close_callback"]
a:initMaterialsTemp()
a:initLayout()
end
function initMaterialsTemp(a)
a.materials_temp={}
a._selectCellNum=0
for b,c in pairs(a.proxy.spiritMatrialMap)do
a.materials_temp[b]=c
a._selectCellNum=a._selectCellNum+c
end
end
function saveMaterialsTemp(a)a.proxy.spiritMatrialMap=a.materials_temp end
function initLayout(a)
local b=g.baseJsonUI:new("UI_armAndTreasure_choose")
b:addEvent(a:createEventTable())
b:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(b)
local c=b:getUIByName("Label_exp_name")
local d=b:getUIByName("Label_cost_name")
a.label_cost=b:getUIByName("Label_cost")
a.label_exp=b:getUIByName("Label_exp")
local e,f,h=a.item:getReinforceExp()
a.label_cost:setText(tostring(h-f))
c:setText(lang("baowu_can_get_exp")..":")
d:setText(lang("baowu_level_up_exp")..":")
g.util.addLabelStroke(c,ccc3(0,0,0))
g.util.addLabelStroke(d,ccc3(0,0,0))
local i=b:getUIByName("Button_confirm")
i:setTitleText(lang("ok"))
i:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)
a.list_view=ListViewWithBaseCellAdapter:new()
a.list_view:regUI(b:getUIByName("ListView_1"),nil,140,5,2,460,10)
a.list_view:regCellCreater(a.cellCreater,a)
a:refreshItems()
a:updateExp()
end
function refreshItems(a)
local b=a.proxy:getSpiritStrengthMatrials(a.item)or{}
local c={}
for d,e in ipairs(b)do
local f=e["num"]
for g=1,f do
local h={}
h["item"]=e
h["id"]=g
table.insert(c,h)
end
end
a.list_view:resetData(c)
end
function cellCreater(a,b,c)
local d="item"
local e=a.list_view:getCellByCellTypeFromPool(d)
if e then
return e
end
local f=SpiritMaterialItem:new()
local g=function(b,c)
if(b)then
a._selectCellNum=a._selectCellNum+1
else
a._selectCellNum=a._selectCellNum-1
end
local d=a._selectCellNum<=a._selectCellMax
if(d)then
a:fixItemMap(b,c)
end
a:_fixSelectCellNum()
a:updateExp()
return d
end
f._callback=g
f.materials_temp=a.materials_temp
return f
end
function updateExp(a)
local b=0
if a.materials_temp then
for c,d in pairs(a.materials_temp)do
b=b+c:getMaterialExp()*d
end
end
a.label_exp:setText(b)
end
function fixItemMap(a,b,c)
local d=a.materials_temp[c]or 0
if(b)then
a.materials_temp[c]=d+1
else
a.materials_temp[c]=d-1
end
end
_B(_M,"_fixSelectCellNum",2263)
function onButtonConfirm(a)a:saveMaterialsTemp()a:close()end
function close(a)a.close_callback()super.close(a)end
_B(_M,"createEventTable",4183,"createTabSound",3336)
function getName(a)return g.panelNameConst.spiritMaterial end end)
_R("game/modules/heroSpirit/SpiritProxy",function(...) module(...,_SC"BaseProxy",_PS)SpiritUtil=_RM"heroSpirit.SpiritUtil"AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"FormationTipUtil=_RM"heroFormation.FormationTipUtil"spiritSelectPanel_formationPos=nil spiritSelectPanel_spiritPos=nil _ins=nil
_B(_M,"ins",951,"ctor",223)
function sendAddSpirit(a,b,c,d)g.network:sendMsg("spirit.addSpirit",function(e,f)a:onAddSpirit(e,f,b,c,d)end,{b,c,d.id})end
function onAddSpirit(a,b,c,d,e,f)local h=g.mainData.heroFormationData:getHeroInfo(d)local i=AttrCalculateUtil:getShowAttrMap(h)local j=g.mainData.heroFormationData:getSpiritInfo(d)j:addItem(f,e)local k=FormationTipUtil:getHeroAttrChange(i,h)g.tipsManager:showAttributeChangeTips{attr=k,gap=-50}FormationTipUtil:showFcTip()local l={}l[e]=f sendNotification(g.noteConst.HERO_ADD_SPIRIT_OK,l)end
function sendAddMultiSpirit(a,b)local c=g.mainData.heroFormationData:getSpiritInfo(b)local d=true for e=1,g.mainData.userdata.currentConfig.spirit_open_num do local f=c:getItem(e)if f==nil then local h=g.mainData.userdata.hero_spirit_map[e]if g.mainData.userdata.level>=h then d=false end end end if d then g.alertSuspend:showAlert(lang"hero_spirit_10")return end local i=g.mainData.bagData:getMultiSpirits(b,SpiritUtil.sortItem)if next(i)==nil then g.alertSuspend:showAlert(lang"hero_spirit_11")return end if tonumber(g.mainData.userdata.level or 0)<50 then local j={}for k,l in pairs(i)do table.insert(j,{pos=k,item=l})end table.sort(j,function(a,b)return a.pos<b.pos end)local m=1 local n={}local function o()if m>#j then if next(n)~=nil then a:onAddMultiSpirit("ok",{},b,n)end return end local c=j[m]m=m+1 g.network:sendMsg("spirit.addSpirit",function(a,b)n[c.pos]=c.item o()end,{b,c.pos,c.item.id})end o()return end local p={}for q,r in pairs(i)do table.insert(p,{b,q,r.id})end g.network:sendMsg("spirit.addMultiSpirit",function(c,d)a:onAddMultiSpirit(c,d,b,i)end,{p})end
function onAddMultiSpirit(a,b,c,d,e)local f=g.mainData.heroFormationData:getHeroInfo(d)local h=AttrCalculateUtil:getShowAttrMap(f)local i=g.mainData.heroFormationData:getSpiritInfo(d)for j,k in pairs(e)do i:addItem(k,j)end local l=FormationTipUtil:getHeroAttrChange(h,f)g.tipsManager:showAttributeChangeTips{attr=l,gap=-50}FormationTipUtil:showFcTip()local m=e sendNotification(g.noteConst.HERO_TRANSFER_SPIRIT_OK,m)end
function sendRemoveSpirit(a,b,c)local d=g.mainData.heroFormationData:getSpiritInfo(b)local e=d:getItem(c)if g.mainData.bagData:checkBagIsFullByTid(e.dbItem.id)then return end g.network:sendMsg("spirit.removeSpirit",function(d,e)a:onRemoveSpirit(d,e,b,c)end,{b,c})end
function onRemoveSpirit(a,b,c,d,e)local f=g.mainData.heroFormationData:getHeroInfo(d)local h=AttrCalculateUtil:getShowAttrMap(f)local i=g.mainData.heroFormationData:getSpiritInfo(d)i:removeItem(e)local j=FormationTipUtil:getHeroAttrChange(h,f)g.tipsManager:showAttributeChangeTips{attr=j,gap=-50}FormationTipUtil:showFcTip()sendNotification(g.noteConst.HERO_REMOVE_SPIRIT_OK,e)end
function sendTransferSpirit(a,b,c,d,e)local f=g.mainData.heroFormationData:getSpiritInfo(c)local h=f:getItem(e)if h then if g.mainData.bagData:checkBagIsFullByTid(h.dbItem.id)then return end end g.network:sendMsg("spirit.transferSpirit",function(f,g)a:onTransferSpirit(f,g,b,c,d,e)end,{b,c,d,e})end
function onTransferSpirit(a,b,c,d,e,f,h)local i=g.mainData.heroFormationData:getHeroInfo(e)local j=AttrCalculateUtil:getShowAttrMap(i)local k=g.mainData.heroFormationData:getSpiritInfo(d)local l=g.mainData.heroFormationData:getSpiritInfo(e)local m=k:getItem(f)k:removeItem(f)l:addItem(m,h)local n=FormationTipUtil:getHeroAttrChange(j,i)g.tipsManager:showAttributeChangeTips{attr=n,gap=-50}FormationTipUtil:showFcTip()local o={}o[h]=m sendNotification(g.noteConst.HERO_TRANSFER_SPIRIT_OK,o)end
function sendReinforceSpirit(a,b)if b:isReinforceLimit()then g.alertSuspend:showAlert(lang"hero_spirit_12")return end local c={}for d,e in pairs(a.spiritMatrialMap)do for f=1,e do table.insert(c,d.id)end end if#c==0 then return end g.network:sendMsg("forge.reinforceSpirit",function(d,e)a:onReinforceSpirit(d,e,b,#c)end,{b.id,c})return true end
function onReinforceSpirit(a,b,c,d,e)local f,h,i=b.exp,b.level,b.upLevel local j=d.reinforce_exp d:setReinforceLevel(h,f)local k={}k.item=d k.up_level=i k.use_num=e k.up_exp=f-j sendNotification(g.noteConst.SPIRIT_REINFORCE_OK,k)end
function getSpiritStrengthMatrials(a,b)local c={}local d=g.mainData.bagData.bagSpiritMap for e,f in pairs(d)do if f~=b and(f.dbItem.quality<5)then table.insert(c,f)end end table.sort(c,SpiritUtil.sortMaterial)return c end
function getSpiritStrengthMatrialsAuto(a,b)local c={}local d=g.mainData.bagData.bagSpiritMap for e,f in pairs(d)do if f~=b then if f.dbItem.if_exp==1 then table.insert(c,f)elseif(f:isReinforced()==false)and(f.dbItem.quality<4)then table.insert(c,f)end end end table.sort(c,SpiritUtil.sortMaterial)return c end
function initSpiritMatrialMap(a)a.spiritMatrialMap={}end
function checkCanRefineSpirit(a,b,c)if b.dbItem.if_progress==0 then return false end if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_86,c)then return false end local d=b.templateId local e=b.progress_level if e>=a:getRefineMaxLevel(b)then if c then g.alertSuspend:showAlert(lang"arm_advance_limit_level_tip")end return false end local f=g.databaseManager.spiritInfoReader:getAdvanceNeedStrengthLv(d,e)if b.reinforce_level<f then if c then g.alertSuspend:showAlert(string.format(lang"hero_spirit_3",f))end return false end local h=g.databaseManager.spiritInfoReader:getAdvanceCoin(d,e)local i=g.databaseManager.spiritInfoReader:getAdvanceItems(d,e)if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,h,c)then return false end for j,k in pairs(i)do local l=a:getSpiritMaterialNum(k.id,b,true)if l<k.num then if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=k.id})end return false end end return true end
function refineSpirit(a,b,c)if not a:checkCanRefineSpirit(b,true)then return end g.network:sendMsg(g.netConst.CS_SPIRIT_REFINE,function(d,e)a:onRefineSpirit(d,b,c)end,{b.id})end
function onRefineSpirit(a,b,c,d)local e=g.databaseManager.spiritInfoReader:getAdvanceCoin(c.templateId,c.progress_level)g.spendManager:spendByInfo(g.priceTypeConst.COPPER,e)local f=c.progress_level+1 c:setProgressLevel(f)if d then d()end sendNotification(g.noteConst.SPIRIT_ADVANCED_OK)end
_B(_M,"resetAdvanceCostItems",208)
function getSpiritMaterialNum(a,b,c,d)if not b then return 0 end if d then a:resetAdvanceCostItems()else if not a._advance_cost_items then a:resetAdvanceCostItems()end end local e=a._advance_cost_items[b]local f=g.itemFactory:getItemTypeByTid(b)if g.itemConsts.ITEM_TYPE_NORMAL==f then local h=g.mainData.bagData:getNumByTempId(b)if not e then e=h end a._advance_cost_items[b]=math.min(h,e)return a._advance_cost_items[b]end local i=g.mainData.bagData:getItemByTempId(b)if not i then return 0 end local j=0 for k,l in pairs(i)do local m=l.progress_level local n=l.reinforce_level local o=l.dbItem.id local p=true if c and c.id==l.id then p=false end if p then local q=l.dbItem.if_exp if 0==tonumber(q)then local r=l:isReinforced()local s=l:isProgressed()if r or s then p=false end end end if p then j=j+1 end end if not e then e=j end a._advance_cost_items[b]=math.min(e,j)return a._advance_cost_items[b]end
function getRefineMaxLevel(a,b)local c=b:getProgressMax()local d=g.mainData.userdata:getLevelLimit(g.databaseManager.levelLimitReader:getConfig().spirit_progress_lv_factor)return math.min(c,d)end
function isCanToRedForRedP(a,b)if b.dbItem.if_red~=1 then return false end if b.dbItem.quality~=5 then return false end local c=g.mainData.userdata local d=c.currentConfig.spirit_limit_lv local e=c.currentConfig.spirit_limit_progressLv if c.level<d or b.progress_level<e then return false end return a:isCanToRed(b,false)end
function isCanToRed(a,b,c)if b.dbItem.red_cost_coin>g.mainData.userdata.gold then if c then g.alertSuspend:showAlert(lang"world_team_23")end return false end for d,e in ipairs(SpiritUtil.calculateCostByRedLevel(1,b.dbItem))do local f local h=g.itemFactory:getItemTypeByTid(e[1])if g.itemConsts.ITEM_TYPE_SPIRIT==h then f=a:getSpiritMaterialNum(e[1],b,true)else f=g.mainData.bagData:getNumByTempId(e[1])end if f<e[2]then local i=g.itemFactory:getRecord(e[1])if c then g.alertSuspend:showAlert(string.format(lang"armRed_2",i.name))end return false end end return true end
function isCanToGoldForRedP(a,b)if b.dbItem.gold_open~=1 then return false end if b.dbItem.quality~=6 then return false end return a:isCanToGold(b,false)end
function isCanToDarkGoldForRedP(a,b)if b.dbItem.darkgold_open~=1 then return false end if b.dbItem.quality~=7 then return false end return a:isCanToDarkGold(b,false)end
function isCanToPurpleGoldForRedP(a,b)if b.dbItem.purpleGold_open~=1 then return false end if b.dbItem.quality~=8 then return false end return a:isCanToPurpleGold(b,false)end
function isCanToGold(a,b,c)if b.dbItem.gold_cost_coin>g.mainData.userdata.copper then if c then g.alertSuspend:showAlert(lang"pet_11")end return false end for d,e in ipairs(SpiritUtil.calculateCostByGoldRank(b.gold_rank+1,b.dbItem))do local f local h=g.itemFactory:getItemTypeByTid(e[1])if g.itemConsts.ITEM_TYPE_SPIRIT==h then f=a:getSpiritMaterialNum(e[1],b,true)else f=g.mainData.bagData:getNumByTempId(e[1])end if f<e[2]then local i=g.itemFactory:getRecord(e[1])if c then g.alertSuspend:showAlert(string.format(lang"armRed_2",i.name))end return false end end return true end
function isCanToDarkGold(a,b,c)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_181)then return false end if b.dbItem.darkgold_cost_coin>g.mainData.userdata.copper then if c then g.alertSuspend:showAlert(lang"pet_11")end return false end for d,e in ipairs(SpiritUtil.calculateCostByDarkGoldRank(b.darkGold_rank+1,b.dbItem))do local f local h=g.itemFactory:getItemTypeByTid(e[1])if g.itemConsts.ITEM_TYPE_SPIRIT==h then f=a:getSpiritMaterialNum(e[1],b,true)else f=g.mainData.bagData:getNumByTempId(e[1])end if f<e[2]then local i=g.itemFactory:getRecord(e[1])if c then g.alertSuspend:showAlert(string.format(lang"armRed_2",i.name))end return false end end return true end
function isCanToPurpleGold(a,b,c)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_260)then return false end if b.dbItem.purpleGold_cost_coin>g.mainData.userdata.copper then if c then g.alertSuspend:showAlert(lang"pet_11")end return false end for d,e in ipairs(SpiritUtil.calculateCostByPurpleGoldRank(b.purpleGold_rank+1,b.dbItem))do local f local h=g.itemFactory:getItemTypeByTid(e[1])if g.itemConsts.ITEM_TYPE_SPIRIT==h then f=a:getSpiritMaterialNum(e[1],b,true)else f=g.mainData.bagData:getNumByTempId(e[1])end if f<e[2]then local i=g.itemFactory:getRecord(e[1])if c then g.alertSuspend:showAlert(string.format(lang"armRed_2",i.name))end return false end end return true end
function sendToRed(a,b,c)if a:isCanToRed(b,true)==false then return end g.network:sendMsg("forge.toRedSpirit",function(d,e)a:onToRed(d,e,b,c)end,{b.id})end
function sendToGold(a,b,c)if a:isCanToGold(b,true)==false then return end g.network:sendMsg("forge.toGoldSpirit",function(d,e)a:onToGold(d,e,b,c)end,{b.id})end
function sendToDarkGold(a,b,c)if a:isCanToDarkGold(b,true)==false then return end g.network:sendMsg("forge.toDarkGoldSpirit",function(d,e)a:onToDarkGold(d,e,b,c)end,{b.id})end
function sendToPurpleGold(a,b,c)if a:isCanToPurpleGold(b,true)==false then return end g.network:sendMsg("forge.toPurpleGoldSpirit",function(d,e)a:onToPurpleGold(d,e,b,c)end,{b.id})end
function onToRed(a,b,c,d,e)if b=="ok"then g.mainData.userdata:delGoldRecharge(d.dbItem.red_cost_coin)d:changeToRed()sendNotification(g.noteConst.SPIRIT_TO_RED_OK,d)if e then e()end end end
function onToGold(a,b,c,d,e)if b=="ok"then g.mainData.userdata:delCopper(d.dbItem.gold_cost_coin)d.gold_rank=d.gold_rank+1 if d.gold_rank>=g.mainData.userdata.currentConfig.spirit_gold_num then d:changeToGold()else d:_calculateAttr()d:_setCalculateFlag()end sendNotification(g.noteConst.SPIRIT_TO_RED_OK,d)FormationTipUtil:showFcTip()if e then e()end end end
function onToDarkGold(a,b,c,d,e)if b=="ok"then g.mainData.userdata:delCopper(d.dbItem.darkgold_cost_coin)d.darkGold_rank=d.darkGold_rank+1 if d.darkGold_rank>=g.mainData.userdata.currentConfig.spirit_darkgold_num then d:changeToDarkGold()else d:_calculateAttr()d:_setCalculateFlag()end sendNotification(g.noteConst.SPIRIT_TO_RED_OK,d)FormationTipUtil:showFcTip()if e then e()end end end
function onToPurpleGold(a,b,c,d,e)if b=="ok"then g.mainData.userdata:delCopper(d.dbItem.purpleGold_cost_coin)d.purpleGold_rank=d.purpleGold_rank+1 if d.purpleGold_rank>=g.mainData.userdata.currentConfig.spirit_purpleGold_num then d:changeToPurpleGold()else d:_calculateAttr()d:_setCalculateFlag()end sendNotification(g.noteConst.SPIRIT_TO_RED_OK,d)FormationTipUtil:showFcTip()if e then e()end end end
function checkCanOperate(a,b)if a:checkCanRefineSpirit(b,false)then return true end if a:isCanToRedForRedP(b)then return true end if a:isCanToGoldForRedP(b)then return true end if a:isCanToDarkGoldForRedP(b)then return true end if a:isCanToPurpleGoldForRedP(b)then return true end return false end
function sendOneKeyReinforceSpirit(a,b,c)if c<1 then g.alertSuspend:showAlert(lang"translate_2190")return end if b:isReinforceLimit()then g.alertSuspend:showAlert(lang"hero_spirit_12")return end local d=b.reinforce_level+c local e=g.databaseManager.levelUpExpReader:getTotalExpByIdAndLevel(b.dbItem.en_id,d)local f=e-b.reinforce_exp if g.costManager:getNumByType(g.priceTypeConst.SPIRIT_COIN)<f then return end g.network:sendMsg(g.netConst.SC_SPIRIT_ONE_KEY_LEVELUP,function(c,d)if f>0 then g.costManager:spend{g.priceTypeConst.SPIRIT_COIN,0,f}else end a:onReinforceSpirit(c,d,b)end,{b.id,c})end end)
_R("game/modules/heroSpirit/SpiritSelectItem",function(...) module(...,_SU"BaseListViewCell",_PS)
SpiritProxy=_RM"heroSpirit.SpiritProxy"
SpiritItemIcon=_RS"itemIcon.SpiritItemIcon"
arm=nil
formationPos=nil
spiritPos=nil
callback_close=nil
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSize(468,140))
a.proxy=SpiritProxy:ins()
a.formationPos=a.proxy.spiritSelectPanel_formationPos
a.spiritPos=a.proxy.spiritSelectPanel_spiritPos
a:initLayout()
end
function initLayout(a)
local b=g.baseJsonUI:new("UI_heroFormation_spiritChooseItem")
b:addEvent(a:createEventTable())
b:addTouchBeginSoundMap(a:createTabSound())
a:addChild(b)
a.itemName=b:getUIByName("Label_name")
a.label_level=b:getUIByName("Label_level")
a.label_progress=b:getUIByName("Label_progress")
a.label_hero=b:getUIByName("Label_hero")
a.image_frame=b:getUIByName("Image_frame")
a.image_bg=b:getUIByName("Image_bg")
a.label_des=b:getUIByName("Label_union")
a.button_equip=b:getUIByName("Button_equip")
a.button_equip:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
b:getUIByName("Image_frame"):setTouchEnabled(true)
end
_B(_M,"createEventTable",4196,"createTabSound",1319,"onTouchIcon",2)
function addItemHandler(a)
a:_nextGuideStep()
if(a.item["formationPos"]==nil)then
a.proxy:sendAddSpirit(a.formationPos,a.spiritPos,a.item)
else
a.proxy:sendTransferSpirit(a.item["formationPos"],a.formationPos,a.item["spiritPos"],a.spiritPos)
end
end
function setData(a,b)
a.item=b
a.itemName:setText(b["dbItem"]["name"])
a.itemName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b["dbItem"]["quality"])))
a.label_level:setText("LV."..b["reinforce_level"])
if(b["dbItem"]["if_progress"]==1)then
a.label_progress:setText(string.format(lang("arm_27"),b["progress_level"]))
else
a.label_progress:setText(" ")
end
a.label_des:setText(" ")
local c=b:getHeroInfo()
local d=nil
if(c)then
d=string.format(lang("hero_spirit_13"),c:getName())
else
d=" "
end
a.label_hero:setText(d)
if(a.item["formationPos"])then
a.button_equip:setTitleText(lang("hero_spirit_14"))
a.button_equip:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal.png")
else
a.button_equip:setTitleText(lang("hero_spirit_15"))
a.button_equip:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal_press.png")
end
a:addAttr(a.item["attrMap"])
a:addIcon()
end
function addIcon(a,b)
if(a._itemIcon)then
a._itemIcon:removeFromParentAndCleanup(true)
a._itemIcon=nil
end
local c=SpiritItemIcon:new()
c:setItemInfo(a.item,120)
a._itemIcon=c
a.image_frame:addChild(c)
end
_B(_M,"addAttr",3627,"createAttribute",6882,"createLabel",7577,"dispose",1547,"createInstance",239,"getGuideEquipBtn",78,"_nextGuideStep",1772,"regNextStep",561) end)
_R("game/modules/heroSpirit/SpiritSelectPanel",function(...) module(...,_SU"BasePanel",_PS)
SpiritSelectItem=_RM"heroSpirit.SpiritSelectItem"
ArmSelectTitleItem=_RM"arm.ArmSelectTitleItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ListViewWithTitleLineAdapter=_RU"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"
ListViewTitleDto=_RS"ListViewTitleDto"
SpiritProxy=_RM"heroSpirit.SpiritProxy"
SpiritUtil=_RM"heroSpirit.SpiritUtil"
cellClass=nil
cellHeight=nil
titleCellHeight=30
function ctor(a,b,c)
super.ctor(a,b,c)
a.formationPos=c["formationPos"]
a.spiritPos=c["spiritPos"]
a.bagItems=c["bagItems"]
a.heroItems=c["heroItems"]
SpiritProxy:ins().spiritSelectPanel_formationPos=a.formationPos
SpiritProxy:ins().spiritSelectPanel_spiritPos=a.spiritPos
a.cellClass=SpiritSelectItem
a.cellHeight=140
a.heroInfo=g.mainData.heroFormationData:getHeroInfo(a.formationPos)
a:regNote()
a:initLayout()
a:setOutSideClose(true)
end
function regNote(a)
regNotification(g.noteConst.HERO_ADD_SPIRIT_OK,a.close,a)
regNotification(g.noteConst.HERO_TRANSFER_SPIRIT_OK,a.close,a)
end
function removeNote(a)
removeNotification(g.noteConst.HERO_ADD_SPIRIT_OK,a)
removeNotification(g.noteConst.HERO_TRANSFER_SPIRIT_OK,a)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_armChoose")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a.panel)
a.checkBox=a.panel:getUIByName("CheckBox_12")
a.checkBox:setSelectedState(false)
a.listView=ListViewWithTitleLineAdapter:new()
a.listView:regUI(a.panel:getUIByName("ListView_10"),a.cellClass,a.cellHeight,ArmSelectTitleItem,titleCellHeight,0,2,468)
a.listView:regCellCreater(a.cellCreater,a)
a.listView:resetData(a:getItems())
a:regGuide()
end
_B(_M,"cellCreater",5439,"getBagItems",4502,"getItems",7848,"createEventTable",2649,"createTabSound",1325,"onCheckBox",4773)
function dispose(a)a:unregGuide()a:removeNote()end
function getName(a)return g.panelNameConst.spiritSelect end
function getGuideName(a)return"SpiritSelectPanel"end
_B(_M,"unregGuide",635,"nextGuide",833,"regGuide",634,"guideProcess",7502,"_guideLogic",7382,"guideClear",108) end)
_R("game/modules/heroSpirit/SpiritUtil",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"sortItem",7618)
function sortMaterial(a,b)
if(a["dbItem"]["if_exp"]>b["dbItem"]["if_exp"])then
return true
elseif(a["dbItem"]["if_exp"]<b["dbItem"]["if_exp"])then
return false
elseif(a["dbItem"]["quality"]<b["dbItem"]["quality"])then
return true
elseif(a["dbItem"]["quality"]>b["dbItem"]["quality"])then
return false
elseif(a["reinforce_level"]<b["reinforce_level"])then
return true
elseif(a["reinforce_level"]>b["reinforce_level"])then
return false
elseif(a["total_exp"]<b["total_exp"])then
return true
elseif(a["total_exp"]>b["total_exp"])then
return false
elseif(a["dbItem"]["id"]<b["dbItem"]["id"])then
return true
elseif(a["dbItem"]["id"]>b["dbItem"]["id"])then
return false
end
return false
end
function calculateCostByRedLevel(a,b)
local c={}
local d=b.red_cost_item[a]
local e=b.red_cost_item_num[a]
for f,g in ipairs(d)do
table.insert(c,{g,e[f]})
end
return c
end
function calculateCostByGoldRank(a,b)
local c={}
local d=b.gold_cost_item[a]
local e=b.gold_cost_num[a]
if type(d)=="number"then
return{{d,e}}
elseif type(d)=="table"then
for f,g in ipairs(d)do
table.insert(c,{g,e[f]})
end
end
return c
end
function calculateCostByDarkGoldRank(a,b)
local c={}
local d=b.darkgold_cost_item[a]
local e=b.darkgold_cost_num[a]
if type(d)=="number"then
return{{d,e}}
elseif type(d)=="table"then
for f,g in ipairs(d)do
table.insert(c,{g,e[f]})
end
end
return c
end
function calculateCostByPurpleGoldRank(a,b)
local c={}
local d=b.purpleGold_cost_item[a]
local e=b.purpleGold_cost_num[a]
if type(d)=="number"then
return{{d,e}}
elseif type(d)=="table"then
for f,g in ipairs(d)do
table.insert(c,{g,e[f]})
end
end
return c
end
function calculateAttr(a,b,c,d,e,f)
local g={}
local h={}
local i={}
for j,k in ipairs(a["base_ids"])do
local l=k[1]
local m={l,calculateAttrBase(a,l,b),calculateAttrBase(a,l,b+1)}
table.insert(g,m)
end
for n,o in ipairs(a["progress_add"])do
local p=o[1]
local q=o[2]
local r={p,q*c,q*(c+1)}
table.insert(h,r)
end
local function s(b)
local c={}
for d=1,b do
local e=a["progress_per_add"][d]
if e then
local f=e[1]
local g=e[2]
c[f]=c[f]or 0
c[f]=c[f]+g
end
local h=a["progress_per_add1"][d]
if h then
local i=h[1]
local j=h[2]
c[i]=c[i]or 0
c[i]=c[i]+j
end
end
return c
end
i=s(c)
local function t(b)
local c={}
local d={}
if b==nil or b<1 then
return c,d
end
for e=1,b do
local f=a["gold_add"..e]
if f then
for g,h in pairs(f)do
local i=h[1]
local j=h[2]
c[i]=c[i]or 0
c[i]=c[i]+j
end
end
f=a["gold_per_add"..e]
if f then
for k,l in pairs(f)do
local m=l[1]
local n=l[2]
d[m]=d[m]or 0
d[m]=d[m]+n
end
end
end
return c,d
end
local u,v=t(d)
local function w(b)
local c={}
local d={}
if b==nil or b<1 then
return c,d
end
for e=1,b do
local f=a["darkgold_add"..e]
if f then
for g,h in pairs(f)do
local i=h[1]
local j=h[2]
c[i]=c[i]or 0
c[i]=c[i]+j
end
end
f=a["darkgold_per_add"..e]
if f then
for k,l in pairs(f)do
local m=l[1]
local n=l[2]
d[m]=d[m]or 0
d[m]=d[m]+n
end
end
end
return c,d
end
local x,y=w(e)
local function z(b)
local c={}
local d={}
if b==nil or b<1 then
return c,d
end
for e=1,b do
local f=a["purpleGold_add"..e]
if f then
for g,h in pairs(f)do
local i=h[1]
local j=h[2]
c[i]=c[i]or 0
c[i]=c[i]+j
end
end
f=a["purpleGold_per_add"..e]
if f then
for k,l in pairs(f)do
local m=l[1]
local n=l[2]
d[m]=d[m]or 0
d[m]=d[m]+n
end
end
end
return c,d
end
local A,B=z(f)
local C={}
local D={}
for E,F in ipairs(g)do
addAttr(F[1],F[2]*(1+((i[F[1]]or 0)+(v[F[1]]or 0)+(y[F[1]]or 0)+(B[F[1]]or 0))/10000),C)
end
for G,H in ipairs(h)do
addAttr(H[1],H[2]*(1+((i[H[1]]or 0)+(v[H[1]]or 0)+(y[H[1]]or 0)+(B[H[1]]or 0))/10000),C)
end
for I,J in pairs(u)do
addAttr(I,J*(1+((i[I]or 0)+(v[I]or 0)+(y[I]or 0)+(B[I]or 0))/10000),C)
end
for K,L in pairs(x)do
addAttr(K,L*(1+((i[K]or 0)+(v[K]or 0)+(y[K]or 0)+(B[K]or 0))/10000),C)
end
for M,N in pairs(A)do
addAttr(M,N*(1+((i[M]or 0)+(v[M]or 0)+(y[M]or 0)+(B[M]or 0))/10000),C)
end
for O,P in pairs(C)do
table.insert(D,{O,math.floor(P)})
end
return D
end
function calculateAttrBase(a,b,c)
local d=a["attrBaseMap"][b]or 0
local e=a["attrGrowMap"][b]or 0
local f=(d+(c-1)*e)
return f
end
function addAttr(a,b,c)local d=c[a]or 0 c[a]=d+b end end)
_R("game/modules/heroSpirit/common/AdvancedCostCell",function(...) module(...,_SU"BaseListViewCell",_PS)
TemplateItem=_RS"item.TemplateItem"
SpiritProxy=_RM"heroSpirit.SpiritProxy"
_B(_M,"createInstance",239)
function _createItemIcon(a,b,c)
a._icon:removeAllChildrenWithCleanup(true)
local d=g.priceIconFactory:createIconById_revert(g.priceTypeConst.ITEM,b,c,g.priceTypeConst.TYPE_4)
a._icon:addChild(d)
d:setAnchorPoint(ccp(.5,.5))
local e=40
local f=40
if g.itemFactory:getItemTypeByTid(b)==g.itemConsts.ITEM_TYPE_SPIRIT then
e=45
f=30
end
d:setPosition(ccp(e,f))
end
function setData(a,b,c)
a._id=b.id
a._needNum=b.num
a._item=TemplateItem:new()
a._advanceItem=b.item
a._item:initData(a._id)
local d=SpiritProxy:ins():getSpiritMaterialNum(a._id,a._advanceItem,true)
a:_createItemIcon(b.id,b.num)
local e=ccc3(g.qualityColourConst.getColourByQualityId(a._item.dbItem.quality))
a._nameLbl:setColor(e)
a._nameLbl:setPosition(ccp(a._icon:getSize().width+10,a._icon:getSize().height-25))
a._nameLbl:setText(a._item.dbItem.name)
a._numLbl:setText(d)
local f=a._nameLbl:getPositionX()
a._numLbl:setPositionX(f)
a._needNumLbl:setText(string.format("/%d",a._needNum))
a._needNumLbl:setPositionX(f+a._numLbl:getSize().width)
local h=ccc3(0xce,0xba,0xad)
if d<a._needNum then
h=ccc3(0xfe,0x1a,0x0e)
end
a._numLbl:setColor(h)
end
_B(_M,"ctor",8188,"getIcon",53,"_clearItem",3584,"dispose",967) end)
_R("game/modules/heroSpirit/component/SpiritAttCell",function(...) module(...,_SU"BaseListViewCell",_PS)
UIEffectUtil=_RU"UIEffectUtil"
_data=nil
_B(_M,"dispose",1680)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_spiritAtt_cell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a.label_att_name=a._panel:getUIByName("Label_att_name")
g.util.addLabelStroke(a.label_att_name,ccc3(0x42,0x1f,0x1b))
a.label_at_num=a._panel:getUIByName("Label_att_num")
a.label_add_att=a._panel:getUIByName("Label_add_att")
a:addNoter()
end
_B(_M,"addNoter",1425,"removeNoter",839)
function onPlay(a,b)
if(b["data"])then
a:playAction()
else
a:stopLabelAction()
end
end
_B(_M,"setData",3007,"updateCell",7499,"playAction",2126,"stopLabelAction",2576) end)
_R("game/modules/heroSpirit/component/SpiritBookEmptyItem",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_spirit_handbook_empty")
a:addChild(a.panel)
a:setSize(CCSize(444,470))
a.panel:getUIByName("Image_icon1"):loadTexture("gameImage/icon/fashion/fashion_book_0.png")
a.panel:getUIByName("Image_icon2"):loadTexture("gameImage/icon/fashion/fashion_book_0.png")
end
_B(_M,"refreshStarRedP",2) end)
_R("game/modules/heroSpirit/component/SpiritBookItem",function(...) module(...,_SU"BaseListViewCell",_PS)
SpiritBookData=g.mainData.spiritBookData
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
BagConsts=_RM"bag.BagConst.BagConsts"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_spirit_handbook_item")
a:addChild(a.panel)
a.titleLab=a.panel:getUIByName("Label_title")
a.imagePnl=a.panel:getUIByName("Panel_image")
a.detailBtn=a.panel:getUIByName("Button_details")
a.bgImg=a.panel:getUIByName("Image_bg")
a.frameImg=a.panel:getUIByName("Image_bg2")
a.midPnl=a.panel:getUIByName("Panel_mid")
a.starPnl=a.panel:getUIByName("Panel_stars")
a.starBtn=a.panel:getUIByName("Button_star")
a.starRed=a.panel:getUIByName("Image_starRed")
a.resetBtn=a.panel:getUIByName("Button_reset")
a.starBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a.resetBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a.star=PetAdvanceStarView:new()
a.star:regUI(a.starPnl,-15,nil,-12,-15,30,30)
for b=1,4 do
a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)
end
a.bookCells={}
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c)
super.setData(a,b,c)
local d=b._data
a.logicData=d
local e=g.databaseManager.spiritBookReader
local f=e:getRowById(d.id)
a.titleLab:setText(f["name"])
local h
if not d.isAct then
h=f["suit_attr"]
else
h=SpiritBookData:createShowTable(d.attrMap)
end
local i=e:getOutputData(d.id)
local j=0
for k=1,4 do
local l=a["label_attr"..k]
local m=h[k]
if(m)then
local n=string.format(lang("translate_1236"),g.databaseManager.affixReader:getAffixNameById(m[1]),m[2]/100)
l:setText(n)
j=k
else
break
end
end
local o=j
for p=1,4-o do
local q=a["label_attr"..(p+o)]
local r=i[p]
if(r)then
local s=string.format("%s+%s%%",g.bookBonusConst.OUTPUT_NAME[r[1]],r[2]/100)
q:setText(s)
j=p
else
q:setText("")
end
end
a:addCell()
a.star:setStarNum(d.star)
a:refreshStarRedP()
end
function refreshStarRedP(a)
a.starRed:setVisible(SpiritBookData._redPoint[a.data._data.id]:getState())
end
function createTabEvent(a)
local b={}
b["Button_star"]=
function()
local b=g.databaseManager.spiritBookReader:getRowById(a.logicData.id)
if not a.logicData.isAct then
g.alertSuspend:showAlert(lang("translate_1116"))
elseif a.logicData.star>=#(b.spirit_star_consume)then
g.alertSuspend:showAlert(lang("translate_1117"))
else
g.moduleManager.open(g.panelNameConst.spiritBookStarUpPanel,a.logicData)
end
end
b["Button_details"]=
function()
g.moduleManager.open(g.panelNameConst.spiritBookStarPreviewPanel,a.logicData.id)
end
b["Button_reset"]=
function()
local b=g.databaseManager.levelLimitReader:getConfig().spirit_enhance_lv_factor[3]
local c=g.mainData.heroFormationData:getAllSpirits()
for d,e in ipairs(c)do
if e.reinforce_level>b then
g.alertSuspend:showAlert(string.format(lang("translate_2056"),b))
return
end
end
local f=g.mainData.bagData.bagItemsData[BagConsts.BAG_SPIRIT]
for h,i in pairs(f)do
if i.reinforce_level>b then
g.alertSuspend:showAlert(string.format(lang("translate_2056"),b))
return
end
end
local j=g.mainData.userdata.currentConfig["spirit_book_reset_times"]
if j-SpiritBookData._resetCount<=0 then
g.alertSuspend:showAlert(lang("translate_1587"))
elseif a.logicData.star==0 then
g.alertSuspend:showAlert(lang("translate_1588"))
else
g.moduleManager.open(g.panelNameConst.spiritBookResetPanel,a.logicData)
end
end
return b
end
_B(_M,"createTabSound",4389)
function addCell(a)
local b=30
local c=50
local d=c
local e=150
local f=500
for h,i in ipairs(a.logicData["spirit_tid"])do
local j=g.databaseManager.spiritInfoReader:getRowById(i)
local k=a:createCell(j)
table.insert(a.bookCells,k)
k:setPositionX(d)
a.imagePnl:addChild(k)
d=d+e+b
local l=SpiritBookData._spiritData[i].isHave
if(l)then
k:setOpacity(255)
k:getUIByName("Image_jihuo"):setVisible(true)
else
k:setOpacity(150)
k:getUIByName("Image_jihuo"):setVisible(false)
end
end
local m=#a.logicData["spirit_tid"]
local n=(m-1)*b+e*m+c*2
a:setSize(CCSize(n,f))
a.bgImg:setSize(CCSize(n-20,f-30))
a.frameImg:setSize(CCSize(n-40,322))
a.midPnl:setPositionX(n/2)
a.detailBtn:setPositionX(n-50)
a.label_attr1:setPositionX(n/2-100)
a.label_attr2:setPositionX(n/2+100)
a.label_attr3:setPositionX(n/2-100)
a.label_attr4:setPositionX(n/2+100)
end
function createCell(a,b)
local c=g.baseJsonUI:new("UI_spirit_handbook_imageCell")
c:getUIByName("Label_name"):setText(b["name"])
c:getUIByName("Image_bg"):loadTexture("gameImage/icon/fashion/fashion_book_0.png")
local d=BaseItemBigIcon:new()
d:setTemplateId(b["id"])
d:setScale(0.9)
c:getUIByName("Panel_location"):addChild(d)
return c
end
_B(_M,"clearData",3818,"dispose",224) end)
_R("game/modules/heroSpirit/component/SpiritBookStarPreviewItem",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_spirit_handbook_starPreview_item")
a:addChild(a.panel)
a.starNumLab=a.panel:getUIByName("Label_starNum")
a.attrLab={}
for c=1,3 do
local d={}
d.attrName=a.panel:getUIByName("Label_attrName"..c)
d.attr=a.panel:getUIByName("Label_attr"..c)
table.insert(a.attrLab,d)
end
end
function setData(a,b,c)
super.setData(a,b,c)
local d=g.databaseManager.affixReader
local e=g.databaseManager.spiritBookStarReader:getRowById(b)
for f=1,3 do
local h=e.star_suit_attr[f]
if h then
a.attrLab[f].attrName:setVisible(true)
a.starNumLab:setText("X"..c)
a.attrLab[f].attrName:setText(string.format(lang("translate_1233"),d:getAffixNameById(h[1])))
a.attrLab[f].attr:setText(string.format("%s%%",h[2]/100))
else
a.attrLab[f].attrName:setVisible(false)
end
end
end end)
_R("game/modules/heroSpirit/component/SpiritInfoUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
item=nil
spiritMainPanel=nil
SpiritDetailCell=_RU"itemsTipsUI.spirit.components.SpiritDetailCell"
SpiritDetailInfo=_RU"itemsTipsUI.spirit.components.SpiritDetailInfo"
SpiritGoldInfo=_RM"armGold.component.SpiritGoldAttrItem"
SpiritDarkGoldInfo=_RM"armDarkGold.component.SpiritDarkGoldAttrItem"
SpiritPurpleGoldInfo=_RM"armPurpleGold.component.SpiritPurpleGoldAttrItem"
FormationProxy=_RM"formation.FormationProxy"
SpiritProxy=_RM"heroSpirit.SpiritProxy"
is_other_view=nil
_B(_M,"ctor",152)
function initLayout(a)
a._proxy=SpiritProxy:ins()
a.panel=g.baseJsonUI:new("UI_spirit_mainItem")
a.listView=a.panel:getUIByName("ListView_info")
end
_B(_M,"dispose",1402,"setItem",1242,"update",706,"removeItem",1305,"addItem",2528)
function updateListView(a)
a._baseCell=SpiritDetailCell:new()
local b=string.format("%s:",lang("hero_spirit_1"))
local c=nil
if(a.is_other_view)then
c=string.format("%s/%s",a.item.reinforce_level,FormationProxy:ins().heroFormationInfo.reinforceMax_spirit)
else
c=string.format("%s/%s",a.item.reinforce_level,a.item:getReinforceMax())
end
a._baseCell:setData(a.item["attrMap"],b,c)
a.listView:pushBackCustomItem(a._baseCell)
local d=a.item.dbItem.if_progress or 0
if d>0 then
local e=SpiritDetailCell:new()
local f=nil
f=string.format("%s/%s",a.item.progress_level,a._proxy:getRefineMaxLevel(a.item))
e:setData(a.item["progressAttrMap"],lang("hero_spirit_2"),f,"public_word_jinglianshuxing",a.item["progressAttrMap_per_show"])
a.listView:pushBackCustomItem(e)
end
local g={}
if(not a.is_other_view)then
for h,i in ipairs(a.item["attrMap"])do
local j,k=i[1],i[2]
local l=a.item:getSpiritBookPerAdd(j)
if(l>0)then
g[j]=l
end
end
else
local m=FormationProxy:ins().heroFormationInfo.spiritBookPerAttr or{}
for n,o in ipairs(a.item["attrMap"])do
local p,q=o[1],o[2]
local r=m[p]or 0
if(r>0)then
g[p]=r/10000
end
end
end
if(a.item.formationPos and next(g))then
local s=SpiritDetailCell:new()
s:setBookData(g)
a.listView:pushBackCustomItem(s)
end
if(a.item.gold_rank and a.item.gold_rank>0)then
local t=SpiritGoldInfo:new()
t:setData(a.item,a.item.gold_rank)
a.listView:pushBackCustomItem(t)
end
if(a.item.darkGold_rank and a.item.darkGold_rank>0)then
local u=SpiritDarkGoldInfo:new()
u:setData(a.item,a.item.darkGold_rank)
a.listView:pushBackCustomItem(u)
end
if(a.item.purpleGold_rank and a.item.purpleGold_rank>0)then
local v=SpiritPurpleGoldInfo:new()
v:setData(a.item,a.item.purpleGold_rank)
a.listView:pushBackCustomItem(v)
end
a._infoCell=SpiritDetailInfo:new()
if(a.item.total_exp>0)then
a._infoCell:setData(string.format(a.item.dbItem.des,a.item.total_exp))
else
a._infoCell:setData(a.item.dbItem.des or"")
end
a.listView:pushBackCustomItem(a._infoCell)
end end)
_R("game/modules/heroSpirit/component/SpiritMaterialItem",function(...) module(...,_SU"BaseListViewCell",_PS)
SpiritProxy=_RM"heroSpirit.SpiritProxy"
SpiritItemIcon=_RS"itemIcon.SpiritItemIcon"
_B(_M,"createInstance",239)
function dispose(a)
if(a.icon)then
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
end
super.dispose(a)
end
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSize(468,140))
a.proxy=SpiritProxy:ins()
a:initLayout()
end
function initLayout(a)
local b=g.baseJsonUI:new("UI_armAndTreasure_chooseItem")
a.panel=b
b:addEvent(a:createEventTable())
b:addTouchBeginSoundMap(a:createTabSound())
a:addChild(b)
a.label_name=b:getUIByName("Label_name")
a.label_exp=b:getUIByName("Label_exp")
a.label_level=b:getUIByName("Label_level")
a.checkBox=b:getUIByName("CheckBox_9")
g.util.addLabelStroke(a.label_name,ccc3(0,0,0))
a.image_bg=b:getUIByName("Image_bg")
end
function setData(a,b,c)
a:clearData()
a.item=b["item"]
a.item_proxy_id=b["id"]
a:updateCell()
end
function updateCell(a)
local b=a.materials_temp[a.item]or 0
local c=nil
if(b>0)then
c=a.item_proxy_id<=b
else
c=false
end
a.checkBox:setSelectedState(c)
a.icon=SpiritItemIcon:new()
a.icon:setTemplateId(a.item["templateId"],120)
a.panel:addChild(a.icon)
local d=a.icon:getSize()
a.icon:setPosition(ccp(10,20))
a.label_name:setText(a.item["dbItem"]["name"])
local e=ccc3(g.qualityColourConst.getColourByQualityId(a.item["dbItem"]["quality"]))
a.label_name:setColor(e)
a.label_level:setText(string.format("LV.%d",a.item["reinforce_level"]))
a.label_exp:setText(lang("exp").."+"..a.item:getMaterialExp())
a:addAttr(a.item["attrMap"])
end
function clearData(a)
a.item=nil
if(a.icon)then
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
end
end
function onclickbgHandler(a)
local b=a.checkBox:getSelectedState()
local c=a._callback(not b,a.item)
if not b then
a.checkBox:setSelectedState(c)
else
a.checkBox:setSelectedState(false)
end
end
_B(_M,"createEventTable",2652,"createTabSound",1983,"addAttr",3627,"createAttribute",6882,"createLabel",7577) end)
_R("game/modules/heroSpirit/component/SpiritMaterialSlot",function(...) module(...,_SU"BaseSlotAdapter",_PS)
SpiritItemIcon=_RS"itemIcon.SpiritItemIcon"
UIEffectUtil=_RU"UIEffectUtil"
function _createIcon(a)
local b=SpiritItemIcon:new()
b:setTemplateId(a._data["templateId"],90)
b:setBgVisible()
local c=b:getSize()
local d=ccp(-c.width*0.5-1,-c.height*0.5+2)
b:setPosition(d)
return b
end
function regImageClose(a,b)a.image_close=b a.image_close:setVisible(false)end
function regImagePlus(a,b)
a.image_plus=b
UIEffectUtil:playFadeOutAndFadeIn(a.image_plus,1.5,1.5)
end
function regImageBlack(a,b)a.image_black=b a.image_black:setVisible(false)end
function addContent(a,b)
super.addContent(a,b)
a.image_close:setVisible(true)
a.image_black:setVisible(true)
end
function removeContent(a)
super.removeContent(a)
a.image_close:setVisible(false)
a.image_black:setVisible(false)
end end)
_R("game/modules/heroSpirit/component/SpiritRefineUIAdapter",function(...) module(...,seeall"lib.Class",_PS)SpiritProxy=_RM"heroSpirit.SpiritProxy"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"SpiritAttCell=_RM"heroSpirit.component.SpiritAttCell"AdvancedCostCell=_RM"heroSpirit.common.AdvancedCostCell"FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"update",706,"setItem",1234)
function _refreshLayout(a)local b=a._item.progress_level local c=a._proxy:getRefineMaxLevel(a._item)local d=a.panel:getUIByName"Image_point"d:setVisible(true)a._lvLbl:setText(string.format("%d/%d",b,c))local e=false local f=false if b>=c then d:setVisible(false)a._nextLvLbl:setText""a._strengthLvLimitLbl:setText""e=true else local h=g.databaseManager.spiritInfoReader:getAdvanceNeedStrengthLv(a._item.templateId,b)if a._item.reinforce_level<h then f=true a._strengthLvLimitLbl:setText(string.format(lang"hero_spirit_3",h))else a._strengthLvLimitLbl:setText""end a._nextLvLbl:setText(string.format("%d/%d",b+1,c))end a:setAttr(e)a:setCost(e,f)end
function setCost(a,b,c)b=b or false c=c or false a.panel:getUIByName"Label_levelMax":setVisible(b)local d=a.panel:getUIByName"Panel_cost"if b or c then d:setVisible(false)else d:setVisible(true)end if b then a._itemListView:resetData{}else local e=a._item.templateId local f=a._item.progress_level local h=g.databaseManager.spiritInfoReader:getAdvanceCoin(e,f)local i=a.panel:getUIByName"Label_cost"i:setText(h)local j=g.databaseManager.spiritInfoReader:getAdvanceItems(e,f)i={}for k,l in ipairs(j)do i[k]={id=l.id,num=l.num,item=a._item}end a._itemListView:resetData(i)end end
function setAttr(a,b)local c={}for d,e in ipairs(a._item.progressAttrMap)do local f={}f.att_name=e[1]f.att_num=g.databaseManager.affixReader:getShowValue(e[1],e[2])local h=e[3]if h and(not b)then local i=h-e[2]f.add_value=g.databaseManager.affixReader:getShowValue(e[1],i)end table.insert(c,f)end for j,k in ipairs(a._item.progressAttrMap_per_show)do local l={}l.att_name=k[1]l.att_num=(k[2]/100).."%"l.is_spirit_add=true local m=k[3]if m and(not b)then local n=m-k[2]l.add_value=(n/100).."%"end table.insert(c,l)end if a._listView then a._listView:resetData(c)end end
function ctor(a)a._proxy=SpiritProxy:ins()a:_initLayout()super.ctor(a)end
function _initLayout(a)a.panel=g.baseJsonUI:new"UI_spirit_refine"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a._lvLbl=a.panel:getUIByName"Label_level"a._nextLvLbl=a.panel:getUIByName"Label_next_level"a._strengthLvLimitLbl=a.panel:getUIByName"Label_levelLimit"a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:getUIByName"ListView_att",SpiritAttCell,45,5,1,200,0)a._itemListView=ListViewWithBaseCellAdapter:new()a._itemListView:regUI(a.panel:getUIByName"ListView_item",AdvancedCostCell,215)local b=a.panel:getUIByName"Button_advance"b:setTitleText(lang"advance")b:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)end
function _refineHandler(a)local b=function()a:_refreshLayout()if a.spiritMainPanel then a.spiritMainPanel:setRedPoint()end FormationTipUtil:showFcTip()AudioEngine.playEffectByID(g.soundConst.SOUND_HERO_LV_UP)g.loadingManager:hideBlankLoading()end a._proxy:refineSpirit(a._item,b)end
function getShowAttrData(a,b)local c={}local d=a._item:getProgressAdd(1)local e=a._item.dbItem.progress_per_add[b+1]for f,h in ipairs(d)do table.insert(c,string.format("%s + %s",g.databaseManager.affixReader:getAffixNameById(h[1]),g.databaseManager.affixReader:getShowValue(h[1],h[2])))end table.insert(c,string.format("%s + %s%%",g.databaseManager.affixReader:getAffixNameById(e[1]),g.databaseManager.affixReader:getShowValue(e[1],e[2]/100)))return c end
function createEventTable(a)local b={}b.Button_advance=function()a:_refineHandler()end return b end
_B(_M,"createTabSound",1816)
function dispose(a)if a._listView then a._listView:dispose()a._listView=nil end if a._itemListView then a._itemListView:dispose()a._itemListView=nil end a.panel:removeFromParentAndCleanup(true)super.dispose(a)end
_B(_M,"upToTopLayer",132,"playAdvanceCostFlyEffect",1860) end)
_R("game/modules/heroSpirit/component/SpiritStrengthUIAdapter",function(...) module(...,seeall"lib.Class",_PS)SpiritAttCell=_RM"heroSpirit.component.SpiritAttCell"SpiritMaterialSlot=_RM"heroSpirit.component.SpiritMaterialSlot"SpiritProxy=_RM"heroSpirit.SpiritProxy"SpiritUtil=_RM"heroSpirit.SpiritUtil"UIEffectUtil=require"ui.UIEffectUtil"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"ProgressBarAdapter=require"ui.progressBar.ProgressBarAdapter"FormationTipUtil=_RM"heroFormation.FormationTipUtil"baowujinglian_1="common/baowujinglian_1"baowujinglian_ui_1="common/baowujinglian_ui_1"item=nil spiritMainPanel=nil effect_material_num=nil effect_level_add=nil is_can_operate=nil is_can_autoAdd=nil is_open_button_strength=nil
function ctor(a)a.proxy=SpiritProxy:ins()a.proxy:initSpiritMatrialMap()a.is_open_button_strength=true a:addNoter()a:loadRes()a:initLayout()a.is_can_operate=true a.is_can_autoAdd=true end
function addNoter(a)regNotification(g.noteConst.SPIRIT_REINFORCE_OK,a.onReinforceOk,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)end
function removeNoter(a)removeNotification(g.noteConst.SPIRIT_REINFORCE_OK,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end
function onReinforceOk(a,b)a.effect_level_add=b.data.up_level a.effect_exp_add=b.data.up_exp a:setItem(a.item)a:playBezier()a.spiritMainPanel.is_item_levelUp=true a:playProgressEffect()a.effect_material_num=nil a.is_can_autoAdd=true end
function playProgressEffect(a)local b,c,d=a.item:getHistoryExpInfo()local e,f,g=a.item:getReinforceExp()local h={lv=b,exp=c,total_exp=d}local i={lv=e,exp=f,total_exp=g}local j=a:getStrengthExpByLevel(b,e)a.progressBarAdapter:play(h,i,j)end
function getStrengthExpByLevel(a,b,c)local d={}if b and c then for e=b,c do d[e]=a.item:getLevelTotalReinforceExp(e)end end return d end
_B(_M,"bagUpdate",2)
function initLayout(a)a.panel=g.baseJsonUI:new"UI_spirit_Strength"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_lv=a.panel:getUIByName"Label_lv"a.label_level=a.panel:getUIByName"Label_level"a.label_exp=a.panel:getUIByName"Label_exp"a.progressBar_exp=a.panel:getUIByName"ProgressBar_exp"a.progressBar_addexp=a.panel:getUIByName"ProgressBar_addexp"a.button_levelUp=a.panel:getUIByName"Button_levelUp"a.button_autoAdd=a.panel:getUIByName"Button_autoAdd"a.button_strength=a.panel:getUIByName"Button_strength"if a.is_open_button_strength then a.button_levelUp:setVisible(false)a.button_autoAdd:setVisible(true)a.button_autoAdd:setPosition(ccp(921,134))a.button_strength:setVisible(true)else a.button_strength:setVisible(false)end a.button_levelUp:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.button_autoAdd:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.button_strength:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a:initMaterialSlot()a._effect_util=ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel)a.listView=ListViewWithBaseCellAdapter:new()a.listView:regUI(a.panel:getUIByName"ListView_att",SpiritAttCell,45,5,1,200,0)a.progressBarAdapter=ProgressBarAdapter:new()a.progressBarAdapter:regUI{label_level=a.label_level,bar=a.progressBar_exp,label_per=a.label_exp}end
function createEventTable(a)local b={}b.Image_cost1=function()a:mSlotHandler(1)end b.Image_cost2=function()a:mSlotHandler(2)end b.Image_cost3=function()a:mSlotHandler(3)end b.Image_cost4=function()a:mSlotHandler(4)end b.Image_cost5=function()a:mSlotHandler(5)end b.Button_levelUp=function()a:onButtonLevelUp()end b.Button_autoAdd=function()a:onButtonAutoAdd()end b.Button_strength=function()a:onButtonStrength()end return b end
function createTabSound(a)local b={}b.Image_cost1=g.soundConst.SOUND_CHAT_SEND_BTN b.Image_cost2=g.soundConst.SOUND_CHAT_SEND_BTN b.Image_cost3=g.soundConst.SOUND_CHAT_SEND_BTN b.Image_cost4=g.soundConst.SOUND_CHAT_SEND_BTN b.Image_cost5=g.soundConst.SOUND_CHAT_SEND_BTN b.Button_levelUp=2 b.Button_autoAdd=2 b.Button_strength=2 return b end
function onButtonStrength(a)if a.is_can_operate==false then return end if a.item:isReinforceLimit()then g.alertSuspend:showAlert(lang"hero_spirit_5")return end a:clearMaterial()a:updateButton()a:calculateAddExp()a.effect_material_num=0 g.moduleManager.open(g.panelNameConst.spiritAutoStrengthPanel,a.item)end
function onButtonAutoAdd(a)if a.is_can_autoAdd==false then return end if a.item:isReinforceLimit()then g.alertSuspend:showAlert(lang"hero_spirit_5")return end local b=a.proxy:getSpiritStrengthMatrialsAuto(a.item)if#b>0 then a:clearMaterial()local c=0 for d=1,5 do local e=b[d]if e then for f=1,e.num do local h=a.proxy.spiritMatrialMap[e]or 0 a.proxy.spiritMatrialMap[e]=h+1 c=c+1 if c>=5 then break end end end if c>=5 then break end end a:addMateril()else g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=200001})end end
function onButtonLevelUp(a)local b=next(a.proxy.spiritMatrialMap)~=nil if b==false then return end if a.is_can_operate==false then return end a.is_can_operate=false a.is_can_autoAdd=false local c=a.proxy:sendReinforceSpirit(a.item)if not c then a.is_can_operate=true a.is_can_autoAdd=true end end
function mSlotHandler(a,b)local c=a:getMaterialSlot(b)if c._data then local d=a.proxy.spiritMatrialMap[c._data]if d and d>1 then a.proxy.spiritMatrialMap[c._data]=d-1 else a.proxy.spiritMatrialMap[c._data]=nil end c:removeContent()a:updateButton()a:calculateAddExp()else if a.item:isReinforceLimit()then g.alertSuspend:showAlert(lang"hero_spirit_5")return end local e=a.proxy:getSpiritStrengthMatrials(a.item)if#e==0 then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=200001})return end a:clearMaterial()for f=1,5 do local h=a:getMaterialSlot(f)h:removeContent()end local i={}i.item=a.item i.close_callback=function()a:addMateril()end g.moduleManager.open(g.panelNameConst.spiritMaterial,i)end end
function dispose(a)a.listView:dispose()a:stopAnimation()a:removeNoter()a:removeRes()if a._effect_util then a._effect_util:dispose()end if a.progressBarAdapter then a.progressBarAdapter:dispose()end a.panel:removeFromParentAndCleanup(true)super.dispose(a)end
function setItem(a,b)a.is_can_operate=true a.is_can_autoAdd=true a:removeItem()a.item=b local c,d,e=a.item:getReinforceExp()a.label_level:setText(c)a.label_exp:setText(d.."/"..e)a.progressBar_exp:setPercent(d/e*100)a.progressBar_addexp:setPercent(0)a:setAttr()a:updateButton()a:calculateAddExp()end
function removeItem(a)a:clearMaterial()if a.progressBarAdapter then a.progressBarAdapter:removeTimer()end end
function setAttr(a)local b={}for c,d in ipairs(a.item.attrMap)do local e={}e.att_name=d[1]e.att_num=g.databaseManager.affixReader:getShowValue(d[1],d[2])local f=d[3]if f then local h=f-d[2]e.add_value=g.databaseManager.affixReader:getShowValue(d[1],h)end table.insert(b,e)end if a.listView then a.listView:resetData(b)end end
_B(_M,"update",706,"getMaterialSlot",2178)
function creatMaterialSlot(a,b)local c=SpiritMaterialSlot:new()c:regUi(a.panel:getUIByName("Image_cost"..b))c:regImageClose(a.panel:getUIByName("Image_close"..b))c:regImagePlus(a.panel:getUIByName("Image_plus"..b))c:regImageBlack(a.panel:getUIByName("Image_cost_black"..b))return c end
function initMaterialSlot(a)for b=1,5 do a["mSlot"..b]=a:creatMaterialSlot(b)end end
function clearMaterial(a)for b=1,5 do local c=a:getMaterialSlot(b)c:removeContent()end a.proxy.spiritMatrialMap={}a:calculateAddExp()end
function addMateril(a)local b={}local c=0 for d,e in pairs(a.proxy.spiritMatrialMap)do c=c+e for f=1,e do table.insert(b,d)end end table.sort(b,SpiritUtil.sortMaterial)for g,h in ipairs(b)do local i=a:getMaterialSlot(g)i:addContent(h)end a.effect_material_num=c a:updateButton()a:calculateAddExp()end
function updateButton(a)local b=0 for c,d in pairs(a.proxy.spiritMatrialMap)do b=b+d end local e=b>0 if a.is_open_button_strength then a.button_levelUp:setVisible(e)a.button_autoAdd:setVisible(not e)end end
function calculateAddExp(a)if a.item==nil then return end a._add_level=0 local b=0 local c=0 for d,e in pairs(a.proxy.spiritMatrialMap)do c=c+e b=b+d:getMaterialExp()*e end local f,h,i=a.item:getReinforceExp()a.label_exp:setText((h+b).."/"..i)a.progressBar_addexp:setPercent((h+b)/i*100)if b>0 then local j=a.item:getReinforceMax()local k=a.item.reinforce_exp+b local l=g.databaseManager.levelUpExpReader:getLevelByTotalExp(k,f,a.item.dbItem.en_id)a._add_level=l-f a.label_level:setText(string.format("%d",l))if a._add_level>0 then a:startAnimation()end else a.label_level:setText(string.format("%d",f))a:stopAnimation()a.progressBar_addexp:setPercent(0)end end
function stopAnimation(a)a.progressBar_addexp:stopAllActions()a.label_lv:stopAllActions()a.label_lv:setOpacity(255)a.label_level:stopAllActions()a.label_level:setOpacity(255)a._is_animation=false sendNotification(g.noteConst.ARM_ADD_ATT_PLAY_ACTION,false)end
function startAnimation(a)if a._is_animation then return end a._is_animation=true UIEffectUtil:playFadeOutAndFadeIn(a.label_lv,1,1)UIEffectUtil:playFadeOutAndFadeIn(a.label_level,1,1)UIEffectUtil:playFadeOutAndFadeIn(a.progressBar_addexp,1,1)sendNotification(g.noteConst.ARM_ADD_ATT_PLAY_ACTION,true)end
function playBezier(a)a:playEffect()if true then return end end
function playEffect(a)a.is_can_operate=true FormationTipUtil:showFcTip()if true then return end end
if not _patchedRecheck4LoadRes_scripts_game_modules_heroSpirit_component_SpiritStrengthUIAdapter_lua_V1 then _patchedRecheck4LoadRes_scripts_game_modules_heroSpirit_component_SpiritStrengthUIAdapter_lua_V1=true function loadRes(a)g.assetManager:loadRes"common/baowujinglian_1"g.assetManager:loadRes"common/baowujinglian_ui_1"end function removeRes(a)g.assetManager:removeRes"common/baowujinglian_1"g.assetManager:removeRes"common/baowujinglian_ui_1"end end end)
_R("game/modules/heroSpirit/component/attr/SpiritBookInfoItemAttr",function(...) module(...,_SU"BaseUI",_PS)SpiritBookData=g.mainData.spiritBookData
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_spirit_handbook_attrTitle")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.titlePnl=a.panel:getUIByName("Panel_title")
a.titleLab=a.panel:getUIByName("Label_title")
a.titleLab:setText(lang("ui_1505"))
end
_B(_M,"createInstance",239)
function setData(a,b)
a.items={}
local c=0
local d=SpiritBookData.attrMap
for e,f in pairs(d)do
c=c+1
local g=a:createItem(e,f)
a.panel:addChild(g)
a.items[c]=g
end
local h=c
a:setSize(CCSize(a.panel:getSize().width,50*(h+1)))
for i,j in ipairs(a.items)do
j:setPosition(ccp(0,-50*i))
end
a.panel:setPosition(ccp(0,50*h))
end
function createItem(a,b,c)
local d=g.databaseManager.affixReader
local e=ccc3(0x2f,0xf1,0x35)
local f=Layout:create()
f:setSize(CCSizeMake(100,50))
local h=Label:create()
h:setFontSize(22)
h:setColor(e)
h:setAnchorPoint(ccp(0,0))
h:setPosition(ccp(100,0))
h:setText(string.format(lang("translate_1233"),d:getName(b)))
f:addChild(h)
local i=string.format("+%s%%",c/100)
local j=Label:create()
j:setFontSize(22)
j:setColor(e)
j:setAnchorPoint(ccp(0,0))
j:setPosition(ccp(380,0))
j:setText(i)
f:addChild(j)
return f
end end)
_R("game/modules/heroSpirit/component/attr/SpiritBookInfoItemGift",function(...) module(...,_SU"BaseUI",_PS)SpiritBookData=g.mainData.spiritBookData
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_spirit_handbook_attrTitle")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.titlePnl=a.panel:getUIByName("Panel_title")
a.titleLab=a.panel:getUIByName("Label_title")
a.titleLab:setText(lang("translate_1118"))
end
_B(_M,"createInstance",239)
function setData(a,b)
a.items={}
local c=0
local d=0
for e,f in ipairs(SpiritBookData._suitData)do
d=d+f.star
end
local h=g.databaseManager.spiritBookGiftReader:getRowById(1)
local i=0
for j=1,#h.star_num do
if d<h.star_num[j]then
break
end
i=j
end
local k={}
for l=1,#h.star_gift do
if l<=i then
k[l]={h.star_gift[l],h.star_num[l],true}
else
k[l]={h.star_gift[l],h.star_num[l],false}
end
end
for m,n in pairs(k)do
c=c+1
local o=a:createItem(m,n)
a.panel:addChild(o)
a.items[c]=o
end
local p=c
a:setSize(CCSize(a.panel:getSize().width,100*p+50))
for q,r in ipairs(a.items)do
r:setPosition(ccp(0,-100*q))
end
a.panel:setPosition(ccp(0,100*p))
end
_B(_M,"createItem",8248) end)
_R("game/modules/heroSpirit/component/attr/SpiritBookInfoLvLimit",function(...) module(...,_SU"BaseUI",_PS)SpiritBookData=g.mainData.spiritBookData
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_spirit_handbook_attrTitle")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.titlePnl=a.panel:getUIByName("Panel_title")
a.titleLab=a.panel:getUIByName("Label_title")
a.titleLab:setText(lang("translate_1234"))
end
_B(_M,"createInstance",239)
function setData(a,b)
a.items={}
local c=0
local d=g.databaseManager.spiritBookGiftReader:getRowById(1).spirit_book_lv_limit
for e,f in pairs(d)do
c=c+1
local h=a:createItem(e,f)
a.panel:addChild(h)
a.items[c]=h
end
local i=c
a:setSize(CCSize(a.panel:getSize().width,50*(i+1)))
for j,k in ipairs(a.items)do
k:setPosition(ccp(0,-50*j))
end
a.panel:setPosition(ccp(0,50*i))
end
function createItem(a,b,c)
local d=g.databaseManager.affixReader
local e
if SpiritBookData.totalStar>=c[1]then
e=ccc3(0x2f,0xf1,0x35)
else
e=ccc3(0xff,0xc8,0x5c)
end
local f=g.baseJsonUI:new("UI_spirit_handbook_lvLimit_info_item")
local h=f:getUIByName("Label_des1")
h:setText(string.format(lang("translate_1235"),c[1],c[2]))
h:setColor(e)
return f
end end)
