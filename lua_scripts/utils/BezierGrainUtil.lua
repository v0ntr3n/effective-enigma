module(...,package.seeall)
function startMotion(a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p)
if b==nil then Logger.showFatal("父级容器为空了")end
if c==nil or c==""then Logger.showFatal("粒子贴图为空了")end
if d==nil or d==0 then Logger.showFatal("粒子没有，还做啥运动")end
if e==nil or e==0 then Logger.showFatal("没有运动时间，怎么运动")end
a.motionMap=a.motionMap or{}
local q=a:_getId()
a.motionMap[q]={}
a.motionMap[q].motionId=q
a.motionMap[q].grainParent=b
a.motionMap[q].grainSource=c
a.motionMap[q].grainNumber=d
a.motionMap[q].motionTime=e
a.motionMap[q].grainDelay=f
a.motionMap[q].beginPoint=g
a.motionMap[q].endPoint=h
a.motionMap[q].conPoint1=i
a.motionMap[q].conPoint2=j
a.motionMap[q].beginScale=k or 1
a.motionMap[q].endScale=l or 0.05
a.motionMap[q].blendMode=m or true
a.motionMap[q].callbackFunc=n
a.motionMap[q].callbackParams=o
a.motionMap[q].timeIndex=1
local r=b:getChildrenCount()+d
local s=0
local t=true
if p==true then t=true
else t=false end
a.motionMap[q].targetArray={}
local u=(k-l)/d
for v=1,d do
local w=k-(v-1)*u
local x=a:_getGrain(c,w,m)
table.insert(a.motionMap[q].targetArray,x)
x:setPosition(g)
if t then s=r-d+v
else s=r-v end
if not x:getParent()then
b:addChild(x,s)
end
end
a:_motionRun(q)
if d>1 then a:_addMotionTimer(q)end
return q
end
function _getId(a)
a.id_index=a.id_index or 0
a.id_index=a.id_index+1
return string.format("%s%d","bezierGrain_",a.id_index)
end
function _getGrain(a,b,c,d)
local e=nil
if type(b)=="string"then
e=ImageView:create()
e:setAnchorPoint(CCPoint(0.5,0.5))
e:loadTexture(b)
else e=b end
e:setScale(c)
if d then
local f=ccBlendFunc:new()
f.src=GL_ONE
f.dst=GL_ONE_MINUS_SRC_COLOR
e:setBlendFunc(f)
end
return e
end
function _motionRun(a,b)
local c=a.motionMap[b]
local d=c.timeIndex
local e=c.targetArray[d]
if(tolua.isnull(e))then
return
end
local f=ccBezierConfig()
f.controlPoint_1=c.conPoint1
f.controlPoint_2=c.conPoint2
f.endPosition=c.endPoint
local g=CCArray:create()
g:addObject(CCBezierTo:create(c.motionTime,f))
g:addObject(CCCallFunc:create(
function()a:_motionRunHandler(e,d,b)end
))
e:runAction(CCSequence:create(g))
end
function _motionRunHandler(a,b,c,d)
local e=a.motionMap[d]
if c==e.grainNumber then
if e["callbackFunc"]then e["callbackFunc"](e["callbackParams"])end
end
a:_clearTarget(b)
end
function _addMotionTimer(a,b)
a:_removeMotionTimer(b)
a.motionMap[b].timeId=g.timerManager:addTimer(a.motionMap[b].grainDelay,function()a:_motionTimerHandler(b)end)
end
function _removeMotionTimer(a,b)
if a.motionMap[b].timeId then
g.timerManager:removeTimer(a.motionMap[b].timeId)
a.motionMap[b].timeId=nil
end
end
function _motionTimerHandler(a,b)
local c=a.motionMap[b]
local d=c.timeIndex+1
if d>c.grainNumber then a:_removeMotionTimer(b)
else
c.timeIndex=d
a:_motionRun(b)
end
end
function _clearTarget(a,b)
if b and not tolua.isnull(b)and b:getParent()then b:removeFromParentAndCleanup(true)end
end
function clearMotionById(a,b)
if a.motionMap==nil or a.motionMap[b]==nil then return end
local c=a.motionMap[b]
a:_removeMotionTimer(b)
if c.targetArray then
for d=#c.targetArray,1,-1 do
a:_clearTarget(c.targetArray[d])
end
end
a.motionMap[b]=nil
end
function clearAll(a)
if a.motionMap==nil then return end
for b in pairs(a.motionMap)do
a:clearMotionById(b)
end
a.motionMap={}
end
