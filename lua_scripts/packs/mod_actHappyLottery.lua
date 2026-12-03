local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/actHappyLottery/ActHappyLotteryPanel",function(...) module(...,_SU"BasePanel",_PS)
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
TabButtonList=_RU"TabButtonList"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ActHappyLotteryProxy=_RM"actHappyLottery.ActHappyLotteryProxy"
ActHappyLotteryAdapter1=_RM"actHappyLottery.component.ActHappyLotteryAdapter1"
ActHappyLotteryAdapter2=_RM"actHappyLottery.component.ActHappyLotteryAdapter2"
ActHappyLotteryAdapter3=_RM"actHappyLottery.component.ActHappyLotteryAdapter3"
ActHappyLotteryAdapter4=_RM"actHappyLottery.component.ActHappyLotteryAdapter4"
ActHappyLotteryAdapter5=_RM"actHappyLottery.component.ActHappyLotteryAdapter5"
Resource_type={
{g.priceTypeConst.LUCKY_COIN,g.priceTypeConst.HAPPY_LOTTERY_COIN,g.priceTypeConst.GOLD},
{g.priceTypeConst.EXECUTION,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD},
{g.priceTypeConst.LUCKY_COIN,g.priceTypeConst.HAPPY_LOTTERY_COIN,g.priceTypeConst.GOLD},
{g.priceTypeConst.GOLDEN_CUP,g.priceTypeConst.COPPER_COIN,g.priceTypeConst.POTTERY_COIN},
{g.priceTypeConst.GOLD,g.priceTypeConst.GOLDEN_CUP,g.priceTypeConst.COPPER_COIN,g.priceTypeConst.POTTERY_COIN},
}
function ctor(a)
super.ctor(a)
a.proxy=ActHappyLotteryProxy:ins()
a.isOVer=true
a.activityKey=g.festivalConst.ACTIVITY_HAPPYLOTTERY
a:initLayout()
a:addNoter()
local b=function()
if not g.festivalManager:isOpen(a.activityKey)then
g.alertSuspend:showAlert(lang("dzj_str_5"))
return
end
a:dataReady()
end
g.festivalManager:updateRemoteCsv(b)
end
function addNoter(a)
regNotification(g.noteConst.NOTE_ACT_LOTTERY_DRAW_NUM_ADD,a.changeDrawTimes,a)
regNotification(g.noteConst.NOTE_ACT_LOTTERY_RED_POINT,a.setRedPoint,a)
regNotification(g.noteConst.NOTE_ACT_LOTTERY_CHANGE_ITEM_NUMBER,a.changeItemNum,a)
regNotification(g.noteConst.NOTE_EXCHANGE_SHOW_RED_POINT,a.changeExchangeRp,a)
regNotification("jump_to_button1",a.jumpToButton1,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_ACT_LOTTERY_DRAW_NUM_ADD,a)
removeNotification(g.noteConst.NOTE_ACT_LOTTERY_RED_POINT,a)
removeNotification(g.noteConst.NOTE_ACT_LOTTERY_CHANGE_ITEM_NUMBER,a)
removeNotification(g.noteConst.NOTE_EXCHANGE_SHOW_RED_POINT,a)
removeNotification("jump_to_button1",a)
end
function dataReady(a)
a.isOVer=false
a.db=g.festivalManager:getDb(a.activityKey)
g.mainData.actHappyLotteryData:refreshDateInfo()
g.mainData.actHappyLotteryData:setDayIndx()
a.proxy:initData()
a.proxy:resortData()
a:initTimer()
a:initAdapters()
a:setRedPoint()
a:changeExchangeRp()
a:listButtonCallback(3)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_happyLottery_main")
a:addWidget(a.panel)
local b={}
a.Label_time=a.panel:getUIByName("Label_time")
a.Image_red1=a.panel:getUIByName("Image_red1")
a.Image_red2=a.panel:getUIByName("Image_red2")
a.Image_red3=a.panel:getUIByName("Image_red3")
g.util.addLabelStroke(a.panel:getUIByName("Label_introduction"),ccc3(150,60,0))
g.util.addLabelStroke(a.Label_time,ccc3(150,60,0))
a.Button_activity1=a.panel:getUIByName("Button_activity")
a.Button_activity2=a.panel:getUIByName("Button_activity1")
a.Button_activity3=a.panel:getUIByName("Button_activity2")
a.Button_activity4=a.panel:getUIByName("Button_activity3")
a.Button_activity5=a.panel:getUIByName("Button_activity4")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
b[a.Button_activity1]=function()a:listButtonCallback(1)end
b[a.Button_activity2]=function()a:listButtonCallback(2)end
b[a.Button_activity3]=function()a:listButtonCallback(3)end
b[a.Button_activity4]=function()a:listButtonCallback(4)end
b[a.Button_activity5]=function()a:listButtonCallback(5)end
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.Button_activity3)
a._resourcesUI=ResourcesFreeCombineUI:new()
a:addChild(a._resourcesUI)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function initTimer(a)
a._timeLblAdapter=LessTimeLabelAdapter:new()
local b=function()
a:_lessTimerComplete()
if not g.mainData.actHappyLotteryData:getReadOnlyState()then
g.mainData.actHappyLotteryData:setReadOnlyState(true)
a:initTimer()
end
end
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc,a,b,a)
local c=math.ceil((a.db.endTime-a.db.startTime)/86400)
local d=86400
if g.mainData.actHappyLotteryData:getReadOnlyState()then
d=0
end
a._timeLblAdapter:setLessTime(a.db.endTime-d-g.timeManager:getServerTime())
end
function _lessTimerChangeFunc(a,b)
local c=lang("ui_1723")
if g.mainData.actHappyLotteryData:getReadOnlyState()then
c=lang("dzj_str_27")
end
return string.format("%s:%s",c,g.timeUtil:getDayTimeStringBySecond(b))
end
_B(_M,"_lessTimerComplete",2120)
function initAdapters(a)
a.adapterMap={}
for b=1,5 do
local c=a[string.format("ActHappyLotteryAdapter%d",b)]
local d=c:new()
a.adapterMap[b]=d
d:regUI(a.panel)
d.proxy=a.proxy
end
end
function backPanel(a)a._resourcesUI:backShow()end
function listButtonCallback(a,b)
if a.isOVer then
return
end
for c=1,5 do
local d=b==c
a.adapterMap[c]:show(d)
end
a.adapterMap[b]:initData()
a._resourcesUI:regInfo(Resource_type[b])
end
function changeDrawTimes(a)a.adapterMap[2]:updateData()end
function changeItemNum(a)a.adapterMap[4]:updateData()end
function setRedPoint(a)
if a.Image_red2 and a.Image_red1 and a.Image_red3 then
a.Image_red1:setVisible(g.mainData.actHappyLotteryData.rpNode_return:getState())
a.Image_red2:setVisible(g.mainData.actHappyLotteryData.rpNode_welfare:getState())
a.Image_red3:setVisible(g.mainData.actHappyLotteryData.rpNode_exchcange:getState())
end
end
function changeExchangeRp(a)a.adapterMap[4]:showExchangeRp()end
function jumpToButton1(a)
a:listButtonCallback(3)
a.tabButtons:setDefaultSelect(a.Button_activity3)
end
_B(_M,"createTabEvent",2748,"createTabSound",1920)
function getName(a)return g.panelNameConst.ActHappyLotteryPanel end
function backPanel(a)a._resourcesUI:backShow()end
function clear(a)g.mainData.actHappyLotteryData.rpNode_root:getState()super.clear(a)end
function dispose(a)
a.proxy=nil
a:_lessTimerComplete()
a:removeNoter()
a._resourcesUI:dispose()
super.dispose(a)
end end)
_R("game/modules/actHappyLottery/ActHappyLotteryProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.dataArray={}
a.qualityTab={g.priceTypeConst.GOLDEN_CUP,g.priceTypeConst.COPPER_COIN,g.priceTypeConst.POTTERY_COIN}
end
function initData(a)
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_HAPPYLOTTERY)
a.dayIndex=g.mainData.actHappyLotteryData._day_index
a.data=a.db._dataTable[1]
a:initDataTable()
end
function initDataTable(a)
for b=1,5 do
a[string.format("setList%sData",b)](a)
end
end
function setList1Data(a)
a.lotteryData={}
a.lotteryData.single_consume=a.data.single_consume or{}
a.lotteryData.multi_consume=a.data.multi_consume or{}
a.lotteryData.rewards=a.data.rewards or{}
a.lotteryData.first_multi_consume=a.data.first_multi_consume or{}
table.insert(a.dataArray,1,a.lotteryData)
end
function resortData(a)
local b={}
local c={}
local d=g.mainData.actHappyLotteryData._draw_return_tab
table.sort(a.returnTab,function(a,b)
local c=d[tostring(a.index)]
local e=d[tostring(b.index)]
if c and not e then
return false
elseif e and not c then
return true
else
return a.playtimes<b.playtimes
end
return a.playtimes<b.playtimes
end)
table.sort(a.rewardTab,function(a,b)
if a.state~=b.state then
return a.state>b.state
end
return tonumber(a.idx)<tonumber(b.idx)
end)
end
function setList2Data(a)
a.returnTab={}
local b=a.data.return_num
for c=1,b do
local d={}
d.playtimes=a.data.raffle_times[c]or 0
d.rewards=a.data[string.format("return%s",c)]
d.index=c
table.insert(a.returnTab,d)
end
table.insert(a.dataArray,2,a.returnTab)
end
function setList3Data(a)
a.rewardTab={}
local b=a.data.task_condition
local c=#b
local d=g.mainData.actHappyLotteryData._recharge_num
local e=g.mainData.actHappyLotteryData._recharge_get
local f=0
if a.dayIndex<=a.data.login_num then
local h=tostring(a.dayIndex)
local i={}
i.rewards=a.data["login_reward"..a.dayIndex]
i.type=4
i.times=1
i.idx=tostring(1)
i.jumpId=nil
i.dayIndex=h
i.day=string.format(lang("translate_1375"),os.date("%m",g.timeManager:getServerTime()),os.date("%d",g.timeManager:getServerTime()))
i.isGet=g.mainData.actHappyLotteryData._login_tab[h]and true or false
i.state=1
if g.mainData.actHappyLotteryData._login_tab[h]then
i.state=-1
end
table.insert(a.rewardTab,i)
end
for j=1,c do
local k={}
local l=0
local m=b[j]
local n=j-#a.data.recharge_level
k.rewards=a.data.task_reward[j]
k.type=m[1]
k.times=m[2]
k.idx=tostring(j)
k.recharge_times=a.data.recharge_level[j]
k.total_recharge_num=#a.data.recharge_level
k.jumpId=k.type~=5 and a.data["jump_id"][n]or nil
k.state=0
k.isGet=false
if k.type==5 then
local o=d[k.idx]or 0
local p=e[k.idx]or 0
if p>=k.times then
k.state=-1
else
local q=o-p
if q>0 then
k.state=1
k.isGet=true
else
k.state=0
end
end
else
local r=g.mainData.actHappyLotteryData._welfare_get_info[tostring(k.idx)]
l=g.mainData.actHappyLotteryData._task_finish_num[tostring(k.type)]or 0
if l>=k.times then
k.state=r and-1 or 1
k.isGet=k.state==-1 and true or false
else
k.state=0
end
end
table.insert(a.rewardTab,k)
end
table.insert(a.dataArray,3,a.rewardTab)
end
function setList4Data(a)
a.exchangeTab={}
local b=a.data.exchange_price
local c=a.data.exchange_level_limit
local d=#b or 1
for e=1,3 do
local f={}
for h=1,d do
local i={}
local j=b[h][1]
i.exchange_price=b[h]
i.exchange_reward=a.data.exchange_reward[h]
i.times=a.data.exchange_times[h]
i.id=tostring(h)
i.type=j
i.limit=a.data.gold_exchange_condition[h]
i.level_limit=c[h]or 0
if j==a.qualityTab[e]and i.level_limit<=g.mainData.userdata.level then
f[#f+1]=i
end
end
table.insert(a.exchangeTab,e,f)
end
table.insert(a.dataArray,4,a.exchangeTab)
end
function setList5Data(a)
a.saleTab={}
local b=#a.data.gold_num
for c=1,b do
local d={}
d.type=a.qualityTab[c]
d.sale_num=a.data.gold_num[c]
d.times=a.data.limit[c]
d.id=tostring(c)
table.insert(a.saleTab,d)
end
table.insert(a.dataArray,5,a.saleTab)
end
function doGetLottery(a,b,c,d)
local e=function(b,e)a:onLottertResult(b,c,d)end
g.network:sendMsg(g.netConst.CS_ACTHAPPYLOTTERY_DRAWLOTTERY,e,{b})
end
function onLottertResult(a,b,c,d)
if type(b)~="table"then
g.alertSuspend:showAlert(lang("translate_1376"))
else
local e=#b
if e==10 and g.mainData.actHappyLotteryData._first_ten==0 then
g.mainData.actHappyLotteryData._first_ten=1
end
local f={}
local h={0,0,0}
for i=1,e do
local j=b[i]+1
local k=a.lotteryData.rewards[j]
f[i]=clone(k,true)
local l=tonumber(k[1])
if l==a.qualityTab[1]then
h[1]=h[1]+k[3]
elseif l==a.qualityTab[2]then
h[2]=h[2]+k[3]
elseif l==a.qualityTab[3]then
h[3]=h[3]+k[3]
elseif l==g.priceTypeConst.GOLD then
g.mainData.userdata:addGoldRecharge(k[3])
end
end
for m=1,3 do
a:addItemNumByType(a.qualityTab[m],h[m])
end
a:delItemNumByType(42,c)
local n=b[1]+1
g.mainData.actHappyLotteryData:addDrawTimes(n,e)
sendNotification(g.noteConst.NOTE_ACT_LOTTERY_RED_POINT)
sendNotification(g.noteConst.NOTE_ACT_LOTTERY_DRAW_NUM_ADD)
sendNotification(g.noteConst.NOTE_ACT_LOTTERY_CHANGE_ITEM_NUMBER)
if d then d(f)end
end
end
function receiveReturn(a,b,c)
local d=function(b,d)a:onLReceiveResult(d,b,c)end
g.network:sendMsg(g.netConst.CS_ACTHAPPYLOTTERY_DRAWRETURN,d,{b})
end
function onLReceiveResult(a,b,c,d)
if c=="ok"then
g.mainData.actHappyLotteryData:setDrawReturnNum(tostring(b[1]),g.timeManager:getServerTime())
sendNotification(g.noteConst.NOTE_ACT_LOTTERY_RED_POINT)
if d then d()end
else
g.alertSuspend:showAlert(lang("translate_1376"))
end
end
function doReceiveTask(a,b,c,d,e,f)
local h=function(g)a:onReceiveTaskResult(g,b,c,d,e,f)end
local i=g.netConst.CS_ACTHAPPYLOTTERY_TICKETREWARD
if c==4 then
i=g.netConst.CS_ACTHAPPYLOTTERY_TICKETREWARDLOGIN
end
g.network:sendMsg(i,h,{d})
end
function onReceiveTaskResult(a,b,c,d,e,f,h)
if b=="ok"then
if d==4 then
g.mainData.actHappyLotteryData:setLoginState(tostring(a.dayIndex))
elseif d==5 then
g.mainData.actHappyLotteryData:setRechargeTaskNum(tostring(c))
else
g.mainData.actHappyLotteryData:setTaskNum(e)
end
for i,j in pairs(f)do
a:addItemNumByType(j[1],j[3])
end
sendNotification(g.noteConst.NOTE_ACT_LOTTERY_RED_POINT)
if h then h()end
else
g.alertSuspend:showAlert(lang("translate_1376"))
end
end
function doRewardExchange(a,b,c,d,e)
local f=function(f,g)a:onLReceiveExchangeResult(b,f,c,d,e)end
g.network:sendMsg(g.netConst.CS_ACTHAPPYLOTTERY_REWARDEXCHANGE,f,{b,c})
end
function onLReceiveExchangeResult(a,b,c,d,e,f)
if c=="ok"then
g.mainData.actHappyLotteryData:addRewardExchangeData(tostring(b),d)
local h=a.data.exchange_price[tonumber(b)][3]*d
a:delItemNumByType(e,h)
sendNotification(g.noteConst.NOTE_ACT_LOTTERY_CHANGE_ITEM_NUMBER)
if f then f()end
else
g.alertSuspend:showAlert(lang("translate_1376"))
end
end
function doBuyItem(a,b,c,d,e)
local f=function(f)a:onReceiveBuyResult(b,f,c,d,e)end
g.network:sendMsg(g.netConst.CS_ACTHAPPYLOTTERY_HAPPYLOTTERYSHOP,f,{b,c})
end
function onReceiveBuyResult(a,b,c,d,e,f)
if c=="ok"then
g.mainData.actHappyLotteryData:setShopBuyNum(tostring(b),d)
a:addItemNumByType(e,d)
sendNotification(g.noteConst.NOTE_ACT_LOTTERY_CHANGE_ITEM_NUMBER)
if f then f()end
else
g.alertSuspend:showAlert(lang("translate_1376"))
end
end
function addItemNumByType(a,b,c)
if not b or not c or c==0 then return end
if b==g.priceTypeConst.HAPPY_LOTTERY_COIN then
g.mainData.actHappyLotteryData:addHappyLotteryCoin(c)
elseif b==a.qualityTab[1]then
g.mainData.actHappyLotteryData:addGoldenCup(c)
elseif b==a.qualityTab[2]then
g.mainData.actHappyLotteryData:addCopperCup(c)
elseif b==a.qualityTab[3]then
g.mainData.actHappyLotteryData:addPotteryCup(c)
end
g.mainData.actHappyLotteryData.rpNode_exchcange:clearState()
sendNotification(g.noteConst.NOTE_ACT_LOTTERY_RED_POINT)
end
function delItemNumByType(a,b,c)
if not b or not c or c==0 then return end
if b==g.priceTypeConst.HAPPY_LOTTERY_COIN then
g.mainData.actHappyLotteryData:delHappyLotteryCoin(c)
elseif b==a.qualityTab[1]then
g.mainData.actHappyLotteryData:delGoldenCup(c)
elseif b==a.qualityTab[2]then
g.mainData.actHappyLotteryData:delCopperCup(c)
elseif b==a.qualityTab[3]then
g.mainData.actHappyLotteryData:delPotteryCup(c)
end
g.mainData.actHappyLotteryData.rpNode_exchcange:clearState()
sendNotification(g.noteConst.NOTE_ACT_LOTTERY_RED_POINT)
end end)
_R("game/modules/actHappyLottery/cell/HappyLotteryCell_1",function()return function(...) module(...,_SU"BaseUI",_PS)ActHappyLotteryProxy=_RM"actHappyLottery.ActHappyLotteryProxy"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"UIEffectUtil=require"ui.UIEffectUtil"
function ctor(a)super.ctor(a)a.proxy=ActHappyLotteryProxy:ins()a:loadRes()a:initLayout()a.endId=0 a.num=0 end
function addNoter(a)g.mainData.actHappyLotteryData:bindSetter("golden_cup",a._changeItemNum,a)g.mainData.actHappyLotteryData:bindSetter("copper_cup",a._changeItemNum,a)g.mainData.actHappyLotteryData:bindSetter("pottery_cup",a._changeItemNum,a)end
function removeNoter(a)g.mainData.actHappyLotteryData:unbindSetter("golden_cup",a)g.mainData.actHappyLotteryData:unbindSetter("copper_cup",a)g.mainData.actHappyLotteryData:unbindSetter("pottery_cup",a)end
function loadRes(a)g.assetManager:loadRes"formation/zhuangbeiTX_cheng_taozhuang"end
function removeRes(a)g.assetManager:removeRes"formation/zhuangbeiTX_cheng_taozhuang"end
function initLayout(a)a.data=a.proxy.lotteryData or{}a.panel=g.baseJsonUI:new"UI_activity_happyLottery_lottery"a:addChild(a.panel)a.rewardTab={}a.lucky_cost=nil a.lottery_cost=nil if a.chooseTag==nil then local b,c=a.panel:getUIByName"Image_icon1":getPosition()a.image_lotteryBg=a.panel:getUIByName"Image_lotteryBg"a.chooseTag=UIEffectUtil:playArmature("zhuangbeiTX_cheng_taozhuang",nil,ccp(b,c),0,a.image_lotteryBg)end a.button_one=a.panel:getUIByName"Button_one"a.button_ten=a.panel:getUIByName"Button_ten"a.image_choose=a.panel:getUIByName"Image_choose"a.image_choose:setTouchEnabled(true)a.image_gou=a.panel:getUIByName"Image_gou"a.image_gou:setVisible(g.mainData.actHappyLotteryData:getIsSkipTips())if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_HAPPYLOTTERY)then return end a.goldNum=a.panel:getUIByName"Label_jinbiNum"a.copperNum=a.panel:getUIByName"Label_yinbiNum"a.potteryNum=a.panel:getUIByName"Label_tongbiNum"a.panel:getUIByName"Label_itemNum1":setText(a.data.single_consume[1][3])a.panel:getUIByName"Label_itemNum2":setText(a.data.single_consume[2][3])a.discountTag=a.panel:getUIByName"Image_zhekou"a.label_discount=a.panel:getUIByName"Label_zhekou"a.goldNum:setText(g.mainData.actHappyLotteryData.golden_cup)a.copperNum:setText(g.mainData.actHappyLotteryData.copper_cup)a.potteryNum:setText(g.mainData.actHappyLotteryData.pottery_cup)g.util.addLabelStroke(a.panel:getUIByName"Label_introduction",ccc3(104,13,0))g.util.addLabelStroke(a.panel:getUIByName"Label_choose",ccc3(104,13,0))a:checkIsMultied()a:initIcon()a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:addNoter()end
function checkIsMultied(a)if g.mainData.actHappyLotteryData._first_ten and g.mainData.actHappyLotteryData._first_ten~=0 then a.rewardTab=a.data.multi_consume a.discountTag:setVisible(false)else a.rewardTab=a.data.first_multi_consume local b=a.data.multi_consume local c=a.rewardTab[1][3]/b[1][3]local d=c>=1 a.discountTag:setVisible(not d)a.label_discount:setText(string.format(lang"dzj_str_10",c*10))end a.panel:getUIByName"Label_itemNum3":setText(a.rewardTab[1][3])a.panel:getUIByName"Label_itemNum4":setText(a.rewardTab[2][3])end
function _changeItemNum(a)if a.goldNum and a.copperNum and a.potteryNum then a.goldNum:setText(g.mainData.actHappyLotteryData.golden_cup)a.copperNum:setText(g.mainData.actHappyLotteryData.copper_cup)a.potteryNum:setText(g.mainData.actHappyLotteryData.pottery_cup)end end
function initIcon(a,b)a.rewardData=a.data.rewards or{}for c=1,#a.rewardData do local d=g.priceIconFactory:createIconByTable(a.rewardData[c],g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)if d then a.panel:getUIByName(string.format("Panel_icon%d",c)):addChild(d)d:setPosition(ccp(-10,-8))end end end
function setButtonTouchEnable(a,b)if a.button_one and a.button_ten and a.image_choose then a.button_one:setTouchEnabled(b)a.button_ten:setTouchEnabled(b)a.image_choose:setTouchEnabled(b)end end
function createTabEvent(a)local b={}b.Button_one=function()a:sendDoLottery(1)end b.Button_ten=function()a:sendDoLottery(2)end b.Image_choose=function()a:selected()end return b end
function createTabSound(a)local b={}b.Button_one=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_ten=g.soundConst.SOUND_UI_NORMAL_CLICK b.Image_choose=g.soundConst.SOUND_SELECTED return b end
function selected(a)local b=g.mainData.actHappyLotteryData:getIsSkipTips()g.mainData.actHappyLotteryData:setIsSkipTips(not b)a.image_gou:setVisible(not b)end
function sendDoLottery(a,b)local c=function()if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_HAPPYLOTTERY)or g.mainData.actHappyLotteryData:getReadOnlyState()then g.alertSuspend:showAlert(lang"dzj_str_5")return end a:checkLottery(b)end g.festivalManager:updateRemoteCsv(c)end
function checkLottery(a,b)if b==1 then a.lucky_cost=a.data.single_consume[1][3]a.lottery_cost=a.data.single_consume[2][3]else a.lucky_cost=a.rewardTab[1][3]a.lottery_cost=a.rewardTab[2][3]end local c=function()a.proxy:doGetLottery(b,a.lottery_cost,function(b)g.spendManager:spendByInfo(g.priceTypeConst.GOLD,a.lucky_cost)a:checkIsMultied()a:doLottery(b)end)end if g.mainData.userdata.gold<a.lucky_cost then g.alertSuspend:showAlert(lang"world_team_23")return end if g.mainData.actHappyLotteryData.happy_lottery_coin<a.lottery_cost then local d=function()sendNotification"jump_to_button1"end g.alertManager:showAlert(lang"translate_1617",d,lang"friend_18",nil,lang"ui_2568",lang"friend_20",true)return end local e=function(a)g.mainData.actHappyLotteryData:setShowBuyFlag(a)end local f=g.mainData.actHappyLotteryData:getShowBuyFlag()if f then c()else local h={cancelCb=nil,sureCb=c,tip1=string.format(lang"translate_1383",a.lucky_cost,a.lucky_cost),tip2="",spendNum=0,title=lang"prompt",cancelBtnText=lang"cancel",sureBtnText=lang"ok",alertType=1,selecteCb=e}g.moduleManager.open(g.panelNameConst.spendGoldPanel,h)end end
_B(_M,"createInstance",199)
function dispose(a)a.proxy=nil a:removeRes()a:removeNoter()super.dispose(a)end
if not _patchedDeepAudit3V1_scripts_game_modules_actHappyLottery_cell_HappyLotteryCell_1_lua then _patchedDeepAudit3V1_scripts_game_modules_actHappyLottery_cell_HappyLotteryCell_1_lua=true function doLottery(a,b)if type(b)~="table"or next(b)==nil then a:setButtonTouchEnable(true)return end local c=g.mainData.actHappyLotteryData._resultNum+1 local d=c%12 if d==0 then d=12 end local e=a.panel and a.panel:getUIByName(string.format("Image_icon%d",d))if e and a.chooseTag and not tolua.isnull(a.chooseTag)then local f,h=e:getPosition()a.chooseTag:setPosition(ccp(f,h))end a.num=c a.endId=c g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b,true)a:setButtonTouchEnable(true)end end if not _patchedRecheck4HappyLotteryCatV1 then _patchedRecheck4HappyLotteryCatV1=true local d=initLayout function initLayout(a)if d then d(a)end if a.panel and not tolua.isnull(a.panel)then local b=a.panel:getUIByName"Panel_cat"if b and not tolua.isnull(b)and b:getChildrenCount()==0 and g.spineSpriteManager then local c,e=pcall(g.spineSpriteManager.getEffectSprite,g.spineSpriteManager,"choujiangxiaomao","choujiangxiaomao")if c and e and not tolua.isnull(e)then b:addChild(e)pcall(e.playAnimation,e,"choujiangxiaomao",true)end end end end end end end,true)
_R("game/modules/actHappyLottery/cell/HappyLotteryCell_2",function(...) module(...,_SU"BaseListViewCell",_PS)
ActHappyLotteryProxy=_RM"actHappyLottery.ActHappyLotteryProxy"
function ctor(a)
super.ctor(a)
a.proxy=ActHappyLotteryProxy:ins()
a:initlayout()
end
function initlayout(a)
a.items={}
a.panel=g.baseJsonUI:new("UI_activity_happyLottery_return")
a:addChild(a.panel)
a.taskTxt=a.panel:getUIByName("Label_intro")
a.timesLabel=a.panel:getUIByName("Label_num")
a.button_have=a.panel:getUIByName("Button_have")
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"
a.getIcon=ImageView:create()
a.getIcon:setAnchorPoint(CCPoint(0.5,0.5))
a.getIcon:loadTexture(b)
a.getIcon:setPosition(ccp(779,60))
a:addChild(a.getIcon)
a.getIcon:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Button_have"]=function(...)a:getReward()end
return b
end
_B(_M,"createTabSound",1951)
function setData(a,b,c)
super.setData(a,b,c)
a.playTimes=g.mainData.actHappyLotteryData._drawn_num or 0
a.times=b["playtimes"]or 0
a.reward=b["rewards"]or{}
a.fn=b["fn"]
a.index=b["index"]
a.taskTxt:setText(string.format(lang("translate_1390"),a.times))
a:closeItems()
a:createIcon()
a:setCellState()
end
function getReward(a)
if g.util:checkBagsFullByRewards(a.reward)then
return
end
local b=function()
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_HAPPYLOTTERY)or g.mainData.actHappyLotteryData:getReadOnlyState()then
g.alertSuspend:showAlert(lang("dzj_str_5"))
return
end
g.rewardManager:addRewardsByFixTb(a.reward,false)
a.proxy:receiveReturn(a.index,function()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
a:setCellState()
if a.fn then a.fn()end
end)
end
g.festivalManager:updateRemoteCsv(b)
end
function setCellState(a)
local b=g.mainData.actHappyLotteryData._draw_return_tab[tostring(a.index)]or nil
local c=a.playTimes
if(a.playTimes>=a.times)then
if b then
a.button_have:setTouchEnabled(false)
a.button_have:setVisible(false)
a.getIcon:setVisible(true)
else
a.button_have:setTouchEnabled(true)
a.button_have:setVisible(true)
a.getIcon:setVisible(false)
g.util:shader(a.button_have,0,true)
end
c=a.times
else
a.button_have:setTouchEnabled(false)
a.button_have:setVisible(true)
a.getIcon:setVisible(false)
g.util:shader(a.button_have,1,true)
end
a.timesLabel:setText(string.format("%d/%d",c,a.times))
end
function createIcon(a)
for b=1,#a.reward do
local c=g.priceIconFactory:createIconByTable(a.reward[b],g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true)
if c then
a:addChild(c)
local d=30+(120*(b-1))
c:setPosition(ccp(d,8))
a.items[b]=c
end
end
end
_B(_M,"closeItems",4346,"dispose",965) end)
_R("game/modules/actHappyLottery/cell/HappyLotteryCell_3",function(...) module(...,_SU"BaseListViewCell",_PS)
ActHappyLotteryProxy=_RM"actHappyLottery.ActHappyLotteryProxy"
function ctor(a)
super.ctor(a)
a.typeDesc={
lang("translate_1384"),
lang("translate_1385"),
lang("translate_1386"),
lang("translate_1387"),
lang("translate_1388"),
}
a.state=-1
a.proxy=ActHappyLotteryProxy:ins()
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"
a.getIcon=ImageView:create()
a.getIcon:setAnchorPoint(CCPoint(0.5,0.5))
a.getIcon:loadTexture(b)
a.getIcon:setPosition(ccp(779,60))
a:addChild(a.getIcon,10)
a.getIcon:setVisible(false)
a:initlayout()
end
function initlayout(a)
a.items={}
a.panel=g.baseJsonUI:new("UI_activity_happyLottery_reward")
a:addChild(a.panel)
a.playTimes=a.proxy.taskTimes or 0
a.taskTxt=a.panel:getUIByName("Label_intro")
a.timesLabel=a.panel:getUIByName("Label_num")
a.label_tips=a.panel:getUIByName("Label_tips")
a.button_have=a.panel:getUIByName("Button_have")
a.button_go=a.panel:getUIByName("Button_go")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabEvent",4382,"createTabSound",3364)
function setData(a,b,c)
super.setData(a,b,c)
a.times=b["times"]or 0
a.reward=b["rewards"]or{}
a.type=b["type"]
a.idx=b["idx"]
a.state=b["state"]
a.jumpId=b["jumpId"]
a.day=b["day"]
a.dayIndex=b["dayIndex"]
a.cell_idx=c
a.total_recharge_num=b["total_recharge_num"]
a.recharge_times=b["recharge_times"]
a.fn=b["fn"]
a:closeItems()
a:createIcon()
a:setBtncell()
a:setDesc()
end
function setDesc(a)
local b=a.times
if a.type==5 and a.recharge_times then
b=a.recharge_times/10
elseif a.type==4 and a.day then
b=a.day
end
a.taskTxt:setText(string.format(a.typeDesc[a.type],b))
end
function getReward(a)
local b=function()
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_HAPPYLOTTERY)or g.mainData.actHappyLotteryData:getReadOnlyState()then
g.alertSuspend:showAlert(lang("dzj_str_5"))
return
end
if a.state==0 then
if a.type==5 then
g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_RECHARGE)
g.moduleManager.close(g.panelNameConst.ActHappyLotteryPanel)
else
g.linkTargetManager:linkById(a.jumpId,nil,function()
g.moduleManager.close(g.panelNameConst.ActHappyLotteryPanel)
end)
end
return
end
a:doSendReceive()
end
g.festivalManager:updateRemoteCsv(b)
end
function doSendReceive(a)
local b=a.reward[3]
local c={a.reward}
if a.type==4 then
for d,e in pairs(a.reward)do
if e[1]==g.priceTypeConst.HAPPY_LOTTERY_COIN then
b=e[3]
end
end
c=a.reward
end
a.proxy:doReceiveTask(a.idx,a.type,a.idx,c,function()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)
if a.type==4 then
for b,d in pairs(a.reward)do
if d[1]==g.priceTypeConst.GOLD then
g.mainData.userdata:addGoldRecharge(d[3])
end
end
end
a.state=-1
a:setBtncell()
local e=a.proxy.dataArray[3]
e[a.cell_idx].state=a.state
if a.fn then a.fn()end
end)
end
function setBtncell(a)
local b=0
local c=""
if a.type==4 then
b=1
if g.mainData.actHappyLotteryData._login_tab[a.dayIndex]then
a.state=-1
end
c=""
a.timesLabel:setVisible(false)
a.label_tips:setVisible(false)
elseif a.type==5 then
local d=g.mainData.actHappyLotteryData._recharge_get[a.idx]or 0
b=g.mainData.actHappyLotteryData._recharge_num[a.idx]or 0
if d>=a.times then
b=a.times
a.state=-1
else
local e=b-d
if e>0 then
a.state=1
else
a.state=0
end
end
a.timesLabel:setVisible(true)
a.label_tips:setVisible(true)
c=""
else
local f=g.mainData.actHappyLotteryData._welfare_get_info[tostring(a.idx)]
b=g.mainData.actHappyLotteryData._task_finish_num[tostring(a.type)]or 0
if b>=a.times then
a.state=f and-1 or 1
else
a.state=0
end
a.timesLabel:setVisible(true)
a.label_tips:setVisible(true)
c=lang("translate_1389")
end
b=b>a.times and a.times or b
a:setButtonState()
a.label_tips:setText(c)
a.timesLabel:setText(string.format("%d/%d",b,a.times))
end
function setButtonState(a)
if a.state==0 then
a.button_have:setVisible(false)
a.button_go:setVisible(true)
a.getIcon:setVisible(false)
elseif a.state==1 then
a.button_have:setVisible(true)
a.button_go:setVisible(false)
a.getIcon:setVisible(false)
elseif a.state==-1 then
a.button_have:setVisible(false)
a.button_go:setVisible(false)
a.getIcon:setVisible(true)
end
end
function createIcon(a)
if a.type==4 then
for b=1,#a.reward do
local c=g.priceIconFactory:createIconByTable(a.reward[b],g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
if c then
a:addChild(c)
c:setPosition(ccp(30+(b-1)*120,5))
table.insert(a.items,b,c)
end
end
else
local d=g.priceIconFactory:createIconByTable(a.reward,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
if d then
a:addChild(d)
d:setPosition(ccp(30,5))
table.insert(a.items,1,d)
end
end
end
function closeItems(a)
for b=1,#a.items do
if a.items then a.items[b]:removeFromParentAndCleanup(true)end
end
a.items={}
end
_B(_M,"dispose",965) end)
_R("game/modules/actHappyLottery/cell/HappyLotteryCell_4",function(...) module(...,_SU"BaseListViewCell",_PS)
ActHappyLotteryProxy=_RM"actHappyLottery.ActHappyLotteryProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a)
super.ctor(a)
a.proxy=ActHappyLotteryProxy:ins()
a.items={}
a.items2={}
a.itemType=""
a.panel=g.baseJsonUI:new("UI_activity_happyLottery_exchange")
a:addChild(a.panel)
a.label_number=a.panel:getUIByName("Label_number")
a.label_progress=a.panel:getUIByName("Label_condition")
a.label_intro=a.panel:getUIByName("Label_intro")
a.button_get=a.panel:getUIByName("Button_get")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Button_get"]=function()a:doCheckExchange()end
return b
end
function createTabSound(a)
local b={}
b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function doCheckExchange(a)
local b=function(b)
if(b and b.id~=a.id)then
return
end
local c=function()
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_HAPPYLOTTERY)then
g.alertSuspend:showAlert(lang("dzj_str_5"))
return
end
local c=b and b.num or 1
local d=clone(a.exchange_reward,true)
d[3]=d[3]*c
a:doExchange(b.id,c,a.key,d)
end
g.festivalManager:updateRemoteCsv(c)
end
g.moduleManager.open(g.panelNameConst.batchBuyPanel,{id=a.id,rewardData=a.exchange_reward,
canBuyNum=a.canBuyNum,priceType=a.exchange_price[1],priceNum=a.exchange_price[3],
priceId=a.exchange_price[2],
sureCb=b
})
end
function doExchange(a,b,c,d,e)
local f=g.mainData.actHappyLotteryData[a.itemType]
if a.exchange_price[3]*c>f then
g.alertSuspend:showAlert(lang("translate_1379"))
return
end
if g.util:checkBagsFullByRewards({e})then
return
end
a.proxy:doRewardExchange(b,c,d,function(b)
g.rewardManager:addRewardsByFixTb({e},false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{e})
a:setBtnState()
end)
end
function createTabSound(a)
local b={}
b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function setData(a,b,c)
super.setData(a,b,c)
a.exchange_price=b.exchange_price or{}
a.exchange_reward=b.exchange_reward or{}
a.id=b.id or"1"
a.key=b.type or 43
a.times=b.times or 0
a.limit=b.limit or 0
a:setItemTypeNum()
a:setBtnState()
a:closeItems()
a:setIcon()
end
function setItemTypeNum(a)
if a.key==g.priceTypeConst.GOLDEN_CUP then
a.itemType="golden_cup"
elseif a.key==g.priceTypeConst.COPPER_COIN then
a.itemType="copper_cup"
elseif a.key==g.priceTypeConst.POTTERY_COIN then
a.itemType="pottery_cup"
end
end
function setIcon(a)
local b=g.priceIconFactory:createIconByTable(a.exchange_price,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true)
if b then
a:addChild(b)
b:setPosition(ccp(20,8))
table.insert(a.items2,b)
end
local c=g.priceIconFactory:createIconByTable(a.exchange_reward,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true)
if c then
a:addChild(c)
local d=230
c:setPosition(ccp(d,8))
table.insert(a.items,c)
end
end
function closeItems(a)
for b=1,#a.items do
if a.items[b]then a.items[b]:removeFromParentAndCleanup(true)end
end
for c=1,#a.items2 do
if a.items2[c]then a.items2[c]:removeFromParentAndCleanup(true)end
end
a.items={}
a.items2={}
end
function setBtnState(a)
local b=g.mainData.actHappyLotteryData.exchange_tab[a.id]or 0
local c=g.mainData.actHappyLotteryData[a.itemType]
local d=g.mainData.actHappyLotteryData._drawn_num or 0
a.canBuyNum=a.times-b
if a.limit<=d then
if(b>=a.times)or(c<a.exchange_price[3])then
a.button_get:setTouchEnabled(false)
g.util:shader(a.button_get,1,true)
else
a.button_get:setTouchEnabled(true)
g.util:shader(a.button_get,0,true)
end
else
a.button_get:setTouchEnabled(false)
g.util:shader(a.button_get,1,true)
end
if a.limit==0 then
a.label_progress:setVisible(false)
a.label_intro:setVisible(true)
else
local e=d>a.limit and a.limit or d
a.label_progress:setVisible(true)
a.label_intro:setVisible(false)
a.label_progress:setText(string.format(lang("translate_1380"),e,a.limit))
end
a.canBuyNum=b>=a.times and 0 or a.canBuyNum
a.label_number:setText(string.format("%d/%d",a.canBuyNum,a.times))
end
_B(_M,"dispose",4045) end)
_R("game/modules/actHappyLottery/cell/HappyLotteryCell_5",function(...) module(...,_SU"BaseListViewCell",_PS)
ActHappyLotteryProxy=_RM"actHappyLottery.ActHappyLotteryProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a)
super.ctor(a)
a.proxy=ActHappyLotteryProxy:ins()
a.items={}
a.cost_num=1
a.canBuyNum=0
a.panel=g.baseJsonUI:new("UI_activity_happyLottery_sale")
a:addChild(a.panel)
a.buyTimes=a.proxy.buyTimes or 0
a.label_number=a.panel:getUIByName("Label_number")
a.button_get=a.panel:getUIByName("Button_get")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Button_get"]=function()a:doBuyItem()end
return b
end
_B(_M,"createTabSound",1945)
function setData(a,b,c)
super.setData(a,b,c)
a.type=b.type or{}
a.sale_num=b.sale_num or{}
a.times=b.times or 0
a:closeItems()
a.id=b.id
a:setIcon()
a:setBtnState()
end
function setIcon(a)
local b=g.priceIconFactory:createIconByTable({2,0,a.sale_num},g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
if b then
a:addChild(b)
b:setPosition(ccp(20,2))
end
local c=g.priceIconFactory:createIconByTable({a.type,0,1},g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
if c then
a:addChild(c)
c:setPosition(ccp(230,2))
end
end
function doBuyItem(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_HAPPYLOTTERY)or g.mainData.actHappyLotteryData:getReadOnlyState()then
g.alertSuspend:showAlert(lang("dzj_str_5"))
return
end
if g.mainData.userdata.gold<a.sale_num*a.cost_num then
g.alertSuspend:showAlert(lang("translate_1377"))
return
end
local b=function(b)
if(b and b.id~=a.id)then
return
end
local c=function()
a.cost_num=b and b.num or 1
a:doBuy(b.id,a.cost_num)
end
g.festivalManager:updateRemoteCsv(c)
end
g.moduleManager.open(g.panelNameConst.batchBuyPanel,{id=a.id,rewardData={a.type,0,1},
canBuyNum=a.canBuyNum,priceType=2,priceNum=a.sale_num,
priceId=0,
sureCb=b
})
end
function doBuy(a,b,c)
local d=g.mainData.actHappyLotteryData.sell_tab[a.id]or 0
if c+d>a.times then
g.alertSuspend:showAlert(lang("translate_1378"))
return
end
a.proxy:doBuyItem(b,c,a.type,function(b)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{{a.type,0,c}})
g.spendManager:spendByInfo(g.priceTypeConst.GOLD,a.sale_num*a.cost_num)
a:setBtnState()
end)
end
function setBtnState(a)
local b=g.mainData.actHappyLotteryData.sell_tab[a.id]or 0
a.canBuyNum=a.times-b
if b>=a.times then
num=0
a.button_get:setTouchEnabled(false)
g.util:shader(a.button_get,1,true)
else
a.button_get:setTouchEnabled(true)
g.util:shader(a.button_get,0,true)
end
a.label_number:setText(string.format("%d/%d",a.canBuyNum,a.times))
end
_B(_M,"closeItems",4346,"dispose",4045) end)
_R("game/modules/actHappyLottery/component/ActHappyLotteryAdapter1",function(...) module(...,seeall("lib.Class"),_PS)
HappyLotteryCell1=_RM"actHappyLottery.cell.HappyLotteryCell_1"
view=nil
proxy=nil
function regUI(a,b)
local c=HappyLotteryCell1:new()
a.view=b:getUIByName("Panel_wheel")
a.view:addChild(c)
end
function show(a,b)a.view:setVisible(b)end
_B(_M,"initData",36) end)
_R("game/modules/actHappyLottery/component/ActHappyLotteryAdapter2",function(...) module(...,seeall("lib.Class"),_PS)
HappyLotteryCell2=_RM"actHappyLottery.cell.HappyLotteryCell_2"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
view=nil
_listViewAdapter=nil
proxy=nil
initFlag=nil
function regUI(a,b)
a.view=b:getUIByName("ListView_label1")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.view,HappyLotteryCell2,165,3)
a.titleView=b:getUIByName("Image_label1")
a.initFlag=true
end
_B(_M,"show",2163)
function initData(a)
if not a.initFlag then return end
local b=a.proxy.dataArray[2]
for c,d in pairs(b)do
d.fn=function()
a.proxy:resortData()
a._listViewAdapter:resetData(b)
end
end
a._listViewAdapter:resetData(b)
a.initFlag=false
end
function updateData(a)local b=a.proxy.dataArray[2]a._listViewAdapter:resetData(b)end end)
_R("game/modules/actHappyLottery/component/ActHappyLotteryAdapter3",function(...) module(...,seeall("lib.Class"),_PS)
HappyLotteryCell3=_RM"actHappyLottery.cell.HappyLotteryCell_3"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
view=nil
_listViewAdapter=nil
proxy=nil
initFlag=nil
function regUI(a,b)
a.view=b:getUIByName("ListView_label2")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.view,HappyLotteryCell3,140,3)
a.titleView=b:getUIByName("Image_label2")
a.initFlag=true
end
_B(_M,"show",2163)
function initData(a)
if not a.initFlag then return end
local b=a.proxy.dataArray[3]
for c,d in pairs(b)do
d.fn=function()
a.proxy:resortData()
a._listViewAdapter:resetData(b)
end
end
a._listViewAdapter:resetData(b)
a.initFlag=false
end
_B(_M,"updateData",2) end)
_R("game/modules/actHappyLottery/component/ActHappyLotteryAdapter4",function(...) module(...,seeall("lib.Class"),_PS)
HappyLotteryCell4=_RM"actHappyLottery.cell.HappyLotteryCell_4"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TabButtonList=_RU"TabButtonList"
view=nil
_listViewAdapter=nil
subIndex=nil
data=nil
proxy=nil
initFlag=nil
function regUI(a,b)
a.view=b:getUIByName("ListView_label3")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.view,HappyLotteryCell4,165,3)
a.subIndex=1
local c={}
a.Button_exchange1=b:getUIByName("Button_gold")
a.Button_exchange2=b:getUIByName("Button_silver")
a.Button_exchange3=b:getUIByName("Button_copper")
a.img_rp1=b:getUIByName("Image_red6")
a.img_rp2=b:getUIByName("Image_red7")
a.img_rp3=b:getUIByName("Image_red8")
a.titleView=b:getUIByName("Image_label3")
a.exchangeButtons=TabButtonList:new()
a.exchangeButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.exchangeButtons:setAllDefaultSound()
c[a.Button_exchange1]=function()a:exchangeCallback(1)end
c[a.Button_exchange2]=function()a:exchangeCallback(2)end
c[a.Button_exchange3]=function()a:exchangeCallback(3)end
a.exchangeButtons:setButtons(c)
a.exchangeButtons:setDefaultSelect(a.Button_exchange1)
a.initFlag=true
end
function show(a,b)
a.view:setVisible(b)
a.titleView:setVisible(b)
for c=1,3 do
a[string.format("Button_exchange%d",c)]:setVisible(b)
end
end
function initData(a)
if not a.initFlag then return end
a.data=a.proxy.dataArray[4]
a._listViewAdapter:resetData(a.data[a.subIndex]or{})
a.initFlag=false
end
function updateData(a)
a.data=a.proxy.dataArray[4]
a._listViewAdapter:resetData(a.data[a.subIndex]or{})
end
function exchangeCallback(a,b)a.subIndex=b a._listViewAdapter:resetData(a.data[a.subIndex])end
function showExchangeRp(a)
local b=g.mainData.actHappyLotteryData.exchangeRpTab
for c=1,3 do
local d=b[c]or false
a[string.format("img_rp%s",c)]:setVisible(d)
end
end end)
_R("game/modules/actHappyLottery/component/ActHappyLotteryAdapter5",function(...) module(...,seeall("lib.Class"),_PS)
HappyLotteryCell5=_RM"actHappyLottery.cell.HappyLotteryCell_5"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
view=nil
_listViewAdapter=nil
proxy=nil
initFlag=nil
function regUI(a,b)
a.view=b:getUIByName("ListView_label4")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.view,HappyLotteryCell5,140,3)
a.titleView=b:getUIByName("Image_label4")
a.initFlag=true
end
_B(_M,"show",2163)
function initData(a)
if not a.initFlag then return end
local b=a.proxy.dataArray[5]
a._listViewAdapter:resetData(b)
a.initFlag=false
end
_B(_M,"updateData",2) end)
