module(...,seeall("lib.Class"),package.seeall)
function ctor(a,b,c)
a._csvdata=nil
a.columnNames=nil
a.columnNameForKey=nil
a.dealFuncNames=nil
a._dataTable=nil
a._tableName=c
a:parseCsvData(b)
end
function getTableName(a)
return a._tableName
end
function setCsvData(a,b)
a._csvdata=b
end
function getRowById(a,b)
for c,d in ipairs(a._dataTable)do
if d["id"]==b then
return d
end
end
Logger.showFatal(string.format("csv表%s中没有找到%sID，请找策划",a:getTableName(),b))
return nil
end
function getAllIds(a)
local b={}
for c,d in ipairs(a._dataTable)do
if d["id"]and d["id"]>0 then
table.insert(b,d["id"])
end
end
return b
end
function parseCsvData(a,b)
a._dataTable=a._dataTable or{}
if not b or string.len(b)<2 then
return print(a:getTableName().."的csvdata是空的")
end
a:setCsvData(b)
local c=b
local d=splitCsv1(c,'\n\r')
a:setColName(splitCsv(d[2],",")[1])
a:setDealFunc(splitCsv(d[3],",")[1])
local e=1
local f={}
for g=4,#d,1 do
local h=splitCsv(d[g],",")[1]
f[e]={}
for i=1,#a.columnNames do
local j=a.dealFuncNames[i]
local k=h[i]
if j~=""and j~="0"then
if a[j]==nil then Logger.showFatal(a:getTableName().."表中没有找到解析CSV列的方法‘"..j.."’，请找策划")end
k=a[j](h[i])
else
k=convert(h[i])
end
f[e][a.columnNames[i]]=k
end
e=e+1
end
a._dataTable=f
return f
end
function splitCsv(a,b)
local c=a
local d=0
local e=""
local f=""
local g=1
local h=1
local i={}
i[h]={}
i[h][g]=""
local j=false
while true do
d=d+1
e=string.sub(c,d,d)
f=string.sub(c,d+1,d+1)
if e==','then
if j then
i[h][g]=i[h][g]..e
else
g=g+1
i[h][g]=""
end
elseif e=='"'then
if j then
if f=='"'then
i[h][g]=i[h][g]..e
d=d+1
else
j=false
end
else
j=true
end
elseif e=='\n'then
if j then
i[h][g]=i[h][g]..e
else
h=h+1
g=1
i[h]={}
i[h][g]=""
end
elseif e==""or e==nil then
break
else
i[h][g]=i[h][g]..e
end
end
return i
end
function splitCsv1(a,b)
local c={};
string.gsub(a,'[^'..b..']+',function(a)table.insert(c,a)end);
return c;
end
function setColName(a,b)
a.columnNames={}
for c=1,#b do
local d=tostring(b[c])
a.columnNames[c]=d
end
end
function setDealFunc(a,b)
a.dealFuncNames={}
for c=1,#b do
local d=tostring(b[c])
a.dealFuncNames[c]=d
end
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
function array(a)
if a==nil or a==""then return nil end
local b=split(a,",")
local c={}
for d,e in pairs(b)do
local f=split(e,"|")
if#f==1 then table.insert(c,convert(e))
else
table.insert(c,convert(f))
end
end
return c
end
function split(a,b)
local c={}
local d=1
local e=string.len(b)
while(true)do
local f=string.find(a,b,d)
if(not f)then
local g=table.getn(c)
table.insert(c,g+1,string.sub(a,d))
break
end
local h=string.sub(a,d,f-1)
local i=table.getn(c)
table.insert(c,i+1,h)
d=f+e
end
return c
end
function convert(a)
if a==nil or a==""then return nil end
local b=nil
if type(a)=="table"then
b={}
for c,d in ipairs(a)do
table.insert(b,convert(d))
end
elseif tonumber(a)then
b=tonumber(a)
else
b=a
end
return b
end
