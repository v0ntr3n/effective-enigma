local _P=require("packs.init")local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SU=_P.su local
_SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru _R(
"game/modules/activitySevenDay/ActSevenDayBtn",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",3144)function
initLayout(a)a.panel=g.baseJsonUI:new("UI_sevendayActivityIcon")a:addChild(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(
a:createTabSound())a.Button_day=a.panel:getUIByName("Button_day")a.Label_name=a.panel:getUIByName("Label_name")a.Label_day
=a.panel:getUIByName("Label_dayNum")local b,c=a.Label_day:getPosition()a.Label_day:setPosition(ccp(b+20,c))a.pl_day=a.panel:getUIByName(
"Panel_day")g.util.addLabelStrokeHex(a.Label_name,"932f12",2)a.Panel_item=a.panel:getUIByName("Panel_item")a.Image_red=a.panel:getUIByName(
"Image_red")a:showRedPoint(false)end _B(_M,"showRedPoint",927,"initIcon",5157)function setData(a,b)a.day=b["day"]a.cbFun
=b["cbFun"]a.itemIcon=b["itemIcon"]a.Label_name:setText(b["title_name"])a.Label_day:setText(a.day)a:initIcon()end
function createTabEvent(a)local b={}b["Button_day"]=function()if a.cbFun then a.cbFun(a.day)end end return b end _B(_M,
"createTabSound",1936,"setSelected",1621,"cancelSelected",1622,"createInstance",239,"dispose",224)end)_R(
"game/modules/activitySevenDay/ActSevenDayDTO",function(...)module(...,seeall("lib.Class"),_PS)_B(_M,"new",2030)function
ctor(a,b)a.id=b local c=nil c=g.databaseManager.achievementWeekOneReader:getRowById(b)a.name=c.name a.description=c.des
a.icon=c.icon or"gameImage/icon/item/100001.png"a.levelLimit=0 a.priority=c.arrange_priority a.openCopyChapters=nil a.openDialogId
=nil a.mainType=c.main_type a.targetType=c.type a.targetNum=c.target_num or 1 a.targetId=c.link_target_data a.linkId=c.link_target_id
a.linkData=c.link_target_data local d=g.mainData.userdata:checkActRewardIsChange()a.rewards=c["reward"..d]a.score=c.score
a.foreId=tonumber(c.fore_achievement)if a.foreId==0 then a.foreId=nil end a.backId=c.back_achievement a.protoId=c.proto_id
a.isShow=c.is_show if a.isShow==0 then a.isShow=false else a.isShow=true end a.completeNum=0 end end)_R(
"game/modules/activitySevenDay/ActSevenDayDetailsPanel",function(...)module(...,_SU"BasePanel",_PS)function ctor(a)super.ctor(
a)a:initlayout()a:setOutSideClose(true)end function initlayout(a)a.panel=g.baseJsonUI:new("UI_sevendayActivity_details")
a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())for b=1,4 do a[
"label_name"..b]=a.panel:getUIByName("Label_name"..b)a["panel_hero"..b]=a.panel:getUIByName("Panel_hero"..b)end a.heroTab
=g.databaseManager.currentConfigReader:getSevenRewardHero()for c,d in ipairs(a.heroTab)do local e,f=a:newHero(d[1])if d[
2]==1 then e:setScaleX(-1)else e:setScaleX(1)end e:setPosition(ccp(75,0))a["panel_hero"..c]:addNode(e)a["label_name"..c]:setText(
f["name"])end end function newHero(a,b)local c=g.databaseManager.heroReader:getRowById(b)if c.motion_id==nil then Logger.showFatal(
"7天活动，没有找到英雄的motion_id，npcId是："..b)end local d={type=g.modelConst.MT_USERSPRITE,motion_id=c.motion_id}local e=g.actionDisplayManager:getActionSprite(
d)return e,c end function createTabEvent(a)local b={}b["Panel_hero1"]=function()a:detail(a.heroTab[1][1])end b[
"Panel_hero2"]=function()a:detail(a.heroTab[2][1])end b["Panel_hero3"]=function()a:detail(a.heroTab[3][1])end b[
"Panel_hero4"]=function()a:detail(a.heroTab[4][1])end return b end function createTabSound(a)local b={}b["Panel_hero1"]=
g.soundConst.SOUND_UI_NORMAL_TABBUTTON b["Panel_hero2"]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON b["Panel_hero3"]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
b["Panel_hero4"]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON return b end function detail(a,b)g.moduleManager.open(g.panelNameConst.heroInfoTips,{
hid=b})end function getName(a)return g.panelNameConst.actSevenDayDetailsPanel end _B(_M,"dispose",2)end)_R(
"game/modules/activitySevenDay/ActSevenDayPanel",function(...)module(...,_SU"BasePanel",_PS)ActSevenDayProxy=_RM
"activitySevenDay.ActSevenDayProxy"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActSevenDay1Cell=_RM
"activitySevenDay.cell.ActSevenDay1Cell"ActSevenDay2Cell=_RM"activitySevenDay.cell.ActSevenDay2Cell"ActSevenDay3Cell=_RM
"activitySevenDay.cell.ActSevenDay3Cell"ActSevenDay4Cell=_RM"activitySevenDay.cell.ActSevenDay4Cell"ActSevenDay5Cell=_RM
"activitySevenDay.cell.ActSevenDay5Cell"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"ActSevenDayBtn=_RM
"activitySevenDay.ActSevenDayBtn"TabButtonList=_RU"TabButtonList"TYPE_SELECT_ONE=1 TYPE_SELECT_TWO=2 TYPE_SELECT_THREE=3
TYPE_SELECT_FOUR=4 function ctor(a,b)super.ctor(a,b)a.tamp=nil a.proxy=ActSevenDayProxy:ins()a.proxy:checkDataAvialable(
function(...)a:dataReady()end)end function dataReady(a)a.day=a.proxy:getOpenServerDay()a.dayIndex=1 g.stat.sendStat(g.pointConst.POINT_OPEN_ACTIVITY)
g.assetManager:addSpriteFrameByName("UI_sevendayActivity")a:initlayout()a:initDayButton()a:initList()a:setPanelData()a:addNoter()
a:checkDayBtnRedPointShow()a:dayBtnHandler(a.day)a:panelReady()end function addNoter(a)regNotification(g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_RECEIVE_ACTIVE_REWARD,
a.refreshList,a)end function removeNoter(a)removeNotification(g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_RECEIVE_ACTIVE_REWARD,
a)end function initlayout(a)a.panel=g.baseJsonUI:new("UI_sevendayActivityMainMenu")a:addWidget(a.panel)a.panel:addEvent(
a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.button_seven=a.panel:getUIByName("Button_day")a.Image_red
=a.panel:getUIByName("Image_red")a.Image_red1=a.panel:getUIByName("Image_red1")a.Image_red2=a.panel:getUIByName(
"Image_red2")a.Image_red3=a.panel:getUIByName("Image_red3")a.Image_red4=a.panel:getUIByName("Image_red4")a.panel_arrange
=a.panel:getUIByName("Panel_arrange")local b=a.panel:getUIByName("Label_dayNum")local c,d=b:getPosition()b:setPosition(
ccp(c+20,d))a.Image_red:setVisible(false)a.Image_red1:setVisible(false)a.Image_red2:setVisible(false)a.Image_red3:setVisible(
false)a.Image_red4:setVisible(false)a.button_select_one=a.panel:getUIByName("Button_select_one")a.button_select_two=a.panel:getUIByName(
"Button_select_two")a.button_select_three=a.panel:getUIByName("Button_select_three")a.button_select_four=a.panel:getUIByName(
"Button_select_four")a.listView_item=a.panel:getUIByName("ListView_show")a.panel_show=a.panel:getUIByName("Panel_show")a.label_activityEnd
=a.panel:getUIByName("Label_activityEnd")a.label_rewardEnd=a.panel:getUIByName("Label_rewardEnd")a.label_actEndTime=a.panel:getUIByName(
"Label_activityTime")a.label_rewardEndTime=a.panel:getUIByName("Label_rewardTime")a.Label_name7=a.panel:getUIByName(
"Label_name7")g.util.addLabelStrokeHex(a.Label_name7,"932f12")g.util.addLabelStrokeHex(a.label_activityEnd,"000000")g.util.addLabelStrokeHex(
a.label_rewardEnd,"000000")g.util.addLabelStrokeHex(a.label_actEndTime,"000000")g.util.addLabelStrokeHex(a.label_rewardEndTime,
"000000")a:initTabButton_select()a:closeTimeLblAdapter()a._timeLblAdapter1=LessTimeLabelAdapter:new()a._timeLblAdapter1:regInfo(
a.label_actEndTime,a._lessTimerChangeFunc1,a,a._lessTimerComplete1,a)a._timeLblAdapter1:setLessTime(a:getLessTime1())a._timeLblAdapter2
=LessTimeLabelAdapter:new()a._timeLblAdapter2:regInfo(a.label_rewardEndTime,a._lessTimerChangeFunc2,a,a._lessTimerComplete2,
a)a._timeLblAdapter2:setLessTime(a:getLessTime2())a:setlableState()end _B(_M,"setlableState",6365,"refreshList",2472)
function checkDayBtnRedPointShow(a)for b=1,6 do a.dayBtns[b]:showRedPoint(a.proxy["rpNode_"..b]:getState())end a.Image_red:setVisible(
a.proxy["rpNode_7"]:getState())end function checkTabBtnRedPoint(a,b)if a.Image_red1 then local c=a.proxy:getDailyRewardState(
b)a.Image_red1:setVisible(c)end if a.Image_red2 then local d=a.proxy:getActiveOneState(b)a.Image_red2:setVisible(d)end
if a.Image_red3 then local e=a.proxy:getActiveTwoState(b)a.Image_red3:setVisible(e)end if a.Image_red4 then local f=a.proxy:getActive4State(
b)a.Image_red4:setVisible(f)end end function initDayButton(a)a.dayBtns={}for b=1,6 do a.dayBtns[b]=ActSevenDayBtn:new()a.panel_arrange:addChild(
a.dayBtns[b])a.dayBtns[b]:setPosition(ccp(10+(120*(b-1)),-10))local c=g.databaseManager.activityOpenCarnival:getRowById(
b)local d={}d["day"]=b d["itemIcon"]=c["source_array"]d["title_name"]=c["title_name"]d["cbFun"]=function(b)a:dayBtnHandler(
b)end a.dayBtns[b]:setData(d)end end function dayBtnHandler(a,b)if b>a.proxy:getOpenServerDay()then g.moduleManager.open(
g.panelNameConst.actSevenDayPreviewPanel,{day=b})return end a.day=b for c,d in ipairs(a.dayBtns)do d:cancelSelected()a.button_seven:setBright(
true)a.button_seven:setTouchEnabled(true)end if a.dayBtns[a.day]then a.dayBtns[a.day]:setSelected()a.button_seven:setBright(
true)a.button_seven:setTouchEnabled(true)else a.button_seven:setBright(false)a.button_seven:setTouchEnabled(false)end a.dayIndex
=1 a.tabSelectButtons:setDefaultSelect(a.button_select_one)a:setPanelData()end _B(_M,"initTabButton_select",7948,
"selectTabsHandler",1239)function createTabEvent(a)local b={}b["Button_exit"]=function()a:close()end b["Button_day"]=
function()a:dayBtnHandler(7)end b["Button_details"]=function()g.moduleManager.open(g.panelNameConst.actSevenDayDetailsPanel)
end return b end function createTabSound(a)local b={}b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_day"]=
g.soundConst.SOUND_UI_NORMAL_TABBUTTON b["Button_details"]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON return b end function
initList(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listView_item,nil,155,2,1,655,
0)end _B(_M,"setPanelData",5047,"closeTimeLblAdapter",4262,"backPanel",1557,"getLessTime1",5860,"getLessTime2",5861,
"_lessTimerChangeFunc1",1050,"_lessTimerComplete1",1072,"_lessTimerChangeFunc2",1050)function _lessTimerComplete2(a)a._timeLblAdapter2:dispose()
end function setListData(a)local b=a:getlistData()if a.cell_4 then a.cell_4:dispose()a.cell_4:removeFromParentAndCleanup(true)a.cell_4=nil end if a.dayIndex==4 then a.cell_4=ActSevenDay4Cell:new()a.cell_4:setData(
b[1])a.panel_show:addChild(a.cell_4)a._listViewAdapter:resetData({})a:checkTabBtnRedPoint(a.day)else a._listViewAdapter:resetData(b)a._listViewAdapter:selectedIndex(1)a:checkTabBtnRedPoint(a.day)end
end function getlistData(a)local b={}if a.dayIndex==1 then b=a.proxy:getActiveThreeByDay(a.day)a._listViewAdapter:regUI(
a.listView_item,nil,155,5,1,655,0)a._listViewAdapter:regCellCreater(a.cell_1_Creater,a)return b elseif a.dayIndex==2
then b=a.proxy:getActiveOneByDay(a.day)a._listViewAdapter:regUI(a.listView_item,nil,155,5,1,655,0)a._listViewAdapter:regCellCreater(
a.cell_2_Creater,a)return b elseif a.dayIndex==3 then b=a.proxy:getActiveTwoByDay(a.day)a._listViewAdapter:regUI(a.listView_item,
nil,155,5,1,655,0)a._listViewAdapter:regCellCreater(a.cell_3_Creater,a)return b else b=a.proxy.listData[a.day][a.dayIndex]
b[1]["cbfn"]=function()a:checkDayBtnRedPointShow()a:checkTabBtnRedPoint(a.day)end return b end end function
cell_1_Creater(a,b,c)if c["type"]=="recharge"then return a:cell_5_Creater(b,c)elseif not c["daily"]then return a:cell_2_Creater(
b,c)end local d=a._listViewAdapter:getCellByCellTypeFromPool("1")if d~=nil then return d end c["cbfn"]=function()a:checkDayBtnRedPointShow()
a:checkTabBtnRedPoint(c.day)end d=ActSevenDay1Cell:new()d:setCellType("1")return d end function cell_2_Creater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("2")if d~=nil then return d end d=ActSevenDay2Cell:new()d:setCellType(
"2")return d end function cell_3_Creater(a,b,c)local d=a._listViewAdapter:getCellByCellTypeFromPool("3")if d~=nil then
return d end d=ActSevenDay3Cell:new()d:setCellType("3")return d end function cell_4_Creater(a,b,c)local d=a._listViewAdapter:getCellByCellTypeFromPool(
"4")if d~=nil then return d end d=ActSevenDay4Cell:new()d:setCellType("4")return d end function cell_5_Creater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("5")if d~=nil then return d end d=ActSevenDay5Cell:new()d:setCellType(
"5")return d end function getName(a)return g.panelNameConst.actSevenDayPanel end function dispose(a)if a.cell_4 then a.cell_4:dispose()a.cell_4:removeFromParentAndCleanup(true)a.cell_4=nil end a._timeLblAdapter1:dispose()
a._timeLblAdapter2:dispose()a:removeNoter()a.panel=nil a.tabSelectButtons:dispose()a.tabSelectButtons=nil a.proxy=nil g.assetManager:removeSpriteFrameByName(
"UI_sevendayActivity")super.dispose(a)end end)_R("game/modules/activitySevenDay/ActSevenDayProxy",function()return
function(...)module(...,_SC"BaseProxy",_PS)TaskNote=_RC"TaskNote"ActSevenDayDTO=_RM"activitySevenDay.ActSevenDayDTO"
RpNode=_RS"redPoint.RpNode"_B(_M,"ins",951,"essentialData",676)function ctor(a)super.ctor(a)a.is4Rpshow={}a.second=g.timeUtil:getSecondByString(
g.openServerTime)a.activeTime={}a.achievementList={}a.isModuleRequestRepeat=false a.datas={}a:initListData()
regNotification(g.netConst.SC_ACTIVITY_GETNEWACHIEVEMENT_OPEN_ONE,a.refreshDatas,a)regNotification(g.noteConst.FIXED_TIME_REACH,
a._fixedTimeRefreshData,a)a.last_recharge_accum=g.mainData.userdata.gold_recharge_accum_all a.curRecharge=0 a.recharge_num
=0 regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)g.mainData.userdata:bindSetter(
"gold_recharge_accum_all",a._rechargeChange,a)a:creatRpNode()end function _rechargeChange(a)a.curRecharge=(g.mainData.userdata.gold_recharge_accum_all
-a.last_recharge_accum)/10 local b=a:getOpenServerDay()if a:checkActTimeOver(b)then return end for c=1,b do a:resetRechargeData(
c)end a:clearStateByDay(b)a:getState()a.curRecharge=0 sendNotification(g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_RECEIVE_ACTIVE_REWARD)
a.last_recharge_accum=g.mainData.userdata.gold_recharge_accum_all end function onRechargeAccum(a,b)local c=b.data.num
local d=a:getOpenServerDay()if a:checkActTimeOver(d)then return end a.recharge_num=a.recharge_num+c for e=1,d do a:resetRechargeData(
e)end sendNotification(g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_RECEIVE_ACTIVE_REWARD)end _B(_M,"_fixedTimeRefreshData",117,
"_moduleRequest",6705,"creatRpNode",6515,"getState",1307,"clearStateByDay",2674)function checkActRedPointByDay(a,b)local
c=a.datas[tostring(b)]if not c then return false end if a:getDailyRewardState(b)then return true end if a:getActiveOneState(
b)then return true end if a:getActiveTwoState(b)then return true end if a:getActive4State(b)then return true end return
false end _B(_M,"getDailyRewardState",6254)function getActiveOneState(a,b)local c=a.datas and a.datas[tostring(b)]if
type(c)~="table"or type(c.active_one)~="table"then return false end for d,e in pairs(c.active_one)do if type(e)=="table"
and e.isGet==1 and e.isReceive==0 then return true end end return false end function getActiveTwoState(a,b)local c=a.datas
and a.datas[tostring(b)]if type(c)~="table"or type(c.active_two)~="table"then return false end for d,e in pairs(c.active_two)
do if type(e)=="table"and e.isGet==1 and e.isReceive==0 then return true end end return false end _B(_M,
"getActive4State",6731)function onRpNodeRootChange(a,b)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_QIRIHUODONG,
isShow=b,isAct=true})end function refreshDatas(a,b)if not b.data then return end for c,d in pairs(b.data)do if type(d.data)
=="table"then a:updateAchievementCompleteNum(d.achieve_id,d.data[2])else a:updateAchievementCompleteNum(d.achieve_id,d.data)
end end sendNotification(g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_RECEIVE_ACTIVE_REWARD)end function
updateAchievementCompleteNum(a,b,c)if a.achievementList[b]then a.achievementList[b].number=c local d=ActSevenDayDTO:new(
b)if d.targetNum<=c then a.achievementList[b].isGet=1 end end end function initAchievementList(a)for b,c in pairs(a.datas
or{})do if type(c)=="table"then a:setAchievementList(c.active_one)a:setAchievementList(c.active_two)a:setAchievementList(
c.active_three)end end end _B(_M,"setAchievementList",3625,"getOpenServerDay",2977)function initListData(a)a.listData={}
local b=g.databaseManager and(g.databaseManager.activityOpenCarnival or g.databaseManager.activityOpenCarnivalReader)if
not b then return end for c=1,7 do local d=b:getRowById(c)a.activeTime[c]={active_end_time=d.active_end_time,
reward_end_time=d.reward_end_time}a.listData[c]={}a.listData[c][1]={dayReward={daily_raward=d.daily_award,day=d.day},
active_ids=d.active_three_ids,recharge=d.recharge}a.listData[c][2]={des=d.des_one,active_ids=d.active_one_ids}a.listData[
c][3]={des=d.des_two,active_ids=d.active_two_ids}a.listData[c][4]={{goods=d.goods,total_price=d.total_price,half_price=d.half_price,
day=d.day,buy_level_limit=d.buy_level_limit}}end end function receiveActiveReward(a,b,c,d,e)if a:checkActGetRewardTimeOver(
b)then g.alertSuspend:showAlert(lang"actSevenDay_1")return end local f=function(c,f)a:onReceiveActiveReward(c,f,d,e,b)
end g.network:sendMsg(g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_RECEIVE_ACTIVE_REWARD,f,{d},true)end function
onReceiveActiveReward(a,b,c,d,e,f)a.achievementList[d].isReceive=1 a:clearStateByDay(f)if e then e()end sendNotification(
g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_RECEIVE_ACTIVE_REWARD)end function receiveRechargeReward(a,b,c,d)if a:checkActGetRewardTimeOver(
b)then g.alertSuspend:showAlert(lang"actSevenDay_1")return end local e=function(e,f)a:onReceiveRechargeReward(e,f,b,c,d)
end g.network:sendMsg(g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_RECEIVE_RECHARGE_REWARD,e,{b,c},true)end function
onReceiveRechargeReward(a,b,c,d,e,f)table.insert(a.datas[tostring(d)].recharge.reward,e)local h=a:getDataByDay(d).active_three
for i,j in ipairs(h)do if j.type and j.type=="recharge"then if e==j[1]then j.isReceive=1 j.isGet=1 end end end a:clearStateByDay(
d)if f then f()end sendNotification(g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_RECEIVE_ACTIVE_REWARD)end function
receiveDailyReward(a,b,c)if a:checkActGetRewardTimeOver(b)then g.alertSuspend:showAlert(lang"actSevenDay_1")return end
local d=function(d,e)a:onReceiveDailyReward(d,e,b,c)end g.network:sendMsg(g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_RECEIVE_DAILY_REWARD,
d,{b},true)end function onReceiveDailyReward(a,b,c,d,e)a.datas[tostring(d)].daily_reward=1 a.datas[tostring(d)].isGet=1
local f=a:getDataByDay(d).active_three for h,i in ipairs(f)do if i.daily then i.isReceive=1 i.isGet=1 end end a:clearStateByDay(
d)if e then e()end sendNotification(g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_RECEIVE_ACTIVE_REWARD)end function
receiveDiscountReward(a,b,c)if a:checkActGetRewardTimeOver(b)then g.alertSuspend:showAlert(lang"actSevenDay_1")return
end local d=function(d,e)a:onReceiveDiscountReward(d,e,b,c)end g.network:sendMsg(g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_RECEIVE_DISCOUNT_REWARD,
d,{b},true)end _B(_M,"onReceiveDiscountReward",3535)function _moduleRequestMethodName(a)return g.netConst.CS_ACTIVITY_OPEN_CARNIVAL_GET_OPEN_ACHIEVE
end _B(_M,"_isModuleRequestRepeat",88)function parseData(a,b)if type(b)~="table"then return end a.isModuleRequestRepeat=
false a.datas=b a:initAchievementList()a:initDatas()end function initDatas(a)if type(a.datas)~="table"then return end
for b,c in pairs(a.datas)do local d=tonumber(b)local e=d and a.listData and a.listData[d]and a.listData[d][1]if type(c)
=="table"and e then local f=type(c.active_one)=="table"and c.active_one or{}local fOk={}for g,h in ipairs(f)do if type(h)=="table"then local idx=a:getActiveIndexByDayAndAid(d,2,h.achieveId)if idx>0 then h.day=d h.index=idx table.insert(fOk,h)end end end c.active_one=fOk local i=type(c.active_two)=="table"and c.active_two or{}local iOk={}for j,k in ipairs(i)do if type(k)=="table"then local idx=a:getActiveIndexByDayAndAid(d,3,k.achieveId)if idx>0 then k.day=d k.index=idx table.insert(iOk,k)end end end c.active_two=iOk local l=e local m=type(c.active_three)
=="table"and c.active_three or nil local mOk={}if m then for n,o in ipairs(m)do if type(o)=="table"then local idx=a:getActiveIndexByDayAndAid(d,1,
o.achieveId)if idx>0 then o.day=d o.index=idx+#(l.recharge or{})+1 table.insert(mOk,o)end end end end c.active_three=mOk local p=a.datas[tostring(l.dayReward.day)]l.dayReward.isReceive
=p and p.daily_reward or 0 l.dayReward.isGet=1 l.dayReward.index=1 l.dayReward.cbfn=1 l.dayReward.daily=true table.insert(
c.active_three,1,l.dayReward)local q=type(c.recharge)=="table"and c.recharge or{reward={},recharge_num=0}c.recharge=q q.reward
=type(q.reward)=="table"and q.reward or{}q.recharge_num=tonumber(q.recharge_num)or 0 for r=1,#(l.recharge or{})do l.recharge[
r].index=r+1 l.recharge[r].type="recharge"l.recharge[r].isReceive=a:checkRechargeIsReceive(q.reward,l.recharge[r][1])l.recharge[
r].isGet=a:checkRechargeIsGet(q.recharge_num,l.recharge[r][1])l.recharge[r].day=d l.recharge[r].number=q.recharge_num
table.insert(c.active_three,l.recharge[r])end end end end _B(_M,"checkRechargeIsGet",1529,"checkRechargeIsReceive",3135,
"resetRechargeData",7450)function checkActTimeOver(a,b)if b<=0 then return true end local c=a.activeTime[b].active_end_time
local d=g.timeManager:getServerTime()local e=g.timeUtil:getToday0AmTimeStamp(a.second)local f=d-e return math.ceil(f/
86400)>c end _B(_M,"checkActGetRewardTimeOver",5818,"getDataByDay",1260,"getActiveIndexByDayAndAid",4736,
"getActiveOneByDay",2678)function getActiveTwoByDay(a,b)local c=a:getDataByDay(b).active_two a:sortByGet(c)return c end
_B(_M,"getActiveThreeByDay",2679,"sortByGet",5758)do local function b(a)return a=="err"or a=="fail"or a==false or(type(a)
=="table"and(a.err=="err"or a.err=="fail"or a.ret=="err"or a.ret=="fail"))end local c=onReceiveActiveReward function
onReceiveActiveReward(a,d,...)if b(d)then return end return c(a,d,...)end local d=onReceiveRechargeReward function
onReceiveRechargeReward(a,c,...)if b(c)then return end return d(a,c,...)end local e=onReceiveDailyReward function
onReceiveDailyReward(a,c,...)if b(c)then return end return e(a,c,...)end local f=onReceiveDiscountReward function
onReceiveDiscountReward(a,c,...)if b(c)then return end return f(a,c,...)end end end end,true)_R(
"game/modules/activitySevenDay/cell/ActSevenDay1Cell",function(...)module(...,_SU"BaseListViewCell",_PS)ActSevenDayProxy
=_RM"activitySevenDay.ActSevenDayProxy"_B(_M,"ctor",3178)function initlayout(a)a.panel=g.baseJsonUI:new(
"UI_sevendayActivityItem")a:addChild(a.panel)a.label_condition=a.panel:getUIByName("Label_condition")a.label_num=a.panel:getUIByName(
"Label_num")a.button_get=a.panel:getUIByName("Button_get")a.button_go=a.panel:getUIByName("Button_go")a.img_conditionBg=
a.panel:getUIByName("Image_bg_condition")a.image_over=a.panel:getUIByName("Image_over")a.image_over:setVisible(false)a.button_go:setVisible(
false)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())local b=g.resPathConst.PublicSource
.."icon/public_icon_lingqu.png"a.icon=ImageView:create()a.icon:setAnchorPoint(CCPoint(0.5,0.5));a.icon:loadTexture(b)a.icon:setPosition(
ccp(550,70))a:addChild(a.icon)a.icon:setVisible(false)end function createTabEvent(a)local b={}b["Button_get"]=function()
if g.util:checkBagsFullByRewards(a.reward)then return end local b=function()if a.cbfn then a.cbfn()end a:setBtnState()g.rewardManager:addRewardsByFixTb(
a.reward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)end a.proxy:receiveDailyReward(a.day,
b)end return b end _B(_M,"createTabSound",1944)function setData(a,b)super.setData(b)a.day=b["day"]a.cbfn=b["cbfn"]local
c=string.format(lang("actSevenDay_5"),b["day"])a.label_condition:setText(c)a.label_num:setText("")a.reward=b[
"daily_raward"]a:closeItems()for d=1,#a.reward do local e=g.priceIconFactory:createIconByTable(a.reward[d],g.priceTypeConst.TYPE_5,
true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a:addChild(e)local f=20+(105*(d-1))e:setPosition(ccp(f,15))a.items[d]=e
end a:setBtnState()end _B(_M,"closeItems",4346)function setBtnState(a)local b=a.proxy:getDataByDay(a.day)if b[
"daily_reward"]==1 then a.icon:setVisible(true)a.button_get:setVisible(false)a.img_conditionBg:setVisible(false)else a.button_get:setVisible(
true)a.icon:setVisible(false)a.img_conditionBg:setVisible(true)end end _B(_M,"dispose",1659)end)_R(
"game/modules/activitySevenDay/cell/ActSevenDay2Cell",function(...)module(...,_SU"BaseListViewCell",_PS)ActSevenDayProxy
=_RM"activitySevenDay.ActSevenDayProxy"ActSevenDayDTO=_RM"activitySevenDay.ActSevenDayDTO"function ctor(a)super.ctor(a)a.id
=1 a.items={}a.proxy=ActSevenDayProxy:ins()a:initlayout()end _B(_M,"initlayout",7972,"createTabEvent",7775,
"createTabSound",3356,"setData",8148,"closeItems",4346)function setBtnState(a)a.img_conditionBg:setVisible(false)a.image_over:setVisible(
false)a.icon:setVisible(false)if a.proxy:checkActTimeOver(a.day)then if a.isGet~=1 then a.button_go:setVisible(false)a.image_over:setVisible(
true)a.button_get:setVisible(false)return end end if a.isGet==1 then a.button_go:setVisible(false)a.button_get:setVisible(
true)a.img_conditionBg:setVisible(true)else a.button_go:setVisible(true)a.button_get:setVisible(false)end if a.isReceive
==1 then a.icon:setVisible(true)a.button_get:setVisible(false)a.button_go:setVisible(false)else a.icon:setVisible(false)
end if a.isReceive==1 and a.isGet==1 then a.img_conditionBg:setVisible(false)return end end _B(_M,"dispose",1670)end)_R(
"game/modules/activitySevenDay/cell/ActSevenDay3Cell",function(...)module(...,_SU"BaseListViewCell",_PS)ActSevenDayProxy
=_RM"activitySevenDay.ActSevenDayProxy"ActSevenDayDTO=_RM"activitySevenDay.ActSevenDayDTO"_B(_M,"ctor",3814,"initlayout",
7972,"createTabEvent",7775)function createTabSound(a)local b={}b["Button_go"]=g.soundConst.SOUND_CHAT_SEND_BTN b[
"Button_get"]=g.soundConst.SOUND_CHAT_SEND_BTN return b end _B(_M,"setData",8148)function setBtnState(a)a.image_over:setVisible(
false)a.img_conditionBg:setVisible(false)a.icon:setVisible(false)if a.proxy:checkActTimeOver(a.day)then if a.isGet~=1
then a.button_go:setVisible(false)a.image_over:setVisible(true)a.button_get:setVisible(false)return end end local b=""if
a.isGet==1 then a.button_go:setVisible(false)a.button_get:setVisible(true)a.img_conditionBg:setVisible(true)else a.button_go:setVisible(
true)a.button_get:setVisible(false)a.img_conditionBg:setVisible(false)end if a.isReceive==1 then a.icon:setVisible(true)
a.button_get:setVisible(false)a.button_go:setVisible(false)a.img_conditionBg:setVisible(false)else a.icon:setVisible(
false)end if a.isReceive==1 and a.isGet==1 then a.img_conditionBg:setVisible(false)return end end _B(_M,"closeItems",
4346,"dispose",978)end)_R("game/modules/activitySevenDay/cell/ActSevenDay4Cell",function(...)module(...,_SU
"BaseListViewCell",_PS)ActSevenDayProxy=_RM"activitySevenDay.ActSevenDayProxy"_B(_M,"ctor",3176)function initlayout(a)a.panel
=g.baseJsonUI:new("UI_sevendayActivity_halfCell")a:addChild(a.panel)a.image_item=a.panel:getUIByName("Image_item")a.label_name
=a.panel:getUIByName("Label_name")a.label_num1=a.panel:getUIByName("Label_num1")a.label_num2=a.panel:getUIByName(
"Label_num2")a.button_buy=a.panel:getUIByName("Button_buy")g.util.addLabelStrokeHex(a.label_name,"11223b")g.util.addLabelStrokeHex(
a.label_num1,"000000")g.util.addLabelStrokeHex(a.label_num2,"000000")a.button_buy:enableTitleStroke(ccc3(0x5c,0x33,0x20),
1,true)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end function createTabEvent(
a)local b={}b["Button_buy"]=function()if a.proxy:checkActTimeOver(a.day)then g.alertSuspend:showAlert(lang(
"actSevenDay_1"))return end if a.buy_level_limit>g.mainData.userdata.level then local b=string.format(lang(
"actSevenDay_6"),a.buy_level_limit)g.alertSuspend:showAlert(b)return end if not g.spendManager:checkIsEnoughByFixSingleData(
a.goodsDatas["half_price"][1],true)then return end if g.util:checkBagsFullByRewards(a.rewards)then return end local c=
function()a:setBtnState()g.rewardManager:addRewardsByFixTb(a.rewards,false)g.spendManager:spendByFixSingleData(a.spend)g.moduleManager.open(
g.panelNameConst.gainItemListInfoPanel,a.rewards)end a.proxy:receiveDiscountReward(a.day,c)end return b end _B(_M,
"createTabSound",1923)function setData(a,b)a.day=b["day"]if not a.proxy.is4Rpshow[tostring(a.day)]then a.proxy.is4Rpshow[
tostring(a.day)]=true a.proxy:clearStateByDay(a.day)if b["cbfn"]then b["cbfn"]()end end a.rewards=b["goods"]local c=g.priceIconFactory:getPriceNameByTypeAndID(
a.rewards[1][1],a.rewards[1][2])a.label_num1:setText(b["half_price"][1][2])a.label_num2:setText(b["total_price"][1][2])a.spend
=b["half_price"][1]a.buy_level_limit=b["buy_level_limit"]local d=g.priceIconFactory:getPriceQualityByTypeAndID(a.rewards[
1][1],a.rewards[1][2])a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d)))a.label_name:setText(c)a.goodsDatas
=a.proxy.listData[a.day][4][1]a:closeItems()for e=1,#a.rewards do local f=g.priceIconFactory:createIconByTable(a.rewards[
e],g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a.image_item:addChild(f)local h=30+(100*(e-1))
a.items[e]=f end a:setBtnState()end function setBtnState(a)local b=a.proxy:getDataByDay(a.day)if b["discount"]==1 then a.button_buy:setTouchEnabled(
false)g.util:shader(a.button_buy,1)a.button_buy:setTitleText(lang("ui_4722"))else a.button_buy:setTouchEnabled(true)g.util:shader(
a.button_buy,0)end end _B(_M,"closeItems",4346,"dispose",1671)end)_R(
"game/modules/activitySevenDay/cell/ActSevenDay5Cell",function(...)module(...,_SU"BaseListViewCell",_PS)ActSevenDayProxy
=_RM"activitySevenDay.ActSevenDayProxy"_B(_M,"ctor",3176)function initlayout(a)a.panel=g.baseJsonUI:new(
"UI_sevendayActivityItem")a:addChild(a.panel)a.label_condition=a.panel:getUIByName("Label_condition")a.label_num=a.panel:getUIByName(
"Label_num")a.button_get=a.panel:getUIByName("Button_get")a.button_go=a.panel:getUIByName("Button_go")a.image_over=a.panel:getUIByName(
"Image_over")a.image_over:setVisible(false)a.img_conditionBg=a.panel:getUIByName("Image_bg_condition")a.img_conditionBg:setVisible(
false)a.button_go:setVisible(false)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"a.icon=ImageView:create()a.icon:setAnchorPoint(CCPoint(
0.5,0.5));a.icon:loadTexture(b)a.icon:setPosition(ccp(550,70))a:addChild(a.icon)a.icon:setVisible(false)local c=g.resPathConst.PublicSource
.."icon/public_icon_guoqi.png"a.guoqiIcon=ImageView:create()a.guoqiIcon:setAnchorPoint(CCPoint(0.5,0.5));a.guoqiIcon:loadTexture(
c)a.guoqiIcon:setPosition(ccp(550,70))a:addChild(a.guoqiIcon)a.guoqiIcon:setVisible(false)end _B(_M,"createTabEvent",
7128,"createTabSound",3356,"setData",8162,"closeItems",4346)function setBtnState(a)a.img_conditionBg:setVisible(false)a.guoqiIcon:setVisible(
false)a.image_over:setVisible(false)if a.proxy:checkActTimeOver(a.day)then if a.isGet~=1 then a.button_go:setVisible(
false)a.image_over:setVisible(true)a.button_get:setVisible(false)return end end local b=""if a.isGet==1 then a.button_go:setVisible(
false)a.button_get:setVisible(true)a.img_conditionBg:setVisible(true)else a.button_go:setVisible(true)a.button_get:setVisible(
false)end if a.isReceive==1 then a.icon:setVisible(true)a.button_get:setVisible(false)a.button_go:setVisible(false)else
a.icon:setVisible(false)end if a.isReceive==1 and a.isGet==1 then a.img_conditionBg:setVisible(false)a.button_get:setVisible(
false)a.button_go:setVisible(false)return end end _B(_M,"getOpenServerDay",5630,"dispose",1670)end)_R(
"game/modules/activitySevenDay/preview/ActSevenDayPreviewCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ActSevenDayPreviewItemCell=_RM"activitySevenDay.preview.ActSevenDayPreviewItemCell"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"_B(_M,"ctor",2720,"initlayout",5537)function initList(a)a._listViewAdapter=
ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listView_reward,ActSevenDayPreviewItemCell,105,15,1,100,0)
end _B(_M,"setData",3841,"dispose",2077)end)_A("game/modules/activitySevenDay/preview/ActSevenDayPreviewItemCell",
"game/modules/actSevenDayTwo/preview/ActSevenDayTwoPreviewItemCell")_R(
"game/modules/activitySevenDay/preview/ActSevenDayPreviewPanel",function(...)module(...,_SU"BasePanel",_PS)
ActSevenDayPreviewCell=_RM"activitySevenDay.preview.ActSevenDayPreviewCell"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"function ctor(a,b,c)super.ctor(a)if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor
=true end return end a:initlayout()a:setData(c)end _B(_M,"initlayout",6745)function initList(a)a._listViewAdapter=
ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listView_preview,ActSevenDayPreviewCell,180,5,1,490,0)end
function setData(a,b)local c=g.databaseManager.activityOpenCarnival:getRowById(b["day"])local d={}d[1]={title=lang(
"actSevenDay_2"),reward=c["daily_award"]}d[2]={title=lang("actSevenDay_3"),reward=c["task_preview"]}d[3]={title=lang(
"actSevenDay_4"),reward=c["goods"]}a._listViewAdapter:resetData(d)end _B(_M,"createTabEvent",533,"createTabSound",533)
function getName(a)return g.panelNameConst.actSevenDayPreviewPanel end _B(_M,"dispose",2063)end)
