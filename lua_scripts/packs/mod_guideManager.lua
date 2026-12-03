local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc
_R("game/modules/guideManager/GuideManager",function(...) module(...,seeall("lib.Class"),_PS)
proxy=_RM("guideManager.GuideManagerProxy"):ins()
copyProxy=_RM("copy.CopyProxy"):ins()
enDialogProxy=_RM("dialog.EnDialogProxy"):ins()
copyInfoDataController=_RM("copy.copyPanel.CopyInfoDataController"):ins()
GuideDto=_RS"guide.GuideDto"
GuideConst=_RC"GuideConst"
GUIDE_SAVE_TYPE_END=2
GUIDE_SAVE_TYPE_START_AND_END=3
BEGIN_ID=58
END_ID=240
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a._isSetUp=false
a.mainGuideRunning=false
a.onceGuideRunning=false
a._guideDtoMap=nil
a._currentStep=-1
a._instanceMap={}
end
function run(a)
a:addTouchLayer()
if g.isNewPlayer then
BEGIN_ID=10601
end
local function b()
copyProxy:checkDataAvialable(function()a:_dataAviable()
end)
end
proxy:checkDataAvialable(b)
end
function addTouchLayer(a)
local b=TouchGroup:create()
a.layer=a:createLayer1()
b:addWidget(a.layer)
g.layerManager.guideLayer:addChild(b)
b:setTouchPriority(-99999)
end
_B(_M,"createLayer1",5378)
function removeTouchLayer(a)
if a.layer then a.layer:removeFromParentAndCleanup(true)a.layer=nil end
end
function getCompleteOnceGuide(a)return g.mainData.configData:getConfig("guide_once_ids")end
function checkHasCompleteByOnceGuideId(a,b)
local c=a:getCompleteOnceGuide()or{}
for d,e in ipairs(c)do
if tonumber(e)==tonumber(b)then
return true
end
end
return false
end
function saveCompleteOnceGuide(a,b)
if a:checkHasCompleteByOnceGuideId(b)then return end
local c=a:getCompleteOnceGuide()or{}
c[#c+1]=tonumber(b)
g.mainData.configData:setConfig("guide_once_ids",c)
end
function getNotCompleteOnceGuideIds(a)
local b=GuideConst.GUIDE_ONCE_IDS
local c={}
for d,e in ipairs(b)do
if not a:checkHasCompleteByOnceGuideId(e)then
c[#c+1]=e
end
end
return c
end
function _isFirstFighten(a)
return g.mainData.configData:getConfig("is_first_fighten")or a._currentStep~=BEGIN_ID
end
function saveFirstFighten(a)g.mainData.configData:setConfig("is_first_fighten",true)end
function setIsNotSaveGuide(a,b)a._isNotSaveGuide=b end
function saveGuideId(a,b)
if a._isNotSaveGuide then return end
local c=g.mainData.configData:getConfig("guide_save_id")or{}
b=tonumber(b)
g.mainData.configData:setConfig("guide_id",b)
c[#c+1]=tonumber(b)
g.mainData.configData:setConfig("guide_save_id",c)
end
function forceEndGuide(a)
a:saveGuideId(END_ID)
g.mainData.configData:setConfig("guide_once_ids",GuideConst.GUIDE_ONCE_IDS)
a._hasOnceGuide=false
a.mainGuideRunning=false
a.onceGuideRunning=false
a:_uninstall()
end
function _dataAviable(a)
a._currentStep=g.mainData.configData:getConfig("guide_id")
print(a._currentStep,"--------self._currentStep-----%s",a._currentStep)
local b=GuideConst.FIRST_COPY_CHAPTER_ID
local function c()
if a._currentStep==nil and copyProxy:isFirstFight(100101)==false then
a._currentStep=50
end
a:_checkInitGuide()
end
copyInfoDataController:checkChapterDataReady(b,function()
copyInfoDataController:checkChapterDataReady(1001,c)
end)
end
function checkHasCompleteOnceGuide(a)
local b=a:getNotCompleteOnceGuideIds()
Logger.showInfo("qw--checkHasCompleteOnceGuide--%s",b)
return#b>0
end
function _checkInitGuide(a)
a._hasOnceGuide=a:checkHasCompleteOnceGuide()
if a:_isGuideEnd()then
if a._hasOnceGuide then
a._guideDtoMap=a:_initGuideDtoMap()
a:_setupOnceGuide()
end
a:_gotoTownScene()
else
a:_setup()
a:_gotoTownScene()
end
end
function _isGuideEnd(a)return a._currentStep==END_ID end
function jump(a,b)
if(not a._isSetUp)and(not a._hasOnceGuide)then return end
if b and b.jump then
a:checkSaveStat(b)
Logger.showInfo("jump===%s",b.jump)
local c=b.jump
g.guideUIManager:closeGuideDialog()
g.guideUIManager:closeGuideFrame()
g.guideUIManager:unlockScreen()
g.guideUIManager:hideBlack()
if#c<1 then
return
end
if not b.isOnceType then
if(not a._isSetUp)then return end
a._currentStep=c[1]
if not a:_checkGuideProcess(a:getCurStepName())then
a:checkExtraConditonFunc()
end
if#c>1 then
a:saveGuideId(c[2])
end
if#c>2 and c[3]==1 then
a.mainGuideRunning=false
end
else
if not a._hasOnceGuide then return end
if c[1]~=""then
a._onceGuideDto=a._guideDtoMap[c[1]]
end
if#c>1 then
a:saveCompleteOnceGuide(c[2])
end
if#a:getNotCompleteOnceGuideIds()==0 then
a._hasOnceGuide=false
return
end
if c[1]==""then
return
end
a:_checkOnceGuideProcess(a._onceGuideDto.name)
end
end
end
function getCurStepDto(a)
print("getCurStepDto=====",a._isSetUp,a._currentStep)
if not a._isSetUp then return nil end
if a._currentStep==-1 then return nil end
return a._guideDtoMap[a._currentStep]
end
function getCurStepDtoOnce(a)if not a._isSetUp then return nil end return a._onceGuideDto end
function getCurStepName(a)
if not a._isSetUp then return nil end
if a._currentStep==-1 then return nil end
print("oooooo------self._currentStep",a._currentStep)
return a._guideDtoMap[a._currentStep].name
end
function _setup(a)
if not a._isSetUp then
g.mainData.guideData.hasGuide=true
a._guideDtoMap=a:_initGuideDtoMap()
a._isSetUp=true
if a._currentStep then
local b=a._guideDtoMap[a._currentStep]
a._currentStep=b.nextLeadId
else
print("=========BEGIN_ID",BEGIN_ID,g.isNewPlayer and 10601 or 58,g.isNewPlayer)
a._currentStep=BEGIN_ID
end
a:checkExtraConditonFunc()
if g.isControl==true then
a:_showTestUI()
end
end
end
function _setupOnceGuide(a)
if not a._isSetUp then
g.mainData.guideData.hasGuide=true
a._isSetUp=true
a:checkExtraConditonFunc()
if g.isControl==true then
a:_showTestUI()
end
end
end
function checkExtraConditonFunc(a)
local b=a:getCurStepDto()
if b~=nil and b.extraConditonFunc then
if a[b.extraConditonFunc](a,b)then
a:jump(b)
end
end
end
function checkSwitchIsOpened(a,b)
if b.openSwitch then
return a:_checkOpenSwitch(b.openSwitch)
else
Logger.showFatal("extraConditonFunc=======")
end
end
function unregister(a,b)
if(a._isSetUp or a._hasOnceGuide)and b then
local c=b:getGuideName()
a._instanceMap[c]=nil
b:guideClear()
end
end
function register(a,b)
if(a._isSetUp)or a._hasOnceGuide then
local c=b:getGuideName()
if a._instanceMap[c]then a._instanceMap[c]=nil end
a._instanceMap[c]=b
if(a._isSetUp)and a.onceGuideRunning~=true then
a:_checkGuideProcess(c)
end
if a._hasOnceGuide and a.mainGuideRunning~=true then
a:_checkOnceGuideProcess(c)
end
end
end
function getMainGuideRunningState(a)
if a.mainGuideRunning==nil then
return false
end
return a.mainGuideRunning
end
function setMainGuideRunningState(a,b)a.mainGuideRunning=b end
function getOnceGuideRunningState(a)
if a.onceGuideRunning==nil then
return false
end
return a.onceGuideRunning
end
function getCurOnceGuideDto(a,b)
if a._onceGuideDto then return a._onceGuideDto end
local c=a:getNotCompleteOnceGuideIds()
local d=nil
for e,f in ipairs(c)do
d=a._guideDtoMap[f]
if d.name==b and a:_checkOpenSwitch(d.openSwitch)then
return d
end
end
return nil
end
function _checkOnceGuideProcess(a,b)
local c=a:getCurOnceGuideDto(b)
Logger.showInfo("qw_checkOnceGuideProcess--%s,%s",c,b)
Logger.showInfo("self._onceGuideDto --%s",a._onceGuideDto)
if c and c.name==b then
local d=a._instanceMap[c.name]
if d then
Logger.showInfo("guideInstance[checkOnceGuide]--%s",c.extraConditonFuncOnce)
if c.extraConditonFuncOnce==true and d:checkOnceGuide(c)==false then
Logger.showInfo("1guideInstance[checkOnceGuide]--%s",c.extraConditonFuncOnce)
return
end
a.onceGuideRunning=true
if a._isLockScreen then
g.guideUIManager:unlockScreen()
end
g.guideUIManager:showGuideDialog(c.dialogId,c.dialogAdaptType)
d:guideProcess(c)
g.mainData.guideData.is_stat_lock=0
if c.isLockStat==1 then
g.mainData.guideData.is_stat_lock=c.isLockStat
end
end
end
end
function _checkGuideProcess(a,b)
local c=a:getCurStepDto()
if c and c.name==b and(not c.openSwitch or a:_checkOpenSwitch(c.openSwitch))then
local d=a._instanceMap[c.name]
print("guideInstance -------",d)
if d then
a.mainGuideRunning=true
if a._isLockScreen then
g.guideUIManager:unlockScreen()
end
Logger.showInfo("curStepDto 2-- %s",c)
g.guideUIManager:showGuideDialog(c.dialogId,c.dialogAdaptType)
d:guideProcess(c)
g.mainData.guideData.is_stat_lock=0
if c.isLockStat==1 then
g.mainData.guideData.is_stat_lock=c.isLockStat
end
end
return true
end
return false
end
function nextStep(a,b,c)
Logger.showInfo("@function [parent=#GuideManager] nextStep -- %s",b)
if(not a._isSetUp)then return end
Logger.showInfo("@function [parent=#GuideManager] nextStep -- %s",b)
if(not b)then return end
Logger.showInfo("@function [parent=#GuideManager] nextStep -- %s",b)
if a.mainGuideRunning==false and a.onceGuideRunning==false then
return
end
g.mainData.guideData.is_stat_lock=false
a:checkSaveStat(b)
a:checkSave(b)
print(b.id,b.nextId," next guide id ----------------")
g.guideUIManager:closeGuideDialog()
g.guideUIManager:closeGuideFrame()
g.guideUIManager:unlockScreen()
g.guideUIManager:hideBlack()
local d=a._instanceMap[a:getCurStepName()]
if d then
d:guideClear()
end
if b.triggerDialog then
enDialogProxy:showDialog(b.triggerDialog)
end
if not b.isOnceType then
if b.isBreakOut==true then
a.mainGuideRunning=false
sendNotification(g.noteConst.NOTE_GUIDE_MAINGUIDE_BREAKOUT,{guide_main_breakout=true})
end
if(not a._isSetUp)then return end
local e=b.nextId
if c then e=b.nextId2 end
a._currentStep=e
if a:_isGuideEnd()and a:checkHasCompleteOnceGuide()==false then
a:_uninstall()
return
end
if b.isLock2Next then
g.guideUIManager:lockScreen(ccp(0,0),0,0)
a._isLockScreen=true
end
print("nextStep-------",a._currentStep)
if not a:_checkGuideProcess(a:getCurStepDto().name)then
a:checkExtraConditonFunc()
end
else
if b.isOnceBreakOut==true then
a.onceGuideRunning=false
sendNotification(g.noteConst.NOTE_GUIDE_ONCEGUIDE_BREAKOUT)
end
local f=b.nextId
if c then f=b.nextId2 end
if a._onceGuideDto~=nil and a._onceGuideDto.id~=b.id then
Logger.showInfo("self._onceGuideDto--%s,%s,%s",b.id,a._onceGuideDto.nextId,a._onceGuideDto)
return
end
if f==""or(not f)then a._onceGuideDto=nil;return end
if b.isLock2Next then
g.guideUIManager:lockScreen(ccp(0,0),0,0)
a._isLockScreen=true
end
a._onceGuideDto=a._guideDtoMap[f]
a:_checkOnceGuideProcess(a._onceGuideDto.name)
end
end
function checkSave(a,b)
if b.isOnceType then
if a._hasOnceGuide then
if a:_checkIsSave(b)then
if b.saveId and b.saveId~=0 then
a:saveCompleteOnceGuide(b.saveId)
else
a:saveCompleteOnceGuide(b.id)
end
end
end
return
elseif b.isOnceType==false then
if a:_checkIsSave(b)then
if b.saveId and b.saveId~=0 then
a:saveCompleteOnceGuide(b.saveId)
else
a:saveCompleteOnceGuide(b.id)
end
end
end
if not a._isSetUp then return end
if a:_checkIsSave(b)then
if b.saveId and b.saveId~=0 then
a:saveGuideId(b.saveId)
else
a:saveGuideId(b.id)
end
end
end
function _checkIsSave(a,b)
return b.type==GUIDE_SAVE_TYPE_END or b.type==GUIDE_SAVE_TYPE_START_AND_END
end
function _checkOpenSwitch(a,b)
if not b then return true end
return g.mainData.openSwitchData:isAlreadyOpen(b)
end
function _uninstall(a)
if a._isSetUp then
g.mainData.guideData.hasGuide=false
g.guideUIManager:closeGuideDialog()
g.guideUIManager:closeGuideFrame()
g.guideUIManager:unlockScreen()
g.guideUIManager:hideBlack()
a._currentStep=-1
a._isSetUp=false
a:_removeTestUI()
end
end
function _gotoTownScene(a)
if a:_isGuideEnd()then
g.loadingManager:showMainLoading()
g.moduleManager.open(g.sceneNameConst.mainScene)
return
end
if not a.copyProxy:isFirstFight(100101)then
g.loadingManager:showMainLoading()
end
g.moduleManager.open(g.sceneNameConst.mainScene,nil,nil,true)
end
function checkIsGuide(a)return a._isSetUp end
function _initGuideDtoMap(a)
local b=require("game.modules.guide.GuideConfig")
if g.isNewPlayer then
b=require("game.modules.guide.GuideConfigNew")
end
local c={}
for d,e in pairs(b)do
local f=GuideDto:new()
f.id=d
f.nextId=e.nextId
f.nextId2=e.nextId2
f.type=e.type
f.name=e.name
f.subFlag=e.subFlag
f.isLock2Next=(e.isLock2Next==1)
f.isLock=(e.isLock==1)
f.isBlackBg=(e.isBlackBg==1)
f.saveId=e.saveId
f.nextLeadId=e.nextLeadId
f.extraConditonFunc=e.extraConditonFunc
f.jump=e.jump
f.dialogId=e.dialogId
f.dialogAdaptType=e.dialogAdaptType
f.isOnceType=e.isOnceType
f.openSwitch=e.openSwitch
f.triggerDialog=e.triggerDialog
f.stat=e.stat
f.isLockStat=e.isLockStat
f.extraConditonFuncOnce=e.extraConditonFuncOnce
f.isBreakOut=e.isBreakOut
f.isOnceBreakOut=e.isOnceBreakOut
f.isShowCircle=e.isShowCircle
c[d]=f
end
return c
end
function _showTestUI(a)
if not g.isControl or g.openTest then return end
a._guideTestUI=TouchGroup:create()
g.layerManager.loadingLayer:addChild(a._guideTestUI,9999)
a._guideTestUI:setTouchPriority(-9999)
local b=require("ui.Button")
local c={"jsonUI/publicSource/title/public_title_xiaobishua.png","jsonUI/publicSource/title/public_title_xiaobishua.png","jsonUI/publicSource/title/public_title_xiaobishua.png"}
local d=b:new{title=lang("jump_guide"),onClick=function()a:forceEndGuide()end,bgs=c,}
d:setPosition(ccp(475,590))
a._guideTestUI:addWidget(d)
local e=nil
local f=nil
e=b:new{title=lang("save_guide"),onClick=function()f:setVisible(true);e:setVisible(false);a:setIsNotSaveGuide(false)end,bgs=c,}
f=b:new{title=lang("not_save_guide"),onClick=function()f:setVisible(false);e:setVisible(true);a:setIsNotSaveGuide(true)end,bgs=c,}
e:setPosition(ccp(645,590))
f:setPosition(ccp(645,590))
a._guideTestUI:addWidget(e)
a._guideTestUI:addWidget(f)
f:setVisible(true);
e:setVisible(false);
end
function _removeTestUI(a)
if a._guideTestUI then
a._guideTestUI:removeFromParentAndCleanup(true)
a._guideTestUI=nil
end
end
function checkSaveStat(a,b)
if b.stat then
a:saveStat(b.stat)
end
end
function saveStat(a,b)g.stat.sendStat(b)end end)
_R("game/modules/guideManager/GuideManagerProxy",function(...) module(...,_SC"BaseProxy",_PS)
_B(_M,"ctor",223)
function essentialData(a)
return{g.mainData.configData,g.mainData.guideData,g.mainData.userdata,g.mainData.copyData,g.mainData.bagData}
end
_ins=nil
_B(_M,"ins",951) end)
_R("game/modules/guideManager/GuideUIManager",function(...) module(...,seeall("lib.Class"),_PS)
GuideDialogUI=_RM"guide.GuideDialogUI"
GuideFrameHandUI=_RM"guide.GuideFrameHandUI"
GUIDE_CLICK_ARMATURE_URL="guide/xinshouyindao"
_ins=nil
_B(_M,"ins",951)
function lockScreen(a,b,c,d,e)
a:unlockScreen()
a._clickEventControllerLayer=CCLayer:create()
g.layerManager.guideLayer:addChild(a._clickEventControllerLayer,999)
local f=false
local h=g.util:adapterPosition(b,true)
local function i(i,j,k)
if i=="began"then
if(j>h.x-c and j<h.x+c)and(k>h.y-d and k<h.y+d)then return false end
if e~=nil and type(e)=="function"then
e()
end
if b.x~=0 and b.y~=0 and(not f)then
f=true
g.assetManager:loadRes(GUIDE_CLICK_ARMATURE_URL)
local l=CCArmature:create("chufa")
local m=l:getAnimation()
m:play("chufa",-1,-1,0)
a._clickEventControllerLayer:addChild(l)
l:setPosition(b)
m:setMovementEventCallFunc(function(a,b)
if tonumber(b)==1 then
l:setVisible(false)
l:removeFromParentAndCleanup(true)
f=false
end
end)
end
return true
end
end
a._clickEventControllerLayer:setTouchEnabled(true)
a._clickEventControllerLayer:setContentSize(g.config.designSize)
local j=g.touchPriorityManager:getPriorityByType(g.touchPriorityManager.GUIDELAYER)
a._clickEventControllerLayer:registerScriptTouchHandler(i,false,j,true)
a._clickEventControllerLayer:setTouchMode(kCCTouchesOneByOne)
a._clickEventControllerLayer:setTouchPriority(j)
end
function setBlack(a,b,c,d)
a:hideBlack()
a._blackBg=Layout:create()
g.layerManager.guideLayer:addChild(a._blackBg,-1);
local e=CCSprite:create();
local f=ImageView:create()
f:loadTexture("gameImage/icon/copy/copy_1.png")
f:setScaleX(c*2/f:getSize().width)
f:setScaleY(d*2/f:getSize().height)
f:setSize(CCSize(c*2,d*2))
e:addChild(f)
a._clipper=CCClippingNode:create();
a._clipper:setStencil(e);
a._clipper:setInverted(true);
a._clipper:setAlphaThreshold(122/255);
a._blackBg:addNode(a._clipper)
local h=Layout:create();
h:setSize(g.config.designSize)
h:setBackGroundColorType(LAYOUT_COLOR_SOLID)
h:setBackGroundColor(ccc3(0,0,0))
h:setBackGroundColorOpacity(0.6*255)
a._clipper:addChild(h);
local i,j=b.x,b.y
a._clipper:setPosition(g.util:adapterPosition(ccp(i,j),true))
h:setPosition(g.util:adapterPosition(ccp(-i,-j),false))
g.util:adapterNodePosition(a._blackBg,false)
end
function hideBlack(a)
if a._clipper then
if a._clipper:getParent()then
a._clipper:removeFromParentAndCleanup(true)
end
a._clipper=nil
end
if a._blackBg then
if a._blackBg:getParent()then
a._blackBg:removeFromParentAndCleanup(true)
end
a._blackBg=nil
end
end
function unlockScreen(a)
if a._clickEventControllerLayer then
if a._clickEventControllerLayer:getParent()then
a._clickEventControllerLayer:removeFromParentAndCleanup(true)
end
a._clickEventControllerLayer=nil
end
end
function hideLockAndFrame(a,b)
if a._clickEventControllerLayer then
a._clickEventControllerLayer:setTouchEnabled(b)
end
if a._guideFrameHandUI then
a._guideFrameHandUI:setVisible(b)
end
if a._guideDialogUI then
a._guideDialogUI:setVisible(b)
end
end
function showGuideFrame(a,b,c,d,e,f)
a:closeGuideFrame()
a._guideFrameHandUI=GuideFrameHandUI:new()
a._guideFrameHandUI:setPosition(b)
a._guideFrameHandUI:setRadius(c,d)
g.layerManager.guideLayer:addChild(a._guideFrameHandUI)
if e then
a._guideFrameHandUI:hideHand()
end
if f then
a._guideFrameHandUI:hideArmature()
end
end
function closeGuideFrame(a)
if a._guideFrameHandUI then
a._guideFrameHandUI:dispose()
if a._guideFrameHandUI:getParent()then
a._guideFrameHandUI:removeFromParentAndCleanup(true)
end
a._guideFrameHandUI=nil
end
end
function showGuideDialog(a,b,c)
a:closeGuideDialog()
if not b then return end
local d=nil
local e=nil
if c==1 then
d=true
e=false
elseif c==2 then
d=true
e=true
else
d=false
e=false
end
a._guideDialogUI=GuideDialogUI:new()
local f=g.databaseManager.guideDialogReader:getRowById(b)
local h=tonumber(f.position[1])
local i=tonumber(f.position[2])
if(g.layerManager.is_need_selfAdaptation_bg)then
h=h+g.layerManager.stage_layer_posX
i=i/g.layerManager.selfAdaptation_scaleX
a._guideDialogUI:setScale(1/g.layerManager.selfAdaptation_scaleX)
end
if d==true then
a._guideDialogUI:setPosition(g.util:adapterPosition(ccp(h,i),e))
else
a._guideDialogUI:setPosition(ccp(h,i))
end
a._guideDialogUI:setData(f)
g.layerManager.guideLayer:addChild(a._guideDialogUI)
if f.sound~=nil then
a._effectSoundId=AudioEngine.playEffectByID(f.sound)
end
end
function closeGuideDialog(a)
if a._guideDialogUI then
a._guideDialogUI:dispose()
if a._guideDialogUI:getParent()then
a._guideDialogUI:removeFromParentAndCleanup(true)
end
a._guideDialogUI=nil
end
if a._effectSoundId~=nil then
AudioEngine.stopEffect(a._effectSoundId)
end
end
function showFirstFightUI(a)
a._guideFirstFightUI=TouchGroup:create()
g.layerManager.guideLayer:addChild(a._guideFirstFightUI,9999)
a._guideFirstFightUI:setTouchPriority(-9999)
local b=require("ui.Button")
local c=g.resPathConst.PublicSource.."button/public_button_tiaoguo.png"
local d={c,c,c}
local e=b:new{title="",onClick=function()
a:unlockScreen()
a:closeGuideFrame()
a:closeGuideDialog()
require("game.modules.copy.CopyProxy"):ins():setJumpGuideFight()
if g.isNewPlayer then
a:hideFirstFightUI()
g.moduleManager.open(g.sceneNameConst.mainScene)
sendNotification(g.noteConst.GUIDE_ENTER_VIEW_CLOSE)
else
g.moduleManager.open(g.sceneNameConst.createUserScene)
end
g.stat.sendStat(g.pointConst.POINT_TIAOGUOJUQING)
end,bgs=d,}
local f=593/g.layerManager.selfAdaptation_scaleX
e:setPosition(ccp(1000,f))
g.util:adapterNodePosition(e,true)
a._guideFirstFightUI:addWidget(e)
end
function hideFirstFightUI(a)
if a._guideFirstFightUI then
a._guideFirstFightUI:removeFromParentAndCleanup(true)
a._guideFirstFightUI=nil
end
end
function isHasHand(a)
if a._guideFrameHandUI==nil then
return false
else
return true
end
end end)
