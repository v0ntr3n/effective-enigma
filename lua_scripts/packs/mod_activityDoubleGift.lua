local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/activityDoubleGift/ActDoubleGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
ActDoubleGiftProxy=_RM"activityDoubleGift.ActDoubleGiftProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ActDoubleGiftCell1=_RM"activityDoubleGift.cell.ActDoubleGiftCell1"
_B(_M,"ctor",4958,"loadRes",2,"removeRes",2,"initData",2)
function addNoter(a)regNotification(g.noteConst.NOTE_DOUBLEGIFT_REFRESH,a.refreshUI,a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_DOUBLEGIFT_REFRESH,a)end
_B(_M,"upToTopLayer",2)
function createTabSound(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_9"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_score"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_exit"]=function()
a:close()
end
b["Button_9"]=function()
g.moduleManager.open(g.panelNameConst.introductionPanel,97)
end
b["Button_score"]=function()
g.moduleManager.open(g.panelNameConst.actDoubleGiftScorePanel)
end
return b
end
function getName(a)return g.panelNameConst.actDoubleGiftPanel end
_B(_M,"dataReady",2359)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_double_gift_main")
a:initWidgetVariables(a.layout)
a:addWidget(a.layout)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
a:initUI()
a:refreshUI()
end
function initUI(a)
a:initListView()
g.util.addLabelStrokeHex(a.Label_score,"910f00")
g.util.addLabelStrokeHex(a.Label_score2,"910f00")
g.util.addLabelStrokeHex(a.Label_score3,"910f00")
end
function initListView(a)
a.ListView_task=a.layout:getUIByName("ListView_quest")
a._listViewTaskAdapter=ListViewWithBaseCellAdapter:new()
a._listViewTaskAdapter:regUI(a.ListView_task,ActDoubleGiftCell1,277,5,1,448,0)
end
function refreshUI(a)
local b=a.proxy:getPayListData()
a._listViewTaskAdapter:resetData(b)
a.Label_score:setText(string.format(lang("translate_3339"),a.proxy:getTotalScore()))
end
_B(_M,"removeListView",2116)
function dispose(a)
a:removeNoter()
a:removeListView()
a:removeRes()
super.dispose(a)
end end)
_R("game/modules/activityDoubleGift/ActDoubleGiftProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.actDoubleGiftData}end
function getActStageForTime(a)
local b=g.timeManager:getServerTime()
local c=g.mainData.actDoubleGiftData:getWebDbData().endTime
return c-b
end
function getPayListData(a)return g.mainData.actDoubleGiftData.gift_data end
function getScoreListData(a)
local b=g.mainData.actDoubleGiftData.score_data
local c={}
for d=#b,1,-1 do
if b[d]:isGotten()then
table.insert(c,b[d])
else
table.insert(c,1,b[d])
end
end
return c
end
function getTotalScore(a)return g.mainData.actDoubleGiftData.total_score end
function getTotalPay(a)return g.mainData.actDoubleGiftData.total_pay end
function useVoucher(a,b)
if not g.mainData.actDoubleGiftData:isOpen()then
return
end
g.network:sendMsg(g.netConst.CS_DOUBLEGift_USRE_VOUCHER,function(a,b)
end,{b})
end
function sendScoreBuy(a,b)
g.network:sendMsg(g.netConst.CS_DOUBLEGift_SCORE_BUY,function(a,c)
g.mainData.actDoubleGiftData.total_score=g.mainData.actDoubleGiftData.total_score-b.score_price
b:setExChangeSt(true)
g.rewardManager:addRewardByFixSingleData(b.item_arr,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{b.item_arr})
sendNotification(g.noteConst.NOTE_DOUBLEGIFT_REFRESH)
end,
{b.index})
end end)
_R("game/modules/activityDoubleGift/ActDoubleGiftScorePanel",function(...) module(...,_SU"BasePanel",_PS)
ActDoubleGiftProxy=_RM"activityDoubleGift.ActDoubleGiftProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ActDoubleGiftCell2=_RM"activityDoubleGift.cell.ActDoubleGiftCell2"
_B(_M,"ctor",4958,"loadRes",2,"removeRes",2,"initData",2,"addNoter",2,"removeNoter",2,"upToTopLayer",2,"createTabSound",533,"createEventTable",533)
function getName(a)return g.panelNameConst.actDoubleGiftScorePanel end
_B(_M,"dataReady",2359)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_double_gift_cell2")
a:initWidgetVariables(a.layout)
a:addWidget(a.layout)
a:setOutSideClose(true,false)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
a:initTimer()
a:initListView()
a:refreshUI()
end
function initListView(a)
a.ListView_task=a.layout:getUIByName("ListView_show")
a._listViewTaskAdapter=ListViewWithBaseCellAdapter:new()
a._listViewTaskAdapter:regUI(a.ListView_task,ActDoubleGiftCell2,130,5,1,780,0)
end
function refreshUI(a)
local b=a.proxy:getScoreListData()
a._listViewTaskAdapter:resetData(b)
a.Label_charge:setText(string.format(lang("translate_3340"),g.mainData.actDoubleGiftData.total_pay))
end
_B(_M,"initTimer",6154)
function _lessTimerChangeFunc(a,b)
local c=lang("ui_1059")
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_DOUBLEGIFT)then
return c
end
return(c..g.timeUtil:getDayTimeStringBySecond(b))
end
_B(_M,"_lessTimerComplete",168,"removeTime",2120,"removeListView",2116,"dispose",3162) end)
_R("game/modules/activityDoubleGift/cell/ActDoubleGiftCell1",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActDoubleGiftProxy=_RM"activityDoubleGift.ActDoubleGiftProxy"
_B(_M,"ctor",2352)
function getProxy(a)return ActDoubleGiftProxy:ins()end
function createEventTable(a)
local b={}
b["Button_buy1"]=function()
a:purchaseCallF()
end
b["Button_buy2"]=function()
if not a.data:getBuySt()then
g.alertSuspend:showAlert(lang("translate_3335"))
return
end
if a.proxy:getTotalScore()<a.data.score_price then
g.alertSuspend:showAlert(lang("translate_1013"))
return
end
if not g.mainData.actDoubleGiftData:isOpen()then
return
end
a.proxy:sendScoreBuy(a.data)
end
return b
end
function createTabSound(a)
local b={}
b["Button_buy1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_buy2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_double_gift_cell1")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b)
super.setData(a,b)
a.data=b
a.Panel_item:removeAllChildren()
a._icon=g.priceIconFactory:createIconByTable(a.data.item_arr,g.priceTypeConst.TYPE_8,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
local c=a.Panel_item:getContentSize()
a._icon:setAnchorPoint(ccp(0.5,0.5))
a._icon:setPosition(ccp(c.width/2,c.height/2))
a.Panel_item:addChild(a._icon)
local d=g.priceIconFactory:getNameByTable(a.data.item_arr)
local e=g.priceIconFactory:getPriceQualityByTypeAndID(a.data.item_arr[1],a.data.item_arr[2])
local f=ccc3(g.qualityColourConst.getColourByQualityId(e))
a.Label_aid:setText(d)
a.Label_aid:setColor(f)
g.util.addLabelStrokeHex(a.Label_aid,"5c3320")
g.util.addLabelStrokeHex(a.Label_buy1,"5c3320")
g.util.addLabelStrokeHex(a.Label_buy2,"5c3320")
if b:getBuySt()then
a.Label_buy1:setText(lang("ui_4722"))
a.Button_buy1:setTouchEnabled(false)
g.util:shader(a.Button_buy1,1)
g.util:shader(a.Button_buy2,0)
else
a.Label_buy1:setText(string.format(lang("translate_3336"),b.button_name))
a.Button_buy1:setTouchEnabled(true)
g.util:shader(a.Button_buy1,0)
g.util:shader(a.Button_buy2,1)
end
if not b:getExChangeSt()then
a.Label_buy2:setText(string.format(lang("translate_3337"),b.score_price))
end
a.Button_buy1:setVisible(not b:getExChangeSt())
a.Button_buy2:setVisible(not b:getExChangeSt())
a.Image_got:setVisible(b:getExChangeSt())
end
function purchaseCallF(a)
if not g.mainData.actDoubleGiftData:isOpen()then
return
end
if false then
ConsoleProxy=require("game.modules.console.ConsoleProxy")
local b=string.format("doubleGiftBuy %s",a.data.index)
ConsoleProxy:ins():sendCommand(b)
else
local c="04"
local d=a.data.pay_id
local e=5
local f=g.databaseManager.payReader:getRowById(d)
if g.mainData.bagData:getNumByTempId(f.moneytransferticket)>0 or g.mainData.bagData:getNumByTempId(f.moneytransferticket2)>0 then
return a.proxy:useVoucher(a.data.index)
end
g.SDKUtil.pay(tostring(f.id),tostring(f.consume_money),c,f.title,f.currency_name,f.des,{e,a.data.index,d})
end
end
_B(_M,"dispose",224) end)
_R("game/modules/activityDoubleGift/cell/ActDoubleGiftCell2",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActDoubleGiftProxy=_RM"activityDoubleGift.ActDoubleGiftProxy"
_B(_M,"ctor",2352)
function getProxy(a)return ActDoubleGiftProxy:ins()end
_B(_M,"createEventTable",533,"createTabSound",533)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_double_gift_cell3")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b)
super.setData(a,b)
a.data=b
a.Label_name:setText(string.format(lang("translate_3338"),a.data.charge_num))
local c=a.proxy:getTotalPay()
if c>=a.data.charge_num then
a.Label_num:setText(string.format("%s/%s",a.data.charge_num,a.data.charge_num))
else
a.Label_num:setText(string.format("%s/%s",c,a.data.charge_num))
end
a.Label_num_score:setText(string.format(lang("translate_462"),a.data.score))
a.Button_got:setVisible(c>=a.data.charge_num)
a.Label_not:setVisible(c<a.data.charge_num)
end
_B(_M,"dispose",224) end)
_R("game/modules/activityDoubleGift/struct/GiftDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",950)
function initData(a,b)
a.index=b.index
a.pay_id=b.pay_id
a.pay_price=b.pay_price
a.score_price=b.score_price
a.item_arr=b.item_arr
a.button_name=b.button_name
a._is_buy=b.is_buy
a._is_exchange=b.is_exchange
a.payDbItem=a:getPayConfigById(b.pay_id)
end
_B(_M,"getPayConfigById",1358,"getPayDbData",79)
function getBuySt(a)return a._is_buy end
function setBuySt(a,b)a._is_buy=b end
function getExChangeSt(a)return a._is_exchange end
function setExChangeSt(a,b)a._is_exchange=b end end)
_R("game/modules/activityDoubleGift/struct/ScoreDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",950)
function initData(a,b)
a.index=b.index
a.charge_num=b.charge_num
a.score=b.score
end
function isGotten(a)return g.mainData.actDoubleGiftData.total_pay>=a.charge_num end end)
