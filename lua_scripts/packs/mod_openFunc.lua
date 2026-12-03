local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/openFunc/OpenFuncBtn",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",155)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_systemOpen_mainCell")
a:addChild(a.panel)
a.button_play=a.panel:getUIByName("Button_play")
a.label_play=a.panel:getUIByName("Label_play")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b)super.setData(a,b)a.label_play:setText(b.name)end
function createTabEvent(a)
local b={}
b["Button_play"]=function()
a:cellSelectedBySelf()
end
return b
end
function createTabSound(a)
local b={}
b["Button_play"]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
return b
end
function setSelected(a)
if a.isSelect then return end
a.isSelect=true
a.button_play:setBright(false)
a.label_play:setColor(ccc3(0xff,0xff,0xff))
sendNotification(g.noteConst.OPENFUNC_REFRESH_ITEM,a.data)
end
function cancelSelected(a)
a.isSelect=false
a.button_play:setBright(true)
a.label_play:setColor(ccc3(0xbf,0xa2,0x75))
end
_B(_M,"dispose",3081) end)
_R("game/modules/openFunc/OpenFuncPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
OpenFuncProxy=_RM"openFunc.OpenFuncProxy"
OpenFuncBtn=_RM"openFunc.OpenFuncBtn"
function ctor(a)
a.activityPanels={}
a.proxy=OpenFuncProxy:ins()
a:initlayout()
a:run()
end
_B(_M,"addNoter",1463,"removeNoter",868)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_systemOpen_main")
a.btn_return=a.panel:getUIByName("Button_return")
a.pl_returnTitle=a.panel:getUIByName("Panel_returnTitle")
a.pl_title=a.panel:getUIByName("Panel_title")
a.pl_show=a.panel:getUIByName("Panel_show")
a.listView_system=a.panel:getUIByName("ListView_system")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:panelReady()
a:initList()
g.guideManager:register(a)
end
function addTitle(a,b)
local c=string.format("%s%s.png",g.resPathConst.Icon,b)
a.iconTitle=ImageView:create()
a.iconTitle:setAnchorPoint(CCPoint(0.5,0.5));
a.iconTitle:loadTexture(c)
a.iconTitle:setPosition(ccp(0,0))
a.pl_title:addChild(a.iconTitle)
end
function addReturnTitle(a,b)
local c=string.format("%s%s.png",g.resPathConst.Icon,b)
a.iconRTPath=ImageView:create()
a.iconRTPath:setAnchorPoint(CCPoint(0.5,0.5));
a.iconRTPath:loadTexture(c)
a.iconRTPath:setPosition(ccp(0,0))
a.pl_returnTitle:addChild(a.iconRTPath)
end
_B(_M,"removeTitle",4449)
function initList(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_system,OpenFuncBtn,90,0,1,90,0)
end
_B(_M,"selectedIndex",932)
function run(a)
a.openBtns=a.proxy:getPanelList()
a._listViewAdapter:resetData(a.openBtns)
a:selectedIndex(1)
a:setItem(1)
a:addTitle(a.openBtns[1].title_icon)
a:addReturnTitle(a.openBtns[1].return_title_icon)
end
function refreshItem(a,b)
local c=b.data["id"]
if a.curItem then
a.curItem:setVisible(false)
end
a:setItem(c)
a:addTitle(a.openBtns[c].title_icon)
a:addReturnTitle(a.openBtns[c].return_title_icon)
end
_B(_M,"setItem",7052)
function createTabEvent(a)
local b={}
b["Button_return"]=function()a:nextGuide()a:close()end
return b
end
_B(_M,"createTabSound",1966)
function getName(a)return g.panelNameConst.openFuncPanel end
function dispose(a)
a.proxy=nil
g.guideManager:unregister(a)
for b,c in pairs(a.activityPanels)do
if c then
c:dispose()
c:removeFromParentAndCleanup(true)
c=nil
end
end
a._listViewAdapter:dispose()
a:removeTitle()
super.dispose(a)
end
function getGuideName(a)return"OpenFuncPanel"end
_B(_M,"unregGuide",635,"nextGuide",833,"regGuide",634)
function guideProcess(a,b)
a._guideDto=b
if b.subFlag==2 then
local function c()
a:nextGuide()
end
g.guideUIManager:lockScreen(ccp(0,0),0,0,c)
return
elseif b.subFlag==1 then
local d=a.btn_return
a:_guideLogic(d,true)
end
end
_B(_M,"_guideLogic",7722,"guideClear",108) end)
_R("game/modules/openFunc/OpenFuncProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
a.allItems={}
a.allItems[1]=require("game.modules.openFunc.openFuncItem.OpenFuncItem")
end
_B(_M,"getCurItemByKey",755,"getPanelList",7184)
function getOpenFuncList(a)
local b=g.databaseManager.openSwitchReader:getAllIds()
local c={}
for d,e in ipairs(b)do
local f=g.databaseManager.openSwitchReader:getRowById(e)
if f["is_open"]==1 then
f.isShowBtn=false
f.isOpen=g.mainData.openSwitchData:isAlreadyOpen(f["id"])
table.insert(c,f)
end
end
a:sortByGet(c)
c[1].isShowBtn=true
return c
end
_B(_M,"sortByGet",6287) end)
_R("game/modules/openFunc/openFuncItem/OpenFuncCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",155)
function initlayout(a)
local b={}
b.type=g.modelConst.MT_NORMALEFFECT
b.motion_id="jijiangkaifangTX"
b.path="common/"
a.effectSprite=g.actionDisplayManager:getActionSprite(b)
a.effectSprite:setPosition(ccp(710/2+27,120/2))
a.effectSprite:play()
a:addNode(a.effectSprite)
a.panel=g.baseJsonUI:new("UI_systemOpen_systemCell")
a.pl_position=a.panel:getUIByName("Panel_position")
a.lb_title=a.panel:getUIByName("Label_title")
a.lb_des=a.panel:getUIByName("Label_des")
a.lb_open=a.panel:getUIByName("Label_open")
a.img_tag=a.panel:getUIByName("Image_tag")
a.btn_go=a.panel:getUIByName("Button_go")
a.btn_go:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:setPosition(ccp(17,0))
end
_B(_M,"createTabEvent",5613,"createTabSound",1949,"addIcon",6317,"removeIcon",2246)
function setData(a,b)
super.setData(b)
a.goto_open=b.goto_open
a.isShowBtn=b.isShowBtn
if a.isShowBtn then
a.btn_go:setVisible(true)
a.effectSprite:setVisible(true)
else
a.btn_go:setVisible(false)
a.effectSprite:setVisible(false)
end
a.funcTips=b.function_pre_open_des
a.lb_title:setText(b.open_function)
a.lb_des:setText(b.open_des)
a.lb_open:setText(b.function_pre_open_des)
a:iconStateByIsOpen(b.isOpen)
a:removeIcon()
a:addIcon(b.icon_open)
end
function iconStateByIsOpen(a,b)a.img_tag:setVisible(b)end
_B(_M,"dispose",4334) end)
_R("game/modules/openFunc/openFuncItem/OpenFuncItem",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
OpenFuncCell=_RM"openFunc.openFuncItem.OpenFuncCell"
OpenFuncProxy=_RM"openFunc.OpenFuncProxy"
_B(_M,"ctor",2910)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_systemOpen_play")
a.list_paly=a.panel:getUIByName("ListView_play")
a:addChild(a.panel)
end
_B(_M,"initList",4973,"resetItem",2,"createInstance",239,"setData",1389,"dispose",2) end)
