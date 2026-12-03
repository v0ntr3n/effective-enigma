module(...,package.seeall)
DEFAULT_CONNECT_TIMEOUT=15
DEFAULT_READ_TIMEOUT=30
_sessionEpoch=1
_reqSeq=0
local function _noop()end
local function _safeTraceback(a)
local b=tostring(a)
if type(debug)=="table"and type(debug.traceback)=="function"then
local c,d=pcall(debug.traceback,b,2)
if c and type(d)=="string"then
b=d
end
end
if Logger and type(Logger.showWarning)=="function"then
pcall(Logger.showWarning,b)
end
return b
end
local function _urlEncodeValue(a)
local b=tostring(a~=nil and a or"")
if GameUtil and type(GameUtil.urlEncode)=="function"then
local c,d=pcall(GameUtil.urlEncode,GameUtil,b)
if c and type(d)=="string"then
return d
end
end
b=string.gsub(b,"\r?\n","\r\n")
b=string.gsub(b,"([^%w%-%.%_%~])",function(a)
return string.format("%%%02X",string.byte(a))
end)
return b
end
local function _encodeQueryParams(a)
if type(a)~="table"then
return""
end
local b={}
for c,d in pairs(a)do
b[#b+1]=c
end
table.sort(b,function(a,b)
return tostring(a)<tostring(b)
end)
local e={}
for f=1,#b do
local g=b[f]
local h=a[g]
if h~=nil then
e[#e+1]=_urlEncodeValue(g).."=".._urlEncodeValue(h)
end
end
return table.concat(e,"&")
end
local function _appendQueryToUrl(a,b)
if b==nil or b==""then
return a
end
if string.find(a,"?",1,true)==nil then
return a.."?"..b
end
local c=string.sub(a,-1)
if c=="?"or c=="&"then
return a..b
end
return a.."&"..b
end
local function _resolveTimeouts(a)
local b=rawget(_G,"g")
local c=type(b)=="table"and b.platformConfig or nil
local d=tonumber(a and(a.connectTimeout or a.timeout))
or tonumber(type(c)=="table"and c.httpConnTimeout)
or DEFAULT_CONNECT_TIMEOUT
local e=tonumber(a and(a.readTimeout or a.timeout))
or tonumber(type(c)=="table"and c.httpReadTimeout)
or DEFAULT_READ_TIMEOUT
d=math.max(1,math.floor(d))
e=math.max(1,math.floor(e))
return d,e
end
local function _showHttpLoading(a)
local b=rawget(_G,"g")
local c=type(b)=="table"and b.loadingManager or nil
if type(c)=="table"and type(c.showDataLoading)=="function"then
pcall(c.showDataLoading,c,a)
end
end
local function _hideHttpLoading(a)
local b=rawget(_G,"g")
local c=type(b)=="table"and b.loadingManager or nil
if type(c)=="table"and type(c.hideDataLoading)=="function"then
pcall(c.hideDataLoading,c,a)
if a~=nil and type(c._dataLoadingKeyMap)=="table"then
c._dataLoadingKeyMap[a]=nil
end
end
end
local function _resolveJsonDecoder()
local a=rawget(_G,"cjson")
if type(a)=="table"and type(a.decode)=="function"then
return a.decode
end
local b,c=pcall(require,"cjson")
if b and type(c)=="table"and type(c.decode)=="function"then
return c.decode
end
return nil
end
function request(a,b,c,d,e,f)
f=type(f)=="table"and f or{}
d=type(d)=="table"and d or{}
c=tostring(c or"")
local g=string.lower(tostring(b or"get"))
local h=type(e)=="function"and e or _noop
_reqSeq=(_reqSeq or 0)+1
local i=_sessionEpoch
local j=(f.isShowLoading==true)
local k=j and("http_req_"..tostring(_reqSeq))or nil
if j then
_showHttpLoading(k)
end
local l=false
local function m(a,b)
if l then
return
end
l=true
if i~=_sessionEpoch then
if j then
_hideHttpLoading(k)
end
return
end
xpcall(function()
h(a,b)
end,_safeTraceback)
if j then
_hideHttpLoading(k)
end
end
local n=_encodeQueryParams(d)
local o=c
local p=nil
local q=CCHttpRequest and CCHttpRequest.kHttpGet or 0
if g=="get"then
q=CCHttpRequest and CCHttpRequest.kHttpGet or 0
o=_appendQueryToUrl(c,n)
elseif g=="put"then
q=CCHttpRequest and CCHttpRequest.kHttpPut or 2
p=f.rawBody~=nil and tostring(f.rawBody)or n
elseif g=="delete"then
q=CCHttpRequest and CCHttpRequest.kHttpDelete or 3
o=_appendQueryToUrl(c,n)
else
q=CCHttpRequest and CCHttpRequest.kHttpPost or 1
p=f.rawBody~=nil and tostring(f.rawBody)or n
end
if Logger and type(Logger.showTrace)=="function"then
pcall(Logger.showTrace,o)
end
if LuaHttpRequest==nil or type(LuaHttpRequest.newRequest)~="function"
or CCHttpClient==nil or type(CCHttpClient.getInstance)~="function"then
m(nil,nil)
return false
end
local r=LuaHttpRequest:newRequest()
if r==nil then
m(nil,nil)
return false
end
local s,t=_resolveTimeouts(f)
local u,v=pcall(function()
r:setRequestType(q)
r:setTimeoutForConnect(s)
if type(r.setTimeoutForRead)=="function"then
r:setTimeoutForRead(t)
end
if tonumber(f.lowSpeed)and tonumber(f.timeoutLowSpeed)then
if type(r.setLowSpeed)=="function"then
r:setLowSpeed(math.floor(tonumber(f.lowSpeed)))
end
if type(r.setTimeoutForLowSpeed)=="function"then
r:setTimeoutForLowSpeed(math.floor(tonumber(f.timeoutLowSpeed)))
end
end
if type(f.tag)=="string"and type(r.setTag)=="function"then
r:setTag(f.tag)
end
if type(f.headers)=="table"then
if#f.headers>0 and type(r.setHeaders)=="function"then
r:setHeaders(f.headers)
elseif type(r.addHeader)=="function"then
for a,b in pairs(f.headers)do
if type(a)=="number"then
r:addHeader(tostring(b))
else
r:addHeader(tostring(a)..": "..tostring(b))
end
end
end
end
r:setUrl(o)
if p~=nil then
r:setRequestData(p,string.len(p))
end
r:setResponseScriptFunc(function(a,b)
m(a,b)
end)
local c=CCHttpClient:getInstance()
if c==nil then
error("CCHttpClient:getInstance() returned nil")
end
c:send(r)
end)
pcall(function()
if type(r.release)=="function"then
r:release()
end
end)
if not u then
if Logger and type(Logger.showWarning)=="function"then
pcall(Logger.showWarning,"Http:request send failed: "..tostring(v))
end
m(nil,nil)
return false
end
return true
end
local function _getHandler(a,b,c)
c=type(c)=="table"and c or{}
local d=type(a)=="function"and a or _noop
local e=type(b)=="function"and b or function(a,b,c)
if Logger and type(Logger.showWarning)=="function"then
Logger.showWarning("http request got err status = "..tostring(a)..", err = "..tostring(c))
end
end
local f=function(a,b)
if b==nil then
e(0,"","http_request_dispatch_failed")
return
end
local f=b:isSucceed()
local g=b:getResponseData()or""
local h=b:getResponseCode()or 0
if f then
local i=g
if c.dataType=="json"then
local j=_resolveJsonDecoder()
if j==nil then
e(h,g,"cjson_unavailable")
return
end
local k,l=pcall(j,g)
if not k then
e(h,g,"json_decode_error: "..tostring(l))
return
end
i=l
end
d(i)
else
local m=b:getErrorBuffer()or""
e(h,g,m)
end
end
return f
end
function get(a,b,c,d,e,f)
f=type(f)=="table"and f or{}
local g=_getHandler(d,e,f)
return a:request("get",b,c or{},g,f)
end
function post(a,b,c,d,e,f)
f=type(f)=="table"and f or{}
local g=_getHandler(d,e,f)
return a:request("post",b,c or{},g,f)
end
function put(a,b,c,d,e,f)
f=type(f)=="table"and f or{}
local g=_getHandler(d,e,f)
return a:request("put",b,c or{},g,f)
end
function delete(a,b,c,d,e,f)
f=type(f)=="table"and f or{}
local g=_getHandler(d,e,f)
return a:request("delete",b,c or{},g,f)
end
function dispose(a,b)
_sessionEpoch=(_sessionEpoch or 1)+1
if b==true and CCHttpClient and type(CCHttpClient.destroyInstance)=="function"then
pcall(CCHttpClient.destroyInstance,CCHttpClient)
end
end
