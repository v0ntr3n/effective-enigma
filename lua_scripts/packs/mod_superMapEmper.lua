local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _RC=_P.rc
_R("game/modules/superMapEmper/enterView/SuperMapTimeUtil",function(...) module(...,_PS)
SuperMapEmperConst=_RC"SuperMapEmperConst"
SECONEDS_DAY=24*3600
clanConfig=nil
config=nil
phaseArry=nil
sessionPhasesArry=nil
function getMatchConfigDB(a)
local b={}
b.function_begin=20240403
b.week_battle_day={6}
b.last_days=7
b.process={{200000,204100}}
b.protected_mode=10
b.enter_battlefield=120
b.total_number=1
b.total_combat_power=100
b.sign_in_num=1000
b.stage1_time=600
b.stage2_time=600
b.stage3_time={180,180,180,180,180,300}
b.stage4_time=60
if not config then
config=g.databaseManager.clanContendEmperReader:getRowById(1)
end
end
function getCleanConfigDB(a)
if not clanConfig then
clanConfig=g.festivalManager:getDb(g.festivalConst.ACTIVITY_CLAN_BATTLE):getRowById(1)
end
end
function cleanBattleIsOpen(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_CLAN_BATTLE)then
return false
end
a:getMatchConfigDB()
a:getCleanConfigDB()
local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_CLAN_BATTLE).startTime
local c=clanConfig.activityPreviewTime
local d=g.timeUtil:getSecondByStr(c[1])
local e=g.timeManager:getServerTime()
return e>b+d
end
function getRoundAndBeiginTime(a,b)
local c=b or g.timeManager:getServerTime()
local d=g.festivalManager:getDb(g.festivalConst.ACTIVITY_CLAN_BATTLE).startTime
local e=config.last_days*SECONEDS_DAY
local f=clanConfig.activityPreviewTime
local h=g.timeUtil:getSecondByStr(f[1])
local i=math.floor((c-d-h)/e)
return i,d+i*e+h
end
_B(_M,"getTotalSession",195,"getIsMonthly",946)
function getCurSessionPhases(a,b)
b=b or 1
if not sessionPhasesArry then
sessionPhasesArry=a:getSessionPhases()
end
return sessionPhasesArry[b]
end
function getSessionPhases(a)
local b={}
local c=a:getAllPhases()
for d=1,a:getTotalSession()do
local e={}
for f,g in ipairs(c)do
table.insert(e,g[3],{g[1],g[2]})
end
table.insert(b,d,e)
end
return b
end
_B(_M,"getCurPhases",5820,"getAllPhases",1481)
function reBuildPhase(a)
local b=0
local c={}
local d=nil
local e=config.enter_battlefield
local f=config.last_days
local h=config.week_battle_day[1]
local i=SuperMapEmperConst.CLANBATTLE_PHASE
g.util.dump(clanConfig,"clanConfigclanConfig==========")
local j=clanConfig.clanMateTime
local k=clanConfig.rankShowTime
local l=clanConfig.activityPreviewTime
local m,n=a:_getPhaseRange({l[1],l[2]},0)
local o=m
local p=f*SECONEDS_DAY-clanConfig.shifting_time
table.insert(c,{b,n-m,i.PREPARATION_PHASE,1})
b=n-m
table.insert(c,{b,b+j,i.MATCHING_PHASE,1})
b=b+j
m,n=a:_getPhaseRange(config.process[1],0)
local q=n-m
local r={i.ACTIVITY1_PHASE,i.ACTIVITY2_PHASE,i.ACTIVITY3_PHASE,
i.ACTIVITY4_PHASE,i.ACTIVITY5_PHASE,i.ACTIVITY6_PHASE}
for s=1,clanConfig.themeCount do
if s==clanConfig.themeCount then
table.insert(c,{b,b+m-e,r[s],s})
b=b+m-e
else
n=b+SECONEDS_DAY
table.insert(c,{b,n,r[s],s})
b=n
end
end
n=b+e
table.insert(c,{b,n,i.COMPETITION_PREPARE,h})
table.insert(c,{n,n+config.stage1_time,i.COMPETITION_BRAWL_PHASE,h})
b=n+config.stage1_time
table.insert(c,{b,b+config.stage2_time,i.COMPETITION_SECOND,h})
b=b+config.stage2_time
local t={"COMPETITION_ROB1","COMPETITION_ROB2","COMPETITION_ROB3","COMPETITION_ROB4","COMPETITION_ROB5","COMPETITION_ROB6"}
for u,v in ipairs(config.stage3_time)do
table.insert(c,{b,b+config.stage3_time[u],i[t[u]],h})
b=b+config.stage3_time[u]
end
table.insert(c,{b,b+config.stage4_time,i.COMPETITION_REWARD,h})
b=b+config.stage4_time
table.insert(c,{b,p-k,i.COMPETITION_BRAWL_DISPLAY_PHASE,h})
b=p-k
table.insert(c,{b,p,i.COMPETITION_DISPLAY_PHASE,h})
table.insert(c,{p,f*SECONEDS_DAY,i.COMPETITION_CLOSE_PHASE,h})
return c
end
_B(_M,"_getPhaseRange",4965)
function getBattleTime(a)
local b,c=a:getRoundAndBeiginTime()
local d=a:getCurSessionPhases()[SuperMapEmperConst.CLANBATTLE_PHASE.COMPETITION_BRAWL_PHASE][1]
local e=a:getCurSessionPhases()[SuperMapEmperConst.CLANBATTLE_PHASE.COMPETITION_REWARD][2]
return g.timeUtil:getSendTime1(c+d),g.timeUtil:getSendTime1(c+e)
end
function getThemeEndTime(a)
local b,c=a:getRoundAndBeiginTime()
local d=a:getCurSessionPhases()
return d[SuperMapEmperConst.CLANBATTLE_PHASE.COMPETITION_BRAWL_DISPLAY_PHASE][2]+c
end
function getcountDown(a)
local b,c=a:getRoundAndBeiginTime()
local d=a:getCurPhases()
return d[3],d[1]+c,d[2]+c,d[4]
end
function getLastDaycountDown(a)
local b,c=a:getRoundAndBeiginTime()
local d=SuperMapEmperConst.CLANBATTLE_PHASE.COMPETITION_BRAWL_DISPLAY_PHASE
local e=a:getCurSessionPhases()
return e[d][2]+c
end
function getTimeByPhase(a,b)
local c,d=a:getRoundAndBeiginTime()
local e=a:getCurSessionPhases()[b]
return e[1]+d,e[2]+d
end end)
