module(...,seeall("game.modules.loading.BaseLoading"),package.seeall)
ProgressBarWithUI=require("ui.progressBar.ProgressBarWithUI")
ARMATURE_URL="common/chuchangyunTX"
function ctor(a)
g.assetManager:loadRes(ARMATURE_URL)
a._heCbArr={}
isNotNeedHeEnd=true
super.ctor(a)
end
function show(a,b)
a._isNotForceClose=false
super.show(a)
a:addHeCbFunc(b)
end
function hide(a,b)
if not a._isNotForceClose or b then
a:stopAllActions()
super.hide(a)
return
end
a._isNeedHide=true
a:_motionEnd()
end
function _motionEnd(a)
if isNotNeedHeEnd or a._isHeEnd and a._isNeedHide then
local b=a._armature:getAnimation()
b:play("chuchangyunTX_kai",-1,-1,1)
b:setMovementEventCallFunc(function(b,c,d)
if c==2 or c==1 then
a:stopAllActions()
super.hide(a)
end
end)
end
end
function addHeCbFunc(a,b)
if not b then return end
a._heCbArr[#a._heCbArr+1]=b
if a._isHeEnd then
end
end
function _dealHeCb(a)
local b=a._heCbArr
for c,d in ipairs(b)do
d()
end
a._heCbArr={}
end
function initContent(a)
super.initContent(a)
a:_initBg()
a._armature=CCArmature:create("chuchangyunTX")
local b=a._armature:getAnimation()
b:setMovementEventCallFunc(function(c,d,e)
if d==2 or d==1 then
a._isHeEnd=true
b:pause()
a:_dealHeCb()
if not isNotNeedHeEnd then a:_motionEnd()end
end
end)
a._armature:setPosition(ccp(568,320))
a._armature:setVisible(false)
a:addChild(a._armature)
a._armature:setScale(1.1)
local c=CCDelayTime:create(0.2)
local d=CCCallFunc:create(function()
if(tolua and tolua.isnull(a))or not a._armature or(tolua and tolua.isnull(a._armature))then
return
end
a._isNotForceClose=true
a._armature:setVisible(true)
if b and not(tolua and tolua.isnull(b))then
b:play("chuchangyunTX_he",-1,-1,1)
end
end)
a:runAction(CCSequence:createWithTwoActions(c,d))
end
function dispose(a)
g.assetManager:removeRes(ARMATURE_URL)
a:_clearBg()
super.dispose(a)
end
function _initBg(a)
if a._rootLayout then Logger.showTrace("这里重复添加了。。。。。。。");return end
a._rootLayout=Layout:create()
a._rootLayout:setSize(g.config.designSize);
a._rootLayout:setBackGroundColorType(LAYOUT_COLOR_SOLID)
a._rootLayout:setBackGroundColor(ccc3(0,0,0))
a._rootLayout:setTouchEnabled(true)
a._rootLayout:setBackGroundColorOpacity(0)
a:addWidget(a._rootLayout);
a._rootLayout:setZOrder(-1);
g.util:adapterNodePosition(a._rootLayout,false)
end
function _clearBg(a)
if a._rootLayout then
a._rootLayout=nil
end
end
