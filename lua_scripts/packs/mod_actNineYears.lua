local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=
_P.sc local _RM=_P.rm local _RU=_P.ru _R("game/modules/actNineYears/ActNineYearsButtonCell",function(...)module(...,_SU
"BaseListViewCell",_PS)ActNineYearsProxy=_RM"actNineYears.ActNineYearsProxy"function ctor(a)super.ctor(a)a.isSelect=false a.
proxy=ActNineYearsProxy:ins()a:initlayout()end function initlayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_9years_mainbuttonCell")a:addChild(a.panel)a.button_activity=a.panel:getUIByName("Button1")a.image_red=a.panel:
getUIByName("Image_red")a.label_name=a.panel:getUIByName("Label_zhanlingname")a.label_normal=a.panel:getUIByName(
"Label_zhanlingdi")a.image_red:setVisible(false)a.button_activity:setTitleOffsetPosition(ccp(15,0))a.button_activity:
setTitleColor(ccc3(0xd3,0xbd,0x90))a.button_activity:enableTitleStroke(ccc3(0x42,0x1f,0x1b),1,true)a.panel:addEvent(a:
createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())g.util.addLabelStroke(a.label_name,ccc3(0x8f,0x22,0x65))g.
util.addLabelStroke(a.label_normal,ccc3(0x8f,0x22,0x65))end function setRedPointVisible(a,b)a.image_red:setVisible(b)end
function setData(a,b,c)super.setData(a,b,c)a.index=c a.label_name:setText(a.data.activity_name)a.label_normal:setText(a.data.
activity_name)local d=a.proxy:festivalActIsRedByAid(a.data.id)a.image_red:setVisible(d)local e=a.proxy:getCurPageID()a.
label_name:setVisible(false)a.label_normal:setVisible(true)end _B(_M,"createTabEvent",2593,"createTabSound",1911)function
setSelected(a)a.button_activity:setBright(false)if a.proxy:getCurPageID()==a.index then return end a.proxy:setCurPageID(a.
index)a.proxy:setActivityID(a.data.id)sendNotification(g.noteConst.NOTE_NINE_YERAS_PAGE_CHANGE,{id=a.data.id,index=a.index})
end function cancelSelected(a)a.button_activity:setBright(true)end _B(_M,"dispose",224)end)_R(
"game/modules/actNineYears/ActNineYearsPanel",function(...)module(...,_SU"BasePanel",_PS)ActNineYearsProxy=_RM
"actNineYears.ActNineYearsProxy"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ResourcesFreeCombineUI=_RM
"uiModule.ResourcesFreeCombineUI"ActNineYearsButtonCell=_RM"actNineYears.ActNineYearsButtonCell"RES_CONST={ARMATURE_BOOK_URL=
"holidayCard/activity_9years_memoryBook",ARMATURE_CARD_URL="holidayCard/activity_9years_memoryHeka"}function ctor(a,b,c)super
.ctor(a,b)a.proxy=ActNineYearsProxy:ins()a._resourceTypeInfo={}a._resourceTypeInfo[g.actNineYearsConst.ACTIVITY_NINE_CAKE]={{
g.priceTypeConst.GOLD,g.priceTypeConst.NINE_YEARS_COIN1,g.priceTypeConst.NINE_YEARS_COIN2}}a._resourceTypeInfo[g.
actNineYearsConst.ACTIVITY_NINE_EXCHANGE]={{g.priceTypeConst.NINE_YEARS_COIN1,g.priceTypeConst.NINE_YEARS_COIN2}}a.
_resourceTypeInfo[g.actNineYearsConst.ACTIVITY_NiNE_WARWAND]={{g.priceTypeConst.NINE_EDICT_COIN}}a._resourceTypeInfo[g.
actNineYearsConst.ACTIVITY_NINE_CAKE]={{g.priceTypeConst.NINE_CAKE_COIN}}a.proxy:checkDataAvialable(function(...)a:dataReady(
c)end)a:loadRes()end function loadRes(a)g.assetManager:loadRes("common/activity_9years_luckClose")end function removeRes(a)g.
assetManager:removeRes("common/activity_9years_luckClose")end function reOpen(a,b)a.curPage=a:getCurPageID(b)a:
zeroRefreshItem()end function addRes(a)g.assetManager:loadRes(RES_CONST.ARMATURE_BOOK_URL)g.assetManager:loadRes(RES_CONST.
ARMATURE_CARD_URL)end function dataReady(a,b)a.activityPanels={}a.openBtns=a.proxy:getAllActivityList()a.curPage=a:
getCurPageID(b)a.curActivityId=a.proxy:getActivityID()a:addRes()a:initLayout()a:initList()a:refreshPage()a:setBlackBg()a:
addNoter()end function getCurPageID(a,b)if b then for c,d in ipairs(a.openBtns)do if d.id==b then return c end end else
return a.proxy:getCurPageID()end end function initLayout(a)a.panel=g.baseJsonUI:new("UI_activity_9years_main")a:addWidget(a.
panel)a.panel_show=a.panel:getUIByName("Panel_show")a.ListView_list=a.panel:getUIByName("ListView_show")a._listViewAdapter=
ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.ListView_list,ActNineYearsButtonCell,106,0,1,120,0)a._resourcesUI
=ResourcesFreeCombineUI:new()a.panel:addChild(a._resourcesUI)a._resourcesUI:setZOrder(50)a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())end function initList(a)a._listViewAdapter:resetData(a.openBtns)a.
_listViewAdapter:selectedIndex(a.curPage)end function addNoter(a)regNotification(g.noteConst.NOTE_NINE_YERAS_PAGE_CHANGE,a.
refreshPage,a)regNotification(g.noteConst.NOTE_NINE_YERAS_ITEM_REFRESH,a.refreshItem,a)regNotification(g.noteConst.
NOTE_NINE_YERAS_ZERO_REFRESH,a.zeroRefreshItem,a)regNotification(g.noteConst.NOTE_NINE_YERAS_RED_POINT_REFRESH,a.
refreshRedPointItem,a)end function removeNoter(a)removeNotification(g.noteConst.NOTE_NINE_YERAS_PAGE_CHANGE,a
)removeNotification(g.noteConst.NOTE_NINE_YERAS_ITEM_REFRESH,a)removeNotification(g.noteConst.NOTE_NINE_YERAS_ZERO_REFRESH,a
)removeNotification(g.noteConst.NOTE_NINE_YERAS_RED_POINT_REFRESH,a)end function backPanel(a)a:panelReady()super.backPanel(a)
a._resourcesUI:backShow()a:refreshItem()end function upToTopLayer(a)if g.actNineYearsConst.ACTIVITY_NiNE_LINK==a.curPage then
a:refreshItem()end end function createTabEvent(a)local b={}b["Button_exit"]=function(...)a:close()end b["Button_introduction"
]=function(...)g.moduleManager.open(g.panelNameConst.introductionPanel,154)end return b end _B(_M,"createTabSound",3352)
function refreshPage(a,b)if b and b.data then a.curPage=b.data.index a.curActivityId=b.data.id else a.curActivityId=a.proxy:
getActivityID()a.curPage=a.proxy:getCurPageID()end a:refreshItem()if a._resourceTypeInfo[a.curActivityId]then local c=a.
_resourceTypeInfo[a.curActivityId]a._resourcesUI:regInfo(c[1],nil,c[2])else a._resourcesUI:regInfo({g.priceTypeConst.GOLD},
nil,true)end end function refreshRedPointItem(a,b)local c=a:getCurPageID(b.data)local d=a._listViewAdapter:getCellByIndex(c)
if d then local e=a.proxy:festivalActIsRedByAid(b.data)d:setRedPointVisible(e)g.mainData.actNineYearsData:updateRedPoint()end
end function zeroRefreshItem(a)local b=g.timeManager:getServerTime()local c=g.festivalManager:getDb(g.festivalConst.
ACTIVITY_9YEARS).endTime if c<b then local d=function()a:closeAllPanel()a:close()end g.alertManager:showConfirmAlert(lang(
"friend_20"),lang("translate_4468"),lang("friend_18"),d)return end a.proxy:checkDataAvialable(function(...)a.openBtns=a.proxy
:getAllActivityList()a._listViewAdapter:resetData(a.openBtns)if#a.openBtns==3 then a.curPage=3 a:closeAllPanel()end a.
_listViewAdapter:selectedIndex(a.curPage)a:refreshItem()end)end function closeAllPanel(a)if g.moduleManager:
checkHasOpenPanel(g.panelNameConst.actNineYearsLoginBuyPanel)then g.moduleManager.close(g.panelNameConst.
actNineYearsLoginBuyPanel)end if g.moduleManager:checkHasOpenPanel(g.panelNameConst.actNineYearsLuckEggBatchBuyPanel)then g.
moduleManager.close(g.panelNameConst.actNineYearsLuckEggBatchBuyPanel)end if g.moduleManager:checkHasOpenPanel(g.
panelNameConst.actNineYearsLuckEggPointRewardPanel)then g.moduleManager.close(g.panelNameConst.
actNineYearsLuckEggPointRewardPanel)end if g.moduleManager:checkHasOpenPanel(g.panelNameConst.actNineYearsLuckEggGiftPanel)
then g.moduleManager.close(g.panelNameConst.actNineYearsLuckEggGiftPanel)end if g.moduleManager:checkHasOpenPanel(g.
panelNameConst.actNineYearsLuckEggSettlementPanel)then g.moduleManager.close(g.panelNameConst.
actNineYearsLuckEggSettlementPanel)end if g.moduleManager:checkHasOpenPanel(g.panelNameConst.actNineYearsBattlePrivilegePanel
)then g.moduleManager.close(g.panelNameConst.actNineYearsBattlePrivilegePanel)end if g.moduleManager:checkHasOpenPanel(g.
panelNameConst.actNineYearsBattleBoxPanel)then g.moduleManager.close(g.panelNameConst.actNineYearsBattleBoxPanel)end if g.
moduleManager:checkHasOpenPanel(g.panelNameConst.actNineYearsCakeTargetRewardPanel)then g.moduleManager.close(g.
panelNameConst.actNineYearsCakeTargetRewardPanel)end if g.moduleManager:checkHasOpenPanel(g.panelNameConst.
actNineYearsCakeExchangePanel)then g.moduleManager.close(g.panelNameConst.actNineYearsCakeExchangePanel)end if g.
moduleManager:checkHasOpenPanel(g.panelNameConst.actNineYearsCakeMakePanel)then g.moduleManager.close(g.panelNameConst.
actNineYearsCakeMakePanel)end if g.moduleManager:checkHasOpenPanel(g.panelNameConst.actNineYearsCakeRankPanel)then g.
moduleManager.close(g.panelNameConst.actNineYearsCakeRankPanel)end if g.moduleManager:checkHasOpenPanel(g.panelNameConst.
actNineYearsCakeRewardPreviewPanel)then g.moduleManager.close(g.panelNameConst.actNineYearsCakeRewardPreviewPanel)end if g.
moduleManager:checkHasOpenPanel(g.panelNameConst.actNineYearsCakeFastUsePanel)then g.moduleManager.close(g.panelNameConst.
actNineYearsCakeFastUsePanel)end if g.moduleManager:checkHasOpenPanel(g.panelNameConst.actNineYearsMemoryCardPanel)then g.
moduleManager.close(g.panelNameConst.actNineYearsMemoryCardPanel)end if g.moduleManager:checkHasOpenPanel(g.panelNameConst.
actNineYearsMemoryBookPanel)then g.moduleManager.close(g.panelNameConst.actNineYearsMemoryBookPanel)end if g.moduleManager:
checkHasOpenPanel(g.panelNameConst.actNineYearsExchangeBuyPanel)then g.moduleManager.close(g.panelNameConst.
actNineYearsExchangeBuyPanel)end end function refreshItem(a)if a.curActivity then a.curActivity:setVisible(false)end a:
setItem()end _B(_M,"setItem",7283)function getName(a)return g.panelNameConst.actNineYearsPanel end function close(a)a.proxy:
setCurPageID(1)a.proxy:setActivityID()a:removeRes()g.moduleManager.close(a:getName())end function removeRes(a)g.assetManager:
removeRes(RES_CONST.ARMATURE_BOOK_URL)g.assetManager:removeRes(RES_CONST.ARMATURE_CARD_URL)end function dispose(a)a:
removeNoter()a:removeRes()a._resourcesUI:dispose()for b,c in pairs(a.activityPanels)do if c then c:dispose()c:
removeFromParentAndCleanup(true)c=nil end end a._listViewAdapter:dispose()end end)_R(
"game/modules/actNineYears/ActNineYearsProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951)function ctor(a)
super.ctor(a)end function essentialData(a)return{g.mainData.actNineYearsData}end function toString(a)return
"actEightYearsProxy"end function ctor(a)super.ctor(a)a.allActivity={}a.actTab={}a.allActivity[g.actNineYearsConst.
ACTIVITY_NiNE_LOGIN]=require("game.modules.actNineYears.login.ActNineYearsLoginItem")a.allActivity[g.actNineYearsConst.
ACTIVITY_NINE_MEMORY]=require("game.modules.actNineYears.memory.ActNineYearsMemoryItem")a.allActivity[g.actNineYearsConst.
ACTIVITY_NiNE_WARWAND]=require("game.modules.actNineYears.battlePass.ActNineYearsBattleItem")a.allActivity[g.
actNineYearsConst.ACTIVITY_NiNE_COLOREGG]=require("game.modules.actNineYears.luckyEgg.ActNineYearsLuckEggItem")a.allActivity[
g.actNineYearsConst.ACTIVITY_NINE_EXCHANGE]=require("game.modules.actNineYears.exchange.ActNineYearsExchangeItem")a.
allActivity[g.actNineYearsConst.ACTIVITY_NINE_RECHARGE]=require("game.modules.actNineYears.recharge.ActNineYearsRechargeItem"
)a.allActivity[g.actNineYearsConst.ACTIVITY_NINE_CAKE]=require("game.modules.actNineYears.cake.ActNineYearsCaketem")a.
allActivity[g.actNineYearsConst.ACTIVITY_NiNE_LINK]=require("game.modules.actNineYears.link.ActNineYearsLinkItem")a.
lastIndexs={}a.lastIndexs[1]=g.actNineYearsConst.ACTIVITY_NiNE_COLOREGG a.lastIndexs[2]=g.actNineYearsConst.
ACTIVITY_NINE_CAKE a.lastIndexs[3]=g.actNineYearsConst.ACTIVITY_NINE_EXCHANGE end _B(_M,"getCurActivityByKey",754)function
getCurPageID(a)return a.pageId or 1 end function setCurPageID(a,b)a.pageId=b end _B(_M,"getActivityID",1328)function
setActivityID(a,b)a.activityId=b end function getAllActivityList(a)if a:activityLastDay()then a.actTab={}for b,c in ipairs(a.
lastIndexs)do local d=g.databaseManager.act9YearsCeremonyReader:getRowById(c)a.actTab[#a.actTab+1]=d end return a.actTab end
if#a.actTab>0 then return a.actTab end a.actTab={}local e=g.databaseManager.act9YearsCeremonyReader:getAllIds()for f,h in
ipairs(e)do local i=g.databaseManager.act9YearsCeremonyReader:getRowById(h)a.actTab[#a.actTab+1]=i end return a.actTab end
function activityLastDay(a)local b=a:getFDBData()if b then local c=g.timeManager:getServerTime()local d=g.festivalManager:
getDb(g.festivalConst.ACTIVITY_9YEARS).endTime-b.exchange_days return d<c end return false end function getFDBData(a)if g.
festivalManager:isOpen(g.festivalConst.ACTIVITY_9YEARS)then a.fdb=g.festivalManager:getDb(g.festivalConst.ACTIVITY_9YEARS):
getRowById(1)end return a.fdb end function festivalActIsRedByAid(a,b)local c=g.mainData.actNineYearsData.redCheckFuns if c[b]
then return c[b]()end return false end function getBookReward(a)local b=a.fdb.item_id if g.util:checkBagsFullByRewards(b)then
g.alertSuspend:showAlert(lang("translate_1714"))return end g.network:sendMsg(g.netConst.CS_ACTIVITY_9YEARS_RRECVBOOK,function
(a,c)if a=="ok"then g.mainData.actNineYearsData:setMemoryBookReceive(true)g.rewardManager:addRewardsByFixTb(b,false)g.
moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b)sendNotification(g.noteConst.NOTE_NINE_YERAS_RED_POINT_REFRESH,g.
actNineYearsConst.ACTIVITY_NINE_MEMORY)end end,{})end function getCardReward(a)local b=a.fdb.card_reward if g.util:
checkBagsFullByRewards(b)then g.alertSuspend:showAlert(lang("translate_1714"))return end g.network:sendMsg(g.netConst.
CS_ACTIVITY_9YEARS_RRECVCARD,function(a,c)if a=="ok"then g.mainData.actNineYearsData:setMemoryCardReceive(true)g.
rewardManager:addRewardsByFixTb(b,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b)sendNotification(g.
noteConst.NOTE_NINE_YERAS_RED_POINT_REFRESH,g.actNineYearsConst.ACTIVITY_NINE_MEMORY)end end,{})end function
getCakeBagStatus(a,b)local c=function(c,d)a:onGetCakeBagStatus(c,b)end g.network:sendMsg(g.netConst.
CS_ACTIVITY_9YEARS_GETCAKEBAGSTATUS,c)end function onGetCakeBagStatus(a,b,c)a.getNum=b.get_num a.dayNum=b.day_num if c then
c()end end end)_R("game/modules/actNineYears/battlePass/ActNineYearsBattleBoxPanel",function(...)module(...,_SU"BasePanel",
_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"RewardCell=_RM"reward.cell.RewardItem2"function ctor(a,b,c)
super.ctor(a,b)a.data=c a:initLayout()a:initData()a:setOutSideClose(true)end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_9years_battlePass_box")a:addWidget(a.panel)a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.
panel:getUIByName("ListView_show"),nil,70,10,4,70,10)a._listView:regCellCreater(function()local b=a._listView:
getCellByCellTypeFromPool("RewardCell1")if b~=nil then return b end b=RewardCell:new(3)b:setCellType("RewardCell")return b
end,a)end function initData(a)a._listView:resetData(a.data)end function getName(a)return g.panelNameConst.
actNineYearsBattleBoxPanel end _B(_M,"dispose",1270)end)_R("game/modules/actNineYears/battlePass/ActNineYearsBattleItem",
function(...)module(...,_SU"BaseUI",_PS)TabButtonList=_RU"TabButtonList"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActNineYearsBattleRewardCell=_RM
"actNineYears.battlePass.ActNineYearsBattleRewardCell"ActNineYearsBattleTaskCall=_RM
"actNineYears.battlePass.ActNineYearsBattleTaskCall"ActNineYearsBattleProxy=_RM
"actNineYears.battlePass.ActNineYearsBattleProxy"function ctor(a)super.ctor(a)a.proxy=ActNineYearsBattleProxy:ins()a.fdb=g.
festivalManager:getDb(g.festivalConst.ACTIVITY_9YEARS):getRowById(1)a:initUI()a:refreshUI()end function initUI(a)a.panel=g.
baseJsonUI:new("UI_activity_9years_battlePass")a:addChild(a.panel)a.Button_reward=a.panel:getUIByName("Button_reward")a.
Button_task=a.panel:getUIByName("Button_task")a.Label_integral=a.panel:getUIByName("Label_integral")a.Image_taskRed=a.panel:
getUIByName("Image_taskRed")a.Image_rewardRed=a.panel:getUIByName("Image_rewardRed")a.Panel_task=a.panel:getUIByName(
"Panel_task")a.Panel_reward=a.panel:getUIByName("Panel_reward")a.Label_boxName_1=a.panel:getUIByName("Label_boxName_1")a.
Label_boxName_2=a.panel:getUIByName("Label_boxName_2")a.Label_boxName_3=a.panel:getUIByName("Label_boxName_3")a.
Label_boxName_4=a.panel:getUIByName("Label_boxName_4")a.Label_num_box=a.panel:getUIByName("Label_num_box")a.Label_boxName_1:
setText(string.format(lang("translate_4469"),a.fdb["battlePass_condition"]))a.Label_boxName_3:setText(a.fdb[
"battlePass_score"])a.Button_get=a.panel:getUIByName("Button_get")a._listView=ListViewWithBaseCellAdapter:new()a._listView:
regUI(a.panel:getUIByName("ListView_reward"),ActNineYearsBattleRewardCell,92,0,1,570)a._task_listView=
ListViewWithBaseCellAdapter:new()a._task_listView:regUI(a.panel:getUIByName("ListView_task"),ActNineYearsBattleTaskCall,122,5
,1,570)a.lb_time=a.panel:getUIByName("Label_activityTime")a._timeAdapter=LessTimeLabelAdapter:new()a._timeAdapter:regInfo(a.
lb_time,a.timeChangeCallback,a,a.timeEndCallback,a)a.lb_Tasktime=a.panel:getUIByName("Label_taskTime")a._taskTimeAdapter=
LessTimeLabelAdapter:new()a._taskTimeAdapter:regInfo(a.panel:getUIByName("Label_taskTime"),nil,a,a.timeEndCallback,a)a.panel:
addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:createTabSound())a.tabButtons=TabButtonList:new()a.tabButtons:
setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))local b={}b[
a.Button_reward]=function()a:tabsHandler(1)end b[a.Button_task]=function()a:tabsHandler(2)end local c={}c[a.Button_reward]=g.
soundConst.SOUND_UI_NORMAL_TABBUTTON c[a.Button_task]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON a.tabButtons:
setTouchBeginSoundMap(c)a:tabsHandler(1)a.tabButtons:setButtons(b)a.tabButtons:setDefaultSelect(a.Button_reward)g.util.
addLabelStroke(a.lb_time,ccc3(0xad,0x2f,0x12))g.util.addLabelStroke(a.lb_Tasktime,ccc3(0xad,0x2f,0x12))g.util.addLabelStroke(
a.panel:getUIByName("Label_rechargeName"),ccc3(0xad,0x2f,0x12))g.util.addLabelStroke(a.panel:getUIByName("Label_integralDes")
,ccc3(0xad,0x2f,0x12))g.util.addLabelStroke(a.panel:getUIByName("Label_integral"),ccc3(0xad,0x2f,0x12))g.util.addLabelStroke(
a.panel:getUIByName("Label_time"),ccc3(0xad,0x2f,0x12))g.util.addLabelStroke(a.panel:getUIByName("Label_taskTime_des"),ccc3(
0xad,0x2f,0x12))g.util.addLabelStroke(a.panel:getUIByName("Label_get"),ccc3(0xd4,0x69,0x28))g.util.addLabelStroke(a.panel:
getUIByName("Label_boxName"),ccc3(0xd4,0x69,0x28))g.util.addLabelStroke(a.Label_boxName_1,ccc3(0xd4,0x69,0x28))g.util.
addLabelStroke(a.Label_boxName_2,ccc3(0xd4,0x69,0x28))g.util.addLabelStroke(a.Label_boxName_3,ccc3(0xd4,0x69,0x28))g.util.
addLabelStroke(a.Label_boxName_4,ccc3(0xd4,0x69,0x28))g.util.addLabelStroke(a.panel:getUIByName("Label_rewardDes"),ccc3(0xe7,
0x89,0x4e))g.util.addLabelStroke(a.panel:getUIByName("Label_taskDes"),ccc3(0xe7,0x89,0x4e))g.util.addLabelStroke(a.panel:
getUIByName("Label_reward1"),ccc3(0xe7,0x89,0x4e))g.util.addLabelStroke(a.panel:getUIByName("Label_reward1_1"),ccc3(0xe7,0x89
,0x4e))g.util.addLabelStroke(a.panel:getUIByName("Label_reward1_2"),ccc3(0xe7,0x89,0x4e))end function setTaskRedPoint(a)a.
Image_taskRed:setVisible(g.mainData.actNineYearsData:getTaskRedPoint())end function setRewardRedPoint(a)a.Image_rewardRed:
setVisible(false)end _B(_M,"timeChangeCallback",1610)function tabsHandler(a,b)if b==2 then a.Panel_task:setVisible(true)a.
Panel_reward:setVisible(false)else a.Panel_task:setVisible(false)a.Panel_reward:setVisible(true)end end function
_creatEventTb(a)local b={}b["Button_get"]=function()a:getReward()end b["Button_box"]=function()a:onClickBox()end b[
"Button_recharge"]=function()a:recharge()end return b end function onClickBox(a)local b=a.fdb["battlePass_reward"]g.
moduleManager.open(g.panelNameConst.actNineYearsBattleBoxPanel,b)end function recharge(a)g.moduleManager.open(g.
panelNameConst.actNineYearsBattlePrivilegePanel)end function getReward(a)local b=function()local b={}for c,d in ipairs(a.fdb.
battlePass_reward)do b[c]={}b[c][1]=d[1]b[c][2]=d[2]b[c][3]=d[3]*a.isGetNum end g.rewardManager:addRewardsByFixTb(b,false)g.
moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b,true)g.mainData.actNineYearsData.box_open_num=g.mainData.
actNineYearsData.box_open_num+a.isGetNum a:isShowGetBtn()end a.proxy:recvUnLimitBoxReward(b)end _B(_M,"createTabSound",3361)
function refreshUI(a)local b=g.timeManager:getServerTime()local c=g.festivalManager:getDb(g.festivalConst.ACTIVITY_9YEARS)
local d=c.endTime-c:getRowById(1).exchange_days a._timeAdapter:setLessTime(d-b)local e=g.timeUtil:getToday0AmTimeStamp(b+
86400)a._taskTimeAdapter:setLessTime(e-b)a._listView:resetData(a.proxy:getRewardReader())a._task_listView:resetData(a:
getTaskListData())a.Label_integral:setText(a.proxy:getEdictScore())a:isShowGetBtn()a:setTaskRedPoint()a:setRewardRedPoint()
end function getTaskListData(a)local b={}local c=a.proxy:getTaskData()for d,e in ipairs(a.proxy:getTaskReader())do local f=c[
tostring(e["id"])].status b[d]={}b[d]["data"]=e b[d]["status"]=e["status"]b[d]["isGet"]=f==3 b[d]["id"]=e["id"]b[d]["fn"]=
function()a:resetTaskListData()end end a:sortByGet(b)return b end _B(_M,"sortByGet",6286)function resetTaskListData(a)a.
_task_listView:resetData(a:getTaskListData())end function isShowGetBtn(a)a.Button_get:setVisible(false)local b=a.proxy:
getEdictScore()-a.fdb["battlePass_condition"]if b>0 then local c=math.floor(b/a.fdb["battlePass_score"])a.isGetNum=c-g.
mainData.actNineYearsData.box_open_num if a.isGetNum>=1 then a.Button_get:setVisible(true)end end a.Label_num_box:setText(a.
isGetNum)end _B(_M,"createInstance",239)function dispose(a)a._timeAdapter:dispose()a._taskTimeAdapter:dispose()super.dispose(
a)end end)_R("game/modules/actNineYears/battlePass/ActNineYearsBattleItemCell",function(...)module(...,_SU"BaseListViewCell",
_PS)ActNineYearsBattleProxy=_RM"actNineYears.battlePass.ActNineYearsBattleProxy"_B(_M,"ctor",2403)function initCellUI(a)a.
panel=g.baseJsonUI:new("UI_activity_9years_battlePass_item_cell")a:addChild(a.panel)a.Image_lock=a.panel:getUIByName(
"Image_lock")a.Image_received=a.panel:getUIByName("Image_received")a.Image_icon=a.panel:getUIByName("Image_icon")a.Panel_get=
a.panel:getUIByName("Panel_get")a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:createTabSound())end
function setData(a,b,c)super.setData(a,b,c)a:createIcon(b)a.Image_lock:setVisible(false)a.Image_received:setVisible(false)a.
Panel_get:setVisible(false)a.effectSprite:setVisible(false)if not b["unlock"]and not b["free"]then a.Image_lock:setVisible(
true)elseif b["status"]==3 then a.Image_received:setVisible(true)elseif b["status"]==2 and b["unlock"]then a.effectSprite:
setVisible(true)a.Panel_get:setVisible(true)end end function createIcon(a,b)if a._icon==nil then local c={}c.type=g.
modelConst.MT_NORMALEFFECT c.motion_id="touxiangkuang_up"c.path="MagicEffect/"a.effectSprite=g.actionDisplayManager:
getActionSprite(c)a.effectSprite:playArmature("touxiangkuang_up")a.effectSprite:playArmatureWithIndex(0)a.effectSprite:play()
a.effectSprite:setScale(0.6)a.effectSprite:setAnchorPoint(ccp(0.5,0.5))a._icon=g.priceIconFactory:createIconByTable(b[
"reward"],g.priceTypeConst.TYPE_2,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a.Image_icon:addChild(a._icon)a._icon:
setAnchorPoint(ccp(.5,.5))a._icon:addNode(a.effectSprite)if a._icon.setNumFontSize then a._icon:setNumFontSize(18)end a.
effectSprite:setPosition(ccp(a._icon:getSize().width/2,a._icon:getSize().height/2))else a.effectSprite:dispose()a.
effectSprite:removeFromParentAndCleanup(true)a.effectSprite=nil a._icon:removeFromParentAndCleanup(true)a._icon=nil a:
createIcon(b)end end function _creatEventTb(a)local b={}b["Panel_get"]=function()a.proxy:getReward()end return b end function
createTabSound(a)local b={}b["Panel_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end _B(_M,"dispose",224)end)_R(
"game/modules/actNineYears/battlePass/ActNineYearsBattlePrivilegePanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"RewardCell=_RM"reward.cell.RewardItem2"function ctor(a,b)super.
ctor(a,b)local db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_9YEARS)if not db then a:abortCtor()return end a.fdb=db:getRowById(1)a:initLayout()a:initData()a:
setButtonState()a:setBlackBg()a:addNoter()end _B(_M,"addNoter",1457,"removeNoter",863)function initLayout(a)a.panel=g.
baseJsonUI:new("UI_activity_9years_battlePass_privilege")a:addWidget(a.panel)a.Button_buy1=a.panel:getUIByName("Button_buy1")
a.Button_buy2=a.panel:getUIByName("Button_buy2")a.Label_buy1=a.panel:getUIByName("Label_buy1")a.Label_buy2=a.panel:
getUIByName("Label_buy2")a.Image_purchased1=a.panel:getUIByName("Image_purchased1")a.Image_purchased2=a.panel:getUIByName(
"Image_purchased2")a.Image_purchased3=a.panel:getUIByName("Image_purchased3")a.Button_buyAll=a.panel:getUIByName(
"Button_buyAll")a.Label_price=a.panel:getUIByName("Label_price")g.util.addLabelStroke(a.panel:getUIByName("Label_des"),ccc3(
0x9e,0x29,0x1b))g.util.addLabelStroke(a.panel:getUIByName("Label_des2"),ccc3(0xde,0x61,0x24))g.util.addLabelStroke(a.panel:
getUIByName("Label_des1"),ccc3(0xde,0x61,0x24))g.util.addLabelStroke(a.panel:getUIByName("Label_title"),ccc3(0xde,0x61,0x24))
a._listView1=ListViewWithBaseCellAdapter:new()a._listView1:regUI(a.panel:getUIByName("ListView_reward1"),nil,60,5,3,60,5)a.
_listView1:regCellCreater(function()local b=a._listView1:getCellByCellTypeFromPool("RewardCell1")if b~=nil then return b end
b=RewardCell:new(2)b:setCellType("RewardCell")return b end,a)a._listView2=ListViewWithBaseCellAdapter:new()a._listView2:
regUI(a.panel:getUIByName("ListView_reward2"),nil,60,5,3,60,5)a._listView2:regCellCreater(function()local b=a._listView2:
getCellByCellTypeFromPool("RewardCell2")if b~=nil then return b end b=RewardCell:new(2)b:setCellType("RewardCell")return b
end,a)a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:createTabSound())end function refreshPanel(a)a.
isGet1=g.mainData.actNineYearsData.edict_high_status a.isGet2=g.mainData.actNineYearsData.edict_rare_status a:setButtonState(
)g.alertSuspend:showAlert(lang("translate_4470"))end function initData(a)local b=g.databaseManager.act9YearsBattlePassReader:
getAllIds()local c={}local d={}for e,f in ipairs(b)do local h=g.databaseManager.act9YearsBattlePassReader:getRowById(f)c=g.
util:mergeTable(c,h.level_reward2)d=g.util:mergeTable(d,h.level_reward3)end local i=function(a,b,c)for d,e in ipairs(c)do if
e[1]==b[1]and e[2]==b[2]then return d end end return nil end local j=function(a,b,c)b[c][3]=b[c][3]+a[3]end c=g.mainData.
actNineYearsData.mergeTable(c,i,j)d=g.mainData.actNineYearsData.mergeTable(d,i,j)a.rechargeData4={}a.rechargeData5={}a.
rechargeData6={}a.rechargeData4=g.databaseManager.act9YearsRechargeReader:getRowById(4)a.rechargeData5=g.databaseManager.
act9YearsRechargeReader:getRowById(5)a.rechargeData6=g.databaseManager.act9YearsRechargeReader:getRowById(6)a._listView1:
resetData(c)a._listView2:resetData(d)a.Label_buy1:setText(string.format(lang("translate_3118"),a.rechargeData4["price"]))a.
Label_buy2:setText(string.format(lang("translate_3118"),a.rechargeData5["price"]))a.Label_price:setText(string.format(lang(
"translate_3118"),a.rechargeData6["price"]))a.isGet1=g.mainData.actNineYearsData.edict_high_status a.isGet2=g.mainData.
actNineYearsData.edict_rare_status end function setButtonState(a)a.Button_buy1:setVisible(not a.isGet1)a.Button_buy2:
setVisible(not a.isGet2)a.Image_purchased1:setVisible(a.isGet1)a.Image_purchased2:setVisible(a.isGet2)a.Image_purchased3:
setVisible(false)a.Button_buyAll:setVisible(false)if a.isGet1 and a.isGet2 then a.Image_purchased3:setVisible(true)elseif a.
isGet1 or a.isGet2 then a.Button_buyAll:setVisible(true)a.Button_buyAll:setTouchEnabled(false)g.util:shader(a.Button_buyAll,1
)else a.Button_buyAll:setVisible(true)end end function _creatEventTb(a)local b={}b["Button_buy1"]=function()a:purchaseCallF(4
)end b["Button_buy2"]=function()a:purchaseCallF(5)end b["Button_buyAll"]=function()a:purchaseCallF(6)end b["Button_close"]=
function()a:close()end return b end _B(_M,"createTabSound",5104)function purchaseCallF(a,b)a.data=a["rechargeData"..b]local c
="04"local d=a.data[g.SDKUtil.getPL()]local e=28 local f=g.databaseManager.payReader:getRowById(d)if g.mainData.bagData:
getNumByTempId(f.moneytransferticket)>0 then return g.mainData.actNineYearsData:useVoucher(b)end g.SDKUtil.pay(tostring(f.id)
,tostring(f.consume_money),c,f.title,f.currency_name,f.des,{e,b,d})end function getName(a)return g.panelNameConst.
actNineYearsBattlePrivilegePanel end _B(_M,"dispose",3023)end)_R(
"game/modules/actNineYears/battlePass/ActNineYearsBattleProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951,
"ctor",223)function getEdictScore(a)return g.mainData.actNineYearsData.edict_score end function mergeTable(a,b,c)local d={}
for e,f in ipairs(b)do table.insert(d,f)end for g,h in ipairs(c)do table.insert(d,h)end return d end function
getRewardReader(a)if a.rewardReader then return a.rewardReader end local b=g.databaseManager.act9YearsBattlePassReader:
getAllIds()a.rewardReader={}for c,d in ipairs(b)do a.rewardReader[c]=g.databaseManager.act9YearsBattlePassReader:getRowById(d
)end return a.rewardReader end _B(_M,"getTaskReader",5739)function getTaskReward(a,b)local c=function(c,d)a:onGetTaskReward(c
,b)end g.network:sendMsg(g.netConst.CS_ACTIVITY_9YEARS_RRECVTASKREWARD,c)end function onGetTaskReward(a,b,c)if b=="ok"then a:
getAllTaskReward()if c then c()end elseif b=="cfg error"then g.alertSuspend:showAlert(lang("translate_4209"))elseif b==
"not open"then g.alertSuspend:showAlert(lang("newYear_5"))end end function getAllTaskReward(a)local b=a:getTaskData()local c=
{}for d,e in ipairs(a:getTaskReader())do local f=b[tostring(e["id"])].status if f==2 then c=a:mergeTable(c,e.reward)b[
tostring(e["id"])].status=3 elseif b[tostring(e["id"])].status==1 and b[tostring(e["id"])].rate>=e["taskGoal"]then c=a:
mergeTable(c,e.reward)b[tostring(e["id"])].status=3 end end g.rewardManager:addRewardsByFixTb(c,false)g.moduleManager.open(g.
panelNameConst.gainItemListInfoPanel,c,true)sendNotification(g.noteConst.NOTE_NINE_YERAS_ITEM_REFRESH)sendNotification(g.
noteConst.NOTE_NINE_YERAS_RED_POINT_REFRESH,g.actNineYearsConst.ACTIVITY_NiNE_WARWAND)end function getReward(a,b)local c=
function(c,d)a:onGetReward(c,b)end g.network:sendMsg(g.netConst.CS_ACTIVITY_9YEARS_RECVEDICTREWARD,c)end function
onGetReward(a,b,c)if b=="ok"then a:getAllItemReward()if c then c()end elseif b=="cfg error"then g.alertSuspend:showAlert(
lang("translate_4209"))elseif b=="not open"then g.alertSuspend:showAlert(lang("newYear_5"))end end function getAllItemReward(
a)local b=g.mainData.actNineYearsData.edict_score local c=g.mainData.actNineYearsData.edict_info local d=g.mainData.
actNineYearsData.edict_high_status local e=g.mainData.actNineYearsData.edict_rare_status local f={}for h,i in ipairs(a:
getRewardReader())do if i["score"]<=b then if not c[tostring(i["id"])].normal then f=a:mergeTable(f,i["free_reward"])c[
tostring(i["id"])].normal=true end if d and not c[tostring(i["id"])].high then f=a:mergeTable(f,i["level_reward2"])c[
tostring(i["id"])].high=true end if e and not c[tostring(i["id"])].rare then f=a:mergeTable(f,i["level_reward3"])c[tostring(i
["id"])].rare=true end end end g.rewardManager:addRewardsByFixTb(f,false)g.moduleManager.open(g.panelNameConst.
gainItemListInfoPanel,f,true)sendNotification(g.noteConst.NOTE_NINE_YERAS_ITEM_REFRESH)sendNotification(g.noteConst.
NOTE_NINE_YERAS_RED_POINT_REFRESH,g.actNineYearsConst.ACTIVITY_NiNE_WARWAND)end function mergeTable(a,b,c)local d={}for e,f
in ipairs(b)do table.insert(d,f)end for g,h in ipairs(c)do table.insert(d,h)end return d end function recvUnLimitBoxReward(a,
b)local c=function(c,d)a:onRecvUnLimitBoxReward(c,b)end g.network:sendMsg(g.netConst.CS_ACTIVITY_9YEARS_RECVUNLIMITBOXREWARD,
c)end function onRecvUnLimitBoxReward(a,b,c)if b=="ok"then if c then c()end sendNotification(g.noteConst.
NOTE_NINE_YERAS_ITEM_REFRESH)sendNotification(g.noteConst.NOTE_NINE_YERAS_RED_POINT_REFRESH,g.actNineYearsConst.
ACTIVITY_NiNE_WARWAND)elseif b=="cfg error"then g.alertSuspend:showAlert(lang("translate_4209"))elseif b=="not open"then g.
alertSuspend:showAlert(lang("newYear_5"))end end function getTaskData(a)return g.mainData.actNineYearsData.taskData end end
)_R("game/modules/actNineYears/battlePass/ActNineYearsBattleRewardCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActNineYearsBattleProxy=_RM
"actNineYears.battlePass.ActNineYearsBattleProxy"ActNineYearsBattleItemCell=_RM
"actNineYears.battlePass.ActNineYearsBattleItemCell"_B(_M,"ctor",2403)function initCellUI(a)a.panel=g.baseJsonUI:new(
"UI_activity_9years_battlePass_reward_cell")a:addChild(a.panel)a.Label_score=a.panel:getUIByName("Label_score")a.
ProgressBar_JD=a.panel:getUIByName("ProgressBar_JD")a._listView1=ListViewWithBaseCellAdapter:new()a._listView1:regUI(a.panel:
getUIByName("ListView_freeReward"),ActNineYearsBattleItemCell,60,5,1,60)a._listView2=ListViewWithBaseCellAdapter:new()a.
_listView2:regUI(a.panel:getUIByName("ListView_level2Reward"),ActNineYearsBattleItemCell,60,5,1,60)a._listView3=
ListViewWithBaseCellAdapter:new()a._listView3:regUI(a.panel:getUIByName("ListView_level3Reward"),ActNineYearsBattleItemCell,
60,5,1,60)a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:createTabSound())end function _creatEventTb(a)
local b={}b["Panel_freeReward"]=function()a:getReward(1)end b["Panel_level2Reward"]=function()a:getReward(2)end b[
"Panel_level3Reward"]=function()a:getReward(3)end return b end function createTabSound(a)local b={}b["Panel_freeReward"]=g.
soundConst.SOUND_UI_NORMAL_CLICK b["Panel_level2Reward"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Panel_level3Reward"]=g.
soundConst.SOUND_UI_NORMAL_CLICK return b end _B(_M,"getReward",36)function setData(a,b,c)super.setData(a,b,c)a.unlock=a.data
.score<=a.proxy:getEdictScore()a.edict_info=g.mainData.actNineYearsData.edict_info a._listView1:resetData(a:
getFreeRewardData())a._listView2:resetData(a:getLevelRewardData_2())a._listView3:resetData(a:getLevelRewardData_3())a.
Label_score:setText(b.score)a.ProgressBar_JD:setVisible(a.unlock)end function getFreeRewardData(a)local b={}for c,d in
ipairs(a.data.free_reward)do local e={}e["reward"]=d e["status"]=a:setRewardStatusByData(a.edict_info[tostring(a.data["id"])]
.normal)e["free"]=true e["unlock"]=true b[c]=e end return b end function getLevelRewardData_2(a)local b={}for c,d in ipairs(a
.data.level_reward2)do local e={}e["reward"]=d e["status"]=a:setRewardStatusByData(a.edict_info[tostring(a.data["id"])].high)
e["unlock"]=g.mainData.actNineYearsData.edict_high_status b[c]=e end return b end function getLevelRewardData_3(a)local b={}
for c,d in ipairs(a.data.level_reward3)do local e={}e["reward"]=d e["status"]=a:setRewardStatusByData(a.edict_info[tostring(a
.data["id"])].rare)e["unlock"]=g.mainData.actNineYearsData.edict_rare_status b[c]=e end return b end function
setRewardStatusByData(a,b)if not b and a.unlock then return 2 elseif b then return 3 end return 1 end function dispose(a)a.
_listView1:dispose()a._listView2:dispose()a._listView3:dispose()super.dispose(a)end end)_R(
"game/modules/actNineYears/battlePass/ActNineYearsBattleTaskCall",function(...)module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"RewardCell=_RM"reward.cell.RewardItem2"ActNineYearsBattleProxy=
_RM"actNineYears.battlePass.ActNineYearsBattleProxy"_B(_M,"ctor",2403)function initCellUI(a)a.panel=g.baseJsonUI:new(
"UI_activity_9years_battlePass_task_cell")a:addChild(a.panel)a.Label_title=a.panel:getUIByName("Label_title")a.Label_progress
=a.panel:getUIByName("Label_progress")a.Button_get=a.panel:getUIByName("Button_get")a.Button_go=a.panel:getUIByName(
"Button_go")a.Image_received=a.panel:getUIByName("Image_received")a._listView=ListViewWithBaseCellAdapter:new()a._listView:
regUI(a.panel:getUIByName("ListView_reward"),nil,60,5,1,60)a._listView:regCellCreater(function()local b=a._listView:
getCellByCellTypeFromPool("RewardCell")if b~=nil then return b end b=RewardCell:new(2)b:setCellType("RewardCell")return b end
,a)g.util.addLabelStroke(a.Label_title,ccc3(0x8f,0x22,0x65))g.util.addLabelStroke(a.Label_progress,ccc3(0x8f,0x22,0x65))g.
util.addLabelStroke(a.panel:getUIByName("Label_go"),ccc3(0x9e,0x29,0x1b))g.util.addLabelStroke(a.panel:getUIByName(
"Label_get"),ccc3(0x9e,0x29,0x1b))a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:createTabSound())end
function setData(a,b,c)super.setData(a,b,c)a.taskData=b["data"]a._listView:resetData(a.taskData.reward)a.Label_title:setText(
a.taskData.desc)local d=a.proxy:getTaskData()a.curNum=d[tostring(a.taskData["id"])].rate a.status=d[tostring(a.taskData["id"]
)].status a.Label_progress:setText(string.format("%s/%s",a.curNum,a.taskData.taskGoal))a:setButtonState()end function
setButtonState(a)a.Button_get:setVisible(false)a.Button_go:setVisible(false)a.Image_received:setVisible(false)if a.status==1
then a.Button_go:setVisible(true)elseif a.status==2 then a.Button_get:setVisible(true)elseif a.status==3 then a.
Image_received:setVisible(true)end end function _creatEventTb(a)local b={}b["Button_get"]=function()a:getReward()end b[
"Button_go"]=function()a:linkFun()end return b end _B(_M,"createTabSound",3358)function getReward(a)local b=function()if a.
data["fn"]then a.data["fn"]()end end a.proxy:getTaskReward(b)end function linkFun(a)if a.taskData.jumpID then g.
linkTargetManager:linkById(a.taskData.jumpID)end end _B(_M,"dispose",224)end)_R(
"game/modules/actNineYears/cake/ActNineYearsCakeCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActNineYearsCakeProxy=_RM
"actNineYears.cake.ActNineYearsCakeProxy"function ctor(a)super.ctor(a)a.proxy=ActNineYearsCakeProxy:ins()a:initUI(
)regNotification(g.noteConst.BAG_DATA_CHANGE,a.refreshRed,a)end function initUI(a)a.panel=g.baseJsonUI:new(
"UI_activity_9years_cake_cell")a:addChild(a.panel)a.panel:addEvent({Button_cake=function()a:makeCake()end})a.panel:
addTouchBeginSoundMap({Button_cake=g.soundConst.SOUND_UI_NORMAL_CLICK})a.labelName=a.panel:getUIByName("Label_cake_name")g.
util.addLabelStroke(a.labelName,ccc3(0x8a,0,0))a.button=a.panel:getUIByName("Button_cake")a.red=a.panel:getUIByName(
"Image_cake_red")a.imageNeed=a.panel:getUIByName("Image_need")g.util.addLabelStroke(a.labelName,ccc3(0x8a,0,0))end function
makeCake(a)g.moduleManager.open(g.panelNameConst.actNineYearsCakeMakePanel,a.db)end function setData(a,b,c)super.setData(a,b,
c)a.index=c a.db=b a.labelName:setText(b.cake_name)a.button:loadTextureNormal(string.format("%s/%s.png",g.resPathConst.
GameImage,b.cake_pic))local d=a.proxy:getNeedCake()a.imageNeed:setVisible(d==a.index)a:refreshRed()end function refreshRed(a)
a.red:setVisible(a.proxy:getCanMakeNum(a.db["id"])>0)end _B(_M,"dispose",1746)end)_R(
"game/modules/actNineYears/cake/ActNineYearsCakeExchangeCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ActNineYearsCakeProxy=_RM"actNineYears.cake.ActNineYearsCakeProxy"_B(_M,"ctor",2404)function initUI(a)a.panel=g.baseJsonUI:
new("UI_activity_9years_cake_exchange_cell")a:addChild(a.panel)a.Image_before=a.panel:getUIByName("Image_before")a.
Image_after=a.panel:getUIByName("Image_after")a.Button_battle=a.panel:getUIByName("Button_battle")a.Label_limit=a.panel:
getUIByName("Label_limit")a.Label_get=a.panel:getUIByName("Label_get")g.util.addLabelStroke(a.Label_get,ccc3(0xa2,0x2e,0x1d))
a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end function setData(a,b,c)super.
setData(a,b,c)a:removeIcon()a:addIcon(b)a.data=b a.index=c a.curNum=g.mainData.actNineYearsData.cake_exchange_info[c]or 0 a.
Label_limit:setText(string.format("%s/%s",a.curNum,b["exchange_num"]))a:setBtnState()end function setBtnState(a)if a.curNum<a
.data["exchange_num"]then a.Button_battle:setTouchEnabled(true)g.util:shader(a.Button_battle,0)else a.Button_battle:
setTouchEnabled(false)g.util:shader(a.Button_battle,1)end end function createTabEvent(a)local b={}b["Button_battle"]=function
()local b=a.data["exchange_num"]-a.curNum local c=a.data["exchange_currency"][1]local d=a.data["exchange_item"][1]local e=g.
mainData.bagData:getNumByTempId(c[2])local f=math.floor(e/c[3])if f<=0 then g.alertSuspend:showAlert(lang("translate_3040"))
return end local h=math.min(b,f)g.moduleManager.open(g.panelNameConst.batchBuyPanel2,{id=a.index,rewardData=d,maxNum=h,title=
lang("translate_1232"),tips=string.format(lang("translate_4472"),c[3],g.itemFactory:getRecord(c[2]).name,d[3],g.itemFactory:
getRecord(d[2]).name),sureCb=function(b)a.proxy:cakeExchange(b.id,b.num)end})end return b end function createTabSound(a)local
b={}b["Button_battle"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function addIcon(a,b)a._icon_currency=g.
priceIconFactory:createIconByTable(b["exchange_currency"][1],g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,
false,true)a.Image_before:addChild(a._icon_currency)a._icon_currency.lblIconNum:setText("/"..b["exchange_currency"][1][3])
local c=g.mainData.bagData:getNumByTempId(b["exchange_currency"][1][2])local d=Label:create()d:setFontSize(20)d:setText(c)d:
setAnchorPoint(ccp(1,0))if c<b["exchange_currency"][1][3]then d:setColor(ccc3(0xff,0,0))else d:setColor(ccc3(255,255,255))end
g.util.addLabelStroke(d,ccc3(0,0,0))a._icon_currency:addChild(d)local e=ccp(a._icon_currency.lblIconNum:getPosition())local f
=ccp(e.x-a._icon_currency.lblIconNum:getContentSize().width+3,e.y-0.5)d:setPosition(f)a._icon_currency:setAnchorPoint(ccp(0.5
,0.5))a._icon_item=g.priceIconFactory:createIconByTable(b["exchange_item"][1],g.priceTypeConst.TYPE_4,true,g.priceTypeConst.
TIPS_TYPE_CLICK,false,true)a.Image_after:addChild(a._icon_item)a._icon_item:setAnchorPoint(ccp(0.5,0.5))end function
removeIcon(a)if a._icon_currency then a._icon_currency:removeFromParentAndCleanup(true)a._icon_currency=nil end if a.
_icon_item then a._icon_item:removeFromParentAndCleanup(true)a._icon_item=nil end end end)_R(
"game/modules/actNineYears/cake/ActNineYearsCakeExchangePanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActNineYearsCakeExchangeCell=_RM
"actNineYears.cake.ActNineYearsCakeExchangeCell"function ctor(a,b)super.ctor(a,b)a:initUI()a:initData()a:setOutSideClose(true
)regNotification(g.noteConst.BAG_DATA_CHANGE,a.initData,a)end function initUI(a)a.panel=g.baseJsonUI:new(
"UI_activity_9years_cake_exchange")a:addWidget(a.panel)a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel
:getUIByName("ListView_show"),ActNineYearsCakeExchangeCell,102,8,1,520)end function initData(a)local b=g.databaseManager.
act9yearsCakeExchangeReader:getAllIds()local c={}for d,e in ipairs(b)do local f=g.databaseManager.act9yearsCakeExchangeReader
:getRowById(e)table.insert(c,f)end a._listView:resetData(c)end _B(_M,"dispose",3467)function getName(a)return g.
panelNameConst.actNineYearsCakeExchangePanel end end)_R("game/modules/actNineYears/cake/ActNineYearsCakeFastUsePanel",
function(...)module(...,_SU"BasePanel",_PS)ActNineYearsCakeProxy=_RM"actNineYears.cake.ActNineYearsCakeProxy"
ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"RewardCell=_RM"reward.cell.RewardItem2"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"function ctor(a,b)super.ctor(a,b)if not g.festivalManager:getDb(g.festivalConst.ACTIVITY_9YEARS)then a:abortCtor()return end a.proxy=ActNineYearsCakeProxy:
ins()a.useNum=1 a:initUI()a:initData()a:setOutSideClose(true)end function initUI(a)a.panel=g.baseJsonUI:new
"UI_activity_9years_cake_fastUse"a:addWidget(a.panel)a.Image_icon=a.panel:getUIByName"Image_icon"a.Label_item_name=a.panel:
getUIByName"Label_item_name"a.Label_item_des=a.panel:getUIByName"Label_item_des"a.ListView_item=a.panel:getUIByName
"ListView_item"a.Label_num=a.panel:getUIByName"Label_num"a.Label_item_num=a.panel:getUIByName"Label_item_num"g.util.
addLabelStroke(a.Label_item_num,ccc3(0,0,0))a.Label_make=a.panel:getUIByName"Label_make"g.util.addLabelStroke(a.Label_make,
ccc3(0xa2,0x2e,0x1d))a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:getUIByName"ListView_item",nil,70
,10,1,70)a._listView:regCellCreater(function()local b=a._listView:getCellByCellTypeFromPool"RewardCell"if b~=nil then return
b end b=RewardCell:new(3)b:setCellType"RewardCell"return b end,a)a._resourcesUI=ResourcesFreeCombineUI:new()a.panel:addChild(
a._resourcesUI)a._resourcesUI:setZOrder(50)a.maxNum=g.mainData.bagData:getNumByTempId(19220)a.Label_item_num:setText(a.maxNum
)if a.maxNum==0 then a.maxNum=1 elseif a.maxNum>100 then a.maxNum=100 end a.panel:addEvent(a:_creatEventTb())a.panel:
addTouchBeginSoundMap(a:createTabSound())end function initData(a)local b=g.festivalManager:getDb(g.festivalConst.
ACTIVITY_9YEARS):getRowById(1)a._listView:resetData(b.cake_drop_show)local c={4,b.cake_itemId,1}a._icon=g.priceIconFactory:
createIconByTable(c,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a.Image_icon:addChild(a._icon)
local d=a._icon.itemInfo.dbItem a.Label_item_name:setText(d.name)local e=d.quality or 1 a.Label_item_name:setColor(ccc3(g.
qualityColourConst.getColourByQualityId(e)))a.Label_item_des:setText(d.des)a._resourcesUI:regInfo({c},nil,false)a.useNum=a.
maxNum a:setUseNum(a.useNum)end function _creatEventTb(a)local b={}b.Button_make=function()a:useItem()end b.Button_max=
function()a.useNum=a.maxNum a:setUseNum(a.useNum)end b.Button_min=function()a.useNum=1 a:setUseNum(a.useNum)end b.
Button_reduce=function()a.useNum=a.useNum-1 if a.useNum==0 then a.useNum=1 end a:setUseNum(a.useNum)end b.Button_add=function
()a.useNum=a.useNum+1 if a.useNum>a.maxNum then a.useNum=a.maxNum end a:setUseNum(a.useNum)end return b end function
createTabSound(a)local b={}b.Button_make=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_max=g.soundConst.SOUND_UI_NORMAL_CLICK b
.Button_min=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_reduce=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_add=g.soundConst.
SOUND_UI_NORMAL_CLICK return b end function setUseNum(a,b)a.Label_num:setText(b)end function useItem(a)local b=g.mainData.
bagData:getNumByTempId(19220)if b<a.useNum then g.alertSuspend:showAlert(lang"arm_advance_less_items")return end a.proxy:
openCakeBag(a.useNum)a:close()end function getName(a)return g.panelNameConst.actNineYearsCakeFastUsePanel end function
dispose(a)a._listView:dispose()if a._icon then a._icon:removeFromParentAndCleanup(true)a._icon=nil end a.proxy=nil super.
dispose(a)end end)_R("game/modules/actNineYears/cake/ActNineYearsCakeMakePanel",function(...)module(...,_SU"BasePanel",_PS)
ActNineYearsCakeProxy=_RM"actNineYears.cake.ActNineYearsCakeProxy"ListViewWithBaseCellAdapter=require
"ui.ListViewWithBaseCellAdapter"RewardCell=_RM"reward.cell.RewardItem2"function ctor(a,b,c)super.ctor(a,b) if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.proxy=
ActNineYearsCakeProxy:ins()a.data=c local d=a.proxy:getNeedCake()a.isNeed=d==a.data.id a:initUI()a:initData()a:
setOutSideClose(true)end function initUI(a)a.panel=g.baseJsonUI:new"UI_activity_9years_cake_make"a:addWidget(a.panel)a.
Image_cake=a.panel:getUIByName"Image_cake"a.Label_cake_name=a.panel:getUIByName"Label_cake_name"a.Label_make=a.panel:
getUIByName"Label_make"a.Label_num=a.panel:getUIByName"Label_num"a.Panel_twoReward=a.panel:getUIByName"Panel_twoReward"a.
Panel_oneReward=a.panel:getUIByName"Panel_oneReward"a.Label_make=a.panel:getUIByName"Label_make"g.util.addLabelStroke(a.
Label_make,ccc3(0xa2,0x2e,0x1d))a.button_make=a.panel:getUIByName"Button_make"g.util:shader(a.button_make,a.proxy:
getCanMakeNum(a.data.id)>0 and 0 or 1,true)a.button_make:setTouchEnabled(a.proxy:getCanMakeNum(a.data.id)>0)a._listRewardView
=ListViewWithBaseCellAdapter:new()a._listRewardView:regUI(a.panel:getUIByName"ListView_reward",nil,70,0,1,70)a.
_listExtraRewardView=ListViewWithBaseCellAdapter:new()a._listExtraRewardView:regUI(a.panel:getUIByName"ListView_extraReward",
nil,70,0,1,70)a._listCakeRewardView=ListViewWithBaseCellAdapter:new()a._listCakeRewardView:regUI(a.panel:getUIByName
"ListView_cakeReward",nil,70,0,1,70)a._listMaterialView=ListViewWithBaseCellAdapter:new()a._listMaterialView:regUI(a.panel:
getUIByName"ListView_material",nil,70,0,1,70)a._listRewardView:regCellCreater(function()local b=a._listRewardView:
getCellByCellTypeFromPool"RewardCell"if b~=nil then return b end b=RewardCell:new(3)b:setCellType"RewardCell"return b end,a)a
._listExtraRewardView:regCellCreater(function()local b=a._listExtraRewardView:getCellByCellTypeFromPool"RewardCell"if b~=nil
then return b end b=RewardCell:new(3)b:setCellType"RewardCell"return b end,a)a._listCakeRewardView:regCellCreater(function()
local b=a._listCakeRewardView:getCellByCellTypeFromPool"RewardCell"if b~=nil then return b end b=RewardCell:new(3)b:
setCellType"RewardCell"return b end,a)a._listMaterialView:regCellCreater(function()local b=a._listMaterialView:
getCellByCellTypeFromPool"RewardCell"if b~=nil then return b end b=RewardCell:new(3)b:setCellType"RewardCell"return b end,a)a
.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())g.util.addLabelStroke(a.Label_make,ccc3(
0xa2,0x2e,0x1d))end function initData(a)a.Label_cake_name:setText(a.data.cake_name)a.makeNum=a.proxy:getCanMakeNum(a.data.id)
a.makeNum=a.makeNum a:setMakeNum(a.makeNum)a.Image_cake:loadTexture(string.format("%s/%s.png",g.resPathConst.GameImage,a.data
.cake_pic))a._listRewardView:resetData(a.data.make_reward)a._listExtraRewardView:resetData(a.data.extra_reward)a.
_listCakeRewardView:resetData(a.data.make_reward)a._listMaterialView:resetData(a.data.cake_material)a.Panel_oneReward:
setVisible(not a.isNeed)a.Panel_twoReward:setVisible(a.isNeed)for b=1,#a.data.extra_reward do local c=a._listExtraRewardView:
getCellByIndex(b)local d=ImageView:create()d:setAnchorPoint(ccp(0,0))d:setPosition(ccp(1,47))d:loadTexture
"jsonUI/publicSource/icon/public_icon_biaoqian.png"d:setScale(1)c._icon:addChild(d)end end function setMakeNum(a,b)a.
Label_num:setText(b)end function createTabEvent(a)local b={}b.Button_make=function()a.proxy:makeCake(a.data.id,a.makeNum)a:
close()end b.Button_min=function()if a.proxy:getCanMakeNum(a.data.id)<=0 then return end a.makeNum=1 a:setMakeNum(a.makeNum)
end b.Button_max=function()a.makeNum=a.proxy:getCanMakeNum(a.data.id)a:setMakeNum(a.makeNum)end b.Button_reduce=function()if
a.proxy:getCanMakeNum(a.data.id)<=0 then return end a.makeNum=a.makeNum-1 if a.makeNum<1 then a.makeNum=1 end a:setMakeNum(a.
makeNum)end b.Button_add=function()a.makeNum=a.makeNum+1 local b=a.proxy:getCanMakeNum(a.data.id)if a.makeNum>b then a.
makeNum=b end a:setMakeNum(a.makeNum)end return b end function createTabSound(a)local b={}b.Button_make=g.soundConst.
SOUND_UI_NORMAL_CLICK b.Button_min=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_max=g.soundConst.SOUND_UI_NORMAL_CLICK b.
Button_reduce=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_add=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function
dispose(a)if a._icon then a._icon:removeFromParentAndCleanup(true)a._icon=nil end a.proxy=nil a._listRewardView:dispose()a.
_listExtraRewardView:dispose()a._listCakeRewardView:dispose()a._listMaterialView:dispose()super.dispose(a)end function
getName(a)return g.panelNameConst.actNineYearsCakeMakePanel end end)_R("game/modules/actNineYears/cake/ActNineYearsCakeProxy"
,function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951)function ctor(a)super.ctor(a)a:getDbRewardData1()a:
getDbRewardData2()a:initCakeReaderData()a.legionCakePoints=100 a.personalCakePoints=100 end function initCakeReaderData(a)
local b=g.databaseManager.act9yearsCakeReader:getAllIds()a.cakeDBData={}a.needCakes={}for c,d in ipairs(b)do local e=g.
databaseManager.act9yearsCakeReader:getRowById(d)table.insert(a.cakeDBData,e)for f,h in ipairs(e["material_reward"])do a.
needCakes[h]=e["id"]end end end function getNeedCakeIdByDayNum(a,b)return a.needCakes[b]end function getNeedCake(a)local b=g.
mainData.actNineYearsData.act_day return a.needCakes[b]end function getDbRewardData1(a)a.rewardShowDatas1={}local b=g.
databaseManager.act9yearsCakeRewardReader:getIdsByConditionStr(string.format('reward_type == "%d"',1))for c,d in ipairs(b)do
a.rewardShowDatas1[c]=g.databaseManager.act9yearsCakeRewardReader:getRowById(d)end return a.rewardShowDatas1 end function
getDbRewardData2(a)a.rewardShowDatas2={}local b=g.databaseManager.act9yearsCakeRewardReader:getIdsByConditionStr(string.
format('reward_type == "%d"',2))for c,d in ipairs(b)do a.rewardShowDatas2[c]=g.databaseManager.act9yearsCakeRewardReader:
getRowById(d)end return a.rewardShowDatas2 end function getActDay(a)local b=g.timeManager:getServerTime()local c=g.
festivalManager:getDb(g.festivalConst.ACTIVITY_9YEARS)local d=c.endTime-c:getRowById(1).exchange_days end function
getCanMakeNum(a,b)local c=g.databaseManager.act9yearsCakeReader:getRowById(b)local d=c.cake_material local e=100 for f,h in
ipairs(d)do local i=g.mainData.bagData:getNumByTempId(h[2])local j=math.floor(i/h[3])if j<e then e=j end end return e end
function makeCake(a,b,c)if c<=0 then return end g.network:sendMsg(g.netConst.CS_ACTIVITY_9YEARS_MAKECAKE,function(d)if d~=
"ok"then g.alertSuspend:showAlert(d)return end local e=g.databaseManager.act9yearsCakeReader:getRowById(b)local f={}for h,i
in ipairs(e.make_reward)do table.insert(f,clone(i))end if b==a:getNeedCake()then local j=e.extra_reward for k,l in ipairs(j)
do local m=false for n,o in ipairs(f)do if l[1]==o[1]and l[2]==o[2]then o[3]=o[3]+l[3]m=true break end end if not m then
table.insert(f,clone(l))end end end for p,q in ipairs(f)do q[3]=q[3]*c end if g.mainData.actNineYearsData:activityLastDay()
then for r,s in ipairs(f)do if s[1]==g.priceTypeConst.NINE_CAKE_COIN then table.remove(f,r)break end end end g.moduleManager.
open(g.panelNameConst.gainItemListInfoPanel,f)g.rewardManager:addRewardsByFixTb(f,false)end,{b,c})end function getRankList(a,
b)g.network:sendMsg(g.netConst.CS_ACTIVITY_9YEARS_GETRANKLIST,function(a)if b then b(a)end end,{})end function
getCakeScoreInfo(a,b)g.network:sendMsg(g.netConst.CS_ACTIVITY_9YEARS_GETCAKESCOREINFO,function(a)g.mainData.actNineYearsData.
personal_score=a.personal_score g.mainData.actNineYearsData.cross_guild_score=a.guild_score if b then b()end end,{})end
function cakeExchange(a,b,c,d)g.network:sendMsg(g.netConst.CS_ACTIVITY_9YEARS_CAKEEXCHANGE,function(a)if a~="ok"then g.
alertSuspend:showAlert(a)return end g.mainData.actNineYearsData.cake_exchange_info[b]=(g.mainData.actNineYearsData.
cake_exchange_info[b]or 0)+c local e=g.databaseManager.act9yearsCakeExchangeReader:getRowById(b)local f={}for h,i in ipairs(e
.exchange_item)do table.insert(f,{i[1],i[2],i[3]*c})end g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,f)if d
then d()end end,{b,c})end function recvTargetReward(a,b)g.network:sendMsg(g.netConst.CS_ACTIVITY_9YEARS_RECVTARGETREWARD,
function(a)if a=="have no score to guild"then g.alertSuspend:showAlert(lang("translate_4473"))return elseif type(a)=="string"
then g.alertSuspend:showAlert(a)return end local c={}for d,e in pairs(a)do g.mainData.actNineYearsData.target_reward[e]=true
local f=g.databaseManager.act9yearsCakeTargetRewardReader:getRowById(e).reward for h,i in ipairs(f)do local j=false for k,l
in ipairs(c)do if i[1]==l[1]and i[2]==l[2]then l[3]=l[3]+i[3]j=true break end end if not j then table.insert(c,i)end end end
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)if b then b()end end,{})end function openCakeBag(a,b,c)g.
network:sendMsg(g.netConst.CS_ACTIVITY_9YEARS_OPENCAKEBAG,function(a)local b=g.util:parseDropsToTable(a)g.moduleManager.open(
g.panelNameConst.gainItemListInfoPanel,b)if c then c()end end,{b})end function getTargetRewardRed(a)if g.mainData.
actNineYearsData:activityLastDay()then return false end local b=g.databaseManager.act9yearsCakeTargetRewardReader:getAllIds()
local c={}local d=g.mainData.actNineYearsData.personal_score local e=g.mainData.actNineYearsData.cross_guild_score for f,h in
ipairs(b)do local i=g.databaseManager.act9yearsCakeTargetRewardReader:getRowById(h)if d>=i.person and e>=i.clan and not g.
mainData.actNineYearsData.target_reward[h]then return true end end return false end function getAllRed(a)if g.mainData.
bagData:getNumByTempId(19220)>0 then return true end if a:getTargetRewardRed()then return true end local b=g.databaseManager.
act9yearsCakeReader:getAllIds()for c,d in ipairs(b)do if a:getCanMakeNum(d)>0 then return true end end return false end end
)_R("game/modules/actNineYears/cake/ActNineYearsCakeRankCell",function(...)module(...,_SU"BaseListViewCell",_PS)HeadIcon=_RU
"headIcon.headIcon"_B(_M,"ctor",1018)function initUI(a)a.panel=g.baseJsonUI:new("UI_activity_9years_cake_rank_cell")a:
addChild(a.panel)a.Image_Rank1=a.panel:getUIByName("Image_Rank1")a.Image_Rank2=a.panel:getUIByName("Image_Rank2")a.
Image_Rank3=a.panel:getUIByName("Image_Rank3")a.Label_RankOther=a.panel:getUIByName("Label_RankOther")a.Panel_head=a.panel:
getUIByName("Panel_head")a.Label_des=a.panel:getUIByName("Label_des")a.Label_player_name=a.panel:getUIByName(
"Label_player_name")a.Label_integral=a.panel:getUIByName("Label_integral")a.Label_name_clan=a.panel:getUIByName(
"Label_name_clan")a.Panel_click=a.panel:getUIByName("Panel_click")a.panel:addEvent({Panel_click=function()a:onHead()end})a.
panel:addTouchBeginSoundMap({Panel_click=g.soundConst.SOUND_UI_NORMAL_CLICK})a.guildIcon=ImageView:create()a.Panel_head:
addChild(a.guildIcon)a.headIcon=HeadIcon:new()a.Panel_head:addChild(a.headIcon)end function setData(a,b,c)a.data=b a:
setRankNum(b.rank)a.Label_integral:setText(b.score or b.personal_score)a.Label_player_name:setText(b.name and string.format(
"%s.s%s",b.name,b.server_id%10000)or b.cross_guild_name)a.Label_name_clan:setText(b.guild_name or"")a.Panel_click:
setTouchEnabled(false)if b.cross_guild_icon and b.cross_guild_icon>0 then a.headIcon:setVisible(false)a.guildIcon:setVisible(
true)a.Label_des:setText(lang("ui_4999"))local d=g.databaseManager.clanIconReader:getRowById(b.cross_guild_icon)a.guildIcon:
loadTexture(string.format("%s%s",g.resPathConst.GameImage,d.pic))else a.guildIcon:setVisible(false)a.Label_des:setText(lang(
"ui_4999"))if b.utid then a.Label_des:setText(lang("ui_4998"))a.headIcon:setVisible(true)local e={}e.utid=b.utid e.size=88 e.
quality=g.databaseManager.heroReader:getRowById(b.utid).init_quality e.fashionId=b.dress_id a.headIcon:setData(e)a.
Panel_click:setTouchEnabled(true)end end end function setRankNum(a,b)a.Image_Rank1:setVisible(false)a.Image_Rank2:setVisible(
false)a.Image_Rank3:setVisible(false)a.Label_RankOther:setVisible(false)if b<4 then a["Image_Rank"..b]:setVisible(true)else a
.Label_RankOther:setVisible(true)a.Label_RankOther:setText(b)end end function onHead(a)local b=clone(a.data)if b.server_id==g
.mainData.userdata.server_id and b.pid==g.mainData.userdata.pid then return end b.uname=b.name g.moduleManager.open(g.
panelNameConst.crossServerFriendInfoPanel,b)end end)_R("game/modules/actNineYears/cake/ActNineYearsCakeRankPanel",function(
...)module(...,_SU"BasePanel",_PS)TabButtonList=_RU"TabButtonList"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"ActNineYearsCakeRankCell=_RM"actNineYears.cake.ActNineYearsCakeRankCell"HeadIcon=_RU
"headIcon.headIcon"function ctor(a,b)super.ctor(a,b)g.network:sendMsg(g.netConst.CS_ACTIVITY_9YEARS_GETRANKLIST,function(b)a:
initData(b)a:initUI()a:setOutSideClose(true)end,{})end function initData(a,b)a.myRank=b.personal_rank_list.own_rank a.
guildRank=b.guild_rank_list.own_rank a.myScore=b.personal_rank_list.score a.guildScore=b.guild_rank_list.score a.listData1=
toarray(b.personal_rank_list.rank_list)for c,d in ipairsByKey(a.listData1)do d.rank=c end a.listData2=toarray(b.
guild_rank_list.rank_list)for e,f in ipairsByKey(a.listData2)do f.rank=e end end function initUI(a)a.panel=g.baseJsonUI:new(
"UI_activity_9years_cake_rank")a:addWidget(a.panel)a.Button_reward=a.panel:getUIByName("Button_reward_0")a.Button_task=a.
panel:getUIByName("Button_task_0")a.panel1=a.panel:getUIByName("Panel_my")a.panel2=a.panel:getUIByName("Panel_clan")a.lbName1
=a.panel:getUIByName("Label_name")a.lbScore1=a.panel:getUIByName("Label_integral")a.lbName2=a.panel:getUIByName(
"Label_name_clan")a.lbName3=a.panel:getUIByName("Label_name_clan2")a.lbScore2=a.panel:getUIByName("Label_integral_clan")a.
lbDes2=a.panel:getUIByName("Label_des_clan")a.Label_rewardDes=a.panel:getUIByName("Label_rewardDes")g.util.addLabelStroke(a.
Label_rewardDes,ccc3(0xaa,0x6c,0x32))a.Label_taskDes=a.panel:getUIByName("Label_taskDes")g.util.addLabelStroke(a.
Label_taskDes,ccc3(0xaa,0x6c,0x32))a.Label_rank=a.panel:getUIByName("Label_rank")g.util.addLabelStroke(a.Label_rank,ccc3(0x95
,0x76,0x5f))g.util.addLabelStroke(a.lbName1,ccc3(0xbb,0x5b,0x36))g.util.addLabelStroke(a.lbName2,ccc3(0xbb,0x5b,0x36))g.util.
addLabelStroke(a.lbName3,ccc3(0xbb,0x5b,0x36))a.Panel_head=a.panel:getUIByName("Panel_head_pos")a.guildIcon=ImageView:create(
)a.Panel_head:addChild(a.guildIcon)a.guildIcon:setScale(0.6)a.guildIcon:setPositionY(7)a.headIcon=HeadIcon:new()a.Panel_head:
addChild(a.headIcon)a.headIcon:setPositionY(7)a.lbName1:setText(g.mainData.userdata.uname)a.lbScore1:setText(a.myScore)a.
lbName2:setText(g.mainData.legionCrossServerData:getGuildName()or lang("translate_4193"))a.lbName3:setText(g.mainData.
legionCrossServerData:getGuildName()or"")a.lbScore2:setText(a.guildScore)a.lbScore2:setVisible(g.mainData.
legionCrossServerData:getGuildName()~=nil)a.lbDes2:setVisible(g.mainData.legionCrossServerData:getGuildName()~=nil)local b={}
b.utid=g.mainData.userdata.utid b.size=80 b.quality=g.databaseManager.heroReader:getRowById(b.utid).init_quality b.fashionId=
g.mainData.userdata.dress_id a.headIcon:setData(b)if g.mainData.legionCrossServerData:getGuildIconId()then local c=g.
databaseManager.clanIconReader:getRowById(g.mainData.legionCrossServerData:getGuildIconId())a.guildIcon:loadTexture(string.
format("%s%s",g.resPathConst.GameImage,c.pic))end a.lbRank=a.panel:getUIByName("Label_rank")a.panelRank=a.panel:getUIByName(
"Panel_Rank")for d=1,3 do a["imgRank"..d]=a.panel:getUIByName("Image_Rank"..d)end a._listView=ListViewWithBaseCellAdapter:
new()a._listView:regUI(a.panel:getUIByName("ListView_show"),ActNineYearsCakeRankCell,82,10,1,500)a.tabButtons=TabButtonList:
new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,
0x20))local e={}e[a.Button_reward]=function()a:tabsHandler(1)end e[a.Button_task]=function()a:tabsHandler(2)end local f={}f[a
.Button_reward]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON f[a.Button_task]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON a.tabButtons:
setTouchBeginSoundMap(f)a:tabsHandler(1)a.tabButtons:setButtons(e)a.tabButtons:setDefaultSelect(a.Button_reward)g.util.
addLabelStroke(a.lbRank,ccc3(0x95,0x76,0x5f))g.util.addLabelStroke(a.lbName2,ccc3(0xbb,0x5b,0x36))end function tabsHandler(a,
b)a.panel1:setVisible(b==1)a.panel2:setVisible(b==2)local c=b==1 and a.myRank or a.guildRank a.lbRank:setVisible(true)a.
panelRank:setVisible(false)if c<=0 then a.lbRank:setText(lang("armRecuit_9"))elseif c<4 then a.lbRank:setVisible(false)a.
panelRank:setVisible(true)for d=1,3 do a["imgRank"..d]:setVisible(d==c)end else a.lbRank:setText(c)end a.headIcon:setVisible(
b==1)a.guildIcon:setVisible(g.mainData.legionCrossServerData:getGuildName()and b==2)a._listView:resetData(a["listData"..b])
end function getName(a)return g.panelNameConst.actNineYearsCakeRankPanel end end)_R(
"game/modules/actNineYears/cake/ActNineYearsCakeRewardPreviewCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"RewardCell=_RM"reward.cell.RewardItem2"_B(_M,"ctor",1018)function
initUI(a)a.panel=g.baseJsonUI:new("UI_activity_9years_cake_rewardPreview_cell")a:addChild(a.panel)a.Image_Rank1=a.panel:
getUIByName("Image_Rank1")a.Image_Rank2=a.panel:getUIByName("Image_Rank2")a.Image_Rank3=a.panel:getUIByName("Image_Rank3")a.
Label_RankOther=a.panel:getUIByName("Label_RankOther")a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:
getUIByName("ListView_reward"),nil,60,10,1,60)a._listView:regCellCreater(function()local b=a._listView:
getCellByCellTypeFromPool("RewardCell")if b~=nil then return b end b=RewardCell:new(2)b:setCellType("RewardCell")return b end
,a)end function setData(a,b,c)a._listView:resetData(b.reward)a:setRankNum(b)end function setRankNum(a,b)a.Image_Rank1:
setVisible(false)a.Image_Rank2:setVisible(false)a.Image_Rank3:setVisible(false)a.Label_RankOther:setVisible(false)local c=
tonumber(b["rankShow"])if c and c<4 then a["Image_Rank"..c]:setVisible(true)else a.Label_RankOther:setText(b["rankShow"])a.
Label_RankOther:setVisible(true)end end end)_R("game/modules/actNineYears/cake/ActNineYearsCakeRewardPreviewPanel",function(
...)module(...,_SU"BasePanel",_PS)TabButtonList=_RU"TabButtonList"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"ActNineYearsCakeProxy=_RM"actNineYears.cake.ActNineYearsCakeProxy"
ActNineYearsCakeRewardPreviewCell=_RM"actNineYears.cake.ActNineYearsCakeRewardPreviewCell"function ctor(a,b)super.ctor(a,b)a.
proxy=ActNineYearsCakeProxy:ins()a:initUI()a:initData()a:setOutSideClose(true)end function initUI(a)a.panel=g.baseJsonUI:new(
"UI_activity_9years_cake_rewardPreview")a:addWidget(a.panel)a.Button_reward=a.panel:getUIByName("Button_reward_0")a.
Button_task=a.panel:getUIByName("Button_task_0")a.Label_rewardDes=a.panel:getUIByName("Label_rewardDes")g.util.
addLabelStroke(a.Label_rewardDes,ccc3(0xaa,0x6c,0x32))a.Label_taskDes=a.panel:getUIByName("Label_taskDes")g.util.
addLabelStroke(a.Label_taskDes,ccc3(0xaa,0x6c,0x32))a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:
getUIByName("ListView_show"),ActNineYearsCakeRewardPreviewCell,82,10,1,500)a.tabButtons=TabButtonList:new()a.tabButtons:
setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))local b={}b[
a.Button_reward]=function()a:tabsHandler(1)end b[a.Button_task]=function()a:tabsHandler(2)end local c={}c[a.Button_reward]=g.
soundConst.SOUND_UI_NORMAL_TABBUTTON c[a.Button_task]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON a.tabButtons:
setTouchBeginSoundMap(c)a:tabsHandler(1)a.tabButtons:setButtons(b)a.tabButtons:setDefaultSelect(a.Button_reward)a.panel:
addEvent({Button_shuoming=function()g.moduleManager.open(g.panelNameConst.introductionPanel,155)end})a.panel:
addTouchBeginSoundMap({Button_shuoming=g.soundConst.SOUND_UI_NORMAL_CLICK})end _B(_M,"initData",2)function tabsHandler(a,b)a.
_listView:resetData(a.proxy["rewardShowDatas"..b])end function getName(a)return g.panelNameConst.
actNineYearsCakeRewardPreviewPanel end _B(_M,"dispose",965)end)_R(
"game/modules/actNineYears/cake/ActNineYearsCakeTargetRewardCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActNineYearsCakeProxy=_RM
"actNineYears.cake.ActNineYearsCakeProxy"RewardCell=_RM"reward.cell.RewardItem2"_B(_M,"ctor",2404)function initUI(a)a.panel=g
.baseJsonUI:new("UI_activity_9years_cake_targetReward_cell")a:addChild(a.panel)a.Label_clanIntegral=a.panel:getUIByName(
"Label_clanIntegral")g.util.addLabelStroke(a.Label_clanIntegral,ccc3(0xd7,0xa3,0x3d))a.Image_received=a.panel:getUIByName(
"Image_received")a.Image_unfinished=a.panel:getUIByName("Image_unfinished")a.Button_make_1=a.panel:getUIByName(
"Button_make_1")a.Image_light=a.panel:getUIByName("Image_light")a.Label_personIntergral=a.panel:getUIByName(
"Label_personIntergral")a.panel:addEvent({Button_make_1=function()a:recvReward()end})a.panel:addTouchBeginSoundMap({
Button_make_1=g.soundConst.SOUND_UI_NORMAL_CLICK})a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:
getUIByName("ListView_reward"),nil,70,10,1,70)a._listView:regCellCreater(function()local b=a._listView:
getCellByCellTypeFromPool("RewardCell")if b~=nil then return b end b=RewardCell:new(3)b:setCellType("RewardCell")return b end
,a)end function setData(a,b,c)super.setData(a,b,c)a.data=b a.index=b.id a.Label_clanIntegral:setText(b.clan)a.
Label_personIntergral:setText(string.format("%s/%s",g.mainData.actNineYearsData.personal_score,b.person))a._listView:
resetData(b.reward)a.isGetReward=g.mainData.actNineYearsData.target_reward[a.index]a:setButtonState(b)end function
recvReward(a)a.proxy:recvTargetReward()end function refreshButton(a)a.isGetReward=g.mainData.actNineYearsData.target_reward[a
.index]a:setButtonState(a.data)end function setButtonState(a,b)a.Image_light:setVisible(g.mainData.actNineYearsData.
cross_guild_score>=b.clan)a.Image_unfinished:setVisible(false)a.Image_received:setVisible(false)a.Button_make_1:setVisible(
false)if a.isGetReward then a.Image_received:setVisible(true)elseif g.mainData.actNineYearsData.personal_score>=b.person and
g.mainData.actNineYearsData.cross_guild_score>=b.clan then a.Button_make_1:setVisible(true)else a.Image_unfinished:
setVisible(true)end end _B(_M,"dispose",224)end)_R("game/modules/actNineYears/cake/ActNineYearsCakeTargetRewardPanel",
function(...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActNineYearsCakeProxy=
_RM"actNineYears.cake.ActNineYearsCakeProxy"ActNineYearsCakeTargetRewardCell=_RM
"actNineYears.cake.ActNineYearsCakeTargetRewardCell"function ctor(a,b)super.ctor(a,b)a.proxy=ActNineYearsCakeProxy:ins()a.
proxy:getCakeScoreInfo(function()a:initUI()a:initData()a:setOutSideClose(true)regNotification(g.noteConst.BAG_DATA_CHANGE,a.
initData,a)end)end function initUI(a)a.panel=g.baseJsonUI:new("UI_activity_9years_cake_targetReward")a:addWidget(a.panel)a.
Label_clanIntegral=a.panel:getUIByName("Label_clanIntegral")a.Label_des2_0=a.panel:getUIByName("Label_des2_0")a._listView=
ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:getUIByName("ListView_show"),ActNineYearsCakeTargetRewardCell,126,
0,1,521)end function initData(a)local b=g.databaseManager.act9yearsCakeTargetRewardReader:getAllIds()local c={}for d,e in
ipairs(b)do local f=g.databaseManager.act9yearsCakeTargetRewardReader:getRowById(e)table.insert(c,f)end a._listView:
resetData(c)a.Label_clanIntegral:setText(g.mainData.actNineYearsData.cross_guild_score)a.Label_des2_0:setText(g.mainData.
actNineYearsData.personal_score)end function getName(a)return g.panelNameConst.actNineYearsCakeTargetRewardPanel end _B(_M,
"dispose",3467)end)_R("game/modules/actNineYears/cake/ActNineYearsCaketem",function(...)module(...,_SU"BaseUI",_PS)
ActNineYearsCakeProxy=_RM"actNineYears.cake.ActNineYearsCakeProxy"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActNineYearsCakeCell=_RM"actNineYears.cake.ActNineYearsCakeCell"
function ctor(a)super.ctor(a)a.proxy=ActNineYearsCakeProxy:ins()a:initUI()a:initData()a:regNoter()end function regNoter(a
)regNotification(g.noteConst.BAG_DATA_CHANGE,a.refreshUI,a)end function initUI(a)a.panel=g.baseJsonUI:new(
"UI_activity_9years_cake")a:addChild(a.panel)a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:
getUIByName("ListView_cake"),ActNineYearsCakeCell,300,25,1,340)a._listView:regScorllViewEventCb(a.scrollHandler,a)a.useRed=a.
panel:getUIByName("Image_use_red")a.targetRewardRed=a.panel:getUIByName("Image_targetReward_red")a.Button_targetReward=a.
panel:getUIByName("Button_targetReward")a.Label_time=a.panel:getUIByName("Label_time")a.lb_time=a.panel:getUIByName(
"Label_activityTime")g.util.addLabelStroke(a.lb_time,ccc3(0x69,0x3f,0x09))a.image_jiantou=a.panel:getUIByName("Image_jiantou"
)g.uiEffectUtil:playBreathing(a.image_jiantou,0.8,1.2)a.image_jiantou:setVisible(true)a._timeAdapter=LessTimeLabelAdapter:
new()a._timeAdapter:regInfo(a.lb_time,a.timeChangeCallback,a,a.timeEndCallback,a)a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())g.util.addLabelStroke(a.lb_time,ccc3(0x69,0x3f,0x09))g.util.addLabelStroke(a.panel:
getUIByName("Label_activityTime"),ccc3(0x69,0x3f,0x09))end function scrollHandler(a)local b=a._listView:
getCurrentScrollPercent()a.image_jiantou:setVisible(b<60)end _B(_M,"timeChangeCallback",1610)function createTabEvent(a)local
b={}b["Button_shuoming"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,25)end b["Button_reward_preview"]=
function()g.moduleManager.open(g.panelNameConst.actNineYearsCakeRewardPreviewPanel)end b["Button_targetReward"]=function()g.
moduleManager.open(g.panelNameConst.actNineYearsCakeTargetRewardPanel)end b["Button_exchange"]=function()g.moduleManager.
open(g.panelNameConst.actNineYearsCakeExchangePanel)end b["Button_rank"]=function()g.moduleManager.open(g.panelNameConst.
actNineYearsCakeRankPanel)end b["Button_use"]=function()g.moduleManager.open(g.panelNameConst.actNineYearsCakeFastUsePanel)
end return b end function createTabSound(a)local b={}b["Button_shuoming"]=g.soundConst.SOUND_UI_NORMAL_CLICK b[
"Button_reward_preview"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_targetReward"]=g.soundConst.SOUND_UI_NORMAL_CLICK b[
"Button_exchange"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_rank"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_use"]=g.
soundConst.SOUND_UI_NORMAL_CLICK return b end function makeCakeByIndex(a,b)g.moduleManager.open(g.panelNameConst.
actNineYearsCakeMakePanel,a.dbDatas[b])end function initData(a)local b=g.timeManager:getServerTime()local c=g.festivalManager
:getDb(g.festivalConst.ACTIVITY_9YEARS)local d=c.endTime-c:getRowById(1).exchange_days a._timeAdapter:setLessTime(d-b)local e
=g.databaseManager.act9yearsCakeReader:getAllIds()a.dbDatas={}for f,h in ipairs(e)do local i=g.databaseManager.
act9yearsCakeReader:getRowById(h)table.insert(a.dbDatas,i)end a._listView:resetData(a.dbDatas)local j=a.proxy:getNeedCake()a:
refreshUI()end function refreshUI(a)a.useRed:setVisible(g.mainData.bagData:getNumByTempId(19220)>0)a.targetRewardRed:
setVisible(a.proxy:getTargetRewardRed())sendNotification(g.noteConst.NOTE_NINE_YERAS_RED_POINT_REFRESH,g.actNineYearsConst.
ACTIVITY_NINE_CAKE)if g.mainData.actNineYearsData:activityLastDay()then a.Button_targetReward:setVisible(false)a.
targetRewardRed:setVisible(false)a.Label_time:setText(lang("dzj_str_27"))local b=g.timeManager:getServerTime()local c=g.
festivalManager:getDb(g.festivalConst.ACTIVITY_9YEARS)local d=c.endTime a._timeAdapter:setLessTime(d-b)end end _B(_M,
"unregNoter",841)function dispose(a)a._timeAdapter:dispose()a._listView:dispose()a._listView=nil a:unregNoter()super.dispose(
a)end _B(_M,"createInstance",239)end)_R("game/modules/actNineYears/exchange/ActNineYearsExchangeBuyPanel",function(...
)module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)ActNineYearsExchangeProxy=_RM
"actNineYears.exchange.ActNineYearsExchangeProxy"function ctor(a,b,c)super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.proxy=ActNineYearsExchangeProxy:ins()
a.exchange_info=g.mainData.actNineYearsData.exchange_info a:initLayout()a.buyNum=1 a.id=c.id a.iteminfo=c.item a.
exchange_type=c.type a.currency=c.currency a.maxNum=c.maxNum a.limitBuy=c.limitBuy a:setBuyInfo(a.iteminfo)end function
setBuyInfo(a,b)a._data=b a.icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true)a.image_icon:addChild(a.
icon)local c=g.priceIconFactory:getPriceQualityByTypeAndID(b[1],b[2])or 1 a.label_name:setColor(ccc3(g.qualityColourConst.
getColourByQualityId(c)))a.label_name:setText(g.priceIconFactory:getPriceNameByTypeAndID(b[1],b[2]))a.label_ownNum:setText(g.
mainData.bagData:getNumByTempId(b[2]))a.label_today:setVisible(false)a.label_cost:setVisible(false)a.label_costNum1:
setVisible(false)a.img_smallIcon1:setVisible(false)local d="gameImage/priceIcon/qingdianbi_6.png"if a.exchange_type==2 then d
="gameImage/priceIcon/qingdianquan_6.png"end a.img_smallIcon2:loadTexture(d)a:setPriceStatus(1)end function createTabEvent(a)
local b={}b["Button_add"]=function()a:addOne()end b["Button_reduce"]=function()a:reduceOne()end b["Button_confirm"]=function(
)a:shopBuy()end b["Button_cancel"]=function()a:close()end b["Button_add10"]=function(...)a:addTen()end b["Button_reduce10"]=
function(...)a:reduceTen()end b["Button_min"]=function(...)a:min()end b["Button_max"]=function(...)a:max()end return b end
function createTabSound(a)local b={}b["Button_add"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN b["Button_reduce"]=g.soundConst.
SOUND_BAG_OPEN_GRID_BTN b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_cancel"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_add10"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN b["Button_reduce10"]=g.soundConst.
SOUND_BAG_OPEN_GRID_BTN b["Button_min"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN b["Button_max"]=g.soundConst.
SOUND_BAG_OPEN_GRID_BTN return b end function setPriceStatus(a,b)if b<1 then b=1 end if b>a.maxNum then b=a.maxNum end if a.
limitBuy<b then b=a.limitBuy end a.label_num:setText(b)a.label_costNum2:setText(a.currency*b)a.buyNum=b end function addOne(a
)a.buyNum=a.buyNum+1 a:setPriceStatus(a.buyNum)end function reduceOne(a)a.buyNum=a.buyNum-1 a:setPriceStatus(a.buyNum)end
function addTen(a)a.buyNum=a.buyNum+10 a:setPriceStatus(a.buyNum)end function reduceTen(a)a.buyNum=a.buyNum-10 a:
setPriceStatus(a.buyNum)end function min(a)a.buyNum=1 a:setPriceStatus(a.buyNum)end function max(a)a.buyNum=a.maxNum a:
setPriceStatus(a.buyNum)end function shopBuy(a)local b=function()if a["exchange_type"]==2 then g.mainData.actNineYearsData.
year_ticket=g.mainData.actNineYearsData.year_ticket-a.currency*a.buyNum else g.mainData.actNineYearsData.year_coin=g.mainData
.actNineYearsData.year_coin-a.currency*a.buyNum end local b={}b={}b[1]=a.iteminfo[1]b[2]=a.iteminfo[2]b[3]=a.iteminfo[3]*a.
buyNum g.rewardManager:addRewardsByFixTb({b},false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{b},true)if a.
exchange_info[tostring(a.id)]then a.exchange_info[tostring(a.id)]=a.exchange_info[tostring(a.id)]+a.buyNum else a.
exchange_info[tostring(a.id)]=a.buyNum end sendNotification(g.noteConst.NOTE_NINE_YERAS_ITEM_REFRESH)sendNotification(g.
noteConst.NOTE_NINE_YERAS_RED_POINT_REFRESH,g.actNineYearsConst.ACTIVITY_NINE_EXCHANGE)a:close()end a.proxy:exchangeShop(a.id
,a.buyNum,b)end _B(_M,"dispose",965)function getName(a)return g.panelNameConst.actNineYearsExchangeBuyPanel end end)_R(
"game/modules/actNineYears/exchange/ActNineYearsExchangeCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ActNineYearsExchangeProxy=_RM"actNineYears.exchange.ActNineYearsExchangeProxy"function ctor(a)super.ctor(a)a.proxy=
ActNineYearsExchangeProxy:ins()a:initLayout()end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_9years_exchange_cell")a:addChild(a.panel)a.Label_itemName=a.panel:getUIByName("Label_itemName")a.Label_itemLimit
=a.panel:getUIByName("Label_itemLimit")a.Image_exchangeIcon=a.panel:getUIByName("Image_exchangeIcon")a.Image_itemIcon=a.panel
:getUIByName("Image_itemIcon")a.Button_exchange=a.panel:getUIByName("Button_exchange")a.Label_num=a.panel:getUIByName(
"Label_num")g.util.addLabelStroke(a.Label_num,ccc3(0x94,0x47,0x1b))g.util.addLabelStroke(a.Label_itemName,ccc3(0x94,0x47,0x1b
))g.util.addLabelStroke(a.Label_itemLimit,ccc3(0xad,0x2f,0x12))a.panel:addEvent(a:_creatEventTb())a.panel:
addTouchBeginSoundMap(a:createTabSound())end function setData(a,b,c)super.setData(a,b,c)a.exchangeItem=b["exchange_item"][1]a
.exchangeCurrency=b["exchange_currency"][1]a.Label_num:setText(a.exchangeCurrency[3])a.Label_itemName:setText(g.
priceIconFactory:getPriceNameByTypeAndID(a.exchangeItem[1],a.exchangeItem[2]))local d=g.priceIconFactory:
getPriceQualityByTypeAndID(a.exchangeItem[1],a.exchangeItem[2])or 1 a.Label_itemName:setColor(ccc3(g.qualityColourConst.
getColourByQualityId(d)))a.exchange_info=g.mainData.actNineYearsData.exchange_info a.curNum=a.exchange_info[tostring(b.id)]or
0 a.Label_itemLimit:setText(string.format("%s/%s",a.curNum,b["exchange_num"]))if a._itemIcon then a._itemIcon:
removeFromParentAndCleanup(true)a._itemIcon=nil end a._itemIcon=g.priceIconFactory:createIconByTable(a.exchangeItem,g.
priceTypeConst.TYPE_2,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a.Image_itemIcon:addChild(a._itemIcon)a._itemIcon:
setAnchorPoint(ccp(.5,.5))if a._icon then a._icon:removeFromParentAndCleanup(true)a._icon=nil end a._icon=g.priceIconFactory:
createIconByTable(a.exchangeCurrency,g.priceTypeConst.TYPE_6,false,g.priceTypeConst.TIPS_TYPE_NONE,false,true)a.
Image_exchangeIcon:addChild(a._icon)a._icon:setAnchorPoint(ccp(.5,.5))a._icon:setBgVisible(false)a:setButtonStatus()end
function setButtonStatus(a)local b=g.mainData.actNineYearsData.year_coin if a.data["exchange_type"]==2 then b=g.mainData.
actNineYearsData.year_ticket end if b<a.exchangeCurrency[3]or(a.exchange_info[tostring(a.data.id)]and a.exchange_info[
tostring(a.data.id)]>=a.data["exchange_num"])then a.Button_exchange:setTouchEnabled(false)g.util:shader(a.Button_exchange,1)
else a.Button_exchange:setTouchEnabled(true)g.util:shader(a.Button_exchange,0)end end function _creatEventTb(a)local b={}b[
"Button_exchange"]=function()a:exchangeShop()end return b end function createTabSound(a)local b={}b["Button_exchange"]=g.
soundConst.SOUND_UI_NORMAL_CLICK return b end function exchangeShop(a)local b=g.mainData.actNineYearsData.year_coin local c=
lang("translate_4443")if a.data["exchange_type"]==2 then b=g.mainData.actNineYearsData.year_ticket c=lang("translate_4444")
end if b<a.exchangeCurrency[3]then g.alertSuspend:showAlert(c)return end local d=a.data["exchange_num"]-a.exchange_info[
tostring(a.data.id)]if b/a.exchangeCurrency[3]>1 and d>1 then local e={}e["id"]=a.data.id e["item"]=a.exchangeItem e["type"]=
a.data["exchange_type"]e["currency"]=a.exchangeCurrency[3]e["maxNum"]=math.floor(b/a.exchangeCurrency[3])e["limitBuy"]=d g.
moduleManager.open(g.panelNameConst.actNineYearsExchangeBuyPanel,e)else local f=function()if a.data["exchange_type"]==2 then
g.mainData.actNineYearsData.year_ticket=g.mainData.actNineYearsData.year_ticket-a.exchangeCurrency[3]else g.mainData.
actNineYearsData.year_coin=g.mainData.actNineYearsData.year_coin-a.exchangeCurrency[3]end local b=a.data["exchange_item"]g.
rewardManager:addRewardsByFixTb(b,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b,true)if a.exchange_info
[tostring(a.data.id)]then a.exchange_info[tostring(a.data.id)]=a.exchange_info[tostring(a.data.id)]+1 else a.exchange_info[
tostring(a.data.id)]=1 end sendNotification(g.noteConst.NOTE_NINE_YERAS_ITEM_REFRESH)end a.proxy:exchangeShop(a.data["id"],1,
f)end end _B(_M,"dispose",965)end)_R("game/modules/actNineYears/exchange/ActNineYearsExchangeItem",function(...)module(...,
_SU"BaseUI",_PS)TabButtonList=_RU"TabButtonList"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"ActNineYearsExchangeCell=_RM"actNineYears.exchange.ActNineYearsExchangeCell"
ActNineYearsExchangeProxy=_RM"actNineYears.exchange.ActNineYearsExchangeProxy"function ctor(a,b)super.ctor(a,b)a.proxy=
ActNineYearsExchangeProxy:ins()a:initLayout()a:initData()end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_9years_exchange")a:addChild(a.panel)a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:
getUIByName("ListView_show"),ActNineYearsExchangeCell,200,5,4,155,5)a.lb_time=a.panel:getUIByName("Label_activityTime")a.
Label_exchangeTime=a.panel:getUIByName("Label_exchangeTime")a.Button_reward=a.panel:getUIByName("Button_reward")a.Button_task
=a.panel:getUIByName("Button_task")a.Image_rewardRed=a.panel:getUIByName("Image_rewardRed")a.Image_taskRed=a.panel:
getUIByName("Image_taskRed")a.Label_rewardDes=a.panel:getUIByName("Label_rewardDes")a.Label_taskDes=a.panel:getUIByName(
"Label_taskDes")a.Image_resIcon=a.panel:getUIByName("Image_resIcon")a.Label_resNum=a.panel:getUIByName("Label_resNum")a.
_timeAdapter=LessTimeLabelAdapter:new()a._timeAdapter:regInfo(a.lb_time,a.timeChangeCallback,a,a.timeEndCallback,a)a.
_timeAdapter2=LessTimeLabelAdapter:new()a._timeAdapter2:regInfo(a.Label_exchangeTime,a.timeChangeCallback2,a,a.
timeEndCallback2,a)a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xb3,0x4b,0x03),ccc3(0xcf,
0x2c,0x01),ccc3(0xff,0xff,0xff),ccc3(0xcf,0x2c,0x01))local b={}b[a.Button_reward]=function()a:tabsHandler(1)end b[a.
Button_task]=function()a:tabsHandler(2)end local c={}c[a.Button_reward]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON c[a.
Button_task]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON a.tabButtons:setTouchBeginSoundMap(c)a:tabsHandler(1)a.tabButtons:
setButtons(b)a.tabButtons:setDefaultSelect(a.Button_reward)g.util.addLabelStroke(a.Label_rewardDes,ccc3(0xcf,0x2c,0x01))g.
util.addLabelStroke(a.Label_taskDes,ccc3(0xcf,0x2c,0x01))end function initData(a)local b=g.timeManager:getServerTime()local c
=g.festivalManager:getDb(g.festivalConst.ACTIVITY_9YEARS)local d=c.endTime-c:getRowById(1).exchange_days a._timeAdapter:
setLessTime(d-b)a._timeAdapter2:setLessTime(c.endTime-b)a:refreshRedPoint()end function refreshUI(a)a:refreshRedPoint()a.
_listView:resetData(a.proxy["dbDatas"..a.listIndex])end function refreshRedPoint(a)a.Image_rewardRed:setVisible(g.mainData.
actNineYearsData:getExchangeShopRP_1())a.Image_taskRed:setVisible(g.mainData.actNineYearsData:getExchangeShopRP_2())end _B(_M
,"timeChangeCallback",1610,"timeChangeCallback2",1610)function tabsHandler(a,b)a.listIndex=b a._listView:resetData(a.proxy[
"dbDatas"..a.listIndex])if b==1 then a.Label_rewardDes:setColor(ccc3(0xb3,0x4b,0x03))a.Label_taskDes:setColor(ccc3(0xff,0xff,
0xff))else a.Label_rewardDes:setColor(ccc3(0xff,0xff,0xff))a.Label_taskDes:setColor(ccc3(0xb3,0x4b,0x03))end end function
dispose(a)a._timeAdapter:dispose()a._timeAdapter2:dispose()a._listView:dispose()a.tabButtons:dispose()super.dispose(a)end _B(
_M,"createInstance",239)end)_R("game/modules/actNineYears/exchange/ActNineYearsExchangeProxy",function(...)module(...,_SC
"BaseProxy",_PS)_B(_M,"ins",951)function ctor(a)super.ctor(a)a:getDbExchargeData1()a:getDbExchargeData2()end function
getDbExchargeData1(a)a.dbDatas1={}local b=g.databaseManager.act9yearsExchangeReader:getIdsByConditionStr(string.format(
'exchange_type == "%d"',1))for c,d in ipairs(b)do a.dbDatas1[c]=g.databaseManager.act9yearsExchangeReader:getRowById(d)end
return a.dbDatas1 end function getDbExchargeData2(a)a.dbDatas2={}local b=g.databaseManager.act9yearsExchangeReader:
getIdsByConditionStr(string.format('exchange_type == "%d"',2))for c,d in ipairs(b)do a.dbDatas2[c]=g.databaseManager.
act9yearsExchangeReader:getRowById(d)end return a.dbDatas2 end function exchangeShop(a,b,c,d)local e=function(e,f)a:
onExchangeShop(e,b,c,d)end g.network:sendMsg(g.netConst.CS_ACTIVITY_9YEARS_EXCHANGESHOP,e,{b,c})end function onExchangeShop(a
,b,c,d,e)if b=="ok"then if e then e()end elseif b=="reward error"then g.alertSuspend:showAlert(lang("translate_4209"))elseif
b=="not enough"then g.alertSuspend:showAlert(lang("translate_4445"))elseif b=="have received"then g.alertSuspend:showAlert(
lang("translate_4446"))elseif b=="over limit"then g.alertSuspend:showAlert(lang("translate_4447"))elseif b=="not open"then g.
alertSuspend:showAlert(lang("ui_1718"))end end function addExchangeInfoNum(a,b,c)local d=g.mainData.actNineYearsData.
exchange_info d[tostring(b)]=d[tostring(b)]or 0 d[tostring(b)]=d[tostring(b)]+c end end)_R(
"game/modules/actNineYears/link/ActNineYearsLinkCell",function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M,"ctor",1018)
function initUI(a)a.panel=g.baseJsonUI:new("UI_activity_9years_link_cell")a:addChild(a.panel)a.Label_title=a.panel:
getUIByName("Label_title")a.Label_des=a.panel:getUIByName("Label_des")a.Button_get=a.panel:getUIByName("Button_get")a.
Image_icon=a.panel:getUIByName("Image_icon")g.util.addLabelStroke(a.Label_title,ccc3(0xcf,0x2c,0x01))a.panel:addEvent(a:
createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end function setData(a,b,c)super.setData(a,b,c)a.
Label_title:setText(b["activity_name"])a.Label_des:setText(b["activity_des"])local d=string.format("%s%s.png",g.resPathConst.
Icon,b["activity_icon"])a.Image_icon:loadTexture(d)end function createTabEvent(a)local b={}b["Button_get"]=function()if a.
data["link_id"]then g.linkTargetManager:linkById(a.data["link_id"])else a:linkByActId(a.data.id)end end return b end function
linkByActId(a,b)local c=nil if b==3 then c=g.actNineYearsConst.ACTIVITY_NiNE_WARWAND elseif b==4 then c=g.actNineYearsConst.
ACTIVITY_NiNE_COLOREGG elseif b==5 then c=g.actNineYearsConst.ACTIVITY_NINE_RECHARGE end g.moduleManager.open(g.
panelNameConst.actNineYearsPanel,c)end _B(_M,"createTabSound",1945)end)_R(
"game/modules/actNineYears/link/ActNineYearsLinkItem",function(...)module(...,_SU"BaseUI",_PS)LessTimeLabelAdapter=_RU
"LessTimeLabelAdapter"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActNineYearsLinkCell=_RM
"actNineYears.link.ActNineYearsLinkCell"ActNineYearsProxy=_RM"actNineYears.ActNineYearsProxy"function ctor(a,b)super.ctor(a,b
)a.proxy=ActNineYearsProxy:ins()a:initUI()a:initData()end function initUI(a)a.panel=g.baseJsonUI:new(
"UI_activity_9years_link")a:addChild(a.panel)a.Label_limit=a.panel:getUIByName("Label_limit")a.Label_limit:setText("")a.
_listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:getUIByName("ListView_show"),ActNineYearsLinkCell,104,5,
1,542)a.lb_time=a.panel:getUIByName("Label_activityTime")a._timeAdapter=LessTimeLabelAdapter:new()a._timeAdapter:regInfo(a.
lb_time,a.timeChangeCallback,a,a.timeEndCallback,a)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())end _B(_M,"timeChangeCallback",1610)function initData(a)local b=g.timeManager:getServerTime()local c=g.
festivalManager:getDb(g.festivalConst.ACTIVITY_9YEARS)local d=c.endTime-c:getRowById(1).exchange_days a._timeAdapter:
setLessTime(d-b)local e=g.databaseManager.act9yearsLinkReader:getAllIds()local f={}for h,i in ipairs(e)do f[h]=g.
databaseManager.act9yearsLinkReader:getRowById(i)end a._listView:resetData(f)a:refreshUI()end function refreshUI(a)local b=
function()a.Label_limit:setText(string.format("%s/%s",a.proxy.getNum,a.proxy.dayNum))end a.proxy:getCakeBagStatus(b)end _B(_M
,"createTabEvent",3724,"createTabSound",1972)function dispose(a)a._timeAdapter:dispose()a.proxy=nil super.dispose(a)end _B(_M
,"createInstance",239)end)_R("game/modules/actNineYears/login/ActNineYearsLoginBuyPanel",function(...)module(...,_SU
"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"RewardCell=_RM"reward.cell.RewardItem2"function
ctor(a,b,c)super.ctor(a,b,c)a.id=c a:initLayout()a:setData()a:setBlackBg()a:addNoter()end _B(_M,"addNoter",1457,"removeNoter"
,863)function initLayout(a)a.panel=g.baseJsonUI:new("UI_activity_9years_login_buy")a:addWidget(a.panel)a.lb_desc=a.panel:
getUIByName("Label_buyTS")a.lb_price1=a.panel:getUIByName("Label_buy1")a.lb_price2=a.panel:getUIByName("Label_buy2")a.
lb_priceAll=a.panel:getUIByName("Label_buyAll")a.Button_buy1=a.panel:getUIByName("Button_buy1")a.Button_buy2=a.panel:
getUIByName("Button_buy2")a.Button_buyAll=a.panel:getUIByName("Button_buyAll")a.Image_purchased1=a.panel:getUIByName(
"Image_purchased1")a.Image_purchased2=a.panel:getUIByName("Image_purchased2")a.Image_purchased=a.panel:getUIByName(
"Image_purchased")a._listView1=ListViewWithBaseCellAdapter:new()a._listView1:regUI(a.panel:getUIByName("ListView_icon1"),nil,
60,5,3,60,5)a._listView1:regCellCreater(function()local b=a._listView1:getCellByCellTypeFromPool("RewardCell")if b~=nil then
return b end b=RewardCell:new(2)b:setCellType("RewardCell")return b end,a)a._listView2=ListViewWithBaseCellAdapter:new()a.
_listView2:regUI(a.panel:getUIByName("ListView_icon2"),nil,60,5,3,60,5)a._listView2:regCellCreater(function()local b=a.
_listView2:getCellByCellTypeFromPool("RewardCell")if b~=nil then return b end b=RewardCell:new(2)b:setCellType("RewardCell")
return b end,a)a.panel:getUIByName("Panel_8"):setTouchEnabled(false)a.panel:addEvent(a:_creatEventTb())a.panel:
addTouchBeginSoundMap(a:createTabSound())end function setData(a)a._rechargeData1=g.databaseManager.act9YearsRechargeReader:
getRowById(1)a._rechargeData2=g.databaseManager.act9YearsRechargeReader:getRowById(2)a._rechargeData3=g.databaseManager.
act9YearsRechargeReader:getRowById(3)a.loginDataIds=g.databaseManager.act9YearsLoginReader:getAllIds()a:refreshUI()a.
lb_price1:setText(string.format(lang("translate_3118"),a._rechargeData1.price))a.lb_price2:setText(string.format(lang(
"translate_3118"),a._rechargeData2.price))a.lb_priceAll:setText(string.format(lang("translate_3118"),a._rechargeData3.price))
end function refreshUI(a)local b={}local c={}for d,e in ipairs(a.loginDataIds)do local f=g.databaseManager.
act9YearsLoginReader:getRowById(e)for h,i in ipairs(f.level_reward1)do b[#b+1]=i end for j,k in ipairs(f.level_reward2)do c[#
c+1]=k end end local l=function(a,b,c)for d,e in ipairs(c)do if e[1]==b[1]and e[2]==b[2]then return d end end return nil end
local m=function(a,b,c)b[c][3]=b[c][3]+a[3]end b=g.mainData.actNineYearsData.mergeTable(b,l,m)c=g.mainData.actNineYearsData.
mergeTable(c,l,m)a._listView1:resetData(b)a._listView2:resetData(c)a:setButtonState()end function refreshPanel(a)a:
setButtonState()g.alertSuspend:showAlert(lang("zyl_4"))end function setButtonState(a)a.isGet1=g.mainData.actNineYearsData.
high_status a.isGet2=g.mainData.actNineYearsData.rare_status a.Button_buy1:setVisible(not a.isGet1)a.Button_buy2:setVisible(
not a.isGet2)a.Image_purchased1:setVisible(a.isGet1)a.Image_purchased2:setVisible(a.isGet2)a.Image_purchased:setVisible(false
)a.Button_buyAll:setVisible(false)if g.mainData.actNineYearsData.all_status then a.Image_purchased:setVisible(true)elseif a.
isGet1 or a.isGet2 then a.Button_buyAll:setVisible(true)a.Button_buyAll:setTouchEnabled(false)g.util:shader(a.Button_buyAll,1
)else a.Button_buyAll:setVisible(true)end end function _creatEventTb(a)local b={}b["Button_buy1"]=function()a:purchaseCallF(1
)end b["Button_buy2"]=function()a:purchaseCallF(2)end b["Button_buyAll"]=function()a:purchaseCallF(3)end b["Button_close"]=
function()a:close()end return b end _B(_M,"createTabSound",5104)function purchaseCallF(a,b)a.data=a["_rechargeData"..b]local
c="04"local d=a.data[g.SDKUtil.getPL()]local e=28 local f=g.databaseManager.payReader:getRowById(d)if g.mainData.bagData:
getNumByTempId(f.moneytransferticket)>0 then return g.mainData.actNineYearsData:useVoucher(b)end g.SDKUtil.pay(tostring(f.id)
,tostring(f.consume_money),c,f.title,f.currency_name,f.des,{e,b,d})end _B(_M,"mergeTable",7625)function getName(a)return g.
panelNameConst.actNineYearsLoginBuyPanel end _B(_M,"dispose",3023)end)_R(
"game/modules/actNineYears/login/ActNineYearsLoginItem",function(...)module(...,_SU"BaseUI",_PS)ActNineYearsLoginProxy=_RM
"actNineYears.login.ActNineYearsLoginProxy"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"LessTimeLabelAdapter=
_RU"LessTimeLabelAdapter"NineYearsLoginRewardCell=_RM"actNineYears.login.NineYearsLoginRewardCell"function ctor(a,b,c)super.
ctor(a)a._proxy=ActNineYearsLoginProxy:ins()a._dataClass=g.mainData.actEightYearsData.baseData a:dataReady()end function
dataReady(a)a:initUI()end function initUI(a)a.panel=g.baseJsonUI:new("UI_activity_9years_login_main")a:addChild(a.panel)a.
lb_priceRare=a.panel:getUIByName("Label_buy")a.btn_buyRare=a.panel:getUIByName("Button_buy")a.Panel_buy=a.panel:getUIByName(
"Panel_buy")a.lb_priceSuper=a.panel:getUIByName("Label_buy1")a.btn_buySuper=a.panel:getUIByName("Button_buy1")a.Panel_buy1=a.
panel:getUIByName("Panel_buy1")a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:getUIByName(
"ListView_22"),NineYearsLoginRewardCell,94,0,1,592)a.lb_time=a.panel:getUIByName("Label_activityTime")a._timeAdapter=
LessTimeLabelAdapter:new()a._timeAdapter:regInfo(a.lb_time,a.timeChangeCallback,a,a.timeEndCallback,a)a.panel:addEvent(a:
_creatEventTb())a.panel:addTouchBeginSoundMap(a:createTabSound())local b=g.timeManager:getServerTime()local c=g.
festivalManager:getDb(g.festivalConst.ACTIVITY_9YEARS)local d=c.endTime-c:getRowById(1).exchange_days a._timeAdapter:
setLessTime(d-b)g.util.addLabelStroke(a.panel:getUIByName("Label_title1"),ccc3(0xd6,0x7b,0x56))g.util.addLabelStroke(a.panel:
getUIByName("Label_title2"),ccc3(0xd6,0x7b,0x56))g.util.addLabelStroke(a.panel:getUIByName("Label_title3"),ccc3(0xd6,0x7b,
0x56))g.util.addLabelStroke(a.panel:getUIByName("Label_days"),ccc3(0xc7,0x60,0x33))a:refreshUI()end function
timeChangeCallback(a,b)local c=g.timeUtil:getDayTimeStringBySecond(b)return c end function _creatEventTb(a)local b={}b[
"Button_buy"]=function()a:_advancedReward()end b["Button_buy1"]=function()a:_superReward()end b["Button_receive"]=function()a
:_getAllReward()end return b end _B(_M,"createTabSound",533)function _advancedReward(a)g.moduleManager.open(g.panelNameConst.
actNineYearsLoginBuyPanel,1)end function _superReward(a)g.moduleManager.open(g.panelNameConst.actNineYearsLoginBuyPanel,2)end
_B(_M,"_getAllReward",2,"addNoter",2,"removeNoter",2,"createInstance",239)function dispose(a)a._listView:dispose()a.
_timeAdapter:dispose()super:dispose()end function timeChangeCallback(a,b)local c=g.timeUtil:getDayTimeStringBySecond(b)return
c end _B(_M,"timeEndCallback",162)function refreshUI(a,b)a._listView:resetData(a._proxy.dbItemDatas)local c=g.databaseManager
.act9YearsRechargeReader:getRowById(1)a.lb_priceRare:setText(c.price..lang("translate_4471"))local d=g.databaseManager.
act9YearsRechargeReader:getRowById(2)a.lb_priceSuper:setText(d.price..lang("translate_4471"))local e=g.mainData.
actNineYearsData.high_status local f=g.mainData.actNineYearsData.rare_status a.Panel_buy:setVisible(not e)a.Panel_buy1:
setVisible(not f)end end)_R("game/modules/actNineYears/login/ActNineYearsLoginProxy",function(...)module(...,_SC"BaseProxy",
_PS)_B(_M,"ins",951)function ctor(a)super.ctor(a)a:initLoginReader()end function initLoginReader(a)a.dbItemDatas={}local b=g.
databaseManager.act9YearsLoginReader:getAllIds()for c,d in ipairs(b)do local e=g.databaseManager.act9YearsLoginReader:
getRowById(d)table.insert(a.dbItemDatas,e)end end function getAllLoginReward(a)local b=g.mainData.actNineYearsData.act_day
local c=g.mainData.actNineYearsData.login_info local d=g.mainData.actNineYearsData.high_status local e=g.mainData.
actNineYearsData.rare_status local f={}for h,i in ipairs(a.dbItemDatas)do if i["days"]<=b then if not c[tostring(i["days"])].
normal then f=a:mergeTable(f,i["free_reward"])c[tostring(i["days"])].normal=true end if d and not c[tostring(i["days"])].high
then f=a:mergeTable(f,i["level_reward1"])c[tostring(i["days"])].high=true end if e and not c[tostring(i["days"])].rare then f
=a:mergeTable(f,i["level_reward2"])c[tostring(i["days"])].rare=true end end end g.rewardManager:addRewardsByFixTb(f,false)g.
moduleManager.open(g.panelNameConst.gainItemListInfoPanel,f,true)sendNotification(g.noteConst.NOTE_NINE_YERAS_ITEM_REFRESH
)sendNotification(g.noteConst.NOTE_NINE_YERAS_RED_POINT_REFRESH,g.actNineYearsConst.ACTIVITY_NiNE_LOGIN)end _B(_M,
"mergeTable",5249)function getReward(a,b)local c=function(c,d)a:onGetReward(c,b)end g.network:sendMsg(g.netConst.
CS_ACTIVITY_9YEARS_RECVLOGINREWARD,c)end _B(_M,"onGetReward",5483)end)_R(
"game/modules/actNineYears/login/NineYearsLoginRewardCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ActNineYearsLoginProxy=_RM"actNineYears.login.ActNineYearsLoginProxy"UNAVAILABLE=1 AVAILABLE=2 RECEIVED=3 function ctor(a)
super.ctor(a)a._proxy=ActNineYearsLoginProxy:ins()a._normalRewardIcon={}a._advancedRewardIcon={}a._superRewardIcon={}a:
initCellUI()end function initCellUI(a)a.panel=g.baseJsonUI:new("UI_activity_9years_login_cell")a:addChild(a.panel)a.
progressBar_score=a.panel:getUIByName("ProgressBar_JD")a.Image_weidacheng=a.panel:getUIByName("Image_weidacheng")a.
Image_dacheng=a.panel:getUIByName("Image_dacheng")a.lb_score=a.panel:getUIByName("Label_score")g.util.addLabelStroke(a.
lb_score,ccc3(0xd7,0xa3,0x3d))a._normalRewardPanel={}a._normalRewardPanel[1]=a.panel:getUIByName("Panel_pt1")a.
_advancedRewardPanel={}for b=1,2 do a._advancedRewardPanel[b]=a.panel:getUIByName("Panel_jj"..b)end a._superRewardPanel={}for
c=1,2 do a._superRewardPanel[c]=a.panel:getUIByName("Panel_tj"..c)end a._rewardRcvPanel={}a._rewardLockPanel={}for d=1,3 do a
._rewardRcvPanel[d]=a.panel:getUIByName("Panel_receive"..d)a._rewardRcvPanel[d]:setTouchEnabled(false)a._rewardRcvPanel[d]:
setVisible(false)a._rewardLockPanel[d]=a.panel:getUIByName("Panel_lock"..d)a._rewardLockPanel[d]:setTouchEnabled(false)a.
panel:getUIByName("Image_lock"..d):setVisible(true)end a._recvIcon={a.panel:getUIByName("Image_goupt1")}for e=1,2 do a.
_recvIcon[e+1]=a.panel:getUIByName("Image_goujj"..e)a._recvIcon[e+3]=a.panel:getUIByName("Image_goutj"..e)end a.panel:
addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:createTabSound())end function _creatEventTb(a)local b={}b[
"Panel_receive1"]=function()a._proxy:getReward()end b["Panel_receive2"]=function()a._proxy:getReward()end b["Panel_receive3"]
=function()a._proxy:getReward()end b["Panel_lock2"]=function()a._proxy:getReward()end b["Panel_lock3"]=function()a._proxy:
getReward()end return b end _B(_M,"createTabSound",4394)function setData(a,b,c)super.setData(a,b,c)a.lb_score:setText(a.data.
days)a:clearWidgetTable(a._normalEffectIcon)a:clearWidgetTable(a._normalRewardIcon)a._normalRewardIcon={}a._normalEffectIcon=
{}a:clearWidgetTable(a._advancedRewardIcon)a._advancedRewardIcon={}a._advancedEffectIcon={}a:clearWidgetTable(a.
_superRewardIcon)a._superRewardIcon={}a._superEffectIcon={}for d=1,2 do if a.data.free_reward[d]then local e,f=a:createIcon(a
.data.free_reward[d])a._normalRewardIcon[d]=e a._normalEffectIcon[d]=f a._normalRewardPanel[d]:addChild(e)end if a.data.
level_reward1[d]then local h,i=a:createIcon(a.data.level_reward1[d])a._advancedRewardIcon[d]=h a._advancedEffectIcon[d]=i a.
_advancedRewardPanel[d]:addChild(h)end if a.data.level_reward2[d]then local j,k=a:createIcon(a.data.level_reward2[d])a.
_superRewardIcon[d]=j a._superEffectIcon[d]=k a._superRewardPanel[d]:addChild(j)end end local l=a:getPassRewardStateById()
local m=a.data.days>g.mainData.actNineYearsData.act_day a.progressBar_score:setVisible(not m)a.Image_weidacheng:setVisible(m)
a.Image_dacheng:setVisible(not m)for n=1,3 do a._rewardLockPanel[n]:setVisible(l[n]==a.UNAVAILABLE)a._rewardRcvPanel[n]:
setVisible(l[n]==a.AVAILABLE)a._rewardRcvPanel[n]:setTouchEnabled(l[n]==a.AVAILABLE)if n==1 then a._recvIcon[1]:setVisible(l[
n]==a.RECEIVED)elseif n==2 then a._recvIcon[2]:setVisible(a.data.level_reward1[1]~=nil and l[n]==a.RECEIVED)a._recvIcon[3]:
setVisible(a.data.level_reward1[2]~=nil and l[n]==a.RECEIVED)else a._recvIcon[4]:setVisible(a.data.level_reward2[1]~=nil and
l[n]==a.RECEIVED)a._recvIcon[5]:setVisible(a.data.level_reward2[2]~=nil and l[n]==a.RECEIVED)end if l[n]==a.AVAILABLE then if
n==1 then for o,p in ipairs(a._normalRewardIcon)do p:setTouchEnabled(false)a._normalEffectIcon[o]:setVisible(true)end elseif
n==2 then for q,r in ipairs(a._advancedRewardIcon)do r:setTouchEnabled(false)a._advancedEffectIcon[q]:setVisible(true)end
elseif n==3 then for s,t in ipairs(a._superRewardIcon)do t:setTouchEnabled(false)a._superEffectIcon[s]:setVisible(true)end
end elseif l[n]==a.RECEIVED then if n==1 then for u,v in ipairs(a._normalRewardIcon)do g.util:shader(v,1)a._normalEffectIcon[
u]:setVisible(false)end elseif n==2 then for w,x in ipairs(a._advancedRewardIcon)do g.util:shader(x,1)a._advancedEffectIcon[w
]:setVisible(false)end else for y,z in ipairs(a._superRewardIcon)do g.util:shader(z,1)a._superEffectIcon[y]:setVisible(false)
end end end end end function createIcon(a,b)local c={}c.type=g.modelConst.MT_NORMALEFFECT c.motion_id="touxiangkuang_up"c.
path="MagicEffect/"local d=g.actionDisplayManager:getActionSprite(c)d:playArmature("touxiangkuang_up")d:
playArmatureWithIndex(0)d:play()d:setScale(0.6)d:setAnchorPoint(ccp(0.5,0.5))local e=g.priceIconFactory:createIconByTable(b,g
.priceTypeConst.TYPE_2,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)d:setVisible(false)e:addNode(d)if e.setNumFontSize
then e:setNumFontSize(18)end d:setPosition(ccp(e:getSize().width/2,e:getSize().height/2))return e,d end function
getPassRewardStateById(a)local b={UNAVAILABLE,UNAVAILABLE,UNAVAILABLE}local c=g.mainData.actNineYearsData.act_day local d=g.
mainData.actNineYearsData.login_info local e=g.mainData.actNineYearsData.high_status local f=g.mainData.actNineYearsData.
rare_status if g.mainData.actNineYearsData.notOpen then return b end if c<a.data.days then return b else b={AVAILABLE,
UNAVAILABLE,UNAVAILABLE}if d[tostring(a.data.days)].normal then b[1]=RECEIVED end if e and d[tostring(a.data.days)].high then
b[2]=RECEIVED elseif e then b[2]=AVAILABLE end if f and d[tostring(a.data.days)].rare then b[3]=RECEIVED elseif f then b[3]=
AVAILABLE end end return b end _B(_M,"addNoter",1,"removeNoter",2,"dispose",4248,"clearWidgetTable",7268)end)_R(
"game/modules/actNineYears/luckyEgg/ActNineYearsLuckEggGiftCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"RewardCell=_RM"reward.cell.RewardItem2"ActNineYearsLuckEggProxy=
_RM"actNineYears.luckyEgg.ActNineYearsLuckEggProxy"_B(_M,"ctor",2405)function initCellUI(a)a.panel=g.baseJsonUI:new(
"UI_activity_9years_luckGacha_gift_cell")a:addChild(a.panel)a.Label_title=a.panel:getUIByName("Label_title")a.Label_progress=
a.panel:getUIByName("Label_progress")a.Label_price=a.panel:getUIByName("Label_price")a.Button_price=a.panel:getUIByName(
"Button_price")a.Image_received=a.panel:getUIByName("Image_received")a.Label_limit=a.panel:getUIByName("Label_limit")a.
_listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:getUIByName("ListView_reward"),nil,60,5,1,60)a._listView
:regCellCreater(function()local b=a._listView:getCellByCellTypeFromPool("RewardCell")if b~=nil then return b end b=RewardCell
:new(2)b:setCellType("RewardCell")return b end,a)g.util.addLabelStroke(a.Label_price,ccc3(0xa6,0x56,0x19))a.panel:addEvent(a:
createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end function createTabEvent(a)local b={}b["Button_price"]=
function()if a.data.price==0 then a:buyFreeGift()else a:purchaseCallF()end end return b end function buyFreeGift(a)local b=
function()g.rewardManager:addRewardsByFixTb(a.data.show_reward,false)g.moduleManager.open(g.panelNameConst.
gainItemListInfoPanel,a.data.show_reward,true)a:resetData()sendNotification(g.noteConst.NOTE_NINE_YERAS_ITEM_REFRESH
)sendNotification(g.noteConst.NOTE_NINE_YERAS_RED_POINT_REFRESH,g.actNineYearsConst.ACTIVITY_NiNE_COLOREGG)end a.proxy:
buyFreeGift(a.data.id,b)end function purchaseCallF(a)local b="04"local c=a.data[g.SDKUtil.getPL()]local d=28 local e=g.
databaseManager.payReader:getRowById(c)if g.mainData.bagData:getNumByTempId(e.moneytransferticket)>0 then return g.mainData.
actNineYearsData:useVoucher(a.data.id)end g.SDKUtil.pay(tostring(e.id),tostring(e.consume_money),b,e.title,e.currency_name,e.
des,{d,a.data.id,c})end function createTabSound(a)local b={}b["Button_price"]=g.soundConst.SOUND_UI_NORMAL_BACK return b end
function setData(a,b,c)super.setData(a,b,c)local gi=g.mainData.actNineYearsData.gift_info or{}a.curBuyNum=tonumber(gi[tostring(a.data["id"])])or 0 a:
setBtnState()a._listView:resetData(b.show_reward)a.Label_progress:setText(string.format("%s/%s",a.curBuyNum,b.limit_buy))a.
Label_title:setText(b.gift_name)if a.data["refresh_type"]==2 then a.Label_limit:setText(lang("ui_4720"))else a.Label_limit:
setText(lang("ui_5042"))end end function resetData(a)local gi=g.mainData.actNineYearsData.gift_info or{}a.curBuyNum=tonumber(gi[tostring(a.data["id"])
])or 0 a:setBtnState()a.Label_progress:setText(string.format("%s/%s",a.curBuyNum,a.data.limit_buy))end function setBtnState(a)if a.
data.price==0 then a.Label_price:setText(lang("friend_5"))else a.Label_price:setText(string.format(lang("translate_3118"),a.
data.price))end if a.curBuyNum<a.data.limit_buy then a.Image_received:setVisible(false)a.Button_price:setVisible(true)else a.
Image_received:setVisible(true)a.Button_price:setVisible(false)end end end)_R(
"game/modules/actNineYears/luckyEgg/ActNineYearsLuckEggGiftPanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActNineYearsLuckEggGiftCell=_RM
"actNineYears.luckyEgg.ActNineYearsLuckEggGiftCell"function dispose(a)a:removeNoter()a._listView:dispose()super.dispose(a)end
function ctor(a,b)super.ctor(a,b)a:initLayout()a:initData()a:addNoter()a:setOutSideClose(true)end function addNoter(a
)regNotification(g.noteConst.NOTE_NINE_YERAS_GIFT_REFRESH,a.refreshItem,a)end function removeNoter(a)removeNotification(g.
noteConst.NOTE_NINE_YERAS_GIFT_REFRESH,a)end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_9years_luckGacha_gift")a:addWidget(a.panel)a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.
panel:getUIByName("ListView_show"),ActNineYearsLuckEggGiftCell,115,10,1,466)end function initData(a)local b={}local c=g.
databaseManager.act9YearsRechargeReader:getIdsByConditionStr(string.format('type == "%d"',4))for d,e in ipairs(c)do b[d]=g.
databaseManager.act9YearsRechargeReader:getRowById(e)end a.dbDatas=b a._listView:resetData(b)end function
getRewardDataByRechargeId(a,b)for c,d in ipairs(a.dbDatas)do if d.id==tonumber(b)then return d end end g.alertSuspend:
showAlert(lang("translate_4442")..b)return{}end function refreshItem(a,b)local c=a:getRewardDataByRechargeId(b.data)g.
rewardManager:addRewardsByFixTb(c.show_reward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c.show_reward
)a._listView:resetData(a.dbDatas)end function getName(a)return g.panelNameConst.actNineYearsLuckEggGiftPanel end end)_R(
"game/modules/actNineYears/luckyEgg/ActNineYearsLuckEggItem",function(...)module(...,_SU"BaseUI",_PS)numberLabel=_RU
"BaseNumberImage"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"ActNineYearsLuckEggProxy=_RM
"actNineYears.luckyEgg.ActNineYearsLuckEggProxy"function ctor(a,b,c)super.ctor(a,b)a.parent=c.parent a.proxy=
ActNineYearsLuckEggProxy:ins()a:dataReady()end function dataReady(a)a:initData()a:initLayout()a:initCheckBox()a:refreshUI()a:
addNoter()a:refreshLuckIcon()end function initData(a)a.winNums={1,4,1}a.playNums=1 a.itemList=a.proxy.dbItem end function
initLayout(a)a.panel=g.baseJsonUI:new("UI_activity_9years_luckGacha")a:addChild(a.panel)a.Label_luckdrawnum=a.panel:
getUIByName("Label_luckdrawnum")a.Label_luckdrawnum10=a.panel:getUIByName("Label_luckdrawnum10")a.Image_pointReward_red=a.
panel:getUIByName("Image_pointReward_red")a.Button_luckdraw=a.panel:getUIByName("Button_luckdraw")a.CheckBox_tiaoguo=a.panel:
getUIByName("CheckBox_gou")a.Image_icon=a.panel:getUIByName("Image_icon")a.Image_iconBg=a.panel:getUIByName("Image_iconBg")a.
Image_red=a.panel:getUIByName("Image_red")a.Label_num=a.panel:getUIByName("Label_num")a.Panel_lucky=a.panel:getUIByName(
"Panel_lucky")a.Image_desBg=a.panel:getUIByName("Image_desBg")a.Panel_effect=a.panel:getUIByName("Panel_effect")a.
Button_itemNum=a.panel:getUIByName("Button_itemNum")a.Button_pointReward=a.panel:getUIByName("Button_pointReward")a.Image_8=a
.panel:getUIByName("Image_8")g.util.addLabelStroke(a.Label_num,ccc3(0xec,0x5e,0))g.util.addLabelStroke(a.panel:getUIByName(
"Label_luckyDes"),ccc3(0xec,0x5e,0))g.util.addLabelStroke(a.Label_luckdrawnum,ccc3(0xec,0x5e,0))g.util.addLabelStroke(a.
Label_luckdrawnum10,ccc3(0xec,0x5e,0))g.util:performWithDelay(a.Image_desBg,function()a.isShowDesTip=false a.Image_desBg:
setVisible(a.isShowDesTip)end,10)a.Panel_crop=a.panel:getUIByName("Panel_crop")a.scrollCells={}for b=1,#a.itemList do local c
=a:createCell(b)a.scrollCells[b]=c c:setPosition(ccp(165*(b-1)+180,0))a.Panel_crop:addChild(c)end a.panel:addEvent(a:
createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end function refreshLuckIcon(a)local b=a.proxy:
getLuckIconByIndex()if a._icon then a._icon:removeFromParentAndCleanup(true)a._icon=nil end a._icon=g.priceIconFactory:
createIconByTable(b,g.priceTypeConst.TYPE_3,false,g.priceTypeConst.TIPS_TYPE_NONE,false,true)a.Image_icon:addChild(a._icon)a.
_icon:setBgVisible(false)end function initCheckBox(a)local function b(b,c)if c==CHECKBOX_STATE_EVENT_SELECTED then a.proxy.
passAction=true elseif c==CHECKBOX_STATE_EVENT_UNSELECTED then a.proxy.passAction=false end a.CheckBox_tiaoguo:
setSelectedState(a.proxy.passAction)end a.CheckBox_tiaoguo:setSelectedState(a.proxy.passAction)a.CheckBox_tiaoguo:
addEventListenerCheckBox(b)end function createCell(a,b)local c=Widget:create()local d=3 local e=a.itemList[b].prize_rewards
local f=#e for h=1,#e*4 do local i=math.floor((h-math.floor((h-1)/f)*f)%(f+1))local j=g.priceIconFactory:createIconByTable(e[
i],g.priceTypeConst.TYPE_4,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)j:setAnchorPoint(ccp(0.5,0.5))j:setPosition(ccp(
0,(h-1)*105))c:addChild(j)end return c end function startScroll(a,b)a.Button_luckdraw:setTouchEnabled(false)
changeFruitCallBack=function(c)a:refreshLuckIcon()g.alertSuspend:showAlert(lang("translate_4440"))a.isStartScroll=false g.
moduleManager.open(g.panelNameConst.actNineYearsLuckEggSettlementPanel,b)a.Button_luckdraw:setTouchEnabled(true)end for c=1,#
a.scrollCells do a.scrollCells[c]:stopAllActions()a.scrollCells[c]:setPositionY(0)local d=0.7+(c-1)*0.12 local e=a.itemList[c].
prize_rewards local f=#e local h=(a.winNums[c]-2+2*f)*105 local i=CCMoveBy:create(d,ccp(0,-h))if a.proxy.passAction then a.
scrollCells[c]:setPositionY(-h)else a.scrollCells[c]:runAction(CCEaseExponentialInOut:create(i))end end local j=0.95 if a.proxy.
passAction then j=0.12 end local k=CCArray:create()local l=CCDelayTime:create(j)local m=CCCallFuncN:create(changeFruitCallBack
)k:addObject(l)k:addObject(m)local n=CCSequence:create(k)a.panel:runAction(n)end function drawEggCallBack(a,b)if a.proxy:
luckyTicket()<=0 then return g.alertSuspend:showAlert(lang("translate_4441"))end if a.isStartScroll then return end a.
isStartScroll=true local c=function(b,c)a.winNums=b a.scrollSoundHandle=AudioEngine.playEffectByID(456)a:startScroll(c)end a.
proxy:luckyLottery(b,c)end function refreshUI(a)a.Label_num:setText(a.proxy:luckyTicket())a.Image_red:setVisible(g.mainData.
actNineYearsData:freeGiftRedPoint())a.Image_pointReward_red:setVisible(g.mainData.actNineYearsData:getLuckyRedPoint())if g.
mainData.actNineYearsData:activityLastDay()then a.Button_itemNum:setVisible(false)a.Button_pointReward:setVisible(false)a.
Image_red:setVisible(false)a.Image_pointReward_red:setVisible(false)a.Image_8:setVisible(false)end end function addNoter(a)g.
mainData.actNineYearsData:bindSetter("lucky_ticket",a._nineLuckyEggTicketChange,a)end function removeNoter(a)g.mainData.
actNineYearsData:unbindSetter("lucky_ticket",a)end function _nineLuckyEggTicketChange(a)a.Label_num:setText(a.proxy:
luckyTicket())end _B(_M,"linkChangeShop",2)function createTabEvent(a)local b={}b["Button_itemNum"]=function()g.moduleManager.
open(g.panelNameConst.actNineYearsLuckEggGiftPanel)end b["Button_exchange"]=function()g.moduleManager.open(g.panelNameConst.
actNineYearsPanel,g.actNineYearsConst.ACTIVITY_NINE_EXCHANGE)end b["Button_pointReward"]=function()g.moduleManager.open(g.
panelNameConst.actNineYearsLuckEggPointRewardPanel)end b["Button_luckdraw"]=function()a:drawEggCallBack(1)end b[
"Button_luckdraw_10"]=function()a:drawEggCallBack(10)end b["Button_shuoming"]=function()g.moduleManager.open(g.panelNameConst
.introductionPanel,25)end b["Panel_lucky"]=function()a.isShowDesTip=not a.isShowDesTip a.Image_desBg:setVisible(a.
isShowDesTip)end return b end function createTabSound(a)local b={}b["Button_itemNum"]=g.soundConst.SOUND_UI_NORMAL_BACK b[
"Button_exchange"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_pointReward"]=g.soundConst.SOUND_UI_NORMAL_BACK b[
"Button_luckdraw"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_luckdraw_10"]=g.soundConst.SOUND_UI_NORMAL_BACK b[
"Button_shuoming"]=g.soundConst.SOUND_UI_NORMAL_BACK return b end _B(_M,"dispose",994,"createInstance",239)end)_R(
"game/modules/actNineYears/luckyEgg/ActNineYearsLuckEggPointRewardCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ActNineYearsLuckEggProxy=_RM"actNineYears.luckyEgg.ActNineYearsLuckEggProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"RewardCell=_RM"reward.cell.RewardItem2"_B(_M,"dispose",1270,"ctor",2405)function initCellUI(a)a.
panel=g.baseJsonUI:new("UI_activity_9years_luckGacha_pointReward_cell")a:addChild(a.panel)a.Button_battle=a.panel:
getUIByName("Button_battle")a.Label_title=a.panel:getUIByName("Label_title")a.Label_progress=a.panel:getUIByName(
"Label_progress")a.Label_get=a.panel:getUIByName("Label_get")a.Image_unfinished=a.panel:getUIByName("Image_unfinished")a.
Image_received=a.panel:getUIByName("Image_received")a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:
getUIByName("ListView_reward"),nil,60,5,1,60)a._listView:regCellCreater(function()local b=a._listView:
getCellByCellTypeFromPool("RewardCell")if b~=nil then return b end b=RewardCell:new(2)b:setCellType("RewardCell")return b end
,a)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())g.util.addLabelStroke(a.Label_title,
ccc3(0xec,0x5e,0))g.util.addLabelStroke(a.Label_progress,ccc3(0xec,0x5e,0))g.util.addLabelStroke(a.Label_get,ccc3(0xa6,0x56,
0x19))end function setData(a,b,c)super.setData(a,b,c)a.dbData=a.data["data"]a.curScore=g.mainData.actNineYearsData.
lucky_score if a.curScore>a.dbData.target_point then a.curScore=a.dbData.target_point end a._listView:resetData(a.dbData.
target_point_reward)a.Label_progress:setText(string.format("%s/%s",a.curScore,a.dbData.target_point))a.Label_title:setText(a.
dbData.target_point_title)a:setBtnStatus()end function setBtnStatus(a)a.Image_unfinished:setVisible(false)a.Button_battle:
setVisible(false)a.Image_received:setVisible(false)local b=g.mainData.actNineYearsData.lucky_score_reward if b[tostring(a.
dbData["id"])]then a.Image_received:setVisible(true)elseif a.curScore==a.dbData.target_point then a.Button_battle:setVisible(
true)else a.Image_unfinished:setVisible(true)end end function getReward(a)local b=function()if a.data["cbFun"]then a.data[
"cbFun"]()end end a.proxy:recvLuckyScoreReward(b)end function createTabEvent(a)local b={}b["Button_battle"]=function()a:
getReward()end return b end function createTabSound(a)local b={}b["Button_battle"]=g.soundConst.SOUND_UI_NORMAL_BACK return b
end end)_R("game/modules/actNineYears/luckyEgg/ActNineYearsLuckEggPointRewardPanel",function(...)module(...,_SU"BasePanel",
_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActNineYearsLuckEggProxy=_RM
"actNineYears.luckyEgg.ActNineYearsLuckEggProxy"ActNineYearsLuckEggPointRewardCell=_RM
"actNineYears.luckyEgg.ActNineYearsLuckEggPointRewardCell"function ctor(a,b)super.ctor(a,b)a.proxy=ActNineYearsLuckEggProxy:
ins()a:initLayout()a:refreshList()a:setOutSideClose(true)end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_9years_luckGacha_pointReward")a:addWidget(a.panel)a.Label_point=a.panel:getUIByName("Label_point")a._listView=
ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:getUIByName("ListView_show"),ActNineYearsLuckEggPointRewardCell,94
,10,1,436)end function refreshList(a)local b=g.mainData.actNineYearsData.lucky_score a.Label_point:setText(b)local c={}for d,
e in ipairs(a.proxy.pointRewardReader)do c[d]={}c[d]["data"]=e c[d]["cbFun"]=function()a:refreshList()end end a._listView:
resetData(c)end function getName(a)return g.panelNameConst.actNineYearsLuckEggPointRewardPanel end function dispose(a)a.proxy
=nil a._listView:dispose()super.dispose(a)end end)_R("game/modules/actNineYears/luckyEgg/ActNineYearsLuckEggProxy",function(
...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951)function ctor(a)super.ctor(a)a.passAction=false a.dbItem=a:_initDbItem()
local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_9YEARS)local r1=b and b:getRowById(1)a.luckygacha_point=(r1 and r1.luckygacha_point)or 0 a.
dbMultiplierReader=a:initMultiplierReader()a.pointRewardReader=g.mainData.actNineYearsData:getLuckPointRewardReader()end
function luckyTicket(a)return g.mainData.actNineYearsData.lucky_ticket end function luckyItem(a)return g.mainData.
actNineYearsData.lucky_item end function _initDbItem(a)local b=g.databaseManager.act9YearsLuckdrawReader local c={}local d=b:
getAllIds()for e,f in ipairs(d)do c[#c+1]=b:getRowById(f)end return c end function initMultiplierReader(a)local b=g.
databaseManager.act9YearsLuckMultiplierReader local c={}local d=b:getAllIds()for e,f in ipairs(d)do c[#c+1]=b:getRowById(f)
end return c end function setLuckIconByIndex(a,b)local c=a.dbItem[2]["prize_rewards"]return c[b]end function
getLuckIconByIndex(a)local b=a.dbItem[2]["prize_rewards"]return b[a:luckyItem()]end function addScore(a,b)if not g.mainData.
actNineYearsData:activityLastDay()then g.mainData.actNineYearsData.lucky_score=g.mainData.actNineYearsData.lucky_score+a.
luckygacha_point*b end end function buyFreeGift(a,b,c)local d=function(d,e)a:onBuyFreeGift(d,b,c)end g.network:sendMsg(g.
netConst.CS_ACTIVITY_9YEARS_BUYFREEGIFT,d,{b})end function onBuyFreeGift(a,b,c,d)g.mainData.actNineYearsData.gift_info["11"]=
1 if d then d()end end function luckyLottery(a,b,c)local d=function(d,e)a:onLuckyLottery(d,b,c)end g.network:sendMsg(g.
netConst.CS_ACTIVITY_9YEARS_LUCKYLOTTERY,d,{b})end function onLuckyLottery(a,b,c,d)local e local f={}for h,i in ipairs(b)do g
.mainData.actNineYearsData.lucky_item=i["lucky_item"]e=i["list"]local j=a.dbItem[1]["prize_rewards"]local k=a.dbItem[2][
"prize_rewards"]local l=a.dbItem[3]["prize_rewards"]local m=a.dbMultiplierReader[i.cur_lucky_item]["luckGacha_reward"]f[h]={
reward={j[e[1]],k[e[2]],l[e[3]]},sunReward=i["lucky_reawrd"],luckReward=m,lucky_num=i["lucky_num"],num=c}g.rewardManager:
addRewardsByFixTb(i["lucky_reawrd"],false)a:addScore(1)a:addLuckReward(m[1],i["lucky_num"])g.mainData.actNineYearsData.
lucky_ticket=g.mainData.actNineYearsData.lucky_ticket-1 end if d then d(e,f)end sendNotification(g.noteConst.
NOTE_NINE_YERAS_RED_POINT_REFRESH,g.actNineYearsConst.ACTIVITY_NiNE_COLOREGG)end function addLuckReward(a,b,c)if c==0 then
return end g.rewardManager:addRewardByInfo(b[1],b[2],b[3]*c,false)end function recvLuckyScoreReward(a,b)local c=function(c,d)
a:onRecvLuckyScoreReward(c,b)end g.network:sendMsg(g.netConst.CS_ACTIVITY_9YEARS_RECVLUCKYSCOREREWARD,c)end function
onRecvLuckyScoreReward(a,b,c)if b=="ok"then a:getAllLuckyScoreReward()if c then c()end elseif b=="cfg error"then g.
alertSuspend:showAlert(lang("translate_4209"))elseif b=="not open"then g.alertSuspend:showAlert(lang("newYear_5"))end end
function getAllLuckyScoreReward(a)local b=g.mainData.actNineYearsData.lucky_score_reward local c=g.mainData.actNineYearsData.
lucky_score local d={}for e,f in ipairs(a.pointRewardReader)do if f.target_point<=c and not b[tostring(f.id)]then d=a:
mergeTable(d,f["target_point_reward"])b[tostring(f["id"])]=true end end g.rewardManager:addRewardsByFixTb(d,false)g.
moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d,true)sendNotification(g.noteConst.NOTE_NINE_YERAS_ITEM_REFRESH
)sendNotification(g.noteConst.NOTE_NINE_YERAS_RED_POINT_REFRESH,g.actNineYearsConst.ACTIVITY_NiNE_COLOREGG)end _B(_M,
"mergeTable",5249)end)_R("game/modules/actNineYears/luckyEgg/ActNineYearsLuckEggSettlementCell",function(...)module(...,_SU
"BaseListViewCell",_PS)_B(_M,"ctor",1018)function initUI(a)a.panel=g.baseJsonUI:new(
"UI_activity_9years_luckGacha_settlement_cell")a:addChild(a.panel)a.Image_num=a.panel:getUIByName("Image_num")a.Label_num=a.
panel:getUIByName("Label_num")a.Image_icon1=a.panel:getUIByName("Image_icon1")a.Image_icon2=a.panel:getUIByName("Image_icon2"
)a.Image_icon3=a.panel:getUIByName("Image_icon3")a.Image_sunReward=a.panel:getUIByName("Image_sunReward")a.Image_luckReward=a
.panel:getUIByName("Image_luckReward")a.Image_add1=a.panel:getUIByName("Image_add1")a.Image_add2=a.panel:getUIByName(
"Image_add2")a.Label_des2_3=a.panel:getUIByName("Label_des2_3")g.util.addLabelStroke(a.Label_num,ccc3(0xec,0x5e,0))g.util.
addLabelStroke(a.Label_des2_3,ccc3(0xec,0x5e,0))end function setData(a,b,c)super.setData(a,b,c)a.reward=b["reward"]a.
luckReward=b["luckReward"]a.luckNum=b["lucky_num"]a.sunReward=b["sunReward"]a.Label_des2_3:setText(string.format("X%s",a.
luckNum))a.Label_num:setText(string.format(lang("shen_63"),c))a.Image_num:setVisible(b["num"]~=1)a:removeIcon()a:addIcon()end
function addIcon(a)for b=1,3 do a["_icon"..b]=g.priceIconFactory:createIconByTable(a.reward[b],g.priceTypeConst.TYPE_3,false,
g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a["Image_icon"..b]:addChild(a["_icon"..b])a["_icon"..b]:setAnchorPoint(ccp(.5,.5)
)a["_icon"..b]:setBgVisible(false)end a.sunRewardIcon=g.priceIconFactory:createIconByTable(a.sunReward[1],g.priceTypeConst.
TYPE_3,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a.Image_sunReward:addChild(a.sunRewardIcon)a.sunRewardIcon:
setAnchorPoint(ccp(.5,.5))a.luckRewardIcon=g.priceIconFactory:createIconByTable(a.luckReward[1],g.priceTypeConst.TYPE_3,true,
g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a.Image_luckReward:addChild(a.luckRewardIcon)a.luckRewardIcon:setAnchorPoint(ccp(
.5,.5))end function removeIcon(a)for b=1,3 do if a["_icon"..b]then a["_icon"..b]:removeFromParentAndCleanup(true)a["_icon"..b
]=nil end end if a.sunRewardIcon then a.sunRewardIcon:removeFromParentAndCleanup(true)a.sunRewardIcon=nil end if a.
luckRewardIcon then a.luckRewardIcon:removeFromParentAndCleanup(true)a.luckRewardIcon=nil end end end)_R(
"game/modules/actNineYears/luckyEgg/ActNineYearsLuckEggSettlementPanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"ActNineYearsLuckEggSettlementCell=_RM
"actNineYears.luckyEgg.ActNineYearsLuckEggSettlementCell"function ctor(a,b,c)super.ctor(a,b)a.rewards=c a:initLayout()a:
initData()a:setOutSideClose(true)end function initLayout(a)a.panel=g.baseJsonUI:new"UI_activity_9years_luckGacha_settlement"a
:addWidget(a.panel)a.Panel_effect=a.panel:getUIByName"Panel_effect"a._listView=ListViewWithBaseCellAdapter:new()a._listView:
regUI(a.panel:getUIByName"ListView_show",ActNineYearsLuckEggSettlementCell,300,25,1,446)end function initData(a)a._listView:
resetData(a.rewards or{})end function _sweepEnd(a)if a.rewards[a._dataLen]then g.util:performWithDelay(a,function()a:
_addData(a.rewards[a._dataLen])end,.1)end end function _addData(a,b)a._dataLen=(a._dataLen or 0)+1 if a._dataLen>2 then a.
_listView:addData(b,false)a._listView:jumpToPercent(100)else a._listView:addData(b)end a:_sweepEnd()end _B(_M,"dispose",224)
function getName(a)return g.panelNameConst.actNineYearsLuckEggSettlementPanel end end)_R(
"game/modules/actNineYears/memory/ActNineYearsMemoryBookItem",function(...)module(...,_SU"BaseUI",_PS)ActNineYearsProxy=_RM
"actNineYears.ActNineYearsProxy"JSONTAB={"UI_activity_9years_memory_jiniance_cell1",
"UI_activity_9years_memory_jiniance_cell2","UI_activity_9years_memory_jiniance_cell3",
"UI_activity_9years_memory_jiniance_cell4","UI_activity_9years_memory_jiniance_cell5",
"UI_activity_9years_memory_jiniance_cell6","UI_activity_9years_memory_jiniance_cell7",
"UI_activity_9years_memory_jiniance_cell8","UI_activity_9years_memory_jiniance_cell9"}function ctor(a,b)a.proxy=a:getProxy()a
.page=b a:initLayout()a:createMail()end function getProxy(a)return ActNineYearsProxy:ins()end _B(_M,"createInstance",239)
function initLayout(a)a.panel=g.baseJsonUI:new(JSONTAB[a.page])a:addChild(a.panel)a:setSize(a.panel:getSize())a.Label_1=a.
panel:getUIByName("Label_1")a.Label_2=a.panel:getUIByName("Label_2")a.panel:addEvent(a:createEventTable())a.panel:
addTouchBeginSoundMap(a:createTabSound())end function createMail(a)local b=g.mainData.userdata.uname or""local c=tonumber(g.mainData.
userdata.level)or 1 local d=tonumber(g.mainData.userdata.create_time)or g.timeManager:getServerTime()local e=g.timeUtil:getDateByTime(d)local f=math.floor((g.timeManager:
getServerTime()-d)/(24*3600))local h=type(g.mainData.actNineYearsData.book)=="table"and g.mainData.actNineYearsData.book or{history_fight_force=0,hero_level=1,copy_num=0,dota_num=0,arena_top=0,war_num=0,war_best=0,fight_force_rate=0,cross_guild_enter=0,cross_guild_time=0,cross_guild_name=""}local i=g.util.convertNumToShortStr(tonumber(h.
history_fight_force)or 0)local j={{string.format(lang("translate_4448"),e.year,e.month,e.day,f),""},{lang("ui_5057"),string.
format(lang("translate_4449"),c)},{lang("ui_5035"),string.format(lang("translate_4450"),h.hero_level)},{string.format(lang(
"translate_4451"),h.copy_num),lang("ui_5032")},{lang("ui_5019"),string.format(lang("translate_4452"),h.dota_num)},{lang(
"ui_5007"),string.format(lang("translate_4453"),h.arena_top)},{lang("translate_4454"),""},{lang("ui_5033"),string.format(
lang("translate_4455"),h.war_num,h.war_best)},{string.format(lang("translate_4456"),h.fight_force_rate),string.format(lang(
"translate_4457"),i)},}local k=g.timeUtil:getDateByTime(h.cross_guild_enter)local l=h.cross_guild_time if tonumber(h.
cross_guild_enter)>0 then j[7][1]=string.format(lang("translate_4458"),k.year,k.month,k.day,h.cross_guild_name,l)end a.
Label_1:setText(j[a.page][1])a.Label_2:setText(j[a.page][2])end function createTabSound(a)local b={}if a.page==9 then b[
"Button_card"]=g.soundConst.SOUND_UI_NORMAL_CLICK end return b end function createEventTable(a)local b={}if a.page==9 then b[
"Button_card"]=function()local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_9YEARS):getRowById(1)local c=b.item_id if g
.mainData.actNineYearsData:getMemoryBookReceive()then return g.alertSuspend:showAlert(lang("activity_binding_reward"))end a.
proxy:getBookReward()end end return b end _B(_M,"dispose",224)end)_R(
"game/modules/actNineYears/memory/ActNineYearsMemoryBookPanel",function(...)module(...,_SU"BasePanel",_PS)
ActNineYearsMemoryBookItem=_RM"actNineYears.memory.ActNineYearsMemoryBookItem"ActNineYearsProxy=_RM
"actNineYears.ActNineYearsProxy"RES_CONST={"jiniance1","jiniance2","jiniance3","jiniance4","jiniance5","jiniance6",
"jiniance7","jiniance8","jiniance9"}MAX=9 function ctor(a)super.ctor(a)a.page=1 a.isRight=true a.touch=true a.aniList={}a:
initlayout()a:openCard()end function initlayout(a)a.layout=g.baseJsonUI:new("UI_activity_9years_memory_jiniance")a:addWidget(
a.layout)a:setBlackBg()a.Panel_ani=a.layout:getUIByName("Panel_ani")a.Panel_ui=a.layout:getUIByName("Panel_ui")a.layout:
addEvent(a:createEventTable())a.layout:addTouchBeginSoundMap(a:createTabSound())end function openCard(a)a.Panel_ani:
removeAllChildrenWithCleanup(true)a.Panel_ani:removeAllNodes()for b,c in pairs(a.aniList)do c:setVisible(false)end local
function d()if a.aniList[a.page]then a.aniList[a.page]:setVisible(true)else local b=ActNineYearsMemoryBookItem:new(a.page)
local c=b:getContentSize()b:setPosition(ccp(-c.width/2,-c.height/2))a.Panel_ui:addChild(b,2)a.aniList[a.page]=b end a.touch=
true end if not a.isRight then d()else g.assetManager:loadRes("holidayCard/"..RES_CONST[a.page])AudioEngine.playEffectByID(g.
soundConst.SOUND_ACT_HOLIDAY_OPEN)local e=g.uiEffectUtil:playArmature(RES_CONST[a.page],RES_CONST[a.page],ccp(0,0),0,a.
Panel_ani,0,d)end end function createTabSound(a)local b={}b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_CLICK b[
"Button_left"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_right"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function
createEventTable(a)local b={}b["Button_close"]=function()a:close()end b["Button_left"]=function()if a.page>1 then a.isRight=
false a:changePage(-1)end end b["Button_right"]=function()if a.page<MAX then a.isRight=true a:changePage(1)end end return b
end function changePage(a,b)if not a.touch then return end a.touch=false a.page=a.page+b a:openCard()end function getName(a)
return g.panelNameConst.actNineYearsMemoryBookPanel end function removeRes(a)for b=1,MAX do g.assetManager:removeRes(
"holidayCard/"..RES_CONST[b])end end function dispose(a)super.dispose(a)a:removeRes()end end)_R(
"game/modules/actNineYears/memory/ActNineYearsMemoryCardItem",function(...)module(...,_SU"BaseUI",_PS)ActNineYearsProxy=_RM
"actNineYears.ActNineYearsProxy"_B(_M,"ctor",2202)function getProxy(a)return ActNineYearsProxy:ins()end _B(_M,
"createInstance",239)function initLayout(a)a.panel=g.baseJsonUI:new("UI_activity_9years_memory_heka")a:addChild(a.panel)a:
setSize(a.panel:getSize())a.ListView_show=a.panel:getUIByName("ListView_show")a.panel:addEvent(a:createEventTable())a.panel:
addTouchBeginSoundMap(a:createTabSound())end function createMail(a)local b=g.mainData.userdata.uname local c=g.mainData.
userdata.create_time local d=g.timeUtil:getDateByTime(c)local e=math.floor((g.timeManager:getServerTime()-c)/(24*3600))local
f={}f[1]=lang("translate_4459")f[2]=lang("translate_4460")f[3]=lang("translate_4461")f[4]=lang("translate_4462")f[5]=lang(
"translate_4463")f[6]=lang("translate_4464")f[7]=lang("translate_4465")f[8]=lang("translate_4466")f[9]=lang("translate_4467")
local h=18 local i=10 local j={h+i,h*2+i,h*4+i,h*3+i,h*3+i,h*3+i,h*2+i,h+i,h}for k,l in ipairs(f)do a:_createTitle(l,j[k])end
end function _createTitle(a,b,c)local d={["type"]=1,["fontSize"]=14,["isStroke"]=false,["StrokeSize"]=1,["StrokeColor"]=ccc3(
0,0,0)}local e,f=g.richTextUtil:hypertextToTable(b)local h=g.richTextUtil:createRichTextFromTable(e,CCSize(580,c),d)h:
setAnchorPoint(CCPoint(0.5,0.5))a.ListView_show:pushBackCustomItem(h)end _B(_M,"createTabSound",3357)function
createEventTable(a)local b={}b["Button_get"]=function(...)local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_9YEARS):
getRowById(1)local c=b.card_reward if g.mainData.actNineYearsData:getMemoryCardReceive()then return g.alertSuspend:showAlert(
lang("activity_binding_reward"))end a.proxy:getCardReward()end b["Button_close"]=function(...)sendNotification(g.noteConst.
NOTE_NINE_YERAS_CARD_CLOSE)end return b end _B(_M,"dispose",224)end)_R(
"game/modules/actNineYears/memory/ActNineYearsMemoryCardPanel",function(...)module(...,_SU"BasePanel",_PS)
ActNineYearsMemoryCardItem=_RM"actNineYears.memory.ActNineYearsMemoryCardItem"ActNineYearsProxy=_RM
"actNineYears.ActNineYearsProxy"RES_CONST={ARM_PATH="spineRes/holidayCard",ARMATURE_URL="holidayCard/holidayCard9_open",}_B(
_M,"ctor",1763)function addNoter(a)regNotification(g.noteConst.NOTE_NINE_YERAS_CARD_CLOSE,a.closeCard,a)end function
removeNoter(a)removeNotification(g.noteConst.NOTE_NINE_YERAS_CARD_CLOSE,a)end _B(_M,"getSpineSprite",7019,"playEffect",7392)
function initlayout(a)a.layout=g.baseJsonUI:new("UI_activity_9years_memory_heka_main")a:addWidget(a.layout)a:setBlackBg()a.
spineSprite={}a.Panel_ani=a.layout:getUIByName("Panel_ani")a.Panel_effect=a.layout:getUIByName("Panel_effect")a.
Panel_effect_up=a.layout:getUIByName("Panel_effect_up")a.Button_click=a.layout:getUIByName("Button_click")a.Button_click:
setVisible(false)a.Button_click:setTouchEnabled(false)local function b()a:getSpineSprite("holidayCard9_standby","LIHUI",true,
nil,a.Panel_ani)a:playEffect(0.1,"holidayCard9_standby_effect","holidayCard9_standby_effect",true,a.Panel_effect)a.
Button_click:setVisible(true)a.Button_click:setTouchEnabled(true)end a:getSpineSprite("holidayCard9_begin","LIHUI",false,b,a.
Panel_ani)a:playEffect(0.1,"holidayCard_begin_effect","holidayCard_begin_effect",true,a.Panel_effect)AudioEngine.
playEffectByID(g.soundConst.SOUND_ACT_HOLIDAY_APPEAR)a.layout:addEvent(a:createEventTable())a.layout:addTouchBeginSoundMap(a:
createTabSound())end function openCard(a)a.Button_click:setVisible(false)a.Button_click:setTouchEnabled(false)a.Panel_ani:
removeAllChildrenWithCleanup(true)a.Panel_effect:removeAllChildrenWithCleanup(true)a.Panel_effect_up:
removeAllChildrenWithCleanup(true)a.Panel_effect:setZOrder(2)a:playEffect(1/60*6,"holidayCard_open_effect_yanhua",
"holidayCard_open_effect_yanhua",false,a.Panel_effect)local function b()a.Panel_ani:removeAllChildrenWithCleanup(true)a.
Panel_ani:removeAllNodes()a.card=ActNineYearsMemoryCardItem:new()a.card:setAnchorPoint(CCPoint(0.5,0.5))a.card:setPosition(
ccp(-20,8))a.Panel_ani:addChild(a.card,2)g.uiEffectUtil:playFloat(a.card,ccp(0,-10),ccp(0,10),1)a:playEffect(0.1,
"holidayCard9_standby2_effect_up","holidayCard9_standby2_effect_up",true,a.Panel_effect_up)end g.assetManager:loadRes(
RES_CONST.ARMATURE_URL)AudioEngine.playEffectByID(g.soundConst.SOUND_ACT_HOLIDAY_OPEN)local c=g.uiEffectUtil:playArmature(
"holidayCard9_open","holidayCard9_open",ccp(0,0),0,a.Panel_ani,0,b)local d=c:getBone("heka")local e=
ActNineYearsMemoryCardItem:new()e:setPosition(ccp(0,-466))d:addDisplay(e,0)end function closeCard(a)a.card:setVisible(false)a
.Panel_effect_up:removeAllChildrenWithCleanup(true)a:getSpineSprite("holidayCard9_close","LIHUI",false,function(...)a:close()
end,a.Panel_ani)end _B(_M,"createTabSound",1929,"createEventTable",2751)function getName(a)return g.panelNameConst.
actNineYearsMemoryCardPanel end _B(_M,"removeRes",831,"dispose",1766)end)_R(
"game/modules/actNineYears/memory/ActNineYearsMemoryItem",function(...)module(...,_SU"BaseUI",_PS)LessTimeLabelAdapter=_RU
"LessTimeLabelAdapter"ActNineYearsProxy=_RM"actNineYears.ActNineYearsProxy"function ctor(a,b)super.ctor(a,b)a:initUI()a:
initData()end function initUI(a)a.panel=g.baseJsonUI:new("UI_activity_9years_memory")a:addChild(a.panel)a.lb_time=a.panel:
getUIByName("Label_activityTime")a.label_time=a.panel:getUIByName("Label_time")g.util.addLabelStrokeHex(a.label_time,"940d12"
,1)g.util.addLabelStrokeHex(a.lb_time,"940d12",1)a._timeAdapter=LessTimeLabelAdapter:new()a._timeAdapter:regInfo(a.lb_time,a.
timeChangeCallback,a,a.timeEndCallback,a)a.Button_jiniance=a.panel:getUIByName("Button_jiniance")a.Button_heka=a.panel:
getUIByName("Button_heka")g.uiEffectUtil:playArmature("activity_9years_memoryBook","activity_9years_memoryBook",ccp(0,0),0,a.
Button_jiniance,0)g.uiEffectUtil:playArmature("activity_9years_memoryHeka","activity_9years_memoryHeka",ccp(0,0),0,a.
Button_heka,0)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end function initData(a)
local b=g.timeManager:getServerTime()local c=g.festivalManager:getDb(g.festivalConst.ACTIVITY_9YEARS)local d=c.endTime-c:
getRowById(1).exchange_days a._timeAdapter:setLessTime(d-b)end _B(_M,"timeChangeCallback",1610)function createTabEvent(a)
local b={}b["Button_jiniance"]=function()g.moduleManager.open(g.panelNameConst.actNineYearsMemoryBookPanel)end b[
"Button_heka"]=function()g.moduleManager.open(g.panelNameConst.actNineYearsMemoryCardPanel)end return b end function
createTabSound(a)local b={}b["Button_jiniance"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_heka"]=g.soundConst.
SOUND_UI_NORMAL_CLICK return b end function dispose(a)a._timeAdapter:dispose()super.dispose(a)end _B(_M,"createInstance",239)
end)_R("game/modules/actNineYears/recharge/ActNineYearsRechargeCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ActNineYearsRechargeProxy=_RM"actNineYears.recharge.ActNineYearsRechargeProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"RewardCell=_RM"reward.cell.RewardItem2"function ctor(a)super.ctor(a)a.proxy=
ActNineYearsRechargeProxy:ins()a:initLayout()end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_9years_totalRecharge_cell")a:addChild(a.panel)a.Image_unfinished=a.panel:getUIByName("Image_unfinished")a.
Image_received=a.panel:getUIByName("Image_received")a.Button_get=a.panel:getUIByName("Button_get")a.Label_title=a.panel:
getUIByName("Label_title")a.Label_progress=a.panel:getUIByName("Label_progress")a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_reward"),nil,60,5,1,60)a._listView:regCellCreater(function()local b=a.
_listView:getCellByCellTypeFromPool("RewardCell")if b~=nil then return b end b=RewardCell:new(2)b:setCellType("RewardCell")
return b end,a)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())g.util.addLabelStroke(a.
Label_title,ccc3(0x8f,0x22,0x65))g.util.addLabelStroke(a.Label_progress,ccc3(0x8f,0x22,0x65))end function setData(a,b,c)super
.setData(a,b,c)a.total_recharge_num=a.proxy:getTotalRechargeNum()a.rechargeReward=a.proxy:getReChargeReward()a.Label_title:
setText(b["charge_reward_des"])a.Label_progress:setText(string.format("%s/%s",a.total_recharge_num*10,b["total_topUp"]*10))a.
_listView:resetData(b.charge_reward_content)a.Image_unfinished:setVisible(false)a.Image_received:setVisible(false)a.
Button_get:setVisible(false)if a.total_recharge_num<b["total_topUp"]then a.Image_unfinished:setVisible(true)elseif a.
rechargeReward[tostring(b["id"])]then a.Image_received:setVisible(true)else a.Button_get:setVisible(true)end end function
createTabEvent(a)local b={}b["Button_get"]=function()a.proxy:getReward()end return b end _B(_M,"createTabSound",1945,
"dispose",1270)end)_R("game/modules/actNineYears/recharge/ActNineYearsRechargeItem",function(...)module(...,_SU"BaseUI",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActNineYearsRechargeCell=_RM"actNineYears.recharge.ActNineYearsRechargeCell"ActNineYearsRechargeProxy=_RM
"actNineYears.recharge.ActNineYearsRechargeProxy"function ctor(a,b)super.ctor(a,b)a.proxy=ActNineYearsRechargeProxy:ins()a:
initLayout()a:initData()end function initLayout(a)a.panel=g.baseJsonUI:new("UI_activity_9years_totalRecharge")a:addChild(a.
panel)a._listView=ListViewWithBaseCellAdapter:new()a._listView:regUI(a.panel:getUIByName("ListView_show"),
ActNineYearsRechargeCell,128,10,1,516)a.Label_time=a.panel:getUIByName("Label_time")a.lb_time=a.panel:getUIByName(
"Label_activityTime")a._timeAdapter=LessTimeLabelAdapter:new()a._timeAdapter:regInfo(a.lb_time,a.timeChangeCallback,a,a.
timeEndCallback,a)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())g.util.addLabelStroke(
a.Label_time,ccc3(0xad,0x2f,0x12))g.util.addLabelStroke(a.lb_time,ccc3(0xad,0x2f,0x12))end _B(_M,"timeChangeCallback",1610)
function initData(a)local b=g.timeManager:getServerTime()local c=g.festivalManager:getDb(g.festivalConst.ACTIVITY_9YEARS)
local d=c.endTime-c:getRowById(1).exchange_days a._timeAdapter:setLessTime(d-b)a:refreshUI()end function refreshUI(a)a.
_listView:resetData(a.proxy.listData)end _B(_M,"createTabEvent",3724)function dispose(a)a._timeAdapter:dispose()a._listView:
dispose()super.dispose(a)end _B(_M,"createTabSound",1972,"createInstance",239)end)_R(
"game/modules/actNineYears/recharge/ActNineYearsRechargeProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951)
function ctor(a)super.ctor(a)a:getDbdata()local b=g.mainData.actNineYearsData.login_info local c=g.mainData.actNineYearsData.
login_info end function getDbdata(a)local b=g.databaseManager.act9yearsTotalRechargeReader:getAllIds()a.listData={}for c,d in
ipairs(b)do a.listData[c]=g.databaseManager.act9yearsTotalRechargeReader:getRowById(d)end return a.listData end function
getTotalRechargeNum(a)return g.mainData.actNineYearsData.total_recharge_num end function getReChargeReward(a)return g.
mainData.actNineYearsData.recharge_reward end function getReward(a,b)local c=function(c,d)a:onGetReward(c,b)end g.network:
sendMsg(g.netConst.CS_ACTIVITY_9YEARS_RECVTOTALRECHARGEREWARD,c)end _B(_M,"onGetReward",5483)function getAllLoginReward(a)
local b=a:getReChargeReward()local c={}for d,e in ipairs(a.listData)do if not b[tostring(d)]and a:getTotalRechargeNum()>=e[
"total_topUp"]then c=a:mergeTable(c,e["charge_reward_content"])b[tostring(d)]=true end end g.rewardManager:addRewardsByFixTb(
c,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c,true)sendNotification(g.noteConst.
NOTE_NINE_YERAS_ITEM_REFRESH)sendNotification(g.noteConst.NOTE_NINE_YERAS_RED_POINT_REFRESH,g.actNineYearsConst.
ACTIVITY_NINE_RECHARGE)end _B(_M,"mergeTable",5249)end)

_R("game/modules/actNineYears/luckyEgg/ActNineYearsLuckEggBatchBuyPanel",function(...)
module(..., seeall("ui.BatchBuyPanel"), package.seeall)
ActEightYearsProxy = require("game.modules.activity.actEightYears.ActEightYearsProxy")
function ctor(self, options, args)
if type(args)~="table"or type(args.ticketCost)~="table"then super.super.ctor(self)self:close()return end self.proxy = ActEightYearsProxy:ins()
self.curBuyTicket = args.curBuyTicket
self.ticketCost = args.ticketCost
local cost = args.ticketCost
local maxNum = #args.ticketCost
local have_num = g.mainData.bagData:getNumByTempId(cost[1][1])
local rewardData = g.mainData.actEightYearsData.luckEggData:eggUseTicket()
self._id = rewardData[1]
self._canBuyNum = maxNum - self.curBuyTicket
self._priceType = cost[1][1]
self._priceNum = cost[self.curBuyTicket + 1][3]
self._priceId = args.priceId or 0
self._rewardData = rewardData
self._notLimit = maxNum - self.curBuyTicket
self._itemType = rewardData[1]
self._itemTid = rewardData[2]
self._itemNum = rewardData[3]
self.flag = args.flag
self:init()
end
function initPanelData(self)
super.initPanelData(self)
end
function setTodayBuyLabel(self)
if self._canBuyNum == -1 then
self.label_today:setVisible(false)
else
self.label_today:setVisible(true)
self.label_today:setText(string.format(lang("can_buy_times"), self._canBuyNum))
end
end
function getBuyNums(self)
local num = 0
local totalCost = 0
local _, money = g.spendManager:checkIsEnoughByInfo(self._priceType, 0, false)
for i, v in ipairs(self.ticketCost) do
if i > self.curBuyTicket and (money - totalCost) >= v[3] then
totalCost = totalCost + v[3]
num = num + 1
end
end
return num, totalCost
end
function getCostByNums(self, buyNum)
local totalCost = 0
local tag = 0
for i, v in ipairs(self.ticketCost) do
if i > self.curBuyTicket and tag < buyNum then
tag = tag + 1
totalCost = totalCost + v[3]
end
end
return totalCost
end
function buy(self)
local num = self._pageNavigator:getCurrentPage()
local buyNum, totalCost = self:getBuyNums()
local cost = self:getCostByNums(num)
if buyNum <= 0 then
return g.alertSuspend:showAlert(lang("world_team_23"))
end
if self:getBuyTimes() <= 0 then
return g.alertSuspend:showAlert(lang("boss_33"))
end
self.proxy:sendBuyTicket(self._id, num, cost, function()
self:close()
end)
end
function setPriceStatus(self,currentnum)
super.setPriceStatus(self, currentnum)
local totalCost = self:getCostByNums(currentnum)
self.label_costNum:setText(totalCost)
end
function getName(self)
return g.panelNameConst.actNineYearsLuckEggBatchBuyPanel
end
end)
