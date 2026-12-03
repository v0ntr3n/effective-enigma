local EXIT_OK=0
local EXIT_FAIL=1
local EXIT_USAGE=2
local IS_WINDOWS=(package.config and string.sub(package.config,1,1)=="\\")or false
local function normPath(a)
if not a or a==""then return nil end
local b=string.gsub(tostring(a),"\\","/")
if#b>1 then
b=string.gsub(b,"/+$","")
end
return b
end
local function fileExists(a)
if not a or a==""then return false end
local b=io.open(a,"rb")
if b then
b:close()
return true
end
return false
end
local function getSelfDir()
local a=debug and debug.getinfo and debug.getinfo(1,"S")
local b=(a and a.source)or""
if string.sub(b,1,1)=="@"then
b=normPath(string.sub(b,2))
local c=b and string.match(b,"^(.*)/[^/]+$")
if c and c~=""then return c end
end
return"."
end
local SELF_DIR=getSelfDir()
local function splitCsv(a)
local b={}
if not a or a==""then return b end
for c in string.gmatch(a,"[^,]+")do
local d=string.match(c,"^%s*(.-)%s*$")
if d~=""then
b[#b+1]=d
end
end
return b
end
local function formatInt(a)
local b=tonumber(a)or 0
local c=""
if b<0 then
c="-"
b=-b
end
local d=tostring(math.floor(b+0.5))
local e=string.reverse(d)
e=string.gsub(e,"(%d%d%d)","%1,")
e=string.gsub(e,",$","")
return c..string.reverse(e)
end
local USAGE_TEXT=[[
Kestrel Headless 3v3 Battle CLI Runner (LuaJIT 2.1 x64 + SQLite3 FFI)

Usage:
  luajit run_headless_battle_cli.lua [options]

Path Discovery Options:
  --scripts-dir <dir>       Path to Lua scripts root containing main_server.lua
                            (or set env KESTREL_SCRIPTS_DIR)
  --db-dir <dir>            Path to SQLite database folder containing hero.db,
                            monster.db, skill.db, fightBaseData.db
                            (or set env KESTREL_DB_DIR)

Matchup & Roster Options:
  --preset <name>           Named 3v3 preset:
                              three-kingdoms     Shu (201,202,204) vs Wei (101,102,106) [default]
                              qun-vs-wu          Qun (401,402,403) vs Wu (301,302,304)
                              heroes-vs-monsters 3 DB heroes vs 3 DB monsters
                              all                Run all 3 presets sequentially
  --team1 <spec>            Comma-separated 1..6 unit htid[@slot] list (slots 1..6)
                            Example: --team1 201@1,202@2,204@5
  --team2 <spec>            Comma-separated 1..6 unit htid[@slot] list (slots 1..6)
                            Example: --team2 101@1,102@2,106@5  or  100001,100002,100003
  --seed <uint32>           Deterministic battle PRNG seed (default: 20261127)
  --level <int>             Unit level for generated packets (default: 60)
  --team1-hp <int>          Base HP per Team 1 unit (default: 360000)
  --team2-hp <int>          Base HP per Team 2 unit (default: 240000)
  --team1-atk <int>         Base ATK per Team 1 unit (default: 18500)
  --team2-atk <int>         Base ATK per Team 2 unit (default: 13500)
  --team1-def <int>         Base DEF per Team 1 unit (default: 3000)
  --team2-def <int>         Base DEF per Team 2 unit (default: 2800)

Verification, Inspection & Output Options:
  --runs <int>              Execute N consecutive simulations per matchup for
                            determinism & throughput benchmarking (default: 1)
  --verify-replay           Verify table & zlib+AMF3 binary replay parity [default]
  --no-verify-replay        Skip replay verification
  --verify-reload           Verify reloadFightLua() + clearCache() parity [default]
  --no-verify-reload        Skip hot-reload verification
  --list-heroes [limit]     List playable heroes from hero.db + skill.db and exit
  --list-monsters [limit]   List playable monsters from monster.db + skill.db and exit
  --json-out <file>         Write structured JSON battle & verification report
  --log-level <1..5>        Engine log threshold (default: 4 = ERROR+, 2 = INFO)
  -v, --verbose             Enable verbose engine logs & per-round action breakdown
  -q, --quiet               Minimal single-line pass/fail summary
  -h, --help                Show this help message and exit
]]
local function parseArgs(a)
local b={
scriptsDir=nil,
dbDir=nil,
preset="three-kingdoms",
team1Spec=nil,
team2Spec=nil,
seed=20261127,
level=60,
team1Hp=360000,
team2Hp=240000,
team1Atk=18500,
team2Atk=13500,
team1Def=3000,
team2Def=2800,
runs=1,
verifyReplay=true,
verifyReload=true,
listHeroes=nil,
listMonsters=nil,
jsonOut=nil,
logLevel=4,
verbose=false,
quiet=false,
help=false,
}
local c=1
local d=a and#a or 0
local function e(b)
c=c+1
if c>d or a[c]==nil then
io.stderr:write(string.format("[CLI ERROR] Missing argument for %s\n",b))
os.exit(EXIT_USAGE)
end
return a[c]
end
local function f(a,b)
local c=e(a)
local d=tonumber(c)
if not d or math.floor(d)~=d or(b and d<b)then
io.stderr:write(string.format("[CLI ERROR] Invalid integer '%s' for %s\n",tostring(c),a))
os.exit(EXIT_USAGE)
end
return d
end
while c<=d do
local g=a[c]
if g=="-h"or g=="--help"then
b.help=true
elseif g=="--scripts-dir"then
b.scriptsDir=normPath(e(g))
elseif g=="--db-dir"then
b.dbDir=normPath(e(g))
elseif g=="--preset"then
b.preset=string.lower(e(g))
elseif g=="--team1"then
b.team1Spec=e(g)
elseif g=="--team2"then
b.team2Spec=e(g)
elseif g=="--seed"then
b.seed=f(g,1)
elseif g=="--level"then
b.level=f(g,1)
elseif g=="--team1-hp"then
b.team1Hp=f(g,1)
elseif g=="--team2-hp"then
b.team2Hp=f(g,1)
elseif g=="--team1-atk"then
b.team1Atk=f(g,1)
elseif g=="--team2-atk"then
b.team2Atk=f(g,1)
elseif g=="--team1-def"then
b.team1Def=f(g,0)
elseif g=="--team2-def"then
b.team2Def=f(g,0)
elseif g=="--runs"then
b.runs=f(g,1)
elseif g=="--verify-replay"then
b.verifyReplay=true
elseif g=="--no-verify-replay"then
b.verifyReplay=false
elseif g=="--verify-reload"then
b.verifyReload=true
elseif g=="--no-verify-reload"then
b.verifyReload=false
elseif g=="--list-heroes"then
local h=a[c+1]
if h and string.match(h,"^%d+$")then
b.listHeroes=tonumber(h)
c=c+1
else
b.listHeroes=20
end
elseif g=="--list-monsters"then
local i=a[c+1]
if i and string.match(i,"^%d+$")then
b.listMonsters=tonumber(i)
c=c+1
else
b.listMonsters=20
end
elseif g=="--json-out"then
b.jsonOut=e(g)
elseif g=="--log-level"then
b.logLevel=f(g,1)
elseif g=="-v"or g=="--verbose"then
b.verbose=true
if b.logLevel>2 then b.logLevel=2 end
elseif g=="-q"or g=="--quiet"then
b.quiet=true
else
io.stderr:write(string.format("[CLI ERROR] Unknown flag '%s'. Run with --help for usage.\n",tostring(g)))
os.exit(EXIT_USAGE)
end
c=c+1
end
return b
end
local opts=parseArgs(arg)
if opts.help then
io.stdout:write(USAGE_TEXT)
os.exit(EXIT_OK)
end
local origGetenv=os.getenv
local function resolveScriptsDir(a)
local b=normPath(origGetenv and origGetenv("KESTREL_SCRIPTS_DIR"))
local c={}
if a then c[#c+1]=a end
if b then c[#c+1]=b end
local d={
"./scripts",
".",
SELF_DIR,
SELF_DIR.."/scripts",
SELF_DIR.."/..",
SELF_DIR.."/../scripts",
"../lua_scripts",
"../Resources_Axmol_Converted/Resources/scripts",
"D:/AI/OMG3Q/lua_scripts",
"D:/AI/OMG3Q/Resources_Axmol_Converted/Resources/scripts",
}
for e,f in ipairs(d)do
c[#c+1]=normPath(f)
end
for g,h in ipairs(c)do
if h and fileExists(h.."/main_server.lua")and fileExists(h.."/bootstrap/HeadlessStubs.lua")then
return h,c
end
end
return nil,c
end
local REQUIRED_DBS={"hero.db","monster.db","skill.db","fightBaseData.db"}
local function checkDbDirComplete(a)
if not a then return false,REQUIRED_DBS end
local b={}
for c,d in ipairs(REQUIRED_DBS)do
if not fileExists(a.."/"..d)then
b[#b+1]=d
end
end
return(#b==0),b
end
local function resolveDbDir(a,b)
local c=normPath(origGetenv and origGetenv("KESTREL_DB_DIR"))
local d=b and(string.match(b,"^(.*)/scripts$")or(b.."/.."))
local e={}
if a then e[#e+1]=a end
if c then e[#e+1]=c end
if d then
e[#e+1]=normPath(d.."/res/database")
e[#e+1]=normPath(d.."/Resources/res/database")
e[#e+1]=normPath(d.."/database")
e[#e+1]=normPath(d.."/../Resources_Axmol_Converted/Resources/res/database")
end
local f={
"./res/database",
"./Resources/res/database",
"./database",
SELF_DIR.."/res/database",
SELF_DIR.."/../res/database",
"../Resources_Axmol_Converted/Resources/res/database",
"D:/AI/OMG3Q/Resources_Axmol_Converted/Resources/res/database",
}
for g,h in ipairs(f)do
e[#e+1]=normPath(h)
end
for i,j in ipairs(e)do
local k=checkDbDirComplete(j)
if k then return j,e end
end
return nil,e
end
local scriptsDir,triedScriptDirs=resolveScriptsDir(opts.scriptsDir)
if not scriptsDir then
io.stderr:write("[BOOT ERROR] Could not locate main_server.lua + bootstrap/HeadlessStubs.lua.\n")
io.stderr:write("  Pass --scripts-dir <path> or set KESTREL_SCRIPTS_DIR.\n")
io.stderr:write("  Searched: "..table.concat(triedScriptDirs,", ").."\n")
os.exit(EXIT_USAGE)
end
local dbDir,triedDbDirs=resolveDbDir(opts.dbDir,scriptsDir)
if not dbDir then
io.stderr:write("[BOOT ERROR] Could not locate required SQLite databases ("..table.concat(REQUIRED_DBS,", ")..").\n")
io.stderr:write("  Pass --db-dir <path> or set KESTREL_DB_DIR.\n")
io.stderr:write("  Searched: "..table.concat(triedDbDirs,", ").."\n")
os.exit(EXIT_USAGE)
end
os.getenv=function(a)
if a=="KESTREL_DB_DIR"then
return dbDir
elseif a=="KESTREL_SCRIPTS_DIR"then
return scriptsDir
end
return origGetenv and origGetenv(a)or nil
end
local loadedFfiLibs={sqlite=nil,zlib=nil}
do
local okFfi,ffi=pcall(require,"ffi")
if okFfi and ffi and type(ffi.load)=="function"then
local rawFfiLoad=ffi.load
local sqliteFallbacks={}
local envSqlite=origGetenv and origGetenv("KESTREL_SQLITE_DLL")
if envSqlite and envSqlite~=""then sqliteFallbacks[#sqliteFallbacks+1]=envSqlite end
if IS_WINDOWS then
sqliteFallbacks[#sqliteFallbacks+1]="sqlite3.dll"
sqliteFallbacks[#sqliteFallbacks+1]="winsqlite3.dll"
sqliteFallbacks[#sqliteFallbacks+1]="winsqlite3"
else
sqliteFallbacks[#sqliteFallbacks+1]="libsqlite3.so.0"
sqliteFallbacks[#sqliteFallbacks+1]="libsqlite3.so"
sqliteFallbacks[#sqliteFallbacks+1]="libsqlite3.dylib"
end
local zlibFallbacks={}
local envZlib=origGetenv and origGetenv("KESTREL_ZLIB_DLL")
if envZlib and envZlib~=""then zlibFallbacks[#zlibFallbacks+1]=envZlib end
if IS_WINDOWS then
zlibFallbacks[#zlibFallbacks+1]="zlib1.dll"
zlibFallbacks[#zlibFallbacks+1]="zlib.dll"
zlibFallbacks[#zlibFallbacks+1]="zdll.dll"
else
zlibFallbacks[#zlibFallbacks+1]="libz.so.1"
zlibFallbacks[#zlibFallbacks+1]="libz.so"
zlibFallbacks[#zlibFallbacks+1]="libz.dylib"
end
ffi.load=function(a,b)
local c,d=pcall(rawFfiLoad,a,b)
if c and d then
local e=string.lower(tostring(a))
if string.find(e,"sqlite",1,true)then
loadedFfiLibs.sqlite=tostring(a)
elseif e=="z"or string.find(e,"zlib",1,true)or string.find(e,"libz",1,true)then
loadedFfiLibs.zlib=tostring(a)
end
return d
end
local f=string.lower(tostring(a))
if string.find(f,"sqlite",1,true)then
for g,h in ipairs(sqliteFallbacks)do
local i,j=pcall(rawFfiLoad,h,b)
if i and j then
loadedFfiLibs.sqlite=h
return j
end
end
elseif f=="z"or string.find(f,"zlib",1,true)or string.find(f,"libz",1,true)then
for k,l in ipairs(zlibFallbacks)do
local m,n=pcall(rawFfiLoad,l,b)
if m and n then
loadedFfiLibs.zlib=l
return n
end
end
end
error(d,2)
end
end
end
_G.SERVER_LOG_LEVEL=opts.logLevel
local bootStartClock=os.clock()
local mainServerFile=scriptsDir.."/main_server.lua"
local bootOk,bootErr=xpcall(function()
dofile(mainServerFile)
end,function(a)
return tostring(a).."\n"..debug.traceback("",2)
end)
if not bootOk then
io.stderr:write("[BOOT FAIL] Failed to initialize "..mainServerFile..":\n"..tostring(bootErr).."\n")
os.exit(EXIT_FAIL)
end
local bootMs=(os.clock()-bootStartClock)*1000.0
if _G.IS_SERVER~=true or type(_G.doBattle)~="function"or type(_G.g)~="table"or not _G.g.databaseManager then
io.stderr:write("[BOOT FAIL] main_server.lua did not initialize IS_SERVER, doBattle(), or g.databaseManager.\n")
os.exit(EXIT_FAIL)
end
local COUNTRY_NAMES={
[1]="Wei",
[2]="Shu",
[3]="Wu",
[4]="Qun",
}
local function safeGetRow(a,b)
if not a or b==nil then return nil end
local c,d=pcall(function()return a:checkHasId(b)end)
if not c or not d then return nil end
local e,f=pcall(function()return a:getRowById(b)end)
if e and type(f)=="table"then
return f
end
return nil
end
local function inspectSkill(a)
local b=tonumber(a)
if not b then return nil end
local c=safeGetRow(g.databaseManager.skillReader,b)
if not c then return nil end
local d=(type(c.phase_coef)=="table"and#c.phase_coef>0)
return{
id=b,
name=tostring(c.name or("Skill#"..tostring(b))),
validCoef=d,
}
end
local function resolveUnitSpec(a,b)
local c=tonumber(a)
if not c then
return nil,string.format("Invalid numeric htid '%s'",tostring(a))
end
local d=nil
local e=nil
if g.heroConst and g.heroConst.isHero and g.heroConst.isHero(c)then
d=safeGetRow(g.databaseManager.heroReader,c)
if d then e="hero"end
end
if not d then
d=safeGetRow(g.databaseManager.monsterReader,c)
if d then e="monster"end
end
if not d then
d=safeGetRow(g.databaseManager.heroReader,c)
if d then e="hero"end
end
if not d then
return nil,string.format("Unit htid=%d not found in hero.db or monster.db",c)
end
local f=inspectSkill(d.com_atk)
local h=inspectSkill(d.angry_atk)
if not f or not h then
return nil,string.format(
"Unit htid=%d (%s) references missing skill IDs (com_atk=%s, angry_atk=%s) in skill.db",
c,tostring(d.name or"?"),tostring(d.com_atk),tostring(d.angry_atk)
)
end
local i=tonumber(d.country)or((e=="monster")and 4 or 1)
return{
htid=c,
kind=e,
name=tostring(d.name or d.tplname or(e.."#"..tostring(c))),
country=i,
countryName=COUNTRY_NAMES[i]or("C"..tostring(i)),
qualification=tonumber(d.qualification)or 0,
normSkillId=f.id,
normSkillName=f.name,
rageSkillId=h.id,
rageSkillName=h.name,
validCoef=f.validCoef and h.validCoef,
slot=b,
}
end
local function autoPickUnits(a,b)
local c=a and g.databaseManager.monsterReader or g.databaseManager.heroReader
local d=c:getAllIds()
local e={}
for f,h in ipairs(d)do
local i=g.heroConst.isHero(h)
if(a and not i)or((not a)and i)then
local j=resolveUnitSpec(h,#e+1)
if j and j.validCoef then
e[#e+1]=j
if#e>=b then break end
end
end
end
return e
end
if opts.listHeroes or opts.listMonsters then
local isMonster=(opts.listMonsters~=nil)
local limit=isMonster and opts.listMonsters or opts.listHeroes
local reader=isMonster and g.databaseManager.monsterReader or g.databaseManager.heroReader
local allIds=reader:getAllIds()
io.stdout:write(string.format(
"=== %s Roster (%s.db: %s total rows, showing up to %d playable units) ===\n",
isMonster and"Monster"or"Hero",
isMonster and"monster"or"hero",
formatInt(#allIds),
limit
))
io.stdout:write(string.format("%-8s %-6s %-6s %-14s %-14s %s\n",
"HTID","FACTION","QUAL","COM_ATK","ANGRY_ATK","NAME"))
local shown=0
for _,rawId in ipairs(allIds)do
if isMonster or tonumber(rawId)>=101 or limit>50 then
local spec=resolveUnitSpec(rawId,nil)
if spec and spec.validCoef then
io.stdout:write(string.format("%-8d %-6s %-6d %-14d %-14d %s\n",
spec.htid,spec.countryName,spec.qualification,
spec.normSkillId,spec.rageSkillId,spec.name))
shown=shown+1
if shown>=limit then break end
end
end
end
os.exit(EXIT_OK)
end
local function parseTeamSpecString(a,b)
local c=splitCsv(a)
if#c<1 or#c>6 then
io.stderr:write(string.format("[CLI ERROR] %s must contain 1..6 units (got %d)\n",b,#c))
os.exit(EXIT_USAGE)
end
local d={}
local e={}
for f,g in ipairs(c)do
local h,i=string.match(g,"^(%d+)@(%d+)$")
local j=tonumber(h or g)
local k=tonumber(i)or f
if not j then
io.stderr:write(string.format("[CLI ERROR] Invalid unit token '%s' in %s (expected <htid> or <htid>@<slot>)\n",g,b))
os.exit(EXIT_USAGE)
end
if k<1 or k>6 or d[k]then
io.stderr:write(string.format("[CLI ERROR] Invalid or duplicate formation slot %d in %s (allowed: 1..6)\n",k,b))
os.exit(EXIT_USAGE)
end
d[k]=true
local l,m=resolveUnitSpec(j,k)
if not l then
io.stderr:write(string.format("[DB ERROR] %s: %s\n",b,tostring(m)))
os.exit(EXIT_FAIL)
end
e[#e+1]=l
end
return e
end
local function buildPresetMatchups()
if opts.team1Spec or opts.team2Spec then
local a=opts.team1Spec
and parseTeamSpecString(opts.team1Spec,"--team1")
or parseTeamSpecString("201@1,202@2,204@5","default --team1")
local b=opts.team2Spec
and parseTeamSpecString(opts.team2Spec,"--team2")
or parseTeamSpecString("101@1,102@2,106@5","default --team2")
return{
{
id="custom-3v3",
title="Custom 3v3 Matchup",
isPVP=1,
team1=a,
team2=b,
},
}
end
local c={}
local function d()
c[#c+1]={
id="three-kingdoms",
title="Shu Vanguard vs Wei Strategists (PvP 3v3)",
isPVP=1,
team1=parseTeamSpecString("201@1,202@2,204@5","preset:three-kingdoms:team1"),
team2=parseTeamSpecString("101@1,102@2,106@5","preset:three-kingdoms:team2"),
}
end
local function e()
c[#c+1]={
id="qun-vs-wu",
title="Qun Warlords vs Wu Admirals (PvP 3v3)",
isPVP=1,
team1=parseTeamSpecString("401@1,402@2,403@5","preset:qun-vs-wu:team1"),
team2=parseTeamSpecString("301@1,302@2,304@5","preset:qun-vs-wu:team2"),
}
end
local function f()
local a=autoPickUnits(false,3)
local b=autoPickUnits(true,3)
if#a<3 or#b<3 then
io.stderr:write("[DB ERROR] Could not auto-pick 3 playable heroes and 3 playable monsters.\n")
os.exit(EXIT_FAIL)
end
c[#c+1]={
id="heroes-vs-monsters",
title="Heroes vs Dungeon Monsters (PvE 3v3)",
isPVP=0,
team1=a,
team2=b,
}
end
if opts.preset=="three-kingdoms"then
d()
elseif opts.preset=="qun-vs-wu"then
e()
elseif opts.preset=="heroes-vs-monsters"then
f()
elseif opts.preset=="all"then
d()
e()
f()
else
io.stderr:write(string.format(
"[CLI ERROR] Unknown --preset '%s' (expected: three-kingdoms, qun-vs-wu, heroes-vs-monsters, all)\n",
tostring(opts.preset)
))
os.exit(EXIT_USAGE)
end
return c
end
local function buildUnitPacket(a,b,c,d,e,f,g)
local h=tonumber(b.slot)or 1
local i=math.floor(d*(h<=3 and 1.04 or 0.96))
local j=math.floor(e*(h<=3 and 0.98 or 1.04))
local k=math.floor(f*(h<=3 and 1.05 or 0.95))
return{
hid=a,
htid=b.htid,
position=h,
level=c,
maxHp=i,
curHp=i,
maxRage=200,
curRage=g,
rage_cost=100,
country=b.country,
dress_id=0,
awake_rank=0,
awake_level=0,
arrSkill={
{b.normSkillId,1},
{b.rageSkillId,1},
},
hpBase=i,
finalHp=i,
meleeAtkBase=j,
magicAtkBase=j,
generalAtkBase=j,
finalAtk=j,
meleeDefBase=k,
magicDefBase=k,
finalMeleeDef=k,
finalMagicDef=k,
leadBase=1000,
forceBase=1000,
intellectBase=1000,
speedBase=1000+(7-h)*15,
hitPercent=10000,
critPercent=2500,
critDamageRatio=15000,
}
end
local function buildBattleRet(a,b,c)
local d={}
for e,f in ipairs(a.team1)do
local g=(e==1 or e==3)and 100 or 50
d[e]=buildUnitPacket(100+e,f,opts.level,opts.team1Hp,opts.team1Atk,opts.team1Def,g)
end
local h={}
for i,j in ipairs(a.team2)do
local k=(i==1)and 100 or 50
h[i]=buildUnitPacket(200+i,j,opts.level,opts.team2Hp,opts.team2Atk,opts.team2Def,k)
end
return{
brid=string.format("BR_CLI_%s_%d_%s",string.upper(string.gsub(a.id,"[^%w]","_")),b,tostring(c or"1")),
arrSeed={b},
atkTurn=1,
userInfo={
[1]={uid=1001,uname="Team1_Attacker",level=opts.level,fight_force=#d*60000,dress_id=0},
[2]={uid=2002,uname="Team2_Defender",level=opts.level,fight_force=#h*50000,dress_id=0},
},
battleInfo={
isPVP=a.isPVP or 1,
bgPic={1},
endCondition={},
isNeedRoundData=1,
arrTeam1={
[1]={
curRage=100,
rageMax=300,
morale=120,
arrHero=d,
},
},
arrTeam2={
[1]={
curRage=50,
rageMax=300,
morale=100,
arrHero=h,
},
},
},
}
end
local function summarizeReport(a,b,c)
local d=c.statisticalDataInfo or{}
local e=tonumber(d.team1 and d.team1 .allDamage)or 0
local f=tonumber(d.team2 and d.team2 .allDamage)or 0
local g=tonumber(d.team1 and d.team1 .allCure)or 0
local h=tonumber(d.team2 and d.team2 .allCure)or 0
local i={}
for j,k in ipairs({"team1","team2"})do
local l=d[k]
if type(l)=="table"and type(l.info)=="table"then
for m,n in ipairs(l.info)do
if type(n)=="table"and tonumber(n.hid)then
i[tonumber(n.hid)]=n
end
end
end
end
for o,p in pairs(d)do
if type(p)=="table"and tonumber(p.hid)and not i[tonumber(p.hid)]then
i[tonumber(p.hid)]=p
end
end
local q=(type(c.heroResoultInfo)=="table"and c.heroResoultInfo[1])or{}
local r={}
for s,t in ipairs({"team1","team2"})do
for u,v in ipairs(q[t]or{})do
if tonumber(v.hid)then
r[tonumber(v.hid)]=v
end
end
end
local function w(a,b,c)
local d={}
local e=0
local f=0
local g=0
for h,j in ipairs(a)do
local k=c+h
local l=b[h]
local m=i[k]or{}
local n=r[k]or{}
local o=math.max(0,math.floor(tonumber(n.curHp)or 0))
local p=tonumber(l and l.maxHp)or 0
local q=math.floor(tonumber(m.numOfDamage)or 0)
local s=math.floor(tonumber(m.numOfBeDamage)or 0)
local t=math.floor(tonumber(m.numOfCure)or 0)
local u=math.floor(tonumber(m.numOfKill)or 0)
local v=math.floor(tonumber(n.curRage)or 0)
if o>0 then e=e+1 end
f=f+q
g=g+t
d[#d+1]={
hid=k,
htid=j.htid,
kind=j.kind,
name=j.name,
faction=j.countryName,
slot=j.slot,
maxHp=p,
curHp=o,
alive=(o>0),
curRage=v,
damageDealt=q,
damageTaken=s,
healingDone=t,
kills=u,
}
end
return d,e,f,g
end
local x,y,z,A=w(
a.team1,b.battleInfo.arrTeam1[1].arrHero,100
)
local B,C,D,E=w(
a.team2,b.battleInfo.arrTeam2[1].arrHero,200
)
if e==0 then e=z end
if f==0 then f=D end
if g==0 then g=A end
if h==0 then h=E end
local F=tonumber(c.appraisal)or 0
local G=(F==50)and"TEAM1_VICTORY"or"TEAM1_DEFEAT"
local H={}
if type(c.roundData)=="table"then
for I,J in ipairs(c.roundData)do
local K=(type(J)=="table"and type(J.arrAction)=="table"and#J.arrAction)
or(type(J)=="table"and#J)
or 0
H[I]=K
end
end
return{
brid=b.brid,
seed=opts.seed,
appraisal=F,
outcome=G,
rounds=tonumber(c.round)or 0,
svnVersion=tostring(c.svnVersion or""),
team1TotalDamage=math.floor(e),
team2TotalDamage=math.floor(f),
team1TotalHealing=math.floor(g),
team2TotalHealing=math.floor(h),
team1Survivors=y,
team2Survivors=C,
team1Units=x,
team2Units=B,
roundActionCounts=H,
}
end
local function summariesMatchExact(a,b)
if not a or not b then return false end
if a.appraisal~=b.appraisal
or a.rounds~=b.rounds
or a.team1TotalDamage~=b.team1TotalDamage
or a.team2TotalDamage~=b.team2TotalDamage
or a.team1Survivors~=b.team1Survivors
or a.team2Survivors~=b.team2Survivors
then
return false
end
for c=1,#a.team1Units do
local d,e=a.team1Units[c],b.team1Units[c]
if not e or d.curHp~=e.curHp or d.damageDealt~=e.damageDealt or d.kills~=e.kills then
return false
end
end
for f=1,#a.team2Units do
local g,h=a.team2Units[f],b.team2Units[f]
if not h or g.curHp~=h.curHp or g.damageDealt~=h.damageDealt or g.kills~=h.kills then
return false
end
end
return true
end
local heroCount=#(g.databaseManager.heroReader:getAllIds())
local monsterCount=#(g.databaseManager.monsterReader:getAllIds())
local bcRow1=g.databaseManager.battleConfigReader:getInfoById(1)
local roundLimit=tonumber(bcRow1 and bcRow1 .round_limit)or 0
if not opts.quiet then
io.stdout:write("================================================================================\n")
io.stdout:write(string.format(" Kestrel Headless 3v3 Battle Runner  |  %s (%s)\n",
jit and jit.version or _VERSION,jit and jit.arch or"lua"))
io.stdout:write("================================================================================\n")
io.stdout:write(string.format(" Scripts Root : %s (boot: %.2f ms)\n",scriptsDir,bootMs))
io.stdout:write(string.format(" SQLite DBs   : %s\n",dbDir))
io.stdout:write(string.format(" Loaded Rows  : %s heroes, %s monsters, battle_config.round_limit=%d\n",
formatInt(heroCount),formatInt(monsterCount),roundLimit))
io.stdout:write(string.format(" Native FFI   : sqlite=%s, zlib=%s\n",
tostring(loadedFfiLibs.sqlite or"builtin/fallback"),
tostring(loadedFfiLibs.zlib or"pure-lua-fallback")))
io.stdout:write("--------------------------------------------------------------------------------\n")
end
local matchups=buildPresetMatchups()
local allResults={}
local totalChecks=0
local failedChecks=0
local function recordCheck(a,b,c,d)
totalChecks=totalChecks+1
if not b then failedChecks=failedChecks+1 end
a[#a+1]={
name=c,
passed=b and true or false,
detail=d or"",
}
return b
end
for mIdx,matchup in ipairs(matchups)do
local checks={}
local memBeforeKb=collectgarbage("count")
local baseReport=nil
local baseSummary=nil
local runDurationsMs={}
local multiRunDeterministic=true
for runIdx=1,opts.runs do
local retPkt=buildBattleRet(matchup,opts.seed,tostring(runIdx))
local t0=os.clock()
local okRun,repOrErr=xpcall(function()
return doBattle(retPkt)
end,__G__TRACKBACK__)
local elapsedMs=(os.clock()-t0)*1000.0
runDurationsMs[#runDurationsMs+1]=elapsedMs
if not okRun or type(repOrErr)~="table"then
recordCheck(checks,false,"doBattle_primary","doBattle(ret) threw error: "..tostring(repOrErr))
break
end
local curSummary=summarizeReport(matchup,retPkt,repOrErr)
if runIdx==1 then
baseReport=repOrErr
baseSummary=curSummary
recordCheck(
checks,
curSummary.rounds>=1 and(curSummary.team1TotalDamage>0 or curSummary.team2TotalDamage>0),
"doBattle_primary",
string.format("outcome=%s appraisal=%d rounds=%d dmg=%s/%s (%.2f ms)",
curSummary.outcome,curSummary.appraisal,curSummary.rounds,
formatInt(curSummary.team1TotalDamage),formatInt(curSummary.team2TotalDamage),elapsedMs)
)
else
if not summariesMatchExact(curSummary,baseSummary)then
multiRunDeterministic=false
end
end
end
if opts.runs>1 and baseSummary then
recordCheck(
checks,
multiRunDeterministic,
"multi_run_determinism",
string.format("%d consecutive runs with seed=%d matched bit-for-bit across all 6 units",opts.runs,opts.seed)
)
end
local amf3RawBytes=0
local zlibWireBytes=0
if opts.verifyReplay and baseReport and baseSummary then
local retTblReplay=buildBattleRet(matchup,opts.seed,"REPLAY_TBL")
local okTbl,repTbl=xpcall(function()
return doBattle(retTblReplay,clone(baseReport,true))
end,__G__TRACKBACK__)
local sumTbl=(okTbl and type(repTbl)=="table")and summarizeReport(matchup,retTblReplay,repTbl)or nil
local tblParity=summariesMatchExact(sumTbl,baseSummary)
recordCheck(
checks,
tblParity,
"replay_table_parity",
tblParity
and string.format("appraisal=%d rounds=%d dmg=%s (per-unit HP/Dmg/Kills exact)",
sumTbl.appraisal,sumTbl.rounds,formatInt(sumTbl.team1TotalDamage))
or"Table replay diverged from primary simulation"
)
local okWire,zippedPayload=xpcall(function()
local a=amf3 .encode(baseReport)
amf3RawBytes=#a
local b=GameUtil:zipData(a)
zlibWireBytes=#b
return b
end,__G__TRACKBACK__)
if okWire and type(zippedPayload)=="string"and#zippedPayload>0 then
local retBinReplay=buildBattleRet(matchup,opts.seed,"REPLAY_AMF3_ZLIB")
local okBin,repBin=xpcall(function()
return doBattle(retBinReplay,zippedPayload)
end,__G__TRACKBACK__)
local sumBin=(okBin and type(repBin)=="table")and summarizeReport(matchup,retBinReplay,repBin)or nil
local binParity=summariesMatchExact(sumBin,baseSummary)
recordCheck(
checks,
binParity,
"replay_amf3_zlib_parity",
string.format("AMF3=%s B -> zlib=%s B (%.1f%%), exact damage=%s",
formatInt(amf3RawBytes),formatInt(zlibWireBytes),
amf3RawBytes>0 and(zlibWireBytes*100.0/amf3RawBytes)or 0,
sumBin and formatInt(sumBin.team1TotalDamage)or"ERR")
)
else
recordCheck(checks,false,"replay_amf3_zlib_parity","AMF3/zlib encode failed: "..tostring(zippedPayload))
end
end
if opts.verifyReload and baseSummary then
local tReload0=os.clock()
local okReload,reloadErr=xpcall(function()
reloadFightLua()
clearCache()
end,__G__TRACKBACK__)
local reloadMs=(os.clock()-tReload0)*1000.0
if okReload then
local retPostReload=buildBattleRet(matchup,opts.seed,"POST_RELOAD")
local okPost,repPost=xpcall(function()
return doBattle(retPostReload)
end,__G__TRACKBACK__)
local sumPost=(okPost and type(repPost)=="table")and summarizeReport(matchup,retPostReload,repPost)or nil
local reloadParity=(_G.IS_SERVER==true)and summariesMatchExact(sumPost,baseSummary)
recordCheck(
checks,
reloadParity,
"hot_reload_parity",
string.format("reloadFightLua()+clearCache() in %.2f ms; post-reload dmg=%s",
reloadMs,sumPost and formatInt(sumPost.team1TotalDamage)or"ERR")
)
else
recordCheck(checks,false,"hot_reload_parity","reloadFightLua() failed: "..tostring(reloadErr))
end
end
collectgarbage("collect")
local memAfterKb=collectgarbage("count")
local sumMs,minMs,maxMs=0.0,math.huge,0.0
for _,d in ipairs(runDurationsMs)do
sumMs=sumMs+d
if d<minMs then minMs=d end
if d>maxMs then maxMs=d end
end
local avgMs=(#runDurationsMs>0)and(sumMs/#runDurationsMs)or 0.0
local battlesPerSec=(avgMs>0)and(1000.0/avgMs)or 0.0
if not opts.quiet and baseSummary then
io.stdout:write(string.format(
"\n[%d/%d] %s  (seed=%d, mode=%s)\n",
mIdx,#matchups,matchup.title,opts.seed,(matchup.isPVP==1)and"PvP"or"PvE"
))
io.stdout:write(string.format(
"  Outcome    : %s (appraisal=%d) in %d round(s)  |  Sim: %.2f ms avg (%.1f battles/s)\n",
baseSummary.outcome,baseSummary.appraisal,baseSummary.rounds,avgMs,battlesPerSec
))
io.stdout:write(string.format(
"  Team 1     : %d/%d alive  |  Total Damage: %12s  |  Total Healing: %s\n",
baseSummary.team1Survivors,#baseSummary.team1Units,
formatInt(baseSummary.team1TotalDamage),formatInt(baseSummary.team1TotalHealing)
))
for _,u in ipairs(baseSummary.team1Units)do
io.stdout:write(string.format(
"    [Slot %d] %-20s (htid=%-6d %-3s)  HP: %9s / %-9s  Rage: %-3d  Dmg: %10s  Kills: %d\n",
u.slot,u.name,u.htid,u.faction,
formatInt(u.curHp),formatInt(u.maxHp),u.curRage,formatInt(u.damageDealt),u.kills
))
end
io.stdout:write(string.format(
"  Team 2     : %d/%d alive  |  Total Damage: %12s  |  Total Healing: %s\n",
baseSummary.team2Survivors,#baseSummary.team2Units,
formatInt(baseSummary.team2TotalDamage),formatInt(baseSummary.team2TotalHealing)
))
for _,u in ipairs(baseSummary.team2Units)do
io.stdout:write(string.format(
"    [Slot %d] %-20s (htid=%-6d %-3s)  HP: %9s / %-9s  Rage: %-3d  Dmg: %10s  Kills: %d\n",
u.slot,u.name,u.htid,u.faction,
formatInt(u.curHp),formatInt(u.maxHp),u.curRage,formatInt(u.damageDealt),u.kills
))
end
if opts.verbose and#baseSummary.roundActionCounts>0 then
local rParts={}
for rIdx,cnt in ipairs(baseSummary.roundActionCounts)do
rParts[#rParts+1]=string.format("R%d:%d",rIdx,cnt)
end
io.stdout:write("  Rounds     : "..table.concat(rParts,", ").."\n")
end
for _,chk in ipairs(checks)do
io.stdout:write(string.format("  [%s] %-24s %s\n",
chk.passed and"PASS"or"FAIL",chk.name,chk.detail))
end
end
allResults[#allResults+1]={
matchupId=matchup.id,
title=matchup.title,
isPVP=matchup.isPVP,
runs=opts.runs,
timingMs={avg=avgMs,min=minMs,max=maxMs,battlesPerSec=battlesPerSec},
wireBytes={amf3Raw=amf3RawBytes,zlibCompressed=zlibWireBytes},
memoryKb={before=memBeforeKb,afterGc=memAfterKb},
summary=baseSummary,
verifications=checks,
}
end
if opts.jsonOut then
local payload={
engine=jit and jit.version or _VERSION,
arch=jit and jit.arch or"unknown",
scriptsDir=scriptsDir,
dbDir=dbDir,
bootMs=bootMs,
dbCounts={heroes=heroCount,monsters=monsterCount,roundLimit=roundLimit},
totalChecks=totalChecks,
failedChecks=failedChecks,
passed=(failedChecks==0),
matchups=allResults,
}
local encoded=cjson.encode(payload)
local jf,jerr=io.open(opts.jsonOut,"wb")
if not jf then
io.stderr:write(string.format("[IO ERROR] Could not write --json-out '%s': %s\n",opts.jsonOut,tostring(jerr)))
os.exit(EXIT_FAIL)
end
jf:write(encoded)
jf:write("\n")
jf:close()
if not opts.quiet then
io.stdout:write(string.format("\n[JSON] Wrote structured report (%s bytes) -> %s\n",
formatInt(#encoded),opts.jsonOut))
end
end
if opts.quiet then
io.stdout:write(string.format(
"[%s] %d/%d checks passed across %d 3v3 matchup(s)\n",
(failedChecks==0)and"PASS"or"FAIL",
totalChecks-failedChecks,totalChecks,#allResults
))
else
io.stdout:write("\n================================================================================\n")
io.stdout:write(string.format(
" SUMMARY: %s  (%d/%d checks passed across %d headless 3v3 matchup(s))\n",
(failedChecks==0)and"ALL CHECKS PASSED"or"CHECKS FAILED",
totalChecks-failedChecks,totalChecks,#allResults
))
io.stdout:write("================================================================================\n")
end
os.exit((failedChecks==0)and EXIT_OK or EXIT_FAIL)
