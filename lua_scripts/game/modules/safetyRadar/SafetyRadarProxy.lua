module(...,seeall("core.BaseProxy"),package.seeall)
function toString(a)
return"SafetyRadarProxy"
end
_ins=nil
function ins(a)
_ins=_ins or a:new()
return _ins
end
function ctor(a)
super.ctor(a)
a.isShowSrUI=CCUserDefault:sharedUserDefault():getBoolForKey("isShowSrUI")
a.isShowCbTips=false
a.isCaptureMsg=false
a.msgs_unused={}
a.method=""
a.callback=nil
a.args={}
end
function openCaptureMsg(a)
a.isCaptureMsg=true
end
function closeCaptureMsg(a)
a.isCaptureMsg=false
end
function insertMsg(a,b)
if#a.msgs_unused>20 then
for c=1,10 do
table.remove(a.msgs_unused,1)
end
end
table.insert(a.msgs_unused,b)
end
function getMsg(a)
return a.msgs_unused
end
function sendMsg(a,b,c)
local d=function(c,d)
g.alertSuspend:showAlert(b..":ok")
if a.isShowCbTips then
g.alertManager:showConfirmAlert(nil,g.util:tableToString(c))
end
end
g.network:sendMsg(b,d,c)
end
function getSrUIVisible(a)
return a.isShowSrUI
end
function setSrUIVisible(a,b)
a.isShowSrUI=b
CCUserDefault:sharedUserDefault():setBoolForKey("isShowSrUI",b)
SafetyRadarWindow=require("game.modules.safetyRadar.SafetyRadarWindow"):show()
end
