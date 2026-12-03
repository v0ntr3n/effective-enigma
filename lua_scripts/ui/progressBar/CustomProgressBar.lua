module(...,seeall("ui.BaseUI"),package.seeall)
function ctor(a,b,c,d,e)
super.ctor(a)
a._percent=0
a._width=d
a._height=e
a._clipPanel=Layout:create()
a._clipPanel:setClippingEnabled(true)
a:addChild(a._clipPanel)
a._clipPanel:addChild(b)
b:setPosition(ccp(d/2,e/2))
a._light=c
a:addChild(a._light)
a:setPercent(0)
end
function setPercent(a,b)
a._percent=b
local c=a._width*b/100
a._clipPanel:setSize(CCSizeMake(c,a._height))
a._light:setPosition(ccp(c,a._height*0.5))
end
function getPercent(a)
return a._percent
end
function createInstance(a)
return Layout:create()
end
function motionProgress(a,b,c,d)
b=b or 1
c=c or a._percent
d=d or 100
if c<0 then c=0
elseif d>100 then d=100 end
a:_removeTimer()
a:setPercent(c,true)
local e=(d-c)/(b*60)
local f=c or 0
local function h()
f=f+e
if f>d then
d=f
a:_removeTimer()
end
a:setPercent(f,true)
end
a._timerId=g.timerManager:addTimer(1/60,h)
end
function _removeTimer(a)
if a._timerId and a._timerId~=-1 then
g.timerManager:removeTimer(a._timerId)
a._timerId=-1
end
end
function dispose(a)
a:_removeTimer()
super.dispose(a)
end
