module(...,seeall("lib.Class"),package.seeall)
function new(a,...)
if _ins~=nil then Logger.showFatal("DbControllor 是一个单例，不能手动初始化")end
return super.new(a,...)
end
_ins=nil
function ins(a)
_ins=_ins or a:new()
return _ins
end
function ctor(a)
a._tbMap={}
super.ctor(a)
end
function clearAllTb(a)
a._tbMap={}
CConfigurationManager:sharedConfigurationManager(true)
end
function getTable(a,b,c)
local d=string.format("%s_%s",b,c)
local e=a._tbMap[d]
if e then
return e
end
e=CConfigurationManager:sharedConfigurationManager(false):getTable(string.format("database/%s.db",b),c)
if e==nil then
a:clearAllTb()
e=CConfigurationManager:sharedConfigurationManager(false):getTable(string.format("database/%s.db",b),c)
if e==nil then
Logger.showFatal(string.format("数据表没有找到:%s.%s",b,c))
return nil
end
if g.isDebug then
g.alertSuspend:showAlert("清理了一波数据库")
end
end
a._tbMap[d]=e
return e
end
