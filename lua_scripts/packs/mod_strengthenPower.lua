local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=
_P.rm local _RU=_P.ru
local function _isTMActive()
if rawget(_G,"IS_IN_TM")==true then return true end
if type(g)=="table"and rawget(g,"isTM")==true then return true end
local okTm,tmCtx=pcall(require,"core.TMContext")
if okTm and type(tmCtx)=="table"and type(tmCtx.isActive)=="function"then
local okAct,act=pcall(tmCtx.isActive)
if okAct and act==true then return true end
end
if type(g)=="table"and g.moduleManager and type(g.moduleManager.getCurrentSceneName)=="function"then
local okSc,sc=pcall(g.moduleManager.getCurrentSceneName,g.moduleManager)
if okSc and type(sc)=="string"and(string.find(sc,"MainScene_TM",1,true)or string.find(sc,"game_TM",1,true))then return true end
end
return false
end
_R("game/modules/strengthenPower/StrengthenPowerConst",function(...)module(...,const)POWER_ITEM_1=1
POWER_ITEM_2=2 POWER_ITEM_3=3 POWER_ITEM_4=4 end)_R("game/modules/strengthenPower/StrengthenPowerPanel",function(...)module(
...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"StrengthenPowerBtn=_RM
"strengthenPower.component.StrengthenPowerBtn"StrengthenPowerProxy=_RM"strengthenPower.StrengthenPowerProxy"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"function ctor(a,b,c)super.ctor(a,b,c)
if _isTMActive()then a.initId=g.strengthenPowerConst.POWER_ITEM_3 else a.initId=c or g.strengthenPowerConst.POWER_ITEM_3 end
a.proxy=StrengthenPowerProxy:ins()a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end function dataReady(a)a.activityPanels={}a:initlayout()a:initResources()a:run()a:addNoter()end _B(_M,"addNoter",1463,
"removeNoter",868)function initlayout(a)a.panel=g.baseJsonUI:new("UI_fightingUp_mainFrame")a.btn_exit=a.panel:getUIByName(
"Button_exit")a.img_systemName=a.panel:getUIByName("Image_systemName")a.pl_show=a.panel:getUIByName("Panel_show")a.list_show=
a.panel:getUIByName("ListView_show")a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())a:panelReady()a:initList()end _B(_M,"initResources",2898)function addReturnTitle(a,b)if true then return end
local c=string.format("%s%s.png",g.resPathConst.Icon,b)a.iconRTPath=ImageView:create()a.iconRTPath:setAnchorPoint(CCPoint(0.5
,0.5));a.iconRTPath:loadTexture(c)a.iconRTPath:setPosition(ccp(0,0))a.pl_returnTitle:addChild(a.iconRTPath)end _B(_M,
"removeTitle",4449)function initList(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.
list_show,StrengthenPowerBtn,90,0,1,90,0)end _B(_M,"selectedIndex",932)function run(a)a.itemBtns=a.proxy:getPanelBtnList()or{}a.
_listViewAdapter:resetData(a.itemBtns)if#a.itemBtns==0 then return end
local b,c=a:selectActivityItem(a.initId,a.itemBtns)if b and c then a:selectedIndex(b)a:setItem(c)end end
function setItem(a,b)local fn=require("packs.init").S[7052]fn(a,b)if a.curItem and a.curItem.panel and a.curItem.panel.getWidgetByName then local tw=a.curItem.panel:getWidgetByName("Image_title")if tw and tw.setScale9Enabled then tw:setScale9Enabled(true)end end end _B(_M,"selectActivityItem",4731,"refreshItem",3858,"createTabEvent",2621,"createTabSound",1938,"backPanel",
2080)function getName(a)return g.panelNameConst.strengthenPowerPanel end function dispose(a)a.proxy=nil for b,c in pairs(a.
activityPanels or{})do if c then c:dispose()c:removeFromParentAndCleanup(true)c=nil end end if a._resourcesUI then a._resourcesUI:dispose()end a:removeNoter(
)if a._listViewAdapter then a._listViewAdapter:dispose()end a:removeTitle()super.dispose(a)end end)_R("game/modules/strengthenPower/StrengthenPowerProxy",
function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951,"essentialData",37)function ctor(a)super.ctor(a)a.tenYears=24*60*
60*365*10 a.allItems={}a.allItems[g.strengthenPowerConst.POWER_ITEM_1]=require(
"game.modules.strengthenPower.funcOpen.FuncOpenItem")a.allItems[g.strengthenPowerConst.POWER_ITEM_2]=require(
"game.modules.formationReco.FormationRecoComp")a.allItems[g.strengthenPowerConst.POWER_ITEM_3]=require(
"game.modules.fcStrengthen.FcStrengthenPanel")end _B(_M,"getCurItemByKey",755)
function getPanelBtnList(a)
local rdr=g.databaseManager and g.databaseManager.advanceNoticeReader
if _isTMActive()then
local item3=rdr and rdr:getRowById(g.strengthenPowerConst.POWER_ITEM_3)or nil
if not item3 then
item3={id=g.strengthenPowerConst.POWER_ITEM_3,name=lang("fcStrengthen_3"),title_icon="activityTitle/word_activity_play",
return_title_icon="activityTitle/word_activity_returnTitle",arrange_priority=1,function_node_id=25,icon="activity/btn_bianqiang"}
end
return{item3}
end
if not rdr then return{}end
local b=rdr:getAllIds()or{}local c={}
local osd=g.mainData and g.mainData.openSwitchData
for d,e in ipairs(b)do local f=rdr:getRowById(e)if f and osd and osd:isAlreadyOpen(f["function_node_id"])then table.insert(c,f)end end
table.sort(c,function(x,y)if tonumber(x.arrange_priority)~=tonumber(y.arrange_priority)then return tonumber(x.arrange_priority)<tonumber(y.arrange_priority)end return false end)
return c end
function isNotShowNewByActId(a,b)local c=g.localDataManager:getNumber(string.format("%s%s","StrengthenPower",b))if not c then c=0 end
return c<g.timeManager:getServerTime()end function setShowNewByActId(a,b)local c=g.timeManager:getServerTime()+a.tenYears g.
localDataManager:setValue(string.format("%s%s","StrengthenPower",b),c)end end)_R(
"game/modules/strengthenPower/component/StrengthenPowerBtn",function(...)module(...,_SU"BaseListViewCell",_PS)
StrengthenPowerProxy=_RM"strengthenPower.StrengthenPowerProxy"function ctor(a)super.ctor(a)a.proxy=StrengthenPowerProxy:ins()
a.data=nil a:initlayout()a.isSelect=false end function initlayout(a)a.panel=g.baseJsonUI:new("UI_fightingUp_tabs")a:addChild(
a.panel)a.btn_tab=a.panel:getUIByName("Button_tabs")a.image=a.panel:getUIByName("Image_icon")a.image_red=a.panel:getUIByName(
"Image_red")a.label_name=a.panel:getUIByName("Label_name")a.image_red:setVisible(false)a.panel:addEvent(a:createTabEvent())a.
panel:addTouchBeginSoundMap(a:createTabSound())end _B(_M,"setRedPointVisible",2019,"setNewIconVisible",4400,"addNewTips",6238
,"removeNewTips",3197,"setData",6371,"createTabEvent",2644,"createTabSound",1976)function setSelected(a)if a.isSelect then
return end a.isSelect=true a.btn_tab:setBright(false)sendNotification(g.noteConst.OPENFUNC_REFRESH_ITEM,a.data)a.proxy:
setShowNewByActId(a.data["id"])a:setNewIconVisible(false)end _B(_M,"cancelSelected",1277,"dispose",2916)end)_R(
"game/modules/strengthenPower/funcOpen/FuncOpenCell",function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M,"ctor",155)
function initlayout(a)local b={}b.type=g.modelConst.MT_NORMALEFFECT b.motion_id="jijiangkaifangTX"b.path="common/"a.
effectSprite=g.actionDisplayManager:getActionSprite(b)a.effectSprite:setPosition(ccp(890/2+15,120/2))a.effectSprite:play()a:
addNode(a.effectSprite)a.panel=g.baseJsonUI:new("UI_fightingUp_systemOpenCell")a.pl_position=a.panel:getUIByName(
"Panel_position")a.lb_title=a.panel:getUIByName("Label_title")a.lb_des=a.panel:getUIByName("Label_des")a.lb_open=a.panel:
getUIByName("Label_open")a.img_tag=a.panel:getUIByName("Image_tag")a.btn_go=a.panel:getUIByName("Button_go")a.btn_go:
enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a:addChild(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())a.panel:setPosition(ccp(17,0))end _B(_M,"createTabEvent",5613,"createTabSound",1949,
"addIcon",6317,"removeIcon",2246)function setData(a,b)super.setData(b)a.goto_open=b.goto_open a.isShowBtn=b.isShowBtn if a.
isShowBtn and not b.isOpen then a.btn_go:setVisible(true)a.effectSprite:setVisible(true)else a.btn_go:setVisible(false)a.
effectSprite:setVisible(false)end a.funcTips=b.function_pre_open_des a.lb_title:setText(b.open_function)a.lb_des:setText(b.
open_des)a.lb_open:setText(b.function_pre_open_des)a:iconStateByIsOpen(b.isOpen)a:removeIcon()a:addIcon(b.icon_open)end
function clearData(a)super.clearData(a)a:removeIcon()end function iconStateByIsOpen(a,b)a.img_tag:setVisible(b)end _B(_M,
"dispose",4334)end)_R("game/modules/strengthenPower/funcOpen/FuncOpenItem",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"OpenFuncCell=_RM"strengthenPower.funcOpen.FuncOpenCell"
OpenFuncProxy=_RM"strengthenPower.funcOpen.FuncOpenProxy"_B(_M,"ctor",2910)function initlayout(a)a.panel=g.baseJsonUI:new(
"UI_fightingUp_Show")a.list_paly=a.panel:getUIByName("ListView_show")a:addChild(a.panel)end _B(_M,"initList",4973,"resetItem"
,604,"createInstance",239,"setData",1389,"dispose",2)end)_R("game/modules/strengthenPower/funcOpen/FuncOpenProxy",function(
...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951)function ctor(a)super.ctor(a)a.limitBtnCheckFuns={}a.limitBtnCheckFuns[g.
openSwitchConst.NODE_68]=function()return not g.mainData.userdata.spirit_close end a.limitBtnCheckFuns[g.openSwitchConst.
NODE_69]=function()return not g.mainData.userdata.spirit_close end end function getOpenFuncList(a)local b=g.databaseManager.
openSwitchReader:getAllIds()local c={}for d,e in ipairs(b)do local f=g.databaseManager.openSwitchReader:getRowById(e)if f[
"is_open"]==1 then local h=g.databaseManager.currentConfigReader:getShowEarly()local i=g.mainData.userdata.level+h>=(f[
"require_lv"]or 0)if a:checkBtnShowByBtnData(f["id"])and i then f.isShowBtn=false f.isOpen=g.mainData.openSwitchData:
isAlreadyOpen(f["id"])table.insert(c,f)end end end a:sortByGet(c)if c[1]then c[1].isShowBtn=true end return c end _B(_M,
"checkBtnShowByBtnData",2777,"sortByGet",6287)end)
