local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=
_P.rm local _RS=_P.rs _R("game/modules/turnCard/TurnCardPanel",function()return function(...)module(...,seeall("ui.BasePanel"
),package.seeall)ARM_PATH="turnCard/"TURNCARD_UP_ARM="fanpaiTX_up"TURNCARD_DOWN_ARM="fanpaiTX_down"TURNCARD_DOWN_CIRCLE_ARM=
"fanpaiTX_down_xunhuan"CARDCONST={x=266,y=330,xdiff=293,w=190,h=262}ICONCONST={x=0,y=38,w=80,h=80}TurnCardProxy=require(
"game.modules.turnCard.TurnCardProxy"):ins()TemplateItem=require("game.struct.item.TemplateItem")FrameRate=60 function ctor(
self,options,data)super.ctor(self,options)self.initData=data print(g.util:tableToString(data))self:initPanel()end function
initPanel(self)self:loadRes()self.panel=g.baseJsonUI:new("UI_turnCard_main")self:addWidget(self.panel)self:initComp()end
function initComp(self)self.lChooseLab=self.panel:getUIByName("Label_lChoose")self.itemNameLab=self.panel:getUIByName(
"Label_itemName")self.continuePan=self.panel:getUIByName("Panel_continue")self.bgPnl=self.panel:getUIByName("Panel_bg")self.
continuePan:setVisible(false)g.util.addLabelStrokeHex(self.itemNameLab,"000000",1)self.cards={{},{},{}}for i=1,3 do self.
cards[i].card=g.baseJsonUI:new("UI_turnCard_card")self.cards[i].cardImg=self.cards[i].card:getUIByName("Image_card")self.
cards[i].cardBackPnl=self.cards[i].card:getUIByName("Panel_cardBack")self.cards[i].nameBg=self.cards[i].card:getUIByName(
"Image_nameBg")self.cards[i].cardItemInfo=self.cards[i].card:getUIByName("Label_info")self.cards[i].nameBg:setVisible(false)g
.util.addLabelStrokeHex(self.cards[i].cardItemInfo,"000000",1)self.panel:addChild(self.cards[i].card)self.cards[i].card:
setPosition(ccp(CARDCONST.x-CARDCONST.w/2+(i-1)*CARDCONST.xdiff,CARDCONST.y-CARDCONST.h/2))self.cards[i].card:
addTouchEventListener(function(sender,eventType)self:cardTouchHandler(sender,eventType,i)end)end TurnCardProxy.gainState=
false self.bgPnl:addTouchEventListener(function(sender,eventType)end)end function cardTouchHandler(self,sender,eventType,
cardId)if eventType==TOUCH_EVENT_ENDED then for i=1,3 do self.cards[i].card:setTouchEnabled(false)end self.cardOrder=1 self:
turnCard(cardId,true)local arr=CCArray:create()local MotionFunc,t_motion t_motion=CCDelayTime:create(g.uiEffectUtil.effSec(24))arr:
addObject(t_motion)MotionFunc=function()if self._didClose then return end for j=1,3 do if j~=cardId then self:turnCard(j)end end end t_motion=CCCallFunc:
create(MotionFunc)arr:addObject(t_motion)t_motion=CCDelayTime:create(g.uiEffectUtil.effSec(14))arr:addObject(t_motion)MotionFunc=function(
)if self._didClose then return end AudioEngine.playEffectByID(g.soundConst.SOUND_TURN_CARD_SHOW_INFO)self.lChooseLab:setVisible(false)self.continuePan:
setVisible(true)end t_motion=CCCallFunc:create(MotionFunc)arr:addObject(t_motion)self.bgPnl:addTouchEventListener(function(sender,eventType)if eventType==TOUCH_EVENT_ENDED then if self._didClose then return end self._didClose=true if self.stopAllActions then pcall(self.stopAllActions,self)end g.guideManager:register(self)if self.initData and self.initData.cb then local cb=self.initData.cb self.initData.cb=nil cb()else self:close()end end end)self:
runAction(CCSequence:create(arr))end end function turnCard(self,cardId,showTX)AudioEngine.playEffectByID(g.soundConst.
SOUND_TURN_CARD)local arr=CCArray:create()local MotionFunc,t_motion t_motion=CCOrbitCamera:create(g.uiEffectUtil.effSec(15),1,0,0,90,0,0)
arr:addObject(t_motion)MotionFunc=function()if self._didClose or not self.cards or not self.cards[cardId]or tolua.isnull(self.cards[cardId].cardImg)then return end if showTX then AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)self:
addCardUpArm(cardId)self:addCardDownArm(cardId)end self.cards[cardId].cardImg:loadTexture(g.resPathConst.UI_TURNCARD..
"turnCard_front.png")local data=(self.initData and self.initData.draw)or{}if self.cardOrder==1 then self:addItem(data.real,cardId)self.itemNameLab:setText(self.t_itemName or"")self.itemNameLab:setColor(self.t_itemColor or ccc3(255,255,255))elseif self.cardOrder==2 then self:addItem(data.show1,
cardId)else self:addItem(data.show2,cardId)end self.cardOrder=self.cardOrder+1 end t_motion=CCCallFunc:create(MotionFunc)arr:
addObject(t_motion)t_motion=CCOrbitCamera:create(g.uiEffectUtil.effSec(15),1,0,-90,90,0,0)arr:addObject(t_motion)if showTX then MotionFunc
=function()if not self._didClose then self:addCardDownCircleArm(cardId)end end t_motion=CCCallFunc:create(MotionFunc)arr:addObject(t_motion)end self.cards[
cardId].cardBackPnl:runAction(CCSequence:create(arr))end function addItem(self,tb,cardId)local id,type,num local parsed=tb
and g.util:parseDropsToTable(tb)or{}local t_reward=parsed[1]or{g.priceTypeConst.COPPER,0,500}self.cards[cardId].icon=g.
priceIconFactory:createIconByTable(t_reward,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)self.
t_itemName=g.priceIconFactory:getNameByTable(t_reward)local quality=g.priceIconFactory:getPriceQualityByTypeAndID(t_reward[1]
,t_reward[2])self.t_itemColor=ccc3(g.qualityColourConst.getColourByQualityId(quality))self.cards[cardId].cardImg:addChild(
self.cards[cardId].icon)self.cards[cardId].icon:setAnchorPoint(ccp(0.5,0.5))self.cards[cardId].icon:setPosition(ccp(ICONCONST
.x,ICONCONST.y))self.cards[cardId].nameBg:setVisible(true)self.cards[cardId].cardItemInfo:setText(self.t_itemName)self.cards[
cardId].cardItemInfo:setColor(self.t_itemColor)end function addCardUpArm(self,cardId)self.cards[cardId].cardUpArm=CCArmature:
create(TURNCARD_UP_ARM)g.uiEffectUtil.scaleArmatureOnce(self.cards[cardId].cardUpArm)local temp=self.cards[cardId].cardUpArm:getAnimation()temp:setMovementEventCallFunc(function(key,type)
if tonumber(type)==1 and self.cards and self.cards[cardId]and self.cards[cardId].cardUpArm and not tolua.isnull(self.cards[cardId].cardUpArm)then self.cards[cardId].cardUpArm:removeFromParentAndCleanup(true)end end)temp:play(TURNCARD_UP_ARM)self
.cards[cardId].cardImg:addNode(self.cards[cardId].cardUpArm)self.cards[cardId].cardUpArm:setPosition(ccp(0,0))end function
addCardDownArm(self,cardId)self.cards[cardId].cardDownArm=CCArmature:create(TURNCARD_DOWN_ARM)g.uiEffectUtil.scaleArmatureOnce(self.cards[cardId].cardDownArm)local temp=self.cards[cardId].
cardDownArm:getAnimation()temp:setMovementEventCallFunc(function(key,type)if tonumber(type)==1 and self.cards and self.cards[cardId]and self.cards[cardId].cardDownArm and not tolua.isnull(self.cards[cardId].cardDownArm)then self.cards[cardId].
cardDownArm:removeFromParentAndCleanup(true)end end)temp:play(TURNCARD_DOWN_ARM)self.cards[cardId].cardBackPnl:addNode(self.
cards[cardId].cardDownArm)self.cards[cardId].cardDownArm:setPosition(ccp(0,0))end function addCardDownCircleArm(self,cardId)
self.cards[cardId].cardDownCircleArm=CCArmature:create(TURNCARD_DOWN_CIRCLE_ARM)local temp=self.cards[cardId].
cardDownCircleArm:getAnimation()temp:play(TURNCARD_DOWN_CIRCLE_ARM)self.cards[cardId].cardBackPnl:addNode(self.cards[cardId].
cardDownCircleArm)self.cards[cardId].cardDownCircleArm:setPosition(ccp(0,0))end function loadRes(self)g.assetManager:loadRes(
string.format("%s%s",ARM_PATH,TURNCARD_UP_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH,TURNCARD_DOWN_ARM))g.
assetManager:loadRes(string.format("%s%s",ARM_PATH,TURNCARD_DOWN_CIRCLE_ARM))end function removeRes(self)g.assetManager:
removeRes(string.format("%s%s",ARM_PATH,TURNCARD_UP_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH,
TURNCARD_DOWN_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH,TURNCARD_DOWN_CIRCLE_ARM))end function getName(self
)return g.panelNameConst.turnCardPanel end function clear(self)self:removeRes()g.guideManager:unregister(self)super.clear(
self)end function getGuideName(self)return"TurnCardPanel"end function guideProcess(self,guideDto)self._guideDto=guideDto g.
guideManager:nextStep(guideDto)end function guideClear(self)if self._guideDto then self._guideDto=nil g.guideManager:
unregister(self)end end end end,true)_R("game/modules/turnCard/TurnCardProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(
_M,"ins",1057,"essentialData",685,"initData",36,"dispose",2)end)
