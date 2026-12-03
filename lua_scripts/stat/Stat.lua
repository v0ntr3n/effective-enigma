module(...,package.seeall)
mainSwitch=false
guideSwitch=false
functionSwitch=false
typeNum=1000
TYPE_FUNCTION=1
TYPE_GUIDE=2
function sendStat(a)
if g.isNewPlayer then
g.network:sendNewStatMsg({a})
return
end
if not mainSwitch then return end
local b=getRegionById(a)
if b==TYPE_FUNCTION and functionSwitch==false then
return
elseif b==TYPE_GUIDE and guideSwitch==false then
return
end
g.network:sendStatMsg({a})
end
function getRegionById(a)
if a>typeNum then
return TYPE_GUIDE
else
return TYPE_FUNCTION
end
end
