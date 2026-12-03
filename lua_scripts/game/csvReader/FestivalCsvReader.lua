module(...,seeall("game.csvReader.BaseCsvReader"),package.seeall)
function ctor(a,b,c)
super.ctor(a,b,c)
a.version=nil
a.startTime=nil
a.endTime=nil
a.needOpenTime=nil
end
function setVersionData(a,b,c,d,e)
a.version=b
a.startTime=c
a.endTime=d
a.needOpenTime=e
end
