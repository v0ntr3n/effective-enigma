module(...,package.seeall)
function getDecimalFloat(a,b,c)
if type(b)~="number"then return b end
local d=c or 0
if d==0 then return math.floor(b)end
local e="%."..d.."f"
return tonumber(string.format(e,b))
end
motionMap=nil
lastId=0
function numberMotion(a,b)
if b==nil then Logger.showFatal("什么数据都没有做什么特效处理")end
if type(b)~="table"then Logger.showFatal("传入数据格式必须为table")end
if b.label==nil or tolua.isnull(b.label)then Logger.showFatal("变动的label不能为空")end
if b.startNumber==b.endNumber then return end
local c=b.maxScale or 2
a.motionMap=a.motionMap or{}
a:_checkLabel(b.label)
local d=a:_getMotionId()
local e=b.motionSection or 10
if math.abs(b.endNumber-b.startNumber)<e then e=math.floor(math.abs(b.endNumber-b.startNumber))end
local f=math.floor((b.endNumber-b.startNumber)/e)
local g={}
local h=b.startNumber
for i=1,e do
h=h+f
g[i]=h
if i==e then
g[i]=b.endNumber
end
end
a.motionMap[d]={}
a.motionMap[d].motionId=d
a.motionMap[d].label=b.label
a.motionMap[d].maxScale=c
a.motionMap[d].startNumber=b.startNumber
a.motionMap[d].endNumber=b.endNumber
a.motionMap[d].motionTime=b.motionTime or 0.5
a.motionMap[d].motionSection=e
a.motionMap[d].curSection=1
a.motionMap[d].delay=a:getDecimalFloat(b.motionTime/e,3)
a.motionMap[d].numArr=g
a.motionMap[d].strfmt=b.strfmt
a.motionMap[d].callback=b.callback
a.motionMap[d].callbackParams=b.callbackParams
a:_updateLabelText(d,b.startNumber)
a.motionMap[d].timeId=a:_addMotionTimer(d,a.motionMap[d].delay)
a:_labelScaleMotion(d)
return d
end
function _labelScaleMotion(a,b)
local c=a.motionMap[b]
if c==nil or c.label==nil or tolua.isnull(c.label)then return end
local d=c.maxScale
if d==1 then return end
local e=c.motionTime
local f=e*0.6
local g=e*0.4
local h=CCArray:create()
h:addObject(CCScaleTo:create(f,d))
h:addObject(CCScaleTo:create(g,1))
c.label:runAction(CCSequence:create(h))
end
function removeNumberMotion(a,b)
a:_removeMotionTimer(b)
if a.motionMap then
if a.motionMap[b]and a.motionMap[b].label then
if not tolua.isnull(a.motionMap[b].label)then
a.motionMap[b].label:stopAllActions()
a.motionMap[b].label:setScale(1)
end
end
a.motionMap[b]=nil
end
end
function killAllMotions(a)
if(a.motionMap==nil)then return end
for b,c in pairs(a.motionMap)do
a:_removeMotionTimer(b)
if c.label and not tolua.isnull(c.label)then
c.label:stopAllActions()
c.label:setScale(1)
end
end
a.motionMap={}
end
function _checkLabel(a,b)
for c,d in pairs(a.motionMap)do
if d.label==b then
a:removeNumberMotion(c)
break
end
end
end
function _addMotionTimer(a,b,c)
return g.timerManager:addTimer(c,function()a:_motionHandler(b)end)
end
function _removeMotionTimer(a,b)
if a.motionMap==nil or a.motionMap[b]==nil then return end
if a.motionMap[b].timeId then g.timerManager:removeTimer(a.motionMap[b].timeId)end
end
function _motionHandler(a,b)
if a.motionMap==nil or a.motionMap[b]==nil then return end
local c=a.motionMap[b]
a:_updateLabelText(b,c.numArr[c.curSection])
c.curSection=c.curSection+1
if c.curSection>c.motionSection then
if c.callback then c.callback(c.callbackParams)end
a:removeNumberMotion(b)
end
end
function _updateLabelText(a,b,c)
local d=a.motionMap[b].label
if d==nil or tolua.isnull(d)then return end
local e=nil
if a.motionMap[b].strfmt then e=string.format(a.motionMap[b].strfmt,c)
else e=tostring(c)end
d:setText(e)
end
function _getMotionId(a)
a.lastId=a.lastId+1
return string.format("number_motion_%d",a.lastId)
end
