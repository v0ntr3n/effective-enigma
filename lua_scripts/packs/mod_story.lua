local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/story/EnStoryProxy",function(...) module(...,seeall("lib.Class"),_PS)
storyManager=_RM("story.StoryManager"):ins()
storyProxy=_RM("story.StoryProxy"):ins()
_ins=nil
_B(_M,"ins",951)
function playStoryById(a,b,c)storyManager:playStoryById(b,c)end
function playStoryByIdArr(a,b,c)
local d=0
local function e()
d=d+1
if d>#b then
g.moduleManager.close(g.panelNameConst.storyPanel)
if c then c()end
return
end
a:playStoryById(b[d],e)
end
e()
end
function savePlayedIds(a,b)
storyProxy:checkDataAvialable(function()storyProxy:savePlayedIds(b)end)
end end)
_R("game/modules/story/StoryManager",function(...) module(...,seeall("lib.Class"),_PS)
StoryDto=_RS"story.StoryDto"
StoryEventManager=_RM"story.storyEvent.StoryEventManager"
_ins=nil
_B(_M,"ins",951)
function ctor(a)super.ctor(a)storyEventManager=StoryEventManager:new()end
_dto=nil _endCb=nil _curEventIndex=nil
function playStoryById(a,b,c,d)
if d==nil then d=true end
if d then
a._endCb=c
end
a._dto=a:createStoryDto(b)
a._curEventIndex=0
g.moduleManager.open(g.panelNameConst.storyPanel,{dto=a._dto})
end
function startPlayStoryEvent(a)
if a._curEventIndex~=0 then
Logger.showTrace("StoryManager.startPlayStoryEvent非法的开始")
return
end
a:_playNextStoryEvent()
end
function _playNextStoryEvent(a)
a._curEventIndex=a._curEventIndex+1
if a._curEventIndex>#a._dto.events then
Logger.showTrace("播放事件完毕")
a:endStory()
return
end
local function b()
a:_playNextStoryEvent()
end
storyEventManager:playStoryEvent(a._dto.events[a._curEventIndex],b)
end
_B(_M,"endStory",1033)
function createStoryDto(a,b)
local c=StoryDto:new()
c:setID(b)
return c
end end)
_R("game/modules/story/StoryProxy",function(...) module(...,_SC"BaseProxy",_PS)
StoryDto=_RS"story.StoryDto"
STORY_KEY="storyProxy"
_ins=nil
_B(_M,"ins",951)
function savePlayedIds(a,b)
if not b then return end
a:getAllPlayedStory()
local c=false
for d,e in ipairs(b)do
if not a._idMap[e]then
a._idMap[e]=true
c=true
a._ids[#a._ids+1]=e
local f=StoryDto:new()
f:setID(e)
a:_insertCopy(f.copyId)
end
end
if c then
g.mainData.configData:setConfig(STORY_KEY,a._ids)
end
end
function getAllPlayedStory(a)
if a._ids then return a._ids end
a._ids=g.mainData.configData:getConfig(STORY_KEY)or{}
a._idMap={}
for b,c in ipairs(a._ids)do
a._idMap[c]=true
end
if true then return a._ids end
return g.databaseManager.storyReader:getAllIds()
end
_chapterMap=nil _chapters=nil
function getAllStoryChapters(a)
if a._chapters then return a._chapters end
a._chapters={}
a._chapterMap={}
local b=a:getAllPlayedStory()
for c,d in ipairs(b)do
local e=StoryDto:new()
e:setID(d)
a:_insertCopy(e.copyId)
end
return a._chapters
end
function _insertCopy(a,b)
a._chapters=a._chapters or{}
a._chapterMap=a._chapterMap or{}
local c=g.databaseManager.copyReader:getCopyInfoById(b)
local d=c.chapterId
local e=a._chapterMap[d]
if e==nil then
a._chapterMap[d]={}
e=a._chapterMap[d]
table.insert(a._chapters,d)
end
for f,h in ipairs(e)do
if h==b then return end
end
table.insert(e,b)
end
function _checkHasChapter(a,b)if a._chapterMap then return a._chapterMap[b]end return false end
function getCopysByChapterId(a,b)return a._chapterMap[b]end
function essentialData(a)return{g.mainData.configData}end end)
_R("game/modules/story/eventSelect/StoryEventSelectPanel",function(...) module(...,_SU"BasePanel",_PS)
StoryEventManager=_RM"story.storyEvent.StoryEventManager"
_template=nil
_desLbl=nil
_eventLbl1=nil
_eventLbl2=nil
_dto=nil
_endCb=nil
function ctor(a,b,c)
super.ctor(a,b,c)
storyEventManager=StoryEventManager:new()
a:_initLayout()
a._endCb=c["cb"]
a:_resetData(c["dto"])
end
function _initLayout(a)
a._template=g.baseJsonUI:new("UI_story_chat")
a:addWidget(a._template)
a._desLbl=a._template:getUIByName("Label_title")
a._eventLbl1=a._template:getUIByName("Label_answer1")
a._eventLbl1:setTouchEnabled(true)
a._eventLbl2=a._template:getUIByName("Label_answer2")
a._eventLbl2:setTouchEnabled(true)
a._template:addEvent(a:_createEvents())
end
function _createEvents(a)
local b={}
b["Label_answer1"]=function()a:_linkEvent1()end
b["Label_answer2"]=function()a:_linkEvent2()end
return b
end
function _linkEvent2(a)
storyEventManager:delayPlayStoryEvent(a._dto.event2,a._endCb)
a:close()
end
function _linkEvent1(a)
storyEventManager:delayPlayStoryEvent(a._dto.event1,a._endCb)
a:close()
end
function _resetData(a,b)
a._dto=b
a._desLbl:setText(a._dto.des)
a._eventLbl1:setText(a._dto.text1)
a._eventLbl2:setText(a._dto.text2)
end
function getName(a)return g.panelNameConst.storyEventSelectPanel end
_B(_M,"dispose",224) end)
_R("game/modules/story/playMotion/StoryPlayMotionPanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",2321,"_initLayout",2)
function getName(a)return g.panelNameConst.storyPlayMotionPanel end
_B(_M,"dispose",224) end)
_R("game/modules/story/specialText/StorySpecialTextPanel",function(...) module(...,_SU"BasePanel",_PS)
LabelTyperDecorate=_RU"LabelTyperDecorate"
_template=nil
_bg=nil
_lbl=nil
_endCb=nil
function ctor(a,b,c)
super.ctor(a,b,c)
a:_initLayout()
a._endCb=c.cb
a:_resetData(c.dto)
a:setBlackBg(nil,255)
end
function _initLayout(a)
a._template=g.baseJsonUI:new("UI_story_special")
a:addWidget(a._template)
a._bg=a._template:getUIByName("Image_bg")
a._lbl=LabelTyperDecorate:new()
a._lbl:regLabel(a._template:getUIByName("Label_special"),function()a:_typerEnd()end)
end
function _typerEnd(a)
a:_clearTyperEndTimer()
if a._dto.endDelay and a._dto.endDelay>0 then
a._typerEndTimer=g.timerManager:addTimer(a._dto.endDelay,nil,function()a:_dialogEnd()end,1)
else
a:_dialogEnd()
end
end
_B(_M,"_clearTyperEndTimer",3195,"_dialogEnd",1033)
function _resetData(a,b)
a._dto=b
local c=b.bg
if not c then
a._bg:setVisible(false)
else
a._bg:setVisible(true)
a._bg:loadTexture(c)
end
local d=a._template:getUIByName("Label_special")
d:ignoreContentAdaptWithSize(true)
d:setText(b.text)
local e=d:getContentSize()
local f=e.width+40
local g=e.height+40
d:ignoreContentAdaptWithSize(false)
d:setSize(CCSize(f,g))
a._lbl:setText(b.text)
end
function getName(a)return g.panelNameConst.storySpecialTextPanel end
_B(_M,"dispose",3557) end)
_R("game/modules/story/storyDialog/StoryDialogPanel",function(...) module(...,_SU"BasePanel",_PS)
DialogDataDto=_RM"dialog.DialogDataDto"
StoryDialogSprite=_RM"dialog.StoryDialogSprite"
StoryConsts=_RC"StoryConsts"
_dialogSp=nil
_dialogDataDto=nil
function ctor(a,b,c)
super.ctor(a,b,c)
local d=c.dto
a._dialogDataDto=g.databaseManager.newDialogReader:getDialogDataDtoById(d.dialogId,1,true)
a:_initLayout()
local function e()
if c.cb then c.cb()end
end
a._dialogSp:setData(a._dialogDataDto,e)
end
function _initLayout(a)
a._dialogSp=StoryDialogSprite:new()
a._dialogSp:resetCatchData()
a:addWidget(a._dialogSp)
end
function getName(a)return g.panelNameConst.storyDialogPanel end
function dispose(a)
if a._dialogSp then
a._dialogSp:dispose()
a._dialogSp=nil
end
super.dispose(a)
end end)
_R("game/modules/story/storyEvent/StoryEventManager",function(...) module(...,seeall("lib.Class"),_PS)
StoryEventDto=_RS"story.StoryEventDto"
StoryConsts=_RC"StoryConsts"
MAX_INDEX=6
_endCb=nil
_eventDto=nil
_curEventIndex=nil
function delayPlayStoryEvent(a,b,c)
local function d()
a:playStoryEvent(b,c)
end
g.timerManager:addMsTimer(nil,1,d,1)
end
function playStoryEvent(a,b,c,d)
if d==nil then d=true end
if d then
a._endCb=c
end
a._eventDto=a:createStoryEventDto(b)
a:_resetStatus()
a:_playNextEvent()
end
function _resetStatus(a)a._curEventIndex=0 end
function _playNextEvent(a)
a._curEventIndex=a._curEventIndex+1
if a._curEventIndex>MAX_INDEX then
local function b()
if a._endCb then
a._endCb()
end
end
g.timerManager:addMsTimer(nil,1,b,1)
return
end
a:_dealEventByPrority(a._curEventIndex)
end
function _dealEventByPrority(a,b)a["_dealEvent"..b](a)end
function _dealEvent1(a)
if a._eventDto.specialEventDto then
Logger.showTrace("specialEventDto==========1")
local function b()
a:_playNextEvent()
end
sendNotification(StoryConsts.EVENT_TYPE_SPECIAL,{dto=a._eventDto.specialEventDto,cb=b})
else
a:_playNextEvent()
end
end
function _dealEvent2(a)
if a._eventDto.npcFaceArr then
Logger.showTrace("npcFaceEventDto==========2")
local function b()
a:_playNextEvent()
end
sendNotification(StoryConsts.EVENT_TYPE_NPC_FACE,{dtos=a._eventDto.npcFaceArr,cb=b})
else
a:_playNextEvent()
end
end
function _dealEvent3(a)
local b=true
local c=0
local function d()
c=c-1
if c==0 then
a:_playNextEvent()
end
end
if a._eventDto.popDialogEventDto then
Logger.showTrace("dialogEventDto==========3_0 dialog")
c=c+1
sendNotification(StoryConsts.EVENT_TYPE_POP_DIALOG,{dto=a._eventDto.popDialogEventDto,cb=d})
b=false
end
if a._eventDto.dialogEventDto then
Logger.showTrace("dialogEventDto==========3_1 dialog")
c=c+1
local function e()
g.moduleManager.close(g.panelNameConst.storyDialogPanel)
d()
end
g.moduleManager.open(g.panelNameConst.storyDialogPanel,{dto=a._eventDto.dialogEventDto,cb=e})
b=false
end
if a._eventDto.createNpcEventDto then
Logger.showTrace("dialogEventDto==========3_2 createNpc")
c=c+1
sendNotification(StoryConsts.EVENT_TYPE_CREATE_NPC,{dto=a._eventDto.createNpcEventDto,cb=d})
b=false
end
if a._eventDto.changeNpcActionEventDto then
Logger.showTrace("dialogEventDto==========3_3 changeNpcAction")
c=c+1
sendNotification(StoryConsts.EVENT_TYPE_CHANGE_NPC_ACTION,{dto=a._eventDto.changeNpcActionEventDto,cb=d})
b=false
end
if a._eventDto.moveNpcEventDto then
Logger.showTrace("dialogEventDto==========3_4 moveNpc")
c=c+1
sendNotification(StoryConsts.EVENT_TYPE_MOVE_NPC,{dto=a._eventDto.moveNpcEventDto,cb=d})
b=false
end
if a._eventDto.deleteNpcEventDto then
Logger.showTrace("dialogEventDto==========3_5 deleteNpc")
c=c+1
sendNotification(StoryConsts.EVENT_TYPE_DELETE_NPC,{dto=a._eventDto.deleteNpcEventDto,cb=d})
b=false
end
if b then
a:_playNextEvent()
end
end
function _dealEvent4(a)
if a._eventDto.selectEventDto then
Logger.showTrace("selectEventDto==========4")
local function b()
a:_playNextEvent()
end
g.moduleManager.open(g.panelNameConst.storyEventSelectPanel,{dto=a._eventDto.selectEventDto,cb=b})
else
a:_playNextEvent()
end
end
function _dealEvent5(a)
if a._eventDto.specialTextEventDto then
Logger.showTrace("specialTextEventDto==========5")
local function b()
g.moduleManager.close(g.panelNameConst.storySpecialTextPanel)
a:_playNextEvent()
end
g.moduleManager.open(g.panelNameConst.storySpecialTextPanel,{dto=a._eventDto.specialTextEventDto,cb=b})
else
a:_playNextEvent()
end
end
function _dealEvent6(a)
if a._eventDto.playMotionEventDto then
Logger.showTrace("playMotionEventDto==========6")
local function b()
g.moduleManager.close(g.panelNameConst.storyPlayMotionPanel)
a:_playNextEvent()
end
g.moduleManager.open(g.panelNameConst.storyPlayMotionPanel,{dto=a._eventDto.playMotionEventDto,cb=b})
else
a:_playNextEvent()
end
end
function createStoryEventDto(a,b)
local c=StoryEventDto:new()
c:setID(b)
return c
end end)
_R("game/modules/story/storyScene/SpecialEventSprite",function(...) module(...,_SU"BaseUI",_PS)_dto=nil _endCb=nil _img=nil
_B(_M,"ctor",1012)
function _initLayout(a)
a._img=ImageView:create()
a:addChild(a._img)
a._img:setTouchEnabled(true)
local function b(b,c)
if c==TOUCH_EVENT_ENDED then
a:_touchHandler()
end
end
a._img:addTouchEventListener(b)
end
_B(_M,"_touchHandler",1033)
function resetData(a,b,c)
a._dto=b
a._endCb=c
a._img:loadTexture("jsonUI/publicSource/public_point.png")
a._img:setSize(CCSize(b.touchRadiusArr[1]*2,b.touchRadiusArr[2]*2))
end
_B(_M,"createInstance",239) end)
_R("game/modules/story/storyScene/StoryNpc",function(...) module(...,_SU"BaseUI",_PS)
StoryNpcDto=_RS"story.StoryNpcDto"
StoryNpcFaceSprite=_RM"story.storyScene.StoryNpcFaceSprite"
_npcSp=nil
_npcDto=nil
function ctor(a)
super.ctor(a)
a._npcSp=nil
a._npcDto=StoryNpcDto:new()
end
function regNpcId(a,b)
a._npcDto:setID(b)
local c=g.databaseManager.heroReader:getRowById(a._npcDto.npcId)
if c.motion_id==nil then
Logger.showFatal("StoryNpc.regNpcId注册英雄出错了，没有找到英雄的motion_id，npcId是："..a._npcDto.npcId)
end
local d={type=g.modelConst.MT_USERSPRITE,motion_id=c.motion_id}
d.name=" "
local e=g.actionDisplayManager:getActionSprite(d)
e:setCheckRect(CCRect(-1000,-1000,2000,2000))
a:addChild(e)
e:setAnchorPoint(ccp(0.5,0))
a._npcSp=e
a._npcSp:setPosition(ccp(a._npcDto.pos[1],a._npcDto.pos[2]))
a._npcSp:playArmature(a:_getActionName(a._npcDto.actionId))
a._npcSp:setMovementLoopByName(a:_getActionName(a._npcDto.actionId),true)
end
function setPosition(a,b)a._npcSp:setPosition(b)end
function moveToPosition(a,b,c)a._npcSp:walkHeroToPos(ccp(b[1],b[2]),c)end
function playAction(a,b,c)
a._npcSp:setMovementLoopByName(a:_getActionName(b.actionId),b.isLoop)
if b.isLoop then
a._npcSp:playArmature(a:_getActionName(b.actionId))
if c then c()end
else
local d=1
local e=2
a._npcSp.motionArmature:getAnimation():setMovementEventCallFunc(function(a,b,f)
if b==d or b==e then
if c then c()end
end
end)
a._npcSp:playArmature(a:_getActionName(b.actionId))
end
end
function _getActionName(a,b)return g.fightConst.armatureAction[b]end
function showNpcFace(a,b,c)
local d=StoryNpcFaceSprite:new()
a._npcSp:addChild(d)
local function e()
if d then
d:dispose()
if d:getParent()then
d:removeFromParentAndCleanup(true)
end
end
if c then c()end
end
d:resetData(b.faceId,e)
local f=g.databaseManager.heroReader:getRowById(a._npcDto.npcId)
local h=f.height
local i=f.width or 0
d:setPosition(ccp(i/2,h+20))
end
function dispose(a)
if a._npcSp then
a._npcSp:dispose()
end
a._npcSp=nil
super.dispose(a)
end end)
_R("game/modules/story/storyScene/StoryNpcFaceSprite",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",129)
function _initLayout(a)a._img=ImageView:create()a:addChild(a._img)end
function resetData(a,b,c)
a._img:loadTexture("jsonUI/uiSource/UI_Chat/face/1.png")
a._timerId=g.timerManager:addTimer(1,nil,c,1)
end
_B(_M,"dispose",2,"createInstance",239) end)
_R("game/modules/story/storyScene/StoryPanel",function(...) module(...,_SU"BasePanel",_PS)
storyManager=_RM("story.StoryManager"):ins()
StoryConsts=_RC"StoryConsts"
StoryNpc=_RM"story.storyScene.StoryNpc"
SpecialEventSprite=_RM"story.storyScene.SpecialEventSprite"
_container=nil
_npcContainer=nil
_storyDto=nil
_npcArr=nil
function ctor(a,b,c)
super.ctor(a,b,c)
a:_initLayout()
a:_regNoter()
local d=0.0
local e=function(...)
a:_refreshData(c)
end
local f=CCSequence:createWithTwoActions(
CCDelayTime:create(d),
CCCallFunc:create(e)
)
a:runAction(f)
end
function _initLayout(a)
a._container=Layout:create()
a._npcContainer=CCNode:create()
a:_initBg()
a._container:setSize(g.config.visibleSize)
a._container:setTouchEnabled(true)
a:addWidget(a._container)
a:addChild(a._npcContainer)
end
function _createNpc(a,b)
local c=StoryNpc:new()
c:regNpcId(b)
a._npcContainer:addChild(c)
a._npcArr[b]=c
return c
end
function _refreshData(a,b)
a:_clearAllNpc()
a._storyDto=b["dto"]
a._npcArr={}
for c,d in ipairs(a._storyDto.npcs)do
a:_createNpc(d)
end
local e=a._storyDto.bg
e="gameImage/sceneBg/ceshi.jpg"
a._img:loadTexture(e)
storyManager:startPlayStoryEvent()
end
function _initBg(a)
a._img=ImageView:create()
a._img:setAnchorPoint(ccp(0,0.5))
a._img:setPositionY(320)
a._container:addChild(a._img)
end
function _specialHandler(a,b)
local c=b.data
local d=c.dto
local e=SpecialEventSprite:new()
a:addWidget(e)
e:setPosition(ccp(d.iconPos[1],d.iconPos[2]))
local function f()
if e then
e:dispose()
if e:getParent()then
e:removeFromParentAndCleanup(true)
end
end
if c.cb then
c.cb()
end
end
e:resetData(d,f)
end
function _npcFaceHandler(a,b)
local c=b.data
local d=c.dtos
local e=#d+1
local function f()
e=e-1
if e==0 then
if c.cb then c.cb()end
end
end
for g,h in ipairs(d)do
local i=d[g]
local j=a._npcArr[i.npcId]
if not j then Logger.showFatal(string.format("NPC表情，没有找到NPC ID %d",i.npcId))end
j:showNpcFace(i,f)
end
f()
end
function _createNpcHandler(a,b)
local c=b.data
local d=c.dto
local e=a:_createNpc(d.npcId)
e:setPosition(ccp(d.npcCreatePos[1],d.npcCreatePos[2]))
e:moveToPosition(d.npcTargetPos,c.cb)
end
function _npcActionHandler(a,b)
local c=b.data
local d=c.dto
local e=a._npcArr[d.npcId]
if not e then Logger.showFatal(string.format("切换NPC动作，没有找到NPC ID %d",d.npcId))end
e:playAction(d,c.cb)
end
function _moveNpcHandler(a,b)
local c=b.data
local d=c.dto
local e=a._npcArr[d.npcId]
if not e then Logger.showFatal(string.format("移动NPC，没有找到NPC ID %d",d.npcId))end
e:moveToPosition(d.targetPos,c.cb)
end
function _deleteNpcHandler(a,b)
local c=b.data
local d=c.dto
local e=a._npcArr[d.npcId]
if not e then Logger.showFatal(string.format("删除NPC，没有找到NPC ID %d",d.npcId))end
local function f()
if e then e:dispose()end
a._npcArr[d.npcId]=nil
local b=c.cb
if b then
b()
end
end
e:moveToPosition(d.targetPos,f)
end
function _popDialogHandler(a,b)
local c=b.data.dto
local d=ImageView:create()
d:loadTexture(string.format("%sbg/public_bg_popdialog%d.png",g.resPathConst.PublicSource,c.type))
local e=d:getContentSize()
local f=CCLabelTTF:create(c.text,"",26)
f:setColor(ccc3(0,0,0))
f:setAnchorPoint(ccp(0.5,0.5))
local h=c.duration/1000
if(c.type==1)then
d:setAnchorPoint(ccp(57/e.width,0))
f:setPosition(0,e.height*0.5)
else
d:setAnchorPoint(ccp(14/e.width,0))
f:setPosition(e.width*0.5,e.height*0.5+13)
end
d:addNode(f)
d:setZOrder(g.fightConst.MAXZORDER*2+4)
d:setPosition(ccp(c.pos[1],c.pos[2]))
a._container:addChild(d)
local i=CCArray:create()
i:addObject(CCDelayTime:create(h))
i:addObject(CCCallFunc:create(function()d:removeFromParentAndCleanup(true);if b.data.cb then b.data.cb()end end))
d:runAction(CCSequence:create(i))
end
function _regNoter(a)
regNotification(StoryConsts.EVENT_TYPE_SPECIAL,a._specialHandler,a)
regNotification(StoryConsts.EVENT_TYPE_NPC_FACE,a._npcFaceHandler,a)
regNotification(StoryConsts.EVENT_TYPE_CREATE_NPC,a._createNpcHandler,a)
regNotification(StoryConsts.EVENT_TYPE_CHANGE_NPC_ACTION,a._npcActionHandler,a)
regNotification(StoryConsts.EVENT_TYPE_MOVE_NPC,a._moveNpcHandler,a)
regNotification(StoryConsts.EVENT_TYPE_DELETE_NPC,a._deleteNpcHandler,a)
regNotification(StoryConsts.EVENT_TYPE_POP_DIALOG,a._popDialogHandler,a)
end
function _removeNoter(a)
removeNotification(StoryConsts.EVENT_TYPE_SPECIAL,a)
removeNotification(StoryConsts.EVENT_TYPE_NPC_FACE,a)
removeNotification(StoryConsts.EVENT_TYPE_CREATE_NPC,a)
removeNotification(StoryConsts.EVENT_TYPE_CHANGE_NPC_ACTION,a)
removeNotification(StoryConsts.EVENT_TYPE_MOVE_NPC,a)
removeNotification(StoryConsts.EVENT_TYPE_DELETE_NPC,a)
removeNotification(StoryConsts.EVENT_TYPE_POP_DIALOG,a)
end
function getName(a)return g.panelNameConst.storyPanel end
function _clearAllNpc(a)
if a._npcArr then
for b,c in pairs(a._npcArr)do
if c then
c:dispose()
end
end
a._npcArr=nil
end
end
function dispose(a)
a:_removeNoter()
a:_clearAllNpc()
super.dispose(a)
end
function reOpen(a,b)a:_refreshData(b)end end)
