module(...,seeall("ui.BaseUI"),package.seeall)
_originalImg=nil
_percent=0
_barImg=nil
function ctor(a,b,c,d,e,f)
super.ctor(a)
a._percent=0
a._width=0
a._height=0
a._imgInfo={path=b,insertX=c,insertY=d,insertWidth=e,insertHeight=f}
end
function _getOriginalImg(a)
local b=a:_createScale9Sprite(a._imgInfo.path,a._imgInfo.insertX,a._imgInfo.insertY,a._imgInfo.insertWidth,a._imgInfo.insertHeight)
b:setAnchorPoint(ccp(0,0))
return b
end
function setDotWidget(a,b)
a._dotWidget=b
if a._dotWidget then
a._dotWidget:setVisible(false)
end
end
function setBarWidth(a,b)
b=b or 10
a:setBarWidthAndHeight(b,a:getSize().height)
end
function setSize(a,b)
a:setBarSize(b)
end
function getSize(a)
return CCSize(a._width,a._height)
end
function setBarHeight(a,b)
b=b or 10
a:setBarWidthAndHeight(a:getSize().width,b)
end
function setBarWidthAndHeight(a,b,c)
if a._width==b and a._height==c then return end
a._width=b
a._height=c
local d=CCSizeMake(b,c)
local e=a:_getOriginalImg()
e:setContentSize(d)
a:_clearBar()
a._barImg=a:_copyImg(e,a._width,a._height)
a._bar=a:_newProgressBar(a._barImg)
a:addNode(a._bar)
a:setPercent(a._percent)
end
function setBarSize(a,b)
if b==nil then
Logger.showFatal("BaseProgressBar:setBarSize的参数是nil，请检查代码")
return
end
a:setBarWidthAndHeight(b.width,b.height)
end
function setPercent(a,b,c)
if not c then a:_removeTimer()end
a._percent=b
if a._percent<0 then a._percent=0
elseif a._percent>100 then a._percent=100 end
a._bar:stopAllActions()
a._bar:setPercentage(a._percent)
a:_resetDotPos()
end
function setDirection(a,b)
if b==0 then
a._bar:setMidpoint(ccp(0,0))
elseif b==1 then
a._bar:setMidpoint(ccp(1,0))
end
end
function getPercent(a)
return a._percent
end
function motionProgress(a,b,c,d,e)
b=b or 1
c=c or a._percent
d=d or 100
if c<0 then c=0
elseif d>100 then d=100 end
local f=true
if d>c then
f=false
end
a:_removeTimer()
a:setPercent(c,true)
local h=(d-c)/(b*60)
local i=c or 0
local function j()
i=i+h
if f then
if i<d then
d=i
a:_removeTimer()
if e then
e()
end
end
else
if i>d then
d=i
a:_removeTimer()
if e then
e()
end
end
end
a:setPercent(i,true)
end
a._timerId=g.timerManager:addTimer(1/60,j)
end
function _removeTimer(a)
if a._timerId and a._timerId~=-1 then
g.timerManager:removeTimer(a._timerId)
a._timerId=-1
end
end
function createInstance(a)
return Layout:create()
end
function _createScale9Sprite(a,b,c,d,e,f)
local g=CCSprite:create(b)
local h=g:getContentSize()
local i=CCRectMake(0,0,h.width,h.height)
local j=CCRectMake(c,d,e,f)
local k=CCScale9Sprite:create(b,i,j)
return k
end
function _copyImg(a,b,c,d)
local e=CCRenderTexture:create(c,d);
b:retain()
e:beginWithClear(0,0,0,0)
b:visit()
e:endToLua()
if ax and ax.Director and ax.Director:getInstance():getRenderer()then ax.Director:getInstance():getRenderer():render()end
b:release()
local f=CCSprite:createWithTexture(e:getSprite():getTexture())
f:setFlipY(true)
return f
end
function _newProgressBar(a,b)
local c=nil
c=CCProgressTimer:create(b)
c:setType(kCCProgressTimerTypeBar)
c:setMidpoint(ccp(0,0))
c:setBarChangeRate(ccp(1,0))
c:setAnchorPoint(ccp(0,0))
return c
end
function _clearBar(a)
if a._bar then
a._bar:stopAllActions()
if a._bar:getParent()then
a._bar:removeFromParentAndCleanup(true)
end
end
end
function resetDotPos(a)
a:_resetDotPos()
end
function _resetDotPos(a)
if a._dotWidget and a._dotWidget:getParent()then
if a._percent==0 then
a._dotWidget:setVisible(false)
return
end
a._dotWidget:setVisible(true)
local b=a._bar
local c,d=b:getPosition()
local e=b:getParent():convertToWorldSpace(ccp(c,d))
e=a._dotWidget:getParent():convertToNodeSpace(e)
a._dotWidget:setPositionX(e.x+a._width*a._percent/100)
end
end
function dispose(a)
a:_removeTimer()
a:_clearBar()
super.dispose(a)
end
