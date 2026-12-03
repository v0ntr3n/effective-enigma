local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/firstRide/FirstRideProxy",function(...) module(...,_SC"BaseProxy",_PS)
ChatConst=g.chatConst
FightProxy=require("game.battle.fight.FightProxy"):ins()
CopyAccountDto=_RS"copy.CopyAccountDto"
BarrageProxy=_RM("barrage.BarrageProxy"):ins()
FirstRideNetwork=_RM"firstRide.FirstRideNetwork"
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.network=FirstRideNetwork:ins()
a.chatRp=false
a.privateChatRp=false
a.canSend=true
a.campData={}
a.worldData={}
a.privateData={}
a.channel=nil
if not hasNotification(g.firstRideConst.FIRST_RIDE_CHAT,a)then
regNotification(g.firstRideConst.FIRST_RIDE_CHAT,a.onChatMessage,a)
end
end
function essentialData(a)return{g.mainData.firstRideData}end
_B(_M,"_moduleRequestMethodName",306)
function parseData(a,b)g.mainData.firstRideData:parseData(b)end
function getData(a)return g.mainData.firstRideData:getData()end
_B(_M,"firstRideIsOpen",892)
function getPeriodFirstRide(a)return g.mainData.firstRideData:getPeriodFirstRide()end
function checkFirstRideRP(a)return g.mainData.firstRideData:checkFirstRideRP()end
function getInfo(a)return g.mainData.firstRideData:getInfo()end
function setInfo(a,b)g.mainData.firstRideData:setInfo(b)end
function getFightTimeEnd(a)return g.mainData.firstRideData:getFightTimeEnd()end
function getMotionId(a,b)
local c=b["utid"]
local d=g.databaseManager.heroReader:getInfoById(c)
local e=d["sex"]
if b["dress_id"]and b["dress_id"]>0 then
local f=g.databaseManager.fashionReader:getRowById(b["dress_id"])
return f["model"][e]
else
return d["motion_id"]
end
end
function getPlatformByServerId(a,b)return g.mainData.firstRideData:getPlatformByServerId(b)end
function getServerList(a,b)return g.mainData.firstRideData:getServerList(b)end
function goWatch(a)
local b=g.timeManager:getServerTime()
if b-g.mainData.firstRideData.watch_time<=2 then
g.alertSuspend:showAlert(lang("translate_3302"))
return
end
g.mainData.firstRideData.watch_time=b
a:getFirstRideRoomList(function(b)
if not next(b)then
g.alertSuspend:showAlert(lang("translate_3303"))
return
end
if#b>1 then
g.moduleManager.open(g.panelNameConst.firstRideRoomListPanel,b)
else
g.mainData.firstRideData.watch_room_id=b[1].room_id
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.firstRideSignPanel)then
g.moduleManager.close(g.panelNameConst.firstRideSignPanel)
end
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.firstRideGroupPanel)then
g.moduleManager.close(g.panelNameConst.firstRideGroupPanel)
end
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.firstRideCheerPanel)then
g.moduleManager.close(g.panelNameConst.firstRideCheerPanel)
end
a:ins():checkDataAvialable(function(...)
g.firstRideManager:openMainPanel("init")
end)
end
end)
end
function getMyTeamDirection(a)return g.mainData.firstRideData:getMyTeamDirection()end
function getFirstAllBuffAddToPercent(a)
local b=g.mainData.firstRideData:getDbConfigData().giftid1[1][1]/100
local c=g.mainData.firstRideData.buy_buff_record.my
local d=0
for e,f in ipairs(c)do
if f._type=="attack"then
d=d+b
end
end
return math.min(d,100)
end
function getSecondAllBuffAddToPercent(a)
local b=g.mainData.firstRideData:getDbConfigData().giftid2[1][1]/100
local c=g.mainData.firstRideData.buy_buff_record.my
local d=0
local e=g.mainData.userdata.pid
local f=g.mainData.userdata.server_id
for h,i in ipairs(c)do
if i._type=="attack_self"and e==i.pid and f==i.server_id then
d=d+b
end
end
return math.min(d,100)
end
_B(_M,"getBuyNumTab",6369)
function getMyCountryId(a)return a:getInfo().my_country_id end
function getBuffAddToPercent(a,b,c,d,e,f)
local h=g.mainData.firstRideData:getDbConfigData().giftid1[1][1]/100
local i=g.mainData.firstRideData:getDbConfigData().giftid2[1][1]/100
local j=nil
if b==true then
j=g.mainData.firstRideData.buy_buff_record.my
else
j=g.mainData.firstRideData.buy_buff_record.other
end
local k=0
if c=="attack"then
for l,m in ipairs(j)do
if m.time<=d and m._type==c then
k=k+h
end
end
end
if c=="attack_self"then
for n,o in ipairs(j)do
if o.time<=d and o._type==c and e==o.pid and f==o.server_id then
k=k+i
end
end
end
return math.min(k,100)
end
function loginFirstRideBattle(a,b)
local c=function(a,c)
b(a,c)
end
a.network:sendMsg(g.netConst.CS_FIRST_RIDE_LOGIN,c,{g.mainData.userdata.server_id,g.mainData.userdata.pid})
end
function getFirstRideBattleHost(a,b)
local c=function(a,c)if b then b(a)end end
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_GET_HOST,c)
end
function getFirstRideRoomList(a,b)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_GET_ROOM_LIST,function(a,c)
if a=="stage"then
return
end
if b then
b(a)
end
end,{})
end
function getMyRankAfterBattle(a,b)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_GET_MY_RANK_AFTER_BATTLE,function(a,c)
if a=="stage"then
return
end
if b then
b(a)
end
end,{})
end
function getBuffRecord(a,b)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_GET_BUFF_RECORD,function(c,d)
if c=="stage"then
return
end
local e={}
e.my={}
e.other={}
local f=a:getMyCountryId()
for h,i in pairs(c.va_buff_attack)do
if next(i)~=nil then
for j,k in pairs(i)do
local l={}
l._type="attack"
l.country_id=h
for m,n in pairs(k)do
l[m]=n
end
local o=a:getPeriodFirstRide()
if o.period==g.firstRideConst.FIRST_RIDE_PERIOD_FIGHT then
if tonumber(h)==tonumber(f)then
l.my=true
table.insert(e.my,l)
else
l.my=false
table.insert(e.other,l)
end
elseif o.period==g.firstRideConst.FIRST_RIDE_PERIOD_FINAL then
local p=nil
local q=nil
local r=a:getInfo()
for s,t in pairs(r.vs.left.country)do
if tonumber(f)==t then
p="left"
end
end
for u,v in pairs(r.vs.right.country)do
if tonumber(f)==v then
p="right"
end
end
for w,x in pairs(r.vs.left.country)do
if tonumber(h)==x then
q="left"
end
end
for y,z in pairs(r.vs.right.country)do
if tonumber(h)==z then
q="right"
end
end
if p==q then
l.my=true
table.insert(e.my,l)
else
l.my=false
table.insert(e.other,l)
end
end
end
end
end
for A,B in pairs(c.va_buff_attack_user)do
if next(B)~=nil then
for C,D in pairs(B)do
local E={}
E._type="attack_self"
E.country_id=A
for F,G in pairs(D)do
E[F]=G
end
local H=a:getPeriodFirstRide()
if H.period==g.firstRideConst.FIRST_RIDE_PERIOD_FIGHT then
if tonumber(A)==tonumber(f)then
E.my=true
table.insert(e.my,E)
else
E.my=false
table.insert(e.other,E)
end
elseif H.period==g.firstRideConst.FIRST_RIDE_PERIOD_FINAL then
local I=nil
local J=nil
local K=a:getInfo()
for L,M in pairs(K.vs.left.country)do
if tonumber(f)==M then
I="left"
end
end
for N,O in pairs(K.vs.right.country)do
if tonumber(f)==O then
I="right"
end
end
for P,Q in pairs(K.vs.left.country)do
if tonumber(A)==Q then
J="left"
end
end
for R,S in pairs(K.vs.right.country)do
if tonumber(A)==S then
J="right"
end
end
if I==J then
E.my=true
table.insert(e.my,E)
else
E.my=false
table.insert(e.other,E)
end
end
end
end
end
table.sort(e.my,function(a,b)
if a.time and b.time then
return a.time<b.time
end
end)
table.sort(e.other,function(a,b)
if a.time and b.time then
return a.time<b.time
end
end)
g.mainData.firstRideData.buy_buff_record=e
if b then
b(e)
end
end,{})
end
function buyBuff(a,b,c)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_BUY_BUFF,function(d,e)
if d=="stage"then
g.alertSuspend:showAlert(lang("translate_3199"))
return
end
if d=="param"then
g.alertSuspend:showAlert(lang("translate_3200"))
return
end
if d=="fail"then
g.alertSuspend:showAlert(lang("translate_3201"))
return
end
if d=="ok"then
g.alertSuspend:showAlert(lang("translate_3063"))
table.insert(g.mainData.firstRideData.buy_buff_record.my,{
pid=g.mainData.userdata.pid,
server_id=g.mainData.userdata.server_id,
time=g.timeManager:getServerTime(),
uname=g.mainData.userdata.uname,
_type=b==1 and"attack"or"attack_self",
country_id=a:getMyCountryId(),
my=true,
})
g.mainData.userdata.gold=g.mainData.userdata.gold-c
local f=a:getInfo()
local h=a:getBuyNumTab()
local i={}
for j,k in pairs(h)do
local l=k
if tonumber(j)==tonumber(b)then
l=l+1
end
i[j]=l
end
f.va_buy=i
a:setInfo(f)
sendNotification(g.firstRideConst.FIRST_RIDE_REFRESH_BUY_TIMES)
end
end,{b})
end
function csEncourageCountry(a,b,c)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_CHEER_COUNTRY,function(d,e)
if d=="stage"then
return
end
local f=a:getInfo()
f.cheerInfo.country=b.country
f.cheerInfo.score=b.score
a:setInfo(f)
sendNotification(g.firstRideConst.FIRST_RIDE_ENCOURAGE_COUNTRY_CHANGE)
if c then
c(d)
end
end,{b.country[1]})
end
function csEncouragePerson(a,b,c)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_CHEER_PERSON,function(d,e)
if d=="stage"then
return
end
local f=a:getInfo()
f.cheerInfo.person=b
a:setInfo(f)
sendNotification(g.firstRideConst.FIRST_RIDE_ENCOURAGE_PERSON_CHANGE)
if c then
c(d)
end
end,{b.serverId,b.pid})
end
function csGetEncouragePersonList(a,b)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_GET_ENCOURAGE_PERSON,function(a,c)
if a=="stage"then
return
end
if b then
b(a)
end
end,{})
end
function csGetEncourageCountryList(a,b)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_GET_ENCOURAGE_COUNTRY,function(a,c)
if a=="stage"then
return
end
if b then
b(a)
end
end,{})
end
function csSubCd(a,b)
g.mainData.firstRideData.sub_cd_time=g.timeManager:getServerTime()
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_SUBCD,function(a,c)
if a=="stage"then
g.alertSuspend:showAlert(lang("translate_3304"))
return
end
if a=="joined"then
g.alertSuspend:showAlert(lang("translate_3305"))
return
end
if a=="not_cd"then
g.alertSuspend:showAlert(lang("translate_3306"))
return
end
if a=="ok"or a=="cd_buff"then
if b then
b()
end
end
end,{})
end
function csJoin(a,b,c)
g.util.dump(b,"transferIdtransferIdtransferIdtransferId")
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_JOIN,function(a,b)
if a=="stage"then
g.alertSuspend:showAlert(lang("translate_3202"))
return
end
if a=="team"then
g.alertSuspend:showAlert(lang("translate_3203"))
return
end
if a=="joined"then
g.alertSuspend:showAlert(lang("translate_3204"))
return
end
if a=="cd"then
g.alertSuspend:showAlert(lang("translate_3205"))
return
end
if a=="fail"then
g.alertSuspend:showAlert(lang("translate_3206"))
return
end
if a=="param"then
g.alertSuspend:showAlert(lang("translate_3307"))
return
end
if a=="ok"then
g.alertSuspend:showAlert(lang("translate_3207"))
g.mainData.firstRideData.my_arrived_time=0
if c then
c()
end
end
end,{b})
end
function csDoPraise(a,b)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_LIKE,function(a,c)
if a=="wrong stage"then
g.alertSuspend:showAlert(lang("translate_3208"))
return
end
if a=="ok"then
local d=g.mainData.firstRideData:getDbConfigData()
g.rewardManager:addRewardsByFixTb(d.like_reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d.like_reward)
if b then
b()
end
end
end,{})
end
function csGetTopInfo(a,b)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_GET_WORSHIP_INFO,function(a,c)
if b then
b(a)
end
end,{})
end
function csUpdateFightPower(a,b,c)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_REFRESH_FIGHT_FORCE,function(a,b)
if a=="cd"then
g.alertSuspend:showAlert(lang("translate_2959"))
return
end
if a=="try again"then
g.alertSuspend:showAlert(lang("translate_3209"))
return
end
if c then
c(a)
end
end,{b})
end
function csSquadEnroll(a,b,c)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_SQUAD_ENROLL,function(b)
if b=="wrong stage"then
g.alertSuspend:showAlert(lang("translate_3210"))
return
end
if b=="try again"then
g.alertSuspend:showAlert(lang("translate_3211"))
return
end
if b=="not ready"then
g.alertSuspend:showAlert(lang("translate_3212"))
return
end
if b=="enrolled"then
g.alertSuspend:showAlert(lang("translate_3213"))
return
end
if b=="ok"then
local d=a:getInfo()
d.isEnrolled=true
a:setInfo(d)
sendNotification(g.firstRideConst.FIRST_RIDE_TIPS_MENU)
if c then
c(b)
end
end
end,{b})
end
function getInviteList(a,b)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_GET_INVITE_LIST,function(a)
if b then
b(a)
end
end,{})
end
function csReady(a,b,c)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_READY,function(b)
if b=="wrong stage"then
g.alertSuspend:showAlert(lang("translate_3214"))
return
end
if b=="try again"then
g.alertSuspend:showAlert(lang("translate_3211"))
return
end
if b=="no team"then
g.alertSuspend:showAlert(lang("translate_3215"))
return
end
if b=="enrolled"then
g.alertSuspend:showAlert(lang("translate_3216"))
return
end
if b=="ok"then
local d=a:getInfo()
d.isReady=true
d.squadInfo[d.posId].isReady=true
a:setInfo(d)
if c then
c(d.posId)
end
end
end,{b})
end
function csCancelReady(a,b,c)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_CANCEL_READY,function(b)
if b=="wrong stage"then
g.alertSuspend:showAlert(lang("translate_3214"))
return
end
if b=="try again"then
g.alertSuspend:showAlert(lang("translate_3211"))
return
end
if b=="no team"then
g.alertSuspend:showAlert(lang("translate_3215"))
return
end
if b=="enrolled"then
g.alertSuspend:showAlert(lang("translate_3216"))
return
end
if b=="ok"then
local d=a:getInfo()
d.isReady=false
d.squadInfo[d.posId].isReady=false
a:setInfo(d)
if c then
c(d.posId)
end
end
end,{b})
end
function csKick(a,b,c,d,e,f,h)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_KICK,function(b)
if b=="wrong stage"then
g.alertSuspend:showAlert(lang("translate_3217"))
return
end
if b=="try again"then
g.alertSuspend:showAlert(lang("translate_3211"))
return
end
if b=="not in team"then
g.alertSuspend:showAlert(lang("translate_3218"))
return
end
if b=="already enrolled"then
g.alertSuspend:showAlert(lang("translate_3219"))
return
end
if b=="ok"then
local c=a:getInfo()
c.squadInfo[e]={}
a:setInfo(c)
sendNotification(g.firstRideConst.FIRST_RIDE_CHANGE_SQUAD_KICK,{name=f})
if h then
h(b)
end
end
end,{b,c,d})
end
function csAcceptInvite(a,b,c,d)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_ACCEPT_INVITE,function(a)
if a=="wrong stage"then
g.alertSuspend:showAlert(lang("translate_3220"))
return
end
if a=="try again"then
g.alertSuspend:showAlert(lang("translate_3211"))
return
end
if a=="expired"then
g.alertSuspend:showAlert(lang("translate_3221"))
return
end
if a=="full"then
g.alertSuspend:showAlert(lang("translate_3222"))
return
end
if a=="target enrolled"then
g.alertSuspend:showAlert(lang("translate_3223"))
return
end
if a=="self enrolled"then
g.alertSuspend:showAlert(lang("translate_3224"))
return
end
if a=="ready"then
g.alertSuspend:showAlert(lang("translate_3308"))
return
end
if a=="leader"then
g.alertSuspend:showAlert(lang("translate_3309"))
return
end
if a=="ok"then
if d then
d(b)
end
end
end,{b,c})
end
function csAutoEnroll(a,b,c,d)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_AUTO_ENROLL,function(b)
if b=="wrong stage"then
g.alertSuspend:showAlert(lang("translate_3225"))
return
end
if b=="try again"then
g.alertSuspend:showAlert(lang("translate_3211"))
return
end
if b=="enrolled"then
g.alertSuspend:showAlert(lang("translate_3226"))
return
end
if b=="not leader"then
g.alertSuspend:showAlert(lang("translate_3227"))
return
end
if b=="ok"then
local e=a:getInfo()
e.isAutoEnroll=c
a:setInfo(e)
if d then
d(b)
end
end
end,{b,c})
end
function getServerInfo(a,b)
g.network:sendMsg("seperateTeam.getServerInfo",function(a)
if b then
b(a)
end
end,{3})
end
function csSearchByUname(a,b,c,d)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_SEARCH_BY_UNAME,function(a,b)
if a=="search self"then
g.alertSuspend:showAlert(lang("translate_3228"))
return
end
if not next(a)then
g.alertSuspend:showAlert(lang("translate_3229"))
return
end
if d then
d(a)
end
end,{b,c})
end
function csSearchFriend(a,b)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_SEARCH_FRIEND,function(a,c)
if b then
b(a)
end
end,{})
end
function csSearchGuildMember(a,b)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_SEARCH_GUILD_MEMBER,function(a,c)
if a=="no guild"then
g.alertSuspend:showAlert(lang("translate_3230"))
return
end
if b then
b(a)
end
end,{})
end
function refuseInvite(a,b,c)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_REFUSE_INVITE,function(d,e)
if d=="ok"then
local f=a:getInfo()
f.refuse_invitation=b
a:setInfo(f)
if c then
c(d)
end
end
end,{b})
end
function refuseAllInvitation(a,b)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_REFUSE_ALL_INVITATION,function(a,c)
if a=="ok"then
if b then
b(a)
end
end
end,{})
end
function csInvite(a,b,c,d)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_INVITE,function(a,b)
if a=="wrong stage"then
g.alertSuspend:showAlert(lang("translate_3231"))
return
end
if a=="no team"then
g.alertSuspend:showAlert(lang("translate_3232"))
return
end
if a=="ready"or a=="in"then
g.alertSuspend:showAlert(lang("translate_3310"))
return
end
if a=="refuse"or a=="invited"then
g.alertSuspend:showAlert(lang("translate_3311"))
return
end
if a=="not open"then
g.alertSuspend:showAlert(lang("translate_3312"))
return
end
if a=="invite self"then
g.alertSuspend:showAlert(lang("translate_3313"))
return
end
if a=="offline"then
g.alertSuspend:showAlert(lang("translate_3314"))
return
end
if a=="ok"then
g.alertSuspend:showAlert(lang("translate_3235"))
if d then
d(a)
end
end
end,{b,c})
end
function csPersonnalEnroll(a,b)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_PERSONAL_ENROLL,function(c,d)
if c=="wrong stage"then
g.alertSuspend:showAlert(lang("translate_3236"))
return
end
if c=="ok"then
local e=a:getInfo()
e.isEnrolled=true
a:setInfo(e)
sendNotification(g.firstRideConst.FIRST_RIDE_TIPS_MENU)
if b then
b(c)
end
end
end,{})
end
function csCreateSquad(a,b)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_CREATE_SQUAD,function(c,d)
if c=="wrong stage"then
g.alertSuspend:showAlert(lang("translate_3236"))
return
end
if c.squadId then
local e=a:getInfo()
e.squadId=c.squadId
e.posId=1
e.squadInfo=c.squadInfo
e.isEnrolled=false
e.isLeader=true
e.isAutoEnroll=false
a:setInfo(e)
if b then
b(c)
end
end
end,{})
end
function csLeave(a,b)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_LEAVE,function(c,d)
if c=="wrong stage"then
g.alertSuspend:showAlert(lang("translate_3236"))
return
end
if c=="try again"then
g.alertSuspend:showAlert(lang("translate_3237"))
return
end
if c=="not in team"then
g.alertSuspend:showAlert(lang("translate_3238"))
return
end
if c=="already enrolled"then
g.alertSuspend:showAlert(lang("translate_3239"))
return
end
if c=="ok"then
local e=a:getInfo()
e.squadId=0
e.posId=-1
e.isEnrolled=false
e.isLeader=false
local f={}
for h=1,5 do
table.insert(f,{})
end
e.squadInfo=f
e.isAutoEnroll=false
a:setInfo(e)
g.util.dump(a:getInfo(),"getInfogetInfogetInfogetInfo")
if b then
b(c)
end
end
end,{a:getInfo().squadId})
end
function csEnterRoom(a,b)
a.network:sendMsg(g.netConst.CS_FIRST_RIDE_ENTER_ROOM,function(a,c)
if b then
b(a)
end
end,{g.mainData.firstRideData.watch_room_id})
end
function csLeaveRoom(a,b)
a.network:sendMsg(g.netConst.CS_FIRST_RIDE_LEAVE_ROOM,function(a,c)
if b then
b(a)
end
end,{})
end
function csGetRoomInfo(a,b)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_GET_ROOM_INFO,function(a,c)
if b then
b(a)
end
end,{g.mainData.firstRideData.watch_room_id})
end
function csGetTaskRewardById(a,b,c)
local d=g.timeManager:getServerTime()
if(d-g.mainData.firstRideData.sub_cd_time)<2 then
g.alertSuspend:showAlert(lang("translate_3315"))
return
end
local e=g.mainData.firstRideData:getPeriodFirstRide()
if e.period~=g.firstRideConst.FIRST_RIDE_PERIOD_FIGHT and e.period~=g.firstRideConst.FIRST_RIDE_PERIOD_FINAL then
g.alertSuspend:showAlert(lang("translate_3316"))
return
end
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_RECEIVE_TASK_REWARD,function(a,d)
if a=="stage"then
g.alertSuspend:showAlert(lang("translate_3316"))
return
end
if a=="unfinish"then
g.alertSuspend:showAlert(lang("translate_3317"))
return
end
if a=="receive"then
g.alertSuspend:showAlert(lang("translate_3318"))
return
end
if a=="param"then
g.alertSuspend:showAlert(lang("translate_3319"))
return
end
if a.ret=="ok"then
g.alertSuspend:showAlert(lang("translate_3320"))
if a.buff then
g.mainData.firstRideData.buff_info=a.buff
end
g.mainData.firstRideData:setTaskStateInfoById(b,g.firstRideConst.FIRST_RIDE_TASK_RECEIVED)
if c then
c(a)
end
end
end,{b})
end
function csGetAllTaskReward(a,b)
local c=g.timeManager:getServerTime()
if(c-g.mainData.firstRideData.sub_cd_time)<2 then
g.alertSuspend:showAlert(lang("translate_3315"))
return
end
local d=g.mainData.firstRideData:getPeriodFirstRide()
if d.period~=g.firstRideConst.FIRST_RIDE_PERIOD_FIGHT and d.period~=g.firstRideConst.FIRST_RIDE_PERIOD_FINAL then
g.alertSuspend:showAlert(lang("translate_3316"))
return
end
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_RECEIVE_TASK_REWARD_ALL,function(a,c)
if a=="stage"then
g.alertSuspend:showAlert(lang("translate_3316"))
return
end
if a.ret=="ok"then
g.alertSuspend:showAlert(lang("translate_3321"))
g.mainData.firstRideData:getAllTaskReward()
if a.buff then
g.mainData.firstRideData.buff_info=a.buff
end
if b then
b(a)
end
end
end,{})
end
function getCurRank(a,b)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_GETRANKLIST,function(a,c)
if b then
b(a)
end
end,{})
end
function getAllRank(a,b)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_GETALLRANKLIST,function(a,c)
if b then
b(a)
end
end,{})
end
function getCityRank(a,b)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_GETCAMPRANKLIST,function(a,c)
local d={}
table.sort(a,function(a,b)
return a.resource>b.resource
end)
if b then
b(a)
end
end,{})
end
_B(_M,"getMyRank",36)
function getMyScore(a)return"---"end
function updateFightForce(a,b)
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_UPDATEBATTLEFMT,function(a,c)
if a=="stage"then
g.alertSuspend:showAlert(lang("translate_3322"))
elseif a=="out"then
g.alertSuspend:showAlert(lang("translate_3323"))
elseif a=="ok"then
g.alertSuspend:showAlert(lang("translate_3255"))
end
if b then
b(a)
end
end,{})
end
function getReportInfo(a,b)
local c=g.mainData.userdata.pid
local d=g.mainData.userdata.server_id
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_GETBATTLERECORDLIST,function(a,c)
if b then
b(a)
end
end,{d,c})
end
function getCountryInfoById(a,b)
b=b or 1
local c=g.mainData.firstRideData:getDbConfigData()
local d=c.national_id
local e=d[tonumber(b)]
return e
end
function onChatMessage(a,b)
local c=b.data
local d=c.message.channel
local e=a:t_manFullData(d)
if d==ChatConst.CHAT_TAB_CAMP then
table.insert(a.campData,c)
sendNotification(g.firstRideConst.NOTE_CHAT_RECEIVE_FIRST_RIDE_MSG,{["data"]=c,["delete"]=e})
elseif d==ChatConst.CHAT_TAB_WORLD then
table.insert(a.worldData,c)
sendNotification(g.firstRideConst.NOTE_CHAT_RECEIVE_FIRST_RIDE_MSG,{["data"]=c,["delete"]=e})
else
table.insert(a.privateData,c)
a.privateChatRp=true
end
sendNotification(g.firstRideConst.NOTE_FIRST_RIDE_MSG_CHANGE,{data=c,delete=e})
if g.mainData.userdata.server_id==c["user_info"].server_id and g.mainData.userdata.pid==c["user_info"].pid then return end
a.chatRp=true
sendNotification(g.firstRideConst.NOTE_FIRST_RIDE_MSG_CHANGE_RP)
end
function getCampLastMsgs(a,b)
local c=g.mainData.firstRideData:getCurPeriod()
if c<g.firstRideConst.ROUND_ENUM.first_ride_period_fight then
b()
return
end
local d=function(c,d)
a.campData=c
b(c)
end
g.network:sendMsg(
g.netConst.CS_FIRST_RIDE_GETCAMPLASTMSGS,
d,
{}
)
end
function getWorldLastMsgs(a,b)
local c=function(c,d)
a.worldData=c
b(c)
end
local d=a:getInfo().squadId
g.network:sendMsg(
g.netConst.CS_FIRST_RIDE_GETSQUADLASTMSGS,
c,
{d}
)
end
function sendCampMessage(a,b,c,d,e)
if a.canSend~=true then
g.alertSuspend:showAlert(lang("chat_30"))
return
end
local f=function(b,c)
if b["error_code"]==10000 then
a:restartTimer()
if e then e(b)end
elseif b["error_code"]==11111 then
ptint(b["ban_end_time"])
elseif b["error_code"]==10003 then
g.alertSuspend:showAlert(lang(lang("translate_3324")))
end
end
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_SENDCAMPMESSAGE,f,{c,d})
end
function sendWorldMessage(a,b,c,d,e)
if a.canSend~=true then
g.alertSuspend:showAlert(lang("chat_30"))
return
end
local f=function(b,c)
if b["error_code"]==10000 then
a:restartTimer()
if e then e(b)end
elseif b["error_code"]==11111 then
ptint(b["ban_end_time"])
end
end
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_SENDSQUADMESSAGE,f,{a:getInfo().squadId,c,d})
end
function sendPersonMessage(a,b,c,d,e,f,h,i)
if a.canSend~=true then
g.alertSuspend:showAlert(lang("chat_30"))
return
end
local j=false
local k=function(e,g)
a:onSendPersonMessage(e,g,b,c,d,f,h)
i(e)
end
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_SENDPERSONMESSAGE,k,{b,c,e})
end
function onSendPersonMessage(a,b,c,d,e,f,h,i)
if b.error_code==ChatConst.CHAT_ERRCODE_SUCC then
a:restartTimer()
local j=""
if d then
j=string.format(".S%s",d%10000)
end
local k={}
local l={}
local m={}
local n=g.mainData.userdata
m.type=f
m.message=b.message
m.channel=ChatConst.CHAT_TAB_PRIVATE
l.uid=n.uid
l.uname=n.uname
l.channel=ChatConst.CHAT_TAB_PRIVATE
l.utid=n.utid
l.time=g.timeManager:getServerTime()
l.vip=n.vip
l.toName=h..j
l.quality=g.mainData.herosData:getMajorHeroInfo():getQuality()
l.toQuality=i
l.dress_id=n.dress_id
l.avatar_id=n.avatar_id
l.server_id=n.server_id
l.pid=n.pid
l.title_id=g.mainData.playerTitleData:getMyTitle()
k.message=m
k.user_info=l
local o=a:t_manFullData(ChatConst.CHAT_TAB_PRIVATE)
table.insert(a.privateData,k)
sendNotification(g.firstRideConst.NOTE_FIRST_RIDE_MSG_CHANGE,{["data"]=k,["delete"]=o})
elseif b.error_code==ChatConst.CHAT_ERRCODE_BAN then
g.alertSuspend:showAlert(lang("chat_21"))
a:startBan(b.ban_end_time)
elseif b.error_code==ChatConst.CHAT_ERRCODE_OFFLINE then
g.alertSuspend:showAlert(lang("chat_22"))
elseif b.error_code==ChatConst.CHAT_ERRCODE_BLACKNAME then
g.alertSuspend:showAlert(lang("chat_23"))
elseif b.error_code==ChatConst.CHAT_ERRCODE_ILLEGAL then
g.alertSuspend:showAlert(lang("chat_24"))
elseif b.error_code==ChatConst.CHAT_ERRCODE_NONAME then
g.alertSuspend:showAlert(lang("chat_25"))
end
end
_B(_M,"chatMessage",3751,"restartTimer",4328,"getFormationInfo",4968,"onGetOtherPositionInfo",5247)
function userAttack(a,b,c,d,e)
local f=function(a,b)
local c={}
c["fightReport"]=a
local f=g.mainData.herosData:getMajorHeroInfo()
c["myInfo"]={name=g.mainData.userdata.uname,
fc=g.mainData.userdata.fc,
htid=g.mainData.userdata.utid,
quality=f:getQuality()
}
c["oppoInfo"]={name=d["uname"],
fc=d["fight_force"],
htid=d["utid"],
quality=d["quality"]
}
g.battleManager:creatFight(g.fightConst.COPY_FRIEND,c)
e(a)end
g.network:sendMsg("unify.userAttack",f,{b,c})
end
_B(_M,"chatLimit",102)
function t_manFullData(a,b)
local c=0
if b==ChatConst.CHAT_TAB_CAMP then
if#a.campData>=50 then
c=1
table.remove(a.campData,1)
end
elseif b==ChatConst.CHAT_TAB_WORLD then
if#a.worldData>=50 then
c=1
table.remove(a.worldData,1)
end
elseif b==ChatConst.CHAT_TAB_PRIVATE then
if#a.privateData>=50 then
c=1
table.remove(a.privateData,1)
end
end
return c
end
_B(_M,"t_toMultiTxtTable",8279)
function playFirstRideFight(a,b)
local c=function(b,c)
if b==""then
g.alertSuspend:showAlert(lang("legion_map_14"))
else
BarrageProxy:showBarrageLayer(false)
FightProxy:decodeFightReport(b)
FightProxy:setFightOperateType({1})
FightProxy:setFightBaseData({
bgPic=g.databaseManager.arenaConfigReader:getRowById(1).arena_pic,
isJump=true,
isforceTimeScale1=true
})
local d={}
d.battleRecord=b
d.isWin=c.isWin
d.endCallBack=function(...)
a:fightEndProcess(b,d)
end
g.battleManager:creatFight(g.fightConst.FIRST_RIDE_FIGHT,d)
end
end
g.network:sendMsg(g.netConst.CS_FIRST_RIDE_GETBATTLERECORD,function(a)c(a,b)end,{b.fightReportId})
end
function fightEndProcess(a,b,c,d)
local e=FightProxy:getUserInfo()
if e then
local f=e["1"]
local h=e["2"]
local i=CopyAccountDto:new()
i.type=CopyAccountDto.TYPE_FIRST_RIDE_COPY
i.myInfo={name=f.uname,fc=f.fight_force,quality=f.fight_force}
i.friendInfo={name=h.uname,fc=h.fight_force,quality=h.fight_force}
i.fightReport=b
i.isHideReplay=true
if c.isWin then
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=i})
else
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=i})
end
else
g.moduleManager.backScene()
end
end end)
_R("game/modules/firstRide/cell/FirstRideAllbrowsingBuyRecordCell",function(...) module(...,_SU"BaseListViewCell",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",2411)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_first_ride_guwu_reportcell")
a:addChild(a._panel)
a._label_time=a._panel:getUIByName("Label_time")
a._label_des=a._panel:getUIByName("Label_des")
end
function setData(a,b,c)
if not b then
return
end
a.data=b
local d=g.timeUtil:getDateByTime(a.data.time)
a._label_time:setText(string.format("%04d-%02d-%02d %02d:%02d:%02d",d.year,d.month,d.day,d.hour,d.min,d.sec))
local e=g.mainData.firstRideData:getDbConfigData().national_id
local f=g.mainData.firstRideData:getPlatformByServerId(a.data.server_id)
local h=string.format("%s.s%s.%s",a.data.uname,a.data.server_id%10000,f=="9004"and lang("translate_3172")or lang("translate_3173"))
local i=e[tonumber(a.data.country_id)][2]
local j=""
local k=g.mainData.firstRideData:getPeriodFirstRide()
if k.period==g.firstRideConst.FIRST_RIDE_PERIOD_FIGHT then
j=lang("translate_3174")
elseif k.period==g.firstRideConst.FIRST_RIDE_PERIOD_FINAL then
j=lang("translate_1475")
end
if a.data._type=="attack"then
local l=a.proxy:getBuffAddToPercent(a.data.my,a.data._type,a.data.time).."%"
a._label_des:setText(string.format(lang("translate_3175"),h,j,j,i,l))
end
if a.data._type=="attack_self"then
local m=a.proxy:getBuffAddToPercent(a.data.my,a.data._type,a.data.time,a.data.pid,a.data.server_id).."%"
a._label_des:setText(string.format(lang("translate_3176"),h,j,j,h,m))
end
end
_B(_M,"dispose",2941) end)
_R("game/modules/firstRide/cell/FirstRideAllbrowsingCell",function(...) module(...,_SU"BaseUI",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
_B(_M,"ctor",2197)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_first_ride_guwu_cell1")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._Label_buff_title=a._panel:getUIByName("Label_buff_title")
a._Label_buffnum1=a._panel:getUIByName("Label_buffnum1")
a._Label_buffnum2=a._panel:getUIByName("Label_buffnum2")
a._Label_num=a._panel:getUIByName("Label_num")
a._Label_num_now=a._panel:getUIByName("Label_num_now")
a._Label_num_enemy=a._panel:getUIByName("Label_num_enemy")
a._Label_guwu_buy=a._panel:getUIByName("Label_guwuBuy")
a._Label_gold_num=a._panel:getUIByName("Label_gold_num")
a._Button_spirit=a._panel:getUIByName("Button_spirit")
local b=g.mainData.firstRideData:getDbConfigData()
a._Label_gold_num:setText(b.gift_value[1])
a:refreshUI()
end
_B(_M,"refreshUI",3989)
function setTitle(a)
local b=g.mainData.firstRideData:getPeriodFirstRide()
local c=nil
if b.period==g.firstRideConst.FIRST_RIDE_PERIOD_FIGHT then
c=lang("translate_3174")
elseif b.period==g.firstRideConst.FIRST_RIDE_PERIOD_FINAL then
c=lang("translate_1475")
end
a._Label_buff_title:setText(string.format(lang("translate_3275"),c))
end
function setDes(a)
local b=g.mainData.firstRideData:getDbConfigData()
a._Label_num:setText(string.format(lang("translate_3058"),b.giftid1[1][1]/100 .."%"))
a._Label_num_now:setText(string.format(lang("translate_3058"),a.proxy:getFirstAllBuffAddToPercent().."%"))
a._Label_num_enemy:setText(string.format(lang("translate_3059"),b.giftid1[1][2]/100 .."%"))
end
function setBuyTimes(a)
local b=g.mainData.firstRideData:getDbConfigData()
local c=a.proxy:getBuyNumTab()["1"]
local d=b.buy_giftid1_num
a._Label_guwu_buy:setText(string.format(lang("translate_2972"),c,d))
end
_B(_M,"addNoter",3479,"removeNoter",2822,"setData",1614)
function purchaseCallF(a)
local b=g.mainData.firstRideData:getBattleReadyTime()
if b<=0 then
g.alertSuspend:showAlert(lang("translate_3177"))
return
end
local c=g.mainData.firstRideData:getDbConfigData()
local d=a.proxy:getBuyNumTab()["1"]
local e=c.buy_giftid1_num
if d>=e then
g.alertSuspend:showAlert(lang("translate_2974"))
return
end
local f=c.gift_value[1]
local h=g.mainData.firstRideData:getPeriodFirstRide()
local i=nil
if h.period==g.firstRideConst.FIRST_RIDE_PERIOD_FIGHT then
i="functionKey_first_ride_guwu_fight_1"
elseif h.period==g.firstRideConst.FIRST_RIDE_PERIOD_FINAL then
i="functionKey_first_ride_guwu_final_1"
end
g.alertManager:showAlerTips(i,string.format(lang("translate_3060"),f),function()
if g.mainData.userdata:getAllGold()>=f then
a.proxy:buyBuff(1,f)
else
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("world_team_23"),tip2=lang("shen_4")})
end
end,function()end,lang("friend_20"),false)
end
_B(_M,"createTabEvent",2642,"createTabSound",1973,"createInstance",239,"dispose",994) end)
_R("game/modules/firstRide/cell/FirstRideAllbrowsingCell2",function(...) module(...,_SU"BaseUI",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
_B(_M,"ctor",2197)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_first_ride_guwu_cell2")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._Label_buff_title=a._panel:getUIByName("Label_buff_title")
a._Label_buffnum1=a._panel:getUIByName("Label_buffnum1")
a._Label_buffnum2=a._panel:getUIByName("Label_buffnum2")
a._Label_num=a._panel:getUIByName("Label_num")
a._Label_num_now=a._panel:getUIByName("Label_num_now")
a._Label_num_enemy=a._panel:getUIByName("Label_num_enemy")
a._Label_guwu_buy=a._panel:getUIByName("Label_guwuBuy")
a._Label_gold_num=a._panel:getUIByName("Label_gold_num")
a._Button_spirit=a._panel:getUIByName("Button_spirit")
local b=g.mainData.firstRideData:getDbConfigData()
a._Label_gold_num:setText(b.gift_value[2])
a:refreshUI()
end
_B(_M,"refreshUI",3989)
function setTitle(a)
local b=g.mainData.firstRideData:getPeriodFirstRide()
local c=nil
if b.period==g.firstRideConst.FIRST_RIDE_PERIOD_FIGHT then
c=lang("translate_3174")
elseif b.period==g.firstRideConst.FIRST_RIDE_PERIOD_FINAL then
c=lang("translate_1475")
end
a._Label_buff_title:setText(string.format(lang("translate_3333"),c))
end
function setDes(a)
local b=g.mainData.firstRideData:getDbConfigData()
a._Label_num:setText(string.format(lang("translate_3058"),b.giftid2[1][1]/100 .."%"))
a._Label_num_now:setText(string.format(lang("translate_3058"),a.proxy:getSecondAllBuffAddToPercent().."%"))
a._Label_num_enemy:setText(string.format(lang("translate_3059"),b.giftid2[1][2]/100 .."%"))
end
function setBuyTimes(a)
local b=g.mainData.firstRideData:getDbConfigData()
local c=a.proxy:getBuyNumTab()["2"]
local d=b.buy_giftid2_num
a._Label_guwu_buy:setText(string.format(lang("translate_2972"),c,d))
end
_B(_M,"addNoter",3479,"removeNoter",2822,"setData",1614)
function purchaseCallF(a)
local b=g.mainData.firstRideData:getBattleReadyTime()
if b<=0 then
g.alertSuspend:showAlert(lang("translate_3177"))
return
end
local c=g.mainData.firstRideData:getDbConfigData()
local d=a.proxy:getBuyNumTab()["2"]
local e=c.buy_giftid2_num
if d>=e then
g.alertSuspend:showAlert(lang("translate_2974"))
return
end
local f=c.gift_value[2]
local h=g.mainData.firstRideData:getPeriodFirstRide()
local i=nil
if h.period==g.firstRideConst.FIRST_RIDE_PERIOD_FIGHT then
i="functionKey_first_ride_guwu_fight_2"
elseif h.period==g.firstRideConst.FIRST_RIDE_PERIOD_FINAL then
i="functionKey_first_ride_guwu_final_2"
end
g.alertManager:showAlerTips(i,string.format(lang("translate_3060"),f),function()
if g.mainData.userdata:getAllGold()>=f then
a.proxy:buyBuff(2,f)
else
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("world_team_23"),tip2=lang("shen_4")})
end
end,function()end,lang("friend_20"),false)
end
_B(_M,"createTabEvent",2642,"createTabSound",1973,"createInstance",239,"dispose",994) end)
_R("game/modules/firstRide/cell/FirstRideCampRankCell",function(...) module(...,_SU"BaseListViewCell",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
ListItem=_RM"activity.actTreasureBowl.TreasureBowlRewardItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",1757,"_initProxy",715)
function _initLayout(a)
a._panel=g.baseJsonUI:new("UI_first_ride_ranklist_citycell")
a:addChild(a._panel)
a._image_ranking=a._panel:getUIByName("Image_ranking")
a._label_ranknum=a._panel:getUIByName("Label_rank_number")
a._label_name=a._panel:getUIByName("Label_name")
a._label_jifen_num=a._panel:getUIByName("Label_jifen_num")
a._panel_fightnum=a._panel:getUIByName("Panel_fightnum")
a._pl_headicon1=a._panel:getUIByName("Panel_headicon1")
a._pl_headicon2=a._panel:getUIByName("Panel_headicon2")
a._label_jifen_des=a._panel:getUIByName("Label_jifen_des")
end
_B(_M,"createInstance",239)
function setData(a,b,c)
if not b then return end
a.data=b
local d=b.country_id
local e=g.mainData.firstRideData:getDbConfigData()
local f=e.national_id
a.rankIconArray={"public_icon_rank1","public_icon_rank2","public_icon_rank3"}
a._image_ranking:loadTexture(a:getRankIconPath(a.rankIconArray[c]))
local h=g.mainData.firstRideData:getCurPeriod()
local i=h<=g.firstRideConst.ROUND_ENUM.first_ride_period_fight
local j=(i and{lang("ui_556")}or{lang("decompose_tip_res")})[1]
a._label_jifen_des:setText(j)
a:closeIcon()
local k=""
if i then
local l,m=g.resPathConst.UiSource,f[d[1]][3]
a.icon1=a:createIcon(a._pl_headicon1,l,m)
k=f[d[1]][2]
else
local n,o=g.resPathConst.UiSource,f[d[1]][3]
local p,q=g.resPathConst.UiSource,f[d[2]][3]
a.icon1=a:createIcon(a._pl_headicon1,n,o)
a.icon2=a:createIcon(a._pl_headicon2,p,q)
k=string.format("%s&%s",f[d[1]][2],f[d[2]][2])
end
a._label_name:setText(k)
a._label_jifen_num:setText(b.resource)
a.fc_text=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.fc_text:setText(tonumber(b.fight_force))
a._panel_fightnum:addChild(a.fc_text)
end
_B(_M,"getRankIconPath",2044)
function createIcon(a,b,c,d)
local e=string.format("%sfirst_ride/firstride_%s.png",c,d)
local f=ImageView:create()
f:setAnchorPoint(CCPoint(0.5,0.5));
f:loadTexture(e)
b:addChild(f)
return f
end
function closeIcon(a)
if a.icon1 then
a.icon1:removeFromParentAndCleanup(true)
end
a.icon1=nil
if a.icon2 then
a.icon2:removeFromParentAndCleanup(true)
end
a.icon2=nil
end
function dispose(a)a:closeIcon()super.dispose(a)end end)
_R("game/modules/firstRide/cell/FirstRideCampRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
ListItem=_RM"activity.actTreasureBowl.TreasureBowlRewardItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",1757,"_initProxy",715)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_rankrewardcell")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a:initListView()
end
_B(_M,"createInstance",239)
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_rewards,ListItem,100,5,1,100,0)
end
function setData(a,b,c)
if not b then return end
a.data=b
a._listViewAdapter:resetData(a.data.reward)
if b.rank[1]==b.rank[2]then
a.Label_rank:setText(string.format(lang("armRecuit_5"),b.rank[2]))
else
a.Label_rank:setText(string.format(lang("armRecuit_6"),b.rank[1],b.rank[2]))
end
end
_B(_M,"dispose",2941) end)
_R("game/modules/firstRide/cell/FirstRideEncourageCell",function(...) module(...,_SU"BaseListViewCell",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
function ctor(a)
super.ctor(a)
a.proxy=FirstRideProxy:ins()
a._heroIcon=nil
a:_addNote()
a:initLayout()
end
function _addNote(a)
if not hasNotification(g.firstRideConst.FIRST_RIDE_ENCOURAGE_COUNTRY_CHANGE,a)then
regNotification(g.firstRideConst.FIRST_RIDE_ENCOURAGE_COUNTRY_CHANGE,a.resultState,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_ENCOURAGE_PERSON_CHANGE,a)then
regNotification(g.firstRideConst.FIRST_RIDE_ENCOURAGE_PERSON_CHANGE,a.resultState,a)
end
end
function _removeNote(a)
if hasNotification(g.firstRideConst.FIRST_RIDE_ENCOURAGE_COUNTRY_CHANGE,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_ENCOURAGE_COUNTRY_CHANGE,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_ENCOURAGE_PERSON_CHANGE,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_ENCOURAGE_PERSON_CHANGE,a)
end
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_zhuwei_cell")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Panel_country=a.panel:getUIByName("Panel_messege2")
a.Image_contry1=a.panel:getUIByName("Image_contry1")
a.Image_contry2=a.panel:getUIByName("Image_contry2")
a.Panel_person=a.panel:getUIByName("Panel_messege1")
a.Image_group=a.panel:getUIByName("Image_group")
a.Image_channel=a.panel:getUIByName("Image_channel")
a.Label_name=a.panel:getUIByName("Label_name")
a.Image_ranking=a.panel:getUIByName("Image_ranking")
a.Image_lvBg=a.panel:getUIByName("Image_lvBg")
a.Label_ranking=a.panel:getUIByName("Label_ranking")
a._heroIcon=BaseHeroIcon:new()
a.Image_group:addChild(a._heroIcon)
a.Label_num=a.panel:getUIByName("Label_num")
a.Image_result=a.panel:getUIByName("Image_result")
a.Button_zhuwei=a.panel:getUIByName("Button_zhuwei")
end
function setData(a,b,c)
if not b then
return
end
g.util.dump(b,"setDatasetDatasetDatasetDatasetData")
a._data=b
a._type=b.type
a._index=c
a.Label_ranking:setText(a._index)
if a._index<=3 then
a.Label_ranking:setVisible(false)
a.Image_ranking:setVisible(true)
a.Image_lvBg:setVisible(false)
a.Image_ranking:loadTexture(string.format("%spublic_icon_rank%s.png",g.resPathConst.PublicSourceIcon,a._index))
else
a.Label_ranking:setVisible(true)
a.Image_ranking:setVisible(false)
a.Image_lvBg:setVisible(true)
end
local d=g.mainData.firstRideData:getDbConfigData()
local e=d.national_id
local f=a.proxy:getInfo().cheerInfo.country
local h=a.proxy:getInfo().cheerInfo.person
if a._type==g.firstRideConst.FIRST_RIDE_ENCOURAGE_TYPE_TAB.COUNTRY then
a.Panel_country:setVisible(true)
a.Panel_person:setVisible(false)
a.Image_contry1:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_group_%s.png",e[a._data.country[1]][3]))
a.Image_contry2:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_group_%s.png",e[a._data.country[2]][3]))
a.Label_num:setText(a._data.score)
if f and a._data.country[1]==f[1]and a._data.country[2]==f[2]then
a.Image_result:setVisible(true)
a.Button_zhuwei:setVisible(false)
else
a.Image_result:setVisible(false)
a.Button_zhuwei:setVisible(true)
end
elseif a._type==g.firstRideConst.FIRST_RIDE_ENCOURAGE_TYPE_TAB.PERSON then
a.Panel_country:setVisible(false)
a.Panel_person:setVisible(true)
local i=e[a._data.countryId][3]
local j=a.proxy:getPlatformByServerId(a._data.serverId)
local k,l,m=g.util:getPlatformNameByID_2(a._data.serverId)
a.Image_channel:loadTexture(l)
a.Label_name:setText(string.format("%s.s%s",a._data.name,a._data.serverId%10000))
a.Label_num:setText(a._data.fight_force)
a._heroIcon:setHtid(a._data.utid,100,a:_getHeadPicByHtid(a._data.utid,nil,a._data.dress_id))
if h and a._data.pid==h.pid and a._data.serverId==h.serverId then
a.Image_result:setVisible(true)
a.Button_zhuwei:setVisible(false)
else
a.Image_result:setVisible(false)
a.Button_zhuwei:setVisible(true)
end
elseif a._type==g.firstRideConst.FIRST_RIDE_ENCOURAGE_TYPE_TAB.MY then
g.util.dump(a._data,"FIRST_RIDE_ENCOURAGE_TYPE_TABFIRST_RIDE_ENCOURAGE_TYPE_TAB")
if a._data.data.country then
a.Panel_country:setVisible(true)
a.Panel_person:setVisible(false)
a.Image_contry1:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_group_%s.png",e[a._data.data.country[1]][3]))
a.Image_contry2:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_group_%s.png",e[a._data.data.country[2]][3]))
a.Label_num:setText(string.format(lang("translate_3276"),a._data.data.score))
elseif a._data.data.person then
local n=a._data.data.person
a.Panel_country:setVisible(false)
a.Panel_person:setVisible(true)
local o=e[n.countryId][3]
local p=a.proxy:getPlatformByServerId(n.serverId)
local q,r,s=g.util:getPlatformNameByID_2(n.serverId)
a.Image_channel:loadTexture(r)
a.Label_name:setText(string.format("%s.s%s",n.name,n.serverId%10000))
a.Label_num:setText(string.format(lang("translate_2762"),n.fight_force))
a._heroIcon:setHtid(n.utid,100,a:_getHeadPicByHtid(n.utid,nil,n.dress_id))
end
a.Image_result:setVisible(true)
a.Button_zhuwei:setVisible(false)
end
end
_B(_M,"_getHeadPicByHtid",7180)
function _btnEncourageHandler(a)
if a._type==g.firstRideConst.FIRST_RIDE_ENCOURAGE_TYPE_TAB.COUNTRY then
local b=a.proxy:getInfo()
if b.cheerInfo.country and next(b.cheerInfo.country)then
g.alertSuspend:showAlert(lang("translate_3277"))
return
end
g.alertManager:showAlert(lang("translate_3278"),function(...)
a.proxy:csEncourageCountry(a._data,function(b)
a.Image_result:setVisible(true)
a.Button_zhuwei:setVisible(false)
end)
end,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),false)
elseif a._type==g.firstRideConst.FIRST_RIDE_ENCOURAGE_TYPE_TAB.PERSON then
local c=a.proxy:getInfo()
if c.cheerInfo.person and next(c.cheerInfo.person)then
g.alertSuspend:showAlert(lang("translate_3277"))
return
end
g.alertManager:showAlert(lang("translate_3278"),function(...)
a.proxy:csEncouragePerson(a._data,function(b)
a.Image_result:setVisible(true)
a.Button_zhuwei:setVisible(false)
end)
end,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),false)
end
end
function resultState(a)a.Image_result:setVisible(false)a.Button_zhuwei:setVisible(true)end
function _creatEventTb(a)
local b={}
b.Button_zhuwei=function()a:_btnEncourageHandler()end
return b
end
_B(_M,"_creatEventSoundTb",1824,"dispose",972) end)
_R("game/modules/firstRide/cell/FirstRideGetRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
FirstRideTaskIcon=_RM"firstRide.compnent.FirstRideTaskIcon"
FirstRideTaskCompnentExt=_RM"firstRide.compnent.FirstRideTaskCompnentExt"
_B(_M,"ctor",3684,"_addNote",2,"_removeNote",2)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_rewardbg_cell")
a:addChild(a.panel)
a.ListView_item=a.panel:getUIByName("ListView_item")
end
function setData(a,b,c)
if not b then
return
end
a._data=b
a._index=c
a:showReward()
end
function showReward(a)
a:removeItem()
if a._data.task_reward_score then
local b=FirstRideTaskCompnentExt:new()
b:setData("score",a._data.task_reward_score,a._data)
a.ListView_item:pushBackCustomItem(b)
end
for c,d in ipairs(a._data.task_reward_buff)do
local e=FirstRideTaskCompnentExt:new()
e:setData("buff",d,a._data)
a.ListView_item:pushBackCustomItem(e)
end
for f,h in ipairs(a._data.task_reward_item)do
local i=g.priceIconFactory:createIconByTable(h,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
a.ListView_item:pushBackCustomItem(i)
end
end
_B(_M,"removeItem",1295,"_creatEventTb",533,"_creatEventSoundTb",533,"dispose",972) end)
_R("game/modules/firstRide/cell/FirstRideInviteCell",function(...) module(...,_SU"BaseListViewCell",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
_B(_M,"ctor",2411)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_invite_item")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_level=a.panel:getUIByName("Label_level")
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_combat=a.panel:getUIByName("Label_ZhanDouLiNum")
a.Panel_icon=a.panel:getUIByName("Panel_icon")
a._heroIcon=BaseHeroIcon:new()
a.Panel_icon:addChild(a._heroIcon)
a.Button_invite=a.panel:getUIByName("Button_invite")
end
function setData(a,b,c)
if not b then
return
end
a._data=b
a._index=c
a.Label_name:setText(a._data.uname)
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._data.quality)))
a.Label_level:setText(a._data.level)
a.Label_combat:setText(a._data.fight_force)
a._heroIcon:setHtid(a._data.utid,100,a:_getHeadPicByHtid(a._data.utid,nil,a._data.dress_id))
if a._data.status and a._data.canInvite then
g.util:shader(a.Button_invite,0,true)
else
g.util:shader(a.Button_invite,1,true)
end
end
_B(_M,"_getHeadPicByHtid",7180)
function _btnInviteHandler(a)
a.proxy:csInvite(a._data.server_id,a._data.pid,function(...)
sendNotification(g.firstRideConst.FIRST_RIDE_REFRESH_INVITE)
end)
end
_B(_M,"_creatEventTb",2447)
function _creatEventSoundTb(a)
local b={}
b.Button_invite=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"dispose",224) end)
_R("game/modules/firstRide/cell/FirstRideInviteListCell",function(...) module(...,_SU"BaseListViewCell",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
_B(_M,"ctor",2411)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_information_item")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_time=a.panel:getUIByName("Label_time")
a.Label_name=a.panel:getUIByName("Label_name")
a.Button_go=a.panel:getUIByName("Button_go")
end
function setData(a,b,c)
if not b then
return
end
a._data=b
a._index=c
a.Label_name:setText(string.format(lang("translate_3280"),a._data.inviterUname,a._data.serverId%10000,a._data.fightForce))
local d=g.timeUtil:getDateByTime(a._data.time)
a.Label_time:setText(string.format("%04d-%02d-%02d %02d:%02d:%02d",d.year,d.month,d.day,d.hour,d.min,d.sec))
end
function acceptInvite(a)
local b=g.mainData.firstRideData:getPeriodFirstRide()
if b.period~=g.firstRideConst.FIRST_RIDE_PERIOD_SIGN then
g.alertSuspend:showAlert(lang("translate_3179"))
return
end
a.proxy:csAcceptInvite(a._data.squadId,a._data.inviteId,function(...)
sendNotification(g.firstRideConst.FIRST_RIDE_ACCEPT_INVITE,a._data.squadId)
end)
end
function _creatEventTb(a)
local b={}
b.Button_go=function()a:acceptInvite()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_go=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"dispose",224) end)
_R("game/modules/firstRide/cell/FirstRidePersonRankCell",function(...) module(...,_SU"BaseListViewCell",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
_B(_M,"ctor",1757,"_initProxy",715)
function _initLayout(a)
a._panel=g.baseJsonUI:new("UI_first_ride_ranklistcell")
a:addChild(a._panel)
a._label_ranknum=a._panel:getUIByName("Label_ranknum")
a._label_player_name=a._panel:getUIByName("Label_player_name")
a._label_cityname=a._panel:getUIByName("Label_cityname")
a._label_skill=a._panel:getUIByName("Label_skill")
a._label_score=a._panel:getUIByName("Label_score")
end
_B(_M,"createInstance",239)
function setData(a,b,c)
if not b then return end
a.data=b
local d=b.country_id or 1
local e=g.mainData.firstRideData:getDbConfigData()
local f=e.national_id
local h=g.mainData.firstRideData:getPlatformByServerId(a.data.server_id)
a._label_ranknum:setText(c)
a._label_player_name:setText(string.format("%s.s%s.%s",b.uname,b.server_id%10000,h=="9004"and"IOS"or lang("translate_3173")))
a._label_cityname:setText(f[d][2])
a._label_skill:setText(b.kill_num)
a._label_score:setText(b.score)
end
_B(_M,"dispose",224) end)
_R("game/modules/firstRide/cell/FirstRideReportCell",function(...) module(...,_SU"BaseListViewCell",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
_B(_M,"ctor",1757,"_initProxy",715)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_zhanbaocell")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createInstance",239)
function setData(a,b,c)
if not b then return end
a.data=b
a:refreshCell()
end
function refreshCell(a)
local b=g.mainData.firstRideData:getCurPeriod()
if b and b<g.firstRideConst.ROUND_ENUM.first_ride_period_final then
a.Label_game_num:setText(lang("translate_3174"))
else
a.Label_game_num:setText(lang("translate_1475"))
end
a.Label_player_name:setText(a.data.rival_uname)
local c,d,e=g.util:getPlatformNameByID_2(a.data["rival_server_id"])
a.Image_channel_left:loadTexture(d)
local f=a._proxy:getCountryInfoById(a.data.rival_country_id)
a.Label_zhanli:setText(f[2])
a.Image_success:setVisible(a.data.win==1)
a.Image_fail:setVisible(a.data.win==0)
end
function record(a)
a._proxy:playFirstRideFight({fightReportId=a.data.record_id,isWin=a.data.win==1})
end
function createEventTable(a)
local b={}
b["Button_look_zhanbao"]=function()
a:record()
end
return b
end
_B(_M,"createTabSound",1956,"dispose",224) end)
_R("game/modules/firstRide/cell/FirstRideRoomListCell",function(...) module(...,_SU"BaseListViewCell",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
_B(_M,"ctor",2411)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_view_cell")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
for b=1,4 do
a["Image_tag"..b]=a.panel:getUIByName("Image_tag"..b)
a["Image_tag"..b]:setVisible(false)
end
a.Label_times=a.panel:getUIByName("Label_times")
a.Label_player1=a.panel:getUIByName("Label_player1")
a.Label_player2=a.panel:getUIByName("Label_player2")
a.Button_go_room=a.panel:getUIByName("Button_look_zhanbao")
end
function setData(a,b,c)
g.util.dump(b,"setDatasetDatasetDatasetDatasetData")
if not b then
return
end
a._data=b
a._index=c
a.Label_times:setText(string.format(lang("translate_3279"),a._index))
local d=g.mainData.firstRideData:getDbConfigData()
local e=d.national_id
local f=a.proxy:getPeriodFirstRide()
local h=""
for i,j in ipairs(a._data.left.country)do
h=h..e[j][2]
a["Image_tag"..i]:setVisible(true)
a["Image_tag"..i]:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_%s.png",e[j][3]))
end
a.Label_player1:setText(h)
local k=""
for l,m in ipairs(a._data.right.country)do
k=k..e[m][2]
if f.period==g.firstRideConst.FIRST_RIDE_PERIOD_FIGHT then
a["Image_tag"..(l+3)]:setVisible(true)
a["Image_tag"..(l+3)]:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_%s.png",e[m][3]))
else
a["Image_tag"..l]:setVisible(true)
a["Image_tag"..(l+2)]:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_%s.png",e[m][3]))
end
end
a.Label_player2:setText(k)
end
function goRoom(a)
g.mainData.firstRideData.watch_room_id=a._data.room_id
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.firstRideRoomListPanel)then
g.moduleManager.close(g.panelNameConst.firstRideRoomListPanel)
end
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.firstRideSignPanel)then
g.moduleManager.close(g.panelNameConst.firstRideSignPanel)
end
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.firstRideGroupPanel)then
g.moduleManager.close(g.panelNameConst.firstRideGroupPanel)
end
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.firstRideCheerPanel)then
g.moduleManager.close(g.panelNameConst.firstRideCheerPanel)
end
FirstRideProxy:ins():checkDataAvialable(function(...)
g.firstRideManager:openMainPanel("init")
end)
end
function _creatEventTb(a)
local b={}
b.Button_look_zhanbao=function()a:goRoom()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_look_zhanbao=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"dispose",224) end)
_R("game/modules/firstRide/cell/FirstRideServerChooseCell",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a,b,...)super.ctor(a)a:initPanel()end
_B(_M,"initPanel",6099)
function setData(a,b,c)
super.setData(a,b,c)
if not b then
return
end
a.data=b
if a.data._type==g.firstRideConst.FIRST_RIDE_SERVER_CHANNEL_TYPE_TAB.CHANNEL then
a.lb_serverName:setText(a.data.channel_name)
elseif a.data._type==g.firstRideConst.FIRST_RIDE_SERVER_CHANNEL_TYPE_TAB.SERVER then
a.lb_serverName:setText(a.data.server_info.name)
end
end
_B(_M,"createTabEvent",2639,"createTabSound",1970,"dispose",224)
function setSelected(a)
a.Button_server:setBright(false)
print("--------选中")
if a.data._type==g.firstRideConst.FIRST_RIDE_SERVER_CHANNEL_TYPE_TAB.CHANNEL then
sendNotification(g.firstRideConst.FIRST_RIDE_CHANNEL_CHOOSE,{channel_id=a.data.channel_id})
elseif a.data._type==g.firstRideConst.FIRST_RIDE_SERVER_CHANNEL_TYPE_TAB.SERVER then
sendNotification(g.firstRideConst.FIRST_RIDE_SERVER_CHOOSE,{data=a.data.server_info})
end
end
_B(_M,"cancelSelected",1058) end)
_R("game/modules/firstRide/cell/FirstRideTaskCell",function(...) module(...,_SU"BaseListViewCell",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
FirstRideTaskIcon=_RM"firstRide.compnent.FirstRideTaskIcon"
FirstRideTaskCompnent=_RM"firstRide.compnent.FirstRideTaskCompnent"
_B(_M,"ctor",3684,"_addNote",2,"_removeNote",2)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_task_cell")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Panel_position=a.panel:getUIByName("Panel_position")
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_progress=a.panel:getUIByName("Label_progress")
a.Image_gotten=a.panel:getUIByName("Image_gotten")
a.Button_get=a.panel:getUIByName("Button_get")
a.ListView_item=a.panel:getUIByName("ListView_item")
a.icon_task=FirstRideTaskIcon:new()
a.icon_task:setAnchorPoint(CCPoint(0,0))
a.Panel_position:addChild(a.icon_task)
end
function setData(a,b,c)
if not b then
return
end
a._data=b
a._index=c
a:refreshUI()
end
function refreshUI(a)
a:setTitle()
local b=g.mainData.firstRideData:getTaskNumById(a._data.id)
local c=a._data.num
b=math.min(b,c)
a.Label_progress:setText(string.format(lang("translate_2872"),g.util.dealNumToQianStr(b),g.util.dealNumToQianStr(c)))
a:btnState()
if a.icon_task then
a.icon_task:setItemInfo(a._data.icon)
end
a:showReward()
end
function setTitle(a)a.Label_name:setText(a._data.name)end
_B(_M,"addTimer",3804)
function onTimer(a)a:setTitle()end
_B(_M,"removeTimer",2579)
function btnState(a)
local b=g.mainData.firstRideData:getTaskStateById(a._data.id)
if b==0 then
a.Image_gotten:setVisible(true)
a.Button_get:setVisible(false)
elseif b==1 then
a.Button_get:setVisible(true)
a.Image_gotten:setVisible(false)
g.util:shader(a.Button_get,1)
a.Button_get:setTouchEnabled(false)
elseif b==2 then
a.Button_get:setVisible(true)
a.Image_gotten:setVisible(false)
g.util:shader(a.Button_get,0)
a.Button_get:setTouchEnabled(true)
end
end
function showReward(a)
a:removeItem()
if a._data.task_reward_score then
local b=FirstRideTaskCompnent:new()
b:setData("score",a._data.task_reward_score,a._data)
a.ListView_item:pushBackCustomItem(b)
end
for c,d in ipairs(a._data.task_reward_buff)do
local e=FirstRideTaskCompnent:new()
e:setData("buff",d,a._data)
a.ListView_item:pushBackCustomItem(e)
end
for f,h in ipairs(a._data.task_reward_item)do
local i=g.priceIconFactory:createIconByTable(h,g.priceTypeConst.TYPE_2,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
a.ListView_item:pushBackCustomItem(i)
end
end
_B(_M,"removeItem",1295)
function onGetReward(a)
local b=a._data
a.proxy:csGetTaskRewardById(a._data.id,function(...)
if b.task_reward_item and next(b.task_reward_item)then
g.rewardManager:addRewardsByFixTb(b.task_reward_item,false)
g.alertSuspend:showAlert(lang("translate_3321"))
end
end)
end
function onTips(a)
if(not a._data.task_reward_buff)or(not a._data.task_reward_buff[1])then
return
end
g.moduleManager.open(g.panelNameConst.firstRideTaskTipsPopPanel,{data=a._data})
end
function _creatEventTb(a)
local b={}
b.Button_get=function()a:onGetReward()end
b.Panel_position=function()a:onTips()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_get=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Panel_position=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function dispose(a)
a:_removeNote()
a:removeTimer()
super.dispose(a)
end end)
_R("game/modules/firstRide/cell/FirstRideTitleRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
_B(_M,"ctor",1757,"_initProxy",715)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_rankrewardcell2")
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.profileImg=a.panel:getUIByName("Image_profile")
a.profileLab=a.panel:getUIByName("Label_specialProfile")
a.armaturePnl=a.panel:getUIByName("Panel_armature")
a.nameLab=a.panel:getUIByName("Label_name")
a.infiniteLab=a.panel:getUIByName("Label_isInfinite")
a.equipAttrLab=a.panel:getUIByName("Label_equipAttr")
a.openAttrLab=a.panel:getUIByName("Label_openAttr")
a.restLab=a.panel:getUIByName("Label_rest")
a.restTimeLab=a.panel:getUIByName("Label_restTime")
end
_B(_M,"createInstance",239,"setData",8360,"getStrByAttrList",6346,"createTabSound",1915,"createEventTable",5420,"dispose",224) end)
_R("game/modules/firstRide/chat/FirstRideChatItem",function(...) module(...,_SM"chat.ChatItem",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
function ctor(a,b)super.ctor(a,b)a.proxy=FirstRideProxy:ins()end
function setData(a,b)
local c=b.user_info
local d=b.message
local e=HeadIcon:new()
local f={
utid=c.utid,
size=70,
quality=c.quality or c.toQuality,
fashionId=c.dress_id,
frameId=c.avatar_id,
title_id=c.title_id,
}
e:setData(f)
a:addUserHead(e)
if c.uid==g.mainData.userdata.uid then
a.profilePnl:setTouchEnabled(false)
else
a.profilePnl:setTouchEnabled(true)
a.profilePnl:addTouchEventListener(
function(a,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
g.moduleManager.open(g.panelNameConst.firstRidePlayerInfoPanel,{npcData={extra=b.user_info},heroInfo=b})
end
end
)
end
local h={}
local i={}
local j=""
if c["server_id"]then
j=string.format(".S%s",c["server_id"]%10000)
end
i.type=RichTextConst.TYPE_NORMAL_TEXT
if c.uid==g.mainData.userdata.uid then
if a.proxy.channel==CHATCONST.CHAT_TAB_PRIVATE then
i.text=string.format(lang("chat_1"),c.toName or c.uname)
i.color=ccc3(g.qualityColourConst.getColourByQualityId(c.toQuality))
else
i.text=c.uname..j
i.color=ccc3(g.qualityColourConst.getColourByQualityId(c.quality or c.toQuality))
end
else
i.text=(c.uname or c.toName)..j
i.color=ccc3(g.qualityColourConst.getColourByQualityId(c.quality or c.toQuality))
end
table.insert(h,i)
if c.vip~=0 then
local k={}
local l=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,-2)
l:setText(c.vip)
l:setPosition(ccp(56-l:getWidth()/2,2))
a.VIPComp=a:createVIPComp()
a.VIPComp:addChild(l)
k={
type=RichTextConst.TYPE_CUSTOM,
node=a.VIPComp
}
table.insert(h,k)
end
local m={type=RichTextConst.TYPE_NORMAL_TEXT,text=":"}
table.insert(h,m)
local n,o
if d.type==CHATCONST.NORMAL_MSG then
n=ChatProxy:t_toMultiTxtTable(d.message)
for p,q in ipairs(n)do
if q.type==1 then
local r={
type=RichTextConst.TYPE_NORMAL_TEXT,
text=q.cont
}
table.insert(h,r)
elseif q.type==2 then
local s={
type=RichTextConst.TYPE_CUSTOM,
node=g.richTextUtil:createExpressionById(q.cont,30)
}
table.insert(h,s)
end
end
else
n=d.message
if d.type==CHATCONST.VOICE_MSG then
local t={
type=g.modelConst.MT_NORMALEFFECT,
motion_id="yuyin",
path="chat/"
}
o=g.baseJsonUI:new("UI_chat_voiceComp")
a.bubleImg=o:getUIByName("Image_buble")
a.voiceTimeLab=o:getUIByName("Label_time")
a.voiceTimeLab:setText(string.format(lang("chat_2"),math.floor(n.time/1000)))
a.yuyinArma=g.actionDisplayManager:getActionSprite(t)
a.bubleImg:addNode(a.yuyinArma)
a.yuyinArma:setPosition(ccp(POSCONST.YUYINFRAME.x,POSCONST.YUYINFRAME.y))
a.yuyinArma:setAnchorPoint(0,0)
a.yuyinArma:playArmature("stop")
local function u(b,c)
if c==TOUCH_EVENT_ENDED then
a:voiceBubleHandler(1,n.id)
end
end
a.bubleImg:addTouchEventListener(u)
local v={
type=RichTextConst.TYPE_CUSTOM,
node=o
}
table.insert(h,v)
elseif d.type==CHATCONST.BATTLE_MSG then
local w=string.format("[%s VS %s]",n.myInfo.name,n.friendInfo.name)
local x={
type=RichTextConst.TYPE_NORMAL_TEXT,
text=w
}
table.insert(h,x)
local y=ImageView:create()
y:loadTexture(string.format("%sbutton/public_button_chakanzhanbao.png",g.resPathConst.PublicSource))
y:setAnchorPoint(ccp(0,0))
y:setTouchEnabled(true)
local z=function(b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
y:setScale(1.1)
elseif c==TOUCH_EVENT_ENDED then
y:setScale(1)
a.proxy.network:sendMsg(g.netConst.CS_BATTLE_GETRECORD,function(a)g.battleManager:playRoyalCityFightReport(a,n)end,{n.fightReportId})
elseif c==TOUCH_EVENT_CANCELED then
y:setScale(1)
end
end
y:addTouchEventListener(z)
local A={
type=RichTextConst.TYPE_CUSTOM,
node=y
}
table.insert(h,A)
elseif d.type==CHATCONST.ENVELOPE_MSG then
local B
o=g.baseJsonUI:new("UI_chat_envelopeComp")
local C=o:getUIByName("Image_buble")
local D={}
B={
type=RichTextConst.TYPE_NORMAL_TEXT,
text=n.message
}
table.insert(D,B)
local E=Button:create()
E:loadTextureNormal(string.format("%sbutton/public_button_qianghongbao.png",g.resPathConst.PublicSource))
local function F(b,c)
if c==TOUCH_EVENT_ENDED then
EnEnvelopeProxy:openEnvelope(n.eid,a.proxy.channel)
end
end
E:addTouchEventListener(F)
B={
type=RichTextConst.TYPE_CUSTOM,
node=E
}
table.insert(D,B)
local G={fontSize=22}
a.envelopeText=g.richTextUtil:createRichTextFromTable(D,nil,G)
local H=a.envelopeText:getContentSize()
local I={}
if H.width<=300 then
I={width=H.width,height=H.height}
else
I={width=300,height=56}
a.envelopeText:setSize(CCSizeMake(I.width,I.height))
a.envelopeText:ignoreContentAdaptWithSize(false)
end
a.envelopeText:setAnchorPoint(ccp(0,0.5))
a.envelopeText:setPosition(ccp(78,0))
C:addChild(a.envelopeText)
C:setSize(CCSizeMake(90+I.width,70))
local J={
type=RichTextConst.TYPE_CUSTOM,
node=o
}
table.insert(h,J)
end
end
local K={fontSize=22}
a.text=g.richTextUtil:createRichTextFromTable(h,nil,K)
a.panel:addChild(a.text)
a.text:setAnchorPoint(ccp(0,0.5))
a.text:setPosition(ccp(POSCONST.MSG.x,POSCONST.MSG.y))
end end)
_R("game/modules/firstRide/chat/FirstRideChatPanel",function(...) module(...,_SU"BasePanel",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ChatItem=_RM"firstRide.chat.FirstRideChatItem"
TabButtonList=_RU"TabButtonList"
RichTextConst=g.richTextConst
ChatConst=g.chatConst
CHAT_INPUT_LIMIT=ChatConst.CHAT_INPUT_LIMIT
INPUTBGCONST1={x=10,y=5,w=300,h=48}
INPUTBGCONST2={x=140,y=5,w=200,h=48}
PERSONALNAMELABELCONST={x=269,y=55}
INPUTBOXCONST1={x=5,y=4,w=INPUTBGCONST1 .w-10,h=40}
INPUTBOXCONST2={x=5,y=4,w=INPUTBGCONST2 .w-10,h=40}
_B(_M,"dispose",993)
function ctor(a,b,c)
super.ctor(a,b,c)
g.recordUtil.initRecord()
a.initData=c or{channel=ChatConst.CHAT_TAB_WORLD}
a.proxy=FirstRideProxy:ins()
a:setBlackBg()
a.proxy:getWorldLastMsgs(function()
a.proxy:getCampLastMsgs(function()
a:initPanel()
a:initComp()
a:addNote()
a.proxy.chatRp=false
sendNotification(g.firstRideConst.NOTE_FIRST_RIDE_MSG_CHANGE_RP)
end)
end)
end
function addNote(a)
regNotification(g.noteConst.CHAT_ADD_FACE,a.onAddFace,a)
regNotification(g.firstRideConst.NOTE_FIRST_RIDE_MSG_CHANGE,a.onNoteReceived,a)
end
function removeNote(a)
removeNotification(g.firstRideConst.NOTE_FIRST_RIDE_MSG_CHANGE,a)
removeNotification(g.noteConst.CHAT_ADD_FACE,a)
end
_B(_M,"onNoteReceived",6605,"onAddFace",6252,"reOpen",4782)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_first_ride_chat")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function initComp(a)
a.campBtn=a.panel:getUIByName("Button_world")
a.campBtn:setVisible(true)
a.worldBtn=a.panel:getUIByName("Button_team")
a.privateBtn=a.panel:getUIByName("Button_private")
a.campRP=a.panel:getUIByName("Image_worldRP")
a.worldRP=a.panel:getUIByName("Image_privateRP1")
a.privateRP=a.panel:getUIByName("Image_privateRP2")
a.campRP:setVisible(false)
a.worldRP:setVisible(false)
a.privateRP:setVisible(true)
a.expressionBtn=a.panel:getUIByName("Button_expression")
a.sendBtn=a.panel:getUIByName("Button_send")
a.titleLab=a.panel:getUIByName("Label_title")
a.voicePnl=a.panel:getUIByName("Panel_voice")
a.startSpeakBtn=a.panel:getUIByName("Button_startSpeak")
a.inputPnl=a.panel:getUIByName("Panel_input")
a.inputBgImg=a.panel:getUIByName("Image_inputBg")
a.privateNameLab=a.panel:getUIByName("Label_privateName")
g.util.addLabelStrokeHex(a.titleLab,"000000",1)
a.expressionBtn:enableTitleStroke(ccc3(0,0,0),1,true)
a.sendBtn:enableTitleStroke(ccc3(0,0,0),1,true)
a.campBtn:setTitleOffsetPosition(ccp(0,5))
a.worldBtn:setTitleOffsetPosition(ccp(0,5))
a.privateBtn:setTitleOffsetPosition(ccp(0,5))
local b=a.panel:getUIByName("ListView_content")
b:setDirection(1)
b:setTouchEnabled(true)
b:setBounceEnabled(true)
b:addTouchEventListener(function(c,d)
if d==TOUCH_EVENT_MOVED then
if b:getScrollToPercentVertical()<100 then
a.autoMove=false
else
a.autoMove=true
end
end
end
)
local c=g.config
if(g.layerManager.is_need_selfAdaptation_bg)then
local d=c.visibleSize.height
local e=d*g.layerManager.selfAdaptation_scaleX
b:setSize(CCSize(c.visibleSize.width,e-121))
else
b:setSize(CCSize(c.visibleSize.width,c.visibleSize.height-121))
end
a.chatContentLVA=ListViewWithBaseCellAdapter:new()
a.chatContentLVA:regUI(b,ChatItem,80,5,1,g.config.fixSize.width,0)
local f={}
f.x,f.y=a.voicePnl:getPosition()
a.voicePnl:setPosition(ccp(f.x-1136,f.y))
a.channelIdToButton={}
a.channelIdToButton[ChatConst.CHAT_TAB_CAMP]=a.campBtn
a.channelIdToButton[ChatConst.CHAT_TAB_WORLD]=a.worldBtn
a.channelIdToButton[ChatConst.CHAT_TAB_PRIVATE]=a.privateBtn
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local h={}
h[a.campBtn]=function()
local b=g.mainData.firstRideData:getCurPeriod()
if b>=g.firstRideConst.ROUND_ENUM.first_ride_period_fight then
local c=g.mainData.firstRideData.info.my_final
if b>=g.firstRideConst.ROUND_ENUM.first_ride_period_cheer and not c then
g.alertSuspend:showAlert(lang("translate_3272"))
a.tabButtons:setDefaultSelect(a.channelIdToButton[ChatConst.CHAT_TAB_WORLD])
a:tabsBtnHandler(ChatConst.CHAT_TAB_WORLD)
else
a:tabsBtnHandler(ChatConst.CHAT_TAB_CAMP)
end
else
g.alertSuspend:showAlert(lang("translate_3273"))
a.tabButtons:setDefaultSelect(a.channelIdToButton[a.initData.channel])
a:tabsBtnHandler(a.initData.channel)
end
end
h[a.worldBtn]=function()
if(a.proxy:getInfo().isEnrolled==true and a.proxy:getInfo().squadId==0)then
g.alertSuspend:showAlert(lang("translate_3274"))
a.tabButtons:setDefaultSelect(a.channelIdToButton[ChatConst.CHAT_TAB_CAMP])
a:tabsBtnHandler(ChatConst.CHAT_TAB_CAMP)
else
a:tabsBtnHandler(ChatConst.CHAT_TAB_WORLD)
end
end
h[a.privateBtn]=function()a:tabsBtnHandler(ChatConst.CHAT_TAB_PRIVATE)end
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtons(h)
local i=g.mainData.firstRideData:getCurPeriod()
if(a.proxy:getInfo().isEnrolled==true and a.proxy:getInfo().squadId==0)then
a.tabButtons:setDefaultSelect(a.channelIdToButton[ChatConst.CHAT_TAB_CAMP])
a:tabsBtnHandler(ChatConst.CHAT_TAB_CAMP)
else
a.tabButtons:setDefaultSelect(a.channelIdToButton[ChatConst.CHAT_TAB_WORLD])
a:tabsBtnHandler(ChatConst.CHAT_TAB_WORLD)
end
a.voiceShader={}
local function j(b,c)
if c==TOUCH_EVENT_BEGAN then
a.startSpeakBtn:setColor(ccc3(0x66,0x66,0x66))
a.voiceShader.panel=g.baseJsonUI:new("UI_chat_voiceShader")
a.panel:addChild(a.voiceShader.panel)
a.voiceShader.recordPnl=a.voiceShader.panel:getUIByName("Panel_record")
a.voiceShader.cancelPnl=a.voiceShader.panel:getUIByName("Panel_cancel")
a.voiceShader.cancelPnl:setVisible(false)
AudioEngine.pauseAllAudio()
g.recordUtil.startRecord()
a.voiceShader.volumeSprite=CCSprite:create(string.format("%schat/chat_volume.png",g.resPathConst.UiSource))
a.voiceShader.volumeBar=a:createProgressBar(a.voiceShader.volumeSprite,0)
a.voiceShader.volumeBar:setPosition(ccp(136,100))
a.voiceShader.recordPnl:addNode(a.voiceShader.volumeBar)
a.volumeTimer=g.timerManager:addTimer(0.2,function(...)a:refreshVolume()end,nil,0,nil,nil,0)
elseif c==TOUCH_EVENT_MOVED then
local d=tolua.cast(b:getTouchMovePos(),"CCPoint")
if(a.startSpeakBtn:hitTest(d)and a.startSpeakBtn:clippingParentAreaContainPoint(d))then
a.voiceShader.cancelPnl:setVisible(false)
a.voiceShader.recordPnl:setVisible(true)
else
a.voiceShader.cancelPnl:setVisible(true)
a.voiceShader.recordPnl:setVisible(false)
end
elseif c==TOUCH_EVENT_ENDED then
a:recordEndHandler()
local e,f=g.recordUtil.stopRecord(
true,
function(b,c,d)
if(tonumber(b)==0 and tonumber(c.ret)==0)then
local e={time=d,id=c.id}
if a.channel==ChatConst.CHAT_TAB_WORLD then
a.proxy:sendWorldMessage(ChatConst.VOICE_MSG,e)
elseif a.channel==ChatConst.CHAT_TAB_PRIVATE then
if a.initData.toName then
a.proxy:sendPersonMessage(ChatConst.VOICE_MSG,e,a.initData.toName or a.initData.uname,a.initData.quality or a.initData.toQuality,a.initData.server_id)
else
g.alertSuspend:showAlert(lang("chat_6"))
end
end
else
g.alertSuspend:showAlert(lang("chat_7"))
return
end
end
)
AudioEngine.resumeAllAudio()
elseif c==TOUCH_EVENT_CANCELED then
a:recordEndHandler()
g.recordUtil.stopRecord(false)
AudioEngine.resumeAllAudio()
end
end
a.startSpeakBtn:addTouchEventListener(j)
end
function tabsBtnHandler(a,b)
local c=function(c,d)
a.proxy.channel=b
a.autoMove=true
a.titleLab:setText(string.format(lang("chat_12"),d))
a.privateRP:setVisible(a.proxy.privateChatRp)
a:refreshInputComp()
a.chatContentLVA:setDataAndJumpToPercent(c,100)
end
a.channel=b
local d,e
if b==ChatConst.CHAT_TAB_CAMP then
d=a.proxy.campData
e=string.format(lang("ui_3934"))
elseif b==ChatConst.CHAT_TAB_WORLD then
d=a.proxy.worldData
e=string.format(lang("ui_1897"))
elseif b==ChatConst.CHAT_TAB_PRIVATE then
a.proxy.privateChatRp=false
d=a.proxy.privateData
e=lang("chat_11")
end
c(d,e)
end
function refreshInputComp(a)
if a.mainInputField then
a.mainInputField:removeFromParentAndCleanup(true)
a.mainInputField=nil
end
a.t_text=""
if a.channel==ChatConst.CHAT_TAB_PRIVATE then
a.inputBgImg:setPosition(ccp(INPUTBGCONST2 .x,INPUTBGCONST2 .y))
a.inputBgImg:setSize(CCSize(INPUTBGCONST2 .w,INPUTBGCONST2 .h))
local b=CCSizeMake(INPUTBOXCONST2 .w,INPUTBOXCONST2 .h)
local c=string.format("%sbg/public_bg_inputBg.png",g.resPathConst.PublicSource)
a.mainInputField=CCEditBox:create(b,CCScale9Sprite:create(c,CCRect(0,0,4,4),CCRect(1,1,2,2)))
a.mainInputField:setPlaceHolder(lang("chat_13"))
a.mainInputField:setText("")
a.mainInputField:setFont("FZY4JW--GB1-0.ttf",22)
a.mainInputField:setMaxLength(CHAT_INPUT_LIMIT)
a.mainInputField:setInputMode(kEditBoxInputModeSingleLine)
a.mainInputField:setReturnType(kKeyboardReturnTypeSend)
a.inputBgImg:addNode(a.mainInputField)
a.mainInputField:setTouchPriority(a:getTouchPriority()-1)
a.mainInputField:setAnchorPoint(ccp(0,0))
a.mainInputField:setPosition(ccp(INPUTBOXCONST2 .x,INPUTBOXCONST2 .y))
local function d(b,c)
if c=="ended"then
if not a.initData.toName then
g.alertSuspend:showAlert(lang("chat_14"))
end
end
end
a.mainInputField:registerScriptEditBoxHandler(d)
a.privateNameLab:setVisible(true)
if a.initData.toName then
a.privateNameLab:setText(a.initData.toName)
a.privateNameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.initData.quality or a.initData.toQuality)))
else
a.privateNameLab:setText(lang("chat_14"))
a.privateNameLab:setColor(g.util.getColorByString("ffffff"))
end
else
a.inputBgImg:setPosition(ccp(INPUTBGCONST1 .x,INPUTBGCONST1 .y))
a.inputBgImg:setSize(CCSize(INPUTBGCONST1 .w,INPUTBGCONST1 .h))
local e=CCSizeMake(INPUTBOXCONST1 .w,INPUTBOXCONST1 .h)
local f=string.format("%sbg/public_bg_inputBg.png",g.resPathConst.PublicSource)
a.mainInputField=CCEditBox:create(e,CCScale9Sprite:create(f,CCRect(0,0,4,4),CCRect(1,1,2,2)))
a.mainInputField:setPlaceHolder(lang("chat_13"))
a.mainInputField:setText("")
a.mainInputField:setFont("FZY4JW--GB1-0.ttf",22)
a.mainInputField:setMaxLength(CHAT_INPUT_LIMIT)
a.mainInputField:setInputMode(kEditBoxInputModeSingleLine)
a.mainInputField:setReturnType(kKeyboardReturnTypeSend)
a.inputBgImg:addNode(a.mainInputField)
a.mainInputField:setTouchPriority(a:getTouchPriority()-1)
a.mainInputField:setAnchorPoint(ccp(0,0))
a.mainInputField:setPosition(ccp(INPUTBOXCONST1 .x,INPUTBOXCONST1 .y))
a.privateNameLab:setVisible(false)
end
end
function createTabEvent(a)
local b={}
b["Button_close"]=function()a:close()end
b["Button_expression"]=function()
if g.mainData.userdata.chat_barrage_close then
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2217"),lang("friend_18"),nil)
return
end
g.moduleManager.open(g.panelNameConst.chatFacePanel)end
b["Button_send"]=function()
if g.mainData.userdata.chat_barrage_close then
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2217"),lang("friend_18"),nil)
return
end
a:sendHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_CLOSE
b["Button_expression"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_send"]=g.soundConst.SOUND_CHAT_SEND_BTN
return b
end
function sendHandler(a)
if not a.proxy:chatLimit()then
return
end
local b=a.mainInputField:getText()
if g.stringUtil.utfStrLen(b)>CHAT_INPUT_LIMIT then g.alertSuspend:showAlert(string.format(lang("chat_16"),CHAT_INPUT_LIMIT))return end
local c=function()
if a.mainInputField then
a.mainInputField:setText("")
end
end
if b~=""then
if a.proxy.channel==ChatConst.CHAT_TAB_CAMP then
a.proxy:sendCampMessage(ChatConst.NORMAL_MSG,b,false,c)
elseif a.proxy.channel==ChatConst.CHAT_TAB_WORLD then
a.proxy:sendWorldMessage(ChatConst.NORMAL_MSG,b,false,c)
elseif a.proxy.channel==ChatConst.CHAT_TAB_PRIVATE then
if a.initData.toName then
a.proxy:sendPersonMessage(a.initData.server_id,a.initData.pid,ChatConst.NORMAL_MSG,b,a.initData.toName or a.initData.uname,a.initData.quality or a.initData.toQuality,c)
else
g.alertSuspend:showAlert(lang("chat_18"))
end
end
else
g.alertSuspend:showAlert(lang("chat_19"))
end
end
_B(_M,"voiceBtnHandler",8253,"recordEndHandler",5365,"setTouchPriorityForSelf",3737,"createProgressBar",5410,"refreshVolume",2441)
function getName(a)return g.panelNameConst.firstRideChatPanel end end)
_R("game/modules/firstRide/chat/FirstRidePlayerInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
HeadIcon=_RU"headIcon.headIcon"
FirstRideProxy=_RM"firstRide.FirstRideProxy"
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=FirstRideProxy:ins()
a.data=c
a.npcData=a.data.npcData
a.heroInfo=a.data.heroInfo
a.extra=a.data.npcData["extra"]
a.uid=a.extra["uid"]
a:initPanel()
a:setData(c)
a:setOutSideClose(true)
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_royalCity_playerInfo")
a:addWidget(a.panel)
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_level=a.panel:getUIByName("Label_level")
a.lb_power=a.panel:getUIByName("Label_zhanDouLi")
a.lb_team=a.panel:getUIByName("Label_gongHui")
a.Image_icon=a.panel:getUIByName("Image_icon")
a.btn_invite=a.panel:getUIByName("Button_invite")
a.btn_invite:setTitleText(lang("ui_304"))
a.btn_invite:setVisible(false)
a.btn_arrangement=a.panel:getUIByName("Button_arrangement")
a.btn_arrangement:setVisible(false)
a.btn_chat=a.panel:getUIByName("Button_chat")
a.pl_num=a.panel:getUIByName("Panel_num")
a.btn_invite:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.btn_arrangement:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.btn_chat:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
g.util.addLabelStroke(a.panel:getUIByName("Label_title"),ccc3(0x2d,0x1a,0x08))
a.vipNumber=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,-3)
a.pl_num:addChild(a.vipNumber)
a.vipNumber:setPosition(ccp(1,0))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b)
local c=string.format(".S%s",a.extra.server_id%10000)
a.lb_name:setText(a.extra["uname"]or a.extra["toName"]..c)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId((a.extra.quality or a.extra.toQuality)or a.heroInfo["init_quality"])))
a.lb_level:setText(a.extra["level"])
a.lb_power:setText(a.extra["fight_force"])
a.lb_team:setText(a.extra["guild_name"])
a.vipNumber:setText(a.extra["vip"])
local d=g.mainData.userdata.uid~=a.uid
a.btn_chat:setVisible(d)
a:setUserHead()
end
function setUserHead(a)
local b=HeadIcon:new()
local c={
utid=a.extra.utid,
size=100,
quality=(a.extra.quality or a.extra.toQuality)or a.heroInfo.init_quality,
fashionId=a.extra.dress_id,
frameId=a.extra.avatar_id,
title_id=a.extra.title_id
}
b:setData(c)
b:setAnchorPoint(CCPoint(.5,.5))
a.Image_icon:addChild(b)
end
function createTabEvent(a)
local b={}
b["Button_chat"]=function()
g.moduleManager.open(g.panelNameConst.firstRideChatPanel,{server_id=a.extra.server_id,channel=g.chatConst.CHAT_TAB_PRIVATE,toName=(a.extra.uname or a.extra.toName),quality=a.extra.quality,uid=a.extra.uid,pid=a.extra.pid})a:close()
end
b["Button_arrangement"]=function()
local b=function()a:close()end
a.proxy:getFormationInfo(a.extra.server_id,a.extra.pid,b)end
b["Button_invite"]=function()
local b=function()a:close()end
a.proxy:userAttack(a.extra.server_id,a.extra.pid,a.extra,b)
end
return b
end
_B(_M,"createTabSound",4374)
function getName(a)return g.panelNameConst.firstRidePlayerInfoPanel end
_B(_M,"dispose",965) end)
_R("game/modules/firstRide/compnent/FirstRideArrivedScore",function(...) module(...,_SU"BaseUI",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
function ctor(a,b)
super.ctor(a,b)
a.proxy=FirstRideProxy:ins()
a.args=b
a:initlayout()
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_first_ride_character_dazhen")
a:addChild(a.layout)
a.Label_kill=a.layout:getUIByName("Label_9")
local b=g.mainData.firstRideData:getDbConfigData().target_score
local c=g.mainData.firstRideData:getTaskBuffScoreByPeriod()
if a.args=="score_buff"and c then
b=b*(c[2]/10000)
end
a.Label_kill:setText(string.format(lang("translate_3281"),b))
a.Label_kill:stopAllActions()
g.util:performWithDelay(a.Label_kill,function(...)
a:dispose()
a:removeFromParentAndCleanup(true)
a=nil
end,1)
end
_B(_M,"addNoter",2,"removeNoter",2,"createInstance",239,"dispose",224) end)
_R("game/modules/firstRide/compnent/FirstRideBuffIcon",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",239)
function ctor(a,b,...)
super.ctor(a,b)
a.id=b.id
a:_initLayout()
end
function _initLayout(a,b)
a.panel=g.baseJsonUI:new("UI_first_ride_character_cell")
a.Image_buff=a.panel:getUIByName("Image_buff")
a:addChild(a.panel)
a.panel:setTouchEnabled(false)
a:setSize(a.panel:getSize())
a.Image_buff:loadTexture(string.format("%s%s.png",g.resPathConst.UiSource,"first_ride/firstride_buff_"..a.id))
a.Image_buff:setScale(0.21)
end
_B(_M,"dispose",224) end)
_R("game/modules/firstRide/compnent/FirstRideChatBtnComponent",function(...) module(...,seeall("lib.Class"),_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
FirstRideProxy=_RM"firstRide.FirstRideProxy"
function ctor(a,b)
super.ctor(a)
a.args=b
a.proxy=FirstRideProxy:ins()
a:_addNote()
a:initlayout()
end
function _addNote(a)
if not hasNotification(g.firstRideConst.NOTE_FIRST_RIDE_MSG_CHANGE_RP,a)then
regNotification(g.firstRideConst.NOTE_FIRST_RIDE_MSG_CHANGE_RP,a.onRedDotChange,a)
end
end
function _removeNote(a)
if hasNotification(g.firstRideConst.NOTE_FIRST_RIDE_MSG_CHANGE_RP,a)then
removeNotification(g.firstRideConst.NOTE_FIRST_RIDE_MSG_CHANGE_RP,a)
end
end
function initlayout(a)a._img_redDot=a.args["Image_redDot"]a:onRedDotChange()end
_B(_M,"createInstance",239)
function onRedDotChange(a)a._img_redDot:setVisible(a.proxy.chatRp)end
_B(_M,"dispose",972) end)
_R("game/modules/firstRide/compnent/FirstRideFightHero",function(...) module(...,_SU"BaseUI",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
FirstRideBuffIcon=_RM"firstRide.compnent.FirstRideBuffIcon"
function dispose(a)
a:_removeNote()
a:removeItem()
a:_removeHeroArmature()
if a.motion_id then
g.assetManager:removeHeroRes(a.motion_id)
end
super.dispose(a)
end
function _addNote(a)
if not hasNotification(g.firstRideConst.FIRST_RIDE_PLAYER_FIGHT,a)then
regNotification(g.firstRideConst.FIRST_RIDE_PLAYER_FIGHT,a.fight,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_ARRIVED_NETWORK,a)then
regNotification(g.firstRideConst.FIRST_RIDE_ARRIVED_NETWORK,a.arrived,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_TASK_BUFF_TIME,a)then
regNotification(g.firstRideConst.FIRST_RIDE_TASK_BUFF_TIME,a.onBuff,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_TASK_HERO_BUFF_TIME,a)then
regNotification(g.firstRideConst.FIRST_RIDE_TASK_HERO_BUFF_TIME,a.onTimer,a)
end
end
function _removeNote(a)
if hasNotification(g.firstRideConst.FIRST_RIDE_PLAYER_FIGHT,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_PLAYER_FIGHT,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_ARRIVED_NETWORK,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_ARRIVED_NETWORK,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_TASK_BUFF_TIME,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_TASK_BUFF_TIME,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_TASK_HERO_BUFF_TIME,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_TASK_HERO_BUFF_TIME,a)
end
end
function ctor(a,b)
super.ctor(a,b)
a.data=b
a.stop=false
a.road_num=a.data.road_num
a.order_index=a.data.order_index
a.data.hero_data.roadX=(a.data.hero_data.roadX or 0)/1000
a.data.hero_data.roadX=g.firstRideConst.FIRST_RIDE_ROUTE_LEN*a.data.hero_data.roadX/g.firstRideConst.FIRST_RIDE_ROUTE_TIME
a.hero_move_len=a.data.hero_data.roadX
if a.road_num==3 and a.data.hero_data.transferId>2 then
a.hero_move_len=g.firstRideConst.FIRST_RIDE_ROUTE_LEN-a.data.hero_data.roadX
end
if a.road_num==2 and a.data.hero_data.transferId>1 then
a.hero_move_len=g.firstRideConst.FIRST_RIDE_ROUTE_LEN-a.data.hero_data.roadX
end
a.armature=nil
for c=1,3 do
a["buff_over_time"..c]=0
a["buff_item"..c]=nil
end
a.proxy=FirstRideProxy:ins()
a:_addNote()
a:_initLayout()
a:setPos()
a:refreshUI()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_character")
a:addChild(a.panel)
a.Label_name=a.panel:getUIByName("Label_name")
a.ProgressBar_hp=a.panel:getUIByName("ProgressBar_hp")
a.Panel_hero=a.panel:getUIByName("Panel_hero")
a.Panel_UI=a.panel:getUIByName("Panel_10")
g.util.addLabelStroke(a.Label_name,ccc3(0x00,0x00,0x00))
a.Label_name:setColor(ccc3(0xff,0xff,0xff))
a.image_xuanzhong=a.panel:getUIByName("Image_jiantou")
a.panel_effect=a.panel:getUIByName("Panel_effect")
a.Image_apple=a.panel:getUIByName("Image_apple")
a.Label_kill=a.panel:getUIByName("Label_9")
a.Label_kill:setVisible(false)
a.ListView_buff=a.panel:getUIByName("ListView_buff")
end
function refreshUI(a)
local b,c,d=g.util:getPlatformNameByID_2(a.data.hero_data.serverId)
a.Image_apple:loadTexture(c)
local e=a.data.hero_data.uname
if g.mainData.firstRideData.my_fr_uid==a.data.hero_data.id then
e=lang("translate_3282")
a.image_xuanzhong:setVisible(true)
g.uiEffectUtil:playFloat(a.image_xuanzhong,ccp(0,-20),ccp(0,20),1)
end
a.Label_name:setText(string.format("%s.s%s",e,a.data.hero_data.serverId%10000))
a:setNameColor(a.data.hero_data.winStreak)
a:refreshHp()
a:_removeHeroArmature()
a:addArmature()
a:startScore()
end
function startScore(a)
if g.mainData.firstRideData.watch_room_id then
return
end
if g.mainData.firstRideData.my_fr_uid==a.data.hero_data.id then
a.Label_kill:setText(string.format(lang("translate_3283"),g.mainData.firstRideData:getDbConfigData().start_score))
a.Label_kill:stopAllActions()
a.Label_kill:setVisible(true)
g.util:performWithDelay(a.Label_kill,function(...)
a.Label_kill:setVisible(false)
end,1)
end
end
function targetScore(a)
if g.mainData.firstRideData.watch_room_id then
return
end
local b=g.timeManager:getServerTime()
local c=nil
if b<a.buff_over_time2 then
c="score_buff"
end
if g.mainData.firstRideData.my_fr_uid==a.data.hero_data.id then
sendNotification(g.firstRideConst.FIRST_RIDE_ARRIVED_SCORE,{pos=ccp(a:getPosition()),order_index=a.order_index,score_buff=c})
end
end
function setPos(a)
if a.data.is_left then
a:setPositionX(a.hero_move_len)
else
a:setPositionX(-a.hero_move_len)
end
end
function refreshHp(a)
a.ProgressBar_hp:setPercent(a.data.hero_data.curHp/a.data.hero_data.maxHp*100)
end
function addArmature(a)
a:move()
a.motion_id=a.proxy:getMotionId(a.data.hero_data)
g.assetManager:loadRoleRes(a.motion_id)
local b={type=g.modelConst.MT_NPC,motion_id=a.motion_id,npcData={}}
a.armature=g.actionDisplayManager:creatActionSprite(b)
a.armature:setPosition(ccp(a.data.is_left and-30 or-20,0))
a.Panel_hero:addNode(a.armature)
a.armature:setScaleY(0.5)
a.armature:setScaleX(a.data.is_left and 0.5 or-0.5)
a.armature:playArmature(g.fightConst.MOVE_)
end
function move(a)
local b=a.data.is_left and g.firstRideConst.FIRST_RIDE_ROUTE_LEN or-(g.firstRideConst.FIRST_RIDE_ROUTE_LEN)
local c=(g.firstRideConst.FIRST_RIDE_ROUTE_LEN-a.hero_move_len)/g.firstRideConst.FIRST_RIDE_ROUTE_SPEED
local d=CCArray:create()
local e=CCMoveTo:create(c,ccp(b,0))
d:addObject(e)
d:addObject(CCCallFunc:create(function()
end))
a:runAction(CCSequence:create(d))
end
function onBuff(a,b)
local c=b.data
if not c then
return
end
if not a.data then
return
end
local d=g.timeManager:getServerTime()
if a.data.hero_data.id==c.id then
for e,f in pairs(c.buff)do
a["buff_over_time"..tonumber(e)]=f
end
end
end
function onTimer(a)
if a.showBuff then
a:showBuff()
end
end
function showBuff(a)
local b=g.timeManager:getServerTime()
for c=1,3 do
if b<a["buff_over_time"..c]and(not a["buff_item"..c])then
a["buff_item"..c]=FirstRideBuffIcon:new({id=c})
a.ListView_buff:pushBackCustomItem(a["buff_item"..c])
end
if b>=a["buff_over_time"..c]and a["buff_item"..c]then
a.ListView_buff:removeItem(a.ListView_buff:getIndex(a["buff_item"..c].index))
a["buff_item"..c]=nil
end
end
end
function removeItem(a)
if a.ListView_buff then
a.ListView_buff:removeAllItems()
for b=1,3 do
a["buff_item"..b]=nil
end
end
end
function arrived(a,b)
local c=b.data
if not c then
return
end
if not a.data then
return
end
if a.data.hero_data.id==c and c==g.mainData.firstRideData.my_fr_uid then
a:targetScore()
end
if a.data.hero_data.id==c then
a:removePlayerRouteData()
a:setArrivedData()
a:removePlayer()
end
end
function setArrivedData(a)
local b=a.proxy:getPeriodFirstRide()
if b.period==g.firstRideConst.FIRST_RIDE_PERIOD_FIGHT then
return
end
local c=g.mainData.firstRideData:getDbConfigData()
local d=c.base_resource*2
local e=c.rob_resource
local f=g.mainData.firstRideData.init_resource
if not f then
return
end
if a.road_num==3 then
if a.data.hero_data.transferId<3 then
f.left=f.left+e
f.left=math.min(d,f.left)
f.right=f.right-e
f.right=math.max(0,f.right)
else
f.right=f.right+e
f.right=math.min(d,f.right)
f.left=f.left-e
f.left=math.max(0,f.left)
end
end
if a.road_num==2 then
if a.data.hero_data.transferId<2 then
f.left=f.left+e
f.left=math.min(d,f.left)
f.right=f.right-e
f.right=math.max(0,f.right)
else
f.right=f.right+e
f.right=math.min(d,f.right)
f.left=f.left-e
f.left=math.max(0,f.left)
end
end
sendNotification(g.firstRideConst.FIRST_RIDE_ARRIVED_CLIENT)
end
function fight(a,b)
local c=b.data
local d=a.data
local e=false
local f=false
if c==nil then
return
end
if d==nil then
return
end
if c.winnerId==d.hero_data.id then
d.hero_data.curHp=c.winnerHp
e=true
f=true
end
if c.loserId==d.hero_data.id then
a:removePlayerRouteData()
sendNotification(g.firstRideConst.FIRST_RIDE_KEEP_MOVE)
d.hero_data.curHp=0
e=true
end
if not e then
return
end
if f then
local h=g.mainData.firstRideData:getDbConfigData()
local i=h.singlevictory_score
local j=h.kill_add
local k=h.kill_rob/10000
local l=0
local m=0
for n,o in ipairs(j)do
local p=o[1]
if c.winStreak<=p and j[n-1]then
l=j[n-1][2]/10000
break
end
end
if c.winStreak<=j[1][1]then
l=0
end
for q,r in ipairs(j)do
local s=r[1]
if c.loseStreak<=s and j[q-1]then
m=j[q-1][2]/10000
break
end
end
if c.loseStreak<=j[1][1]then
m=0
end
local t=i*(1+l)
g.util.dump(t,"scorescorescorescore")
if m>0 then
t=i*(1+l)+i*(1+m)*k
end
if c.winnerId==g.mainData.firstRideData.my_fr_uid and c.winnerId==d.hero_data.id then
a.Label_kill:setText(string.format(lang("translate_3284"),t))
a.Label_kill:stopAllActions()
a.Label_kill:setVisible(true)
g.util:performWithDelay(a.Label_kill,function(...)
a.Label_kill:setVisible(false)
end,1)
end
end
if a.armature then
a.armature:setCallBack(function()
a.armature:setCallBack(nil)
a:refreshHp()
if d.hero_data.curHp==0 then
a:heroDeathTwo()
else
a.armature:playArmature(g.fightConst.MOVE_)
if c.winnerId==d.hero_data.id then
a:setNameColor(c.winStreak)
end
end
local b=d.hero_data.id
g.mainData.firstRideData:removeStartInfoById(c.loserId)
if g.mainData.firstRideData.my_fr_uid==c.loserId and c.loserId==b then
sendNotification(g.firstRideConst.FIRST_RIDE_DEATH_CLIENT)
end
end)
local u=d.hero_data["utid"]
local v=g.databaseManager.heroReader:getInfoById(u)
local w=v["sex"]
if w==1 then
AudioEngine.playEffectByID(569)
else
AudioEngine.playEffectByID(571)
end
a.armature:playArmature("SKILL_BANDIT1")
end
end
function setNameColor(a,b)
local c=g.mainData.firstRideData:getDbConfigData()
for d,e in ipairs(c.arm_show)do
if e[2]<=b and b<=e[1]then
local f=g.firstRideConst.FIGHT_HERO_NAME_COLOR_TAB[e[3]]
a.Label_name:setColor(ccc3(f[1],f[2],f[3]))
end
end
end
function heroDeath(a)
a:stopAllActions()
a.armature:playArmature(g.fightConst.DEATH_)
local b=CCArray:create()
local c=CCFadeOut:create(0.5)
b:addObject(c)
b:addObject(CCCallFunc:create(function()
a:removePlayer()
end))
a:runAction(CCSequence:create(b))
end
function heroDeathTwo(a)
a.Panel_UI:setVisible(false)
a:stopAllActions()
local b=ccp(a.armature:getPositionX(),a.armature:getPositionY())
a.armature:playArmature(g.fightConst.STAND_)
a.armature:setAnchorPoint(ccp(a.armature:getAnchorPoint().x,0.5))
a.armature:setPositionY(a.armature:getPositionY()+50)
local c=1
local d=a.data.is_left and-170 or 170
local e=170
local f=CCArray:create()
f:addObject(CCScaleTo:create(c,a.data.is_left and 0.2 or-0.2,0.2))
f:addObject(CCMoveTo:create(c,ccp(b.x+d,b.y+e)))
f:addObject(CCRotateTo:create(c,720))
f:addObject(CCFadeOut:create(c))
f:addObject(CCSequence:createWithTwoActions(CCDelayTime:create(c),CCCallFunc:create(function()
a:removePlayer()
end)))
local h=a.data.hero_data["utid"]
local i=g.databaseManager.heroReader:getInfoById(h)
local j=i["sex"]
if j==1 then
AudioEngine.playEffectByID(570)
else
AudioEngine.playEffectByID(572)
end
a.armature:runAction(CCSpawn:create(f))
end
function heroDeathThree(a)a:stopAllActions()a:removePlayer()end
function removePlayerRouteData(a)
for b,c in ipairs(g.mainData.firstRideData.route_hero_data)do
local d=nil
local e=nil
for f,h in ipairs(c.left)do
if h.data.hero_data.id==a.data.hero_data.id then
d=f
break
end
end
if d then
table.remove(c.left,d)
end
for i,j in ipairs(c.right)do
if j.data.hero_data.id==a.data.hero_data.id then
e=i
break
end
end
if e then
table.remove(c.right,e)
end
end
end
function removePlayer(a)
a:dispose()
a:removeFromParentAndCleanup(true)
a=nil
end
_B(_M,"_removeHeroArmature",4080,"createInstance",239) end)
_R("game/modules/firstRide/compnent/FirstRideFightKillCompnent",function(...) module(...,_SU"BaseUI",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
FirstRideProxy=_RM"firstRide.FirstRideProxy"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
function ctor(a,b)
super.ctor(a,b)
a.data={}
g.util.dump(g.mainData.firstRideData.kill_tab,"kill_tabkill_tabkill_tab")
for c,d in pairs(g.mainData.firstRideData.kill_tab[1])do
a.data[c]=d
end
table.remove(g.mainData.firstRideData.kill_tab,1)
a.proxy=FirstRideProxy:ins()
a:_addNote()
a:initlayout()
a:refreshUI()
end
_B(_M,"_addNote",2,"_removeNote",2)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_first_ride_kill")
a:addChild(a.layout)
a.Panel_hero=a.layout:getUIByName("Panel_hero")
a.Image_group=a.layout:getUIByName("Image_group")
a.Label_name=a.layout:getUIByName("Label_name")
a.Image_pic=a.layout:getUIByName("Image_pic")
a._heroIcon=BaseHeroIcon:new()
a.Panel_hero:addChild(a._heroIcon)
end
function refreshUI(a)
a._heroIcon:setHtid(a.data[9],100,a:_getHeadPicByHtid(a.data[9],nil,a.data[8]))
local b,c,d=g.util:getPlatformNameByID_2(a.data[3])
a.Image_group:loadTexture(c)
a.Label_name:setText(string.format("%s.s%s",a.data[2],a.data[3]%10000))
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.data[4])))
g.util.addLabelStroke(a.Label_name,ccc3(0,0,0))
if a.data[5]>30 then
AudioEngine.playEffectByID(355)
a.Image_pic:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_morekill.png"))
else
AudioEngine.playEffectByID(g.firstRideConst.SOUND_EFFECT_TAB[a.data[5]])
a.Image_pic:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_%skill.png",a.data[5]))
end
local e=3
if next(g.mainData.firstRideData.kill_tab)then
e=1
end
g.util:performWithDelay(a,function(...)
sendNotification(g.firstRideConst.FIRST_RIDE_REMOVE_KILL)
end,e)
end
_B(_M,"_getHeadPicByHtid",7180,"createInstance",239,"dispose",972) end)
_R("game/modules/firstRide/compnent/FirstRideFightTimeCompnent",function(...) module(...,_SU"BaseUI",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
FirstRideProxy=_RM"firstRide.FirstRideProxy"
function ctor(a)
super.ctor(a)
a.proxy=FirstRideProxy:ins()
a._timeLblAdapterPeriod=nil
a.delay_timer=nil
a:_addNote()
a:initlayout()
a:initTimer()
a:initTitle()
a:initVs()
a:refreshRes()
end
function _addNote(a)
if not hasNotification(g.firstRideConst.FIRST_RIDE_ARRIVED_CLIENT,a)then
regNotification(g.firstRideConst.FIRST_RIDE_ARRIVED_CLIENT,a.refreshRes,a)
end
end
function _removeNote(a)
if hasNotification(g.firstRideConst.FIRST_RIDE_ARRIVED_CLIENT,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_ARRIVED_CLIENT,a)
end
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_first_ride_juesai")
a:addChild(a.layout)
a.Image_left_name=a.layout:getUIByName("Image_left_name")
a.Image_right_name=a.layout:getUIByName("Image_right")
a.Image_left_resource=a.layout:getUIByName("Image_left_resource")
a.Image_right_resource=a.layout:getUIByName("Image_resource")
a.Image_left1=a.layout:getUIByName("Image_left1")
a.Image_left2=a.layout:getUIByName("Image_left2")
a.Image_right1=a.layout:getUIByName("Image_right1")
a.Image_right2=a.layout:getUIByName("Image_right2")
a.Label_left=a.layout:getUIByName("Label_left")
a.Label_right=a.layout:getUIByName("Label_right")
a.ProgressBar_red=a.layout:getUIByName("ProgressBar_red")
a.ProgressBar_blue=a.layout:getUIByName("ProgressBar_blue")
a.Label_time_title=a.layout:getUIByName("Label_top_des")
a.Label_time=a.layout:getUIByName("Label_top_des_1")
a.Panel_final=a.layout:getUIByName("Panel_final")
end
function initTitle(a)
if not g.mainData.firstRideData.watch_room_id then
a.Image_left_name:setVisible(true)
a.Image_right_name:setVisible(true)
a.Image_left_resource:setVisible(false)
a.Image_right_resource:setVisible(false)
else
a.Image_left_name:setVisible(false)
a.Image_right_name:setVisible(false)
a.Image_left_resource:setVisible(true)
a.Image_right_resource:setVisible(true)
end
end
function initVs(a)
local b=a.proxy:getInfo()
local c=a.proxy:getMyTeamDirection()
local d=g.mainData.firstRideData:getDbConfigData()
local e=d.national_id
local f=b.vs.left.country[1]
local h=b.vs.left.country[2]
local i=b.vs.right.country[1]
local j=b.vs.right.country[2]
local k=g.mainData.firstRideData:getPeriodFirstRide()
if k.period==g.firstRideConst.FIRST_RIDE_PERIOD_FIGHT then
a.Panel_final:setVisible(false)
if c=="left"then
a.Image_left1:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_%s.png",e[f][3]))
a.Image_left2:setVisible(false)
a.Image_right1:setVisible(false)
a.Image_right2:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_%s.png",e[i][3]))
else
a.Image_left1:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_%s.png",e[i][3]))
a.Image_left2:setVisible(false)
a.Image_right1:setVisible(false)
a.Image_right2:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_%s.png",e[f][3]))
end
end
if k.period==g.firstRideConst.FIRST_RIDE_PERIOD_FINAL then
if c=="left"then
a.Image_left1:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_%s.png",e[f][3]))
a.Image_left2:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_%s.png",e[h][3]))
a.Image_right1:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_%s.png",e[i][3]))
a.Image_right2:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_%s.png",e[j][3]))
else
a.Image_left1:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_%s.png",e[i][3]))
a.Image_left2:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_%s.png",e[j][3]))
a.Image_right1:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_%s.png",e[f][3]))
a.Image_right2:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_%s.png",e[h][3]))
end
end
end
function refreshRes(a)
local b=g.mainData.firstRideData:getPeriodFirstRide()
if b.period==g.firstRideConst.FIRST_RIDE_PERIOD_FIGHT then
return
end
local c=g.mainData.firstRideData:getDbConfigData()
local d=g.mainData.firstRideData.init_resource
local e=a.proxy:getMyTeamDirection()
local f=nil
local h=c.base_resource*2
if e=="left"then
f=d.left
a.Label_left:setText(d.left)
a.Label_right:setText(d.right)
else
f=d.right
a.Label_left:setText(d.right)
a.Label_right:setText(d.left)
end
a.ProgressBar_red:setPercent(f/h*100)
end
function initTimer(a)
local b=a.proxy:getPeriodFirstRide()
if b.period==g.firstRideConst.FIRST_RIDE_PERIOD_SIGN then
a.Label_time_title:setText(lang("translate_3180"))
elseif b.period==g.firstRideConst.FIRST_RIDE_PERIOD_GROUP then
a.Label_time_title:setText(lang("translate_3181"))
elseif b.period==g.firstRideConst.FIRST_RIDE_PERIOD_FIGHT then
a.Label_time_title:setText(lang("translate_3182"))
elseif b.period==g.firstRideConst.FIRST_RIDE_PERIOD_CHEER then
a.Label_time_title:setText(lang("translate_3183"))
elseif b.period==g.firstRideConst.FIRST_RIDE_PERIOD_FINAL then
a.Label_time_title:setText(lang("translate_3184"))
elseif b.period==g.firstRideConst.FIRST_RIDE_PERIOD_CLOSE then
a.Label_time_title:setText(lang("translate_3185"))
elseif b.period==g.firstRideConst.FIRST_RIDE_PERIOD_LIKE then
a.Label_time_title:setText(lang("translate_3186"))
elseif b.period==g.firstRideConst.FIRST_RIDE_PERIOD_STOP then
a.Label_time_title:setText(lang("translate_3187"))
end
local c=b.left_time or 0
a.Label_time:setText(g.timeUtil:getDayTimeStringBySecond(c,true))
a:removeTimePeriod()
a._timeLblAdapterPeriod=LessTimeLabelAdapter:new()
a._timeLblAdapterPeriod:regInfo(a.Label_time,a._lessTimerChangeFuncPeriod,a,a._lessTimerCompletePeriod,a)
a._timeLblAdapterPeriod:setLessTime(c)
end
_B(_M,"_lessTimerChangeFuncPeriod",1612,"_lessTimerCompletePeriod",1035,"removeTimePeriod",2122,"timerComplete",5688,"addNoter",2,"removeNoter",2,"createInstance",239)
function dispose(a)
a:_removeNote()
a:removeTimePeriod()
super.dispose(a)
end end)
_R("game/modules/firstRide/compnent/FirstRideGroupHero",function(...) module(...,_SU"BaseUI",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
PlayerTitleIcon=_RU"PlayerTitleIcon"
function dispose(a)
a:_removeNote()
a:_removeHeroArmature()
a:_removePlayerTitle()
if a.triggerTimer then
g.timerManager:removeTimer(a.triggerTimer)
a.triggerTimer=nil
end
if a.motion_id then
g.assetManager:removeHeroRes(a.motion_id)
end
super.dispose(a)
end
function _addNote(a)
if not hasNotification(g.firstRideConst.FIRST_RIDE_CHANGE_READY,a)then
regNotification(g.firstRideConst.FIRST_RIDE_CHANGE_READY,a.refreshState,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_CHAT,a)then
regNotification(g.firstRideConst.FIRST_RIDE_CHAT,a.onReceiveBubble,a)
end
end
function _removeNote(a)
if hasNotification(g.firstRideConst.FIRST_RIDE_CHANGE_READY,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_CHANGE_READY,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_CHAT,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_CHAT,a)
end
end
function ctor(a,b)
super.ctor(a,b)
a.index=b.index
a.data=b.data
a.motion_id=nil
a.armature=nil
a.playerTitle=nil
a.triggerTimer=nil
a.proxy=FirstRideProxy:ins()
a:_addNote()
a:_initLayout()
a:refreshUI()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_roommember")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_name=a.panel:getUIByName("Label_name")
g.util.addLabelStroke(a.Label_name,ccc3(0,0,0))
a.Label_zhanli=a.panel:getUIByName("Label_zhanli")
a.Panel_hero=a.panel:getUIByName("Panel_hero")
a.Panel_title=a.panel:getUIByName("Panel_title")
a.Image_ready=a.panel:getUIByName("Image_ready")
a.Image_ready_not=a.panel:getUIByName("Image_ready_not")
a.Image_captain=a.panel:getUIByName("Image_captain")
a.Image_ok=a.panel:getUIByName("Image_ok")
a.Image_ok:setVisible(false)
a.Image_chat=a.panel:getUIByName("Image_chat")
a.Label_chat=a.panel:getUIByName("Label_chat")
a.Image_chat:setVisible(false)
a.Button_esc=a.panel:getUIByName("Button_esc")
end
function refreshUI(a)
local b=g.mainData.firstRideData:getPlatformByServerId(a.data.serverId)
a.Label_name:setText(string.format("%s.s%s.%s",a.data.uname,a.data.serverId%10000,b=="9004"and"IOS"or lang("translate_3173")))
a.Label_zhanli:setText(string.format(lang("translate_2762"),a.data.fightForce))
a:addPlayerTitle()
a:refreshPlayerTitle()
a:addArmature()
a:refreshState()
end
function refreshState(a)
local b=g.mainData.firstRideData:getInfo().isLeader
local c=g.mainData.firstRideData:getInfo().isEnrolled
if a.data.isLeader then
a.Image_ready:setVisible(false)
a.Image_ready_not:setVisible(false)
else
a.Image_ready:setVisible(a.data.isReady)
a.Image_ready_not:setVisible(not a.data.isReady)
end
a.Image_captain:setVisible(a.data.isLeader)
if b then
a.Button_esc:setVisible((not a.data.isLeader)and(not c))
else
a.Button_esc:setVisible(false)
end
end
function refreshPower(a,b)a.Label_zhanli:setText(string.format(lang("translate_2762"),b))end
function addPlayerTitle(a)
a.playerTitle=PlayerTitleIcon:new()
a.Panel_title:addChild(a.playerTitle)
a.playerTitle:setVisible(false)
end
function refreshPlayerTitle(a)
local b
if a.data.titleId then
b={id=a.data.titleId,size=2}
else
b={}
end
a.playerTitle:setData(b)
end
function addArmature(a)
a:_removeHeroArmature()
a.motion_id=a.proxy:getMotionId(a.data)
g.assetManager:loadRoleRes(a.motion_id)
local b={type=g.modelConst.MT_NPC,motion_id=a.motion_id,npcData={}}
a.armature=g.actionDisplayManager:creatActionSprite(b)
a.armature:setPosition(ccp(0,0))
a.armature:setScale(0.6)
a.Panel_hero:addNode(a.armature)
end
_B(_M,"_removePlayerTitle",4082,"_removeHeroArmature",4080)
function kick(a)
local b=string.format(lang("translate_3285"),a.data.uname)
g.alertManager:showAlert(b,function(...)
a.proxy:csKick(a.proxy:getInfo().squadId,a.data.serverId,a.data.pid,a.index,a.data.uname,function(...)
end)
end,lang("friend_18"),nil,lang("friend_19"),lang("friend_20"),true)
end
function onReceiveBubble(a,b)
if not a.data then
return
end
local c=CCUserDefault:sharedUserDefault():getBoolForKey("firstRideChatBubbleOpen")
if not c then
return
end
local d=b.data
d=d or{}
if d.user_info.pid~=a.data.pid or d.user_info.server_id~=a.data.serverId then
return
end
a:_stopChat()
a.Image_chat:setVisible(true)
a.Label_chat:setText(d.message.message)
local e=10
local f=function()
a:_stopChat()
end
a.triggerTimer=g.timerManager:addTimer(1,nil,f,e,nil,nil,0)
end
function _stopChat(a)
a.Image_chat:setVisible(false)
if a.triggerTimer then
g.timerManager:removeTimer(a.triggerTimer)
a.triggerTimer=nil
end
end
function _creatEventTb(a)
local b={}
b.Button_esc=function()a:kick()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_esc=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"createInstance",239) end)
_R("game/modules/firstRide/compnent/FirstRideLikeHero",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"dispose",971,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_mobai_cell")
a:addChild(a.panel)
a.Label_name=a.panel:getUIByName("Label_name")
a.Panel_zhanli=a.panel:getUIByName("Panel_zhanli")
a.Panel_hero=a.panel:getUIByName("Panel_hero")
a.Label_empty=a.panel:getUIByName("Label_empty")
a.Image_channel=a.panel:getUIByName("Image_channel")
a.Label_power=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.Panel_zhanli:addChild(a.Label_power)
end
function setData(a,b)
a:_removeHeroSpine()
if not b or next(b)==nil then
a.Panel_hero:setVisible(false)
a.Label_empty:setVisible(true)
return
end
a.Panel_hero:setVisible(true)
a.Label_empty:setVisible(false)
a._heroDto=b
local c=g.databaseManager.heroReader:getInfoById(a._heroDto.utid)
local d=g.mainData.firstRideData:getDbConfigData()
local e=d.national_id
local f=e[a._heroDto.country_id][3]
local h,i,j=g.util:getPlatformNameByID_2(a._heroDto.serverId)
a.Image_channel:loadTexture(i)
a.Label_name:setText(string.format("%s.s%s",a._heroDto.name,a._heroDto.serverId%10000))
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(c.init_quality)))
a.Label_power:setText(a._heroDto.fight_force)
local k=c
local l=g.databaseManager.fashionReader:getRowById(a._heroDto.dress_id)
local m=l["lihui_id"][k.sex]
a.spine=g.spineSpriteManager:getLihuiSprite(m)
a.Panel_hero:addChild(a.spine)
a.spine:setBgVisible(true)
a.spine:setScale(0.8)
a.spine:getSprite():playAnimation(g.spineConst.LIHUI,true)
end
_B(_M,"_removeHeroSpine",4083,"createInstance",239) end)
_R("game/modules/firstRide/compnent/FirstRidePeriodTimeCompnent",function(...) module(...,_SU"BaseUI",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
FirstRideProxy=_RM"firstRide.FirstRideProxy"
function ctor(a)
super.ctor(a)
a.proxy=FirstRideProxy:ins()
a.str=nil
a._timeLblAdapterPeriod=nil
a:initlayout()
a:initTimer()
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_first_ride_time")
a:addChild(a.layout)
a.Label_period=a.layout:getUIByName("Label_jieduan")
g.util.addLabelStrokeHex(a.Label_period,"9c3101")
a.Label_time_title=a.layout:getUIByName("Label_top_des")
a.Label_time=a.layout:getUIByName("Label_top_des_2")
end
function initTimer(a)
local b=a.proxy:getPeriodFirstRide()
if b.period==g.firstRideConst.FIRST_RIDE_PERIOD_SIGN then
a.Label_period:setText(lang("translate_3188"))
a.str=lang("translate_3180")
elseif b.period==g.firstRideConst.FIRST_RIDE_PERIOD_GROUP then
a.Label_period:setText(lang("translate_3189"))
a.str=lang("translate_3181")
elseif b.period==g.firstRideConst.FIRST_RIDE_PERIOD_FIGHT then
a.Label_period:setText(lang("translate_3190"))
a.str=lang("translate_3182")
elseif b.period==g.firstRideConst.FIRST_RIDE_PERIOD_CHEER then
a.Label_period:setText(lang("translate_3191"))
a.str=lang("translate_3183")
elseif b.period==g.firstRideConst.FIRST_RIDE_PERIOD_FINAL then
a.Label_period:setText(lang("translate_3192"))
a.str=lang("translate_3184")
elseif b.period==g.firstRideConst.FIRST_RIDE_PERIOD_CLOSE then
a.Label_period:setText(lang("translate_3193"))
a.str=lang("translate_3185")
elseif b.period==g.firstRideConst.FIRST_RIDE_PERIOD_LIKE then
a.Label_period:setText(lang("translate_3194"))
a.str=lang("translate_3186")
elseif b.period==g.firstRideConst.FIRST_RIDE_PERIOD_STOP then
a.Label_period:setText(lang("translate_3195"))
a.str=lang("translate_3187")
end
local c=b.left_time or 0
a.Label_time_title:setText(g.timeUtil:getDayTimeStringBySecond(c,true))
a:removeTimePeriod()
a._timeLblAdapterPeriod=LessTimeLabelAdapter:new()
a._timeLblAdapterPeriod:regInfo(a.Label_time_title,a._lessTimerChangeFuncPeriod,a,a._lessTimerCompletePeriod,a)
a._timeLblAdapterPeriod:setLessTime(c)
end
function _lessTimerChangeFuncPeriod(a,b)
return(a.str..g.timeUtil:getDayTimeStringBySecond(b,true))
end
_B(_M,"_lessTimerCompletePeriod",1035,"removeTimePeriod",2122,"timerComplete",5688,"addNoter",2,"removeNoter",2,"createInstance",239,"dispose",999) end)
_R("game/modules/firstRide/compnent/FirstRideRankBtnComponent",function(...) module(...,seeall("lib.Class"),_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
FirstRideProxy=_RM"firstRide.FirstRideProxy"
function ctor(a,b)
super.ctor(a)
a.args=b
a.proxy=FirstRideProxy:ins()
a:_addNote()
a._timeLblAdapterPeriod=nil
a:initlayout()
end
function _addNote(a)
if not hasNotification(g.firstRideConst.NOTE_FIRST_RIDE_REFRESH_MYRANK,a)then
regNotification(g.firstRideConst.NOTE_FIRST_RIDE_REFRESH_MYRANK,a.onRefreshRank,a)
end
end
function _removeNote(a)
if hasNotification(g.firstRideConst.NOTE_FIRST_RIDE_REFRESH_MYRANK,a)then
removeNotification(g.firstRideConst.NOTE_FIRST_RIDE_REFRESH_MYRANK,a)
end
end
function initlayout(a)
a.placeLab=Label:create()
a.placeLab:setVisible(false)
a._lb_rank=a.args["Label_rank"]
a._lb_rank:setText("")
a._lb_rank:addChild(a.placeLab)
a:getAllRank()
end
function getAllRank(a)
a.proxy:getAllRank(function(b)
if b.rank_list then
local c=b.rank_list
local d=g.mainData.userdata.pid
local e=g.mainData.userdata.server_id
local f=nil
for h,i in ipairs(c)do
if i.pid==d and i.server_id==e then
f=h
g.mainData.firstRideData:setMyRank(f)
break
end
end
if not f then
g.mainData.firstRideData:setMyRank(g.firstRideConst.MY_RANK_TAB.TAB_NO_RANK)
end
end
a:onRefreshRank()
end)
end
function onRefreshRank(a)
local b=""
local c=g.mainData.firstRideData:getMyRank()
local d=g.mainData.firstRideData:getCurPeriod()
local e=g.mainData.firstRideData.info.my_final
if a.proxy:getInfo().isEnrolled==false then
b=lang("translate_3271")
elseif d>=g.firstRideConst.ROUND_ENUM.first_ride_period_final and not e then
b=lang("translate_3271")
elseif c==g.firstRideConst.MY_RANK_TAB.TAB_NO_SET then
b=""
elseif c==g.firstRideConst.MY_RANK_TAB.TAB_NO_RANK then
b=lang("armRecuit_9")
else
b=c
end
a._lb_rank:setText(b)
end
_B(_M,"createInstance",239,"dispose",972) end)
_R("game/modules/firstRide/compnent/FirstRideRoute",function(...) module(...,_SU"BaseUI",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
FirstRideProxy=_RM"firstRide.FirstRideProxy"
FirstRideFightHero=_RM"firstRide.compnent.FirstRideFightHero"
FirstRideArrivedScore=_RM"firstRide.compnent.FirstRideArrivedScore"
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=FirstRideProxy:ins()
a.timer=nil
a.road_num=nil
a.join_time=0
for d=1,3 do
a["Panel_guangquan"..d]=nil
a["Image_fangzhi"..d]=nil
end
a:resetBattleData()
a:dataReady(b)
end
function dataReady(a,b)
g.mainData.firstRideData.my_fr_uid=b.my_fr_uid
g.mainData.firstRideData.buff_info=b.buff
g.util.dump(b,"battle_infobattle_infobattle_infobattle_info")
a.my_fr_uid=b.my_fr_uid
a.road_num=b.road_num
a:addNoter()
a:addFlashArm()
if a.road_num==3 then
a:initlayoutThree(b)
else
a:initlayoutTwo(b)
end
a.Panel_effectbg=a.layout:getUIByName("Panel_effectbg")
g.uiEffectUtil:playArmature("firstrideTX_finalBg",nil,ccp(0,0),87,a.Panel_effectbg)
a.layout:addEvent(a:_creatEventTb())
a.layout:addTouchBeginSoundMap(a:_creatEventSoundTb())
a:initBattleUnitInfo(b)
a:initTransferHeroNum(b.transfer)
a:addTimer()
local c=g.mainData.firstRideData.startInfo[a.my_fr_uid]
g.util:performWithDelay(a,function(...)
a:firstRideFirstOpen()
if c then
return
end
a:autoBattle()
end,1)
end
function initTransferHeroNum(a,b)
for c,d in ipairs(b)do
if a["Label_p"..c]then
a["Label_p"..c]:setText(string.format(lang("translate_3286"),d))
end
end
end
function firstRideFirstOpen(a)
if g.mainData.firstRideData.watch_room_id then
return
end
local b=g.mainData.firstRideData:getPeriodFirstRide()
if b.period==g.firstRideConst.FIRST_RIDE_PERIOD_FINAL then
return
end
local c=g.mainData.userdata.pid
local d=g.mainData.userdata.server_id
local e=g.localDataManager:getNumber(c..d.."firstRideLastFinalEndTime")or 0
local f=g.timeManager:getServerTime()
if e<f then
g.localDataManager:setNumber(c..d.."firstRideLastFinalEndTime",g.mainData.firstRideData:getFinalEndTime())
g.moduleManager.open(g.panelNameConst.nationalSelectCountryShowPanel,a.proxy:getMyCountryId())
end
end
function join(a,b)
if g.mainData.firstRideData.watch_room_id then
g.alertSuspend:showAlert(lang("translate_3287"))
return
end
local c=CCUserDefault:sharedUserDefault():getBoolForKey("firstRideAutoBattleOpen")
if c then
return
end
g.util.dump(b,"indexindexindexindex")
local d=a.proxy:getInfo().isEnrolled
if not d then
g.alertSuspend:showAlert(lang("translate_3288"))
return
end
if g.mainData.firstRideData.startInfo[a.my_fr_uid]then
g.alertSuspend:showAlert(lang("translate_3289"))
return
end
local e=g.mainData.firstRideData:getDbConfigData()
local f=g.timeManager:getServerTime()
local h=a.proxy:getMyTeamDirection()
g.util.dump(h,"directiondirectiondirectiondirection")
if h=="left"then
a:subCD(b-1,"left")
else
g.util.dump(a.road_num,"road_numroad_numroad_numroad_num")
if a.road_num==2 then
if b<=2 then
a:subCD(b+1)
else
a:subCD(b-3)
end
end
if a.road_num==3 then
if b<=3 then
a:subCD(b+2)
else
a:subCD(b-4)
end
end
end
end
function _creatEventTb(a)
local b={}
if a.road_num==3 then
for c=1,3 do
b["Button_tower"..c]=function()a:join(c)end
end
else
for d=1,2 do
b["Button_tower"..d]=function()a:join(d)end
end
end
return b
end
function _creatEventSoundTb(a)
local b={}
if a.road_num==3 then
for c=1,6 do
b["Button_tower"..c]=g.soundConst.SOUND_UI_NORMAL_CLICK
end
else
for d=1,4 do
b["Button_tower"..d]=g.soundConst.SOUND_UI_NORMAL_CLICK
end
end
return b
end
function resetBattleData(a)
g.mainData.firstRideData:resetStartInfo()
g.mainData.firstRideData.my_transfer_id=nil
g.mainData.firstRideData.my_fr_uid=nil
end
function loadRes(a)
g.assetManager:loadRes("common/nationalwar_TX_xuanzhong")
g.assetManager:loadRes("main/chengchizhengduoTX_tupiao")
g.assetManager:loadRes("firstride/firstrideTX_cityblue")
g.assetManager:loadRes("firstride/firstrideTX_cityred")
g.assetManager:loadRes("firstride/firstrideTX_clickgroup")
g.assetManager:loadRes("firstride/firstrideTX_finalBg")
g.assetManager:loadRes("MagicEffect/effect_buffer_last_shanghaitigao_1")
end
function removeRes(a)
g.assetManager:removeRes("common/nationalwar_TX_xuanzhong")
g.assetManager:removeRes("main/chengchizhengduoTX_tupiao")
g.assetManager:removeRes("firstride/firstrideTX_cityblue")
g.assetManager:removeRes("firstride/firstrideTX_cityred")
g.assetManager:removeRes("firstride/firstrideTX_clickgroup")
g.assetManager:removeRes("firstride/firstrideTX_finalBg")
g.assetManager:removeRes("MagicEffect/effect_buffer_last_shanghaitigao_1")
end
function initlayoutThree(a)
a.layout=g.baseJsonUI:new("UI_first_ride_match1")
a:addChild(a.layout)
for b=1,6 do
a["Panel_order"..b]=a.layout:getUIByName("Panel_order"..b)
end
for c=1,6 do
a["Button_tower"..c]=a.layout:getUIByName("Button_tower"..c)
a["Label_p"..c]=a.layout:getUIByName("Label_p"..c)
g.util.addLabelStroke(a["Label_p"..c],ccc3(00,00,00))
end
for d=1,6 do
a["Panel_qizi"..d]=a.layout:getUIByName("Panel_qizi"..d)
if d<=3 then
g.uiEffectUtil:playArmature("firstrideTX_cityred",nil,ccp(0,0),0,a["Panel_qizi"..d])
else
g.uiEffectUtil:playArmature("firstrideTX_cityblue",nil,ccp(0,0),0,a["Panel_qizi"..d])
end
end
for e=1,3 do
a["fight_armature"..e]=g.uiEffectUtil:playArmature("chengchizhengduoTX_tupiao","chengchizhengduoTX_jiaozhan",ccp(0,0),0,a["Panel_order"..e],0)
a["fight_armature"..e]:setAnchorPoint(ccp(0.5,0))
a["fight_armature"..e]:setVisible(false)
end
if not g.mainData.firstRideData.watch_room_id then
for f=1,3 do
a["Image_fangzhi"..f]=a.layout:getUIByName("Image_fangzhi"..f)
g.uiEffectUtil:playFloat(a["Image_fangzhi"..f],ccp(0,-20),ccp(0,20),1)
a["Panel_guangquan"..f]=a.layout:getUIByName("Panel_guangquan"..f)
g.uiEffectUtil:playArmature("firstrideTX_clickgroup",nil,ccp(0,0),0,a["Panel_guangquan"..f])
end
end
end
function initlayoutTwo(a)
a.layout=g.baseJsonUI:new("UI_first_ride_match2")
a:addChild(a.layout)
for b=1,4 do
a["Panel_order"..b]=a.layout:getUIByName("Panel_order"..b)
end
for c=1,4 do
a["Button_tower"..c]=a.layout:getUIByName("Button_tower"..c)
a["Label_p"..c]=a.layout:getUIByName("Label_p"..c)
g.util.addLabelStroke(a["Label_p"..c],ccc3(00,00,00))
end
for d=1,4 do
a["Panel_qizi"..d]=a.layout:getUIByName("Panel_qizi"..d)
if d<=2 then
g.uiEffectUtil:playArmature("firstrideTX_cityred",nil,ccp(0,0),0,a["Panel_qizi"..d])
else
g.uiEffectUtil:playArmature("firstrideTX_cityblue",nil,ccp(0,0),0,a["Panel_qizi"..d])
end
end
for e=1,2 do
a["fight_armature"..e]=g.uiEffectUtil:playArmature("chengchizhengduoTX_tupiao","chengchizhengduoTX_jiaozhan",ccp(0,0),0,a["Panel_order"..e],0)
a["fight_armature"..e]:setAnchorPoint(ccp(0.5,0))
a["fight_armature"..e]:setVisible(false)
end
if not g.mainData.firstRideData.watch_room_id then
for f=1,2 do
a["Image_fangzhi"..f]=a.layout:getUIByName("Image_fangzhi"..f)
g.uiEffectUtil:playFloat(a["Image_fangzhi"..f],ccp(0,-20),ccp(0,20),1)
a["Panel_guangquan"..f]=a.layout:getUIByName("Panel_guangquan"..f)
g.uiEffectUtil:playArmature("firstrideTX_clickgroup",nil,ccp(0,0),0,a["Panel_guangquan"..f])
end
end
end
function initBattleUnitInfo(a,b)
for c,d in ipairs(b.road)do
g.mainData.firstRideData:addStartInfo(d)
a:initHero(d)
a:setTaskBuff(d)
end
end
function setTaskBuff(a,b)
if b.buff then
sendNotification(g.firstRideConst.FIRST_RIDE_TASK_BUFF_TIME,{id=b.id,buff=b.buff})
end
end
_B(_M,"addTimer",3803)
function onTimer(a)
a:checkRouteHeroState()
a:checkLightVisible()
a:checkHeroTimer()
end
_B(_M,"removeTimer",2579)
function checkHeroTimer(a)sendNotification(g.firstRideConst.FIRST_RIDE_TASK_HERO_BUFF_TIME)end
function initFightArmature(a,b,c)
a["fight_armature"..b]:setPosition(c)
a["fight_armature"..b]:setVisible(true)
end
function removeFightArmature(a,b)a["fight_armature"..b]:setVisible(false)end
function checkRouteHeroState(a)
for b,c in ipairs(g.mainData.firstRideData.route_hero_data)do
if c.left[1]and c.right[1]then
local d=c.left[1]:getPositionX()
local e=c.left[1]:getPositionY()
local f=g.firstRideConst.FIRST_RIDE_ROUTE_LEN-math.abs(c.right[1]:getPositionX())
if f<=d+80 then
for h,i in ipairs(c.left)do
i:stopAllActions()
i.hero_move_len=i:getPositionX()
i.stop=true
end
for j,k in ipairs(c.right)do
k:stopAllActions()
k.hero_move_len=-k:getPositionX()
k.stop=true
end
a:initFightArmature(b,ccp(d+30,e+120))
end
end
end
end
function keepMove(a)
for b,c in ipairs(g.mainData.firstRideData.route_hero_data)do
local d=false
for e,f in ipairs(c.left)do
if f.stop==true then
f.stop=false
f:move()
d=true
end
end
for h,i in ipairs(c.right)do
if i.stop==true then
i.stop=false
i:move()
d=true
end
end
if d then
a:removeFightArmature(b)
end
end
end
function checkLightVisible(a)
local b=CCUserDefault:sharedUserDefault():getBoolForKey("firstRideAutoBattleOpen")
local c=g.mainData.firstRideData:getDbConfigData()
local d=g.timeManager:getServerTime()
local e=c.cd-(d-g.mainData.firstRideData.my_arrived_time)
e=math.max(0,e)
for f=1,3 do
if a["Panel_guangquan"..f]then
if g.mainData.firstRideData.startInfo[g.mainData.firstRideData.my_fr_uid]or b or e>0 then
a["Panel_guangquan"..f]:setVisible(false)
else
a["Panel_guangquan"..f]:setVisible(true)
end
end
if a["Image_fangzhi"..f]then
if g.mainData.firstRideData.startInfo[g.mainData.firstRideData.my_fr_uid]or b or e>0 then
a["Image_fangzhi"..f]:setVisible(false)
else
a["Image_fangzhi"..f]:setVisible(true)
end
end
end
end
function initHero(a,b)
local c=g.mainData.firstRideData:dealTransferIdToIndex(b.transferId,a.road_num)
local d=true
if a.road_num==3 and c>3 then
d=false
end
if a.road_num==2 and c>2 then
d=false
end
local e=FirstRideFightHero:new({hero_data=b,is_left=d,road_num=a.road_num,order_index=c})
a["Panel_order"..c]:addChild(e)
if a.road_num==3 then
if b.transferId==0 or b.transferId==3 then
if d then
table.insert(g.mainData.firstRideData.route_hero_data[1].left,e)
else
table.insert(g.mainData.firstRideData.route_hero_data[1].right,e)
end
end
if b.transferId==1 or b.transferId==4 then
if d then
table.insert(g.mainData.firstRideData.route_hero_data[2].left,e)
else
table.insert(g.mainData.firstRideData.route_hero_data[2].right,e)
end
end
if b.transferId==2 or b.transferId==5 then
if d then
table.insert(g.mainData.firstRideData.route_hero_data[3].left,e)
else
table.insert(g.mainData.firstRideData.route_hero_data[3].right,e)
end
end
end
if a.road_num==2 then
if b.transferId==0 or b.transferId==2 then
if d then
table.insert(g.mainData.firstRideData.route_hero_data[1].left,e)
else
table.insert(g.mainData.firstRideData.route_hero_data[1].right,e)
end
end
if b.transferId==1 or b.transferId==3 then
if d then
table.insert(g.mainData.firstRideData.route_hero_data[2].left,e)
else
table.insert(g.mainData.firstRideData.route_hero_data[2].right,e)
end
end
end
end
function arrivedScore(a,b)
local c=b.data.pos
local d=b.data.order_index
local e=FirstRideArrivedScore:new(b.data.score_buff)
e:setPosition(c)
a["Panel_order"..d]:addChild(e)
end
function onRoomPush(a,b)
if next(b.road)then
end
if next(b.touchdown)then
end
if b.transfer and next(b.transfer)then
a:initTransferHeroNum(b.transfer)
end
for c,d in ipairs(b.road)do
if d.uname then
g.mainData.firstRideData:addStartInfo(d)
a:initHero(d)
end
a:setTaskBuff(d)
end
if b.touchdown then
for e,f in ipairs(b.touchdown)do
sendNotification(g.firstRideConst.FIRST_RIDE_ARRIVED_NETWORK,f.id)
g.mainData.firstRideData:removeStartInfoById(f.id)
if f.id==g.mainData.firstRideData.my_fr_uid then
a:dealCd()
end
end
end
end
function autoBattle(a)
if g.mainData.firstRideData.watch_room_id then
return
end
local b=CCUserDefault:sharedUserDefault():getBoolForKey("firstRideAutoBattleOpen")
local c=CCUserDefault:sharedUserDefault():getBoolForKey("firstRideAutoNoCdOpen")
local d=g.mainData.firstRideData:getDbConfigData()
g.util.dump(b,"firstRideAutoBattleOpenfirstRideAutoBattleOpen")
g.util.dump(c,"firstRideAutoNoCdOpenfirstRideAutoNoCdOpen")
if not b then
return
end
if g.mainData.firstRideData.startInfo[a.my_fr_uid]then
return
end
local e=g.mainData.firstRideData:getTaskCdBuffLeftTime()
if e>0 then
g.util:performWithDelay(a,function()
if b then
local c=g.mainData.firstRideData:getRandomMyTransferId(a.road_num)
if a.proxy then
a.proxy:csJoin(c)
end
end
end,1)
return
end
local f=g.timeManager:getServerTime()
local h=d.cd-(f-g.mainData.firstRideData.my_arrived_time)
h=math.max(0,h)
if c and h>0 then
if g.mainData.userdata.gold>=d.gold_num_price then
a.proxy:csSubCd(function(...)
g.mainData.userdata:delGoldRecharge(d.gold_num_price)
g.mainData.firstRideData.my_arrived_time=0
if b then
local c=g.mainData.firstRideData:getRandomMyTransferId(a.road_num)
if a.proxy then
a.proxy:csJoin(c)
end
end
end)
else
g.alertSuspend:showAlert(lang("translate_3245"))
local i=g.timeManager:getServerTime()
local j=d.cd-(i-g.mainData.firstRideData.my_arrived_time)
j=math.max(0,j)
g.util.dump(j,"time_lefttime_lefttime_lefttime_left")
g.util:performWithDelay(a,function()
if b then
local c=g.mainData.firstRideData:getRandomMyTransferId(a.road_num)
if a.proxy then
a.proxy:csJoin(c)
end
end
end,j+1)
end
else
local k=g.timeManager:getServerTime()
local l=d.cd-(k-g.mainData.firstRideData.my_arrived_time)
l=math.max(0,l)
g.util.dump(l,"time_lefttime_lefttime_lefttime_left")
g.util:performWithDelay(a,function()
if b then
local c=g.mainData.firstRideData:getRandomMyTransferId(a.road_num)
if a.proxy then
a.proxy:csJoin(c)
end
end
end,l+1)
end
end
function subCD(a,b,c)
local d=g.mainData.firstRideData:getTaskCdBuffLeftTime()
if d>0 then
a.proxy:csJoin(b,function(...)
if a.route and c~="left"then
a.route:stopAllActions()
end
end)
return
end
local e=g.mainData.firstRideData:getDbConfigData()
local f=CCUserDefault:sharedUserDefault():getBoolForKey("firstRideAutoNoCdOpen")
if f and g.mainData.firstRideData.my_arrived_time~=0 then
if g.mainData.userdata.gold>=e.gold_num_price then
a.proxy:csSubCd(function(...)
g.mainData.userdata:delGoldRecharge(e.gold_num_price)
g.mainData.firstRideData.my_arrived_time=0
a.proxy:csJoin(b,function(...)
if a.route and c~="left"then
a.route:stopAllActions()
end
end)
end)
else
g.alertSuspend:showAlert(lang("translate_3245"))
end
else
a.proxy:csJoin(b,function(...)
if a.route and c~="left"then
a.route:stopAllActions()
end
end)
end
end
function onBattlePush(a,b)
local c={}
for d,e in pairs(b)do
c[d]=e
end
if not next(c)then
g.alertManager:showAlert(lang("translate_3290"),function()end,lang("friend_18"),nil,lang("friend_19"),lang("friend_20"))
return
end
sendNotification(g.firstRideConst.FIRST_RIDE_PLAYER_FIGHT,c)
end
function dealCd(a)
g.util:performWithDelay(a,function(...)
g.mainData.firstRideData.my_arrived_time=g.timeManager:getServerTime()
a:autoBattle()
end,1)
end
function addNoter(a)
a.proxy.network:regPushCallback("re.firstRide.room",function(b)a:onRoomPush(b)end)
a.proxy.network:regPushCallback("re.firstRide.battle",function(b)a:onBattlePush(b)end)
if not hasNotification(g.firstRideConst.FIRST_RIDE_DEATH_CLIENT,a)then
regNotification(g.firstRideConst.FIRST_RIDE_DEATH_CLIENT,a.dealCd,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_KEEP_MOVE,a)then
regNotification(g.firstRideConst.FIRST_RIDE_KEEP_MOVE,a.keepMove,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_AUTO_BATTLE_OPEN,a)then
regNotification(g.firstRideConst.FIRST_RIDE_AUTO_BATTLE_OPEN,a.autoBattle,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_ARRIVED_SCORE,a)then
regNotification(g.firstRideConst.FIRST_RIDE_ARRIVED_SCORE,a.arrivedScore,a)
end
end
function removeNoter(a)
a.proxy.network:removePushCallback("re.firstRide.room")
a.proxy.network:removePushCallback("re.firstRide.battle")
if hasNotification(g.firstRideConst.FIRST_RIDE_DEATH_CLIENT,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_DEATH_CLIENT,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_KEEP_MOVE,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_KEEP_MOVE,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_AUTO_BATTLE_OPEN,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_AUTO_BATTLE_OPEN,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_ARRIVED_SCORE,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_ARRIVED_SCORE,a)
end
end
function addFlashArm(a)a:loadRes()end
_B(_M,"createInstance",239)
function dispose(a)
a.join_time=0
a:removeTimer()
a:removeNoter()
a:resetBattleData()
a:removeRes()
super.dispose(a)
end end)
_R("game/modules/firstRide/compnent/FirstRideShopBtnComponent",function(...) module(...,seeall("lib.Class"),_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
FirstRideProxy=_RM"firstRide.FirstRideProxy"
function ctor(a,b)
super.ctor(a)
a.args=b
a.proxy=FirstRideProxy:ins()
a._timeLblAdapterPeriod=nil
a:initlayout()
a:initTimer()
end
function initlayout(a)
a._lb_shop_timenum=a.args["Label_shop_timenum"]
a._lb_shop_timenum_des=a.args["Label_shop_timenum_0"]
a._lb_shop_timebg=a.args["Image_shop_timebg"]
g.util.addLabelStroke(a._lb_shop_timenum,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_shop_timenum_des,ccc3(0,0,0))
a.placeLab=Label:create()
a.placeLab:setVisible(false)
a._lb_shop_timenum:addChild(a.placeLab)
a:setShopTime()
end
function initTimer(a)
local b=a.proxy:getPeriodFirstRide()
local c=b.left_time or 0
a:removeTimePeriod()
a._timeLblAdapterPeriod=LessTimeLabelAdapter:new()
a._timeLblAdapterPeriod:regInfo(a.placeLab,a._lessTimerChangeFuncPeriod,a,a._lessTimerCompletePeriod,a)
a._timeLblAdapterPeriod:setLessTime(c)
end
function setShopTime(a)
if not g.mainData.shopFirstRideData:checkShopIsOpen()then
a._lb_shop_timebg:setVisible(false)
a._lb_shop_timenum_des:setText(lang("ui_662"))
a._lb_shop_timenum_des:setColor(ccc3(0xff,0x0c,0))
return
end
a._lb_shop_timenum_des:setText(lang("ui_3723"))
a._lb_shop_timenum_des:setColor(ccc3(0x1f,0xff,0x0e))
a._lb_shop_timebg:setVisible(true)
a._lb_shop_timenum_des:setVisible(true)
local b=g.mainData.shopFirstRideData:shopEndTime()
local c=g.timeManager:getServerTime()
a._lb_shop_timenum:setText(g.timeUtil:getTimeString(b-c))
end
function _lessTimerChangeFuncPeriod(a,b)
a:setShopTime()
return(g.timeUtil:getDayTimeStringBySecond(b,true))
end
_B(_M,"_lessTimerCompletePeriod",178)
function timerComplete(a)a:initTimer()end
_B(_M,"removeTimePeriod",2122,"createInstance",239,"dispose",999) end)
_R("game/modules/firstRide/compnent/FirstRideSignHero",function(...) module(...,_SU"BaseUI",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
PlayerTitleIcon=_RU"PlayerTitleIcon"
_B(_M,"dispose",971)
function ctor(a)
super.ctor(a)
a.proxy=FirstRideProxy:ins()
a.spine=nil
a.playerTitle=nil
a:_initLayout()
a:refreshUI()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_roommember_main")
a:addChild(a.panel)
a.Panel_title=a.panel:getUIByName("Panel_title")
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_zhanli=a.panel:getUIByName("Label_zhanli")
a.Panel_hero=a.panel:getUIByName("Panel_hero")
a.Image_ready=a.panel:getUIByName("Image_ready")
a.Image_ready_not=a.panel:getUIByName("Image_ready_not")
end
function refreshBtn(a)
local b=g.mainData.firstRideData:firstRidePlayerState()
if b==g.firstRideConst.FIRST_RIDE_SIGNED_SINGLE then
a.Image_ready:setVisible(true)
a.Image_ready_not:setVisible(false)
else
a.Image_ready:setVisible(false)
a.Image_ready_not:setVisible(true)
end
end
function refreshUI(a,b)
a:_removeHeroSpine()
local c=g.mainData.herosData:getMajorHeroInfo()
a.Label_name:setText(string.format("%s.s%s",g.mainData.userdata.uname,g.mainData.userdata.server_id%10000))
a.Label_zhanli:setText(string.format(lang("translate_2762"),g.mainData.userdata.fc))
a:addPlayerTitle()
a:refreshPlayerTitle(c)
a.spine=g.spineSpriteManager:getLihuiSprite(c:getLihuiId())
a.Panel_hero:addChild(a.spine)
a.spine:setBgVisible(true)
a.spine:setScale(0.8)
a.spine:getSprite():playAnimation(g.spineConst.LIHUI,true)
end
function addPlayerTitle(a)
a.playerTitle=PlayerTitleIcon:new()
a.Panel_title:addChild(a.playerTitle)
end
function refreshPlayerTitle(a,b)
local c
if b then
c={id=b:getTitle(),size=2}
else
c={}
end
a.playerTitle:setData(c)
end
_B(_M,"_removePlayerTitle",4082,"_removeHeroSpine",4083,"createInstance",239) end)
_R("game/modules/firstRide/compnent/FirstRideTaskCompnent",function(...) module(...,_SU"BaseUI",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
_B(_M,"ctor",4125,"_addNote",2,"_removeNote",2)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_first_ride_task_jifencell")
a:addChild(a.layout)
a.layout:addEvent(a:createTabEvent())
a.layout:addTouchBeginSoundMap(a:createTabSound())
a.Image_jifen=a.layout:getUIByName("Image_jifen")
a.Label_jifen_num=a.layout:getUIByName("Label_jifen_num")
end
function setData(a,b,c,d)
a._type=b
a._info_data=d
if b=="score"then
a.Image_jifen:loadTexture(string.format("%s%s.png",g.resPathConst.UiSource,"first_ride/firstride_buff_jifen"))
a.Image_jifen:setScale(0.5)
a.Label_jifen_num:setText(g.util.dealNumToQianStr(c))
end
if b=="buff"then
a.Image_jifen:loadTexture(string.format("%s%s.png",g.resPathConst.UiSource,"first_ride/firstride_buff_"..c[1]))
a.Image_jifen:setScale(0.5)
a.Label_jifen_num:setText(g.util.dealNumToQianStr(c[3]).."s")
end
a.layout:setSize(CCSizeMake(a.layout:getSize().width,a.layout:getSize().height))
a:setSize(CCSizeMake(a.layout:getSize().width,a.layout:getSize().height))
end
_B(_M,"onClick",3592)
function createTabEvent(a)
local b={}
b["Image_jifen"]=function()a:onClick()end
return b
end
function createTabSound(a)
local b={}
b["Image_jifen"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"createInstance",239,"dispose",972) end)
_R("game/modules/firstRide/compnent/FirstRideTaskCompnentExt",function(...) module(...,_SU"BaseUI",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
_B(_M,"ctor",4125,"_addNote",2,"_removeNote",2)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_first_ride_task_buffcell")
a:addChild(a.layout)
a.layout:addEvent(a:createTabEvent())
a.layout:addTouchBeginSoundMap(a:createTabSound())
a.Image_jifen=a.layout:getUIByName("Image_reward")
a.Label_jifen_num=a.layout:getUIByName("Label_reward_num")
end
function setData(a,b,c,d)
a._type=b
a._info_data=d
if b=="score"then
a.Image_jifen:loadTexture(string.format("%s%s.png",g.resPathConst.UiSource,"first_ride/firstride_buff_jifen"))
a.Image_jifen:setScale(0.83)
a.Label_jifen_num:setText(g.util.dealNumToQianStr(c))
g.util.addLabelStrokeHex(a.Label_jifen_num,"000000",1)
end
if b=="buff"then
a.Image_jifen:loadTexture(string.format("%s%s.png",g.resPathConst.UiSource,"first_ride/firstride_buff_"..c[1]))
a.Image_jifen:setScale(0.83)
a.Label_jifen_num:setText(g.util.dealNumToQianStr(c[3]).."s")
g.util.addLabelStrokeHex(a.Label_jifen_num,"000000",1)
end
a.layout:setSize(CCSizeMake(a.layout:getSize().width,a.layout:getSize().height))
a:setSize(CCSizeMake(a.layout:getSize().width,a.layout:getSize().height))
end
_B(_M,"onClick",3592)
function createTabEvent(a)
local b={}
b["Image_reward"]=function()a:onClick()end
return b
end
function createTabSound(a)
local b={}
b["Image_reward"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"createInstance",239,"dispose",972) end)
_R("game/modules/firstRide/compnent/FirstRideTaskIcon",function(...) module(...,_SU"BaseUI",_PS)
ColorMap={
[g.itemQualityConst.ITEN_QUALITY_WHITE]="gameImage/frame/frame_1.png",
[g.itemQualityConst.ITEN_QUALITY_GREEN]="gameImage/frame/frame_2.png",
[g.itemQualityConst.ITEN_QUALITY_BLUE]="gameImage/frame/frame_3.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="gameImage/frame/frame_4.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="gameImage/frame/frame_5.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="gameImage/frame/frame_6.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="gameImage/frame/frame_7.png"
}
_B(_M,"dispose",1638,"removeIcon",4445)
function ctor(a,b,...)
super.ctor(a,b,...)
a._quality_icon=ImageView:create()
a._quality_icon:ignoreAnchorPointForPosition(false)
a._quality_icon:setAnchorPoint(ccp(0,0))
a:addChild(a._quality_icon)
a._icon=ImageView:create()
a._icon:ignoreAnchorPointForPosition(false)
a._icon:setAnchorPoint(ccp(0,0))
a._icon:setScale(0.75)
a._icon:setPosition(ccp(5,5))
a:addChild(a._icon)
end
function setItemInfo(a,b,c)
local d=c or g.itemQualityConst.ITEN_QUALITY_ORANGE
a._quality_icon:loadTexture(ColorMap[d])
a._icon:loadTexture(string.format("%s%s.png",g.resPathConst.UiSource,"first_ride/"..b))
local e=a._quality_icon:getSize()
a:setSize(e)
end
_B(_M,"createInstance",199) end)
_R("game/modules/firstRide/compnent/FirstRideTaskTips",function(...) module(...,_SU"BaseUI",_PS)
FirstRideTaskIcon=_RM"firstRide.compnent.FirstRideTaskIcon"
_closeCb=nil
_closeCbParam=nil
_B(_M,"createInstance",239)
function ctor(a,b,...)
super.ctor(a,b)
a._closeCb=b.closeCb
a._closeCbParam=b.closeCbParam
a:_initLayout(b.data)
end
_B(_M,"_initLayout",7514,"createTabEvent",2978,"createTabSound",1932)
function setItemInfo(a,b)
local c=b.task_reward_buff[1][1]
local d=g.mainData.firstRideData:getDbConfigData()
local e=d["buff_"..c]
a.lb_name:setText(e[1][1])
a.lb_info:setText(e[1][2])
a.lb_own:setVisible(false)
a.lb_num:setVisible(false)
a:addItemIcon(b.icon)
end
function addItemIcon(a,b)
if a.icon_task==nil then
a.icon_task=FirstRideTaskIcon:new()
a.icon_task:setAnchorPoint(CCPoint(0,0))
a.img_icon:addChild(a.icon_task)
a.icon_task:setItemInfo(b)
else
a.img_icon:removeChild(a.icon_task)
a.icon_task=nil
a:addItemIcon(b)
end
end
_B(_M,"dispose",224) end)
_R("game/modules/firstRide/compnent/FirstRideTaskTipsPopPanel",function(...) module(...,_SU"BasePanel",_PS)
FirstRideTaskTips=_RM"firstRide.compnent.FirstRideTaskTips"
function ctor(a,b,c)
super.ctor(a,b,c)
a.data=c.data
a:_initLayout(a.data)
end
function _initLayout(a,b)
local c=FirstRideTaskTips:new({data=b,closeCb=a.close,closeCbParam=a})
local d=c:getSize()
c:setPosition(ccp((g.config.fixSize.width-d.width)*0.5,(g.config.fixSize.height-d.height)*0.5))
a:addWidget(c)
a:setOutSideClose(true)
end
_B(_M,"dispose",224)
function getName(a)return g.panelNameConst.firstRideTaskTipsPopPanel end end)
_R("game/modules/firstRide/main/FirstRideCheerPanel",function(...) module(...,_SU"BasePanel",_PS)
FirstRidePeriodTimeCompnent=_RM"firstRide.compnent.FirstRidePeriodTimeCompnent"
FirstRideShopBtnComponent=_RM"firstRide.compnent.FirstRideShopBtnComponent"
FirstRideChatBtnComponent=_RM"firstRide.compnent.FirstRideChatBtnComponent"
FirstRideRankBtnComponent=_RM"firstRide.compnent.FirstRideRankBtnComponent"
FirstRideProxy=_RM"firstRide.FirstRideProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
UIEffectUtil=_RU"UIEffectUtil"
function getName(a)return g.panelNameConst.firstRideCheerPanel end
function dispose(a)
if a.shopBtnComponent then a.shopBtnComponent:dispose()end
if a.chatBtnComponent then a.chatBtnComponent:dispose()end
if a.rankBtnComponent then a.rankBtnComponent:dispose()end
a:removeTimeCompnent()
a:_removeHeroArmature()
a:_removeNote()
a:removeRes()
if a.motion_id then
g.assetManager:removeHeroRes(a.motion_id)
end
super.dispose(a)
end
function _addNote(a)
if not hasNotification(g.firstRideConst.FIRST_RIDE_PERIOD_CHANGE,a)then
regNotification(g.firstRideConst.FIRST_RIDE_PERIOD_CHANGE,a.periodChange,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_ENCOURAGE_COUNTRY_CHANGE,a)then
regNotification(g.firstRideConst.FIRST_RIDE_ENCOURAGE_COUNTRY_CHANGE,a.refreshCheerCountry,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_ENCOURAGE_PERSON_CHANGE,a)then
regNotification(g.firstRideConst.FIRST_RIDE_ENCOURAGE_PERSON_CHANGE,a.refreshCheerPerson,a)
end
end
function _removeNote(a)
if hasNotification(g.firstRideConst.FIRST_RIDE_PERIOD_CHANGE,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_PERIOD_CHANGE,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_ENCOURAGE_COUNTRY_CHANGE,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_ENCOURAGE_COUNTRY_CHANGE,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_ENCOURAGE_PERSON_CHANGE,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_ENCOURAGE_PERSON_CHANGE,a)
end
end
function loadRes(a)
g.assetManager:loadRes("firstride/firstrideTX_readyBg")
g.assetManager:loadRes("common/qizhiTX_qun")
g.assetManager:loadRes("common/qizhiTX_wuguo")
g.assetManager:loadRes("common/qizhiTX_shuguo")
g.assetManager:loadRes("common/qizhiTX_weiguo")
end
function removeRes(a)
g.assetManager:removeRes("firstride/firstrideTX_readyBg")
g.assetManager:removeRes("common/qizhiTX_qun")
g.assetManager:removeRes("common/qizhiTX_wuguo")
g.assetManager:removeRes("common/qizhiTX_shuguo")
g.assetManager:removeRes("common/qizhiTX_weiguo")
end
_B(_M,"addFlashArm",4598,"periodChange",1413)
function ctor(a,b,c)
super.ctor(a,b,c)
a.args=c
a.motion_id=nil
a.armature=nil
a.proxy=FirstRideProxy:ins()
a:_addNote()
a:_initLayout()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_charge")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a._panel_time=a.panel:getUIByName("Panel_time")
a._image_left1=a.panel:getUIByName("Image_left1")
a._image_left2=a.panel:getUIByName("Image_left2")
a._image_right1=a.panel:getUIByName("Image_right1")
a._image_right2=a.panel:getUIByName("Image_right2")
a._image_country1=a.panel:getUIByName("Image_country1")
a._image_country2=a.panel:getUIByName("Image_country2")
a._panel_qizi1=a.panel:getUIByName("Panel_qizi1")
a._panel_qizi2=a.panel:getUIByName("Panel_qizi2")
a._panel_hero=a.panel:getUIByName("Panel_11")
a._label_name=a.panel:getUIByName("Label_name")
g.util.addLabelStrokeHex(a._label_name,"0a5e63")
a._button_country=a.panel:getUIByName("Button_country")
a._button_person=a.panel:getUIByName("Button_person")
a.Button_view=a.panel:getUIByName("Button_view")
a:addSpineEffect()
a:addFlashArm()
a:initShopBtnComponent()
a:initChatBtnComponent()
a:initRankBtnComponent()
end
function addSpineEffect(a)
a.panel:getUIByName("Image_charge1"):setVisible(false)
local b=a.panel:getUIByName("Panel_effect1")
local c=g.spineSpriteManager:getEffectSprite("zhuweijiemian_1","zhuweijiemian_1")
b:addChild(c)
c:playAnimation("LIHUI",true)
a.panel:getUIByName("Image_charge2"):setVisible(false)
local d=a.panel:getUIByName("Panel_effect2")
local e=g.spineSpriteManager:getEffectSprite("zhuweijiemian_2","zhuweijiemian_2")
d:addChild(e)
e:playAnimation("LIHUI",true)
end
_B(_M,"showFinished",4245)
function dataReady(a)
if g.mainData.firstRideData.watch_room_id or g.mainData.firstRideData.info.my_final==false then
a.Button_view:setTitleText(lang("ui_3196"))
else
a.Button_view:setTitleText(lang("solo_zyl_1"))
end
a:initVs()
a:refreshPanel()
a:judgeMyRankPanel()
a:panelReady()
end
function judgeMyRankPanel(a)
if g.mainData.firstRideData.watch_room_id then
return
end
if a.args~="rank"or(not a.proxy:getInfo().isEnrolled)then
return
end
g.util:performWithDelay(a,function(...)
a.proxy:getMyRankAfterBattle(function(a)
a.stage="fight"
g.moduleManager.open(g.panelNameConst.firstRideAfterBattlePanel,a)
end)
end,1)
end
function initVs(a)
local b=a.proxy:getInfo()
local c=g.mainData.firstRideData:getDbConfigData()
local d=c.national_id
g.util.dump(b.vs,"vsvsvsvsvsvsvsvs")
if not b.vs.left.country then
return
end
local e=b.vs.left.country[1]
local f=b.vs.left.country[2]
local h=b.vs.right.country[1]
local i=b.vs.right.country[2]
a._image_left1:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_%s.png",d[e][3]))
a._image_left2:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_%s.png",d[f][3]))
a._image_right1:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_%s.png",d[h][3]))
a._image_right2:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_%s.png",d[i][3]))
end
function refreshPanel(a)a:refreshCheerCountry()a:refreshCheerPerson()end
function refreshCheerCountry(a)
local b=a.proxy:getInfo()
local c=g.mainData.firstRideData:getDbConfigData()
local d=c.national_id
if b.cheerInfo and b.cheerInfo.country and next(b.cheerInfo.country)then
a._panel_qizi1:setVisible(true)
a._panel_qizi2:setVisible(true)
a._button_country:setVisible(false)
a._country_armature_1=a:removeCountryEffect(a._country_armature_1)
local e=g.firstRideConst.FIRST_RIDE_ENCOURAGE_EFFECT_TAB[d[b.cheerInfo.country[1]][3]]
a._country_armature_1=UIEffectUtil:playArmature(e,nil,ccp(0,0),1,a._panel_qizi1,1)
a._country_armature_1:setScale(0.6)
a._country_armature_1:setAnchorPoint(CCPoint(0.5,0))
a._country_armature_2=a:removeCountryEffect(a._country_armature_2)
local f=g.firstRideConst.FIRST_RIDE_ENCOURAGE_EFFECT_TAB[d[b.cheerInfo.country[2]][3]]
a._country_armature_2=UIEffectUtil:playArmature(f,nil,ccp(0,0),1,a._panel_qizi2,1)
a._country_armature_2:setScale(0.6)
a._country_armature_2:setAnchorPoint(CCPoint(0.5,0))
else
a._panel_qizi1:setVisible(false)
a._panel_qizi2:setVisible(false)
a._button_country:setVisible(true)
end
end
function refreshCheerPerson(a)
local b=a.proxy:getInfo()
if b.cheerInfo and b.cheerInfo.person and next(b.cheerInfo.person)then
a._panel_hero:setVisible(true)
a._button_person:setVisible(false)
a._label_name:setText(string.format("%s.s%s",b.cheerInfo.person.name,b.cheerInfo.person.serverId%10000))
a:addArmature()
else
a._panel_hero:setVisible(false)
a._button_person:setVisible(true)
a:_removeHeroArmature()
end
end
function addArmature(a)
a:_removeHeroArmature()
a.motion_id=a.proxy:getMotionId(a.proxy:getInfo().cheerInfo.person)
g.assetManager:loadRoleRes(a.motion_id)
local b={type=g.modelConst.MT_NPC,motion_id=a.motion_id,npcData={}}
a.armature=g.actionDisplayManager:creatActionSprite(b)
a.armature:setPosition(ccp(0,0))
a.armature:setScale(1)
a._panel_hero:addNode(a.armature)
end
_B(_M,"_removeHeroArmature",4080,"initTimeCompnent",3207,"removeTimeCompnent",3193,"setMenuOutSideClose",7588,"clearMenuRootLayout",2234)
function cheerCountry(a)
local b=a.proxy:getPeriodFirstRide()
if b.period~=g.firstRideConst.FIRST_RIDE_PERIOD_CHEER then
g.alertSuspend:showAlert(lang("translate_3294"))
return
end
g.moduleManager.open(g.panelNameConst.firstRideEncouragePanel,1)
end
function cheerPerson(a)
local b=a.proxy:getPeriodFirstRide()
if b.period~=g.firstRideConst.FIRST_RIDE_PERIOD_CHEER then
g.alertSuspend:showAlert(lang("translate_3294"))
return
end
g.moduleManager.open(g.panelNameConst.firstRideEncouragePanel,2)
end
_B(_M,"onShop",4354,"onChat",7627,"initShopBtnComponent",5651)
function enterRoom(a)
local b=a.proxy:getPeriodFirstRide()
local c=g.mainData.firstRideData:firstRidePlayerState()
local d=a.proxy:getInfo().isEnrolled
if b.period==g.firstRideConst.FIRST_RIDE_PERIOD_CHEER then
g.tipsManager:showTextTips(lang("translate_3241"))
elseif b.period==g.firstRideConst.FIRST_RIDE_PERIOD_FINAL then
if not d or(not a.proxy:getInfo().my_final)then
a.proxy:goWatch()
end
end
end
_B(_M,"initChatBtnComponent",4289,"initRankBtnComponent",4290)
function refreshPower(a)
local b=function()
g.alertSuspend:showAlert(lang("translate_3255"))
end
a.proxy:updateFightForce(b)
end
_B(_M,"btnBuzhen",1728,"removeCountryEffect",2991)
function _creatEventTb(a)
local b={}
b.Button_close=function()a:close()end
b.Button_zhenrong=function()a:btnBuzhen()end
b.Button_gengxin=function()a:refreshPower()end
b.Button_view=function()a:enterRoom()end
b.Button_country=function()a:cheerCountry()end
b.Button_person=function()a:cheerPerson()end
b.Button_fenzu=function(...)g.moduleManager.open(g.panelNameConst.crossServicedivPanel,3)end
b.Button_formation=function(...)g.moduleManager.open(g.panelNameConst.introductionPanel,89)end
b.Button_shop=function(...)a:onShop()end
b.Button_chat=function(...)a:onChat()end
b.Button_paihang=function(...)g.moduleManager.open(g.panelNameConst.firstRideRankPanel)end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_close=g.soundConst.SOUND_UI_NORMAL_BACK
b.Button_zhenrong=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_gengxin=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_view=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_fenzu=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_country=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_person=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_formation=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_shop=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_chat=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_paihang=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/firstRide/main/FirstRideFightPanel",function(...) module(...,_SU"BasePanel",_PS)
QuickWindow=_RM"quicken.QuickWindow"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
FirstRidePeriodTimeCompnent=_RM"firstRide.compnent.FirstRidePeriodTimeCompnent"
FirstRideShopBtnComponent=_RM"firstRide.compnent.FirstRideShopBtnComponent"
FirstRideRankBtnComponent=_RM"firstRide.compnent.FirstRideRankBtnComponent"
FirstRideChatBtnComponent=_RM"firstRide.compnent.FirstRideChatBtnComponent"
FirstRideFightTimeCompnent=_RM"firstRide.compnent.FirstRideFightTimeCompnent"
FirstRideFightKillCompnent=_RM"firstRide.compnent.FirstRideFightKillCompnent"
FirstRideRoute=_RM"firstRide.compnent.FirstRideRoute"
FirstRideProxy=_RM"firstRide.FirstRideProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function getName(a)return g.panelNameConst.firstRideFightPanel end
function dispose(a)
if a.shopBtnComponent then a.shopBtnComponent:dispose()end
if a.rankBtnComponent then a.rankBtnComponent:dispose()end
if a.chatBtnComponent then a.chatBtnComponent:dispose()end
a:removeTimer()
a:removeKillEffect()
a:removeFightRoute()
a:removeTimeCompnent()
a:removeReadyTimePeriod()
a:_removeNote()
a:resetResourceData()
a.login_result=nil
g.mainData.firstRideData.kill_tab={}
g.mainData.firstRideData.watch_room_id=nil
a:resetRouteData()
a:leaveRoom()
a:timeScaleRefresh()
super.dispose(a)
end
function resetRouteData(a)
g.mainData.firstRideData.route_hero_data={
[1]={
left={},
right={},
},
[2]={
left={},
right={},
},
[3]={
left={},
right={},
},
}
end
_B(_M,"addTimer",3804)
function onTimer(a)
local b=g.mainData.firstRideData:getTaskCdBuffLeftTime()
local c=g.timeManager:getServerTime()
local d=g.mainData.firstRideData:getDbConfigData()
local e=d.cd-(c-g.mainData.firstRideData.my_arrived_time)
e=math.max(0,e)
if b>0 then
g.mainData.firstRideData.my_arrived_time=0
a.Image_black2:setVisible(false)
a.Label_cd:setVisible(false)
return
end
if e>0 then
a.Label_cd:setVisible(true)
a.Image_black2:setVisible(true)
a.Label_cd:setText(g.timeUtil:getTimeMinuteString(e,true))
else
g.mainData.firstRideData.my_arrived_time=0
a.Image_black2:setVisible(false)
a.Label_cd:setVisible(false)
end
end
_B(_M,"removeTimer",2579,"timeScaleClose",4234,"timeScaleRefresh",7126)
function _addNote(a)
if not hasNotification(g.firstRideConst.FIRST_RIDE_TASK_CHANGE,a)then
regNotification(g.firstRideConst.FIRST_RIDE_TASK_CHANGE,a.refreshTaskRp,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_REMOVE_KILL,a)then
regNotification(g.firstRideConst.FIRST_RIDE_REMOVE_KILL,a.removeKillEffect,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_KILL,a)then
regNotification(g.firstRideConst.FIRST_RIDE_KILL,a.killEvent,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_PERIOD_CHANGE,a)then
regNotification(g.firstRideConst.FIRST_RIDE_PERIOD_CHANGE,a.periodChange,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_BATTLE_NETWORK_CLOSE,a)then
regNotification(g.firstRideConst.FIRST_RIDE_BATTLE_NETWORK_CLOSE,a.onClosedEvent,a)
end
if not hasNotification(g.noteConst.NETWORK_CLOSE,a)then
regNotification(g.noteConst.NETWORK_CLOSE,a.onClosedEvent,a)
end
if not hasNotification(g.noteConst.NOTE_BACKTO_GAME,a)then
regNotification(g.noteConst.NOTE_BACKTO_GAME,a.backToGame,a)
end
end
function _removeNote(a)
if hasNotification(g.firstRideConst.FIRST_RIDE_TASK_CHANGE,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_TASK_CHANGE,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_REMOVE_KILL,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_REMOVE_KILL,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_KILL,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_KILL,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_PERIOD_CHANGE,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_PERIOD_CHANGE,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_BATTLE_NETWORK_CLOSE,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_BATTLE_NETWORK_CLOSE,a)
end
if hasNotification(g.noteConst.NETWORK_CLOSE,a)then
removeNotification(g.noteConst.NETWORK_CLOSE,a)
end
if hasNotification(g.noteConst.NOTE_BACKTO_GAME,a)then
removeNotification(g.noteConst.NOTE_BACKTO_GAME,a)
end
end
_B(_M,"backToGame",1413)
function periodChange(a)
g.moduleManager.forceCloseAllPanel()
g.firstRideManager:openMainPanel("rank")
end
function ctor(a,b,c)
super.ctor(a,b,c)
a.args=c
a:timeScaleClose()
g.mainData.firstRideData.kill_tab={}
a:resetRouteData()
a._time_compnent=nil
a.kill_compnent=nil
a.route=nil
a.timer=nil
a.login_result=nil
a._timeLblAdapterPeriod=nil
a.proxy=FirstRideProxy:ins()
end
function initResourceUI(a)
a._resourcesUI=ResourcesFreeCombineUI:new()
a._resourcesUI:regInfo({g.priceTypeConst.GOLD},nil,true)
a.panel:addChild(a._resourcesUI)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_main_bg")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a._panel_time=a.panel:getUIByName("Panel_time")
a._panel_route=a.panel:getUIByName("Panel_5")
a.Panel_timelast=a.panel:getUIByName("Panel_timelast")
a.Label_timelast2=a.panel:getUIByName("Label_timelast2")
a.Label_cd=a.panel:getUIByName("Label_cd")
a.Image_black2=a.panel:getUIByName("Image_black2")
a.Image_redpoint=a.panel:getUIByName("Image_redpoint")
a.Image_redpoint:setVisible(false)
g.util.addLabelStrokeHex(a.Label_cd,"942b02")
a.Label_cd:setVisible(false)
a.Image_black2:setVisible(false)
a.Label_num=a.panel:getUIByName("Label_num")
g.util.addLabelStrokeHex(a.Label_num,"942b02")
a:initShopBtnComponent()
a:initRankBtnComponent()
a:initChatBtnComponent()
a.Button_task=a.panel:getUIByName("Button_task")
end
function initReadyTimer(a)
local b=g.mainData.firstRideData:getBattleReadyTime()
if b<=0 then
a.Panel_timelast:setVisible(false)
return
end
a.Panel_timelast:setVisible(true)
a.Label_timelast2:setText(g.timeUtil:getDayTimeStringBySecond(b,true))
a:removeReadyTimePeriod()
a._timeLblAdapterPeriod=LessTimeLabelAdapter:new()
a._timeLblAdapterPeriod:regInfo(a.Label_timelast2,a._lessTimerChangeFuncPeriod,a,a._lessTimerCompletePeriod,a)
a._timeLblAdapterPeriod:setLessTime(b)
end
_B(_M,"_lessTimerChangeFuncPeriod",1612,"_lessTimerCompletePeriod",178,"removeReadyTimePeriod",2122)
function timerComplete(a)a.Panel_timelast:setVisible(false)end
function showFinished(a)
if a.args=="init"then
a:initNetWork()
return
end
a.proxy:checkDataAvialable(function(...)
a:initNetWork()
end)
end
function closeFightPanel(a)
g.mainData.firstRideData.watch_room_id=nil
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.firstRideFightPanel)then
g.moduleManager.close(g.panelNameConst.firstRideFightPanel)
end
end
function initNetWork(a)
local b=function(b)
if b=="team"then
local c=function()
a:closeFightPanel()
end
g.alertSuspend:showAlert(lang("translate_3242"))
return
end
a.proxy.network.mToken="0"
a.login_result=a.proxy.network:connect(b.ip,b.port)
a:login()
end
a.proxy:getFirstRideBattleHost(b)
end
function login(a)
if(a.login_result)then
local b=function(b,c)
g.util.dump(b,"retretretretretret")
if b=="stage"then
local d=function()
a:closeFightPanel()
end
g.alertSuspend:showAlert(lang("translate_3243"))
return
end
if b=="fail"then
local e=function()
a:closeFightPanel()
end
g.alertSuspend:showAlert(lang("translate_3244"))
return
end
if b=="ok"then
a:enterRoom()
end
end
a.proxy:loginFirstRideBattle(b)
else
g.alertSuspend:showAlert(lang("login_14"))
end
end
function enterRoom(a)
a.proxy:csEnterRoom(function(...)
local b=g.mainData.firstRideData:getPeriodFirstRide()
local c=g.mainData.firstRideData:firstRidePlayerState()
if c==g.firstRideConst.FIRST_RIDE_SIGNED_SINGLE or c==g.firstRideConst.FIRST_RIDE_SIGNED_GROUP then
a.proxy:csGetRoomInfo(function(b)
a:dataReady(b)
end)
else
if b.period==g.firstRideConst.FIRST_RIDE_PERIOD_FIGHT or b.period==g.firstRideConst.FIRST_RIDE_PERIOD_FINAL then
a.proxy:csGetRoomInfo(function(b)
a:dataReady(b)
end)
end
end
end)
end
function leaveRoom(a)
local b=a.proxy.network
a.proxy:csLeaveRoom(function(...)
if b then
b:close()
end
end)
end
function dataReady(a,b)
a:initArrivedData()
a:initResourceData(b)
a:_initLayout()
a:_addNote()
a:initReadyTimer()
a:initTimeCompnent(b)
a:addFightRoute(b)
a:addTimer()
a:refreshTaskRp()
a:dealNotPlayer()
a:panelReady()
a:initResourceUI()
end
function dealNotPlayer(a)
if g.mainData.firstRideData.watch_room_id then
a.Button_task:setVisible(false)
end
end
function initArrivedData(a)
g.mainData.firstRideData.my_arrived_time=a.proxy:getInfo().out_time or 0
end
function initResourceData(a,b)
local c=a.proxy:getPeriodFirstRide()
g.mainData.firstRideData.init_resource=b.resource
if c.period==g.firstRideConst.FIRST_RIDE_PERIOD_FIGHT then
g.mainData.firstRideData.info.vs=b.vs
end
end
function resetResourceData(a)g.mainData.firstRideData.init_resource=nil end
function addFightRoute(a,b)a.route=FirstRideRoute:new(b)a._panel_route:addChild(a.route)end
function removeFightRoute(a)
if a.route then
a.route:dispose()
a.route:removeFromParentAndCleanup(true)
a.route=nil
end
end
function initTimeCompnent(a)
if not a._time_compnent then
a._time_compnent=FirstRideFightTimeCompnent:new()
a._panel_time:addChild(a._time_compnent)
end
end
_B(_M,"removeTimeCompnent",3193)
function killEvent(a,b)
local c=b.data
table.insert(g.mainData.firstRideData.kill_tab,c)
a:killEffect()
end
function killEffect(a)
if not next(g.mainData.firstRideData.kill_tab)then
return
end
if not a.kill_compnent then
a.kill_compnent=FirstRideFightKillCompnent:new()
a._panel_time:addChild(a.kill_compnent)
end
end
function killEffectChange(a)a:removeKillEffect()a:killEffect()end
function removeKillEffect(a)
if a.kill_compnent then
a.kill_compnent:dispose()
a.kill_compnent:removeFromParentAndCleanup(true)
a.kill_compnent=nil
end
end
_B(_M,"onClosedEvent",4704,"setMenuOutSideClose",7588,"clearMenuRootLayout",2234)
function clearCd(a)
if g.mainData.firstRideData.watch_room_id then
g.alertSuspend:showAlert(lang("translate_3295"))
return
end
if g.mainData.firstRideData.my_arrived_time<=0 then
g.alertSuspend:showAlert(lang("translate_3296"))
return
end
if g.mainData.firstRideData.startInfo[g.mainData.firstRideData.my_fr_uid]then
g.alertSuspend:showAlert(lang("translate_3297"))
return
end
local b=g.mainData.firstRideData:getDbConfigData()
local c=function(...)
if g.mainData.userdata.gold>=b.gold_num_price then
a.proxy:csSubCd(function(...)
g.mainData.userdata:delGoldRecharge(b.gold_num_price)
g.mainData.firstRideData.my_arrived_time=0
if a.route then
a.route:stopAllActions()
a.route:autoBattle()
end
end)
else
g.alertSuspend:showAlert(lang("translate_3245"))
end
end
local d={sureCb=c,tip1=string.format(lang("translate_3298"),b.gold_num_price),spendNum=b.gold_num_price}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,d)
end
function allbrowsing(a)
if g.mainData.firstRideData.watch_room_id then
g.alertSuspend:showAlert(lang("translate_3299"))
return
end
a.proxy:getBuffRecord(function(...)
g.moduleManager.open(g.panelNameConst.firstRideAllbrowsingPanel)
end)
end
function clickBattleSet(a)
if g.mainData.firstRideData.watch_room_id then
g.alertSuspend:showAlert(lang("translate_3300"))
return
end
g.moduleManager.open(g.panelNameConst.firstRideBattleSetPanel)
end
function onTask(a)g.moduleManager.open(g.panelNameConst.firstRideTaskPanel)end
function refreshTaskRp(a)
a.Image_redpoint:setVisible(g.mainData.firstRideData:checkTaskHasCanReceive())
end
function _creatEventTb(a)
local b={}
b.Button_close=function()a:close()end
b.Button_set=function()a:clickBattleSet()end
b.Button_guwu=function()a:allbrowsing()end
b.Button_clearcd=function()a:clearCd()end
b.Button_preview=function()g.moduleManager.open(g.panelNameConst.introductionPanel,89)end
b.Button_shop=function()a:onShop()end
b.Button_paihang=function()g.moduleManager.open(g.panelNameConst.firstRideRankPanel)end
b.Button_chat=function(...)a:onChat()end
b.Button_zhanbao=function()
a.proxy:getReportInfo(function(a)
if a=="room"then
g.alertSuspend:showAlert(lang("translate_3301"))
return
elseif a=="stage"then
return
end
g.mainData.firstRideData:setReportList(a)
g.moduleManager.open(g.panelNameConst.firstRideReportPanel)
end)
end
b.Button_task=function(...)a:onTask()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_close=g.soundConst.SOUND_UI_NORMAL_BACK
b.Button_set=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_guwu=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_clearcd=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_preview=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_shop=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_paihang=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_chat=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_zhanbao=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_task=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"initShopBtnComponent",5651,"initRankBtnComponent",4290)
function initChatBtnComponent(a)
local b={
Image_redDot=a.panel:getUIByName("Image_chat_red"),
}
a.chatBtnComponent=FirstRideChatBtnComponent:new(b)
a.panel:addChild(a.chatBtnComponent)
end
_B(_M,"onChat",7627,"onShop",4354)
function backPanel(a)super.backPanel(a)a:timeScaleClose()end end)
_R("game/modules/firstRide/main/FirstRideGroupPanel",function(...) module(...,_SU"BasePanel",_PS)
FirstRidePeriodTimeCompnent=_RM"firstRide.compnent.FirstRidePeriodTimeCompnent"
FirstRideShopBtnComponent=_RM"firstRide.compnent.FirstRideShopBtnComponent"
FirstRideChatBtnComponent=_RM"firstRide.compnent.FirstRideChatBtnComponent"
FirstRideGroupHero=_RM"firstRide.compnent.FirstRideGroupHero"
FirstRideProxy=_RM"firstRide.FirstRideProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function getName(a)return g.panelNameConst.firstRideGroupPanel end
function dispose(a)
if a.shopBtnComponent then a.shopBtnComponent:dispose()end
if a.chatBtnComponent then a.chatBtnComponent:dispose()end
a:removeTimeCompnent()
a:_removeNote()
a:_removeHero()
a:removeRes()
super.dispose(a)
end
function _addNote(a)
if not hasNotification(g.firstRideConst.FIRST_RIDE_PERIOD_CHANGE,a)then
regNotification(g.firstRideConst.FIRST_RIDE_PERIOD_CHANGE,a.periodChange,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_CHANGE_SQUAD_ENTER,a)then
regNotification(g.firstRideConst.FIRST_RIDE_CHANGE_SQUAD_ENTER,a.changeSquadEnter,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_CHANGE_SQUAD_LEAVE,a)then
regNotification(g.firstRideConst.FIRST_RIDE_CHANGE_SQUAD_LEAVE,a.changeSquadLeave,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_CHANGE_SQUAD_KICK,a)then
regNotification(g.firstRideConst.FIRST_RIDE_CHANGE_SQUAD_KICK,a.changeSquadKick,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_DISMISS,a)then
regNotification(g.firstRideConst.FIRST_RIDE_DISMISS,a.dismiss,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_ACCEPT_INVITE,a)then
regNotification(g.firstRideConst.FIRST_RIDE_ACCEPT_INVITE,a.acceptInvite,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_ENROLL,a)then
regNotification(g.firstRideConst.FIRST_RIDE_ENROLL,a.enroll,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_AUTO_ENROLL,a)then
regNotification(g.firstRideConst.FIRST_RIDE_AUTO_ENROLL,a.refreshAutoEnroll,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_RECEIVE_INVITE_LIST_COMPLETE,a)then
regNotification(g.firstRideConst.FIRST_RIDE_RECEIVE_INVITE_LIST_COMPLETE,a.checkNewGroupInvite,a)
end
end
function _removeNote(a)
if hasNotification(g.firstRideConst.FIRST_RIDE_PERIOD_CHANGE,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_PERIOD_CHANGE,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_CHANGE_SQUAD_ENTER,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_CHANGE_SQUAD_ENTER,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_CHANGE_SQUAD_LEAVE,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_CHANGE_SQUAD_LEAVE,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_CHANGE_SQUAD_KICK,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_CHANGE_SQUAD_KICK,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_DISMISS,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_DISMISS,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_ACCEPT_INVITE,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_ACCEPT_INVITE,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_ENROLL,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_ENROLL,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_AUTO_ENROLL,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_AUTO_ENROLL,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_RECEIVE_INVITE_LIST_COMPLETE,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_RECEIVE_INVITE_LIST_COMPLETE,a)
end
end
_B(_M,"loadRes",624,"removeRes",633,"addFlashArm",4598,"periodChange",1413)
function ctor(a,b,c)
super.ctor(a,b,c)
a.args=c
a.proxy=FirstRideProxy:ins()
a:_addNote()
a:_initData()
a:_initLayout()
end
function _initData(a)
for b=1,5 do
a["_hero"..b]=nil
end
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_room")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a._panel_time=a.panel:getUIByName("Panel_time")
for b=1,5 do
a["_panel_order"..b]=a.panel:getUIByName("Panel_order"..b)
a["_button_add"..b]=a.panel:getUIByName("Button_add"..b)
end
a._button_start=a.panel:getUIByName("Button_start")
a._image_already=a.panel:getUIByName("Image_already")
a._image_already:setVisible(false)
a._button_ready=a.panel:getUIByName("Button_ready")
a._button_cancel=a.panel:getUIByName("Button_cancel")
a._button_watch=a.panel:getUIByName("Button_watch")
a._button_start:enableTitleStroke(ccc3(0x9c,0x31,0x01),2,true);
a._button_leave=a.panel:getUIByName("Button_leave")
a._button_team_message=a.panel:getUIByName("Button_team_message")
a._image_red=a.panel:getUIByName("Image_red")
a._button_zhenrong=a.panel:getUIByName("Button_buzhen")
a._image_choose1=a.panel:getUIByName("Image_choose1")
a._image_gou1=a.panel:getUIByName("Image_gou1")
a._image_choose2=a.panel:getUIByName("Image_choose2")
a._image_gou2=a.panel:getUIByName("Image_gou2")
a:addFlashArm()
a:initShopBtnComponent()
a:initChatBtnComponent()
end
function showFinished(a)
a:initTimeCompnent()
g.util.dump(a.args,"argsargsargsargsargsargsargs")
if a.args=="init"then
a:dataReady()
return
end
a.proxy:checkDataAvialable(function(...)
a:dataReady()
end)
end
function dataReady(a)
g.util.dump("11111","111111")
a:refreshUI()
a:panelReady()
end
function refreshUI(a)
a:refreshBtnState()
a:refreshHero()
a:checkNewGroupInvite()
a:refreshChatBubble()
a:refreshAutoEnroll()
end
function enroll(a)
a:refreshBtnState()
for b=1,5 do
local c=a["_hero"..b]
if c then
c:refreshState()
end
end
end
function acceptInvite(a,b)
local c=b.data
if c==a.proxy:getInfo().squadId then
return
end
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.firstRideGroupPanel)then
g.moduleManager.close(g.panelNameConst.firstRideGroupPanel)
end
g.moduleManager.open(g.panelNameConst.firstRideGroupPanel)
end
function dismiss(a)g.alertSuspend:showAlert(lang("translate_3221"))a:periodChange()end
function changeSquadLeave(a,b)
g.alertSuspend:showAlert(string.format(lang("translate_3246"),b.data.name))
for c=1,5 do
local d=a["_hero"..c]
local e=a.proxy:getInfo().squadInfo[c]
if(not next(e))and d then
a["_button_add"..c]:setVisible(true)
a:_removeHeroByIndex(c)
end
end
end
function changeSquadEnter(a,b)
g.alertSuspend:showAlert(string.format(lang("translate_3247"),b.data.name))
for c=1,5 do
local d=a["_hero"..c]
local e=a.proxy:getInfo().squadInfo[c]
if next(e)and(not d)then
a["_button_add"..c]:setVisible(false)
a:addHero(c,e)
end
end
end
function changeSquadKick(a,b)
g.alertSuspend:showAlert(string.format(lang("translate_3248"),b.data.name))
for c=1,5 do
local d=a["_hero"..c]
local e=a.proxy:getInfo().squadInfo[c]
if(not next(e))and d then
a["_button_add"..c]:setVisible(true)
a:_removeHeroByIndex(c)
end
end
end
function refreshChatBubble(a)
a._image_gou1:setVisible(CCUserDefault:sharedUserDefault():getBoolForKey("firstRideChatBubbleOpen"))
end
function refreshAutoEnroll(a)a._image_gou2:setVisible(a.proxy:getInfo().isAutoEnroll)end
function refreshHero(a)
local b=a.proxy:getInfo().squadInfo
g.util.dump(b,"refreshHerorefreshHerorefreshHerorefreshHero")
for c,d in pairs(b)do
if not next(d)then
a["_button_add"..c]:setVisible(true)
else
a["_button_add"..c]:setVisible(false)
a:addHero(c,d)
end
end
end
function addHero(a,b,c)
a:_removeHeroByIndex(b)
a["_hero"..b]=FirstRideGroupHero:new({index=b,data=c})
a["_panel_order"..b]:addChild(a["_hero"..b])
end
function _removeHero(a)
for b=1,5 do
a:_removeHeroByIndex(b)
end
end
function _removeHeroByIndex(a,b)
if(a["_hero"..b])then
a["_hero"..b]:dispose()
if a["_hero"..b]then
a["_hero"..b]:removeFromParentAndCleanup(true)
end
a["_hero"..b]=nil
end
end
function refreshBtnState(a)
local b=a.proxy:getPeriodFirstRide()
local c=g.mainData.firstRideData:firstRidePlayerState()
local d=g.mainData.firstRideData:isLeader()
local e=a.proxy:getInfo().isReady
local f=a.proxy:getInfo().isEnrolled
if b.period==g.firstRideConst.FIRST_RIDE_PERIOD_SIGN then
a._button_start:setVisible(d)
if f then
a._button_start:setVisible(false)
a._button_start:setTitleText(lang("ui_2402"))
a._button_start:setTouchEnabled(false)
g.util:shader(a._button_start,1,true)
a._image_already:setVisible(true)
a._button_ready:setVisible(false)
a._button_cancel:setVisible(false)
else
a._button_start:setVisible(true)
a._button_start:setTitleText(lang("translate_3249"))
a._button_start:setTouchEnabled(true)
g.util:shader(a._button_start,0)
a._image_already:setVisible(false)
a._button_ready:setVisible((not d)and(not e))
a._button_cancel:setVisible((not d)and e)
end
a._button_leave:setVisible(true)
a._button_watch:setVisible(false)
elseif b.period==g.firstRideConst.FIRST_RIDE_PERIOD_GROUP then
a._button_start:setVisible(true)
if f then
a._button_start:setVisible(false)
a._button_start:setTitleText(lang("ui_2402"))
a._button_start:setTouchEnabled(false)
g.util:shader(a._button_start,1,true)
a._image_already:setVisible(true)
a._button_ready:setVisible(false)
a._button_cancel:setVisible(false)
else
a._button_start:setVisible(true)
a._button_start:setTitleText(lang("translate_3249"))
a._button_start:setTouchEnabled(true)
g.util:shader(a._button_start,0)
a._image_already:setVisible(false)
a._button_ready:setVisible((not d)and(not e))
a._button_cancel:setVisible((not d)and e)
end
a._button_watch:setVisible(false)
a._button_leave:setVisible(false)
elseif b.period==g.firstRideConst.FIRST_RIDE_PERIOD_FIGHT then
a._button_start:setVisible(false)
a._image_already:setVisible(false)
a._button_ready:setVisible(false)
a._button_cancel:setVisible(false)
a._button_watch:setVisible(true)
a._button_leave:setVisible(false)
end
end
_B(_M,"initTimeCompnent",3207,"removeTimeCompnent",3193)
function leave(a)
local b=g.mainData.firstRideData:getPeriodFirstRide()
if b.period~=g.firstRideConst.FIRST_RIDE_PERIOD_SIGN then
g.alertSuspend:showAlert(lang("translate_3250"))
return
end
a.proxy:csLeave(function(...)
a:periodChange()
end)
end
function invite(a,b)
local c=g.mainData.firstRideData:getPeriodFirstRide()
if c.period~=g.firstRideConst.FIRST_RIDE_PERIOD_SIGN then
g.alertSuspend:showAlert(lang("translate_3251"))
return
end
local d=g.mainData.firstRideData:getInfo().isEnrolled
if d then
g.alertSuspend:showAlert(lang("translate_3293"))
return
end
g.moduleManager.open(g.panelNameConst.firstRideInvitePanel,b)
end
function btnChatBubbleHandler(a)
local b=CCUserDefault:sharedUserDefault():getBoolForKey("firstRideChatBubbleOpen")
CCUserDefault:sharedUserDefault():setBoolForKey("firstRideChatBubbleOpen",not b)
a:refreshChatBubble()
end
function btnAutoEnrollHandler(a)
if not a.proxy:getInfo().isLeader then
g.alertSuspend:showAlert(lang("translate_3227"))
return
end
a.proxy:csAutoEnroll(a.proxy:getInfo().squadId,not a.proxy:getInfo().isAutoEnroll,function(...)
a:refreshAutoEnroll()
end)
end
_B(_M,"checkNewGroupInvite",1639,"btnInviteListHandler",1142)
function btnReady(a)
local b=g.mainData.firstRideData:getPeriodFirstRide()
if b.period~=g.firstRideConst.FIRST_RIDE_PERIOD_SIGN then
g.alertSuspend:showAlert(lang("translate_3252"))
return
end
a.proxy:csReady(a.proxy:getInfo().squadId,function(b)
a:refreshBtnState()
a["_hero"..b]:refreshState()
end)
end
function btnCancelReady(a)
local b=g.mainData.firstRideData:getPeriodFirstRide()
if b.period~=g.firstRideConst.FIRST_RIDE_PERIOD_SIGN then
g.alertSuspend:showAlert(lang("translate_3253"))
return
end
a.proxy:csCancelReady(a.proxy:getInfo().squadId,function(b)
a:refreshBtnState()
a["_hero"..b]:refreshState()
end)
end
function btnStart(a)
local b=g.mainData.firstRideData:getPeriodFirstRide()
if b.period~=g.firstRideConst.FIRST_RIDE_PERIOD_SIGN then
g.alertSuspend:showAlert(lang("translate_3254"))
return
end
a.proxy:csSquadEnroll(a.proxy:getInfo().squadId,function(...)
a:refreshBtnState()
for b=1,5 do
local c=a["_hero"..b]
if c then
c:refreshState()
end
end
end)
end
_B(_M,"setMenuOutSideClose",7588,"clearMenuRootLayout",2234,"btnBuzhen",1728)
function refreshPower(a)
local b=g.timeManager:getServerTime()
local c=b-g.mainData.firstRideData.power_click_time
if c<=g.mainData.firstRideData:getDbConfigData().update_CD then
g.alertSuspend:showAlert(lang("translate_2959"))
return
end
a.proxy:csUpdateFightPower(a.proxy:getInfo().squadId,function(b)
g.alertSuspend:showAlert(lang("translate_3255"))
local c=g.mainData.userdata.pid
local d=g.mainData.userdata.server_id
for e=1,5 do
local f=a["_hero"..e]
if f and f.data.pid==c and f.data.serverId==d then
f:refreshPower(b)
end
end
end)
end
_B(_M,"initShopBtnComponent",5651,"initChatBtnComponent",4289,"onShop",4354,"onChat",7627)
function _creatEventTb(a)
local b={}
b.Button_close=function()a:close()end
b.Button_watch=function()a.proxy:goWatch()end
b.Button_formation=function(...)g.moduleManager.open(g.panelNameConst.introductionPanel,89)end
b.Button_shop=function(...)a:onShop()end
b.Button_leave=function(...)a:leave()end
b.Image_choose1=function()a:btnChatBubbleHandler()end
b.Image_choose2=function()a:btnAutoEnrollHandler()end
b.Button_team_message=function()a:btnInviteListHandler()end
b.Button_ready=function()a:btnReady()end
b.Button_cancel=function()a:btnCancelReady()end
b.Button_start=function()a:btnStart()end
b.Button_buzhen=function()a:btnBuzhen()end
b.Button_gengxin=function()a:refreshPower()end
b.Button_chat=function()a:onChat()end
b.Button_fenzu=function(...)g.moduleManager.open(g.panelNameConst.crossServicedivPanel,3)end
for c=1,5 do
b["Button_add"..c]=function(...)
a:invite(c)
end
end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_close=g.soundConst.SOUND_UI_NORMAL_BACK
b.Button_watch=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_formation=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_shop=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_leave=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Image_choose1=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Image_choose2=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_team_message=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_ready=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_cancel=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_start=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_buzhen=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_gengxin=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_fenzu=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_chat=g.soundConst.SOUND_UI_NORMAL_CLICK
for c=1,5 do
b["Button_add"..c]=g.soundConst.SOUND_UI_NORMAL_CLICK
end
return b
end end)
_R("game/modules/firstRide/main/FirstRideLikePanel",function(...) module(...,_SU"BasePanel",_PS)
FirstRidePeriodTimeCompnent=_RM"firstRide.compnent.FirstRidePeriodTimeCompnent"
FirstRideShopBtnComponent=_RM"firstRide.compnent.FirstRideShopBtnComponent"
FirstRideProxy=_RM"firstRide.FirstRideProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
FirstRideLikeHero=_RM"firstRide.compnent.FirstRideLikeHero"
function getName(a)return g.panelNameConst.firstRideLikePanel end
function dispose(a)
if a.shopBtnComponent then a.shopBtnComponent:dispose()end
a:removeTimeCompnent()
a:_removeNote()
super.dispose(a)
end
function _addNote(a)
if not hasNotification(g.firstRideConst.FIRST_RIDE_PERIOD_CHANGE,a)then
regNotification(g.firstRideConst.FIRST_RIDE_PERIOD_CHANGE,a.periodChange,a)
end
end
function _removeNote(a)
if hasNotification(g.firstRideConst.FIRST_RIDE_PERIOD_CHANGE,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_PERIOD_CHANGE,a)
end
end
function periodChange(a)
g.moduleManager.forceCloseAllPanel()
FirstRideProxy:ins():checkDataAvialable(function(...)
g.firstRideManager:openMainPanel("init")
end)
end
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=FirstRideProxy:ins()
a._time_compnent=nil
a.args=c
a.data=nil
a._heroItem=nil
a:_addNote()
a:_initLayout()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_mobai")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a._panel_time=a.panel:getUIByName("Panel_time")
a.Panel_champion=a.panel:getUIByName("Panel_champion")
a.Label_praise_number=a.panel:getUIByName("Label_praise_number")
a.Button_praise=a.panel:getUIByName("Button_praise")
a.Label_praise_des=a.panel:getUIByName("Label_praise_des")
a.profileImg=a.panel:getUIByName("Image_profile")
a.profileLab=a.panel:getUIByName("Label_title")
a.armaturePnl=a.panel:getUIByName("Panel_armature")
a.panel_return=a.panel:getUIByName("Panel_return")
a:initShopBtnComponent()
end
function showFinished(a)
a:initTimeCompnent()
g.util.dump("11111","1111")
if a.args=="init"then
a:dataReady()
return
end
a.proxy:checkDataAvialable(function(...)
a:dataReady()
end)
end
function dataReady(a)
local b=g.mainData.firstRideData:getPeriodFirstRide()
if b.period==g.firstRideConst.FIRST_RIDE_PERIOD_STOP then
a.data={}
a:refreshPanel()
a:judgeMyRankPanel()
a:panelReady()
return
end
a.proxy:csGetTopInfo(function(b)
a.data=b
if type(b)=="string"then
a.data={}
end
a:refreshPanel()
a:judgeMyRankPanel()
a:panelReady()
end)
end
function judgeMyRankPanel(a)
if a.args~="rank"or(not a.proxy:getInfo().isEnrolled)or(not a.proxy:getInfo().my_final)then
return
end
a.proxy:getMyRankAfterBattle(function(a)
a.stage="final_fight"
g.moduleManager.open(g.panelNameConst.firstRideAfterBattlePanel,a)
end)
end
function refreshPanel(a)
g.util.dump("refreshPanelrefreshPanelrefreshPanel","refreshPanelrefreshPanelrefreshPanel")
g.util.dump(a.data,"datadatadatadatadatadata")
a.Button_praise:setVisible(false)
a.Label_praise_des:setVisible(false)
a.profileImg:setVisible(false)
a.profileLab:setVisible(false)
a.armaturePnl:setVisible(false)
a:_setHeroShow()
if not next(a.data)then
return
end
a:setPlayerTitle()
a:resetBtnPraisestate()
end
function _setHeroShow(a)
if not a._heroItem then
local b=FirstRideLikeHero:new()
a.Panel_champion:addChild(b)
a._heroItem=b
end
a._heroItem:setData(a.data)
end
function resetBtnPraisestate(a)
a.Button_praise:setVisible(true)
a.Label_praise_des:setVisible(true)
a.Label_praise_number:setVisible(true)
local b=a.data.like_use_num or 0
local c=g.mainData.firstRideData:getDbConfigData().like_time or 0
if b>=c then
a.Button_praise:setTouchEnabled(false)
g.util:shader(a.Button_praise,1)
else
a.Button_praise:setTouchEnabled(true)
g.util:shader(a.Button_praise,0)
end
a.Label_praise_des:setText(string.format(lang("translate_2903"),c-b))
a.Label_praise_number:setText(string.format(lang("translate_2961"),a.data.like_num))
end
function setPlayerTitle(a,b)
local c=g.databaseManager.firstRidePersonalRewardReader:getRowById(1).per_wintitle
local d=g.databaseManager.playerTitleReader:getRowById(c)
if d.show_type==1 then
a.profileLab:setVisible(true)
a.profileImg:setVisible(false)
a.armaturePnl:setVisible(false)
a.profileLab:setText(d.name)
a.profileLab:setColor(g.util.getColorByString(d.colour))
elseif d.show_type==2 then
a.profileLab:setVisible(false)
a.profileImg:setVisible(true)
a.armaturePnl:setVisible(false)
a.profileImg:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,d.large_pic))
elseif d.show_type==3 then
a.profileLab:setVisible(false)
a.profileImg:setVisible(false)
a.armaturePnl:setVisible(true)
local e={}
e.type=g.modelConst.MT_NORMALEFFECT
e.motion_id=d.arma_file
e.path="common/"
if a.armature then
a.armature:dispose()
a.armature:removeFromParentAndCleanup(true)
a.armature=nil
end
a.armature=g.actionDisplayManager:getActionSprite(e)
a.armature:setScale(d.scale or 1)
a.armaturePnl:addNode(a.armature)
a.armature:playArmature(d.large_pic)
end
end
function doPraise(a)
a.proxy:csDoPraise(function(...)
a.data.like_num=a.data.like_num+1
a.data.like_use_num=a.data.like_use_num+1
a:resetBtnPraisestate()
end)
end
function initTimeCompnent(a)
if not a._time_compnent then
a._time_compnent=FirstRidePeriodTimeCompnent:new()
a._panel_time:addChild(a._time_compnent)
a._time_compnent:setPositionY(100)
end
end
_B(_M,"removeTimeCompnent",3193,"setMenuOutSideClose",7588,"clearMenuRootLayout",2234,"onShop",4354,"initShopBtnComponent",5651)
function _creatEventTb(a)
local b={}
b.Button_close=function()a:close()end
b.Button_praise=function()a:doPraise()end
b.Button_introduction=function(...)g.moduleManager.open(g.panelNameConst.introductionPanel,89)end
b.Button_shop=function(...)a:onShop()end
b.Button_reward=function(...)g.moduleManager.open(g.panelNameConst.firstRideRewardPreviewPanel)end
b.Button_ranklist=function(...)g.moduleManager.open(g.panelNameConst.firstRideRankPanel)end
b.Button_fenzu=function(...)g.moduleManager.open(g.panelNameConst.crossServicedivPanel,3)end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_close=g.soundConst.SOUND_UI_NORMAL_BACK
b.Button_praise=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_introduction=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_shop=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_reward=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_ranklist=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_fenzu=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/firstRide/main/FirstRideSignPanel",function(...) module(...,_SU"BasePanel",_PS)
FirstRidePeriodTimeCompnent=_RM"firstRide.compnent.FirstRidePeriodTimeCompnent"
FirstRideShopBtnComponent=_RM"firstRide.compnent.FirstRideShopBtnComponent"
FirstRideChatBtnComponent=_RM"firstRide.compnent.FirstRideChatBtnComponent"
FirstRideSignHero=_RM"firstRide.compnent.FirstRideSignHero"
FirstRideProxy=_RM"firstRide.FirstRideProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function getName(a)return g.panelNameConst.firstRideSignPanel end
function dispose(a)
if a.shopBtnComponent then a.shopBtnComponent:dispose()end
if a.chatBtnComponent then a.chatBtnComponent:dispose()end
a:removeHero()
a:removeTimeCompnent()
a:_removeNote()
a:removeRes()
super.dispose(a)
end
function _addNote(a)
if not hasNotification(g.firstRideConst.FIRST_RIDE_PERIOD_CHANGE,a)then
regNotification(g.firstRideConst.FIRST_RIDE_PERIOD_CHANGE,a.periodChange,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_ACCEPT_INVITE,a)then
regNotification(g.firstRideConst.FIRST_RIDE_ACCEPT_INVITE,a.acceptInvite,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_RECEIVE_INVITE_LIST_COMPLETE,a)then
regNotification(g.firstRideConst.FIRST_RIDE_RECEIVE_INVITE_LIST_COMPLETE,a.checkNewGroupInvite,a)
end
end
function _removeNote(a)
if hasNotification(g.firstRideConst.FIRST_RIDE_PERIOD_CHANGE,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_PERIOD_CHANGE,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_ACCEPT_INVITE,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_ACCEPT_INVITE,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_RECEIVE_INVITE_LIST_COMPLETE,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_RECEIVE_INVITE_LIST_COMPLETE,a)
end
end
_B(_M,"loadRes",624,"removeRes",633,"addFlashArm",4598,"periodChange",1413)
function acceptInvite(a)
g.moduleManager.forceCloseAllPanel()
g.moduleManager.open(g.panelNameConst.firstRideGroupPanel)
end
function ctor(a,b,c)
super.ctor(a,b,c)
a._time_compnent=nil
a._hero=nil
a.args=c
a.proxy=FirstRideProxy:ins()
a:_addNote()
a:_initLayout()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_main")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a._panel_time=a.panel:getUIByName("Panel_time")
a._panel_hero=a.panel:getUIByName("Panel_hero")
a._image_red=a.panel:getUIByName("Image_team_red")
a._button_create=a.panel:getUIByName("Button_create")
a._button_view=a.panel:getUIByName("Button_view")
a._button_solo=a.panel:getUIByName("Button_solo")
a:addFlashArm()
a:initShopBtnComponent()
a:initChatBtnComponent()
end
_B(_M,"showFinished",4245)
function dataReady(a)
a:_refreshPanel()
a:checkNewGroupInvite()
a:panelReady()
end
function _refreshPanel(a)a:_refreshBtnState()a:_refreshHero()end
function _refreshBtnState(a)
local b=a.proxy:getPeriodFirstRide()
local c=g.mainData.firstRideData:firstRidePlayerState()
if b.period==g.firstRideConst.FIRST_RIDE_PERIOD_SIGN then
if c==g.firstRideConst.FIRST_RIDE_SIGNED_SINGLE then
a._button_create:setVisible(false)
a._button_view:setVisible(false)
a._button_solo:setVisible(false)
else
a._button_create:setVisible(true)
a._button_view:setVisible(false)
a._button_solo:setVisible(true)
end
elseif b.period==g.firstRideConst.FIRST_RIDE_PERIOD_GROUP then
a._button_create:setVisible(false)
a._button_view:setVisible(false)
a._button_solo:setVisible(false)
elseif b.period==g.firstRideConst.FIRST_RIDE_PERIOD_FIGHT then
a._button_create:setVisible(false)
a._button_view:setVisible(true)
a._button_solo:setVisible(false)
end
end
function _refreshHero(a)
if not a._hero then
a._hero=FirstRideSignHero:new()
a._panel_hero:addChild(a._hero)
end
if a._hero then
a._hero:refreshBtn()
end
end
_B(_M,"initTimeCompnent",3207,"btnInviteListHandler",1142)
function removeHero(a)
if a._hero then
a._hero:dispose()
a._hero:removeFromParentAndCleanup(true)
a._hero=nil
end
end
_B(_M,"removeTimeCompnent",3193,"checkNewGroupInvite",1639,"setMenuOutSideClose",7588,"clearMenuRootLayout",2234)
function _creatEventTb(a)
local b={}
b.Button_close=function()a:close()end
b.Button_create=function(...)
a:createSquad()
end
b.Button_view=function(...)a.proxy:goWatch()end
b.Button_solo=function(...)
a:personnalEnroll()
end
b.Button_team_message=function(...)a:btnInviteListHandler()end
b.Button_zhenrong=function(...)g.moduleManager.open(g.sceneNameConst.formationScene,nil,true)end
b.Button_shop=function(...)a:onShop()end
b.Button_fenzu=function(...)g.moduleManager.open(g.panelNameConst.crossServicedivPanel,3)end
b.Button_formation=function(...)end
b.Button_chat=function(...)a:onChat()end
b.Button_gengxin_1=function(...)a:refreshPower()end
b.Button_formation=function(...)g.moduleManager.open(g.panelNameConst.introductionPanel,89)end
b.Button_jiangli=function(...)g.moduleManager.open(g.panelNameConst.firstRideRewardPreviewPanel)end
return b
end
function refreshPower(a)
g.alertSuspend:showAlert(lang("translate_3255"))
if a._hero then
a._hero.Label_zhanli:setText(g.mainData.userdata.fc)
end
end
_B(_M,"onChat",7627,"onShop",4354,"initShopBtnComponent",5651,"initChatBtnComponent",4289)
function personnalEnroll(a)
a.proxy:csPersonnalEnroll(function(b)
a:_refreshPanel()
end)
end
function createSquad(a)
a.proxy:csCreateSquad(function(b)
a:periodChange()
end)
end
function _creatEventSoundTb(a)
local b={}
b.Button_close=g.soundConst.SOUND_UI_NORMAL_BACK
b.Button_create=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_view=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_solo=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_team_message=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_zhenrong=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_shop=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_fenzu=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_formation=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_chat=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_gengxin_1=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_formation=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/firstRide/panel/FirstRideAfterBattlePanel",function(...) module(...,_SU"BasePanel",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
ListItem=_RM"reward.cell.RewardItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"_addNote",2,"_removeNote",2,"ctor",5478)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_reward")
a:addWidget(a.panel)
a.Image_title=a.panel:getUIByName("Image_title")
a.Label_result=a.panel:getUIByName("Label_result")
a.Label_score=a.panel:getUIByName("Label_score")
a.Label_nums=a.panel:getUIByName("Label_nums")
a.Label_nums:setVisible(false)
a.ListView_item=a.panel:getUIByName("ListView_item")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_item,ListItem,100,5,1,100,0)
a._listviewPosX=a.ListView_item:getPositionX()
end
function refreshUI(a)
local b=g.mainData.firstRideData:getDbConfigData()
local c=b.cheer_time
local d=g.mainData.firstRideData:getTimeByDbTime(string.format("%06d",c[1][1]))
local e=g.mainData.firstRideData:getTimeByDbTime(string.format("%06d",c[1][2]))
local f=(e-d+1)/60
if a.args.stage=="fight"then
a.Image_title:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_base_close.png",flag_name))
if a.args.rank>b.final_num then
a.Label_result:setText(string.format(lang("translate_3257"),a.args.all_rank,a.args.rank))
else
a.Label_result:setText(string.format(lang("translate_3258"),a.args.all_rank,a.args.rank,f))
end
end
if a.args.stage=="final_fight"then
a.Image_title:loadTexture(string.format(g.resPathConst.UiSource.."first_ride/firstride_final_close.png",flag_name))
a.Label_result:setText(string.format(lang("translate_3260"),a.args.all_rank,a.args.rank))
end
a.Label_score:setText(string.format(lang("translate_3261"),a.args.score))
a._listViewAdapter:resetData(a.args.reward)
end
function setListViewPos(a,b)
if#b<5 then
a.ListView_item:setPositionX(a.ListView_itemPosX+(a.ListView_item:getSize().width-100*#b-10*(#b-1))/2)
else
a.ListView_item:setPositionX(a._listviewPosX)
end
end
_B(_M,"_creatEventTb",533,"_creatEventSoundTb",533)
function getName(a)return g.panelNameConst.firstRideAfterBattlePanel end
_B(_M,"dispose",2062) end)
_R("game/modules/firstRide/panel/FirstRideAllbrowsingBuyRecordPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
FirstRideAllbrowsingBuyRecordCell=_RM"firstRide.cell.FirstRideAllbrowsingBuyRecordCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
FirstRideProxy=_RM"firstRide.FirstRideProxy"
function ctor(a,b,c)
super.ctor(a,b,c)
a._list_adapter=nil
a.data=c
a.proxy=FirstRideProxy:ins()
a:loadEffect()
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_guwu_report")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._list_view=a.panel:getUIByName("ListView_show")
a._btn_enery_report=a.panel:getUIByName("Button_enery_report")
a._btn_mypreport=a.panel:getUIByName("Button_mypreport")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={a._btn_mypreport,a._btn_enery_report}
local c={}
c[a._btn_mypreport]=function()a:getMyPreport()end
c[a._btn_enery_report]=function()a:getEneryReport()end
a.tabButtons:setBtnList(b)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(b[1])
a.tabButtons:setAllDefaultSound()
a:getMyPreport()
end
function getMyPreport(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,FirstRideAllbrowsingBuyRecordCell,120,5)
a._list_adapter:jumpToPercent(0)
local b={}
for c,d in ipairs(a.data.my)do
b[c]={}
for e,f in pairs(d)do
b[c][e]=f
end
end
table.sort(b,function(a,b)
return a.time>b.time
end)
a._list_adapter:resetData(b)
end
function getEneryReport(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,FirstRideAllbrowsingBuyRecordCell,120,5)
a._list_adapter:jumpToPercent(0)
local b={}
for c,d in ipairs(a.data.other)do
b[c]={}
for e,f in pairs(d)do
b[c][e]=f
end
end
table.sort(b,function(a,b)
return a.time>b.time
end)
a._list_adapter:resetData(b)
end
_B(_M,"createTabEvent",533,"createTabSound",533)
function getName(a)return g.panelNameConst.firstRideAllbrowsingBuyRecordPanel end
_B(_M,"loadEffect",2,"unloadEffect",2,"dispose",3588) end)
_R("game/modules/firstRide/panel/FirstRideAllbrowsingPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
FirstRideAllbrowsingCell=_RM"firstRide.cell.FirstRideAllbrowsingCell"
FirstRideAllbrowsingCell2=_RM"firstRide.cell.FirstRideAllbrowsingCell2"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
FirstRideProxy=_RM"firstRide.FirstRideProxy"
function ctor(a)
super.ctor(a)
a._list_adapter=nil
a.proxy=FirstRideProxy:ins()
a:loadEffect()
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_guwu")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._list_view=a.panel:getUIByName("ListView_guwu")
a._panel_guwu=a.panel:getUIByName("Panel_guwu_effect")
a.firstRideAllbrowsingCell2=FirstRideAllbrowsingCell2:new()
a._list_view:pushBackCustomItem(a.firstRideAllbrowsingCell2)
a.firstRideAllbrowsingCell=FirstRideAllbrowsingCell:new()
a._list_view:pushBackCustomItem(a.firstRideAllbrowsingCell)
a.effect_jizhanqi=g.uiEffectUtil:playArmature("unifyworld_guwubgTX","unifyworld_guwubgTX",ccp(0,0),1,a._panel_guwu)
end
function createTabEvent(a)
local b={}
b["Button_spirit"]=function()
a.proxy:getBuffRecord(function(a)
g.moduleManager.open(g.panelNameConst.firstRideAllbrowsingBuyRecordPanel,a)
end)
end
b["Button_back_0"]=function()
a:close()
end
return b
end
_B(_M,"createTabSound",3376)
function getName(a)return g.panelNameConst.firstRideAllbrowsingPanel end
_B(_M,"loadEffect",623,"unloadEffect",632,"dispose",2946) end)
_R("game/modules/firstRide/panel/FirstRideBattleSetPanel",function(...) module(...,_SU"BasePanel",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
_B(_M,"_addNote",2,"_removeNote",2)
function ctor(a,b,c)
super.ctor(a,b,c)
a.args=c
a._list_adapter=nil
a.proxy=FirstRideProxy:ins()
a:_addNote()
a:initLayout()
a:refreshAutoBattle()
a:refreshAutoNoCd()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_battleset")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a._image_choose1=a.panel:getUIByName("Image_choose1")
a._image_gou1=a.panel:getUIByName("Image_gou1")
a._label_choose2=a.panel:getUIByName("Label_choose2")
local b=g.mainData.firstRideData:getDbConfigData()
a._label_choose2:setText(string.format(lang("translate_3268"),b.gold_num_price))
a._image_choose2=a.panel:getUIByName("Image_choose2")
a._image_gou2=a.panel:getUIByName("Image_gou2")
end
function refreshAutoBattle(a)
local b=CCUserDefault:sharedUserDefault():getBoolForKey("firstRideAutoBattleOpen")
a._image_gou1:setVisible(b)
end
function refreshAutoNoCd(a)
local b=CCUserDefault:sharedUserDefault():getBoolForKey("firstRideAutoNoCdOpen")
a._image_gou2:setVisible(b)
end
function btnAutoBattle(a)
local b=CCUserDefault:sharedUserDefault():getBoolForKey("firstRideAutoBattleOpen")
CCUserDefault:sharedUserDefault():setBoolForKey("firstRideAutoBattleOpen",not b)
a:refreshAutoBattle()
if(not b)and(not g.mainData.firstRideData.startInfo[a.my_fr_uid])then
sendNotification(g.firstRideConst.FIRST_RIDE_AUTO_BATTLE_OPEN)
end
end
function btnAutoNoCd(a)
local b=CCUserDefault:sharedUserDefault():getBoolForKey("firstRideAutoNoCdOpen")
CCUserDefault:sharedUserDefault():setBoolForKey("firstRideAutoNoCdOpen",not b)
a:refreshAutoNoCd()
end
function _creatEventTb(a)
local b={}
b.Image_choose1=function()a:btnAutoBattle()end
b.Image_choose2=function()a:btnAutoNoCd()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Image_choose1=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Image_choose2=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst.firstRideBattleSetPanel end
_B(_M,"dispose",224) end)
_R("game/modules/firstRide/panel/FirstRideEncouragePanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
FirstRideProxy=_RM"firstRide.FirstRideProxy"
FirstRideEncourageCell=_RM"firstRide.cell.FirstRideEncourageCell"
EditBox=_RU"EditBox"
_B(_M,"_addNote",2,"_removeNote",2)
function ctor(a,b,c)
super.ctor(a,b,c)
a.page=c
a.proxy=FirstRideProxy:ins()
a:_addNote()
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_zhuwei")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a._list_view=a.panel:getUIByName("ListView_zhuwei")
a._btn_zhuwei=a.panel:getUIByName("Button_zhuwei")
a._btn_zhuwei_people=a.panel:getUIByName("Button_zhuwei_people")
a._btn_myzhuwei=a.panel:getUIByName("Button_myzhuwei")
a._label_info_title=a.panel:getUIByName("Label_title2")
a._label_state=a.panel:getUIByName("Label_title3")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={a._btn_zhuwei,a._btn_zhuwei_people,a._btn_myzhuwei}
local c={}
c[a._btn_zhuwei]=function(...)a:encourageCountry()end
c[a._btn_zhuwei_people]=function(...)a:encouragePerson()end
c[a._btn_myzhuwei]=function(...)a:myEncourage({})end
a.tabButtons:setBtnList(b)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(a.page==2 and b[2]or b[1])
a.tabButtons:setAllDefaultSound()
if a.page==2 then
a:encouragePerson()
else
a:encourageCountry()
end
end
function encourageCountry(a)
a._label_info_title:setText(lang("translate_3269"))
a._label_state:setText(lang("translate_3270"))
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,FirstRideEncourageCell,90,5)
a._list_adapter:jumpToPercent(0)
a.proxy:csGetEncourageCountryList(function(b)
local c={}
for d,e in ipairs(b)do
c[d]=e
c[d].type=g.firstRideConst.FIRST_RIDE_ENCOURAGE_TYPE_TAB.COUNTRY
end
a._list_adapter:resetData(c)
end)
end
function encouragePerson(a)
a._label_info_title:setText(lang("ui_1633"))
a._label_state:setText(lang("ui_22"))
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,FirstRideEncourageCell,90,5)
a._list_adapter:jumpToPercent(0)
a.proxy:csGetEncouragePersonList(function(b)
local c={}
for d,e in ipairs(b)do
c[d]=e
c[d].type=g.firstRideConst.FIRST_RIDE_ENCOURAGE_TYPE_TAB.PERSON
end
table.sort(c,function(a,b)
return a.fight_force>b.fight_force
end)
a._list_adapter:resetData(c)
end)
end
function myEncourage(a,b)
a._label_info_title:setText(lang("ui_178"))
a._label_state:setText(lang("translate_3262"))
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,FirstRideEncourageCell,90,5)
a._list_adapter:jumpToPercent(0)
local c={}
local d=a.proxy:getInfo().cheerInfo
if d.country and next(d.country)then
c[1]={type=g.firstRideConst.FIRST_RIDE_ENCOURAGE_TYPE_TAB.MY,data={score=a.proxy:getInfo().cheerInfo.score,country=a.proxy:getInfo().cheerInfo.country}}
end
if d.person and next(d.person)then
if not c[1]then
c[1]={type=g.firstRideConst.FIRST_RIDE_ENCOURAGE_TYPE_TAB.MY,data={person=a.proxy:getInfo().cheerInfo.person}}
else
c[2]={type=g.firstRideConst.FIRST_RIDE_ENCOURAGE_TYPE_TAB.MY,data={person=a.proxy:getInfo().cheerInfo.person}}
end
end
a._list_adapter:resetData(c)
end
_B(_M,"_creatEventTb",533,"_creatEventSoundTb",533)
function getName(a)return g.panelNameConst.firstRideEncouragePanel end
_B(_M,"dispose",3558) end)
_R("game/modules/firstRide/panel/FirstRideGetRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
FirstRideProxy=_RM"firstRide.FirstRideProxy"
FirstRideGetRewardCell=_RM"firstRide.cell.FirstRideGetRewardCell"
function ctor(a,b,c)
super.ctor(a,b,c)
a.args=c
a._list_adapter=nil
a.proxy=FirstRideProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_rewardbg")
a:addWidget(a.panel)
a.ListView_reward=a.panel:getUIByName("ListView_reward")
a.ListView_reward:setPositionX(490)
local b=g.mainData.firstRideData:getPeriodFirstRide()
if b.period==g.firstRideConst.FIRST_RIDE_PERIOD_FIGHT then
a.ListView_reward:setPositionX(490)
elseif b.period==g.firstRideConst.FIRST_RIDE_PERIOD_FINAL then
a.ListView_reward:setPositionX(540)
end
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a.ListView_reward,FirstRideGetRewardCell,100,5)
a._list_adapter:resetData(a.args)
if#(a.args)==1 then
a.ListView_reward:setPositionY(30)
end
if#(a.args)==2 then
a.ListView_reward:setPositionY(80)
end
end
_B(_M,"_creatEventTb",533,"_creatEventSoundTb",533)
function getName(a)return g.panelNameConst.firstRideGetRewardPanel end
_B(_M,"dispose",2945) end)
_R("game/modules/firstRide/panel/FirstRideInviteListPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
FirstRideProxy=_RM"firstRide.FirstRideProxy"
FirstRideInviteListCell=_RM"firstRide.cell.FirstRideInviteListCell"
function _addNote(a)
if not hasNotification(g.firstRideConst.FIRST_RIDE_ACCEPT_INVITE,a)then
regNotification(g.firstRideConst.FIRST_RIDE_ACCEPT_INVITE,a.close,a)
end
end
function _removeNote(a)
if hasNotification(g.firstRideConst.FIRST_RIDE_ACCEPT_INVITE,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_ACCEPT_INVITE,a)
end
end
function ctor(a,b,c)
super.ctor(a,b,c)
local d=g.mainData.userdata.pid
local e=g.mainData.userdata.server_id
g.localDataManager:setNumber(d..e.."firstRideCheckGroupListTime",g.timeManager:getServerTime())
a.args=c
a._list_adapter=nil
a.proxy=FirstRideProxy:ins()
a:_addNote()
a:initLayout()
a:inviteList()
a:refreshRefuseState()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_teammessege")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a._list_view=a.panel:getUIByName("ListView_report")
a._image_choose=a.panel:getUIByName("Image_invite_close")
a._image_gou=a.panel:getUIByName("Image_gou")
end
function inviteList(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,FirstRideInviteListCell,168,5)
a._list_adapter:jumpToPercent(0)
a.proxy:getInviteList(function(b)
sendNotification(g.firstRideConst.FIRST_RIDE_RECEIVE_INVITE_LIST_COMPLETE)
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_FIRST_RIDE,isOpen=true,isShow=g.mainData.firstRideData:checkFirstRideRP()})
a._list_adapter:resetData(b)
end)
end
function cleanList(a)
a.proxy:refuseAllInvitation(function(...)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,FirstRideInviteListCell,168,5)
a._list_adapter:jumpToPercent(0)
a._list_adapter:resetData({})
end)
end
function refreshRefuseState(a)a._image_gou:setVisible(a.proxy:getInfo().refuse_invitation)end
function setRefuseBtn(a)
a.proxy:refuseInvite(not a.proxy:getInfo().refuse_invitation,function(b)
a:refreshRefuseState()
end)
end
function _creatEventTb(a)
local b={}
b.Button_clean=function()a:cleanList()end
b.Image_invite_close=function()a:setRefuseBtn()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_clean=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Image_invite_close=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst.firstRideInviteListPanel end
_B(_M,"dispose",3558) end)
_R("game/modules/firstRide/panel/FirstRideInvitePanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
FirstRideProxy=_RM"firstRide.FirstRideProxy"
FirstRideInviteCell=_RM"firstRide.cell.FirstRideInviteCell"
EditBox=_RU"EditBox"
function _addNote(a)
if not hasNotification(g.firstRideConst.FIRST_RIDE_SERVER_CHOOSE,a)then
regNotification(g.firstRideConst.FIRST_RIDE_SERVER_CHOOSE,a.refreshSelectServer,a)
end
if not hasNotification(g.firstRideConst.FIRST_RIDE_REFRESH_INVITE,a)then
regNotification(g.firstRideConst.FIRST_RIDE_REFRESH_INVITE,a.refreshList,a)
end
end
function _removeNote(a)
if hasNotification(g.firstRideConst.FIRST_RIDE_SERVER_CHOOSE,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_SERVER_CHOOSE,a)
end
if hasNotification(g.firstRideConst.FIRST_RIDE_REFRESH_INVITE,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_REFRESH_INVITE,a)
end
end
function ctor(a,b,c)
super.ctor(a,b,c)
a.index=c
a.page=nil
a.inputBox=nil
a.proxy=FirstRideProxy:ins()
a:_addNote()
a:initLayout()
a:createInputBox()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_invite")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a._list_view=a.panel:getUIByName("ListView_show")
a._btn_friend=a.panel:getUIByName("Button_friend")
a._btn_member=a.panel:getUIByName("Button_member")
a._btn_search=a.panel:getUIByName("Button_search")
a._panel_search=a.panel:getUIByName("Panel_search")
a.inputBg=a.panel:getUIByName("Image_imput_bg")
a.btn_server=a.panel:getUIByName("Button_server")
a.panel:getUIByName("Button_search_inner"):enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.panel:getUIByName("Button_server"):enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={a._btn_friend,a._btn_member,a._btn_search}
local c={}
c[a._btn_friend]=function(...)a:inviteFriend()end
c[a._btn_member]=function(...)a:inviteMember()end
c[a._btn_search]=function(...)a:inviteSearch({})end
a.tabButtons:setBtnList(b)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(b[1])
a.tabButtons:setAllDefaultSound()
a:inviteFriend()
end
function inviteFriend(a)
a.page=1
a._panel_search:setVisible(false)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,FirstRideInviteCell,130,5)
a._list_adapter:jumpToPercent(0)
a.proxy:csSearchFriend(function(b)
a._list_adapter:resetData(b)
end)
end
function inviteMember(a)
a.page=2
a._panel_search:setVisible(false)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,FirstRideInviteCell,130,5)
a._list_adapter:jumpToPercent(0)
a.proxy:csSearchGuildMember(function(b)
a._list_adapter:resetData(b)
end)
end
function inviteSearch(a,b)
a.page=3
a._panel_search:setVisible(true)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,FirstRideInviteCell,130,5)
a._list_adapter:jumpToPercent(0)
a._list_adapter:resetData(b)
local c=g.mainData.firstRideData.select_server_name
a.btn_server:setTitleText(c and c or g.server.name)
end
function refreshList(a)
if a.page==1 then
a:inviteFriend()
end
if a.page==2 then
a:inviteMember()
end
if a.page==3 then
a:searchPlayer()
end
end
_B(_M,"createInputBox",7597)
function searchPlayer(a)
g.util.dump(g.mainData.firstRideData.select_server_id,"searchPlayersearchPlayer")
local b=g.mainData.firstRideData.select_server_id or g.mainData.userdata.server_id
local c=a.inputBox:getText()
a.proxy:csSearchByUname(b,c,function(b)
a:inviteSearch(b)
end)
end
function refreshSelectServer(a,b)
g.mainData.firstRideData.select_server_id=b.data.data.server_id
g.mainData.firstRideData.select_server_name=b.data.data.name
a.btn_server:setTitleText(b.data.data.name)
end
function _creatEventTb(a)
local b={}
b.Button_search_inner=function()a:searchPlayer()end
b.Button_server=function()g.moduleManager.open(g.panelNameConst.firstRideServerChoosePanel)end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_search_inner=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_server=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst.firstRideInvitePanel end
_B(_M,"dispose",3558) end)
_R("game/modules/firstRide/panel/FirstRideRankPanel",function(...) module(...,_SU"BasePanel",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
FirstRideCampRankCell=_RM"firstRide.cell.FirstRideCampRankCell"
FirstRidePersonRankCell=_RM"firstRide.cell.FirstRidePersonRankCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TabButtonList=_RU"TabButtonList"
function getName(a)return g.panelNameConst.firstRideRankPanel end
_B(_M,"dispose",4053,"addNoter",2,"removeNoter",2,"ctor",3005,"dataReady",2357,"loadRes",2,"removeRes",2)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_ranklist")
a:initWidgetVariables(a.panel)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initPanel()
a:refreshPanel()
a:setOutSideClose(true,false)
end
_B(_M,"createTabEvent",533,"createTabSound",533)
function initPanel(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_enemy,nil,80,0,1)
a._listViewAdapter:regCellCreater(a.cell_1_Creater,a)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
a.btnArr={a.Button_myrank,a.Button_allcityrank,a.Button_cityrank}
a.pos={}
a.pos={
ccp(a.Button_myrank:getPosition()),
ccp(a.Button_allcityrank:getPosition()),
ccp(a.Button_cityrank:getPosition())
}
local b={}
b[a.Button_myrank]=function()a:clickBtnListCb(g.firstRideConst.RANK_TAB.TAB_CUR_RANK)end
b[a.Button_allcityrank]=function()a:clickBtnListCb(g.firstRideConst.RANK_TAB.TAB_ALL_RANK)end
b[a.Button_cityrank]=function()a:clickBtnListCb(g.firstRideConst.RANK_TAB.TAB_CAMP)end
if a.proxy:getInfo().isEnrolled==false then
a.Button_myrank:setVisible(false)
a.Button_allcityrank:setPosition(a.pos[1])
a.Button_cityrank:setPosition(a.pos[2])
a.dayIndex=g.firstRideConst.RANK_TAB.TAB_ALL_RANK
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.Button_allcityrank)
else
a.dayIndex=g.firstRideConst.RANK_TAB.TAB_CUR_RANK
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.Button_myrank)
end
a:refreshList()
end
_B(_M,"refreshPanel",2)
function clickBtnListCb(a,b)
if b==g.firstRideConst.RANK_TAB.TAB_CAMP then
local c=g.mainData.firstRideData:getCurPeriod()
if c and c>=g.firstRideConst.ROUND_ENUM.first_ride_period_final then
a.dayIndex=b
else
g.alertSuspend:showAlert(lang("translate_3263"))
a.tabButtons:setDefaultSelect(a.btnArr[a.dayIndex])
return
end
else
a.dayIndex=b
end
a:refreshList()
end
function cell_1_Creater(a)
local b=FirstRideCampRankCell:new()
b:setCellType("FirstRideCampRankCell")
return b
end
function cell_2_Creater(a)
local b=FirstRidePersonRankCell:new()
b:setCellType("FirstRidePersonRankCell")
return b
end
function setCellCreater(a)
if a.dayIndex==g.firstRideConst.RANK_TAB.TAB_CUR_RANK then
a._listViewAdapter:regUI(a.ListView_enemy,nil,60,5,1,880,0)
a._listViewAdapter:regCellCreater(a.cell_2_Creater,a)
elseif a.dayIndex==g.firstRideConst.RANK_TAB.TAB_ALL_RANK then
a._listViewAdapter:regUI(a.ListView_enemy,nil,60,5,1,880,0)
a._listViewAdapter:regCellCreater(a.cell_2_Creater,a)
else
a._listViewAdapter:regUI(a.ListView_enemy,nil,140,5,1,750,0)
a._listViewAdapter:regCellCreater(a.cell_1_Creater,a)
end
a._listViewAdapter:jumpToPercent(0)
end
function getCurRank(a)
a.Image_bg_person:setVisible(true)
a.Image_bg_group:setVisible(false)
a.proxy:getCurRank(function(b)
a._listViewAdapter:resetData(b.rank_list)
local c=b.rank_list
local d=g.mainData.userdata.pid
local e=g.mainData.userdata.server_id
local f=nil
local h=b.my_score
local i=nil
for j,k in ipairs(c)do
if k.pid==d and k.server_id==e then
f=j
break
end
end
local l=g.mainData.firstRideData:getCurPeriod()
local m=g.mainData.firstRideData.info.my_final
if l>=g.firstRideConst.ROUND_ENUM.first_ride_period_final and not m then
a.Label_myrank_num:setText(lang("translate_3271"))
else
a.Label_myrank_num:setText(f and f or lang("armRecuit_9"))
end
if not f then
a.Label_group:setVisible(false)
a.Label_group2:setVisible(false)
end
local n=g.mainData.firstRideData:getInfo()
if n and n.my_country_id then
local o=n.my_country_id
local p=g.mainData.firstRideData:getDbConfigData()
local q=p.national_id
i=q[o][2]
a.Label_group2:setText(i and i or lang("ui_2017"))
end
if h then
a.Label_mycore:setVisible(true)
a.Label_scoreNum:setVisible(true)
a.Label_scoreNum:setText(h and h)
else
a.Label_mycore:setVisible(false)
a.Label_scoreNum:setVisible(false)
end
end)
end
function getAllRank(a)
a.Image_bg_person:setVisible(true)
a.Image_bg_group:setVisible(false)
a.proxy:getAllRank(function(b)
a._listViewAdapter:resetData(b.rank_list)
local c=b.rank_list
local d=g.mainData.userdata.pid
local e=g.mainData.userdata.server_id
local f=nil
local h=b.my_score
for i,j in ipairs(c)do
if j.pid==d and j.server_id==e then
f=i
h=j.total_score
break
end
end
a.Label_myrank_num:setText(f and f or lang("armRecuit_9"))
if a.proxy:getInfo().isEnrolled==false then
a.Label_myrank_num:setText(lang("translate_3271"))
a.Label_group2:setText(lang("ui_2017"))
end
if h then
a.Label_mycore:setVisible(true)
a.Label_scoreNum:setVisible(true)
a.Label_scoreNum:setText(h and h or a.proxy:getMyScore())
else
a.Label_mycore:setVisible(false)
a.Label_scoreNum:setVisible(false)
end
end)
end
function getCityRank(a)
a.Image_bg_person:setVisible(false)
a.Image_bg_group:setVisible(true)
a.proxy:getCityRank(function(b)
a._listViewAdapter:resetData(b)
end)
end
function getListData(a)
local b={}
if a.dayIndex==g.firstRideConst.RANK_TAB.TAB_CAMP then
a:getCityRank()
elseif a.dayIndex==g.firstRideConst.RANK_TAB.TAB_CUR_RANK then
a:getCurRank()
elseif a.dayIndex==g.firstRideConst.RANK_TAB.TAB_ALL_RANK then
a:getAllRank()
end
end
function refreshList(a)a:setCellCreater()a:getListData()end end)
_R("game/modules/firstRide/panel/FirstRideReportPanel",function(...) module(...,_SU"BasePanel",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
FirstRideReportCell=_RM"firstRide.cell.FirstRideReportCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TabButtonList=_RU"TabButtonList"
function getName(a)return g.panelNameConst.firstRideReportPanel end
_B(_M,"dispose",4053,"addNoter",2,"removeNoter",2,"ctor",3005,"dataReady",2357,"loadRes",2,"removeRes",2)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_zhanbao")
a:initWidgetVariables(a.panel)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initWidgetVariables(a.panel)
a:initPanel()
a:refreshPanel()
a:setOutSideClose(true,false)
end
_B(_M,"createTabEvent",533,"createTabSound",533)
function initPanel(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_zhanji,nil,80,5,1)
a._listViewAdapter:regCellCreater(a.cell_1_Creater,a)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.Button_ziji]=function()a:clickBtnListCb(g.firstRideConst.REPORT_TAB.TAB_OUR_LIST)end
a.dayIndex=g.firstRideConst.REPORT_TAB.TAB_OUR_LIST
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.Button_ziji)
a:refreshList()
end
_B(_M,"refreshPanel",2)
function clickBtnListCb(a,b)a.dayIndex=b a:refreshList()end
function cell_1_Creater(a)
local b=FirstRideReportCell:new()
b:setCellType("FirstRideReportCell")
return b
end
function setCellCreater(a)
if a.dayIndex==g.firstRideConst.REPORT_TAB.TAB_OUR_LIST then
a._listViewAdapter:regUI(a.ListView_zhanji,nil,80,5,1)
a._listViewAdapter:regCellCreater(a.cell_1_Creater,a)
end
a._listViewAdapter:jumpToPercent(0)
end
function getReportInfo(a)
local b=g.mainData.firstRideData:getReportList()
a._listViewAdapter:resetData(b)
end
function getListData(a)
local b={}
if a.dayIndex==g.firstRideConst.REPORT_TAB.TAB_OUR_LIST then
a:getReportInfo()
end
end
function refreshList(a)a:setCellCreater()a:getListData()end end)
_R("game/modules/firstRide/panel/FirstRideRewardPreviewPanel",function(...) module(...,_SU"BasePanel",_PS)
FirstRideProxy=_RM"firstRide.FirstRideProxy"
FirstRideCampRewardCell=_RM"firstRide.cell.FirstRideCampRewardCell"
FirstRideTitleRewardCell=_RM"firstRide.cell.FirstRideTitleRewardCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TabButtonList=_RU"TabButtonList"
function getName(a)return g.panelNameConst.firstRideRewardPreviewPanel end
_B(_M,"dispose",4053,"addNoter",2,"removeNoter",2,"ctor",3005,"dataReady",2357,"loadRes",2,"removeRes",2)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_rankreward")
a:initWidgetVariables(a.panel)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initPanel()
a:refreshPanel()
a:setOutSideClose(true,false)
end
_B(_M,"createTabEvent",533,"createTabSound",533)
function initPanel(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_rewards,nil,80,0,1)
a._listViewAdapter:regCellCreater(a.cell_1_Creater,a)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.Button_group_reward]=function()a:clickBtnListCb(g.firstRideConst.REWARD_TAB.TAB_CAMP)end
b[a.Button_chusai]=function()a:clickBtnListCb(g.firstRideConst.REWARD_TAB.TAB_PRELIM)end
b[a.Button_juesai]=function()a:clickBtnListCb(g.firstRideConst.REWARD_TAB.TAB_FINALS)end
b[a.Button_juesai_0]=function()a:clickBtnListCb(g.firstRideConst.REWARD_TAB.TAB_TITLE)end
a.dayIndex=g.firstRideConst.REWARD_TAB.TAB_CAMP
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.Button_group_reward)
a:refreshList()
end
_B(_M,"refreshPanel",2)
function clickBtnListCb(a,b)a.dayIndex=b a:refreshList()end
function cell_1_Creater(a)
local b=FirstRideCampRewardCell:new()
b:setCellType("FirstRideCampRewardCell")
return b
end
function cell_2_Creater(a)
local b=FirstRideTitleRewardCell:new()
b:setCellType("FirstRideTitleRewardCell")
return b
end
function setCellCreater(a)
if a.dayIndex==g.firstRideConst.REWARD_TAB.TAB_TITLE then
a._listViewAdapter:regUI(a.ListView_rewards,nil,128,5,1,755,0)
a._listViewAdapter:regCellCreater(a.cell_2_Creater,a)
else
a._listViewAdapter:regUI(a.ListView_rewards,nil,155,5,1,655,0)
a._listViewAdapter:regCellCreater(a.cell_1_Creater,a)
end
end
function getListData(a)
local b={}
if a.dayIndex==g.firstRideConst.REWARD_TAB.TAB_TITLE then
b=g.mainData.firstRideData:getTitleRewardTab()
elseif a.dayIndex==g.firstRideConst.REWARD_TAB.TAB_CAMP then
b=g.mainData.firstRideData:getCampRewardTab()
elseif a.dayIndex==g.firstRideConst.REWARD_TAB.TAB_PRELIM then
b=g.mainData.firstRideData:getPrelimRewardTab()
elseif a.dayIndex==g.firstRideConst.REWARD_TAB.TAB_FINALS then
b=g.mainData.firstRideData:getFinalsRewardTab()
end
return b
end
function refreshList(a)
a:setCellCreater()
local b=a:getListData()
a._listViewAdapter:resetData(b)
a._listViewAdapter:selectedIndex(1)
end end)
_R("game/modules/firstRide/panel/FirstRideRoomListPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
FirstRideProxy=_RM"firstRide.FirstRideProxy"
FirstRideRoomListCell=_RM"firstRide.cell.FirstRideRoomListCell"
_B(_M,"_addNote",2,"_removeNote",2)
function ctor(a,b,c)
super.ctor(a,b,c)
a.data=c
a._list_adapter=nil
a.proxy=FirstRideProxy:ins()
a:initLayout()
a:inviteList()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_view")
a:addWidget(a.panel)
a._list_view=a.panel:getUIByName("ListView_show")
end
function inviteList(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,FirstRideRoomListCell,177,5)
a._list_adapter:jumpToPercent(0)
a._list_adapter:resetData(a.data)
end
function getName(a)return g.panelNameConst.firstRideRoomListPanel end
_B(_M,"dispose",2945) end)
_R("game/modules/firstRide/panel/FirstRideServerChoosePanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
FirstRideProxy=_RM"firstRide.FirstRideProxy"
FirstRideServerChooseCell=_RM"firstRide.cell.FirstRideServerChooseCell"
function ctor(a,b,...)
super.ctor(a)
a.proxy=FirstRideProxy:ins()
a._platformListViewAdapter=nil
a._serverListViewAdapter=nil
a:_addNote()
a:initPanel()
a:initData()
end
function initData(a)
a.proxy:getServerInfo(function(b)
g.mainData.firstRideData:resaveServerList(b.info)
a:refreshPlatformListview()
end)
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_first_ride_serverchoose")
a:addWidget(a.panel)
a.lv_platformlist=a.panel:getUIByName("ListView_platformList")
a.lv_serverlist=a.panel:getUIByName("ListView_serverList")
a:initList()
a:setOutSideClose(true)
end
function initList(a)
a._platformListViewAdapter=ListViewWithBaseCellAdapter:new()
a._platformListViewAdapter:regUI(a.lv_platformlist,FirstRideServerChooseCell,76,10,2,255,0)
a._serverListViewAdapter=ListViewWithBaseCellAdapter:new()
a._serverListViewAdapter:regUI(a.lv_serverlist,FirstRideServerChooseCell,76,10,2,255,0)
end
function refreshPlatformListview(a,b)
a._platformListViewAdapter:resetData(a:getChannelList())
a._platformListViewAdapter:selectedIndex(1)
end
function refreshServerListview(a,b)
local c=b.data
g.util.dump(g.mainData.firstRideData:getServerList(c.channel_id),"refreshServerListviewrefreshServerListview")
a._serverListViewAdapter:resetData(g.mainData.firstRideData:getServerList(c.channel_id))
a._serverListViewAdapter:selectedIndex(1)
end
function getChannelList(a)
local b={}
for c,d in pairs(g.firstRideConst.FIRST_RIDE_SERVER_CHANNEL_TAB)do
local e={_type=g.firstRideConst.FIRST_RIDE_SERVER_CHANNEL_TYPE_TAB.CHANNEL,channel_id=c,channel_name=d}
table.insert(b,e)
end
return b
end
function _addNote(a)
if not hasNotification(g.firstRideConst.FIRST_RIDE_CHANNEL_CHOOSE,a)then
regNotification(g.firstRideConst.FIRST_RIDE_CHANNEL_CHOOSE,a.refreshServerListview,a)
end
end
function _removeNote(a)
if hasNotification(g.firstRideConst.FIRST_RIDE_CHANNEL_CHOOSE,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_CHANNEL_CHOOSE,a)
end
end
function getName(a)return g.panelNameConst.firstRideServerChoosePanel end
function dispose(a)
a.proxy=nil
a:_removeNote()
if a._platformListViewAdapter then
a._platformListViewAdapter:dispose()
a._platformListViewAdapter=nil
end
if a._serverListViewAdapter then
a._serverListViewAdapter:dispose()
a._serverListViewAdapter=nil
end
super.dispose(a)
end end)
_R("game/modules/firstRide/panel/FirstRideTaskPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
FirstRideProxy=_RM"firstRide.FirstRideProxy"
FirstRideTaskCell=_RM"firstRide.cell.FirstRideTaskCell"
function _addNote(a)
if not hasNotification(g.firstRideConst.FIRST_RIDE_TASK_CHANGE,a)then
regNotification(g.firstRideConst.FIRST_RIDE_TASK_CHANGE,a.refreshUI,a)
end
end
function _removeNote(a)
if hasNotification(g.firstRideConst.FIRST_RIDE_TASK_CHANGE,a)then
removeNotification(g.firstRideConst.FIRST_RIDE_TASK_CHANGE,a)
end
end
_B(_M,"ctor",5478)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_first_ride_task")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.ListView_reward=a.panel:getUIByName("ListView_reward")
a.Label_title=a.panel:getUIByName("Label_title")
a.Button_get_all=a.panel:getUIByName("Button_get_all")
a.Label_recieve=a.panel:getUIByName("Label_recieve")
end
function refreshUI(a)a:inviteList()a:refreshBtnState()end
function inviteList(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a.ListView_reward,FirstRideTaskCell,134,5)
local b=g.mainData.firstRideData:getPeriodFirstRide()
if b.period==g.firstRideConst.FIRST_RIDE_PERIOD_FIGHT then
a.Label_title:setText(lang("ui_3984"))
a._list_adapter:resetData(g.mainData.firstRideData:getFightTaskData())
elseif b.period==g.firstRideConst.FIRST_RIDE_PERIOD_FINAL then
a.Label_title:setText(lang("translate_3412"))
a._list_adapter:resetData(g.mainData.firstRideData:getFinalTaskData())
end
end
function refreshBtnState(a)
if g.mainData.firstRideData:checkTaskHasCanReceive()then
g.util:shader(a.Button_get_all,0)
a.Button_get_all:setTouchEnabled(true)
else
g.util:shader(a.Button_get_all,1)
a.Button_get_all:setTouchEnabled(false)
end
end
function getAllReward(a)a.proxy:csGetAllTaskReward()end
function _creatEventTb(a)
local b={}
b.Button_get_all=function()a:getAllReward()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_get_all=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst.firstRideTaskPanel end
_B(_M,"dispose",3558) end)
