module(...,package.seeall)
function addSelfAdaptationBg(a,b,c)
if(g.layerManager.is_need_selfAdaptation_bg)then
local d=c:getZOrder()-1
local e=g.layerManager:createSelfAdaptationBg()
a:addChild(e,d)
e:loadTexture(b)
c:loadTexture("publicSource/bg/public_bg_blank.png")
end
end
function setBgScaleX(a)
if(g.layerManager.is_need_selfAdaptation_bg)then
a:setScaleX(g.layerManager.selfAdaptation_scaleX)
end
end
function setJsonImageScaleX(a)
if(g.layerManager.is_need_selfAdaptation_bg)then
a:setAnchorPoint(ccp(0.5,0.5))
a:setPosition(ccp(g.config.design_w/2,g.config.design_h/2))
a:setScaleX(g.layerManager.selfAdaptation_scaleX)
end
end
function setLayoutScaleX(a)
if(g.layerManager.is_need_selfAdaptation_bg)then
a:setScaleX(g.layerManager.selfAdaptation_scaleX)
local b=a:getSize()
local c=b.width*g.layerManager.selfAdaptation_scaleX
a:setPositionX((b.width-c)/2)
end
end
function setLayoutSizeX(a)
if(g.layerManager.is_need_selfAdaptation_bg)then
local b=a:getSize()
local c=b.width*g.layerManager.selfAdaptation_scaleX
a:setPositionX((b.width-c)/2)
a:setSize(CCSize(c,b.height))
end
end
