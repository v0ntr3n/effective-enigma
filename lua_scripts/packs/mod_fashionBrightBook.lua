local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/fashionBrightBook/FashionBrightBookPanel",function(...) module(...,_SU"BasePanel",_PS)
UIEffectUtil=_RU"UIEffectUtil"
DragManager=require("game.manager.DragManager")
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ListViewUnfixedHeightDto=_RS"ListViewUnfixedHeightDto"
ListViewUnfixedHeightAdapter=_RU"listViewAdapter.listViewUnfixedHeightAdapter.ListViewUnfixedHeightAdapter"
FashionBrightBookProxy=_RM"fashionBrightBook.FashionBrightBookProxy"
FashionBrightBookBagCell=_RM"fashionBrightBook.component.FashionBrightBookBagCell"
FashionBrightBookListItem=_RM"fashionBrightBook.component.FashionBrightBookListItem"
FashionBrightBookAttrInfoCell=_RM"fashionBrightBook.component.FashionBrightBookAttrInfoCell"
FashionBrightBookGiftInfoCell=_RM"fashionBrightBook.component.FashionBrightBookGiftInfoCell"
FashionBrightBookDragSlot=_RM"fashionBrightBook.component.FashionBrightBookDragSlot"
FashionBrightBookDragSlotItem=_RM"fashionBrightBook.component.FashionBrightBookDragSlotItem"
FashionBrightBookLineCell=_RM"fashionBrightBook.component.FashionBrightBookLineCell"
FashionBrightBookSlotItem=_RM"fashionBrightBook.component.FashionBrightBookSlotItem"
FashionBrightBookAttrTip=_RM"fashionBrightBook.component.FashionBrightBookAttrTip"
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"
function dispose(a)
a:clearDragSlot()
if(a._resourcesUI)then
a._resourcesUI:dispose()
a._resourcesUI=nil
end
DragManager:ins():clearSlotList()
a:removeNoter()
a:removeSlotAndLine()
a.tab_listViewAdapter:dispose()
a.bag_listViewAdapter:dispose()
a.attr_listViewAdapter:dispose()
a.gift_listViewAdapter:dispose()
a:removeTimer()
a.proxy=nil
for b,c in pairs(a.qualityEffectList)do
g.assetManager:removeRes("common/"..c)
end
g.assetManager:removeRes("common/effect_icon")
g.assetManager:removeRes("common/bright_book_bg")
g.assetManager:removeRes("common/bright_book_bg_xuanjin")
sendNotification(g.noteConst.FASHIONBRIGHTBOOK_REFRESH_RP)
a:removeArmature()
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a)
local d=g.mainData.configData:getConfig("fashionBrightBookRp"..g.pid)
if not d then
g.mainData.configData:setConfig("fashionBrightBookRp"..g.pid,true)
end
a.proxy=FashionBrightBookProxy:ins()
a.qualityEffectList=a.proxy.qualityEffectList
for e,f in pairs(a.qualityEffectList)do
g.assetManager:loadRes("common/"..f)
end
g.assetManager:loadRes("common/effect_icon")
g.assetManager:loadRes("common/bright_book_bg")
g.assetManager:loadRes("common/bright_book_bg_xuanjin")
a.proxy:checkDataAvialable(function()a:run(c)end)
end
function run(a,b)
a.attrTipsSlotRecord={}
a.attrTipsLineRecord={}
a.old_attrTipsLineRecord={}
a.old_attrTipsSlotRecord={}
a:initLayout()
a:initTabList()
a:selectedTabIndex(b or 1)
a:addNoter()
a:panelReady()
end
function addNoter(a)
regNotification(g.noteConst.FASHIONBRIGHTBOOK_REFRESH_ITEM,a.resetItem,a)
end
function removeNoter(a)removeNotification(g.noteConst.FASHIONBRIGHTBOOK_REFRESH_ITEM,a)end
function resetItem(a,b)
local c=b.data
if a.tabId==c["id"]then return end
a.attr_listViewAdapter:jumpToPercent(1)
a:selectedTabIndex(c["id"])
a.attrTips:setVisible(false)
a:removeArmature()
a:addArmature(c)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_bright_book_bg")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel_attr=a.panel:getUIByName("Panel_att")
a.panel_bag=a.panel:getUIByName("Panel_bag")
a.panel_page=a.panel:getUIByName("Panel_page")
a.Button_info_btn=a.panel:getUIByName("Button_info_btn")
a.Button_gift_btn=a.panel:getUIByName("Button_gift_btn")
a.Image_pointTop=a.panel:getUIByName("Image_pointTop")
a.Image_pointBottom=a.panel:getUIByName("Image_pointBottom")
a.checkBox_btn=a.panel:getUIByName("CheckBox_tips_btn")
a.panel_tips=a.panel:getUIByName("Panel_tips_position")
a.panel_bg_effect=a.panel:getUIByName("Panel_bg_effect")
a.image_page_bg=a.panel:getUIByName("Image_page_bg")
a.attrTips=FashionBrightBookAttrTip:new()
a.panel_tips:addChild(a.attrTips)
a.attrTips:setVisible(false)
local function b(b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
end
if c==CHECKBOX_STATE_EVENT_SELECTED then
a.proxy.isShowEquipped=false
a:resetBagList()
elseif c==CHECKBOX_STATE_EVENT_UNSELECTED then
a.proxy.isShowEquipped=true
a:resetBagList()
end
end
a.checkBox_btn:setSelectedState(not a.proxy.isShowEquipped)
a.checkBox_btn:addEventListenerCheckBox(b)
a.ListView_tab=a.panel:getUIByName("ListView_tab")
a.ListView_bag_show=a.panel:getUIByName("ListView_bag_show")
a.ListView_attr_show=a.panel:getUIByName("ListView_attr_show")
a.ListView_gift_show=a.panel:getUIByName("ListView_gift_show")
a.tab_listViewAdapter=ListViewWithBaseCellAdapter:new()
a.tab_listViewAdapter:regUI(a.ListView_tab,FashionBrightBookListItem,128,0,1,128,0)
a.bag_listViewAdapter=ListViewWithBaseCellAdapter:new()
a.bag_listViewAdapter:regUI(a.ListView_bag_show,FashionBrightBookBagCell,82,5,4,82,0)
a.bag_listViewAdapter:regCellTouchCallBack(function(b,c)a:bagCellTouchCallBack(b,c)end)
a.attr_listViewAdapter=ListViewWithBaseCellAdapter:new()
a.attr_listViewAdapter:regUI(a.ListView_attr_show,FashionBrightBookAttrInfoCell,30,0,1,30,0)
a.gift_listViewAdapter=ListViewUnfixedHeightAdapter:new()
a.gift_listViewAdapter:regUI(a.ListView_gift_show,nil,1,1)
a.gift_listViewAdapter:regCellCreater(a.cellCreater,a)
a.tabButtonList=TabButtonList:new()
a.tabButtonList:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtonList:setAllDefaultSound()
local c={}
c[a.Button_info_btn]=function()a:tabCallback(1)end
c[a.Button_gift_btn]=function()a:tabCallback(2)end
a.tabButtonList:setButtons(c)
a.tabButtonList:setDefaultSelect(a.Button_info_btn)
a:tabCallback(1)
a._resourcesUI=ResourcesUI:new()
a:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
a:addArmature(a.proxy:getTabList()[1])
end
_B(_M,"removeArmature",2236)
function addArmature(a,b)
if a.armature_tubiao then return end
a.armature_tubiao=UIEffectUtil:playArmature(b["bg_effect"],nil,ccp(0,0),0,a.panel_bg_effect)
local c=g.resPathConst.Icon..string.format("%s.png",b["image_bg"])
a.image_page_bg:loadTexture(c)
end
function getCellHeightByData(a,b)
local c=nil
if b["type"]==1 then
c=g.databaseManager.herogiftReader:getRowById(b["gift_id"][2])
else
c=g.databaseManager.fashionBrightBookGiftReader:getRowById(b["gift_id"][2])
end
local d=b["gift_id"][1]
local e=g.mainData.fashionBrightBookData:getLineActivateNumByBookId(a.tabId)
local f=c.des or lang("heroFormation_2")
local h=d<=e and b["gift2_num"]<=#a.proxy:getActivateGiftByTabId(a.tabId)
if not h then
if b["gift2_num"]>0 then
f=string.format(lang("translate_3331"),b["gift_id"][1],b["gift2_num"],f)
else
f=string.format(lang("translate_3154"),b["gift_id"][1],f)
end
end
local i=g.stringUtil.utfStrLen(f)
local j=30+(25*math.floor(i/10))
return j
end
function cellCreater(a)
local b=a.gift_listViewAdapter:getCellByCellTypeFromPool("FashionBrightBookGiftInfoCell")
if b~=nil then
return b
end
b=FashionBrightBookGiftInfoCell:new()
b:setCellType("FashionBrightBookGiftInfoCell")
return b
end
function bagCellTouchCallBack(a,b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(60)
a.isTips=false
if b.data:isEquipped()then
a.isTips=true
g.alertSuspend:showAlert(lang("translate_3156"))
return
end
a.fix=b:convertToNodeSpace(tolua.cast(b:getTouchStartPos(),"CCPoint"))
local d=a:creatDragTemp(b.data)
DragManager:ins():setSourceUI(b)
DragManager:ins():addItem(d)
DragManager:ins():moveItem(b:convertToWorldSpace(ccp(0,0)))
DragManager:ins():checkTouchOverSlot()
a.bag_listViewAdapter:setTouchMovedEnabled(false)
elseif c==TOUCH_EVENT_ENDED then
if a.isTips then return end
AudioEngine.playEffectByID(61)
DragManager:ins():checkTouchOverSlotEnd()
DragManager:ins():removeItem()
a.bag_listViewAdapter:setTouchMovedEnabled(true)
elseif c==TOUCH_EVENT_MOVED then
if a.isTips then return end
local e=tolua.cast(b:getTouchMovePos(),"CCPoint")
local f=ccp(e.x-a.fix.x,e.y-a.fix.y)
DragManager:ins():moveItem(f)
DragManager:ins():checkTouchOverSlot()
elseif c==TOUCH_EVENT_CANCELED then
if a.isTips then return end
AudioEngine.playEffectByID(61)
DragManager:ins():checkTouchOverSlotEnd()
DragManager:ins():removeItem()
a.bag_listViewAdapter:setTouchMovedEnabled(true)
end
end
function showAttrTips(a,b,c)
a:removeTimer()
a._cd_timer=g.timerManager:addTimer(5,nil,function()a.attrTips:setVisible(false)end,1)
local d=c.x*g.layerManager.selfAdaptation_scaleX-g.layerManager.stage_layer_posX
local e=c.y*g.layerManager.selfAdaptation_scaleX
a.attrTips:setVisible(true)
a.attrTips:setData(b)
a.attrTips:setPosition(ccp(d,e))
end
_B(_M,"removeTimer",2561)
function creatDragTemp(a,b)
local c=FashionBrightBookDragSlotItem:new()
c:setData(b)
c:setAnchorPoint(CCPoint(0,0))
c:setScale(0.9)
return c
end
function resetPage(a)
a:removeSlotAndLine()
a:resetLine()
a:resetSlot()
a:resetAttrInfoList()
a:resetGiftInfoList()
a:resetBagList()
a:changeOldTips()
end
function changeOldTips(a)
a.old_attrTipsLineRecord[a.tabId]=clone(a.attrTipsLineRecord[a.tabId])
a.old_attrTipsSlotRecord[a.tabId]=clone(a.attrTipsSlotRecord[a.tabId])
end
function refreshPagePanel(a,b)
a:refreshLine()
a:refreshSlot()
a:resetBagList()
a.slotChange=true
if b then
a:isEquipAttrTips()
end
a:changeOldTips()
end
function isEquipAttrTips(a)
a.attr={}
a:addTipsAttrByData(a.attrTipsLineRecord[a.tabId],a.old_attrTipsLineRecord[a.tabId])
a:addTipsAttrByData(a.attrTipsSlotRecord[a.tabId],a.old_attrTipsSlotRecord[a.tabId])
g.tipsManager:showAttributeChangeTips({["attr"]=a.attr,["gap"]=-50})
end
function addTipsAttrByData(a,b,c)
for d,e in pairs(b)do
if not c[d][1]then
for f,g in ipairs(e)do
table.insert(a.attr,g)
end
end
end
end
function refreshLine(a)
local b=a.proxy:getLineById(a.tabId)
for c,d in ipairs(b)do
a.lineTab[c]:setData(d,c)
a.attrTipsLineRecord[a.tabId][c]=a.lineTab[c]:getActivateAttr()
end
end
function refreshSlot(a)
local b=a.proxy:getSlotById(a.tabId)
for c,d in pairs(b)do
a.slotTab[c]:setData(d)
a.attrTipsSlotRecord[a.tabId][c]=a.slotTab[c]:getActivateAttr()
end
end
function resetAttrInfoList(a)
a.attr_listViewAdapter:resetData(a.proxy:getAttrInfoByTabId(a.tabId))
end
function resetGiftInfoList(a)
local b={}
for c,d in ipairs(a.proxy:getGiftInfoByTabId(a.tabId))do
local e=ListViewUnfixedHeightDto:new()
e:setData(d)
e:setCellHeight(a:getCellHeightByData(d))
b[c]=e
a.proxy.curUnlockGiftList[c]=e
end
a.proxy.curActivateLine=g.mainData.fashionBrightBookData:getLineActivateNumByBookId(a.tabId)
a.gift_listViewAdapter:resetData(b)
a.gift_listViewAdapter:scrollToPercent(1,0.1)
end
_B(_M,"resetBagList",1874)
function resetLine(a)
a.lineTab={}
a.attrTipsLineRecord[a.tabId]={}
local b=a.proxy:getLineById(a.tabId)
for c,d in ipairs(b)do
a.lineTab[c]=FashionBrightBookLineCell:new()
a.lineTab[c]:setData(d,c)
a.attrTipsLineRecord[a.tabId][c]=a.lineTab[c]:getActivateAttr()
a.lineTab[c]:showTipsFun(function(b,c)a:showAttrTips(b,c)end)
a.panel_page:addChild(a.lineTab[c])
a.lineTab[c]:setPosition(ccp(d["grid"][1],d["grid"][2]))
end
end
function resetSlot(a)
a:clearDragSlot()
a.slotTab={}
a.attrTipsSlotRecord[a.tabId]={}
local b=a.proxy:getSlotById(a.tabId)
for c,d in pairs(b)do
a.slotTab[c]=FashionBrightBookSlotItem:new()
a.slotTab[c]:setIndex(a.tabId,c)
a.slotTab[c]:setData(d)
a.slotTab[c]:setScale(d["scale"]or 1)
a.attrTipsSlotRecord[a.tabId][c]=a.slotTab[c]:getActivateAttr()
a.slotTab[c]:setRefreshFun(function(b)a:refreshPagePanel(b)end)
a.panel_page:addChild(a.slotTab[c])
a:_addSlotEventFunc(a.slotTab[c])
a.slotTab[c]:setPosition(ccp(d["grid"][1],d["grid"][2]))
a.dragSlot[c]=a:creatDragSlot(a.slotTab[c],c)
end
local e=a:creatDragSlot(a.panel_bag,99999)
table.insert(a.dragSlot,e)
end
_B(_M,"clearDragSlot",5043,"_addSlotEventFunc",8255)
function creatDragSlot(a,b,c)
local d=FashionBrightBookDragSlot:new()
local e=a.panel:convertToWorldSpace(ccp(0,0))
d:setOffset(e.x>0)
d:regUI(b)
d:setIndex(a.tabId,c)
return d
end
function removeSlotAndLine(a)
if a.slotTab then
for b,c in pairs(a.slotTab)do
c:dispose()
c:removeFromParentAndCleanup(true)
end
a.slotTab=nil
end
if a.lineTab then
for d,e in pairs(a.lineTab)do
e:dispose()
e:removeFromParentAndCleanup(true)
end
a.lineTab=nil
end
end
function initTabList(a)a.tab_listViewAdapter:resetData(a.proxy:getTabList())end
function selectedTabIndex(a,b)
a.tabId=b
a.tab_listViewAdapter:selectedIndex(b)
a:resetPage()
end
function createEventTable(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_state"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,92)end
b["Button_check"]=function()g.moduleManager.open(g.panelNameConst.fashionBrightBookPreviewPanel,a.tabId)end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=4
b["Button_state"]=2
b["Button_check"]=2
return b
end
function tabCallback(a,b)
a.panel_attr:setVisible(false)
a.panel_bag:setVisible(false)
a.proxy.isShowAttrPanel=b==1
if b==1 then
if a.slotChange then
a:resetAttrInfoList()
a:resetGiftInfoList()
a.slotChange=false
end
a.panel_attr:setVisible(true)
else
a.panel_bag:setVisible(true)
end
end
function getName(a)return g.panelNameConst.fashionBrightBookPanel end end)
_R("game/modules/fashionBrightBook/FashionBrightBookPreviewPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
FashionBrightBookProxy=_RM"fashionBrightBook.FashionBrightBookProxy"
FashionBrightBookPreviewCell=_RM"fashionBrightBook.component.FashionBrightBookPreviewCell"
_B(_M,"dispose",2064)
function ctor(a,b,c)
super.ctor(a)
a.tabId=c
a:initLayout()
a.proxy=FashionBrightBookProxy:ins()
a:setOutSideClose(true)
a:setData()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_bright_book_gift_all")
a:addWidget(a.panel)
a.ListView_tab=a.panel:getUIByName("ListView_gift_all_show")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_tab,FashionBrightBookPreviewCell,180,5,1,180,0)
end
function setData(a)a._listViewAdapter:resetData(a.proxy:getActivateGift())end
function getName(a)return g.panelNameConst.fashionBrightBookPreviewPanel end end)
_R("game/modules/fashionBrightBook/FashionBrightBookProxy",function(...) module(...,_SC"BaseProxy",_PS)
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
GiftDTO=_RM"fashionBrightBook.dto.GiftDTO"
BagItemDTO=_RM"fashionBrightBook.dto.BagItemDTO"
_ins=nil
_B(_M,"ins",951)
function essentialData(a)return{g.mainData.fashionBrightBookData}end
function ctor(a)
super.ctor(a)
a.isShowEquipped=true
a.curUnlockGiftList={}
a.curActivateLine=0
a.qualityEffectList={}
a.qualityEffectList[5]="bright_book_cheng"
a.qualityEffectList[6]="bright_book_hong"
a.qualityEffectList[7]="bright_book_jin"
a.qualityEffectList[8]="bright_book_anjin"
a.qualityEffectList[9]="bright_book_zijin"
a.qualityEffectList[10]="bright_book_caijin_down"
a.qualityEffectList[11]="bright_book_panjin"
a.qualityEffectList[12]="bright_book_liujin"
a.qualityEffectList[13]="bright_book_xuanjin"
end
function chackUnLockGift(a,b)
local c=g.mainData.fashionBrightBookData:getLineActivateNumByBookId(b)
for d,e in ipairs(a.curUnlockGiftList)do
local f=e:getData()
local h=f["gift_id"][1]
if a.curActivateLine<h and h==c then
if f["gift2_num"]<=#a:getActivateGiftByTabId(b)then
g.moduleManager.open(g.panelNameConst.fashionBrightUnlockGiftPanel,f)
end
end
end
a.curActivateLine=c
end
function addPageSlotData(a,b,c,d)
local e=g.mainData.fashionBrightBookData.slotData[b][c]
e:setData(d)
end
function delPageSlotData(a,b,c)
local d=g.mainData.fashionBrightBookData.slotData[b][c]
d:setData(0)
end
function getPageSlotData(a,b,c)return g.mainData.fashionBrightBookData.slotData[b][c]end
function getSlotById(a,b)return g.mainData.fashionBrightBookData.slotData[b]end
function equipDress(a,b,c,d,e)
local f=function(b,c)a:onEquipDress(b,c,e)end
g.network:sendMsg("dressBrightBook.equipDress",f,{b,c,d})
end
function onEquipDress(a,b,c,d)
a:addPageSlotData(c[1],c[2],c[3])
g.mainData.fashionBrightBookData:resetActivateLineNumByBookId(c[1])
g.mainData.fashionBrightBookData:resetAllAttrMap()
a:chackUnLockGift(c[1])
g.mainData.fashionBrightBookData.slotChange=true
if d then d()end
FormationTipUtil:showFcTip()
sendNotification("FASHIONBRIGHTBOOK_REFRESH_TABICON",c[1])
end
function unloadDress(a,b,c,d)
local e=function(b,c)a:onUnloadDress(b,c,d)end
g.network:sendMsg("dressBrightBook.unloadDress",e,{b,c})
end
function onUnloadDress(a,b,c,d)
a:delPageSlotData(c[1],c[2])
g.mainData.fashionBrightBookData:resetActivateLineNumByBookId(c[1])
g.mainData.fashionBrightBookData:resetAllAttrMap()
g.mainData.fashionBrightBookData.slotChange=true
a:chackUnLockGift(c[1])
if d then d()end
FormationTipUtil:showFcTip()
sendNotification("FASHIONBRIGHTBOOK_REFRESH_TABICON",c[1])
end
function exchangeDress(a,b,c,d,e)
local f=function(b,c)a:onExchangeDress(b,c,e)end
g.network:sendMsg("dressBrightBook.exchangeDress",f,{b,c,d})
end
function onExchangeDress(a,b,c,d)
local e=clone(a:getPageSlotData(c[1],c[2]))
local f=clone(a:getPageSlotData(c[1],c[3]))
a:delPageSlotData(c[1],c[2])
a:delPageSlotData(c[1],c[3])
a:addPageSlotData(c[1],c[2],f["slot_id"])
a:addPageSlotData(c[1],c[3],e["slot_id"])
g.mainData.fashionBrightBookData:resetActivateLineNumByBookId(c[1])
g.mainData.fashionBrightBookData:resetAllAttrMap()
a:chackUnLockGift(c[1])
if d then d()end
FormationTipUtil:showFcTip()
end
_B(_M,"getTabList",6000)
function getLineById(a,b)local c=g.mainData.fashionBrightBookData:getLineTabByID(b)return c end
function getGiftInfoByTabId(a,b)
local c=a:getTabList()
local d={}
for e,f in ipairs(c[b]["gift_id"])do
local h=GiftDTO:new()
h:setRecord({book_id=b,gift_id=f,type=1,gift2_num=c[b]["gift2_num"]})
table.insert(d,h)
end
local i=c[b]["dresshero_gift"][g.mainData.userdata.sex]
if i then
local j=GiftDTO:new()
j:setRecord({book_id=b,gift_id=i,type=2,gift2_num=c[b]["gift2_num"]})
table.insert(d,j)
end
table.sort(d,function(a,b)
if a["gift_id"][1]~=b["gift_id"][1]then
return a["gift_id"][1]<b["gift_id"][1]
end
end)
return d
end
function isTabActivateFullByBookId(a,b)
local c=g.mainData.fashionBrightBookData:getLineActivateNumByBookId(b)
local d=a:getLineById(b)
return#d==c
end
function getActivateGift(a)
local b={}
local c=a:getTabList()
local d=0
for e,f in ipairs(c)do
local h=g.mainData.fashionBrightBookData:getLineActivateNumByBookId(f["id"])
for i,j in ipairs(f["gift_id"])do
if j[1]<=h and d>=f["gift2_num"]then
table.insert(b,{gift_id=j[2],icon=f["icon"],type=1,lineNum=j[1],book_id=f["id"]})
d=d+1
end
end
local k=f["dresshero_gift"][g.mainData.userdata.sex]
if k and h>=k[1]and d>=f["gift2_num"]then
table.insert(b,{gift_id=k[2],icon=f["icon"],type=2,lineNum=k[1],book_id=f["id"]})
d=d+1
end
end
table.sort(b,function(a,b)
if a["book_id"]~=b["book_id"]then
return a["book_id"]<b["book_id"]
end
if a["lineNum"]~=b["lineNum"]then
return a["lineNum"]<b["lineNum"]
end
end)
return b
end
function getActivateGiftByTabId(a,b)
local c={}
local d=a:getTabList()
local e=0
for f,h in ipairs(d)do
local i=g.mainData.fashionBrightBookData:getLineActivateNumByBookId(h["id"])
for j,k in ipairs(h["gift_id"])do
if k[1]<=i and e>=h["gift2_num"]then
table.insert(c,{gift_id=k[2],icon=h["icon"],type=1,lineNum=k[1],book_id=h["id"]})
e=e+1
end
end
local l=h["dresshero_gift"][g.mainData.userdata.sex]
if l and i>=l[1]and e>=h["gift2_num"]then
table.insert(c,{gift_id=l[2],icon=h["icon"],type=2,lineNum=l[1],book_id=h["id"]})
e=e+1
end
if b==h["id"]then
return c
end
end
return c
end
function getAttrInfoByTabId(a,b)
local c=a:getTabList()
local d=c[b]["attr_sort"]
local e={}
for f,g in ipairs(d)do
local h=a:getAttrSumByID(b,g)
table.insert(e,{g,h})
end
return e
end
function bagListByTabId(a,b)
local c=a:getTabList()
local d=c[b]["low_quality"]
local e={}
a.dress_info=g.mainData.userdata.dress_info
for f,h in pairs(a.dress_info)do
if not(g.mainData.userdata.default_fashion_ids[f]and g.mainData.userdata.default_fashion_id~=f)then
local i=g.databaseManager.fashionReader:getRowById(f)
if i.quality>=d and i.is_infinite==1 then
local j=BagItemDTO:new()
j:setRecord(i)
local k=j:isEquipped()
if a.isShowEquipped then
table.insert(e,j)
elseif not k then
table.insert(e,j)
end
end
end
end
table.sort(e,function(a,b)
if a.equipped~=b.equipped then
return a.equipped==true
end
if a.quality~=b.quality then
return a.quality>b.quality
end
if a.id~=b.id then
return a.id>b.id
end
end)
return e
end
function getAttrSumByID(a,b,c)
local d=g.mainData.fashionBrightBookData:getAttrListByBookId(b)
return d[c]or 0
end end)
_R("game/modules/fashionBrightBook/FashionBrightUnlockGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
function ctor(a,b,c)
super.ctor(a)
a.data=c
a:initLayout()
a:setData(c)
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_bright_book_unlock_gift")
a:addChild(a.panel)
a.label_name=a.panel:getUIByName("Label_gift_name")
a.label_des=a.panel:getUIByName("Label_gift_des")
end
function setData(a,b)
if b["type"]==1 then
a:setHeroGift()
else
a:setDressHero_gift()
end
end
function setHeroGift(a)
local b=g.databaseManager.herogiftReader:getRowById(a.data["gift_id"][2])
a.label_name:setText(b["name"])
local c=b.des or lang("heroFormation_2")
a.label_des:setText(c)
end
function setDressHero_gift(a)
local b=g.databaseManager.fashionBrightBookGiftReader:getRowById(a.data["gift_id"][2])
a.label_name:setText(b["name"])
local c=b.des or lang("heroFormation_2")
a.label_des:setText(c)
end
function getName(a)return g.panelNameConst.fashionBrightUnlockGiftPanel end
_B(_M,"dispose",224) end)
_R("game/modules/fashionBrightBook/component/FashionBrightBookAttrInfoCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1015)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_bright_book_attr_info_cell")
a:addChild(a.panel)
a.label_name=a.panel:getUIByName("Label_attr_name")
a.label_num=a.panel:getUIByName("Label_attr_num")
end
function setData(a,b,c)
super.setData(a,b,c)
local d=g.databaseManager.affixReader:getAffixNameById(b[1])
a.label_name:setText(lang("translate_1060")..d)
a.label_num:setText(g.databaseManager.affixReader:getShowValue(b[1],b[2]))
end end)
_R("game/modules/fashionBrightBook/component/FashionBrightBookAttrTip",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",1015)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_bright_book_attr_tips")
a:addChild(a.panel)
a.lb_attr=a.panel:getUIByName("Label_attr_tex")
a.img_tips_bg=a.panel:getUIByName("Image_tips_bg")
end
function setData(a,b)
local c=""
for d,e in ipairs(b["attr"])do
local f=g.databaseManager.fashionBrightBookAttrReader:getRowById(e)
for h,i in ipairs(f["attr"])do
local j=g.databaseManager.affixReader:getAffixNameById(i[1])
local k=g.databaseManager.affixReader:getShowValue(i[1],i[2])
c=string.format("%s: %s %s",j,k,c)
end
end
a.lb_attr:setText(c)
local l=a.lb_attr:getSize()
a.img_tips_bg:setSize(CCSizeMake(l.width+10,50))
end
_B(_M,"createInstance",239) end)
_R("game/modules/fashionBrightBook/component/FashionBrightBookBagCell",function(...) module(...,_SU"BaseListViewCell",_PS)UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"dispose",224,"getName",33,"ctor",2722)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_bright_book_item")
a:addChild(a.panel)
a.image_equip_icon=a.panel:getUIByName("Image_equip_icon")
a.image_equip_icon:setVisible(false)
a.image_frame=a.panel:getUIByName("Image_frame")
a.Panel_touch=a.panel:getUIByName("Panel_touch")
a.image_frame:setTouchEnabled(false)
a.Panel_touch:setTouchEnabled(false)
a.image_equip_icon:setTouchEnabled(false)
a.panel:setTouchEnabled(false)
end
function setData(a,b,c)
super.setData(a,b,c)
a:setRecord(b["fashionRecord"])
a.image_equip_icon:setVisible(b:isEquipped())
end
function setRecord(a,b)
if a.armature_tubiao then
a.armature_tubiao:removeFromParentAndCleanup(true)
a.armature_tubiao=nil
end
if a.icon then
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
end
a.record=b
local c=a.record["icon"][g.mainData.userdata.sex]
a.icon=ImageView:create()
a.icon:loadTexture(string.format("gameImage/icon/%s.png",c))
a.icon:setAnchorPoint(CCPoint(0,0))
a.icon:ignoreContentAdaptWithSize(false)
a.icon:setSize(CCSize(68,68))
a.icon:setTouchEnabled(false)
local d=70
a.armature_tubiao=nil
local e=ccp(d/2,d/2)
local f=g.resPathConst.Frame..string.format("frame_%s.png",b["quality"])
a.image_frame:loadTexture(f)
if b["quality"]==9 then
a.armature_tubiao=UIEffectUtil:playArmature("frame_9",nil,e,0,a.image_frame)
a.armature_tubiao:setScale(0.8)
elseif b["quality"]==10 then
a.armature_tubiao=UIEffectUtil:playArmature("frame_10",nil,e,0,a.image_frame)
a.armature_tubiao:setScale(0.8)
elseif b["quality"]==11 then
a.armature_tubiao=UIEffectUtil:playArmature("frame_11",nil,e,0,a.image_frame)
a.armature_tubiao:setScale(0.8)
elseif b["quality"]==12 then
a.armature_tubiao=UIEffectUtil:playArmature("frame_12",nil,e,0,a.image_frame)
a.armature_tubiao:setScale(0.8)
end
a.image_frame:addChild(a.icon)
end end)
_R("game/modules/fashionBrightBook/component/FashionBrightBookDragSlot",function(...) module(...,_SU"DragSlot",_PS)
FashionBrightBookProxy=_RM"fashionBrightBook.FashionBrightBookProxy"
function ctor(a)super.ctor(a)a.proxy=FashionBrightBookProxy:ins()end
function setIndex(a,b,c)a.page=b a.slot_id=c end
_B(_M,"onTouchOver",36,"onTouchOverEnd",3645)
function DragToBag(a,b,c)
if a.proxy.isShowAttrPanel then
return
end
local d=b.data
if c:getName()=="bagItem"then
return
end
local e=function()c:runRefreshFun()end
a.proxy:unloadDress(a.page,d["id"],e)
end
function DragToSlot(a,b,c)
local d=a.proxy:getPageSlotData(a.page,a.slot_id)
local e=b.data
if not a.ui:chackQualityByData(e,true)then
return
end
if c:getName()=="bagItem"then
local f=function()a.ui:runRefreshFun(true)end
a.proxy:equipDress(a.page,a.slot_id,e["fashionRecord"]["id"],f)
else
if a.slot_id==e["id"]then return end
local g=function()a.ui:runRefreshFun()end
a.proxy:exchangeDress(a.page,a.slot_id,e["id"],g)
end
end end)
_R("game/modules/fashionBrightBook/component/FashionBrightBookDragSlotItem",function(...) module(...,_SU"BaseUI",_PS)UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"createInstance",199,"dispose",962,"ctor",2721)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_bright_book_item")
a:addChild(a.panel)
a.image_equip_icon=a.panel:getUIByName("Image_equip_icon")
a.image_equip_icon:setVisible(false)
a.image_frame=a.panel:getUIByName("Image_frame")
a.Panel_touch=a.panel:getUIByName("Panel_touch")
a.image_frame:setVisible(false)
a.image_frame:setTouchEnabled(false)
a.Panel_touch:setTouchEnabled(false)
a.image_equip_icon:setTouchEnabled(false)
a.panel:setTouchEnabled(false)
end
function setData(a,b,c)
a.data=b
a.index=c
a:setRecord(b["fashionRecord"])
end
function setRecord(a,b)
if a.armature_tubiao then
a.armature_tubiao:removeFromParentAndCleanup(true)
a.armature_tubiao=nil
end
if a.icon then
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
end
a.record=b
local c=a.record["icon"][g.mainData.userdata.sex]
if a.record["bright_book_icon"][g.mainData.userdata.sex]then
c=a.record["bright_book_icon"][g.mainData.userdata.sex]
end
a.icon=ImageView:create()
a.icon:loadTexture(string.format("gameImage/icon/%s.png",c))
a.icon:setAnchorPoint(CCPoint(0,0))
a.icon:ignoreContentAdaptWithSize(false)
a.icon:setSize(CCSize(142,142))
a.icon:setTouchEnabled(false)
a:addChild(a.icon)
end end)
_R("game/modules/fashionBrightBook/component/FashionBrightBookGiftInfoCell",function(...) module(...,_SU"BaseListViewCell",_PS)
FashionBrightBookProxy=_RM"fashionBrightBook.FashionBrightBookProxy"
function ctor(a)
super.ctor(a)
a.proxy=FashionBrightBookProxy:ins()
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_bright_book_gift_info_cell")
a:addChild(a.panel)
a.label_name=a.panel:getUIByName("Label_gift_name")
a.label_des=a.panel:getUIByName("Label_gift_des")
end
function setData(a,b,c)
super.setData(a,b,c)
a.data=b:getData()
local d=a.data["gift_id"][1]
local e=g.mainData.fashionBrightBookData:getLineActivateNumByBookId(a.data["book_id"])
a.isActivate=d<=e and a.data["gift2_num"]<=#a.proxy:getActivateGiftByTabId(a.data["book_id"])
if a.data["type"]==1 then
a:setHeroGift()
else
a:setDressHero_gift()
end
end
function setHeroGift(a)
local b,c=a:_getColor(a.isActivate)
local d=g.databaseManager.herogiftReader:getRowById(a.data["gift_id"][2])
a.label_name:setColor(c)
a.label_name:setText(d["name"])
local e=d.des or lang("heroFormation_2")
if not a.isActivate then
if a.data["gift2_num"]>0 then
e=string.format(lang("translate_3331"),a.data["gift_id"][1],a.data["gift2_num"],e)
else
e=string.format(lang("translate_3154"),a.data["gift_id"][1],e)
end
end
a.label_des:setColor(c)
a.label_des:setText(e)
local f=g.stringUtil.utfStrLen(e)
local h=(25*math.floor(f/10))
a.panel:setPositionY(h)
end
function setDressHero_gift(a)
local b,c=a:_getColor(a.isActivate)
local d=g.databaseManager.fashionBrightBookGiftReader:getRowById(a.data["gift_id"][2])
a.label_name:setColor(c)
a.label_name:setText(d["name"])
local e=d.des or lang("heroFormation_2")
if not a.isActivate then
if a.data["gift2_num"]>0 then
e=string.format(lang("translate_3332"),a.data["gift_id"][1],a.data["gift2_num"],e)
else
e=string.format(lang("translate_3154"),a.data["gift_id"][1],e)
end
end
a.label_des:setColor(c)
a.label_des:setText(e)
local f=g.stringUtil.utfStrLen(e)
local h=(25*math.floor(f/10))
a.panel:setPositionY(h)
end
_B(_M,"_getColor",4515) end)
_R("game/modules/fashionBrightBook/component/FashionBrightBookLineCell",function(...) module(...,_SU"BaseUI",_PS)
function ctor(a)
super.ctor(a)
a:initLayout()
a.isActivate=false
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_bright_book_line_cell")
a:addChild(a.panel)
a.img_line=a.panel:getUIByName("Image_line")
a.img_line_num=a.panel:getUIByName("Image_line_num")
a.pl_line_touch=a.panel:getUIByName("Panel_line_touch")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Panel_line_touch"]=function()
if a.fun then
a.fun(a.data,a:convertToWorldSpace(ccp(0,0)))
end
end
return b
end
function showTipsFun(a,b)a.fun=b end
function createTabSound(a)
local b={}
b["Panel_line_touch"]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
return b
end
function setData(a,b,c)
a.data=b
a.img_line:setRotation(b["grid"][3])
a.img_line:setScaleX(b["grid"][4])
a.isActivate=b:isActivate()
a.img_line_num:setPosition(ccp(b["num_grid"][1],b["num_grid"][2]))
local d=string.format("%s%s.png",g.resPathConst.Icon,b["line_icon"])
a.img_line:loadTexture(d)
a.img_line_num:loadTexture(string.format("%sbright_book/line_num%s.png",g.resPathConst.Icon,c))
if a.isActivate then
g.util:shader(a.img_line,0,true)
g.util:shader(a.img_line_num,0,true)
else
g.util:shader(a.img_line,1,true)
g.util:shader(a.img_line_num,1,true)
end
end
_B(_M,"getActivateAttr",6013,"createInstance",239) end)
_R("game/modules/fashionBrightBook/component/FashionBrightBookListItem",function(...) module(...,_SU"BaseListViewCell",_PS)
UIEffectUtil=_RU"UIEffectUtil"
FashionBrightBookProxy=_RM"fashionBrightBook.FashionBrightBookProxy"
function dispose(a)removeNotification("FASHIONBRIGHTBOOK_REFRESH_TABICON",a)super.dispose(a)end
function ctor(a)
super.ctor(a)
a.proxy=FashionBrightBookProxy:ins()
a:initLayout()
regNotification("FASHIONBRIGHTBOOK_REFRESH_TABICON",a.resetArmatureShow,a)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_bright_book_cell")
a:addChild(a.panel)
a.label_name=a.panel:getUIByName("Label_name")
a.img_frame=a.panel:getUIByName("Image_frame")
a.img_choose=a.panel:getUIByName("Image_choose")
a.panel_position=a.panel:getUIByName("Panel_position")
a.panel_icon_effect=a.panel:getUIByName("Panel_icon_effect")
a.icon=ImageView:create()
a.icon:ignoreContentAdaptWithSize(false)
a.panel_position:addChild(a.icon)
a.icon:setSize(CCSize(100-2,100-2))
a.img_choose:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c)
super.setData(a,b,c)
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,b.icon))
a.label_name:setText(b.name)
a:resetArmatureShow({data=b["id"]})
end
function resetArmatureShow(a,b)
if not a.data then return end
if a.proxy:isTabActivateFullByBookId(a.data["id"])and a.data["gift2_num"]<=#a.proxy:getActivateGiftByTabId(a.data["id"])then
a:addArmature()
else
a:removeArmature()
end
end
_B(_M,"removeArmature",2236,"addArmature",3921,"createTabEvent",2665,"createTabSound",2007)
function setSelected(a)
if a.isSelect then return end
a.isSelect=true
sendNotification(g.noteConst.FASHIONBRIGHTBOOK_REFRESH_ITEM,a.data)
a.img_choose:setVisible(true)
end
_B(_M,"cancelSelected",1279) end)
_R("game/modules/fashionBrightBook/component/FashionBrightBookPreviewCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1015)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_bright_book_gift_all_cell")
a:addChild(a.panel)
a.label_name=a.panel:getUIByName("Label_skill_name")
a.label_des=a.panel:getUIByName("Label_skill_state")
a.img_icon=a.panel:getUIByName("Image_bright_book_icon")
a.icon=ImageView:create()
a.icon:ignoreContentAdaptWithSize(false)
a.img_icon:addChild(a.icon)
a.icon:setSize(CCSize(100-2,100-2))
a.icon:setPosition(ccp(62,60))
end
function setData(a,b,c)
super.setData(a,b,c)
a.gift_id=b["gift_id"]
if a.data["type"]==1 then
a:setHeroGift()
else
a:setDressHero_gift()
end
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,b["icon"]))
end
function setHeroGift(a)
local b=g.databaseManager.herogiftReader:getRowById(a.gift_id)
a.label_name:setText(b["name"])
local c=b.des or lang("heroFormation_2")
a.label_des:setText(c)
end
function setDressHero_gift(a)
local b=g.databaseManager.fashionBrightBookGiftReader:getRowById(a.gift_id)
a.label_name:setText(b["name"])
local c=b.des or lang("heroFormation_2")
a.label_des:setText(c)
end end)
_R("game/modules/fashionBrightBook/component/FashionBrightBookSlotItem",function(...) module(...,_SU"BaseUI",_PS)
FashionBrightBookDragSlotItem=_RM"fashionBrightBook.component.FashionBrightBookDragSlotItem"
FashionBrightBookProxy=_RM"fashionBrightBook.FashionBrightBookProxy"
UIEffectUtil=_RU"UIEffectUtil"
function ctor(a)
super.ctor(a)
a.proxy=FashionBrightBookProxy:ins()
a.qualityEffectList=a.proxy.qualityEffectList
a:initLayout()
a:setSize(CCSize(142,142))
end
_B(_M,"getName",35)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_bright_book_slot_cell")
a:addChild(a.panel)
a.panel_touch=a.panel:getUIByName("Panel_touch")
a.image_frame=a.panel:getUIByName("Image_slot")
a.image_zijin_bg=a.panel:getUIByName("Image_zijin_bg")
a.panel_icon=a.panel:getUIByName("Panel_icon")
a.panel_effect=a.panel:getUIByName("Panel_effect")
a.bg_nomalX,a.bg_nomalY=a.image_zijin_bg:getPosition()
end
_B(_M,"setRefreshFun",585)
function addItem(a,b)
a:removeItem()
a.data=b
a.item=a:_creatItem(b)
a.panel_icon:addChild(a.item)
end
_B(_M,"changeItem",698,"removeItem",2584)
function _creatItem(a,b)
local c=FashionBrightBookDragSlotItem:new()
c:setData(b)
return c
end
_B(_M,"runRefreshFun",1512)
function setData(a,b)
a.data=b
a.isActivate=a.data:isActivate()
if a.isActivate then
a:addItem(a.data)
else
a:removeItem()
end
local c=g.resPathConst.Icon..string.format("bright_book/bright_frame_%s.png",a.data["quality"])
a.image_frame:loadTexture(c)
if a.data["slot_bg"]then
local d=g.resPathConst.Icon..string.format("%s.png",a.data["slot_bg"])
a.image_zijin_bg:loadTexture(d)
a.image_zijin_bg:setVisible(true)
else
a.image_zijin_bg:setVisible(false)
end
if a.data.offset[1]then
a.image_zijin_bg:setPosition(ccp(a.bg_nomalX+a.data.offset[1],a.bg_nomalY+a.data.offset[2]))
else
a.image_zijin_bg:setPosition(ccp(a.bg_nomalX,a.bg_nomalY))
end
a:addArmature()
end
_B(_M,"removeArmature",2236)
function addArmature(a)
if a.armature_tubiao then return end
local b=142
local c=ccp(b/2,b/2)
a.armature_tubiao=UIEffectUtil:playArmature(a.qualityEffectList[a.data["quality"]],nil,c,0,a.panel_effect)
end
_B(_M,"getActivateAttr",6013)
function chackQualityByData(a,b,c)
if a.data.quality==b["fashionRecord"].quality then
return true
end
if c then g.alertSuspend:showAlert(string.format(lang("translate_3155"),g.qualityColourConst.getQualityNameById(a.data.quality)))end
return false
end
function setIndex(a,b,c)a.index=c a.page=b end
function dispose(a)
if(a.item)then
a.item:removeFromParentAndCleanup(true)
a.item=nil
end
a.data=nil
a.index=nil
a.page=nil
a.proxy=nil
a:removeArmature()
super.dispose(a)
end
_B(_M,"createInstance",239) end)
_R("game/modules/fashionBrightBook/dto/BagItemDTO",function(...) module(...,seeall("lib.Class"),_PS)quality=nil attr=nil line_link_square=nil
function ctor(a)a.equipped=nil end
function setRecord(a,b)
a.fashionRecord=b
a.id=b.id
a.quality=b["quality"]
end
function isEquipped(a)
if g.mainData.userdata.attr_dress_id==a.id then
a.equipped=true
return true
end
for b,c in pairs(g.mainData.fashionBrightBookData.slotData)do
for d,e in pairs(c)do
if a.id==e.slot_id then
a.equipped=true
return true
end
end
end
a.equipped=false
return false
end end)
_R("game/modules/fashionBrightBook/dto/GiftDTO",function(...) module(...,seeall("lib.Class"),_PS)book_id=nil gift_id=nil
_B(_M,"ctor",223,"setRecord",2298) end)
_R("game/modules/fashionBrightBook/dto/LineDTO",function(...) module(...,seeall("lib.Class"),_PS)
FashionBrightBookProxy=_RM"fashionBrightBook.FashionBrightBookProxy"
id=nil
name=nil
book_id=nil
type=nil
quality=nil
grid=nil
line_link_square=nil
attr=nil
line_icon=nil
function ctor(a,b)a.proxy=FashionBrightBookProxy:ins()end
function setRecord(a,b)
a.record=b
for c,d in pairs(a.record)do
a[c]=d
end
end
function checkActivate(a)
local b=a.proxy:getSlotById(a.book_id)
local c=0
for d,e in ipairs(a.line_link_square)do
for f,g in pairs(b)do
if g:isActivate()and e==g["id"]then
c=c+1
end
end
end
a.activate=c==2
end
function isActivate(a)return a.activate end end)
_R("game/modules/fashionBrightBook/dto/SlotDTO",function(...) module(...,seeall("lib.Class"),_PS)
id=nil
name=nil
book_id=nil
type=nil
quality=nil
grid=nil
line_link_square=nil
attr=nil
_B(_M,"setRecord",2298)
function setFashionRecord(a,b)a.fashionRecord=b end
function setData(a,b)
a.slot_id=b or 0
if a.slot_id~=0 then
local c=g.databaseManager.fashionReader:getRowById(a.slot_id)
a:setFashionRecord(c)
end
end
function isActivate(a)return a.slot_id>0 end end)
