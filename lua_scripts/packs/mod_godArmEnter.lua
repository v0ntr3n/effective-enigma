local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/godArmEnter/GodArmEnterProxy",function(...) module(...,_SC"BaseProxy",_PS)
RpNode=_RS"redPoint.RpNode"
_ins=nil
_B(_M,"ins",951)
function essentialData(a)
return{g.mainData.godArmCopyData,g.mainData.shopGodData,g.mainData.godArmBookData}
end
function ctor(a)
super.ctor(a)
a:creatRpNode()
a.rpNodes={}
a.rpNodes[g.menuConst.GOD_ARM_RECRUIT]=a.rpNode_1
a.rpNodes[g.menuConst.GOD_ARM_MONSTER]=a.rpNode_2
a.rpNodes[g.menuConst.GOD_ARM_WARE]=a.rpNode_3
a.rpNodes[g.menuConst.GOD_ARM_BOOK]=a.rpNode_4
a:addNoter()
end
function addNoter(a)
if a.isAddNoter then return end
a.isAddNoter=true
regNotification(g.menuConst.NOTE_GOD_ARM_RP_STATE,a._onClearState,a)
end
function _onClearState(a,b)
local c=b.data
if a.rpNodes[c["key"]]then
a.rpNodes[c["key"]]:clearState()
if a.rpChangeFun then
a.rpChangeFun()
end
end
end
_B(_M,"creatRpNode",7779)
function checkRpNode1(a)return g.mainData.godArmRaffleData:getGodArmRaffleRedState()end
function checkRpNode2(a)return g.mainData.godArmCopyData:getHasRedPoint()end
function checkRpNode3(a)return g.mainData.shopGodData:check()end
function checkRpNode4(a)return g.mainData.godArmBookData:getRedState()end
function getState(a)return a.rpNode_root:getState()end
function onRpNodeRootChange(a)
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.CAMPAIGN_GODARMENTER})
end
function setRpStateChangeFun(a,b)a.rpChangeFun=b end end)
_R("game/modules/godArmEnter/GodArmEnterScene",function(...) module(...,_SU"BaseScene",_PS)
GodArmEnterProxy=_RM"godArmEnter.GodArmEnterProxy"
UIEffectUtil=_RU"UIEffectUtil"
shenbingcjTX_baojian="common/shenbingcjTX_baojian"
shenbingcjTX_qianbi="common/shenbingcjTX_qianbi"
shenbingcjTX_suolian="common/shenbingcjTX_suolian"
shenbingcjTX_zhuangbei="common/shenbingcjTX_zhuangbei"
shenbingcjTX="common/shenbingcjTX"
function dispose(a)
a.proxy:setRpStateChangeFun(nil)
a.proxy=nil
a:removeRes()
a.qizi:dispose()
a.qizi1:dispose()
super.dispose(a)
end
function ctor(a)
a.proxy=GodArmEnterProxy:ins()
a.proxy:checkDataAvialable(function(...)a:init()end)
end
function init(a)
a:loadRes()
a:initLayout()
a:sceneReady()
a:setRpState()
a.proxy:setRpStateChangeFun(function()a:setRpState()end)
end
function loadRes(a)
g.assetManager:loadRes(shenbingcjTX_baojian)
g.assetManager:loadRes(shenbingcjTX_qianbi)
g.assetManager:loadRes(shenbingcjTX_suolian)
g.assetManager:loadRes(shenbingcjTX_zhuangbei)
g.assetManager:loadRes(shenbingcjTX)
end
function removeRes(a)
g.assetManager:removeRes(shenbingcjTX_baojian)
g.assetManager:removeRes(shenbingcjTX_qianbi)
g.assetManager:removeRes(shenbingcjTX_suolian)
g.assetManager:removeRes(shenbingcjTX_zhuangbei)
g.assetManager:removeRes(shenbingcjTX)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_godarm_main")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.img_shenbingtai=a.panel:getUIByName("Image_shenbingtai")
a.img_shenbingshangdian=a.panel:getUIByName("Image_shenbingshangdian")
a.img_shenbingjian=a.panel:getUIByName("Image_shenbingjian")
a.Image_shenbingzhongxia=a.panel:getUIByName("Image_shenbingzhongxia")
a.Image_shenbingzhongzhong=a.panel:getUIByName("Image_shenbingzhongzhong")
a.Image_shenbingzhongshang=a.panel:getUIByName("Image_shenbingzhongshang")
a.Image_bg=a.panel:getUIByName("Image_bg")
a.label_shenbingtai=a.panel:getUIByName("Label_shenbingtai")
a.label_shenbingshangdian=a.panel:getUIByName("Label_shenbingshangdian")
a.label_shenbingzhong=a.panel:getUIByName("Label_shenbingzhong")
a.label_shenbingjian=a.panel:getUIByName("Label_shenbingtujian")
UIEffectUtil:playArmature("shenbingcjTX_baojian",nil,ccp(83,-33),1,a.img_shenbingtai)
UIEffectUtil:playArmature("shenbingcjTX_qianbi",nil,ccp(23,107),1,a.img_shenbingshangdian)
UIEffectUtil:playArmature("shenbingcjTX_suolian",nil,ccp(23,80),1,a.Image_shenbingzhongshang)
UIEffectUtil:playArmature("shenbingcjTX_zhuangbei",nil,ccp(10,95),1,a.img_shenbingjian)
UIEffectUtil:playArmature("shenbingcjTX",nil,ccp(0,0),1,a.Image_bg)
for b=1,4 do
a["img_red"..b]=a.panel:getUIByName("Image_red"..b)
end
a.panel_shenbingtai=a.panel:getUIByName("Panel_shenbingtai")
a.panel_shenbingshangdian=a.panel:getUIByName("Panel_shenbingshangdian")
a.panel_shenbingzhong=a.panel:getUIByName("Panel_shenbingzhong")
a.panel_shenbingjian=a.panel:getUIByName("Panel_shenbingjian")
a.qizi=g.spineSpriteManager:getEffectSprite("shenbingtaiqizi","shenbingtaiqizi")
a.qizi:setAnchorPoint(ccp(0.5,1))
a.qizi:playAnimation("QZpiaodong",true)
a.img_shenbingtai:addChild(a.qizi)
a.qizi:setPosition(ccp(43,20))
a.qizi1=g.spineSpriteManager:getEffectSprite("shenbingtaiqizi1","shenbingtaiqizi1")
a.qizi1:setAnchorPoint(ccp(0.5,1))
a.qizi1:playAnimation("QZpiaodong1",true)
a.img_shenbingtai:addChild(a.qizi1)
a.qizi1:setPosition(ccp(215,184))
local c=function(b,c)
if c==TOUCH_EVENT_BEGAN then
a:touchEventBeganHandler(b,c)
else
local d=false
if c==TOUCH_EVENT_ENDED then
d=true
elseif c==TOUCH_EVENT_CANCELED then
d=true
end
if d then
a:touchEventEndHandler(b,c)
end
end
end
a.panel_shenbingtai:addTouchEventListener(c)
a.panel_shenbingshangdian:addTouchEventListener(c)
a.panel_shenbingzhong:addTouchEventListener(c)
a.panel_shenbingjian:addTouchEventListener(c)
g.util.addLabelStroke(a.label_shenbingtai,ccc3(0xb1,0,0))
g.util.addLabelStroke(a.label_shenbingshangdian,ccc3(0xb1,0,0))
g.util.addLabelStroke(a.label_shenbingzhong,ccc3(0xb1,0,0))
g.util.addLabelStroke(a.label_shenbingjian,ccc3(0xb1,0,0))
end
function touchEventBeganHandler(a,b,c)
if b==a.panel_shenbingtai then
a.img_shenbingtai:setScale(1.02)
AudioEngine.playEffectByID(750)
g.util:shader(a.img_shenbingtai,1,false,true)
elseif b==a.panel_shenbingshangdian then
a.img_shenbingshangdian:setScale(1.02)
AudioEngine.playEffectByID(751)
g.util:shader(a.img_shenbingshangdian,1,false,true)
elseif b==a.panel_shenbingzhong then
AudioEngine.playEffectByID(753)
a.Image_shenbingzhongshang:setScale(1.02)
a.Image_shenbingzhongxia:setScale(1.02)
g.util:shader(a.Image_shenbingzhongshang,1,false,true)
g.util:shader(a.Image_shenbingzhongxia,1,false,true)
else
AudioEngine.playEffectByID(752)
a.img_shenbingjian:setScale(1.02)
g.util:shader(a.img_shenbingjian,1,false,true)
end
end
function touchEventEndHandler(a,b,c)
if b==a.panel_shenbingtai then
if c==TOUCH_EVENT_ENDED then
g.moduleManager.open(g.panelNameConst.godArmRafflePanel)
end
a.img_shenbingtai:setScale(1)
g.util:shader(a.img_shenbingtai,0)
elseif b==a.panel_shenbingshangdian then
if c==TOUCH_EVENT_ENDED then
g.shopManager:openShopById(g.shopConst.SHOP_TYPE_GOD)
end
a.img_shenbingshangdian:setScale(1)
g.util:shader(a.img_shenbingshangdian,0)
elseif b==a.panel_shenbingzhong then
if c==TOUCH_EVENT_ENDED then
g.moduleManager.open(g.panelNameConst.godArmCopyPanel)
end
a.Image_shenbingzhongshang:setScale(1)
a.Image_shenbingzhongxia:setScale(1)
g.util:shader(a.Image_shenbingzhongshang,0)
g.util:shader(a.Image_shenbingzhongxia,0)
else
if c==TOUCH_EVENT_ENDED then
g.linkTargetManager:linkById(131)
end
a.img_shenbingjian:setScale(1)
g.util:shader(a.img_shenbingjian,0)
end
end
function createTabEvent(a)
local b={}
b["Button_back"]=function(...)g.moduleManager.backScene()end
return b
end
_B(_M,"createTabSound",1920)
function setRpState(a)
for b=1,4 do
a["img_red"..b]:setVisible(a.proxy["rpNode_"..b]:getState())
end
end end)
