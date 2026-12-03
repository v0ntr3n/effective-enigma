local function loadBootstrap()
local a=ori_require or require
local b={
"bootstrap/Bootstrap",
"scripts/bootstrap/Bootstrap",
"./scripts/bootstrap/Bootstrap",
}
local c=nil
for d=1,#b do
local e,f=pcall(a,b[d])
if e and type(f)=="table"then
package.loaded["bootstrap/Bootstrap"]=f
package.loaded["scripts/bootstrap/Bootstrap"]=f
return f
end
c=f
end
error("Unable to load bootstrap/Bootstrap.lua: "..tostring(c))
end
local Bootstrap=loadBootstrap()
Bootstrap.init({
mode="client",
entry="scripts/main",
})
local function main()
collectgarbage("setpause",100)
collectgarbage("setstepmul",5000)
g.isRefresh=not Bootstrap.isDesktopPlatform()
Bootstrap.setupSearchPaths()
local a=require("initer")
if type(a)=="table"and type(a.run)=="function"then
a.run()
else
run()
end
end
Bootstrap.xpcallMain(main)
