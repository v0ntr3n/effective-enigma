local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SC=_P.sc local _RM=_P.rm
_R("game/modules/offLegion/EnOffLegionProxy",function(...) module(...,_SC"BaseProxy",_PS)
OffLegionProxy=_RM"offLegion.OffLegionProxy"
_ins=nil
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a._proxy=OffLegionProxy:ins()end
function enterOffLegionBattle(a)
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_73,true)then
return
end
local b=g.mainData.legionData:getGuildID()
if b then
local c=a._proxy:checkIsSignUpTime()
if c then
g.moduleManager.open(g.panelNameConst.offLegionSignPanel)
else
g.moduleManager.open(g.sceneNameConst.offLegionScene,nil,true)
end
else
g.alertSuspend:showAlert(lang("world_team_25"))
end
end end)
_R("game/modules/offLegion/OffLegionProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"_moduleRequestMethodName",13,"essentialData",37,"parseData",36,"getOffset0Time",4021)
function getAllCrossBattleTimer(a)
local b=g.timeManager:getServerTime()
local c=g.timeUtil:getDateByTime(b)
local d=c.wday
local e=g.offLegionConst.BATTLE_WEEK
local f=g.databaseManager.crossClanBattleConfigReader:getSignUpBeginTime()
local h=f+g.databaseManager.crossClanBattleConfigReader:getSignUpLastTime()
local i=g.databaseManager.crossClanBattleConfigReader:getBattleBeginTime()
local j=nil
local k=nil
local l=nil
local m=#e
local n={}
local o,p=nil,nil
if m==1 then
o=e[1]
if o<d then
table.insert(n,a:getOffset0Time(o-d))
table.insert(n,a:getOffset0Time(o-d+7))
elseif o>d then
table.insert(n,a:getOffset0Time(o-d-7))
table.insert(n,a:getOffset0Time(o-d))
else
table.insert(n,a:getOffset0Time(d-7))
table.insert(n,a:getOffset0Time(0))
table.insert(n,a:getOffset0Time(d+7))
end
else
if d<e[1]then
o,p=e[m],e[1]
table.insert(n,a:getOffset0Time(o-d-7))
table.insert(n,a:getOffset0Time(p-d))
elseif d>e[m]then
o,p=e[m],e[1]
table.insert(n,a:getOffset0Time(o-d))
table.insert(n,a:getOffset0Time(p-d+7))
elseif d==e[1]then
o,p=e[m],e[2]
table.insert(n,a:getOffset0Time(o-d-7))
table.insert(n,a:getOffset0Time(0))
table.insert(n,a:getOffset0Time(p-d))
elseif d==e[m]then
o,p=e[m-1],e[1]
table.insert(n,a:getOffset0Time(o-d))
table.insert(n,a:getOffset0Time(0))
table.insert(n,a:getOffset0Time(p-d+7))
else
for q,r in ipairs(e)do
if d==r then
o,p=e[q-1],e[q+1]
table.insert(n,a:getOffset0Time(o-d))
table.insert(n,a:getOffset0Time(0))
table.insert(n,a:getOffset0Time(p-d))
break
elseif d<r then
o,p=e[q-1],r
table.insert(n,a:getOffset0Time(o-d))
table.insert(n,a:getOffset0Time(p-d))
break
end
end
end
end
local s,t,u,v,w
local x=false
for y,z in ipairs(n)do
s=z+f
local A=g.timeUtil:getDateByTime(s)
local B=A.wday
local C=B
local D=false
for E,F in pairs(e)do
if F==B then
j=i[E]
k=j+g.databaseManager.crossClanBattleConfigReader:getBattleLastTime()
D=true
end
end
if D==true then
t=z+h
u=z+j
v=z+k
if s<=b and b<v then
x=true
break
elseif b<s then
break
end
end
end
return s,t,u,v,x,w
end
function getSignBeginAndEndTime(a)local b,c=a:getAllCrossBattleTimer()return b,c end
_B(_M,"checkIsSignUpTime",4769)
function getBattleBeginAndEndTime(a)local b,c,d,e=a:getAllCrossBattleTimer()return d,e end
function checkIsBattleTime(a)
local b=g.timeManager:getServerTime()
local c,d=a:getBattleBeginAndEndTime()
if b>=c and b<d then
return true,d-b
end
return false,c-b
end
function sendSign(a)
local b=g.mainData.legionData:getGuildID()
if not b then
g.alertSuspend:showAlert(lang("legion_have_quit_legion"))
return
end
local c,d=a:checkIsSignUpTime()
if not c then
g.alertSuspend:showAlert(lang("legion_battle_sign_is_end"))
return
end
end
_B(_M,"sendSignSuccess",36) end)
