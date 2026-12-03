module(...,package.seeall)
_logLevel=0
kDebug=0
kTrace=1
kInfo=2
kWarning=3
kFatal=4
local _Filter=""
local kLevelDesc={
[0]="DEBUG",
[1]="TRACE",
[2]="INFO",
[3]="WARNING",
[4]="FATAL",
}
function setLevel(a)
_logLevel=a
end
function setFilter(a)
if not a then
a=""
end
_Filter=a
end
local function log(a,...)
if a<_logLevel then
return
end
local b=select('#',...)
local c={}
for d=1,b do
local e=select(d,...)
if type(e)=='table'or type(e)=="userdata"then
e=(g and g.util and g.util.tableToString)and g.util:tableToString(e)or tostring(e)
end
c[d]=e
end
local f=""
if#c==1 then
f=c[1]
else
f=string.format(unpack(c))
end
if _Filter~=""and nil==f:find(_Filter)then
return
end
local h=debug.getinfo(3,"Sl")
local i=h and h.source or""
local j
j=os.time()
local k=string.format("[%s][%s] %s",j,kLevelDesc[a],f)
print(k)
if a==kFatal then
local l=debug.traceback()
if g.WebErr then
local m
if g.openTest then
m="lua"
(g and g.SDKUtil and g.SDKUtil.sendLog or function()end)({name=f,detail=l,env=m,pid=tostring(g.pid)})
end
else
print(l)
end
end
end
function showDebug(...)
log(kDebug,...)
end
function showTrace(...)
log(kTrace,...)
end
function showInfo(...)
log(kInfo,...)
end
function showWarning(...)
log(kWarning,...)
end
function showFatal(a,b)
error(a.."\n",b)
end
function showError(...)
log(kFatal,...)
end
