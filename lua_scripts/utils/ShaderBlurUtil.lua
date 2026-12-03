module(...,package.seeall)
function startBlurMotion(a,b,c,d,e,f,g,h,i)
if b==nil then Logger.showFatal("父级容器为空了")end
if c==nil or c==""then Logger.showFatal("不能为空图进行模糊")end
if d==nil or d==0 then Logger.showFatal("没有运动时间，怎么运动")end
a.blurMotionMap=a.blurMotionMap or{}
local j=a:_getId()
a.blurMotionMap[j]={}
a.blurMotionMap[j].blurId=j
a.blurMotionMap[j].blurParent=b
a.blurMotionMap[j].blurSourcePath=c
a.blurMotionMap[j].blurTime=d
a.blurMotionMap[j].blurDelay=e
a.blurMotionMap[j].beginBlurSize=f or 0
a.blurMotionMap[j].endBlurSize=g or 3
a.blurMotionMap[j].callbackFunc=h
a.blurMotionMap[j].callbackParams=i
a.blurMotionMap[j].curBlurSize=curBlurSize or 0
a.blurMotionMap[j].rateSize=(g-f)*e/d
a.blurMotionMap[j].blurSprite=a:_getBlurSprite(c)
b:addNode(a.blurMotionMap[j].blurSprite)
a.blurMotionMap[j].blurSprite:setBlurSize(f)
a:_addBlurMotionTimer(j)
return j,a.blurMotionMap[j].blurSprite
end
function getBlurSprite(a,b,c)
local d=c or 0
local e=a:_getBlurSprite(b)
e:setBlurSize(c)
return e
end
function getBlurSpriteWithTexture(a,b,c)
local d=c or 0
local e=a:_getBlurSpriteWithTexture(b)
e:setBlurSize(c)
return e
end
function clearBlurMotionById(a,b)
if a.blurMotionMap==nil or a.blurMotionMap[b]==nil then return end
a:_removeBlurMotionTimer(b)
a.blurMotionMap[b]=nil
end
function clearAll(a)
if a.blurMotionMap==nil then return end
for b in pairs(a.blurMotionMap)do
a:clearBlurMotionById(b)
end
end
function _getBlurSprite(a,b)
return SpriteBlur:create(b)
end
function _getBlurSpriteWithTexture(a,b)
return SpriteBlur:createWithTexture(b)
end
function _getId(a)
a.id_index=a.id_index or 0
a.id_index=a.id_index+1
return string.format("%s%d","shaderBlur_",a.id_index)
end
function _addBlurMotionTimer(a,b)
a:_removeBlurMotionTimer(b)
a.blurMotionMap[b].timeId=g.timerManager:addTimer(a.blurMotionMap[b].blurDelay,function()a:_blurMotionTimerHandler(b)end)
end
function _removeBlurMotionTimer(a,b)
if a.blurMotionMap[b].timeId then
g.timerManager:removeTimer(a.blurMotionMap[b].timeId)
a.blurMotionMap[b].timeId=nil
end
end
function _blurMotionTimerHandler(a,b)
local c=a.blurMotionMap[b]
local d=c.rateSize
local e=c.curBlurSize+d
local f=c.endBlurSize
if(d>0 and e>=f)or(d<0 and e<=f)then
c.blurSprite:setBlurSize(f)
a:_removeBlurMotionTimer(b)
if c.callbackFunc then c.callbackFunc(c.callbackParams)end
else
c.curBlurSize=e
c.blurSprite:setBlurSize(e)
end
end
