pcall(function()require("game.dbReader.DbSchemaRegistry").installPreloads()end)
module(...,seeall("lib.Class"),package.seeall)
function ctor(a,b)
a._tableName=b.tableName
a._csvTb=require(string.format("csv.%s",a._tableName))
a._allIds={}
local c=1
for d in pairs(a._csvTb.cfg)do
a._allIds[c]=d
c=c+1
end
end
function getConverType(a,b)
local c=a._csvTb.key_index[b]
return a._csvTb.type[c]
end
function getKeyTables(a)
return a._csvTb.key_index
end
function getIdsByConditionStr(a)
return nil
end
function getAllIds(a)
return a._allIds
end
function getRowById(a,b)
local c=a._csvTb.cfg[b]
if not c then
Logger.showFatal(string.format("%s表中没有找到ID，%s。 type(id)="..type(b),a._tableName,tostring(b)))
end
local d={}
for e,f in pairs(a._csvTb.key_index)do
local g=c[f]
if g==""then
g=nil
end
d[e]=g
end
return d
end
function getColumnNames(a)
local b={}
local c=0
for d,e in pairs(a._csvTb.key_index)do
b[c]=d
c=c+1
end
return b
end
