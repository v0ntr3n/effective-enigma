local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/bingfu/BingFuBookAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
BingFuBookData=g.mainData.bingFuBookData
BingFuBookInfoItemAttr=_RM"bingfu.component.attr.BingFuBookInfoItemAttr"
_B(_M,"ctor",3268,"initLayout",3884)
function addDataToUI(a)
local b=BingFuBookData.attrMap
for c,d in pairs(b)do
local e=a:createItem(c,d)
a.listView:pushBackCustomItem(e)
end
end
function addDataToUI(a)
a:removeItem()
a.bingFuBookInfoItemAttr=BingFuBookInfoItemAttr:new()
a.bingFuBookInfoItemAttr:setData()
a.listView:pushBackCustomItem(a.bingFuBookInfoItemAttr)
end
_B(_M,"removeItem",1305)
function getName(a)return g.panelNameConst.bingFuBookAttrPanel end end)
_R("game/modules/bingfu/BingFuBookComp",function(...) module(...,_SU"BaseUI",_PS)
ListViewUnfixedWidthDto=_RS"ListViewUnfixedWidthDto"
ListViewUnfixedWidthAdapter=_RU"listViewAdapter.listViewUnfixedWidthAdapter.ListViewUnfixedWidthAdapter"
BingFuBookItem=_RM"bingfu.component.BingFuBookItem"
BingFuBookEmptyItem=_RM"bingfu.component.BingFuBookEmptyItem"
BingFuBookData=g.mainData.bingFuBookData
_B(_M,"ctor",3132)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_bingfu_handbook_comp")
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.bookLV=a.panel:getUIByName("ListView_book")
a.resetTimesLab=a.panel:getUIByName("Label_reset_times")
a.left=a.panel:getUIByName("Image_left")
a.right=a.panel:getUIByName("Image_right")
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
for g,h in ipairs(BingFuBookData._suitData)do
local i=ListViewUnfixedWidthDto:new()
local j=#h.bingfu_tid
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
e=BingFuBookItem:new()
else
e=BingFuBookEmptyItem:new()
end
e:setCellType("type_"..d)
return e
end
_B(_M,"createEventTable",2598,"createTabSound",1314)
function onButtonAttr(a)g.moduleManager.open(g.panelNameConst.bingFuBookAttrPanel)end
_B(_M,"createInstance",239,"dispose",2807)
function regNote(a)
regNotification(g.noteConst.PETBOOK_STARUP,a.onStarUp,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)
end
_B(_M,"removeNote",2385)
function onStarUp(a,b)
local c=30
local d=50
local e=150
local f=ListViewUnfixedWidthDto:new()
local g=BingFuBookData._suitData[b.data]
local h=#g.bingfu_tid
f:setData(g)
f:setCellWidth((h-1)*c+e*h+d*2)
a.bookLVA:changeDataAtIndex(b.data,f)
end
_B(_M,"bagUpdate",2726) end)
_R("game/modules/bingfu/BingFuSelectItem",function(...) module(...,_SU"BaseListViewCell",_PS)
BingFuItemIcon=_RS"itemIcon.BingFuItemIcon"
BingFuExtProxy=_RM"bingfu.ext.BingFuExtProxy"
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
formationPos=nil
pos=nil
function ctor(a,b)
super.ctor(a,b)
a.proxy=BingFuExtProxy:ins()
a:setSize(CCSize(457,160))
a:initLayout()
end
_B(_M,"initLayout",7461,"createEventTable",4196,"createTabSound",1319)
function onTouchIcon(a)
g.moduleManager.open(g.panelNameConst.bingFuExtPanel,{item=a.item,["type"]=0,["is_other_view"]=true})
end
function addItemHandler(a)
if(a.item["formationPos"]==nil)then
a.proxy:sendAddBingFu(a.formationPos,a.item)
else
a.proxy:sendTransferBingFu(a.item["formationPos"],a.formationPos)
end
end
_B(_M,"addProgressLevelStar",5601,"setData",7859)
function getSkillDes(a)
local b=a.item:getCurrentSkill()
return string.format("%s:%s",b.name,b.short_des)
end
function addIcon(a,b)
if(a._itemIcon)then
a._itemIcon:removeFromParentAndCleanup(true)
a._itemIcon=nil
end
local c=BingFuItemIcon:new()
c:setItemInfo(a.item,100)
a._itemIcon=c
a.image_frame:addChild(c)
a:addProgressLevelStar()
end
_B(_M,"addAttr",3627,"createAttribute",6882,"createLabel",7671,"dispose",2,"createInstance",239) end)
_R("game/modules/bingfu/BingFuSelectPanel",function(...) module(...,_SU"BasePanel",_PS)
BingFuUtil=_RM"bingfu.BingFuUtil"
BingFuSelectItem=_RM"bingfu.BingFuSelectItem"
ArmSelectTitleItem=_RM"arm.ArmSelectTitleItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ListViewWithTitleLineAdapter=_RU"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"
ListViewTitleDto=_RS"ListViewTitleDto"
cellClass=nil
cellHeight=nil
titleCellHeight=30
function ctor(a,b,c)
super.ctor(a,b,c)
a.formationPos=c["formationPos"]
a.pos=c["pos"]
a.bagItems=c["bagItems"]
a.heroItems=c["heroItems"]
a.cellClass=BingFuSelectItem
a.cellHeight=160
a.heroInfo=g.mainData.heroFormationData:getHeroInfo(a.formationPos)
a:regNote()
a:initLayout()
a:setOutSideClose(true)
end
function regNote(a)
regNotification(g.noteConst.HERO_ADD_BINGFU_OK,a.close,a)
regNotification(g.noteConst.HERO_TRANSFER_BINGFU_OK,a.close,a)
end
function removeNote(a)
removeNotification(g.noteConst.HERO_ADD_BINGFU_OK,a)
removeNotification(g.noteConst.HERO_TRANSFER_BINGFU_OK,a)
end
_B(_M,"initLayout",7425)
function cellCreater(a,b,c)
local d=a.listView:getCellByCellTypeFromPool("BingFuSelectItem")
if d~=nil then
return d
end
d=a.cellClass:new()
d:setCellType("BingFuSelectItem")
d.callback_close=function()a:close()end
d.formationPos=a.formationPos
d.pos=a.pos
return d
end
_B(_M,"getBagItems",3499)
function getItems(a)
local b={}
local c={}
local d={}
if(a.heroItems)then
for e,f in pairs(a.heroItems)do
table.insert(c,f)
end
end
if(a.bagItems)then
for g,h in pairs(a.bagItems)do
table.insert(d,h)
end
end
table.sort(c,BingFuUtil.sortItem)
table.sort(d,BingFuUtil.sortItem)
local i=ListViewTitleDto:new()
i:setData(lang("hero_spirit_16"))
table.insert(b,i)
for j,k in ipairs(d)do
table.insert(b,k)
end
local l=ListViewTitleDto:new()
l:setData(lang("hero_spirit_17"))
table.insert(b,l)
for m,n in ipairs(c)do
table.insert(b,n)
end
return b
end
_B(_M,"createEventTable",2649,"createTabSound",1325,"onCheckBox",4773,"dispose",166)
function getName(a)return g.panelNameConst.bingFuSelectPanel end end)
_R("game/modules/bingfu/BingFuUtil",function(...) module(...,seeall("lib.Class"),_PS)
BingFuExtProxy=_RM"bingfu.ext.BingFuExtProxy"
function isBingFuCanLevelUp(a,b)
if(BingFuExtProxy:ins():isBingFuCanLevelUpStatus(b)==false)then
return false
end
return true
end
function isBingFuCanProgress(a,b)
if(BingFuExtProxy:ins():isBingFuCanProgress(b)==false)then
return false
end
return true
end
function sortItem(a,b)
if(a["progress_level"]>b["progress_level"])then
return true
elseif(a["progress_level"]<b["progress_level"])then
return false
elseif(a["reinforce_level"]>b["reinforce_level"])then
return true
elseif(a["reinforce_level"]<b["reinforce_level"])then
return false
elseif(a["dbItem"]["quality"]>b["dbItem"]["quality"])then
return true
elseif(a["dbItem"]["quality"]<b["dbItem"]["quality"])then
return false
elseif(a["dbItem"]["id"]<b["dbItem"]["id"])then
return true
elseif(a["dbItem"]["id"]>b["dbItem"]["id"])then
return false
end
return false
end
_B(_M,"sortItem2",7131) end)
_A("game/modules/bingfu/bag/BagBingFuCell","game/modules/bingShu/bag/BagBingShuCell")
_R("game/modules/bingfu/bag/BagBingFuPanel",function(...) module(...,_SM"bag.BaseBagPanel",_PS)
BagBingFuProxy=_RM"bingfu.bag.BagBingFuProxy"
BagBingFuCell=_RM"bingfu.bag.BagBingFuCell"
BagConsts=_RM"bag.BagConst.BagConsts"
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=BagBingFuProxy:ins()
a._index=c and c.index or 1
a:initLayout()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
_B(_M,"dispose",224)
function getName(a)return g.panelNameConst.bagBingFuPanel end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_bingfu_fragment")
a.listview=a.panel:getUIByName("ListView_show")
a.btnBingFuFragment=a.panel:getUIByName("Button_halidom_fragment")
a:addWidget(a.panel)
a:setBlackBg()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:panelReady()
end
function createTabEvent(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_FragRecycle"]=function()g.moduleManager.open(g.panelNameConst.bagFragmentSellPanel,{index=BagConsts.BUTTONBINGFURAGMENT})end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_FragRecycle"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,BagBingFuCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
end
function initBtnInfo(a)
a.btnBingFuFragment:setTitleText(lang("translate_2111"))
a.btnBingFuFragment:setTag(BagConsts.BUTTONBINGFURAGMENT)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.btnBingFuFragment]=function()a:onBtnCallback()end
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.btnBingFuFragment)
end
_B(_M,"onBtnCallback",1869,"update_Items",1063)
function initOthers(a)
a._resourcesUI=ResourcesFreeCombineUI:new()
a:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.BINGFU_COIN})
end end)
_A("game/modules/bingfu/bag/BagBingFuProxy","game/modules/bingShu/bag/BagBingShuProxy")
_R("game/modules/bingfu/component/BingFuBookEmptyItem",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_bingfu_handbook_empty")
a:addChild(a.panel)
a:setSize(CCSize(444,470))
a.panel:getUIByName("Image_icon1"):loadTexture("gameImage/icon/fashion/fashion_book_0.png")
a.panel:getUIByName("Image_icon2"):loadTexture("gameImage/icon/fashion/fashion_book_0.png")
end
_B(_M,"refreshStarRedP",2) end)
_R("game/modules/bingfu/component/BingFuBookItem",function(...) module(...,_SU"BaseListViewCell",_PS)
BingFuBookData=g.mainData.bingFuBookData
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_bingfu_handbook_item")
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
a.image_zhanli=a.panel:getUIByName("Image_zhanli")
a.image_zhanli:setAnchorPoint(ccp(0,0.5))
a.image_fc=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a.image_fc:setText(1000)
a.image_fc:setAnchorPoint(ccp(0,0.5))
a.image_fc:setPositionX(a.image_zhanli:getSize().width)
a.image_zhanli:addChild(a.image_fc)
a.bookCells={}
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c)
super.setData(a,b,c)
local d=b._data
a.logicData=d
local e=g.databaseManager.bingFuBookReader
local f=e:getRowById(d.id)
a.titleLab:setText(f["name"])
local h
if not d.isAct then
h=f["suit_attr"]
else
h=BingFuBookData:createShowTable(d.attrMap)
end
local i=e:getOutputData(d.id)
local j=0
for k=1,4 do
local l=a["label_attr"..k]
local m=h[k]
if(m)then
local n=string.format("%s+%s",g.databaseManager.affixReader:getAffixNameById(m[1]),g.databaseManager.affixReader:getShowValue(m[1],m[2]))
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
local s=string.format("%s+%d%%",g.bookBonusConst.OUTPUT_NAME[r[1]],r[2]/100)
q:setText(s)
j=p
else
q:setText("")
end
end
a:addCell()
a.star:setStarNum(d.star)
local t={}
for u=1,4 do
local v=h[u]
if(v)then
t[v[1]]=v[2]
end
end
a:addFc(AttrCalculateUtil:getAttrMapFc(t))
end
_B(_M,"addFc",5865)
function refreshStarRedP(a)
a.starRed:setVisible(BingFuBookData._redPoint[a.data._data.id]:getState())
end
function createTabEvent(a)
local b={}
b["Button_star"]=
function()
local b=g.databaseManager.bingFuBookReader:getRowById(a.logicData.id)
if not a.logicData.isAct then
g.alertSuspend:showAlert(lang("translate_1116"))
elseif a.logicData.star>=#(b.bingFu_star_consume)then
g.alertSuspend:showAlert(lang("translate_1117"))
else
g.moduleManager.open(g.panelNameConst.bingFuBookStarUpPanel,a.logicData)
end
end
b["Button_details"]=
function()
g.moduleManager.open(g.panelNameConst.bingFuBookStarPreviewPanel,a.logicData.id)
end
b["Button_reset"]=
function()
local b=g.mainData.userdata.currentConfig["bingFu_book_reset_times"]
if b-BingFuBookData._resetCount<=0 then
g.alertSuspend:showAlert(lang("translate_1587"))
elseif a.logicData.star==0 then
g.alertSuspend:showAlert(lang("translate_1588"))
else
g.moduleManager.open(g.panelNameConst.bingFuBookResetPanel,a.logicData)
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
for h,i in ipairs(a.logicData["bingfu_tid"])do
local j=g.databaseManager.bingFuInfoReader:getRowById(i)
local k=a:createCell(j)
table.insert(a.bookCells,k)
k:setPositionX(d)
a.imagePnl:addChild(k)
d=d+e+b
local l=BingFuBookData._bingFuData[i].isHave
if(l)then
k:setOpacity(255)
k:getUIByName("Image_jihuo"):setVisible(true)
else
k:setOpacity(150)
k:getUIByName("Image_jihuo"):setVisible(false)
end
end
local m=#a.logicData["bingfu_tid"]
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
local c=g.baseJsonUI:new("UI_bingfu_handbook_imageCell")
c:getUIByName("Label_name"):setText(b["name"])
c:getUIByName("Image_icon"):loadTexture(string.format("gameImage/icon/%s.png",b["book_icon"]))
return c
end
_B(_M,"clearData",3818,"dispose",224) end)
_R("game/modules/bingfu/component/attr/BingFuBookInfoItemAttr",function(...) module(...,_SU"BaseUI",_PS)BingFuBookData=g.mainData.bingFuBookData
_B(_M,"ctor",152,"initLayout",6056,"createInstance",239)
function setData(a,b)
a.items={}
local c=0
local d=BingFuBookData.attrMap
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
_B(_M,"createItem",7815) end)
_R("game/modules/bingfu/ext/BingFuExtPanel",function(...) module(...,_SU"BasePanel",_PS)BingFuExtProxy=_RM"bingfu.ext.BingFuExtProxy"BingFuInfoUIAdapter=_RM"bingfu.ext.component.BingFuInfoUIAdapter"BingFuStrengthUIAdapter=_RM"bingfu.ext.component.BingFuStrengthUIAdapter"BingFuAdvanceUIAdapter=_RM"bingfu.ext.component.BingFuAdvanceUIAdapter"BingFuGuideUIAdapter=_RM"bingfu.ext.component.BingFuGuideUIAdapter"BingFuIconEffect=_RM"bingfu.main.components.BingFuIconEffect"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"FormationTipUtil=_RM"heroFormation.FormationTipUtil"UIEffectUtil=require"ui.UIEffectUtil"TabButtonList=require"ui.TabButtonList"CircularQueue=require"lib.CircularQueue"FormationUtil=_RM"heroFormation.FormationUtil"PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"TYPE_DEFAULT=0 TYPE_FORMATION=1 PAGE_INFO=1 PAGE_STRENGTH=2 PAGE_ADVANCE=3 PAGE_GUIDE=4 page=nil currentAdapterClass=nil adapterInsMap=nil adapterMap={}adapterMap[PAGE_INFO]=BingFuInfoUIAdapter adapterMap[PAGE_STRENGTH]=BingFuStrengthUIAdapter adapterMap[PAGE_ADVANCE]=BingFuAdvanceUIAdapter adapterMap[PAGE_GUIDE]=BingFuGuideUIAdapter resourcesUIMap={}resourcesUIMap[PAGE_INFO]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_STRENGTH]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_ADVANCE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_GUIDE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
function clear(a)a._is_play_effect=nil if not tolua.isnull(a.bingFuBg)then a.bingFuBg:dispose()a.bingFuBg:removeFromParentAndCleanup(true)a.bingFuBg=nil end a:removeNoter()a:removeRes()if a._resourcesUI then a._resourcesUI:dispose()a._resourcesUI=nil end a.currentAdapterClass=nil a.uiAdapter=nil for b,c in pairs(a.adapterInsMap)do c:dispose()end a.adapterInsMap=nil if a._effect_util then a._effect_util:dispose()a._effect_util=nil end a.bingFuExtProxy=nil a._star:dispose()end
function ctor(a,b,c)super.ctor(a,b,c)a._resourcesUI=nil a.adapterInsMap={}a.page=1 a.item=c.item a.type=c.type or TYPE_DEFAULT a.is_other_view=c.is_other_view or false a:initQueue(c.itemList)a.bingFuExtProxy=BingFuExtProxy:ins()a.bingFuExtProxy:checkDataAvialable(function()a:dataReady()end)end
_B(_M,"dataReady",3664,"addResourceUI",4511)
function addNoter(a)regNotification(g.noteConst.HERO_REMOVE_BINGFU_OK,a.close,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)end
function removeNoter(a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.HERO_REMOVE_BINGFU_OK,a)end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_bingfu_main_in"a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_name=a.panel:getUIByName"Label_name"a.panel_bingfu=a.panel:getUIByName"Panel_halidom"a.image_level_redpoint=a.panel:getUIByName"Image_level_redpoint"a.image_jinjie_redpoint=a.panel:getUIByName"Image_jinjie_redpoint"a.image_red=a.panel:getUIByName"Image_red"a.bt_left=a.panel:getUIByName"Button_left"a.bt_right=a.panel:getUIByName"Button_right"a.button_change=a.panel:getUIByName"Button_change"a.button_takeOff=a.panel:getUIByName"Button_takeOff"a.panel_star=a.panel:getUIByName"Panel_star"a.lb_equipDes=a.panel:getUIByName"Label_equipDes"a._star=PetAdvanceStarView:new()a._star:regUI(a.panel_star,0)a._effect_util=ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel)end
_B(_M,"createTabSound",5386,"createEventTable",6282)
function onButtonChange(a)if a.type==TYPE_FORMATION then local b=a.item:getHeroInfo()if b then local c,d=FormationUtil:getToFitBingFu(a.item.formationPos)if#c>0 or#d then local e={}e.formationPos=a.item.formationPos e.pos=1 e.bagItems=c e.heroItems=d g.moduleManager.open(g.panelNameConst.bingFuSelectPanel,e)a:closeHandler()else g.alertSuspend:showAlert(lang"translate_2108")end end end end
function onButtonTakeOff(a)if a.type==TYPE_FORMATION then a.bingFuExtProxy:sendRemoveBingFu(a.item)end end
function setItem(a)if a.type==TYPE_DEFAULT then a.button_change:setVisible(false)a.button_takeOff:setVisible(false)else a.button_change:setVisible(true)a.button_takeOff:setVisible(true)end a:update_name()a:_addBingFuBg()a:updateRedPoint()a:updateChangeRedPoint()end
function updateChangeRedPoint(a)local b=false if a.type==TYPE_FORMATION then b=FormationUtil:isHaveBetterBingFu(a.item.formationPos)end a.image_red:setVisible(b)end
function update_name(a)if a.item.progress_level and a.item.progress_level>0 then a.label_name:setText(string.format("%s+%s",a.item.dbItem.name,a.item.progress_level))else a.label_name:setText(a.item.dbItem.name)end local b=ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem.quality))a.label_name:setColor(b)local c=a.item:getHeroInfo()local d if c then d=string.format(lang"hero_spirit_13",c:getName())else d=" "end a.lb_equipDes:setText(d)a._star:setStarNum(a.item.progress_level)end
function _addBingFuBg(a)local b=a.item and a.item.dbItem and a.item.dbItem.id or nil if not tolua.isnull(a.bingFuBg)then if a._lastBgTemplateId==b then a.bingFuBg:setDbInfo(a.item.dbItem)return end a.bingFuBg:dispose()a.bingFuBg:removeFromParentAndCleanup(true)a.bingFuBg=nil end a._lastBgTemplateId=b a.bingFuBg=BingFuIconEffect:new()a.bingFuBg:setDbInfo(a.item.dbItem)a.panel_bingfu:addChild(a.bingFuBg)end
_B(_M,"setPage",2913,"initTabButtons",7975,"_tabBtnsHandler",1503,"setTabBtnListVisible",6267,"showUIAdapter",5010)
function getUIAdapter(a,b)local c=a.adapterInsMap[b]if c==nil then local d=adapterMap[b]c=d:new()a.adapterInsMap[b]=c a.panel:addChild(c.panel)c:setItem(a.item)c.bingFuExtPanel=a else c:update(a.item)end c.panel:setVisible(true)return c end
_B(_M,"bagUpdate",188)
function updateRedPoint(a)a.image_level_redpoint:setVisible(false)a.image_jinjie_redpoint:setVisible(false)if not a.item.isActivate then return end local b=a.bingFuExtProxy:isBingFuCanLevelUpStatus(a.item)a.image_level_redpoint:setVisible(b)local c=a.bingFuExtProxy:isBingFuCanProgress(a.item)a.image_jinjie_redpoint:setVisible(c)end
_B(_M,"closeHandler",1210,"initQueue",3950)
function leftHandler(a)if a._is_play_effect then return end if a.queue then a.queue.currentItem=a.queue.currentItem.pre a:touchChangeBingFu()end end
function rightHandler(a)if a._is_play_effect then return end if a.queue then a.queue.currentItem=a.queue.currentItem.next a:touchChangeBingFu()end end
_B(_M,"touchChangeBingFu",6676,"onLevelUp",2785,"playLvUpEffect",774,"updateBingFuAdvanceView",191)
function getName(a)return g.panelNameConst.bingFuExtPanel end
if not _patchedRecheck4LoadRes_scripts_game_modules_bingfu_ext_BingFuExtPanel_lua_V1 then _patchedRecheck4LoadRes_scripts_game_modules_bingfu_ext_BingFuExtPanel_lua_V1=true function loadRes(a)g.assetManager:loadRes"common/wujiangshengji_shengji_down"g.assetManager:loadRes"common/wujiangshengji_shengji_up"end function removeRes(a)g.assetManager:removeRes"common/wujiangshengji_shengji_down"g.assetManager:removeRes"common/wujiangshengji_shengji_up"end end end)
_R("game/modules/bingfu/ext/BingFuExtProxy",function(...) module(...,_SC"BaseProxy",_PS)
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.bingFuData}end
function isBingFuCanLevelUp(a,b)
local c,d,e=b:getReinforceExp()
if(c>=b:getReinforceMax())then
return false,"level_limit"
end
local f=true
local h=e-d
local i=0
for j=1,4 do
local k=b.dbItem.goup_item[j]
local l=g.mainData.bagData:getNumByTempId(k)
if l~=0 then
f=false
end
local m=g.itemFactory:getRecord(k)
i=i+m["enhance_provide_exp"]*l
end
if(h>i)then
if f then
return false,"no_item"
else
return true
end
end
return true
end
function isBingFuCanProgress(a,b,c)
if(b.progress_level>=b:getProgressMax())then
if(c)then g.alertSuspend:showAlert(lang("translate_748"))end
return false
end
if b.reinforce_level<b["dbItem"]["progress_need_lv"][b.progress_level+1]then
if(c)then g.alertSuspend:showAlert(lang("pet_10"))end
return false
end
local d=b.dbItem
local e=b.progress_level+1
if d["bingfu_progress_cost"][e]>g.mainData.userdata.copper then
if(c)then g.alertSuspend:showAlert(lang("pet_11"))end
return false
end
local f,h=d["progress_item_cost"][e][1],d["progress_item_cost"][e][2]
local i,j=d["progress_item_cost_number"][e][1],d["progress_item_cost_number"][e][2]
local k=g.mainData.bagData:getNumByTempId(f)
local l=g.mainData.bagData:getNumByTempId(h)
local m=i<=k and j<=l
if(c)and not m then g.alertSuspend:showAlert(lang("translate_749"))end
return m
end
_B(_M,"getBingFuDataById",1364)
function isBingFuCanLevelUpStatus(a,b)
local c,d,e=b:getReinforceExp()
if(c>=b:getReinforceMax())then
return false
end
local f=true
local h=e-d
local i=0
for j=1,4 do
local k=b.dbItem.goup_item[j]
local l=g.mainData.bagData:getNumByTempId(k)
local m=g.itemFactory:getRecord(k)
i=i+m["enhance_provide_exp"]*l
end
if(h<=i)then
return true
end
return false
end
function reinforceBingFu(a,b,c,d)
g.network:sendMsg("bingfu.levelUp",function(c,e)a:onReinforceBingFu(c,e,b,d)end,{b.dbItem.id,c})
end
function onReinforceBingFu(a,b,c,d,e)
local f=b["exp"]
local h=b["level"]
d:setReinforceLevel(h,f)
if e then
e(b)
end
sendNotification(g.noteConst.BINGFU_REINFORCE_OK,d)
end
function progressBingFu(a,b,c,d)
local e=function(e,f)a:onProgressBingFu(e,f,b,c,d)end
g.network:sendMsg("bingfu.addStar",e,{b.dbItem.id})
end
function onProgressBingFu(a,b,c,d,e,f)
if b=="ok"then
d:setProgressLevel(d.progress_level+1)
g.spendManager:spendByInfo(g.priceTypeConst.COPPER,f)
if e then
e()
end
sendNotification(g.noteConst.BINGFU_PROGRESS_OK,d)
end
end
function sendAddBingFu(a,b,c)
g.network:sendMsg("bingfu.equip",
function(d,e)
a:onAddBingFu(d,e,b,c)
end,
{c.dbItem["id"],b})
end
function onAddBingFu(a,b,c,d,e)
local f=g.mainData.heroFormationData:getHeroInfo(d)
local h=AttrCalculateUtil:getShowAttrMap(f)
local i=g.mainData.heroFormationData:getBingFuInfo(d)
i:addItem(e)
sendNotification(g.noteConst.HERO_ADD_BINGFU_OK,{e})
local j=FormationTipUtil:getHeroAttrChange(h,f)
g.tipsManager:showAttributeChangeTips({["attr"]=j,["gap"]=-50})
FormationTipUtil:showFcTip()
end
function sendRemoveBingFu(a,b)
local c=b["formationPos"]
g.network:sendMsg("bingfu.unload",
function(b,d)
a:onRemoveBingFu(b,d,c)
end,
{c})
end
function onRemoveBingFu(a,b,c,d)
local e=g.mainData.heroFormationData:getHeroInfo(d)
local f=AttrCalculateUtil:getShowAttrMap(e)
local h=g.mainData.heroFormationData:getBingFuInfo(d)
h:removeItem()
sendNotification(g.noteConst.HERO_REMOVE_BINGFU_OK,1)
local i=FormationTipUtil:getHeroAttrChange(f,e)
g.tipsManager:showAttributeChangeTips({["attr"]=i,["gap"]=-50})
FormationTipUtil:showFcTip()
end
function sendTransferBingFu(a,b,c)
g.network:sendMsg("bingfu.transfer",
function(d,e)
a:onTransferBingFu(d,e,b,c)
end,
{b,c})
end
function onTransferBingFu(a,b,c,d,e)
local f=g.mainData.heroFormationData:getHeroInfo(e)
local h=AttrCalculateUtil:getShowAttrMap(f)
local i=g.mainData.heroFormationData:getBingFuInfo(d)
local j=g.mainData.heroFormationData:getBingFuInfo(e)
local k=i:getItem()
i:removeItem()
j:addItem(k)
local l={}
l[1]=k
sendNotification(g.noteConst.HERO_TRANSFER_BINGFU_OK,l)
local m=FormationTipUtil:getHeroAttrChange(h,f)
g.tipsManager:showAttributeChangeTips({["attr"]=m,["gap"]=-50})
FormationTipUtil:showFcTip()
end end)
_R("game/modules/bingfu/ext/component/BingFuAdvanceAttrs",function(...) module(...,_SU"BaseUI",_PS)
BingFuAdvanceCell=_RM"bingfu.ext.component.BingFuAdvanceCell"
CELL_WIDTH=400
CELL_HEIGHT=30
_B(_M,"createInstance",199,"ctor",3020)
function createAttrsUI(a)
for b=a.cell_num,1,-1 do
a["cell"..b]=BingFuAdvanceCell:new()
a:addChild(a["cell"..b])
a["cell"..b]:setPositionY((a.cell_num-b)*CELL_HEIGHT)
end
a:setSize(CCSize(CELL_WIDTH,CELL_HEIGHT*a.cell_num))
end
_B(_M,"dispose",115) end)
_R("game/modules/bingfu/ext/component/BingFuAdvanceCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",2331)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_bingfu_attrs_cell2")
a.lb_attrName=a.panel:getUIByName("Label_attrName")
a.lb_attr=a.panel:getUIByName("Label_attr")
a.lb_attrAfter=a.panel:getUIByName("Label_attrAfter")
a.img_point=a.panel:getUIByName("Image_point")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"dispose",2) end)
_R("game/modules/bingfu/ext/component/BingFuAdvanceOkPanel",function(...) module(...,_SU"tierPromotion.BaseUpgradeOkPanel",_PS)
BingFuIconEffect=_RM"bingfu.main.components.BingFuIconEffect"
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
jinengjiesuoTX="common/jinengjiesuoTX"
_extraRes={jinengjiesuoTX}
_uiJson="UI_bingfu_UpgradeSucess"
_starMode="bingfu"
_attrCount=6
_rollCount=7
_fixedAction12Frames=260
_giftEffectMode="bingfu_gift"
_iconEffectKey="BingFuIconEffect"
_disposeStarsInDispose=true
_B(_M,"parseArgs",936)
function updateValue(a)a:_updateBingfuStyleValue(a.item.progress_level-1,"short_des",true)end
function getName(a)return g.panelNameConst.bingFuAdvanceOkPanel end end)
_R("game/modules/bingfu/ext/component/BingFuAdvanceSlot",function(...) module(...,_SU"BaseSlotAdapter",_PS)
function _createIcon(a)
local b=g.priceIconFactory:createIconById(4,a._data,1,g.priceTypeConst.TYPE_4,false)
return b
end
_B(_M,"setIconOpacity",3116) end)
_R("game/modules/bingfu/ext/component/BingFuAdvanceUIAdapter",function(...) module(...,seeall"lib.Class",_PS)PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"BingFuExtProxy=_RM"bingfu.ext.BingFuExtProxy"BingFuAdvanceSlot=_RM"bingfu.ext.component.BingFuAdvanceSlot"BingFuAdvanceAttrs=_RM"bingfu.ext.component.BingFuAdvanceAttrs"
_B(_M,"dispose",4433)
function ctor(a)a.proxy=BingFuExtProxy:ins()a:initLayout()a:regNote()end
_B(_M,"regNote",1430,"removeNote",841)
function initLayout(a)a.panel=g.baseJsonUI:new"UI_bingfu_progress"a.panel_level1=a.panel:getUIByName"Panel_pos1"a.panel_level2=a.panel:getUIByName"Panel_pos2"a.panel_attrs=a.panel:getUIByName"Panel_10"a.lb_name1=a.panel:getUIByName"Label_name1"a.lb_name2=a.panel:getUIByName"Label_name2"a.lb_num1=a.panel:getUIByName"Label_num1"a.lb_num2=a.panel:getUIByName"Label_num2"a.lb_full=a.panel:getUIByName"Label_full"a.img_gift=a.panel:getUIByName"Image_giftUnlock"a.img_gift2=a.panel:getUIByName"Image_giftUnlock2"a.lb_cost=a.panel:getUIByName"Label_wasteValue"a.lb_waste=a.panel:getUIByName"Label_waste"a.img_silver=a.panel:getUIByName"Image_silver"a.img_point=a.panel:getUIByName"Image_point"a.lb_require=a.panel:getUIByName"Label_condition"a.lb_name1:setText" "a.lb_num1:setText" "a.lb_name2:setText" "a.lb_num2:setText" "g.util.addLabelStrokeHex(a.lb_waste,"5c3320")g.util.addLabelStrokeHex(a.lb_cost,"5c3320")a.bt_progress=a.panel:getUIByName"Button_progress"a.panel_herogift=a.panel:getUIByName"Panel_herogift"a.lb_herogift=a.panel:getUIByName"Label_herogift"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.star1=PetAdvanceStarView:new()a.star2=PetAdvanceStarView:new()a.star1:regUI(a.panel_level1,100,nil,-12,nil,30,30)a.star2:regUI(a.panel_level2,100,nil,-12,nil,30,30)a:initSlot()end
_B(_M,"initSlot",5554,"createEventTable",5061,"createTabSound",3221,"onTouchSlot1",2928,"onTouchSlot2",2929)
function onButtonProgress(a)if a.proxy:isBingFuCanProgress(a.item,true)==false then return end local b=function()a:updateValue()a.bingFuExtPanel:updateBingFuAdvanceView()g.moduleManager.open(g.panelNameConst.bingFuAdvanceOkPanel,{item=a.item})end a.proxy:progressBingFu(a.item,b,a.cost_copper)end
_B(_M,"clearCellAttrs",4323)
function createCellAttrs(a)local b=#a.item.dbItem.base_ids if a.cell_attrs and not tolua.isnull(a.cell_attrs)and a._cell_attrs_count==b then return end a:clearCellAttrs()a._cell_attrs_count=b a.cell_attrs=BingFuAdvanceAttrs:new(b)a.panel_attrs:addChild(a.cell_attrs)a.cell_attrs:setPositionY((a.panel_attrs:getSize().height-a.cell_attrs:getSize().height)/2)end
_B(_M,"setItem",1243,"update",1243,"updateCopper",5463,"updateValue",5414)
function updateValue_normal(a)a.lb_full:setVisible(a.isProgressMax)a.lb_cost:setVisible(not a.isProgressMax)a.img_silver:setVisible(not a.isProgressMax)local b=a.item.progress_level+1 if b>=a.item:getProgressMax()then b=a.item:getProgressMax()end local c=a.item.progress_level+1 a.item_id_1,a.item_id_2=a.record.progress_item_cost[c][1],a.record.progress_item_cost[c][2]local d,e=a.record.progress_item_cost_number[c][1],a.record.progress_item_cost_number[c][2]a.slot_1:addContent(a.item_id_1)a.slot_1 ._ui:setVisible(true)a.lb_num1:setVisible(true)a.lb_name1:setText(g.priceIconFactory:getPriceNameByTypeAndID(4,a.item_id_1))a.lb_name1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(4,a.item_id_1))))local f=g.mainData.bagData:getNumByTempId(a.item_id_1)a.lb_num1:setText(string.format("%s/%s",f,d))local h=f<d a.slot_1:setIconOpacity(h)if h then a.lb_num1:setColor(ccc3(0xdc,0x37,0x37))else a.lb_num1:setColor(ccc3(0xce,0xba,0xad))end if e>0 then a.slot_2 ._ui:setVisible(true)a.slot_2:addContent(a.item_id_2)a.lb_name2:setText(g.priceIconFactory:getPriceNameByTypeAndID(4,a.item_id_2))a.lb_name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(4,a.item_id_2))))local i=g.mainData.bagData:getNumByTempId(a.item_id_2)a.lb_num2:setText(string.format("%s/%s",i,e))local j=i<e a.lb_num2:setVisible(true)a.slot_2:setIconOpacity(j)a.slot_2 ._ui:setVisible(true)if j then a.lb_num2:setColor(ccc3(0xdc,0x37,0x37))else a.lb_num2:setColor(ccc3(0xce,0xba,0xad))end else a.slot_2 ._ui:setVisible(false)a.lb_num2:setVisible(false)end a.star1:setStarNum(a.item.progress_level)a.star2:setStarNum(b)a:updateCopper(a.record.bingfu_progress_cost[c]or 0)a.img_point:setVisible(true)local k=a.item:getProgressAdd(1)for l=1,#a.item.dbItem.base_ids do local m=a.cell_attrs["cell"..l].lb_attrName local n=a.cell_attrs["cell"..l].lb_attr local o=a.cell_attrs["cell"..l].lb_attrAfter local p=a.cell_attrs["cell"..l].img_point o:setVisible(true)p:setVisible(true)local q=a.item.attrMap[l]local r=k[l]if q then local s=g.databaseManager.affixReader:getName(q[1])local t=q[2]+r[2]m:setText(s)n:setText(q[2]or 0)o:setText(t or 0)else m:setText" "n:setText" "o:setText" "p:setVisible(false)end end if a.item.reinforce_level>=a.item.dbItem.progress_need_lv[a.item.progress_level+1]then a.lb_require:setColor(ccc3(0x2f,0xf1,0x35))a.lb_require:setText""else a.lb_require:setColor(ccc3(0xff,0x1e,0x1e))a.lb_require:setText(string.format(lang"pet_4",a.item.dbItem.progress_need_lv[a.item.progress_level+1]))end end
function updateValue_max(a)local b=a.item.progress_level if a.item:getProgressMax()==b then a.lb_num1:setVisible(false)a.lb_num2:setVisible(false)a.slot_1 ._ui:setVisible(false)a.slot_2 ._ui:setVisible(false)end a.panel_level2:setVisible(false)a.star1:setStarNum(a.item.progress_level)a.lb_name1:setText" "a.lb_name2:setText" "a.lb_full:setVisible(a.isProgressMax)a:updateCopper(0)a.img_point:setVisible(true)local c=a.item:getProgressAdd(1)for d=1,#a.item.dbItem.base_ids do local e=a.cell_attrs["cell"..d].lb_attrName local f=a.cell_attrs["cell"..d].lb_attr local h=a.cell_attrs["cell"..d].lb_attrAfter local i=a.cell_attrs["cell"..d].img_point local j=a.item:getProgressMax()>b h:setVisible(j)i:setVisible(j)local k=a.item.attrMap[d]local l=c[d]if k then local m=g.databaseManager.affixReader:getName(k[1])local n=k[2]+l[2]e:setText(m)f:setText(k[2]or 0)h:setText(n or 0)else e:setText" "f:setText" "h:setText" "i:setVisible(false)end end a.lb_require:setText""end
_B(_M,"onBagChange",8376)
function updateGift(a)if a.label_giftName==nil then a.label_giftName=Label:create()a.label_giftName:setFontSize(22)a.label_giftName:setAnchorPoint(ccp(0,0))a.label_giftName:setPosition(ccp(75,-12))a.img_gift:addChild(a.label_giftName)end if a.isProgressMax then a.label_giftName:setText" "a.panel_herogift:setVisible(false)return end local b=a.item.progress_level+1 local c=a.item:getNextProgressGift(a.item.progress_level)local d=""local e=""if c then local f if c.type==1 then f=g.databaseManager.herogiftReader:getRowById(c.gift_id)a.img_gift:loadTexture"jsonUI/publicSource/word/public_word_tianfujiesuo.png"a.img_gift2:loadTexture"jsonUI/publicSource/word/public_word_tianfujiesuo.png"a.lb_herogift:setText(f.des)else f=g.databaseManager.skillReader:getRowById(c.gift_id)a.img_gift:loadTexture"jsonUI/publicSource/word/public_word_jinengjiesuo.png"a.img_gift2:loadTexture"jsonUI/publicSource/word/public_word_jinengjiesuo.png"a.lb_herogift:setText(f.short_des)end e=string.format(lang"translate_2104",f.name,b)a.label_giftName:setText(e)a.panel_herogift:setVisible(true)else a.label_giftName:setText" "a.panel_herogift:setVisible(false)end end end)
_A("game/modules/bingfu/ext/component/BingFuGuideUIAdapter","game/modules/bingShu/component/BingShuGuideUIAdapter")
_R("game/modules/bingfu/ext/component/BingFuInfoUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
BingFuItemGift=_RM"bingfu.ext.component.attr.BingFuItemGift"
BingFuDetailInfoCell=_RM"bingfu.ext.component.attr.BingFuDetailInfoCell"
BingFuAttrDetailCell=_RM"bingfu.ext.component.attr.BingFuAttrDetailCell"
BingFuInfoItemSkill=_RM"bingfu.ext.component.attr.BingFuInfoItemSkill"
_B(_M,"ctor",152,"initLayout",3885)
function setItem(a,b)
a:removeItem()
a.item_attr=BingFuAttrDetailCell:new()
a.item_attr:setData(b.attrMap)
a.listView:pushBackCustomItem(a.item_attr)
a.item_skill=BingFuInfoItemSkill:new()
a.item_skill:setItem(b)
a.listView:pushBackCustomItem(a.item_skill)
a.item_gift=BingFuItemGift:new()
a.item_gift:setItem(b)
a.listView:pushBackCustomItem(a.item_gift)
a.bingFuDetailInfo=BingFuDetailInfoCell:new()
a.bingFuDetailInfo:setItem(b)
a.listView:pushBackCustomItem(a.bingFuDetailInfo)
end
_B(_M,"setDbItem",592,"update",1346,"removeItem",1305,"dispose",1402) end)
_R("game/modules/bingfu/ext/component/BingFuStrengthAttrs",function(...) module(...,_SU"BaseUI",_PS)
BingFuStrengthCell=_RM"bingfu.ext.component.BingFuStrengthCell"
CELL_WIDTH=400
CELL_HEIGHT=30
_B(_M,"createInstance",199,"ctor",3020)
function createAttrsUI(a)
for b=a.cell_num,1,-1 do
a["cell"..b]=BingFuStrengthCell:new()
a:addChild(a["cell"..b])
a["cell"..b]:setPositionY((a.cell_num-b)*CELL_HEIGHT)
end
a:setSize(CCSize(CELL_WIDTH,CELL_HEIGHT*a.cell_num))
end
_B(_M,"dispose",115) end)
_R("game/modules/bingfu/ext/component/BingFuStrengthCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",2331)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_bingfu_attrs_cell")
a.lb_attrName=a.panel:getUIByName("Label_attrName")
a.lb_attr=a.panel:getUIByName("Label_attr")
a.lb_attrAdd=a.panel:getUIByName("Label_attrAdd")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"dispose",2) end)
_R("game/modules/bingfu/ext/component/BingFuStrengthUIAdapter",function(...) module(...,seeall"lib.Class",_PS)BingFuExtProxy=_RM"bingfu.ext.BingFuExtProxy"BaseItemIcon=_RM"heroFormation.component.HeroLvUpItemIcon"ProgressBarAdapter=require"ui.progressBar.ProgressBarAdapter"BingFuStrengthAttrs=_RM"bingfu.ext.component.BingFuStrengthAttrs"UIEffectUtil=require"ui.UIEffectUtil"
_B(_M,"dispose",4686)
function ctor(a,b,c)super.ctor(a,b,c)a.proxy=BingFuExtProxy:ins()a.proxy:checkDataAvialable(function()a:dataReady()end)end
_B(_M,"dataReady",2362)
function initLayout(a)a.panel=g.baseJsonUI:new"UI_bingfu_levelUp"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_level=a.panel:getUIByName"Label_level"a.label_exp=a.panel:getUIByName"Label_exp"a.bar=a.panel:getUIByName"ProgressBar_7"a.panel_attrs=a.panel:getUIByName"Panel_attrs"a.panel:getUIByName"Button_levelUpFive":enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.panel:getUIByName"Button_levelUp":enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.panel:getUIByName"Button_levelUpFive":setTitleOffsetPosition(ccp(0,2))a.panel:getUIByName"Button_levelUp":setTitleOffsetPosition(ccp(0,2))a.progressBarAdapter=ProgressBarAdapter:new()a.progressBarAdapter:regUI{label_level=a.label_level,bar=a.bar,label_per=a.label_exp}local b=function(b)if b and a.item:isReinforceLimit()then a.label_exp:setText(lang"ui_4147")end end a.progressBarAdapter.callback=b end
_B(_M,"initItem",7997,"createEventTable",6755,"createTabSound",4995,"regNote",1430,"removeNote",841,"onBagChange",6518)
function checkBingFuLevelUpRequest(a,b)local c,d=a.proxy:isBingFuCanLevelUp(b)if d=="level_limit"then g.alertSuspend:showAlert(lang"translate_745")elseif d=="no_item"then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a.itemList[1]})end return c end
_B(_M,"playEffect",1859)
function onButtonLvUp(a,b)if a.isBtnAvailable==true then if a:checkBingFuLevelUpRequest(a.item)==false then return end local c,d,e=a.item:getReinforceExp()if d>=e then b=0 end local f=function(b)a:onLvUp(b)end a.isBtnAvailable=false a.proxy:reinforceBingFu(a.item,b,f)end end
function onLvUp(a,b)a.isBtnAvailable=true local c=b.level-a.v1 local d=b.item local e={}local f=a.item:getReinforceExp()local g=a.item:getReinforceAdd(f)local h=a.item:getReinforceAdd(f-c)for i,j in ipairs(a.item.attrMap)do g[i][2]=g[i][2]-h[i][2]table.insert(e,g[i])end local k=function()a.bingFuExtPanel:onLevelUp(c,e)end a:playEffect(k,d)a:updateValue(true)end
_B(_M,"onTouchSlot",4017,"setItem",4505,"clearCellAttrs",4323)
function createCellAttrs(a)local b=#a.item.dbItem.base_ids if a.cell_attrs and not tolua.isnull(a.cell_attrs)and a._cell_attrs_count==b then return end a:clearCellAttrs()a._cell_attrs_count=b a.cell_attrs=BingFuStrengthAttrs:new(b)a.panel_attrs:addChild(a.cell_attrs)a.cell_attrs:setPositionY((a.panel_attrs:getSize().height-a.cell_attrs:getSize().height)/2)end
_B(_M,"update",3615,"setHistoryExpInfo",2204,"getHistoryExpInfo",1221,"updateValue",8270,"getProgressExpMap",3966)
if not _patchedRecheck4LoadRes_scripts_game_modules_bingfu_ext_component_BingFuStrengthUIAdapter_lua_V1 then _patchedRecheck4LoadRes_scripts_game_modules_bingfu_ext_component_BingFuStrengthUIAdapter_lua_V1=true function loadRes(a)g.assetManager:loadRes"common/wujiangshengji_bao"end function removeRes(a)g.assetManager:removeRes"common/wujiangshengji_bao"end end end)
_A("game/modules/bingfu/ext/component/attr/BingFuAttrDetailCell","game/modules/bingShu/component/attr/BingShuAttrDetailCell")
_A("game/modules/bingfu/ext/component/attr/BingFuDetailInfoCell","game/modules/bingShu/component/attr/BingShuDetailInfoCell")
_R("game/modules/bingfu/ext/component/attr/BingFuInfoItemSkill",function(...) module(...,_SU"BaseUI",_PS)
BingFuInfoItemSkillItem=_RM"bingfu.ext.component.attr.BingFuInfoItemSkillItem"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_petDetail_skill")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.titlePanel=a.panel:getUIByName("Panel_4")
a._container=a.panel:getUIByName("Panel_container")
a.class=BingFuInfoItemSkillItem
end
_B(_M,"createInstance",239,"setItem",2024)
function addSkillItem(a,b)
a._container:removeAllChildrenWithCleanup(true)
local c=0
for d,e in ipairs(b)do
local f=e["gift_id"]
local g=a.class:new()
local h=a.item.progress_level
local i=e["require_level"]
local j=e["skill_level"]
g:setSkillId(f,i,j,h)
g:setPosition(ccp(0,c-170))
c=c+180
a._container:addChild(g)
end
a.titlePanel:setPositionY(c)
local k=10
a:setSize(CCSize(a.panel:getSize().width,c+a.titlePanel:getSize().height+k))
end
_B(_M,"update",2) end)
_R("game/modules/bingfu/ext/component/attr/BingFuInfoItemSkillItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_bingfu_skillmore")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.label_name=a.panel:getUIByName("Label_name")
a.label_name2=a.panel:getUIByName("Label_name2")
a.label_des=a.panel:getUIByName("Label_des")
a.panel_attr=a.panel:getUIByName("Panel_attr")
a.image_skill=a.panel:getUIByName("Image_skill")
for b=1,4 do
a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)
a["label_attr"..b]:setText(" ")
end
end
_B(_M,"creatStarLayer",7170)
function setSkillId(a,b,c,d,e)
a.record=g.databaseManager.skillReader:getRowById(b)
local f=ImageView:create()
f:ignoreContentAdaptWithSize(false)
f:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a.record["icon"]))
f:setSize(CCSize(80,80))
a.image_skill:addChild(f)
a.image_skill:loadTexture(string.format("gameImage/frame/frame_%s.png",a.record["quality"]or 1))
f:setAnchorPoint(ccp(0.5,0.5))
local h=nil
if(e>=c)then
h=ccc3(0x2f,0xf1,0x35)
else
h=ccc3(0xff,0xf8,0xd0)
f:setOpacity(150)
end
a.label_name:setColor(h)
a.label_des:setColor(h)
a.label_name2:setColor(h)
for i=1,4 do
a["label_attr"..i]:setColor(h)
end
if(e>=c)then
a.label_name:setText(string.format("%s",a.record["name"]))
a.label_name2:setText("")
else
a.label_name:setText(string.format("%s(",a.record["name"]))
a.label_name2:setText(lang("pet_2"))
local j=a.label_name:getSize().width
local k=a:creatStarLayer(c)
k:setPositionX(j)
a.label_name:addChild(k)
local l=k:getSize().width
a.label_name2:setPositionX(j+l+a.label_name:getPositionX())
end
a.label_des:setVisible(true)
a.label_des:setText(a:getSkillDes(a.record,e))
a.panel_attr:setVisible(false)
end
_B(_M,"createInstance",239,"getSkillValue",4143,"getSkillDes",6262) end)
_R("game/modules/bingfu/ext/component/attr/BingFuItemGift",function(...) module(...,_SU"BaseUI",_PS)_titleLbl=nil
function ctor(a)a:initLayout()end
function ctor(a)a:initLayout()end
_B(_M,"initLayout",6798,"setItem",3727,"_getColor",4515,"_getGiftNum",193,"_creatLabelName",4894,"_creatLabelDes",6129)
function _initGift(a)
a._container:removeAllChildrenWithCleanup(true)
local b=a.gift_data
local c=a.progress_level
local d=0
local e=150
local f=a:_getGiftNum()
if(f==0)then
local h=Label:create()
h:setColor(ccc3(0xec,0xd7,0xb7))
h:setFontSize(22)
h:setAnchorPoint(ccp(0.5,1))
a._container:addChild(h)
h:setText(lang("translate_2105"))
d=d+35
h:setPosition(ccp(225,d))
d=d+20
a.titlePanel:setPositionY(d)
local i=10
local j,k=a.panel:getSize().width,d+a.titlePanel:getSize().height
a:setSize(CCSize(j,k+i))
return
end
for l=f,1,-1 do
local m=b[l]
local n,o,p=m.level,m.gift_id,m.type
local q=(n<=c)and(a.isActivate)
local r,s=a:_getColor(q)
local t
if p==1 then
t=g.databaseManager.herogiftReader:getRowById(o)
elseif p==2 then
t=g.databaseManager.skillReader:getRowById(o)
end
local u=a:_creatLabelName(s,t["name"])
a._container:addChild(u)
local v=t.des or t["short_des"]
local w=string.format("<tp=1,c=%s,fs=22,>%s@|",r,v)
if(n>c)then
w=string.format("<tp=1,c=ffc85c,fs=22,>"..lang("translate_2106").."@|",n)..w
elseif n==0 and(not a.isActivate)then
w=string.format("<tp=1,c=ffc85c,fs=22,>"..lang("translate_2107").."@|")..w
end
w="<>"..w
local x=a:_creatLabelDes(w)
a._container:addChild(x)
d=d+x:getTextHeight()+7
u:setPosition(ccp(35,d))
x:setPosition(ccp(e,d))
if(image_gift)then
image_gift:setPosition(ccp(-7,d+5))
end
end
d=d+3
a.titlePanel:setPositionY(d)
local y=10
a:setSize(CCSize(a.panel:getSize().width,d+a.titlePanel:getSize().height+y))
end
_B(_M,"update",2,"createInstance",239) end)
_R("game/modules/bingfu/main/BingFuMainProxy",function(...) module(...,_SC"BaseProxy",_PS)
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.bingFuData}end
function getBingFuIconData(a,b)
local c=g.databaseManager.bingFuInfoReader:getAllIds()
if b then
local d={}
for e,f in ipairs(c)do
for h,i in ipairs(b)do
local j=a:getBingFuDataById(f)
if j.dbItem.quality==i then
table.insert(d,f)
end
end
end
a:sort(d)
return d
else
a:sort(c)
return c
end
end
function sort(a,b)
table.sort(b,function(b,c)
local d=a:getBingFuDataById(b)
local e=a:getBingFuDataById(c)
local f=d:getHeroInfo()
local g=e:getHeroInfo()
if f and g==nil then
return true
elseif f==nil and g then
return false
end
if d.dbItem.quality~=e.dbItem.quality then
return d.dbItem.quality>e.dbItem.quality
end
if d.dbItem.id~=e.dbItem.id then
return d.dbItem.id<e.dbItem.id
end
end
)
end
function getIndexByBingFuId(a,b)
for c,d in ipairs(a:getBingFuIconData())do
if d==b then
return c
end
end
end
_B(_M,"getCurrentBingFuId",10,"getBingFuDataById",1364)
function activate(a,b,c)
if g.mainData.bagData:getNumByTempId(b.dbItem.fragment_id[1][1])<b.dbItem.fragment_id[1][2]then
g.alertSuspend:showAlert(lang("ui_771"))
return
end
g.network:sendMsg("bingfu.compose",function(d,e)a:onActivate(d,e,c,b)end,{b.dbItem.id})
end
function onActivate(a,b,c,d,e)
if b=="ok"then
e:setActivate(true)
local f={}
f[e.dbItem.id]=1
g.mainData.bingFuBookData:onGetBingFu(f)
if d then d()end
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.NOTE_GENERAL_BOOK_REFRESH)
end
end
_B(_M,"getBingFuExpGoods",6256)
function getBingFuExpReward(a,b)
local c=a:getBingFuExpGoods(b)
local d={}
local e=b.reinforce_exp
for f,g in ipairs(c)do
local h=math.floor(e/g["enhance_provide_exp"])
e=e%g["enhance_provide_exp"]
if h>0 then
d[g.id]=h
end
end
return d
end
function getRebornReward(a,b)
local c={}
local d=a:getBingFuExpReward(b)
c=a:combineMap(d,c)
local e={}
local f=0
for h=1,b.progress_level do
local i=b.dbItem["progress_item_cost"][h]
local j=b.dbItem["progress_item_cost_number"][h]
for k,l in ipairs(i)do
if e[l]==nil then
e[l]=j[k]
else
e[l]=e[l]+j[k]
end
end
f=f+b.dbItem["bingfu_progress_cost"][h]
end
c=a:combineMap(e,c)
local m={}
for n,o in pairs(c)do
table.insert(m,{g.priceTypeConst.ITEM,n,o})
end
if f>0 then
table.insert(m,{g.priceTypeConst.COPPER,0,f})
end
return m
end
_B(_M,"combineMap",4814)
function reborn(a,b,c,d)
g.network:sendMsg("bingfu.reborn",function(e,f)a:onReborn(e,f,c,b,d)end,{b.dbItem.id})
end
function onReborn(a,b,c,d,e,f)
if next(b)then
local h=e.dbItem.bingfu_renascence_cost[1][1]
local i=e.dbItem.bingfu_renascence_cost[1][3]
g.spendManager:spendByInfo(h,i)
g.rewardManager:addRewardsByFixTb(f,false)
if e.progress_level>=1 then
sendNotification(g.noteConst.NOTE_GENERAL_BOOK_BINGFU_REBORN)
end
e:reborn()
FormationTipUtil:showFcTip()
if d then d()end
end
end end)
_R("game/modules/bingfu/main/BingFuMainScene",function(...) module(...,_SU"BaseScene",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"ProgressBarWithUI=require"ui.progressBar.ProgressBarWithUI"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"BingFuIconEffect=_RM"bingfu.main.components.BingFuIconEffect"BingFuLeftCell=_RM"bingfu.main.components.BingFuLeftCell"BingFuMainProxy=_RM"bingfu.main.BingFuMainProxy"BingFuMainItemGift=_RM"bingfu.main.components.attr.BingFuMainItemGift"BingFuMainDetailInfoCell=_RM"bingfu.main.components.attr.BingFuMainDetailInfoCell"BingFuMainAttrDetailCell=_RM"bingfu.main.components.attr.BingFuMainAttrDetailCell"BingFuInfoMainItemSkill=_RM"bingfu.main.components.attr.BingFuInfoMainItemSkill"currentData=nil
function dispose(a)if a._effect_util then a._effect_util:dispose()a._effect_util=nil end a:removeNoter()a.proxy=nil a.currentData=nil super.dispose(a)end
function ctor(a,b,c)super.ctor(a,b,c)a.select_index=b or 1 a.proxy=BingFuMainProxy:ins()end
_B(_M,"enterShow",2989)
function addNoter(a)regNotification(g.noteConst.NOTE_BINGFU_ICON_SELECTED,a.select_item,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)end
function removeNoter(a)if hasNotification(g.noteConst.NOTE_BINGFU_ICON_SELECTED,a)then removeNotification(g.noteConst.NOTE_BINGFU_ICON_SELECTED,a)end if hasNotification(g.noteConst.BAG_DATA_CHANGE,a)then removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end end
_B(_M,"loadEffect",2,"unloadEffect",2,"dataReady",4153)
function _initListView(a)a._listViewLeftAdapter=ListViewWithBaseCellAdapter:new()a._listViewLeftAdapter:regUI(a.listview_left,BingFuLeftCell,140,0,0,125,0)a._listViewLeftAdapter:regScorllViewEventCb(a.cellArrow,a)end
_B(_M,"cellArrow",5557)
function _initLayout(a)a.panel=g.baseJsonUI:new"UI_bingfu_main"a:addWidget(a.panel)a.panel_progress=a.panel:getUIByName"Panel_progress"a.panel_upgrade=a.panel:getUIByName"Panel_peiyang"a.listview_left=a.panel:getUIByName"ListView_halidom"a.img_up=a.panel:getUIByName"Image_up"a.img_down=a.panel:getUIByName"Image_down"a.bar=ProgressBarWithUI:new(a.panel:getUIByName"ProgressBar_fragment")a.lb_exp=a.panel:getUIByName"Label_fragmentNum"a.bt_get=a.panel:getUIByName"Button_get"a.bt_awake=a.panel:getUIByName"Button_awake"a.bt_reinforce=a.panel:getUIByName"Button_qianghua"a.bt_fragment=a.panel:getUIByName"Button_fragment"a.lb_name=a.panel:getUIByName"Label_name"a.lb_equip_des=a.panel:getUIByName"Label_equipDes"a.lb_all_num=a.panel:getUIByName"Label_allNum"a.lb_fragment_des=a.panel:getUIByName"Label_suipianDes"a.img_red=a.panel:getUIByName"Image_red"a.img_qianghua_red=a.panel:getUIByName"Image_qiangha_red"a.panel_bingfu_effect=a.panel:getUIByName"Panel_halidom_effect"a.listView=a.panel:getUIByName"ListView_bgRight"a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.bt_get:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)g.util.addLabelStroke(a.lb_all_num,ccc3(0x42,0x1f,0x1b))g.util.addLabelStroke(a.lb_fragment_des,ccc3(0x42,0x1f,0x1b))a._effect_util=ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel)end
function getItemList(a)local b={}for c,d in ipairs(g.databaseManager.bingFuInfoReader:getAllIds())do local e=a.proxy:getBingFuDataById(d)table.insert(b,e)end return b end
function createTabEvent(a)local b={}b.Button_exit=function()g.moduleManager.backScene()end b.Button_fragment=function()g.moduleManager.open(g.panelNameConst.bagBingFuPanel)end b.Button_awake=function()a:activate()end b.Button_get=function()g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a.currentData.dbItem.fragment_id[1][1]})end b.Button_qianghua=function()g.moduleManager.open(g.panelNameConst.bingFuExtPanel,{item=a.currentData,itemList=a:getItemList()})end b.Button_chongsheng=function()a:reborn()end b.Button_shaixuan=function()g.moduleManager.open(g.panelNameConst.bingFuFilterPanel,a)end b.Button_heroFormation=function()g.moduleManager.backScene()g.moduleManager.open(g.sceneNameConst.formationScene,nil,true)end b.Panel_halidom_touch=function()g.moduleManager.open(g.panelNameConst.bingFuExtPanel,{item=a.currentData,itemList=a:getItemList()})end b.Button_explain=function()g.moduleManager.open(g.panelNameConst.introductionPanel,53)end return b end
function createTabSound(a)local b={}b.Button_exit=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_get=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_awake=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_fragment=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_explain=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function reborn(a)if not a.currentData.isActivate then g.alertSuspend:showAlert(lang"translate_1740")return end if not(a.currentData.reinforce_exp>0)then g.alertSuspend:showAlert(lang"translate_1741")return end if a.currentData:getHeroInfo()then g.alertSuspend:showAlert(lang"translate_2110")return end local b=a.proxy:getRebornReward(a.currentData)local c=a.currentData.dbItem.bingfu_renascence_cost[1][1]local d=a.currentData.dbItem.bingfu_renascence_cost[1][3]local e=function()local e=function()a:_update()g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b)end if not g.spendManager:checkIsEnoughByInfo(c,d,true)then return end a.proxy:reborn(a.currentData,e,b)end local f={hasMoney={type=c,price=d}}local h=function()g.moduleManager.open(g.panelNameConst.getBingFuRewardTip,{b,e,f})end if a.currentData.progress_level>0 and g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_229)then g.alertManager:showAlert(lang"translate_3913",h,lang"friend_18")else h()end end
function _update(a)a._listViewLeftAdapter:resetData(a.proxy:getBingFuIconData(a.filterData))local b=a.select_index a._listViewLeftAdapter:selectedIndex(b)end
function select_item(a,b)a.select_index=a._listViewLeftAdapter:getSelectedIndex()a.currentData=b.data if a.currentData.progress_level and a.currentData.progress_level>0 then a.lb_name:setText(string.format("%s+%s",a.currentData.dbItem.name,a.currentData.progress_level))else a.lb_name:setText(a.currentData.dbItem.name)end a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.currentData.dbItem.quality)))a.lb_all_num:setText(g.mainData.bagData:getNumByTempId(a.currentData.dbItem.fragment_id[1][1]))local c=a.currentData:getHeroInfo()local d if c then d=string.format(lang"hero_spirit_13",c:getName())else d=" "end a.lb_equip_des:setText(d)if not tolua.isnull(a.bigIcon)then a.bigIcon:dispose()a.bigIcon:removeFromParentAndCleanup(true)a.bigIcon=nil end a.bigIcon=BingFuIconEffect:new()a.bigIcon:setDbInfo(a.currentData.dbItem,true)a.panel_bingfu_effect:addChild(a.bigIcon)a:checkStatus()a:showInfo(a.currentData)a:updateRedStatus()end
function showInfo(a,b)if a.listView then a.listView:removeAllItems()end a.item_des=BingFuMainDetailInfoCell:new()a.item_des:setItem(b)a.listView:pushBackCustomItem(a.item_des)a.item_attr=BingFuMainAttrDetailCell:new()a.item_attr:setData(b.attrMap)a.listView:pushBackCustomItem(a.item_attr)a.item_skill=BingFuInfoMainItemSkill:new()a.item_skill:setItem(b)a.listView:pushBackCustomItem(a.item_skill)a.item_gift=BingFuMainItemGift:new()a.item_gift:setItem(b)a.listView:pushBackCustomItem(a.item_gift)end
_B(_M,"updateRedStatus",4239,"checkStatus",7116,"setBarStatus",6710,"activate",6109)
function resetFilterData(a,b)a.filterData=b a:_update()end
function bagUpdate(a)if a.currentData and a.currentData.dbItem and a.currentData.dbItem.fragment_id then local b=a.currentData.dbItem.fragment_id[1][1]a.lb_all_num:setText(g.mainData.bagData:getNumByTempId(b))a:checkStatus()end a:updateRedStatus()end
_B(_M,"backScene",1751)
function getName(a)return g.sceneNameConst.bingFuMainScene end end)
_R("game/modules/bingfu/main/components/BingFuIconEffect",function(...) module(...,_SU"BaseUI",_PS)UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"createInstance",199,"ctor",1532)
function setDbInfo(a,b,c)
if b["effect_down"]then
a:addEffectDown(b["effect_down"])
end
if b["spine_id"]then
a.icon=g.spineSpriteManager:getLihuiSprite(b["spine_id"])
a:setSize(a.icon:getContentSize())
else
a.icon=ImageView:create()
a.icon:loadTexture(string.format("%sbingfu_bigPic/%s.png",g.resPathConst.GameImage,b["big_pic"]))
a:setSize(a.icon:getSize())
end
a:addChild(a.icon)
if b["effect_up"]then
a:addEffectUp(b["effect_up"])
end
if b["spine_other"]then
local d=b["spine_other"]
a.spine_other=g.spineSpriteManager:getEffectSprite(d,d)
a:addChild(a.spine_other)
a.spine_other:playAnimation(d,true)
end
if c then
a:setOffect(b["move"][1],b["move"][2])
a:setScaleIcon(b["scale"])
else
a:setOffect(b["move_in"][1],b["move_in"][2])
a:setScaleIcon(b["scale_in"])
end
a.info=b
end
_B(_M,"isActivate",7166,"isNotActivate",6658,"setScaleIcon",5392,"setOffect",7507,"playFloat",7295,"addEffectDown",5432,"addEffectUp",5433,"dispose",6642) end)
_R("game/modules/bingfu/main/components/BingFuLeftCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ColorMap={
[g.itemQualityConst.ITEN_QUALITY_WHITE]="gameImage/frame/frame_1.png",
[g.itemQualityConst.ITEN_QUALITY_GREEN]="gameImage/frame/frame_2.png",
[g.itemQualityConst.ITEN_QUALITY_BLUE]="gameImage/frame/frame_3.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="gameImage/frame/frame_4.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="gameImage/frame/frame_5.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="gameImage/frame/frame_6.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="gameImage/frame/frame_7.png",
[g.itemQualityConst.ITEN_QUALITY_DARK_GOLD]="gameImage/frame/frame_8.png"
}
_data=nil
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_bingfu_list_cell")
a.img_choose=a.panel:getUIByName("Image_select")
a.img_red=a.panel:getUIByName("Image_red")
a.img_slot=a.panel:getUIByName("Image_slot")
a.lb_name=a.panel:getUIByName("Label_name")
a.img_equip=a.panel:getUIByName("Image_2")
a:addChild(a.panel)
a.frame=ImageView:create()
a.frame:ignoreContentAdaptWithSize(false)
a.img_slot:addChild(a.frame)
a.frame:setSize(CCSize(138,136))
a.frame:setPosition(ccp(50,50))
a.icon=ImageView:create()
a.icon:ignoreContentAdaptWithSize(false)
a.img_slot:addChild(a.icon)
a.icon:setSize(CCSize(138,136))
a.icon:setPosition(ccp(50,50))
a:setSize(a.panel:getSize())
a.img_choose:setVisible(false)
a.img_red:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabEvent",2659,"createTabSound",1990)
function setData(a,b,c)
super.setData(a,b,c)
a._data=g.mainData.bingFuData.bingFuMap[b]
a:setStatus()
end
_B(_M,"setStatus",7911,"checkRedPoint",651)
function setSelected(a)
a.img_choose:setVisible(true)
sendNotification(g.noteConst.NOTE_BINGFU_ICON_SELECTED,a._data)
end
_B(_M,"cancelSelected",611,"dispose",954) end)
_R("game/modules/bingfu/main/components/attr/BingFuInfoMainItemSkill",function(...) module(...,_SM"bingfu.ext.component.attr.BingFuInfoItemSkill",_PS)
BingFuInfoMainItemSkillItem=_RM"bingfu.main.components.attr.BingFuInfoMainItemSkillItem"
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_bingfu_show_skill_cell")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.titlePanel=a.panel:getUIByName("Panel_4")
a._container=a.panel:getUIByName("Panel_container")
a.class=BingFuInfoMainItemSkillItem
end
function addSkillItem(a,b)
a._container:removeAllChildrenWithCleanup(true)
local c=15
for d,e in ipairs(b)do
local f=e["gift_id"]
local g=a.class:new()
local h=a.item.progress_level
local i=e["require_level"]
local j=e["skill_level"]
g:setSkillId(f,i,j,h)
g:setPosition(ccp(0,c))
c=c+300
a._container:addChild(g)
end
a.titlePanel:setPositionY(c)
local k=10
a:setSize(CCSize(a.panel:getSize().width,c+a.titlePanel:getSize().height+k))
end end)
_R("game/modules/bingfu/main/components/attr/BingFuInfoMainItemSkillItem",function(...) module(...,_SM"bingfu.ext.component.attr.BingFuInfoItemSkillItem",_PS)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_bingfu_skillItem")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.label_name=a.panel:getUIByName("Label_name")
a.label_name2=a.panel:getUIByName("Label_name2")
a.label_des=a.panel:getUIByName("Label_des")
a.panel_attr=a.panel:getUIByName("Panel_attr")
a.image_skill=a.panel:getUIByName("Image_skill")
for b=1,4 do
a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)
a["label_attr"..b]:setText(" ")
end
end end)
_R("game/modules/bingfu/main/components/attr/BingFuMainAttrDetailCell",function(...) module(...,_SM"bingfu.ext.component.attr.BingFuAttrDetailCell",_PS)
function init(a)
a.panel=g.baseJsonUI:new("UI_bingfu_show_attr_cell")
a.panel_title=a.panel:getUIByName("Panel_title")
a:addChild(a.panel)
end
_B(_M,"setData",7643) end)
_R("game/modules/bingfu/main/components/attr/BingFuMainDetailInfoCell",function(...) module(...,_SM"bingfu.ext.component.attr.BingFuDetailInfoCell",_PS)
function init(a)
a.panel=g.baseJsonUI:new("UI_bingfu_show_des")
a.lb_desc=a.panel:getUIByName("Label_2")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end end)
_R("game/modules/bingfu/main/components/attr/BingFuMainItemGift",function(...) module(...,_SM"bingfu.ext.component.attr.BingFuItemGift",_PS)
_B(_M,"initLayout",6797) end)
_R("game/modules/bingfu/main/filter/BingFuFilterCell",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_bingfu_filtrate_cell")
a:addChild(a.panel)
a.lb_name=a.panel:getUIByName("Label_name")
a.img_select=a.panel:getUIByName("Image_select")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c)
super.setData(a,b,c)
a.data=b
a.lb_name:setText(b.name)
a.img_select:setVisible(b.select)
end
function selectHandle(a)
if a.data.select then
a.data.select=false
a.img_select:setVisible(false)
else
a.data.select=true
a.img_select:setVisible(true)
end
end
_B(_M,"createTabEvent",2653,"createTabSound",1984,"dispose",224) end)
_R("game/modules/bingfu/main/filter/BingFuFilterPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BingFuFilterCell=_RM"bingfu.main.filter.BingFuFilterCell"
function ctor(a,b,c)
super.ctor(a,b)
a.parent=c
a:initLayout()
a:setData()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_bingfu_filtrate")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.listview=a.panel:getUIByName("ListView_show")
a:addWidget(a.panel)
a:setOutSideClose(true)
a.listviewAdapter=ListViewWithBaseCellAdapter:new()
a.listviewAdapter:regUI(a.listview,BingFuFilterCell,75,6,1,368,0)
end
function setData(a)
local b={}
for c,d in ipairs(g.databaseManager.currentConfigReader:getBingFuSelectData())do
local e={}
e.select=false
e.name=string.format(lang("translate_2109"),g.qualityColourConst.getQualityNameById(d))
e.id=d
table.insert(b,e)
end
a.listviewAdapter:resetData(b)
a.qualityData=b
end
_B(_M,"createTabSound",1968)
function createTabEvent(a)
local b={}
b["Button_select"]=function()
local b={}
for c,d in ipairs(a.qualityData)do
if d.select then
table.insert(b,d.id)
end
end
if next(b)~=nil then
a.parent:resetFilterData(b)
end
a:close()
end
return b
end
function dispose(a)
if a.listviewAdapter then
a.listviewAdapter:dispose()
a.listviewAdapter=nil
end
super.dispose(a)
end
function getName(a)return g.panelNameConst.bingFuFilterPanel end end)
_R("game/modules/bingfu/main/getRewardTip/GetBingFuRewardTip",function(...) module(...,_SU"BasePanel",_PS)
DecomposeGainItemCell=_RM"decompose.getRewardTip.DecomposeGainItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",5589)
function init(a)
a.panel=g.baseJsonUI:new("UI_bingfu_ConfirmPanel")
a.listview=a.panel:getUIByName("ListView_item")
a.lb_title=a.panel:getUIByName("Label_title")
a.lb_des=a.panel:getUIByName("Label_des")
a.panel_show=a.panel:getUIByName("Panel_show")
a.img_gold=a.panel:getUIByName("Image_gold")
a.lb_gold=a.panel:getUIByName("Label_goldNum")
a.bt_cancel=a.panel:getUIByName("Button_cancel")
a.bt_confirm=a.panel:getUIByName("Button_confirm")
a:addWidget(a.panel)
a.bt_cancel:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.bt_confirm:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a:setOutSideClose(true)
a.bt_confirm:setTitleText(lang("decompose_sure"))
a.bt_cancel:setTitleText(lang("decompose_cancel"))
a.lb_des:setText(lang("decompose_spend_tip"))
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,DecomposeGainItemCell,130,0,4,110,20)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setPanelData()
end
_B(_M,"setPanelData",6240,"setListViewPos",6295,"createTabEvent",4639,"createTabSound",3342,"dispose",2)
function getName(a)return g.panelNameConst.getBingFuRewardTip end end)
_R("game/modules/bingfu/main/item/BingFuItem",function(...) module(...,seeall("lib.Class"),_PS)
BingFuUtil=_RM"bingfu.BingFuUtil"
isActivate=nil
reinforce_exp=nil
reinforce_level=nil
progress_level=nil
attrMap=nil
gift_attrMap=nil
attr_show_map=nil
bingfuPos=nil
formationPos=nil
_B(_M,"ctor",2700)
function initGiftMap(a)
a.giftMap_progress={}
for b,c in ipairs(a["dbItem"]["bingfu_gift"])do
local d,e=c[1],c[2]
a.giftMap_progress[d]=e
end
end
function setDBItem(a,b)
a.dbItem=b
a.reinforce_exp=0
a.reinforce_level=1
a.progress_level=0
a:initGiftMap()
a:_calculateAttr()
end
_B(_M,"setActivate",1241)
function setData(a,b)
a.isActivate=true
a.reinforce_exp=b["exp"]
a.reinforce_level=b["level"]
a.progress_level=b["star"]
if b["pos"]>0 then
a:bindFormationPos(b["pos"])
end
a:_calculateAttr()
end
_B(_M,"bindFormationPos",2994,"unbindFormationPos",2737,"getHeroInfo",2839)
function getReinforceExp(a)
local b=a.reinforce_level
local c=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(a["dbItem"]["bingfu_levelUp_id"],b)
local d=a.reinforce_exp-g.databaseManager.levelUpExpReader:getTotalExpByIdAndLevel(a["dbItem"]["bingfu_levelUp_id"],b)
return b,d,c
end
_B(_M,"getReinforceMax",663,"isReinforceLimit",880)
function getLevelTotalExp(a,b)
local c=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(a["dbItem"]["bingfu_levelUp_id"],b)
return c
end
_B(_M,"getReinforceAdd",5621,"setReinforceLevel",3526,"getProgressMax",536,"setProgressLevel",2291,"getProgressAdd",5622,"getNextProgressGift",3619)
function getGiftData(a)
local b={}
for c,d in pairs(a.giftMap_progress)do
table.insert(b,{type=1,gift_id=d,level=c})
end
return b
end
_B(_M,"getCurrentSkill",4442)
function getSkillData(a)
local b={}
for c,d in ipairs(a.dbItem["bingfu_skill"])do
local e,f=d[1],d[2]
local g=a.dbItem["bingfu_skill_lv"][c]
table.insert(b,{type=2,gift_id=f,require_level=e,skill_level=g})
end
table.sort(b,function(a,b)
if a.require_level~=b.require_level then
return a.require_level>b.require_level
end
end
)
return b
end
function getAllGiftData(a)
local b={}
for c,d in pairs(a.giftMap_progress)do
table.insert(b,{type=1,gift_id=d,level=c})
end
for e,f in ipairs(a.dbItem["bingfu_skill"])do
local g,h=f[1],f[2]
table.insert(b,{type=2,gift_id=h,level=g})
end
table.sort(b,function(a,b)
if a.level~=b.level then
return a.level<b.level
end
end
)
return b
end
function _calculateAttr(a)
a.attrMap={}
for b,c in ipairs(a.dbItem["base_ids"])do
local d=c[1]
local e={d,a:_calculateAttrBase(d,a.reinforce_level,a.progress_level)}
table.insert(a.attrMap,e)
end
a:_calculateGiftAttr()
end
_B(_M,"_calculateAttrBase",6138)
function _calculateGiftAttr(a)
a.gift_attrMap={}
for b,c in ipairs(a.dbItem["bingfu_gift"])do
local d,e=c[1],c[2]
if(a.progress_level>=d)then
local f=g.databaseManager.herogiftReader:getRowById(e)
g.attrUtil:addAttrs(a.gift_attrMap,f["attri_ids"])
end
end
end
function _setCalculateFlag(a)
g.mainData.bingFuData:setCalculateFlag()
if(a.formationPos)then
local b=g.mainData.heroFormationData:getBingFuInfo(a.formationPos)
b:setCalculateFlag()
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
end
end
_B(_M,"_calculateShowAttr",7373,"checkCanActivate",4992)
function checkReinforceRedPoint(a)
if a.isActivate then
if BingFuUtil:isBingFuCanLevelUp(a)then
return true
end
if BingFuUtil:isBingFuCanProgress(a)then
return true
end
return false
else
return false
end
end
function checkRedPoint(a)
if a.isActivate then
if BingFuUtil:isBingFuCanLevelUp(a)then
return true
end
if BingFuUtil:isBingFuCanProgress(a)then
return true
end
return false
else
return a:checkCanActivate()
end
end
_B(_M,"reborn",3031) end)
_R("game/modules/bingfu/shop/BingFuShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
BingFuShopProxy=_RM"bingfu.shop.BingFuShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=BingFuShopProxy:ins()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
_B(_M,"dispose",1024)
function getName(a)return g.panelNameConst.bingFuShopBuyPanel end end)
_R("game/modules/bingfu/shop/BingFuShopItemCell",function(...) module(...,_SM"shop.components.shopCell.ShopItemUI",_PS)
function setCellInfo(a)super.setCellInfo(a)end
function setBuyLimitStatus(a)super.setBuyLimitStatus(a)end end)
_R("game/modules/bingfu/shop/BingFuShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
BingFuShopView=_RM"bingfu.shop.BingFuShopView"
function ctor(a,b)
super.ctor(a,b)
a.panel=BingFuShopView:new({closeCb=function()a:close()end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
end
_B(_M,"dispose",2076)
function getName(a)return g.panelNameConst.bingFuShopPanel end end)
_R("game/modules/bingfu/shop/BingFuShopProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_BINGFU
a.bindableData=g.mainData.shopBingFuData
a.isShowTip=true
a.isShowBuyTip=true
a.select=true
a:readQuickBuyData()
end end)
_R("game/modules/bingfu/shop/BingFuShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
BingFuShopProxy=_RM"bingfu.shop.BingFuShopProxy"
BingFuShopItemCell=_RM"bingfu.shop.BingFuShopItemCell"
function ctor(a,b)
super.ctor(a,b)
a.proxy=BingFuShopProxy:ins()
a:_initShopConfig()
a:_initLayout()
a:check()
a.proxy:checkDataAvialable(function(...)a:init()end)
end
function _addNoter(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_BINGFU_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_SHOP_BINGFU_REFRESH,a._refresh,a)
end
function _removeNoter(a)
super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_BINGFU_BUY,a)
removeNotification(g.shopConst.NOTE_SHOP_BINGFU_REFRESH,a)
end
_B(_M,"_initListView",4842)
function cellCreater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("BingFuShopItemCell")
if d~=nil then
return d
end
d=BingFuShopItemCell:new()
d:setCellType("BingFuShopItemCell")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
_B(_M,"_shopSelect",7914,"dispose",1024) end)
