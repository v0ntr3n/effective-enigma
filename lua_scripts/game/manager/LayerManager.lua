module(...,seeall("lib.Class"),package.seeall)
baseUI=require("ui.BaseUI")
stage=nil
sceneLayer=nil
sceneIconLayer=nil
panelLayer=nil
dragLayer=nil
coinBarLayer=nil
alertLayer=nil
tipsLayer=nil
barrageLayer=nil
guideLayer=nil
loadingLayer=nil
vipVisitantLayer=nil
adsLayer=nil
envelopeRainLayer=nil
touchEffectLayer=nil
buttonListenerLayer=nil
is_need_selfAdaptation_bg=nil
selfAdaptation_scaleX=1
_ins=nil
function ins(a)
_ins=_ins or a:new()
return _ins
end
function killStage(a)
if a.stage then
if a.alertLayer:getParent()then
a.alertLayer:removeFromParentAndCleanup(true);
end
if a.sceneLayer:getParent()then
a.sceneLayer:removeFromParentAndCleanup(true);
end
if a.sceneIconLayer:getParent()then
a.sceneIconLayer:removeFromParentAndCleanup(true);
end
if a.panelLayer:getParent()then
a.panelLayer:removeFromParentAndCleanup(true);
end
if a.dragLayer:getParent()then
a.dragLayer:removeFromParentAndCleanup(true);
end
if a.coinBarLayer:getParent()then
a.coinBarLayer:removeFromParentAndCleanup(true);
end
if a.tipsLayer:getParent()then
a.tipsLayer:removeFromParentAndCleanup(true);
end
if a.guideLayer:getParent()then
a.guideLayer:removeFromParentAndCleanup(true);
end
if a.vipVisitantLayer:getParent()then
a.vipVisitantLayer:removeFromParentAndCleanup(true);
end
if a.loadingLayer:getParent()then
a.loadingLayer:removeFromParentAndCleanup(true);
end
if a.envelopeRainLayer:getParent()then
a.envelopeRainLayer:removeFromParentAndCleanup(true);
end
if a.touchEffectLayer:getParent()then
a.touchEffectLayer:removeFromParentAndCleanup(true);
end
if a.buttonListenerLayer:getParent()then
a.buttonListenerLayer:removeFromParentAndCleanup(true);
end
if(a.barrageLayer:getParent())then
a.barrageLayer:removeFromParentAndCleanup(true)
end
if(a.barrageLayer2:getParent())then
a.barrageLayer2:removeFromParentAndCleanup(true)
end
if(a.barrageLayer3:getParent())then
a.barrageLayer3:removeFromParentAndCleanup(true)
end
if(a.adsLayer:getParent())then
a.adsLayer:removeFromParentAndCleanup(true)
end
end
end
function ctor(a)
if a.stage==nil then
a.stage=CCScene:create()
a.stage:setAnchorPoint(ccp(0.5,0.5))
if g.director:getRunningScene()==nil then
g.director:runWithScene(a.stage)
else
g.director:replaceScene(a.stage)
end
end
a.sceneLayer=baseUI:new()
a.sceneIconLayer=baseUI:new()
a.panelLayer=baseUI:new()
a.dragLayer=baseUI:new()
a.coinBarLayer=baseUI:new()
a.tipsLayer=baseUI:new()
a.barrageLayer=baseUI:new()
a.barrageLayer2=baseUI:new()
a.barrageLayer3=baseUI:new()
a.guideLayer=baseUI:new()
a.vipVisitantLayer=baseUI:new()
a.loadingLayer=baseUI:new()
a.alertLayer=baseUI:new()
a.adsLayer=baseUI:new()
a.envelopeRainLayer=baseUI:new()
a.touchEffectLayer=baseUI:new()
a.buttonListenerLayer=baseUI:new()
local b=CCNode:create()
b:setAnchorPoint(ccp(0.5,0.5))
local c=CCEGLView:sharedOpenGLView():getDesignResolutionSize()
local d=CCSize(g.config.fixSize.width,g.config.fixSize.height)
b:setPosition(ccp((c.width-d.width)/2,(c.height-d.height)/2))
a.stage:addChild(b)
if(c.height<g.config.design_h)then
a.is_need_selfAdaptation_bg=true
a.selfAdaptation_scaleX=g.config.design_h/c.height
local e=c.height/g.config.design_h
local f=g.config.fixSize.width*e
b:setPosition(ccp((c.width-f)/2,0))
b:setScale(e)
a.dragLayer:setScale(e)
end
b:addChild(a.sceneLayer)
b:addChild(a.sceneIconLayer)
b:addChild(a.barrageLayer)
b:addChild(a.panelLayer)
b:addChild(a.barrageLayer2)
b:addChild(a.barrageLayer3)
b:addChild(a.coinBarLayer)
b:addChild(a.tipsLayer)
b:addChild(a.alertLayer)
b:addChild(a.vipVisitantLayer)
b:addChild(a.loadingLayer)
b:addChild(a.adsLayer)
b:addChild(a.envelopeRainLayer)
b:addChild(a.buttonListenerLayer)
a.stage:addChild(a.dragLayer)
a.stage:addChild(a.touchEffectLayer)
if(a.is_need_selfAdaptation_bg)then
a.stage:addChild(a.guideLayer)
else
b:addChild(a.guideLayer)
end
a.stage_layer_posX=b:getPositionX()
end
function showSizeView(a,b)
if(not g.openTest)then
local c=baseUI:new()
a.stage:addChild(c)
local d=Label:create()
d:setFontSize(45)
d:setColor(ccc3(0xff,0xc8,0x5c))
d:setAnchorPoint(ccp(0,0))
d:setPosition(ccp(0,100))
c:addChild(d)
d:setText(string.format("%s x %s",b.width,b.height))
end
end
function createSelfAdaptationBg(a)
local b=ImageView:create()
b:setAnchorPoint(ccp(0.5,0.5))
b:setPosition(ccp(g.config.design_w/2,g.config.design_h/2))
local c=CCEGLView:sharedOpenGLView():getDesignResolutionSize()
if(a.is_need_selfAdaptation_bg)then
b:setScaleX(a.selfAdaptation_scaleX)
end
return b
end
