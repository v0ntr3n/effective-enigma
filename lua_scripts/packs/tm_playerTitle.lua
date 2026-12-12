local _P=require("packs.init")local _SM=_P.sm local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SU=
_P.su local _SC=_P.sc local _RT=_P.rt local _RU=_P.ru _R("game/game_TM/modules_TM/playerTitle/HeroTitleFilterPanel",function(
...)module(...,_SM"playerTitle.HeroTitleFilterPanel",_PS)super=super.super HeroTitleFilterItem=_RT
"playerTitle.HeroTitleFilterItem"heroTitleData=g.mainData_TM.heroTitleData _B(_M,"initComp",6195,"setDataToUI",5460)_BT(_M,
"getName",428)end)_R("game/game_TM/modules_TM/playerTitle/HeroTitleItem",function(...)module(...,_SU"BaseListViewCell",_PS)
heroTitleData=g.mainData_TM.heroTitleData UIEffectUtil=_RU"UIEffectUtil"heroTitleProxy=_RT("playerTitle.HeroTitleProxy"):ins(
)_B(_M,"ctor",152,"initLayout",8328)_BT(_M,"setData",8392)_B(_M,"createTabSound",4381)_BT(_M,"getStrByAttrList",6346)function
createEventTable(a)local b={}b["Button_goto"]=function()g.moduleManager.open(g.panelNameConst_TM.playerTitleGuidePanel,{type=
1,data=a.data})end b["Button_equip_show"]=function()heroTitleProxy:equipTitleShow(a.data)end b["Button_equip_attr"]=function(
)heroTitleProxy:equipTitleAttr(a.data)end return b end _B(_M,"setFunctionBtn",4558,"resetUI",3196,"clearData",1002,"dispose",
3919)end)_R("game/game_TM/modules_TM/playerTitle/HeroTitleProxy",function(...)module(...,_SC"BaseProxy_TM",_PS)
FormationTipUtil=_RT"heroFormation.FormationTipUtil"AttrCalculateUtil=_RT"heroFormation.AttrCalculateUtil"heroTitleData=g.
mainData_TM.heroTitleData _B(_M,"ins",1057)function ctor(a)super.ctor(a)a.formationCache={}end function essentialData(a)
return{heroTitleData}end _B(_M,"sortTitleList",7634)_BT(_M,"refreshFormationCache",4364)_B(_M,"getSortWeight",5338,
"checkTitleAct",1602)function equipTitleShow(a,b,c)g.network:sendMsg(g.netConst_TM.CS_HERO_TITLE_EQUIP,function(d,e)a:
onEquipTitleShow(d,b,c)end,{b})end _BT(_M,"onEquipTitleShow",5250)function equipTitleAttr(a,b,c)g.network:sendMsg(g.
netConst_TM.CS_HERO_TITLE_EQUIP_ATTR,function(d,e)a:onEquipTitleAttr(d,b,c)end,{b})end _BT(_M,"onEquipTitleAttr",7414)
function activateTitle(a,b,c)local d=heroTitleData.titleData[b]if d.data<1 then g.alertSuspend:showAlert(lang(
"translate_1216"))else g.network:sendMsg(g.netConst_TM.CS_HERO_TITLE_ACTIVATE,function(d,e)a:onActivateTitle(d,b,c)end,{b})
end end _BT(_M,"onActivateTitle",7591)_B(_M,"setShowTitle",6348,"setAttrTitle",6347)end)_R(
"game/game_TM/modules_TM/playerTitle/PlayerTitleFilterItem",function(...)module(...,_SM"playerTitle.PlayerTitleFilterItem",
_PS)super=super.super COLOR_CONST={lang("quality_1"),lang("quality_2"),lang("ui_1080"),lang("ui_1081"),lang("ui_2358"),lang(
"ui_2359")}_B(_M,"setData",5717)end)_R("game/game_TM/modules_TM/playerTitle/PlayerTitleFilterPanel",function(...)module(...,
_SM"playerTitle.PlayerTitleFilterPanel",_PS)super=super.super PlayerTitleFilterItem=_RT"playerTitle.PlayerTitleFilterItem"
QUALITY_CONST={6,5,4,3,2,1}_B(_M,"initComp",6196,"setDataToUI",5277)_BT(_M,"getName",458)end)_R(
"game/game_TM/modules_TM/playerTitle/PlayerTitleGuideCell",function(...)module(...,seeall("game.game_TM.ui_TM.BaseGuideCell")
,_PS)_B(_M,"ctor",7614)function selected(a,b,c)if c==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(g.soundConst.
SOUND_CHAT_SEND_BTN)if a._linkData.isOpen==true then if a._linkData.linkDb.link_type==g.linkGuideConst.LINK_COPY then g.
moduleManager.open(g.panelNameConst_TM.copyPanel,{copyId=a._linkData.id})elseif a._linkData.linkDb.link_type==g.
linkGuideConst.LINK_SHOP then g.shopManager_TM:openShopById(a._linkData.linkDb.link_id[1])elseif a._linkData.linkDb.link_type
==g.linkGuideConst.LINK_FUNCTION then if a._linkData.linkDb.link_id[1]>0 then g.linkTargetManager_TM:linkById(a._linkData.
linkDb.link_id[1],a._linkData.linkDb.link_id[2])else g.alertSuspend:showAlert(lang("zyl_bag_62"))return end elseif a.
_linkData.linkDb.link_type==g.linkGuideConst.LINK_NOT_OPEN then g.alertSuspend:showAlert(lang("zyl_bag_62"))return elseif a.
_linkData.linkDb.link_type==g.linkGuideConst.LINK_NOT_JUMP then return elseif a._linkData.linkDb.link_type==g.linkGuideConst.
LINK_HERO_LEGEND then local d=a._linkData.copyHeroLegendData.pageInfo local e={copyChapterId=d.id,copyId=a._linkData.id,
backBtnCb=function()end}g.moduleManager.open(g.sceneNameConst_TM.heroLegendStronghScene,e,true)elseif a._linkData.linkDb.
link_type==g.linkGuideConst.LINK_HERO_PILL then local f=a._linkData.copyHeroPillData.pageInfo local h=a._linkData.id local i=
{copyChapterId=f.id,copyId=h,backBtnCb=function()end}g.moduleManager.open(g.sceneNameConst_TM.pillCopyStronghScene,i,true)end
sendNotification(g.noteConst.BAG_GUIDE_CLOSE)else g.alertSuspend:showAlert(lang("zyl_bag_63"))end end end end)_R(
"game/game_TM/modules_TM/playerTitle/PlayerTitleGuidePanel",function(...)module(...,_SU"BasePanel",_PS)heroTitleData=g.
mainData_TM.heroTitleData playerTitleData=g.mainData_TM.playerTitleData UIEffectUtil=_RU"UIEffectUtil"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"PlayerTitleGuideCell=_RT"playerTitle.PlayerTitleGuideCell"LinkDto
=require("game.game_TM.struct_TM.link.LinkDto")function ctor(a,b,c)super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._type=c.type a._data=c.data a:regNote()
a:_initLayout()a:_initData()end _BT(_M,"regNote",3482,"removeNote",2825)function _initLayout(a)a.panel=g.baseJsonUI:new(
"UI_timeMachine_Guide_Panel")a.listview=a.panel:getUIByName("ListView_show")a.nameLab=a.panel:getUIByName("Label_name")a.
Panel_title=a.panel:getUIByName("Panel_title")a.Image_title=a.panel:getUIByName("Image_title")g.util.addLabelStroke(a.nameLab
,ccc3(0,0,0))a:addWidget(a.panel)a:setOutSideClose(true)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a.
_listViewAdapter:regUI(a.listview,PlayerTitleGuideCell,116,2,1,549,0)end function _initData(a)local b=nil if a._type==1 then
b=g.databaseManager_TM.heroTitleReader:getRowById(a._data)local c=heroTitleData.titleData[a._data]local d=ccc3(g.
qualityColourConst.getColourByQualityId(b.quality))a.nameLab:setColor(d)a.nameLab:setText(string.format(lang("translate_1833"
),b.hero_name,b.name))elseif a._type==2 then b=g.databaseManager_TM.playerTitleReader:getRowById(a._data)local e=g.
timeManager:getServerTime()local f=playerTitleData.titleData[a._data]local h=f.achieveCData a.nameLab:setText(b.des)local i=
ccc3(g.qualityColourConst.getColourByQualityId(b.quality))a.nameLab:setColor(i)if b.quality==11 then g.util.addLabelStroke(a.
nameLab,ccc3(0x5b,0x30,0x0a))end end a:_setItemId(b)a:setTitleInfoById(b)end function _setItemId(a,b)if b.show_type==2 then a
.Panel_title:setVisible(false)a.Image_title:setVisible(true)a.Image_title:loadTexture(string.format("%s%s.png",g.resPathConst
.Icon,b.large_pic))elseif b.show_type==3 then a.Image_title:setVisible(false)a.Panel_title:setVisible(true)local c={}c.type=g
.modelConst.MT_NORMALEFFECT c.motion_id=b.arma_file c.path="common/"a.armature=g.actionDisplayManager:getActionSprite(c)a.
Panel_title:addNode(a.armature)a.armature:playArmature(b.large_pic)end end _B(_M,"setTitleInfoById",1593,"checkStronghLink",
5911,"sortCopy",7014,"addHeroIcon",6761,"addItemIcon",7539,"addResIcon",6667,"dispose",6390)_BT(_M,"getName",459)end)_R(
"game/game_TM/modules_TM/playerTitle/PlayerTitleItem",function(...)module(...,_SM"playerTitle.PlayerTitleItem",_PS)super=
super.super playerTitleData=g.mainData_TM.playerTitleData _B(_M,"initLayout",8364)_BT(_M,"setData",8432)_BT(_M,
"getStrByAttrList",6346)function createEventTable(a)local b={}b["Button_goto"]=function()g.moduleManager.open(g.
panelNameConst_TM.playerTitleGuidePanel,{type=2,data=a.data})end b["Button_equip_show"]=function()local b=function(...)a:
resetUI()a:setData(a.data,a.index)end playerTitleData:equipTitleShow(a.data,b)end b["Button_equip_attr"]=function()local b=
function(...)a:resetUI()a:setData(a.data,a.index)end playerTitleData:equipTitleAttr(a.data,b)end return b end end)_R(
"game/game_TM/modules_TM/playerTitle/PlayerTitlePanel",function(...)module(...,_SU"BasePanel",_PS)TabButtonList=_RU
"TabButtonList"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"playerTitleData=g.mainData_TM.playerTitleData
heroTitleData=g.mainData_TM.heroTitleData HeadIcon=_RU"headIcon.headIcon"BaseHeroIcon=require(
"game.struct.heroIcon.BaseHeroIcon")heroTitleProxy=_RT("playerTitle.HeroTitleProxy"):ins()PlayerTitleItem=_RT
"playerTitle.PlayerTitleItem"HeroTitleItem=_RT"playerTitle.HeroTitleItem"function ctor(a,b,c)super.ctor(a,b)a.data=c
heroTitleProxy:refreshFormationCache()heroTitleProxy:checkDataAvialable(function()a:loadRes()a:initPanel()a:regNote()a:
panelReady()end)end function initPanel(a)a.typeMap={}a.panel=g.baseJsonUI:new("UI_playerTitle_main")a:addWidget(a.panel)a.
profilePnl=a.panel:getUIByName("Panel_profile")a.showName=a.panel:getUIByName("Label_name_show")a.attrName=a.panel:
getUIByName("Label_name_attr")a.equipAttrLab=a.panel:getUIByName("Label_equipAttr")a.openAttrLab=a.panel:getUIByName(
"Label_openAttr")a.filtrateBtn=a.panel:getUIByName("Button_filtrate")a.filtrateImg=a.panel:getUIByName("Image_filtrate")a.
closeBtn=a.panel:getUIByName("Button_close")a.redP={}for b=1,7 do a.redP[b]=a.panel:getUIByName("Image_redP"..b)end a.profile
=HeadIcon:new()a.profilePnl:addChild(a.profile)a.heroProfile=BaseHeroIcon:new()a.profilePnl:addChild(a.heroProfile)a.
heroProfile:setPosition(ccp(-40,-40))local c=a.panel:getUIByName("ListView_main")c:setDirection(1)c:setTouchEnabled(true)c:
setBounceEnabled(true)a.mainLVA=ListViewWithBaseCellAdapter:new()a.mainLVA:regUI(c,PlayerTitleItem,115,0,1,935)a.mainLVA:
regCellCreater(a.cellCreater,a)a.tabBtns={}local d={}for e=1,7 do local f=a.panel:getUIByName("Button_tab"..e)d[f]=function()
a:tabButtonHandler(e)end a.tabBtns[e]=f if e<6 then f:setVisible(false)end end local h,i=a.tabBtns[1]:getPositionX(),a.
tabBtns[1]:getPositionY()local j,k=a.tabBtns[2]:getPositionX(),a.tabBtns[2]:getPositionY()a.tabBtns[6]:setPosition(ccp(h,i))a
.tabBtns[7]:setPosition(ccp(j+1,k))a.tabButtonList=TabButtonList:new()a.tabButtonList:setButtons(d)a.tabButtonList:
setAllDefaultSound(g.soundConst.SOUND_UI_NORMAL_TABBUTTON)local l=6 if a.data and a.data.page then l=a.data.page end a.
tabButtonList:setDefaultSelect(a.tabBtns[l])a:tabButtonHandler(l)a:refreshRedP()a:refreshActivateAttr()a.panel:addEvent(a:
createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())end _B(_M,"cellCreater",5829,"refreshActivateAttr",4869)
function refreshRedP(a)a.redP[6]:setVisible(heroTitleData.redPoints[6-3]:getState())a.redP[7]:setVisible(playerTitleData.
redPoints[4]:getState())end _B(_M,"createTabSound",3345)_BT(_M,"createEventTable",6064)_B(_M,"tabButtonHandler",2761,
"refreshButtons",4634)_BT(_M,"refreshPanel",8424)_B(_M,"resetFilterData",7927)_BT(_M,"getName",460)_BT(_M,"getStrByAttrList",
6346)function onEquipTitleChg(a,b)a:refreshPanel()end _B(_M,"onTitleDataChg",160)_BT(_M,"regNote",5548,"removeNote",4612)_B(
_M,"loadRes",1698,"removeRes",1705,"clear",5629)end)_R("game/game_TM/modules_TM/playerTitle/struct/HeroTitleInfoPanel",
function(...)module(...,_SM"playerTitle.struct.HeroTitleInfoPanel",_PS)super=super.super _BT(_M,"setItemInfo",7197)_BT(_M,
"getName",429)end)
_R("game/game_TM/modules_TM/playerTitle/HeroTitleGetPanel",function(...)
module( ... , seeall("ui.BasePanel") , package.seeall)
UIEffectUtil = require("ui.UIEffectUtil")
function ctor(self, options, data)
	super.ctor(self,options)
if not data then self:abortCtor()return end
	self.initData = data
	self:loadRes()
	self:initPanel()
	self:setOutSideClose(true)
	self:startMotion()
end
function initPanel(self)
	self.typeMap = {}
	self.panel = g.baseJsonUI:new("UI_playerTitle_heroTitleGet")
	self:addWidget(self.panel)
	local bgImg = self.panel:getUIByName("Image_bg")
	local titleImg = self.panel:getUIByName("Image_title")
	local nameLab = self.panel:getUIByName("Label_name")
	local backPnl = self.panel:getUIByName("Panel_backEffect")
	g.util.addLabelStrokeHex(nameLab,"000000",1)
	local cData = g.databaseManager_TM.heroTitleReader:getRowById(self.initData)
	nameLab:setText(string.format(lang("translate_1832"),cData.name))
	local color = ccc3(g.qualityColourConst.getColourByQualityId(cData.quality))
	nameLab:setColor(color)
	UIEffectUtil:playArmature("zhandoushengliTX_hengfu_guang",nil,ccp(0,0),1,backPnl)
	UIEffectUtil:playArmatureOnce("juntuanjianhseTX_lizixing",nil,ccp(0,0),9,titleImg,2)
	UIEffectUtil:playScaleTo2( bgImg, 0,1.2, 1, 1, 13,15)
end
function startMotion( self )
	UIEffectUtil:delayDoCallback(self.panel,120,function ( ... )
		self:close()
	end)
	UIEffectUtil:playFadeInAndMoveBy(self.panel,0,30,0,100)
	UIEffectUtil:playFadeOutAndMoveBy(self.panel,90,120,0,100)
end
function loadRes(self)
	g.assetManager:loadRes("copy/zhandoushengliTX_hengfu_guang")
	g.assetManager:loadRes("legion/juntuanjianhseTX_lizixing")
end
function removeRes(self)
	g.assetManager:removeRes("copy/zhandoushengliTX_hengfu_guang")
	g.assetManager:removeRes("legion/juntuanjianhseTX_lizixing")
end
function getName(self)
	return g.panelNameConst_TM.heroTitleGetPanel
end
function clear(self)
	g.timerManager:removeTimer(self.timer)
	self:removeRes()
	super.clear(self)
end
end)
_R("game/game_TM/modules_TM/playerTitle/PlayerTitleGetPanel",function(...)
module( ... , seeall("ui.BasePanel") , package.seeall)
UIEffectUtil = require("ui.UIEffectUtil")
function ctor(self, options, data)
	super.ctor(self,options)
if not data then self:abortCtor()return end
	self.initData = data
	self:loadRes()
	self:initPanel()
	self:setOutSideClose(true)
end
function initPanel(self)
	self.typeMap = {}
	self.panel = g.baseJsonUI:new("UI_playerTitle_titleGet")
	self:addWidget(self.panel)
	local bgImg = self.panel:getUIByName("Image_bg")
	local titleImg = self.panel:getUIByName("Image_title")
	local nameLab = self.panel:getUIByName("Label_name")
	local timeLab = self.panel:getUIByName("Label_isInfinite")
	local desLab = self.panel:getUIByName("Label_des")
	local backPnl = self.panel:getUIByName("Panel_backEffect")
	g.util.addLabelStrokeHex(nameLab,"000000",1)
	g.util.addLabelStrokeHex(timeLab,"000000",1)
	g.util.addLabelStrokeHex(desLab,"000000",1)
	local cData = g.databaseManager_TM.playerTitleReader:getRowById(self.initData)
	nameLab:setText(cData.name)
	if cData.is_infinite == 1 then
		timeLab:setText(lang("translate_1196"))
	else
		timeLab:setText(lang("ui_2189"))
	end
	desLab:setText(cData.des)
	UIEffectUtil:playArmature("zhandoushengliTX_hengfu_guang",nil,ccp(0,0),1,backPnl)
	UIEffectUtil:playArmatureOnce("juntuanjianhseTX_lizixing",nil,ccp(0,0),9,titleImg,2)
	UIEffectUtil:playScaleTo2( bgImg, 0,1.2, 1, 1, 13,15)
end
function loadRes(self)
	g.assetManager:loadRes("copy/zhandoushengliTX_hengfu_guang")
	g.assetManager:loadRes("legion/juntuanjianhseTX_lizixing")
end
function removeRes(self)
	g.assetManager:removeRes("copy/zhandoushengliTX_hengfu_guang")
	g.assetManager:removeRes("legion/juntuanjianhseTX_lizixing")
end
function getName(self)
	return g.panelNameConst_TM.playerTitleGetPanel
end
function clear(self)
	self:removeRes()
	super.clear(self)
end
end)
