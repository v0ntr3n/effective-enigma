local _P=require("packs.init")local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SU=_P.su local
_RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru _R("ui/fightStartUI/PVPFightStartUI",function()return function
(...)module(...,seeall("ui.BaseUI"),package.seeall)UIEffectUtil=require("ui.UIEffectUtil")XIANSHOU_ARMA=
"arena/jingjichangzdks_xianshou"HUAGUANG_ARMA="arena/jingjichangzdks_huaguang"VS_ARMA="arena/jingjichangzdks_vs"
JIANGJUNLINGUP="common/generalBook_battle_effect_win"JIANGJUNLINGDOWN="common/generalBook_battle_effect_fail"
JIANGJUNLINGPING="common/generalBook_battle_effect_ping"function ctor(self,data)super.ctor(self,data)self.data=data self
:initComp()self:startMotions()end function initComp(self)self.panel=g.baseJsonUI:new("UI_arena_fightStart")self:
addChild(self.panel)self.bg1=self.panel:getUIByName("Image_bg1")self.hero1=self.panel:getUIByName("Panel_hero1")self.
name1=self.panel:getUIByName("Label_name1")self.FCPnl1=self.panel:getUIByName("Panel_FC1")self.hightFC1=self.panel:
getUIByName("Image_highFC1")self.firstAttack1=self.panel:getUIByName("Image_firstAttack1")self.bg2=self.panel:
getUIByName("Image_bg2")self.hero2=self.panel:getUIByName("Panel_hero2")self.name2=self.panel:getUIByName("Label_name2")
self.FCPnl2=self.panel:getUIByName("Panel_FC2")self.hightFC2=self.panel:getUIByName("Image_highFC2")self.firstAttack2=
self.panel:getUIByName("Image_firstAttack2")self.leftEffect=self.panel:getUIByName("Panel_left_effect")self.rightEffect=
self.panel:getUIByName("Panel_right_effect")self.hightFC1:setVisible(false)self.firstAttack1:setVisible(false)self.
hightFC2:setVisible(false)self.firstAttack2:setVisible(false)local myInfo=self.data.myInfo local oppoInfo=self.data.
oppoInfo local myQuality=myInfo.quality or 1 local oppoQuality=oppoInfo.quality or 1 local myFc=tonumber(myInfo.fc)or 0
local oppoFc=tonumber(oppoInfo.fc)or 0 self.name1:setText(myInfo.name or"")self.name1:setColor(ccc3(g.qualityColourConst
.getColourByQualityId(myQuality)))self.Image_lFC1=self.panel:getUIByName("Image_lFC1")self.Image_lFC2=self.panel:
getUIByName("Image_lFC2")self.Image_lFC1:setAnchorPoint(ccp(0,0.5))self.Image_lFC2:setAnchorPoint(ccp(0,0.5))local
tempSize=self.Image_lFC1:getSize()self.Image_lFC1:setPosition(ccp(self.Image_lFC1:getPositionX(),self.Image_lFC1:
getPositionY()+tempSize.height/2))local tempPosX,tempPosY=self.Image_lFC1:getPosition()self.FC1=g.baseNumberImage:new(g.
numberImageConst.BATTLE_TYPE,0)self.FC1:setAnchorPoint(ccp(0,0.5))self.FC1:setPosition(ccp(tempPosX+tempSize.width+10,
tempPosY))self.Image_lFC1:getParent():addChild(self.FC1)self.FC1:setText(myFc)self.name2:setText(oppoInfo.name or"")self
.name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(oppoQuality)))tempSize=self.Image_lFC2:getSize()self.
Image_lFC2:setPosition(ccp(self.Image_lFC2:getPositionX(),self.Image_lFC2:getPositionY()+tempSize.height/2))tempPosX,
tempPosY=self.Image_lFC2:getPosition()self.FC2=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)self.FC2:
setAnchorPoint(ccp(0,0.5))self.FC2:setPosition(ccp(tempPosX+tempSize.width+10,tempPosY))self.Image_lFC2:getParent():
addChild(self.FC2)self.FC2:setText(oppoFc)if myFc<oppoFc then self.hightFC=self.hightFC2 self.firstAttack=self.
firstAttack2 else self.hightFC=self.hightFC1 self.firstAttack=self.firstAttack1 end self:addHeroPicture(1,myInfo.htid)
self:addHeroPicture(2,oppoInfo.htid)end function startMotions(self)self:loadRes()UIEffectUtil:playArmature(
"jingjichangzdks_huaguang",nil,ccp(568,320),87,self.panel)UIEffectUtil:playArmature("jingjichangzdks_xianshou",nil,ccp(0
,0),48,self.firstAttack)UIEffectUtil:playArmature("jingjichangzdks_vs",nil,ccp(582,339),17,self.panel)UIEffectUtil:
delayPlaySound(self.panel,78,g.soundConst.SOUND_FIGHT_BLADE_LIGHT)UIEffectUtil:playFadeInAndMoveBy(self.bg1,2,8,426)
UIEffectUtil:playFadeInAndMoveBy(self.bg2,2,8,-426)UIEffectUtil:playFadeOutAndMoveBy(self.bg1,88,112,62,40)UIEffectUtil:
playFadeOutAndMoveBy(self.bg2,88,112,-62,-40)UIEffectUtil:playFadeIn(self.hightFC,28,37)UIEffectUtil:playFadeIn(self.
firstAttack,45,49)AudioEngine.playEffectByID(g.soundConst.SOUND_FIGHT_START_UI)local callback=function()AudioEngine.
playEffectByID(g.soundConst.SOUND_FIGHT_SHAKE)end UIEffectUtil:delayDoCallback(self.panel,21,callback)local arr=CCArray:
create()local MotionFunc,t_motion t_motion=CCDelayTime:create(2)arr:addObject(t_motion)local myInfoGBFForce=(self.data.
myInfo and self.data.myInfo.generalBookAttrFightForce or 0)or 0 local oppoInfoGBFForce=(self.data.oppoInfo and self.data
.oppoInfo.generalBookAttrFightForce or 0)or 0 if myInfoGBFForce>0 or oppoInfoGBFForce>0 then local hideCb=function()self
.bg1:setVisible(false)self.bg2:setVisible(false)end local hideFunc=CCCallFunc:create(hideCb)arr:addObject(hideFunc)local
delayTwo=CCDelayTime:create(0.5)arr:addObject(delayTwo)local playFunc=function()self.leftEffect:setVisible(true)self.
rightEffect:setVisible(true)local effectName1,effectName2="generalBook_battle_effect_win",
"generalBook_battle_effect_fail"if myInfoGBFForce<oppoInfoGBFForce then effectName1,effectName2=
"generalBook_battle_effect_fail","generalBook_battle_effect_win"elseif myInfoGBFForce==oppoInfoGBFForce then effectName1
,effectName2="generalBook_battle_effect_ping","generalBook_battle_effect_ping"end UIEffectUtil:playArmature(effectName1,
effectName1,ccp(0,0),1,self.leftEffect)UIEffectUtil:playArmature(effectName2,effectName2,ccp(0,0),1,self.rightEffect)end
local playEff=CCCallFunc:create(playFunc)arr:addObject(playEff)local delayThree=CCDelayTime:create(1)arr:addObject(
delayThree)end MotionFunc=function()self.data.cb()end t_motion=CCCallFunc:create(MotionFunc)arr:addObject(t_motion)self:
runAction(CCSequence:create(arr))end function addHeroPicture(self,pos,htid)local pictureId=g.databaseManager.
arenaConfigReader:getOffsetPicture(htid)local pictureData=g.databaseManager.pictureOffsetReader:getPictureInfoById(
pictureId)if not pictureData or not pictureData.url then return end heroPicture=ImageView:create()heroPicture:
loadTexture(pictureData.url)heroPicture:setAnchorPoint(CCPoint(0.5,0));heroPicture:setScaleX(pictureData.scaleX)
heroPicture:setScaleY(pictureData.scaleY)heroPicture:setPosition(ccp(pictureData.x,pictureData.y))if pos==1 then if
pictureData.flip==2 then heroPicture:setFlipX(true)else heroPicture:setFlipX(false)end self.hero1:addChild(heroPicture)
else if pictureData.flip==1 then heroPicture:setFlipX(true)else heroPicture:setFlipX(false)end self.hero2:addChild(
heroPicture)end end function loadRes(self)g.assetManager:loadRes(XIANSHOU_ARMA)g.assetManager:loadRes(HUAGUANG_ARMA)g.
assetManager:loadRes(VS_ARMA)g.assetManager:loadRes(JIANGJUNLINGUP)g.assetManager:loadRes(JIANGJUNLINGDOWN)g.
assetManager:loadRes(JIANGJUNLINGPING)end function removeRes(self)g.assetManager:removeRes(XIANSHOU_ARMA)g.assetManager:
removeRes(HUAGUANG_ARMA)g.assetManager:removeRes(VS_ARMA)g.assetManager:removeRes(JIANGJUNLINGUP)g.assetManager:
removeRes(JIANGJUNLINGDOWN)g.assetManager:removeRes(JIANGJUNLINGPING)end function createInstance(options)return Layout:
create()end function dispose(self)self:removeRes()super.dispose(self)end end end,true)_R("ui/floatTips/NormalFloatTip",
function(...)module(...,_SU"BaseUI",_PS)function ctor(a,b,c,...)a:initLayout(b.label)local d=c:convertToWorldSpace(ccp(0
,0))local e=c:getAnchorPoint()local f=c:getContentSize()a:setPosition(d.x+f.width*(0.5-e.x),d.y-f.height*e.y)end
function initLayout(a,b)a.lbl=Label:create()a.lbl:setText(b)a.lbl:setFontSize(20)a.lbl:setAnchorPoint(ccp(0,1))a:
addChild(a.lbl)end end)_R("ui/floatTips/TemplateAwakeFloatTip",function(...)module(...,_SU
"floatTips.TemplateSkillFloatTip",_PS)TemplateAwakeTipsUI=_RU"commonTipsUI.TemplateAwakeTipsUI"_B(_M,"ctor",7620)
function initLayout(a,b)a._ui=TemplateAwakeTipsUI:new(b)a:addChild(a._ui)end end)_R("ui/floatTips/TemplateGemFloatTip",
function(...)module(...,_SU"BaseUI",_PS)TemplateGemItemTipsUI=_RU"commonTipsUI.TemplateGemItemTipsUI"function ctor(a,b,c
,...)a:initLayout(b.tid)local d=c:convertToWorldSpace(ccp(0,0))local e=c:getAnchorPoint()local f=c:getSize()local h=g.
config.visibleSize local i=h.width-(d.x+a._ui:getSize().width)if i>0 then i=0 end local j=d.x+i if j<0 then j=0 end
local k=d.y+f.height if k+a._ui:getSize().height>h.height then k=d.y-a._ui:getSize().height end a:setPosition(j,k)end
function initLayout(a,b)a._ui=TemplateGemItemTipsUI:new({tid=b})a:addChild(a._ui)end end)_R(
"ui/floatTips/TemplateGodAnimalSkillFloatTip",function(...)module(...,_SU"BaseUI",_PS)TemplateGodAnimalSkillTipsUI=_RU
"commonTipsUI.TemplateGodAnimalSkillTipsUI"_B(_M,"ctor",7620)function initLayout(a,b)a._ui=TemplateGodAnimalSkillTipsUI:
new(b)a:addChild(a._ui)end end)_R("ui/floatTips/TemplateHeroFloatTip",function(...)module(...,_SU"BaseUI",_PS)
TemplateHeroTipsUI=_RU"commonTipsUI.TemplateHeroTipsUI"_B(_M,"ctor",7637)function initLayout(a,b)a._ui=
TemplateHeroTipsUI:new({id=b})a:addChild(a._ui)end end)_R("ui/floatTips/TemplateItemFloatTip",function(...)module(...,
_SU"BaseUI",_PS)TemplateItemTipsUI=_RU"commonTipsUI.TemplateItemTipsUI"function ctor(a,b,c,...)a:initLayout(b.item)local
d=c:convertToWorldSpace(ccp(0,0))local e=c:getAnchorPoint()local f=c:getSize()local h=g.config.visibleSize local i=h.
width-(d.x+a._ui:getSize().width)if i>0 then i=0 end local j=d.x+i if j<0 then j=0 end local k=d.y+f.height if k+a._ui:
getSize().height>h.height then k=d.y-a._ui:getSize().height end a:setPosition(j,k)end function initLayout(a,b)a._ui=
TemplateItemTipsUI:new({item=b,isShowInfoTips=false})a:addChild(a._ui)end end)_R("ui/floatTips/TemplateMonsterFloatTip",
function(...)module(...,_SU"BaseUI",_PS)TemplateMonsterTipsUI=_RU"commonTipsUI.TemplateMonsterTipsUI"_B(_M,"ctor",7637)
function initLayout(a,b)a._ui=TemplateMonsterTipsUI:new({id=b})a:addChild(a._ui)end end)_R(
"ui/floatTips/TemplateSkillFloatTip",function(...)module(...,_SU"BaseUI",_PS)TemplateSkillTipsUI=_RU
"commonTipsUI.TemplateSkillTipsUI"_B(_M,"ctor",7620)function initLayout(a,b)a._ui=TemplateSkillTipsUI:new(b)a:addChild(a
._ui)end end)_R("ui/fullScreenTips/BaseFullScreenTips",function()return function(...)module(...,seeall("ui.BaseUI"),
package.seeall)function ctor(self,ui)super.ctor(self)self:setOutSideClose(true)self:_initLayout(ui)end function
_initLayout(self,ui)self._ui=ui ui.closeCb=self.close ui.closeCbParam=self self:addWidget(self._ui)local size=self._ui:
getSize()self._ui:setPosition(ccp((g.config.fixSize.width-size.width)*0.5,(g.config.fixSize.height-size.height)*0.5))end
function setOutSideClose(self,isClose,notShowTipImg)if isClose then if self._rootLayout then Logger.showTrace(
"这里重复添加了。。。。。。。");return end self._rootLayout=Layout:create()self._rootLayout:setSize(g.config.designSize);g.
selfAdaptationBgUtil.setLayoutScaleX(self._rootLayout)self._rootLayout:setBackGroundColorType(LAYOUT_COLOR_SOLID)self.
_rootLayout:setBackGroundColor(ccc3(0,0,0))self._rootLayout:setTouchEnabled(true)self._rootLayout:
setBackGroundColorOpacity(0.6*255)self._rootLayout:addTouchEventListener(function(sender,eventType)if eventType==
TOUCH_EVENT_ENDED then self:close()end end)self:addWidget(self._rootLayout);self._rootLayout:setZOrder(-1);if not
notShowTipImg then local tipImg=ImageView:create()tipImg:setAnchorPoint(ccp(0.5,0))tipImg:loadTexture(string.format(
"%s%s.png",g.resPathConst.PublicSource,"word/public_word_kongbai"))tipImg:setPosition(ccp(g.config.designSize.width*.5,5
))self._rootLayout:addChild(tipImg)end g.util:adapterNodePosition(self._rootLayout,false)else self:clearRootLayout()end
end function close(self)if self._ui then self._ui:dispose()end if self._ui and self._ui:getParent()then self._ui:
removeFromParentAndCleanup(true)end self._ui=nil if self:getParent()then self:removeFromParentAndCleanup(true)end if
self.dispose then self:dispose()end end function createInstance(options)local tg=TouchGroup:create()tg:setTouchPriority(
g.touchPriorityManager:getPriorityByType(g.touchPriorityManager.TIPSLAYER))return tg end end end,true)_R(
"ui/fullScreenTips/TemplateHeroFullScreenTips",function(...)module(...,_SU"fullScreenTips.BaseFullScreenTips",_PS)
TemplateHeroTipsUI=_RU"commonTipsUI.TemplateHeroTipsUI"function ctor(a,b,...)super.ctor(a,TemplateHeroTipsUI:new({hid=b.
id,isShowInfoTips=b.isShowInfoTips}))end end)_R("ui/fullScreenTips/TemplateHeroLegendFullScreenTips",function(...)
module(...,_SU"fullScreenTips.BaseFullScreenTips",_PS)TemplateHeroLegendTipsUI=_RU
"commonTipsUI.TemplateHeroLegendTipsUI"function ctor(a,b,...)super.ctor(a,TemplateHeroLegendTipsUI:new(b))end end)_R(
"ui/fullScreenTips/TemplateItemFullScreenTips",function(...)module(...,_SU"fullScreenTips.BaseFullScreenTips",_PS)
TemplateItemTipsUI=_RU"commonTipsUI.TemplateItemTipsUI"function ctor(a,b,...)super.ctor(a,TemplateItemTipsUI:new({item=b
.item,isShowInfoTips=b.isShowInfoTips,isNotOpenOtherModule=b.isNotOpenOtherModule}))end end)_R(
"ui/fullScreenTips/TemplateMonsterFullScreenTips",function(...)module(...,_SU"fullScreenTips.BaseFullScreenTips",_PS)
TemplateMonsterTipsUI=_RU"commonTipsUI.TemplateMonsterTipsUI"function ctor(a,b,...)super.ctor(a,TemplateMonsterTipsUI:
new({id=b.id}))end end)_R("ui/fullScreenTips/TemplateNormalFullScreenTips",function(...)module(...,_SU
"fullScreenTips.BaseFullScreenTips",_PS)TemplateNormalTipsUI=_RU"commonTipsUI.TemplateNormalTipsUI"function ctor(a,b,...
)super.ctor(a,TemplateNormalTipsUI:new({rewardType=b.rewardType,num=b.num}))end end)_R("ui/headIcon/headIcon",function(
...)module(...,_SU"BaseUI",_PS)HeadFrameNode=_RM"headFrame.item.HeadFrameNode"PlayerTitleIcon=_RU"PlayerTitleIcon"
normalHead_W=120 normalHead_H=120 function ctor(a)super.ctor(a)a.defaultFrame=ImageView:create()a.defaultFrame:
ignoreContentAdaptWithSize(false)a.defaultFrame:setAnchorPoint(CCPoint(0.5,0.5))a:addChild(a.defaultFrame)a.head=
ImageView:create()a.head:ignoreContentAdaptWithSize(false)a.head:setAnchorPoint(CCPoint(0.5,0.5))a.defaultFrame:
addChild(a.head)a.frame=HeadFrameNode:new()a.defaultFrame:addChild(a.frame)a.playerTitle=PlayerTitleIcon:new()a:
addChild(a.playerTitle)end _B(_M,"createInstance",239)function setData(a,b)b.fashionId=(b.fashionId and b.fashionId~=0)
and b.fashionId or 1 a.record=g.databaseManager.fashionReader:getRowById(b.fashionId)local c=g.databaseManager.
heroReader:getRowById(b.utid).init_quality local d=g.databaseManager.currentConfigReader:getHeroTypeByUtid(b.utid)if g.
SDKUtil.getAppleReviewState()then b.fashionId=(b.fashionId-1)%88+1 a.record=g.databaseManager.fashionReader:getRowById(b
.fashionId)if c>11 then c=11 end b.frameId=(b.frameId-1)%100+1 end local e=a.record.head_pic[d]local f=string.format(
"%s%s.png",g.resPathConst.Icon,e)a.head:loadTexture(f)local h=g.util:getColorBgPathByQuality(b.quality)a.defaultFrame:
loadTexture(h)a.defaultFrame:setSize(CCSizeMake(b.size,b.size))a.head:setSize(CCSizeMake(b.size,b.size))a.frame:
setHeadFrameId(b.frameId,b.size)local i={id=b.title_id,size=1}a.playerTitle:setData(i)a.playerTitle:setPosition(ccp(0,b.
size/2+10))end function getBgByQuality(a,b)local c=b or 1 if g.SDKUtil.getAppleReviewState()then if c>11 then c=11 end
end local d=g.util:getColorBgPathByQuality(c)local e=ImageView:create()e:setAnchorPoint(CCPoint(0.5,0.5))e:loadTexture(d
)e:setPosition(ccp(0,0))return e end function dispose(a)a.frame:dispose()super.dispose(a)end end)_R(
"ui/itemsTipsUI/BaseCompanionAnimalInfoTips",function(...)module(...,_SU"BasePanel",_PS)ProgressBarWithUI=_RU
"progressBar.ProgressBarWithUI"TabButtonList=_RU"TabButtonList"TAG_GUIDE=101 _panelJsonName="UI_mythicalAnimal_info"
_isFragmentMode=false _infoBtnTag=102 _infoBtnField="bt_godAnimalInfo"_posPanelNodeName="Panel_mythicalAnimal"
_posPanelField="panel_godAnimalPos"_infoPanelField="panel_godAnimal"_armatureField="godAnimalArmatrueView"_starNum=0
_nameExtraStroke=nil _panelNameKey=nil function ctor(a,b,c)super.ctor(a,b,c)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a:regNote()local d=a:_parseArgs(c)if not d then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a:
_initLayout(d)end function _parseArgs(a,b)a._isNotOpenOtherModule=b.isNotOpenOtherModule return b end _B(_M,"regNote",
3483,"removeNote",2825,"closePanel",143,"_loadAnimalData",36,"_getAnimalDbItem",7)function _getGuideDbItem(a)return a:
_getAnimalDbItem()end function _getFragmentCountAndTid(a)local b=a:_getGuideDbItem()return b.frag_count,b.id end _B(_M,
"_createStarView",7,"_createArmatureView",7,"_createGuideAdapter",7,"_createInfoAdapter",7)function _initLayout(a,b)a.
panel=g.baseJsonUI:new(a._panelJsonName)a.lb_name=a.panel:getUIByName("Label_name")a.lb_word1=a.panel:getUIByName(
"Label_word1")a.lb_class=a.panel:getUIByName("Label_pinji")a.lb_fragment=a.panel:getUIByName("Label_12")a.img_own=a.
panel:getUIByName("Image_own")a.lb_own=a.panel:getUIByName("Label_own")a.bt_guide=a.panel:getUIByName(
"Button_huoqutujing")local c=a.panel:getUIByName("Button_information")a[a._infoBtnField]=c a.panel_star=a.panel:
getUIByName("Panel_star")a[a._posPanelField]=a.panel:getUIByName(a._posPanelNodeName)if not a._isFragmentMode then a.
img_own:setVisible(false)a.lb_fragment:setVisible(false)end g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))g.util.
addLabelStroke(a.lb_own,ccc3(0x1f,0x22,0x22))a.bt_guide:setTag(a.TAG_GUIDE)c:setTag(a._infoBtnTag)a:addWidget(a.panel)a:
_loadAnimalData(b)a:setOutSideClose(false)a:setBlackBg()a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())if a._isFragmentMode then a.bar=a.ProgressBarWithUI:new(a.panel:getUIByName(
"ProgressBar_own"))end a.tabButtons=a.TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),
ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local d={}d[a.bt_guide]=
function()a:_initGuide()end d[c]=function()a:_initAttr()end a.tabButtons:setButtons(d)a.tabButtons:setDefaultSelect(c)a.
_star=a:_createStarView()a._star:regUI(a.panel_star,260)a._star:setStarNum(a._starNum)a:refresh()a:panelReady()end
function refresh(a)a:_initLeft()if a._isFragmentMode then a:_barStatus()end a:_initAttr()end function _initLeft(a)local
b=a:_getAnimalDbItem()a.lb_name:setText(b["name"])a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b[
"quality"])))if a._nameExtraStroke then g.util.addLabelStroke(a.lb_name,a._nameExtraStroke)end a.lb_class:setText(b[
"item_class"])local c=a:_createArmatureView()a[a._armatureField]=c a[a._posPanelField]:addChild(c)if b["lh_id"]then c:
addLihui(b["lh_id"])else c:addArmature(b["motion_id"])end end function _initGuide(a)a:clearPanel()if a.panel_guide==nil
then a.panel_guide=a:_createGuideAdapter()a.panel_guide:setDbItem(a:_getGuideDbItem())a:addWidget(a.panel_guide.panel)
end a.panel_guide.panel:setVisible(true)end function _initAttr(a)a:clearPanel()local b=a._infoPanelField if a[b]==nil
then a[b]=a:_createInfoAdapter()a[b]:setDbItem(a:_getAnimalDbItem())a:addWidget(a[b].panel)end a[b].panel:setVisible(
true)end _B(_M,"clearGuide",1781)function clearAttr(a)local b=a[a._infoPanelField]if b then b.panel:setVisible(false)end
end _B(_M,"clearPanel",810)function disposePanel(a)local b=a._infoPanelField if a[b]then a[b]:dispose()a[b]=nil end if a
.panel_guide then a.panel_guide:dispose()a.panel_guide=nil end end function _barStatus(a)local b,c=a:
_getFragmentCountAndTid()local d=g.mainData.bagData:getNumByTempId(c)local e=d/b if e>1 then a.bar:setPercent(100)else a
.bar:setPercent(e*100)end a.lb_own:setText(string.format("%s/%s",d,b))end _B(_M,"createTabEvent",2601,"createTabSound",
1920,"_clearSubclassRefs",2)function dispose(a)a:removeNote()a:disposePanel()a:_clearSubclassRefs()super.dispose(a)end
_B(_M,"getName",740)end)_R("ui/itemsTipsUI/BaseEquipFragmentTipsPanel",function(...)module(...,_SU"BaseUI",_PS)
TabButtonList=_RU"TabButtonList"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"copyInfoDataController=_RM(
"copy.copyPanel.CopyInfoDataController"):ins()LinkDto=_RS"link.LinkDto"_data=nil _panelJsonName=
"UI_Tips_ArmFragmentPanel"_dataOptionKey="data"_isFragmentMode=false _hasBagGuideNote=false _guideCellPoolType=
"ArmFragmentGuideCell"_guideCellClassKey="ArmFragmentGuideCell"_classLabelLangKey="zyl_bag_29"_fromBtnLangKey=
"zyl_bag_30"_infoBtnLangKey="zyl_bag_31"_toggleGuideListView=false _lazyTabInit=false _B(_M,"createInstance",239)
function ctor(a,b,...)super.ctor(a,b)a._data=b[a._dataOptionKey or"data"]a._closeCb=b.closeCb a._closeCbParam=b.
closeCbParam a._isNotOpenOtherModule=b.isNotOpenOtherModule if a._hasBagGuideNote then a:regNote()end a:_initLayout()a:
_afterInitLayout()end _B(_M,"_afterInitLayout",2,"regNote",1436,"removeNote",842)function closePanel(a)a._closeCb(a.
_closeCbParam)end function _onBindExtraWidgets(a)if not a._isFragmentMode then a.panel_own=a.panel:getUIByName(
"Panel_own")a.lb_fragment=a.panel:getUIByName("Label_des3")a.lb_percent=a.panel:getUIByName("Label_fragmentCount")if a.
lb_fragment then a.lb_fragment:setVisible(false)end if a.lb_percent then a.lb_percent:setVisible(false)end if a.
panel_own then a.panel_own:setVisible(false)end else a.lb_own=a.panel:getUIByName("Label_own")end end _B(_M,
"_initTargetItemData",2)function _initLayout(a)a.panel=g.baseJsonUI:new(a._panelJsonName)a.panel_bigIcon=a.panel:
getUIByName("Panel_bigIcon")a.panel_show=a.panel:getUIByName("Panel_show")a.listview=a.panel:getUIByName("ListView_show"
)a.listview_guide=a.panel:getUIByName("ListView_guide")a.img_name_bg=a.panel:getUIByName("Image_levelBg")a.lb_class=a.
panel:getUIByName("Label_quality")a.lb_classNum=a.panel:getUIByName("Label_qualityNum")a.bt_from=a.panel:getUIByName(
"Button_get")a.bt_info=a.panel:getUIByName("Button_fragmentDes")a.lb_quality=a.panel:getUIByName("Label_pinzhi")a.
lb_name=a.panel:getUIByName("Label_name")a.lb_class:setText(lang(a._classLabelLangKey))g.util.addLabelStroke(a.lb_class,
ccc3(0,0,0))g.util.addLabelStroke(a.lb_classNum,ccc3(0,0,0))g.util.addLabelStroke(a.lb_quality,ccc3(0,0,0))g.util.
addLabelStroke(a.lb_name,ccc3(0,0,0))a:_onBindExtraWidgets()a:addChild(a.panel)a:setSize(a.panel:getSize())a:
_initTargetItemData()a.bt_from:setTitleText(lang(a._fromBtnLangKey))a.bt_info:setTitleText(lang(a._infoBtnLangKey))a.
tabButtons=a.TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),
ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local b={}if a._lazyTabInit then b[a.bt_from]
=function()a:_initGuide()end b[a.bt_info]=function()a:_initAttr()end else b[a.bt_from]=function()a.panel_show:
setVisible(true)a.listview:setVisible(false)if a._toggleGuideListView then a.listview_guide:setVisible(true)end end b[a.
bt_info]=function()a.panel_show:setVisible(false)a.listview:setVisible(true)if a._toggleGuideListView then a.
listview_guide:setVisible(false)end end end a.tabButtons:setButtons(b)a.tabButtons:setDefaultSelect(a.bt_info)a.
_listViewAdapter=a.ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listview_guide,nil,102,2,1,420,2)a.
_listViewAdapter:regCellCreater(a.cellCreater,a)a.listview:setItemsMargin(10)if a._isFragmentMode then a.bar=a.
ProgressBarWithUI:new(a.panel:getUIByName("ProgressBar_bar"))end a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())a:refresh()end function cellCreater(a,b,c)local d=a._guideCellPoolType local e=
a._listViewAdapter:getCellByCellTypeFromPool(d)if e~=nil then return e end local f=a[a._guideCellClassKey]e=f:new()e:
setCellType(d)e:setTouch(a._isNotOpenOtherModule)return e end _B(_M,"_beforeRefresh",2)function refresh(a)a:
_beforeRefresh()a:_initBigIcon()a:_addArmBg()if a._lazyTabInit then a:_initAttr()return end if a._isFragmentMode then a:
_initGuide()a:_barStatus()a:_initAttr()else a:_initAttr()a:_initGuide()end a.panel_show:setVisible(false)a.listview:
setVisible(true)if a._toggleGuideListView then a.listview_guide:setVisible(false)end end function _barStatus(a)local b=a
._data.dbItem.frag_count local c=g.mainData.bagData:getNumByTempId(a._data.templateId)local d=c/b if d>1 then a.bar:
setPercent(100)else a.bar:setPercent(d*100)end a.lb_own:setText(string.format("%s/%s",c,b))end _B(_M,
"_getCompositeDbItem",252)function _formatQualityText(a)return string.format(lang("zyl_bag_32"),g.qualityColourConst.
getQualityNameById(a._data.dbItem.quality))end function _initBigIcon(a)local b=a._data.dbItem.quality a.lb_name:
setColor(ccc3(g.qualityColourConst.getColourByQualityId(b)))a.lb_quality:setColor(ccc3(g.qualityColourConst.
getColourByQualityId(b)))a.lb_name:setText(string.format("%s",a._data["dbItem"]["name"]))a.lb_classNum:setText(a:
_getCompositeDbItem()["item_class"])a.lb_quality:setText(a:_formatQualityText())end function _addArmBg(a)if a.armBg==nil
then a.armBg=a.BaseItemBigIcon:new()a.armBg:setItemInfo(a._data)a.armBg:playFloat()a.panel_bigIcon:addChild(a.armBg)else
a.panel_bigIcon:removeChild(a.armBg)a.armBg:dispose()a.armBg=nil a:_addArmBg()end end function checkCopyData(a,b,c)local
d=(a and a.copyInfoDataController)or copyInfoDataController if b.strongh_link then if#b.strongh_link>0 then local e=#b.
strongh_link local f=function()e=e-1 if e==0 then c()end end for g,h in ipairs(b.strongh_link)do d:
checkChapterDataReadyByCopyId(h,f,a)end else c()end else c()end end function checkStronghLink(a,b)local c=(a and a.
LinkDto)or LinkDto local d={}if b.link then for e,f in ipairs(b.link)do local h=c:new({linkType=g.linkGuideConst.
LINK_TYPE1,id=f})table.insert(d,h)end end if b.strongh_link then for i,j in ipairs(b.strongh_link)do local k=c:new({
linkType=g.linkGuideConst.LINK_TYPE2,id=j})table.insert(d,k)end end a:sortCopy(d)return d end _B(_M,"sortCopy",7014,
"_getGuideSourceDbItem",252)function _initGuide(a)if a._lazyTabInit or a._toggleGuideListView then a.panel_show:
setVisible(true)a.listview:setVisible(false)if a._toggleGuideListView then a.listview_guide:setVisible(true)end end
local b=a:_getGuideSourceDbItem()a:checkCopyData(b,function()if a._listViewAdapter then a._listViewAdapter:resetData(a:
checkStronghLink(b))end end)end function createTabEvent(a)local b={}b["Button_return"]=function()a._closeCb(a.
_closeCbParam)end return b end _B(_M,"createTabSound",1966,"_beforeDispose",2)function dispose(a)a:_beforeDispose()if a.
_hasBagGuideNote then a:removeNote()end if a._listViewAdapter then a._listViewAdapter:dispose()a._listViewAdapter=nil
end if a.armBg then a.armBg:dispose()a.armBg=nil end super.dispose(a)end end)_R("ui/itemsTipsUI/BaseEquipInfoTips",
function(...)module(...,_SU"BasePanel",_PS)BaseEquipFragmentTipsPanel=_RU"itemsTipsUI.BaseEquipFragmentTipsPanel"
TabButtonList=_RU"TabButtonList"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"BaseItemBigIcon=_RS
"itemIcon.BaseItemBigIcon"ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"TemplateItem=_RS"item.TemplateItem"
copyInfoDataController=BaseEquipFragmentTipsPanel.copyInfoDataController LinkDto=BaseEquipFragmentTipsPanel.LinkDto
checkCopyData=BaseEquipFragmentTipsPanel.checkCopyData checkStronghLink=BaseEquipFragmentTipsPanel.checkStronghLink
sortCopy=BaseEquipFragmentTipsPanel.sortCopy _isSimpleTidWrapper=false _hasBagGuideNote=true _wrapperDataKey="data"
_wrapperOutSideClose=false _panelNameKey=nil _isFragmentMode=false _panelJsonName="UI_Godarm_fragmentInfo"
_guideCellPoolType="GodFragmentGuideCell"_guideCellClassKey="GodFragmentGuideCell"function ctor(a,b,c)super.ctor(a,b,c)if type(c)~="table"or(a._isSimpleTidWrapper and not c.tid)then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end
if a._hasBagGuideNote then a:regNote()end if a._isSimpleTidWrapper then a._tid=c.tid a:_initLayout(a._tid)else a:
_parsePopArgs(c)a:_initLayout()a:playGodSound()end end function _parsePopArgs(a,b)a._isNotOpenOtherModule=b.
isNotOpenOtherModule end function regNote(a)if a._isSimpleTidWrapper then regNotification(g.noteConst.BAG_GUIDE_CLOSE,a.
close,a)elseif not hasNotification(g.noteConst.BAG_GUIDE_CLOSE,a)then regNotification(g.noteConst.BAG_GUIDE_CLOSE,a.
closePanel,a)end end function removeNote(a)if a._isSimpleTidWrapper then removeNotification(g.noteConst.BAG_GUIDE_CLOSE,
a)elseif hasNotification(g.noteConst.BAG_GUIDE_CLOSE,a)then removeNotification(g.noteConst.BAG_GUIDE_CLOSE,a)end end _B(
_M,"closePanel",143)function playGodSound(a)if a._godData then local b=a._godData["sound"]if b then a.soundId=
AudioEngine.playEffectByID(b)end end end _B(_M,"removeGodSound",2256,"_getWrappedPanelClass",7)function
_initSimpleWrapperLayout(a,b)local c=a.TemplateItem:new()c:initData(b,1)local d={closeCb=a.close,closeCbParam=a}d[a.
_wrapperDataKey]=c local e=a:_getWrappedPanelClass()local f=e:new(d)local h=f:getSize()f:setPosition(ccp((g.config.
fixSize.width-h.width)*0.5,(g.config.fixSize.height-h.height)*0.5))a:addWidget(f)if a._wrapperOutSideClose then a:
setOutSideClose(true)else a:panelReady()end end _B(_M,"_loadPopItemRecords",2,"_getDisplayRecord",50)function
_initLayout(a,b)if a._isSimpleTidWrapper then a:_initSimpleWrapperLayout(b)return end a.panel=g.baseJsonUI:new(a.
_panelJsonName)a.panel_bigIcon=a.panel:getUIByName("Panel_bigIcon")a.panel_show=a.panel:getUIByName("Panel_show")a.
panel_own=a.panel:getUIByName("Panel_own")a.listview=a.panel:getUIByName("ListView_show")a.listview_guide=a.panel:
getUIByName("ListView_guide")a.lb_class=a.panel:getUIByName("Label_quality")a.lb_classNum=a.panel:getUIByName(
"Label_qualityNum")a.bt_from=a.panel:getUIByName("Button_get")a.bt_info=a.panel:getUIByName("Button_fragmentDes")a.
lb_quality=a.panel:getUIByName("Label_pinzhi")a.lb_name=a.panel:getUIByName("Label_name")a.lb_own=a.panel:getUIByName(
"Label_own")a.lb_class:setText(lang("translate_639"))g.util.addLabelStroke(a.lb_class,ccc3(0,0,0))g.util.addLabelStroke(
a.lb_classNum,ccc3(0,0,0))g.util.addLabelStroke(a.lb_quality,ccc3(0,0,0))g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))if
not a._isFragmentMode then a.panel_own:setVisible(false)end a:addWidget(a.panel)a:_loadPopItemRecords()a.bt_from:
setTitleText(lang("translate_640"))a.bt_info:setTitleText(lang("translate_849"))a.tabButtons=a.TabButtonList:new()a.
tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,
0x20))a.tabButtons:setAllDefaultSound()local c={}c[a.bt_from]=function()a.panel_show:setVisible(true)a.listview:
setVisible(false)a.listview_guide:setVisible(true)end c[a.bt_info]=function()a.panel_show:setVisible(false)a.listview:
setVisible(true)a.listview_guide:setVisible(false)end a.tabButtons:setButtons(c)a.tabButtons:setDefaultSelect(a.bt_info)
a._listViewAdapter=a.ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listview_guide,nil,102,2,1,420,2)a.
_listViewAdapter:regCellCreater(a.cellCreater,a)a.listview:setItemsMargin(10)if a._isFragmentMode then a.bar=a.
ProgressBarWithUI:new(a.panel:getUIByName("ProgressBar_bar"))end a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())a:panelReady()a:refresh()end function cellCreater(a,b,c)local d=a.
_guideCellPoolType local e=a._listViewAdapter:getCellByCellTypeFromPool(d)if e~=nil then return e end e=a[a.
_guideCellClassKey]:new()e:setCellType(d)e:setTouch(a._isNotOpenOtherModule)return e end function refresh(a)a:
_initBigIcon()a:_addArmBg()a:_initGuide()if a._isFragmentMode then a:_barStatus()end a:_initAttr()a.panel_show:
setVisible(false)a.listview:setVisible(true)a.listview_guide:setVisible(false)end function _barStatus(a)local b=a:
_getDisplayRecord()local c=b.frag_count local d=g.mainData.bagData:getNumByTempId(b.id)local e=d/c if e>1 then a.bar:
setPercent(100)else a.bar:setPercent(e*100)end a.lb_own:setText(string.format("%s/%s",d,c))end function _initBigIcon(a)
local b=a:_getDisplayRecord()a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))a.lb_quality:
setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))a.lb_name:setText(string.format("%s",b.name))a.
lb_classNum:setText(a._godData["item_class"])a.lb_quality:setText(g.armConst.getGodArmNameByType(a._godData.godarm_class
))end function _addArmBg(a)local b=a:_getDisplayRecord()if a.armBg==nil then a.armBg=a.BaseItemBigIcon:new()a.armBg:
setTemplateId(b.id)a.armBg:playFloat()a.panel_bigIcon:addChild(a.armBg)else a.panel_bigIcon:removeChild(a.armBg)a.armBg:
dispose()a.armBg=nil a:_addArmBg()end end function _initAttr(a)a.listview:removeAllItems()local b=a.GodArmInfoItemAttr:
new()b:setDbItem(a._godData)a.listview:pushBackCustomItem(b)local c=a.GodArmInfoItemGift:new()c:setDbItem(a._godData)a.
listview:pushBackCustomItem(c)local d=a.GodArmInfoItemUnion:new()d:setDbItem(a._godData)a.listview:pushBackCustomItem(d)
end function _initGuide(a)a.panel_show:setVisible(true)a.listview:setVisible(false)a.listview_guide:setVisible(true)
local b=a:_getDisplayRecord()a:checkCopyData(b,function()if a._listViewAdapter then a._listViewAdapter:resetData(a:
checkStronghLink(b))end end)end function createTabEvent(a)local b={}b["Button_return"]=function()a:closePanel()end
return b end _B(_M,"createTabSound",1966,"_clearPopRefs",2)function dispose(a)if a._isSimpleTidWrapper then if a.
_hasBagGuideNote then a:removeNote()end super.dispose(a)return end a:removeGodSound()if a._hasBagGuideNote then a:
removeNote()end if a._listViewAdapter then a._listViewAdapter:dispose()end if a.armBg then a.armBg:dispose()a.armBg=nil
end a:_clearPopRefs()super.dispose(a)end _B(_M,"getName",740)function applyEquippedInfoMixin(a)a.createInstance=function
(a)return Layout:create()end a._addArmBg=BaseEquipFragmentTipsPanel._addArmBg a.refresh=function(a)a:_initBigIcon()a:
_addArmBg()a:_initAttr()end a.close=function(a)a._closeCb(a._closeCbParam)end end end)_R(
"ui/itemsTipsUI/arm/ArmInfoByTidPanel",function(...)module(...,_SU"itemsTipsUI.BaseEquipFragmentTipsPanel",_PS)
ArmFragmentDetailCell=_RU"itemsTipsUI.armFragment.components.ArmFragmentDetailCell"ArmDetailSuitCell=_RU
"itemsTipsUI.arm.components.ArmDetailSuitCell"ArmDetailInfoCell=_RU"itemsTipsUI.arm.components.ArmDetailInfoCell"
ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"ArmFragmentGuideCell=_RU
"itemsTipsUI.armFragment.components.ArmFragmentGuideCell"TreasureGiftPanel=_RU
"itemsTipsUI.arm.components.TreasureGiftPanel"ArmStarMasterCell=_RU"itemsTipsUI.arm.components.ArmStarMasterCell"
ArmConst=_RC"ArmConst"ArmStarGiftCell=_RU"itemsTipsUI.arm.components.ArmStarGiftCell"_panelJsonName=
"UI_Tips_ArmFragmentPanel"_isFragmentMode=false _guideCellPoolType="ArmFragmentGuideCell"_guideCellClassKey=
"ArmFragmentGuideCell"function _beforeRefresh(a)a:_setButton(a._data.tempItemType)end function _setButton(a,b)if b==g.
itemConsts.ITEM_TYPE_ARM then a.bt_info:setTitleText(lang("zyl_bag_31"))elseif b==g.itemConsts.ITEM_TYPE_TREASURE then a
.bt_info:setTitleText(lang("zyl_bag_19"))end end function _initAttr(a)if not(a._data.tempItemType==g.itemConsts.
ITEM_TYPE_TREASURE and a._data.dbItem.if_exp==1)then local b=ArmFragmentDetailCell:new()b:setData(a._data.dbItem[
"base_ids"])a.listview:pushBackCustomItem(b)local c=ArmFragmentDetailCell:new()c:setData(a._data.dbItem["grow_ids"],
lang("zyl_bag_33"))a.listview:pushBackCustomItem(c)end if a._data.dbItem.suit_id then local d,e={},0 local f=
ArmDetailSuitCell:new()local h=g.databaseManager.suitReader:getRowById(a._data.dbItem.suit_id)f:setData(a:getSuitAttr(h)
,h.suit_items,d,e)a.listview:pushBackCustomItem(f)end if#a._data.dbItem.strength_gift>0 then local i=TreasureGiftPanel:
new()i:setData(a._data.dbItem.strength_gift,lang("zyl_bag_34"),0,lang("zyl_bag_40"))a.listview:pushBackCustomItem(i)end
if#a._data.dbItem.advanced_gift>0 then local j=TreasureGiftPanel:new()j:setData(a._data.dbItem.advanced_gift,lang(
"zyl_bag_35"),0,lang("zyl_bag_38"))a.listview:pushBackCustomItem(j)end if ArmConst.isArm(a._data.dbItem["type"])and a.
_data["dbItem"]["quality"]==6 then local k=ArmStarGiftCell:new()k:setData(a._data.dbItem)a.listview:pushBackCustomItem(k
)end if ArmConst.isTreasure(a._data.dbItem["type"])and a._data["dbItem"]["quality"]==6 then local l=ArmStarGiftCell:new(
)l:setDataByTreasure(a._data.dbItem)a.listview:pushBackCustomItem(l)end if#a._data.dbItem.union_hero>0 then local m=
ArmJiBanPanel:new()local n if a._data.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE then n=lang("zyl_bag_36")elseif a.
_data.tempItemType==g.itemConsts.ITEM_TYPE_ARM then n=lang("zyl_bag_37")end m:setData(a._data.dbItem.union_hero,n)a.
listview:pushBackCustomItem(m)end if ArmConst.isArm(a._data.dbItem["type"])and a._data["dbItem"]["quality"]==6 then
local o=ArmStarMasterCell:new()o:setData(nil,5)a.listview:pushBackCustomItem(o)end local p=ArmDetailInfoCell:new()p:
setData(a._data.dbItem.des or"")a.listview:pushBackCustomItem(p)end function getSuitAttr(a,b)local c={}if b then for d,e
in ipairs(b["lock_num"])do table.insert(c,{num=e,attr=b["astAttr"..d]})end end return c end end)_R(
"ui/itemsTipsUI/arm/ArmInfoPopPanel",function(...)module(...,_SU"itemsTipsUI.BaseEquipInfoTips",_PS)ArmInfoByTidPanel=
_RU"itemsTipsUI.arm.ArmInfoByTidPanel"_isSimpleTidWrapper=true _hasBagGuideNote=true _wrapperDataKey="data"
_wrapperOutSideClose=false _panelNameKey="armInfoPopPanel"function _getWrappedPanelClass(a)return a.ArmInfoByTidPanel
end end)_R("ui/itemsTipsUI/arm/ArmInfoTips",function(...)module(...,_SU"BaseUI",_PS)ArmInfoByTidPanel=_RU
"itemsTipsUI.arm.ArmInfoByTidPanel"_innerPanelKey="ArmInfoByTidPanel"_B(_M,"createInstance",239)function ctor(a,b,...)
super.ctor(a,b)a._closeCb=b.closeCb a._closeCbParam=b.closeCbParam a._isNotOpenOtherModule=b.isNotOpenOtherModule a:
regNote()a:_initLayout(b.item)end function _initLayout(a,b)local c=a[a._innerPanelKey]a.panel=c:new({data=b,
isNotOpenOtherModule=a._isNotOpenOtherModule,closeCb=a._closeCb,closeCbParam=a._closeCbParam})a:setSize(a.panel:getSize(
))a:addChild(a.panel)end _B(_M,"regNote",1436,"removeNote",842)function closePanel(a)a._closeCb(a._closeCbParam)end
function dispose(a)if a.panel then a.panel:dispose()a.panel=nil end super.dispose(a)a:removeNote()end end)_R(
"ui/itemsTipsUI/arm/components/ArmDetailCell",function(...)module(...,_SU"BaseUI",_PS)ArmConst=_RC"ArmConst"_labelHeight
=30 _titleHeight=50 _noteHeight=nil _valueColorHex=nil ImageArr={"publicSource/word/public_word_jinglianshuxing.png",
"publicSource/word/public_word_jichushuxing.png","publicSource/word/public_word_shengxingshuxing.png",}_B(_M,
"createInstance",199,"ctor",1753)function init(a)a.panel=g.baseJsonUI:new("UI_Tips_ArmStrengthCell")a.panel_title=a.
panel:getUIByName("Panel_title")a.img_title=a.panel:getUIByName("Image_title")a.bt=a.panel:getUIByName("Button_strength"
)a.bt:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a:addChild(a.panel)a.panel:addEvent(a:createEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())end function createEvent(a)return{["Button_strength"]=function()a:selected()end
}end function createTabSound(a)return{["Button_strength"]=g.soundConst.SOUND_UI_NORMAL_CLICK}end function
setButtonStatus(a,b)a.bt:setVisible(not(b==true))end function _renderAttrRowsAndResize(a,b,c,d,e)e=e or 0 local f=#b+1
local g=f*_labelHeight+_titleHeight+e local h=0 for i=f-1,1,-1 do h=h+1 local j=a:createLabel(b[i][1],b[i][2])j:
setPosition(ccp(30,_labelHeight*(h-1)+5+e))a:addChild(j)end local k=a:createLabel(c,d,true)k:setPosition(ccp(30,
_labelHeight*(f-1)+5+e))a:addChild(k)a.panel_title:setPositionY(_labelHeight*f+5+e)a.panel:setSize(CCSizeMake(a.panel:
getSize().width,g))a:setSize(CCSizeMake(a.panel:getSize().width,g))a.bt:setPositionY((a.panel:getSize().height-a.
panel_title:getSize().height+e)/2)end function setData(a,b,c,d,e,f,g)if b==nil then return end if c==lang("zyl_bag_41")
then a.img_title:loadTexture(ImageArr[1])elseif c==lang("armRed_3")then a.img_title:loadTexture(ImageArr[3])else a.
img_title:loadTexture(ImageArr[2])end if f and g then a:setMaster(f,g)end a:_renderAttrRowsAndResize(b,d,e,a._noteHeight
)end _B(_M,"getAttr",6739)function _appendMasterRichLabel(a,b,c)local d={{["type"]=1,["text"]=b,["color"]=c,["fontSize"]
=22}}local e=g.richTextUtil:createRichTextFromTable(d,CCSize(370,0))e:setAnchorPoint(ccp(0,0))a:addChild(e)a._noteHeight
=(a._noteHeight or 0)+e:getTextHeight()+5 e:setPosition(ccp(30,a._noteHeight))end function setMaster(a,b,c)local d if c
==ArmConst.ARM_MASTER_AR or c==ArmConst.ARM_MASTER_TR then d=lang("zyl_bag_50")elseif c==ArmConst.ARM_MASTER_AP or c==
ArmConst.ARM_MASTER_TP then d=lang("zyl_bag_43")end local e=b:getMasterLevel(c)a._noteHeight=0 if e>0 then local f=g.
databaseManager.lvUpMasterReader:getMasterLevelMaxLimit(c)if e==f then a:_appendMasterRichLabel(string.format(lang(
"zyl_bag_51"),d,e,a:getAttr(c,e)),ccc3(0x42,0xcd,0x46))else a:_appendMasterRichLabel(string.format(lang("zyl_bag_51"),d,
e+1,a:getAttr(c,e+1)),ccc3(0xce,0xba,0xad))a:_appendMasterRichLabel(string.format(lang("zyl_bag_51"),d,e,a:getAttr(c,e))
,ccc3(0x42,0xcd,0x46))end else a:_appendMasterRichLabel(string.format(lang("zyl_bag_51"),d,e+1,a:getAttr(c,e+1)),ccc3(
0xce,0xba,0xad))end end function createLabel(a,b,c,d)local e=Label:create()e:setFontSize(22)e:setColor(ccc3(0xce,0xba,
0xad))e:setAnchorPoint(ccp(0,0))e:setPositionX(0)local f=Label:create()f:setFontSize(22)if a and a._valueColorMuted then
f:setColor(ccc3(0xce,0xba,0xad))else f:setColor(ccc3(0xFF,0xFF,0xFF))end f:setAnchorPoint(ccp(0,0))if d==true then e:
setText(b)f:setText(c)else e:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")f:setText(g.
databaseManager.affixReader:getShowValue(b,c))end local h=Layout:create()h:setSize(CCSizeMake(200,30))h:addChild(e)f:
setPositionX(140)h:addChild(f)return h end function setCallback(a,b)a.callback=b end function selected(a)a.callback(a.bt
:getTitleText())end function getGuideBtn(a)return a.bt end end)_R("ui/itemsTipsUI/arm/components/ArmDetailInfoCell",
function(...)module(...,_SU"BaseUI",_PS)_jsonName="UI_Tips_ArmDesCell"_B(_M,"createInstance",199,"ctor",1013)function
init(a)a.panel=g.baseJsonUI:new(a._jsonName)a.panel_title=a.panel:getUIByName("Panel_show")a.lb_desc=a.panel:
getUIByName("Label_des")a:addChild(a.panel)a:setSize(a.panel:getSize())end _B(_M,"setData",2034)end)_R(
"ui/itemsTipsUI/arm/components/ArmDetailSuitCell",function(...)module(...,_SU"BaseUI",_PS)BaseItemIcon=_RS
"itemIcon.BaseItemIcon"_labelHeight=30 _titleHeight=110 _bottomHeight=30 _B(_M,"createInstance",199,"ctor",1013)function
init(a)a.panel=g.baseJsonUI:new("UI_Tips_ArmSuitCell")a.panel_title=a.panel:getUIByName("Panel_show")a.img_slot1=a.panel
:getUIByName("Image_slot1")a.img_slot2=a.panel:getUIByName("Image_slot2")a.img_slot3=a.panel:getUIByName("Image_slot3")a
.img_slot4=a.panel:getUIByName("Image_slot4")a:addChild(a.panel)end function suitArmature(a)local b=CCArmature:create(
"taozhuanglizi1")local c=b:getAnimation()c:play("taozhuanglizi1",-1,-1,1)return b end function setData(a,b,c,d,e)local f
=e local h=d for i,j in ipairs(c)do local k=BaseItemIcon:new()k:setTemplateId(j,g.itemIconSizeTypeConst.
ITEM_ICON_TYPE_80)a["img_slot"..i]:addChild(k)if not h[j]then g.util:shader(k,1,true)else end end local l=0 for m,n in
ipairs(b)do for o,p in ipairs(n["attr"])do l=l+1 end end local q=l*_labelHeight+_titleHeight+_bottomHeight local r=q-a.
panel_title:getSize().height-10 a.panel_title:setPositionY(r)a:setSize(CCSizeMake(a.panel:getSize().width,q))a.panel:
setSize(CCSizeMake(a.panel:getSize().width,q))local s=r for t,u in ipairs(b)do local v=u["num"]local w=u["attr"]local x=
v..lang("zyl_bag_49")local y=0 for z,A in ipairs(w)do local B=Label:create()B:setFontSize(22)B:setColor(ccc3(0xce,0xba,
0xad))B:setAnchorPoint(ccp(0,0))B:setSize(CCSizeMake(390,30))if z==1 then x=x..g.databaseManager.affixReader:getRowById(
A[1])["display_name"]..": +"..g.databaseManager.affixReader:getShowValue(A[1],A[2]).."   "B:setPosition(ccp(20,s-
_labelHeight*z))else x=g.databaseManager.affixReader:getRowById(A[1])["display_name"]..": +"..g.databaseManager.
affixReader:getShowValue(A[1],A[2]).."   "B:setPosition(ccp(72,s-_labelHeight*z))end B:setText(x)a:addChild(B)if f>=v
then B:setColor(ccc3(0x42,0xcd,0x46))else B:setColor(ccc3(0xce,0xba,0xad))end y=y+1 end s=s-_labelHeight*y end end
function setDataOfCompat(a,b,c,d)local e=c local f=0 for h,i in pairs(d)do f=f+1 local j=BaseItemIcon:new()j:
setTemplateId(h,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_80)a["img_slot"..f]:addChild(j)if not i then g.util:shader(j,1,
true)end end local k={}for l,m in pairs(b)do local n=g.databaseManager.suitReader:getRowById(m)local o=("astAttr"..(l-1)
)if n[o]then table.insert(k,{suitRecord=n,num=l,attr=n[o]})end end local p=0 for q,r in ipairs(k)do for s,t in ipairs(r[
"attr"])do p=p+1 end end local u=p*_labelHeight+_titleHeight+_bottomHeight local v=u-a.panel_title:getSize().height-10 a
.panel_title:setPositionY(v)a:setSize(CCSizeMake(a.panel:getSize().width,u))a.panel:setSize(CCSizeMake(a.panel:getSize()
.width,u))local w=v for x,y in ipairs(k)do local z=y["num"]local A=y["attr"]local B=y["suitRecord"]local C=B.name..z..
lang("zyl_bag_49")local D=0 for E,F in ipairs(A)do local G=Label:create()G:setFontSize(22)G:setColor(ccc3(0xce,0xba,0xad
))G:setAnchorPoint(ccp(0,0))G:setSize(CCSizeMake(390,30))if E==1 then C=C..g.databaseManager.affixReader:getRowById(F[1]
)["display_name"]..": +"..g.databaseManager.affixReader:getShowValue(F[1],F[2]).."   "G:setPosition(ccp(20,w-
_labelHeight*E))else C=g.databaseManager.affixReader:getRowById(F[1])["display_name"]..": +"..g.databaseManager.
affixReader:getShowValue(F[1],F[2]).."   "G:setPosition(ccp(72,w-_labelHeight*E))end G:setText(C)a:addChild(G)if e>=z
then G:setColor(ccc3(0x42,0xcd,0x46))else G:setColor(ccc3(0xce,0xba,0xad))end D=D+1 end w=w-_labelHeight*D end end end)
_A("ui/itemsTipsUI/arm/components/ArmJiBanCell","game/modules/godArm/component/attr/GodArmJiBanCell")_R(
"ui/itemsTipsUI/arm/components/ArmJiBanPanel",function(...)module(...,_SU"BaseUI",_PS)ArmJiBanCell=_RU
"itemsTipsUI.arm.components.ArmJiBanCell"_cellHeight=104 _titleHeight=50 ImageArr={
"publicSource/word/public_word_baowujiban.png","publicSource/word/public_word_zhuangbeijiban.png",
"publicSource/word/public_word_peishijiban.png"}_B(_M,"createInstance",199,"ctor",1013)function init(a)a.panel=g.
baseJsonUI:new("UI_Tips_ArmJiBan")a.panel_info=a.panel:getUIByName("Panel_info")a.panel_title=a.panel:getUIByName(
"Panel_show")a.img_title=a.panel:getUIByName("Image_title")a:addChild(a.panel)end function setData(a,b,c)if b==nil then
return end if c==lang("zyl_bag_48")then a.img_title:loadTexture(ImageArr[1])elseif c==lang("zyl_bag_37")then a.img_title
:loadTexture(ImageArr[2])elseif c==lang("zyl_bag_36")then a.img_title:loadTexture(ImageArr[3])end local d=#b local e=d*
_cellHeight+_titleHeight local f=0 for g=d,1,-1 do f=f+1 local h=b[g][1]local i=b[g][2]local j=ArmJiBanCell:new()j:
setData(h,i)j:setPositionY(_cellHeight*(f-1)+5)a.panel_info:addChild(j)end a.panel_title:setPositionY(_cellHeight*d+10)a
.panel_info:setSize(CCSizeMake(a.panel_info:getSize().width,e-_titleHeight))a.panel:setSize(CCSizeMake(a.panel:getSize()
.width,e))a:setSize(CCSizeMake(a.panel:getSize().width,e))end end)_R(
"ui/itemsTipsUI/arm/components/ArmMasterGongmingCell",function(...)module(...,_SU
"itemsTipsUI.arm.components.ArmDetailCell",_PS)title_path_map={[8]="publicSource/word/public_word_refine_resonate.png",[
9]="publicSource/word/public_word_star_resonate.png",[10]="publicSource/word/public_word_star_resonate.png",[11]=
"publicSource/word/public_word_refine_resonate.png",[12]="publicSource/word/public_word_star_resonate.png",[14]=
"publicSource/word/public_word_shengjingongming.png",[15]="publicSource/word/public_word_shengjingongming.png"}
des_condition_map={[8]=lang("translate_1072"),[9]=lang("translate_1073"),[10]=lang("translate_1074"),[11]=lang(
"translate_1075"),[12]=lang("translate_1076"),[14]=lang("translate_1811"),[15]=lang("translate_1893")}function setData(a
,b,c)a.master_id=c a:setButtonStatus(true)a.img_title:loadTexture(title_path_map[c])a:setMaster(b,c)local d=_titleHeight
+a._noteHeight a.panel_title:setPositionY(a._noteHeight)a.panel:setSize(CCSizeMake(a.panel:getSize().width,d))a:setSize(
CCSizeMake(a.panel:getSize().width,d))a.bt:setPositionY((a.panel:getSize().height-a.panel_title:getSize().height+a.
_noteHeight)/2)end function setMaster(a,b,c)local d,e=0," "if(b)then d=g.mainData.heroFormationData.masterInfo:
getMasterLevel(c)end local f=des_condition_map[c]if d>0 then local h=g.databaseManager.lvUpMasterReader:
getMasterLevelMaxLimit(c)if d==h then local i=g.databaseManager.lvUpMasterReader:getMinLevel(c,d)local j={{["type"]=1,[
"text"]=string.format(lang("translate_1077"),d,a:getAttr(c,d))..string.format(des_condition_map[c],i,""),["color"]=ccc3(
0x42,0xcd,0x46),["fontSize"]=22}}local k=g.richTextUtil:createRichTextFromTable(j,CCSize(370,0))k:setAnchorPoint(ccp(0,0
))a:addChild(k)a._noteHeight=k:getTextHeight()+5 k:setPosition(ccp(30,a._noteHeight))else local l=g.databaseManager.
lvUpMasterReader:getMinLevel(c,d)local m=g.databaseManager.lvUpMasterReader:getMinLevel(c,d+1)local n={{["type"]=1,[
"text"]=string.format(lang("translate_1077"),d,a:getAttr(c,d))..string.format(des_condition_map[c],l,""),["color"]=ccc3(
0x42,0xcd,0x46),["fontSize"]=22}}local o=lang("translate_1078")..a:getNextMasterLevelArmNum(c,d)local p={{["type"]=1,[
"text"]=string.format(lang("translate_1077"),d+1,a:getAttr(c,d+1))..string.format(des_condition_map[c],m,o),["color"]=
ccc3(0xce,0xba,0xad),["fontSize"]=22}}local q=g.richTextUtil:createRichTextFromTable(n,CCSize(370,0))q:setAnchorPoint(
ccp(0,0))local r=g.richTextUtil:createRichTextFromTable(p,CCSize(370,0))r:setAnchorPoint(ccp(0,0))a:addChild(q)a:
addChild(r)a._noteHeight=r:getTextHeight()+5 r:setPosition(ccp(30,a._noteHeight))a._noteHeight=a._noteHeight+q:
getTextHeight()+5 q:setPosition(ccp(30,a._noteHeight))end else local s=g.databaseManager.lvUpMasterReader:getMinLevel(c,
1)local t=lang("translate_1078")..a:getNextMasterLevelArmNum(c,d)local u={{["type"]=1,["text"]=string.format(lang(
"translate_1077"),1,a:getAttr(c,1))..string.format(des_condition_map[c],s,t),["color"]=ccc3(0xce,0xba,0xad),["fontSize"]
=22}}local v=g.richTextUtil:createRichTextFromTable(u,CCSize(370,0))v:setAnchorPoint(ccp(0,0))a:addChild(v)a._noteHeight
=v:getTextHeight()+5 v:setPosition(ccp(30,a._noteHeight))end end function getNextMasterLevelArmNum(a,b,c)local d=g.
databaseManager.lvUpMasterReader:getMinLevel(b,c+1)local e=0 local f=0 if(b==8)then f=24 for h,i in ipairs(g.mainData.
heroFormationData["arming"])do for j=1,4 do local k=i:getArm(j)if(k and k["progress_level"]>=d)then e=e+1 end end end
elseif(b==9)then f=24 for l,m in ipairs(g.mainData.heroFormationData["arming"])do for n=1,4 do local o=m:getArm(n)if(o
and o["dbItem"]["quality"]>=6 and o["star_rank"]>=d)then e=e+1 end end end elseif(b==11)then f=12 for p,q in ipairs(g.
mainData.heroFormationData["arming"])do for r=5,6 do local s=q:getArm(r)if(s and s["progress_level"]>=d)then e=e+1 end
end end elseif(b==10)then f=12 for t,u in ipairs(g.mainData.heroFormationData["arming"])do for v=5,6 do local w=u:
getArm(v)if(w and w["dbItem"]["quality"]>=6 and w["star_level"]>=d)then e=e+1 end end end elseif(b==12)then f=6 for x,y
in ipairs(g.mainData.heroFormationData["arming"])do local z=y:getArm(7)if(z and z["dbItem"]["quality"]>=6 and z[
"star_level"]>=d)then e=e+1 end end elseif(b==14)then f=12 for A,B in ipairs(g.mainData.heroFormationData["arming"])do
for C=5,6 do local D=B:getArm(C)if(D and D["gold_rank"]>=d)then e=e+1 end end end elseif(b==15)then f=24 for E,F in
ipairs(g.mainData.heroFormationData["arming"])do for G=1,4 do local H=F:getArm(G)if(H and H["gold_rank"]>=d)then e=e+1
end end end end local I=string.format("%s/%s",e,f)return I end end)_R("ui/itemsTipsUI/arm/components/ArmRuneInfoCell",
function(...)module(...,_SU"BaseUI",_PS)ArmDetailCell=_RU"itemsTipsUI.arm.components.ArmDetailCell"createLabel=
ArmDetailCell.createLabel _titleHeight=50 _labelHeight=30 _B(_M,"createInstance",199,"ctor",1013)function init(a)a.panel
=g.baseJsonUI:new("UI_Tips_ArmDesCell")a.panelTitle=a.panel:getUIByName("Panel_show")a.imageTitle=a.panel:getUIByName(
"Image_title")a.lbDesc=a.panel:getUIByName("Label_des")a.lbDesc:setVisible(false)a.imageTitle:loadTexture(g.resPathConst
.PublicWordSource.."public_word_keyin.png")a:addChild(a.panel)a:setSize(a.panel:getSize())end function setData(a,b)local
c={}local d if b.runeId>0 then local e={}local f=g.databaseManager.runeArmReader:getRowById(b.runeId)for h,i in ipairs(f
["rune_attr_"..b.type])do e[i[1]]=(e[i[1]]or 0)+i[2]end for j,k in pairs(e)do table.insert(c,{j,math.floor(k)})end table
.sort(c,function(a,b)return a[1]<=b[1]end)d=f.rune_name else d=lang("ui_2017")end local l=0 local m=#c+1 local n=m*
_labelHeight+_titleHeight a.panelTitle:setPositionY(n-a.panelTitle:getSize().height-10)for o=m-1,1,-1 do l=l+1 local p=a
:createLabel(c[o][1],c[o][2])p:setPosition(ccp(30,_labelHeight*(l-1)+5))a:addChild(p)end local q=a:createLabel(lang(
"translate_2482"),d,true)q:setPosition(ccp(30,_labelHeight*(m-1)+5))a:addChild(q)a.panel:setSize(CCSizeMake(a.panel:
getSize().width,n))a:setSize(CCSizeMake(a.panel:getSize().width,n))end end)_R(
"ui/itemsTipsUI/arm/components/ArmRuneSuitCell",function(...)module(...,_SU"BaseUI",_PS)ArmDetailCell=_RU
"itemsTipsUI.arm.components.ArmDetailCell"createLabel=ArmDetailCell.createLabel _titleHeight=50 _labelHeight=30
_bottomHeight=10 _B(_M,"createInstance",199,"ctor",1013)function init(a)a.panel=g.baseJsonUI:new("UI_Tips_ArmDesCell")a.
panelTitle=a.panel:getUIByName("Panel_show")a.imageTitle=a.panel:getUIByName("Image_title")a.lbDesc=a.panel:getUIByName(
"Label_des")a.lbDesc:setVisible(false)a.imageTitle:loadTexture(g.resPathConst.PublicWordSource..
"public_word_keyintaozhuang.png")a:addChild(a.panel)a:setSize(a.panel:getSize())end function setData(a,b,c)local d=c.
runeSuitMap2 local e=0 local f={}for h=2,4 do local i=d[h]or 1 local j=g.databaseManager.runeArmSuitReader:getRowById(i)
table.insert(f,{num=h,attr=j["rune_suit"..h],name=j.rune_suit_name,flag=not d[h]})e=e+#j["rune_suit"..h]end local k=(e+3
)*_labelHeight+_titleHeight+_bottomHeight a.panelTitle:setPositionY(k-a.panelTitle:getSize().height-10)a:setSize(
CCSizeMake(a.panel:getSize().width,k))a.panel:setSize(CCSizeMake(a.panel:getSize().width,k))local l=(e+3)*_labelHeight+
_bottomHeight for m,n in ipairs(f)do local o=(not n["flag"])and ccc3(0x42,0xcd,0x46)or ccc3(0xce,0xba,0xad)local p=n[
"num"]..lang("translate_2481")local q=Label:create()q:setFontSize(22)q:setAnchorPoint(ccp(0,0))q:setSize(CCSizeMake(390,
30))q:setText(p..n["name"])q:setColor(o)a:addChild(q)l=l-_labelHeight q:setPosition(ccp(30,l))local r=0 for s,t in
ipairs(n["attr"])do local u=Label:create()u:setFontSize(22)u:setAnchorPoint(ccp(0,0))u:setSize(CCSizeMake(390,30))p=g.
databaseManager.affixReader:getRowById(t[1])["display_name"]..": +"..g.databaseManager.affixReader:getShowValue(t[1],t[2
]).."   "u:setPosition(ccp(130,l-_labelHeight*s))u:setText(p)u:setColor(o)a:addChild(u)r=r+1 end l=l-_labelHeight*r end
end end)_R("ui/itemsTipsUI/arm/components/ArmStarGiftCell",function(...)module(...,_SU"BaseUI",_PS)_labelHeight=30
_titleHeight=50 _B(_M,"createInstance",199,"ctor",1013,"init",5534)function _renderStarGiftList(a,b,c)a._container:
removeAllChildrenWithCleanup(true)if b==nil then return end local d=b["star_gift"]a.img_title:loadTexture(
"publicSource/word/public_word_shengxingtianfu.png")local e=0 local f=140 for h=#d,1,-1 do local i,j,k=c(d[h])local l,m
if j then l=ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))m="42cd46"else l=ccc3(g.colorConst.getRGB(g.colorConst.
color_bebebe))m="bebebe"end local n=g.databaseManager.herogiftReader:getRowById(i)local o=Label:create()o:setColor(l)o:
setFontSize(22)o:setAnchorPoint(ccp(0,1))o:setPositionX(15)a._container:addChild(o)o:setText(n.name)local p=n.des or""
local q=string.format("<tp=1,c=%s,fs=22,>%s@|",m,p)if not j then q=k..q end q="<>"..q local r,s=g.richTextUtil:
hypertextToTable(q)a._descLbl=g.richTextUtil:createRichTextFromTable(r,CCSize(a._container:getSize().width-f,0),s)a.
_descLbl:setAnchorPoint(ccp(0,0))a._container:addChild(a._descLbl)e=e+a._descLbl:getTextHeight()+5 o:setPositionY(e)a.
_descLbl:setPosition(ccp(f,e))end e=e+3 a.panel_title:setPositionY(e)local t=10 a.panel:setSize(CCSize(a.panel:getSize()
.width,e+a.panel_title:getSize().height))a:setSize(CCSize(a.panel:getSize().width,e+a.panel_title:getSize().height+t))
end function setData(a,b,c)c=c or 0 a:_renderStarGiftList(b,function(a)local b,d=a[1],a[2]return d,b<=c,string.format(
lang("armRed_12"),b)end)end function setDataByTreasure(a,b,c,d)c=c or 0 d=d or 0 a:_renderStarGiftList(b,function(a)
local b,e,f=a[1],a[2],a[3]return f,(b<=c and e<=d),string.format(lang("armRed_13"),b,e)end)end function setDataByAwake(a
,b,c,d)c=c or 0 d=d or 0 a:_renderStarGiftList(b,function(a)local b,e,f=a[1],a[2],a[3]return f,(b<=c and e<=d),string.
format(lang("armRed_15"),b,e)end)end end)_R("ui/itemsTipsUI/arm/components/ArmStarMasterCell",function(...)module(...,
_SU"itemsTipsUI.arm.components.ArmDetailCell",_PS)function setData(a,b,c)a.master_id=c a:setButtonStatus(true)a.
img_title:loadTexture("publicSource/word/public_word_hongzhuangdashi.png")a:setMaster(b,c)local d=_titleHeight+a.
_noteHeight a.panel_title:setPositionY(a._noteHeight)a.panel:setSize(CCSizeMake(a.panel:getSize().width,d))a:setSize(
CCSizeMake(a.panel:getSize().width,d))a.bt:setPositionY((a.panel:getSize().height-a.panel_title:getSize().height+a.
_noteHeight)/2)end function setMaster(a,b,c)local d,e=0," "if(b)then d=b:getMasterLevel(c)end local f=""if(a.master_id==
5)then f=lang("armMaster_54")elseif(a.master_id==6)then f=lang("armMaster_59")end if d>0 then local h=g.databaseManager.
lvUpMasterReader:getMasterLevelMaxLimit(c)if d==h then local i={{["type"]=1,["text"]=a:getAttr(c,d),["color"]=ccc3(0x42,
0xcd,0x46),["fontSize"]=22}}local j=g.richTextUtil:createRichTextFromTable(i,CCSize(370,0))j:setAnchorPoint(ccp(0,0))a:
addChild(j)a._noteHeight=j:getTextHeight()+5 j:setPosition(ccp(30,a._noteHeight))else local k={{["type"]=1,["text"]=
string.format(lang("zyl_bag_51"),e,d,a:getAttr(c,d)),["color"]=ccc3(0x42,0xcd,0x46),["fontSize"]=22}}local l=g.
databaseManager.lvUpMasterReader:getMinLevel(c,d+1)f=string.format(f,l)local m={{["type"]=1,["text"]=string.format(lang(
"zyl_bag_51"),e,d+1,a:getAttr(c,d+1)..f),["color"]=ccc3(0xce,0xba,0xad),["fontSize"]=22}}local n=g.richTextUtil:
createRichTextFromTable(k,CCSize(370,0))n:setAnchorPoint(ccp(0,0))local o=g.richTextUtil:createRichTextFromTable(m,
CCSize(370,0))o:setAnchorPoint(ccp(0,0))a:addChild(n)a:addChild(o)a._noteHeight=o:getTextHeight()+5 o:setPosition(ccp(30
,a._noteHeight))a._noteHeight=a._noteHeight+n:getTextHeight()+5 n:setPosition(ccp(30,a._noteHeight))end else local p=g.
databaseManager.lvUpMasterReader:getMinLevel(c,1)f=string.format(f,p)local q={{["type"]=1,["text"]=a:getAttr(c,1)..f,[
"color"]=ccc3(0xce,0xba,0xad),["fontSize"]=22}}local r=g.richTextUtil:createRichTextFromTable(q,CCSize(370,0))r:
setAnchorPoint(ccp(0,0))a:addChild(r)a._noteHeight=r:getTextHeight()+5 r:setPosition(ccp(30,a._noteHeight))end end end)
_R("ui/itemsTipsUI/arm/components/ArmWashInfoPanel",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"createInstance",199,
"ctor",1013)function init(a)a.panel=g.baseJsonUI:new("UI_Tips_ArmWash")a.lb_attr=a.panel:getUIByName("Label_attr")a.
lb_star=a.panel:getUIByName("Label_star")a:addChild(a.panel)a:setSize(a.panel:getSize())end function setData(a,b,c)local
d=g.databaseManager.armWashReader:getRowById(b)local e=d["star"]a.lb_attr:setText(a:getShowAttrData(d))a.lb_star:
setText(e)if c then a.lb_attr:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d["quality"])))a.lb_star:setColor(
ccc3(g.qualityColourConst.getColourByQualityId(d["quality"])))else a.lb_attr:setColor(ccc3(0xc8,0xc8,0xc8))a.lb_star:
setColor(ccc3(0xc8,0xc8,0xc8))end end function getShowAttrData(a,b)if#b["attr"]>0 then return string.format("%s+%s",b[
"name"],g.databaseManager.affixReader:getShowValue(b["attr"][1][1],b["attr"][1][2]))end if#b["per_attr"]>0 then return
string.format("%s+%s%%",b["name"],b["per_attr"][1][2]/100)end end _B(_M,"dispose",2)end)_R(
"ui/itemsTipsUI/arm/components/TreasureGiftPanel",function(...)module(...,_SU"BaseUI",_PS)_labelHeight=30 _titleHeight=
50 _jsonName="UI_Bag_TreasureTalent"_hasTitleImage=true ImageArr={"publicSource/word/public_word_qianghuatianfu.png",
"publicSource/word/public_word_jingliantianfu.png","publicSource/word/public_word_shengxingtianfu.png",}_B(_M,
"createInstance",199,"ctor",1013)function init(a)a.panel=g.baseJsonUI:new(a._jsonName)a.panel_title=a.panel:getUIByName(
"Panel_title")if a._hasTitleImage then a.img_title=a.panel:getUIByName("Image_title")end a._container=a.panel:
getUIByName("Panel_3")a:addChild(a.panel)end function _formatLockedGiftPrefix(a,b,c)return string.format(lang(
"zyl_bag_47"),b,c)end function setData(a,b,c,d,e)a._container:removeAllChildrenWithCleanup(true)local f=0 local h=140 if
b==nil then return end if a._hasTitleImage then if c==lang("zyl_bag_34")then a.img_title:loadTexture(a.ImageArr[1])
elseif c==lang("zyl_bag_35")then a.img_title:loadTexture(a.ImageArr[2])elseif c==lang("arm_35")then a.img_title:
loadTexture(a.ImageArr[3])end end for i=#b,1,-1 do local j=b[i]local k,l=j[1],j[2]local m,n if k<=d then m=ccc3(g.
colorConst.getRGB(g.colorConst.color_42cd46))n="42cd46"else m=ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe))n=
"bebebe"end local o=g.databaseManager.herogiftReader:getRowById(l)local p=Label:create()p:setColor(m)p:setFontSize(22)p:
setAnchorPoint(ccp(0,1))p:setPositionX(15)a._container:addChild(p)p:setText(o.name)local q=o.des or lang("zyl_bag_46")
local r=string.format("<tp=1,c=%s,fs=22,>%s@|",n,q)if k>d then r=a:_formatLockedGiftPrefix(k,e)..r end r="<>"..r local s
,t=g.richTextUtil:hypertextToTable(r)a._descLbl=g.richTextUtil:createRichTextFromTable(s,CCSize(a._container:getSize().
width-h,0),t)a._descLbl:setAnchorPoint(ccp(0,0))a._container:addChild(a._descLbl)f=f+a._descLbl:getTextHeight()+5 p:
setPositionY(f)a._descLbl:setPosition(ccp(h,f))end f=f+3 a.panel_title:setPositionY(f)local u=10 a.panel:setSize(CCSize(
a.panel:getSize().width,f+a.panel_title:getSize().height))a:setSize(CCSize(a.panel:getSize().width,f+a.panel_title:
getSize().height+u))end end)_R("ui/itemsTipsUI/armFragment/ArmFragmentPanel",function(...)module(...,_SU
"itemsTipsUI.BaseEquipFragmentTipsPanel",_PS)ArmItem=_RS"item.ArmItem"TreasureItem=_RS"item.TreasureItem"
ArmFragmentDetailCell=_RU"itemsTipsUI.armFragment.components.ArmFragmentDetailCell"ArmDetailSuitCell=_RU
"itemsTipsUI.arm.components.ArmDetailSuitCell"ArmDetailInfoCell=_RU"itemsTipsUI.arm.components.ArmDetailInfoCell"
ArmFragmentGuideCell=_RU"itemsTipsUI.armFragment.components.ArmFragmentGuideCell"ArmJiBanPanel=_RU
"itemsTipsUI.arm.components.ArmJiBanPanel"TreasureGiftPanel=_RU"itemsTipsUI.arm.components.TreasureGiftPanel"_armData=
nil _panelJsonName="UI_Tips_ArmFragmentPanel"_isFragmentMode=true _guideCellPoolType="ArmFragmentGuideCell"
_guideCellClassKey="ArmFragmentGuideCell"function _onBindExtraWidgets(a)super._onBindExtraWidgets(a)a.lb_armFragmentTip=
a.panel:getUIByName("Label_zhuangbei")end function _initTargetItemData(a)if a._data.tempItemType==g.itemConsts.
ITEM_TYPE_TREASUREFRAGMENT then a._armData=TreasureItem:new()elseif a._data.tempItemType==g.itemConsts.
ITEM_TYPE_FRAGMENT then a._armData=ArmItem:new()end a._armData:initDataByTid(a._data.dbItem.composit_id)end function
_getCompositeDbItem(a)return a._armData.dbItem end function _barStatus(a)super._barStatus(a)if a._data.tempItemType==g.
itemConsts.ITEM_TYPE_TREASUREFRAGMENT then a.lb_armFragmentTip:setText(lang("bag_treasure_fragment"))elseif a._data.
tempItemType==g.itemConsts.ITEM_TYPE_FRAGMENT then a.lb_armFragmentTip:setText(lang("bag_equipment_fragment"))end end
function _initBigIcon(a)super._initBigIcon(a)if a._data.tempItemType==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT then a.
bt_info:setTitleText(lang("zyl_bag_19"))elseif a._data.tempItemType==g.itemConsts.ITEM_TYPE_FRAGMENT then a.bt_info:
setTitleText(lang("zyl_bag_18"))end end function _initAttr(a)if not(a._armData.tempItemType==g.itemConsts.
ITEM_TYPE_TREASURE and a._armData.dbItem.if_exp==1)then local b=ArmFragmentDetailCell:new()b:setData(a._armData.dbItem[
"base_ids"])a.listview:pushBackCustomItem(b)local c=ArmFragmentDetailCell:new()c:setData(a._armData.dbItem["grow_ids"],
lang("zyl_bag_33"))a.listview:pushBackCustomItem(c)end if a._armData.dbItem.suit_id then local d,e=a._armData:
getCurSuit()local f=ArmDetailSuitCell:new()f:setData(a._armData:getSuitAttr(),a._armData.suit_record.suit_items,d,e)a.
listview:pushBackCustomItem(f)end if#a._armData.dbItem.strength_gift>0 then local h=TreasureGiftPanel:new()h:setData(a.
_armData.dbItem.strength_gift,lang("zyl_bag_34"),0,lang("zyl_bag_40"))a.listview:pushBackCustomItem(h)end if#a._armData.
dbItem.advanced_gift>0 then local i=TreasureGiftPanel:new()i:setData(a._armData.dbItem.advanced_gift,lang("zyl_bag_35"),
0,lang("zyl_bag_38"))a.listview:pushBackCustomItem(i)end if#a._armData.dbItem.union_hero>0 then local j=ArmJiBanPanel:
new()local k if a._armData.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE then k=lang("zyl_bag_36")elseif a._armData.
tempItemType==g.itemConsts.ITEM_TYPE_ARM then k=lang("zyl_bag_37")end j:setData(a._armData.dbItem.union_hero,k)a.
listview:pushBackCustomItem(j)end local l=ArmDetailInfoCell:new()l:setData(a._armData.dbItem.des or"")a.listview:
pushBackCustomItem(l)end end)_R("ui/itemsTipsUI/armFragment/ArmFragmentTips",function(...)module(...,_SU
"itemsTipsUI.arm.ArmInfoTips",_PS)ArmFragmentPanel=_RU"itemsTipsUI.armFragment.ArmFragmentPanel"_innerPanelKey=
"ArmFragmentPanel"end)_R("ui/itemsTipsUI/armFragment/components/ArmFragmentDetailCell",function(...)module(...,_SU
"BaseUI",_PS)_labelHeight=30 _titleHeight=50 _jsonName="UI_Tips_ArmFragmentDes"_titleNodeName="Panel_show"_valuePosX=180
_hasTitleImage=true ImageArr={"publicSource/word/public_word_meijizengjia.png",
"publicSource/word/public_word_jichushuxing.png"}_B(_M,"createInstance",199,"ctor",1013)function init(a)a.panel=g.
baseJsonUI:new(a._jsonName)a.panel_title=a.panel:getUIByName(a._titleNodeName)if a._hasTitleImage then a.img_title=a.
panel:getUIByName("Image_title")end a:addChild(a.panel)end function setData(a,b,c)if b==nil then return end if a.
_hasTitleImage then if c==lang("zyl_bag_33")then a.img_title:loadTexture(a.ImageArr[1])else a.img_title:loadTexture(a.
ImageArr[2])end end local d=#b local e=d*a._labelHeight+a._titleHeight local f=0 for h=d,1,-1 do local i,j=b[h][1],b[h][
2]f=f+1 local k=Label:create()k:setFontSize(22)k:setColor(ccc3(0xce,0xba,0xad))k:setAnchorPoint(ccp(0,0))k:setText(g.
databaseManager.affixReader:getRowById(i)["display_name"]..":")local l=Label:create()l:setFontSize(22)l:setColor(ccc3(
0xce,0xba,0xad))l:setAnchorPoint(ccp(0,0))l:setText(g.databaseManager.affixReader:getShowValue(i,j))local m=Layout:
create()m:setSize(CCSizeMake(200,30))m:addChild(k)l:setPositionX(a._valuePosX)m:setColor(ccc3(0,0,0))m:addChild(l)m:
setPosition(ccp(100,a._labelHeight*(f-1)+5))a:addChild(m)end a.panel_title:setPositionY(30*d+5)a.panel:setSize(
CCSizeMake(a.panel:getSize().width,e))a:setSize(CCSizeMake(a.panel:getSize().width,e))end end)_R(
"ui/itemsTipsUI/armFragment/components/ArmFragmentGuideCell",function(...)module(...,_SU
"itemsTipsUI.awakeFragment.components.AwakeFragmentGuideCell",_PS)_guideCellJson="UI_Tips_ArmFragmentWayCell"end)_R(
"ui/itemsTipsUI/awake/AwakeInfoByTidPanel",function(...)module(...,_SU"itemsTipsUI.BaseEquipFragmentTipsPanel",_PS)
AwakeFragmentGuideCell=_RU"itemsTipsUI.awakeFragment.components.AwakeFragmentGuideCell"AwakeDetailCell=_RU
"itemsTipsUI.awake.components.AwakeDetailCell"AwakeDetailInfoCell=_RU"itemsTipsUI.awake.components.AwakeDetailInfoCell"
AwakeArmPanel=_RU"itemsTipsUI.awake.components.AwakeArmPanel"AwakeGiftPanel=_RU
"itemsTipsUI.awake.components.AwakeGiftPanel"ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"ArmStarGiftCell=
_RU"itemsTipsUI.arm.components.ArmStarGiftCell"_panelJsonName="UI_privateTreasure_fragmentInfo"_isFragmentMode=false
_guideCellPoolType="AwakeFragmentGuideCell"_guideCellClassKey="AwakeFragmentGuideCell"_infoBtnLangKey="zyl_bag_52"
_lazyTabInit=true function _initAttr(a)a.panel_show:setVisible(false)a.listview:setVisible(true)a._listViewAdapter:
resetData({})a.listview:removeAllItems()a._baseCell=AwakeDetailCell:new()a._baseCell:setData(a._data.dbItem["base_ids"])
a.listview:pushBackCustomItem(a._baseCell)if#a._data.dbItem.exclusive_ids>0 then local b=AwakeArmPanel:new()b:setData(a.
_data.dbItem.exclusive_ids,0,false)a.listview:pushBackCustomItem(b)end if#a._data.dbItem.advanced_gift>0 then local c=
AwakeGiftPanel:new()c:setData(a._data.dbItem.advanced_gift,lang("zyl_bag_53"),0)a.listview:pushBackCustomItem(c)end if#a
._data.dbItem.union_hero>0 then local d=ArmJiBanPanel:new()d:setData(a._data.dbItem.union_hero,lang("zyl_bag_48"))a.
listview:pushBackCustomItem(d)end if a._data["dbItem"]["quality"]==6 then local e=ArmStarGiftCell:new()e:setDataByAwake(
a._data.dbItem)a.listview:pushBackCustomItem(e)end local f=AwakeDetailInfoCell:new()f:setData(a._data.dbItem.des or"")a.
listview:pushBackCustomItem(f)end end)_R("ui/itemsTipsUI/awake/AwakeInfoTips",function(...)module(...,_SU
"itemsTipsUI.arm.ArmInfoTips",_PS)AwakeInfoByTidPanel=_RU"itemsTipsUI.awake.AwakeInfoByTidPanel"_innerPanelKey=
"AwakeInfoByTidPanel"end)_R("ui/itemsTipsUI/awake/AwakePopPanel",function(...)module(...,_SU
"itemsTipsUI.BaseEquipInfoTips",_PS)AwakeInfoByTidPanel=_RU"itemsTipsUI.awake.AwakeInfoByTidPanel"_isSimpleTidWrapper=
true _hasBagGuideNote=true _wrapperDataKey="data"_wrapperOutSideClose=false _panelNameKey="awakePopPanel"function
_getWrappedPanelClass(a)return a.AwakeInfoByTidPanel end end)_R("ui/itemsTipsUI/awake/components/AwakeArmCell",function(
...)module(...,_SU"BaseUI",_PS)_B(_M,"createInstance",199,"ctor",1013)function init(a)a.panel=g.baseJsonUI:new(
"UI_privateTreasure_jiBanCell")a.img_icon=a.panel:getUIByName("Image_frame")a.lb_desc=a.panel:getUIByName("Label_des")a.
lb_name=a.panel:getUIByName("Label_name")a:addChild(a.panel)a:setSize(a.panel:getSize())end function setData(a,b,c,d)
local e=g.databaseManager.heroReader:getRowById(b)a.lb_name:setText(e.name)a.lb_name:setColor(ccc3(g.qualityColourConst.
getColourByQualityId(e.init_quality)))local f=e.awake_gift[1]local h=e.awake_gift[2]local i=g.databaseManager.
herogiftReader:getRowById(f)local j=""a.lb_desc:setColor(ccc3(0xCE,0xBA,0xAD))if h>c then j=string.format(lang(
"zyl_bag_55"),i.name,h,i.des)else j=string.format(lang("zyl_bag_56"),i.name,i.des)if d then a.lb_desc:setColor(ccc3(0x42
,0xcd,0x46))end end a.lb_desc:setText(j)a:addItemIcon(b)end _B(_M,"addItemIcon",6118)end)_R(
"ui/itemsTipsUI/awake/components/AwakeArmPanel",function(...)module(...,_SU"BaseUI",_PS)AwakeArmCell=_RU
"itemsTipsUI.awake.components.AwakeArmCell"_cellHeight=145 _titleHeight=50 _B(_M,"createInstance",199,"ctor",1013)
function init(a)a.panel=g.baseJsonUI:new("UI_privateTreasure_jiBan")a.panel_info=a.panel:getUIByName("Panel_info")a.
panel_title=a.panel:getUIByName("Panel_show")a:addChild(a.panel)end function setData(a,b,c,d)if b==nil then return end
local e=#b local f=e*_cellHeight+_titleHeight local g=0 for h=e,1,-1 do g=g+1 local i=AwakeArmCell:new()i:setData(b[h],c
,d)i:setPositionY(_cellHeight*(g-1)+5)a.panel_info:addChild(i)end a.panel_title:setPositionY(_cellHeight*e+15)a.
panel_info:setSize(CCSizeMake(a.panel_info:getSize().width,f-_titleHeight))a.panel:setSize(CCSizeMake(a.panel:getSize().
width,f))a:setSize(CCSizeMake(a.panel:getSize().width,f))end end)_R("ui/itemsTipsUI/awake/components/AwakeDetailCell",
function(...)module(...,_SU"itemsTipsUI.armFragment.components.ArmFragmentDetailCell",_PS)_jsonName=
"UI_privateTreasure_attributeBase"_titleNodeName="Panel_title"_valuePosX=140 _hasTitleImage=false end)_R(
"ui/itemsTipsUI/awake/components/AwakeDetailInfoCell",function(...)module(...,_SU
"itemsTipsUI.arm.components.ArmDetailInfoCell",_PS)_jsonName="UI_privateTreasure_des"end)_R(
"ui/itemsTipsUI/awake/components/AwakeDetailProgressCell",function(...)module(...,_SU
"itemsTipsUI.arm.components.ArmDetailCell",_PS)_valueColorMuted=true function init(a)a.panel=g.baseJsonUI:new(
"UI_privateTreasure_attributeProgress")a.panel_title=a.panel:getUIByName("Panel_title")a.bt=a.panel:getUIByName(
"Button_progress")a.bt:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.bt:setTitleText(lang("zyl_bag_57"))a:addChild(a.
panel)a.panel:addEvent(a:createEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end function createEvent(a)
return{["Button_progress"]=function()a:selected()end}end function createTabSound(a)return{["Button_progress"]=g.
soundConst.SOUND_UI_NORMAL_CLICK}end function setData(a,b,c,d)if b==nil then return end a:_renderAttrRowsAndResize(b,c,d
,0)end end)_R("ui/itemsTipsUI/awake/components/AwakeGiftPanel",function(...)module(...,_SU
"itemsTipsUI.arm.components.TreasureGiftPanel",_PS)_jsonName="UI_privateTreasure_talent"_hasTitleImage=false function
_formatLockedGiftPrefix(a,b,c)return string.format(lang("zyl_bag_58"),b)end end)_R(
"ui/itemsTipsUI/awakeFragment/AwakeFragmentPanel",function(...)module(...,_SU"itemsTipsUI.BaseEquipFragmentTipsPanel",
_PS)AwakeFragmentGuideCell=_RU"itemsTipsUI.awakeFragment.components.AwakeFragmentGuideCell"AwakeDetailCell=_RU
"itemsTipsUI.awake.components.AwakeDetailCell"AwakeDetailInfoCell=_RU"itemsTipsUI.awake.components.AwakeDetailInfoCell"
AwakeArmPanel=_RU"itemsTipsUI.awake.components.AwakeArmPanel"AwakeGiftPanel=_RU
"itemsTipsUI.awake.components.AwakeGiftPanel"AwakeItem=_RS"item.AwakeItem"_awakeData=nil _panelJsonName=
"UI_privateTreasure_fragmentInfo"_dataOptionKey="item"_isFragmentMode=true _hasBagGuideNote=true _guideCellPoolType=
"AwakeFragmentGuideCell"_guideCellClassKey="AwakeFragmentGuideCell"_infoBtnLangKey="zyl_bag_52"_toggleGuideListView=true
function _initTargetItemData(a)a._awakeData=AwakeItem:new()a._awakeData:initDataByTid(a._data.dbItem.composit_id)end
function _getCompositeDbItem(a)return a._awakeData.dbItem end function _initAttr(a)a._baseCell=AwakeDetailCell:new()a.
_baseCell:setData(a._awakeData["attrMap"])a.listview:pushBackCustomItem(a._baseCell)if#a._awakeData.dbItem.exclusive_ids
>0 then local b=AwakeArmPanel:new()b:setData(a._awakeData.dbItem.exclusive_ids,0,false)a.listview:pushBackCustomItem(b)
end if#a._awakeData.dbItem.advanced_gift>0 then local c=AwakeGiftPanel:new()c:setData(a._awakeData.dbItem.advanced_gift,
lang("zyl_bag_53"),0)a.listview:pushBackCustomItem(c)end local d=AwakeDetailInfoCell:new()d:setData(a._awakeData.dbItem.
des or"")a.listview:pushBackCustomItem(d)end end)_R("ui/itemsTipsUI/awakeFragment/components/AwakeFragmentGuideCell",
function(...)module(...,_SU"BaseGuideCell",_PS)_guideCellJson="UI_privateTreasure_fragmentGuide"function ctor(a)super.
ctor(a)a.panel=g.baseJsonUI:new(a._guideCellJson)a.img_icon=a.panel:getUIByName("Image_item")a.lb_copyName=a.panel:
getUIByName("Label_times")a.lb_title=a.panel:getUIByName("Label_title")a.img_lock=a.panel:getUIByName("Image_lock")a.
img_go=a.panel:getUIByName("Image_go")a:addChild(a.panel)a:setSize(a.panel:getSize())end end)_R(
"ui/itemsTipsUI/god/GodPopPanel",function(...)module(...,_SU"itemsTipsUI.BaseEquipInfoTips",_PS)GodArmInfoItemAttr=_RM
"godArm.component.attr.GodArmInfoItemAttr"GodArmInfoItemGift=_RM"godArm.component.attr.GodArmInfoItemGift"
GodArmInfoItemUnion=_RM"godArm.component.attr.GodArmInfoItemUnion"GodFragmentGuideCell=_RU
"itemsTipsUI.godFragment.components.GodFragmentGuideCell"_godId=nil _godData=nil _isFragmentMode=false _panelNameKey=
"godPopPanel"function _parsePopArgs(a,b)a._godId=b.godId a._isNotOpenOtherModule=b.isNotOpenOtherModule end function
_loadPopItemRecords(a)a._godData=g.itemFactory:getRecord(a._godId)end _B(_M,"_getDisplayRecord",50)end)_R(
"ui/itemsTipsUI/godAnimal/GodAnimalPanel",function(...)module(...,_SU"itemsTipsUI.BaseCompanionAnimalInfoTips",_PS)
GodAnimalGuideUIAdapter=_RM"godAnimal.component.GodAnimalGuideUIAdapter"GodAnimalInfoUIAdapter=_RM
"godAnimal.component.GodAnimalInfoUIAdapter"GodAnimalAdvanceStarView=_RM"godAnimal.component.GodAnimalAdvanceStarView"
GodAnimalArmatureView=_RM"godAnimal.component.GodAnimalArmatureView"TAG_GODANIMALINFO=102 _godAnimalId=nil
_godAnimalData=nil _panelJsonName="UI_mythicalAnimal_info"_isFragmentMode=false _infoBtnTag=TAG_GODANIMALINFO
_infoBtnField="bt_godAnimalInfo"_posPanelNodeName="Panel_mythicalAnimal"_posPanelField="panel_godAnimalPos"
_infoPanelField="panel_godAnimal"_armatureField="godAnimalArmatrueView"_starNum=0 _panelNameKey="godAnimalPanel"function
_parseArgs(a,b)a._godAnimalId=b.godAnimalId a._isNotOpenOtherModule=b.isNotOpenOtherModule return b end function
_loadAnimalData(a)a._godAnimalData=g.itemFactory:getRecord(a._godAnimalId)end function _getAnimalDbItem(a)return a.
_godAnimalData end _B(_M,"_createStarView",641,"_createArmatureView",642,"_createGuideAdapter",643,"_createInfoAdapter",
644)function _clearSubclassRefs(a)a._isNotOpenOtherModule=nil a._godAnimalData=nil end end)_R(
"ui/itemsTipsUI/godAnimalFragment/GodAnimalFragmentPanel",function(...)module(...,_SU
"itemsTipsUI.BaseCompanionAnimalInfoTips",_PS)GodAnimalGuideUIAdapter=_RM"godAnimal.component.GodAnimalGuideUIAdapter"
GodAnimalInfoUIAdapter=_RM"godAnimal.component.GodAnimalInfoUIAdapter"GodAnimalAdvanceStarView=_RM
"godAnimal.component.GodAnimalAdvanceStarView"GodAnimalArmatureView=_RM"godAnimal.component.GodAnimalArmatureView"
TAG_GODANIMALINFO=102 _godAnimalFragmentId=nil _godAnimalFragmentData=nil _panelJsonName="UI_mythicalAnimal_info"
_isFragmentMode=true _infoBtnTag=TAG_GODANIMALINFO _infoBtnField="bt_godAnimalInfo"_posPanelNodeName=
"Panel_mythicalAnimal"_posPanelField="panel_godAnimalPos"_infoPanelField="panel_godAnimal"_armatureField=
"godAnimalArmatrueView"_starNum=0 _panelNameKey="godAnimalFragmentPanel"function _parseArgs(a,b)a._godAnimalFragmentId=b
.godAnimalFragmentId a._isNotOpenOtherModule=b.isNotOpenOtherModule return b end function _loadAnimalData(a)a.
_godAnimalFragmentData=g.itemFactory:getRecord(a._godAnimalFragmentId)a._godAnimalData=g.itemFactory:getRecord(a.
_godAnimalFragmentData.composit_id)end function _getAnimalDbItem(a)return a._godAnimalData end function _getGuideDbItem(
a)return a._godAnimalFragmentData end _B(_M,"_createStarView",641,"_createArmatureView",642,"_createGuideAdapter",643,
"_createInfoAdapter",644)function _clearSubclassRefs(a)a._godAnimalFragmentId=nil a._isNotOpenOtherModule=nil a.
_godAnimalFragmentData=nil a._godAnimalData=nil end end)_R("ui/itemsTipsUI/godFragment/GodFragmentPanel",function(...)
module(...,_SU"itemsTipsUI.BaseEquipFragmentTipsPanel",_PS)GodArmInfoItemAttr=_RM
"godArm.component.attr.GodArmInfoItemAttr"GodArmInfoItemGift=_RM"godArm.component.attr.GodArmInfoItemGift"
GodArmInfoItemUnion=_RM"godArm.component.attr.GodArmInfoItemUnion"GodFragmentGuideCell=_RU
"itemsTipsUI.godFragment.components.GodFragmentGuideCell"_godData=nil _panelJsonName="UI_Godarm_fragmentInfo"
_dataOptionKey="item"_isFragmentMode=true _hasBagGuideNote=true _guideCellPoolType="GodFragmentGuideCell"
_guideCellClassKey="GodFragmentGuideCell"_classLabelLangKey="translate_639"_fromBtnLangKey="translate_640"
_infoBtnLangKey="ui_979"_toggleGuideListView=true function _afterInitLayout(a)a:playGodSound()end function playGodSound(
a)local b=a._godData["sound"]if b then a.soundId=AudioEngine.playEffectByID(b)end end _B(_M,"removeGodSound",2256)
function _onBindExtraWidgets(a)super._onBindExtraWidgets(a)a.lb_type_name=a.panel:getUIByName("Label_zhenbao")a.
lb_type_name:setText(lang("translate_848"))end function _initTargetItemData(a)a._godData=g.itemFactory:getRecord(a._data
.dbItem.composit_id)end _B(_M,"_getCompositeDbItem",50)function _formatQualityText(a)return g.armConst.
getGodArmNameByType(a._godData.godarm_class)end function _initAttr(a)a.listview:removeAllItems()local b=
GodArmInfoItemAttr:new()b:setDbItem(a._godData)a.listview:pushBackCustomItem(b)local c=GodArmInfoItemGift:new()c:
setDbItem(a._godData)a.listview:pushBackCustomItem(c)local d=GodArmInfoItemUnion:new()d:setDbItem(a._godData)a.listview:
pushBackCustomItem(d)end function _beforeDispose(a)a:removeGodSound()end end)_R(
"ui/itemsTipsUI/godFragment/GodFragmentPopPanel",function(...)module(...,_SU"itemsTipsUI.BaseEquipInfoTips",_PS)
GodArmInfoItemAttr=_RM"godArm.component.attr.GodArmInfoItemAttr"GodArmInfoItemGift=_RM
"godArm.component.attr.GodArmInfoItemGift"GodArmInfoItemUnion=_RM"godArm.component.attr.GodArmInfoItemUnion"
GodFragmentGuideCell=_RU"itemsTipsUI.godFragment.components.GodFragmentGuideCell"_godFragmentId=nil _godFragmentData=nil
_isFragmentMode=true _panelNameKey="godFragmentPopPanel"function _parsePopArgs(a,b)a._godFragmentId=b.godFragmentId a.
_isNotOpenOtherModule=b.isNotOpenOtherModule end function _loadPopItemRecords(a)a._godFragmentData=g.itemFactory:
getRecord(a._godFragmentId)a._godData=g.itemFactory:getRecord(a._godFragmentData.composit_id)end function
_getDisplayRecord(a)return a._godFragmentData end function _clearPopRefs(a)a._godFragmentId=nil a._isNotOpenOtherModule=
nil a._godFragmentData=nil a._godData=nil end end)_R("ui/itemsTipsUI/godFragment/components/GodFragmentGuideCell",
function(...)module(...,_SU"itemsTipsUI.awakeFragment.components.AwakeFragmentGuideCell",_PS)end)_R(
"ui/itemsTipsUI/hero/HeroInfoTips",function(...)module(...,_SU"BasePanel",_PS)heroDbItem=nil _panelJsonName=
"UI_Bag_heroFragmentInfoPanel"TabButtonList=_RU"TabButtonList"HeroGuidePanel=_RU
"itemsTipsUI.hero.components.HeroGuidePanel"HeroFragmentJiBanPanel=_RU
"itemsTipsUI.soul.components.HeroFragmentJiBanPanel"HeroAttrUIAdapter=_RM
"heroFormation.component.attr.HeroAttrUIAdapter"BaseCountryIcon=_RS"icon.BaseCountryIcon"BaseCareerIcon=_RS
"icon.BaseCareerIcon"TAG_HERO=101 TAG_GET=102 TAG_JIBAN=103 _B(_M,"_baseHeroCtor",1528,"_baseHeroDispose",224)function
ctor(a,b,c)if type(c)~="table"or not c.hid then super.ctor(a,b)a:close()return end a:_baseHeroCtor(b,c)a:regNote()a._hid=c.hid a._isNotOpenOtherModule=c.isNotOpenOtherModule a:_initLayout(a.
_hid)a:playHeroSound()sendNotification(g.noteConst.NOTE_RAFFLE_END_STOP_AUDIO)end function regNote(a)local b=a:
getNoteConst().BAG_GUIDE_CLOSE if not hasNotification(b,a)then regNotification(b,a.closePanel,a)end end function
removeNote(a)local b=a:getNoteConst().BAG_GUIDE_CLOSE if hasNotification(b,a)then removeNotification(b,a)end end
function _bindHeroCommonWidgets(a)a.panel=g.baseJsonUI:new(a._panelJsonName)a.panel_pos=a.panel:getUIByName(
"Panel_position")a.lb_advance=a.panel:getUIByName("Label_advance")a.lb_advanceNum=a.panel:getUIByName("Label_advanceNum"
)a.bt_get=a.panel:getUIByName("Button_get")a.bt_hero=a.panel:getUIByName("Button_hero")a.bt_jiBan=a.panel:getUIByName(
"Button_jiBan")a.lb_own=a.panel:getUIByName("Label_own")a.panel_own=a.panel:getUIByName("Panel_own")a.lb_name=a.panel:
getUIByName("Label_name")a.img_titleBg=a.panel:getUIByName("Image_talentBg")a.panel_country=a.panel:getUIByName(
"Panel_country")a.img_career=a.panel:getUIByName("Image_career")a.bt_evaluate=a.panel:getUIByName("Button_evaluate")g.
util.addLabelStroke(a.lb_advance,ccc3(0,0,0))g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))g.util.addLabelStroke(a.
lb_advanceNum,ccc3(0,0,0))g.util.addLabelStroke(a.lb_own,ccc3(0x1f,0x22,0x22))a.bt_get:setTag(TAG_GET)a.bt_hero:setTag(
TAG_HERO)a.bt_jiBan:setTag(TAG_JIBAN)a:addWidget(a.panel)a:setOutSideClose(false)a:setBlackBg()a.bt_evaluate:setVisible(
false)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end function
_setupHeroTabsAndReady(a)a.tabButtons=a.TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75
),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local b={}b[a.bt_get]=
function()a:checkJiBan()a:_initGuide()end b[a.bt_hero]=function()a:checkJiBan()a:_initAttr()end b[a.bt_jiBan]=function()
a:checkJiBan()a:_initJiBanAttr()end a.tabButtons:setButtons(b)a.tabButtons:setDefaultSelect(a.bt_hero)a:checkJiBan()a:
refresh()a:panelReady()end function _initLayout(a,b)a:_bindHeroCommonWidgets()a.heroDbItem=a:getDbManager().heroReader:
getRowById(b)a.panel_own:setVisible(false)a:_setupHeroTabsAndReady()end function checkJiBan(a)if not(#a.heroDbItem.
union_hero_id>0 or#a.heroDbItem.union_arm_id>0)then a.tabButtons:setDefaultBan({[a.bt_jiBan]=function()g.alertSuspend:
showAlert(lang("zyl_bag_59"))end})end end function refresh(a)a:_initLeft()a:_initAttr()end function createTabEvent(a)
local b={}b["Button_back"]=function()a:close()end b["Button_evaluate"]=function()end return b end _B(_M,"createTabSound"
,1920)function getDefaultSound(a)local b=a.heroDbItem["default_sound"]local c=#b if c>0 then return b[math.random(1,c)]
end return nil end function playHeroSound(a)local b=a:getDefaultSound()if b then a.soundId=AudioEngine.playEffectByID(b)
end end _B(_M,"removeHeroSound",2256)function addHeroView(a)a:removeArmature()if a.heroDbItem.lh_id and g.mainData.
configData:getConfig("hero_show_lihui")then a.armature=g.spineSpriteManager:getLihuiSprite(a.heroDbItem.lh_id)a.armature
:setScale(0.85)a.panel_pos:addChild(a.armature)else local b={type=g.modelConst.MT_NPC,motion_id=a.heroDbItem.motion_id,
npcData={},is_scale=a.heroDbItem.is_scale}a.armature=g.actionDisplayManager:getActionSprite(b)a.armature:setPosition(
ccp(a.armature:getPositionX()+15,a.armature:getPositionY()+40))a.armature:setScale(1.15)a.panel_pos:addNode(a.armature)
end end function removeArmature(a)if a.armature and not tolua.isnull(a.armature)then a.armature:dispose()a.armature:
removeFromParentAndCleanup(true)a.armature=nil end end function _initGuide(a)a:clearPanel()if a.panel_guide==nil then a.
panel_guide=a.HeroGuidePanel:new({data=a.heroDbItem,isNotOpenOtherModule=a._isNotOpenOtherModule})a:addWidget(a.
panel_guide)end a.panel_guide:setVisible(true)end function _initAttr(a)a:clearPanel()if a.panel_hero==nil then a.
panel_hero=a.HeroAttrUIAdapter:new()a.panel_hero:setHtid(a._hid,a.heroDbItem["init_quality"])a:addWidget(a.panel_hero.
panel)end a.panel_hero.panel:setVisible(true)end function _initJiBanAttr(a)a:clearPanel()if a.panel_jiban==nil then a.
panel_jiban=a.HeroFragmentJiBanPanel:new({data=a._hid})a:addWidget(a.panel_jiban)end a.panel_jiban:setVisible(true)end
function clearGuide(a)if a.panel_guide then a.panel_guide:setVisible(false)end end function clearAttr(a)if a.panel_hero
then a.panel_hero.panel:setVisible(false)end end function clearJiBanAttr(a)if a.panel_jiban then a.panel_jiban:
setVisible(false)end end function clearPanel(a)a:clearAttr()a:clearJiBanAttr()a:clearGuide()end function disposePanel(a)
if a.panel_hero then a.panel_hero.panel:removeFromParentAndCleanup(true)a.panel_hero=nil end if a.panel_jiban then a.
panel_jiban:removeFromParentAndCleanup(true)a.panel_jiban=nil end if a.panel_guide then a.panel_guide:
removeFromParentAndCleanup(true)a.panel_guide=nil end end function _initLeft(a)a.lb_name:setText(a.heroDbItem["name"])a.
lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.heroDbItem["init_quality"])))a.lb_advanceNum:setText(a
.heroDbItem.qualification)a:addHeroView()a:setCountry()a:addCareerIcon()end function setCountry(a)if a.countryIcon==nil
then a.countryIcon=a.BaseCountryIcon:new()a.countryIcon:setId(a.heroDbItem.country)a.countryIcon:setScale(0.65)a.
panel_country:addChild(a.countryIcon)else a.countryIcon:removeFromParentAndCleanup(true)end end function addCareerIcon(a
)if a.career_icon==nil then a.career_icon=a.BaseCareerIcon:new()a.career_icon:setId(a.heroDbItem.career)a.img_career:
addChild(a.career_icon)a.career_icon:setScale(0.9)else a.career_icon:removeFromParentAndCleanup(true)end end _B(_M,
"closePanel",143)function dispose(a)a:removeHeroSound()a:removeArmature()a:removeNote()a:disposePanel()a:
_baseHeroDispose()end function getName(a)return a:getPanelNameConst().heroInfoTips end end)_R(
"ui/itemsTipsUI/hero/components/HeroGuidePanel",function(...)module(...,_SU"BaseUI",_PS)BaseEquipFragmentTipsPanel=_RU
"itemsTipsUI.BaseEquipFragmentTipsPanel"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HeroFragmentGuideCell=_RU"itemsTipsUI.soul.components.HeroFragmentGuideCell"copyInfoDataController=
BaseEquipFragmentTipsPanel.copyInfoDataController LinkDto=BaseEquipFragmentTipsPanel.LinkDto checkCopyData=
BaseEquipFragmentTipsPanel.checkCopyData checkStronghLink=BaseEquipFragmentTipsPanel.checkStronghLink sortCopy=
BaseEquipFragmentTipsPanel.sortCopy _data=nil _guideCellPoolType="HeroGuideCell"_B(_M,"createInstance",239)function
ctor(a,b,...)super.ctor(a,b)a._data=b.data a._isNotOpenOtherModule=b.isNotOpenOtherModule a:_initLayout()end _B(_M,
"_getGuideDbItem",48)function _initLayout(a)a.panel=g.baseJsonUI:new("UI_Bag_heroGuidePanel")a.listview=a.panel:
getUIByName("ListView_show")a:addChild(a.panel)a:setSize(a.panel:getSize())a._listViewAdapter=a.
ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listview,nil,102,2,1,465,2)a._listViewAdapter:
regCellCreater(a.cellCreater,a)local b=a:_getGuideDbItem()a:checkCopyData(b,function()if a._listViewAdapter then a.
_listViewAdapter:resetData(a:checkStronghLink(b))end end)end function cellCreater(a,b,c)local d=a._guideCellPoolType
local e=a._listViewAdapter:getCellByCellTypeFromPool(d)if e~=nil then return e end e=a.HeroFragmentGuideCell:new()e:
setCellType(d)e:setTouch(a._isNotOpenOtherModule)return e end _B(_M,"dispose",2941)end)_R(
"ui/itemsTipsUI/item/ItemChooseCell",function(...)module(...,_SU"BaseListViewCell",_PS)BaseItemIcon=_RS
"itemIcon.BaseItemIcon"_data=nil function ctor(a)super.ctor(a)a.panel=g.baseJsonUI:new("UI_Bag_ChoosePreviewCell")a.
img_icon=a.panel:getUIByName("Image_icon")a.lb_name=a.panel:getUIByName("Label_item")a:addChild(a.panel)a.img_icon:
setVisible(false)a:setSize(a.panel:getSize())if a._isTM then g.util.addLabelStroke(a.lb_name,ccc3(0x00,0x00,0x00))end
end function setData(a,b,c)super.setData(a,b,c)a._data=b a._index=c a:addItemIcon(b)end function
_resolveChoiceNameAndQuality(a,b,c,d,e)local f=b[1]if f==g.priceTypeConst.FASHION then local h=d.fashionReader:
getRowById(b[2])return h.name,h.quality,nil elseif f==g.priceTypeConst.HERO_DRESS then local hdr=(d and d.heroDressReader)or g.databaseManager.
heroDressReader local i=hdr:getRowById(b[2])return i and c:formatHeroDressName(b[2],i.name)or"",i and i.quality or 1,nil elseif f==g.priceTypeConst.HERO_TITLE then local j=g.
databaseManager.heroTitleReader:getRowById(b[2])return j.name,j.quality,nil elseif f==g.priceTypeConst.GOLD then return
c:getPriceNameByTypeAndID(g.priceTypeConst.GOLD,0),c:getPriceQualityByTypeAndID(g.priceTypeConst.GOLD,0),nil elseif e
and f==g.priceTypeConst.CROSSTECH_COIN then return c:getPriceNameByTypeAndID(g.priceTypeConst.CROSSTECH_COIN,0),c:
getPriceQualityByTypeAndID(g.priceTypeConst.CROSSTECH_COIN,0),nil elseif f==g.priceTypeConst.SKIN
then local hdr=(d and d.heroDressReader)or g.databaseManager.heroDressReader local k=hdr:getRowById(b[2])return k and c:formatHeroDressName(b[2],k.name)or"",k and k.quality or 1,4 else local l=a.itemIcon:
getItemInfo()return l.dbItem.name,l.dbItem.quality,nil end end function addItemIcon(a,b)if a.itemIcon==nil then local c=
a:getPriceIconFactory()local d=a:getDbManager()a.itemIcon=c:createIconByTable(b,g.priceTypeConst.TYPE_5,true,g.
priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,nil,nil,true)a.itemIcon:setPosition(ccp(a.img_icon:getPositionX(),a.
img_icon:getPositionY()))a:addChild(a.itemIcon)local e,f,h=a:_resolveChoiceNameAndQuality(b,c,d,true)a.lb_name:setText(e
)if a._isTM then a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(f)))elseif h and h==4 then g.util.
addLabelStrokeHex(a.lb_name,"0b0e89",1)a.lb_name:setColor(ccc3(255,230,242))else g.util.addLabelStrokeHex(a.lb_name,
"000000",1)a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(f)))end else a:removeChild(a.itemIcon)a.
itemIcon=nil a:addItemIcon(b)end end _B(_M,"setSelected",2,"cancelSelected",2,"dispose",956)end)_R(
"ui/itemsTipsUI/item/ItemChooseCell2",function(...)module(...,_SU"itemsTipsUI.item.ItemChooseCell",_PS)BaseItemIcon=_RS
"itemIcon.BaseItemIcon"function addItemIcon(a,b)if a.itemIcon==nil then a.itemIcon=g.priceIconFactory:createIconByTable(
b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a.itemIcon:setPosition(ccp(a.img_icon:
getPositionX(),a.img_icon:getPositionY()))a:addChild(a.itemIcon)local c,d=a:_resolveChoiceNameAndQuality(b,g.
priceIconFactory,g.databaseManager,false)a.lb_name:setText(c)a.lb_name:setColor(ccc3(g.qualityColourConst.
getColourByQualityId(d)))else a:removeChild(a.itemIcon)a.itemIcon=nil a:addItemIcon(b)end end end)_R(
"ui/itemsTipsUI/item/ItemChooseTips",function(...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"ItemChooseCell=_RU"itemsTipsUI.item.ItemChooseCell"function ctor(a,b,c)super.ctor(a,b,c)if type(c)~="table"or not c.dbItem then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a:
_initLayout(c)a._item=c end function _initLayout(a,b)a.panel=g.baseJsonUI:new("UI_Bag_ItemChoosePreview")a.lb_info=a.
panel:getUIByName("Label_info")a.lb_title=a.panel:getUIByName("Label_title")a.listview=a.panel:getUIByName(
"ListView_show")a:addWidget(a.panel)a:setOutSideClose(true)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a.
_listViewAdapter:regUI(a.listview,ItemChooseCell,170,0,4,105,30)a._listViewAdapter:resetData(b.dbItem.choose)end
function dispose(a)super.dispose(a)a._item=nil end function getName(a)return g.panelNameConst.itemChooseTips end end)_R(
"ui/itemsTipsUI/item/ItemChooseTips2",function(...)module(...,_SU"itemsTipsUI.item.ItemChooseTips",_PS)ItemChooseCell2=
_RU"itemsTipsUI.item.ItemChooseCell2"function _initLayout(a,b)super._initLayout(a,b)a._listViewAdapter:regUI(a.listview,
ItemChooseCell2,170,0,4,105,30)a._listViewAdapter:resetData(b.dbItem.choose)end function getName(a)return g.
panelNameConst.itemChooseTips2 end end)_R("ui/itemsTipsUI/item/ItemPreviewTips",function(...)module(...,_SU
"itemsTipsUI.item.ItemChooseTips",_PS)_B(_M,"ctor",1528)function _initLayout(a,b)super._initLayout(a,b)a.lb_title:
setText(lang("ui_9"))a.lb_info:setVisible(false)a._listViewAdapter:resetData(b.dbItem.reward)end function getName(a)
return g.panelNameConst.itemPreviewTips end end)_R("ui/itemsTipsUI/item/ItemTips",function(...)module(...,_SU"BaseUI",
_PS)_closeCb=nil _closeCbParam=nil _B(_M,"createInstance",239,"ctor",4144,"_initLayout",7514,"createTabEvent",2978,
"createTabSound",1932,"setItemInfo",6311,"addItemIcon",6288,"dispose",224)end)_R("ui/itemsTipsUI/item/ItemViewTips",
function(...)module(...,_SU"BaseUI",_PS)ListViewWithTitleLineAdapter=_RU
"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"ItemViewTipsCell=_RU
"itemsTipsUI.item.ItemViewTipsCell"ItemViewTipsLineCell=_RU"itemsTipsUI.item.ItemViewTipsLineCell"ListViewTitleDto=_RS
"ListViewTitleDto"_B(_M,"createInstance",239,"ctor",4144)function _initLayout(a,b)a.panel=g.baseJsonUI:new(
"UI_Tips_ItemReview")a.listview=a.panel:getUIByName("ListView_show")a.lb_title=a.panel:getUIByName("Label_title")g.util.
addLabelStroke(a.lb_title,ccc3(0x42,0x1f,0x1b))a:addChild(a.panel)a._listViewAdapter=ListViewWithTitleLineAdapter:new()a
._listViewAdapter:regUI(a.listview,ItemViewTipsCell,122,ItemViewTipsLineCell,1,10,1,1,1)a:setSize(a.panel:getSize())a.
panel:setTouchEnabled(false)a._listViewAdapter:resetData(a:setDataWithLine(b.dbItem.reward))end _B(_M,"createTabEvent",
2978,"createTabSound",1932,"setDataWithLine",5240,"dispose",224)end)_R("ui/itemsTipsUI/item/ItemViewTipsCell",function(
...)module(...,_SU"BaseListViewCell",_PS)_data=nil function ctor(a)super.ctor(a)a.panel=g.baseJsonUI:new(
"UI_Tips_ItemReviewCell")a.img_icon=a.panel:getUIByName("Image_icon")a.lb_name=a.panel:getUIByName("Label_name")a.
lb_info=a.panel:getUIByName("Label_describe")a.img_icon:setVisible(false)g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))a:
addChild(a.panel)a:setSize(a.panel:getSize())end function setData(a,b,c)super.setData(a,b,c)a._data=b a:addItemIcon(b)
end function addItemIcon(a,b)if a.itemIcon==nil then a.itemIcon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.
TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a.itemIcon:setPosition(ccp(a.img_icon:getPositionX(),a.img_icon:
getPositionY()))a:addChild(a.itemIcon)local c,d,e if b[1]==g.priceTypeConst.GOLD then c=g.priceIconFactory:
getPriceNameByTypeAndID(g.priceTypeConst.GOLD,0)d=g.priceIconFactory:getPriceDesByType(g.priceTypeConst.GOLD)e=g.
priceIconFactory:getPriceQualityByTypeAndID(g.priceTypeConst.GOLD,0)else local f=a.itemIcon:getItemInfo()c=f.dbItem.name
d=f.dbItem.des e=f.dbItem.quality end a.lb_name:setText(c)a.lb_info:setText(d)a.lb_name:setColor(ccc3(g.
qualityColourConst.getColourByQualityId(e)))else a:removeChild(a.itemIcon)a.itemIcon=nil a:addItemIcon(b)end end _B(_M,
"setSelected",2,"cancelSelected",2)end)_R("ui/itemsTipsUI/item/ItemViewTipsLineCell",function(...)module(...,_SU
"listViewAdapter.listViewWithTitleLineAdapter.BaseListViewTitleCell",_PS)_data=nil function ctor(a)super.ctor(a)a.panel=
g.baseJsonUI:new("UI_Tips_ItemReviewLine")a:addChild(a.panel)a:setSize(a.panel:getSize())end function setData(a,b,c)
super.setData(a,b,c)a._data=b end end)_R("ui/itemsTipsUI/pet/PetInfoTips",function(...)module(...,_SU
"itemsTipsUI.BaseCompanionAnimalInfoTips",_PS)TAG_PETINFO=102 PetGuideUIAdapter=_RM"pet.component.PetGuideUIAdapter"
PetInfoUIAdapter=_RM"pet.component.PetInfoUIAdapter"PetArmatureView=_RM"pet.component.PetArmatureView"PetAdvanceStarView
=_RM"pet.component.PetAdvanceStarView"petDbItem=nil _panelJsonName="UI_petDetail_info"_isFragmentMode=false _infoBtnTag=
TAG_PETINFO _infoBtnField="bt_petInfo"_posPanelNodeName="Panel_pet"_posPanelField="panel_petPos"_infoPanelField=
"panel_pet"_armatureField="petArmatrueView"_starNum=1 _panelNameKey="petInfoTips"function _parseArgs(a,b)a._petId=b.
petId a._type=b.type or 1 a._isNotOpenOtherModule=b.isNotOpenOtherModule return a._petId end function _loadAnimalData(a,
b)a.petDbItem=g.databaseManager.petInfoReader:getRowById(b)end function _getAnimalDbItem(a)return a.petDbItem end
function _createStarView(a)return a.PetAdvanceStarView:new()end function _createArmatureView(a)return a.PetArmatureView:
new()end function _createGuideAdapter(a)return a.PetGuideUIAdapter:new()end function _createInfoAdapter(a)return a.
PetInfoUIAdapter:new(a._type)end end)_R("ui/itemsTipsUI/petFragment/PetFragmentTips",function(...)module(...,_SU
"itemsTipsUI.BaseCompanionAnimalInfoTips",_PS)TAG_PETINFO=102 PetGuideUIAdapter=_RM"pet.component.PetGuideUIAdapter"
PetInfoUIAdapter=_RM"pet.component.PetInfoUIAdapter"PetArmatureView=_RM"pet.component.PetArmatureView"PetAdvanceStarView
=_RM"pet.component.PetAdvanceStarView"_data=nil petDbItem=nil _panelJsonName="UI_petDetail_info"_isFragmentMode=true
_infoBtnTag=TAG_PETINFO _infoBtnField="bt_petInfo"_posPanelNodeName="Panel_pet"_posPanelField="panel_petPos"
_infoPanelField="panel_pet"_armatureField="petArmatrueView"_starNum=1 _panelNameKey="petFragmentTips"function
_parseArgs(a,b)return b end function _loadAnimalData(a,b)a._data=b.item a.petDbItem=g.databaseManager.petInfoReader:
getRowById(a._data.dbItem.composit_id)end function _getAnimalDbItem(a)return a.petDbItem end _B(_M,"_getGuideDbItem",252
)function _getFragmentCountAndTid(a)return a._data.dbItem.frag_count,a._data.templateId end function _createStarView(a)
return a.PetAdvanceStarView:new()end function _createArmatureView(a)return a.PetArmatureView:new()end function
_createGuideAdapter(a)return a.PetGuideUIAdapter:new()end function _createInfoAdapter(a)return a.PetInfoUIAdapter:new()
end end)_R("ui/itemsTipsUI/soul/HeroFragmentTips",function(...)module(...,_SU"itemsTipsUI.hero.HeroInfoTips",_PS)_data=
nil heroDbItem=nil _panelJsonName="UI_Bag_heroFragmentInfoPanel"ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
HeroFragmentGuidePanel=_RU"itemsTipsUI.soul.components.HeroFragmentGuidePanel"function ctor(a,b,c)if type(c)~="table"or not c.item then super.ctor(a,b)a:close()return end a:_baseHeroCtor(b,c)a:
regNote()a:_initLayout(c)a:playHeroSound()end function _initOwnProgress(a)a.bar=a.ProgressBarWithUI:new(a.panel:
getUIByName("ProgressBar_bar"))end function _initLayout(a,b)a:_bindHeroCommonWidgets()a._data=b.item a.
_isNotOpenOtherModule=b.isNotOpenOtherModule a.heroDbItem=a:getDbManager().heroReader:getRowById(a._data.dbItem.
composit_hero_id)a:_initOwnProgress()a:_setupHeroTabsAndReady()end function refresh(a)a:_initLeft()if not a._isTM then a
:_barStatus()end a:_initAttr()end function _initGuide(a)a:clearPanel()if a.panel_guide==nil then a.panel_guide=a.
HeroFragmentGuidePanel:new({data=a._data,isNotOpenOtherModule=a._isNotOpenOtherModule})a:addWidget(a.panel_guide)end a.
panel_guide:setVisible(true)end function _initAttr(a)a:clearPanel()if a.panel_hero==nil then a.panel_hero=a.
HeroAttrUIAdapter:new()a.panel_hero:setHtid(a._data.dbItem.composit_hero_id)a:addWidget(a.panel_hero.panel)end a.
panel_hero.panel:setVisible(true)end function _initJiBanAttr(a)a:clearPanel()if a.panel_jiban==nil then a.panel_jiban=a.
HeroFragmentJiBanPanel:new({data=a._data})a:addWidget(a.panel_jiban)end a.panel_jiban:setVisible(true)end function
_initLeft(a)a.lb_name:setText(a._data["dbItem"]["name"])a.lb_name:setColor(ccc3(g.qualityColourConst.
getColourByQualityId(a._data.dbItem.quality)))a.lb_advanceNum:setText(a.heroDbItem.qualification)a:addHeroView()a:
setCountry()a:addCareerIcon()end function _barStatus(a)local b=a.heroDbItem.frag_count local c=a:getMainData().bagData:
getNumByTempId(a._data.templateId)local d=c/b if d>1 then a.bar:setPercent(100)else a.bar:setPercent(d*100)end a.lb_own:
setText(string.format("%s/%s",c,b))end function getName(a)return a:getPanelNameConst().heroFragmentTips end end)_R(
"ui/itemsTipsUI/soul/components/HeroFragmentGuideCell",function(...)module(...,_SU"BaseGuideCell",_PS)function ctor(a)
super.ctor(a)a.panel=g.baseJsonUI:new("UI_Bag_heroGuideCell")a.img_icon=a.panel:getUIByName("Image_icon")a.lb_copyName=a
.panel:getUIByName("Label_title")a.lb_title=a.panel:getUIByName("Label_battleName")a.img_lock=a.panel:getUIByName(
"Image_lock")a.img_go=a.panel:getUIByName("Image_go")a:addChild(a.panel)a:setSize(a.panel:getSize())end end)_R(
"ui/itemsTipsUI/soul/components/HeroFragmentGuidePanel",function(...)module(...,_SU
"itemsTipsUI.hero.components.HeroGuidePanel",_PS)_guideCellPoolType="HeroFragmentGuideCell"_B(_M,"_getGuideDbItem",252)
end)_R("ui/itemsTipsUI/soul/components/HeroFragmentJiBanCell",function(...)module(...,_SU"BaseListViewCell",_PS)
BaseItemIcon=_RS"itemIcon.BaseItemIcon"BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"function ctor(a)super.ctor(a)a.panel=g.
baseJsonUI:new("UI_Bag_heroJiBanCell")a.img_icon=a.panel:getUIByName("Image_icon")a.lb_name=a.panel:getUIByName(
"Label_name")a.img_go=a.panel:getUIByName("Image_go")a.panel_des=a.panel:getUIByName("Panel_10")a:addChild(a.panel)a:
setSize(a.panel:getSize())a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end
function createTabEvent(a)local b={}b["Panel_3"]=function()a:jump()end return b end function createTabSound(a)local b={}
b["Panel_3"]=g.soundConst.SOUND_CHAT_SEND_BTN return b end function jump(a)local b=nil local c=nil if a._data.union.type
==1 then b="hero"c=a._data.hero.id local d=g.databaseManager.heroReader:getRowById(c)if d.is_show==1 then else g.
alertSuspend:showAlert(lang("zyl_bag_60"))return end else b="item"c=a._data.arm.id end g.moduleManager.open(g.
panelNameConst.bagGuidePanel,{type=b,data=c})end function setData(a,b,c)super.setData(a,b,c)a._data=b if a.lb_des==nil
then a:_init(b)else a.lb_des:removeFromParentAndCleanup(true)a.lb_des=nil a:_init(b)end end function _init(a,b)if b.
union.type==1 then a.lb_name:setText(b.hero.name)local c=g.databaseManager.heroReader:getRowById(b.hero.id)if c.is_show
==1 then a.img_go:setVisible(true)else a.img_go:setVisible(false)end else a.lb_name:setText(b.arm.name)a.img_go:
setVisible(true)end local d=b.union["des"]or""if b.union["des_name"]then d=string.gsub(d,"%[name%]",b.union["des_name"])
end local e={{["type"]=1,["text"]=string.format("[%s]",b.union.name),["color"]=ccc3(0xbf,0xa2,0x75),["fontSize"]=24},{[
"type"]=1,["text"]=d,["color"]=ccc3(0xa1,0x93,0x8a),["fontSize"]=22},}local f={}a.lb_des=g.richTextUtil:
createRichTextFromTable(e,CCSize(250,68),f)a.lb_des:setAnchorPoint(ccp(0,1))a.lb_des:setPosition(ccp(10,0))a.panel_des:
addChild(a.lb_des)a:addItemIcon(a._data)end function addItemIcon(a,b)if a.itemIcon==nil then if b.union.type==1 then a.
itemIcon=BaseHeroIcon:new()a.itemIcon:setHtid(b.hero.id,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_80)else a.itemIcon=
BaseItemIcon:new()a.itemIcon:setTemplateId(b.arm.id)end a.img_icon:addChild(a.itemIcon)else a.img_icon:removeChild(a.
itemIcon)a.itemIcon=nil a:addItemIcon(b)end end end)_R("ui/itemsTipsUI/soul/components/HeroFragmentJiBanPanel",function(
...)module(...,_SU"BaseUI",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"HeroFragmentJiBanCell=_RU
"itemsTipsUI.soul.components.HeroFragmentJiBanCell"ItemViewTipsLineCell=_RU"itemsTipsUI.item.ItemViewTipsLineCell"
ListViewTitleDto=_RS"ListViewTitleDto"_data=nil _B(_M,"createInstance",239)function ctor(a,b,...)super.ctor(a,b)a._data=
b.data a:_initLayout()end function _initLayout(a)a.panel=g.baseJsonUI:new("UI_Bag_heroJiBanPanel")a.listview=a.panel:
getUIByName("ListView_show")a:addChild(a.panel)for b=1,16 do a["lb_name"..b]=a.panel:getUIByName("Label_name"..b)a[
"lb_name"..b]:setVisible(false)end local c,d if type(a._data)=="table"then c,d=a:getData(a._data.dbItem.composit_hero_id
)else c,d=a:getData(a._data)end for e,f in ipairs(d)do if e>16 then break end a["lb_name"..e]:setText(f)a["lb_name"..e]:
setVisible(true)end a:setSize(a.panel:getSize())a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:
regUI(a.listview,HeroFragmentJiBanCell,128)a._listViewAdapter:resetData(c)end _B(_M,"setDataWithLine",5240)function
getData(a,b)local c={}local d={}a.record=g.databaseManager.heroReader:getRowById(b)a:getHeroDataByIdTb(a.record.
union_hero_id,c,d,b)a:getArmDataByIdTb(a.record.union_arm_id,c,d)return c,d end function getHeroDataByIdTb(a,b,c,d,e)for
f,h in ipairs(b)do local i=g.databaseManager.heroUnionReader:getRowById(h)for j,k in ipairs(i.use_ids)do if e~=k then
local l=g.databaseManager.heroReader:getRowById(k)table.insert(c,{union=i,hero=l})end end table.insert(d,i.name)end end
function getArmDataByIdTb(a,b,c,d)for e,f in ipairs(b)do local h=f[1]for i=2,#f do local j=f[i]local k=g.databaseManager
.heroUnionReader:getRowById(j)for l,m in ipairs(k.use_ids)do local n=g.itemFactory:getRecord(m)table.insert(c,{union=k,
arm=n})end table.insert(d,k.name)end end end end)_R("ui/itemsTipsUI/spirit/SpiritPopPanel",function(...)module(...,_SU
"BasePanel",_PS)TabButtonList=_RU"TabButtonList"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"TemplateItem=_RS
"item.TemplateItem"SpiritDetailCell=_RU"itemsTipsUI.spirit.components.SpiritDetailCell"SpiritDetailInfo=_RU
"itemsTipsUI.spirit.components.SpiritDetailInfo"ArmFragmentDetailCell=_RU
"itemsTipsUI.armFragment.components.ArmFragmentDetailCell"HeroConst=_RC"HeroConst"SpiritGoldInfo=_RM
"armGold.component.SpiritGoldAttrItem"SpiritDarkGoldInfo=_RM"armDarkGold.component.SpiritDarkGoldAttrItem"
SpiritPurpleGoldInfo=_RM"armPurpleGold.component.SpiritPurpleGoldAttrItem"function ctor(a,b,c)super.ctor(a,b,c)if type(c)~="table"or not c.tid then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._tid=c.
tid a._item=TemplateItem:new()a._item:initData(a._tid,1)a:_initLayout()end function _initLayout(a)a.panel=g.baseJsonUI:
new("UI_spirit_Info")a.lb_name=a.panel:getUIByName("Label_name")a.listview=a.panel:getUIByName("ListView_show")a.
panel_bigIcon=a.panel:getUIByName("Panel_bigIcon")a.bt_spirit=a.panel:getUIByName("Button_spirit")a.lb_type=a.panel:
getUIByName("Label_type")a.img_typeBg=a.panel:getUIByName("Image_typeBg")a:addWidget(a.panel)g.util.addLabelStroke(a.
lb_name,ccc3(0,0,0))g.util.addLabelStroke(a.lb_type,ccc3(0,0,0))a.bt_spirit:setTitleText(lang("zyl_bag_61"))a.tabButtons
=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,
0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local b={}b[a.bt_spirit]=function()a:_refresh()end a.
tabButtons:setButtons(b)a.tabButtons:setDefaultSelect(a.bt_spirit)a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())a:panelReady()a:_refresh()end function _refresh(a)a:_initBigIcon()a:_initAttr()
end function _initBigIcon(a)a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._item.dbItem.quality)))a
.lb_name:setText(string.format("%s",a._item["dbItem"]["name"]))if a.spiritBg then a.spiritBg:dispose()a.spiritBg:
removeFromParentAndCleanup(true)a.spiritBg=nil end a.spiritBg=BaseItemBigIcon:new()a.spiritBg:setItemInfo(a._item)a.
spiritBg:playFloat()a.panel_bigIcon:addChild(a.spiritBg)if a._item.dbItem.if_exp==1 then a.img_typeBg:setVisible(false)
else a.img_typeBg:setVisible(true)local b=HeroConst.spiritAffixTypeMap[a._item.dbItem["affix_type"]]a.lb_type:setText(b[
"name"])a.lb_type:setColor(g.util.getColorByString(b["color"]))end end function _initAttr(a)a.listview:removeAllItems()
if not(a._item.dbItem.if_exp==1)then local b=ArmFragmentDetailCell:new()b:setData(a._item.dbItem["base_ids"])a.listview:
pushBackCustomItem(b)local c=ArmFragmentDetailCell:new()c:setData(a._item.dbItem["grow_ids"],lang("zyl_bag_33"))a.
listview:pushBackCustomItem(c)end if a._item.dbItem.quality>=7 then local d=SpiritGoldInfo:new()d:setData(a._item)a.
listview:pushBackCustomItem(d)end if a._item.dbItem.quality>=8 then local e=SpiritDarkGoldInfo:new()e:setData(a._item)a.
listview:pushBackCustomItem(e)end if a._item.dbItem.quality>=9 then local f=SpiritPurpleGoldInfo:new()f:setData(a._item)
a.listview:pushBackCustomItem(f)end a._infoCell=SpiritDetailInfo:new()a._infoCell:setData(a._item.dbItem.des or"")a.
listview:pushBackCustomItem(a._infoCell)end _B(_M,"createTabEvent",2636,"createTabSound",1966)function dispose(a)if a.
spiritBg then a.spiritBg:dispose()a.spiritBg:removeFromParentAndCleanup(true)a.spiritBg=nil end super.dispose(a)end
function getName(a)return g.panelNameConst.spiritPopPanel end end)_R("ui/itemsTipsUI/spirit/components/SpiritDetailCell"
,function(...)module(...,_SU"BaseUI",_PS)_labelHeight=30 _titleHeight=50 _noteHeight=nil _B(_M,"createInstance",199,
"ctor",1753)function init(a)a.panel=g.baseJsonUI:new("UI_Tips_spiritStrengthCell")a.panel_title=a.panel:getUIByName(
"Panel_title")a.img_title=a.panel:getUIByName("Image_title")a.bt=a.panel:getUIByName("Button_strength")a:addChild(a.
panel)a.bt:setVisible(false)end function setBookData(a,b)a.img_title:loadTexture(string.format("%s%s.png",g.resPathConst
.PublicWordSource,"public_word_tujianshuxing"))local c=0 for d,e in pairs(b)do c=c+1 local f=a:createLabel(d,(e*100)..
"%",nil,true)f:setPosition(ccp(30,_labelHeight*(c-1)+5+a._noteHeight))a:addChild(f)end local h=c local i=h*_labelHeight+
_titleHeight+a._noteHeight a.panel_title:setPositionY(_labelHeight*h+5+a._noteHeight)a.panel:setSize(CCSizeMake(a.panel:
getSize().width,i))a:setSize(CCSizeMake(a.panel:getSize().width,i))a.bt:setPositionY((a.panel:getSize().height-a.
panel_title:getSize().height+a._noteHeight)/2)end function setData(a,b,c,d,e,f)if b==nil then return end if e then a.
img_title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,e))end local h=#b+1 local i=0 if f and
next(f)then h=h+#f for j=#f,1,-1 do i=i+1 local k=f[j][1]local l=(f[j][2]/100).."%"local m=a:createLabel(k,l,nil,true)m:
setPosition(ccp(30,_labelHeight*(i-1)+5+a._noteHeight))a:addChild(m)end end local n=h*_labelHeight+_titleHeight+a.
_noteHeight for o=#b,1,-1 do i=i+1 local p=b[o][1]local q=b[o][2]local r=a:createLabel(p,q)r:setPosition(ccp(30,
_labelHeight*(i-1)+5+a._noteHeight))a:addChild(r)end local s=a:createLabel(c,d,true)s:setPosition(ccp(30,_labelHeight*(h
-1)+5+a._noteHeight))a:addChild(s)a.panel_title:setPositionY(_labelHeight*h+5+a._noteHeight)a.panel:setSize(CCSizeMake(a
.panel:getSize().width,n))a:setSize(CCSizeMake(a.panel:getSize().width,n))a.bt:setPositionY((a.panel:getSize().height-a.
panel_title:getSize().height+a._noteHeight)/2)end function createLabel(a,b,c,d,e)local f=Label:create()f:setFontSize(22)
f:setColor(ccc3(0xce,0xba,0xad))f:setAnchorPoint(ccp(0,0))f:setPositionX(0)local h=Label:create()h:setFontSize(22)h:
setColor(ccc3(0xFF,0xFF,0xFF))h:setAnchorPoint(ccp(0,0))if d==true then f:setText(b)h:setText(c)else f:setText(g.
databaseManager.affixReader:getRowById(b)["display_name"]..":")if e then f:setText(lang("hero_spirit_19")..g.
databaseManager.affixReader:getRowById(b)["display_name"]..":")h:setText(c)else h:setText(g.databaseManager.affixReader:
getShowValue(b,c))end end local i=Layout:create()i:setSize(CCSizeMake(200,30))i:addChild(f)h:setPositionX(140)i:
addChild(h)return i end end)

_R("ui/fashionTipsUI/FashionTipsPanel",function(...)
module(... , seeall("ui.BasePanel") , package.seeall)
function ctor(self,options,arge)
super.ctor(self,options,arge) if type(arge)~="table"or not arge.fashionId then if self.abortCtor then self:abortCtor()else self._closedDuringCtor=true end return end
self.data = arge
self:initlayout()
self:setData(arge)
self:setOutSideClose(true)
end
function initlayout(self)
self._layout  = g.baseJsonUI:new("UI_Tips_Item")
self._img_icon =  self._layout:getUIByName("Image_icon")
self._lb_name =  self._layout:getUIByName("Label_name")
self._lb_own =  self._layout:getUIByName("Label_own")
self._lb_num =  self._layout:getUIByName("Label_ownNum")
self._lb_info =  self._layout:getUIByName("Label_describe")
self._lb_title = self._layout:getUIByName("Label_title")
self._lb_title:setText(lang("translate_635"))
self:addChild(self._layout)
self._layout:setTouchEnabled(false)
end
function setData(self,data)
self:setItemInfo(data)
self:addItemIcon(data)
end
function setItemInfo(self,data)
self.record = g.databaseManager.fashionReader:getRowById(data.fashionId)
self._lb_name:setText(self.record["name"])
self._lb_info:setText(self.record["intro"])
local num = 0
if g.mainData.userdata.dress_info[data.fashionId] ~= nil then
num = 1
end
self._lb_num:setText(num)
self._lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(self.record["quality"])))
end
function addItemIcon(self,data)
if self.itemIcon == nil then
self.itemIcon = g.priceIconFactory:createIconById(g.priceTypeConst.FASHION,data.fashionId,1,g.priceTypeConst.TYPE_5,false)
self._img_icon:addChild(self.itemIcon)
else
self._img_icon:removeChild(self.itemIcon)
self.itemIcon = nil
self:addItemIcon(data)
end
end
function getName(self)
return g.panelNameConst.fashionTipsPanel
end
function dispose(self)
end
end)
