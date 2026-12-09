local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=
_P.rm local _RS=_P.rs local _RU=_P.ru _R("game/modules/playerTitle/HeroTitleFilterItem",function(...)module(...,_SU
"BaseListViewCell",_PS)_B(_M,"ctor",6730,"setData",4318,"selectHandle",4544,"createTabEvent",2653,"createTabSound",1984,
"dispose",224)end)_R("game/modules/playerTitle/HeroTitleFilterPanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"HeroTitleFilterItem=_RM"playerTitle.HeroTitleFilterItem"
heroTitleData=g.mainData.heroTitleData UIEffectUtil=_RU"UIEffectUtil"_B(_M,"ctor",2791,"initPanel",6701,"initComp",6195,
"setDataToUI",5460,"regNote",2,"removeNote",2,"createTabEvent",6112,"createTabSound",1968,"getName",428,"clear",2952)end)_R(
"game/modules/playerTitle/HeroTitleGetPanel",function(...)module(...,_SU"BasePanel",_PS)UIEffectUtil=require"ui.UIEffectUtil"
function ctor(a,b,c)super.ctor(a,b) if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.initData=c a:loadRes()a:initPanel()a:setOutSideClose(true)a:startMotion()end function
initPanel(a)a.typeMap={}a.panel=g.baseJsonUI:new"UI_playerTitle_heroTitleGet"a:addWidget(a.panel)local b=a.panel:getUIByName
"Image_bg"local c=a.panel:getUIByName"Image_title"local d=a.panel:getUIByName"Label_name"local e=a.panel:getUIByName
"Panel_backEffect"g.util.addLabelStrokeHex(d,"000000",1)local f=g.databaseManager.heroTitleReader:getRowById(a.initData)d:
setText(string.format(lang"translate_1832",f.name))local h=ccc3(g.qualityColourConst.getColourByQualityId(f.quality))d:
setColor(h)UIEffectUtil:playArmature("zhandoushengliTX_hengfu_guang",nil,ccp(0,0),1,e)UIEffectUtil:playArmatureOnce(
"juntuanjianhseTX_lizixing",nil,ccp(0,0),9,c,2)UIEffectUtil:playScaleTo2(b,0,1.2,1,1,13,15)end function startMotion(a)
UIEffectUtil:delayDoCallback(a.panel,120,function(...)a:close()end)UIEffectUtil:playFadeInAndMoveBy(a.panel,0,30,0,100)
UIEffectUtil:playFadeOutAndMoveBy(a.panel,90,120,0,100)end _B(_M,"loadRes",1083,"removeRes",1086)function getName(a)return g.
panelNameConst.heroTitleGetPanel end function clear(a)g.timerManager:removeTimer(a.timer)a:removeRes()super.clear(a)end end
)_R("game/modules/playerTitle/HeroTitleItem",function(...)module(...,_SU"BaseListViewCell",_PS)heroTitleData=g.mainData.
heroTitleData UIEffectUtil=_RU"UIEffectUtil"heroTitleProxy=_RM("playerTitle.HeroTitleProxy"):ins()_B(_M,"ctor",152,
"initLayout",8328,"setData",8392,"getStrByAttrList",6346,"createTabSound",4381)function createEventTable(a)local b={}b[
"Button_goto"]=function()g.linkTargetManager:linkById(50)end b["Button_equip_show"]=function()heroTitleProxy:equipTitleShow(a
.data)end b["Button_equip_attr"]=function()heroTitleProxy:equipTitleAttr(a.data)end return b end _B(_M,"setFunctionBtn",4558,
"resetUI",3196,"clearData",1002,"dispose",3919)end)_R("game/modules/playerTitle/HeroTitleProxy",function(...)module(...,_SC
"BaseProxy",_PS)FormationTipUtil=_RM"heroFormation.FormationTipUtil"AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
heroTitleData=g.mainData.heroTitleData _B(_M,"ins",1057)function ctor(a)super.ctor(a)a.formationCache={}end function
essentialData(a)return{heroTitleData}end _B(_M,"sortTitleList",7634,"refreshFormationCache",4364,"getSortWeight",5338,
"checkTitleAct",1602)function equipTitleShow(a,b,c)g.network:sendMsg(g.netConst.CS_HERO_TITLE_EQUIP,function(d,e)a:
onEquipTitleShow(d,b,c)end,{b})end _B(_M,"onEquipTitleShow",5250)function equipTitleAttr(a,b,c)g.network:sendMsg(g.netConst.
CS_HERO_TITLE_EQUIP_ATTR,function(d,e)a:onEquipTitleAttr(d,b,c)end,{b})end _B(_M,"onEquipTitleAttr",7414)function
activateTitle(a,b,c)local d=heroTitleData.titleData[b]if d.data<1 then g.alertSuspend:showAlert(lang("translate_1216"))else g
.network:sendMsg(g.netConst.CS_HERO_TITLE_ACTIVATE,function(d,e)a:onActivateTitle(d,b,c)end,{b})end end _B(_M,
"onActivateTitle",7591,"setShowTitle",6348,"setAttrTitle",6347)end)_R("game/modules/playerTitle/PlayerTitleFilterItem",
function(...)module(...,_SU"BaseListViewCell",_PS)COLOR_CONST={lang("quality_1"),lang("quality_2"),lang("ui_1080"),lang(
"ui_1081"),lang("ui_2358"),lang("ui_2359")}_B(_M,"ctor",6730,"setData",5717,"selectHandle",4544,"createTabEvent",2653,
"createTabSound",1984,"dispose",224)end)_R("game/modules/playerTitle/PlayerTitleFilterPanel",function(...)module(...,_SU
"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"PlayerTitleFilterItem=_RM
"playerTitle.PlayerTitleFilterItem"UIEffectUtil=_RU"UIEffectUtil"QUALITY_CONST={6,5,4,3,2,1}_B(_M,"ctor",2791,"initPanel",
6701,"initComp",6196,"setDataToUI",5277,"regNote",2,"removeNote",2,"createTabEvent",6208,"createTabSound",1968,"getName",458,
"clear",2952)end)_R("game/modules/playerTitle/PlayerTitleGetPanel",function(...)module(...,_SU"BasePanel",_PS)UIEffectUtil=
_RU"UIEffectUtil"function ctor(a,b,c)super.ctor(a,b) if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.initData=c a:loadRes()a:initPanel()a:setOutSideClose(true)end function
initPanel(a)a.typeMap={}a.panel=g.baseJsonUI:new("UI_playerTitle_titleGet")a:addWidget(a.panel)local b=a.panel:getUIByName(
"Image_bg")local c=a.panel:getUIByName("Image_title")local d=a.panel:getUIByName("Label_name")local e=a.panel:getUIByName(
"Label_isInfinite")local f=a.panel:getUIByName("Label_des")local h=a.panel:getUIByName("Panel_backEffect")g.util.
addLabelStrokeHex(d,"000000",1)g.util.addLabelStrokeHex(e,"000000",1)g.util.addLabelStrokeHex(f,"000000",1)local i=g.
databaseManager.playerTitleReader:getRowById(a.initData)d:setText(i.name)if i.is_infinite==1 then e:setText(lang(
"translate_1196"))else e:setText(lang("ui_2189"))end f:setText(i.des)UIEffectUtil:playArmature(
"zhandoushengliTX_hengfu_guang",nil,ccp(0,0),1,h)UIEffectUtil:playArmatureOnce("juntuanjianhseTX_lizixing",nil,ccp(0,0),9,c,2
)UIEffectUtil:playScaleTo2(b,0,1.2,1,1,13,15)end function loadRes(a)g.assetManager:loadRes(
"copy/zhandoushengliTX_hengfu_guang")g.assetManager:loadRes("legion/juntuanjianhseTX_lizixing")end function removeRes(a)g.
assetManager:removeRes("copy/zhandoushengliTX_hengfu_guang")g.assetManager:removeRes("legion/juntuanjianhseTX_lizixing")end
function getName(a)return g.panelNameConst.playerTitleGetPanel end _B(_M,"clear",995)end)_R(
"game/modules/playerTitle/PlayerTitleGuidePanel",function(...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"BagGuideCell=_RM"bag.components.bagGuide.BagGuideCell"copyInfoDataController=_RM(
"copy.copyPanel.CopyInfoDataController"):ins()LinkDto=_RS"link.LinkDto"_B(_M,"ctor",5135,"regNote",3482,"removeNote",2825)
function _initLayout(a)a.panel=g.baseJsonUI:new("UI_guide_panel")a.listview=a.panel:getUIByName("ListView_show")a.lb_name=a.
panel:getUIByName("Label_name")a.img_icon=a.panel:getUIByName("Image_icon")a.lb_have=a.panel:getUIByName("Label_ownNum")a.
_oneKeySweepBtn=a.panel:getUIByName("Button_yijian")a._oneKeySweepBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)g.util.
addLabelStroke(a.lb_name,ccc3(0,0,0))a:addWidget(a.panel)a.img_icon:setVisible(false)a:setOutSideClose(true)a.
_listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listview,BagGuideCell,116,2,1,549,0)a.panel:
addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:_initData()end function createTabEvent(a)local
b={}b["Button_yijian"]=function(...)g.moduleManager.open(g.panelNameConst.copyOneKeySweepConfigPanel,{itemId=a._itemId})end
return b end function createTabSound(a)local b={}b["Button_yijian"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function
_initData(a)local b=nil local c=nil if type(a._data)=="table"then if a._type=="item"then b=a._data.dbItem.id c=a._data.dbItem
a:checkCopyData(c,function()if a.panel then a:setItemInfo(a._data)end end)else end else if a._type=="item"then b=a._data c=g.
itemFactory:getRecord(a._data)a:checkCopyData(c,function()if a.panel then a:setItemInfoById(a._data)end end)elseif a._type==
"res"then a:checkCopyData(g.databaseManager.priceIconReader:getRowById(a._data),function()if a.panel then a:setResInfoById(a.
_data)end end)else a:checkCopyData(g.databaseManager.heroReader:getRowById(a._data),function()if a.panel then a:
setHeroInfoById(a._data)end end)end end a:_setItemId(b,c)end function _setItemId(a,b,c)a._itemId=b if a._itemId==nil then a.
_oneKeySweepBtn:setVisible(false)else local d=g.mainData.userdata.level local e=d>=g.databaseManager.currentConfigReader:
getOneKeySweepLevelLimit()if(not c)or(not c.strongh_link)or#c.strongh_link==0 then e=false end a._oneKeySweepBtn:setVisible(e
)end end _B(_M,"setItemInfo",7853,"setItemInfoById",7871,"setResInfoById",6668,"setHeroInfoById",6711,"checkCopyData",6458,
"checkStronghLink",7198,"sortCopy",7014,"addHeroIcon",6761,"addItemIcon",7539,"addResIcon",6667,"dispose",6390,"getName",459)
end)_R("game/modules/playerTitle/PlayerTitleItem",function(...)module(...,_SU"BaseListViewCell",_PS)playerTitleData=g.
mainData.playerTitleData UIEffectUtil=_RU"UIEffectUtil"_B(_M,"ctor",152,"initLayout",8364,"setData",8432,"getStrByAttrList",
6346,"createTabSound",4381)function createEventTable(a)local b={}b["Button_goto"]=function()local b=playerTitleData.titleData
[a.data].achieveCData g.linkTargetManager:linkById(b.link_target_id)end b["Button_equip_show"]=function()local b=function(...
)a:resetUI()a:setData(a.data,a.index)end playerTitleData:equipTitleShow(a.data,b)end b["Button_equip_attr"]=function()local b
=function(...)a:resetUI()a:setData(a.data,a.index)end playerTitleData:equipTitleAttr(a.data,b)end return b end _B(_M,
"setFunctionBtn",4558,"countDownCB",3154,"countDownCBFinish",1875,"resetUI",3798,"clearData",1002,"clearTimer",3319,"dispose"
,4348)end)_R("game/modules/playerTitle/PlayerTitlePanel",function(...)module(...,_SU"BasePanel",_PS)TabButtonList=_RU
"TabButtonList"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"PlayerTitleItem=_RM"playerTitle.PlayerTitleItem"
HeroTitleItem=_RM"playerTitle.HeroTitleItem"playerTitleData=g.mainData.playerTitleData heroTitleData=g.mainData.heroTitleData
HeadIcon=_RU"headIcon.headIcon"BaseHeroIcon=require("game.struct.heroIcon.BaseHeroIcon")heroTitleProxy=_RM(
"playerTitle.HeroTitleProxy"):ins()function ctor(a,b,c)super.ctor(a,b) if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.data=c heroTitleProxy:refreshFormationCache()a:
loadRes()a:initPanel()a:regNote()a:panelReady()end function initPanel(a)a.typeMap={}a.panel=g.baseJsonUI:new(
"UI_playerTitle_main")a:addWidget(a.panel)a.profilePnl=a.panel:getUIByName("Panel_profile")a.showName=a.panel:getUIByName(
"Label_name_show")a.attrName=a.panel:getUIByName("Label_name_attr")a.equipAttrLab=a.panel:getUIByName("Label_equipAttr")a.
openAttrLab=a.panel:getUIByName("Label_openAttr")a.filtrateBtn=a.panel:getUIByName("Button_filtrate")a.filtrateImg=a.panel:
getUIByName("Image_filtrate")a.closeBtn=a.panel:getUIByName("Button_close")a.redP={}for b=1,7 do a.redP[b]=a.panel:
getUIByName("Image_redP"..b)end a.profile=HeadIcon:new()a.profilePnl:addChild(a.profile)a.heroProfile=BaseHeroIcon:new()a.
profilePnl:addChild(a.heroProfile)a.heroProfile:setPosition(ccp(-40,-40))local c=a.panel:getUIByName("ListView_main")c:
setDirection(1)c:setTouchEnabled(true)c:setBounceEnabled(true)a.mainLVA=ListViewWithBaseCellAdapter:new()a.mainLVA:regUI(c,
PlayerTitleItem,115,0,1,935)a.mainLVA:regCellCreater(a.cellCreater,a)a.tabBtns={}local d={}for e=1,7 do local f=a.panel:
getUIByName("Button_tab"..e)d[f]=function()a:tabButtonHandler(e)end a.tabBtns[e]=f end a.tabButtonList=TabButtonList:new()a.
tabButtonList:setButtons(d)a.tabButtonList:setAllDefaultSound(g.soundConst.SOUND_UI_NORMAL_TABBUTTON)local h=1 if a.data and
a.data.page then h=a.data.page end a.tabButtonList:setDefaultSelect(a.tabBtns[h])a:tabButtonHandler(h)a:refreshRedP()a:
refreshActivateAttr()a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())end _B(_M,
"cellCreater",5829,"refreshActivateAttr",4869)function refreshRedP(a)local pr=playerTitleData and playerTitleData.redPoints local hr=heroTitleData and heroTitleData.redPoints for b=1,3 do a.redP[b]:setVisible(pr and pr[b]and pr[b]:getState()or false)end for c=4,6 do a.redP[c]:setVisible(hr and hr[c-3]and hr[c-3]:getState()or false)end a.redP[7]:setVisible(pr and pr[4]and pr[4]:getState()or false)end _B(_M,"createTabSound",3345,"createEventTable",6064,"tabButtonHandler"
,2761,"refreshButtons",4634,"refreshPanel",8424,"resetFilterData",7927,"getName",460,"getStrByAttrList",6346)function
onEquipTitleChg(a,b)a:refreshPanel()end _B(_M,"onTitleDataChg",160,"regNote",5548,"removeNote",4612,"loadRes",1698,
"removeRes",1705,"clear",5629)end)_R("game/modules/playerTitle/struct/HeroTitleInfoPanel",function(...)module(...,_SU
"BasePanel",_PS)_B(_M,"ctor",4315,"initlayout",7182,"setData",1502,"setItemInfo",7197,"addItemIcon",6216,"getName",429,
"dispose",2)end)
