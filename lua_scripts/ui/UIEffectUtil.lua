module(...,seeall("lib.Class"),package.seeall)
_M=getfenv(1)
FrameRate=60
local function _toArray(a)
local b=CCArray:create()
for c,d in ipairs(a)do
if d then b:addObject(d)end
end
return b
end
local function _playArmatureCore(a,b,c,d,e,f,g,h,i,j,k,l)
if not a and tolua.isnull(f)then return end
c=c or b
j=j or 1
local m=CCArmature:create(b)
m:setScale(j)
if k then m:setScaleX(k)end
if l then m:setScaleY(l)end
m:setPosition(d)
if g then
f:addNode(m,g)
else
f:addNode(m)
end
m:setVisible(false)
local n=m:getAnimation()
n:setMovementEventCallFunc(function(b,c)
if tonumber(c)==1 then
if h then h()end
if a then m:removeFromParentAndCleanup(true)end
end
end)
local function o()
m:setVisible(true)
if a then
n:play(c,-1,-1,0)
else
n:play(c)
end
if i then i()end
end
if e>0 then
m:runAction(CCSequence:create(_toArray({
CCDelayTime:create(e/FrameRate),
CCCallFunc:create(o),
})))
else
o()
end
return m
end
function playArmature(a,b,c,d,e,f,g,h,i,j,k,l)
return _playArmatureCore(false,b,c,d,e,f,g,h,i,j,k,l)
end
function playArmatureOnce(a,b,c,d,e,f,g,h,i,j,k,l)
return _playArmatureCore(true,b,c,d,e,f,g,h,i,j,k,l)
end
local function _runDelayedVisibleSeq(a,b,c,d,e,f)
if c then a:setVisible(false)end
local g=CCArray:create()
if not d or(b and b>0)then
g:addObject(CCDelayTime:create(b/FrameRate))
end
g:addObject(CCCallFunc:create(function()
if e then e()end
a:setVisible(true)
end))
for h,i in ipairs(f or{})do
if i then g:addObject(i)end
end
return CCSequence:create(g)
end
function playScaleToAndFadeIn(a,b,c,d,e,f,g)
b:setScale(e or 1)
if b.setOpacity then b:setOpacity(0)end
local h=(d-c)/FrameRate
local i=_runDelayedVisibleSeq(b,c,true,false,function()
if g then g()end
b:runAction(CCSpawn:createWithTwoActions(CCFadeIn:create(h),CCScaleTo:create(h,f or 1)))
end)
b:runAction(i)
end
function playScaleToAndFadeInThenScaleTo(a,b,c,d,e,f,g,h,i)
b:setScale(e or 1)
if b.setOpacity then b:setOpacity(0)end
local j=(d-c)/FrameRate
local k=(g-d)/FrameRate
local l=_runDelayedVisibleSeq(b,c,true,false,function()
if i then i()end
b:runAction(CCSequence:create(_toArray({
CCSpawn:createWithTwoActions(CCFadeIn:create(j),CCScaleTo:create(j,f or 1)),
CCScaleTo:create(k,h or 1),
})))
end)
b:runAction(l)
end
function playScaleToAndFadeOutThenScaleTo(a,b,c,d,e,f,g,h,i)
b:setScale(e or 1)
local j=(d-c)/FrameRate
local k=(g-d)/FrameRate
b:runAction(CCSequence:create(_toArray({
CCDelayTime:create(c/FrameRate),
CCCallFunc:create(function()
if i then i()end
b:runAction(CCSequence:create(_toArray({
CCScaleTo:create(j,f or 1),
CCSpawn:createWithTwoActions(CCFadeOut:create(j),CCScaleTo:create(k,h or 1)),
CCCallFunc:create(function()b:setVisible(false)end),
})))
end),
})))
end
function playFadeIn(a,b,c,d,e,f)
if b.setOpacity then b:setOpacity(0)end
local g=(d-c)/FrameRate
b:runAction(_runDelayedVisibleSeq(b,c,true,false,function()
if f then f()end
b:setVisible(true)
b:runAction(CCFadeIn:create(g))
end,{e and CCCallFunc:create(e)or nil}))
end
function playFadeOut(a,b,c,d,e,f)
local g=(d-c)/FrameRate
b:runAction(_runDelayedVisibleSeq(b,c,true,false,function()
if f then f()end
b:setVisible(true)
b:runAction(CCFadeOut:create(g))
end,{e and CCCallFunc:create(e)or nil}))
end
function playMoveTo(a,b,c,d,e,f,g)
b:runAction(_runDelayedVisibleSeq(b,c,false,false,g,{
CCMoveTo:create((d-c)/FrameRate,e),
f and CCCallFunc:create(f)or nil,
}))
end
function playFadeInAndMoveTo2(a,b,c,d,e,f,g,h)
local i,j=b:getPosition()
b:setPosition(ccp(i+(e or 0),j+(f or 0)))
b:runAction(_runDelayedVisibleSeq(b,c,true,false,g,{
CCSpawn:createWithTwoActions(
CCFadeIn:create((h-c)/FrameRate),
CCMoveTo:create((d-c)/FrameRate,ccp(i,j))
),
}))
end
function playFadeInAndMoveTo(a,b,c,d,e,f,g)
a:playFadeInAndMoveTo2(b,c,d,e,f,g,d)
end
function playFadeOutAndMoveTo(a,b,c,d,e,f,g,h)
local i,j=b:getPosition()
local k=(d-c)/FrameRate
b:runAction(_runDelayedVisibleSeq(b,c,true,false,g,{
CCSpawn:createWithTwoActions(CCFadeOut:create(k),CCMoveTo:create(k,ccp(i+(e or 0),j+(f or 0)))),
CCCallFunc:create(function()
if h then h()end
end),
}))
end
function playFadeInAndMoveBy(a,b,c,d,e,f)
e,f=e or 0,f or 0
local g,h=b:getPosition()
b:setPosition(ccp(g-e,h-f))
local i=(d-c)/FrameRate
b:runAction(_runDelayedVisibleSeq(b,c,true,false,nil,{
CCSpawn:createWithTwoActions(CCFadeIn:create(i),CCMoveBy:create(i,ccp(e,f))),
}))
end
function playFadeOutAndMoveBy(a,b,c,d,e,f)
local g=(d-c)/FrameRate
b:runAction(CCSequence:create(_toArray({
CCDelayTime:create(c/FrameRate),
CCSpawn:createWithTwoActions(CCFadeOut:create(g),CCMoveBy:create(g,ccp(e or 0,f or 0))),
})))
end
local function _playMoveWithBack(a,b,c,d,e,f)
local g=_runDelayedVisibleSeq(a,b,true,false,nil,{c})
a:runAction(CCSequence:createWithTwoActions(g,CCMoveBy:create(d/FrameRate,ccp(e,f))))
end
function playFadeInAndMoveToThenBack(a,b,c,d,e,f,g,h,i)
local j,k=b:getPosition()
b:setPosition(ccp(j+(e or 0),k+(f or 0)))
local l=(d-c)/FrameRate
_playMoveWithBack(b,c,CCSpawn:createWithTwoActions(CCFadeIn:create(l),CCMoveTo:create(l,ccp(j-h,k-i))),g,h,i)
end
function playFadeInAndMoveByThenBack(a,b,c,d,e,f,g,h,i)
e,f=e or 0,f or 0
local j,k=b:getPosition()
b:setPosition(ccp(j-e-h,k-f-i))
local l=(d-c)/FrameRate
_playMoveWithBack(b,c,CCSpawn:createWithTwoActions(CCFadeIn:create(l),CCMoveBy:create(l,ccp(e,f))),g,h,i)
end
function playMoveToThenBack(a,b,c,d,e,f,g,h,i)
local j,k=b:getPosition()
b:setPosition(ccp(j+(e or 0),k+(f or 0)))
_playMoveWithBack(b,c,CCMoveTo:create((d-c)/FrameRate,ccp(j-h,k-i)),g,h,i)
end
function playMoveToThenBackWithCb(a,b,c,d,e,f,g,h,i)
local j,k=b:getPosition()
b:setPosition(ccp(j+(d or 0),k+(e or 0)))
b:runAction(CCSequence:create(_toArray({
CCMoveTo:create(c/FrameRate,ccp(j-g,k-h)),
CCMoveBy:create(f/FrameRate,ccp(g,h)),
i and CCCallFunc:create(i)or nil,
})))
end
function playFloat(a,b,c,d,e)
e=e or 1
b:runAction(CCRepeatForever:create(CCSequence:create(_toArray({
CCMoveBy:create(e,c),
CCMoveBy:create(e,d),
}))))
end
function playShakeForver(a,b,c,d,e)
e=e or(1/60)
b:runAction(CCRepeatForever:create(CCSequence:create(_toArray({
CCMoveBy:create(e,ccp(0,-5)),
CCMoveBy:create(e*2,ccp(0,10)),
CCMoveBy:create(e,ccp(0,-5)),
}))))
end
function playBreathing(a,b,c,d)
local e=CCScaleBy:create(c or 1,d or 1.15)
b:runAction(CCRepeatForever:create(CCSequence:create(_toArray({e,e:reverse()}))))
end
function playFadeOutAndFadeIn(a,b,c,d)
b:runAction(CCRepeatForever:create(CCSequence:create(_toArray({
CCFadeOut:create(c),
CCFadeIn:create(d),
}))))
end
function playScaleTo(a,b,c,d,e,f)
if c then b:setScale(c)end
b:runAction(_runDelayedVisibleSeq(b,e,true,true,nil,{
CCScaleTo:create((f-e)/FrameRate,d),
}))
end
function playScaleTo2(a,b,c,d,e,f,g,h)
if c then b:setScale(c)end
b:runAction(_runDelayedVisibleSeq(b,f,true,true,nil,{
CCScaleTo:create((g-f)/FrameRate,d),
CCScaleTo:create((h-g)/FrameRate,e),
}))
end
function playScaleBy2(a,b,c,d,e,f,g)
b:runAction(_runDelayedVisibleSeq(b,e,true,true,nil,{
CCScaleBy:create((f-e)/FrameRate,c),
CCScaleBy:create((g-f)/FrameRate,d),
}))
end
function playMoveBy2(a,b,c,d,e,f,g)
b:runAction(_runDelayedVisibleSeq(b,e,true,true,nil,{
CCMoveBy:create((f-e)/FrameRate,ccp(c.x,c.y)),
CCMoveBy:create((g-f)/FrameRate,ccp(d.x,d.y)),
}))
end
function delayDoCallback(a,b,c,d)
b:runAction(CCSequence:create(_toArray({
CCDelayTime:create(c/FrameRate),
CCCallFunc:create(d),
})))
end
function delayPlaySound(a,b,c,d)
a:delayDoCallback(b,c,function()
AudioEngine.playEffectByID(d)
end)
end
function playActionSequence(a,b,c)
b:runAction(CCSequence:create(_toArray(c)))
end
function playWhiteBgMotion(a,b,c,d,e,f,h)
c=c or 0
local i=CCLayerColor:create(ccc4(255,255,255,255),g.config.designSize.width+500,g.config.designSize.height+1500)
i:setColor(ccc3(255,255,255))
i:setPosition(ccp(-100,-500))
i:setAnchorPoint(ccp(0,0))
i:setZOrder(300)
b:addNode(i)
local j=CCArray:create()
if c>0 then
i:setVisible(false)
j:addObject(CCDelayTime:create(c/60))
j:addObject(CCCallFunc:create(function()
i:setVisible(true)
if h then h()end
end))
elseif h then
h()
end
j:addObject(CCDelayTime:create((d-c)/60))
j:addObject(CCFadeOut:create((e-c)/60))
j:addObject(CCCallFunc:create(function()
if f then f()end
if i:getParent()then
i:removeFromParentAndCleanup(true)
end
end))
i:runAction(CCSequence:create(j))
return i
end
