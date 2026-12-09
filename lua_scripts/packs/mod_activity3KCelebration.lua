local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=
_P.rm local _RU=_P.ru _R("game/modules/activity3KCelebration/Activity3KCelebrationChestPanel",function(...)module(...,_SU
"BasePanel",_PS)function ctor(a,b,c)super.ctor(a,b) if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.initData=c a:initPanel()a:setOutSideClose(true)end function initPanel(a)
a.panel=g.baseJsonUI:new("UI_activity_3KCelebration_BoxReward")a:addWidget(a.panel)a.scoreLab=a.panel:getUIByName(
"Label_score")a.rewardPnl=a.panel:getUIByName("Panel_reward")local b=a.initData a.scoreLab:setText(b.score)local c=#b.reward
local d=-(c*100+(c-1)*5)/2+50 for e,f in ipairs(b.reward)do local h=g.priceIconFactory:createIconByTable(f,g.priceTypeConst.
TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a.rewardPnl:addChild(h)h:setPosition(ccp(d+(e-1)*105-50,-50))end end
function getName(a)return g.panelNameConst.activity3KCelebrationChestPanel end _B(_M,"clear",221)end)_R(
"game/modules/activity3KCelebration/Activity3KCelebrationExchangeItem",function(...)module(...,_SU"BaseListViewCell",_PS)
activity3KCelebrationData=g.mainData.activity3KCelebrationData ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
Activity3KCelebrationPlusItem=_RM"activity3KCelebration.Activity3KCelebrationPlusItem"activity3KCelebrationProxy=_RM(
"activity3KCelebration.Activity3KCelebrationProxy"):ins()UIEffectUtil=_RU"UIEffectUtil"_B(_M,"ctor",152)function initLayout(a
)a.panel=g.baseJsonUI:new("UI_activity_3KCelebration_exchange")a:addChild(a.panel)a:setSize(a.panel:getSize())a.getBtn=a.
panel:getUIByName("Button_get")a.numLab=a.panel:getUIByName("Label_number")local b=a.panel:getUIByName("ListView_main")local
c=ListViewWithBaseCellAdapter:new()c:regUI(b,Activity3KCelebrationPlusItem,110,0,1,100)a.rewardLVA=c a.panel:addEvent(a:
createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())end function setData(a,b,c)super.setData(a,b,c)a.index=c
local d=activity3KCelebrationData:getSData()a.numLab:setText(string.format("%d/%d",b.gotten,d.exchange_times[c]))local e=d[
string.format("exchange_price%d",c)]local f={}for h,i in ipairs(e)do table.insert(f,i)end table.insert(f,d[string.format(
"exchange_reward%d",c)][1])a.rewardLVA:resetData(f)a.rewardLVA:getCellByIndex(#e):setState(2)a.rewardLVA:getCellByIndex(#e+1)
:setState(3)if g.costManager:isCostEnoughByList(e)and b.gotten<d.exchange_times[c]then a.getBtn:setTouchEnabled(true)g.util:
shader(a.getBtn,0)else a.getBtn:setTouchEnabled(false)g.util:shader(a.getBtn,1,true)end end _B(_M,"createTabSound",1945)
function createEventTable(a)local b={}b["Button_get"]=function()activity3KCelebrationProxy:exchange(a.index)end return b end
_B(_M,"clearData",222,"dispose",1410)end)_R("game/modules/activity3KCelebration/Activity3KCelebrationPanel",function(...
)module(...,_SU"BasePanel",_PS)TabButtonList=_RU"TabButtonList"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
Activity3KCelebrationTaskItem=_RM"activity3KCelebration.Activity3KCelebrationTaskItem"Activity3KCelebrationSignItem=_RM
"activity3KCelebration.Activity3KCelebrationSignItem"Activity3KCelebrationExchangeItem=_RM
"activity3KCelebration.Activity3KCelebrationExchangeItem"activity3KCelebrationData=g.mainData.activity3KCelebrationData
activity3KCelebrationProxy=_RM("activity3KCelebration.Activity3KCelebrationProxy"):ins()LessTimeLabelAdapter2=_RU
"LessTimeLabelAdapter2"ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"UIEffectUtil=_RU"UIEffectUtil"function
ctor(a,b,c)super.ctor(a,b)local d=function(...)a:loadRes()a:initPanel()a:regNote()end if activity3KCelebrationData.isok then
activity3KCelebrationProxy:resetTaskData(d)else activity3KCelebrationProxy:checkDataAvialable(function(...)
activity3KCelebrationData:regAll()d()end)end end function initPanel(a)a._resourcesUI=ResourcesFreeCombineUI:new()a.
_resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.EXECUTION})a:addChild(a._resourcesUI)a.
actTime={}a.typeMap={}a.panel=g.baseJsonUI:new("UI_activity_3KCelebration_main")a:addWidget(a.panel)a.titleImg=a.panel:
getUIByName("Image_word")a.titleBgImg=a.panel:getUIByName("Image_deco1")a.actTime.timeDes=a.panel:getUIByName(
"Label_deadline1")a.actTime.timeLab=a.panel:getUIByName("Label_deadline2")a.refreshDes=a.panel:getUIByName("Label_refreshDes"
)a.taskLimit=a.panel:getUIByName("Label_task_limit")a.progressLab=a.panel:getUIByName("Label_progress")a.starLab=a.panel:
getUIByName("Label_starNum")a.boxImg=a.panel:getUIByName("Image_box")a.chestPnl=a.panel:getUIByName("Panel_chest")a.
requireStarLab=a.panel:getUIByName("Label_requireStar")a.progressBar=a.panel:getUIByName("ProgressBar_progress")a.starProLab=
a.panel:getUIByName("Label_progress")a.redP1=a.panel:getUIByName("Image_red1")a.redP2=a.panel:getUIByName("Image_red2")a.
chestArm=UIEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,0),0,a.boxImg)local b={}b[1]={Activity3KCelebrationTaskItem,870
,140}b[2]={Activity3KCelebrationSignItem,870,140}b[3]={Activity3KCelebrationExchangeItem,870,165}local c=
activity3KCelebrationData:getSData()a.titleImg:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,c.title))a.
titleBgImg:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,c.background))a.refreshDes:setText(string.format(
lang("translate_1887"),c.hour/3600))a.typeLVA={}a.typeLV={}for d=1,3 do local e=a.panel:getUIByName("ListView_type"..d)local
f=ListViewWithBaseCellAdapter:new()f:regUI(e,b[d][1],b[d][3],5,1,b[d][2])a.typeLV[d]=e a.typeLVA[d]=f end a.tabBtns={}local h
={}for i=1,3 do local j=a.panel:getUIByName("Button_activity"..i)h[j]=function()a:tabButtonHandler(i)end a.tabBtns[i]=j end a
.tabButtonList=TabButtonList:new()a.tabButtonList:setButtons(h)a.tabButtonList:setAllDefaultSound(g.soundConst.
SOUND_UI_NORMAL_TABBUTTON)a.tabButtonList:setDefaultSelect(a.tabBtns[1])a:tabButtonHandler(1)a.panel:addEvent(a:
createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.actTime.actTimer=LessTimeLabelAdapter2:new()a.actTime.
actTimer:regInfo(a.actTime.timeLab,a.actTimerFunc,a,a.actTimerComplete,a)a:refreshTimer()g.util.addLabelStrokeHex(a.actTime.
timeDes,"011200",1)g.util.addLabelStrokeHex(a.actTime.timeLab,"011200",1)g.util.addLabelStrokeHex(a.starLab,"011200",1)g.util
.addLabelStrokeHex(a.progressLab,"011200",1)g.util.addLabelStrokeHex(a.requireStarLab,"011200",1)g.util.addLabelStrokeHex(a.
taskLimit,"000000",1)end function actTimerFunc(a,b)local c=g.timeUtil:getTimeStringLongTime(b)a.actTime.timeLab:setText(c)end
function actTimerComplete(a)a:refreshTimer()end function refreshTimer(a)local b=activity3KCelebrationData:getActPhase()local
c=activity3KCelebrationData:getBaseSData()local d=g.timeManager:getServerTime()if b==1 then a.actTime.timeDes:setText(lang(
"ui_1723"))a.actTime.actTimer:setLessTime(c.startTime+c:getRowById(1).login_num*24*3600-d)elseif b==2 then a.actTime.timeDes:
setText(lang("dzj_str_27"))a.actTime.actTimer:setLessTime(c.endTime-d)else a.actTime.timeDes:setText(lang("newYear_5"))a.
actTime.timeLab:setText("")end end _B(_M,"createTabSound",1920)function createEventTable(a)local b={}b["Button_back"]=
function()a:close()end b["Panel_chest"]=function()local a=activity3KCelebrationData:getSData()local b=
activity3KCelebrationData.score local c=a.box[activity3KCelebrationData.chestIndex]or 0 local d=a.box[
activity3KCelebrationData.chestIndex+1]or c if b<d then g.moduleManager.open(g.panelNameConst.activity3KCelebrationChestPanel
,{score=d,reward=a[string.format("box%d",activity3KCelebrationData.chestIndex+1)]})else if a.box[activity3KCelebrationData.
chestIndex+1]then activity3KCelebrationProxy:openChest()else g.alertSuspend:showAlert(lang("translate_1888"))end end end
return b end function tabButtonHandler(a,b)a.type=b a:refreshPanel()end function refreshPanel(a)local b=
activity3KCelebrationData:getSData()local c=activity3KCelebrationData.score a.starLab:setText(activity3KCelebrationData.score
)local d=b.box[activity3KCelebrationData.chestIndex]or 0 local e=b.box[activity3KCelebrationData.chestIndex+1]or d a.
progressLab:setText(string.format("%d/%d",c,e))a.requireStarLab:setText(string.format(lang("translate_1889"),e))if b.box[
activity3KCelebrationData.chestIndex+1]then a.progressBar:setPercent((c-d)/(e-d)*100)else a.progressBar:setPercent(100)end if
c<e then a.boxImg:loadTexture(string.format("%sbox/public_box_4_close.png",g.resPathConst.PublicSource))a.chestArm:
setVisible(false)else if b.box[activity3KCelebrationData.chestIndex+1]then a.boxImg:loadTexture(string.format(
"%sbox/public_box_4_full.png",g.resPathConst.PublicSource))a.chestArm:setVisible(true)else a.boxImg:loadTexture(string.
format("%sbox/public_box_4_open.png",g.resPathConst.PublicSource))a.chestArm:setVisible(false)end end for f=1,3 do if f==a.
type then a.typeLV[f]:setVisible(true)else a.typeLV[f]:setVisible(false)end end if a.type==1 then local h={}local i=0 local j
=b.number for k,l in ipairs(activity3KCelebrationData.taskData)do table.insert(h,l)i=i+1 if i>=j then break end end a.typeLVA
[1]:resetData(h)a.tTaskData=h a.taskLimit:setVisible(true)a.taskLimit:setText(string.format(lang("translate_1890"),#h,b.
number))else a.taskLimit:setVisible(false)if a.type==2 then local m={}for n,o in ipairs(activity3KCelebrationData.
rechargeData)do table.insert(m,o)end if activity3KCelebrationData:getActPhase()==1 then if activity3KCelebrationData.signIn
then table.insert(m,{isSignIn=true})else table.insert(m,1,{isSignIn=true})end end a.typeLVA[2]:resetData(m)else a.typeLVA[3]:
resetData(activity3KCelebrationData.exchangeData)end end a:refreshRedP()end function refreshRedP(a)a.redP1:setVisible(
activity3KCelebrationData.redPoints.taskRedP:getState())a.redP2:setVisible(activity3KCelebrationData.redPoints.rechargeRedP:
getState())end function getName(a)return g.panelNameConst.activity3KCelebrationPanel end function regNote(a)regNotification(g
.noteConst.NOTE_ACT_3KCELEBRATION_PANEL_REFRESH,a.refreshPanel,a)end function removeNote(a)removeNotification(g.noteConst.
NOTE_ACT_3KCELEBRATION_PANEL_REFRESH,a)end _B(_M,"loadRes",618,"removeRes",627)function clear(a)a._resourcesUI:dispose()a:
removeRes()a:removeNote()a.actTime.actTimer:dispose()for b=1,3 do a.typeLVA[b]:dispose()end super.clear(a)end end)_R(
"game/modules/activity3KCelebration/Activity3KCelebrationPlusItem",function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M,
"ctor",1019)function initlayout(a)a.panel=g.baseJsonUI:new("UI_activity_3KCelebration_cell")a:addChild(a.panel)a.itemPnl=a.
panel:getUIByName("Panel_item")a.plusImg=a.panel:getUIByName("Image_plus")a.equalImg=a.panel:getUIByName("Image_equal")end
_B(_M,"setData",7057,"setState",5866,"dispose",224)end)_R("game/modules/activity3KCelebration/Activity3KCelebrationProxy",
function(...)module(...,_SC"BaseProxy",_PS)activity3KCelebrationData=g.mainData.activity3KCelebrationData _B(_M,"ins",951)
function ctor(a)super.ctor(a)a.act3kCostChoose=false end function essentialData(a)return{g.mainData.activity3KCelebrationData
}end function resetTaskData(a,b)g.network:sendMsg(g.netConst.CS_ACT_3K_CELEBRATION_GETINFO,function(c,d)a:onResetTaskData(c,b
)end,{})end function onResetTaskData(a,b,c)activity3KCelebrationData:setTaskData(b.taskData)c()end function refreshTask(a,b,c
)if not activity3KCelebrationData:checkFuncEnable()then return end local d=activity3KCelebrationData:getSData()cost=g.util.
getYByX(d.gold_fresh,activity3KCelebrationData.resetNum+1)[2]local e=g.databaseManager.act3KCTaskReader:getRowById(b.tid)
local f local h=e.type if h==4 or h==5 then f=1 else f=e.task_data end if b.data>=f then g.alertSuspend:showAlert(lang(
"translate_1885"))else if g.mainData.userdata:getGoldRecharge()<cost then g.alertSuspend:showAlert(lang("world_team_23"))else
if a.act3kCostChoose then g.network:sendMsg(g.netConst.CS_ACT_3K_CELEBRATION_REFRESH_TASK,function(d,e)a:onRefreshTask(d,b,c,
cost)end,{c-1,b.tid})else local i={title=lang("friend_20"),des=string.format(lang("translate_1710"),cost),choose=a.
act3kCostChoose,confirmFunc=function(d)a.act3kCostChoose=d g.network:sendMsg(g.netConst.CS_ACT_3K_CELEBRATION_REFRESH_TASK,
function(d,e)a:onRefreshTask(d,b,c,cost)end,{c-1,b.tid})end,}g.alertManager:showChooseAlert(i)end end end end function
onRefreshTask(a,b,c,d,e)activity3KCelebrationData.resetNum=activity3KCelebrationData.resetNum+1 g.mainData.userdata:
delGoldRecharge(e)sendNotification(g.noteConst.NOTE_ACT_3KCELEBRATION_PANEL_REFRESH)end function donate(a,b,c)if not
activity3KCelebrationData:checkFuncEnable()then return end local d=g.databaseManager.act3KCTaskReader:getRowById(b.tid)if not
g.costManager:isCostEnoughByList(d.task_item)then g.alertSuspend:showAlert(lang("dzj_str_11"))else g.network:sendMsg(g.
netConst.CS_ACT_3K_CELEBRATION_DONATE,function(d,e)a:onDonate(d,b,c)end,{c-1,b.tid})end end function onDonate(a,b,c,d)g.
alertSuspend:showAlert(lang("translate_1716"))end function buyTask(a,b,c)if not activity3KCelebrationData:checkFuncEnable()
then return end local d=g.databaseManager.act3KCTaskReader:getRowById(b.tid)local e=d.discount[1]if g.mainData.userdata:
getGoldRecharge()<e then g.alertSuspend:showAlert(lang("world_team_23"))else g.network:sendMsg(g.netConst.
CS_ACT_3K_CELEBRATION_BUY_TASK,function(d,f)a:onBuyTask(d,b,c,e)end,{c-1,b.tid})end end function onBuyTask(a,b,c,d,e)g.
mainData.userdata:delGoldRecharge(e)local f=g.databaseManager.act3KCTaskReader:getRowById(c.tid)g.rewardListInfoManager:
showInfo(f.task_item)g.rewardManager:addRewardsByFixTb(f.task_item,false)end function completeTask(a,b,c)if not
activity3KCelebrationData:checkFuncEnable(2)then return end g.network:sendMsg(g.netConst.CS_ACT_3K_CELEBRATION_COMPLETE_TASK,
function(d,e)a:onCompleteTask(d,b,c)end,{c-1,b.tid})end function onCompleteTask(a,b,c,d)local e=g.databaseManager.
act3KCTaskReader:getRowById(c.tid)if next(e.reward)then g.rewardManager:addRewardsByFixTb(e.reward,false)g.
rewardListInfoManager:showInfo(e.reward)end activity3KCelebrationData.score=activity3KCelebrationData.score+e.jifen g.
alertSuspend:showAlert(string.format(lang("translate_1886"),e.jifen))activity3KCelebrationData.redPoints.taskRedP:
refreshState()activity3KCelebrationData.redPoints.chestRedP:refreshState()sendNotification(g.noteConst.
NOTE_ACT_3KCELEBRATION_PANEL_REFRESH)end function openChest(a)if not activity3KCelebrationData:checkFuncEnable(2)then return
end local b=activity3KCelebrationData:getSData()local c=activity3KCelebrationData.chestIndex+1 g.network:sendMsg(g.netConst.
CS_ACT_3K_CELEBRATION_OPEN_CHEST,function(b,d)a:onOpenChest(b,c)end,{b.box[c]})end function onOpenChest(a,b,c)local d=
activity3KCelebrationData:getSData()g.rewardListInfoManager:showInfo(d[string.format("box%d",c)])g.rewardManager:
addRewardsByFixTb(d[string.format("box%d",c)],false)activity3KCelebrationData.chestIndex=c activity3KCelebrationData.
redPoints.chestRedP:refreshState()sendNotification(g.noteConst.NOTE_ACT_3KCELEBRATION_PANEL_REFRESH)end function signIn(a)
local b=activity3KCelebrationData:getDayNum()g.network:sendMsg(g.netConst.CS_ACT_3K_CELEBRATION_SIGNIN,function(c,d)a:
onSignIn(c,b)end,{})end function onSignIn(a,b,c)local d=activity3KCelebrationData:getSData()local e=d[string.format(
"login_reward%d",c)]g.rewardListInfoManager:showInfo(e)g.rewardManager:addRewardsByFixTb(e,false)activity3KCelebrationData.
signIn=true activity3KCelebrationData.redPoints.rechargeRedP:refreshState()sendNotification(g.noteConst.
NOTE_ACT_3KCELEBRATION_PANEL_REFRESH)end function completeRecharge(a,b)if not activity3KCelebrationData:checkFuncEnable(2)
then return end local c=activity3KCelebrationData:getSData()g.network:sendMsg(g.netConst.
CS_ACT_3K_CELEBRATION_COMPLETE_RECHARGE,function(c,d)a:onCompleteRecharge(c,b)end,{c.recharge_level[b][1]})end function
onCompleteRecharge(a,b,c)local d=activity3KCelebrationData:getSData()local e=d[string.format("task_reward%d",c)]g.
rewardListInfoManager:showInfo(e)g.rewardManager:addRewardsByFixTb(e,false)activity3KCelebrationData.rechargeData[c].gotten=
activity3KCelebrationData.rechargeData[c].gotten+1 activity3KCelebrationData.redPoints.rechargeRedP:refreshState(
)sendNotification(g.noteConst.NOTE_ACT_3KCELEBRATION_PANEL_REFRESH)end function exchange(a,b)if not activity3KCelebrationData
:checkFuncEnable(2)then return end local c=activity3KCelebrationData:getSData()local d=c.exchange_times[b]if
activity3KCelebrationData.exchangeData[b].gotten>=d then g.alertSuspend:showAlert(lang("ui_1343"))else local e=c[string.
format("exchange_price%d",b)]if not g.costManager:isCostEnoughByList(e)then g.alertSuspend:showAlert(lang("dzj_str_11"))else
g.network:sendMsg(g.netConst.CS_ACT_3K_CELEBRATION_EXCHANGE,function(c,d)a:onExchange(c,b)end,{b-1})end end end function
onExchange(a,b,c)local d=activity3KCelebrationData:getSData()local e=d[string.format("exchange_reward%d",c)]g.
rewardListInfoManager:showInfo(e)g.rewardManager:addRewardsByFixTb(e,false)activity3KCelebrationData.exchangeData[c].gotten=
activity3KCelebrationData.exchangeData[c].gotten+1 sendNotification(g.noteConst.NOTE_ACT_3KCELEBRATION_PANEL_REFRESH)end end
)_R("game/modules/activity3KCelebration/Activity3KCelebrationRewardItem",function(...)module(...,_SU"BaseListViewCell",_PS
)_B(_M,"ctor",1019)function initlayout(a)a:setSize(CCSizeMake(80,80))end function setData(a,b)if a._icon==nil then a._icon=g.
priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a._icon:
setPosition(ccp(0,0))a:addChild(a._icon)else a._icon:removeFromParentAndCleanup(true)a._icon=nil a:setData(b)end end _B(_M,
"dispose",224)end)_R("game/modules/activity3KCelebration/Activity3KCelebrationSignItem",function(...)module(...,_SU
"BaseListViewCell",_PS)activity3KCelebrationData=g.mainData.activity3KCelebrationData ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"Activity3KCelebrationRewardItem=_RM"activity3KCelebration.Activity3KCelebrationRewardItem"
activity3KCelebrationProxy=_RM("activity3KCelebration.Activity3KCelebrationProxy"):ins()UIEffectUtil=_RU"UIEffectUtil"_B(_M,
"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new("UI_activity_3KCelebration_charge")a:addChild(a.panel)a:setSize(a.
panel:getSize())a.introLab=a.panel:getUIByName("Label_intro")a.rechargeBtn=a.panel:getUIByName("Button_recharge")a.numLab=a.
panel:getUIByName("Label_num")a.getBtn=a.panel:getUIByName("Button_get")a.gottenImg=a.panel:getUIByName("Image_gotten")local
b=a.panel:getUIByName("ListView_reward")local c=ListViewWithBaseCellAdapter:new()c:regUI(b,Activity3KCelebrationRewardItem,80
,5,1,80)a.rewardLVA=c a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())end function
setData(a,b,c)super.setData(a,b,c)a.index=c local d=activity3KCelebrationData:getSData()if b.isSignIn then local e=
activity3KCelebrationData:getDayNum()local f=os.date("*t",g.timeManager:getServerTime())a.introLab:setText(string.format(
lang("translate_1883"),f.month,f.day))a.numLab:setVisible(false)a.getBtn:setVisible(true)a.rechargeBtn:setVisible(false)a.
rewardLVA:resetData(d[string.format("login_reward%d",e)])if activity3KCelebrationData.signIn then a.getBtn:setVisible(false)a
.gottenImg:setVisible(true)else a.getBtn:setVisible(true)a.gottenImg:setVisible(false)end else a.introLab:setText(string.
format(lang("translate_1884"),d.recharge_level[b.index][1]))a.numLab:setText(string.format("%d/%d",b.gotten,d.recharge_level[
b.index][2]))a.numLab:setVisible(true)a.getBtn:setVisible(false)a.rewardLVA:resetData(d[string.format("task_reward%d",b.index
)])if b.gotten>=d.recharge_level[b.index][2]then a.rechargeBtn:setVisible(false)a.gottenImg:setVisible(true)else a.gottenImg:
setVisible(false)if b.progress>b.gotten then a.getBtn:setVisible(true)a.rechargeBtn:setVisible(false)else a.getBtn:
setVisible(false)a.rechargeBtn:setVisible(true)end end end end _B(_M,"createTabSound",3371)function createEventTable(a)local
b={}b["Button_recharge"]=function()if not activity3KCelebrationData:checkFuncEnable()then g.alertSuspend:showAlert(lang(
"newYear_5"))else local sd=activity3KCelebrationData:getSData()local idx=tonumber(a.data and a.data.index)or 1 local lv=tonumber(sd and sd.recharge_level and sd.recharge_level[idx]and sd.recharge_level[idx][1])or 6 local nb=math.max(10,lv*10)g.SDKUtil.pay(tostring(idx),tostring(nb),"04","Celebration3K","NB","",{42,idx,nb})end end b["Button_get"]=function()if a.data.isSignIn then
activity3KCelebrationProxy:signIn()else activity3KCelebrationProxy:completeRecharge(a.data.index)end end return b end
function dispose(a)a.rewardLVA:dispose()super.dispose(a)end end)_R(
"game/modules/activity3KCelebration/Activity3KCelebrationTaskItem",function(...)module(...,_SU"BaseListViewCell",_PS)
activity3KCelebrationData=g.mainData.activity3KCelebrationData ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
Activity3KCelebrationRewardItem=_RM"activity3KCelebration.Activity3KCelebrationRewardItem"activity3KCelebrationProxy=_RM(
"activity3KCelebration.Activity3KCelebrationProxy"):ins()UIEffectUtil=_RU"UIEffectUtil"_B(_M,"ctor",152)function initLayout(a
)a.panel=g.baseJsonUI:new("UI_activity_3KCelebration_task")a:addChild(a.panel)a:setSize(a.panel:getSize())a.getBtn=a.panel:
getUIByName("Button_get")a.titleLab=a.panel:getUIByName("Label_title")a.goBtn=a.panel:getUIByName("Button_go")a.progress=a.
panel:getUIByName("Label_num")a.score=a.panel:getUIByName("Label_score")a.refreshBtn=a.panel:getUIByName("Button_refresh")a.
refreshCost=a.panel:getUIByName("Label_refreshCost")a.enablePnl=a.panel:getUIByName("Panel_enable")a.shelterPnl=a.panel:
getUIByName("Panel_shelter")a.restTimeLab=a.panel:getUIByName("Label_time")a.type1Pnl=a.panel:getUIByName("Panel_type1")a.
type4Pnl=a.panel:getUIByName("Panel_type4")a.type5Pnl=a.panel:getUIByName("Panel_type5")a.haveLab=a.panel:getUIByName(
"Label_have")a.donateBtn=a.panel:getUIByName("Button_donate")a.priceB=a.panel:getUIByName("Label_price1")a.priceA=a.panel:
getUIByName("Label_price2")a.buyBtn=a.panel:getUIByName("Button_buy")local b=a.panel:getUIByName("ListView_reward")local c=
ListViewWithBaseCellAdapter:new()c:regUI(b,Activity3KCelebrationRewardItem,80,5,1,80)a.rewardLVA=c a.typeComp={}a.typeComp[1]
=a.type1Pnl a.typeComp[2]=a.type1Pnl a.typeComp[3]=a.type1Pnl a.typeComp[4]=a.type4Pnl a.typeComp[5]=a.type5Pnl a.btnTb={}a.
btnTb[1]=a.goBtn a.btnTb[2]=a.goBtn a.btnTb[3]=a.goBtn a.btnTb[4]=a.donateBtn a.btnTb[5]=a.buyBtn a.panel:addEvent(a:
createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())end function setData(a,b,c)super.setData(a,b,c)a.index=c
local d=g.databaseManager.act3KCTaskReader:getRowById(b.tid)local e=activity3KCelebrationData:getSData()a.sData=d local f=d.
type for h,i in ipairs(a.typeComp)do i:setVisible(false)end for j,k in ipairs(a.btnTb)do k:setVisible(false)end local l=a.
typeComp[f]if l then l:setVisible(true)end a.titleLab:setText(d.name)a.score:setText(d.jifen)local m=ccc3(g.
qualityColourConst.getColourByQualityId(d.quality))a.titleLab:setColor(m)local n if f==4 or f==5 then n=1 a.progress:
setVisible(false)else n=d.task_data a.progress:setVisible(true)a.progress:setText(string.format("%d/%d",b.data,d.task_data))
end if b.data>=n then a.getBtn:setVisible(true)a.btnTb[f]:setVisible(false)else a.getBtn:setVisible(false)a.btnTb[f]:
setVisible(true)end if f==5 then a.rewardLVA:resetData(d.task_item)else a.rewardLVA:resetData(d.reward)end a.refreshCost:
setText(g.util.getYByX(e.gold_fresh,activity3KCelebrationData.resetNum+1)[2])now=g.timeManager:getServerTime()if now>=b.
openTime then a.enablePnl:setVisible(true)a.shelterPnl:setVisible(false)else a.enablePnl:setVisible(false)a.shelterPnl:
setVisible(true)a.conuntTime=b.openTime-now a.restTimeLab:setText(g.timeUtil:getTimeStringLongTime(a.conuntTime))a.
conuntTimer=g.timerManager:addTimer(1,a.countDownCB,a.countDownCBFinish,a.conuntTime,a,a,0)end if f==4 then local o=d.
task_item[1]a.haveLab:setText(string.format(lang("translate_1723"),g.mainData.bagData:getNumByTempId(o[2])))elseif f==5 then
local p=d.discount a.priceB:setText(p[2])a.priceA:setText(p[1])end end function createTabSound(a)local b={}b["Button_get"]=g.
soundConst.SOUND_UI_NORMAL_CLICK b["Button_go"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_refresh"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_donate"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_buy"]=g.soundConst.
SOUND_UI_NORMAL_CLICK return b end function createEventTable(a)local b={}b["Button_get"]=function()activity3KCelebrationProxy
:completeTask(a.data,a.index)end b["Button_go"]=function()if not activity3KCelebrationData:checkFuncEnable()then g.
alertSuspend:showAlert(lang("newYear_5"))else g.linkTargetManager:linkById(a.sData.link_id)end end b["Button_refresh"]=
function()activity3KCelebrationProxy:refreshTask(a.data,a.index)end b["Button_donate"]=function()activity3KCelebrationProxy:
donate(a.data,a.index)end b["Button_buy"]=function()activity3KCelebrationProxy:buyTask(a.data,a.index)end return b end _B(_M,
"countDownCB",3154)function countDownCBFinish(a)a.conuntTimer=nil a.enablePnl:setVisible(true)a.shelterPnl:setVisible(false)
end _B(_M,"resetUI",142,"clearData",1002,"clearTimer",3319)function dispose(a)a:clearTimer()a.rewardLVA:dispose()super.
dispose(a)end end)
