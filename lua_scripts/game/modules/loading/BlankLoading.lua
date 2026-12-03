module(...,seeall("game.modules.loading.BaseLoading"),package.seeall)
function hide(a)
super.hide(a)
end
function initContent(a)
super.initContent(a)
a:_initBg()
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
if a._rootLayout then
a._rootLayout=nil
end
end
