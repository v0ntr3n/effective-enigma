module(...,seeall("game.dbReader.BaseDBReader"),package.seeall)
function initTimeTable(a)
a.timeTb={}
for b=1,2 do
local c=a:getRowById(b)
table.insert(a.timeTb,g.timeUtil:getSecondByStr(c.start_time))
end
end
function getNowConfig(a,b)
if not a.timeTb then
a:initTimeTable()
end
local c=b-g.timeUtil:getToday0AmTimeStamp(b)
local d=2
if a.timeTb[1]>c and c<a.timeTb[2]then
d=1
end
return a:getRowById(d)
end
function initTimeTable_TM(a)
a.timeTb_TM={}
for b=3,4 do
local c=a:getRowById(b)
table.insert(a.timeTb_TM,g.timeUtil:getSecondByStr(c.start_time))
end
end
function getNowConfig_TM(a,b)
if not a.timeTb_TM then
a:initTimeTable_TM()
end
local c=b-g.timeUtil:getToday0AmTimeStamp(b)
local d=4
if a.timeTb_TM[1]>c and c<a.timeTb_TM[2]then
d=3
end
return a:getRowById(d)
end
function getDBNameConfig(a)
return{databaseName="common",tableName="mainTown_scene"}
end
