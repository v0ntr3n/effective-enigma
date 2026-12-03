local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/activitySaveGold/ActivitySaveGoldExchangeCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
DisCountItemCell=_RM"activity.actDiscount.components.DisCountItemCell"
SaveGoldProxy=_RM"activitySaveGold.ActivitySaveGoldProxy"
_B(_M,"ctor",2396)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_activity_saveGold_exchange_duihuan")
a:addChild(a._panel)
a._labelNum=a._panel:getUIByName("Label_number")
a._btnGet=a._panel:getUIByName("Button_get")
a._icon=a._panel:getUIByName("Image_gold")
a._listView=a._panel:getUIByName("ListView_discount")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._listView,nil,100,10,1,105,0)
a._listViewAdapter:regCellCreater(a._cellCreater,a)
a._panel:addEvent(a:_createEventTab())
a._panel:addTouchBeginSoundMap(a:_createTabSound())
end
_B(_M,"_cellCreater",4526)
function _createEventTab(a)
local b={}
b["Button_get"]=function()
a:_exchange()
end
return b
end
function _createTabSound(a)
local b={}
b["Button_get"]=5
return b
end
function _exchange(a)
local b=a.data.exchange_times-g.mainData.activitySaveGoldData:getExchangeStatusById(a.data.id)
local c=math.floor(g.mainData.activitySaveGoldData:getTicket()/a.data.exchange_price[1][3])
local d=math.min(b,c)
if a.data.exchange_reward_type==1 then
g.moduleManager.open(g.panelNameConst.batchBuyPanel,{
id=a.data.id,
rewardData=a.data.exchange_reward[1],
flag="ActivitySaveGoldExchangeCell",
canBuyNum=d,
priceType=a.data.exchange_price[1][1],
priceNum=a.data.exchange_price[1][3],
sureCb=function(b)
a._proxy:exchangeRewards(b.id,b.num)
end
})
else
g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{
data=a.data.exchange_reward,
id=a.data.id,
num=d,
flag="ActivitySaveGoldExchangeCell",
sureCb=function(b)
a._proxy:exchangeRewards(b.id,b.num,b.index)
end
})
end
end
function _updateView(a)
local b=a.data.exchange_times-g.mainData.activitySaveGoldData:getExchangeStatusById(a.data.id)
a._labelNum:setText(b.."/"..a.data.exchange_times)
local c=g.spendManager:checkIsEnoughByFixSingleData({a.data.exchange_price[1][1],a.data.exchange_price[1][3]})
if b>0 and c then
a._btnGet:setTouchEnabled(true)
g.util:shader(a._btnGet,0,true)
else
a._btnGet:setTouchEnabled(false)
g.util:shader(a._btnGet,1,true)
end
end
function setData(a,b)
a.data=b
local c={}
for d,e in ipairs(b.exchange_reward)do
c[d]={reward=e,type=b.exchange_reward_type,max=#b.exchange_reward}
end
a._listViewAdapter:resetData(c)
a:_initIcon(b.exchange_price)
a:_updateView()
end
function _initIcon(a,b)
for c,d in ipairs(b)do
local e=g.priceIconFactory:createIconByTable(d,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,true)
a._icon:addChild(e)
end
end end)
_R("game/modules/activitySaveGold/ActivitySaveGoldPanel",function(...) module(...,_SU"BasePanel",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
SaveGoldProxy=_RM"activitySaveGold.ActivitySaveGoldProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TabButtonList=_RU"TabButtonList"
SaveGoldTaskCell=_RM"activitySaveGold.ActivitySaveGoldTaskCell"
SaveGoldExchangeCell=_RM"activitySaveGold.ActivitySaveGoldExchangeCell"
SaveGoldRewardCell=_RM"activitySaveGold.ActivitySaveGoldRewardCell"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
UIEffectUtil=_RU"UIEffectUtil"
function ctor(a,b)
super.ctor(a,b)
a._proxy=SaveGoldProxy:ins()
a._proxy:checkDataAvialable(function()
a:initLayout()
a:_initTimer()
a:_initButtons()
a:_initLihui()
a:_updateView()
a:refreshAllTabRed()
a:panelReady()
a:_addNote()
end)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_activity_saveGold_exchange_main")
a:addWidget(a._panel)
a._labelTime=a._panel:getUIByName("Label_deadline")
a._labelTimeDes=a._panel:getUIByName("Label_deadline1")
a._panelTimes=a._panel:getUIByName("Panel_times")
a._labelTimes=g.baseNumberImage:new(g.numberImageConst.LV_BIG_TYPE,0)
a._panelTimes:addChild(a._labelTimes)
a._labelTimes:setScale(0.6)
a._labelTimes:setAnchorPoint(ccp(0.5,0.5))
a._labelChargeProgress=a._panel:getUIByName("Label_jinduNum")
a._labelIntroduction=a._panel:getUIByName("Label_introduction")
a._panelRechargeNum=a._panel:getUIByName("Panel_rechargeNum")
a._labelRechargeNum=g.baseNumberImage:new(g.numberImageConst.LV_BIG_TYPE,0)
a._panelRechargeNum:addChild(a._labelRechargeNum)
a._labelRechargeNum:setScale(0.6)
a._labelRechargeNum:setAnchorPoint(ccp(0.5,0.5))
a._progressBar=a._panel:getUIByName("ProgressBar_progress")
a._imageRecharged=a._panel:getUIByName("Image_recharged")
a._btnRecharge=a._panel:getUIByName("Button_recharge")
a._buttonActivityTask=a._panel:getUIByName("Button_activity1")
a._buttonActivityExchange=a._panel:getUIByName("Button_activity2")
a._buttonActivityReward=a._panel:getUIByName("Button_activity3")
a._redTask=a._panel:getUIByName("Image_red1")
a._redExchange=a._panel:getUIByName("Image_red2")
a._redReward=a._panel:getUIByName("Image_red3")
a._listViewTask=a._panel:getUIByName("ListView_label1")
a._listViewExchange=a._panel:getUIByName("ListView_label2")
a._listViewReward=a._panel:getUIByName("ListView_label3")
a._panelHero=a._panel:getUIByName("Panel_hero")
a._labelDes1=a._panel:getUIByName("Label_jinduDes")
a._labelDes2=a._panel:getUIByName("Label_jinduDes1")
a._labelDes3=a._panel:getUIByName("Label_jinduDes2")
for b=1,3 do
g.util.addLabelStrokeHex(a["_labelDes"..b],"680d00",2)
end
g.util.addLabelStrokeHex(a._labelIntroduction,"7e2003",2)
g.util.addLabelStrokeHex(a._labelChargeProgress,"1f2222",1)
a._resourcesUI=ResourcesFreeCombineUI:new()
a:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.SAVE_GOLD_TICKET,g.priceTypeConst.SAVE_GOLD_COIN,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
a._panel:addEvent(a:_createEventTab())
a._panel:addTouchBeginSoundMap(a:_createTabSound())
a._rechargeBtnPosX=a._btnRecharge:getPositionX()
end
function _initButtons(a)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={[a._buttonActivityTask]=5,[a._buttonActivityExchange]=5,[a._buttonActivityReward]=5}
a.tabButtons:setTouchBeginSoundMap(b)
local c={}
c[a._buttonActivityTask]=function()a:_onTabTask()end
c[a._buttonActivityExchange]=function()a:_onTabExchange()end
c[a._buttonActivityReward]=function()a:_onTabReward()end
a.tabButtons:setButtons(c)
if a._currentStep==2 then
a.tabButtons:setDefaultSelect(a._buttonActivityExchange)
a:_onTabExchange()
a._buttonActivityReward:setVisible(true)
else
a.tabButtons:setDefaultSelect(a._buttonActivityTask)
a:_onTabTask()
a._buttonActivityReward:setVisible(false)
end
end
function _onTabTask(a)
a._listViewTask:setVisible(true)
a._listViewExchange:setVisible(false)
a._listViewReward:setVisible(false)
if g.mainData.activitySaveGoldData:getCurrentStep()==2 then
g.alertSuspend:showAlert(lang("solo_not_begin"))
end
if not a._listViewAdapterTask then
a._listViewAdapterTask=ListViewWithBaseCellAdapter:new()
a._listViewAdapterTask:regUI(a._listViewTask,nil,140,0,1,870,0)
a._listViewAdapterTask:regCellCreater(a._cellCreaterTask,a)
a._listViewAdapterTask:resetData(a:_taskSort(g.mainData.activitySaveGoldData:getTasksTab()))
end
end
function _onTabExchange(a)
a._listViewTask:setVisible(false)
a._listViewExchange:setVisible(true)
a._listViewReward:setVisible(false)
if not a._listViewAdapterExchange then
a._listViewAdapterExchange=ListViewWithBaseCellAdapter:new()
a._listViewAdapterExchange:regUI(a._listViewExchange,nil,165,0,1,870,0)
a._listViewAdapterExchange:regCellCreater(a._cellCreaterExchange,a)
a._listViewAdapterExchange:resetData(a:_exchangeSort(g.mainData.activitySaveGoldData:getExchangeRewardsTab()))
end
end
function _onTabReward(a)
a._listViewTask:setVisible(false)
a._listViewExchange:setVisible(false)
a._listViewReward:setVisible(true)
if not a._listViewAdapterReward then
a._listViewAdapterReward=ListViewWithBaseCellAdapter:new()
a._listViewAdapterReward:regUI(a._listViewReward,nil,140,0,1,870,0)
a._listViewAdapterReward:regCellCreater(a._cellCreaterReward,a)
a._listViewAdapterReward:resetData(a:_rebateSort(g.mainData.activitySaveGoldData:getRewardsTab()))
end
end
function _initLihui(a)
local b,c,d=1446,0,50
a._heroLihui=g.spineSpriteManager:getLihuiSprite(b)
a._panelHero:addChild(a._heroLihui)
a._heroLihui:setAnchorPoint(ccp(0.5,0.5))
a._heroLihui:setScale(1.1)
end
function _cellCreaterTask(a)
local b=a._listViewAdapterTask:getCellByCellTypeFromPool("SaveGoldTaskCell")
if b~=nil then
return b
end
b=SaveGoldTaskCell:new()
b:setCellType("SaveGoldTaskCell")
return b
end
function _cellCreaterExchange(a)
local b=a._listViewAdapterExchange:getCellByCellTypeFromPool("SaveGoldExchangeCell")
if b~=nil then
return b
end
b=SaveGoldExchangeCell:new()
b:setCellType("SaveGoldExchangeCell")
return b
end
function _cellCreaterReward(a)
local b=a._listViewAdapterReward:getCellByCellTypeFromPool("SaveGoldRewardCell")
if b~=nil then
return b
end
b=SaveGoldRewardCell:new()
b:setCellType("SaveGoldRewardCell")
return b
end
function _taskSort(a,b)
local c=a:_cloneTable(b)
table.sort(c,function(a,b)
local c=g.mainData.activitySaveGoldData:getTaskStatusById(a.task_type)
local d=g.mainData.activitySaveGoldData:getTaskStatusById(b.task_type)
local e=c.rate>=a.finish
local f=d.rate>=b.finish
if e and c.status==0 and not f or c.status==0 and d.status==1 then
return true
elseif f==e and c.status==d.status then
return a.task_type<b.task_type
else
return false
end
end)
return c
end
function _exchangeSort(a,b)
local c=a:_cloneTable(b)
table.sort(c,function(a,b)
local c=a.exchange_times-g.mainData.activitySaveGoldData:getExchangeStatusById(a.id)
local d=b.exchange_times-g.mainData.activitySaveGoldData:getExchangeStatusById(b.id)
if(c<=0)~=(d<=0)then
return c>0
else
return a.id<b.id
end
end)
return c
end
function _rebateSort(a,b)
local c=a:_cloneTable(b)
table.sort(c,function(a,b)
if a.status~=b.status then
return a.status<b.status
else
return a.id<b.id
end
end)
return c
end
_B(_M,"_cloneTable",3260)
function goToStep2(a)a._buttonActivityReward:setVisible(true)end
function upToTopLayer(a)a:_refreshTask()end
function _addNote(a)
regNotification(g.noteConst.NOTE_SAVE_GOLD_TASK_CHANGE,a._refreshTask,a)
regNotification(g.noteConst.NOTE_SAVE_GOLD_ON_CHARGE,a._updateView,a)
regNotification(g.noteConst.NOTE_SAVE_GOLD_REBATE_CHANGE,a._refreshRebate,a)
g.mainData.userdata:bindSetter("level",a._refreshExchange,a)
g.mainData.activitySaveGoldData:bindSetter("_ticket",a._refreshExchange,a)
end
function _delNote(a)
removeNotification(g.noteConst.NOTE_SAVE_GOLD_TASK_CHANGE,a)
removeNotification(g.noteConst.NOTE_SAVE_GOLD_ON_CHARGE,a)
removeNotification(g.noteConst.NOTE_SAVE_GOLD_REBATE_CHANGE,a)
g.mainData.userdata:unbindSetter("level",a)
g.mainData.activitySaveGoldData:unbindSetter("_ticket",a)
end
function refreshAllTabRed(a)
a._redTask:setVisible(g.mainData.activitySaveGoldData:isTaskRed())
a._redExchange:setVisible(g.mainData.activitySaveGoldData:isExchangeRed())
a._redReward:setVisible(g.mainData.activitySaveGoldData:isRebateRed())
end
function _refreshTask(a)
a:refreshAllTabRed()
if a._listViewAdapterTask then
a._listViewAdapterTask:resetData(a:_taskSort(g.mainData.activitySaveGoldData:getTasksTab()))
end
end
function _refreshExchange(a)
a:refreshAllTabRed()
if a._listViewAdapterExchange then
a._listViewAdapterExchange:resetData(a:_exchangeSort(g.mainData.activitySaveGoldData:getExchangeRewardsTab()))
end
end
function _refreshRebate(a)
a:refreshAllTabRed()
if a._listViewAdapterReward then
a._listViewAdapterReward:resetData(a:_rebateSort(g.mainData.activitySaveGoldData:getRewardsTab()))
end
end
function _createEventTab(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_recharge"]=function()
if g.mainData.activitySaveGoldData:getCurrentStep()==1 then
g.moduleManager.open(g.panelNameConst.vipPanel)
else
g.alertSuspend:showAlert(lang("solo_not_begin"))
end
end
return b
end
function _createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_recharge"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst.activitySaveGoldPanel end
function _initTimer(a)
if not a._sec then
local b=g.timeManager:getServerTime()
local c=g.mainData.activitySaveGoldData:getEndTime()or b
a._sec=c-b
end
a.step2Second=g.mainData.activitySaveGoldData:getStep2Seconds()
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a._labelTime,a._cdTimeUpdate,a,a._cdTimerClose,a)
if a._sec>a.step2Second then
a._currentStep=1
a._labelTimeDes:setText(lang("ui_1723"))
else
a._currentStep=2
a._labelTimeDes:setText(lang("translate_2460"))
end
a._timeLblAdapter:setLessTime(a._sec)
end
function _cdTimeUpdate(a,b)
if b==a.step2Second then
a._currentStep=2
a._labelTimeDes:setText(lang("translate_2460"))
a:_refreshTask()
a._buttonActivityReward:setVisible(true)
elseif a._currentStep==1 then
b=b-a.step2Second
end
return string.format("%s",g.timeUtil:getDayTimeStringBySecond(b))
end
_B(_M,"_cdTimerClose",143)
function dispose(a)
if a._timeLblAdapter then
a._timeLblAdapter:dispose()
a._timeLblAdapter=nil
end
if a._resourcesUI then
a._resourcesUI:dispose()
a._resourcesUI=nil
end
a:_delNote()
if a._listViewAdapterTask then
a._listViewAdapterTask:dispose()
a._listViewAdapterTask=nil
end
if a._listViewAdapterReward then
a._listViewAdapterReward:dispose()
a._listViewAdapterReward=nil
end
if a._listViewAdapterExchange then
a._listViewAdapterExchange:dispose()
a._listViewAdapterExchange=nil
end
super.dispose(a)
end
function _updateView(a)
local b=g.mainData.activitySaveGoldData:getDbReader():getRowById(1)
local c=g.mainData.activitySaveGoldData:getProportionGold()
local d=g.mainData.activitySaveGoldData:getProportionTicket()
a._labelTimes:setText(d)
a._labelIntroduction:setText(string.format(lang("translate_2461"),c,b.step_2))
local e=g.mainData.activitySaveGoldData:getCharged()
a._labelChargeProgress:setText((e*10).."/"..(b.recharge_goldNum*10))
a._progressBar:setPercent(e/b.recharge_goldNum*100)
a._labelRechargeNum:setText(b.recharge_goldNum*10)
if e>=b.recharge_goldNum then
a._imageRecharged:setVisible(true)
a._btnRecharge:setVisible(false)
else
a._btnRecharge:setVisible(true)
a._imageRecharged:setVisible(false)
a._btnRecharge:stopAllActions()
a._btnRecharge:setPositionX(a._rechargeBtnPosX)
UIEffectUtil:playFloat(a._btnRecharge,ccp(20,0),ccp(-20,0),1)
end
end end)
_R("game/modules/activitySaveGold/ActivitySaveGoldProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.activitySaveGoldData}end
function commitTask(a,b,c)
g.network:sendMsg(g.netConst.CS_SAVE_GOLD_TASK_REWARD,function(a)
g.mainData.activitySaveGoldData:setTaskStatusById(b)
sendNotification(g.noteConst.NOTE_SAVE_GOLD_TASK_CHANGE)
local d=g.mainData.activitySaveGoldData:getTasksTab()[b].reward
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)
g.rewardManager:addRewardsByFixTb(d,false)
g.mainData.activitySaveGoldData:refreshRed()
if c then c()end
end,{b})
end
function exchangeRewards(a,b,c,d,e)
g.network:sendMsg(g.netConst.CS_SAVE_GOLD_EXCHANGE_REWARD,function(a)
g.mainData.activitySaveGoldData:addExchangeTimesById(b,c)
local f=g.mainData.activitySaveGoldData:getDbReader():getRowById(b)
local h=f.exchange_reward[d or 1]
h=clone(h)
h[3]=h[3]*c
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{h})
g.rewardManager:addRewardsByFixTb({h},false)
local i=f.exchange_price[1][3]*c
g.mainData.activitySaveGoldData:delTicket(i)
g.mainData.activitySaveGoldData:refreshRed()
if e then e()end
end,{b,c,d})
end
function getRebateRewards(a,b,c)
g.network:sendMsg(g.netConst.CS_SAVE_GOLD_GET_REWARD,function(a)
g.mainData.activitySaveGoldData:setRebateRewardStatusById(b)
sendNotification(g.noteConst.NOTE_SAVE_GOLD_REBATE_CHANGE)
local d=g.mainData.activitySaveGoldData:getRebateRewardsPerDay()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)
g.rewardManager:addRewardsByFixTb(d,false)
g.mainData.activitySaveGoldData:refreshRed()
if c then c()end
end,{b})
end end)
_R("game/modules/activitySaveGold/ActivitySaveGoldRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SaveGoldProxy=_RM"activitySaveGold.ActivitySaveGoldProxy"
_B(_M,"ctor",2396)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_activity_saveGold_exchange_fanli")
a:addChild(a._panel)
a._label=a._panel:getUIByName("Label_intro")
a._btnHave=a._panel:getUIByName("Button_have")
a._btnGot=a._panel:getUIByName("Button_got")
a._btnGot:setTouchEnabled(false)
a._panel:addEvent(a:_createEventTab())
a._panel:addTouchBeginSoundMap(a:_createTabSound())
end
function _createTabSound(a)
local b={}
b["Button_have"]=5
return b
end
function _createEventTab(a)
local b={}
b["Button_have"]=function()
a._proxy:getRebateRewards(a.data.id)
end
return b
end
function setData(a,b)
a.data=b
a._label:setText(string.format(lang("activity_6"),b.id))
local c=g.mainData.activitySaveGoldData:getRebateDay()
if b.id>c then
a._btnHave:setTouchEnabled(false)
g.util:shader(a._btnHave,1,true)
else
a._btnHave:setTouchEnabled(true)
g.util:shader(a._btnHave,0,true)
end
if b.status==0 then
a._btnHave:setVisible(true)
a._btnGot:setVisible(false)
else
a._btnHave:setVisible(false)
a._btnGot:setVisible(true)
end
a:_initIcon()
end
function _initIcon(a)
local b=g.mainData.activitySaveGoldData:getRebateRewardsPerDay()
for c,d in ipairs(b)do
local e=g.priceIconFactory:createIconByTable(d,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK)
a:addChild(e)
e:setPosition(ccp(15+(c-1)*90,10))
end
end end)
_R("game/modules/activitySaveGold/ActivitySaveGoldTaskCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SaveGoldProxy=_RM"activitySaveGold.ActivitySaveGoldProxy"
_B(_M,"ctor",2396)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_activity_saveGold_exchange_renwu")
a:addChild(a._panel)
a._labelIntro=a._panel:getUIByName("Label_intro")
a._labelProgress=a._panel:getUIByName("Label_num")
a._btnGot=a._panel:getUIByName("Button_got")
a._btnGot:setTouchEnabled(false)
a._btnHave=a._panel:getUIByName("Button_have")
a._btnGo=a._panel:getUIByName("Button_go")
a._panel:addEvent(a:_createEventTab())
a._panel:addTouchBeginSoundMap(a:_createTabSound())
end
function _createEventTab(a)
local b={}
b["Button_have"]=function()
a._proxy:commitTask(a.data.task_type)
end
b["Button_go"]=function()
g.linkTargetManager:linkById(a.data.link_id)
end
return b
end
function _createTabSound(a)
local b={}
b["Button_have"]=5
b["Button_go"]=5
return b
end
function setData(a,b)
a.data=b
a._labelIntro:setText(b.task_des)
local c=g.mainData.activitySaveGoldData:getTaskStatusById(b.task_type)
a._labelProgress:setText(c.rate.."/"..b.finish)
if c.status==1 then
a._btnGot:setVisible(true)
a._btnHave:setVisible(false)
a._btnGo:setVisible(false)
elseif c.rate>=b.finish then
a._btnGot:setVisible(false)
a._btnHave:setVisible(true)
a._btnGo:setVisible(false)
else
a._btnGot:setVisible(false)
a._btnHave:setVisible(false)
a._btnGo:setVisible(true)
end
if g.mainData.activitySaveGoldData:getCurrentStep()==2 then
a._btnGo:setTouchEnabled(false)
a._btnHave:setTouchEnabled(false)
g.util:shader(a._btnGo,1,true)
g.util:shader(a._btnHave,1,true)
end
a._labelIntro:setText(b.task_des)
a:_initIcon(b.reward)
end
function _initIcon(a,b)
for c,d in ipairs(b)do
local e=g.priceIconFactory:createIconByTable(d,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK)
a:addChild(e)
e:setPosition(ccp(15+(c-1)*90,10))
end
end end)
