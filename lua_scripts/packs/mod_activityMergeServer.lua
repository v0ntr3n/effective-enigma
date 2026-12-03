local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/activityMergeServer/ActivityMergePanel",function(...) module(...,_SU"BasePanel",_PS)
ActivityMergeProxy=_RM"activityMergeServer.ActivityMergeProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityListBtnCell=_RM"activityMergeServer.btn.ActivityListBtnCell"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
function ctor(a,b,c)
super.ctor(a,b)
g.assetManager:addSpriteFrameByName("UI_activity")
a.initId=c or g.activityConst.ACTIVITY_201
a.proxy=ActivityMergeProxy:ins()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
function dataReady(a)
a.activityPanels={}
a:initLayout()
a:setBlackBg()
a:run()
a:addNoter()
a:initResources()
a:panelReady()
end
_B(_M,"initResources",2898)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_merge_commonMenu")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel_show=a.panel:getUIByName("Panel_show")
a.ListView_list=a.panel:getUIByName("ListView_show")
a:initList()
end
function run(a)
local b=a.proxy:getAllActivityConfigData()
a.openBtns=b
a._listViewAdapter:resetData(b)
local c,d=a:selectActivityItem(a.initId,b)
a:selectedIndex(c)
a:setItem(d)
end
_B(_M,"selectActivityItem",4731)
function addNoter(a)
regNotification(g.noteConst.ACTIVITY_MERGE_REFRESH_ITEM,a.refreshItem,a)
regNotification(g.activityConst.NOTE_ACTIVITY_MERGE_RED_POINT_SHOW_TIPS,a.showRedPoint,a)
end
function removeNoter(a)
removeNotification(g.noteConst.ACTIVITY_MERGE_REFRESH_ITEM,a)
removeNotification(g.activityConst.NOTE_ACTIVITY_MERGE_RED_POINT_SHOW_TIPS,a)
end
_B(_M,"showRedPoint",5176,"backPanel",2080,"initList",4009,"selectedIndex",932,"createTabEvent",2753,"createTabSound",1938)
function setItem(a,b)
if a.activityPanels[b]then
a.curActivity=a.activityPanels[b]
a.curActivity:setVisible(true)
if a.curActivity.resetItem then
a.curActivity:resetItem()
end
else
local c=a.proxy:getCurActivityByKey(b)
if not c then
g.alertSuspend:showAlert(lang("activity_11"))
return
end
a.curActivity=c:new(b,{parent=a})
a.panel_show:addChild(a.curActivity)
a.activityPanels[b]=a.curActivity
end
end
function refreshItem(a,b)
local c=b.data["id"]
if a.curActivity then
a.curActivity:setVisible(false)
end
a:setItem(c)
end
function getName(a)return g.panelNameConst.activityMergePanel end
function dispose(a)
g.assetManager:removeSpriteFrameByName("UI_activity")
a:removeNoter()
a._resourcesUI:dispose()
for b,c in pairs(a.activityPanels)do
if c then
c:dispose()
c:removeFromParentAndCleanup(true)
end
end
a._listViewAdapter:dispose()
end end)
_R("game/modules/activityMergeServer/ActivityMergeProxy",function(...) module(...,_SC"BaseProxy",_PS)
ActivityData=g.mainData.activityData
_ins=nil
_B(_M,"ins",951,"essentialData",37)
function ctor(a)
super.ctor(a)
a.allActivity={}
a.allActivity[g.activityConst.ACTIVITY_201]=require("game.modules.activityMergeServer.actLoginReward.ActivityLoginRewardItem")
a.allActivity[g.activityConst.ACTIVITY_202]=require("game.modules.activityMergeServer.actRecharge.ActivityRechargeItem")
a.allActivity[g.activityConst.ACTIVITY_203]=require("game.modules.activityMergeServer.actDiscount.ActivityDiscountItem")
a.allActivity[g.activityConst.ACTIVITY_204]=require("game.modules.activityMergeServer.actMine.ActMineItem")
a.allActivity[g.activityConst.ACTIVITY_205]=require("game.modules.activityMergeServer.actPassCity.ActPassCityItem")
a.actEndTimes={}
a.actEndTimes[g.activityConst.ACTIVITY_201]=function()return ActivityData:getEndTimeByActId(g.activityConst.ACTIVITY_201)end
a.actEndTimes[g.activityConst.ACTIVITY_202]=function()return ActivityData:getEndTimeByActId(g.activityConst.ACTIVITY_202)end
a.actEndTimes[g.activityConst.ACTIVITY_203]=function()return ActivityData:getEndTimeByActId(g.activityConst.ACTIVITY_203)end
a.actEndTimes[g.activityConst.ACTIVITY_204]=function()return ActivityData:getEndTimeByActId(g.activityConst.ACTIVITY_204)end
a.actEndTimes[g.activityConst.ACTIVITY_205]=function()return ActivityData:getEndTimeByActId(g.activityConst.ACTIVITY_205)end
a.actStartTimes={}
a.actStartTimes[g.activityConst.ACTIVITY_201]=function()return ActivityData:getStartTimeByActId(g.activityConst.ACTIVITY_201)end
a.actStartTimes[g.activityConst.ACTIVITY_202]=function()return ActivityData:getStartTimeByActId(g.activityConst.ACTIVITY_202)end
a.actStartTimes[g.activityConst.ACTIVITY_203]=function()return ActivityData:getStartTimeByActId(g.activityConst.ACTIVITY_203)end
a.actStartTimes[g.activityConst.ACTIVITY_204]=function()return ActivityData:getStartTimeByActId(g.activityConst.ACTIVITY_204)end
a.actStartTimes[g.activityConst.ACTIVITY_205]=function()return ActivityData:getStartTimeByActId(g.activityConst.ACTIVITY_205)end
a:initLimitBtnCheckFuns()
end
function isActMergeShow(a)
if not g.mergeServerTime then
return false
end
local b=false
for c,d in pairs(a.limitBtnCheckFuns)do
if d()then
b=true
break
end
end
return b
end
function initLimitBtnCheckFuns(a)
a.limitBtnCheckFuns={}
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_201]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return ActivityData:isOpenByActId(g.activityConst.ACTIVITY_201)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_202]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return ActivityData:isOpenByActId(g.activityConst.ACTIVITY_202)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_203]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return ActivityData:isOpenByActId(g.activityConst.ACTIVITY_203)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_204]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return ActivityData:isOpenByActId(g.activityConst.ACTIVITY_204)
end
a.limitBtnCheckFuns[g.activityConst.ACTIVITY_205]=function()
if g.SDKUtil.getAppleReviewState()then return false end
return ActivityData:isOpenByActId(g.activityConst.ACTIVITY_205)
end
end
_B(_M,"getCurActivityByKey",754)
function getAllActivityConfigData(a)
a.actTab={}
local b=g.databaseManager.activityMergeReader:getAllIds()
for c,d in ipairs(b)do
local e=g.databaseManager.activityMergeReader:getRowById(d)
if g.mainData.openSwitchData:isAlreadyOpen(e["function_node_id"])then
if a:festivalActIsOpenByAid(e["id"])then
e["isRedShow"]=g.actMergeRedPointManager:getActBtnStateBykey(e["id"])
table.insert(a.actTab,e)
end
end
end
a:sortByPriority(a.actTab)
return a.actTab
end
_B(_M,"festivalActIsOpenByAid",2777,"sortByPriority",4126) end)
_R("game/modules/activityMergeServer/actDiscount/ActivityDiscountCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityDiscountProxy=_RM"activityMergeServer.actDiscount.ActivityDiscountProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
DisCountItemCell=_RM"activityMergeServer.actDiscount.components.DisCountItemCell"
function ctor(a)
super.ctor(a)
a.proxy=ActivityDiscountProxy:ins()
a.panel=g.baseJsonUI:new("UI_activity_merge_discountCell")
a:addChild(a.panel)
a.img_icon=a.panel:getUIByName("Panel_icon")
a.img_tabBg=a.panel:getUIByName("Image_tabBg")
a.lb_discount=a.panel:getUIByName("Label_discount")
a.lb_num=a.panel:getUIByName("Label_number")
a.listview=a.panel:getUIByName("ListView_discount")
a.bt_get=a.panel:getUIByName("Button_get")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,nil,100,10,1,105,0)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
end
_B(_M,"cellCreater",4526,"createTabEvent",2626,"createTabSound",1945)
function reward(a)
if a.level_limit>g.mainData.userdata.level then
local b=string.format(lang("activity_discount_can_buy_tip"),a.level_limit)
g.alertSuspend:showAlert(b)
return
end
local c=function()
if not g.mainData.activityData:isOpenByActId(g.activityConst.ACTIVITY_203)then
g.alertSuspend:showAlert(lang("activity_discount_over"))
return
end
if not g.spendManager:checkIsEnoughByInfo(a._data.item_price[1][1],a._data.item_price[1][2],true)then return end
if g.mainData.bagData:bagIsFullByBagReward({a._data.item_id_num[1]})then return end
if a._data.ware_buy_type==1 then
if a._data.canBuyNum>1 or a._data.canBuyNum==-1 then
g.moduleManager.open(g.panelNameConst.batchBuyPanel,{id=a._data.id,rewardData=a._data.item_id_num[1],flag="ActivityDiscountCell",canBuyNum=a._data.canBuyNum,priceType=a._data.item_price[1][1],priceNum=a._data.item_price[1][2]})
else
a.proxy:shopBuy(a._data.id,0)
end
elseif a._data.ware_buy_type==2 then
local b=a._data.canBuyNum
if b==-1 then b=50 end
g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a._data.item_id_num,id=a._data.id,num=b,flag="ActivityDiscountCell"})
end
end
g.festivalManager:updateRemoteCsv(c)
end
_B(_M,"setData",7540,"setListView",1062,"getRealData",5227)
function setBtStatus(a)
if a._data.canBuyNum>0 or a._data.canBuyNum==-1 then
a.bt_get:setTouchEnabled(true)
g.util:shader(a.bt_get,0,true)
else
a.bt_get:setTouchEnabled(false)
g.util:shader(a.bt_get,1,true)
end
end
_B(_M,"addMoneyIcon",6790,"dispose",3553) end)
_R("game/modules/activityMergeServer/actDiscount/ActivityDiscountItem",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActivityDiscountCell=_RM"activityMergeServer.actDiscount.ActivityDiscountCell"
ActivityDiscountProxy=_RM"activityMergeServer.actDiscount.ActivityDiscountProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
_B(_M,"createInstance",239,"ctor",4302,"dataReady",2355)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_merge_discount")
a:addChild(a.panel)
a.lb_time=a.panel:getUIByName("Label_activityTime")
a.listview=a.panel:getUIByName("ListView_discount")
a.lb_timeTitle=a.panel:getUIByName("Label_time")
g.util.addLabelStroke(a.lb_time,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_timeTitle,ccc3(0,0,0))
end
_B(_M,"initList",3782)
function regNote(a)
regNotification(g.noteConst.BAG_CHOOSECELLCALL,a.onChooseCall,a)
regNotification(g.noteConst.BATCH_BUY,a.onBatchBuy,a)
regNotification(g.noteConst.ACTIVITY_MERGE_DISCOUNT_REFRESH,a.onRefresh,a)
end
function removeNote(a)
removeNotification(g.noteConst.BAG_CHOOSECELLCALL,a)
removeNotification(g.noteConst.BATCH_BUY,a)
removeNotification(g.noteConst.ACTIVITY_MERGE_DISCOUNT_REFRESH,a)
end
_B(_M,"setData",6751,"_lessTimerChangeFunc",2182,"_lessTimerComplete",3589)
function getEndTime(a)
local b=g.databaseManager.activityMergeDiscount
b.endTime=g.mainData.activityData:getEndTimeByActId(g.activityConst.ACTIVITY_203)
return b.endTime
end
_B(_M,"onChooseCall",5177,"onBatchBuy",4654,"onRefresh",1388,"dispose",5368) end)
_R("game/modules/activityMergeServer/actDiscount/ActivityDiscountProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function essentialData(a)
return{g.mainData.activityMergeDiscountData,g.mainData.activityData}
end
function getGoodsData(a)return g.mainData.activityMergeDiscountData.discountData end
function buyMethodName(a)return g.netConst.CS_ACTIVITY_MERGE_DISCOUNT_BUY end
function shopBuy(a,b,c,d)
g.network:sendMsg(a:buyMethodName(),function(b,c)a:onBuyData(b,c)end,{b,c,d})
end
function onBuyData(a,b,c)
local d=tonumber(c[1])
local e=tonumber(c[2])+1
local f=tonumber(c[3])or 1
if b=="ok"then
Logger.showTrace("ActivityDiscountProxy 购买成功")
local h=a:getGoodsData()[d]
if h.canBuyNum~=-1 then
h.canBuyNum=h.canBuyNum-f
end
g.spendManager:spendByInfo(h.item_price[1][1],h.item_price[1][2]*f)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{{h.item_id_num[e][1],h.item_id_num[e][2],h.item_id_num[e][3]*f}})
g.rewardManager:addRewardsByFixTb({{h.item_id_num[e][1],h.item_id_num[e][2],h.item_id_num[e][3]*f}},false)
sendNotification(g.noteConst.ACTIVITY_MERGE_DISCOUNT_REFRESH)
end
end end)
_A("game/modules/activityMergeServer/actDiscount/components/DisCountItemCell","game/modules/activity/actDiscount/components/DisCountItemCell")
_R("game/modules/activityMergeServer/actLoginReward/ActivityLoginRewardCell",function(...) module(...,_SM"activity.actLoginReward.ActivityLoginRewardCell",_PS)
function ctor(a)
super.ctor(a)
a.proxy=require("game.modules.activityMergeServer.actLoginReward.ActivityLoginRewardProxy"):ins()
end
function getReward(a)
if g.util:checkBagsFullByRewards(a.reward)then
return
end
local b=function()
if not g.mainData.activityData:isOpenByActId(g.activityConst.ACTIVITY_201)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
if a.ware_buy_type==2 then
g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a.reward,sureCb=function(b)
a:onChooseCall({data=b})
end})
else
a.proxy:make(a.login_num,function()
a:setBtnState()
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
end)
end
end
g.festivalManager:updateRemoteCsv(b)
end end)
_R("game/modules/activityMergeServer/actLoginReward/ActivityLoginRewardItem",function(...) module(...,_SM"activity.item.ActivityCommonItem",_PS)
ActivityRewardCell=_RM"activityMergeServer.actLoginReward.ActivityLoginRewardCell"
ActivityLoginRewardProxy=_RM"activityMergeServer.actLoginReward.ActivityLoginRewardProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b)
super.ctor(a,b)
a.proxy=ActivityLoginRewardProxy:ins()
a.proxy:checkDataAvialable(
function(...)
print("data act1")
g.mainData.activityData:checkMergeDataByFid(
g.festivalConst.MERGE_LOGINREWARD,
function()
print("data act2")
a:dataReady()
end
)
end
)
end
function dataReady(a)
print("yes, dataReady")
a.db=g.databaseManager.activityMergeLoginRewardReader
a.db["endTime"]=g.mainData.activityData:getEndTimeByActId(g.activityConst.ACTIVITY_201)
a:initlayout()
a:initList()
a:setData()
a:addNoter()
end
function addNoter(a)
regNotification(g.noteConst.ACTIVITY_MERGE_LOGIN_REWARD_MAKE,a.setData,a)
end
function removeNoter(a)removeNotification(g.noteConst.ACTIVITY_MERGE_LOGIN_REWARD_MAKE,a)end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_merge_login")
a:addChild(a.panel)
a.ListView_rewardList=a.panel:getUIByName("ListView_show")
a.Label_time=a.panel:getUIByName("Label_activityTime")
a.image_title=a.panel:getUIByName("Image_title")
a.label_des=a.panel:getUIByName("Label_des")
local b=a.db:getRowById(1)
if b.des_spec then
a.label_des:setText(b.des_spec)
end
if b.art then
local c=string.format("%sactivity/%s.png",g.resPathConst.UiSource,b.art)
a.image_title:loadTexture(c)
end
local d=a.db.endTime-g.timeManager:getServerTime()
a.Label_time:setText(string.format(lang("activity_3"),g.timeUtil:getDayTimeStringBySecond(d)))
a._timeLblAdapter1=LessTimeLabelAdapter:new()
a._timeLblAdapter1:regInfo(a.Label_time,a._lessTimerChangeFunc1,a,a._lessTimerComplete1,a)
a._timeLblAdapter1:setLessTime(d)
end
_B(_M,"_lessTimerChangeFunc1",2689,"_lessTimerComplete1",524,"initList",5088,"resetItem",2590,"getListData",5098,"setData",2590,"createInstance",239)
function dispose(a)
print("ActivityLoginRewardItem dispose")
a.db=nil
a:removeNoter()
a.proxy=nil
a._listViewAdapter:dispose()
a._timeLblAdapter1:dispose()
super.dispose(a)
end end)
_R("game/modules/activityMergeServer/actLoginReward/ActivityLoginRewardProxy",function(...) module(...,_SC"BaseProxy",_PS)
ActivityData=g.mainData.activityData
_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{ActivityData}end
function getMonthSignNum(a)
local b=ActivityData:getActivityDataByFid(g.festivalConst.MERGE_LOGINREWARD)
return b.login_num or 0
end
function getMaked(a)
for b,c in pairs(ActivityData.fData)do
print(b,g.util:tableToString(c))
end
local d=ActivityData:getActivityDataByFid(g.festivalConst.MERGE_LOGINREWARD)
return d.maked or 0
end
function make(a,b,c,d)
local e=function(d,e)a:onMake(d,e,b,c)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_MERGE_LOGIN_REWARD_MAKE,e,{b,d})
end
function onMake(a,b,c,d,e)
local f=a:getMaked()
table.insert(f,d)
g.actMergeRedPointManager.rpNodes[g.activityConst.ACTIVITY_201]:clearState()
g.actMergeRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_201)
if e then e()end
sendNotification(g.noteConst.ACTIVITY_MERGE_LOGIN_REWARD_MAKE)
end
function checkShowRedPoint(a)
local b=g.databaseManager.activityMergeReader:getRowById(g.activityConst.ACTIVITY_201).function_node_id
if not g.mainData.openSwitchData:isAlreadyOpen(b)then
return false
end
if not ActivityData:isOpenByActId(g.activityConst.ACTIVITY_201)then
return false
end
for c=1,a:getMonthSignNum()do
if not a:checkMakedByDay(c)then
local d=g.databaseManager.activityMergeLoginRewardReader
if d then
local e=d:getAllIds()
return#e>=c
end
return false
end
end
return false
end
_B(_M,"checkMakedByDay",3395) end)
_R("game/modules/activityMergeServer/actMine/ActMineItem",function(...) module(...,_SM"activity.item.ActivityCommonItem",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b)
super.ctor(a,b)
a.db={endTime=g.mainData.activityData:getEndTimeByActId(g.activityConst.ACTIVITY_204)}
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_merge_mine")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_word=a.panel:getUIByName("Label_word")
a.Label_des=a.panel:getUIByName("Label_des")
a.Panel_position=a.panel:getUIByName("Panel_position")
a.armature=g.spineSpriteManager:getLihuiSprite(1108)
a.armature:setScale(1.2)
a.Panel_position:addChild(a.armature)
a.Label_time=a.panel:getUIByName("Label_time")
g.util.addLabelStroke(a.Label_time,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_word,ccc3(0x27,0x35,0x29))
g.util.addLabelStroke(a.Label_name,ccc3(0x27,0x1e,0x0c))
local b=a.db.endTime-g.timeManager:getServerTime()
if b<0 then b=0 end
a.Label_time:setText(string.format(lang("activity_3"),g.timeUtil:getDayTimeStringBySecond(b)))
a._timeLblAdapter1=LessTimeLabelAdapter:new()
a._timeLblAdapter1:regInfo(a.Label_time,a._lessTimerChangeFunc1,a,a._lessTimerComplete1,a)
a._timeLblAdapter1:setLessTime(b)
end
_B(_M,"_lessTimerChangeFunc1",2689,"_lessTimerComplete1",524)
function createTabEvent(a)
local b={}
b["Button_go"]=function(...)
g.linkTargetManager:linkById(60,nil,function()
g.moduleManager.close(g.panelNameConst.activityPanel)
end)
end
return b
end
_B(_M,"createTabSound",1950,"dispose",2340) end)
_R("game/modules/activityMergeServer/actPassCity/ActPassCityItem",function(...) module(...,_SM"activity.item.ActivityCommonItem",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b)
super.ctor(a,b)
a.db={endTime=g.mainData.activityData:getEndTimeByActId(g.activityConst.ACTIVITY_205)}
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_merge_passCity")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_word=a.panel:getUIByName("Label_word")
a.Label_des=a.panel:getUIByName("Label_des")
a.Panel_position=a.panel:getUIByName("Panel_position")
a.armature=g.spineSpriteManager:getLihuiSprite(1108)
a.armature:setScale(1.2)
a.Panel_position:addChild(a.armature)
a.Label_time=a.panel:getUIByName("Label_time")
g.util.addLabelStroke(a.Label_time,ccc3(0,0,0))
g.util.addLabelStroke(a.Label_word,ccc3(0x27,0x35,0x29))
g.util.addLabelStroke(a.Label_name,ccc3(0x27,0x1e,0x0c))
local b=a.db.endTime-g.timeManager:getServerTime()
if b<0 then b=0 end
a.Label_time:setText(string.format(lang("activity_3"),g.timeUtil:getDayTimeStringBySecond(b)))
a._timeLblAdapter1=LessTimeLabelAdapter:new()
a._timeLblAdapter1:regInfo(a.Label_time,a._lessTimerChangeFunc1,a,a._lessTimerComplete1,a)
a._timeLblAdapter1:setLessTime(b)
end
_B(_M,"_lessTimerChangeFunc1",2689,"_lessTimerComplete1",524,"createTabEvent",4938,"createTabSound",1950,"dispose",2340) end)
_R("game/modules/activityMergeServer/actRecharge/ActivityRechargeCell",function(...) module(...,_SM"activity.cell.ActivityRewardCell",_PS)
ActivityRechargeProxy=_RM"activityMergeServer.actRecharge.ActivityRechargeProxy"
ActivityItemCell=_RM"activity.cell.ActivityItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",2409)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_merge_rechargeCell")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_des1=a.panel:getUIByName("Label_des1")
a.Label_des2=a.panel:getUIByName("Label_des2")
a.Label_schedule=a.panel:getUIByName("Label_schedule")
a.ListView_reward=a.panel:getUIByName("ListView_reward")
a.Button_recieve=a.panel:getUIByName("Button_get")
a.Button_recharge=a.panel:getUIByName("Button_recharge")
a.img_discount=a.panel:getUIByName("Image_discountBg")
a.lb_discount=a.panel:getUIByName("Label_discount")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
end
_B(_M,"createTabEvent",4379,"createTabSound",3361,"onChooseCall",4405)
function getReward(a)
local b=a.proxy:getRechargeNumGold()
if b<a.recharge then
g.moduleManager.open(g.panelNameConst.vipPanel)
return
end
if g.util:checkBagsFullByRewards(a.reward)then
return
end
local c=function()
if not g.mainData.activityData:isOpenByActId(g.activityConst.ACTIVITY_202)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
if a.ware_buy_type==2 then
g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a.reward,id=string.format("actRecharge_%s",a.index),sureCb=function(b)
a:onChooseCall({data=b})
end})
else
a:onGet()
end
end
g.festivalManager:updateRemoteCsv(c)
end
_B(_M,"onGet",7431,"initIcon",6159,"setData",8184,"setBtnState",7374,"dispose",2911) end)
_R("game/modules/activityMergeServer/actRecharge/ActivityRechargeItem",function(...) module(...,_SM"activity.item.ActivityCommonItem",_PS)
ActivityRechargeCell=_RM"activityMergeServer.actRecharge.ActivityRechargeCell"
ActivityRechargeProxy=_RM"activityMergeServer.actRecharge.ActivityRechargeProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b)
super.ctor(a,b)
a.proxy=ActivityRechargeProxy:ins()
a.proxy:checkDataAvialable(function(...)
g.mainData.activityData:checkMergeDataByFid(g.festivalConst.MERGE_RECHARGE,function()a:dataReady()end)
end)
end
function dataReady(a)
a.db=g.databaseManager.activityMergeRecharge
a.db["endTime"]=g.mainData.activityData:getEndTimeByActId(g.activityConst.ACTIVITY_202)
a:initlayout()
a:initList()
a:setData()
local b=function()a:resetListData()end
a.proxy:setUpdateListFun(b)
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_merge_recharge")
a:addChild(a.panel)
a.Label_time=a.panel:getUIByName("Label_time")
a.ListView_rewardList=a.panel:getUIByName("ListView_show")
g.util.addLabelStroke(a.Label_time,ccc3(0,0,0))
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc1,a,a._lessTimerComplete1,a)
local b=a.db:getAllIds()
a.datas={}
for c,d in ipairs(b)do
local e=a.db:getRowById(d)
table.insert(a.datas,e)
end
end
function resetItem(a)
g.mainData.activityData:checkMergeDataByFid(g.festivalConst.MERGE_RECHARGE,function()
if a._listViewAdapter then
a._listViewAdapter:selectedIndex(1)
end
end)
end
_B(_M,"_lessTimerChangeFunc1",2689,"_lessTimerComplete1",523,"initList",4235,"resetListData",1804,"getListData",5962,"sortByGet",6286,"setData",5591,"createInstance",239,"dispose",3973) end)
_R("game/modules/activityMergeServer/actRecharge/ActivityRechargeProxy",function(...) module(...,_SC"BaseProxy",_PS)
ActivityData=g.mainData.activityData
_ins=nil
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a.isBind=false end
_B(_M,"onFestivalUpData",163,"parseData",591)
function regBind(a)
if a.isBind then return end
if not ActivityData:isOpenByActId(g.activityConst.ACTIVITY_202)then
return
end
a.rechargeData=ActivityData:getActivityDataByFid(g.festivalConst.MERGE_RECHARGE)
if not a.rechargeData or not a.rechargeData["recharge_gold"]then
return
end
a.gold_all=g.mainData.userdata.gold_recharge_accum_all
g.mainData.userdata:bindSetter("gold_recharge_accum_all",a._goldAllChange,a)
regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)
a.isBind=true
end
function _goldAllChange(a,b)
if a.gold_all<g.mainData.userdata.gold_recharge_accum_all then
a.rechargeData["recharge_gold"]=(g.mainData.userdata.gold_recharge_accum_all-a.gold_all)/10+a.rechargeData["recharge_gold"]
end
a.gold_all=g.mainData.userdata.gold_recharge_accum_all
g.actMergeRedPointManager.rpNodes[g.activityConst.ACTIVITY_202]:clearState()
g.actMergeRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_202)
if a.updateFun then
a.updateFun()
end
end
function onRechargeAccum(a,b)
if not ActivityData:isOpenByActId(g.activityConst.ACTIVITY_202)then
return
end
local c=b.data["num"]
a.rechargeData["recharge_gold"]=c+a.rechargeData["recharge_gold"]
g.actMergeRedPointManager.rpNodes[g.activityConst.ACTIVITY_202]:clearState()
g.actMergeRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_202)
if a.updateFun then
a.updateFun()
end
end
_B(_M,"setUpdateListFun",587)
function essentialData(a)return{ActivityData}end
_B(_M,"getRechargeNumGold",538)
function getGotRewards(a)
local b=ActivityData:getActivityDataByFid(g.festivalConst.MERGE_RECHARGE)
return b["got_rewards"]
end
_B(_M,"getGotRewardsLength",3220)
function getReward(a,b,c,d)
local e=function(c,e)a:onGetReward(c,e,b,d)end
g.network:sendMsg(g.netConst.CS_ACTIVITY_MERGE_RECHARGE_GET_REWARD,e,{b,c})
end
function onGetReward(a,b,c,d,e)
local f=a:getGotRewards()
f[tostring(d)]=true
g.actMergeRedPointManager.rpNodes[g.activityConst.ACTIVITY_202]:clearState()
g.actMergeRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_202)
if e then e()end
end
function showRechargePoint(a)
local b=g.databaseManager.activityMergeReader:getRowById(g.activityConst.ACTIVITY_202).function_node_id
if not g.mainData.openSwitchData:isAlreadyOpen(b)then
return false
end
if not ActivityData:isOpenByActId(g.activityConst.ACTIVITY_202)then
return false
end
local c=g.databaseManager.activityMergeRecharge
if not a.rechargeData or not a.rechargeData["recharge_gold"]or not c then
return false
end
local d=c:getAllIds()
for e,f in ipairs(d)do
local h=c:getRowById(f)
local i=tostring(h["recharge"])
if h["recharge"]<=a.rechargeData["recharge_gold"]then
if a:checkGetRewardByNum(h["recharge"])==nil then
return true
end
end
end
return false
end
_B(_M,"checkGetRewardByNum",1518) end)
_R("game/modules/activityMergeServer/btn/ActivityListBtnCell",function(...) module(...,_SM"activity.btn.ActivityListBtnCell",_PS)
ActivityMergeProxy=_RM"activityMergeServer.ActivityMergeProxy"
function ctor(a)
super.ctor(a)
a.data=nil
a.proxy=ActivityMergeProxy:ins()
a:initlayout()
a.isSelect=false
end
function setData(a,b)
a.data=b
a.label_name:setText(a.data["name"])
a:setRedPointVisible(b.isRedShow)
a.image:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a.data["icon"]))
end
function setSelected(a)
if a.isSelect then return end
a.isSelect=true
a.button_activity:setBright(false)
sendNotification(g.noteConst.ACTIVITY_MERGE_REFRESH_ITEM,a.data)
end end)
