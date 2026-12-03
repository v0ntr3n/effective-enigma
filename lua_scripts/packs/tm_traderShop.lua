local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RT=_P.rt local _RU=_P.ru
_R("game/game_TM/modules_TM/traderShop/TraderShopBuyTipsPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TraderShopBuyTipsItem=_RT"traderShop.cell.TraderShopBuyTipsItem"
ShopProxy=_RT"traderShop.TraderShopProxy"
function dispose(a)
removeNotification(g.noteConst_TM.NOTE_TIME_MACHINE_PAY_CHANGE,a)
super.dispose(a)
end
function ctor(a,b)
super.ctor(a,b)
a.proxy=ShopProxy:ins()
a:initLayout()
a:setOutSideClose(true)
regNotification(g.noteConst_TM.NOTE_TIME_MACHINE_PAY_CHANGE,a.close,a)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_timeMachine_shopBuyTips")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createHeadEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.dbData=a.proxy:getFundData()
a.Label_dailyRankRewardName_select:setText(string.format(lang("translate_331"),a.dbData[1]["price"]))
local b,c=g.richTextUtil:hypertextToTable(a.dbData[1]["reward_tips"])
a.label=g.richTextUtil:createRichTextFromTable(b,CCSize(430,50),c)
a.label:setAnchorPoint(CCPoint(0,0))
a:addChild(a.label)
a.label:setPosition(ccp(380,175))
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_rankReward,TraderShopBuyTipsItem,100,5,6,100,0)
a._listViewAdapter:resetData(a:getPreviewRewardData())
end
function getPreviewRewardData(a)
local b={}
for c,d in ipairs(a.dbData)do
for e,f in ipairs(d["reward2"])do
table.insert(b,f)
end
end
return a:mergeRewards(b)
end
_BT(_M,"mergeRewards",8064)
function createHeadEvent(a)
local b={}
b["Button_dailyRankReward"]=function()a:buyFund()end
return b
end
_B(_M,"createTabSound",1935)
function buyFund(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_TIME_MACHINE)then
g.alertSuspend:showAlert(lang("newYear_5"))
return
end
local b="04"
local c=a.dbData[1][g.SDKUtil.getPL()]
local d=23
local e=g.databaseManager.payReader:getRowById(c)
g.SDKUtil.pay(tostring(e.id),tostring(e.consume_money),b,e.title,e.currency_name,e.des,{d,30,c})
end
function getName(a)return g.panelNameConst_TM.traderShopBuyTipsPanel end end)
_R("game/game_TM/modules_TM/traderShop/TraderShopPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ShopFundCell=_RT"traderShop.cell.TraderShopFundCell"
ShopGiftCell=_RT"traderShop.cell.TraderShopGiftCell"
ShopProxy=_RT"traderShop.TraderShopProxy"
TabButtonList=_RU"TabButtonList"
function dispose(a)
a:removeBindable()
removeNotification(g.noteConst_TM.NOTE_TIME_MACHINE_PAY_CHANGE,a)
super.dispose(a)
end
function ctor(a,b)
super.ctor(a,b)
a.proxy=ShopProxy:ins()
a.proxy:checkDataAvialable(function(...)
a.proxy:getFundLevel()
a:initLayout()
a:dataReady()
a:addBindable()
end)
end
function addBindable(a)
g.mainData_TM.timeMachineTraderShopData:bindSetter("fund_high",a._fundHighChange,a)
regNotification(g.noteConst_TM.NOTE_TIME_MACHINE_PAY_CHANGE,a.resetPanel,a)
end
function removeBindable(a)
g.mainData_TM.timeMachineTraderShopData:unbindSetter("fund_high",a)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_timeMachine_shop")
a:addWidget(a.panel)
a.Button_fund=a.panel:getUIByName("Button_fund")
a.Button_gift=a.panel:getUIByName("Button_gift")
a.Panel_fund=a.panel:getUIByName("Panel_fund")
a.Panel_gift=a.panel:getUIByName("Panel_gift")
a.Label_lv1=a.panel:getUIByName("Label_lv1")
a.Label_lv2=a.panel:getUIByName("Label_lv2")
a.Label_exp=a.panel:getUIByName("Label_exp")
a.ProgressBar_topLv=a.panel:getUIByName("ProgressBar_topLv")
a.Label_buy_num=a.panel:getUIByName("Label_buy_num")
a.ListView_reward=a.panel:getUIByName("ListView_reward")
a.ListView_gift=a.panel:getUIByName("ListView_gift")
a.Label_fund=a.panel:getUIByName("Label_fund")
a.Label_gift=a.panel:getUIByName("Label_gift")
a.Button_buy=a.panel:getUIByName("Button_buy")
a.Image_activate=a.panel:getUIByName("Image_activate")
a.Image_red=a.panel:getUIByName("Image_red")
a.panel:addEvent(a:createHeadEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
g.util.addLabelStroke(a.Label_buy_num,ccc3(0x5c,0x33,0x20))
g.util.addLabelStroke(a.Label_lv1,ccc3(0x46,0x2a,0))
g.util.addLabelStroke(a.Label_lv2,ccc3(0x46,0x2a,0))
g.util.addLabelStroke(a.Label_exp,ccc3(0x1f,0x11,0))
a._defaultColor=ccc3(0xdc,0xbc,0xa3)
a._selectColor=ccc3(0x6a,0x3c,0x10)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={}
b[a.Button_fund]=function()a.Panel_fund:setVisible(true)a.Panel_gift:setVisible(false)a:setTabLabelStroke(true)end
b[a.Button_gift]=function()a.Panel_gift:setVisible(true)a.Panel_fund:setVisible(false)a:setTabLabelStroke(false)end
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.Button_fund)
a:setTabLabelStroke(true)
a:setFundLevelExp()
end
function setTabLabelStroke(a,b)
if b then
a.Label_fund:setColor(a._selectColor)
a.Label_gift:setColor(a._defaultColor)
else
a.Label_fund:setColor(a._defaultColor)
a.Label_gift:setColor(a._selectColor)
end
end
function setFundLevelExp(a)
local b=a.proxy:getFundData()
a.Label_lv1:setText(a.proxy.fundLv)
a.Label_lv2:setText(a.proxy.fundLv+1)
a.curExp=g.mainData_TM.timeMachineTraderShopData.fund_exp
a.curLvExp=0
if a.proxy.fundLv>0 then
a.curLvExp=b[a.proxy.fundLv]["exp"]
end
if a.proxy.fundLv+1<#b then
a.nextLVExp=b[a.proxy.fundLv+1]["exp"]
else
a.nextLVExp=b[a.proxy.fundLv]["exp"]
end
a.Label_exp:setText(string.format("%s/%s",a.curExp,a.nextLVExp))
a.ProgressBar_topLv:setPercent((a.curExp-a.curLvExp)/(a.nextLVExp-a.curLvExp)*100)
end
function dataReady(a)
a:initFundList()
a:initGiftList()
a._listFundViewAdapter:resetData(a.proxy:getFundData())
a._listGiftViewAdapter:resetData(a:getChargeData())
local b=a.proxy.fundLv
for c=1,a.proxy.fundLv do
local d=g.mainData_TM.timeMachineTraderShopData:getFundInfoBuyNumByID(c)
if d.normal==false and b==a.proxy.fundLv then
b=c
end
end
a._listFundViewAdapter:selectedIndex(b)
a._listGiftViewAdapter:selectedIndex(1)
a.Label_buy_num:setText(string.format(lang("translate_331"),a.proxy:getFundData()[1]["price"]))
a:_fundHighChange()
a.Image_red:setVisible(g.mainData_TM.timeMachineTraderShopData:checkGiftRPFun())
end
function resetPanel(a)
a._listFundViewAdapter:resetData(a.proxy:getFundData())
a._listGiftViewAdapter:resetData(a.listData)
end
function getChargeData(a)
a.listData=a.proxy:getChargeData()
for b,c in ipairs(a.listData)do
local d=g.mainData_TM.timeMachineTraderShopData:getGiftInfoBuyNumByID(c["id"])
c.isGet=d>=c["charge_buy_times"]
c.backFun=function()a.Image_red:setVisible(g.mainData_TM.timeMachineTraderShopData:checkGiftRPFun())end
end
a:sortByGet(a.listData)
return a.listData
end
function sortByGet(a,b)
table.sort(b,function(a,b)
if a.isGet~=b.isGet then
if b.isGet then
return true
end
if a.isGet then
return false
end
end
if tonumber(a.sort)~=tonumber(b.sort)then
return tonumber(a.sort)<tonumber(b.sort)
end
end)
end
function _fundHighChange(a)
if g.mainData_TM.timeMachineTraderShopData.fund_high then
a.Button_buy:setVisible(false)
a.Image_activate:setVisible(true)
else
a.Image_activate:setVisible(false)
a.Button_buy:setVisible(true)
end
end
function initFundList(a,b)
a._listFundViewAdapter=ListViewWithBaseCellAdapter:new()
a._listFundViewAdapter:regUI(a.ListView_reward,ShopFundCell,95,0,1,95,0)
end
function initGiftList(a,b)
a._listGiftViewAdapter=ListViewWithBaseCellAdapter:new()
a._listGiftViewAdapter:regUI(a.ListView_gift,ShopGiftCell,120,5,1,120,0)
end
function createHeadEvent(a)
local b={}
b["Button_exit"]=function()a:close()end
b["Button_introduction"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,1)end
b["Button_buy"]=function()g.moduleManager.open(g.panelNameConst_TM.traderShopBuyTipsPanel)end
return b
end
function createTabSound(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_introduction"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_buy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst_TM.traderShopPanel end end)
_R("game/game_TM/modules_TM/traderShop/TraderShopProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData_TM.timeMachineTraderShopData}end
_BT(_M,"getFundData",5638,"getChargeData",5635)
function getFundLevel(a)a.fundLv=0 for b,c in ipairs(a:getFundData())do if c.exp<=g.mainData_TM.timeMachineTraderShopData.fund_exp then a.fundLv=c.level end end return a.fundLv end
function recvFundReward(a,b,c)local d=function(d,e)a:onRecvFundReward(d,e,b,c)end g.network:sendMsg(g.netConst_TM.CS_TIME_MACHINE_TRADER_RECVFUNDREWARD,d,{b})end
function onRecvFundReward(a,b,c,d,e)if b=="ok"then a:getCurFundRewardTab(d)g.mainData_TM.timeMachineTraderShopData:addFundInfoBuyNumByID(d)g.mainData_TM.timeMachineTraderShopData:checkRPFun()if e then e()end end end
function getCurFundRewardTab(a,b)local c={}local d=a:getFundData()[b]local e=g.mainData_TM.timeMachineTraderShopData:getFundInfoBuyNumByID(b)if g.mainData_TM.timeMachineTraderShopData.fund_high then if e.normal==false then c=g.util:mergeTable(c,d.reward1)end if e.high==false then c=g.util:mergeTable(c,d.reward2)end else if e.normal==false then c=g.util:mergeTable(c,d.reward1)end end g.rewardManager_TM:addRewardsByFixTb(c,false)if g.rewardListInfoManager_TM then pcall(function()g.rewardListInfoManager_TM:showInfo(c)end)else g.moduleManager.open(g.panelNameConst_TM.gainItemListInfoPanel,c)end end
function buyFreeGift(a,b,c)local d=function(d,e)a:onBuyFreeGift(d,e,b,c)end g.network:sendMsg(g.netConst_TM.CS_TIME_MACHINE_TRADER_BUYFREEGIFT,d,{b})end
function onBuyFreeGift(a,b,c,d,e)if b=="ok"then g.mainData_TM.timeMachineTraderShopData:addGiftInfoBuyNumByID(d,1)g.mainData_TM.timeMachineTraderShopData:checkRPFun()if e then e()end end end end)
_R("game/game_TM/modules_TM/traderShop/cell/TraderShopBuyTipsItem",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",223)
function setData(a,b,c)
super.setData(a,b,c)
if a._icon==nil then
a._icon=g.priceIconFactory_TM:createIconByTable(b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a._icon)
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:setData(b,c)
end
end end)
_R("game/game_TM/modules_TM/traderShop/cell/TraderShopFundCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ShopFundItem=_RT"traderShop.cell.TraderShopFundItem"
ShopProxy=_RT"traderShop.TraderShopProxy"
_B(_M,"ctor",2414)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_timeMachine_shopRewardCell")
a:addChild(a.panel)
a.ListView_reward=a.panel:getUIByName("ListView_reward")
a.ListView_reward1=a.panel:getUIByName("ListView_reward1")
a.Panel_buyTouch=a.panel:getUIByName("Panel_buyTouch")
a.Panel_freeTouch=a.panel:getUIByName("Panel_freeTouch")
a.Image_light=a.panel:getUIByName("Image_light")
a.Label_lv=a.panel:getUIByName("Label_lv")
a.Label_35=a.panel:getUIByName("Label_35")
a.Image_notUnlock=a.panel:getUIByName("Image_notUnlock")
a.Image_unlocked=a.panel:getUIByName("Image_unlocked")
a.Image_notUnlock1=a.panel:getUIByName("Image_notUnlock1")
a.Image_unlocked1=a.panel:getUIByName("Image_unlocked1")
a.Panel_lock=a.panel:getUIByName("Panel_lock")
a.Image_lvBg_light=a.panel:getUIByName("Image_lvBg_light")
a.panel:addEvent(a:createHeadEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._listFundViewAdapter=ListViewWithBaseCellAdapter:new()
a._listFundViewAdapter:regUI(a.ListView_reward,ShopFundItem,70,5,1,70,0)
a._listFundViewAdapter1=ListViewWithBaseCellAdapter:new()
a._listFundViewAdapter1:regUI(a.ListView_reward1,ShopFundItem,70,5,1,70,0)
end
function createHeadEvent(a)
local b={}
b["Panel_freeTouch"]=function()a:onFreeTouch()end
b["Panel_buyTouch"]=function()a:onBuyTouch()end
return b
end
_B(_M,"onFreeTouch",5505,"onBuyTouch",5505)
function createTabSound(a)
local b={}
b["Panel_buyTouch"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_freeTouch"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function resetData(a)
a.fundInfo=g.mainData_TM.timeMachineTraderShopData:getFundInfoBuyNumByID(tostring(a.data["id"]))
a.Panel_freeTouch:setVisible(not a.fundInfo["normal"])
if g.mainData_TM.timeMachineTraderShopData.fund_high then
a.Panel_buyTouch:setVisible(not a.fundInfo["high"])
else
a.Panel_buyTouch:setVisible(false)
end
a:setListData()
end
function setData(a,b,c)
super.setData(a,b,c)
a.Image_light:setVisible(b["level"]<=a.proxy.fundLv)
a.Panel_lock:setVisible(b["level"]>a.proxy.fundLv)
a.Label_lv:setText(b["level"])
a.Label_35:setText(b["level"])
a.fundInfo=g.mainData_TM.timeMachineTraderShopData:getFundInfoBuyNumByID(tostring(b["id"]))
a.Image_unlocked1:setVisible(not g.mainData_TM.timeMachineTraderShopData.fund_high)
a.Image_unlocked:setVisible(b["level"]<=a.proxy.fundLv)
a.Image_lvBg_light:setVisible(b["level"]<=a.proxy.fundLv)
if b["level"]<=a.proxy.fundLv then
a.Panel_freeTouch:setVisible(not a.fundInfo["normal"])
if g.mainData_TM.timeMachineTraderShopData.fund_high then
a.Panel_buyTouch:setVisible(not a.fundInfo["high"])
else
a.Panel_buyTouch:setVisible(false)
end
else
a.Panel_freeTouch:setVisible(false)
a.Panel_buyTouch:setVisible(false)
end
a:setListData()
end
function setListData(a)
local b={}
local c={}
for d,e in ipairs(a.data["reward1"])do
b[d]={reward=e,isGet=a.fundInfo["normal"],isHigh=false,isLvOpen=a.data["level"]<=a.proxy.fundLv}
end
for f,g in ipairs(a.data["reward2"])do
c[f]={reward=g,isGet=a.fundInfo["high"],isHigh=true,isLvOpen=a.data["level"]<=a.proxy.fundLv}
end
a._listFundViewAdapter:resetData(b)
a._listFundViewAdapter1:resetData(c)
end
function dispose(a)
a.proxy=nil
a._listFundViewAdapter:dispose()
a._listFundViewAdapter1:dispose()
super.dispose(a)
end end)
_R("game/game_TM/modules_TM/traderShop/cell/TraderShopFundItem",function(...) module(...,_SU"BaseListViewCell",_PS)
ShopProxy=_RT"traderShop.TraderShopProxy"
_B(_M,"ctor",2414)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_timeMachine_shopFundItem")
a:addChild(a.panel)
a.Image_claimed=a.panel:getUIByName("Image_claimed")
a.Image_notUnlock=a.panel:getUIByName("Image_notUnlock")
a.Image_item=a.panel:getUIByName("Image_item")
end
function setData(a,b,c)
super.setData(a,b,c)
if b.isHigh then
a:setHighItem()
else
a:setNormalItem()
end
a:createIcon(b)
end
function createIcon(a,b)
if a._icon==nil then
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id="touxiangkuang_up"
c.path="MagicEffect/"
a.effectSprite=g.actionDisplayManager:getActionSprite(c)
a.effectSprite:playArmature("touxiangkuang_up")
a.effectSprite:playArmatureWithIndex(0)
a.effectSprite:play()
a.effectSprite:setScale(0.7)
a.effectSprite:setAnchorPoint(ccp(0.5,0.5))
a.effectSprite:setVisible(a.isEffect)
a._icon=g.priceIconFactory_TM:createIconByTable(b["reward"],g.priceTypeConst.TYPE_3,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.Image_item:addChild(a._icon)
a._icon:addNode(a.effectSprite)
if a._icon.setNumFontSize then
a._icon:setNumFontSize(18)
end
a.effectSprite:setPosition(ccp(a._icon:getSize().width/2,a._icon:getSize().height/2))
else
a.effectSprite:dispose()
a.effectSprite:removeFromParentAndCleanup(true)
a.effectSprite=nil
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b)
end
end
function setHighItem(a)
if g.mainData_TM.timeMachineTraderShopData.fund_high then
a.Image_claimed:setVisible(a.data.isGet==true)
a.Image_notUnlock:setVisible(false)
a.isEffect=not a.data.isGet and a.data.isLvOpen
else
a.Image_notUnlock:setVisible(true)
a.Image_claimed:setVisible(false)
a.isEffect=false
end
end
function setNormalItem(a)
a.Image_claimed:setVisible(a.data.isGet==true)
a.isEffect=not a.data.isGet and a.data.isLvOpen
end
_B(_M,"dispose",965) end)
_R("game/game_TM/modules_TM/traderShop/cell/TraderShopGiftCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ShopGiftItem=_RT"traderShop.cell.TraderShopGiftItem"
ShopProxy=_RT"traderShop.TraderShopProxy"
_B(_M,"ctor",2414)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_timeMachine_shopGiftCell")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
g.util.addLabelStroke(a.Label_cost,ccc3(0x5c,0x33,0x20))
a.panel:addEvent(a:createHeadEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_reward,ShopGiftItem,60,5,1,60,0)
end
function setData(a,b,c)
super.setData(a,b,c)
a.index=c
a.Label_desc:setText(b["charge_reward_des"])
a.buyNum=g.mainData_TM.timeMachineTraderShopData:getGiftInfoBuyNumByID(b["id"])
a.Label_num:setText(string.format("%s/%s",a.buyNum,b["charge_buy_times"]))
a:setBuyBtnState()
a._listViewAdapter:resetData(b["charge_reward_content"])
end
function setBuyBtnState(a)
if a.data["type"]==1 then
a.Label_cost:setText(lang("friend_5"))
else
a.Label_cost:setText(a.data["price"]..lang("ui_49"))
end
if a.buyNum>=a.data["charge_buy_times"]then
a.Image_soldOut:setVisible(true)
a.Button_buy:setVisible(false)
else
a.Button_buy:setVisible(true)
a.Image_soldOut:setVisible(false)
end
end
function createHeadEvent(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_TIME_MACHINE)then
g.alertSuspend:showAlert(lang("newYear_5"))
return
end
local b={}
b["Button_buy"]=function()
if a.data["type"]==1 and a.buyNum<a.data["charge_buy_times"]then
local b=function()
a:setData(a.data,a.index)
g.rewardManager_TM:addRewardsByFixTb(a.data["charge_reward_content"],false)
g.moduleManager.open(g.panelNameConst_TM.gainItemListInfoPanel,a.data["charge_reward_content"])
a.data:backFun()
end
a.proxy:buyFreeGift(a.data.id,b)
else
a:purchaseCallF()
end
end
return b
end
function purchaseCallF(a)
local b="04"
local c=a.data[g.SDKUtil.getPL()]
local d=23
local e=g.databaseManager.payReader:getRowById(c)
g.SDKUtil.pay(tostring(e.id),tostring(e.consume_money),b,e.title,e.currency_name,e.des,{d,a.data.id,c})
end
_B(_M,"createTabSound",1924) end)
_R("game/game_TM/modules_TM/traderShop/cell/TraderShopGiftItem",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",223)
function setData(a,b,c)
super.setData(a,b,c)
if a._icon==nil then
a._icon=g.priceIconFactory_TM:createIconByTable(b,g.priceTypeConst.TYPE_2,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a._icon)
if a._icon.setNumFontSize then
a._icon:setNumFontSize(18)
end
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:setData(b,c)
end
end end)
