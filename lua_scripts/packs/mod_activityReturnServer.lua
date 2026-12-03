local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/activityReturnServer/actLoginRewardRe/ActivityLoginRewardReCell",function(...) module(...,_SM"activity.cell.ActivityRewardCell",_PS)
ActivityLoginRewardReProxy=_RM"activityReturnServer.actLoginRewardRe.ActivityLoginRewardReProxy"
ActivityItemCell=_RM"activity.cell.ActivityItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a)
super.ctor(a)
a.items={}
a.proxy=ActivityLoginRewardReProxy:ins()
a.login_num=nil
end
_B(_M,"initlayout",8059,"onChooseCall",6549,"createTabSound",1945)
function getReward(a)
if g.util:checkBagsFullByRewards(a.reward)then
return
end
local b=function()
if not g.mainData.activityLoginRewardReData:isOpen()then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
if a.ware_buy_type==2 then
g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a.reward,sureCb=function(b)
a:onChooseCall({data=b})
end})
else
a.proxy:make(
a.login_num,
function()
a:setBtnState()
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
end,
1
)
end
end
g.festivalManager:updateRemoteCsv(b)
end
_B(_M,"setData",7893,"closeItems",4346,"setBtnState",7329,"dispose",3554) end)
_R("game/modules/activityReturnServer/actLoginRewardRe/ActivityLoginRewardReItem",function(...) module(...,_SM"activity.item.ActivityCommonItem",_PS)
ActivityLoginRewardReCell=_RM"activityReturnServer.actLoginRewardRe.ActivityLoginRewardReCell"
ActivityLoginRewardReProxy=_RM"activityReturnServer.actLoginRewardRe.ActivityLoginRewardReProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ActivityLoginRewardReData=g.mainData.activityLoginRewardReData
function ctor(a,b)
super.ctor(a,b)
a.proxy=ActivityLoginRewardReProxy:ins()
a.proxy:checkDataAvialable(a:dataReady())
end
function dataReady(a)
a.db=g.databaseManager.loginRewardReReader
a:initlayout()
a:initList()
a:setData()
a:addNoter()
end
function addNoter(a)regNotification(g.noteConst.ACTIVITY_LOGIN_REWARD_RE_MAKE,a.setData,a)end
function removeNoter(a)removeNotification(g.noteConst.ACTIVITY_LOGIN_REWARD_RE_MAKE,a)end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_activity_login")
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
local d=ActivityLoginRewardReData:getEndTime()-g.timeManager:getServerTime()
a.Label_time:setText(string.format(lang("activity_3"),g.timeUtil:getDayTimeStringBySecond(d)))
a._timeLblAdapter1=LessTimeLabelAdapter:new()
a._timeLblAdapter1:regInfo(a.Label_time,a._lessTimerChangeFunc1,a,a._lessTimerComplete1,a)
a._timeLblAdapter1:setLessTime(d)
end
_B(_M,"_lessTimerChangeFunc1",2689,"_lessTimerComplete1",524)
function initList(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_rewardList,ActivityLoginRewardReCell,166,5,1,166,0)
local b=a:getListData()
a._listViewAdapter:resetData(b)
end
_B(_M,"resetItem",2590,"getListData",5098,"setData",2590,"createInstance",239,"dispose",4148) end)
_R("game/modules/activityReturnServer/actLoginRewardRe/ActivityLoginRewardReProxy",function(...) module(...,_SC"BaseProxy",_PS)
ActivityLoginRewardReData=g.mainData.activityLoginRewardReData
_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{ActivityLoginRewardReData}end
function getMonthSignNum(a)local b=ActivityLoginRewardReData.data return b.login_num or 0 end
function getMaked(a)local b=ActivityLoginRewardReData.data return b.maked end
function make(a,b,c,d)
local e=function(d,e)a:onMake(d,e,b,c)end
g.network:sendMsg(g.netConst.CS_LOGIN_REWARD_RE_RECEIVE,e,{b,d})
end
function onMake(a,b,c,d,e)
local f=a:getMaked()
table.insert(f,d)
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_54]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_54)
if e then e()end
sendNotification(g.noteConst.ACTIVITY_LOGIN_REWARD_RE_MAKE)
end
function checkShowRedPoint(a)
local b=g.databaseManager.activityReader:getNodeIdById(g.activityConst.ACTIVITY_54)
if not g.mainData.openSwitchData:isAlreadyOpen(b)then
return false
end
if not ActivityLoginRewardReData:isOpen()then
return false
end
for c=1,a:getMonthSignNum()do
if not a:checkMakedByDay(c)then
local d=g.databaseManager.loginRewardReReader
if d then
local e=d:getAllIds()
return#e>=c
end
return false
end
end
return false
end
function checkMakedByDay(a,b)
for c,d in ipairs(a:getMaked())do
if b==d then
return true
end
end
return false
end end)
