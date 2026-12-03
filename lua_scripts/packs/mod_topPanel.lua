local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su
_R("game/modules/topPanel/WebViewPanel",function(...) module(...,_SU"BasePanel",_PS)
function ctor(a,b,c)
super.ctor(a,b)
a.initData=c
a:initPanel()
a:setBlackBg()
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_login_advertise")
a:addWidget(a.panel)
a:initComp()
end
function initComp(a)
local b=a.panel:getUIByName("Button_confirm")
b:enableTitleStroke(ccc3(0x9a,0x32,0x1e),1,true)
b:setTitleOffsetPosition(ccp(0,4))
local c={}
local d=g.config.screenSize
local e=g.config.logicSSize
local f=g.config.designSize
local h=CCSize(g.config.fixSize.width,g.config.fixSize.height)
c.url=a.initData.url
local i,j,k,l=940,490,97,27
c.webW=tostring(i*d.width/e.width)
c.webH=tostring(j*d.height/e.height)
c.webPx=tostring((k+(f.width-h.width)/2+(e.width-f.width)/2)*d.width/e.width)
c.webPy=tostring((l+(f.height-h.height)/2+(e.height-f.height)/2)*d.height/e.height)
c.showCloseBtn="0"
c.showBg="0"
g.SDKUtil.openCustomWebView(c)
local m={
Button_confirm=
function()
g.SDKUtil.closeCustomWebView()
g.topPanelManager:close(a:getName())
end
}
a.panel:addEvent(m)
m={
Button_confirm=g.soundConst.SOUND_UI_NORMAL_CLICK
}
a.panel:addTouchBeginSoundMap(m)
end
_B(_M,"clear",221)
function getName(a)return g.panelNameConst.webViewPanel end end)
