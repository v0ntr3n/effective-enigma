local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local
_SC=_P.sc local _RM=_P.rm local _RS=_P.rs _R("game/modules/astrolabe/AstrolabeAllStarLightenPage",function(...)module(
...,_SU"BaseUI",_PS)LabelTyperDecorate=require"ui.LabelTyperDecorate"AstrolabeRewardIcon=_RM
"astrolabe.AstrolabeRewardIcon"MAX_STAR_NUM=8 _B(_M,"ctor",1012,"_initLayout",7990,"_initLihui",7747,"getSize",656,
"resetData",5917,"_startMotion",8363,"_startAttrDesMotion",7649,"_startAttrLastDesMotion",5273,"_starRewardIconMotion",
7955,"_addStarAnimation",7278,"_groupAttrInfoByArr_all",4564,"_groupAttrInfoByArr",4563,"_setFixContent",7892,
"_initStarMotion",5849,"_clearHeroArmature",3189,"dispose",5540,"createInstance",239)end)_R(
"game/modules/astrolabe/AstrolabeAllStarLightenPanel",function(...)module(...,_SU"BasePanel",_PS)
AstrolabeAllStarLightenPage=_RM"astrolabe.AstrolabeAllStarLightenPage"function ctor(a,b,c)super.ctor(a)if type(c)~=
"table"or not c.dto then a:abortCtor()return end a._dto=c.dto a._closeCb=c.closeCb if not c then if a.abortCtor then a:abortCtor()
else a._closedDuringCtor=true end return end a:setBlackBg(true,0)a:panelReady()a._layout=g.baseJsonUI:new
"UI_destiny_effect"a:addWidget(a._layout)local d="tianmingjihuoTX_baiping"a:_initLayout()a:setOutSideClose(true)end
function _initLayout(a)local b=a._layout:getUIByName"Panel_location"a._allStarLightenPage=AstrolabeAllStarLightenPage:new()
b:addChild(a._allStarLightenPage)a:regGuide()local function c()a:setOutSideClose(true)end a._allStarLightenPage:resetData(
a._dto,true,c)end function clickOutSideHandler(a)if a._closeCb then a._closeCb()end super.clickOutSideHandler(a)end
function dispose(a)if a._allStarLightenPage then a._allStarLightenPage:dispose()a._allStarLightenPage=nil end a:nextGuide()
a:unregGuide()super.dispose(a)end function getName(a)return g.panelNameConst.astrolabeAllStarLightenPanel end function
getGuideName(a)return"AstrolabeAllStarLightenPanel"end _B(_M,"unregGuide",635,"nextGuide",833,"regGuide",634)function
guideProcess(a,b)a._guideDto=b if b.subFlag==1 then end end _B(_M,"_guideLogic",7382,"guideClear",108)end)_R(
"game/modules/astrolabe/AstrolabeHelpAttrItems",function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M,"ctor",1012)
function _initLayout(a)a._layout=g.baseJsonUI:new("UI_destiny_attribute_cell")a:addChild(a._layout)a._nameLbl=a._layout:getUIByName(
"Label_name")a._numLbl=a._layout:getUIByName("Label_num")end function setData(a,b,c)super.setData(a,b,c)local d=g.databaseManager.affixReader:getRowById(
b[1])["display_name"]local e=b[2]a._nameLbl:setText(string.format("%s:",d))a._numLbl:setText(e)end _B(_M,"dispose",224)
end)_R("game/modules/astrolabe/AstrolabeHelpPanel",function(...)module(...,_SU"BasePanel",_PS)AstrolabeHelpAttrItems=_RM
"astrolabe.AstrolabeHelpAttrItems"function ctor(a,b,c)super.ctor(a,b)a:_initLayout()a:setOutSideClose(true)a:_refreshLayout()
end function _refreshLayout(a)local b=g.mainData.astrolabeData:groupAllAddedMajorAttrs()local c=150+20 local d=25 local
e=20 local f=a._container:getSize().height local h=20 for i,j in ipairs(b)do local k=AstrolabeHelpAttrItems:new()k:setData(
j,i)a._container:addChild(k)local l=h+math.fmod(i-1,2)*c local m=math.floor((i-1)/2)local n=f-((m+1)*d+m*e)k:setPosition(
ccp(l,n))end end function _initLayout(a)a._layout=g.baseJsonUI:new("UI_destiny_attribute")a:addWidget(a._layout)a._container
=a._layout:getUIByName("Panel_attribute3")local b=a._layout:getUIByName("Label_title")b:setText(lang("shen_11"))g.util.addLabelStroke(
b,ccc3(0x42,0x1f,0x1b))b=a._layout:getUIByName("Label_des")b:setText(lang("shen_12"))end _B(_M,"_createEvents",2609,
"addNoter",2,"removeNoter",2,"clear",2)function getName(a)return g.panelNameConst.astrolabeHelpPanel end end)_R(
"game/modules/astrolabe/AstrolabeHeroAdvanceOkPanel",function(...)module(...,_SU"tierPromotion.BaseUpgradeOkPanel",_PS)
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"TYPE_GIFT=1 TYPE_AWAKE=2 _useHeroArmature=true _fixedAction12Frames=260 _B(
_M,"parseArgs",5280)function _afterInitLayout(a)a.title:loadTexture(string.format("%s%s.png",g.resPathConst.UiSource,
"heroQualityUp/title"))local b=(a.type==2)and"public_word_tianfujiesuo2"or"public_word_pinzhitisheng"a.title:loadTexture(
string.format("%s%s.png",g.resPathConst.PublicWordSource,b))a:regGuide()end function updateValue(a)a:_applyNameColors(a.args[
2]["quality"],a.heroInfo:getQuality())local b=a.heroInfo:getName()a.labelName1:setText(b)a.labelName2:setText(b)a.panel_gift:setVisible(
false)a.haveGift=false local c=a.heroInfo:getProgressId()if c and c>0 then a.progress_record=g.databaseManager.heroProgressReader:getRowById(
c)end local d=a.heroInfo:getShowBaseAttr()local e=g.databaseManager.affixReader for f=1,4 do local h=d[f]local i=a.AttrCalculateUtil:getAttr(
a.heroInfo,h)local j=a.args[2][h]a[string.format("label_attrName%s",f)]:setText(e:getName(h))a[string.format(
"label_attrBefore%s",f)]:setText(j)a[string.format("label_attrAfter%s",f)]:setText(i)a[string.format("label_num%s",f)]:setText(
i-j)end end function playEffect(a)local b=a.UIEffectUtil or UIEffectUtil AudioEngine.playEffectByID(10)b:playArmatureOnce(
"jinjiechenggong_xuanwoTX_1",nil,ccp(g.config.fixSize.width/2,768/2),1,a.panel,1)b:playArmatureOnce(
"jinjiechenggong_xuanwoTX_2",nil,ccp(g.config.fixSize.width/2-402,768/2-356),1,a.panel_hero,-1)b:playArmatureOnce(
"baowuhuodeTX_up",nil,ccp(160,20),62,a.panel_up)b:playArmatureOnce("baowuhuodeTX_down",nil,ccp(160,50),122,a.panel_up)b:playArmature(
"jinjiechenggong_guangTX",nil,ccp(160,100),120,a.panel_hero)end function getName(a)return g.panelNameConst.astrolabeHeroAdvanceOkPanel
end function dispose(a)if a.args and a.args[3]then a.args[3]()end g.assetManager:removeHeroRes(a._heroMotionId_astrolabe)
a:nextGuide()a:unregGuide()super.dispose(a)end function getGuideName(a)return"AstrolabeHeroAdvanceOkPanel"end _B(_M,
"unregGuide",635,"nextGuide",833,"regGuide",634,"guideProcess",556)function _guideLogic(a,b)local c,d=b:getPosition()
local e=b:getSize()local f=g.util:adapterPosition(b:getParent():convertToWorldSpace(ccp(c,d)),false)if a._guideDto.isLock
then g.guideUIManager:lockScreen(f,e.width/2,e.height/2)if a._guideDto.isBlackBg then g.guideUIManager:setBlack(f,e.width
/2,e.height/2)end end g.guideUIManager:showGuideFrame(f,e.width/2,e.height/2)end _B(_M,"guideClear",108)end)_R(
"game/modules/astrolabe/AstrolabeOkPanel",function(...)module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"TYPE_GIFT=1 TYPE_AWAKE=2 lvguangtiao="common/tianfujiesuo_lvguangtiao"_B(_M,
"parseArgs",5280)function loadRes(a)g.assetManager:loadRes(lvguangtiao)super.loadRes(a)end function removeRes(a)g.assetManager:removeRes(
lvguangtiao)super.removeRes(a)end function initLayout(a)super.initLayout(a)local b="public_word_pinzhitisheng"if a.type
==2 then b="public_word_jibanjiesuo"end a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,b))
end function updateValue(a)a.labelName1:setText("")a.labelName2:setText("")a.panel_gift:setVisible(false)a.haveGift=
false local b=g.baseJsonUI:new("UI_heroQualityUp_jiBan")a.view=b b:setPosition(ccp(275,80))a:addChild(b)local c=b:getUIByName(
"Label_jiBanInfo")c:setVisible(false)c=b:getUIByName("Image_bg")c:setVisible(false)a._unionNum=a:updateUnion()or 0 a:playUnionAction()
end function playAction12(a)a:setBlackBg(true)a:setOutSideClose(true)end function playAction(a)UIEffectUtil:playScaleToAndFadeIn(a.title,134,143,2.7)UIEffectUtil:playFadeIn(
a.image_shadow,122,125)if(a.haveGift)then UIEffectUtil:playFadeIn(a.image_bg_des,316,321)UIEffectUtil:playFadeIn(a.label_unlock,
316,321)local b=function()if a._isClosing or not a._dialogLbl then return end a._dialogLbl:setText(a.des)end UIEffectUtil:delayDoCallback(a.label_des,321,b)end UIEffectUtil:playFadeIn(
a.image_bg_attr,146,175,nil)a.panel_attr1:setVisible(false)a.panel_attr2:setVisible(false)a.panel_attr3:setVisible(false)
a.panel_attr4:setVisible(false)a.panel_add:setVisible(false)UIEffectUtil:delayDoCallback(a.panel,112,function()if a._isClosing or not a.panel or tolua.isnull(a.panel)then return end g.motionManager:shakeScreen(
a.panel:getParent(),2,1,2/60,1,nil)end)end function updateUnion(a)local b=a.view for c=1,6 do local d=b:getUIByName(
string.format("Label_jiBanName%s",c))d:setText(" ")end local e={}for f,h in ipairs(a.heroInfo["record_old"][
"union_hero_id"])do e[h]=true end for i,j in ipairs(a.heroInfo["record_old"]["union_arm_id"])do for k=2,#j do e[j[k]]=
true end end local l=0 for m,n in ipairs(a.heroInfo["record"]["union_hero_id"])do if(e[n]==nil)then l=l+1 local o=b:getUIByName(
string.format("Label_jiBanName%s",l))local p=g.databaseManager.heroUnionReader:getRowById(n)o:setText(p["name"])end end
for q,r in ipairs(a.heroInfo["record"]["union_arm_id"])do for s=2,#r do local t=r[s]if(e[t]==nil)then l=l+1 local u=b:getUIByName(
string.format("Label_jiBanName%s",l))local v=g.databaseManager.heroUnionReader:getRowById(t)u:setText(v["name"])end end
end return l end function playUnionAction(a)local b=a.view local c=175-63 local function d()AudioEngine.playEffectByID(
459)end local e,f=45,11 UIEffectUtil:playFadeInAndMoveTo(b:getUIByName("Label_jiBanName1"),63+c,73+c,-180,0,d)
UIEffectUtil:playArmatureOnce("tianfujiesuo_lvguangtiao",nil,ccp(180+e,110+f),63+c,b)if a._unionNum>1 then UIEffectUtil:playFadeInAndMoveTo(
b:getUIByName("Label_jiBanName2"),70+c,80+c,-180,0,d)UIEffectUtil:playArmatureOnce("tianfujiesuo_lvguangtiao",nil,ccp(
316+e,110+f),70+c,b)if a._unionNum>2 then UIEffectUtil:playFadeInAndMoveTo(b:getUIByName("Label_jiBanName3"),77+c,87+c,-
180,0,d)UIEffectUtil:playArmatureOnce("tianfujiesuo_lvguangtiao",nil,ccp(180+e,67+f),77+c,b)if a._unionNum>3 then
UIEffectUtil:playFadeInAndMoveTo(b:getUIByName("Label_jiBanName4"),84+c,94+c,-180,0,d)UIEffectUtil:playArmatureOnce(
"tianfujiesuo_lvguangtiao",nil,ccp(316+e,67+f),84+c,b)if a._unionNum>4 then UIEffectUtil:playFadeInAndMoveTo(b:getUIByName(
"Label_jiBanName5"),91+c,101+c,-180,0,d)UIEffectUtil:playArmatureOnce("tianfujiesuo_lvguangtiao",nil,ccp(180+e,22+f),91+
c,b)if a._unionNum>5 then UIEffectUtil:playFadeInAndMoveTo(b:getUIByName("Label_jiBanName6"),98+c,108+c,-180,0,d)
UIEffectUtil:playArmatureOnce("tianfujiesuo_lvguangtiao",nil,ccp(316+e,22+f),98+c,b)end end end end end end function
playEffect(a)AudioEngine.playEffectByID(10)UIEffectUtil:playArmatureOnce("jinjiechenggong_xuanwoTX_1",nil,ccp(g.config.fixSize.width
/2,768/2),1,a.panel,1)UIEffectUtil:playArmatureOnce("jinjiechenggong_xuanwoTX_2",nil,ccp(g.config.fixSize.width/2-402,
768/2-356),1,a.panel_hero,-1)UIEffectUtil:playArmatureOnce("baowuhuodeTX_up",nil,ccp(160,20),62,a.panel_up)UIEffectUtil:playArmatureOnce(
"baowuhuodeTX_down",nil,ccp(160,50),122,a.panel_up)UIEffectUtil:playArmature("jinjiechenggong_guangTX",nil,ccp(160,100),
120,a.panel_hero)end function playAction12(a)a:setBlackBg(true)a:setOutSideClose(true)end function getName(a)return g.panelNameConst.astrolabeOkPanel end function dispose(a)if a.args and a.args[2]then a.args[
2]()end g.assetManager:removeHeroRes(a._heroMotionId_astrolabe)super.dispose(a)end end)_R(
"game/modules/astrolabe/AstrolabePanel",function(...)module(...,_SU"BasePanel",_PS)proxy=_RM("astrolabe.AstrolabeProxy"):ins()
ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"AstrolabeTitleItem=_RM"astrolabe.AstrolabeTitleItem"
BaseRotateList=require"ui.rotateList.BaseRotateList"AstrolabeStarItem=_RM"astrolabe.AstrolabeStarItem"
AstrolabeRewardIcon=_RM"astrolabe.AstrolabeRewardIcon"AstrolabeAllStarLightenPage=_RM
"astrolabe.AstrolabeAllStarLightenPage"ASTROLABE_EFFECT_URL_1="astrolabe/tianmingTX_dianliang"ASTROLABE_EFFECT_URL_2=
"astrolabe/tianmingTX_bomb_down"ASTROLABE_EFFECT_URL_3="astrolabe/tianmingTX_bomb_up"ASTROLABE_EFFECT_URL_4=
"astrolabe/tianmingTX_fazhen"ASTROLABE_EFFECT_URL_5="astrolabe/tianmingTX_jihuo"ASTROLABE_EFFECT_URL_7=
"astrolabe/tianmingTX_xiaofazhen"ASTROLABE_EFFECT_URL_8="astrolabe/tianmingTX_zhongxin"ASTROLABE_EFFECT_URL_9=
"copy/fubentongguanTX"ASTROLABE_EFFECT_URL_10="raffle/Bossxz_jinengming"ASTROLABE_EFFECT_URL_11=
"astrolabe/tianmingshuxingTX_saoguang"ASTROLABE_EFFECT_URL_12="astrolabe/tianmingjihuoTX_baiping"tianmingjiesuoTX=
"astrolabe/tianmingjiesuoTX"_B(_M,"ctor",7238)function showFinished(a)super.showFinished(a)g.assetManager:addSpriteFrameByName
"UI_destiny"proxy:checkDataAvialable(function()a:_dataReady()end)a:panelReady()end _B(_M,"_dataReady",3808)function
_initLayout(a)a._layout=g.baseJsonUI:new"UI_destiny_bg"a:addWidget(a._layout)a._layout:addEvent(a:_createEvents())a._layout:addTouchBeginSoundMap(
a:_createTabSound())a.img_red=a._layout:getUIByName"Image_starSoul_redPoint"a._spendNameLbl=a._layout:getUIByName
"Label_useName"a._spendNumLbl=a._layout:getUIByName"Label_use"a._titleNameLbl=a._layout:getUIByName"Label_8"a._centerStarImg
=a._layout:getUIByName"Image_star"a._centerStarOriPosY=a._centerStarImg:getPositionY()local b=a._layout:getUIByName
"Panel_frame"a._rewardIcon=AstrolabeRewardIcon:new()a._rewardIcon:setWidth(80,g.priceTypeConst.TYPE_4)a._rewardIcon:setPosition(
ccp(40,40))b:addChild(a._rewardIcon)local c=a._layout:getUIByName"Image_title"a._fazhenImg=a._layout:getUIByName
"Image_fazhen"a._attrLbl=a._layout:getUIByName"Label_addAttr"g.util.addLabelStroke(a._attrLbl,ccc3(0x50,0x23,0x0b),2)a._infoPanel
=a._layout:getUIByName"Panel_info"a._infoPanel2=a._layout:getUIByName"Panel_info2"a._infoMotionPanel=a._layout:getUIByName
"Panel_infoMotion"a._bgPanel=a._layout:getUIByName"Panel_bg"a._desBg=a._layout:getUIByName"Image_instructionBg"a._desLbl
=a._layout:getUIByName"Label_instruction"a._desLbl:setText""a._desParent=a._desLbl:getParent()a._desLblX,a._desLblY=a._desLbl:getPosition()
a._lightBtn=a._layout:getUIByName"Button_lighten"a._lightBtn:setTitleText(lang"shen_13")a._lightBtn:enableTitleStroke(
ccc3(0x9a,0x32,0x1e),2,true)a._lightBtnAuto=a._layout:getUIByName"Button_auto"if a._lightBtnAuto then a._lightBtnAuto:setVisible(true)end a._backBtn=a._layout:getUIByName"Button_back"a._btn_starsoul=a._layout:getUIByName
"Button_starSoul"local f=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_108)a._btn_starsoul:setVisible(f)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._layout:getUIByName"ListView_bg2",
AstrolabeTitleItem,110)a._listViewAdapter:regCellSelectedCallBack(a._pageSelected,a)a._listPanel=a._layout:getUIByName
"Panel_position"a._astrolabeListItemAdapter=BaseRotateList:new(a:getTouchPriority()-1,{240,125,350,350})a._listPanel:addChild(
a._astrolabeListItemAdapter)a._astrolabeListItemAdapter:setScrollingScale(.8,1)a._astrolabeListItemAdapter:setScrollingReSpeed(
10)a._astrolabeListItemAdapter:setScrollingMoveMultipleAngle(true)a._astrolabeListItemAdapter:setIsCirculation(true)a._astrolabeListItemAdapter:regCb(
a._moveCb,a,a._moveEndCb,a)a:_refreshLayout()g.uiEffectUtil:playArmature("tianmingTX_fazhen","tianmingTX_fazhen",ccp(0,-
50),1,a._fazhenImg,-99)a:checkRedPoint()end function checkRedPoint(a)local b=g.mainData.starSoulData:checkPoint()a.img_red:setVisible(
b)end _B(_M,"_moveCb",2837)function _resetSpendLbl(a,b)if b.costItem[1]then local c=b.costItem[1][1]a._spendNameLbl:setText(
string.format(lang"shen_14",g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.ITEM,c)))local d=b.costItem[1][2]
local e=g.mainData.bagData:getNumByTempId(c)a._spendNumLbl:setText(string.format("%d/%d",e,d))if d>e then a._spendNumLbl:setColor(
ccc3(0xff,0,0))else a._spendNumLbl:setColor(ccc3(0xff,0xf8,0xd0))end else a._spendNameLbl:setText""a._spendNumLbl:setText
""end end _B(_M,"_showInfoMotion",746)function _moveEndCb(a)if a._playLightenScollingEndCb then local b=a._playLightenScollingEndCb
a._playLightenScollingEndCb=nil b()return end if a._isAllLighten then a._infoPanel:setVisible(false)a._infoPanel2:setVisible(
false)return end if a._isTheLastStar then local c=a._selectedDto.astrolabeIds[#a._selectedDto.astrolabeIds]a._selectedId
=c local d=g.databaseManager.astrolabeReader:getAstrolabeDto(c)a:_resetSpendLbl(d)a._attrLbl:setText(d.description)a._lightBtn:setTouchEnabled(
true)g.util:shader(a._lightBtn,0,true)if a._lightBtnAuto then a._lightBtnAuto:setVisible(true)end a._lightBtn:setTitleText(lang"shen_15")a._infoPanel:setVisible(true)a._infoPanel2:setVisible(
false)return end local e=a._astrolabeListItemAdapter:getSelectedIndex()if e then local f=proxy:getFirstCanLightId(a._selectedDto.id)
if f==nil then a._infoPanel:setVisible(false)a._infoPanel2:setVisible(false)else a._infoPanel:setVisible(true)a._infoPanel2:setVisible(
true)local h=a._selectedDto.astrolabeIds[e]local i=g.databaseManager.astrolabeReader:getAstrolabeDto(h)a:_resetSpendLbl(
i)local j=function()a._attrLbl:setText(i.description)end a._attrLbl:setText""a:_showInfoMotion(j)a._selectedId=h a._selectedIndex
=e if h==f then a._lightBtn:setTouchEnabled(true)g.util:shader(a._lightBtn,0,true)a._lightBtn:setTitleText(lang"shen_13")if a._lightBtnAuto then a._lightBtnAuto:setVisible(true)end
else a._lightBtn:setTouchEnabled(false)g.util:shader(a._lightBtn,1,true)if proxy:checkIsLightenById(h)then a._lightBtn:setTitleText(
lang"shen_16")else a._lightBtn:setTitleText(lang"shen_17")end if a._lightBtnAuto then a._lightBtnAuto:setVisible(false)end end end if a._guideDto==nil then a:regGuide()end else a._infoPanel:setVisible(
false)a._infoPanel2:setVisible(false)end end function _pageSelected(a,b)local c=#b.astrolabeIds-1 a._astrolabeListItemAdapter:regUI(
AstrolabeStarItem,360/c,345,124)local d={}local e=proxy:getFirstCanLightId(b.id)local f=1 for h=1,c do local i=b.astrolabeIds[
h]d[h]={id=i,index=h}if e==i then f=h end end a._selectedDto=b local j=g.databaseManager.astrolabeReader:getAstrolabeDto(
b.astrolabeIds[#b.astrolabeIds])a._centerStarImg:loadTexture(string.format("%s%s.png",g.resPathConst.GameImage,j.icon))a._rewardIcon:resetData(
j)a._titleNameLbl:setText(a._selectedDto.name)a._fazhenImg:setVisible(true)a._fazhenImg:setOpacity(255)g.util:shader(a._centerStarImg,
1,false)a:_createTitleImgMap()if a._centerStarArmature1 then a._centerStarArmature1:setVisible(false)end if a._centerStarArmature2
then a._centerStarArmature2:setVisible(false)end a._isTheLastStar=false a._isAllLighten=false a:_floatCenterStarMotion()
a._bgPanel:setVisible(true)a._desBg:setVisible(true)if a._allStarLightenPage then a._allStarLightenPage:setVisible(false)
end if e==nil then a:_setAllStarLighten()elseif e==b.astrolabeIds[#b.astrolabeIds]then a._astrolabeListItemAdapter:resetData(
d)a:_setCanLightTheLastStar()else a._astrolabeListItemAdapter:resetData(d)a._astrolabeListItemAdapter:jumpToIndex(f)a:_moveEndCb()
end end _B(_M,"_floatCenterStarMotion",5750)function _setCanLightTheLastStar(a,b,c)a._isTheLastStar=true local d=#a._selectedDto.astrolabeIds
-1 local e=d a:_initCenterStarMotion()a._playLightenScollingEndCb=c a._astrolabeListItemAdapter:jumpToIndex(e)a:_moveEndCb()
end _B(_M,"_initCenterStarMotion",6058)function _setAllStarLighten(a,b)a._isAllLighten=true a._astrolabeListItemAdapter:resetData{}
g.util:shader(a._centerStarImg,0,false)if not b then a:_floatCenterStarMotion()end a:_initAllStarLightenPage()a._allStarLightenPage:resetData(
a._selectedDto)end function _initAllStarLightenPage(a)if not a._allStarLightenPage then a._allStarLightenPage=
AstrolabeAllStarLightenPage:new()a._layout:addChild(a._allStarLightenPage)local b=a._allStarLightenPage:getSize()a._allStarLightenPage:setPosition(
ccp(g.config.design_w-b.width,(g.config.design_h-b.height)*.5))end a._allStarLightenPage:setVisible(true)a._infoPanel:setVisible(
false)a._infoPanel2:setVisible(false)a._bgPanel:setVisible(false)a._desBg:setVisible(false)end _B(_M,"_refreshLayout",
6998,"_attrBtnHandler",1108)function _lightBtnHandler(a)local b=a._selectedId local function c()local c=g.databaseManager.astrolabeReader:getAstrolabeDto(
b)local d=function()a._isTheLastStar=false a._isMoveEndSound=true a:_refreshLayout()end if c.changeHeroId and#c.changeHeroId
>0 then a:_changeHeroId(c,d)a:nextGuide()return end local e=a._isTheLastStar local f=function()g.loadingManager:hideBlankLoading()
g.mainData.userdata:updateFc()g.fcChangeMotionItem:show()if not e and#c.rewards>0 then g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{
items=c.rewards,closeCb=d})else d()end end if a._isTheLastStar then a:_playLightenCenterStarMotion(f)else local h=a._selectedIndex
local i=a._astrolabeListItemAdapter:getCellByIndex(h)a._isNewLastStar=(h==#a._selectedDto.astrolabeIds-1)if i then i:lightenStar(
f,a._layout)else f()end end a:nextGuide()end proxy:lightNode(a._selectedId,c,nil,a._layout)end function _lightBtnAutoHandler(a)local b=proxy:getHeroAttr()local function c(c)local d=g.databaseManager.astrolabeReader:getAstrolabeDto(c)local e=function()a._isTheLastStar=false a._isMoveEndSound=true a:_refreshLayout()end if d and d.changeHeroId and#d.changeHeroId>0 then proxy:showAstrolabeOkPanel(d,b,e)return end local f=a._selectedDto local h=f and(c==f.astrolabeIds[#f.astrolabeIds])local i=function()g.loadingManager:hideBlankLoading()g.mainData.userdata:updateFc()g.fcChangeMotionItem:show()if not h and d and d.rewards and#d.rewards>0 then g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{items=d.rewards,closeCb=e})else e()end end if h then a:_playLightenCenterStarMotion(i)else local j=a._selectedIndex local k=a._astrolabeListItemAdapter:getCellByIndex(j)a._isNewLastStar=(f and j==#f.astrolabeIds-1)if k then k:lightenStar(i,a._layout)else i()end end end proxy:lightNodeQuick(a._selectedId,c,nil,a._layout)end _B(_M,"_changeHeroId",
5343)function _playLightenCenterStarBoomMotion(a,b)g.loadingManager:hideBlankLoading()g.moduleManager.open(g.panelNameConst.astrolabeAllStarLightenPanel,{
dto=a._selectedDto,closeCb=b})g.util:shader(a._centerStarImg,0,false)if a._centerStarArmature1 then a._centerStarArmature1:setVisible(
false)end a:_setAllStarLighten(true)end _B(_M,"_playShake",2478,"_playFadeInFazhen2",6430,"_playFadeOutFazhen",5322,
"_playMoveToCenterStar",5859,"_playLightenCenterStarMotion",7587,"_createTitleImgMap",7693)function _createTitleImg(a,b)
local c local d=0 local e=0 if type(b)=="number"then c=g.baseNumberImage:new(g.numberImageConst.FIGHT_BAOJI,0)c:setText(
b)else c=ImageView:create()c:setAnchorPoint(ccp(0,0))c:loadTexture(string.format("%sdestinyWord/%s.png",g.resPathConst.GameImage,
b))end local f=c:getSize()d=f.width e=f.height return c,d,e end _B(_M,"_clearTitleImgMap",3591,"dispose",7921)function
_createEvents(a)local b={}b.Button_back=function()g.stat.sendStat(g.pointConst.POINT_GUANBITIANMING)a:nextGuide()a:close()
end b.Button_attribute=function()a:_attrBtnHandler()end b.Button_lighten=function()a:_lightBtnHandler()end b.Button_auto=function()a:_lightBtnAutoHandler()end b.Button_starSoul
=function()g.moduleManager.open(g.sceneNameConst.starSoulScene,nil,true)end return b end function _createTabSound(a)
local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_attribute=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_lighten
=58 b.Button_auto=58 b.Button_starSoul=g.soundConst.SOUND_UI_NORMAL_CLICK return b end _B(_M,"getName",349)function getGuideName(a)return
"AstrolabePanel"end _B(_M,"unregGuide",635,"nextGuide",833,"regGuide",634)function guideProcess(a,b)a._guideDto=b if b.subFlag
==1 then local c=a._backBtn a:_guideLogic(c,true)elseif b.subFlag==3 then local d=a._selectedDto.astrolabeIds[#a._selectedDto.astrolabeIds]
if a.proxy:checkLightConditionById(d)~=true then g.guideManager:jump(a._guideDto)return end local e=a._lightBtn a:_guideLogic(
e)elseif b.subFlag==2 then local f=a._selectedDto.astrolabeIds[#a._selectedDto.astrolabeIds]if a._selectedId==f then g.guideManager:jump(
a._guideDto)return end if a.proxy:checkLightConditionById(a._selectedId)~=true or a._selectedId==nil then g.guideManager:jump(
a._guideDto)return end local h=a._lightBtn a:_guideLogic(h)elseif b.subFlag==5 then a:nextGuide()end end _B(_M,
"_guideLogic",7722,"guideClear",108)end)_R("game/modules/astrolabe/AstrolabeProxy",function(...)module(...,_SC
"BaseProxy",_PS)AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"_B(_M,"getNextCanUpId",4936,
"getNextCanUpHeroQualityDistance",7367,"getAllCanShowPageIds",6621,"isNodeLight",1361,"getFirstCanLightId",6651,
"checkCanLightById",1360,"checkIsLightenById",1361,"checkLightConditionById",6218)function lightNode(a,b,c,d,e)if not a:checkIsLightenById(
b)and a:checkCanLightById(b)then local f=g.databaseManager.astrolabeReader:getAstrolabeDto(b)if not f.costStarNum or f.costStarNum
==0 or(f.costStarNum>0 and g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.DESTINY_STAR,f.costStarNum,true))then if
g.spendManager:checkItemIsEnoughByFixTb(f.costItem,true)then g.network:sendMsg(g.netConst.CS_ASTROLABE_ADD_NODE,function(
b)a:_lightNodeCb(b,f,c,d,e)end,{b})end end end end function lightNodeQuick(a,b,c,d,e)if not a:checkIsLightenById(b)and a:checkCanLightById(b)then local f=g.databaseManager.astrolabeReader:getAstrolabeDto(b)if not f.costStarNum or f.costStarNum==0 or(f.costStarNum>0 and g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.DESTINY_STAR,f.costStarNum,true))then if g.spendManager:checkItemIsEnoughByFixTb(f.costItem,true)then g.network:sendMsg("destiny.oneKeyAddNode",function(r)a:_lightNodeQuickCb(r,f,c,d,e)end,{b})end end end end function _lightNodeQuickCb(a,b,c,d,e,f)b=tonumber(b)if not b then return end a.lastLightenId=b local h=1 local i=g.databaseManager.astrolabeReader:getAstrolabeDto(c.id)while i do if i.costStarNum and i.costStarNum>0 then g.spendManager:spendByInfo(g.priceTypeConst.DESTINY_STAR,i.costStarNum)end if i.rewards and#i.rewards>0 then g.rewardManager:addRewardsByFixTb(i.rewards,false)end g.mainData.astrolabeData:lightNode(i.id)if i.changeHeroId and#i.changeHeroId>0 then g.mainData.herosData:getMajorHeroInfo():astrolabeChangeHtid(i.changeHeroId)end if i.id==b then break end if not i.backId or i.backId==0 then break end i=g.databaseManager.astrolabeReader:getAstrolabeDto(i.backId)h=h+1 if h>500 then break end end if d then d(b)end end _B(_M,"_lightNodeCb",6657,"getHeroAttr",6157,"showAstrolabeOkPanel",
6611,"_doCallBack",1266,"getAstrolableStar",925)function essentialData(a)return{g.mainData.astrolabeData}end _B(_M,"ins",
951)end)_R("game/modules/astrolabe/AstrolabeRewardIcon",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",2083)
function setWidth(a,b,c)a._width=b a._iconType=c end _B(_M,"_clearIcon",212,"resetData",5005,"_initRewardType1",6816,
"_initRewardType2",5165)function _initRewardType3(a)local b=g.mainData.userdata.utid%2 if b==0 then b=2 end local c=a._dto.changeHeroId
local d=c[b][2]local e=g.priceIconFactory:createIconById(g.priceTypeConst.HERO,d,nil,a._iconType)e:setAnchorPoint(
CCPoint(0.5,0.5));a:addChild(e)end function _initRewardType5(a)local b=g.mainData.userdata.utid%2 if b==0 then b=2 end
local c=g.mainData.userdata.utid local d=g.priceIconFactory:createIconById(g.priceTypeConst.HERO,c,nil,a._iconType)d:setAnchorPoint(
CCPoint(0.5,0.5));a:addChild(d)end function dispose(a)a:_clearIcon()super.dispose(a)end _B(_M,"createInstance",239)end)
_R("game/modules/astrolabe/AstrolabeStarItem",function(...)module(...,_SU"BaseListViewCell",_PS)proxy=_RM(
"astrolabe.AstrolabeProxy"):ins()_B(_M,"ctor",1012,"_initLayout",5142)function setData(a,b,c)super.setData(a,b,c)a._id=b.id
a._dto=g.databaseManager.astrolabeReader:getAstrolabeDto(a._id)a._nameLbl:setText(g.priceIconFactory:getPriceNameByTypeAndID(
g.priceTypeConst.ITEM,a._dto.costItem[1][1]))a:_refreshStarLayout()end _B(_M,"_refreshStarLayout",7809,
"startMove_RotateList",1077,"setSelected",1839,"_playMoveTo",7412,"_playFadeOut",5323)function _resetVisibleStatus(a,b)a._nameLbl:setVisible(
b)end _B(_M,"_initLightenArmature",5735,"_disposeLightenArmature",3586,"dispose",968)function lightenStar(a,b,c)local
function d()a:_refreshStarLayout()if b then b()end end AudioEngine.playEffectByID(437)c=c or a._layout if a._layout and
not tolua.isnull(a._layout)and c and not tolua.isnull(c)then local e=a._layout:convertToWorldSpace(ccp(0,0))e=c:convertToNodeSpace(
ccp(e.x,e.y))g.uiEffectUtil:playArmatureOnce("tianmingTX_dianliang","tianmingTX_dianliang",e,1,c,nil,d)else d()end end
function playLightCenterStarMotion(a,b,c,d)d=d or a._layout if a._layout and not tolua.isnull(a._layout)and d and not
tolua.isnull(d)then local e=a._layout:convertToWorldSpace(ccp(0,50))e=d:convertToNodeSpace(ccp(e.x,e.y))g.uiEffectUtil:playArmatureOnce(
"tianmingTX_jihuo","tianmingTX_jihuo",e,1,d,nil)end a:_playMoveTo(b,c)a:_playFadeOut()end end)_R(
"game/modules/astrolabe/AstrolabeTitleItem",function(...)module(...,_SU"BaseListViewCell",_PS)proxy=_RM(
"astrolabe.AstrolabeProxy"):ins()_B(_M,"ctor",1012)function _initLayout(a)a._layout=g.baseJsonUI:new(
"UI_destiny_destinyPage")a:addChild(a._layout)a._layout:addEvent(a:_createEvents())a._layout:addTouchBeginSoundMap(a:_createTabSound())
a._img=a._layout:getUIByName("Image_pic")a._nameLbl=a._layout:getUIByName("Label_name")g.util.addLabelStroke(a._nameLbl,
ccc3(0,0,0),2)a._selectBg=a._layout:getUIByName("Image_bg")a._selectBg:setVisible(false)end function _createTabSound(a)
local b={}b["Panel_27"]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON return b end function _createEvents(a)local b={}b[
"Panel_27"]=function()a:_clickHandler()end return b end function _clickHandler(a)a:cellSelectedBySelf()end function
setData(a,b,c)super.setData(a,b,c)a._dto=b a._nameLbl:setText(a._dto.name)a._img:loadTexture(string.format("%s%s.png",g.resPathConst.GameImage,
a._dto.icon))local d=proxy:getFirstCanLightId(a._dto.id)if d==-1 then g.util:shader(a._img,1,false)else g.util:shader(a._img,
0,false)end end function setSelected(a)super.setSelected(a)a._selectBg:setVisible(true)end function cancelSelected(a)
super.cancelSelected(a)a._selectBg:setVisible(false)end _B(_M,"dispose",224)end)
