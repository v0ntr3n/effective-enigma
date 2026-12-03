local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _RM=_P.rm
_R("game/modules/reconnect/ReconnectPanel",function(...) module(...,_SU"BasePanel",_PS)
ReconnectProxy=_RM"reconnect.ReconnectProxy"
function ctor(a,b,c)
super.ctor(a,b)
a.proxy=ReconnectProxy:ins()
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_reconnect_prompt")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:getUIByName("Button_login"):enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.label_num=a.panel:getUIByName("Label_num")
a.label_show=a.panel:getUIByName("Label_show")
if g.config.currentOS=="ios"then
a.panel:getUIByName("Label_show4"):setText(lang("net_ts_1"))
a.panel:getUIByName("Label_show"):setText(lang("net_ts_2"))
a.panel:getUIByName("Label_show2"):setText(lang("net_ts_3"))
a.panel:getUIByName("Label_show3"):setText(lang("net_ts_4"))
else
a.panel:getUIByName("Label_show"):setText(lang("net_ts_1"))
end
end
function setCode(a,b)a.label_num:setText(b)end
_B(_M,"setDes",36)
function createEventTable(a)
local b={}
local c=function(...)
AudioEngine.playEffectByID(2)
restartGame()
end
b["Button_login"]=c
return b
end
function close(a)
if(a:getParent())then
a:removeFromParentAndCleanup(true)
end
end
function getName(a)return g.panelNameConst.reconnectPanel end end)
