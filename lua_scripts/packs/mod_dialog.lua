local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/dialog/DialogBaseSprite",function(...) module(...,_SU"BaseUI",_PS)dialogData=nil dialogTagEndCb=nil
_B(_M,"ctor",1015,"initLayout",2)
function setData(a,b,c,d)
a.dialogData=b
a.dialogTagEndCb=c
a.isShowJump=d
a:refreshLayout()
end
_B(_M,"refreshLayout",2)
function dialogEnd(a)
if a.dialogTagEndCb~=nil then a.dialogTagEndCb(a.dialogData.buttons[1])end
end
_B(_M,"closeDialogAction",36)
function dispose(a)a.dialogData=nil a.dialogTagEndCb=nil end
_B(_M,"createInstance",239) end)
_R("game/modules/dialog/DialogConst",function(...) module(...,const)
m_nCloseCmd=1
m_nNext=2
m_nLocalDialog=6
m_nRightDirType=1 end)
_R("game/modules/dialog/DialogDataController",function(...) module(...,seeall("lib.Class"),_PS)
DialogDto=_RM"dialog.DialogDataDto"
_ins=nil
_B(_M,"ins",951)
_cbFunc=nil _datas=nil _id=nil
function getDialogById(a,b,c)
a._cbFunc=c;
if b==nil then Logger.showFatal("对话ID是nil")end
if a._id==b then a:_dialogDataCb()end
a._id=b
a._tb=g.databaseManager.dialogReader:getDialogInfoById(b)
a._datas={}
for d=1,#a._tb do
local e=DialogDto:new()
e:parseDB2Dto(a._tb[d])
a._datas[e.id]=e
end
a:_dialogDataCb()
end
function getNewDialogById(a,b,c)
a._cbFunc=c;
if b==nil then Logger.showFatal("对话ID是nil")end
if a._id==b then a:_dialogDataCb()end
a._id=b
a._datas=g.databaseManager.newDialogReader:getDialogInfoById(b)
a:_dialogDataCb()
end
function _dialogDataCb(a)if a._cbFunc~=nil then a._cbFunc();a._cbFunc=nil end end
_B(_M,"resetData",103,"hasNextTag",2)
function getDialogByTagId(a,b)
if not a._datas then
return nil
end
if a._datas[tonumber(b)]==nil then error(string.format("对话中，ID为%s，找不到子对话：%s",a.id,b))end
return a._datas[tonumber(b)]
end end)
_R("game/modules/dialog/DialogDataDto",function(...) module(...,seeall("lib.Class"),_PS)
id=nil
msg=nil
dialogType=1
leftHeaderId=nil
rightHeaderId=nil
dirType=1
talkName=""
buttons={{btnCmdType=0,linkData="",text=""}}
soundId=nil
isMotionScreen=false
dialogEndPauseTime=5
rowNum=1
function ctor(a,...)
super.ctor(a,...)
a.id=nil
a.msg=nil
a.dialogType=1
a.leftHeaderId=nil
a.rightHeaderId=nil
a.dirType=1
a.talkName=""
a.buttons=nil
a.soundId=nil
a.isMotionScreen=false
a.dialogEndPauseTime=5
a.rowNum=1
end
function parseDB2Dto(a,b)
if b then
a.id=b[1]
a.msg=b[2]
a.dialogType=b[3]+1
a.leftHeaderId=b[4]
a.rightHeaderId=b[5]
a.dirType=b[6]
a.talkName=b[7]
a.buttons=a:_parseBtns(b[8])
a.soundId=b[9]
a.isMotionScreen=b[10]
a.rowNum=b[11]
end
end
function _parseBtns(a,b)
local c=nil
for d=1,#b do
local e=b[d]
local f={btnCmdType=0,linkData="",text=""}
f.btnCmdType=tonumber(e[1])
f.linkData=e[2]
f.text=e[3]
c=c or{}
table.insert(c,f)
end
return c
end
function getLeftPicInfo(a)return a:_groupPicInfoByIf(a.leftHeaderId)end
function _groupPicInfoByIf(a,b)
if b then
if string.upper(b)=="[HERO]"then
b=g.mainData.herosData:getMajorHeroInfo():getPictureOffsetId()
return{id=b}
end
if not g.databaseManager.pictureOffsetReader:checkHasId(b)then return{id=b}end
local c=g.databaseManager.pictureOffsetReader:getPictureInfoById(b)
return c
end
return nil
end
function getRightPicInfo(a)return a:_groupPicInfoByIf(a.rightHeaderId)end end)
_R("game/modules/dialog/DialogPanel",function(...) module(...,_SU"BasePanel",_PS)
DataController=_RM("dialog.DialogDataController"):ins()
DialogFactory=_RM("dialog.DialogSpriteFactory"):ins()
DialogConst=_RM"dialog.DialogConst"
DialogProxy=_RM"dialog.DialogProxy"
_dialogData=nil
_dialogId=0
_dialogEndCb=nil
_sp=nil
function ctor(a,b,c)
super.ctor(a,b,c)
a._proxy=DialogProxy:ins()
a._dialogId=c.dialogId
a._dialogEndCb=c.dialogEndCb
a._isShowJump=c.isShowJump
a._dialogData=nil
a._sp=nil
a:_getDialogData(c.type)
a:_regGuide()
a:setBlackBg()
a:addNoter()
end
function _getDialogData(a,b)
if b==1 then
DataController:getDialogById(a._dialogId,function()a:_dialogDataCb()end)
else
DataController:getNewDialogById(a._dialogId,function()a:_dialogDataCb()end)
end
end
_B(_M,"_dialogDataCb",129)
function addNoter(a)regNotification(g.noteConst.NOTE_DIALOG_BREAKOUT,a._forceJumpDialog,a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_DIALOG_BREAKOUT,a)end
function _forceJumpDialog(a)a:_dialogEnd(true)end
function _initLayout(a)
a._proxy:resetLastTalkers()
a._lastDialogType=nil
a:_showDialogByTagId(1)
end
function _showNextDialog(a,b)
if b==nil then a:_dialogEnd()end
local c=b.btnCmdType;
local d=b.linkData;
if(c==DialogConst.m_nNext)then
a:_showDialogByTagId(d)
elseif(c==DialogConst.m_nCloseCmd)then
a:_dialogEnd()
elseif(c==DialogConst.m_nLocalDialog)then
a:_dialogEnd()
else
a:_dialogEnd()
end
end
function _dialogEnd(a,b)
local c=function()a:_nextGuide();if a._dialogEndCb then a._dialogEndCb(a,b)end end
if a._sp then
a._sp:closeDialogAction(c)
else
c()
end
end
function _showDialogByTagId(a,b)
a._dialogData=DataController:getDialogByTagId(b)
if not a._dialogData then
a:_dialogEnd()
return
end
if a._dialogData.dialogType~=a._lastDialogType then
a:_removeDialogSprite()
a._sp=DialogFactory:getSpriteByType(a._dialogData.dialogType)
a:addWidget(a._sp)
else
end
a._lastDialogType=a._dialogData.dialogType
a._sp:setData(a._dialogData,function(b)
if a._dialogData.statId then
g.stat.sendStat(a._dialogData.statId)
end
if a._dialogData.solicitation_animation then
local function c()
a:_showNextDialog(b)
end
local d={}
d["type"]=g.priceTypeConst.HERO
d["id"]=a._dialogData.solicitation_animation
d["call_back"]=c
d["hide_btn"]=true
g.moduleManager.open(g.panelNameConst.gainSignalItemShowPanel,d)
else
a:_showNextDialog(b)
end
end,a._isShowJump)
a._proxy:saveLastTalkers(a._dialogData)
end
function _removeDialogSprite(a)
if a._sp then
a._sp:dispose()
if a._sp:getParent()then a._sp:removeFromParentAndCleanup(false)end
a._sp=nil
end
end
function clear(a)
a:removeNoter()
a:_unregGuide()
a._proxy=nil
a._dialogId=0
a._dialogEndCb=nil
a:_removeDialogSprite()
super.clear(a)
end
function getName(a)return g.panelNameConst.dialogPanel end
function getGuideName(a)return"DialogPanel"end
_B(_M,"_unregGuide",635,"_nextGuide",833,"_regGuide",634,"guideProcess",556,"guideClear",108) end)
_R("game/modules/dialog/DialogProxy",function(...) module(...,_SC"BaseProxy",_PS)
DialogConst=_RM"dialog.DialogConst"
function saveLastTalkers(a,b)
a._hasLastData=true
a._lastLeftId=b.leftHeaderId
a._lastRightId=b.rightHeaderId
if b.dirType==DialogConst.m_nRightDirType then
a._lastSpeaker=b.rightHeaderId
else
a._lastSpeaker=b.leftHeaderId
end
end
function getLastSpeaker(a)return a._lastSpeaker end
function getLastLeftID(a)return a._lastLeftId end
function getLastRightID(a)return a._lastRightId end
function hasLastData(a)return a._hasLastData end
function resetLastTalkers(a)
a._lastLeftId=nil
a._lastRightId=nil
a._lastSpeaker=nil
a._hasLastData=false
end
_B(_M,"essentialData",685)
_ins=nil
_B(_M,"ins",951) end)
_R("game/modules/dialog/DialogSpriteFactory",function(...) module(...,seeall("lib.Class"),_PS)
_dialogSpriteList={_RM"dialog.StoryDialogSprite",_RM"dialog.StoryDialogSprite"}
_ins=nil
_B(_M,"ins",951)
function getSpriteByType(a,b)
local c=tonumber(b)
local d=_dialogSpriteList[c]
return d:new()
end end)
_R("game/modules/dialog/EnDialogProxy",function(...) module(...,seeall("lib.Class"),_PS)proxy=_RM"dialog.DialogProxy"
function showDialog(a,b,c,d)
local function e(b,d)
b:close()
if c then
c(d)
end
a:regGuide()
end
g.moduleManager.open(g.panelNameConst.dialogPanel,{type=0,dialogId=tonumber(b),dialogEndCb=e,isShowJump=d})
end
function showOldDialog(a,b,c)
g.moduleManager.open(g.panelNameConst.dialogPanel,{type=1,dialogId=tonumber(b),dialogEndCb=c})
end
_ins=nil
_B(_M,"ins",951)
function getGuideName(a)return"EnDialogProxy"end
_B(_M,"regGuide",634,"guideProcess",1592,"guideClear",2226) end)
_R("game/modules/dialog/StoryDialogSprite",function(...) module(...,_SM"dialog.DialogBaseSprite",_PS)
DialogTyper=_RU"LabelTyperDecorate"
DialogConst=_RM"dialog.DialogConst"
DialogProxy=_RM"dialog.DialogProxy"
LihuiOffsetSprite=_RU"lihui.LihuiOffsetSprite"
_panel=nil
_dialogLbl=nil
_leftImg=nil
_rightImg=nil
_blankBg=nil
_typerEndTimer=-1
_nameLbl=nil
_nameSp=nil
function ctor(a,...)
a._typerEndTimer=-1
a._dialogLbl=nil
a._leftImg=nil
a._rightImg=nil
a._blankBg=nil
a._nameLbl=nil
a._nameSp=nil
a._proxy=DialogProxy:ins()
super.ctor(a,...)
end
function resetCatchData(a)a._proxy:resetLastTalkers()end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_Dialog")
a:addChild(a._panel);
a._dialogLbl=DialogTyper:new()
a._dialogLblUI=a._panel:getUIByName("Label_desc")
a._dialogLbl:regLabel(a._panel:getUIByName("Label_desc"))
a._nameLbl=a._panel:getUIByName("Label_name")
a._nameSp=a._panel:getUIByName("Image_3")
local b=a._panel:getUIByName("Image_headLeft")
a._leftImg=LihuiOffsetSprite:new()
b:getParent():addChild(a._leftImg)
b=a._panel:getUIByName("Image_headRight")
a._rightImg=LihuiOffsetSprite:new()
b:getParent():addChild(a._rightImg)
a._leftImg:setZOrder(-1)
a._rightImg:setZOrder(-1)
a._bgImg=a._panel:getUIByName("Image_bg")
a._dialogX,a._dialogY=a._dialogLblUI:getPosition()
a._bgImgX,a._bgImgY=a._bgImg:getPosition()
a._blankBg=a._panel:getUIByName("Panel_click")
a._blankBg:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_ENDED then
if a._dialogLbl and not a._dialogLbl:isShowEnd()then
a._dialogLbl:quickShowEnd()
else
if a.dialogEnd then a:dialogEnd()end
end
end
end)
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a.btn_jump=a._panel:getUIByName("Button_skip")
a.btn_jump:setVisible(false)
end
function createTabSound(a)
local b={}
b["Button_skip"]=g.soundConst.SOUND_CHAT_SEND_BTN
return b
end
function createTabEvent(a)
local b={}
b["Button_skip"]=function()Logger.showInfo("dialog end ")
sendNotification(g.noteConst.NOTE_DIALOG_BREAKOUT)
a:dialogEnd()end
return b
end
function refreshLayout(a)
a._actionNum=0
a._isSameSpeaker=false
a._isSameLeftId=false
a._isSameRightId=false
local b=a._proxy:getLastSpeaker()
local c=a:_getCurSpeakerId()
if a.dialogData.id>=g.databaseManager.currentConfigReader:getDialogPlotSkip()and a.isShowJump~=false and a.dialogData.canskip~=1 then
a.btn_jump:setVisible(true)
end
if b and b==c then
a._isSameSpeaker=true
end
a._isSameLeftId=a._proxy:getLastLeftID()==a.dialogData.leftHeaderId
a._isSameRightId=a._proxy:getLastRightID()==a.dialogData.rightHeaderId
a:_clearSound()
if a.dialogData.soundId then
a._soundId=AudioEngine.playEffectByID(a.dialogData.soundId)
end
if a._proxy:hasLastData()then
a:_changeData()
else
a:_fillDatas()
end
end
function _getCurSpeakerId(a)
local b=nil
if a.dialogData.dirType==DialogConst.m_nRightDirType then
b=a.dialogData.rightHeaderId
else
b=a.dialogData.leftHeaderId
end
return b
end
function _changeData(a)
if not a._isSameSpeaker then
a:_outChangeSpeakerAction()
a:_outChangeNameAction()
else
a:_fillName()
a:_outOnlyChangeContentAction()
end
if not a._isSameLeftId then
a:_outChangeLeftHeadAction()
else
a:_fillLeftHead()
end
if not a._isSameRightId then
a:_outChangeRightHeadAction()
else
a:_fillRightHead()
end
end
function _outChangeNameAction(a)
a._actionNum=a._actionNum+1
local b=CCArray:create()
local c=CCFadeOut:create(9/60)
b:addObject(c)
local d=CCCallFunc:create(function()a._actionNum=a._actionNum-1;a:_fillName()end)
b:addObject(d)
a._nameSp:runAction(CCSequence:create(b))
end
function _outChangeSpeakerAction(a,b)
a._actionNum=a._actionNum+1
local c=CCArray:create()
local d=CCFadeOut:create(9/60)
c:addObject(d)
local e=CCCallFunc:create(function()
if a._actionNum then
a._actionNum=a._actionNum-1;
if b then b()else a:_fillDialog()end
else
if b then b()end
end
end)
c:addObject(e)
a._dialogLblUI:runAction(CCSequence:create(c))
a._actionNum=a._actionNum+1
local f=CCArray:create()
local g=CCFadeOut:create(9/60)
f:addObject(g)
local h=CCCallFunc:create(function()a._actionNum=a._actionNum-1 end)
f:addObject(h)
a._bgImg:runAction(CCSequence:create(f))
end
function _outOnlyChangeContentAction(a)
a._actionNum=a._actionNum+1
local b=CCArray:create()
local c=CCMoveTo:create(9/60,ccp(a._dialogX,a._dialogY+16))
local d=CCFadeOut:create(9/60)
b:addObject(CCSpawn:createWithTwoActions(c,d))
local e=CCCallFunc:create(function()a._actionNum=a._actionNum-1;a:_fillDialog()end)
b:addObject(e)
a._dialogLblUI:runAction(CCSequence:create(b))
end
function _outChangeLeftHeadAction(a,b)
local c,d=a._leftImg:getPosition()
local e=a._leftImg:getContentSize()
a._actionNum=a._actionNum+1
local f=CCArray:create()
local g=CCMoveTo:create(9/60,ccp(c-e.width,d))
local h=CCFadeOut:create(9/60)
f:addObject(CCSpawn:createWithTwoActions(h,g))
local i=CCCallFunc:create(function()
a._actionNum=a._actionNum-1;
if b then
b()
else
a._leftImg:setPositionX(c);a:_fillLeftHead()
end
end)
f:addObject(i)
a._leftImg:runAction(CCSequence:create(f))
end
function _outChangeRightHeadAction(a,b)
local c,d=a._rightImg:getPosition()
local e=a._rightImg:getContentSize()
a._actionNum=a._actionNum+1
local f=CCArray:create()
local g=CCMoveTo:create(9/60,ccp(c+e.width,d))
local h=CCFadeOut:create(9/60)
f:addObject(CCSpawn:createWithTwoActions(h,g))
local i=CCCallFunc:create(function()
a._actionNum=a._actionNum-1;
if b then
b()
else
a._rightImg:setPositionX(c);
a:_fillRightHead()
end
end)
f:addObject(i)
a._rightImg:runAction(CCSequence:create(f))
end
function _fillDatas(a)
a:_fillLeftHead()
a:_fillRightHead()
a:_fillName()
a:_fillDialog()
end
function _fillName(a)
if a.dialogData.talkName and a.dialogData.talkName~=""then
a._nameSp:setVisible(true)
a._nameLbl:setText(a.dialogData.talkName)
if a.dialogData.dirType==DialogConst.m_nRightDirType then
a._nameSp:setPositionX(906)
else
a._nameSp:setPositionX(230)
end
else
a._nameSp:setVisible(false)
end
if not a._isSameSpeaker then
a:_showNameAction()
end
end
function _showNameAction(a)
a._actionNum=a._actionNum+1
a._nameSp:setOpacity(0)
local b=CCArray:create()
local c=CCFadeIn:create(9/60)
b:addObject(c)
local d=CCCallFunc:create(function()a._actionNum=a._actionNum-1 end)
b:addObject(d)
a._nameSp:runAction(CCSequence:create(b))
end
function _fillDialog(a)
if a.dialogData.dirType==DialogConst.m_nRightDirType then
a._bgImg:setFlipX(true)
else
a._bgImg:setFlipX(false)
end
a._dialogLblUI:removeAllChildrenWithCleanup(true)
local b=g.richTextUtil
local c,d=b:hypertextToTable(a.dialogData.msg)
d=d or{}
if d.fontSize==nil then d.fontSize=30 end
if d.color==nil then d.color=ccc3(0x4c,0x35,0x1D)end
local e=b:createRichTextFromTable(c,a._dialogLblUI:getSize(),d)
e:setAnchorPoint(ccp(0,1))
e:setPositionY(-(a._dialogLblUI:getSize().height-a.dialogData.rowNum)/2)
a._dialogLblUI:addChild(e)
a._dialogLblUI:setText("")
if a._isSameSpeaker then
a:_showOnlyChangeContentAction()
else
a:_changeSpeakerDialogAction()
end
a:_typerEnd()
end
function _showOnlyChangeContentAction(a)
a._dialogLblUI:setPositionY(a._dialogY-16)
a._dialogLblUI:setOpacity(0)
a._actionNum=a._actionNum+1
local b=CCArray:create()
local c=CCMoveTo:create(9/60,ccp(a._dialogX,a._dialogY))
local d=CCFadeIn:create(9/60)
b:addObject(CCSpawn:createWithTwoActions(d,c))
local e=CCCallFunc:create(function()a._actionNum=a._actionNum-1 end)
b:addObject(e)
a._dialogLblUI:runAction(CCSequence:create(b))
end
function _changeSpeakerDialogAction(a)
a._dialogLblUI:setOpacity(0)
a._actionNum=a._actionNum+1
local b=CCArray:create()
b:addObject(CCDelayTime:create(13/60))
local c=CCFadeIn:create(7/60)
b:addObject(c)
local d=CCCallFunc:create(function()a._actionNum=a._actionNum-1 end)
b:addObject(d)
a._dialogLblUI:runAction(CCSequence:create(b))
local e=1
if a.dialogData.dirType==DialogConst.m_nRightDirType then
a._bgImg:setAnchorPoint(ccp(1,0.5))
a._bgImg:setPositionX(a._bgImgX+a._bgImg:getContentSize().width)
e=-1
else
a._bgImg:setAnchorPoint(ccp(0,0.5))
a._bgImg:setPositionX(a._bgImgX)
end
a._bgImg:setOpacity(0)
a._bgImg:setRotation(-30*e)
a._actionNum=a._actionNum+1
local f=CCArray:create()
local g=CCRotateTo:create(7/60,e*5.2)
local h=CCFadeIn:create(7/60)
f:addObject(CCSpawn:createWithTwoActions(h,g))
f:addObject(CCRotateTo:create(3/60,0))
local i=CCCallFunc:create(function()a._actionNum=a._actionNum-1 end)
f:addObject(i)
a._bgImg:runAction(CCSequence:create(f))
end
function _fillLeftHead(a)
if a.dialogData.leftHeaderId and a.dialogData.leftHeaderId~=0 and a.dialogData.leftHeaderId~=""then
local b=a.dialogData.leftHeaderId
a._leftImg:setVisible(true)
local c=a.dialogData:getLeftPicInfo()
a._leftImg:setId(c.id)
local d=a._leftImg:getContentSize()
a._leftImg:stopAllActions()
a._leftImg:setPositionX(a._leftImg:getLeftX())
if a.dialogData.dirType==DialogConst.m_nRightDirType then
a._leftImg:setColor(ccc3(125,125,125))
a._leftImg:setZOrder(-2)
else
a._leftImg:setColor(ccc3(255,255,255))
a._leftImg:setZOrder(-1)
if not a._leftImg:isSpine()then
local e=CCScaleBy:create(1.5,1.01,1.01)
local f=e:reverse()
a._leftImg:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(e,f)))
end
end
else
a._leftImg:setVisible(false)
end
if not a._isSameLeftId then
a:_showChangeLeftHeadAction()
end
end
function _showChangeLeftHeadAction(a)
local b,c=a._leftImg:getPosition()
local d=a._leftImg:getSize()
a._leftImg:setPositionX(b-d.width)
a._leftImg:setOpacity(0)
a._actionNum=a._actionNum+1
local e=CCArray:create()
local f=CCMoveTo:create(9/60,ccp(b,c))
local g=CCFadeIn:create(9/60)
e:addObject(CCSpawn:createWithTwoActions(g,f))
local h=CCCallFunc:create(function()a._actionNum=a._actionNum-1 end)
e:addObject(h)
a._leftImg:runAction(CCSequence:create(e))
end
function _fillRightHead(a)
if a.dialogData.rightHeaderId and a.dialogData.rightHeaderId~=""and a.dialogData.rightHeaderId~=0 then
local b=a.dialogData.rightHeaderId
local c=a.dialogData:getRightPicInfo()
a._rightImg:setVisible(true)
a._rightImg:setId(c.id)
a._rightImg:setFlipX(true)
a._rightImg:stopAllActions()
local d=a._rightImg:getContentSize()
a._rightImg:setPositionX(g.config.designSize.width-a._rightImg:getLeftX())
if a.dialogData.dirType~=DialogConst.m_nRightDirType then
a._rightImg:setColor(ccc3(125,125,125))
a._rightImg:setZOrder(-2)
else
a._rightImg:setColor(ccc3(255,255,255))
a._rightImg:setZOrder(-1)
if not a._rightImg:isSpine()then
local e=CCScaleBy:create(1.5,1.01,1.01)
local f=e:reverse()
a._rightImg:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(e,f)))
end
end
if a._rightHero then
a._rightHero:removeFromParentAndCleanup(true)
a._rightHero=nil
end
else
a._rightImg:setVisible(false)
end
if not a._isSameRightId then
a:_showChangeRightHeadAction()
end
end
function _showChangeRightHeadAction(a)
local b,c=a._rightImg:getPosition()
local d=a._rightImg:getSize()
a._rightImg:setPositionX(b+d.width)
a._rightImg:setOpacity(0)
a._actionNum=a._actionNum+1
local e=CCArray:create()
local f=CCMoveTo:create(9/60,ccp(b,c))
local g=CCFadeIn:create(9/60)
e:addObject(CCSpawn:createWithTwoActions(g,f))
local h=CCCallFunc:create(function()a._actionNum=a._actionNum-1 end)
e:addObject(h)
a._rightImg:runAction(CCSequence:create(e))
end
function _getHeroHeadUrl(a)return"gameImage/body/body_diaochan.png"end
function _typerEnd(a)
a:_clearTyperEndTimer()
if a.dialogData.dialogEndPauseTime>0 then
a._typerEndTimer=g.timerManager:addTimer(a.dialogData.dialogEndPauseTime,nil,function()a:dialogEnd()end,1)
end
end
function dialogEnd(a)
if a._actionNum>0 then return end
a:_clearTyperEndTimer()
a:_clearSound()
super.dialogEnd(a)
end
_B(_M,"_clearTyperEndTimer",3195)
function _clearSound(a)
if a._soundId then
AudioEngine.stopEffect(a._soundId)
a._soundId=nil
end
end
function dispose(a)
a:_clearSound()
a:_clearTyperEndTimer()
if a._dialogLbl then
a._dialogLbl:dispose()
end
if a._rightImg then
if a._rightImg:getParent()then
a._rightImg:removeFromParentAndCleanup(true)
end
end
if a._leftImg then
if a._leftImg:getParent()then
a._leftImg:removeFromParentAndCleanup(true)
end
end
a._typerEndTimer=-1
a._dialogLbl=nil
a._leftImg=nil
a._rightImg=nil
a._blankBg=nil
a._nameLbl=nil
a._nameSp=nil
super.dispose(a)
end
function closeDialogAction(a,b)
local c=3
local function d()
c=c-1
if c<=0 then
if b then b()end
end
end
a:_outChangeLeftHeadAction(d)
a:_outChangeRightHeadAction(d)
a:_outChangeSpeakerAction(d)
end end)
