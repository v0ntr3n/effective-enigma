module(...,package.seeall)
Code_NetWork_Error=0
Code_WebClient_Error=-1
Code_Version_Error=-2
Code_Unkown_ErrorId=-3
Code_Update_None=1
Code_Update_Base=2
Code_Update_Script=3
function compareVersion(a,b,c)
v1=g.util:splitBy(b,"[^%.]+")
v2=g.util:splitBy(c,"[^%.]+")
if#v1~=#v2 then
Logger.showFatal("version1:%s, version2:%s not same type",v1,v2)
return nil
end
for d=1,#v1 do
if tonumber(v1[d])>tonumber(v2[d])then
return 1
elseif tonumber(v1[d])<tonumber(v2[d])then
return-1
end
end
return 0
end
function getCheckStat(a,b,c)
Logger.showDebug("getCheckStat")
local d=c:getResponseData()
local e=c:getResponseCode()
local f=Code_NetWork_Error
local g=nil
if(e~=200)then
f=Code_NetWork_Error
Logger.showFatal(string.format("网络返回retCode: %d，请检查网络",e))
elseif type(d)=="string"and string.len(d)>0 then
g=cjson.decode(d)
if(next(g)==nil)then
f=Code_WebClient_Error
else
f=a:parseVersionData(g)
end
else
f=Code_WebClient_Error
end
return f,g
end
function parseVersionData(a,b)
if g and g.util and type(g.util.tableToString)=="function"then
print("in parseVersionData",g.util:tableToString(b))
end
local c
Logger.showDebug(b)
if(b.base and next(b.base)~=nil and b.base.is_force==1)then
Logger.showDebug("need update package!")
c=Code_Update_Base
elseif(b.script and next(b.script)~=nil)then
Logger.showDebug("need update resources!")
c=Code_Update_Script
elseif(b.error_id)then
if(b.error_id==200)then
Logger.showDebug("need not update resources!")
c=Code_Update_None
elseif(b.error_id==400)then
c=Code_Version_Error
Logger.showFatal("web端没有平台相关信息")
elseif(b.error_id==401)then
c=Code_Version_Error
Logger.showFatal("客户端的底包版本号不在Web端的DB中 超过了Web端的最大packageVersion")
elseif(b.error_id==402)then
c=Code_Version_Error
Logger.showFatal("客户端的脚本版本号不在Web端的DB中 超过了Web端的最大scriptVersion")
else
c=Code_Unkown_ErrorId
Logger.showFatal("Web端的返回ErrorId 未知")
end
else
c=Code_WebClient_Error
Logger.showFatal("error: 请求出错或者 Web端出错，返回参数格式不对 error_id == %d",c)
end
return c
end
function getWebSign(a,b)
local c={}
local d=""
for e in pairs(b)do
table.insert(c,e)
end
table.sort(c)
for f,g in ipairs(c)do
d=d..g.."="..b[g]
end
local h="2A0ce68806G8aJ58Mo6_vnsg2@OmZHv"
d=string.format("%s%s",d,h)
return CCCrypto:md5(d,#d,false)
end
function createParaString(a,b)
local c=a:getWebSign(b)
b.sign=c
local d=""
for e,f in pairs(b)do
d=d.."&"..e.."="..f
end
d=string.sub(d,2)
return d
end
