module(...,seeall("lib.Class"),package.seeall)
WINSIZE=CCDirector:sharedDirector():getWinSize()
SafetyRadarProxy=require("game.modules.safetyRadar.SafetyRadarProxy"):ins()
function createWindow(a)
local b=g.resPathConst.PublicSource.."button/public_button_arm.png"
a.new_more_icon=CCSprite:create(b)
g.layerManager.touchEffectLayer.safetyRadar=a.new_more_icon
a.new_more_icon:setAnchorPoint(CCPoint(0.5,0.5))
a.new_more_icon:setVisible(SafetyRadarProxy:getSrUIVisible())
a.new_more_icon:setOpacity(255*0.8)
a.new_more_icon:setPosition(ccp(10,110))
return a.new_more_icon
end
function addTouchEvent(a,b)
local c=g.touchPriorityManager:getPriorityByType(g.touchPriorityManager.TIPSLAYER)
a._rootLayout=CCLayerColor:create(ccc4(0,0,0,0))
a._rootLayout:setTouchEnabled(SafetyRadarProxy:getSrUIVisible())
local function d(b,c,d)
if b=="began"then
a.began_point={_x=c,_y=d}
local e=a.new_more_icon:getParent():convertToNodeSpace(ccp(c,d))
local f=a.new_more_icon:boundingBox()
local h=g.layerManager and g.layerManager.touchEffectLayer and g.layerManager.touchEffectLayer.quicken
if f:containsPoint(e)and(not h or h:isVisible())then
a.new_more_icon.isContainsPoint=false
a.new_more_icon.move=false
local i=a.new_more_icon:getParent():convertToNodeSpace(ccp(c,d))
local j=a.new_more_icon:boundingBox()
a.new_more_icon.isContainsPoint=true
return true
end
return false
elseif b=="moved"then
a.move_point={_x=c,_y=d}
if a.new_more_icon.isContainsPoint and a:getDistance(a.began_point,a.move_point)>=20 then
a.new_more_icon:stopAllActions()
a.new_more_icon:setPosition(ccp(c,d))
a.new_more_icon.move=true
a.new_more_icon:setOpacity(255)
end
elseif b=="ended"then
if a.new_more_icon.move then
if a.timeId~=-1 then
a.timeId=g.timerManager:removeTimer(a.timeId)
a.timeId=-1
end
local k=function()
local b=CCArray:create()
b:addObject(CCMoveTo:create(0.1,ccp(10,110)))
b:addObject(CCCallFunc:create(function()a.new_more_icon:setOpacity(255*0.8)end))
a.new_more_icon:runAction(CCSequence:create(b))
end
a.timeId=g.timerManager:addTimer(3,k,nil,1)
else
if a.new_more_icon.isContainsPoint and(not g.moduleManager:checkHasOpenPanel(g.panelNameConst.safetyRadarPanel))then
g.moduleManager.open(g.panelNameConst.safetyRadarPanel)
end
end
a.new_more_icon.isContainsPoint=false
a.new_more_icon.move=false
end
end
a._rootLayout:registerScriptTouchHandler(d,false,c,true)
a._rootLayout:setTouchMode(kCCTouchesOneByOne)
a._rootLayout:setTouchPriority(c)
b:addChild(a._rootLayout)
end
function getDistance(a,b,c)
local d={x=b._x-c._x,y=b._y-c._y}
return math.sqrt(d.x*d.x+d.y*d.y)
end
function isShow(a)
return SafetyRadarProxy:getSrUIVisible()
end
function show(a)
if g.layerManager.touchEffectLayer.safetyRadar then
g.layerManager.touchEffectLayer.safetyRadar:setVisible(a:isShow())
a._rootLayout:setTouchEnabled(a:isShow())
end
end
