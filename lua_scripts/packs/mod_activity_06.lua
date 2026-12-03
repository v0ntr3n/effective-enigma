local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/activity/activeTaskShop/ActiveTaskCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActiveTaskShopProxy=_RM"activity.activeTaskShop.ActiveTaskShopProxy"
_B(_M,"ctor",2407)
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_activeTaskShop_taskCell")
a:addChild(a.panel)
a._linkId=1
a._state=1
a._taskId=101
a._iconTable={}
a.img_typeTab={}
for b=1,2 do
a.img_typeTab[b]=a.panel:getUIByName("Image_type"..b)
end
a.lb_taskName=a.panel:getUIByName("Label_taskName")
a.lb_taskNum=a.panel:getUIByName("Label_taskNum")
a.lb_taskDesc=a.panel:getUIByName("Label_taskDesc")
a.img_Red=a.panel:getUIByName("Image_red")
a.stateBtnTable={}
a.stateBtnTable[1]=a.panel:getUIByName("Button_goto")
a.stateBtnTable[2]=a.panel:getUIByName("Button_get")
a.stateBtnTable[3]=a.panel:getUIByName("Image_done")
a.img_Red:setVisible(false)
for c,d in ipairs(a.stateBtnTable)do
d:setVisible(false)
end
a.rewardPanelTab={}
for e=1,2 do
a.rewardPanelTab[e]={}
a.rewardPanelTab[e].panel=a.panel:getUIByName("Panel_reward"..e)
a.rewardPanelTab[e].mask=a.panel:getUIByName("Image_mask"..e)
a.rewardPanelTab[e].mask:setZOrder(10)
end
a.panel:addEvent(a:_creatEventTb())
end
function _creatEventTb(a)
local b={}
b["Button_goto"]=function()
g.linkTargetManager:linkById(a._linkId)
end
b["Button_get"]=function()
a.proxy:receiveTaskRewardRequest(a.data.type,a.data.id)
end
return b
end
function setData(a,b,c)
a.data=b
super:setData(b,c)
a:removeIcon()
a._taskId=b.id
a.lb_taskName:setText(b.name)
for d=1,2 do
if d==b.type then
a.img_typeTab[d]:setVisible(true)
else
a.img_typeTab[d]:setVisible(false)
end
end
local e=g.mainData.activeTaskShopTaskData:getCurPointByType(b.type)
a.lb_taskNum:setText(string.format("(%d/%d)",math.min(e,b.num),b.num))
a.lb_taskDesc:setText(b.desc)
a._linkId=b.link_target_id
if b.state==g.mainData.activeTaskShopTaskData.STATE_DONE then
a.img_Red:setVisible(true)
else
a.img_Red:setVisible(false)
end
for f,h in ipairs(a.stateBtnTable)do
if b.state~=f then
h:setVisible(false)
else
h:setVisible(true)
end
end
for i,j in ipairs(b.reward)do
a.rewardPanelTab[i].panel:setVisible(true)
local k=g.priceIconFactory:createIconByTable(j,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.rewardPanelTab[i].panel:addChild(k)
table.insert(a._iconTable,k)
if b.state==3 then
a.rewardPanelTab[i].mask:setVisible(true)
else
a.rewardPanelTab[i].mask:setVisible(false)
end
end
end
_B(_M,"addNoter",1,"removeNoter",2,"dispose",1563)
function removeIcon(a)
if a._iconTable==nil then
return
end
for b=#a._iconTable,1,-1 do
a._iconTable[b]:dispose()
a._iconTable[b]=nil
end
for c,d in ipairs(a.rewardPanelTab)do
d.panel:setVisible(false)
end
end end)
_R("game/modules/activity/activeTaskShop/ActiveTaskShopMainPanel",function(...) module(...,_SU"BasePanel",_PS)
ActiveTaskShopProxy=_RM"activity.activeTaskShop.ActiveTaskShopProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActiveTaskCell=_RM"activity.activeTaskShop.ActiveTaskCell"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
TabButtonList=_RU"TabButtonList"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
TemplateItem=_RS"item.TemplateItem"
function ctor(a,b,c)
super.ctor(a)
a._proxy=ActiveTaskShopProxy:ins()
a._iconTable={}
a._proxy:checkDataAvialable(function()
a:dataReady()
end)
end
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_activeTaskShop_main")
a:addWidget(a.panel)
a.lb_timeTitle=a.panel:getUIByName("Label_timeTitle")
a.btn_dailyTask=a.panel:getUIByName("Button_dailyTask")
a.lb_dailyTaskSelect=a.panel:getUIByName("Label_dailyTask_select")
a.btn_activityTask=a.panel:getUIByName("Button_activityTask")
a.lb_activityTaskSelect=a.panel:getUIByName("Label_activityTask_select")
a.tabButton=TabButtonList:new()
a.tabButton:setAllDefaultSound()
local b={}
b[a.btn_dailyTask]=function()a:taskBtnCallback()end
b[a.btn_activityTask]=function()a:taskBtnCallback()end
a.tabButton:setButtons(b)
a.listView=a.panel:getUIByName("ListView_32")
a._taskListView=ListViewWithBaseCellAdapter:new()
a._taskListView:regUI(a.listView,ActiveTaskCell,80,5,1,420)
a._taskListRedPoint={}
for c=1,2 do
a._taskListRedPoint[c]=a.panel:getUIByName("Image_red"..c)
end
a._curTaskType=g.mainData.activeTaskShopTaskData.TASK_DAILY
a.tabButton:setDefaultSelect(a.btn_dailyTask)
a.lb_dailyTaskSelect:setVisible(true)
a.lb_activityTaskSelect:setVisible(false)
a.btn_exchangeShop=a.panel:getUIByName("Button_exchangeShop")
a.btn_activityShop=a.panel:getUIByName("Button_activiityShop")
a.btn_goto=a.panel:getUIByName("Button_goto")
a.panel_reward=a.panel:getUIByName("Panel_reward")
a.lb_name=a.panel:getUIByName("Label_name")
a:initPreviewReward()
a._resourcesUI=ResourcesFreeCombineUI:new()
a.panel:addChild(a._resourcesUI)
a._resourcesUI:regInfo({{4,19903},g.priceTypeConst.GOLD},nil,{false,true})
a.lb_activityTime=a.panel:getUIByName("Label_activityTime")
a._timeAdapter=LessTimeLabelAdapter:new()
a._timeAdapter:regInfo(a.lb_activityTime,a.timeChangeCallback,a,a.timeEndCallback,a)
local d=g.mainData.activeTaskShopData:getEndTime()
local e=g.timeManager:getServerTime()
a._timeAdapter:setLessTime(d-e)
a.panel:addEvent(a:_creatEventTb())
a:refreshUI()
end
function initPreviewReward(a)
local b=g.mainData.activeTaskShopData:getShowWareData(a)
local c=g.priceIconFactory:createIconByTable(b.item_id_num[1],g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.panel_reward:addChild(c)
table.insert(a._iconTable,c)
a.lb_name:setText(b.name)
local d=a.lb_name:getStringLength()
local e=18
if d<15 then
e=18
elseif d>=24 then
e=10
elseif d>=21 then
e=12
elseif d>=18 and d<21 then
e=14
elseif d>=15 and d<18 then
e=16
end
a.lb_name:setFontSize(e)
Logger.showTrace(string.format("长度：%d   字号：%d",d,e))
local f=TemplateItem:new(b.item_id_num[1][2])
g.util.addLabelStroke(a.lb_name,ccc3(0x82,0x3d,0x0f))
end
function _creatEventTb()
local a={}
a["Button_introduction"]=function()
g.moduleManager.open(g.panelNameConst.introductionPanel,112)
end
a["Button_exchangeShop"]=function()
g.moduleManager.open(g.panelNameConst.activeTaskShopShopPanel,{g.mainData.activeTaskShopData.SHOP_EXCHANGE,false})
end
a["Button_activiityShop"]=function()
g.moduleManager.open(g.panelNameConst.activeTaskShopShopPanel,{g.mainData.activeTaskShopData.SHOP_ACTIVITY,false})
end
a["Button_goto"]=function()
g.moduleManager.open(g.panelNameConst.activeTaskShopShopPanel,{g.mainData.activeTaskShopData.SHOP_EXCHANGE,true})
end
a["Button_exit"]=function()
g.moduleManager.close(g.panelNameConst.activeTaskShopMainPanel)
end
return a
end
function addNoter(a)
regNotification(g.noteConst.NOTE_ACTIVE_TASK_SHOP_REFRESH_MAIN,a.refreshUI,a)
end
function removeNoter(a)removeNotification(g.noteConst.NOTE_ACTIVE_TASK_SHOP_REFRESH_MAIN,a)end
function getName(a)return g.panelNameConst.activeTaskShopMainPanel end
function dispose(a)
a:removeNoter()
if a._taskListView then
a._taskListView:dispose()
end
a._taskListView=nil
if a._resourcesUI then
a._resourcesUI:dispose()
a._resourcesUI=nil
end
if a._iconTable~=nil then
for b=#a._iconTable,1,-1 do
a._iconTable[b]:dispose()
a._iconTable[b]=nil
end
end
if a._timeAdapter~=nil then
a._timeAdapter:dispose()
a._timeAdapter=nil
end
if a._taskListRedPoint~=nil then
a._taskListRedPoint=nil
end
super:dispose()
end
function taskBtnCallback(a)
local b=a.tabButton.currentBtn:getTag()
if b==a.btn_dailyTask:getTag()then
Logger.showTrace("\t== 每日任务 ==\n")
a._curTaskType=g.mainData.activeTaskShopTaskData.TASK_DAILY
a.lb_dailyTaskSelect:setVisible(true)
a.lb_activityTaskSelect:setVisible(false)
else
Logger.showTrace("\t== 活动任务 ==\n")
a._curTaskType=g.mainData.activeTaskShopTaskData.TASK_ACT
a.lb_dailyTaskSelect:setVisible(false)
a.lb_activityTaskSelect:setVisible(true)
end
a:refreshTaskListView()
end
_B(_M,"timeChangeCallback",1049,"timeEndCallback",1005)
function refreshUI(a)
a:refreshTaskListView()
g.mainData.activeTaskShopData:refreshExchangeCoinNum()
a:refreshTabButtonRedPoint()
end
function refreshTaskListView(a)
local b=g.mainData.activeTaskShopTaskData:getAllTaskInfo(a._curTaskType)
a._taskListView:resetData(b)
end
function refreshTabButtonRedPoint(a)
for b=1,2 do
a._taskListRedPoint[b]:setVisible(false)
local c=g.mainData.activeTaskShopTaskData:getAllTaskIdByType(b)
for d,e in ipairs(c)do
local f=g.mainData.activeTaskShopTaskData:hasTaskFinished(b,e)
local h=g.mainData.activeTaskShopTaskData:hasTaskReceived(b,e)
if f and not h then
a._taskListRedPoint[b]:setVisible(true)
break
end
end
end
end end)
_R("game/modules/activity/activeTaskShop/ActiveTaskShopProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)a._isShopTip=true super.ctor(a)end
function essentialData(a)
return{g.mainData.activeTaskShopTaskData,
g.mainData.activeTaskShopData
}
end
_B(_M,"_moduleRequestMethodName",278)
function receiveTaskRewardRequest(a,b,c)
if not g.mainData.activeTaskShopData:isFunctionOpen()then
return
end
local d={b,c}
local e=g.mainData.bagData:getNumByTempId(19903)
Logger.showTrace("\t====乐赏锦城：领取任务前惠购券数量 "..e)
local f=function(a,d)
if a=="ok"then
local f=g.mainData.activeTaskShopTaskData:receiveTaskReward(b,c,g.mainData.bagData:getNumByTempId(19903)-e)
g.mainData.activeTaskShopData:refreshExchangeCoinNum()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,f)
sendNotification(g.noteConst.NOTE_ACTIVE_TASK_SHOP_REFRESH_MAIN)
else
g.alertSuspend:showAlert(a)
end
end
g.network:sendMsg(g.netConst.CS_ACTIVETASKSHOP_RECEIVETASK,f,d)
end
function buyRequest(a,b,c,d,e)
if not g.mainData.activeTaskShopData:isFunctionOpen()then
return
end
local f=e or 1
local h={}
for i,j in ipairs(d)do
local k={}
k[1]=j[1]
k[2]=j[2]
k[3]=j[3]*f
if g.mainData.bagData:bagIsFullByBagReward({k})then
g.alertSuspend:showAlert(lang("translate_1569"))
return
end
h[i]=k
end
local l={c}
local m=function(d,e)a:buyCallback(d,b,c,h,f)end
if b==g.mainData.activeTaskShopData.SHOP_EXCHANGE then
l={c,f}
g.network:sendMsg(g.netConst.CS_ACTIVETASKSHOP_BUY_EXC,m,l)
else
g.network:sendMsg(g.netConst.CS_ACTIVETASKSHOP_BUY_ACT,m,l)
end
end
function buyCallback(a,b,c,d,e,f)
if b=="ok"then
g.mainData.activeTaskShopData:buyReward(c,d,f)
g.mainData.activeTaskShopData:refreshExchangeCoinNum()
sendNotification(g.noteConst.NOTE_ACTIVE_TASK_SHOP_REFRESH_SHOP)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
else
g.alertSuspend:showAlert(lang("translate_3800")..b)
end
end
function useVoucherRequest(a,b,c)
if not g.mainData.activeTaskShopData:isFunctionOpen()then
g.alertSuspend:showAlert(lang("translate_2430"))
return
end
local d=function(a,b)
if a=="ok"then
elseif a~=nil then
g.alertSuspend:showAlert(lang("translate_3801")..a)
end
end
g.network:sendMsg(g.netConst.CS_ACTIVETASKSHOP_USEVOUCHER,d,{b})
end
function nextRoundRequest(a)
if not g.mainData.activeTaskShopData:isFunctionOpen()then
return
end
local b=function(a,b)
if a=="ok"then
g.mainData.activeTaskShopData:nextRound()
sendNotification(g.noteConst.NOTE_ACTIVE_TASK_SHOP_REFRESH_SHOP,{jump=0})
elseif a~=nil then
g.alertSuspend:showAlert(a)
end
end
g.network:sendMsg(g.netConst.CS_ACTIVETASKSHOP_NEXTROUND,b,{})
end end)
_R("game/modules/activity/activeTaskShop/shop/ActiveTaskShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
ActiveTaskShopProxy=_RM"activity.activeTaskShop.ActiveTaskShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a._proxy=ActiveTaskShopProxy:ins()
local c={...}
a.iteminfo=c[1]
a:initLayout()
a:setBuyInfo(a.iteminfo)
end
function getName(a)return g.panelNameConst.activeTaskShopBuyPanel end
_B(_M,"dispose",1024)
function setBuyInfo(a,b)
super.setBuyInfo(a,b)
a.label_today:setText(string.format(lang("shop_item_ui_status_tip1"),lang("translate_3802"),b:getCanBuyNum()))
end
function getBuyTimes(a,b)
local c=g.mainData.activeTaskShopData:getCanBuyNum(1,b.dbShopItem.id)
Logger.showTrace("\t--------- 乐赏锦城：实际可购买次数 "..c)
return c
end
function setPriceStatus(a,b,c)
b.goldTypeIconPath1="gameImage/priceIcon/huigouquan_6.png"
a.label_num:setText(c)
local d,e,f,g=a:getPriceStatus(b,c)
a.label_costNum1:setText(d)
a.img_smallIcon1:loadTexture(b.goldTypeIconPath1)
if e then a.label_costNum1:setColor(ccc3(0xfe,0x1a,0x0e))else a.label_costNum1:setColor(ccc3(0xff,0xff,0xff))end
a.panel_price2:setVisible(false)
a.label_costNum1:setPositionY(a._labelposY-20)
a.img_smallIcon1:setPositionY(a._labelposY-40)
a.label_cost:setPositionY(a._labelposY-20)
end
function getPriceStatus(a,b,c)
local d=c*b.dbShopItem.item_price[1][3]
local e=g.mainData.bagData:getNumByTempId(b.dbShopItem.item_price[1][2])
Logger.showTrace(string.format("总价：%d，当前惠购券：%d",d,e))
return d,d>e
end
function shopBuy(a)
local b=a._pageNavigator:getCurrentPage()
local c,d=a:getPriceStatus(a.iteminfo,b)
if canBuy==true then
g.alertSuspend:showAlert(lang("translate_3803"))
return
end
Logger.showTrace(string.format("乐赏锦城：兑换消耗惠购券数量 %d",c))
a._proxy:buyRequest(g.mainData.activeTaskShopData.SHOP_EXCHANGE,a._data.dbShopItem.id,a._data.dbShopItem.item_id_num,b)
a:close()
end end)
_R("game/modules/activity/activeTaskShop/shop/ActivityShopCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActiveTaskShopProxy=_RM"activity.activeTaskShop.ActiveTaskShopProxy"
function ctor(a)
super.ctor(a)
a.proxy=ActiveTaskShopProxy:ins()
a._remainNum=0
a:initCellUI()
end
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_activeTaskShop_activityShopCell")
a:addChild(a.panel)
a._iconTable={}
a._shopType=g.mainData.activeTaskShopData.SHOP_ACTIVITY
a.lb_name=a.panel:getUIByName("Label_name")
a.panel_rewardTab={}
for b=1,3 do
a.panel_rewardTab[b]=a.panel:getUIByName("Panel_reward"..b)
end
a.lb_num=a.panel:getUIByName("Label_num")
a.lb_price1=a.panel:getUIByName("Label_type1")
a.lb_price2=a.panel:getUIByName("Label_type2")
a.panel_priceIcon=a.panel:getUIByName("Panel_19")
a.btn_buy=a.panel:getUIByName("Button_buy")
a.lb_noTimes=a.panel:getUIByName("Label_noTimes")
a.panel:addEvent(a:_creatEventTb())
end
function _creatEventTb(a)
local b={}
b["Button_buy"]=function()
a:buyCallback()
end
return b
end
_B(_M,"createTabSound",533)
function setData(a,b,c)
super.setData(a,b,c)
a:removeIcon()
local d=false
if b.type==g.mainData.activeTaskShopData.GIFT_GOLD then
a.lb_price1:setText(b.gold)
d=true
local e=g.mainData.activeTaskShopData:getPriceIcon(true,false)
a.panel_priceIcon:addChild(e)
e:setPosition(ccp(15,15))
table.insert(a._iconTable,e)
else
a.lb_price2:setText(string.format(lang("translate_3118"),b.recharge))
end
a.lb_name:setText(b.name)
a._remainNum=g.mainData.activeTaskShopData:getRemainNum(a._shopType,b.id)
a.lb_num:setText(a._remainNum)
if a._remainNum<=0 then
g.util:shader(a.btn_buy,1)
a.lb_noTimes:setVisible(true)
else
g.util:shader(a.btn_buy,0)
a.lb_noTimes:setVisible(false)
end
a.panel:getUIByName("Panel_type1"):setVisible(d and(a._remainNum>0))
a.lb_price2:setVisible(not d and(a._remainNum>0))
for f,h in ipairs(b.reward)do
local i=g.priceIconFactory:createIconByTable(h,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
table.insert(a._iconTable,i)
a.panel_rewardTab[f]:addChild(i)
end
end
_B(_M,"addNoter",2,"removeNoter",2)
function dispose(a)
a:removeNoter()
a._remainNum=nil
super:dispose()
end
function removeIcon(a,b)
for c=#a._iconTable,1,-1 do
a._iconTable[c]:removeFromParentAndCleanup(true)
a._iconTable[c]=nil
end
end
function buyCallback(a)
if a._remainNum<=0 then
g.alertSuspend:showAlert(lang("translate_3457"))
return
end
if a.data.type==g.mainData.activeTaskShopData.GIFT_GOLD then
Logger.showTrace("元宝购买")
if a.data.gold>g.mainData.userdata:getAllGold()then
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("less_gold_tips"),tip2=" "})
return
end
if a.proxy._isShopTip then
g.moduleManager.open(g.panelNameConst.shopBuyTip,{
cb=function(b)
if b==true then
a.proxy._isShopTip=false
end
a.proxy:buyRequest(a._shopType,a.data.id,a.data.reward,1)
end,
item_money=a.data.gold,item_name=a.data.name,item_num=1})
else
a.proxy:buyRequest(a._shopType,a.data.id,a.data.reward,1)
end
else
Logger.showTrace("直购")
local b="04"
local c=14
local d=a.data[g.SDKUtil.getPL()]
local e=g.databaseManager.payReader:getRowById(d)
local f=g.mainData.bagData:getNumByTempId(e.moneytransferticket)
if f>0 then
Logger.showTrace("现有代金券："..f)
return a.proxy:useVoucherRequest(a.data.id,a.data.reward)
end
g.SDKUtil.pay(tostring(e.id),tostring(e.consume_money),
b,e.title,e.currency_name,e.des,
{c,a.data.id,d}
)
end
end end)
_R("game/modules/activity/activeTaskShop/shop/ExchangeShopCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActiveTaskShopProxy=_RM"activity.activeTaskShop.ActiveTaskShopProxy"
TemplateItem=_RS"item.TemplateItem"
_B(_M,"ctor",2407)
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_activeTaskShop_exchangeShopCell")
a:addChild(a.panel)
a._shopType=g.mainData.activeTaskShopData.SHOP_EXCHANGE
a._iconTable={}
a.lb_floorIndex=a.panel:getUIByName("Label_floor")
a.panel_unlockIcon=a.panel:getUIByName("Panel_icon")
a.lb_unlockNum=a.panel:getUIByName("Label_num")
a.panel_lock=a.panel:getUIByName("Panel_unactivated")
a.img_topBar=a.panel:getUIByName("Image_topBar_unlock")
a.img_lock=a.panel:getUIByName("Image_lock")
a.img_unlock=a.panel:getUIByName("Image_unlock")
a.img_botBar=a.panel:getUIByName("Image_bottomBar_unlock")
a._rewardWidgetTab={}
for b=1,3 do
local c={}
c.panel_rewardIcon=a.panel:getUIByName("Panel_rewardIcon"..b)
c.lb_name=a.panel:getUIByName("Label_rewardName"..b)
c.lb_roundNum=a.panel:getUIByName("Label_num"..b)
c.panel_costIcon=a.panel:getUIByName("Panel_costIcon"..b)
c.lb_costNum=a.panel:getUIByName("Label_cost"..b)
c.btn_buy=a.panel:getUIByName("Button_buy"..b)
c.img_cantBuy=a.panel:getUIByName("Image_cannotBuy"..b)
c.lb_noTimes=a.panel:getUIByName("Label_noTimes"..b)
table.insert(a._rewardWidgetTab,c)
end
a.panel:addEvent(a:_creatEventTb())
end
function _creatEventTb(a)
local b={}
for c=1,3 do
b["Button_buy"..c]=function()
a:buyCallback(c)
end
end
return b
end
_B(_M,"createTabSound",533)
function setData(a,b,c)
super.setData(a,b,c)
a.data=b
a:removeIcon()
a.floor=c
a.lb_floorIndex:setText(string.format(lang("translate_3806"),c))
a.lb_unlockNum:setText(b.needCost[3])
if b.unlockPercent>=100 or c==1 then
a.img_lock:setVisible(false)
a.img_unlock:setVisible(true)
a.img_topBar:setVisible(true)
a.img_botBar:setVisible(true)
else
a.img_lock:setVisible(true)
a.img_unlock:setVisible(false)
a.img_topBar:setVisible(false)
a.img_botBar:setVisible(false)
end
if c==g.mainData.activeTaskShopData:getFloorNum()then
a.panel:getUIByName("Panel_bottom"):setVisible(false)
else
a.panel:getUIByName("Panel_bottom"):setVisible(true)
end
local d=g.mainData.activeTaskShopData:getPriceIcon(false,false)
a.panel_unlockIcon:addChild(d)
d:setPosition(ccp(10,10))
table.insert(a._iconTable,d)
for e,f in ipairs(b.wareData)do
a:initRewardCell(e,f)
end
end
_B(_M,"addNoter",2,"removeNoter",2)
function dispose(a)
a.floor=nil
a:removeNoter()
a:removeIcon(true)
super:dispose()
end
function removeIcon(a,b)
for c=#a._iconTable,1,-1 do
a._iconTable[c]:removeFromParentAndCleanup(true)
a._iconTable[c]=nil
end
if b then
a.panel_unlockIcon:removeFromParentAndCleanup(true)
a.panel_unlockIcon=nil
end
end
function initRewardCell(a,b,c)
local d=c.dbShopItem
local e=g.priceIconFactory:createIconByTable(d.item_id_num[1],g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a._rewardWidgetTab[b].panel_rewardIcon:addChild(e)
local f=d.ware_module_name
a._rewardWidgetTab[b].lb_name:setText(f)
local h=a._rewardWidgetTab[b].lb_name:getStringLength()
if h<15 then
a._rewardWidgetTab[b].lb_name:setFontSize(20)
elseif h>=15 and h<18 then
a._rewardWidgetTab[b].lb_name:setFontSize(18)
elseif h>=18 and h<21 then
a._rewardWidgetTab[b].lb_name:setFontSize(16)
elseif h>=21 then
a._rewardWidgetTab[b].lb_name:setFontSize(14)
end
local i=g.mainData.activeTaskShopData:getRemainNum(a._shopType,d.id)
a._rewardWidgetTab[b].lb_roundNum:setText(i..lang("translate_440"))
local j=g.mainData.activeTaskShopData:getPriceIcon(false,false)
a._rewardWidgetTab[b].panel_costIcon:addChild(j)
j:setPosition(ccp(15,15))
a._rewardWidgetTab[b].lb_costNum:setText(d.item_price[1][3])
local k,l,m=g.mainData.activeTaskShopData:getCanBuyNum(a._shopType,d.id)
if(not l)and m then
a._rewardWidgetTab[b].lb_costNum:setColor(ccc3(0xfe,0x1a,0x0e))
else
a._rewardWidgetTab[b].lb_costNum:setColor(ccc3(105,82,37))
end
if a.data.unlockPercent>=100 then
a._rewardWidgetTab[b].img_cantBuy:setVisible(false)
a._rewardWidgetTab[b].btn_buy:setVisible(true)
if i<=0 then
Logger.showTrace(string.format("已售罄 %d-%d",a.floor,b))
g.util:shader(a._rewardWidgetTab[b].btn_buy,1)
a._rewardWidgetTab[b].lb_noTimes:setVisible(true)
a._rewardWidgetTab[b].panel_costIcon:setVisible(false)
a._rewardWidgetTab[b].lb_costNum:setVisible(false)
else
g.util:shader(a._rewardWidgetTab[b].btn_buy,0)
a._rewardWidgetTab[b].lb_noTimes:setVisible(false)
a._rewardWidgetTab[b].panel_costIcon:setVisible(true)
a._rewardWidgetTab[b].lb_costNum:setVisible(true)
end
else
a._rewardWidgetTab[b].lb_noTimes:setVisible(false)
a._rewardWidgetTab[b].panel_costIcon:setVisible(true)
a._rewardWidgetTab[b].lb_costNum:setVisible(true)
a._rewardWidgetTab[b].img_cantBuy:setVisible(true)
a._rewardWidgetTab[b].btn_buy:setVisible(false)
end
table.insert(a._iconTable,e)
table.insert(a._iconTable,j)
end
function buyCallback(a,b)
local c=a.data.wareData[b]
local d,e,f=g.mainData.activeTaskShopData:getCanBuyNum(a._shopType,c.dbShopItem.id)
if not e then
if f then
g.alertSuspend:showAlert(lang("translate_3807"))
else
g.alertSuspend:showAlert(lang("translate_3457"))
end
return
end
c.getCanBuyNum=function(a)
return g.mainData.activeTaskShopData:getRemainNum(1,c.dbShopItem.id)
end
c.item_type=c.dbShopItem.item_id_num[1][1]
g.moduleManager.open(g.panelNameConst.activeTaskShopBuyPanel,c)
end end)
_R("game/modules/activity/activeTaskShop/shop/NextRoundTipPanel",function(...) module(...,_SU"alertPanel.AlertTipsPanel",_PS)
function ctor(a,b,c)
super.ctor(a,b,c)
a.Button_use:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.Button_back:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
end
function getName(a)return g.panelNameConst.activeTaskShopNextRoundTipPanel end end)
_R("game/modules/activity/activeTaskShop/shop/ShopMainPanel",function(...) module(...,_SU"BasePanel",_PS)
ActiveTaskShopProxy=_RM"activity.activeTaskShop.ActiveTaskShopProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ExchangeShopCell=_RM"activity.activeTaskShop.shop.ExchangeShopCell"
ActivityShopCell=_RM"activity.activeTaskShop.shop.ActivityShopCell"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
TabButtonList=_RU"TabButtonList"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b,c)
super.ctor(a)
a._proxy=ActiveTaskShopProxy:ins()
a._curShopType=c[1]
a._jumpToBot=c[2]or false
a._exchangeType=g.mainData.activeTaskShopData.SHOP_EXCHANGE
a._activityType=g.mainData.activeTaskShopData.SHOP_ACTIVITY
a._proxy:checkDataAvialable(function()
a:dataReady()
end)
end
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_activeTaskShop_shop")
a:addWidget(a.panel)
a.lb_activityTime=a.panel:getUIByName("Label_time")
a._timeAdapter=LessTimeLabelAdapter:new()
a._timeAdapter:regInfo(a.lb_activityTime,a.timeChangeCallback,a,a.timeEndCallback,a)
local b=g.mainData.activeTaskShopData:getEndTime()
local c=g.timeManager:getServerTime()
a._timeAdapter:setLessTime(b-c)
a._shopPanelTab={}
a._shopPanelTab[a._exchangeType]=a.panel:getUIByName("Panel_exchangeShop")
a._shopPanelTab[a._activityType]=a.panel:getUIByName("Panel_activityShop")
a.lb_curRound=a.panel:getUIByName("Label_nowTurn")
a.lb_totalRound=a.panel:getUIByName("Label_totalTurn")
a.lb_cost=a.panel:getUIByName("Label_cost")
a.panel_icon=a.panel:getUIByName("Panel_icon")
a.btn_nextRound=a.panel:getUIByName("Button_nextTurn")
a.panel_nextRoundTip=a.panel:getUIByName("Panel_tips")
local d=g.mainData.activeTaskShopData:getPriceIcon(false,false)
a.panel_icon:addChild(d)
d:setPosition(ccp(15,15))
a.btn_exchangeShop=a.panel:getUIByName("Button_exchangeShop")
a.btn_activityShop=a.panel:getUIByName("Button_activityShop")
a.tabButton=TabButtonList:new()
a.tabButton:setAllDefaultSound()
local e={}
e[a.btn_exchangeShop]=function()a:shopBtnCallback()end
e[a.btn_activityShop]=function()a:shopBtnCallback()end
a.tabButton:setButtons(e)
a._shopSelectWidget={}
for f=1,2 do
a._shopSelectWidget[f]={}
end
a._shopSelectWidget[1].dot=a.panel:getUIByName("Image_exchangeShop_dot_select")
a._shopSelectWidget[1].name=a.panel:getUIByName("Label_exchangeShop_name_select")
a._shopSelectWidget[2].dot=a.panel:getUIByName("Image_activityShop_dot_select")
a._shopSelectWidget[2].name=a.panel:getUIByName("Label_activityShop_name_select")
a.listView_exchangeShop=a.panel:getUIByName("ListView_exchangeShop")
a.listView_activityShop=a.panel:getUIByName("ListView_activityShop")
a._listViewAdapterTab={}
a._listViewAdapterTab[a._exchangeType]=ListViewWithBaseCellAdapter:new()
a._listViewAdapterTab[a._exchangeType]:regUI(a.listView_exchangeShop,ExchangeShopCell,130,0,1,800)
a._listViewAdapterTab[a._activityType]=ListViewWithBaseCellAdapter:new()
a._listViewAdapterTab[a._activityType]:regUI(a.listView_activityShop,ActivityShopCell,120,10,2,386,10)
if a._curShopType==nil then
a._curShopType=a._exchangeType
end
if a._curShopType==a._exchangeType then
a.tabButton:setDefaultSelect(a.btn_exchangeShop)
else
a.tabButton:setDefaultSelect(a.btn_activityShop)
end
a._resourcesUI=ResourcesFreeCombineUI:new()
a.panel:addChild(a._resourcesUI)
a._resourcesUI:regInfo({{4,19903},g.priceTypeConst.GOLD},nil,{false,true})
a.panel:addEvent(a:_creatEventTb())
a:refreshUI()
if a._curShopType==a._exchangeType then
a.tabButton:setDefaultSelect(a.btn_exchangeShop)
else
a.tabButton:setDefaultSelect(a.btn_activityShop)
end
a:shopBtnCallback()
if a._jumpToBot then
a:jumpToPercent(100)
a._jumpToBot=false
end
end
function _creatEventTb(a)
local b={}
b["Button_nextTurn"]=function()
if not g.mainData.activeTaskShopData.showNextRoundTip then
a._proxy:nextRoundRequest()
else
local b={
loginIsSelect=false,
tipDesc=lang("translate_3804"),
confirmCallback=function(b)
if b then
g.mainData.activeTaskShopData.showNextRoundTip=false
end
a._proxy:nextRoundRequest()
end,
cancleCallBack=function()
Logger.showTrace("取消")
end,
functionKey="ActiveTaskShop_NextRound",
titleTxt=lang("friend_20"),
isNotTwoBtn=false,
isOutSideColse=true
}
g.moduleManager.open(g.panelNameConst.activeTaskShopNextRoundTipPanel,b)
end
end
b["Button_close"]=function()
g.moduleManager.close(g.panelNameConst.activeTaskShopShopPanel)
end
return b
end
function addNoter(a)
regNotification(g.noteConst.NOTE_ACTIVE_TASK_SHOP_REFRESH_SHOP,a.refreshUI,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,function(a)
a:refreshUI()
end,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_ACTIVE_TASK_SHOP_REFRESH_SHOP,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
function getName(a)return g.panelNameConst.activeTaskShopShopPanel end
function dispose(a)
a:removeNoter()
for b=#a._listViewAdapterTab,1,-1 do
a._listViewAdapterTab[b]:dispose()
a._listViewAdapterTab[b]=nil
end
if a._timeAdapter~=nil then
a._timeAdapter:dispose()
a._timeAdapter=nil
end
if a._resourcesUI then
a._resourcesUI:dispose()
a._resourcesUI=nil
end
a._listViewAdapterTab=nil
super:dispose()
end
function shopBtnCallback(a)
local b=a.tabButton.currentBtn:getTag()
if b==a.btn_exchangeShop:getTag()then
a._curShopType=a._exchangeType
else
a._curShopType=a._activityType
end
for c,d in ipairs(a._shopPanelTab)do
if c==a._curShopType then
d:setVisible(true)
a._shopSelectWidget[c].name:setVisible(true)
a._shopSelectWidget[c].dot:setVisible(true)
else
d:setVisible(false)
a._shopSelectWidget[c].name:setVisible(false)
a._shopSelectWidget[c].dot:setVisible(false)
end
end
a:refreshShopData()
Logger.showTrace("\t商店类型："..a._curShopType)
end
_B(_M,"timeChangeCallback",1049,"timeEndCallback",1005)
function refreshUI(a,b)
a:refreshShopData()
a:refreshExchangeShopInfo()
if b~=nil and b.data~=nil then
a:jumpToPercent(b.data.jump)
end
end
function refreshShopData(a)
local b=a._curShopType or 1
local c={}
if b==a._exchangeType then
c=g.mainData.activeTaskShopData:getCurExchangeShopData()
a:refreshExchangeShopInfo()
else
c=g.mainData.activeTaskShopData:getActivityShopData()
end
Logger.showTrace("刷新商店数据")
a._listViewAdapterTab[b]:resetData(c)
end
function refreshExchangeShopInfo(a)
local b,c=g.mainData.activeTaskShopData:getRound()
a.lb_curRound:setText(b)
a.lb_totalRound:setText(c)
a.lb_cost:setText(g.mainData.activeTaskShopData:getCurRoundCost())
local d=g.mainData.activeTaskShopData:getRoundState()
a.btn_nextRound:setVisible(d>0)
g.mainData.activeTaskShopData:refreshExchangeCoinNum()
end
function jumpToPercent(a,b)a._listViewAdapterTab[a._exchangeType]:jumpToPercent(tonumber(b))end end)
_R("game/modules/activity/activityCounsellorxilian/ActivityCounsellorxilianActChargePanel",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ChargeCell=_RM"activity.activityCounsellorxilian.cell.ChargeCell"
ActivityCounsellorxilianActProxy=_RM"activity.activityCounsellorxilian.ActivityCounsellorxilianActProxy"
_B(_M,"ctor",1613,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_counsellorXilian_charge")
a:addChild(a.panel)
a.ListView_shop=a.panel:getUIByName("ListView_button")
a._listViewRewardAdapter=ListViewWithBaseCellAdapter:new()
a._listViewRewardAdapter:regUI(a.ListView_shop,ChargeCell,130,5,1,840,5)
a:refreshUI()
end
function refreshUI(a)
local b=g.mainData.activityCounsellorxilianActData:getRechargeList()
a._listViewRewardAdapter:resetData(b)
end
_B(_M,"reEnter",2)
function addNoter(a)
regNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_RECHARGE,a.refreshUI,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_RECHARGE,a)
end
_B(_M,"createInstance",239,"removeListView",2115,"dispose",1564) end)
_R("game/modules/activity/activityCounsellorxilian/ActivityCounsellorxilianActFunPanel",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityCounsellorxilianActProxy=_RM"activity.activityCounsellorxilian.ActivityCounsellorxilianActProxy"
FunCell=_RM"activity.activityCounsellorxilian.cell.FunCell"
_B(_M,"ctor",1613,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_counsellorXilian_fund")
a:addChild(a.panel)
a.ListView_shop=a.panel:getUIByName("ListView_show")
a._listViewRewardAdapter=ListViewWithBaseCellAdapter:new()
a._listViewRewardAdapter:regUI(a.ListView_shop,FunCell,80,5,1,445,5)
a.Image_jihuo=a.panel:getUIByName("Image_jihuo")
a.Button_buy=a.panel:getUIByName("Button_buy")
local b=g.mainData.activityCounsellorxilianActData.funReader:getRowById(1)
a.Label_num=a.panel:getUIByName("Label_num")
a.Label_num:setText(string.format(lang("translate_3118"),b.price))
a:refreshUI()
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function refreshUI(a)
local b=g.mainData.activityCounsellorxilianActData:getFunInfoList()
a._listViewRewardAdapter:resetData(b)
local c=g.mainData.activityCounsellorxilianActData:getFunCharge()
a.Image_jihuo:setVisible(c)
a.Button_buy:setVisible(not c)
end
function _creatEventTb(a)
local b={}
b["Button_buy"]=function()
g.moduleManager.open(g.panelNameConst.activityCounsellorxilianFunRewardPreviewPanel)
end
return b
end
_B(_M,"createTabSound",1924,"reEnter",2)
function addNoter(a)
regNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_FUN_RECHARGE,a.refreshUI,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_FUN_RECHARGE,a)
end
_B(_M,"createInstance",239,"removeListView",2115,"dispose",1564) end)
_R("game/modules/activity/activityCounsellorxilian/ActivityCounsellorxilianActMainPanel",function(...) module(...,_SU"BasePanel",_PS)
ActivityCounsellorxilianActProxy=_RM"activity.activityCounsellorxilian.ActivityCounsellorxilianActProxy"
TabButtonList=_RU"TabButtonList"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b,c)
super.ctor(a)
a._proxy=ActivityCounsellorxilianActProxy:ins()
a._dataClass=g.mainData.activityCounsellorxilianActData
a._iconTable={}
a._timeAdapterTab={}
a._switchWidgetTab={}
a._functionPanelTab={}
a._curFuncIndex=0
a._curFuncPanel=nil
a._proxy:checkDataAvialable(function()
a:dataReady()
end)
end
function dataReady(a)
a:initUI()
a:addNoter()
a:initTimer()
end
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_counsellorXilian_main")
a:addWidget(a.panel)
for b=1,5 do
a._switchWidgetTab[b]={}
a._functionPanelTab[b]={}
end
a.panel_show=a.panel:getUIByName("Panel_show")
a._functionPanelTab[1].panelName="game.modules.activity.activityCounsellorxilian.ActivityCounsellorxilianActTaskPanel"
a._functionPanelTab[2].panelName="game.modules.activity.activityCounsellorxilian.ActivityCounsellorxilianActRankPanel"
a._functionPanelTab[3].panelName="game.modules.activity.activityCounsellorxilian.ActivityCounsellorxilianActChargePanel"
a._functionPanelTab[4].panelName="game.modules.activity.activityCounsellorxilian.ActivityCounsellorxilianActFunPanel"
a._functionPanelTab[5].panelName="game.modules.activity.activityCounsellorxilian.ActivityCounsellorxilianActTotalChargePanel"
a._switchWidgetTab[1].btn=a.panel:getUIByName("Button_draw")
a._switchWidgetTab[1].lb_normal=a.panel:getUIByName("Label_drawName")
a._switchWidgetTab[1].lb_selected=a.panel:getUIByName("Label_drawName_select")
a._switchWidgetTab[1].img_red=a.panel:getUIByName("Image_red_draw")
a._switchWidgetTab[2].btn=a.panel:getUIByName("Button_dailyFund")
a._switchWidgetTab[2].lb_normal=a.panel:getUIByName("Label_dailyFundName")
a._switchWidgetTab[2].lb_selected=a.panel:getUIByName("Label_dailyFundName_select")
a._switchWidgetTab[2].img_red=a.panel:getUIByName("Image_red_dailyFund")
a._switchWidgetTab[3].btn=a.panel:getUIByName("Button_charge")
a._switchWidgetTab[3].lb_normal=a.panel:getUIByName("Label_chargeName")
a._switchWidgetTab[3].lb_selected=a.panel:getUIByName("Label_chargeName_select")
a._switchWidgetTab[3].img_red=a.panel:getUIByName("Image_red_charge")
a._switchWidgetTab[4].btn=a.panel:getUIByName("Button_fund")
a._switchWidgetTab[4].lb_normal=a.panel:getUIByName("Label_fundName")
a._switchWidgetTab[4].lb_selected=a.panel:getUIByName("Label_fund_select")
a._switchWidgetTab[4].img_red=a.panel:getUIByName("Image_red_fund")
a._switchWidgetTab[5].btn=a.panel:getUIByName("Button_total_topUp")
a._switchWidgetTab[5].lb_normal=a.panel:getUIByName("Label_total_topUpName")
a._switchWidgetTab[5].lb_selected=a.panel:getUIByName("Label_total_topUp_select")
a._switchWidgetTab[5].img_red=a.panel:getUIByName("Image_red_total_topUp")
a.tabButton=TabButtonList:new()
a.tabButton:setAllDefaultSound()
local c={}
for d=1,5 do
a._switchWidgetTab[d].lb_selected:setVisible(false)
local e=a._switchWidgetTab[d].img_red
if e then
e:setVisible(false)
end
c[a._switchWidgetTab[d].btn]=function()
local b=d
if b==2 then
a._proxy:getRankInfoRequest(a,function(c)
if c then
a:switchWidgetCallback(b)
else
a.tabButton:setDefaultSelect(a._switchWidgetTab[a._curFuncIndex].btn)
return
end
end)
else
if a._dataClass:getActivityState()==a._dataClass.STATE_SHOW then
g.alertSuspend:showAlert(lang("newYear_5"))
a.tabButton:setDefaultSelect(a._switchWidgetTab[a._curFuncIndex].btn)
return
end
a:switchWidgetCallback(b)
end
end
end
a.tabButton:setButtons(c)
a.lb_time=a.panel:getUIByName("Label_activityTime")
a.lb_time_title=a.panel:getUIByName("Label_time")
g.util.addLabelStrokeHex(a.lb_time,"3b302")
g.util.addLabelStrokeHex(a.lb_time_title,"3b302")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
if a._dataClass:getActivityState()==a._dataClass.STATE_NORMAL then
a.tabButton:setDefaultSelect(a._switchWidgetTab[1].btn)
a:switchWidgetCallback(1)
elseif a._dataClass:getActivityState()==a._dataClass.STATE_SHOW then
a:forceSwitchToRankList()
end
end
function _creatEventTb(a)
local b={}
b["Button_exit"]=function()
a:close()
end
b["Button_introduction"]=function()
g.moduleManager.open(g.panelNameConst.introductionPanel,147)
end
return b
end
_B(_M,"createTabSound",3354)
function addNoter(a)
regNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_TASKPANEL,a.refreshUI,a)
regNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_FUN_RECHARGE,a.refreshUI,a)
regNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_RECHARGE,a.refreshUI,a)
regNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_STATE_SHOW,a.forceSwitchToRankList,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_TASKPANEL,a)
removeNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_FUN_RECHARGE,a)
removeNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_RECHARGE,a)
removeNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_STATE_SHOW,a)
end
function getName(a)return g.panelNameConst.activityCounsellorxilianActMainPanel end
function dispose(a)
a:removeNoter()
a.tabButton:dispose()
a._switchWidgetTab=nil
a:clearWidgetTable(a._timeAdapterTab)
a._timeAdapterTab=nil
a:clearWidgetTable(a._iconTable)
a._iconTable=nil
for b=1,#a._functionPanelTab do
if a._functionPanelTab[b].panel then
a._functionPanelTab[b].panel:dispose()
end
end
a._functionPanelTab=nil
if a._curFuncPanel then
a._curFuncPanel:dispose()
a._curFuncPanel=nil
end
a:clearWidgetTable(a._redPointTable)
a._redPointTable=nil
a:removeTime()
super:dispose()
end
function switchWidgetCallback(a,b)
if not a._dataClass:isFunctionOpen()then
g.alertSuspend:showAlert(lang("translate_4354"))
a.tabButton:setDefaultSelect(a._switchWidgetTab[a._curFuncIndex].btn)
return
end
Logger.showTrace("\t魂石洗练回馈：切换至 "..b)
a._curFuncIndex=b
for c=1,#a._switchWidgetTab do
a._switchWidgetTab[c].lb_normal:setVisible(c~=a._curFuncIndex)
a._switchWidgetTab[c].lb_selected:setVisible(c==a._curFuncIndex)
end
if a._functionPanelTab[b].panel==nil then
a._functionPanelTab[b].panel=require(a._functionPanelTab[b].panelName):new()
a.panel_show:addChild(a._functionPanelTab[b].panel)
end
if a._curFuncPanel then
a._curFuncPanel:setVisible(false)
end
a._curFuncPanel=a._functionPanelTab[b].panel
a._curFuncPanel:setVisible(true)
a._curFuncPanel:reEnter()
a:refreshUI()
end
function refreshUI(a)
local b=a._dataClass:isCanReceiveBox()
local c=a._dataClass:hasAvailableTaskReward()or false
local d=b or c
local e=a._dataClass:freeGiftReceive()
local f=#a._dataClass:getFunReward()>0
local g=a._dataClass:canReceiveTotalReward()
if a._dataClass:getActivityState()~=a._dataClass.STATE_NORMAL then
f=false
end
local h={d,false,e,f,g}
for i=1,5 do
a._switchWidgetTab[i].img_red:setVisible(h[i])
end
end
function forceSwitchToRankList(a)
a._proxy:getRankInfoRequest(a,function(b)
if b then
a.tabButton:setDefaultSelect(a._switchWidgetTab[2].btn)
g.alertSuspend:showAlert(lang("translate_3900"))
a:switchWidgetCallback(2)
a:initTimer()
else
g.alertSuspend:showAlert(lang("translate_3901"))
end
end)
end
_B(_M,"clearWidgetTable",7268)
function initTimer(a)
local b=a._dataClass:getActivityState()
if b==a._dataClass.STATE_NORMAL then
endTime=a._dataClass:getRankShowStartTime()
elseif b==a._dataClass.STATE_SHOW then
endTime=a._dataClass:getEndTime()
end
local c=endTime-g.timeManager:getServerTime()
a.lb_time:setText(g.timeUtil:getTimeString(c))
a:removeTime()
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.lb_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(c)
end
function _lessTimerChangeFunc(a,b)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_COUNSELLORXILIAN_ACT)then
return lang("newYear_5")
end
return g.timeUtil:getDayTimeStringBySecond(b)
end
_B(_M,"_lessTimerComplete",168,"removeTime",2120) end)
_R("game/modules/activity/activityCounsellorxilian/ActivityCounsellorxilianActProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.activityCounsellorxilianActData}end
function _moduleRequestMethodName(a)
return g.netConst.CS_ACTIVITYCOUNSELLORXILIAN_ACT_GETINFO
end
function getRankInfoRequest(a,b,c)
g.network:sendMsg(g.netConst.CS_ACTIVITYCOUNSELLORXILIAN_ACT_GET_RANKLIST,function(a,b)
g.mainData.activityCounsellorxilianActData:parseRankListData(a)
local d=g.mainData.activityCounsellorxilianActData:checkErrorStr(a)
if c then
c(d)
end
end,{})
end
function receiveTotalReward(a,b,c)
if not g.mainData.activityCounsellorxilianActData:isFunctionOpen()then
g.alertSuspend:showAlert(lang("newYear_5"))
return
end
if g.mainData.activityCounsellorxilianActData:isShowState()then
g.alertSuspend:showAlert(lang("newYear_5"))
return
end
if g.util:checkBagsFullByRewards(c)then
g.alertSuspend:showAlert(lang("translate_1714"))
return
end
g.network:sendMsg(g.netConst.CS_ACTIVITYCOUNSELLORXILIAN_ACT_REC_CHARGEREWARD,function(a,d)
if a=="ok"then
g.rewardManager:addRewardsByFixTb(c,false)
g.mainData.activityCounsellorxilianActData:setTotalRewardRec(b)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)
sendNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_RECHARGE)
g.mainData.activityCounsellorxilianActData:refreshRedpoint()
end
end,{tonumber(b)})
end
function receiveFunReward(a)
if not g.mainData.activityCounsellorxilianActData:isFunctionOpen()then
g.alertSuspend:showAlert(lang("newYear_5"))
return
end
if g.mainData.activityCounsellorxilianActData:isShowState()then
g.alertSuspend:showAlert(lang("newYear_5"))
return
end
local b=g.mainData.activityCounsellorxilianActData:getFunReward()
if g.util:checkBagsFullByRewards(b)then
g.alertSuspend:showAlert(lang("translate_1714"))
return
end
g.network:sendMsg(g.netConst.CS_ACTIVITYCOUNSELLORXILIAN_ACT_RECVFUNREWARD,function(a,c)
if a=="ok"then
g.rewardManager:addRewardsByFixTb(b,false)
g.mainData.activityCounsellorxilianActData:setFunRewardReceive()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b)
sendNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_FUN_RECHARGE)
g.mainData.activityCounsellorxilianActData:refreshRedpoint()
end
end,{})
end
function receiveFreeReward(a,b,c)
if not g.mainData.activityCounsellorxilianActData:isFunctionOpen()then
g.alertSuspend:showAlert(lang("newYear_5"))
return
end
if g.mainData.activityCounsellorxilianActData:isShowState()then
g.alertSuspend:showAlert(lang("newYear_5"))
return
end
if g.util:checkBagsFullByRewards(c)then
g.alertSuspend:showAlert(lang("translate_1714"))
return
end
g.network:sendMsg(g.netConst.CS_ACTIVITYCOUNSELLORXILIAN_ACT_FREEFIFT,function(a,d)
if a=="ok"then
g.rewardManager:addRewardsByFixTb(c,false)
g.mainData.activityCounsellorxilianActData:buyRechargeReward(b)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)
sendNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_RECHARGE)
g.mainData.activityCounsellorxilianActData:refreshRedpoint()
end
end,{tonumber(b)})
end
function sendGetBoxRewrd(a,b,c,d)
if not g.mainData.activityCounsellorxilianActData:isFunctionOpen()then
g.alertSuspend:showAlert(lang("newYear_5"))
return
end
if g.mainData.activityCounsellorxilianActData:isShowState()then
g.alertSuspend:showAlert(lang("newYear_5"))
return
end
if g.util:checkBagsFullByRewards(c)then
g.alertSuspend:showAlert(lang("translate_1714"))
return
end
local e=g.mainData.activityCounsellorxilianActData:getCurWheel()
g.network:sendMsg(g.netConst.CS_ACTIVITYCOUNSELLORXILIAN_ACT_REC_SCOREBOX,function(a,e)
if a=="ok"then
g.rewardManager:addRewardsByFixTb(c,false)
g.mainData.activityCounsellorxilianActData:setBoxReceive(b)
if not g.mainData.activityCounsellorxilianActData:isMaxWheel()and g.mainData.activityCounsellorxilianActData:isAllBoxReceive()then
g.mainData.activityCounsellorxilianActData:setCurWheel()
g.mainData.activityCounsellorxilianActData:resetBoxReceive()
end
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)
if d then
d()
end
sendNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_TASKPANEL)
g.mainData.activityCounsellorxilianActData:refreshRedpoint()
end
end,{e,tonumber(b)})
end
function recvTaskRewardRequest(a,b,c,d)
if not g.mainData.activityCounsellorxilianActData:isFunctionOpen()then
g.alertSuspend:showAlert(lang("newYear_5"))
return
end
if g.mainData.activityCounsellorxilianActData:isShowState()then
g.alertSuspend:showAlert(lang("newYear_5"))
return
end
a:funcTip("领取任务奖励 "..b,c)
local e={b}
if g.mainData.bagData:bagIsFullByBagReward(c)then
g.alertSuspend:showAlert(lang("translate_1569"))
return
end
local f=function(a)
if a=="ok"then
g.mainData.activityCounsellorxilianActData:recvTaskReward(b)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)
sendNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_TASKPANEL)
if d then d()end
end
end
g.network:sendMsg(g.netConst.CS_ACTIVITYCOUNSELLORXILIAN_ACT_REC_TASKREWARD,f,e)
end
function useVoucherRequest(a,b,c)
if not g.mainData.activityCounsellorxilianActData:isFunctionOpen()then
g.alertSuspend:showAlert(lang("newYear_5"))
return
end
if g.mainData.activityCounsellorxilianActData:isShowState()then
g.alertSuspend:showAlert(lang("newYear_5"))
return
end
if g.mainData.bagData:bagIsFullByBagReward(c)then
g.alertSuspend:showAlert(lang("translate_1569"))
return
end
local d=function(a,b)
if a=="ok"then
elseif a~=nil then
g.alertSuspend:showAlert(lang("translate_4331")..a)
end
end
g.network:sendMsg(g.netConst.CS_ACTIVITYCOUNSELLORXILIAN_ACT_USEVOUCHER,d,{b})
end
function funcTip(a,b,c)
local d="\t========================== 魂石洗练回馈：replace ==========================\n"
local e="\n\t"..string.trim(string.split(debug.traceback("",2),"\n")[3]).."\n"
d=e..d:gsub("replace",tostring(b))
if c and type(c)=="table"then
end
end
_B(_M,"autoSetFontSize",7664) end)
_R("game/modules/activity/activityCounsellorxilian/ActivityCounsellorxilianActRankDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
ActivityCounsellorxilianActProxy=_RM"activity.activityCounsellorxilian.ActivityCounsellorxilianActProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RankDetailCell=_RM"activity.activityCounsellorxilian.cell.RankDetailCell"
function ctor(a,b,c)
super.ctor(a)
a._proxy=ActivityCounsellorxilianActProxy:ins()
a._dataClass=g.mainData.activityCounsellorxilianActData
a._iconTable={}
a._redPointTable={}
a._scoreWidgetTab={}
a._myRankWidgetTab={}
a._listView={}
a._curIndex=c[1]
a:dataReady()
end
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_counsellorXilian_rankDetail")
a:addWidget(a.panel)
a:setOutSideClose(true)
a.lb_name=a.panel:getUIByName("Label_name")
a.panel_head=a.panel:getUIByName("Panel_head")
a.Panel_zhanli=a.panel:getUIByName("Panel_zhanli")
a.Image_zhanli=a.panel:getUIByName("Image_zhanli")
a.powerNum=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.Panel_zhanli:addChild(a.powerNum)
for b=1,3 do
a._myRankWidgetTab[b]=a.panel:getUIByName("Image_Rank"..b)
end
a._myRankWidgetTab[4]=a.panel:getUIByName("Label_RankOther")
a._myRankWidgetTab[5]=a.panel:getUIByName("Label_WeiShangBang")
for c=1,2 do
a._scoreWidgetTab[c]={}
end
a._scoreWidgetTab[1].lb_title=a.panel:getUIByName("Label_scoreTitle")
a._scoreWidgetTab[1].lb_score=a.panel:getUIByName("Label_score")
a._scoreWidgetTab[2].lb_title=a.panel:getUIByName("Label_taolueTitle")
a._scoreWidgetTab[2].lb_score=a.panel:getUIByName("Label_taolue")
a.listView=a.panel:getUIByName("ListView_2")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.listView,RankDetailCell,116,5,1,764)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:refreshUI()
end
_B(_M,"_creatEventTb",533,"createTabSound",533)
function addNoter(a)
regNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_RANK,a.refreshUI,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_RANK,a)
end
function getName(a)return g.panelNameConst.activityCounsellorxilianActRankDetailPanel end
_B(_M,"dispose",3296,"xxxCallback",2)
function refreshUI(a)
local b=a._dataClass:getMyRankData(a._curIndex)
local c=b.score or-1
local d=b.rank or 9999
for e=1,#a._scoreWidgetTab do
a._scoreWidgetTab[e].lb_title:setVisible(e==a._curIndex)
a._scoreWidgetTab[e].lb_score:setText(g.util.dealNumToWanStr(c))
end
if d>3 then
a._myRankWidgetTab[4]:setText(d)
d=4
elseif d==0 then
d=5
end
for f=1,#a._myRankWidgetTab do
a._myRankWidgetTab[f]:setVisible(f==d)
end
a.lb_name:setText(string.format("%s.s%s",g.mainData.userdata.uname,g.mainData.userdata.server_id%10000))
Logger.showTrace(string.format("\t\t（%s）",string.format("%s.%s",g.mainData.userdata.uname,g.server.name)))
a._proxy.autoSetFontSize(a.lb_name,20)
a.powerNum:setText(g.util.convertNumToShortStr(tonumber(g.mainData.userdata.fc)))
local h=g.userHeadManager:getUserHead(g.pid,nil,100,100,g.mainData.userdata.utid,nil,g.mainData.herosData:getMajorHeroInfo():getQuality(),g.mainData.userdata.dress_id)
if h~=nil then
h:setAnchorPoint(CCPoint(0,0))
a.panel_head:addNode(h)
table.insert(a._iconTable,h)
else
Logger.showTrace("创建头像失败")
end
local i=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,g.mainData.userdata:getHeadFrameId(),nil,g.priceTypeConst.TYPE_5)
if i then
i:setHeadFrameId(a.avatar_id,100)
i:setAnchorPoint(CCPoint(0,0))
a.panel_head:addChild(i)
i:setPosition(ccp(50,50))
table.insert(a._iconTable,i)
else
Logger.showTrace("创建头像框失败 playerData.avatar="..g.mainData.userdata:getHeadFrameId())
end
local j=a._dataClass:getRankIdList(a._curIndex)
a._listView:resetData(j)
end
_B(_M,"clearWidgetTable",7268) end)
_R("game/modules/activity/activityCounsellorxilian/ActivityCounsellorxilianActRankPanel",function(...) module(...,_SU"BaseUI",_PS)
ActivityCounsellorxilianActProxy=_RM"activity.activityCounsellorxilian.ActivityCounsellorxilianActProxy"
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RankRewardCell=_RM"activity.activityCounsellorxilian.cell.RankRewardCell"
RewardCell=_RM"activity.activityCounsellorxilian.cell.RewardCell"
function ctor(a,b,c)
super.ctor(a)
a._proxy=ActivityCounsellorxilianActProxy:ins()
a._dataClass=g.mainData.activityCounsellorxilianActData
a._iconTable={}
a._redPointTable={}
a._switchWidgetTab={}
a._curIndex=0
a._listViewTab={}
a._scoreWidgetTab={}
a._topRankWidgetTab={}
a._myRankWidgetTab={}
a._enterState=0
a._curState=0
a._proxy:funcTip("排行榜界面 ctor")
a:dataReady()
end
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_counsellorXilian_rankReward")
a:addChild(a.panel)
for b=1,2 do
a._switchWidgetTab[b]={}
a._scoreWidgetTab[b]={}
end
a._switchWidgetTab[1].btn=a.panel:getUIByName("Button_score")
a._switchWidgetTab[1].lb_normal=a.panel:getUIByName("Label_score_default")
a._switchWidgetTab[1].lb_normal0=a.panel:getUIByName("Label_score_default_0")
a._switchWidgetTab[1].lb_selected=a.panel:getUIByName("Label_score_select")
a._switchWidgetTab[1].lb_selected0=a.panel:getUIByName("Label_score_select_0")
a._switchWidgetTab[2].btn=a.panel:getUIByName("Button_hunli")
a._switchWidgetTab[2].lb_normal=a.panel:getUIByName("Label_hunli_default")
a._switchWidgetTab[2].lb_normal0=a.panel:getUIByName("Label_hunli_default_0")
a._switchWidgetTab[2].lb_selected=a.panel:getUIByName("Label_hunli_select")
a._switchWidgetTab[2].lb_selected0=a.panel:getUIByName("Label_hunli_select_0")
a.tabButton=TabButtonList:new()
a.tabButton:setAllDefaultSound()
local c={}
for d=1,#a._switchWidgetTab do
a._switchWidgetTab[d].lb_selected:setVisible(false)
a._switchWidgetTab[d].lb_selected0:setVisible(false)
g.util.addLabelStrokeHex(a._switchWidgetTab[d].lb_selected,"3b302")
g.util.addLabelStrokeHex(a._switchWidgetTab[d].lb_selected0,"3b302")
g.util.addLabelStrokeHex(a._switchWidgetTab[d].lb_normal,"824b15")
g.util.addLabelStrokeHex(a._switchWidgetTab[d].lb_normal0,"824b15")
c[a._switchWidgetTab[d].btn]=function()
a:switchWidgetCallback(d)
end
end
a.tabButton:setButtons(c)
for e=1,3 do
local f={}
f.lb_name=a.panel:getUIByName("Label_name"..e)
f.panel_head=a.panel:getUIByName("Panel_head"..e)
f.img_null=a.panel:getUIByName("Image_null"..e)
a._topRankWidgetTab[e]=f
a._myRankWidgetTab[e]=a.panel:getUIByName("Image_myRank"..e)
end
a._listViewTab.rank=ListViewWithBaseCellAdapter:new()
a._listViewTab.rank:regUI(a.panel:getUIByName("ListView_rankReward"),RankRewardCell,114,5,1,670)
a._listViewTab.myReward=ListViewWithBaseCellAdapter:new()
a._listViewTab.myReward:regUI(a.panel:getUIByName("ListView_rewardList"),RewardCell,60,5,1,60)
a._scoreWidgetTab[1].lb_title=a.panel:getUIByName("Label_myScoreTitle")
a._scoreWidgetTab[1].lb_score=a.panel:getUIByName("Label_myScore")
a._scoreWidgetTab[2].lb_title=a.panel:getUIByName("Label_myHunliTitle")
a._scoreWidgetTab[2].lb_score=a.panel:getUIByName("Label_myHunli")
a._myRankWidgetTab[4]=a.panel:getUIByName("Label_myRankOther")
a.panel_myRank=a.panel:getUIByName("Panel_myRank")
a.lb_noRank=a.panel:getUIByName("Label_WeiShangBang")
a.lb_noReward=a.panel:getUIByName("Label_noReward")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.tabButton:setDefaultSelect(a._switchWidgetTab[1].btn)
a:switchWidgetCallback(1)
end
function _creatEventTb(a)
local b={}
b["Button_rankDetail"]=function()
a._proxy:funcTip("排行榜详情")
g.moduleManager.open(g.panelNameConst.activityCounsellorxilianActRankDetailPanel,{a._curIndex})
end
for c=1,3 do
b[string.format("Panel_head%d",c)]=function()
local b=a._dataClass:getPlayerDataByRank(a._curIndex,c)
local d=g.mainData.userdata
if b.pid and not(b.pid==d.pid and b.server_id==d.server_id)then
local e={}
for f,h in pairs(b)do
e[f]=h
end
e.uname=b.name
g.moduleManager.open(g.panelNameConst.ranklistFiendInfoPanel,e)
end
end
end
return b
end
function createTabSound(a)
local b={}
b["Button_rankDetail"]=g.soundConst.SOUND_UI_NORMAL_CLICK
for c=1,3 do
b[string.format("Panel_head%d",c)]=g.soundConst.SOUND_UI_NORMAL_CLICK
end
return b
end
function addNoter(a)
regNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_RANK,a.refreshUI,a)
regNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_STATE_SHOW,a.startRankShowState,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_RANK,a)
removeNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_STATE_SHOW,a)
end
_B(_M,"createInstance",239)
function getName(a)
return"game.modules.activity.activityCounsellorxilian.ActivityCounsellorxilianActRankPanel"
end
function dispose(a)
a:removeNoter()
a._switchWidgetTab=nil
a._scoreWidgetTab=nil
a._topRankWidgetTab=nil
a._myRankWidgetTab=nil
a.tabButton:dispose()
a:clearWidgetTable(a._iconTable)
a._iconTable=nil
a:clearWidgetTable(a._listViewTab)
a:clearWidgetTable(a._redPointTable)
a._redPointTable=nil
super:dispose()
end
function switchWidgetCallback(a,b)
a._curIndex=b
for c=1,#a._switchWidgetTab do
a._switchWidgetTab[c].lb_normal:setVisible(c~=b)
a._switchWidgetTab[c].lb_normal0:setVisible(c~=b)
a._switchWidgetTab[c].lb_selected:setVisible(c==b)
a._switchWidgetTab[c].lb_selected0:setVisible(c==b)
end
a:refreshUI()
end
_B(_M,"timeChangeCallback",5770,"timeEndCallback",4621)
function startRankShowState(a)
local b=a._dataClass:getEndTime()
local c=b-g.timeManager:getServerTime()
end
function refreshUI(a)
a._proxy:funcTip("刷新排行榜")
a._curState=a._dataClass:getActivityState()
a:clearWidgetTable(a._iconTable)
for b=1,#a._topRankWidgetTab do
local c=a._dataClass:getPlayerDataByRank(a._curIndex,b)
if c.name==nil then
a._topRankWidgetTab[b].img_null:setVisible(true)
a._topRankWidgetTab[b].lb_name:setVisible(false)
else
a._topRankWidgetTab[b].img_null:setVisible(false)
a._topRankWidgetTab[b].lb_name:setVisible(true)
a._topRankWidgetTab[b].lb_name:setText(string.format("%s.%s",c.name,c.server_name))
Logger.showTrace(string.format("\t\t（%s）",string.format("%s.%s",c.name,c.server_name)))
a._proxy.autoSetFontSize(a._topRankWidgetTab[b].lb_name,18)
local d=g.userHeadManager:getUserHead(c.pid,nil,100,100,c.utid,c.note_headIcon,c.quality,c.dress_id)
if d~=nil then
d:setAnchorPoint(CCPoint(0,0))
a._topRankWidgetTab[b].panel_head:addNode(d)
table.insert(a._iconTable,d)
else
Logger.showTrace("创建头像失败")
Logger.showTrace(g.util:tableToString(c))
end
local e=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,c.avatar,nil,g.priceTypeConst.TYPE_5)
if e then
e:setHeadFrameId(a.avatar_id,100)
e:setAnchorPoint(CCPoint(0,0))
a._topRankWidgetTab[b].panel_head:addChild(e)
e:setPosition(ccp(50,50))
table.insert(a._iconTable,e)
else
Logger.showTrace("创建头像框失败 playerData.avatar="..c.avatar)
end
end
end
local f=a._dataClass:getRankConfig(a._curIndex or 1)
a._listViewTab.rank:resetData(f)
local h=a._dataClass:getMyRankData(a._curIndex)
local i=h.score or-1
local j=h.rank or 9999
local k=a._dataClass:getRankReward(a._curIndex,j)
a._listViewTab.myReward:resetData(k)
a.panel_myRank:setVisible(j>0)
a.lb_noRank:setVisible(j==0)
a.lb_noReward:setVisible(j==0)
for l=1,#a._scoreWidgetTab do
a._scoreWidgetTab[l].lb_title:setVisible(l==a._curIndex)
a._scoreWidgetTab[l].lb_score:setText(g.util.dealNumToWanStr(i))
end
if j>0 then
if j>3 then
a._myRankWidgetTab[4]:setText(j)
j=4
end
for m=1,#a._myRankWidgetTab do
a._myRankWidgetTab[m]:setVisible(m==j)
end
end
end
_B(_M,"reEnter",3874,"clearWidgetTable",7268) end)
_R("game/modules/activity/activityCounsellorxilian/ActivityCounsellorxilianActTaskPanel",function(...) module(...,_SU"BaseUI",_PS)
ActivityCounsellorxilianActProxy=_RM"activity.activityCounsellorxilian.ActivityCounsellorxilianActProxy"
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TaskCell=_RM"activity.activityCounsellorxilian.cell.TaskCell"
AchievementCell=_RM"activity.activityCounsellorxilian.cell.AchievementCell"
UIEffectUtil=_RU"UIEffectUtil"
baoxiangTX_A_1="common/baoxiangTX_A_1"
function ctor(a,b,c)
super.ctor(a)
a._proxy=ActivityCounsellorxilianActProxy:ins()
a._dataClass=g.mainData.activityCounsellorxilianActData
a._iconTable={}
a._redPointTable={}
a._switchWidgetTab={}
a._curIndex=0
a._listViewTab={}
a._timeAdapter=nil
a._hasInit=false
a._proxy:funcTip("任务/成就界面 ctor")
a:loadRes()
a:dataReady()
end
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_counsellorXilian_taskAchievement")
a:addChild(a.panel)
for b=1,2 do
a._switchWidgetTab[b]={}
a._listViewTab[b]=ListViewWithBaseCellAdapter:new()
end
a._switchWidgetTab[1].btn=a.panel:getUIByName("Button_task")
a._switchWidgetTab[1].lb_normal=a.panel:getUIByName("Label_task_default")
a._switchWidgetTab[1].lb_selected=a.panel:getUIByName("Label_task_select")
a._switchWidgetTab[2].btn=a.panel:getUIByName("Button_achievement")
a._switchWidgetTab[2].lb_normal=a.panel:getUIByName("Label_achievement_default")
a._switchWidgetTab[2].lb_selected=a.panel:getUIByName("Label_achievement_select")
a.tabButton=TabButtonList:new()
a.tabButton:setAllDefaultSound()
local c={}
for d=1,#a._switchWidgetTab do
a._switchWidgetTab[d].lb_selected:setVisible(false)
g.util.addLabelStrokeHex(a._switchWidgetTab[d].lb_selected,"3b302")
g.util.addLabelStrokeHex(a._switchWidgetTab[d].lb_normal,"824b15")
c[a._switchWidgetTab[d].btn]=function()
a:switchWidgetCallback(d)
end
end
a.tabButton:setButtons(c)
a.img_red=a.panel:getUIByName("Image_red")
a.lb_score=a.panel:getUIByName("Label_jifen")
a.progress_score=a.panel:getUIByName("ProgressBar_score")
a.lb_loop_num=a.panel:getUIByName("Label_loop_num")
a.boxList={}
a.labelList={}
a._armature={}
for e=1,a._dataClass:getBoxNum()do
a.boxList[e]=a.panel:getUIByName(string.format("Button_box%d",e))
a.labelList[e]=a.panel:getUIByName(string.format("Label_box%d",e))
a.labelList[e]:setText(a._dataClass.configData.scoreBox[1][e])
if not a._armature[e]then
a._armature[e]=UIEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,0),0,a.boxList[e])
a._armature[e]:setVisible(false)
end
end
a.listViewTask=a.panel:getUIByName("ListView_task")
a._listViewTab[1]:regUI(a.listViewTask,TaskCell,114,5,1,648)
a.listViewAchievement=a.panel:getUIByName("ListView_achievement")
a._listViewTab[2]:regUI(a.listViewAchievement,AchievementCell,74,5,1,648)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.tabButton:setDefaultSelect(a._switchWidgetTab[1].btn)
a:switchWidgetCallback(1)
a._hasInit=true
a:refreshUI()
end
_B(_M,"addRedPoint",6674)
function _creatEventTb(a)
local b={}
for c=1,a._dataClass:getBoxNum()do
b[string.format("Button_box%d",c)]=function()
g.moduleManager.open(g.panelNameConst.activityCounsellorxilianBoxPreviewPanel,{data=a._dataClass.configData,index=c,limit=a._dataClass.configData.scoreBox[1][c]})
end
end
return b
end
function createTabSound(a)
local b={}
for c=1,a._dataClass:getBoxNum()do
b[string.format("Button_box%d",c)]=g.soundConst.SOUND_UI_NORMAL_CLICK
end
return b
end
function addNoter(a)
regNotification(g.noteConst.NOTE_ACTIVITY_HUNSHIXILIAN_ACT_REFRESH_TASKPANEL,function(a,b)
if a._hasInit~=true then
g.alertSuspend:showAlert(lang("translate_3865"))
else
a:refreshUI()
end
end,a)
regNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_TASKPANEL,a.refreshUI,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_ACTIVITY_HUNSHIXILIAN_ACT_REFRESH_TASKPANEL,a)
removeNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_TASKPANEL,a)
end
_B(_M,"createInstance",239,"getName",34)
function dispose(a)
a:removeNoter()
a:removeRedPointIcon()
a:removeRes()
a._switchWidgetTab=nil
a.tabButton:dispose()
a:clearWidgetTable(a._listViewTab)
a._listViewTab=nil
super:dispose()
end
_B(_M,"switchWidgetCallback",6021,"timeChangeCallback",3860,"timeEndCallback",607)
function refreshUI(a)
local b=a._dataClass:getScore()
local c=a._dataClass:getScoreAvailable()
local d=a._dataClass:getBoxNum()
local e=a._dataClass.configData.scoreBox[1]
local f=a._dataClass.configData.box_num_limit*e[d]
a.lb_score:setText(g.util.dealNumToWanStr(b))
local h=1
local i=0
local j=0
local k=100
for l=d,1,-1 do
if c<=e[l]then
h=l
end
end
i=100/d*(h-1)
if h>1 then
j=e[h-1]
end
if c<=f then
k=i+(c-j)/(e[h]-j)*(100/d)
end
a.progress_score:setPercent(k>0 and k or 0)
a.lb_loop_num:setText(string.format("%d",a._dataClass:getCurWheel()))
for m=1,a._dataClass:getBoxNum()do
local n=a._dataClass.configData[string.format("boxIcon%d",m)]
local o=g.mainData.activityCounsellorxilianActData:getScoreAvailable()
local p=a._dataClass.configData.scoreBox[1][m]
if a._dataClass:getBoxReceive(m)then
a.boxList[m]:loadTextureNormal(string.format("%s%s",g.resPathConst.PublicSourceBox,n[3]))
a._armature[m]:setVisible(false)
elseif o>=p then
a.boxList[m]:loadTextureNormal(string.format("%s%s",g.resPathConst.PublicSourceBox,n[2]))
a._armature[m]:setVisible(true)
else
a.boxList[m]:loadTextureNormal(string.format("%s%s",g.resPathConst.PublicSourceBox,n[1]))
a._armature[m]:setVisible(false)
end
end
a:refreshListView(a._curIndex)
a.img_red:setVisible(a._dataClass:hasAvailableTaskReward())
end
function refreshListView(a,b)
local c={}
if b==1 then
a.listViewTask:setVisible(true)
a.listViewAchievement:setVisible(false)
c=a._dataClass:getAllTaskData()
else
a.listViewTask:setVisible(false)
a.listViewAchievement:setVisible(true)
c=a._dataClass:getAllAchievementData()
end
a._proxy:funcTip("刷新 任务/成就 - "..b,c)
a._listViewTab[b]:resetData(c)
end
_B(_M,"reEnter",3157,"clearWidgetTable",7268,"removeRedPointIcon",723)
function loadRes(a)g.assetManager:loadRes(baoxiangTX_A_1)end
function removeRes(a)g.assetManager:removeRes(baoxiangTX_A_1)end end)
_R("game/modules/activity/activityCounsellorxilian/ActivityCounsellorxilianActTotalChargePanel",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TotalChargeCell=_RM"activity.activityCounsellorxilian.cell.TotalChargeCell"
ActivityCounsellorxilianActProxy=_RM"activity.activityCounsellorxilian.ActivityCounsellorxilianActProxy"
_B(_M,"ctor",1613,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_counsellorXilian_total_topUp")
a:addChild(a.panel)
a.ListView_shop=a.panel:getUIByName("ListView_button")
a._listViewRewardAdapter=ListViewWithBaseCellAdapter:new()
a._listViewRewardAdapter:regUI(a.ListView_shop,TotalChargeCell,130,5,1,840,5)
a:refreshUI()
end
function refreshUI(a)
local b=g.mainData.activityCounsellorxilianActData:getTotalRechageList()
a._listViewRewardAdapter:resetData(b)
end
_B(_M,"reEnter",2)
function addNoter(a)
regNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_RECHARGE,a.refreshUI,a)
regNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_FUN_RECHARGE,a.refreshUI,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_RECHARGE,a)
removeNotification(g.noteConst.NOTE_ACTIVITY_COUNSELLORXILIAN_ACT_REFRESH_FUN_RECHARGE,a)
end
_B(_M,"createInstance",239,"removeListView",2115,"dispose",1564) end)
_R("game/modules/activity/activityCounsellorxilian/ActivityCounsellorxilianBoxPreviewPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityVipItem=_RM"activity.actVip.ActivityVipItem"
ActivityCounsellorxilianActProxy=_RM"activity.activityCounsellorxilian.ActivityCounsellorxilianActProxy"
function ctor(a,b,c)
super.ctor(a,b,c)
a._proxy=ActivityCounsellorxilianActProxy:ins()
a.data=c.data
a.index=c.index
a.limit=c.limit
a:_initLayout()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_counsellorXilian_box_reward")
a.lb_title=a.panel:getUIByName("Label_title")
a.listview=a.panel:getUIByName("ListView_show")
a.ima_yilingqu=a.panel:getUIByName("Image_21")
a.button_confirm=a.panel:getUIByName("Button_confirm")
local b=g.mainData.activityCounsellorxilianActData:getScoreAvailable()>=a.limit
a.button_confirm:setTouchEnabled(b)
local c=1
if b then
c=0
end
g.util:shader(a.button_confirm,c)
a:addWidget(a.panel)
a:setOutSideClose(true)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,ActivityVipItem,100,5,1,100,0)
a._listViewAdapter:resetData(a.data[string.format("boxReward%d",a.index)])
a._listViewAdapter:centeringContents()
a:createTitle(a.panel:getUIByName("Panel_des"))
a:refreshUI()
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTitle",7013)
function getTitleStr(a)
if g.mainData.activityCounsellorxilianActData:getScoreAvailable()>=a.limit then
return string.format(lang("translate_4332"),a.data.scoreBox[1][a.index])
else
return string.format(lang("translate_4333"),a.data.scoreBox[1][a.index])
end
end
function refreshUI(a)
local b=g.mainData.activityCounsellorxilianActData:getBoxReceive(a.index)
a.ima_yilingqu:setVisible(b)
a.button_confirm:setVisible(not b)
end
function _creatEventTb(a)
local b={}
b["Button_confirm"]=function()
a._proxy:sendGetBoxRewrd(a.index,a.data[string.format("boxReward%d",a.index)],function()
a:close()
end)
end
return b
end
_B(_M,"createTabSound",1933,"dispose",2062)
function getName(a)return g.panelNameConst.activityCounsellorxilianBoxPreviewPanel end end)
_R("game/modules/activity/activityCounsellorxilian/ActivityCounsellorxilianFunRewardPreviewPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityVipItem=_RM"activity.actVip.ActivityVipItem"
ActivityCounsellorxilianActProxy=_RM"activity.activityCounsellorxilian.ActivityCounsellorxilianActProxy"
function ctor(a,b,c)
super.ctor(a,b,c)
a._proxy=ActivityCounsellorxilianActProxy:ins()
a:_initLayout()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_counsellorXilian_fundBuyTips")
a.listview=a.panel:getUIByName("ListView_rankReward")
a:addWidget(a.panel)
a:setOutSideClose(true)
local b=a:mergeRewards(g.mainData.activityCounsellorxilianActData:getBuyFunReward())
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,ActivityVipItem,100,10,5,100,10)
a._listViewAdapter:resetData(b)
a._listViewAdapter:centeringContents()
local c=g.mainData.activityCounsellorxilianActData.funReader:getRowById(1)
a.Label_num=a.panel:getUIByName("Label_dailyRankRewardName_select")
a.Label_num:setText(string.format(lang("translate_3118"),c.price))
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function _creatEventTb(a)
local b={}
b["Button_dailyRankReward"]=function()
if not g.mainData.activityCounsellorxilianActData:isFunctionOpen()then
return g.alertSuspend:showAlert(lang("translate_4109"))
end
if false then
ConsoleProxy=require("game.modules.console.ConsoleProxy")
local b=string.format("counsellorXiLianBuy %s",50)
ConsoleProxy:ins():sendCommand(b)
else
local c="04"
local d=g.mainData.activityCounsellorxilianActData.funReader:getRowById(1)
local e=d[g.SDKUtil.getPL()]
local f=24
local h=g.databaseManager.payReader:getRowById(e)
local i=50
if g.mainData.bagData:getNumByTempId(h.moneytransferticket)>0 then
a._proxy:useVoucherRequest(i,g.mainData.activityCounsellorxilianActData:getFunReward())
a:close()
return
end
g.SDKUtil.pay(tostring(h.id),tostring(h.consume_money),c,h.title,h.currency_name,h.des,{f,i,e})
end
a:close()
end
return b
end
_B(_M,"createTabSound",1935,"mergeRewards",8064,"dispose",2062)
function getName(a)return g.panelNameConst.activityCounsellorxilianFunRewardPreviewPanel end end)
_R("game/modules/activity/activityCounsellorxilian/cell/AchievementCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityCounsellorxilianActProxy=_RM"activity.activityCounsellorxilian.ActivityCounsellorxilianActProxy"
function ctor(a)
super.ctor(a)
a._proxy=ActivityCounsellorxilianActProxy:ins()
a._iconTable={}
a:initCellUI()
end
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_counsellorXilian_achievementCell")
a:addChild(a.panel)
a.lb_desc=a.panel:getUIByName("Label_desc")
a.lb_times=a.panel:getUIByName("Label_times")
a.lb_jifen=a.panel:getUIByName("Label_jifen")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"_creatEventTb",533,"createTabSound",533)
function setData(a,b,c)
super.setData(a,b,c)
a.lb_desc:setText(b.desc)
a.lb_times:setText(string.format(lang("translate_832"),b.recordNum or 0))
a.lb_jifen:setText(string.format(lang("translate_4334"),b.reward or 0))
end
_B(_M,"dispose",2810,"clearWidgetTable",7268) end)
_R("game/modules/activity/activityCounsellorxilian/cell/ChargeCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityCounsellorxilianActProxy=_RM"activity.activityCounsellorxilian.ActivityCounsellorxilianActProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActBeautyDailyRewardCell=_RM"activity.actWeekly.ActBeautyDailyRewardCell"
_B(_M,"ctor",2349)
function setData(a,b,c)
super.setData(a,b)
a.data=b
a.index=c
a.Label_desc:setText(b.charge_reward_des)
local d=g.mainData.activityCounsellorxilianActData:getBuyRecharge()[tostring(a.data.id)]
local e=lang("friend_5")
if b.type==2 then
a.Label_limit_num:setText(string.format(lang("translate_4335"),d,b.charge_buy_times))
e=string.format(lang("translate_3118"),b.price)
end
a.Label_num:setText(e)
a.Label_limit_num:setVisible(b.type==2)
a.Image_sold_out:setVisible(d>=b.charge_buy_times)
a.Button_buy:setVisible(d<b.charge_buy_times)
a._listViewRewardAdapter:resetData(b.charge_reward_content)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_counsellorXilian_chargeCell")
a:addChild(a.panel)
a.Label_desc=a.panel:getUIByName("Label_des")
a.Label_limit_num=a.panel:getUIByName("Label_limit_num")
a.Button_buy=a.panel:getUIByName("Button_buy")
a.Image_sold_out=a.panel:getUIByName("Image_sold_out")
a.Label_num=a.panel:getUIByName("Label_num")
a.ListView_reward=a.panel:getUIByName("ListView_reward")
a._listViewRewardAdapter=ListViewWithBaseCellAdapter:new()
a._listViewRewardAdapter:regUI(a.ListView_reward,ActBeautyDailyRewardCell,70,5,1,400,5)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabSound",1924,"createEventTable",2605)
function purchaseCallF(a)
if not g.mainData.activityCounsellorxilianActData:isFunctionOpen()then
return g.alertSuspend:showAlert(lang("translate_4109"))
end
if a.data.type==1 then
return a.proxy:receiveFreeReward(a.data.id,a.data.charge_reward_content)
end
if false then
ConsoleProxy=require("game.modules.console.ConsoleProxy")
local b=string.format("counsellorXiLianBuy %s",a.data.id)
ConsoleProxy:ins():sendCommand(b)
else
local c="04"
local d=a.data[g.SDKUtil.getPL()]
local e=24
local f=g.databaseManager.payReader:getRowById(d)
if g.mainData.bagData:getNumByTempId(f.moneytransferticket)>0 then
return a.proxy:useVoucherRequest(a.data.id,a.data.charge_reward_content)
end
g.SDKUtil.pay(tostring(f.id),tostring(f.consume_money),c,f.title,f.currency_name,f.des,{e,a.data.id,d})
end
end
_B(_M,"removeListView",1064,"dispose",989) end)
_R("game/modules/activity/activityCounsellorxilian/cell/FunCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityCounsellorxilianActProxy=_RM"activity.activityCounsellorxilian.ActivityCounsellorxilianActProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
FunIconCell=_RM"activity.activityCounsellorxilian.cell.FunIconCell"
FunIconCell1=_RM"activity.activityCounsellorxilian.cell.FunIconCell1"
function ctor(a)
super.ctor(a)
a.proxy=ActivityCounsellorxilianActProxy:ins()
a:initLayout()
end
function setData(a,b,c)
super.setData(a,b)
a.data=b
a.index=c
a.Label_lv:setText(string.format(lang("ui_4345"),a.data.day))
a.canTouch=g.mainData.activityCounsellorxilianActData:getCurDay()>=a.data.day
a.Panel_lock:setVisible(not a.canTouch)
a._listViewRewardAdapter:resetData(a:_dealRewardData(b.reward1))
a._listViewRewardAdapter1:resetData(a:_dealRewardData(b.reward2))
end
function _dealRewardData(a,b)
local c={}
for d,e in ipairs(b)do
table.insert(c,{e,a.data})
end
return c
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_counsellorXilian_fundCell")
a:addChild(a.panel)
a.Label_lv=a.panel:getUIByName("Label_lv")
a.Panel_lock=a.panel:getUIByName("Panel_lock")
a.ListView_reward=a.panel:getUIByName("ListView_reward")
a._listViewRewardAdapter=ListViewWithBaseCellAdapter:new()
a._listViewRewardAdapter:regUI(a.ListView_reward,FunIconCell1,70,5,1,80,5)
a.ListView_reward1=a.panel:getUIByName("ListView_reward1")
a._listViewRewardAdapter1=ListViewWithBaseCellAdapter:new()
a._listViewRewardAdapter1:regUI(a.ListView_reward1,FunIconCell,70,5,1,80,5)
end
_B(_M,"removeListView",1064,"dispose",989) end)
_R("game/modules/activity/activityCounsellorxilian/cell/FunIconCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityCounsellorxilianActProxy=_RM"activity.activityCounsellorxilian.ActivityCounsellorxilianActProxy"
function ctor(a)
super.ctor(a)
a.proxy=ActivityCounsellorxilianActProxy:ins()
a:initCellUI()
end
function setData(a,b,c)
super.setData(a,b,c)
a:createIcon(b[1])
local d=g.mainData.activityCounsellorxilianActData:getFunCharge()
a.Image_notUnlock:setVisible(not d)
local e=g.mainData.activityCounsellorxilianActData:getFunReward()
a.Panel_touch:setTouchEnabled(#e>0)
local f=g.mainData.activityCounsellorxilianActData:getFunInfo()["2"][tostring(b[2].id)]
a.Image_claimed:setVisible(f)
local h=g.mainData.activityCounsellorxilianActData:getCurDay()
a.armature:setVisible(#e>0 and b[2].day<=h and d and not f)
end
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_counsellorXilian_FundItem")
a:addChild(a.panel)
a.Image_notUnlock=a.panel:getUIByName("Image_notUnlock")
a.Panel_icon=a.panel:getUIByName("Panel_item")
a.Image_claimed=a.panel:getUIByName("Image_claimed")
a.Panel_touch=a.panel:getUIByName("Panel_touch")
local b=a.Panel_icon:getSize()
a.armature=a:createArmature()
a.armature:setPosition(ccp(b.width/2,b.height/2))
a.Panel_icon:addNode(a.armature)
a.armature:setZOrder(3)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"removeArmature",2235)
function createArmature(a)
local b={}
b.type=g.modelConst.MT_NORMALEFFECT
b.motion_id="touxiangkuang_up"
b.path="MagicEffect/"
tmpa=g.actionDisplayManager:getActionSprite(b)
tmpa:playArmature("touxiangkuang_up")
tmpa:playArmatureWithIndex(0)
tmpa:play()
tmpa:setAnchorPoint(ccp(0.5,0.5))
tmpa:setScale(0.7)
return tmpa
end
function createIcon(a,b)
if a._icon==nil then
local c=g.priceTypeConst.TYPE_3
a._icon=g.priceIconFactory:createIconByTable(b,c,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.Panel_icon:addChild(a._icon)
a._icon:setPosition(ccp(0,0))
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b,false)
end
end
_B(_M,"createTabSound",2006)
function createEventTable(a)
local b={}
b["Panel_touch"]=function()
a.proxy:receiveFunReward()
end
return b
end
_B(_M,"dispose",3070) end)
_R("game/modules/activity/activityCounsellorxilian/cell/FunIconCell1",function(...) module(...,_SM"activity.activityCounsellorxilian.cell.FunIconCell",_PS)
_B(_M,"ctor",223)
function setData(a,b,c)
super.setData(a,b,c)
a:createIcon(b[1])
a.Image_notUnlock:setVisible(false)
local d=g.mainData.activityCounsellorxilianActData:getFunReward()
a.Panel_touch:setTouchEnabled(#d>0)
local e=g.mainData.activityCounsellorxilianActData:getFunInfo()["1"][tostring(b[2].id)]
a.Image_claimed:setVisible(e)
local f=g.mainData.activityCounsellorxilianActData:getCurDay()
a.armature:setVisible(#d>0 and b[2].day<=f and not e)
end end)
_R("game/modules/activity/activityCounsellorxilian/cell/RankDetailCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityCounsellorxilianActProxy=_RM"activity.activityCounsellorxilian.ActivityCounsellorxilianActProxy"
function ctor(a)
super.ctor(a)
a._proxy=ActivityCounsellorxilianActProxy:ins()
a._dataClass=g.mainData.activityCounsellorxilianActData
a._myRankWidgetTab={}
a._iconTable={}
a._scoreWidgetTab={}
a:initCellUI()
end
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_counsellorXilian_rankDetailCell")
a:addChild(a.panel)
for b=1,3 do
a._myRankWidgetTab[b]=a.panel:getUIByName("Image_Rank"..b)
end
a._myRankWidgetTab[4]=a.panel:getUIByName("Label_RankOther")
a.panel_head=a.panel:getUIByName("Panel_head")
a.lb_name=a.panel:getUIByName("Label_name")
a.Panel_zhanli=a.panel:getUIByName("Panel_zhanli")
a.Image_zhanli=a.panel:getUIByName("Image_zhanli")
a.powerNum=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.Panel_zhanli:addChild(a.powerNum)
for c=1,2 do
a._scoreWidgetTab[c]={}
end
a._scoreWidgetTab[1].lb_title=a.panel:getUIByName("Label_scoreTitle")
a._scoreWidgetTab[1].lb_score=a.panel:getUIByName("Label_score")
a._scoreWidgetTab[2].lb_title=a.panel:getUIByName("Label_taolueTitle")
a._scoreWidgetTab[2].lb_score=a.panel:getUIByName("Label_taolue")
a.lb_null=a.panel:getUIByName("Label_null")
a.lb_null:setVisible(false)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function _creatEventTb(a)
local b={}
b["Panel_head"]=function()
local b=g.mainData.userdata
local c=a._dataClass:getPlayerDataByRank(a.data,a.index)
if c.pid and not(c.pid==b.pid and c.server_id==b.server_id)then
local d={}
for e,f in pairs(c)do
d[e]=f
end
d.uname=c.name
g.moduleManager.open(g.panelNameConst.ranklistFiendInfoPanel,d)
end
end
return b
end
_B(_M,"createTabSound",2001)
function setData(a,b,c)
super.setData(a,b,c)
local d=b
a.index=c
Logger.showTrace("\t\t排行榜类型："..d)
local e=c
if e>3 then
a._myRankWidgetTab[4]:setText(e)
e=4
end
for f=1,#a._myRankWidgetTab do
a._myRankWidgetTab[f]:setVisible(f==e)
end
local h=a._dataClass:getPlayerDataByRank(d,c)
a:clearWidgetTable(a._iconTable)
if h.name==nil then
a.lb_name:setVisible(false)
a.Panel_zhanli:setVisible(false)
a.Image_zhanli:setVisible(false)
a.lb_null:setVisible(true)
for i=1,#a._scoreWidgetTab do
a._scoreWidgetTab[i].lb_title:setVisible(false)
end
else
a.lb_name:setVisible(true)
a.Panel_zhanli:setVisible(true)
a.Image_zhanli:setVisible(true)
a.powerNum:setText(g.util.convertNumToShortStr(tonumber(h.fight_force)))
a.lb_name:setText(string.format("%s.%s",h.name,h.server_name))
Logger.showTrace(string.format("\t\t（%s）",string.format("%s.%s",h.name,h.server_name)))
a._proxy.autoSetFontSize(a.lb_name,20)
a.lb_null:setVisible(false)
for j=1,#a._scoreWidgetTab do
a._scoreWidgetTab[j].lb_title:setVisible(j==d)
a._scoreWidgetTab[d].lb_score:setText(h.score or h.strategy)
end
local k=g.userHeadManager:getUserHead(h.pid,nil,100,100,h.utid,h.note_headIcon,h.quality,h.dress_id)
if k~=nil then
k:setAnchorPoint(CCPoint(0,0))
a.panel_head:addNode(k)
table.insert(a._iconTable,k)
else
Logger.showTrace("创建头像失败")
Logger.showTrace(g.util:tableToString(h))
end
local l=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,h.avatar,nil,g.priceTypeConst.TYPE_5)
if l then
l:setHeadFrameId(a.avatar_id,100)
l:setAnchorPoint(CCPoint(0,0))
a.panel_head:addChild(l)
l:setPosition(ccp(50,50))
table.insert(a._iconTable,l)
else
Logger.showTrace("创建头像框失败 playerData.avatar="..h.avatar)
end
end
end
_B(_M,"addNoter",1,"removeNoter",2,"dispose",3976,"clearWidgetTable",7268) end)
_R("game/modules/activity/activityCounsellorxilian/cell/RankRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityCounsellorxilianActProxy=_RM"activity.activityCounsellorxilian.ActivityCounsellorxilianActProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardCell=_RM"activity.activityCounsellorxilian.cell.RewardCell"
function ctor(a)
super.ctor(a)
a._proxy=ActivityCounsellorxilianActProxy:ins()
a._dataClass=g.mainData.activityHunshixilianActData
a._rankWidgetTab={}
a._listView=nil
a:initCellUI()
end
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_counsellorXilian_rankRewardCell")
a:addChild(a.panel)
for b=1,3 do
a._rankWidgetTab[b]=a.panel:getUIByName("Image_Rank"..b)
end
a._rankWidgetTab[4]=a.panel:getUIByName("Label_RankOther")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_rewardList"),RewardCell,60,5,1,60)
a.lb_rankGoal=a.panel:getUIByName("Label_rankGaol")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"_creatEventTb",533,"createTabSound",533,"setData",7610,"addNoter",1,"removeNoter",2,"dispose",2713,"clearWidgetTable",7268) end)
_R("game/modules/activity/activityCounsellorxilian/cell/RewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityCounsellorxilianActProxy=_RM"activity.activityCounsellorxilian.ActivityCounsellorxilianActProxy"
function ctor(a)
super.ctor(a)
a._icon=nil
a:setSize(CCSize(60,60))
end
function setData(a,b,c)
super.setData(a,b,c)
if a._icon then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_2,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a._icon)
end
_B(_M,"dispose",2938) end)
_R("game/modules/activity/activityCounsellorxilian/cell/TaskCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityCounsellorxilianActProxy=_RM"activity.activityCounsellorxilian.ActivityCounsellorxilianActProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardCell=_RM"activity.activityCounsellorxilian.cell.RewardCell"
function ctor(a)
super.ctor(a)
a._proxy=ActivityCounsellorxilianActProxy:ins()
a._dataClass=g.mainData.activityCounsellorxilianActData
a._listView=nil
a._rewardStateTab={}
a:initCellUI()
end
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_counsellorXilian_taskCell")
a:addChild(a.panel)
a.lb_desc=a.panel:getUIByName("Label_desc")
a.lb_progress=a.panel:getUIByName("Label_process")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_reward"),RewardCell,60,5,1,60)
a._rewardStateTab[1]=a.panel:getUIByName("Button_goto")
a._rewardStateTab[2]=a.panel:getUIByName("Button_get")
a._rewardStateTab[3]=a.panel:getUIByName("Image_done")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function _creatEventTb(a)
local b={}
b["Button_get"]=function()
if not a._dataClass:isFunctionOpen()then
g.alertSuspend:showAlert(lang("newYear_5"))
return
elseif a._dataClass:getActivityState()==a._dataClass.STATE_SHOW then
g.alertSuspend:showAlert(lang("translate_3898"))
return
end
local b=a.data.curNum
local c=a.data.taskGoal[#a.data.taskGoal]
if b<c then
g.alertSuspend:showAlert(lang("translate_3858"))
return
end
a._proxy:recvTaskRewardRequest(a.data.id,a.data.reward)
end
b["Button_goto"]=function()
g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_COUNSELLOR_BAG)
end
return b
end
_B(_M,"createTabSound",3360,"setData",6933,"addNoter",1,"removeNoter",2,"dispose",2714,"clearWidgetTable",7268) end)
_R("game/modules/activity/activityCounsellorxilian/cell/TotalChargeCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityCounsellorxilianActProxy=_RM"activity.activityCounsellorxilian.ActivityCounsellorxilianActProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActBeautyDailyRewardCell=_RM"activity.actWeekly.ActBeautyDailyRewardCell"
_B(_M,"ctor",2349)
function setData(a,b,c)
super.setData(a,b)
a.data=b
a.index=c
local d=g.mainData.activityCounsellorxilianActData:getTotalRewardSate(a.data)
local e=g.mainData.activityCounsellorxilianActData:getTotalChargeNum()
a.Label_limit_num:setVisible(d~=1)
a.Label_limit_num:setText(string.format("%d/%d",e,b.total_topUp))
if d~=2 then
a.Label_limit_num:setColor(ccc3(23,141,13))
else
a.Label_limit_num:setColor(ccc3(136,61,11))
end
a.Image_sold_out:setVisible(d==1)
a.Button_buy:setVisible(d==3)
a.Image_pending=a.panel:getUIByName("Image_pending")
a.Image_pending:setVisible(d==2)
a._listViewRewardAdapter:resetData(b.charge_reward_content)
a:createTitle(a.Panel_Location)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_counsellorXilian_total_topUpCell")
a:addChild(a.panel)
a.Panel_Location=a.panel:getUIByName("Panel_Location")
a.Label_limit_num=a.panel:getUIByName("Label_limit_num")
a.Button_buy=a.panel:getUIByName("Button_buy")
a.Image_sold_out=a.panel:getUIByName("Image_sold_out")
a.Image_pending=a.panel:getUIByName("Image_pending")
a.ListView_reward=a.panel:getUIByName("ListView_reward")
a._listViewRewardAdapter=ListViewWithBaseCellAdapter:new()
a._listViewRewardAdapter:regUI(a.ListView_reward,ActBeautyDailyRewardCell,70,5,1,400,5)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTitle",7013)
function getTitleStr(a)return string.format(lang("translate_4353"),a.data.total_topUp)end
_B(_M,"createTabSound",1924)
function createEventTable(a)
local b={}
b["Button_buy"]=function()
a.proxy:receiveTotalReward(a.data.id,a.data.charge_reward_content)
end
return b
end
_B(_M,"removeListView",1064,"dispose",989) end)
_R("game/modules/activity/activityCouplets/ActivityCoupletsBegin",function(...) module(...,seeall("lib.Class"),_PS)
function setPanel(a,b,...)
a.panel=b
a.pl_begin=a.panel:getUIByName("Panel_begin")
a.pl_game=a.panel:getUIByName("Panel_game")
a.panel:getUIByName("Button_begin"):enableTitleStroke(ccc3(0,0,0),1,true)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createEventTable(a)
local b={}
b["Button_begin"]=function()a:gameBegin()end
return b
end
_B(_M,"createTabSound",533)
function gameBegin(a)a.pl_begin:setVisible(false)a.pl_game:setVisible(true)end end)
_R("game/modules/activity/activityCouplets/ActivityCoupletsGame",function(...) module(...,seeall("lib.Class"),_PS)
ActivityCoupletsProxy=_RM"activity.activityCouplets.ActivityCoupletsProxy"
UIEffectUtil=_RU"UIEffectUtil"
function setPanel(a,b,...)
a.panel=b
a.pl_game=a.panel:getUIByName("Panel_game")
a.pl_end=a.panel:getUIByName("Panel_end")
a.lb_progress=a.panel:getUIByName("Label_progress")
a.lb_horizontal_batch=a.panel:getUIByName("Label_horizontal_batch")
a.img_floor={}
a.pl_couplets={}
a.lb_couplets={}
a.img_select={}
a.lb_answer={}
a.pl_answer={}
a.armature={}
for c=1,14 do
a.img_floor[c]=a.panel:getUIByName("Image_floor"..c)
a.img_floor[c]:setVisible(false)
a.pl_couplets[c]=a.panel:getUIByName("Panel_couplets"..c)
a.lb_couplets[c]=a.panel:getUIByName("Label_couplets"..c)
a.img_select[c]=a.panel:getUIByName("Image_select"..c)
a.img_select[c]:setVisible(false)
a.armature[c]=UIEffectUtil:playArmature("chunjieTX_tianchunlian",nil,ccp(0,0),1,a.img_select[c])
end
for d=1,8 do
a.lb_answer[d]=a.panel:getUIByName("Label_answer"..d)
a.pl_answer[d]=a.panel:getUIByName("Panel_answer"..d)
end
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:getUIByName("Button_submit"):enableTitleStroke(ccc3(0,0,0),1,true)
a.proxy=ActivityCoupletsProxy:ins()
a:setData(a.proxy:getQuestionId())
end
function createEventTable(a)
local b={}
for c=1,14 do
b["Panel_couplets"..c]=function()a:selectPanel(c)end
end
for d=1,8 do
b["Panel_answer"..d]=function()a:selectAnswer(d)end
end
b["Button_submit"]=function()a:enterCouplets()end
return b
end
function enterCouplets(a)
if not g.mainData.activityCoupletsData.isTodayFlag then
g.alertSuspend:showAlert(lang("translate_2436"))
return
end
local b={}
for c=1,14 do
if a.emptyIdxs[c]and a.emptyIdxs[c]["answer"]then
if a.emptyIdxs[c]["answer"]==0 then
g.alertSuspend:showAlert(lang("translate_2437"))
return end
table.insert(b,a.emptyIdxs[c]["answer"])
end
end
local d=function(b)
if b=="ok"then
if a.proxy:todayProgressOver()then
a.pl_game:setVisible(false)
a.pl_end:setVisible(true)
else
a:setData(a.proxy:getQuestionId())
end
else
a:clearAnswer()
end
end
a.proxy:answer(b,d)
end
function clearAnswer(a)
for b=1,14 do
if a.emptyIdxs[b]and a.emptyIdxs[b]["answer"]then
if a.emptyIdxs[b]["answer"]~=0 then
local c=a.emptyIdxs[b]["sort"]
if a.gameData["correct_answer"][c]~=a.emptyIdxs[b]["answer"]then
a.lb_couplets[b]:setText(" ")
a.emptyIdxs[b]["answer"]=0
a.img_floor[b]:setVisible(true)
end
end
end
end
a:resetImgSelect()
end
function resetImgSelect(a)
if a.imgIndex~=-1 then
a.img_select[a.imgIndex]:setVisible(false)
end
a.imgIndex=a:getEmptySelectImg()
end
function selectAnswer(a,b)
if a.imgIndex==-1 then return end
local c=a.lb_answer[b]:getStringValue()
a.lb_couplets[a.imgIndex]:setText(c)
a.emptyIdxs[a.imgIndex]["answer"]=b
a.img_floor[a.imgIndex]:setVisible(false)
a.imgIndex=a:getEmptySelectImg()
end
function selectPanel(a,b)
if not a.emptyIndex[b]then return end
if a.imgIndex~=-1 then
a.img_select[a.imgIndex]:setVisible(false)
end
a.img_select[b]:setVisible(true)
a.imgIndex=b
end
_B(_M,"createTabSound",533)
function setData(a,b)
a.correctAnswer={}
a.gameData=a.proxy:getCoupletsById(b)
local c=a.proxy:splitStrToTable(a.gameData["springFestival_couplets"])
for d=1,7 do
a.lb_couplets[d]:setText(c[1][d])
a.lb_couplets[d+7]:setText(c[2][d])
end
for e=1,8 do
a.lb_answer[e]:setText(a.gameData["answer"][e])
end
a.emptyIndex={}
for f=1,14 do
local g=a.lb_couplets[f]:getStringValue()
a.img_floor[f]:setVisible(false)
if g==" "then
a.emptyIndex[f]=true
a.img_floor[f]:setVisible(true)
end
end
a.lb_progress:setText(string.format("%s/%s",a.proxy:getProgress()+1,a.proxy:getProgressMax()))
a.lb_horizontal_batch:setText(a.gameData["horizontal_batch"])
a:recordEmptyIndex()
a.imgIndex=a:getEmptySelectImg()
end
function recordEmptyIndex(a)
a.emptyIdxs={}
local b=1
for c=1,14 do
local d=a.lb_couplets[c]:getStringValue()
if d==" "then
a.emptyIdxs[c]={}
a.emptyIdxs[c]["answer"]=0
a.emptyIdxs[c]["sort"]=b
b=b+1
end
end
end
function getEmptySelectImg(a)
for b=1,14 do
a.img_select[b]:setVisible(false)
local c=a.lb_couplets[b]:getStringValue()
if c==" "then
a.img_select[b]:setVisible(true)
return b
end
end
return-1
end end)
_R("game/modules/activity/activityCouplets/ActivityCoupletsGameEnd",function(...) module(...,seeall("lib.Class"),_PS)
function setPanel(a,b,...)a.panel=b end end)
_R("game/modules/activity/activityCouplets/ActivityCoupletsPanel",function(...) module(...,_SM"activity.item.ActivityCommonItem",_PS)
ActivityCoupletsProxy=_RM"activity.activityCouplets.ActivityCoupletsProxy"
ActivityCoupletsBegin=_RM"activity.activityCouplets.ActivityCoupletsBegin"
ActivityCoupletsGame=_RM"activity.activityCouplets.ActivityCoupletsGame"
ActivityCoupletsGameEnd=_RM"activity.activityCouplets.ActivityCoupletsGameEnd"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
chunjieTX_tianchunlian="common/chunjieTX_tianchunlian"
function ctor(a,b,...)
super.ctor(a)
g.assetManager:loadRes(chunjieTX_tianchunlian)
a.proxy=ActivityCoupletsProxy:ins()
a:initlayout()
a:refreshPanel()
a:addBindable()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_couplets")
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.pl_begin=a.panel:getUIByName("Panel_begin")
a.pl_game=a.panel:getUIByName("Panel_game")
a.pl_end=a.panel:getUIByName("Panel_end")
a.Label_time=a.panel:getUIByName("Label_activityTime")
a.dbData=a.proxy.db
local b=a.dbData.endTime-g.timeManager:getServerTime()
if b>0 then
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(b)
else
a.Label_time:setText(string.format(lang("activity_3"),g.timeUtil:getDayTimeStringBySecond(0)))
end
end
_B(_M,"_lessTimerChangeFunc",1049,"_lessTimerComplete",2120)
function addBindable(a)
g.mainData.activityCoupletsData:bindSetter("isTodayFlag",a.refreshPanel,a)
end
function removeBindable(a)g.mainData.activityCoupletsData:unbindSetter("isTodayFlag",a)end
function refreshPanel(a,b)
if not b then
g.bindableDataChecker:checkDataAvialable(function()a:setPanelShow()end,{g.mainData.activityCoupletsData})
end
end
function createEventTable(a)
local b={}
b["Button_explain"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,63)end
b["Button_reward_preview"]=function()g.moduleManager.open(g.panelNameConst.activityRewardPreviewPanel,{data=a.proxy.rewardData})end
return b
end
function createTabSound(a)
local b={}
b["Button_explain"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_reward_preview"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function setPanelShow(a)
local b=a.proxy:getProgress()==0
a.pl_begin:setVisible(b)
a.pl_game:setVisible(not b)
a.pl_end:setVisible(false)
if a.proxy:todayProgressOver()then
a.pl_begin:setVisible(false)
a.pl_game:setVisible(false)
a.pl_end:setVisible(true)
end
ActivityCoupletsBegin:setPanel(a.panel)
ActivityCoupletsGame:setPanel(a.panel)
ActivityCoupletsGameEnd:setPanel(a.panel)
end
function dispose(a)
a:removeBindable()
a.proxy:resetRp()
if a._timeLblAdapter then
a._timeLblAdapter:dispose()
a._timeLblAdapter=nil
end
g.assetManager:removeRes(chunjieTX_tianchunlian)
super.dispose(a)
end end)
_R("game/modules/activity/activityCouplets/ActivityCoupletsProxy",function(...) module(...,_SC"BaseProxy",_PS)
function toString(a)return"ActivityCoupletsProxy"end
_ins=nil
_B(_M,"ins",951)
function ctor(a,b,...)
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_COUPLETS)
a.rewardData={}
for c,d in ipairs(a.db:getAllIds())do
table.insert(a.rewardData,a.db:getRowById(d))
end
end
function getProgress(a)return g.mainData.activityCoupletsData["reward"]end
function getProgressMax(a)return#g.mainData.activityCoupletsData["today"]end
function addProgress(a,b)
g.mainData.activityCoupletsData["reward"]=g.mainData.activityCoupletsData["reward"]+1
end
function getCoupletsById(a,b)
local c=g.databaseManager.activityCoupletsReader:getRowById(b)
return c
end
function todayProgressOver(a,b,...)return a:getProgress()>=a:getProgressMax()end
function splitStrToTable(a,b)
local c={}
local d={}
for e,f in ipairs(b)do
c[e]=a:fillContent(f)
d[e]=g.stringUtil.utfStrToTable(c[e])
end
return d
end
function testFillContent(a,b)
a.count={}
a.tab={}
for c,d in ipairs(a.test)do
a.count[c]=a:fillContent(d)
a.tab[c]=g.stringUtil.utfStrToTable(a.count[c])
end
end
function fillContent(a,b)
local c="%[empty%]"
local d=string.gsub(b,c," ")
return d
end
function answer(a,b,c)
local d=function(d,e)a:onAnswer(d,e,b,c)end
g.network:sendMsg("activityFestivalCouplet.answer",d,{b})
end
function onAnswer(a,b,c,d,e)
if b=="ok"then
a:addProgress(1)
if a:todayProgressOver()then
a:getTodayReward()
a:resetRp()
end
g.alertSuspend:showAlert(lang("translate_2438"))
else
g.alertSuspend:showAlert(lang("translate_2439"))
end
if e then e(b)end
end
function getQuestionId(a)
local b=g.mainData.activityCoupletsData["today"]
local c=a:getProgress()+1
if b[c]then
return b[c]
end
return b[#b]
end
function resetRp(a)
g.mainData.activityCoupletsData:setfirstRed(false)
g.mainData.activityCoupletsData:getRedPoint()
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_58]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_58)
end
function getTodayReward(a)
local b=g.timeUtil:getToday0AmTimeStamp(a.db.startTime)
local c=g.timeManager:getServerTime()-b
local d=math.ceil(c/86400)
a.reward=a.db:getRowById(d)["reward"]
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
end end)
_R("game/modules/activity/activityFantasyTreasure/ActivityFantasyTreasureMainPanel",function(...) module(...,_SU"BasePanel",_PS)
ActivityFantasyTreasureProxy=_RM"activity.activityFantasyTreasure.ActivityFantasyTreasureProxy"
TabButtonList=_RU"TabButtonList"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TreasureInfoCell=_RM"activity.activityFantasyTreasure.TreasureInfoCell2"
function ctor(a,b,c)
super.ctor(a)
a._proxy=ActivityFantasyTreasureProxy:ins()
a._dataClass=g.mainData.activityFantasyTreasureData
a._tempWidgetTable={}
a._listView=nil
a._infoPanelTab={}
a._infoItemTab={}
a._posTab={}
a._proxy:checkDataAvialable(function()
a:dataReady()
end)
end
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_dream_main")
a:addWidget(a.panel)
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_24"),TreasureInfoCell,140,0,1,540)
a._timeAdapter=LessTimeLabelAdapter:new()
a._timeAdapter:regInfo(a.panel:getUIByName("Label_activityTime"),a.timeChangeCallback,a,a.timeEndCallback,a)
a.img_soldOut=a.panel:getUIByName("Image_shouqing")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:refreshUI()
end
function _creatEventTb(a)
local b={}
b["Button_exit"]=function()
a:close()
end
b["Button_introduction"]=function()
g.moduleManager.open(g.panelNameConst.introductionPanel,132)
end
return b
end
_B(_M,"createTabSound",3354)
function addNoter(a)
regNotification(g.noteConst.NOTE_ACTIVITY_FANTASYTREASURE_REFRESH,a.payCallback,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_ACTIVITY_FANTASYTREASURE_REFRESH,a)
end
function getName(a)return g.panelNameConst.activityFantasyTreasureMainPanel end
function dispose(a)
a:removeNoter()
a._proxy:clearWidgetTable(a._tempWidgetTable)
a._tempWidgetTable=nil
a._listView:dispose()
a._timeAdapter:dispose()
super:dispose()
end
_B(_M,"timeChangeCallback",1610,"timeEndCallback",162)
function payCallback(a,b)local c=b.data a:refreshUI()end
function refreshUI(a)
a._timeAdapter:setLessTime(a._dataClass:getRemainTime())
local b=a._dataClass:getShowIdTab()
a._listView:resetData(b)
a.img_soldOut:setVisible(b[1]==nil)
end
_B(_M,"createWidgetTable",3512) end)
_R("game/modules/activity/activityFantasyTreasure/ActivityFantasyTreasureProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)a._dataClass=g.mainData.activityFantasyTreasureData super.ctor(a)end
function essentialData(a)return{g.mainData.activityFantasyTreasureData}end
_B(_M,"_moduleRequestMethodName",279)
function getInfo(a,b)
g.network:sendMsg(a:_moduleRequestMethodName(),function(b,c)
a._dataClass:parseData(b)
if a._dataClass:checkErrorStr(b)then
end
end,{})
end
function receiveRewardRequest(a,b,c)
local d=function(d)
a._dataClass._lockId=nil
if d=="ok"then
a._dataClass:receiveTreasureSetData(b)
if c then c()end
elseif type(d)=="string"then
local e={}
e["close"]=lang("newYear_5")
e["fail"]=lang("translate_4240")
g.alertSuspend:showAlert(e[d]or d)
end
end
a._dataClass._lockId=b
g.network:sendMsg(g.netConst.CS_ACTIVITYFANTASYTREASURE_RECEIVEREWARD,d,{b})
end
function useVoucherRequest(a,b,c)
local d=function(a)
if a=="ok"then
elseif type(a)=="string"then
local b={}
b["close"]=lang("newYear_5")
b["fail"]=lang("translate_3595")
g.alertSuspend:showAlert(b[a]or a)
end
end
g.network:sendMsg(g.netConst.CS_ACTIVITYFANTASYTREASURE_USEVOUCHER,d,{b})
end
_B(_M,"clearWidgetTable",7268) end)
_R("game/modules/activity/activityFantasyTreasure/RewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)SIZE={50,60,70,80,100,35,90}
_B(_M,"ctor",6298)
function setData(a,b,c)
super.setData(a,b,c)
if a._icon then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a._markImg=nil
end
a._icon=g.priceIconFactory:createIconByTable(b,a._sizeType,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a._icon)
if a._hasMark then
if a._markImg==nil then
a._markImg=ImageView:create()
a._markImg:setAnchorPoint(CCPoint(0.5,0.5));
a._markImg:loadTexture(a._markRes)
local d=SIZE[a._sizeType]
a._markImg:setPosition(ccp(d/2,d/2))
a._icon:addChild(a._markImg)
end
if a._markFunc~=nil and a._markImg then
a._markImg:setVisible(a._markFunc())
else
a:refreshMark()
end
end
end
_B(_M,"refreshMark",2)
function dispose(a)
if a._markImg then
a._markImg:removeFromParentAndCleanup(true)
a._markImg=nil
end
if a._icon then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
super:dispose()
end end)
_R("game/modules/activity/activityFantasyTreasure/TreasureInfoCell2",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityFantasyTreasureProxy=_RM"activity.activityFantasyTreasure.ActivityFantasyTreasureProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardCell=_RM"activity.activityFantasyTreasure.RewardCell"
function ctor(a)
super.ctor(a)
a._proxy=ActivityFantasyTreasureProxy:ins()
a._dataClass=g.mainData.activityFantasyTreasureData
a._id=1
a._hasReceived=false
a:initCellUI()
end
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_dream_item")
a:addChild(a.panel)
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_9"),nil,80,5,1,80)
a._listView:regCellCreater(function()
local b=a._listView:getCellByCellTypeFromPool("RewardCell"..a._id)
if b~=nil then
return b
end
b=RewardCell:new(4,true,g.resPathConst.PublicSourceIcon.."public_icon_gou.png",function()
return a._hasReceived
end)
b:setCellType("RewardCell"..a._id)
return b
end,a)
a.btn_free=a.panel:getUIByName("Button_free")
a.btn_buy=a.panel:getUIByName("Button_spend")
a.lb_price=a.panel:getUIByName("Label_spend")
g.util.addLabelStrokeHex(a.lb_price,"b43d00",2)
a.img_finished=a.panel:getUIByName("Image_get")
a.img_bg=a.panel:getUIByName("Image_leftbg")
a.img_down=a.panel:getUIByName("Image_down")
a.img_cur=a.panel:getUIByName("Image_on")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function _creatEventTb(a)
local b={}
b["Button_free"]=function()
local b=a._dataClass:getCurRewardId()
if a._id>b then
g.alertSuspend:showAlert(lang("translate_4239"))
return
end
if g.util:checkBagsFullByRewards(a._data.charge_reward_content)then
return
end
a._proxy:receiveRewardRequest(a._id)
end
b["Button_spend"]=function()
local b=a._dataClass:getCurRewardId()
if a._id>b then
g.alertSuspend:showAlert(lang("translate_4239"))
return
end
if g.util:checkBagsFullByRewards(a._data.charge_reward_content)then
return
end
a:buyCallback()
end
return b
end
function createTabSound(a)
local b={}
b["Button_free"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_spend"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function setData(a,b,c)
super.setData(a,b,c)
a._id=b
a._data=a._dataClass._webConfigDbReader:getRowById(a._id)
a.img_down:setVisible(a._id~=a._dataClass:getCurRewardId())
a.img_cur:setVisible(a._id==a._dataClass:getCurRewardId())
a:refreshUI()
end
_B(_M,"addNoter",1,"removeNoter",2,"dispose",1880)
function buyCallback(a,b)
local c=a._data
local d="04"
local e=22
local f=c[g.SDKUtil.getPL()]
local h=g.databaseManager.payReader:getRowById(f)
local i=g.mainData.bagData:getNumByTempId(h.moneytransferticket)
if i>0 then
return a._proxy:useVoucherRequest(c.id)
end
g.SDKUtil.pay(tostring(h.id),tostring(h.consume_money),
d,h.title,h.currency_name,h.des,
{e,c.id,f}
)
end
function refreshUI(a)
a._hasReceived=a._dataClass:hasReceived(a._id)
a._listView:resetData(a._data.charge_reward_content)
a.lb_price:setText(string.format(lang("translate_3118"),a._data.price))
local b=a._dataClass:getCurRewardId()
if a._id<b or b==-1 then
a.img_finished:setVisible(true)
a.btn_free:setVisible(false)
a.btn_buy:setVisible(false)
else
a.img_finished:setVisible(false)
local c
if a._data.pay_type==1 then
a.btn_free:setVisible(true)
a.btn_buy:setVisible(false)
c=a.btn_free
else
a.btn_free:setVisible(false)
a.btn_buy:setVisible(true)
c=a.btn_buy
end
if a._id==b then
g.util:shader(c,0)
else
g.util:shader(c,1)
end
end
end end)
_R("game/modules/activity/activityFestivalCeremony/ActivityFestivalCeremonyItem",function(...) module(...,_SU"BaseUI",_PS)
ActivityFestivalCeremonyProxy=_RM"activity.activityFestivalCeremony.ActivityFestivalCeremonyProxy"
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"createInstance",199)
function ctor(a)
super.ctor(a)
a.proxy=ActivityFestivalCeremonyProxy:ins()
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_festival_ceremony_cell")
a:addChild(a.panel)
a.image_icon=a.panel:getUIByName("Image_icon")
a.image_zhezhao=a.panel:getUIByName("Image_zhezhao")
a.label_des=a.panel:getUIByName("Label_des")
a.image_yilingqu=a.panel:getUIByName("Image_yilingqu")
a.image_lock=a.panel:getUIByName("Image_lock")
a.image_zhezhao:setZOrder(1)
a.image_yilingqu:setZOrder(1)
a.image_lock:setZOrder(1)
a.item_icon=nil
end
function getReward(a,b)
local c=function()
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
if a.fn then a.fn()end
a:createIcon(a.reward)
a:setCellState()
end
a.proxy:doGetReward(b,a.rewardType,c)
end
function setData(a,b,c)
a.reward={}
if a.proxy.REWARD_TYPE_TASK==c then
a.reward=b["dbData"]["activity_reward1"]
elseif a.proxy.REWARD_TYPE_GOLD==c then
a.reward=b["dbData"]["activity_reward2"]
end
a.fn=b["fn"]
a.data=b
a.rewardType=c
a.label_des:setText("LV."..b["dbData"]["activity_level"])
a:createIcon(a.reward)
a:setCellState()
end
function setCellState(a)
local b=a.proxy:getRewardState(a.data["dbData"]["id"],a.rewardType)
if b==0 then
a.image_zhezhao:setVisible(true)
a.image_yilingqu:setVisible(false)
a.image_lock:setVisible(false)
elseif b==1 then
a.image_zhezhao:setVisible(false)
a.image_yilingqu:setVisible(false)
a.image_lock:setVisible(false)
elseif b==2 then
a.image_zhezhao:setVisible(false)
a.image_yilingqu:setVisible(true)
a.image_lock:setVisible(false)
elseif b==3 then
a.image_zhezhao:setVisible(true)
a.image_yilingqu:setVisible(false)
a.image_lock:setVisible(true)
end
end
function createIcon(a,b)
if not b or type(b)~="table"then b={}end
if a.item_icon then
a.item_icon:removeFromParentAndCleanup(true)
a.item_icon=nil
end
if a.rewardEffect then
a.rewardEffect:removeFromParentAndCleanup(true)
a.rewardEffect=nil
end
a.item_icon=g.priceIconFactory:createIconByTable(b[1],g.priceTypeConst.TYPE_3,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
if a.item_icon then
a.image_icon:getParent():addChild(a.item_icon)
a.image_icon:setVisible(false)
local c=a.proxy:getRewardState(a.data["dbData"]["id"],a.rewardType)
if c==1 then
if c==1 then
local d=g.priceTypeConst.getIconWidthByType(g.priceTypeConst.TYPE_3)
a.rewardEffect=UIEffectUtil:playArmature("suimosongliTX_fangkuang",nil,ccp(d/2,d/2),0,a.image_icon:getParent(),1,nil,nil,d/80)
end
a.item_icon:setTouchEnabled(true)
a.item_icon:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
a:getReward(a.data["dbData"]["id"],a.rewardType)
end
end)
end
end
end
_B(_M,"dispose",965) end)
_R("game/modules/activity/activityFestivalCeremony/ActivityFestivalCeremonyPanel",function(...) module(...,_SU"BasePanel",_PS)
ActivityFestivalCeremonyItem=_RM"activity.activityFestivalCeremony.ActivityFestivalCeremonyItem"
ActivityFestivalCeremonyProxy=_RM"activity.activityFestivalCeremony.ActivityFestivalCeremonyProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
BG_RES_PATH=g.resPathConst.Icon.."jieriqingdian/"
TITLE_RES_PATH=g.resPathConst.PublicWordSource
function ctor(a)
a.proxy=ActivityFestivalCeremonyProxy:ins()
a.proxy:checkDataAvialable(function()a:dataReady()end)
end
function dataReady(a)
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_FESTIVAL_CEREMONY)
a:loadRes()
a:initlayout()
a:regNote()
a.nowLevel=1
a.maxLevel=#a.db:getAllIds()
a:showView()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_festival_ceremony_main")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.image_title=a.panel:getUIByName("Image_title")
a.label_actTime_des=a.panel:getUIByName("Label_des1")
a.label_actTime_num=a.panel:getUIByName("Label_countDown")
a.progress_score=a.panel:getUIByName("ProgressBar_13")
a.label_exp=a.panel:getUIByName("Label_exp")
a.label_level=a.panel:getUIByName("Label_lv")
a.image_pic=a.panel:getUIByName("Image_pic")
a.label_taskToScore=a.panel:getUIByName("Label_des10")
a.label_goldToScore=a.panel:getUIByName("Label_des11")
a.label_rechargeGold=a.panel:getUIByName("Label_des9")
a.label_recharge=a.panel:getUIByName("Label_des6")
a.image_goldIcon=a.panel:getUIByName("Image_goldIcon")
a.label_needGold=a.panel:getUIByName("Label_gold")
a.label_reward=a.panel:getUIByName("Label_des7")
a.label_page=a.panel:getUIByName("Label_page")
a.button_lastPage=a.panel:getUIByName("Button_last_page")
a.button_nextPage=a.panel:getUIByName("Button_next_page")
a.image_lastRed=a.panel:getUIByName("Image_lastRed")
a.image_nextRed=a.panel:getUIByName("Image_nextRed")
a.button_recieve=a.panel:getUIByName("Button_recieve")
a.panel_levelReward={}
for b=1,a.proxy.ONE_PAGE_NUM do
local c=a.panel:getUIByName("Panel_pos"..b)
a.panel_levelReward[b]=ActivityFestivalCeremonyItem:new()
c:addChild(a.panel_levelReward[b])
end
a.panel_rechargeReward={}
for d=1,a.proxy.ONE_PAGE_NUM do
local e=a.panel:getUIByName("Panel_top"..d)
a.panel_rechargeReward[d]=ActivityFestivalCeremonyItem:new()
e:addChild(a.panel_rechargeReward[d])
end
g.util.addLabelStroke(a.label_actTime_des,ccc3(35,16,54))
g.util.addLabelStroke(a.label_actTime_num,ccc3(35,16,54))
a:initTimer()
end
function regNote(a)regNotification(g.noteConst.NOTE_FESTIVAL_CEREMONY_REFRESH,a.showView,a)end
function removeNote(a)removeNotification(g.noteConst.NOTE_FESTIVAL_CEREMONY_REFRESH,a)end
_B(_M,"loadRes",622,"removeRes",631)
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_explain"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_last_page"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_next_page"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_recieve"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
function createEventTable(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_explain"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,49)end
b["Button_last_page"]=function()a:onLastPage()end
b["Button_next_page"]=function()a:onNextPage()end
b["Button_recieve"]=function()a:onOneKeyRecieve()end
return b
end
function showView(a)
local b=g.mainData.activityFestivalCeremonyData
local c=b.level+1
if c>a.maxLevel then
c=a.maxLevel
end
a.nowLevel=b.level
local d,e=a.proxy:getScore(b.level)
if e~=0 then
a.progress_score:setPercent(d/e*100)
a.label_exp:setText(d.."/"..e)
else
a.label_exp:setText("max")
a.progress_score:setPercent(100)
end
a.image_title:loadTexture(TITLE_RES_PATH..b.config["title"]..".png")
a.label_level:setText("LV."..b.level)
a.label_taskToScore:setText(string.format(lang("translate_2079"),b.config["integration"],b.config["experience"]))
a.label_goldToScore:setText(string.format(lang("translate_2080"),b.config["gold_experience"]))
local f=a.proxy:getNextRechargeNum()
if f then
a.label_needGold:setText(f)
a.label_rechargeGold:setText(string.format("(%d/%d)",b["recharge_gold"],f))
a.label_reward:setText(lang("translate_2081"))
a.label_recharge:setPositionX(a.label_recharge:getPositionX()-37)
a.image_goldIcon:setPositionX(a.label_recharge:getPositionX()+a.label_recharge:getSize().width+a.image_goldIcon:getSize().width/2+2)
a.label_needGold:setPositionX(a.image_goldIcon:getPositionX()+a.image_goldIcon:getSize().width/2+a.label_needGold:getSize().width/2+2)
a.label_reward:setPositionX(a.label_needGold:getPositionX()+a.label_needGold:getSize().width/2+2)
a.label_rechargeGold:setPositionX(a.label_reward:getPositionX()+a.label_reward:getSize().width+2)
end
a.label_recharge:setVisible(f~=nil)
a.label_needGold:setVisible(f~=nil)
a.label_reward:setVisible(f~=nil)
a.label_rechargeGold:setVisible(f~=nil)
a.image_goldIcon:setVisible(f~=nil)
if a.proxy:checkCanGetReward()then
g.util:shader(a.button_recieve,0)
a.button_recieve:setTouchEnabled(true)
else
g.util:shader(a.button_recieve,1)
a.button_recieve:setTouchEnabled(false)
end
a:changePageButton()
a:updateReward()
a:updateBg()
end
function updateReward(a)
local b=a.proxy:getRewardInfoList(a.nowLevel)
for c=1,a.proxy.ONE_PAGE_NUM do
a.panel_levelReward[c]:setData(b[c],a.proxy.REWARD_TYPE_TASK)
end
for d=1,a.proxy.ONE_PAGE_NUM do
a.panel_rechargeReward[d]:setData(b[d],a.proxy.REWARD_TYPE_GOLD)
end
end
function updateBg(a)
local b=a.proxy:getNowLevelImage(a.nowLevel)
if b and b~=""then
a.image_pic:loadTexture(BG_RES_PATH..b..".jpg")
end
end
function initTimer(a)
a.actTimer=LessTimeLabelAdapter:new()
a.actTimer:regInfo(a.label_actTime_num,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a.actTimer:setLessTime(a.db.endTime-g.timeManager:getServerTime())
end
_B(_M,"_lessTimerChangeFunc",1858)
function _lessTimerComplete(a)
if a.actTimer then
a.actTimer:dispose()
a.actTimer=nil
end
end
function changePageButton(a)
if a.nowLevel<=a.proxy.ONE_PAGE_NUM then
a.button_lastPage:setVisible(false)
else
a.button_lastPage:setVisible(true)
end
if a.nowLevel>a.maxLevel-a.proxy.ONE_PAGE_NUM then
a.button_nextPage:setVisible(false)
else
a.button_nextPage:setVisible(true)
end
local b,c=a.proxy:getPageRed(a.nowLevel)
a.image_lastRed:setVisible(b)
a.image_nextRed:setVisible(c)
local d=1
if a.nowLevel>a.proxy.ONE_PAGE_NUM then
d=math.ceil(a.nowLevel/a.proxy.ONE_PAGE_NUM)
end
a.label_page:setText(string.format(lang("mineCs_27"),d))
end
function onLastPage(a)
if a.nowLevel>a.proxy.ONE_PAGE_NUM then
a.nowLevel=a.nowLevel-a.proxy.ONE_PAGE_NUM
a:updateReward()
a:updateBg()
a:changePageButton()
end
end
function onNextPage(a)
if a.nowLevel<=a.maxLevel-a.proxy.ONE_PAGE_NUM then
if a.nowLevel==0 then
a.nowLevel=1
end
a.nowLevel=a.nowLevel+a.proxy.ONE_PAGE_NUM
a:updateReward()
a:updateBg()
a:changePageButton()
end
end
function onOneKeyRecieve(a)a.proxy:doOneKeyGetReward()end
function getName(a)return g.panelNameConst.activityFestivalCeremonyPanel end
function dispose(a)
a.proxy=nil
a:removeNote()
a:removeRes()
a:_lessTimerComplete()
super.dispose(a)
end end)
_R("game/modules/activity/activityFestivalCeremony/ActivityFestivalCeremonyProxy",function(...) module(...,_SC"BaseProxy",_PS)
ONE_PAGE_NUM=5
REWARD_TYPE_TASK=1
REWARD_TYPE_GOLD=2
_ins=nil
_B(_M,"ins",951,"ctor",1011)
function essentialData(a)return{g.mainData.activityFestivalCeremonyData}end
function doGetReward(a,b,c,d)
if not g.mainData.activityFestivalCeremonyData:checkIsOpen()then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
local e=g.mainData.activityFestivalCeremonyData.rewardInfoList[b]
local f={}
if REWARD_TYPE_TASK==c then
f=e["dbData"]["activity_reward1"]
elseif REWARD_TYPE_GOLD==c then
f=e["dbData"]["activity_reward2"]
end
if g.util:checkBagsFullByRewards(f)then return end
local h=function(e,f)a:onReceiveReward(e,f,b,c,d)end
if REWARD_TYPE_TASK==c then
g.network:sendMsg(g.netConst.CS_ACT_FESTIVAL_CEREMONY_GETSCOREREWARD,h,{b})
elseif REWARD_TYPE_GOLD==c then
g.network:sendMsg(g.netConst.CS_ACT_FESTIVAL_CEREMONY_GETRECHARGEREWARD,h,{b})
end
end
function onReceiveReward(a,b,c,d,e,f)
if b=="ok"then
if REWARD_TYPE_TASK==e then
g.mainData.activityFestivalCeremonyData:receiveScoreReward(d)
elseif REWARD_TYPE_GOLD==e then
g.mainData.activityFestivalCeremonyData:receiveRechargeReward(d)
end
g.mainData.activityFestivalCeremonyData:updateRedState()
if f then f()end
elseif b=="time"then
g.alertSuspend:showAlert(lang("activity_10"))
end
end
function checkCanGetReward(a)
local b=g.mainData.activityFestivalCeremonyData.rewardInfoList
for c,d in ipairs(b)do
if a:getRewardState(c,REWARD_TYPE_TASK)==1 or a:getRewardState(c,REWARD_TYPE_GOLD)==1 then
return true
end
end
return false
end
function doOneKeyGetReward(a,b)
if not g.mainData.activityFestivalCeremonyData:checkIsOpen()then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
if not a:checkCanGetReward()then
g.alertSuspend:showAlert(lang("translate_2661"))
return
end
g.network:sendMsg(g.netConst.CS_ACT_FESTIVAL_CEREMONY_ONEKEYFETCHREWARD,function(b,c)a:onOneKeyReciveReward(b,c)end)
end
function onOneKeyReciveReward(a,b,c,d)
if b=="ok"then
local e=g.mainData.activityFestivalCeremonyData.rewardInfoList
local f=g.mainData.activityFestivalCeremonyData.data["score_num"]
local h=g.mainData.activityFestivalCeremonyData.recharge_gold
local i={}
for j,k in ipairs(e)do
if a:getRewardState(j,REWARD_TYPE_TASK)==1 then
table.insert(i,k["dbData"]["activity_reward1"][1])
g.mainData.activityFestivalCeremonyData:receiveScoreReward(j)
end
if a:getRewardState(j,REWARD_TYPE_GOLD)==1 then
table.insert(i,k["dbData"]["activity_reward2"][1])
g.mainData.activityFestivalCeremonyData:receiveRechargeReward(j)
end
end
local l=g.util:mergeRewards(i)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,l)
g.rewardManager:addRewardsByFixTb(l,false)
g.mainData.activityFestivalCeremonyData:updateRedState()
sendNotification(g.noteConst.NOTE_FESTIVAL_CEREMONY_REFRESH)
if d then d()end
end
end
function getRewardInfoList(a,b)
if b==0 then
b=1
end
local c=math.ceil(b/ONE_PAGE_NUM)
local d={}
for e=(c-1)*ONE_PAGE_NUM+1,c*ONE_PAGE_NUM do
table.insert(d,g.mainData.activityFestivalCeremonyData.rewardInfoList[e])
end
return d
end
function getPageRed(a,b)
local c,d=false,false
local e=g.mainData.activityFestivalCeremonyData
local f=math.ceil(b/ONE_PAGE_NUM)
for h,i in ipairs(e.rewardInfoList)do
if h<=(f-1)*ONE_PAGE_NUM then
if not c then
c=e:getRedState(h)
end
elseif h>=f*ONE_PAGE_NUM+1 then
if not d then
d=e:getRedState(h)
end
end
end
return c,d
end
function getRewardState(a,b,c)
local d=g.mainData.activityFestivalCeremonyData.rewardInfoList[b]
if not d then return 0 end
if REWARD_TYPE_TASK==c then
if d["scoreReward"]then
return 2
elseif g.mainData.activityFestivalCeremonyData.level>=b then
return 1
end
elseif REWARD_TYPE_GOLD==c then
if d["rechargeReward"]then
return 2
elseif g.mainData.activityFestivalCeremonyData.recharge_gold<d["dbData"]["recharge_gold"]then
return 3
elseif g.mainData.activityFestivalCeremonyData.level>=b then
return 1
end
end
return 0
end
function getScore(a,b)
local c,d=0,0
if b>=#g.mainData.activityFestivalCeremonyData.dbData:getAllIds()then
return c,d
end
local e=0
if b>0 then
e=g.mainData.activityFestivalCeremonyData.rewardInfoList[b]["dbData"]["activity_exp"]
end
local f=g.mainData.activityFestivalCeremonyData.rewardInfoList[b+1]
c=g.mainData.activityFestivalCeremonyData.data.score_num-e
d=f["dbData"]["activity_exp"]-e
return c,d
end
function getNextRechargeNum(a)
for b,c in ipairs(g.mainData.activityFestivalCeremonyData.rewardInfoList)do
if g.mainData.activityFestivalCeremonyData.recharge_gold<c["dbData"]["recharge_gold"]then
return c["dbData"]["recharge_gold"]
end
end
end
function getNowLevelImage(a,b)
if b==0 then
b=1
end
return g.mainData.activityFestivalCeremonyData.rewardInfoList[b]["dbData"]["bag"]
end end)
_R("game/modules/activity/activityHunshixilianAct/ActivityHunshixilianActBoxDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
ActivityHunshixilianActProxy=_RM"activity.activityHunshixilianAct.ActivityHunshixilianActProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ScoreBoxRewardCell=_RM"activity.activityHunshixilianAct.cell.ScoreBoxRewardCell"
function ctor(a,b,c)
super.ctor(a)
a._proxy=ActivityHunshixilianActProxy:ins()
a._dataClass=g.mainData.activityHunshixilianActData
a._redPointTable={}
a:dataReady()
end
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_hunshixilianAct_scoreBoxDetail")
a:addWidget(a.panel)
a:setOutSideClose(true)
a.panel:getUIByName("Panel_11"):setTouchEnabled(false)
a.listView=a.panel:getUIByName("ListView_2")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.listView,ScoreBoxRewardCell,82,5,1,396)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:refreshUI()
end
_B(_M,"_creatEventTb",533,"createTabSound",533,"addNoter",2,"removeNoter",2)
function getName(a)return g.panelNameConst.activityHunshixilianActBoxDetailPanel end
_B(_M,"dispose",1880,"xxxCallback",2)
function refreshUI(a)local b=a._dataClass:getAllScoreBoxReward()a._listView:resetData(b)end end)
_R("game/modules/activity/activityHunshixilianAct/ActivityHunshixilianActChargePanel",function(...) module(...,_SU"BaseUI",_PS)
ActivityHunshixilianActProxy=_RM"activity.activityHunshixilianAct.ActivityHunshixilianActProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RechargePriceCell=_RM"activity.activityHunshixilianAct.cell.RechargePriceCell"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b,c)
super.ctor(a)
a._proxy=ActivityHunshixilianActProxy:ins()
a._dataClass=g.mainData.activityHunshixilianActData
a._listView=nil
a._redPointTable={}
a._curPriceIndex=0
a._iconTab={}
a._timeAdapter=nil
a._proxy:funcTip("充值界面ctor")
a:dataReady()
end
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_hunshixilianAct_charge")
a:addChild(a.panel)
a.lb_rewardDes=a.panel:getUIByName("Label_rewardDes")
a.lb_limitNum=a.panel:getUIByName("Label_limitNum")
a.btn_buy=a.panel:getUIByName("Button_buy")
a.img_soldOut=a.panel:getUIByName("Image_soldOut")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_button"),RechargePriceCell,103,0,1,98)
local b=a._dataClass:getAllRechargePrice()
a._listView:resetData(b)
a.panel_reward=a.panel:getUIByName("Panel_reward")
a._timeAdapter=LessTimeLabelAdapter:new()
a._timeAdapter:regInfo(a.panel:getUIByName("Label_time"),a.timeChangeCallback,a,a.timeEndCallback,a)
if a._dataClass:getActivityState()==a._dataClass.STATE_NORMAL then
local c=a._dataClass:getRankShowStartTime()
local d=c-g.timeManager:getServerTime()
a._timeAdapter:setLessTime(d)
end
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:switchRechargePriceCallback({data=1})
a:refreshUI()
end
function _creatEventTb(a)
local b={}
b["Button_buy"]=function()
local b=a._dataClass:getRechargeRemainNum(a._curPriceIndex)
if b<=0 then
g.alertSuspend:showAlert(lang("translate_3843"))
return
elseif a._dataClass:getActivityState()==a._dataClass.STATE_SHOW then
g.alertSuspend:showAlert(lang("translate_3896"))
return
end
a._proxy:funcTip("购买礼包 "..a._curPriceIndex)
a.btn_buy:setTouchEnabled(false)
a:buyCallback()
local c=CCArray:create()
c:addObject(CCDelayTime:create(1.3))
c:addObject(CCCallFunc:create(function()
a.btn_buy:setTouchEnabled(true)
end))
local d=CCRepeatForever:create(CCSequence:create(c))
a.btn_buy:runAction(d)
end
return b
end
_B(_M,"createTabSound",1924)
function addNoter(a)
regNotification(g.noteConst.NOTE_ACTIVITY_HUNSHIXILIAN_ACT_SWITCH_RECHARGEPRICE,a.switchRechargePriceCallback,a)
regNotification(g.noteConst.NOTE_ACTIVITY_HUNSHIXILIAN_ACT_REFRESH_RECHARGE,a.refreshUI,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_ACTIVITY_HUNSHIXILIAN_ACT_SWITCH_RECHARGEPRICE,a)
removeNotification(g.noteConst.NOTE_ACTIVITY_HUNSHIXILIAN_ACT_REFRESH_RECHARGE,a)
end
_B(_M,"createInstance",239)
function getName(a)
return"game.modules.activity.activityHunshixilianAct.ActivityHunshixilianActChargePanel"
end
function dispose(a)
a:removeNoter()
a._switchWidgetTab=nil
a._listView:dispose()
a._timeAdapter:dispose()
a:clearWidgetTable(a._iconTab)
a._iconTab=nil
a:clearWidgetTable(a._redPointTable)
a._redPointTable=nil
super:dispose()
end
function switchRechargePriceCallback(a,b)
local c=b.data
a._proxy:funcTip("刷新档位奖励 - "..c)
a._curPriceIndex=c
a._listView:selectedIndex(c,false)
a:refreshUI()
end
function buyCallback(a)
if not a._dataClass:isFunctionOpen()then
g.alertSuspend:showAlert(lang("newYear_5"))
return
end
local b=a._dataClass:getRechargeRemainNum(a._curPriceIndex)
if b<=0 then
g.alertSuspend:showAlert(lang("translate_3457"))
return
end
local c=a._dataClass:getRechargeData(a._curPriceIndex)
local d="04"
local e=16
local f=c[g.SDKUtil.getPL()]
local h=g.databaseManager.payReader:getRowById(f)
local i=g.mainData.bagData:getNumByTempId(h.moneytransferticket)
a._proxy:funcTip(string.format(lang("translate_3846"),f,i))
if i>0 then
return a._proxy:useVoucherRequest(a._curPriceIndex,c.charge_reward_content)
end
a._proxy:funcTip("直购参数",{e,c.id,f})
g.SDKUtil.pay(tostring(h.id),tostring(h.consume_money),
d,h.title,h.currency_name,h.des,
{e,c.id,f}
)
end
_B(_M,"timeChangeCallback",3860,"timeEndCallback",607)
function refreshUI(a)
local b=a._dataClass:getRechargeData(a._curPriceIndex)
a.lb_rewardDes:setText(string.format(lang("translate_3848"),b.price))
local c=a._dataClass:getRechargeRemainNum(a._curPriceIndex)
a.lb_limitNum:setText(string.format(lang("translate_3849"),c,b.charge_buy_times))
if c<=0 then
g.util:shader(a.btn_buy,1)
a.img_soldOut:setVisible(true)
a.btn_buy:setTouchEnabled(false)
else
g.util:shader(a.btn_buy,0)
a.img_soldOut:setVisible(false)
a.btn_buy:setTouchEnabled(true)
end
local d=b.charge_reward_content
a:clearWidgetTable(a._iconTab)
a._proxy:funcTip("档位奖励 - "..a._curPriceIndex,d)
local e=a.panel_reward:getContentSize()
local f=e.width
local h=e.height
local i=f/(#d+1)
for j,k in ipairs(d)do
local l=g.priceIconFactory:createIconByTable(k,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
table.insert(a._iconTab,l)
l:setAnchorPoint(ccp(0.5,0.5))
a.panel_reward:addChild(l)
l:setPosition(ccp(j*i,h*0.5))
end
end
function reEnter(a)a:switchRechargePriceCallback({data=1})a:refreshUI()end
_B(_M,"clearWidgetTable",7268) end)
_R("game/modules/activity/activityHunshixilianAct/ActivityHunshixilianActLinkPanel",function(...) module(...,_SU"BasePanel",_PS)
ActivityHunshixilianActProxy=_RM"activity.activityHunshixilianAct.ActivityHunshixilianActProxy"
function ctor(a,b,c)
super.ctor(a)
a._proxy=ActivityHunshixilianActProxy:ins()
a._dataClass=g.mainData.activityHunshixilianActData
a:dataReady()
end
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_hunshixilianAct_JumpTo")
a:addWidget(a.panel)
a:setOutSideClose(true)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:refreshUI()
end
function _creatEventTb(a)
local b={}
b["Button_goto1_1"]=function()
g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_SOUL_STONE_BAG)
a:close()
end
b["Button_goto2_1"]=function()
g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_SOUL_JADE_BAG)
a:close()
end
return b
end
function createTabSound(a)
local b={}
b["Button_goto1_1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_goto2_1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"addNoter",2,"removeNoter",2)
function getName(a)return g.panelNameConst.activityHunshixilianActLinkPanel end
_B(_M,"dispose",822,"xxxCallback",2,"refreshUI",2) end)
_R("game/modules/activity/activityHunshixilianAct/ActivityHunshixilianActMainPanel",function(...) module(...,_SU"BasePanel",_PS)
ActivityHunshixilianActProxy=_RM"activity.activityHunshixilianAct.ActivityHunshixilianActProxy"
TabButtonList=_RU"TabButtonList"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b,c)
super.ctor(a)
a._proxy=ActivityHunshixilianActProxy:ins()
a._dataClass=g.mainData.activityHunshixilianActData
a._iconTable={}
a._timeAdapterTab={}
a._switchWidgetTab={}
a._functionPanelTab={}
a._curFuncIndex=0
a._curFuncPanel=nil
a._proxy:checkDataAvialable(function()
a:dataReady()
end)
end
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_hunshixilianAct_main")
a:addWidget(a.panel)
for b=1,3 do
a._switchWidgetTab[b]={}
a._functionPanelTab[b]={}
end
a.panel_show=a.panel:getUIByName("Panel_show")
a._functionPanelTab[1].panelName="game.modules.activity.activityHunshixilianAct.ActivityHunshixilianActTaskPanel"
a._functionPanelTab[2].panelName="game.modules.activity.activityHunshixilianAct.ActivityHunshixilianActRankPanel"
a._functionPanelTab[3].panelName="game.modules.activity.activityHunshixilianAct.ActivityHunshixilianActChargePanel"
a._switchWidgetTab[1].btn=a.panel:getUIByName("Button_draw")
a._switchWidgetTab[1].lb_normal=a.panel:getUIByName("Label_drawName")
a._switchWidgetTab[1].lb_selected=a.panel:getUIByName("Label_drawName_select")
a._switchWidgetTab[1].img_red=a.panel:getUIByName("Image_red_draw")
a._switchWidgetTab[2].btn=a.panel:getUIByName("Button_dailyFund")
a._switchWidgetTab[2].lb_normal=a.panel:getUIByName("Label_dailyFundName")
a._switchWidgetTab[2].lb_selected=a.panel:getUIByName("Label_dailyFundName_select")
a._switchWidgetTab[3].btn=a.panel:getUIByName("Button_charge")
a._switchWidgetTab[3].lb_normal=a.panel:getUIByName("Label_chargeName")
a._switchWidgetTab[3].lb_selected=a.panel:getUIByName("Label_chargeName_select")
a.tabButton=TabButtonList:new()
a.tabButton:setAllDefaultSound()
local c={}
for d=1,3 do
a._switchWidgetTab[d].lb_selected:setVisible(false)
local e=a._switchWidgetTab[d].img_red
if e then
e:setVisible(false)
end
c[a._switchWidgetTab[d].btn]=function()
local b=d
if b==2 then
a._proxy:getRankInfoRequest(a,function(c)
if c then
a:switchWidgetCallback(b)
else
a.tabButton:setDefaultSelect(a._switchWidgetTab[a._curFuncIndex].btn)
return
end
end)
else
if a._dataClass:getActivityState()==a._dataClass.STATE_SHOW then
g.alertSuspend:showAlert(lang("translate_3899"))
a.tabButton:setDefaultSelect(a._switchWidgetTab[a._curFuncIndex].btn)
return
end
a:switchWidgetCallback(b)
end
end
end
a.tabButton:setButtons(c)
a.lb_time=a.panel:getUIByName("Label_activityTime")
a._timeAdapterTab.activityTimeAdapter=LessTimeLabelAdapter:new()
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
if a._dataClass:getActivityState()==a._dataClass.STATE_NORMAL then
a.tabButton:setDefaultSelect(a._switchWidgetTab[1].btn)
a:switchWidgetCallback(1)
elseif a._dataClass:getActivityState()==a._dataClass.STATE_SHOW then
a:forceSwitchToRankList()
end
end
function _creatEventTb(a)
local b={}
b["Button_exit"]=function()
a:close()
end
b["Button_introduction"]=function()
g.moduleManager.open(g.panelNameConst.introductionPanel,117)
end
return b
end
_B(_M,"createTabSound",3354)
function addNoter(a)
regNotification(g.noteConst.NOTE_ACTIVITY_HUNSHIXILIAN_ACT_REFRESH_TASKPANEL,a.refreshUI,a)
regNotification(g.noteConst.NOTE_ACTIVITY_HUNSHIXILIAN_ACT_STATE_SHOW,a.forceSwitchToRankList,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_ACTIVITY_HUNSHIXILIAN_ACT_REFRESH_TASKPANEL,a)
removeNotification(g.noteConst.NOTE_ACTIVITY_HUNSHIXILIAN_ACT_STATE_SHOW,a)
end
function getName(a)return g.panelNameConst.activityHunshixilianActMainPanel end
function dispose(a)
a:removeNoter()
a.tabButton:dispose()
a._switchWidgetTab=nil
a:clearWidgetTable(a._timeAdapterTab)
a._timeAdapterTab=nil
a:clearWidgetTable(a._iconTable)
a._iconTable=nil
for b=1,#a._functionPanelTab do
if a._functionPanelTab[b].panel then
a._functionPanelTab[b].panel:dispose()
end
end
a._functionPanelTab=nil
if a._curFuncPanel then
a._curFuncPanel:dispose()
a._curFuncPanel=nil
end
a:clearWidgetTable(a._redPointTable)
a._redPointTable=nil
super:dispose()
end
function switchWidgetCallback(a,b)
if not a._dataClass:isFunctionOpen()then
g.alertSuspend:showAlert(lang("translate_3861"))
a.tabButton:setDefaultSelect(a._switchWidgetTab[a._curFuncIndex].btn)
return
end
Logger.showTrace("\t魂石洗练回馈：切换至 "..b)
a._curFuncIndex=b
for c=1,#a._switchWidgetTab do
a._switchWidgetTab[c].lb_normal:setVisible(c~=a._curFuncIndex)
a._switchWidgetTab[c].lb_selected:setVisible(c==a._curFuncIndex)
end
if a._functionPanelTab[b].panel==nil then
a._functionPanelTab[b].panel=require(a._functionPanelTab[b].panelName):new()
a.panel_show:addChild(a._functionPanelTab[b].panel)
end
if a._curFuncPanel then
a._curFuncPanel:setVisible(false)
end
a._curFuncPanel=a._functionPanelTab[b].panel
a._curFuncPanel:setVisible(true)
a._curFuncPanel:reEnter()
a:refreshUI()
end
function refreshUI(a)
local b=a._dataClass:isScoreBoxAvailable()or false
local c=a._dataClass:hasAvailableTaskReward()or false
local d=b or c
a._proxy:funcTip("页签红点",{b,c,d})
a._switchWidgetTab[1].img_red:setVisible(d)
end
function forceSwitchToRankList(a)
a._proxy:getRankInfoRequest(a,function(b)
if b then
a.tabButton:setDefaultSelect(a._switchWidgetTab[2].btn)
g.alertSuspend:showAlert(lang("translate_3900"))
a:switchWidgetCallback(2)
else
g.alertSuspend:showAlert(lang("translate_3901"))
end
end)
end
_B(_M,"clearWidgetTable",7268) end)
_R("game/modules/activity/activityHunshixilianAct/ActivityHunshixilianActProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.activityHunshixilianActData}end
function _moduleRequestMethodName(a)return g.netConst.CS_ACTIVITYHUNSHIXILIAN_ACT_GETINFO end
function getRankInfoRequest(a,b,c)
g.network:sendMsg(g.netConst.CS_ACTIVITYHUNSHIXILIAN_ACT_GET_RANKLIST,function(a,b)
g.mainData.activityHunshixilianActData:parseRankListData(a)
local d=g.mainData.activityHunshixilianActData:checkErrorStr(a)
if c then
c(d)
end
end,{})
end
function recvScoreBoxRequest(a,b)
local c,d,e=g.mainData.activityHunshixilianActData:getAllAvailableScoreBoxData()
if g.mainData.bagData:bagIsFullByBagReward(d)then
g.alertSuspend:showAlert(lang("translate_1569"))
return
end
local f=function(a,f)
if a=="ok"then
g.mainData.activityHunshixilianActData:recvScoreBox(c,e)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)
sendNotification(g.noteConst.NOTE_ACTIVITY_HUNSHIXILIAN_ACT_REFRESH_TASKPANEL)
if b then b()end
end
end
g.network:sendMsg(g.netConst.CS_ACTIVITYHUNSHIXILIAN_ACT_REC_SCOREBOX,f)
end
function recvTaskRewardRequest(a,b,c,d)
a:funcTip("领取任务奖励 "..b,c)
local e={b}
if g.mainData.bagData:bagIsFullByBagReward(c)then
g.alertSuspend:showAlert(lang("translate_1569"))
return
end
local f=function(a)
if a=="ok"then
g.mainData.activityHunshixilianActData:recvTaskReward(b)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)
sendNotification(g.noteConst.NOTE_ACTIVITY_HUNSHIXILIAN_ACT_REFRESH_TASKPANEL)
if d then d()end
end
end
g.network:sendMsg(g.netConst.CS_ACTIVITYHUNSHIXILIAN_ACT_REC_TASKREWARD,f,e)
end
function useVoucherRequest(a,b,c)
if not g.mainData.activityHunshixilianActData:isFunctionOpen()then
g.alertSuspend:showAlert(lang("translate_2430"))
return
end
if g.mainData.bagData:bagIsFullByBagReward(c)then
g.alertSuspend:showAlert(lang("translate_1569"))
return
end
local d=function(a,b)
if a=="ok"then
elseif a~=nil then
g.alertSuspend:showAlert(lang("translate_3856")..a)
end
end
g.network:sendMsg(g.netConst.CS_ACTIVITYHUNSHIXILIAN_ACT_USEVOUCHER,d,{b})
end
_B(_M,"funcTip",103,"autoSetFontSize",7664) end)
_R("game/modules/activity/activityHunshixilianAct/ActivityHunshixilianActRankDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
ActivityHunshixilianActProxy=_RM"activity.activityHunshixilianAct.ActivityHunshixilianActProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RankDetailCell=_RM"activity.activityHunshixilianAct.cell.RankDetailCell"
function ctor(a,b,c)
super.ctor(a)
a._proxy=ActivityHunshixilianActProxy:ins()
a._dataClass=g.mainData.activityHunshixilianActData
a._iconTable={}
a._redPointTable={}
a._scoreWidgetTab={}
a._myRankWidgetTab={}
a._listView={}
a._curIndex=c[1]
a:dataReady()
end
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_hunshixilianAct_rankDetail")
a:addWidget(a.panel)
a:setOutSideClose(true)
a.lb_name=a.panel:getUIByName("Label_name")
a.panel_head=a.panel:getUIByName("Panel_head")
for b=1,3 do
a._myRankWidgetTab[b]=a.panel:getUIByName("Image_Rank"..b)
end
a._myRankWidgetTab[4]=a.panel:getUIByName("Label_RankOther")
a._myRankWidgetTab[5]=a.panel:getUIByName("Label_WeiShangBang")
for c=1,2 do
a._scoreWidgetTab[c]={}
end
a._scoreWidgetTab[1].lb_title=a.panel:getUIByName("Label_scoreTitle")
a._scoreWidgetTab[1].lb_score=a.panel:getUIByName("Label_score")
a._scoreWidgetTab[2].lb_title=a.panel:getUIByName("Label_hunliTitle")
a._scoreWidgetTab[2].lb_score=a.panel:getUIByName("Label_hunli")
a.listView=a.panel:getUIByName("ListView_2")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.listView,RankDetailCell,82,5,1,396)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:refreshUI()
end
_B(_M,"_creatEventTb",533,"createTabSound",533)
function addNoter(a)
regNotification(g.noteConst.NOTE_ACTIVITY_HUNSHIXILIAN_ACT_REFRESH_RANK,a.refreshUI,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_ACTIVITY_HUNSHIXILIAN_ACT_REFRESH_RANK,a)
end
function getName(a)return g.panelNameConst.activityHunshixilianActRankDetailPanel end
_B(_M,"dispose",3296,"xxxCallback",2)
function refreshUI(a)
local b=a._dataClass:getMyRankData(a._curIndex)
local c=b.score or-1
local d=b.rank or 9999
for e=1,#a._scoreWidgetTab do
a._scoreWidgetTab[e].lb_title:setVisible(e==a._curIndex)
a._scoreWidgetTab[e].lb_score:setText(g.util.dealNumToWanStr(c))
end
if d>3 then
a._myRankWidgetTab[4]:setText(d)
d=4
elseif d==0 then
d=5
end
for f=1,#a._myRankWidgetTab do
a._myRankWidgetTab[f]:setVisible(f==d)
end
a.lb_name:setText(string.format("%s.s%s",g.mainData.userdata.uname,g.mainData.userdata.server_id%10000))
Logger.showTrace(string.format("\t\t（%s）",string.format("%s.%s",g.mainData.userdata.uname,g.server.name)))
a._proxy.autoSetFontSize(a.lb_name,20)
local h=g.userHeadManager:getUserHead(g.pid,nil,100,100,g.mainData.userdata.utid,nil,g.mainData.herosData:getMajorHeroInfo():getQuality(),g.mainData.userdata.dress_id)
if h~=nil then
h:setAnchorPoint(CCPoint(0,0))
a.panel_head:addNode(h)
table.insert(a._iconTable,h)
else
Logger.showTrace("创建头像失败")
end
print(g.util:tableToString({}))
local i=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,g.mainData.userdata:getHeadFrameId(),nil,g.priceTypeConst.TYPE_5)
if i then
i:setHeadFrameId(a.avatar_id,100)
i:setAnchorPoint(CCPoint(0,0))
a.panel_head:addChild(i)
i:setPosition(ccp(50,50))
table.insert(a._iconTable,i)
else
Logger.showTrace("创建头像框失败 playerData.avatar="..g.mainData.userdata:getHeadFrameId())
end
local j=a._dataClass:getRankIdList(a._curIndex)
a._listView:resetData(j)
end
_B(_M,"clearWidgetTable",7268) end)
_R("game/modules/activity/activityHunshixilianAct/ActivityHunshixilianActRankPanel",function(...) module(...,_SU"BaseUI",_PS)
ActivityHunshixilianActProxy=_RM"activity.activityHunshixilianAct.ActivityHunshixilianActProxy"
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RankRewardCell=_RM"activity.activityHunshixilianAct.cell.RankRewardCell"
RewardCell=_RM"activity.activityHunshixilianAct.cell.RewardCell"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b,c)
super.ctor(a)
a._proxy=ActivityHunshixilianActProxy:ins()
a._dataClass=g.mainData.activityHunshixilianActData
a._iconTable={}
a._redPointTable={}
a._switchWidgetTab={}
a._curIndex=0
a._listViewTab={}
a._scoreWidgetTab={}
a._topRankWidgetTab={}
a._myRankWidgetTab={}
a._timeAdapter=nil
a._enterState=0
a._curState=0
a._proxy:funcTip("排行榜界面 ctor")
a:dataReady()
end
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_hunshixilianAct_rankReward")
a:addChild(a.panel)
for b=1,2 do
a._switchWidgetTab[b]={}
a._scoreWidgetTab[b]={}
end
a._switchWidgetTab[1].btn=a.panel:getUIByName("Button_score")
a._switchWidgetTab[1].lb_normal=a.panel:getUIByName("Label_score_default")
a._switchWidgetTab[1].lb_selected=a.panel:getUIByName("Label_score_select")
a._switchWidgetTab[2].btn=a.panel:getUIByName("Button_hunli")
a._switchWidgetTab[2].lb_normal=a.panel:getUIByName("Label_hunli_default")
a._switchWidgetTab[2].lb_selected=a.panel:getUIByName("Label_hunli_select")
a.tabButton=TabButtonList:new()
a.tabButton:setAllDefaultSound()
local c={}
for d=1,#a._switchWidgetTab do
a._switchWidgetTab[d].lb_selected:setVisible(false)
c[a._switchWidgetTab[d].btn]=function()
a:switchWidgetCallback(d)
end
end
a.tabButton:setButtons(c)
for e=1,3 do
local f={}
f.lb_name=a.panel:getUIByName("Label_name"..e)
f.panel_head=a.panel:getUIByName("Panel_head"..e)
f.img_null=a.panel:getUIByName("Image_null"..e)
a._topRankWidgetTab[e]=f
a._myRankWidgetTab[e]=a.panel:getUIByName("Image_myRank"..e)
end
a._listViewTab.rank=ListViewWithBaseCellAdapter:new()
a._listViewTab.rank:regUI(a.panel:getUIByName("ListView_rankReward"),RankRewardCell,114,5,1,602)
a._listViewTab.myReward=ListViewWithBaseCellAdapter:new()
a._listViewTab.myReward:regUI(a.panel:getUIByName("ListView_rewardList"),RewardCell,100,5,1,100)
a._scoreWidgetTab[1].lb_title=a.panel:getUIByName("Label_myScoreTitle")
a._scoreWidgetTab[1].lb_score=a.panel:getUIByName("Label_myScore")
a._scoreWidgetTab[2].lb_title=a.panel:getUIByName("Label_myHunliTitle")
a._scoreWidgetTab[2].lb_score=a.panel:getUIByName("Label_myHunli")
a._myRankWidgetTab[4]=a.panel:getUIByName("Label_myRankOther")
a.panel_myRank=a.panel:getUIByName("Panel_myRank")
a.lb_noRank=a.panel:getUIByName("Label_WeiShangBang")
a.lb_noReward=a.panel:getUIByName("Label_noReward")
a._timeAdapter=LessTimeLabelAdapter:new()
a._timeAdapter:regInfo(a.panel:getUIByName("Label_time"),a.timeChangeCallback,a,a.timeEndCallback,a)
local h=a._dataClass:getActivityState()
a._enterState=h
a._curState=h
local i
if h==a._dataClass.STATE_NORMAL then
i=a._dataClass:getRankShowStartTime()
elseif h==a._dataClass.STATE_SHOW then
i=a._dataClass:getEndTime()
end
local j=i-g.timeManager:getServerTime()
a._timeAdapter:setLessTime(j)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.tabButton:setDefaultSelect(a._switchWidgetTab[1].btn)
a:switchWidgetCallback(1)
end
function _creatEventTb(a)
local b={}
b["Button_rankDetail"]=function()
a._proxy:funcTip("排行榜详情")
g.moduleManager.open(g.panelNameConst.activityHunshixilianActRankDetailPanel,{a._curIndex})
end
return b
end
function createTabSound(a)
local b={}
b["Button_rankDetail"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function addNoter(a)
regNotification(g.noteConst.NOTE_ACTIVITY_HUNSHIXILIAN_ACT_REFRESH_RANK,a.refreshUI,a)
regNotification(g.noteConst.NOTE_ACTIVITY_HUNSHIXILIAN_ACT_STATE_SHOW,a.startRankShowState,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_ACTIVITY_HUNSHIXILIAN_ACT_REFRESH_RANK,a)
removeNotification(g.noteConst.NOTE_ACTIVITY_HUNSHIXILIAN_ACT_STATE_SHOW,a)
end
_B(_M,"createInstance",239)
function getName(a)
return"game.modules.activity.activityHunshixilianAct.ActivityHunshixilianActRankPanel"
end
function dispose(a)
a:removeNoter()
a._switchWidgetTab=nil
a._scoreWidgetTab=nil
a._topRankWidgetTab=nil
a._myRankWidgetTab=nil
a.tabButton:dispose()
a._timeAdapter:dispose()
a:clearWidgetTable(a._iconTable)
a._iconTable=nil
a:clearWidgetTable(a._listViewTab)
a:clearWidgetTable(a._redPointTable)
a._redPointTable=nil
super:dispose()
end
function switchWidgetCallback(a,b)
a._curIndex=b
for c=1,#a._switchWidgetTab do
a._switchWidgetTab[c].lb_normal:setVisible(c~=b)
a._switchWidgetTab[c].lb_selected:setVisible(c==b)
end
a:refreshUI()
end
_B(_M,"timeChangeCallback",5770,"timeEndCallback",4621)
function startRankShowState(a)
local b=a._dataClass:getEndTime()
local c=b-g.timeManager:getServerTime()
a._timeAdapter:setLessTime(c)
end
function refreshUI(a)
a._proxy:funcTip("刷新排行榜")
a._curState=a._dataClass:getActivityState()
a:clearWidgetTable(a._iconTable)
for b=1,#a._topRankWidgetTab do
local c=a._dataClass:getPlayerDataByRank(a._curIndex,b)
if c.name==nil then
a._topRankWidgetTab[b].img_null:setVisible(true)
a._topRankWidgetTab[b].lb_name:setVisible(false)
else
a._topRankWidgetTab[b].img_null:setVisible(false)
a._topRankWidgetTab[b].lb_name:setVisible(true)
a._topRankWidgetTab[b].lb_name:setText(string.format("%s.%s",c.name,c.server_name))
Logger.showTrace(string.format("\t\t（%s）",string.format("%s.%s",c.name,c.server_name)))
a._proxy.autoSetFontSize(a._topRankWidgetTab[b].lb_name,18)
local d=g.userHeadManager:getUserHead(c.pid,nil,100,100,c.utid,c.note_headIcon,c.quality,c.dress_id)
if d~=nil then
d:setAnchorPoint(CCPoint(0,0))
a._topRankWidgetTab[b].panel_head:addNode(d)
table.insert(a._iconTable,d)
else
Logger.showTrace("创建头像失败")
Logger.showTrace(g.util:tableToString(c))
end
print(g.util:tableToString({}))
local e=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,c.avatar,nil,g.priceTypeConst.TYPE_5)
if e then
e:setHeadFrameId(a.avatar_id,100)
e:setAnchorPoint(CCPoint(0,0))
a._topRankWidgetTab[b].panel_head:addChild(e)
e:setPosition(ccp(50,50))
table.insert(a._iconTable,e)
else
Logger.showTrace("创建头像框失败 playerData.avatar="..c.avatar)
end
end
end
local f=a._dataClass:getRankConfig(a._curIndex or 1)
a._listViewTab.rank:resetData(f)
local h=a._dataClass:getMyRankData(a._curIndex)
local i=h.score or-1
local j=h.rank or 9999
local k=a._dataClass:getRankReward(a._curIndex,j)
a._listViewTab.myReward:resetData(k)
a.panel_myRank:setVisible(j>0)
a.lb_noRank:setVisible(j==0)
a.lb_noReward:setVisible(j==0)
for l=1,#a._scoreWidgetTab do
a._scoreWidgetTab[l].lb_title:setVisible(l==a._curIndex)
a._scoreWidgetTab[l].lb_score:setText(g.util.dealNumToWanStr(i))
end
if j>0 then
if j>3 then
a._myRankWidgetTab[4]:setText(j)
j=4
end
for m=1,#a._myRankWidgetTab do
a._myRankWidgetTab[m]:setVisible(m==j)
end
end
end
_B(_M,"reEnter",3874,"clearWidgetTable",7268) end)
_R("game/modules/activity/activityHunshixilianAct/ActivityHunshixilianActTaskPanel",function(...) module(...,_SU"BaseUI",_PS)
ActivityHunshixilianActProxy=_RM"activity.activityHunshixilianAct.ActivityHunshixilianActProxy"
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TaskCell=_RM"activity.activityHunshixilianAct.cell.TaskCell"
AchievementCell=_RM"activity.activityHunshixilianAct.cell.AchievementCell"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b,c)
super.ctor(a)
a._proxy=ActivityHunshixilianActProxy:ins()
a._dataClass=g.mainData.activityHunshixilianActData
a._iconTable={}
a._redPointTable={}
a._switchWidgetTab={}
a._curIndex=0
a._listViewTab={}
a._timeAdapter=nil
a._hasInit=false
a._proxy:funcTip("任务/成就界面 ctor")
a:dataReady()
end
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_hunshixilianAct_taskAchievement")
a:addChild(a.panel)
for b=1,2 do
a._switchWidgetTab[b]={}
a._listViewTab[b]=ListViewWithBaseCellAdapter:new()
end
a._switchWidgetTab[1].btn=a.panel:getUIByName("Button_task")
a._switchWidgetTab[1].lb_normal=a.panel:getUIByName("Label_task_default")
a._switchWidgetTab[1].lb_selected=a.panel:getUIByName("Label_task_select")
a._switchWidgetTab[2].btn=a.panel:getUIByName("Button_achievement")
a._switchWidgetTab[2].lb_normal=a.panel:getUIByName("Label_achievement_default")
a._switchWidgetTab[2].lb_selected=a.panel:getUIByName("Label_achievement_select")
a.tabButton=TabButtonList:new()
a.tabButton:setAllDefaultSound()
local c={}
for d=1,#a._switchWidgetTab do
a._switchWidgetTab[d].lb_selected:setVisible(false)
c[a._switchWidgetTab[d].btn]=function()
a:switchWidgetCallback(d)
end
end
a.tabButton:setButtons(c)
a.img_red=a.panel:getUIByName("Image_red")
a.lb_score=a.panel:getUIByName("Label_score")
a.progress_score=a.panel:getUIByName("ProgressBar_score")
a.lb_needScore=a.panel:getUIByName("Label_needScore")
a.img_boxClose=a.panel:getUIByName("Image_box_close")
a.img_boxOpen=a.panel:getUIByName("Image_box_get")
a.btn_get=a.panel:getUIByName("Button_get")
a._timeAdapter=LessTimeLabelAdapter:new()
a._timeAdapter:regInfo(a.panel:getUIByName("Label_time"),a.timeChangeCallback,a,a.timeEndCallback,a)
if a._dataClass:getActivityState()==a._dataClass.STATE_NORMAL then
local e=a._dataClass:getRankShowStartTime()
local f=e-g.timeManager:getServerTime()
a._timeAdapter:setLessTime(f)
end
a.listViewTask=a.panel:getUIByName("ListView_task")
a._listViewTab[1]:regUI(a.listViewTask,TaskCell,114,5,1,602)
a.listViewAchievement=a.panel:getUIByName("ListView_achievement")
a._listViewTab[2]:regUI(a.listViewAchievement,AchievementCell,114,5,1,602)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.tabButton:setDefaultSelect(a._switchWidgetTab[1].btn)
a:switchWidgetCallback(1)
a._hasInit=true
a:refreshUI()
end
_B(_M,"addRedPoint",6674)
function _creatEventTb(a)
local b={}
b["Button_get"]=function()
if not a._dataClass:isFunctionOpen()then
g.alertSuspend:showAlert(lang("newYear_5"))
return
end
local b=a._dataClass:getScoreAvailable()
local c=a._dataClass:getNextScoreBoxRequire()
if b<c then
g.alertSuspend:showAlert(lang("translate_3864"))
return
end
a._proxy:funcTip("领取积分宝箱")
a._proxy:recvScoreBoxRequest()
end
b["Button_info"]=function()
g.moduleManager.open(g.panelNameConst.activityHunshixilianActBoxDetailPanel)
end
return b
end
function createTabSound(a)
local b={}
b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_info"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function addNoter(a)
regNotification(g.noteConst.NOTE_ACTIVITY_HUNSHIXILIAN_ACT_REFRESH_TASKPANEL,function(a,b)
if a._hasInit~=true then
g.alertSuspend:showAlert(lang("translate_3865"))
else
a:refreshUI()
end
end,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_ACTIVITY_HUNSHIXILIAN_ACT_REFRESH_TASKPANEL,a)
end
_B(_M,"createInstance",239,"getName",34)
function dispose(a)
a:removeNoter()
a:removeRedPointIcon()
a._switchWidgetTab=nil
a.tabButton:dispose()
a._timeAdapter:dispose()
a:clearWidgetTable(a._listViewTab)
a._listViewTab=nil
super:dispose()
end
_B(_M,"switchWidgetCallback",6021,"timeChangeCallback",3860,"timeEndCallback",607)
function refreshUI(a)
local b=a._dataClass:getScoreAvailable()
local c=a._dataClass:getNextScoreBoxRequire()
a._proxy:funcTip("积分数据",{b,c})
a.lb_score:setText(g.util.dealNumToWanStr(b).."/"..c)
local d=b/c*100
if d>100 then
d=100
end
a.progress_score:setPercent(d)
local e,f=a._dataClass:getNextScoreBoxRequire(true)
a.lb_needScore:setText(e+f-b)
if b<c then
g.util:shader(a.btn_get,1)
a.img_boxClose:setVisible(true)
a.img_boxOpen:setVisible(false)
else
g.util:shader(a.btn_get,0)
a.img_boxClose:setVisible(false)
a.img_boxOpen:setVisible(true)
end
a:refreshListView(a._curIndex)
a.img_red:setVisible(a._dataClass:hasAvailableTaskReward())
end
function refreshListView(a,b)
local c={}
if b==1 then
a.listViewTask:setVisible(true)
a.listViewAchievement:setVisible(false)
c=a._dataClass:getAllTaskData()
else
a.listViewTask:setVisible(false)
a.listViewAchievement:setVisible(true)
c=a._dataClass:getAllAchievementData()
end
a._listViewTab[b]:resetData(c)
end
_B(_M,"reEnter",3157,"clearWidgetTable",7268,"removeRedPointIcon",723) end)
_R("game/modules/activity/activityHunshixilianAct/cell/AchievementCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityHunshixilianActProxy=_RM"activity.activityHunshixilianAct.ActivityHunshixilianActProxy"
_B(_M,"ctor",3171)
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_hunshixilianAct_achievementCell")
a:addChild(a.panel)
a.lb_desc=a.panel:getUIByName("Label_desc")
a.lb_times=a.panel:getUIByName("Label_times")
a.panel_reward=a.panel:getUIByName("Panel_reward")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"_creatEventTb",533,"createTabSound",533)
function setData(a,b,c)
super.setData(a,b,c)
a.lb_desc:setText(b.desc)
a.lb_times:setText(string.format(lang("translate_832"),b.recordNum or 0))
a:clearWidgetTable(a._iconTable)
local d=a.panel_reward:getContentSize()
local e=d.width
local f=d.height
local h=b.reward[1]
local i=g.priceIconFactory:createIconByTable(h,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
table.insert(a._iconTable,i)
a.panel_reward:addChild(i)
end
_B(_M,"addNoter",1,"removeNoter",2,"dispose",2810,"clearWidgetTable",7268) end)
_R("game/modules/activity/activityHunshixilianAct/cell/RankDetailCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityHunshixilianActProxy=_RM"activity.activityHunshixilianAct.ActivityHunshixilianActProxy"
function ctor(a)
super.ctor(a)
a._proxy=ActivityHunshixilianActProxy:ins()
a._dataClass=g.mainData.activityHunshixilianActData
a._myRankWidgetTab={}
a._iconTable={}
a._scoreWidgetTab={}
a:initCellUI()
end
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_hunshixilianAct_rankDetailCell")
a:addChild(a.panel)
for b=1,3 do
a._myRankWidgetTab[b]=a.panel:getUIByName("Image_Rank"..b)
end
a._myRankWidgetTab[4]=a.panel:getUIByName("Label_RankOther")
a.panel_head=a.panel:getUIByName("Panel_head")
a.lb_name=a.panel:getUIByName("Label_name")
for c=1,2 do
a._scoreWidgetTab[c]={}
end
a._scoreWidgetTab[1].lb_title=a.panel:getUIByName("Label_scoreTitle")
a._scoreWidgetTab[1].lb_score=a.panel:getUIByName("Label_score")
a._scoreWidgetTab[2].lb_title=a.panel:getUIByName("Label_hunliTitle")
a._scoreWidgetTab[2].lb_score=a.panel:getUIByName("Label_hunli")
a.lb_null=a.panel:getUIByName("Label_null")
a.lb_null:setVisible(false)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"_creatEventTb",533,"createTabSound",533)
function setData(a,b,c)
super.setData(a,b,c)
local d=b
Logger.showTrace("\t\t排行榜类型："..d)
local e=c
if e>3 then
a._myRankWidgetTab[4]:setText(e)
e=4
end
for f=1,#a._myRankWidgetTab do
a._myRankWidgetTab[f]:setVisible(f==e)
end
local h=a._dataClass:getPlayerDataByRank(d,c)
a:clearWidgetTable(a._iconTable)
if h.name==nil then
a.lb_name:setVisible(false)
a.lb_null:setVisible(true)
for i=1,#a._scoreWidgetTab do
a._scoreWidgetTab[i].lb_title:setVisible(false)
end
else
a.lb_name:setVisible(true)
a.lb_name:setText(string.format("%s.%s",h.name,h.server_name))
Logger.showTrace(string.format("\t\t（%s）",string.format("%s.%s",h.name,h.server_name)))
a._proxy.autoSetFontSize(a.lb_name,20)
a.lb_null:setVisible(false)
for j=1,#a._scoreWidgetTab do
a._scoreWidgetTab[j].lb_title:setVisible(j==d)
a._scoreWidgetTab[d].lb_score:setText(h.score or h.power)
end
local k=g.userHeadManager:getUserHead(h.pid,nil,100,100,h.utid,h.note_headIcon,h.quality,h.dress_id)
if k~=nil then
k:setAnchorPoint(CCPoint(0,0))
a.panel_head:addNode(k)
table.insert(a._iconTable,k)
else
Logger.showTrace("创建头像失败")
Logger.showTrace(g.util:tableToString(h))
end
local l=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,h.avatar,nil,g.priceTypeConst.TYPE_5)
if l then
l:setHeadFrameId(a.avatar_id,100)
l:setAnchorPoint(CCPoint(0,0))
a.panel_head:addChild(l)
l:setPosition(ccp(50,50))
table.insert(a._iconTable,l)
else
Logger.showTrace("创建头像框失败 playerData.avatar="..h.avatar)
end
end
end
_B(_M,"addNoter",1,"removeNoter",2,"dispose",3976,"clearWidgetTable",7268) end)
_R("game/modules/activity/activityHunshixilianAct/cell/RankRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityHunshixilianActProxy=_RM"activity.activityHunshixilianAct.ActivityHunshixilianActProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardCell=_RM"activity.activityHunshixilianAct.cell.RewardCell"
function ctor(a)
super.ctor(a)
a._proxy=ActivityHunshixilianActProxy:ins()
a._dataClass=g.mainData.activityHunshixilianActData
a._rankWidgetTab={}
a._listView=nil
a:initCellUI()
end
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_hunshixilianAct_rankRewardCell")
a:addChild(a.panel)
for b=1,3 do
a._rankWidgetTab[b]=a.panel:getUIByName("Image_Rank"..b)
end
a._rankWidgetTab[4]=a.panel:getUIByName("Label_RankOther")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_rewardList"),RewardCell,100,5,1,100)
a.lb_rankGoal=a.panel:getUIByName("Label_rankGaol")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"_creatEventTb",533,"createTabSound",533,"setData",7610,"addNoter",1,"removeNoter",2,"dispose",2713,"clearWidgetTable",7268) end)
_R("game/modules/activity/activityHunshixilianAct/cell/RechargePriceCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityHunshixilianActProxy=_RM"activity.activityHunshixilianAct.ActivityHunshixilianActProxy"
_B(_M,"ctor",3171)
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_hunshixilianAct_chargeButtonCell")
a:addChild(a.panel)
a.btn_cost=a.panel:getUIByName("Button_cost")
a.lb_cost=a.panel:getUIByName("Label_cost_default")
a.lb_cost_selected=a.panel:getUIByName("Label_cost_select")
a.lb_cost_selected:setVisible(false)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function _creatEventTb(a)
local b={}
b["Button_cost"]=function()
sendNotification(g.noteConst.NOTE_ACTIVITY_HUNSHIXILIAN_ACT_SWITCH_RECHARGEPRICE,a._index)
end
return b
end
_B(_M,"createTabSound",1934)
function setData(a,b,c)
super.setData(a,b,c)
a._index=c
a.lb_cost:setText(string.format(lang("translate_3118"),b))
a.lb_cost_selected:setText(string.format(lang("translate_3118"),b))
end
function setSelected(a,b)
a._proxy:funcTip(lang("translate_3860")..a._index)
a.lb_cost_selected:setVisible(true)
a.btn_cost:setBright(false)
a.btn_cost:setTouchEnabled(false)
end
function cancelSelected(a)
a.lb_cost_selected:setVisible(false)
a.btn_cost:setBright(true)
a.btn_cost:setTouchEnabled(true)
end
_B(_M,"addNoter",1,"removeNoter",2,"dispose",2810,"clearWidgetTable",7268) end)
_R("game/modules/activity/activityHunshixilianAct/cell/RewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityHunshixilianActProxy=_RM"activity.activityHunshixilianAct.ActivityHunshixilianActProxy"
function ctor(a)
super.ctor(a)
a._icon=nil
a:setSize(CCSize(100,100))
end
function setData(a,b,c)
super.setData(a,b,c)
if a._icon then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a._icon)
end
_B(_M,"dispose",2938) end)
_R("game/modules/activity/activityHunshixilianAct/cell/ScoreBoxRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityHunshixilianActProxy=_RM"activity.activityHunshixilianAct.ActivityHunshixilianActProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardCell=_RM"activity.activityHunshixilianAct.cell.RewardCell"
function ctor(a)
super.ctor(a)
a._proxy=ActivityHunshixilianActProxy:ins()
a._dataClass=g.mainData.activityHunshixilianActData
a._listView=nil
a:initCellUI()
end
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_hunshixilianAct_scoreBoxDetailCell")
a:addChild(a.panel)
a.lb_score=a.panel:getUIByName("Label_score")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_scoreBoxReward"),RewardCell,100,5,1,100)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"_creatEventTb",533,"createTabSound",533)
function setData(a,b,c)
super.setData(a,b,c)
a.lb_score:setText(a._dataClass:getScoreBoxRequire(c))
a._listView:resetData(b)
end
_B(_M,"addNoter",1,"removeNoter",2,"dispose",1880,"clearWidgetTable",7268) end)
_R("game/modules/activity/activityHunshixilianAct/cell/TaskCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityHunshixilianActProxy=_RM"activity.activityHunshixilianAct.ActivityHunshixilianActProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardCell=_RM"activity.activityHunshixilianAct.cell.RewardCell"
function ctor(a)
super.ctor(a)
a._proxy=ActivityHunshixilianActProxy:ins()
a._dataClass=g.mainData.activityHunshixilianActData
a._listView=nil
a._rewardStateTab={}
a:initCellUI()
end
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_hunshixilianAct_taskCell")
a:addChild(a.panel)
a.lb_desc=a.panel:getUIByName("Label_desc")
a.lb_progress=a.panel:getUIByName("Label_process")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_reward"),RewardCell,100,5,1,100)
a._rewardStateTab[1]=a.panel:getUIByName("Button_goto")
a._rewardStateTab[2]=a.panel:getUIByName("Button_get")
a._rewardStateTab[3]=a.panel:getUIByName("Image_done")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function _creatEventTb(a)
local b={}
b["Button_get"]=function()
if not a._dataClass:isFunctionOpen()then
g.alertSuspend:showAlert(lang("newYear_5"))
return
elseif a._dataClass:getActivityState()==a._dataClass.STATE_SHOW then
g.alertSuspend:showAlert(lang("translate_3898"))
return
end
local b=a.data.curNum
local c=a.data.taskGoal[#a.data.taskGoal]
if b<c then
g.alertSuspend:showAlert(lang("translate_3858"))
return
end
a._proxy:recvTaskRewardRequest(a.data.id,a.data.reward)
end
b["Button_goto"]=function()
g.moduleManager.open(g.panelNameConst.activityHunshixilianActLinkPanel)
end
return b
end
_B(_M,"createTabSound",3360,"setData",6933,"addNoter",1,"removeNoter",2,"dispose",2714,"clearWidgetTable",7268) end)
_R("game/modules/activity/activityJigsaw/ActivityJigsawFriendPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityJigsawProxy=_RM"activity.activityJigsaw.ActivityJigsawProxy"
ActivityJigsawFriendCell=_RM"activity.activityJigsaw.compnent.ActivityJigsawFriendCell"
function getName(a)return g.panelNameConst.activityJigsawFriendPanel end
function dispose(a)
a:_removeNote()
a._listView:dispose()
super.dispose(a)
end
function _addNote(a)
regNotification(g.noteConst.NOTE_ACTIVITYJIGSAW_SEND_FRIEND,a._freshDataView,a)
end
function _removeNote(a)removeNotification(g.noteConst.NOTE_ACTIVITYJIGSAW_SEND_FRIEND,a)end
function ctor(a)
super.ctor(a)
a._proxy=ActivityJigsawProxy:ins()
a:_initLayout()
a:_freshDataView()
a:_addNote()
a:setOutSideClose(true)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_jigsaw_friend")
a:addWidget(a.panel)
a.ListView_friend=a.panel:getUIByName("ListView_friend")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.ListView_friend,ActivityJigsawFriendCell,150,10,2,459,20)
end
function _freshDataView(a)local b=a._proxy:getFriendList()a._listView:resetData(b)end end)
_R("game/modules/activity/activityJigsaw/ActivityJigsawItem",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityJigsawProxy=_RM"activity.activityJigsaw.ActivityJigsawProxy"
ActivityJigsawLogCell=_RM"activity.activityJigsaw.compnent.ActivityJigsawLogCell"
_B(_M,"createInstance",239)
function dispose(a)
g.util:reload_scripts_dir(g.scriptPath,"/game/modules/activity/activityJigsaw")
if a._trrigeTimer then
g.timerManager:removeTimer(a._trrigeTimer)
a._trrigeTimer=nil
end
if a._logListView then a._logListView:dispose()end
a:_removeNote()
super.dispose(a)
end
function ctor(a)
super.ctor(a)
a._proxy=ActivityJigsawProxy:ins()
a._activityJigsawRecord=g.festivalManager:getDb(g.festivalConst.ACTIVITY_JIGSAW):getRowById(1)
a._proxy:checkDataAvialable(function()a:_enterShow()end)
end
function _enterShow(a)
a._reader=g.festivalManager:getDb(g.festivalConst.ACTIVITY_JIGSAW)
a:_initLayout()
a:_freshDataView()
a:_freshLog()
a:_addRrestoreTrrigeTime()
end
function _addNote(a)
regNotification(g.noteConst.NOTE_ACTIVITYJIGSAW_FRIEND_SEND,a._freshLog,a)
end
function _removeNote(a)removeNotification(g.noteConst.NOTE_ACTIVITYJIGSAW_FRIEND_SEND,a)end
function resetItem(a)a:_freshDataView()a:_freshLog()end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_jigsaw_main")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Button_letter=a.panel:getUIByName("Button_letter")
a.Image_letterBg=a.panel:getUIByName("Image_letterBg")
a.Label_Cost=a.panel:getUIByName("Label_des2")
a.Label_over=a.panel:getUIByName("Label_des3")
a.Label_Letter=a.panel:getUIByName("Label_letter")
a.ListView_log=a.panel:getUIByName("ListView_log")
a.NodeLog=a.panel:getUIByName("Image_logBg")
a.Button_close1=a.panel:getUIByName("Button_close1")
a.Button_open=a.panel:getUIByName("Button_open")
a.Label_des2=a.panel:getUIByName("Label_des2")
a.Image_bg=a.panel:getUIByName("Image_bg")
a._logListView=ListViewWithBaseCellAdapter:new()
a._logListView:regUI(a.ListView_log,ActivityJigsawLogCell,30,0,1,250,0)
a.Label_time=a.panel:getUIByName("Label_time")
a.Label_heartNum=a.panel:getUIByName("Label_heartNum")
a.Label_des4=a.panel:getUIByName("Label_des4")
a.NodeLog:setVisible(false)
a.Button_close1:setVisible(false)
a.Button_open:setVisible(true)
a.Label_des2:setText(string.format(lang("translate_2299"),a._activityJigsawRecord.consume))
a.Image_bg:loadTexture(string.format("%sbig/%s.jpg",g.resPathConst.PublicSource,a._activityJigsawRecord.bg_pic))
end
function _freshDataView(a)
a.Button_letter:setVisible(false)
a.Image_letterBg:setVisible(false)
a.Label_over:setVisible(false)
a.Label_Cost:setVisible(false)
if g.mainData.activityJigsawData:isAllLight()then
a.Label_over:setVisible(true)
else
a.Label_Cost:setVisible(true)
end
a:_pieceInfo()
end
function _setLetterInfo(a)
a.panel:getUIByName("Label_letterName"):setText(g.mainData.userdata.uname)
local b=g.mainData.activityJigsawData:getLetterDesc()
local c=a.Label_Letter:getFontSize()
local d,e=g.richTextUtil:hypertextToTable(b)
if a._label then
a._label:removeFromParentAndCleanup(true)
a._label=nil
end
a._label=g.richTextUtil:createRichTextFromTable(d,CCSize(450,200),{fontSize=c,color=a.Label_Letter:getColor()})
a._label:setAnchorPoint(CCPoint(0,1))
a._label:setPosition(ccp(a.Label_Letter:getPosition()))
a.Label_Letter:setText("")
a.Label_Letter:getParent():addChild(a._label)
end
function _pieceInfo(a)
a._pieceMap=g.mainData.activityJigsawData:getJigsawMap()
for b,c in pairs(a._pieceMap)do
a.panel:getUIByName("Panel_"..c.index):setVisible(not c.isLight)
end
end
function _freshLog(a)local b=a._proxy:getLogTb()a._logListView:resetData(b)end
function _addRrestoreTrrigeTime(a)
a:_onTimerCallback()
local b=function()a:_onTimerCallback()end
a._trrigeTimer=g.timerManager:addTimer(1,b,nil,0,nil,nil,0)
end
function _onTimerCallback(a)
local b=g.mainData.activityJigsawData:getRestoreFinishTime()-g.timeManager:getServerTime()
local c=g.timeUtil:getTimeStringLongTime(b,true)
a.Label_des4:setText(c..lang("translate_2300"))
local d=a._reader.endTime
c=g.timeUtil:getTimeStringLongTime(d-g.timeManager:getServerTime(),true)
a.Label_time:setText(c)
local e=g.mainData.activityJigsawData:getLoveNum()
a.Label_heartNum:setText(tostring(e))
end
function _sendDescFunction(a)
local b=a.NodeLog:isVisible()
a.Button_open:setVisible(b)
a.NodeLog:setVisible(not b)
a.Button_close1:setVisible(not b)
a:_freshLog()
end
function _lightPiece(a,b)
if g.mainData.activityJigsawData:getLoveNum()<a._activityJigsawRecord.consume then
g.alertSuspend:showAlert(lang("translate_2301"))
return
end
a._proxy:lightJigsaw(b,function()a:_freshDataView()end)
end
function _openLetter(a)
if g.mainData.activityJigsawData:isOpenLetter()then
g.mainData.configData:setConfig("activity_jigsaw_letter_close",1)
a.Button_letter:setVisible(false)
a.Image_letterBg:setVisible(true)
return
end
a._proxy:openLetter(function()
g.mainData.configData:setConfig("activity_jigsaw_letter_close",0)
a:_freshDataView()
end)
end
function _giveHeart(a)g.moduleManager.open(g.panelNameConst.activityJigsawFriendPanel)end
function _btnRewardHandler(a)
local b=a._proxy:getRewardList()
g.moduleManager.open(g.panelNameConst.activityJigsawRewardPanel,{rewards=b})
end
function _btnCloseLetter(a)
a.Button_letter:setVisible(true)
a.Image_letterBg:setVisible(false)
g.mainData.configData:setConfig("activity_jigsaw_letter_close",1)
end
function _creatEventTb(a)
local b={}
for c=1,9 do
b["Panel_"..c]=function()a:_lightPiece(c)end
end
b.Button_giveHeart=function()a:_giveHeart()end
b.Button_rewardShow=function()a:_btnRewardHandler()end
b.Button_close1=function()a:_sendDescFunction()end
b.Button_open=function()a:_sendDescFunction()end
return b
end
function _creatEventSoundTb(a)
local b={}
for c=1,9 do
b["Panel_"..c]=2
end
b.Button_letter=2
b.Button_giveHeart=422
b.Button_rewardShow=2
b.Button_close=3
b.Button_close1=2
b.Button_open=2
return b
end end)
_R("game/modules/activity/activityJigsaw/ActivityJigsawProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function getRewardList(a)
if a._rewatdList then return a._rewatdList end
local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_JIGSAW):getRowById(1)
a._rewatdList={}
for c=1,8 do
local d=b["reward"..c]
for e,f in pairs(d)do
table.insert(a._rewatdList,f)
end
end
local h=b["finalReward"]
for i,j in pairs(h)do
table.insert(a._rewatdList,j)
end
a._rewatdList=a:mergeRewards(a._rewatdList)
return a._rewatdList
end
function mergeRewards(a,b)
local c={}
local d=nil
d=function(a)
local b={}
b[1]=a[1]
b[2]=a[2]
for d,e in ipairs(c)do
if e[1]==a[1]and e[2]==a[2]then
e[3]=e[3]+a[3]
return
end
end
b[3]=a[3]
table.insert(c,b)
end
for e,f in ipairs(b)do
d(f)
end
return c
end
function getLogTb(a)return g.mainData.activityJigsawData:getSendLoveFriendTb()end
function getFriendList(a)
local b=g.mainData.friendData.friendList
local c=function(a,b)
if a.status==1 and b.status~=1 then
return true
elseif a.status~=1 and b.status==1 then
return false
elseif a.status==1 and b.status==1 then
if a.level==b.level then
return a.fight_force>b.fight_force
else
return a.level>b.level
end
else
return a.logoff_time>b.logoff_time
end
end
table.sort(b,function(a,b)
if g.mainData.activityJigsawData:isHasBeenSend(a.uid)then
if g.mainData.activityJigsawData:isHasBeenSend(b.uid)then
return c(a,b)
else
return false
end
else
if g.mainData.activityJigsawData:isHasBeenSend(b.uid)then
return true
else
return c(a,b)
end
end
end)
return b
end
function getReward(a)
if a._rewardTb then return a._rewardTb end
for b=1,8 do
local c=a._record["reward"..b]
if a._rewardTb==nil then
a._rewardTb=c
else
a._rewardTb=a:_conformityTb(c,a._rewardTb)
end
end
local d=a._record["finalReward"]
a._rewardTb=a:_conformityTb(d,a._rewardTb)
return a._rewardTb
end
function _conformityTb(a,b,c)
for d,e in pairs(b)do
local f=true
for g,h in pairs(c)do
if e[1]==h[1]and e[2]==h[2]then
h[3]=h[3]+e[3]
f=false
break
end
end
if f then table.insert(c,e)end
end
return c
end
function lightJigsaw(a,b,c)
g.network:sendMsg(g.netConst.CS_ACTIVITY_JIGSAW_RECIVEREWARD,function(a,d)
Logger.showTrace("======点亮碎片 = %s",a)
g.mainData.activityJigsawData:lightSuccessById(b)
local e={items=a}
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
g.rewardManager:addRewardsByFixTb(a,false)
if c then c()end
end,{b})
end
function setLoveToFriend(a,b,c,d)
c=c or 1
g.network:sendMsg(g.netConst.CS_ACTIVITY_JIGSAW_GIVELOVE,function(a,e)
Logger.showTrace("======赠送爱心 = %s",a)
if a=="ok"then
g.mainData.activityJigsawData:sendTofriendSuccess(b,c)
if d then d()end
g.alertSuspend:showAlert(lang("translate_2297"),nil,1)
sendNotification(g.noteConst.NOTE_ACTIVITYJIGSAW_SEND_FRIEND)
elseif a=="notFriend"then
g.alertSuspend:showAlert(lang("translate_2298"))
end
end,{{b}})
end
function openLetter(a,b)
g.network:sendMsg(g.netConst.CS_ACTIVITY_JIGSAW_OPENlETTER,function(a,c)
Logger.showTrace("======打开信件 = %s",a)
g.mainData.activityJigsawData:openLetterSucess(a)
if b then b()end
end,{uid})
end end)
_R("game/modules/activity/activityJigsaw/ActivityJigsawRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ChickenCityRewardIconCell=_RM"chickenCity.compnent.ChickenCityRewardIconCell"
function getName(a)return g.panelNameConst.activityJigsawRewardPanel end
_B(_M,"dispose",1270)
function ctor(a,b,c)
super.ctor(a)
a._dataList=c.rewards
a:_initLayout()
a:_freshDataView()
a:setOutSideClose(true)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_jigsaw_rewardShow")
a:addWidget(a.panel)
a.ListView_friend=a.panel:getUIByName("ListView_reward")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.ListView_friend,ChickenCityRewardIconCell,100,10,4,100,20)
end
function _freshDataView(a)a._listView:resetData(a._dataList)end end)
_R("game/modules/activity/activityJigsaw/compnent/ActivityJigsawFriendCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityJigsawProxy=_RM"activity.activityJigsaw.ActivityJigsawProxy"
function dispose(a)if a._useravatarbox then a._useravatarbox:dispose()end super.dispose(a)end
function ctor(a)
super.ctor(a)
a._proxy=ActivityJigsawProxy:ins()
a:_initLayout()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_jigsaw_friendCell")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_level=a.panel:getUIByName("Label_level")
a.Label_power=a.panel:getUIByName("Label_ZhanDouLiNum")
a.Label_guildName=a.panel:getUIByName("Label_gongHuiName")
a.Label_onLine=a.panel:getUIByName("Label_online")
a.Image_iconBg=a.panel:getUIByName("Image_iconBg")
a.Button_given=a.panel:getUIByName("Button_given")
a.Button_give2=a.panel:getUIByName("Button_give2")
a:_initIcon()
a.vipNumber=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,-3)
a.vipNumber:setPosition(ccp(60,20))
a:addChild(a.vipNumber)
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a._index=c
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._data.quality)))
a.Label_name:setText(a._data.uname)
a.Label_level:setText(a._data.level)
a.Label_power:setText(a._data.fight_force)
a.Label_guildName:setText(a._data.guild_name or lang("friend_3"))
a.vipNumber:setText(a._data.vip)
if a._data.status==1 then
a.Label_onLine:setColor(ccc3(0x42,0xcd,0x46))
a.Label_onLine:setText(lang("friend_4"))
else
a.Label_onLine:setColor(ccc3(0x8d,0x8d,0x8d))
local d=g.timeManager:getServerTime()-a._data.logoff_time
a.Label_onLine:setText(g.timeUtil:getFormatPassTime(d))
end
if g.mainData.activityJigsawData:isHasBeenSend(a._data.uid)then
a.Button_give2:setVisible(false)
a.Button_given:setVisible(true)
else
a.Button_give2:setVisible(true)
a.Button_given:setVisible(false)
end
a:_setUserHead()
end
_B(_M,"_initIcon",6202)
function _setUserHead(a)
local b=g.userHeadManager:getUserHead(a._data.pid,nil,100,100,a._data.utid,a.note_headIcon,a._data.quality,a._data.dress_id)
a:_addHead(b)
a._useravatarbox=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,a._data.avatar_id,nil,g.priceTypeConst.TYPE_4)
a.Image_iconBg:addChild(a._useravatarbox)
a._useravatarbox:setPosition(ccp(50,50))
if a._useravatarbox then
a._useravatarbox:setHeadFrameId(a._data.avatar_id,100)
end
end
function _addHead(a,b)
if a._userHead then
a._userHead:removeFromParentAndCleanup(true)
a._userHead=nil
end
a._userHead=b
if a._userHead and a.Image_iconBg then
a._userHead:setAnchorPoint(CCPoint(0,0))
a.Image_iconBg:addNode(a._userHead)
end
end
function _giveLove(a)
a._proxy:setLoveToFriend(a._data.uid,1,function()
a.Button_give2:setVisible(false)
end)
end
function _creatEventTb(a)
local b={}
b.Button_give2=function()a:_giveLove()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_give2=2
return b
end end)
_R("game/modules/activity/activityJigsaw/compnent/ActivityJigsawLogCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_jigsaw_logCell")
a:addChild(a.panel)
a.Label_name=a.panel:getUIByName("Label_name")
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a._index=c
a.Label_name:setText(a._data.name..lang("translate_281")..a._data.num..lang("translate_2302"))
end end)
_R("game/modules/activity/activityNewTKCeremony/ActivityNewTKCeremonyBigItem",function(...) module(...,_SM"activity.activityNewTKCeremony.ActivityNewTKCeremonyItem",_PS)
function getJsonName(a)return"UI_TKCeremony_main_cell2"end end)
_R("game/modules/activity/activityNewTKCeremony/ActivityNewTKCeremonyBuyExpItem",function(...) module(...,_SU"BaseListViewCell",_PS)
activityNewTKCeremonyproxy=_RM("activity.activityNewTKCeremony.ActivityNewTKCeremonyProxy"):ins()
_B(_M,"dispose",964,"ctor",775,"initLayout",7272,"setData",6554)
function createTabEvent(a)
local b={}
b["Button_expend"]=function()
activityNewTKCeremonyproxy:buyExpAndCheck(a.index,a.data)
end
return b
end
_B(_M,"createTabSound",1939) end)
_R("game/modules/activity/activityNewTKCeremony/ActivityNewTKCeremonyBuyExpPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityNewTKCeremonyBuyExpItem=_RM"activity.activityNewTKCeremony.ActivityNewTKCeremonyBuyExpItem"
activityNewTKCeremonyData=g.mainData.activityNewTKCeremonyData
_B(_M,"ctor",2049,"initPanel",3796)
function initComp(a)
a.numLab=a.panel:getUIByName("Label_num")
a.expLab=a.panel:getUIByName("Label_exp")
local b=activityNewTKCeremonyData.config.buyGold
a.buyExpTb={}
for c=1,3 do
local d=ActivityNewTKCeremonyBuyExpItem:new()
d:setData(b[c],c)
a.buyExpTb[c]=d
a.panel:getUIByName("Panel_pos"..c):addChild(d)
end
a:onRefreshPanel()
a:regNote()
end
function onRefreshPanel(a,b)
a.numLab:setText(string.format("%d/%d",activityNewTKCeremonyData.buyExpNum,activityNewTKCeremonyData.config.buyExp_num))
a.expLab:setText(activityNewTKCeremonyData.exp)
end
function getName(a)return g.panelNameConst.activityNewTKCeremonyBuyExpPanel end
_B(_M,"clear",992,"regNote",1460,"removeNote",865) end)
_R("game/modules/activity/activityNewTKCeremony/ActivityNewTKCeremonyBuyItem",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",224)
function ctor(a,b,...)a:setSize(CCSizeMake(80,80))end
function setData(a,b,c)
super.setData(a,b,c)
a.icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,false,g.soundConst.SOUND_CHAT_SEND_BTN)
a.icon:setAnchorPoint(CCPoint(0,0))
a:addChild(a.icon)
end
function clearData(a)a.icon:removeFromParentAndCleanup(true)a.icon=nil end end)
_R("game/modules/activity/activityNewTKCeremony/ActivityNewTKCeremonyBuyPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityNewTKCeremonyBuyItem=_RM"activity.activityNewTKCeremony.ActivityNewTKCeremonyBuyItem"
activityNewTKCeremonyData=g.mainData.activityNewTKCeremonyData
activityNewTKCeremonyProxy=_RM("activity.activityNewTKCeremony.ActivityNewTKCeremonyProxy"):ins()
_B(_M,"ctor",2880,"initPanel",3797)
function initComp(a)
a.buyBtn1=a.panel:getUIByName("Button_goldrecharge1")
a.buyBtn2=a.panel:getUIByName("Button_goldrecharge2")
local b=a.panel:getUIByName("ListView_1")
local c=a.panel:getUIByName("ListView_2")
local d=a.panel:getUIByName("Label_des_dianfeng")
local e=a.panel:getUIByName("Label_des_zhuoyue")
a.rechargeLab=a.panel:getUIByName("Label_recharge")
a.buyBtn1:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a.buyBtn2:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
local f=activityNewTKCeremonyData.config
d:setText(f.des_dianfeng)
e:setText(f.des_zhuoyue)
b:setDirection(SCROLLVIEW_DIR_VERTICAL)
b:setTouchEnabled(true)
a.rewardLVA1=ListViewWithBaseCellAdapter:new()
a.rewardLVA1:regUI(b,ActivityNewTKCeremonyBuyItem,80,0,5,80,0)
c:setDirection(SCROLLVIEW_DIR_VERTICAL)
c:setTouchEnabled(true)
a.rewardLVA2=ListViewWithBaseCellAdapter:new()
a.rewardLVA2:regUI(c,ActivityNewTKCeremonyBuyItem,80,0,5,80,0)
a:setData()
a:regNote()
end
function setData(a)
local b=activityNewTKCeremonyData.config
a.rewardLVA1:resetData(b.goldrecharge1)
a.rewardLVA2:resetData(b.goldrecharge2)
a:onRefreshPanel()
end
function onRefreshPanel(a)
a.rechargeLab:setText(activityNewTKCeremonyData.rechargeGold)
local b=activityNewTKCeremonyData.rechargeGold
local c=activityNewTKCeremonyData.config.recharge_gold
local d=activityNewTKCeremonyData.discountPack
for e=1,2 do
local f=a["buyBtn"..e]
if b<c[e]then
a.buttonState[e]=1
g.util:shader(f,0,true)
f:setTouchEnabled(true)
f:setTitleText(string.format(lang("translate_2187"),c[e]/10))
elseif not d[e]then
a.buttonState[e]=2
g.util:shader(f,0,true)
f:setTouchEnabled(true)
f:setTitleText(lang("friend_5"))
else
a.buttonState[e]=3
g.util:shader(f,1,true)
f:setTouchEnabled(false)
f:setTitleText(lang("ui_627"))
end
end
end
function getName(a)return g.panelNameConst.activityNewTKCeremonyBuyPanel end
_B(_M,"clear",4349,"createTabSound",3362,"createEventTable",4380)
function btnHandler(a,b)
if a.buttonState[b]==1 then
g.moduleManager.open(g.panelNameConst.vipPanel)
else
activityNewTKCeremonyProxy:fetchDiscountReward(b)
end
end
_B(_M,"regNote",1461,"removeNote",866) end)
_R("game/modules/activity/activityNewTKCeremony/ActivityNewTKCeremonyItem",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityNewTKCeremonyItemCell=_RM"activity.activityNewTKCeremony.ActivityNewTKCeremonyItemCell"
activityNewTKCeremonyProxy=_RM("activity.activityNewTKCeremony.ActivityNewTKCeremonyProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
activityNewTKCeremonyData=g.mainData.activityNewTKCeremonyData
_B(_M,"createInstance",199,"ctor",1019)
function initlayout(a)
a.panel=g.baseJsonUI:new(a:getJsonName())
a:addChild(a.panel)
a.lvLab=a.panel:getUIByName("Label_des_lv")
a.lvLab2=a.panel:getUIByName("Label_des_lv2")
a.getPnl1=a.panel:getUIByName("Panel_get1")
a.getPnl2=a.panel:getUIByName("Panel_get2")
a.rewardPnl1=a.panel:getUIByName("Panel_reward1")
a.rewardPnl2=a.panel:getUIByName("Panel_reward2")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.reward1={}
a.reward2={}
local b
b=ActivityNewTKCeremonyItemCell:new()
a.rewardPnl1:addChild(b)
b:setPosition(ccp(0,-80))
a.reward1[1]=b
b=ActivityNewTKCeremonyItemCell:new()
a.rewardPnl1:addChild(b)
b:setPosition(ccp(0,-80*2-8))
a.reward1[2]=b
b=ActivityNewTKCeremonyItemCell:new()
a.rewardPnl2:addChild(b)
b:setPosition(ccp(0,-80))
a.reward2[1]=b
b=ActivityNewTKCeremonyItemCell:new()
a.rewardPnl2:addChild(b)
b:setPosition(ccp(0,-80*2-8))
a.reward2[2]=b
end
function getJsonName(a)return"UI_TKCeremony_main_cell"end
function setData(a,b,c)
super.setData(a,b,c)
a.lvLab:setText("LV."..c)
a.lvLab2:setText("LV."..c)
local d=b.sData
local e=nil
local f=nil
if activityNewTKCeremonyData.level>=d.activity_level then
if b.reward1 then
e=3
end
if b.reward2 then
f=3
end
e=e or 2
f=f or 2
else
e=1
f=1
end
if not activityNewTKCeremonyData.isAdvanced then
f=4
end
for g=1,2 do
if d.activity_reward1[g]then
a.reward1[g]:setVisible(true)
a.reward1[g]:setReward(d.activity_reward1[g])
a.reward1[g]:setState(e)
else
a.reward1[g]:setVisible(false)
end
end
for h=1,2 do
if d.activity_reward2[h]then
a.reward2[h]:setVisible(true)
a.reward2[h]:setReward(d.activity_reward2[h])
a.reward2[h]:setState(f)
else
a.reward2[h]:setVisible(false)
end
end
a.getPnl1:setTouchEnabled(e==2)
a.getPnl2:setTouchEnabled(f==2)
end
_B(_M,"createTabSound",3386)
function createEventTable(a)
local b={}
b["Panel_get1"]=function()activityNewTKCeremonyProxy:fetchReward(a.data,1)end
b["Panel_get2"]=function()activityNewTKCeremonyProxy:fetchReward(a.data,2)end
return b
end
_B(_M,"clearData",4257,"dispose",224) end)
_R("game/modules/activity/activityNewTKCeremony/ActivityNewTKCeremonyItemCell",function(...) module(...,_SU"BaseUI",_PS)
activityNewTKCeremonyProxy=_RM("activity.activityNewTKCeremony.ActivityNewTKCeremonyProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"createInstance",199,"ctor",1019,"initlayout",7375,"setState",7550,"setReward",5614,"clearData",2250,"dispose",224) end)
_R("game/modules/activity/activityNewTKCeremony/ActivityNewTKCeremonyPanel",function(...) module(...,_SU"BasePanel",_PS)
ActivityNewTKCeremonyItem=_RM"activity.activityNewTKCeremony.ActivityNewTKCeremonyItem"
ActivityNewTKCeremonyBigItem=_RM"activity.activityNewTKCeremony.ActivityNewTKCeremonyBigItem"
activityNewTKCeremonyProxy=_RM("activity.activityNewTKCeremony.ActivityNewTKCeremonyProxy"):ins()
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
activityNewTKCeremonyData=g.mainData.activityNewTKCeremonyData
BG_RES_PATH=g.resPathConst.Icon.."jieriqingdian/"
function ctor(a)a:dataReady()end
function dataReady(a)
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_FESTIVAL_TKCEREMONY)
a._endTime=activityNewTKCeremonyData._endTime
a:loadRes()
a:initlayout()
a:setDataToUI()
a:refreshRedP()
a:regNote()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_TKCeremony_main")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.timeLab=a.panel:getUIByName("Label_countDown")
a.adPicImg=a.panel:getUIByName("Image_adPic")
a.expBar=a.panel:getUIByName("ProgressBar_13")
a.expLab=a.panel:getUIByName("Label_exp")
a.lvLab=a.panel:getUIByName("Label_lv")
a.taskRedP=a.panel:getUIByName("Image_getExpRedP")
a.gotoRedP=a.panel:getUIByName("Image_gotoRedP")
a.getAllBtn=a.panel:getUIByName("Button_getAll")
local b=a.panel:getUIByName("Label_des2")
local c=a.panel:getUIByName("Panel_cellBg")
local d=ActivityNewTKCeremonyBigItem:new()
a.lastCell=d
c:addChild(d)
a.rewardLV=a.panel:getUIByName("ListView_6")
a.rewardLVA=ListViewWithBaseCellAdapter:new()
a.rewardLVA:regUI(a.rewardLV,ActivityNewTKCeremonyItem,104,0,1,392,0)
b:setText(activityNewTKCeremonyData.config.adv_des)
g.util.addLabelStroke(a.timeLab,ccc3(35,16,54))
g.util.addLabelStroke(a.expLab,ccc3(35,16,54))
a.panel:getUIByName("Button_getExp"):enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.panel:getUIByName("Button_buyLv"):enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.getAllBtn:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.adPicImg:loadTexture(BG_RES_PATH..activityNewTKCeremonyData.config.adPic)
a:initTimer()
end
function refreshRedP(a)
a.taskRedP:setVisible(activityNewTKCeremonyData.redPoint.taskRedP:getState())
a.gotoRedP:setVisible(activityNewTKCeremonyData.redPoint.rechargePackRedP:getState())
end
_B(_M,"loadRes",622,"removeRes",631,"createTabSound",6063)
function createEventTable(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_getExp"]=function()g.moduleManager.open(g.panelNameConst.activityNewTKCeremonyTaskPanel)end
b["Button_buyLv"]=function()g.moduleManager.open(g.panelNameConst.activityNewTKCeremonyBuyExpPanel)end
b["Button_explain"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,54)end
b["Button_goto"]=function()
if activityNewTKCeremonyProxy:checkTime()then
g.moduleManager.open(g.panelNameConst.activityNewTKCeremonyBuyPanel)
end
end
b["Button_getAll"]=function()activityNewTKCeremonyProxy:fetchAllReward()end
return b
end
function setDataToUI(a)
a:refreshExp()
local b={}
local c=#activityNewTKCeremonyData.rewardList
for d,e in ipairs(activityNewTKCeremonyData.rewardList)do
if d<c then
table.insert(b,e)
end
end
a.rewardLVA:resetData(b)
a.lastCell:setData(activityNewTKCeremonyData.rewardList[c],c)
end
function refreshExp(a)
local b,c=activityNewTKCeremonyProxy:culculateExp(activityNewTKCeremonyData.level)
if c~=0 then
a.expLab:setText(b.."/"..c)
a.expBar:setPercent(b/c*100)
else
a.expLab:setText("max")
a.expBar:setPercent(100)
end
a.lvLab:setText("LV."..activityNewTKCeremonyData.level)
end
function initTimer(a)
a.actTimer=LessTimeLabelAdapter:new()
a.actTimer:regInfo(a.timeLab,a.lessTimerChangeFunc,a)
a.actTimer:setLessTime(a._endTime-g.timeManager:getServerTime())
end
_B(_M,"lessTimerChangeFunc",1858)
function getName(a)return g.panelNameConst.activityNewTKCeremonyPanel end
_B(_M,"dispose",4052,"regNote",4753,"removeNote",3679) end)
_R("game/modules/activity/activityNewTKCeremony/ActivityNewTKCeremonyProxy",function(...) module(...,_SC"BaseProxy",_PS)
activityNewTKCeremonyData=g.mainData.activityNewTKCeremonyData
TITLE_PIC={
"public_word_dianfeng",
"public_word_zhuoyue",
}
_ins=nil
_B(_M,"ins",951,"ctor",1011)
function essentialData(a)return{activityNewTKCeremonyData}end
_B(_M,"fetchReward",6696)
function onFetchReward(a,b,c,d)
c["reward"..d]=true
local e=c.sData["activity_reward"..d]
g.rewardManager:addRewardsByFixTb(e,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
activityNewTKCeremonyData.redPoint.rewardRedP:refreshState()
sendNotification(g.noteConst.NOTE_TKCEREMONY_MAIN_PANEL_REFRESH)
end
function fetchAllReward(a,b,c)
if not a:checkTime()then
return
end
local d=activityNewTKCeremonyData.level
local e=activityNewTKCeremonyData.isAdvanced
local f=activityNewTKCeremonyData.rewardList
local h={}
for i,j in ipairs(f)do
if i<=d then
if not j.reward1 or(e and not j.reward2)then
table.insert(h,j)
end
else
break
end
end
if#h>=1 then
if g.mainData.bagData:checkBagIsFull()then
g.alertSuspend:showAlert(lang("translate_1569"))
else
g.network:sendMsg(g.netConst.CS_ACTIVITY_TKCEREMONY_FETCH_ALL_REWARD,function(b,c)a:onFetchAllReward(b,h)end,{})
end
else
g.alertSuspend:showAlert(lang("translate_2180"))
end
end
function onFetchAllReward(a,b,c)
local d={}
local e=activityNewTKCeremonyData.isAdvanced
for f,h in ipairs(c)do
if not h.reward1 then
d=g.util:mergeTable(d,h.sData.activity_reward1)
h.reward1=true
end
if e and not h.reward2 then
d=g.util:mergeTable(d,h.sData.activity_reward2)
h.reward2=true
end
end
d=g.util:mergeRewards(d)
g.rewardManager:addRewardsByFixTb(d,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)
activityNewTKCeremonyData.redPoint.rewardRedP:refreshState()
sendNotification(g.noteConst.NOTE_TKCEREMONY_MAIN_PANEL_REFRESH)
end
_B(_M,"fetchTaskReward",6478)
function onFetchTaskReward(a,b,c)
c.gotten=true
local d=c.sData.mission_exp
local e=clone(c.sData.mission_reward,true)
table.insert(e,{g.priceTypeConst.TK_CEREMONY_EXP,0,d})
activityNewTKCeremonyData:setExp(activityNewTKCeremonyData.exp+d)
g.rewardManager:addRewardsByFixTb(e,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
activityNewTKCeremonyData.redPoint.taskRedP:refreshState()
sendNotification(g.noteConst.NOTE_TKCEREMONY_EXP_CHG)
sendNotification(g.noteConst.NOTE_TKCEREMONY_TASK_CHG)
end
function fetchAllTaskReward(a)
if not a:checkTime()then
return
end
local b=activityNewTKCeremonyData.taskList
local c={}
for d,e in ipairs(b)do
local f=e.progress
local h=e.sData.num
if f>=h and not e.gotten then
table.insert(c,e)
end
end
if#c>=1 then
if g.mainData.bagData:checkBagIsFull()then
g.alertSuspend:showAlert(lang("translate_1569"))
else
g.network:sendMsg(g.netConst.CS_ACTIVITY_TKCEREMONY_FETCH_ALL_TASK_REWARD,function(b,d)a:onFetchAllTaskReward(b,c)end,{})
end
else
g.alertSuspend:showAlert(lang("translate_2180"))
end
end
function onFetchAllTaskReward(a,b,c)
local d=0
local e={}
for f,h in ipairs(c)do
d=d+h.sData.mission_exp
e=g.util:mergeTable(e,h.sData.mission_reward)
h.gotten=true
end
table.insert(e,{g.priceTypeConst.TK_CEREMONY_EXP,0,d})
e=g.util:mergeRewards(e)
activityNewTKCeremonyData:setExp(activityNewTKCeremonyData.exp+d)
g.rewardManager:addRewardsByFixTb(e,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
activityNewTKCeremonyData.redPoint.taskRedP:refreshState()
sendNotification(g.noteConst.NOTE_TKCEREMONY_EXP_CHG)
sendNotification(g.noteConst.NOTE_TKCEREMONY_TASK_CHG)
end
function buyExpAndCheck(a,b,c)
if not a:checkTime()then
return
end
if activityNewTKCeremonyData.buyExpNum<activityNewTKCeremonyData.config.buyExp_num then
local d=c[2]
if g.mainData.userdata:getGoldRecharge()<d then
g.alertSuspend:showAlert(lang("world_team_23"))
else
local e=
function()
a:buyExp(b,c)
end
local f={sureCb=e,tip1=string.format(lang("translate_2181"),d),spendNum=d}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,f)
end
else
g.alertSuspend:showAlert(lang("translate_246"))
end
end
function buyExp(a,b,c)
if not a:checkTime()then
return
end
if activityNewTKCeremonyData.buyExpNum<activityNewTKCeremonyData.config.buyExp_num then
g.network:sendMsg(g.netConst.CS_ACTIVITY_TKCEREMONY_BUY_EXP,function(d,e)a:onBuyExp(d,b,c)end,{b})
else
g.alertSuspend:showAlert(lang("translate_246"))
end
end
function onBuyExp(a,b,c,d)
local e=d[1]
activityNewTKCeremonyData.buyExpNum=activityNewTKCeremonyData.buyExpNum+1
activityNewTKCeremonyData:setExp(activityNewTKCeremonyData.exp+e)
g.mainData.userdata:delGoldRecharge(d[2])
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{{g.priceTypeConst.TK_CEREMONY_EXP,0,e}})
activityNewTKCeremonyData.redPoint.rewardRedP:refreshState()
sendNotification(g.noteConst.NOTE_TKCEREMONY_BUY_EXP_REFRESH)
sendNotification(g.noteConst.NOTE_TKCEREMONY_EXP_CHG)
end
function fetchDiscountReward(a,b)
if not a:checkTime()then
return
end
local c=activityNewTKCeremonyData.config["goldrecharge"..b]
if g.mainData.bagData:bagIsFullByBagReward(c)then
g.alertSuspend:showAlert(lang("translate_1569"))
else
g.network:sendMsg(g.netConst.CS_ACTIVITY_TKCEREMONY_FETCH_DISCOUNT_REWARD,function(c,d)a:onFetchDiscountReward(c,b)end,{b})
end
end
function onFetchDiscountReward(a,b,c)
activityNewTKCeremonyData.discountPack[c]=true
local d=activityNewTKCeremonyData.config["goldrecharge"..c]
for e,f in ipairs(d)do
if f[1]==g.priceTypeConst.TK_CEREMONY_EXP then
a:setExp(activityNewTKCeremonyData.exp+f[3])
end
end
g.rewardManager:addRewardsByFixTb(d,false)
g.moduleManager.open(
g.panelNameConst.gainItemListInfoCustomPanel,
{items=d,pic=string.format("%sword/%s.png",g.resPathConst.PublicSource,TITLE_PIC[c])}
)
activityNewTKCeremonyData.redPoint.rechargePackRedP:refreshState()
sendNotification(g.noteConst.NOTE_TKCEREMONY_MAIN_PANEL_REFRESH)
sendNotification(g.noteConst.NOTE_TKCEREMONY_DISCOUNT_PACK_CHG)
end
function culculateExp(a,b)
local c,d=0,0
if b>=#activityNewTKCeremonyData.taskDbData:getAllIds()then
return c,d
end
local e=0
if b>0 then
e=activityNewTKCeremonyData.rewardList[b].sData.activity_exp
end
local f=activityNewTKCeremonyData.rewardList[b+1]
c=activityNewTKCeremonyData.exp-e
d=f.sData.activity_exp-e
return c,d
end
function checkTime(a)
local b=activityNewTKCeremonyData._endTime
if g.timeManager:getServerTime()<b then
return true
else
g.alertSuspend:showAlert(lang("newYear_5"))
return false
end
end end)
_R("game/modules/activity/activityNewTKCeremony/ActivityNewTKCeremonyTaskItem",function(...) module(...,_SU"BaseListViewCell",_PS)
activityNewTKCeremonyproxy=_RM("activity.activityNewTKCeremony.ActivityNewTKCeremonyProxy"):ins()
_B(_M,"dispose",964,"ctor",775,"initLayout",7772,"setData",5915,"dealRewards",7600,"getRewardIcon",7789,"removeItems",1280,"dataChange",7873,"createIcon",7015)
function clearData(a)a:removeItems()super.clearData(a)end
function createTabEvent(a)
local b={}
b["Button_goto"]=function()g.linkTargetManager:linkById(a.data.sData.link_target_id)end
b["Button_get"]=function()activityNewTKCeremonyproxy:fetchTaskReward(a.data)end
return b
end
_B(_M,"createTabSound",3363) end)
_R("game/modules/activity/activityNewTKCeremony/ActivityNewTKCeremonyTaskPanel",function(...) module(...,_SU"BasePanel",_PS)
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityNewTKCeremonyTaskItem=_RM"activity.activityNewTKCeremony.ActivityNewTKCeremonyTaskItem"
activityNewTKCeremonyData=g.mainData.activityNewTKCeremonyData
activityNewTKCeremonyProxy=_RM("activity.activityNewTKCeremony.ActivityNewTKCeremonyProxy"):ins()
_B(_M,"ctor",2049,"initPanel",5497)
function initComp(a)
a.dailyTaskLab=a.panel:getUIByName("Label_integral")
a.desLab=a.panel:getUIByName("Label_des")
a.getAllBtn=a.panel:getUIByName("Button_getAll")
local b=a.panel:getUIByName("ListView_reward")
b:setDirection(SCROLLVIEW_DIR_VERTICAL)
b:setTouchEnabled(true)
a.taskLVA=ListViewWithBaseCellAdapter:new()
a.getAllBtn:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.taskLVA:regUI(b,ActivityNewTKCeremonyTaskItem,134,10,1,760,0)
a.desLab:setText(activityNewTKCeremonyData.config.task_show)
a:onRefreshRewardPanel()
a:regNote()
end
_B(_M,"onRefreshRewardPanel",156)
function onGetReward(a,b)
local c=activityNewTKCeremonyData.taskList
local d={}
for e,f in ipairs(c)do
if g.mainData.openSwitchData:isAlreadyOpen(f.sData.function_node)then
table.insert(d,f)
end
end
local h=function(b,c)
return a:taskListSort(b,c)
end
table.sort(d,h)
local i=0
for j=#d,1,-1 do
if not d[j].gotten then
break
end
i=i+1
end
a.dailyTaskLab:setText(string.format("%d/%d",g.mainData.dayTaskData:getScore(),activityNewTKCeremonyData.config.integration))
a.taskLVA:resetData(d)
end
_B(_M,"taskListSort",4893,"taskListState",3853)
function getName(a)return g.panelNameConst.activityNewTKCeremonyTaskPanel end
_B(_M,"clear",2963,"regNote",1462,"removeNote",867)
function createTabEvent(a)
local b={}
b["Button_getAll"]=function()activityNewTKCeremonyProxy:fetchAllTaskReward()end
return b
end
_B(_M,"createTabSound",1946) end)
_R("game/modules/activity/activityRechargeGiftDraw/ActivityRechargeGiftDrawMainPanel",function(...) module(...,_SU"BasePanel",_PS)
ActivityRechargeGiftDrawProxy=_RM"activity.activityRechargeGiftDraw.ActivityRechargeGiftDrawProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
PlayerListCell=_RM"activity.activityRechargeGiftDraw.PlayerListCell"
TabButtonList=_RU"TabButtonList"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b,c)
super.ctor(a)
a._proxy=ActivityRechargeGiftDrawProxy:ins()
a._dataClass=g.mainData.activtyRechargeGiftDrawData
a._state=0
a._iconTable={}
a._rechargeIconTable={}
a._redPointTable={}
a._proxy:checkDataAvialable(function()
a:dataReady()
end)
end
function dataReady(a)
g.util:tableToString(a._dataClass._data,true)
a:initUI()
a:addNoter()
end
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_rechargeGiftDraw_main")
a:addWidget(a.panel)
a._switchWidgetTab={}
a._numberTipRewardTab={}
a._timeAdapterTab={}
a._panelTab={}
a.tabButton=TabButtonList:new()
a.tabButton:setAllDefaultSound()
local b={}
for c=1,3 do
local d={}
d.btn=a.panel:getUIByName("Button_recharge_"..c)
d.lb_normal=a.panel:getUIByName("Label_recharge_"..c)
d.lb_selected=a.panel:getUIByName("Label_recharge_"..c.."_select")
a._switchWidgetTab[c]=d
b[d.btn]=function()
a:swtichRechargeCallback(c)
end
g.util.addLabelStrokeHex(d.lb_normal,"94471b",2)
g.util.addLabelStrokeHex(d.lb_selected,"94471b",2)
end
a.tabButton:setButtons(b)
a._panelTab[a._dataClass.STATE_RECHARGE]=a.panel:getUIByName("Panel_recharge")
a:initRechargePanel()
a._panelTab[a._dataClass.STATE_REWARD]=a.panel:getUIByName("Panel_getReward")
a:initGetRewardPanel()
a:createRedPoint()
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._curRechargeIndex=1
a.tabButton:setDefaultSelect(a.panel:getUIByName("Button_recharge_1"))
a._switchWidgetTab[1].lb_selected:setVisible(true)
a._switchWidgetTab[1].lb_normal:setVisible(false)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_13"),"9a321e",2)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_14"),"9a321e",2)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_15"),"9a321e",2)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_16"),"9a321e",2)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_18"),"9a321e",2)
a:refreshUI()
end
function initRechargePanel(a)
a.panel_rewardPre=a.panel:getUIByName("Panel_rewardPre")
a.panel_rechargeReward=a.panel:getUIByName("Panel_rechargeReward")
a.lb_limitNum=a.panel:getUIByName("Label_limitNum")
a.btn_gotoRecharge=a.panel:getUIByName("Button_gotoRecharge")
a.btn_get=a.panel:getUIByName("Button_get")
a.img_done=a.panel:getUIByName("Image_done")
g.util:shader(a.img_done,1)
a._numberTipRewardTab[a._dataClass.STATE_RECHARGE]={}
a._numberTipRewardTab[a._dataClass.STATE_RECHARGE].img_activeTip=a.panel:getUIByName("Image_haveNumberPre")
a._numberTipRewardTab[a._dataClass.STATE_RECHARGE].img_unactiveTip=a.panel:getUIByName("Image_noNumberPre")
a.btn_dailyBox=a.panel:getUIByName("Button_dailyBox")
a.img_dailyBoxOpen=a.panel:getUIByName("Image_dailyBoxOpen")
a.img_dailyRedPoint=a.panel:getUIByName("Image_red")
a.lb_rewardNum=a.panel:getUIByName("Label_numberPre")
a.lb_timePre=a.panel:getUIByName("Label_timePre")
a._timeAdapterTab[a._dataClass.STATE_RECHARGE]=LessTimeLabelAdapter:new()
a._timeAdapterTab[a._dataClass.STATE_RECHARGE]:regInfo(a.lb_timePre,a.timeChangeCallback,a,a.timeEndCallback_Recharge,a)
a._timeAdapterTab[a._dataClass.STATE_PRE]=LessTimeLabelAdapter:new()
a._timeAdapterTab[a._dataClass.STATE_PRE]:regInfo(a.lb_timePre,a.timeChangeCallback,a,a.timeEndCallback_Pre,a)
if a._dataClass:getActivityState()==a._dataClass.STATE_RECHARGE then
local b=a._dataClass:getStateEndTime(a._dataClass.STATE_RECHARGE)
local c=b-g.timeManager:getServerTime()
a._timeAdapterTab[a._dataClass.STATE_RECHARGE]:setLessTime(c)
elseif a._dataClass:getActivityState()==a._dataClass.STATE_PRE then
local d=a._dataClass:getStateEndTime(a._dataClass.STATE_PRE)
local e=d-g.timeManager:getServerTime()
a._timeAdapterTab[a._dataClass.STATE_PRE]:setLessTime(e)
end
a.lb_rechargeTip=a.panel:getUIByName("Label_timeTitlePre")
a.lb_drawingTip=a.panel:getUIByName("Label_time_KaiJiangZhong")
a.lb_rewardStateTip=a.panel:getUIByName("Label_time_YiKaiJiang")
end
function initGetRewardPanel(a)
a.panel_Reward=a.panel:getUIByName("Panel_reward")
a.btn_getReward=a.panel:getUIByName("Button_getReward")
a.img_doneReward=a.panel:getUIByName("Image_doneReward")
g.util:shader(a.img_doneReward,1)
a._numberTipRewardTab[a._dataClass.STATE_REWARD]={}
a._numberTipRewardTab[a._dataClass.STATE_REWARD].img_activeTip=a.panel:getUIByName("Image_haveNumber")
a._numberTipRewardTab[a._dataClass.STATE_REWARD].img_unactiveTip=a.panel:getUIByName("Image_noNumber")
a.listView=a.panel:getUIByName("ListView_list")
a._playerListView=ListViewWithBaseCellAdapter:new()
a._playerListView:regUI(a.listView,PlayerListCell,100,5,1,260)
a.lb_time=a.panel:getUIByName("Label_time")
a._timeAdapterTab[a._dataClass.STATE_REWARD]=LessTimeLabelAdapter:new()
a._timeAdapterTab[a._dataClass.STATE_REWARD]:regInfo(a.lb_time,a.timeChangeCallback,a,a.timeEndCallback_Reward,a)
if a._dataClass:getActivityState()==a._dataClass.STATE_REWARD then
local b=a._dataClass:getStateEndTime(a._dataClass.STATE_REWARD)
local c=b-g.timeManager:getServerTime()
a._timeAdapterTab[a._dataClass.STATE_REWARD]:setLessTime(c)
end
end
function _creatEventTb(a)
local b={}
b["Button_exit"]=function()
g.moduleManager.close(g.panelNameConst.activityRechargeGiftDrawMainPanel)
end
b["Button_introduction"]=function()
g.moduleManager.open(g.panelNameConst.introductionPanel,116)
end
b["Button_server"]=function()
end
b["Button_myNumberPre"]=function()
if a._dataClass:getRechargeState(a._curRechargeIndex)<1 then
g.alertSuspend:showAlert(lang("translate_3792"))
return
end
g.moduleManager.open(g.panelNameConst.activityRechargeGiftDrawNumberrPanel,a._curRechargeIndex)
end
b["Button_dailyBox"]=function()
local b=a._dataClass:getDailyRewardState()
if b>1 then
g.alertSuspend:showAlert(lang("ui_627"))
return
end
if a._dataClass:getActivityState()~=a._dataClass.STATE_RECHARGE then
g.alertSuspend:showAlert(lang("translate_3793"))
return
end
a._proxy:getDailyRewardRequest()
end
b["Button_myNumber"]=function()
if a._dataClass:getRechargeState(a._curRechargeIndex)<1 then
g.alertSuspend:showAlert(lang("translate_3792"))
return
end
g.moduleManager.open(g.panelNameConst.activityRechargeGiftDrawNumberrPanel,a._curRechargeIndex)
end
b["Button_gotoRecharge"]=function()
if a._dataClass:getActivityState()~=a._dataClass.STATE_RECHARGE then
g.alertSuspend:showAlert(lang("translate_3794"))
return
end
g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_RECHARGE)
end
b["Button_get"]=function()
local b=a._dataClass:getRechargeState(a._curRechargeIndex)
if b<1 then
g.alertSuspend:showAlert(lang("translate_3795"))
return
elseif b>1 then
g.alertSuspend:showAlert(lang("ui_627"))
return
end
if a._dataClass:getActivityState()==a._dataClass.STATE_REWARD then
g.alertSuspend:showAlert(lang("translate_3793"))
return
end
a._proxy:getRechargeRewardRequest(a._curRechargeIndex)
end
b["Button_getReward"]=function()
if a._dataClass:getActivityState()==a._dataClass.STATE_END then
g.alertSuspend:showAlert(lang("newYear_5"))
return
elseif a._dataClass:getActivityState()~=a._dataClass.STATE_REWARD then
g.alertSuspend:showAlert(lang("translate_3796"))
return
end
if a._dataClass:getRechargeState(a._curRechargeIndex)==0 then
g.alertSuspend:showAlert(lang("translate_3797"))
return
end
local b=a._dataClass:getDrawState(a._curRechargeIndex)
if b<1 then
g.alertSuspend:showAlert(lang("translate_3798"))
return
elseif b>1 then
g.alertSuspend:showAlert(lang("ui_627"))
return
end
a._proxy:getDrawRewardRequest(a._curRechargeIndex)
end
return b
end
function createTabSound(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_introduction"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_myNumberPre"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_getReward"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_myNumber"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_dailyBox"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_gotoRecharge"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function addNoter(a)
regNotification(g.noteConst.NOTE_ACTIVITY_RECHARGE_GIFT_DRAW_DAILY,a.refreshDailyBox,a)
regNotification(g.noteConst.NOTE_ACTIVITY_RECHARGE_GIFT_DRAW_REFRESH,a.refreshUI,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_ACTIVITY_RECHARGE_GIFT_DRAW_DAILY,a)
removeNotification(g.noteConst.NOTE_ACTIVITY_RECHARGE_GIFT_DRAW_REFRESH,a)
end
function getName(a)return g.panelNameConst.activityRechargeGiftDrawMainPanel end
function dispose(a)
a:removeNoter()
a._switchWidgetTab=nil
a._numberTipRewardTab=nil
for b,c in pairs(a._timeAdapterTab)do
c:dispose()
end
a._timeAdapterTab=nil
a._panelTab=nil
a:clearIconTable(a._iconTable)
a._iconTable=nil
a:clearIconTable(a._rechargeIconTable)
a._rechargeIconTable=nil
a._redPointTable=nil
super:dispose()
end
function swtichRechargeCallback(a,b)
local c=a.tabButton.currentBtn:getTag()
a._curRechargeIndex=tonumber(b)
for d,e in ipairs(a._switchWidgetTab)do
e.lb_normal:setVisible(d~=b)
e.lb_selected:setVisible(d==b)
end
Logger.showTrace("档位切换："..a._curRechargeIndex)
a:refreshUI()
end
function timeChangeCallback(a,b)local c=g.timeUtil:getDayTimeStringBySecond(b,true)return c end
function timeEndCallback_Recharge(a)
g.alertSuspend:showAlert(lang("translate_3790"))
local b=a._dataClass:getStateEndTime(a._dataClass.STATE_PRE)
local c=b-g.timeManager:getServerTime()
a._timeAdapterTab[a._dataClass.STATE_PRE]:setLessTime(c)
Logger.showTrace("开奖阶段-启动倒计时："..a._dataClass:getTimeStrBySec(c))
a:refreshUI()
end
function timeEndCallback_Pre(a)
g.alertSuspend:showAlert(lang("translate_3791"))
local b=a._dataClass:getStateEndTime(a._dataClass.STATE_REWARD)
local c=b-g.timeManager:getServerTime()
a._timeAdapterTab[a._dataClass.STATE_REWARD]:setLessTime(c)
Logger.showTrace("发奖阶段-启动倒计时："..a._dataClass:getTimeStrBySec(c))
a._dataClass:getDrawResult()
end
function timeEndCallback_Reward(a)
g.alertSuspend:showAlert(lang("translate_1458"))
a:refreshUI()
end
function refreshUI(a)
local b=a._dataClass:getActivityState()
Logger.showTrace("\t ///////////////// 锦鲤抽奖：当前活动阶段 - "..b)
local c=a._dataClass:getAllPrice()
for d=1,#a._switchWidgetTab do
a._switchWidgetTab[d].lb_normal:setText(c[d]..lang("ui_49"))
a._switchWidgetTab[d].lb_selected:setText(c[d]..lang("ui_49"))
end
if b==a._dataClass.STATE_REWARD then
a._panelTab[a._dataClass.STATE_REWARD]:setVisible(true)
a._panelTab[a._dataClass.STATE_RECHARGE]:setVisible(false)
a:refreshRewardPanel()
for e=1,3 do
local f=a._dataClass:getDrawState(e)==1
a._redPointTable["switchBtn_"..e]:setVisible(f)
Logger.showTrace(string.format("档位 %d 红点状态：%s",e,tostring(f)))
end
elseif b==a._dataClass.STATE_END then
else
a._panelTab[a._dataClass.STATE_REWARD]:setVisible(false)
a._panelTab[a._dataClass.STATE_RECHARGE]:setVisible(true)
a:refreshRechargePanel()
for g=1,3 do
local h=a._dataClass:getRechargeState(g)==1
a._redPointTable["switchBtn_"..g]:setVisible(h)
Logger.showTrace(string.format("档位 %d 红点状态：%s",g,tostring(h)))
end
end
end
function refreshDailyBox(a)
local b=a._dataClass:getDailyRewardState()
local c=a._dataClass:getActivityState()<a._dataClass.STATE_PRE
Logger.showTrace(string.format("每日宝箱：%s %s",tostring(b),tostring(c)))
a.btn_dailyBox:stopAllActions()
if not c then
a.btn_dailyBox:setVisible(false)
a.img_dailyBoxOpen:setVisible(false)
a.img_dailyRedPoint:setVisible(false)
elseif b==1 then
a.btn_dailyBox:setVisible(true)
a.img_dailyBoxOpen:setVisible(false)
a.img_dailyRedPoint:setVisible(true)
local d=CCArray:create()
d:addObject(CCRotateTo:create(0.1,10))
d:addObject(CCRotateTo:create(0.1,-10))
d:addObject(CCRotateTo:create(0.1,0))
d:addObject(CCDelayTime:create(1))
local e=CCRepeatForever:create(CCSequence:create(d))
a.btn_dailyBox:runAction(e)
else
a.btn_dailyBox:setVisible(false)
a.img_dailyBoxOpen:setVisible(true)
a.img_dailyRedPoint:setVisible(false)
end
end
function refreshRechargePanel(a)
Logger.showTrace("锦鲤抽奖：刷新充值界面")
local b=a._dataClass:getRewardDataByIndex(a._curRechargeIndex)
local c=a._dataClass:getActivityState()
a:clearIconTable(a._iconTable)
local d=g.priceIconFactory:createIconByTable(b.drawReward,g.priceTypeConst.TYPE_8,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
if d==nil then
Logger.showTrace("icon创建失败")
else
table.insert(a._iconTable,d)
d:setAnchorPoint(ccp(0.5,0.5))
a.panel_rewardPre:addChild(d)
d:setPosition(ccp(60,60))
end
a:clearIconTable(a._rechargeIconTable)
local e=a.panel_rechargeReward:getContentSize()
local f=e.width
local h=e.height
local i=f/(#b.rechargeReward+1)
for j,k in ipairs(b.rechargeReward)do
local l=g.priceIconFactory:createIconByTable(k,g.priceTypeConst.TYPE_3,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
table.insert(a._rechargeIconTable,l)
l:setAnchorPoint(ccp(0.5,0.5))
a.panel_rechargeReward:addChild(l)
l:setPosition(ccp(j*i,h*0.5))
end
a.lb_limitNum:setText(string.format(lang("translate_3799"),b.limitNum))
if c>a._dataClass.STATE_RECHARGE then
g.util:shader(a.btn_gotoRecharge,1)
else
g.util:shader(a.btn_gotoRecharge,0)
end
local m=a._dataClass:getRechargeState(a._curRechargeIndex)
if m==0 then
a.btn_gotoRecharge:setVisible(true)
a.btn_get:setVisible(false)
a.img_done:setVisible(false)
a._numberTipRewardTab[a._dataClass.STATE_RECHARGE].img_activeTip:setVisible(false)
a._numberTipRewardTab[a._dataClass.STATE_RECHARGE].img_unactiveTip:setVisible(true)
elseif m==1 then
a.btn_gotoRecharge:setVisible(false)
a.btn_get:setVisible(true)
a.img_done:setVisible(false)
a._numberTipRewardTab[a._dataClass.STATE_RECHARGE].img_activeTip:setVisible(true)
a._numberTipRewardTab[a._dataClass.STATE_RECHARGE].img_unactiveTip:setVisible(false)
elseif m==2 then
a.btn_gotoRecharge:setVisible(false)
a.btn_get:setVisible(false)
a.img_done:setVisible(true)
a._numberTipRewardTab[a._dataClass.STATE_RECHARGE].img_activeTip:setVisible(true)
a._numberTipRewardTab[a._dataClass.STATE_RECHARGE].img_unactiveTip:setVisible(false)
end
if c==a._dataClass.STATE_RECHARGE then
a.lb_timePre:setVisible(true)
a.lb_rechargeTip:setVisible(true)
a.lb_drawingTip:setVisible(false)
a.lb_rewardStateTip:setVisible(false)
elseif c==a._dataClass.STATE_PRE then
a.lb_timePre:setVisible(true)
a.lb_rechargeTip:setVisible(false)
a.lb_drawingTip:setVisible(true)
a.lb_rewardStateTip:setVisible(false)
else
a.lb_timePre:setVisible(false)
a.lb_rechargeTip:setVisible(false)
a.lb_drawingTip:setVisible(false)
a.lb_rewardStateTip:setVisible(true)
end
a:refreshDailyBox()
a.lb_rewardNum:setText(b.drawNum)
end
function refreshRewardPanel(a)
Logger.showTrace("锦鲤抽奖：刷新开奖界面")
local b=a._dataClass:getRewardDataByIndex(a._curRechargeIndex)
a:clearIconTable(a._iconTable)
local c=g.priceIconFactory:createIconByTable(b.drawReward,g.priceTypeConst.TYPE_8,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
if c==nil or a.panel_Reward==nil then
Logger.showTrace("icon创建失败")
else
table.insert(a._iconTable,c)
c:setAnchorPoint(ccp(0.5,0.5))
a.panel_Reward:setVisible(true)
a.panel_Reward:addChild(c)
c:setPosition(ccp(60,60))
c:setVisible(true)
end
local d=a._dataClass:getDrawState(a._curRechargeIndex)
a.btn_getReward:setVisible(d~=2)
if d==0 then
g.util:shader(a.btn_getReward,1)
elseif d==1 then
g.util:shader(a.btn_getReward,0)
end
a.img_doneReward:setVisible(d==2)
local e=a._dataClass:getRechargeState(a._curRechargeIndex)
a._numberTipRewardTab[a._dataClass.STATE_REWARD].img_activeTip:setVisible(e~=0)
a._numberTipRewardTab[a._dataClass.STATE_REWARD].img_unactiveTip:setVisible(e==0)
local f=a._dataClass:getPlayerListData(a._curRechargeIndex)
a._playerListView:resetData(f)
end
function createRedPoint(a)
local b=g.resPathConst.PublicSource.."icon/public_icon_redPoint.png"
for c,d in ipairs(a._switchWidgetTab)do
local e=ImageView:create()
e:setAnchorPoint(ccp(0.5,0.5));
e:loadTexture(b)
a._redPointTable["switchBtn_"..c]=e
d.btn:addChild(e)
local f=d.btn:getSize()
local h=d.btn:getScale()
Logger.showTrace(string.format("w=%f h=%f scale=%f",f.width,f.height,h))
if c==1 then
e:setPosition(ccp(30,-6))
else
e:setPosition(ccp(34,17))
end
end
for i,j in pairs(a._redPointTable)do
j:setVisible(false)
end
end
function clearIconTable(a,b)
local c=#b
if b==nil then
return
end
for d=#b,1,-1 do
b[d]:removeFromParentAndCleanup(true)
if b[d]and b[d].dispose then
b[d]:dispose()
end
b[d]=nil
end
Logger.showTrace(string.format("Table len: %d -> %d",c,#b))
end
function removeRedPointIcon(a)
if a._redPointTable==nil then
return
end
for b,c in pairs(a._redPointTable)do
c:removeFromParentAndCleanup(true)
end
end end)
_R("game/modules/activity/activityRechargeGiftDraw/ActivityRechargeGiftDrawNumberPanel",function(...) module(...,_SU"BasePanel",_PS)
ActivityRechargeGiftDrawProxy=_RM"activity.activityRechargeGiftDraw.ActivityRechargeGiftDrawProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b,c)
super.ctor(a)
a._proxy=ActivityRechargeGiftDrawProxy:ins()
a._rechargeIndex=c
a._dataClass=g.mainData.activtyRechargeGiftDrawData
a._curState=0
a._proxy:checkDataAvialable(function()
a:dataReady()
end)
end
_B(_M,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_rechargeGiftDraw_myNumber")
a:addWidget(a.panel)
a.img_base=a.panel:getUIByName("Image_45")
a.img_base:setTouchEnabled(true)
a.lb_number=a.panel:getUIByName("Label_number")
a.lb_rechargeTimeTitle=a.panel:getUIByName("Label_timeTitle")
a.lb_drawingTimeTitle=a.panel:getUIByName("Label_KaiJiangZhong")
a.lb_rewardTimeTitle=a.panel:getUIByName("Label_YiKaiJiang")
a.lb_time=a.panel:getUIByName("Label_time")
a._timeAdapter=LessTimeLabelAdapter:new()
a._timeAdapter:regInfo(a.lb_time,a.timeChangeCallback,a,a.timeEndCallback,a)
a._curState=a._dataClass:getActivityState()
if a._curState~=a._dataClass.STATE_REWARD then
local b=a._dataClass:getStateEndTime(a._curState)
local c=b-g.timeManager:getServerTime()
a._timeAdapter:setLessTime(c)
end
a.lb_win=a.panel:getUIByName("Label_ZhongJiang")
a.lb_lose=a.panel:getUIByName("Label_WeiZhongJiang")
a.panel:addEvent(a:_creatEventTb())
a:setOutSideClose(true)
a:refreshUI()
end
function _creatEventTb(a)
local b={}
b["Image_45"]=function()
Logger.showTrace("关闭")
g.moduleManager.close(g.panelNameConst.activityRechargeGiftDrawNumberrPanel)
end
return b
end
_B(_M,"createTabSound",533,"addNoter",2,"removeNoter",2)
function getName(a)return g.panelNameConst.activityRechargeGiftDrawNumberrPanel end
function dispose(a)
a:removeNoter()
a._timeAdapter:dispose()
super:dispose()
end
_B(_M,"timeChangeCallback",1379)
function timeEndCallback(a)
if a._curState==a._dataClass.STATE_RECHARGE then
g.alertSuspend:showAlert(lang("translate_3790"))
local b=a._dataClass:getStateEndTime(a._dataClass.STATE_PRE)
local c=b-g.timeManager:getServerTime()
a._timeAdapter:setLessTime(c)
elseif a._curState==a._dataClass.STATE_PRE then
g.alertSuspend:showAlert(lang("translate_3791"))
a._dataClass:getDrawResult()
end
a:refreshUI()
end
function refreshUI(a)
a.lb_number:setText(a._dataClass:getNumber(a._rechargeIndex))
a._curState=a._dataClass:getActivityState()
if a._curState==a._dataClass.STATE_RECHARGE then
a.lb_time:setVisible(true)
a.lb_rechargeTimeTitle:setVisible(true)
a.lb_drawingTimeTitle:setVisible(false)
a.lb_rewardTimeTitle:setVisible(false)
a.lb_win:setVisible(false)
a.lb_lose:setVisible(false)
elseif a._curState==a._dataClass.STATE_PRE then
a.lb_time:setVisible(true)
a.lb_rechargeTimeTitle:setVisible(false)
a.lb_drawingTimeTitle:setVisible(true)
a.lb_rewardTimeTitle:setVisible(false)
a.lb_win:setVisible(false)
a.lb_lose:setVisible(false)
else
a.lb_time:setVisible(false)
a.lb_rechargeTimeTitle:setVisible(false)
a.lb_drawingTimeTitle:setVisible(false)
a.lb_rewardTimeTitle:setVisible(true)
local b=a._dataClass:getDrawState(a._rechargeIndex)
a.lb_win:setVisible(b~=0)
a.lb_lose:setVisible(b==0)
end
end end)
_R("game/modules/activity/activityRechargeGiftDraw/ActivityRechargeGiftDrawProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.activtyRechargeGiftDrawData}end
_B(_M,"_moduleRequestMethodName",280)
function getDailyRewardRequest(a)
local b=g.mainData.activtyRechargeGiftDrawData:getDailyRewardData()
for c,d in ipairs(b)do
if g.mainData.bagData:bagIsFullByBagReward({d})then
g.alertSuspend:showAlert(lang("translate_1569"))
return
end
end
Logger.showTrace("当前元宝："..g.mainData.userdata:getAllGold())
local e=function(a)
if a=="ok"then
g.mainData.activtyRechargeGiftDrawData:receiveDailyReward()
for c,d in ipairs(b)do
if d[1]==g.priceTypeConst.GOLD then
g.spendManager:spendByInfo(g.priceTypeConst.GOLD,-d[3])
Logger.showTrace("获得元宝："..d[3])
end
end
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b)
sendNotification(g.noteConst.NOTE_ACTIVITY_RECHARGE_GIFT_DRAW_DAILY)
else
end
end
g.network:sendMsg(g.netConst.CS_ACTIVITYRECHARGEGIFTDRAW_REC_DAILY,e,{})
end
function getRechargeRewardRequest(a,b)
Logger.showTrace("领取充值奖励："..b)
local c=g.mainData.activtyRechargeGiftDrawData:getRechargeRewardData(b)
for d,e in ipairs(c)do
if g.mainData.bagData:bagIsFullByBagReward({e})then
g.alertSuspend:showAlert(lang("translate_1569"))
return
end
end
local f={b}
local h=function(a)
if a=="ok"then
g.mainData.activtyRechargeGiftDrawData:receiveRechargeReward(b)
for d,e in ipairs(c)do
if e[1]==g.priceTypeConst.GOLD then
g.spendManager:spendByInfo(g.priceTypeConst.GOLD,-e[3])
Logger.showTrace("获得元宝："..e[3])
end
end
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)
sendNotification(g.noteConst.NOTE_ACTIVITY_RECHARGE_GIFT_DRAW_REFRESH)
else
end
end
g.network:sendMsg(g.netConst.CS_ACTIVITYRECHARGEGIFTDRAW_REC_RECHARGE,h,f)
end
function getDrawRewardRequest(a,b)
local c=g.mainData.activtyRechargeGiftDrawData:getDrawRewardData(b)
if g.mainData.bagData:bagIsFullByBagReward({c})then
g.alertSuspend:showAlert(lang("translate_1569"))
return
end
local d={b}
local e=function(a)
if a=="ok"then
g.mainData.activtyRechargeGiftDrawData:receiveDrawReward(b)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{c})
sendNotification(g.noteConst.NOTE_ACTIVITY_RECHARGE_GIFT_DRAW_REFRESH)
else
end
end
g.network:sendMsg(g.netConst.CS_ACTIVITYRECHARGEGIFTDRAW_REC_FINAL,e,d)
end end)
