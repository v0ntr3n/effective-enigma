local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/festivalRedBag/FestivalRedBagCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
FestivalRedBagProxy=_RM"festivalRedBag.FestivalRedBagProxy"
DisCountItemCell=_RM"activity.actDiscount.components.DisCountItemCell"
function ctor(a)
super.ctor(a)
a.proxy=FestivalRedBagProxy:ins()
a:initIcon()
a:initlayout()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_festival_redBag_cell")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_des=a.panel:getUIByName("Label_word5")
a.Label_progress=a.panel:getUIByName("Label_10")
a.Button_recharge=a.panel:getUIByName("Button_recharge")
a.Button_recieve=a.panel:getUIByName("Button_get")
a.listview=a.panel:getUIByName("ListView_reward")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,DisCountItemCell,100,10)
end
_B(_M,"createTabEvent",4379,"createTabSound",3361)
function getReward(a)
if not a.reciveInfo then
g.moduleManager.open(g.panelNameConst.vipPanel)
return
end
if g.util:checkBagsFullByRewards(a.data.reward)then
return
end
local b=function()
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL_REDBG)then
g.alertSuspend:showAlert(lang("dzj_str_5"))
return
end
a:onGet()
end
g.festivalManager:updateRemoteCsv(b)
end
function onGet(a)
local b=function()
g.rewardManager:addRewardsByFixTb(a.data.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.data.reward)
if a.fn then a.fn()end
end
a.proxy:getReward(a.data.id,b)
end
function initIcon(a)
local b=g.resPathConst.PublicSource.."icon/public_icon_yilingqu.png"
a.getIcon=ImageView:create()
a.getIcon:setAnchorPoint(CCPoint(0.5,0.5))
a.getIcon:loadTexture(b)
a.getIcon:setPosition(ccp(569,68))
a:addChild(a.getIcon)
a.getIcon:setVisible(false)
end
function setData(a,b,c)
a.index=c
a.data=b
a.Label_des:setText((b.recharge*10)..lang("dzj_str_12"))
a.reciveInfo=nil
if(b.isGet)then
a.reciveInfo=1
elseif(b.todayRechage>=b.recharge)then
a.reciveInfo=0
end
local d=b.todayRechage
if(d>b.recharge)then
d=b.recharge
end
a.Label_progress:setText(string.format("%s/%s",d*10,b.recharge*10))
a.fn=b["fn"]
a:setBtnState()
a:setListView()
end
_B(_M,"setBtnState",7022)
function setListView(a)a._listViewAdapter:resetData(a:getRealData(a.data.reward))end
_B(_M,"getRealData",4566,"dispose",3553) end)
_R("game/modules/festivalRedBag/FestivalRedBagPanel",function(...) module(...,_SU"BasePanel",_PS)
FestivalRedBagCell=_RM"festivalRedBag.FestivalRedBagCell"
FestivalRedBagProxy=_RM"festivalRedBag.FestivalRedBagProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a,b)
super.ctor(a,b)
a:initlayout()
a:setBlackBg()
a.proxy=FestivalRedBagProxy:ins()
a:setOutSideClose(true)
local c=function()
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL_REDBG)then
g.alertSuspend:showAlert(lang("dzj_str_5"))
return
end
a:dataReady()
end
g.festivalManager:updateRemoteCsv(c)
end
function updateData(a)
a.proxy:getInfo(function(b)
a:resetListData()
end)
end
function dataReady(a)
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_FESTIVAL_REDBG)
a.proxy.updateData=function()a:resetListData()end
local b=a.db.endTime-g.timeManager:getServerTime()
local c=CCRepeatForever:create(CCSequence:createWithTwoActions(CCCallFunc:create(function()
a.Label_time:setText(lang("dzj_str_6")..g.timeUtil:getDayTimeStringBySecond(b))
if(b<=0)then
a.Label_time:stopAllActions()
a:close()
end
b=b-1
end),CCDelayTime:create(1)))
a.Label_time:runAction(c)
a.word3Lab:setText(a.db:getRowById(1).redBag_des)
local d=g.timeManager:getServerTime()
local e=g.timeUtil:getDateByTime(d)
local f=g.timeUtil:getTimeByDate({year=e.year,month=e.month,day=e.day,hour="23",min=59,sec=59})
local h=f-d+1
local i=CCSequence:createWithTwoActions(CCDelayTime:create(h),CCCallFunc:create(function()
a:close()
end))
a.Label_time:runAction(i)
a:updateData()
end
function resetListData(a)
local b=a.proxy.dataInfo
for c=1,#a.proxy.rewardInfoTable do
a.proxy.rewardInfoTable[c].fn=function()a:resetListData()end
end
a:sortByGet(a.proxy.rewardInfoTable)
a._listViewAdapter:resetData(a.proxy.rewardInfoTable)
end
function sortByGet(a,b)
local c={}
for d=#b,1,-1 do
local e=b[d]
if(e.isGet)then
table.insert(c,table.remove(b,d))
end
end
for f=1,#c do
table.insert(b,c[f])
end
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_festival_redBag")
a:addWidget(a.panel)
a.lihui=g.spineSpriteManager:getLihuiSprite(1108)
a.panel:getUIByName("Panel_lihui"):addChild(a.lihui)
a.lihui:setScale(1.5)
a.ListView_reward=a.panel:getUIByName("ListView_13")
a.word3Lab=a.panel:getUIByName("Label_word3")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_reward,FestivalRedBagCell,160,2)
a.Label_time=a.panel:getUIByName("Label_deadline")
g.util.addLabelStroke(a.Label_time,ccc3(0,0,0))
end
function getName(a)return g.panelNameConst.festivalRedBagPanel end
function dispose(a)
a.proxy.updateData=nil
a.lihui:dispose()
a._listViewAdapter:dispose()
super.dispose(a)
end end)
_R("game/modules/festivalRedBag/FestivalRedBagProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function getInfo(a,b)
g.network:sendMsg("activityFestivalRedBag.getInfo",
function(c,d)
a.dataInfo=c
a:isShowRedPoint()
b(c,d)
end,nil,true)
end
function getReward(a,b,c)
local d=function(d,e)
a.dataInfo.got_rewards[tostring(b)]=true
a:isShowRedPoint()
c(d)
end
g.network:sendMsg("activityFestivalRedBag.receiveReward",d,{b})
end
function getListDataInfo(a)
if(not a.db)then
a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_FESTIVAL_REDBG)
local b=a.db:getAllIds()
a.maxNum=#b
end
a.rewardInfoTable={}
local c=a:getCurDay()
for d=1,a.maxNum do
local e=a.db:getRowById(d)
if(e.time[1]<=c and e.time[2]>=c)then
table.insert(a.rewardInfoTable,e)
end
end
local f=a.dataInfo
local h=false
for i=1,#a.rewardInfoTable do
local j=a.rewardInfoTable[i]
j.todayRechage=f.recharge_rmb
j.isGet=f.got_rewards[tostring(j.id)]
h=h or(not j.isGet and j.todayRechage>=j.recharge)
end
return a.rewardInfoTable,h
end
function isShowRedPoint(a)
if(not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_FESTIVAL_REDBG))then
return
end
local b=function()
local b=false
a.rewardInfoTable,b=a:getListDataInfo()
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_HONGBAODAFANGSONG,isShow=b,isAct=true})
end
if(a.dataInfo)then
b()
else
local c=function()
a:getInfo(function()
if(a.updateData)then
a.updateData()
end
end,a)
end
regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,c,a)
g.mainData.userdata:bindSetter("gold_recharge_accum_all",c,a)
c()
end
end
function getCurDay(a)
local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_FESTIVAL_REDBG).startTime
local c=g.timeUtil:getToday0AmTimeStamp(b)
local d=g.timeManager:getServerTime()
local e=d-c
local f=math.ceil(e/(86400))
a.dayIndex=f
return a.dayIndex
end end)
