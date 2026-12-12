module(...,seeall("lib.Class"),package.seeall)
_label=nil
_text=nil
_timerId=-1
_curTextIndex=0
_showEndTimer=-1
_typerEndCb=nil
_speed=nil
function ctor(a,b)
super.ctor(a,b)
a._speed=1
a._timerId=-1
a._showEndTimer=-1
a._curTextIndex=0
a._label=nil
a._text=nil
a._typerEndCb=nil
end
function getPosition(a)
return a._label:getPosition()
end
function regLabel(a,b,c,d)
a._label=b
a._typerEndCb=c
a._typerGap=d or 4
end
function regTyperEndCb(a,b)
a._typerEndCb=b
end
function setText(a,b)
b=b or""
if a._label==nil then return end
local c={}
for d in string.gfind(b,"[%z\1-\127\194-\244][\128-\191]*")do c[#c+1]=d end
a._text=c
a:_startTyper()
end
function isShowEnd(a)
return a._timerId==-1
end
function playTimerAction(a)
a._curTextIndex=0;
if not a._label or(tolua and tolua.isnull and tolua.isnull(a._label))then return end
local uiEff=g and g.uiEffectUtil
if uiEff and uiEff.isInstant and uiEff.isInstant()then
a:quickShowEnd()
return
end
local scale=(uiEff and uiEff.getSpeedScale and uiEff.getSpeedScale())or 1
a._label:setText(" ")
local b=CCDelayTime:create(math.max(0.005,(a._typerGap or 4)/(60*scale)))
local c=CCCallFunc:create(function()
a:_showNextText()
if(a._curTextIndex>=#a._text)then
if a._label and not(tolua and tolua.isnull and tolua.isnull(a._label))then a._label:stopAllActions()end
a:_typerEnd()
end
end)
a._label:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(b,c)))
end
function _startTyper(a)
a:clearTimer();
a._curTextIndex=0;
if not a._label or(tolua and tolua.isnull and tolua.isnull(a._label))then return end
local uiEff=g and g.uiEffectUtil
if uiEff and uiEff.isInstant and uiEff.isInstant()then
a:quickShowEnd()
return
end
local scale=(uiEff and uiEff.getSpeedScale and uiEff.getSpeedScale())or 1
a._label:setText(" ")
local ms=math.max(8,((a._typerGap or 4)*1000)/(60*scale))
a._timerId=g.timerManager:addMsTimer(function()a:_showNextText()end,ms)
end
function _getStringByIndex(a,b)
local c=""
if b>#a._text then b=#a._text end
for d=1,b do
c=c..a._text[d]
end
return c,a._text[b]
end
function setPauseEnter(a,b)
a._isPauseEnter=b
end
function _showNextText(a)
if a._isPauseEnter and a._enterCounter and a._enterCounter~=0 then
a._enterCounter=a._enterCounter+1
if a._enterCounter>7 then
a._enterCounter=0
end
return
end
a._curTextIndex=a._curTextIndex+a._speed
local b,c=a:_getStringByIndex(a._curTextIndex)
if c=="\n"then
a._enterCounter=1
end
if tolua.isnull(a._label)then
a:clearTimer()
return
end
if a._label and a._label.setText and tolua.type(a._label)=="Label"then a._label:setText(b)end
if(a._curTextIndex>=#a._text)then
a:clearTimer()
a:_typerEnd()
end
end
function _typerEnd(a)
if a._typerEndCb~=nil then
a._typerEndCb()
end
end
function clearTimer(a)
if a._timerId==-1 then return end
g.timerManager:removeMsTimer(a._timerId)
a._timerId=-1
end
function quickShowEnd(a)
a:clearTimer()
if a._text and a._label and not(tolua and tolua.isnull and tolua.isnull(a._label))then
local b=a:_getStringByIndex(#a._text)
if a._label.setText then a._label:setText(b)end
end
a:_typerEnd()
end
function dispose(a)
a:clearTimer()
a._label=nil
a._text=nil
a._typerEndCb=nil
end
