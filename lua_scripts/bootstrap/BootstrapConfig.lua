local BootstrapConfig={}
BootstrapConfig.__index=BootstrapConfig
BootstrapConfig.DEFAULT_VNSG2_APP_KEY="2A0ce68806G8aJ58Mo6_vnsg2@OmZHv"
BootstrapConfig.DEFAULT_FONT_NAME="FZY4JW--GB1-0.ttf"
BootstrapConfig.DEFAULT_PACKAGE_VERSION="1.0.34"
BootstrapConfig.DEFAULT_SCRIPT_VERSION="1.0.1194"
BootstrapConfig.DEFAULT_SDK_VERSION="0.10.41"
BootstrapConfig.DEFAULT_HTTP_URL="http://127.0.0.1:8080"
BootstrapConfig.QA_HTTP_URL="http://127.0.0.1:18080"
BootstrapConfig.DEFAULT_RELAY_HOST="127.0.0.1"
BootstrapConfig.DEFAULT_RELAY_PORT=8160
BootstrapConfig.QA_RELAY_PORT=18160
BootstrapConfig.DEFAULT_GROUP_ID="2900161"
BootstrapConfig.DEFAULT_GROUP_NAME="game2900161"
BootstrapConfig.DEFAULT_SERVER_NAME="S161.Võ Xương (127.0.0.1)"
BootstrapConfig.DEFAULT_SERVER_INDEX=161
BootstrapConfig.DEFAULT_OPEN_TIMESTAMP=1541469600
BootstrapConfig.DEFAULT_OPEN_DATETIME_STR="2018-11-06-09-00-00"
BootstrapConfig.DEFAULT_TIMEZONE_OFFSET="-420"
BootstrapConfig.QA_GROUP_ID="2900162"
BootstrapConfig.QA_GROUP_NAME="game2900162"
BootstrapConfig.QA_SERVER_NAME="S162.Tương Dương (QA 127.0.0.1)"
BootstrapConfig.QA_SERVER_INDEX=162
BootstrapConfig.DEFAULT_PID="636df6782106606d"
BootstrapConfig.DEFAULT_QID="100001"
BootstrapConfig.DEFAULT_UUID="WIN64-AXMOL-LOCAL-0001"
BootstrapConfig.DEFAULT_TOKEN="SID_local_dev_session_0001"
BootstrapConfig.DEFAULT_PLATFORM="vngandroid"
BootstrapConfig.DEFAULT_OS="android"
BootstrapConfig.DEFAULT_GN="vnsg2"
BootstrapConfig.DEFAULT_PLOSGN=2
BootstrapConfig.autoAcceptAgreementOnDesktop=true
BootstrapConfig.PROFILES={
["local"]={
profile="local",
isLocalMode=true,
mapiUrl=BootstrapConfig.DEFAULT_HTTP_URL,
gameHost=BootstrapConfig.DEFAULT_RELAY_HOST,
gamePort=BootstrapConfig.DEFAULT_RELAY_PORT,
defaultGroupId=BootstrapConfig.DEFAULT_GROUP_ID,
gn=BootstrapConfig.DEFAULT_GN,
groupName=BootstrapConfig.DEFAULT_GN,
groupBase="500",
pl="android",
os=BootstrapConfig.DEFAULT_OS,
locale="zh_CN",
language="vi_VN",
appKey=BootstrapConfig.DEFAULT_VNSG2_APP_KEY,
skipHotUpdate=true,
httpConnTimeout=15,
httpReadTimeout=30,
downloadSpeed=32,
},
["original"]={
profile="original",
isLocalMode=false,
mapiUrl="https://mapivnsg2staging2.mto.zing.vn",
gameHost="61.28.240.20",
gamePort=8001,
defaultGroupId="2900001",
gn=BootstrapConfig.DEFAULT_GN,
groupName="sgchuanqi",
groupBase="500",
pl=nil,
os=nil,
locale="zh_CN",
language="vi_VN",
appKey=BootstrapConfig.DEFAULT_VNSG2_APP_KEY,
skipHotUpdate=false,
httpConnTimeout=15,
httpReadTimeout=30,
downloadSpeed=32,
},
}
local ENV_ALIASES={
profile={
"KESTREL_PROFILE",
"KESTREL_MODE",
"KESTREL_ENV",
"COBALT_PROFILE",
"COBALT_MODE",
"GCLIENT_PROFILE",
},
localMode={
"KESTREL_LOCAL_MODE",
"COBALT_LOCAL_MODE",
"GCLIENT_LOCAL_MODE",
},
mapiUrl={
"KESTREL_MAPI_URL",
"COBALT_MAPI_URL",
"COBALT_RELAY_HTTP_URL",
"COBALT_HTTP_URL",
"COBALT_HTTP_HOST",
"GCLIENT_HTTP_HOST",
"GCLIENT_MAPI_URL",
"GCLIENT_AUTH_URL",
},
authUrl={
"KESTREL_AUTH_URL",
"COBALT_AUTH_URL",
"GCLIENT_AUTH_URL",
},
serverListUrl={
"KESTREL_SERVER_LIST_URL",
"COBALT_SERVER_LIST_URL",
"GCLIENT_SERVER_LIST_URL",
},
gameHost={
"KESTREL_GAME_HOST",
"COBALT_GAME_HOST",
"COBALT_RELAY_HOST",
"COBALT_PUBLIC_HOST",
"GCLIENT_GAME_HOST",
"GCLIENT_TCP_HOST",
},
gamePort={
"KESTREL_GAME_PORT",
"COBALT_GAME_PORT",
"COBALT_RELAY_TCP_PORT",
"COBALT_TCP_PORT",
"GCLIENT_GAME_PORT",
"GCLIENT_TCP_PORT",
},
defaultGroupId={
"KESTREL_GROUP_ID",
"COBALT_GROUP_ID",
"COBALT_RELAY_GROUP_ID",
"GCLIENT_GROUP_ID",
},
pid={
"KESTREL_PID",
"COBALT_PID",
"GCLIENT_ACCOUNT_PID",
},
token={
"KESTREL_TOKEN",
"COBALT_TOKEN",
"GCLIENT_ACCOUNT_TOKEN",
},
useLocalStubAuth={
"KESTREL_USE_LOCAL_STUB_AUTH",
"COBALT_USE_LOCAL_STUB_AUTH",
"GCLIENT_USE_LOCAL_STUB_AUTH",
},
preseedLuaPid={
"KESTREL_PRESEED_PID",
"COBALT_PRESEED_PID",
"GCLIENT_PRESEED_PID",
},
skipHotUpdate={
"KESTREL_SKIP_HOTUPDATE",
"COBALT_SKIP_HOTUPDATE",
"GCLIENT_SKIP_HOTUPDATE",
},
insecureTls={
"KESTREL_INSECURE_TLS",
"COBALT_INSECURE_TLS",
"GCLIENT_INSECURE_TLS",
},
gn={
"KESTREL_GN",
"COBALT_GN",
"GCLIENT_GN",
},
pl={
"KESTREL_PL",
"COBALT_PL",
"GCLIENT_PL",
},
os={
"KESTREL_OS",
"COBALT_OS",
"GCLIENT_OS",
},
locale={
"KESTREL_LOCALE",
"COBALT_LOCALE",
"GCLIENT_LOCALE",
},
appKey={
"KESTREL_APP_KEY",
"COBALT_APP_KEY",
"GCLIENT_APP_KEY",
},
preserveMessageBox={
"KESTREL_PRESERVE_MESSAGEBOX",
"COBALT_PRESERVE_MESSAGEBOX",
"GCLIENT_PRESERVE_MESSAGEBOX",
},
writableDir={"KESTREL_WRITABLE_DIR","GCLIENT_WRITABLE_DIR"},
profileDir={"KESTREL_PROFILE_DIR","GCLIENT_PROFILE_DIR"},
sessionFile={"KESTREL_SESSION_FILE","GCLIENT_SESSION_FILE"},
uuidFile={"KESTREL_UUID_FILE","GCLIENT_UUID_FILE"},
baseAssetsDir={"KESTREL_BASE_ASSETS_DIR","GCLIENT_BASE_ASSETS_DIR"},
assetsDir={"KESTREL_ASSETS_DIR","GCLIENT_ASSETS_DIR"},
resourcesDir={"KESTREL_RESOURCES_DIR","GCLIENT_RESOURCES_DIR"},
}
local CPP_TABLE_ALIASES={
profile={"profile","mode","env","KESTREL_PROFILE","KESTREL_MODE"},
localMode={"localMode","isLocalMode","KESTREL_LOCAL_MODE","COBALT_LOCAL_MODE"},
mapiUrl={"mapiUrl","httpHost","host","KESTREL_MAPI_URL","COBALT_MAPI_URL","GCLIENT_HTTP_HOST"},
authUrl={"authUrl","KESTREL_AUTH_URL","COBALT_AUTH_URL","GCLIENT_AUTH_URL"},
serverListUrl={"serverListUrl","KESTREL_SERVER_LIST_URL","COBALT_SERVER_LIST_URL"},
gameHost={"gameHost","tcpHost","KESTREL_GAME_HOST","COBALT_GAME_HOST","GCLIENT_GAME_HOST"},
gamePort={"gamePort","tcpPort","KESTREL_GAME_PORT","COBALT_GAME_PORT","GCLIENT_GAME_PORT"},
defaultGroupId={"defaultGroupId","groupId","KESTREL_GROUP_ID","COBALT_GROUP_ID"},
pid={"pid","accountPid","KESTREL_PID","COBALT_PID","GCLIENT_ACCOUNT_PID"},
token={"token","accountToken","KESTREL_TOKEN","COBALT_TOKEN","GCLIENT_ACCOUNT_TOKEN"},
useLocalStubAuth={"useLocalStubAuth","KESTREL_USE_LOCAL_STUB_AUTH","GCLIENT_USE_LOCAL_STUB_AUTH"},
preseedLuaPid={"preseedLuaPid","KESTREL_PRESEED_PID"},
skipHotUpdate={"skipHotUpdate","KESTREL_SKIP_HOTUPDATE","COBALT_SKIP_HOTUPDATE"},
insecureTls={"insecureTls","GCLIENT_INSECURE_TLS","KESTREL_INSECURE_TLS"},
gn={"gn","groupName","KESTREL_GN"},
pl={"pl","platform","KESTREL_PL"},
os={"os","currentOS","KESTREL_OS"},
locale={"locale","KESTREL_LOCALE"},
language={"language"},
appKey={"appKey","key","KESTREL_APP_KEY"},
webHost={"webHost"},
actUrl={"actUrl"},
checkVersionUrl={"checkVersionUrl"},
customServiceQueUrlPat={"customServiceQueUrlPat"},
customServiceAnsUrlPat={"customServiceAnsUrlPat"},
pushUrl={"pushUrl"},
httpConnTimeout={"httpConnTimeout"},
httpReadTimeout={"httpReadTimeout"},
downloadSpeed={"downloadSpeed"},
preserveMessageBox={"preserveMessageBox","KESTREL_PRESERVE_MESSAGEBOX"},
isServer={"isServer","IS_SERVER"},
writableDir={"writableDir","GCLIENT_WRITABLE_DIR"},
profileDir={"profileDir","GCLIENT_PROFILE_DIR"},
sessionFile={"sessionFile","GCLIENT_SESSION_FILE"},
uuidFile={"uuidFile","GCLIENT_UUID_FILE"},
baseAssetsDir={"baseAssetsDir","GCLIENT_BASE_ASSETS_DIR"},
assetsDir={"assetsDir","GCLIENT_ASSETS_DIR"},
resourcesDir={"resourcesDir","GCLIENT_RESOURCES_DIR"},
}
local singleton
local function trim(a)
if type(a)~="string"then
return nil
end
local b=string.gsub(a,"^%s*(.-)%s*$","%1")
if b==""then
return nil
end
return b
end
local function safeGetenv(a)
local b=rawget(_G,"os")
if type(b)=="table"and type(b.getenv)=="function"then
local c,d=pcall(b.getenv,a)
if c and type(d)=="string"then
return trim(d)
end
end
return nil
end
local function parseBool(a)
if type(a)=="boolean"then
return a
elseif type(a)=="number"then
return a~=0
elseif type(a)=="string"then
local b=string.lower(trim(a)or"")
if b=="1"or b=="true"or b=="yes"or b=="on"or b=="enabled"then
return true
elseif b=="0"or b=="false"or b=="no"or b=="off"or b=="disabled"then
return false
end
end
return nil
end
local function parsePort(a)
if a==nil then
return nil
end
local b=tonumber(a)
if b and b>=1 and b<=65535 and math.floor(b)==b then
return b
end
return nil
end
local function normalizeEndpointUrl(a,b)
local c=trim(a)
if not c then
return nil
end
if not string.match(c,"^https?://")then
local d=b or"http"
c=d.."://"..c
end
return c
end
local function normalizeBaseUrl(a,b)
local c=normalizeEndpointUrl(a,b)
if not c then
return nil
end
c=string.gsub(c,"/+$","")
return c
end
local function joinUrl(a,b)
local c=normalizeBaseUrl(a)or BootstrapConfig.DEFAULT_HTTP_URL
local d=tostring(b or"")
if d==""then
return c
end
if string.sub(d,1,1)~="/"then
d="/"..d
end
return c..d
end
local function lookupFromTable(a,b)
if type(a)~="table"or type(b)~="table"then
return nil,nil
end
for c=1,#b do
local d=b[c]
local e=a[d]
if e~=nil and(type(e)~="string"or trim(e)~=nil)then
return e,d
end
end
return nil,nil
end
local function lookupFromEnv(a,b)
if type(a)~="table"then
return nil,nil
end
local c=b or safeGetenv
for d=1,#a do
local e=a[d]
local f=c(e)
if f~=nil and f~=""then
return f,e
end
end
return nil,nil
end
local function compileChunk(a,b,c)
local d=rawget(_G,"loadstring")or rawget(_G,"load")
if type(d)~="function"then
return nil,"no Lua chunk loader available"
end
if rawget(_G,"setfenv")then
local e,f=d(a,b)
if not e then
return nil,f
end
setfenv(e,c)
return e,nil
else
return d(a,b,"t",c)
end
end
local function tryLoadOverrideFile(a)
local b={}
if type(a)=="string"and a~=""then
b[#b+1]=a
else
local c=rawget(_G,"g")
if type(c)=="table"then
if type(c.writablePath)=="string"and c.writablePath~=""then
b[#b+1]=c.writablePath.."Resources/scripts/local_override.lua"
b[#b+1]=c.writablePath.."local_override.lua"
end
if type(c.scriptFullPath)=="string"and c.scriptFullPath~=""then
b[#b+1]=c.scriptFullPath.."/local_override.lua"
end
end
b[#b+1]="scripts/local_override.lua"
b[#b+1]="local_override.lua"
end
local d,e=nil,nil
local f=rawget(_G,"CCFileUtils")
if not a and f and type(f.sharedFileUtils)=="function"then
local g,h=pcall(f.sharedFileUtils,f)
if g and h then
local i={"scripts/local_override.lua","local_override.lua"}
for j=1,#i do
local k=i[j]
local l,m=pcall(function()
return h.isFileExist and h:isFileExist(k)
end)
if l and m and type(h.getStringFromFile)=="function"then
local n,o=pcall(h.getStringFromFile,h,k)
if n and type(o)=="string"and o~=""then
d=o
e=k
break
end
end
end
end
end
if not d then
local p=rawget(_G,"io")
if type(p)=="table"and type(p.open)=="function"then
for q=1,#b do
local r=b[q]
local s,t=pcall(p.open,r,"rb")
if s and t then
local u=t:read("*a")
t:close()
if type(u)=="string"and u~=""then
d=u
e=r
break
end
end
end
end
end
if not d then
return nil,nil
end
if string.sub(d,1,3)=="\239\187\191"then
d=string.sub(d,4)
end
local v={}
local w=setmetatable({},{
__index=_G,
__newindex=function(a,b,c)
rawset(v,b,c)
end,
})
local x,y=compileChunk(d,"@"..tostring(e),w)
if not x then
print("[BootstrapConfig] WARN: failed to compile "..tostring(e)..": "..tostring(y))
return nil,nil
end
local z,A=pcall(x)
if not z then
print("[BootstrapConfig] WARN: failed to execute "..tostring(e)..": "..tostring(A))
return nil,nil
end
if type(A)=="table"then
return A,e
end
return v,e
end
local function isConfigInstance(a)
return type(a)=="table"and(a==BootstrapConfig or getmetatable(a)==BootstrapConfig)
end
local function activeCfg(a)
if type(a)=="table"and getmetatable(a)==BootstrapConfig then
return a
end
return singleton
end
function BootstrapConfig.detectPlatform(a)
local b=(rawget(_G,"IS_SERVER")==true)
local c=nil
local d=rawget(_G,"CCApplication")
if not b and d and type(d.sharedApplication)=="function"then
local e,f=pcall(d.sharedApplication,d)
if e and f and type(f.getTargetPlatform)=="function"then
local g,h=pcall(f.getTargetPlatform,f)
if g then
c=h
end
end
end
local i=rawget(_G,"kTargetWindows")
local j=rawget(_G,"kTargetLinux")
local k=rawget(_G,"kTargetMacOS")
local l=rawget(_G,"kTargetIphone")
local m=rawget(_G,"kTargetIpad")
local n=rawget(_G,"kTargetAndroid")
local o=nil
local p=false
local q="android"
if c~=nil then
if i~=nil and c==i then
o="windows"
p=true
q="android"
elseif j~=nil and c==j then
o="linux"
p=true
q="android"
elseif k~=nil and c==k then
o="macos"
p=true
q="ios"
elseif(l~=nil and c==l)or(m~=nil and c==m)then
o="ios"
p=false
q="ios"
elseif n~=nil and c==n then
o="android"
p=false
q="android"
else
o="desktop"
p=true
q="android"
end
else
local r=a or safeGetenv
local s=(type(package)=="table"and type(package.config)=="string"and string.sub(package.config,1,1))or"/"
local t=string.lower(r("OS")or r("OSTYPE")or"")
if s=="\\"or string.find(t,"win",1,true)then
o="windows"
elseif string.find(t,"darwin",1,true)or string.find(t,"mac",1,true)then
o="macos"
else
o="linux"
end
p=not b
q=(o=="macos")and"ios"or"android"
end
return{
isServer=b,
targetPlatform=c,
nativeOS=o,
isDesktop=p,
currentOS=q,
}
end
function BootstrapConfig.resolve(a)
a=type(a)=="table"and a or{}
local b=a.cppBootstrap
if b==nil then
b=rawget(_G,"__KESTREL_BOOTSTRAP__")
end
local c=a.getenv
local d,e=nil,nil
if a.overrideTable~=nil then
d=a.overrideTable
e=a.overridePath or"opts.overrideTable"
elseif a.disableOverrideFile~=true then
d,e=tryLoadOverrideFile(a.overridePath)
end
local f=BootstrapConfig.detectPlatform(c)
local g={}
local function h(a)
local f=CPP_TABLE_ALIASES[a]or{a}
local h,i=lookupFromTable(b,f)
if h~=nil then
g[a]="cpp:__KESTREL_BOOTSTRAP__."..tostring(i)
return h,1,i
end
local j=ENV_ALIASES[a]
local k,l=lookupFromEnv(j,c)
if k~=nil then
g[a]="env:"..tostring(l)
return k,2,l
end
local m,n=lookupFromTable(d,f)
if m~=nil then
g[a]="file:"..tostring(e or"local_override.lua")..":"..tostring(n)
return m,3,n
end
return nil,nil,nil
end
local i=h("isServer")
local j=parseBool(i)
local k=(j~=nil)and j or f.isServer
local l=h("profile")
local m=h("localMode")
local n=h("mapiUrl")
local o=h("authUrl")
local p=h("serverListUrl")
local q=h("gameHost")
local r=h("gamePort")
local s=h("defaultGroupId")
local t,u,v=h("pid")
local w=h("token")
local x=h("useLocalStubAuth")
local y=h("preseedLuaPid")
local z=h("skipHotUpdate")
local A=h("insecureTls")
local B=parseBool(m)
local C=type(l)=="string"and string.lower(trim(l)or"")or nil
if B==nil and C then
if C=="local"or C=="cobalt"or C=="dev"or C=="desktop"then
B=true
elseif C=="original"or C=="legacy"or C=="remote"or C=="live"or C=="prod"then
B=false
end
end
local D=(n~=nil)
or(o~=nil)
or(p~=nil)
or(q~=nil)
or(r~=nil)
or(t~=nil)
or(parseBool(x)==true)
local E
if B~=nil then
E=B
elseif D then
E=true
elseif f.isDesktop then
E=true
else
E=false
end
local F=E and"local"or"original"
local G=BootstrapConfig.PROFILES[F]
local function H(a,b,c)
local d=b
if d~=nil and c then
d=c(d)
end
if d~=nil then
return d
end
g[a]="default:"..F
return G[a]
end
local I=H("mapiUrl",n,normalizeBaseUrl)
local J=normalizeBaseUrl(o)
if not J then
J=I
g.authUrl=g.mapiUrl or("default:"..F)
end
local K=H("gameHost",q,trim)
local L=parsePort(r)
if not L then
if E and string.match(I,":18080$")then
L=BootstrapConfig.QA_RELAY_PORT
g.gamePort="inferred:18080->18160"
else
L=G.gamePort
g.gamePort="default:"..F
end
end
local M=tostring(H("defaultGroupId",s,trim))
local N=(t~=nil)and trim(tostring(t))or nil
local O=(w~=nil)and trim(tostring(w))or nil
local P=parseBool(x)
if P==nil then
P=(O=="win32_guest_token")
g.useLocalStubAuth="default:"..F
end
local Q=parseBool(y)
if Q==nil then
Q=(N~=nil)and(P==true and v~="GCLIENT_ACCOUNT_PID")
g.preseedLuaPid="default:"..F
end
local R=parseBool(z)
if R==nil then
R=G.skipHotUpdate or f.isDesktop
g.skipHotUpdate="default:"..F
end
local S=parseBool(A)
if S==nil then
S=E
g.insecureTls="default:"..F
end
local T=h("gn")
local U=h("pl")
local V=h("os")
local W=h("locale")
local X=h("language")
local Y=h("appKey")
local Z=trim(V)
if not Z then
Z=G.os or f.currentOS
g.os="default:"..F
end
local aa=trim(U)
if not aa then
local ab=rawget(_G,"g")
local ac=(type(ab)=="table"and type(ab.gameConfig)=="table"and ab.gameConfig.pl)or nil
aa=G.pl or ac or"develop"
g.pl="default:"..F
end
local ad=H("gn",T,trim)
local ae=H("locale",W,trim)
local af=H("language",X,trim)
local ag=H("appKey",Y,trim)
local ah=normalizeEndpointUrl(p)
if not ah then
ah=joinUrl(I,"/phone/serverlist/")
g.serverListUrl="derived:mapiUrl"
end
local ai=h("webHost")
local aj=h("actUrl")
local ak=h("checkVersionUrl")
local al=h("customServiceQueUrlPat")
local am=h("customServiceAnsUrlPat")
local an=h("pushUrl")
local ao=h("httpConnTimeout")
local ap=h("httpReadTimeout")
local aq=h("downloadSpeed")
local ar=h("preserveMessageBox")
local as=normalizeBaseUrl(ai)
if not as then
as=I
g.webHost="derived:mapiUrl"
end
local at=normalizeEndpointUrl(aj)
if not at then
at=joinUrl(I,"/act/research300?")
g.actUrl="derived:mapiUrl"
end
local au=normalizeEndpointUrl(ak)
if not au then
au=joinUrl(I,"/phone/getversion?")
g.checkVersionUrl="derived:mapiUrl"
end
local av=normalizeEndpointUrl(al)
if not av then
av=joinUrl(
I,
"/phone/question?serverID=%s&server_id=%d&content=%s&classID=%d&uid=%d&uname=%s&action=question"
)
g.customServiceQueUrlPat="derived:mapiUrl"
end
local aw=normalizeEndpointUrl(am)
if not aw then
aw=joinUrl(
I,
"/phone/question?serverID=%s&server_id=%d&uid=%d&action=answer"
)
g.customServiceAnsUrlPat="derived:mapiUrl"
end
local ax=normalizeEndpointUrl(an)
if not ax then
ax=joinUrl(I,"/push")
g.pushUrl="derived:mapiUrl"
end
local ay=parseBool(ar)
if ay==nil then
ay=f.isDesktop or E
g.preserveMessageBox="default:"..F
end
local az=setmetatable({
profile=F,
isLocalMode=E,
isServer=k,
isDesktop=f.isDesktop,
nativeOS=f.nativeOS,
targetPlatform=f.targetPlatform,
currentOS=(Z=="ios")and"ios"or f.currentOS,
mapiUrl=I,
authUrl=J,
serverListUrl=ah,
loginUrl=joinUrl(I,"/phone/login"),
loginRoleUrl=joinUrl(I,"/phone/loginrole/"),
getHashUrl=joinUrl(I,"/phone/gethash/"),
appleReviewUrl=joinUrl(I,"/phone/applereview/"),
noticeUrl=joinUrl(I,"/phone/notice/"),
superNoticeUrl=joinUrl(I,"/phone/supernotice/"),
pushUrl=ax,
webHost=as,
actUrl=at,
checkVersionUrl=au,
customServiceQueUrlPat=av,
customServiceAnsUrlPat=aw,
gameHost=K,
gamePort=L,
defaultGroupId=M,
pid=N,
pidTier=u,
pidKey=v,
token=O,
useLocalStubAuth=P,
preseedLuaPid=Q,
skipHotUpdate=R,
insecureTls=S,
preserveMessageBox=ay,
gn=ad,
groupName=E and ad or G.groupName,
groupBase=G.groupBase,
pl=aa,
os=Z,
locale=ae,
language=af,
appKey=ag,
httpConnTimeout=tonumber(ao)or G.httpConnTimeout,
httpReadTimeout=tonumber(ap)or G.httpReadTimeout,
downloadSpeed=tonumber(aq)or G.downloadSpeed,
writableDir=trim(h("writableDir")),
profileDir=trim(h("profileDir")),
sessionFile=trim(h("sessionFile")),
uuidFile=trim(h("uuidFile")),
baseAssetsDir=trim(h("baseAssetsDir")),
assetsDir=trim(h("assetsDir")),
resourcesDir=trim(h("resourcesDir")),
overrideFile=e,
sources=g,
},BootstrapConfig)
return az
end
function BootstrapConfig.isDesktopRuntime(a)
local b=activeCfg(a)
return b~=nil and b.isDesktop==true
end
function BootstrapConfig.getHttpBaseUrl(a)
local b=activeCfg(a)
return normalizeBaseUrl(b and b.mapiUrl)or BootstrapConfig.DEFAULT_HTTP_URL
end
function BootstrapConfig.getRelayHost(a)
local b=activeCfg(a)
return tostring((b and b.gameHost)or BootstrapConfig.DEFAULT_RELAY_HOST)
end
function BootstrapConfig.getRelayPort(a)
local b=activeCfg(a)
return tonumber(b and b.gamePort)or BootstrapConfig.DEFAULT_RELAY_PORT
end
function BootstrapConfig.getDefaultGroupId(a)
local b=activeCfg(a)
return tostring((b and b.defaultGroupId)or BootstrapConfig.DEFAULT_GROUP_ID)
end
function BootstrapConfig.getDefaultPid(a)
local b=activeCfg(a)
if b and b.pid and b.pid~=""then
return tostring(b.pid)
end
return safeGetenv("GCLIENT_ACCOUNT_PID")or BootstrapConfig.DEFAULT_PID
end
function BootstrapConfig.getDefaultToken(a)
local b=activeCfg(a)
if b and b.token and b.token~=""then
return tostring(b.token)
end
return safeGetenv("GCLIENT_ACCOUNT_TOKEN")or BootstrapConfig.DEFAULT_TOKEN
end
function BootstrapConfig.isDevFallbackEnabled(a)
local b=parseBool(safeGetenv("GCLIENT_DEV_FALLBACK")or safeGetenv("COBALT_DEV_FALLBACK"))
if b~=nil then
return b
end
local c=rawget(_G,"g")
if type(c)=="table"and(c.isDebug or c.is_run_developing_code or not c.isSDK)then
return true
end
return BootstrapConfig.isDesktopRuntime(a)
end
function BootstrapConfig.shouldAlwaysInjectLocalServer()
return parseBool(safeGetenv("COBALT_RELAY_INJECT_LOCAL"))==true
end
function BootstrapConfig.getDefaultFontName()
return BootstrapConfig.DEFAULT_FONT_NAME
end
function BootstrapConfig.normalizeFontName(a)
if type(a)~="string"or a==""then
return BootstrapConfig.DEFAULT_FONT_NAME
end
local b=string.gsub(a,"\226\128\148","--")
b=string.gsub(b,"\226\128\147","--")
return b
end
function BootstrapConfig.getProtocolStatusKey(a)
if a==nil or a==""then
return"protocolStatus_guest"
end
return"protocolStatus"..tostring(a)
end
function BootstrapConfig:buildMapiUrl(a)
if not isConfigInstance(self)then
return joinUrl(BootstrapConfig.getHttpBaseUrl(),self)
end
return joinUrl(BootstrapConfig.getHttpBaseUrl(self),a)
end
function BootstrapConfig.getSimulationHashUrl(a)
return safeGetenv("COBALT_SIMULATION_HASH_URL")
or joinUrl(BootstrapConfig.getHttpBaseUrl(a),"/phone/gethash")
end
function BootstrapConfig.getSimulationPidUrl(a)
return safeGetenv("COBALT_SIMULATION_PID_URL")
or joinUrl(BootstrapConfig.getHttpBaseUrl(a),"/api/login/createUser/guest")
end
function BootstrapConfig.getSuperNoticeHtmlUrl(a,b)
local c,d
if isConfigInstance(a)then
c=activeCfg(a)
d=b
else
c=singleton
d=a
end
local e=(d~=nil and tostring(d)~="")
and tostring(d)
or BootstrapConfig.getDefaultGroupId(c)
return joinUrl(
BootstrapConfig.getHttpBaseUrl(c),
"/phone/supernotice?action=get&returntype=tpl&format=html&serverKey="..e
)
end
function BootstrapConfig.buildCobaltServerEntry(a,b)
local c,d
if isConfigInstance(a)then
c=activeCfg(a)
d=type(b)=="table"and b or{}
else
c=singleton
d=type(a)=="table"and a or{}
end
local e=tostring(d.groupid or BootstrapConfig.getDefaultGroupId(c))
local f=tostring(d.host or BootstrapConfig.getRelayHost(c))
local g=tonumber(d.port)or BootstrapConfig.getRelayPort(c)
local h=(c==nil or c.isLocalMode~=false)
and BootstrapConfig.DEFAULT_SERVER_NAME
or"S1"
return{
groupid=e,
group=tostring(d.group or("game"..e)),
name=tostring(d.name or h),
host=f,
port=g,
status=tonumber(d.status)or 1,
hot=tonumber(d.hot)or 1,
new=tonumber(d.new)or 1,
tj=tonumber(d.tj)or 1,
show=tonumber(d.show)or 1,
isRecall=tonumber(d.isRecall)or 0,
serverIndex=tonumber(d.serverIndex)or BootstrapConfig.DEFAULT_SERVER_INDEX,
openDateTime=tonumber(d.openDateTime)or BootstrapConfig.DEFAULT_OPEN_TIMESTAMP,
mergeServerTime=tonumber(d.mergeServerTime)or 0,
openPrize=tonumber(d.openPrize)or 0,
offset=tostring(d.offset or BootstrapConfig.DEFAULT_TIMEZONE_OFFSET),
}
end
function BootstrapConfig.buildCobaltServerEntries(a)
local b=activeCfg(a)
local c=BootstrapConfig.getRelayHost(b)
local d=BootstrapConfig.getRelayPort(b)
local e=BootstrapConfig.getDefaultGroupId(b)
local f=(b==nil or b.isLocalMode~=false)
local g={
BootstrapConfig.buildCobaltServerEntry(b,{
groupid=e,
group="game"..e,
name=f and BootstrapConfig.DEFAULT_SERVER_NAME or"S1",
host=c,
port=d,
new=1,
hot=1,
tj=1,
serverIndex=BootstrapConfig.DEFAULT_SERVER_INDEX,
}),
}
if f then
if d~=BootstrapConfig.QA_RELAY_PORT then
g[#g+1]=BootstrapConfig.buildCobaltServerEntry(b,{
groupid=BootstrapConfig.QA_GROUP_ID,
group=BootstrapConfig.QA_GROUP_NAME,
name=BootstrapConfig.QA_SERVER_NAME,
host=c,
port=BootstrapConfig.QA_RELAY_PORT,
new=0,
hot=1,
tj=0,
serverIndex=BootstrapConfig.QA_SERVER_INDEX,
})
end
else
local h=(d<65535)and(d+1)or d
local i=tonumber(e)
local j=i and tostring(i+1)or BootstrapConfig.QA_GROUP_ID
g[#g+1]=BootstrapConfig.buildCobaltServerEntry(b,{
groupid=j,
group="game"..j,
name="S2",
host=c,
port=h,
new=0,
hot=1,
tj=0,
serverIndex=BootstrapConfig.QA_SERVER_INDEX,
})
end
return g
end
function BootstrapConfig.getFallbackServers(a)
return BootstrapConfig.buildCobaltServerEntries(a)
end
function BootstrapConfig.buildFallbackNoticeData(a)
local b=activeCfg(a)
return{
desc="",
url=BootstrapConfig.getSuperNoticeHtmlUrl(b,BootstrapConfig.getDefaultGroupId(b)),
open=0,
}
end
function BootstrapConfig.buildFallbackLoginData(a,b)
local c,d
if isConfigInstance(a)then
c=activeCfg(a)
d=b
else
c=singleton
d=a
end
local e=tostring((d~=nil and d~=""and d~=0)and d or BootstrapConfig.getDefaultPid(c))
return{
ActionType="2",
errordesc="OK(1-0)",
errornu="0",
newuser=0,
qid=e,
uid=e,
pid=e,
token=BootstrapConfig.getDefaultToken(c),
regPlosgn=BootstrapConfig.DEFAULT_PLOSGN,
env=(c and c.profile)or"local",
idcardStatus="1",
isForceRealName="0",
}
end
function BootstrapConfig.buildFallbackLoginHash(a,b,c,d,e)
local f,g,h,i,j
if isConfigInstance(a)then
f=activeCfg(a)
g,h,i,j=b,c,d,e
else
f=singleton
g,h,i,j=a,b,c,d
end
local k=type(g)=="table"and g or BootstrapConfig.buildCobaltServerEntry(f)
local l=tostring(k.groupid or BootstrapConfig.getDefaultGroupId(f))
local m=tostring(k.group or("game"..l))
local n=tostring(k.host or BootstrapConfig.getRelayHost(f))
local o=tonumber(k.port)or BootstrapConfig.getRelayPort(f)
local p=tostring((h~=nil and h~=""and h~=0)and h or BootstrapConfig.getDefaultPid(f))
local q=tostring((i~=nil and i~=""and i~=0)and i or BootstrapConfig.DEFAULT_UUID)
local r=tostring((j~=nil and j~="")and j or BootstrapConfig.DEFAULT_PLATFORM)
local s=rawget(_G,"os")
local t=(type(s)=="table"and type(s.time)=="function")and s.time()or 1795500500
local u=string.format("local_hash:%s:%s:%d:%s",p,m,t,q)
local v="ca3af86a8dfe60e3a0893e4c0597f003"
local w=rawget(_G,"CCCrypto")
if type(w)=="table"or type(w)=="userdata"then
local x,y=pcall(function()return w:md5(u,#u,false)end)
if x and type(y)=="string"and#y==32 then
v=string.lower(y)
end
end
local z=rawget(_G,"g")
local A=p
if type(z)=="table"and type(z.sdkLoginData)=="table"and z.sdkLoginData.qid~=nil then
A=tostring(z.sdkLoginData.qid)
end
return{
AMF=3,
b_fightLog=1,
canCreateUser=1,
canPay=1,
errordesc="OK",
errornu="0",
feignRoleId="343942",
returnGold=0,
quickReg=0,
hash=v,
host=n,
mergeServerTime=tonumber(k.mergeServerTime)or 0,
offset=tostring(k.offset or BootstrapConfig.DEFAULT_TIMEZONE_OFFSET),
openDateTime=BootstrapConfig.DEFAULT_OPEN_DATETIME_STR,
pid=p,
plname=r,
plosgn=BootstrapConfig.DEFAULT_PLOSGN,
port=o,
ptype=0,
qid=A,
serverID=m,
timestamp=t,
uuid=q,
clientAddress=BootstrapConfig.getHttpBaseUrl(f),
}
end
function BootstrapConfig.normalizeDeviceInfo(a,b,c)
local d,e,f
if isConfigInstance(a)then
d=activeCfg(a)
e,f=b,c
else
d=singleton
e,f=a,b
end
local g={}
if type(e)=="table"then
for h,i in pairs(e)do
g[h]=i
end
end
local j=rawget(_G,"g")
local k=BootstrapConfig.DEFAULT_PACKAGE_VERSION
local l=BootstrapConfig.DEFAULT_SCRIPT_VERSION
local m=BootstrapConfig.DEFAULT_SDK_VERSION
if type(j)=="table"then
if type(j.pkgVer)=="table"then
k=tostring(j.pkgVer.package or k)
l=tostring(j.pkgVer.script or l)
end
if j.pkgVersion then k=tostring(j.pkgVersion)end
if j.scrVersion then l=tostring(j.scrVersion)end
if j.SDKVersion then m=tostring(j.SDKVersion)end
end
local n=tostring(g.Model or g.model or"PC")
local o=tostring(g.UUID or g.uuid or f or BootstrapConfig.DEFAULT_UUID)
local p=tostring(g.Network or g.network or"wifi")
local q=tostring(g.os or(BootstrapConfig.isDesktopRuntime(d)and"win32"or"android"))
local r=tostring(g.brand or"Windows")
local s=tostring(g.SystemVersion or g.sysVersion or"10.0")
g.Model=n
g.model=n
g.UUID=o
g.uuid=o
g.Network=p
g.network=p
g.os=q
g.brand=r
g.sdk=tostring(g.sdk or m)
g.SystemVersion=s
g.sysVersion=s
g.AppVersion=tostring(g.AppVersion or g.versionName or k)
g.AppVersionCode=tostring(g.AppVersionCode or k)
g.versionName=g.AppVersion
g.packageVersion=tostring(g.packageVersion or k)
g.scriptVersion=tostring(g.scriptVersion or l)
g.PackageName=tostring(g.PackageName or"com.vnsg2.desktop")
g.MemoryTotal=tostring(g.MemoryTotal or"8192")
g.MemoryFree=tostring(g.MemoryFree or"4096")
g.MemoryApp=tostring(g.MemoryApp or"256")
g.FileName=tostring(g.FileName or"")
g.Time=tostring(g.Time or"0")
g.imei=tostring(g.imei or o)
return g
end
function BootstrapConfig.defaultDeviceFeature()
return{
topDangerHeigth=0,
bottomDangerHeight=0,
leftDangerWidth=0,
rightDangerWidth=0,
safeInsetTop=0,
safeInsetBottom=0,
safeInsetLeft=0,
safeInsetRight=0,
statusBarHeight=0,
navigationBarHeight=0,
}
end
function BootstrapConfig.applyRuntimeOverrides(a,b)
local c,d
if isConfigInstance(a)then
c=activeCfg(a)
d=b
else
c=singleton
d=a
end
d=d or rawget(_G,"g")
if type(d)~="table"or not c then
return
end
local e=rawget(_G,"g_protect")
if c.skipHotUpdate then
d.isRefresh=false
end
d.debugHost=c.gameHost
if c.pid then
d.debugPid=c.pid
if c.preseedLuaPid or d.isSDK==false then
d.pid=d.pid or c.pid
if type(e)=="table"then
e.pid=e.pid or c.pid
end
end
end
if c.token and(c.preseedLuaPid or d.isSDK==false)then
d.token=d.token or c.token
if type(e)=="table"then
e.token=e.token or c.token
end
end
end
function BootstrapConfig:summary()
return string.format(
"[BootstrapConfig] profile=%s local=%s os=%s(%s) mapi=%s game=%s:%d group=%s skipHotUpdate=%s pid=%s",
tostring(self.profile),
tostring(self.isLocalMode),
tostring(self.currentOS),
tostring(self.nativeOS),
tostring(self.mapiUrl),
tostring(self.gameHost),
tonumber(self.gamePort)or 0,
tostring(self.defaultGroupId),
tostring(self.skipHotUpdate),
tostring(self.pid or"<sdk>")
)
end
singleton=rawget(_G,"__KESTREL_BOOTSTRAP_CONFIG__")
if type(singleton)~="table"then
singleton=BootstrapConfig.resolve()
rawset(_G,"__KESTREL_BOOTSTRAP_CONFIG__",singleton)
else
setmetatable(singleton,BootstrapConfig)
end
function singleton:reload(a)
local b=BootstrapConfig.resolve(a)
for c in pairs(self)do
if c~="reload"then
self[c]=nil
end
end
for d,e in pairs(b)do
self[d]=e
end
setmetatable(self,BootstrapConfig)
rawset(_G,"__KESTREL_BOOTSTRAP_CONFIG__",self)
return self
end
rawset(_G,"BootstrapConfig",singleton)
if type(rawget(_G,"g"))=="table"then
_G.g.bootstrapConfig=singleton
end
if type(package)=="table"and type(package.loaded)=="table"then
package.loaded["bootstrap.BootstrapConfig"]=singleton
package.loaded["bootstrap/BootstrapConfig"]=singleton
package.loaded["config.BootstrapConfig"]=singleton
package.loaded["config/BootstrapConfig"]=singleton
package.loaded["BootstrapConfig"]=singleton
end
return singleton
