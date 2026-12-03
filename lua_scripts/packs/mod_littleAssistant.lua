local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/littleAssistant/AssistantShopCommonQuickPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TabButtonList=_RU"TabButtonList"
PageNavigator=_RU"PageNavigatorUI"
ShopCommonQuickChooseCell=_RM"shop.components.commonQuick.ShopCommonQuickChooseCell"
BagConsts=_RM"bag.BagConst.BagConsts"
ShopCommonQuickResultCostCell=_RM"shop.components.commonQuick.ShopCommonQuickResultCostCell"
_B(_M,"ctor",5288,"_init",4246)
function intButtonNameConfig(a)
a.buttonNameConfig={}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_GOLD]={lang("ui_239")}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_TOWER]={lang("ui_239"),lang("ui_179"),lang("ui_1154")}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_ARENA]={lang("ui_769")}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_CLAN]={}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_RENOWN]={}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_HONOUR]={}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_SOLO]={}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_CROSSBATTLE]={}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_GOD]={}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_HERO_LEGEND]={lang("ui_1081"),lang("ui_2358"),lang("ui_2940")}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_CLASSICSWAR]={}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_DEVILCOPY]={}
a.buttonNameConfig[g.shopConst.SHOP_TYPE_NATIONALWAR]={}
end
function initGetItemsFunMap(a)
a.getItemsFunMap={}
a.getItemsFunMap[g.shopConst.SHOP_TYPE_GOLD]=function()return a._proxy:getItemsData()end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_TOWER]=function(b)
if b==1 then
return a._proxy:getGoodItemsByType(g.shopConst.GOODSITEM)
elseif b==2 then
return a._proxy:getGoodItemsByType(g.shopConst.PURPLEITEM)
elseif b==3 then
return a._proxy:getGoodItemsByType(g.shopConst.ORANGEITEM)
end
end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_ARENA]=function()return a._proxy:getItemsData()end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_CLAN]=function()return a._proxy:getItemsData()end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_RENOWN]=function()return a._proxy:getItemsData()end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_HONOUR]=function()return a._proxy:getItemsData()end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_SOLO]=function()return a._proxy:getItemsData()end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_CROSSBATTLE]=function()return a._proxy:getItemsData()end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_GOD]=function()return a._proxy:getItemsData()end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_HERO_LEGEND]=function(b)
if b==1 then
return a._proxy:getGoodItemsByType(g.shopConst.PURPLEITEM)
elseif b==2 then
return a._proxy:getGoodItemsByType(g.shopConst.ORANGEITEM)
elseif b==3 then
return a._proxy:getGoodItemsByType(g.shopConst.REDITEM)
end
end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_CLASSICSWAR]=function()return a._proxy:getQuikShopItems()end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_DEVILCOPY]=function()return a._proxy:getItemsData()end
a.getItemsFunMap[g.shopConst.SHOP_TYPE_NATIONALWAR]=function()return a._proxy:getItemsData()end
end
function _initlayout(a)
a.panel=g.baseJsonUI:new("UI_Shop_common_shortcutBuy_choose")
a.bt_tag1=a.panel:getUIByName("Button_tag1")
a.bt_tag2=a.panel:getUIByName("Button_tag2")
a.bt_tag3=a.panel:getUIByName("Button_tag3")
a.listview=a.panel:getUIByName("ListView_show")
a.lb_cost=a.panel:getUIByName("Label_costNum")
a.img_bg=a.panel:getUIByName("Image_bg3")
a.listView_price=a.panel:getUIByName("ListView_price")
a:setOutSideClose(true)
a:addWidget(a.panel)
a.bt_buy=a.panel:getUIByName("Button_buy")
a.bt_buy:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.bt_buy:setTitleText(lang("friend_18"))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setButtonNames()
end
_B(_M,"setButtonNames",5745,"checkBagIsFull",7708,"_initListView",4843,"_initNavigator",6413,"cellCreater",5719,"onCellNumChange",186,"updateListViewPrice",7864,"_setTagButtons",7443,"onBtnCallback",6670,"isItemsCostGold",5906,"createTabEvent",5219,"createTabSound",3608,"add500",4902,"reduce500",6577)
function quickBuy(a)
if(a._callback)then
a._callback()
end
a:close()
end
_B(_M,"resetCommonQuickPanel",211,"dispose",2551)
function getName(a)return g.panelNameConst.assistantShopCommonQuickPanel end end)
_R("game/modules/littleAssistant/AssistantShopQuickPanel",function(...) module(...,_SM"shop.components.quick.ShopQuickPanel",_PS)
function ctor(a,b,c)
super.super.ctor(a,b,c)
local d=c.resConfig
a.switch=d.switch
a.cb=d.cb
a.costGold=d.costGold
a._isSelect1=a.switch[1]
a._isSelect2=a.switch[3]
a._isSelect3=a.switch[2]
a._shopType=c.type
a._proxy=c.proxy
a._consumeList=c.consume
a:_init()
end
function _initlayout(a)
a.panel=g.baseJsonUI:new("UI_Shop_shortcutBuy_choose")
a.bt_tag1=a.panel:getUIByName("Button_tag1")
a.bt_tag2=a.panel:getUIByName("Button_tag2")
a.bt_tag3=a.panel:getUIByName("Button_tag3")
a.listview=a.panel:getUIByName("ListView_show")
a.img_select1=a.panel:getUIByName("Image_select1")
a.img_select2=a.panel:getUIByName("Image_select2")
a.img_select3=a.panel:getUIByName("Image_select3")
a.resImg1=a.panel:getUIByName("Image_resourceIcon")
a.resImg2=a.panel:getUIByName("Image_resourceIcon2")
a.lb_cost=a.panel:getUIByName("Label_costNum")
a.img_bg=a.panel:getUIByName("Image_bg3")
a.lb_resourceName1=a.panel:getUIByName("Label_resourceName")
a.lb_resourceName2=a.panel:getUIByName("Label_resourceName2")
a:setOutSideClose(true)
a:addWidget(a.panel)
a.bt_buy=a.panel:getUIByName("Button_buy")
a.bt_buy:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.bt_buy:setTitleText(lang("friend_18"))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.img_select1:setVisible(a._isSelect1)
a.img_select2:setVisible(a._isSelect2)
a.img_select3:setVisible(a._isSelect3)
a.img_bg:setVisible(a._isSelect3)
a:setButtonNames()
for b,c in ipairs(a._consumeList)do
local d=g.priceIconFactory:getPriceNameByTypeAndID(c)
a[string.format("lb_resourceName%d",b)]:setText(d)
a[string.format("resImg%d",b)]:loadTexture(g.priceIconFactory:getPriceIconPath(c,6))
end
a.selectBg2=a.panel:getUIByName("Image_selectBg2")
a.goldPanel=a.panel:getUIByName("Panel_pos3")
local e,f=a.selectBg2:getPosition()
if#a._consumeList==1 then
a.selectBg2:setVisible(false)
a.goldPanel:setPosition(ccp(e,f))
end
end
function _initNavigator(a)
a._pageNavigator=PageNavigator:new()
a._pageNavigator:regUI(nil,nil,nil,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)
local b=g.databaseManager.currentConfigReader:getShopDefaultNum()
local c=g.mainData.userdata.gold
a._pageNavigator:regPageInfo(c,1)
a._pageNavigator:setCurrentPage(a.costGold)
a.lb_cost:setText(a._pageNavigator:getCurrentPage())
end
_B(_M,"quickBuy",143)
function dispose(a)
if not(a._isSelect1 or a._isSelect2 or a._isSelect3)then
g.alertSuspend:showAlert(lang("translate_1626"))
end
if a.cb then
a.cb({
gold=a._pageNavigator:getCurrentPage(),
useRes={a._isSelect1,a._isSelect3,a._isSelect2},
})
end
super.dispose(a)
a.panel=nil
a._isSelect1=nil
a._isSelect2=nil
a._isSelect3=nil
end
function getName(a)return g.panelNameConst.assistantShopQuickPanel end end)
_R("game/modules/littleAssistant/LittleAssistantConst",function(...) module(...,const)
PAGE_TYPE_1=1
PAGE_TYPE_2=2
PAGE_TYPE_3=3
PAGE_TYPE_4=4
PAGE_TYPE_5=5
PAGE_TYPE_6=6
PAGE_TYPE_7=7
PAGE_TYPE_8=8
PAGE_TYPE_9=9
PAGE_TYPE_10=10
PAGE_TYPE_11=11
PAGE_TYPE_12=12
pageItems={}
pageItems[PAGE_TYPE_2]="game.modules.littleAssistant.littleAssistantFuben.FubenPageItem"
pageItems[PAGE_TYPE_3]="game.modules.littleAssistant.component.JiaofeiPageItem"
pageItems[PAGE_TYPE_5]="game.modules.littleAssistant.littleAssistantDota.LittleAssistantDota"
pageItems[PAGE_TYPE_8]="game.modules.littleAssistant.littleAssistantGodArm.LittleAssistantGodArm"
pageItems[PAGE_TYPE_11]="game.modules.littleAssistant.devilCopy.LittleAssistantDevilCopyItem"
pageItems[PAGE_TYPE_12]="game.modules.littleAssistant.littleAssistantArena.ArenaPageItem"
pageItems[PAGE_TYPE_7]="game.modules.littleAssistant.littleAssistantPassCity.PassCityPageItem"
PAGE_ITEM_1="game.modules.littleAssistant.component.FubenPageItem"
PAGE_ITEM_2="game.modules.littleAssistant.component.JiaofeiPageItem"
PAGE_ITEM_3=""
PAGE_ITEM_4=""
PAGE_ITEM_5="game.modules.littleAssistant.littleAssistantDota.LittleAssistantDota"
PAGE_ITEM_6=""
PAGE_ITEM_7=""
PAGE_ITEM_8="game.modules.littleAssistant.littleAssistantGodArm.LittleAssistantGodArm"
PAGE_ITEM_9=""
PAGE_ITEM_10=""
PAGE_ITEM_11="game.modules.littleAssistant.component.ShangdianPageItem"
DAILY_COPY=1
NORMAL_COPY=2
ELITE_COPY=3
STATUE_COPY=4
DARK_GOLD_COPY=5
JOINT_SKILL_COPY=6
PILL_COPY=7
DISCOVER=8
DISCOVER_ELITE=9
EVENT_DOTA_CHANGE="event_dota_change"
EVENT_GOD_ARM_CHANGE="event_god_arm_change"
ItemNames={}
ItemNames[1]=lang("ui_3821")
ItemNames[2]=lang("ui_3819")
ItemNames[3]=lang("ui_610")
ItemNames[4]=lang("ui_2844")
ItemNames[5]=lang("ui_3809")
ItemNames[6]=lang("ui_1820")
ItemNames[7]=lang("ui_3824")
ItemNames[8]=lang("ui_2941")
ItemNames[9]=lang("translate_3376")
ItemNames[10]=lang("ui_3802")
ItemNames[11]=lang("ui_3804")
ItemNames[12]=lang("ui_3805")
ItemNames[13]=lang("ui_3806")
ItemNames[14]=lang("ui_3807")
ItemNames[15]=lang("ui_3808")
ItemNames[16]=lang("ui_3061")
ItemNames[17]=lang("ui_3813")
ItemNames[18]=lang("ui_3810")
ItemNames[19]=lang("ui_1148")
ItemNames[20]=lang("ui_2825")
ItemNames[21]=lang("translate_3407")
ItemNames[22]=lang("ui_1112")
ItemNames[23]=lang("ui_3270") end)
_R("game/modules/littleAssistant/LittleAssistantLogPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
LittleAssistantProxy=_RM"littleAssistant.LittleAssistantProxy"
LittleAssistantLogCell=_RM"littleAssistant.component.LittleAssistantLogCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=LittleAssistantProxy:ins()
a.data=c
a:initLayout()
end
function getName(a)return g.panelNameConst.littleAssistantLogPanel end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_little_assistant_log")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_reward")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setTouchEnabled(true)
a:setOutSideClose(true)
a.listViewAdapter=ListViewWithBaseCellAdapter:new()
a.listViewAdapter:regUI(a.listView,LittleAssistantLogCell,170,0,1,640,0)
data=a.data
a.listViewAdapter:resetData(data)
end
function createEventTable(a)
local b={}
b["Button_tab2"]=function()a:close()end
return b
end
function createTabSound(a)
local b={}
b["Button_tab2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"dispose",224) end)
_R("game/modules/littleAssistant/LittleAssistantPageBaseItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",223,"createInstance",239,"backItem",2,"hideItem",2,"dispose",224) end)
_R("game/modules/littleAssistant/LittleAssistantPageBaseProxy",function(...) module(...,_SC"BaseProxy",_PS)
function run(a,b)b()end
_B(_M,"checkRun",102) end)
_R("game/modules/littleAssistant/LittleAssistantPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
LittleAssistantConst=_RM"littleAssistant.LittleAssistantConst"
LittleAssistantProxy=_RM"littleAssistant.LittleAssistantProxy"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LittleAssistantTabCell=_RM"littleAssistant.LittleAssistantTabCell"
DevilCopyProxy=_RM("devilCopy.DevilCopyProxy"):ins()
function getName(a)return g.panelNameConst.littleAssistantPanel end
function dispose(a)
a:removeNoter()
for b,c in pairs(a.items)do
if c.dispose then
c:dispose()
end
end
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a,b,c)
a.page=c or 1
a.proxy=LittleAssistantProxy:ins()
a.items={}
a.pages={}
a.proxy:checkDataAvialable(function()a:dataReady()end)
end
function dataReady(a)
a:initLayout()
a:initResouceUI()
a:initList()
a:addNoter()
a:selectedIndex(a.page)
a:setItem(a.page)
a:panelReady()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_little_assistant_main")
a:addWidget(a._panel)
a._listViewButtons=a._panel:getUIByName("ListView_title")
a.panelPages=a._panel:getUIByName("Panel_1")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
end
function initResouceUI(a)
a._resourcesUI=ResourcesFreeCombineUI:new()
a._panel:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.EXECUTION,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,},nil,true)
end
function initList(a,b)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._listViewButtons,LittleAssistantTabCell,147,0,1,147,0)
a.openBtns=a.proxy:getAssistantBtnList()
a._listViewAdapter:resetData(a.openBtns)
end
_B(_M,"selectedIndex",932)
function createEventTable(a)
local b={}
b["Button_close"]=function()a:close()end
b["Button_log"]=function()a:log()end
b["Button_zhixing"]=function()a:run()end
b["Button_quanbuzhixing"]=function()a:runAll()end
b["Button_shuoming"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,1)end
return b
end
function createTabSound(a)
local b={}
b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_log"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhixing"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_quanbuzhixing"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_shuoming"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function log(a)
local b=function(a)
g.moduleManager.open(g.panelNameConst.littleAssistantLogPanel,a)
end
a.proxy:getLog(b)
end
function check0AmWait(a,b)
local c=g.timeManager:getServerTime()
local d=g.timeUtil:getToday0AmTimeStamp(c)+g.config.startSecondPerDay
if c-d<60 then
if not b then
g.alertSuspend:showAlert(lang("translate_3420"))
end
return true
end
return false
end
function run(a)
if a:check0AmWait()then
return
end
local b=function()
for b,c in pairs(a.items)do
c:onActionDone()
end
end
g.littleAssistantManager:runById(a.page,b)
end
function runAll(a)
if a:check0AmWait()then
return
end
local b=function()
for b,c in pairs(a.items)do
c:onActionDone()
end
end
local c={}
for d,e in ipairs(a.openBtns)do
table.insert(c,e.id)
end
if g.littleAssistantManager:checkAllRun(c)then
g.moduleManager.open(g.panelNameConst.littleAssistantSweepPanel)
g.littleAssistantManager:runAll(c,b)
end
end
function fixedTimeRefreshView(a)
for b,c in pairs(a.items)do
c:onActionDone()
end
end
function addNoter(a)regNotification(g.noteConst.ASSISTANT_REFRESH_ITEM,a.refreshItem,a)end
function removeNoter(a)removeNotification(g.noteConst.ASSISTANT_REFRESH_ITEM,a)end
function refreshItem(a,b)
local c=b.data["id"]
if a.pages[a.page]then
a.pages[a.page]:setVisible(false)
end
a:setItem(c)
end
function setItem(a,b)
a.page=b
if a.pages[b]then
a.curAssistant=a.items[b]
a.pages[b]:setVisible(true)
if a.curAssistant.backItem then
a.curAssistant:backItem()
end
else
local c=a.proxy:getCurAssistantById(b)
if not c then
g.alertSuspend:showAlert(lang("activity_11"))
return
end
local d=g.baseJsonUI:new("UI_little_assistant_listview")
a.panelPages:addChild(d)
a.curAssistant=c:new(b,{parent=a})
d:getUIByName("ListView"):pushBackCustomItem(a.curAssistant)
a.pages[b]=d
a.items[b]=a.curAssistant
end
end
function oldrun(a)
local b=function()
for b,c in pairs(a.items)do
c:onActionDone()
end
end
local c=a.items[a.page].params
a.proxy:runPage(a.page,c,b)
end end)
_R("game/modules/littleAssistant/LittleAssistantProxy",function(...) module(...,_SC"BaseProxy",_PS)LittleAssistantConst=_RM"littleAssistant.LittleAssistantConst"ArenaShopProxy=_RM"shop.arenaShop.ArenaShopProxy"AwakeShopProxy=_RM"shop.awakeShop.AwakeShopProxy"ClanShopProxy=_RM"shop.clanShop.ClanShopProxy"ClassicsWarShopProxy=_RM"shop.classicsWarShop.ClassicsWarShopProxy"CrossBattleShopProxy=_RM"shop.crossBattleShop.CrossBattleShopProxy"ExchangeShopProxy=_RM"shop.exchangeShop.ExchangeShopProxy"GemShopProxy=_RM"shop.gemShop.GemShopProxy"GodAnimalShopProxy=_RM"shop.godAnimalShop.GodAnimalShopProxy"GodShopProxy=_RM"shop.godShop.GodShopProxy"GoldShopProxy=_RM"shop.goldShop.GoldShopProxy"HeroLegendShopProxy=_RM"shop.heroLegendShop.HeroLegendShopProxy"HonourShopProxy=_RM"shop.honourShop.HonourShopProxy"PetShopProxy=_RM"shop.petShop.PetShopProxy"RenownShopProxy=_RM"shop.renownShop.RenownShopProxy"SoloShopProxy=_RM"shop.soloShop.SoloShopProxy"SoulShopProxy=_RM"shop.soulShop.SoulShopProxy"TowerShopProxy=_RM"shop.towerShop.TowerShopProxy"UnifyWorldShopProxy=_RM"shop.unifyWorldShop.UnifyWorldShopProxy"WorldBossShopProxy=_RM"shop.worldBossShop.WorldBossProxy"BrochureShopProxy=_RM"brochure.shop.BrochureShopProxy"BingFuShopProxy=_RM"bingfu.shop.BingFuShopProxy"NationalWarShopProxy=_RM"nationalWar.shop.NationalWarShopProxy"ArenaProxy=_RM("arena.ArenaProxy"):ins()_ins=nil
_B(_M,"ins",951)
function toString(a)return"LittleAssistantProxy"end
function ctor(a)super.ctor(a)a:initRunPages()end
function checkDataAvialable(a,b)super.checkDataAvialable(a,function()if not ArenaProxy._mainData then ArenaProxy:checkDataAvialable(b)elseif b then b()end end)end
function essentialData(a)return{g.mainData.gameAssistantData,g.mainData.copyData}end
function getCurAssistantById(a,b)if LittleAssistantConst.pageItems[b]then return require(LittleAssistantConst.pageItems[b])end return nil end
function getAssistantBtnList(a)if a.btnList then return a.btnList end a.btnList={}local b=g.databaseManager.assistantReader:getAllIds()for c,d in ipairs(b)do local e=g.databaseManager.assistantReader:getRowById(d)if e.is_show and e.is_show~=0 then table.insert(a.btnList,e)end end a:sortByPriority(a.btnList)return a.btnList end
_B(_M,"sortByPriority",4126)
function getRewardTypeById(a,b)LuaAssert(a.btnList[b],"*****没有找到小助手id：*********"..b)return a.btnList[b]end
function getLog(a,b)g.network:sendMsg("assistant.getExeLog",function(a)if b then b(a)end end,nil,true)end
function initRunPages(a)a.pages={}a.pages[LittleAssistantConst.PAGE_TYPE_2]=a.runFuben a.pages[LittleAssistantConst.PAGE_TYPE_3]=a.runJiaofei a.pages[LittleAssistantConst.PAGE_TYPE_1]=function()end end
function runPage(a,b,c,d)g.littleAssistantManager:clearActions()local e=a.pages[b]if not e or not e(a,c)then return end g.moduleManager.open(g.panelNameConst.littleAssistantSweepPanel)g.littleAssistantManager:run(d)end
function runFuben(a,b,c,d)local e=true for f,h in ipairs(b)do if h.times and h.times>0 or h.open then e=false end end if e then if not d then g.alertSuspend:showAlert(lang"translate_3367")return end end local i={LittleAssistantConst.DAILY_COPY,LittleAssistantConst.NORMAL_COPY,LittleAssistantConst.ELITE_COPY,LittleAssistantConst.STATUE_COPY,LittleAssistantConst.DARK_GOLD_COPY,LittleAssistantConst.JOINT_SKILL_COPY,LittleAssistantConst.PILL_COPY}local j={1,4,5,6,7,3,2}local k={}local l={}for m=1,#j do table.insert(k,i[j[m]])table.insert(l,b[j[m]])end g.littleAssistantManager:mergeActionsAndParams(k,l)return true end
function runJiaofei(a,b,c,d)if not d then local e=true for f,h in ipairs(b)do if h.times and h.times>0 or h.open then e=false end end if e then g.alertSuspend:showAlert(lang"translate_3367")return end end local i={LittleAssistantConst.DISCOVER,LittleAssistantConst.DISCOVER_ELITE}local j={1,2}local k={}local l={}for m=1,#j do table.insert(k,i[j[m]])table.insert(l,b[j[m]])end g.littleAssistantManager:mergeActionsAndParams(k,l)return true end
function getShopProxyById(a,b)if b==g.shopConst.SHOP_TYPE_ARENA then return ArenaShopProxy:ins()elseif b==g.shopConst.SHOP_TYPE_SOUL then return SoulShopProxy:ins()elseif b==g.shopConst.SHOP_TYPE_TOWER then return TowerShopProxy:ins()elseif b==g.shopConst.SHOP_TYPE_GOLD then return GoldShopProxy:ins()elseif b==g.shopConst.SHOP_TYPE_CLAN then return ClanShopProxy:ins()elseif b==g.shopConst.SHOP_TYPE_WORLDBOSS then return WorldBossShopProxy:ins()elseif b==g.shopConst.SHOP_TYPE_AWAKE then return AwakeShopProxy:ins()elseif b==g.shopConst.SHOP_TYPE_PET then return PetShopProxy:ins()elseif b==g.shopConst.SHOP_TYPE_HONOUR then return HonourShopProxy:ins()elseif b==g.shopConst.SHOP_TYPE_RENOWN then return RenownShopProxy:ins()elseif b==g.shopConst.SHOP_TYPE_SOLO then return SoloShopProxy:ins()elseif b==g.shopConst.SHOP_TYPE_CROSSBATTLE then return CrossBattleShopProxy:ins()elseif b==g.shopConst.SHOP_TYPE_GOD then return GodShopProxy:ins()elseif b==g.shopConst.SHOP_TYPE_GOD_ANIMAL then return GodAnimalShopProxy:ins()elseif b==g.shopConst.SHOP_TYPE_BROCHURE then return BrochureShopProxy:ins()elseif b==g.shopConst.SHOP_TYPE_BINGFU then return BingFuShopProxy:ins()elseif b==g.shopConst.SHOP_TYPE_GEM then return GemShopProxy:ins()elseif b==g.shopConst.SHOP_TYPE_CLASSICSWAR then return ClassicsWarShopProxy:ins()elseif b==g.shopConst.SHOP_TYPE_EXCHANGE then return ExchangeShopProxy:ins()elseif b==g.shopConst.SHOP_TYPE_HERO_LEGEND then return HeroLegendShopProxy:ins()elseif b==g.shopConst.SHOP_TYPE_NATIONALWAR then return NationalWarShopProxy:ins()elseif b==g.shopConst.SHOP_TYPE_UNIFYWORLD then return UnifyWorldShopProxy:ins()else return nil end end
function getShopDataById(a,b)if b==g.shopConst.SHOP_TYPE_ARENA then return g.mainData.shopArenaData elseif b==g.shopConst.SHOP_TYPE_SOUL then return g.mainData.shopSoulData elseif b==g.shopConst.SHOP_TYPE_TOWER then return g.mainData.shopTowerData elseif b==g.shopConst.SHOP_TYPE_GOLD then return g.mainData.shopGoldData elseif b==g.shopConst.SHOP_TYPE_CLAN then return g.mainData.shopClanData elseif b==g.shopConst.SHOP_TYPE_WORLDBOSS then return g.mainData.shopWorldBossData elseif b==g.shopConst.SHOP_TYPE_AWAKE then return g.mainData.shopAwakeData elseif b==g.shopConst.SHOP_TYPE_PET then return g.mainData.shopPetData elseif b==g.shopConst.SHOP_TYPE_HONOUR then return g.mainData.shopHonourData elseif b==g.shopConst.SHOP_TYPE_RENOWN then return g.mainData.shopRenownData elseif b==g.shopConst.SHOP_TYPE_SOLO then return g.mainData.shopSoloData elseif b==g.shopConst.SHOP_TYPE_CROSSBATTLE then return g.mainData.shopCrossBattleData elseif b==g.shopConst.SHOP_TYPE_GOD then return g.mainData.shopGodData elseif b==g.shopConst.SHOP_TYPE_GOD_ANIMAL then return g.mainData.shopGodAnimalData elseif b==g.shopConst.SHOP_TYPE_BROCHURE then return g.mainData.shopBrochureData elseif b==g.shopConst.SHOP_TYPE_BINGFU then return g.mainData.shopBingFuData elseif b==g.shopConst.SHOP_TYPE_GEM then return g.mainData.shopGemData elseif b==g.shopConst.SHOP_TYPE_CLASSICSWAR then return g.mainData.classicsWarShopData elseif b==g.shopConst.SHOP_TYPE_EXCHANGE then return g.mainData.shopExchangeData elseif b==g.shopConst.SHOP_TYPE_HERO_LEGEND then return g.mainData.shopHeroLegendData elseif b==g.shopConst.SHOP_TYPE_NATIONALWAR then return g.mainData.shopNationalWarData elseif b==g.shopConst.SHOP_TYPE_UNIFYWORLD then return g.mainData.shopUnifyWorldData else return nil end end end)
_R("game/modules/littleAssistant/LittleAssistantSweepPanel",function()return function(...) module(...,_SU"BasePanel",_PS)TabButtonList=require"ui.TabButtonList"LittleAssistantConst=_RM"littleAssistant.LittleAssistantConst"LittleAssistantProxy=_RM"littleAssistant.LittleAssistantProxy"LittleAssistantSweepCell=_RM"littleAssistant.component.LittleAssistantSweepCell"
function getName(a)return g.panelNameConst.littleAssistantSweepPanel end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_little_assistant_mopup"a:addWidget(a.panel)a.listView=a.panel:getUIByName"ListView_reward"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a:setTouchEnabled(true)a:setOutSideClose(true)end
_B(_M,"createEventTable",2449)
function createTabSound(a)local b={}b.Button_tab2=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function dispose(a)removeNotification(g.noteConst.ASSISTANT_ACTION_OK,a)removeNotification(g.noteConst.NOTE_SHOP_QUICK_BUY_OK,a)removeNotification(g.noteConst.ASSISTANT_SHOP_COMMON_QUICK_BUY,a)super.dispose(a)end
function onActionOk(a,b)local c=b.data local d=LittleAssistantSweepCell:new()d:setData(c)a.listView:pushBackCustomItem(d)a.listView:jumpToPercentVertical(100)end
function onQuickShopOk(a,b)local c=b.data local d=LittleAssistantSweepCell:new()d:setDataShop(c)a.listView:pushBackCustomItem(d)a.listView:jumpToPercentVertical(100)end
function onQuickShopCommonOk(a,b)local c=b.data local d=LittleAssistantSweepCell:new()d:setDataShopCommon(c)a.listView:pushBackCustomItem(d)a.listView:jumpToPercentVertical(100)end
if not _patchedRecheck5LittleAssistSweepV1 then _patchedRecheck5LittleAssistSweepV1=true function ctor(a,b,c)super.ctor(a,b,c)a.proxy=LittleAssistantProxy:ins()a.cb=(type(c)=="function"and c)or(type(c)=="table"and type(c.cb)=="function"and c.cb)or nil a:initLayout()regNotification(g.noteConst.ASSISTANT_ACTION_OK,a.onActionOk,a)regNotification(g.noteConst.NOTE_SHOP_QUICK_BUY_OK,a.onQuickShopOk,a)regNotification(g.noteConst.ASSISTANT_SHOP_COMMON_QUICK_BUY,a.onQuickShopCommonOk,a)if type(a.cb)=="function"then a.cb()end end local c=onActionOk function onActionOk(a,b)if a._isDisposed or tolua.isnull(a)or not a.listView or tolua.isnull(a.listView)or not b then return end return c(a,b)end local d=onQuickShopOk function onQuickShopOk(a,b)if a._isDisposed or tolua.isnull(a)or not a.listView or tolua.isnull(a.listView)or not b then return end return d(a,b)end local e=onQuickShopCommonOk function onQuickShopCommonOk(a,b)if a._isDisposed or tolua.isnull(a)or not a.listView or tolua.isnull(a.listView)or not b then return end return e(a,b)end end end end,true)
_R("game/modules/littleAssistant/LittleAssistantTabCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1015)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_little_assistant_tab")
a:addChild(a.panel)
a.button_assistant=a.panel:getUIByName("Button_assistant")
a.img_lock=a.panel:getUIByName("Image_lock")
a.img_frame=a.panel:getUIByName("Image_frame")
a.img_lock:setVisible(false)
a.img_frame:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c)
super.setData(a,b,c)
if b["function_node_id"]then
if g.mainData.openSwitchData:isAlreadyOpen(b["function_node_id"])then
g.util:shader(a.icon,0)
else
g.util:shader(a.icon,1)
end
else
end
a.button_assistant:loadTextureNormal(g.resPathConst.Icon..b["icon2"])
a.button_assistant:loadTextureDisabled(g.resPathConst.Icon..b["icon"])
if b.is_show==1 then
g.util:shader(a.button_assistant,0)
else
g.util:shader(a.button_assistant,1)
end
end
function createTabEvent(a)
local b={}
b["Button_assistant"]=function()
if a.data.is_show~=1 then
g.alertSuspend:showAlert(lang("translate_2673"))
return
end
a:cellSelectedBySelf()
end
return b
end
function createTabSound(a)
local b={}
b["Button_assistant"]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
return b
end
function setSelected(a)
if a.isSelect then return end
a.isSelect=true
a.button_assistant:setBright(false)
a.img_frame:setVisible(true)
sendNotification(g.noteConst.ASSISTANT_REFRESH_ITEM,a.data)
end
function cancelSelected(a)
a.isSelect=false
a.img_frame:setVisible(false)
a.button_assistant:setBright(true)
end
_B(_M,"dispose",224) end)
_R("game/modules/littleAssistant/component/JiaofeiPageItem",function(...) module(...,_SM"littleAssistant.component.LittleAssistantPageItem",_PS)DiscoverProxy=_RM("discover.DiscoverProxy"):ins()
function ctor(a)a:initLayout()a:initData()a:refreshUI()end
_B(_M,"onActionDone",812)
function initData(a)a.discoverOpen=true a.useItem=false a.eliteFreeTimes=DiscoverProxy:getEliteAttackTimes()a.eliteSweepTimes=a.eliteFreeTimes a.eliteMaxTimes=a.eliteFreeTimes+DiscoverProxy:getCanBuyTimes()end
function refreshUI(a)a.labelNum:setText(a.eliteSweepTimes)a.btnOpen:setVisible(not a.discoverOpen)a.btnClose:setVisible(a.discoverOpen)a.btnOpen1:setVisible(not a.useItem)a.btnClose1:setVisible(a.useItem)if a.eliteSweepTimes>a.eliteFreeTimes then a.labelYuanbao:setText(DiscoverProxy:getCurrentBuyPrice(a.eliteSweepTimes-a.eliteFreeTimes))else a.labelYuanbao:setText(0)end a.params={{open=a.discoverOpen,useItem=a.useItem},{times=a.eliteSweepTimes}}end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_little_assistant_jiaofei"a:addChild(a.panel)a:setSize(a.panel:getSize())a.btnOpen=a.panel:getUIByName"Button_open"a.btnClose=a.panel:getUIByName"Button_close"a.imgOpen=a.panel:getUIByName"Image_open"a.btnOpen:setTouchEnabled(false)a.btnClose:setTouchEnabled(false)a.imgOpen:setTouchEnabled(true)a.btnOpen1=a.panel:getUIByName"Button_open_1"a.btnClose1=a.panel:getUIByName"Button_close_1"a.imgOpen1=a.panel:getUIByName"Image_open_1"a.btnOpen1:setTouchEnabled(false)a.btnClose1:setTouchEnabled(false)a.imgOpen1:setTouchEnabled(true)a.labelYuanbao=a.panel:getUIByName"Label_num_1"a.labelNum=a.panel:getUIByName"Label_ci"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())end
function createEventTable(a)local b={}b.Button_subtract_1=function()a:decNum()end b.Button_add_1=function()a:incNum()end b.Image_open=function()a.discoverOpen=not a.discoverOpen a:refreshUI()end b.Image_open_1=function()a.useItem=not a.useItem a:refreshUI()end return b end
function decNum(a)a.eliteSweepTimes=a.eliteSweepTimes-1 if a.eliteSweepTimes<0 then a.eliteSweepTimes=0 end a:refreshUI()end
function incNum(a)a.eliteSweepTimes=a.eliteSweepTimes+1 if a.eliteMaxTimes and a.eliteSweepTimes>a.eliteMaxTimes then a.eliteSweepTimes=a.eliteMaxTimes g.alertSuspend:showAlert(lang"translate_2078")end if a.eliteSweepTimes>99 then a.eliteSweepTimes=99 end a:refreshUI()end
function createTabSound(a)local b={}b.Button_subtract_1=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_add_1=g.soundConst.SOUND_UI_NORMAL_CLICK b.Image_open=g.soundConst.SOUND_UI_NORMAL_CLICK b.Image_open_1=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
_B(_M,"createInstance",239,"run",746) end)
_R("game/modules/littleAssistant/component/LittleAssistantLogCell",function(...) module(...,_SU"BaseListViewCell",_PS)
LittleAssistantConst=_RM"littleAssistant.LittleAssistantConst"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LittleAssistantSweepCellItem=_RM"littleAssistant.component.LittleAssistantSweepCellItem"
ShopCommonQuickResultCostCell=_RM"shop.components.commonQuick.ShopCommonQuickResultCostCell"
TemplateItem=_RS"item.TemplateItem"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_little_assistant_logcontent")
a:addChild(a.panel)
a:setSize(a.panel:getUIByName("Image_bg"):getSize())
a.labelTitle=a.panel:getUIByName("Label_title")
a.labelCishuTitle=a.panel:getUIByName("Label_tiaozhan")
a.labelCishu=a.panel:getUIByName("Label_cishu")
a.labelYuanbao=a.panel:getUIByName("Label_yuanbao")
a.labelTilidan=a.panel:getUIByName("Label_tilidan")
a.labelTili=a.panel:getUIByName("Label_tili")
a.listView=a.panel:getUIByName("ListView_show")
a.imgItemFrame=a.panel:getUIByName("Image_itemframe")
a.imgItemFrame:setVisible(false)
a.listViewAdapter=ListViewWithBaseCellAdapter:new()
a.listViewAdapter:regUI(a.listView,nil,90,0,1,90,0)
a.listViewAdapter:regCellCreater(a.cellCreater,a)
end
_B(_M,"cellCreater",4528)
function setData(a,b)
local c=b.va_log.reward or{}
a:setItem(c)
local d=LittleAssistantConst.ItemNames[b.type]
a.labelTitle:setText(d)
if b.va_log.num then
if b.type==22 then
a.labelCishuTitle:setText(lang("translate_3406"))
a.labelCishu:setText(string.format("%s/%s",b.va_log.num,#g.mainData.arenaData._configData.challenge_reward))
elseif b.type==5 then
a.labelCishuTitle:setText(lang("translate_3421"))
a.labelCishu:setText(b.va_log.num)
else
a.labelCishuTitle:setText(lang("ui_3816"))
a.labelCishu:setText(b.va_log.num)
end
end
a.labelYuanbao:setText(0)
a.labelTilidan:setText(0)
a.labelTili:setText(0)
if b.va_log.cost then
for e,f in ipairs(b.va_log.cost)do
if f[1]==14 then
a.labelTili:setText(f[3])
elseif f[1]==2 then
a.labelYuanbao:setText(f[3])
elseif f[1]==4 then
a.labelTilidan:setText(f[3])
end
end
end
end
function setItem(a,b)a.listViewAdapter:resetData(b)end
_B(_M,"setDataShop",8211,"setDataShopCommon",8238) end)
_R("game/modules/littleAssistant/component/LittleAssistantPageItem",function(...) module(...,_SU"BaseUI",_PS)
function ctor(a,b)a:initLayout()end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_little_assistant_fuben")
a:addChild(a.panel)
end
_B(_M,"createInstance",239)
function run(a,b,c)
if c then
c()
end
end end)
_R("game/modules/littleAssistant/component/LittleAssistantSweepCell",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LittleAssistantSweepCellItem=_RM"littleAssistant.component.LittleAssistantSweepCellItem"
ShopCommonQuickResultCostCell=_RM"shop.components.commonQuick.ShopCommonQuickResultCostCell"
TemplateItem=_RS"item.TemplateItem"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_little_assistant_mopuplog")
a:addChild(a.panel)
a:setSize(a.panel:getUIByName("Image_bg"):getSize())
a.imgBattleResult=a.panel:getUIByName("Image_fail")
a.imgBattleResult:setVisible(false)
a.labelTopRight=a.panel:getUIByName("Label_timedes")
a.labelTopRight:setText("")
a.labelTitle=a.panel:getUIByName("Label_title")
a.listView=a.panel:getUIByName("ListView_show")
a.panelXiaohao=a.panel:getUIByName("Panel_xiaohao")
a.imgItemFrame=a.panel:getUIByName("Image_itemframe")
a.imgItemFrame:setVisible(false)
a.labelBackPlayer=a.panel:getUIByName("Label_backplayer")
a.labelBackPlayer:setVisible(false)
a.listViewAdapter=ListViewWithBaseCellAdapter:new()
a.listViewAdapter:regUI(a.listView,nil,90,0,1,90,0)
a.listViewAdapter:regCellCreater(a.cellCreater,a)
end
_B(_M,"cellCreater",4528,"createInstance",239)
function setData(a,b)
local c=b.drop or{}
a:setItem(c)
a.labelTitle:setText(b.title)
if b.times then
a.labelTopRight:setText(string.format(lang("translate_3371"),b.times))
elseif b.timesInfo then
a.labelTopRight:setText(b.timesInfo)
end
if b.backPlayer==7 then
a.labelBackPlayer:setVisible(true)
local d=g.databaseManager.activityBackActivityReader:getRowById(7).clearing_interface_show
a.labelBackPlayer:setText(d)
elseif b.backPlayer then
a.labelBackPlayer:setVisible(true)
local e=g.databaseManager.activityBackActivityReader:getRowById(1).clearing_interface_show
a.labelBackPlayer:setText(e)
else
a.labelBackPlayer:setVisible(false)
end
end
function setItem(a,b)a.listViewAdapter:resetData(b)end
_B(_M,"setDataShop",8211,"setDataShopCommon",8238) end)
_A("game/modules/littleAssistant/component/LittleAssistantSweepCellItem","game/modules/activityFirework/ActivityFireworkRewardItemCell")
_R("game/modules/littleAssistant/component/ShangdianPageItem",function(...) module(...,_SM"littleAssistant.component.LittleAssistantPageItem",_PS)
ShopEnterProxy=_RM"shop.shopEnter.ShopEnterProxy"
ShangdianPageItemCell=_RM"littleAssistant.component.ShangdianPageItemCell"
LittleAssistantProxy=_RM"littleAssistant.LittleAssistantProxy"
function ctor(a,b)
a.selfAdd=true
a:initLayout(b)
ShopEnterProxy:ins():checkDataAvialable(function()
a:initData()
end)
end
_B(_M,"onActionDone",149)
function initData(a)
a.proxy=LittleAssistantProxy:ins()
local b=g.databaseManager.assistantConfigReader:getRowById(1)
local c=b.shop_order
a.items={}
for d,e in ipairs(c)do
local f=ShopEnterProxy:ins().limitBtnCheckFuns[e[1]]
local h=e[2]
if not f or f and f()then
local i=ShangdianPageItemCell:new(h)
i:setData({id=e[1],isCanQuick=true})
a.listView:pushBackCustomItem(i)
table.insert(a.items,i)
end
end
end
function initLayout(a,b)
a.panel=b.panel
a.panel:addChild(a)
a.listView=a.panel:getUIByName("ListView")
end
_B(_M,"createInstance",239)
function run(a,b)
g.moduleManager.open(g.panelNameConst.littleAssistantSweepPanel)
local c=0
local function d(b)
c=c+1
if a.items[c]then
a.items[c]:run(d)
elseif b then
b()
end
end
d(b)
end end)
_R("game/modules/littleAssistant/component/ShangdianPageItemCell",function(...) module(...,_SU"BaseUI",_PS)LittleAssistantProxy=_RM"littleAssistant.LittleAssistantProxy"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"LittleAssistantSweepCellItem=_RM"littleAssistant.component.LittleAssistantSweepCellItem"ShopCommonQuickResultCostCell=_RM"shop.components.commonQuick.ShopCommonQuickResultCostCell"
function ctor(a,b)super.ctor(a)a.proxy=LittleAssistantProxy:ins()a.type=b a:initLayout()end
function initLayout(a,b)if a.type==1 then a.panel=g.baseJsonUI:new"UI_little_assistant_shop_xiaohaoshangxian"a.imgGoldCost=a.panel:getUIByName"Image_xiaohao"a.lblGoldCost=a.panel:getUIByName"Label_xiaohao"elseif a.type==2 then a.panel=g.baseJsonUI:new"UI_little_assistant_shop_shuaxin"a.imgGoldCost=a.panel:getUIByName"Image_xiaohao"a.lblGoldCost=a.panel:getUIByName"Label_xiaohao"for c=1,3 do a["imgSelect"..c]=a.panel:getUIByName("Image_select_"..c)a["imgSelect"..c]:setTouchEnabled(true)a["imgGou"..c]=a.panel:getUIByName("Image_gou_"..c)end a.imgRes1=a.panel:getUIByName"Image_resourceicon"a.lblRes1=a.panel:getUIByName"Label_resourceicon"a.imgRes2=a.panel:getUIByName"Image_resourceicon_2"a.lblRes2=a.panel:getUIByName"Label_resourceicon_2"elseif a.type==3 then a.panel=g.baseJsonUI:new"UI_little_assistant_shop"end a:addChild(a.panel)a.labelTitle=a.panel:getUIByName"Label"a.btn1=a.panel:getUIByName"Button_open"a.btn2=a.panel:getUIByName"Button_close"a.imgOpen=a.panel:getUIByName"Image_open"a.btn1:setTouchEnabled(false)a.btn2:setTouchEnabled(false)a.imgOpen:setTouchEnabled(true)a.imgResBar=a.panel:getUIByName"Image"a.listView=a.panel:getUIByName"ListView"a.listViewAdapter=ListViewWithBaseCellAdapter:new()a.listViewAdapter:regUI(a.listView,nil,90,0,1,90,0)a.listViewAdapter:regCellCreater(a.cellCreater,a)a.panel:addEvent(a:createEventTab())a.panel:addTouchBeginSoundMap(a:createTabSound())a:setSize(a.panel:getSize())end
function setData(a,b)a.id=b.id local c=g.mainData.userdata.level>=g.databaseManager.currentConfigReader:getShopShortCutBuyLevel()or g.mainData.userdata.vip>=g.databaseManager.currentConfigReader:getShopShortCutBuyVip()a.isOpen=b.isCanQuick and c a.btn1:setVisible(a.isOpen)a.btn2:setVisible(not a.isOpen)a.shopData=a.proxy:getShopDataById(a.id)a.shopProxy=a.proxy:getShopProxyById(a.id)a.shopConfig=g.shopManager:findDBShopConfigById(a.id)a.ifRefresh=a.shopConfig.if_refresh==1 a.labelTitle:setText(a.shopConfig.name)if a.type==1 then a.costGold=a.shopProxy:getNormalAutoBuyGoldLimit()a.minCost=100 elseif a.type==2 then a.useRes1=true a.minCost=g.databaseManager.currentConfigReader:getShopLowerLimit()a.costGold=a.minCost local d=a.shopConfig.consume_res_id if next(d)then local e=g.priceIconFactory:getPriceNameByTypeAndID(d[1])a.lblRes1:setText(e)a.imgRes1:loadTexture(g.priceIconFactory:getPriceIconPath(d[1],6))if d[2]then local f=g.priceIconFactory:getPriceNameByTypeAndID(d[2])a.lblRes2:setText(f)a.imgRes2:loadTexture(g.priceIconFactory:getPriceIconPath(d[2],6))a.imgSelect3:setVisible(true)a.imgResBar:setSize(CCSize(800,a.imgResBar:getSize().height))a.imgGoldCost:setPositionX(958)a.imgSelect2:setPositionX(700)else a.imgGoldCost:setPositionX(958-180)a.imgSelect2:setPositionX(700-180)a.imgSelect3:setVisible(false)a.imgResBar:setSize(CCSize(800-180,a.imgResBar:getSize().height))end end end a:refreshUI()a:addCostList()end
function refreshUI(a)local b={}if a.type==2 then local c={}for d,e in ipairsByKey(a.shopProxy.selectedHerosMap)do table.insert(c,{5,d,1})end local f={}for h,i in ipairsByKey(a.shopProxy.selectedItemsMap)do table.insert(f,{4,h,1})end b=g.util:mergeTable(c,f)else local j=a.shopProxy.selectedCommonItemsMap for k,l in ipairsByKey(j)do local m=l.shop_item table.insert(b,{m.rewardFormat[1],m.rewardFormat[2],m.rewardFormat[3]*l.selecte_num})end end a.needBuy=next(b)a.listViewAdapter:resetData(b)a.btn1:setVisible(not a.isOpen)a.btn2:setVisible(a.isOpen)if a.type==1 then a.lblGoldCost:setText(a.costGold)elseif a.type==2 then for n=1,3 do a["imgGou"..n]:setVisible(a["useRes"..n])end a.imgGoldCost:setVisible(a.useRes2)a.lblGoldCost:setText(a.costGold)elseif a.type==3 then end end
function cellCreater(a,b,c)local d=a.listViewAdapter:getCellByCellTypeFromPool"LittleAssistantShangdianCellItem"if d~=nil then return d end d=LittleAssistantSweepCellItem:new()d:setCellType"LittleAssistantShangdianCellItem"return d end
function run(a,b)if not a.isOpen or not a.needBuy then if b then return b()else return end end if a.ifRefresh then local c=a.costGold local d=3 if a.useRes2 and not a.useRes1 and not a.useRes3 then d=1 elseif(a.useRes1 or a.useRes3)and not a.useRes2 then d=2 c=0 end local e={}local f={a.useRes1,a.useRes3}if d>1 then for g,h in ipairs(f)do if h then e[#e+1]=a.shopConfig.consume_res_id[g]end end end a.shopProxy:quickBuy(d,c,e,b)else a.shopProxy:quickCommonBuyAssistant(b)end end
function onGoto(a)if a.ifRefresh then g.moduleManager.open(g.panelNameConst.assistantShopQuickPanel,{type=a.id,proxy=a.shopProxy,consume=a.shopConfig.consume_res_id,resConfig={costGold=a.costGold,switch={a.useRes1,a.useRes2,a.useRes3},cb=function(b)if b.useRes[1]or b.useRes[2]or b.useRes[3]then a.costGold=b.gold a.useRes1=b.useRes[1]a.useRes2=b.useRes[2]a.useRes3=b.useRes[3]end a:refreshUI()end}})else g.moduleManager.open(g.panelNameConst.assistantShopCommonQuickPanel,{type=a.id,proxy=a.shopProxy,callback=function()a:refreshUI()end})end end
function onSwitch(a)local b=g.mainData.userdata.level>=g.databaseManager.currentConfigReader:getShopShortCutBuyLevel()or g.mainData.userdata.vip>=g.databaseManager.currentConfigReader:getShopShortCutBuyVip()if not a.isOpen and not b then g.alertSuspend:showAlert(string.format(lang"translate_3369",g.databaseManager.currentConfigReader:getShopShortCutBuyLevel(),g.databaseManager.currentConfigReader:getShopShortCutBuyVip()))return end a.isOpen=not a.isOpen a.btn1:setVisible(not a.isOpen)a.btn2:setVisible(a.isOpen)end
function createEventTab(a)local b={}b.Image_open=function()a:onSwitch()end b.Button_chakan=function()a:onGoto()end b.Button=function()a:onGoto()end if a.type==1 then b.Button_shangxian_1=function()a:decCost(500)end b.Button_shangxian_2=function()a:incCost(500)end elseif a.type==2 then b.Image_select_1=function()a:onSelectRes(1)end b.Image_select_2=function()a:onSelectRes(2)end b.Image_select_3=function()a:onSelectRes(3)end b.Button_shangxian_1=function()a:decCost(500)end b.Button_shangxian_2=function()a:incCost(500)end elseif a.type==3 then end return b end
function incCost(a,b)a.costGold=a.costGold+b local c=g.mainData.userdata:getAllGold()if a.costGold>c then a.costGold=c end if a.type==1 then a.shopProxy:setNormalAutoBuyGoldLimit(a.costGold)end a:refreshUI()end
function decCost(a,b)a.costGold=a.costGold-b local c=a.minCost or 0 if a.costGold<c then a.costGold=c end if a.type==1 then a.shopProxy:setNormalAutoBuyGoldLimit(a.costGold)end a:refreshUI()end
function onSelectRes(a,b)local c=a.shopConfig.consume_res_id if a["useRes"..b]==true then local d=false for e=1,#c+1 do if e~=b then d=d or a["useRes"..e]end end if not d then g.alertSuspend:showAlert(lang"translate_3370")return end end a["useRes"..b]=not a["useRes"..b]a:refreshUI()end
function createTabSound(a)local b={}b.Image_open=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_chakan=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button=g.soundConst.SOUND_UI_NORMAL_CLICK if a.type==1 then elseif a.type==2 then b.Image_select_1=g.soundConst.SOUND_UI_NORMAL_CLICK b.Image_select_2=g.soundConst.SOUND_UI_NORMAL_CLICK b.Image_select_3=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_shangxian_1=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_shangxian_2=g.soundConst.SOUND_UI_NORMAL_CLICK elseif a.type==3 then end return b end
function addCostList(a)if a.type==2 then return end if a.resCells and next(a.resCells)then for b,c in ipairs(a.resCells)do c:dispose()end end a.resCells={}local d=a.shopProxy:getCommomQuickCost()local e={}local f=d.costItem for h,i in ipairs(d.costRes)do for j,k in pairs(i)do e[j]=(e[j]or 0)+k end end for l,m in pairs(e)do local n=ShopCommonQuickResultCostCell:new()local o=g.priceIconFactory:getPriceIconPath(l)n:setData(m,o)a.imgResBar:addChild(n.panel)table.insert(a.resCells,n)end for p,q in pairs(f)do local r=ShopCommonQuickResultCostCell:new()local s=g.databaseManager.smallIconReader:getRowById(p)local t=string.format("%s%s.png",g.resPathConst.GameImage,s.path)r:setData(q,t)a.imgResBar:addChild(r.panel)table.insert(a.resCells,r)end local u=-200 for v,w in ipairs(a.resCells)do w.panel:setPositionX(u)w.panel:setPositionY(-23)w.panel:setScale(1.2)u=u+w.panel:getSize().width*1.2+30 end end
_B(_M,"createInstance",239) end)
_R("game/modules/littleAssistant/devilCopy/LittleAssistantDevilCopyItem",function(...) module(...,_SM"littleAssistant.LittleAssistantPageBaseItem",_PS)
LittleAssistantDevilCopyProxy=_RM"littleAssistant.devilCopy.LittleAssistantDevilCopyProxy"
function ctor(a)
super.ctor(a)
a.proxy=LittleAssistantDevilCopyProxy:ins()
a.proxy:resetData()
a.buyNum=0
a:initLayout()
a:resetItem()
regNotification("LittleAssistantDevilCopyItem.resetItem",a.resetItem,a)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_little_assistant_mokushilian")
a:addChild(a.panel)
a.btn_open=a.panel:getUIByName("Button_open")
a.btn_close=a.panel:getUIByName("Button_close")
a.lb_shuliang=a.panel:getUIByName("Label_shuliang")
a.lb_num=a.panel:getUIByName("Label_num")
a:setSize(a.panel:getSize())
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createEventTable(a)
local b={}
b["Button_open"]=function()a:setOpenBtnState(true)end
b["Button_close"]=function()a:setOpenBtnState(false)end
b["Button_subtract"]=function()a:addNum(-1)end
b["Button_add"]=function()a:addNum(1)end
return b
end
function setOpenBtnState(a,b)
a.btn_open:setVisible(not b)
a.btn_close:setVisible(b)
a.proxy.isSweepOpen=b
end
function addNum(a,b)
a.buyNum=a.buyNum+b
if a.buyNum<0 then
a.buyNum=0
return
elseif a.proxy.curBuyTime<a.buyNum then
a.buyNum=a.proxy.curBuyTime
if a.proxy.curBuyTime==0 then
g.alertSuspend:showAlert(lang("translate_3363"))
end
return
end
a.lb_shuliang:setText(a.proxy.defeatTimes+a.buyNum)
a.proxy.sweepNum=a.proxy.defeatTimes+a.buyNum
a:setConstNum(b)
end
function setConstNum(a,b)
if b>0 then
a.proxy.cost=a.proxy.cost+a.proxy:getfightNumPriceByConst(g.mainData.devilCopyData.buy_num+a.proxy.buyNum)
else
a.proxy.cost=a.proxy.cost-a.proxy:getfightNumPriceByConst(g.mainData.devilCopyData.buy_num+a.buyNum)
end
a.proxy.buyNum=a.buyNum
a.lb_num:setText(a.proxy.cost)
end
_B(_M,"createTabSound",533)
function backItem(a)a.proxy:resetData()a:resetItem()end
function resetItem(a)
a.lb_shuliang:setText(a.proxy.defeatTimes)
a.lb_num:setText(a.proxy.cost)
a:setOpenBtnState(a.proxy.isSweepOpen)
end
function dispose(a)
removeNotification("LittleAssistantDevilCopyItem.resetItem",a)
a.proxy:resetData()
a.proxy=nil;
end end)
_R("game/modules/littleAssistant/devilCopy/LittleAssistantDevilCopyProxy",function(...) module(...,_SM"littleAssistant.LittleAssistantPageBaseProxy",_PS)DevilCopyProxy=_RM("devilCopy.DevilCopyProxy"):ins()_ins=nil
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a:resetData()end
function resetData(a)a.isSweepOpen=true a.buyNum=0 a.cost=0 a.defeatTimes=DevilCopyProxy:defeatTimes()a.curBuyTime=DevilCopyProxy:getCanBuyTimes()a.sweepNum=a.defeatTimes end
function getDevilCopyTimesBuyMax(a)return DevilCopyProxy:getDevilCopyTimesBuyMax()end
function getfightNumPriceByConst(a,b)return DevilCopyProxy:getfightNumPriceByConst(b)end
function addDefeatNum(a,b)g.mainData.devilCopyData.defeat_num=g.mainData.devilCopyData.defeat_num+b end
function sweepByAssistant(a,b,c)local d=function(d,e)a:onSweepByAssistant(d,e,b,c)end g.network:sendMsg("devilCopy.sweepByAssistant",d,{b},true)end
function onSweepByAssistant(a,b,c,d,e)if b.code and b.code=="forward"then DevilCopyProxy:checkDataAvialable(function()end)if e then e()end return end local f=b.battle_result g.mainData.devilCopyData.va_copy[tostring(d)].va_curhp=b.va_curhp if f==1 then a.assIndex=a.assIndex+1 g.rewardManager:addRewardsByFixTb(b.passCopyReward,false)local h=a:getTitleNameByID(d)sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=h,drop=b.passCopyReward})if d==10 and DevilCopyProxy:getCurHpById(d)==0 then g.mainData.devilCopyData.win_chapter=g.mainData.devilCopyData.win_chapter+1 end else g.mainData.devilCopyData:addDefeatNum()a.sweepNum=a.sweepNum-1 end if next(b.va_copy)then g.mainData.devilCopyData.va_copy=b.va_copy g.mainData.devilCopyData.win_chapter=g.mainData.devilCopyData.win_chapter+1 end if e then e()end end
function getTitleNameByID(a,b)local c=DevilCopyProxy:getDevilCopyReader(b)if c.type==2 then local d=DevilCopyProxy:getPlayerInfoById(b)return d.uname else local e=g.databaseManager.monsterReader:getRowById(c.monster)return e.name end end
function run(a,b)if not a:checkRun()then return end local c=function()a:sweepAssistant(b)end if a.buyNum>0 then DevilCopyProxy:buyAttackTimes(a.buyNum,a.cost,function()a:resetData()c()end)else c()end end
function sweepAssistant(a,b)a.assIndex=a:getCurCopyId()local function c()if a.assIndex<11 and a.sweepNum>0 then a:sweepByAssistant(a.assIndex,c)return elseif b then a:resetData()sendNotification"LittleAssistantDevilCopyItem.resetItem"return b()end end c()end
function getCurCopyId(a)a.curLayer=DevilCopyProxy:curChapter()local b=DevilCopyProxy:getCopyDataByLayer(a.curLayer)for c,d in ipairs(b)do if DevilCopyProxy:getCurHpById(d.id)>0 then return d.id end end return 1000000 end
function checkRun(a,b)if not a.isSweepOpen then if not b then g.alertSuspend:showAlert(lang"translate_3364")end return false end if a.curBuyTime<=0 then if not b then g.alertSuspend:showAlert(lang"translate_3363")end return false end if a.defeatTimes<=0 then if not b then g.alertSuspend:showAlert(lang"translate_3365")end return false end a.assIndex=a:getCurCopyId()if a.assIndex>=10 then if not b then g.alertSuspend:showAlert(lang"translate_3366")end return false end return true end end)
_R("game/modules/littleAssistant/littleAssistantArena/ArenaPageItem",function(...) module(...,_SM"littleAssistant.component.LittleAssistantPageItem",_PS)
LittleAssistantArenaProxy=_RM("littleAssistant.littleAssistantArena.LittleAssistantArenaProxy"):ins()
function ctor(a)
a:initLayout()
a.proxy=LittleAssistantArenaProxy:ins()
a.proxy:checkDataAvialable(function()
a.panel:setVisible(true)
a:initData()
a:refreshUI()
end)
end
_B(_M,"onActionDone",812)
function initData(a)
a.switch=not a.proxy:isAllTasksFinished()
a.freeTimes=g.mainData.arenaData:getTimesLeft()
a.maxTimes=g.mainData.arenaData:getBuyableNum()+a.freeTimes
a.sweepTimes=a.freeTimes
end
function refreshUI(a)
a["labelNum"]:setText(a.sweepTimes)
a.btnOpen:setVisible(not a.switch)
a.btnClose:setVisible(a.switch)
a:checkGold()
if a.sweepTimes>a.freeTimes then
a["labelYuanbao"]:setText(a.allYuanbao)
else
a["labelYuanbao"]:setText(0)
end
a.proxy.params={
yuanbao=a.allYuanbao,
open=a.switch,
times=a.sweepTimes
}
end
function checkGold(a)
if a.sweepTimes<=a.freeTimes then
a.allYuanbao=0
else
local b=math.ceil((a.sweepTimes-a.freeTimes)/g.mainData.arenaData._configData.buy_times)
a.allYuanbao=g.mainData.arenaData:getCostByNum(b)
end
return a.allYuanbao>g.mainData.userdata:getAllGold()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_little_assistant_jingjichang")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.btnOpen=a.panel:getUIByName("Button_open")
a.btnClose=a.panel:getUIByName("Button_close")
a.imgOpen=a.panel:getUIByName("Image_open")
a.btnOpen:setTouchEnabled(false)
a.btnClose:setTouchEnabled(false)
a.imgOpen:setTouchEnabled(true)
a.labelYuanbao=a.panel:getUIByName("Label_num")
a.labelNum=a.panel:getUIByName("Label_shuliang")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:setVisible(false)
end
function createEventTable(a)
local b={}
b["Button_subtract"]=function()a:decNum(1)end
b["Button_sub10"]=function()a:decNum(10)end
b["Button_add"]=function()a:incNum(1)end
b["Button_add10"]=function()a:incNum(10)end
b["Image_open"]=function()
if not a.switch and a.proxy:isAllTasksFinished()then
g.alertSuspend:showAlert(lang("translate_3411"))
return
end
a.switch=not a.switch
a:refreshUI()
end
return b
end
_B(_M,"decNum",3616)
function incNum(a,b)
if a.sweepTimes==a.maxTimes then
g.alertSuspend:showAlert(lang("translate_2078"))
end
a.sweepTimes=a.sweepTimes+b
if a.maxTimes and a.sweepTimes>a.maxTimes then
a.sweepTimes=a.maxTimes
end
if a:checkGold()then
a.sweepTimes=a.sweepTimes-b
g.alertSuspend:showAlert(lang("world_team_23"))
end
if a.sweepTimes>200 then
a.sweepTimes=200
end
a:refreshUI()
end
function createTabSound(a)
local b={}
b["Button_subtract"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_sub10"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add10"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_open"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"dispose",3824,"createInstance",239) end)
_R("game/modules/littleAssistant/littleAssistantArena/LittleAssistantArenaProxy",function(...) module(...,_SM"littleAssistant.LittleAssistantPageBaseProxy",_PS)LittleAssistantConst=_RM"littleAssistant.LittleAssistantConst"ArenaProxy=_RM("arena.ArenaProxy"):ins()_ins=nil
_B(_M,"ins",951)
function checkRun(a,b)local c={open=true,times=0,yuanbao=0}if a:checkCanSweepArena(true)then c.times=g.mainData.arenaData:getTimesLeft()end if a.params then c=a.params end local d=c.open or(c.times>0)if not d then if not b then g.alertSuspend:showAlert(lang"translate_3367")end return false end if c.open and c.times<=0 and not next(a:getTaskIds())then if not b then g.alertSuspend:showAlert(lang"translate_3408")end return false end if g.mainData.bagData:bagIsFullByBagTb(g.mainData.arenaData._configData.use_bag_ids)then if not b then g.alertSuspend:showAlert(lang"arena_10")end return false end d=(c.yuanbao or 0)>g.mainData.userdata:getAllGold()if d then if not b then g.alertSuspend:showAlert(lang"world_team_23")end return false end return true end
function checkAllRun(a,b)local c={open=true,times=0,yuanbao=0}if a:checkCanSweepArena(true)then c.times=g.mainData.arenaData:getTimesLeft()end if a.params then c=a.params end local d=c.open or(c.times>0)local e=c.open and c.times<=0 and not next(a:getTaskIds())local f={flag=d and not e}if g.mainData.bagData:bagIsFullByBagTb(g.mainData.arenaData._configData.use_bag_ids)then if not b then g.alertSuspend:showAlert(lang"arena_10")end return false end d=(c.yuanbao or 0)>g.mainData.userdata:getAllGold()if d then if not b then g.alertSuspend:showAlert(lang"world_team_23")end return false end f.gold=(c.yuanbao or 0)return true,f end
function run(a,b)g.littleAssistantManager:clearActions()local c={2,1}local d={open=true,times=0,yuanbao=0}if a:checkCanSweepArena(true)then d.times=g.mainData.arenaData:getTimesLeft()end if a.params then d=a.params end local e={a.runGetReward,a.sweepArena}local f={d.open,d.times}local h={}local i={}for j=1,#c do table.insert(h,e[c[j]])table.insert(i,f[c[j]])end g.moduleManager.open(g.panelNameConst.littleAssistantSweepPanel)local k local function l()k=k+1 local c,d=h[k],i[k]if c then return c(a,d,l)elseif b then return b()end end k=0 l()end
function getTaskIds(a)local b={}for c,d in pairs(g.mainData.arenaData.numRewardData)do if g.mainData.arenaData:canGetNumReward(d[1])and d[2]==0 then table.insert(b,d[1])end end return b end
function isAllTasksFinished()local a=0 for b,c in pairs(g.mainData.arenaData.numRewardData)do if c[2]==1 then a=a+1 end end return a>=#g.mainData.arenaData._configData.challenge_reward end
function _seqRunGetReward(a,b,c)local d={}local e=1 local function f()if e>#b then if#d>0 then a:onGetReward("ok",d,c)elseif c then c()end return end local h=b[e]e=e+1 g.network:sendMsg((g.netConst.CS_ARENA_FETCH_NUM_REWARD or g.netConst.CS_ARENA_FETCH_CHALLENGE_NUM_REWARD),function(a)if a=="ok"then table.insert(d,h)end f()end,{h},true)end f()end
function runGetReward(a,b,c)if not b then if c then c()end return end local d=a:getTaskIds()if next(d)then a:_seqRunGetReward(d,c)elseif c then c()end end
function onGetReward(a,b,c,d)local e={}for f,h in ipairs(c)do local i=g.mainData.arenaData._configData.challenge_reward[h]e[i[1]]=e[i[1]]or{}e[i[1]][i[2]]=(e[i[1]][i[2]]or 0)+i[3]end local j={}for k,l in ipairsByKey(e)do for m,n in ipairsByKey(l)do table.insert(j,{k,m,n})end end g.rewardManager:addRewardsByFixTb(j,false)local o=0 for p,q in pairs(g.mainData.arenaData.numRewardData)do for r,s in ipairs(c)do if s==q[1]then q[2]=1 break end end if q[2]==1 then o=o+1 end end g.mainData.arenaData:rewardDataSort()local t=string.format(lang"translate_3409",o,#g.mainData.arenaData._configData.challenge_reward)sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"ui_1112",drop=j,timesInfo=t})g.mainData.arenaData._redPoint.numReward:clearState()sendNotification(g.noteConst.ARENA_NUM_REWARD_RP)if d then d()end end
function _seqSweepArena(a,b,c)local d=ArenaProxy._mainData and ArenaProxy._mainData.playerData if not d or#d==0 then if c then c()end return end local e=#d local f=d[e]local h=(f.uid<=20000)and f.teamId or 0 local i=0 local j={}local k=g.mainData.arenaData._configData local function l()if i>=b or g.mainData.arenaData:getTimesLeft()<=0 then if i>0 then sendNotification(g.noteConst.ARENA_CHALLENGENUM_CHANGED)sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"translate_3407",drop=j,times=i})end if c then c()end return end g.network:sendMsg(g.netConst.CS_ARENA_CHALLENGE,function(a)if type(a)=="table"and a.ret=="ok"then i=i+1 local b=(tonumber(a.result)==1)local d=g.mainData.userdata.level if b then g.mainData.arenaData.win_num=g.mainData.arenaData.win_num+1 end if d>=k.win_reward_condition_lv or b then g.mainData.userdata:addArenaCoin(k.win_reward[1][3])g.mainData.userdata:addCopper(k.copper_reward*d)g.mainData.heroFormationData:addExp2MajorHero(k.base_exp+k.lv_exp*d)else g.mainData.userdata:addArenaCoin(k.lose_reward[1][3])end g.mainData.arenaData.attack_num=g.mainData.arenaData.attack_num+1 g.mainData.arenaData._redPoint.numReward:clearState()g.mainData.arenaData._redPoint.timesLeft:clearState()if a.draw and a.draw.real then local e=g.util:parseDropsToTable(a.draw.real)g.rewardManager:addRewardsByFixTb(e,false)for f,h in ipairs(e)do table.insert(j,h)end end if a.festivalDrop then local m=g.util:parseDropsToTable(a.festivalDrop)g.rewardManager:addRewardsByFixTb(m,false)for n,o in ipairs(m)do table.insert(j,o)end end if a.eggDrop then local p=g.util:parseDropsToTable(a.eggDrop)g.rewardManager:addRewardsByFixTb(p,false)for q,r in ipairs(p)do table.insert(j,r)end end l()else if i>0 then sendNotification(g.noteConst.ARENA_CHALLENGENUM_CHANGED)sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"translate_3407",drop=j,times=i})end if c then c()end end end,{g.mainData.arenaData.position,f.position,h,f.uname},true)end l()end
function sweepArena(a,b,c)if b>0 then if not ArenaProxy:_isRawQuickChallengeUnlocked()then a:_seqSweepArena(b,c)return end g.network:sendMsg("arena.quickChallengeByAssistant",function(d)if type(d)=="table"and d.num then a:onSweepArena(d,c)else a:_seqSweepArena(b,c)end end,{b},true)elseif c then c()end end
function onSweepArena(a,b,c)if b.num and b.num>0 then local d=g.util:parseDropsToTable_ZhenZ(b.drop)g.rewardManager:addRewardsByFixTb(d,false)local e=b.num-g.mainData.arenaData:getTimesLeft()g.mainData.arenaData.attack_num=g.mainData.arenaData.attack_num+b.num g.mainData.arenaData.win_num=g.mainData.arenaData.win_num+b.num if e>0 then g.mainData.arenaData.buy_num=g.mainData.arenaData.buy_num+math.ceil(e/g.mainData.arenaData._configData.buy_times)end g.mainData.arenaData._redPoint.numReward:clearState()g.mainData.arenaData._redPoint.timesLeft:clearState()sendNotification(g.noteConst.ARENA_CHALLENGENUM_CHANGED)sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"translate_3407",drop=d,times=b.num})g.mainData.userdata:delGoldRecharge(b.gold)end if c then c()end end
function checkCanSweepArena(a,b)if not ArenaProxy._mainData or type(ArenaProxy._mainData.playerData)~='table'or#ArenaProxy._mainData.playerData<2 then return false end local c=ArenaProxy._mainData.playerData local d=g.mainData.arenaData.position local e=c[#c].position if d<e then return true end if not b then g.alertSuspend:showAlert(lang"translate_3410")end return false end end)
_R("game/modules/littleAssistant/littleAssistantDota/LittleAssistantDota",function(...) module(...,_SM"littleAssistant.LittleAssistantPageBaseItem",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LittleAssistantDotaProxy=_RM"littleAssistant.littleAssistantDota.LittleAssistantDotaProxy"
DotaPurgatoryHeroCell=_RM"littleAssistant.littleAssistantDota.LittleAssistantDotaPurgatoryCell"
DotaEliteHeroCell=_RM"littleAssistant.littleAssistantDota.LittleAssistantDotaEliteCell"
LittleAssistantConst=_RM"littleAssistant.LittleAssistantConst"
function ctor(a,b)
super.ctor(a)
a.proxy=LittleAssistantDotaProxy:ins()
a.tmpDataLianYu={}
a.tmpDataJingYing={}
a:addNoter()
a:initLayout()
a:_initListViewLianYu()
a:_initListViewJingYing()
a:refreshUI()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_little_assistant_mohunzhita")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.numLabReset=a.panel:getUIByName("Label_shuliang_4")
a.costLabReset=a.panel:getUIByName("Label_num")
a.numLabChallenge=a.panel:getUIByName("Label_shuliang_1")
a.costLabChallenge=a.panel:getUIByName("Label_num_1")
a.numLabLianYu=a.panel:getUIByName("Label_shuliang_2")
a.costLabLianYu=a.panel:getUIByName("Label_num_2")
a.numLabJingYing=a.panel:getUIByName("Label_shuliang_3")
a.costLabJingYing=a.panel:getUIByName("Label_num_3")
end
function _initListViewLianYu(a)
a._listViewHeroAdapterLianYu=ListViewWithBaseCellAdapter:new()
a._listViewHeroAdapterLianYu:regUI(a.panel:getUIByName("ListView_hero_1"),DotaPurgatoryHeroCell,150,0,0,135,0)
end
function refreshLianYu(a)
a._listViewHeroAdapterLianYu:resetData(a.proxy:getDotaPurgatoryData())
a:selectedCurrentLianYu()
a:initLianYuData()
end
function initLianYuData(a)
a.restNumLianYu=a.proxy:getPurgatoryAttackTimes()
a.pageNumLianYu=a.proxy:getPurgatoryCanBuyTimes()+a.restNumLianYu
a.proxy.init_num_lianyu=a.proxy.init_num_lianyu or a.proxy:getPurgatoryAttackTimes()
if a.proxy.init_num_lianyu<=0 then
a.proxy.init_num_lianyu=0
end
if a.proxy.init_num_lianyu>=a.pageNumLianYu then
a.proxy.init_num_lianyu=a.pageNumLianYu
end
a:setChooseNumLianYu(a.proxy.init_num_lianyu)
end
function setChooseNumLianYu(a,b)
a.numLabLianYu:setText(b)
a.allNum=b
local c=0
if b>a.restNumLianYu then
c=b-a.restNumLianYu
end
a.tmpDataLianYu.cost=a.proxy:getPurgatoryCurrentBuyPrice(c)
if b==0 then a.tmpDataLianYu.cost=0 end
a.costLabLianYu:setText(a.tmpDataLianYu.cost)
a.proxy.gold_lianyu=a.tmpDataLianYu.cost
if c>0 then
a.numLabLianYu:setColor(ccc3(0xff,0xff,0xff))
else
a.numLabLianYu:setColor(ccc3(0xff,0xff,0xff))
end
end
function selectedCurrentLianYu(a)
local b=a.proxy:getPurgatoryCurrent()
local c=a.proxy:getPurgatoryCurrentData()
if c==-1 then
a._listViewHeroAdapterLianYu:selectedIndex(b-1)
else
if c.isOpen then
a._listViewHeroAdapterLianYu:selectedIndex(b)
else
local d=b-1
if d==0 then
d=1
end
a._listViewHeroAdapterLianYu:selectedIndex(d)
end
end
end
function _initListViewJingYing(a)
a._listViewHeroAdapterJingYing=ListViewWithBaseCellAdapter:new()
a._listViewHeroAdapterJingYing:regUI(a.panel:getUIByName("ListView_hero_2"),DotaEliteHeroCell,150,0,0,135,0)
end
function refreshJingYing(a)
a._listViewHeroAdapterJingYing:resetData(a.proxy:getEliteDotaTb())
a:selectedCurrentJingYing()
a:initJingYingData()
end
function initJingYingData(a)
a.restNumJingYing=a.proxy:getEliteAttackTimes()
a.pageNumJingYing=a.proxy:getCanBuyTimes()+a.restNumJingYing
a.proxy.init_num_jingying=a.proxy.init_num_jingying or a.proxy:getEliteAttackTimes()
if a.proxy.init_num_jingying<=0 then
a.proxy.init_num_jingying=0
end
if a.proxy.init_num_jingying>=a.pageNumJingYing then
a.proxy.init_num_jingying=a.pageNumJingYing
end
a:setChooseNumJingYing(a.proxy.init_num_jingying)
end
function setChooseNumJingYing(a,b)
a.numLabJingYing:setText(b)
a.allNum=b
local c=0
if b>a.restNumJingYing then
c=b-a.restNumJingYing
end
a.tmpDataJingYing.cost=a.proxy:getCurrentBuyPrice(c)
if b==0 then
a.tmpDataJingYing.cost=0
end
a.costLabJingYing:setText(a.tmpDataJingYing.cost)
a.proxy.gold_jingying=a.tmpDataJingYing.cost
if c>0 then
a.numLabJingYing:setColor(ccc3(0xff,0xff,0xff))
else
a.numLabJingYing:setColor(ccc3(0xff,0xff,0xff))
end
end
function selectedCurrentJingYing(a)
local b=a.proxy:getEliteCurrent()
local c=a.proxy:getEliteCurrentData()
if c==-1 then
a._listViewHeroAdapterJingYing:selectedIndex(b-1)
else
if c.isOpen then
a._listViewHeroAdapterJingYing:selectedIndex(b)
else
local d=b-1
if d==0 then
d=1
end
a._listViewHeroAdapterJingYing:selectedIndex(d)
end
end
end
function refreshReset(a,b)
a.proxy.init_num_reset=a.proxy.init_num_reset or(g.mainData.dotaData.normal_reset==0 and 1 or 0)
local c=a.proxy:getCanResetTimes()
if a.proxy.init_num_reset<=0 then
a.proxy.init_num_reset=0
end
if a.proxy.init_num_reset>=c then
a.proxy.init_num_reset=c
end
a:setChooseNumReset(a.proxy.init_num_reset)
end
function setChooseNumReset(a,b)
local c=a.proxy:getResetGold(b)
local d=a.proxy:getCanResetTimes()
a.numLabReset:setText(b)
a.costLabReset:setText(c)
a.proxy.gold_reset=c
if c>0 then
a.numLabReset:setColor(ccc3(0xff,0xff,0xff))
else
a.numLabReset:setColor(ccc3(0xff,0xff,0xff))
end
end
function refreshChallenge(a,b)
a.proxy.init_num_challenge=a.proxy.init_num_challenge or 1
a:setChooseNumChallenge(a.proxy.init_num_challenge)
end
function setChooseNumChallenge(a,b)
local c=a.proxy:getNormalCanBuyTimes()
local d=a.proxy:getCurrentTowerGold(b)
a.numLabChallenge:setText(b)
a.costLabChallenge:setText(d)
a.proxy.gold_challenge=d
if d>0 then
a.numLabChallenge:setColor(ccc3(0xff,0xff,0xff))
else
a.numLabChallenge:setColor(ccc3(0xff,0xff,0xff))
end
end
function refreshUI(a,b)
a:refreshReset()
a:refreshChallenge()
a:refreshLianYu()
a:refreshJingYing()
end
function _onSelectedLianYu(a,b)
if not a.proxy then
return
end
local c=b.data
a.proxy.id_lianyu=c.dbItem.id
end
function _onSelectedJingYing(a,b)
if not a.proxy then
return
end
local c=b.data
a.proxy.id_jingying=c.dbItem.id
end
function addNoter(a)
if not hasNotification(g.noteConst.NOTE_DOTA_PURGATORY_SELECTED,a)then
regNotification(g.noteConst.NOTE_DOTA_PURGATORY_SELECTED,a._onSelectedLianYu,a)
end
if not hasNotification(g.noteConst.DOTA_ELITE_SELECTED,a)then
regNotification(g.noteConst.DOTA_ELITE_SELECTED,a._onSelectedJingYing,a)
end
if not hasNotification(LittleAssistantConst.EVENT_DOTA_CHANGE,a)then
regNotification(LittleAssistantConst.EVENT_DOTA_CHANGE,a.refreshUI,a)
end
end
function removeNoter(a)
if hasNotification(g.noteConst.NOTE_DOTA_PURGATORY_SELECTED,a)then
removeNotification(g.noteConst.NOTE_DOTA_PURGATORY_SELECTED,a)
end
if hasNotification(g.noteConst.DOTA_ELITE_SELECTED,a)then
removeNotification(g.noteConst.DOTA_ELITE_SELECTED,a)
end
if hasNotification(LittleAssistantConst.EVENT_DOTA_CHANGE,a)then
removeNotification(LittleAssistantConst.EVENT_DOTA_CHANGE,a)
end
end
function addReset(a)
a.proxy.init_num_reset=a.proxy.init_num_reset+1
local b=a.proxy:getCanResetTimes()
if a.proxy.init_num_reset<=1 then
a.proxy.init_num_reset=1
end
if a.proxy.init_num_reset>b then
if g.mainData.dotaData.normal_max_layer==0 then
g.alertSuspend:showAlert(lang("translate_3402"))
else
g.alertSuspend:showAlert(lang("translate_264"))
end
a.proxy.init_num_reset=b
end
a:setChooseNumReset(a.proxy.init_num_reset)
end
function subtractReset(a)
a.proxy.init_num_reset=a.proxy.init_num_reset-1
local b=a.proxy:getCanResetTimes()
if a.proxy.init_num_reset<=0 then
a.proxy.init_num_reset=0
end
if a.proxy.init_num_reset>=b then
a.proxy.init_num_reset=b
end
a:setChooseNumReset(a.proxy.init_num_reset)
end
function addChallenge(a)
a.proxy.init_num_challenge=a.proxy.init_num_challenge+1
local b=a.proxy:getNormalCanBuyTimes()
if a.proxy.init_num_challenge<=1 then
a.proxy.init_num_challenge=1
end
if a.proxy.init_num_challenge>=b then
a.proxy.init_num_challenge=b
end
a:setChooseNumChallenge(a.proxy.init_num_challenge)
end
function subtractChallenge(a)
a.proxy.init_num_challenge=a.proxy.init_num_challenge-1
local b=a.proxy:getNormalCanBuyTimes()
if a.proxy.init_num_challenge<=0 then
a.proxy.init_num_challenge=0
end
if a.proxy.init_num_challenge>=b then
a.proxy.init_num_challenge=b
end
a:setChooseNumChallenge(a.proxy.init_num_challenge)
end
function addLianYu(a)
a.proxy.init_num_lianyu=a.proxy.init_num_lianyu+1
if a.proxy.init_num_lianyu<=1 then
a.proxy.init_num_lianyu=1
end
if a.proxy.init_num_lianyu>a.pageNumLianYu then
a.proxy.init_num_lianyu=a.pageNumLianYu
if not g.mainData.dotaData.purgatoryData[1].isPass then
g.alertSuspend:showAlert(lang("translate_3403"))
else
g.alertSuspend:showAlert(lang("translate_264"))
end
end
a:setChooseNumLianYu(a.proxy.init_num_lianyu)
end
function subtractLianYu(a)
a.proxy.init_num_lianyu=a.proxy.init_num_lianyu-1
if a.proxy.init_num_lianyu<=0 then
a.proxy.init_num_lianyu=0
end
if a.proxy.init_num_lianyu>=a.pageNumLianYu then
a.proxy.init_num_lianyu=a.pageNumLianYu
end
a:setChooseNumLianYu(a.proxy.init_num_lianyu)
end
function addJingYing(a)
a.proxy.init_num_jingying=a.proxy.init_num_jingying+1
if a.proxy.init_num_jingying<=1 then
a.proxy.init_num_jingying=1
end
if a.proxy.init_num_jingying>a.pageNumJingYing then
a.proxy.init_num_jingying=a.pageNumJingYing
if not g.mainData.dotaData.eliteData[1].isPass then
g.alertSuspend:showAlert(lang("translate_3403"))
else
g.alertSuspend:showAlert(lang("translate_264"))
end
end
a:setChooseNumJingYing(a.proxy.init_num_jingying)
end
function subtractJingYing(a)
a.proxy.init_num_jingying=a.proxy.init_num_jingying-1
if a.proxy.init_num_jingying<=0 then
a.proxy.init_num_jingying=0
end
if a.proxy.init_num_jingying>=a.pageNumJingYing then
a.proxy.init_num_jingying=a.pageNumJingYing
end
a:setChooseNumJingYing(a.proxy.init_num_jingying)
end
function createTabEvent(a)
local b={}
b["Button_add_4"]=function()a:addReset()end
b["Button_subtract_4"]=function()a:subtractReset()end
b["Button_add_1"]=function()a:addChallenge()end
b["Button_subtract_1"]=function()a:subtractChallenge()end
b["Button_add_2"]=function()a:addLianYu()end
b["Button_subtract_2"]=function()a:subtractLianYu()end
b["Button_add_3"]=function()a:addJingYing()end
b["Button_subtract_3"]=function()a:subtractJingYing()end
return b
end
function createTabSound(a)
local b={}
b["Button_add_4"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_subtract_4"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add_1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_subtract_1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add_2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_subtract_2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add_3"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_subtract_3"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function onActionDone(a)
a.proxy.init_num_reset=nil
a.proxy.init_num_lianyu=nil
a.proxy.init_num_jingying=nil
a:refreshUI()
end
function dispose(a)
a.proxy.init_num_reset=nil
a.proxy.init_num_lianyu=nil
a.proxy.init_num_jingying=nil
a.proxy.id_lianyu=nil
a.proxy.id_jingying=nil
a.proxy.gold_reset=nil
a.proxy.gold_lianyu=nil
a.proxy.gold_jingying=nil
a.proxy=nil
a.data=nil
a:removeNoter()
if a._listViewHeroAdapterJingYing then
a._listViewHeroAdapterJingYing:dispose()
a._listViewHeroAdapterJingYing=nil
end
if a._listViewHeroAdapterLianYu then
a._listViewHeroAdapterLianYu:dispose()
a._listViewHeroAdapterLianYu=nil
end
super.dispose(a)
end end)
_R("game/modules/littleAssistant/littleAssistantDota/LittleAssistantDotaEliteCell",function(...) module(...,_SM"dota.dotaElite.DotaEliteHeroCell",_PS)
_B(_M,"setStatus",5030,"setSelected",1475,"createTabEvent",3384) end)
_R("game/modules/littleAssistant/littleAssistantDota/LittleAssistantDotaProxy",function()return function(...) module(...,_SM"littleAssistant.LittleAssistantPageBaseProxy",_PS)DotaProxy=_RM"dota.DotaProxy"LittleAssistantConst=_RM"littleAssistant.LittleAssistantConst"DotaConst=_RM"dota.DotaConst.DotaConst"_ins=nil
_B(_M,"ins",951)
function getResetGold(a,b)local c=0 for d=1,b do local e=g.mainData.dotaData.normal_reset+d-1 local f=g.databaseManager.dotaConfigReader:getResetGold()for h,i in ipairs(f)do if e<i[1]then c=c+i[2]break end end end return c end
function getCanResetTimes(a)if g.mainData.dotaData.normal_max_layer==0 then return 0 end return DotaProxy:ins():getCanResetTimes()end
function getNormalCanBuyTimes(a)local b=DotaProxy:ins()return b:getNormalCanBuyTimes()end
function getCurrentTowerGold(a,b)local c=DotaProxy:ins()return c:getCurrentTowerGold(g.mainData.dotaData.normal_buy_attack_num,g.databaseManager.dotaConfigReader:getNormalTimesPrice(),b)end
function getDotaPurgatoryData(a)return DotaProxy:ins():getDotaPurgatoryData()end
function getPurgatoryCurrent(a)return DotaProxy:ins():getPurgatoryCurrent()end
function getPurgatoryCurrentData(a)return DotaProxy:ins():getPurgatoryCurrentData()end
function getPurgatoryCurrentBuyPrice(a,b)return DotaProxy:ins():getPurgatoryCurrentBuyPrice(b)end
function getEliteDotaTb(a)return DotaProxy:ins():getEliteDotaTb()end
function getCurrentBuyPrice(a,b)return DotaProxy:ins():getCurrentBuyPrice(b)end
function getEliteCurrent(a)return DotaProxy:ins():getEliteCurrent()end
function getEliteCurrentData(a)return DotaProxy:ins():getEliteCurrentData()end
function addPurgatoryAttackNum(a,b)g.mainData.dotaData.purgatory_attack_num=g.mainData.dotaData.purgatory_attack_num+b end
function addEliteAttackNum(a,b)g.mainData.dotaData.elite_attack_num=g.mainData.dotaData.elite_attack_num+b end
function runSweepReset(a,b,c,d)if b==0 then if d then d()end return end g.network:sendMsg(g.netConst.CS_DOTA_SWEEP_NORMAL_BY_ASSISTANT,function(a,e)if type(a)=="table"and type(a.reward)=="table"and next(a.reward)then g.mainData.userdata.gold=g.mainData.userdata.gold-c g.mainData.dotaData:resetNormalDota()for f=1,DotaProxy:ins():getNormalDotaMax()-DotaProxy:ins():getNormalDota()do g.mainData.dotaData:dotaUp(true)local h=DotaProxy:ins():getCurrentData()if h and h.getType and h:getType()==DotaConst.CELLTYPE_BOX then DotaProxy:ins():setBoxOpen()end end g.mainData.dotaData.normal_reset=g.mainData.dotaData.normal_reset-1+b g.rewardManager:addRewardsByFixTb(a.reward,false)sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"ui_3819",drop=a.reward,timesInfo=string.format(lang"translate_3404",b),backPlayer=g.mainData.activityBackData:isBackOpen()and 1})end if d then d()end end,{b},true)end
function runSweepChallenge(a,b,c,d)if type(ret)=="table"and type(ret.reward)=="table"and next(ret.reward)then g.mainData.userdata.gold=g.mainData.userdata.gold-c g.mainData.dotaData:addNormalAttackBuyTimes(a:getNormalCanBuyTimes())g.rewardManager:addRewardsByFixTb(ret.reward,false)sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"ui_4677",drop=ret.reward})end if d then d()end end
function runSweepLianYu(a,b,c,d,e)if c==0 then if e then e()end return end g.network:sendMsg(g.netConst.CS_PURGATORY_SWEEP_BY_ASSISTANT,function(f,h)if type(f)=="table"and type(f.reward)=="table"and next(f.reward)then local i=c-a:getPurgatoryAttackTimes()a:addPurgatoryAttackNum(c)g.mainData.dotaData:setPurgatoryLayer(b)if i>0 then g.mainData.dotaData:addPurgatoryAttackBuyTimes(i)end g.mainData.userdata.gold=g.mainData.userdata.gold-d g.rewardManager:addRewardsByFixTb(f.reward,false)sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"ui_2844",drop=f.reward,times=f.sweep_num})end if e then e()end end,{b,c},true)end
function runSweepJingYing(a,b,c,d,e)if c==0 then if e then e()end return end g.network:sendMsg(g.netConst.CS_DOTA_SWEEP_ELITE_BY_ASSISTANT,function(f,h)if type(f)=="table"and type(f.reward)=="table"and next(f.reward)then local i=c-a:getEliteAttackTimes()a:addEliteAttackNum(c)g.mainData.dotaData:setEliteLayer(b)if i>0 then g.mainData.dotaData:addEliteAttackBuyTimes(i)end g.mainData.userdata.gold=g.mainData.userdata.gold-d g.rewardManager:addRewardsByFixTb(f.reward,false)sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"ui_610",drop=f.reward,times=f.sweep_num,backPlayer=g.mainData.activityBackData:isBackOpen()and 1})end if e then e()end end,{b,c},true)end
function checkDotaAssistantIsopen(a)if g.mainData.userdata.godArm_close then return false end local b=g.databaseManager.openSwitchReader:getInfoById(g.openSwitchConst.NODE_14).require_lv if b and g.mainData.userdata.level<b then return false end if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_14)then return false end return true end
function run(a,b)local c=a.init_num_reset or(g.mainData.dotaData.normal_reset==0 and 1 or 0)local d=a.init_num_lianyu or a:getPurgatoryAttackTimes()local e=a.init_num_jingying or a:getEliteAttackTimes()local f=a.id_lianyu or a:getPurgatoryCurrent()local h=a.id_jingying or a:getEliteCurrent()a:runSweepReset(c,a.gold_reset or 0,function(...)a:runSweepLianYu(f,d,a.gold_lianyu or 0,function(...)a:runSweepJingYing(h,e,a.gold_jingying or 0,function(...)sendNotification(LittleAssistantConst.EVENT_DOTA_CHANGE)b()end)end)end)end
function checkRun(a,b)if not a:checkDotaAssistantIsopen()then if not b then g.alertSuspend:showAlert(lang"translate_3405")end return false end local c=a.init_num_reset or(g.mainData.dotaData.normal_reset==0 and 1 or 0)if c>a:getCanResetTimes()then c=a:getCanResetTimes()end local d=a.init_num_lianyu or a:getPurgatoryAttackTimes()local e=a.init_num_jingying or a:getEliteAttackTimes()local f=DotaProxy:ins():getNormalDotaMax()<1 or DotaProxy:ins():getNormalDotaMax()<=DotaProxy:ins():getNormalDota()f=f and c==0 and d==0 and e==0 if f then if not b then g.alertSuspend:showAlert(lang"translate_3367")end return false end f=(a.gold_reset or 0)+(a.gold_lianyu or 0)+(a.gold_jingying or 0)>g.mainData.userdata:getAllGold()if f then if not b then g.alertSuspend:showAlert(lang"world_team_23")end return false end return true end
function checkAllRun(a,b)local c=a.init_num_reset or(g.mainData.dotaData.normal_reset==0 and 1 or 0)if c>a:getCanResetTimes()then c=a:getCanResetTimes()end local d=a.init_num_lianyu or a:getPurgatoryAttackTimes()local e=a.init_num_jingying or a:getEliteAttackTimes()local f=DotaProxy:ins():getNormalDotaMax()<1 or DotaProxy:ins():getNormalDotaMax()<=DotaProxy:ins():getNormalDota()f=f and c==0 and d==0 and e==0 local h={}h.flag=not f f=(a.gold_reset or 0)+(a.gold_lianyu or 0)+(a.gold_jingying or 0)>g.mainData.userdata:getAllGold()if f then if not b then g.alertSuspend:showAlert(lang"world_team_23")end return false end h.gold=(a.gold_reset or 0)+(a.gold_lianyu or 0)+(a.gold_jingying or 0)return true,h end
if not _patchedV1192_6_LittleAssistantDotaProxy then _patchedV1192_6_LittleAssistantDotaProxy=true local a,c,d,e,f,h,i=_G.type,_G.tonumber,_G.tostring,_G.pairs,_G.ipairs,_G.next,_G.pcall function getPurgatoryAttackTimes(b)local c=g.mainData.dotaData and g.mainData.dotaData.purgatoryData if a(c)=="table"and a(c[1])=="table"and c[1].isPass then return DotaProxy:ins():getPurgatoryAttackTimes()end return 0 end function getPurgatoryCanBuyTimes(b)local c=g.mainData.dotaData and g.mainData.dotaData.purgatoryData if a(c)=="table"and a(c[1])=="table"and c[1].isPass then return DotaProxy:ins():getPurgatoryCanBuyTimes()end return 0 end function getEliteAttackTimes(b)local c=g.mainData.dotaData and g.mainData.dotaData.eliteData if a(c)=="table"and a(c[1])=="table"and c[1].isPass then return DotaProxy:ins():getEliteAttackTimes()end return 0 end function getCanBuyTimes(b)local c=g.mainData.dotaData and g.mainData.dotaData.eliteData if a(c)=="table"and a(c[1])=="table"and c[1].isPass then return DotaProxy:ins():getCanBuyTimes()end return 0 end end end end,true)
_R("game/modules/littleAssistant/littleAssistantDota/LittleAssistantDotaPurgatoryCell",function(...) module(...,_SM"dota.purgatory.DotaPurgatoryHeroCell",_PS)
_B(_M,"setStatus",5030,"setSelected",1475,"createTabEvent",3384) end)
_R("game/modules/littleAssistant/littleAssistantFuben/FubenPageItem",function(...) module(...,_SM"littleAssistant.component.LittleAssistantPageItem",_PS)
LittleAssistantFubenProxy=_RM("littleAssistant.littleAssistantFuben.LittleAssistantFubenProxy"):ins()
StatueCopyProxy=_RM("statueCopy.StatueCopyProxy"):ins()
DarkGoldCopyProxy=_RM("darkGoldCopy.DarkGoldCopyProxy"):ins()
JointSkillCopyProxy=_RM("jointSkillCopy.JointSkillCopyProxy"):ins()
PillCopyProxy=_RM("pillCopy.PillCopyProxy"):ins()
function ctor(a)
a:initLayout()
a:reformUI()
a.proxy=LittleAssistantFubenProxy:ins()
g.mainData.dailyCopyData:checkAllDailyCopyData(function()
a.panel:setVisible(true)
a:initData()
a:refreshUI()
end)
end
_B(_M,"onActionDone",812)
function initData(a)
a.dailyOpen=g.mainData.dailyCopyData:hasDailyCopyRedPoint()and a.proxy:checkCanSweepDaily(true)
a.freeTimes={}
a.maxTimes={nil,nil,0,0,0,0}
a.err={}
a.copyProxy={nil,nil,StatueCopyProxy:ins(),DarkGoldCopyProxy:ins(),JointSkillCopyProxy:ins(),PillCopyProxy:ins()}
a.sweepTimes={0,0}
a.freeTimes[3]=g.mainData.statueCopyData:getLeftAttackTimes()or 0
a.sweepTimes[3]=0
a.freeTimes[4]=g.mainData.darkGoldCopyData:getLeftAttackTimes()or 0
a.sweepTimes[4]=0
a.freeTimes[5]=g.mainData.jointSkillCopyData:getLeftAttackTimes()or 0
a.sweepTimes[5]=0
a.freeTimes[6]=g.mainData.pillCopyData:getLeftAttackTimes()or 0
a.sweepTimes[6]=0
for b=3,6 do
if a.freeTimes[b]<-1 then
a.freeTimes[b]=-1
end
end
a:checkErr()
end
function checkErr(a)
for b=3,6 do
if a.open[b]then
a.err[b]=lang("translate_3372")
a.copyProxy[b]:checkCanSweepByAssistant(function()
a.err[b]=nil
a.sweepTimes[b]=a.freeTimes[b]
a.maxTimes[b]=a.sweepTimes[b]+a.copyProxy[b]:getCanBuyTimes()
a:refreshUI()
end)
else
a.err[b]=lang("translate_3373")
end
end
end
function reformUI(a)
a.open={false,false}
a.open[3]=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_154)
a.open[4]=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_136)
a.open[5]=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_130)
a.open[6]=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_126)
for b=3,6 do
a["part"..b]:setVisible(a.open[b])
end
local c=0
for d=6,3,-1 do
if a.open[d]then
a["part"..d]:setPositionY(a["part"..d]:getPositionY()-148*c)
else
c=c+1
end
end
a.part2:setPositionY(a["part2"]:getPositionY()-148*c)
a.panel:setSize(CCSize(a.panel:getSize().width,a.panel:getSize().height-148*c))
a:setSize(a.panel:getSize())
end
function refreshUI(a)
for b=1,6 do
a["labelNum"..b]:setText(a.sweepTimes[b])
end
a.btnOpen:setVisible(not a.dailyOpen)
a.btnClose:setVisible(a.dailyOpen)
local c=g.mainData.userdata.execution
local d=0
local e={5,10,10,10,10,10}
for f=1,6 do
local h=e[f]*a.sweepTimes[f]
if c>=h then
c=c-h
a["labelTili"..f]:setText(h)
a["labelTilidan"..f]:setText(0)
else
local i=math.ceil((h-c)/25)
a["labelTilidan"..f]:setText(i)
a["labelTili"..f]:setText(h)
c=c+i*25-h
d=d+i
end
a:checkGold()
if f>2 and a.sweepTimes[f]>a.freeTimes[f]then
a["labelYuanbao"..f]:setText(a.costYuanBao[f])
else
a["labelYuanbao"..f]:setText(0)
end
end
a.proxy.params={
yuanbao=a.allYuanbao,
tilidan=d,
{open=a.dailyOpen},
{times=a.sweepTimes[1]},
{times=a.sweepTimes[2]},
{times=a.sweepTimes[3]},
{times=a.sweepTimes[4]},
{times=a.sweepTimes[5]},
{times=a.sweepTimes[6]}
}
end
function checkGold(a)
a.allYuanbao=0
a.costYuanBao={}
for b=1,6 do
if b>2 and a.sweepTimes[b]>a.freeTimes[b]then
a.costYuanBao[b]=a.copyProxy[b]:getCostByTimes(a.sweepTimes[b]-a.freeTimes[b])
a.allYuanbao=a.allYuanbao+a.costYuanBao[b]
else
a.costYuanBao[b]=0
end
end
return a.allYuanbao>g.mainData.userdata:getAllGold()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_little_assistant_fuben")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.btnOpen=a.panel:getUIByName("Button_open")
a.btnClose=a.panel:getUIByName("Button_close")
a.imgOpen=a.panel:getUIByName("Image_open_1")
a.btnOpen:setTouchEnabled(false)
a.btnClose:setTouchEnabled(false)
a.imgOpen:setTouchEnabled(true)
a.labelTili1=a.panel:getUIByName("Label_tili")
a.labelTilidan1=a.panel:getUIByName("Label_tilidan")
a.labelYuanbao1=a.panel:getUIByName("Label_yuanbao")
a.labelNum1=a.panel:getUIByName("Label_shuliang")
for b=2,6 do
a["labelTili"..b]=a.panel:getUIByName("Label_tili_"..b)
a["labelTilidan"..b]=a.panel:getUIByName("Label_tilidan_"..b)
a["labelYuanbao"..b]=a.panel:getUIByName("Label_yuanbao_"..b)
a["labelNum"..b]=a.panel:getUIByName("Label_shuliang_"..b-1)
end
a.panel:getUIByName("Image_yuanbao"):setVisible(false)
a.panel:getUIByName("Image_yuanbao_2"):setVisible(false)
a["labelYuanbao1"]:setVisible(false)
a["labelYuanbao2"]:setVisible(false)
a["part2"]=a.panel:getUIByName("Panel_guding")
a["part3"]=a.panel:getUIByName("Image_2")
a["part4"]=a.panel:getUIByName("Image_3")
a["part5"]=a.panel:getUIByName("Image_4")
a["part6"]=a.panel:getUIByName("Image_5")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:setVisible(false)
end
function createEventTable(a)
local b={}
b["Button_subtract"]=function()a:decNum(1)end
b["Button_subtract_1"]=function()a:decNum(2)end
b["Button_subtract_2"]=function()a:decNum(3)end
b["Button_subtract_3"]=function()a:decNum(4)end
b["Button_subtract_4"]=function()a:decNum(5)end
b["Button_subtract_5"]=function()a:decNum(6)end
b["Button_add"]=function()a:incNum(1)end
b["Button_add_1"]=function()a:incNum(2)end
b["Button_add_2"]=function()a:incNum(3)end
b["Button_add_3"]=function()a:incNum(4)end
b["Button_add_4"]=function()a:incNum(5)end
b["Button_add5"]=function()a:incNum(6)end
b["Image_open_1"]=function()
if g.mainData.dailyCopyData:hasDailyCopyRedPoint()then
if a.proxy:checkCanSweepDaily()then
a.dailyOpen=not a.dailyOpen
a:refreshUI()
end
else
g.alertSuspend:showAlert(lang("translate_3374"))
end
end
return b
end
function decNum(a,b)
a.sweepTimes[b]=a.sweepTimes[b]-1
if a.sweepTimes[b]<0 then a.sweepTimes[b]=0 end
a:refreshUI()
end
function incNum(a,b)
a.sweepTimes[b]=a.sweepTimes[b]+1
if a.err[b]then
a.sweepTimes[b]=0
g.alertSuspend:showAlert(a.err[b])
elseif a.maxTimes[b]and a.sweepTimes[b]>a.maxTimes[b]then
a.sweepTimes[b]=a.maxTimes[b]
g.alertSuspend:showAlert(lang("translate_2078"))
end
if a:checkGold()then
a.sweepTimes[b]=a.sweepTimes[b]-1
g.alertSuspend:showAlert(lang("world_team_23"))
end
if a.sweepTimes[b]>99 then
a.sweepTimes[b]=99
end
a:refreshUI()
end
function createTabSound(a)
local b={}
b["Button_subtract"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_subtract_1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_subtract_2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_subtract_3"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_subtract_4"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_subtract_5"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add_1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add_2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add_3"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add_4"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add5"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_open_1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function dispose(a)
if a._resourcesUI then
a._resourcesUI:dispose()
end
a._resourcesUI=nil
end
_B(_M,"createInstance",239)
function run(a,b)a.proxy:runFuben(args,b)end end)
_R("game/modules/littleAssistant/littleAssistantFuben/LittleAssistantFubenProxy",function(...) module(...,_SM"littleAssistant.LittleAssistantPageBaseProxy",_PS)DailyCopyProxy=_RM"copy.dailyCopy.DailyCopyProxy"LittleAssistantConst=_RM"littleAssistant.LittleAssistantConst"_ins=nil
_B(_M,"ins",951)
function _ensureParams(a)if not a.params then local b=g.mainData.dailyCopyData:hasDailyCopyRedPoint()and a:checkCanSweepDaily(true)a.params={yuanbao=0,tilidan=0,{open=b},{times=0},{times=0},{times=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_154)and(g.mainData.statueCopyData:getLeftAttackTimes()or 0)or 0},{times=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_136)and(g.mainData.darkGoldCopyData:getLeftAttackTimes()or 0)or 0},{times=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_130)and(g.mainData.jointSkillCopyData:getLeftAttackTimes()or 0)or 0},{times=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_126)and(g.mainData.pillCopyData:getLeftAttackTimes()or 0)or 0}}end end
function checkAllRun(a,b)a:_ensureParams()local c={}local d=true for e,f in ipairs(a.params)do if f.times and f.times>0 or f.open then d=false end end c.flag=not d d=(a.params.yuanbao or 0)>g.mainData.userdata:getAllGold()if d then if not b then g.alertSuspend:showAlert(lang"world_team_23")return false end end c.gold=a.params.yuanbao d=(a.params.tilidan or 0)>g.mainData.bagData:getNumByTempId(22102)if d then if not b then g.alertSuspend:showAlert(lang"translate_117")return false end end return true,c end
function checkRun(a,b)a:_ensureParams()local c=true for d,e in ipairs(a.params)do if e.times and e.times>0 or e.open then c=false end end if c then if not b then g.alertSuspend:showAlert(lang"translate_3367")return end end c=(a.params.yuanbao or 0)>g.mainData.userdata:getAllGold()if c then if not b then g.alertSuspend:showAlert(lang"world_team_23")return end end c=(a.params.tilidan or 0)>g.mainData.bagData:getNumByTempId(22102)if c then if not b then g.alertSuspend:showAlert(lang"translate_117")return end end return true end
function run(a,b)a:_ensureParams()g.littleAssistantManager:clearActions()local c={LittleAssistantConst.DAILY_COPY,LittleAssistantConst.NORMAL_COPY,LittleAssistantConst.ELITE_COPY,LittleAssistantConst.STATUE_COPY,LittleAssistantConst.DARK_GOLD_COPY,LittleAssistantConst.JOINT_SKILL_COPY,LittleAssistantConst.PILL_COPY}local d={1,4,5,6,7,3,2}local e={}local f={}for h=1,#d do table.insert(e,c[d[h]])table.insert(f,a.params[d[h]])end g.littleAssistantManager:mergeActionsAndParams(e,f)g.moduleManager.open(g.panelNameConst.littleAssistantSweepPanel)local function i()local a,c=g.littleAssistantManager:getNextFunctionAndParam()if a then return a(g.littleAssistantManager,c,i)elseif b then return b()end end i()end
function checkCanSweepDaily(a,b)return DailyCopyProxy:ins():checkCanOneKeySweep(b)end end)
_R("game/modules/littleAssistant/littleAssistantGodArm/LittleAssistantGodArm",function(...) module(...,_SM"littleAssistant.LittleAssistantPageBaseItem",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LittleAssistantGodArmProxy=_RM"littleAssistant.littleAssistantGodArm.LittleAssistantGodArmProxy"
GodArmCopyHeroCell=_RM"littleAssistant.littleAssistantGodArm.LittleAssistantGodArmCell"
LittleAssistantConst=_RM"littleAssistant.LittleAssistantConst"
function ctor(a,b)
super.ctor(a)
a.tmpData={}
a.proxy=LittleAssistantGodArmProxy:ins()
a:addNoter()
a:initLayout()
a:_initListView()
a:refreshUI()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_little_assistant_shenbing")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.numLab=a.panel:getUIByName("Label_shuliang")
a.costLab=a.panel:getUIByName("Label_num")
end
function _initListView(a)
a._listViewHeroAdapter=ListViewWithBaseCellAdapter:new()
a._listViewHeroAdapter:regUI(a.panel:getUIByName("ListView_hero"),GodArmCopyHeroCell,135,5,0,0,0)
a._listViewHeroAdapter:regScorllViewEventCb(a._heroCellArrow,a)
end
function _heroCellArrow(a)local b=a._listViewHeroAdapter:getCurrentScrollPercent()end
function refreshUI(a,b)
a.restNum=a.proxy:getLessAttackCount()
a.pageNum=a.proxy:_getCanBuyTimes()+a.restNum
a.proxy.init_num=a.proxy.init_num or a.restNum
if a.proxy.init_num<=0 then
a.proxy.init_num=0
end
if a.proxy.init_num>=a.pageNum then
a.proxy.init_num=a.pageNum
end
a:setChooseNum(a.proxy.init_num)
a:_selectDefaultHero()
end
function _selectDefaultHero(a)
a._listViewHeroAdapter:resetData(g.databaseManager.godArmCopyReader:getAllIds())
local b=a.proxy:getCurrentLayer()
a._listViewHeroAdapter:selectedIndex(b)
end
function setChooseNum(a,b)
a.numLab:setText(b)
a.allNum=b
local c=0
if b>a.restNum then
c=b-a.restNum
end
a.tmpData.cost=a.proxy:getCurrentBuyPrice(c)
if c>0 and a.tmpData.cost>g.mainData.userdata:getAllGold()then
a.proxy.init_num=a.proxy.init_num-1
g.alertSuspend:showAlert(lang("world_team_23"))
a:setChooseNum(a.proxy.init_num)
return
end
a.costLab:setText(a.tmpData.cost)
a.proxy.gold=a.tmpData.cost
if c>0 then
a.numLab:setColor(ccc3(0xff,0xff,0xff))
else
a.numLab:setColor(ccc3(0xff,0xff,0xff))
end
end
function _onSelected(a,b)
if not a.proxy then
return
end
a._selectData=b.data.data
a._selectHeroRecord=b.data.heroRecord
a.proxy.select_id=a._selectData.id
end
function addNoter(a)
if not hasNotification(g.noteConst.GOD_ARM_COPY_SELECTED,a)then
regNotification(g.noteConst.GOD_ARM_COPY_SELECTED,a._onSelected,a)
end
if not hasNotification(LittleAssistantConst.EVENT_GOD_ARM_CHANGE,a)then
regNotification(LittleAssistantConst.EVENT_GOD_ARM_CHANGE,a.refreshUI,a)
end
end
function removeNoter(a)
if hasNotification(g.noteConst.GOD_ARM_COPY_SELECTED,a)then
removeNotification(g.noteConst.GOD_ARM_COPY_SELECTED,a)
end
if hasNotification(LittleAssistantConst.EVENT_GOD_ARM_CHANGE,a)then
removeNotification(LittleAssistantConst.EVENT_GOD_ARM_CHANGE,a)
end
end
function add(a)
a.proxy.init_num=a.proxy.init_num+1
if a.proxy.init_num<=1 then
a.proxy.init_num=1
end
if g.mainData.godArmCopyData:getMaxLayer()<1 then
g.alertSuspend:showAlert(lang("translate_3422"))
a.proxy.init_num=0
elseif a.proxy.init_num>a.pageNum then
g.alertSuspend:showAlert(lang("translate_264"))
a.proxy.init_num=a.pageNum
end
a:setChooseNum(a.proxy.init_num)
end
function subtract(a)
a.proxy.init_num=a.proxy.init_num-1
if a.proxy.init_num<=0 then
a.proxy.init_num=0
end
if a.proxy.init_num>=a.pageNum then
a.proxy.init_num=a.pageNum
end
a:setChooseNum(a.proxy.init_num)
end
function createTabEvent(a)
local b={}
b["Button_add"]=function()a:add()end
b["Button_subtract"]=function()a:subtract()end
return b
end
function createTabSound(a)
local b={}
b["Button_add"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_subtract"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function onActionDone(a)a.proxy.init_num=nil a:refreshUI()end
function dispose(a)
a.proxy.init_num=nil
a.proxy.select_id=nil
a.proxy.gold=nil
a.proxy=nil
a.data=nil
a:removeNoter()
if a._listViewHeroAdapter then
a._listViewHeroAdapter:dispose()
a._listViewHeroAdapter=nil
end
super.dispose(a)
end end)
_R("game/modules/littleAssistant/littleAssistantGodArm/LittleAssistantGodArmCell",function(...) module(...,_SM"godArmCopy.GodArmCopyHeroCell",_PS)
function setStatus(a)
super.setStatus(a)
if g.mainData.godArmCopyData:getMaxLayer()<a._data.id then
g.util:shader(a.img_icon,1,true)
a.panel:setTouchEnabled(true)
else
a.panel:setTouchEnabled(false)
end
end
function setSelected(a)
if g.mainData.godArmCopyData:getMaxLayer()>=a._data.id then
super.setSelected(a)
end
end
_B(_M,"createTabEvent",3384) end)
_R("game/modules/littleAssistant/littleAssistantGodArm/LittleAssistantGodArmProxy",function(...) module(...,_SM"littleAssistant.LittleAssistantPageBaseProxy",_PS)GodArmCopyProxy=_RM"godArmCopy.GodArmCopyProxy"LittleAssistantConst=_RM"littleAssistant.LittleAssistantConst"_ins=nil
_B(_M,"ins",951)
function getLessAttackCount(a)if g.mainData.godArmCopyData:getMaxLayer()<1 then return 0 end local b=GodArmCopyProxy:ins()return b:getLessAttackCount()end
function _getCanBuyTimes(a)if g.mainData.godArmCopyData:getMaxLayer()<1 then return 0 end local b=GodArmCopyProxy:ins()return b:_getCanBuyTimes()end
function getCurrentLayer(a)local b=GodArmCopyProxy:ins()local c=b:getCurrentLayer()if c>g.mainData.godArmCopyData:getMaxLayer()then c=g.mainData.godArmCopyData:getMaxLayer()end return c end
function getCurrentBuyPrice(a,b)local c=GodArmCopyProxy:ins()return c:getCurrentBuyPrice(b)end
function checkLayerIsOpen(a,b)local c=GodArmCopyProxy:ins()return c:checkLayerIsOpen(b)end
function checkGodArmAssistantIsopen(a)if g.mainData.userdata.godArm_close then return false end local b=g.databaseManager.openSwitchReader:getInfoById(g.openSwitchConst.NODE_94).require_lv if b and g.mainData.userdata.level<b then return false end if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_94)then return false end return true end
function canSweepAssistant(a,b)local c=GodArmCopyProxy:ins()if c:getLessAttackCount()+c:_getCanBuyTimes()<=0 then if b then g.alertSuspend:showAlert(lang"translate_3367")end return false end return true end
function runSweepAssistant(a,b,c,d,e)if c==0 then if e then e()end return end g.network:sendMsg(g.netConst.CS_GODARM_COPY_SWEEP_BY_ASSISTANT,function(a,c)if type(a)=="table"and type(a.reward)=="table"and next(a.reward)then g.mainData.godArmCopyData:setCurrentLayer(b)if a.buy_num and a.buy_num>0 then g.mainData.godArmCopyData:addBuyCount(a.buy_num)end g.mainData.godArmCopyData:addAttackCount(a.sweep_num)g.mainData.godArmCopyData:_changeLessNum()g.mainData.userdata.gold=g.mainData.userdata.gold-d g.rewardManager:addRewardsByFixTb(a.reward,false)sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"ui_1820",drop=a.reward,times=a.sweep_num})end if e then e()end end,{b,c},true)end
function run(a,b)local c=a.init_num or a:getLessAttackCount()local d=a.select_id or a:getCurrentLayer()a:runSweepAssistant(d,c,a.gold or 0,function(...)sendNotification(LittleAssistantConst.EVENT_GOD_ARM_CHANGE)b()end)end
function checkRun(a,b)if not a:checkGodArmAssistantIsopen()then if not b then g.alertSuspend:showAlert(lang"translate_3373")end return false end local c=a.init_num or a:getLessAttackCount()if c and c<=0 then if not b then g.alertSuspend:showAlert(lang"translate_3367")end return false end local d=(a.gold or 0)>g.mainData.userdata:getAllGold()if d then if not b then g.alertSuspend:showAlert(lang"world_team_23")end return false end return true end
function checkAllRun(a,b)local c=a.init_num or a:getLessAttackCount()local d=c and c<=0 local e={}e.flag=a:checkGodArmAssistantIsopen()and not d d=(a.gold or 0)>g.mainData.userdata:getAllGold()if d then if not b then g.alertSuspend:showAlert(lang"world_team_23")end return false end e.gold=(a.gold or 0)return true,e end end)
_R("game/modules/littleAssistant/littleAssistantPassCity/LittleAssistantPassCityEliteCell",function(...) module(...,_SM"passCity.elite.PassCityEliteHeroCell",_PS)
LittleAssistantPassCityProxy=_RM("littleAssistant.littleAssistantPassCity.LittleAssistantPassCityProxy"):ins()
function setStatus(a)
super.setStatus(a)
if not LittleAssistantPassCityProxy:ins():isEliteCanSweep(a._data.id)then
g.util:shader(a.img_icon,1,true)
a.panel:setTouchEnabled(true)
else
a.panel:setTouchEnabled(false)
end
end
function setSelected(a)
if LittleAssistantPassCityProxy:ins():isEliteCanSweep(a._data.id)then
super.setSelected(a)
end
end
_B(_M,"createTabEvent",3384) end)
_R("game/modules/littleAssistant/littleAssistantPassCity/LittleAssistantPassCityProxy",function(...) module(...,_SM"littleAssistant.LittleAssistantPageBaseProxy",_PS)LittleAssistantConst=_RM"littleAssistant.LittleAssistantConst"ArenaProxy=_RM("arena.ArenaProxy"):ins()PassCitySweepProxy=_RM("passCity.sweep.PassCitySweepProxy"):ins()PassCityProxy=_RM("passCity.PassCityProxy"):ins()BagConsts=_RM"bag.BagConst.BagConsts"PassCityConst=_RC"PassCityConst"_ins=nil
_B(_M,"ins",951)
function checkRun(a,b)local c={open=a:isCanSweep(),times=0,yuanbao=0,enemy=a:getEliteCurrent()}if c.enemy and c.enemy>0 then c.times=a:getEliteAttackTimes()end if a.params then c=a.params end local d=c.open or(c.times>0)if not d then if not b then g.alertSuspend:showAlert(lang"translate_3367")end return false end local e={BagConsts.DB_BAG_TREASURE,BagConsts.DB_BAG_AWAKE,BagConsts.DB_BAG_ARM}if g.mainData.bagData:bagIsFullByBagTb(e)then return false end d=(c.yuanbao or 0)>g.mainData.userdata:getAllGold()if d then if not b then g.alertSuspend:showAlert(lang"world_team_23")end return false end return true end
function checkAllRun(a,b)local c={open=a:isCanSweep(),times=0,yuanbao=0,enemy=a:getEliteCurrent()}if c.enemy and c.enemy>0 then c.times=a:getEliteAttackTimes()end if a.params then c=a.params end local d=c.open or(c.times>0)local e={flag=d}local f={BagConsts.DB_BAG_TREASURE,BagConsts.DB_BAG_AWAKE,BagConsts.DB_BAG_ARM}if g.mainData.bagData:bagIsFullByBagTb(f)then return false end d=(c.yuanbao or 0)>g.mainData.userdata:getAllGold()if d then if not b then g.alertSuspend:showAlert(lang"world_team_23")end return false end e.gold=(c.yuanbao or 0)return true,e end
function run(a,b)g.littleAssistantManager:clearActions()local c={1,2}local d={open=a:isCanSweep(),times=0,yuanbao=0,enemy=a:getEliteCurrent()}if d.enemy and d.enemy>0 then d.times=a:getEliteAttackTimes()end if a.params then d=a.params end local e={a.sweepPassCity,a.runSweepElite}local f={d.open,{d.times,d.enemy,d.yuanbao}}local h={}local i={}for j=1,#c do table.insert(h,e[c[j]])table.insert(i,f[c[j]])end g.moduleManager.open(g.panelNameConst.littleAssistantSweepPanel)local k local function l()k=k+1 local c,d=h[k],i[k]if c then return c(a,d,l)elseif b then return b()end end k=0 l()end
function isCanSweep(a,b)if g.mainData.passCityData:getChallengeNum()<=0 then if g.mainData.passCityData:getIsGoThrough()==true then if b then g.alertSuspend:showAlert(lang"translate_1038")end return false end if g.mainData.passCityData.state==PassCityConst.STATE_PREPARE then if b then g.alertSuspend:showAlert(lang"translate_3423")end return false end if g.mainData.passCityData.cur_point>g.mainData.passCityData.max_no_kill_layer then if b then g.alertSuspend:showAlert(lang"translate_3424")end return false end if g.mainData.passCityData:isMaxLayerToday()==false then if b then g.alertSuspend:showAlert(lang"translate_3425")end return false end else local c=g.mainData.passCityData.max_no_kill_layer local d=g.mainData.passCityData.cur_point if g.mainData.passCityData.state~=PassCityConst.STATE_PREPARE then d=(d>1)and(d-1)or 1 d=g.databaseManager.passCityReader:getStartPointById(d)end if g.mainData.passCityData.max_no_kill_layer<d then if b then g.alertSuspend:showAlert(lang"translate_3424")end return false end end return true end
function isEliteCanSweep(a,b)local c=g.mainData.passCityData:getEliteDbData()[b]return g.mainData.passCityData:getPassByEliteId(c.pre_elite_id)end
function getEliteAttackTimes(a)if not a:isEliteCanSweep(1)then return 0 end return PassCityProxy:ins():getEliteAttackTimes()end
function addEliteAttackNum(a,b)g.mainData.passCityData.elite_attack_num=g.mainData.passCityData.elite_attack_num+b end
function getEliteDbData(a)return PassCityProxy:ins():getEliteDbData()end
function getEliteCurrent(a)return g.mainData.passCityData.elite_cur_layer end
function getCurrentBuyPrice(a,b)return PassCityProxy:ins():getPassCityEliteCurrentBuyPrice(b)end
function getCanBuyTimes(a)if not a:isEliteCanSweep(1)then return 0 end return PassCityProxy:ins():getPassCityEliteCanBuyTimes()end
function runSweepElite(a,b,c)local d,e,f=b[1],b[2],b[3]if d<=0 then if c then c()end return end g.network:sendMsg("passcity.sweepEliteNpcByAssistant",function(b,d)if type(b)=="table"and type(b.drop)=="table"and next(b.drop)then local f=b.num-a:getEliteAttackTimes()a:addEliteAttackNum(b.num)g.mainData.passCityData:setEliteLayer(e)if f>0 then g.mainData.passCityData:addPassCityEliteAttackBuyTimes(f)end g.mainData.userdata.gold=g.mainData.userdata.gold-b.gold g.rewardManager:addRewardsByFixTb(b.drop,false)g.mainData.passCityData:resetRedPoint()sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"ui_3270",drop=b.drop,times=b.num})end if c then c()end end,{e,d},true)end
function sweepPassCity(a,b,c)if b then g.network:sendMsg("passcity.sweepByAssistant",function(b)a:onSweepPassCity(b,c)end,nil,true)elseif c then c()end end
function onSweepPassCity(a,b,c)if type(b)=="table"and b.today and b.today>0 then local d=g.mainData.passCityData.state~=PassCityConst.STATE_PREPARE and g.mainData.passCityData:getChallengeNum()>0 if d then local e=g.mainData.passCityData.cur_point e=e+b.yesterday-1 e=e>0 and e or 1 e=g.databaseManager.passCityReader:getStartPointById(e)g.mainData.passCityData.today_start_point=e g.mainData.passCityData:resetPointInfo(e)end local f=b.reward g.rewardManager:addRewardsByFixTb(f,false)g.mainData.passCityData.used_num=g.mainData.passCityData.used_num+1 local h=g.mainData.passCityData.cur_point if g.mainData.passCityData.state==PassCityConst.STATE_PREPARE then h=g.mainData.passCityData.today_start_point end g.mainData.passCityData:resetPointInfo(b.today+h)g.mainData.passCityData.state=PassCityConst.STATE_ON_BATTLE if g.mainData.passCityData:getIsGoThrough()then g.mainData.passCityData:endBattle()end local i=b.today+h-1 sendNotification(g.noteConst.ASSISTANT_ACTION_OK,{title=lang"ui_3809",drop=f,timesInfo=i..lang"ranklist_tower_cell",backPlayer=g.mainData.activityBackData:isBackOpen()and 1})g.mainData.passCityData.isok=nil g.mainData.passCityData.needRefresh=true end if c then c()end end end)
_R("game/modules/littleAssistant/littleAssistantPassCity/PassCityPageItem",function(...) module(...,_SM"littleAssistant.component.LittleAssistantPageItem",_PS)
LittleAssistantPassCityProxy=_RM("littleAssistant.littleAssistantPassCity.LittleAssistantPassCityProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
PassCityEliteCell=_RM"littleAssistant.littleAssistantPassCity.LittleAssistantPassCityEliteCell"
function ctor(a)
a:initLayout()
a.proxy=LittleAssistantPassCityProxy:ins()
a.proxy:checkDataAvialable(function()
a.panel:setVisible(true)
a:addNoter()
a:initData()
a:refreshUI()
end)
end
_B(_M,"onActionDone",812)
function addNoter(a)
if not hasNotification(g.noteConst.NOTE_PASS_CITY_ELITE_SELECTED,a)then
regNotification(g.noteConst.NOTE_PASS_CITY_ELITE_SELECTED,a._onSelectedElite,a)
end
end
function _onSelectedElite(a,b)
if not a.proxy then
return
end
local c=b.data
a.id_jingying=c.id
a:refreshUI()
end
function initData(a)
a.switch=a.proxy:isCanSweep()
a.freeTimes=a.proxy:getEliteAttackTimes()
a.maxTimes=a.proxy:getCanBuyTimes()+a.freeTimes
a.sweepTimes=a.freeTimes
a.listViewAdapter:resetData(a.proxy:getEliteDbData())
a:selectedCurrentJingYing()
end
function refreshUI(a)
a["labelNum"]:setText(a.sweepTimes)
a.btnOpen:setVisible(not a.switch)
a.btnClose:setVisible(a.switch)
a:checkGold()
if a.sweepTimes>a.freeTimes then
a["labelYuanbao"]:setText(a.allYuanbao)
else
a["labelYuanbao"]:setText(0)
end
a.proxy.params={
yuanbao=a.allYuanbao,
open=a.switch,
times=a.sweepTimes,
enemy=a.id_jingying or a.proxy:getEliteCurrent()
}
end
function checkGold(a)
if a.sweepTimes<=a.freeTimes then
a.allYuanbao=0
else
local b=a.sweepTimes-a.freeTimes
a.allYuanbao=a.proxy:getCurrentBuyPrice(b)
end
return a.allYuanbao>g.mainData.userdata:getAllGold()
end
function selectedCurrentJingYing(a)
local b=a.id_jingying or a.proxy:getEliteCurrent()
a.listViewAdapter:selectedIndex(b)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_little_assistant_guoguanzhanjiang")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.btnOpen=a.panel:getUIByName("Button_open")
a.btnClose=a.panel:getUIByName("Button_close")
a.imgOpen=a.panel:getUIByName("Image_open")
a.btnOpen:setTouchEnabled(false)
a.btnClose:setTouchEnabled(false)
a.imgOpen:setTouchEnabled(true)
a.labelYuanbao=a.panel:getUIByName("Label_num")
a.labelNum=a.panel:getUIByName("Label_shuliang")
a.listView=a.panel:getUIByName("ListView_hero")
a.listViewAdapter=ListViewWithBaseCellAdapter:new()
a.listViewAdapter:regUI(a.listView,PassCityEliteCell,150,0,0,135,0)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:setVisible(false)
end
function createEventTable(a)
local b={}
b["Button_subtract"]=function()a:decNum(1)end
b["Button_add"]=function()a:incNum(1)end
b["Image_open"]=function()
if not a.switch and not a.proxy:isCanSweep(true)then
return
end
a.switch=not a.switch
a:refreshUI()
end
return b
end
_B(_M,"decNum",3616)
function incNum(a,b)
if not a.proxy:isEliteCanSweep(1)then
g.alertSuspend:showAlert(lang("translate_3426"))
elseif a.sweepTimes==a.maxTimes then
g.alertSuspend:showAlert(lang("translate_2078"))
end
a.sweepTimes=a.sweepTimes+b
if a.maxTimes and a.sweepTimes>a.maxTimes then
a.sweepTimes=a.maxTimes
end
if a:checkGold()then
a.sweepTimes=a.sweepTimes-b
g.alertSuspend:showAlert(lang("world_team_23"))
end
if a.sweepTimes>200 then
a.sweepTimes=200
end
a:refreshUI()
end
function createTabSound(a)
local b={}
b["Button_subtract"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_open"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"dispose",3824,"createInstance",239) end)
