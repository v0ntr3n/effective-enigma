local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su
_R("game/modules/loginSpecial/trans360ChangeNamePanel",function(...) module(...,_SU"BasePanel",_PS)INPUTBOXCONST1={w=340,h=40}
function ctor(a,b,c)
super.ctor(a,b)
a.initData=c
a.parent=c
a:initPanel()
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_changeName_register")
a:addWidget(a.panel)
a:initComp()
a:setBlackBg()
end
function initComp(a)
local b=a.panel:getUIByName("Button_register")
local c=a.panel:getUIByName("Button_cancel")
local d=a.panel:getUIByName("Image_idBg")
local e=a.panel:getUIByName("Image_passwordBg")
local f=a.panel:getUIByName("Image_passwordRepeatBg")
b:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
c:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
local h=CCSizeMake(INPUTBOXCONST1 .w,INPUTBOXCONST1 .h)
local i=string.format("%schat_inputBg.png",g.resPathConst.UI_CHAT)
a.idInputField=CCEditBox:create(h,CCScale9Sprite:create(i,CCRect(0,0,4,4),CCRect(1,1,2,2)))
a.idInputField:setPlaceHolder(lang("login_5"))
a.idInputField:setFont("FZY4JW--GB1-0.ttf",24)
a.idInputField:setMaxLength(14)
a.idInputField:setInputMode(kEditBoxInputModeSingleLine)
a.idInputField:setReturnType(kKeyboardReturnTypeSend)
d:addNode(a.idInputField)
a.idInputField:setTouchPriority(a:getTouchPriority())
a.idInputField:setAnchorPoint(ccp(0.5,0.5))
a.idInputField:setPosition(0,0)
a.passwardInputField=CCEditBox:create(h,CCScale9Sprite:create(i,CCRect(0,0,4,4),CCRect(1,1,2,2)))
a.passwardInputField:setPlaceHolder(lang("login_6"))
a.passwardInputField:setText("")
a.passwardInputField:setFont("FZY4JW--GB1-0.ttf",24)
a.passwardInputField:setMaxLength(14)
a.passwardInputField:setInputMode(kEditBoxInputModeSingleLine)
a.passwardInputField:setReturnType(kKeyboardReturnTypeSend)
a.passwardInputField:setInputFlag(kEditBoxInputFlagPassword)
e:addNode(a.passwardInputField)
a.passwardInputField:setTouchPriority(a:getTouchPriority())
a.passwardInputField:setAnchorPoint(ccp(0.5,0.5))
a.passwardInputField:setPosition(0,0)
a.passwardInputField2=CCEditBox:create(h,CCScale9Sprite:create(i,CCRect(0,0,4,4),CCRect(1,1,2,2)))
a.passwardInputField2:setPlaceHolder(lang("translate_2143"))
a.passwardInputField2:setText("")
a.passwardInputField2:setFont("FZY4JW--GB1-0.ttf",24)
a.passwardInputField2:setMaxLength(14)
a.passwardInputField2:setInputMode(kEditBoxInputModeSingleLine)
a.passwardInputField2:setReturnType(kKeyboardReturnTypeSend)
a.passwardInputField2:setInputFlag(kEditBoxInputFlagPassword)
f:addNode(a.passwardInputField2)
a.passwardInputField2:setTouchPriority(a:getTouchPriority())
a.passwardInputField2:setAnchorPoint(ccp(0.5,0.5))
a.passwardInputField2:setPosition(0,0)
local j={
Button_cancel=
function()
a:close()
end,
Button_register=
function()
a:registerHandler()
end
}
a.panel:addEvent(j)
j={
Button_cancel=g.soundConst.SOUND_UI_NORMAL_CLICK,
Button_register=g.soundConst.SOUND_UI_NORMAL_CLICK
}
a.panel:addTouchBeginSoundMap(j)
end
function registerHandler(a)
local b=a.idInputField:getText()
local c=a.passwardInputField:getText()
local d=a.passwardInputField2:getText()
if c~=d then
g.alertSuspend:showAlert(lang("translate_2144"))
else
local e,f=a:checkString(b)
if not e then
g.alertSuspend:showAlert(lang("translate_2145")..f)
else
local h,i=a:checkString(c)
if not h then
g.alertSuspend:showAlert(lang("translate_2146")..i)
else
local j={
id=b,
passward=c,
passward2=d,
}
local k=function(b)
if b.errornu=="0"then
g.alertSuspend:showAlert(lang("translate_2147"))
a.parent.isRegOK=true
a:close()
else
g.alertSuspend:showAlert(b.errordesc)
end
end
g.SDKUtil.moveAccount(j,k)
end
end
end
end
_B(_M,"onRegister",2)
function checkString(a,b)
local c=#b
if c<6 or c>14 then
return false,lang("translate_2148")
end
local d=1
while d<=c do
local e=string.byte(b,d)
if e<48 or(e>57 and e<65)or(e>90 and e<97)or e>122 then
return false,lang("translate_2149")
end
d=d+1
end
return true
end
function setTouchPriorityForSelf(a,b)
super.setTouchPriorityForSelf(a,b)
a.idInputField:setTouchPriority(b)
a.passwardInputField:setTouchPriority(b)
a.passwardInputField2:setTouchPriority(b)
end
function getName(a)return g.panelNameConst.trans360ChangeNamePanel end
_B(_M,"clear",221) end)
_R("game/modules/loginSpecial/trans360Panel",function(...) module(...,_SU"BasePanel",_PS)
function ctor(a,b,c)
super.ctor(a,b)
a.isRegOK=false
a:initPanel()
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_changeName_dialog")
a:addWidget(a.panel)
a:initComp()
a:setBlackBg()
end
function initComp(a)
a.panel:addEvent(a:createEvents())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createEvents(a)
local b={}
b["Button_changeName"]=function()
if a.isRegOK then
g.alertSuspend:showAlert(lang("translate_2150"))
else
g.moduleManager.open(g.panelNameConst.trans360ChangeNamePanel,a)
end
end
b["Button_download"]=function()g.SDKUtil.openUrl(g.loginHash.clientAddress)end
return b
end
function createTabSound(a)
local b={}
b["Button_changeName"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_download"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createChangeNamePanel(a)
local b={}
local c=g.config.screenSize
local d=g.config.logicSSize
local e=g.config.designSize
local f=CCSize(g.config.fixSize.width,g.config.fixSize.height)
b.url=a:makeActUrl(g.SDKUtil.getHost().."/phone/usertransfer/")
local h,i,j,k=1136,640,0,0
b.webW=tostring(h*c.width/d.width)
b.webH=tostring(i*c.height/d.height)
b.webPx=tostring((j+(e.width-f.width)/2+(d.width-e.width)/2)*c.width/d.width)
b.webPy=tostring((k+(e.height-f.height)/2+(d.height-e.height)/2)*c.height/d.height)
b.showCloseBtn="1"
b.showBg="1"
g.SDKUtil.openCustomWebView(b)
end
function makeActUrl(a,b)
local c={
pl=g.SDKUtil.getPL(),
os=g.SDKUtil.getOS(),
gn=g.SDKUtil.getGN(),
action="showuserpage",
pid=g.pid,
time=g.timeManager:getServerTime(),
}
local d=g.platformUtil:createParaString(c)
if string.find(b,"?")then
return b..d
else
return b.."?"..d
end
end
function getName(a)return g.panelNameConst.trans360Panel end
_B(_M,"clear",221) end)
