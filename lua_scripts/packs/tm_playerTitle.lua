local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RT=_P.rt local _RU=_P.ru
_R("game/game_TM/modules_TM/playerTitle/HeroTitleFilterPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HeroTitleFilterItem=_RT"playerTitle.HeroTitleFilterItem"
heroTitleData=g.mainData_TM.heroTitleData
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"ctor",2791,"initPanel",6701,"initComp",6195,"setDataToUI",5460,"regNote",2,"removeNote",2,"createTabEvent",6112,"createTabSound",1968)
_BT(_M,"getName",428)
_B(_M,"clear",2952) end)
_R("game/game_TM/modules_TM/playerTitle/HeroTitleItem",function(...) module(...,_SU"BaseListViewCell",_PS)
heroTitleData=g.mainData_TM.heroTitleData
UIEffectUtil=_RU"UIEffectUtil"
heroTitleProxy=_RT("playerTitle.HeroTitleProxy"):ins()
_B(_M,"ctor",152,"initLayout",8328)
_BT(_M,"setData",8392)
_B(_M,"createTabSound",4381) _BT(_M,"getStrByAttrList",6346)
function createEventTable(a)
local b={}
b["Button_goto"]=
function()
g.moduleManager.open(g.panelNameConst_TM.playerTitleGuidePanel,{type=1,data=a.data})
end
b["Button_equip_show"]=
function()
heroTitleProxy:equipTitleShow(a.data)
end
b["Button_equip_attr"]=
function()
heroTitleProxy:equipTitleAttr(a.data)
end
return b
end
_B(_M,"setFunctionBtn",4558,"resetUI",3196,"clearData",1002,"dispose",3919) end)
_R("game/game_TM/modules_TM/playerTitle/HeroTitleProxy",function(...) module(...,_SC"BaseProxy_TM",_PS)
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
AttrCalculateUtil=_RT"heroFormation.AttrCalculateUtil"
heroTitleData=g.mainData_TM.heroTitleData
_ins=nil;
_B(_M,"ins",1057)
function ctor(a)super.ctor(a)a.formationCache={}end
function essentialData(a)return{heroTitleData}end
_B(_M,"sortTitleList",7634)
_BT(_M,"refreshFormationCache",4364)
_B(_M,"getSortWeight",5338,"checkTitleAct",1602)
function equipTitleShow(a,b,c)
g.network:sendMsg(g.netConst_TM.CS_HERO_TITLE_EQUIP,function(d,e)a:onEquipTitleShow(d,b,c)end,{b})
end
_BT(_M,"onEquipTitleShow",5250)
function equipTitleAttr(a,b,c)
g.network:sendMsg(g.netConst_TM.CS_HERO_TITLE_EQUIP_ATTR,function(d,e)a:onEquipTitleAttr(d,b,c)end,{b})
end
_BT(_M,"onEquipTitleAttr",7414)
function activateTitle(a,b,c)
local d=heroTitleData.titleData[b]
if d.data<1 then
g.alertSuspend:showAlert(lang("translate_1216"))
else
g.network:sendMsg(g.netConst_TM.CS_HERO_TITLE_ACTIVATE,function(d,e)a:onActivateTitle(d,b,c)end,{b})
end
end
_BT(_M,"onActivateTitle",7591)
_B(_M,"setShowTitle",6348,"setAttrTitle",6347) end)
_R("game/game_TM/modules_TM/playerTitle/PlayerTitleFilterItem",function(...) module(...,_SU"BaseListViewCell",_PS)
COLOR_CONST={lang("quality_1"),lang("quality_2"),lang("ui_1080"),lang("ui_1081"),lang("ui_2358"),lang("ui_2359")}
_B(_M,"ctor",6730,"setData",5717,"selectHandle",4544,"createTabEvent",2653,"createTabSound",1984,"dispose",224) end)
_R("game/game_TM/modules_TM/playerTitle/PlayerTitleFilterPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
PlayerTitleFilterItem=_RT"playerTitle.PlayerTitleFilterItem"
UIEffectUtil=_RU"UIEffectUtil"
QUALITY_CONST={6,5,4,3,2,1}
_B(_M,"ctor",2791,"initPanel",6701,"initComp",6196,"setDataToUI",5277,"regNote",2,"removeNote",2,"createTabEvent",6208,"createTabSound",1968)
_BT(_M,"getName",458)
_B(_M,"clear",2952) end)
_R("game/game_TM/modules_TM/playerTitle/PlayerTitleGuideCell",function(...) module(...,seeall("game.game_TM.ui_TM.BaseGuideCell"),_PS)
_B(_M,"ctor",7614)
function selected(a,b,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
if a._linkData.isOpen==true then
if a._linkData.linkDb.link_type==g.linkGuideConst.LINK_COPY then
g.moduleManager.open(g.panelNameConst_TM.copyPanel,{copyId=a._linkData.id})
elseif a._linkData.linkDb.link_type==g.linkGuideConst.LINK_SHOP then
g.shopManager_TM:openShopById(a._linkData.linkDb.link_id[1])
elseif a._linkData.linkDb.link_type==g.linkGuideConst.LINK_FUNCTION then
if a._linkData.linkDb.link_id[1]>0 then
g.linkTargetManager_TM:linkById(a._linkData.linkDb.link_id[1],a._linkData.linkDb.link_id[2])
else
g.alertSuspend:showAlert(lang("zyl_bag_62"))
return
end
elseif a._linkData.linkDb.link_type==g.linkGuideConst.LINK_NOT_OPEN then
g.alertSuspend:showAlert(lang("zyl_bag_62"))
return
elseif a._linkData.linkDb.link_type==g.linkGuideConst.LINK_NOT_JUMP then
return
elseif a._linkData.linkDb.link_type==g.linkGuideConst.LINK_HERO_LEGEND then
local d=a._linkData.copyHeroLegendData.pageInfo
local e={copyChapterId=d.id,copyId=a._linkData.id,backBtnCb=function()end}
g.moduleManager.open(g.sceneNameConst_TM.heroLegendStronghScene,e,true)
elseif a._linkData.linkDb.link_type==g.linkGuideConst.LINK_HERO_PILL then
local f=a._linkData.copyHeroPillData.pageInfo
local h=a._linkData.id
local i={copyChapterId=f.id,copyId=h,backBtnCb=function()end}
g.moduleManager.open(g.sceneNameConst_TM.pillCopyStronghScene,i,true)
end
sendNotification(g.noteConst.BAG_GUIDE_CLOSE)
else
g.alertSuspend:showAlert(lang("zyl_bag_63"))
end
end
end end)
_R("game/game_TM/modules_TM/playerTitle/PlayerTitleGuidePanel",function(...) module(...,_SU"BasePanel",_PS)
heroTitleData=g.mainData_TM.heroTitleData
playerTitleData=g.mainData_TM.playerTitleData
UIEffectUtil=_RU"UIEffectUtil"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
PlayerTitleGuideCell=_RT"playerTitle.PlayerTitleGuideCell"
LinkDto=require("game.game_TM.struct_TM.link.LinkDto")
_data=nil
function ctor(a,b,c)
super.ctor(a,b,c)
a._type=c.type
a._data=c.data
a:regNote()
a:_initLayout()
a:_initData()
end
_BT(_M,"regNote",3482,"removeNote",2825)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_timeMachine_Guide_Panel")
a.listview=a.panel:getUIByName("ListView_show")
a.nameLab=a.panel:getUIByName("Label_name")
a.Panel_title=a.panel:getUIByName("Panel_title")
a.Image_title=a.panel:getUIByName("Image_title")
g.util.addLabelStroke(a.nameLab,ccc3(0,0,0))
a:addWidget(a.panel)
a:setOutSideClose(true)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,PlayerTitleGuideCell,116,2,1,549,0)
end
function _initData(a)
local b=nil
if a._type==1 then
b=g.databaseManager_TM.heroTitleReader:getRowById(a._data)
local c=heroTitleData.titleData[a._data]
local d=ccc3(g.qualityColourConst.getColourByQualityId(b.quality))
a.nameLab:setColor(d)
a.nameLab:setText(string.format(lang("translate_1833"),b.hero_name,b.name))
elseif a._type==2 then
b=g.databaseManager_TM.playerTitleReader:getRowById(a._data)
local e=g.timeManager:getServerTime()
local f=playerTitleData.titleData[a._data]
local h=f.achieveCData
a.nameLab:setText(b.des)
local i=ccc3(g.qualityColourConst.getColourByQualityId(b.quality))
a.nameLab:setColor(i)
if b.quality==11 then
g.util.addLabelStroke(a.nameLab,ccc3(0x5b,0x30,0x0a))
end
end
a:_setItemId(b)
a:setTitleInfoById(b)
end
function _setItemId(a,b)
if b.show_type==2 then
a.Panel_title:setVisible(false)
a.Image_title:setVisible(true)
a.Image_title:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,b.large_pic))
elseif b.show_type==3 then
a.Image_title:setVisible(false)
a.Panel_title:setVisible(true)
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=b.arma_file
c.path="common/"
a.armature=g.actionDisplayManager:getActionSprite(c)
a.Panel_title:addNode(a.armature)
a.armature:playArmature(b.large_pic)
end
end
_B(_M,"setTitleInfoById",1593,"checkStronghLink",5911,"sortCopy",7014,"addHeroIcon",6761,"addItemIcon",7539,"addResIcon",6667,"dispose",6390)
_BT(_M,"getName",459) end)
_R("game/game_TM/modules_TM/playerTitle/PlayerTitleItem",function(...) module(...,_SU"BaseListViewCell",_PS)
playerTitleData=g.mainData_TM.playerTitleData
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"ctor",152,"initLayout",8364)
_BT(_M,"setData",8432)
_B(_M,"createTabSound",4381) _BT(_M,"getStrByAttrList",6346)
function createEventTable(a)
local b={}
b["Button_goto"]=
function()
g.moduleManager.open(g.panelNameConst_TM.playerTitleGuidePanel,{type=2,data=a.data})
end
b["Button_equip_show"]=
function()
local b=function(...)
a:resetUI()
a:setData(a.data,a.index)
end
playerTitleData:equipTitleShow(a.data,b)
end
b["Button_equip_attr"]=
function()
local b=function(...)
a:resetUI()
a:setData(a.data,a.index)
end
playerTitleData:equipTitleAttr(a.data,b)
end
return b
end
_B(_M,"setFunctionBtn",4558,"countDownCB",3154,"countDownCBFinish",1875,"resetUI",3798,"clearData",1002,"clearTimer",3319,"dispose",4348) end)
_R("game/game_TM/modules_TM/playerTitle/PlayerTitlePanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
playerTitleData=g.mainData_TM.playerTitleData
heroTitleData=g.mainData_TM.heroTitleData
HeadIcon=_RU"headIcon.headIcon"
BaseHeroIcon=require("game.struct.heroIcon.BaseHeroIcon")
heroTitleProxy=_RT("playerTitle.HeroTitleProxy"):ins()
PlayerTitleItem=_RT"playerTitle.PlayerTitleItem"
HeroTitleItem=_RT"playerTitle.HeroTitleItem"
function ctor(a,b,c)
super.ctor(a,b)
a.data=c
heroTitleProxy:refreshFormationCache()
heroTitleProxy:checkDataAvialable(function()
a:loadRes()
a:initPanel()
a:regNote()
a:panelReady()
end)
end
function initPanel(a)
a.typeMap={}
a.panel=g.baseJsonUI:new("UI_playerTitle_main")
a:addWidget(a.panel)
a.profilePnl=a.panel:getUIByName("Panel_profile")
a.showName=a.panel:getUIByName("Label_name_show")
a.attrName=a.panel:getUIByName("Label_name_attr")
a.equipAttrLab=a.panel:getUIByName("Label_equipAttr")
a.openAttrLab=a.panel:getUIByName("Label_openAttr")
a.filtrateBtn=a.panel:getUIByName("Button_filtrate")
a.filtrateImg=a.panel:getUIByName("Image_filtrate")
a.closeBtn=a.panel:getUIByName("Button_close")
a.redP={}
for b=1,7 do
a.redP[b]=a.panel:getUIByName("Image_redP"..b)
end
a.profile=HeadIcon:new()
a.profilePnl:addChild(a.profile)
a.heroProfile=BaseHeroIcon:new()
a.profilePnl:addChild(a.heroProfile)
a.heroProfile:setPosition(ccp(-40,-40))
local c=a.panel:getUIByName("ListView_main")
c:setDirection(1)
c:setTouchEnabled(true)
c:setBounceEnabled(true)
a.mainLVA=ListViewWithBaseCellAdapter:new()
a.mainLVA:regUI(c,PlayerTitleItem,115,0,1,935)
a.mainLVA:regCellCreater(a.cellCreater,a)
a.tabBtns={}
local d={}
for e=1,7 do
local f=a.panel:getUIByName("Button_tab"..e)
d[f]=function()a:tabButtonHandler(e)end
a.tabBtns[e]=f
if e<6 then f:setVisible(false)end
end
local h,i=a.tabBtns[1]:getPositionX(),a.tabBtns[1]:getPositionY()
local j,k=a.tabBtns[2]:getPositionX(),a.tabBtns[2]:getPositionY()
a.tabBtns[6]:setPosition(ccp(h,i))
a.tabBtns[7]:setPosition(ccp(j+1,k))
a.tabButtonList=TabButtonList:new()
a.tabButtonList:setButtons(d)
a.tabButtonList:setAllDefaultSound(g.soundConst.SOUND_UI_NORMAL_TABBUTTON)
local l=6
if a.data and a.data.page then
l=a.data.page
end
a.tabButtonList:setDefaultSelect(a.tabBtns[l])
a:tabButtonHandler(l)
a:refreshRedP()
a:refreshActivateAttr()
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"cellCreater",5829,"refreshActivateAttr",4869)
function refreshRedP(a)
a.redP[6]:setVisible(heroTitleData.redPoints[6-3]:getState())
a.redP[7]:setVisible(playerTitleData.redPoints[4]:getState())
end
_B(_M,"createTabSound",3345)
_BT(_M,"createEventTable",6064)
_B(_M,"tabButtonHandler",2761,"refreshButtons",4634)
_BT(_M,"refreshPanel",8424)
_B(_M,"resetFilterData",7927)
_BT(_M,"getName",460)
_BT(_M,"getStrByAttrList",6346)
function onEquipTitleChg(a,b)a:refreshPanel()end
_B(_M,"onTitleDataChg",160)
_BT(_M,"regNote",5548,"removeNote",4612)
_B(_M,"loadRes",1698,"removeRes",1705,"clear",5629) end)
_R("game/game_TM/modules_TM/playerTitle/struct/HeroTitleInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",4315,"initlayout",7182,"setData",1502)
_BT(_M,"setItemInfo",7197)
_B(_M,"addItemIcon",6216)
_BT(_M,"getName",429)
_B(_M,"dispose",2) end)
