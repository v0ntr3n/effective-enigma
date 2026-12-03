local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/mainHandBook/MainHandBookBtn",function(...) module(...,_SU"BaseListViewCell",_PS)
MainHandBookProxy=_RM"mainHandBook.MainHandBookProxy"
function ctor(a)
super.ctor(a)
a.proxy=MainHandBookProxy:ins()
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_illustrated_handbook_tab")
a:addChild(a.panel)
a.btn_tab=a.panel:getUIByName("Button_tabs")
a.image=a.panel:getUIByName("Image_icon")
a.image_red=a.panel:getUIByName("Image_red")
a.label_name=a.panel:getUIByName("Label_name")
a.image_red:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setNewIconVisible(a,b)
if b then
a:addNewTips()
else
a:removeNewTips()
end
end
function refreshRedP(a)
a.image_red:setVisible(false)
local b=a.proxy.redFuncs[a.data.id]
if b then
a.image_red:setVisible(b())
end
end
_B(_M,"addNewTips",6238,"removeNewTips",3197)
function setData(a,b,c)
super.setData(a,b,c)
a.label_name:setText(a.data["name"])
a:setNewIconVisible(a.proxy:isNotShowNewByActId(a.data["id"]))
iconTexturePath=string.format("%s%s.png",g.resPathConst.Icon,a.data["icon"])
a.image:loadTexture(iconTexturePath)
a:refreshRedP()
end
_B(_M,"createTabEvent",2644,"createTabSound",1976)
function setSelected(a)
if a.isSelect then return end
a.isSelect=true
a.btn_tab:setBright(false)
sendNotification(g.mainHandBookConst.HANDBOOK_REFRESH_ITEM,a.data)
a.proxy:setShowNewByActId(a.data["id"])
a:setNewIconVisible(false)
end
_B(_M,"cancelSelected",1277,"dispose",2916) end)
_R("game/modules/mainHandBook/MainHandBookConst",function(...) module(...,const)
HANDBOOK_1=1
HANDBOOK_2=2
HANDBOOK_3=3
HANDBOOK_4=4
HANDBOOK_5=5
HANDBOOK_6=6
HANDBOOK_7=7
HANDBOOK_8=8
HANDBOOK_9=9
HANDBOOK_10=10
HANDBOOK_11=11
HANDBOOK_12=12
HANDBOOK_REFRESH_ITEM="handbook_refresh_item" end)
_R("game/modules/mainHandBook/MainHandBookPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
MainHandBookProxy=_RM"mainHandBook.MainHandBookProxy"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
MainHandBookBtn=_RM"mainHandBook.MainHandBookBtn"
function dispose(a)
a._resourcesUI:dispose()
for b,c in pairs(a.panels)do
if c then
c:dispose()
c:removeFromParentAndCleanup(true)
c=nil
end
end
a:removeNoter()
a.bookBtnLVA:dispose()
a.proxy=nil
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a)
a.initId=c or g.mainHandBookConst.HANDBOOK_1
a.proxy=MainHandBookProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)
a.panels={}
a:initlayout()
a:initResources()
a:initList()
a:run()
a:addNoter()
a.proxy.touched=true
a:panelReady()
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_TUJIAN,isShow=false,isAct=false})
end
function addNoter(a)
regNotification(g.mainHandBookConst.HANDBOOK_REFRESH_ITEM,a.refreshItem,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.refreshRedP,a)
end
function removeNoter(a)
removeNotification(g.mainHandBookConst.HANDBOOK_REFRESH_ITEM,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
_B(_M,"initResources",2898)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_illustrated_handbook_main")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.listView_show=a.panel:getUIByName("ListView_show")
a.pl_show=a.panel:getUIByName("Panel_show")
a.Image_systemName=a.panel:getUIByName("Image_systemName")
a.Button_exit=a.panel:getUIByName("Button_exit")
end
_B(_M,"createTabEvent",2753,"createTabSound",1938)
function initList(a)
a.bookBtnLVA=ListViewWithBaseCellAdapter:new()
a.bookBtnLVA:regUI(a.listView_show,MainHandBookBtn,90,0,1,90,0)
end
function run(a)
for b,c in pairs(a.proxy.clearRedFuncs)do
c()
end
a.itemBtns=a.proxy:getPanelBtnList()
a.bookBtnLVA:resetData(a.itemBtns)
local d,e=a:selectActivityItem(a.initId,a.itemBtns)
a:selectedIndex(d)
a:setItem(e)
end
function refreshRedP(a)
for b,c in ipairs(a.bookBtnLVA:getShowAllCell())do
c:refreshRedP()
end
end
_B(_M,"selectActivityItem",4731)
function selectedIndex(a,b)a.bookBtnLVA:selectedIndex(b)end
_B(_M,"refreshItem",3858)
function setItem(a,b)
if a.panels[b]then
a.curItem=a.panels[b]
a.curItem:setVisible(true)
if a.curItem.resetItem then
a.curItem:resetItem()
end
else
local c=a.proxy:getCurItemByKey(b)
if not c then
g.alertSuspend:showAlert(lang("openfunc_1"))
return
end
a.curItem=c:new(b)
a.pl_show:addChild(a.curItem)
a.panels[b]=a.curItem
end
end
function getName(a)return g.panelNameConst.mainHandBookPanel end end)
_R("game/modules/mainHandBook/MainHandBookProxy",function(...) module(...,_SC"BaseProxy",_PS)
RpNode=_RS"redPoint.RpNode"
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.tenYears=24*60*60*365*10
a.allItems={}
a.allItems[g.mainHandBookConst.HANDBOOK_1]=require("game.modules.raffle.book.RaffleBookPanel")
a.allItems[g.mainHandBookConst.HANDBOOK_2]=require("game.modules.pet.PetBookComp")
a.allItems[g.mainHandBookConst.HANDBOOK_3]=require("game.modules.godArm.GodArmBookComp")
a.allItems[g.mainHandBookConst.HANDBOOK_4]=require("game.modules.fashion.FashionBookComp")
a.allItems[g.mainHandBookConst.HANDBOOK_5]=require("game.modules.godAnimal.GodAnimalBookComp")
a.allItems[g.mainHandBookConst.HANDBOOK_6]=require("game.modules.heroDress.HeroDressBookComp")
a.allItems[g.mainHandBookConst.HANDBOOK_7]=require("game.modules.heroSpirit.SpiritBookComp")
a.allItems[g.mainHandBookConst.HANDBOOK_8]=require("game.modules.brochure.BrochureBookComp")
a.allItems[g.mainHandBookConst.HANDBOOK_9]=require("game.modules.bingfu.BingFuBookComp")
a.allItems[g.mainHandBookConst.HANDBOOK_10]=require("game.modules.heroDress.HeroStoryDressBookComp")
a.allItems[g.mainHandBookConst.HANDBOOK_11]=require("game.modules.famousHeroBook.FamousHeroBookPanel")
a.allItems[g.mainHandBookConst.HANDBOOK_12]=require("game.modules.counsellor.CounsellorBookComp")
a.redFuncs={}
a.redFuncs[g.mainHandBookConst.HANDBOOK_2]=function(...)
return g.mainData.petBookData:getRedState()
end
a.redFuncs[g.mainHandBookConst.HANDBOOK_3]=function(...)
return g.mainData.godArmBookData:getRedState()
end
a.redFuncs[g.mainHandBookConst.HANDBOOK_7]=function(...)
return g.mainData.spiritBookData:getRedState()
end
a.clearRedFuncs={}
a.clearRedFuncs[g.mainHandBookConst.HANDBOOK_2]=function(...)
g.mainData.petBookData:clearAllRedP()
end
a.clearRedFuncs[g.mainHandBookConst.HANDBOOK_3]=function(...)
sendNotification(g.menuConst.NOTE_GOD_ARM_RP_STATE,{key=g.menuConst.GOD_ARM_BOOK})
g.mainData.godArmBookData:clearAllRedP()
end
a.clearRedFuncs[g.mainHandBookConst.HANDBOOK_7]=function(...)
g.mainData.spiritBookData:clearAllRedP()
end
end
_B(_M,"parseData",2)
function initRedP(a)
a.touched=false
local b=0
local c=RpNode:new()
if g.mainData.petBookData.petBookRedP then
b=b+1
c:addChild(g.mainData.petBookData.petBookRedP)
end
if g.mainData.godArmBookData.godArmBookRedP then
b=b+1
c:addChild(g.mainData.godArmBookData.godArmBookRedP)
end
if g.mainData.spiritBookData.spiritBookRedP then
b=b+1
c:addChild(g.mainData.spiritBookData.spiritBookRedP)
end
a.handBookRedP=c
c:setRootChangeCallback(
function(b)
if a.touched then
b=false
end
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_TUJIAN,isShow=b,isAct=false})
end
)
if b>0 then
c:getState()
end
end
_B(_M,"getCurItemByKey",755)
function getPanelBtnList(a)
local b=g.databaseManager.mainHandBookReader:getAllIds()
local c={}
local d={}
for e,f in ipairs(b)do
local h=g.databaseManager.mainHandBookReader:getRowById(f)
if h["function_node_id"]then
if g.mainData.openSwitchData:isAlreadyOpen(h["function_node_id"])then
table.insert(c,h)
end
else
table.insert(c,h)
end
end
table.sort(c,function(a,b)
if tonumber(a.arrange_priority)~=tonumber(b.arrange_priority)then
return tonumber(a.arrange_priority)<tonumber(b.arrange_priority)
end
end)
for i,j in ipairs(c)do
d[j.id]=i
end
a.idToListViewId=d
return c
end
function isNotShowNewByActId(a,b)
local c=g.localDataManager:getNumber(string.format("%s%s","MainHandBook",b))
if not c then
c=0
end
return c<g.timeManager:getServerTime()
end
function setShowNewByActId(a,b)
local c=g.timeManager:getServerTime()+a.tenYears
g.localDataManager:setValue(string.format("%s%s","MainHandBook",b),c)
end
function essentialData(a)
return{
g.mainData.petBookData,g.mainData.godAnimalBookData,g.mainData.godArmBookData,g.mainData.bingFuBookData
}
end end)
