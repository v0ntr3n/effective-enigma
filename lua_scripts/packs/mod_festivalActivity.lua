local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/festivalActivity/FestivalActivityPanel",function(...) module(...,_SU"BasePanel",_PS)
numberLabel=_RU"BaseNumberImage"
FestivalActivityProxy1=_RM"festivalActivity.FestivalActivityProxy"
FestivalActivityProxy2=_RM"festivalActivity.FestivalActivityProxy2"
FestivalActivityProxy3=_RM"festivalActivity.FestivalActivityProxy3"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
FestivalActivityCell1=_RM"festivalActivity.cell.FestivalActivityCell_1"
FestivalActivityCell2=_RM"festivalActivity.cell.FestivalActivityCell_2"
FestivalActivityCell3=_RM"festivalActivity.cell.FestivalActivityCell_3"
FestivalActivityCell4=_RM"festivalActivity.cell.FestivalActivityCell_4"
TabButtonList=_RU"TabButtonList"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b,c)
super.ctor(a,b,c)
a.updateFlag_1=true
a.updateFlag_2=true
a.updateFlag_3=true
a.updateFlag_4=true
a.isOVer=true
FestivalActivityCell1 .festivalActivityIndex=c
FestivalActivityCell2 .festivalActivityIndex=c
FestivalActivityCell3 .festivalActivityIndex=c
c=tonumber(c)or 1
FestivalActivityCell4 .festivalActivityIndex=c
a.activityKey=g.festivalConst["ACTIVITY_FESTIVAL"..c]
a:initLayout()
a.proxy=a["FestivalActivityProxy"..c]:ins()
local d=function()
if not g.festivalManager:isOpen(a.activityKey)then
g.alertSuspend:showAlert(lang("dzj_str_5"))
return
end
a.proxy:getCurDay()
a.proxy:getReadOnlyDataArrays()
a:dataReady()
end
g.festivalManager:updateRemoteCsv(d)
a:setCurRechargeGoldNum(g.mainData.userdata.gold_recharge_accum_all)
regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)
regNotification("show_festival_redPoint",a.showRedPoint,a)
g.mainData.userdata:bindSetter("gold_recharge_accum_all",a._rechargeChange,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,function()
if(not a.updateFlag_4)then
a.proxy[string.format("setList%sData",4)](a.proxy)
a.proxy:resortData(function()a:close()end)
a[string.format("_listViewAdapter%s",4)]:resetData(a.dataArray[4])
end
end,a)
a.proxy:setList3RpState()
end
function onRechargeAccum(a,b)
local c=b.data["num"]
a.proxy:getInfo(function(b)
a.info_data=b
a._listViewAdapter1:resetData(a.proxy.rechargeData)
a.proxy:isShowRedPoint()
end)
end
_B(_M,"setCurRechargeGoldNum",574)
function _rechargeChange(a)
a.proxy:getInfo(function(b)
a.info_data=b
a._listViewAdapter1:resetData(a.proxy.rechargeData)
a.proxy:isShowRedPoint()
end)
end
function showRedPoint(a,b)
local c=b.data
a.panel:getUIByName("Image_red"..c.index):setVisible(c.isShowRedPoint)
end
function dataReady(a)
a.isOVer=false
a.db=g.festivalManager:getDb(a.activityKey)
a.data=a.proxy.data
a.groupId=a.proxy.groupId
a.titleImageView=a.panel:getUIByName("Image_1111")
a.titleImageView:loadTexture("uiSource/festival_activity/"..a.data.title..".png")
a.tabButtonSeasons:setDefaultSelect(a["Button_season"..a.groupId])
local b={}
for c=a.proxy.groupId+1,3 do
b[a["Button_season"..c]]=function()g.alertSuspend:showAlert(lang("dzj_str_26"))end
if(c>#a.proxy.dbDataArray)then
a["Button_season"..c]:setVisible(false)
end
end
local d=(3-#a.proxy.dbDataArray)*124/2
local e=a.panel:getUIByName("Panel_5")
e:setPositionX(e:getPositionX()+d)
a.tabButtonSeasons:setDefaultBan(b)
a:initTimer()
g.util.addLabelStroke(a.Label_time,ccc3(0x89,0x03,0x00),2)
g.util.addLabelStroke(a.panel:getUIByName("Label_deadline1"),ccc3(0x89,0x03,0x00),2)
for f=1,4 do
a.panel:getUIByName("Label_name"..f):setText(a.data["name"..f])
end
for h=1,4 do
local i=g.resPathConst.Icon..a.data["icon"..h]..".png"
a.panel:getUIByName("Image_icon"..h):loadTexture(i)
end
local j={}
local k=a.data.resource_type
for l=1,#k do
table.insert(j,{g.priceTypeConst.ITEM,k[l]})
end
table.insert(j,g.priceTypeConst.COPPER)
table.insert(j,g.priceTypeConst.GOLD)
a._resourcesUI:regInfo(j)
a.proxy:getInfo(function(b)
if(tolua.isnull(a)or tolua.isnull(a["ListView_label1"]))then
return
end
a.info_data=b
a.proxy:isShowRedPoint()
a.proxy:resortData()
a.dataArray=a.proxy.dataArray
a:listButtonCallback(1)
end)
end
function listButtonCallback(a,b)
if(a.isOVer)then
return
end
a.buttonIndex=b
a:setListDataByIndex(b)
for c=1,4 do
local d="ListView_label"..c
if(b==c)then
a[d]:setVisible(true)
else
a[d]:setVisible(false)
end
end
if not a.proxy.actFestivalWelfare and b~=1 then
a.proxy.actFestivalWelfare=g.timeManager:getServerTime()
a.proxy:setList1Data()
a.proxy:isShowRedPoint()
end
if not a.proxy.actFestival and b==3 then
a.proxy.actFestival=g.timeManager:getServerTime()
a.proxy:setList3RpState()
end
end
function listButtonSeasonCallback(a,b)
if(a.isOVer)then
return
end
if(b==a.groupId or b>a.proxy.groupId)then
return
end
a.groupId=b
a.proxy.currentGroupId=b
a.updateFlag_1=true
a.updateFlag_2=true
a.updateFlag_3=true
a.updateFlag_4=true
a.dataArray=b==a.proxy.groupId and a.proxy.dataArray or a.proxy.readOnlyDataArrays[b]
a:listButtonCallback(a.buttonIndex or 1)
end
function setListDataByIndex(a,b)
if a[string.format("updateFlag_%s",b)]then
a[string.format("_listViewAdapter%s",b)]:resetData(a.dataArray[b])
a[string.format("updateFlag_%s",b)]=false
end
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_festival_activity_main")
a:addWidget(a.panel)
a.Label_time=a.panel:getUIByName("Label_deadline2")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Button_activity1=a.panel:getUIByName("Button_activity1")
a.Button_activity2=a.panel:getUIByName("Button_activity2")
a.Button_activity3=a.panel:getUIByName("Button_activity3")
a.Button_activity4=a.panel:getUIByName("Button_activity4")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.Button_activity1]=function()a:listButtonCallback(1)end
b[a.Button_activity2]=function()a:listButtonCallback(2)end
b[a.Button_activity3]=function()a:listButtonCallback(3)end
b[a.Button_activity4]=function()a:listButtonCallback(4)end
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.Button_activity1)
a.Button_season1=a.panel:getUIByName("Button_season1")
a.Button_season2=a.panel:getUIByName("Button_season2")
a.Button_season3=a.panel:getUIByName("Button_season3")
a.tabButtonSeasons=TabButtonList:new()
a.tabButtonSeasons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtonSeasons:setAllDefaultSound()
local c={}
c[a.Button_season1]=function()a:listButtonSeasonCallback(1)end
c[a.Button_season2]=function()a:listButtonSeasonCallback(2)end
c[a.Button_season3]=function()a:listButtonSeasonCallback(3)end
a.tabButtonSeasons:setButtons(c)
a.ListView_label1=a.panel:getUIByName("ListView_label1")
a._listViewAdapter1=ListViewWithBaseCellAdapter:new()
a._listViewAdapter1:regUI(a.ListView_label1,FestivalActivityCell1,140,3)
a.ListView_label2=a.panel:getUIByName("ListView_label2")
a._listViewAdapter2=ListViewWithBaseCellAdapter:new()
a._listViewAdapter2:regUI(a.ListView_label2,FestivalActivityCell2,140,3)
a.ListView_label2:setVisible(false)
a.ListView_label3=a.panel:getUIByName("ListView_label3")
a._listViewAdapter3=ListViewWithBaseCellAdapter:new()
a._listViewAdapter3:regUI(a.ListView_label3,FestivalActivityCell3,165,3)
a.ListView_label3:setVisible(false)
a.ListView_label4=a.panel:getUIByName("ListView_label4")
a._listViewAdapter4=ListViewWithBaseCellAdapter:new()
a._listViewAdapter4:regUI(a.ListView_label4,FestivalActivityCell4,165,3)
a.ListView_label4:setVisible(false)
a._resourcesUI=ResourcesFreeCombineUI:new()
a:addChild(a._resourcesUI)
end
_B(_M,"createTabEvent",2748,"createTabSound",1920)
function getName(a)return g.panelNameConst.festivalActivityPanel end
function backPanel(a)a._resourcesUI:backShow()end
function initTimer(a)
local b=a.db.endTime-g.timeManager:getServerTime()
local c=86400
if(b<=c)then
a.panel:getUIByName("Label_deadline1"):setText(lang("dzj_str_27"))
end
b=b>c and b-c or b
a.Label_time:setText(g.timeUtil:getDayTimeStringBySecond(b))
a:removeTime()
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(b)
end
_B(_M,"_lessTimerChangeFunc",1049,"_lessTimerComplete",168,"removeTime",2120)
function dispose(a)
a:removeTime()
a._listViewAdapter1:dispose()
a._listViewAdapter2:dispose()
a._listViewAdapter3:dispose()
a._listViewAdapter4:dispose()
a._resourcesUI:dispose()
a.proxy.chooseCallBack=nil
g.mainData.userdata:unbindSetter("gold_recharge_accum_all",a)
removeNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a)
removeNotification("show_festival_redPoint",a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
super.dispose(a)
end end)
_R("game/modules/festivalActivity/FestivalActivityProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.actFestivalWelfare=nil
a.actFestival=nil
a.cur_recharge_goldNum=g.mainData.userdata.gold_recharge_accum_all
regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)
g.mainData.userdata:bindSetter("gold_recharge_accum_all",a.onRechargeItem,a)
end
function isShowRedPoint(a)
if(not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL1))then
return
end
if(not a.data)then
a:getCurDay()
a:addOVerTimer()
end
local b=function()
local b=false
a.dataArray={}
for c=1,4 do
b=a[string.format("setList%sData",c)](a)or b
end
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_JIERIHUODONG1,isShow=b,isAct=true})
if(a.lastExtraDay)then
a.dataArray=a:getReadOnlyDataArrays()[a.groupId]
end
end
if(a.dataInfo)then
b()
else
a:getInfo(function()
b()
regNotification(g.noteConst.BAG_DATA_CHANGE,function()
if(not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL1))then
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
return
end
a:isShowRedPoint()
end,a)
regNotification(g.noteConst.BAG_CHOOSECELLCALL,a.chooseOver,a)
end)
end
end
_B(_M,"chooseOver",1851)
function resortData(a,b)
if(a.lastExtraDay)then
return
end
local c={}
local d={}
local e=a.dataInfo
for f=#a.rechargeData,1,-1 do
local g=a.rechargeData[f]
if(g.id)then
if(e.va_recharge[g.id].received_num==g.level[2])then
table.insert(c,table.remove(a.rechargeData,f))
elseif(e.va_recharge[g.id].received_num<e.va_recharge[g.id].recharged_num)then
table.insert(d,table.remove(a.rechargeData,f))
end
elseif(e.va_login[tostring(a.relativeDayIndex)])then
table.insert(c,table.remove(a.rechargeData,f))
else
table.insert(d,table.remove(a.rechargeData,f))
end
end
for h=1,#c do
table.insert(a.rechargeData,c[h])
end
for i=1,#d do
table.insert(a.rechargeData,1,d[i])
end
c={}
d={}
for j=#a.taskData,1,-1 do
local k=a.taskData[j]
k.close=b
if(a.dataInfo.va_task[k.id])then
table.insert(c,table.remove(a.taskData,j))
end
if(((e.va_task.num[tostring(k.condition[1])]or 0)>=k.condition[2]and not a.dataInfo.va_task[k.id]))then
table.insert(d,table.remove(a.taskData,j))
end
end
for l=1,#c do
table.insert(a.taskData,c[l])
end
for m=1,#d do
table.insert(a.taskData,1,d[m])
end
c={}
for n=#a.discountData,1,-1 do
local o=a.discountData[n]
if(o.limit[2]-(e.va_discount[o.id]or 0)==0)then
table.insert(c,table.remove(a.discountData,n))
end
end
for p=1,#c do
table.insert(a.discountData,c[p])
end
c={}
for q=#a.changeData,1,-1 do
local r=a.changeData[q]
local s=false
if(r.limit[1]==-1)then
s=true
else
s=(r.limit[2]-(e.va_exchange[r.id]or 0))>0
end
if(not s)then
table.insert(c,table.remove(a.changeData,q))
end
end
for t=1,#c do
table.insert(a.changeData,c[t])
end
end
function setList1Data(a)
a.rechargeData={}
local b=false
local c=0
local d=a.dataInfo
if(a.relativeDayIndex<=a.data.login_reward_num)then
a.rechargeData[1]={rechargeInfo=a.data["login_reward"..a.relativeDayIndex],title=a.data.login_title[a.relativeDayIndex],type="login"}
b=not d.va_login[tostring(a.relativeDayIndex)]or(not a.actFestivalWelfare)
end
for e=1,a.data.recharge_num do
local f=a.data.recharge_reward_num[e]
local g={}
g.rechargeInfo=a.data["recharge_reward_"..e]
g.id=tostring(e)
g.level=f
g.title=a.data["recharge_title"..e]
g.type="recharge"
b=b or(d.va_recharge[g.id].received_num<math.min(d.va_recharge[g.id].recharged_num,f[2]))
if d.va_recharge[g.id].received_num==f[2]then
c=c+1
end
table.insert(a.rechargeData,g)
end
b=b and c~=a.data.recharge_num
table.insert(a.dataArray,a.rechargeData)
sendNotification("show_festival_redPoint",{index=1,isShowRedPoint=b})
return b
end
_B(_M,"setList2Data",7979)
function setList3Data(a)
a.discountData={}
local b=false
local c=a.dataInfo
for d=1,a.data["discount_num"]do
local e=a.data["discount_type_limit_"..d]
local f=a.data["discount_reward_"..d]
local h=a.data["discount_price_"..d]
local i={}
i.rewardInfo=f
i.limit=e
i.id=tostring(d)
i.price=h
i.title=a.data["discount_title"]
i.type="discount"
if(not a.actFestival)and(not a.lastExtraDay)then
b=true
end
if not e[3]or e[3]<=g.mainData.userdata.level then
table.insert(a.discountData,i)
end
end
table.insert(a.dataArray,a.discountData)
return b
end
function setList3RpState(a)
local b=false
if(not a.actFestival)and(not a.lastExtraDay)then
b=true
end
a:isShowRedPoint()
sendNotification("show_festival_redPoint",{index=3,isShowRedPoint=b})
end
function onRechargeAccum(a,b)
if(not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL1))then
return
end
local c=b.data
local d=a.dataInfo
if not a.data or next(a.data)==nil then return end
for e=1,a.data.recharge_num do
local f=a.data.recharge_reward_num[e]
if c==f[1]and d.va_recharge[tostring(e)].recharged_num<f[2]then
a:getInfo()
end
end
end
function onRechargeItem(a)
if(not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL1))then
return
end
local b={}
b.data=(g.mainData.userdata.gold_recharge_accum_all-a.cur_recharge_goldNum)/10
a.cur_recharge_goldNum=g.mainData.userdata.gold_recharge_accum_all
a:onRechargeAccum(b)
end
function setList4Data(a)
a.changeData={}
local b=false
local c=a.dataInfo
for d=1,a.data["exchange_num"]do
local e=a.data["exchange_reward_"..d]
local f=a.data["exchange_price_"..d]
local h=a.data["exchange_times_"..d]
local i=a.data["exchange_reward_type"..d]
local j={}
j.rewardInfo=e
j.limit=h
j.exchangeType=i
j.id=tostring(d)
j.price=f
j.title=a.data["exchange_title"]
j.type="exchange"
local k=false
if(f[1][1]==4)then
k=g.mainData.bagData:getNumByTempId(f[1][2])>=f[1][3]
else
k=g.spendManager:checkIsEnoughByInfo(f[1][1],f[1][3],false)
end
if not h[3]or h[3]<=g.mainData.userdata.level then
table.insert(a.changeData,j)
local l=false
if(h[1]==-1)then
l=true
else
l=(h[2]-(c.va_exchange[j.id]or 0))>0
end
b=b or(k and l)
end
end
table.insert(a.dataArray,a.changeData)
sendNotification("show_festival_redPoint",{index=4,isShowRedPoint=b})
return b
end
function getDatabyIndex1(a,b,c)
local d={}
local e=a.dbDataArray[b]
if e.login_reward_num>=a.dayIndex then
d[1]={rechargeInfo=e["login_reward"..e.login_reward_num],title=e.login_title[e.login_reward_num],type="login",login_reward_num=e.login_reward_num,readOnly=true,index=b}
end
for f=1,e.recharge_num do
local g=e.recharge_reward_num[f]
local h={}
h.rechargeInfo=e["recharge_reward_"..f]
h.id=tostring(f)
h.level=g
h.title=e["recharge_title"..f]
h.type="recharge"
h.readOnly=true
h.index=b
table.insert(d,h)
end
table.insert(c,d)
end
function getDatabyIndex2(a,b,c)
local d={}
local e=a.dbDataArray[b]
for f=1,e["task_num"]do
local g=e.task_condition[f]
local h=e["task_reward_"..f]
local i={}
i.rewardInfo=h
i.id=tostring(f)
i.condition=g
i.title=e["task_title"..f]
i.jump_id=e["jump_id"][f]
i.type="task"
i.readOnly=true
i.index=b
table.insert(d,i)
end
table.insert(c,d)
end
function getDatabyIndex3(a,b,c)
local d={}
local e=a.dbDataArray[b]
for f=1,e["discount_num"]do
local g=e["discount_type_limit_"..f]
local h=e["discount_reward_"..f]
local i=e["discount_price_"..f]
local j={}
j.rewardInfo=h
j.limit=g
j.id=tostring(f)
j.price=i
j.title=e["discount_title"]
j.type="discount"
j.readOnly=true
j.index=b
table.insert(d,j)
end
table.insert(c,d)
end
function getDatabyIndex4(a,b,c)
local d={}
local e=a.dbDataArray[b]
for f=1,e["exchange_num"]do
local g=e["exchange_reward_"..f]
local h=e["exchange_price_"..f]
local i=e["exchange_times_"..f]
local j=e["exchange_reward_type"..f]
local k={}
k.rewardInfo=g
k.limit=i
k.exchangeType=j
k.id=tostring(f)
k.price=h
k.title=e["exchange_title"]
k.type="exchange"
k.readOnly=true
k.index=b
table.insert(d,k)
end
table.insert(c,d)
end
function getReadOnlyDataArrays(a)
a.readOnlyDataArrays={}
for b=1,a.groupId do
local c={}
for d=1,4 do
a["getDatabyIndex"..d](a,b,c)
end
a.readOnlyDataArrays[b]=c
end
return a.readOnlyDataArrays
end
function getInfo(a,b)
local c=function(c,d)a:onGetInfo(c,d,b)end
g.network:sendMsg("festivalActivity.getInfo",c)
end
function onGetInfo(a,b,c,d)
a.dataInfo=b[tostring(a.groupId)]
a.dataInfoArray=b
if(d)then
d(b,c)
end
end
function receiveReward(a,b,c,d,e,f)
local h=function(c,d)a:onReceiveReward(c,d,b)end
g.network:sendMsg("festivalActivity.receiveReward",h,{a.currentGroupId,c,d,e,f})
end
_B(_M,"onReceiveReward",2889)
function getCurData(a)
for b=1,#a.dbDataArray do
if(a.dayIndex<=a.dbDataArray[b].time[2])then
return a.dbDataArray[b],a.dayIndex-a.dbDataArray[b].time[1]+1,b
end
end
local c=#a.dbDataArray
a.lastExtraDay=true
return a.dbDataArray[c],a.dayIndex-a.dbDataArray[c].time[1]+1,c
end
function canReward(a)
local b=a.dbDataArray[a.currentGroupId]
local c=b.extra_time+b.time[2]
return a.dayIndex<=c
end
function getCurDay(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL1)then
return 1
end
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_FESTIVAL1)
local b=a.db.startTime
local c=g.timeUtil:getToday0AmTimeStamp(b)
local d=g.timeManager:getServerTime()
local e=d-c
local f=math.ceil(e/(86400))
a.dayIndex=f
local h=a.db:getAllIds()
a.dbDataArray={}
for i=1,#h do
a.dbDataArray[i]=a.db:getRowById(h[i])
end
a.data,a.relativeDayIndex,a.groupId=a:getCurData()
a.currentGroupId=a.currentGroupId or a.groupId
return a.dayIndex
end
function addOVerTimer(a)
if(not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL1))then
return
end
if(not a.timeOverId)then
local b=a.db.endTime-g.timeManager:getServerTime()
if b>0 then
a.timeOverId=g.timerManager:addTimer(b,nil,function()
g.timerManager:removeTimer(a.timeOverId)
sendNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET)
end,1,nil,a)
end
end
end end)
_R("game/modules/festivalActivity/FestivalActivityProxy2",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function isShowRedPoint(a)
if(not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL2))then
return
end
local b=function()
if(not a.data)then
a:getCurDay()
end
local b=false
a.dataArray={}
for c=1,4 do
b=a[string.format("setList%sData",c)](a)or b
end
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_JIERIHUODONG2,isShow=b,isAct=true})
end
if(a.dataInfo)then
b()
else
a:getInfo(function()
b()
regNotification(g.noteConst.BAG_DATA_CHANGE,function()
if(not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL2))then
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
return
end
a:isShowRedPoint()
end,a)
regNotification(g.noteConst.BAG_CHOOSECELLCALL,a.chooseOver,a)
end)
end
end
_B(_M,"chooseOver",1851,"resortData",8414,"setList1Data",8024,"setList2Data",7979,"setList3Data",7771,"setListState",6332,"setList4Data",8186)
function getInfo(a,b)
local c=function(c,d)a:onGetInfo(c,d,b)end
g.network:sendMsg("festivalActivity_2.getInfo",c)
end
_B(_M,"onGetInfo",2886)
function receiveReward(a,b,c,d,e,f)
local h=function(c,d)a:onReceiveReward(c,d,b)end
g.network:sendMsg("festivalActivity_2.receiveReward",h,{c,d,e,f})
end
_B(_M,"onReceiveReward",2889)
function getCurDay(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL2)then
return 1
end
local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_FESTIVAL2).startTime
local c=g.timeUtil:getToday0AmTimeStamp(b)
local d=g.timeManager:getServerTime()
local e=d-c
local f=math.ceil(e/(86400))
a.dayIndex=f
a.data=g.festivalManager:getDb(g.festivalConst.ACTIVITY_FESTIVAL2):getRowById(1)
return a.dayIndex
end end)
_R("game/modules/festivalActivity/FestivalActivityProxy3",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function isShowRedPoint(a)
if(not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL3))then
return
end
local b=function()
if(not a.data)then
a:getCurDay()
end
local b=false
a.dataArray={}
for c=1,4 do
b=a[string.format("setList%sData",c)](a)or b
end
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_JIERIHUODONG3,isShow=b,isAct=true})
end
if(a.dataInfo)then
b()
else
a:getInfo(function()
b()
regNotification(g.noteConst.BAG_DATA_CHANGE,function()
if(not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL3))then
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
return
end
a:isShowRedPoint()
end,a)
regNotification(g.noteConst.BAG_CHOOSECELLCALL,a.chooseOver,a)
end)
end
end
_B(_M,"chooseOver",1851,"resortData",8414,"setList1Data",8024,"setList2Data",7979,"setList3Data",7771,"setList3State",6332,"setList4Data",8186)
function getInfo(a,b)
local c=function(c,d)a:onGetInfo(c,d,b)end
g.network:sendMsg("festivalActivity_3.getInfo",c)
end
_B(_M,"onGetInfo",2886)
function receiveReward(a,b,c,d,e,f)
local h=function(c,d)a:onReceiveReward(c,d,b)end
g.network:sendMsg("festivalActivity_3.receiveReward",h,{c,d,e,f})
end
_B(_M,"onReceiveReward",2889)
function getCurDay(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL3)then
return 1
end
local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_FESTIVAL3).startTime
local c=g.timeUtil:getToday0AmTimeStamp(b)
local d=g.timeManager:getServerTime()
local e=d-c
local f=math.ceil(e/(86400))
a.dayIndex=f
a.data=g.festivalManager:getDb(g.festivalConst.ACTIVITY_FESTIVAL3):getRowById(1)
return a.dayIndex
end end)
_R("game/modules/festivalActivity/cell/FestivalActivityCell_1",function(...) module(...,_SM"activity.cell.ActivityRewardCell",_PS)
FestivalActivityProxy1=_RM"festivalActivity.FestivalActivityProxy"
FestivalActivityProxy2=_RM"festivalActivity.FestivalActivityProxy2"
FestivalActivityProxy3=_RM"festivalActivity.FestivalActivityProxy3"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardCell=_RM"festivalActivity.cell.RewardCell"
_B(_M,"ctor",3301)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_festival_activity_denglu")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_intro=a.panel:getUIByName("Label_intro")
a.Label_progress=a.panel:getUIByName("Label_num")
a.Button_recharge=a.panel:getUIByName("Button_recharge")
a.Button_recieve=a.panel:getUIByName("Button_have")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.panel:getUIByName("ListView_show"),RewardCell,90,15,1,670)
end
function createTabEvent(a)
local b={}
b["Button_have"]=function(...)a:getReward()end
b["Button_recharge"]=function(...)a:getReward()end
return b
end
_B(_M,"createTabSound",3365)
function getReward(a)
if(a.readOnly and a.reciveInfo~=0)then
g.alertSuspend:showAlert(lang("dzj_str_5"))
return
end
if not a.reciveInfo then
g.moduleManager.open(g.panelNameConst.vipPanel)
return
end
if g.util:checkBagsFullByRewards(a.reward)then
return
end
local b=function()
if not g.festivalManager:isOpen(g.festivalConst["ACTIVITY_FESTIVAL"..a.festivalActivityIndex])then
g.alertSuspend:showAlert(lang("dzj_str_5"))
return
end
a.proxy:receiveReward(function()
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
if a.fn then a.fn()end
end,a.type,a.id,a.num,a.buyid)
end
g.festivalManager:updateRemoteCsv(b)
end
_B(_M,"initIcon",6158,"clearNode",599)
function setData(a,b,c)
a.dataInfo=a.proxy.dataInfo
a.readOnly=b.readOnly
if(b.readOnly)then
a.dataInfo=a.proxy.dataInfoArray[tostring(b.index)]
end
a.Label_intro:setText(b.title)
a.reward=b["rechargeInfo"]
local d=function()
if(b.id)then
a.totalNum=b.level[2]
a.level=b.level[1]
local c=a.dataInfo.va_recharge[b.id].recharged_num
local d=a.dataInfo.va_recharge[b.id].received_num
if(d==a.totalNum)then
a.reciveInfo=1
a.Label_progress:setText(string.format("%s/%s",a.totalNum,a.totalNum))
else
a.reciveInfo=d<c and 0 or nil
a.Label_progress:setText(string.format("%s/%s",c,a.totalNum))
end
else
a.Label_progress:setText("")
a.totalNum=nil
a.level=nil
local e=b.readOnly and b.login_reward_num or a.proxy.relativeDayIndex
a.reciveInfo=a.dataInfo.va_login[tostring(e)]and 1 or 0
end
end
d()
a.id=b["id"]
a.type=b.type
a.num=b.num
a.buyid=b.buyid
a.fn=function()
if(b.id)then
a.dataInfo.va_recharge[b.id].received_num=a.dataInfo.va_recharge[b.id].received_num+1
else
local c=b.readOnly and b.login_reward_num or a.proxy.relativeDayIndex
a.dataInfo.va_login[tostring(c)]=true
end
d()
a:setBtnState()
end
a:setBtnState()
a:closeItems()
a._listViewAdapter:resetData(a.reward)
end
_B(_M,"setBtnState",7022,"dispose",2078) end)
_R("game/modules/festivalActivity/cell/FestivalActivityCell_2",function(...) module(...,_SM"activity.cell.ActivityRewardCell",_PS)
FestivalActivityProxy1=_RM"festivalActivity.FestivalActivityProxy"
FestivalActivityProxy2=_RM"festivalActivity.FestivalActivityProxy2"
FestivalActivityProxy3=_RM"festivalActivity.FestivalActivityProxy3"
_B(_M,"ctor",3301)
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_festival_activity_duowanduode")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_intro=a.panel:getUIByName("Label_intro")
a.Label_progress=a.panel:getUIByName("Label_num")
a.Button_recharge=a.panel:getUIByName("Button_go")
a.Button_recieve=a.panel:getUIByName("Button_have")
end
_B(_M,"createTabEvent",4382,"createTabSound",3364)
function getReward(a)
if(a.readOnly and a.reciveInfo~=0)then
g.alertSuspend:showAlert(lang("dzj_str_5"))
return
end
if not a.reciveInfo then
g.linkTargetManager:linkById(a.link_id,nil,function()
g.moduleManager.close(g.panelNameConst.festivalActivityPanel)
end)
return
end
if g.util:checkBagsFullByRewards(a.reward)then
return
end
local b=function()
if not g.festivalManager:isOpen(g.festivalConst["ACTIVITY_FESTIVAL"..a.festivalActivityIndex])then
g.alertSuspend:showAlert(lang("dzj_str_5"))
return
end
a.proxy:receiveReward(function()
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
if a.fn then a.fn()end
end,a.type,a.id,a.num,a.buyid)
end
g.festivalManager:updateRemoteCsv(b)
end
_B(_M,"initIcon",6158,"clearNode",599)
function setData(a,b,c)
a.dataInfo=a.proxy.dataInfo
a.readOnly=b.readOnly
if(b.readOnly)then
a.dataInfo=a.proxy.dataInfoArray[tostring(b.index)]
end
a.Label_intro:setText(b.title)
a.reward=b["rewardInfo"]
a.condition=b.condition[2]
a.conditionType=tostring(b.condition[1])
local d=a.dataInfo.va_task.num[tostring(a.conditionType)]
if(a.dataInfo.va_task[b.id])then
a.reciveInfo=1
a.Label_progress:setText(string.format("%s/%s",a.condition,a.condition))
else
a.link_id=b.jump_id
a.reciveInfo=(d or 0)>=a.condition and 0 or nil
local e=a.reciveInfo==0 and a.condition or(d or 0)
a.Label_progress:setText(string.format("%s/%s",e,a.condition))
end
a.id=b["id"]
a.type=b.type
a.num=b.num
a.buyid=b.buyid
a.closeMainPanel=b.close
a.fn=function()
a.dataInfo.va_task[b.id]=true
a.reciveInfo=1
a:setBtnState()
end
a:setBtnState()
a:closeItems()
for f=1,#a.reward do
local h=g.priceIconFactory:createIconByTable(a.reward[f],g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(h)
local i=15+(110*(f-1))
h:setPosition(ccp(i,10))
a.items[f]=h
end
end
_B(_M,"setBtnState",7022,"dispose",965) end)
_R("game/modules/festivalActivity/cell/FestivalActivityCell_3",function(...) module(...,_SU"BaseListViewCell",_PS)
FestivalActivityProxy1=_RM"festivalActivity.FestivalActivityProxy"
FestivalActivityProxy2=_RM"festivalActivity.FestivalActivityProxy2"
FestivalActivityProxy3=_RM"festivalActivity.FestivalActivityProxy3"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
DisCountItemCell=_RM"activity.actDiscount.components.DisCountItemCell"
function ctor(a)
super.ctor(a)
a.proxy=a["FestivalActivityProxy"..a.festivalActivityIndex]:ins()
a.panel=g.baseJsonUI:new("UI_festival_activity_zhekou")
a:addChild(a.panel)
a.img_icon=a.panel:getUIByName("Image_gold")
a.img_tabBg=a.panel:getUIByName("Image_tabBg")
a.lb_discount=a.panel:getUIByName("Label_discount")
a.lb_num=a.panel:getUIByName("Label_number")
a.listview=a.panel:getUIByName("ListView_discount")
a.bt_get=a.panel:getUIByName("Button_get")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,DisCountItemCell,100,10,1,100,0)
end
function chooseOver(a,b)
local c=b.data
if(c.id~=a.id)then
return
end
a.proxy.chooseCallBack=nil
a.proxy:receiveReward(function()
g.rewardManager:addRewardsByFixTb({a.reward[c.index]},false)
g.spendManager:spendByInfo(a._data.price[1][1],a._data.price[1][3])
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{a.reward[c.index]})
if a.fn then a.fn()end
end,a.type,a.id,c.num,c.index)
end
_B(_M,"createTabEvent",2624,"createTabSound",1945)
function getReward(a)
if(a.readOnly)then
g.alertSuspend:showAlert(lang("dzj_str_5"))
return
end
local b=function(b)
if(b and b.id~=a.id)then
return
end
if a.level_limit>g.mainData.userdata.level then
local c=string.format(lang("dzj_str_9"),a.level_limit)
g.alertSuspend:showAlert(c)
return
end
local d=function()
if not g.festivalManager:isOpen(g.festivalConst["ACTIVITY_FESTIVAL"..a.festivalActivityIndex])then
g.alertSuspend:showAlert(lang("dzj_str_5"))
return
end
local c=b and b.num or 1
if not g.spendManager:checkIsEnoughByInfo(a._data.price[1][1],a._data.price[1][3]*c,true)then return end
local d=clone(a._data.rewardInfo,true)
d[1][3]=d[1][3]*c
if g.mainData.bagData:bagIsFullByBagReward(d)then return end
if a._data.limit[1]==1 then
a.proxy:receiveReward(function()
g.spendManager:spendByInfo(a._data.price[1][1],a._data.price[1][3]*c)
g.rewardManager:addRewardsByFixTb(d,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)
if a.fn then a.fn(c)end
end,a.type,a.id,c,1)
elseif a._data.limit[1]==2 then
a.proxy.itemID=a.id
g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a.reward,id=a.id})
a.proxy.chooseCallBack=function(b)
a:chooseOver(b)
end
end
end
g.festivalManager:updateRemoteCsv(d)
end
if(a.canBuyNum==1 or a._data.limit[1]==2)then
b()
else
g.moduleManager.open(g.panelNameConst.batchBuyPanel,{id=a.id,rewardData=a.reward[1],
canBuyNum=a.canBuyNum,priceType=a.data.price[1][1],priceNum=a.data.price[1][3],priceId=a.data.price[1][2],
sureCb=b
})
end
end
function setData(a,b,c)
super.setData(a,b,c)
a.dataInfo=a.proxy.dataInfo
a.readOnly=b.readOnly
if(b.readOnly)then
a.dataInfo=a.proxy.dataInfoArray[tostring(b.index)]
end
a._data=b
a.reward=b.rewardInfo
a.id=b["id"]
a.type=b.type
a.num=b.num
a.buyid=b.buyid
a.level_limit=a._data.limit[3]
local d=function()
if(a._data.limit[2]==-1)then
a.canBuyNum=a._data.limit[2]
else
a.canBuyNum=a._data.limit[2]-(a.dataInfo.va_discount[a._data.id]or 0)
end
if a.canBuyNum==-1 then
a.lb_num:setVisible(false)
else
a.lb_num:setVisible(true)
a.lb_num:setText(string.format("%s/%s",a.canBuyNum,a._data.limit[2]))
end
end
d()
a.fn=function(b)
b=b or 1
a.dataInfo.va_discount[a._data.id]=(a.dataInfo.va_discount[a._data.id]or 0)+b
d()
a:setBtStatus()
end
if b.price[3]then
a.lb_discount:setVisible(true)
a.img_tabBg:setVisible(true)
a.lb_discount:setText(string.format("-%s%%",b.price[3]))
else
a.lb_discount:setVisible(false)
a.img_tabBg:setVisible(false)
end
a:addMoneyIcon(b)
a:setListView()
a:setBtStatus()
end
_B(_M,"setListView",1868)
function getRealData(a,b)
local c={}
for d,e in ipairs(b)do
c[d]={reward=e,type=a._data.limit[1],max=#b}
end
return c
end
function setBtStatus(a)
if a.canBuyNum>0 or a.canBuyNum==-1 then
a.bt_get:setTouchEnabled(true)
g.util:shader(a.bt_get,0,true)
else
a.bt_get:setTouchEnabled(false)
g.util:shader(a.bt_get,1,true)
end
end
function addMoneyIcon(a,b)
local c=b.price[1][1]
local d=b.price[1][3]
if a._moneyIcon==nil then
a._moneyIcon=g.priceIconFactory:createIconById(c,0,d,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true)
a.img_icon:addChild(a._moneyIcon)
else
a._moneyIcon:removeFromParentAndCleanup(true)
a._moneyIcon=nil
a:addMoneyIcon(b)
end
end
_B(_M,"dispose",3553) end)
_R("game/modules/festivalActivity/cell/FestivalActivityCell_4",function(...) module(...,_SU"BaseListViewCell",_PS)
FestivalActivityProxy1=_RM"festivalActivity.FestivalActivityProxy"
FestivalActivityProxy2=_RM"festivalActivity.FestivalActivityProxy2"
FestivalActivityProxy3=_RM"festivalActivity.FestivalActivityProxy3"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
DisCountItemCell=_RM"activity.actDiscount.components.DisCountItemCell"
function ctor(a)
super.ctor(a)
a.proxy=a["FestivalActivityProxy"..a.festivalActivityIndex]:ins()
a.panel=g.baseJsonUI:new("UI_festival_activity_duihuan")
a:addChild(a.panel)
a.img_icon=a.panel:getUIByName("Image_gold")
a.Label_intro=a.panel:getUIByName("Label_intro")
a.lb_num=a.panel:getUIByName("Label_number")
a.listview=a.panel:getUIByName("ListView_discount")
a.bt_get=a.panel:getUIByName("Button_get")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.img_tabBg=a.panel:getUIByName("Image_tabBg")
a.lb_discount=a.panel:getUIByName("Label_discount")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,DisCountItemCell,100,10,1,100,0)
end
function chooseOver(a,b)
local c=b.data
if(c.id~=a.id)then
return
end
a.proxy.chooseCallBack=nil
a.proxy:receiveReward(function()
g.rewardManager:addRewardsByFixTb({a.reward[c.index]},false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{a.reward[c.index]})
if a.fn then a.fn()end
end,a.type,a.id,c.num,c.index)
end
_B(_M,"createTabEvent",2624,"createTabSound",1945)
function getReward(a)
if(a.readOnly and not a.proxy:canReward())then
g.alertSuspend:showAlert(lang("dzj_str_5"))
return
end
local b=function(b)
if(b and b.id~=a.id)then
return
end
local c=function()
if not g.festivalManager:isOpen(g.festivalConst["ACTIVITY_FESTIVAL"..a.festivalActivityIndex])then
g.alertSuspend:showAlert(lang("dzj_str_5"))
return
end
local c=b and b.num or 1
if(a._data.price[1][1]~=4)then
if not g.spendManager:checkIsEnoughByInfo(a._data.price[1][1],a._data.price[1][3]*c,true)then return end
end
local d=clone(a._data.rewardInfo,true)
d[1][3]=d[1][3]*c
if g.mainData.bagData:bagIsFullByBagReward(d)then return end
if(a._data.price[1][1]==4)then
a.isEnough=g.mainData.bagData:getNumByTempId(a._data.price[1][2])>=a._data.price[1][3]*c
else
a.isEnough=g.spendManager:checkIsEnoughByInfo(a._data.price[1][1],a._data.price[1][3]*c,false)
end
if(not a.isEnough)then
g.alertSuspend:showAlert(lang("dzj_str_11"))
return
end
if a.exchangeType==1 then
a.proxy:receiveReward(function()
g.rewardManager:addRewardsByFixTb(d,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)
if a.fn then a.fn(c)end
end,a.type,a.id,c,1)
elseif a.exchangeType==2 then
a.proxy.itemID=a.id
g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a.reward,id=a.id})
a.proxy.chooseCallBack=function(b)
a:chooseOver(b)
end
end
end
g.festivalManager:updateRemoteCsv(c)
end
if(a.canBuyNum==1 or a.exchangeType==2)then
b()
else
g.moduleManager.open(g.panelNameConst.batchBuyPanel,{id=a.id,rewardData=a.reward[1],
canBuyNum=a.canBuyNum,priceType=a.data.price[1][1],priceNum=a.data.price[1][3],priceId=a.data.price[1][2],
sureCb=b
})
end
end
function setData(a,b,c)
super.setData(a,b,c)
a.dataInfo=a.proxy.dataInfo
a.readOnly=b.readOnly
if(b.readOnly)then
a.dataInfo=a.proxy.dataInfoArray[tostring(b.index)]
end
a.Label_intro:setText(b.title)
a._data=b
a.reward=b.rewardInfo
a.id=b["id"]
a.type=b.type
a.num=b.num
a.buyid=b.buyid
a.exchangeType=b.exchangeType
a.isEnough=false
a.level_limit=a._data.limit[3]
local d=function()
if(a._data.price[1][1]==4)then
a.isEnough=g.mainData.bagData:getNumByTempId(a._data.price[1][2])>=a._data.price[1][3]
else
a.isEnough=g.spendManager:checkIsEnoughByInfo(a._data.price[1][1],a._data.price[1][3],false)
end
if(a._data.limit[1]==-1)then
a.canBuyNum=a._data.limit[1]
else
a.canBuyNum=a._data.limit[2]-(a.dataInfo.va_exchange[a._data.id]or 0)
end
if a.canBuyNum==-1 then
a.lb_num:setVisible(false)
else
a.lb_num:setVisible(true)
a.lb_num:setText(string.format("%s/%s",a.canBuyNum,a._data.limit[2]))
end
end
d()
a.fn=function(b)
b=b or 1
a.dataInfo.va_exchange[a._data.id]=(a.dataInfo.va_exchange[a._data.id]or 0)+b
d()
a:setBtStatus()
end
if a._data.price[3]then
a.img_tabBg:setVisible(true)
a.lb_discount:setText(string.format(lang("dzj_str_10"),b.price[3]))
else
a.img_tabBg:setVisible(false)
end
a:addMoneyIcon(b)
a:setListView()
a:setBtStatus()
end
function setBtStatus(a)
if(a.canBuyNum>0 or a.canBuyNum==-1)and a.isEnough then
a.bt_get:setTouchEnabled(true)
g.util:shader(a.bt_get,0,true)
else
a.bt_get:setTouchEnabled(false)
g.util:shader(a.bt_get,1,true)
end
end
function addMoneyIcon(a,b)
local c=b.price[1][1]
local d=b.price[1][3]
if a._moneyIcon==nil then
a._moneyIcon=g.priceIconFactory:createIconById(c,b.price[1][2],d,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true)
a.img_icon:addChild(a._moneyIcon)
else
a._moneyIcon:removeFromParentAndCleanup(true)
a._moneyIcon=nil
a:addMoneyIcon(b)
end
end
_B(_M,"setListView",1868)
function getRealData(a,b)
local c={}
for d,e in ipairs(b)do
c[d]={reward=e,type=a.exchangeType,max=#b}
end
return c
end
_B(_M,"dispose",3553) end)
_R("game/modules/festivalActivity/cell/RewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a)
super.ctor(a)
a._icon=nil
a:setSize(CCSize(90,90))
end
function setData(a,b,c)
super.setData(a,b,c)
if a._icon then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a._icon)
end
_B(_M,"dispose",2938) end)
