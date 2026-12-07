local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su
_R("game/modules/quicken/QuickWindow",function()return function(...)
module(...,seeall("lib.Class"),package.seeall)WINSIZE=CCDirector:sharedDirector():getWinSize()
function createWindow(self)local iconPath=g.resPathConst.PublicSource.."bg/public_bg_quickenwindow_bg.png"
self.new_more_icon=CCSprite:create(iconPath)g.layerManager.touchEffectLayer.quicken=self.new_more_icon
self.new_more_icon:setAnchorPoint(CCPoint(0.5,0.5))self.new_more_icon:setScale(0.68)self.new_more_icon:setVisible(false)self.new_more_icon:setOpacity(255*0.8)
self._dockPos=ccp(542,math.min(WINSIZE.height-26,608))
self.new_more_icon:setPosition(self._dockPos)
local iconPath=g.resPathConst.GameImage.."icon/item/quicken_window_off.png"self.new_more_icon_inner=CCSprite:create(iconPath)
self.new_more_icon_inner:setAnchorPoint(CCPoint(0.5,0.5))self.new_more_icon_inner:setPosition(ccp(self.new_more_icon:getContentSize().width*.5,self.new_more_icon:getContentSize().height*.5))
g.layerManager.touchEffectLayer.quicken_inner=self.new_more_icon_inner self.new_more_icon:addChild(self.new_more_icon_inner)
self.max=g.databaseManager.currentConfigReader:getQuickenMultipleMax()self.diff=(self.max-1)/g.databaseManager.currentConfigReader:getQuickenGearNum()
local speedNum=g.localDataManager:getNumber(g.pid..g.noteConst.NOTE_TIME_SCALE)or 0 speedNum=speedNum<=0 and(1+self.diff)or speedNum
local count=(speedNum-1)/self.diff self.lb_num=require("ui.BaseNumberImage"):new(g.numberImageConst.QUICKEN_WINDOW_NUM,0)
g.layerManager.touchEffectLayer.quicken_lb_num=self.lb_num self.lb_num:setText(math.ceil(count<=0 and 0 or count))
self.lb_num:setGap(-10)self.lb_num:setAnchorPoint(CCPoint(0.5,0.5))self.lb_num:setPosition(ccp(self.new_more_icon:getContentSize().width*.5-6,self.new_more_icon:getContentSize().height*.5-3))
self.new_more_icon:addChild(self.lb_num)local speed_open=CCUserDefault:sharedUserDefault():getBoolForKey(g.pid..g.noteConst.NOTE_QUICK_OPEN)
if speed_open then self.new_more_icon_inner:setVisible(false)self.lb_num:setVisible(true)else self.new_more_icon_inner:setVisible(true)
self.lb_num:setVisible(false)end return self.new_more_icon end
function addTouchEvent(self,layer)local priority_layout=g.touchPriorityManager:getPriorityByType(g.touchPriorityManager.TIPSLAYER)
self._rootLayout=CCLayerColor:create(ccc4(0,0,0,0))self._rootLayout:setTouchEnabled(true)local function onTouchTest(eventType,x,y)
if eventType=="began"then self.began_point={_x=x,_y=y}local localPoint=self.new_more_icon:getParent():convertToNodeSpace(ccp(x,y))
local rect=self.new_more_icon:boundingBox()if rect:containsPoint(localPoint)and g.layerManager.touchEffectLayer.quicken:isVisible()then
self.new_more_icon.isContainsPoint=false self.new_more_icon.move=false local localPoint=self.new_more_icon:getParent():convertToNodeSpace(ccp(x,y))
local rect=self.new_more_icon:boundingBox()self.new_more_icon.isContainsPoint=true return true end return false
elseif eventType=="moved"then self.move_point={_x=x,_y=y}if self.new_more_icon.isContainsPoint and self:getDistance(self.began_point,self.move_point)>=20 then
self.new_more_icon:stopAllActions()self.new_more_icon:setPosition(ccp(x,y))self.new_more_icon.move=true
self.new_more_icon:setOpacity(255)end elseif eventType=="ended"then if self.new_more_icon.move then if self.timeId~=-1 then
self.timeId=g.timerManager:removeTimer(self.timeId)self.timeId=-1 end local onTime=function()local array=CCArray:create()
array:addObject(CCMoveTo:create(0.1,self._dockPos or ccp(542,608)))
array:addObject(CCCallFunc:create(function()self.new_more_icon:setOpacity(255*0.8)end))self.new_more_icon:runAction(CCSequence:create(array))
end self.timeId=g.timerManager:addTimer(3,onTime,nil,1)else if self.new_more_icon.isContainsPoint and(not g.moduleManager:checkHasOpenPanel(g.panelNameConst.quickenPanel))then
g.moduleManager.open(g.panelNameConst.quickenPanel)end end self.new_more_icon.isContainsPoint=false self.new_more_icon.move=false
end end self._rootLayout:registerScriptTouchHandler(onTouchTest,false,priority_layout,true)self._rootLayout:setTouchMode(kCCTouchesOneByOne)
self._rootLayout:setTouchPriority(priority_layout)layer:addChild(self._rootLayout)end
function getDistance(self,point1,point2)local point={x=point1 ._x-point2 ._x,y=point1 ._y-point2 ._y}
return math.sqrt(point.x*point.x+point.y*point.y)end
function _hasOverlayBlockingGear(self)
local ok,blocked=pcall(function()
local lm=g and g.layerManager
if not lm then return false end
local function hasVisibleChild(layer)
if not layer or(tolua and tolua.isnull and tolua.isnull(layer))then return false end
local ch=layer:getChildren()
if not ch then return false end
for i=0,ch:count()-1 do
local n=ch:objectAtIndex(i)
if n and not(tolua and tolua.isnull and tolua.isnull(n))and n:isVisible()then
if not n.getChildrenCount or n:getChildrenCount()>0 then return true end
end
end
return false
end
if hasVisibleChild(lm.panelLayer)then return true end
local curScene=g.moduleManager and g.moduleManager.getCurrentSceneName and g.moduleManager.getCurrentSceneName()
if curScene and curScene~="game.modules.main.MainScene"and curScene~="game.modules.fight.FightScene"then return true end
return false
end)
return ok and blocked or false
end
function isShow(self)local level_limit=(tonumber(g.mainData and g.mainData.userdata and g.mainData.userdata.level)or 0)>=(tonumber(g.databaseManager.currentConfigReader:getQuickenLevelLimit())or 0)
local speed_open=CCUserDefault:sharedUserDefault():getBoolForKey(g.pid..g.noteConst.NOTE_QUICK_OPEN)local setting_visble=not CCUserDefault:sharedUserDefault():getBoolForKey(g.pid..g.noteConst.NOTE_TIME_SCALE_QUICK)
return level_limit and speed_open and setting_visble and(not self:_hasOverlayBlockingGear())end
function show(self)if g.layerManager.touchEffectLayer.quicken then g.layerManager.touchEffectLayer.quicken:setVisible(self:isShow())
end if not self._visGuardScheduled and CCDirector and CCDirector:sharedDirector()then
self._visGuardScheduled=true
CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(function()
if g and g.layerManager and g.layerManager.touchEffectLayer and g.layerManager.touchEffectLayer.quicken and not(tolua and tolua.isnull and tolua.isnull(g.layerManager.touchEffectLayer.quicken))then
local want=self:isShow()
if g.layerManager.touchEffectLayer.quicken:isVisible()~=want then
g.layerManager.touchEffectLayer.quicken:setVisible(want)
end
end
end,0.12,false)
end end function addBindable(self)g.mainData.userdata:bindSetter("level",self.show,self)end
function dispose(self)super.dispose(self)end
end end,true)
_R("game/modules/quicken/QuickenPanel",function(...) module(...,_SU"BasePanel",_PS)
function ctor(a,b,c)
super.ctor(a)
a.data=c
a:initData()
a:setBlackBg(true)
a:setOutSideClose(true)
a:initLayout()
end
function initData(a)
a.max=g.databaseManager.currentConfigReader:getQuickenMultipleMax()
a.diff=(a.max-1)/g.databaseManager.currentConfigReader:getQuickenGearNum()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_head_quicken")
a:addWidget(a.panel)
a.panel_num=a.panel:getUIByName("Panel_times")
a.gou=a.panel:getUIByName("Image_gou")
a.btn_start=a.panel:getUIByName("Button_start")
a.btn_stop=a.panel:getUIByName("Button_stop")
local b=CCUserDefault:sharedUserDefault():getBoolForKey(g.pid..g.noteConst.NOTE_TIME_SCALE_QUICK)
a.gou:setVisible(b)
if g.layerManager and g.layerManager.touchEffectLayer and g.layerManager.touchEffectLayer.quicken then
g.layerManager.touchEffectLayer.quicken:setVisible(not b)
end
a.quicken_lb_num=g.layerManager and g.layerManager.touchEffectLayer and g.layerManager.touchEffectLayer.quicken_lb_num
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.speedNum=g.localDataManager:getNumber(g.pid..g.noteConst.NOTE_TIME_SCALE)or 0
a.speedNum=a.speedNum<=0 and(1+a.diff)or a.speedNum
a:initNum()
a:initBtn()
end
function initNum(a)
local b=(a.speedNum-1)/a.diff
a.lb_num=g.baseNumberImage:new(g.numberImageConst.QUICKEN_NUM,0)
a.lb_num:setText("x"..math.ceil(b))
a.lb_num:setGap(-10)
a.panel_num:addChild(a.lb_num)
end
function initBtn(a)
local b=CCUserDefault:sharedUserDefault():getBoolForKey(g.pid..g.noteConst.NOTE_QUICK_OPEN)
a.btn_start:setVisible(not b)
a.btn_stop:setVisible(b)
end
function getName(a)return g.panelNameConst.quickenPanel end
function jiaSuBtnHandler(a)
a.speedNum=a.speedNum+a.diff
local b=g.databaseManager.currentConfigReader:getQuickenMultipleMax()
if a.speedNum>=b then
a.speedNum=b
end
a:setTimeScale()
end
function jianSuBtnHandler(a)
a.speedNum=a.speedNum-a.diff
if a.speedNum<=(1+a.diff)then
a.speedNum=(1+a.diff)
end
a:setTimeScale()
end
function jiaSuToMax(a)a.speedNum=a.max a:setTimeScale()end
function jianSuToMin(a)a.speedNum=1+a.diff a:setTimeScale()end
function setTimeScale(a)
local b=(a.speedNum-1)/a.diff
b=math.ceil(b)
if a.quicken_lb_num then a.quicken_lb_num:setText(b)end
a.lb_num:setText("x"..b)
g.localDataManager:setNumber(g.pid..g.noteConst.NOTE_TIME_SCALE,a.speedNum)
local c=CCUserDefault:sharedUserDefault():getBoolForKey(g.pid..g.noteConst.NOTE_QUICK_OPEN)
if c then
if _FIGHTLOGIC and(not _FIGHTLOGIC.allfight_over)and _FIGHTLOGIC.speed then
CCDirector:sharedDirector():getScheduler():setTimeScale(a.speedNum+_FIGHTLOGIC.speed)
else
CCDirector:sharedDirector():getScheduler():setTimeScale(a.speedNum)
end
else
if _FIGHTLOGIC and(not _FIGHTLOGIC.allfight_over)and _FIGHTLOGIC.speed then
CCDirector:sharedDirector():getScheduler():setTimeScale(_FIGHTLOGIC.speed)
else
CCDirector:sharedDirector():getScheduler():setTimeScale(1)
end
end
sendNotification(g.noteConst.NOTE_GAME_SPEED_CHANGE)
end
function createTabSound(a)
local b={}
b["Button_add"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add_max"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_reduce"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_reduce_min"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_start"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_stop"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_choose"]=g.soundConst.SOUND_SELECTED
return b
end
function createEventTable(a)
local b={}
b["Button_add"]=function()a:jiaSuBtnHandler()end
b["Button_add_max"]=function()a:jiaSuToMax()end
b["Button_reduce"]=function()a:jianSuBtnHandler()end
b["Button_reduce_min"]=function()a:jianSuToMin()end
b["Button_start"]=function()
CCUserDefault:sharedUserDefault():setBoolForKey(g.pid..g.noteConst.NOTE_QUICK_OPEN,true)
CCUserDefault:sharedUserDefault():flush()
a.btn_start:setVisible(false)
a.btn_stop:setVisible(true)
if _FIGHTLOGIC and(not _FIGHTLOGIC.allfight_over)and _FIGHTLOGIC.speed then
CCDirector:sharedDirector():getScheduler():setTimeScale(a.speedNum+_FIGHTLOGIC.speed)
else
CCDirector:sharedDirector():getScheduler():setTimeScale(a.speedNum)
end
g.layerManager.touchEffectLayer.quicken_inner:setVisible(false)
a.quicken_lb_num:setVisible(true)
sendNotification(g.noteConst.NOTE_GAME_SPEED_CHANGE)
end
b["Button_stop"]=function()
CCUserDefault:sharedUserDefault():setBoolForKey(g.pid..g.noteConst.NOTE_QUICK_OPEN,false)
CCUserDefault:sharedUserDefault():flush()
a.btn_start:setVisible(true)
a.btn_stop:setVisible(false)
if _FIGHTLOGIC and(not _FIGHTLOGIC.allfight_over)and _FIGHTLOGIC.speed then
CCDirector:sharedDirector():getScheduler():setTimeScale(_FIGHTLOGIC.speed)
else
CCDirector:sharedDirector():getScheduler():setTimeScale(1)
end
g.layerManager.touchEffectLayer.quicken_inner:setVisible(true)
a.quicken_lb_num:setVisible(false)
sendNotification(g.noteConst.NOTE_GAME_SPEED_CHANGE)
end
b["Image_choose"]=function()a:checkQuick()end
return b
end
function checkQuick(a)
local b=CCUserDefault:sharedUserDefault():getBoolForKey(g.pid..g.noteConst.NOTE_TIME_SCALE_QUICK)
a.gou:setVisible(not b)
CCUserDefault:sharedUserDefault():setBoolForKey(g.pid..g.noteConst.NOTE_TIME_SCALE_QUICK,not b)
CCUserDefault:sharedUserDefault():flush()
g.layerManager.touchEffectLayer.quicken:setVisible(not CCUserDefault:sharedUserDefault():getBoolForKey(g.pid..g.noteConst.NOTE_TIME_SCALE_QUICK))
end
function dispose(a)
a.panel=nil
g.layerManager.touchEffectLayer.quicken:setVisible(not CCUserDefault:sharedUserDefault():getBoolForKey(g.pid..g.noteConst.NOTE_TIME_SCALE_QUICK))
end end)
