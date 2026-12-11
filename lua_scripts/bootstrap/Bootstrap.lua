local Bootstrap={}
local HEADER_ENCRYPTED_FE=string.char(0xFE,0xFE,0xFE,0xFE)
local HEADER_LUAJIT_BC=string.char(0x1B,0x4C,0x4A)
local HEADER_PUC_LUA_BC=string.char(0x1B,0x4C,0x75,0x61)
local UTF8_BOM=string.char(0xEF,0xBB,0xBF)
local inTraceback=false
local requireInstalled=false
local activeMode="client"
local seeallWrapped=setmetatable({},{__mode="k"})
local BOOTSTRAP_SELF_DIR=(function()
local info=debug and debug.getinfo and debug.getinfo(1,"S")
local src=info and info.source or""
if string.sub(src,1,1)=="@"then
local norm=string.gsub(string.sub(src,2),"\\","/")
return string.match(norm,"^(.*)/[^/]+$")
end
return nil
end)()
local function loadBootstrapSibling(stem)
local dotKey="bootstrap."..stem
local slashKey="bootstrap/"..stem
if type(package.loaded[dotKey])=="table"then return package.loaded[dotKey]end
if type(package.loaded[slashKey])=="table"then return package.loaded[slashKey]end
local rawReq=rawget(_G,"ori_require")or require
for _,cand in ipairs({dotKey,slashKey,"scripts/bootstrap/"..stem,"./scripts/bootstrap/"..stem})do
local ok,mod=pcall(rawReq,cand)
if ok and type(mod)=="table"then
package.loaded[dotKey]=mod
package.loaded[slashKey]=mod
return mod
end
end
if BOOTSTRAP_SELF_DIR then
local chunk=loadfile(BOOTSTRAP_SELF_DIR.."/"..stem..".lua")
if chunk then
local mod=chunk()
package.loaded[dotKey]=mod
package.loaded[slashKey]=mod
return mod
end
end
return nil
end
function Bootstrap.installLuaShims()
local cvt=loadBootstrapSibling("CocosValueTypes")
if cvt and cvt.installStdCompat then
cvt.installStdCompat()
else
string.gfind=string.gfind or string.gmatch
math.mod=math.mod or math.fmod
unpack=unpack or table.unpack
loadstring=loadstring or load
end
end
function Bootstrap.normalizePath(path,foldCase)
if type(path)~="string"or path==""then return""end
local p=string.gsub(string.gsub(path,"\\","/"),"/+","/")
if#p>1 and not string.match(p,"^%a:/$")then
p=string.gsub(p,"/+$","")
end
return foldCase and string.lower(p)or p
end
function Bootstrap.joinPath(base,rel)
local b=Bootstrap.normalizePath(base,false)
local r=string.gsub(string.gsub(Bootstrap.normalizePath(rel,false),"^%./",""),"^/+","")
if b==""then return r end
if r==""then return b end
return(string.sub(b,-1)=="/")and(b..r)or(b.."/"..r)
end
function Bootstrap.ensureTrailingSlash(path)
if type(path)~="string"or path==""then return""end
local p=string.gsub(string.gsub(path,"\\","/"),"/+","/")
return(string.sub(p,-1)=="/")and p or(p.."/")
end
function Bootstrap.prependPackagePath(dir)
if type(dir)~="string"or dir==""then return end
local p1,p2=dir.."/?.lua",dir.."/?/init.lua"
if not string.find(";"..package.path..";",";"..p1 ..";",1,true)then
package.path=p1 ..";"..p2 ..";"..package.path
end
end
function Bootstrap.resolveServerPaths(callerSource)
local envScripts=os and os.getenv and os.getenv("KESTREL_SCRIPTS_DIR")
local scriptDir=nil
if type(callerSource)=="string"and callerSource~=""then
local src=(string.sub(callerSource,1,1)=="@")and string.sub(callerSource,2)or callerSource
src=string.gsub(src,"\\","/")
scriptDir=string.match(src,"^(.*)/[^/]+$")
end
if(not scriptDir or scriptDir=="")and envScripts and envScripts~=""then
scriptDir=Bootstrap.normalizePath(envScripts,false)
end
if not scriptDir or scriptDir==""then
local probe=io.open("./config/FunctionConfig.lua","rb")
if probe then
probe:close()
scriptDir="."
else
scriptDir="./scripts"
end
end
local repoRoot
if scriptDir=="."then
repoRoot=".."
elseif scriptDir=="./scripts"or scriptDir=="scripts"then
repoRoot="."
else
repoRoot=string.match(scriptDir,"^(.*)/scripts$")or(scriptDir.."/..")
end
return scriptDir,repoRoot
end
function Bootstrap.safeLog(level,fmt,...)
local okFmt,message=pcall(string.format,tostring(fmt),...)
if not okFmt then message=tostring(fmt)end
if type(Logger)=="table"then
if level=="fatal"and type(Logger.showFatal)=="function"then
if pcall(Logger.showFatal,fmt,...)then return end
elseif(level=="error"or level=="fatal")and type(Logger.showError)=="function"then
if pcall(Logger.showError,message,"error")then return end
elseif level=="warn"and type(Logger.showWarning)=="function"then
if pcall(Logger.showWarning,message)then return end
end
end
local prefix=string.format("[Bootstrap][%s] ",string.upper(tostring(level or"info")))
if activeMode=="server"and type(log)=="function"then
pcall(log,(level=="fatal"or level=="error")and 5 or 2,prefix..message)
else
print(prefix..message)
end
end
function Bootstrap.splitBy(s,pattern)
local ret={}
if type(s)~="string"then return ret end
for token in string.gmatch(s,pattern)do ret[#ret+1]=token end
return ret
end
function Bootstrap.compareVersion(ver1,ver2)
if type(ver1)~="string"or type(ver2)~="string"then
Bootstrap.safeLog("fatal","version1:%s, version2:%s invalid version string",tostring(ver1),tostring(ver2))
return nil
end
local v1=Bootstrap.splitBy(ver1,"[^%.]+")
local v2=Bootstrap.splitBy(ver2,"[^%.]+")
if#v1==0 or#v2==0 or#v1~=#v2 then
Bootstrap.safeLog("fatal","version1:%s, version2:%s not same type",ver1,ver2)
return nil
end
for i=1,#v1 do
local n1,n2=tonumber(v1[i]),tonumber(v2[i])
if n1==nil or n2==nil then
Bootstrap.safeLog("fatal","version1:%s, version2:%s non-numeric segment at index %d",ver1,ver2,i)
return nil
end
if n1>n2 then return 1 elseif n1<n2 then return-1 end
end
return 0
end
local _BDC={checkFilterData=function(_,b)if type(b)~="table"and type(b)~="userdata"then return false end if type(b.getOpenSwitchEnums)=="function"then local ok,sw=pcall(b.getOpenSwitchEnums,b)if not ok then return false end if type(sw)=="table"and next(sw)~=nil then local osd=g and g.mainData and g.mainData.openSwitchData if not osd then return false end for _,v in pairs(sw)do local ok2,r=pcall(osd.isAlreadyOpen,osd,v)if not ok2 or r==false then return false end end end end if type(b.isFunctionOpen)=="function"then local ok,r=pcall(b.isFunctionOpen,b)if not ok or r~=true then return false end end return true end,filterData=function(a,b)local c={}if type(b)=="table"then for _,e in pairs(b)do if a:checkFilterData(e)then c[#c+1]=e end end end return c end,checkDataAvialable=function(a,cb,list)local d,rem=a:filterData(list),0 local function done()if type(cb)=="function"then local f=cb;cb=nil;f()end end for _,f in pairs(d)do if f.isok~=true then rem=rem+1;f:initdata(function()rem=rem-1;if rem==0 then done()end end)end end if rem==0 then done()end end}
function Bootstrap.initGlobals(opts)
opts=opts or{}
local mode=(opts.mode=="server")and"server"or"client"
activeMode=mode
g_protect=g_protect or{}
IS_SERVER=(mode=="server")
if mode=="server"and opts.dedicatedServer~=false then
IS_DEDICATED_SERVER=true
IS_CLIENTTEST=rawget(_G,"IS_CLIENTTEST")or false
end
if type(lang)~="function"then
lang=function(name)return name end
end
local defaultEntry=(mode=="server")and"scripts/main_server"or"scripts/main"
local entryKey=opts.entry or defaultEntry
if opts.preserveG and type(g)=="table"then
g.__loaded=g.__loaded or{}
else
g={__loaded={}}
end
if mode=="client"then
local lba=loadBootstrapSibling("LazyBootAccelerator")
if lba and type(lba.installOnG)=="function"then
lba.installOnG(g)
end
end
g.__loaded[entryKey]=0
if mode=="server"then
g.__loaded["main_server"]=0
end
g.bindableDataChecker=g.bindableDataChecker or _BDC
g.bootMode=mode
g.bootStage="Stage 0: Runtime Shim & Paths"
end
function Bootstrap.normalizeModuleName(name)
local clean=tostring(name or"")
clean=string.gsub(clean,"\\","/")
while string.find(clean,"^%./")do clean=string.gsub(clean,"^%./","")end
clean=string.gsub(clean,"%.lua$","")
clean=string.gsub(clean,"%.","/")
clean=string.gsub(clean,"/+","/")
clean=string.gsub(clean,"^/+","")
return clean
end
function Bootstrap.installPackageSeeall()
package.seeall=function(moduleTable)
if type(moduleTable)~="table"or seeallWrapped[moduleTable]then return end
local mt=getmetatable(moduleTable)
local prevIndex=mt and mt.__index or nil
local nextMt={}
if type(mt)=="table"then
for k,v in pairs(mt)do nextMt[k]=v end
end
if prevIndex==nil or prevIndex==_G or prevIndex==moduleTable then
nextMt.__index=_G
else
local prevType=(type(tolua)=="table"and type(tolua.type)=="function")
and tolua.type(prevIndex)or type(prevIndex)
if prevType=="function"or type(prevIndex)=="function"then
nextMt.__index=function(tt,k)
local v=prevIndex(tt,k)
if v~=nil then return v end
return _G[k]
end
else
nextMt.__index=function(_,k)
local v=prevIndex[k]
if v~=nil then return v end
return _G[k]
end
end
end
seeallWrapped[moduleTable]=true
setmetatable(moduleTable,nextMt)
end
end
function Bootstrap.unmarkSeeall(moduleTable)
if type(moduleTable)=="table"then
seeallWrapped[moduleTable]=nil
end
end
local SERVER_NATIVE_MODULES={
bit=true,ffi=true,jit=true,string=true,table=true,
math=true,io=true,os=true,debug=true,coroutine=true,
package=true,cjson=true,amf3=true,zlib=true,lfs=true,
}
function Bootstrap.installRequire(opts)
opts=opts or{}
local mode=(opts.mode=="server")and"server"or activeMode
local serverPrefix=opts.serverPrefix or"./scripts/"
ori_require=rawget(_G,"ori_require")or require
if requireInstalled and activeMode==mode then return end
local rawRequire=ori_require
require=function(name)
local rawName=tostring(name or"")
if mode=="server"then
if SERVER_NATIVE_MODULES[rawName]or package.preload[rawName]~=nil or package.loaded[rawName]~=nil then
return rawRequire(rawName)
end
local norm=string.gsub(rawName,"\\","/")
norm=string.gsub(norm,"^%./+","")
norm=string.gsub(norm,"^scripts/","")
norm=string.gsub(norm,"%.","/")
norm=string.gsub(norm,"^/+","")
norm=string.gsub(norm,"^scripts/","")
if type(g)=="table"then
g.__loaded=g.__loaded or{}
if g.__loaded[norm]==nil then g.__loaded[norm]=0 end
end
local hadNorm=(package.loaded[norm]~=nil)
local ok,res=pcall(rawRequire,norm)
if ok then
if package.loaded[rawName]==nil and package.loaded[norm]~=nil then
package.loaded[rawName]=package.loaded[norm]
end
return res
end
if not hadNorm then package.loaded[norm]=nil end
local prefixed=serverPrefix..norm
local hadPrefixed=(package.loaded[prefixed]~=nil)
local okPref,resPref=pcall(rawRequire,prefixed)
if okPref then return resPref end
if not hadPrefixed then package.loaded[prefixed]=nil end
error(res,2)
end
local normalized=Bootstrap.normalizeModuleName(rawName)
if type(g)=="table"then
g.__loaded=g.__loaded or{}
if g.__loaded[normalized]==nil then g.__loaded[normalized]=0 end
end
if rawName~=normalized and(package.loaded[rawName]~=nil or package.preload[rawName]~=nil)then
return rawRequire(rawName)
end
local res=rawRequire(normalized)
if rawName~=normalized and package.loaded[rawName]==nil and package.loaded[normalized]~=nil then
package.loaded[rawName]=package.loaded[normalized]
end
return res
end
requireInstalled=true
end
function Bootstrap.formatTraceback(msg,level)
local stageTag=(type(g)=="table"and g.bootStage)and(" ["..tostring(g.bootStage).."]")or""
local header=string.format("LUA ERROR%s: %s",stageTag,tostring(msg))
return header.."\n"..tostring(debug.traceback("",level or 3))
end
function Bootstrap.installTraceback(opts)
opts=opts or{}
local mode=(opts.mode=="server")and"server"or activeMode
local showAlert=(opts.showAlert~=false)
__G__TRACKBACK__=function(msg)
if inTraceback then return tostring(msg)end
inTraceback=true
local formatted=(mode=="server"and opts.rawServerFormat)
and(tostring(msg).."\n"..tostring(debug.traceback("",2)))
or Bootstrap.formatTraceback(msg,3)
if mode=="server"then
if type(log)=="function"then pcall(log,5,formatted)else print(formatted)end
inTraceback=false
return formatted
end
print("----------------------------------------")
print(formatted)
if type(Logger)=="table"and type(Logger.showError)=="function"then
pcall(Logger.showError,tostring(msg),"error")
end
if showAlert then
if type(CCMessageBox)=="function"then
pcall(CCMessageBox,formatted,"错误")
elseif type(ax)=="table"and type(ax.MessageBox)=="function"then
pcall(ax.MessageBox,formatted,"错误")
end
end
print("----------------------------------------")
inTraceback=false
return formatted
end
__G__TRACEBACK__=__G__TRACKBACK__
end
local function applyBaselineAxmolAliases()
local engineNs=(type(ax)=="table"and ax)or(type(cc)=="table"and cc)or nil
local cvt=loadBootstrapSibling("CocosValueTypes")
if cvt and cvt.installConstants then
cvt.installConstants(engineNs)
end
if not engineNs then return end
if CCFileUtils==nil and engineNs.FileUtils~=nil then
CCFileUtils=engineNs.FileUtils
if type(CCFileUtils)=="table"and CCFileUtils.sharedFileUtils==nil and CCFileUtils.getInstance~=nil then
CCFileUtils.sharedFileUtils=function(self)return self:getInstance()end
end
end
if CCApplication==nil and engineNs.Application~=nil then
CCApplication=engineNs.Application
if type(CCApplication)=="table"and CCApplication.sharedApplication==nil and CCApplication.getInstance~=nil then
CCApplication.sharedApplication=function(self)return self:getInstance()end
end
end
if CCDirector==nil and engineNs.Director~=nil then
CCDirector=engineNs.Director
if type(CCDirector)=="table"and CCDirector.sharedDirector==nil and CCDirector.getInstance~=nil then
CCDirector.sharedDirector=function(self)return self:getInstance()end
end
end
if CCMessageBox==nil and type(engineNs.MessageBox)=="function"then
CCMessageBox=engineNs.MessageBox
end
end
function Bootstrap.preloadCompatAxmolRuntime()
if activeMode=="server"then return nil end
if package.loaded["compat_axmol_runtime"]~=nil then
applyBaselineAxmolAliases()
return package.loaded["compat_axmol_runtime"]
end
local rawRequire=ori_require or require
if package.preload["compat_axmol_runtime"]==nil then
package.preload["compat_axmol_runtime"]=function()
for _,cand in ipairs({"scripts/compat_axmol_runtime","bootstrap/compat_axmol_runtime"})do
local ok,mod=pcall(rawRequire,cand)
if ok and mod~=nil then
applyBaselineAxmolAliases()
return mod
end
end
local selfLoader=package.preload["compat_axmol_runtime"]
package.preload["compat_axmol_runtime"]=nil
local okDirect,modDirect=pcall(rawRequire,"compat_axmol_runtime")
if okDirect and modDirect~=nil then
applyBaselineAxmolAliases()
return modDirect
end
package.preload["compat_axmol_runtime"]=selfLoader
applyBaselineAxmolAliases()
return{_fallback=true}
end
end
local ok,runtimeMod=pcall(require,"compat_axmol_runtime")
applyBaselineAxmolAliases()
if not ok then
Bootstrap.safeLog("warn","compat_axmol_runtime load warning: %s",tostring(runtimeMod))
return nil
end
return runtimeMod
end
function Bootstrap.isDesktopPlatform()
if activeMode=="server"then return true end
if type(CCApplication)=="table"or type(CCApplication)=="userdata"then
local okApp,app=pcall(function()return CCApplication:sharedApplication()end)
if okApp and app~=nil and type(app.getTargetPlatform)=="function"then
local okPlat,target=pcall(function()return app:getTargetPlatform()end)
if okPlat and target~=nil then
if target==kTargetWindows
or(kTargetLinux~=nil and target==kTargetLinux)
or(kTargetMacOS~=nil and target==kTargetMacOS)
then
return true
end
if(kTargetAndroid~=nil and target==kTargetAndroid)
or(kTargetIphone~=nil and target==kTargetIphone)
or(kTargetIpad~=nil and target==kTargetIpad)
then
return false
end
end
end
end
if type(jit)=="table"and type(jit.os)=="string"then
local osName=jit.os
if osName=="Windows"or osName=="Linux"or osName=="OSX"or osName=="BSD"then
return true
end
end
return false
end
function Bootstrap.resolveBundleRoot(fileUtils)
if not fileUtils then return""end
if type(fileUtils.getDefaultResourceRootPath)=="function"then
local ok,defaultRoot=pcall(function()return fileUtils:getDefaultResourceRootPath()end)
if ok and type(defaultRoot)=="string"and defaultRoot~=""then
return Bootstrap.normalizePath(defaultRoot,false)
end
end
local anchors={
"scripts/version.lua","scripts/initer.lua","scripts/main.lua",
"version.lua","initer.lua","main.lua",
}
for i=1,#anchors do
local anchor=anchors[i]
local ok,full=pcall(function()return fileUtils:fullPathForFilename(anchor)end)
if ok and type(full)=="string"and full~=""and full~=anchor then
local norm=Bootstrap.normalizePath(full,false)
local rootFromScripts=string.match(norm,"^(.*)/scripts/[^/]+$")
if rootFromScripts and rootFromScripts~=""then return rootFromScripts end
local parentDir=string.match(norm,"^(.*)/[^/]+$")
if parentDir and parentDir~=""then return parentDir end
end
end
return""
end
function Bootstrap.resolveBundledDir(fileUtils,relDir,anchorFiles,bundleRoot)
local cleanRel=string.gsub(Bootstrap.normalizePath(relDir,false),"^%./","")
if fileUtils and type(fileUtils.fullPathForFilename)=="function"then
local okDirect,direct=pcall(function()return fileUtils:fullPathForFilename(cleanRel)end)
if okDirect and type(direct)=="string"and direct~=""then
local normDirect=Bootstrap.normalizePath(direct,false)
if normDirect~=cleanRel then return normDirect end
if type(fileUtils.isDirectoryExist)=="function"then
local okDir,exists=pcall(function()return fileUtils:isDirectoryExist(normDirect)end)
if okDir and exists then return normDirect end
end
end
if type(anchorFiles)=="table"then
for i=1,#anchorFiles do
local anchor=anchorFiles[i]
local okAnchor,resolved=pcall(function()return fileUtils:fullPathForFilename(anchor)end)
if okAnchor and type(resolved)=="string"and resolved~=""and resolved~=anchor then
local dirPath=string.match(Bootstrap.normalizePath(resolved,false),"^(.*)/[^/]+$")
if dirPath and dirPath~=""then return dirPath end
end
end
end
end
local root=(type(bundleRoot)=="string"and bundleRoot~="")and bundleRoot or Bootstrap.resolveBundleRoot(fileUtils)
if root~=""then
if cleanRel=="scripts"and string.match(root,"/scripts$")then return root end
local candidate=Bootstrap.joinPath(string.gsub(root,"/scripts$",""),cleanRel)
if fileUtils and type(fileUtils.isDirectoryExist)=="function"then
local okExists,exists=pcall(function()
return fileUtils:isDirectoryExist(candidate)or fileUtils:isDirectoryExist(candidate.."/")
end)
if okExists and exists then return candidate end
end
return candidate
end
if fileUtils and type(fileUtils.getSearchPaths)=="function"and type(fileUtils.isDirectoryExist)=="function"then
local okPaths,paths=pcall(function()return fileUtils:getSearchPaths()end)
if okPaths and type(paths)=="table"then
for i=1,#paths do
local candidate=Bootstrap.joinPath(paths[i],cleanRel)
local okDir,exists=pcall(function()return fileUtils:isDirectoryExist(candidate)end)
if okDir and exists then return candidate end
end
end
end
return cleanRel
end
function Bootstrap.safeRemoveSearchPath(fileUtils,targetPath)
if not fileUtils or type(targetPath)~="string"then return false end
if targetPath==""and type(g)=="table"and type(g.bundleRoot)=="string"and g.bundleRoot~=""then
if type(fileUtils.getSearchPaths)=="function"and type(fileUtils.setSearchPaths)=="function"then
local okGet,current=pcall(function()return fileUtils:getSearchPaths()end)
if okGet and type(current)=="table"then
local filtered={}
for i=1,#current do
if current[i]~=""then filtered[#filtered+1]=current[i]end
end
if pcall(function()fileUtils:setSearchPaths(filtered)end)then return true end
end
end
end
if type(fileUtils.removeSearchPath)=="function"then
return(pcall(function()fileUtils:removeSearchPath(targetPath)end))
end
return false
end
function Bootstrap.safeAddSearchPath(fileUtils,searchPath,seen,allowEmptyRoot)
if not fileUtils or type(searchPath)~="string"then return false end
if searchPath==""and not allowEmptyRoot then return false end
local key=(searchPath=="")and"<EMPTY_ROOT>"or Bootstrap.normalizePath(searchPath,true)
if seen and seen[key]then return false end
if seen then seen[key]=true end
if type(fileUtils.addSearchPath)=="function"then
return(pcall(function()fileUtils:addSearchPath(searchPath)end))
end
return false
end
function Bootstrap.safeLoadLuaTableFile(filePath)
if type(filePath)~="string"or filePath==""then return nil,"invalid_path"end
local file=io.open(filePath,"rb")
if not file then return nil,"not_found"end
local raw=file:read("*a")
file:close()
if type(raw)~="string"or#raw==0 then return nil,"empty_file"end
if#raw>=3 and string.sub(raw,1,3)==UTF8_BOM then raw=string.sub(raw,4)end
if#raw>=4 and string.sub(raw,1,4)==HEADER_ENCRYPTED_FE then
Bootstrap.safeLog("warn","Refusing loadstring on 0xFEFEFEFE encrypted file: %s",filePath)
return nil,"encrypted_0xfefefefe"
end
if#raw>=3 and string.sub(raw,1,3)==HEADER_LUAJIT_BC then
Bootstrap.safeLog("warn","Refusing loadstring on LuaJIT bytecode (\\x1bLJ) file: %s",filePath)
return nil,"luajit_bytecode"
end
if#raw>=4 and string.sub(raw,1,4)==HEADER_PUC_LUA_BC then
Bootstrap.safeLog("warn","Refusing loadstring on Lua bytecode (\\x1bLua) file: %s",filePath)
return nil,"lua_bytecode"
end
local chunkName="@"..filePath
local chunk,compileErr
if type(load)=="function"then
local sandboxEnv={}
local okLoad,fnOrNil,errMsg=pcall(load,raw,chunkName,"t",sandboxEnv)
if okLoad and(fnOrNil~=nil or errMsg~=nil)then chunk,compileErr=fnOrNil,errMsg end
end
if chunk==nil and compileErr==nil then
local loader=loadstring or load
chunk,compileErr=loader(raw,chunkName)
if chunk and type(setfenv)=="function"then setfenv(chunk,{})end
end
if not chunk then
Bootstrap.safeLog("warn","Failed compiling table file %s: %s",filePath,tostring(compileErr))
return nil,tostring(compileErr or"compile_error")
end
local okExec,result=pcall(chunk)
if not okExec then
Bootstrap.safeLog("warn","Failed executing table file %s: %s",filePath,tostring(result))
return nil,tostring(result)
end
if type(result)~="table"then
Bootstrap.safeLog("warn","Expected table from %s, got %s",filePath,type(result))
return nil,"non_table_result"
end
return result,nil
end
function Bootstrap.isProtectedResourceDir(targetDir)
if Bootstrap.isDesktopPlatform()then return true,"desktop_platform"end
if type(g)=="table"and g.isRefresh==false then return true,"hot_refresh_disabled"end
local normTarget=Bootstrap.normalizePath(targetDir,true)
if normTarget==""or normTarget=="."or normTarget==".."or normTarget=="/"
or normTarget=="resources"or normTarget=="./resources"
or string.match(normTarget,"^%a:$")or string.match(normTarget,"^%a:/$")
then
return true,"unsafe_root_or_relative_path"
end
if type(g)=="table"then
for _,cand in ipairs({g.bundleRoot,g.scriptFullPath,g.resFullPath,g.UIFullPath})do
local normProtected=Bootstrap.normalizePath(cand,true)
if normProtected~=""then
if normTarget==normProtected then return true,"matches_bundled_path"end
if string.sub(normProtected,1,#normTarget+1)==(normTarget.."/")then return true,"contains_bundled_path"end
if string.sub(normTarget,1,#normProtected+1)==(normProtected.."/")then return true,"inside_bundled_path"end
end
end
end
return false,"writable_hotupdate_dir"
end
local installRegistryPreloads
function Bootstrap.setupSearchPaths(opts)
opts=opts or{}
if activeMode=="server"then return end
if g.pathsInitialized and not opts.force then return end
local fileUtils=CCFileUtils and CCFileUtils:sharedFileUtils()or nil
if not fileUtils then
error("CCFileUtils:sharedFileUtils() is unavailable; ensure compat_axmol_runtime is loaded")
end
g.writablePath=Bootstrap.ensureTrailingSlash(fileUtils:getWritablePath()or"")
g.resourcePath=Bootstrap.joinPath(g.writablePath,"Resources")
g.scriptPath=Bootstrap.joinPath(g.resourcePath,"scripts")
g.resPath=Bootstrap.joinPath(g.resourcePath,"res")
g.UIPath=Bootstrap.joinPath(g.resPath,"jsonUI")
local kb=rawget(_G,"__KESTREL_BOOTSTRAP__")
local vfsActive=(type(rawget(_G,"__kestrel_vfs_i18n_get"))=="function")
if vfsActive and type(kb)=="table"and type(kb.resources_dir)=="string"and kb.resources_dir~=""then
local normRes=Bootstrap.normalizePath(kb.resources_dir,false)
local rootDir=string.gsub(normRes,"/res$","")
g.bundleRoot=rootDir
g.scriptFullPath=Bootstrap.joinPath(rootDir,"scripts")
g.resFullPath=(string.match(normRes,"/res$")~=nil)and normRes or Bootstrap.joinPath(rootDir,"res")
g.UIFullPath=Bootstrap.joinPath(g.resFullPath,"jsonUI")
else
g.bundleRoot=Bootstrap.resolveBundleRoot(fileUtils)
g.scriptFullPath=Bootstrap.resolveBundledDir(
fileUtils,"scripts",
{"scripts/version.lua","scripts/initer.lua","scripts/main.lua","version.lua"},
g.bundleRoot
)
if g.bundleRoot==""and g.scriptFullPath~=""then
g.bundleRoot=string.gsub(g.scriptFullPath,"/scripts$","")
end
g.resFullPath=Bootstrap.resolveBundledDir(fileUtils,"res",nil,g.bundleRoot)
g.UIFullPath=Bootstrap.resolveBundledDir(fileUtils,"res/jsonUI",nil,g.bundleRoot)
end
local pkgVer=nil
if not vfsActive then
pkgVer=Bootstrap.safeLoadLuaTableFile(Bootstrap.joinPath(g.scriptFullPath,"version.lua"))
end
if not pkgVer then
local okVer,modVer=pcall(require,"scripts/version")
if okVer and type(modVer)=="table"then pkgVer=modVer end
package.loaded["scripts/version"],package.loaded["version"]=nil,nil
if g.__loaded then g.__loaded["scripts/version"],g.__loaded["version"]=nil,nil end
end
g.pkgVer=pkgVer or{package="0.0.0",script="0.0.0",svn=0,csvSvn=0}
Bootstrap.safeRemoveSearchPath(fileUtils,"")
local useHotUpdatePaths=(g.isRefresh==true)and not Bootstrap.isProtectedResourceDir(g.resourcePath)
if useHotUpdatePaths then
local hotVer=Bootstrap.safeLoadLuaTableFile(Bootstrap.joinPath(g.scriptPath,"version.lua"))
if hotVer and type(hotVer.script)=="string"and type(g.pkgVer.script)=="string"then
local cmp=Bootstrap.compareVersion(g.pkgVer.script,hotVer.script)
if cmp~=nil and cmp>=0 then useHotUpdatePaths=false end
end
end
local seen={}
if useHotUpdatePaths then Bootstrap.safeAddSearchPath(fileUtils,g.scriptPath,seen,false)end
Bootstrap.safeAddSearchPath(fileUtils,g.scriptFullPath,seen,false)
if useHotUpdatePaths then Bootstrap.safeAddSearchPath(fileUtils,g.resPath,seen,false)end
Bootstrap.safeAddSearchPath(fileUtils,g.resFullPath,seen,false)
if useHotUpdatePaths then Bootstrap.safeAddSearchPath(fileUtils,g.UIPath,seen,false)end
Bootstrap.safeAddSearchPath(fileUtils,g.UIFullPath,seen,false)
if useHotUpdatePaths then Bootstrap.safeAddSearchPath(fileUtils,g.resourcePath,seen,false)end
if g.bundleRoot~=""then Bootstrap.safeAddSearchPath(fileUtils,g.bundleRoot,seen,false)end
Bootstrap.safeAddSearchPath(fileUtils,"",seen,true)
g.pathsInitialized=true
installRegistryPreloads()
print(string.format("writePath%s",tostring(g.writablePath)))
end
installRegistryPreloads=function()
pcall(function()local bc=require("bootstrap.BootstrapConfig");local pl=package and package.preload;if type(pl)=="table"then local f=function()return require("bootstrap.BootstrapConfig")end;pl["config.BootstrapConfig"]=pl["config.BootstrapConfig"]or f;pl["config/BootstrapConfig"]=pl["config/BootstrapConfig"]or f;pl["BootstrapConfig"]=pl["BootstrapConfig"]or f end;return bc end)
pcall(function()
local ok,pk=pcall(require,"packs.init")
if not ok or type(pk)~="table"then ok,pk=pcall(require,"scripts.packs.init")end
if ok and type(pk)=="table"and type(pk.installAll)=="function"then pk.installAll()end
end)
if activeMode=="client"then
local lba=loadBootstrapSibling("LazyBootAccelerator")
if lba and type(lba.installLazyPreloadHooks)=="function"then
lba.installLazyPreloadHooks()
return
end
end
pcall(function()require("core.TMContext").installAllAliases()end)
pcall(function()require("game.dbReader.DbSchemaRegistry").installPreloads()end)
pcall(function()require("game.gamedata.ShopRegistry").installPreloads()end)
end
function Bootstrap.init(opts)
opts=opts or{}
Bootstrap.installLuaShims()
Bootstrap.initGlobals(opts)
Bootstrap.installPackageSeeall()
Bootstrap.installRequire(opts)
Bootstrap.installTraceback(opts)
installRegistryPreloads()
if activeMode=="client"then
Bootstrap.preloadCompatAxmolRuntime()
local okNr,nr=pcall(loadBootstrapSibling,"NetworkResilience")
if okNr and type(nr)=="table"and type(nr.sweep)=="function"then pcall(nr.sweep)end
if Bootstrap.installRuntimeHooks then pcall(Bootstrap.installRuntimeHooks)end
end
return Bootstrap
end
function Bootstrap.initServerEnvironment(opts)
opts=opts or{}
local scriptRoot,repoRoot=Bootstrap.resolveServerPaths(opts.callerSource)
Bootstrap.prependPackagePath(repoRoot)
Bootstrap.prependPackagePath(scriptRoot)
local HeadlessStubs=loadBootstrapSibling("HeadlessStubs")
if not HeadlessStubs then
error("Bootstrap.initServerEnvironment: unable to load bootstrap/HeadlessStubs.lua")
end
HeadlessStubs.installStdCompat()
HeadlessStubs.installLogger()
Bootstrap.init({
mode="server",
entry="scripts/main_server",
preserveG=true,
dedicatedServer=true,
rawServerFormat=true,
})
g.scriptPath=scriptRoot
g.resourcePath=repoRoot
return HeadlessStubs,scriptRoot,repoRoot
end
function Bootstrap.bootstrapServerRuntime(HeadlessStubs,scriptRoot,repoRoot)
HeadlessStubs.installBitOps(ori_require)
HeadlessStubs.installCocosStubs(repoRoot)
HeadlessStubs.installDataFallbacks(ori_require,require,repoRoot,scriptRoot)
g.config=g.config or{}
g.config.fixSize=g.config.fixSize or{width=1136,height=640}
g.config.designSize=g.config.designSize or{width=1136,height=640}
if g.openTest==nil then g.openTest=true end
g.isDebug=g.isDebug or false
g.isLoadRes=false
g.isEnvironmentSkill=false
g.loginHash=g.loginHash or{}
g.server=g.server or{groupid="server"}
g.pid=g.pid or 0
g.host=g.host or"127.0.0.1"
g.writablePath=g.writablePath or(repoRoot.."/")
g.alertSuspend=g.alertSuspend or{showAlert=function(_,msg)log(3,tostring(msg))end}
require("config.FunctionConfig")
if type(rawget(_G,"clearAllCache"))=="function"and not rawget(_G,"__KESTREL_SERVER_CLEARCACHE_GUARD__")then
rawset(_G,"__KESTREL_SERVER_CLEARCACHE_GUARD__",true)
local origClearAll=_G.clearAllCache
_G.clearAllCache=function(...)
local okC,errC=pcall(origClearAll,...)
if rawget(_G,"IS_DEDICATED_SERVER")then _G.IS_SERVER=true end
if not okC then log(3,tostring(errC))end
end
end
require("lib.Class")
Logger=require("lib.Logger")
HeadlessStubs.installCodecs(ori_require,require)
cjson=_G.cjson
amf3=_G.amf3
local function tryRequireConst(modPath)
local ok,mod=pcall(require,modPath)
return ok and mod or{}
end
g.heroConst=require("game.consts.HeroConst")
g.bullisticConst=tryRequireConst("game.consts.BullisticConst")
g.fightConst=require("game.consts.FightConst")
g.fightNote=require("game.consts.FightNote")
g.buffConst=require("game.consts.BuffConst")
g.modelConst=require("game.consts.ModelConst")
g.noteConst=tryRequireConst("game.consts.NoteConst")
g.priceTypeConst=tryRequireConst("game.consts.PriceTypeConst")
g.itemQualityConst=tryRequireConst("game.consts.ItemQualityConst")
g.resPathConst=tryRequireConst("game.consts.ResPathConst")
g.panelNameConst=tryRequireConst("game.consts.PanelNameConst")
g.util=require("utils.Util")
g.mathUtil=require("utils.MathUtil")
require("svnversion")
g.databaseManager=HeadlessStubs.createLazyDatabaseManager(scriptRoot,require)
return g.databaseManager
end
function Bootstrap.xpcallMain(mainFn)
return xpcall(mainFn,function(...)
return __G__TRACKBACK__(...)
end)
end
rawset(_G,"Bootstrap",Bootstrap)
local _S=rawget(_G,"__KESTREL_BOOT_STATE__")
if not _S then
_S={
hooksInstalled=false,
wrappedRequireFn=nil,
restarting=false,
restartEntryId=nil,
activeSchedulers={},
exemptSchedulers={},
ncObservers={},
baseSearchPaths=nil,
protectedModules={
["compat_axmol_runtime"]=true,
["scripts/compat_axmol_runtime"]=true,
["scripts.compat_axmol_runtime"]=true,
["bootstrap/Bootstrap"]=true,
["bootstrap.Bootstrap"]=true,
["BootstrapConfig"]=true,
["bootstrap/BootstrapConfig"]=true,
["bootstrap.BootstrapConfig"]=true,
["config/BootstrapConfig"]=true,
["config.BootstrapConfig"]=true,
["CocosValueTypes"]=true,
["bootstrap/CocosValueTypes"]=true,
["bootstrap.CocosValueTypes"]=true,
["HeadlessStubs"]=true,
["bootstrap/HeadlessStubs"]=true,
["bootstrap.HeadlessStubs"]=true,
["NetworkResilience"]=true,
["bootstrap/NetworkResilience"]=true,
["bootstrap.NetworkResilience"]=true,
["_G"]=true,["package"]=true,["coroutine"]=true,["table"]=true,
["io"]=true,["os"]=true,["string"]=true,["math"]=true,
["debug"]=true,["bit"]=true,["jit"]=true,["jit.opt"]=true,
["jit.util"]=true,["ffi"]=true,["cjson"]=true,["cjson.safe"]=true,
["amf3"]=true,["pb"]=true,["protobuf.c"]=true,["zlib"]=true,
["lfs"]=true,["socket"]=true,["socket.core"]=true,["mime"]=true,
["mime.core"]=true,["tolua"]=true,
},
protectedGlobals={
["ax"]=true,["cc"]=true,["axui"]=true,["ccui"]=true,["ccs"]=true,
["sp"]=true,["axb"]=true,["spine"]=true,["tolua"]=true,["TouchGroup"]=true,["Widget"]=true,["Layout"]=true,["Button"]=true,["CheckBox"]=true,["ImageView"]=true,["LoadingBar"]=true,["Slider"]=true,["TextField"]=true,["ScrollView"]=true,["ListView"]=true,["PageView"]=true,["RichText"]=true,["UIWidget"]=true,["UILayout"]=true,["UIButton"]=true,["UICheckBox"]=true,["UIImageView"]=true,["UILoadingBar"]=true,["UISlider"]=true,["UITextField"]=true,["UIScrollView"]=true,["UIListView"]=true,["UIPageView"]=true,["Panel"]=true,["TextButton"]=true,["UIHelper"]=true,["Label"]=true,["UILabel"]=true,["LabelAtlas"]=true,["UILabelAtlas"]=true,["LabelBMFont"]=true,["UILabelBMFont"]=true,["GUIReader"]=true,["SceneReader"]=true,["ActionManager"]=true,["ActionManagerEx"]=true,["CCArmature"]=true,["CCArmatureDataManager"]=true,["AudioEngine"]=true,
["UILayer"]=true,["CCPoint"]=true,["ccp"]=true,["CCPointMake"]=true,
["CCSize"]=true,["CCSizeMake"]=true,["CCRect"]=true,["CCRectMake"]=true,
["ccBlendFunc"]=true,["ccBezierConfig"]=true,
["__KESTREL_AXMOL_RUNTIME_SHIM__"]=true,["__KESTREL_COCOS_VALUE_TYPES__"]=true,
["__KESTREL_NET_RESILIENCE_MOD__"]=true,["__gclient_apply_net_resilience_sweep"]=true,["__gclient_rewrite_dead_staging_url"]=true,
["__KESTREL_BOOT_STATE__"]=true,["Bootstrap"]=true,["BootstrapConfig"]=true,
["__KESTREL_BOOTSTRAP__"]=true,["__KESTREL_BOOTSTRAP_CONFIG__"]=true,["__KESTREL_PACKS_CACHE__"]=true,
["g_protect"]=true,["ori_require"]=true,["cjson"]=true,["amf3"]=true,
["__KESTREL_UI_TOUCH_CBS__"]=true,["__KESTREL_UI_CHECK_CBS__"]=true,["__KESTREL_UI_EDIT_CBS__"]=true,["__KESTREL_UI_LIST_CBS__"]=true,
["__KESTREL_UI_AUTOTEST_ENABLED__"]=true,["__KESTREL_UI_AUTOTEST_SINGLETON__"]=true,["__GCLIENT_MONOTONIC_MS__"]=true,["__KESTREL_UI_AUTOTEST_DISPATCH__"]=true,["__KESTREL_UI_AUTOTEST_POLL_ASYNC__"]=true,
["__GCLIENT_CAPTURE_SCREENSHOT__"]=true,["__GCLIENT_OBJ_PTR__"]=true,["__GCLIENT_NODE_INFO__"]=true,["__GCLIENT_SET_CHECKBOX__"]=true,["__GCLIENT_SET_TEXT__"]=true,["__KESTREL_UI_PTR_TOUCH_CBS__"]=true,["__KESTREL_UI_PTR_CHECK_CBS__"]=true,["__KESTREL_JSON_UI_BY_PTR__"]=true,["__GCLIENT_SET_TIME_SCALE__"]=true,["__GCLIENT_REQUEST_QUIT__"]=true,["uiAutoTest"]=true,
},
}
rawset(_G,"__KESTREL_BOOT_STATE__",_S)
end
local _noop=function()end
local _NETWORK_MODULES={
["system/Network"]=true,
["system.Network"]=true,
["game/modules/royalCity/RoyalCityNetwork"]=true,
["game.modules.royalCity.RoyalCityNetwork"]=true,
["game/modules/superMap/SuperMapNetwork"]=true,
["game.modules.superMap.SuperMapNetwork"]=true,
["game/modules/firstRide/FirstRideNetwork"]=true,
["game.modules.firstRide.FirstRideNetwork"]=true,
}
local function _isValidCCObject(obj)
if obj==nil then return false end
if tolua and tolua.isnull then
local ok,isNull=pcall(tolua.isnull,obj)
if ok and isNull then return false end
end
return true
end
local function _getScheduler()
if CCDirector and CCDirector.sharedDirector then
local ok,dir=pcall(CCDirector.sharedDirector,CCDirector)
if ok and dir and dir.getScheduler then
local ok2,sched=pcall(dir.getScheduler,dir)
if ok2 and sched then return sched end
end
end
return nil
end
local function _snapshotBaseSearchPaths()
if _S.baseSearchPaths~=nil then return end
if not(CCFileUtils and CCFileUtils.sharedFileUtils)then return end
local ok,fu=pcall(CCFileUtils.sharedFileUtils,CCFileUtils)
if not(ok and fu and fu.getSearchPaths)then return end
local okPaths,rawPaths=pcall(fu.getSearchPaths,fu)
if not okPaths or rawPaths==nil then return end
local saved={}
if type(rawPaths)=="table"then
for i=1,#rawPaths do
if type(rawPaths[i])=="string"and rawPaths[i]~=""then saved[#saved+1]=rawPaths[i]end
end
elseif type(rawPaths)=="userdata"and rawPaths.count and rawPaths.objectAtIndex then
local cnt=rawPaths:count()
for i=0,cnt-1 do
local item=rawPaths:objectAtIndex(i)
if item and item.getCString then
local s=item:getCString()
if s and s~=""then saved[#saved+1]=s end
end
end
end
_S.baseSearchPaths=saved
end
local function _hookMethodTable(targetTbl,flagKey,hookInstaller)
if type(targetTbl)~="table"then return false end
if rawget(targetTbl,flagKey)then return true end
rawset(targetTbl,flagKey,true)
hookInstaller(targetTbl)
return true
end
local function _resolveHookTable(ud,fallbackClassTbl)
if type(fallbackClassTbl)=="table"then return fallbackClassTbl end
if ud~=nil then
local mt=getmetatable(ud)
if type(mt)=="table"then
return(type(mt.__index)=="table")and mt.__index or mt
end
end
return nil
end
function Bootstrap.closeSocketSingleton(net,preservePushCallbacks)
if type(net)~="table"then return end
local conn=rawget(net,"mConn")
net.mConn=nil
net.msgs_unused=nil
net._timestamp_map={}
net._timestamp_last_send=nil
if type(net.mContext)=="table"then
if preservePushCallbacks then
for cbName,ctx in pairs(net.mContext)do
if type(ctx)~="table"or ctx[3]==nil then net.mContext[cbName]=nil end
end
else
net.mContext={}
end
end
if conn~=nil then
pcall(function()conn:registerBodyFunc(_noop)end)
pcall(function()conn:registerCloseFunc(_noop)end)
pcall(function()conn:close()end)
end
end
local _wrappedNetClasses=setmetatable({},{__mode="k"})
function Bootstrap.patchNetworkClass(netClass)
if type(netClass)~="table"or _wrappedNetClasses[netClass]then return netClass end
local origConnect=netClass.connect
if type(origConnect)=="function"then
_wrappedNetClasses[netClass]=true
netClass.connect=function(self,host,port,...)
if self and self.mConn~=nil then Bootstrap.closeSocketSingleton(self,true)end
return origConnect(self,host,port,...)
end
end
return netClass
end
function Bootstrap.installRuntimeHooks()
if not rawget(_G,"__KESTREL_AXMOL_RUNTIME_SHIM__")then
pcall(require,"compat_axmol_runtime")
pcall(require,"scripts/compat_axmol_runtime")
end
_snapshotBaseSearchPaths()
local sched=_getScheduler()
local schedTbl=_resolveHookTable(sched,(type(rawget(_G,"ax"))=="table"and ax.Scheduler)or nil)
if schedTbl then
_hookMethodTable(schedTbl,"__kestrel_sched_hooked__",function(tbl)
local origSched,origUnsched=tbl.scheduleScriptFunc,tbl.unscheduleScriptEntry
if type(origSched)=="function"then
tbl.scheduleScriptFunc=function(self,handler,interval,paused)
local entryId=origSched(self,handler,interval,paused)
if entryId~=nil and not _S.exemptSchedulers[entryId]then
_S.activeSchedulers[entryId]=true
end
return entryId
end
end
if type(origUnsched)=="function"then
tbl.unscheduleScriptEntry=function(self,entryId)
if entryId~=nil then
_S.activeSchedulers[entryId]=nil
_S.exemptSchedulers[entryId]=nil
else
return
end
return origUnsched(self,entryId)
end
end
end)
end
if CCNotificationCenter and CCNotificationCenter.sharedNotificationCenter then
local okNc,nc=pcall(CCNotificationCenter.sharedNotificationCenter,CCNotificationCenter)
local ncTbl=okNc and _resolveHookTable(nc,nil)or nil
if ncTbl then
_hookMethodTable(ncTbl,"__kestrel_nc_hooked__",function(tbl)
local origReg,origUnreg,origUnregAll=tbl.registerScriptObserver,tbl.unregisterScriptObserver,tbl.unregisterAllScriptObservers
if type(origReg)=="function"then
tbl.registerScriptObserver=function(self,target,handler,name)
if type(name)=="string"and name~=""then
if type(origUnreg)=="function"and(target==nil or _isValidCCObject(target))then
pcall(origUnreg,self,target,name)
end
_S.ncObservers[#_S.ncObservers+1]={target=target,name=name}
end
return origReg(self,target,handler,name)
end
end
if type(origUnreg)=="function"then
tbl.unregisterScriptObserver=function(self,target,name)
for i=#_S.ncObservers,1,-1 do
local rec=_S.ncObservers[i]
if rec.name==name and rec.target==target then table.remove(_S.ncObservers,i)end
end
if target~=nil and not _isValidCCObject(target)then return end
local ok,res=pcall(origUnreg,self,target,name)
if ok then return res end
end
end
tbl.unregisterAllScriptObservers=function(self,target)
if target==nil then
Bootstrap.unregisterTrackedScriptObservers()
return 0
end
for i=#_S.ncObservers,1,-1 do
if _S.ncObservers[i].target==target then table.remove(_S.ncObservers,i)end
end
if type(origUnregAll)=="function"and _isValidCCObject(target)then
local ok,res=pcall(origUnregAll,self,target)
if ok then return res end
end
return 0
end
end)
end
end
local curReq=rawget(_G,"require")
if type(curReq)=="function"and curReq~=_S.wrappedRequireFn then
local wrapped=function(name)
local mod=curReq(name)
if type(name)=="string"then
local norm=string.gsub(name,"%.","/")
if _NETWORK_MODULES[name]or _NETWORK_MODULES[norm]then
Bootstrap.patchNetworkClass(mod)
end
end
return mod
end
_S.wrappedRequireFn=wrapped
rawset(_G,"require",wrapped)
end
for modName in pairs(_NETWORK_MODULES)do
local loaded=package.loaded[modName]
if type(loaded)=="table"then Bootstrap.patchNetworkClass(loaded)end
end
_S.hooksInstalled=true
end
function Bootstrap.markSchedulerExempt(entryId)
if entryId~=nil then
_S.exemptSchedulers[entryId]=true
_S.activeSchedulers[entryId]=nil
end
end
function Bootstrap.unregisterTrackedScriptObservers()
if not(CCNotificationCenter and CCNotificationCenter.sharedNotificationCenter)then
_S.ncObservers={}
return
end
local okNc,nc=pcall(CCNotificationCenter.sharedNotificationCenter,CCNotificationCenter)
if not(okNc and nc and nc.unregisterScriptObserver)then
_S.ncObservers={}
return
end
local seen,list={},_S.ncObservers
_S.ncObservers={}
list[#list+1]={target=nil,name="my_event_goto_background"}
list[#list+1]={target=nil,name="my_event_backto_game"}
for i=1,#list do
local rec=list[i]
if rec and type(rec.name)=="string"then
local key=tostring(rec.target).."|"..rec.name
if not seen[key]then
seen[key]=true
if rec.target==nil or _isValidCCObject(rec.target)then
pcall(nc.unregisterScriptObserver,nc,rec.target,rec.name)
end
end
end
end
end
function Bootstrap.clearLuaNotifications()
local clearFn=rawget(_G,"clearAllNotifications")
if type(clearFn)=="function"then pcall(clearFn);return end
local regFn=rawget(_G,"regNotification")
if type(regFn)=="function"and debug and debug.getupvalue then
local idx=1
while true do
local upName,upVal=debug.getupvalue(regFn,idx)
if not upName then break end
if upName=="notificationDic"and type(upVal)=="table"then
for k in pairs(upVal)do upVal[k]=nil end
break
end
idx=idx+1
end
end
end
function Bootstrap.teardownForRelogin(opts)
opts=opts or{}
local isFullRestart=(opts.isRestart==true)
local preservePush=not isFullRestart
pcall(function()
local tm=package.loaded["core.TMContext"]or package.loaded["core/TMContext"]or require("core.TMContext")
if type(tm)=="table"and type(tm.exit)=="function"then tm.exit()end
end)
rawset(_G,"IS_IN_TM",false)
if type(g)=="table"then
g.isTM=false
if opts.clearAuth then
g.pid=nil
g.token=nil
g.sdkLoginData=nil
g.loginHash=nil
end
end
if g and g.networkUtil then
pcall(function()g.networkUtil:stop()end)
if g.networkUtil.timeId and g.timerManager and g.timerManager.removeTimer then
pcall(function()g.timerManager:removeTimer(g.networkUtil.timeId)end)
g.networkUtil.timeId=nil
end
end
local reconnMod=package.loaded["game/modules/reconnect/ReconnectProxy"]
or package.loaded["game.modules.reconnect.ReconnectProxy"]
if type(reconnMod)=="table"then
local rIns=rawget(reconnMod,"_ins")
if type(rIns)=="table"then
if isFullRestart then rIns.is_restartGame=true end
rIns.is_connecting=false
rIns.count=0
for _,tf in ipairs({"timeId","_tmEnterTimeoutId","_handshakeWatchdogId"})do
if rIns[tf]and g and g.timerManager and g.timerManager.removeTimer then
pcall(function()g.timerManager:removeTimer(rIns[tf])end)
rIns[tf]=nil
end
end
end
end
if g and g.network then
Bootstrap.closeSocketSingleton(g.network,preservePush)
if not isFullRestart then g.network.mToken="0"end
end
if g and type(g.network_TM)=="table"and g.network_TM~=g.network then
Bootstrap.closeSocketSingleton(g.network_TM,preservePush)
end
local auxNetPaths={
"game/modules/royalCity/RoyalCityNetwork","game.modules.royalCity.RoyalCityNetwork",
"game/modules/superMap/SuperMapNetwork","game.modules.superMap.SuperMapNetwork",
"game/modules/firstRide/FirstRideNetwork","game.modules.firstRide.FirstRideNetwork",
}
for i=1,#auxNetPaths do
local mod=package.loaded[auxNetPaths[i]]
if type(mod)=="table"then
local netIns=rawget(mod,"_ins")
if type(netIns)=="table"then Bootstrap.closeSocketSingleton(netIns,preservePush)end
if isFullRestart then rawset(mod,"_ins",nil)end
end
end
if g and g.initerManager and type(g.initerManager.reset)=="function"then
pcall(function()g.initerManager:reset(isFullRestart)end)
end
if not isFullRestart and g and g.loginProxy then
g.loginProxy._is_otherDeviceLogin=nil
end
end
function Bootstrap.unscheduleAllScriptTimers()
local sched=_getScheduler()
if sched and sched.setTimeScale then pcall(sched.setTimeScale,sched,1.0)end
if g and g.assetManager then
if type(g.assetManager.stopLoadQueue)=="function"then
pcall(g.assetManager.stopLoadQueue,g.assetManager)
end
g.assetManager.isLoadingRes=false
g.assetManager.currentLoadResNum=0
end
if g and g.timerManager and type(g.timerManager.killTimer)=="function"then
pcall(g.timerManager.killTimer,g.timerManager)
end
local ftm=package.loaded["game/manager/FrameTimerManager"]
or package.loaded["game.manager.FrameTimerManager"]
if type(ftm)=="table"then
local ftIns=rawget(ftm,"_ins")
if type(ftIns)=="table"and type(ftIns.killTimer)=="function"then
pcall(ftIns.killTimer,ftIns)
end
if type(ftm.resetInstance)=="function"then pcall(ftm.resetInstance,ftm)else rawset(ftm,"_ins",nil)end
end
local onlineMod=package.loaded["game/modules/onlineReward/OnlineRewardProxy"]
or package.loaded["game.modules.onlineReward.OnlineRewardProxy"]
if type(onlineMod)=="table"and type(rawget(onlineMod,"_ins"))=="table"then
local oIns=rawget(onlineMod,"_ins")
if type(oIns.clearTimer)=="function"then pcall(oIns.clearTimer,oIns)end
end
if g and g.mainData and g.mainData.superMapFoddersData and g.mainData.superMapFoddersData._schedulerId then
local sid=g.mainData.superMapFoddersData._schedulerId
g.mainData.superMapFoddersData._schedulerId=nil
if sched then pcall(sched.unscheduleScriptEntry,sched,sid)end
end
if sched and sched.unscheduleScriptEntry then
local pending={}
for entryId in pairs(_S.activeSchedulers)do
if not _S.exemptSchedulers[entryId]then pending[#pending+1]=entryId end
end
_S.activeSchedulers={}
for i=1,#pending do pcall(sched.unscheduleScriptEntry,sched,pending[i])end
else
_S.activeSchedulers={}
end
end
function Bootstrap.disposeStagesAndUI()
if g and g.moduleManager and type(g.moduleManager.moduleManagerController)=="table"then
local ctrl=g.moduleManager.moduleManagerController
local pm=ctrl.panelManager
if type(pm)=="table"and type(pm.panelMap)=="table"then
local panels={}
for name,tb in pairs(pm.panelMap)do
panels[#panels+1]={name=name,panel=tb and tb.panel}
end
pm.panelMap={}
for i=1,#panels do
local p=panels[i].panel
if _isValidCCObject(p)then
pcall(function()p:stopAllActions()end)
pcall(function()pm:closeByDefault(p)end)
end
end
end
local sm=ctrl.sceneManager
if type(sm)=="table"and type(sm.sceneMap)=="table"then
for i=#sm.sceneMap,1,-1 do
local entry=sm.sceneMap[i]
local sc=entry and entry.scene
if _isValidCCObject(sc)then
pcall(function()sc:stopAllActions()end)
pcall(function()sc:dispose()end)
pcall(function()
local layer=tolua and tolua.cast and tolua.cast(sc,"CCLayer")or sc
if layer and layer.removeFromParentAndCleanup then layer:removeFromParentAndCleanup(true)end
end)
end
sm.sceneMap[i]=nil
end
sm.currentScene=nil
sm.currentSceneName=nil
end
ctrl._openList={}
end
if g and g.layerManager and type(g.layerManager.killStage)=="function"then
pcall(g.layerManager.killStage,g.layerManager)
end
if CCDirector and CCDirector.sharedDirector then
local okDir,dir=pcall(CCDirector.sharedDirector,CCDirector)
if okDir and dir and dir.getRunningScene then
local okSc,runningScene=pcall(dir.getRunningScene,dir)
if okSc and _isValidCCObject(runningScene)then
pcall(runningScene.stopAllActions,runningScene)
local okCam,defCam=pcall(function()return runningScene.getDefaultCamera and runningScene:getDefaultCamera()or nil end)
if not okCam then defCam=nil end
local okCh,children=pcall(function()return runningScene.getChildren and runningScene:getChildren()or nil end)
if okCh and type(children)=="table"then
local toRemove={}
for i=1,#children do
local ch=children[i]
local tp=(tolua and tolua.type and tolua.type(ch))or""
if ch~=nil and ch~=defCam and not string.find(tostring(tp),"Camera",1,true)then
toRemove[#toRemove+1]=ch
end
end
for i=1,#toRemove do
pcall(function()
if toRemove[i].removeFromParentAndCleanup then
toRemove[i]:removeFromParentAndCleanup(true)
elseif toRemove[i].removeFromParent then
toRemove[i]:removeFromParent(true)
end
end)
end
end
end
end
end
end
function Bootstrap.purgeAllCaches()
_G.IS_SERVER=false
_G.IS_CLIENTTEST=false
_G.IS_IN_TM=false
pcall(function()
local tm=package.loaded["core.TMContext"]or package.loaded["core/TMContext"]or require("core.TMContext")
if type(tm)=="table"and type(tm.exit)=="function"then tm.exit()end
end)
if g and g.spineSpriteManager then
local ssm=g.spineSpriteManager
if type(ssm._spineMap)=="table"then
for id,spObj in pairs(ssm._spineMap)do
if type(spObj)=="table"and type(spObj.dispose)=="function"then pcall(spObj.dispose,spObj)end
ssm._spineMap[id]=nil
end
end
if type(ssm._modelIdMap)=="table"then
for modelId in pairs(ssm._modelIdMap)do
if spine and spine.SpineLuaAnimation and spine.SpineLuaAnimation.removeSkeletonData then
pcall(spine.SpineLuaAnimation.removeSkeletonData,spine.SpineLuaAnimation,modelId)
end
ssm._modelIdMap[modelId]=nil
end
end
ssm._checkMap={}
end
if spine and spine.SpineLuaAnimation and spine.SpineLuaAnimation.removeAllSkeletonData then
pcall(spine.SpineLuaAnimation.removeAllSkeletonData,spine.SpineLuaAnimation)
end
if g and g.assetManager then
pcall(function()g.assetManager:unloadAllEffect()end)
pcall(function()g.assetManager:removeAllSpriteFrame()end)
pcall(function()g.assetManager:removeAllEffect()end)
end
if CCAnimationCache and CCAnimationCache.purgeSharedAnimationCache then
pcall(CCAnimationCache.purgeSharedAnimationCache,CCAnimationCache)
end
if CCArmatureDataManager and CCArmatureDataManager.purge then
pcall(CCArmatureDataManager.purge,CCArmatureDataManager)
end
if CCSpriteFrameCache and CCSpriteFrameCache.purgeSharedSpriteFrameCache then
pcall(CCSpriteFrameCache.purgeSharedSpriteFrameCache,CCSpriteFrameCache)
end
if CCTextureCache and CCTextureCache.sharedTextureCache then
local okTc,tc=pcall(CCTextureCache.sharedTextureCache,CCTextureCache)
if okTc and tc then
if tc.removeAllTextures then pcall(tc.removeAllTextures,tc)end
if tc.dumpCachedTextureInfo then pcall(tc.dumpCachedTextureInfo,tc)end
end
end
local dbMod=package.loaded["game/dbReader/DbControllor"]
or package.loaded["game.dbReader.DbControllor"]
if type(dbMod)=="table"and type(dbMod.ins)=="function"then
pcall(function()dbMod:ins():clearAllTb()end)
rawset(dbMod,"_ins",nil)
end
end
local function _clearGlobalModulePath(root,pathStr,sepPattern)
if type(root)~="table"or type(pathStr)~="string"or pathStr==""then return end
local parts={}
for seg in string.gmatch(pathStr,sepPattern)do parts[#parts+1]=seg end
if#parts==0 or _S.protectedGlobals[parts[1]]then return end
local cur=root
for i=1,#parts-1 do
cur=rawget(cur,parts[i])
if type(cur)~="table"then return end
end
local leaf=parts[#parts]
if not _S.protectedGlobals[leaf]then rawset(cur,leaf,nil)end
end
function Bootstrap.unloadLuaModulesAndRestorePaths()
local loadedTrack=(type(rawget(_G,"g"))=="table"and type(g.__loaded)=="table")and g.__loaded or{}
for rawKey in pairs(loadedTrack)do
if type(rawKey)=="string"then
local slashKey=string.gsub(rawKey,"%.","/")
local dotKey=string.gsub(rawKey,"/",".")
local isCompatPreload=(rawKey=="compat_axmol_runtime"or dotKey=="compat_axmol_runtime")
and package.preload and package.preload["compat_axmol_runtime"]~=nil
local isProtected=_S.protectedModules[rawKey]
or _S.protectedModules[slashKey]
or _S.protectedModules[dotKey]
or isCompatPreload
if not isProtected then
local modVal=package.loaded[slashKey]or package.loaded[dotKey]
local hasPackPreload=package.preload and(package.preload[slashKey]~=nil or package.preload[dotKey]~=nil)
if type(modVal)=="table"then
if not hasPackPreload then Bootstrap.unmarkSeeall(modVal)end
if rawget(modVal,"_ins")~=nil then rawset(modVal,"_ins",nil)end
end
package.loaded[rawKey],package.loaded[slashKey],package.loaded[dotKey]=nil,nil,nil
rawset(_G,slashKey,nil)
_clearGlobalModulePath(_G,dotKey,"[^%.]+")
local leaf=string.match(slashKey,"([^/]+)$")
if leaf and leaf~=slashKey and not _S.protectedModules[leaf]and not _S.protectedGlobals[leaf]then
if type(package.loaded[leaf])=="table"then
if not hasPackPreload then Bootstrap.unmarkSeeall(package.loaded[leaf])end
if rawget(package.loaded[leaf],"_ins")~=nil then rawset(package.loaded[leaf],"_ins",nil)end
package.loaded[leaf]=nil
end
if type(rawget(_G,leaf))=="table"then rawset(_G,leaf,nil)end
end
end
end
end
if CCFileUtils and CCFileUtils.sharedFileUtils then
local okFu,fileUtils=pcall(CCFileUtils.sharedFileUtils,CCFileUtils)
if okFu and fileUtils then
_snapshotBaseSearchPaths()
if _S.baseSearchPaths and#_S.baseSearchPaths>0 and fileUtils.removeAllPaths then
pcall(fileUtils.removeAllPaths,fileUtils)
for i=1,#_S.baseSearchPaths do pcall(fileUtils.addSearchPath,fileUtils,_S.baseSearchPaths[i])end
pcall(fileUtils.addSearchPath,fileUtils,"")
else
pcall(fileUtils.addSearchPath,fileUtils,"")
end
if fileUtils.purgeCachedEntries then pcall(fileUtils.purgeCachedEntries,fileUtils)end
end
end
installRegistryPreloads()
end
function Bootstrap.teardownForRestart(opts)
opts=opts or{}
local lba=package.loaded["bootstrap.LazyBootAccelerator"]or package.loaded["bootstrap/LazyBootAccelerator"]
if lba and lba.pushSuppress then lba.pushSuppress()end
local okTd,errTd=xpcall(function()
Bootstrap.installRuntimeHooks()
if g and g.bgMusicManager then
pcall(function()
if g.bgMusicManager._stopMainSound then g.bgMusicManager:_stopMainSound()end
if g.bgMusicManager._removeSoundTimer then g.bgMusicManager:_removeSoundTimer()end
g.bgMusicManager._moduleName=nil
g.bgMusicManager._isInit=false
end)
end
if rawget(_G,"AudioEngine")and type(AudioEngine.kill)=="function"then
pcall(AudioEngine.kill)
end
Bootstrap.teardownForRelogin({isRestart=true,clearAuth=(opts.clearAuth==true)})
Bootstrap.unscheduleAllScriptTimers()
Bootstrap.unregisterTrackedScriptObservers()
Bootstrap.clearLuaNotifications()
Bootstrap.disposeStagesAndUI()
Bootstrap.purgeAllCaches()
end,debug.traceback)
if lba and lba.popSuppress then lba.popSuppress()end
if not okTd then error(errTd,2)end
end
function Bootstrap.reloadMain()
Bootstrap.unloadLuaModulesAndRestorePaths()
collectgarbage("collect")
local errHandler=rawget(_G,"__G__TRACKBACK__")or function(err)
print("[Bootstrap.reloadMain ERROR]",tostring(err),debug.traceback())
end
xpcall(function()require("scripts/main")end,errHandler)
end
function Bootstrap.scheduleRestart(opts)
opts=opts or{}
Bootstrap.installRuntimeHooks()
if _S.restarting then return false end
_S.restarting=true
pcall(function()
local tm=package.loaded["core.TMContext"]or package.loaded["core/TMContext"]or require("core.TMContext")
if type(tm)=="table"and type(tm.exit)=="function"then tm.exit()end
end)
rawset(_G,"IS_IN_TM",false)
_G.g_protect=_G.g_protect or{}
if opts.clearAuth then
_G.g_protect.pid=nil
_G.g_protect.recallOk=nil
_G.g_protect.sdkLoginData=nil
_G.g_protect.token=nil
if g and g.SDKUtil and type(g.SDKUtil.clearAuthSession)=="function"then
pcall(g.SDKUtil.clearAuthSession)
else
rawset(_G,"__KESTREL_AUTH_CLEARED__",true)
rawset(_G,"__KESTREL_BOOTSTRAP_CONFIG__",nil)
if type(g)=="table"then g.pid=nil;g.token=nil;g.sdkLoginData=nil;g.loginHash=nil;g.isTM=false end
local cppClear=rawget(_G,"__KESTREL_CLEAR_AUTH_SESSION__")
if type(cppClear)=="function"then pcall(cppClear)end
end
elseif g then
g_protect.pid=g.pid
g_protect.recallOk=g.recallOk
g_protect.sdkLoginData=g.sdkLoginData
g_protect.token=g.token
end
local reconnMod=package.loaded["game/modules/reconnect/ReconnectProxy"]
or package.loaded["game.modules.reconnect.ReconnectProxy"]
if type(reconnMod)=="table"and type(reconnMod.ins)=="function"then
pcall(function()reconnMod:ins().is_restartGame=true end)
end
local sched=_getScheduler()
local function _runRestartTick()
if _S.restartEntryId~=nil and sched and sched.unscheduleScriptEntry then
local eid=_S.restartEntryId
_S.restartEntryId=nil
pcall(sched.unscheduleScriptEntry,sched,eid)
end
local errHandler=rawget(_G,"__G__TRACKBACK__")or function(err)
print("[Bootstrap.scheduleRestart ERROR]",tostring(err),debug.traceback())
end
xpcall(function()
Bootstrap.teardownForRestart(opts)
Bootstrap.reloadMain()
end,errHandler)
_S.restarting=false
end
if sched and sched.scheduleScriptFunc then
_S.restartEntryId=sched:scheduleScriptFunc(_runRestartTick,0,false)
else
_runRestartTick()
end
return true
end
return Bootstrap
