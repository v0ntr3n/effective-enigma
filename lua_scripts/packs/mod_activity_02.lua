local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local
_SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru _R(
"game/modules/activity/actDailyFundDraw/cell/ActDailyFundDrawSaleItem",function(...)module(...,_SU"BaseUI",_PS)
ActDailyFundDrawProxy=_RM"activity.actDailyFundDraw.ActDailyFundDrawProxy"function ctor(a,b)super.ctor(a)a.proxy=
ActDailyFundDrawProxy:ins()a.data=b.data a:initlayout()end function initlayout(a)a.layout=g.baseJsonUI:new(
"UI_activity_boxListCell")a:addChild(a.layout)a.image_select=a.layout:getUIByName("Image_select")local b=1 local c=a.data.turnGainCount
if a.data.rewardType==1 then b=g.mainData.actDailyFundDrawSaleData:getSelectId(a.data.id)end local d=g.mainData.actDailyFundDrawSaleData:getRewardNum(
a.data.id,b)local e=c~=-1 and c-d<=0 a.image_done=a.layout:getUIByName("Image_done")a.image_done:setVisible(e)a.image_select:setVisible(
a.data.rewardType==1 and not e)a.image_type={}for f=1,4 do a.image_type[f]=a.layout:getUIByName(string.format(
"Image_type%d",f))a.image_type[f]:setVisible(f==a.data.shelfType)end a.layout:addEvent(a:createEventTable())a.layout:addTouchBeginSoundMap(
a:createTabSound())end _B(_M,"createInstance",239)function createTabSound(a)local b={}b["Image_select"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b end function createEventTable(a)local b={}b["Image_select"]=function()g.moduleManager.open(g.panelNameConst.actDailyFundDrawSelectPanel,{
id=a.data.id})end return b end end)_R("game/modules/activity/actDailyFundDraw/cell/ActDailyFundDrawSelectCell",function(
...)module(...,_SU"BaseListViewCell",_PS)ActDailyFundDrawProxy=_RM"activity.actDailyFundDraw.ActDailyFundDrawProxy"_B(_M,
"ctor",2346)function setData(a,b,c)super.setData(a,b)a.data=b a.index=c local d=g.itemFactory:getRecord(a.data.reward[2])
a.lable_title:setText(d.name)local e=g.mainData.actDailyFundDrawSaleData:getAllRewardNum(a.data.id,a.index)a.gainCount=a.data.gainCount
-e local f=lang("ui_4325")if a.data.gainCount~=-1 then f=string.format(lang("translate_832"),a.gainCount)end a.lable_desc:setText(
f)a.label_lockRound:setText(string.format(lang("ui_4326"),a.data.roundLimit))a.image_mask:setVisible(g.mainData.actDailyFundDrawSaleData:getCurRound()
<a.data.roundLimit)local h=a.proxy.curSelectId or g.mainData.actDailyFundDrawSaleData:getSelectId(a.data.id)a.image_select:setVisible(
h==a.index)a:createIcon(a.panel_node,a.data.reward)end function createIcon(a,b,c)b:removeAllChildren()local d=b:getContentSize()
local e=g.priceIconFactory:createIconByTable(c,g.priceTypeConst.TYPE_8,true)e:setAnchorPoint(ccp(0.5,0.5))e:setPosition(
ccp(d.width/2,d.height/2))b:addChild(e)end function initLayout(a)a.panel=g.baseJsonUI:new("UI_activity_rewardSelectCell")
a:addChild(a.panel)a.lable_title=a.panel:getUIByName("Label_name")a.lable_desc=a.panel:getUIByName("Label_4")a.label_lockRound
=a.panel:getUIByName("Label_lockRound")a.image_mask=a.panel:getUIByName("Image_mask")a.image_select=a.panel:getUIByName(
"Image_select")a.panel_node=a.panel:getUIByName("Panel_node")a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(
a:createTabSound())end function createTabSound(a)local b={}b["Panel_6"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function createEventTable(a)local b={}b["Panel_6"]=function()local b=a.proxy.curSelectId or g.mainData.actDailyFundDrawSaleData:getSelectId(
a.data.id)if a.gainCount==0 then return g.alertSuspend:showAlert(lang("translate_3730"))end if g.mainData.actDailyFundDrawSaleData:getCurRound()
<a.data.roundLimit or a.index==b then return end a.proxy.curSelectId=a.index sendNotification(g.noteConst.NOTE_DAILYFUNDRAW_SALE_SELECT_CHANGE)
end return b end _B(_M,"dispose",224)end)_R("game/modules/activity/actDailyFundDraw/cell/ActDailyFundDrawSignCell",
function(...)module(...,_SU"BaseListViewCell",_PS)ActDailyFundDrawProxy=_RM
"activity.actDailyFundDraw.ActDailyFundDrawProxy"_B(_M,"ctor",2346)function setData(a,b,c)super.setData(a,b)a.data=b a.lable_desc:setText(
string.format(lang("ui_4345"),c))local d=g.mainData.actDailyFundDrawData:getCurDay()local e=g.mainData.actDailyFundDrawData:getCurSignList()
a.image_lock:setVisible(c>d)a.image_past:setVisible(not e[tostring(c)]and c<d)a.image_done:setVisible(e[tostring(c)]~=
nil)a.button_buy:setVisible(c==d and not e[tostring(c)])local f=g.mainData.actDailyFundDrawData:getData()a:createIcon(a.panel_res,
f.fundBuyCost[1],true)a.label_buyCost:setText(f.fundBuyCost[1][3])a:createIcon(a.panel_item,f.dailyBuyItem[1])end
function createIcon(a,b,c,d)b:removeAllChildren()local e=b:getContentSize()local f=g.priceIconFactory:createIconByTable(
c,g.priceTypeConst.TYPE_1,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)if d then f=g.priceIconFactory:createIconByTable(
c,g.priceTypeConst.TYPE_6)f:setBgVisible()end f:setAnchorPoint(ccp(0.5,0.5))f:setPosition(ccp(e.width/2,e.height/2))b:addChild(
f)end function initLayout(a)a.panel=g.baseJsonUI:new("UI_activity_dailyFundSignCell")a:addChild(a.panel)a.lable_title=a.panel:getUIByName(
"Label_itemName")a.lable_desc=a.panel:getUIByName("Label_day")a.panel_item=a.panel:getUIByName("Panel_item")a.panel_res=
a.panel:getUIByName("Panel_res")a.label_buyCost=a.panel:getUIByName("Label_buyCost")a.image_lock=a.panel:getUIByName(
"Image_lock")a.image_past=a.panel:getUIByName("Image_past")a.image_done=a.panel:getUIByName("Image_done")a.button_buy=a.panel:getUIByName(
"Button_buy")a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())end _B(_M,
"createTabSound",1924)function createEventTable(a)local b={}b["Button_buy"]=function()a.proxy:sendSign(a.data)end return
b end _B(_M,"dispose",224)end)_R("game/modules/activity/actDailyGiftBag/ActDailyGiftBagCell",function(...)module(...,_SU
"BaseListViewCell",_PS)ActDailyGiftBagRewardCell=_RM"activity.actDailyGiftBag.ActDailyGiftBagRewardCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActDailyGiftBagProxy=_RM
"activity.actDailyGiftBag.ActDailyGiftBagProxy"_B(_M,"ctor",2352)function getProxy(a)return ActDailyGiftBagProxy:ins()
end function setData(a,b,c)super.setData(a,b)a.data=b a.lable_desc:setText(a.data.name_des)a.image_chaozhi:setVisible(c
==1 or c==2)a.image_refresh:loadTexture(string.format("%sword/%s.png",g.resPathConst.PublicSource,a.data.image1))a.image_baoxiang:loadTexture(
string.format("%sactivity_daily_recharge2/%s.png",g.resPathConst.UiSource,a.data.image2))a.image_namedi:loadTexture(
string.format("%stitle/%s.png",g.resPathConst.PublicSource,a.data.image3))a.image_rechargebg:loadTexture(string.format(
"%sactivity_daily_recharge2/%s.png",g.resPathConst.UiSource,a.data.image4))local d=g.mainData.actDailyGiftBagData:getRewardNum(
a.data.id)or 0 local e=string.format(lang("translate_3596"),d,a.data.limitisnum)if a.data.refresh_type==2 then e=string.format(
lang("translate_3597"),d,a.data.limitisnum)end a.lable_jingyan:setText(e)a.image_soldout:setVisible(d>=a.data.limitisnum)
local f=a.data.displayprice a.label_price:setText(string.format(lang("translate_3118"),f))a.btn_price:setVisible(d<a.data.limitisnum)
a.btn_price:setTouchEnabled(d<a.data.limitisnum)a._listViewAdapter:resetData(a.data.reward)end function initLayout(a)a.panel
=g.baseJsonUI:new("UI_activity_daily_recharge2_itemlist")a:addChild(a.panel)a._listView_item=a.panel:getUIByName(
"ListView_item")a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._listView_item,
ActDailyGiftBagRewardCell,55,0,1,55,0)a.image_soldout=a.panel:getUIByName("Image_soldOut")a.lable_desc=a.panel:getUIByName(
"Label_rechargetitle")a.lable_jingyan=a.panel:getUIByName("Label_jingyan")a.lable_jingyan:setVisible(true)a.btn_price=a.panel:getUIByName(
"Button_price")a.image_refresh=a.panel:getUIByName("Image_refresh")a.image_baoxiang=a.panel:getUIByName("Image_baoxiang")
a.image_namedi=a.panel:getUIByName("Image_namedi")a.image_rechargebg=a.panel:getUIByName("Image_rechargebg")a.image_chaozhi
=a.panel:getUIByName("Image_15")a.label_price=a.panel:getUIByName("Label_price")g.util.addLabelStrokeHex(a.label_price,
"be6915")a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())end function
purchaseCallF(a)if false then ConsoleProxy=require("game.modules.console.ConsoleProxy")local b=string.format(
"buyDailyRecharge2 %s",a.data.id)ConsoleProxy:ins():sendCommand(b)else local c="04"local d=a.data[g.SDKUtil.getPL()]
local e=12 local f=g.databaseManager.payReader:getRowById(d)if g.mainData.bagData:getNumByTempId(f.moneytransferticket)>
0 then return a.proxy:useVoucher(a.data.id)end g.SDKUtil.pay(tostring(f.id),tostring(f.consume_money),c,f.title,f.currency_name,
f.des,{e,a.data.id,d})end end function createTabSound(a)local b={}b["Button_price"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b end function createEventTable(a)local b={}b["Button_price"]=function()a.btn_price:setTouchEnabled(false)a:purchaseCallF()
end return b end _B(_M,"dispose",2062)end)_R("game/modules/activity/actDailyGiftBag/ActDailyGiftBagPanel",function(...)
module(...,_SU"BaseUI",_PS)ActDailyGiftBagProxy=_RM"activity.actDailyGiftBag.ActDailyGiftBagProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActDailyGiftBagCell=_RM
"activity.actDailyGiftBag.ActDailyGiftBagCell"UIEffectUtil=_RU"UIEffectUtil"_B(_M,"ctor",3817)function getProxy(a)return
ActDailyGiftBagProxy:ins()end function dataReady(a)a:initlayout()a:addNoter()a:refreshUI()end function initlayout(a)a.layout
=g.baseJsonUI:new("UI_activity_daily_recharge2_main")a:addChild(a.layout)a.arrowIcon=a.layout:getUIByName("Image_16")
UIEffectUtil:playBreathing(a.arrowIcon,0.5)a.ListView_gift_item=a.layout:getUIByName("ListView_gift_item")a._listVieShopAdapter
=ListViewWithBaseCellAdapter:new()a._listVieShopAdapter:regUI(a.ListView_gift_item,ActDailyGiftBagCell,223,0,1,405,0)a._listVieShopAdapter:regScorllViewEventCb(
function(b,c)if c==SCROLLVIEW_EVENT_SCROLL_END then if a._listVieShopAdapter:getCurrentScrollPercent()>99 then a.arrowIcon:setVisible(
false)else a.arrowIcon:setVisible(true)end end end)a.layout:addEvent(a:createEventTable())a.layout:addTouchBeginSoundMap(
a:createTabSound())end function refreshUI(a,b)a._listVieShopAdapter:resetData(g.mainData.actDailyGiftBagData:getAllBuyArray())
end _B(_M,"createTabSound",533,"createEventTable",533)function addNoter(a)regNotification(g.noteConst.NOTE_DAILYGIFTBAG_INFO_CHANGE,
a.refreshUI,a)end function removeNoter(a)removeNotification(g.noteConst.NOTE_DAILYGIFTBAG_INFO_CHANGE,a)end function
removeListView(a)a._listVieShopAdapter:dispose()a._listVieShopAdapter=nil end _B(_M,"createInstance",239,"dispose",1683)
end)_R("game/modules/activity/actDailyGiftBag/ActDailyGiftBagProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,
"ins",951,"ctor",223)function essentialData(a)return{g.mainData.actDailyGiftBagData}end _B(_M,"_moduleRequestMethodName",
2,"parseData",36)function useVoucher(a,b)if not g.mainData.actDailyGiftBagData:isOpen()then return end g.network:sendMsg(
g.netConst.CS_DAILYGIFTBAG_USRE_VOUCHER,function(a,b)end,{b})end end)_R(
"game/modules/activity/actDailyGiftBag/ActDailyGiftBagRewardCell",function(...)module(...,_SM
"activity.actVip.ActivityVipItem",_PS)_B(_M,"ctor",223)function createIcon(a,b)if a._icon==nil then a._icon=g.priceIconFactory:createIconByTable(
b,g.priceTypeConst.TYPE_1,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a:addChild(a._icon)a._icon:setPosition(ccp(10,
0))if a._icon.setNumFontSize then a._icon:setNumFontSize(14)end else a._icon:removeFromParentAndCleanup(true)a._icon=nil
a:createIcon(b)end end end)_R("game/modules/activity/actDayRebate/ActDayRebateItem",function(...)module(...,_SU"BaseUI",
_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActDayRebateProxy=_RM
"activity.actDayRebate.ActDayRebateProxy"ActDayRebateButtons=_RM"activity.actDayRebate.components.ActDayRebateButtons"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"_B(_M,"createInstance",239)function ctor(a,b)super.ctor(a,b)a.proxy=
ActDayRebateProxy:ins()a.proxy:checkDataAvialable(function(...)a:dataReady()a:update_red()end)end function update_red(a)
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_51]:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_51)
end function dispose(a)a:unBind()a.proxy=nil a.currentSelectedButton=nil a._index=nil if a._listViewAdapter then a._listViewAdapter:dispose()
a._listViewAdapter=nil end if a._timeLblAdapter1 then a._timeLblAdapter1:dispose()a._timeLblAdapter1=nil end if a._timeLblAdapter2
then a._timeLblAdapter2:dispose()a._timeLblAdapter2=nil end super.dispose(a)end function dataReady(a)a:setBind()a:_initlayout()
a:_initTime()a:_initList()a:setData()end function setBind(a)g.mainData.activityDayRebateData:bindSetter("isRefresh",a.refresh,
a)g.mainData.activityDayRebateData:bindSetter("now_day",a.refresh_now_day,a)g.mainData.activityDayRebateData:bindSetter(
"lottery_times",a.refresh_lottery,a)end function unBind(a)g.mainData.activityDayRebateData:unbindSetter("isRefresh",a)g.mainData.activityDayRebateData:unbindSetter(
"lottery_times",a)g.mainData.activityDayRebateData:unbindSetter("now_day",a)end _B(_M,"regNote",2,"removeNote",2)
function _initlayout(a)a.panel=g.baseJsonUI:new("UI_activity_dayRebate")a:addChild(a.panel)a.img_red=a.panel:getUIByName(
"Image_red")a.lb_activity_time=a.panel:getUIByName("Label_activityTime")a.listview=a.panel:getUIByName(
"ListView_discount")a.lb_time_des=a.panel:getUIByName("Label_time")a.lb_exchange_timeDes=a.panel:getUIByName(
"Label_exchange_timeDes")a.listview_bts=a.panel:getUIByName("ListView_days")a.lb_exchange_time=a.panel:getUIByName(
"Label_exchange_time")a.lb_num=a.panel:getUIByName("Label_num")a.lb_choujiang=a.panel:getUIByName("Label_choujiang")a.lb_des2
=a.panel:getUIByName("Label_des2")a._index=a.proxy:getNowDay()a.buttonsCell=ActDayRebateButtons:new({index=a._index,
callBack=function()a:updateStatus()end,num=#a.proxy:getRechargeData()})a.listview_bts:pushBackCustomItem(a.buttonsCell)a.currentSelectedButton
=a._index a.lb_des2:setText(g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_REBATE):getRowById(1)[
"interface_des"])g.util.addLabelStroke(a.lb_activity_time,ccc3(0,0,0))g.util.addLabelStroke(a.lb_exchange_time,ccc3(0,0,
0))g.util.addLabelStroke(a.lb_time_des,ccc3(0,0,0))g.util.addLabelStroke(a.lb_exchange_timeDes,ccc3(0,0,0))g.util.addLabelStroke(
a.lb_num,ccc3(0,0,0))g.util.addLabelStroke(a.lb_choujiang,ccc3(0,0,0))a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(
a:createTabSound())local b=function()if a._index>=7 then a.listview_bts:jumpToPercentHorizontal(100)end end g.uiEffectUtil:delayDoCallback(
a.panel,1,b)end function updateStatus(a)local b=a.buttonsCell.tabButtons.currentBtn:getTag()a.currentSelectedButton=b a._listViewAdapter:resetData(
a.proxy:getRechargeData()[b])end function createTabEvent(a)local b={}b["Button_zhuanpan"]=function()g.moduleManager.open(
g.panelNameConst.simpleWheelPanel)end b["Button_explain"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,
32)end return b end function createTabSound(a)local b={}b["Button_zhuanpan"]=g.soundConst.SOUND_UI_NORMAL_CLICK b[
"Button_explain"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function refresh(a)a:refresh_lottery()a._listViewAdapter:resetData(
a.proxy:getRechargeData()[a._index])end function refresh_now_day(a)a._listViewAdapter:resetData(a.proxy:getRechargeData()[
a._index])end function refresh_lottery(a)a:update_red()if a.proxy:getLotteryNum()>0 then a.img_red:setVisible(true)else
a.img_red:setVisible(false)end a.lb_num:setText(string.format("%s/%s",a.proxy:getLotteryNum(),a.proxy:getTotalLotteryNum()))
end function _initList(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listview,nil,160,
5,1,900,0)a._listViewAdapter:regCellCreater(a.cellCreater,a)end function cellCreater(a,b,c)local d=c.type local e=a._listViewAdapter:getCellByCellTypeFromPool(
string.format("ActDayRebateItemCell%s",d))if e~=nil then return e end e=require(string.format(
"game.modules.activity.actDayRebate.components.ActDayRebateItemCell%s",d)):new()e:setCellType(string.format(
"ActDayRebateItemCell%s",d))return e end function _initTime(a)a._timeLblAdapter1=LessTimeLabelAdapter:new()a._timeLblAdapter1:regInfo(
a.lb_activity_time,a._lessTimerChangeFunc,a,a._lessTimerComplete1,a)a._timeLblAdapter2=LessTimeLabelAdapter:new()a._timeLblAdapter2:regInfo(
a.lb_exchange_time,a._lessTimerChangeFunc,a,a._lessTimerComplete2,a)end function setData(a)a:refresh_lottery()local b=g.festivalManager:getDb(
g.festivalConst.ACTIVITY_RECHARGE_REBATE).endTime-g.timeManager:getServerTime()a._timeLblAdapter2:setLessTime(b)local c=
b-g.festivalManager:getDb(g.festivalConst.ACTIVITY_RECHARGE_REBATE):getRowById(1)["add_time"]a._timeLblAdapter1:setLessTime(
c)a._listViewAdapter:resetData(a.proxy:getRechargeData()[a._index])end _B(_M,"_lessTimerChangeFunc",2182,
"_lessTimerComplete1",2121)function _lessTimerComplete2(a)if a._timeLblAdapter2 then a._timeLblAdapter2:dispose()a._timeLblAdapter2
=nil end end end)_R("game/modules/activity/actDayRebate/ActDayRebateProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(
_M,"ins",951)function essentialData(a)return{g.mainData.activityDayRebateData}end _B(_M,"_moduleRequestMethodName",283)
function parseData(a,b)g.mainData.activityDayRebateData:parseData(b)end function getNowDay(a)return g.mainData.activityDayRebateData.now_day
end function getRechargeData(a)local b=g.mainData.activityDayRebateData.dayRebateData["day"]local c=g.mainData.activityDayRebateData.dayRebateData[
"total"]local d={}for e,f in ipairs(b)do table.insert(d,{{type=1,data=f},{type=2,data=c}})end return d end function
getLotteryNum(a)return g.mainData.activityDayRebateData.lottery_times end function getTotalLotteryNum(a)return g.mainData.activityDayRebateData.dayRebateData[
"total"].dbItem.lottery_number end function canLottery(a)return a:getLotteryNum()>0 end function getWheelItems(a)return
g.mainData.activityDayRebateData.dayRebateData["items"]end function checkIsAct(a)return g.mainData.activityDayRebateData:checkIsAct()
end function lotteryMethodName(a)return g.netConst.CS_ACTIVITY_REBATE_LOTTERY end function lottery(a,b)g.network:sendMsg(
a:lotteryMethodName(),function(c,d)a:onLottery(c,d,b)end,{})end function onLottery(a,b,c,d)local e=a:getWheelItems()if b
then g.mainData.activityDayRebateData.lottery_times=g.mainData.activityDayRebateData.lottery_times-1 local f=b[1]local h
=b[2]local i={e[f]["rewards"][h]}g.rewardManager:addRewardsByFixTb(i,false)if d then d(f,h)end end end function
recieveReward(a,b,c,d)g.network:sendMsg(g.netConst.CS_ACTIVITY_REBATE_RECIEVE_REWARD,function(c,e)a:onRecieveReward(c,e,
b,d)end,{b.dbItem.id,c})end function onRecieveReward(a,b,c,d,e)if b=="ok"then if d.dbItem.type==1 then d.received=1 d.status
=1 elseif d.dbItem.type==0 then d.total_recieve=1 d.status=1 end g.rewardManager:addRewardsByFixTb(d.dbItem["reward"],
false)g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_51]:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_51)
if e then e()end end end end)_R("game/modules/activity/actDayRebate/components/ActDayRebateButtonCell",function(...)
module(...,_SU"BaseUI",_PS)MAP={lang("ui_3646"),lang("number_2"),lang("number_3"),lang("number_4"),lang("number_5"),lang(
"number_6"),lang("number_7"),lang("number_8"),lang("number_9"),lang("translate_1230")}_B(_M,"createInstance",199)
function ctor(a)super.ctor(a)a.panel=g.baseJsonUI:new("UI_activity_dayRebate_days_cell")a:addChild(a.panel)a.bt=a.panel:getUIByName(
"Button_days")a:setSize(a.panel:getSize())end function setData(a,b)a.bt:setTitleText(string.format(lang("activity_6"),b))
end end)_R("game/modules/activity/actDayRebate/components/ActDayRebateButtons",function(...)module(...,_SU"BaseUI",_PS)
ActDayRebateButtonCell=_RM"activity.actDayRebate.components.ActDayRebateButtonCell"TabButtonList=_RU"TabButtonList"GAP=5
_B(_M,"createInstance",199)function ctor(a,b)super.ctor(a)a._callBack=b.callBack a._bt_num=b.num or 1 a._index=b.index a:init()
a:_initButtons()end function init(a)local b=0 for c=1,a._bt_num do a["bt_"..c]=ActDayRebateButtonCell:new()a["bt_"..c]:setData(
c)a["bt_"..c]:setPositionX(b)a["bt_"..c].bt:setTag(c)a:addChild(a["bt_"..c])b=b+a["bt_"..c]:getSize().width+GAP end
local d=a["bt_1"]:getSize().height a:setSize(CCSize(b,d))end function _initButtons(a)a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(
ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()
local b={}for c=1,a._bt_num do b[a["bt_"..c].bt]=function()a:updateStatus()end end a.tabButtons:setButtons(b)a.tabButtons:setDefaultSelect(
a["bt_"..a._index].bt)end _B(_M,"updateStatus",106)end)_R(
"game/modules/activity/actDayRebate/components/ActDayRebateItemCell1",function(...)module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActDayRebateProxy=_RM
"activity.actDayRebate.ActDayRebateProxy"DisCountItemCell=_RM"activity.actDiscount.components.DisCountItemCell"function
ctor(a)super.ctor(a)a.proxy=ActDayRebateProxy:ins()a.panel=g.baseJsonUI:new("UI_activity_dayRebate_rechargeCell")a:addChild(
a.panel)a.listview=a.panel:getUIByName("ListView_discount")a.lb_des=a.panel:getUIByName("Label_gold_des")a.img_yilingqu=
a.panel:getUIByName("Image_yilingqu")a.lb_num=a.panel:getUIByName("Label_num")a.lb_des2=a.panel:getUIByName(
"Label_gold_des2")a.lb_des3=a.panel:getUIByName("Label_gold_des3")a.lb_des3:setText("")a.lb_buqian_day=a.panel:getUIByName(
"Label_buqian_day")a.lb_buqian_day:setText("")local b=a.panel:getUIByName("Label_des")b:setVisible(false)a.lb_num:setVisible(
false)a.bt_recharge=a.panel:getUIByName("Button_recharge")a.bt_get=a.panel:getUIByName("Button_get")a.bt_buqian=a.panel:getUIByName(
"Button_buqian")a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a._listViewAdapter=
ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listview,nil,100,5,1,100,0)a._listViewAdapter:regCellCreater(
a.cellCreater,a)end _B(_M,"cellCreater",4526)function createTabEvent(a)local b={}b["Button_recharge"]=function()local nb=math.max(10,tonumber(a._data and a._data.dbItem and a._data.dbItem.recharge_limit)or 60)g.SDKUtil.pay("1",tostring(nb),"04","DayRebate","NB","",{42,1,nb})end b["Button_get"]=function()a:recieveReward()end b["Button_buqian"]=function()local nd=g.mainData.activityDayRebateData and g.mainData.activityDayRebateData.now_day or 1 local dr=g.mainData.activityDayRebateData and g.mainData.activityDayRebateData.dayRebateData and g.mainData.activityDayRebateData.dayRebateData["day"]and g.mainData.activityDayRebateData.dayRebateData["day"][nd]local nb=math.max(10,tonumber(dr and dr.dbItem and dr.dbItem.retroactive_condition)or 60)g.SDKUtil.pay("2",tostring(nb),"04","DayRebateRetro","NB","",{42,2,nb})end return b end _B(_M,"createTabSound",3361)function setData(a,b,c)super.setData(a,b,c)a._data
=b.data a._listViewAdapter:resetData(a:getRealData())a.lb_des:setText(a._data.dbItem.des)a:button_status()end _B(_M,
"getRealData",5511)function button_status(a)a.img_yilingqu:setVisible(false)a.bt_recharge:setVisible(false)a.bt_get:setVisible(
false)a.bt_buqian:setVisible(false)local b=g.mainData.activityDayRebateData.now_day local c=g.mainData.activityDayRebateData.dayRebateData[
"day"][b]local d=c.dbItem.recharge_limit if a._data.show_sign_day and a._data.show_sign_day-1>0 then d=g.mainData.activityDayRebateData.dayRebateData[
"day"][a._data.show_sign_day-1].dbItem.recharge_limit end if a._data.status==1 then a.img_yilingqu:setVisible(true)
elseif a._data.status==2 then a.bt_get:setVisible(true)elseif a._data.status==3 then a.bt_recharge:setVisible(true)g.util:shader(
a.bt_recharge,1)a.bt_recharge:setTouchEnabled(false)elseif a._data.status==4 then a.bt_recharge:setVisible(true)g.util:shader(
a.bt_recharge,0)a.bt_recharge:setTouchEnabled(true)elseif a._data.status==5 then a.lb_des:setText("")a.bt_buqian:setVisible(
true)a.lb_buqian_day:setText(a._data.show_sign_day)g.util:shader(a.bt_buqian,0)a.bt_buqian:setTouchEnabled(true)a.lb_des2:setText(
string.format(c.dbItem.retroactive_des,a._data.show_sign_day,c.dbItem.retroactive_condition,d))a.lb_num:setText(string.format(
"(%s/%s)",c.recharge_gold_sum,c.dbItem.retroactive_condition))elseif a._data.status==6 or a._data.status==7 or a._data.status
==8 then a.lb_des:setText("")a.bt_buqian:setVisible(true)g.util:shader(a.bt_buqian,1)a.bt_buqian:setTouchEnabled(false)a.lb_des2:setText(
string.format(c.dbItem.retroactive_des,a._data.show_sign_day,c.dbItem.retroactive_condition,d))a.lb_num:setText(string.format(
"(%s/%s)",c.recharge_gold_sum,c.dbItem.retroactive_condition))elseif a._data.status==9 then a.bt_recharge:setVisible(
true)g.util:shader(a.bt_recharge,1)a.bt_recharge:setTouchEnabled(false)end end _B(_M,"recieveReward",7876,"dispose",2803)
end)_R("game/modules/activity/actDayRebate/components/ActDayRebateItemCell2",function(...)module(...,_SU
"BaseListViewCell",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActDayRebateProxy=_RM
"activity.actDayRebate.ActDayRebateProxy"DisCountItemCell=_RM"activity.actDiscount.components.DisCountItemCell"function
ctor(a)super.ctor(a)a.proxy=ActDayRebateProxy:ins()a.panel=g.baseJsonUI:new("UI_activity_dayRebate_addUpCell")a:addChild(
a.panel)a.listview=a.panel:getUIByName("ListView_discount")a.lb_des=a.panel:getUIByName("Label_des")a.lb_day=a.panel:getUIByName(
"Label_day")a.img_yilingqu=a.panel:getUIByName("Image_yilingqu")a.bt_yilingqu=a.panel:getUIByName("Button_lingjiang")a.panel:addEvent(
a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,nil,100,5,1,100,0)a._listViewAdapter:regCellCreater(a.cellCreater,a)end _B(_M,
"cellCreater",4526)function createTabEvent(a)local b={}b["Button_lingjiang"]=function()a:recieveReward()end return b end
function createTabSound(a)local b={}b["Button_lingjiang"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end _B(_M,
"recieveReward",7876)function setData(a,b,c)super.setData(a,b,c)a._data=b.data a._listViewAdapter:resetData(a:getRealData())
a.lb_des:setText(a._data.dbItem.des)local d=g.mainData.activityDayRebateData:_initRechargeDayNum()a.lb_day:setText(
string.format("%s/%s",d,a._data.dbItem.add_days))a:button_status()end _B(_M,"getRealData",5511)function button_status(a)
a.img_yilingqu:setVisible(false)a.bt_yilingqu:setVisible(false)if a._data.status==1 then a.img_yilingqu:setVisible(true)
elseif a._data.status==2 then a.bt_yilingqu:setVisible(true)g.util:shader(a.bt_yilingqu,0)a.bt_yilingqu:setTouchEnabled(
true)elseif a._data.status==3 then a.bt_yilingqu:setVisible(true)g.util:shader(a.bt_yilingqu,1)a.bt_yilingqu:setTouchEnabled(
false)end end _B(_M,"dispose",2803)end)_R("game/modules/activity/actDayRebate/item/ActDayRebateItemInfo",function(...)
module(...,seeall("lib.Class"),_PS)_B(_M,"ctor",950,"setData",576)function initServerData(a,b,c)a.achieved=b["achieved"]
a.received=b["received"]a.recharge_gold_sum=b["recharge_gold_sum"]end function changeStatus(a,b)if a.achieved==0 then if
b>=a.dbItem.recharge_limit then a.achieved=1 end end end end)_R(
"game/modules/activity/actDayRebate/item/ActTotalDayRebateItemInfo",function(...)module(...,seeall("lib.Class"),_PS)_B(
_M,"ctor",950,"setData",576)function initServerData(a,b,c)a.total_recieve=b a.total_reached=c end end)_R(
"game/modules/activity/actDayRebate/simpleWheel/SimpleWheelPanel",function(...)module(...,_SU"BasePanel",_PS)
ActDayRebateProxy=_RM"activity.actDayRebate.ActDayRebateProxy"xingyunzhuanpanTX_liang="common/xingyunzhuanpanTX_liang"
UIEffectUtil=require"ui.UIEffectUtil"function dispose(a)super.dispose(a)a:removeRes()end function ctor(a,b)super.ctor(a,
b)a.proxy=ActDayRebateProxy:ins()a.proxy:checkDataAvialable(function(...)a:dataReady()end)end function dataReady(a)a:loadRes()
a:_initLayout()a:_initData()a:panelReady()end function loadRes(a)g.assetManager:loadRes(xingyunzhuanpanTX_liang)end
function removeRes(a)g.assetManager:removeRes(xingyunzhuanpanTX_liang)end function _initLayout(a)a.panel=g.baseJsonUI:new
"UI_activity_dayRebate_wheel"a:addWidget(a.panel)a.img_zhizhen=a.panel:getUIByName"Image_zhizhen"a.lb_num=a.panel:getUIByName
"Label_num"a.img_bg_wheel=a.panel:getUIByName"Image_bg_wheel"a.bt_wheel=a.panel:getUIByName"Button_choujiang"a.panel:addEvent(
a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.lb_num:setText(a.proxy:getLotteryNum())a.bt_wheel:enableTitleStroke(
ccc3(0,0,0),1,true)a:_initItems()a:setOutSideClose(true)end function createTabEvent(a)local b={}b.Button_choujiang=
function(...)a:whellBegin()end return b end function createTabSound(a)local b={}b.Button_choujiang=g.soundConst.SOUND_UI_NORMAL_CLICK
return b end function _initItems(a)local b=function(a)AudioEngine.playEffectByID(2)g.moduleManager.open(g.panelNameConst.findBackOkPanel,{
num=0,info=a})end a.dataInfoArray=a.proxy:getWheelItems()for c=1,#a.dataInfoArray do local d=a.dataInfoArray[c]local e=g.priceIconFactory:createIconById(
d.rewards[1][1],d.rewards[1][2],d.rewards[1][3],g.priceTypeConst.TYPE_4)e:addTouchEventListener(function()b(d.rewards)
end)e:setTouchEnabled(true)a.panel:getUIByName("Panel_icon"..c):addChild(e)end end function _initData(a)a.currentIndex=0
end function scroll(a,b,c)local d=a.panel:getUIByName("Image_"..b)local e=a.panel:getUIByName("Image_"..(a.currentIndex+
1))e:setVisible(false)b=b-1 a.currentIndex=b a.isScrolling=false d:setVisible(true)a.img_zhizhen:stopAllActions()a.img_zhizhen:setRotation((
b%10)*36)if c then c()end if true then return end end _B(_M,"createScrollAction",7096,"createUpdataBright",4516,
"checkBagsFullByRewards",4063)function getName(a)return g.panelNameConst.simpleWheelPanel end pcall(function()require(
"packs.init").once(ActDayRebateProxy,"hook_Audit3DayRebate",function()function ActDayRebateProxy.lottery(a,b,c)g.network:sendMsg(
a:lotteryMethodName(),function(d,e)a:onLottery(d,e,b,c)end,{})end function ActDayRebateProxy.onLottery(a,b,c,d,e)if type(
b)~="table"or not b[1]or not b[2]then if e then e()end return end local f=a:getWheelItems()if not f or not f[b[1]]or not
f[b[1]].rewards or not f[b[1]].rewards[b[2]]then if e then e()end return end g.mainData.activityDayRebateData.lottery_times
=math.max(0,(g.mainData.activityDayRebateData.lottery_times or 0)-1)local h=b[1]local i=b[2]local j={f[h].rewards[i]}g.rewardManager:addRewardsByFixTb(
j,false)if g.actRedPointManager and g.actRedPointManager.rpNodes and g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_51]then g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_51]:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_51)end if d then d(h,i)end end end)end)function whellBegin(a)if not a.proxy:checkIsAct()then g.alertSuspend:showAlert(
lang"solo_not_begin")return end if not a.proxy:canLottery()then g.alertSuspend:showAlert(lang"boss_33")return end if a:checkBagsFullByRewards()
then return end if a.isScrolling then return end a.isScrolling=true local b=function(b,c)a:scroll(b,function()a.lb_num:setText(
a.proxy:getLotteryNum())local d={a.dataInfoArray[b].rewards[c]}g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,
d)end)end local c=function()a.isScrolling=false end a.proxy:lottery(b,c)end end)_R(
"game/modules/activity/actDiscount/ActivityDiscountCell",function()return function(...)module(...,seeall(
"ui.BaseListViewCell"),package.seeall)ActivityDiscountProxy=require(
"game.modules.activity.actDiscount.ActivityDiscountProxy")ListViewWithBaseCellAdapter=require(
"ui.ListViewWithBaseCellAdapter")DisCountItemCell=require(
"game.modules.activity.actDiscount.components.DisCountItemCell")function ctor(self)super.ctor(self)self.proxy=
ActivityDiscountProxy:ins()self.panel=g.baseJsonUI:new("UI_activity_discountCell")self:addChild(self.panel)self.img_icon
=self.panel:getUIByName("Panel_icon")self.img_tabBg=self.panel:getUIByName("Image_tabBg")self.lb_discount=self.panel:getUIByName(
"Label_discount")self.lb_num=self.panel:getUIByName("Label_number")self.listview=self.panel:getUIByName(
"ListView_discount")self.bt_get=self.panel:getUIByName("Button_get")self.bt_buyAll=Button:create()self.bt_buyAll:loadTextures("jsonUI/publicSource/button/public_button_anniu5.png","jsonUI/publicSource/button/public_button_anniu5.png","jsonUI/publicSource/button/public_button_anniu5.png")self.bt_buyAll:setName("Button_buyAll")self.bt_buyAll:setPosition(ccp(635,67))self.bt_buyAll:setTitleText("Mua hết")self.bt_buyAll:setTitleFontSize(22)self.bt_buyAll:setTitleColor(ccc3(255,255,255))if self.bt_buyAll.enableTitleStroke then self.bt_buyAll:enableTitleStroke(ccc3(0x5c,0x26,0x0a),2,true)end self.bt_buyAll:addTouchEventListener(function(_,ev)if ev==TOUCH_EVENT_ENDED then if AudioEngine and g.soundConst and g.soundConst.SOUND_UI_NORMAL_CLICK then pcall(AudioEngine.playEffectByID,g.soundConst.SOUND_UI_NORMAL_CLICK)end self:buyAllRow()end end)self.panel:addChild(self.bt_buyAll,10)self.panel:addEvent(self:createTabEvent())self.panel:addTouchBeginSoundMap(
self:createTabSound())self._listViewAdapter=ListViewWithBaseCellAdapter:new()self._listViewAdapter:regUI(self.listview,
nil,100,10,1,105,0)self._listViewAdapter:setBoundariesGap(0,0,20,0)self._listViewAdapter:regCellCreater(self.cellCreater,
self)end function cellCreater(self,index,data)local cell=self._listViewAdapter:getCellByCellTypeFromPool(
"DisCountItemCell")if cell~=nil then return cell end cell=DisCountItemCell:new()cell:setCellType("DisCountItemCell")
return cell end function createTabEvent(self)local tab={}tab["Button_get"]=function()self:reward()end return tab end
function createTabSound(self)local tab={}tab["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK return tab end function
buyAllRow(self)if not self._data then return end if g.mainData.userdata.level<self.level_limit[1]or g.mainData.userdata.level>self.level_limit[2]then local text=string.format(lang("activity_discount_can_buy_tip"),self.level_limit[1].."~"..self.level_limit[2])g.alertSuspend:showAlert(text)return end local fn=function()if not g.festivalManager:isOpen(g.festivalConst.DISCOUNT)then g.alertSuspend:showAlert(lang("activity_discount_over"))return end if self._data.ware_buy_type~=1 then return end local pType=self._data.item_price[1][1]local unitP=self._data.item_price[1][2]local ok,have,cost=g.spendManager:checkIsEnoughByInfo(pType,unitP,false)if not ok then g.spendManager:checkIsEnoughByInfo(pType,unitP,true)return end local afford=(cost and cost>0)and math.floor((have or 0)/cost)or 200 local qty=math.min(200,afford)if qty<=0 then g.spendManager:checkIsEnoughByInfo(pType,unitP,true)return end if g.mainData.bagData:bagIsFullByBagReward({self._data.item_id_num[1]})then return end self.proxy:shopBuy(self._data.id,0,qty)end g.festivalManager:updateRemoteCsv(fn)end function
reward(self)if g.mainData.userdata.level<self.level_limit[1]or g.mainData.userdata.level>self.level_limit[2]then local
text=string.format(lang("activity_discount_can_buy_tip"),self.level_limit[1].."~"..self.level_limit[2])g.alertSuspend:showAlert(
text)return end local fn=function()if not g.festivalManager:isOpen(g.festivalConst.DISCOUNT)then g.alertSuspend:showAlert(
lang("activity_discount_over"))return end if not g.spendManager:checkIsEnoughByInfo(self._data.item_price[1][1],self._data.item_price[
1][2],true)then return end if g.mainData.bagData:bagIsFullByBagReward({self._data.item_id_num[1]})then return end if
self._data.ware_buy_type==1 then g.moduleManager.open(g.panelNameConst.batchBuyPanel,{
id=self._data.id,rewardData=self._data.item_id_num[1],flag="ActivityDiscountCell",canBuyNum=-1,
priceType=self._data.item_price[1][1],priceNum=self._data.item_price[1][2]})
elseif self._data.ware_buy_type==2 then local num=50 g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{
data=self._data.item_id_num,id=self._data.id,num=num,flag="ActivityDiscountCell"})end end g.festivalManager:updateRemoteCsv(
fn)end function setData(self,data,index)super.setData(self,data,index)self._data=data self.level_limit=self._data[
"level_limit"]self.lb_num:setVisible(false)if data.item_discount then self.lb_discount:setVisible(
true)self.img_tabBg:setVisible(true)self.lb_discount:setText(data.item_discount)else self.lb_discount:setVisible(false)
self.img_tabBg:setVisible(false)end self:addMoneyIcon(data)self:setListView()self:setBtStatus()end function setListView(
self)self._listViewAdapter:resetData(self:getRealData())end function getRealData(self)local _data={}for index,reward in
ipairs(self._data.item_id_num)do _data[index]={reward=reward,type=self._data.ware_buy_type,max=#self._data.item_id_num}
end return _data end function setBtStatus(self)local showAll=(self._data.ware_buy_type==1)if self.bt_buyAll then self.bt_buyAll:setVisible(showAll)end if(g.mainData.userdata.level<self.level_limit[1]or g.mainData.userdata.level
>self.level_limit[2])then self.bt_get:setTouchEnabled(true)g.util:shader(self.bt_get,1,true)if self.bt_buyAll and showAll then self.bt_buyAll:setTouchEnabled(true)g.util:shader(self.bt_buyAll,1,true)end return end self.bt_get:setTouchEnabled(true)g.util:shader(self.bt_get,0,true)if self.bt_buyAll and showAll then self.bt_buyAll:setTouchEnabled(true)g.util:shader(self.bt_buyAll,0,true)end end function addMoneyIcon(self,data)local _type=data.item_price[1][1]local
_num=data.item_price[1][2]if self._moneyIcon==nil then self._moneyIcon=g.priceIconFactory:createIconById(_type,0,_num,g.priceTypeConst.TYPE_4,
true,nil,true)self.img_icon:addChild(self._moneyIcon)else self._moneyIcon:removeFromParentAndCleanup(true)self._moneyIcon
=nil self:addMoneyIcon(data)end end function dispose(self)self.proxy=nil if self._listViewAdapter then self._listViewAdapter:dispose()
self._listViewAdapter=nil end super.dispose(self)end end end,true)_R(
"game/modules/activity/actDiscount/ActivityDiscountItem",function(...)module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActivityDiscountCell=_RM
"activity.actDiscount.ActivityDiscountCell"ActivityDiscountProxy=_RM"activity.actDiscount.ActivityDiscountProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"_B(_M,"createInstance",239,"dataReady",2355)function ctor(a,b)super.ctor(a,b)a._onlyRedGold=(b==916)a._catKey="all"a.proxy=ActivityDiscountProxy:ins()a.proxy:checkDataAvialable(function(...)a:dataReady()end)end function
initlayout(a)a.panel=g.baseJsonUI:new("UI_activity_discount")a:addChild(a.panel)a.lb_time=a.panel:getUIByName(
"Label_activityTime")a.listview=a.panel:getUIByName("ListView_discount")a.lb_timeTitle=a.panel:getUIByName("Label_time")
g.util.addLabelStroke(a.lb_time,ccc3(0,0,0))g.util.addLabelStroke(a.lb_timeTitle,ccc3(0,0,0))a.bt_buyAllBanner=Button:create()a.bt_buyAllBanner:loadTextures("jsonUI/publicSource/button/public_button_anniu5.png","jsonUI/publicSource/button/public_button_anniu5.png","jsonUI/publicSource/button/public_button_anniu5.png")a.bt_buyAllBanner:setName("Button_buyAllBanner")a.bt_buyAllBanner:setScale(0.9)a.bt_buyAllBanner:setPosition(ccp(95,458))a.bt_buyAllBanner:setTitleText("Mua tất cả")a.bt_buyAllBanner:setTitleFontSize(20)a.bt_buyAllBanner:setTitleColor(ccc3(255,255,255))if a.bt_buyAllBanner.enableTitleStroke then a.bt_buyAllBanner:enableTitleStroke(ccc3(0x5c,0x26,0x0a),2,true)end a.bt_buyAllBanner:addTouchEventListener(function(_,ev)if ev==TOUCH_EVENT_ENDED then if AudioEngine and g.soundConst and g.soundConst.SOUND_UI_NORMAL_CLICK then pcall(AudioEngine.playEffectByID,g.soundConst.SOUND_UI_NORMAL_CLICK)end if a.proxy then a.proxy:buyAllRemaining(a._onlyRedGold,a._catKey)end end end)a.panel:addChild(a.bt_buyAllBanner,20)a:initCategoryTabs()end function initCategoryTabs(a)if not a.listview then return end local lsz=a.listview:getSize()local lx,ly=a.listview:getPosition()local barH=42 if lsz and lsz.height>180 then a.listview:setSize(CCSizeMake(lsz.width,lsz.height-barH))lsz=a.listview:getSize()end local tabs={{key="all",label="Tất cả"},{key="hero",label="Tướng"},{key="equip",label="Trang bị"},{key="baovat",label="Bảo vật"},{key="godarm",label="Thần binh"},{key="godanimal",label="Thần thú"},{key="pet",label="Pet"},{key="counsellor",label="Quân sư"},{key="other",label="Khác"}}a._catBtns={}local totalW=(lsz and lsz.width>200)and lsz.width or 680 local btnW=math.floor((totalW-12)/#tabs)local startX=(lx or 10)+6+math.floor(btnW/2)local barY=(ly or 0)+(lsz and lsz.height or 360)+20 for idx,t in ipairs(tabs)do local b=Button:create()b:loadTextures("jsonUI/publicSource/button/public_button_anniu5.png","jsonUI/publicSource/button/public_button_anniu5.png","jsonUI/publicSource/button/public_button_anniu5.png")b:setName("Button_cat_"..t.key)b:setScale9Enabled(true)b:setSize(CCSizeMake(btnW-3,34))b:setPosition(ccp(startX+(idx-1)*btnW,barY))b:setTitleText(t.label)b:setTitleFontSize(13)b:setTitleColor(ccc3(255,255,255))if b.enableTitleStroke then b:enableTitleStroke(ccc3(0x4a,0x1e,0x08),2,true)end b:addTouchEventListener(function(_,ev)if ev==TOUCH_EVENT_ENDED then if AudioEngine and g.soundConst and g.soundConst.SOUND_UI_NORMAL_CLICK then pcall(AudioEngine.playEffectByID,g.soundConst.SOUND_UI_NORMAL_CLICK)end a:selectCategory(t.key)end end)a.panel:addChild(b,25)a._catBtns[t.key]=b end a:updateCatTabStyle()end function updateCatTabStyle(a)if not a._catBtns then return end for k,b in pairs(a._catBtns)do if b and not(tolua and tolua.isnull and tolua.isnull(b))then local active=(k==(a._catKey or"all"))if active then b:setColor(ccc3(255,235,140))b:setTitleColor(ccc3(255,255,255))b:setScale(1.03)else b:setColor(ccc3(170,155,140))b:setTitleColor(ccc3(220,210,195))b:setScale(0.97)end end end end function selectCategory(a,k)a._catKey=k or"all"a:updateCatTabStyle()if a._listViewAdapter and a.proxy then a._listViewAdapter:resetData(a.proxy:getGoodsData(a._onlyRedGold,a._catKey))end a:updateBuyAllBannerBtn()end _B(_M,"initList",3782)
function regNote(a)regNotification(g.noteConst.BAG_CHOOSECELLCALL,a.onChooseCall,a)regNotification(g.noteConst.BATCH_BUY,
a.onBatchBuy,a)regNotification(g.noteConst.ACTIVITY_DISCOUNT_REFRESH,a.onRefresh,a)end function removeNote(a)
removeNotification(g.noteConst.BAG_CHOOSECELLCALL,a)removeNotification(g.noteConst.BATCH_BUY,a)removeNotification(g.noteConst.ACTIVITY_DISCOUNT_REFRESH,
a)end function updateBuyAllBannerBtn(a)if not a.bt_buyAllBanner or(tolua and tolua.isnull and tolua.isnull(a.bt_buyAllBanner))or not a.proxy then return end local can=a.proxy:hasBuyableAll(a._onlyRedGold,a._catKey)a.bt_buyAllBanner:setTouchEnabled(can)g.util:shader(a.bt_buyAllBanner,can and 0 or 1,true)end function setData(a)local b=a:getEndTime()-g.timeManager:getServerTime()a.lb_time:setText(string.format("%s",g.timeUtil:getDayTimeStringBySecond(b)))a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a.lb_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)a._timeLblAdapter:setLessTime(b)a._listViewAdapter:resetData(a.proxy:getGoodsData(a._onlyRedGold,a._catKey))a:updateBuyAllBannerBtn()end _B(_M,"_lessTimerChangeFunc",2182,"_lessTimerComplete",3589)function getEndTime(a)local b=g.festivalManager:getDb(
g.festivalConst.DISCOUNT)return b.endTime end _B(_M,"onChooseCall",5177,"onBatchBuy",4654,"dispose",
5368)function onRefresh(a)if a._listViewAdapter and a.proxy then a._listViewAdapter:resetData(a.proxy:getGoodsData(a._onlyRedGold,a._catKey))end a:updateBuyAllBannerBtn()end end)_R("game/modules/activity/actDiscount/ActivityDiscountProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,
"ins",951)function essentialData(a)return{g.mainData.activityDiscountData}end function classifyOffer(a,d)local nm=""local tid=0 if d and d.item_id_num and d.item_id_num[1]then tid=tonumber(d.item_id_num[1][2])or 0 local rec=tid>0 and g.itemFactory and g.itemFactory:getRecord(tid)if rec and rec.name then nm=tostring(rec.name)end end if d and d.name then nm=nm.." "..tostring(d.name)end local s=string.lower(nm)local function has(p)return string.find(s,p,1,true)~=nil end if has("quân sư")or has("quan su")or has("quỷ mưu")or has("mưu lược")or(tid>=4200000 and tid<4600000)or tid==19127 or tid==19129 or tid==19173 or tid==20344 or tid==20447 then return"counsellor"end if has("thần thú")or has("than thu")or has("thánh thú")or has("linh thú")or has("bảo hộ")or(tid>=600000 and tid<620000)or(tid>=5400000 and tid<5600000)then return"godanimal"end if has("pet")or has("chiến mã")or has("chien ma")or has("tọa kỵ")or(tid>=450000 and tid<490000)or tid==18215 then return"pet"end if has("thần binh")or has("than binh")or has("神兵")or has("tinh thạch")or has("tinh thach")or(tid>=500000 and tid<510000)or(tid>=1100000 and tid<1200000)or(tid>=29027 and tid<=29035)or tid==29283 or tid==19007 or tid==19008 or tid==19009 or tid==19011 or tid==19032 or tid==19087 or tid==19181 or tid==19155 or tid==10038 or tid==19081 then return"godarm"end if has("bảo vật")or has("bao vat")or has("宝物")or has("vạn năng")or has("trang sức")or has("trang suc")or has("饰品")or has("bảo ấn")or(tid>=180000 and tid<200000)or(tid>=300000 and tid<400000)or tid==10012 or tid==10014 or tid==10027 or tid==10028 or tid==14539 or tid==18211 or tid==18213 or tid==18214 or tid==18217 or tid==18218 or tid==18237 or tid==18238 or tid==18241 or tid==18242 or tid==19071 or tid==19072 or tid==19073 or tid==19085 or tid==19086 or(tid>=27701 and tid<=28020)or tid==28401 or tid==28403 or tid==28686 or tid==28687 or tid==29021 or tid==29022 or tid==29273 or tid==29274 then return"baovat"end if has("trang bị")or has("chiến hồn")or has("binh phù")or has("binh thư")or has("cẩm nang")or has("thánh vật")or has("lưu kim")or has("hồn thạch")or has("hồn ngọc")or has("tẩy luyện")or has("đá luyện")or has("đá khắc")or has("vũ khí")or has("đầu khôi")or has("hộ giáp")or has("dây chuyền")or has("nón ")or has("giáp ")or has("linh ngọc")or has("linh tinh")or has("bảo ngọc")or has("tinh thiết")or has("tinh hoa tử kim")or(tid>=100000 and tid<180000)or(tid>=10201 and tid<=10303)or tid==18212 or tid==18224 or tid==18236 or tid==19002 or(tid>=19030 and tid<=19048)or tid==19062 or tid==19070 or(tid>=19075 and tid<=19080)or tid==19092 or(tid>=19094 and tid<=19097)or tid==19105 or tid==19106 or tid==19111 or tid==19118 or tid==19131 or tid==19146 or tid==19166 or tid==19167 or tid==19182 or(tid>=19221 and tid<=19224)then return"equip"end if has("tướng")or has("tuong")or has("chiến lệnh")or has("tăng kim đơn")or has("đá phá cảnh")or has("giác tỉnh")or has("tiến cấp")or has("đột phá")or has("kinh nghiệm")or(tid>=50001 and tid<=60000)or(tid>=18201 and tid<=18210)then return"hero"end return"other"end function getGoodsData(a,onlyRedGold,catKey)local b={}for c,d
in ipairsByKey(g.mainData.activityDiscountData.discountData)do if d.level_limit[1]<=g.mainData.userdata.level and g.mainData.userdata.level
<=d.level_limit[2]then local match=true if onlyRedGold==true then match=(d.id>=276 and d.id<500)elseif onlyRedGold==false then match=(d.id<276 or d.id>=500)end if match and catKey and catKey~="all"then match=(a:classifyOffer(d)==catKey)end if match then table.insert(b,d)Logger.showTrace(d)end end end a:_sortData(b)return b end function _sortData(a,b)
local c=function(a)if a.level_limit[1]<=g.mainData.userdata.level and g.mainData.userdata.level<=a.level_limit[2]then if(
a.canBuyNum>0 or a.canBuyNum==-1)then return 0 else return 2 end end return 1 end table.sort(b,function(a,b)local d=c(a)
local e=c(b)if d~=e then return d<e end return a.id<b.id end)end function getGoodItmeById(a,b)local c=a:getGoodsData()
for d,e in pairs(c)do if e["id"]==b then return e end end end function buyMethodName(a)return g.netConst.CS_ACTIVITY_DISCOUNT_BUY
end function buyAllMethodName(a)local m=a:buyMethodName()if m==g.netConst.CS_ACTIVITY_MERGE_DISCOUNT_BUY then return"mergeDiscount.buyAll"end return"discount.buyAll"end function hasBuyableAll(a,onlyRedGold,catKey)local list=a:getGoodsData(onlyRedGold,catKey)local lv=g.mainData.userdata.level for _,h in ipairs(list)do if h.ware_buy_type==1 and lv>=h.level_limit[1]and lv<=h.level_limit[2]then return true end end return false end function buyAllRemaining(a,onlyRedGold,catKey)if a._buyingAll then return end local fn=function()if not g.festivalManager:isOpen(g.festivalConst.DISCOUNT)then g.alertSuspend:showAlert(lang("activity_discount_over"))return end local lv=g.mainData.userdata.level local items={}local byId={}local insufficientType=nil for _,h in ipairs(a:getGoodsData(onlyRedGold,catKey))do if h.ware_buy_type==1 and lv>=h.level_limit[1]and lv<=h.level_limit[2]then local pType=h.item_price[1][1]local unitP=h.item_price[1][2]local ok,have,cost=g.spendManager:checkIsEnoughByInfo(pType,unitP,false)if ok then table.insert(items,{h.id,200})byId[tostring(h.id)]=h else insufficientType=insufficientType or pType end end end if#items==0 then if insufficientType then g.spendManager:checkIsEnoughByInfo(insufficientType,1e12,true)else g.alertSuspend:showAlert("Không có vật phẩm để mua!")end return end a._buyingAll=true g.network:sendMsg(a:buyAllMethodName(),function(ret)a._buyingAll=false if type(ret)~="table"then sendNotification(g.noteConst.ACTIVITY_DISCOUNT_REFRESH)return end local bought=type(ret.bought)=="table"and ret.bought or{}local anyBought=false for k,qty in pairs(bought)do local q=tonumber(qty)or 0 if q>0 then anyBought=true end end sendNotification(g.noteConst.ACTIVITY_DISCOUNT_REFRESH)local rewards=type(ret.rewards)=="table"and ret.rewards or{}if#rewards>0 then g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,rewards)elseif not anyBought then g.alertSuspend:showAlert("Không đủ NB!")end end,{items})end g.festivalManager:updateRemoteCsv(fn)end function shopBuy(a,b,c,d)print("ActivityDiscountProxy ------ buy ",b,c,d)g.network:sendMsg(a:buyMethodName(),
function(b,c)a:onBuyData(b,c)end,{b,c,d})end function onBuyData(a,b,c)local d=tonumber(c[1])local e=tonumber(c[2])+1
local f=tonumber(c[3])or 1 print("ActivityDiscountProxy onBuyData id, idx,num",d,e,f)if b=="ok"then Logger.showTrace(
"ActivityDiscountProxy 购买成功")local h=a:getGoodItmeById(d)if not h then return end g.spendManager:spendByInfo(
h.item_price[1][1],h.item_price[1][2]*f)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{{h.item_id_num[e][1],
h.item_id_num[e][2],h.item_id_num[e][3]*f}})g.rewardManager:addRewardsByFixTb({{h.item_id_num[e][1],h.item_id_num[e][2],
h.item_id_num[e][3]*f}},false)sendNotification(g.noteConst.ACTIVITY_DISCOUNT_REFRESH)end end end)_R(
"game/modules/activity/actDiscount/components/DisCountItemCell",function(...)module(...,_SU"BaseListViewCell",_PS)
function ctor(a)super.ctor(a)a._text=Label:create()a._text:setFontSize(20)a._text:setColor(ccc3(0xff,0xc8,0x5c))a._text:setAnchorPoint(
CCPoint(1,0))a._text:setText(lang("activity_discount_or_tip"))a._text:setPosition(ccp(110,50))a:addChild(a._text)a:setSize(
CCSize(140,100))end function setData(a,b,c)super.setData(a,b,c)a:createIcon(b.reward,c)a._text:setVisible(true)if b.type
==1 or c==b.max then a._text:setVisible(false)end end function createIcon(a,b)if a._icon==nil then if b[1]==g.priceTypeConst.ITEM
and g.itemFactory:getItemTypeByTid(b[2])==g.itemConsts.ITEM_TYPE_SPIRIT then a._icon=g.priceIconFactory:createIconByTable(
b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true)a._icon:setPosition(ccp(a._icon:getPositionX()
+8,a._icon:getPositionY()+8))elseif b[1]==g.priceTypeConst.ITWM_HEAD_FRAME then a._icon=g.priceIconFactory:createIconByTable(
b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true)a._icon:setPosition(ccp(a._icon:getPositionX()
+5,a._icon:getPositionY()+5))else a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,
true,true)a._icon:setPosition(ccp(a._icon:getPositionX()+5,a._icon:getPositionY()+5))end a:addChild(a._icon)else a._icon:removeFromParentAndCleanup(
true)a._icon=nil a:createIcon(b)end end end)_R("game/modules/activity/actEightYears/ActEightYearsPageCell",function()
return function(...)module(...,seeall("ui.BaseListViewCell"),package.seeall)ActEightYearsProxy=require(
"game.modules.activity.actEightYears.ActEightYearsProxy")function ctor(self)super.ctor(self)self.proxy=
ActEightYearsProxy:ins()self:initlayout()self.isSelect=false end function initlayout(self)self.panel=g.baseJsonUI:new(
"UI_activity_8years_mainbuttonCell")self:addChild(self.panel)self.button_activity=self.panel:getUIByName("Button1")self.image_red
=self.panel:getUIByName("Image_red")self.label_name=self.panel:getUIByName("Label_zhanlingname")self.label_normal=self.panel:getUIByName(
"Label_zhanlingdi")self.image_red:setVisible(false)self.button_activity:setTitleOffsetPosition(ccp(15,0))self.button_activity:setTitleColor(
ccc3(0xd3,0xbd,0x90))self.button_activity:enableTitleStroke(ccc3(0x42,0x1f,0x1b),1,true)self.panel:addEvent(self:createTabEvent())
self.panel:addTouchBeginSoundMap(self:createTabSound())end function setRedPointVisible(self,visi)self.data.isRedShow=
visi self.image_red:setVisible(visi)end function setNewIconVisible(self,visi)if visi then self.image_red:setVisible(
false)self:addNewTips()else self.image_red:setVisible(self.data.isRedShow)self:removeNewTips()end end function
addNewTips(self)if self.effectSprite then return end local data={}data.type=g.modelConst.MT_NORMALEFFECT data.motion_id=
"newziUI"data.path="common/"self.effectSprite=g.actionDisplayManager:getActionSprite(data)self.effectSprite:setPosition(
ccp(180,70))self:addNode(self.effectSprite)self.effectSprite:play()end function removeNewTips(self)if self.effectSprite
then self.effectSprite:dispose()self.effectSprite:removeFromParentAndCleanup(true)self.effectSprite=nil end end function
setData(self,data,index)super.setData(self,data)self.index=index self.label_name:setText(self.data.activity_name)self.label_normal:setText(
self.data.activity_name)for _,lbl in ipairs({self.label_name,self.label_normal})do if lbl and lbl.getContentSize then
local w=lbl:getContentSize().width if w>112 then lbl:setScale(112/w)else lbl:setScale(1)end end end local isRed=self.proxy:festivalActIsRedByAid(
self.data.id)self.image_red:setVisible(isRed)local curPage=self.proxy:getCurPageID()self.button_activity:setTouchEnabled(
self.index~=curPage)self.button_activity:setBright(self.index~=curPage)self.label_name:setVisible(false)self.label_normal:setVisible(
true)end function createTabEvent(self)local tab={}tab["Button1"]=function()self:cellSelectedBySelf()end return tab end
function createTabSound(self)local tab={}tab["Button1"]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON return tab end function
setSelected(self)if self.proxy:getCurPageID()==self.index then return end self.proxy:setCurPageID(self.index)self.proxy:setActivityID(
self.data.id)sendNotification(g.noteConst.NOTE_EIGHT_YERAS_PAGE_CHANGE,{id=self.data.id,index=self.index})end function
dispose(self)self:removeNewTips()super.dispose(self)end end end,true)_R(
"game/modules/activity/actEightYears/ActEightYearsPanel",function(...)module(...,_SU"BasePanel",_PS)ActEightYearsProxy=
_RM"activity.actEightYears.ActEightYearsProxy"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"ActEightYearsPageCell=_RM
"activity.actEightYears.ActEightYearsPageCell"function ctor(a,b)super.ctor(a,b)a.proxy=ActEightYearsProxy:ins()a._resourceTypeInfo
={}a._resourceTypeInfo[g.actEightYearsConst.ACTIVITY_EIGHT_WARWAND]={{g.priceTypeConst.GOLD,g.priceTypeConst.EIGHT_YEARS_SCORE},{
true,false}}a._resourceTypeInfo[g.actEightYearsConst.ACTIVITY_EIGHT_SHOP]={{g.priceTypeConst.GOLD,g.priceTypeConst.EIGHT_YEARS_EXCHANGE},{
true,false}}a._resourceTypeInfo[g.actEightYearsConst.ACTIVITY_EIGHT_COLOREGG]={{g.priceTypeConst.GOLD,g.priceTypeConst.LUCKY_EGG_TICKET},{
true,true}}a._resourceTypeInfo[g.actEightYearsConst.ACTIVITY_EIGHT_TURNTABLE]={{g.priceTypeConst.GOLD,g.priceTypeConst.EIGHT_YEARS_TICKET},{
true,false}}a.proxy:checkDataAvialable(function(...)a:dataReady()end)end function dataReady(a)a.activityPanels={}a.openBtns
=a.proxy:getAllActivityList()a.curPage=a.proxy:getCurPageID()a.curActivityId=a.proxy:getActivityID()a:initLayout()a:refreshItem()
a:setBlackBg()a:addNoter()end function initLayout(a)a.panel=g.baseJsonUI:new("UI_activity_8years_main")a:addWidget(a.panel)
a.panel_show=a.panel:getUIByName("Panel_show")a.Panel_zhezhao=a.panel:getUIByName("Panel_zhezhao")a.Panel_zhezhao:setTouchEnabled(
false)a.ListView_list=a.panel:getUIByName("ListView_show")a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(
a.ListView_list,ActEightYearsPageCell,90,0,1,90,0)a._resourcesUI=ResourcesFreeCombineUI:new()a.panel:addChild(a._resourcesUI)
a._resourcesUI:setZOrder(50)local b=a._resourceTypeInfo[a.curActivityId]if b then a._resourcesUI:regInfo(b[1],nil,b[2])else a._resourcesUI:regInfo({g.priceTypeConst.GOLD},nil,true)end local sysName=a.panel:getUIByName("Image_systemName")local introBtn=a.panel:getUIByName("Button_introduction")if sysName and introBtn and sysName:getParent()and introBtn:getParent()then local sw=(sysName:getContentSize()and sysName:getContentSize().width)or(sysName:getSize()and sysName:getSize().width)or 0 local sax=(sysName:getAnchorPoint()and sysName:getAnchorPoint().x)or 0.5 local iw=(introBtn:getContentSize()and introBtn:getContentSize().width)or(introBtn:getSize()and introBtn:getSize().width)or 0 local iax=(introBtn:getAnchorPoint()and introBtn:getAnchorPoint().x)or 0.5 local worldRight=sysName:getParent():convertToWorldSpace(ccp((sysName:getPositionX()or 0)+sw*(1-sax),sysName:getPositionY()or 0))local localRight=introBtn:getParent():convertToNodeSpace(worldRight)local minIntroX=localRight.x+8+iw*iax if(introBtn:getPositionX()or 0)<minIntroX then introBtn:setPositionX(minIntroX)end end a.panel:addEvent(
a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end function addNoter(a)regNotification(g.noteConst.NOTE_EIGHT_YERAS_PAGE_CHANGE,
a.refreshPage,a)regNotification(g.noteConst.NOTE_EIGHT_YERAS_LUCKYEGG_LOTTERY,a.refreshItem,a)regNotification(g.noteConst.NOTE_EIGHT_YERAS_ZERO_REFRESH,
a.refreshItem,a)regNotification(g.noteConst.NOTE_EIGHT_YERAS_WHEEL_REFRESH,a.refreshItem,a)end function removeNoter(a)
removeNotification(g.noteConst.NOTE_EIGHT_YERAS_PAGE_CHANGE,a)removeNotification(g.noteConst.NOTE_EIGHT_YERAS_LUCKYEGG_LOTTERY,
a)removeNotification(g.noteConst.NOTE_EIGHT_YERAS_ZERO_REFRESH,a)removeNotification(g.noteConst.NOTE_EIGHT_YERAS_WHEEL_REFRESH,
a)end function backPanel(a)a:panelReady()super.backPanel(a)if a.curActivityId==g.actEightYearsConst.ACTIVITY_EIGHT_GIFTTASK
then sendNotification(g.noteConst.NOTE_EIGHT_YERAS_ZERO_REFRESH)end end function createTabEvent(a)local b={}b["Button_exit"]=function(...)a:close()end b["Button_introduction"]=function(...)
g.moduleManager.open(g.panelNameConst.introductionPanel,129)end return b end _B(_M,"createTabSound",3352,"setItem",7283)
function refreshPage(a,b)if b and b.data then a.curPage=b.data.index a.curActivityId=b.data.id end if a._resourceTypeInfo[
a.curActivityId]then local c=a._resourceTypeInfo[a.curActivityId]a._resourcesUI:regInfo(c[1],nil,c[2])else a._resourcesUI:regInfo({
g.priceTypeConst.GOLD},nil,true)end if a.curActivityId==g.actEightYearsConst.ACTIVITY_EIGHT_FEAST then a.proxy:getTotalPartyScoreRequest(
function()a:refreshItem()end)else a:refreshItem()end end function refreshItem(a)a.openBtns=a.proxy:getAllActivityList()a.curPage
=a.proxy:getCurPageID()a.curActivityId=a.proxy:getActivityID()if a.curActivity then a.curActivity:setVisible(false)end a._listViewAdapter:resetData(
a.openBtns)a._listViewAdapter:selectedIndex(a.curPage)a:setItem()end function getName(a)return g.panelNameConst.actEightYearsPanel
end function close(a)a.proxy:setCurPageID(1)a.proxy:setActivityID()g.moduleManager.close(a:getName())end function
dispose(a)g.assetManager:removeSpriteFrameByName("UI_activity")a:removeNoter()if a.proxy then a.proxy:setCurPageID(1)a.proxy:setActivityID()end if a._resourcesUI then a._resourcesUI:dispose()a._resourcesUI=nil end if type(a.activityPanels)=="table"then for b,c in pairs(a.activityPanels)
do if c then c:dispose()c:removeFromParentAndCleanup(true)c=nil end end a.activityPanels={}end if a._listViewAdapter then a._listViewAdapter:dispose()a._listViewAdapter=nil end super.dispose(a)end end)_R(
"game/modules/activity/actEightYears/ActEightYearsProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951)
function essentialData(a)return{g.mainData.actEightYearsData}end function toString(a)return"actEightYearsProxy"end
function ctor(a)super.ctor(a)a.allActivity={}a.actTab={}a.allActivity[g.actEightYearsConst.ACTIVITY_EIGHT_WARWAND]=
require("game.modules.activity.actEightYears.pass.ActEightYearsPassItem")a.allActivity[g.actEightYearsConst.ACTIVITY_EIGHT_SIGN]
=require("game.modules.activity.actEightYears.sign.ActEightYearsSignItem")a.allActivity[g.actEightYearsConst.ACTIVITY_EIGHT_COLOREGG]
=require("game.modules.activity.actEightYears.luckyEgg.ActEightYearsLuckEggItem")a.allActivity[g.actEightYearsConst.ACTIVITY_EIGHT_SHOP]
=require("game.modules.activity.actEightYears.exchangeShop.ActEightYearsExchangeShopItem")a.allActivity[g.actEightYearsConst.ACTIVITY_EIGHT_FEAST]
=require("game.modules.activity.actEightYears.party.ActEightYearsPartyItem")a.allActivity[g.actEightYearsConst.ACTIVITY_EIGHT_GIFT]
=require("game.modules.activity.actEightYears.luckGift.ActEightYearsLuckGiftItem")a.allActivity[g.actEightYearsConst.ACTIVITY_EIGHT_TURNTABLE]
=require("game.modules.activity.actEightYears.turnTable.ActEightYearsTurnTableItem")a.allActivity[g.actEightYearsConst.ACTIVITY_EIGHT_GIFTBAG]
=require("game.modules.activity.actEightYears.recharge.ActEightYearsRechargeItem")a.allActivity[g.actEightYearsConst.ACTIVITY_EIGHT_GIFTTASK]
=require("game.modules.activity.actEightYears.task.ActEightYearsTaskItem")a.allActivity[g.actEightYearsConst.ACTIVITY_EIGHT_TREASURE]
=require("game.modules.activity.actVip.ActivityVipWelfareItem")end _B(_M,"getCurActivityByKey",754,"isNotShowNewByActId",
4656,"setShowNewByActId",5671)function festivalActIsRedByAid(a,b)local c=g.actEightYearsRedManager:getRedCheckFuns()if c[
b]then return c[b]()end return false end function getIndexActivityById(a,b)for c,d in ipairs(a.actTab)do if tonumber(b)
==tonumber(d.id)then return c end end end function getAllActivityList(a)if g.mainData.actEightYearsData:getCurActDay()==
7 and not a.isSevenDay then a.actTab={}end if#a.actTab>0 then return a.actTab end local db8=g.festivalManager:getDb(g.festivalConst.ACTIVITY_8YEARS)
if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_8YEARS)and db8 then local b=g.databaseManager.activityEightYearsPageformReader:getAllIds()
local c=db8:getRowById(1)local d=c.tab_openID if g.mainData.actEightYearsData:getCurActDay()==7 then d=c.seven_open if
not a.isSevenDay then a.pageId=1 a.activityId=c.seven_open[1]a.isSevenDay=true end end for e,f in ipairs(d)do local h=g.databaseManager.activityEightYearsPageformReader:getRowById(
f)a.actTab[#a.actTab+1]=h end end Logger.showInfo("====8周年活动开启数据 = %s",a.actTab)return a.actTab end function
getCurPageID(a)return a.pageId or 1 end function setCurPageID(a,b)a.pageId=b end _B(_M,"getActivityID",1328)function
setActivityID(a,b)a.activityId=b end function sendLuckDraw(a,b,c)if not g.mainData.actEightYearsData:isOpen()then return
end local d=g.mainData.actEightYearsData.luckEggData:getTicket()local e=g.mainData.actEightYearsData.luckEggData:eggUseTicket()
local f=tonumber(e[3])*b if f>d then a:buyTicket(true)return end g.network:sendMsg(g.netConst.CS_ACT8YEARS_LUCKY_LOTTERY,
function(a,b)if a=="bag full"then g.alertSuspend:showAlert(lang("translate_1714"))return end if a=="not open"then g.alertSuspend:showAlert(
lang("newYear_5"))return end local d=g.mainData.actEightYearsData:getCurActDay()local e=g.mainData.actEightYearsData.luckEggData:getItemData()
local h={}local i=a for j,k in ipairs(i)do for l,m in ipairs(k)do local n=e[l].prize_rewards[m]h[#h+1]=n g.mainData.actEightYearsData.luckEggData:setLuckGift()
end end g.rewardManager:addRewardsByFixTb(h,false)g.mainData.actEightYearsData.luckEggData:addTicket(-f)g.mainData.actEightYearsData.shopData._ticketUsedNum
=g.mainData.actEightYearsData.shopData._ticketUsedNum+f if c then c(i[#i],h)end sendNotification(g.noteConst.NOTE_EIGHT_YERAS_LUCKYEGG_LOTTERY)
g.actEightYearsRedManager:updateRedPoint()end,{b})end function buyTicket(a,b)local c=g.mainData.actEightYearsData.luckEggData:getbuyTicketCost()
local d=g.mainData.actEightYearsData.luckEggData:getBuyTicket()if d>=#c then local e=lang("translate_4205")if b then e=
lang("translate_4206")end g.alertSuspend:showAlert(e)return end local f=c[d+1][3]if g.spendManager:checkIsEnoughByInfo(c[
1][1],f,true)then g.moduleManager.open(g.panelNameConst.actEightYearsLuckEggBatchBuyPanel,{ticketCost=c,curBuyTicket=d})
return end end function sendBuyTicket(a,b,c,d,e)if not g.mainData.actEightYearsData:isOpen()then return end g.network:sendMsg(
g.netConst.CS_ACT8YEARS_LUCKY_BUYTICKET,function(a,b)if a=="not open"then g.alertSuspend:showAlert(lang("newYear_5"))
return end if a=="ok"then local f=g.mainData.actEightYearsData.luckEggData:getbuyTicketCost()g.spendManager:spendByFixSingleData({
f[1][1],d})g.mainData.actEightYearsData.luckEggData:addTicket(c)g.mainData.actEightYearsData.luckEggData:addBuyTicket(c)
if e then e()end sendNotification(g.noteConst.NOTE_EIGHT_YERAS_LUCKYEGG_LOTTERY)g.actEightYearsRedManager:updateRedPoint()
end end,{c})end function sendRecReward(a)if not g.mainData.actEightYearsData:isOpen()then return end local b=g.mainData.actEightYearsData:getCurActDay()
local c=g.mainData.actEightYearsData.luckEggData:getGiftItemByDay(b)local d={c.item}if g.util:checkBagsFullByRewards(d)
then g.alertSuspend:showAlert(lang("translate_1714"))return end g.network:sendMsg(g.netConst.CS_ACT8YEARS_LUCKY_RECREWARD,
function(a,b)if a=="not open"then g.alertSuspend:showAlert(lang("newYear_5"))return end if a=="ok"then g.rewardManager:addRewardsByFixTb(
d,false)g.mainData.actEightYearsData.luckEggData:setRewardRec(true)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,
d)sendNotification(g.noteConst.NOTE_EIGHT_YERAS_LUCKYEGG_LOTTERY)g.actEightYearsRedManager:updateRedPoint()end end,{})
end function playWheelLottery(a,b,c)if not g.mainData.actEightYearsData:isOpen()then return end local d=g.mainData.actEightYearsData.turnTableData:getWheelTicket()
local e=g.mainData.actEightYearsData.turnTableData:getDB().cost[1]local f=tonumber(e[3])*b if f>d then g.alertSuspend:showAlert(
lang("translate_4207"))return end g.network:sendMsg(g.netConst.CS_ACT8YEARS_WHEEL_LOTTERY,function(a,b)if a=="bag full"
then g.alertSuspend:showAlert(lang("translate_1714"))return end if a=="not open"then g.alertSuspend:showAlert(lang(
"newYear_5"))return end local d=g.mainData.actEightYearsData.turnTableData:getDB()local e={}for f,h in pairs(a.pos_id)do
e[#e+1]=d.turntable_jackpot[h]end if c then c(a,e)end end,{b})end function playWheelReward(a,b)if not g.mainData.actEightYearsData:isOpen()
then return end local c=g.mainData.actEightYearsData.turnTableData:getDB()local d={c.reward_num[b]}if g.util:checkBagsFullByRewards(
d)then g.alertSuspend:showAlert(lang("translate_1714"))return end g.network:sendMsg(g.netConst.CS_ACT8YEARS_WHEEL_REWARD,
function(a,c)if a=="not open"then g.alertSuspend:showAlert(lang("newYear_5"))return end g.rewardManager:addRewardsByFixTb(
d,false)g.mainData.actEightYearsData.turnTableData:setRecRewardByID(b)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,
d)sendNotification(g.noteConst.NOTE_EIGHT_YERAS_WHEEL_REFRESH)g.actEightYearsRedManager:updateRedPoint()end,{b})end
function getSignRewardRequest(a,b,c)if not g.mainData.actEightYearsData:isOpen()then return end local d=function(a)if a
=="ok"then g.mainData.actEightYearsData.baseData:getSignRewardSetData(b)sendNotification(g.noteConst.NOTE_EIGHT_YERAS_ZERO_REFRESH)
g.actEightYearsRedManager:updateRedPoint()if c then c()end elseif type(a)=="string"then local d={}d["not open"]=lang(
"newYear_5")d["over can sign days"]=lang("translate_4168")d["over can sup sign days"]=lang("translate_4169")d[
"not in sign day"]=lang("translate_4170")d["not in sup sign time"]=lang("translate_4171")d["have signed"]=lang(
"translate_3580")d["sign reward error"]=lang("translate_4172")g.alertSuspend:showAlert(d[a]or a)end end if b==g.mainData.actEightYearsData.baseData._today
then g.network:sendMsg(g.netConst.CS_ACT8YEARS_SIGN,d,{b})else g.network:sendMsg(g.netConst.CS_ACT8YEARS_SIGN_RE,d,{b})
end end function getSignAdvancedRewardRequest(a,b,c)if not g.mainData.actEightYearsData:isOpen()then return end local d=
function(a)if a=="ok"then g.mainData.actEightYearsData.baseData:getSignRewardSetData(b)sendNotification(g.noteConst.NOTE_EIGHT_YERAS_ZERO_REFRESH)
g.actEightYearsRedManager:updateRedPoint()if c then c()end elseif type(a)=="string"then local d={}d["not open"]=lang(
"newYear_5")d["not sign"]=lang("translate_4173")d["day error"]=lang("translate_4174")d["have received"]=lang(
"activity_binding_reward")d["not enough"]=lang("translate_4175")g.alertSuspend:showAlert(d[a]or a)end end g.network:sendMsg(
g.netConst.CS_ACT8YEARS_SIGN_ADVANCED,d,{b})end function getPassRewardRequest(a,b,c)if not g.mainData.actEightYearsData:isOpen()
then return end local d=#b local e=function(a)if a=="ok"then g.mainData.actEightYearsData.baseData:getPassRewardSetData(
b)sendNotification(g.noteConst.NOTE_EIGHT_YERAS_ZERO_REFRESH)g.actEightYearsRedManager:updateRedPoint()if c then c()end
elseif type(a)=="string"then local d={}d["not open"]=lang("newYear_5")d["id error"]=lang("translate_4163")d[
"edict type error"]=lang("translate_4164")d["have received"]=lang("activity_binding_reward")d["not enough"]=lang(
"translate_4165")d["not buy gift"]=lang("translate_4166")g.alertSuspend:showAlert(d[a]or a)end end if d==1 and#b[d].type
==1 then local f=b[1]local h={f.id,f.type[1]}g.network:sendMsg(g.netConst.CS_ACT8YEARS_PASS_RECV,e,h)elseif d<1 then g.alertSuspend:showAlert(
lang("translate_4167"))return else g.network:sendMsg(g.netConst.CS_ACT8YEARS_PASS_RECV_ALL,e,{})end end function
getExchangeShopRewardRequest(a,b,c,d)if not g.mainData.actEightYearsData:isOpen()then return end Logger.showTrace(
"兑换商店兑换："..b)local e=function(a)if a=="ok"then g.mainData.actEightYearsData.shopData:getExchangeShopRewardSetData(b,c)
sendNotification(g.noteConst.NOTE_EIGHT_YERAS_ZERO_REFRESH)g.actEightYearsRedManager:updateRedPoint()if d then d()end
elseif type(a)=="string"then local e={}e["not open"]=lang("newYear_5")e["over limit"]=lang("translate_4208")g.alertSuspend:showAlert(
e[a]or a)end end g.network:sendMsg(g.netConst.CS_ACT8YEARS_EXCHANGE,e,{b,c})end function submitPartyItemRequest(a,b,c)if
not g.mainData.actEightYearsData:isOpen()then return end local d=function(a)if a=="ok"or type(a)=="table"then g.mainData.actEightYearsData.baseData:submitPartyItemSetData(
b,b,a)g.alertSuspend:showAlert(lang("translate_284"))sendNotification(g.noteConst.NOTE_EIGHT_YERAS_ZERO_REFRESH)if c
then c()end elseif type(a)=="string"then local d={}d["not open"]=lang("newYear_5")d["not enough"]=lang(
"arm_advance_less_items")d["num over limit"]=lang("arm_advance_less_items")g.alertSuspend:showAlert(d[a]or a)end end g.network:sendMsg(
g.netConst.CS_ACT8YEARS_PARTY_SUBMIT,d,{b})end function getPartyRewardRequest(a,b,c)if not g.mainData.actEightYearsData:isOpen()
then return end local d=function(a)if a=="ok"then g.mainData.actEightYearsData.baseData:getPartyRewardRequest(b)
sendNotification(g.noteConst.NOTE_EIGHT_YERAS_ZERO_REFRESH)g.actEightYearsRedManager:updateRedPoint()if c then c()end
elseif type(a)=="string"then local d={}d["not open"]=lang("newYear_5")d["reward error"]=lang("translate_4209")d[
"not enough"]=lang("translate_4197")d["have received"]=lang("activity_binding_reward")g.alertSuspend:showAlert(d[a]or a)
end end g.network:sendMsg(g.netConst.CS_ACT8YEARS_PARTY_RECV,d,{b})end function getTotalPartyScoreRequest(a,b)if not g.mainData.actEightYearsData:isOpen()
then return end local c=function(a)if type(a)=="table"then g.mainData.actEightYearsData.baseData:getTotalPartyScoreSetData(
a.total_score)g.actEightYearsRedManager:updateRedPoint()if b then b()end elseif type(a)=="string"then local c={}c[
"not open"]=lang("newYear_5")g.alertSuspend:showAlert(c[a]or a)end end g.network:sendMsg(g.netConst.CS_ACT8YEARS_PARTY_GET_TOTALSCORE,
c,{})end function getLuckyGiftRewardRequest(a,b,c)if not g.mainData.actEightYearsData:isOpen()then return end Logger.showTrace(
"周年庆赠礼领取："..b)local d=function(a)if a=="ok"then g.mainData.actEightYearsData.shopData:getLuckyGiftRewardSetData(b)
sendNotification(g.noteConst.NOTE_EIGHT_YERAS_ZERO_REFRESH)g.actEightYearsRedManager:updateRedPoint()if c then c()end
elseif type(a)=="string"then local d={}d["not open"]=lang("newYear_5")g.alertSuspend:showAlert(d[a]or a)end end g.network:sendMsg(
g.netConst.CS_ACT8YEARS_LUCKGIFT_RECV,d,{b})end function getTaskRewardRequest(a,b,c)if not g.mainData.actEightYearsData:isOpen()
then return end local d=function(a)if a=="ok"then g.mainData.actEightYearsData.baseData:getTaskRewardSetData(b)
sendNotification(g.noteConst.NOTE_EIGHT_YERAS_ZERO_REFRESH)g.actEightYearsRedManager:updateRedPoint()if c then c()end
elseif type(a)=="string"then local d={}d["not open"]=lang("newYear_5")d["not enough"]=lang("translate_3858")d[
"have received"]=lang("activity_binding_reward")g.alertSuspend:showAlert(d[a]or a)end end g.network:sendMsg(g.netConst.CS_ACT8YEARS_TASK_RECV,
d,{b})end function useVoucherRequest(a,b,c)if not g.mainData.actEightYearsData:isOpen()then return end local d=function(
a)if a=="ok"then elseif type(a)=="string"then local b={}b["not open"]=lang("newYear_5")b["voucher not enough"]=lang(
"translate_3803")b["already bought"]=lang("translate_4176")b["user secret edict gift id error"]=lang("translate_4177")b[
"over gift limit"]=lang("translate_4160")g.alertSuspend:showAlert(b[a]or a)end end g.network:sendMsg(g.netConst.CS_ACT8YEARS_RECHARGE_USEVOUCHER,
d,{b})end function getFreeGiftRequest(a,b,c)if not g.mainData.actEightYearsData:isOpen()then return end local d=function(
a)if a=="ok"then elseif type(a)=="string"then local b={}b["not open"]=lang("newYear_5")b["over limit"]=lang("ui_3772")b[
"type error"]=lang("translate_4210")b["reward error"]=lang("translate_4209")g.alertSuspend:showAlert(b[a]or a)end end g.network:sendMsg(
g.netConst.CS_ACT8YEARS_RECHARGE_FREE,d,{b})end end)_R(
"game/modules/activity/actEightYears/actEightYearsInfo/ActEightYearsBaseData",function()return function(...)module(...,
seeall("core.BindableData"),package.seeall)UNAVAILABLE=1 AVAILABLE=2 RECEIVED=3 PAGE_PASS=1 PAGE_SIGN=2 PAGE_TASK=3
PAGE_GIFT=4 function ctor(self,data)super.ctor(self)self:initData()self:regPush()end function initData(self)self._hasInitConfigDBReader
=false self._hasRegFixedTimeRefresh=false self._today=1 self._score=0 self._maxUnlockedPassRewardId=0 self._minAvailablePassRewardId
=0 self._passRewardRecord={}self._signRewardRecord={}self._taskRecord={}self._giftRecord={}self._totalPartyScore=0 self._curPartyLevel
=0 self._partyRewardRecord={}end function regPush(self)g.network:regPushCallback(g.netConst.SC_ACT8YEARS_RECHARGE_PUSH_PAY,
function(ret)self:payCallback(ret)end)g.network:regPushCallback(g.netConst.SC_ACT8YEARS_TASK_REFRESH,function(ret)for id,
rate in pairs(ret[1])do self._taskRecord[id].rate=rate local data=self._taskDbReader:getRowById(id)if rate>=data.taskGoal
then self._taskRecord[id].status=2 end end sendNotification(g.noteConst.NOTE_EIGHT_YERAS_ZERO_REFRESH)g.actEightYearsRedManager:updateRedPoint()
end)end function unRegPush(self)g.network:removePushCallback(g.netConst.SC_ACT8YEARS_TASK_REFRESH)end function parseData(
self,data)self:initDataDBReader()self:initConfigDBReader()if type(data)~="table"or type(data.edict)~="table"or type(data.sign)
~="table"then return end self._data=data g.mainData.userdata.activity_8years_score=self._data.edict.edict_score for i,id
in ipairs(self:getAllPassRewardId())do self._passRewardRecord[id]=self._data.edict.edict_info[tostring(id)]end self._today
=g.mainData.actEightYearsData.act_day for i,id in ipairs(self._signRewardDbReader:getAllIds())do self._signRewardRecord[
id]=self._data.sign.sign_info[tostring(id)]end self._taskRecord=self._data.task_info or{}self._giftRecord=self._data.gift_info
or{}self._totalPartyScore=self._data.dinner.world_score self._partyRewardRecord=self._data.dinner.dinner_info self:removeNoter()
self:addNoter()end function initTestData(self)self._totalPartyScore=2600 self._partyRewardRecord={}for i,id in ipairs(
self._partyDbReader.allPartyRewardId)do self._partyRewardRecord[tostring(id)]=false end end function
fixedTimeRefreshData(self)self._today=g.mainData.actEightYearsData.act_day for i,id in ipairs(self._rechargeDbReader:getAllIds())
do local config=self._rechargeDbReader:getRowById(id)if config.gift_type==1 then self._giftRecord[tostring(id)]=0 end
end for id,record in pairs(self._taskRecord)do record.rate=0 record.status=1 end end function methodName(self)return g.netConst.CS_ACTIVITYSECRETPASS_GETINFO
end function dispose(self)self:unRegPush()super.dispose(self)end function toString(self)return"ActEightYearsBaseData"end
function getOpenSwitchEnums(self)return{}end function initDataDBReader(self)if self._hasInitConfigDBReader then Logger.showTrace(
"已初始化db")return end self._passDbReader=g.databaseManager.activityEightYearsWarReader self._signRewardDbReader=g.databaseManager.activityEightYearsSignReader
self._taskDbReader=g.databaseManager.activityEightYearsTaskReader self._rechargeDbReader=g.databaseManager.activityEightYearsChargeReader
self:initPartyDbData()self._hasInitConfigDBReader=true end function initConfigDBReader(self)local webConfigReader=g.festivalManager:getDb(
g.festivalConst.ACTIVITY_8YEARS)if webConfigReader~=nil then self._timeConfig={}self._timeConfig.startTime=
webConfigReader.startTime self._timeConfig.endTime=webConfigReader.endTime self._timeConfig.needOpenTime=webConfigReader.needOpenTime
self._webConfigData=webConfigReader:getRowById(1)self._hasInitConfigDBReader=true end end function isOpenOnLastDay(self,
pId)local openTab=self._webConfigData.seven_open for i,id in ipairs(openTab)do if id==pId then return true end end
return false end function isVip(self,pType)return(self._giftRecord and self._giftRecord[tostring(pType)]or 0)>0 end
function refreshMaxUnlockedPassRewardId(self)local ids=self:getAllPassRewardId()if self._maxUnlockedPassRewardId<1 then
self._maxUnlockedPassRewardId=1 end for id=self._maxUnlockedPassRewardId,ids[#ids]do local config=self:getPassRewardInfoById(
id)if config.score>(g.mainData.userdata:getActivity_8years_score()or 0)then self._maxUnlockedPassRewardId=config.id-1
return end end self._maxUnlockedPassRewardId=ids[#ids]end function getAllPassRewardId(self)local ids=self._passDbReader:getAllIds()
local ret={}for i,id in ipairs(ids)do ret[i]=id end return ret end function getPassRewardInfoById(self,pId)local info
local ids=self._passDbReader:getAllIds()local lastId=ids[#ids]if pId<=lastId then info=self._passDbReader:getRowById(pId)
else end return info end function getPassRewardStateById(self,pId)local stateTab={UNAVAILABLE,UNAVAILABLE,UNAVAILABLE}
local data=self:getPassRewardInfoById(pId)if(g.mainData.userdata:getActivity_8years_score()or 0)<data.score then return
stateTab else stateTab={AVAILABLE,UNAVAILABLE,UNAVAILABLE}local rec=self._passRewardRecord and self._passRewardRecord[
pId]if rec and rec.normal then stateTab[1]=RECEIVED end if self:isVip(2)and rec and rec.rare then stateTab[2]=RECEIVED
elseif self:isVip(2)then stateTab[2]=AVAILABLE end if self:isVip(3)and rec and rec.super then stateTab[3]=RECEIVED
elseif self:isVip(3)then stateTab[3]=AVAILABLE end end return stateTab end function getPassRewardRequireById(self,pId)if
pId==0 then local first=self:getPassRewardInfoById(1).score return-first end local ids=self:getAllPassRewardId()if pId>
ids[#ids]then return-1 end return self:getPassRewardInfoById(pId).score end function getPassRewardRecvProgress(self)end
function getSignedDayNum(self)local dayNum=0 for day,record in ipairs(self._signRewardRecord)do if record.sign then
dayNum=dayNum+1 end end return dayNum end function getTaskStateById(self,pId)local record=(self._taskRecord and self._taskRecord[
tostring(pId)])or{rate=0,status=1}return record.status,record.rate end function getTaskIds(self)local ids=self._taskDbReader:getAllIds()
table.sort(ids,function(a,b)local idA=a local idB=b local recA=self._taskRecord and self._taskRecord[tostring(idA)]local
recB=self._taskRecord and self._taskRecord[tostring(idB)]local sA=(recA and recA.status)or 1 local sB=(recB and recB.status)
or 1 local sortId_a=self._taskDbReader:getRowById(idA).order local sortId_b=self._taskDbReader:getRowById(idB).order if
sA==3 then sA=10 elseif sA==2 then sA=-1 end if sB==3 then sB=10 elseif sB==2 then sB=-1 end if sA~=sB then return sA<sB
else return sortId_a<sortId_b end end)return ids end function getFinishedTaskNum(self)local finishedNum=0 for id,record
in pairs(self._taskRecord)do if record.status>1 then finishedNum=finishedNum+1 end end return finishedNum end function
getAllRechargeGiftDataByType(self,pType)local ret={}local ids=self._rechargeDbReader:getAllIds()if pType==1 then for i,
id in ipairs(ids)do if id>3 then local config=self._rechargeDbReader:getRowById(id)ret[#ret+1]=config end end elseif
pType==2 then for id=1,3 do local config=self._rechargeDbReader:getRowById(id)ret[#ret+1]=config end end return ret end
function getGiftRemainNum(self,pId)local dbData=self._rechargeDbReader:getRowById(pId)local recordBuyNum=(self._giftRecord
and self._giftRecord[tostring(pId)])or 0 local remainNum=math.max(0,dbData.charge_buy_times-recordBuyNum)return
remainNum end function initPartyDbData(self)local dbData=g.databaseManager.activityEightYearsPartyReader:getRowById(1)if
not dbData then self._partyDbReader={allPartyRewardId={},requireItemInfo={0,0},score={},partyRewardTab={}}return end
self._partyDbReader={}self._partyDbReader.allPartyRewardId={}for i=1,dbData.banquet_grade do self._partyDbReader.allPartyRewardId[
i]=i end self._partyDbReader.requireItemInfo=dbData.item[1]self._partyDbReader.score=dbData.score local temp={}for i=1,
dbData.banquet_grade do temp[i]=dbData["banquet"..i]end self._partyDbReader.partyRewardTab=temp end function
getPartyItemNum(self,needRefresh)if needRefresh or self._partyItemNum==nil then local requireItemInfo=self._partyDbReader.requireItemInfo
self._partyItemNum=g.mainData.bagData:getNumByTempId(requireItemInfo[2])end return self._partyItemNum end function
getPartyProgress(self)local curLevel=0 local curScore=self._totalPartyScore local scoreRequire=self._partyDbReader.score
local curRequire=0 for i,score in ipairs(scoreRequire)do curRequire=score if curScore<score then break end if i<#
scoreRequire then curScore=curScore-score end curLevel=i end self._curPartyLevel=curLevel return curScore,curRequire,
curLevel end function getPartyLevelScoreTotalRequire(self,pLevel)local ret=0 local scoreRequire=self._partyDbReader.score
for level,score in ipairs(scoreRequire)do if level>pLevel then break end ret=ret+score end return ret end function
getSortedPartyRewardIds(self)local ids=self._partyDbReader.allPartyRewardId table.sort(ids,function(idA,idB)local sA=2
local sB=2 if self._partyRewardRecord[tostring(idA)]then sA=3 elseif idA<=self._curPartyLevel then sA=1 end if self._partyRewardRecord[
tostring(idB)]then sB=3 elseif idB<=self._curPartyLevel then sB=1 end if sA==sB then return idA<idB else return sA<sB
end end)return ids end function hasPassRewardCanRecv(self)if not self._passRewardRecord then return false end local
score=g.mainData.userdata:getActivity_8years_score()or 0 for i,id in ipairs(self:getAllPassRewardId())do local dbData=
self:getPassRewardInfoById(id)if not dbData or(dbData.score or 0)>score then break else local rec=self._passRewardRecord[
id]if rec then if rec.normal==false then Logger.showTrace(">>>>>>>>>>>>红点判断 密诏奖励未领取："..id)return true elseif self:isVip(
2)and rec.rare==false then Logger.showTrace(">>>>>>>>>>>>红点判断 密诏奖励-高级 未领取："..id)return true elseif self:isVip(3)and rec.super
==false then Logger.showTrace(">>>>>>>>>>>>红点判断 密诏奖励-特级 未领取："..id)return true end end end end return false end function
hasSignRewardCanRecv(self)if not self._signRewardRecord or not self._today then return false end for day=1,self._today
do local rec=self._signRewardRecord[day]if rec then if day==self._today then if rec.sign==false then Logger.showTrace(
">>>>>>>>>>>>红点判断 签到奖励未领取："..day)return true elseif rec.sign and self:isVip(1)and rec.rare==false then Logger.showTrace(
">>>>>>>>>>>>红点判断 签到奖励-高级 未领取："..day)return true end else if self:isVip(1)and rec.rare==false then Logger.showTrace(
">>>>>>>>>>>>红点判断 签到奖励-高级 未领取："..day)return true end end end end return false end function hasFreeGiftCanRecv(self)for i,
id in ipairs(self._rechargeDbReader:getAllIds())do local config=self._rechargeDbReader:getRowById(id)if config.pay_type
==1 and config.price==0 then return self._giftRecord[tostring(id)]==0 end end return false end function
hasTaskRewardCanRecv(self)for id,record in pairs(self._taskRecord)do if record.status==2 then Logger.showTrace(
">>>>>>>>>>>>红点判断 任务奖励未领取："..id)return true end end return false end function hasPartyRewardCanRecv(self)local curScore,
curRequire,curLevel=self:getPartyProgress()for i=1,curLevel do if not self._partyRewardRecord[tostring(i)]then return
true end end return false end function addNoter(self)end function removeNoter(self)end function getPassRewardSetData(
self,pRewardInfoTab)local rewardTable={}for i,info in ipairs(pRewardInfoTab)do local config=self:getPassRewardInfoById(
info.id)for _,rewardType in ipairs(info.type)do local reward={}if rewardType==1 then reward=config.common_reward self._passRewardRecord[
info.id].normal=true elseif rewardType==2 then reward=config.advanced_reward self._passRewardRecord[info.id].rare=true
elseif rewardType==3 then reward=config.super_reward self._passRewardRecord[info.id].super=true end for index,data in
ipairs(reward)do table.insert(rewardTable,data)end end end g.rewardManager:addRewardsByFixTb(rewardTable,false)g.moduleManager.open(
g.panelNameConst.gainItemListInfoPanel,rewardTable)end function getSignRewardSetData(self,pId)if pId~=self._today then
local costData=self._webConfigData.sign_spend[1]g.spendManager:spendByInfo(g.priceTypeConst.GOLD,costData[3])end local
record=self._signRewardRecord[pId]local configData=self._signRewardDbReader:getRowById(pId)local rewardTab={}if not
record.sign then for i,reward in ipairs(configData.sign_in_reward)do rewardTab[#rewardTab+1]=reward end end if self:isVip(
1)and(not record.rare)then g.util.dump(configData.advanced_sign_reward)for i,reward in ipairs(configData.advanced_sign_reward)
do rewardTab[#rewardTab+1]=reward end end g.rewardManager:addRewardsByFixTb(rewardTab,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,
rewardTab)self._signRewardRecord[pId].sign=true if self:isVip(1)then self._signRewardRecord[pId].rare=true end end
function submitPartyItemSetData(self,pNum,pAddScore,pReward)Logger.showTrace("缤纷宴会提交道具："..pNum.." "..pAddScore)self._totalPartyScore
=self._totalPartyScore+pAddScore self._partyItemNum=self._partyItemNum-pNum if pReward and#pReward>0 then g.rewardManager:addRewardsByFixTb(
pReward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,pReward)end end function getPartyRewardRequest(
self,pId)self._partyRewardRecord[tostring(pId)]=true local rewardTab=self._partyDbReader.partyRewardTab[pId]g.rewardManager:addRewardsByFixTb(
rewardTab,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,rewardTab)end function
getTotalPartyScoreSetData(self,pScore)self._totalPartyScore=pScore end function getTaskRewardSetData(self,pId)self._taskRecord[
tostring(pId)].status=3 local rewardTab=self._taskDbReader:getRowById(pId).reward g.rewardManager:addRewardsByFixTb(
rewardTab,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,rewardTab)end function payCallback(self,ret)
self:initDataDBReader()local id=tonumber(ret.id)or 1 local rechargeConfigData=self._rechargeDbReader and self._rechargeDbReader:getRowById(id)local rewardDataTable=
(rechargeConfigData and rechargeConfigData.charge_reward_content)or{}if ret.voucherNum and ret.voucherNum>0 then else self._giftRecord=type(self._giftRecord)=="table"and self._giftRecord or{}self._giftRecord[tostring(id)]
=(tonumber(self._giftRecord[tostring(id)])or 0)+1 g.rewardManager:addRewardsByFixTb(rewardDataTable,false)g.mainData.userdata:addVipExp(
ret.vipExp)end local timeFinished=function()if self.delay_timer then g.timerManager:removeTimer(self.delay_timer)self.delay_timer
=nil end if ret.voucherNum and ret.voucherNum>0 then g.alertManager:showAlert(lang("translate_2672"),function(...)end,
lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)return end if#rewardDataTable>0 then g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,
rewardDataTable)else g.alertSuspend:showAlert(lang("qw_33"))end sendNotification(g.noteConst.NOTE_EIGHT_YERAS_PAGE_CHANGE)
g.actEightYearsRedManager:updateRedPoint()end self.delay_timer=g.timerManager:addTimer(0.01,nil,timeFinished,1)end function
getTimeStrBySec(self,pSec)local timeTable=g.timeUtil:getDateByTime(pSec)local str=string.format(lang("translate_3757"),
timeTable.year,timeTable.month,timeTable.day,timeTable.hour,timeTable.min,timeTable.sec)return str end function dataTip(
self,pStr,pData)if g.openTest then return end local stackInfo="\n\t"..string.trim(string.split(debug.traceback("",2),
"\n")[3]).."\n"line=stackInfo..line:gsub("replace",tostring(pStr))Logger.showTrace(line)if pData and type(pData)==
"table"then print(g.util:tableToString(pData))Logger.showTrace(
"\t====================================================\n\n")end end function mergeTable(pTable,judgeFunc,mergeFunc)if
type(mergeFunc)~="function"or type(pTable)~="table"then return pTable end if judgeFunc==nil then judgeFunc=function(k,v,
tab)for index,data in ipairs(tab)do if data==v then return index end end end end local ret={}for index,v in ipairs(
pTable)do local targetKey=judgeFunc(index,v,ret)if targetKey then mergeFunc(v,ret,targetKey)else if type(v)=="table"then
local temp={}for key,value in pairs(v)do temp[key]=value end ret[#ret+1]=temp else ret[#ret+1]=v end end end return ret
end end end,true)_R("game/modules/activity/actEightYears/actEightYearsInfo/ActEightYearsLuckEggData",function()return
function(...)module(...,seeall("core.BindableData"),package.seeall)function ctor(self)end function methodName(self)
return""end function toString(self)return"actEightYearsLuckEggData"end function parseData(self,data)self:push2FixedTimeRefreshData()
g.util.dump(data,"actEightYearsLuckEggData==========")self.lucky_ticket=data.lucky_ticket or 10 self.lucky_draw_times=
data.lucky_draw_times or 1 self.lucky_num=data.lucky_num or 0 self.lucky_daily_reward=data.lucky_daily_reward self.lucky_ticket_buy
=data.lucky_ticket_buy or 0 local fdbReader=g.festivalManager:getDb(g.festivalConst.ACTIVITY_8YEARS)if not fdbReader
then return end self.fdb=fdbReader:getRowById(1)if not self.fdb then return end self.dbItem=self:_initDbItem()self.giftItem
=self:_initDbGiftItem()end function getBuyTicket(self)return self.lucky_ticket_buy end function addBuyTicket(self,num)
self.lucky_ticket_buy=self.lucky_ticket_buy+num end function getRewardRec(self)return self.lucky_daily_reward end
function setRewardRec(self,isRec)self.lucky_daily_reward=isRec end function getLuckGift(self)return self.lucky_num end
function setLuckGift(self,num)self.lucky_num=self.lucky_num+1 end function getDrawTimes(self)return self.lucky_draw_times
end function setDrawTimes(self,num)self.lucky_draw_times=num end function getTicket(self)return self.lucky_ticket end
function addTicket(self,num)self.lucky_ticket=self.lucky_ticket+num end function getItemData(self)return self.dbItem end
function getGiftItemByDay(self,day)return self.giftItem and self.giftItem[day]end function _initDbItem(self)local db=g.databaseManager.activityEightYearsLuckdrawReader
local dbList={}local ids=db:getAllIds()for index,id in ipairs(ids)do dbList[#dbList+1]=db:getRowById(id)end return
dbList end function _initDbGiftItem(self)local dbList={}for i,v in ipairs(self.fdb.luckdraw_common)do local tmp={}tmp.item
=v tmp.limitNum=tonumber(self.fdb.luckdraw_num[1][2])table.insert(dbList,tmp)end return dbList end function eggUseTicket(
self)return self.fdb.egg_use[1]end function getbuyTicketCost(self)return self.fdb.yuanbao_price end function
getCollectItemTime(self)local now_time=g.timeManager:getServerTime()local endTime=g.timeUtil:getToday0AmTimeStamp(
now_time+24*3600)return endTime-now_time end function canLottery(self)local item=self.giftItem and self.giftItem[g.mainData.actEightYearsData:getCurActDay()]
if item and self.lucky_num>=item.limitNum and not self.lucky_daily_reward then return true end return self.lucky_ticket
>=self.fdb.egg_use[1][3]end function fixedTimeRefreshData(self)self.lucky_ticket_buy=0 self.lucky_num=0 self.lucky_daily_reward
=false sendNotification(g.noteConst.NOTE_EIGHT_YERAS_ZERO_REFRESH)end end end,true)_R(
"game/modules/activity/actEightYears/actEightYearsInfo/ActEightYearsShopData",function()return function(...)module(...,
seeall("core.BindableData"),package.seeall)function ctor(self,data)super.ctor(self)self:initData()self:regPush()end
function initData(self)self._hasInitConfigDBReader=false self._hasRegFixedTimeRefresh=false self._exchangeRecord={}self._luckyGiftRecord
={}self._ticketUsedNum=0 end function regPush(self)end function unRegPush(self)end function parseData(self,data)self:initDataDBReader()
self:initConfigDBReader()if type(data)~="table"or type(data.year)~="table"or type(data.lucky_reward)~="table"then return
end self._data=data g.mainData.userdata.activity_8years_exchange=self._data.year.year_score self._exchangeRecord=self._data.year.year_exchange_info
or{}self._ticketUsedNum=self._data.lucky_reward.lucky_ticket_total self._luckyGiftRecord=(self._data.lucky_reward and(
self._data.lucky_reward.lucky_reward or self._data.lucky_reward.lucky_reawrd))or{}self:removeNoter()self:addNoter()if
not self._hasRegFixedTimeRefresh then self:push2FixedTimeRefreshData()self._hasRegFixedTimeRefresh=true end end function
initTestData(self)g.mainData.userdata.activity_8years_exchange=103 self._exchangeRecord={}for i,id in ipairs(self._exchangeShopDbReader:getAllIds())
do self._exchangeRecord[tostring(id)]=0 end self._exchangeRecord["2"]=9 self._ticketUsedNum=400 self._luckyGiftRecord={}
for i,id in ipairs(self._luckyGiftDbReader:getAllIds())do self._luckyGiftRecord[tostring(id)]=false end end function
fixedTimeRefreshData(self)end function methodName(self)return g.netConst.CS_ACTIVITYSECRETPASS_GETINFO end function
dispose(self)self:unRegPush()super.dispose(self)end function toString(self)return"ActEightYearsShopData"end function
getOpenSwitchEnums(self)return{}end function initDataDBReader(self)if self._hasInitConfigDBReader then Logger.showTrace(
"已初始化db")return end self._exchangeShopDbReader=g.databaseManager.activityEightYearsExchangeShopReader self._luckyGiftDbReader
=g.databaseManager.activityEightYearsLuckyGiftReader self._hasInitConfigDBReader=true end function initConfigDBReader(
self)local webConfigReader=g.festivalManager:getDb(g.festivalConst.ACTIVITY_8YEARS)if webConfigReader~=nil then self._timeConfig
={}self._timeConfig.startTime=webConfigReader.startTime self._timeConfig.endTime=webConfigReader.endTime self._timeConfig.needOpenTime
=webConfigReader.needOpenTime self._webConfigData=webConfigReader:getRowById(1)self._hasInitConfigDBReader=true end end
function isOpenOnLastDay(self,pId)local openTab=self._webConfigData.seven_open for i,id in ipairs(openTab)do if id==pId
then return true end end return false end function getSortedExchangeShopRewardIds(self)local ids=self._exchangeShopDbReader:getAllIds()
local curMoney=g.mainData.userdata:getActivity_8years_exchange()table.sort(ids,function(idA,idB)local sA=1 local sB=1
local configA=self._exchangeShopDbReader:getRowById(idA)local configB=self._exchangeShopDbReader:getRowById(idB)local
recordA=(self._exchangeRecord and self._exchangeRecord[tostring(idA)])or 0 local recordB=(self._exchangeRecord and self._exchangeRecord[
tostring(idB)])or 0 if recordA==nil then Logger.showTrace("兑换商店记录缺失 id="..idA)elseif recordB==nil then Logger.showTrace(
"兑换商店记录缺失 id="..idB)end if recordA>=configA.exchange_num then sA=3 elseif curMoney<configA.exchange_currency[1][3]then
sA=2 end if recordB>=configB.exchange_num then sB=3 elseif curMoney<configB.exchange_currency[1][3]then sB=2 end if sA==
sB then return idA<idB else return sA<sB end end)return ids end function getExchangeRewardRemainNumById(self,pId)local
config=self._exchangeShopDbReader:getRowById(pId)local remainNum=config.exchange_num-((self._exchangeRecord and self._exchangeRecord[
tostring(pId)])or 0)return remainNum end function getAllLuckRewardDbData(self)local ids=self._luckyGiftDbReader:getAllIds()
local ret={}for i,id in ipairs(ids)do ret[i]=self._luckyGiftDbReader:getRowById(id)end return ret end function
getLuckGiftRequireById(self,pId)if pId==0 then local first=self._luckyGiftDbReader:getRowById(1).score return-first end
local ids=self._luckyGiftDbReader:getAllIds()if pId>ids[#ids]then return-1 end return self._luckyGiftDbReader:getRowById(
pId).score end function hasExchangeRewardCanRecv(self)local curMoney=g.mainData.userdata:getActivity_8years_exchange()
for i,id in ipairs(self._exchangeShopDbReader:getAllIds())do local config=self._exchangeShopDbReader:getRowById(id)if
curMoney>=config.exchange_currency[1][3]then if self:getExchangeRewardRemainNumById(id)>0 then return true end end end
return false end function hasLuckGiftCanRecv(self)for i,data in ipairs(self:getAllLuckRewardDbData())do if self._ticketUsedNum
>=data.score then if not(self._luckyGiftRecord and self._luckyGiftRecord[tostring(data.id)])then return true end else
break end end return false end function addNoter(self)end function removeNoter(self)end function
getExchangeShopRewardSetData(self,pId,pNum)local pNum=pNum or 1 local oldNum=tonumber(self._exchangeRecord[tostring(pId)])or 0 self._exchangeRecord[
tostring(pId)]=oldNum+pNum local dbData=self._exchangeShopDbReader:getRowById(pId)local rewardTable={}for i=1,pNum do
rewardTable[i]=dbData.exchange_item[1]end g.rewardManager:addRewardsByFixTb(rewardTable,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,
rewardTable)g.spendManager:spendByInfo(g.priceTypeConst.EIGHT_YEARS_EXCHANGE,dbData.exchange_currency[1][3]*pNum)end
function getLuckyGiftRewardSetData(self,pId)self._luckyGiftRecord[tostring(pId)]=true local dbData=self._luckyGiftDbReader:getRowById(
pId)local rewardTable=dbData.reward g.rewardManager:addRewardsByFixTb(rewardTable,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,
rewardTable)end function getTimeStrBySec(self,pSec)local timeTable=g.timeUtil:getDateByTime(pSec)local str=string.format(
lang("translate_3757"),timeTable.year,timeTable.month,timeTable.day,timeTable.hour,timeTable.min,timeTable.sec)return
str end function dataTip(self,pStr,pData)if g.openTest then return end local line=
"\t========================== 三国密诏 > replace ==========================\n"local stackInfo="\n\t"..string.trim(string.split(
debug.traceback("",2),"\n")[3]).."\n"line=stackInfo..line:gsub("replace",tostring(pStr))Logger.showTrace(line)if pData
and type(pData)=="table"then print(g.util:tableToString(pData))Logger.showTrace(
"\t====================================================\n\n")end end function mergeTable(pTable,judgeFunc,mergeFunc)if
type(mergeFunc)~="function"or type(pTable)~="table"then return pTable end if judgeFunc==nil then judgeFunc=function(k,v,
tab)for index,data in ipairs(tab)do if data==v then return index end end end end local ret={}for index,v in ipairs(
pTable)do local targetKey=judgeFunc(index,v,ret)if targetKey then mergeFunc(v,ret,targetKey)else if type(v)=="table"then
local temp={}for key,value in pairs(v)do temp[key]=value end ret[#ret+1]=temp else ret[#ret+1]=v end end g.util.dump({v,
ret},lang("translate_4154"))end return ret end end end,true)_R(
"game/modules/activity/actEightYears/actEightYearsInfo/ActEightYearsTurnTableData",function(...)module(...,_SC
"BindableData",_PS)_B(_M,"ctor",2,"methodName",13)function toString(a)return"actEightYearsTurnTableData"end function
parseData(a,b)a:push2FixedTimeRefreshData()g.util.dump(b,"ActEightYearsTurnTableData==========")a.wheel_ticket=b.wheel_ticket
or 10 a.wheel_num=b.wheel_num or 0 a.wheel_reward=b.wheel_reward or{}a.dbItem=g.databaseManager.activityEightYearsTurnTableReader:getRowById(
1)end _B(_M,"getDB",79)function getRecRewardByID(a,b)return a.wheel_reward[tostring(b)]end function setRecRewardByID(a,b)
a.wheel_reward[tostring(b)]=true end function getWheelTicket(a)return a.wheel_ticket end function addWheelTicket(a,b)a.wheel_ticket
=a.wheel_ticket+b end function getWheelNum(a)return a.wheel_num end function setWheelNum(a,b)a.wheel_num=a.wheel_num+b
end function canLottery(a)local b=a.dbItem.luck_draw_num for c=1,#b do local d=a.wheel_reward[tostring(c)]if a.wheel_num
>=b[c]and not d then return true end end return a.wheel_ticket>=a.dbItem.cost[1][3]end end)_R(
"game/modules/activity/actEightYears/exchangeShop/ActEightYearsExchangeShopItem",function(...)module(...,_SU"BaseUI",_PS)
ActEightYearsProxy=_RM"activity.actEightYears.ActEightYearsProxy"ActEightYearsShopData=_RM
"activity.actEightYears.actEightYearsInfo.ActEightYearsShopData"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"ExchangeShopCell=_RM
"activity.actEightYears.exchangeShop.ExchangeShopCell"_B(_M,"ctor",4660,"dataReady",814)function initUI(a)a.panel=g.baseJsonUI:new(
"UI_activity_8years_exchange")a:addChild(a.panel)a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:getUIByName(
"ListView_15"),ExchangeShopCell,116,10,1,480)a.lb_time=a.panel:getUIByName("Label_activityTime")a._timeAdapter=
LessTimeLabelAdapter:new()a._timeAdapter:regInfo(a.lb_time,a.timeChangeCallback,a,a.timeEndCallback,a)a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())a:refreshUI()end _B(_M,"_creatEventTb",533,"createTabSound",533,
"addNoter",2,"removeNoter",2,"createInstance",239,"dispose",2918,"timeChangeCallback",1610,"timeEndCallback",162)
function refreshUI(a)a._listView:resetData(a._dataClass:getSortedExchangeShopRewardIds())local b=g.timeManager:getServerTime()
local c=a._dataClass._timeConfig.endTime if not a._dataClass:isOpenOnLastDay(g.actEightYearsConst.ACTIVITY_EIGHT_SHOP)
then c=c-86400 end a._timeAdapter:setLessTime(c-b)end end)_R(
"game/modules/activity/actEightYears/exchangeShop/ExchangeShopCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ActEightYearsProxy=_RM"activity.actEightYears.ActEightYearsProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"RewardCell=_RM"reward.cell.RewardItem2"TemplateItem=_RS"item.TemplateItem"UNAVAILABLE=1
AVAILABLE=2 SOLDOUT=3 function ctor(a)super.ctor(a)a._proxy=ActEightYearsProxy:ins()a._dataClass=g.mainData.actEightYearsData.shopData
a._level=0 a._rewardPanel={}a._rewardIcon={}a:initCellUI()end function initCellUI(a)a.panel=g.baseJsonUI:new(
"UI_activity_8years_exchangeCell")a:addChild(a.panel)a.lb_cur=a.panel:getUIByName("Label_icon1num1")a.lb_require=a.panel:getUIByName(
"Label_icon1num")a.lb_remainNum=a.panel:getUIByName("Label_num")a.btn_go=a.panel:getUIByName("Button_goto")a.btn_exchange
=a.panel:getUIByName("Button_exchange")a.img_soldOut=a.panel:getUIByName("Image_sellout")a._rewardPanel={}for b=1,2 do a._rewardPanel[
b]=a.panel:getUIByName("Panel_icon"..b)end a.lb_rewardName=a.panel:getUIByName("Label_name")a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())end function _creatEventTb(a)local b={}b["Button_goto"]=function()local
b=a._proxy:getIndexActivityById(g.actEightYearsConst.ACTIVITY_EIGHT_COLOREGG)a._proxy:setCurPageID(b)a._proxy:setActivityID(
g.actEightYearsConst.ACTIVITY_EIGHT_COLOREGG)sendNotification(g.noteConst.NOTE_EIGHT_YERAS_PAGE_CHANGE,{id=g.actEightYearsConst.ACTIVITY_EIGHT_COLOREGG,
index=b})end b["Button_exchange"]=function()local b=g.mainData.userdata:getActivity_8years_exchange()local c=a.data.exchange_currency[
1][3]local d=a._dataClass:getExchangeRewardRemainNumById(a.data.id)if d<=0 then g.alertSuspend:showAlert(lang(
"translate_4195"))return elseif b<c then g.alertSuspend:showAlert(lang("translate_4196"))return end g.moduleManager.open(
g.panelNameConst.actEightYearsMultiExchangePanel,{title=lang("translate_1232"),reward=a.data.exchange_item[1],price=a.data.exchange_currency[
1],initNum=1,calcuUseMax=function()local b=g.mainData.userdata:getActivity_8years_exchange()local c=a.data.exchange_currency[
1][3]local d=math.floor(b/c)local e=a._dataClass:getExchangeRewardRemainNumById(a.data.id)return math.min(d,e)end,cb=
function(b)a._proxy:getExchangeShopRewardRequest(a.data.id,b)end})end return b end function createTabSound(a)local b={}b[
"Button_goto"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_exchange"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function setData(a,b,c)local d=a._dataClass._exchangeShopDbReader:getRowById(b)super.setData(a,d,c)local e=g.mainData.userdata:getActivity_8years_exchange()
local f=a.data.exchange_currency[1][3]a.lb_cur:setText(e)a.lb_require:setText("/"..f)if e<f then a.lb_cur:setColor(ccc3(
233,57,28))else a.lb_cur:setColor(ccc3(128,85,9))end local h=a._dataClass:getExchangeRewardRemainNumById(b)a.lb_remainNum:setText(
h)local i=UNAVAILABLE if h<=0 then i=SOLDOUT elseif e>=f then i=AVAILABLE end a.btn_go:setVisible(i==UNAVAILABLE)a.btn_exchange:setVisible(
i==AVAILABLE)a.img_soldOut:setVisible(i==SOLDOUT)for j=1,2 do if a._rewardIcon[j]then a._rewardIcon[j]:dispose()end end
a._rewardIcon[1]=g.priceIconFactory:createIconByTable(a.data.exchange_currency[1],g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,
false,true)a._rewardPanel[1]:addChild(a._rewardIcon[1])a._rewardPanel[2]:removeAllChildrenWithCleanup(true)a._rewardIcon[
2]=g.priceIconFactory:createIconByTable(a.data.exchange_item[1],g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,
false,true)a._rewardPanel[2]:addChild(a._rewardIcon[2])local k=a.data.exchange_item[1]if k[1]==4 then local l=
TemplateItem:new()l:initData(k[2],k[3])a.lb_rewardName:setText(l.dbItem.name)a.lb_rewardName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
l.dbItem.quality)))elseif k[2]==0 then a.lb_rewardName:setText(g.priceIconFactory:getPriceNameByTypeAndID(k[1],0))local
m=g.priceIconFactory:getPriceQualityByTypeAndID(k[1],0)or 1 a.lb_rewardName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
m)))end g.util.addLabelStrokeHex(a.lb_rewardName,"000000")local n=a.lb_rewardName:getStringLength()if n<15 then a.lb_rewardName:setFontSize(
20)elseif n>=15 and n<18 then a.lb_rewardName:setFontSize(18)elseif n>=18 and n<21 then a.lb_rewardName:setFontSize(16)
end end _B(_M,"addNoter",1,"removeNoter",2)function dispose(a)a:removeNoter()for b,c in ipairs(a._rewardIcon)do c:dispose()
end a._rewardIcon=nil super:dispose()end end)_R("game/modules/activity/actEightYears/exchangeShop/MultiExchangePanel",
function(...)module(...,_SU"BasePanel",_PS)PageNavigator=_RU"PageNavigatorUI"TemplateItem=_RS"item.TemplateItem"
BaseItemIcon=_RS"itemIcon.BaseItemIcon"function ctor(a,b,...)super.ctor(a,b,...)local c={...}local d=c[1]if type(d)~=
"table"then a:abortCtor()return end a.titleText=d.title if false then if a.abortCtor then a:abortCtor()else a._closedDuringCtor
=true end return end a._rewardInfo=d.reward a._priceInfo=d.price a._priceIcon=d.priceIcon a._price=a._priceInfo[3]a._calcuUseMax
=d.calcuUseMax a._initNum=d.initNum a.use_max=d.use_max or 99999 if a._calcuUseMax then a.use_max=a._calcuUseMax()else a.use_max
=a:defaultCalcuMax()end a._max_num=0 a.desc=d.desc or""a._callBack=d.cb a:init()end function init(a)a.panel=g.baseJsonUI:new(
"UI_Shop_Buy")a.lb_title=a.panel:getUIByName("Label_title")a.img_icon=a.panel:getUIByName("Image_icon")a.lb_name=a.panel:getUIByName(
"Label_name")g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))a.lb_have=a.panel:getUIByName("Label_ownNum")a.lb_nums=a.panel:getUIByName(
"Label_num")a.lb_desc=a.panel:getUIByName("Label_todayNum")a.img_price=a.panel:getUIByName("Image_gold")a.lb_totalPrice=
a.panel:getUIByName("Label_costNum")a:addWidget(a.panel)a:setOutSideClose(true)a._pageNavigator=PageNavigator:new()a._pageNavigator:regUI(
a.panel:getUIByName("Button_reduce"),a.panel:getUIByName("Button_add"),a.lb_nums,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)
local b=function(b)a:refreshCurPrice()end a._pageNavigator:addPageChangeCb(b)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(
a:createTabSound())a:setItemInfo(a._rewardInfo)a:setPriceInfo(a._priceInfo,a._priceIcon)end function addItemIcon(a,b)if
a.itemIcon==nil then a.itemIcon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,
false,true)a.img_icon:addChild(a.itemIcon)else a.img_icon:removeChild(a.itemIcon)a.itemIcon=nil a:addItemIcon(b)end end
function setItemInfo(a,b)a:addItemIcon(b)local c={}if b[1]==4 and b[2]~=0 then c=TemplateItem:new()local d=g.mainData.bagData:getNumByTempId(
b[2])c:initData(b[2],d)elseif b[2]==0 then c.dbItem=g.databaseManager.priceIconReader:getRowById(b[1])c.num=a:getPriceNum(
b[1])end if a.titleText then a.lb_title:setText(a.titleText)end a.lb_name:setText(c.dbItem.name)a.lb_name:setColor(ccc3(
g.qualityColourConst.getColourByQualityId(c.dbItem.quality)))a.lb_have:setText(c.num)a.lb_desc:setText(a.desc)if a.desc
==nil or a.desc==""then a.lb_desc:setVisible(false)end a._max_num=a.use_max a._pageNavigator:regPageInfo(a._max_num,1)a._pageNavigator:setCurrentPage(
a._initNum or 1)end function setPriceInfo(a,b,c)local d if c then d=string.format("res/gameImage/priceIcon/%s.png",c)
else d="res/"..g.priceIconFactory:getPriceIconPath(b[1],g.priceTypeConst.TYPE_6)end Logger.showTrace("货币icon："..d)a.img_price:loadTexture(
d)a:refreshCurPrice()end function createTabEvent(a)local b={}b["Button_confirm"]=function()a:useItem()end b[
"Button_cancel"]=function()a:close()end b["Button_add10"]=function(...)a:addTen()end b["Button_reduce10"]=function(...)a:reduceTen()
end b["Button_max"]=function(...)a:max()end b["Button_min"]=function(...)a:min()end return b end function createTabSound(
a)local b={}b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add10"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN b["Button_reduce10"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN b[
"Button_max"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN b["Button_min"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN return b end
function dispose(a)a._pageNavigator=nil if a.itemIcon then a.itemIcon:dispose()end end function getName(a)return g.panelNameConst.actEightYearsMultiExchangePanel
end function addTen(a)a._pageNavigator:setCurrentPage(a._pageNavigator:getCurrentPage()+10)a:refreshCurPrice()end
function reduceTen(a)a._pageNavigator:setCurrentPage(a._pageNavigator:getCurrentPage()-10)a:refreshCurPrice()end
function min(a)a._pageNavigator:setCurrentPage(1)a:refreshCurPrice()end function max(a)a._pageNavigator:setCurrentPage(a._max_num)
a:refreshCurPrice()end function useItem(a)local b=a._pageNavigator:getCurrentPage()if b<=a.use_max then a._callBack(b)
else Logger.showFatal("超出最大使用量")end a:close()end function refreshCurPrice(a)local b=a._pageNavigator:getCurrentPage()a.lb_totalPrice:setText(
a._price*b)Logger.showTrace(string.format("当前总价计算：%d * %d",a._price,b))end function defaultCalcuMax(a)local b=a:getPriceNum(
a._priceInfo[1])local c=math.floor(b/a._price)Logger.showTrace(string.format("可购买的最大数量：%d / %d = %d",b,a._price,c))
return c end function getPriceNum(a,b)local c={}c[g.priceTypeConst.COPPER]=function()return g.mainData.userdata:getCopper()
end c[g.priceTypeConst.GOLD]=function()return g.mainData.userdata:getGoldRecharge()end c[g.priceTypeConst.COPPER_LEVEL]=
function()return g.mainData.userdata:getCopper()*g.mainData.userdata.level end c[g.priceTypeConst.PRESTIGE]=function()
return g.mainData.userdata:getPrestige()end c[g.priceTypeConst.PRESTIGE_LEVEL]=function()return g.mainData.userdata:getPrestige()
*g.mainData.userdata.level end c[g.priceTypeConst.ARENA_COIN]=function()return g.mainData.userdata:getArenaCoin()end c[g.priceTypeConst.EXECUTION]
=function()return g.mainData.userdata:getExecution()end c[g.priceTypeConst.DESTINY_STAR]=function()return g.mainData.userdata:getDestinyStar()
end c[g.priceTypeConst.STONE]=function()return g.mainData.userdata:getStone()end c[g.priceTypeConst.TOWER_COIN]=function()
return g.mainData.userdata:getTowerCoin()end c[g.priceTypeConst.HERO_SOUL]=function()return g.mainData.userdata:getHeroSoul()
end c[g.priceTypeConst.TRADE_COIN]=function()return g.mainData.userdata:getBusinessCoin()end c[g.priceTypeConst.AWAKEARM_COIN]
=function()return g.mainData.userdata:getAwakeArmCoin()end c[g.priceTypeConst.GUILD_CONTRIBUTION]=function()return g.mainData.legionData:getGuildContribute()
end c[g.priceTypeConst.ENERGY]=function()return g.mainData.userdata:getEnergy()end c[g.priceTypeConst.WORLDBOSS]=
function()return g.mainData.userdata:getBossCoin()end c[g.priceTypeConst.REBEL_COIN]=function()return g.mainData.userdata:getRebelCoin()
end c[g.priceTypeConst.VIP_EXP]=function()return g.mainData.userdata:getVipExp()end c[g.priceTypeConst.RECHARGE_ACCUM]=
function()return g.mainData.userdata.gold_recharge_accum_all end c[g.priceTypeConst.FAME]=function()return g.mainData.userdata:getFame()
end c[g.priceTypeConst.PET_COIN]=function()return g.mainData.userdata:getPetCoin()end c[g.priceTypeConst.TEAM_COIN]=
function()return g.mainData.userdata:getWroldTeamCoin()end c[g.priceTypeConst.CROSS_COIN]=function()return g.mainData.userdata:getCrossBattleCoin()
end c[g.priceTypeConst.LORDWAR_COIN]=function()return g.mainData.userdata:getLordwarCoin()end c[g.priceTypeConst.GODARM_COIN]
=function()return g.mainData.userdata:getGodArmCoin()end c[g.priceTypeConst.GODANIMAL_COIN]=function()return g.mainData.userdata:getGodAnimalCoin()
end c[g.priceTypeConst.STAR_SOUL_COIN]=function()return g.mainData.userdata:getStarSoulCoin()end c[g.priceTypeConst.GRAIN]
=function()return g.mainData.userdata:getGrain()end c[g.priceTypeConst.HERO_LEGEND_COIN]=function()return g.mainData.userdata:getHeroLegendCoin()
end c[g.priceTypeConst.LEGEND_BOOK_COIN]=function()return g.mainData.userdata:getLegendBookCoin()end c[g.priceTypeConst.LUCKY_COIN]
=function()return g.mainData.actHappyLotteryData:getLuckyCoin()end c[g.priceTypeConst.HAPPY_LOTTERY_COIN]=function()
return g.mainData.actHappyLotteryData:getHappyLotteryCoin()end c[g.priceTypeConst.GOLDEN_CUP]=function()return g.mainData.actHappyLotteryData:getGoldenCup()
end c[g.priceTypeConst.COPPER_COIN]=function()return g.mainData.actHappyLotteryData:getCopperCup()end c[g.priceTypeConst.POTTERY_COIN]
=function()return g.mainData.actHappyLotteryData:getPotteryCup()end c[g.priceTypeConst.BROCHURE_COIN]=function()return g.mainData.userdata:getBrochureCoin()
end c[g.priceTypeConst.BROCHURE_POINT]=function()return g.mainData.userdata:getBrochurePoint()end c[g.priceTypeConst.HUNT_DEER_COIN]
=function()return g.mainData.userdata:getHuntDeerCoin()end c[g.priceTypeConst.SUPER_CHECK_IN_SCORE]=function()return g.mainData.dayTaskData:getSuperCheckInScore()
end c[g.priceTypeConst.BINGFU_COIN]=function()return g.mainData.userdata:getBingFuCoin()end c[g.priceTypeConst.ITEM]=
function(a)return g.mainData.bagData:getNumByTempId(a)end c[g.priceTypeConst.SPIRIT_COIN]=function(a)return g.mainData.userdata:getSpiritCoin(
a)end c[g.priceTypeConst.DARK_GOLD_COIN]=function()return g.mainData.userdata:getDarkGoldCoin()end c[g.priceTypeConst.BINGSHU_YANBINGYU]
=function()return g.mainData.userdata:getBingshurCoin(num)end c[g.priceTypeConst.GOD_ANIMAL_EXPLORE_COIN]=function()
return g.mainData.userdata:getGodAnimalExploreCoin(num)end c[g.priceTypeConst.CROSS_GUILD_COIN]=function()return g.mainData.userdata:getCrossGuildCoin(
num)end c[g.priceTypeConst.VOUCHER_COIN]=function()return g.mainData.userdata:getVoucherCoin()end c[g.priceTypeConst.HUNSHIXILIAN_COIN]
=function()return g.mainData.userdata:getHunshixilian_coin()end c[g.priceTypeConst.EIGHT_YEARS_SCORE]=function()return g.mainData.userdata:getActivity_8years_score()
end c[g.priceTypeConst.EIGHT_YEARS_EXCHANGE]=function()return g.mainData.userdata:getActivity_8years_exchange()end if c[
b]then return c[b]()else Logger.showTrace("无法获取该类型货币的数量："..b)return 0 end end end)_R(
"game/modules/activity/actEightYears/luckGift/ActEightYearsLuckGiftItem",function(...)module(...,_SU"BaseUI",_PS)
ActEightYearsProxy=_RM"activity.actEightYears.ActEightYearsProxy"ActEightYearsShopData=_RM
"activity.actEightYears.actEightYearsInfo.ActEightYearsShopData"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"LuckGiftCell=_RM
"activity.actEightYears.luckGift.LuckGiftCell"_B(_M,"ctor",4660,"dataReady",814)function initUI(a)a.panel=g.baseJsonUI:new(
"UI_activity_8years_giftgiving")a:addChild(a.panel)a.img_icon=a.panel:getUIByName("Image_icon")a.lb_costNum=a.panel:getUIByName(
"Label_num")a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:getUIByName("ListView_3"),
LuckGiftCell,100,0,1,550)a.lb_time=a.panel:getUIByName("Label_time")a._timeAdapter=LessTimeLabelAdapter:new()a._timeAdapter:regInfo(
a.lb_time,a.timeChangeCallback,a,a.timeEndCallback,a)a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:createTabSound())
a:refreshUI()end _B(_M,"_creatEventTb",533,"createTabSound",533,"addNoter",2,"removeNoter",2,"createInstance",239,
"dispose",2918)function timeChangeCallback(a,b)local c=g.timeUtil:getDayTimeStringBySecond(b)return lang("ui_50")..c end
_B(_M,"timeEndCallback",162)function refreshUI(a)a.lb_costNum:setText(a._dataClass._ticketUsedNum)a._listView:resetData(
a._dataClass:getAllLuckRewardDbData())local b=g.timeManager:getServerTime()local c=a._dataClass._timeConfig.endTime if
not a._dataClass:isOpenOnLastDay(g.actEightYearsConst.ACTIVITY_EIGHT_GIFT)then c=c-86400 end a._timeAdapter:setLessTime(
c-b)end end)_R("game/modules/activity/actEightYears/luckGift/LuckGiftCell",function(...)module(...,_SU"BaseListViewCell",
_PS)ActEightYearsProxy=_RM"activity.actEightYears.ActEightYearsProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"RewardCell=_RM"reward.cell.RewardItem2"UNAVAILABLE=1 AVAILABLE=2 SOLDOUT=3 function ctor(a)
super.ctor(a)a._proxy=ActEightYearsProxy:ins()a._dataClass=g.mainData.actEightYearsData.shopData a._listView=nil a._btnTab
={}a:initCellUI()end function initCellUI(a)a.panel=g.baseJsonUI:new("UI_activity_8years_giftgivingCell")a:addChild(a.panel)
a.progressBar_score=a.panel:getUIByName("ProgressBar_rate")a.lb_score=a.panel:getUIByName("Label_ratenum")a.img_available
=a.panel:getUIByName("Image_givedian")a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:getUIByName(
"ListView_3"),nil,80,5,1,80)a._listView:regCellCreater(function()local b=a._listView:getCellByCellTypeFromPool(
"RewardCell")if b~=nil then return b end b=RewardCell:new(4)b:setCellType("RewardCell")return b end,a)a._btnTab[
UNAVAILABLE]=a.panel:getUIByName("Label_noget")a._btnTab[AVAILABLE]=a.panel:getUIByName("Button_get")a._btnTab[SOLDOUT]=
a.panel:getUIByName("Image_inget")g.util.addLabelStrokeHex(a.panel:getUIByName("Label_get"),"b24e1c",2)g.util.addLabelStrokeHex(
a.panel:getUIByName("Label_noget"),"b97a00",2)a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:createTabSound())
end function _creatEventTb(a)local b={}b["Button_get"]=function()if a._dataClass._luckyGiftRecord[tostring(a.data.id)]
then g.alertSuspend:showAlert(lang("activity_binding_reward"))return elseif a._dataClass._ticketUsedNum<a.data.score
then g.alertSuspend:showAlert(lang("translate_4095"))return end a._proxy:getLuckyGiftRewardRequest(a.data.id)end return
b end _B(_M,"createTabSound",1945)function setData(a,b,c)super.setData(a,b,c)a._listView:resetData(a.data.reward)a.lb_score:setText(
a.data.score)local d=a._dataClass._ticketUsedNum local e=a._dataClass:getLuckGiftRequireById(a.data.id-1)local f=a._dataClass:getLuckGiftRequireById(
a.data.id+1)local g=0 local h=1 local i=(e+a.data.score)/2 if d<i then g=0 elseif d==a.data.score then g=50 else if f==-
1 then h=a.data.score+(a.data.score-i)g=(d-i)/(h-i)*100 else h=(f+a.data.score)/2 if a.data.id==1 and d<=a.data.score
then g=d/a.data.score*50 else g=(d-i)/(h-i)*100 end end end a.progressBar_score:setVisible(true)a.progressBar_score:setPercent(
g)a.img_available:setVisible(d>=a.data.score)local j=UNAVAILABLE if a._dataClass._luckyGiftRecord[tostring(a.data.id)]
then j=SOLDOUT elseif d>=a.data.score then j=AVAILABLE end for k,l in ipairs(a._btnTab)do l:setVisible(k==j)end end _B(
_M,"addNoter",1,"removeNoter",2,"dispose",1880)end)_R(
"game/modules/activity/actEightYears/luckyEgg/ActEightYearsLuckEggBatchBuyPanel",function(...)module(...,_SU
"BatchBuyPanel",_PS)ActEightYearsProxy=_RM"activity.actEightYears.ActEightYearsProxy"function ctor(a,b,c)super.ctor(a)if
type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.proxy=
ActEightYearsProxy:ins()a.curBuyTicket=c.curBuyTicket a.ticketCost=c.ticketCost local d=c.ticketCost local e=#c.ticketCost
local f=g.mainData.bagData:getNumByTempId(d[1][1])local h=g.mainData.actEightYearsData.luckEggData:eggUseTicket()a._id=h[
1]a._canBuyNum=e-a.curBuyTicket a._priceType=d[1][1]a._priceNum=d[a.curBuyTicket+1][3]a._priceId=c.priceId or 0 a._rewardData
=h a._notLimit=e-a.curBuyTicket a._itemType=h[1]a._itemTid=h[2]a._itemNum=h[3]a.flag=c.flag a:init()end function
initPanelData(a)super.initPanelData(a)end _B(_M,"setTodayBuyLabel",5033)function getBuyNums(a)local b=0 local c=0 local
d,e=g.spendManager:checkIsEnoughByInfo(a._priceType,0,false)for f,h in ipairs(a.ticketCost)do if f>a.curBuyTicket and(e-
c)>=h[3]then c=c+h[3]b=b+1 end end return b,c end function getCostByNums(a,b)local c=0 local d=0 for e,f in ipairs(a.ticketCost)
do if e>a.curBuyTicket and d<b then d=d+1 c=c+f[3]end end return c end function buy(a)local b=a._pageNavigator:getCurrentPage()
local c,d=a:getBuyNums()local e=a:getCostByNums(b)if c<=0 then return g.alertSuspend:showAlert(lang("world_team_23"))end
if a:getBuyTimes()<=0 then return g.alertSuspend:showAlert(lang("boss_33"))end a.proxy:sendBuyTicket(a._id,b,e,function()
a:close()end)end function setPriceStatus(a,b)super.setPriceStatus(a,b)local c=a:getCostByNums(b)a.label_costNum:setText(
c)end function getName(a)return g.panelNameConst.actEightYearsLuckEggBatchBuyPanel end end)_R(
"game/modules/activity/actEightYears/luckyEgg/ActEightYearsLuckEggItem",function()return function(...)module(...,seeall(
"ui.BaseUI"),package.seeall)numberLabel=require("ui.BaseNumberImage")ActEightYearsProxy=require(
"game.modules.activity.actEightYears.ActEightYearsProxy")LessTimeLabelAdapter=require("ui.LessTimeLabelAdapter")function
ctor(self,options,data)super.ctor(self,options)self.parent=data.parent self.proxy=ActEightYearsProxy:ins()self:dataReady()
end function dataReady(self)self:initData()self:initLayout()self:initCheckBox()self:initTimer()self:refreshUI()self:addNoter()
end function initData(self)self.winNums={1,4,1}self.playNums=g.mainData.actEightYearsData.luckEggData:getDrawTimes()self.itemList
=g.mainData.actEightYearsData.luckEggData:getItemData()end function initLayout(self)self.panel=g.baseJsonUI:new(
"UI_activity_8years_luck")self:addChild(self.panel)self.Label_scorenum=self.panel:getUIByName("Label_scorenum")self.Label_luckdrawnum
=self.panel:getUIByName("Label_luckdrawnum")self.Label_time=self.panel:getUIByName("Label_goaltime")self.Button_luckdraw
=self.panel:getUIByName("Button_luckdraw")self.CheckBox_tiaoguo=self.panel:getUIByName("CheckBox_gou")self.CheckBox_onoff
=self.panel:getUIByName("CheckBox_onoff")self.Panel_goalcion=self.panel:getUIByName("Panel_goalcion")self.Label_goalMS=
self.panel:getUIByName("Label_goalMS")self.Panel_lingqu=self.panel:getUIByName("Panel_lingqu")self.Image_ylingqu=self.panel:getUIByName(
"Image_yiling")self.ProgressBar_goal=self.panel:getUIByName("ProgressBar_goal")self.Label_JDnum=self.panel:getUIByName(
"Label_JDnum")self.Image_score=self.panel:getUIByName("Image_score")self.Image_luckdraw=self.panel:getUIByName(
"Image_luckdraw")local eggUseTicket=g.mainData.actEightYearsData.luckEggData:eggUseTicket()local ticketIconPath=nil if
eggUseTicket and eggUseTicket[1]==g.priceTypeConst.ITEM and eggUseTicket[2]then local tpl=g.priceIconFactory.TemplateItem:new()
tpl:initData(eggUseTicket[2],1)if tpl.dbItem and tpl.dbItem.icon_small then ticketIconPath=string.format("%s%s.png",g.resPathConst.Icon,
tpl.dbItem.icon_small)end end ticketIconPath=ticketIconPath or g.priceIconFactory:getPriceIconPath(eggUseTicket and
eggUseTicket[1]or g.priceTypeConst.GOLD)self.Image_score:loadTexture(ticketIconPath)self.Image_luckdraw:loadTexture(
ticketIconPath)self.Label_onnum=self.panel:getUIByName("Label_onnum")self.Label_animation=self.panel:getUIByName(
"Label_animation")self.Panel_crop=self.panel:getUIByName("Panel_crop")self.scrollCells={}for i=1,#self.itemList do local
cell=self:createCell(i)self.scrollCells[i]=cell cell:setPosition(ccp(165*(i-1)+180,0))self.Panel_crop:addChild(cell)end
local strokeList={{self.Label_goalMS,"ec5e00"},{self.Label_onnum,"ec5e00"},{self.Label_animation,"812611"},{self.Label_luckdrawnum,
"812611"}}for i,v in ipairs(strokeList)do g.util.addLabelStrokeHex(v[1],v[2])end self.panel:addEvent(self:createTabEvent())
self.panel:addTouchBeginSoundMap(self:createTabSound())end function initTimer(self)local time=g.mainData.actEightYearsData.luckEggData:getCollectItemTime()
self.Label_time:setText(g.timeUtil:getTimeString(time))self:removeTime()self._timeLblAdapter=LessTimeLabelAdapter:new()
self._timeLblAdapter:regInfo(self.Label_time,self._lessTimerChangeFunc,self,self._lessTimerComplete,self)self._timeLblAdapter:setLessTime(
time)end function _lessTimerChangeFunc(self,sec)local str=""if not g.mainData.actEightYearsData:isOpen(true)then return
"00:00:00"end return(str..g.timeUtil:getTimeString(sec))end function _lessTimerComplete(self)end function removeTime(
self)if self._timeLblAdapter then self._timeLblAdapter:dispose()self._timeLblAdapter=nil end end function initCheckBox(
self)local function callCheckBox(sender,eventType)if eventType==CHECKBOX_STATE_EVENT_SELECTED then self.proxy.passAction
=true elseif eventType==CHECKBOX_STATE_EVENT_UNSELECTED then self.proxy.passAction=false end self.CheckBox_tiaoguo:setSelectedState(
self.proxy.passAction)end self.CheckBox_tiaoguo:setSelectedState(self.proxy.passAction)self.CheckBox_tiaoguo:addEventListenerCheckBox(
callCheckBox)local function callCheckOffBox(sender,eventType)if eventType==CHECKBOX_STATE_EVENT_SELECTED then self.playNums
=10 elseif eventType==CHECKBOX_STATE_EVENT_UNSELECTED then self.playNums=1 end local eggUseTicket=g.mainData.actEightYearsData.luckEggData:eggUseTicket()[
3]self.Label_luckdrawnum:setText(string.format("X%d",eggUseTicket*self.playNums))self.Label_onnum:setText(string.format(
lang("translate_1304"),self.playNums))self.CheckBox_onoff:setSelectedState(self.playNums>1)end self.CheckBox_onoff:setSelectedState(
self.playNums>1)self.CheckBox_onoff:addEventListenerCheckBox(callCheckOffBox)end function createCell(self,index)local
cell=Widget:create()local mul=3 local rewardList=self.itemList[index].prize_rewards local listNum=#rewardList for i=1,#
rewardList*4 do local realIndex=math.floor((i-math.floor((i-1)/listNum)*listNum)%(listNum+1))local icon=g.priceIconFactory:createIconByTable(
rewardList[realIndex],g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)icon:setAnchorPoint(ccp(
0.5,0.5))icon:setPosition(ccp(0,(i-1)*105))cell:addChild(icon)end return cell end function startScroll(self,reward)self.Button_luckdraw:setTouchEnabled(
false)self.parent.Panel_zhezhao:setTouchEnabled(true)changeFruitCallBack=function(senter)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,
reward)self.Button_luckdraw:setTouchEnabled(true)self.parent.Panel_zhezhao:setTouchEnabled(false)end for i=1,#self.scrollCells
do self.scrollCells[i]:stopAllActions()self.scrollCells[i]:setPositionY(0)local time=2+(i-1)*0.3 local rewardList=self.itemList[
i].prize_rewards local listNum=#rewardList local moveDistance=(self.winNums[i]-2+2*listNum)*105 local moveby=CCMoveBy:create(
time,ccp(0,-moveDistance))if self.proxy.passAction then self.scrollCells[i]:setPositionY(-moveDistance)else self.scrollCells[
i]:runAction(CCEaseExponentialInOut:create(moveby))end end local delayTime=3 if self.proxy.passAction then delayTime=0.5
end local array=CCArray:create()local delay=CCDelayTime:create(delayTime)local callfun=CCCallFuncN:create(
changeFruitCallBack)array:addObject(delay)array:addObject(callfun)local seq=CCSequence:create(array)self.panel:runAction(
seq)end function drawEggCallBack(self)local delay=function(winNums,reward)self.winNums=winNums self.scrollSoundHandle=
AudioEngine.playEffectByID(456)self:startScroll(reward)end self.proxy:sendLuckDraw(self.playNums,delay)end function
refreshUI(self)local curDay=g.mainData.actEightYearsData:getCurActDay()local item=g.mainData.actEightYearsData.luckEggData:getGiftItemByDay(
curDay)local curItemNum=g.mainData.actEightYearsData.luckEggData:getLuckGift()local ticket=g.mainData.actEightYearsData.luckEggData:getTicket()
local eggUseTicket=g.mainData.actEightYearsData.luckEggData:eggUseTicket()[3]self.Panel_goalcion:removeAllChildren()
local size=self.Panel_goalcion:getContentSize()local icon=g.priceIconFactory:createIconByTable(item.item,g.priceTypeConst.TYPE_9,
true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)icon:setAnchorPoint(ccp(0.5,0.5))icon:setPosition(ccp(size.width/2,size.height
/2))self.Panel_goalcion:addChild(icon)self.Label_goalMS:setText(string.format(lang("translate_4194"),item.limitNum))self.Label_JDnum:setText(
string.format("%d/%d",curItemNum,item.limitNum))self.ProgressBar_goal:setPercent(curItemNum/item.limitNum*100)self.Label_scorenum:setText(
ticket)self.Label_luckdrawnum:setText(string.format("X%d",eggUseTicket*self.playNums))self.Label_onnum:setText(string.format(
lang("translate_1304"),self.playNums))local isRec=g.mainData.actEightYearsData.luckEggData:getRewardRec()self.Panel_lingqu:setVisible(
curItemNum>=item.limitNum and not isRec)self.Image_ylingqu:setVisible(isRec)local time=g.mainData.actEightYearsData.luckEggData:getCollectItemTime()
if self._timeLblAdapter then self._timeLblAdapter:setLessTime(time)end end function addNoter(self)end function
removeNoter(self)end function linkChangeShop(self)local index=self.proxy:getIndexActivityById(g.actEightYearsConst.ACTIVITY_EIGHT_SHOP)
self.proxy:setCurPageID(index)self.proxy:setActivityID(g.actEightYearsConst.ACTIVITY_EIGHT_SHOP)sendNotification(g.noteConst.NOTE_EIGHT_YERAS_PAGE_CHANGE,{
id=g.actEightYearsConst.ACTIVITY_EIGHT_SHOP,index=index})end function createTabEvent(self)local tab={}tab["Button_score"]
=function()self.proxy:buyTicket()end tab["Button_exchange"]=function()self:linkChangeShop()end tab["Button_luckdraw"]=
function()self:drawEggCallBack()end tab["Panel_lingqu"]=function()self.proxy:sendRecReward()end return tab end function
createTabSound(self)local tab={}tab["Button_score"]=g.soundConst.SOUND_UI_NORMAL_BACK tab["Button_exchange"]=g.soundConst.SOUND_UI_NORMAL_BACK
tab["Button_luckdraw"]=g.soundConst.SOUND_UI_NORMAL_BACK tab["Panel_lingqu"]=g.soundConst.SOUND_UI_NORMAL_BACK return
tab end function dispose(self)self:removeNoter()self:removeTime()super.dispose(self)end function createInstance(self)
return Layout:create()end end end,true)_R("game/modules/activity/actEightYears/party/ActEightYearsPartyItem",function(
...)module(...,_SU"BaseUI",_PS)ActEightYearsProxy=_RM"activity.actEightYears.ActEightYearsProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"PartyCell=_RM
"activity.actEightYears.party.PartyCell"function ctor(a,b,c)super.ctor(a)a._proxy=ActEightYearsProxy:ins()a._dataClass=g.mainData.actEightYearsData.baseData
a._listView=nil a._icon=nil a._timeAdapter=nil a:dataReady()end _B(_M,"dataReady",814)function initUI(a)a.panel=g.baseJsonUI:new(
"UI_activity_8years_banquet")a:addChild(a.panel)a.lb_level=a.panel:getUIByName("Label_progressnum")a.lb_progress=a.panel:getUIByName(
"Label_num")a.progressBar_score=a.panel:getUIByName("ProgressBar_4")a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(
a.panel:getUIByName("ListView_5"),PartyCell,100,0,1,600)a.lb_curNum=a.panel:getUIByName("Label_10")a.img_icon=a.panel:getUIByName(
"Image_TJicon")a.lb_time=a.panel:getUIByName("Label_activityTime")a._timeAdapter=LessTimeLabelAdapter:new()a._timeAdapter:regInfo(
a.lb_time,a.timeChangeCallback,a,a.timeEndCallback,a)a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:createTabSound())
a:refreshUI()end function _creatEventTb(a)local b={}b["Button_TJ"]=function()local b=a._dataClass:getPartyItemNum(true)
if b<=0 then g.alertSuspend:showAlert(lang("arm_advance_less_items"))return end local c=a._dataClass._partyDbReader.requireItemInfo
g.moduleManager.open(g.panelNameConst.baseItemBatchUsePanel2,{data=c[2],cb=function(c)local d=a._dataClass._webConfigData.egg_num
if c>d then g.alertSuspend:showAlert(lang("translate_4198"))return end local e=function()g.moduleManager.close(g.panelNameConst.baseItemBatchUsePanel2)
a.lb_curNum:setText(b-c)end a._proxy:submitPartyItemRequest(c,e)end,calcuUseMax=function()local b=a._dataClass._webConfigData.egg_num
return math.min(g.mainData.bagData:getNumByTempId(c[2]),b)end,desc=lang("ui_4776"),btnText=lang("translate_4199")})end
return b end function createTabSound(a)local b={}b["Button_TJ"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end _B(_M,
"addNoter",2,"removeNoter",2,"createInstance",239)function dispose(a)a:removeNoter()a._listView:dispose()if a._icon then
a._icon:dispose()end a._timeAdapter:dispose()super:dispose()end _B(_M,"timeChangeCallback",1610,"timeEndCallback",162)
function refreshUI(a)local b,c,d=a._dataClass:getPartyProgress()a.lb_level:setText(d)a.lb_progress:setText(string.format(
"%s/%s",a.dealToWanStr(b),a.dealToWanStr(c)))a.progressBar_score:setPercent(100*b/c)a._listView:resetData(a._dataClass:getSortedPartyRewardIds())
local e=a._dataClass._partyDbReader.requireItemInfo local f=a._dataClass:getPartyItemNum(true)a.lb_curNum:setText(f)if a._icon
then a._icon:dispose()end local h=g.timeManager:getServerTime()local i=a._dataClass._timeConfig.endTime if not a._dataClass:isOpenOnLastDay(
g.actEightYearsConst.ACTIVITY_EIGHT_FEAST)then i=i-86400 end a._timeAdapter:setLessTime(i-h)end function dealToWanStr(a)
if a==nil then return lang("translate_4200")end local b=a%100 if b>=5 then b=1 else b=0 end local c=a/1000+b return
string.format(lang("translate_4201"),math.floor(c/10),c%10)end end)_R(
"game/modules/activity/actEightYears/party/PartyCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ActEightYearsProxy=_RM"activity.actEightYears.ActEightYearsProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"RewardCell=_RM"reward.cell.RewardItem2"function ctor(a)super.ctor(a)a._proxy=
ActEightYearsProxy:ins()a._dataClass=g.mainData.actEightYearsData.baseData a._listView=nil a._level=0 a:initCellUI()end
function initCellUI(a)a.panel=g.baseJsonUI:new("UI_activity_8years_banquetCell")a:addChild(a.panel)a.lb_level=a.panel:getUIByName(
"Label_banquetnum")a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:getUIByName("ListView_6"),nil,
80,5,1,80)a._listView:regCellCreater(function()local b=a._listView:getCellByCellTypeFromPool("RewardCell")if b~=nil then
return b end b=RewardCell:new(4)b:setCellType("RewardCell")return b end,a)a.btn_recv=a.panel:getUIByName(
"Button_banquet")a.img_finish=a.panel:getUIByName("Image_getin")a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(
a:createTabSound())end function _creatEventTb(a)local b={}b["Button_banquet"]=function()Logger.showTrace("领取宴会奖励 "..a._level)
if a._dataClass._totalPartyScore<a._dataClass:getPartyLevelScoreTotalRequire(a._level)then g.alertSuspend:showAlert(lang(
"translate_4197"))a.btn_recv:setTouchEnabled(false)return end a._proxy:getPartyRewardRequest(a._level)end return b end
function createTabSound(a)local b={}b["Button_banquet"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function setData(
a,b,c)a._level=b local d=a._dataClass._partyDbReader.partyRewardTab[b]super.setData(a,d,c)a.lb_level:setText(a._level)a._listView:resetData(
d)local e=a._dataClass:getPartyLevelScoreTotalRequire(a._level)Logger.showTrace(string.format("宴会等级 %d 所需积分：%d/%d",a._level,
a._dataClass._totalPartyScore,e))if a._dataClass._totalPartyScore>=e then g.util:shader(a.btn_recv,0)a.btn_recv:setTouchEnabled(
true)else g.util:shader(a.btn_recv,1)a.btn_recv:setTouchEnabled(false)Logger.showTrace("领不了")end local f=a._dataClass._partyRewardRecord[
tostring(a._level)]a.btn_recv:setVisible(not f)a.img_finish:setVisible(f)end _B(_M,"addNoter",1,"removeNoter",2,
"dispose",1880)end)_R("game/modules/activity/actEightYears/pass/ActEightYearsPassItem",function()return function(...)
module(...,seeall("ui.BaseUI"),package.seeall)ActEightYearsProxy=require(
"game.modules.activity.actEightYears.ActEightYearsProxy")ListViewWithBaseCellAdapter=require(
"ui.ListViewWithBaseCellAdapter")LessTimeLabelAdapter=require("ui.LessTimeLabelAdapter")PassRewardCell=require(
"game.modules.activity.actEightYears.pass.PassRewardCell")ActEightYearsBaseData=require(
"game.modules.activity.actEightYears.actEightYearsInfo.ActEightYearsBaseData")function ctor(self,options,arg)super.ctor(
self)self._proxy=ActEightYearsProxy:ins()self._dataClass=g.mainData.actEightYearsData.baseData self._listView=nil self._curAvailableRewardTab
={}self:dataReady()end function dataReady(self)self:initUI()self:addNoter()end function initUI(self)self.panel=g.baseJsonUI:new(
"UI_activity_8years_maintap")self:addChild(self.panel)self.lb_priceRare=self.panel:getUIByName("Label_buy")self.btn_buyRare
=self.panel:getUIByName("Button_buy")self.lb_finishedRare=self.panel:getUIByName("Label_YGM")self.lb_priceSuper=self.panel:getUIByName(
"Label_buy1")self.btn_buySuper=self.panel:getUIByName("Button_buy1")self.lb_finishedSuper=self.panel:getUIByName(
"Label_YGM1")self._listView=ListViewWithBaseCellAdapter:new()self._listView:regUI(self.panel:getUIByName("ListView_22"),
PassRewardCell,120,0,1,680)self.lb_time=self.panel:getUIByName("Label_activityTime")if self.lb_time then self.lb_time:setPositionX(
self.lb_time:getPositionX()+24)end self._timeAdapter=LessTimeLabelAdapter:new()self._timeAdapter:regInfo(self.lb_time,
self.timeChangeCallback,self,self.timeEndCallback,self)self.panel:addEvent(self:_creatEventTb())self.panel:addTouchBeginSoundMap(
self:createTabSound())self:refreshUI()end function _creatEventTb(self)local eventInfoTable={}eventInfoTable["Button_buy"]
=function()if self._dataClass:isVip(2)then g.alertSuspend:showAlert(lang("translate_4156"))return end g.moduleManager.open(
g.panelNameConst.actEightYearsRechargeConfirmPanel,2)end eventInfoTable["Button_buy1"]=function()if self._dataClass:isVip(
3)then g.alertSuspend:showAlert(lang("translate_4156"))return end g.moduleManager.open(g.panelNameConst.actEightYearsRechargeConfirmPanel,
3)end eventInfoTable["Button_score"]=function()local index=self._proxy:getIndexActivityById(g.actEightYearsConst.ACTIVITY_EIGHT_GIFTTASK)
self._proxy:setCurPageID(index)self._proxy:setActivityID(g.actEightYearsConst.ACTIVITY_EIGHT_GIFTTASK)sendNotification(g.noteConst.NOTE_EIGHT_YERAS_PAGE_CHANGE,{
id=g.actEightYearsConst.ACTIVITY_EIGHT_GIFTTASK,index=index})end eventInfoTable["Button_receive"]=function()if#self._curAvailableRewardTab
<1 then g.alertSuspend:showAlert(lang("translate_1853"))return end self._proxy:getPassRewardRequest(self._curAvailableRewardTab,
function()self:refreshUI()end)end return eventInfoTable end function createTabSound(self)local tab={}tab["Button_buy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Button_score"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_receive"]=g.soundConst.SOUND_UI_NORMAL_CLICK return
tab end function addNoter(self)end function removeNoter(self)end function createInstance(self)return Layout:create()end
function dispose(self)self:removeNoter()self._listView:dispose()self._timeAdapter:dispose()super:dispose()end function
timeChangeCallback(self,sec)local timeStr=g.timeUtil:getDayTimeStringBySecond(sec)return timeStr end function
timeEndCallback(self)self:refreshUI()end function refreshUI(self,pIsChangePage)self._dataClass:refreshMaxUnlockedPassRewardId()
self:refreshAllAvailableReward()local rechargeData=self._dataClass._rechargeDbReader:getRowById(2)local isVip=self._dataClass:isVip(
2)self.lb_priceRare:setText(string.format(lang("translate_3118"),rechargeData.price))self.lb_priceRare:setVisible(not
isVip)self.lb_finishedRare:setVisible(isVip)if isVip then g.util:shader(self.btn_buyRare,1)else g.util:shader(self.btn_buyRare,
0)end rechargeData=self._dataClass._rechargeDbReader:getRowById(3)isVip=self._dataClass:isVip(3)self.lb_priceSuper:setText(
string.format(lang("translate_3118"),rechargeData.price))self.lb_priceSuper:setVisible(not isVip)self.lb_finishedSuper:setVisible(
isVip)if isVip then g.util:shader(self.btn_buySuper,1)else g.util:shader(self.btn_buySuper,0)end local ids=self._dataClass:getAllPassRewardId()
self._listView:resetData(ids)if pIsChangePage==true then local lastId=ids[#ids]local temp=1/lastId local percent=self._dataClass._maxUnlockedPassRewardId
/lastId-temp/2 if percent<temp then percent=0 end self._listView:jumpToPercent(math.max(0,percent*100))end self.panel:getUIByName(
"Button_receive"):setVisible(#self._curAvailableRewardTab>0)local now=g.timeManager:getServerTime()local endTime=self._dataClass._timeConfig.endTime
if not self._dataClass:isOpenOnLastDay(g.actEightYearsConst.ACTIVITY_EIGHT_WARWAND)then endTime=endTime-86400 end self._timeAdapter:setLessTime(
endTime-now)end function refreshAllAvailableReward(self)local ids=self._dataClass:getAllPassRewardId()self._curAvailableRewardTab
={}for i,id in ipairs(ids)do if id>self._dataClass._maxUnlockedPassRewardId then break else local record=(self._dataClass._passRewardRecord
and self._dataClass._passRewardRecord[id])or{}if(not record.normal)or(not record.rare and self._dataClass:isVip(2))or(
not record.super and self._dataClass:isVip(3))then local temp={}temp.id=id temp.type={}if not record.normal then table.insert(
temp.type,1)end if not record.rare and self._dataClass:isVip(2)then table.insert(temp.type,2)end if not record.super and
self._dataClass:isVip(3)then table.insert(temp.type,3)end table.insert(self._curAvailableRewardTab,temp)end end end end
end end,true)_R("game/modules/activity/actEightYears/pass/PassRewardCell",function(...)module(...,_SU"BaseListViewCell",
_PS)ActEightYearsProxy=_RM"activity.actEightYears.ActEightYearsProxy"function ctor(a)super.ctor(a)a._proxy=
ActEightYearsProxy:ins()a._dataClass=g.mainData.actEightYearsData.baseData a._normalRewardIcon={}a._advancedRewardIcon={}
a._superRewardIcon={}a:initCellUI()end function initCellUI(a)a.panel=g.baseJsonUI:new("UI_activity_8years_mainCell")a:addChild(
a.panel)a.progressBar_score=a.panel:getUIByName("ProgressBar_JD")a.img_dot1=a.panel:getUIByName("Image_dot1")a.img_dot2=
a.panel:getUIByName("Image_dot2")a.lb_score=a.panel:getUIByName("Label_score")a._normalRewardPanel={}a._normalRewardPanel[
1]=a.panel:getUIByName("Panel_pt1")a._advancedRewardPanel={}for b=1,2 do a._advancedRewardPanel[b]=a.panel:getUIByName(
"Panel_jj"..b)end a._superRewardPanel={}for c=1,2 do a._superRewardPanel[c]=a.panel:getUIByName("Panel_tj"..c)end a._rewardRcvPanel
={}a._rewardLockPanel={}for d=1,3 do a._rewardRcvPanel[d]=a.panel:getUIByName("Panel_receive"..d)a._rewardRcvPanel[d]:setTouchEnabled(
false)a._rewardRcvPanel[d]:setVisible(false)a._rewardLockPanel[d]=a.panel:getUIByName("Panel_lock"..d)a._rewardLockPanel[
d]:setTouchEnabled(false)end a._recvIcon={a.panel:getUIByName("Image_goupt1")}for e=1,2 do a._recvIcon[e+1]=a.panel:getUIByName(
"Image_goujj"..e)a._recvIcon[e+3]=a.panel:getUIByName("Image_goutj"..e)end a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(
a:createTabSound())end function _creatEventTb(a)local b={}b["Panel_receive1"]=function()local b={}b[1]={id=a.data.id,
type={1}}a._proxy:getPassRewardRequest(b)end b["Panel_receive2"]=function()if not a._dataClass:isVip(2)then g.alertSuspend:showAlert(
lang("translate_4202"))return end local b={}b[1]={id=a.data.id,type={2}}a._proxy:getPassRewardRequest(b)end b[
"Panel_receive3"]=function()if not a._dataClass:isVip(3)then g.alertSuspend:showAlert(lang("translate_4203"))return end
local b={}b[1]={id=a.data.id,type={3}}a._proxy:getPassRewardRequest(b)end return b end _B(_M,"createTabSound",4394)
function setData(a,b,c)local d=a._dataClass:getPassRewardInfoById(b)super.setData(a,d,c)a.lb_score:setText(a.data.score)
local e=g.mainData.userdata:getActivity_8years_score()local f=a._dataClass:getPassRewardRequireById(b-1)local h=a._dataClass:getPassRewardRequireById(
b+1)local i=0 local j=1 local k=(f+a.data.score)/2 if e<k then i=0 elseif e==a.data.score then i=50 else if h==-1 then j
=a.data.score+(a.data.score-k)i=(e-k)/(j-k)*100 else j=(h+a.data.score)/2 if b==1 and e<=a.data.score then i=e/a.data.score
*50 else i=(e-k)/(j-k)*100 end end end a.progressBar_score:setPercent(i)a:clearWidgetTable(a._normalRewardIcon)a._normalRewardIcon
={}a:clearWidgetTable(a._advancedRewardIcon)a._advancedRewardIcon={}a:clearWidgetTable(a._superRewardIcon)a._superRewardIcon
={}for l=1,2 do if a.data.common_reward[l]then local m=g.priceIconFactory:createIconByTable(a.data.common_reward[l],4,
true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a._normalRewardIcon[l]=m a._normalRewardPanel[l]:addChild(m)end if a.data.advanced_reward[
l]then local n=g.priceIconFactory:createIconByTable(a.data.advanced_reward[l],4,true,g.priceTypeConst.TIPS_TYPE_CLICK,
false,true)a._advancedRewardIcon[l]=n a._advancedRewardPanel[l]:addChild(n)end if a.data.super_reward[l]then local o=g.priceIconFactory:createIconByTable(
a.data.super_reward[l],4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a._superRewardIcon[l]=o a._superRewardPanel[l]:addChild(
o)end end local p=a._dataClass:getPassRewardStateById(b)for q=1,3 do a._rewardLockPanel[q]:setVisible(p[q]==a._dataClass.UNAVAILABLE)
a._rewardRcvPanel[q]:setVisible(p[q]==a._dataClass.AVAILABLE)a._rewardRcvPanel[q]:setTouchEnabled(p[q]==a._dataClass.AVAILABLE)
if q==1 then a._recvIcon[1]:setVisible(p[q]==a._dataClass.RECEIVED)elseif q==2 then a._recvIcon[2]:setVisible(a.data.advanced_reward[
1]~=nil and p[q]==a._dataClass.RECEIVED)a._recvIcon[3]:setVisible(a.data.advanced_reward[2]~=nil and p[q]==a._dataClass.RECEIVED)
else a._recvIcon[4]:setVisible(a.data.super_reward[1]~=nil and p[q]==a._dataClass.RECEIVED)a._recvIcon[5]:setVisible(a.data.super_reward[
2]~=nil and p[q]==a._dataClass.RECEIVED)end if p[q]==a._dataClass.AVAILABLE then if q==1 then for r,s in ipairs(a._normalRewardIcon)
do s:setTouchEnabled(false)end elseif q==2 then for t,u in ipairs(a._advancedRewardIcon)do u:setTouchEnabled(false)end
elseif q==3 then for v,w in ipairs(a._superRewardIcon)do w:setTouchEnabled(false)end end elseif p[q]==a._dataClass.RECEIVED
then if q==1 then for x,y in ipairs(a._normalRewardIcon)do g.util:shader(y,1)end elseif q==2 then for z,A in ipairs(a._advancedRewardIcon)
do g.util:shader(A,1)end else for B,C in ipairs(a._superRewardIcon)do g.util:shader(C,1)end end end end end _B(_M,
"addNoter",1,"removeNoter",2,"dispose",4248,"clearWidgetTable",7268)end)_R(
"game/modules/activity/actEightYears/recharge/ActEightYearsRechargeConfirmPanel",function(...)module(...,_SU"BasePanel",
_PS)ActEightYearsProxy=_RM"activity.actEightYears.ActEightYearsProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"RewardCell=_RM"reward.cell.RewardItem2"function ctor(a,b,c)super.ctor(a)if not c then if a.abortCtor
then a:abortCtor()else a._closedDuringCtor=true end return end a._proxy=ActEightYearsProxy:ins()a._dataClass=g.mainData.actEightYearsData.baseData
a._id=c a._rechargeData=a._dataClass._rechargeDbReader:getRowById(a._id)a._listView=nil a._listViewAll=nil a:dataReady()
end _B(_M,"dataReady",814)function initUI(a)a.panel=g.baseJsonUI:new("UI_activity_8years_buy")a:addWidget(a.panel)a:setOutSideClose(
true)a.lb_desc=a.panel:getUIByName("Label_buyTS")a.lb_price=a.panel:getUIByName("Label_buy")a._listViewAll=
ListViewWithBaseCellAdapter:new()a._listViewAll:regUI(a.panel:getUIByName("ListView_icon1"),nil,80,5,1,80)a._listViewAll:regCellCreater(
function()local b=a._listViewAll:getCellByCellTypeFromPool("RewardCell")if b~=nil then return b end b=RewardCell:new(4)b:setCellType(
"RewardCell")return b end,a)a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:getUIByName(
"ListView_icon2"),nil,80,5,1,80)a._listView:regCellCreater(function()local b=a._listView:getCellByCellTypeFromPool(
"RewardCell")if b~=nil then return b end b=RewardCell:new(4)b:setCellType("RewardCell")return b end,a)a.panel:getUIByName(
"Panel_8"):setTouchEnabled(false)a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:createTabSound())a:refreshUI()
end _B(_M,"addRedPoint",6530)function _creatEventTb(a)local b={}b["Button_buy"]=function()if a._rechargeData.id<=3 and a._dataClass:isVip(
a._rechargeData.id)then g.alertSuspend:showAlert(lang("translate_4156"))a:close()return elseif a._rechargeData.id>3 and
a._dataClass:getGiftRemainNum(a._id)<=0 then g.alertSuspend:showAlert(lang("translate_4160"))a:close()return end a:buyCallback()
end return b end _B(_M,"createTabSound",1924,"addNoter",2,"removeNoter",2)function getName(a)return g.panelNameConst.actEightYearsRechargeConfirmPanel
end function dispose(a)a:removeNoter()a._listView:dispose()a._listViewAll:dispose()super:dispose()end function
buyCallback(a)Logger.showTrace(">>>> 8周年：礼包购买 "..a._id)local b=a._rechargeData local c="04"local d=21 local e=b[g.SDKUtil.getPL()]
local f=g.databaseManager.payReader:getRowById(e)local h=g.mainData.bagData:getNumByTempId(f.moneytransferticket)if h>0
then a._proxy:useVoucherRequest(b.id)a:close()return end g.SDKUtil.pay(tostring(f.id),tostring(f.consume_money),c,f.title,
f.currency_name,f.des,{d,b.id,e})a:close()end function refreshUI(a)a.lb_desc:setText(a._rechargeData.reward_name)a.lb_price:setText(
string.format(lang("translate_3118"),a._rechargeData.price))local b={}local c={}if a._rechargeData.id>3 then b=a._rechargeData.charge_reward_content
elseif a._rechargeData.id==1 then Logger.showTrace("统计签到高级奖励")local d=a._dataClass._signRewardDbReader:getAllIds()for e,
f in ipairs(d)do local h=a._dataClass._signRewardDbReader:getRowById(f)for i,j in ipairs(h.advanced_sign_reward)do b[#b+
1]=j end if h.sign_day<=a._dataClass._today then for k,l in ipairs(h.advanced_sign_reward)do c[#c+1]=l end end end else
local m=g.mainData.userdata:getActivity_8years_score()local n=a._dataClass:getAllPassRewardId()for o,p in ipairs(n)do
local q=a._dataClass:getPassRewardInfoById(p)if a._id==2 then for r,s in ipairs(q.advanced_reward)do b[#b+1]=s end if q.score
<=m then for t,u in ipairs(q.advanced_reward)do c[#c+1]=u end end else for v,w in ipairs(q.super_reward)do b[#b+1]=w end
if q.score<=m then Logger.showTrace("可以解锁奖励 id="..q.id)for x,y in ipairs(q.super_reward)do c[#c+1]=y end end end end end
local z=function(a,b,c)for d,e in ipairs(c)do if e[1]==b[1]and e[2]==b[2]then return d end end return nil end local A=
function(a,b,c)b[c][3]=b[c][3]+a[3]end b=a._dataClass.mergeTable(b,z,A)c=a._dataClass.mergeTable(c,z,A)a._listView:resetData(
c)a._listViewAll:resetData(b)end _B(_M,"createRewardIcon",6228)end)_R(
"game/modules/activity/actEightYears/recharge/ActEightYearsRechargeItem",function(...)module(...,_SU"BaseUI",_PS)
ActEightYearsProxy=_RM"activity.actEightYears.ActEightYearsProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"RechargeCell=_RM
"activity.actEightYears.recharge.RechargeCell"_B(_M,"ctor",4659,"dataReady",814)function initUI(a)a.panel=g.baseJsonUI:new(
"UI_activity_8years_gift")a:addChild(a.panel)a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:getUIByName(
"ListView_2"),RechargeCell,198,10,1,402)a.lb_time=a.panel:getUIByName("Label_activityTime")a._timeAdapter=
LessTimeLabelAdapter:new()a._timeAdapter:regInfo(a.lb_time,a.timeChangeCallback,a,a.timeEndCallback,a)a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())a:refreshUI()end _B(_M,"_creatEventTb",533,"createTabSound",533,
"addNoter",2,"removeNoter",2,"createInstance",239,"dispose",2918,"timeChangeCallback",1610,"timeEndCallback",162)
function refreshUI(a)local b=a._dataClass:getAllRechargeGiftDataByType(1)a._listView:resetData(b)local c=g.timeManager:getServerTime()
local d=a._dataClass._timeConfig.endTime if not a._dataClass:isOpenOnLastDay(g.actEightYearsConst.ACTIVITY_EIGHT_GIFTBAG)
then d=d-86400 end a._timeAdapter:setLessTime(d-c)end end)_R("game/modules/activity/actEightYears/recharge/RechargeCell",
function(...)module(...,_SU"BaseListViewCell",_PS)ActEightYearsProxy=_RM"activity.actEightYears.ActEightYearsProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"RewardCell=_RM"reward.cell.RewardItem2"function ctor(a)super.ctor(
a)a._proxy=ActEightYearsProxy:ins()a._dataClass=g.mainData.actEightYearsData.baseData a._listView=nil a._remainNum=0 a._rechargeLock
=false a:initCellUI()end function initCellUI(a)a.panel=g.baseJsonUI:new("UI_activity_8years_giftCell")a:addChild(a.panel)
a.lb_name=a.panel:getUIByName("Label_name")a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:getUIByName(
"ListView_3"),nil,70,5,1,70)a._listView:regCellCreater(function()local b=a._listView:getCellByCellTypeFromPool(
"RewardCell")if b~=nil then return b end b=RewardCell:new(3)b:setCellType("RewardCell")return b end,a)a.lb_remainNum=a.panel:getUIByName(
"Label_num")a.lb_price=a.panel:getUIByName("Label_buy")a.btn_free=a.panel:getUIByName("Button_free")a.btn_buy=a.panel:getUIByName(
"Button_buy")a.img_finished=a.panel:getUIByName("Image_inget")a.img_soldOut=a.panel:getUIByName("Image_shouqing")a.panel:addEvent(
a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:createTabSound())end function _creatEventTb(a)local b={}b[
"Button_free"]=function()if a.data.pay_type==2 then return end if a._remainNum<=0 then g.alertSuspend:showAlert(lang(
"translate_4161"))return end Logger.showTrace("暂未开发完毕")a._proxy:getFreeGiftRequest(a.data.id)end b["Button_buy"]=
function()if a._remainNum<=0 then g.alertSuspend:showAlert(lang("translate_4161"))return end a:buyCallback(a.data.id)end
return b end function createTabSound(a)local b={}b["Button_free"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_buy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b end function setData(a,b,c)super.setData(a,b,c)a.lb_name:setText(a.data.reward_name)a._listView:resetData(a.data.charge_reward_content)
a.lb_price:setText(string.format(lang("translate_3118"),a.data.price))a.panel:getUIByName("Image_chaozhi"):setVisible(a.data.price
>0)if a.data.discount~=""then a.panel:getUIByName("Label_chaozhinum"):setText(a.data.discount)end a.btn_free:setVisible(
a.data.price==0)a.panel:getUIByName("Label_buynum"):setVisible(a.data.price>0)a.btn_buy:setVisible(a.data.price>0)local
d=a.btn_buy if a.data.price==0 then d=a.btn_free end a._remainNum=a._dataClass:getGiftRemainNum(a.data.id)a.lb_remainNum:setText(
a._remainNum)if a._remainNum>0 then a.img_finished:setVisible(false)a.img_soldOut:setVisible(false)else d:setVisible(
false)a.img_finished:setVisible(a.data.price==0)a.img_soldOut:setVisible(a.data.price~=0)end a.panel:getUIByName(
"Image_bggreen"):loadTexture(g.resPathConst.UiSource.."activity_8years/"..a.data.resources)end _B(_M,"addNoter",1,
"removeNoter",2,"dispose",1880)function buyCallback(a,b)Logger.showTrace(">>>> 8周年：礼包购买 "..b)local c=a._dataClass._rechargeDbReader:getRowById(
b)local d="04"local e=21 local f=c[g.SDKUtil.getPL()]local h=g.databaseManager.payReader:getRowById(f)local i=g.mainData.bagData:getNumByTempId(
h.moneytransferticket)if i>0 then return a._proxy:useVoucherRequest(c.id)end g.SDKUtil.pay(tostring(h.id),tostring(h.consume_money),
d,h.title,h.currency_name,h.des,{e,c.id,f})end end)_R("game/modules/activity/actEightYears/sign/ActEightYearsSignItem",
function(...)module(...,_SU"BaseUI",_PS)ActEightYearsProxy=_RM"activity.actEightYears.ActEightYearsProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"SignCell=_RM"activity.actEightYears.sign.SignCell"_B(_M,
"ctor",4659,"dataReady",814)function initUI(a)a.panel=g.baseJsonUI:new("UI_activity_8years_sign")a:addChild(a.panel)a.btn_buy
=a.panel:getUIByName("Button_buy")a.lb_price=a.panel:getUIByName("Label_buy")a.lb_finished=a.panel:getUIByName(
"Label_37")g.util.addLabelStrokeHex(a.lb_price,"4d654f",2)a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(
a.panel:getUIByName("ListView_22"),SignCell,120,0,1,500)g.util.addLabelStrokeHex(a.panel:getUIByName("Label_MS"),
"ec5e00",2)g.util.addLabelStrokeHex(a.lb_price,"ec5e00",2)a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(
a:createTabSound())a:refreshUI()end function _creatEventTb(a)local b={}b["Button_buy"]=function()if a._dataClass:isVip(1)
then g.alertSuspend:showAlert(lang("translate_4156"))return end g.moduleManager.open(g.panelNameConst.actEightYearsRechargeConfirmPanel,
1)end return b end _B(_M,"createTabSound",1924,"addNoter",2,"removeNoter",2,"createInstance",239,"dispose",1880,
"xxxCallback",2)function refreshUI(a,b)local c=a._dataClass._rechargeDbReader:getRowById(1)local d=a._dataClass:isVip(1)
local e=g.mainData.actEightYearsData.act_day a.lb_price:setText(string.format(lang("translate_3118"),c.price))a.lb_price:setVisible(
not d)a.lb_finished:setVisible(d)if d then g.util:shader(a.btn_buy,1)else g.util:shader(a.btn_buy,0)end local f=a._dataClass._signRewardDbReader:getAllIds()
a._listView:resetData(f)if b==true then local h=f[#f]local i=1/h local j=e/h-i/2 if j<i then j=0 end a._listView:jumpToPercent(
j*100)end end end)_R("game/modules/activity/actEightYears/sign/SignCell",function(...)module(...,_SU"BaseListViewCell",
_PS)ActEightYearsProxy=_RM"activity.actEightYears.ActEightYearsProxy"function ctor(a)super.ctor(a)a._proxy=
ActEightYearsProxy:ins()a._dataClass=g.mainData.actEightYearsData.baseData a._normalRewardIcon={}a._advancedRewardIcon={}
a:initCellUI()end function initCellUI(a)a.panel=g.baseJsonUI:new("UI_activity_8years_signCell")a:addChild(a.panel)a.lb_day
=a.panel:getUIByName("Label_signday")a.lb_w8ForSign=a.panel:getUIByName("Label_Dsign")a.btn_sign=a.panel:getUIByName(
"Button_sign")a.btn_recv=a.panel:getUIByName("Button_jxsign")a.btn_reSign=a.panel:getUIByName("Button_busign")a._normalRewardWidget
={}a._normalRewardWidget[1]={rewardPanel=a.panel:getUIByName("Panel_icon1"),lockPanel=a.panel:getUIByName("Panel_lock1"),
lockImage=a.panel:getUIByName("Image_lock1"),finishedImage=a.panel:getUIByName("Image_gou1")}a._advancedRewardWidget={}a._advancedRewardWidget[
1]={rewardPanel=a.panel:getUIByName("Panel_icon3"),lockPanel=a.panel:getUIByName("Panel_lock2"),lockImage=a.panel:getUIByName(
"Image_lock2"),finishedImage=a.panel:getUIByName("Image_gou2")}a._advancedRewardWidget[2]={rewardPanel=a.panel:getUIByName(
"Panel_icon4"),lockPanel=a.panel:getUIByName("Panel_lock3"),lockImage=a.panel:getUIByName("Image_lock3"),finishedImage=a.panel:getUIByName(
"Image_gou3")}g.util.addLabelStrokeHex(a.panel:getUIByName("Label_sign"),"b24e1c",2)g.util.addLabelStrokeHex(a.panel:getUIByName(
"Label_Dsign"),"b97a00",2)a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:createTabSound())end _B(_M,
"_creatEventTb",7752,"createTabSound",4388)function setData(a,b,c)local d=a._dataClass._signRewardDbReader:getRowById(b)
super.setData(a,d,c)a.lb_day:setText(string.format(lang("translate_4158"),a.data.sign_day))a:clearWidgetTable(a._normalRewardIcon)
a._normalRewardIcon={}a:clearWidgetTable(a._advancedRewardIcon)a._advancedRewardIcon={}for e=1,2 do if a.data.sign_in_reward[
e]and a._normalRewardWidget[e]then local f=g.priceIconFactory:createIconByTable(a.data.sign_in_reward[e],4,true,g.priceTypeConst.TIPS_TYPE_CLICK,
false,true)a._normalRewardIcon[e]=f a._normalRewardWidget[e].rewardPanel:addChild(f)end if a.data.advanced_sign_reward[e]
and a._advancedRewardWidget[e]then local h=g.priceIconFactory:createIconByTable(a.data.advanced_sign_reward[e],4,true,g.priceTypeConst.TIPS_TYPE_CLICK,
false,true)a._advancedRewardIcon[e]=h a._advancedRewardWidget[e].rewardPanel:addChild(h)end end local i=a._dataClass._signRewardRecord[
b]or{sign=false,rare=false}a.lb_w8ForSign:setVisible(false)a.btn_sign:setVisible(false)a.btn_recv:setVisible(false)a.btn_reSign:setVisible(
false)local j=-1 local k=g.mainData.actEightYearsData.act_day local l=a._dataClass:isVip(1)if not i.sign then if a.data.sign_day
>k then a.lb_w8ForSign:setVisible(true)a.lb_w8ForSign:setText(lang("ui_4730"))j=0 elseif a.data.sign_day<k then a.btn_reSign:setVisible(
true)j=-1 else a.btn_sign:setVisible(true)j=1 end else if not i.rare and l then a.btn_recv:setVisible(true)j=2 else a.lb_w8ForSign:setVisible(
true)a.lb_w8ForSign:setText(lang("translate_3580"))j=3 end end a._normalRewardWidget[1].lockImage:setVisible(false)a._advancedRewardWidget[
1].lockImage:setVisible(not l)a._advancedRewardWidget[2].lockImage:setVisible(not l and(a.data.advanced_sign_reward[2]~=
nil))a._normalRewardWidget[1].lockPanel:setVisible(a.data.sign_day>k)a._advancedRewardWidget[1].lockPanel:setVisible(a.data.sign_day
>k)a._advancedRewardWidget[2].lockPanel:setVisible(a.data.sign_day>k and(a.data.advanced_sign_reward[2]~=nil))a._normalRewardWidget[
1].finishedImage:setVisible(i.sign)a._advancedRewardWidget[1].finishedImage:setVisible(i.rare)a._advancedRewardWidget[2].finishedImage:setVisible(
i.rare and(a.data.advanced_sign_reward[2]~=nil))end _B(_M,"addNoter",1,"removeNoter",2,"dispose",822,"clearWidgetTable",
7268)end)_R("game/modules/activity/actEightYears/task/ActEightYearsTaskItem",function(...)module(...,_SU"BaseUI",_PS)
ActEightYearsProxy=_RM"activity.actEightYears.ActEightYearsProxy"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"TaskCell=_RM"activity.actEightYears.task.TaskCell"function
ctor(a,b,c)super.ctor(a)a._proxy=ActEightYearsProxy:ins()a._dataClass=g.mainData.actEightYearsData.baseData a._timeAdapter
=nil a._listView=nil a:dataReady()end _B(_M,"dataReady",814)function initUI(a)a.panel=g.baseJsonUI:new(
"UI_activity_8years_task")a:addChild(a.panel)a.lb_progress=a.panel:getUIByName("Label_JDnum")a._timeAdapter=
LessTimeLabelAdapter:new()a._timeAdapter:regInfo(a.panel:getUIByName("Label_13"),a.timeChangeCallback,a,a.timeEndCallback,
a)a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:getUIByName("ListView_22"),TaskCell,114,1,1,748)
a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:createTabSound())a:refreshUI()end _B(_M,
"_creatEventTb",533,"createTabSound",533)function addNoter(a)regNotification(g.noteConst.NOTE_EIGHT_YERAS_TASK_REFRESH,a.refreshUI,
a)end function removeNoter(a)removeNotification(g.noteConst.NOTE_EIGHT_YERAS_TASK_REFRESH,a)end _B(_M,"createInstance",
239)function dispose(a)a:removeNoter()a._timeAdapter:dispose()a._listView:dispose()super:dispose()end _B(_M,
"timeChangeCallback",3126)function timeEndCallback(a)Logger.showTrace("跨天刷新")end _B(_M,"refreshUI",7002)end)_R(
"game/modules/activity/actEightYears/task/TaskCell",function(...)module(...,_SU"BaseListViewCell",_PS)ActEightYearsProxy
=_RM"activity.actEightYears.ActEightYearsProxy"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"RewardCell=
_RM"reward.cell.RewardItem2"function ctor(a)super.ctor(a)a._proxy=ActEightYearsProxy:ins()a._dataClass=g.mainData.actEightYearsData.baseData
a._stateWidget={}a._listView=nil a:initCellUI()end function initCellUI(a)a.panel=g.baseJsonUI:new(
"UI_activity_8years_taskCell")a:addChild(a.panel)a.lb_desc=a.panel:getUIByName("Label_desc")a.lb_progress=a.panel:getUIByName(
"Label_process")a._stateWidget[a._dataClass.UNAVAILABLE]=a.panel:getUIByName("Button_goto")a._stateWidget[a._dataClass.AVAILABLE]
=a.panel:getUIByName("Button_get")a._stateWidget[a._dataClass.RECEIVED]=a.panel:getUIByName("Image_done")a._listView=
ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:getUIByName("ListView_reward"),nil,100,5,1,100)a._listView:regCellCreater(
function()local b=a._listView:getCellByCellTypeFromPool("RewardCell")if b~=nil then return b end b=RewardCell:new(5)b:setCellType(
"RewardCell")return b end,a)a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:createTabSound())end _B(
_M,"_creatEventTb",5217,"createTabSound",3363)function setData(a,b,c)local d=a._dataClass._taskDbReader:getRowById(b)
super.setData(a,d,c)local e,f=a._dataClass:getTaskStateById(b)a.lb_desc:setText(a.data.desc)a.lb_progress:setText(string.format(
"%d/%d",math.min(f,a.data.taskGoal),a.data.taskGoal))if f<a.data.taskGoal then a.lb_progress:setColor(ccc3(0xdc,0x37,
0x37))else a.lb_progress:setColor(ccc3(0x42,0xcd,0x46))end a._listView:resetData(a.data.reward)for g,h in pairs(a._stateWidget)
do h:setVisible(g==e)end end _B(_M,"addNoter",1,"removeNoter",2,"dispose",1880)end)_R(
"game/modules/activity/actEightYears/turnTable/ActEightYearsTurnTableItem",function(...)module(...,_SU"BaseUI",_PS)
ActEightYearsProxy=_RM"activity.actEightYears.ActEightYearsProxy"function ctor(a,b,c)super.ctor(a)a.parent=c.parent a.proxy
=ActEightYearsProxy:ins()a:dataReady()end function dataReady(a)a:initData()a:initlayout()a:addNoter()a:refreshUI()end
function initData(a)a.bingoCellList={}a.rewardCellList={}a.dataInfoArray=g.mainData.actEightYearsData.turnTableData:getDB()
a.currentIndex=0 end function initlayout(a)a.layout=g.baseJsonUI:new("UI_activity_8years_turntable")a:addChild(a.layout)
a.Label_scorenum=a.layout:getUIByName("Label_scorenum")a.Label_CJ=a.layout:getUIByName("Label_CJ")a.Label_title=a.layout:getUIByName(
"Label_num")a.ProgressBar_top=a.layout:getUIByName("ProgressBar_top")a.Label_num={}a.Panel_item={}a.Panel_gold={}a.Image_yiling
={}a.Panel_lock={}for b=1,#a.dataInfoArray.luck_draw_num do a.Label_num[b]=a.layout:getUIByName(string.format(
"Label_num%d",b))a.Panel_item[b]=a.layout:getUIByName(string.format("Panel_item%d",b))a:creatCollectItem(a.Panel_item[b],
a.dataInfoArray.reward_num[b])a.Panel_gold[b]=a.layout:getUIByName(string.format("Panel_gold%d",b))a.Image_yiling[b]=a.layout:getUIByName(
string.format("Image_yiling%d",b))a.Panel_lock[b]=a.layout:getUIByName(string.format("Panel_lock%d",b))end a.Image_one=a.layout:getUIByName(
"Image_gold")a.Image_ten=a.layout:getUIByName("Image_gold1")a.Image_score=a.layout:getUIByName("Image_score")local c=a.dataInfoArray.cost[
1]a.Image_one:loadTexture(g.priceIconFactory:getPriceIconPath(c[1]))a.Image_ten:loadTexture(g.priceIconFactory:getPriceIconPath(
c[1]))a.Image_score:loadTexture(g.priceIconFactory:getPriceIconPath(c[1]))a.Panel_wheel=a.layout:getUIByName(
"Panel_wheel")a:initWheel()a.CheckBox_tiaoguo=a.layout:getUIByName("CheckBox_gou")a:initCheckBox()local d={{a.Label_title,
"891600"},{a.Label_CJ,"891600"},}for e=1,#a.dataInfoArray.luck_draw_num do d[#d+1]={a.Label_num[e],"000000"}end for f,h
in ipairs(d)do g.util.addLabelStrokeHex(h[1],h[2])end a.layout:addEvent(a:createEventTable())a.layout:addTouchBeginSoundMap(
a:createTabSound())end function initCheckBox(a)local function b(b,c)if c==CHECKBOX_STATE_EVENT_SELECTED then a.proxy.passWheelAction
=true elseif c==CHECKBOX_STATE_EVENT_UNSELECTED then a.proxy.passWheelAction=false end a.CheckBox_tiaoguo:setSelectedState(
a.proxy.passWheelAction)end a.CheckBox_tiaoguo:setSelectedState(a.proxy.passWheelAction)a.CheckBox_tiaoguo:addEventListenerCheckBox(
b)end function creatCollectItem(a,b,c)b:removeAllChildren()local d=b:getContentSize()local e=g.priceIconFactory:createIconByTable(
c,g.priceTypeConst.TYPE_7,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)e:setAnchorPoint(ccp(0.5,0.5))e:setPosition(
ccp(d.width/2,d.height/2))b:addChild(e)end function initWheel(a)a.Image_zhizhen=a.layout:getUIByName("Image_zhizhen")a.Label_1s
=a.layout:getUIByName("Label_1s")a.Label_10s=a.layout:getUIByName("Label_10s")g.util.addLabelStrokeHex(a.Label_1s,
"9a321e")g.util.addLabelStrokeHex(a.Label_10s,"9a321e")local b=function(a)AudioEngine.playEffectByID(2)g.moduleManager.open(
g.panelNameConst.findBackOkPanel,{num=0,info=a})end for c,d in ipairs(a.dataInfoArray.turntable_jackpot)do local e=a.layout:getUIByName(
string.format("Panel_icon%d",c))local f=g.priceIconFactory:createIconById(d[1],d[2],d[3],g.priceTypeConst.TYPE_4,true)g.util.addLabelStrokeHex(
f.lblIconNum,"ec5e00")f:addTouchEventListener(function()b({d})end)f:setTouchEnabled(true)e:addChild(f)e:setVisible(true)
end end function refreshUI(a)local b=a.dataInfoArray.luck_draw_num local c=g.mainData.actEightYearsData.turnTableData:getWheelNum()
local d=b[#b]local e=g.mainData.actEightYearsData.turnTableData:getWheelTicket()local f=a.dataInfoArray.stepBoxPos a.Label_scorenum:setText(
e)local h=0 local i=100 local j=0 local k=0 for l,m in ipairs(b)do if c>=m then h=l k=m end end if h>0 then j=f[h]end if
c<d then i=j+(c-k)/(d-k)*(100-j)end a.Label_title:setText(string.format("%d/%d",c,d))a.ProgressBar_top:setPercent(i)for
n=1,#b do a.Label_num[n]:setText(string.format(lang("translate_832"),b[n]))local o=g.mainData.actEightYearsData.turnTableData:getRecRewardByID(
n)a.Panel_gold[n]:setVisible(c>=b[n]and not o)a.Image_yiling[n]:setVisible(o)a.Panel_lock[n]:setVisible(c<b[n]and not o)
end end _B(_M,"addNoter",2,"removeNoter",2,"createUpdataBright",4516)function createScrollAction(a,b,c,d)local e=360+180
+(c-a.currentIndex+8)%8*(360/8)local f=CCArray:create()f:addObject(CCEaseIn:create(CCRotateBy:create(d,360),2))f:addObject(
CCRotateBy:create(d/2,e))f:addObject(CCEaseBackOut:create(CCRotateBy:create(d,180)))f:addObject(CCCallFunc:create(b))
return CCSequence:create(f)end function scroll(a,b,c)local d=a.layout:getUIByName(string.format("Image_%d",b))local e=a.layout:getUIByName(
string.format("Image_%d",(a.currentIndex+1)))e:setVisible(false)b=b-1 a.isScrolling=true local f=a:createScrollAction(
function()a.currentIndex=b a.isScrolling=false d:setVisible(true)local e=ccBlendFunc()e.src=GL_ONE e.dst=GL_ONE d:setBlendFunc(
e)a.Image_zhizhen:stopAllActions()AudioEngine.playEffectByID(516)g.util:performWithDelay(a,c,0.5)end,b,1)local h=a.Image_zhizhen:getRotation()
local i=math.floor(h/(360/8))%8+1 local j=i local k=a:createUpdataBright(function()local b=a.Image_zhizhen:getRotation()
local c=math.floor(b/(360/8))%8+1 if(c~=j)then a.layout:getUIByName(string.format("Image_%d",j)):setVisible(false)a.layout:getUIByName(
string.format("Image_%d",c)):setVisible(true)j=c AudioEngine.playEffectByID(515)end end)if a.proxy.passWheelAction then
local l=b*(360/8)a.Image_zhizhen:setRotation(l)d:setVisible(true)a.currentIndex=b a.isScrolling=false c()else a.parent.Panel_zhezhao:setTouchEnabled(
true)a.Image_zhizhen:runAction(f)a.Image_zhizhen:runAction(k)end end function beginPlay(a,b)if a.isScrolling then return
end local c=function()a.proxy:playWheelLottery(b,function(c,d)a.nowGetReward=d a:scroll(c.pos_id[b],function()a.parent.Panel_zhezhao:setTouchEnabled(
false)if a.nowGetReward then g.mainData.actEightYearsData.turnTableData:addWheelTicket(-b)g.mainData.actEightYearsData.turnTableData:setWheelNum(
b)g.rewardManager:addRewardsByFixTb(a.nowGetReward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{
items=a.nowGetReward,closeCb=function()end})a.nowGetReward=nil sendNotification(g.noteConst.NOTE_EIGHT_YERAS_WHEEL_REFRESH)
g.actEightYearsRedManager:updateRedPoint()a:refreshUI()end end)end)end g.festivalManager:updateRemoteCsv(c)end function
createTabSound(a)local b={}b["Button_buy"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_buy_10"]=g.soundConst.SOUND_UI_NORMAL_CLICK
for c=1,#a.dataInfoArray.luck_draw_num do b[string.format("Panel_gold%d",c)]=g.soundConst.SOUND_UI_NORMAL_CLICK end
return b end function createEventTable(a)local b={}b["Button_buy"]=function()a:beginPlay(1)end b["Button_buy_10"]=
function()a:beginPlay(10)end for c=1,#a.dataInfoArray.luck_draw_num do b[string.format("Panel_gold%d",c)]=function()a.proxy:playWheelReward(
c)end end return b end _B(_M,"dispose",224,"createInstance",239)end)_R(
"game/modules/activity/actExchange/ActExchangeCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActExchangeItemCell=_RM
"activity.actExchange.ActExchangeItemCell"ActExchangeProxy=_RM"activity.actExchange.ActExchangeProxy"
ActExchangeRewardItemCell=_RM"activity.actExchange.ActExchangeRewardItemCell"function ctor(a)super.ctor(a)a.cells={}a.proxy
=ActExchangeProxy:ins()a:initLayout()a:initList()a:initExchangeList()a:regNote()end _B(_M,"regNote",1430,"removeNote",
841)function initLayout(a)a.panel=g.baseJsonUI:new("UI_activity_exchange_cell")a:addChild(a.panel)a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())a.listView_rewardList=a.panel:getUIByName("ListView_reward")a.Label_name
=a.panel:getUIByName("Label_name")a.Label_cishu_2=a.panel:getUIByName("Label_cishu_2")a.Label_price1=a.panel:getUIByName(
"Label_price1")a.Image_gold1=a.panel:getUIByName("Image_gold1")a.Label_refresh=a.panel:getUIByName("Label_refresh")a.Label_exchange
=a.panel:getUIByName("Label_exchange")a.Button_refresh=a.panel:getUIByName("Button_refresh")a.Button_exchange=a.panel:getUIByName(
"Button_exchange")a.Label_cishu_1=a.panel:getUIByName("Label_cishu_1")end _B(_M,"initList",2)function initExchangeList(a)
a._listRewardViewAdapter=ListViewWithBaseCellAdapter:new()a._listRewardViewAdapter:regUI(a.listView_rewardList,nil,100,5,
1,100,0)a._listRewardViewAdapter:regCellCreater(a.cellRewardCreater,a)end function cellRewardCreater(a)local b=a._listRewardViewAdapter:getCellByCellTypeFromPool(
"exchangeRewardItemIcon")if b~=nil then return b end b=ActExchangeRewardItemCell:new()b:setCellType(
"exchangeRewardItemIcon")return b end function getListData(a)local b={}for c,d in ipairs(a.dis_consumption)do table.insert(
b,{reward=d})end return b end function getRewardListData(a)local b={}for c,d in ipairs(a.dis_reward)do table.insert(b,{
reward=d})end return b end function createTabEvent(a)local b={}b["Button_refresh"]=function(...)a:refreshExchangeInfo()
end b["Button_exchange"]=function(...)a:exchange()end return b end function exchange(a)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_EXCHANGE)
then g.alertSuspend:showAlert(lang("activity_2"))return end if g.util:checkBagsFullByRewards(a.dis_reward)then return
end local b=a.degree-a.degree_num if b<=0 then g.alertSuspend:showAlert(lang("translate_69"))return end local c=a:getMaxExchangeNum()
if c==0 then g.alertSuspend:showAlert(lang("arm_advance_less_items"))return end if b<c then c=b end local d=function(b)
local c=b.num local d=function()local b=g.costManager:getMultiRewardTable(a.dis_reward,c)g.rewardManager:addRewardsByFixTb(
b,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b)g.costManager:spendByList(g.costManager:getMultiRewardTable(
a.dis_consumption,c))if a.cbFun then a.cbFun()end end a.proxy:exchange(a.id,c,d)end g.moduleManager.open(g.panelNameConst.batchBuyPanel2,{
id=a.id,rewardData=a.dis_reward[1],flag="",maxNum=c,sureCb=d,title=lang("translate_1391")})end function
refreshExchangeInfo(a)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_EXCHANGE)then g.alertSuspend:showAlert(
lang("activity_2"))return end if not a.isFree and not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,a.refreshGoldNum,
true)then return end local b=function()if not a.isFree then g.spendManager:spendByInfo(g.priceTypeConst.GOLD,a.refreshGoldNum)
end if a.cbFun then a.cbFun()end AudioEngine.playEffectByID(g.soundConst.SOUND_CHANGE_PAGE_BTN)end a.proxy:refreshExchangeInfo(
a.id,b,a.isFree)end function createTabSound(a)local b={}b["Button_refresh"]=g.soundConst.SOUND_UI_NORMAL_BACK b[
"Button_exchange"]=g.soundConst.SOUND_UI_NORMAL_BACK return b end function onBagChange(a)a:setItemCellList()end function
setData(a,b,c)super.setData(a,b,c)a.id=b["id"]a.name=b["name"]a.dis_consumption=b["dis_consumption"]a.dis_reward=b[
"dis_reward"]a.degree=b["degree"]a.refresh=b["refresh"]a.free=b["free"]a.exchangeData=b["exchangeData"]a.cbFun=b["fun"]a.degree_num
=a.exchangeData[tostring(a.id)]["degree_num"]a.refresh_num=a.exchangeData[tostring(a.id)]["refresh_num"]a.Label_name:setText(
a.name)a.Label_cishu_2:setText(string.format("%s/%s",a.degree-a.degree_num,a.degree))if a.refresh and a.refresh[1]~=nil
then a.refreshGoldNum=a.proxy:getCostByTimes(a.refresh,a.refresh_num)a.Label_price1:setText(a.refreshGoldNum)a.Button_refresh:setVisible(
true)else a.Button_refresh:setVisible(false)end a:setItemCellList()local d=a:getRewardListData()a._listRewardViewAdapter:resetData(
d)a:setBtnState()end function setItemCellList(a)local b=a:getListData()a:removeCells()for c,d in ipairs(b)do local e=
ActExchangeItemCell:new()e:setData(d)e:setPosition(ccp(40+120*(c-1),80))a:addChild(e)table.insert(a.cells,e)end end
function removeCells(a)for b,c in ipairs(a.cells)do c:dispose()c:removeFromParentAndCleanup(true)end a.cells={}end
function setBtnState(a)a.isFree=a.free>a.exchangeData[tostring(a.id)]["free_num"]if a.isFree then a.Button_refresh:setTitleText(
lang("ui_644"))a.Label_price1:setVisible(false)a.Image_gold1:setVisible(false)a.Label_refresh:setVisible(false)else a.Button_refresh:setTitleText(
"")a.Label_price1:setVisible(true)a.Image_gold1:setVisible(true)a.Label_refresh:setVisible(true)end end function
checkExchangeItemIsFull(a,b)a.price={}for c,d in ipairs(a.dis_consumption)do if d[1]==g.priceTypeConst.ITEM and d[2]~=0
then local e=g.mainData.bagData:getNumByTempId(d[2])if e<d[3]then if b then g.alertSuspend:showAlert(lang(
"arm_advance_less_items"))end return false end else table.insert(a.price,{d[1],d[3]})end end return g.spendManager:checkIsEnoughByFixTb(
a.price,b)end function getMaxExchangeNum(a,b)local c=99999 local d=0 for e,f in ipairs(a.dis_consumption)do if f[1]==g.priceTypeConst.ITEM
and f[2]~=0 then local h=g.mainData.bagData:getNumByTempId(f[2])d=math.floor(h/f[3])else local i=g.costManager:getNumByType(
f[1])d=math.floor(i/f[3])end if d<c then c=d end if c==0 then return 0 end end return c end function dispose(a)a._listRewardViewAdapter:dispose()
a:removeNote()a.proxy=nil super.dispose(a)end end)_R("game/modules/activity/actExchange/ActExchangeItemCell",function(
...)module(...,_SU"BaseListViewCell",_PS)_B(_M,"ctor",1019)function initlayout(a)a._text=Label:create()a._text:setFontSize(
20)a._text:setColor(ccc3(0xff,0xc8,0x5c))a._text:setAnchorPoint(CCPoint(0.5,0))a._text:setPosition(ccp(35,0))a:addChild(
a._text)a:setSize(CCSize(140,100))end function setData(a,b,c)super.setData(a,b,c)a:createIcon(b.reward)local d=nil local
e=nil if b.reward[1]==g.priceTypeConst.ITEM and b.reward[2]~=0 then d=g.mainData.bagData:getNumByTempId(b.reward[2])else
d=g.priceIconFactory:getValueByType(b.reward[1])end a._text:setText(string.format("(%s/%s)",g.util.convertNumToShortStr(
d),b.reward[3]))if d<b.reward[3]then e=6 else e=2 end a._text:setColor(ccc3(g.qualityColourConst.getColourByQualityId(e)))
end function createIcon(a,b)if a._icon==nil then a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_3,
false,g.priceTypeConst.TIPS_TYPE_CLICK,true,true)a:addChild(a._icon)a._icon:setPosition(ccp(0,25))else a._icon:removeFromParentAndCleanup(
true)a._icon=nil a:createIcon(b)end end _B(_M,"dispose",3070)end)_R("game/modules/activity/actExchange/ActExchangePanel",
function(...)module(...,_SU"BaseUI",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActExchangeCell=_RM
"activity.actExchange.ActExchangeCell"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"ActExchangeProxy=_RM
"activity.actExchange.ActExchangeProxy"function ctor(a)super.ctor(a)a.proxy=ActExchangeProxy:ins()a.proxy:checkDataAvialable(
function(...)g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.ACTIVITY_EXCHANGE,function()a:dataReady()
end)end)end function dataReady(a)a.dbdata=g.festivalManager:getDb(g.festivalConst.ACTIVITY_EXCHANGE)a:initLayout()a:initList()
a:refreshList()end _B(_M,"createInstance",239)function initLayout(a)a.panel=g.baseJsonUI:new("UI_activity_exchange_bg")a:addChild(
a.panel)a.ListView_list=a.panel:getUIByName("ListView_30")a.label_time=a.panel:getUIByName("Label_time_1")a.label_leftTime
=a.panel:getUIByName("Label_count_1")local b=a.dbdata.endTime-g.timeManager:getServerTime()a.label_leftTime:setText(g.timeUtil:getDayTimeStringBySecond(
b))a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a.label_leftTime,a._lessTimerChangeFunc,a,a._lessTimerComplete,
a)a._timeLblAdapter:setLessTime(b)local c=string.format("%s-%s",os.date(lang("armRecuit_8"),a.dbdata.startTime),os.date(
lang("armRecuit_8"),a.dbdata.endTime))a.label_time:setText(c)end _B(_M,"_lessTimerChangeFunc",1049,"_lessTimerComplete",
1070)function initList(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.ListView_list,
ActExchangeCell,256,0,1,580,0)end _B(_M,"refreshList",1804)function getListData(a)local b={}local c=a.dbdata:getAllIds()
local d=a.proxy:getExchangeData()for e,f in ipairs(c)do local g=a.dbdata:getRowById(f)local h={}local i=d[tostring(f)][
"exchange_id"]h["id"]=f h["name"]=g["name"..i]h["dis_consumption"]=g["dis_consumption"..i]h["dis_reward"]=g["dis_reward"
..i]h["degree"]=g["degree"..i]h["refresh"]=g["refresh"]h["free"]=g["free"]h["exchangeData"]=d h["fun"]=function()a:refreshList()
end table.insert(b,h)end return b end function dispose(a)if a._timeLblAdapter then a._timeLblAdapter:dispose()end if a._listViewAdapter
then a._listViewAdapter:dispose()end super.dispose(a)end end)_R("game/modules/activity/actExchange/ActExchangeProxy",
function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951)function ctor(a)super.ctor(a)a.isModuleRequest=true end
function exchange(a,b,c,d)local e=function(e,f)a:onExchange(e,f,b,c,d)end g.network:sendMsg("activityExchange.exchange",
e,{b,c})end function onExchange(a,b,c,d,e,f)if b=="ok"then a:getExchangeData()[tostring(d)]["degree_num"]=a:getExchangeData()[
tostring(d)]["degree_num"]+e if f then f()end end end function refreshExchangeInfo(a,b,c,d)local e=function(e,f)a:onRefreshExchangeInfo(
e,f,b,c,d)end g.network:sendMsg("activityExchange.refreshExchangeInfo",e,{b})end function onRefreshExchangeInfo(a,b,c,d,
e,f)a:getExchangeData()[tostring(d)]["exchange_id"]=b a:getExchangeData()[tostring(d)]["degree_num"]=0 if f then a:getExchangeData()[
tostring(d)]["free_num"]=a:getExchangeData()[tostring(d)]["free_num"]+1 else a:getExchangeData()[tostring(d)][
"refresh_num"]=a:getExchangeData()[tostring(d)]["refresh_num"]+1 end g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_42]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_42)if e then e()end end function getExchangeData(a)return g.mainData.activityData:getExchangeData()
end function getCostByTimes(a,b,c)for d,e in ipairs(b)do if c<e[1]then return e[2]end end return b[#b][2]end function
getRpShow(a)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_EXCHANGE)then return false end a.dbdata=a.dbdata or
g.festivalManager:getDb(g.festivalConst.ACTIVITY_EXCHANGE)if not a:getExchangeData()then return false end for b,c in
pairs(a:getExchangeData())do local d=a.dbdata:getRowById(tonumber(b))if d["free"]>c["free_num"]then return true end end
return false end end)_R("game/modules/activity/actExchange/ActExchangeRewardItemCell",function(...)module(...,_SU
"BaseListViewCell",_PS)_B(_M,"ctor",223,"setData",2793)function createIcon(a,b)if a._icon==nil then a._icon=g.priceIconFactory:createIconByTable(
b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true)a:addChild(a._icon)a._icon:setPosition(ccp(0,
10))else a._icon:removeFromParentAndCleanup(true)a._icon=nil a:createIcon(b)end end _B(_M,"dispose",224)end)_R(
"game/modules/activity/actFightForce/ActFightForceCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ItemCell=_RM"activity.actFightForce.ActFightForceItemCell"
function ctor(a)super.ctor(a)a:initlayout()a:initList()end function initlayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_battle_item1")a:addChild(a.panel)a.lb_num=a.panel:getUIByName("Label_num")a.lb_word=a.panel:getUIByName(
"Label_word1")a.listView_list=a.panel:getUIByName("ListView_6")end function setData(a,b,c)super.setData(a,b,c)a.id=b[
"id"]a.rank=b["rank"]local d=g.mainData.userdata:checkActRewardIsChange()a.reward=b["reward"..d]if a.rank[1]==a.rank[2]
then a.lb_num:setText(string.format(lang("activity_actFightForce_1"),a.rank[1]))else a.lb_num:setText(string.format(lang(
"activity_actFightForce_2"),a.rank[1],a.rank[2]))end a._listViewAdapter:resetData(a.reward)end function initList(a)a._listViewAdapter
=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listView_list,ItemCell,100,5,1,100,0)end _B(_M,"dispose",
1271)end)_R("game/modules/activity/actFightForce/ActFightForceHeroItem",function()return function(...)module(...,seeall(
"ui.BaseUI"),package.seeall)function ctor(self)self:initlayout()end function initlayout(self)self.panel=g.baseJsonUI:new(
"UI_activity_battle_item2")self:addChild(self.panel)self.img_huangguan=self.panel:getUIByName("Image_huangguan")self.Panel_hero
=self.panel:getUIByName("Panel_hero")self.Label_name=self.panel:getUIByName("Label_name")g.util.addLabelStroke(self.Label_name,
ccc3(0,0,0))self.Panel_battle=self.panel:getUIByName("Panel_battle")self.zhandouliNumber=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,
-3)self.zhandouliNumber:setPosition(ccp(1,0))self.Panel_battle:addChild(self.zhandouliNumber)end function setData(self,
data)self.Label_name:setText(data["uname"])local name_color=ccc3(g.qualityColourConst.getColourByQualityId(data[
"quality"]))self.Label_name:setColor(name_color)self.zhandouliNumber:setText(data["fight_force"])self.htid=data["htid"]
self.utid=data["utid"]self.dress_id=data["dress_id"]iconTexturePath=self:getTexturePath(data["rank"])self.img_huangguan:loadTexture(
iconTexturePath)self:removeHeroArmature()self:addHeroArmature()end function getTexturePath(self,rank)return string.format(
"%sactivity/activity_battle_rank%s.png",g.resPathConst.UiSource,rank)end function addHeroArmature(self)if self.htid then
local dress_id=tonumber(self.dress_id)local record=(dress_id and dress_id>0)and g.databaseManager.fashionReader:getRowById(
dress_id)or nil local sex=g.databaseManager.currentConfigReader:getHeroTypeByUtid(self.utid)local motion_id=record and
record["model"]and record["model"][sex]if not motion_id then local hero_reader=g.databaseManager.heroReader:getInfoById(
self.htid)motion_id=hero_reader and hero_reader["motion_id"]end local hero_data={type=g.modelConst.MT_NPC,motion_id=
motion_id,npcData={}}self._hero_armature=g.actionDisplayManager:getActionSprite(hero_data)self._hero_armature:setScale(
0.8)self.Panel_hero:addNode(self._hero_armature)end end function removeHeroArmature(self)if self.headImage then self.headImage:removeFromParentAndCleanup(
true)self.headImage=nil end end function createInstance(self)return Layout:create()end function dispose(self)self:removeHeroArmature()
if self.panel then self.panel:removeFromParentAndCleanup(true)self.panel=nil end super.dispose(self)end end end,true)_R(
"game/modules/activity/actFightForce/ActFightForceItem",function(...)module(...,_SU"BaseUI",_PS)TabButtonList=_RU
"TabButtonList"TYPE_SELECT_ONE="TYPE_SELECT_ONE"TYPE_SELECT_TWO="TYPE_SELECT_TWO"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"ActFightForceCell=_RM"activity.actFightForce.ActFightForceCell"ActFightForceProxy=_RM
"activity.actFightForce.ActFightForceProxy"ActFightForceHeroItem=_RM"activity.actFightForce.ActFightForceHeroItem"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"function ctor(a)a.proxy=ActFightForceProxy:ins()a:initlayout()a.proxy:checkDataAvialable(
function(...)a:dataReady()end)end function dataReady(a)a.heros={}for b=1,#a.proxy.topData do a["pl_hero"..b]=a.panel:getUIByName(
"Panel_hero"..b)a["hero"..b]=ActFightForceHeroItem:new()local c=a.proxy.topData[b]c["rank"]=b a["hero"..b]:setData(c)a[
"pl_hero"..b]:addChild(a["hero"..b])a.heros[b]=a["hero"..b]end end function initlayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_battle_bg")a:addChild(a.panel)a.ListView_show=a.panel:getUIByName("ListView_show")a.img_bg=a.panel:getUIByName(
"Image_bg")a.lb_time=a.panel:getUIByName("Label_time")a.lb_leftTime=a.panel:getUIByName("Label_leftTime")a.button_rank=a.panel:getUIByName(
"Button_rank")a.button_paiming=a.panel:getUIByName("Button_paiming")a.button_yulan=a.panel:getUIByName("Button_yulan")a.panel:addEvent(
a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())for b=1,3 do a["pl_hero"..b]=a.panel:getUIByName(
"Panel_hero"..b)end a.tabSelectButtons=TabButtonList:new()a.tabSelectButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,
0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))local c={}c[a.button_paiming]=function()a:selectTabsHandler(
TYPE_SELECT_ONE)end c[a.button_yulan]=function()a:selectTabsHandler(TYPE_SELECT_TWO)end local d={}d[a.button_paiming]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
d[a.button_yulan]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON a.tabSelectButtons:setTouchBeginSoundMap(d)a.tabSelectButtons:setButtons(
c)a.tabSelectButtons:setDefaultSelect(a.button_paiming)a:selectTabsHandler(TYPE_SELECT_ONE)a:initList()local e=a.proxy:getActOverTime()
if e>0 then a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a.lb_leftTime,a._lessTimerChangeFunc,a,
a._lessTimerComplete,a)a._timeLblAdapter:setLessTime(e)a.lb_time:setText(lang("activity_actFightForce_3"))else a.lb_time:setText(
lang("activity_2"))a.lb_leftTime:setText(lang("activity_actFightForce_4"))end end function createTabEvent(a)local b={}b[
"Button_rank"]=function()g.moduleManager.open(g.panelNameConst.ranklistPanel,{g.ranklistConst.NORMAL,g.ranklistConst.FIGHTING})
end return b end function createTabSound(a)local b={}b["Button_rank"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end _B(
_M,"_lessTimerChangeFunc",1049)function _lessTimerComplete(a)if a._timeLblAdapter then a._timeLblAdapter:dispose()a._timeLblAdapter
=nil end a.lb_time:setText(lang("activity_2"))a.lb_leftTime:setText(lang("activity_actFightForce_4"))end function
selectTabsHandler(a,b)if b==TYPE_SELECT_ONE then a.img_bg:setVisible(true)a.ListView_show:setVisible(false)else a.img_bg:setVisible(
false)a.ListView_show:setVisible(true)a._listViewAdapter:selectedIndex(1)end end function initList(a)a._listViewAdapter=
ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.ListView_show,ActFightForceCell,166,5,1,900,0)a._listViewAdapter:resetData(
a:getActRewardData())end function getActRewardData(a)if a.actRewardData then return a.actRewardData end a.actRewardData={}
local b=g.databaseManager.actBattleRankReader:getAllIds()for c,d in ipairs(b)do local e=g.databaseManager.actBattleRankReader:getRowById(
d)table.insert(a.actRewardData,e)end return a.actRewardData end function dispose(a)a._listViewAdapter:dispose()if a._timeLblAdapter
then a._timeLblAdapter:dispose()a._timeLblAdapter=nil end for b,c in ipairs(a.heros)do if c then c:dispose()end end
super.dispose(a)end _B(_M,"createInstance",239)end)_R("game/modules/activity/actFightForce/ActFightForceItemCell",
function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M,"setData",2506,"createIcon",6116,"dispose",3070)end)_R(
"game/modules/activity/actFightForce/ActFightForceProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951,
"ctor",223)function _moduleRequestMethodName(a)return g.netConst.CS_ACT_FIGHT_FORCE_GET_TOP end _B(_M,
"_isModuleRequestRepeat",8)function parseData(a,b)if b then a.topData=b end end function getActOverTime(a)local b=g.databaseManager.actBattleConfigReader:getRowById(
1)local c=g.timeUtil:getSecondByString(g.openServerTime)local d=g.timeUtil:getToday0AmTimeStamp(c)+b["time_close"]*24*60
*60 local e=g.timeManager:getServerTime()return d-e end end)_R(
"game/modules/activity/actForwardPurchase/ActForwardPurchasePanel",function(...)module(...,_SU"BasePanel",_PS)
ActForwardPurchaseProxy=_RM"activity.actForwardPurchase.ActForwardPurchaseProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"ListItem=_RM"reward.cell.RewardItem"
ListItemMore=_RM"activity.actForwardPurchase.RewardForwardPurchaseItem"ActForwardPurchaseTabCell=_RM
"activity.actForwardPurchase.ActForwardPurchaseTabCell"function ctor(a,b,c)super.ctor(a)a:setOutSideClose(true)a.proxy=
ActForwardPurchaseProxy:ins()a:loadRes()a.proxy:checkDataAvialable(function()a:dataReady()end)end function dataReady(a)a:loadRes()
a:initlayout()a:addNoter()a:refreshUIRight()a:panelReady()end function initData(a)a.system_data=nil a.gift_info=nil end
function initlayout(a)a.layout=g.baseJsonUI:new("UI_activity_forwardpurchase_main")a:addWidget(a.layout)a.label_desc=a.layout:getUIByName(
"Label_title_text")a.label_time=a.layout:getUIByName("Label_time")a.btn_get=a.layout:getUIByName("Button_get")a.listView_recharge_tab
=a.layout:getUIByName("ListView_shelf")a.listView_reward_more=a.layout:getUIByName("ListView_reward")a.label_limitnum=a.layout:getUIByName(
"Label_limitnum")a.label_bagcontent=a.layout:getUIByName("Label_bagcontent")g.util.addLabelStroke(a.label_bagcontent,
ccc3(0x87,0x1b,0x0e))for b=1,3 do a["box_gift_"..b]=a.layout:getUIByName("Image_box"..b)a["label_gift_"..b]=a.layout:getUIByName(
"Label_cost_"..b)g.util.addLabelStroke(a["label_gift_"..b],ccc3(0xb5,0x5f,0x4b))a["btn_gift_"..b]=a.layout:getUIByName(
"Button_cost_"..b)end a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listView_recharge_tab,
ActForwardPurchaseTabCell,42,0,1,42,0)a._listViewAdapterMore=ListViewWithBaseCellAdapter:new()a._listViewAdapterMore:regUI(
a.listView_reward_more,ListItemMore,80,5,1,80,0)a.lb_num=require("ui.BaseNumberImage"):new(g.numberImageConst.PUBLIC_WORD_FORWARD,
0)a.layout:getUIByName("Panel_numberlayout"):addChild(a.lb_num)a.layout:addEvent(a:createEventTable())a.layout:addTouchBeginSoundMap(
a:createTabSound())end function refreshUIRight(a)local b=a.proxy:getViewData()a._listViewAdapter:resetData(b)local c=a.proxy:getInitSelectedIndex()
a._listViewAdapter:selectedIndex(c)end function refreshUILeft(a,b)local c=b.data a.system_data=c a:initTimer()for d,e in
ipairs(c.displayprice)do a["label_gift_"..d]:setText(e..lang("ui_49"))end local f=a.proxy:getSelectedIndexBySystemData(c)
a:selectGift(f)end function initTimer(a)local b=g.mainData.actForwardPurchaseData:getActForwardPurchaseTimeLeft(a.system_data)
a.label_time:setText(g.timeUtil:getTimeString(b))a:removeTime()a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(
a.label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)a._timeLblAdapter:setLessTime(b)end function selectGift(a,b)
a.gift_info=a.proxy:getSelectedGiftByIndex(b,a.system_data)for c=1,3 do a["box_gift_"..c]:setVisible(false)a["btn_gift_"
..c]:loadTextureNormal(string.format("%s%s.png",g.resPathConst.PublicSource,"button/public_button_forwardpurchase"..c))a[
"label_gift_"..c]:setColor(ccc3(0xfb,0xdf,0x68))end a["box_gift_"..b]:setVisible(true)a["btn_gift_"..b]:loadTextureNormal(
string.format("%s%s.png",g.resPathConst.PublicSource,"button/public_button_forwardpurchase"..b.."light"))a["label_gift_"
..b]:setColor(ccc3(0xf9,0xf5,0xf5))a._listViewAdapterMore:resetData(a.gift_info.reward)a.lb_num:setText(a.gift_info.percent)
a.lb_num:setGap(-25)local d=a.proxy:getGiftBuyTimes(a.gift_info)d=d<=0 and 0 or d a.label_limitnum:setText(lang(
"ui_2407")..d.."/"..a.gift_info.buy_limit)end function _lessTimerChangeFunc(a,b)local c=lang("ui_1730")return(c..g.timeUtil:getDayTimeStringBySecond(
b))end _B(_M,"_lessTimerComplete",168,"removeTime",2120,"loadRes",2,"removeRes",2)function addNoter(a)if not
hasNotification(g.noteConst.NOTE_ACTIVITY_FORWARD_PURCHASE_FRESH_LEFT,a)then regNotification(g.noteConst.NOTE_ACTIVITY_FORWARD_PURCHASE_FRESH_LEFT,
a.refreshUILeft,a)end g.mainData.actForwardPurchaseData:bindSetter("info_changed",a.refreshUIRight,a)g.mainData.actForwardPurchaseData:bindSetter(
"info",a.refreshUIRight,a)end function removeNoter(a)if hasNotification(g.noteConst.NOTE_ACTIVITY_FORWARD_PURCHASE_FRESH_LEFT,
a)then removeNotification(g.noteConst.NOTE_ACTIVITY_FORWARD_PURCHASE_FRESH_LEFT,a)end g.mainData.actForwardPurchaseData:unbindSetter(
"info_changed",a)g.mainData.actForwardPurchaseData:unbindSetter("info",a)end function createTabSound(a)local b={}b[
"Button_return"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK for c=1,3 do b[
"Button_cost_"..c]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON end return b end function createEventTable(a)local b={}b[
"Button_return"]=function()a:close()end b["Button_get"]=function()a:recharge()end for c=1,3 do b["Button_cost_"..c]=
function()a:selectGift(c)end end return b end function recharge(a)if not g.mainData.actForwardPurchaseData:actForwardPurchaseIsOpen()
then g.alertSuspend:showAlert(lang("translate_2667"))return end local b=g.mainData.actForwardPurchaseData:getActForwardPurchaseTimeLeft(
a.system_data)if b<=0 then g.alertSuspend:showAlert(lang("translate_2676"))return end local c=a.proxy:getGiftBuyTimes(a.gift_info)
if c<=0 then g.alertSuspend:showAlert(lang("translate_2677"))return end a.proxy:pay(a.gift_info)end function getName(a)
return g.panelNameConst.actForwardPurchasePanel end _B(_M,"initLihui",2)function removeListView(a)a._listViewAdapter:dispose()
a._listViewAdapter=nil a._listViewAdapterMore:dispose()a._listViewAdapterMore=nil end _B(_M,"dispose",2536)end)_R(
"game/modules/activity/actForwardPurchase/ActForwardPurchaseProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,
"ins",951,"ctor",223)function essentialData(a)return{g.mainData.actForwardPurchaseData}end function
_moduleRequestMethodName(a)return g.netConst.CS_ACTIVITY_FORWARD_PURCHASE_GETINFO end function parseData(a,b)g.mainData.actForwardPurchaseData:parseData(
b)end function getInfo(a)return g.mainData.actForwardPurchaseData:getInfo()end function setInfo(a,b)g.mainData.actForwardPurchaseData:setInfo(
b)end function getSystemGroupData(a)local b=g.mainData.actForwardPurchaseData:getWebData()[1].system1open local c=a:getInfo().systemGroupIndex
+1 if c==0 then c=#b end return b[c]end function getViewData(a)local b=a:getInfo().level local c=a:getSystemGroupData()
local d={}for e,f in ipairs(g.mainData.actForwardPurchaseData:getDbData())do for h,i in pairs(c)do if i==f.systemdetermine
and b>=f.levelrange[1][1]and b<=f.levelrange[1][2]then table.insert(d,f)end end end return d end function
getInitSelectedIndex(a)local b=1 local c=a:getInfo().system_start_time for d,e in ipairs(a:getViewData())do if(c+e.timeexpire)
>g.timeManager:getServerTime()then b=d return b end end return b end function getSelectedGiftByIndex(a,b,c)return{id=c.id,
index=b,price=c.displayprice[b],reward=c["reward"..b],pay_id=c[a:getPlatform()][b],buy_limit=c.limitisnum[b],percent=c.returnpercent[
b],}end function getSelectedIndexBySystemData(a,b)local c=1 local d=b.id local e=a:getInfo().va_buy if not e[tostring(d)]
then return c end local f=e[tostring(d)]for g,h in ipairs(b[a:getPlatform()])do if not f[tostring(h)]then c=g return c
end if f[tostring(h)]<b.limitisnum[g]then c=g return c end end return c end function getGiftBuyTimes(a,b)local c=a:getInfo().va_buy
local d=c[tostring(b.id)]if not d then return b.buy_limit end if not d[tostring(b.pay_id)]then return b.buy_limit end if
d[tostring(b.pay_id)]<b.buy_limit then return b.buy_limit-d[tostring(b.pay_id)]end return 0 end function getPlatform(a)
local p=g.mainData and g.mainData.userdata and g.mainData.userdata.platform or nil
if p=="android"or p=="appstore"or p=="appstoretest"then return p end
return(g.SDKUtil and g.SDKUtil.getPL and g.SDKUtil.getPL()=="vngios")and"appstore"or"android"end function pay(a,b)local c="04"local d=g.databaseManager.payReader:getRowById(
b.pay_id)local e=d.moneytransferticket local f=a:getInfo()local h=type(f.voucher)=="table"and f.voucher[tostring(e)]or nil if h and h>0 then g.alertManager:showAlert(
lang("translate_2675"),function()g.network:sendMsg(g.netConst.CS_ACTIVITY_FORWARD_PURCHASE_USE_VOUCHER,function(b,c)if b
=="ok"then f.voucher[tostring(e)]=h-1 f.flag_for_client=(not f.flag_for_client)and true or false a:setInfo(f)end end,{e,
b.id,b.pay_id})end,lang("friend_18"),nil,lang("friend_19"),lang("friend_20"))return end local priceMoney=tonumber(d["consume_money"])or 0 if priceMoney<=0 then priceMoney=(tonumber(b.price)or 6)*10 end g.SDKUtil.pay(tostring(d["id"]),
tostring(priceMoney),c,d["title"],d["currency_name"],d["des"],{0,tonumber(b.id)or 1,tonumber(b.pay_id)or 0,reward=b.reward})end end)_R(
"game/modules/activity/actForwardPurchase/ActForwardPurchaseTabCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ActForwardPurchaseProxy=_RM"activity.actForwardPurchase.ActForwardPurchaseProxy"function ctor(a,b)a:initLayout()super.ctor(
a,b)end function initLayout(a)a.panel=g.baseJsonUI:new("UI_activity_forwardpurchase_cell1")a:addChild(a.panel)a.btn_choose
=a.panel:getUIByName("Button_5")a.label_name=a.panel:getUIByName("Label_6")a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(
a:createTabSound())end function setData(a,b)super.setData(a,b)if not b then return end a.proxy=ActForwardPurchaseProxy:ins()
a.data=b a.label_name:setText(a.data.systemdisplay)g.util.addLabelStroke(a.label_name,ccc3(0x87,0x1b,0x0e))end function
createTabSound(a)local b={}b["Button_5"]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON return b end function createEventTable(a)
local b={}b["Button_5"]=function()a:cellSelectedBySelf()end return b end function setSelected(a,b)if not a.data then
return end if a.isSelect then return end a.isSelect=true sendNotification(g.noteConst.NOTE_ACTIVITY_FORWARD_PURCHASE_FRESH_LEFT,
a.data)a.btn_choose:loadTextureNormal(string.format("%s%s.png",g.resPathConst.PublicSource,
"button/public_button_forwardpurchasesystem2"))end function cancelSelected(a)a.isSelect=false a.btn_choose:loadTextureNormal(
string.format("%s%s.png",g.resPathConst.PublicSource,"button/public_button_forwardpurchasesystem"))end _B(_M,"btnChoose",
2,"dispose",224)end)_R("game/modules/activity/actForwardPurchase/RewardForwardPurchaseItem",function(...)module(...,_SU
"BaseListViewCell",_PS)_B(_M,"ctor",982,"initlayout",2)function setData(a,b)if a._icon==nil then a._icon=g.priceIconFactory:createIconByTable(
b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a:addChild(a._icon)else a._icon:removeFromParentAndCleanup(
true)a._icon=nil a:setData(b)end end _B(_M,"dispose",224)end)_R("game/modules/activity/actFund/ActFundBuyBoxPanel",
function(...)module(...,_SU"BasePanel",_PS)DropItemCell=_RM"copy.common.DropItemCell"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"_B(_M,"dispose",4039,"removeNoter",2,"addNoter",2)function ctor(a,b,c)super.ctor(a)if not c
then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._data=c a:initLayout()a:setOutSideClose(
true)a:addNoter()end function initLayout(a)a._panel=g.baseJsonUI:new("UI_cuplicateBoxReward")a:addWidget(a._panel)a._panel:addEvent(
a:createEventTab())a._panel:addTouchBeginSoundMap(a:createTabSound())a:_initItemContainer(a._panel:getUIByName(
"Panel_mid"))local b=a._panel:getUIByName("Label_title")b:setText(a._data.title or lang("translate_1827"))a._btn_reward=
a._panel:getUIByName("Button_confirm")a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(a._panel:getUIByName(
"ListView_item"),DropItemCell,100)local c=a._data["reward"]or{}if#c>4 then a._list_adapter:resetData(c)else a:_setItemContainerData(
c)a._list_adapter:resetData({})end local d=a._panel:getUIByName("Label_information")local e=a._panel:getUIByName(
"Label_num")local f=a._panel:getUIByName("Label_information2")d:setText("")f:setText("")local h=a._data["tips"]or lang(
"translate_1828")e:setText(h)local i=a._data["can_get"]local j=a._data["is_receive"]if j then a._btn_reward:setTitleText(
lang("have_get_reward"))a._btn_reward:setTouchEnabled(false)g.util:shader(a._btn_reward,1)else if i then a._btn_reward:setTitleText(
lang("get_reward"))a._btn_reward:setTouchEnabled(true)g.util:shader(a._btn_reward,0)else a._btn_reward:setTitleText(lang(
"get_reward"))a._btn_reward:setTouchEnabled(false)g.util:shader(a._btn_reward,1)end end a._btn_reward:enableTitleStroke(
ccc3(0,0,0),1,true)end _B(_M,"_initItemContainer",2289,"_setItemContainerData",7517,"getReward",1799,"createEventTab",
2616,"createTabSound",1933)function getName(a)return g.panelNameConst.actFundBuyBoxPanel end end)_R(
"game/modules/activity/actFund/ActFundPanel",function(...)module(...,_SU"BaseUI",_PS)ActFundGetItem=_RM
"activity.actFund.cell.ActFundGetItem"TabButtonList=_RU"TabButtonList"ActFundProxy=_RM"activity.actFund.ActFundProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"UIEffectUtil=_RU"UIEffectUtil"TAB_1=1 TAB_2=2 _B(_M,"removeRes",1706,
"loadRes",1699)function ctor(a)super.ctor(a)a.proxy=ActFundProxy:ins()a:loadRes()g.mainData.activityData:checkDataAvialableByFid(
g.festivalConst.ACTIVITY_MONTH_FUND,function()g.mainData.activityData:addFundRechargeNum(0)a:dataReady()end)end function
dataReady(a)a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_MONTH_FUND)a.dbdata=a.proxy:getDbData()a:initlayout()
regNotification(g.noteConst.NOTE_ACT_FUND_UPDATE_LAYER,a.updateLayer,a)regNotification(g.noteConst.NOTE_BUY_CARD_SUCCESS,
a.updateLayer,a)end function initlayout(a)a.panel=g.baseJsonUI:new("UI_activity_fund_title")a:addChild(a.panel)a.panel:addEvent(
a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.button_1=a.panel:getUIByName("Button_5")a.button_2
=a.panel:getUIByName("Button_6")a.button_1:setTitleText(string.format(lang("translate_1016"),a.dbdata[1]["level1"]))a.button_2:setTitleText(
string.format(lang("translate_1016"),a.dbdata[1]["level2"]))a.panel_item=a.panel:getUIByName("Panel_4")a.label_des1=a.panel:getUIByName(
"Label_16_1")a.label_des2=a.panel:getUIByName("Label_16_2")a.label_des3=a.panel:getUIByName("Label_19")a.label_des4=a.panel:getUIByName(
"Label_20")a.label_des5=a.panel:getUIByName("Label_19_0")a.label_des6=a.panel:getUIByName("Label_20_0")a.image_red_1=a.panel:getUIByName(
"Image_red_1")a.image_red_2=a.panel:getUIByName("Image_red_2")a.label_deadline=a.panel:getUIByName("Label_deadline")a.label_deadline1
=a.panel:getUIByName("Label_deadline1")g.util.addLabelStroke(a.label_des1,ccc3(0,0,0))g.util.addLabelStroke(a.label_des2,
ccc3(0,0,0))g.util.addLabelStroke(a.label_des3,ccc3(0,0,0))g.util.addLabelStroke(a.label_des4,ccc3(0,0,0))g.util.addLabelStroke(
a.label_des5,ccc3(0,0,0))g.util.addLabelStroke(a.label_des6,ccc3(0,0,0))g.util.addLabelStroke(a.label_deadline,ccc3(0,0,
0))g.util.addLabelStroke(a.label_deadline1,ccc3(0,0,0))a.actFundGetItem=ActFundGetItem:new()a.panel_item:addChild(a.actFundGetItem)
a.actFundGetItem:setRpShowFun(function()a:setRpShow()a:setPanelShowState(a.curType)end)a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(
ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))local b={}b[a.button_1]=function()a:tabsHandler(
TAB_1)end b[a.button_2]=function()a:tabsHandler(TAB_2)end local c={}c[a.button_1]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a.button_2]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON a.tabButtons:setTouchBeginSoundMap(c)a.button_1:setTitleOffsetPosition(
ccp(0,-2))a.button_2:setTitleOffsetPosition(ccp(0,-2))a.tabButtons:setButtons(b)a.tabButtons:setDefaultSelect(a.button_1)
a:tabsHandler(TAB_1)a:setRpShow()a._btn_buy_reward=a.panel:getUIByName("Button_allbuy")a:updateBox()local d=a.db.endTime
-g.timeManager:getServerTime()a.label_deadline:setText(string.format(lang("translate_1017"),g.timeUtil:getDayTimeStringBySecond(
d)))a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a.label_deadline,a._lessTimerChangeFunc,a,a._lessTimerComplete,
a)a._timeLblAdapter:setLessTime(d)local e=g.timeUtil:getToday0AmTimeStamp(a.db.startTime)+a.dbdata[1]["day"]*86400-g.timeManager:getServerTime()
if e<1 then e=0 a.label_deadline1:setText("")return end a.label_deadline1:setText(string.format(lang("translate_1018"),g.timeUtil:getDayTimeStringBySecond(
e)))a._timeLblAdapter1=LessTimeLabelAdapter:new()a._timeLblAdapter1:regInfo(a.label_deadline1,a._lessTimerChangeFunc1,a,
a._lessTimerComplete1,a)a._timeLblAdapter1:setLessTime(e)end function _lessTimerChangeFunc1(a,b)return string.format(
lang("translate_1018"),g.timeUtil:getDayTimeStringBySecond(b))end _B(_M,"_lessTimerComplete1",524)function
_lessTimerChangeFunc(a,b)return string.format(lang("translate_1017"),g.timeUtil:getDayTimeStringBySecond(b))end _B(_M,
"_lessTimerComplete",523)function setRpShow(a)for b=1,2 do local c=g.mainData.activityData:getFundRpStateByType(b)a[
"image_red_"..b]:setVisible(c)end end function tabsHandler(a,b)a.curType=b a:setPanelShowState(b)a.label_des4:setText(a.dbdata[
1]["demand_name"..b])a.label_des6:setText(a.dbdata[1]["price_name"..b])end function updateLayer(a)a:setPanelShowState(a.curType)
a:updateBox()end function updateBox(a)if a._box_close_armature then a._box_close_armature:removeFromParentAndCleanup(
true)a._box_close_armature=nil end if a._box_open_armature then a._box_open_armature:removeFromParentAndCleanup(true)a._box_open_armature
=nil end local b=""local c=a.proxy:getBoxRewardIsGet()local d=a.proxy:checkCanGetBoxReward()if c then b=
"public_button_allbuyclear.png"else if d then b="public_button_allbuyopen.png"a._box_open_armature=UIEffectUtil:playArmature(
"baoxiangTX_A_1",nil,ccp(0,0),1,a._btn_buy_reward)else b="public_button_allbuyclose.png"local e=ccp(a._btn_buy_reward:getPosition())
a._box_close_armature=UIEffectUtil:playArmature("quangoulibaoTX_baoxiang_he",nil,e,1,a.panel)end end local f=g.resPathConst.PublicSource
.."button/"..b a._btn_buy_reward:loadTextures(f,f,f)end function setPanelShowState(a,b)local c=a.proxy:getRewardDayByType(
b)local d={type=b,isBought=a:isBoughtByType(b),isRecharge=a:isRechargeByType(b),day=c}a.actFundGetItem:setData(d)end
function isBoughtByType(a,b)return a.proxy:isBoughtByType(b)end function isRechargeByType(a,b)return a.proxy:isRechargeByType(
b)end function buyRewardHandler(a)local b=a.dbdata[1]["allbuy_reward"]local c={}c["reward"]=b c["can_get"]=a.proxy:checkCanGetBoxReward()
c["is_receive"]=a.proxy:getBoxRewardIsGet()c["call_back"]=function()if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_MONTH_FUND)
then g.alertSuspend:showAlert(lang("newYear_5"))return end a.proxy:sendGetBoxReward(function()g.moduleManager.close(g.panelNameConst.actFundBuyBoxPanel)
g.rewardManager:addRewardsByFixTb(b,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b)a:updateBox()end)
end g.moduleManager.open(g.panelNameConst.actFundBuyBoxPanel,c)end function createTabEvent(a)local b={}b["Button_allbuy"]
=function()a:buyRewardHandler()end return b end function createTabSound(a)local b={}b["Button_allbuy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b end _B(_M,"createInstance",239)function dispose(a)removeNotification(g.noteConst.NOTE_ACT_FUND_UPDATE_LAYER,a)
removeNotification(g.noteConst.NOTE_BUY_CARD_SUCCESS,a)if a.actFundGetItem then a.actFundGetItem:dispose()end if a._timeLblAdapter
then a._timeLblAdapter:dispose()end if a._timeLblAdapter1 then a._timeLblAdapter1:dispose()end a:removeRes()super.dispose(
a)end end)_R("game/modules/activity/actFund/ActFundProxy",function()return function(...)module(...,seeall(
"core.BaseProxy"),package.seeall)function ins(self)_ins=_ins or self:new()return _ins end function recReward(self,
rewardId,day,cbFun)local callBackFun=function(ret,args)self:onRecReward(ret,args,rewardId,day,cbFun)end g.network:sendMsg(
"activityMonthFund.recReward",callBackFun,{day,rewardId})end function onRecReward(self,ret,args,rewardId,day,cbFun)local
tab=g.mainData.activityData:getMonthFundData()tab["va_rec_info"][tostring(rewardId)]=tab["va_rec_info"][tostring(
rewardId)]or{}tab["va_rec_info"][tostring(rewardId)][day]=day if cbFun then cbFun()end g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_43]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_43)end function checkGetRewardByTypeAndDay(self,type,day)local
tab=g.mainData.activityData:getMonthFundData()tab["va_rec_info"][tostring(type)]=tab["va_rec_info"][tostring(type)]or{}
local sub=tab["va_rec_info"][tostring(type)]local state1=sub[day]or sub[tostring(day)]return state1 end function
getRewardDayNumByType(self,type)local num=self:getRewardDayByType(type)local tab=g.mainData.activityData:getMonthFundData()
for i=1,num do tab["va_rec_info"][tostring(type)]=tab["va_rec_info"][tostring(type)]or{}local sub=tab["va_rec_info"][
tostring(type)]local state1=sub[i]or sub[tostring(i)]if not state1 then return i end end if num==0 then return 1 end
return num end function getRewardDayByType(self,type)local db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_MONTH_FUND)
local fundData=g.mainData.activityData:getMonthFundData()local rechargeTime=fundData["va_recharge_time"][tostring(type)]
if rechargeTime and rechargeTime==3 then local recharge1=g.timeUtil:getToday0AmTimeStamp(db.startTime)local time=g.timeManager:getServerTime()
-recharge1 return math.ceil(time/86400)end if not rechargeTime then return 0 end if db.startTime==1504713600 and
rechargeTime>0 then local recharge1=g.timeUtil:getToday0AmTimeStamp(db.startTime)local time=g.timeManager:getServerTime()
-recharge1 return math.ceil(time/86400)end return 0 end function getDbData(self)if self.dbDatas then return self.dbDatas
end local db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_MONTH_FUND)local ids=db:getAllIds()local datas={}for k,v
in ipairs(ids)do local data=db:getRowById(v)table.insert(datas,data)end self.dbDatas=datas return datas end function
isBoughtByType(self,type)local fundData=g.mainData.activityData:getMonthFundData()local rechargeTime=fundData[
"va_recharge_time"][tostring(type)]if rechargeTime==2 or rechargeTime==3 then return true end return false end function
isRechargeByType(self,type)local fundData=g.mainData.activityData:getMonthFundData()local rechargeTime=fundData[
"va_recharge_time"][tostring(type)]if rechargeTime==1 or rechargeTime==3 then return true end return false end function
getBoxRewardIsGet(self)local fundData=g.mainData.activityData:getMonthFundData()local get_reward=fundData[
"all_rechage_reward"]if get_reward and get_reward>0 then return true end return false end function checkCanGetBoxReward(
self,show_tips)if self:getBoxRewardIsGet()then if show_tips then g.alertSuspend:showAlert(lang("activity_binding_reward"))
end return false end local is_bought=self:isBoughtByType(1)and self:isBoughtByType(2)if not is_bought then if show_tips
then g.alertSuspend:showAlert(lang("translate_1826"))end return false end local is_recharge=self:isRechargeByType(1)and
self:isRechargeByType(2)if not is_recharge then if show_tips then g.alertSuspend:showAlert(lang("translate_1826"))end
return false end return true end function sendGetBoxReward(self,cbFun)if not self:checkCanGetBoxReward(true)then return
end g.network:sendMsg("activityMonthFund.recAllReward",function(ret,args)local fundData=g.mainData.activityData:getMonthFundData()
fundData["all_rechage_reward"]=g.timeManager:getServerTime()g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_43]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_43)if cbFun then cbFun()end end,{})return true end end end,
true)_R("game/modules/activity/actFund/cell/ActFundGetItem",function(...)module(...,_SU"BaseUI",_PS)ActFundProxy=_RM
"activity.actFund.ActFundProxy"ActFundRewardCell=_RM"activity.actFund.cell.ActFundRewardCell"ListViewWithBaseCellAdapter
=_RU"ListViewWithBaseCellAdapter"_B(_M,"ctor",3815)function initlayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_fund_lingqu")a:addChild(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())
a.button_jihuo=a.panel:getUIByName("Button_jihuo")a.label_des1=a.panel:getUIByName("Label_des1")a.label_des2=a.panel:getUIByName(
"Label_des2")a.label_des3=a.panel:getUIByName("Label_des3")g.util.addLabelStroke(a.label_des1,ccc3(0,0,0))g.util.addLabelStroke(
a.label_des2,ccc3(0,0,0))g.util.addLabelStroke(a.label_des3,ccc3(0,0,0))a.image_bg1=a.panel:getUIByName("Image_bg1")a.image_bg2
=a.panel:getUIByName("Image_bg2")a.ListView_show1=a.panel:getUIByName("ListView_show1")a.ListView_show2=a.panel:getUIByName(
"ListView_show2")a:initList()a:initList2()end function createTabEvent(a)local b={}b["Button_jihuo"]=function()a:getReward()
end return b end function createTabSound(a)local b={}b["Button_jihuo"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function initList(a)a._listViewAdapter1=ListViewWithBaseCellAdapter:new()a._listViewAdapter1:regUI(a.ListView_show1,
ActFundRewardCell,100,10,5,100,10)a._listViewAdapter1:setBoundariesGap(0,0,5,0)end function initList2(a)a._listViewAdapter2
=ListViewWithBaseCellAdapter:new()a._listViewAdapter2:regUI(a.ListView_show2,ActFundRewardCell,100,10,5,100,10)a._listViewAdapter2:setBoundariesGap(
0,0,5,0)end function getReward(a)if g.mainData.activityData:checkFundIsTimeOver()then g.alertSuspend:showAlert(lang(
"translate_1019"))return end if a.dbdata[1]["condition"]>g.mainData.userdata.level then g.alertSuspend:showAlert(string.format(
lang("translate_71"),a.dbdata[1]["condition"]))return end if not a.isBought then local b=function()sendNotification(g.noteConst.ACTIVITY_REFRESH_ITEM,{
id=g.activityConst.ACTIVITY_20,title_icon={},selectedIndex=true})end g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{
tip1=string.format(lang("translate_72"),a.dbdata[1]["demand_name"..a.type]),tip2=lang("translate_3808"),sureCb=b})return
end if not a.isRecharge then g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=string.format(lang(
"translate_74"),a.dbdata[1]["recharge"..a.type]),tip2=lang("translate_73")})return end end function setRpShowFun(a,b)a.setRpShow
=b end function setData(a,b)a.type=b["type"]a.day=b["day"]a.isBought=b["isBought"]a.isRecharge=b["isRecharge"]a.isBuy=a.isBought
and a.isRecharge a.label_des2:setText(string.format(lang("activity_actRechargeGift_2"),a.dbdata[1]["recharge"..a.type]))
a:setPanelState()local c={}local d={}if a.isBuy then c=a:getListData(false)a.ListView_show1:setTouchEnabled(true)a.ListView_show2:setTouchEnabled(
false)else d=a:getListData(true)a.ListView_show1:setTouchEnabled(false)a.ListView_show2:setTouchEnabled(true)end local e
=1 for f,g in ipairs(c)do if a:getState(g.type,f)~=1 then e=f break end end a._listViewAdapter1:resetData(c)a._listViewAdapter1:jumpToIndex(
e)a._listViewAdapter2:resetData(d)a:resetItem()end function getState(a,b,c)local d=a.proxy:checkGetRewardByTypeAndDay(b,
c)local e=a.proxy:getRewardDayNumByType(b)if d then return 1 elseif a.proxy:getRewardDayByType(b)>=c and e==c then
return 2 end return 3 end function resetItem(a)local b=g.mainData.activityData:getMonthFundData()["va_rec_info"][
tostring(a.type)]or{}if#b>10 then a._listViewAdapter1:selectedIndex(4)else end a._listViewAdapter2:selectedIndex(1)end
function getListData(a,b)local c={}local d=#a.dbdata for e=1,d do local f=a.dbdata[e]["dis_reward"..a.type]local g={
vip_lv=a.dbdata[e]["vip_lv"..a.type],dis_reward=f,isYulan=b,day=a.day,type=a.type,maxLen=d,setRpShow=a.setRpShow}table.insert(
c,g)end return c end function setPanelState(a)a.label_des1:setVisible(not a.isBuy)a.label_des2:setVisible(not a.isBuy)a.label_des3:setVisible(
not a.isBuy)a.button_jihuo:setVisible(not a.isBuy)a.image_bg1:setVisible(a.isBuy)a.image_bg2:setVisible(not a.isBuy)end
_B(_M,"createInstance",239)function dispose(a)a.proxy=nil a._listViewAdapter1:dispose()a._listViewAdapter2:dispose()
super.dispose(a)end end)_R("game/modules/activity/actFund/cell/ActFundRewardCell",function(...)module(...,_SU
"BaseListViewCell",_PS)ActFundProxy=_RM"activity.actFund.ActFundProxy"_B(_M,"ctor",3815)function initlayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_fund_lingqu_item")a:addChild(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())
a.label_title=a.panel:getUIByName("Label_day")a.label_double=a.panel:getUIByName("Label_double")a.panel_vip=a.panel:getUIByName(
"Panel_vip")a.Image_icon=a.panel:getUIByName("Image_icon")a.img_signBg=a.panel:getUIByName("Image_signBg")a.Image_zhezhao
=a.panel:getUIByName("Image_zhezhao")a.Image_bg1=a.panel:getUIByName("Image_bg1")a.Image_bg2=a.panel:getUIByName(
"Image_bg2")a.Image_gou=a.panel:getUIByName("Image_gou")g.util.addLabelStroke(a.label_title,ccc3(0,0,0))g.util.addLabelStroke(
a.label_double,ccc3(0,0,0))a.vipImg=g.baseNumberImage:new(g.numberImageConst.BIG_VIP,0)a.vipImg:setAnchorPoint(CCPoint(
0.5,0.5))a.vipImg:setScale(0.6)a.panel_vip:addChild(a.vipImg)end _B(_M,"addEffect",6304,"createTabEvent",2657,
"createTabSound",1986)function setData(a,b,c)a.id=c a.label_title:setText(string.format(lang("ui_4345"),c))a.vip_lv=b[
"vip_lv"]a.day=b["day"]a.type=b["type"]a.dis_reward=b["dis_reward"]a.isYulan=b["isYulan"]a.maxLen=b["maxLen"]a.setRpShow
=b["setRpShow"]a.Image_zhezhao:setVisible(not a.isYulan)a.Image_gou:setVisible(not a.isYulan)if a.vip_lv then a.img_signBg:setVisible(
true)a.vipImg:setText(a.vip_lv)a.Image_bg2:setVisible(true)else a.img_signBg:setVisible(false)a.Image_bg2:setVisible(
false)end a:createIcon(a.dis_reward[1])if not a.isYulan then a:setItemState()end end function createIcon(a,b)if a._icon
==nil then a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,
false,true)a.Image_icon:addChild(a._icon)else a._icon:removeFromParentAndCleanup(true)a._icon=nil a:createIcon(b)end end
_B(_M,"setItemState",6936)function getState(a)local b=a.proxy:checkGetRewardByTypeAndDay(a.type,a.id)local c=a.proxy:getRewardDayNumByType(
a.type)if b then return 1 elseif a.proxy:getRewardDayByType(a.type)>=a.id and c==a.id then return 2 end return 3 end
function getReward(a)if g.util:checkBagsFullByRewards(a.dbdata[a.id]["dis_reward"..a.type])then return end local b=
function()local b=a.dbdata[a.id]["vip_lv"..a.type]local c=a.dbdata[a.id]["vip_factor"..a.type]local d=a.dbdata[a.id][
"dis_reward"..a.type]local e=d[1][3]if b and g.mainData.userdata.vip>=b then e=e*c/10000 end g.rewardManager:addRewardsByFixTb({{
d[1][1],d[1][2],e}},false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{{d[1][1],d[1][2],e}})if a.setRpShow
then a.setRpShow()end a:setItemState()end a.proxy:recReward(a.type,a.id,b)end _B(_M,"removeEffect",3197)function dispose(
a)if a.vipImg then a.vipImg:dispose()end if a._icon then a._icon:removeFromParentAndCleanup(true)end a.proxy=nil super.dispose(
a)end end)_R("game/modules/activity/actGroupon/ActGrouponBuyNumPanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActGrouponItemCell=_RM
"activity.actGroupon.cell.ActGrouponItemCell"ActGrouponProxy=_RM"activity.actGroupon.ActGrouponProxy"function ctor(a,b,c)
super.ctor(a)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.proxy
=ActGrouponProxy:ins()a.dbData=c["dbdata"]a.func=c["func"]a._left_buy_num=a.proxy:getCanBuyNumById(a.dbData)a:initlayout()
a:updateBuyNum(1)a:setOutSideClose(true)end function initlayout(a)a._panel=g.baseJsonUI:new("UI_world_team_buyNum")a:addWidget(
a._panel)a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:createTabSound())a._lb_num=a._panel:getUIByName(
"Label_num")a._lb_cost=a._panel:getUIByName("Label_cost")a._panel:getUIByName("Label_content2"):setText(string.format(
lang("world_team_15"),a._left_buy_num))local b=a._panel:getUIByName("Label_content1")b:setText(lang("translate_1011"))a.label
=Label:create()a.label:setAnchorPoint(ccp(0,0))a.label:setFontSize(24)a.label:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
7)))g.util.addLabelStrokeHex(a.label,"000000")a.label:setPosition(ccp(300,250))a:addChild(a.label)a._panel:getUIByName(
"Button_confirm"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a._panel:getUIByName("Button_cancel"):enableTitleStroke(
ccc3(0x82,0x24,0x0f),1,true)end function updateBuyNum(a,b)a._buy_num=b if a._buy_num>a._left_buy_num then a._buy_num=a._left_buy_num
end if a._buy_num<0 then a._buy_num=0 end local c=math.floor(a:getCost())local d=0 for e=1,a._buy_num do d=d+c end a._allVoucher
=a:getVoucherCost(c,a._buy_num)a._all_cost=d-a._allVoucher a.label:setText(lang("translate_1012")..a._allVoucher)local f
=g.mainData.userdata:getGoldRecharge()if a._all_cost>f then a._lb_cost:setColor(ccc3(0xff,0x1e,0x1e))else a._lb_cost:setColor(
ccc3(0xff,0xf8,0xd0))end a._lb_num:setText(math.floor(a._buy_num))a._lb_cost:setText(math.floor(a._all_cost))end
function getCost(a)local b=0 local c=a.dbData["price"]local d=a.proxy:getDiscountByDbData(a.dbData)if d~=100 then b=d/
100 c=c*b end return c end function getVoucherCost(a,b,c)local d=a.proxy:getVoucher()local e=math.floor(b*a.dbData[
"voucher"]/100)local f=0 for g=1,c do f=f+e end if f>d then f=d end return f end _B(_M,"createEventTable",6926,
"createTabSound",4876)function onButtonConfirm(a)if a._buy_num>0 then if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,
a._all_cost,true)then return end if g.mainData.bagData:bagIsFullByBagReward({{a.dbData["item"][1][1],a.dbData["item"][1][
2],a.dbData["item"][1][3]*a._buy_num}})then return end a.proxy:buy(a.dbData,a._buy_num,function()if a.func then a.func(a.dbData)
end a:close()end)end end _B(_M,"onButtonCancel",143,"onButtonChangeNum",1250)function getName(a)return g.panelNameConst.actGrouponBuyNumPanel
end _B(_M,"dispose",965)end)_R("game/modules/activity/actGroupon/ActGrouponItem",function(...)module(...,_SU"BaseUI",_PS)
ActGrouponCell=_RM"activity.actGroupon.cell.ActGrouponCell"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"ActGrouponProxy=_RM"activity.actGroupon.ActGrouponProxy"
ActGrouponDiscountItem=_RM"activity.actGroupon.cell.ActGrouponDiscountItem"function ctor(a)super.ctor(a)a.festivalCsvReader
=g.festivalManager:getDb(g.festivalConst.ACTIVITY_GROUPON)a.dbData=a.festivalCsvReader:getRowById(1)a.curDbData=a.dbData
a.proxy=ActGrouponProxy:ins()local b=function()a._needUpdate=false a:initlayout()a:setData(a.curDbData)a:addDiscountItems()
a.proxy:checkRewardRedPointIsShow(a.dbData)g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_48]:clearState()g.actRedPointManager:setActBtnRp(
g.activityConst.ACTIVITY_48)regNotification(g.noteConst.FIXED_TIME_REACH,a._fixedTimeRefreshData,a)end a.proxy:getInfo(b)
end function initlayout(a)a.panel=g.baseJsonUI:new("UI_activity_groupon")a:addChild(a.panel)a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())a.listView_item=a.panel:getUIByName("ListView_item")a.Label_zongjifen=a.panel:getUIByName(
"Label_zongjifen")a.Button_buy=a.panel:getUIByName("Button_buy")a.Label_xianjia_yuanbao=a.panel:getUIByName(
"Label_xianjia_yuanbao")a.Label_yuanjia_yuanbao=a.panel:getUIByName("Label_yuanjia_yuanbao")a.Label_daijinquan=a.panel:getUIByName(
"Label_daijinquan")a.Label_xiangou=a.panel:getUIByName("Label_xiangou")a.Label_xiangou_0=a.panel:getUIByName(
"Label_xiangou_0")a.Label_xiangou_0_1=a.panel:getUIByName("Label_xiangou_0_1")a.Button_shuoming=a.panel:getUIByName(
"Button_shuoming")a.Button_jifen=a.panel:getUIByName("Button_jifen")a.Image_item=a.panel:getUIByName("Image_item")a.Label_time
=a.panel:getUIByName("Label_time")a.Label_des1=a.panel:getUIByName("Label_17")a.Label_des2=a.panel:getUIByName(
"Label_17_0")a.ProgressBar_zhekou=a.panel:getUIByName("ProgressBar_zhekou")a.Image_progressBg=a.panel:getUIByName(
"Image_progress_0_1")a.Image_redPoint=a.panel:getUIByName("Image_redPoint")a.Label_zhekou=a.panel:getUIByName(
"Label_zhekou")a.Image_zhekou_bg=a.panel:getUIByName("Image_zhekou_bg")a.image_yuanjia=a.panel:getUIByName(
"Image_yuanjian")g.util.addLabelStroke(a.Label_des1,ccc3(0x7e,0x20,0x03),1)g.util.addLabelStroke(a.Label_des2,ccc3(0x7e,
0x20,0x03),1)g.util.addLabelStroke(a.Label_time,ccc3(0,0,0),1)g.util.addLabelStroke(a.Label_zongjifen,ccc3(0,0,0),1)g.util.addLabelStroke(
a.Label_zhekou,ccc3(0x44,0x0e,0x0e))local b=a.festivalCsvReader.endTime-g.timeManager:getServerTime()a.Label_time:setText(
string.format(lang("activity_3"),g.timeUtil:getDayTimeStringBySecond(b)))a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(
a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)a._timeLblAdapter:setLessTime(b)a:initList()end function
createTabEvent(a)local b={}b["Button_buy"]=function(...)if a._needUpdate then a:getInfo()return end local b={dbdata=a.curDbData,
func=function(b)a:setData(b)end}g.moduleManager.open(g.panelNameConst.actGrouponBuyNumPanel,b)end b["Button_shuoming"]=
function(...)g.moduleManager.open(g.panelNameConst.introductionPanel,25)end b["Button_jifen"]=function(...)if a._needUpdate
then a:getInfo()return end g.moduleManager.open(g.panelNameConst.actGrouponRankPanel)end return b end function
createTabSound(a)local b={}b["Button_buy"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_shuoming"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_jifen"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function getInfo(a)local b=function()a._needUpdate=
false a:setData(a.curDbData)a.proxy:checkRewardRedPointIsShow(a.dbData)g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_48]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_48)end a.proxy:getInfo(b)end function initList(a)a._listViewAdapter
=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listView_item,ActGrouponCell,150,0,1,150,0)local b=a:getListData()
a._listViewAdapter:resetData(b)a._listViewAdapter:selectedIndex(1)end _B(_M,"_lessTimerChangeFunc",2689,
"_lessTimerComplete",524)function _fixedTimeRefreshData(a)a._needUpdate=true end function setData(a,b)local c=a.curDbData[
"id"]~=b["id"]a.curDbData=b local d=a.proxy.grouponData a.Label_zongjifen:setText(string.format(lang("translate_1014"),d[
"userInfo"]["credits"]))local e=a.proxy:getDiscountByDbData(b)a:createIcon(b["item"][1])local f=b["price"]local g=f*(e/
100)if g==0 then g=f end a.Label_xianjia_yuanbao:setText(math.floor(g))a.Label_yuanjia_yuanbao:setText(f)local h=math.floor(
g*(b["voucher"]/100))a.Label_daijinquan:setText(string.format("%s/%s",h,math.floor(d["userInfo"]["voucher"])))local i=a.proxy:getCanBuyNumById(
b)a.Label_xiangou_0:setText(i)a.Label_zhekou:setText(string.format(lang("armRecuit_10"),e/10))if e==100 then a.Label_zhekou:setVisible(
false)a.Image_zhekou_bg:setVisible(false)a.image_yuanjia:setVisible(false)else a.Label_zhekou:setVisible(true)a.Image_zhekou_bg:setVisible(
true)a.image_yuanjia:setVisible(true)local j=a._listViewAdapter:getCellByIndex(a.curDbData["id"])j:resetZhekou()end a:setRedPointShow()
local k=a.Label_xiangou_0:getSize()a.Label_xiangou_0_1:setPosition(ccp(a.Label_xiangou_0:getPositionX()+k.width+1,a.Label_xiangou_0:getPositionY()))
a:setPercent()if c then a:addDiscountItems()end end function setRedPointShow(a)a.Image_redPoint:setVisible(a.proxy.redPointShow)
end function addDiscountItems(a)if a.discountItems then for b,c in ipairs(a.discountItems)do c:removeFromParentAndCleanup(
true)end end a.discountItems={}local d=#a.curDbData["discount"]local e=520 local f=e/d local g=-50 local h=-45 for i,j
in ipairs(a.curDbData["discount"])do a.discountItems[i]=ActGrouponDiscountItem:new()a.Image_progressBg:addChild(a.discountItems[
i])a.discountItems[i]:setData(j)g=g+f a.discountItems[i]:setPosition(ccp(g-e/2,h))a.discountItems[i]:setAnchorPoint(
CCPoint(0.5,0.5))end end function setPercent(a)a._maxScore=a.curDbData["discount"][#a.curDbData["discount"]][2]local b=a.proxy:getTeamInfoById(
a.curDbData["id"])local c=a:getIndexByScore()local d=nil if c>#a.curDbData["discount"]then d=a._maxScore c=c-1 else d=a.curDbData[
"discount"][c][2]end local e=#a.curDbData["discount"]local f=0 if c~=1 then f=a.curDbData["discount"][c-1][2]end local g
=d-f local h=b-f local i=(h/g+c-1)/e*100 a.ProgressBar_zhekou:setPercent(i)end function getIndexByScore(a)local b=1
local c=a.proxy:getTeamInfoById(a.curDbData["id"])for d,e in ipairs(a.curDbData["discount"])do if e[2]<c then b=b+1 end
end return b end function createIcon(a,b)if a._icon==nil then a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,
true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true)a.Image_item:addChild(a._icon)a._icon:setAnchorPoint(CCPoint(0.5,0.5))a._icon:setPosition(
ccp(0,-10))else a._icon:removeFromParentAndCleanup(true)a._icon=nil a:createIcon(b)end end function getListData(a)local
b={}local c=a.festivalCsvReader:getAllIds()for d,e in ipairs(c)do local f=a.festivalCsvReader:getRowById(e)local g={}g[
"data"]=f g["fun"]=function(b)a:setData(b)end table.insert(b,g)end return b end _B(_M,"createInstance",239)function
dispose(a)if a._timeLblAdapter then a._timeLblAdapter:dispose()end removeNotification(g.noteConst.FIXED_TIME_REACH,a)
super.dispose(a)end end)_R("game/modules/activity/actGroupon/ActGrouponProxy",function(...)module(...,_SC"BaseProxy",_PS)
_B(_M,"ins",951)function ctor(a)super.ctor(a)a.redPointShow=false end function getInfo(a,b)local c=function(c,d)a:onGetInfo(
c,d,b)end g.network:sendMsg("activityGroupOn.getInfo",c)end function onGetInfo(a,b,c,d)a.grouponData=b if d then d()end
end function getTeamInfoById(a,b)return a.grouponData["teamInfo"][tostring(b)]or 0 end function getDiscountByDbData(a,b)
local c=a:getTeamInfoById(b.id)local d=100 for e,f in ipairs(b.discount)do if c>=f[2]then d=f[1]end end return d end
function getCanBuyNumById(a,b)local c=a.grouponData["userInfo"]["va_buy"]local d=b["times"]if c[tostring(b["id"])]then d
=d-#c[tostring(b["id"])]end return d end function getCredits(a)return a.grouponData["userInfo"]["credits"]end function
getVoucher(a)return a.grouponData["userInfo"]["voucher"]end function buy(a,b,c,d)local e=function(e,f)a:onBuy(e,f,b,c,d)
end g.network:sendMsg("activityGroupOn.buy",e,{b.id,c})end function onBuy(a,b,c,d,e,f)local h=0 local i=d["price"]local
j=b if j~=100 then h=j/100 i=math.floor(i*h)end local k=a:getVoucherCost(d,i,e)local l=math.floor(i)*e-k print(k,l,
"t------goldCos")g.spendManager:spendByInfo(g.priceTypeConst.GOLD,math.floor(l))a.grouponData["userInfo"]["voucher"]=a.grouponData[
"userInfo"]["voucher"]-k a.grouponData["userInfo"]["voucher"]=a:getVoucher()+math.floor(l*d["voucherexchange"]/100)a.grouponData[
"userInfo"]["credits"]=a.grouponData["userInfo"]["credits"]+math.floor(l)*d["creditsexchange"]/100 for m=1,e do a.grouponData[
"userInfo"]["va_buy"][tostring(d.id)]=a.grouponData["userInfo"]["va_buy"][tostring(d.id)]or{}table.insert(a.grouponData[
"userInfo"]["va_buy"][tostring(d.id)],math.floor(i))end local n={}n[1]=d["item"][1][1]n[2]=d["item"][1][2]n[3]=d["item"][
1][3]*e g.rewardManager:addRewardsByFixTb({n},false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{n})a.grouponData[
"teamInfo"][tostring(d.id)]=a.grouponData["teamInfo"][tostring(d.id)]+e if f then f()end g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_48]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_48)end function getVoucherCost(a,b,c,d)local e=a:getVoucher()
local f=math.floor(c*b["voucher"]/100)local g=0 for h=1,d do g=g+f end if g>e then g=e end return g end function
recBoxReward(a,b,c)local d=function(d,e)a:onRecBoxReward(d,e,b,c)end g.network:sendMsg("activityGroupOn.recBoxReward",d,{
b})end function onRecBoxReward(a,b,c,d,e)table.insert(a.grouponData["userInfo"]["va_rec_box"],d)if e then e()end g.actRedPointManager.rpNodes[
g.activityConst.ACTIVITY_48]:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_48)end function
checkRewardBoxIsGetByScore(a,b)for c,d in pairs(a.grouponData["userInfo"]["va_rec_box"])do if d==b then return true end
end return false end function checkRewardRedPointIsShow(a,b)if not b or b["creditsclaim"]==nil then return false end for
c,d in ipairs(b["creditsclaim"])do if d<=a.grouponData["userInfo"]["credits"]then if not a:checkRewardBoxIsGetByScore(d)
then a.redPointShow=true return a.redPointShow end end end a.redPointShow=false return a.redPointShow end end)_R(
"game/modules/activity/actGroupon/ActGrouponRankPanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActGrouponItemCell=_RM
"activity.actGroupon.cell.ActGrouponItemCell"ActGrouponProxy=_RM"activity.actGroupon.ActGrouponProxy"function ctor(a)
super.ctor(a)a.festivalCsvReader=g.festivalManager:getDb(g.festivalConst.ACTIVITY_GROUPON)if not a.festivalCsvReader
then a:abortCtor()return end a.dbData=a.festivalCsvReader:getRowById(1)a.proxy=ActGrouponProxy:ins()a.credits=a.proxy:getCredits()
a:initlayout()a:setOutSideClose(true)end function initlayout(a)a.panel=g.baseJsonUI:new("UI_activity_groupon_reward")a:addWidget(
a.panel)a.Label_allpoint=a.panel:getUIByName("Label_allpoint")a.ListView_reward=a.panel:getUIByName("ListView_reward")a.Label_title
=a.panel:getUIByName("Label_title")a:initList()a.Label_allpoint:setText(string.format(lang("translate_1014"),a.credits))
g.util.addLabelStroke(a.Label_title,ccc3(0,0,0),1)g.util.addLabelStroke(a.Label_allpoint,ccc3(0x4f,0x20,0),1)end
function initList(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.ListView_reward,
ActGrouponItemCell,150,0,1,150,0)local b=a:getListData()a._listViewAdapter:resetData(b)end function getListData(a)local
b={}for c,d in ipairs(a.dbData["creditsclaim"])do local e={}e["id"]=c e["score"]=d e["rewards"]=a.dbData["reward"..c]e[
"curScore"]=a.credits e["isGet"]=a.proxy:checkRewardBoxIsGetByScore(d)e["func"]=function()a.proxy:checkRewardRedPointIsShow(
a.dbData)end table.insert(b,e)a:sortByGet(b)end return b end _B(_M,"sortByGet",6286)function getName(a)return g.panelNameConst.actGrouponRankPanel
end _B(_M,"dispose",1271)end)_R("game/modules/activity/actGroupon/cell/ActGrouponCell",function(...)module(...,_SU
"BaseListViewCell",_PS)ActGrouponProxy=_RM"activity.actGroupon.ActGrouponProxy"_B(_M,"ctor",2402)function initlayout(a)a.panel
=g.baseJsonUI:new("UI_activity_groupon_item")a:addChild(a.panel)a.Image_item=a.panel:getUIByName("Image_item")a.Label_zhekou
=a.panel:getUIByName("Label_zhekou")a.Label_item_name=a.panel:getUIByName("Label_item_name")a.Image_xuanzhong=a.panel:getUIByName(
"Image_xuanzhong")a.Image_weixuanzhong=a.panel:getUIByName("Image_weixuanzhong")a.Image_zhekou_bg=a.panel:getUIByName(
"Image_zhekou_bg")g.util.addLabelStroke(a.Label_item_name,ccc3(0x44,0x0e,0x0e))g.util.addLabelStroke(a.Label_zhekou,ccc3(
0x44,0x0e,0x0e))a.Image_weixuanzhong:setTouchEnabled(true)a.panel:addEvent(a:createTabEvent())a.Image_xuanzhong:setVisible(
false)end function setData(a,b,c)super.setData(a,b,c)a.func=b["fun"]a.rewardData=b["data"]a:createIcon(a.rewardData[
"item"][1])local d=g.priceIconFactory:getNameByTable(a.rewardData["item"][1])local e=g.priceIconFactory:getPriceQualityByTypeAndID(
a.rewardData["item"][1][1],a.rewardData["item"][1][2])a.Label_item_name:setText(d)a.Label_item_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
e or 1)))a:resetZhekou()end function resetZhekou(a)local b=a.proxy:getDiscountByDbData(a.rewardData)a.Image_zhekou_bg:setVisible(
b~=100)a.Label_zhekou:setVisible(b~=100)a.Label_zhekou:setText(string.format(lang("armRecuit_10"),b/10))end function
createTabEvent(a)local b={}b["Image_weixuanzhong"]=function()a:cellSelectedBySelf()end return b end function createIcon(
a,b)if a._icon==nil then a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,
false,true)a.Image_item:addChild(a._icon)a._icon:setAnchorPoint(CCPoint(0.5,0.5))a._icon:setTouchEnabled(false)else a._icon:removeFromParentAndCleanup(
true)a._icon=nil a:createIcon(b)end end function setSelected(a)a.Image_xuanzhong:setVisible(true)a._icon:setTouchEnabled(
true)if a.func then a.func(a.rewardData)end end function cancelSelected(a)a.Image_xuanzhong:setVisible(false)a._icon:setTouchEnabled(
false)end function dispose(a)if a._icon then a._icon:removeFromParentAndCleanup(true)a._icon=nil end a.proxy=nil super.dispose(
a)end end)_R("game/modules/activity/actGroupon/cell/ActGrouponDiscountItem",function(...)module(...,_SU
"BaseListViewCell",_PS)_B(_M,"ctor",1019)function initlayout(a)a.panel=g.baseJsonUI:new("UI_activity_groupon_progress")a:addChild(
a.panel)a.Label_zhekou_number=a.panel:getUIByName("Label_zhekou_number")a.Label_renshu=a.panel:getUIByName(
"Label_renshu")g.util.addLabelStroke(a.Label_zhekou_number,ccc3(0x84,0x11,0),1)g.util.addLabelStroke(a.Label_renshu,ccc3(
0x3d,0x0c,0x09),1)end function setData(a,b,c)super.setData(a,b,c)a.Label_renshu:setText(b[2])a.Label_zhekou_number:setText(
string.format(lang("armRecuit_10"),b[1]/10))end _B(_M,"dispose",224)end)_R(
"game/modules/activity/actGroupon/cell/ActGrouponItemCell",function(...)module(...,_SU"BaseListViewCell",_PS)ItemCell=
_RM"activity.actGroupon.cell.ItemCell"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"ActGrouponProxy=_RM"activity.actGroupon.ActGrouponProxy"_B(_M,"ctor",2402)function
initlayout(a)a.panel=g.baseJsonUI:new("UI_activity_groupon_rewarditem")a:addChild(a.panel)a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())a.ListView_reward=a.panel:getUIByName("ListView_reward")a.Label_point=a.panel:getUIByName(
"Label_point")a.Button_get=a.panel:getUIByName("Button_get")a.label_point=a.panel:getUIByName("Label_point")a.label_get=
a.panel:getUIByName("Label_get")g.util.addLabelStroke(a.Label_point,ccc3(0x3b,0x0c,0x09),1)a:initList()end _B(_M,
"createTabEvent",2624,"createTabSound",1945)function getReward(a)if a.curScore<a.score then g.alertSuspend:showAlert(
lang("translate_1013"))return end local b=function()g.rewardManager:addRewardsByFixTb(a.rewards,false)g.moduleManager.open(
g.panelNameConst.gainItemListInfoPanel,a.rewards)a:setBtnState()if a.func then a.func()end end a.proxy:recBoxReward(a.score,
b)end function initList(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.ListView_reward,
ItemCell,100,0,1,100,0)end function setData(a,b)a.score=b["score"]a.rewards=b["rewards"]a.curScore=b["curScore"]a.func=b[
"func"]if a.curScore>a.score then a.curScore=a.score end a.label_point:setText(string.format("%s/%s",a.curScore,a.score))
a._listViewAdapter:resetData(b["rewards"])a:setBtnState()end function setBtnState(a)local b=a.proxy:checkRewardBoxIsGetByScore(
a.score)if a.curScore<a.score then a.label_get:setText(lang("friend_5"))a.Button_get:setTouchEnabled(false)g.util:shader(
a.Button_get,1,true)return end if b then a.Button_get:setTouchEnabled(false)g.util:shader(a.Button_get,1,true)a.label_get:setText(
lang("ui_627"))else a.Button_get:setTouchEnabled(true)g.util:shader(a.Button_get,0,true)a.label_get:setText(lang(
"friend_5"))end end _B(_M,"dispose",2232)end)_R("game/modules/activity/actGroupon/cell/ItemCell",function(...)module(...,
_SU"BaseListViewCell",_PS)_B(_M,"ctor",223)function setData(a,b)a:createIcon(b)end _B(_M,"createIcon",6117,"dispose",
3070)end)_R("game/modules/activity/actGrowUp/ActGrowUpCopyBtn",function(...)module(...,_SU"BaseUI",_PS)
ActivityGrowUpProxy=_RM"activity.actGrowUp.ActivityGrowUpProxy"Button=_RU"Button"function ctor(a,b)a._refreshCb=b a.proxy
=ActivityGrowUpProxy:ins()a.lv=7 a.isOver=g.mainData.actGrowUpData:checkAllRewardGetOver()a.isRpShow=g.mainData.actGrowUpData:showRedPoint()
a:initlayout()a:initRedPoint()a:addNoter()a:addBindable()end function addNoter(a)regNotification(g.activityConst.NOTE_ACTIVITY_RED_POINT_SHOW_TIPS,
a.showRedPoint,a)end function removeNoter(a)removeNotification(g.activityConst.NOTE_ACTIVITY_RED_POINT_SHOW_TIPS,a)end
_B(_M,"addBindable",1717)function removeBindable(a)g.mainData.userdata:unbindSetter("level",a)end function _levelChange(
a)a.btn:setVisible(a:checkBtnShow())if a._refreshCb then a._refreshCb()end if not g.mainData.actGrowUpData:checkAllRewardGetOver()
then if a.icon then a.icon:setVisible(g.mainData.actGrowUpData:showRedPoint())end end end function showRedPoint(a,b)
local c=b.data if g.activityConst.ACTIVITY_2==c["key"]then if a.icon then a.icon:setVisible(c["isShow"])end end if g.mainData.actGrowUpData:checkAllRewardGetOver()
then a.btn:setVisible(false)end if a._refreshCb then a._refreshCb()end end _B(_M,"isBtnShow",1898)function initlayout(a)
local b=g.resPathConst.PublicSource.."button/public_button_lvgift.png"local c={b,b,""}a.btn=Button:new{title="",onClick=
nil,bgs=c,}a:addChild(a.btn)a.btn:setAnchorPoint(CCPoint(0.5,0.5))a.btn:addTouchEventListener(function(b,c)if c==
TOUCH_EVENT_BEGAN then a.btn:setScale(0.7)g.util:shader(a.btn,1,false,true)AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
else local d=false if c==TOUCH_EVENT_ENDED then a:btnFunc()d=true elseif c==TOUCH_EVENT_CANCELED then d=true end if d
and a.btn then a.btn:setScale(0.8)g.util:shader(a.btn,0)end end end)a.btn:setScale(0.8)a.btn:setVisible(a:checkBtnShow())
a.btn:setPositionY(2.5)if a._refreshCb then a._refreshCb()end end function checkBtnShow(a)if a.lv<=g.mainData.userdata.level
and not a.isOver then return true end return false end function btnFunc(a)g.moduleManager.open(g.panelNameConst.activityPanel,
g.activityConst.ACTIVITY_2)end function initRedPoint(a)local b=g.resPathConst.PublicSource..
"icon/public_icon_redPoint.png"a.icon=ImageView:create()a.icon:setAnchorPoint(CCPoint(0.5,0.5));a.icon:loadTexture(b)a.icon:setPosition(
ccp(29,25))a.btn:addChild(a.icon)a.icon:setVisible(a.isRpShow)end function dispose(a)a:removeNoter()a:removeBindable()a.icon:removeFromParentAndCleanup(
true)a.btn:removeFromParentAndCleanup(true)a.proxy=nil super.dispose(a)end _B(_M,"createInstance",239)end)_R(
"game/modules/activity/actGrowUp/ActivityGrowUpCell",function(...)module(...,_SM"activity.cell.ActivityRewardCell",_PS)
ActivityGrowUpProxy=_RM"activity.actGrowUp.ActivityGrowUpProxy"function ctor(a)super.ctor(a)a.items={}a.proxy=
ActivityGrowUpProxy:ins()a:initIcon()end function initlayout(a)a.panel=g.baseJsonUI:new("UI_activity_levelGiftCell")a:addChild(
a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.Panel_level=a.panel:getUIByName(
"Panel_level")a.Button_recieve=a.panel:getUIByName("Button_get")a.lvImg=g.baseNumberImage:new(g.numberImageConst.BIG_VIP,
0)a.lvImg:setPosition(ccp(1,0))a.lvImg:setAnchorPoint(CCPoint(0.5,0.5));a.lvImg:setScale(0.8)a.Panel_level:addChild(a.lvImg)
end function getReward(a)if g.util:checkBagsFullByRewards(a.reward)then return end local b=function()a:setBtnState()g.rewardManager:addRewardsByFixTb(
a.reward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)if a.cbFn then a.cbFn()end end a.proxy:make(
a.lv,b)end _B(_M,"initIcon",6159)function setData(a,b)a.lv=b["lv"]local c=g.mainData.userdata:checkActRewardIsChange()a.reward
=b["reward"..c]a.cbFn=b["cbFn"]a.lvImg:setText(a.lv)a:closeItems()for d=1,#a.reward do local e=g.priceIconFactory:createIconByTable(
a.reward[d],g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a:addChild(e)local f=15+(110*(d-1))
e:setPosition(ccp(f,13))a.items[d]=e end a:setBtnState()end _B(_M,"closeItems",4346)function setBtnState(a)if a.proxy:checkIsGetByLv(
a.lv)then a.Button_recieve:setVisible(false)a.getIcon:setVisible(true)return end a.Button_recieve:setVisible(true)a.getIcon:setVisible(
false)local b=g.mainData.userdata.level if a.lv>b then g.util:shader(a.Button_recieve,1)a.Button_recieve:setTouchEnabled(
false)else g.util:shader(a.Button_recieve,0)a.Button_recieve:setTouchEnabled(true)end end _B(_M,"dispose",965)end)
