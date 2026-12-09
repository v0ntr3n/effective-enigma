local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=
_P.rm local _RS=_P.rs local _RU=_P.ru _R("game/modules/preySpirit/AutoPreySpiritController",function(...)module(...,seeall
"lib.Class",_PS)_B(_M,"ins",951)function ctor(a)super.ctor(a)a._autoNum=0 end function addAutoNum(a,b)b=b or 1 a._autoNum=a.
_autoNum+b end function getMotionBaseSpeed(a)if true then return 10 end end function resetAutoStatus(a,b)if b and a._isAuto~=
b then a._autoNum=0 end a._isAuto=b end function checkIsAuto(a)return a._isAuto end end)_R(
"game/modules/preySpirit/PreySpiritCallPanel",function(...)module(...,_SU"BasePanel",_PS)ResourcesFreeCombineUI=_RM
"uiModule.ResourcesFreeCombineUI"PreySpiritConst=_RM"preySpirit.PreySpiritConst"PreySpiritProxy=_RM
"preySpirit.PreySpiritProxy"RES1="rebel/bosschuxianTX_down"RES2="rebel/bosschuxianTX_up"RES3="common/guanyuchuxianTX_zi"
function ctor(a,b,c)if type(c)~="table"then super.ctor(a,b)a:abortCtor()return end a._callSuccessCb=c.callCb super.ctor(a,b) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end g.assetManager:loadRes(RES1)g.assetManager:loadRes(RES2)g.
assetManager:loadRes(RES3)a._proxy=PreySpiritProxy:ins()a:_initLayout()a:_startMotion()a:setBlackBg()regNotification(g.
noteConst.PREY_SPIRIT_DATA_RESET,function()a:_refreshSpendLayout()end,a)end function _initPriceDataInfo(a)a._resourcesUI=
ResourcesFreeCombineUI:new()a:addWidget(a._resourcesUI)a._resourcesUI:regInfo{g.databaseManager.currentConfigReader:
getPreySpiritCallSpend()[1],g.priceTypeConst.GOLD}end function _motionEnd(a)a._bottomContainer:setVisible(true)a.
_topContainer:setVisible(true)a._resourcesUI:setVisible(true)end function _resetLihui(a)local b=g.databaseManager.
preySpiritReader:getPreySpiritDto(PreySpiritConst.CALL_SPIRIT_ID)local c=b.spineId a._spine=g.spineSpriteManager:
getLihuiSprite(c)a._motionContainer:addChild(a._spine)a._spine:setPosition(ccp(130,-180))a._spine:getSprite():playAnimation(g
.spineConst.HEIHUALH,true)a._spine:setBgVisible(false)end function _startMotion(a)a:_resetLihui()a._blackBarImg:setVisible(
true)a:_motionEnd()if true then return end end function _addWordMotion(a)a._blackBarImg:setVisible(true)local b=
"guanyuchuxianTX_zi"a._wordArmature=CCArmature:create(b)local c=a._wordArmature:getAnimation()c:setMovementEventCallFunc(
function(d,e)if tonumber(e)==1 then c:setMovementEventCallFunc(function()end)c:play(string.format("%s_changtai",b))a:
_motionEnd()end end)c:play(string.format("%s_dongtai",b))a._motionContainer:addNode(a._wordArmature)c:setSpeedScale(3)end
function _initLayout(a)a._layout=g.baseJsonUI:new"UI_get_call"a:addWidget(a._layout)a._layout:addEvent(a:_createTabEvent())a.
_layout:addTouchBeginSoundMap(a:_createTabSound())a._motionContainer=a._layout:getUIByName"Panel_motion"a._topContainer=a.
_layout:getUIByName"Panel_top"a._bottomContainer=a._layout:getUIByName"Panel_bottom"a._blackBarImg=a._layout:getUIByName
"Image_blackBar"local b=a._layout:getUIByName"Label_des2"b:setText(lang"shen_73")a:_initPriceDataInfo()a:_refreshSpendLayout(
)end function _refreshSpendLayout(a)local b,c=a._proxy:getPreyCallSpend()local d=0 local e=a._layout:getUIByName"Label_des1"g
.util.addLabelStroke(e,ccc3(0x82,0x3d,0x0f))e:setText(lang"shen_87")e:setPositionX(d)d=d+e:getSize().width+2 e=g.
priceIconFactory:createIconById(b[1],b[2],0,g.priceTypeConst.TYPE_6)e:setAnchorPoint(ccp(0,.5))e:setPositionX(d)e:
setBgVisible(false)a._layout:getUIByName"Panel_all":addChild(e)d=d+e:getSize().width+2 e=a._layout:getUIByName"Label_consume"
e:setPositionX(d)local f=b[3]e:setText(f)local h=g.mainData.bagData:getNumByTempId(b[2])g.util.addLabelStroke(e,ccc3(0x82,
0x3d,0x0f))d=d+e:getSize().width+2 e=a._layout:getUIByName"Panel_all"e:setPositionX(-d/2)e=a._layout:getUIByName"Label_num"if
c then f=a._proxy:getLessGoldCallNum()e:setText(f)if f<1 then e:setColor(ccc3(0xff,0,0))else e:setColor(ccc3(0xFF,0xF8,0xD0))
end end e:setVisible(c)e=a._layout:getUIByName"Label_des2"e:setVisible(c)end function _callHandler(a)a._proxy:callPreySpirit(
function()if a._callSuccessCb then a._callSuccessCb()end a:close()end)end function _createTabEvent(a)local b={}b.
Button_return=function()a:close()end b.Button_later_challenge=function()a:_callHandler()end return b end function
_createTabSound(a)local b={}b.Button_return=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_later_challenge=g.soundConst.
SOUND_UI_NORMAL_CLICK return b end function clear(a)removeNotification(g.noteConst.PREY_SPIRIT_DATA_RESET,a)g.assetManager:
removeRes(RES1)g.assetManager:removeRes(RES2)g.assetManager:removeRes(RES3)if a._resourcesUI then a._resourcesUI:dispose()a.
_resourcesUI=nil end super.clear(a)end function getName(a)return g.panelNameConst.preySpiritCallPanel end end)_R(
"game/modules/preySpirit/PreySpiritConst",function(...)module(...,const)FIRST_PREY_PIRIT_ID=1 FIRST_PREY_PRICE=0
SPIRIT_HERO_ITEM_TOUCHED="PreySpiritConst.SPIRIT_HERO_ITEM_TOUCHED"ITEM_CLICK_END="PreySpiritConst.ITEM_CLICK_END"
CALL_SPIRIT_ID=4 MAX_SPIRIT_ID=5 SPIRIT_MUL_NUM=20 PREY_SPIRIT_QUICK_END="PreySpiritConst.PREY_SPIRIT_QUICK_END"EXP_ITEM_TID=
200005 end)_R("game/modules/preySpirit/PreySpiritHeroItem",function(...)module(...,_SU"BaseListViewCell",_PS)PreySpiritProxy=
_RM"preySpirit.PreySpiritProxy"PreySpiritConst=_RM"preySpirit.PreySpiritConst"AutoPreySpiritController=_RM
"preySpirit.AutoPreySpiritController"SPIRIT_ANIMATION_Y=85 function ctor(a)super.ctor(a)a._proxy=PreySpiritProxy:ins()a.
_autoController=AutoPreySpiritController:ins()a:_initLayout()end function _initLayout(a)a._touchLayer=g.baseJsonUI:new
"UI_get_spirit_touch"a:addChild(a._touchLayer)local b=1 a._touchLayer:getUIByName"Panel_touch":addTouchEventListener(function
(b,c)if c==TOUCH_EVENT_BEGAN then local d=a._proxy:getPreyStateById(a._dto.id)if d~=2 and d~=4 then return end if d==4 then
if a._dto.id==PreySpiritConst.FIRST_PREY_PIRIT_ID and(not a._proxy:getIsFirstPreyed())then AudioEngine.playEffectByID(g.
soundConst.SOUND_UI_NORMAL_CLICK)else AudioEngine.playEffectByID(g.soundConst.SOUND_TX_UI_FUBEN)end end if d==2 then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)end elseif c==TOUCH_EVENT_ENDED then a:_clickHandler()elseif c
==TOUCH_EVENT_MOVED then elseif c==TOUCH_EVENT_CANCELED then end end)a._layout=g.baseJsonUI:new"UI_get_spirit_figntingTag"a:
addChild(a._layout)a._lihuiContainer=a._layout:getUIByName"Panel_zhanhun"a._desBgImg=a._layout:getUIByName"Image_desBg"a.
_recFcImgBg=a._layout:getUIByName"Image_tuijianBg"a._nameImg=a._layout:getUIByName"Image_name"end function _createEvents(a)
local b={}b.Panel_touch=function()a:_clickHandler()end return b end function _clickHandler(a)a:guideNextStep()local b=a.
_proxy:getPreyStateById(a._dto.id)sendNotification(PreySpiritConst.SPIRIT_HERO_ITEM_TOUCHED,{status=b})end function
_setSpiritAnimation(a,b)if a._lastSpiritAnimationName==b then if a._spiritAnimation then a._spiritAnimation:setVisible(true)
if a._animationShadow then a._animationShadow:setVisible(true)end return end end a:_clearSpiritAnimation()a.
_lastSpiritAnimationName=b a._spiritAnimation=a:_createArmature(b)a:addNode(a._spiritAnimation)a._spiritAnimation:
setPositionY(20+SPIRIT_ANIMATION_Y)g.uiEffectUtil:playFloat(a._spiritAnimation,ccp(0,20),ccp(0,-20),1)a._spiritAnimation:
setScale(1/.88*1.1)if a._animationShadow then return end a._animationShadow=ImageView:create()a._animationShadow:loadTexture(
string.format("%sbg/public_bg_shadow.png",g.resPathConst.PublicSource))a:addChild(a._animationShadow,-100)end function
_clearSpiritAnimation(a)a:_clearAnimation(a._spiritAnimation)a._spiritAnimation=nil if a._lastSpiritAnimationName then a.
_lastSpiritAnimationName=nil end end function _resetLihui(a,b)if a._spineId==b then return end a:_clearSpine()a._spineId=b a.
_spine=g.spineSpriteManager:getLihuiSprite(b)a._lihuiContainer:addChild(a._spine)end function setData(a,b,c)super.setData(a,b
,c)a._dto=b a:refreshLayout()a:_resetRecommendFcLayout()end function _resetRecommendFcLayout(a)local b=a._layout:getUIByName
"Image_des"local c=a._dto.recommendFc if not a._numberImg then a._numberImg=g.baseNumberImage:new(g.numberImageConst.
BATTLE_TYPE,-3)a._numberImg:setPosition(ccp(1,0))a._recFcImgBg:addChild(a._numberImg)a._numberImg:setAnchorPoint(ccp(0,.5))a.
_numberImg:setPositionY(b:getPositionY())end a._numberImg:setText(c)local d=a._numberImg:getContentSize().width+b:getSize().
width local e=-d/2 b:setPositionX(e)a._numberImg:setPositionX(e+b:getSize().width)end _B(_M,"setOpacity",3)function
refreshLayout(a)a._desBgImg:setVisible(false)a._recFcImgBg:setVisible(false)a._layout:setVisible(false)local b=a._proxy:
getPreyStateById(a._dto.id)if a._dto.id==PreySpiritConst.FIRST_PREY_PIRIT_ID and b==4 and(not a._proxy:getIsFirstPreyed())
then a:_setSpiritAnimation(string.format("zhanhunranshaoTX_%s",a._dto.spiritAnimation))return end if b==5 and g.mainData.
preySpiritData:getFailTid()~=a._dto.id then a:_setSpiritAnimation(string.format("zhanhunranshaoTX_%s",a._dto.spiritAnimation)
)return end a._nameImg:loadTexture(string.format("%spublic_word_%s.png",g.resPathConst.PublicWordSource,a._dto.effectName))if
a._spiritAnimation then a._spiritAnimation:setVisible(false)end if a._animationShadow then a._animationShadow:setVisible(
false)end a:_resetLihui(a._dto.spineId)if a._spine then a._spine:setScale(a._dto.spineScale)end local c={g.spineConst.SHIHUA,
g.spineConst.HEIHUALH,g.spineConst.SHIHUA,g.spineConst.SHIHUA,g.spineConst.SHIHUA}local d={false,false,false,false,false}
local e={1,1,1,1,1}a._layout:setVisible(true)if a._spine then a._spine:getSprite():playAnimation(c[b],true)a._spine:
setBgVisible(d[b])a._spine:setVisible(true)end a._layout:setOpacity(e[b]*255)local f=a._proxy:getCurPreyId()==0 and a._dto.id
==a._proxy:getCurCanFightId()a._desBgImg:setVisible(f)a._recFcImgBg:setVisible(f)end function playNewSpiritMotion(a,b)a:
refreshLayout()if b then b()end if true then return end end function playFightSuccessMotion(a,b,c)a:refreshLayout()if b then
b()end if true then return end end function playPreySuccessMotion(a,b,c,d,e,f)if d then d()end if e then e()end if true then
return end end function _playItemFlyMotion(a,b,c,d,e,f)local h=a._proxy:getPreyPanel()local i=Layout:create()h:addChild(i)
local j=a:convertToWorldSpace(ccp(0,200))j=h:convertToNodeSpace(j)local function k(a)local b={g.priceTypeConst.ITEM,a,1}local
c=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,false,g.priceTypeConst.TIPS_TYPE_NONE,false,false)c:
setBgVisible(false)c:setAnchorPoint(ccp(.5,.5))return c end local l i:addChild(k(b))local m=h:convertToNodeSpace(c)i:
setPosition(m)local n=7+23/e l=g.uiEffectUtil:playFadeInAndMoveTo2(i,7,n,j.x-m.x,j.y-m.y,nil,15)local function o()if i and i:
getParent()then i:removeFromParentAndCleanup(true)end i=nil if d then d()end end local p="liehunTX_bombA_2"a:_loadRes(p)l=g.
uiEffectUtil:playArmatureOnce(p,p,ccp(0,0),n,i,10,o,function()if not f then AudioEngine.playEffectByID(469)end end)if e~=1
then l:getAnimation():setSpeedScale(e)end end _B(_M,"_clearSpine",4261)function dispose(a)a:_clearSpine()a:
_clearSpiritAnimation()a:_clearAllArmature()super.dispose(a)end function _clearAnimation(a,b)if b then if b:getParent()then b
:removeFromParentAndCleanup(true)end end end _B(_M,"_clearAllArmature",3916,"_loadRes",5229)function _createArmature(a,b)a:
_loadRes(b)local c=CCArmature:create(b)c:setPosition(ccp(0,0))local d=c:getAnimation()d:play(b)return c end function
getGuideBtn(a)return a._touchLayer:getUIByName"Panel_touch"end _B(_M,"regGuideNextStepCb",562,"guideNextStep",1773)end)_R(
"game/modules/preySpirit/PreySpiritItemCell",function(...)module(...,_SU"BaseListViewCell",_PS)PreySpiritConst=_RM
"preySpirit.PreySpiritConst"function setData(a,b,c)if a._data and a._item and a._data.templateId==b.templateId then if b.
isTemp then a._item:setVisible(false)else a._item:setVisible(true)end return end a._data=b a:initLayout()if b.isTemp then
return end a:_createItem()super.setData(a,b,c)a:_resetExpItem()end function setSelected(a,b)if a._data.templateId==
PreySpiritConst.EXP_ITEM_TID and a._data.id then local c=g.mainData.bagData:getSpiritItemById(a._data.id)if c then g.
moduleManager.open(g.panelNameConst.spiritMainPanel,{["item"]=c})end end end function _resetExpItem(a)if a._data.templateId==
PreySpiritConst.EXP_ITEM_TID then a._item:setTouchEnabled(false)a:setSize(CCSize(70,70))else a._item:setTouchEnabled(true)a:
setSize(CCSize(1,1))end end function forceShow(a)if a._item then a._item:setVisible(true);return end a:_createItem()end
function _createItem(a)a:initLayout()local b={g.priceTypeConst.ITEM,a._data["templateId"],a._data["num"]}a._item=g.
priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,nil,
function()sendNotification(PreySpiritConst.ITEM_CLICK_END)end)a:addChild(a._item)a._item:setBgVisible(false)if a._item and a.
_item.stopEffect then if a._item:getItemInfo().dbItem.quality<g.itemQualityConst.ITEN_QUALITY_PURPLE then a._item:stopEffect(
)end end end function initLayout(a)a._item=nil a:removeAllChildrenWithCleanup(true)end end)_R(
"game/modules/preySpirit/PreySpiritLessTimeTip",function(...)module(...,_SU"BaseUI",_PS)PreySpiritProxy=_RM
"preySpirit.PreySpiritProxy"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"function ctor(a)super.ctor(a)a._proxy=
PreySpiritProxy:ins()a:_initLayout()a._layout:addEvent(a:_createEvents())end function _createEvents(a)local b={}b[
"Panel_position"]=function()if a._fightHandler then a._fightHandler()end end return b end function regFightHandler(a,b)a.
_fightHandler=b end function _initLayout(a)a._layout=g.baseJsonUI:new("UI_get_spirit_fightingIn")a:addChild(a._layout)a.
_timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a._layout:getUIByName("Label_time"),nil,nil,a.
_lessTimerComplete,a)a._iconContainer=a._layout:getUIByName("Panel_position")a._nameLbl=a._layout:getUIByName("Label_name")
end function _lessTimerComplete(a)a:refreshLayout()end function refreshLayout(a)local b=a._proxy:getLessFightTime()if b<=0
then a._layout:setVisible(false)else a._layout:setVisible(true)a:_refreshHero()end a._timeLblAdapter:setLessTime(b)end
function _refreshHero(a)a._iconContainer:removeAllChildrenWithCleanup(true)local b=a._proxy:getCurCanFightId()if b==0 then
return 0 end local c=g.databaseManager.preySpiritReader:getPreySpiritDto(b)local d={g.priceTypeConst.HERO,c.heroId,0}local e=
g.priceIconFactory:createIconByTable(d,g.priceTypeConst.TYPE_5,false,g.priceTypeConst.TIPS_TYPE_NONE,false,false)a.
_iconContainer:addChild(e)e:setTouchEnabled(false)local f=c.name local h=g.priceIconFactory:getPriceQualityByTypeAndID(d[1],d
[2])a._nameLbl:setColor(ccc3(g.qualityColourConst.getColourByQualityId(h)))a._nameLbl:setText(f)end _B(_M,"createInstance",
239,"dispose",2950)end)_R("game/modules/preySpirit/PreySpiritOpenNewPanel",function(...)module(...,_SU"BasePanel",_PS)
function ctor(a,b,c)super.ctor(a,b) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._id=c.id a._closeCb=c.closeCb a:_initLayout()a:regGuide()a:setBlackBg(nil,220)end
function close(a)Logger.showInfo("---关闭激活界面next")a:nextGuide()a:unregGuide()if a._closeCb then a._closeCb()end a:
unregGuide()super.close(a)end function _initLayout(a)AudioEngine.playEffectByID(471)a._layout=g.baseJsonUI:new(
"UI_get_spirit_open")a:addWidget(a._layout)a._nameLbl=a._layout:getUIByName("Label_name")a._desLbl=a._layout:getUIByName(
"Label_des")a._lihuiContainer=a._layout:getUIByName("Panel_position")local b=g.databaseManager.preySpiritReader:
getPreySpiritDto(a._id)local c={g.priceTypeConst.HERO,b.heroId,0}local d=b.name local e=g.priceIconFactory:
getPriceQualityByTypeAndID(c[1],c[2])a._nameLbl:setColor(ccc3(g.qualityColourConst.getColourByQualityId(e)))a._nameLbl:
setText(d)g.util.addLabelStrokeHex(a._nameLbl,"11223b",1)a._desLbl:setText(b.des)a:_setSpine(b.spineId)a:setOutSideClose(true
,true)end function _setSpine(a,b)a._spine=g.spineSpriteManager:getLihuiSpineSprite(b)a._lihuiContainer:addChild(a._spine)a.
_spine:getSprite():playAnimation(g.spineConst.HEIHUALH,true)end _B(_M,"_clearSpine",4261)function clear(a)a:_clearSpine()
super.clear(a)end function getName(a)return g.panelNameConst.preySpiritOpenNewPanel end function getGuideName(a)return
"PreySpiritOpenNewPanel"end _B(_M,"unregGuide",635)function nextGuide(a)Logger.showInfo("self._guideDto--%s",a._guideDto)g.
guideManager:nextStep(a._guideDto)end _B(_M,"regGuide",634,"guideProcess",2288,"_guideLogic",7382,"guideClear",108)end)_R(
"game/modules/preySpirit/PreySpiritOtherView",function(...)module(...,seeall("lib.Class"),_PS)FormationUtil=_RM
"heroFormation.FormationUtil"function regUI(a,b)a._layout=b a._copperNumLbl=a._layout:getUIByName("Label_sumCoin")g.mainData.
userdata:bindSetter("copper",a._copperChange,a)a:_copperChange()end _B(_M,"_refreshRedPoint",3521)function
_checkFormationStatus(a,b)local c=true if not c then if b==nil then local d=g.mainRedPointManager:checkRedPointTypeById(g.
menuConst.MAIN_MENU_ZHENRONG)b=d.isShow or false end a._redPointFormation:setVisible(b)else if a._redPointFormation then a.
_redPointFormation:setVisible(false)end end end function _initRedPoint(a)a._redPointFormation=a:_creatRedPoint(a._layout:
getUIByName("Button_zhenrong"))end _B(_M,"_creatRedPoint",5972)function _copperChange(a)if not a._copperNumLbl then return
end local b=g.mainData.userdata:getCopper()a._copperNumLbl:setText(g.util.dealNumToWanStr(b))end _B(_M,"addNoter",3480,
"removeNoter",2823)function dispose(a)a._copperNumLbl=nil a:removeNoter()g.mainData.userdata:unbindSetter("copper",a)end end
)_R("game/modules/preySpirit/PreySpiritPanel",function(...)module(...,_SU"BasePanel",_PS)PreySpiritProxy=_RM
"preySpirit.PreySpiritProxy"AutoPreySpiritController=_RM"preySpirit.AutoPreySpiritController"ListViewWithBaseCellAdapter=
require"ui.ListViewWithBaseCellAdapter"PreySpiritItemCell=_RM"preySpirit.PreySpiritItemCell"BaseRotateList=require
"ui.rotateList.BaseRotateList"PreySpiritHeroItem=_RM"preySpirit.PreySpiritHeroItem"PreySpiritLessTimeTip=_RM
"preySpirit.PreySpiritLessTimeTip"PreySpiritOtherView=_RM"preySpirit.PreySpiritOtherView"PreySpiritConst=_RM
"preySpirit.PreySpiritConst"PreySpiritUnlockMotion=_RM"preySpirit.PreySpiritUnlockMotion"PREY_SPIRIT_EFFECT_URL=
"common/bg_effect_zhanhun"liehunchangjingjiantouTX_1="common/liehunchangjingjiantouTX_1"liehunchangjingjiantouTX_2=
"common/liehunchangjingjiantouTX_2"liehunchangjingjiantouTX_3="common/liehunchangjingjiantouTX_3"liehunchangjingjiantouTX_4=
"common/liehunchangjingjiantouTX_4"function ctor(a,b,c)g.assetManager:loadRes(PREY_SPIRIT_EFFECT_URL)g.assetManager:loadRes(
liehunchangjingjiantouTX_1)g.assetManager:loadRes(liehunchangjingjiantouTX_2)g.assetManager:loadRes(
liehunchangjingjiantouTX_3)g.assetManager:loadRes(liehunchangjingjiantouTX_4)super.ctor(a,b)a._isAuto=false a._isDataReady=
nil a._isShowFinished=nil a._isMotionPlaying=false a._proxy=PreySpiritProxy:ins()a._proxy:setLockChangeBag(true)a._proxy:
setPreyPanel(a)a._autoController=AutoPreySpiritController:ins()a._proxy:checkDataAvialable(function()a:_canShowLayout(nil,
true)end)end function _itemClickEnd(a)a:_resetAutoStatus(false)end function _canShowLayout(a,b,c)if b then a._isShowFinished=
b end if c then a._isDataReady=c end if a._isDataReady and a._isShowFinished then a:_initLayout()a:panelReady()a:
_resetAutoStatus(false)a:_refreshLayout()a:regGuide()a:_refreshRedPoint()g.mainData.preySpiritData:bindSetter(
"showRedPointCall",a._refreshRedPoint,a)end end function _refreshRedPoint(a)local b=a._layout:getUIByName"Image_redPoint"b:
setVisible(g.mainData.preySpiritData.showRedPointCall)a.image_soul_generals_red:setVisible(g.mainData.soulGeneralData:
isHaveAttackNum())end function showFinished(a)super.showFinished(a)a:_canShowLayout(true)end function _initLayout(a)
AudioEngine.playEffectByID(464)a._layout=g.baseJsonUI:new"UI_get_spirit_main"a:addWidget(a._layout)a._layout:addEvent(a:
_createEvents())a._layout:addTouchBeginSoundMap(a:_createSounds())a._otherView=PreySpiritOtherView:new()a._otherView:regUI(a.
_layout)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._layout:getUIByName"ListView_show",
PreySpiritItemCell,70,-3,12,70,-3)a._rotateListItemAdapter=BaseRotateList:new(a:getTouchPriority()-1,{0,0,0,0})a._layout:
getUIByName"Panel_position":addChild(a._rotateListItemAdapter)a._rotateListItemAdapter:setScrollingScale(.45,.66)a.
_rotateListItemAdapter:setScrollingReSpeed(10)a._rotateListItemAdapter:setScrollingMoveMultipleAngle(true)a.
_rotateListItemAdapter:setIsCirculation(true)a._rotateListItemAdapter:regCb(a._moveCb,a,a._moveEndCb,a)local b=g.
databaseManager.preySpiritReader:getAllDtos()a._rotateListItemAdapter:regUI(PreySpiritHeroItem,360/#b,384,75)local c=a.
_layout:getUIByName"Label_liehun_call"g.util.addLabelStroke(c,ccc3(0x55,0,0))a._spendNumLbl=a._layout:getUIByName
"Label_liehun"g.util.addLabelStroke(a._spendNumLbl,ccc3(0x55,0,0))a._spendNumLbl2=a._layout:getUIByName"Label_liehun_once"g.
util.addLabelStroke(a._spendNumLbl2,ccc3(0x55,0,0))a._freeLbl=a._layout:getUIByName"Label_free"g.util.addLabelStroke(a.
_freeLbl,ccc3(0x55,0,0))a._lessFreeNumLbl=a._layout:getUIByName"Label_freeNum"a._lessTimeTip=PreySpiritLessTimeTip:new()a:
addWidget(a._lessTimeTip)a._lessTimeTip:setPositionY(120)a._lessTimeTip:regFightHandler(function()a:_fightHandler()end)local
d=a._layout:getUIByName"Button_later_challenge"d:enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)a._autoPreyBtn=a._layout:
getUIByName"Button_auto"a._autoPreyBtn:enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)a._stopAutoPreyBtn=a._layout:getUIByName
"Button_stop"a._stopAutoPreyBtn:enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)local e=a._layout:getUIByName"Button_challenge"
e:enableTitleStroke(ccc3(0x82,0x24,0x0f),2,true)local f=a._layout:getUIByName"Button_spirit_once"f:enableTitleStroke(ccc3(
0x82,0x3d,0x0f),2,true)local h=a._layout:getUIByName"Button_spirit10"h:enableTitleStroke(ccc3(0x82,0x24,0x0f),2,true)a.
_fightBtnX=e:getPositionX()local i=g.databaseManager.preySpiritReader:getAllDtos()a._allPreySpiritNum=#i a.
_rotateListItemAdapter:resetData(i)a._unlockMotionManager=PreySpiritUnlockMotion:new()local j=a._layout:getUIByName
"Panel_motion"local k="bg_effect_zhanhun"g.uiEffectUtil:playArmature(k,k,ccp(0,0),1,j)k="liehunchangjingjiantouTX_1"a.
_arrowMotion1=g.uiEffectUtil:playArmature(k,k,ccp(0,0),1,j)k="liehunchangjingjiantouTX_2"a._arrowMotion5=g.uiEffectUtil:
playArmature(k,k,ccp(0,0),1,j)k="liehunchangjingjiantouTX_3"a._arrowMotion4=g.uiEffectUtil:playArmature(k,k,ccp(0,0),1,j)k=
"liehunchangjingjiantouTX_4"a._arrowMotion2=g.uiEffectUtil:playArmature(k,k,ccp(0,0),1,j)regNotification(PreySpiritConst.
SPIRIT_HERO_ITEM_TOUCHED,a._heroItemTouched,a)regNotification(PreySpiritConst.ITEM_CLICK_END,a._itemClickEnd,a
)regNotification(PreySpiritConst.PREY_SPIRIT_QUICK_END,a._refreshLayout,a)local l=a._layout:getUIByName"Image_arrows"a:
_runArrowAction(l)a._buttonsContainer=a._layout:getUIByName"Panel_buttons"a.btn_spirit=a._layout:getUIByName"Button_spirit"a.
btn_zhenrong=a._layout:getUIByName"Button_zhanhun"a._checkBox=a._layout:getUIByName"CheckBox_6"local function m(b,c)a:
_onCheckBoxHandler()AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)end a._checkBox:addEventListenerCheckBox(m)a.
_checkBox:setSelectedState(false)a.button_soul_generals=a._layout:getUIByName"Button_soul_generals"a.button_soul_generals:
setVisible(g.mainData.userdata.level>=g.mainData.userdata.currentConfig.show_soul_generals)a.image_soul_generals_red=a.
_layout:getUIByName"Image_soul_generals_red"end function _onCheckBoxHandler(a)local b=PreySpiritConst.CALL_SPIRIT_ID if a.
_proxy:getPreyStateById(b)>=4 then g.alertSuspend:showAlert(lang"shen_89")a._checkBox:setSelectedState(false)return end local
c=g.databaseManager.currentConfigReader:getPreySpiritCallSpend()[1]if not g.spendManager:checkItemIsEnoughByInfo(c[2],c[3],
true)then a._checkBox:setSelectedState(false)end end function _runArrowAction(a,b)local c=CCMoveBy:create(10/60,ccp(0,5))
local d=CCMoveBy:create(10/60,ccp(0,1))local e=CCMoveBy:create(30/60,ccp(0,-6))local f=CCArray:create()f:addObject(c)f:
addObject(d)f:addObject(e)b:runAction(CCRepeatForever:create(CCSequence:create(f)))end function _moveCb(a)if a.
_buttonsContainer then a._buttonsContainer:setVisible(false)end end function _moveEndCb(a)if a._buttonsContainer then a.
_buttonsContainer:setVisible(true)end for b=1,5 do local c=a["_arrowMotion"..b]if c then c:setOpacity(255)end end if not a.
_rotateListItemAdapter then return end local d=a._rotateListItemAdapter:getSelectedIndex()or 1 local e=a["_arrowMotion"..d]if
e then e:setOpacity(0)end end function _heroItemTouched(a,b)local c=b.data local d=c.status if d==2 then if a._autoController
:checkIsAuto()then return end a:_preySpiritHandler()elseif d==4 then if a._proxy:getCurCanFightId()==PreySpiritConst.
FIRST_PREY_PIRIT_ID and(not a._proxy:getIsFirstPreyed())then a:_preySpiritHandler()else a:_fightHandler()end end end function
_refreshLayout(a)a:_refreshSpiritItems()for b=1,a._allPreySpiritNum do local c=a._rotateListItemAdapter:getCellByIndex(b)if c
then c:refreshLayout()end end local d=a._proxy:getCurPreyId()local e=a._layout:getUIByName"Button_later_challenge"local f=a.
_layout:getUIByName"Button_challenge"local h=a._layout:getUIByName"Button_spirit"local i=a._layout:getUIByName
"Button_spirit_once"local j=a._layout:getUIByName"Button_spirit10"local k=1 if d==0 then k=a._proxy:getCurCanFightId()f:
setPositionX(a._fightBtnX)if k~=PreySpiritConst.FIRST_PREY_PIRIT_ID then h:setVisible(false)i:setVisible(false)j:setVisible(
false)e:setVisible(true)f:setVisible(true)else if a._proxy:getIsFirstPreyed()then h:setVisible(false)i:setVisible(false)j:
setVisible(false)e:setVisible(false)f:setVisible(true)f:setPositionX(h:getPositionX())else e:setVisible(false)f:setVisible(
false)a:_refreshSpiritBtnStatus(0)end end else e:setVisible(false)f:setVisible(false)local l=g.databaseManager.
preySpiritReader:getPreySpiritDto(d)if not g.mainData.preySpiritData:checkHasPreyed()then a:_refreshSpiritBtnStatus(
PreySpiritConst.FIRST_PREY_PRICE)else a:_refreshSpiritBtnStatus(l.costArr[1][2])end k=d end a._rotateListItemAdapter:
jumpToIndex(k)a:_moveEndCb()a:_refreshFreeStatus()a._lessTimeTip:refreshLayout()end function _refreshFreeStatus(a)local b=a.
_proxy:getLessFreeNum()a._lessFreeNumLbl:setText(string.format("%d/%d",b,g.databaseManager.currentConfigReader:
getPreySpiritFreeNum()))local c=a._layout:getUIByName"Button_spirit_once"local d=a._layout:getUIByName"Panel_free"local e=a.
_layout:getUIByName"Panel_20"if c:isVisible()then if a._proxy:checkIsFree()then d:setVisible(true)e:setVisible(false)else d:
setVisible(false)e:setVisible(true)end end end function _refreshSpiritBtnStatus(a,b)local c=a._layout:getUIByName
"Button_spirit"local d=a._layout:getUIByName"Button_spirit_once"local e=a._layout:getUIByName"Button_spirit10"local f=a.
_proxy:checkHasOpenPreyMulNum(false)c:setVisible(not f)d:setVisible(f)e:setVisible(f)a._spendNumLbl:setText(b)a._spendNumLbl2
:setText(b)local g=0 local h=a._layout:getUIByName"Image_liehunPic"h:setPositionX(g)if b==0 then g=g+h:getContentSize().width
h=a._layout:getUIByName"Image_coin"h:setVisible(false)a._spendNumLbl:setText""h=a._layout:getUIByName"Image_coin_once"h:
setVisible(false)a._spendNumLbl2:setText""else g=g+h:getContentSize().width+2 h=a._layout:getUIByName"Image_coin"h:
setVisible(true)h:setPositionX(g)g=g+h:getContentSize().width+2 h=a._spendNumLbl h:setPositionX(g)g=g+h:getSize().width h=a.
_layout:getUIByName"Image_coin_once"h:setVisible(true)end h=a._layout:getUIByName"Panel_all"h:setPositionX(-g/2)end function
upToTopLayer(a)super.upToTopLayer(a)a:_refreshSpiritItems()a._proxy:setLockChangeBag(true)end function hidePanel(a)super.
hidePanel(a)a._proxy:setLockChangeBag(false)end function downToSecondLayer(a)super.downToSecondLayer(a)a._proxy:
setLockChangeBag(false)end function reOpen(a,b)super.reOpen(a,b)a:_refreshSpiritItems()end function _createSounds(a)local b={
}b.Button_return=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_spirit=g.soundConst.SOUND_UI_NORMAL_CLICK b.
Button_later_challenge=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_challenge=g.soundConst.SOUND_TX_UI_FUBEN b.Button_zhenrong
=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_zhanhun=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_auto=g.soundConst.
SOUND_UI_NORMAL_CLICK b.Button_stop=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_call=g.soundConst.SOUND_UI_NORMAL_CLICK b.
Button_spirit10=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_spirit_once=g.soundConst.SOUND_UI_NORMAL_CLICK b.
Button_fast_spirit=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_soul_generals=2 return b end function _createEvents(a)local b=
{}b.Button_return=function()a:_resetAutoStatus(false)a:close()end b.Button_spirit=function()a:_resetAutoStatus(false)a:
_preySpiritHandler()end b.Button_spirit_once=function()a:_resetAutoStatus(false)a:_preySpiritHandler()end b.
Button_later_challenge=function()a:_laterFightHandler()end b.Button_challenge=function()a:_fightHandler()end b.
Button_zhenrong=function()a:_resetAutoStatus(false)a:_formationHandler()end b.Button_zhanhun=function()a:_resetAutoStatus(
false)a:_spiritHandler()end b.Button_auto=function()a:_autoHandler()end b.Button_stop=function()a:_stopAutoHandler()end b.
Button_call=function()a:_resetAutoStatus(false)a:_callHandler()end b.Button_spirit10=function()a:_resetAutoStatus(false)a:
_prey10Handler()end b.Button_fast_spirit=function()a:_resetAutoStatus(false)g.moduleManager.open(g.panelNameConst.
preySpiritFastPanel)end b.Button_soul_generals=function()a:onButtonSoulGeneral()end return b end function
onButtonSoulGeneral(a)if g.mainData.userdata.level<g.mainData.userdata.currentConfig.open_soul_generals then g.alertSuspend:
showAlert(string.format(lang"translate_1632",g.mainData.userdata.currentConfig.open_soul_generals))return end g.moduleManager
.open(g.panelNameConst.soulGeneralPanel)end function _prey10Handler(a)local b=a._checkBox:getSelectedState()local c=function(
)a._proxy:preyNum10(function()if not a._refreshLayout then return end a:_refreshLayout()a._checkBox:setSelectedState(false)
end,nil,b)end c()end function _callHandler(a)local b=g.databaseManager.currentConfigReader:getPreySpiritCallVipLimit()local c
=g.databaseManager.currentConfigReader:getPreySpiritCallLevelLimit()if false then g.alertSuspend:showAlert(string.format(lang
"shen_88",c,b))return end local d=PreySpiritConst.CALL_SPIRIT_ID if a._proxy:getPreyStateById(d)>=4 then g.alertSuspend:
showAlert(lang"shen_89")return end if a._proxy:getCurPreyId()>=d or a._proxy:getCurCanFightId()>=d then g.alertSuspend:
showAlert(lang"shen_90")return end g.moduleManager.open(g.panelNameConst.preySpiritCallPanel,{callCb=function()a:
_refreshLayout()end})end function _stopAutoHandler(a)a:_resetAutoStatus(false)end function _resetAutoStatus(a,b)a._isAuto=b a
._stopAutoPreyBtn:setVisible(b)a._autoPreyBtn:setVisible(not b)a._autoController:resetAutoStatus(b)local c=a._layout:
getUIByName"Button_spirit_once"c:setTouchEnabled(not b)local d=g.mainData.userdata.level local e=g.databaseManager.
currentConfigReader:getFastPreySpiritLvLimit()local f=a._layout:getUIByName"Button_fast_spirit"if false then f:setVisible(
false)else f:setVisible(true)a._stopAutoPreyBtn:setVisible(false)a._autoPreyBtn:setVisible(false)end end function
_nextAutoPrey(a)if a._proxy:getCurPreyId()==0 then return end if not a._autoController:checkIsAuto()then return end a:
_preySpiritHandler()end function _autoHandler(a)if a._isMotionPlaying then return end local b=g.mainData.userdata.level local
c=g.databaseManager.currentConfigReader:getAutoPreySpiritLevelLimit()if b<c then g.alertSuspend:showAlert(string.format(lang
"shen_91",c))return end a:_resetAutoStatus(true)a:_nextAutoPrey()end function _newSpiritMotion(a)local b=a.
_rotateListItemAdapter:getCellByIndex(a._proxy:getCurCanFightId())b:playNewSpiritMotion(function()a._isMotionPlaying=false a:
_refreshLayout()a._isMotionPlaying=false g.loadingManager:hideBlankLoading()a:nextGuide()end)end function
_fightSuccessMotion(a)local b=a._rotateListItemAdapter:getCellByIndex(a._rotateListItemAdapter:getSelectedIndex())b:
playFightSuccessMotion(function()a:_refreshLayout()a._isMotionPlaying=false g.loadingManager:hideBlankLoading()end)end
function _refreshSpiritItems(a)if a._listViewAdapter then a._listViewAdapter:setDataAndJumpToPercent(a._proxy:
getAllSpiritItems(),100)end end function _preySpiritHandler(a)local b=a._proxy:getCurPreyId()local c=function(c)if not a.
_autoController then return end if a._proxy:getCurCanFightId()==PreySpiritConst.FIRST_PREY_PIRIT_ID then a:_newSpiritMotion()
else local d=a._autoController:checkIsAuto()local e=function()if a._proxy:getCurPreyId()==0 then local c=a.
_rotateListItemAdapter:getCellByIndex(b)if c then c:refreshLayout()end local e=a._proxy:getCurCanFightId()if e~=g.mainData.
preySpiritData:getFailTid()then a._rotateListItemAdapter:jumpToIndex(e)a:_moveEndCb()a:_newSpiritMotion()end else if b~=a.
_proxy:getCurPreyId()then if b<a._proxy:getCurPreyId()and not d then local f=g.databaseManager.preySpiritReader:
getPreySpiritDto(a._proxy:getCurPreyId())a._unlockMotionManager:show(f.effectName)end local h=a._rotateListItemAdapter:
getCellByIndex(b)if h then h:refreshLayout()end a._rotateListItemAdapter:jumpToIndex(a._proxy:getCurPreyId())a:_moveEndCb()
local i=a._rotateListItemAdapter:getCellByIndex(a._proxy:getCurPreyId())if i then i:playFightSuccessMotion(function()end,true
)end end end end local f=c[1][2]a._listViewAdapter:addData{isTemp=true,templateId=f,num=1}a._listViewAdapter:jumpToPercent(
100)local h=a._listViewAdapter:getCellByIndex(a._listViewAdapter:getDataLength())local i=a._rotateListItemAdapter:
getCellByIndex(b)if not h or not i then a:_refreshLayout()a._isMotionPlaying=false if a._autoController:checkIsAuto()then a:
_nextAutoPrey()end return end i:playPreySuccessMotion(f,h:convertToWorldSpace(ccp(40,40)),e,function()if h and h.forceShow
then h:forceShow()end if not a._autoController:checkIsAuto()then a:_refreshSpiritItems()end if a._proxy:getCurPreyId()==0
then local b=a._proxy:getCurCanFightId()if b==g.mainData.preySpiritData:getFailTid()then a:_refreshLayout()a._isMotionPlaying
=false g.loadingManager:hideBlankLoading()end else a:_refreshLayout()a._isMotionPlaying=false g.loadingManager:
hideBlankLoading()a:nextGuide()end if a._autoController:checkIsAuto()then a:_nextAutoPrey()end end,b<a._proxy:getCurPreyId())
end end if not a._autoController:checkIsAuto()then a:_refreshSpiritItems()end a._isMotionPlaying=true a._proxy:preySpirit(c,
nil,a._autoController:checkIsAuto(),function()a._isMotionPlaying=false a:_resetAutoStatus(false)end)end function
_laterFightHandler(a)a._proxy:laterFight(function()a:_refreshLayout()a._isMotionPlaying=false a:_nextAutoPrey()end)end
function _fightHandler(a)a:_resetAutoStatus(false)a:nextGuide()local b=function(b)if b and b.isSuccess then g.guideManager:
nextStep(a._guideDto,false)g.loadingManager:hideBlankLoading()a:_fightSuccessMotion()else g.guideManager:nextStep(a._guideDto
,true)a:_refreshLayout()end end a._proxy:fight(b)end function _formationHandler(a)a:nextGuide()g.moduleManager.open(g.
sceneNameConst.formationScene,nil,true)end _B(_M,"_spiritHandler",1120)function clear(a)a._proxy:setLockChangeBag(false)g.
mainData.preySpiritData:unbindSetter("showRedPointCall",a)a._proxy:setPreyPanel(nil)a:stopAllActions()removeNotification(
PreySpiritConst.SPIRIT_HERO_ITEM_TOUCHED,a)removeNotification(PreySpiritConst.ITEM_CLICK_END,a)removeNotification(
PreySpiritConst.PREY_SPIRIT_QUICK_END,a)if a._listViewAdapter then a._listViewAdapter:dispose()a._listViewAdapter=nil end if
a._rotateListItemAdapter then a._rotateListItemAdapter:dispose()a._rotateListItemAdapter=nil end if a._lessTimeTip then a.
_lessTimeTip:dispose()a._lessTimeTip=nil end if a._otherView then a._otherView:dispose()a._otherView=nil end a:unregGuide()g.
assetManager:removeRes(PREY_SPIRIT_EFFECT_URL)g.assetManager:removeRes(liehunchangjingjiantouTX_1)g.assetManager:removeRes(
liehunchangjingjiantouTX_2)g.assetManager:removeRes(liehunchangjingjiantouTX_3)g.assetManager:removeRes(
liehunchangjingjiantouTX_4)super.clear(a)end function getName(a)return g.panelNameConst.preySpiritPanel end function
getGuideName(a)return"PreySpiritPanel"end _B(_M,"unregGuide",635,"nextGuide",833,"regGuide",634)function guideProcess(a,b)a.
_guideDto=b local c if b.subFlag==2 then local d=function()g.guideManager:nextStep(b)g.guideUIManager:lockScreen(ccp(0,0),0,0
)end local e=a._rotateListItemAdapter:getCellByIndex(1)local f=e:getGuideBtn()a:_guideLogic(f,8)e:regGuideNextStepCb(d)elseif
b.subFlag==3 then a:_guideLogic(a.btn_spirit,3)elseif b.subFlag==4 then g.guideUIManager:lockScreen(ccp(0,0),0,0)elseif b.
subFlag==5 then a:_guideLogic(a.btn_spirit)elseif b.subFlag==6 then elseif b.subFlag==8 then local h=function()g.guideManager
:nextStep(b)g.guideUIManager:lockScreen(ccp(0,0),0,0)end local i=a._rotateListItemAdapter:getCellByIndex(1)local j=i:
getGuideBtn()a:_guideLogic(j,8)i:regGuideNextStepCb(h)elseif b.subFlag==9 then a:_guideLogic(a.btn_zhenrong,9)elseif b.
subFlag==18 then a:nextGuide()end end function _guideLogic(a,b,c)local d,e=b:getPosition()local f=b:getSize()local h=b:
getParent():convertToWorldSpace(ccp(d,e))if c==8 then h=b:getParent():convertToWorldSpace(ccp(d+f.height/2,e+f.height/2-30))
end if c==3 then h=b:getParent():convertToWorldSpace(ccp(d,e-f.height/2))end if c==9 then h=b:getParent():
convertToWorldSpace(ccp(d-f.height/2,e+f.height/2))end h=g.util:adapterPosition(h,false)if a._guideDto.isLock then g.
guideUIManager:lockScreen(h,f.width/2,f.height/2)if a._guideDto.isBlackBg then g.guideUIManager:setBlack(h,f.width/2,f.height
/2)end end g.guideUIManager:showGuideFrame(h,f.width/2,f.height/2)end _B(_M,"guideClear",108)end)_R(
"game/modules/preySpirit/PreySpiritProxy",function(...)module(...,_SC"BaseProxy",_PS)BagConsts=_RM"bag.BagConst.BagConsts"
fightProxy=require"game.battle.fight.FightProxy":ins()CopyAccountDto=_RS"copy.CopyAccountDto"PreySpiritConst=_RM
"preySpirit.PreySpiritConst"AutoPreySpiritController=_RM"preySpirit.AutoPreySpiritController"function ctor(a)super.ctor(a
)regNotification(g.noteConst.BAG_DATA_CHANGE,a._bagChange,a)end function _bagChange(a)if a._lockChangeBag then return end a:
clearSpiritCache()end function setLockChangeBag(a,b)a._lockChangeBag=b end function essentialData(a)return{g.mainData.
preySpiritData,g.mainData.bagData,g.mainData.soulGeneralData}end _B(_M,"ins",951)function fight(a,b,c)local d=a:
getCurCanFightId()if d==0 then return end local e=g.databaseManager.preySpiritReader:getPreySpiritDto(d)g.loadingManager:
showDataLoading()g.network:sendMsg(g.netConst.CS_PREY_SPIRIT_ATTACK,function(d)g.loadingManager:hideDataLoading()if type(d)~=
"table"then return end a:_fightCb(e,d,b,c)end)end function _fightCb(a,b,c,d,e)fightProxy:clearData()fightProxy:setFightData(c
)local function f(c)g.network:sendMsg(g.netConst.CS_PREY_SPIRIT_PASS,function(f)a:_fightSuccess(f,d,e,c,b)end,{true,c,true})
end local function h(b)g.moduleManager.backScene()g.network:sendMsg(g.netConst.CS_PREY_SPIRIT_PASS,function(b)a:_doFightFail(
b,d,e,{isSuccess=false},false)end,{false,{},false})end local function i(b)g.network:sendMsg(g.netConst.CS_PREY_SPIRIT_PASS,
function(c)a:_fightFail(c,d,e,b)end,{false,{},true})end local j=g.databaseManager.copyReader:getCopyInfoById(b.fightId)local
k=j._fightInfo local l=j.attackControls fightProxy:setFightBaseData{bgPic=k.pic,bgSound=k.music,appearance_type=k.
appearance_type,dialog=k.dialog,fightCondition=k.judge,isJump=false}fightProxy:setFightOperateType(l)g.battleManager:
creatFight(g.fightConst.PREY_SPIRIT_FIGHT,{isNotShowBackBtn=(b.id==PreySpiritConst.FIRST_PREY_PIRIT_ID),successCb=f,failCb=i,
backCb=h})end function _fightSuccess(a,b,c,d,e,f)if b.result~=true then a:_fightFail(b,c,d,e)return end g.mainData.
preySpiritData:fightSuccess()local h=function()g.moduleManager.backScene()a:doCallBack(c,d,{isSuccess=true})end g.
moduleManager.open(g.panelNameConst.preySpiritOpenNewPanel,{id=f.id,closeCb=h})end function _fightFail(a,b,c,d,e)local f=
CopyAccountDto:new()f.type=CopyAccountDto.TYPE_FIGHT_PREY_SPIRIT f.backCb=function()g.moduleManager.backScene()a:
_doFightFail(b,c,d,{isSuccess=false},true)end g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=f})end function
_doFightFail(a,b,c,d,e,f)if f then local h=a:getCurCanFightId()local i=g.databaseManager.preySpiritReader:getPreySpiritDto(h)
local j=i.failRestoreCost if j and#j>0 then g.rewardManager:addRewardsByFixTb(j,false)g.alertSuspend:showAlert(string.format(
lang"shen_92",j[1][3]))end end local k=tonumber(b.nextTid)g.mainData.preySpiritData:setCurPreyId(k)g.mainData.preySpiritData:
fightFail()a:doCallBack(c,d,e)end function laterFight(a,b,c)if a:getLessFightTime()>0 then return end g.network:sendMsg(g.
netConst.CS_PREY_SPIRIT_PASS,function(d)a:_laterFightCb(d,b,c)end,{false,{},false})end function _laterFightCb(a,b,c,d)a:
_doFightFail(b,c,d,nil,false)end function preySpirit(a,b,c,d,e)if a:getCurCanFightId()==PreySpiritConst.FIRST_PREY_PIRIT_ID
then a:saveFirstPreyed()a:doCallBack(b,c)return end if g.mainData.bagData:bagIsFullByBagID(g.bagConsts.DB_BAG_SPIRIT)then if
e then e()end return end local f=a:getCurPreyId()local h=g.databaseManager.preySpiritReader:getPreySpiritDto(f)local i=h.
costArr if not g.mainData.preySpiritData:checkHasPreyed()then i={{g.priceTypeConst.COPPER,0,PreySpiritConst.FIRST_PREY_PRICE}
}end local j=a:checkIsFree()if j then i={}end if j or g.spendManager:checkIsEnoughByFixTb(i,true)then a._isPreying=true g.
network:sendMsg(g.netConst.CS_PREY_SPIRIT_PREY,function(e)a:_preySpiritCb(e,h,b,c,i,d)end,nil,d)else if e then e()end end end
function _preySpiritCb(a,b,c,d,e,f,h)a._isPreying=false g.spendManager:spendByFixTb(f)local i=tonumber(b.nextTid)g.mainData.
preySpiritData:setCurPreyId(i)g.mainData.preySpiritData:resetUsedFreeNum(b.useFreeCount)local j=a:groupDrops(b.drop)local k=j
[1][2]a:addSpiritCache(k)a:doCallBack(d,e,j)if h~=AutoPreySpiritController:ins():checkIsAuto()then return end
AutoPreySpiritController:ins():addAutoNum(1)local l=g.priceIconFactory:getNameByTable(j[1])local m=g.priceIconFactory:
getPriceQualityByTypeAndID(j[1][1],j[1][2])local n=g.qualityColourConst.getColorStrByQid(m)local o=string.format(
"<tp=1,c=fff8e0,fs=24,><>%s@|<tp=1,c=%s,fs=24,>%s@|<>%s@|",lang"gain",n,l,lang"shen_93")g.alertSuspend:showRichTextAlert(o)
end function callPreySpirit(a,b,c)local d,e=a:getPreyCallSpend()local f=function()local d=PreySpiritConst.CALL_SPIRIT_ID g.
network:sendMsg(g.netConst.CS_PREY_SPIRIT_CALL,function(e)a:_callPreySpiritCb(e,d,b,c)end,{d})end if e then local h=a:
getLessGoldCallNum()if h<1 then g.alertSuspend:showAlert(lang"shen_94")return end if g.spendManager:checkIsEnoughByInfo(d[1],
d[3],true)then f()end elseif g.spendManager:checkItemIsEnoughByInfo(d[2],d[3],true)then f()end end function
_callPreySpiritCb(a,b,c,d,e)local f,h=a:getPreyCallSpend()if h then g.spendManager:spendByInfo(f[1],f[3])g.mainData.
preySpiritData:addPreyedGoldNum(1)end g.mainData.preySpiritData:setCurPreyId(c)AudioEngine.playEffectByID(g.soundConst.
SOUND_BUY_SUCCESS)g.alertSuspend:showAlert(lang"shen_95")a:doCallBack(d,e)end function preyNum10(a,b,c,d)if a:
checkCanPreyMulNum(PreySpiritConst.SPIRIT_MUL_NUM)and(not a._isPreying)then local e=g.databaseManager.currentConfigReader.
getRawConfig and g.databaseManager.currentConfigReader:getRawConfig()or g.databaseManager.currentConfigReader:getRowById(1)
local f=(e and tonumber(e.spirit10_lv))or 50 local h=(e and tonumber(e.spirit10_vip_lv))or 3 if tonumber(g.mainData.userdata.
level or 0)<f and tonumber(g.mainData.userdata.vip or 0)<h then a:preySpirit(b,c,false)return end g.network:sendMsg(g.
netConst.CS_PREY_SPIRIT_PREY_NUM,function(e)a:_preyNum10Cb(e,b,c,d)end,{PreySpiritConst.SPIRIT_MUL_NUM,d})end end function
_preyNum10Cb(a,b,c,d,e)if b then a:clearSpiritCache()g.spendManager:spendByFixTb(b.cost)g.mainData.preySpiritData:
resetUsedFreeNum(b.useFreeCount)local f=tonumber(b.nextTid)g.mainData.preySpiritData:setCurPreyId(f)local h={}for i,j in
pairs(b.drop)do if j.item then for k,l in pairs(j.item)do table.insert(h,{g.priceTypeConst.ITEM,tonumber(k),tonumber(l)})end
end end local m=0 for n,o in pairs(b.cost)do if o[1]==g.priceTypeConst.COPPER then m=m+o[2]end end local p=g.databaseManager.
currentConfigReader:getPreySpiritCallSpend()[1]if b.autoCallNum and b.autoCallNum>0 then p={{p[1],p[2],p[3]*b.autoCallNum}}
else p=nil end g.moduleManager.open(g.panelNameConst.gainItemListInfoSpiritPanel,{items=h,closeCb=c,spend={{g.priceTypeConst.
COPPER,0,m}},spend2=p})local q=b.exploreList a:showPreyList(q,f)end end function showPreyList(a,b,c,d)local e={}if d then e=b
else for f,h in ipairs(b)do if h>=PreySpiritConst.CALL_SPIRIT_ID then e[h]=e[h]or 0 e[h]=e[h]+1 end end end local i={}for j,k
in pairs(e)do local l=g.qualityColourConst.getColorStrByQid(j+1)local m=g.databaseManager.preySpiritReader:getPreySpiritDto(j
)local n=m.name i[#i+1]=string.format("<tp=1,c=fff8e0,fs=24,><>%s@|<tp=1,c=%s,fs=24,>%s@|<tp=1,c=42cd46,fs=24,>%d@|<>%s@|",
lang"shen_114",l,n,k,lang"shen_115")end if#b<PreySpiritConst.SPIRIT_MUL_NUM or d then if a:getPreyStateById(c)>=4 then local
o=g.qualityColourConst.getColorStrByQid(c+1)local p=g.databaseManager.preySpiritReader:getPreySpiritDto(c)local q=p.name i[#i
+1]=string.format("<tp=1,c=fff8e0,fs=24,><>%s@|<tp=1,c=%s,fs=24,>%s@|<>%s@|",lang"shen_116",o,q,lang"shen_117")end end if#i>0
then g.alertSuspend:showRichTextAlert(i[#i])end end function checkCanPreyMulNum(a,b)if not a:checkHasOpenPreyMulNum(true)then
return false end local c=PreySpiritConst.FIRST_PREY_PIRIT_ID if a:getPreyStateById(c)>=4 then g.alertSuspend:showAlert(lang
"shen_109")return false end c=a:getCurPreyId()if c==0 then g.alertSuspend:showAlert(lang"shen_111")return false end if g.
mainData.bagData:bagIsFullByBagID(g.bagConsts.DB_BAG_SPIRIT)then return false end local d=PreySpiritConst.MAX_SPIRIT_ID local
e=g.databaseManager.preySpiritReader:getPreySpiritDto(d)local f=e.costArr local h={{g.priceTypeConst.COPPER,g.databaseManager
.currentConfigReader:getPreySpiritMulCopperLimit()}}if g.spendManager:checkIsEnoughByFixTb(h,true)then return true else g.
alertSuspend:showAlert(string.format(lang"shen_112",g.util.dealNumToWanStr(h[1][2])))return false end end _B(_M,
"checkHasOpenPreyMulNum",710)function getCurPreyId(a)return g.mainData.preySpiritData:getCurPreyId()end function
getCurCanFightId(a)return g.mainData.preySpiritData:getCurCanFightId()end function getPreyStateById(a,b)return g.mainData.
preySpiritData:getPreyStateById(b)end function getLessFightTime(a)local b=g.mainData.preySpiritData:getAttackBeginTime()if b
==0 then return 0 end local c=a:getCurCanFightId()if c==0 then return 0 end local d=g.databaseManager.preySpiritReader:
getPreySpiritDto(c)local e=b+d.canAttackTimeLimit return e-g.timeManager:getServerTime()end function getAllSpiritItems(a)if a
._spiritCache then return a._spiritCache end local b=function(a,b)return a.time<b.time end local c=g.util:getBagMapByType(
BagConsts.BAG_SPIRIT,b)local d={}local e=0 for f,h in ipairs(c)do for i=1,h.num do e=e+1 d[e]={templateId=h.templateId,num=1,
id=h.id}end end a._spiritCache=d return d end function addSpiritCache(a,b)if a._spiritCache then a._spiritCache[#a.
_spiritCache+1]={templateId=b,num=1}end end function clearSpiritCache(a)a._spiritCache=nil end _B(_M,"groupDrops",6073)
function getIsFirstPreyed(a)return g.mainData.configData:getConfig"preyspirit_is_first_preyed"or(a:getPreyStateById(1)<3)end
function saveFirstPreyed(a)g.mainData.configData:setConfig("preyspirit_is_first_preyed",true)end function getPreyCallSpend(a)
local b=g.databaseManager.currentConfigReader:getPreySpiritCallSpend()[1]local c=a:checkIsGoldCall()if c then b=g.
databaseManager.currentConfigReader:getPreySpiritCallSpendGold()[1]end return b,c end function checkIsGoldCall(a)local b=g.
databaseManager.currentConfigReader:getPreySpiritCallSpend()[1]return not g.spendManager:checkItemIsEnoughByInfo(b[2],b[3],
false)end function getLessGoldCallNum(a)return g.databaseManager.vipReader:getPreySpiritGoldBuyNum(g.mainData.userdata.vip)-g
.mainData.preySpiritData:getPreyedGoldNum()end function setPreySuccessSoundId(a,b)a._preySuccessSoundId=b end function
clearPreySuccessSoundId(a)if a._preySuccessSoundId then AudioEngine.stopEffect(a._preySuccessSoundId)a._preySuccessSoundId=
nil end end function getLessFreeNum(a)return g.mainData.preySpiritData:getLessFreeNum()end function checkIsFree(a)local b=a:
getLessFreeNum()local c=a:getCurPreyId()local d=a:getPreyStateById(c)return b>0 and c<PreySpiritConst.CALL_SPIRIT_ID and d<=3
end function setPreyPanel(a,b)a._preyPanel=b end function getPreyPanel(a)return a._preyPanel end function doCallBack(a,b,c,d)
if b then if c then b(c,d)else b(d)end end end function checkGameATCanPreyMulNum(a,b)if not a:checkHasOpenPreyMulNum(true)
then return false end local c=PreySpiritConst.FIRST_PREY_PIRIT_ID if a:getPreyStateById(c)>=4 then return false end c=a:
getCurPreyId()if c==0 then return false end if g.mainData.bagData:bagIsFullByBagID(g.bagConsts.DB_BAG_SPIRIT)then return
false end local d=PreySpiritConst.MAX_SPIRIT_ID local e=g.databaseManager.preySpiritReader:getPreySpiritDto(d)local f=e.
costArr local h={{g.priceTypeConst.COPPER,g.databaseManager.currentConfigReader:getPreySpiritMulCopperLimit()}}if g.
spendManager:checkIsEnoughByFixTb(h,true)then return true else return false end end end)_R(
"game/modules/preySpirit/PreySpiritUnlockMotion",function(...)module(...,seeall("lib.Class"),_PS)PreySpiritProxy=_RM
"preySpirit.PreySpiritProxy"function show(a,b)local c=PreySpiritProxy:ins():getPreyPanel()local d=function()AudioEngine.
playEffectByID(472)PreySpiritProxy:ins():clearPreySuccessSoundId()a._motionContainer=Layout:create()c:addChild(a.
_motionContainer)a._motionContainer:setPosition(ccp(568,447+55))local d="zhanhunjiesuoTX_jiesuo"a:_loadRes(d)local e=g.
uiEffectUtil:playArmatureOnce(d,d,ccp(0,0),1,a._motionContainer,1)local f=ImageView:create()a._motionContainer:addChild(f,2)f
:loadTexture(string.format("%spublic_word_%s.png",g.resPathConst.PublicWordSource,b))d="zhanhunjiesuoTX"a:_loadRes(d)g.
uiEffectUtil:playArmatureOnce(d,d,ccp(0,0),1,a._motionContainer,3)local h=f g.uiEffectUtil:playFadeOut(h,25,35)g.uiEffectUtil
:playMoveToThenBack(h,1,4,-187,0,6,-50,0)h:setVisible(true)h=e g.uiEffectUtil:playFadeOut(h,25,35)g.uiEffectUtil:
playMoveToThenBack(h,1,4,-187,0,6,-50,0)h:setVisible(true)end g.uiEffectUtil:delayDoCallback(c,1,d)end _B(_M,"_loadRes",5229,
"_clearAllArmature",3916)function dispose(a)a:_clearAllArmature()end end)_R(
"game/modules/preySpirit/fastPrey/PreySpiritFastItemCell",function(...)module(...,_SU"BaseListViewCell",_PS)
PreySpiritFastProxy=_RM"preySpirit.fastPrey.PreySpiritFastProxy"function ctor(a)super.ctor(a)a._proxy=PreySpiritFastProxy:
ins()a:_initLayout()end function _initLayout(a)a._layout=g.baseJsonUI:new("UI_get_spirit_fast_spirit_cell")a:addChild(a.
_layout)a._numLbl=a._layout:getUIByName("Label_num")a._titleImg=a._layout:getUIByName("Image_title")a.label_des3=a._layout:
getUIByName("Label_des3")if(a._proxy:checkOpenTransPurple())then a.label_des3:setText(lang("translate_1581"))end local b=a.
_layout:getUIByName("Button_spirit")b:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a._layout:addEvent(a:_createEvents())a.
_layout:addTouchBeginSoundMap(a:_createSounds())end function _createSounds(a)local b={}b["Button_spirit"]=g.soundConst.
SOUND_UI_NORMAL_BACK return b end function _createEvents(a)local b={}b["Button_spirit"]=function()a:_preySpiritHandler()end
return b end function _preySpiritHandler(a)a._proxy:preySpirit(a._data)end function setData(a,b,c)super.setData(a,b,c)a._data
=b local d=b.num a._numLbl:setText(string.format(lang("translate_832"),d))a._numLbl:setColor(b.color)a._titleImg:loadTexture(
string.format("%s%s%d.png",g.resPathConst.PublicWordSource,"public_word_spirit_",d))end end)_R(
"game/modules/preySpirit/fastPrey/PreySpiritFastPanel",function(...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter
=require"ui.ListViewWithBaseCellAdapter"PreySpiritFastItemCell=_RM"preySpirit.fastPrey.PreySpiritFastItemCell"
PreySpiritFastProxy=_RM"preySpirit.fastPrey.PreySpiritFastProxy"function ctor(a,b,c)super.ctor(a,b)a._proxy=
PreySpiritFastProxy:ins()a._proxy:initAutoSpendItemState()a:_initLayout()a:setOutSideClose(true)end function _initLayout(a)a.
_layout=g.baseJsonUI:new"UI_get_spirit_fast_spirit"a:addWidget(a._layout)a:_initCheckBox()local b=a._layout:getUIByName
"Label_title"g.util.addLabelStroke(b,ccc3(0x4f,0x20,0))a._tipsLbl=a._layout:getUIByName"Label_des2"a.panel_use=a._layout:
getUIByName"Panel_use"a.panel_advance=a._layout:getUIByName"Panel_advance"if a._proxy:checkOpenTransPurple()==false then a.
panel_advance:setVisible(false)a.panel_use:setPositionX(-153)end a._listViewAdapter=ListViewWithBaseCellAdapter:new()a.
_listViewAdapter:regUI(a._layout:getUIByName"ListView_show",PreySpiritFastItemCell,202,155)local c={}local d=100 local e=
ccc3(0x18,0xc7,0xfd)local f=g.databaseManager.currentConfigReader:getFastPreySpiritLimitConfigByNum(d)c[#c+1]={num=d,color=e,
vip=f[1],level=f[2]}d=500 e=ccc3(0xff,0x34,0xf6)f=g.databaseManager.currentConfigReader:getFastPreySpiritLimitConfigByNum(d)c
[#c+1]={num=d,color=e,vip=f[1],level=f[2]}a._listViewAdapter:resetData(c)a:_refreshTips(c[#c])end function _refreshTips(a,b)
local c=string.format(lang"translate_833",b.vip,b.level,b.num)a._tipsLbl:setText(string.format("(%s)",c))end function
_initCheckBox(a)a._checkBox=a._layout:getUIByName"CheckBox_5"local function b(b,c)AudioEngine.playEffectByID(g.soundConst.
SOUND_SELECTED)a._proxy:resetAutoSpendItemState(a._checkBox:getSelectedState())end a._checkBox:addEventListenerCheckBox(b)a.
_checkBox:setSelectedState(a._proxy:getAutoSpendItemState())a.checkBox_advance=a._layout:getUIByName"CheckBox_advance"a.
_proxy:setIsTransPurple(false)a.checkBox_advance:setSelectedState(a._proxy.isTransPurple)local c=function(b,c)AudioEngine.
playEffectByID(g.soundConst.SOUND_SELECTED)a._proxy:setIsTransPurple(a.checkBox_advance:getSelectedState())end a.
checkBox_advance:addEventListenerCheckBox(c)end _B(_M,"clear",221)function getName(a)return g.panelNameConst.
preySpiritFastPanel end end)_R("game/modules/preySpirit/fastPrey/PreySpiritFastProxy",function(...)module(...,seeall
"lib.Class",_PS)PreySpiritProxy=_RM"preySpirit.PreySpiritProxy"PreySpiritConst=_RM"preySpirit.PreySpiritConst"_B(_M,"ins",951
)function ctor(a)super.ctor(a)a._preySpiritProxy=PreySpiritProxy:ins()a:initAutoSpendItemState()end function
initAutoSpendItemState(a)a:resetAutoSpendItemState(false)end function getAutoSpendItemState(a)return a._autoSpendItem end
function resetAutoSpendItemState(a,b)a._autoSpendItem=b end function setIsTransPurple(a,b)a.isTransPurple=b end function
checkOpenTransPurple(a)if true then return true end end function preySpirit(a,b)if not a:checkOpenCondition(b)then g.
alertSuspend:showAlert(string.format(lang"translate_833",b.vip,b.level,b.num))return end local c=PreySpiritConst.
FIRST_PREY_PIRIT_ID if a._preySpiritProxy:getPreyStateById(c)>=4 then g.alertSuspend:showAlert(lang"shen_109")return false
end c=a._preySpiritProxy:getCurPreyId()if c==0 then g.alertSuspend:showAlert(lang"shen_111")return false end if g.mainData.
bagData:bagIsFullByBagID(g.bagConsts.DB_BAG_SPIRIT)then return false end local d=b.num local e={{g.priceTypeConst.COPPER,g.
databaseManager.currentConfigReader:getFastPreySpiritCopperLimitByNum(d)}}if not g.spendManager:checkIsEnoughByFixTb(e,true)
then g.alertSuspend:showAlert(string.format(lang"translate_834",g.util.dealNumToWanStr(e[1][2]),d))return false end local f=g
.databaseManager.currentConfigReader.getRawConfig and g.databaseManager.currentConfigReader:getRawConfig()or g.
databaseManager.currentConfigReader:getRowById(1)local h=(f and tonumber(f.fast_spirit_openLV))or 80 local i=(g.
databaseManager.currentConfigReader.getRawFastPreySpiritLimitConfigByNum and g.databaseManager.currentConfigReader:
getRawFastPreySpiritLimitConfigByNum(b.num))or{6,90}local j=tonumber(g.mainData.userdata.level or 0)local k=tonumber(g.
mainData.userdata.vip or 0)local l=false local m=(f and f.fast_spirit_advance_openLv)or(g.mainData.userdata.currentConfig and
g.mainData.userdata.currentConfig.fast_spirit_advance_openLv)if type(m)=="table"then if j>=(tonumber(m[1])or 999)or k>=(
tonumber(m[2])or 99)then l=true end else l=true end local n=(a.isTransPurple and l)or false if j>=h and(j>=(tonumber(i[2])or
90)or k>=(tonumber(i[1])or 6))then g.network:sendMsg(g.netConst.CS_PREY_SPIRIT_PREY_QUICK,function(c)a:_preySpiritCb(c,b)end,
{b.num,a:getAutoSpendItemState(),n})return end local o=(g.databaseManager.currentConfigReader.
getRawFastPreySpiritLimitConfigByNum and g.databaseManager.currentConfigReader:getRawFastPreySpiritLimitConfigByNum(100))or{6
,80}if j>=h and(j>=(tonumber(o[2])or 80)or k>=(tonumber(o[1])or 6))then local p={num=100,color=b.color,vip=b.vip,level=b.
level}g.network:sendMsg(g.netConst.CS_PREY_SPIRIT_PREY_QUICK,function(b)a:_preySpiritCb(b,p)end,{100,a:getAutoSpendItemState(
),n})return end g.moduleManager.close(g.panelNameConst.preySpiritFastPanel)a._preySpiritProxy:preyNum10()end function
_preySpiritCb(a,b,c)if not b then return end g.moduleManager.close(g.panelNameConst.preySpiritFastPanel)g.spendManager:
spendByFixTb(b.cost)g.mainData.preySpiritData:resetUsedFreeNum(b.useFreeCount)local d=tonumber(b.nextTid)g.mainData.
preySpiritData:setCurPreyId(d)local e={}for f,h in pairs(b.dropRet)do if f=="item"then for i,j in pairs(h)do table.insert(e,{
g.priceTypeConst.ITEM,tonumber(i),tonumber(j)})end end end local k=0 for l,m in pairs(b.cost)do if m[1]==g.priceTypeConst.
COPPER then k=k+m[2]end end local n=0 if b.autoCallNum and b.autoCallNum>0 then local o=g.databaseManager.currentConfigReader
:getPreySpiritCallSpend()[1]n=o[3]*b.autoCallNum end local p=b.explore a._preySpiritProxy:showPreyList(p,d,true)local q={}
local r=0 for s,t in pairs(b.quailtyNum)do r=r+1 q[r]={tonumber(s),t}end if b.spirit_coin and b.spirit_coin>0 then table.
insert(e,{g.priceTypeConst.SPIRIT_COIN,0,0})end local u={}u.drop=e u.num=c.num u.itemExp=b.spirit_coin u.copper=k u.
guanYuLingNum=n u.qualityNumArr=q u.lastData=c g.mainData.userdata:addSpiritCoin(b.spirit_coin)g.moduleManager.open(g.
panelNameConst.preySpiritFastRewardPanel,{data=u})sendNotification(PreySpiritConst.PREY_SPIRIT_QUICK_END)end _B(_M,
"checkOpenCondition",710)function getVipLevel(a)return g.mainData.userdata.vip end function getUserLevel(a)return g.mainData.
userdata.level end end)_R("game/modules/preySpirit/fastPrey/PreySpiritFastRewardItemCell",function(...)module(...,_SU
"BaseListViewCell",_PS)PreySpiritConst=_RM"preySpirit.PreySpiritConst"GainItemSpiritCell=_RM"uiModule.GainItemSpiritCell"
PreySpiritFastProxy=_RM"preySpirit.fastPrey.PreySpiritFastProxy"function ctor(a)super.ctor(a)a._proxy=PreySpiritFastProxy:
ins()a._item=GainItemSpiritCell:new()a._item:isFastPreySpirit(true)a:addChild(a._item)a._expNumLbl=Label:create()a._expNumLbl
:setFontSize(20)a._expNumLbl:setColor(ccc3(0xff,0xff,0xff))a._expNumLbl:setAnchorPoint(CCPoint(0.5,0.5))a._expNumLbl:setText(
"600")a:addChild(a._expNumLbl)g.util.addLabelStrokeHex(a._expNumLbl,"000000")a._expNumLbl:setPosition(ccp(40+60,58))end
function setShowImmediate(a,b)a._item:setShowImmediate(b)end function showData(a)a._item:showData()a:_refreshStatus()end
function showSpiritEffect(a,b)a._item:showSpiritEffect(b)end _B(_M,"setSelected",36)function setExp(a,b,c)a._expItemId=
tonumber(c)a._expNumLbl:setText(b)end function _refreshStatus(a)if a._itemType==g.priceTypeConst.SPIRIT_COIN then a.
_expNumLbl:setVisible(true)a._item:setPositionY(-18)else a._expNumLbl:setVisible(false)a._item:setPositionY(0)end a:setSize(
CCSize(1,1))end function setData(a,b,c)super.setData(a,b,c)a._data=b a._item:setData(b,c)a._itemTid=tonumber(b[2])a._itemType
=tonumber(b[1])a:_refreshStatus()end end)_R("game/modules/preySpirit/fastPrey/PreySpiritFastRewardPanel",function(...)module(
...,_SU"BasePanel",_PS)PreySpiritConst=_RM"preySpirit.PreySpiritConst"ListViewWithBaseCellAdapter=require
"ui.ListViewWithBaseCellAdapter"PreySpiritFastRewardItemCell=_RM"preySpirit.fastPrey.PreySpiritFastRewardItemCell"
PreySpiritFastRewardQualityCell=_RM"preySpirit.fastPrey.PreySpiritFastRewardQualityCell"PreySpiritFastProxy=_RM
"preySpirit.fastPrey.PreySpiritFastProxy"zhanhunshilianchouTX_zi="common/zhanhunshilianchouTX_zi"zhanhunshilianchouTX_cheng=
"common/zhanhunshilianchouTX_cheng"wupinhuode_guangxian_1="gainItem/wupinhuode_guangxian_1"dangewupinhuode_baoguang_1=
"gainItem/dangewupinhuode_baoguang_1"dangewupinhuode="gainItem/dangewupinhuode"zhanhunshilianchouTX_bao=
"common/zhanhunshilianchouTX_bao"function ctor(a,b,c)super.ctor(a,b) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._proxy=PreySpiritFastProxy:ins()g.assetManager:loadRes(
zhanhunshilianchouTX_zi)g.assetManager:loadRes(zhanhunshilianchouTX_cheng)g.assetManager:loadRes(wupinhuode_guangxian_1)g.
assetManager:loadRes(dangewupinhuode_baoguang_1)g.assetManager:loadRes(dangewupinhuode)g.assetManager:loadRes(
zhanhunshilianchouTX_bao)a._bgLayer=Layout:create()a:addChild(a._bgLayer)a._data=c.data a:_initLayout()a:setBlackBg()a:
_refreshLayout()end function _clearRes(a)g.assetManager:removeRes(zhanhunshilianchouTX_zi)g.assetManager:removeRes(
zhanhunshilianchouTX_cheng)g.assetManager:removeRes(wupinhuode_guangxian_1)g.assetManager:removeRes(
dangewupinhuode_baoguang_1)g.assetManager:removeRes(dangewupinhuode)g.assetManager:removeRes(zhanhunshilianchouTX_bao)end
function _initLayout(a)a._layout=g.baseJsonUI:new"UI_get_spirit_get"a:addWidget(a._layout)a._layout:addEvent(a:_createEvents(
))a._copperNumLbl=a._layout:getUIByName"Label_money_num"a._guanYuLingNumLbl=a._layout:getUIByName"Label_item_num"a._bgImg=a.
_layout:getUIByName"Image_bg1"a._tipsPanel1=a._layout:getUIByName"Panel_show"a._tipsPanel2=a._layout:getUIByName"Panel_show2"
a._tipsLbl1=a._layout:getUIByName"Label_tips1"a._tipsLbl2=a._layout:getUIByName"Label_des1"a._continueBtn=a._layout:
getUIByName"Button_goon"a._continueBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a._itemListViewAdapter=
ListViewWithBaseCellAdapter:new()a._itemListViewAdapter:regUI(a._layout:getUIByName"ListView_show",
PreySpiritFastRewardItemCell,130,10,5,130,20)a._itemListViewAdapter:regCellCreater(a._createListViewCell,a)a.
_itemListViewAdapter:setBoundariesGap(25,40,155,0)a._qualityNumListViewAdapter=ListViewWithBaseCellAdapter:new()a.
_qualityNumListViewAdapter:regUI(a._layout:getUIByName"ListView_info_show",PreySpiritFastRewardQualityCell,25,5,3,233,1)end
function _createListViewCell(a,b,c)local d=a._itemListViewAdapter:getCellByCellTypeFromPool"PreySpiritFastRewardItemCellType"
if d~=nil then d:setExp(a._data.itemExp,a._data.expItemId)d:setShowImmediate(a._isMotionEnd)return d end d=
PreySpiritFastRewardItemCell:new()d:setCellType"PreySpiritFastRewardItemCellType"d:setExp(a._data.itemExp,a._data.expItemId)d
:setShowImmediate(a._isMotionEnd)return d end function _refreshLayout(a)AudioEngine.playEffectByID(200)local b=a._data.num a.
_tipsLbl1:setText(string.format(lang"translate_835",b))a._tipsLbl2:setText(string.format(lang"translate_836",b))a.
_continueBtn:setTitleText(string.format(lang"translate_837",b))a._copperNumLbl:setText(g.util.dealNumToWanStr(a._data.copper)
)a._guanYuLingNumLbl:setText(string.format(lang"translate_838",a._data.guanYuLingNum))a:_startMotion()end function
_startMotion(a)if a._wupinhuodeEffect then a._wupinhuodeEffect:removeFromParentAndCleanup(true)a._wupinhuodeEffect=nil end a.
_isMotionEnd=true a:setOutSideClose(true,true)a._itemListViewAdapter:resetData{}a._itemListViewAdapter:jumpToPercent(0)a.
_qualityNumListViewAdapter:resetData{}a:_itemMotion()end function moveMotion(a,b,c)a._itemListViewAdapter:
setTouchMovedEnabled(false)local d=function()a._itemListViewAdapter:setTouchMovedEnabled(true)a:_itemMotionEnd()end a:
showItemsByStep(b,d,.15)end function showItemsByStep(a,b,c,d)a._isMotionEnd=true if b then for e=1,#b do b[e]:showData()b[e]:
setVisible(true)b[e]:showSpiritEffect(true)end if#b>5 and a._itemListViewAdapter then a._itemListViewAdapter:jumpToPercent(
100)end end if c then c()end end function _itemMotionEnd(a)a._tipsPanel1:setVisible(true)a._tipsPanel2:setVisible(true)local
b=a._data.qualityNumArr table.sort(b,function(a,b)return a[1]>b[1]end)a._qualityNumListViewAdapter:resetData(b)a._continueBtn
:setVisible(true)a:_motionEnd()end function _motionEnd(a)a:setOutSideClose(true,true)end function _createEvents(a)local b={}b
.Button_goon=function()a:_repreySpiritHandler()AudioEngine.playEffectByID(2)end return b end function _repreySpiritHandler(a)
a._proxy:preySpirit(a._data.lastData)end function reOpen(a,b)a._data=b.data a:_refreshLayout()super.reOpen(a,b)end function
clear(a)a:_clearRes()super.clear(a)end function getName(a)return g.panelNameConst.preySpiritFastRewardPanel end if not
_patchedDeepAudit3V1_scripts_game_modules_preySpirit_fastPrey_PreySpiritFastRewardPanel_lua then
_patchedDeepAudit3V1_scripts_game_modules_preySpirit_fastPrey_PreySpiritFastRewardPanel_lua=true function _itemMotion(a)local
b=(a._data and a._data.drop)or{}a._itemListViewAdapter:resetData(b)local c=a._itemListViewAdapter:getShowAllCell()if not c or
#c==0 or not c[1]or not c[1]:getParent()then a:_itemMotionEnd()return end local d=CCDirector:sharedDirector():
getRunningScene():convertToNodeSpace(ccp(568,320))local e=c[1]:getParent():convertToNodeSpace(d)a:moveMotion(c,ccp(e.x-70,e.y
-45))end end end)_R("game/modules/preySpirit/fastPrey/PreySpiritFastRewardQualityCell",function(...)module(...,_SU
"BaseListViewCell",_PS)PreySpiritFastProxy=_RM"preySpirit.fastPrey.PreySpiritFastProxy"SPIRIT_QUALITY_NAME={lang(
"translate_826"),lang("translate_827"),lang("translate_828"),lang("translate_829"),lang("decompose_orange_spirit"),lang(
"translate_830"),}function ctor(a)super.ctor(a)a._proxy=PreySpiritFastProxy:ins()a._layout=Layout:create()a:addChild(a.
_layout)end function setData(a,b,c)super.setData(a,b,c)a._layout:removeAllChildrenWithCleanup(true)a._data=b local d=a._data[
1]local e=a._data[2]local f=SPIRIT_QUALITY_NAME[d]local h=g.qualityColourConst.getColorStrByQid(d)local i=string.format(lang(
"translate_831"),h,f,e)local j,k=g.richTextUtil:hypertextToTable(i)local l=g.richTextUtil:createRichTextFromTable(j,nil,k)l:
setAnchorPoint(CCPoint(0,0))a._layout:addChild(l)end end)
