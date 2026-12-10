local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local
_SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru _R("game/modules/actThirtyDay/ActThirtyDayCell",function(...)
module(...,_SU"BaseListViewCell",_PS)ActThirtyDayProxy=_RM"actThirtyDay.ActThirtyDayProxy"_B(_M,"dispose",224)function
ctor(a)super.ctor(a)a.items={}a._proxy=ActThirtyDayProxy:ins()a:initLayout()end function initLayout(a)a._panel=g.baseJsonUI:new(
"UI_thirtydayActivity_icon")a:addChild(a._panel)a._panel:addEvent(a:createTabEvent())a._panel:addTouchBeginSoundMap(a:createTabSound())
a._btn_day=a._panel:getUIByName("Button_day")a._lb_name=a._panel:getUIByName("Label_name")a._lb_day=a._panel:getUIByName(
"Label_dayNum")g.util.addLabelStrokeHex(a._lb_name,"440e0e")g.util.addLabelStrokeHex(a._lb_day,"000000")a._panel_item=a._panel:getUIByName(
"Panel_item")a._img_red=a._panel:getUIByName("Image_red")a:showRedPoint(false)end function setData(a,b,c)a.index=c a.cbFun
=b["cbFun"]a.dayNum=b["dayNum"]a.itemIcon=b["itemIcon"]a._lb_name:setText(b["title_name"])a._lb_day:setText(a.dayNum)a:initIcon()
a:showRedPoint(a._proxy["rpNode_"..c]:getState())a:updateSelect(a._proxy:getDay()==a.index)end function initIcon(a)if a._icon
then a._icon:removeFromParentAndCleanup(true)end a._icon=nil a._icon=ImageView:create()a._icon:setAnchorPoint(ccp(0,0))a._icon:loadTexture(
string.format("%s%s",g.resPathConst.GameImage,a.itemIcon))a._panel_item:addChild(a._icon)end function showRedPoint(a,b)a._img_red:setVisible(
b)end function selectHandler(a)sendNotification(g.noteConst.NOYR_ACT_OPEN_THIRTYDAY_SELECT_DAY,a.index)end function
updateSelect(a,b)a._isSelect=b if b then a._btn_day:setBright(false)a._btn_day:setTouchEnabled(false)else a._btn_day:setBright(
true)a._btn_day:setTouchEnabled(true)end end function createTabEvent(a)local b={}b["Button_day"]=function()a:selectHandler()
end return b end _B(_M,"createTabSound",1936)end)_R("game/modules/actThirtyDay/ActThirtyDayDto",function(...)module(...,
seeall("lib.Class"),_PS)_B(_M,"new",2030)function ctor(a,b)a.id=b local c=nil c=g.databaseManager.achievementWeekThreeReader:getRowById(
b)a.name=c.name a.description=c.des or""a.icon=c.icon or"gameImage/icon/item/100001.png"a.levelLimit=0 a.priority=c.arrange_priority
a.openCopyChapters=nil a.openDialogId=nil a.mainType=c.main_type a.targetType=c.type a.targetNum=c.target_num or 1 a.targetId
=c.link_target_data a.linkId=c.link_target_id a.linkData=c.link_target_data a.rewards=c.reward a.score=c.score a.foreId=
tonumber(c.fore_achievement)if a.foreId==0 then a.foreId=nil end a.backId=c.back_achievement a.protoId=c.proto_id a.isShow
=c.is_show if a.isShow==0 then a.isShow=false else a.isShow=true end a.completeNum=0 end end)_R(
"game/modules/actThirtyDay/ActThirtyDayPanel",function(...)module(...,_SU"BasePanel",_PS)ActThirtyDayProxy=_RM
"actThirtyDay.ActThirtyDayProxy"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActThirtyDay1Cell=_RM
"actThirtyDay.cell.ActThirtyDay1Cell"ActThirtyDay2Cell=_RM"actThirtyDay.cell.ActThirtyDay2Cell"ActThirtyDay3Cell=_RM
"actThirtyDay.cell.ActThirtyDay3Cell"ActThirtyDay4Cell=_RM"actThirtyDay.cell.ActThirtyDay4Cell"ActThirtyDay5Cell=_RM
"actThirtyDay.cell.ActThirtyDay5Cell"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"ActThirtyDayCell=_RM
"actThirtyDay.ActThirtyDayCell"TabButtonList=_RU"TabButtonList"TYPE_SELECT_ONE=1 TYPE_SELECT_TWO=2 TYPE_SELECT_THREE=3
TYPE_SELECT_FOUR=4 function addNoter(a)regNotification(g.noteConst.NOYR_ACT_OPEN_THIRTYDAY_REWARD_UPDATE,a.refreshList,a)
regNotification(g.noteConst.NOYR_ACT_OPEN_THIRTYDAY_SELECT_DAY,a.dayBtnHandler,a)end function removeNoter(a)
removeNotification(g.noteConst.NOYR_ACT_OPEN_THIRTYDAY_REWARD_UPDATE,a)removeNotification(g.noteConst.NOYR_ACT_OPEN_THIRTYDAY_SELECT_DAY,
a)end function dispose(a)if a.cell_4 then a.cell_4:dispose()a.cell_4:removeFromParentAndCleanup(true)a.cell_4=nil end a._time_adapter1:dispose()a._time_adapter2:dispose()a.tabButtons:dispose()a.tabButtons=nil a._proxy
=nil a._panel=nil a.tamp=nil g.assetManager:removeSpriteFrameByName("UI_sevendayActivity")if a._list_day_adapter then a._list_day_adapter:dispose()
end a._list_day_adapter=nil if a._list_item_adapter then a._list_item_adapter:dispose()end a._list_item_adapter=nil a:removeNoter()
super.dispose(a)end function ctor(a,b)super.ctor(a,b)a.tamp=nil a._proxy=ActThirtyDayProxy:ins()a._proxy:checkDataAvialable(
function(...)a:dataReady()end)end function dataReady(a)a.day=a._proxy:getOpenServerDay()a._proxy:setDay(a.day)a.dayIndex
=1 g.assetManager:addSpriteFrameByName("UI_sevendayActivity")a:initLayout()a:addNoter()a:checkDayBtnRedPointShow()a:dayBtnHandler({
data=a.day})a:panelReady()end function initLayout(a)a._panel=g.baseJsonUI:new("UI_thirtydayActivity_mainMenu")a:addWidget(
a._panel)a._panel:addEvent(a:createTabEvent())a._panel:addTouchBeginSoundMap(a:createTabSound())a._btn_detail=a._panel:getUIByName(
"Button_details")a._btn_detail:setVisible(false)for b=1,4 do a["_img_red"..b]=a._panel:getUIByName("Image_red"..b)a[
"_img_red"..b]:setVisible(false)end a._btn_select_one=a._panel:getUIByName("Button_select_one")a._btn_select_two=a._panel:getUIByName(
"Button_select_two")a._btn_select_three=a._panel:getUIByName("Button_select_three")a._btn_select_four=a._panel:getUIByName(
"Button_select_four")a._panel_show=a._panel:getUIByName("Panel_show")a._lb_end=a._panel:getUIByName("Label_activityEnd")
a._lb_rewardend=a._panel:getUIByName("Label_rewardEnd")a._lb_end_time=a._panel:getUIByName("Label_activityTime")a._lb_rewardend_time
=a._panel:getUIByName("Label_rewardTime")g.util.addLabelStrokeHex(a._lb_end,"000000")g.util.addLabelStrokeHex(a._lb_rewardend,
"000000")g.util.addLabelStrokeHex(a._lb_end_time,"000000")g.util.addLabelStrokeHex(a._lb_rewardend_time,"000000")local c
=a._panel:getUIByName("ListView_reward")a._list_day_adapter=ListViewWithBaseCellAdapter:new()a._list_day_adapter:regUI(c,
ActThirtyDayCell,121,20)a._list_itme=a._panel:getUIByName("ListView_show")a._list_item_adapter=
ListViewWithBaseCellAdapter:new()a._list_item_adapter:regUI(a._list_itme,nil,166,5,1,166,0)a:closeTimeLblAdapter()a._time_adapter1
=LessTimeLabelAdapter:new()a._time_adapter1:regInfo(a._lb_end_time,a.lessTimerChangeFunc1,a,a._lessTimerComplete1,a)a._time_adapter1:setLessTime(
a:getLessTime1())a._time_adapter2=LessTimeLabelAdapter:new()a._time_adapter2:regInfo(a._lb_rewardend_time,a.lessTimerChangeFunc2,
a,a._lessTimerComplete2,a)a._time_adapter2:setLessTime(a:getLessTime2())a:initTabButton()a:setLableState()end function
initTabButton(a)a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,
0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))local b={}b[a._btn_select_one]=function()a:selectTabsHandler(
TYPE_SELECT_ONE)end b[a._btn_select_two]=function()a:selectTabsHandler(TYPE_SELECT_TWO)end b[a._btn_select_three]=
function()a:selectTabsHandler(TYPE_SELECT_THREE)end b[a._btn_select_four]=function()a:selectTabsHandler(TYPE_SELECT_FOUR)
end local c={a._btn_select_one,a._btn_select_two,a._btn_select_three,a._btn_select_four}a.tabButtons:setBtnList(c)a.tabButtons:setButtons(
b)a.tabButtons:setAllDefaultSound()a.tabButtons:setDefaultSelect(a._btn_select_one)end function setLableState(a)if a:getLessTime1()
>0 then a._lb_end_time:setVisible(true)a._lb_rewardend_time:setVisible(false)a._lb_end:setVisible(true)a._lb_rewardend:setVisible(
false)else a._lb_end_time:setVisible(false)a._lb_rewardend_time:setVisible(true)a._lb_end:setVisible(false)a._lb_rewardend:setVisible(
true)end end function setPanelData(a)local b=a._proxy.listData[a.day]a._btn_select_two:setTitleText(b[2]["des"])a._btn_select_three:setTitleText(
b[3]["des"])a:setListData()end function setListData(a)local b=a:getListData()if a.cell_4 then a.cell_4:dispose()a.cell_4:removeFromParentAndCleanup(true)a.cell_4=nil end if a.dayIndex==4 then a.cell_4=
ActThirtyDay4Cell:new()a.cell_4:setData(b[1])a._panel_show:addChild(a.cell_4)a._list_item_adapter:resetData({})a:checkTabBtnRedPoint(a.day)else a._list_item_adapter:resetData(b)a._list_item_adapter:selectedIndex(
1)a:checkTabBtnRedPoint(a.day)end end function getListData(a)local b={}if a.dayIndex==1 then b=a._proxy:getActiveThreeByDay(
a.day)a._list_item_adapter:regUI(a._list_itme,nil,166,5,1,166,0)a._list_item_adapter:regCellCreater(a.cell_1_Creater,a)
return b elseif a.dayIndex==2 then b=a._proxy:getActiveOneByDay(a.day)a._list_item_adapter:regUI(a._list_itme,nil,166,5,
1,166,0)a._list_item_adapter:regCellCreater(a.cell_2_Creater,a)return b elseif a.dayIndex==3 then b=a._proxy:getActiveTwoByDay(
a.day)a._list_item_adapter:regUI(a._list_itme,nil,166,5,1,166,0)a._list_item_adapter:regCellCreater(a.cell_3_Creater,a)
return b else b=a._proxy.listData[a.day][a.dayIndex]b[1]["cbfn"]=function()a:checkDayBtnRedPointShow()a:checkTabBtnRedPoint(
a.day)end return b end end function checkDayBtnRedPointShow(a)if not a._list_day_adapter then return end local b=a._list_day_adapter:getCurrentScrollPercent()
a._list_day_adapter:resetData(a._proxy:getDayListData())if b and tonumber(b)>=0 then a._list_day_adapter:jumpToPercent(b)
else a._list_day_adapter:jumpToIndex(a.day)end local c=a._list_day_adapter:getCellByIndex(a.day)if c then c:updateSelect(
true)end end function checkTabBtnRedPoint(a,b)if a._img_red1 then local c=a._proxy:getDailyRewardState(b)a._img_red1:setVisible(
c)end if a._img_red2 then local d=a._proxy:getActiveOneState(b)a._img_red2:setVisible(d)end if a._img_red4 then local e=
a._proxy:getActive4State(b)a._img_red4:setVisible(e)end end function cell_1_Creater(a,b,c)if c["type"]=="recharge"then
return a:cell_5_Creater(b,c)elseif not c["daily"]then return a:cell_2_Creater(b,c)end local d=a._list_item_adapter:getCellByCellTypeFromPool(
"1")if d~=nil then return d end c["cbfn"]=function()a:checkDayBtnRedPointShow()a:checkTabBtnRedPoint(c.day)end d=
ActThirtyDay1Cell:new()d:setCellType("1")return d end function cell_2_Creater(a,b,c)local d=a._list_item_adapter:getCellByCellTypeFromPool(
"2")if d~=nil then return d end d=ActThirtyDay2Cell:new()d:setCellType("2")return d end function cell_3_Creater(a,b,c)
local d=a._list_item_adapter:getCellByCellTypeFromPool("3")if d~=nil then return d end d=ActThirtyDay3Cell:new()d:setCellType(
"3")return d end function cell_4_Creater(a,b,c)local d=a._list_item_adapter:getCellByCellTypeFromPool("4")if d~=nil then
return d end d=ActThirtyDay4Cell:new()d:setCellType("4")return d end function cell_5_Creater(a,b,c)local d=a._list_item_adapter:getCellByCellTypeFromPool(
"5")if d~=nil then return d end d=ActThirtyDay5Cell:new()d:setCellType("5")return d end function closeTimeLblAdapter(a)
if a._time_adapter1 then a._time_adapter1:dispose()a._time_adapter1=nil end if a._time_adapter2 then a._time_adapter2:dispose()
a._time_adapter2=nil end end function getLessTime1(a)local at=a._proxy.activeTime and a._proxy.activeTime[a.day]local b=(
at and at["active_end_time"])or 30 local c=g.mainData.userdata.open_carnival3_info local d=(type(c)=="table"and tonumber(
c["time"]))or g.timeManager:getServerTime()local e=g.timeUtil:getToday0AmTimeStamp(d)local f=e+24*60*60*b return f-g.timeManager:getServerTime()
end function getLessTime2(a)local at=a._proxy.activeTime and a._proxy.activeTime[a.day]local b=(at and at[
"reward_end_time"])or 30 local c=g.mainData.userdata.open_carnival3_info local d=(type(c)=="table"and tonumber(c["time"]))
or g.timeManager:getServerTime()local e=g.timeUtil:getToday0AmTimeStamp(d)local f=e+24*60*60*b return f-g.timeManager:getServerTime()
end _B(_M,"lessTimerChangeFunc1",1050)function _lessTimerComplete1(a)a._time_adapter1:dispose()a:setLableState()end _B(
_M,"lessTimerChangeFunc2",1050)function _lessTimerComplete2(a)a._time_adapter2:dispose()end _B(_M,"refreshList",2472)
function dayBtnHandler(a,b)if not b then return end local c=b["data"]if c>a._proxy:getOpenServerDay()then g.moduleManager.open(
g.panelNameConst.actThirtyDayPreviewPanel,{day=c})return end if not a._list_day_adapter then return end local d=a._list_day_adapter:getCellByIndex(
a.day)if d then d:updateSelect(false)end a.day=c a._proxy:setDay(a.day)local e=a._list_day_adapter:getCellByIndex(a.day)
if e then e:updateSelect(true)end a.dayIndex=1 a.tabButtons:setDefaultSelect(a._btn_select_one)a:setPanelData()end _B(_M,
"selectTabsHandler",1239,"createTabEvent",4775,"createTabSound",3351,"backPanel",1557)function getName(a)return g.panelNameConst.actThirtyDayPanel
end end)_R("game/modules/actThirtyDay/ActThirtyDayProxy",function()return function(...)module(...,_SC"BaseProxy",_PS)
ActThirtyDayDto=_RM"actThirtyDay.ActThirtyDayDto"RpNode=_RS"redPoint.RpNode"_B(_M,"ins",951)function setDay(a,b)a._day=b
end function getDay(a)return a._day end _B(_M,"essentialData",676,"ctor",6780,"_isModuleRequestRepeat",88,
"_fixedTimeRefreshData",117)function _moduleRequestMethodName(a)return g.netConst.CS_ACT_THIRTY_DAY_GET_INFO end _B(_M,
"_moduleRequest",6705,"parseData",7644,"createData",7898,"initAchievementList",3582,"setAchievementList",3625,
"initDatas",8343)function refreshDatas(a,b)if not b.data then return end for c,d in pairs(b.data)do if type(d.data)==
"table"then a:updateAchievementCompleteNum(d.achieve_id,d.data[2])else a:updateAchievementCompleteNum(d.achieve_id,d.data)
end end sendNotification(g.noteConst.NOYR_ACT_OPEN_THIRTYDAY_REWARD_UPDATE)end function updateAchievementCompleteNum(a,b,
c)if a.achievementList[b]then a.achievementList[b].number=c local d=ActThirtyDayDto:new(b)if d.targetNum<=c then a.achievementList[
b].isGet=1 end end end _B(_M,"getOpenServerDay",2977)function initListData(a)a.listData={}local b=g.databaseManager.activityOpenCarnival3:getAllIds()
for c,d in ipairs(b)do local e=g.databaseManager.activityOpenCarnival3:getRowById(d)a.activeTime[d]={active_end_time=e.active_end_time,
reward_end_time=e.reward_end_time}a.listData[d]={}a.listData[d][1]={dayReward={daily_raward=e.daily_award,day=e.day,id=d},
active_ids=e.active_three_ids,recharge=e.recharge}a.listData[d][2]={des=e.des_one,active_ids=e.active_one_ids,id=d}a.listData[
d][3]={des=e.des_two,active_ids=e.active_two_ids,id=d}a.listData[d][4]={{goods=e.goods,total_price=e.total_price,
half_price=e.half_price,day=e.day,id=d}}end end function getDayListData(a,b)local c=g.databaseManager.activityOpenCarnival3:getAllIds()
local d={}for e,f in ipairs(c)do local h=g.databaseManager.activityOpenCarnival3:getRowById(f)local i={}i.day=f or e i.dayNum
=h.day i.itemIcon=h.source_array i.title_name=h.title_name i.cbFun=function(a)b(a)end table.insert(d,i)end return d end
function _rechargeChange(a)a.curRecharge=(g.mainData.userdata.gold_recharge_accum_all-a.last_recharge_accum)/10 local b=
a:getOpenServerDay()if a:checkActTimeOver(b)then return end for c=1,b do a:resetRechargeData(c)end a:clearStateByDay(b)a:getState()
a.curRecharge=0 sendNotification(g.noteConst.NOYR_ACT_OPEN_THIRTYDAY_REWARD_UPDATE)a.last_recharge_accum=g.mainData.userdata.gold_recharge_accum_all
end _B(_M,"resetRechargeData",7450)function checkActGetRewardTimeOver(a)local b=a.activeTime[1].reward_end_time local c=
g.timeManager:getServerTime()-1 local d=g.mainData.userdata.open_carnival3_info local e=tonumber(d and d.time)or g.timeManager:getServerTime()
local f=g.timeUtil:getToday0AmTimeStamp(e)local h=c-f return math.ceil(h/86400)>b end function checkActTimeOver(a,b)
local c=a.activeTime[1].active_end_time local d=g.mainData.userdata.open_carnival3_info local e=tonumber(d and d.time)or
g.timeManager:getServerTime()local f=g.timeManager:getServerTime()-1 local h=g.timeUtil:getToday0AmTimeStamp(e)local i=f
-h return math.ceil(i/86400)>c end function receiveActiveReward(a,b,c,d)if a:checkActGetRewardTimeOver()then g.alertSuspend:showAlert(
lang"newYear_5")return end local e=function(e,f)a:onReceiveActiveReward(e,f,c,d,b)end g.network:sendMsg(g.netConst.CS_ACT_THIRTY_DAY_GET_ACTIVE_REWARD,
e,{b,c},true)end function onReceiveActiveReward(a,b,c,d,e,f)a.achievementList[d].isReceive=1 a:clearStateByDay(f)if e
then e()end sendNotification(g.noteConst.NOYR_ACT_OPEN_THIRTYDAY_REWARD_UPDATE)end function receiveDailyReward(a,b,c)if
a:checkActGetRewardTimeOver()then g.alertSuspend:showAlert(lang"newYear_5")return end local d=function(d,e)a:onReceiveDailyReward(
d,e,b,c)end g.network:sendMsg(g.netConst.CS_ACT_THIRTY_DAY_GET_DAILY_REWARD,d,{b},true)end function onReceiveDailyReward(
a,b,c,d,e)a.datas[tostring(d)].daily_reward=1 a.datas[tostring(d)].isGet=1 local f=a:getDataByDay(d).active_three for h,
i in ipairs(f)do if i.daily then i.isReceive=1 end end a:clearStateByDay(d)if e then e()end sendNotification(g.noteConst.NOYR_ACT_OPEN_THIRTYDAY_REWARD_UPDATE)
end function receiveRechargeReward(a,b,c,d)if a:checkActGetRewardTimeOver()then g.alertSuspend:showAlert(lang"newYear_5")
return end local e=function(e,f)a:onReceiveRechargeReward(e,f,b,c,d)end g.network:sendMsg(g.netConst.CS_ACT_THIRTY_DAY_GET_RECHARGE_REWARD,
e,{b,c},true)end function onReceiveRechargeReward(a,b,c,d,e,f)table.insert(a.datas[tostring(d)].recharge.reward,e)local
h=a:getDataByDay(d).active_three for i,j in ipairs(h)do if j.type and j.type=="recharge"then if e==j[1]then j.isReceive=
1 j.isGet=1 end end end a:clearStateByDay(d)if f then f()end sendNotification(g.noteConst.NOYR_ACT_OPEN_THIRTYDAY_REWARD_UPDATE)
end function receiveDiscountReward(a,b,c)if a:checkActGetRewardTimeOver()then g.alertSuspend:showAlert(lang"newYear_5")
return end local d=function(d,e)a:onReceiveDiscountReward(d,e,b,c)end g.network:sendMsg(g.netConst.CS_ACT_THIRTY_DAY_GET_DISCOUNT_REWARD,
d,{b,200023},true)end _B(_M,"onReceiveDiscountReward",3535)function buyDiscount(a,b,c,d,e,f)if a:checkActGetRewardTimeOver()
then g.alertSuspend:showAlert(lang"newYear_5")return end local h=function(g,h)a:onBuyDiscount(g,h,b,c,d,e,f)end g.network:sendMsg(
g.netConst.CS_ACT_THIRTY_DAY_BUY_DISCOUNT,h,{b,c,d,e})end _B(_M,"onBuyDiscount",5879,"checkRechargeIsGet",1529,
"checkRechargeIsReceive",3135,"getDataByDay",1260,"getActiveIndexByDayAndAid",4736,"getActiveOneByDay",2678,
"getActiveTwoByDay",1604,"getActiveThreeByDay",2679,"sortByGet",5758,"getDailyRewardState",6254,"getActiveOneState",5398,
"getActive4State",6731,"checkActRedPointByDay",5575,"clearStateByDay",2674)function creatRpNode(a)a.rpNode_root=RpNode:new()
a.rpNode_root:setRootChangeCallback(function(b)a:onRpNodeRootChange(b)end)for b=1,16 do a["rpNode_"..b]=RpNode:new()a[
"rpNode_"..b]:setLeafCheckCallback(function()return a:checkActRedPointByDay(b)end)a.rpNode_root:addChild(a["rpNode_"..b])
end end _B(_M,"getState",1307)function onRpNodeRootChange(a,b)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{
key=g.menuConst.MAIN_MENU_QIRIHUODONG3,isShow=b,isAct=true})end do local function b(a)return a=="err"or a=="fail"or a==
false or(type(a)=="table"and(a.err=="err"or a.err=="fail"or a.ret=="err"or a.ret=="fail"))end local e=
onReceiveActiveReward function onReceiveActiveReward(a,c,...)if b(c)then return end return e(a,c,...)end local f=
onReceiveRechargeReward function onReceiveRechargeReward(a,c,...)if b(c)then return end return f(a,c,...)end local h=
onReceiveDailyReward function onReceiveDailyReward(a,c,...)if b(c)then return end return h(a,c,...)end local i=
onReceiveDiscountReward function onReceiveDiscountReward(a,c,...)if b(c)then return end return i(a,c,...)end local j=
onBuyDiscount function onBuyDiscount(a,c,...)if b(c)then return end return j(a,c,...)end function onRechargeAccum(a,b)if
not b or not b.data then return end local c=tonumber(b.data.num)or 0 local d=a:getOpenServerDay()if a:checkActTimeOver(d)
then return end a.recharge_num=a.recharge_num+c for e=1,d do a:resetRechargeData(e)end sendNotification(g.noteConst.NOYR_ACT_OPEN_THIRTYDAY_REWARD_UPDATE)
end end end end,true)_R("game/modules/actThirtyDay/cell/ActThirtyDay1Cell",function(...)module(...,_SM
"actSevenDayTwo.cell.ActSevenDayTwo1Cell",_PS)ActThirtyDayProxy=_RM"actThirtyDay.ActThirtyDayProxy"_B(_M,"ctor",1571)
function getHandler(a)local b=function()if a.cbfn then a.cbfn()end a:setBtnState()g.rewardManager:addRewardsByFixTb(a.reward,
false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)end a.proxy:receiveDailyReward(a.id,b)end
function createTabEvent(a)local b={}b["Button_get"]=function()a:getHandler()end return b end end)_R(
"game/modules/actThirtyDay/cell/ActThirtyDay2Cell",function(...)module(...,_SM"actSevenDayTwo.cell.ActSevenDayTwo2Cell",
_PS)ActThirtyDayProxy=_RM"actThirtyDay.ActThirtyDayProxy"ActThirtyDayDto=_RM"actThirtyDay.ActThirtyDayDto"_B(_M,"ctor",
1571)function setData(a,b)a.day=b.day a.number=b["number"]a.isGet=b["isGet"]a.achieveId=b["achieveId"]a.isReceive=b[
"isReceive"]a.dto=ActThirtyDayDto:new(a.achieveId)a.reward=a.dto["rewards"]a.label_condition:setText(a.dto["name"])if a.number
>-1 then if a.dto["targetNum"]<a.number then a.number=a.dto["targetNum"]end a.label_num:setText(string.format("(%s/%s)",
a.number,a.dto["targetNum"]))else a.label_num:setText(" ")end local c=a.label_condition:getSize()a.label_num:setPosition(
ccp(c.width+44,15))a:closeItems()for d=1,#a.reward do local e=g.priceIconFactory:createIconByTable(a.reward[d],g.priceTypeConst.TYPE_5,
true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a:addChild(e)local f=20+(105*(d-1))e:setPosition(ccp(f,15))a.items[d]=e
end a:setBtnState()end function getHandler(a)if a.isGet==0 then if a.proxy:checkActTimeOver(a.day)then g.alertSuspend:showAlert(
lang("actSevenDay_1"))return end g.linkTargetManager:linkById(a.dto.linkId,a.dto.linkData)return end local b=function()g.rewardManager:addRewardsByFixTb(
a.reward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)end a.proxy:receiveActiveReward(a.day,
a.achieveId,b)end function createTabEvent(a)local b={}b["Button_get"]=function()a:getHandler()end b["Button_go"]=
function()g.linkTargetManager:linkById(a.dto.linkId,a.dto.linkData)end return b end end)_R(
"game/modules/actThirtyDay/cell/ActThirtyDay3Cell",function(...)module(...,_SM"actSevenDayTwo.cell.ActSevenDayTwo3Cell",
_PS)ActThirtyDayProxy=_RM"actThirtyDay.ActThirtyDayProxy"ActThirtyDayDto=_RM"actThirtyDay.ActThirtyDayDto"
ActSevenDayTwo3ItemCell=_RM"actSevenDayTwo.cell.ActSevenDayTwo3ItemCell"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"_B(_M,"ctor",1571,"sureBuy",8021)end)_R("game/modules/actThirtyDay/cell/ActThirtyDay4Cell",
function(...)module(...,_SM"actSevenDayTwo.cell.ActSevenDayTwo4Cell",_PS)ActThirtyDayProxy=_RM
"actThirtyDay.ActThirtyDayProxy"_B(_M,"ctor",1571)function buyHandler(a)if a.proxy:checkActTimeOver(a.id)then g.alertSuspend:showAlert(
lang("actSevenDay_1"))return end if not g.spendManager:checkIsEnoughByFixSingleData(a.goodsDatas["half_price"][1],true)
then return end local b=function()a:setBtnState()g.rewardManager:addRewardsByFixTb(a.rewards,false)g.spendManager:spendByFixSingleData(
a.spend)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.rewards)end a.proxy:receiveDiscountReward(a.id,b)
end _B(_M,"createTabEvent",2604)end)_R("game/modules/actThirtyDay/cell/ActThirtyDay5Cell",function(...)module(...,_SM
"actSevenDayTwo.cell.ActSevenDayTwo5Cell",_PS)ActThirtyDayProxy=_RM"actThirtyDay.ActThirtyDayProxy"_B(_M,"ctor",1571)
function getHandler(a)if g.util:checkBagsFullByRewards(a.reward)then return end local b=function()a:setBtnState()g.rewardManager:addRewardsByFixTb(
a.reward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)end a.proxy:receiveRechargeReward(a.day,
a.rechargeNum,b)end function createTabEvent(a)local b={}b["Button_get"]=function()a:getHandler()end b["Button_go"]=
function()local nb=math.max(10,(tonumber(a.rechargeNum)or 6)*10)g.SDKUtil.pay(tostring(a.day or 1),tostring(nb),"04","ThirtyDayRecharge","NB","",{42,tonumber(a.day)or 1,nb})end return b end end)_R(
"game/modules/actThirtyDay/preview/ActThirtyDayPreviewPanel",function(...)module(...,_SM
"actSevenDayTwo.preview.ActSevenDayTwoPreviewPanel",_PS)_B(_M,"dispose",224)function setData(a,b)local c=g.databaseManager.activityOpenCarnival3:getRowById(
b["day"])local d={}d[1]={title=lang("actSevenDay_2"),reward=c["daily_award"]}d[2]={title=lang("actSevenDay_3"),reward=c[
"task_preview"]}d[3]={title=lang("actSevenDay_4"),reward=c["goods"]}a._listViewAdapter:resetData(d)end function getName(
a)return g.panelNameConst.actThirtyDayPreviewPanel end end)
