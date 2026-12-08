local TMContext=rawget(_G,"TMContext")
if type(TMContext)~="table"then
TMContext={}
end
TMContext.SERVICES={
"databaseManager",
"mainData",
"shopManager",
"bagManager",
"decomposeManager",
"rewardManager",
"spendManager",
"costManager",
"floatTipsManager",
"fullScreenTipsManager",
"userHeadManager",
"legionCrossServerRedManager",
"priceIconFactory",
"itemFactory",
"panelNameConst",
"sceneNameConst",
"noteConst",
"netConst",
"network",
"redPointManager",
"heroDressStoryManager",
"linkTargetManager",
"mainRedPointManager",
"battleManager",
"rewardListInfoManager",
"fcChangeMotionItem",
"openSwitchConst",
"linkTargetTypeConst",
"menuConst",
"shopConst",
"superMapConst",
}
local CONST_SERVICES={
panelNameConst=true,
sceneNameConst=true,
noteConst=true,
netConst=true,
openSwitchConst=true,
linkTargetTypeConst=true,
menuConst=true,
shopConst=true,
superMapConst=true,
}
TMContext.DEFAULT_ALIAS_MODULES={
"core.tm_aliases_modules",
"core.tm_aliases_struct_data",
"core.tm_aliases_ui",
}
TMContext._savedMainGlobals=TMContext._savedMainGlobals or{}
TMContext._savedKeys=TMContext._savedKeys or{}
TMContext._constFallbacks=TMContext._constFallbacks or{}
TMContext._bridgedMainDataFields=TMContext._bridgedMainDataFields or{}
TMContext._aliasRegistry=TMContext._aliasRegistry or{}
TMContext._aliasModuleCache=TMContext._aliasModuleCache or{}
TMContext._serviceSet=TMContext._serviceSet or{}
for i=1,#TMContext.SERVICES do
TMContext._serviceSet[TMContext.SERVICES[i]]=true
end
local function _normalizeSpec(spec)
if type(spec)~="string"then
return nil,nil
end
local clean=string.gsub(spec,"^%s+","")
clean=string.gsub(clean,"%s+$","")
clean=string.gsub(clean,"\\","/")
clean=string.gsub(clean,"%.lua$","")
clean=string.gsub(clean,"^%./","")
clean=string.gsub(clean,"^/+","")
clean=string.gsub(clean,"/+","/")
if clean==""then
return nil,nil
end
local dotForm=string.gsub(clean,"/",".")
dotForm=string.gsub(dotForm,"%.+",".")
local slashForm=string.gsub(dotForm,"%.","/")
return dotForm,slashForm
end
local function _getNestedGlobal(dotName)
local cur=_G
for seg in string.gmatch(dotName,"[^%.]+")do
if type(cur)~="table"then
return nil
end
cur=rawget(cur,seg)
if cur==nil then
return nil
end
end
return cur
end
local function _populateNestedGlobal(dotName,modTbl)
local segments={}
for seg in string.gmatch(dotName,"[^%.]+")do
segments[#segments+1]=seg
end
if#segments==0 then
return
end
local cur=_G
for i=1,#segments-1 do
local seg=segments[i]
local nextTbl=rawget(cur,seg)
if type(nextTbl)~="table"then
nextTbl={}
rawset(cur,seg,nextTbl)
end
cur=nextTbl
end
rawset(cur,segments[#segments],modTbl)
end
local function _applyPackageSeeall(modTbl)
if type(package)=="table"and type(package.seeall)=="function"then
package.seeall(modTbl)
return
end
local mt=getmetatable(modTbl)
local prevIndex=mt and mt.__index or nil
if prevIndex==nil or prevIndex==_G then
local nextMt=mt or{}
nextMt.__index=_G
setmetatable(modTbl,nextMt)
elseif type(prevIndex)=="function"then
local nextMt=mt or{}
nextMt.__index=function(tt,k)
local v=prevIndex(tt,k)
if v~=nil then
return v
end
return _G[k]
end
setmetatable(modTbl,nextMt)
elseif type(prevIndex)=="table"then
local nextMt=mt or{}
nextMt.__index=function(_,k)
local v=prevIndex[k]
if v~=nil then
return v
end
return _G[k]
end
setmetatable(modTbl,nextMt)
end
end
local function _attachConstFallback(tmConst,mainConst)
if type(tmConst)~="table"or type(mainConst)~="table"or tmConst==mainConst then
return
end
if TMContext._constFallbacks[tmConst]~=nil then
return
end
local mt=getmetatable(tmConst)
if mt==nil then
TMContext._constFallbacks[tmConst]={hadMt=false}
setmetatable(tmConst,{__index=mainConst})
return
end
local origIndex=mt.__index
TMContext._constFallbacks[tmConst]={
hadMt=true,
mt=mt,
origIndex=origIndex,
}
if type(origIndex)=="function"then
mt.__index=function(t,k)
local v=origIndex(t,k)
if v~=nil then
return v
end
return mainConst[k]
end
elseif type(origIndex)=="table"then
mt.__index=function(_,k)
local v=origIndex[k]
if v~=nil then
return v
end
return mainConst[k]
end
else
mt.__index=mainConst
end
setmetatable(tmConst,mt)
end
local function _detachAllConstFallbacks()
for tmConst,info in pairs(TMContext._constFallbacks)do
if type(tmConst)=="table"and type(info)=="table"then
if info.hadMt and type(info.mt)=="table"then
info.mt.__index=info.origIndex
setmetatable(tmConst,info.mt)
else
setmetatable(tmConst,nil)
end
end
end
TMContext._constFallbacks={}
end
function TMContext.isActive()
local gTbl=rawget(_G,"g")
return(type(gTbl)=="table"and gTbl.isTM==true)or rawget(_G,"IS_IN_TM")==true
end
function TMContext.get(serviceName)
if type(serviceName)~="string"or serviceName==""then
return nil
end
local gTbl=rawget(_G,"g")
if type(gTbl)~="table"then
return nil
end
if TMContext.isActive()then
local tmVal=gTbl[serviceName.."_TM"]
if tmVal~=nil then
return tmVal
end
return gTbl[serviceName]
end
if TMContext._savedKeys[serviceName]then
return TMContext._savedMainGlobals[serviceName]
end
return gTbl[serviceName]
end
function TMContext.getMain(serviceName)
if type(serviceName)~="string"or serviceName==""then
return nil
end
if TMContext._savedKeys[serviceName]then
return TMContext._savedMainGlobals[serviceName]
end
local gTbl=rawget(_G,"g")
if type(gTbl)~="table"then
return nil
end
return gTbl[serviceName]
end
function TMContext.registerService(serviceName)
if type(serviceName)=="string"and serviceName~=""and not TMContext._serviceSet[serviceName]then
TMContext._serviceSet[serviceName]=true
TMContext.SERVICES[#TMContext.SERVICES+1]=serviceName
end
end
function TMContext.enter()
local gTbl=rawget(_G,"g")
if type(gTbl)~="table"then
gTbl={}
rawset(_G,"g",gTbl)
end
gTbl.isTM=true
rawset(_G,"IS_IN_TM",true)
gTbl.tmContext=TMContext
for i=1,#TMContext.SERVICES do
local key=TMContext.SERVICES[i]
local tmVal=gTbl[key.."_TM"]
if tmVal~=nil then
if not TMContext._savedKeys[key]then
TMContext._savedKeys[key]=true
TMContext._savedMainGlobals[key]=gTbl[key]
end
local mainVal=TMContext._savedMainGlobals[key]
if key=="mainData"and type(tmVal)=="table"and type(mainVal)=="table"then
if rawget(tmVal,"timeMachineData")==nil and mainVal.timeMachineData~=nil then
rawset(tmVal,"timeMachineData",mainVal.timeMachineData)
TMContext._bridgedMainDataFields.timeMachineData=tmVal
end
end
if CONST_SERVICES[key]then
_attachConstFallback(tmVal,mainVal)
end
gTbl[key]=tmVal
end
end
return true
end
function TMContext.exit()
_detachAllConstFallbacks()
for field,tmVal in pairs(TMContext._bridgedMainDataFields)do
if type(tmVal)=="table"then
rawset(tmVal,field,nil)
end
end
TMContext._bridgedMainDataFields={}
local gTbl=rawget(_G,"g")
if type(gTbl)=="table"then
for key in pairs(TMContext._savedKeys)do
gTbl[key]=TMContext._savedMainGlobals[key]
end
gTbl.isTM=false
end
TMContext._savedMainGlobals={}
TMContext._savedKeys={}
rawset(_G,"IS_IN_TM",false)
return true
end
local function _requireModuleFlexible(dotName,slashName)
local ok,mod=pcall(require,dotName)
if ok and mod~=nil then
return mod
end
if slashName~=dotName then
local okSlash,modSlash=pcall(require,slashName)
if okSlash and modSlash~=nil then
return modSlash
end
end
error(tostring(mod),2)
end
TMContext._fnDumpCache=TMContext._fnDumpCache or setmetatable({},{__mode="k"})
TMContext.gProxy=TMContext.gProxy or setmetatable({},{
__index=function(_,k)
local gTbl=rawget(_G,"g")
if type(gTbl)~="table"then return nil end
if TMContext._serviceSet[k]then
local tmVal=gTbl[k.."_TM"]
if tmVal~=nil then return tmVal end
end
return gTbl[k]
end,
__newindex=function(_,k,v)
local gTbl=rawget(_G,"g")
if type(gTbl)=="table"then gTbl[k]=v end
end,
})
local function _cloneZeroUpvalueFn(fn,env)
if type(fn)~="function"or not(debug and debug.getinfo and string.dump)then
return nil
end
local info=debug.getinfo(fn,"u")
if not info or info.nups~=0 then
return nil
end
local bc=TMContext._fnDumpCache[fn]
if not bc then
local ok,dumped=pcall(string.dump,fn)
if not ok or type(dumped)~="string"then return nil end
bc=dumped
TMContext._fnDumpCache[fn]=bc
end
local loader=loadstring or load
local cloned=loader(bc)
if cloned and type(setfenv)=="function"then
setfenv(cloned,env)
end
return cloned
end
local function _allOwnFunctionsZeroUpval(baseMod)
if not(debug and debug.getinfo)then return false end
local sup=rawget(baseMod,"super")
for k,v in pairs(baseMod)do
if type(v)=="function"and(sup==nil or sup[k]~=v)then
local info=debug.getinfo(v,"u")
if not info or info.nups~=0 then
return false
end
end
end
return true
end
local function _mainDotToTmDot(name)
if type(name)~="string"then return nil end
if string.sub(name,1,13)=="game.modules."then return"game.game_TM.modules_TM."..string.sub(name,14)end
if string.sub(name,1,12)=="game.struct."then return"game.game_TM.struct_TM."..string.sub(name,13)end
if string.sub(name,1,14)=="game.gamedata."then return"game.game_TM.gamedata_TM."..string.sub(name,15)end
if string.sub(name,1,14)=="game.dbReader."then return"game.game_TM.dbReader_TM."..string.sub(name,15)end
if string.sub(name,1,3)=="ui."then return"game.game_TM.ui_TM."..string.sub(name,4)end
return nil
end
local function _hasTmModule(tmDot)
if not tmDot then return false end
local tmSlash=string.gsub(tmDot,"%.","/")
if TMContext._aliasRegistry[tmDot]or TMContext._aliasRegistry[tmSlash]or package.preload[tmDot]or package.preload[tmSlash]or package.loaded[tmDot]or package.loaded[tmSlash]then return true end
local P=rawget(_G,"__KESTREL_PACKS_CACHE__")
if type(P)=="table"and P._ciLoaders and P._ciLoaders[string.lower(tmSlash)]then return true end
return false
end
function TMContext._remapMainValueToTM(k,v)
if k=="itemFactory"then
local gTbl=rawget(_G,"g")
if type(gTbl)=="table"and gTbl.itemFactory_TM then return gTbl.itemFactory_TM end
end
if type(v)~="table"then return v end
if rawget(v,"_M")==v and type(rawget(v,"_NAME"))=="string"then
local tmDot=_mainDotToTmDot(string.gsub(rawget(v,"_NAME"),"/","."))
if _hasTmModule(tmDot)then
local ok,tmMod=pcall(require,tmDot)
if ok and type(tmMod)=="table"then return tmMod end
end
return v
end
local mt=getmetatable(v)
local cls=(type(mt)=="table"and type(mt.__index)=="table"and mt.__index)or rawget(v,"class")
if type(cls)=="table"and type(rawget(cls,"_NAME"))=="string"then
local tmDot=_mainDotToTmDot(string.gsub(rawget(cls,"_NAME"),"/","."))
if _hasTmModule(tmDot)then
local ok,tmCls=pcall(require,tmDot)
if ok and type(tmCls)=="table"and type(tmCls.ins)=="function"then
local okIns,tmIns=pcall(tmCls.ins,tmCls)
if okIns and tmIns~=nil then return tmIns end
end
end
end
return v
end
local function _registerSingleAlias(tmSpec,specOrBase)
local tmDot,tmSlash=_normalizeSpec(tmSpec)
local extSpec=type(specOrBase)=="table"and specOrBase or nil
local baseSpec=extSpec and(extSpec.base_file or extSpec.base or extSpec[1])or specOrBase
local baseDot,baseSlash=_normalizeSpec(baseSpec)
if not tmDot or not baseDot or tmDot==baseDot then
return false
end
TMContext._aliasRegistry[tmDot]=baseDot
TMContext._aliasRegistry[tmSlash]=baseSlash
if package.loaded[tmDot]==nil and package.loaded[tmSlash]==nil then
TMContext._aliasModuleCache[tmDot]=nil
end
local function aliasLoader(requestedName)
local cached=TMContext._aliasModuleCache[tmDot]
if cached~=nil and(package.loaded[baseDot]~=nil or package.loaded[baseSlash]~=nil)then
package.loaded[tmDot]=cached
package.loaded[tmSlash]=cached
_populateNestedGlobal(tmDot,cached)
rawset(_G,tmSlash,cached)
return cached
end
local existing=_getNestedGlobal(tmDot)
local modTbl=(type(existing)=="table"and existing)or{}
local pkgPrefix=string.match(tmDot,"^(.*%.)")or""
modTbl._M=modTbl
modTbl._NAME=tmDot
modTbl._PACKAGE=pkgPrefix
TMContext._aliasModuleCache[tmDot]=modTbl
package.loaded[tmDot]=modTbl
package.loaded[tmSlash]=modTbl
if type(requestedName)=="string"and requestedName~=""then
package.loaded[requestedName]=modTbl
end
_populateNestedGlobal(tmDot,modTbl)
rawset(_G,tmSlash,modTbl)
local gTbl=rawget(_G,"g")
if type(gTbl)=="table"and type(gTbl.__loaded)=="table"then
if gTbl.__loaded[tmSlash]==nil then gTbl.__loaded[tmSlash]=0 end
if gTbl.__loaded[tmDot]==nil then gTbl.__loaded[tmDot]=0 end
end
local baseMod=_requireModuleFlexible(baseDot,baseSlash)
if type(baseMod)=="table"then
package.loaded[baseDot]=package.loaded[baseDot]or baseMod
package.loaded[baseSlash]=package.loaded[baseSlash]or baseMod
local baseSup=rawget(baseMod,"super")
local canRebindFenv=(extSpec~=nil)or _allOwnFunctionsZeroUpval(baseMod)
if canRebindFenv then
local seeallFn=rawget(_G,"seeall")
local parentSpec=extSpec and extSpec.p or nil
if type(parentSpec)=="string"and parentSpec~=""then
if type(seeallFn)=="function"then
seeallFn(parentSpec)(modTbl)
else
_requireModuleFlexible(_normalizeSpec(parentSpec)):extend_table(tmDot,modTbl)
end
elseif type(baseSup)=="table"and type(baseSup.extend_table)=="function"then
baseSup:extend_table(tmDot,modTbl)
end
if not extSpec or extSpec.s==nil then
if type(baseSup)=="table"then
for k in pairs(baseSup)do
if k~="_M"and k~="_NAME"and k~="_PACKAGE"and k~="super"and k~="_ins"and rawget(baseMod,k)==nil then
modTbl[k]=nil
end
end
end
for k,v in pairs(baseMod)do
if type(v)~="function"and k~="_M"and k~="_NAME"and k~="_PACKAGE"and k~="super"and k~="_ins"then
if baseSup==nil or baseSup[k]~=v then
modTbl[k]=TMContext._remapMainValueToTM(k,v)
end
end
end
else
local stmts=extSpec.s
for i=1,#stmts,3 do
local var,kind,val=stmts[i],stmts[i+1],stmts[i+2]
if kind==0 then
modTbl[var]=nil
elseif kind==1 then
modTbl[var]=require(val)
elseif kind==2 then
modTbl[var]=require(val):ins()
elseif kind==3 then
modTbl[var]={}
else
modTbl[var]=val
end
end
end
local fnEnv=modTbl
if not extSpec or extSpec.gp~=false then
fnEnv=setmetatable({g=TMContext.gProxy},{__index=modTbl,__newindex=modTbl})
end
for k,v in pairs(baseMod)do
if type(v)=="function"and(baseSup==nil or baseSup[k]~=v)then
modTbl[k]=_cloneZeroUpvalueFn(v,fnEnv)or v
end
end
else
local seeallFn=rawget(_G,"seeall")
if type(seeallFn)=="function"and type(baseMod.extend_table)=="function"then
seeallFn(baseDot)(modTbl)
elseif type(baseMod.extend_table)=="function"then
baseMod:extend_table(tmDot,modTbl)
else
for k,v in pairs(baseMod)do
if k~="_M"and k~="_NAME"and k~="_PACKAGE"then
modTbl[k]=v
end
end
modTbl.super=baseMod
end
if type(rawget(baseMod,"ins"))=="function"and type(modTbl.new)=="function"then
modTbl._ins=nil
modTbl.ins=function(self)
local cls=(type(self)=="table"and self)or modTbl
if rawget(cls,"_ins")==nil then
rawset(cls,"_ins",cls:new())
end
return rawget(cls,"_ins")
end
end
end
modTbl._M=modTbl
modTbl._NAME=tmDot
modTbl._PACKAGE=pkgPrefix
end
_applyPackageSeeall(modTbl)
return modTbl
end
package.preload[tmDot]=aliasLoader
package.preload[tmSlash]=aliasLoader
return true
end
function TMContext.registerAliasMap(aliasTable)
if type(aliasTable)~="table"then
return 0
end
local source=aliasTable
if type(aliasTable.aliases)=="table"then
source=aliasTable.aliases
elseif type(aliasTable.entries)=="table"then
source=aliasTable.entries
elseif type(aliasTable.map)=="table"then
source=aliasTable.map
end
local count=0
for k,v in pairs(source)do
if type(k)=="string"and type(v)=="string"then
if _registerSingleAlias(k,v)then
count=count+1
end
elseif type(k)=="string"and type(v)=="table"then
if _registerSingleAlias(k,v)then
count=count+1
end
elseif type(k)=="number"and type(v)=="table"then
local tmTarget=v.tm_file or v.tm or v[1]
local baseTarget=v.base_file or v.base or v[2]
if type(tmTarget)=="string"and type(baseTarget)=="string"
and _registerSingleAlias(tmTarget,baseTarget)then
count=count+1
end
end
end
return count
end
function TMContext.installAllAliases()
local total=0
for i=1,#TMContext.DEFAULT_ALIAS_MODULES do
local modSpec=TMContext.DEFAULT_ALIAS_MODULES[i]
local dotSpec,slashSpec=_normalizeSpec(modSpec)
local ok,tbl=pcall(require,dotSpec)
if not ok or type(tbl)~="table"then
ok,tbl=pcall(require,slashSpec)
end
if ok and type(tbl)=="table"then
total=total+TMContext.registerAliasMap(tbl)
end
end
return total
end
local function _deepCopyValue(val,seen)
if type(val)~="table"then
return val
end
seen=seen or{}
if seen[val]then
return seen[val]
end
local out={}
seen[val]=out
for k,v in pairs(val)do
out[_deepCopyValue(k,seen)]=_deepCopyValue(v,seen)
end
return out
end
function TMContext.extractConstEntries(modTbl)
local entries={}
if type(modTbl)~="table"then
return entries
end
local skip={_M=true,_NAME=true,_PACKAGE=true,lang=true,super=true,__type=true}
local mt=getmetatable(modTbl)
if type(mt)=="table"then
local store=rawget(mt,"__const_store")
if type(store)~="table"and type(rawget(mt,"__index"))=="table"and rawget(mt,"__index")~=_G then
store=rawget(mt,"__index")
end
if type(store)~="table"and type(rawget(mt,"__newindex"))=="function"and debug and type(debug.getupvalue)=="function"then
for i=1,6 do
local uname,uval=debug.getupvalue(rawget(mt,"__newindex"),i)
if not uname then break end
if uname=="_t"and type(uval)=="table"then
store=uval
break
end
end
end
if type(store)=="table"then
for k,v in pairs(store)do
if not skip[k]then
entries[k]=_deepCopyValue(v)
end
end
end
end
for k,v in pairs(modTbl)do
if not skip[k]then
entries[k]=_deepCopyValue(v)
end
end
return entries
end
function TMContext.deriveConst(targetMod,baseModulePath,opts)
opts=opts or{}
local baseMod=require(baseModulePath)
local merged=TMContext.extractConstEntries(baseMod)
if type(opts.deleted)=="table"then
for k,v in pairs(opts.deleted)do
if type(k)=="number"and type(v)=="string"then
merged[v]=nil
elseif v then
merged[k]=nil
end
end
end
if type(opts.transform)=="function"then
for k,v in pairs(merged)do
merged[k]=opts.transform(k,v)
end
end
if type(opts.overrides)=="table"then
for k,v in pairs(opts.overrides)do
merged[k]=_deepCopyValue(v)
end
end
local mt=getmetatable(targetMod)
local constStore=type(mt)=="table"and rawget(mt,"__const_store")or nil
if type(constStore)~="table"and type(mt)=="table"and type(rawget(mt,"__newindex"))=="function"and debug and type(debug.getupvalue)=="function"then
for i=1,6 do
local uname,uval=debug.getupvalue(rawget(mt,"__newindex"),i)
if not uname then break end
if uname=="_t"and type(uval)=="table"then
constStore=uval
break
end
end
end
for k,v in pairs(merged)do
if type(constStore)=="table"then
constStore[k]=v
else
targetMod[k]=v
end
end
return targetMod
end
_populateNestedGlobal("core.TMContext",TMContext)
rawset(_G,"TMContext",TMContext)
package.loaded["core.TMContext"]=TMContext
package.loaded["core/TMContext"]=TMContext
return TMContext
