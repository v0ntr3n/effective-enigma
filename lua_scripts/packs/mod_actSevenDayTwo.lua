local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/actSevenDayTwo/ActSevenDayTwoBtn",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",3144)
function initLayout(a)a.panel=g.baseJsonUI:new"UI_sevendayActivity2_icon"a:addChild(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.Button_day=a.panel:getUIByName"Button_day"a.Label_name=a.panel:getUIByName"Label_name"a.Label_day=a.panel:getUIByName"Label_dayNum"g.util.addLabelStrokeHex(a.Label_name,"440e0e")g.util.addLabelStrokeHex(a.Label_day,"000000")a.Panel_item=a.panel:getUIByName"Panel_item"a.pl_day=a.panel:getUIByName"Panel_day"a.Image_red=a.panel:getUIByName"Image_red"a:showRedPoint(false)end
_B(_M,"showRedPoint",927,"initIcon",5157)
function setData(a,b)a.day=b.day a.cbFun=b.cbFun a.dayNum=b.dayNum a.itemIcon=b.itemIcon a.Label_name:setText(b.title_name)a.Label_day:setText(a.dayNum)a:initIcon()end
function createTabEvent(a)local b={}b.Button_day=function()if a.cbFun then a.cbFun(a.day)end end return b end
function createTabSound(a)local b={}b.Button_day=g.soundConst.SOUND_UI_NORMAL_TABBUTTON return b end
_B(_M,"setSelected",1621,"cancelSelected",1622,"createInstance",239)
function dispose(a)if a.dayNumber then a.dayNumber:dispose()a.dayNumber=nil end super.dispose(a)end end)
_R("game/modules/actSevenDayTwo/ActSevenDayTwoDTO",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"new",2030)
function ctor(a,b)
a.id=b
local c=nil
c=g.databaseManager.achievementWeekTwoReader:getRowById(b)
a.name=c.name
a.description=c.des or""
a.icon=c.icon or"gameImage/icon/item/100001.png"
a.levelLimit=0
a.priority=c.arrange_priority
a.openCopyChapters=nil
a.openDialogId=nil
a.mainType=c.main_type
a.targetType=c.type
a.targetNum=c.target_num or 1
a.targetId=c.link_target_data
a.linkId=c.link_target_id
a.linkData=c.link_target_data
a.rewards=c.reward
a.score=c.score
a.foreId=tonumber(c.fore_achievement)
if a.foreId==0 then a.foreId=nil end
a.backId=c.back_achievement
a.protoId=c.proto_id
a.isShow=c.is_show
if a.isShow==0 then
a.isShow=false
else
a.isShow=true
end
a.completeNum=0
end end)
_R("game/modules/actSevenDayTwo/ActSevenDayTwoPanel",function(...) module(...,_SU"BasePanel",_PS)
ActSevenDayTwoProxy=_RM"actSevenDayTwo.ActSevenDayTwoProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ActSevenDayTwo1Cell=_RM"actSevenDayTwo.cell.ActSevenDayTwo1Cell"
ActSevenDayTwo2Cell=_RM"actSevenDayTwo.cell.ActSevenDayTwo2Cell"
ActSevenDayTwo3Cell=_RM"actSevenDayTwo.cell.ActSevenDayTwo3Cell"
ActSevenDayTwo4Cell=_RM"actSevenDayTwo.cell.ActSevenDayTwo4Cell"
ActSevenDayTwo5Cell=_RM"actSevenDayTwo.cell.ActSevenDayTwo5Cell"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ActSevenDayTwoBtn=_RM"actSevenDayTwo.ActSevenDayTwoBtn"
TabButtonList=_RU"TabButtonList"
TYPE_SELECT_ONE=1
TYPE_SELECT_TWO=2
TYPE_SELECT_THREE=3
TYPE_SELECT_FOUR=4
function ctor(a,b)
super.ctor(a,b)
a.tamp=nil
a.proxy=ActSevenDayTwoProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)
a.day=a.proxy:getOpenServerDay()
a.dayIndex=1
g.assetManager:addSpriteFrameByName("UI_sevendayActivity")
a:initlayout()
a:initDayButton()
a:initList()
a:addNoter()
a:checkDayBtnRedPointShow()
a:dayBtnHandler(a.day)
a:panelReady()
end
function addNoter(a)
regNotification(g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_RECEIVE_ACTIVE_REWARD_2,a.refreshList,a)
end
function removeNoter(a)
removeNotification(g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_RECEIVE_ACTIVE_REWARD_2,a)
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_sevendayActivity2_mainMenu")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.button_details=a.panel:getUIByName("Button_details")
a.button_details:setVisible(false)
a.Image_red1=a.panel:getUIByName("Image_red1")
a.Image_red2=a.panel:getUIByName("Image_red2")
a.Image_red3=a.panel:getUIByName("Image_red3")
a.Image_red4=a.panel:getUIByName("Image_red4")
a.panel_arrange=a.panel:getUIByName("Panel_arrange")
a.Image_red1:setVisible(false)
a.Image_red2:setVisible(false)
a.Image_red3:setVisible(false)
a.Image_red4:setVisible(false)
a.button_select_one=a.panel:getUIByName("Button_select_one")
a.button_select_two=a.panel:getUIByName("Button_select_two")
a.button_select_three=a.panel:getUIByName("Button_select_three")
a.button_select_four=a.panel:getUIByName("Button_select_four")
a.listView_item=a.panel:getUIByName("ListView_show")
a.panel_show=a.panel:getUIByName("Panel_show")
a.label_activityEnd=a.panel:getUIByName("Label_activityEnd")
a.label_rewardEnd=a.panel:getUIByName("Label_rewardEnd")
a.label_actEndTime=a.panel:getUIByName("Label_activityTime")
a.label_rewardEndTime=a.panel:getUIByName("Label_rewardTime")
g.util.addLabelStrokeHex(a.label_activityEnd,"000000")
g.util.addLabelStrokeHex(a.label_rewardEnd,"000000")
g.util.addLabelStrokeHex(a.label_actEndTime,"000000")
g.util.addLabelStrokeHex(a.label_rewardEndTime,"000000")
a:initTabButton_select()
a:closeTimeLblAdapter()
a._timeLblAdapter1=LessTimeLabelAdapter:new()
a._timeLblAdapter1:regInfo(a.label_actEndTime,a._lessTimerChangeFunc1,a,a._lessTimerComplete1,a)
a._timeLblAdapter1:setLessTime(a:getLessTime1())
a._timeLblAdapter2=LessTimeLabelAdapter:new()
a._timeLblAdapter2:regInfo(a.label_rewardEndTime,a._lessTimerChangeFunc2,a,a._lessTimerComplete2,a)
a._timeLblAdapter2:setLessTime(a:getLessTime2())
a:setlableState()
end
_B(_M,"setlableState",6365,"refreshList",2472)
function checkDayBtnRedPointShow(a)
for b=1,7 do
a.dayBtns[b]:showRedPoint(a.proxy["rpNode_"..b]:getState())
end
end
function checkTabBtnRedPoint(a,b)
if a.Image_red1 then
local c=a.proxy:getDailyRewardState(b)
a.Image_red1:setVisible(c)
end
if a.Image_red2 then
local d=a.proxy:getActiveOneState(b)
a.Image_red2:setVisible(d)
end
if a.Image_red4 then
local e=a.proxy:getActive4State(b)
a.Image_red4:setVisible(e)
end
end
function initDayButton(a)
a.dayBtns={}
for b=1,7 do
a.dayBtns[b]=ActSevenDayTwoBtn:new()
a.panel_arrange:addChild(a.dayBtns[b])
a.dayBtns[b]:setPosition(ccp(10+(120*(b-1)),-10))
local c=g.databaseManager.activityOpenCarnival2:getRowById(b)
local d={}
d["day"]=b
d["dayNum"]=c["day"]
d["itemIcon"]=c["source_array"]
d["title_name"]=c["title_name"]
d["cbFun"]=function(b)a:dayBtnHandler(b)end
a.dayBtns[b]:setData(d)
end
end
function dayBtnHandler(a,b)
if b>a.proxy:getOpenServerDay()then
g.moduleManager.open(g.panelNameConst.actSevenDayTwoPreviewPanel,{day=b})
return
end
a.day=b
for c,d in ipairs(a.dayBtns)do
d:cancelSelected()
end
if a.dayBtns[a.day]then
a.dayBtns[a.day]:setSelected()
else
end
a.dayIndex=1
a.tabSelectButtons:setDefaultSelect(a.button_select_one)
a:setPanelData()
end
_B(_M,"initTabButton_select",7948,"selectTabsHandler",1239,"createTabEvent",4775,"createTabSound",3351,"initList",3780,"setPanelData",5047,"closeTimeLblAdapter",4262,"backPanel",1557,"getLessTime1",5860,"getLessTime2",5861,"_lessTimerChangeFunc1",1050,"_lessTimerComplete1",1072,"_lessTimerChangeFunc2",1050)
function _lessTimerComplete2(a)a._timeLblAdapter2:dispose()end
function setListData(a)
local b=a:getlistData()
if a.dayIndex==4 then
a.cell_4=ActSevenDayTwo4Cell:new()
a.cell_4:setData(b[1])
a.panel_show:addChild(a.cell_4)
a._listViewAdapter:resetData({})
else
if a.cell_4 then
a.cell_4:dispose()
a.cell_4:removeFromParentAndCleanup(true)
a.cell_4=nil
end
a._listViewAdapter:resetData(b)
a._listViewAdapter:selectedIndex(1)
a:checkTabBtnRedPoint(a.day)
end
end
function getlistData(a)
local b={}
if a.dayIndex==1 then
b=a.proxy:getActiveThreeByDay(a.day)
a._listViewAdapter:regUI(a.listView_item,nil,166,5,1,166,0)
a._listViewAdapter:regCellCreater(a.cell_1_Creater,a)
return b
elseif a.dayIndex==2 then
b=a.proxy:getActiveOneByDay(a.day)
a._listViewAdapter:regUI(a.listView_item,nil,166,5,1,166,0)
a._listViewAdapter:regCellCreater(a.cell_2_Creater,a)
return b
elseif a.dayIndex==3 then
b=a.proxy:getActiveTwoByDay(a.day)
a._listViewAdapter:regUI(a.listView_item,nil,166,5,1,166,0)
a._listViewAdapter:regCellCreater(a.cell_3_Creater,a)
return b
else
b=a.proxy.listData[a.day][a.dayIndex]
b[1]["cbfn"]=function()a:checkDayBtnRedPointShow()a:checkTabBtnRedPoint(a.day)end
return b
end
end
function cell_1_Creater(a,b,c)
if c["type"]=="recharge"then
return a:cell_5_Creater(b,c)
elseif not c["daily"]then
return a:cell_2_Creater(b,c)
end
local d=a._listViewAdapter:getCellByCellTypeFromPool("1")
if d~=nil then
return d
end
c["cbfn"]=function()a:checkDayBtnRedPointShow()a:checkTabBtnRedPoint(c.day)end
d=ActSevenDayTwo1Cell:new()
d:setCellType("1")
return d
end
function cell_2_Creater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("2")
if d~=nil then
return d
end
d=ActSevenDayTwo2Cell:new()
d:setCellType("2")
return d
end
function cell_3_Creater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("3")
if d~=nil then
return d
end
d=ActSevenDayTwo3Cell:new()
d:setCellType("3")
return d
end
function cell_4_Creater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("4")
if d~=nil then
return d
end
d=ActSevenDayTwo4Cell:new()
d:setCellType("4")
return d
end
function cell_5_Creater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("5")
if d~=nil then
return d
end
d=ActSevenDayTwo5Cell:new()
d:setCellType("5")
return d
end
function getName(a)return g.panelNameConst.actSevenDayTwoPanel end
function dispose(a)
a._timeLblAdapter1:dispose()
a._timeLblAdapter2:dispose()
a.tabSelectButtons:dispose()
a:removeNoter()
a.tabSelectButtons=nil
a.proxy=nil
a.panel=nil
a.tamp=nil
g.assetManager:removeSpriteFrameByName("UI_sevendayActivity")
super.dispose(a)
end end)
_R("game/modules/actSevenDayTwo/ActSevenDayTwoProxy",function()return function(...) module(...,_SC"BaseProxy",_PS)ActSevenDayTwoDTO=_RM"actSevenDayTwo.ActSevenDayTwoDTO"RpNode=_RS"redPoint.RpNode"_ins=nil
_B(_M,"ins",951)
function toString()return"ActSevenDayTwoProxy"end
_B(_M,"essentialData",676,"ctor",6780)
function onRechargeAccum(a,b)local c=b.data.num local d=a:getOpenServerDay()if a:checkActTimeOver(d)then return end a.recharge_num=a.recharge_num+c for e=1,d do a:resetRechargeData(e)end sendNotification(g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_RECEIVE_ACTIVE_REWARD_2)end
function _rechargeChange(a)a.curRecharge=(g.mainData.userdata.gold_recharge_accum_all-a.last_recharge_accum)/10 local b=a:getOpenServerDay()if a:checkActTimeOver(b)then return end for c=1,b do a:resetRechargeData(c)end a:clearStateByDay(b)a:getState()a.curRecharge=0 sendNotification(g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_RECEIVE_ACTIVE_REWARD_2)a.last_recharge_accum=g.mainData.userdata.gold_recharge_accum_all end
_B(_M,"resetRechargeData",7450,"_fixedTimeRefreshData",117,"_moduleRequest",6705,"creatRpNode",6515,"getState",1307,"clearStateByDay",2674,"checkActRedPointByDay",5575,"getDailyRewardState",6254,"getActiveOneState",5398,"getActive4State",6731)
function onRpNodeRootChange(a,b)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_QIRIHUODONG2,isShow=b,isAct=true})end
function refreshDatas(a,b)if not b.data then return end for c,d in pairs(b.data)do if type(d.data)=="table"then a:updateAchievementCompleteNum(d.achieve_id,d.data[2])else a:updateAchievementCompleteNum(d.achieve_id,d.data)end end sendNotification(g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_RECEIVE_ACTIVE_REWARD_2)end
function updateAchievementCompleteNum(a,b,c)if a.achievementList[b]then a.achievementList[b].number=c local d=ActSevenDayTwoDTO:new(b)if d.targetNum<=c then a.achievementList[b].isGet=1 end end end
_B(_M,"initAchievementList",3582,"setAchievementList",3625,"getOpenServerDay",2977)
function initListData(a)a.listData={}for b=1,7 do local c=g.databaseManager.activityOpenCarnival2:getRowById(b)a.activeTime[b]={active_end_time=c.active_end_time,reward_end_time=c.reward_end_time}a.listData[b]={}a.listData[b][1]={dayReward={daily_raward=c.daily_award,day=c.day,id=b},active_ids=c.active_three_ids,recharge=c.recharge}a.listData[b][2]={des=c.des_one,active_ids=c.active_one_ids,id=b}a.listData[b][3]={des=c.des_two,active_ids=c.active_two_ids,id=b}a.listData[b][4]={{goods=c.goods,total_price=c.total_price,half_price=c.half_price,day=c.day,id=b}}end end
function receiveActiveReward(a,b,c,d)if a:checkActGetRewardTimeOver(b)then g.alertSuspend:showAlert(lang"newYear_5")return end local e=function(e,f)a:onReceiveActiveReward(e,f,c,d,b)end g.network:sendMsg(g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_RECEIVE_ACTIVE_REWARD_2,e,{b,c},true)end
function onReceiveActiveReward(a,b,c,d,e,f)a.achievementList[d].isReceive=1 a:clearStateByDay(f)if e then e()end sendNotification(g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_RECEIVE_ACTIVE_REWARD_2)end
function receiveDailyReward(a,b,c)if a:checkActGetRewardTimeOver(b)then g.alertSuspend:showAlert(lang"newYear_5")return end local d=function(d,e)a:onReceiveDailyReward(d,e,b,c)end g.network:sendMsg(g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_RECEIVE_DAILY_REWARD_2,d,{b},true)end
function onReceiveDailyReward(a,b,c,d,e)a.datas[tostring(d)].daily_reward=1 a.datas[tostring(d)].isGet=1 local f=a:getDataByDay(d).active_three for h,i in ipairs(f)do if i.daily then i.isReceive=1 end end a:clearStateByDay(d)if e then e()end sendNotification(g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_RECEIVE_ACTIVE_REWARD_2)end
function receiveRechargeReward(a,b,c,d)if a:checkActGetRewardTimeOver(b)then g.alertSuspend:showAlert(lang"actSevenDay_1")return end local e=function(e,f)a:onReceiveRechargeReward(e,f,b,c,d)end g.network:sendMsg(g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_RECEIVE_RECHARGE_REWARD_2,e,{b,c},true)end
function onReceiveRechargeReward(a,b,c,d,e,f)table.insert(a.datas[tostring(d)].recharge.reward,e)local h=a:getDataByDay(d).active_three for i,j in ipairs(h)do if j.type and j.type=="recharge"then if e==j[1]then j.isReceive=1 j.isGet=1 end end end a:clearStateByDay(d)if f then f()end sendNotification(g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_RECEIVE_ACTIVE_REWARD_2)end
_B(_M,"checkActGetRewardTimeOver",5818)
function receiveDiscountReward(a,b,c)if a:checkActGetRewardTimeOver(b)then g.alertSuspend:showAlert(lang"newYear_5")return end local d=function(d,e)a:onReceiveDiscountReward(d,e,b,c)end g.network:sendMsg(g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_RECEIVE_DISCOUNT_REWARD_2,d,{b,200023},true)end
_B(_M,"onReceiveDiscountReward",3535)
function buyDiscount(a,b,c,d,e,f)if a:checkActGetRewardTimeOver(1)then g.alertSuspend:showAlert(lang"newYear_5")return end local h=function(g,h)a:onBuyDiscount(g,h,b,c,d,e,f)end g.network:sendMsg(g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_BUY_DISCOUNT,h,{b,c,d,e})end
_B(_M,"onBuyDiscount",5879)
function _moduleRequestMethodName(a)return g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_GET_OPEN_ACHIEVE_2 end
_B(_M,"_isModuleRequestRepeat",88,"parseData",7644,"createData",7898,"initDatas",8343,"checkRechargeIsGet",1529,"checkRechargeIsReceive",3135)
function checkActTimeOver(a,b)local c=a.activeTime[1].active_end_time local d=g.timeManager:getServerTime()local e=g.timeUtil:getToday0AmTimeStamp(a.second)local f=d-e return math.ceil(f/(24*60*60))>c end
_B(_M,"getDataByDay",1260,"getActiveIndexByDayAndAid",4736,"getActiveOneByDay",2678,"getActiveTwoByDay",1604,"getActiveThreeByDay",2679,"sortByGet",5758)
if not _patchedDeepAudit3V1_scripts_game_modules_actSevenDayTwo_ActSevenDayTwoProxy_lua then _patchedDeepAudit3V1_scripts_game_modules_actSevenDayTwo_ActSevenDayTwoProxy_lua=true local function b(a)return a=="err"or a=="fail"or a==false or(type(a)=="table"and(a.err=="err"or a.err=="fail"or a.ret=="err"or a.ret=="fail"))end local c=onReceiveActiveReward function onReceiveActiveReward(a,d,...)if b(d)then return end return c(a,d,...)end local d=onReceiveRechargeReward function onReceiveRechargeReward(a,c,...)if b(c)then return end return d(a,c,...)end local e=onReceiveDailyReward function onReceiveDailyReward(a,c,...)if b(c)then return end return e(a,c,...)end local f=onReceiveDiscountReward function onReceiveDiscountReward(a,c,...)if b(c)then return end return f(a,c,...)end local h=onBuyDiscount function onBuyDiscount(a,c,...)if b(c)then return end return h(a,c,...)end end end end,true)
_R("game/modules/actSevenDayTwo/cell/ActSevenDayTwo1Cell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActSevenDayProxy=_RM"actSevenDayTwo.ActSevenDayTwoProxy"
_B(_M,"ctor",3178)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_sevendayActivity2_item")
a:addChild(a.panel)
a.label_condition=a.panel:getUIByName("Label_condition")
a.label_num=a.panel:getUIByName("Label_num")
a.button_get=a.panel:getUIByName("Button_get")
a.button_go=a.panel:getUIByName("Button_go")
a.image_over=a.panel:getUIByName("Image_over")
a.image_over:setVisible(false)
a.img_conditionBg=a.panel:getUIByName("Image_bg_condition")
a.button_go:setVisible(false)
a.button_get:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5));
a.icon:loadTexture(b)
a.icon:setPosition(ccp(550,70))
a:addChild(a.icon)
a.icon:setVisible(false)
end
function createTabEvent(a)
local b={}
b["Button_get"]=function()
local b=function()
if a.cbfn then a.cbfn()end
a:setBtnState()
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
end
a.proxy:receiveDailyReward(a.id,b)end
return b
end
_B(_M,"createTabSound",1944)
function setData(a,b)
super.setData(b)
a.day=b["day"]
a.cbfn=b["cbfn"]
a.id=b["id"]
local c=string.format(lang("actSevenDay_5"),b["day"])
a.label_condition:setText(c)
a.label_num:setText("")
a.reward=b["daily_raward"]
a:closeItems()
for d=1,#a.reward do
local e=g.priceIconFactory:createIconByTable(a.reward[d],g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(e)
local f=20+(105*(d-1))
e:setPosition(ccp(f,15))
a.items[d]=e
end
a:setBtnState()
end
_B(_M,"closeItems",4346)
function setBtnState(a)
if a.proxy.isPreview then
a.icon:setVisible(false)
a.button_get:setVisible(false)
a.img_conditionBg:setVisible(false)
return
end
local b=a.proxy:getDataByDay(a.id)
if b["daily_reward"]==1 then
a.icon:setVisible(true)
a.button_get:setVisible(false)
a.img_conditionBg:setVisible(false)
else
a.button_get:setVisible(true)
a.icon:setVisible(false)
a.img_conditionBg:setVisible(true)
end
end
_B(_M,"dispose",1659) end)
_R("game/modules/actSevenDayTwo/cell/ActSevenDayTwo2Cell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActSevenDayProxy=_RM"actSevenDayTwo.ActSevenDayTwoProxy"
ActSevenDayTwoDTO=_RM"actSevenDayTwo.ActSevenDayTwoDTO"
function ctor(a)
super.ctor(a)
a.day=1
a.items={}
a.proxy=ActSevenDayProxy:ins()
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_sevendayActivity2_item")
a:addChild(a.panel)
a.label_condition=a.panel:getUIByName("Label_condition")
a.label_num=a.panel:getUIByName("Label_num")
a.button_get=a.panel:getUIByName("Button_get")
a.button_go=a.panel:getUIByName("Button_go")
a.button_go:setVisible(false)
a.img_conditionBg=a.panel:getUIByName("Image_bg_condition")
a.image_over=a.panel:getUIByName("Image_over")
a.image_over:setVisible(false)
a.button_get:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.button_go:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5));
a.icon:loadTexture(b)
a.icon:setPosition(ccp(550,70))
a:addChild(a.icon)
a.icon:setVisible(false)
end
function createTabEvent(a)
local b={}
b["Button_get"]=function()
if a.isGet==0 then
if a.proxy:checkActTimeOver(a.day)then
g.alertSuspend:showAlert(lang("actSevenDay_1"))
return
end
g.linkTargetManager:linkById(a.dto.linkId,a.dto.linkData)
return
end
local b=function()
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
end
a.proxy:receiveActiveReward(a.day,a.achieveId,b)end
b["Button_go"]=function()g.linkTargetManager:linkById(a.dto.linkId,a.dto.linkData)end
return b
end
_B(_M,"createTabSound",3356)
function setData(a,b)
a.day=b.day
a.number=b["number"]
a.isGet=b["isGet"]
a.achieveId=b["achieveId"]
a.isReceive=b["isReceive"]
a.dto=ActSevenDayTwoDTO:new(a.achieveId)
a.reward=a.dto["rewards"]
a.label_condition:setText(a.dto["name"])
if a.number>-1 then
if a.dto["targetNum"]<a.number then a.number=a.dto["targetNum"]end
a.label_num:setText(string.format("(%s/%s)",a.number,a.dto["targetNum"]))
else
a.label_num:setText("")
end
local c=a.label_condition:getSize()
a.label_num:setPosition(ccp(c.width+44,15))
a:closeItems()
for d=1,#a.reward do
local e=g.priceIconFactory:createIconByTable(a.reward[d],g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(e)
local f=20+(105*(d-1))
e:setPosition(ccp(f,15))
a.items[d]=e
end
a:setBtnState()
end
_B(_M,"closeItems",4346)
function setBtnState(a)
if a.proxy.isPreview then
a.img_conditionBg:setVisible(false)
a.image_over:setVisible(false)
a.icon:setVisible(false)
a.button_go:setVisible(false)
a.button_get:setVisible(false)
return
end
a.img_conditionBg:setVisible(false)
a.image_over:setVisible(false)
a.icon:setVisible(false)
if a.proxy:checkActTimeOver(a.day)then
if a.isGet~=1 then
a.button_go:setVisible(false)
a.image_over:setVisible(true)
a.button_get:setVisible(false)
return
end
end
if a.isGet==1 then
a.button_go:setVisible(false)
a.button_get:setVisible(true)
a.img_conditionBg:setVisible(true)
else
a.button_go:setVisible(true)
a.button_get:setVisible(false)
end
if a.isReceive==1 then
a.icon:setVisible(true)
a.button_get:setVisible(false)
a.button_go:setVisible(false)
else
a.icon:setVisible(false)
end
if a.isReceive==1 and a.isGet==1 then
a.img_conditionBg:setVisible(false)
return
end
end
_B(_M,"dispose",1670) end)
_R("game/modules/actSevenDayTwo/cell/ActSevenDayTwo3Cell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActSevenDayProxy=_RM"actSevenDayTwo.ActSevenDayTwoProxy"
ActSevenDayTwoDTO=_RM"actSevenDayTwo.ActSevenDayTwoDTO"
ActSevenDayTwo3ItemCell=_RM"actSevenDayTwo.cell.ActSevenDayTwo3ItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",3814)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_sevendayActivity2_discountCell")
a:addChild(a.panel)
a.label_condition=a.panel:getUIByName("Label_discount")
a.label_num=a.panel:getUIByName("Label_number")
a.img_icon=a.panel:getUIByName("Image_gold")
a.listView_discount=a.panel:getUIByName("ListView_discount")
a.button_get=a.panel:getUIByName("Button_get")
a.Label_tips2=a.panel:getUIByName("Label_tips2")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_discount,nil,80,10,1,105,0)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Button_get"]=function()a:buyDiscount()end
return b
end
function buyDiscount(a)
if a._data.item_price[1][1]~=g.priceTypeConst.ITEM then
if not g.spendManager:checkIsEnoughByInfo(a._data.item_price[1][1],a._data.item_price[1][3],true)then return end
end
if g.mainData.bagData:bagIsFullByBagReward({a._data.item_id_num[1]})then return end
if a.ware_buy_type==1 then
if a:canBuyNum()>1 or a._data["ware_buy_limit"]==-1 then
local b=function(b)a:sureBuy(b.id,b.num)end
g.moduleManager.open(g.panelNameConst.batchBuyPanel,{id=a.disId,rewardData=a._data.item_id_num[1],
canBuyNum=a:canBuyNum(),priceType=a._data.item_price[1][1],priceNum=a._data.item_price[1][3],
sureCb=b
})
else
a:sureBuy(a.disId,1)
end
elseif a.ware_buy_type==2 then
local c=function(b)a:sureBuy(b.id,b.num,b.index)end
local d=a:canBuyNum()
if d>50 then d=50 end
g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a._data.item_id_num,id=a.disId,num=d,sureCb=c})
end
end
_B(_M,"sureBuy",8021,"createTabSound",1944)
function setData(a,b)
a.day=b["day"]
a.disId=b["disId"]
a.buyNum=b["buyNum"]
a._data=g.databaseManager.activityOpenCarnival2Discount:getRowById(b["disId"])
a.ware_buy_type=a._data["ware_buy_type"]
a.label_condition:setText(a._data["item_discount"])
a.level_limit=a._data["level_limit"]
a:resetBuyNum()
a.item_id_num=a._data["item_id_num"]
a:addMoneyIcon(a._data["item_price"])
a:setListView()
a:setBtnState()
end
function resetBuyNum(a)
if a._data["ware_buy_limit"]==-1 then
a.label_num:setText("")
a.Label_tips2:setText("")
else
a.label_num:setText(string.format("%s/%s",a:canBuyNum(),a._data["ware_buy_limit"]))
a.Label_tips2:setText(lang("actSevenDay_7"))
end
end
function canBuyNum(a)return a._data["ware_buy_limit"]-a.buyNum end
function checkBuyLimit(a)return a._data["ware_buy_limit"]<=a.buyNum end
function addMoneyIcon(a,b)
if a._moneyIcon==nil then
a._moneyIcon=g.priceIconFactory:createIconByTable(b[1],g.priceTypeConst.TYPE_4,true,nil,false)
a.img_icon:addChild(a._moneyIcon)
else
a._moneyIcon:removeFromParentAndCleanup(true)
a._moneyIcon=nil
a:addMoneyIcon(b)
end
end
_B(_M,"setListView",1062)
function getRealData(a)
local b={}
for c,d in ipairs(a.item_id_num)do
b[c]={reward=d,type=a._data.ware_buy_type,max=#a._data.item_id_num}
end
return b
end
function cellCreater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("DisCountItemCell")
if d~=nil then
return d
end
d=ActSevenDayTwo3ItemCell:new()
d:setCellType("DisCountItemCell")
return d
end
function setBtnState(a)
if a.proxy.isPreview then
a.button_get:setVisible(false)
return
end
if a:checkBuyLimit()then
a.button_get:setTouchEnabled(false)
g.util:shader(a.button_get,1,true)
else
a.button_get:setTouchEnabled(true)
g.util:shader(a.button_get,0,true)
end
end
_B(_M,"closeItems",4346,"dispose",978) end)
_R("game/modules/actSevenDayTwo/cell/ActSevenDayTwo3ItemCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",6817,"setData",5875)
function createIcon(a,b,c)
if a._icon==nil then
local d=c or false
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,d,true)
a:addChild(a._icon)
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b)
end
end
_B(_M,"dispose",3070) end)
_R("game/modules/actSevenDayTwo/cell/ActSevenDayTwo4Cell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActSevenDayProxy=_RM"actSevenDayTwo.ActSevenDayTwoProxy"
_B(_M,"ctor",3176)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_sevendayActivity2_halfCell")
a:addChild(a.panel)
a.image_item=a.panel:getUIByName("Image_item")
a.label_name=a.panel:getUIByName("Label_name")
a.label_num1=a.panel:getUIByName("Label_num1")
a.label_num2=a.panel:getUIByName("Label_num2")
a.button_buy=a.panel:getUIByName("Button_buy")
g.util.addLabelStroke(a.label_name)
g.util.addLabelStroke(a.label_num1)
g.util.addLabelStroke(a.label_num2)
a.button_buy:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Button_buy"]=function()
if a.proxy:checkActTimeOver(a.id)then
g.alertSuspend:showAlert(lang("actSevenDay_1"))
return
end
if not g.spendManager:checkIsEnoughByFixSingleData(a.goodsDatas["half_price"][1],true)then
return
end
local b=function()
a:setBtnState()
g.rewardManager:addRewardsByFixTb(a.rewards,false)
g.spendManager:spendByFixSingleData(a.spend)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.rewards)
end
a.proxy:receiveDiscountReward(a.id,b)end
return b
end
_B(_M,"createTabSound",1923)
function setData(a,b)
a.id=b["id"]
if not a.proxy.is4Rpshow[tostring(a.id)]then
a.proxy.is4Rpshow[tostring(a.id)]=true
a.proxy:clearStateByDay(a.id)
if b["cbfn"]then b["cbfn"]()end
end
a.rewards=b["goods"]
local c=g.priceIconFactory:getPriceNameByTypeAndID(a.rewards[1][1],a.rewards[1][2])
a.label_num1:setText(b["half_price"][1][2])
a.label_num2:setText(b["total_price"][1][2])
a.spend=b["half_price"][1]
local d=g.priceIconFactory:getPriceQualityByTypeAndID(a.rewards[1][1],a.rewards[1][2])
a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d)))
a.label_name:setText(c)
a.goodsDatas=a.proxy.listData[a.id][4][1]
a:closeItems()
for e=1,#a.rewards do
local f=g.priceIconFactory:createIconByTable(a.rewards[e],g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.image_item:addChild(f)
local h=30+(100*(e-1))
a.items[e]=f
end
a:setBtnState()
end
function setBtnState(a)
if a.proxy.isPreview then
a.button_buy:setVisible(false)
return
end
local b=a.proxy:getDataByDay(a.id)
if b["discount"]==1 then
a.button_buy:setTouchEnabled(false)
g.util:shader(a.button_buy,1)
a.button_buy:setTitleText(lang("actSevenDay_9"))
else
a.button_buy:setTouchEnabled(true)
g.util:shader(a.button_buy,0)
end
end
_B(_M,"closeItems",4346,"dispose",1671) end)
_R("game/modules/actSevenDayTwo/cell/ActSevenDayTwo5Cell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActSevenDayProxy=_RM"actSevenDayTwo.ActSevenDayTwoProxy"
_B(_M,"ctor",3176)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_sevendayActivity2_item")
a:addChild(a.panel)
a.label_condition=a.panel:getUIByName("Label_condition")
a.label_num=a.panel:getUIByName("Label_num")
a.button_get=a.panel:getUIByName("Button_get")
a.button_go=a.panel:getUIByName("Button_go")
a.image_over=a.panel:getUIByName("Image_over")
a.image_over:setVisible(false)
a.img_conditionBg=a.panel:getUIByName("Image_bg_condition")
a.img_conditionBg:setVisible(false)
a.button_go:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5));
a.icon:loadTexture(b)
a.icon:setPosition(ccp(550,70))
a:addChild(a.icon)
a.icon:setVisible(false)
local c=g.resPathConst.PublicSource.."icon/public_icon_guoqi.png"
a.guoqiIcon=ImageView:create()
a.guoqiIcon:setAnchorPoint(CCPoint(0.5,0.5));
a.guoqiIcon:loadTexture(c)
a.guoqiIcon:setPosition(ccp(550,70))
a:addChild(a.guoqiIcon)
a.guoqiIcon:setVisible(false)
end
_B(_M,"createTabEvent",7128,"createTabSound",3356,"setData",8162,"closeItems",4346)
function setBtnState(a)
if a.proxy.isPreview then
a.img_conditionBg:setVisible(false)
a.guoqiIcon:setVisible(false)
a.image_over:setVisible(false)
a.button_get:setVisible(false)
a.button_go:setVisible(false)
return
end
a.img_conditionBg:setVisible(false)
a.guoqiIcon:setVisible(false)
a.image_over:setVisible(false)
if a.proxy:checkActTimeOver(a.day)then
if a.isGet~=1 then
a.button_go:setVisible(false)
a.image_over:setVisible(true)
a.button_get:setVisible(false)
return
end
end
local b=""
if a.isGet==1 then
a.button_go:setVisible(false)
a.button_get:setVisible(true)
a.img_conditionBg:setVisible(true)
else
a.button_go:setVisible(true)
a.button_get:setVisible(false)
end
if a.isReceive==1 then
a.icon:setVisible(true)
a.button_get:setVisible(false)
a.button_go:setVisible(false)
else
a.icon:setVisible(false)
end
if a.isReceive==1 and a.isGet==1 then
a.img_conditionBg:setVisible(false)
a.button_get:setVisible(false)
a.button_go:setVisible(false)
return
end
end
_B(_M,"getOpenServerDay",5630,"dispose",1670) end)
_R("game/modules/actSevenDayTwo/preview/ActSevenDayTwoPreviewCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ActSevenDayTwoPreviewItemCell=_RM"actSevenDayTwo.preview.ActSevenDayTwoPreviewItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",2720,"initlayout",5537)
function initList(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_reward,ActSevenDayTwoPreviewItemCell,105,15,1,100,0)
end
_B(_M,"setData",3841,"dispose",2077) end)
_R("game/modules/actSevenDayTwo/preview/ActSevenDayTwoPreviewItemCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",223,"setData",2506)
function createIcon(a,b)
if a._icon==nil then
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,false,g.priceTypeConst.TIPS_TYPE_CLICK,true,true)
a:addChild(a._icon)
a._icon:setPosition(ccp(10,10))
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b)
end
end end)
_R("game/modules/actSevenDayTwo/preview/ActSevenDayTwoPreviewPanel",function(...) module(...,_SU"BasePanel",_PS)
ActSevenDayTwoPreviewCell=_RM"actSevenDayTwo.preview.ActSevenDayTwoPreviewCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a,b,c)a:initlayout()a:setData(c)end
_B(_M,"initlayout",6745)
function initList(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_preview,ActSevenDayTwoPreviewCell,180,5,1,490,0)
end
function setData(a,b)
local c=g.databaseManager.activityOpenCarnival2:getRowById(b["day"])
local d={}
d[1]={title=lang("actSevenDay_2"),reward=c["daily_award"]}
d[2]={title=lang("actSevenDay_3"),reward=c["task_preview"]}
d[3]={title=lang("actSevenDay_4"),reward=c["goods"]}
a._listViewAdapter:resetData(d)
end
_B(_M,"createTabEvent",533,"createTabSound",533)
function getName(a)return g.panelNameConst.actSevenDayTwoPreviewPanel end
_B(_M,"dispose",2063) end)
