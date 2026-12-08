local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RT=
_P.rt local _RC=_P.rc local _RU=_P.ru _R("game/game_TM/modules_TM/selectHero/SelectHeroInfoTips",function(...)module(...,_SU
"itemsTipsUI.hero.HeroInfoTips",_PS)_B(_M,"ctor",1528)function getName(a)return g.panelNameConst_TM.selectHeroInfoTips end
function _initLayout(a,b)a.panel=g.baseJsonUI:new("UI_timeMachine_Bag_heroFragmentInfoPanel")a.panel_pos=a.panel:getUIByName(
"Panel_position")a.lb_advance=a.panel:getUIByName("Label_advance")a.lb_advanceNum=a.panel:getUIByName("Label_advanceNum")a.
bt_get=a.panel:getUIByName("Button_get")a.bt_hero=a.panel:getUIByName("Button_hero")a.bt_jiBan=a.panel:getUIByName(
"Button_jiBan")a.lb_own=a.panel:getUIByName("Label_own")a.panel_own=a.panel:getUIByName("Panel_own")a.lb_name=a.panel:
getUIByName("Label_name")a.img_titleBg=a.panel:getUIByName("Image_talentBg")a.panel_country=a.panel:getUIByName(
"Panel_country")a.img_career=a.panel:getUIByName("Image_career")a.bt_evaluate=a.panel:getUIByName("Button_evaluate")g.util.
addLabelStroke(a.lb_advance,ccc3(0,0,0))g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))g.util.addLabelStroke(a.lb_advanceNum,
ccc3(0,0,0))g.util.addLabelStroke(a.lb_own,ccc3(0x1f,0x22,0x22))a.bt_get:setTag(TAG_GET)a.bt_hero:setTag(TAG_HERO)a.bt_jiBan:
setTag(TAG_JIBAN)a:addWidget(a.panel)a.heroDbItem=g.databaseManager_TM.heroReader:getRowById(b)a:setOutSideClose(false)a:
setBlackBg()a.panel_own:setVisible(false)a.bt_evaluate:setVisible(false)a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,
0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local c={}c[a.
bt_get]=function()a:checkJiBan()a:_initGuide()end c[a.bt_hero]=function()a:checkJiBan()a:_initAttr()end c[a.bt_jiBan]=
function()a:checkJiBan()a:_initJiBanAttr()end a.tabButtons:setButtons(c)a.tabButtons:setDefaultSelect(a.bt_hero)a:checkJiBan(
)a:refresh()a:panelReady()end end)_R("game/game_TM/modules_TM/selectHero/SelectHeroItem",function(...)module(...,_SU
"BaseListViewCell",_PS)_B(_M,"ctor",2717)function initLayout(a)if a._rootLayout then Logger.showTrace(
"这里重复添加了。。。。。。。");return end a._rootLayout=Layout:create()a._rootLayout:setSize(CCSize(300,350))a
._rootLayout:setBackGroundColorType(LAYOUT_COLOR_SOLID)a._rootLayout:setBackGroundColor(ccc3(0,0,0))a._rootLayout:
setTouchEnabled(true)a._rootLayout:setBackGroundColorOpacity(0)a._rootLayout:setAnchorPoint(ccp(0.5,0))a._rootLayout:
addTouchEventListener(function(b,c)if c==TOUCH_EVENT_BEGAN then else if c==TOUCH_EVENT_ENDED then a:clickHandler()elseif c==
TOUCH_EVENT_CANCELED then end end end)a:addChild(a._rootLayout);g.util:adapterNodePosition(a._rootLayout,false)local b={}b.
type=g.modelConst.MT_NORMALEFFECT b.motion_id="zhujiemian_renwufazhenTX"b.path="main/"a.effect=g.actionDisplayManager:
getActionSprite(b)a.effect:setAnchorPoint(ccp(0.5,0.5))a:addNode(a.effect,-5)a.effect:play()a.effect:setVisible(false)a:
initUserNamePanel()end _B(_M,"initfazhen",2,"initUserNamePanel",7858,"creatLabel",6177,"setLabelStroke",1194)function
showUserInfo(a,b)local c=b["level"]a:setName()end function setName(a)if a.heroInfo then local b=a.heroInfo["name"]a.lb_name:
setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.heroInfo["init_quality"])))a.lb_name2:setColor(ccc3(g.
qualityColourConst.getColourByQualityId(a.heroInfo["init_quality"])))a.lb_name:setText(b)a.lb_name2:setText(b)g.util.
addLabelStrokeHex(a.lb_name,"000000")g.util.addLabelStrokeHex(a.lb_name2,"000000")a.img_bg:setSize(CCSizeMake(34,160))end end
function clickHandler(a)if a.isMove then return end g.moduleManager.open(g.panelNameConst_TM.selectHeroInfoTips,{hid=a.
heroInfo.id})end function setData(a,b,c)a.panel_name:setVisible(false)a.panel_name2:setVisible(false)a._rootLayout:setSize(
CCSize(300,350))a.index=b["index"]a.heroInfo=b["heroInfo"]a:removeHeroView()if b["heroInfo"]then a:addHeroView()end end
function clearData(a)a.index=nil a.heroInfo=nil a:removeHeroView()a.effect:setVisible(false)if a.fazhen then a.fazhen:
setVisible(true)end a.panel_name:setVisible(false)a.panel_name2:setVisible(false)a.isMove=false if a.removePlusIcon then a:
removePlusIcon()end end function addHeroView(a)if(a.heroInfo)then a:showUserInfo(a.heroInfo)if(a.heroInfo["lh_id"])then a:
addLihuiSprite()a.effect:setVisible(a.heroInfo["halo"]==1)else a:addArmature()end a.panel_name2:setVisible(false)a.panel_name
:setVisible(true)end end function addLihuiSprite(a)if tonumber(a.heroInfo["lihui_background"])==1 then a.armature=g.
spineSpriteManager:getLihuiSprite(a.heroInfo["lh_id"])else a.armature=g.spineSpriteManager:getLihuiSpineSprite(a.heroInfo[
"lh_id"])end a:addChild(a.armature)local b=a.heroInfo["lihui_offset"]a.armature:setPosition(ccp(b[1],b[2]))a.armature:
setScale(0.7)end _B(_M,"addArmature",2,"clearArmatureRes",2556,"newHero",7463,"removeHeroView",5156)function
startMove_RotateList(a)a.isMove=true end function moveEnd_RotateList(a)a.isMove=false end _B(_M,"stopEffectSound",2225,
"dispose",224)end)_R("game/game_TM/modules_TM/selectHero/SelectHeroPanel",function()return function(...)module(...,seeall(
"ui.BasePanel"),package.seeall)local TMContext=require("core.TMContext")SelectHeroProxy=require(
"game.game_TM.modules_TM.selectHero.SelectHeroProxy")BaseRotateList=require("ui.rotateList.BaseRotateList")selectHeroItem=
require("game.game_TM.modules_TM.selectHero.SelectHeroItem")LinkTargetTypeConst=require("game.consts.LinkTargetTypeConst")
function ctor(self,options)super.ctor(self,options)self.proxy=SelectHeroProxy:ins()self.heroTable={}self.selectedIndex=1 self
.dbdata=g.festivalManager:getDb(g.festivalConst.ACTIVITY_TIME_MACHINE):getRowById(1)self:dataReady()end function dataReady(
self)self.uname=nil self.panel=g.baseJsonUI:new("UI_timeMachine_selectHero")self:addWidget(self.panel)self.Button_left=self.
panel:getUIByName("Button_left")self.Button_right=self.panel:getUIByName("Button_right")self.Panel_lh=self.panel:getUIByName(
"Panel_lh")self.panel:addEvent(self:createHeadEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())self:
initRotateList()end function createTabSound(self)local tab={}tab["Button_left"]=g.soundConst.SOUND_CREATEUSER_GENDER tab[
"Button_right"]=g.soundConst.SOUND_CREATEUSER_GENDER tab["Button_select"]=g.soundConst.SOUND_LOGIN_LOGIN tab["Button_exit"]=g
.soundConst.SOUND_LOGIN_LOGIN return tab end function createHeadEvent(self)local tab={}tab["Button_left"]=function()self:
clickHero1()end tab["Button_right"]=function()self:clickHero2()end tab["Button_exit"]=function()self:_exitTMIfNonTMScene()self:close()
end tab["Button_select"]=function()self:selectHero()end return tab end function selectHero(self)local cbFun=function(ret)if
ret=="err"or(type(ret)=="table"and(ret.ret=="err"or ret.ret=="error"))then return end TMContext.exit()self:close()require(
"game.game_TM.TM.EnTimeMachineProxy"):ins():openTMMainScene()end self.selectedIndex=self._listItemAdapter:getSelectedIndex()
local htid=self.dbdata["Choose_hero"][self.selectedIndex]self.proxy:createUser(htid,cbFun)end function clickHero1(self)self.
selectedIndex=self.selectedIndex+1 if self.selectedIndex>4 then self.selectedIndex=1 end local scrollToIndexEndCb=function(
)print("结束",self.selectedIndex)end self._listItemAdapter:jumpToIndex(self.selectedIndex,scrollToIndexEndCb)end function
clickHero2(self)self.selectedIndex=self.selectedIndex-1 if self.selectedIndex<1 then self.selectedIndex=4 end local
scrollToIndexEndCb=function()print("结束",self.selectedIndex)end self._listItemAdapter:jumpToIndex(self.selectedIndex,
scrollToIndexEndCb)end function initRotateList(self)local leng=4 self._listItemAdapter=BaseRotateList:new(self:
getTouchPriority()-100,{200,120,500,500})self._listItemAdapter:setPerspective(35)self.Panel_lh:addChild(self._listItemAdapter
)local round={568,220}self._listItemAdapter:setPosition(ccp(round[1],round[2]))local scale={0.25,1.1}self._listItemAdapter:
setScrollingScale(scale[1],scale[2])self._listItemAdapter:setScrollingReSpeed(10)self._listItemAdapter:
setScrollingMoveMultipleAngle(true)self._listItemAdapter:setIsCirculation(true)self._listItemAdapter:setVisibleAngle(0,0,180,
180)local touming={0.7,1}self._listItemAdapter:setMinAndMaxAlpha(touming[1],touming[2])self._listItemAdapter:regCb(self.
_moveCb,self,self._moveEndCb,self)local round_leng={400,95}self._listItemAdapter:regUI(selectHeroItem,360/leng,round_leng[1],
round_leng[2])self:initAllHeroInfo()end function initAllHeroInfo(self)local len=4 local sort=self.dbdata["Choose_hero"]for i=
1,len do local heroInfo=g.databaseManager_TM.heroReader:getInfoById(sort[i])local data={index=sort[i],heroInfo=heroInfo}self.
heroTable[i]=data end self._listItemAdapter:resetData(self.heroTable)self._listItemAdapter:jumpToIndex(self.selectedIndex or
3)end function _exitTMIfNonTMScene(self)local mm=g and g.moduleManager local sc=(mm and mm._nextSceneName)or(mm and mm.getCurrentSceneName and mm:getCurrentSceneName())or""if type(sc)=="string"and(string.find(sc,"game_TM",1,true)or string.find(sc,"^game%.modules%.fight%.scene%..*Time.*Scene$"))then return end if type(_G.exitTimeMachine)=="function"then _G.exitTimeMachine()end if(TMContext.isInTM and TMContext.isInTM())or(TMContext.isActive and TMContext.isActive())then TMContext.exit()end end function dispose(self)super.dispose(self)self:_exitTMIfNonTMScene()end function getName(self)return g.panelNameConst_TM.selectHeroPanel end end end,true)_R(
"game/game_TM/modules_TM/selectHero/SelectHeroProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951)function
ctor(a)a.selectedIndex=nil end function createUser(a,b,c)local d=function(a,b)c(a,b)end g.network:sendMsg(g.netConst_TM.
CS_USER_CREATEUSER,d,{b})end end)
