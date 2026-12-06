local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RT=_P.rt local _RU=_P.ru
_R("game/game_TM/modules_TM/hunshiAltar/HunshiAltarPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HunshiAltarTechItem=_RT"hunshiAltar.hunshiTech.item.HunshiAltarTechItem"
ResourcesFreeCombineUI=_RT"uiModule.ResourcesFreeCombineUI"
TabButtonList=_RU"TabButtonList"
_B(_M,"ctor",1762)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hunshi_altar_main_tm")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a.panel)
a.Label_hunshi_trade=a.panel:getUIByName("Label_hunshi_trade")
a.Label_hunshi_keji=a.panel:getUIByName("Label_hunshi_keji")
a.Image_trade_red=a.panel:getUIByName("Image_trade_red")
a.Image_keji_red=a.panel:getUIByName("Image_keji_red")
a.Button_hunshi_keji=a.panel:getUIByName("Button_hunshi_keji")
a.Panel_altar_content=a.panel:getUIByName("Panel_altar_content")
a.Panel_tech_content=a.panel:getUIByName("Panel_tech_content")
a.tabButtons=TabButtonList:new()
local b={}
b[a.Button_hunshi_keji]=function()a:tabsHandler(1)end
local c={}
c[a.Button_hunshi_keji]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
a.tabButtons:setTouchBeginSoundMap(c)
a.hunshiAltarTechItem=HunshiAltarTechItem:new()
a.Panel_tech_content:addChild(a.hunshiAltarTechItem)
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xdf,0xbf,0xa6),nil,ccc3(0x59,0x26,0x0c),nil)
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.Button_hunshi_keji)
a:tabsHandler(1)
a.hunshiAltarTechItem:setRedResetFun(function()a:setTechRed()end)
a:setTechRed()
a:_initResources()
end
function tabsHandler(a,b)
a.Panel_tech_content:setVisible(true)
a.Label_hunshi_keji:setColor(ccc3(0x59,0x26,0x0c))
if g.mainData_TM.configData:getConfig("hunshiTechRed")then
g.mainData_TM.configData:setConfig("hunshiTechRed",false)
end
a:setTechRed()
end
function setTradeRed(a)
local b=g.mainData_TM.legionCrossServerData:checkCanGetBuildBox()
local c=g.mainData_TM.legionCrossServerData:checkHunshiAltarRp()
a.Image_trade_red:setVisible(b or c)
end
function setTechRed(a)
local b=g.mainData_TM.hunshiTechData:getTechRedPoint()
a.Image_keji_red:setVisible(b)
end
_B(_M,"createEventTable",2599,"createTabSound",1920)
function _initResources(a)
a._resourcesUI=ResourcesFreeCombineUI:new()
a:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.CROSSTECH_COIN})
end
function dispose(a)
a.hunshiAltarTechItem:dispose()
if a._resourcesUI then
a._resourcesUI:dispose()
end
super.dispose(a)
end
_BT(_M,"getName",433) end)
_R("game/game_TM/modules_TM/hunshiAltar/hunshiTech/HunshiTechProxy",function(...) module(...,_SC"BaseProxy_TM",_PS)
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
_ins=nil
_B(_M,"ins",951,"ctor",223,"essentialData",2)
function sendUpgrade(a,b,c)
g.network:sendMsg(
g.netConst_TM.CS_SOULTECH_LEVELUP,
function(d,e)
local f=b.curLevel
local h=d.level
local i=b.curExp
b.curLevel=d.level
b.curExp=d.curExp
b.sub=d.sub
for j,k in pairs(b.sub)do
g.costManager_TM:spend(k)
end
sendNotification(g.noteConst_TM.HUNSHI_TECH_REFRESH)
g.mainData_TM.hunshiTechData:setCalculateFlag()
local l={}
local m=h>f
if m then
l=a:getAttrListByLevel(b,tonumber(b.curLevel))
end
c(l,not m,d.curExp-i)
g.mainData_TM.hunshiTechData:updateRedState()
end,
{b.id}
)
end
function getCurCostNum(a)
local b=g.databaseManager_TM.currentConfigReader:getRowById(1)
local c=b.technology_item
local d,e=g.spendManager_TM:checkIsEnoughByInfo(c[1][1],0,false)
return e
end
_B(_M,"getAttrListByLevel",2051,"getStarChangeListData",8291,"getMaxStarChangeListData",7157) _BT(_M,"getAttrValue",4230)
_BT(_M,"getUnLockListData",7516) end)
_R("game/game_TM/modules_TM/hunshiAltar/hunshiTech/item/HunshiAltarTechItem",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HunshiTechProxy=_RT"hunshiAltar.hunshiTech.HunshiTechProxy"
HunshiAltarTechListItem=_RT"hunshiAltar.hunshiTech.item.HunshiAltarTechListItem"
_BT(_M,"addNoter",3459)
function removeNoter(a)
if hasNotification(g.noteConst_TM.HUNSHI_TECH_REFRESH,a)then
removeNotification(g.noteConst.HUNSHI_TECH_REFRESH,a)
end
if hasNotification(g.noteConst_TM.HUNSHI_TECH_GO,a)then
removeNotification(g.noteConst_TM.HUNSHI_TECH_GO,a)
end
end
_B(_M,"ctor",2549)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hunshi_technology_tm")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_show,HunshiAltarTechListItem,2400,5,1,730,0)
a._listViewAdapter:resetData({1})
end
_B(_M,"onButtonGo",2494,"initData",2,"setRedResetFun",584)
function regRedFunc(a)
if a.redFun then
a.redFun()
end
end
_B(_M,"dispose",2809)
function createEventTable(a)
local b={}
b["Button_explain"]=function(...)g.moduleManager.open(g.panelNameConst_TM.introductionPanel,160)end
return b
end
_B(_M,"createTabSound",1940,"createInstance",239) end)
_R("game/game_TM/modules_TM/hunshiAltar/hunshiTech/item/HunshiAltarTechListItem",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HunshiTechProxy=_RT"hunshiAltar.hunshiTech.HunshiTechProxy"
HunshiTechCell=_RT"hunshiAltar.hunshiTech.cell.HunshiTechCell"
_B(_M,"ctor",1758)
_BT(_M,"addNoter",1440,"removeNoter",2826)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hunshi_technology_cell_tm")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
local b=a.panel:getContentSize()
a:setSize(b)
a:initData()
a:initPanel()
end
_B(_M,"initData",2)
function initPanel(a)a:refreshItems()a:refreshLines()end
_BT(_M,"refreshItems",7293,"refreshLines",6680)
_B(_M,"setRedResetFun",584,"dispose",4750,"createInstance",239) end)
_R("game/game_TM/modules_TM/hunshiAltar/hunshiTech/panel/HunshiTechUpgradePanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HunshiTechProxy=_RT"hunshiAltar.hunshiTech.HunshiTechProxy"
ArmSucessEffectUtil=_RT"arm.ArmSucessEffectUtil"
HunshiTechOpenCell=_RT"hunshiAltar.hunshiTech.cell.HunshiTechOpenCell"
BaseAttrItem=_RT"hunshiAltar.hunshiTech.item.BaseAttrItem"
GiftAttrItem=_RT"hunshiAltar.hunshiTech.item.GiftAttrItem"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
_BT(_M,"getName",434,"addNoter",5150,"removeNoter",6150)
_B(_M,"ctor",3633,"dataReady",2357,"loadRes",2,"removeRes",2,"_initLayout",6776)
function createTabEvent(a)
local b={}
b["Button_upgrade"]=function()
if a.techDto:isUpgradeMaxLv()then
return
end
if not g.mainData_TM.hunshiTechData:isUnLockUpgrade(a.techDto)then
g.alertSuspend:showAlert(lang("translate_4087"))
return
end
local b=a._proxy:getCurCostNum()
if b==0 then
g.alertSuspend:showAlert(lang("translate_1595"))
return
end
local c=function(b,c,d)
a:playLvUpEffect(1,b,c,d)
end
a._proxy:sendUpgrade(a.techDto,c)
end
b["Button_confirm"]=function()
a:close()
end
b["Button_add1"]=function()
local a=g.databaseManager_TM.currentConfigReader:getRowById(1)
local b=a.technology_item
g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="res",data=b[1][1]})
end
return b
end
function createTabSound(a)
local b={}
b["Button_upgrade"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"initPanel",7047,"refreshPanel",2363,"updateInfo",3429)
_BT(_M,"updatePanel",7672)
_B(_M,"isMaxLevel",4590,"updateLockUpgrade",1631,"updateUnLockUpgrade",1630,"updateProgress",5049)
function updateItem(a)
local b=g.databaseManager_TM.currentConfigReader:getRowById(1)
local c=b.technology_item
local d,e=g.spendManager_TM:checkIsEnoughByInfo(c[1][1],0,false)
if a.icon1 then
a.icon1:removeFromParentAndCleanup(true)
a.icon1=nil
end
a.icon1=g.priceIconFactory_TM:createIconById(c[1][1],c[1][2],e,g.priceTypeConst.TYPE_7,true,g.priceTypeConst.TIPS_TYPE_CLICK)
a.icon1:setPosition(ccp(-a.Panel_item1:getSize().width/2,-a.Panel_item1:getSize().height/2))
a.Panel_item1:addChild(a.icon1)
if e<=0 then
a.Button_add1:setVisible(true)
a.Panel_grey_item1:setVisible(true)
else
a.Button_add1:setVisible(false)
a.Panel_grey_item1:setVisible(false)
end
a.Button_add2:setVisible(false)
a.Panel_grey_item2:setVisible(false)
end
_B(_M,"updateListView",7247,"removeNode",1296,"pushBackItem",2459,"refreshOpenList",6050,"regBagDataChange",1783,"playLvUpEffect",8354,"dispose",5370) end)
_R("game/game_TM/modules_TM/hunshiAltar/item/HunshiAltarTreasuryItem",function()return function(...)
module(...,seeall("ui.BaseUI"),package.seeall)HunshiAltarTreasuryCell=require("game.modules.hunshiAltar.cell.HunshiAltarTreasuryCell")
ListViewWithBaseCellAdapter=require("ui.ListViewWithBaseCellAdapter")HunshiAltarProxy=require("game.modules.hunshiAltar.HunshiAltarProxy")
function ctor(self)super.ctor(self)self.proxy=HunshiAltarProxy:ins()local cbFun=function(ret)self:initLayout()
self:initData()end self.proxy:getTreasuryInfo(cbFun)self:addNoter()end
function addNoter(self)regNotification("HunshiAltarTreasuryItem",self.resetListData,self)g.mainData.legionCrossServerData:bindSetter("box_progress",self.resetListData,self)
end function removeNoter(self)removeNotification("HunshiAltarTreasuryItem",self)g.mainData.legionCrossServerData:unbindSetter("box_progress",self)
end function setRedResetFun(self,func)self.redFunc=func end
function initLayout(self)self.panel=g.baseJsonUI:new("UI_hunshi_altar_treasury_content")self:addChild(self.panel)
self.ListView_task_show=self.panel:getUIByName("ListView_task_show")self.Label_des_1=self.panel:getUIByName("ListView_task_show")
for i=1,4 do self["Label_des_"..i]=self.panel:getUIByName("Label_des_"..i)self["Image_des"..i]=self.panel:getUIByName("Image_des"..i)
end self._listViewAdapter=ListViewWithBaseCellAdapter:new()self._listViewAdapter:regUI(self.ListView_task_show,HunshiAltarTreasuryCell,127,5,1,635,0)
end function initData(self)self.dbConfigData=g.databaseManager.hunshiAltarTreasuryReader:getRowById(1)if self.dbConfigData then
for i=1,4 do self["Label_des_"..i]:setText(self.dbConfigData["des"..i])self["Image_des"..i]:setVisible(self.dbConfigData["des"..i]~="")
end else for i=1,4 do self["Label_des_"..i]:setText("")self["Image_des"..i]:setVisible(false)end end self:resetListData()
end function resetListData(self)local ids=g.databaseManager.hunshiAltarTreasuryReader:getAllIds()local listDatas={}
for k,v in ipairs(ids)do local row=g.databaseManager.hunshiAltarTreasuryReader:getRowById(v)if row then
local data={}data["rewardInfo"]=g.mainData.hunshiTreasuryData:getTreasuryInfo().rewardInfo[tostring(v)]
data["rank"]=tonumber(g.mainData.hunshiTreasuryData:getTreasuryInfo().rank)data["db"]=row listDatas[#listDatas+1]=data
end end self:sortByPriority(listDatas)self._listViewAdapter:resetData(listDatas)end
function sortByPriority(self,list)local isGet=function(targetData)if targetData["rewardInfo"]then return#targetData["rewardInfo"]>=targetData.db["people_num"]
else return false end end table.sort(list,function(target1,target2)local isGet1,isGet2=isGet(target1),isGet(target2)
if isGet1~=isGet2 then if isGet2 then return true end if isGet1 then return false end end if target1 .db["id"]~=target2 .db["id"]then
return target1 .db["id"]<target2 .db["id"]end end)end
function dispose(self)self:removeNoter()self._listViewAdapter:dispose()end
function createInstance(options)return Layout:create()end
end end,true)
