local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RC=_P.rc
_R("game/modules/activityNotify/ActivityNotifyProxy",function(...) module(...,_SC"BaseProxy",_PS)
SuperMapTimeUtil=_RM"superMap.enterView.SuperMapTimeUtil"
SuperMapBrawlTimeUtil=_RM"superMapBrawl.enterView.SuperMapTimeUtil"
SuperMapConst=_RC"SuperMapConst"
SuperMapBrawlConst=_RC"SuperMapBrawlConst"
SuperMapScuffleConst=_RC"SuperMapScuffleConst"
SuperMapScuffleTimeUtil=_RM"superMapScuffle.enterView.SuperMapTimeUtil"
FodderBattleTimeUtil=_RM"fodderBattle.enterView.SuperMapTimeUtil"
SuperMapFodderConst=_RC"SuperMapFodderConst"
_ins=nil
function toString()return"ActivityNotifyProxy"end
_B(_M,"ins",951,"ctor",1013)
function init(a)
a._fixedTimeRefreshTimerNoDelayId=-1
a.functions={[172]=a.getFirstRideInfo,[183]=a.getUnifyWorldInfo,[211]=a.getSuperMapInfo,
[222]=a.getSuperMapBrawlInfo,[224]=a.getSuperMapScuffleInfo,[265]=a.getFodderBattleInfo}
end
function initInitTimer(a)
if a._fixedTimeRefreshTimerNoDelayId~=-1 then return end
local b=g.timeManager:getServerTime()
local c=g.timeUtil:getToday0AmTimeStamp(b)
local d=(c-b)%1800
local function e()
a:OnInitTimer(curDate)
end
a._fixedTimeRefreshTimerNoDelayId=g.timerManager:addTimer(d,nil,e,1)
end
function OnInitTimer(a)
sendNotification(g.noteConst.NOTE_MAIN_ACTIVITY_NOTIFY_REFRESH)
local function b()
sendNotification(g.noteConst.NOTE_MAIN_ACTIVITY_NOTIFY_REFRESH)
end
a._repeatTimerId=a._repeatTimerId or g.timerManager:addTimer(1800,b,nil,0)
end
function getNotifyInfo(a)
if g.SDKUtil.getAppleReviewState()then
return
end
if a._fixedTimeRefreshTimerNoDelayId==-1 then
a:initInitTimer()
end
local b=g.timeManager:getServerTime()
local c=g.timeUtil:getSecondByString2(g.mainData.userdata.server_open_time)
if b-c<20*24*3600 then
return nil
end
local d=g.databaseManager.activityNotifyReader:getAllIds()
local e={}
for f,h in ipairs(d)do
local i=g.databaseManager.activityNotifyReader:getRowById(h)
if i.open_level<=g.mainData.userdata.level then
if a.functions[i.functionnode_id]then
local j=a.functions[i.functionnode_id](a)
j.record=i
if(i.functionnode_id==211 and g.mainData.userdata.cross_guild_war_close)or
i.functionnode_id==222 or
(i.functionnode_id==224 and g.mainData.userdata.cross_guild_war_dev_close)then
else
if a:isShow(j)then
j.order=i.order
table.insert(e,j)
end
end
end
end
end
table.sort(e,function(a,b)
return a.order<b.order
end)
return e[1]
end
function isShow(a,b)
local c=g.timeManager:getServerTime()
return c>=b.openTime-b.record.ahead_time*3600-10 and c<b.closeTime
end
function getUnifyWorldInfo(a)
local b=g.databaseManager.unifyWorldConfigReader:getRowById(1)
local c=g.timeManager:getServerTime()
local d=g.timeUtil:getToday0AmTimeStamp(c)
local e=g.timeUtil:getSecondByString2(b.exist_time[1][1].."00")
e=e+b.during_next*math.ceil((d-e)/b.during_next)
local f=e+g.timeUtil:getSecondByStr(b.normal_time[1][1])
local h=e+g.timeUtil:getSecondByStr(b.fight_time[1][2])
local i={openTime=f,closeTime=h}
return i
end
function getFirstRideInfo(a)
local b=g.databaseManager.firstRideConfigReader:getRowById(1)
local c=g.timeManager:getServerTime()
local d=g.timeUtil:getToday0AmTimeStamp(c)
local e=g.timeUtil:getSecondByString2(b.exist_time)
local f=e+(b.sign_time-b.sign_time%(3600*24))
local h=f+b.during_next*math.ceil((d-f)/b.during_next)
local i=h+g.timeUtil:getSecondByStr(b.fight_time[1][1])
local j=h+g.timeUtil:getSecondByStr(b.final_time[1][2])
local k={openTime=i,closeTime=j}
return k
end
function getSuperMapInfo(a)
local b,c=SuperMapTimeUtil:getRoundAndBeiginTime()
local d=SuperMapTimeUtil:getCurPhases()
local e=SuperMapTimeUtil:getCurSessionPhases(d[4])
local f=SuperMapConst.COMPETITION_PHASE
local g=e[f.COMPETITION_PREPARE][2]+c
if not SuperMapTimeUtil:getIsMonthly(d[4])then
g=e[f.PREPARATION_PHASE][2]+c
end
local h=e[f.CONFUSED_PHASE][2]+c
local i={openTime=g,closeTime=h}
return i
end
function getSuperMapScuffleInfo(a)
local b,c=SuperMapScuffleTimeUtil:getRoundAndBeiginTime()
local d=SuperMapScuffleTimeUtil:getCurPhases()
local e=SuperMapScuffleTimeUtil:getCurSessionPhases(d[4])
local f=SuperMapScuffleConst.COMPETITION_PHASE
local h=e[f.COMPETITION_PREPARE][2]+c
if not SuperMapScuffleTimeUtil:getIsMonthly(d[4])then
h=e[f.PREPARATION_PHASE][2]+c
end
local i=e[f.COMPETITION_BRAWL_PHASE][2]+c
local j={openTime=h,closeTime=i}
if g.mainData.userdata.cross_guild_war_dev_close then
j={openTime=g.timeManager:getServerTime()+(3600*24*7),closeTime=g.timeManager:getServerTime()+3600*24*8}
end
return j
end
function getSuperMapBrawlInfo(a)
local b,c=SuperMapBrawlTimeUtil:getRoundAndBeiginTime()
local d=SuperMapBrawlTimeUtil:getCurPhases()
local e=SuperMapBrawlTimeUtil:getCurSessionPhases(d[4])
local f=SuperMapBrawlConst.COMPETITION_PHASE
local g=e[f.COMPETITION_PREPARE][2]+c
if not SuperMapBrawlTimeUtil:getIsMonthly(d[4])then
g=e[f.PREPARATION_PHASE][2]+c
end
local h=e[f.COMPETITION_BRAWL_PHASE][2]+c
local i={openTime=g,closeTime=h}
return i
end
function getFodderBattleInfo(a)
local b,c=FodderBattleTimeUtil:getRoundAndBeiginTime()
local d=FodderBattleTimeUtil:getCurPhases()
local e={openTime=0,closeTime=0}
if g.mainData.userdata.fodder_battle_close then return e end
if d then
local f=FodderBattleTimeUtil:getFightSessionByPage(6)
local h=f.endTimeStr
local i=FodderBattleTimeUtil:getApplySeesion(1)
if i or d.phases>=SuperMapFodderConst.COMPETITIONFB.NOT_START then
e={openTime=i.beginTimeStr,closeTime=h}
end
end
return e
end
_B(_M,"essentialData",37) end)
_R("game/modules/activityNotify/ActivityNotifyTipsBtn",function(...) module(...,_SU"BaseUI",_PS)
ActivityNotifyProxy=_RM"activityNotify.ActivityNotifyProxy"
SuperMapConst=_RC"SuperMapConst"
SuperMapTimeUtil=_RM"superMap.enterView.SuperMapTimeUtil"
SuperMapBrawlTimeUtil=_RM"superMapBrawl.enterView.SuperMapTimeUtil"
SuperMapBrawlConst=_RC"SuperMapBrawlConst"
SuperMapScuffleTimeUtil=_RM"superMapScuffle.enterView.SuperMapTimeUtil"
SuperMapScuffleConst=_RC"SuperMapScuffleConst"
FodderBattleTimeUtil=_RM"fodderBattle.enterView.SuperMapTimeUtil"
SuperMapFodderConst=_RC"SuperMapFodderConst"
function ctor(a,b)a.proxy=ActivityNotifyProxy:ins()a:initlayout()end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_main_active_notify")
a:addChild(a.panel)
a.pl_pos=a.panel:getUIByName("Panel_position")
a.img_floor=a.panel:getUIByName("Image_floor")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_time=a.panel:getUIByName("Label_time_show")
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_time,ccc3(0,0,0))
local b=g.resPathConst.PublicSource.."icon/"
a.openIcon=ImageView:create()
a.openIcon:setAnchorPoint(CCPoint(.5,.5))
a.pl_pos:addChild(a.openIcon)
a.panel:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
a.pl_pos:setScale(0.9)
g.util:shader(a.openIcon,1,false,true)
else
local d=false
if c==TOUCH_EVENT_ENDED then
g.linkTargetManager:linkById(a.record.linkid)
d=true
elseif c==TOUCH_EVENT_CANCELED then
d=true
end
if d and a.panel then
a.pl_pos:setScale(1)
g.util:shader(a.openIcon,0)
end
end
end)
end
function setInfo(a,b)
a.record=b.record
a.needRefreshTimer=b.closeTime~=a.closeTime
a.openTime=b.openTime
a.closeTime=b.closeTime
a:updateUI()
end
function updateUI(a)
local b=g.timeManager:getServerTime()
if b>=a.closeTime then
sendNotification(g.noteConst.NOTE_MAIN_ACTIVITY_NOTIFY_REFRESH)
return
end
a.lb_name:setText(a.record.activity_name)
local c=string.format("%sachieve/%s.png",g.resPathConst.Icon,a.record.activity_picture)
a.openIcon:loadTexture(c)
a:setTimer()
end
function setTimer(a)
if not a.needRefreshTimer then
return
end
if a.timerId then
g.timerManager:removeTimer(a.timerId)
end
local function b()
local b=g.timeManager:getServerTime()
local c=lang("translate_3378")
if b<a.openTime and a.record.id~=3 then
c=g.timeUtil:getTimeString(a.openTime-b)..lang("translate_3377")
end
if a.record.id==3 then
local d,e,f=SuperMapTimeUtil:getcountDown(true)
local h=g.timeUtil:getDayTimeStringBySecond3(f-b,true)
c=string.format("%s %s",h,SuperMapConst.COMPETITION_QUICK_PHASE_DES[d].dec)
end
if a.record.id==4 then
local i,j,k=SuperMapBrawlTimeUtil:getcountDown(true)
local l=g.timeUtil:getDayTimeStringBySecond3(k-b,true)
c=string.format("%s %s",l,SuperMapBrawlConst.COMPETITION_QUICK_PHASE_DES[i].dec)
end
if a.record.id==5 then
local m,n,o=SuperMapScuffleTimeUtil:getcountDown(true)
local p=g.timeUtil:getDayTimeStringBySecond3(o-b,true)
c=string.format("%s %s",p,SuperMapScuffleConst.COMPETITION_QUICK_PHASE_DES[m].dec)
end
if a.record.id==6 then
local q=FodderBattleTimeUtil:getCurPhases()
if q then
local r,s,t=q.phases,q.beginTimeStr,q.endTimeStr
local u=g.timeUtil:getDayTimeStringBySecond3(t-b,true)
if r==0 then
c=string.format("%s %s",u,SuperMapFodderConst.COMPETITIONFB_PHASE_DES_NOTIFY[q.state].title)
elseif r==-1 then
c=string.format("%s %s",u,SuperMapFodderConst.COMPETITIONFB_DES_NOTIFY[r])
elseif r==6 and q.state==6 then
c=string.format(lang("translate_4624"),u,SuperMapFodderConst.COMPETITIONFB_PHASE_DES_NOTIFY[q.state].title)
else
c=string.format("%s %s%s",u,SuperMapFodderConst.COMPETITIONFB_DES_NOTIFY[r],SuperMapFodderConst.COMPETITIONFB_PHASE_DES_NOTIFY[q.state].title)
end
else
a.timerId=g.timerManager:removeTimer(a.timerId)
a:updateUI()
end
end
a.lb_time:setText(c)
end
local function c()
g.timerManager:removeTimer(a.timerId)
a:updateUI()
end
local d=g.timeManager:getServerTime()
a.timerId=g.timerManager:addTimer(1,b,c,a.closeTime-d)
end
_B(_M,"createInstance",239,"dispose",965) end)
