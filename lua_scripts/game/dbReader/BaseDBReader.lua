module(...,seeall("lib.Class"),package.seeall)
DbControllor=require("game.dbReader.DbControllor")
SecurityInt=require("game.struct.security.SecurityInt")
ServerCsvLuaReader=require("game.dbReader.serverCsvLuaReader.ServerCsvLuaReader")
columnNames=nil
columnNameForKey=nil
cacheMap=nil
dealFuncNames=nil
encryptKeyMap=nil
is_encryptKeyMap_ok=nil
local function isServerMode()
return(_G.IS_SERVER and not _G.IS_CLIENTTEST)and true or false
end
local function copyArray(a)
local b={}
if a then
for c=1,#a do b[c]=a[c]end
end
return b
end
local function pushBucket(a,b,c)
local d=a[b]
if not d then d={};a[b]=d end
d[#d+1]=c
end
local function compareIdsAsc(a,b)
if type(a)=="number"and type(b)=="number"then return a<b end
local c,d=tonumber(a),tonumber(b)
if c~=nil and d~=nil and c~=d then return c<d end
return tostring(a)<tostring(b)
end
local function serializeForLike(a,b)
if a==nil then return""end
local c=type(a)
if c=="string"then return a end
if c~="table"then return tostring(a)end
local d=(b or 0)+1
if d>4 then return""end
local e={}
if#a>0 then
for f=1,#a do e[#e+1]=serializeForLike(a[f],d)end
else
for g,h in pairs(a)do e[#e+1]=tostring(g).."|"..serializeForLike(h,d)end
end
return table.concat(e,(d==1)and","or"|")
end
local LUA_MAGIC={
["^"]="%^",["$"]="%$",["("]="%(",[")"]="%)",["%"]="%%",
["."]="%.",["["]="%[",["]"]="%]",["*"]="%*",["+"]="%+",["-"]="%-",["?"]="%?",
}
local function sqlLikeToPattern(a)
local b=string.lower(tostring(a or""))
local c={"^"}
for d=1,#b do
local e=string.sub(b,d,d)
c[#c+1]=(e=="%"and".*")or(e=="_"and".")or LUA_MAGIC[e]or e
end
c[#c+1]="$"
return table.concat(c)
end
local function evalEq(a,b)
if a==nil or b==nil then return a==b end
if a==b then return true end
local c,d=tonumber(b),tonumber(a)
if c~=nil and d~=nil then return d==c end
return tostring(a)==tostring(b)
end
local function evalCmp(a,b,c)
if a=="="or a=="=="then return evalEq(b,c)end
if a=="!="or a=="<>"then return not evalEq(b,c)end
if b==nil or c==nil then return false end
local d,e=tonumber(b),tonumber(c)
if d==nil or e==nil then d,e=tostring(b),tostring(c)end
if a=="<"then return d<e end
if a=="<="then return d<=e end
if a==">"then return d>e end
if a==">="then return d>=e end
return false
end
local SQL_KEYWORDS={AND=true,OR=true,NOT=true,LIKE=true,IS=true,NULL=true}
local function tokenizeCondition(a)
local b,c,d={},1,#a
while c<=d do
local e=string.sub(a,c,c)
if string.match(e,"%s")then
c=c+1
elseif e=="("or e==")"then
b[#b+1]={kind=e}
c=c+1
elseif e=='"'or e=="'"then
local f,g=c+1,{}
while f<=d do
local h=string.sub(a,f,f)
if h==e then
if string.sub(a,f+1,f+1)==e then g[#g+1]=e;f=f+2
else f=f+1;break end
else
g[#g+1]=h;f=f+1
end
end
b[#b+1]={kind="VAL",val=table.concat(g)}
c=f
else
local i=string.sub(a,c,c+1)
if i=="=="or i=="!="or i=="<>"or i=="<="or i==">="then
b[#b+1]={kind="OP",val=i};c=c+2
elseif e=="="or e=="<"or e==">"then
b[#b+1]={kind="OP",val=e};c=c+1
else
local j,k,l=string.find(a,"^([%w_%+%-%.%%]+)",c)
if not j then return nil end
local m=string.upper(l)
if SQL_KEYWORDS[m]then b[#b+1]={kind=m}
elseif tonumber(l)~=nil then b[#b+1]={kind="VAL",val=l}
else b[#b+1]={kind="IDENT",val=l}end
c=k+1
end
end
end
return b
end
local function parseConditionAst(a)
local b=tokenizeCondition(a)
if not b or#b==0 then return nil end
local c,d=1,nil
local function e()return b[c]end
local function f()local a=b[c];c=c+1;return a end
local function g()
local a=e()
if not a then return nil end
if a.kind=="NOT"then
f()
local h=g()
return h and{kind="NOT",expr=h}or nil
elseif a.kind=="("then
f()
local i=d()
local j=f()
return(i and j and j.kind==")")and i or nil
elseif a.kind=="IDENT"or a.kind=="VAL"then
local k=f().val
local l=e()
if not l then return nil end
if l.kind=="OP"then
local m=f().val
local n=f()
if not n or(n.kind~="VAL"and n.kind~="IDENT"and n.kind~="NULL")then return nil end
return{kind="CMP",col=k,op=m,val=(n.kind~="NULL")and n.val or nil}
elseif l.kind=="LIKE"or(l.kind=="NOT"and b[c+1]and b[c+1].kind=="LIKE")then
local o=(l.kind=="NOT")
if o then f()end
f()
local p=f()
return p and{kind="LIKE",col=k,pat=sqlLikeToPattern(p.val),negated=o}or nil
elseif l.kind=="IS"then
f()
local q=false
if e()and e().kind=="NOT"then f();q=true end
local r=f()
return(r and r.kind=="NULL")and{kind="IS_NULL",col=k,negated=q}or nil
end
end
return nil
end
local function h()
local a=g()
while a and e()and e().kind=="AND"do
f()
local b=g()
if not b then return nil end
a={kind="AND",left=a,right=b}
end
return a
end
d=function()
local a=h()
while a and e()and e().kind=="OR"do
f()
local b=h()
if not b then return nil end
a={kind="OR",left=a,right=b}
end
return a
end
local i=d()
return(i and c>#b)and i or nil
end
local function evalAstOnRow(a,b,c)
local d=a.kind
if d=="CMP"then
local e=(a.col=="id"and b[a.col]==nil)and c or b[a.col]
return evalCmp(a.op,e,a.val)
elseif d=="LIKE"then
local f=b[a.col]
if f==nil then return a.negated end
local g=(string.find(string.lower(serializeForLike(f,0)),a.pat)~=nil)
return a.negated and(not g)or g
elseif d=="IS_NULL"then
local h=(b[a.col]==nil or b[a.col]=="")
return a.negated and(not h)or h
elseif d=="NOT"then
return not evalAstOnRow(a.expr,b,c)
elseif d=="AND"then
return evalAstOnRow(a.left,b,c)and evalAstOnRow(a.right,b,c)
elseif d=="OR"then
return evalAstOnRow(a.left,b,c)or evalAstOnRow(a.right,b,c)
end
return false
end
function ctor(a,...)
super.ctor(a,...)
a._dataTable=nil
a.columnNames=nil
a.columnNameForKey=nil
a.cacheMap=nil
a.dealFuncNames=nil
a._isInited=false
a._backendMode=nil
a._allIds=nil
a._singletonId=nil
a._fieldIndex=nil
a._condCache=nil
if not isServerMode()then
a._dbControllor=DbControllor:ins()
end
a.encryptKeyMap={}
a.is_encryptKeyMap_ok=nil
end
function attr_map(a)
local b={}
if not a or a==""then return b end
for c in string.gmatch(a,"[^~]+")do
for d,e in string.gmatch(c,"(%w+)|(%w+)")do
b[tonumber(d)]=tonumber(e)
end
end
return b
end
function array_1(a)
local b={}
if not a or a==""then return b end
for c in string.gmatch(a,"[^~]+")do
table.insert(b,tonumber(c))
end
return b
end
function array_2(a)
local b={}
if not a or a==""then return b end
for c in string.gmatch(a,"[^,]+")do
local d={}
for e in string.gmatch(c,"[^|]+")do
table.insert(d,e)
end
table.insert(b,(#d==1)and convert(d[1])or convert(d))
end
return b
end
function script(a)
if not a or a==""then return nil end
return(loadstring or load)(a)
end
function array(a)
if a==nil or a==""then return{}end
local b=split(a,",")
local c={}
for d,e in ipairs(b)do
if e~=""then
local f=split(e,"|")
if#f==1 then
table.insert(c,convert(e))
else
table.insert(c,convert(f))
end
end
end
return c
end
function array3(a)
if a==nil or a==""then return nil end
local b=split(a,";")
local c={}
for d,e in pairs(b)do
table.insert(c,array(e))
end
return c
end
function array2(a)
if a==nil or a==""then return{}end
local b=split(a,",")
local c={}
for d,e in pairs(b)do
table.insert(c,convert(split(e,"|")))
end
return c
end
function split(a,b)
local c,d,e={},1,string.len(b)
while true do
local f=string.find(a,b,d)
if not f then
c[#c+1]=string.sub(a,d)
break
end
c[#c+1]=string.sub(a,d,f-1)
d=f+e
end
return c
end
function convert(a)
if a==nil or a==""then return nil end
if type(a)=="table"then
local b={}
for c,d in ipairs(a)do
table.insert(b,convert(d))
end
return b
end
return tonumber(a)or a
end
function getTable(a)
local b=isServerMode()
if a._backendMode~=nil and a._backendMode~=b then
a._dataTable=nil
a._isInited=false
a.cacheMap=nil
a._allIds=nil
a._singletonId=nil
a._fieldIndex=nil
a._condCache=nil
a.encryptKeyMap={}
a.is_encryptKeyMap_ok=nil
end
a._backendMode=b
local c=a:getDBNameConfig()
if b then
if a._dataTable then return a._dataTable end
a._dataTable=ServerCsvLuaReader:new(c)
if a._dataTable==nil then
Logger.showFatal(string.format("数据表没有找到:%s.%s",c.databaseName,c.tableName))
return nil
end
a.columnNames=a._dataTable:getColumnNames()
a.columnNameForKey=a._dataTable:getKeyTables()
a._isInited=true
if a:isCacheData()then a.cacheMap=a.cacheMap or{}end
return a._dataTable
else
a._dbControllor=a._dbControllor or DbControllor:ins()
local d=a._dbControllor:getTable(c.databaseName,c.tableName)
if not a._isInited then
a._isInited=true
a:initColNameAndDealFunc(d)
if a:isCacheData()then a.cacheMap=a.cacheMap or{}end
end
return d
end
end
function initColNameAndDealFunc(a,b)
local c=b or a:getTable()
local d=tolua.cast(c:getColumnName(),"CCArray")
a.columnNames={}
a.columnNameForKey={}
a.dealFuncNames={}
local e={order_="order",index_="index",limit_="limit"}
for f=0,d:count()-1 do
local g=tolua.cast(d:objectAtIndex(f),"CCString"):getCString()
g=e[g]or g
if g~="babeltime"then
a.columnNames[f]=g
a.columnNameForKey[g]=f
a.dealFuncNames[f]=""
end
end
local h=tolua.cast(c:getRowById("0"),"CCArray")
local i=h:count()-1
for j=1,i do
a.dealFuncNames[j]=tolua.cast(h:objectAtIndex(j),"CCString"):getCString()
end
local k=split(tolua.cast(h:objectAtIndex(i),"CCString"):getCString(),"\\~")
local l=split(k[1],",")
local m=split(k[2],",")
if#l~=#m then
print("error : nameLeng ~= dealLeng")
end
local n=#a.columnNames
for o=1,#l do
local p=e[l[o]]or l[o]
local q=n+o
a.columnNames[q]=p
a.columnNameForKey[p]=q
a.dealFuncNames[q]=m[o]
end
end
function cacheData(a,b,c)
if a:isCacheData()and b~=nil and c~=nil then
a.cacheMap=a.cacheMap or{}
a.cacheMap[b]=c
end
end
function clearCacheData(a)
a.cacheMap=a:isCacheData()and{}or nil
a._fieldIndex=nil
a._condCache=nil
a._singletonId=nil
end
function getOriginalDataFromCacheById(a,b)
if not a.cacheMap or b==nil then return nil end
local c=a.cacheMap[b]
if c==nil then
local d=tonumber(b)
if d~=nil then c=a.cacheMap[d]end
end
return c
end
function getRowById(a,b,c)
if b==nil then
Logger.showFatal(a:getDBNameConfig().tableName.."表中没有找到记录，记录id是：nil")
return
end
if not c and tonumber(b)==0 then
Logger.showFatal("别闹，你外部获取ID为0的记录干啥用？表名是："..a:getDBNameConfig().tableName)
return
end
local d=a:getOriginalDataFromCacheById(b)
local e={}
if d~=nil then
a:setReocrdMetatable(e,d)
return e
end
local f=a:createCache(b)
if f==nil then return nil end
a:cacheData(b,f)
a:setReocrdMetatable(e,f)
return e
end
function createCache(a,b)
local c=a:getTable()
if c==nil then return nil end
if isServerMode()then
local d=b
if c._csvTb and c._csvTb.cfg and c._csvTb.cfg[d]==nil then
local e=tonumber(b)
if e~=nil and c._csvTb.cfg[e]~=nil then d=e
elseif type(b)=="number"and c._csvTb.cfg[tostring(b)]~=nil then d=tostring(b)end
end
local f=c:getRowById(d)
if f==nil then return nil end
local g=clone(f,false)
for h,i in pairs(g)do
if c:getConverType(h)=="script"then
g[h]=a.script(i,d)
end
end
return g
else
local j=tolua.cast(c:getRowById(b),"CCArray")
if j==nil then
Logger.showFatal(a:getDBNameConfig().tableName.."表中没有找到记录，记录id是："..tostring(b))
return nil
end
local function k(c,d)
d=string.gsub(d,"\\~",",")
local e=a.dealFuncNames[c]
if e and e~=""and e~="0"then
if a[e]==nil then
Logger.showFatal(a:getDBNameConfig().tableName.."表中没有找到解析CSV列的方法‘"..e.."’，请找策划")
end
return a[e](d,b)
end
local f=convert(d)
if a:isEncryptNumber()and type(f)=="number"then
a:updateEncryptKeyMap(c)
f=a:encryptNumber(f)
end
return f
end
local l={}
local m=j:count()
for n=0,m-2 do
l[n]=k(n,tolua.cast(j:objectAtIndex(n),"CCString"):getCString())
end
local o=split(tolua.cast(j:objectAtIndex(m-1),"CCString"):getCString(),",")
local p=m-2
for q=1,#o do
l[p+q]=k(p+q,o[q])
end
a.is_encryptKeyMap_ok=true
return l
end
end
function isEncryptNumber(a)
return false
end
function updateEncryptKeyMap(a,b)
if a.is_encryptKeyMap_ok==true then return end
a.encryptKeyMap[a.columnNames[b]]=true
end
function encryptNumber(a,b)
local c=SecurityInt:new()
c:setValue(b)
return c
end
function recordCopyValue(a,b,c)
if isServerMode()then
for d,e in pairs(c)do b[d]=e end
else
for f=0,#a.columnNames do b[a.columnNames[f]]=c[f]end
end
end
function setReocrdMetatable(a,b,c)
if not isServerMode()and a:isEncryptNumber()then
setmetatable(b,{
__index=function(b,d)
local e=a.columnNameForKey[d]
if e==nil then return nil end
return a.encryptKeyMap[d]and c[e]:getValue()or c[e]
end,
})
else
a:recordCopyValue(b,c)
end
end
function checkHasId(a,b)
if b==nil then
Logger.showFatal(a:getDBNameConfig().tableName.."表中没有找到记录，记录id是：nil")
return false
end
if tonumber(b)==0 then return false end
if a:getOriginalDataFromCacheById(b)~=nil then
a:getTable()
return true
end
local c=a:getTable()
if c==nil then return false end
if isServerMode()then
if c._csvTb and c._csvTb.cfg~=nil then
if c._csvTb.cfg[b]~=nil then return true end
local d=tonumber(b)
if d~=nil and c._csvTb.cfg[d]~=nil then return true end
return(type(b)=="number"and c._csvTb.cfg[tostring(b)]~=nil)or false
end
local e,f=pcall(c.getRowById,c,b)
return(e and f~=nil)and true or false
else
return tolua.cast(c:getRowById(b),"CCArray")~=nil
end
end
local function ensureColumnIndex(a,b)
a._fieldIndex=a._fieldIndex or{}
if a._fieldIndex[b]then return a._fieldIndex[b]end
local c,d,e={},{},{}
local f=a:getAllIds()
for g=1,#f do
local h=f[g]
local i=a:getRowById(h)
if i~=nil then
local j=i[b]
if j==nil or j==""then
e[#e+1]=h
if j==""then pushBucket(d,"",h)end
elseif type(j)=="number"then
pushBucket(c,j,h)
else
pushBucket(d,tostring(j),h)
local k=tonumber(j)
if k~=nil then pushBucket(c,k,h)end
end
end
end
local l={numBuckets=c,strBuckets=d,nilBucket=e}
if a:isCacheData()then a._fieldIndex[b]=l end
return l
end
local function lookupIndexedBucket(a,b,c)
if b=="id"then
if c==nil or tonumber(c)==0 then return{}end
local d=tonumber(c)or c
if a:checkHasId(d)then return{d}end
if d~=c and a:checkHasId(c)then return{c}end
return{}
end
local e=ensureColumnIndex(a,b)
if c==nil then return e.nilBucket end
if type(c)=="number"then
return e.numBuckets[c]or e.strBuckets[tostring(c)]or{}
end
local f=tonumber(c)
if f~=nil and e.numBuckets[f]~=nil then return e.numBuckets[f]end
return e.strBuckets[tostring(c)]or{}
end
local function evalServerConditionIds(a,b)
if a._condCache and a._condCache[b]then
return copyArray(a._condCache[b])
end
local c=string.match(b,"^%s*(.-)%s*$")
local d,e=string.match(c,'^([%w_]+)%s*[!<>]=?%s*"?\'?([^"\'%s]+)"?\'?$')
if d=="id"and tonumber(e)==0 and(string.find(c,"!=",1,true)or string.find(c,"<>",1,true))then
return copyArray(a:getAllIds())
end
local f,g=string.match(c,'^([%w_]+)%s*==?%s*"([^"]*)"$')
if not f then f,g=string.match(c,"^([%w_]+)%s*==?%s*'([^']*)'$")end
if not f then f,g=string.match(c,"^([%w_]+)%s*==?%s*([%+%-]?%d+%.?%d*)$")end
if f and not SQL_KEYWORDS[string.upper(f)]then
local h=copyArray(lookupIndexedBucket(a,f,g))
if a:isCacheData()then a._condCache=a._condCache or{};a._condCache[b]=h end
return copyArray(h)
end
local i=parseConditionAst(c)
if not i then
Logger.showTrace(a:getDBNameConfig().tableName.."表中无法解析查询条件："..tostring(b))
return{}
end
local j
if i.kind=="AND"and i.left.kind=="CMP"and(i.left.op=="="or i.left.op=="==")then
j=lookupIndexedBucket(a,i.left.col,i.left.val)
i=i.right
elseif i.kind=="CMP"and(i.op=="="or i.op=="==")then
local k=copyArray(lookupIndexedBucket(a,i.col,i.val))
if a:isCacheData()then a._condCache=a._condCache or{};a._condCache[b]=k end
return copyArray(k)
else
j=a:getAllIds()
end
local l={}
for m=1,#j do
local n=j[m]
local o=a:getRowById(n)
if o~=nil and evalAstOnRow(i,o,n)then l[#l+1]=n end
end
if a:isCacheData()then a._condCache=a._condCache or{};a._condCache[b]=l end
return copyArray(l)
end
function getIdsByConditionStr(a,b)
if b==nil or b==""then
Logger.showFatal("conditionStr不能为nil或空字符串，查询失败")
return nil
end
local c=a:getTable()
if isServerMode()then
return c and evalServerConditionIds(a,b)or{}
end
local d=tolua.cast(c:getIdsByConditionStr(b),"CCArray")
local e={}
if d==nil then
Logger.showFatal(a:getDBNameConfig().tableName.."表中没有找到记录，查询条件是："..b)
return e
end
for f=0,d:count()-1 do
e[#e+1]=tonumber(tolua.cast(d:objectAtIndex(f),"CCString"):getCString())
end
return e
end
function getAllIds(a)
a:getTable()
if a._allIds==nil then
if isServerMode()then
a._allIds=copyArray(a._dataTable and a._dataTable:getAllIds()or{})
else
a._allIds=a:getIdsByConditionStr('id != "0"')or{}
end
table.sort(a._allIds,compareIdsAsc)
end
return a._allIds
end
function getValueByIdAndKey(a,b,c)
a:getTable()
if c==nil then
Logger.showFatal(a:getDBNameConfig().tableName.."表中没有找到字段：nil")
return nil
end
if not isServerMode()and a.columnNameForKey[c]==nil then
local d=a:getDBNameConfig().tableName..lang("translate_55")..c
Logger.showFatal(d)
return d
end
local e=a:getRowById(b)
return e and e[c]or nil
end
function whereEq(a,b,c)
if b==nil then return{},{}end
a:getTable()
local d=copyArray(lookupIndexedBucket(a,b,c))
local e={}
for f=1,#d do
local g=a:getRowById(d[f])
if g~=nil then e[#e+1]=g end
end
return e,d
end
function whereEqIds(a,b,c)
if b==nil then return{}end
a:getTable()
return copyArray(lookupIndexedBucket(a,b,c))
end
function findFirst(a,b,c)
if b==nil then return nil,nil end
a:getTable()
local d=lookupIndexedBucket(a,b,c)[1]
if d==nil then return nil,nil end
return a:getRowById(d),d
end
function getField(a,b,c,d)
if b==nil or c==nil then return d end
a:getTable()
if not a:checkHasId(b)then return d end
if a.getRowById==getRowById then
local e=a:getOriginalDataFromCacheById(b)
if e~=nil then
if isServerMode()then
local f=e[c]
return(f~=nil)and f or d
end
local g=a.columnNameForKey and a.columnNameForKey[c]
if g~=nil and e[g]~=nil then
return(a:isEncryptNumber()and a.encryptKeyMap[c])and e[g]:getValue()or e[g]
end
return d
end
end
local h=a:getRowById(b)
if h==nil or h[c]==nil then return d end
return h[c]
end
function getSingletonField(a,b,c)
if b==nil then return c end
local d=a._id or a._singletonId
if d==nil then
d=a:checkHasId(1)and 1 or(a:getAllIds()[1]or nil)
a._singletonId=d
end
if d==nil then return c end
return a:getField(d,b,c)
end
function isCacheData(a)
return true
end
function getDBNameConfig(a)
Logger.showFatal("BaseDBReader的getDBNameConfig必须自己重写")
end
