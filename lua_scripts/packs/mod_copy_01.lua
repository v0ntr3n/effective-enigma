local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/copy/CopyChangeSceneEffectPanel",function(...) module(...,_SU"BasePanel",_PS)
function ctor(a,b,c)
super.ctor(a,b)
a._backCb=c.backCb
local d=c.effects
a:_loadSceneArmature(d[1],d[2],d[3])
if c.soundEffects then
for e,f in ipairs(c.soundEffects)do
AudioEngine.playEffectByID(f)
end
end
end
function _loadSceneArmature(a,b,c,d)
if not b then
a:_clearSceneArmature()
a._lastArmatureName=b
return
end
if a._lastArmatureName==b then
return
end
a._lastArmatureName=b
a:_clearSceneArmature()
g.assetManager:loadRes(string.format("copy/%s",b))
local e=ccp(c or 0,d or 0)
a._sceneArmature=CCArmature:create(b)
a:addChild(a._sceneArmature,-999)
local f=a._sceneArmature:getAnimation()
f:play(b)
f:setMovementEventCallFunc(
function(b,c)
if tonumber(c)==1 then
a:close()
end
end
)
a._sceneArmature:setPosition(e)
end
function close(a)
if a._backCb then
local b=a._backCb
a._backCb=nil
b()
end
super.close(a)
end
function _clearSceneArmature(a)
if a._sceneArmature and a._sceneArmature:getParent()then
a._sceneArmature:removeFromParentAndCleanup(true)
end
a._sceneArmature=nil
if a._lastArmatureName then
g.assetManager:removeRes(string.format("copy/%s",a._lastArmatureName))
end
end
function clear(a)a:_clearSceneArmature()super.clear(a)end
function getName(a)return g.panelNameConst.copyChangeSceneEffectPanel end end)
_R("game/modules/copy/CopyConsts",function(...) module(...,const)
COPY_KIND_NORMAL=2
COPY_KIND_ELITE=1
COPY_GOFOOD=4
COPY_KIND_DAILY=3
COPY_KIND_GUILD=99
COPY_KIND_DISCOVER=100
COPY_KIND_PILL=101
COPY_KIND_JOINTSKILL=102
COPY_KIND_DARK_GOLD=103
COPY_TYPE_1=1
COPY_TYPE_2=2
COPY_TYPE_3=3
COPY_EMBATTLE_POS1=1
COPY_EMBATTLE_POS2=2
COPY_EMBATTLE_POS3=3
COPY_EMBATTLE_POS4=4
COPY_GOT_BOX_REWARD="copy.copy_got_box_reward"
COPY_SWEEP_CHANGE="copy.copy_sweep_change"
COPY_PROCESS_CHANGE="copy.copy_process_change"
COPY_GET_FRESHER_REWARD="copy.copy_get_fresher_reward"
COPY_DEGREE_TYPE_1=1
COPY_DEGREE_TYPE_2=2
COPY_DEGREE_TYPE_3=3 end)
_R("game/modules/copy/CopyEndGetFragmentPanel",function(...) module(...,_SU"BasePanel",_PS)
function ctor(a,b,c)
a._endCb=c.endCb
a._resMap={}
a._lastFragmentPos=c.lastFragmentPos or ccp(568,640)
a._lastFragmentPos=g.layerManager.tipsLayer:convertToNodeSpace(a._lastFragmentPos)
a:_initLayout(c.info)
super.ctor(a)
a:setBlackBg(true)
AudioEngine.playEffectByID(452)
a:_startMotion()
end
function _startMotion(a)
local b=a._lastFragmentPos.x
local c=a._lastFragmentPos.y
local d=0.7
local e=(b-568)/489
local f=(c-271)/489
local g=0.3/489
local h=CCArray:create()
local i=129
local j=10/60
c=c-i*f
b=b-i*e
d=d+i*g
h:addObject(CCSpawn:createWithTwoActions(CCMoveTo:create(j,ccp(b,c)),CCScaleTo:create(j,d)))
i=314
j=30/60
c=c-i*f
b=b-i*e
d=d+i*g
h:addObject(CCSpawn:createWithTwoActions(CCMoveTo:create(j,ccp(b,c)),CCScaleTo:create(j,d)))
i=46
j=10/60
c=c-i*f
b=b-i*e
d=d+i*g
h:addObject(CCSpawn:createWithTwoActions(CCMoveTo:create(j,ccp(b,c)),CCScaleTo:create(j,d)))
h:addObject(CCDelayTime:create(1.5))
local k=function()
if a._endCb then
a._endCb()
end
end
h:addObject(CCCallFunc:create(k))
a._layout:runAction(CCSequence:create(h))
end
function _initLayout(a,b)
a._layout=Layout:create()
g.layerManager.tipsLayer:addChild(a._layout)
a._layout:setPosition(a._lastFragmentPos)
a._layout:setScale(0.7)
a._img=ImageView:create()
a._img:setAnchorPoint(ccp(0.5,0.5))
a._layout:addChild(a._img)
a._img:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,b[2]))
for c=3,#b do
local d=b[c]
local e=d[1]
local f=string.format("astrolabe/%s",e)
a._resMap[#a._resMap+1]=f
g.assetManager:loadRes(f)
local h=CCArmature:create(e)
local i=h:getAnimation()
i:play(e)
local j=d[2]
if j>1 then j=j+1 end
a._layout:addNode(h,j)
end
end
function _clearRes(a)
if a._layout then
if a._layout:getParent()then
a._layout:removeFromParentAndCleanup(true)
end
a._layout=nil
end
for b,c in pairs(a._resMap)do
g.assetManager:removeRes(c)
end
a._resMap=nil
end
function dispose(a)
a:nextGuide()
a:_clearRes()
super.dispose(a)
end
function getName(a)return g.panelNameConst.copyEndGetFragmentPanel end
function getGuideName(a)return"CopyEndGetFragmentPanel"end
_B(_M,"unregGuide",635,"nextGuide",833,"regGuide",634,"guideProcess",2288,"_guideLogic",7382,"guideClear",108) end)
_R("game/modules/copy/CopyEndGetStarPanel",function(...) module(...,_SU"BasePanel",_PS)
CopyConsts=_RM"copy.CopyConsts"
LabelTyperDecorate=_RU"LabelTyperDecorate"
MOTION_URL="copy/fubentongguanTX_lan"
MOTION_URL_1="copy/fubentongguanTX_huang"
function ctor(a,b,c)
super.ctor(a,b)
g.assetManager:loadRes(MOTION_URL)
g.assetManager:loadRes(MOTION_URL_1)
a._cb=c["cb"]
a._chapterId=c["id"]
a:_initLayout()
g.guideManager:register(a)
end
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_cuplicate_Clearance")
a:addWidget(a._layout)
a._chapterDto=g.databaseManager.copyChapterReader:getCopyChapterInfoById(a._chapterId)
local b=a._layout:getUIByName("Label_chapter")
b:setText(a._chapterDto.chapterName)
b=a._layout:getUIByName("Label_title")
b:setText(a._chapterDto.name)
a._titleImg=a._layout:getUIByName("Image_title")
a._passImg=a._layout:getUIByName("Image_tag")
a._motionPanel=a._layout:getUIByName("Panel_motion")
a._layout:getUIByName("Label_chapterDes"):setText("")
a._typerLbl=LabelTyperDecorate:new()
a._typerLbl:regLabel(a._layout:getUIByName("Label_chapterDes"),function()a:_typerEndCb()end,3)
a._destinyDesLbl=a._layout:getUIByName("Label_destinyDes")
a:_playMotion()
a:panelReady()
end
function _typerEndCb(a)
g.uiEffectUtil:playFadeIn(a._destinyDesLbl,10,15)
g.uiEffectUtil:playScaleToAndFadeInThenScaleTo(a._passImg,40,48,5.8,0.8,51,1,function()
AudioEngine.playEffectByID(g.soundConst.SOUND_ARENA_DEFEATED)
end)
local b=a._chapterDto.fightEndFragmentMotionInfo
if b then
local c="fubentongguanTX_huang"
if b[1]==2 then
c="fubentongguanTX_lan"
end
a:_addAnimation(a._motionPanel,c,c.."_dongtai",c.."_changtai")
end
a:_initFragmantLayout()
AudioEngine.playEffectByID(g.soundConst.SOUND_TX_COPY_END_GET_STAR)
local d=CCArray:create()
d:addObject(CCDelayTime:create(8/60))
d:addObject(CCCallFunc:create(function()
if a._fragmentLayout then
a._fragmentLayout:setVisible(true)
end
end))
d:addObject(CCDelayTime:create(42/60))
d:addObject(CCCallFunc:create(function()
a:setOutSideClose(true,true)
end))
a:runAction(CCSequence:create(d))
end
function _playMotion(a)
a._titleImg:setOpacity(0.2)
g.uiEffectUtil:playFadeInAndMoveTo(a._titleImg,1,8,0,-150)
a._passImg:setOpacity(0.2)
a._destinyDesLbl:setOpacity(0)
local b=CCArray:create()
b:addObject(CCDelayTime:create(9/60))
b:addObject(CCCallFunc:create(function()
a._typerLbl:setText(a._chapterDto.passCopyDes)
end))
a:runAction(CCSequence:create(b))
end
_B(_M,"_addAnimation",7225)
function close(a)
if a._cb~=nil then
a._cb()
a._cb=nil
end
super.close(a)
end
function clear(a)
g.guideManager:nextStep(a._guideDto)
g.guideManager:unregister(a)
g.assetManager:removeRes(MOTION_URL)
g.assetManager:removeRes(MOTION_URL_1)
a:_clearFragmentRes()
end
function getName(a)return g.panelNameConst.copyEndGetStarPanel end
function _initFragmantLayout(a)
a:_clearFragmentRes()
local b=a._chapterDto.fightEndFragmentMotionInfo
if not b or#b<2 then return end
a._fragmentLayout=Layout:create()
a._motionPanel:addChild(a._fragmentLayout)
a._fragmentLayout:setVisible(false)
a._fragmentResMap={}
local c=ImageView:create()
c:setAnchorPoint(ccp(0.5,0.5))
a._fragmentLayout:addChild(c)
c:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,b[2]))
for d=3,#b do
local e=b[d]
local f=e[1]
local h=string.format("astrolabe/%s",f)
a._fragmentResMap[#a._fragmentResMap+1]=h
g.assetManager:loadRes(h)
local i=CCArmature:create(f)
local j=i:getAnimation()
j:play(f)
local k=e[2]
if k>1 then k=k+1 end
a._fragmentLayout:addNode(i,k)
end
local l=6
local m=0.6
local n=a._fragmentLayout
local o,p=n:getPosition()
local q=CCMoveTo:create(m,ccp(o,p-l))
local r=CCMoveTo:create(m,ccp(o,p))
n:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(q,r)))
end
_B(_M,"_clearFragmentRes",5793)
function getGuideName(a)return"CopyEndGetStarPanel"end
_B(_M,"guideProcess",556,"guideClear",108) end)
_R("game/modules/copy/CopyEnterPanel",function(...) module(...,_SU"BasePanel",_PS)
CopyConsts=_RM"copy.CopyConsts"
function ctor(a,b,c)
AudioEngine.playEffectByID(448)
g.assetManager:addSpriteFrameByName("UI_cuplicate")
super.ctor(a,b)
a:_initLayout()
a._timerId=g.timerManager:addTimer(0.5,a._motion2End,nil,1,a)
a.cb=c["cb"]
a:_freshLayout(c.kind)
a._layout:setOpacity(128)
g.uiEffectUtil:playFadeInAndMoveTo(a._layout,1,5,147,0)
end
function _motion2End(a)
local b=CCFadeOut:create(15/60)
local c=CCArray:create()
c:addObject(b)
local d=function()
a:close()
end
c:addObject(CCCallFunc:create(d))
a._layout:runAction(CCSequence:create(c))
end
function _freshLayout(a,b)
local c=string.format("%s%s.png",g.resPathConst.PublicWordSource,a:_getNameImgByKind(b))
a._nameImg:loadTexture(c)
end
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_cuplicate_copyName")
a:addWidget(a._layout)
a._nameImg=a._layout:getUIByName("Image_copyname")
end
function _getNameImgByKind(a,b)
local c={}
c[CopyConsts.COPY_KIND_NORMAL]="public_word_commoncopy"
c[CopyConsts.COPY_KIND_ELITE]="public_word_elitecopy"
c[CopyConsts.COPY_KIND_DAILY]="public_word_dailycopy"
c[CopyConsts.COPY_KIND_GUILD]="public_word_clancopy"
c[CopyConsts.COPY_KIND_DISCOVER]="public_word_jiaofei"
c[CopyConsts.COPY_KIND_PILL]="public_word_lianyufuben"
c[CopyConsts.COPY_KIND_JOINTSKILL]="public_word_emengfuben"
c[CopyConsts.COPY_KIND_DARK_GOLD]="public_word_lianyufuben"
return c[b]
end
_B(_M,"_clearTimer",2570)
function clear(a)
g.assetManager:removeSpriteFrameByName("UI_cuplicate")
a:_clearTimer()
if a.cb~=nil then
a.cb()
end
end
function getName(a)return g.panelNameConst.copyEnterPanel end end)
_R("game/modules/copy/CopyFightProxy",function(...) module(...,_SC"BaseProxy",_PS)GuideConst=_RC"GuideConst"_ins=nil
_B(_M,"ins",951)
_callback=nil _callbackparam=nil _type=0 _drops=nil
_B(_M,"essentialData",1492,"copyfightDataByType",2328)
fightCallback=nil fightCallbackArgs=nil
_B(_M,"checkFightData",2318,"prepareFightData",3198)
function getAttackDataFromServer(a,b,c,d)if d==nil or type(d)~="function"then return end if c==GuideConst.FIRST_COPY_ID then g.network:sendMsg(g.netConst.CS_USER_BEFORE_LOGIN_FIGHT,function(b)a._drops=(type(b)=="table")and b.drop or nil d(b)end,{})else g.network:sendMsg(g.netConst.CS_COPY_ATTACK,function(b)a._drops=(type(b)=="table")and b.drop or nil d(b)end,{b,c})end end
function getAttackDrops(a)return a._drops end
function setAttackDrops(a,b)a._drops=b end
_B(_M,"getFormationHeros",5211) end)
_R("game/modules/copy/CopyFresherRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
CopyConsts=_RM"copy.CopyConsts"
_copyProxy=_RM("copy.CopyProxy"):ins()
TemplateItem=_RS"item.TemplateItem"
TemplateItemFullScreenTips=_RU"fullScreenTips.TemplateItemFullScreenTips"
UIEffectUtil=_RU"UIEffectUtil"
function ctor(a,b)super.ctor(a,b)a:initPanel()end
_B(_M,"initPanel",4242,"initComp",7936)
function onFetchFresherReward(a)
local b=g.mainData.copyData
local c=b:getPassCopyNum()
local d=b.fresherRewardIndex
local e=g.databaseManager.currentConfigReader:getRowById(1).copy_fresher_reward
if d>#e then
a:close()
else
nextRewardData=e[d]
local f=g.itemFactory:getRecord(nextRewardData[2])
local h,i
i=nextRewardData[1]
if c>i then
h=i
else
h=c
end
h=h-2
i=i-2
local j=i-h
if j==0 then
a.intro1Lab:setVisible(true)
a.intro2Pnl:setVisible(false)
local k=function(a,b)
if b==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
elseif b==TOUCH_EVENT_ENDED then
_copyProxy:fetchFresherReward()
end
end
a.itemBtn:addTouchEventListener(k)
else
a.intro1Lab:setVisible(false)
a.intro2Pnl:setVisible(true)
a.intro22Lab:setText(string.format(lang("shen_79"),f.name))
a.copyNumImg:setText(j)
local l=TemplateItem:new()
l:initData(nextRewardData[2],1)
local m={item=l,isShowInfoTips=true}
local n=function(a,b)
if b==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
elseif b==TOUCH_EVENT_ENDED then
local c=TemplateItemFullScreenTips:new(m,a)
g.layerManager.tipsLayer:addChild(c)
end
end
a.itemBtn:addTouchEventListener(n)
end
a.itemBtn:loadTextureNormal(string.format("%sfresherReward/fresherReward_%d.png",g.resPathConst.GameImage,nextRewardData[3]))
a.itemNameLab:setText(f.name)
a.itemNameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(f.quality)))
a.jinduLab:setText(string.format("%d/%d",h,i))
a.jinduProg:setPercent(h/i*100)
end
end
_B(_M,"getName",388,"_createSoundTab",1953,"_createEventTab",533,"clear",992,"regNote",1198,"removeNote",638) end)
_R("game/modules/copy/CopyProxy",function(...) module(...,_SC"BaseProxy",_PS)
CopyConsts=_RM"copy.CopyConsts"
enStoryProxy=_RM("story.EnStoryProxy"):ins()
enDialogProxy=_RM("dialog.EnDialogProxy"):ins()
fightProxy=require("game.battle.fight.FightProxy"):ins()
copyFightProxy=_RM("copy.CopyFightProxy"):ins()
CopyAccountDto=_RS"copy.CopyAccountDto"
GuideConst=_RC"GuideConst"
SpecialTextEventDto=_RS"story.storyEvents.SpecialTextEventDto"
enRebelProxy=_RM("rebel.EnRebelProxy"):ins()
curCopyChapterId=nil
curCopyId=nil
_newCanFightCopyIds=nil
function setMotionContainerXFunc(a,b)a._getMotionContainerXFunc=b end
function getMotionContainerX(a)
if a._getMotionContainerXFunc then
return a._getMotionContainerXFunc()
end
return 0
end
function fightForceClose(a)a._isCopyFirstFight=false a._isCopyEndDialog=false end
function fightFailed(a,b)
if a.curCopyId==GuideConst.FIRST_COPY_ID then
a:firstCopyFightEndLogic()
return
end
a._isFightSuccess=false
local c=CopyAccountDto:new()
c.type=CopyAccountDto.TYPE_COPY
c.fightReport=b
c.battle_bg=a.battleInfo.pic
c.refightCb=function()
g.moduleManager.backScene()
a:fightById(a.curCopyId,nil,true,true)
end
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=c})
a:_fightFailedToServer()
end
function _fightFailedToServer(a)
g.network:sendMsg(g.netConst.CS_COPY_FAIL,function()end,{a.curCopyChapterId,a.curCopyId})
end
function firstCopyFightEndLogic(a)
local b=g.databaseManager.storyBattleReader:getRowById(2)
local c=b.content
local
d=string.gsub(c,"\\n","\n")
local e={d}
local f=0
local h=3
if b.endDelay then
h=b.endDelay/1000
end
local function i()
g.moduleManager.open(g.sceneNameConst.createUserScene)
end
a:playGuideFightVideo(i,true)
end
function setJumpGuideFight(a)a._isJumpGuideFight=true end
function playGuideFightVideo(a,b,c)
if true then
if b then b()end
return
end
if not c then
g.moduleManager.open(g.panelNameConst.firstFightVideoSoundPanel)
end
a._isPlayedGuideFightVideo=true
local d=CCFileUtils:sharedFileUtils():fullPathForFilename("platformRes/platform_tiaoguodonghua.png")
local e={path=CCFileUtils:sharedFileUtils():fullPathForFilename("movie/openingFilm.mp4"),orientation="2",icon=d}
local function f()
g.moduleManager.close(g.panelNameConst.firstFightVideoSoundPanel)
if b then b()end
end
g.SDKUtil.playVideo(e,f)
end
function fightSuccess(a,b,c)
if a.curCopyId==GuideConst.FIRST_COPY_ID then
a:firstCopyFightEndLogic()
return
end
local d=false
local e=CopyAccountDto:new()
local f=function()
if not d then
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=e})
end
end
local h=function()
d=true
local function b()
d=false
removeNotification(g.noteConst.LEVEL_UP_PANEL_CLOSE,a)
f()
end
regNotification(g.noteConst.LEVEL_UP_PANEL_CLOSE,b,a)
end
if not b then
Logger.showFatal("战报为nil，章节为："..a.curCopyChapterId.."，据点ID是："..a.curCopyId)
end
a:fightEnd(b,function(c,d,h,i)
a._isFightSuccess=true
e.type=CopyAccountDto.TYPE_COPY
local j=g.databaseManager.copyChapterReader:getCopyChapterInfoById(a.curCopyChapterId)
if j.copyType==a.CopyConsts.COPY_TYPE_2 then
e.type=CopyAccountDto.TYPE_COPY_ELITE
end
e.fightReport=b
e.battle_bg=a.battleInfo.pic
e.starNum=c
e.starBitArray=h
_,e.exp=a:getCopyExp()
local k=a.copyFightProxy:getAttackDrops()
e.drop,e.copper=a:groupDrops(k)
local l=i.star_fragment
if l then
for m,n in pairs(l)do
table.insert(e.drop,{g.priceTypeConst.ITEM,tonumber(m),tonumber(n)})
end
end
e.backCb=function()
local function b()
g.moduleManager.backScene()
end
a:checkFightEndPlot(b)
end
e.motionEndCb=function()
g.mainData.heroFormationData:addExp2MajorHero(d)
end
g.guideManager:register(a)
f()
end,true,true)
end
function getHtidByHid(a,b)
local c=g.mainData.heroFormationData:getAllHeroInfo()
for d,e in ipairs(c)do
if e.hid==b then return e.htid end
end
end
function _caleShowWinHeros(a,b)
local c={}
local d={}
c[1]=a:getHtidByHid(b)
d[1]=b
local e=g.mainData.heroFormationData
local f=e:getHeroNum()
if f<3 then
return c
end
local h=g.mainData.herosData:getMajorHeroInfo().htid
if g.mainData.herosData:getMajorHeroInfo().hid~=b then
c[2]=h
d[2]=g.mainData.herosData:getMajorHeroInfo().hid
end
local i=e:getAllHeroInfo()
for j,k in ipairs(i)do
local l=false
for m,n in ipairs(d)do
if n==k.hid then l=true;break end
end
if not l then c[#c+1]=k.htid end
if#c>=3 then break end
end
return c
end
function ctor(a)
super.ctor(a)
a._copyPanelBtnStatusMap={}
a._newCanFightCopyIds=nil
a.curCopyChapterId=nil
a.curCopyId=nil
regNotification(g.noteConst.LEVELREWARD_CLOSE_PANEL,a.checkOpenNewCopy,a)
end
function clearRebel(a)a._rebel=nil a._mysteryShop=nil end
function checkRebel(a,b)
if a._rebel and a._rebel["tid"]then
g.moduleManager.open(g.panelNameConst.rebelAppearPanel,{tid=a._rebel["tid"],id=a._rebel["id"],level=a._rebel["level"],backCb=b})
a._rebel=nil
a._mysteryShop=nil
else
a:checkMysteryShop(b)
end
end
function checkMysteryShop(a,b)
if a._mysteryShop then
g.moduleManager.open(g.panelNameConst.steryShopOpenPanel,{cb=b})
a._mysteryShop=nil
else
if b then b()end
end
end
function checkOpenNewCopy(a)
if a._isCopyFirstFight then
local b=g.databaseManager.copyChapterReader:getCopyChapterInfoById(a.curCopyChapterId)
if a.curCopyChapterId~=1001 and a.curCopyChapterId~=1000 and b.nextChapterId and a:checkChapterIsOpen(b.nextChapterId)then
end
a._isCopyFirstFight=false
return true
end
return false
end
function checkHasPassChapterMotion(a,b)
if a._isCopyFirstFight then
local c=g.databaseManager.copyChapterReader:getCopyChapterInfoById(a.curCopyChapterId)
local function d()
a._isCopyFirstFight=false
if c.nextChapterId then
if g.mainData.copyData:checkCopyChapterHasOpen(c.nextChapterId)then
a:clearRebel()
local d=a.CopyConsts.COPY_KIND_NORMAL
if c.copyType==a.CopyConsts.COPY_TYPE_2 then
d=a.CopyConsts.COPY_KIND_ELITE
end
g.moduleManager.close(g.panelNameConst.copyPanel)
g.moduleManager.open(g.panelNameConst.copySelectPanel,{copyKind=d,openChapter={a.curCopyChapterId,c.nextChapterId}})
end
end
if b then b()end
end
if a.curCopyChapterId~=1000 and g.mainData.copyData:checkCopyChapterIsFinished(a.curCopyChapterId)and c.copyType==a.CopyConsts.COPY_TYPE_1 then
g.moduleManager.open(g.panelNameConst.copyEndGetStarPanel,{id=a.curCopyChapterId,cb=d})
else
d()
end
else
if b then b()end
end
end
function setNeedCheckFightEndPlot(a,b)a._isNeedCheckFightEndPlot=b end
function checkFightEndPlot(a,b)
local function c()
if b then b()end
end
if not a._isNeedCheckFightEndPlot then
c()
return
end
local d=g.databaseManager.copyReader:getCopyInfoById(a.curCopyId)
if d.story2 then
enStoryProxy:playStoryByIdArr(d.story2,c)
else
c()
end
end
function checkFightBackToCopyEndDialog(a,b)
local function c()
g.moduleManager.close(g.panelNameConst.copyEndGetFragmentPanel)
if b then b()end
end
if not a._isCopyEndDialog then c();return end
a._isCopyEndDialog=false
local d=g.databaseManager.copyReader:getCopyInfoById(a.curCopyId)
local function e()
if a._isFightSuccess and d.dialogSuccess then
enDialogProxy:showDialog(d.dialogSuccess,function()a:_checkFightEndFragmentMotion(d,c,true,a._isFightSuccess)end)
elseif(not a._isFightSuccess)and d.dialogFail then
enDialogProxy:showDialog(d.dialogFail,function()a:_checkFightEndFragmentMotion(d,c,true,a._isFightSuccess)end)
else
a:_checkFightEndFragmentMotion(d,c,true,a._isFightSuccess)
end
end
a:_checkFightEndFragmentMotion(d,e,false,a._isFightSuccess)
end
function _checkFightEndFragmentMotion(a,b,c,d,e)
if not e then
if c then c()end
return
end
local f=b.fightEndFragmentMotionInfo
if f==nil or#f<2 then
if c then c()end
return
end
if d then
if f[1]~=2 or(not e)then
if c then c()end
return
end
else
if f[1]~=1 then
if c then c()end
return
end
end
g.moduleManager.open(g.panelNameConst.copyEndGetFragmentPanel,{info=f,endCb=c,lastFragmentPos=a._lastFragmentPos})
end
function checkFightEndDialog(a,b,c)
local function d()
if b then b()end
end
if not a:isFirstFight(a.curCopyId)then d();return end
local e=g.databaseManager.copyReader:getCopyInfoById(a.curCopyId)
if c and e.dialogSuccess then
enDialogProxy:showDialog(e.dialogSuccess,d)
elseif(not c)and e.dialogFail then
enDialogProxy:showDialog(e.dialogFail,d)
else
d()
end
end
function checkIsNeedOpenMotionById(a,b)
if a._newCanFightCopyIds==nil then return false end
for c=1,#a._newCanFightCopyIds do
if a._newCanFightCopyIds[c]==b then return true end
end
return false
end
function clearNewCanFightCopyId(a)a._newCanFightCopyIds=nil end
function dispose(a)sendNotification("copyProxy_dispose")end
_ins=nil
_B(_M,"ins",951)
function getCopyIDs(a,b)
local c=g.mainData.copyData:getChapterInfoDtoById(b)
return c.copyIds
end
function getAllBoxByChapter(a,b)return g.mainData.copyData:getAllBoxByChapter(b)end
function getChapterIds(a,b,c)
local d={}
local e={}
local f=nil
if b==a.CopyConsts.COPY_TYPE_1 then
e=g.mainData.copyData.normalChapterList or{}
elseif b==a.CopyConsts.COPY_TYPE_2 then
e=g.mainData.copyData.eliteChapterList or{[2001]=true}
end
d=a:_caleAllOpenChapters(e)
f=d[#d]
if c==false then return d end
local function h()
if not d[#d]then return false end
local a=g.databaseManager.copyChapterReader:getCopyChapterInfoById(d[#d])
if a.nextChapterId then
table.insert(d,a.nextChapterId)
return true
end
return false
end
local i=1
while true do
if not h()then
break
end
i=i+1
if i>3 then break end
end
return d,f
end
function checkChapterIsOpen(a,b)
local c=g.databaseManager.copyChapterReader:getCopyChapterInfoById(b)
if g.mainData.copyData:getChapterInfoDtoById(b)~=nil then return(g.mainData.userdata.level>=c.level_limit)end
return false
end
function _caleAllOpenChapters(a,b)
local c={}
for d,e in pairs(b)do
if g.mainData.copyData:checkCopyChapterHasOpen(d)then
if tonumber(g.databaseManager.copyChapterReader:getCopyChapterInfoById(d).isShow)==1 then
table.insert(c,d)
end
end
end
local function f(a,b)
local c=g.databaseManager.currentConfigReader:getNormalCopyChapterPriority(a)
local d=g.databaseManager.currentConfigReader:getNormalCopyChapterPriority(b)
return c<d
end
table.sort(c,f)
return c
end
function getChapterStarNum(a,b)
local c=g.mainData.copyData:getChapterInfoDtoById(b)
if c then
return c.starNum
end
return 0
end
function getChapterGotRewards(a,b)
local c=g.mainData.copyData:getChapterInfoDtoById(b)
return c.gotRewards
end
function getCopyLessTimes(a,b)
local c=g.mainData.copyData:getCopyInfoDto(b)
return c.canDefeatNum
end
function getChapterStarReward(a,b,c,d)
g.network:sendMsg(g.netConst.CS_COPY_GET_REWARD,function(e)a:_getChapterStarRewardCb(e,b,c,d)end,{b,c-1})
end
function _getChapterStarRewardCb(a,b,c,d,e)
g.guideManager:register(a)
local f=g.mainData.copyData:getChapterInfoDtoById(c)
f.gotRewards:addDecimal(2^(d-1))
local h=g.databaseManager.copyChapterReader:getCopyChapterInfoById(c)
g.rewardManager:addRewardsByFixTb(h:getRewardByBoxIndex(d),false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,h:getRewardByBoxIndex(d))
sendNotification(a.CopyConsts.COPY_GOT_BOX_REWARD)
if e~=nil then e()end
end
function reduceCopyLessTimes(a,b,c)
local d=g.mainData.copyData:getCopyInfoDto(b)
d.canDefeatNum=d.canDefeatNum-c
sendNotification(g.noteConst.COPY_NUM_CHANGE,{copyId=b,num=d.canDefeatNum})
end
function fightEnd(a,b,c,d,e)
d=d or false
if d==true then
local function f(f)
if tonumber(f.battle_result)==0 then
a:fightFailed(b)
return
end
a._rebel=f["rebel"]
a._mysteryShop=f["mystery_shop"]
if a._mysteryShop then
g.mainData.shopSteryData:getSteryData()
end
enRebelProxy:onFindRebel(a._rebel)
local h=f["addHero"]
if h and h.pos then
g.mainData.herosData:addNewHeroAndSet2Position(h.pos,h.heroInfo)
end
a.copyFightProxy:setAttackDrops(f["drop"])
a:_copyFightEndCb(d,f,c,f['drop'],e)
end
g.network:sendMsg(g.netConst.CS_COPY_PASS,f,{a.curCopyChapterId,a.curCopyId,b or{}})
else
a:_copyFightEndCb(d,nil,c)
end
end
function reduceFailedExecution(a)
local b=g.databaseManager.copyReader:getCopyInfoById(a.curCopyId)
a:_reduceExecution(b.executionSpendFailed)
end
function sendNewPassCopyId(a)
if a._newPassCopyId then
sendNotification(g.noteConst.COPY_CHANGE_NOTE,a._newPassCopyId)
a._newPassCopyId=nil
end
end
function _copyFightEndCb(a,b,c,d,e,f)
local h=g.databaseManager.copyReader:getCopyInfoById(a.curCopyId)
local i,j
local k=nil
local l=c.star or 3
local m=false
local n=nil
if b==true then
n=g.mainData.copyData:getCopyInfoDto(a.curCopyId)
local o=n.starNum
local p=tonumber(c.star_status)or 0
if p>0 then
k=n:addStarNumByBitDecimal(p)
l=n.starNum
m=l>o
else
n:resetStarNum(l)
a:_addChapterPassNum(h.chapterId)
sendNotification(a.CopyConsts.COPY_PROCESS_CHANGE)
end
a:_addChapterStarNum(h.chapterId,l-o)
a:_reduceExecution(h.executionSpendSuccess-h.executionSpendFailed)
a._newCanFightCopyIds=g.mainData.copyData:caleNextCopyByCopyId(a.curCopyId)
i,j=a:getCopyExp()
a._newPassCopyId=a.curCopyId
a:sendNewPassCopyId()
if not f then
g.mainData.heroFormationData:addExp2MajorHero(j)
end
else
end
a:reduceCopyLessTimes(a.curCopyId,1)
if e then
local q=a:caleDropsCopperNum(e)
g.mainData.userdata:addCopper(q)
end
local r=function()
if d then
if k then
l=0
for a=1,3 do
l=l+k:getBitValueByIndex(a)
end
end
d(l,j,k,c)
end
end
if m then
a:_dealEliteStarReward(h,n)
g.moduleManager.open(g.panelNameConst.copyStarRewardPanel,{id=a.curCopyId,backCb=r})
else
r()
end
end
function _dealEliteStarReward(a,b,c)
for d,e in ipairs(c.starIndexChangeArr)do
local f=b.starConditionRewardArr[e]
g.rewardManager:addRewardsByFixTb(f,false)
end
end
function getCopyExp(a)
local b=g.databaseManager.copyReader:getCopyInfoById(a.curCopyId)
return b["exp_1"],b["exp_1_hero"]*tonumber(g.mainData.userdata.level)
end
function _addChapterStarNum(a,b,c)
if c<1 then return end
local d=g.mainData.copyData:getChapterInfoDtoById(b)
d.starNum=d.starNum+c
end
function _addChapterPassNum(a,b)
local c=g.mainData.copyData:getChapterInfoDtoById(b)
if c.passStronghNum then
c.passStronghNum=c.passStronghNum+1
else
c.passStronghNum=1
end
end
_B(_M,"_reduceExecution",1256)
function getExecution(a)return g.mainData.userdata.execution end
function isFirstFight(a,b)return a:getCopyStarNum(b)<1 end
function getCopyStarNum(a,b)
local c=g.mainData.copyData:getCopyInfoDto(b)
if not c then return 0 end
return c.starNum
end
function getCopyPointBoxRewardIsGot(a,b)
local c=g.mainData.copyData:getCopyInfoDto(b)
if not c then return false end
return c.boxRewardIsGot
end
function fightSweep(a,b,c,d,e,f)
if e==true or e==false then
a._isMultipleNum=e
end
local h=g.databaseManager.copyReader:getCopyInfoById(a.curCopyId)
local i=h.dropItems
for j,k in ipairs(i)do
if g.mainData.bagData:checkBagIsFullByTid(k)then
return false
end
end
a._breakSweepCb=false
g.network:sendMsg(g.netConst.CS_COPY_SWEEP,function(d)a:_copySweepCb(d,b,c,f)end,{a.curCopyChapterId,a.curCopyId,b,a._isMultipleNum},d)
end
_B(_M,"breakSweepCb",105)
function _copySweepCb(a,b,c,d,e)
local function f()
if not a._breakSweepCb and d~=nil then d(b)end
end
local h=g.mainData.copyData:getCopyInfoDto(a.curCopyId)
local i=g.databaseManager.copyReader:getCopyInfoById(a.curCopyId)
a:_reduceExecution(i.executionSpendSuccess*c)
a:reduceCopyLessTimes(a.curCopyId,c)
local j=true
if(not g.moduleManager:checkHasOpenPanel(g.panelNameConst.copySweepPanel))and
(not g.moduleManager:checkHasOpenPanel(g.panelNameConst.copyOneKeySweepPanel))then
j=false
a._rebel=b["rebel"]
a._mysteryShop=b["mystery_shop"]
if a._mysteryShop then
g.mainData.shopSteryData:getSteryData()
end
enRebelProxy:onFindRebel(a._rebel,e)
f()
else
a._rebel=b["rebel"]
a._mysteryShop=b["mystery_shop"]
if a._mysteryShop then
g.mainData.shopSteryData:getSteryData()
end
enRebelProxy:onFindRebel(a._rebel,e)
end
local k,l=a:getCopyExp()
g.mainData.heroFormationData:addExp2MajorHero(l*c)
local m=0
for n,o in pairs(b)do
m=m+a:caleDropsCopperNum(o)
end
g.mainData.userdata:addCopper(m)
sendNotification(a.CopyConsts.COPY_SWEEP_CHANGE)
if j then
f()
end
end
function caleDropsCopperNum(a,b)local c,d=a:groupDrops(b)return d end
_B(_M,"groupDrops",6479)
function resetAtkNum(a,b,c)
local d=g.databaseManager.copyReader:getCopyInfoById(b)
local e=g.mainData.copyData:getCopyInfoDto(b)
local f=g.mainData.userdata.vip
if f<g.databaseManager.vipReader:getMaxVipLevel()then
f=f+1
end
local h=g.databaseManager.vipReader:getCopyResetNumLimit(g.mainData.userdata.vip)
local i=g.databaseManager.vipReader:getCopyResetNumLimit(f)
if e.resetNum>=h then
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("shen_80"),tip2=string.format(lang("shen_81"),g.mainData.userdata.vip+1,i)})
return
end
local j=g.databaseManager.copyChapterReader:getCopyChapterInfoById(d.chapterId)
local k=a:getResetAtkNumPrice(j.copyType,e.resetNum+1)
local function l()
g.network:sendMsg(g.netConst.CS_COPY_RESET_ATK_NUM,function(d)a:_resetAtkNumCb(d,b,k,c)end,{d.chapterId,b})
end
local m={sureCb=l,tip1=string.format(lang("shen_82"),k),tip2=string.format(lang("shen_83"),h-e.resetNum),spendNum=k}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,m)
end
function _resetAtkNumCb(a,b,c,d,e)
if b=="max_num"then
return
end
local f=g.mainData.copyData:getCopyInfoDto(c)
local h=g.databaseManager.copyReader:getCopyInfoById(c)
f.canDefeatNum=h.chanllengeTimesLimit
f.resetNum=f.resetNum+1
g.mainData.userdata:delGoldRecharge(d)
g.alertSuspend:showAlert(lang("reset_success"))
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
if e~=nil then e()end
end
function resetCopyListAtkNum(a,b,c)
local d={}
local e=0
local f=g.databaseManager.vipReader:getCopyResetNumLimit(g.mainData.userdata.vip)
for h,i in ipairs(b)do
if g.mainData.copyData:checkCopyHasOpen(i)then
if g.mainData.copyData:getCopyCanDefeatNum(i)==0 then
local j=g.databaseManager.copyReader:getCopyInfoById(i)
local k=g.mainData.copyData:getCopyInfoDto(i)
local l=g.databaseManager.copyChapterReader:getCopyChapterInfoById(j.chapterId)
local m=g.mainData.copyData:getCopyMaxNum(i)
if k.resetNum<f then
local n=g.databaseManager.copyChapterReader:getCopyChapterInfoById(j.chapterId)
e=e+a:getResetAtkNumPrice(n.copyType,k.resetNum+1)
table.insert(d,{j.chapterId,i})
end
end
end
end
if#d==0 then
g.alertSuspend:showAlert(lang("translate_1184"))
else
local function o()
g.network:sendMsg(g.netConst.CS_COPY_ONE_KEY_RESET_ATK,function(b)a:onResetCopyListAtkNum(b,d,e,c)end,{d})
end
local p={sureCb=o,tip1=string.format(lang("shen_82"),e),spendNum=e}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,p)
end
end
function onResetCopyListAtkNum(a,b,c,d,e)
for f,h in ipairs(c)do
local i=g.mainData.copyData:getCopyInfoDto(h[2])
local j=g.databaseManager.copyReader:getCopyInfoById(h[2])
i.canDefeatNum=j.chanllengeTimesLimit
i.resetNum=i.resetNum+1
end
g.mainData.userdata:delGoldRecharge(d)
g.tipsManager:showTextTips(lang("dota_reset_ok"))
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
if e~=nil then e()end
end
function getResetAtkNumPrice(a,b,c)
local d=nil
if b==1 then
d=g.databaseManager.currentConfigReader:getNormalCopyResetAtkNumPriceConfig()
else
d=g.databaseManager.currentConfigReader:getEliteCopyResetAtkNumPriceConfig()
end
for e=1,#d do
if d[e][1]>=c then return d[e][2]end
end
return 0
end
function checkFightByIdCondition(a,b)
local c=g.databaseManager.copyReader:getCopyInfoById(b)
local d=a:getExecution()
if d<c.executionSpendSuccess then
g.moduleManager.open(g.panelNameConst.buyItemUsePanel,{id=22102})
return false
end
if a:getCopyLessTimes(b)<1 then g.alertSuspend:showAlert(lang("shen_53"));return false end
local e=c.levelLimit
if e and e>g.mainData.userdata.level then
g.alertSuspend:showAlert(string.format(lang("shen_84"),e))
return false
end
local f=a:isFirstFight(b)
local h=nil
if f then
h=c.dropItems_first
else
h=c.dropItems
end
for i,j in ipairs(h)do
if g.mainData.bagData:checkBagIsFullByTid(j)then
return false
end
end
return true
end
function _attackCdAlert(a)g.tipsManager:showAlertSuspend(lang("shen_85"))end
function fightById(a,b,c,d,e)
local f=a._lastAttackTime or 0
if(b~=GuideConst.FIRST_COPY_ID)then
if a:getCopyStarNum(b)==0 and a._lastAttackId~=b then
local h=g.databaseManager.currentConfigReader:getCopyFightCd()
if g.mainData.userdata.level<=h[1][1]and g.timeManager:getServerTime()-f<h[1][2]then
a:_attackCdAlert()
return
end
end
end
if(b~=GuideConst.FIRST_COPY_ID)and(not a:checkFightByIdCondition(b))then return end
local i=g.databaseManager.copyReader:getCopyInfoById(b)
if(i.point_id)then
g.stat.sendStat(i.point_id)
end
local j=false
a.curCopyId=b
a.curCopyChapterId=i.chapterId
a._isCopyFirstFight=b~=GuideConst.FIRST_COPY_ID and a:isFirstFight(a.curCopyId)
a._isCopyEndDialog=a._isCopyFirstFight
local function k(d)
if d=="cd"then
g.loadingManager:hideDataLoading("copyProxyFightById")
g.loadingManager:hideSwitchLoading()
a:_attackCdAlert()
return
end
if(b~=GuideConst.FIRST_COPY_ID)and a:getCopyStarNum(b)==0 then
a._lastAttackTime=g.timeManager:getServerTime()
a._lastAttackId=a.curCopyId
end
if c then
c()
end
if a.curCopyId==GuideConst.FIRST_COPY_ID then
g.guideManager:register(a)
end
fightProxy:clearData()
fightProxy:setFightData(d)
local f=i._fightInfo
local h=i.attackControls
if(b==GuideConst.FIRST_COPY_ID)or a:isFirstFight(a.curCopyId)then
f=i._firstFightInfo
h=i.attackControls_first
end
a.battleInfo=f
local j=false
local k=nil
local l=nil
if b~=GuideConst.FIRST_COPY_ID then
j=not a:isFirstFight(a.curCopyId)
if(not j)and(not f.isDialog)then
local m=g.mainData.userdata.level
local n=g.mainData.userdata.vip
local o=g.databaseManager.currentConfigReader:getCopyDircetJumpVipLimit()
if n>=o[3]or m>=o[2]then
j=true
l=o[1]-1
if l and l>0 then
k=string.format(lang("translate_1185"),g.util:getChineseByNum(l))
else
l=nil
end
else
local p=g.databaseManager.currentConfigReader:getCopyJumpCondition()
if n>=p[3]or m>=p[2]then
j=true
l=p[1]-1
if l and l>0 then
k=string.format(lang("translate_1186"),o[3],g.util:getChineseByNum(l))
else
l=nil
end
else
local q=g.databaseManager.currentConfigReader:getCopyShowJumpBtnLimit()
if n>=q[3]and m>=q[2]then
j=true
l=q[1]-1
k=string.format(lang("translate_1187"),p[2],p[3],g.util:getChineseByNum(p[1]))
else
j=false
end
end
end
end
end
local r={bgPic=f.pic,
bgSound=f.music,
appearance_type=f.appearance_type,
dialog=f.dialog,
fightCondition=f.judge,
hideFightEffect=not i.isStartFightMotion,
isDialog=f.isDialog,
isJump=j,
jumpRound=l,
jumpConditionStr=k,
showHero=f.fightShowHero,
isShowBarrageBtn=b~=GuideConst.FIRST_COPY_ID
}
fightProxy:setFightBaseData(r)
fightProxy:setFightOperateType(h)
if(not(b==GuideConst.FIRST_COPY_ID))then
a:reduceFailedExecution()
else
if a._isJumpGuideFight then
if e then g.loadingManager:hideDataLoading("copyProxyFightById")end
return
end
end
g.battleManager:creatFight(g.fightConst.COPY_NORMAL,{id=a.curCopyId,isFirstFight=(b==GuideConst.FIRST_COPY_ID)or a:isFirstFight(a.curCopyId)})
g.moduleManager.close(g.panelNameConst.copyInfo)
if e then g.loadingManager:hideDataLoading("copyProxyFightById")end
end
local function l()
if b==GuideConst.FIRST_COPY_ID then
a:firstCopyFightEndLogic()
return
else
if not d then g.loadingManager:showSwitchLoading()end
if e then g.loadingManager:showDataLoading("copyProxyFightById")end
a.copyFightProxy:getAttackDataFromServer(a.curCopyChapterId,a.curCopyId,k)
end
end
local function m()
l()
end
if(b==GuideConst.FIRST_COPY_ID)or a:isFirstFight(a.curCopyId)then
if#i.story1>0 then
a:setNeedCheckFightEndPlot(true)
j=true
if i.story1 then
enStoryProxy:playStoryByIdArr(i.story1,m)
else
m()
end
else
m()
end
else
a:setNeedCheckFightEndPlot(false)
l()
end
end
function getCopyPointBoxReward(a,b,c,d)
local e=g.databaseManager.copyReader:getCopyInfoById(b)
if g.mainData.bagData:bagIsFullByBagReward(e.boxReward)then return end
g.network:sendMsg(g.netConst.CS_COPY_GET_POINT_BOX_REWARD,function(b)a:_getCopyPointBoxRewardCb(b,e,c,d)end,{e.chapterId,b})
end
function _getCopyPointBoxRewardCb(a,b,c,d,e)
if b=="ok"then
g.guideManager:register(a)
local f=g.mainData.copyData:getCopyInfoDto(c.id)
f.boxRewardIsGot=true
g.rewardManager:addRewardsByFixTb(c.boxReward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c.boxReward)
if d then
d(e)
end
end
end
function essentialData(a)
return{g.mainData.userdata,g.mainData.halidomData,g.mainData.heroSkinData,g.mainData.bingFuData,g.mainData.copyData,g.mainData.eliteCopyData,g.mainData.bagData,g.mainData.herosData,g.mainData.heroFormationData,g.mainData.rebelData,g.mainData.shopSteryData}
end
_B(_M,"getAllOpenedCopyChapter",1036)
function checkHasOpenedByChapterId(a,b)
local c=a:getAllOpenedCopyChapter()or{}
for d,e in ipairs(c)do
if tonumber(e)==tonumber(b)then
return true
end
end
return false
end
function checkIsFirstInNormalCopy(a,b)
if a.isFirstInNormal~=false then
local c=a:getChapterIds(a.CopyConsts.COPY_TYPE_1,false)
return b==c[#c]
end
return false
end
function changeIsFirstInNormalCopy(a)a.isFirstInNormal=false end
function saveOpenedCopyChapter(a,b)
local c=a:getAllOpenedCopyChapter()or{}
c[#c+1]=tonumber(b)
g.mainData.configData:setConfig("opened_copy_chapters",c)
a:changeIsFirstInNormalCopy()
end
function reopenCopyPanel(a,b)
g.moduleManager.close(g.panelNameConst.copyPanel)
g.moduleManager.open(g.panelNameConst.copyPanel,b)
end
function checkIsReachConditionByIndex(a,b,c)
local d=g.mainData.copyData:getCopyInfoDto(b)
return d.starStatusBitArr:getBitValueByIndex(c)==1
end
function getGuideName(a)return"CopyProxy"end
_B(_M,"guideProcess",1592,"guideClear",2226)
function fetchFresherReward(a)
local b=g.mainData.copyData
local c=b:getPassCopyNum()
local d=b.fresherRewardIndex
local e=g.databaseManager.currentConfigReader:getRowById(1).copy_fresher_reward[d]
if c<e[1]then
g.alertSuspend:showAlert(lang("shen_86"))
else
g.loadingManager:showDataLoading("fetchFresherReward")
regNotification(g.noteConst.BAG_DATA_CHANGE,a.onGetRewardItem,a)
a.tItemInfo=e[2]
g.network:sendMsg(g.netConst.CS_COPY_FETCH_FRESHER_REWARD,function(b)a:onFetchFresherReward(b,e[2])end)
end
end
function onFetchFresherReward(a,b,c)
local d=g.mainData.copyData
local e=d.fresherRewardIndex
d.fresherRewardIndex=e+1
sendNotification(a.CopyConsts.COPY_GET_FRESHER_REWARD)
end
function onGetRewardItem(a)
g.network:sendMsg(g.netConst.CS_SHOP_USE,function(b,c)a:onUseItem(b,c)end,{a.tItemInfo,1})
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
function onUseItem(a,b,c)
for d,e in pairs(b)do
if"execution"==d then
g.mainData.userdata:addExecution(e)
g.tipsManager:showTextTips(lang("gain")..e..g.databaseManager.priceIconReader:getName(g.priceTypeConst.EXECUTION))
elseif"arena_coin"==d then
g.mainData.userdata:addArenaCoin(e)
g.tipsManager:showTextTips(lang("gain")..e..g.databaseManager.priceIconReader:getName(g.priceTypeConst.ARENA_COIN))
elseif"fame"==d then
g.mainData.userdata:addFame(e)
g.tipsManager:showTextTips(lang("gain")..e..g.databaseManager.priceIconReader:getName(g.priceTypeConst.FAME))
elseif"pet_coin"==d then
g.mainData.userdata:addPetCoin(e)
g.tipsManager:showTextTips(lang("gain")..e..g.databaseManager.priceIconReader:getName(g.priceTypeConst.PET_COIN))
elseif"world_team_coin"==d then
g.mainData.userdata:addWroldTeamCoin(e)
g.tipsManager:showTextTips(lang("gain")..e..g.databaseManager.priceIconReader:getName(g.priceTypeConst.TEAM_COIN))
elseif"world_person_score"==d then
g.mainData.userdata:addCrossBattleCoin(e)
g.tipsManager:showTextTips(lang("gain")..e..g.databaseManager.priceIconReader:getName(g.priceTypeConst.CROSS_COIN))
elseif"lordwar_coin"==d then
g.mainData.userdata:addLordwarCoin(e)
g.tipsManager:showTextTips(lang("gain")..e..g.databaseManager.priceIconReader:getName(g.priceTypeConst.LORDWAR_COIN))
elseif"godarm_coin"==d then
g.mainData.userdata:addGodArmCoin(e)
g.tipsManager:showTextTips(lang("gain")..e..g.databaseManager.priceIconReader:getName(g.priceTypeConst.GODARM_COIN))
elseif"tower_coin"==d then
g.mainData.userdata:addTowerCoin(e)
g.tipsManager:showTextTips(lang("gain")..e..g.databaseManager.priceIconReader:getName(g.priceTypeConst.TOWER_COIN))
elseif"hero_soul"==d then
g.mainData.userdata:addHeroSoul(e)
g.tipsManager:showTextTips(lang("gain")..e..g.databaseManager.priceIconReader:getName(g.priceTypeConst.HERO_SOUL))
elseif"awake_arm_coin"==d then
g.mainData.userdata:addAwakeArmCoin(e)
g.tipsManager:showTextTips(lang("gain")..e..g.databaseManager.priceIconReader:getName(g.priceTypeConst.AWAKEARM_COIN))
elseif"rebel_coin"==d then
g.mainData.userdata:addRebelCoin(e)
g.tipsManager:showTextTips(lang("gain")..e..g.databaseManager.priceIconReader:getName(g.priceTypeConst.REBEL_COIN))
elseif"destiny_star"==d then
g.mainData.userdata:addDestinyStar(e)
g.tipsManager:showTextTips(lang("gain")..e..g.databaseManager.priceIconReader:getName(g.priceTypeConst.DESTINY_STAR))
elseif"copper"==d then
g.mainData.userdata:addCopper(e)
g.tipsManager:showTextTips(lang("gain")..e..g.databaseManager.priceIconReader:getName(g.priceTypeConst.COPPER))
elseif"prestige"==d then
g.mainData.userdata:addPrestige(e)
g.tipsManager:showTextTips(lang("gain")..e..g.databaseManager.priceIconReader:getName(g.priceTypeConst.PRESTIGE))
elseif"gold"==d then
g.mainData.userdata:addGoldRecharge(e)
g.tipsManager:showTextTips(lang("gain")..e..g.databaseManager.priceIconReader:getName(g.priceTypeConst.GOLD))
elseif"item"==d then
local f={}
for h,i in pairs(e)do
table.insert(f,{g.priceTypeConst.ITEM,h,i})
end
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,f)
elseif"treasure_fragment"==d then
local j={}
for k,l in pairs(e)do
table.insert(j,{g.priceTypeConst.ITEM,k,l})
end
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,j)
elseif"energy"==d then
g.mainData.userdata:addEnergy(e)
g.tipsManager:showTextTips(lang("gain")..e..g.databaseManager.priceIconReader:getName(g.priceTypeConst.ENERGY))
elseif"hero"==d then
if type(e)=="table"then
for m,n in pairs(e)do
local o={}
o["type"]=g.priceTypeConst.HERO
o["id"]=m
g.moduleManager.open(g.panelNameConst.gainSignalItemShowPanel,o)
end
end
end
end
g.loadingManager:hideDataLoading("fetchFresherReward")
end
function checkCopyHaveBox(a,b)
local c,d=a:getChapterIds(b,false)
for e,f in ipairs(c)do
if g.mainData.copyData:checkCopyChapterHasNotGetBoxReward(f)then
return true
end
end
return false
end
function getCopyPanelBtnStatus(a,b)return a._copyPanelBtnStatusMap[b]end
function setCopyPanelBtnStatus(a,b,c)a._copyPanelBtnStatusMap[b]=c end
function backupFragmentPos(a,b)a._lastFragmentPos=b end end)
_R("game/modules/copy/common/CopyDialog",function(...) module(...,_SU"BaseUI",_PS)
HAS_MOTION=false
LabelTyperDecorate=_RU"LabelTyperDecorate"
function ctor(a)
a._timeGap=g.databaseManager.currentConfigReader:getConfig()["copy_interval"]
a._timerId=-1
a:initlayout()
end
function setFlip(a)a._bgImg:setFlipX(true)end
_B(_M,"initlayout",5351,"setDialogStr",5523)
function _playMotion(a)
a._dialogLbl:setText("")
a._typerLbl=LabelTyperDecorate:new()
a._typerLbl:regLabel(a._dialogLbl)
local b=a._layout
local c=1
b:setOpacity(0)
b:setRotation(-30*c)
local d=CCArray:create()
local e=CCRotateTo:create(7/60,c*5.2)
local f=CCFadeIn:create(7/60)
d:addObject(CCSpawn:createWithTwoActions(f,e))
d:addObject(CCRotateTo:create(3/60,0))
local g=CCCallFunc:create(function()a._typerLbl:setText(a._dialogStr)end)
d:addObject(g)
b:runAction(CCSequence:create(d))
end
_B(_M,"startTimer",3974,"_onTimer",5495,"clearTimer",3074,"clearTimer_lblHide",3076,"createInstance",239,"dispose",3593) end)
_R("game/modules/copy/common/DailyCopyFightSceneTips",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",130)
function _initlayout(a)
a._layout=g.baseJsonUI:new("UI_cuplicate_battle")
a:addChild(a._layout)
a._layout:addEvent(a:_createTabEvent())
a._wordLblUI=a._layout:getUIByName("Label_word")
a._bgImg=a._layout:getUIByName("Image_bg")
a._wordLblUI:setText("")
a._lblContainer=Layout:create()
a._bgImg:addChild(a._lblContainer)
a._lblContainer:setPosition(ccp(a._wordLblUI:getPositionX(),-10))
a.button_out=a._layout:getUIByName("Button_out")
a.button_in=a._layout:getUIByName("Button_in")
a.image_titleBg=a._layout:getUIByName("Image_titleBg")
a.image_x,a.image_y=a.image_titleBg:getPosition()
end
function setData(a,b,c)
a._data=b
a._fightScene=c
a._copyId=a._data.copyId
a._pointDto=g.databaseManager.dailyCopyReader:getDailyCopyPointDto(a._copyId)
a:_refreshLbl()
local d=a._lines*20+20+(a._lines-1)*5
a._bgImg:setSize(CCSize(a._bgImg:getSize().width,d))
a.button_out:setVisible(false)
end
_B(_M,"_createTabEvent",4384,"showView",8052,"refreshLayout",133,"_refreshLbl",8304)
function getTipsTypeAndValue(a)
local b=a._pointDto.fightTipsType
local c=0
if b==1 then
c=a:_getLessBleedPercent()
elseif b==2 then
c=a:_getEnemyLessBleedPercent()
elseif b==3 then
c=a:_getCurRound()
elseif b==4 then
c=math.floor(100-a:_getEnemyLessBleedPercent(true))
else
Logger.showFatal("没有识别的日常副本的奖励条件类型，daily_strongh表中的reward_type是:"..b.."，ID是:"..a._pointDto.id)
end
return{type=b,value=c}
end
function _groupLine1Tips(a)
local b=a._pointDto.fightTipsType
local c=""
if b==1 then
c=string.format("%s%d%%",lang("shen_18"),a:_getLessBleedPercent())
elseif b==2 then
c=string.format("%s%d%%",lang("shen_19"),a:_getEnemyLessBleedPercent())
elseif b==3 then
if a:_getMaxRound()then
c=string.format("%s%d/%d",lang("shen_20"),a:_getCurRound(),a:_getMaxRound())
else
c=string.format(lang("shen_20"))
end
elseif b==4 then
c=string.format("%s%d%%",lang("shen_21"),math.floor(100-a:_getEnemyLessBleedPercent(true)))
else
Logger.showFatal("没有识别的日常副本的奖励条件类型，daily_strongh表中的reward_type是:"..b.."，ID是:"..a._pointDto.id)
end
a._lines=a._lines+1
return c or""
end
function _groupLine2Tips(a)
local b=a._pointDto.fightTips
b=b or""
if b~=""then
a._lines=a._lines+1
end
return b
end
function _groupLine3Tips(a)
local b=a._pointDto.fightTipsType
local c=""
local d=g.databaseManager.copyStarConditionReader:getConditionInfoById(a._pointDto.passConditionId)
local e=d.type or 0
if e==1 then
local f=math.floor(d.data1/d.data2*100)
local h=a:_getDemagePercent()
local i=""
if h>=f then
i=string.format("%d%%",f)
else
i=string.format("<tp=1,c=ff0000,fs=20>%d%%@|",f)
end
c=string.format(d.rewardTips,i)
elseif e==0 or e==""then
c=d.rewardTips
elseif e==3 then
local j=math.floor(d.data1/d.data2*100)
local k=a:_getLessBleedPercent()
local l=""
if k>=j then
l=string.format("%d%%",j)
else
l=string.format("<tp=1,c=ff0000,fs=20>%d%%@|",j)
end
c=string.format(d.rewardTips,l)
elseif e==9 then
local m=d.data2
local n=tonumber(a:_getCurRound())
local o=""
if n<=m then
o=tostring(m)
else
o=string.format("<tp=1,c=ff0000,fs=20>%d@|",m)
end
c=string.format(d.rewardTips,o)
elseif e==10 then
local p=math.floor(d.data1/d.data2*100)
local q=100-a:_getEnemyLessBleedPercent()
local r=""
if q>=p then
r=string.format("%d%%",p)
else
r=string.format("<tp=1,c=ff0000,fs=20>%d%%@|",p)
end
c=string.format(d.rewardTips,r)
else
Logger.showFatal("没有识别的日常副本的通关条件类型，daily_strongh表中的ID是:"..a._pointDto.id.."，get_star表中的ID是:"..d.id)
end
c=c or""
if c~=""then
a._lines=a._lines+1
end
return c
end
_B(_M,"_getDemagePercent",653,"_getLessBleedPercent",1340,"_getEnemyLessBleedPercent",3402,"_getCurRound",652,"_getMaxRound",654,"createInstance",239,"dispose",224) end)
_R("game/modules/copy/common/DropItemCell",function(...) module(...,_SU"BaseListViewCell",_PS)
function setData(a,b,c)
a:initLayout()
local d=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true,
g.priceTypeConst.TIPS_TYPE_CLICK,true,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
a:addChild(d)
super.setData(a,b,c)
end
_B(_M,"initLayout",212) end)
_R("game/modules/copy/common/DropItemCell_CopyEnd",function(...) module(...,_SU"BaseListViewCell",_PS)
function setData(a,b,c)
a:initLayout()
local d=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,true)
a:addChild(d)
super.setData(a,b,c)
end
_B(_M,"initLayout",212) end)
_R("game/modules/copy/common/DropItemCell_noName",function(...) module(...,_SU"BaseListViewCell",_PS)
function setData(a,b,c)
a:initLayout()
local d=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_7,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
a:addChild(d)
super.setData(a,b,c)
end
_B(_M,"initLayout",212) end)
_R("game/modules/copy/common/DropItemCell_sweep",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a)
super.ctor(a)
a._itemContainer=Layout:create()
a:addChild(a._itemContainer)
a._itemContainer:setPosition(ccp(40,40))
end
function setData(a,b,c)
a:initLayout()
local d=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,
g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
a._itemContainer:addChild(d)
d:setAnchorPoint(ccp(0.5,0.5))
super.setData(a,b,c)
end
_B(_M,"initLayout",602)
function getItemContainer(a)return a._itemContainer end end)
_R("game/modules/copy/common/HeroHeadCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_template=nil
_expPro=nil
_headContainer=nil
_timerId=nil
function ctor(a)
a._timerId=-1
a._headContainer=nil
a:_initLayout()
end
function _initLayout(a)
a._template=g.baseJsonUI:new("UI_fuben2_jieSuanHead")
a:addChild(a._template)
a._headContainer=Layout:create()
local b=a._template:getUIByName("Image_jieSuanHeroFrame")
a._template:addChild(a._headContainer)
a._headContainer:setPosition(ccp(b:getPositionX(),b:getPositionY()))
a._expPro=a._template:getUIByName("ProgressBar_heroExp")
end
function setData(a,b,c)
super.setData(a,b,c)
local d=b
local e=g.mainData.herosData:getHeroInfo(d)
a:_playExpMotion(e)
a._headContainer:removeAllChildren()
local f=g.priceIconFactory:createIconById(g.priceTypeConst.HERO,e.htid,1,g.priceTypeConst.TYPE_1,nil,g.priceTypeConst.TIPS_TYPE_NONE)
a._headContainer:addChild(f)
end
function _playExpMotion(a,b)
a:_clearTimer()
local c,d,e=b:getHistoryExpInfo()
local f,h,i=b:getExpInfo()
local j=0
local k=0
if f>c+1 then
k=e-d+h
for l=c+1,f-1 do
k=k+b:getLevelTotalExp(l)
end
elseif f>c then
k=e-d+h
else
k=h-d
end
j=k/50
local m=0
local function n(f)
m=m+j
if m>=k then
a:_clearTimer()
end
d=d+j
if d>=e then
local h=a._template:convertToWorldSpace(ccp(50,50))
g.tipsManager:showTextTips(lang("shen_22"),h)
d=d-e
c=c+1
e=b:getLevelTotalExp(c)
end
local i=d/e*100
if i>100 then
i=100
elseif i<0 then
i=0
end
a._expPro:setPercent(i)
end
a._timerId=g.timerManager:addMsTimer(n,30,nil,0)
end
function _clearTimer(a)
if a._timerId==-1 then return end
g.timerManager:removeMsTimer(a._timerId)
a._timerId=-1
end
function dispose(a)a:_clearTimer()super.dispose(a)end end)
_R("game/modules/copy/common/PriceDataInfoItem",function(...) module(...,seeall("lib.Class"),_PS)_silverLbl=nil _goldLbl=nil _tiliLbl=nil
function regUI(a,b,c,d)
a._silverLbl=c
a._goldLbl=d
a._tiliLbl=b
a:_updata()
end
function new(a,...)return super.new(a,...)end
function ctor(a)
a._silverLbl=nil
a._goldLbl=nil
a._tiliLbl=nil
a._bindGoldLbl=nil
a:addBindable()
end
function addBindable(a)
g.mainData.userdata:bindSetter("copper",a._copperChange,a)
g.mainData.userdata:bindSetter("gold",a._goldChange,a)
g.mainData.userdata:bindSetter("execution",a._executionChange,a)
end
function _removeBindable(a)
g.mainData.userdata:unbindSetter("copper",a)
g.mainData.userdata:unbindSetter("gold",a)
g.mainData.userdata:unbindSetter("execution",a)
end
function _copperChange(a)local b=g.mainData.userdata.copper a._silverLbl:setText(b)end
function _goldChange(a)local b=g.mainData.userdata.gold a._goldLbl:setText(b)end
function _executionChange(a)local b=g.mainData.userdata.execution a._tiliLbl:setText(b)end
function _updata(a)
a:_copperChange()
a:_goldChange()
a:_executionChange()
end
function dispose(a)
a:_removeBindable()
a._silverLbl=nil
a._goldLbl=nil
a._tiliLbl=nil
end end)
_R("game/modules/copy/copyEnd/BaseCopyResultSprite",function()return function(...) module(...,_SM"copy.copyEnd.CopyAccountBaseSprite",_PS)
_M=getfenv(1)
FriendCommonCell=_RM"copy.copyEnd.FriendCommonCell"
CopyAccountCell=_RM"copy.copyEnd.CopyAccountCell"
CopyAccountTitleCell=_RM"copy.copyEnd.CopyAccountTitleCell"
CopyAccountExpProgressCell=_RM"copy.copyEnd.CopyAccountExpProgressCell"
CopyEndButton=_RM"copy.copyEnd.CopyEndButton"
local EMPTY_OPTS={}
function applyBattleSpeedScale()
local a=g.databaseManager.currentConfigReader:getQuickenMultipleMax()
local b=(a-1)/g.databaseManager.currentConfigReader:getQuickenGearNum()
local c=g.localDataManager:getNumber(g.pid..g.noteConst.NOTE_TIME_SCALE)or 0
c=c<=0 and(1+b)or c
local d=CCUserDefault:sharedUserDefault():getBoolForKey(g.pid..g.noteConst.NOTE_QUICK_OPEN)
CCDirector:sharedDirector():getScheduler():setTimeScale(d and c or 1)
end
function createHeroActionSprite(a,b,c)
local d=nil
if b and b~=0 then
local e=g.databaseManager.fashionReader:getRowById(b)
local f=g.databaseManager.heroReader:getRowById(a)
d=e["model"][f["sex"]]
elseif g.mainData.userdata.utid==a then
d=g.mainData.herosData:getMajorHeroInfo():getMotionId()
else
local h=g.databaseManager.heroReader:getRowById(a)
if h.motion_id==nil then
Logger.showFatal("StoryNpc.regNpcId注册英雄出错了，没有找到英雄的motion_id，npcId是："..(c or a))
end
d=h.motion_id
end
local i=g.actionDisplayManager:getActionSprite({type=g.modelConst.MT_USERSPRITE,motion_id=d,name=""})
i:setPositionX(-50)
i:setScale(1.15)
return i
end
function playDropItemsSequence(a,b)
if not a._dto.drop then
a:_dropsMotionEnd()
return
end
if b and a._dto.is_legendCopy then
a._list:setPositionY(a._list:getPositionY()+40)
end
a._listViewAdapter_item:resetData(a._dto.drop)
local c=a._listViewAdapter_item:getShowAllCell()
local d=#c
local e=0
for f,h in ipairs(c)do
h:setOpacity(0)
end
local function i()
e=e+1
if e>d then
a:_dropsMotionEnd()
return
end
AudioEngine.playEffectByID(90)
local b=c[e]
local f,h=b:getPosition()
b:setPositionX(f-65)
local j=CCArray:create()
j:addObject(CCSpawn:createWithTwoActions(CCFadeIn:create(8/60),CCMoveTo:create(8/60,ccp(f+10,h))))
local k=CCCallFunc:create(function()
g.uiEffectUtil:playArmatureOnce("diaoluowupinTX","diaoluowupinTX",ccp(40,40),1,b)
i()
end)
j:addObject(CCSpawn:createWithTwoActions(CCSequence:createWithTwoActions(CCDelayTime:create(1/60),k),CCMoveTo:create(2/60,ccp(f,h))))
b:runAction(CCSequence:create(j))
end
i()
end
_B(_M,"_hasDrops",1588)
function _slideNode(a,b,c,d,e,f)
local g=f or EMPTY_OPTS
b:setPositionX(c-(g.startOffsetX or 80))
b:setPositionY(d)
b:setVisible(true)
b:setOpacity(0)
local h=CCArray:create()
if g.delay and g.delay>0 then
h:addObject(CCDelayTime:create(g.delay/60))
end
local i=(g.moveFrames or 8)/60
local j=g.overshootX or 20
h:addObject(CCSpawn:createWithTwoActions(CCFadeIn:create(i),CCMoveTo:create(i,ccp(c+j,d))))
if g.cbBeforeSettle and e then
h:addObject(CCCallFunc:create(e))
end
local k=g.settleFrames
if k==nil or k>0 then
h:addObject(CCMoveTo:create((k or 2)/60,ccp(c,d)))
end
if g.postDelay and g.postDelay>0 then
h:addObject(CCDelayTime:create(g.postDelay/60))
end
if not g.cbBeforeSettle and e then
h:addObject(CCCallFunc:create(e))
end
b:runAction(CCSequence:create(h))
end
function _addTitleCell(a,b,c,d,e,f,g)
local h=a.CopyAccountTitleCell:new()
a:addChild(h)
h:setData(c)
if b then
a[b]=h
end
a:_slideNode(h,d,e,f,g)
return h
end
function _addRewardPanel(a,b,c,d,e,f,g)
local h=Layout:create()
a:addChild(h)
a[b or"_rewardPanel"]=h
if e then
e(a,h)
end
a:_slideNode(h,c,d,f,{delay=g or 5})
return h
end
function _populateDtoResources(a,b,c)
local d=0
if a._dto.resource then
for e,f in ipairs(a._dto.resource)do
if not c or f[3]>0 then
local g=a.CopyAccountCell:new()
g:setData(f[1],f[3])
g:setPositionX(d)
b:addChild(g)
d=d+150
end
end
end
return d
end
function _populateCurrencySpecs(a,b,c,d)
local e=d or 0
for f,h in ipairs(c)do
local i=a._dto[h[1]]
local j=h[4]
local k=(j==true)or(j=="nonNil"and i~=nil)or(not j and i and i>0)
if k then
local l=a.CopyAccountCell:new()
l:setData(g.priceTypeConst[h[2]],i)
b:addChild(l)
l:setPositionX(e)
if h[3]then
a[h[3]]=l
end
e=e+150
end
end
return e
end
function _createDropItemCell3(a,b,c)
if c and b[1]~=g.priceTypeConst.ITEM then
local d=a.CopyAccountCell:new()
d:setData(b[1],b[3])
return d
end
local e=a.CopyAccountCell3:new()
local f=nil
if b then
local h=g.itemFactory:getItemTypeByTid(b[2])
local i=g.itemFactory:getReadMap()[h]
local j=i:getRowById(b[2])
f=g.resPathConst.Icon..j.small_pic..".png"
end
e:setData(b[1],b[3],f)
e:setPositionY(-10)
return e
end
function _addBackPrivilegeLabel(a,b,c,d,e)
if not g.mainData.activityBackData:isBackOpen()then
return
end
a.label=Label:create()
a.label:setFontSize(24)
a.label:setPosition(ccp(c,d))
a.label:setColor(ccc3(g.qualityColourConst.getColourByQualityId(6)))
b:addChild(a.label)
a.label:setText(g.mainData.activityBackData:getBackPrivilegeDesById(e))
g.util.addLabelStroke(a.label,ccc3(0x5c,0x33,0x20))
end
function _buildTopKingFormationPanel(a,b)
a.fPanel=g.baseJsonUI:new("UI_topKing_fightResult_formation")
a:addChild(a.fPanel)
if b then
a.fPanel:addTouchBeginSoundMap(a:createTabSound())
a.fPanel:addEvent(a:createTabEvent())
if a._dto.auto_close then
a.fPanel:getUIByName("Button_end"):setVisible(true)
end
end
local c=a._dto.formationInfo
local d=a.fPanel:getUIByName("Label_userName1")
local e=a.fPanel:getUIByName("Label_userName2")
local f=a.fPanel:getUIByName("Panel_FC1")
local h=a.fPanel:getUIByName("Panel_FC2")
local i=c.myInfo
local j=c.oppoInfo
d:setText(i.name)
d:setColor(ccc3(g.qualityColourConst.getColourByQualityId(i.quality)))
local k=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
k:setPosition(ccp(0,0))
f:addChild(k)
k:setText(i.fc)
e:setText(j.name)
e:setColor(ccc3(g.qualityColourConst.getColourByQualityId(j.quality)))
local l=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
l:setPosition(ccp(0,0))
h:addChild(l)
l:setText(j.fc)
for m=1,5 do
local n=a.fPanel:getUIByName("Image_profile"..m)
local o=a.fPanel:getUIByName("Label_name"..m)
local p=c.formation[m]
if p then
local q=g.databaseManager.heroReader:getRowById(p.htid)
local r=a.HeroIconInfo:new()
r:init(p)
local s=a.BaseHeroIcon:new()
s:setHeroInfo(r,100)
n:addChild(s)
s:refreshPlayerTitle()
local t=p.evolve_level>1 and("+"..p.evolve_level)or""
o:setText(q.name..t)
o:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(g.priceTypeConst.HERO,p.htid))))
else
n:setVisible(false)
end
end
a.fPanel:setPosition(ccp(320,190))
a.UIEffectUtil:playFadeInAndMoveBy(a.fPanel,0,10,40,0)
end
function setData(a,b)
a._dto=b
local c=a._entryMode
if c=="friend"then
a:_friendCellMotion()
elseif c=="reward"then
a:_rewardTitleCellMotion()
a:_rewardMotion()
elseif c=="itemOnly"then
a:_itemMotion()
elseif c=="formationReward"then
a:_rewardTitleCellMotion()
a:_playFormationMotion()
a:_rewardMotion()
elseif c=="resourceOrItem"then
if not a._dto.resource or#a._dto.resource==0 then
a:_itemMotion(true)
else
a:_rewardTitleCellMotion()
a:_rewardMotion()
end
end
end
function _friendCellMotion(a)
local b=a[a._friendClassField or"FriendCommonCell"]
a._friendCell=b:new()
a:addChild(a._friendCell)
local c=a._friendDtoField and a._dto[a._friendDtoField]or a._dto
a._friendCell:setData(c)
local d=a._friendPosX or 300
local e=a._friendPosY or 340
if a._friendDropShiftY and a:_hasDrops()then
e=e+a._friendDropShiftY
end
local f=a._afterFriendMode
local g=nil
if f~="none"then
g=function()
if f=="sendAndReplay"then
a:_sendMotion()
a:_replayMotion()
elseif f=="send"then
a:_sendMotion()
elseif f=="rewardAndReplay"then
a:_rewardTitleCellMotion()
a:_replayMotion()
elseif f=="replayThenReward"then
if a._dto.isHideReplay then
a:_rewardTitleCellMotion()
a:_rewardMotion()
return
end
a:_replayMotion()
elseif f=="reward"then
a:_rewardTitleCellMotion()
a:_rewardMotion()
elseif f=="rewardTitleOnly"then
a:_rewardTitleCellMotion()
elseif f=="unifyWorld"then
a:_replayMotion()
a:_rewardTitleCellMotion()
a:_rewardMotion()
a:_dropTitleCellMotion()
else
a:_allMotionEnd()
end
end
end
a:_slideNode(a._friendCell,d,e,g,{cbBeforeSettle=true})
end
function _sendMotion(a)
if a._skipSendButton then
a:_rewardTitleCellMotion()
a:_rewardMotion()
return
end
local b=a[a._sendBtnField or"CopyEndButton"]
a._sendCell=b:new()
if a._sendZOrder then
a:addChild(a._sendCell,a._sendZOrder)
else
a:addChild(a._sendCell)
end
if a._sendPassSuccess then
a._sendCell:setData(1,a._dto,true)
else
a._sendCell:setData(1,a._dto)
end
local c=a._sendPosX or 880
local d=a._sendPosY or 390
local e=a._afterSendMode
local f=nil
if e=="reward"or e==nil then
f=function()
a:_rewardTitleCellMotion()
a:_rewardMotion()
end
elseif e=="reward1"then
f=function()
a:_rewardTitleCellMotion1()
a:_rewardMotion1()
end
elseif e=="end"then
f=function()
a:_allMotionEnd()
end
end
a:_slideNode(a._sendCell,c,d,f,{
cbBeforeSettle=true,
overshootX=a._sendOvershootX or 20,
})
end
function _addReplayRewardPanel(a,b,c)
return a:_addRewardPanel("_rewardPanel",b,c,function(a,b)
a._replayDataCell=a.CopyEndButton:new()
a._replayDataCell:setData(4,a._dto,a._replayIsSuccess~=false)
b:addChild(a._replayDataCell)
a._replayDataCell:setPositionX(90)
end)
end
function _replayMotion(a)
if(a._respectHideReplay and a._dto.isHideReplay)or(a._respectHideReplayField and a._dto.hideReplay)then
return
end
if a._replayInRewardPanel then
a:_addReplayRewardPanel(a._replayPanelX or 400,a._replayPanelY or 177)
return
end
a._replayCell=a.CopyEndButton:new()
if a._replayZOrder then
a:addChild(a._replayCell,a._replayZOrder)
else
a:addChild(a._replayCell)
end
a._replayCell:setData(4,a._dto,a._replayIsSuccess~=false)
local b=a._replayPosX or 990
local c=a._replayPosY or 387
local d=nil
if a._afterReplayMode=="reward"then
d=function()
a:_rewardTitleCellMotion()
a:_rewardMotion()
end
end
a:_slideNode(a._replayCell,b,c,d,{
overshootX=a._replayOvershootX or 20,
})
end
function _rewardTitleCellMotion(a)
local b=a._rewardTitleType or 2
if a._firstRewardTitle3 and a._dto.isFirstReward then
b=3
end
local c=a.CopyAccountTitleCell:new()
a._rewardTitleCell=c
a:addChild(c)
c:setData(b)
if a._halidomAttrId and g.mainData.halidomData:getSystemAttr(a._halidomAttrId)>0 then
c:showAddLabel(true)
end
if a._hideTitleWordWhenHideReplay and a._dto.isHideReplay then
c._wordImg:setVisible(false)
end
local d=a._rewardTitleX or 400
local e=a._rewardTitleY or 222
if a._rewardTitleDropShiftY and a:_hasDrops()then
e=e+a._rewardTitleDropShiftY
end
if a._shiftDownWithoutDrop and not a:_hasDrops()then
e=e-a._shiftDownWithoutDrop
end
if a._eliteOffsetY and a._dto.type==a._dto.TYPE_COPY_ELITE then
e=e+a._eliteOffsetY
end
local f=a._afterRewardTitleMode
local h=nil
if f~="none"then
h=function()
if f=="dropTitle"then
a:_dropTitleCellMotion()
elseif f=="item"then
a:_itemMotion()
elseif f=="expPro"then
a:_expProMotion()
elseif f=="fightResult"then
a:_fightResultTitleCellMotion()
else
a:_allMotionEnd()
end
end
end
a:_slideNode(c,d,e,h,{
startOffsetX=a._rewardTitleStartOffsetX or 80,
postDelay=a._rewardTitlePostDelay or 0,
})
end
function _rewardMotion(a)
if a._replayBtnInReward then
a:_addReplayRewardPanel(a._rewardX or 400,a._rewardY or 177)
return
end
local b=a._rewardX or 400
local c=a._rewardY or 177
if a._rewardDropShiftY and a:_hasDrops()then
c=c+a._rewardDropShiftY
end
if a._shiftDownWithoutDrop and not a:_hasDrops()then
c=c-a._shiftDownWithoutDrop
end
if a._eliteOffsetY and a._dto.type==a._dto.TYPE_COPY_ELITE then
c=c+a._eliteOffsetY
end
local d=Layout:create()
a._rewardPanel=d
a:addChild(d)
local e=0
if a._useDtoResources then
a._dto.resource=a._dto.resource or{}
e=a:_populateDtoResources(d,a._filterPositiveResource)
end
if a._currencySpecs then
e=a:_populateCurrencySpecs(d,a._currencySpecs,e)
end
if a._populateRewards then
a:_populateRewards(d,e)
end
if a._rewardHasBackLabel and not a._skipRewardBackLabel then
a:createBackLabel()
end
if a._rewardHasLabel and not a._skipRewardLabel then
a:createLabel()
end
local f=nil
if a._afterRewardMode=="item"then
f=function()
a:_itemMotion()
end
end
a:_slideNode(d,b,c,f,{delay=5})
end
function _dropTitleCellMotion(a)
if not a:_hasDrops()then
a:_allMotionEnd()
return
end
a:_addTitleCell("_dropTitleCell",1,400,a._dropTitleY or 165,function()
a:_allMotionEnd()
end)
end
function _itemMotion(a,b)
if a._unconditionalItemTitle then
local c=a._itemTitleY or 172
if a._eliteOffsetY and a._dto.type==a._dto.TYPE_COPY_ELITE then
c=c+a._eliteOffsetY
end
if a._legendItemOffsetY and a._dto.is_legendCopy then
c=c+a._legendItemOffsetY
end
a:_addTitleCell("_itemTitleCell",1,a._itemTitleX or 400,c)
return
end
if a:_hasDrops()then
local d=a._itemTitleY or 230
if b then
d=d+100
end
a:_addTitleCell("_itemCell",a._itemTitleType or 1,a._itemTitleX or 400,d,function()
a:_allMotionEnd()
if a._itemCallsCreateLabel then
a:createLabel()
elseif a._itemCallsCreateBackLabel then
a:createBackLabel()
end
end,{cbBeforeSettle=true})
else
a:_allMotionEnd()
end
end
_B(_M,"getMajorHeroInfo",895)
function _expProMotion(a)
a._expProCell=a.CopyAccountExpProgressCell:new()
a:addChild(a._expProCell)
a._majorHero=a:getMajorHeroInfo()
local b,c,d=a._majorHero:getExpInfo()
a._expProCell:setData({level=b,percent=math.floor(c/d*100)})
local e=a._expProY or 198
if a._expProDropShiftY and a:_hasDrops()then
e=e+a._expProDropShiftY
end
if a._eliteOffsetY and a._dto.type==a._dto.TYPE_COPY_ELITE then
e=e+a._eliteOffsetY
end
local f=a._afterExpProMode
a:_slideNode(a._expProCell,400,e,function()
if f=="item"then
a:_itemMotion()
else
a:_allMotionEnd()
end
end)
if a._hideExpOnLegend and a._dto.is_legendCopy then
a._expProCell:setVisible(false)
end
end
_B(_M,"dispose",2221) end end,true)
_R("game/modules/copy/copyEnd/CopyAccountBaseSprite",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"setData",36)
function setMotionEndCb(a,b,c)a._motionEndCb=b a._motionEndCbInstance=c end
function _allMotionEnd(a)
if a._motionEndCb then
a._motionEndCb(a._motionEndCbInstance)
end
end
_B(_M,"createInstance",239,"dispose",2) end)
_R("game/modules/copy/copyEnd/CopyAccountCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",5531)
function setData(a,b,c,d,e)
a._iconPanel:removeAllChildrenWithCleanup(true)
a._numLbl:setText("")
if b then
if b~=g.priceTypeConst.EXP then
a._expImg:setVisible(false)
local f=g.priceIconFactory:createIconById(b,0,c,g.priceTypeConst.TYPE_6,false)
a._iconPanel:addChild(f)
f:setBgVisible(false)
else
a._expImg:setVisible(true)
end
else
a._expImg:setVisible(false)
end
if c then
if e then
if d then
a._numLbl:setText(d)
local h=Label:create()
a._numLbl:getParent():addChild(h)
h:setFontSize(a._numLbl:getFontSize())
h:setAnchorPoint(ccp(0,0.5))
h:setPositionY(a._numLbl:getPositionY())
h:setPositionX(a._numLbl:getPositionX()+a._numLbl:getSize().width)
h:setText(c)
h:setColor(e)
else
a._numLbl:setText(c)
a._numLbl:setColor(e)
end
else
if d then c=d..c end
a._numLbl:setText(c)
end
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/copy/copyEnd/CopyAccountCell2",function(...) module(...,_SU"BaseUI",_PS)
function ctor(a)
a._layout=g.baseJsonUI:new("UI_cuplicate_JieSuanReward")
a:addChild(a._layout)
a._desLbl=a._layout:getUIByName("Label_des")
a._iconPanel=a._layout:getUIByName("Panel_6")
a._numLbl=a._layout:getUIByName("Label_num")
end
function setData(a,b,c,d)
a._desLbl:setText(b)
a._iconPanel:removeAllChildrenWithCleanup(true)
a._numLbl:setText("")
if c then
if c~=g.priceTypeConst.EXP then
local e=g.priceIconFactory:createIconById(c,0,d,g.priceTypeConst.TYPE_6,false)
a._iconPanel:addChild(e)
e:setBgVisible(false)
else
a._expImg:setVisible(true)
end
else
end
if d then
a._numLbl:setText(d)
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/copy/copyEnd/CopyAccountCell3",function(...) module(...,_SU"BaseUI",_PS)
function ctor(a)
a._layout=g.baseJsonUI:new("UI_huntDeer_rewardCell")
a:addChild(a._layout)
a._img_exp=a._layout:getUIByName("Image_exp")
a._img_icon=a._layout:getUIByName("Image_raward")
a._lb_num=a._layout:getUIByName("Label_num")
end
function setData(a,b,c,d,e,f)
a._lb_num:setText("")
f=f or 1
if b then
if b==g.priceTypeConst.ITEM then
f=0.3
a._img_exp:setVisible(false)
elseif b~=g.priceTypeConst.EXP then
a._img_exp:setVisible(false)
local h=g.priceIconFactory:getPriceIconPath(b)
a._img_icon:loadTexture(h)
else
a._img_exp:setVisible(true)
end
else
a._img_exp:setVisible(false)
end
if d then
a._img_icon:loadTexture(d)
end
if f then
a._img_icon:setScale(f)
end
a._lb_num:setText(c)
if e then
a._lb_num:setColor(e)
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/copy/copyEnd/CopyAccountCell4",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",5531)
function setData(a,b,c,d,e,f)
Logger.showTrace(string.format("\n\n\t\t创建奖励：%d - %d\n",b,d))
a._iconPanel:removeAllChildrenWithCleanup(true)
a._numLbl:setText("")
if b then
if b~=g.priceTypeConst.EXP then
a._expImg:setVisible(false)
local h=g.priceIconFactory:createIconById(b,c,d,g.priceTypeConst.TYPE_6,false)
a._iconPanel:addChild(h)
h:setBgVisible(false)
else
a._expImg:setVisible(true)
end
else
a._expImg:setVisible(false)
end
if d then
if f then
if e then
a._numLbl:setText(e)
local i=Label:create()
a._numLbl:getParent():addChild(i)
i:setFontSize(a._numLbl:getFontSize())
i:setAnchorPoint(ccp(0,0.5))
i:setPositionY(a._numLbl:getPositionY())
i:setPositionX(a._numLbl:getPositionX()+a._numLbl:getSize().width)
i:setText(d)
i:setColor(f)
else
a._numLbl:setText(d)
a._numLbl:setColor(f)
end
else
if e then d=e..d end
a._numLbl:setText(d)
end
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/copy/copyEnd/CopyAccountExpProgressCell",function(...) module(...,_SU"BaseUI",_PS)
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
function ctor(a)
a._layout=g.baseJsonUI:new("UI_cuplicate_JieSuanLevelCell")
a:addChild(a._layout)
a._levelLbl=a._layout:getUIByName("Label_level")
a._progressLbl=a._layout:getUIByName("Label_num")
a._lvupPanel=a._layout:getUIByName("Panel_shengji")
a._bar=ProgressBarWithUI:new(a._layout:getUIByName("ProgressBar_exp"))
end
function setData(a,b)
a._level=b.level
a._levelLbl:setText(string.format("LV.%d",a._level))
a._lvupPanel:setVisible(false)
a._bar:setPercent(b.percent)
a._progressLbl:setText(string.format("%d%%",b.percent))
AudioEngine.playEffectByID(91)
end
function playExpProgressMotion(a,b)
local c=b.percent
a._targetLv=b.level
a._targetPer=b.percent
a._endCb=b.endCb
if a._level~=a._targetLv then
c=100
AudioEngine.playEffectByID(92)
end
a._bar:motionProgress(10/60,nil,c)
a._schedulerId=g.timerManager:addTimer(1/60,function(...)a:_refreshProgress()end)
end
function _refreshProgress(a)
local b=a._bar:getPercent()
a._progressLbl:setText(string.format("%d%%",b))
if a._isPausePro then return end
if a._level~=a._targetLv and b>=100 then
a._isPausePro=true
a:_levelUpMotion()
elseif a._level==a._targetLv and(b>=a._targetPer or b>=100)then
a._progressLbl:setText(string.format("%d%%",a._targetPer))
a:_clearTimer()
if a._endCb then
a._endCb()
end
end
end
function _levelUpMotion(a)
local b=a._lvupPanel
b:setVisible(true)
a:_addLvupAnimation(b,"jingyanshengjiTX_down","jingyanshengjiTX_down_dongtai","jingyanshengjiTX_down_changtai",function()a:_nextExpProgress()end)
a:_addLvupAnimation(b,"jingyanshengjiTX_up","jingyanshengjiTX_up_dongtai","jingyanshengjiTX_up_changtai")
g.uiEffectUtil:playArmatureOnce("zhandoushengliTX_shengji","zhandoushengliTX_shengji",ccp(0,0),0,b)
g.uiEffectUtil:playArmatureOnce("zhandoushengliTX_shengji_jingyantiao","zhandoushengliTX_shengji_jingyantiao",ccp(0,0),0,a._progressLbl)
end
_B(_M,"_addLvupAnimation",7225)
function _nextExpProgress(a)
a._isPausePro=false
a._level=a._targetLv
a._levelLbl:setText(string.format("LV.%d",a._level))
a._bar:motionProgress(10/60,0,a._targetPer)
if a._endCb then
local b=a._endCb
a._endCb=nil
b()
end
end
function _clearTimer(a)
if a._schedulerId then g.timerManager:removeTimer(a._schedulerId)end
a._schedulerId=nil
end
function dispose(a)a:_clearTimer()a._bar:dispose()end
_B(_M,"createInstance",239) end)
_R("game/modules/copy/copyEnd/CopyAccountTitleCell",function(...) module(...,_SU"BaseUI",_PS)
function ctor(a)
a._layout=g.baseJsonUI:new("UI_cuplicate_JieSuanWordCell")
a._wordImg=a._layout:getUIByName("Image_word")
a:addChild(a._layout)
a._lb_halidom_add=Label:create()
a._lb_halidom_add:setFontSize(22)
a._lb_halidom_add:setColor(ccc3(0x52,0xf9,0x1e))
a._lb_halidom_add:setAnchorPoint(CCPoint(1,0.5))
a._lb_halidom_add:setTextHorizontalAlignment(1)
a._lb_halidom_add:setText(lang("translate_1785"))
a._wordImg:addChild(a._lb_halidom_add)
a._lb_halidom_add:setVisible(false)
a._lb_halidom_add:setPositionX(220)
end
function showAddLabel(a,b)a._lb_halidom_add:setVisible(b)end
function setData(a,b)
local c=g.resPathConst.PublicWordSource.."public_word_diaoluowupin.png"
if b==2 then
AudioEngine.playEffectByID(89)
c=g.resPathConst.PublicWordSource.."public_word_reward.png"
elseif b==3 then
c=g.resPathConst.PublicWordSource.."public_word_shousheng.png"
elseif b==4 then
c=g.resPathConst.PublicWordSource.."public_word_jiesuan_shanghai.png"
elseif b==5 then
c=g.resPathConst.PublicWordSource.."public_word_jiesuan_huode.png"
elseif b==6 then
c=g.resPathConst.PublicWordSource.."public_word_zhankuangchakan.png"
elseif b==7 then
c=g.resPathConst.PublicWordSource.."public_word_zhankuangpingjia.png"
elseif b==8 then
c=g.resPathConst.PublicWordSource.."public_word_zhandoujieguo.png"
elseif b==9 then
c=g.resPathConst.PublicWordSource.."public_word_benchangmvp.png"
elseif b==10 then
c=g.resPathConst.PublicWordSource.."public_word_huodewupin.png"
elseif b==11 then
c=g.resPathConst.PublicWordSource.."public_word_zhuijijiangli.png"
end
a._wordImg:loadTexture(c)
end
_B(_M,"createInstance",239) end)
_R("game/modules/copy/copyEnd/CopyEndButton",function(...) module(...,_SU"BaseUI",_PS)
Button=_RU"Button"
FormationProxy=_RM"formation.FormationProxy"
EnChatProxy=_RM"chat.EnChatProxy"
FightProxy=require("game.battle.fight.FightProxy"):ins()
FightReportCreater=require("game.battle.fight.FightReportCreater"):ins()
_B(_M,"createInstance",199,"ctor",223)
function setData(a,b,c,d)
a._dto=c
a._isSuccess=d or false
local e,f,h
if b==1 then
e=string.format("%sbutton/public_button_fasongzhanbao.png",g.resPathConst.PublicSource)
if c.battleBtCb then
f=function()
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
c.battleBtCb()
end
else
f=function()
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
EnChatProxy:ins():fightReportSend({fightReportId=c.fightReportId,battleBg=c.battle_bg,myInfo={name=c.myInfo.name},friendInfo={name=c.friendInfo.name}})
g.alertSuspend:showAlert(lang("shen_43"))
a._button:setTouchEnabled(false)
g.util:shader(a._button,1)
end
end
h=false
elseif b==2 then
e=string.format("%sbutton/public_button_duifangzhengrong.png",g.resPathConst.PublicSource)
f=function()
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
if c.isInterService then
FormationProxy:ins():sendGetOtherPositionInfoByMethod(c.formationMsgMethod,c.formationMsgData)
else
FormationProxy:ins():sendGetOtherPositionInfo(c.otherUid)
end
end
h=c.isRobot
elseif b==3 then
if FightProxy:getIsDialog()then
h=true
else
h=false
end
e=string.format("%sbutton/public_button_zhandoushuju.png",g.resPathConst.PublicSource)
f=function()
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
g.moduleManager.open(g.panelNameConst.statisticsPanel,{statisticalInfo=FightProxy:getStatisticalDataInfo(),userInfo=FightProxy:getUserInfo()})
end
elseif b==4 then
e=string.format("%sbutton/public_button_chongbo.png",g.resPathConst.PublicSource)
f=function()
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
a:_replayHandler()
end
h=c.isRobot
elseif b==5 then
e=string.format("%sbutton/public_button_chongbo.png",g.resPathConst.PublicSource)
f=function()
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
local b=GameUtil:zipData(FightProxy:getLoseData())
local c={}
c["fightReport"]=b
c["battle_bg"]=FightProxy._fightBaseData.bgPic
c["dto"]=a._dto
c["isSuccess"]=false
g.moduleManager.backScene()
g.battleManager:creatFight(g.fightConst.COPY_LOSE_REPORT,c)
end
h=c.isRobot
end
a._button=Button:new{title="",onClick=function()f()end,bgs={e}}
a:setSize(a._button:getContentSize())
a:addChild(a._button)
if h==true then
a._button:setTouchEnabled(false)
g.util:shader(a._button,1)
end
end
_B(_M,"_replayHandler",6370,"setSelected",2482,"dispose",224) end)
_R("game/modules/copy/copyEnd/CopyFailCell",function(...) module(...,_SU"BaseListViewCell",_PS)
proxy=_RM("copy.copyEnd.CopyFailProxy"):ins()
_B(_M,"ctor",1012)
function _initLayout(a)
a._img=ImageView:create()
a._img:setAnchorPoint(ccp(0,0))
a:addChild(a._img)
end
function setData(a,b,c)
super.setData(a,b,c)
a._info=g.databaseManager.copyDefeatLinkReader:getInfoById(b)
local d=string.format("%s%s%s",g.resPathConst.PublicSource,a._info.picture,g.fileTypeConst.PNG)
a._img:loadTexture(d)
a:setSize(a._img:getContentSize())
end
function setSelected(a,b)
super.setSelected(a,b)
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
proxy:linkById(a._info.linkId)
end
_B(_M,"dispose",224) end)
_R("game/modules/copy/copyEnd/CopyFailPanel",function()return function(...) module(...,_SU"BasePanel",_PS)
BaseCopyResultSprite=_RM"copy.copyEnd.BaseCopyResultSprite"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CopyFailCell=_RM"copy.copyEnd.CopyFailCell"
ArenaFailSprite=_RM"copy.copyEnd.fail.ArenaFailSprite"
UnifyWorldFailSprite=_RM"copy.copyEnd.fail.UnifyWorldFailSprite"
FirstRideFailSprite=_RM"copy.copyEnd.fail.FirstRideFailSprite"
ArenaCsFailSprite=_RM"copy.copyEnd.fail.ArenaCsFailSprite"
RobTreasureFailSprite=_RM"copy.copyEnd.fail.RobTreasureFailSprite"
FriendFailSprite=_RM"copy.copyEnd.fail.FriendFailSprite"
FightReportFailSprite=_RM"copy.copyEnd.fail.FightReportFailSprite"
LegionManFailSprite=_RM"copy.copyEnd.fail.LegionManFailSprite"
CrossBattleFailSprite=_RM"copy.copyEnd.fail.CrossBattleFailSprite"
CopyAccountDto=_RS"copy.CopyAccountDto"
DropItemCell=_RM"copy.common.DropItemCell_CopyEnd"
WorldTeamSuccessPanel=_RM"copy.copyEnd.success.WorldTeamSuccessPanel"
NationalWarSuccessPanel=_RM"copy.copyEnd.success.NationalWarSuccessPanel"
TeamBattleCSSuccessSprite=_RM"copy.copyEnd.success.TeamBattleCSSuccessSprite"
TopKingFailSprite=_RM"copy.copyEnd.fail.TopKingFailSprite"
DiscoverEliteFailSprite=_RM"copy.copyEnd.fail.DiscoverEliteFailSprite"
TwinsBattleFailSprite=_RM"copy.copyEnd.fail.TwinsBattleFailSprite"
ActSixYearFailSprite=_RM"copy.copyEnd.fail.ActSixYearFailSprite"
CSFreightRobFailSprite=_RM"copy.copyEnd.fail.CSFreightRobFailSprite"
CopyEndButton=_RM"copy.copyEnd.CopyEndButton"
proxy=_RM("copy.copyEnd.CopyFailProxy"):ins()
COPY_FAIL_1="copy/zhandoushibaiTX"
COPY_FAIL_2="copy/zhandoushibaiTX_fazhen"
COPY_FAIL_3="copy/zhandoushibaiTX_shuxian"
COPY_SUCCESS_WIN_ITEM="copy/diaoluowupinTX"
local FAIL_RES_LIST={COPY_FAIL_1,COPY_FAIL_2,COPY_FAIL_3,COPY_SUCCESS_WIN_ITEM}
local HIDE_END_BTN_KEYS={
"TYPE_WORLD_BOSS","TYPE_WORLD_TEAM","TYPE_NATIOINAL_WAR","TYPE_CLASSICS_WAR",
"TYPE_TEAM_BATTLE_CS","TYPE_AWAKE_COPY","TYPE_LEGION_CROSS_FREIGHT_ROB",
}
local DROP_FLOW_KEYS={
"TYPE_FRIEND","TYPE_ARENA","TYPE_TM_ARENA_COPY","TYPE_WORLD_TEAM",
"TYPE_NATIOINAL_WAR","TYPE_CLASSICS_WAR","TYPE_TEAM_BATTLE_CS","TYPE_FIGHT_REPORT",
"TYPE_ARENACS","TYPE_WORLD_CROSS_BATTLE","TYPE_TWINS_BATTLE","TYPE_LEGION_MAN",
"TYPE_UNIFY_WORLD","TYPE_SIXYEARBOSS_COPY_PVE",
}
local FAIL_SPRITE_KEYS={
TYPE_ARENA="ArenaFailSprite",
TYPE_UNIFY_WORLD="UnifyWorldFailSprite",
TYPE_FIRST_RIDE_COPY="FirstRideFailSprite",
TYPE_ARENACS="ArenaCsFailSprite",
TYPE_LEGION_MAN="LegionManFailSprite",
TYPE_WORLD_CROSS_BATTLE="CrossBattleFailSprite",
TYPE_FRIEND="FriendFailSprite",
TYPE_FIGHT_REPORT="FightReportFailSprite",
TYPE_WORLD_TEAM="WorldTeamSuccessPanel",
TYPE_NATIOINAL_WAR="NationalWarSuccessPanel",
TYPE_CLASSICS_WAR="WorldTeamSuccessPanel",
TYPE_TEAM_BATTLE_CS="TeamBattleCSSuccessSprite",
TYPE_TOP_KING="TopKingFailSprite",
TYPE_DISCOVER_ELITE="DiscoverEliteFailSprite",
TYPE_TWINS_BATTLE="TwinsBattleFailSprite",
TYPE_SIXYEARBOSS_COPY_PVE="ActSixYearFailSprite",
TYPE_LEGION_CROSS_FREIGHT_ROB="CSFreightRobFailSprite",
}
local function _matchesDtoKeyList(a,b,c)
for d,e in ipairs(c)do
local f=a[e]
if f~=nil and b==f then
return true
end
end
return false
end
function ctor(a,b,c)
g.assetManager:addSpriteFrameByName("UI_cuplicate")
super.ctor(a)
a._dto=c.dto
a.proxy:resetLinkCb(a._dto.failLinkedCb)
end
_B(_M,"showFinished",129)
function _initLayout(a)
BaseCopyResultSprite.applyBattleSpeedScale()
for b,c in ipairs(FAIL_RES_LIST)do
g.assetManager:loadRes(c)
end
a._panel=g.baseJsonUI:new("UI_cuplicate_Fail")
a:addWidget(a._panel)
local d=a._panel:getUIByName("ListView_link")
local e,f=d:getPositionX(),d:getPositionY()
if a._dto.type==a._dto.TYPE_TM_ARENA_COPY or a._dto.type==a._dto.TYPE_ARENA or a._dto.type==a._dto.TYPE_UNIFY_WORLD then
f=80
elseif a._dto.type==a._dto.TYPE_DISCOVER_ELITE then
f=150
end
d:setPosition(ccp(e,f))
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(d,a.CopyFailCell,103,42)
local h=a._panel:getUIByName("ListView_itemList")
if a._dto.drop and#a._dto.drop>0 then
a._listViewAdapter_item=ListViewWithBaseCellAdapter:new()
a._listViewAdapter_item:regUI(h,a.DropItemCell,80,15)
else
h:setVisible(false)
end
a._failSpritePanel=a._panel:getUIByName("Panel_cell")
a._blackBg=a._panel:getUIByName("Image_bgBlack")
a._blackBg:setVisible(false)
a._heroIconPanel=a._panel:getUIByName("Panel_hero")
a._heroIconPanel:removeAllChildrenWithCleanup(true)
a._heroIconPanel:setVisible(false)
a._titleImg=a._panel:getUIByName("Image_titleBg")
a._titleImg:setVisible(false)
a._titlePanel=a._panel:getUIByName("Panel_title")
a._failImg=a._panel:getUIByName("Image_wordFail")
a._failImg:setVisible(true)
a._desPanel=a._panel:getUIByName("Image_fenGe")
a._desPanel:setVisible(false)
a._listViewAdapter:resetData({})
if a:isShowEndButton()then
a._statisticalCell=a.CopyEndButton:new()
a:addWidget(a._statisticalCell)
a._statisticalCell:setTouchEnabled(true)
a._statisticalCell:setPosition(ccp(100,100))
a._statisticalCell:setData(3,a._dto)
end
if a:isShowReplayEndButton()then
a._replayCell=a.CopyEndButton:new()
a:addWidget(a._replayCell)
a._replayCell:setTouchEnabled(true)
a._replayCell:setPosition(ccp(200,100))
a._replayCell:setData(5,a._dto)
end
a:_startMotion()
if a._dto.type==a._dto.TYPE_NATIOINAL_WAR then
a:setOutSideClose(true,true)
end
end
function isShowEndButton(a)
if a._dto.isHideShowData==true then
return false
end
return not _matchesDtoKeyList(CopyAccountDto,a._dto.type,HIDE_END_BTN_KEYS)
end
function isShowReplayEndButton(a)
if a._dto.isHideReplay==true or a._dto.type==CopyAccountDto.TYPE_FIGHT_REPORT then
return false
end
return not _matchesDtoKeyList(CopyAccountDto,a._dto.type,HIDE_END_BTN_KEYS)
end
function _startMotion(a)
a:_blackBgMotion()
a:_heroIconMotion()
a:_titleMotion()
if a._dto.auto_close then
g.uiEffectUtil:delayDoCallback(a._panel,4*60,function()
a:_backHandler()
end)
end
end
_B(_M,"_blackBgMotion",1420)
function _heroIconMotion(a)
a._heroIconPanel:setVisible(true)
if a._dto.htid==nil then
a._dto.htid=g.mainData.userdata.utid
end
local b=CCArmature:create("zhandoushibaiTX")
local c=b:getAnimation()
local d=false
c:setMovementEventCallFunc(function(a,b)
if tonumber(b)==1 and not d then
c:play("zhandoushibaiTX_changtai",-1,-1,1)
d=true
end
end)
c:play("zhandoushibaiTX_dongtai",-1,-1,0)
b:setPosition(ccp(-50,95))
a._heroIconPanel:addNode(b)
local e=CCArray:create()
e:addObject(CCDelayTime:create(1/60))
e:addObject(CCCallFunc:create(function()AudioEngine.playEffectByID(93)end))
e:addObject(CCDelayTime:create(34/60))
e:addObject(CCCallFunc:create(function()a:_createHero()end))
a._heroIconPanel:runAction(CCSequence:create(e))
g.uiEffectUtil:playArmature("zhandoushibaiTX_fazhen","zhandoushibaiTX_fazhen",ccp(-50,120),35,a._heroIconPanel,-2)
end
function _createHero(a)
local b=BaseCopyResultSprite.createHeroActionSprite(a._dto.htid,a._dto.dressId,a._dto.htid)
a._heroIconPanel:addNode(b,-1)
a._npcSp=b
a._npcSp:playArmature("STAND")
end
function _titleMotion(a)
g.uiEffectUtil:playFadeInAndMoveTo(a._titleImg,41,49,0,-80)
a:_failTitleMotion()
local b=CCArray:create()
b:addObject(CCDelayTime:create(41/60))
b:addObject(CCCallFunc:create(function()AudioEngine.playEffectByID(94)end))
b:addObject(CCDelayTime:create(12/60))
b:addObject(CCCallFunc:create(function()a:_startSpriteMotion()end))
a:runAction(CCSequence:create(b))
end
function _failTitleMotion(a)
local b="zhandoushibaiTX_shuxian"
g.uiEffectUtil:playArmatureOnce(b,b,ccp(a._titlePanel:getSize().width*.5,0),41,a._titlePanel)
end
function _startSpriteMotion(a)
a._failSprite=a:_createFailSprite(a._dto.type)
if a._failSprite then
a._failSpritePanel:addChild(a._failSprite)
if _matchesDtoKeyList(a._dto,a._dto.type,DROP_FLOW_KEYS)then
a._panel:getUIByName("ListView_link"):setTouchEnabled(false)
a._failSprite:setMotionEndCb(a._dropsMotion,a)
elseif a._dto.type==a._dto.TYPE_TOP_KING then
a._failSprite:setMotionEndCb(a._nextSpriteMotion,a)
else
a._failSprite:setMotionEndCb(a._desMotion,a)
end
a._failSprite:setData(a._dto)
else
a:_desMotion()
end
end
local function _slidePanelIn(a,b,c,d)
a:setPositionX(b-155)
a:setPositionY(c)
a:setOpacity(0)
a:setVisible(true)
local e=CCArray:create()
if d and d>0 then
e:addObject(CCDelayTime:create(d/60))
end
e:addObject(CCSpawn:createWithTwoActions(CCFadeIn:create(8/60),CCMoveTo:create(8/60,ccp(b+20,c))))
e:addObject(CCMoveTo:create(2/60,ccp(b,c)))
a:runAction(CCSequence:create(e))
end
function _desMotion(a)
local b,c=a._desPanel:getPositionX(),a._desPanel:getPositionY()
if a._dto.type==a._dto.TYPE_TM_ARENA_COPY or a._dto.type==a._dto.TYPE_ARENA or a._dto.type==a._dto.TYPE_UNIFY_WORLD then
c=215
elseif a._dto.type==a._dto.TYPE_DISCOVER_ELITE then
c=280
elseif a._dto.type==a._dto.TYPE_LEGION_CROSS_FREIGHT_ROB then
a:_nextSpriteMotion()
return
end
_slidePanelIn(a._desPanel,b,c,0)
a:_linkListMotion()
end
function _linkListMotion(a)
local b=g.databaseManager.copyDefeatLinkReader:getAllIds()
a._listViewAdapter:resetData(a._dto.isHideLinkListMotion and{}or b)
local c=a._panel:getUIByName("ListView_link")
if#b<5 then
c:setTouchEnabled(false)
end
_slidePanelIn(c,c:getPositionX(),c:getPositionY(),5)
a:_nextSpriteMotion()
end
function _nextSpriteMotion(a)
local b=function()
g.util:performWithDelay(a,function()a:_showClickBlankMotion()end,10/60)
end
if a._dto.type==a._dto.TYPE_TOP_KING then
a._failSpritePanel:setZOrder(4)
a._failSprite:setMotionEndCb(b,nil)
a._failSprite:playRefightMotion()
else
b()
end
end
function _dropsMotion(a)BaseCopyResultSprite.playDropItemsSequence(a,false)end
function _dropsMotionEnd(a)a:_showClickBlankMotion()end
_B(_M,"_showClickBlankMotion",3806,"_doCb",1266,"clickOutSideHandler",120)
function _backHandler(a)
g.guideManager:nextStep(a._guideDto)
if a._dto.backCb then
a:_doCb(a._dto.backCb,a._dto.backCbInstance)
else
g.moduleManager.backScene()
end
end
function getName(a)return g.panelNameConst.copyFailPanel end
function _createFailSprite(a,b)
for c,d in pairs(FAIL_SPRITE_KEYS)do
local e=CopyAccountDto[c]
if e~=nil and b==e then
local f=a[d]
return f and f:new()or nil
end
end
return nil
end
function dispose(a)
g.mainData.actTimeLimitGiftData.battle_failed=true
g.assetManager:removeSpriteFrameByName("UI_cuplicate")
for b,c in ipairs(FAIL_RES_LIST)do
g.assetManager:removeRes(c)
end
g.guideManager:unregister(a)
super.dispose(a)
end
function getGuideName(a)return"CopyFailPanel"end
_B(_M,"guideProcess",556,"guideClear",108) end end,true)
_R("game/modules/copy/copyEnd/CopyFailProxy",function(...) module(...,seeall("lib.Class"),_PS)
function linkById(a,b)
g.moduleManager.backScene()
if a._linkCb then
local c=a._linkCb
a._linkCb=nil
c()
end
g.linkTargetManager:linkById(b)
end
function resetLinkCb(a,b)a._linkCb=b end
_ins=nil
_B(_M,"ins",951) end)
_R("game/modules/copy/copyEnd/CopySuccessPanel",function()return function(...) module(...,_SU"BasePanel",_PS)
BaseCopyResultSprite=_RM"copy.copyEnd.BaseCopyResultSprite"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
DropItemCell=_RM"copy.common.DropItemCell_CopyEnd"
HeroHeadCell=_RM"copy.common.HeroHeadCell"
CopyConsts=_RM"copy.CopyConsts"
NormalFightSuccessSprite=_RM"copy.copyEnd.success.NormalFightSuccessSprite"
ArenaSuccessSprite=_RM"copy.copyEnd.success.ArenaSuccessSprite"
ArenaCsSuccessSprite=_RM"copy.copyEnd.success.ArenaCsSuccessSprite"
MineSuccessSprite=_RM"copy.copyEnd.success.MineSuccessSprite"
MineCsSuccessSprite=_RM"copy.copyEnd.success.MineCsSuccessSprite"
RobTreasureSuccessSprite=_RM"copy.copyEnd.success.RobTreasureSuccessSprite"
DailyCopySuccessSprite=_RM"copy.copyEnd.success.DailyCopySuccessSprite"
TowerSuccessPanel=_RM"copy.copyEnd.success.TowerSuccessPanel"
WorldBossSuccessSprite=_RM"copy.copyEnd.success.WorldBossSuccessSprite"
RebelSuccessSprite=_RM"copy.copyEnd.success.RebelSuccessSprite"
GuildFightSuccessSprite=_RM"copy.copyEnd.success.GuildFightSuccessSprite"
FriendSuccessSprite=_RM"copy.copyEnd.success.FriendSuccessSprite"
TowerEliteSuccessSprite=_RM"copy.copyEnd.success.TowerEliteSuccessSprite"
FightReportSuccessSprite=_RM"copy.copyEnd.success.FightReportSuccessSprite"
FirstRideSuccessSprite=_RM"copy.copyEnd.success.FirstRideSuccessSprite"
LegionManSuccessSprite=_RM"copy.copyEnd.success.LegionManSuccessSprite"
PassCitySuccessPanel=_RM"copy.copyEnd.success.PassCitySuccessPanel"
WorldTeamSuccessPanel=_RM"copy.copyEnd.success.WorldTeamSuccessPanel"
NationalWarSuccessPanel=_RM"copy.copyEnd.success.NationalWarSuccessPanel"
TeamBattleCSSuccessSprite=_RM"copy.copyEnd.success.TeamBattleCSSuccessSprite"
CrossBattleSuccessSprite=_RM"copy.copyEnd.success.CrossBattleSuccessSprite"
AwakeCopySuccessSprite=_RM"copy.copyEnd.success.AwakeCopySuccessSprite"
TopKingSuccessSprite=_RM"copy.copyEnd.success.TopKingSuccessSprite"
GodAnimalTowerSuccessSprite=_RM"copy.copyEnd.success.GodAnimalTowerSuccessSprite"
KingRoadFightSuccessSprite=_RM"copy.copyEnd.success.KingRoadFightSuccessSprite"
RobGrainSuccessSprite=_RM"copy.copyEnd.success.RobGrainSuccessSprite"
LegionCrossBattleReportSuccessSprite=_RM"copy.copyEnd.success.LegionCrossBattleReportSuccessSprite"
BrochureSuccessSprite=_RM"copy.copyEnd.success.BrochureSuccessSprite"
HuntDeerSuccessSprite=_RM"copy.copyEnd.success.HuntDeerSuccessSprite"
SoulGeneralSuccessSprite=_RM"copy.copyEnd.success.SoulGeneralSuccessSprite"
BabelTowerSuccessSprite=_RM"copy.copyEnd.success.BabelTowerSuccessSprite"
BabelTowerSuccessPVE=_RM"copy.copyEnd.success.BabelTowerSuccessPVE"
DiscoverEliteSuccessSprite=_RM"copy.copyEnd.success.DiscoverEliteSuccessSprite"
TwinsBattleSuccessSprite=_RM"copy.copyEnd.success.TwinsBattleSuccessSprite"
ChickenCitySuccessSprite=_RM"copy.copyEnd.success.ChickenCitySuccessSprite"
RoyalCitySuccessSprite=_RM"copy.copyEnd.success.RoyalCitySuccessSprite"
DevilCopyPVESuccessSprite=_RM"copy.copyEnd.success.DevilCopyPVESuccessSprite"
DevilCopyPVPSuccessSprite=_RM"copy.copyEnd.success.DevilCopyPVPSuccessSprite"
SoaringCopyPVESuccessSprite=_RM"copy.copyEnd.success.SoaringCopyPVESuccessSprite"
SoaringCopyPVPSuccessSprite=_RM"copy.copyEnd.success.SoaringCopyPVPSuccessSprite"
SixYearBossPVESuccessSprite=_RM"copy.copyEnd.success.SixYearBossCopyPVESuccessSprite"
CSFreightRobPersonalSuccessSprite=_RM"copy.copyEnd.success.CSFreightRobPersonalSuccessSprite"
UnifyWorldSuccessSprite=_RM"copy.copyEnd.success.UnifyWorldSuccessSprite"
ClanBattleBossSuccessSprite=_RM"copy.copyEnd.success.ClanBattleBossSuccessSprite"
CopyAccountDto=_RS"copy.CopyAccountDto"
CopyEndButton=_RM"copy.copyEnd.CopyEndButton"
_panel=nil
_listViewAdapter_hero=nil
_listViewAdapter_item=nil
COPY_SUCCESS_WIN_TITLE="copy/zhandoushengliTX_hengfu_guang"
COPY_SUCCESS_WIN_STAR="copy/zhandoushengliTX_xingluo"
COPY_SUCCESS_WIN_HERO="copy/zhandoushengliTX"
COPY_SUCCESS_WIN_HERO_BACK="copy/zhandoushengliTX_fazhen"
COPY_SUCCESS_WIN_HERO_STAR="copy/zhandoushengliTX_hengfu_star"
COPY_SUCCESS_WIN_LVUP_STAR="copy/zhandoushengliTX_shengji"
COPY_SUCCESS_WIN_LVUP_EXP="copy/zhandoushengliTX_shengji_jingyantiao"
COPY_SUCCESS_WIN_LVUP_EXP_UP="copy/jingyanshengjiTX_up"
COPY_SUCCESS_WIN_LVUP_EXP_DOWN="copy/jingyanshengjiTX_down"
COPY_SUCCESS_WIN_ITEM="copy/diaoluowupinTX"
local SUCCESS_RES_LIST={
COPY_SUCCESS_WIN_TITLE,COPY_SUCCESS_WIN_STAR,COPY_SUCCESS_WIN_HERO,
COPY_SUCCESS_WIN_HERO_BACK,COPY_SUCCESS_WIN_HERO_STAR,COPY_SUCCESS_WIN_LVUP_STAR,
COPY_SUCCESS_WIN_LVUP_EXP,COPY_SUCCESS_WIN_LVUP_EXP_DOWN,COPY_SUCCESS_WIN_LVUP_EXP_UP,
COPY_SUCCESS_WIN_ITEM,
}
local HIDE_END_BTN_KEYS={
"TYPE_WORLD_BOSS","TYPE_WORLD_TEAM","TYPE_NATIOINAL_WAR","TYPE_CLASSICS_WAR",
"TYPE_TEAM_BATTLE_CS","TYPE_AWAKE_COPY","TYPE_LEGION_CROSS_FREIGHT_ROB","TYPE_CLAN_BATTLE_BOSS",
}
local SUCCESS_SPRITE_KEYS={
TYPE_COPY="NormalFightSuccessSprite",
TYPE_COPY_ELITE="NormalFightSuccessSprite",
TYPE_ARENA="ArenaSuccessSprite",
TYPE_UNIFY_WORLD="UnifyWorldSuccessSprite",
TYPE_ROBTREASURE="RobTreasureSuccessSprite",
TYPE_MINE="MineSuccessSprite",
TYPE_MINE_CS="MineCsSuccessSprite",
TYPE_DAILY_COPY="DailyCopySuccessSprite",
TYPE_WORLD_BOSS="WorldBossSuccessSprite",
TYPE_COPY_REBEL="RebelSuccessSprite",
TYPE_GUILD_FIGHT="GuildFightSuccessSprite",
TYPE_TOWER="TowerSuccessPanel",
TYPE_TOWER_ELITE="TowerEliteSuccessSprite",
TYPE_FRIEND="FriendSuccessSprite",
TYPE_FIGHT_REPORT="FightReportSuccessSprite",
TYPE_FIRST_RIDE_COPY="FirstRideSuccessSprite",
TYPE_TM_ARENA_COPY="TmArenaSuccessSprite",
TYPE_TM_FRIEND="TmFriendSuccessSprite",
TYPE_ARENACS="ArenaCsSuccessSprite",
TYPE_LEGION_MAN="LegionManSuccessSprite",
TYPE_PASS_CITY="PassCitySuccessPanel",
TYPE_WORLD_TEAM="WorldTeamSuccessPanel",
TYPE_NATIOINAL_WAR="NationalWarSuccessPanel",
TYPE_CLASSICS_WAR="WorldTeamSuccessPanel",
TYPE_TEAM_BATTLE_CS="TeamBattleCSSuccessSprite",
TYPE_WORLD_CROSS_BATTLE="CrossBattleSuccessSprite",
TYPE_AWAKE_COPY="AwakeCopySuccessSprite",
TYPE_TOP_KING="TopKingSuccessSprite",
TYPE_GOD_ANIMAL_TOWER="GodAnimalTowerSuccessSprite",
TYPE_KING_ROAD="KingRoadFightSuccessSprite",
TYPE_ROB_GRAIN="RobGrainSuccessSprite",
TYPE_LEGION_CROSS_REPORT="LegionCrossBattleReportSuccessSprite",
TYPE_BROCHURE_COPY="BrochureSuccessSprite",
TYPE_HUNT_DEER="HuntDeerSuccessSprite",
TYPE_SOUL_GENERAL="SoulGeneralSuccessSprite",
TYPE_BABEL_TOWER_PVP="BabelTowerSuccessSprite",
TYPE_BABEL_TOWER_PVE="BabelTowerSuccessPVE",
TYPE_DISCOVER_ELITE="DiscoverEliteSuccessSprite",
TYPE_TWINS_BATTLE="TwinsBattleSuccessSprite",
TYPE_CHICKENCITY_BATTLE="ChickenCitySuccessSprite",
TYPE_ROYALCITY="RoyalCitySuccessSprite",
TYPE_DEVILD_COPY_PVE="DevilCopyPVESuccessSprite",
TYPE_DEVILD_COPY_PVP="DevilCopyPVPSuccessSprite",
TYPE_SOARING_COPY_PVE="SoaringCopyPVESuccessSprite",
TYPE_SOARING_COPY_PVP="SoaringCopyPVPSuccessSprite",
TYPE_SIXYEARBOSS_COPY_PVE="SixYearBossPVESuccessSprite",
TYPE_LEGION_CROSS_FREIGHT_ROB="CSFreightRobPersonalSuccessSprite",
TYPE_CLAN_BATTLE_BOSS="ClanBattleBossSuccessSprite",
}
function ctor(a,b,c)
g.assetManager:addSpriteFrameByName("UI_cuplicate")
super.ctor(a)
a._dto=c.dto
end
_B(_M,"showFinished",129)
function _initLayout(a)
BaseCopyResultSprite.applyBattleSpeedScale()
for b,c in ipairs(SUCCESS_RES_LIST)do
g.assetManager:loadRes(c)
end
a._panel=g.baseJsonUI:new("UI_cuplicate_JieSuan")
a:addWidget(a._panel)
a._successSpritePanel=a._panel:getUIByName("Panel_cell")
a._list=a._panel:getUIByName("ListView_itemList")
local d=a._list:getPositionY()
local e=a._dto.type
if e==a._dto.TYPE_DAILY_COPY then
d=d+80
elseif e==a._dto.TYPE_TOWER_ELITE or e==a._dto.TYPE_TOWER or e==a._dto.TYPE_SOUL_GENERAL then
d=d+60
if not a._dto.resource or#a._dto.resource==0 then
d=d+100
end
elseif e==a._dto.TYPE_COPY_ELITE or e==a._dto.TYPE_PASS_CITY then
d=d+40
elseif e==a._dto.TYPE_AWAKE_COPY then
d=d+90
elseif e==a._dto.TYPE_BABEL_TOWER_PVE then
d=d+110
elseif e==a._dto.TYPE_DISCOVER_ELITE then
d=d+220
end
a._list:setPositionY(d)
a._listViewAdapter_item=ListViewWithBaseCellAdapter:new()
a._listViewAdapter_item:regUI(a._list,a.DropItemCell,80,15)
a._blackBg=a._panel:getUIByName("Image_bgBlack")
a._heroIconPanel=a._panel:getUIByName("Panel_hero")
a._heroIconPanel:removeAllChildrenWithCleanup(true)
a._titlePanel=a._panel:getUIByName("Panel_title")
a._titleMask=a._panel:getUIByName("ScrollView_titleMask")
a._titleImg=a._panel:getUIByName("Image_titleBg")
a._winImg=a._panel:getUIByName("Image_wordWin")
a._starBg=a._panel:getUIByName("Image_star_bg")
for f=1,3 do
local h=a._panel:getUIByName("Panel_star"..f)
h:removeAllChildrenWithCleanup(true)
a["_starPanel"..f]=h
end
if a:isShowEndButton()then
a._statisticalCell=a.CopyEndButton:new()
a:addWidget(a._statisticalCell)
a._statisticalCell:setTouchEnabled(true)
a._statisticalCell:setPosition(ccp(100,100))
a._statisticalCell:setData(3,a._dto)
end
if a._initEndNextButton then a:_initEndNextButton()end
a._listViewAdapter_item:resetData({})
a._itemIndex=0
a._starIndex=0
if e==a._dto.TYPE_COPY_REBEL or e==a._dto.TYPE_GUILD_FIGHT or e==a._dto.TYPE_LEGION_CROSS_REPORT then
a._winImg:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_zhandoujieshu"))
elseif e==a._dto.TYPE_WORLD_BOSS then
local i=a._dto.isLastShot and"public_word_ko"or"public_word_zhandoujieshu"
a._winImg:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,i))
end
if not a._dto.drop or#a._dto.drop<6 then
a._list:setTouchEnabled(false)
end
a:_clearSuccessSprite()
a:_startMotion()
if e==a._dto.TYPE_LEGION_CROSS_REPORT then
a._heroIconPanel:setVisible(false)
end
if e==a._dto.TYPE_NATIOINAL_WAR then
a:setOutSideClose(true,true)
end
end
function isShowEndButton(a)
if a._dto.isHideShowData==true then
return false
end
for b,c in ipairs(HIDE_END_BTN_KEYS)do
local d=CopyAccountDto[c]
if d~=nil and a._dto.type==d then
return false
end
end
return true
end
_B(_M,"_clearSuccessSprite",3825)
function _startMotion(a)
a:_blackBgMotion()
a:_heroIconMotion()
a:_titleMotion()
a:_initStarBg()
if a._dto.auto_close then
local b=a._dto.delay_close_time or 4
g.uiEffectUtil:delayDoCallback(a._panel,b*60,function()
a:_backHandler()
end)
end
end
_B(_M,"_blackBgMotion",1420)
function _heroIconMotion(a)
a._heroIconPanel:setVisible(true)
if a._dto.htid==nil and not a._dto.htids then
a._dto.htid=g.mainData.userdata.utid
end
local b=CCArmature:create("zhandoushengliTX")
local c=b:getAnimation()
local d=false
c:setMovementEventCallFunc(function(a,b)
if tonumber(b)==1 and not d then
c:play("zhandoushengliTX_changtai",-1,-1,1)
d=true
end
end)
c:play("zhandoushengliTX_dongtai",-1,-1,0)
b:setPosition(ccp(-50,120))
a._heroIconPanel:addNode(b)
local e=CCArray:create()
e:addObject(CCDelayTime:create(1/60))
e:addObject(CCCallFunc:create(function()AudioEngine.playEffectByID(87)end))
e:addObject(CCDelayTime:create(34/60))
e:addObject(CCCallFunc:create(function()a:_createHero()end))
a._heroIconPanel:runAction(CCSequence:create(e))
g.uiEffectUtil:playArmature("zhandoushengliTX_fazhen","zhandoushengliTX_fazhen",ccp(-50,120),35,a._heroIconPanel,-2)
g.uiEffectUtil:playArmatureOnce("zhandoushengliTX_hengfu_star","zhandoushengliTX_hengfu_star",ccp(-50,120),46,a._heroIconPanel)
end
function _createHero(a)
local function b(b,c)
local d=BaseCopyResultSprite.createHeroActionSprite(b,c,a._dto.htid)
d:setPositionY(5)
a:_replayVictory(d)
return d
end
a._npcSpArr={}
if a._dto.htids then
for c,d in ipairs(a._dto.htids)do
local e=b(d)
a._npcSpArr[c]=e
if c==2 then
e:setDirection(-1)
e:setPositionX(-160)
elseif c==3 then
e:setPositionX(60)
end
a._heroIconPanel:addNode(e,-c)
end
else
local f=b(a._dto.htid,a._dto.dressId)
a._npcSpArr[1]=f
a._heroIconPanel:addNode(f,-1)
end
end
_B(_M,"_replayVictory",3617,"_titleMotion",2812)
function _winTitleMotion(a)
local b="zhandoushengliTX_hengfu_guang"
local c=CCArray:create()
c:addObject(CCDelayTime:create(48/60))
c:addObject(CCCallFunc:create(function()AudioEngine.playEffectByID(88)end))
a:runAction(CCSequence:create(c))
g.uiEffectUtil:playArmature(b,b,ccp(a._titleMask:getSize().width*.5,0),48,a._titleMask)
end
function _initStarBg(a)
a._starBg:setVisible(false)
local b=CCArray:create()
b:addObject(CCDelayTime:create(49/60))
b:addObject(CCCallFunc:create(function()
if a._dto.type~=CopyAccountDto.TYPE_COPY and a._dto.type~=CopyAccountDto.TYPE_BROCHURE_COPY then
a:_startSpriteMotion()
else
a._starBg:setVisible(true)
end
end))
b:addObject(CCDelayTime:create(12/60))
b:addObject(CCCallFunc:create(function()
if a._dto.type==CopyAccountDto.TYPE_COPY or a._dto.type==CopyAccountDto.TYPE_BROCHURE_COPY or a._dto.type==CopyAccountDto.TYPE_KING_ROAD then
a:_starMotion()
end
end))
a._starBg:runAction(CCSequence:create(b))
end
function _starMotion(a)
if a._dto.type~=CopyAccountDto.TYPE_COPY and a._dto.type~=CopyAccountDto.TYPE_KING_ROAD and a._dto.type~=CopyAccountDto.TYPE_BROCHURE_COPY then
a:_startSpriteMotion()
return
end
a._starIndex=(a._starIndex or 0)+1
local b=3
if a._starIndex>b then
a:_startSpriteMotion()
return
end
if a._starIndex>a._dto.starNum then
local c=CCArray:create()
c:addObject(CCDelayTime:create((b-a._starIndex+1)*12/60))
c:addObject(CCCallFunc:create(function()a:_starMotion()end))
a:runAction(CCSequence:create(c))
a._starIndex=b
return
end
local d=a[string.format("_starPanel%d",a._starIndex)]
local e=ImageView:create()
e:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_zhandouxing"))
d:addChild(e)
local f=73/81
e:setScale(5*f)
e:setOpacity(0)
local h=CCArray:create()
h:addObject(CCSpawn:createWithTwoActions(CCFadeIn:create(5/60),CCScaleTo:create(5/60,0.88*f)))
h:addObject(CCCallFunc:create(function()
AudioEngine.playEffectByID(17)
a:_shakeScreen()
g.uiEffectUtil:playArmatureOnce("zhandoushengliTX_xingluo","zhandoushengliTX_xingluo",ccp(0,0),0,d)
local b=CCArray:create()
b:addObject(CCDelayTime:create(10/60))
b:addObject(CCCallFunc:create(function()a:_starMotion()end))
d:runAction(CCSequence:create(b))
end))
h:addObject(CCScaleTo:create(2/60,1*f))
e:runAction(CCSequence:create(h))
end
function _shakeScreen(a)g.motionManager:shakeScreen(a._panel,5,1,2/60,0.5,nil)end
function _startSpriteMotion(a)
a._successSprite=a:_createSuccessSprite(a._dto.type)
a._successSpritePanel:addChild(a._successSprite)
a._successSprite:setMotionEndCb(a._dropsMotion,a)
a._successSprite:setData(a._dto)
end
function _dropsMotion(a)BaseCopyResultSprite.playDropItemsSequence(a,true)end
function _dropsMotionEnd(a)
if a._dto.type==a._dto.TYPE_COPY or a._dto.type==a._dto.TYPE_COPY_ELITE then
a._successSprite:setMotionEndCb(a._showClickBlankMotion,a)
a._successSprite:playExpProgressMotion(a._dto.exp)
elseif a._dto.type==a._dto.TYPE_AWAKE_COPY then
a._successSprite:setMotionEndCb(a._showClickBlankMotion,a)
a._successSprite:playTipsMotion()
else
a:_showClickBlankMotion()
end
end
_B(_M,"_showClickBlankMotion",3806)
function _replayHandler(a)
local b=a._dto
local c={fightReport=b.fightReport,battle_bg=b.battle_bg,dto=b,isSuccess=true}
g.moduleManager.backScene()
g.battleManager:creatFight(g.fightConst.COPY_REPORT,c)
end
_B(_M,"clickOutSideHandler",120,"_doCb",1266)
function _backHandler(a)
Logger.showTrace("关闭")
g.guideManager:nextStep(a._guideDto)
if a._dto.backCb then
a:_doCb(a._dto.backCb,a._dto.backCbInstance)
else
g.moduleManager.backScene()
end
end
function getName(a)return g.panelNameConst.copySuccessPanel end
function dispose(a)
g.assetManager:removeSpriteFrameByName("UI_cuplicate")
g.guideManager:unregister(a)
for b,c in ipairs(SUCCESS_RES_LIST)do
g.assetManager:removeRes(c)
end
if a._npcSpArr then
for d,e in ipairs(a._npcSpArr)do
e:dispose()
end
a._npcSpArr=nil
end
a:_clearSuccessSprite()
if a._listViewAdapter_item then
a._listViewAdapter_item:dispose()
a._listViewAdapter_item=nil
end
if a._listViewAdapter_hero then
a._listViewAdapter_hero:dispose()
a._listViewAdapter_hero=nil
end
end
function _createSuccessSprite(a,b)
local c=nil
for d,e in pairs(SUCCESS_SPRITE_KEYS)do
local f=CopyAccountDto[d]
if f~=nil and b==f then
c=a[e]
break
end
end
if not c then
Logger.showFatal("CopySuccessPanel:_createSuccessSprite没有实现的类型："..b)
end
return c:new()
end
function getGuideName(a)return"CopySuccessPanel"end
_B(_M,"guideProcess",556,"guideClear",108) end end,true)
_R("game/modules/copy/copyEnd/FriendCommonCell",function(...) module(...,_SU"BaseUI",_PS)
function ctor(a)
a._layout=g.baseJsonUI:new("UI_cuplicate_FriendFight")
a:addChild(a._layout)
a._nameLbl1=a._layout:getUIByName("Label_suessName")
a._nameLbl2=a._layout:getUIByName("Label_failName")
a._panel1=a._layout:getUIByName("Panel_fightingPower1")
a._panel2=a._layout:getUIByName("Panel_fightingPower2")
g.util.addLabelStroke(a._nameLbl1,ccc3(0,0,0))
g.util.addLabelStroke(a._nameLbl2,ccc3(0,0,0))
end
function setData(a,b)
a._dto=b
a._nameLbl1:setText(a._dto.myInfo.name)
a._nameLbl2:setText(a._dto.friendInfo.name)
local c=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a._panel1:addChild(c)
local d=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a._panel2:addChild(d)
c:setText(tonumber(a._dto.myInfo.fc))
d:setText(tonumber(a._dto.friendInfo.fc))
local e=c:getWidth()
local f=a._panel1:getSize().width
if e>=f then
local h=e-f
local i=a._panel1:getPositionX()
a._panel1:setPositionX(i-h)
local j=a._layout:getUIByName("Image_zhan1")
j:setPositionX(j:getPositionX()-h)
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/copy/copyEnd/NationalWarBattleRankCell",function(...) module(...,_SU"BaseUI",_PS)
function ctor(a)
a._layout=g.baseJsonUI:new("UI_cuplicate_nationalrank_cell")
a:addChild(a._layout)
a._btn_skill=a._layout:getUIByName("Button_skill")
a._btn_damage=a._layout:getUIByName("Button_damage")
a._layout:addEvent(a:createTabEvent())
a._layout:addTouchBeginSoundMap(a:createTabSound())
end
function skill(a)
NationalWarBattleReportProxy=require("game.modules.nationalWar.fight.NationalWarBattleReportProxy")
NationalWarProxy=require("game.modules.nationalWar.NationalWarProxy"):ins()
local b=NationalWarBattleReportProxy:ins():getRecordId()
NationalWarProxy:csGetKillRankByRecordId(function(a)
g.moduleManager.open(g.panelNameConst.nationalWarBattleKillRankPanel,a)
end,b)
end
function damage(a)
NationalWarBattleReportProxy=require("game.modules.nationalWar.fight.NationalWarBattleReportProxy")
NationalWarProxy=require("game.modules.nationalWar.NationalWarProxy"):ins()
local b=NationalWarBattleReportProxy:ins():getRecordId()
NationalWarProxy:csGetDamageRankByRecordId(function(a)
g.moduleManager.open(g.panelNameConst.nationalWarBattleHurtRankPanel,a)
end,b)
end
function createTabEvent(a)
local b={}
b["Button_skill"]=function()a:skill()end
b["Button_damage"]=function()a:damage()end
return b
end
function createTabSound(a)
local b={}
b["Button_skill"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_damage"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"createInstance",239) end)
_R("game/modules/copy/copyEnd/UnifyWorldAccountCell",function(...) module(...,_SU"BaseUI",_PS)
function ctor(a)
a._layout=g.baseJsonUI:new("UI_Unifyworld_JieSuanCell")
a:addChild(a._layout)
a._iconPanel=a._layout:getUIByName("Panel_icon")
a._numLbl=a._layout:getUIByName("Label_num")
a._numAddLbl=a._layout:getUIByName("Label_add_des")
a._expImg=a._layout:getUIByName("Image_exp")
end
function setData(a,b,c)
a._iconPanel:removeAllChildrenWithCleanup(true)
a._numLbl:setText(b)
a._numAddLbl:setText(string.format(lang("translate_3034"),c))
end
_B(_M,"createInstance",239) end)
_R("game/modules/copy/copyEnd/UnifyWorldFriendCell",function(...) module(...,_SU"BaseUI",_PS)
function ctor(a)
a._layout=g.baseJsonUI:new("UI_Unifyworld_fightend")
a:addChild(a._layout)
a._image_left=a._layout:getUIByName("Image_left")
a._image_right=a._layout:getUIByName("Image_right")
a._nameLbl1=a._layout:getUIByName("Label_suessName")
a._nameLbl2=a._layout:getUIByName("Label_failName")
a._panel1=a._layout:getUIByName("Panel_fightingPower1")
a._panel2=a._layout:getUIByName("Panel_fightingPower2")
g.util.addLabelStroke(a._nameLbl1,ccc3(0,0,0))
g.util.addLabelStroke(a._nameLbl2,ccc3(0,0,0))
end
function setData(a,b)
a._dto=b
a._nameLbl1:setText(a._dto.myInfo.name)
a._nameLbl2:setText(a._dto.friendInfo.name)
local c=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a._panel1:addChild(c)
local d=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a._panel2:addChild(d)
c:setText(tonumber(a._dto.myInfo.fc))
d:setText(tonumber(a._dto.friendInfo.fc))
local e=g.mainData.unifyWorldData:getDbConfigData().national_id
local f=e[a._dto.myInfo.country_id][3]
a._image_left:loadTexture(string.format(g.resPathConst.UiSource.."unifyworld/unifyworld_icon_%s_flag.png",f))
a._image_right:setVisible(false)
if a._dto.friendInfo.country_id then
a._image_right:setVisible(true)
local h=e[a._dto.friendInfo.country_id][3]
a._image_right:loadTexture(string.format(g.resPathConst.UiSource.."unifyworld/unifyworld_icon_%s_flag.png",h))
end
local i=c:getWidth()
local j=a._panel1:getSize().width
if i>=j then
local k=i-j
local l=a._panel1:getPositionX()
a._panel1:setPositionX(l-k)
local m=a._layout:getUIByName("Image_zhan1")
m:setPositionX(m:getPositionX()-k)
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/copy/copyEnd/WorldTeamRewardCell",function(...) module(...,_SU"BaseUI",_PS)
function ctor(a)
a._layout=g.baseJsonUI:new("UI_cuplicate_JieSuanTeamCell")
a:addChild(a._layout)
a._iconPanel=a._layout:getUIByName("Panel_icon")
a._numLbl=a._layout:getUIByName("Label_num")
a._nameLbl=a._layout:getUIByName("Label_name")
a._addNumLbl=a._layout:getUIByName("Label_num_add")
a._desLbl=a._layout:getUIByName("Label_des")
end
function setData(a,b)
a._nameLbl:setText(b.title)
a._numLbl:setText(b.rewardNum)
a._addNumLbl:setText(b.addNum)
a._desLbl:setText(b.tips)
a._iconPanel:setVisible(false)
if b.rewardType then
a._iconPanel:setVisible(true)
local c=g.priceIconFactory:createIconById(b.rewardType,b.rewardId or 0,b.rewardNum,g.priceTypeConst.TYPE_6,false)
c:setBgVisible(false)
a._iconPanel:addChild(c)
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/copy/copyEnd/fail/ActSixYearFailSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
DropItemCell=_RM"copy.common.DropItemCell_CopyEnd"
_entryMode="friend"
_rewardTitleY=222
_rewardTitleDropShiftY=50
_afterRewardTitleMode="dropTitle"
_rewardY=177
_rewardDropShiftY=50
_B(_M,"_friendCellMotion",807)
function _populateRewards(a,b)
if a._dto.reward then
for c,d in pairs(a._dto.reward)do
local e=a.DropItemCell:new()
e:setData(d)
e:setPositionX(150*(c-1))
e:setPositionY(-50)
b:addChild(e)
end
end
end end)
_R("game/modules/copy/copyEnd/fail/ArenaCsFailSprite",function(...) module(...,_SM"copy.copyEnd.success.ArenaCsSuccessSprite",_PS)
_replayIsSuccess=false end)
_R("game/modules/copy/copyEnd/fail/ArenaFailSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_entryMode="friend"
_friendPosX=330
_friendPosY=320
_friendDropShiftY=20
_afterFriendMode="reward"
_rewardTitleY=222
_rewardTitleDropShiftY=50
_afterRewardTitleMode="dropTitle"
_rewardY=177
_rewardDropShiftY=50
_currencySpecs={
{"copper","COPPER","_copperCell",true},
{"arena_coin","ARENA_COIN","_arenaCoinCell",true},
} end)
_R("game/modules/copy/copyEnd/fail/CSFreightRobFailSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
CopyAccountCell=_RM"copy.copyEnd.CopyAccountCell4"
LegionCrossFreightProxy=_RM("legionCrossFreight.LegionCrossFreightProxy"):ins()
TeamRobReportProxy=_RM("legionCrossFreight.rob.TeamRobReportProxy"):ins()
_friendPosX=330
_friendPosY=280
_afterFriendMode="end"
function setData(a,b)
a._dto=b
if a._dto.needReplay then
a:_replayTitleCellMotion()
a:_replayButtonMotion()
if not a._dto.isMulti then
a:_friendCellMotion()
end
end
a:_allMotionEnd()
end
_B(_M,"_replayTitleCellMotion",1076)
function _replayButtonMotion(a)
a._replayDataCell=a.CopyEndButton:new()
a._replayDataCell:setData(4,a._dto,true)
a:addChild(a._replayDataCell)
a._replayDataCell._replayHandler=a.replayHandler
a:_slideNode(a._replayDataCell,480,167,nil,{delay=5})
end
function replayHandler(a)
if not a._dto.isMulti then
local b={
["battle_record"]=a._dto.fightReport,
["brid"]=a._dto.fightReportId,
["drop_reward"]=a._dto.resource,
}
local c=a._dto.startData
local d=a._dto.needReplay
if a._dto.backCb then a._dto.backCb()end
a.LegionCrossFreightProxy:personalRobRequestCallback(b,nil,c,true,d)
else
local e=a.TeamRobReportProxy:getReplayData()
local f=a.TeamRobReportProxy:getFightEndData().needReplay
if a._dto.backCb then a._dto.backCb()end
a.LegionCrossFreightProxy:teamRobRequestCallback(e,true,f)
end
end
_B(_M,"createInstance",199) end)
_R("game/modules/copy/copyEnd/fail/CrossBattleFailSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
UIEffectUtil=_RU"UIEffectUtil"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
HeroIconInfo=_RS"heroIcon.HeroIconInfo"
_entryMode="formationReward"
_firstRewardTitle3=true
_halidomAttrId=7
_rewardTitleY=200
_shiftDownWithoutDrop=80
_afterRewardTitleMode="item"
_useDtoResources=true
_rewardY=150
_rewardHasBackLabel=true
_itemTitleY=50
_B(_M,"_playFormationMotion",210)
function createBackLabel(a)
a:_addBackPrivilegeLabel(a._rewardPanel,250,16,g.activityBackConst.ACTIVITY_BACK_6)
end end)
_R("game/modules/copy/copyEnd/fail/DiscoverEliteFailSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_entryMode="reward"
_rewardTitleType=7
_rewardTitleY=400
_rewardTitleDropShiftY=50
_rewardTitleStartOffsetX=75
_afterRewardTitleMode="dropTitle"
_dropTitleY=350
_rewardY=345
function _populateRewards(a,b)
if a._dto.des then
a._fameCell=a.CopyAccountCell:new()
a._fameCell:setData(nil,a._dto.des)
b:addChild(a._fameCell)
a._fameCell:setPositionX(-30)
end
end end)
_R("game/modules/copy/copyEnd/fail/FightReportFailSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_entryMode="friend"
_friendPosX=330
_friendPosY=320
_afterFriendMode="reward"
_rewardTitleType=6
_rewardTitleY=222
_afterRewardTitleMode="end"
_replayBtnInReward=true
_replayIsSuccess=false
_rewardX=400
_rewardY=177 end)
_R("game/modules/copy/copyEnd/fail/FirstRideFailSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_entryMode="friend"
_friendPosX=330
_friendPosY=320
_afterFriendMode="rewardAndReplay"
_rewardTitleType=6
_rewardTitleY=222
_hideTitleWordWhenHideReplay=true
_afterRewardTitleMode="end"
_respectHideReplay=true
_replayInRewardPanel=true
_replayIsSuccess=false
_replayPanelX=400
_replayPanelY=177 end)
_R("game/modules/copy/copyEnd/fail/FriendFailSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_entryMode="friend"
_friendPosX=330
_friendPosY=280
_afterFriendMode="end" end)
_R("game/modules/copy/copyEnd/fail/LegionManFailSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_entryMode="friend"
_friendPosX=330
_friendPosY=320
_friendDropShiftY=20
_afterFriendMode="reward"
_rewardTitleY=222
_rewardTitleDropShiftY=50
_afterRewardTitleMode="dropTitle"
_rewardY=177
_rewardDropShiftY=50
_currencySpecs={
{"fame","FAME","_fameCell"},
{"copper","COPPER","_copperCell"},
{"gold","GOLD","_goldCell"},
} end)
_R("game/modules/copy/copyEnd/fail/RobTreasureFailSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_copperPosY=365
_expPosY=305
function setData(a,b)a._dto=b a:_copperMotion()end
function _runRobStatCell(a,b,c,d,e,f,g)
local h=a.CopyAccountCell:new()
h:setData(lang(c),d,e)
a:addChild(h)
a[b]=h
local i=355
h:setPositionX(i-80)
h:setPositionY(f)
h:setVisible(true)
h:setOpacity(0)
local j=CCArray:create()
j:addObject(CCSequence:createWithTwoActions(CCFadeIn:create(5/60),CCMoveTo:create(5/60,ccp(i,f))))
j:addObject(CCDelayTime:create(13/60))
j:addObject(CCCallFunc:create(g))
h:runAction(CCSequence:create(j))
end
function _copperMotion(a)
a:_runRobStatCell("_copperPanel","shen_27",g.priceTypeConst.COPPER,a._dto.copper,a._copperPosY,function()
a:_expMotion()
end)
end
function _expMotion(a)
a:_runRobStatCell("_expPanel","shen_28",g.priceTypeConst.EXP,a._dto.exp,a._expPosY,function()
a:_afterExpStatMotion()
end)
end
function _afterExpStatMotion(a)a:_allMotionEnd()end end)
_R("game/modules/copy/copyEnd/fail/TmArenaFailSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_entryMode="friend"
_friendPosX=330
_friendPosY=320
_afterFriendMode="rewardAndReplay"
_rewardTitleType=5
_rewardTitleY=222
_afterRewardTitleMode="end"
_respectHideReplay=true
_replayInRewardPanel=true
_replayIsSuccess=false
_replayPanelX=400
_replayPanelY=177 end)
_R("game/modules/copy/copyEnd/fail/TopKingFailSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
UIEffectUtil=_RU"UIEffectUtil"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
HeroIconInfo=_RS"heroIcon.HeroIconInfo"
_respectHideReplayField=true
_replayIsSuccess=false
_replayPosX=850
_replayPosY=420
_replayOvershootX=-20
_replayZOrder=5
_sendPosX=850
_sendPosY=420
_sendOvershootX=-20
_sendZOrder=4
_afterSendMode="none"
_assistAnchorX=0.5
_assistScoreX=721
_assistAddX=821
function setData(a,b)a._dto=b a:_allMotionEnd()end
function playRefightMotion(a)
a:_playFormationMotion()
a:_playAssistMotion()
if not a._dto.isNotShowSendBtn then
a:_sendMotion()
end
end
_B(_M,"_playFormationMotion",210)
function _playAssistMotion(a)
local b=g.richTextUtil:hypertextToTable(a._dto.scoreTips)
local c=g.richTextUtil:createRichTextFromTable(b,CCSize(600,30),{fontSize=24,color=ccc3(0xff,0xf8,0xd0)})
c:setAnchorPoint(CCPoint(a._assistAnchorX,0))
a:addChild(c)
c:setPosition(ccp(a._assistScoreX,100))
if a._dto.addScoreTips then
local d=g.richTextUtil:hypertextToTable(a._dto.addScoreTips)
local e=g.richTextUtil:createRichTextFromTable(d,CCSize(200,30),{fontSize=24,color=ccc3(0xff,0x1e,0x1e)})
e:setAnchorPoint(CCPoint(a._assistAnchorX,0))
a:addChild(e)
e:setPosition(ccp(a._assistAddX,100))
end
a:_allMotionEnd()
end end)
_R("game/modules/copy/copyEnd/fail/TwinsBattleFailSprite",function(...) module(...,_SM"copy.copyEnd.fail.CrossBattleFailSprite",_PS)
function setData(a,b)
a._dto=b
a:_playFormationMotion()
a:_itemMotion()
end end)
_R("game/modules/copy/copyEnd/fail/UnifyWorldFailSprite",function(...) module(...,_SM"copy.copyEnd.success.UnifyWorldSuccessSprite",_PS) end)
_R("game/modules/copy/copyEnd/statistics/StatisticsCell1",function(...) module(...,_SU"BaseUI",_PS)
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
_B(_M,"createInstance",199)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_battleOutput_cell")
a.lb_attack=a._panel:getUIByName("Label_attack")
a.lb_pre=a._panel:getUIByName("Label_percent")
a.progress_bar=ProgressBarWithUI:new(a._panel:getUIByName("ProgressBar"))
a.panel_left=a._panel:getUIByName("Panel_left")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
end
_B(_M,"setData",8134)
function addHeroIcon(a)
if a.heroIcon then
a.heroIcon:removeFromParentAndCleanup(true)
a.heroIcon=nil
end
a.heroIcon=BaseHeroIcon:new()
a.heroIcon:setHtid(a._data["htid"],56)
if a._data["head_pic"]then
a.heroIcon.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a._data["head_pic"]))
end
a.panel_left:addChild(a.heroIcon)
end
function dispose(a)
a.heroIcon=nil
if a.progress_bar then
a.progress_bar:dispose()
a.progress_bar=nil
end
end end)
_R("game/modules/copy/copyEnd/statistics/StatisticsCell2",function(...) BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
BaseMonsterIcon=_RS"monsterIcon.BaseMonsterIcon"
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",6965,"setData",8134,"addHeroIcon",7435,"getDressPic",5164,"dispose",2074) end)
_R("game/modules/copy/copyEnd/statistics/StatisticsPanel",function(...) StatisticsCell1=_RM"copy.copyEnd.statistics.StatisticsCell1"
StatisticsCell2=_RM"copy.copyEnd.statistics.StatisticsCell2"
module(...,_SU"BasePanel",_PS)
cell_tb=nil
_B(_M,"ctor",6898,"getDataByType",7039,"sortData",4127)
function getDressPic(a,b,c,d,e,f)
if not g.heroConst.isHero(b)then return end
local h=g.databaseManager.heroReader:getRowById(b)
if h["isProtagonist"]==1 then
if#a._userInfo>0 and a._userInfo[f]and a._userInfo[f]["dress_id"]and a._userInfo[f]["dress_id"]~=0 then
c=a._userInfo[f]["dress_id"]
else
if f==1 then
c=g.mainData.userdata.dress_id
else
return
end
end
local i=g.databaseManager.fashionReader:getRowById(c)
return i["head_pic"][h.sex]
else
if(c and c>0)then
local j=g.databaseManager.heroDressReader:getRowById(c)
return j["head_pic"]
end
if(d and e)then
local k=(d>=g.mainData.userdata.currentConfig["awake_change_level"])
if(k)then
return h["awake_head_pic"]
end
end
end
end
_B(_M,"getDamage",6823,"initData",7261,"clearCells",3702,"dispose",1765,"getName",474) end)
_R("game/modules/copy/copyEnd/success/ArenaCsSuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_entryMode="friend"
_friendPosX=300
_friendPosY=340
_afterFriendMode="sendAndReplay"
_replayIsSuccess=true
_rewardTitleY=272
_rewardTitleDropShiftY=50
_afterRewardTitleMode="fightResult"
_useDtoResources=true
_filterPositiveResource=true
_rewardX=425
_rewardY=227
_rewardDropShiftY=50
_currencySpecs={
{"fame","FAME","_fameCell"},
{"copper","COPPER","_copperCell"},
{"gold","GOLD","_goldCell"},
{"arena_coin","ARENA_COIN","_arenaCoinCell"},
{"exp","EXP","_expCell"},
}
function _fightResultTitleCellMotion(a)
local b=182+(a:_hasDrops()and 50 or 0)
a:_addTitleCell("_rewardTitleCell",8,400,b,function()
a:_fightResultHtmlTipsMotion()
a:_dropTitleCellMotion()
end)
end
function _fightResultHtmlTipsMotion(a)
local b,c=425,137
if a._dto.fightResultHtmlArr and#a._dto.fightResultHtmlArr>0 then
for d,e in ipairs(a._dto.fightResultHtmlArr)do
local f=g.richTextUtil:hypertextToTable(e)
local h=g.richTextUtil:createRichTextFromTable(f,CCSize(360,30),{fontSize=24,color=ccc3(0xff,0xc8,0x5c)})
h:setAnchorPoint(CCPoint(0,0))
a:addChild(h)
a:_slideNode(h,b,c)
c=c-33
end
end
end end)
_R("game/modules/copy/copyEnd/success/ArenaSuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_entryMode="friend"
_friendPosX=300
_friendPosY=340
_afterFriendMode="sendAndReplay"
_rewardTitleY=222
_rewardTitleDropShiftY=50
_afterRewardTitleMode="dropTitle"
_rewardY=177
_rewardDropShiftY=50
_currencySpecs={
{"copper","COPPER","_copperCell",true},
{"arena_coin","ARENA_COIN","_arenaCoinCell",true},
{"exp","EXP","_expCell","nonNil"},
} end)
_R("game/modules/copy/copyEnd/success/AwakeCopySuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_itemTitleType=10
_itemTitleX=360
_itemTitleY=280
function setData(a,b)
a._dto=b
if a._dto.awakeCopyInfo.assistTips then
a:_playAssistMotion()
else
a:_rewardTitleCellMotion1()
a:_rewardMotion1()
end
end
function _rewardTitleCellMotion1(a)
a:_addTitleCell("_rewardTitleCell1",2,360,400,function()
a:_itemMotion()
end)
end
function _rewardMotion1(a)
a:_addRewardPanel("_rewardPanel1",400,339,function(a,b)
a._dto.resource=a._dto.resource or{}
a:_populateDtoResources(b)
if a._dto.awakeCopyInfo and a._dto.awakeCopyInfo.rewardTips then
local c=a:_creatRichText(a._dto.awakeCopyInfo.rewardTips,ccc3(0xff,0x1e,0x1e),24)
b:addChild(c)
c:setPosition(ccp(200,0))
end
end)
end
function _creatRichText(a,b,c,d)
local e=g.richTextUtil:hypertextToTable(b)
local f=g.richTextUtil:createRichTextFromTable(e,CCSize(360,30),{
fontSize=d or 24,
color=c or ccc3(0xff,0x1e,0x1e),
})
f:setAnchorPoint(CCPoint(0,0))
return f
end
function _playAssistMotion(a)
local b=g.richTextUtil:hypertextToTable(a._dto.awakeCopyInfo.assistTips)
local c=g.richTextUtil:createRichTextFromTable(b,CCSize(600,30),{fontSize=24,color=ccc3(0xff,0xf8,0xd0)})
c:setAnchorPoint(CCPoint(0.5,0))
a:addChild(c)
c:setPosition(ccp(721,290))
a:_allMotionEnd()
end
function playTipsMotion(a)
if a._dto.awakeCopyInfo and a._dto.awakeCopyInfo.itemTips then
local b=a:_creatRichText(a._dto.awakeCopyInfo.itemTips,ccc3(0xff,0x1e,0x1e),24)
a._rewardPanel1:addChild(b)
b:setPosition(ccp(200,-150))
end
if a._dto.awakeCopyInfo and a._dto.awakeCopyInfo.attackNumTips then
local c=g.richTextUtil:hypertextToTable(a._dto.awakeCopyInfo.attackNumTips)
local d=g.richTextUtil:createRichTextFromTable(c,CCSize(600,30),{fontSize=24,color=ccc3(0xff,0xf8,0xd0)})
d:setAnchorPoint(CCPoint(0.5,0))
a:addChild(d)
d:setPosition(ccp(768,90))
end
a:_allMotionEnd()
end end)
_R("game/modules/copy/copyEnd/success/BabelTowerSuccessPVE",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_entryMode="reward"
_rewardTitleY=400
_shiftDownWithoutDrop=80
_afterRewardTitleMode="item"
_rewardY=335
_itemTitleY=280
_B(_M,"_populateRewards",6215) end)
_R("game/modules/copy/copyEnd/success/BabelTowerSuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_entryMode="friend"
_friendPosX=300
_friendPosY=340
_afterFriendMode="send"
_skipSendButton=true
_rewardTitleY=222
_rewardTitleDropShiftY=50
_afterRewardTitleMode="dropTitle"
_rewardY=177
_rewardDropShiftY=50
_B(_M,"_populateRewards",6215) end)
_R("game/modules/copy/copyEnd/success/BrochureSuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_rewardTitleY=342
_rewardTitlePostDelay=10
_afterRewardTitleMode="end"
_useDtoResources=true
_rewardY=282
_afterRewardMode="item"
_unconditionalItemTitle=true
_itemTitleY=172
function setData(a,b)a._dto=b a:_starNumTipsMotion()end
function _starNumTipsMotion(a)
local b=g.util:parseByteToBoolTb(a._dto.starStatus,3)
print("_starNumTipsMotion",a._dto.starStatus,g.util:tableToString(b))
local c={lang("ui_533"),lang("translate_1517"),lang("translate_1518")}
local d=""
for e=1,3 do
if not b[e]then
d=string.format("%s %s",d,c[e])
end
end
a._starNumTipsLabel=Label:create()
a._starNumTipsLabel:setAnchorPoint(ccp(0.5,0.5))
a._starNumTipsLabel:setFontSize(22)
a._starNumTipsLabel:setColor(ccc3(0xEC,0xD7,0xB7))
a:addChild(a._starNumTipsLabel)
a._starNumTipsLabel:setPosition(ccp(577,410))
local f=a._dto.starNum
local h=(d=="")and string.format(lang("translate_1519"),f)or string.format(lang("translate_1520"),f,d)
a._starNumTipsLabel:setText(h)
a._starNumTipsLabel:setOpacity(0)
local i=CCArray:create()
i:addObject(CCFadeIn:create(0.1))
i:addObject(CCCallFunc:create(function()
a:_rewardTitleCellMotion()
a:_rewardMotion()
end))
a._starNumTipsLabel:runAction(CCSequence:create(i))
end end)
_R("game/modules/copy/copyEnd/success/CSFreightRobPersonalSuccessSprite",function(...) module(...,_SM"copy.copyEnd.success.RobGrainSuccessSprite",_PS)
CopyAccountCell=_RM"copy.copyEnd.CopyAccountCell4"
LegionCrossFreightProxy=_RM("legionCrossFreight.LegionCrossFreightProxy"):ins()
TeamRobReportProxy=_RM("legionCrossFreight.rob.TeamRobReportProxy"):ins()
_friendPosX=330
_friendPosY=280
_afterFriendMode="end"
function setData(a,b)
a._dto=b
if a._dto.resource and#a._dto.resource>0 then
a:_rewardTitleCellMotion()
a:_rewardMotion()
elseif a._dto.needReplay then
a:_replayTitleCellMotion()
a:_replayButtonMotion()
if not a._dto.isMulti then
a:_friendCellMotion()
end
end
a:_allMotionEnd()
end
function _rewardTitleCellMotion(a)a:_addTitleCell("_rewardTitleCell1",2,360,370)end
function _rewardMotion(a)
if a._dto.resource==nil then return end
local b=4
a:_addRewardPanel("_rewardPanel1",400,310,function(a,c)
for d,e in ipairs(a._dto.resource)do
local f=a.CopyAccountCell:new()
f:setData(e[1],e[2],e[3])
f:setPosition(ccp(150*math.floor((d-1)%b),80-math.ceil(d/b)*80))
c:addChild(f)
end
end,function()
if a._dto.needReplay==true then
a:_replayTitleCellMotion()
a:_replayButtonMotion()
end
end)
end
_B(_M,"_replayTitleCellMotion",1076)
function _replayButtonMotion(a)
a._replayDataCell=a.CopyEndButton:new()
a._replayDataCell:setData(4,a._dto,true)
a:addChild(a._replayDataCell)
a._replayDataCell._replayHandler=function()
a:replayHandler()
end
a:_slideNode(a._replayDataCell,480,167,nil,{delay=5})
end
function replayHandler(a)
if not a._dto.isMulti then
local b={
["battle_record"]=a._dto.fightReport,
["brid"]=a._dto.fightReportId,
["drop_reward"]=a._dto.resource,
}
local c=a._dto.startData
local d=a._dto.needReplay
if a._dto.backCb then a._dto.backCb()end
a.LegionCrossFreightProxy:personalRobRequestCallback(b,nil,c,true,d,true)
else
local e=a.TeamRobReportProxy:getReplayData()
local f=a.TeamRobReportProxy:getFightEndData().needReplay
if a._dto.backCb then a._dto.backCb()end
a.LegionCrossFreightProxy:teamRobRequestCallback(e,true,f)
end
end
_B(_M,"createInstance",199) end)
_R("game/modules/copy/copyEnd/success/ChickenCitySuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_entryMode="friend"
_friendPosX=300
_friendPosY=340
_afterFriendMode="rewardTitleOnly"
_itemTitleY=200
function _rewardTitleCellMotion(a)a:_itemMotion()end end)
_R("game/modules/copy/copyEnd/success/ClanBattleBossSuccessSprite",function()return function(...) module(...,_SM"copy.copyEnd.success.RobGrainSuccessSprite",_PS)
CopyAccountCell=_RM"copy.copyEnd.CopyAccountCell4"
CleanBattleBossProxy=_RM("clanBattle.clanBattleBoss.CleanBattleBossProxy"):ins()
RichTextConst=g.richTextConst
BUFF_IMG={
g.resPathConst.UiSource.."activity_legion_BOSS/jifentisheng.png",
g.resPathConst.UiSource.."activity_legion_BOSS/jifenbidadui.png",
}
local function _slideRichRows(a,b)
local c,d=440,340
for e,f in ipairs(b)do
f:setAnchorPoint(CCPoint(0,0))
a:addChild(f)
f:setPositionX(c-80)
f:setPositionY(d-30*(e-1))
f:setVisible(true)
f:setOpacity(0)
local g=d-50*(e-1)
local h=CCArray:create()
h:addObject(CCSpawn:createWithTwoActions(CCFadeIn:create(8/60),CCMoveTo:create(8/60,ccp(c+20,g))))
h:addObject(CCMoveTo:create(2/60,ccp(c+20,g)))
f:runAction(CCSequence:create(h))
end
end
function setData(a,b)
a._dto=b
if a._dto.resource then
a:_challengeResultTitleMotion()
a:_challengeResultLabelMotion()
else
a:_challengeResultOverLabelMotion()
end
a:_allMotionEnd()
end
function _challengeResultTitleMotion(a)
local b,c=440,380
a:_addTitleCell("_challengeResultTitleCell",8,b,c,function()
a:_rewardTitleCellMotion()
a:_rewardMotion()
end)
local d=0
for e=1,2 do
if g.mainData.cleanBattleBossData:getBuffInfoByType(e)>0 then
d=d+1
local f=ImageView:create()
f:loadTexture(BUFF_IMG[e])
f:setScale(44/f:getContentSize().width)
f:setAnchorPoint(ccp(0.5,0.5))
a:addChild(f)
f:setPosition(ccp(b+d*50+110,c+20))
end
end
end
function _challengeResultLabelMotion(a)
local function b(a,b)
return g.richTextUtil:createRichTextFromTable({
{type=RichTextConst.TYPE_NORMAL_TEXT,text=lang(a),color=ccc3(0xff,0xc8,0x5c)},
{type=RichTextConst.TYPE_NORMAL_TEXT,text=tostring(g.util.dealNumToWanStr(b)),color=ccc3(0xec,0xd7,0xb7)},
},nil,{fontSize=24})
end
_slideRichRows(a,{b("ui_4680",a._dto.damage),b("ui_4681",a._dto.score)})
end
function _challengeResultOverLabelMotion(a)
a:_addTitleCell("_challengeResultTitleCell",8,440,380)
local b=g.richTextUtil:createRichTextFromTable({
{type=RichTextConst.TYPE_NORMAL_TEXT,text=lang("ui_2681"),color=ccc3(0xff,0xc8,0x5c)},
},nil,{fontSize=24})
_slideRichRows(a,{b})
end
function _rewardTitleCellMotion(a)a:_addTitleCell("_rewardTitleCell1",2,440,230)end
function _rewardMotion(a)
if a._dto.resource==nil then return end
a:_addRewardPanel("_rewardPanel1",460,150,function(a,b)
for c,d in ipairs(a._dto.resource)do
local e=g.priceIconFactory:createIconByTable(d,3,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
e:setPositionX((c-1)*90)
b:addChild(e)
end
end)
end
_B(_M,"createInstance",199) end end,true)
_R("game/modules/copy/copyEnd/success/CrossBattleSuccessSprite",function(...) module(...,_SM"copy.copyEnd.fail.CrossBattleFailSprite",_PS)
function _playFormationMotion(a)a:_buildTopKingFormationPanel(true)end
function createTabEvent(a)return{Button_end=function()a:cancelAutoCb()end}end
function createTabSound(a)return{Button_end=g.soundConst.SOUND_UI_NORMAL_CLICK}end
function cancelAutoCb(a)
if a._dto.cancelCb then
a._dto.cancelCb()
end
end end)
_R("game/modules/copy/copyEnd/success/DailyCopySuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_itemTitleY=270
_itemCallsCreateBackLabel=true
function setData(a,b)a._dto=b a:_tipMotion()end
function _tipMotion(a)
local b=Label:create()
b:setFontSize(24)
b:setColor(ccc3(0xec,0xd7,0xb7))
b:setAnchorPoint(CCPoint(0,0))
a:addChild(b)
if a._dto.hp then
b:setText(lang("shen_29"))
elseif a._dto.round then
b:setText(lang("shen_30"))
elseif a._dto.enemyHp then
b:setText(lang("shen_31"))
elseif a._dto.enemyDamage then
b:setText(lang("shen_32"))
end
a:_slideNode(b,400,430,function()
a:_damageMotion()
end,{cbBeforeSettle=true})
end
_B(_M,"_damageMotion",3441)
function _damageNumMotion(a)
a._damageNumCell=a.CopyAccountCell:new()
if a._dto.hp then
a._damageNumCell:setData(nil,string.format("%s%%",a._dto.hp),lang("shen_18"))
elseif a._dto.round then
a._damageNumCell:setData(nil,a._dto.round,lang("shen_20"))
elseif a._dto.enemyHp then
a._damageNumCell:setData(nil,string.format("%s%%",a._dto.enemyHp),lang("shen_19"))
elseif a._dto.enemyDamage then
a._damageNumCell:setData(nil,string.format("%s%%",a._dto.enemyDamage),lang("shen_21"))
end
a:addChild(a._damageNumCell)
a:_slideNode(a._damageNumCell,360,320,function()
a:_itemMotion()
end,{startOffsetX=0,cbBeforeSettle=true})
end
function createBackLabel(a)
a:_addBackPrivilegeLabel(a._itemCell,250,-95,g.activityBackConst.ACTIVITY_BACK_1)
end end)
_R("game/modules/copy/copyEnd/success/DevilCopyPVESuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
CopyAccountCell3=_RM"copy.copyEnd.CopyAccountCell3"
_entryMode="reward"
_rewardTitleY=382
_afterRewardTitleMode="end"
_rewardY=322
_afterRewardMode="item"
_unconditionalItemTitle=true
_itemTitleY=212
_B(_M,"_populateRewards",6247) end)
_R("game/modules/copy/copyEnd/success/DevilCopyPVPSuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
CopyAccountCell3=_RM"copy.copyEnd.CopyAccountCell3"
_entryMode="friend"
_friendPosX=300
_friendPosY=340
_afterFriendMode="replayThenReward"
_afterReplayMode="reward"
_rewardTitleY=222
_rewardTitleDropShiftY=50
_afterRewardTitleMode="dropTitle"
_rewardY=177
_rewardDropShiftY=50
_B(_M,"_populateRewards",6247) end)
_R("game/modules/copy/copyEnd/success/DiscoverEliteSuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_entryMode="itemOnly"
_itemTitleY=400 end)
_R("game/modules/copy/copyEnd/success/FightReportSuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_entryMode="friend"
_friendPosX=300
_friendPosY=340
_afterFriendMode="reward"
_rewardTitleType=6
_rewardTitleY=222
_afterRewardTitleMode="end"
_replayBtnInReward=true
_replayIsSuccess=true
_rewardX=380
_rewardY=167 end)
_R("game/modules/copy/copyEnd/success/FirstRideSuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_entryMode="friend"
_friendPosX=300
_friendPosY=340
_afterFriendMode="rewardAndReplay"
_rewardTitleType=6
_rewardTitleY=222
_hideTitleWordWhenHideReplay=true
_afterRewardTitleMode="end"
_respectHideReplay=true
_replayInRewardPanel=true
_replayIsSuccess=true
_replayPanelX=380
_replayPanelY=167 end)
_A("game/modules/copy/copyEnd/success/FriendSuccessSprite","game/modules/copy/copyEnd/fail/FriendFailSprite")
_R("game/modules/copy/copyEnd/success/GodAnimalTowerSuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_entryMode="friend"
_friendPosX=300
_friendPosY=340
_afterFriendMode="send"
_skipSendButton=true
_rewardTitleY=222
_rewardTitleDropShiftY=50
_afterRewardTitleMode="dropTitle"
_rewardY=177
_rewardDropShiftY=50
_rewardHasBackLabel=true
_currencySpecs={
{"godAnimalCoin","GODANIMAL_COIN","_fameCell"},
{"copper","COPPER","_copperCell"},
{"gold","GOLD","_goldCell"},
}
function createBackLabel(a)
a:_addBackPrivilegeLabel(a._rewardPanel,250,20,g.activityBackConst.ACTIVITY_BACK_8)
end end)
_R("game/modules/copy/copyEnd/success/GuildFightSuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
CopyAccountCell2=_RM"copy.copyEnd.CopyAccountCell2"
function setData(a,b)a._dto=b a:_damageMotion()end
function _damageMotion(a)
a:_addTitleCell("_damagePanel",4,400,370,function()
a:_damageNumMotion()
end,{cbBeforeSettle=true})
end
function _damageNumMotion(a)
a._damageNumCell=a.CopyAccountCell:new()
a._damageNumCell:setData(nil,a._dto.damage,lang("shen_33"))
a:addChild(a._damageNumCell)
a:_slideNode(a._damageNumCell,400,320,function()
a:_worldbossMotion()
end,{cbBeforeSettle=true})
end
function _worldbossMotion(a)
a:_addTitleCell("_worldbossPanel",5,400,250,function()
a:_contributionNumMotion()
end,{cbBeforeSettle=true})
end
function _contributionNumMotion(a)
a._rewardPanel=Layout:create()
a:addChild(a._rewardPanel)
a._contributionCell=a.CopyAccountCell:new()
a._contributionCell:setData(g.priceTypeConst.GUILD_CONTRIBUTION,a._dto.contribution)
a._rewardPanel:addChild(a._contributionCell)
a._copperCell=a.CopyAccountCell:new()
a._copperCell:setData(g.priceTypeConst.COPPER,a._dto.copper or 0)
a._rewardPanel:addChild(a._copperCell)
a._copperCell:setPositionX(150)
a:_slideNode(a._rewardPanel,450,200,function()
a:_allMotionEnd()
end,{cbBeforeSettle=true})
end end)
_R("game/modules/copy/copyEnd/success/HuntDeerSuccessSprite",function()return function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
CopyAccountCell2=_RM"copy.copyEnd.CopyAccountCell2"
CopyAccountCell3=_RM"copy.copyEnd.CopyAccountCell3"
_friendDtoField="friend"
_friendPosX=300
_friendPosY=370
_afterFriendMode="none"
function setData(a,b)
a._dto=b
a.label_posy=280
a:_friendCellMotion()
a:traceRewardMotion()
end
function traceRewardMotion(a)
if a._dto.trace_reward and#a._dto.trace_reward>0 then
local b,c=360,a.label_posy+30
a:_addTitleCell("_itemCell",11,b,c,function()
a.label_posy=a.label_posy-100
a:cityNameMotion()
end,{cbBeforeSettle=true})
local d,e=b+10,c-60
for f,h in pairs(a._dto.trace_reward)do
local i=a.CopyAccountCell3:new()
local j=nil
if h[1]==g.priceTypeConst.ITEM then
local k=g.itemFactory:getItemTypeByTid(h[2])
local l=g.itemFactory:getReadMap()[k]:getRowById(h[2])
j=g.resPathConst.Icon..l.small_pic..".png"
end
i:setData(h[1],h[3],j)
i:setPosition(ccp(d,e))
a:addChild(i)
d=d+200
end
if a._dto.trace_score then
local m=a.CopyAccountCell3:new()
m:setData(nil,a._dto.trace_score,g.resPathConst.PublicWordSource.."public_word_jifen.png",nil,1.3)
m:setPosition(ccp(d,e))
a:addChild(m)
end
else
a:cityNameMotion()
end
end
local function _addDeerCell2(a,b,c,d,e,f)
local g=a.CopyAccountCell2:new()
g:setData(lang(c),nil,d)
a:addChild(g)
a[b]=g
a:_slideNode(g,360,e,f,{cbBeforeSettle=true})
return g
end
function cityNameMotion(a)
if not a._dto.city_name then
a:_allMotionEnd()
return
end
local b=_addDeerCell2(a,"_cityCell","translate_1640",a._dto.city_name,a.label_posy,function()
a:postionScoreMotion()
end)
if b._numLbl then
b._numLbl:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._dto.quality)))
b._numLbl:setPositionX(b._numLbl:getPositionX()-40)
end
end
function postionScoreMotion(a)
_addDeerCell2(a,"_scoreCell","translate_1641",a._dto.score,a.label_posy-40,function()
a:legionScoreMotion()
end)
end
function legionScoreMotion(a)
_addDeerCell2(a,"_legionScoreCell","translate_1642",a._dto.legion_score,a.label_posy-80,function()
a:_allMotionEnd()
end)
end end end,true)
_R("game/modules/copy/copyEnd/success/KingRoadFightSuccessSprite",function(...) module(...,_SM"copy.copyEnd.CopyAccountBaseSprite",_PS)
_B(_M,"dispose",224)
function setData(a,b)a._dto=b a:_playAssistMotion()a:_allMotionEnd()end
function _playAssistMotion(a)local b=ImageView:create()b:loadTexture(string.format("%scuplicate/%s.png",g.resPathConst.UiSource,"cuplicate_word_bg"))a:addChild(b)b:setPosition(ccp(710,325))if a._dto.tips then local c,d=g.richTextUtil:hypertextToTable(a._dto.tips)local e=g.richTextUtil:createRichTextFromTable(c,CCSize(600,30),{fontSize=24,color=ccc3(0xff,0xf8,0xd0)})e:setAnchorPoint(CCPoint(0,0))a:addChild(e)e:setPosition(ccp(430,310))end end end)
_R("game/modules/copy/copyEnd/success/LegionCrossBattleReportSuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_friendDtoField="friend"
_friendPosX=300
_friendPosY=280
_afterFriendMode="end"
function setData(a,b)
a._dto=b
a:_friendCellMotion()
a:legionIconMotion()
end
function legionIconMotion(a)
a._icon_panel=Layout:create()
a:addChild(a._icon_panel)
local function b(b,c)
if b then
local d=ImageView:create()
a._icon_panel:addChild(d)
d:loadTexture(g.databaseManager.clanIconReader:getIconPathById(b))
d:setPosition(ccp(c,320))
end
end
b(a._dto["left_icon"],200)
b(a._dto["right_icon"],950)
a:_slideNode(a._icon_panel,0,0,nil,{startOffsetX=0})
end end)
_R("game/modules/copy/copyEnd/success/LegionManSuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_entryMode="friend"
_friendPosX=300
_friendPosY=340
_afterFriendMode="send"
_skipSendButton=true
_rewardTitleY=222
_rewardTitleDropShiftY=50
_afterRewardTitleMode="dropTitle"
_rewardY=177
_rewardDropShiftY=50
_currencySpecs={
{"fame","FAME","_fameCell"},
{"copper","COPPER","_copperCell"},
{"gold","GOLD","_goldCell"},
} end)
