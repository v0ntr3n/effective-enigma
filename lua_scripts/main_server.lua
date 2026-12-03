local CALLER_SOURCE=(debug and debug.getinfo and debug.getinfo(1,"S")and debug.getinfo(1,"S").source)or""
local function loadBootstrap()
if type(rawget(_G,"Bootstrap"))=="table"then return _G.Bootstrap end
local a=rawget(_G,"ori_require")or require
for b,c in ipairs({"bootstrap/Bootstrap","bootstrap.Bootstrap","scripts/bootstrap/Bootstrap","./scripts/bootstrap/Bootstrap"})do
local d,e=pcall(a,c)
if d and type(e)=="table"then return e end
end
local f=string.match(string.gsub(string.gsub(CALLER_SOURCE,"^@",""),"\\","/"),"^(.*)/[^/]+$")
or(os and os.getenv and os.getenv("KESTREL_SCRIPTS_DIR"))
or"."
local g,h=loadfile(f.."/bootstrap/Bootstrap.lua")
if not g then
g,h=loadfile("./scripts/bootstrap/Bootstrap.lua")
end
assert(g,"Unable to load bootstrap/Bootstrap.lua: "..tostring(h))
local i=g()
package.loaded["bootstrap/Bootstrap"]=i
package.loaded["bootstrap.Bootstrap"]=i
return i
end
local Bootstrap=loadBootstrap()
local HeadlessStubs,SCRIPT_ROOT,REPO_ROOT=Bootstrap.initServerEnvironment({
callerSource=CALLER_SOURCE,
})
local baselineGlobals=nil
local BATTLE_PREWARM_TABLES={
"csv.battle_config","csv.buff_condition","csv.buffer","csv.hero",
"csv.monster_tmpl","csv.monster","csv.skill","csv.target",
"csv.item_godAnimal","csv.item_topAnimal",
}
local function loadServerBattleSubsystems()
g.serverFightConfig=require("game.battle.fight.FightConfig")
g.buffManager=require("game.manager.BuffManager")
g.serverFightProxy=require("game.battle.fight.FightProxy"):ins()
g.serverFightOperateLogic=require("game.battle.fight.FightOperateLogic")
g.serverFightReportCreater=require("game.battle.fight.FightReportCreater"):ins()
end
local function run()
Bootstrap.bootstrapServerRuntime(HeadlessStubs,SCRIPT_ROOT,REPO_ROOT)
for a=1,#BATTLE_PREWARM_TABLES do
require(BATTLE_PREWARM_TABLES[a])
end
loadServerBattleSubsystems()
end
function clearCache()
if not baselineGlobals then return end
for a in pairs(_G)do
if not baselineGlobals[a]then _G[a]=nil end
end
_G.IS_SERVER=true
end
local function clearNestedModuleTable(a)
local b=string.match(a,"^([^/]+)/")
if b and type(rawget(_G,b))=="table"then
local c,d=_G,{}
for e in string.gmatch(a,"[^/]+")do d[#d+1]=e end
for f=1,#d-1 do
if type(c[d[f]])~="table"then return end
c=c[d[f]]
end
c[d[#d]]=nil
else
_G[a]=nil
end
end
function reloadFightLua()
log(2,"*******reloadFightLua********")
local a={}
for b in pairs(package.loaded)do
if type(b)=="string"then
local c=string.gsub(string.gsub(string.gsub(b,"^%./",""),"^scripts/",""),"%.","/")
if string.find(c,"^game/battle/")
or c=="game/manager/BuffManager"
or c=="lib/RandomSeed"
or c=="game/struct/security/SecurityInt"
then
a[#a+1]=b
end
end
end
for d,e in ipairs(a)do
local f=package.loaded[e]
if type(f)=="table"then
Bootstrap.unmarkSeeall(f)
setmetatable(f,nil)
end
package.loaded[e]=nil
if g and g.__loaded then g.__loaded[e]=nil end
local h=string.gsub(string.gsub(string.gsub(e,"%.","/"),"^%./",""),"^scripts/","")
clearNestedModuleTable(h)
end
_G.FightUtils=nil
_G.FightReportCreater=nil
_G.FightTargetsSelecter=nil
_G.IS_SERVER=true
loadServerBattleSubsystems()
end
function doBattle(a,b)
assert(type(a)=="table"and type(a.battleInfo)=="table","doBattle: invalid battle packet `ret`")
local c=os.clock()
log(2,"服务端参数: 1.: "..tostring(a).." 2.: "..tostring(b))
log(2,"fightBeginMemory(MB): "..tostring(collectgarbage("count")/1024))
_G.IS_SERVER=true
local d={
fightCondition=a.battleInfo.endCondition or{},
bgPic=a.battleInfo.bgPic,
isNeedRoundData=a.battleInfo.isNeedRoundData,
}
g.serverFightProxy:clearData()
g.serverFightProxy:setFightBaseData(d)
g.serverFightProxy:setFightData(a)
if b then
log(2,"report is exist")
local e=b
if type(e)=="string"then e=amf3 .decode(GameUtil:unzipData(e))end
if type(e)=="table"then
e.fightBaseData=e.fightBaseData or d
g.serverFightProxy:decodeFightReport(e)
end
end
local f=g.serverFightOperateLogic:new()
_G._FIGHTLOGIC=f
f:start()
local h=g.serverFightReportCreater:getReport()
if rawget(_G,"IS_FORCELOG")then
log(2,"打印战报")
g.util.dump(h)
end
f:stop()
_G._FIGHTLOGIC=nil
_G.fightRandomSeed=nil
local i=os.clock()-c
h.runTime=i
log(2,"fightOverMemory(MB): "..tostring(collectgarbage("count")/1024))
log(2,"run time: "..tostring(a.brid)..","..tostring(i))
return h
end
serverFight=rawget(_G,"serverFight")or doBattle
local function main()
run()
baselineGlobals={}
for a in pairs(_G)do baselineGlobals[a]=true end
end
local bootOk,bootErr=Bootstrap.xpcallMain(main)
if not bootOk then
error(bootErr,0)
end
