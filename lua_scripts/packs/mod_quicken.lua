local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su
local _CANON_NOTE_KEYS={NOTE_TIME_SCALE="note_time_scale",NOTE_TIME_SCALE_QUICK="note_time_scale_quick",NOTE_QUICK_OPEN="note_quick_open",NOTE_GAME_SPEED_CHANGE="note_game_speed_change"}
local function _getMainNoteConst()
local ok,tmc=pcall(require,"core.TMContext")
local nc=(ok and type(tmc)=="table"and type(tmc.getMain)=="function"and tmc.getMain("noteConst"))or(type(g)=="table"and g.noteConst)or nil
return nc
end
local function _getPidNoteKey(noteKey)
if type(g)~="table"or g.pid==nil or tostring(g.pid)==""then return nil end
local nc=_getMainNoteConst()
local suffix=(type(nc)=="table"and nc[noteKey])or _CANON_NOTE_KEYS[noteKey]
if suffix==nil then return nil end
return tostring(g.pid)..tostring(suffix)
end
local function _isInTimeMachine()
local ok,tmc=pcall(require,"core.TMContext")
return ok and type(tmc)=="table"and((type(tmc.isInTM)=="function"and tmc.isInTM())or(type(tmc.isActive)=="function"and tmc.isActive()))or false
end
local function _getQuickenPanelName()
return(type(g)=="table"and type(g.panelNameConst)=="table"and g.panelNameConst.quickenPanel)or"game.modules.quicken.QuickenPanel"
end
local function _getValidQuickenNode(field)
if type(g)~="table"or type(g.layerManager)~="table"or not g.layerManager.touchEffectLayer then return nil end
local node=g.layerManager.touchEffectLayer[field or"quicken"]
if not node or(tolua and tolua.isnull and tolua.isnull(node))then return nil end
return node
end
_R(
"game/modules/quicken/QuickWindow",function()return function(...)module(...,seeall("lib.Class"),package.seeall)WINSIZE=
CCDirector:sharedDirector():getWinSize()function createWindow(self)local iconPath=g.resPathConst.PublicSource..
"bg/public_bg_quickenwindow_bg.png"self.new_more_icon=CCSprite:create(iconPath)g.layerManager.touchEffectLayer.quicken=self.
new_more_icon self.new_more_icon:setAnchorPoint(CCPoint(0.5,0.5))self.new_more_icon:setScale(0.68)self.new_more_icon:
setVisible(false)self.new_more_icon:setOpacity(255*0.8)self._dockPos=ccp(542,math.min(WINSIZE.height-26,608))self.
new_more_icon:setPosition(self._dockPos)local iconPath=g.resPathConst.GameImage.."icon/item/quicken_window_off.png"self.
new_more_icon_inner=CCSprite:create(iconPath)self.new_more_icon_inner:setAnchorPoint(CCPoint(0.5,0.5))self.
new_more_icon_inner:setPosition(ccp(self.new_more_icon:getContentSize().width*.5,self.new_more_icon:getContentSize().height*
.5))g.layerManager.touchEffectLayer.quicken_inner=self.new_more_icon_inner self.new_more_icon:addChild(self.
new_more_icon_inner)self.max=g.databaseManager.currentConfigReader:getQuickenMultipleMax()self.diff=(self.max-1)/g.
databaseManager.currentConfigReader:getQuickenGearNum()
local tsKey=_getPidNoteKey("NOTE_TIME_SCALE")
local speedNum=(tsKey and g.localDataManager and g.localDataManager:getNumber(tsKey))or 0
speedNum=speedNum<=0 and(1+self.diff)or speedNum local count=(speedNum-1)/self.diff self.lb_num=require(
"ui.BaseNumberImage"):new(g.numberImageConst.QUICKEN_WINDOW_NUM,0)g.layerManager.touchEffectLayer.quicken_lb_num=self.lb_num
self.lb_num:setText(math.ceil(count<=0 and 0 or count))self.lb_num:setGap(-10)self.lb_num:setAnchorPoint(CCPoint(0.5,0.5))
self.lb_num:setPosition(ccp(self.new_more_icon:getContentSize().width*.5-6,self.new_more_icon:getContentSize().height*.5-3))
self.new_more_icon:addChild(self.lb_num)
local qoKey=_getPidNoteKey("NOTE_QUICK_OPEN")
local speed_open=(qoKey~=nil)and CCUserDefault:sharedUserDefault():getBoolForKey(qoKey)or false
if speed_open then self.new_more_icon_inner:setVisible(false)self.lb_num:setVisible(true)else self.
new_more_icon_inner:setVisible(true)self.lb_num:setVisible(false)end return self.new_more_icon end function addTouchEvent(
self,layer)local priority_layout=g.touchPriorityManager:getPriorityByType(g.touchPriorityManager.TIPSLAYER)self._rootLayout=
CCLayerColor:create(ccc4(0,0,0,0))self._rootLayout:setTouchEnabled(true)local function onTouchTest(eventType,x,y)
local qNode=_getValidQuickenNode("quicken")
if not qNode or not self.new_more_icon or(tolua and tolua.isnull and tolua.isnull(self.new_more_icon))or not self.new_more_icon:getParent()then return false end
if eventType
=="began"then self.began_point={_x=x,_y=y}local localPoint=self.new_more_icon:getParent():convertToNodeSpace(ccp(x,y))local
rect=self.new_more_icon:boundingBox()if rect:containsPoint(localPoint)and qNode:isVisible()
then self.new_more_icon.isContainsPoint=false self.new_more_icon.move=false
self.new_more_icon.isContainsPoint=true return true
end return false elseif eventType=="moved"then self.move_point={_x=x,_y=y}if self.new_more_icon.isContainsPoint and self:
getDistance(self.began_point,self.move_point)>=20 then self.new_more_icon:stopAllActions()self.new_more_icon:setPosition(ccp(
x,y))self.new_more_icon.move=true self.new_more_icon:setOpacity(255)end elseif eventType=="ended"then if self.new_more_icon.
move then if self.timeId and self.timeId~=-1 and g and g.timerManager then self.timeId=g.timerManager:removeTimer(self.timeId)self.timeId=-1 end local onTime=function
()if not self.new_more_icon or(tolua and tolua.isnull and tolua.isnull(self.new_more_icon))then return end local array=CCArray:create()array:addObject(CCMoveTo:create(0.1,self._dockPos or ccp(542,608)))array:addObject(CCCallFunc:
create(function()if self.new_more_icon and not(tolua and tolua.isnull and tolua.isnull(self.new_more_icon))then self.new_more_icon:setOpacity(255*0.8)end end))self.new_more_icon:runAction(CCSequence:create(array))end
if g and g.timerManager then self.timeId=g.timerManager:addTimer(3,onTime,nil,1)end else local qp=_getQuickenPanelName()if self.new_more_icon.isContainsPoint and g and g.moduleManager and(not g.moduleManager:
checkHasOpenPanel(qp))then g.moduleManager.open(qp)end end self.
new_more_icon.isContainsPoint=false self.new_more_icon.move=false end end self._rootLayout:registerScriptTouchHandler(
onTouchTest,false,priority_layout,true)self._rootLayout:setTouchMode(kCCTouchesOneByOne)self._rootLayout:setTouchPriority(
priority_layout)layer:addChild(self._rootLayout)end function getDistance(self,point1,point2)local point={x=point1._x-point2.
_x,y=point1._y-point2._y}return math.sqrt(point.x*point.x+point.y*point.y)end function _hasOverlayBlockingGear(self)local ok,
blocked=pcall(function()local lm=g and g.layerManager if not lm then return false end local function hasVisibleChild(layer)if
not layer or(tolua and tolua.isnull and tolua.isnull(layer))then return false end local ch=layer:getChildren()if not ch then
return false end for i=0,ch:count()-1 do local n=ch:objectAtIndex(i)if n and not(tolua and tolua.isnull and tolua.isnull(n))
and n:isVisible()then if not n.getChildrenCount or n:getChildrenCount()>0 then return true end end end return false end if
hasVisibleChild(lm.panelLayer)then return true end local curScene=g.moduleManager and g.moduleManager.getCurrentSceneName and
g.moduleManager.getCurrentSceneName()if curScene and curScene~="game.modules.main.MainScene"and curScene~=
"game.modules.fight.FightScene"and curScene~="game.game_TM.modules_TM.main.MainScene"and curScene~=
"game.game_TM.modules_TM.fight.FightScene"and curScene~="game.game_TM.modules_TM.dota.DotaScene"and curScene~=
"game.modules.dota.DotaScene"and not string.find(curScene,"Fight")and not string.find(curScene,"fight")then return true end return false end)return ok and blocked or false end function isShow(self)
if type(g)~="table"or g.pid==nil or tostring(g.pid)==""then return false end
local qoKey=_getPidNoteKey("NOTE_QUICK_OPEN")
local tsqKey=_getPidNoteKey("NOTE_TIME_SCALE_QUICK")
if not qoKey or not tsqKey then return false end
local cfgReader=g.databaseManager and g.databaseManager.currentConfigReader
if not cfgReader or type(cfgReader.getQuickenLevelLimit)~="function"then return false end
local ud=CCUserDefault and CCUserDefault.sharedUserDefault and CCUserDefault:sharedUserDefault()
if not ud then return false end
local mainLv=tonumber(g.mainData and g.mainData.userdata and g.mainData.userdata.level)or 0
local tmLv=tonumber(g.mainData_TM and g.mainData_TM.userdata and g.mainData_TM.userdata.level)or 0
local level_limit=(math.max(mainLv,tmLv)>=1)or(math.max(mainLv,tmLv)>=(tonumber(cfgReader:getQuickenLevelLimit())or 0))
local setting_visble=not ud:getBoolForKey(tsqKey)
return level_limit and setting_visble and(not self:_hasOverlayBlockingGear())end
function _syncDockPos(self)local q=_getValidQuickenNode("quicken")if not q or q.move then return end local targetX=_isInTimeMachine()and 408 or 542 local targetY=math.min(WINSIZE.height-26,608)if not self._dockPos or self._dockPos.x~=targetX or self._dockPos.y~=targetY then self._dockPos=ccp(targetX,targetY)q:setPosition(self._dockPos)end end
function show(self)local qNode=_getValidQuickenNode("quicken")if qNode then self:_syncDockPos()qNode:setVisible(self:isShow())end
if not self._visGuardScheduled and CCDirector and CCDirector:
sharedDirector()then self._visGuardScheduled=true CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(function()
local q=_getValidQuickenNode("quicken")
if q then self:_syncDockPos()local want=self:isShow()if q:isVisible()~=want then q:setVisible(want)end end end,0.12,
false)end end function addBindable(self)if g and g.mainData and g.mainData.userdata then g.mainData.userdata:bindSetter("level",self.show,self)end end function dispose(self)super
.dispose(self)end end end,true)_R("game/modules/quicken/QuickenPanel",function(...)module(...,_SU"BasePanel",_PS)function
ctor(a,b,c)super.ctor(a)a.data=c a:initData()a:setBlackBg(true)a:setOutSideClose(true)a:initLayout()end function initData(a)a
.max=g.databaseManager.currentConfigReader:getQuickenMultipleMax()a.diff=(a.max-1)/g.databaseManager.currentConfigReader:
getQuickenGearNum()end function initLayout(a)a.panel=g.baseJsonUI:new("UI_head_quicken")a:addWidget(a.panel)a.panel_num=a.
panel:getUIByName("Panel_times")a.gou=a.panel:getUIByName("Image_gou")a.btn_start=a.panel:getUIByName("Button_start")a.
btn_stop=a.panel:getUIByName("Button_stop")
local tsqKey=_getPidNoteKey("NOTE_TIME_SCALE_QUICK")
local b=(tsqKey~=nil)and CCUserDefault:sharedUserDefault():getBoolForKey(tsqKey)or false
a.gou:setVisible(b)local qNode=_getValidQuickenNode("quicken")if qNode then qNode:setVisible(not b)end
a.quicken_lb_num=_getValidQuickenNode("quicken_lb_num")a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
local tsKey=_getPidNoteKey("NOTE_TIME_SCALE")
a.speedNum=(tsKey and g.localDataManager and g.localDataManager:getNumber(tsKey))or 0
a.speedNum=a.speedNum<=0 and(1+a.diff)or a.speedNum a:initNum()a:initBtn()a:initUiSpeedBtn()end function initUiSpeedBtn(a)if not a.btn_start or(tolua and tolua.isnull and tolua.isnull(a.btn_start))then return end local parent=a.btn_start:getParent()if not parent then return end local ub=a.btn_start:clone()ub:setName("Button_uiEffectSpeed")ub:setVisible(true)ub:setTouchEnabled(true)ub:setScale(0.86)local bx,by=a.btn_start:getPosition()local ch=a.panel:getUIByName("Image_choose")local cy=ch and ch:getPositionY()local ty=(cy and cy<by)and(cy-54)or(by-62)ub:setPosition(ccp(bx,ty))if ub.enableTitleStroke then ub:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)end ub:addTouchEventListener(function(_,ev)if ev==TOUCH_EVENT_ENDED then if AudioEngine and g.soundConst and g.soundConst.SOUND_UI_NORMAL_CLICK then pcall(AudioEngine.playEffectByID,g.soundConst.SOUND_UI_NORMAL_CLICK)end a:cycleUiEffectSpeed()end end)parent:addChild(ub,15)a.btn_uiEffectSpeed=ub a:_updateUiSpeedLabel()end function _updateUiSpeedLabel(a)if not a.btn_uiEffectSpeed or(tolua and tolua.isnull and tolua.isnull(a.btn_uiEffectSpeed))then return end local lbl=(g and g.uiEffectUtil and g.uiEffectUtil.getSpeedLabel and g.uiEffectUtil.getSpeedLabel())or"3x"a.btn_uiEffectSpeed:setTitleText("Hiệu ứng: "..lbl)end function cycleUiEffectSpeed(a)if g and g.uiEffectUtil and g.uiEffectUtil.cycleSpeedMode then g.uiEffectUtil.cycleSpeedMode()end a:_updateUiSpeedLabel()local lbl=(g and g.uiEffectUtil and g.uiEffectUtil.getSpeedLabel and g.uiEffectUtil.getSpeedLabel())or"3x"if g and g.alertSuspend and g.alertSuspend.showAlert then g.alertSuspend:showAlert("Tốc độ hiệu ứng UI: "..lbl)end end function initNum(a)local b=(a.speedNum-1)/
a.diff a.lb_num=g.baseNumberImage:new(g.numberImageConst.QUICKEN_NUM,0)a.lb_num:setText("x"..math.ceil(b))a.lb_num:setGap(-10
)a.panel_num:addChild(a.lb_num)end function initBtn(a)
local qoKey=_getPidNoteKey("NOTE_QUICK_OPEN")
local b=(qoKey~=nil)and CCUserDefault:sharedUserDefault():getBoolForKey(qoKey)or false
a.btn_start:setVisible(not b)a.btn_stop:setVisible(b)end function getName(a)return _getQuickenPanelName()end function jiaSuBtnHandler(a)a.speedNum=a.speedNum+a.diff local b=g.databaseManager.currentConfigReader:
getQuickenMultipleMax()if a.speedNum>=b then a.speedNum=b end a:setTimeScale()end function jianSuBtnHandler(a)a.speedNum=a.
speedNum-a.diff if a.speedNum<=(1+a.diff)then a.speedNum=(1+a.diff)end a:setTimeScale()end function jiaSuToMax(a)a.speedNum=a
.max a:setTimeScale()end function jianSuToMin(a)a.speedNum=1+a.diff a:setTimeScale()end function setTimeScale(a)local b=(a.
speedNum-1)/a.diff b=math.ceil(b)if a.quicken_lb_num and not(tolua and tolua.isnull and tolua.isnull(a.quicken_lb_num))then a.quicken_lb_num:setText(b)end a.lb_num:setText("x"..b)
local tsKey=_getPidNoteKey("NOTE_TIME_SCALE")
if tsKey and g and g.localDataManager then g.localDataManager:setNumber(tsKey,a.speedNum)end
local qoKey=_getPidNoteKey("NOTE_QUICK_OPEN")
local c=(qoKey~=nil)and CCUserDefault:sharedUserDefault():getBoolForKey(qoKey)or false
if c then if _FIGHTLOGIC and(not _FIGHTLOGIC.allfight_over)and _FIGHTLOGIC.
speed then CCDirector:sharedDirector():getScheduler():setTimeScale(a.speedNum+_FIGHTLOGIC.speed)else CCDirector:
sharedDirector():getScheduler():setTimeScale(a.speedNum)end else if _FIGHTLOGIC and(not _FIGHTLOGIC.allfight_over)and
_FIGHTLOGIC.speed then CCDirector:sharedDirector():getScheduler():setTimeScale(_FIGHTLOGIC.speed)else CCDirector:
sharedDirector():getScheduler():setTimeScale(1)end end local nc=_getMainNoteConst()if nc and nc.NOTE_GAME_SPEED_CHANGE then sendNotification(nc.NOTE_GAME_SPEED_CHANGE)end end function
createTabSound(a)local b={}b["Button_add"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_add_max"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_reduce"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_reduce_min"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_start"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_stop"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Image_choose"]=g.soundConst.SOUND_SELECTED return b end function createEventTable(a)local b={}b[
"Button_add"]=function()a:jiaSuBtnHandler()end b["Button_add_max"]=function()a:jiaSuToMax()end b["Button_reduce"]=function()a
:jianSuBtnHandler()end b["Button_reduce_min"]=function()a:jianSuToMin()end b["Button_start"]=function()
local qoKey=_getPidNoteKey("NOTE_QUICK_OPEN")
if qoKey then CCUserDefault:sharedUserDefault():setBoolForKey(qoKey,true)CCUserDefault:sharedUserDefault():flush()end
a.btn_start:setVisible(false)a.btn_stop:setVisible(true)if _FIGHTLOGIC and(not _FIGHTLOGIC.allfight_over)and _FIGHTLOGIC.speed
then CCDirector:sharedDirector():getScheduler():setTimeScale(a.speedNum+_FIGHTLOGIC.speed)else CCDirector:sharedDirector():
getScheduler():setTimeScale(a.speedNum)end
local qi=_getValidQuickenNode("quicken_inner")if qi then qi:setVisible(false)end
if a.quicken_lb_num and not(tolua and tolua.isnull and tolua.isnull(a.quicken_lb_num))then a.quicken_lb_num:setVisible(true)end
local nc=_getMainNoteConst()if nc and nc.NOTE_GAME_SPEED_CHANGE then sendNotification(nc.NOTE_GAME_SPEED_CHANGE)end end b["Button_stop"]=function()
local qoKey=_getPidNoteKey("NOTE_QUICK_OPEN")
if qoKey then CCUserDefault:sharedUserDefault():setBoolForKey(qoKey,false)CCUserDefault:sharedUserDefault():flush()end
a.btn_start:setVisible(true)a.btn_stop:setVisible(false)if _FIGHTLOGIC and(not _FIGHTLOGIC.allfight_over)and _FIGHTLOGIC.speed
then CCDirector:sharedDirector():getScheduler():setTimeScale(_FIGHTLOGIC.speed)else CCDirector:sharedDirector():getScheduler(
):setTimeScale(1)end
local qi=_getValidQuickenNode("quicken_inner")if qi then qi:setVisible(true)end
if a.quicken_lb_num and not(tolua and tolua.isnull and tolua.isnull(a.quicken_lb_num))then a.quicken_lb_num:setVisible(false)end
local nc=_getMainNoteConst()if nc and nc.NOTE_GAME_SPEED_CHANGE then sendNotification(nc.NOTE_GAME_SPEED_CHANGE)end end b["Image_choose"]=function()a:checkQuick()end return b end function
checkQuick(a)local tsqKey=_getPidNoteKey("NOTE_TIME_SCALE_QUICK")if not tsqKey then return end
local b=CCUserDefault:sharedUserDefault():getBoolForKey(tsqKey)a.gou:
setVisible(not b)CCUserDefault:sharedUserDefault():setBoolForKey(tsqKey,not b)CCUserDefault
:sharedUserDefault():flush()local qNode=_getValidQuickenNode("quicken")if qNode then qNode:setVisible(not CCUserDefault:sharedUserDefault():
getBoolForKey(tsqKey))end end function dispose(a)a.btn_uiEffectSpeed=nil a.panel=nil
local qNode=_getValidQuickenNode("quicken")local tsqKey=_getPidNoteKey("NOTE_TIME_SCALE_QUICK")
if qNode and tsqKey then qNode:setVisible(not CCUserDefault:sharedUserDefault():getBoolForKey(tsqKey))end end end)
