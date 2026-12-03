module(...,seeall("game.modules.loading.BaseLoading"),package.seeall)
UIEffectUtil=require("ui.UIEffectUtil")
shuaxindaiji="common/shuaxindaiji"
function hide(a)
super.hide(a)
end
function initContent(a)
super.initContent(a)
g.assetManager:loadRes(shuaxindaiji)
a:_initBg()
local b,c=g.config.designSize.width/2,g.config.designSize.height/2
UIEffectUtil:playArmature("shuaxindaiji",nil,ccp(b,c),0,a._rootLayout)
if(g.openTest==false)then
local d,e=g.config.designSize.width/2,g.config.designSize.height/2-100
local f=Label:create()
f:setFontSize(50)
f:setPosition(ccp(d,e))
f:setText(lang("translate_822"))
a._rootLayout:addChild(f)
end
end
function _startLoaingLblAction(a)
local b=0
local c=lang("translate_823")
a._loadingLbl:setText(c)
local d=CCDelayTime:create(0.8)
local e=CCCallFunc:create(function()
b=b+1
if b>=4 then
b=0
end
local d=c
for e=1,b do
d=d.."."
end
a._loadingLbl:setText(d)
end)
a._loadingLbl:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(d,e)))
end
function dispose(a)
super.dispose(a)
a:_clearBg()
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
g.assetManager:removeRes(shuaxindaiji)
if a._rootLayout then
a._rootLayout=nil
end
end
