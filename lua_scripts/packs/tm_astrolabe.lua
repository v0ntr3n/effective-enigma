local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RT=_P.rt local _RU=_P.ru
_R("game/game_TM/modules_TM/astrolabe/AstrolabeAllStarLightenPage",function(...) module(...,_SU"BaseUI",_PS)LabelTyperDecorate=require"ui.LabelTyperDecorate"AstrolabeRewardIcon=_RT"astrolabe.AstrolabeRewardIcon"MAX_STAR_NUM=8
_B(_M,"ctor",1012,"_initLayout",7990)
_BT(_M,"_initLihui",7747)
_B(_M,"getSize",656,"resetData",5917,"_startMotion",8363,"_startAttrDesMotion",7649)
_BT(_M,"_startAttrLastDesMotion",5273,"_starRewardIconMotion",7955)
_B(_M,"_addStarAnimation",7278) _BT(_M,"_groupAttrInfoByArr_all",4564,"_groupAttrInfoByArr",4563)
_BT(_M,"_setFixContent",7892)
_B(_M,"_initStarMotion",5849,"_clearHeroArmature",3189,"dispose",5540,"createInstance",239) end)
_R("game/game_TM/modules_TM/astrolabe/AstrolabePanel",function(...) module(...,_SU"BasePanel",_PS)
proxy=_RT("astrolabe.AstrolabeProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
AstrolabeTitleItem=_RT"astrolabe.AstrolabeTitleItem"
BaseRotateList=_RU"rotateList.BaseRotateList"
AstrolabeStarItem=_RT"astrolabe.AstrolabeStarItem"
AstrolabeRewardIcon=_RT"astrolabe.AstrolabeRewardIcon"
AstrolabeAllStarLightenPage=_RT"astrolabe.AstrolabeAllStarLightenPage"
ASTROLABE_EFFECT_URL_1="astrolabe/tianmingTX_dianliang"
ASTROLABE_EFFECT_URL_2="astrolabe/tianmingTX_bomb_down"
ASTROLABE_EFFECT_URL_3="astrolabe/tianmingTX_bomb_up"
ASTROLABE_EFFECT_URL_4="astrolabe/tianmingTX_fazhen"
ASTROLABE_EFFECT_URL_5="astrolabe/tianmingTX_jihuo"
ASTROLABE_EFFECT_URL_7="astrolabe/tianmingTX_xiaofazhen"
ASTROLABE_EFFECT_URL_8="astrolabe/tianmingTX_zhongxin"
ASTROLABE_EFFECT_URL_9="copy/fubentongguanTX"
ASTROLABE_EFFECT_URL_10="raffle/Bossxz_jinengming"
ASTROLABE_EFFECT_URL_11="astrolabe/tianmingshuxingTX_saoguang"
ASTROLABE_EFFECT_URL_12="astrolabe/tianmingjihuoTX_baiping"
tianmingjiesuoTX="astrolabe/tianmingjiesuoTX"
_B(_M,"ctor",7238)
function showFinished(a)
super.showFinished(a)
g.assetManager:addSpriteFrameByName("UI_destiny")
proxy:checkDataAvialable(function()a:_dataReady()end)
a:panelReady()
end
_BT(_M,"_dataReady",3808)
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_destiny_bg")
a:addWidget(a._layout)
a._layout:addEvent(a:_createEvents())
a._layout:addTouchBeginSoundMap(a:_createTabSound())
a.img_red=a._layout:getUIByName("Image_starSoul_redPoint")
a._spendNameLbl=a._layout:getUIByName("Label_useName")
a._spendNumLbl=a._layout:getUIByName("Label_use")
a._titleNameLbl=a._layout:getUIByName("Label_8")
a._centerStarImg=a._layout:getUIByName("Image_star")
a._centerStarOriPosY=a._centerStarImg:getPositionY()
local b=a._layout:getUIByName("Panel_frame")
a._rewardIcon=AstrolabeRewardIcon:new()
a._rewardIcon:setWidth(80,g.priceTypeConst.TYPE_4)
a._rewardIcon:setPosition(ccp(40,40))
b:addChild(a._rewardIcon)
a._fazhenImg=a._layout:getUIByName("Image_fazhen")
a._attrLbl=a._layout:getUIByName("Label_addAttr")
g.util.addLabelStroke(a._attrLbl,ccc3(0x50,0x23,0x0b),2)
a._infoPanel=a._layout:getUIByName("Panel_info")
a._infoPanel2=a._layout:getUIByName("Panel_info2")
a._infoMotionPanel=a._layout:getUIByName("Panel_infoMotion")
a._bgPanel=a._layout:getUIByName("Panel_bg")
a._desBg=a._layout:getUIByName("Image_instructionBg")
a._desLbl=a._layout:getUIByName("Label_instruction")
a._desLbl:setText("")
a._desParent=a._desLbl:getParent()
a._desLblX,a._desLblY=a._desLbl:getPosition()
a._lightBtn=a._layout:getUIByName("Button_lighten")
a._lightBtn:setTitleText(lang("shen_13"))
a._lightBtn:enableTitleStroke(ccc3(0x9a,0x32,0x1e),2,true)
a._lightBtnAuto=a._layout:getUIByName("Button_auto")
a._lightBtnAuto:setVisible(true)
a._backBtn=a._layout:getUIByName("Button_back")
a._btn_starsoul=a._layout:getUIByName("Button_starSoul")
local c=g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_108)
a._btn_starsoul:setVisible(false)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._layout:getUIByName("ListView_bg2"),AstrolabeTitleItem,110)
a._listViewAdapter:regCellSelectedCallBack(a._pageSelected,a)
a._listPanel=a._layout:getUIByName("Panel_position")
a._astrolabeListItemAdapter=BaseRotateList:new(a:getTouchPriority()-1,{240,125,350,350})
a._listPanel:addChild(a._astrolabeListItemAdapter)
a._astrolabeListItemAdapter:setScrollingScale(0.8,1)
a._astrolabeListItemAdapter:setScrollingReSpeed(10)
a._astrolabeListItemAdapter:setScrollingMoveMultipleAngle(true)
a._astrolabeListItemAdapter:setIsCirculation(true)
a._astrolabeListItemAdapter:regCb(a._moveCb,a,a._moveEndCb,a)
a:_refreshLayout()
g.uiEffectUtil:playArmature("tianmingTX_fazhen","tianmingTX_fazhen",ccp(0,-50),1,a._fazhenImg,-99)
a:checkRedPoint()
end
_B(_M,"checkRedPoint",2,"_moveCb",2837)
function _resetSpendLbl(a,b)
if b.costItem[1]then
local c=b.costItem[1][1]
a._spendNameLbl:setText(string.format(lang("shen_14"),g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.ITEM,c)))
local d=b.costItem[1][2]
local e=g.mainData_TM.bagData:getNumByTempId(c)
a._spendNumLbl:setText(string.format("%d/%d",e,d))
if d>e then
a._spendNumLbl:setColor(ccc3(0xff,0,0))
else
a._spendNumLbl:setColor(ccc3(0xff,0xf8,0xd0))
end
else
a._spendNameLbl:setText("")
a._spendNumLbl:setText("")
end
end
function _showInfoMotion(a,b)
local c=a._infoMotionPanel
if a._infoArmature then
if a._infoArmature:getParent()then
a._infoArmature:removeFromParentAndCleanup(true)
end
a._infoArmature=nil
end
c:removeAllChildrenWithCleanup(true)
local d=CCArmature:create("tianmingjiesuoTX")
d:setScale(2/3)
local e=d:getAnimation()
local f=false
if a._isMoveEndSound then
a._isMoveEndSound=false
a._showInfoMotionEffectId=AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_SKILL)
end
e:setMovementEventCallFunc(function(a,c)
if tonumber(c)==1 and(not f)then
if b then
b()
end
e:play("tianmingjiesuoTX_changtai",-1,-1,1)
f=true
end
end)
e:play("tianmingjiesuoTX_dongtai",-1,-1,0)
d:setPosition(ccp(130,60))
c:addNode(d)
a._infoArmature=d
end
function _moveEndCb(a)
if a._playLightenScollingEndCb then
local b=a._playLightenScollingEndCb
a._playLightenScollingEndCb=nil
b()
return
end
if a._isAllLighten then
a._infoPanel:setVisible(false)
a._infoPanel2:setVisible(false)
return
end
if a._isTheLastStar then
local c=a._selectedDto.astrolabeIds[#a._selectedDto.astrolabeIds]
a._selectedId=c
local d=g.databaseManager_TM.astrolabeReader:getAstrolabeDto(c)
a:_resetSpendLbl(d)
a._attrLbl:setText(d.description)
a._lightBtn:setTouchEnabled(true)
g.util:shader(a._lightBtn,0,true)
a._lightBtnAuto:setVisible(true)
a._lightBtn:setTitleText(lang("shen_15"))
a._infoPanel:setVisible(true)
a._infoPanel2:setVisible(false)
return
end
local e=a._astrolabeListItemAdapter:getSelectedIndex()
if e then
local f=proxy:getFirstCanLightId(a._selectedDto.id)
if f==nil then
a._infoPanel:setVisible(false)
a._infoPanel2:setVisible(false)
else
a._infoPanel:setVisible(true)
a._infoPanel2:setVisible(true)
local h=a._selectedDto.astrolabeIds[e]
local i=g.databaseManager_TM.astrolabeReader:getAstrolabeDto(h)
a:_resetSpendLbl(i)
local j=function()
a._attrLbl:setText(i.description)
end
a._attrLbl:setText("")
a:_showInfoMotion(j)
a._selectedId=h
a._selectedIndex=e
if h==f then
a._lightBtn:setTouchEnabled(true)
g.util:shader(a._lightBtn,0,true)
a._lightBtn:setTitleText(lang("shen_13"))
a._lightBtnAuto:setVisible(true)
else
a._lightBtn:setTouchEnabled(false)
g.util:shader(a._lightBtn,1,true)
if proxy:checkIsLightenById(h)then
a._lightBtn:setTitleText(lang("shen_16"))
else
a._lightBtn:setTitleText(lang("shen_17"))
end
a._lightBtnAuto:setVisible(false)
end
end
if a._guideDto==nil then
a:regGuide()
end
else
a._infoPanel:setVisible(false)
a._infoPanel2:setVisible(false)
end
end
function _pageSelected(a,b)
local c=#b.astrolabeIds-1
a._astrolabeListItemAdapter:regUI(AstrolabeStarItem,360/c,345,124)
local d={}
local e=proxy:getFirstCanLightId(b.id)
local f=1
for h=1,c do
local i=b.astrolabeIds[h]
d[h]={id=i,index=h}
if e==i then
f=h
end
end
a._selectedDto=b
Logger.showInfo("self._selectedDto.astrolabeIds--%s",a._selectedDto)
local j=g.databaseManager_TM.astrolabeReader:getAstrolabeDto(b.astrolabeIds[#b.astrolabeIds])
a._centerStarImg:loadTexture(string.format("%s%s.png",g.resPathConst.GameImage,j.icon))
a._rewardIcon:resetData(j)
a._titleNameLbl:setText(a._selectedDto.name)
a._fazhenImg:setVisible(true)
a._fazhenImg:setOpacity(255)
g.util:shader(a._centerStarImg,1,false)
a:_createTitleImgMap()
if a._centerStarArmature1 then
a._centerStarArmature1:setVisible(false)
end
if a._centerStarArmature2 then a._centerStarArmature2:setVisible(false)end
a._isTheLastStar=false
a._isAllLighten=false
a:_floatCenterStarMotion()
a._bgPanel:setVisible(true)
a._desBg:setVisible(true)
if a._allStarLightenPage then
a._allStarLightenPage:setVisible(false)
end
if e==nil then
a:_setAllStarLighten()
elseif e==b.astrolabeIds[#b.astrolabeIds]then
a._astrolabeListItemAdapter:resetData(d)
a:_setCanLightTheLastStar()
else
a._astrolabeListItemAdapter:resetData(d)
a._astrolabeListItemAdapter:jumpToIndex(f-1)
a._astrolabeListItemAdapter:scorllToIndex(f)
end
end
_B(_M,"_floatCenterStarMotion",5750)
function _setCanLightTheLastStar(a,b,c)
a._isTheLastStar=true
local d=#a._selectedDto.astrolabeIds-1
local e=d
a:_initCenterStarMotion()
if a._isNewLastStar then
a._playLightenScollingEndCb=c
a._astrolabeListItemAdapter:jumpToIndex(e)
else
a._astrolabeListItemAdapter:jumpToIndex(e-1)
a._playLightenScollingEndCb=c
a._astrolabeListItemAdapter:scorllToIndex(e)
end
end
_B(_M,"_initCenterStarMotion",6058)
function _setAllStarLighten(a,b)
a._isAllLighten=true
a._astrolabeListItemAdapter:resetData({})
g.util:shader(a._centerStarImg,0,false)
if not b then
a:_floatCenterStarMotion()
end
a:_initAllStarLightenPage()
a._allStarLightenPage:resetData(a._selectedDto)
end
function _initAllStarLightenPage(a)
if not a._allStarLightenPage then
a._allStarLightenPage=AstrolabeAllStarLightenPage:new()
a._layout:addChild(a._allStarLightenPage)
local b=a._allStarLightenPage:getSize()
a._allStarLightenPage:setPosition(ccp(g.config.design_w-b.width,(g.config.design_h-b.height)*0.5))
end
a._allStarLightenPage:setVisible(true)
a._infoPanel:setVisible(false)
a._infoPanel2:setVisible(false)
a._bgPanel:setVisible(false)
a._desBg:setVisible(false)
end
_BT(_M,"_refreshLayout",6998,"_attrBtnHandler",1108)
function _lightBtnHandler(a)
local b=a._selectedId
local function c()
local c=g.databaseManager_TM.astrolabeReader:getAstrolabeDto(b)
local d=function()
a._isTheLastStar=false
a._isMoveEndSound=true
a:_refreshLayout()
end
if c.changeHeroId and#c.changeHeroId>0 then
a:_changeHeroId(c,d)
a:nextGuide()
return
end
g.loadingManager:showBlankLoading()
local e=a._isTheLastStar
local f=function()
local b=c.description
b=string.gsub(b,",","\n")
ArmSucessEffectUtil=require("game.modules.arm.ArmSucessEffectUtil")
local f=ArmSucessEffectUtil:new()
f:regPanel(a._layout)
f:setArmaturePos(ccp(598,320))
g.loadingManager:showBlankLoading()
f:playSucessEffect("dianliang",0,{b},function()
f:dispose()
g.loadingManager:hideBlankLoading()
g.mainData_TM.userdata:updateFc()
g.fcChangeMotionItem:show()
if not e and#c.rewards>0 then
g.moduleManager.open(g.panelNameConst_TM.gainItemListInfoPanel,{items=c.rewards,closeCb=d})
else
d()
end
end,true)
end
if a._isTheLastStar then
a:_playLightenCenterStarMotion(f)
else
local h=a._selectedIndex
local i=a._astrolabeListItemAdapter:getCellByIndex(h)
a._isNewLastStar=(h==#a._selectedDto.astrolabeIds-1)
i:lightenStar(f,a._layout)
end
a:nextGuide()
end
proxy:lightNode(a._selectedId,c,nil,a._layout)
end
function _lightBtnAutoHandler(a)
local b=proxy:getHeroAttr()
local function c(c)
local d=g.databaseManager_TM.astrolabeReader:getAstrolabeDto(c)
local e=function()
a._isTheLastStar=false
a._isMoveEndSound=true
a:_refreshLayout()
end
if d.changeHeroId and#d.changeHeroId>0 then
proxy:showAstrolabeOkPanel(d,b,e)
return
end
g.loadingManager:showBlankLoading()
local f=a._selectedDto
local h=c==f.astrolabeIds[#f.astrolabeIds]
local i=function()
local b=d.description
b=string.gsub(b,",","\n")
ArmSucessEffectUtil=require("game.modules.arm.ArmSucessEffectUtil")
local c=ArmSucessEffectUtil:new()
c:regPanel(a._layout)
c:setArmaturePos(ccp(598,320))
g.loadingManager:showBlankLoading()
c:playSucessEffect("dianliang",0,{b},function()
c:dispose()
g.loadingManager:hideBlankLoading()
g.mainData_TM.userdata:updateFc()
g.fcChangeMotionItem:show()
if not h and#d.rewards>0 then
g.moduleManager.open(g.panelNameConst_TM.gainItemListInfoPanel,{items=d.rewards,closeCb=e})
else
e()
end
end,true)
end
if h then
a:_playLightenCenterStarMotion(i)
else
local j=a._selectedIndex
local k=a._astrolabeListItemAdapter:getCellByIndex(j)
a._isNewLastStar=(j==#a._selectedDto.astrolabeIds-1)
k:lightenStar(i,a._layout)
end
end
proxy:lightNodeQuick(a._selectedId,c,nil,a._layout)
end
_BT(_M,"_changeHeroId",5343)
function _playLightenCenterStarBoomMotion(a,b)
local c="tianmingTX_bomb_down"
g.uiEffectUtil:playArmatureOnce(c,c,ccp(0,0),1,a._centerStarImg,999)
c="tianmingTX_bomb_up"
g.uiEffectUtil:playArmatureOnce(c,c,ccp(0,0),1,a._centerStarImg,999)
local d=a._layout
local e=CCArray:create()
e:addObject(CCDelayTime:create(60/60))
local f=function()
local c=function()
g.loadingManager:hideBlankLoading()
g.moduleManager.open(g.panelNameConst_TM.astrolabeAllStarLightenPanel,{dto=a._selectedDto,closeCb=b})
g.util:shader(a._centerStarImg,0,false)
if a._centerStarArmature1 then a._centerStarArmature1:setVisible(false)end
a:_setAllStarLighten(true)
end
a:_playShake(c)
end
e:addObject(CCCallFunc:create(f))
d:runAction(CCSequence:create(e))
end
_B(_M,"_playShake",2478,"_playFadeInFazhen2",6430,"_playFadeOutFazhen",5322,"_playMoveToCenterStar",5859,"_playLightenCenterStarMotion",7587,"_createTitleImgMap",7693)
function _createTitleImg(a,b)
local c=nil
local d=0
local e=0
if type(b)=="number"then
c=g.baseNumberImage:new(g.numberImageConst.FIGHT_BAOJI,0)
c:setText(b)
else
c=ImageView:create()
c:setAnchorPoint(ccp(0,0))
c:loadTexture(string.format("%sdestinyWord/%s.png",g.resPathConst.GameImage,b))
end
local f=c:getSize()
d=f.width
e=f.height
return c,d,e
end
_B(_M,"_clearTitleImgMap",3591)
_BT(_M,"dispose",7921)
function _createEvents(a)
local b={}
b["Button_back"]=function()g.stat.sendStat(g.pointConst.POINT_GUANBITIANMING);a:nextGuide()a:close()end
b["Button_attribute"]=function()a:_attrBtnHandler()end
b["Button_lighten"]=function()a:_lightBtnHandler()end
b["Button_auto"]=function()a:_lightBtnAutoHandler()end
b["Button_starSoul"]=function()g.moduleManager.open(g.sceneNameConst.starSoulScene,nil,true)end
return b
end
function _createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_attribute"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_lighten"]=58
b["Button_auto"]=58
b["Button_starSoul"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_BT(_M,"getName",349)
function getGuideName(a)return"AstrolabePanel"end
_B(_M,"unregGuide",635,"nextGuide",833,"regGuide",634)
function guideProcess(a,b)
a._guideDto=b
if b.subFlag==1 then
local c=a._backBtn
a:_guideLogic(c,true)
elseif b.subFlag==3 then
local d=a._selectedDto.astrolabeIds[#a._selectedDto.astrolabeIds]
Logger.showInfo("self.proxy:checkLightConditionById(id)--%s,%s",a.proxy:checkLightConditionById(d),d)
if a.proxy:checkLightConditionById(d)~=true then
g.guideManager:jump(a._guideDto)
return
end
local e=a._lightBtn
a:_guideLogic(e)
elseif b.subFlag==2 then
Logger.showInfo("self.proxy:checkLightConditionById(self._selectedId)--%s,%s",a.proxy:checkLightConditionById(a._selectedId),a._selectedId)
local f=a._selectedDto.astrolabeIds[#a._selectedDto.astrolabeIds]
if a._selectedId==f then
g.guideManager:jump(a._guideDto)
return
end
if a.proxy:checkLightConditionById(a._selectedId)~=true or a._selectedId==nil then
g.guideManager:jump(a._guideDto)
return
end
local h=a._lightBtn
a:_guideLogic(h)
elseif b.subFlag==5 then
a:nextGuide()
end
end
_B(_M,"_guideLogic",7722,"guideClear",108) end)
_R("game/game_TM/modules_TM/astrolabe/AstrolabeProxy",function(...) module(...,_SC"BaseProxy",_PS)
AttrCalculateUtil=_RT"heroFormation.AttrCalculateUtil"
_BT(_M,"getNextCanUpId",4936,"getNextCanUpHeroQualityDistance",7367,"getAllCanShowPageIds",6621,"isNodeLight",1361,"getFirstCanLightId",6651,"checkCanLightById",1360,"checkIsLightenById",1361,"checkLightConditionById",6218)
function lightNode(a,b,c,d,e)
if not a:checkIsLightenById(b)and a:checkCanLightById(b)then
local f=g.databaseManager_TM.astrolabeReader:getAstrolabeDto(b)
if not f.costStarNum or f.costStarNum==0 or(f.costStarNum>0 and g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.DESTINY_STAR,f.costStarNum,true))then
if g.spendManager_TM:checkItemIsEnoughByFixTb(f.costItem,true)then
g.network:sendMsg(g.netConst_TM.CS_ASTROLABE_ADD_NODE,function(b)a:_lightNodeCb(b,f,c,d,e)end,{b})
end
end
end
end
_BT(_M,"_lightNodeCb",6657)
function lightNodeQuick(a,b,c,d,e)
if not a:checkIsLightenById(b)and a:checkCanLightById(b)then
local f=g.databaseManager_TM.astrolabeReader:getAstrolabeDto(b)
if not f.costStarNum or f.costStarNum==0 or(f.costStarNum>0 and g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.DESTINY_STAR,f.costStarNum,true))then
if g.spendManager_TM:checkItemIsEnoughByFixTb(f.costItem,true)then
g.network:sendMsg(g.netConst_TM.CS_ASTROLABE_ADD_NODE_QUICK,function(b)
a:_lightNodeQuickCb(b,f,c,d,e)
end,{b})
end
end
end
end
function _lightNodeQuickCb(a,b,c,d,e,f)
a.lastLightenId=b
if c.costStarNum and c.costStarNum>0 then g.spendManager_TM:spendByInfo(g.priceTypeConst.DESTINY_STAR,c.costStarNum)end
if#c.rewards>0 then
g.rewardManager_TM:addRewardsByFixTb(c.rewards,false)
end
local h=1
local i=g.databaseManager_TM.astrolabeReader:getAstrolabeDto(c.id)
g.mainData_TM.astrolabeData:lightNode(i.id)
if i.changeHeroId and#i.changeHeroId>0 then
g.mainData_TM.herosData:getMajorHeroInfo():astrolabeChangeHtid(i.changeHeroId)
end
while i.id~=b do
i=g.databaseManager_TM.astrolabeReader:getAstrolabeDto(i.backId)
g.mainData_TM.astrolabeData:lightNode(i.id)
if i.changeHeroId and#i.changeHeroId>0 then
g.mainData_TM.herosData:getMajorHeroInfo():astrolabeChangeHtid(i.changeHeroId)
end
h=h+1
if h>500 then break end
end
if d then
d(b)
end
end
_BT(_M,"getHeroAttr",6157,"showAstrolabeOkPanel",6611)
_B(_M,"_doCallBack",1266)
_BT(_M,"getAstrolableStar",925)
function essentialData(a)return{g.mainData_TM.astrolabeData}end
_ins=nil
_B(_M,"ins",951) end)
_R("game/game_TM/modules_TM/astrolabe/AstrolabeRewardIcon",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",2083)
function setWidth(a,b,c)a._width=b a._iconType=c end
_B(_M,"_clearIcon",212,"resetData",5005,"_initRewardType1",6816,"_initRewardType2",5165)
function _initRewardType3(a)
local b=g.mainData_TM.userdata.utid%2
if b==0 then b=2 end
local c=a._dto.changeHeroId
local d=c[b][2]
local e=g.priceIconFactory:createIconById(g.priceTypeConst.HERO,d,nil,a._iconType)
e:setAnchorPoint(CCPoint(0.5,0.5));
a:addChild(e)
end
function _initRewardType5(a)
local b=g.mainData_TM.userdata.utid%2
if b==0 then b=2 end
local c=g.mainData_TM.userdata.utid
local d=g.priceIconFactory:createIconById(g.priceTypeConst.HERO,c,nil,a._iconType)
d:setAnchorPoint(CCPoint(0.5,0.5));
a:addChild(d)
end
function dispose(a)a:_clearIcon()super.dispose(a)end
_B(_M,"createInstance",239) end)
_R("game/game_TM/modules_TM/astrolabe/AstrolabeStarItem",function(...) module(...,_SU"BaseListViewCell",_PS)proxy=_RT("astrolabe.AstrolabeProxy"):ins()
_B(_M,"ctor",1012,"_initLayout",5142)
function setData(a,b,c)super.setData(a,b,c)a._id=b.id a._dto=g.databaseManager_TM.astrolabeReader:getAstrolabeDto(a._id)a._nameLbl:setText(g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.ITEM,a._dto.costItem[1][1]))a:_refreshStarLayout()end
_B(_M,"_refreshStarLayout",7809,"startMove_RotateList",1077,"setSelected",1839,"_playMoveTo",7412,"_playFadeOut",5323)
function _resetVisibleStatus(a,b)a._nameLbl:setVisible(b)end
_B(_M,"_initLightenArmature",5735,"_disposeLightenArmature",3586,"dispose",968)
if not _patchedRecheck4Astro_scripts_game_game_TM_modules_TM_astrolabe_AstrolabeStarItem_lua_V1 then _patchedRecheck4Astro_scripts_game_game_TM_modules_TM_astrolabe_AstrolabeStarItem_lua_V1=true function lightenStar(a,b,c)local function d()a:_refreshStarLayout()if b then b()end end AudioEngine.playEffectByID(437)c=c or a._layout if a._layout and not tolua.isnull(a._layout)and c and not tolua.isnull(c)then local e=a._layout:convertToWorldSpace(ccp(0,0))e=c:convertToNodeSpace(ccp(e.x,e.y))g.uiEffectUtil:playArmatureOnce("tianmingTX_dianliang","tianmingTX_dianliang",e,1,c,nil,d)else d()end end function playLightCenterStarMotion(a,b,c,d)d=d or a._layout if a._layout and not tolua.isnull(a._layout)and d and not tolua.isnull(d)then local e=a._layout:convertToWorldSpace(ccp(0,50))e=d:convertToNodeSpace(ccp(e.x,e.y))g.uiEffectUtil:playArmatureOnce("tianmingTX_jihuo","tianmingTX_jihuo",e,1,d,nil)end a:_playMoveTo(b,c)a:_playFadeOut()end end end)
