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
_R("game/modules/dialog/DialogPanel",function()return function(...)
module(...,seeall("ui.BasePanel"),package.seeall)DataController=require("game.modules.dialog.DialogDataController"):ins()
DialogFactory=require("game.modules.dialog.DialogSpriteFactory"):ins()DialogConst=require("game.modules.dialog.DialogConst")
DialogProxy=require("game.modules.dialog.DialogProxy")_dialogData=nil _dialogId=0 _dialogEndCb=nil _sp=nil
function ctor(self,options,args)super.ctor(self,options,args)self._proxy=DialogProxy:ins()self._dialogId=args.dialogId
self._dialogEndCb=args.dialogEndCb self._isShowJump=args.isShowJump self._dialogData=nil self._sp=nil
self:_getDialogData(args.type)self:_regGuide()self:setBlackBg()self:addNoter()end
function _getDialogData(self,type)if type==1 then DataController:getDialogById(self._dialogId,function()self:_dialogDataCb()end)
else DataController:getNewDialogById(self._dialogId,function()self:_dialogDataCb()end)end end
function _dialogDataCb(self)self:_initLayout()end
function addNoter(self)regNotification(g.noteConst.NOTE_DIALOG_BREAKOUT,self._forceJumpDialog,self)end
function removeNoter(self)removeNotification(g.noteConst.NOTE_DIALOG_BREAKOUT,self)end
function _forceJumpDialog(self)self:_dialogEnd(true)end
function _initLayout(self)self._proxy:resetLastTalkers()self._lastDialogType=nil self:_showDialogByTagId(1)
if g._autoCopyEnabled or g._autoTmCopyEnabled or g._autoTowerEnabled or g._autoTmTowerEnabled then g.util:performWithDelay(self,function()if(g._autoCopyEnabled or g._autoTmCopyEnabled or g._autoTowerEnabled or g._autoTmTowerEnabled)and self and(not(tolua and tolua.isnull and tolua.isnull(self)))then
self:_dialogEnd(true)end end,0.25)end end
function _showNextDialog(self,options)if options==nil then self:_dialogEnd()return end local btnCmdType=options.btnCmdType;
local linkData=options.linkData;if(btnCmdType==DialogConst.m_nNext)then self:_showDialogByTagId(linkData)
elseif(btnCmdType==DialogConst.m_nCloseCmd)then self:_dialogEnd()elseif(btnCmdType==DialogConst.m_nLocalDialog)then
self:_dialogEnd()else self:_dialogEnd()end end
function _dialogEnd(self,isJump)if self._dialogEnding then return end self._dialogEnding=true local endCb=self._dialogEndCb
self._dialogEndCb=nil local cb=function()local alive=self and(not(tolua and tolua.isnull and tolua.isnull(self)))
if alive and type(self._nextGuide)=="function"then self:_nextGuide()end if endCb then endCb(self,isJump)
end end if self._sp and(not(tolua and tolua.isnull and tolua.isnull(self._sp)))then self._sp:closeDialogAction(cb)
else cb()end end function _showDialogByTagId(self,id)self._dialogData=DataController:getDialogByTagId(id)
if not self._dialogData then self:_dialogEnd()return end if self._dialogData.dialogType~=self._lastDialogType then
self:_removeDialogSprite()self._sp=DialogFactory:getSpriteByType(self._dialogData.dialogType)self:addWidget(self._sp)
else end self._lastDialogType=self._dialogData.dialogType self._sp:setData(self._dialogData,function(options)
if self._dialogData.statId then g.stat.sendStat(self._dialogData.statId)end if self._dialogData.solicitation_animation then
local function cb()self:_showNextDialog(options)end local data={}data["type"]=g.priceTypeConst.HERO data["id"]=self._dialogData.solicitation_animation
data["call_back"]=cb data["hide_btn"]=true g.moduleManager.open(g.panelNameConst.gainSignalItemShowPanel,data)
else self:_showNextDialog(options)end end,self._isShowJump)self._proxy:saveLastTalkers(self._dialogData)
end function _removeDialogSprite(self)if self._sp then self._sp:dispose()if self._sp:getParent()then self._sp:removeFromParentAndCleanup(false)end
self._sp=nil end end function clear(self)self:removeNoter()self:_unregGuide()self._proxy=nil self._dialogId=0
self._dialogEndCb=nil self:_removeDialogSprite()super.clear(self)end
function getName(self)return g.panelNameConst.dialogPanel end
function getGuideName(self)return"DialogPanel"end
function _unregGuide(self)g.guideManager:unregister(self)end
function _nextGuide(self)g.guideManager:nextStep(self._guideDto)end
function _regGuide(self)g.guideManager:register(self)end
function guideProcess(self,guideDto)self._guideDto=guideDto end
function guideClear(self)self._guideDto=nil end
end end,true)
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
_R("game/modules/dialog/StoryDialogSprite",function()return function(...)
module(...,seeall("game.modules.dialog.DialogBaseSprite"),package.seeall)DialogTyper=require("ui.LabelTyperDecorate")
DialogConst=require("game.modules.dialog.DialogConst")DialogProxy=require("game.modules.dialog.DialogProxy")
LihuiOffsetSprite=require("ui.lihui.LihuiOffsetSprite")_panel=nil _dialogLbl=nil _leftImg=nil _rightImg=nil
_blankBg=nil _typerEndTimer=-1 _nameLbl=nil _nameSp=nil
function ctor(self,...)self._typerEndTimer=-1 self._dialogLbl=nil self._leftImg=nil self._rightImg=nil
self._blankBg=nil self._nameLbl=nil self._nameSp=nil self._proxy=DialogProxy:ins()super.ctor(self,...)end
function resetCatchData(self)self._proxy:resetLastTalkers()end
function initLayout(self)self._panel=g.baseJsonUI:new("UI_Dialog")self:addChild(self._panel);self._dialogLbl=DialogTyper:new()
self._dialogLblUI=self._panel:getUIByName("Label_desc")self._dialogLbl:regLabel(self._panel:getUIByName("Label_desc"))
self._nameLbl=self._panel:getUIByName("Label_name")self._nameSp=self._panel:getUIByName("Image_3")local temp=self._panel:getUIByName("Image_headLeft")
self._leftImg=LihuiOffsetSprite:new()temp:getParent():addChild(self._leftImg)temp=self._panel:getUIByName("Image_headRight")
self._rightImg=LihuiOffsetSprite:new()temp:getParent():addChild(self._rightImg)self._leftImg:setZOrder(-1)
self._rightImg:setZOrder(-1)self._bgImg=self._panel:getUIByName("Image_bg")self._dialogX,self._dialogY=self._dialogLblUI:getPosition()
local _origDlgSz=self._dialogLblUI:getSize()self._dialogSize=CCSize((_origDlgSz and _origDlgSz.width and _origDlgSz.width>50)and _origDlgSz.width or 360,
(_origDlgSz and _origDlgSz.height and _origDlgSz.height>30)and _origDlgSz.height or 120)self._bgImgX,self._bgImgY=self._bgImg:getPosition()
self._blankBg=self._panel:getUIByName("Panel_click")self._blankBg:addTouchEventListener(function(sender,eventType)
if eventType==TOUCH_EVENT_ENDED then if self._dialogLbl and not self._dialogLbl:isShowEnd()then self._dialogLbl:quickShowEnd()
else if self.dialogEnd then self:dialogEnd()end end end end)self._panel:addEvent(self:createTabEvent())
self._panel:addTouchBeginSoundMap(self:createTabSound())self.btn_jump=self._panel:getUIByName("Button_skip")
self.btn_jump:setVisible(false)end
function createTabSound(self)local tab={}tab["Button_skip"]=g.soundConst.SOUND_CHAT_SEND_BTN return tab
end function createTabEvent(self)local tab={}tab["Button_skip"]=function()Logger.showInfo("dialog end ")
sendNotification(g.noteConst.NOTE_DIALOG_BREAKOUT)self:dialogEnd()end return tab end
function refreshLayout(self)self._actionNum=0 self._isSameSpeaker=false self._isSameLeftId=false self._isSameRightId=false
local lastSpeaker=self._proxy:getLastSpeaker()local curSpeaker=self:_getCurSpeakerId()if self.dialogData.id>=g.databaseManager.currentConfigReader:getDialogPlotSkip()and self.isShowJump~=false and self.dialogData.canskip~=1 then
self.btn_jump:setVisible(true)end if lastSpeaker and lastSpeaker==curSpeaker then self._isSameSpeaker=true
end self._isSameLeftId=self._proxy:getLastLeftID()==self.dialogData.leftHeaderId self._isSameRightId=self._proxy:getLastRightID()==self.dialogData.rightHeaderId
self:_clearSound()if self.dialogData.soundId then self._soundId=AudioEngine.playEffectByID(self.dialogData.soundId)
end if self._proxy:hasLastData()then self:_changeData()else self:_fillDatas()end end
function _getCurSpeakerId(self)local curSpeaker=nil if self.dialogData.dirType==DialogConst.m_nRightDirType then
curSpeaker=self.dialogData.rightHeaderId else curSpeaker=self.dialogData.leftHeaderId end return curSpeaker
end function _changeData(self)if not self._isSameSpeaker then self:_outChangeSpeakerAction()self:_outChangeNameAction()
else self:_fillName()self:_outOnlyChangeContentAction()end if not self._isSameLeftId then self:_outChangeLeftHeadAction()
else self:_fillLeftHead()end if not self._isSameRightId then self:_outChangeRightHeadAction()else self:_fillRightHead()
end end function _outChangeNameAction(self)self._actionNum=self._actionNum+1 local arr=CCArray:create()
local fadeOut=CCFadeOut:create(9/60)arr:addObject(fadeOut)local cb=CCCallFunc:create(function()self._actionNum=self._actionNum-1;self:_fillName()end)
arr:addObject(cb)self._nameSp:runAction(CCSequence:create(arr))end
function _outChangeSpeakerAction(self,endCb)self._actionNum=self._actionNum+1 local arr=CCArray:create()
local fadeOut=CCFadeOut:create(9/60)arr:addObject(fadeOut)local cb=CCCallFunc:create(function()if self._actionNum then
self._actionNum=self._actionNum-1;if endCb then endCb()else self:_fillDialog()end else if endCb then endCb()end
end end)arr:addObject(cb)self._dialogLblUI:runAction(CCSequence:create(arr))self._actionNum=self._actionNum+1
local arr=CCArray:create()local fadeOut=CCFadeOut:create(9/60)arr:addObject(fadeOut)local cb=CCCallFunc:create(function()self._actionNum=self._actionNum-1 end)
arr:addObject(cb)self._bgImg:runAction(CCSequence:create(arr))end
function _outOnlyChangeContentAction(self)self._actionNum=self._actionNum+1 local arr=CCArray:create()
local moveTo=CCMoveTo:create(9/60,ccp(self._dialogX,self._dialogY+16))local fadeOut=CCFadeOut:create(9/60)
arr:addObject(CCSpawn:createWithTwoActions(moveTo,fadeOut))local cb=CCCallFunc:create(function()self._actionNum=self._actionNum-1;self:_fillDialog()end)
arr:addObject(cb)self._dialogLblUI:runAction(CCSequence:create(arr))end
function _outChangeLeftHeadAction(self,endCb)local _x,_y=self._leftImg:getPosition()local _size=self._leftImg:getContentSize()
self._actionNum=self._actionNum+1 local arr=CCArray:create()local moveTo=CCMoveTo:create(9/60,ccp(_x-_size.width,_y))
local fadeOut=CCFadeOut:create(9/60)arr:addObject(CCSpawn:createWithTwoActions(fadeOut,moveTo))local cb=CCCallFunc:create(function()
self._actionNum=self._actionNum-1;if endCb then endCb()else self._leftImg:setPositionX(_x);self:_fillLeftHead()
end end)arr:addObject(cb)self._leftImg:runAction(CCSequence:create(arr))end
function _outChangeRightHeadAction(self,endCb)local _x,_y=self._rightImg:getPosition()local _size=self._rightImg:getContentSize()
self._actionNum=self._actionNum+1 local arr=CCArray:create()local moveTo=CCMoveTo:create(9/60,ccp(_x+_size.width,_y))
local fadeOut=CCFadeOut:create(9/60)arr:addObject(CCSpawn:createWithTwoActions(fadeOut,moveTo))local cb=CCCallFunc:create(function()
self._actionNum=self._actionNum-1;if endCb then endCb()else self._rightImg:setPositionX(_x);self:_fillRightHead()
end end)arr:addObject(cb)self._rightImg:runAction(CCSequence:create(arr))end
function _fillDatas(self)self:_fillLeftHead()self:_fillRightHead()self:_fillName()self:_fillDialog()end
function _fillName(self)if self.dialogData.talkName and self.dialogData.talkName~=""then self._nameSp:setVisible(true)
self._nameLbl:setText(self.dialogData.talkName)if self.dialogData.dirType==DialogConst.m_nRightDirType then
self._nameSp:setPositionX(906)else self._nameSp:setPositionX(230)end else self._nameSp:setVisible(false)
end if not self._isSameSpeaker then self:_showNameAction()end end
function _showNameAction(self)self._actionNum=self._actionNum+1 self._nameSp:setOpacity(0)local arr=CCArray:create()
local fadeIn=CCFadeIn:create(9/60)arr:addObject(fadeIn)local cb=CCCallFunc:create(function()self._actionNum=self._actionNum-1 end)
arr:addObject(cb)self._nameSp:runAction(CCSequence:create(arr))end
function _fillDialog(self)if self.dialogData.dirType==DialogConst.m_nRightDirType then self._bgImg:setFlipX(true)
else self._bgImg:setFlipX(false)end self._dialogLblUI:removeAllChildrenWithCleanup(true)local richTextUtil=g.richTextUtil
local tb,defTb=richTextUtil:hypertextToTable(self.dialogData.msg)defTb=defTb or{}if defTb.fontSize==nil then defTb.fontSize=30 end
if defTb.color==nil then defTb.color=ccc3(0x4c,0x35,0x1D)end local dlgSz=self._dialogSize or self._dialogLblUI:getSize()
local tryItem=richTextUtil:createRichTextFromTable(tb,dlgSz,defTb)tryItem:setAnchorPoint(ccp(0,1))tryItem:setPositionY(-(dlgSz.height-(self.dialogData.rowNum or 0))/2)
self._dialogLblUI:addChild(tryItem)self._dialogLblUI:setText("")if self._isSameSpeaker then self:_showOnlyChangeContentAction()
else self:_changeSpeakerDialogAction()end self:_typerEnd()end
function _showOnlyChangeContentAction(self)self._dialogLblUI:setPositionY(self._dialogY-16)self._dialogLblUI:setOpacity(0)
self._actionNum=self._actionNum+1 local arr=CCArray:create()local moveTo=CCMoveTo:create(9/60,ccp(self._dialogX,self._dialogY))
local fadeIn=CCFadeIn:create(9/60)arr:addObject(CCSpawn:createWithTwoActions(fadeIn,moveTo))local cb=CCCallFunc:create(function()self._actionNum=self._actionNum-1 end)
arr:addObject(cb)self._dialogLblUI:runAction(CCSequence:create(arr))end
function _changeSpeakerDialogAction(self)self._dialogLblUI:setOpacity(0)self._actionNum=self._actionNum+1
local arr=CCArray:create()arr:addObject(CCDelayTime:create(13/60))local fadeIn=CCFadeIn:create(7/60)arr:addObject(fadeIn)
local cb=CCCallFunc:create(function()self._actionNum=self._actionNum-1 end)arr:addObject(cb)self._dialogLblUI:runAction(CCSequence:create(arr))
local factor=1 if self.dialogData.dirType==DialogConst.m_nRightDirType then self._bgImg:setAnchorPoint(ccp(1,0.5))
self._bgImg:setPositionX(self._bgImgX+self._bgImg:getContentSize().width)factor=-1 else self._bgImg:setAnchorPoint(ccp(0,0.5))
self._bgImg:setPositionX(self._bgImgX)end self._bgImg:setOpacity(0)self._bgImg:setRotation(-30*factor)
self._actionNum=self._actionNum+1 local arr=CCArray:create()local rotateTo=CCRotateTo:create(7/60,factor*5.2)
local fadeIn=CCFadeIn:create(7/60)arr:addObject(CCSpawn:createWithTwoActions(fadeIn,rotateTo))arr:addObject(CCRotateTo:create(3/60,0))
local cb=CCCallFunc:create(function()self._actionNum=self._actionNum-1 end)arr:addObject(cb)self._bgImg:runAction(CCSequence:create(arr))
end function _fillLeftHead(self)if self.dialogData.leftHeaderId and self.dialogData.leftHeaderId~=0 and self.dialogData.leftHeaderId~=""then
local url=self.dialogData.leftHeaderId self._leftImg:setVisible(true)local tempTb=self.dialogData:getLeftPicInfo()
self._leftImg:setId(tempTb.id)local size=self._leftImg:getContentSize()self._leftImg:stopAllActions()self._leftImg:setPositionX(self._leftImg:getLeftX())
if self.dialogData.dirType==DialogConst.m_nRightDirType then self._leftImg:setColor(ccc3(125,125,125))
self._leftImg:setZOrder(-2)else self._leftImg:setColor(ccc3(255,255,255))self._leftImg:setZOrder(-1)if not self._leftImg:isSpine()then
local action=CCScaleBy:create(1.5,1.01,1.01)local actionBack=action:reverse()self._leftImg:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(action,actionBack)))
end end else self._leftImg:setVisible(false)end if not self._isSameLeftId then self:_showChangeLeftHeadAction()
end end function _showChangeLeftHeadAction(self)local _x,_y=self._leftImg:getPosition()local _size=self._leftImg:getSize()
self._leftImg:setPositionX(_x-_size.width)self._leftImg:setOpacity(0)self._actionNum=self._actionNum+1
local arr=CCArray:create()local moveTo=CCMoveTo:create(9/60,ccp(_x,_y))local fadeIn=CCFadeIn:create(9/60)
arr:addObject(CCSpawn:createWithTwoActions(fadeIn,moveTo))local cb=CCCallFunc:create(function()self._actionNum=self._actionNum-1 end)
arr:addObject(cb)self._leftImg:runAction(CCSequence:create(arr))end
function _fillRightHead(self)if self.dialogData.rightHeaderId and self.dialogData.rightHeaderId~=""and self.dialogData.rightHeaderId~=0 then
local url=self.dialogData.rightHeaderId local tempTb=self.dialogData:getRightPicInfo()self._rightImg:setVisible(true)
self._rightImg:setId(tempTb.id)self._rightImg:setFlipX(true)self._rightImg:stopAllActions()local size=self._rightImg:getContentSize()
self._rightImg:setPositionX(g.config.designSize.width-self._rightImg:getLeftX())if self.dialogData.dirType~=DialogConst.m_nRightDirType then
self._rightImg:setColor(ccc3(125,125,125))self._rightImg:setZOrder(-2)else self._rightImg:setColor(ccc3(255,255,255))
self._rightImg:setZOrder(-1)if not self._rightImg:isSpine()then local action=CCScaleBy:create(1.5,1.01,1.01)
local actionBack=action:reverse()self._rightImg:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(action,actionBack)))
end end if self._rightHero then self._rightHero:removeFromParentAndCleanup(true)self._rightHero=nil end
else self._rightImg:setVisible(false)end if not self._isSameRightId then self:_showChangeRightHeadAction()
end end function _showChangeRightHeadAction(self)local _x,_y=self._rightImg:getPosition()local _size=self._rightImg:getSize()
self._rightImg:setPositionX(_x+_size.width)self._rightImg:setOpacity(0)self._actionNum=self._actionNum+1
local arr=CCArray:create()local moveTo=CCMoveTo:create(9/60,ccp(_x,_y))local fadeIn=CCFadeIn:create(9/60)
arr:addObject(CCSpawn:createWithTwoActions(fadeIn,moveTo))local cb=CCCallFunc:create(function()self._actionNum=self._actionNum-1 end)
arr:addObject(cb)self._rightImg:runAction(CCSequence:create(arr))end
function _getHeroHeadUrl(self)return"gameImage/body/body_diaochan.png"end
function _typerEnd(self)self:_clearTyperEndTimer()if self.dialogData.dialogEndPauseTime>0 then self._typerEndTimer=g.timerManager:addTimer(self.dialogData.dialogEndPauseTime,nil,function()self:dialogEnd()end,1)
end end function dialogEnd(self)if self._actionNum>0 then return end self:_clearTyperEndTimer()self:_clearSound()
super.dialogEnd(self)end function _clearTyperEndTimer(self)if self._typerEndTimer==-1 then return end g.timerManager:removeTimer(self._typerEndTimer)
self._typerEndTimer=-1 end function _clearSound(self)if self._soundId then AudioEngine.stopEffect(self._soundId)
self._soundId=nil end end function dispose(self)self:_clearSound()self:_clearTyperEndTimer()if self._dialogLbl then
self._dialogLbl:dispose()end if self._rightImg then if self._rightImg:getParent()then self._rightImg:removeFromParentAndCleanup(true)
end end if self._leftImg then if self._leftImg:getParent()then self._leftImg:removeFromParentAndCleanup(true)
end end self._typerEndTimer=-1 self._dialogLbl=nil self._leftImg=nil self._rightImg=nil self._blankBg=nil
self._nameLbl=nil self._nameSp=nil super.dispose(self)end
function closeDialogAction(self,endCb)local num=3 local function cb()num=num-1 if num<=0 then if endCb then endCb()end
end end self:_outChangeLeftHeadAction(cb)self:_outChangeRightHeadAction(cb)self:_outChangeSpeakerAction(cb)
end
end end,true)
