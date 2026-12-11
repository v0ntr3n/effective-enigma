module(...,seeall("lib.Class"),package.seeall)
IS_RETAIN=true
MAX_CACHE=48
_ins=nil
function ins(a)
_ins=_ins or a:new()
return _ins
end
local function _isInvalidWidget(a)
if a==nil then return true end
if tolua and tolua.isnull and tolua.isnull(a)then return true end
return tolua.cast(a,"Widget")==nil
end
local function _releaseWidget(w)
if w and not _isInvalidWidget(w)and w.release then
pcall(w.release,w)
end
end
local function _storeCache(a,b,d)
a.cache=a.cache or{}
a._order=a._order or{}
local prev=a.cache[b]
if prev and prev~=d and IS_RETAIN then
_releaseWidget(prev)
end
if not prev then
while#a._order>=MAX_CACHE do
local oldKey=table.remove(a._order,1)
if oldKey and oldKey~=b then
local oldVal=a.cache[oldKey]
a.cache[oldKey]=nil
if IS_RETAIN then _releaseWidget(oldVal)end
end
end
table.insert(a._order,b)
end
if d and IS_RETAIN then
d:retain()
end
a.cache[b]=d
end
function clearCache(a)
if a.cache then
for b,c in pairs(a.cache)do
if IS_RETAIN then _releaseWidget(c)end
a.cache[b]=nil
end
end
a._order={}
end
function createJsonFile(a,b,c)
if c==true then
a.cache=a.cache or{}
local d=a.cache[b]
if _isInvalidWidget(d)then
a:_clearNotWidgetCache()
d=a:_getJsonFile(b)
if d then
_storeCache(a,b,d)
end
end
if d and not _isInvalidWidget(d)then
local e=d:clone()
if e~=nil and not(tolua and tolua.isnull and tolua.isnull(e))then
return e
end
if IS_RETAIN then _releaseWidget(d)end
a.cache[b]=nil
d=a:_getJsonFile(b)
if d then
_storeCache(a,b,d)
local e2=d:clone()
if e2~=nil and not(tolua and tolua.isnull and tolua.isnull(e2))then
return e2
end
return d
end
end
end
return a:_getJsonFile(b)
end
function _clearNotWidgetCache(a)
if a.cache==nil then return end
local nextOrder={}
for _,k in ipairs(a._order or{})do
local v=a.cache[k]
if _isInvalidWidget(v)then
a.cache[k]=nil
else
table.insert(nextOrder,k)
end
end
for b,c in pairs(a.cache)do
if _isInvalidWidget(c)then
a.cache[b]=nil
end
end
a._order=nextOrder
end
function _getJsonFile(a,b)
local c=CCDirector:getCurrentTime()
local d=GUIReader:shareReader():widgetFromJsonFile(b);
c=g.isDebug and Logger.showInfo("加载Json文件"..b.."时间消耗:"..(CCDirector:getCurrentTime()-c))
if d==nil then Logger.showFatal(string.format("没有找到对应的Json文件%s",b))end
return d
end
