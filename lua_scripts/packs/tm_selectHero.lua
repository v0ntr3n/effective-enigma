local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RT=_P.rt local _RC=_P.rc local _RU=_P.ru
_R("game/game_TM/modules_TM/selectHero/SelectHeroInfoTips",function(...) module(...,_SU"itemsTipsUI.hero.HeroInfoTips",_PS)
_B(_M,"ctor",1528)
function getName(a)return g.panelNameConst_TM.selectHeroInfoTips end
function _initLayout(a,b)
a.panel=g.baseJsonUI:new("UI_timeMachine_Bag_heroFragmentInfoPanel")
a.panel_pos=a.panel:getUIByName("Panel_position")
a.lb_advance=a.panel:getUIByName("Label_advance")
a.lb_advanceNum=a.panel:getUIByName("Label_advanceNum")
a.bt_get=a.panel:getUIByName("Button_get")
a.bt_hero=a.panel:getUIByName("Button_hero")
a.bt_jiBan=a.panel:getUIByName("Button_jiBan")
a.lb_own=a.panel:getUIByName("Label_own")
a.panel_own=a.panel:getUIByName("Panel_own")
a.lb_name=a.panel:getUIByName("Label_name")
a.img_titleBg=a.panel:getUIByName("Image_talentBg")
a.panel_country=a.panel:getUIByName("Panel_country")
a.img_career=a.panel:getUIByName("Image_career")
a.bt_evaluate=a.panel:getUIByName("Button_evaluate")
g.util.addLabelStroke(a.lb_advance,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_advanceNum,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_own,ccc3(0x1f,0x22,0x22))
a.bt_get:setTag(TAG_GET)
a.bt_hero:setTag(TAG_HERO)
a.bt_jiBan:setTag(TAG_JIBAN)
a:addWidget(a.panel)
a.heroDbItem=g.databaseManager_TM.heroReader:getRowById(b)
a:setOutSideClose(false)
a:setBlackBg()
a.panel_own:setVisible(false)
a.bt_evaluate:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local c={}
c[a.bt_get]=function()a:checkJiBan()a:_initGuide()end
c[a.bt_hero]=function()a:checkJiBan()a:_initAttr()end
c[a.bt_jiBan]=function()a:checkJiBan()a:_initJiBanAttr()end
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(a.bt_hero)
a:checkJiBan()
a:refresh()
a:panelReady()
end end)
_R("game/game_TM/modules_TM/selectHero/SelectHeroItem",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",2717)
function initLayout(a)
if a._rootLayout then Logger.showTrace("这里重复添加了。。。。。。。");return end
a._rootLayout=Layout:create()
a._rootLayout:setSize(CCSize(300,350))
a._rootLayout:setBackGroundColorType(LAYOUT_COLOR_SOLID)
a._rootLayout:setBackGroundColor(ccc3(0,0,0))
a._rootLayout:setTouchEnabled(true)
a._rootLayout:setBackGroundColorOpacity(0)
a._rootLayout:setAnchorPoint(ccp(0.5,0))
a._rootLayout:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_BEGAN then
else
if c==TOUCH_EVENT_ENDED then
a:clickHandler()
elseif c==TOUCH_EVENT_CANCELED then
end
end
end)
a:addChild(a._rootLayout);
g.util:adapterNodePosition(a._rootLayout,false)
local b={}
b.type=g.modelConst.MT_NORMALEFFECT
b.motion_id="zhujiemian_renwufazhenTX"
b.path="main/"
a.effect=g.actionDisplayManager:getActionSprite(b)
a.effect:setAnchorPoint(ccp(0.5,0.5))
a:addNode(a.effect,-5)
a.effect:play()
a.effect:setVisible(false)
a:initUserNamePanel()
end
_B(_M,"initfazhen",2,"initUserNamePanel",7858,"creatLabel",6177,"setLabelStroke",1194)
function showUserInfo(a,b)local c=b["level"]a:setName()end
function setName(a)
if a.heroInfo then
local b=a.heroInfo["name"]
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.heroInfo["init_quality"])))
a.lb_name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.heroInfo["init_quality"])))
a.lb_name:setText(b)
a.lb_name2:setText(b)
g.util.addLabelStrokeHex(a.lb_name,"000000")
g.util.addLabelStrokeHex(a.lb_name2,"000000")
a.img_bg:setSize(CCSizeMake(34,160))
end
end
function clickHandler(a)
if a.isMove then return end
g.moduleManager.open(g.panelNameConst_TM.selectHeroInfoTips,{hid=a.heroInfo.id})
end
function setData(a,b,c)
a.panel_name:setVisible(false)
a.panel_name2:setVisible(false)
a._rootLayout:setSize(CCSize(300,350))
a.index=b["index"]
a.heroInfo=b["heroInfo"]
a:removeHeroView()
if b["heroInfo"]then
a:addHeroView()
end
end
function clearData(a)
a.index=nil
a.heroInfo=nil
a:removeHeroView()
a.effect:setVisible(false)
a.fazhen:setVisible(true)
a.panel_name:setVisible(false)
a.panel_name2:setVisible(false)
a.isMove=false
a:removePlusIcon()
end
function addHeroView(a)
if(a.heroInfo)then
a:showUserInfo(a.heroInfo)
if(a.heroInfo["lh_id"])then
a:addLihuiSprite()
a.effect:setVisible(a.heroInfo["halo"]==1)
else
a:addArmature()
end
a.panel_name2:setVisible(false)
a.panel_name:setVisible(true)
end
end
function addLihuiSprite(a)
if tonumber(a.heroInfo["lihui_background"])==1 then
a.armature=g.spineSpriteManager:getLihuiSprite(a.heroInfo["lh_id"])
else
a.armature=g.spineSpriteManager:getLihuiSpineSprite(a.heroInfo["lh_id"])
end
a:addChild(a.armature)
local b=a.heroInfo["lihui_offset"]
a.armature:setPosition(ccp(b[1],b[2]))
a.armature:setScale(0.7)
end
_B(_M,"addArmature",2,"clearArmatureRes",2556,"newHero",7463,"removeHeroView",5156)
function startMove_RotateList(a)a.isMove=true end
function moveEnd_RotateList(a)a.isMove=false end
_B(_M,"stopEffectSound",2225,"dispose",224) end)
_R("game/game_TM/modules_TM/selectHero/SelectHeroPanel",function(...) module(...,_SU"BasePanel",_PS)
SelectHeroProxy=_RT"selectHero.SelectHeroProxy"
BaseRotateList=_RU"rotateList.BaseRotateList"
selectHeroItem=_RT"selectHero.SelectHeroItem"
LinkTargetTypeConst=_RC"LinkTargetTypeConst"
function ctor(a,b)
super.ctor(a,b)
a.proxy=SelectHeroProxy:ins()
a.heroTable={}
a.selectedIndex=1
a.dbdata=g.festivalManager:getDb(g.festivalConst.ACTIVITY_TIME_MACHINE):getRowById(1)
a:dataReady()
end
function dataReady(a)
a.uname=nil
a.panel=g.baseJsonUI:new("UI_timeMachine_selectHero")
a:addWidget(a.panel)
a.Button_left=a.panel:getUIByName("Button_left")
a.Button_right=a.panel:getUIByName("Button_right")
a.Panel_lh=a.panel:getUIByName("Panel_lh")
a.panel:addEvent(a:createHeadEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initRotateList()
end
function createTabSound(a)
local b={}
b["Button_left"]=g.soundConst.SOUND_CREATEUSER_GENDER
b["Button_right"]=g.soundConst.SOUND_CREATEUSER_GENDER
b["Button_select"]=g.soundConst.SOUND_LOGIN_LOGIN
b["Button_exit"]=g.soundConst.SOUND_LOGIN_LOGIN
return b
end
function createHeadEvent(a)
local b={}
b["Button_left"]=function()a:clickHero1()end
b["Button_right"]=function()a:clickHero2()end
b["Button_exit"]=function()a:close()end
b["Button_select"]=function()
a:selectHero()
end
return b
end
function selectHero(a)
local b=function()
g.linkTargetManager:linkById(260)
a:close()
end
a.selectedIndex=a._listItemAdapter:getSelectedIndex()
local c=a.dbdata["Choose_hero"][a.selectedIndex]
a.proxy:createUser(c,b)
end
function clickHero1(a)
a.selectedIndex=a.selectedIndex+1
if a.selectedIndex>4 then
a.selectedIndex=1
end
local b=function()print("结束",a.selectedIndex)end
a._listItemAdapter:jumpToIndex(a.selectedIndex,b)
end
function clickHero2(a)
a.selectedIndex=a.selectedIndex-1
if a.selectedIndex<1 then
a.selectedIndex=4
end
local b=function()print("结束",a.selectedIndex)end
a._listItemAdapter:jumpToIndex(a.selectedIndex,b)
end
function initRotateList(a)
local b=4
a._listItemAdapter=BaseRotateList:new(a:getTouchPriority()-100,{200,120,500,500})
a._listItemAdapter:setPerspective(35)
a.Panel_lh:addChild(a._listItemAdapter)
local c={568,220}
a._listItemAdapter:setPosition(ccp(c[1],c[2]))
local d={0.25,1.1}
a._listItemAdapter:setScrollingScale(d[1],d[2])
a._listItemAdapter:setScrollingReSpeed(10)
a._listItemAdapter:setScrollingMoveMultipleAngle(true)
a._listItemAdapter:setIsCirculation(true)
a._listItemAdapter:setVisibleAngle(0,0,180,180)
local e={0.7,1}
a._listItemAdapter:setMinAndMaxAlpha(e[1],e[2])
a._listItemAdapter:regCb(a._moveCb,a,a._moveEndCb,a)
local f={400,95}
a._listItemAdapter:regUI(selectHeroItem,360/b,f[1],f[2])
a:initAllHeroInfo()
end
function initAllHeroInfo(a)
local b=4
local c=a.dbdata["Choose_hero"]
for d=1,b do
local e=g.databaseManager_TM.heroReader:getInfoById(c[d])
local f={index=c[d],heroInfo=e}
a.heroTable[d]=f
end
a._listItemAdapter:resetData(a.heroTable)
a._listItemAdapter:jumpToIndex(a.selectedIndex or 3)
end
function getName(a)return g.panelNameConst_TM.selectHeroPanel end end)
_R("game/game_TM/modules_TM/selectHero/SelectHeroProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)a.selectedIndex=nil end
function createUser(a,b,c)
local d=function(a,b)c(a,b)end
g.network:sendMsg(g.netConst_TM.CS_USER_CREATEUSER,d,{b})
end end)
