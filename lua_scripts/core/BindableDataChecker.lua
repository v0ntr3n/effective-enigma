module(...,seeall("lib.Class"),package.seeall)
_numUnavailable=nil
dataAvialableCallback=nil
function checkDataAvialable(a,b,c)
a._numUnavailable=0
a.dataAvialableCallback=b
local d=a:filterData(c)
for e,f in pairs(d)do
if(f.isok~=true)then
a._numUnavailable=a._numUnavailable+1
f:initdata(function()
a:onDataAvailable()
end)
end
end
if(a._numUnavailable==0)then
a:doCallback()
end
end
function onDataAvailable(a)
a._numUnavailable=a._numUnavailable-1
if(a._numUnavailable==0)then
a:doCallback()
end
end
function doCallback(a)
local b=a.dataAvialableCallback
a.dataAvialableCallback=nil
if type(b)=="function"then
b()
end
end
function filterData(a,b)
local c={}
if type(b)~="table"then return c end
for d,e in pairs(b)do
if a:checkFilterData(e)then table.insert(c,e)end
end
return c
end
function checkFilterData(a,b)
if type(b)~="table"and type(b)~="userdata"then
return false
end
if type(b.getOpenSwitchEnums)=="function"then
local c,d=pcall(b.getOpenSwitchEnums,b)
if not c then return false end
if type(d)=="table"and next(d)~=nil then
local e=g and g.mainData and g.mainData.openSwitchData or nil
if not e then return false end
for f,h in pairs(d)do
local i,j=pcall(e.isAlreadyOpen,e,h)
if not i or j==false then return false end
end
end
end
if type(b.isFunctionOpen)=="function"then
local k,l=pcall(b.isFunctionOpen,b)
if not k or l~=true then return false end
end
return true
end
