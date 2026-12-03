local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _RM=_P.rm
_R("game/modules/vipVisitant/EnVipVisitantProxy",function(...) module(...,seeall("lib.Class"),_PS)
VipVisitantView=_RM"vipVisitant.VipVisitantView"
_ins=nil
_B(_M,"ins",951)
function ctor(a)a._isShown=false end
function initVipVisitant(a)
if g.mainData.configData:getConfig("vip_visitant_is_shown")then
return
end
if g.SDKUtil.getAppleReviewState()then
return
end
if a._isShown then return end
if not a:_checkVipVisitant()then
g.mainData.userdata:bindSetter("vip",a._checkVipVisitant,a)
end
end
function _checkVipVisitant(a)
if a:checkIsVipVisitant()then
a:_showVipVisitant()
g.mainData.configData:setConfig("vip_visitant_is_shown",true)
return true
end
return false
end
function checkIsVipVisitant(a)
return g.mainData.userdata.vip>=g.databaseManager.currentConfigReader:getVipVisitantVipLimit()and CCApplication:sharedApplication():getTargetPlatform()~=kTargetAndroid
end
function _showVipVisitant(a)
if a._isShown then return end
a._isShown=true
a:showVipVisitantView()
end
_B(_M,"showVipVisitantView",2) end)
_R("game/modules/vipVisitant/VipVisitantView",function(...) module(...,_SU"BasePanel",_PS)
function ctor(a)
super.ctor(a)
a:_initLayout()
a:setBlackBg()
end
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_vip_guest")
a:addWidget(a._layout)
a._layout:addEvent(a:_createTabEvent())
a._layout:addTouchBeginSoundMap(a:_createTabSound())
g.util.addLabelStroke(a._layout:getUIByName("Label_des1"),ccc3(0xbb,0x5c,0))
g.util.addLabelStroke(a._layout:getUIByName("Label_des3"),ccc3(0xbb,0x5c,0))
g.util.addLabelStroke(a._layout:getUIByName("Label_des5"),ccc3(0xbb,0x5c,0))
g.util.addLabelStroke(a._layout:getUIByName("Label_des7"),ccc3(0xbb,0x5c,0))
g.util.addLabelStroke(a._layout:getUIByName("Label_des2"),ccc3(0xbb,0x5c,0))
g.util.addLabelStroke(a._layout:getUIByName("Label_des6"),ccc3(0xbb,0x5c,0))
g.util.addLabelStroke(a._layout:getUIByName("Label_qq"),ccc3(0xbb,0x5c,0))
g.util.addLabelStroke(a._layout:getUIByName("Label_des8"),ccc3(0xbb,0x5c,0))
g.util.addLabelStroke(a._layout:getUIByName("Label_des4"),ccc3(0xbb,0x5c,0))
a._layout:getUIByName("Button_confirm"):enableTitleStroke(ccc3(0x9a,0x32,0x1e),2,true)
local b=a._layout:getUIByName("Label_des2")
b:setText(string.format("VIP%d",g.mainData.userdata.vip))
end
_B(_M,"close",146)
function dispose(a)
if a:getParent()then a:removeFromParentAndCleanup(true)end
super.dispose(a)
end
_B(_M,"_createTabEvent",2752,"_createTabSound",1933)
function show(a)
g.layerManager.vipVisitantLayer:addChild(a)
local b=g.touchPriorityManager:getPriorityByType(g.touchPriorityManager.VIPVISITANTLAYER)
a:setTouchPriority(b)
end end)
