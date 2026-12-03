local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs
_R("game/modules/turnCard/TurnCardPanel",function(...) module(...,_SU"BasePanel",_PS)
ARM_PATH="turnCard/"
TURNCARD_UP_ARM="fanpaiTX_up"
TURNCARD_DOWN_ARM="fanpaiTX_down"
TURNCARD_DOWN_CIRCLE_ARM="fanpaiTX_down_xunhuan"
CARDCONST={x=266,y=330,xdiff=293,w=190,h=262}
ICONCONST={x=0,y=38,w=80,h=80}
TurnCardProxy=_RM("turnCard.TurnCardProxy"):ins()
TemplateItem=_RS"item.TemplateItem"
FrameRate=60
function ctor(a,b,c)
super.ctor(a,b)
a.initData=c
print(g.util:tableToString(c))
a:initPanel()
end
function initPanel(a)
a:loadRes()
a.panel=g.baseJsonUI:new("UI_turnCard_main")
a:addWidget(a.panel)
a:initComp()
end
function initComp(a)
a.lChooseLab=a.panel:getUIByName("Label_lChoose")
a.itemNameLab=a.panel:getUIByName("Label_itemName")
a.continuePan=a.panel:getUIByName("Panel_continue")
a.bgPnl=a.panel:getUIByName("Panel_bg")
a.continuePan:setVisible(false)
g.util.addLabelStrokeHex(a.itemNameLab,"000000",1)
a.cards={{},{},{}}
for b=1,3 do
a.cards[b].card=g.baseJsonUI:new("UI_turnCard_card")
a.cards[b].cardImg=a.cards[b].card:getUIByName("Image_card")
a.cards[b].cardBackPnl=a.cards[b].card:getUIByName("Panel_cardBack")
a.cards[b].nameBg=a.cards[b].card:getUIByName("Image_nameBg")
a.cards[b].cardItemInfo=a.cards[b].card:getUIByName("Label_info")
a.cards[b].nameBg:setVisible(false)
g.util.addLabelStrokeHex(a.cards[b].cardItemInfo,"000000",1)
a.panel:addChild(a.cards[b].card)
a.cards[b].card:setPosition(ccp(CARDCONST.x-CARDCONST.w/2+(b-1)*CARDCONST.xdiff,CARDCONST.y-CARDCONST.h/2))
a.cards[b].card:addTouchEventListener(
function(c,d)
a:cardTouchHandler(c,d,b)
end
)
end
TurnCardProxy.gainState=false
a.bgPnl:addTouchEventListener(
function(a,b)
end
)
end
function cardTouchHandler(a,b,c,d)
if c==TOUCH_EVENT_ENDED then
for e=1,3 do
a.cards[e].card:setTouchEnabled(false)
end
a.cardOrder=1
a:turnCard(d,true)
local f=CCArray:create()
local h,i
i=CCDelayTime:create(60/FrameRate)
f:addObject(i)
h=function()
for b=1,3 do
if b~=d then
a:turnCard(b)
end
end
end
i=CCCallFunc:create(h)
f:addObject(i)
i=CCDelayTime:create(30/FrameRate)
f:addObject(i)
h=function()
AudioEngine.playEffectByID(g.soundConst.SOUND_TURN_CARD_SHOW_INFO)
a.lChooseLab:setVisible(false)
a.continuePan:setVisible(true)
a.bgPnl:addTouchEventListener(
function(b,c)
if c==TOUCH_EVENT_ENDED then
g.guideManager:register(a)
a.initData.cb()
end
end
)
end
i=CCCallFunc:create(h)
f:addObject(i)
a:runAction(CCSequence:create(f))
end
end
function turnCard(a,b,c)
AudioEngine.playEffectByID(g.soundConst.SOUND_TURN_CARD)
local d=CCArray:create()
local e,f
f=CCOrbitCamera:create(15/FrameRate,1,0,0,90,0,0)
d:addObject(f)
e=function()
if c then
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
a:addCardUpArm(b)
a:addCardDownArm(b)
end
a.cards[b].cardImg:loadTexture(g.resPathConst.UI_TURNCARD.."turnCard_front.png")
local d=a.initData.draw
if a.cardOrder==1 then
a:addItem(d.real,b)
a.itemNameLab:setText(a.t_itemName)
a.itemNameLab:setColor(a.t_itemColor)
elseif a.cardOrder==2 then
a:addItem(d.show1,b)
else
a:addItem(d.show2,b)
end
a.cardOrder=a.cardOrder+1
end
f=CCCallFunc:create(e)
d:addObject(f)
f=CCOrbitCamera:create(15/FrameRate,1,0,-90,90,0,0)
d:addObject(f)
if c then
e=function()
a:addCardDownCircleArm(b)
end
f=CCCallFunc:create(e)
d:addObject(f)
end
a.cards[b].cardBackPnl:runAction(CCSequence:create(d))
end
function addItem(a,b,c)
local d,e,f
local h=g.util:parseDropsToTable(b)[1]
a.cards[c].icon=g.priceIconFactory:createIconByTable(h,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.t_itemName=g.priceIconFactory:getNameByTable(h)
local i=g.priceIconFactory:getPriceQualityByTypeAndID(h[1],h[2])
a.t_itemColor=ccc3(g.qualityColourConst.getColourByQualityId(i))
a.cards[c].cardImg:addChild(a.cards[c].icon)
a.cards[c].icon:setAnchorPoint(ccp(0.5,0.5))
a.cards[c].icon:setPosition(ccp(ICONCONST.x,ICONCONST.y))
a.cards[c].nameBg:setVisible(true)
a.cards[c].cardItemInfo:setText(a.t_itemName)
a.cards[c].cardItemInfo:setColor(a.t_itemColor)
end
function addCardUpArm(a,b)
a.cards[b].cardUpArm=CCArmature:create(TURNCARD_UP_ARM)
local c=a.cards[b].cardUpArm:getAnimation()
c:setMovementEventCallFunc(
function(c,d)
if tonumber(d)==1 then
a.cards[b].cardUpArm:removeFromParentAndCleanup(true)
end
end
)
c:play(TURNCARD_UP_ARM)
a.cards[b].cardImg:addNode(a.cards[b].cardUpArm)
a.cards[b].cardUpArm:setPosition(ccp(0,0))
end
function addCardDownArm(a,b)
a.cards[b].cardDownArm=CCArmature:create(TURNCARD_DOWN_ARM)
local c=a.cards[b].cardDownArm:getAnimation()
c:setMovementEventCallFunc(
function(c,d)
if tonumber(d)==1 then
a.cards[b].cardDownArm:removeFromParentAndCleanup(true)
end
end
)
c:play(TURNCARD_DOWN_ARM)
a.cards[b].cardBackPnl:addNode(a.cards[b].cardDownArm)
a.cards[b].cardDownArm:setPosition(ccp(0,0))
end
function addCardDownCircleArm(a,b)
a.cards[b].cardDownCircleArm=CCArmature:create(TURNCARD_DOWN_CIRCLE_ARM)
local c=a.cards[b].cardDownCircleArm:getAnimation()
c:play(TURNCARD_DOWN_CIRCLE_ARM)
a.cards[b].cardBackPnl:addNode(a.cards[b].cardDownCircleArm)
a.cards[b].cardDownCircleArm:setPosition(ccp(0,0))
end
_B(_M,"loadRes",5303,"removeRes",5305)
function getName(a)return g.panelNameConst.turnCardPanel end
function clear(a)
a:removeRes()
g.guideManager:unregister(a)
super.clear(a)
end
function getGuideName(a)return"TurnCardPanel"end
_B(_M,"guideProcess",1592,"guideClear",2226) end)
_R("game/modules/turnCard/TurnCardProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil;
_B(_M,"ins",1057,"essentialData",685,"initData",36,"dispose",2) end)
