local BootstrapConfig={}BootstrapConfig.__index=BootstrapConfig BootstrapConfig.DEFAULT_VNSG2_APP_KEY="2A0ce68806G8aJ58Mo6_vnsg2@OmZHv"
BootstrapConfig.DEFAULT_FONT_NAME="FZY4JW--GB1-0.ttf"BootstrapConfig.DEFAULT_PACKAGE_VERSION="1.0.34"
BootstrapConfig.DEFAULT_SCRIPT_VERSION="1.0.1194"BootstrapConfig.DEFAULT_SDK_VERSION="0.10.41"
BootstrapConfig.DEFAULT_HTTP_URL="http://127.0.0.1:8080"BootstrapConfig.QA_HTTP_URL="http://127.0.0.1:18080"
BootstrapConfig.DEFAULT_RELAY_HOST="127.0.0.1"BootstrapConfig.DEFAULT_RELAY_PORT=8160 BootstrapConfig.QA_RELAY_PORT=18160
BootstrapConfig.DEFAULT_GROUP_ID="2900161"BootstrapConfig.DEFAULT_GROUP_NAME="game2900161"BootstrapConfig.DEFAULT_SERVER_NAME="S161.Võ Xương (127.0.0.1)"
BootstrapConfig.DEFAULT_SERVER_INDEX=161 BootstrapConfig.DEFAULT_OPEN_TIMESTAMP=1541469600
BootstrapConfig.DEFAULT_OPEN_DATETIME_STR="2018-11-06-09-00-00"BootstrapConfig.DEFAULT_TIMEZONE_OFFSET="-420"
BootstrapConfig.QA_GROUP_ID="2900162"BootstrapConfig.QA_GROUP_NAME="game2900162"BootstrapConfig.QA_SERVER_NAME="S162.Tương Dương (QA 127.0.0.1)"
BootstrapConfig.QA_SERVER_INDEX=162 BootstrapConfig.DEFAULT_PID="636df6782106606d"BootstrapConfig.DEFAULT_QID="100001"
BootstrapConfig.DEFAULT_UUID="WIN64-AXMOL-LOCAL-0001"BootstrapConfig.DEFAULT_TOKEN="SID_local_dev_session_0001"
BootstrapConfig.DEFAULT_PLATFORM="vngandroid"BootstrapConfig.DEFAULT_OS="android"BootstrapConfig.DEFAULT_GN="vnsg2"
BootstrapConfig.DEFAULT_PLOSGN=2 BootstrapConfig.autoAcceptAgreementOnDesktop=true BootstrapConfig.PROFILES={
["local"]={profile="local",isLocalMode=true,mapiUrl=BootstrapConfig.DEFAULT_HTTP_URL,gameHost=BootstrapConfig.DEFAULT_RELAY_HOST,
gamePort=BootstrapConfig.DEFAULT_RELAY_PORT,defaultGroupId=BootstrapConfig.DEFAULT_GROUP_ID,gn=BootstrapConfig.DEFAULT_GN,
groupName=BootstrapConfig.DEFAULT_GN,groupBase="500",pl="android",os=BootstrapConfig.DEFAULT_OS,locale="zh_CN",
language="vi_VN",appKey=BootstrapConfig.DEFAULT_VNSG2_APP_KEY,skipHotUpdate=true,httpConnTimeout=15,
httpReadTimeout=30,downloadSpeed=32,},["original"]={profile="original",isLocalMode=false,mapiUrl="https://mapivnsg2staging2.mto.zing.vn",
gameHost="61.28.240.20",gamePort=8001,defaultGroupId="2900001",gn=BootstrapConfig.DEFAULT_GN,groupName="sgchuanqi",
groupBase="500",pl=nil,os=nil,locale="zh_CN",language="vi_VN",appKey=BootstrapConfig.DEFAULT_VNSG2_APP_KEY,
skipHotUpdate=false,httpConnTimeout=15,httpReadTimeout=30,downloadSpeed=32,},}local ENV_ALIASES={profile={
"KESTREL_PROFILE","KESTREL_MODE","KESTREL_ENV","COBALT_PROFILE","COBALT_MODE","GCLIENT_PROFILE",},
localMode={"KESTREL_LOCAL_MODE","COBALT_LOCAL_MODE","GCLIENT_LOCAL_MODE",},mapiUrl={"KESTREL_MAPI_URL",
"COBALT_MAPI_URL","COBALT_RELAY_HTTP_URL","COBALT_HTTP_URL","COBALT_HTTP_HOST","GCLIENT_HTTP_HOST",
"GCLIENT_MAPI_URL","GCLIENT_AUTH_URL",},authUrl={"KESTREL_AUTH_URL","COBALT_AUTH_URL","GCLIENT_AUTH_URL",
},serverListUrl={"KESTREL_SERVER_LIST_URL","COBALT_SERVER_LIST_URL","GCLIENT_SERVER_LIST_URL",},gameHost={
"KESTREL_GAME_HOST","COBALT_GAME_HOST","COBALT_RELAY_HOST","COBALT_PUBLIC_HOST","GCLIENT_GAME_HOST",
"GCLIENT_TCP_HOST",},gamePort={"KESTREL_GAME_PORT","COBALT_GAME_PORT","COBALT_RELAY_TCP_PORT",
"COBALT_TCP_PORT","GCLIENT_GAME_PORT","GCLIENT_TCP_PORT",},defaultGroupId={"KESTREL_GROUP_ID",
"COBALT_GROUP_ID","COBALT_RELAY_GROUP_ID","GCLIENT_GROUP_ID",},pid={"KESTREL_PID","COBALT_PID",
"GCLIENT_ACCOUNT_PID",},token={"KESTREL_TOKEN","COBALT_TOKEN","GCLIENT_ACCOUNT_TOKEN",},useLocalStubAuth={
"KESTREL_USE_LOCAL_STUB_AUTH","COBALT_USE_LOCAL_STUB_AUTH","GCLIENT_USE_LOCAL_STUB_AUTH",},preseedLuaPid={
"KESTREL_PRESEED_PID","COBALT_PRESEED_PID","GCLIENT_PRESEED_PID",},skipHotUpdate={
"KESTREL_SKIP_HOTUPDATE","COBALT_SKIP_HOTUPDATE","GCLIENT_SKIP_HOTUPDATE",},insecureTls={
"KESTREL_INSECURE_TLS","COBALT_INSECURE_TLS","GCLIENT_INSECURE_TLS",},gn={"KESTREL_GN","COBALT_GN",
"GCLIENT_GN",},pl={"KESTREL_PL","COBALT_PL","GCLIENT_PL",},os={"KESTREL_OS","COBALT_OS","GCLIENT_OS",},
locale={"KESTREL_LOCALE","COBALT_LOCALE","GCLIENT_LOCALE",},appKey={"KESTREL_APP_KEY","COBALT_APP_KEY",
"GCLIENT_APP_KEY",},preserveMessageBox={"KESTREL_PRESERVE_MESSAGEBOX","COBALT_PRESERVE_MESSAGEBOX",
"GCLIENT_PRESERVE_MESSAGEBOX",},writableDir={"KESTREL_WRITABLE_DIR","GCLIENT_WRITABLE_DIR"},profileDir={"KESTREL_PROFILE_DIR","GCLIENT_PROFILE_DIR"},
sessionFile={"KESTREL_SESSION_FILE","GCLIENT_SESSION_FILE"},uuidFile={"KESTREL_UUID_FILE","GCLIENT_UUID_FILE"},
baseAssetsDir={"KESTREL_BASE_ASSETS_DIR","GCLIENT_BASE_ASSETS_DIR"},assetsDir={"KESTREL_ASSETS_DIR","GCLIENT_ASSETS_DIR"},
resourcesDir={"KESTREL_RESOURCES_DIR","GCLIENT_RESOURCES_DIR"},}local CPP_TABLE_ALIASES={profile={"profile","mode","env","KESTREL_PROFILE","KESTREL_MODE"},
localMode={"localMode","isLocalMode","KESTREL_LOCAL_MODE","COBALT_LOCAL_MODE"},mapiUrl={"mapiUrl","httpHost","host","KESTREL_MAPI_URL","COBALT_MAPI_URL","GCLIENT_HTTP_HOST"},
authUrl={"authUrl","KESTREL_AUTH_URL","COBALT_AUTH_URL","GCLIENT_AUTH_URL"},serverListUrl={"serverListUrl","KESTREL_SERVER_LIST_URL","COBALT_SERVER_LIST_URL"},
gameHost={"gameHost","tcpHost","KESTREL_GAME_HOST","COBALT_GAME_HOST","GCLIENT_GAME_HOST"},gamePort={"gamePort","tcpPort","KESTREL_GAME_PORT","COBALT_GAME_PORT","GCLIENT_GAME_PORT"},
defaultGroupId={"defaultGroupId","groupId","KESTREL_GROUP_ID","COBALT_GROUP_ID"},pid={"pid","accountPid","KESTREL_PID","COBALT_PID","GCLIENT_ACCOUNT_PID"},
token={"token","accountToken","KESTREL_TOKEN","COBALT_TOKEN","GCLIENT_ACCOUNT_TOKEN"},useLocalStubAuth={"useLocalStubAuth","KESTREL_USE_LOCAL_STUB_AUTH","GCLIENT_USE_LOCAL_STUB_AUTH"},
preseedLuaPid={"preseedLuaPid","KESTREL_PRESEED_PID"},skipHotUpdate={"skipHotUpdate","KESTREL_SKIP_HOTUPDATE","COBALT_SKIP_HOTUPDATE"},
insecureTls={"insecureTls","GCLIENT_INSECURE_TLS","KESTREL_INSECURE_TLS"},gn={"gn","groupName","KESTREL_GN"},
pl={"pl","platform","KESTREL_PL"},os={"os","currentOS","KESTREL_OS"},locale={"locale","KESTREL_LOCALE"},
language={"language"},appKey={"appKey","key","KESTREL_APP_KEY"},webHost={"webHost"},actUrl={"actUrl"},
checkVersionUrl={"checkVersionUrl"},customServiceQueUrlPat={"customServiceQueUrlPat"},
customServiceAnsUrlPat={"customServiceAnsUrlPat"},pushUrl={"pushUrl"},httpConnTimeout={"httpConnTimeout"},
httpReadTimeout={"httpReadTimeout"},downloadSpeed={"downloadSpeed"},preserveMessageBox={"preserveMessageBox","KESTREL_PRESERVE_MESSAGEBOX"},
isServer={"isServer","IS_SERVER"},writableDir={"writableDir","GCLIENT_WRITABLE_DIR"},profileDir={"profileDir","GCLIENT_PROFILE_DIR"},
sessionFile={"sessionFile","GCLIENT_SESSION_FILE"},uuidFile={"uuidFile","GCLIENT_UUID_FILE"},
baseAssetsDir={"baseAssetsDir","GCLIENT_BASE_ASSETS_DIR"},assetsDir={"assetsDir","GCLIENT_ASSETS_DIR"},
resourcesDir={"resourcesDir","GCLIENT_RESOURCES_DIR"},}local singleton local function trim(s)if type(s)~="string"then
return nil end local res=string.gsub(s,"^%s*(.-)%s*$","%1")if res==""then return nil end return res end
local function safeGetenv(varName)local sysOs=rawget(_G,"os")if type(sysOs)=="table"and type(sysOs.getenv)=="function"then
local ok,val=pcall(sysOs.getenv,varName)if ok and type(val)=="string"then return trim(val)end end return nil
end local function parseBool(val)if type(val)=="boolean"then return val elseif type(val)=="number"then
return val~=0 elseif type(val)=="string"then local norm=string.lower(trim(val)or"")if norm=="1"or norm=="true"or norm=="yes"or norm=="on"or norm=="enabled"then
return true elseif norm=="0"or norm=="false"or norm=="no"or norm=="off"or norm=="disabled"then return false
end end return nil end local function parsePort(val)if val==nil then return nil end local n=tonumber(val)
if n and n>=1 and n<=65535 and math.floor(n)==n then return n end return nil end local function normalizeEndpointUrl(rawUrl,defaultScheme)
local cleaned=trim(rawUrl)if not cleaned then return nil end if not string.match(cleaned,"^https?://")then
local scheme=defaultScheme or"http"cleaned=scheme.."://"..cleaned end return cleaned end local function normalizeBaseUrl(rawUrl,defaultScheme)
local cleaned=normalizeEndpointUrl(rawUrl,defaultScheme)if not cleaned then return nil end cleaned=string.gsub(cleaned,"/+$","")
return cleaned end local function joinUrl(baseUrl,path)local base=normalizeBaseUrl(baseUrl)or BootstrapConfig.DEFAULT_HTTP_URL
local suffix=tostring(path or"")if suffix==""then return base end if string.sub(suffix,1,1)~="/"then
suffix="/"..suffix end return base..suffix end local function lookupFromTable(tbl,keys)if type(tbl)~="table"or type(keys)~="table"then
return nil,nil end for i=1,#keys do local k=keys[i]local v=tbl[k]if v~=nil and(type(v)~="string"or trim(v)~=nil)then
return v,k end end return nil,nil end local function lookupFromEnv(keys,customGetenv)if type(keys)~="table"then
return nil,nil end local getter=customGetenv or safeGetenv for i=1,#keys do local k=keys[i]local v=getter(k)
if v~=nil and v~=""then return v,k end end return nil,nil end local function compileChunk(src,chunkName,env)
local loader=rawget(_G,"loadstring")or rawget(_G,"load")if type(loader)~="function"then return nil,"no Lua chunk loader available"
end if rawget(_G,"setfenv")then local fn,err=loader(src,chunkName)if not fn then return nil,err end
setfenv(fn,env)return fn,nil else return loader(src,chunkName,"t",env)end end local function tryLoadOverrideFile(explicitPath)
local candidates={}if type(explicitPath)=="string"and explicitPath~=""then candidates[#candidates+1]=explicitPath
else local gTbl=rawget(_G,"g")if type(gTbl)=="table"then if type(gTbl.writablePath)=="string"and gTbl.writablePath~=""then
candidates[#candidates+1]=gTbl.writablePath.."Resources/scripts/local_override.lua"candidates[#candidates+1]=gTbl.writablePath.."local_override.lua"
end if type(gTbl.scriptFullPath)=="string"and gTbl.scriptFullPath~=""then candidates[#candidates+1]=gTbl.scriptFullPath.."/local_override.lua"
end end candidates[#candidates+1]="scripts/local_override.lua"candidates[#candidates+1]="local_override.lua"
end local src,resolvedPath=nil,nil local ccFileUtilsCls=rawget(_G,"CCFileUtils")if not explicitPath and ccFileUtilsCls and type(ccFileUtilsCls.sharedFileUtils)=="function"then
local okFu,fileUtils=pcall(ccFileUtilsCls.sharedFileUtils,ccFileUtilsCls)if okFu and fileUtils then local relCandidates={"scripts/local_override.lua","local_override.lua"}
for i=1,#relCandidates do local rel=relCandidates[i]local okExist,exists=pcall(function()return fileUtils.isFileExist and fileUtils:isFileExist(rel)
end)if okExist and exists and type(fileUtils.getStringFromFile)=="function"then local okRead,content=pcall(fileUtils.getStringFromFile,fileUtils,rel)
if okRead and type(content)=="string"and content~=""then src=content resolvedPath=rel break end end end
end end if not src then local sysIo=rawget(_G,"io")if type(sysIo)=="table"and type(sysIo.open)=="function"then
for i=1,#candidates do local path=candidates[i]local okOpen,fh=pcall(sysIo.open,path,"rb")if okOpen and fh then
local content=fh:read("*a")fh:close()if type(content)=="string"and content~=""then src=content
resolvedPath=path break end end end end end if not src then return nil,nil end if string.sub(src,1,3)=="\239\187\191"then
src=string.sub(src,4)end local assigned={}local sandboxEnv=setmetatable({},{__index=_G,__newindex=function(_,k,v)
rawset(assigned,k,v)end,})local fn,compileErr=compileChunk(src,"@"..tostring(resolvedPath),sandboxEnv)if not fn then
print("[BootstrapConfig] WARN: failed to compile "..tostring(resolvedPath)..": "..tostring(compileErr))
return nil,nil end local okExec,ret=pcall(fn)if not okExec then print("[BootstrapConfig] WARN: failed to execute "..tostring(resolvedPath)..": "..tostring(ret))
return nil,nil end if type(ret)=="table"then return ret,resolvedPath end return assigned,resolvedPath end
local function isConfigInstance(obj)return type(obj)=="table"and(obj==BootstrapConfig or getmetatable(obj)==BootstrapConfig)
end local function activeCfg(maybeSelf)if type(maybeSelf)=="table"and getmetatable(maybeSelf)==BootstrapConfig then
return maybeSelf end return singleton end
function BootstrapConfig.detectPlatform(customGetenv)local isServer=(rawget(_G,"IS_SERVER")==true)local targetPlatform=nil
local appCls=rawget(_G,"CCApplication")if not isServer and appCls and type(appCls.sharedApplication)=="function"then
local okApp,app=pcall(appCls.sharedApplication,appCls)if okApp and app and type(app.getTargetPlatform)=="function"then
local okPlat,plat=pcall(app.getTargetPlatform,app)if okPlat then targetPlatform=plat end end end local kWin=rawget(_G,"kTargetWindows")
local kLinux=rawget(_G,"kTargetLinux")local kMac=rawget(_G,"kTargetMacOS")local kIphone=rawget(_G,"kTargetIphone")
local kIpad=rawget(_G,"kTargetIpad")local kAndroid=rawget(_G,"kTargetAndroid")local nativeOS=nil local isDesktop=false
local currentOS="android"if targetPlatform~=nil then if kWin~=nil and targetPlatform==kWin then nativeOS="windows"
isDesktop=true currentOS="android"elseif kLinux~=nil and targetPlatform==kLinux then nativeOS="linux"
isDesktop=true currentOS="android"elseif kMac~=nil and targetPlatform==kMac then nativeOS="macos"
isDesktop=true currentOS="ios"elseif(kIphone~=nil and targetPlatform==kIphone)or(kIpad~=nil and targetPlatform==kIpad)then
nativeOS="ios"isDesktop=false currentOS="ios"elseif kAndroid~=nil and targetPlatform==kAndroid then
nativeOS="android"isDesktop=false currentOS="android"else nativeOS="desktop"isDesktop=true currentOS="android"
end else local getter=customGetenv or safeGetenv local sep=(type(package)=="table"and type(package.config)=="string"and string.sub(package.config,1,1))or"/"
local hostOsEnv=string.lower(getter("OS")or getter("OSTYPE")or"")if sep=="\\"or string.find(hostOsEnv,"win",1,true)then
nativeOS="windows"elseif string.find(hostOsEnv,"darwin",1,true)or string.find(hostOsEnv,"mac",1,true)then
nativeOS="macos"else nativeOS="linux"end isDesktop=not isServer currentOS=(nativeOS=="macos")and"ios"or"android"
end return{isServer=isServer,targetPlatform=targetPlatform,nativeOS=nativeOS,isDesktop=isDesktop,
currentOS=currentOS,}end function BootstrapConfig.resolve(opts)opts=type(opts)=="table"and opts or{}local cppTable=opts.cppBootstrap
if cppTable==nil then cppTable=rawget(_G,"__KESTREL_BOOTSTRAP__")end local customGetenv=opts.getenv local overrideTable,overridePath=nil,nil
if opts.overrideTable~=nil then overrideTable=opts.overrideTable overridePath=opts.overridePath or"opts.overrideTable"
elseif opts.disableOverrideFile~=true then overrideTable,overridePath=tryLoadOverrideFile(opts.overridePath)
end local plat=BootstrapConfig.detectPlatform(customGetenv)local sources={}local function pick(field)
local aliases=CPP_TABLE_ALIASES[field]or{field}local v1,k1=lookupFromTable(cppTable,aliases)if v1~=nil then
sources[field]="cpp:__KESTREL_BOOTSTRAP__."..tostring(k1)return v1,1,k1 end local envKeys=ENV_ALIASES[field]
local v2,k2=lookupFromEnv(envKeys,customGetenv)if v2~=nil then sources[field]="env:"..tostring(k2)return v2,2,k2
end local v3,k3=lookupFromTable(overrideTable,aliases)if v3~=nil then sources[field]="file:"..tostring(overridePath or"local_override.lua")..":"..tostring(k3)
return v3,3,k3 end return nil,nil,nil end local rawIsServer=pick("isServer")local parsedIsServer=parseBool(rawIsServer)
local isServer=(parsedIsServer~=nil)and parsedIsServer or plat.isServer local rawProfile=pick("profile")
local rawLocalMode=pick("localMode")local rawMapiUrl=pick("mapiUrl")local rawAuthUrl=pick("authUrl")local rawServerListUrl=pick("serverListUrl")
local rawGameHost=pick("gameHost")local rawGamePort=pick("gamePort")local rawGroupId=pick("defaultGroupId")
local rawPid,pidTier,pidKey=pick("pid")local rawToken=pick("token")local rawStubAuth=pick("useLocalStubAuth")
local rawPreseedPid=pick("preseedLuaPid")local rawSkipHotUpdate=pick("skipHotUpdate")local rawInsecureTls=pick("insecureTls")
local explicitLocalMode=parseBool(rawLocalMode)local normProfile=type(rawProfile)=="string"and string.lower(trim(rawProfile)or"")or nil
if explicitLocalMode==nil and normProfile then if normProfile=="local"or normProfile=="cobalt"or normProfile=="dev"or normProfile=="desktop"then
explicitLocalMode=true elseif normProfile=="original"or normProfile=="legacy"or normProfile=="remote"or normProfile=="live"or normProfile=="prod"then
explicitLocalMode=false end end local hasLocalOverrideSignal=(rawMapiUrl~=nil)or(rawAuthUrl~=nil)or(rawServerListUrl~=nil)
or(rawGameHost~=nil)or(rawGamePort~=nil)or(rawPid~=nil)or(parseBool(rawStubAuth)==true)local isLocalMode
if explicitLocalMode~=nil then isLocalMode=explicitLocalMode elseif hasLocalOverrideSignal then
isLocalMode=true elseif plat.isDesktop then isLocalMode=true else isLocalMode=false end local baseProfileName=isLocalMode and"local"or"original"
local defaults=BootstrapConfig.PROFILES[baseProfileName]local function withDefault(field,rawVal,transform)
local val=rawVal if val~=nil and transform then val=transform(val)end if val~=nil then return val end
sources[field]="default:"..baseProfileName return defaults[field]end local mapiUrl=withDefault("mapiUrl",rawMapiUrl,normalizeBaseUrl)
local authUrl=normalizeBaseUrl(rawAuthUrl)if not authUrl then authUrl=mapiUrl sources.authUrl=sources.mapiUrl or("default:"..baseProfileName)
end local gameHost=withDefault("gameHost",rawGameHost,trim)local gamePort=parsePort(rawGamePort)if not gamePort then
if isLocalMode and string.match(mapiUrl,":18080$")then gamePort=BootstrapConfig.QA_RELAY_PORT sources.gamePort="inferred:18080->18160"
else gamePort=defaults.gamePort sources.gamePort="default:"..baseProfileName end end local defaultGroupId=tostring(withDefault("defaultGroupId",rawGroupId,trim))
local pid=(rawPid~=nil)and trim(tostring(rawPid))or nil local token=(rawToken~=nil)and trim(tostring(rawToken))or nil
local useLocalStubAuth=parseBool(rawStubAuth)if useLocalStubAuth==nil then useLocalStubAuth=(token=="win32_guest_token")
sources.useLocalStubAuth="default:"..baseProfileName end local preseedLuaPid=parseBool(rawPreseedPid)if preseedLuaPid==nil then
preseedLuaPid=(pid~=nil)and(useLocalStubAuth==true and pidKey~="GCLIENT_ACCOUNT_PID")sources.preseedLuaPid="default:"..baseProfileName
end local skipHotUpdate=parseBool(rawSkipHotUpdate)if skipHotUpdate==nil then skipHotUpdate=defaults.skipHotUpdate or plat.isDesktop
sources.skipHotUpdate="default:"..baseProfileName end local insecureTls=parseBool(rawInsecureTls)if insecureTls==nil then
insecureTls=isLocalMode sources.insecureTls="default:"..baseProfileName end local rawGn=pick("gn")local rawPl=pick("pl")
local rawOs=pick("os")local rawLocale=pick("locale")local rawLanguage=pick("language")local rawAppKey=pick("appKey")
local resolvedOS=trim(rawOs)if not resolvedOS then resolvedOS=defaults.os or plat.currentOS sources.os="default:"..baseProfileName
end local resolvedPl=trim(rawPl)if not resolvedPl then local gTbl=rawget(_G,"g")local gameCfgPl=(type(gTbl)=="table"and type(gTbl.gameConfig)=="table"and gTbl.gameConfig.pl)or nil
resolvedPl=defaults.pl or gameCfgPl or"develop"sources.pl="default:"..baseProfileName end local gn=withDefault("gn",rawGn,trim)
local locale=withDefault("locale",rawLocale,trim)local language=withDefault("language",rawLanguage,trim)
local appKey=withDefault("appKey",rawAppKey,trim)local serverListUrl=normalizeEndpointUrl(rawServerListUrl)
if not serverListUrl then serverListUrl=joinUrl(mapiUrl,"/phone/serverlist/")sources.serverListUrl="derived:mapiUrl"
end local rawWebHost=pick("webHost")local rawActUrl=pick("actUrl")local rawCheckVerUrl=pick("checkVersionUrl")
local rawCsQuePat=pick("customServiceQueUrlPat")local rawCsAnsPat=pick("customServiceAnsUrlPat")local rawPushUrl=pick("pushUrl")
local rawConnTimeout=pick("httpConnTimeout")local rawReadTimeout=pick("httpReadTimeout")local rawDlSpeed=pick("downloadSpeed")
local rawPreserveMsg=pick("preserveMessageBox")local webHost=normalizeBaseUrl(rawWebHost)if not webHost then
webHost=mapiUrl sources.webHost="derived:mapiUrl"end local actUrl=normalizeEndpointUrl(rawActUrl)if not actUrl then
actUrl=joinUrl(mapiUrl,"/act/research300?")sources.actUrl="derived:mapiUrl"end local checkVersionUrl=normalizeEndpointUrl(rawCheckVerUrl)
if not checkVersionUrl then checkVersionUrl=joinUrl(mapiUrl,"/phone/getversion?")sources.checkVersionUrl="derived:mapiUrl"
end local customServiceQueUrlPat=normalizeEndpointUrl(rawCsQuePat)if not customServiceQueUrlPat then
customServiceQueUrlPat=joinUrl(mapiUrl,
"/phone/question?serverID=%s&server_id=%d&content=%s&classID=%d&uid=%d&uname=%s&action=question")sources.customServiceQueUrlPat="derived:mapiUrl"
end local customServiceAnsUrlPat=normalizeEndpointUrl(rawCsAnsPat)if not customServiceAnsUrlPat then
customServiceAnsUrlPat=joinUrl(mapiUrl,"/phone/question?serverID=%s&server_id=%d&uid=%d&action=answer")
sources.customServiceAnsUrlPat="derived:mapiUrl"end local pushUrl=normalizeEndpointUrl(rawPushUrl)if not pushUrl then
pushUrl=joinUrl(mapiUrl,"/push")sources.pushUrl="derived:mapiUrl"end local preserveMessageBox=parseBool(rawPreserveMsg)
if preserveMessageBox==nil then preserveMessageBox=plat.isDesktop or isLocalMode sources.preserveMessageBox="default:"..baseProfileName
end local cfg=setmetatable({profile=baseProfileName,isLocalMode=isLocalMode,isServer=isServer,isDesktop=plat.isDesktop,
nativeOS=plat.nativeOS,targetPlatform=plat.targetPlatform,currentOS=(resolvedOS=="ios")and"ios"or plat.currentOS,
mapiUrl=mapiUrl,authUrl=authUrl,serverListUrl=serverListUrl,loginUrl=joinUrl(mapiUrl,"/phone/login"),
loginRoleUrl=joinUrl(mapiUrl,"/phone/loginrole/"),getHashUrl=joinUrl(mapiUrl,"/phone/gethash/"),
appleReviewUrl=joinUrl(mapiUrl,"/phone/applereview/"),noticeUrl=joinUrl(mapiUrl,"/phone/notice/"),
superNoticeUrl=joinUrl(mapiUrl,"/phone/supernotice/"),pushUrl=pushUrl,webHost=webHost,actUrl=actUrl,
checkVersionUrl=checkVersionUrl,customServiceQueUrlPat=customServiceQueUrlPat,customServiceAnsUrlPat=customServiceAnsUrlPat,
gameHost=gameHost,gamePort=gamePort,defaultGroupId=defaultGroupId,pid=pid,pidTier=pidTier,pidKey=pidKey,
token=token,useLocalStubAuth=useLocalStubAuth,preseedLuaPid=preseedLuaPid,skipHotUpdate=skipHotUpdate,
insecureTls=insecureTls,preserveMessageBox=preserveMessageBox,gn=gn,groupName=isLocalMode and gn or defaults.groupName,
groupBase=defaults.groupBase,pl=resolvedPl,os=resolvedOS,locale=locale,language=language,appKey=appKey,
httpConnTimeout=tonumber(rawConnTimeout)or defaults.httpConnTimeout,httpReadTimeout=tonumber(rawReadTimeout)or defaults.httpReadTimeout,
downloadSpeed=tonumber(rawDlSpeed)or defaults.downloadSpeed,writableDir=trim(pick("writableDir")),
profileDir=trim(pick("profileDir")),sessionFile=trim(pick("sessionFile")),uuidFile=trim(pick("uuidFile")),
baseAssetsDir=trim(pick("baseAssetsDir")),assetsDir=trim(pick("assetsDir")),resourcesDir=trim(pick("resourcesDir")),
overrideFile=overridePath,sources=sources,},BootstrapConfig)return cfg end
function BootstrapConfig.isDesktopRuntime(maybeSelf)local cfg=activeCfg(maybeSelf)return cfg~=nil and cfg.isDesktop==true
end function BootstrapConfig.getHttpBaseUrl(maybeSelf)local cfg=activeCfg(maybeSelf)return normalizeBaseUrl(cfg and cfg.mapiUrl)or BootstrapConfig.DEFAULT_HTTP_URL
end function BootstrapConfig.getRelayHost(maybeSelf)local cfg=activeCfg(maybeSelf)return tostring((cfg and cfg.gameHost)or BootstrapConfig.DEFAULT_RELAY_HOST)
end function BootstrapConfig.getRelayPort(maybeSelf)local cfg=activeCfg(maybeSelf)return tonumber(cfg and cfg.gamePort)or BootstrapConfig.DEFAULT_RELAY_PORT
end function BootstrapConfig.getDefaultGroupId(maybeSelf)local cfg=activeCfg(maybeSelf)return tostring((cfg and cfg.defaultGroupId)or BootstrapConfig.DEFAULT_GROUP_ID)
end function BootstrapConfig.getDefaultPid(maybeSelf)local cfg=activeCfg(maybeSelf)if cfg and cfg.pid and cfg.pid~=""then
return tostring(cfg.pid)end return safeGetenv("GCLIENT_ACCOUNT_PID")or BootstrapConfig.DEFAULT_PID end
function BootstrapConfig.getDefaultToken(maybeSelf)local cfg=activeCfg(maybeSelf)if cfg and cfg.token and cfg.token~=""then
return tostring(cfg.token)end return safeGetenv("GCLIENT_ACCOUNT_TOKEN")or BootstrapConfig.DEFAULT_TOKEN
end function BootstrapConfig.isDevFallbackEnabled(maybeSelf)local envFlag=parseBool(safeGetenv("GCLIENT_DEV_FALLBACK")or safeGetenv("COBALT_DEV_FALLBACK"))
if envFlag~=nil then return envFlag end if parseBool(safeGetenv("GCLIENT_STRICT_ONLINE"))==true then
return false end local gTbl=rawget(_G,"g")if type(gTbl)=="table"and(gTbl.isDebug or gTbl.is_run_developing_code or not gTbl.isSDK)then
return true end return BootstrapConfig.isDesktopRuntime(maybeSelf)end
function BootstrapConfig.shouldAlwaysInjectLocalServer()return parseBool(safeGetenv("COBALT_RELAY_INJECT_LOCAL"))==true
end function BootstrapConfig.getDefaultFontName()return BootstrapConfig.DEFAULT_FONT_NAME end
function BootstrapConfig.normalizeFontName(fontName)if type(fontName)~="string"or fontName==""then return BootstrapConfig.DEFAULT_FONT_NAME
end local fixed=string.gsub(fontName,"\226\128\148","--")fixed=string.gsub(fixed,"\226\128\147","--")
return fixed end function BootstrapConfig.getProtocolStatusKey(pid)if pid==nil or pid==""then return"protocolStatus_guest"
end return"protocolStatus"..tostring(pid)end
function BootstrapConfig:buildMapiUrl(path)if not isConfigInstance(self)then return joinUrl(BootstrapConfig.getHttpBaseUrl(),self)
end return joinUrl(BootstrapConfig.getHttpBaseUrl(self),path)end
function BootstrapConfig.getSimulationHashUrl(maybeSelf)return safeGetenv("COBALT_SIMULATION_HASH_URL")or joinUrl(BootstrapConfig.getHttpBaseUrl(maybeSelf),"/phone/gethash")
end function BootstrapConfig.getSimulationPidUrl(maybeSelf)return safeGetenv("COBALT_SIMULATION_PID_URL")
or joinUrl(BootstrapConfig.getHttpBaseUrl(maybeSelf),"/api/login/createUser/guest")end
function BootstrapConfig.getSuperNoticeHtmlUrl(selfOrGroupId,maybeGroupId)local cfg,groupId if isConfigInstance(selfOrGroupId)then
cfg=activeCfg(selfOrGroupId)groupId=maybeGroupId else cfg=singleton groupId=selfOrGroupId end local gid=(groupId~=nil and tostring(groupId)~="")
and tostring(groupId)or BootstrapConfig.getDefaultGroupId(cfg)return joinUrl(BootstrapConfig.getHttpBaseUrl(cfg),
"/phone/supernotice?action=get&returntype=tpl&format=html&serverKey="..gid)end
function BootstrapConfig.buildCobaltServerEntry(selfOrOverrides,maybeOverrides)local cfg,overrides if isConfigInstance(selfOrOverrides)then
cfg=activeCfg(selfOrOverrides)overrides=type(maybeOverrides)=="table"and maybeOverrides or{}else cfg=singleton
overrides=type(selfOrOverrides)=="table"and selfOrOverrides or{}end local gid=tostring(overrides.groupid or BootstrapConfig.getDefaultGroupId(cfg))
local host=tostring(overrides.host or BootstrapConfig.getRelayHost(cfg))local port=tonumber(overrides.port)or BootstrapConfig.getRelayPort(cfg)
local defaultName=(cfg==nil or cfg.isLocalMode~=false)and BootstrapConfig.DEFAULT_SERVER_NAME or"S1"
return{groupid=gid,group=tostring(overrides.group or("game"..gid)),name=tostring(overrides.name or defaultName),
host=host,port=port,status=tonumber(overrides.status)or 1,hot=tonumber(overrides.hot)or 1,new=tonumber(overrides.new)or 1,
tj=tonumber(overrides.tj)or 1,show=tonumber(overrides.show)or 1,isRecall=tonumber(overrides.isRecall)or 0,
serverIndex=tonumber(overrides.serverIndex)or BootstrapConfig.DEFAULT_SERVER_INDEX,openDateTime=tonumber(overrides.openDateTime)or BootstrapConfig.DEFAULT_OPEN_TIMESTAMP,
mergeServerTime=tonumber(overrides.mergeServerTime)or 0,openPrize=tonumber(overrides.openPrize)or 0,
offset=tostring(overrides.offset or BootstrapConfig.DEFAULT_TIMEZONE_OFFSET),}end
function BootstrapConfig.buildCobaltServerEntries(maybeSelf)local cfg=activeCfg(maybeSelf)local host=BootstrapConfig.getRelayHost(cfg)
local primaryPort=BootstrapConfig.getRelayPort(cfg)local primaryGid=BootstrapConfig.getDefaultGroupId(cfg)
local isLocal=(cfg==nil or cfg.isLocalMode~=false)local entries={BootstrapConfig.buildCobaltServerEntry(cfg,{
groupid=primaryGid,group="game"..primaryGid,name=isLocal and BootstrapConfig.DEFAULT_SERVER_NAME or"S1",
host=host,port=primaryPort,new=1,hot=1,tj=1,serverIndex=BootstrapConfig.DEFAULT_SERVER_INDEX,}),}if isLocal then
if primaryPort~=BootstrapConfig.QA_RELAY_PORT then entries[#entries+1]=BootstrapConfig.buildCobaltServerEntry(cfg,{
groupid=BootstrapConfig.QA_GROUP_ID,group=BootstrapConfig.QA_GROUP_NAME,name=BootstrapConfig.QA_SERVER_NAME,
host=host,port=BootstrapConfig.QA_RELAY_PORT,new=0,hot=1,tj=0,serverIndex=BootstrapConfig.QA_SERVER_INDEX,
})end else local port2=(primaryPort<65535)and(primaryPort+1)or primaryPort local gidNum=tonumber(primaryGid)
local group2=gidNum and tostring(gidNum+1)or BootstrapConfig.QA_GROUP_ID entries[#entries+1]=BootstrapConfig.buildCobaltServerEntry(cfg,{
groupid=group2,group="game"..group2,name="S2",host=host,port=port2,new=0,hot=1,tj=0,serverIndex=BootstrapConfig.QA_SERVER_INDEX,
})end return entries end function BootstrapConfig.getFallbackServers(maybeSelf)return BootstrapConfig.buildCobaltServerEntries(maybeSelf)
end function BootstrapConfig.buildFallbackNoticeData(maybeSelf)local cfg=activeCfg(maybeSelf)return{desc="",
url=BootstrapConfig.getSuperNoticeHtmlUrl(cfg,BootstrapConfig.getDefaultGroupId(cfg)),open=0,}end
function BootstrapConfig.buildFallbackLoginData(selfOrPid,maybePid)local cfg,pid if isConfigInstance(selfOrPid)then
cfg=activeCfg(selfOrPid)pid=maybePid else cfg=singleton pid=selfOrPid end local resolvedPid=tostring((pid~=nil and pid~=""and pid~=0)and pid or BootstrapConfig.getDefaultPid(cfg))
return{ActionType="2",errordesc="OK(1-0)",errornu="0",newuser=0,qid=resolvedPid,uid=resolvedPid,pid=resolvedPid,
token=BootstrapConfig.getDefaultToken(cfg),regPlosgn=BootstrapConfig.DEFAULT_PLOSGN,env=(cfg and cfg.profile)or"local",
idcardStatus="1",isForceRealName="0",}end
function BootstrapConfig.buildFallbackLoginHash(selfOrServer,a2,a3,a4,a5)local cfg,server,pid,uuid,plname
if isConfigInstance(selfOrServer)then cfg=activeCfg(selfOrServer)server,pid,uuid,plname=a2,a3,a4,a5 else
cfg=singleton server,pid,uuid,plname=selfOrServer,a2,a3,a4 end local srv=type(server)=="table"and server or BootstrapConfig.buildCobaltServerEntry(cfg)
local gid=tostring(srv.groupid or BootstrapConfig.getDefaultGroupId(cfg))local groupName=tostring(srv.group or("game"..gid))
local host=tostring(srv.host or BootstrapConfig.getRelayHost(cfg))local port=tonumber(srv.port)or BootstrapConfig.getRelayPort(cfg)
local resolvedPid=tostring((pid~=nil and pid~=""and pid~=0)and pid or BootstrapConfig.getDefaultPid(cfg))
local resolvedUuid=tostring((uuid~=nil and uuid~=""and uuid~=0)and uuid or BootstrapConfig.DEFAULT_UUID)
local resolvedPl=tostring((plname~=nil and plname~="")and plname or BootstrapConfig.DEFAULT_PLATFORM)
local sysOs=rawget(_G,"os")local nowTs=(type(sysOs)=="table"and type(sysOs.time)=="function")and sysOs.time()or 1795500500
local rawSeed=string.format("local_hash:%s:%s:%d:%s",resolvedPid,groupName,nowTs,resolvedUuid)local hashHex="ca3af86a8dfe60e3a0893e4c0597f003"
local cryptoCls=rawget(_G,"CCCrypto")if type(cryptoCls)=="table"or type(cryptoCls)=="userdata"then local okMd5,md5Val=pcall(function()return cryptoCls:md5(rawSeed,#rawSeed,false)end)
if okMd5 and type(md5Val)=="string"and#md5Val==32 then hashHex=string.lower(md5Val)end end local gTbl=rawget(_G,"g")
local qidStr=resolvedPid if type(gTbl)=="table"and type(gTbl.sdkLoginData)=="table"and gTbl.sdkLoginData.qid~=nil then
qidStr=tostring(gTbl.sdkLoginData.qid)end return{AMF=3,b_fightLog=1,canCreateUser=1,canPay=1,errordesc="OK",
errornu="0",feignRoleId="343942",returnGold=0,quickReg=0,hash=hashHex,host=host,mergeServerTime=tonumber(srv.mergeServerTime)or 0,
offset=tostring(srv.offset or BootstrapConfig.DEFAULT_TIMEZONE_OFFSET),openDateTime=BootstrapConfig.DEFAULT_OPEN_DATETIME_STR,
pid=resolvedPid,plname=resolvedPl,plosgn=BootstrapConfig.DEFAULT_PLOSGN,port=port,ptype=0,qid=qidStr,
serverID=groupName,timestamp=nowTs,uuid=resolvedUuid,clientAddress=BootstrapConfig.getHttpBaseUrl(cfg),}
end function BootstrapConfig.normalizeDeviceInfo(selfOrRawInfo,a2,a3)local cfg,rawInfo,uuidFallback if isConfigInstance(selfOrRawInfo)then
cfg=activeCfg(selfOrRawInfo)rawInfo,uuidFallback=a2,a3 else cfg=singleton rawInfo,uuidFallback=selfOrRawInfo,a2
end local info={}if type(rawInfo)=="table"then for k,v in pairs(rawInfo)do info[k]=v end end local gTbl=rawget(_G,"g")
local pkgVer=BootstrapConfig.DEFAULT_PACKAGE_VERSION local scrVer=BootstrapConfig.DEFAULT_SCRIPT_VERSION
local sdkVer=BootstrapConfig.DEFAULT_SDK_VERSION if type(gTbl)=="table"then if type(gTbl.pkgVer)=="table"then
pkgVer=tostring(gTbl.pkgVer.package or pkgVer)scrVer=tostring(gTbl.pkgVer.script or scrVer)end if gTbl.pkgVersion then pkgVer=tostring(gTbl.pkgVersion)end
if gTbl.scrVersion then scrVer=tostring(gTbl.scrVersion)end if gTbl.SDKVersion then sdkVer=tostring(gTbl.SDKVersion)end
end local modelStr=tostring(info.Model or info.model or"PC")local uuidStr=tostring(info.UUID or info.uuid or uuidFallback or BootstrapConfig.DEFAULT_UUID)
local netStr=tostring(info.Network or info.network or"wifi")local osStr=tostring(info.os or(BootstrapConfig.isDesktopRuntime(cfg)and"win32"or"android"))
local brandStr=tostring(info.brand or"Windows")local sysVerStr=tostring(info.SystemVersion or info.sysVersion or"10.0")
info.Model=modelStr info.model=modelStr info.UUID=uuidStr info.uuid=uuidStr info.Network=netStr info.network=netStr
info.os=osStr info.brand=brandStr info.sdk=tostring(info.sdk or sdkVer)info.SystemVersion=sysVerStr info.sysVersion=sysVerStr
info.AppVersion=tostring(info.AppVersion or info.versionName or pkgVer)info.AppVersionCode=tostring(info.AppVersionCode or pkgVer)
info.versionName=info.AppVersion info.packageVersion=tostring(info.packageVersion or pkgVer)info.scriptVersion=tostring(info.scriptVersion or scrVer)
info.PackageName=tostring(info.PackageName or"com.vnsg2.desktop")info.MemoryTotal=tostring(info.MemoryTotal or"8192")
info.MemoryFree=tostring(info.MemoryFree or"4096")info.MemoryApp=tostring(info.MemoryApp or"256")info.FileName=tostring(info.FileName or"")
info.Time=tostring(info.Time or"0")info.imei=tostring(info.imei or uuidStr)return info end
function BootstrapConfig.defaultDeviceFeature()return{topDangerHeigth=0,bottomDangerHeight=0,
leftDangerWidth=0,rightDangerWidth=0,safeInsetTop=0,safeInsetBottom=0,safeInsetLeft=0,safeInsetRight=0,
statusBarHeight=0,navigationBarHeight=0,}end
function BootstrapConfig.applyRuntimeOverrides(selfOrTargetG,maybeTargetG)local cfg,targetG if isConfigInstance(selfOrTargetG)then
cfg=activeCfg(selfOrTargetG)targetG=maybeTargetG else cfg=singleton targetG=selfOrTargetG end targetG=targetG or rawget(_G,"g")
if type(targetG)~="table"or not cfg then return end local gp=rawget(_G,"g_protect")if cfg.skipHotUpdate then
targetG.isRefresh=false end targetG.debugHost=cfg.gameHost if cfg.pid then targetG.debugPid=cfg.pid if cfg.preseedLuaPid or targetG.isSDK==false then
targetG.pid=targetG.pid or cfg.pid if type(gp)=="table"then gp.pid=gp.pid or cfg.pid end end end if cfg.token and(cfg.preseedLuaPid or targetG.isSDK==false)then
targetG.token=targetG.token or cfg.token if type(gp)=="table"then gp.token=gp.token or cfg.token end end
end function BootstrapConfig:summary()return string.format(
"[BootstrapConfig] profile=%s local=%s os=%s(%s) mapi=%s game=%s:%d group=%s skipHotUpdate=%s pid=%s",
tostring(self.profile),tostring(self.isLocalMode),tostring(self.currentOS),tostring(self.nativeOS),
tostring(self.mapiUrl),tostring(self.gameHost),tonumber(self.gamePort)or 0,tostring(self.defaultGroupId),
tostring(self.skipHotUpdate),tostring(self.pid or"<sdk>"))end singleton=rawget(_G,"__KESTREL_BOOTSTRAP_CONFIG__")
if type(singleton)~="table"then singleton=BootstrapConfig.resolve()rawset(_G,"__KESTREL_BOOTSTRAP_CONFIG__",singleton)
else setmetatable(singleton,BootstrapConfig)end
function singleton:reload(opts)local refreshed=BootstrapConfig.resolve(opts)for k in pairs(self)do if k~="reload"then
self[k]=nil end end for k,v in pairs(refreshed)do self[k]=v end setmetatable(self,BootstrapConfig)rawset(_G,"__KESTREL_BOOTSTRAP_CONFIG__",self)
return self end rawset(_G,"BootstrapConfig",singleton)if type(rawget(_G,"g"))=="table"then _G.g.bootstrapConfig=singleton
end if type(package)=="table"and type(package.loaded)=="table"then package.loaded["bootstrap.BootstrapConfig"]=singleton
package.loaded["bootstrap/BootstrapConfig"]=singleton package.loaded["config.BootstrapConfig"]=singleton
package.loaded["config/BootstrapConfig"]=singleton package.loaded["BootstrapConfig"]=singleton end return singleton
