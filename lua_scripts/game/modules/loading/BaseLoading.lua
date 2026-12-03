module(...,seeall("ui.BaseUI"),package.seeall)
layerManager=require("game.manager.LayerManager"):ins()
function show(a)
a:initContent()
if a:getParent()then
return
end
layerManager.loadingLayer:addChild(a)
local b=g.touchPriorityManager:getPriorityByType(g.touchPriorityManager.LOADINGLAYER)
a:setTouchPriority(b)
end
function hide(a)
if not a or(tolua and tolua.isnull and tolua.isnull(a))then
return
end
if type(a.getParent)=="function"and a:getParent()then
if type(a.dispose)=="function"then
a:dispose()
end
if not(tolua and tolua.isnull and tolua.isnull(a))
and type(a.getParent)=="function"
and a:getParent()
and layerManager
and layerManager.loadingLayer
then
layerManager.loadingLayer:removeChild(a,true)
end
end
end
function initContent(a)
end
function dispose(a)
end
function createInstance(a)
return TouchGroup:create()
end
