module(...,package.seeall)
__type="class"
function extend(a,b)
return a:extend_table(b,{})
end
function extend_table(a,b,c)
local d=rawget(c,"_M")
local e=rawget(c,"_PACKAGE")
for f,g in pairs(a)do
if f~="_M"and f~="_NAME"and f~="_PACKAGE"and f~="_ins"then
c[f]=g
end
end
c._M=d or c
if e~=nil then c._PACKAGE=e end
c.super=a
c._NAME=b
return c
end
function _dealGetterAndSetterMap(a)
a._getterAndSetterMap={}
local b=a:getGetterAndSetterList()or{}
for c,d in pairs(b)do
a._getterAndSetterMap[d]=true
end
end
function getGetterAndSetterList(a)
return{}
end
function new(a,...)
local b=a.createInstance
local c
if b~=nil and type(b)=='function'then
c=a.createInstance(...)
end
c=c or{}
if type(c)=='userdata'then
for d,e in pairs(a)do c[d]=e end
c.__type="object"
c:ctor(...)
return c
else
setmetatable(c,{__index=a})
c.__type="object"
c:ctor(...)
if true then return c end
c:_dealGetterAndSetterMap()
local f={}
f.__index=function(a,b)
if c._getterAndSetterMap[b]then
local d=c[string.format("getter_%s",b)]
if d then
return d(c)
end
return nil
end
return c[b]
end
f.__newindex=function(a,b,d)
if c._getterAndSetterMap[b]then
local e=c[string.format("setter_%s",b)]
if e then
e(c,d)
else
Logger.showFatal("不能修改没有setter的私有属性，key为"..b)
end
else
c[b]=d
end
end
local g={}
local h={}
g[h]=c
setmetatable(g,f)
g:ctor(...)
return g
end
end
function ctor(a,...)
end
function dispose()
end
function clearUserData(a)
local b={}
local c=a
if(type(c)=='userdata')then
c=tolua.getpeer(c)
if not c then return end
end
for d,e in pairs(c)do
if(type(e)=='userdata')then
table.insert(b,d)
end
end
for f,g in ipairs(b)do
a[g]=nil
end
end
