module(...,seeall("game.modules.loading.BaseLoading"),package.seeall)
UIEffectUtil=require("ui.UIEffectUtil")
shuaxindaiji="common/shuaxindaiji"
function hide(a)
super.hide(a)
end
function initContent(a)
super.initContent(a)
a:_initBg()
g.assetManager:loadRes(shuaxindaiji)
local b,c=g.config.designSize.width/2,g.config.designSize.height/2
local d=CCDelayTime:create(0.7)
local e=CCCallFunc:create(function()
if(tolua.isnull(a._rootLayout))then
return
end
UIEffectUtil:playArmature("shuaxindaiji",nil,ccp(b,c),0,a._rootLayout)
end)
if(tolua.isnull(a._rootLayout))then
return
end
a._rootLayout:runAction(CCSequence:createWithTwoActions(d,e))
if(g.openTest==false)then
local f,h=g.config.designSize.width/2,g.config.designSize.height/2-100
local i=Label:create()
i:setFontSize(50)
i:setPosition(ccp(f,h))
i:setText(lang("translate_824"))
a._rootLayout:addChild(i)
end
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
