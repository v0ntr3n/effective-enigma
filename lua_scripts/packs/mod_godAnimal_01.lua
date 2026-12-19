local _P=require("packs.init")local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local
_SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru _R(
"game/modules/godAnimal/GodAnimalBookAttrPanel",function(...)module(...,_SU"BasePanel",_PS)GodAnimalBookData=g.mainData.godAnimalBookData
_B(_M,"ctor",3269,"initLayout",3897)function init(a)local b=GodAnimalBookData.attrMap for c,d in pairs(b)do local e=a:createItem(
c,d)a.listView:pushBackCustomItem(e)end end _B(_M,"createItem",7815)function getName(a)return g.panelNameConst.godAnimalBookAttrPanel
end end)_R("game/modules/godAnimal/GodAnimalBookComp",function(...)module(...,_SU"BaseUI",_PS)ListViewUnfixedWidthDto=
_RS"ListViewUnfixedWidthDto"ListViewUnfixedWidthAdapter=_RU
"listViewAdapter.listViewUnfixedWidthAdapter.ListViewUnfixedWidthAdapter"GodAnimalBookItem=_RM
"godAnimal.component.GodAnimalBookItem"GodAnimalBookEmptyItem=_RM"godAnimal.component.GodAnimalBookEmptyItem"
GodAnimalBookData=g.mainData.godAnimalBookData _B(_M,"ctor",2504)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_mythicalAnimal_handbook_comp")a:addChild(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(
a:createTabSound())a.bookLV=a.panel:getUIByName("ListView_mythicalAnimal")a.left=a.panel:getUIByName("Image_left")a.right
=a.panel:getUIByName("Image_right")end function init(a)local b=20 local c=50 local d=172 a.bookLVA=
ListViewUnfixedWidthAdapter:new()a.bookLVA:regUI(a.bookLV,nil,0,1)a.bookLVA:regCellCreater(a.unfixedCellCreater,a)local
e=function(b,c)if c==SCROLLVIEW_EVENT_SCROLL_END then if a.bookLVA:getPercent()<1 then a.left:setVisible(false)a.right:setVisible(
true)elseif a.bookLVA:getPercent()>99 then a.left:setVisible(true)a.right:setVisible(false)else a.left:setVisible(true)a.right:setVisible(
true)end end end a.bookLVA:regScorllViewEventCb(e)local f={}for g,h in ipairs(GodAnimalBookData._suitData)do local i=
ListViewUnfixedWidthDto:new()local j=#h.godAnimal_tid i:setData(h)i:setCellWidth((j-1)*b+d*j+c*2)table.insert(f,i)end
local k=ListViewUnfixedWidthDto:new()k:setData({})k:setCellWidth(444)table.insert(f,k)a.bookLVA:resetData(f)a.datalist=f
end function unfixedCellCreater(a,b,c)local d if c._data.id then d=1 else d=2 end local e=a.bookLVA:getCellByCellTypeFromPool(
"type_"..d)if e~=nil then return e end if d==1 then e=GodAnimalBookItem:new()else e=GodAnimalBookEmptyItem:new()end e:setCellType(
"type_"..d)return e end _B(_M,"createEventTable",2598,"createTabSound",1314)function onButtonAttr(a)g.moduleManager.open(
g.panelNameConst.godAnimalBookAttrPanel)end _B(_M,"createInstance",239,"dispose",2071)end)_R(
"game/modules/godAnimal/GodAnimalMainPanel",function(...)module(...,_SU"BasePanel",_PS)GodAnimalInfoUIAdapter=_RM
"godAnimal.component.GodAnimalInfoUIAdapter"GodAnimalStrengthUIAdapter=_RM
"godAnimal.component.GodAnimalStrengthUIAdapter"GodAnimalAdvanceStarUIAdapter=_RM
"godAnimal.component.GodAnimalAdvanceStarUIAdapter"GodAnimalProgressUIAdapter=_RM
"godAnimal.component.GodAnimalProgressUIAdapter"GodAnimalGuideUIAdapter=_RM"godAnimal.component.GodAnimalGuideUIAdapter"
GodAnimalAdvanceStarView=_RM"godAnimal.component.GodAnimalAdvanceStarView"GodAnimalArmatureView=_RM
"godAnimal.component.GodAnimalArmatureView"FormationProxy=_RM"formation.FormationProxy"GodAnimalProxy=_RM
"godAnimal.GodAnimalProxy"GodAnimalRedAndGoldUtil=_RM"godAnimal.upRedAndGold.GodAnimalRedAndGoldUtil"ResourcesUI=_RM
"uiModule.ResourcesFreeCombineUI"FormationUtil=_RM"heroFormation.FormationUtil"TabButtonList=require"ui.TabButtonList"
CircularQueue=require"lib.CircularQueue"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"FormationTipUtil=_RM
"heroFormation.FormationTipUtil"UIEffectUtil=require"ui.UIEffectUtil"GodAnimalProtectionProxy=_RM(
"godAnimal.protection.GodAnimalProtectionProxy"):ins()PAGE_INFO=1 PAGE_STRENGTH=2 PAGE_ADVANCE=3 PAGE_PROGRESS=4
PAGE_GUIDE=5 TYPE_DEFAULT=0 TYPE_FORMATION=1 CHOOSE_FORMATION=1 CHOOSE_PROTECTION=2 adapterMap={}adapterMap[PAGE_INFO]=
GodAnimalInfoUIAdapter adapterMap[PAGE_STRENGTH]=GodAnimalStrengthUIAdapter adapterMap[PAGE_ADVANCE]=
GodAnimalAdvanceStarUIAdapter adapterMap[PAGE_PROGRESS]=GodAnimalProgressUIAdapter adapterMap[PAGE_GUIDE]=
GodAnimalGuideUIAdapter resourcesUIMap={}resourcesUIMap[PAGE_INFO]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
resourcesUIMap[PAGE_STRENGTH]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[
PAGE_ADVANCE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_PROGRESS]={g.priceTypeConst.FC,
g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_GUIDE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
function ctor(a,b,c)super.ctor(a,b,c)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=
true end return end a._resourcesUI=nil a.adapterInsMap={}a.item=c.item a.page=c.page or PAGE_INFO a.type=c.type or
TYPE_DEFAULT a.choose_type=c.choose_type or CHOOSE_FORMATION a.protection_id=c.protection_id a.is_other_view=c.is_other_view
or false c.itemList=nil a:initQueue(c.itemList)a.formationProxy=FormationProxy:ins()a.godAnimalProxy=GodAnimalProxy:ins()
a:dataReady()end _B(_M,"dataReady",3664)function initLayout(a)a.panel=g.baseJsonUI:new"UI_mythicalAnimal_main"a:addWidget(
a.panel)a.redP={}a.label_name=a.panel:getUIByName"Label_name"a.label_pinji=a.panel:getUIByName"Label_pinji"a.label_position
=a.panel:getUIByName"Label_position"a.button_change=a.panel:getUIByName"Button_change"a.button_takeOff=a.panel:getUIByName
"Button_takeOff"a.panel_godAnimal=a.panel:getUIByName"Panel_godAnimal"a.strengthRp=a.panel:getUIByName
"Image_level_redpoint"a.advanceStarRp=a.panel:getUIByName"Image_shengxing_redpoint"a.progressRp=a.panel:getUIByName
"Image_shengjie_redpoint"a.img_change_red=a.panel:getUIByName"Image_change_redpoint"a.img_change_red:setVisible(false)a.bt_gold
=a.panel:getUIByName"Button_gold"a.img_gold_red=a.panel:getUIByName"Image_gold_redpoint"a.bt_darkGold=a.panel:getUIByName
"Button_darkGold"a.img_darkGold_red=a.panel:getUIByName"Image_darkGold_redpoint"a.bt_purpleGold=a.panel:getUIByName
"Button_purpulgold"a.img_purpleGold_red=a.panel:getUIByName"Image_purple_redpoint"a.bt_colorGold=a.panel:getUIByName
"Button_colorgold"a.img_colorGold_red=a.panel:getUIByName"Image_colorgold_redpoint"a.bt_trayGold=a.panel:getUIByName
"Button_trayGold"a.img_trayGold_red=a.panel:getUIByName"Image_trayGold_redpoint"a.panel_star=a.panel:getUIByName
"Panel_star"a.redP[PAGE_STRENGTH]={redP=a.strengthRp,cb=function(...)local b=a.godAnimalProxy:getCanLevelUp(a.item)
return b end}a.redP[PAGE_ADVANCE]={redP=a.advanceStarRp,cb=function(...)local b=a.godAnimalProxy:getCanStarUp(a.item)
return b end}a.redP[PAGE_PROGRESS]={redP=a.progressRp,cb=function(...)local b=a.godAnimalProxy:getCanProgress(a.item)
return b end}a:goldRedPoint()a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.godArmArmatrueView
=GodAnimalArmatureView:new()a.panel_godAnimal:addChild(a.godArmArmatrueView)a._effect_util=ArmSucessEffectUtil:new()a._effect_util:regPanel(
a.panel)a._star=GodAnimalAdvanceStarView:new()a._star:regUI(a.panel_star,260)a._star:setStarNum(a.item.star_level)if a.queue
==nil then a.panel:getUIByName"Button_left":setVisible(false)a.panel:getUIByName"Button_right":setVisible(false)end a:refreshButton()
end function refreshButton(a)if a:checkOpenGold()then a.bt_gold:setVisible(true)a.img_gold_red:setVisible(true)else a.bt_gold:setVisible(
false)a.img_gold_red:setVisible(false)end if a:checkOpenDarkGold()then a.bt_darkGold:setVisible(true)a.img_darkGold_red:setVisible(
true)else a.bt_darkGold:setVisible(false)a.img_darkGold_red:setVisible(false)end if a:checkOpenPurpleGold()then a.bt_purpleGold:setVisible(
true)a.img_purpleGold_red:setVisible(true)else a.bt_purpleGold:setVisible(false)a.img_purpleGold_red:setVisible(false)
end if a.item:isCanUpColorGold()then a.bt_colorGold:setVisible(true)if a.godAnimalProxy:isGodAnimalCanToColorGold(a.item)
then a.img_colorGold_red:setVisible(true)else a.img_colorGold_red:setVisible(false)end else a.bt_colorGold:setVisible(
false)end if a.item:isCanUpTrayGold()then a.bt_trayGold:setVisible(true)if a.godAnimalProxy:isGodAnimalCanToTrayGold(a.item)
or a.godAnimalProxy:isTrayGoldGiftRedPoint(a.item)then a.img_trayGold_red:setVisible(true)else a.img_trayGold_red:setVisible(
false)end else a.bt_trayGold:setVisible(false)end end function goldRedPoint(a)local b=a.godAnimalProxy:getStateRankData(
a.item)a.img_gold_red:setVisible(GodAnimalRedAndGoldUtil:isGodAnimalCanToRedGold(a.item,b))end function darkGoldRedPoint(
a)a.img_darkGold_red:setVisible(a.godAnimalProxy:isGodAnimalCanToDarkGold(a.item))end function purpleGoldRedPoint(a)a.img_purpleGold_red:setVisible(
a.godAnimalProxy:isGodAnimalCanToPurpleGold(a.item))end function checkOpenGold(a)if g.itemFactory:getRecord(a.item.dbItem.prototype).quality
>=g.itemQualityConst.ITEN_QUALITY_GOLD then return false end if a.item.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_ORANGE
and g.mainData.userdata.level>=g.mainData.userdata.currentConfig.godAnimal_gold_open then return true end return false
end _B(_M,"checkOpenDarkGold",4175,"checkOpenPurpleGold",4174,"initQueue",3950,"touchChangePet",3156)function
createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_change=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_takeOff=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_left=g.soundConst.SOUND_CHANGE_PAGE_BTN b.Button_right=g.soundConst.SOUND_CHANGE_PAGE_BTN
b.Button_gold=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_darkGold=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_purpulgold
=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_colorgold=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_trayGold=g.soundConst.SOUND_UI_NORMAL_CLICK
return b end function createEventTable(a)local b={}b.Button_back=function()a:close()end b.Button_change=function()a:onButtonChange()
end b.Button_takeOff=function()a:onButtonTakeOff()end b.Button_left=function()a:leftHandler()end b.Button_right=function()
a:rightHandler()end b.Button_gold=function()a:onGold()end b.Button_darkGold=function()a:onDarkGold()end b.Button_purpulgold
=function()a:onPurpleGold()end b.Button_colorgold=function()a:onButtonColorGold()end b.Button_trayGold=function()a:onButtonTrayGold()
end return b end function onButtonColorGold(a)local b=function(...)a:setItem()a.uiAdapter:update(a.item)end if a.godAnimalProxy:isGodAnimalCanEnterColorGold(
a.item,true)then g.moduleManager.open(g.panelNameConst.godAnimalColorGoldPanel,{a.item,b})end end function
onButtonTrayGold(a)local b=function(...)a:setItem()a.uiAdapter:update(a.item)end if a.godAnimalProxy:isGodAnimalCanEnterTrayGold(
a.item,true)then g.moduleManager.open(g.panelNameConst.godAnimalTrayGoldPanel,{a.item,b})end end function addNoter(a)
regNotification(g.noteConst.HERO_REMOVE_ARMING_OK,a.close,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)
regNotification(g.noteConst.GODANIMAL_BACK_UPDATE,a.onBackPanel,a)end function removeNoter(a)removeNotification(g.noteConst.HERO_REMOVE_ARMING_OK,
a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.GODANIMAL_BACK_UPDATE,a)end _B(_M,
"onBackPanel",1565,"bagUpdate",188,"leftHandler",2960,"rightHandler",2958)function onButtonChange(a)if a.type==
TYPE_FORMATION then local b=a.item.formationBind local c=function()a:close()end if b then g.moduleManager.open(g.panelNameConst.godAnimalChoosePanel,{
index=a.item.index,sure_back=c})elseif a.item.protectionPos then g.moduleManager.open(g.panelNameConst.godAnimalChoosePanel,{
use_type=a.choose_type,id=a.protection_id,sure_back=c})end end end function onButtonTakeOff(a)if a.type==TYPE_FORMATION
then if a.choose_type==CHOOSE_FORMATION then a.formationProxy:sendRemoveGodAnimal(a.item,a.item.index,function()a:close()
end)elseif a.choose_type==CHOOSE_PROTECTION then GodAnimalProtectionProxy:sendRemoveProtection(a.protection_id,function()
a:close()end)end end end function onGold(a)g.moduleManager.open(g.panelNameConst.godAnimalRedAndGoldPanel,a.item)end
function onDarkGold(a)g.moduleManager.open(g.panelNameConst.godAnimalDarkGoldPanel,{a.item})end function onPurpleGold(a)
if a.item.route>0 then g.moduleManager.open(g.panelNameConst.godAnimalPurpleGoldPanel,{a.item})else g.moduleManager.open(
g.panelNameConst.godAnimalPurpleGoldRoutePanel,{a.item})end end function setItem(a)a.button_change:setVisible(false)a.button_takeOff:setVisible(
false)if a.type==TYPE_DEFAULT then a.button_change:setVisible(false)a.button_takeOff:setVisible(false)else a.button_change:setVisible(
true)a.button_takeOff:setVisible(true)end a.label_name:setText(a.item.dbItem.name)local b=ccc3(g.qualityColourConst.getColourByQualityId(
a.item.dbItem.quality))a.label_name:setColor(b)a.label_pinji:setText(a.item.dbItem.item_class)if a.is_other_view then a.label_position:setText
""end if a.item:getIsBindFormation()then a.label_position:setVisible(true)else a.label_position:setVisible(false)end a:addGodAnimalView()
a:refreshButton()a:updateRedPoint()a:updateGodAnimalAdvanceStarView()end _B(_M,"setPage",2913)function initTabButtons(a,
b)local c=a.panel:getUIByName"Button_information"local d=a.panel:getUIByName"Button_levelUp"local e=a.panel:getUIByName
"Button_shengxing"local f=a.panel:getUIByName"Button_shengjie"local g=a.panel:getUIByName"Button_huoqutujing"a.tabButtons
=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,
0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local h={c,d,e,f,g}a.btnList=h local i={}i[c]=function()a:_tabBtnsHandler(
1)end i[d]=function()a:_tabBtnsHandler(2)end i[e]=function()a:_tabBtnsHandler(3)end i[f]=function()a:_tabBtnsHandler(4)
end i[g]=function()a:_tabBtnsHandler(5)end a.tabButtons:setButtons(i)a.tabButtons:setDefaultSelect(h[b])a.tabButtons:setBtnList(
h)a:setTabBtnListVisible()end _B(_M,"_tabBtnsHandler",1503)function setTabBtnListVisible(a)a.tabButtons:resetBtnVisible()
local b={}if a.is_other_view then b[PAGE_STRENGTH]=true b[PAGE_ADVANCE]=true b[PAGE_PROGRESS]=true b[PAGE_GUIDE]=true
end if next(b)then a.tabButtons:setBtnVisible(b)end end _B(_M,"showUIAdapter",5010)function getUIAdapter(a,b)local c=a.adapterInsMap[
b]if c==nil then local d=adapterMap[b]c=d:new()a.adapterInsMap[b]=c a.panel:addChild(c.panel)c.is_other_view=a.is_other_view
c:setItem(a.item)c.godAnimalMainPanel=a else c:update(a.item)end c.panel:setVisible(true)return c end _B(_M,
"addResourceUI",4511,"addGodAnimalView",4545)function updateRedPoint(a)for b=2,4 do local c=a.redP[b]c.redP:setVisible(c.cb())
end a:goldRedPoint()a:darkGoldRedPoint()a:purpleGoldRedPoint()end _B(_M,"updateRedPointById",2871,"onLevelUp",2785,
"playLvUpEffect",774,"playFlashEffect",192,"updateGodAnimalAdvanceStarView",1069)function getName(a)return g.panelNameConst.godAnimalMainPanel
end function close(a)if a.type==TYPE_FORMATION then FormationTipUtil:showFcTip()g.mainData.heroFormationData:clearGodAnimalRedP()
sendNotification(g.noteConst.FORMATION_GODANIMAL_CHG_OK)end super.close(a)end function clear(a)a.godArmArmatrueView:dispose()
a._star:dispose()a:removeNoter()a:removeRes()if a._resourcesUI then a._resourcesUI:dispose()a._resourcesUI=nil end a.currentAdapterClass
=nil a.uiAdapter=nil for b,c in pairs(a.adapterInsMap)do c:dispose()end a.adapterInsMap=nil if a._effect_util then a._effect_util:dispose()
a._effect_util=nil end g.util:reload_scripts_dir(g.scriptPath,"/game/modules/godAnimal")end function loadRes(a)g.assetManager:loadRes
"common/wujiangshengji_shengji_down"g.assetManager:loadRes"common/wujiangshengji_shengji_up"g.assetManager:loadRes
"common/qianghuajinglianTX"g.assetManager:loadRes"common/wjlihuisjTX_renwu"end function removeRes(a)g.assetManager:removeRes
"common/wujiangshengji_shengji_down"g.assetManager:removeRes"common/wujiangshengji_shengji_up"g.assetManager:removeRes
"common/qianghuajinglianTX"g.assetManager:removeRes"common/wjlihuisjTX_renwu"end end)_R(
"game/modules/godAnimal/GodAnimalProxy",function(...)module(...,_SC"BaseProxy",_PS)GodAnimalRedAndGoldUtil=_RM
"godAnimal.upRedAndGold.GodAnimalRedAndGoldUtil"ItemFactory=_RS("item.ItemFactory"):ins()_B(_M,"ins",951,"ctor",4341)
function reinforce(a,b,c)g.network:sendMsg(g.netConst.CS_GOD_ANIMAL_REINFORCE,function(c,d)a:onReinforce(c,d,b)end,{b.id,
c})end function onReinforce(a,b,c,d)local e=b["exp"]local f=b["newlv"]b["addExp"]=e-d.reinforce_exp d:setReinforceLevel(
f,e)if d["protectionPos"]then g.mainData.heroFormationData:setAttrProtectionCalculateFlag()end sendNotification(g.noteConst.GODANIMAL_REINFORCE_OK,
b)end function starUp(a,b,c)g.network:sendMsg(g.netConst.CS_GOD_ANIMAL_STAR,function(d,e)a:onStarUp(d,e,b,c)end,{b.id})
end function onStarUp(a,b,c,d,e)local f,h,i=d:getReinforceExp()d:setStarLevel(d.star_level+1)g.spendManager:spendByInfo(
g.priceTypeConst.COPPER,e)if d["protectionPos"]then g.mainData.heroFormationData:setAttrProtectionCalculateFlag()end
sendNotification(g.noteConst.GODANIMAL_STARUP_OK,b)end _B(_M,"progress",8301,"onProgress",5190,"getCanLevelUp",7053,
"getCanTouchLevelUp",7351)function getCanStarUp(a,b,c)if(b.star_level>=b:getStarMax())then if(c)then g.alertSuspend:showAlert(
lang("pet_9"))end return false end if b.reinforce_level<b["dbItem"]["star_need_level"][b.star_level+1]then if(c)then g.alertSuspend:showAlert(
lang("pet_10"))end return false end local d=b.dbItem local e=b.star_level+1 if d["star_cost_coin"][e]>g.mainData.userdata.copper
then if(c)then g.alertSuspend:showAlert(lang("pet_11"))end return false end local f,h=d["star_cost"][e][1],d["star_cost"][
e][2]local i,j=d["star_cost_num"][e][1],d["star_cost_num"][e][2]local k=g.mainData.bagData:getNumByTempId(f)local l=a:getGodAnimalItemMaterialNum(
h,b)local m=i<=k and j<=l if(c)and not m then g.alertSuspend:showAlert(lang("pet_12"))end return m end function
getCanProgress(a,b)local c,d,e=b:getProgressExp()if(c>=b:getProgressMax())then return false,"level_limit"end if b.reinforce_level
<b["dbItem"]["progress_need_level"][b.progress_level+1]then if(isShowAlert)then g.alertSuspend:showAlert(lang("pet_10"))
end return false,"strenth_level_not_enough"end local f=e-d local h=0 for i=1,3 do local j=a.progressItemList[i]local k=g.mainData.bagData:getNumByTempId(
j)local l=ItemFactory:getRecord(j)h=h+l["enhance_provide_exp"]*k end if(f>h)then return false,"item_limit"end return
true end function getCanTouchProgress(a,b)local c,d,e=b:getProgressExp()if(c>=b:getProgressMax())then return false,
"level_limit"end if b.reinforce_level<b["dbItem"]["progress_need_level"][b.progress_level+1]then if(isShowAlert)then g.alertSuspend:showAlert(
lang("pet_10"))end return false,"strenth_level_not_enough"end local f=e-d local h=0 for i=1,3 do local j=a.progressItemList[
i]local k=g.mainData.bagData:getNumByTempId(j)local l=ItemFactory:getRecord(j)h=h+l["enhance_provide_exp"]*k end if h==0
then return false,"item_limit"end return true end _B(_M,"getGodAnimalItemMaterialNum",1615)function getStateRankData(a,b)
local c={level=0,rank=0,rank_index=0,flag=3,rank_limit={0,0}}if not b or not b["dbItem"]then return c end if b["dbItem"][
"quality"]==g.itemQualityConst.ITEN_QUALITY_ORANGE then c["rank_limit"]=g.mainData.userdata.currentConfig[
"godAnimal_red_number"]c["cost_item"]=b["dbItem"]["red_cost"]c["cost_num"]=b["dbItem"]["red_cost_num"]c["cost_coin_num"]
=b["dbItem"]["red_cost_coin_num"]c["rank"]=b.red_rank or 0 c["rank_index"]=(b.red_rank or 0)*c["rank_limit"][2]c["level"]
=b.red_level or 0 c["flag"]=1 elseif b["dbItem"]["quality"]==g.itemQualityConst.ITEN_QUALITY_RED then c["rank_limit"]=g.mainData.userdata.currentConfig[
"godAnimal_gold_number"]c["cost_item"]=b["dbItem"]["gold_cost"]c["cost_num"]=b["dbItem"]["gold_cost_num"]c[
"cost_coin_num"]=b["dbItem"]["gold_cost_coin_num"]c["rank"]=b.gold_rank or 0 c["rank_index"]=(b.gold_rank or 0)*c[
"rank_limit"][2]c["level"]=b.gold_level or 0 c["flag"]=2 end return c end function getNoOperationGodAnimal(a,b)local c=g.mainData.bagData:getGodAnimals()
local d={}for e,f in ipairs(c)do if(b==f["templateId"])and(not f:isReinforced())and(not f:isProgressed())and(f.star_level
==0)then table.insert(d,f)end end return d end function sendGodAnimalToRedGold(a,b,c,d)if GodAnimalRedAndGoldUtil:isGodAnimalCanToRedGold(
b,c,true)==false then return false end local e local f=c.flag if f==1 then e="forge.toRedGodAnimal"else e=
"forge.toGoldGodAnimal"end g.network:sendMsg(e,function(e,f)a:onToRedGold(e,f,b,c,d)end,{b.id})return true end function
sendGodAnimalToDarkGold(a,b,c)if(a:isGodAnimalCanToDarkGold(b,true)==false)then return end g.network:sendMsg(
"forge.toDarkGoldGodAnimal",function(d,e)a:onToDarkGold(d,e,b,c)end,{b.id})return true end function
sendGodAnimalToPurpleGold(a,b,c)if(a:isGodAnimalCanToPurpleGold(b,true)==false)then return end g.network:sendMsg(
"forge.toPurpleGoldGodAnimal",function(d,e)a:onToPurpleGold(d,e,b,c)end,{b.id})return true end function onToRedGold(a,b,
c,d,e,f)if(b=="ok")then local h=e.cost_coin_num g.mainData.userdata:delCopper(h)if e.flag==1 then d:redLevelUp()else d:goldLevelUp()
end if d["protectionPos"]then g.mainData.heroFormationData:setAttrProtectionCalculateFlag()end if(f)then f()end end end
function onToDarkGold(a,b,c,d,e)if(b=="ok")then local f=d.dbItem.darkGold_cost_coin_num g.mainData.userdata:delCopper(f)
d:darkGoldLevelUp()if d["protectionPos"]then g.mainData.heroFormationData:setAttrProtectionCalculateFlag()end if(d:isPurpleGoldMax())
then sendNotification(g.noteConst.FORMATION_GODANIMAL_CHG_OK,d)end if(e)then e()end end end function onToPurpleGold(a,b,
c,d,e)if(b=="ok")then local f=d.dbItem.purpleGold_cost_coin g.mainData.userdata:delCopper(f)d:purpleGoldLevelUp()if d[
"protectionPos"]then g.mainData.heroFormationData:setAttrProtectionCalculateFlag()end if(d:isPurpleGoldMax())then
sendNotification(g.noteConst.FORMATION_GODANIMAL_CHG_OK,d)end if(e)then e()end end end function isGodAnimalCanToDarkGold(
a,b,c)local d=b["dbItem"]["darkGold_id"]if not d then if(c)then g.alertSuspend:showAlert(lang("translate_2715"))end
return false end if b:isDarkGoldMax()then if(c)then g.alertSuspend:showAlert(lang("translate_2716"))end return false end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_GOLD then if(c)then g.alertSuspend:showAlert(string.format(lang(
"translate_2717")))end return false end local e=g.itemFactory:getRecord(b.dbItem.prototype)["quality"]if e==g.itemQualityConst.ITEN_QUALITY_GOLD
and b.star_level<g.mainData.userdata.currentConfig["godAnimal_OriginalGold_levelupRequirements"]then if(c)then g.alertSuspend:showAlert(
string.format(lang("translate_2842")))end return false end local f=b.darkGold_level_attr_index+1 local h=b.dbItem.darkGold_cost_coin_num
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,h or 0,c)then return false end local i=b.dbItem.darkGold_cost[
f][1]if i and i>0 then local j=i local k=b.dbItem.darkGold_cost_num[f][1]if k>0 and k>g.mainData.bagData:getNumByTempId(
j)then if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=j})end return false end end local
l=b.dbItem.darkGold_cost[f][2]if l and l>0 then local m=l local n=b.dbItem.darkGold_cost_num[f][2]if n>g.mainData.bagData:getNumByTempId(
m)then if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=m})end return false end end
return true end function isGodAnimalCanToPurpleGold(a,b,c)local d=b["dbItem"]["after_purpleGold"]if not d then if(c)then
g.alertSuspend:showAlert(lang("translate_3103"))end return false end if b:isPurpleGoldMax()then if(c)then g.alertSuspend:showAlert(
lang("translate_3104"))end return false end local e=g.mainData.userdata.currentConfig["godanimal_purpleGold_limit"]if b.reinforce_level
<e then if(c)then g.alertSuspend:showAlert(string.format(lang("translate_3105"),e))end return false end if b.dbItem.quality
<g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then if(c)then g.alertSuspend:showAlert(string.format(lang("translate_3106")))
end return false end local f=b.purpleGold_level_attr_index+1 local h=b.dbItem.purpleGold_cost_coin if not g.spendManager:checkIsEnoughByInfo(
g.priceTypeConst.COPPER,h or 0,c)then return false end local i=g.databaseManager.godAnimalPurpleGoldUpReader:getRowById(
f)local j=i.star_level if(b.star_level<j)then if(c)then g.alertSuspend:showAlert(string.format(lang("translate_3027"),j))
end return false end local k=b.dbItem.purpleGold_cost_item[f][1]if k and k>0 then local l=k local m=b.dbItem.purpleGold_cost_num[
f][1]if m>0 and m>g.mainData.bagData:getNumByTempId(l)then if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{
type="item",data=l})end return false end end local n=b.dbItem.purpleGold_cost_item[f][2]if n and n>0 then local o=n
local p=b.dbItem.purpleGold_cost_num[f][2]if p>g.mainData.bagData:getNumByTempId(o)then if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{
type="item",data=o})end return false end end return true end function godAnimalChangeRoute(a,b,c,d)local e=b.dbItem.item_transfer_cost[
1]if not g.spendManager:checkIsEnoughByInfo(e[1],e[2],true)then return false end g.network:sendMsg(
"forge.changePurpleGoldGodAnimalRoute",function(e,f)a:onGodAnimalChangeRoute(e,f,b,c,d)end,{b.id,c})return true end
function onGodAnimalChangeRoute(a,b,c,d,e,f)d.route=e local h=d.dbItem.item_transfer_cost[1]g.spendManager:spendByInfo(h[
1],h[2])d:initPurpleGoldGiftMap()d:_caculateGoldGiftAttrMap()g.alertSuspend:showAlert(lang("translate_2835"))
sendNotification(g.noteConst.BROCHURE_PROGRESS_OK,d)if f then f()end end function godAnimalChooseRoute(a,b,c,d)g.network:sendMsg(
"forge.choosePurpleGoldGodAnimalRoute",function(e,f)a:onGodAnimalChooseRoute(e,f,b,c,d)end,{b.id,c})return true end
function onGodAnimalChooseRoute(a,b,c,d,e,f)d.route=e d:initPurpleGoldGiftMap()d:_caculateGoldGiftAttrMap()d:_calculateAttr()
sendNotification(g.noteConst.BROCHURE_PROGRESS_OK,d)if f then f()end end function isGodAnimalCanToColorGold(a,b,c)local
d=b["dbItem"]["colorGold_open"]if not d or d~=1 then if(c)then g.alertSuspend:showAlert(lang("translate_3570"))end
return false end if b:isColorGoldMax()then if(c)then g.alertSuspend:showAlert(lang("translate_3571"))end return false
end if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD then if(c)then g.alertSuspend:showAlert(string.format(
lang("translate_3572")))end return false end local e=g.mainData.userdata.currentConfig.godAnimal_colorGold_limit if(b.reinforce_level
<e)then if(c)then g.alertSuspend:showAlert(string.format(lang("translate_3573"),e))end return false end local f=b.colorGold_level_attr_index
+1 local h=b.dbItem.colorGold_cost_coin if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,h or 0,c)then
return false end local i=b.dbItem local j=i.colorGold_cost_item local k=i.colorGold_cost_num local l=i.colorGold_cost_item2
local m=i.colorGold_cost_num2 if j then local n=j local o=k[f]if o>0 and o>g.mainData.bagData:getNumByTempId(n)then if c
then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=n})end return false end end if l then local p
=l local q=m[f]if q>0 and g.itemFactory:getItemTypeByTid(p)~=g.itemConsts.ITEM_TYPE_GOD_ANIMAL and q>g.mainData.bagData:getNumByTempId(
p)then if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=p})end return false elseif q>0
and g.itemFactory:getItemTypeByTid(p)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL and q>a:getGodAnimalItemMaterialNum(p,b)then if
c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=p})end return false end end return true end
function isGodAnimalCanEnterColorGold(a,b,c)local d=b["dbItem"]["colorGold_open"]if not d or d~=1 then if(c)then g.alertSuspend:showAlert(
lang("translate_3570"))end return false end if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD then if(c)
then g.alertSuspend:showAlert(string.format(lang("translate_3572")))end return false end return true end function
isGiftRedPoint(a,b)if b.colorGoldRoute==0 then return b:isUpColorGold()end for c,d in ipairs(b.dbItem.colorgift[b.colorGoldRoute])
do if a:isGodAnimalCanAddGift(b,d)then return true end end return false end function isGodAnimalCanAddGift(a,b,c,d)local
e=g.databaseManager.godAnimalColorGoldGiftReader:getRowById(c)if b.colorGoldGifts[c]and b.colorGoldGifts[c]>=e.level
then return false,lang("translate_3140")end if b.colorGold_rank<e.limit then return false,lang("translate_3141")..e.limit
end local f=false for h,i in ipairs(e.gift_limit)do if b.colorGoldGifts[i]and b.colorGoldGifts[i]>0 then f=true end end
if not f and next(e.gift_limit)then return false,lang("translate_3142")end if b._colorGoldGiftPointUsed<(e.gift_point_limit
or 0)then return false,lang("translate_3143")..e.gift_point_limit end for j,k in ipairs(e.limitgift)do if b.colorGoldGifts[
k]and b.colorGoldGifts[k]>0 then return false,lang("translate_3144")end end local l=e.cost[(b.colorGoldGifts[c]or 0)+1]
if l+b._colorGoldGiftPointUsed>b._colorGoldGiftPoint then return false,lang("translate_3126")end return true end
function godAnimalChooseColorGoldRoute(a,b,c,d)g.network:sendMsg("forge.chooseColorGoldGodAnimalRoute",function(e,f)a:onGodAnimalChooseColorGoldRoute(
e,f,b,c,d)end,{b.id,c})return true end function onGodAnimalChooseColorGoldRoute(a,b,c,d,e,f)d.colorGoldRoute=e d:_init()
d:_caculateRedAttrMap()d:_caculateRedGiftAttrMap()d:_caculateGoldAttrMap()d:_caculateGoldGiftAttrMap()d:_caculateDarkGoldAttrMap()
d:_caculateDarkGoldGiftAttrMap()d:_caculatePurpleGoldAttrMap()d:_caculatePurpleGoldGiftAttrMap()d:_caculateColorGoldAttrMap()
d:_calculateColorGoldGiftAttrMap()d:unionInfoInitState()d:_calculateUnionAttr()d:_calculateAttr()d:_setCalculateFlag()
sendNotification(g.noteConst.BROCHURE_PROGRESS_OK,d)sendNotification(g.noteConst.COLOR_GOLD_GIFT_CHANGE,d)
sendNotification(g.noteConst.FORMATION_GODANIMAL_CHG_OK,d)if f then f()end end function godAnimalResetGift(a,b,c)if(not
b.colorGoldRoute or b.colorGoldRoute==0)then return end local d=g.mainData.userdata.currentConfig.colorgold_reset if not
g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then return false end g.network:sendMsg(
"forge.resetColorGoldGodAnimalGift",function(d,e)a:onGodAnimalResetGift(b,c)end,{b.id})end function onGodAnimalResetGift(
a,b,c)local d=g.mainData.userdata.currentConfig.colorgold_reset g.spendManager:spendByInfo(g.priceTypeConst.GOLD,d)b.colorGoldRoute
=0 b.colorGoldGifts={}b._colorGoldGiftPointUsed=0 b:_init()b:_caculateRedAttrMap()b:_caculateRedGiftAttrMap()b:_caculateGoldAttrMap()
b:_caculateGoldGiftAttrMap()b:_caculateDarkGoldAttrMap()b:_caculateDarkGoldGiftAttrMap()b:_caculatePurpleGoldAttrMap()b:_caculatePurpleGoldGiftAttrMap()
b:_caculateColorGoldAttrMap()b:_calculateColorGoldGiftAttrMap()b:unionInfoInitState()b:_calculateUnionAttr()b:_calculateAttr()
b:_setCalculateFlag()if(a.formationPos)then g.mainData.heroFormationData:getMoraleCalculateData():setDirty()g.mainData.heroFormationData:getMoraleCalculateData():setRedDirty()
end if b["protectionPos"]then g.mainData.heroFormationData:setAttrProtectionCalculateFlag()end sendNotification(g.noteConst.BROCHURE_PROGRESS_OK,
b)sendNotification(g.noteConst.COLOR_GOLD_GIFT_CHANGE)sendNotification(g.noteConst.FORMATION_GODANIMAL_CHG_OK,b)if c
then c()end end function godAnimalAddGift(a,b,c,d)if(a:isGodAnimalCanAddGift(b,c)==false)then return end g.network:sendMsg(
"forge.addColorGoldGodAnimalGift",function(e,f)a:onGodAnimalAddGift(b,c,d)end,{b.id,c})end function onGodAnimalAddGift(a,
b,c,d)b.colorGoldGifts[c]=(b.colorGoldGifts[c]or 0)+1 local e=g.databaseManager.godAnimalColorGoldGiftReader:getRowById(
c)b._colorGoldGiftPointUsed=b._colorGoldGiftPointUsed+e.cost[b.colorGoldGifts[c]]b:updateColorGoldGiftMap()b:_caculateRedAttrMap()
b:_caculateRedGiftAttrMap()b:_caculateGoldAttrMap()b:_caculateGoldGiftAttrMap()b:_caculateDarkGoldAttrMap()b:_caculateDarkGoldGiftAttrMap()
b:_caculatePurpleGoldAttrMap()b:_caculatePurpleGoldGiftAttrMap()b:_caculateColorGoldAttrMap()b:_calculateColorGoldGiftAttrMap()
b:unionInfoInitState()b:_calculateUnionAttr()b:_calculateAttr()b:_setCalculateFlag()if b["protectionPos"]then g.mainData.heroFormationData:setAttrProtectionCalculateFlag()
end sendNotification(g.noteConst.BROCHURE_PROGRESS_OK,b)sendNotification(g.noteConst.COLOR_GOLD_GIFT_CHANGE)
sendNotification(g.noteConst.FORMATION_GODANIMAL_CHG_OK,b)if d then d()end end function sendGodAnimalToColorGold(a,b,c)
if(a:isGodAnimalCanToColorGold(b,true)==false)then return end g.network:sendMsg("forge.toColorGoldGodAnimal",function(d,
e)a:onToColorGold(d,e,b,c)end,{b.id})return true end function onToColorGold(a,b,c,d,e)if(b=="ok")then local f=d["dbItem"][
"colorGold_cost_coin"]g.mainData.userdata:delCopper(f)d:colorGoldLevelUp()if d["protectionPos"]then g.mainData.heroFormationData:setAttrProtectionCalculateFlag()
end if(d:isColorGoldMax())then sendNotification(g.noteConst.FORMATION_GODANIMAL_CHG_OK,d)end if(e)then e()end end end
function isGodAnimalCanToTrayGold(a,b,c)local d=b["dbItem"]["trayGold_open"]if not d or d~=1 then if(c)then g.alertSuspend:showAlert(
lang("translate_4228"))end return false end if b:isTrayGoldMax()then if(c)then g.alertSuspend:showAlert(lang(
"translate_4229"))end return false end if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD then if(c)then g.alertSuspend:showAlert(
string.format(lang("translate_4230")))end return false end local e=g.mainData.userdata.currentConfig.godAnimal_trayGold_limit
if(b.reinforce_level<e)then if(c)then g.alertSuspend:showAlert(string.format(lang("translate_4231"),e))end return false
end local f=b.trayGold_level_attr_index+1 local h=b.dbItem.trayGold_cost_coin if not g.spendManager:checkIsEnoughByInfo(
g.priceTypeConst.COPPER,h or 0,c)then return false end local i=b.dbItem local j=i.trayGold_cost_item local k=i.trayGold_cost_num
local l=i.trayGold_cost_item2 local m=i.trayGold_cost_num2 if j then local n=j local o=k[f]if o>0 and o>g.mainData.bagData:getNumByTempId(
n)then if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=n})end return false end end if l
then local p=l local q=m[f]if q>0 and g.itemFactory:getItemTypeByTid(p)~=g.itemConsts.ITEM_TYPE_GOD_ANIMAL and q>g.mainData.bagData:getNumByTempId(
p)then if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=p})end return false elseif q>0
and g.itemFactory:getItemTypeByTid(p)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL and q>a:getGodAnimalItemMaterialNum(p,b)then if
c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=p})end return false end end return true end
function isGodAnimalCanEnterTrayGold(a,b,c)local d=b["dbItem"]["trayGold_open"]if not d or d~=1 then if(c)then g.alertSuspend:showAlert(
lang("translate_4228"))end return false end if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD then if(c)
then g.alertSuspend:showAlert(string.format(lang("translate_4230")))end return false end return true end function
isTrayGoldGiftRedPoint(a,b)if b.trayGoldRoute==0 then return b:isUpTrayGold()end for c,d in ipairs(b.dbItem.trayGoldgift[
b.trayGoldRoute])do if a:isGodAnimalCanAddTrayGoldGift(b,d)then return true end end return false end function
isGodAnimalCanAddTrayGoldGift(a,b,c,d)local e=g.databaseManager.godAnimalTrayGoldGiftReader:getRowById(c)if b.trayGoldGifts[
c]and b.trayGoldGifts[c]>=e.level then return false,lang("translate_3140")end if b.trayGold_rank<e.limit then return
false,lang("translate_3749")..e.limit end local f=false for h,i in ipairs(e.gift_limit)do if b.trayGoldGifts[i]and b.trayGoldGifts[
i]>0 then f=true end end if not f and next(e.gift_limit)then return false,lang("translate_3142")end if b._trayGoldGiftPointUsed
<(e.gift_point_limit or 0)then return false,lang("translate_3143")..e.gift_point_limit end for j,k in ipairs(e.limitgift)
do if b.trayGoldGifts[k]and b.trayGoldGifts[k]>0 then return false,lang("translate_3144")end end local l=e.cost[(b.trayGoldGifts[
c]or 0)+1]if l+b._trayGoldGiftPointUsed>b._trayGoldGiftPoint then return false,lang("translate_3126")end return true end
function godAnimalChooseTrayGoldRoute(a,b,c,d)g.network:sendMsg("forge.chooseNirvanaGoldGodAnimalRoute",function(e,f)a:onGodAnimalChooseTrayGoldRoute(
e,f,b,c,d)end,{b.id,c})return true end function onGodAnimalChooseTrayGoldRoute(a,b,c,d,e,f)d.trayGoldRoute=e d:_init()d:_caculateRedAttrMap()
d:_caculateRedGiftAttrMap()d:_caculateGoldAttrMap()d:_caculateGoldGiftAttrMap()d:_caculateDarkGoldAttrMap()d:_caculateDarkGoldGiftAttrMap()
d:_caculatePurpleGoldAttrMap()d:_caculatePurpleGoldGiftAttrMap()d:_caculateColorGoldAttrMap()d:_calculateColorGoldGiftAttrMap()
d:_caculateTrayGoldAttrMap()d:_calculateTrayGoldGiftAttrMap()d:unionInfoInitState()d:_calculateUnionAttr()d:_calculateAttr()
d:_setCalculateFlag()sendNotification(g.noteConst.BROCHURE_PROGRESS_OK,d)sendNotification(g.noteConst.COLOR_GOLD_GIFT_CHANGE,
d)sendNotification(g.noteConst.FORMATION_GODANIMAL_CHG_OK,d)if f then f()end end function godAnimalResetTrayGoldGift(a,b,
c)if(not b.trayGoldRoute or b.trayGoldRoute==0)then return end local d=g.mainData.userdata.currentConfig.trayGold_reset
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then return false end g.network:sendMsg(
"forge.resetNirvanaGoldGodAnimalGift",function(d,e)a:onGodAnimalResetTrayGoldGift(b,c)end,{b.id})end function
onGodAnimalResetTrayGoldGift(a,b,c)local d=g.mainData.userdata.currentConfig.trayGold_reset g.spendManager:spendByInfo(g.priceTypeConst.GOLD,
d)b.trayGoldRoute=0 b.trayGoldGifts={}b._trayGoldGiftPointUsed=0 b:_init()b:_caculateRedAttrMap()b:_caculateRedGiftAttrMap()
b:_caculateGoldAttrMap()b:_caculateGoldGiftAttrMap()b:_caculateDarkGoldAttrMap()b:_caculateDarkGoldGiftAttrMap()b:_caculatePurpleGoldAttrMap()
b:_caculatePurpleGoldGiftAttrMap()b:_caculateColorGoldAttrMap()b:_calculateColorGoldGiftAttrMap()b:_caculateTrayGoldAttrMap()
b:_calculateTrayGoldGiftAttrMap()b:unionInfoInitState()b:_calculateUnionAttr()b:_calculateAttr()b:_setCalculateFlag()if(
a.formationPos)then g.mainData.heroFormationData:getMoraleCalculateData():setDirty()g.mainData.heroFormationData:getMoraleCalculateData():setRedDirty()
end if b["protectionPos"]then g.mainData.heroFormationData:setAttrProtectionCalculateFlag()end sendNotification(g.noteConst.BROCHURE_PROGRESS_OK,
b)sendNotification(g.noteConst.COLOR_GOLD_GIFT_CHANGE)sendNotification(g.noteConst.FORMATION_GODANIMAL_CHG_OK,b)if c
then c()end end function godAnimalAddTrayGoldGift(a,b,c,d)if(a:isGodAnimalCanAddTrayGoldGift(b,c)==false)then return end
g.network:sendMsg("forge.addNirvanaGoldGodAnimalGift",function(e,f)a:onGodAnimalAddTrayGoldGift(b,c,d)end,{b.id,c})end
function onGodAnimalAddTrayGoldGift(a,b,c,d)b.trayGoldGifts[c]=(b.trayGoldGifts[c]or 0)+1 local e=g.databaseManager.godAnimalTrayGoldGiftReader:getRowById(
c)b._trayGoldGiftPointUsed=b._trayGoldGiftPointUsed+e.cost[b.trayGoldGifts[c]]b:updateTrayGoldGiftMap()b:_caculateRedAttrMap()
b:_caculateRedGiftAttrMap()b:_caculateGoldAttrMap()b:_caculateGoldGiftAttrMap()b:_caculateDarkGoldAttrMap()b:_caculateDarkGoldGiftAttrMap()
b:_caculatePurpleGoldAttrMap()b:_caculatePurpleGoldGiftAttrMap()b:_caculateColorGoldAttrMap()b:_calculateColorGoldGiftAttrMap()
b:_caculateTrayGoldAttrMap()b:_calculateTrayGoldGiftAttrMap()b:unionInfoInitState()b:_calculateUnionAttr()b:_calculateAttr()
b:_setCalculateFlag()if b["protectionPos"]then g.mainData.heroFormationData:setAttrProtectionCalculateFlag()end
sendNotification(g.noteConst.BROCHURE_PROGRESS_OK,b)sendNotification(g.noteConst.COLOR_GOLD_GIFT_CHANGE)sendNotification(
g.noteConst.FORMATION_GODANIMAL_CHG_OK,b)if d then d()end end function sendGodAnimalToTrayGold(a,b,c)if(a:isGodAnimalCanToTrayGold(
b,true)==false)then return end g.network:sendMsg("forge.toNirvanaGoldGodAnimal",function(d,e)a:onToTrayGold(d,e,b,c)end,{
b.id})return true end function onToTrayGold(a,b,c,d,e)if(b=="ok")then local f=d["dbItem"]["trayGold_cost_coin"]g.mainData.userdata:delCopper(
f)d:trayGoldLevelUp()if d["protectionPos"]then g.mainData.heroFormationData:setAttrProtectionCalculateFlag()end if(d:isTrayGoldMax())
then sendNotification(g.noteConst.FORMATION_GODANIMAL_CHG_OK,d)end if(e)then e()end end end function
getFormationTrayGoldGiftNum(a,b)local c=g.mainData.heroFormationData.godAnimalData local d=0 for e,f in pairs(c)do if f.trayGoldGifts
and f.trayGoldGifts[b]and f.trayGoldGifts[b]>0 then d=d+1 end end return d end end)_R(
"game/modules/godAnimal/GodAnimalSkillPreviewItem",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152,
"createInstance",239,"initLayout",7075)function setData(a,b,c)a.record=g.databaseManager.skillReader:getRowById(b[2])a.skillImg:loadTexture(
string.format("%s%s.png",g.resPathConst.Icon,a.record["icon"]))a.skillBgImg:loadTexture(string.format(
"gameImage/frame/frame_%s.png",5))a.nameLab:setText(a.record.name)local d=a:getSkillDes(a.record)a.desLab:setText(d)a.unlockLab:setText(
string.format(lang("translate_1149"),b[1]))a.height=math.ceil(g.stringUtil.getShowStrLen(d)/(a.desLab:getSize().width/10))
*20 if g.config.currentOS~=g.config.TargetIOS then a.height=a.height*1.2 end a.height=a.height+30 if a.height<100 then a.height
=100 end a.panel:setSize(CCSize(a.panel:getSize().width,a.height))a:setSize(a.panel:getSize())local e=a.height-a.defaultHeight
a.unlockLab:setPositionY(a.unlockLab:getPositionY()+e)a.skillImg:setPositionY(a.skillImg:getPositionY()+e)a.skillBgImg:setPositionY(
a.skillBgImg:getPositionY()+e)a.nameLab:setPositionY(a.nameLab:getPositionY()+e)a.desLab:setPositionY(a.desLab:getPositionY()
+e)a:setSize(a.panel:getSize())end _B(_M,"clearData",222,"dispose",224,"getSkillDes",6081,"getSkillValue",4585)end)_R(
"game/modules/godAnimal/GodAnimalSkillPreviewPanel",function(...)module(...,_SU"BasePanel",_PS)GodAnimalSkillPreviewItem
=_RM"godAnimal.GodAnimalSkillPreviewItem"_B(_M,"ctor",2787,"initPanel",3805)function initComp(a)local b={}local c for d,
e in ipairs(a.data.angry_atk)do if c~=e then table.insert(b,{d-1,e})c=e end end local f=a.panel:getUIByName(
"ListView_preview")f:setDirection(1)f:setTouchEnabled(true)f:setBounceEnabled(true)for g,h in ipairs(b)do item=
GodAnimalSkillPreviewItem:new()item:setData(h)f:pushBackCustomItem(item)end end function getName(a)return g.panelNameConst.godAnimalSkillPreviewPanel
end _B(_M,"clear",221)end)_R("game/modules/godAnimal/GodAnimalSkillRatePanel",function(...)module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",2049)function initPanel(a)a:setOutSideClose(true)a.panel=g.baseJsonUI:new("UI_mythicalAnimal_skillTips")a:addWidget(
a.panel)end function getName(a)return g.panelNameConst.godAnimalSkillRatePanel end end)_R(
"game/modules/godAnimal/GodAnimalView",function(...)module(...,seeall("lib.Class"),_PS)FormationProxy=_RM
"formation.FormationProxy"PageNavigator=_RU"PageNavigatorUI"HeroBuddyCell=_RM"heroBuddy.component.HeroBuddyCell"
GodAnimalArmatureView=_RM"godAnimal.component.GodAnimalArmatureView"GodAnimalAdvanceStarView=_RM
"godAnimal.component.GodAnimalAdvanceStarView"GodAnimalItemIcon=_RS"itemIcon.GodAnimalItemIcon"UIEffectUtil=_RU
"UIEffectUtil"INDEXES={1,2,3,4}_B(_M,"ctor",4041,"loadEffect",2,"removeEffect",2)function regNote(a)regNotification(g.noteConst.FORMATION_GODANIMAL_CHG_OK,
a.update,a)end function removeNote(a)removeNotification(g.noteConst.FORMATION_GODANIMAL_CHG_OK,a)end function initLayout(
a)a.ui=g.baseJsonUI:new("UI_heroFormation_godAnimalBase")a.nameLab=a.ui:getUIByName("Label_name")a.pinjiLab=a.ui:getUIByName(
"Label_pinji")a.changeBtn=a.ui:getUIByName("Button_change")a.takeOffBtn=a.ui:getUIByName("Button_takeOff")a.protecionBtn
=a.ui:getUIByName("Button_protection")a.skillBg1=a.ui:getUIByName("Image_skillBg1")a.skillBg2=a.ui:getUIByName(
"Image_skillBg2")a.skill1=a.ui:getUIByName("Image_skill1")a.skill2=a.ui:getUIByName("Image_skill2")a.lhPnl=a.ui:getUIByName(
"Panel_lh")a.levelLab=a.ui:getUIByName("Label_level")a.skillRate=a.ui:getUIByName("Label_skillRate")a.starPnl=a.ui:getUIByName(
"Panel_star")a.godAnimalPnl=a.ui:getUIByName("Panel_godAnimalTouch")a.godAnimalCarrer=a.ui:getUIByName("Panel_career")a.existPnl
=a.ui:getUIByName("Panel_exist")a.emptyPnl=a.ui:getUIByName("Panel_empty")a.changeRedP=a.ui:getUIByName(
"Image_change_redpoint")a.emptyImg=a.ui:getUIByName("Image_empty")a.starComp=GodAnimalAdvanceStarView:new()a.starComp:regUI(
a.starPnl,0)local b,c,d={},{},{}for e=1,4 do b[e]=a.ui:getUIByName("Label_attr_"..e)c[e]=a.ui:getUIByName(
"Label_addAttr_left_"..e)d[e]=a.ui:getUIByName("Label_addAttr_right_"..e)end a.baseAttr=b a.baseAdd=c a.rateAdd=d a.iconCarrer
=ImageView:create()a.godAnimalCarrer:addChild(a.iconCarrer)a.GodAnimalArmatureView=GodAnimalArmatureView:new()a.lhPnl:addChild(
a.GodAnimalArmatureView)a.ui:addEvent(a:createEventTable())a.ui:addTouchBeginSoundMap(a:createTabSound())for f=1,#
INDEXES do a["image_add"..f]=a.ui:getUIByName("Image_add"..f)a["image_chose"..f]=a.ui:getUIByName("Image_chose"..f)a[
"image_head"..f]=a.ui:getUIByName("Image_head"..f)UIEffectUtil:playFadeOutAndFadeIn(a["image_add"..f],1.5,1.5)if a[
"icon_head"..f]then a._icon:removeFromParentAndCleanup(true)a._icon=nil end a["icon_head"..f]=GodAnimalItemIcon:new()a[
"image_head"..f]:addChild(a["icon_head"..f],1)end end function updateIcon(a)for b=1,#INDEXES do local c=g.mainData.heroFormationData:getGodAnimalData()[
b]if c then a["icon_head"..b]:setItemInfo(c,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)a["icon_head"..b]:setVisible(true)
a["image_add"..b]:setVisible(false)else a["icon_head"..b]:setVisible(false)a["image_add"..b]:setVisible(true)end end end
function update(a)local b=a:getItemData()a.item=b for c=1,#INDEXES do a["image_chose"..c]:setVisible(c==a.index)end a.changeRedP:setVisible(
false)if b then a.existPnl:setVisible(true)a.emptyPnl:setVisible(false)a.levelLab:setText(string.format("LV.%d",b.reinforce_level))
a.starComp:setStarNum(b.star_level)if b.dbItem.position==1 then a.iconCarrer:loadTexture(g.resPathConst.GameImage..
"career/career_1.png")else a.iconCarrer:loadTexture(g.resPathConst.GameImage.."career/career_4.png")end local d=b.dbItem
a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d.quality)))if b.progress_level>0 then a.nameLab:setText(
string.format("%s +%d",d.name,b.progress_level))else a.nameLab:setText(d.name)end a.pinjiLab:setText(d.item_class)local
e=b.attrMap local f=b.progressAttrMap local h=b.attrRate local i=g.databaseManager.affixReader for j=1,4 do local k=e[j][
1]local l=b:getAttr(k)a.baseAttr[j]:setText(math.floor(l))a.baseAdd[j]:setText(string.format("%s:%d",i:getAffixNameById(
f[j][1]),f[j][2]))a.rateAdd[j]:setText(string.format("%d(%d%%)",math.floor(l*h),h*100))end if(b["dbItem"]["lh_id"])then
a.GodAnimalArmatureView:addLihui(b["dbItem"]["lh_id"])else a.GodAnimalArmatureView:addArmature(b["dbItem"]["motion_id"])
end local m=b["dbItem"].com_atk local n=b["dbItem"].angry_atk[b.star_level+1]if b.dbItem.quality>=12 then n=b.dbItem.gildGold_skill
or n elseif b.dbItem.quality>=11 then n=b.dbItem.trayGold_skill or n elseif b.dbItem.quality>=10 then n=b.dbItem.colorGold_skill
or n elseif b.dbItem.quality>=9 then n=b.dbItem.purpleGold_skill or n elseif b.dbItem.quality>=8 then n=b.dbItem.darkGold_skill
or n elseif b.dbItem.quality>=7 then n=b.dbItem.gold_skill or n end a.skill1:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,
g.databaseManager.skillReader:getRowById(m)["icon"]))a.skill2:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,g.databaseManager.skillReader:getRowById(
n)["icon"]))local o=g.databaseManager.skillReader:getRowById(n)local p=1 if(#b.dbItem["attribute_init_fightNum_times"]>0)
then p=0 local q=math.floor(g.mainData.userdata.fc/10000)for r=#b.dbItem["attribute_init_fightNum_times"],1,-1 do local
s=b.dbItem["attribute_init_fightNum_times"][r]if q>s[1]then local t=q-s[1]p=p+s[2]/10000*t q=s[1]end end end a.skillRate:setText(
string.format(lang("translate_1157"),p))g.floatTipsManager:regNode(a.skillBg1,g.floatTipsTypeConst.GODANIMAL_SKILL_TYPE,{
m,b})g.floatTipsManager:regNode(a.skillBg2,g.floatTipsTypeConst.GODANIMAL_SKILL_TYPE,{n,b})else a.existPnl:setVisible(
false)a.emptyPnl:setVisible(true)end a:updateIcon()end _B(_M,"playChooseSound",2428)function getItemData(a)return g.mainData.heroFormationData:getGodAnimalData()[
a.index or 1]end function createEventTable(a)local b={}b["Panel_godAnimalTouch"]=function()g.moduleManager.open(g.panelNameConst.godAnimalMainPanel,{
item=a.item,type=1})end b["Image_empty"]=function()if not g.mainData.heroFormationData:getGodAnimalData()[1]and a.index
~=1 then g.alertSuspend:showAlert(lang("translate_2549"))return end g.moduleManager.open(g.panelNameConst.godAnimalChoosePanel,{
index=a.index})end b["Button_skillRate"]=function()g.moduleManager.open(g.panelNameConst.godAnimalSkillRatePanel)end b[
"Button_change"]=function()g.moduleManager.open(g.panelNameConst.godAnimalChoosePanel,{index=a.index})end b[
"Button_takeOff"]=function()a.proxy:sendRemoveGodAnimal(a.item,a.index)end b["Button_protection"]=function()g.moduleManager.open(
g.panelNameConst.godAnimalProtectionPanel,{call_back=function()a:update()end})end b["Image_head1"]=function()a.index=1 a:update()
end b["Image_head2"]=function()a.index=2 a:update()end b["Image_head3"]=function()a.index=3 a:update()end b[
"Image_head4"]=function()a.index=4 a:update()end b["Button_left"]=function()a.index=INDEXES[(a.index-2)%#INDEXES+1]a:update()
end b["Button_right"]=function()a.index=INDEXES[a.index%#INDEXES+1]a:update()end return b end _B(_M,"createTabSound",
7398,"dispose",2081)end)_R("game/modules/godAnimal/colorGold/GodAnimalColorGoldAttrItemCost",function(...)module(...,_SU
"BaseUI",_PS)_B(_M,"ctor",152,"initLayout",6962)function setData(a,b)local c=a.panel:getSize()a.data=b a.rank=b.rank-1 a.arm
=b.arm local d=a.arm.dbItem["colorGold_cost_item"]local e=a.arm.dbItem["colorGold_cost_num"]local f=a.arm.dbItem[
"colorGold_cost_item2"]local h=a.arm.dbItem["colorGold_cost_num2"]for i=1,8 do local j=a.rank if i==8 then j=j+1 end a[
"_lblLevel"..i]:setText(string.format(lang("translate_2457"),j,i%8))local k=i+(i-1-(i-1)%4)/4 if e[a.rank*8+i]>0 then a[
"_lblItemName"..k]:setText(g.itemFactory:getRecord(d).name)a["_lblNum"..k]:setText("×"..e[a.rank*8+i])if i%4==0 then a[
"_lblItemName"..k+1]:setText(f<=0 and""or g.itemFactory:getRecord(f).name)a["_lblNum"..k+1]:setText("×"..h[a.rank*8+i])
end else a["_lblItemName"..k]:setText(f<=0 and""or g.itemFactory:getRecord(f).name)a["_lblNum"..k]:setText("×"..h[a.rank
*8+i])a["_lblItemName"..k+1]:setVisible(false)a["_lblNum"..k+1]:setVisible(false)end end end _B(_M,"createInstance",239)
end)_R("game/modules/godAnimal/colorGold/GodAnimalColorGoldAttrPanel",function(...)module(...,_SU"BasePanel",_PS)
ArmPurpleGoldAttrItemGift=_RM"armPurpleGold.component.ArmPurpleGoldAttrItemGift"GodAnimalGoldColorAttrItemAttr=_RM
"godAnimal.colorGold.GodAnimalGoldColorAttrItemAttr"GodAnimalColorGoldAttrItemCost=_RM
"godAnimal.colorGold.GodAnimalColorGoldAttrItemCost"GodArmPurpleGoldAttrItemAttr=_RM
"godArm.component.attr.GodArmPurpleGoldAttrItemAttr"ArmColorGoldAttrItemCost=_RM
"armColorGold.component.ArmColorGoldAttrItemCost"AwakeColorGoldAttrItemCost=_RM
"armColorGold.component.AwakeColorGoldAttrItemCost"TreasureColorGoldAttrItemCost=_RM
"armColorGold.component.TreasureColorGoldAttrItemCost"GodArmColorGoldAttrItemCost=_RM
"godArm.component.attr.GodArmColorGoldAttrItemCost"ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"ArmConst=
_RC"ArmConst"TabButtonList=_RU"TabButtonList"_B(_M,"ctor",4225,"initLayout",6777)function _onAttr(a)a.listView:removeAllItems()
local b=GodAnimalGoldColorAttrItemAttr:new()b:setData(a.args)a.listView:pushBackCustomItem(b)end function _onCost(a)a.listView:removeAllItems()
local b=GodAnimalColorGoldAttrItemCost:new()b:setData(a.args)a.listView:pushBackCustomItem(b)end _B(_M,"_initButtons",
7508)function getName(a)return g.panelNameConst.godAnimalColorGoldAttrPanel end end)_R(
"game/modules/godAnimal/colorGold/GodAnimalColorGoldChangeRoutePanel",function(...)module(...,_SU"BasePanel",_PS)NAME={
lang("ui_1016"),lang("ui_791"),lang("translate_3123")}_B(_M,"ctor",5479,"initLayout",6489,"createEventTable",4189,
"onConfirm",1776,"createTabSound",3341)function getName(a)return g.panelNameConst.godAnimalColorGoldChangeRoutePanel end
_B(_M,"dispose",224,"initDes",7262)end)_R("game/modules/godAnimal/colorGold/GodAnimalColorGoldGiftDetailPanel",function(
...)module(...,_SU"BasePanel",_PS)GodAnimalProxy=_RM"godAnimal.GodAnimalProxy"FormationTipUtil=_RM
"heroFormation.FormationTipUtil"_B(_M,"dispose",224,"ctor",6038)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_godAnimal_colorgold_gift_skill")a:addWidget(a.panel)a.labelName=a.panel:getUIByName("Label_skillname")a.labelTips=a.panel:getUIByName(
"Label_tips")a.labelLevel=a.panel:getUIByName("Label_skill")a.listView=a.panel:getUIByName("ListView_des")a.imageIcon=a.panel:getUIByName(
"Image_skillicon")a.labelCost=a.panel:getUIByName("Label_cost")a.labelLimit=a.panel:getUIByName("Label_active_limit")a.labelLimitNum
=a.panel:getUIByName("Label_limitnum")g.util.addLabelStroke(a.labelName,ccc3(0x9e,0x29,0x1b))g.util.addLabelStroke(a.labelTips,
ccc3(0x9e,0x29,0x1b))g.util.addLabelStroke(a.labelLevel,ccc3(0x9e,0x29,0x1b))g.util.addLabelStroke(a.labelCost,ccc3(0x9e,
0x29,0x1b))g.util.addLabelStroke(a.labelLimit,ccc3(0x9e,0x29,0x1b))a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(
a:createTabSound())a:updateUI(true)end function createEventTable(a)local b={}b["Button_upgrade"]=function()if a.ispreview
then g.alertSuspend:showAlert(lang("translate_3125"))return end local b,c=a.proxy:isGodAnimalCanAddGift(a.arm,a.gift)if
b then a.proxy:godAnimalAddGift(a.arm,a.gift,function()FormationTipUtil:showFcTip()a:updateUI()if a.cb then a.cb()end
end)else g.alertSuspend:showAlert(c)end end return b end _B(_M,"createTabSound",1979)function updateUI(a,b)local c=g.databaseManager.godAnimalColorGoldGiftReader:getRowById(
a.gift)a.imageIcon:loadTexture(string.format("%sgodAnimalColorGold/%s.png",g.resPathConst.Icon,c.icon))local d=a.arm.colorGoldGifts[
a.gift]or 0 a.labelLevel:setText(d.."/"..c.level)a.labelName:setText(c.name)local e,f=a.proxy:isGodAnimalCanAddGift(a.arm,
a.gift)a.labelTips:setText(f~=lang("translate_3126")and f or"")a.labelCost:setText((e or f==lang("translate_3126"))and
lang("translate_3127")..c.cost[d+1]or"")a:updateGift(b)a:updateLimit()end function updateGift(a,b)local c=g.databaseManager.godAnimalColorGoldGiftReader:getRowById(
a.gift)local d=a.arm.colorGoldGifts[a.gift]or 0 local e=c["giftid"..a.arm.origin_quality]if not a.giftItem then a.giftItem
={}for f,h in ipairs(e)do local i=g.baseJsonUI:new("UI_godAnimal_colorgold_gift_skill_cell")table.insert(a.giftItem,i)a.listView:pushBackCustomItem(
i)end end local j=#e for k,l in ipairs(e)do local m=a.giftItem[k]:getUIByName("Label_des")local n=g.databaseManager.herogiftReader:getRowById(
l)m:setText(n.des..(j>1 and lang("translate_3128")..lang("number_"..k)..")"or""))if k==d then m:setColor(ccc3(0x42,0xcd,
0x46))else m:setColor(ccc3(0x64,0x3d,0x27))end end local o=0 if d==2 then o=55 elseif d>2 then o=100 end if b then g.uiEffectUtil:delayDoCallback(
a.listView,0,function()a.listView:jumpToPercentVertical(o)end)else a.listView:jumpToPercentVertical(o)end end function
updateLimit(a)local b=g.databaseManager.godAnimalColorGoldGiftReader:getRowById(a.gift)local c=b.max_time if not c then
a.labelLimit:setVisible(false)a.labelLimitNum:setVisible(false)return end local d=a.proxy:getFormationColorGoldGiftNum(a.gift)
a.labelLimitNum:setText(d.."/"..c)if d>c then a.labelLimitNum:setColor(ccc3(0xdc,0x37,0x37))else a.labelLimitNum:setColor(
ccc3(0x2f,0xf1,0x35))end end function updateLimit1(a)local b=g.databaseManager.godAnimalColorGoldGiftReader:getRowById(a.gift)
local c=b.general_max_limit if not c then a.labelLimit1:setVisible(false)a.labelLimit1Num:setVisible(false)return end
local d=a.proxy:getPositionColorGoldGiftNum(a.arm,a.gift)a.labelLimit1Num:setText(d.."/"..c)if d>c then a.labelLimit1Num:setColor(
ccc3(0xdc,0x37,0x37))else a.labelLimit1Num:setColor(ccc3(0x2f,0xf1,0x35))end end function getName(a)return g.panelNameConst.godAnimalColorGoldGiftDetailPanel
end end)_R("game/modules/godAnimal/colorGold/GodAnimalColorGoldGiftPanel",function(...)module(...,_SU"BasePanel",_PS)
GodAnimalProxy=_RM"godAnimal.GodAnimalProxy"FormationTipUtil=_RM"heroFormation.FormationTipUtil"_B(_M,"dispose",224)
function ctor(a,b,c)super.ctor(a,b,c)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=
true end return end a.arm=c[1]a.preview=c[2]a.proxy=GodAnimalProxy:ins()a.indexTab=a.arm.dbItem.colorgift[a.preview or a.arm.colorGoldRoute]
a:initLayout()end function initLayout(a)a.panel=g.baseJsonUI:new("UI_godAnimal_colorgold_gift")a:addWidget(a.panel)a.listView
=a.panel:getUIByName("ListView_85")a.labelPoint=a.panel:getUIByName("Label_giftpoint")a.panel:getUIByName("Panel_top"):setTouchEnabled(
false)a.panelGift=g.baseJsonUI:new("UI_godAnimal_colorgold_gift_cell")a.listView:pushBackCustomItem(a.panelGift)g.util.addLabelStroke(
a.labelPoint,ccc3(0x9e,0x29,0x1b))for b=1,17 do a["skillIcon"..b]=a.panelGift:getUIByName("Image_skill"..b.."icon")a[
"skillIcon"..b]:setTouchEnabled(true)a["lbSkillLv"..b]=a.panelGift:getUIByName("Label_skill"..b)g.util.addLabelStroke(a[
"lbSkillLv"..b])end a.panel:addEvent(a:createEventTable1())a.panel:addTouchBeginSoundMap(a:createTabSound1())a.panelGift:addEvent(
a:createEventTable2())a.panelGift:addTouchBeginSoundMap(a:createTabSound2())a:updateUI()end function createEventTable1(a)
local b={}b["Button_back"]=function()a:close()end b["Button_reset"]=function()a:resetGift()end b["Button_more"]=function()
g.moduleManager.open(g.panelNameConst.introductionPanel,107)end return b end _B(_M,"createTabSound1",4368,
"createEventTable2",4112,"createTabSound2",3611)function resetGift(a)if a.preview then return end g.moduleManager.open(g.panelNameConst.godAnimalColorGoldChangeRoutePanel,{
a.arm,nil,function()a.proxy:godAnimalResetGift(a.arm,function()AudioEngine.playEffectByID(428)g.alertSuspend:showAlert(
lang("dota_reset_ok"))FormationTipUtil:showFcTip()a:close()end)end})end function onIcon(a,b)g.moduleManager.open(g.panelNameConst.godAnimalColorGoldGiftDetailPanel,{
a.arm,a.indexTab[b],a.preview,function()a:updateUI()end})end function updateUI(a)a.labelPoint:setText(lang(
"translate_3129")..(a.arm._colorGoldGiftPoint-a.arm._colorGoldGiftPointUsed))for b=1,17 do local c=g.databaseManager.godAnimalColorGoldGiftReader:getRowById(
a.indexTab[b])a["skillIcon"..b]:loadTexture(string.format("%sgodAnimalColorGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.colorGoldGifts[a.indexTab[b]]or 0 a["lbSkillLv"..b]:setText(d.."/"..c.level)g.util:shader(a["skillIcon"..b],(
d>0 or a.proxy:isGodAnimalCanAddGift(a.arm,a.indexTab[b]))and 0 or 1,true)end end function getName(a)return g.panelNameConst.godAnimalColorGoldGiftPanel
end end)_R("game/modules/godAnimal/colorGold/GodAnimalColorGoldItemSkill",function(...)module(...,_SU"BaseUI",_PS)
GodAnimalColorGoldItemSkillItem=_RM"godAnimal.colorGold.GodAnimalColorGoldItemSkillItem"_B(_M,"ctor",152)function
initLayout(a)a.panel=g.baseJsonUI:new("UI_godAnimal_colorgold_skill")a:addChild(a.panel)a:setSize(a.panel:getSize())a.titlePanel
=a.panel:getUIByName("Panel_4")a._container=a.panel:getUIByName("Panel_container")end _B(_M,"createInstance",239,
"setData",1265)function addSkillItem(a,b,c)a._container:removeAllChildrenWithCleanup(true)local d=#b local e=0 for f=d,1,
-1 do local g=b[f]local h=GodAnimalColorGoldItemSkillItem:new()local i=0 if(c)then i=c[f]end h:setSkillId(g,i)h:setPosition(
ccp(0,e+100))local j=0 local k=h.label_des:getSize().height-100 if k>0 then j=math.ceil(k/30)end e=e+h.label_des:getSize().height
<=100 and 240 or(240+j*30)a._container:addChild(h)end a.titlePanel:setPositionY(e)local l=10 a:setSize(CCSize(a.panel:getSize().width,
e+a.titlePanel:getSize().height+l))end _B(_M,"update",2)end)_R(
"game/modules/godAnimal/colorGold/GodAnimalColorGoldItemSkillItem",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",
152,"initLayout",7613)function setSkillId(a,b,c)a.record=g.databaseManager.skillReader:getRowById(b)local d=ImageView:create()
d:ignoreContentAdaptWithSize(false)d:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a.record["icon"]))d:setSize(
CCSize(80,80))a.image_skill:addChild(d)a.image_skill:loadTexture(string.format("gameImage/frame/frame_%s.png",5))d:setAnchorPoint(
ccp(0.5,0.5))local e=nil if(c>0)then e=ccc3(0x2f,0xf1,0x35)else e=ccc3(0xff,0xf8,0xd0)end a.label_name:setColor(e)a.label_des:setColor(
e)a.label_name2:setColor(e)for f=1,4 do a["label_attr"..f]:setColor(e)end a.label_name:setText(a.record.name)local h=a.record.desc
for i,j in ipairs(a.record["des_replace"])do local k=result and result[i]or 0 local l=a:getSkillValue(j,h,k)local m=
"%[data"..i.."%]"h=string.gsub(h,m,l)end a.label_des:setText(h)a.panel_attr:setVisible(false)a.height=math.ceil(g.stringUtil.getShowStrLen(
h)/(a.label_des:getSize().width/9))*20 if g.config.currentOS~=g.config.TargetIOS then a.height=a.height*1.2 end if a.height
<100 then a.height=100 end a.panel:setSize(CCSize(a.panel:getSize().width,a.height+30))a:setSize(a.panel:getSize())local
n=a.height+30-a.defaultHeight a.image_skill:setPositionY(a.image_skill:getPositionY()+n)a.label_name:setPositionY(a.label_name:getPositionY()
+n)a.label_des:setPositionY(a.label_des:getPositionY()+n/2)a.label_des:setSize(CCSize(a.label_des:getSize().width,a.height))
a.label_des:setFontSize(18)end _B(_M,"getSkillValue",5346,"createInstance",239)end)_R(
"game/modules/godAnimal/colorGold/GodAnimalColorGoldNewArmCell",function(...)module(...,_SU"BaseUI",_PS)
BaseItemWithNameIcon=_RS"itemIcon.BaseItemWithNameIcon"HalidomConst=_RC"HalidomConst"GodAnimalProxy=_RM
"godAnimal.GodAnimalProxy"_B(_M,"createInstance",199,"ctor",3538,"_initLayout",7991)function setData(a,b,c,d)a.item=b a.gift_id
=d local e=g.databaseManager.godAnimalColorGoldGiftReader:getRowById(d)a.img_gem:loadTexture(string.format(
"%sgodAnimalColorGold/%s.png",g.resPathConst.Icon,e.icon))a.lbName:setText(e.name)a:addAttr()end _B(_M,"addAttr",3208,
"createAttribute",6807)function createLabel(a)local b={}local c=a.item.colorGoldGifts[a.gift_id]or 0 local d=g.databaseManager.godAnimalColorGoldGiftReader:getRowById(
a.gift_id)if c<=0 and a.proxy:isGodAnimalCanAddGift(a.item,a.gift_id)==false then local e=d.groupid local f=d.limit
local h={[1]=lang("ui_1016"),[2]=lang("ui_791"),[3]=lang("translate_3123"),}local i=h[e]local j={}j.text=string.format(
lang("translate_3536"),f,i)j.color=ccc3(0xff,0xc8,0x5c)table.insert(b,j)end local k={}k.text=g.databaseManager.herogiftReader:getRowById(
d["giftid"..a.item.origin_quality][1]).des k.color=ccc3(0xff,0xff8,0xd0)table.insert(b,k)local l={["type"]=1,["fontSize"]
=22}local m=g.richTextUtil:createRichTextFromTable(b,CCSize(300,100),l)m:setAnchorPoint(ccp(0,0))return m end _B(_M,
"dispose",224)end)_R("game/modules/godAnimal/colorGold/GodAnimalColorGoldNewArmPanel",function(...)module(...,_SU
"BasePanel",_PS)ArmPurpleGoldAttrItemGift=_RM"armPurpleGold.component.ArmPurpleGoldAttrItemGift"ArmDarkGoldAttrItemGift=
_RM"armDarkGold.component.ArmDarkGoldAttrItemGift"ArmGoldAttrItemGift=_RM"armGold.component.ArmGoldAttrItemGift"
ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"GodArmInfoItemUnion=_RM
"godArm.component.attr.GodArmInfoItemUnion"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"ArmConst=_RC"ArmConst"
ArmFragmentDetailCell=_RU"itemsTipsUI.armFragment.components.ArmFragmentDetailCell"ArmDetailSuitCell=_RU
"itemsTipsUI.arm.components.ArmDetailSuitCell"ArmDetailInfoCell=_RU"itemsTipsUI.arm.components.ArmDetailInfoCell"
ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"ArmStarMasterCell=_RU
"itemsTipsUI.arm.components.ArmStarMasterCell"ArmStarGiftCell=_RU"itemsTipsUI.arm.components.ArmStarGiftCell"
TreasureGiftPanel=_RU"itemsTipsUI.arm.components.TreasureGiftPanel"GodAnimalColorGoldItemSkill=_RM
"godAnimal.colorGold.GodAnimalColorGoldItemSkill"TemplateItem=_RS"item.TemplateItem"ArmPurpleGoldSuitTipsSkillItem=_RM
"armPurpleGold.component.ArmPurpleGoldSuitTipsSkillItem"ArmPurpleGoldSuitTipsAttrItem=_RM
"armPurpleGold.component.ArmPurpleGoldSuitTipsAttrItem"ArmColorGoldSuitTipsSkillItem=_RM
"armColorGold.component.ArmColorGoldSuitTipsSkillItem"ArmColorGoldSuitTipsAttrItem=_RM
"armColorGold.component.ArmColorGoldSuitTipsAttrItem"GodAnimalColorGoldNewArmCell=_RM
"godAnimal.colorGold.GodAnimalColorGoldNewArmCell"BrochureColorGoldNewArmTitle=_RM
"brochure.colorGold.BrochureColorGoldNewArmTitle"GodAnimalColorGoldSkillTitle=_RM
"godAnimal.colorGold.GodAnimalColorGoldSkillTitle"_B(_M,"dispose",3912,"ctor",3758)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_godAnimal_colorgold_preview")a.panel:getUIByName("Panel_2"):setTouchEnabled(false)a.panel:getUIByName("Image_bg2"):setTouchEnabled(
true)a:addWidget(a.panel)a._lb_name=a.panel:getUIByName("Label_heroname")a.listView=a.panel:getUIByName(
"ListView_newhero_des")a._panel_arm=a.panel:getUIByName("Panel_hero")local b=lang("ui_3858")local c=a.panel:getUIByName(
"Label_title")c:setText(b)local d=""local e=0 local f=nil if a.arm:isColorGoldMax()then d=a.arm["dbItem"]["name"]f=a.arm[
"dbItem"]["id"]e=a.arm["dbItem"].item_class else local h=a.arm["dbItem"]["after_colorGold"]local i=g.itemFactory:getRecord(
h)d=i["name"]f=i["id"]e=i.item_class end a._lb_name:setText(d)local j=ccc3(g.qualityColourConst.getColourByQualityId(10))
a._lb_name:setColor(j)a:addArmIcon(f)local k={[1]=16,[2]=23,[3]=30,}local l=GodAnimalColorGoldSkillTitle:new()a.listView:pushBackCustomItem(
l)for m,n in ipairs(k)do local o=GodAnimalColorGoldNewArmCell:new()o:setData(a.arm,m,n)a.listView:pushBackCustomItem(o)
end local p=a.arm.dbItem.colorGold_skill if p then local q=GodAnimalColorGoldItemSkill:new()q:setData({p})a.listView:pushBackCustomItem(
q)end end _B(_M,"addArmIcon",6581,"addPurpleGoldSuit",8332,"initArmAttr",8402,"getSuitAttr",7221)function getName(a)
return g.panelNameConst.godAnimalColorGoldNewArmPanel end end)_R(
"game/modules/godAnimal/colorGold/GodAnimalColorGoldPanel",function(...)module(...,_SU"BasePanel",_PS)ResourcesUI=_RM
"uiModule.ResourcesFreeCombineUI"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"GodAnimalColorGoldUtil=_RM
"godAnimal.colorGold.GodAnimalColorGoldUtil"HeroProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"
GodAnimalProxy=_RM"godAnimal.GodAnimalProxy"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"FormationTipUtil=_RM
"heroFormation.FormationTipUtil"UIEffectUtil=_RU"UIEffectUtil"POSITION8={ccp(63.88,65.67),ccp(65.24,69.60),ccp(71.68,
70.04),ccp(73.91,68.74),ccp(74.64,62.07),ccp(70.63,61.19),ccp(67.52,60.87),ccp(64.93,61.31),}POSITION_BURST8={ccp(47,55),
ccp(65,109),ccp(41,91),ccp(34,73),ccp(85,48),ccp(108,64),ccp(99,92),ccp(74,66)}function getJsonName(a)return
"UI_godAnimal_colorgold_main"end _B(_M,"dispose",6964,"regNote",3453,"removeNote",2376,"loadRes",5542,"removeRes",5544,
"removeLihuiSprite",4490,"ctor",6673)function initLayout(a)a._panel=g.baseJsonUI:new(a:getJsonName())a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:createTabSound())a.panel_arm=a._panel:getUIByName(
"Panel_wujianglihui")a._lb_heroname=a._panel:getUIByName("Label_heroname")a._btn_complete=a._panel:getUIByName(
"Button_achievement_finish")a._btn_complete:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a._btn_complete:setVisible(
false)a._btn_type=a._panel:getUIByName("Button_yulan")a._btn_type:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.label_num1
=a._panel:getUIByName("Label_num1")a.label_num2=a._panel:getUIByName("Label_num2")a.panel_item1=a._panel:getUIByName(
"Panel_item1")a.panel_item2=a._panel:getUIByName("Panel_item2")a.panel_item4=a._panel:getUIByName("Panel_item4")a.image_itemBg
=a._panel:getUIByName("Image_item_bg")a.label_level_before=a._panel:getUIByName("Label_level_before")a.label_level_after
=a._panel:getUIByName("Label_level_after")a.label_gold_condition=a._panel:getUIByName("Label_tipe")a.panel_attr_after=a._panel:getUIByName(
"Panel_attr_after")a.panel_attr_before=a._panel:getUIByName("Panel_attr_befor")a.label_attr_all=a._panel:getUIByName(
"Label_attrs_all")a.img_bottleEnd=a._panel:getUIByName("Image_bottleend")a.label_bottle=a._panel:getUIByName("Label_exp")
a.label_bottle:setVisible(false)a.label_num3=a._panel:getUIByName("Label_num3")a._lb_copper=a._panel:getUIByName(
"Label_num4")a._img_copper=a._panel:getUIByName("Image_coin")a.panel_bottle=a._panel:getUIByName("Button_level")a.button_back
=a._panel:getUIByName("Button_back")a._lb_class=a._panel:getUIByName("Label_pinji")a._lb_gift=a._panel:getUIByName(
"Label_attr_name_gift")a._lb_giftNum=a._panel:getUIByName("Label_attr_gift")a.panelThree=a._panel:getUIByName(
"Panel_three")a.giftRedPoint=a._panel:getUIByName("Image_redpoint")a.labelUp=a._panel:getUIByName("Label_up")g.util.addLabelStroke(
a.labelUp,ccc3(0x9e,0x29,0x1b))g.util.addLabelStroke(a.label_level_before)g.util.addLabelStroke(a.label_level_after)g.util.addLabelStroke(
a._lb_gift)g.util.addLabelStroke(a._lb_giftNum)g.util.addLabelStroke(a.label_attr_all)for b=1,5 do a["label_attr_name"..
b]=a._panel:getUIByName("Label_attr_name"..b)a["label_attr_before"..b]=a._panel:getUIByName("Label_attr_before"..b)a[
"label_attr_after"..b]=a._panel:getUIByName("Label_attr_after"..b)g.util.addLabelStroke(a["label_attr_name"..b])g.util.addLabelStroke(
a["label_attr_before"..b])g.util.addLabelStroke(a["label_attr_after"..b])end for c=1,3 do a["panel_rank"..c]=a._panel:getUIByName(
"Panel_effect"..c)a["image_rankBg2"..c]=a._panel:getUIByName("Image_heartbg2_stone"..c)a["image_rankIcon2"..c]=a._panel:getUIByName(
"Image_"..c.."l")a["image_rankBg3"..c]=a._panel:getUIByName("Image_heartbg3_stone"..c)a["image_rankIcon3"..c]=a._panel:getUIByName(
"Image_"..c.."g")UIEffectUtil:playFloat(a.panelThree,ccp(0,-5),ccp(0,5),2)end for d=1,a.arm["colorGold_rank"]do local e=
a["panel_rank"..d]UIEffectUtil:playArmature("hero_colorgold_effect",nil,ccp(75,76),1,e,0,nil,nil,1.1)end end function
hideUI(a)a.select_level=a.arm["colorGold_level"]+1 a:initSlot()a:updateMaterials()a:updateValue()end _B(_M,"reOpen",827,
"showFinished",1030,"initSlot",4161,"addArmBg",5300)function updateLihuiSprite(a,b)if b then sendNotification(g.noteConst.BROCHURE_PROGRESS_OK,
a.arm)end if(b or a.arm:isColorGoldMax())then if a.armBg then a.armBg:dispose()a.armBg:removeFromParentAndCleanup(true)a.armBg
=nil end a.armBg=nil a:addArmBg()end end function updateMaterials(a)if(a.arm:isColorGoldMax())then a.panel_item1:setVisible(
false)a.label_num1:setVisible(false)a.panel_item2:setVisible(false)a.label_num2:setVisible(false)a._lb_copper:setVisible(
false)a._img_copper:setVisible(false)return end local b=g.mainData.userdata.currentConfig["godAnimal_colorGold_number"]
local c=a.arm.colorGold_rank*b[2]+a.select_level a.is_less=false if c then local d=a.arm.dbItem local e=d[
"colorGold_cost_item"]local f=e local h=d.colorGold_cost_num[c]if f and h>0 then local i=ccc3(0xff,0xff,0xff)local j,k=f,
h a["slot_item1"]:addContent(j)local l=g.mainData.bagData:getNumByTempId(j)if(l<k)then i=ccc3(0xdc,0x37,0x37)a.is_less=
true end a.label_num1:setText(string.format("%s/%s",l,k))a["panel_item1"]:setVisible(true)a.label_num1:setVisible(true)a.label_num1:setColor(
i)else a["slot_item1"]:removeContent()a.panel_item1:setVisible(false)a.label_num1:setVisible(false)end local m=d[
"colorGold_cost_item2"]local n=d["colorGold_cost_num2"][c]if m and n>0 then local o=ccc3(0xff,0xff,0xff)local p,q=m,n a[
"slot_item2"]:addContent(p)local r=g.mainData.bagData:getNumByTempId(p)if g.itemFactory:getItemTypeByTid(p)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL
then r=a._proxy:getGodAnimalItemMaterialNum(p,a.arm)end if(r<q)then o=ccc3(0xdc,0x37,0x37)a.is_less=true end a.label_num2:setText(
string.format("%s/%s",r,q))a["panel_item2"]:setVisible(true)a.label_num2:setVisible(true)a.label_num2:setColor(o)else a[
"slot_item2"]:removeContent()a.panel_item2:setVisible(false)a.label_num2:setVisible(false)end local s=d[
"colorGold_cost_coin"]if s and s>0 then a._img_copper:setVisible(true)a._lb_copper:setVisible(true)a._lb_copper:setText(
s)else a._img_copper:setVisible(false)a._lb_copper:setVisible(false)end else a.panel_item1:setVisible(false)a.label_num1:setVisible(
false)a.panel_item2:setVisible(false)a.label_num2:setVisible(false)a._img_copper:setVisible(false)a._lb_copper:setVisible(
false)end if a.select_level==a.arm.colorGold_level+1 then if a.is_less then a._btn_complete:setTitleText(lang("ui_203"))
else a._btn_complete:setTitleText(lang("translate_3164"))end end a:setCanColorGoldUp(true)end function setCanColorGoldUp(
a,b)if b then local c=g.mainData.userdata.currentConfig["godAnimal_colorGold_number"]local d=true a.panel_item1:setVisible(
d)a.image_itemBg:setVisible(d)a.label_num3:setVisible(not d)a.panel_item4:setVisible(d)else a._btn_complete:setVisible(
false)a.panel_item1:setVisible(false)a.panel_item2:setVisible(false)a.panel_item4:setVisible(false)a.image_itemBg:setVisible(
false)a.panel_bottle:setVisible(false)a.label_num3:setVisible(false)end end function updateValue(a)a._lb_heroname:setText(
a.arm["dbItem"]["name"])a._lb_class:setText(string.format("%s",a.arm["dbItem"]["item_class"]))local b=ccc3(g.qualityColourConst.getColourByQualityId(
a.arm.dbItem["quality"]))a._lb_heroname:setColor(b)if a.arm.dbItem["quality"]==9 then g.util.addLabelStroke(a._lb_heroname,
ccc3(0x66,0x2f,0x03),2)end local c,d=a.arm:getColorGoldRankAndLevel()local e,f=a.arm:getNextColorGoldRankAndLevel()a.is_level_up
=f>d if a.arm:isColorGoldMax()then a.label_level_before:setText(lang("ui_4383"))else a.label_level_before:setText(string.format(
lang("translate_3133"),c,d))end for h=1,3 do if c<h-1 then a["image_rankBg3"..h]:setOpacity(255)elseif c==h-1 then a[
"image_rankBg3"..h]:setOpacity(255*(1-d/8))else a["image_rankBg3"..h]:setOpacity(0)end end a:updateAttrValue()a:updateDes()
a.giftRedPoint:setVisible(a._proxy:isGiftRedPoint(a.arm))end function updateAttrValue(a)if a.arm:isColorGoldMax()then a:updateAttrLayer()
a.label_attr_all:setText("")a._lb_gift:setText("")a._lb_giftNum:setText("")else local b,c=a.arm:getNextColorGoldRankAndLevel()
if b>=g.mainData.userdata.currentConfig["godAnimal_colorGold_number"][1]then a.label_level_after:setText(lang("ui_4383"))
elseif a.select_level==8 then a.label_level_after:setText(string.format(lang("translate_3133"),a.arm["colorGold_rank"]+1,
0))else a.label_level_after:setText(string.format(lang("translate_3133"),b,a.select_level))end local d=g.mainData.userdata.currentConfig[
"godAnimal_colorGold_number"]local e=a.arm.colorGold_rank*d[2]+a.select_level local f=g.databaseManager.godAnimalColorGoldUpReader:getRowById(
e)a._lb_giftNum:setText("+"..f["colorGold_gift_point"])local h=f["colorGold_all_atts"]or{}if#h>0 then a.panel_attr_before:setVisible(
false)a.panel_attr_after:setVisible(false)local i=lang("translate_1773")local j=#h for k,l in pairs(h)do local m=g.databaseManager.affixReader:getName(
l[1])i=i..m..": "..l[2]if k<j then i=i.."\n"end end a.label_attr_all:setText(i)local n,o=a.arm:getColorGoldRankAndLevel()
local p,q=GodAnimalColorGoldUtil:getColorGoldAttr(a.arm,n,o)a.attrMap_before=q local r,s=a.arm:getNextColorGoldRankAndLevel()
local t=GodAnimalColorGoldUtil:getColorGoldAttr(a.arm,r,s)a.attrMap_after=t else a:updateAttrLayer()end end end function
updateAttrLayer(a)a.panel_attr_before:setVisible(true)a.label_attr_all:setText("")local b,c=a.arm:getColorGoldRankAndLevel()
local d,e=GodAnimalColorGoldUtil:getColorGoldAttr(a.arm,b,c)a.attrMap_before=e if(a.arm:isColorGoldMax())then a.label_level_after:setText(
" ")a.panel_attr_after:setVisible(false)a._panel:getUIByName("Image_jiantou1"):setVisible(false)for f=1,5 do local h=d[f]
if h then local i=h[1]local j=h[2]local k local l if i~=9999999 then k=g.databaseManager.affixReader:getName(i)l=g.databaseManager.affixReader:getShowValue(
i,j)else k=lang("translate_3134")l=j end a["label_attr_name"..f]:setText(k)a["label_attr_before"..f]:setText(l)else a[
"label_attr_name"..f]:setText("")a["label_attr_before"..f]:setText("")end end return end a.panel_attr_after:setVisible(
true)local m=GodAnimalColorGoldUtil:getColorGoldAttr(a.arm,b,a.select_level)a.attrMap_after=m for n=1,5 do local o=m[n]
local p=a._panel:getUIByName("Image_jiantou2_"..n)if o then local q=o[1]local r=o[2]local s if q==9999999 then a[
"label_attr_after"..n]:setText(r)a["label_attr_name"..n]:setText(lang("translate_3134"))local t=e[q]if t then a[
"label_attr_before"..n]:setText(t)else a["label_attr_before"..n]:setText("0")end else s=g.databaseManager.affixReader:getShowValue(
q,r)a["label_attr_after"..n]:setText(s)local u=g.databaseManager.affixReader:getName(q)a["label_attr_name"..n]:setText(u)
local v=e[q]if v then local w=g.databaseManager.affixReader:getShowValue(q,v)a["label_attr_before"..n]:setText(w)else a[
"label_attr_before"..n]:setText("0")end end p:setVisible(true)else a["label_attr_name"..n]:setText("")a[
"label_attr_before"..n]:setText("")a["label_attr_after"..n]:setText("")p:setVisible(false)end end end function updateDes(
a)if(a.arm:isColorGoldMax())then a.label_gold_condition:setText(lang("translate_3135"))a:setCanColorGoldUp(false)else if
a.arm:isPurpleGoldMax()then if a.select_level>a.arm["colorGold_level"]+1 then a:setCanColorGoldUp(false)else local b=g.mainData.userdata.currentConfig.godAnimal_colorGold_limit
if a.arm.reinforce_level<b then a:setCanColorGoldUp(false)a.label_gold_condition:setText(string.format(lang(
"translate_3568"),b))else a.label_gold_condition:setText("")a:setCanColorGoldUp(true)end end else a.label_gold_condition:setText(
lang("translate_3569"))a:setCanColorGoldUp(false)end end end _B(_M,"onBagChange",1289,"setCanOperate",3741)function
playUpLevelEffect(a,b)local c=a.arm.colorGold_level local d=nil local e=nil local f="anjinTX_dianliang1"local g=10 if c
==0 then d=a["panel_rank"..a.arm["colorGold_rank"]]e=ccp(70,70)else d=a["panel_rank"..a.arm["colorGold_rank"]+1]e=ccp(70,
70)end AudioEngine.playEffectByID(540)local h=UIEffectUtil:playArmatureOnce(f,nil,e,1,d,1,nil,nil,1.8)local i=function()
FormationTipUtil:showFcTip()a:setCanOperate(true)if b then b()end end UIEffectUtil:delayDoCallback(d,g,i)end function
playUpRankEffect(a,b)local c=a["panel_rank"..a.arm["colorGold_rank"]]local d="anjinTX_dianliang1"local e=10 AudioEngine.playEffectByID(
541)UIEffectUtil:playArmatureOnce(d,nil,ccp(70,70),1,c,0,function()local d=a["panel_rank"..a.arm["colorGold_rank"]]
AudioEngine.playEffectByID(542)UIEffectUtil:playArmatureOnce("anjinTX_dianliang2",nil,ccp(70,70),1,d,0,function()if b
then b()end end)UIEffectUtil:delayDoCallback(c,45,function()UIEffectUtil:playArmature("hero_colorgold_effect",nil,ccp(75,
76),1,d,0,nil,nil,1.1)end)end,nil,1.2)UIEffectUtil:delayDoCallback(c,e,function()end)end function showUpColorGoldOkPanel(
a)local b={}b["arm"]=a.arm b["attr_before"]=a.attrMap_before_temp b["attr_after"]=a.attrMap_after_temp b["id_before"]=a.arm[
"dbItem"]["before_colorGold"]or a.arm["dbItem"]["id"]g.moduleManager.open(g.panelNameConst.armColorGoldOkPanel,b)a:setCanOperate(
true)end function onButtonYulan(a)g.moduleManager.open(g.panelNameConst.godAnimalColorGoldNewArmPanel,a.arm)end function
onButtonColorGold(a)a.attrMap_before_temp=a.attrMap_before a.attrMap_after_temp=a.attrMap_after local b=function(b)a:updateValue()
a:updateLihuiSprite(b)a:updateMaterials()a:setCanOperate(a.isCanOperate)end local c=nil if(a.is_level_up)then c=function()
a.select_level=a.arm["colorGold_level"]+1 a:playUpLevelEffect(b)end else c=function()a.select_level=a.arm[
"colorGold_level"]+1 a:playUpRankEffect(function()a:showUpColorGoldOkPanel()b(true)end)end end if a._proxy:sendGodAnimalToColorGold(
a.arm,c)then a:setCanOperate(false)else a:setCanOperate(true)end end function onPanelItem1(a)local b=g.mainData.userdata.currentConfig[
"godAnimal_colorGold_number"]local c=a.arm.colorGold_rank*b[2]+a.select_level local d=a.arm.dbItem local e=d[
"colorGold_cost_item"]if e then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=e})end end
function onPanelItem2(a)local b=g.mainData.userdata.currentConfig["godAnimal_colorGold_number"]local c=a.arm.colorGold_rank
*b[2]+a.select_level local d=a.arm.dbItem local e=d["colorGold_cost_item2"]if e then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{
type="item",data=e})end end function onPanelAttr(a,b)local c=g.mainData.userdata.currentConfig[
"godAnimal_colorGold_number"]local d=nil if b==c[1]then d=a.arm.dbItem.colorGold_union1 end g.moduleManager.open(g.panelNameConst.godAnimalColorGoldAttrPanel,{
rank=b,arm=a.arm,colorGold_gift=gift,colorGold_union=d})end _B(_M,"createTabSound",7127)function createEventTable(a)
local b={}b["Button_back"]=function()a:close()end b["Button_level"]=function()a:onButtonColorGold()end b["Button_gift"]=
function()if a.arm.colorGoldRoute==0 then g.moduleManager.open(g.panelNameConst.godAnimalColorGoldRoutePanel,a.arm)else
g.moduleManager.open(g.panelNameConst.godAnimalColorGoldGiftPanel,{a.arm})end end b["Button_yulan"]=function()a:onButtonYulan()
end b["Panel_item1"]=function()a:onPanelItem1()end b["Panel_item2"]=function()a:onPanelItem2()end b["Panel_effect1"]=
function()a:onPanelAttr(1)end b["Panel_effect2"]=function()a:onPanelAttr(2)end b["Panel_effect3"]=function()a:onPanelAttr(
3)end return b end function getName(a)return g.panelNameConst.godAnimalColorGoldPanel end end)_R(
"game/modules/godAnimal/colorGold/GodAnimalColorGoldRoutePanel",function(...)module(...,_SU"BasePanel",_PS)
GodAnimalProxy=_RM"godAnimal.GodAnimalProxy"_B(_M,"dispose",224,"ctor",4576)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_godAnimal_colorgold_giftintro")a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(
a:createTabSound())a:updateUI()end function createEventTable(a)local b={}b["Button_atk"]=function()if a.arm.colorGoldRoute
==0 then g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{a.arm,1,function()a.proxy:godAnimalChooseColorGoldRoute(
a.arm,1,function()g.moduleManager.open(g.panelNameConst.godAnimalColorGoldGiftPanel,{a.arm})a:close()end)end})end end b[
"Button_def"]=function()if a.arm.colorGoldRoute==0 then g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{
a.arm,2,function()a.proxy:godAnimalChooseColorGoldRoute(a.arm,2,function()g.moduleManager.open(g.panelNameConst.godAnimalColorGoldGiftPanel,{
a.arm})a:close()end)end})end end b["Button_nor"]=function()if a.arm.colorGoldRoute==0 then g.moduleManager.open(g.panelNameConst.armColorGoldChangeRoutePanel,{
a.arm,3,function()a.proxy:godAnimalChooseColorGoldRoute(a.arm,3,function()g.moduleManager.open(g.panelNameConst.godAnimalColorGoldGiftPanel,{
a.arm})a:close()end)end})end end b["Button_atkview"]=function()if a.arm.colorGoldRoute==0 then g.moduleManager.open(g.panelNameConst.godAnimalColorGoldGiftPanel,{
a.arm,1})end end b["Button_defview"]=function()if a.arm.colorGoldRoute==0 then g.moduleManager.open(g.panelNameConst.godAnimalColorGoldGiftPanel,{
a.arm,2})end end b["Button_norview"]=function()if a.arm.colorGoldRoute==0 then g.moduleManager.open(g.panelNameConst.godAnimalColorGoldGiftPanel,{
a.arm,3})end end return b end _B(_M,"createTabSound",6062,"updateUI",2)function getName(a)return g.panelNameConst.godAnimalColorGoldRoutePanel
end end)_R("game/modules/godAnimal/colorGold/GodAnimalColorGoldSkillTitle",function(...)module(...,_SU"BaseUI",_PS)_B(_M,
"createInstance",199,"ctor",2331)function _initLayout(a)a.panel=g.baseJsonUI:new("UI_godAnimal_colorgold_tianfu_title")a:addChild(
a.panel)a:setSize(a.panel:getSize())end _B(_M,"setData",36,"dispose",224)end)_R(
"game/modules/godAnimal/colorGold/GodAnimalColorGoldUtil",function(...)module(...,seeall("lib.Class"),_PS)function
getColorGoldAttr(a,b,c,d)local e=b["dbItem"]local f={}local h=g.mainData.userdata.currentConfig[
"godAnimal_colorGold_number"]if c==h[1]then d=0 end local i=c*(h[2])+d local j=b.route or 0 for k=1,i do local l=k local
m=g.databaseManager.godAnimalColorGoldUpReader:getRowById(l)local n=m["colorGold_atts"]or{}for o,p in pairs(n)do a:_addValue(
p[1],p[2],f)end local q=m["attrs"..b.origin_quality]or{}for r,s in pairs(q)do a:_addValue(s[1],s[2],f)end end local t={}
for u,v in pairs(f)do f[u]=math.floor(v)local w={}w[1]=u w[2]=math.floor(v)table.insert(t,w)end local x=function(a,b)
return a[1]<=b[1]end table.sort(t,x)return t,f end _B(_M,"_addValue",2891)end)_R(
"game/modules/godAnimal/colorGold/GodAnimalGoldColorAttrItemAttr",function(...)module(...,_SU"BaseUI",_PS)
GodAnimalColorGoldUtil=_RM"godAnimal.colorGold.GodAnimalColorGoldUtil"_B(_M,"ctor",152,"initLayout",6233)function
setData(a,b)local c=a.panel:getSize()a.data=b a.panel:getUIByName("Label_layer_before"):setText(string.format(lang(
"translate_1776"),b["rank"]-1))a.panel:getUIByName("Label_layer_after"):setText(string.format(lang("translate_1776"),b[
"rank"]))local d,e=GodAnimalColorGoldUtil:getColorGoldAttr(b.arm,b["rank"]-1,0)local f=GodAnimalColorGoldUtil:getColorGoldAttr(
b.arm,b["rank"],0)for h=1,5 do local i=f[h]local j=a.panel:getUIByName("Image_jiantou"..h+2)local k=a.panel:getUIByName(
"Label_attr_name"..h)local l=a.panel:getUIByName("Label_attr_before"..h)local m=a.panel:getUIByName("Label_attr_after"..
h)if i then local n=i[1]local o=i[2]local p if n==9999999 then p=lang("translate_3134")a.panel:getUIByName(
"Image_title1"):setVisible(true)a.panel:getUIByName("Image_deco3"):setVisible(true)a.panel:getUIByName("Image_deco4"):setVisible(
true)else p=g.databaseManager.affixReader:getName(n)end k:setText(p)l:setText(e[n]or 0)m:setText(o)j:setVisible(true)
else k:setText("")l:setText("")m:setText("")j:setVisible(false)end end end _B(_M,"createInstance",239)end)_R(
"game/modules/godAnimal/component/GodAnimalAdvanceStarUIAdapter",function(...)module(...,seeall("lib.Class"),_PS)
GodAnimalProgressItemSlot=_RM"godAnimal.component.GodAnimalProgressItemSlot"GodAnimalProxy=_RM"godAnimal.GodAnimalProxy"
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"function ctor(a)a.proxy=GodAnimalProxy:ins()a:initLayout()a:regNote()
end function regNote(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)regNotification(g.noteConst.GODANIMAL_STARUP_OK,
a.onStarUp,a)end function removeNote(a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.GODANIMAL_STARUP_OK,
a)end function initLayout(a)a.panel=g.baseJsonUI:new("UI_mythicalAnimal_starUp")a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(
a:createTabSound())a.pl_star=a.panel:getUIByName("Panel_star")a.pl_starNext=a.panel:getUIByName("Panel_starNext")a.label_name1
=a.panel:getUIByName("Label_name1")a.label_num1=a.panel:getUIByName("Label_num1")a.label_name2=a.panel:getUIByName(
"Label_name2")a.label_num2=a.panel:getUIByName("Label_num2")a.label_des=a.panel:getUIByName("Label_max")a.label_cost=a.panel:getUIByName(
"Label_cost")a.image_silver=a.panel:getUIByName("Image_cost")a.image_skill=a.panel:getUIByName("Image_unlockSkill")a.label_skillName
=a.panel:getUIByName("Label_skillName")a.image_point=a.panel:getUIByName("Image_point")a.panel_cost=a.panel:getUIByName(
"Panel_cost")a.label_levelRequire=a.panel:getUIByName("Label_levelRequire")a.label_name1:setText(" ")a.label_name2:setText(
" ")a.label_num1:setText(" ")a.label_num2:setText(" ")g.util.addLabelStrokeHex(a.label_cost,"5c3320")for b=1,4 do a[
string.format("label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_att_name%s",b))a[string.format(
"label_att_old%s",b)]=a.panel:getUIByName(string.format("Label_att_old%s",b))a[string.format("label_att_new%s",b)]=a.panel:getUIByName(
string.format("Label_att_new%s",b))a[string.format("image_point%s",b)]=a.panel:getUIByName(string.format("Image_point%s",
b))end a.button_starUp=a.panel:getUIByName("Button_starUp")a.button_starUp:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)if a.button_starUp and a.button_starUp.clone then local qb=a.button_starUp:clone()local px,py=a.button_starUp:getPosition()a.button_starUp:setPosition(ccp(px-95,py))qb:setName("Button_quickStarUp")qb:setPosition(ccp(px+95,py))qb:setTitleText("Tăng nhanh")qb:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)qb:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED then a:onQuickStarUp()end end)a.button_starUp:getParent():addChild(qb,10)a.btn_quickStarUp=qb end
a:initSlot()a.star1=PetAdvanceStarView:new()a.star2=PetAdvanceStarView:new()a.star1:regUI(a.pl_star,180,nil,-12,nil,30,
30)a.star2:regUI(a.pl_starNext,180,nil,-12,nil,30,30)end function createEventTable(a)local b={}b["Button_starUp"]=
function()a:onButtonStarUp()end b["Image_frame1"]=function()a:onTouchSlot1()end b["Image_frame2"]=function()a:onTouchSlot2()
end return b end function createTabSound(a)local b={}b["Button_starUp"]=g.soundConst.SOUND_UI_NORMAL_CLICK b[
"Image_frame1"]=58 b["Image_frame2"]=58 return b end _B(_M,"setItem",1243,"update",1243)function onBagChange(a)local b=a.item.star_level
+1 if a.item:getStarMax()==a.item.star_level then a.label_num1:setVisible(false)a.label_num2:setVisible(false)a["slot_1"]._ui:setVisible(
false)a["slot_2"]._ui:setVisible(false)return end a.item_id_1,a.item_id_2=a.record["star_cost"][b][1],a.record[
"star_cost"][b][2]local c,d=a.record["star_cost_num"][b][1],a.record["star_cost_num"][b][2]a["slot_1"]:addContent(a.item_id_1)
a.label_name1:setText(" ")local e=g.mainData.bagData:getNumByTempId(a.item_id_1)a.label_num1:setText(string.format(
"%s/%s",e,c))local f=e<c a["slot_1"]:setIconOpacity(f)if(f)then a.label_num1:setColor(ccc3(0xdc,0x37,0x37))else a.label_num1:setColor(
ccc3(0xce,0xba,0xad))end if(d>0)then a["slot_2"]:addContent(a.item_id_2)a.label_name2:setText(" ")a["slot_2"]._ui:setVisible(
true)local h=a.proxy:getGodAnimalItemMaterialNum(a.item_id_2,a.item)a.label_num2:setText(string.format("%s/%s",h,d))
local i=h<d a.label_num2:setVisible(true)a["slot_2"]:setIconOpacity(i)a["slot_2"]._ui:setVisible(true)if(i)then a.label_num2:setColor(
ccc3(0xdc,0x37,0x37))else a.label_num2:setColor(ccc3(0xce,0xba,0xad))end else a["slot_2"]._ui:setVisible(false)a.label_num2:setVisible(
false)end end _B(_M,"updateValue",5144,"updateGift",2)function updateValue_max(a)local b=a.item.star_level if a.item:getStarMax()
==b then a.label_num1:setVisible(false)a.label_num2:setVisible(false)a["slot_1"]._ui:setVisible(false)a["slot_2"]._ui:setVisible(
false)end a.star1:setStarNum(a.item.star_level)a.label_des:setVisible(a.isStarMax)a:updateCopper(0)a.image_point:setVisible(
false)a.pl_starNext:setVisible(false)local c=a.item:getStarAdd(1)local d=a.item:getReinforceRate()for e=1,4 do local f=a[
string.format("label_attrName%s",e)]local h=a[string.format("label_att_old%s",e)]local i=a[string.format(
"label_att_new%s",e)]local j=a[string.format("image_point%s",e)]local k=a.item:getStarMax()>b i:setVisible(k)j:setVisible(
k)local l=d[e]local m=c[e]if l then local n=g.databaseManager.affixReader:getName(l[1])local o=l[2]+m[2]f:setText(n..
lang("translate_1150"))h:setText(l[2]or 0)i:setText(o or 0)else f:setText(" ")h:setText(" ")i:setText(" ")end end a.label_levelRequire:setText(
"")a.image_skill:setVisible(false)end function updateValue_normal(a)local b=a.item["dbItem"]a.label_des:setVisible(a.isStarMax)
a.label_cost:setVisible(not a.isStarMax)a.image_silver:setVisible(not a.isStarMax)local c=a.item.star_level+1 if c>=a.item:getStarMax()
then c=a.item:getStarMax()end a.item_id_1,a.item_id_2=a.record["star_cost"][c][1],a.record["star_cost"][c][2]local d,e=a.record[
"star_cost_num"][c][1],a.record["star_cost_num"][c][2]a["slot_1"]:addContent(a.item_id_1)a["slot_1"]._ui:setVisible(true)
a.label_num1:setVisible(true)a.label_name1:setText(" ")local f=g.mainData.bagData:getNumByTempId(a.item_id_1)a.label_num1:setText(
string.format("%s/%s",f,d))local h=f<d a["slot_1"]:setIconOpacity(h)if(h)then a.label_num1:setColor(ccc3(0xdc,0x37,0x37))
else a.label_num1:setColor(ccc3(0xce,0xba,0xad))end if(e>0)then a["slot_2"]._ui:setVisible(true)a["slot_2"]:addContent(a.item_id_2)
a.label_name2:setText(" ")local i=a.proxy:getGodAnimalItemMaterialNum(a.item_id_2,a.item)a.label_num2:setText(string.format(
"%s/%s",i,e))local j=i<e a.label_num2:setVisible(true)a["slot_2"]:setIconOpacity(j)a["slot_2"]._ui:setVisible(true)if(j)
then a.label_num2:setColor(ccc3(0xdc,0x37,0x37))else a.label_num2:setColor(ccc3(0xce,0xba,0xad))end else a["slot_2"]._ui:setVisible(
false)a.label_num2:setVisible(false)end a.star1:setStarNum(a.item.star_level)a.star2:setStarNum(c)a:updateCopper(a.record[
"star_cost_coin"][c]or 0)a.image_point:setVisible(true)a.pl_starNext:setVisible(true)local k=a.item:getStarAdd(1)local l
=a.item:getReinforceRate()for m=1,4 do local n=a[string.format("label_attrName%s",m)]local o=a[string.format(
"label_att_old%s",m)]local p=a[string.format("label_att_new%s",m)]local q=a[string.format("image_point%s",m)]p:setVisible(
true)q:setVisible(true)local r=l[m]local s=k[m]if r then local t=g.databaseManager.affixReader:getName(r[1])local u=r[2]
+s[2]n:setText(t..lang("translate_1150"))o:setText(r[2]or 0)p:setText(u or 0)else n:setText(" ")o:setText(" ")p:setText(
" ")end end if a.item.reinforce_level>=a.item["dbItem"]["star_need_level"][c]then a.label_levelRequire:setColor(ccc3(
0x2f,0xf1,0x35))a.panel_cost:setVisible(true)a.label_levelRequire:setText("")else a.label_levelRequire:setColor(ccc3(
0xff,0x1e,0x1e))a.panel_cost:setVisible(false)a.label_levelRequire:setText(string.format(lang("pet_4"),a.item["dbItem"][
"star_need_level"][c]))end local v,w=b.angry_atk[a.item.star_level+1],b.angry_atk[a.item.star_level+2]if v~=w then a.image_skill:setVisible(
true)local x=g.databaseManager.skillReader:getRowById(w)a.label_skillName:setText(x.name)else a.image_skill:setVisible(
false)end end _B(_M,"updateCopper",5567)function onButtonStarUp(a)if(a.proxy:getCanStarUp(a.item,true)==false)then
return end a.proxy:starUp(a.item,a.cost_copper)end function onQuickStarUp(a)if a._quickStarUp then return end if not a.item or a.item.star_level>=a.item:getStarMax()then return end if a.proxy:getCanStarUp(a.item,true)==false then return end a._quickStarUp=true a._quickStarUpSteps=0 a.proxy:starUp(a.item,a.cost_copper)end function onStarUp(a,b)ret=b.data a:updateValue()a.godAnimalMainPanel:updateGodAnimalAdvanceStarView()
a.godAnimalMainPanel:playFlashEffect()a.godAnimalMainPanel:updateRedPointById(3)if a._quickStarUp then a._quickStarUpSteps=(a._quickStarUpSteps or 0)+1 if not tolua.isnull(a.panel)and a.item and a.item.star_level<a.item:getStarMax()and a._quickStarUpSteps<50 and a.proxy:getCanStarUp(a.item,false)then a.proxy:starUp(a.item,a.cost_copper)return end local n=a._quickStarUpSteps or 0 a._quickStarUp=false if n>0 then g.alertSuspend:showAlert("Đã tăng sao nhanh +"..n.." bậc!")end return end g.moduleManager.open(g.panelNameConst.godAnimalStarOkPanel,{
item=a.item})end _B(_M,"onTouchSlot1",2928,"onTouchSlot2",2929)function initSlot(a)local b=GodAnimalProgressItemSlot:new()
local c=a.panel:getUIByName("Image_frame1")b:regUi(c)a["slot_1"]=b local d=GodAnimalProgressItemSlot:new()local e=a.panel:getUIByName(
"Image_frame2")d:regUi(e)a["slot_2"]=d end _B(_M,"dispose",4428)end)_R(
"game/modules/godAnimal/component/GodAnimalAdvanceStarView",function(...)module(...,seeall"lib.Class",_PS)UIEffectUtil=
require"ui.UIEffectUtil"function ctor(a)a.starTab={}super.ctor(a)end _B(_M,"regUI",6613)function setStarNum(a,b)if not a.panel
then return end if not b or type(b)~="number"then return end a:_clearStar()local c=a.pw/2-((b-1)*a.icongap+b*a.iconW)/2
for d=1,b do local e=a:_createStar()a.starTab[d]=e e:setPosition(ccp(c+(a.iconW+a.icongap)*(d-1),a.gap_y))a.panel:addChild(
e)end end _B(_M,"_createStar",6308,"playScaleTo",1514,"_clearStar",3573)function dispose(a)a:_clearStar()end end)_R(
"game/modules/godAnimal/component/GodAnimalArmatureView",function(...)module(...,_SU"BaseUI",_PS)LihuiSprite=require
"ui.lihui.LihuiSprite"function ctor(a,b,c)super.ctor(a,b,c)a.armature=nil a.motion_id_map={}end function loadRes(a,b)if
a.motion_id_map[b]==nil then g.assetManager:loadRes("MagicEffect/"..b)a.motion_id_map[b]=true end end function clearRes(
a)for b,c in pairs(a.motion_id_map)do g.assetManager:removeRes("MagicEffect/"..b)end end function removePetView(a)a._cur_motion_id
=nil a._cur_lh_id=nil if a.armature then if not tolua.isnull(a.armature)then if a.armature.class_name=="LihuiSprite"then
a.armature:dispose()end if a.armature:getParent()then a.armature:removeFromParentAndCleanup(true)end end a.armature=nil
end end function addArmature(a,b,c)if a.armature and not tolua.isnull(a.armature)and a._cur_motion_id==b and not a._cur_lh_id
then if c then a.armature:setPosition(c)end return end a:removePetView()if b then a._cur_motion_id=b a:loadRes(b)local d
={type=g.modelConst.MT_NORMALEFFECT,motion_id=b,path="MagicEffect/"}a.armature=g.actionDisplayManager:creatActionSprite(
d)a.armature:play()a:addNode(a.armature)if c then a.armature:setPosition(c)end end end function addLihui(a,b)if a.armature
and not tolua.isnull(a.armature)and a._cur_lh_id==b and not a._cur_motion_id then return end a:removePetView()if b then
a._cur_lh_id=b a.armature=LihuiSprite:new()a.armature:setId(b)a.armature:setPositionY(-40)a:addChild(a.armature)end end
function setViewScale(a,b)a.armature:setScale(b)end function setViewOffset(a,b,c)a.armature:setPosition(ccp(b,c))end
function dispose(a)a:removePetView()a:clearRes()end _B(_M,"createInstance",239)end)_R(
"game/modules/godAnimal/component/GodAnimalBookEmptyItem",function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M,"ctor",
152)function initLayout(a)a.panel=g.baseJsonUI:new("UI_mythicalAnimal_handbook_empty")a:addChild(a.panel)a:setSize(
CCSize(444,470))a.panel:getUIByName("Image_icon1"):loadTexture("gameImage/icon/fashion/fashion_book_0.png")a.panel:getUIByName(
"Image_icon2"):loadTexture("gameImage/icon/fashion/fashion_book_0.png")end end)_R(
"game/modules/godAnimal/component/GodAnimalBookItem",function(...)module(...,_SU"BaseListViewCell",_PS)GodAnimalBookData
=g.mainData.godAnimalBookData AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"_B(_M,"ctor",152)function initLayout(
a)a.panel=g.baseJsonUI:new("UI_mythicalAnimal_handbook_item")a:addChild(a.panel)a.label_title=a.panel:getUIByName(
"Label_title")a.panel_image=a.panel:getUIByName("Panel_image")a.image_bg=a.panel:getUIByName("Image_bg")a.image_title=a.panel:getUIByName(
"Image_title")for b=1,4 do a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)end a.image_zhanli=a.panel:getUIByName(
"Image_zhanli")a.image_zhanli:setAnchorPoint(ccp(0,0.5))a.image_fc=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,
-2)a.image_fc:setText(1000)a.image_fc:setAnchorPoint(ccp(0,0.5))a.image_fc:setPositionX(a.image_zhanli:getSize().width)a.image_zhanli:addChild(
a.image_fc)a.bookCells={}end function setData(a,b)a.data=b local c=b._data a.logicData=c local d=g.databaseManager.godAnimalBookReader
local e=d:getRowById(c.id)a.label_title:setText(e["name"])local f=e["suit_attr"]local h=d:getOutputData(c.id)local i=0
for j=1,4 do local k=a["label_attr"..j]local l=f[j]if(l)then local m=string.format("%s+%s",g.databaseManager.affixReader:getAffixNameById(
l[1]),g.databaseManager.affixReader:getShowValue(l[1],l[2]))k:setText(m)i=j else break end end local n=i for o=1,4-n do
local p=a["label_attr"..(o+n)]local q=h[o]if(q)then local r=string.format("%s+%d%%",g.bookBonusConst.OUTPUT_NAME[q[1]],q[
2]/100)p:setText(r)i=o else p:setText("")end end a:addCell()local s={}for t=1,4 do local u=f[t]if(u)then s[u[1]]=u[2]end
end a:addFc(AttrCalculateUtil:getAttrMapFc(s))end _B(_M,"addFc",5865)function addCell(a)local b=20 local c=50 local d=c
local e=172 local f=470 local h=0 local i=#a.logicData["godAnimal_tid"]if i==1 then h=60 else h=100 end for j,k in
ipairs(a.logicData["godAnimal_tid"])do local l=g.databaseManager.godAnimalInfoReader:getRowById(k)local m=a:createCell(l)
table.insert(a.bookCells,m)m:setPositionX(d)a.panel_image:addChild(m)d=d+e+b local n=GodAnimalBookData._godAnimalData[k].isHave
if(n)then m:setOpacity(255)m:getUIByName("Image_jihuo"):setVisible(true)else m:setOpacity(150)m:getUIByName(
"Image_jihuo"):setVisible(false)end end local o=#a.logicData["godAnimal_tid"]local p=(o-1)*b+e*o+c*2 a:setSize(CCSize(p,
f))a.image_bg:setSize(CCSize(p-10,f-15))a.image_title:setPositionX(p/2)a.label_attr1:setPositionX(p/2-h-a.label_attr1:getSize().width
/2)a.label_attr2:setPositionX(p/2+h-a.label_attr2:getSize().width/2)a.label_attr3:setPositionX(p/2-h-a.label_attr1:getSize().width
/2)a.label_attr4:setPositionX(p/2+h-a.label_attr4:getSize().width/2)end function createCell(a,b)local c=g.baseJsonUI:new(
"UI_mythicalAnimal_handbook_imageCell")c:getUIByName("Label_name"):setText(b["name"])c:getUIByName("Image_icon"):loadTexture(
string.format("gameImage/icon/%s.png",b["book_icon"]))return c end _B(_M,"clearData",3818,"dispose",224)end)_A(
"game/modules/godAnimal/component/GodAnimalGuideUIAdapter","game/modules/bingShu/component/BingShuGuideUIAdapter")_R(
"game/modules/godAnimal/component/GodAnimalInfoUIAdapter",function(...)module(...,seeall("lib.Class"),_PS)
GodArmInfoItemAttr=_RM"godAnimal.component.attr.GodAnimalInfoItemAttr"GodArmInfoItemSkill=_RM
"godAnimal.component.attr.GodAnimalInfoItemSkill"GodArmInfoItemGift=_RM"godAnimal.component.attr.GodAnimalInfoItemGift"
GodAnimalUnion=_RM"godAnimal.protection.GodAnimalUnion"GodAnimalGoldAttrItemGift=_RM
"godAnimal.upRedAndGold.component.GodAnimalGoldAttrItemGift"GodAnimalGoldItemSkill=_RM
"godAnimal.upRedAndGold.component.GodAnimalGoldItemSkill"ArmDarkGoldAttrItemGift=_RM
"armDarkGold.component.ArmDarkGoldAttrItemGift"ArmPurpleGoldAttrItemGift=_RM
"armPurpleGold.component.ArmPurpleGoldAttrItemGift"GodAnimalColorGoldNewArmCell=_RM
"godAnimal.colorGold.GodAnimalColorGoldNewArmCell"BrochureColorGoldNewArmTitle=_RM
"brochure.colorGold.BrochureColorGoldNewArmTitle"GodAnimalColorGoldItemSkill=_RM
"godAnimal.colorGold.GodAnimalColorGoldItemSkill"GodAnimalColorGoldSkillTitle=_RM
"godAnimal.colorGold.GodAnimalColorGoldSkillTitle"_B(_M,"ctor",152,"initLayout",2905)function setItem(a,b)a:removeItem()
a.godArmInfoItemAttr=GodArmInfoItemAttr:new()a.godArmInfoItemAttr:setItem(b)a.listView:pushBackCustomItem(a.godArmInfoItemAttr)
a.godArmInfoItemSkill=GodArmInfoItemSkill:new()a.godArmInfoItemSkill:setItem(b)a.listView:pushBackCustomItem(a.godArmInfoItemSkill)
a.godArmInfoItemGift=GodArmInfoItemGift:new()a.godArmInfoItemGift:setItem(b)a.listView:pushBackCustomItem(a.godArmInfoItemGift)
if b.dbItem.union_godanimal_id and#b.dbItem.union_godanimal_id>0 then a.godAnimalUnion=GodAnimalUnion:new(2)a.godAnimalUnion:setGodAnimalInfo(
b)a.listView:pushBackCustomItem(a.godAnimalUnion)end if b.dbItem.red_gift and#b.dbItem.red_gift>0 then local c=GodAnimalGoldAttrItemGift:new()
c:setData(b.dbItem.red_gift,b.red_rank,1)a.listView:pushBackCustomItem(c)end if b.dbItem.gold_gift and#b.dbItem.gold_gift>0 then local d=
GodAnimalGoldAttrItemGift:new()d:setData(b.dbItem.gold_gift,b.gold_rank,2)a.listView:pushBackCustomItem(d)end local e=b.dbItem.gold_skill
if e or b:isDarkGoldMax()then local f=GodAnimalGoldItemSkill:new()if b:isPurpleGoldMax()then local g=b.dbItem.purpleGold_skill
f:addSkillItem2({g},{0},b)elseif b:isDarkGoldMax()then local h=b.dbItem.darkGold_skill f:addSkillItem2({h},{0},b)elseif
b:isUpDarkGold()then f:addSkillItem2({e},{0},b)else f:setData({e},{0})end a.listView:pushBackCustomItem(f)end if b.dbItem.darkGold_gift and#b.dbItem.darkGold_gift
>0 then local i=ArmDarkGoldAttrItemGift:new()i:setData(b.dbItem.darkGold_gift,b.darkGold_rank,disableLevels)a.listView:pushBackCustomItem(
i)end if(tonumber(b.route)or 0)>0 and b.dbItem.darkGold_gift and#b.dbItem.darkGold_gift>0 then local j=ArmPurpleGoldAttrItemGift:new()j:setData(b.dbItem[
"purpleGold_gift"..b.route],b.purpleGold_rank)a.listView:pushBackCustomItem(j)end if b:isCanUpColorGold()then local k={[
1]=16,[2]=23,[3]=30,}local l=GodAnimalColorGoldSkillTitle:new()a.listView:pushBackCustomItem(l)for m,n in ipairs(k)do
local o=GodAnimalColorGoldNewArmCell:new()o:setData(b,m,n)a.listView:pushBackCustomItem(o)end local p=b.dbItem.colorGold_skill
if p then local q=GodAnimalColorGoldItemSkill:new()q:setData({p})a.listView:pushBackCustomItem(q)end end end function
setDbItem(a,b)a:removeItem()a.godArmInfoItemAttr=GodArmInfoItemAttr:new()a.godArmInfoItemAttr:setDbItem(b)a.listView:pushBackCustomItem(
a.godArmInfoItemAttr)a.godArmInfoItemSkill=GodArmInfoItemSkill:new()a.godArmInfoItemSkill:setDbItem(b)a.listView:pushBackCustomItem(
a.godArmInfoItemSkill)a.godArmInfoItemGift=GodArmInfoItemGift:new()a.godArmInfoItemGift:setDbItem(b)a.listView:pushBackCustomItem(
a.godArmInfoItemGift)if b.union_godanimal_id and#b.union_godanimal_id>0 then a.godAnimalUnion=GodAnimalUnion:new(2)a.godAnimalUnion:setRecord(
b)a.listView:pushBackCustomItem(a.godAnimalUnion)end end _B(_M,"update",1346,"removeItem",1305,"dispose",1402)end)_R(
"game/modules/godAnimal/component/GodAnimalProgressItemSlot",function(...)module(...,_SU"BaseSlotAdapter",_PS)
BaseItemIcon=_RS"itemIcon.BaseItemIcon"function _createIcon(a)return g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,
a._data,1,g.priceTypeConst.TYPE_4)end _B(_M,"setIconOpacity",3116)end)_R(
"game/modules/godAnimal/component/GodAnimalProgressOkPanel",function(...)module(...,_SM
"heroFormation.component.HeroProgressOkPanel",_PS)PetArmatureView=_RM"pet.component.PetArmatureView"_B(_M,"parseArgs",
936)function updateValue(a)local b=a.item.progress_level local c=a.item.dbItem local d=g.databaseManager.affixReader
local e,f,h=g.qualityColourConst.getColourByQualityId(c.quality)a.labelName1:setColor(ccc3(e,f,h))a.labelName2:setColor(
ccc3(e,f,h))a.labelName1:setText(string.format("%s+%d",c.name,b-1))a.labelName2:setText(string.format("%s+%d",c.name,b))
local i=a.item.unlockGiftMap[b]if(i)then a.haveGift=true local j=g.databaseManager.herogiftReader:getRowById(i)a.label_unlock:setText(
j["name"])a.label_des:setText(" ")a.des=j["des"]or"des"else a.panel_gift:setVisible(false)end local k=c.progress_ids a.attr_add
={}for l=1,4 do local m=a[string.format("label_attrName%s",l)]local n=a[string.format("label_attrBefore%s",l)]local o=a[
string.format("label_attrAfter%s",l)]local p=a[string.format("label_num%s",l)]local q=a[string.format("image_point%s",l)]
local r=a[string.format("image_add%s",l)]local s=k[l]if(s)then local t=s[1]local u=s[2]*(b-1)local v=s[2]*b local w=d:getName(
t)m:setText(w)n:setText(u)o:setText(v)p:setText(0)a.attr_add[l]=v-u else m:setVisible(false)n:setVisible(false)o:setVisible(
false)p:setVisible(false)q:setVisible(false)r:setVisible(false)end end end function addArmatureFirst(a)local b=a:_creatArmture()
a.armature=b b:setPosition(ccp(160,-120))b:setAnchorPoint(ccp(0.5,0.5))a.panel_hero:addChild(b)local c=function()if b and not tolua.isnull(b)then b:setVisible(
false)b:setPosition(ccp(160,-20))end end local d=CCArray:create()d:addObject(CCDelayTime:create(UIEffectUtil.effSec(62)))d:addObject(
CCCallFunc:create(c))b:runAction(CCSequence:create(d))end _B(_M,"addArmatureShadow",2)function addArmature(a)local b=a:_creatImage()
b:setPosition(ccp(160,-120))b:setAnchorPoint(ccp(0.5,0.5))a.panel_hero:addChild(b)b:setVisible(false)local c=function()if b and not tolua.isnull(b)then b:setVisible(
true)b:setScale(0.52)end end local d=function()if b and not tolua.isnull(b)then b:setVisible(false)end if a.armature and not tolua.isnull(a.armature)then a.armature:setVisible(true)end end local e=CCArray:create()e:addObject(
CCDelayTime:create(UIEffectUtil.effSec(62)))e:addObject(CCCallFunc:create(c))e:addObject(CCScaleTo:create(UIEffectUtil.effSec(3),1))e:addObject(CCScaleTo:create(
UIEffectUtil.effSec(43),1.3))e:addObject(CCScaleTo:create(UIEffectUtil.effSec(4),0.52))e:addObject(CCCallFunc:create(d))b:runAction(CCSequence:create(e))end
_B(_M,"_creatArmture",261)function _creatImage(a)local b=PetArmatureView:new()if(a.item["dbItem"]["lh_id"])then b:addLihui(
a.item["dbItem"]["lh_id"])else b:addArmature(a.item["dbItem"]["motion_id"])end return b end function getName(a)return g.panelNameConst.godAnimalProgressOkPanel
end end)_R("game/modules/godAnimal/component/GodAnimalProgressUIAdapter",function(...)module(...,seeall"lib.Class",_PS)
BaseItemIcon=_RM"heroFormation.component.HeroLvUpItemIcon"AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
ItemFactory=_RS("item.ItemFactory"):ins()GodAnimalProxy=_RM"godAnimal.GodAnimalProxy"UIEffectUtil=require
"ui.UIEffectUtil"function ctor(a)a.proxy=GodAnimalProxy:ins()a.isBtnAvailable=true a.itemList=a.proxy.progressItemList a:initLayout()
a:initItem()a:regNote()a:loadRes()end function initLayout(a)a.panel=g.baseJsonUI:new"UI_mythicalAnimal_progress"a.panel:addEvent(
a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_level=a.panel:getUIByName"Label_level"a.label_exp
=a.panel:getUIByName"Label_exp"a.Label_levelRequire=a.panel:getUIByName"Label_levelRequire"a.bar=a.panel:getUIByName
"ProgressBar_7"for b=1,4 do a[string.format("label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_attrName%s",
b))a[string.format("label_attr%s",b)]=a.panel:getUIByName(string.format("Label_attr%s",b))a[string.format(
"label_attrAdd%s",b)]=a.panel:getUIByName(string.format("Label_attrAdd%s",b))end for c=1,3 do a[string.format(
"image_plus%s",c)]=a.panel:getUIByName(string.format("Image_plus%s",c))end a.giftBg=a.panel:getUIByName
"Image_unlockGift"a.giftName=a.panel:getUIByName"Label_giftName"local upBtn=a.panel:getUIByName"Button_levelUp"upBtn:enableTitleStroke(
ccc3(0x5c,0x33,0x20),1,true)upBtn:setTitleOffsetPosition(ccp(0,2))if upBtn and upBtn.clone then local qb=upBtn:clone()local ux,uy=upBtn:getPosition()upBtn:setPosition(ccp(ux-95,uy))qb:setName("Button_quickProgress")qb:setPosition(ccp(ux+95,uy))qb:setTitleText("Tăng nhanh")qb:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)qb:setTitleOffsetPosition(ccp(0,2))qb:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED then a:onQuickProgress()end end)upBtn:getParent():addChild(qb,10)a.btn_quickProgress=qb end end function onQuickProgress(a)if a._quickProg then return end if a:checkPetLevelUpRequest(a.item)==false then return end a._quickProg=true a._quickProgSteps=0 a:onButtonLvUp(1)end function initItem(a)
a.itemIcon={}a.itemSlot={}a.itemPlus={}for b=1,3 do local c="Image_exp"..b local d=a.panel:getUIByName(c)local e=a.panel:getUIByName(
"Image_plus"..b)local f=BaseItemIcon:new()local h=a.itemList[b]f:setTemplateId(h,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_77)
local i=g.mainData.bagData:getNumByTempId(h)f:updateNums(i)d:addChild(f)e:setVisible(i<=0)a.itemIcon[h]=f a.itemSlot[h]=
d a.itemPlus[h]=e end end function createEventTable(a)local b={}b.Button_levelUp=function()a:onButtonLvUp(1)end b.Image_exp1
=function()a:onTouchSlot(1)end b.Image_exp2=function()a:onTouchSlot(2)end b.Image_exp3=function()a:onTouchSlot(3)end
return b end function createTabSound(a)local b={}b.Button_levelUp=g.soundConst.SOUND_UI_NORMAL_CLICK b.Image_exp1=58 b.Image_exp2
=58 b.Image_exp3=58 return b end function refreshLevelRequireLab(a)local b=a.item local c local d=b.dbItem.progress_need_level[
b.progress_level+1]if d then if b.reinforce_level<d then color=ccc3(0xff,0x00,0x00)else color=ccc3(0x2f,0xf1,0x35)end a.Label_levelRequire:setColor(
color)a.Label_levelRequire:setText(string.format(lang"translate_1154",d))else a.Label_levelRequire:setColor(ccc3(0x2f,
0xf1,0x35))a.Label_levelRequire:setText(lang"ui_4844")end end function regNote(a)regNotification(g.noteConst.BAG_DATA_CHANGE,
a.onBagChange,a)regNotification(g.noteConst.GODANIMAL_PROGRESS_OK,a.onProgress,a)end function removeNote(a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.GODANIMAL_PROGRESS_OK,a)end _B(_M,
"onBagChange",5202)function checkPetLevelUpRequest(a,b)local c,d=a.proxy:getCanTouchProgress(b)if d=="level_limit"then g.alertSuspend:showAlert(
lang"translate_1156")elseif d=="strenth_level_not_enough"then g.alertSuspend:showAlert(lang"pet_10")elseif d==
"item_limit"then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a.itemList[1]})end return c end
_B(_M,"playEffect",1859)function onButtonLvUp(a,b)if a.isBtnAvailable==true then if a:checkPetLevelUpRequest(a.item)==
false then return end local c,d,e=a.item:getProgressExp()a.oldLv=c if d>=e then b=0 end a.proxy:progress(a.item,b)a.isBtnAvailable
=false end end function onProgress(a,b)ret=b.data a.isBtnAvailable=true local c=ret.newlv-a.v1 local d=ret.itemCost
local e={}local f=a.item:getProgressExp()local h=a.item:getProgressAdd(f)local i=a.item:getProgressAdd(f-c)for j,k in
ipairs(a.item.progressAttrMap)do h[j][2]=h[j][2]-i[j][2]table.insert(e,h[j])end a:updateValue()a.godAnimalMainPanel:updateRedPointById(
4)if a._quickProg then a._quickProgSteps=(a._quickProgSteps or 0)+1 local can=a.proxy:getCanTouchProgress(a.item)if can and a._quickProgSteps<50 and not tolua.isnull(a.panel)then a:onButtonLvUp(1)return end a._quickProg=false if a._quickProgSteps>0 then g.alertSuspend:showAlert("Đã tiến cấp nhanh +"..a._quickProgSteps.." bậc!")end return end if ret.newlv-a.oldLv>0 then g.moduleManager.open(g.panelNameConst.godAnimalProgressOkPanel,{item=a.item})else a:showAddExpArm(
ret.addExp)AudioEngine.playEffectByID(412)end end _B(_M,"showAddExpArm",2862,"onTouchSlot",4017,"setItem",2762,"update",
2762)function setHistoryExpInfo(a)a.v1,a.v2,a.v3=a.item:getProgressExp()end _B(_M,"getHistoryExpInfo",1221)function
updateValue(a)local b,c,d=a.item:getProgressExp()a:setHistoryExpInfo()a.label_level:setText(b)a.label_exp:setText(string.format(
"%s/%s",c,d))a.bar:setPercent(c/d*100)local e if not a.item:isProgressLimit()then e=a.item:getProgressAdd(1)else a.label_exp:setText(
lang"ui_4147")end for f,h in ipairs(a.item.progressAttrMap)do local i=a[string.format("label_attrName%s",f)]local j=a[
string.format("label_attr%s",f)]local k=a[string.format("label_attrAdd%s",f)]local l=g.databaseManager.affixReader:getName(
h[1])i:setText(string.format("%s:",l))j:setText(h[2])if e then k:setText(string.format("+%s",e[f][2]))else k:setText" "
end end local m=a.item.unlockGiftMap[a.item.progress_level+1]if m then a.giftBg:setVisible(true)local n=g.databaseManager.herogiftReader:getRowById(
m)a.giftName:setText(n.name)else a.giftBg:setVisible(false)end a:refreshLevelRequireLab()end function getProgressExpMap(
a,b,c)local d={}local e=g.databaseManager.levelUpExpReader local f=a.item.dbItem.progress_en_id for h=b,c do d[h]=e:getNextLevelNeedExpById(
f,h)end return d end function dispose(a)a.panel:removeFromParentAndCleanup(true)a.proxy=nil a:removeRes()a:removeNote()
super.dispose(a)end function loadRes(a)g.assetManager:loadRes"common/wujiangshengji_bao"end function removeRes(a)g.assetManager:removeRes
"common/wujiangshengji_bao"end end)_R("game/modules/godAnimal/component/GodAnimalSlot",function(...)module(...,seeall(
"lib.Class"),_PS)BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"HeroSlotLock=_RM"heroUnion.component.HeroSlotLock"FormationProxy
=_RM"formation.FormationProxy"UIEffectUtil=_RU"UIEffectUtil"GodAnimalItemIcon=_RS"itemIcon.GodAnimalItemIcon"function
ctor(a,...)super.ctor(a,...)a.openLevel=g.databaseManager.openSwitchReader:getRowById(g.openSwitchConst.NODE_102)[
"require_lv"]a.proxy=FormationProxy:ins()end _B(_M,"regUI",569,"setLock",6250)function setData(a,b)a:removeGodAnimal()if
b then a._icon=a:_createIcon(b)a._ui:addChild(a._icon)a:setIconPlus(false)else a:setIconPlus(true)end end _B(_M,
"removeGodAnimal",2582,"setIconPlus",6026,"_creatIconPlus",4493)function _createIcon(a,b)local c=GodAnimalItemIcon:new()
c:setItemInfo(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)return c end end)_R(
"game/modules/godAnimal/component/GodAnimalStarOkPanel",function(...)module(...,_SM"pet.component.PetAdvanceOkPanel",_PS)
_B(_M,"updateValue",8395)function getName(a)return g.panelNameConst.godAnimalStarOkPanel end end)_R(
"game/modules/godAnimal/component/GodAnimalStrengthUIAdapter",function(...)module(...,seeall"lib.Class",_PS)BaseItemIcon
=_RM"heroFormation.component.HeroLvUpItemIcon"AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"ProgressBarAdapter=
require"ui.progressBar.ProgressBarAdapter"ItemFactory=_RS("item.ItemFactory"):ins()GodAnimalProxy=_RM
"godAnimal.GodAnimalProxy"UIEffectUtil=require"ui.UIEffectUtil"function ctor(a)a.proxy=GodAnimalProxy:ins()a.isBtnAvailable
=true a.itemList=a.proxy.expItemList a:initLayout()local b5=a.panel and a.panel:getUIByName("Button_levelUpFive")if b5 and b5.clone then local qb=b5:clone()local bx,by=b5:getPosition()qb:setName("Button_quickLvUp")qb:setPosition(ccp(bx,by+64))qb:setTitleText("Tăng nhanh")qb:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)qb:setTitleOffsetPosition(ccp(0,2))qb:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED then a:onQuickLvUp()end end)b5:getParent():addChild(qb,10)a.btn_quickLvUp=qb end a:initItem()a:regNote()a:loadRes()end function onQuickLvUp(a)if a._quickLv then return end if a:checkPetLevelUpRequest(a.item)==false then return end a._quickLv=true a._quickLvSteps=0 a:onButtonLvUp(5)end _B(_M,"initLayout",8225,
"initItem",7543,"createEventTable",6755,"createTabSound",4995)function regNote(a)regNotification(g.noteConst.BAG_DATA_CHANGE,
a.onBagChange,a)regNotification(g.noteConst.GODANIMAL_REINFORCE_OK,a.onLvUp,a)end function removeNote(a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.GODANIMAL_REINFORCE_OK,a)end _B(_M,
"onBagChange",5202,"checkPetLevelUpRequest",5938,"playEffect",1859,"onButtonLvUp",6166,"showAddExpArm",2862)function
onLvUp(a,b)local c=b.data a.isBtnAvailable=true local d=c.newlv-a.v1 local e=c.itemCost local f={}local g=a.item:getReinforceExp()
local h=a.item:getReinforceAdd(g)local i=a.item:getReinforceAdd(g-d)for j,k in ipairs(a.item.attrMap)do h[j][2]=h[j][2]-
i[j][2]table.insert(f,h[j])end local l if c.newlv-a.oldLv>0 then l=function()a.godAnimalMainPanel:onLevelUp(d,f)end else
l=function()a:showAddExpArm(c.addExp)end end if a._quickLv then a._quickLvSteps=(a._quickLvSteps or 0)+1 a:updateValue(false)a.godAnimalMainPanel:updateRedPointById(2)local can=a.proxy:getCanTouchLevelUp(a.item)if can and a._quickLvSteps<60 and not tolua.isnull(a.panel)then a:onButtonLvUp(5)return end a._quickLv=false _G.g.alertSuspend:showAlert("Đã tăng cấp nhanh Thần Thú!")return end a:playEffect(l,e)a:updateValue(true)a.godAnimalMainPanel:updateRedPointById(
2)end _B(_M,"onTouchSlot",4017,"setItem",2762,"update",3615,"setHistoryExpInfo",2204,"getHistoryExpInfo",1221)function
updateValue(a,b)if false and b then local c,d,e=a:getHistoryExpInfo()local f,h,i=a.item:getReinforceExp()local j=a:getStrengthExpMap(
c,f)local k={lv=c,exp=d,total_exp=e}local l={lv=f,exp=h,total_exp=i}a.progressBarAdapter:play(k,l,j)a.label_exp:setText(
string.format("%s/%s",h,i))a:setHistoryExpInfo()else local m,n,o=a.item:getReinforceExp()a:setHistoryExpInfo()a.label_level:setText(
m)a.label_exp:setText(string.format("%s/%s",n,o))a.bar:setPercent(n/o*100)end local p if not a.item:isReinforceLimit()
then p=a.item:getReinforceAdd(1)else a.label_exp:setText(lang"pet_6")end for q,r in ipairs(a.item.attrMap)do local s=a[
string.format("label_attrName%s",q)]local t=a[string.format("label_attr%s",q)]local u=a[string.format("label_attrAdd%s",
q)]local v=g.databaseManager.affixReader:getName(r[1])s:setText(string.format("%s:",v))t:setText(r[2])if p then u:setText(
string.format("+%s",p[q][2]))else u:setText" "end end end _B(_M,"getUnlockSkillIsShow",5409,"getStrengthExpMap",5293,
"dispose",4241)function loadRes(a)g.assetManager:loadRes"common/wujiangshengji_bao"end function removeRes(a)g.assetManager:removeRes
"common/wujiangshengji_bao"end end)_R("game/modules/godAnimal/component/attr/GodAnimalInfoItemAttr",function(...)module(
...,_SU"BaseUI",_PS)_B(_M,"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new("UI_mythicalAnimal_info_attr")a:addChild(
a.panel)a:setSize(a.panel:getSize())a.attrBonus=a.panel:getUIByName("Label_attrBonus")for b=1,4 do a["label_attr"..b]=a.panel:getUIByName(
"Label_attr"..b)a["label_name"..b]=a.panel:getUIByName("Label_name"..b)end end function setItem(a,b)a.item=b for c,d in
ipairs(a.item.attrMap)do local e=g.databaseManager.affixReader:getName(d[1])a["label_attr"..c]:setText(string.format(
"%s",d[2]))a["label_name"..c]:setText(string.format("%s:",e))end a.attrBonus:setText(string.format(lang("translate_1151"),
b.attrRate*100))end _B(_M,"setDbItem",6474,"update",706,"createInstance",239)end)_R(
"game/modules/godAnimal/component/attr/GodAnimalInfoItemGift",function(...)module(...,_SU"BaseUI",_PS)
GodAnimalInfoItemGiftItem=_RM"godAnimal.component.attr.GodAnimalInfoItemGiftItem"_B(_M,"ctor",152)function initLayout(a)
a.panel=g.baseJsonUI:new("UI_mythicalAnimal_info_gift")a:addChild(a.panel)a:setSize(a.panel:getSize())a.titlePanel=a.panel:getUIByName(
"Panel_4")a._container=a.panel:getUIByName("Panel_container")end _B(_M,"createInstance",239)function setItem(a,b)a.item=
b local c=b.progress_level local d=b["dbItem"]local e={}for f,g in ipairs(d.gift_id)do table.insert(e,{g,g[1]<=c})end a:addSkillItem(
e)end function setDbItem(a,b)local c={}for d,e in ipairs(b.gift_id)do table.insert(c,{e,false})end a:addSkillItem(c)end
function addSkillItem(a,b)a._container:removeAllChildrenWithCleanup(true)local c=#b local d=80 local e=c*d local f=e for
g=1,c do local h=GodAnimalInfoItemGiftItem:new()h:setData(b[g])f=f-d h:setPosition(ccp(0,f))a._container:addChild(h)end
a.titlePanel:setPositionY(e)local i=10 a:setSize(CCSize(a.panel:getSize().width,e+a.titlePanel:getSize().height+i))end
_B(_M,"update",2)end)_R("game/modules/godAnimal/component/attr/GodAnimalInfoItemGiftItem",function(...)module(...,_SU
"BaseUI",_PS)_B(_M,"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new("UI_mythicalAnimal_info_gift_item")a:addChild(
a.panel)a:setSize(a.panel:getSize())a.label_name=a.panel:getUIByName("Label_name")a.Label_detail=a.panel:getUIByName(
"Label_detail")end function setData(a,b)a.record=g.databaseManager.herogiftReader:getRowById(b[1][2])if b[2]then a.label_name:setColor(
ccc3(0x2f,0xf1,0x35))a.Label_detail:setColor(ccc3(0x2f,0xf1,0x35))else a.label_name:setColor(ccc3(0xff,0xf8,0xd0))a.Label_detail:setColor(
ccc3(0xff,0xf8,0xd0))end a.label_name:setText(string.format(lang("translate_1152"),b[1][1]))a.Label_detail:setText(a.record.des)
end _B(_M,"createInstance",239)end)_R("game/modules/godAnimal/component/attr/GodAnimalInfoItemSkill",function(...)module(
...,_SU"BaseUI",_PS)GodAnimalInfoItemSkillItem=_RM"godAnimal.component.attr.GodAnimalInfoItemSkillItem"_B(_M,"ctor",152,
"initLayout",6779,"createInstance",239,"setItem",7923,"setDbItem",7684)function createTabEvent(a)local b={}b[
"Button_preview"]=function()g.moduleManager.open(g.panelNameConst.godAnimalSkillPreviewPanel,a.itemDb)end return b end
_B(_M,"createTabSound",1961)function addSkillItem(a,b)a._container:removeAllChildrenWithCleanup(true)local c=#b local d=
0 local e=0 a._items={}for f=1,c do local g=b[f]local h=GodAnimalInfoItemSkillItem:new()h:setSkillId(g,a.item)local i=h:getSize().height
e=e-i d=d+i h:setPosition(ccp(0,e))a._items[f]=h a._container:addChild(h,-f,f)end for j=1,c do a._items[j]:setPositionY(
d+a._items[j]:getPositionY())end a.titlePanel:setPositionY(d)local k=10 a:setSize(CCSize(a.panel:getSize().width,d+a.titlePanel:getSize().height
+k))end _B(_M,"update",2)end)_R("game/modules/godAnimal/component/attr/GodAnimalInfoItemSkillItem",function(...)module(
...,_SU"BaseUI",_PS)_B(_M,"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new("UI_mythicalAnimal_info_skill_item")
a:addChild(a.panel)a:setSize(a.panel:getSize())a.defaultHeight=a.panel:getSize().height a.label_name=a.panel:getUIByName(
"Label_name")a.label_des=a.panel:getUIByName("Label_des")a.image_skill=a.panel:getUIByName("Image_skill")end function
setSkillId(a,b,c)a.record=g.databaseManager.skillReader:getRowById(b)a.item=c local d=ImageView:create()d:ignoreContentAdaptWithSize(
false)d:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a.record["icon"]))d:setSize(CCSize(80,80))a.image_skill:addChild(
d)a.image_skill:loadTexture(string.format("gameImage/frame/frame_%s.png",5))d:setAnchorPoint(ccp(0.5,0.5))a.label_name:setText(
a.record.name)local e=a:getSkillDes(a.record)a.label_des:setText(e)a.height=math.ceil(g.stringUtil.getShowStrLen(e)/(a.label_des:getSize().width
/10))*20 if g.config.currentOS~=g.config.TargetIOS then a.height=a.height*1.2 end if a.height<100 then a.height=100 end
a.panel:setSize(CCSize(a.panel:getSize().width,a.height))a:setSize(a.panel:getSize())local f=a.height-a.defaultHeight a.image_skill:setPositionY(
a.image_skill:getPositionY()+f)a.label_name:setPositionY(a.label_name:getPositionY()+f)a.label_des:setPositionY(a.label_des:getPositionY()
+f)end _B(_M,"getSkillNextLevelRequire",3846,"createInstance",239,"getSkillDes",6380,"getSkillValue",4585,
"getDarkGoldValue",4627)end)_R("game/modules/godAnimal/darkGold/GodAnimalDarkGoldAttrItemAttr",function(...)module(...,
_SU"BaseUI",_PS)BrochureDarkGoldUtil=_RM"godAnimal.darkGold.GodAnimalDarkGoldUtil"_B(_M,"ctor",152)function initLayout(a)
a.panel=g.baseJsonUI:new("UI_godAnimal_darkGold_attr2")a:addChild(a.panel)a:setSize(a.panel:getSize())end _B(_M,
"setData",8191,"createInstance",239)end)_R("game/modules/godAnimal/darkGold/GodAnimalDarkGoldAttrItemCost",function(...)
module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new("UI_godAnimal_darkGold_cost")
a:addChild(a.panel)a:setSize(a.panel:getSize())for b=1,8 do a["_lblLevel"..b]=a.panel:getUIByName("Label_attr_name"..b)a[
"_lblItemName"..b]=a.panel:getUIByName("Label_attr_before"..b)a["_lblNum"..b]=a.panel:getUIByName("Label_attr_after"..b)
a["_lblItemName"..b+8]=a.panel:getUIByName("Label_attr_before"..b+8)a["_lblNum"..b+8]=a.panel:getUIByName(
"Label_attr_after"..b+8)end end function setData(a,b)local c=a.panel:getSize()a.data=b a.rank=b.rank-1 a.arm=b.arm local
d=a.arm.dbItem.darkGold_cost local e=a.arm.dbItem.darkGold_cost_num local f=0 local h=g.mainData.userdata.currentConfig[
"godAnimal_darkGold_number"][2]for i=1,h do local j=a.rank if i==h then j=j+1 end local k=h*a.rank+i a["_lblLevel"..i]:setText(
string.format(lang("translate_2457"),j,i%h))local l=g.itemFactory:getRecord(d[k][1]).name if g.itemFactory:getItemTypeByTid(
d[k][1])==g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT then l=lang("ui_2059")end a["_lblItemName"..i]:setText(l)a[
"_lblNum"..i]:setText("×"..e[k][1])local m=d[k][2]~=0 if m then a["_lblItemName"..i+8]:setVisible(true)a["_lblNum"..i+8]:setVisible(
true)local n=g.itemFactory:getRecord(d[k][2]).name if g.itemFactory:getItemTypeByTid(d[k][2])==g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT
then n=lang("ui_2059")end a["_lblItemName"..i+8]:setText(n)a["_lblNum"..i+8]:setText("×"..e[k][2])else a["_lblItemName"
..i+8]:setVisible(false)a["_lblNum"..i+8]:setVisible(false)end f=a["_lblNum"..i]:getPositionY()end end _B(_M,
"createInstance",239)end)_R("game/modules/godAnimal/darkGold/GodAnimalDarkGoldAttrPanel",function(...)module(...,_SU
"BasePanel",_PS)ArmDarkGoldAttrItemGift=_RM"armDarkGold.component.ArmDarkGoldAttrItemGift"GodAnimalDarkGoldAttrItemAttr=
_RM"godAnimal.darkGold.GodAnimalDarkGoldAttrItemAttr"GodAnimalDarkGoldAttrItemCost=_RM
"godAnimal.darkGold.GodAnimalDarkGoldAttrItemCost"ArmConst=_RC"ArmConst"TabButtonList=_RU"TabButtonList"_B(_M,"ctor",
4225)function initLayout(a)a.panel=g.baseJsonUI:new("UI_godAnimal_darkGold_attr")a:addWidget(a.panel)a.listView=a.panel:getUIByName(
"ListView_tupodesc")a._btnAttr=a.panel:getUIByName("Button_shuxing")a._btnCost=a.panel:getUIByName("Button_xiaohao")
local b=a.panel:getUIByName("Label_title")b:setText(lang("translate_2159"))end function _onAttr(a)a.listView:removeAllItems()
local b=GodAnimalDarkGoldAttrItemAttr:new()b:setData(a.args)a.listView:pushBackCustomItem(b)if a.args["darkGold_gift"]
and a.args["darkGold_gift"][2]then local c=ArmDarkGoldAttrItemGift:new()c:setData({a.args["darkGold_gift"]})a.listView:pushBackCustomItem(
c)end end function _onCost(a)a.listView:removeAllItems()local b=a.args.arm local c=GodAnimalDarkGoldAttrItemCost:new()c:setData(
a.args)a.listView:pushBackCustomItem(c)end _B(_M,"_initButtons",7508)function getName(a)return g.panelNameConst.godAnimalDarkGoldAttrPanel
end end)_R("game/modules/godAnimal/darkGold/GodAnimalDarkGoldNewPanel",function(...)module(...,_SU"BasePanel",_PS)
ArmDarkGoldAttrItemGift=_RM"armDarkGold.component.ArmDarkGoldAttrItemGift"ArmGoldAttrItemGift=_RM
"armGold.component.ArmGoldAttrItemGift"ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"BaseItemBigIcon=_RS
"itemIcon.BaseItemBigIcon"ArmConst=_RC"ArmConst"GodAnimalArmatureView=_RM"godAnimal.component.GodAnimalArmatureView"
ArmFragmentDetailCell=_RU"itemsTipsUI.armFragment.components.ArmFragmentDetailCell"ArmDetailSuitCell=_RU
"itemsTipsUI.arm.components.ArmDetailSuitCell"ArmDetailInfoCell=_RU"itemsTipsUI.arm.components.ArmDetailInfoCell"
ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"ArmStarMasterCell=_RU
"itemsTipsUI.arm.components.ArmStarMasterCell"ArmStarGiftCell=_RU"itemsTipsUI.arm.components.ArmStarGiftCell"
TreasureGiftPanel=_RU"itemsTipsUI.arm.components.TreasureGiftPanel"GodAnimalGoldItemSkill=_RM
"godAnimal.upRedAndGold.component.GodAnimalGoldItemSkill"TemplateItem=_RS"item.TemplateItem"_B(_M,"dispose",3912,"ctor",
3758)function initLayout(a)a.panel=g.baseJsonUI:new("UI_jewel_darkGold_preview")a.panel:getUIByName("Panel_2"):setTouchEnabled(
false)a.panel:getUIByName("Image_bg2"):setTouchEnabled(true)a:addWidget(a.panel)a._lb_name=a.panel:getUIByName(
"Label_heroname")a._lb_pinji=a.panel:getUIByName("Label_pinji")a.listView=a.panel:getUIByName("ListView_newhero_des")a._panel_arm
=a.panel:getUIByName("Panel_hero")local b=lang("ui_3059")local c=a.panel:getUIByName("Label_title")c:setText(b)local d=
""local e=0 local f=nil if a.arm:isDarkGoldMax()then d=a.arm["dbItem"]["name"]f=a.arm["dbItem"]["id"]e=a.arm["dbItem"].item_class
else local h=a.arm["dbItem"]["darkGold_id"]local i=g.itemFactory:getRecord(h)d=i["name"]f=i["id"]e=i.item_class end a._lb_name:setText(
d)a._lb_pinji:setText(e)local j=ccc3(g.qualityColourConst.getColourByQualityId(8))a._lb_name:setColor(j)a:addArmIcon(f)
if ArmConst.isArm(a.arm.type)then a:initArmAttr(f)else if a.arm["dbItem"]["darkGold_gift"]and#a.arm["dbItem"][
"darkGold_gift"]>0 then local k=ArmDarkGoldAttrItemGift:new()k:setData(a.arm["dbItem"]["darkGold_gift"])a.listView:pushBackCustomItem(
k)end local l=a.arm.dbItem.darkGold_skill if l then local m=GodAnimalGoldItemSkill:new()m:setData({l})a.listView:pushBackCustomItem(
m)end local n=ArmJiBanPanel:new()local o=lang("ui_226")if(ArmConst.isAwake(a.arm.type))then o=lang("arm_17")local p=a.arm[
"dbItem"]["darkGold_union"]n:setData(p,o)a.listView:pushBackCustomItem(n)elseif(ArmConst.isTreasure(a.arm.type))then o=
lang("translate_642")local q={}if a.arm:isDarkGoldMax()then gold_union=a.arm["dbItem"]["darkGold_union"]else local r=g.itemFactory:getRecord(
a.arm["dbItem"]["darkGold_id"])gold_union=r["darkGold_union"]end n:setData(gold_union,o)a.listView:pushBackCustomItem(n)
elseif ArmConst.isGodArm(a.arm.type)then o=lang("translate_2498")local s={}if a.arm:isDarkGoldMax()then gold_union=a.arm[
"dbItem"]["union_hero"]else local t=g.itemFactory:getRecord(a.arm["dbItem"]["darkGold_id"])gold_union=t["union_hero"]end
n:setData(gold_union,o)a.listView:pushBackCustomItem(n)elseif ArmConst.isArm(a.arm.type)then o=lang("translate_643")
local u={}if a.arm:isDarkGoldMax()then gold_union=a.arm["dbItem"]["union_hero"]else local v=g.itemFactory:getRecord(a.arm[
"dbItem"]["darkGold_id"])gold_union=v["union_hero"]end n:setData(gold_union,o)a.listView:pushBackCustomItem(n)end end
end _B(_M,"addArmIcon",6446,"initArmAttr",8380,"getSuitAttr",7221)function getName(a)return g.panelNameConst.godAnimalDarkGoldNewPanel
end end)_R("game/modules/godAnimal/darkGold/GodAnimalDarkGoldOkPanel",function(...)module(...,_SM
"armRed.ArmToRedOkPanel",_PS)GodAnimalArmatureView=_RM"godAnimal.component.GodAnimalArmatureView"jinengjiesuoTX=
"common/jinengjiesuoTX"_B(_M,"loadRes",2723,"removeRes",2724,"parseArgs",5281)function updateValue(a)a.title:loadTexture(
string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_tupochenggong"))local b if a.skill_id then a.haveGift
=true a.isSkill=true local c=g.databaseManager.skillReader:getRowById(a.skill_id)a.iconQuality=ImageView:create()a.iconQuality:ignoreContentAdaptWithSize(
false)a.panel_skill:addChild(a.iconQuality)a._frame=g.util:getColorBgPathByQuality(5)a.iconQuality:loadTexture(a._frame)
a.iconQuality:setSize(CCSize(80,80))a.iconQuality:setAnchorPoint(ccp(0.5,0.5))a.iconQuality:setScale(0)a.imgSkill=
ImageView:create()a.imgSkill:ignoreContentAdaptWithSize(false)a.imgSkill:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,
c["icon"]))a.imgSkill:setSize(CCSize(80,80))a.iconQuality:addChild(a.imgSkill)a.imgSkill:setAnchorPoint(ccp(0.5,0.5))a.label_unlock:setText(
" ")a.label_des:setText(" ")a.des=c["desc"]else local d=a.arm:getDarkGoldGift()if d then a.haveGift=true local e=g.databaseManager.herogiftReader:getRowById(
d)a.label_unlock:setText(e["name"])a.label_des:setText(" ")a.des=e["des"]else a.haveGift=false a.panel_gift:setVisible(
false)end end a.labelName1:setColor(ccc3(0xff,0x8a,0x00))a.labelName2:setColor(ccc3(0xff,0x8a,0x00))a.labelName1:setText(
string.format(lang("translate_2303"),a.arm["darkGold_rank"]-1))a.labelName2:setText(string.format(lang("translate_2303"),
a.arm["darkGold_rank"]))a.attr_add={}for f=1,4 do local h=a[string.format("label_attrName%s",f)]local i=a[string.format(
"label_attrBefore%s",f)]local j=a[string.format("label_attrAfter%s",f)]local k=a[string.format("label_num%s",f)]local l=
a[string.format("image_point%s",f)]local m=a[string.format("image_add%s",f)]local n=a.attr_after[f]if n then local o=n[1]
local p=g.databaseManager.affixReader:getName(o)local q=a.attr_before[o]or 0 local r=n[2]h:setText(p)i:setText(q)j:setText(
r)k:setText(0)a.attr_add[f]=r-q l:setVisible(true)m:setVisible(true)else h:setText("")i:setText("")j:setText("")k:setText(
"")l:setVisible(false)m:setVisible(false)end end end _B(_M,"getSkillDes",6262,"getSkillValue",4143,"playEffect",7581,
"_creatImage",5418,"addArmatureFirst",6826,"addArmature",7525,"playSkillAction",7939,"getName",407,"close",2271)end)_R(
"game/modules/godAnimal/darkGold/GodAnimalDarkGoldPanel",function(...)module(...,_SM"armDarkGold.ArmDarkGoldPanel",_PS)
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"GodAnimalProxy=_RM"godAnimal.GodAnimalProxy"GodAnimalDarkGoldUtil=_RM
"godAnimal.darkGold.GodAnimalDarkGoldUtil"GodAnimalRedAndGoldItemSlot=_RM
"godAnimal.upRedAndGold.component.GodAnimalRedAndGoldItemSlot"GodAnimalArmatureView=_RM
"godAnimal.component.GodAnimalArmatureView"arm=nil function ctor(a,b,c)super.ctor(a)if type(c)~="table"then if a.abortCtor
then a:abortCtor()else a._closedDuringCtor=true end return end require"ui.BasePanel".ctor(a,b,c)a.arm=c[1]a.callback=c[2]
a._proxy=GodAnimalProxy:ins()a:loadRes()a:initLayout()a:initData()a:regNote()a:panelReady()end _B(_M,"initSlot",4160)
function getJsonName(a)return"UI_godAnimal_darkGold_main"end function getDarkGoldRankMax(a)local b=g.mainData.userdata.currentConfig.godAnimal_darkGold_number
return b[1],b[2]end function getDarkGoldUpReader(a)return g.databaseManager.godAnimalDarkGoldUpReader end _B(_M,
"getEffectPos",543)function updateCondition(a)if a.arm:isDarkGoldMax()then a._lb_gold_condition:setText(lang
"translate_2396")a._btn_darkGold:setVisible(false)elseif a.arm.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_GOLD then
a._lb_gold_condition:setText(lang"translate_2718")a._btn_darkGold:setVisible(false)else a._btn_darkGold:setVisible(true)
a._lb_gold_condition:setText""end end function updateAttrValue(a)if a.arm:isDarkGoldMax()then a:updateAttrLayer()a.label_attr_all:setText
""else local b,c=a.arm:getNextDarkGoldRankAndLevel()local d=a:getDarkGoldUpReader()local e,f=a:getDarkGoldRankMax()if b
>=e then a.label_level_after:setText(lang"ui_3892")elseif a.select_level==f then a.label_level_after:setText(string.format(
lang"translate_2307",a.arm.darkGold_rank+1,0))else a.label_level_after:setText(string.format(lang"translate_2307",b,a.select_level))
end local h=a.arm.darkGold_rank*f+a.select_level local i=h local j=d:getRowById(i)local k=j.darkGold_attrs_all or{}if
false and#k>0 then a.panel_attr_before:setVisible(false)a.panel_attr_after:setVisible(false)local l=lang"translate_1773"
l=string.format(lang"translate_2395",j.morale)..l local m=#k for n,o in pairs(k)do local p=g.databaseManager.affixReader:getName(
o[1])l=l..p..": "..o[2]if n<m then l=l.."\n"end end a.label_attr_all:setText(l)local q,r=a.arm:getDarkGoldRankAndLevel()
local s,t=GodAnimalDarkGoldUtil:getAttr(a.arm,q,r)a.attrMap_before=t local u,v=a.arm:getNextDarkGoldRankAndLevel()local
w=GodAnimalDarkGoldUtil:getAttr(a.arm,u,v)a.attrMap_after=w else a:updateAttrLayer()end end end function updateAttrLayer(
a)a.panel_attr_before:setVisible(true)a.label_attr_all:setText""local b,c=a.arm:getDarkGoldRankAndLevel()local d,e=
GodAnimalDarkGoldUtil:getAttr(a.arm,b,c)a.attrMap_before=e if a.arm:isDarkGoldMax()then a.label_level_after:setText" "a.panel_attr_after:setVisible(
false)a._panel:getUIByName"Image_jiantou1":setVisible(false)for f=1,5 do local h=d[f]if h then local i=h[1]local j=h[2]
local k local l if i~=9999999 then k=lang"translate_1060"..g.databaseManager.affixReader:getName(i)l=g.databaseManager.affixReader:getShowValue(
i,j)else k=lang"translate_2327"l=j end a["label_attr_name"..f]:setText(k)a["label_attr_before"..f]:setText(l)else a[
"label_attr_name"..f]:setText""a["label_attr_before"..f]:setText""end end return end a.panel_attr_after:setVisible(true)
local m=GodAnimalDarkGoldUtil:getAttr(a.arm,b,a.select_level)a.attrMap_after=m for n=1,5 do local o=m[n]local p=a._panel:getUIByName(
"Image_jiantou2_"..n)if o then local q=o[1]local r=o[2]local s if q==9999999 then a["label_attr_after"..n]:setText(r)a[
"label_attr_name"..n]:setText(lang"translate_2327")local t=e[q]if t then a["label_attr_before"..n]:setText(t)else a[
"label_attr_before"..n]:setText"0"end else s=g.databaseManager.affixReader:getShowValue(q,r)a["label_attr_after"..n]:setText(
s)local u=lang"translate_1060"..g.databaseManager.affixReader:getName(q)a["label_attr_name"..n]:setText(u)local v=e[q]if
v then local w=g.databaseManager.affixReader:getShowValue(q,v)a["label_attr_before"..n]:setText(w)else a[
"label_attr_before"..n]:setText"0"end end p:setVisible(true)else a["label_attr_name"..n]:setText""a["label_attr_before"
..n]:setText""a["label_attr_after"..n]:setText""p:setVisible(false)end end end function onPanelAttrTest(a,b)local c=g.mainData.userdata.currentConfig.godAnimal_darkGold_number
local d if c[1]==b then if a.arm:isDarkGoldMax()then d=a.arm.dbItem.darkGold_union else local e=g.itemFactory:getRecord(
a.arm.dbItem.darkGold_id)d=e.darkGold_union end end local f={b,a.arm.giftMap_darkGold[b]}return{rank=b,arm=a.arm,
darkGold_gift=f,darkGold_union=d}end function onButtonToDarkGold(a)a.attrMap_before_temp=a.attrMap_before a.attrMap_after_temp
=a.attrMap_after local b=function()a:updateValue()a:updateArmBg()a:updateCondition()if a.arm:isDarkGoldMax()then a._btn_darkGold:setVisible(
false)a._lb_name:setText(a.arm.dbItem.name)local b=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))
a._lb_name:setColor(b)local c=g.qualityColourConst.getQualityNameById(a.arm.dbItem.quality)a._lb_class:setText(string.format(
"%s",a.arm.dbItem.item_class))end end local c if a.is_level_up then c=function()a.select_level=a.arm.darkGold_level+1 a:playUpLevelEffect(
b)end else c=function()a.select_level=a.arm.darkGold_level+1 a:playUpRankEffect(function()a:showUpDarkGoldOkPanel()b()
end)end end if a._proxy:sendGodAnimalToDarkGold(a.arm,c)then a:setCanOperate(false)end end function getName(a)return g.panelNameConst.godAnimalDarkGoldPanel
end function updateMaterials(a)if a.arm:isDarkGoldMax()then a.panel_item1:setVisible(false)a.panel_item2:setVisible(
false)a._lb_copper:setVisible(false)a._img_copper:setVisible(false)return end local b=a.arm.dbItem.darkGold_cost local c,
d=a:getDarkGoldRankMax()local e=a.arm.darkGold_rank*d+a.select_level local f=false local h=a.arm.dbItem.darkGold_cost[e][
1]if h and h>0 then local i=ccc3(0xce,0xba,0xad)local j,k=h,a.arm.dbItem.darkGold_cost_num[e][1]a.slot_item1:addContent(
j)local l=g.mainData.bagData:getNumByTempId(j)if l<k then i=ccc3(0xdc,0x37,0x37)f=true end a.label_num1:setText(string.format(
"%s/%s",l,k))a.panel_item1:setVisible(true)a.label_num1:setVisible(true)a.label_num1:setColor(i)else a.panel_item1:setVisible(
false)a.label_num1:setVisible(false)end local m=a.arm.dbItem.darkGold_cost[e][2]if m and m>0 then local n=ccc3(0xce,0xba,
0xad)local o,p=m,a.arm.dbItem.darkGold_cost_num[e][2]a.slot_item2:addContent(o)local q=g.mainData.bagData:getNumByTempId(
o)if q<p then n=ccc3(0xdc,0x37,0x37)f=true end a.label_num2:setText(string.format("%s/%s",q,p))a.panel_item2:setVisible(
true)a.label_num2:setVisible(true)a.label_num2:setColor(n)else a.panel_item2:setVisible(false)a.label_num2:setVisible(
false)end local r=a.arm.dbItem.darkGold_cost_coin_num if r and r>0 then a._img_copper:setVisible(true)a._lb_copper:setVisible(
true)a._lb_copper:setText(r)else a._img_copper:setVisible(false)a._lb_copper:setVisible(false)end if f then a._btn_darkGold:setTitleText(
lang"ui_203")else a._btn_darkGold:setTitleText(lang"ui_1763")end end function onPanelIcon(a,b)local c,d=a:getDarkGoldRankMax()
local e=a.arm.darkGold_rank*d+a.select_level local f f=a.arm.dbItem.darkGold_cost[e][b]if f and f>0 then g.moduleManager.open(
g.panelNameConst.bagGuidePanel,{type="item",data=f})end end _B(_M,"getMasterLevel",9)function onPanelAttr(a,b)local c={b,
a.arm.giftMap_darkGold[b]}g.moduleManager.open(g.panelNameConst.godAnimalDarkGoldAttrPanel,{rank=b,arm=a.arm,
darkGold_gift=c})end function updateJieItem(a)if a.arm:isDarkGoldMax()then if a._amature and not tolua.isnull(a._amature)then a._amature:getAnimation():stop()
a._amature:removeFromParentAndCleanup(true)end a._amature=nil return end local b=a:getDarkGoldUpReader()local c,d=a:getDarkGoldRankMax()
local e=(a.arm.darkGold_rank)*d for f=1,d do local h=a["item_jie"..a.arm.darkGold_rank+1]local i=e+f local j=b:getRowById(
i)if f<=a.arm.darkGold_level then h:setImageBallGray(false,f)h:setData({},f)else local k=g.itemFactory:getRecord(a.arm.dbItem.prototype).quality
local l="darkGold_attrs_all"if k==5 then l="OdarkGold_attrs_all"elseif k==6 then l="RdarkGold_attrs_all"elseif k==7 then
l="GdarkGold_attrs_all"end if f==a.select_level then local m=j[l]h:setData(m,f,true)h:setImageBallGray(true,f)if a._amature and not tolua.isnull(a._amature)
then a._amature:getAnimation():stop()a._amature:removeFromParentAndCleanup(true)end a._amature=nil a._amature=UIEffectUtil:playArmature(
"anjinTX_dianliangtishi",nil,POSITION8[f],1,a["panel_rank"..a.arm.darkGold_rank+1],5)a._amature:setAnchorPoint(ccp(1,1))
a._amature:setRotation(f*45+90)else h:setData({},f)h:setImageBallGray(true,f)end end end end function addArmBg(a)a.godArmArmatrueView
=GodAnimalArmatureView:new()a.panel_arm:addChild(a.godArmArmatrueView,1)if a.arm.dbItem.lh_id then a.godArmArmatrueView:addLihui(
a.arm.dbItem.lh_id)else a.godArmArmatrueView:addArmature(a.arm.dbItem.motion_id)end a.godArmArmatrueView:setScale(1.1)
end function onButtonYulan(a)g.moduleManager.open(g.panelNameConst.godAnimalDarkGoldNewPanel,a.arm)end function
showUpDarkGoldOkPanel(a)local b={}b.arm=a.arm b.attr_before=a.attrMap_before_temp b.attr_after=a.attrMap_after_temp b.id_before
=a.arm.dbItem.before_darkGold or a.arm.dbItem.id b.callback=function()if not a.arm:isDarkGoldMax()then a:setCanOperate(
true)end end g.moduleManager.open(g.panelNameConst.godAnimalDarkGoldOkPanel,b)end function dispose(a)sendNotification(g.noteConst.GODANIMAL_BACK_UPDATE)
super.dispose(a)end end)_R("game/modules/godAnimal/darkGold/GodAnimalDarkGoldUtil",function(...)module(...,seeall(
"lib.Class"),_PS)function getAttr(a,b,c,d)local e=b["dbItem"]local f={}local h=g.mainData.userdata.currentConfig[
"godAnimal_darkGold_number"]if c==h[1]then d=0 end local i=c*(h[2])+d for j=1,i do local k=j local l=g.databaseManager.godAnimalDarkGoldUpReader:getRowById(
k)local m=g.itemFactory:getRecord(e.prototype)["quality"]local n="darkGold_attrs_all"if m==5 then n=
"OdarkGold_attrs_all"elseif m==6 then n="RdarkGold_attrs_all"elseif m==7 then n="GdarkGold_attrs_all"end a:_addValue(
9999999,l.morale,f)local o=l[n]or{}for p,q in pairs(o)do a:_addValue(q[1],q[2],f)end end local r={}for s,t in pairs(f)do
f[s]=math.floor(t)local u={}u[1]=s u[2]=math.floor(t)table.insert(r,u)end local v=function(a,b)return a[1]<b[1]end table.sort(
r,v)return r,f end _B(_M,"_addValue",2891)end)_R("game/modules/godAnimal/protection/GodAnimalProectionAttr",function(...)
module(...,_SU"BaseUI",_PS)AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"_B(_M,"ctor",152)function initLayout(a)
a.panel=g.baseJsonUI:new("UI_godanimal_protection_attrs_cell")a:addChild(a.panel)a.titlePanel=g.baseJsonUI:new(
"UI_godanimal_protection_title")a:addChild(a.titlePanel)local b=a.titlePanel:getSize()local c=a.panel:getSize()a:setSize(
CCSize(b.width,b.height+c.height))a.titlePanel:setPositionY(c.height)end function setInfo(a,b)a.height=0 local c={1,9,4,
5}local d={111,109,114,115}for e,f in pairs(c)do local h=g.databaseManager.affixReader:getName(f)local i="0"if b and(b[f]
or b[d[e]])then local j=b[f]or b[d[e]]i=g.databaseManager.affixReader:getShowValue(f,j)i=math.floor(i)end a:setLabel(e,h,
i)end end function setLabel(a,b,c,d)local e=a.panel:getUIByName(string.format("Label_attr%s",b))if string.len(c)>0 then
e:setText(c..":  "..d)else e:setText(" ")end end _B(_M,"createInstance",239)end)_R(
"game/modules/godAnimal/protection/GodAnimalProtectionCell",function(...)module(...,_SU"BaseListViewCell",_PS)
GodAnimalProtectionProxy=_RM"godAnimal.protection.GodAnimalProtectionProxy"GodAnimalArmatureView=_RM
"godAnimal.component.GodAnimalArmatureView"GodAnimalAdvanceStarView=_RM"godAnimal.component.GodAnimalAdvanceStarView"
TemplateItem=_RS"item.TemplateItem"function dispose(a)a._copy_id=nil a._proxy=nil a:removeNoter()a:removeLihui()super.dispose(
a)end _B(_M,"removeNoter",2,"addNoter",2)function removeLihui(a)if a._lihui_sprite then a._lihui_sprite:dispose()a._lihui_sprite:removeFromParentAndCleanup(
true)end a._lihui_sprite=nil if a._armature then a._armature:removeFromParentAndCleanup(true)end a._armature=nil end
function ctor(a)super.ctor(a)a._proxy=GodAnimalProtectionProxy:ins()a:initLayout()a:addNoter()end function initLayout(a)
a._panel=g.baseJsonUI:new("UI_godanimal_protection_equip_cell")a:addChild(a._panel)a:setSize(a._panel:getSize())a._panel:addEvent(
a:createTabEvent())a._panel:addTouchBeginSoundMap(a:createTabSound())a._img_title=a._panel:getUIByName(
"Image_defense_top")a._panel_god=a._panel:getUIByName("Panel_lh")a._lb_level=a._panel:getUIByName("Label_level")a._lb_name
=a._panel:getUIByName("Label_name_progress")a._lb_gold_name=a._panel:getUIByName("Label_gold7")for b=1,4 do a["_lb_att_"
..b.."_name"]=a._panel:getUIByName("Label_attr"..b.."_title")a["_lb_att_"..b.."_att"]=a._panel:getUIByName("Label_attr"
..b)g.util.addLabelStroke(a["_lb_att_"..b.."_name"])g.util.addLabelStroke(a["_lb_att_"..b.."_att"])a["_lb_gold_att_"..b
.."_name"]=a._panel:getUIByName("Label_goldattr"..b.."_title")a["_lb_gold_att_"..b.."_att"]=a._panel:getUIByName(
"Label_goldattr"..b)g.util.addLabelStroke(a["_lb_gold_att_"..b.."_name"])g.util.addLabelStroke(a["_lb_gold_att_"..b..
"_att"])end a._star_comp=GodAnimalAdvanceStarView:new()a._star_comp:regUI(a._panel:getUIByName("Panel_star"),0)a._panel:getUIByName(
"Panel_star"):setZOrder(1)g.util.addLabelStroke(a._lb_level)g.util.addLabelStroke(a._lb_name)a._panel_unlock=a._panel:getUIByName(
"Image_bg")local c=a._panel:getUIByName("Label_cost1_title")local d=a._panel:getUIByName("Label_cost2_title")a._lb_cost_1
=a._panel:getUIByName("Label_number1")a._lb_cost_2=a._panel:getUIByName("Label_number2")a._lb_lock_level=a._panel:getUIByName(
"Label_des_top")a._lb_lock_pos=a._panel:getUIByName("Label_des_befor")g.util.addLabelStroke(a._lb_cost_1)g.util.addLabelStroke(
a._lb_cost_2)g.util.addLabelStroke(c)g.util.addLabelStroke(d)g.util.addLabelStroke(a._lb_lock_level)g.util.addLabelStroke(
a._lb_lock_pos)a._img_lock=a._panel:getUIByName("Image_defense")a._lb_activate_des=a._panel:getUIByName("Label_des")a._lb_down_des
=a._panel:getUIByName("Label_des_bottom")g.util.addLabelStroke(a._lb_activate_des)g.util.addLabelStroke(a._lb_down_des)a._btn_add
=a._panel:getUIByName("Button_add1")a._effect_panel=a._panel:getUIByName("Panel_effect1")end _B(_M,"setData",3637)
function updateLayout(a)a:removeLihui()local b=a._data["record"]local c=b["image_type"]local d=g.resPathConst.PublicWordSource
..c[1]..".png"local e=g.resPathConst.PublicWordSource..c[2]..".png"a._img_lock:loadTexture(d)a._img_title:loadTexture(e)
a.item=a._proxy:getGodAnimalItemById(b["id"])a.is_lock=a._proxy:getIsLockById(b["id"])a._armature=g.uiEffectUtil:playArmature(
b["effect"],nil,ccp(0,0),1,a._effect_panel)if a.item then a._panel_god:setVisible(true)a._img_lock:setVisible(false)a._panel_unlock:setVisible(
false)a._btn_add:setVisible(false)a._lb_down_des:setText(" ")a._lihui_sprite=GodAnimalArmatureView:new()a._panel_god:addChild(
a._lihui_sprite,0)if(a.item["dbItem"]["lh_id"])then a._lihui_sprite:addLihui(a.item["dbItem"]["lh_id"])else a._lihui_sprite:addArmature(
a.item["dbItem"]["motion_id"])end a._lihui_sprite:setScale(0.6)a._lb_level:setText("LV."..a.item["reinforce_level"])if a.item[
"progress_level"]>0 then a._lb_name:setText(a.item["dbItem"]["name"].." +"..a.item["progress_level"])else a._lb_name:setText(
a.item["dbItem"]["name"])end a._star_comp:setStarNum(a.item.star_level)local f=b["attr_plus_pencent"]local h=b[
"grow_star"]local i={a._lb_att_1_name,a._lb_att_2_name,a._lb_att_3_name,a._lb_att_4_name}local j={a._lb_att_1_att,a._lb_att_2_att,
a._lb_att_3_att,a._lb_att_4_att}for k,l in pairs(i)do local m=j[k]local n=f[k]if n then local o=g.databaseManager.affixReader:getAffixNameById(
n[1])local p=h[a.item["star_level"]]or 0 p=p+n[2]local q=a.item.attrGetMap[n[1]]or 0 local r=q*p/10000 local s=0 if a.item.gold_rank
>0 or a.item.gold_level>0 then local t=a.item:getGoldAllAttr()local u=b["gold_add"]local v=t[n[1]]or 0 s=v*u/10000 end
local w=0 if a.item.darkGold_rank>0 or a.item.darkGold_level>0 then local x=a.item:getDarkGoldAllAttr()local y=b[
"darkGold_add"]local z=x[n[1]]or 0 w=z*y/10000 end local A=0 if a.item.purpleGold_rank>0 or a.item.purpleGold_level>0
then local B=a.item:getPurpleGoldAllAttr()local C=b["purpleGold_add"]local D=B[n[1]]or 0 A=D*C/10000 end local E=0 if a.item.colorGold_rank
>0 or a.item.colorGold_level>0 then local F=a.item:getColorGoldAllAttr()local G=b["colorGold_add"]local H=F[n[1]]or 0 E=
H*G/10000 end l:setText(""..o..":")m:setText(math.floor(r+s+w+A+E))else l:setText("")m:setText("")end end a._lb_lock_level:setText(
" ")a._lb_gold_name:setVisible(false)for I=1,4 do a["_lb_gold_att_"..I.."_name"]:setText("")a["_lb_gold_att_"..I.."_att"]:setText(
"")end else a._lb_activate_des:setText(b["un_lock_des"])a._img_lock:setVisible(true)if a.is_lock then a._panel_unlock:setVisible(
false)a._panel_god:setVisible(false)a._btn_add:setVisible(true)a._lb_down_des:setText(lang("translate_1284"))local J=g.mainData.heroFormationData:getGodAnimalData()
local K=0 for L,M in pairs(J)do if K<M["progress_level"]then K=M["progress_level"]end end if K<b["open_level"]then a._lb_lock_level:setText(
string.format(lang("translate_1285"),b["open_level"]))else a._lb_lock_level:setText(" ")end else a._panel_unlock:setVisible(
true)a._panel_god:setVisible(false)a._btn_add:setVisible(false)a._lb_down_des:setText(lang("ui_1961"))a._lb_lock_level:setText(
string.format(lang("translate_1285"),b["open_level"]))local N=b["open_cost"]local O={a._lb_cost_1,a._lb_cost_2}for P,Q
in pairs(O)do local R=a._panel:getUIByName(string.format("Label_cost%s_title",P))local S=a._panel:getUIByName(
"Image_icon"..P)local T=N[P]if T then local U=nil local V=1 if T[1]==g.priceTypeConst.ITEM then local W=TemplateItem:new(
T[2])local X=W:getDBTable()U=W.small_pic V=0.3 else U=g.priceIconFactory:getPriceIconPath(T[1],g.priceTypeConst.TYPE_1)V
=0.3 end Q:setText(T[3])R:setVisible(true)S:setVisible(true)S:loadTexture(U)S:setScale(V)else R:setVisible(false)S:setVisible(
false)Q:setText(" ")end end local Y=b["pre_id"]if Y then local Z=a._proxy:getIsLockById(Y)if Z then a._lb_lock_pos:setText(
" ")else local aa=g.databaseManager.godAnimalProtectionReader:getRowById(Y)a._lb_lock_pos:setText(lang("translate_1286")
..aa["des"])end else a._lb_lock_pos:setText(" ")end end end end function touchHandler(a)local b=a._data["record"][
"open_level"]local c=g.mainData.heroFormationData:getGodAnimalData()if a.item then g.moduleManager.open(g.panelNameConst.godAnimalMainPanel,{
item=a.item,type=1,choose_type=2,protection_id=a._data["record"]["id"]})elseif a.is_lock then local d=0 for e,f in pairs(
c)do if d<f["progress_level"]then d=f["progress_level"]end end if d<b then g.alertSuspend:showAlert(lang(
"translate_1287"))return end g.moduleManager.open(g.panelNameConst.godAnimalChoosePanel,{use_type=2,id=a._data["record"][
"id"]})else local h=a._data["record"]local i=h["pre_id"]local j=true if i then j=a._proxy:getIsLockById(i)end if j then
local k=0 for l,m in pairs(c)do if k<m["progress_level"]then k=m["progress_level"]end end if k<b then g.alertSuspend:showAlert(
lang("translate_1287"))return end local n=function()a._proxy:sendLockProtection(h,function()g.alertSuspend:showAlert(
lang("zyl_4"))AudioEngine.playEffectByID(428)end)end local o=""local p=h["open_cost"]local q=false for r,s in pairs(p)do
local t=""if s[1]==g.priceTypeConst.ITEM then local u=TemplateItem:new(s[2])local v=u:getDBTable()t=v["name"]local w=g.spendManager:checkItemIsEnoughByInfo(
s[1],s[3],true)if not w then return end else t=g.priceIconFactory:getNameByTable(s)local x=g.spendManager:checkIsEnoughByInfo(
s[1],s[3],true)if not x then return end end local y=string.format("@|<tp=1,c=ffffff,fs=24>%s@|<tp=1,c=ffc85c,fs=24>%s ",
s[3],t)o=o..y end local z=lang("translate_1288")..o..lang("translate_1289")local A={cancelCb=nil,sureCb=n,richText=z,
tip1=nil,tip2=nil,spendNum=0,title=lang("friend_20"),cancelBtnText=lang("friend_19"),sureBtnText=lang("friend_18")}g.moduleManager.open(
g.panelNameConst.spendGoldPanel,A)else local B=g.databaseManager.godAnimalProtectionReader:getRowById(i)g.alertSuspend:showAlert(
B["des"]..lang("ui_2028"))end end end function checkHandler(a)g.moduleManager.open(g.panelNameConst.godAnimalStarAddPanel,
a._data["record"]["id"])end function createTabEvent(a)local b={}b["Panel_touch1"]=function()a:touchHandler()end b[
"Button_check"]=function()a:checkHandler()end return b end function createTabSound(a)local b={}b["Panel_touch1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_check"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end end)_R(
"game/modules/godAnimal/protection/GodAnimalProtectionPanel",function(...)module(...,_SU"BasePanel",_PS)
GodAnimalProtectionProxy=_RM"godAnimal.protection.GodAnimalProtectionProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"GodAnimalProtectionCell=_RM"godAnimal.protection.GodAnimalProtectionCell"UIEffectUtil=_RU
"UIEffectUtil"FormationTipUtil=_RM"heroFormation.FormationTipUtil"GodAnimalProectionAttr=_RM
"godAnimal.protection.GodAnimalProectionAttr"GodAnimalUnion=_RM"godAnimal.protection.GodAnimalUnion"function dispose(a)a._proxy
=nil a:removeRes()a:removeNoter()if a._list_adapter_god then a._list_adapter_god:dispose()end a._list_adapter_god=nil
super.dispose(a)end function loadRes(a)local b=g.databaseManager.godAnimalProtectionReader:getAllIds()for c,d in pairs(b)
do local e=g.databaseManager.godAnimalProtectionReader:getRowById(d)g.assetManager:loadRes("common/"..e["effect"])end
end function removeRes(a)local b=g.databaseManager.godAnimalProtectionReader:getAllIds()for c,d in pairs(b)do local e=g.databaseManager.godAnimalProtectionReader:getRowById(
d)g.assetManager:removeRes("common/"..e["effect"])end end function removeNoter(a)removeNotification(g.noteConst.NOTE_PROTECTION_CHANGE,
a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end function addNoter(a)regNotification(g.noteConst.NOTE_PROTECTION_CHANGE,
a.updatePortection,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.updateRightInfo,a)end function ctor(a,b,c)super.ctor(
a)c=c or{}a.call_back=c["call_back"]a._proxy=GodAnimalProtectionProxy:ins()a._proxy:checkDataAvialable(function()a:dataReady()
end)end function dataReady(a)a:loadRes()a:initLayout()a:updateLayout()a:addNoter()end function initLayout(a)a._panel=g.baseJsonUI:new(
"UI_godanimal_protection")a:addWidget(a._panel)a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:createTabSound())
local b=a._panel:getUIByName("ListView_left")a._list_adapter_god=ListViewWithBaseCellAdapter:new()a._list_adapter_god:regUI(
b,GodAnimalProtectionCell,230,20)a._list_info=a._panel:getUIByName("ListView_right")end function updateLayout(a)a:updatePortection()
a:updateRightInfo()end function updatePortection(a)local b=a._proxy:getShowProection()a._list_adapter_god:resetData(b)
end function updateRightInfo(a)a._list_info:removeAllItems()a._list_info:setItemsMargin(10)local b=
GodAnimalProectionAttr:new()b:setInfo(a._proxy:getProtectionAttr())a._list_info:pushBackCustomItem(b)local c=g.mainData.heroFormationData:getGodAnimalData()
for d,e in pairs(c)do local f=GodAnimalUnion:new()f:setGodAnimalInfo(e)a._list_info:pushBackCustomItem(f)end end
function clickOutSideHandler(a)local b=a.call_back a:close()if b then b()end end _B(_M,"createEventTable",2599,
"createTabSound",1920)function upToTopLayer(a)a:updateLayout()local b=a._list_adapter_god:getCurrentScrollPercent()if b>
0 then a._list_adapter_god:jumpToPercent(b)end FormationTipUtil:showFcTip()end function getName(a)return g.panelNameConst.godAnimalProtectionPanel
end end)_R("game/modules/godAnimal/protection/GodAnimalProtectionProxy",function(...)module(...,_SC"BaseProxy",_PS)
FormationTipUtil=_RM"heroFormation.FormationTipUtil"BagConsts=_RM"bag.BagConst.BagConsts"_B(_M,"ins",951,"ctor",223,
"_moduleRequestMethodName",2,"_moduleRequestArgs",37,"essentialData",37,"parseData",36)function getShowProection(a)local
b=g.databaseManager.godAnimalProtectionReader:getAllIds()local c={}for d,e in ipairs(b)do c[d]={}c[d]["record"]=g.databaseManager.godAnimalProtectionReader:getRowById(
e)end return c end function getGodAnimalItemById(a,b)local c=g.mainData.heroFormationData:getProtectionGodAnimal()return
c[b]end function getIsLockById(a,b)local c=g.mainData.heroFormationData:getProtection()return c[b]end function
getProtectionAttr(a)return g.mainData.heroFormationData:getAttrProtectionAddallMap()end function sendLockProtection(a,b,
c)local d=b["id"]g.network:sendMsg(g.netConst.CS_GODANIAML_OPEN_PROTCTION,function(a,e)g.mainData.heroFormationData:setProtectionById(
d,0)for f,h in pairs(b["open_cost"])do g.spendManager:spendByInfo(h[1],h[3])end sendNotification(g.noteConst.NOTE_PROTECTION_CHANGE)
if c then c()end end,{d})end function sendAddProtection(a,b,c,d)if b and c then g.network:sendMsg(g.netConst.CS_GODANIAML_ADD_PROTCTION,
function(a,e)local f=g.mainData.heroFormationData:setProtectionGodAnimalById(c,b)sendNotification(g.noteConst.NOTE_PROTECTION_CHANGE)
if d then d()end FormationTipUtil:showFcTip()end,{c,b["id"]})end end function sendRemoveProtection(a,b,c)if b then if g.mainData.bagData:bagIsFullByBagType(
BagConsts.BAG_GOD_ANIMAL)then return end g.network:sendMsg(g.netConst.CS_GODANIAML_REMOVE_PROTCTION,function(a,d)g.mainData.heroFormationData:setProtectionGodAnimalById(
b,nil)g.mainData.heroFormationData:setProtectionById(b,0)sendNotification(g.noteConst.NOTE_PROTECTION_CHANGE)if c then c()
end FormationTipUtil:showFcTip()end,{b})end end end)_R("game/modules/godAnimal/protection/GodAnimalStarAddCell",function(
...)module(...,_SU"BaseListViewCell",_PS)GodAnimalProtectionProxy=_RM"godAnimal.protection.GodAnimalProtectionProxy"
GodAnimalAdvanceStarView=_RM"godAnimal.component.GodAnimalAdvanceStarView"_B(_M,"dispose",959)function ctor(a)super.ctor(
a)a._proxy=GodAnimalProtectionProxy:ins()a:initLayout()end function initLayout(a)a._panel=g.baseJsonUI:new(
"UI_godanimal_protection_star_check_cell")a:addChild(a._panel)a:setSize(a._panel:getSize())a._lb_att_1_att=a._panel:getUIByName(
"Label_attr1")a._lb_att_2_att=a._panel:getUIByName("Label_attr2")a._lb_att_3_att=a._panel:getUIByName("Label_attr3")a._lb_att_4_att
=a._panel:getUIByName("Label_attr4")g.util.addLabelStroke(a._lb_att_1_att)g.util.addLabelStroke(a._lb_att_2_att)g.util.addLabelStroke(
a._lb_att_3_att)g.util.addLabelStroke(a._lb_att_4_att)a._star_comp=GodAnimalAdvanceStarView:new()a._star_comp:regUI(a._panel:getUIByName(
"Panel_star"),0)end _B(_M,"setData",3637)function updateLayout(a)a._star_comp:setStarNum(a._data.star)local b=a._data[
"attr"]local c=a._data["add_value"]local d={a._lb_att_1_att,a._lb_att_2_att,a._lb_att_3_att,a._lb_att_4_att}for e,f in
pairs(d)do local h=b[e]if h then local i=g.databaseManager.affixReader:getAffixNameById(h[1])local j=h[2]+c local k=
" + "..j/100 .."%"f:setText(i..":"..k)else f:setText("")end end end end)_R(
"game/modules/godAnimal/protection/GodAnimalStarAddPanel",function(...)module(...,_SU"BasePanel",_PS)
GodAnimalProtectionProxy=_RM"godAnimal.protection.GodAnimalProtectionProxy"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"GodAnimalStarAddCell=_RM"godAnimal.protection.GodAnimalStarAddCell"function dispose(a)a._proxy
=nil a._protection_id=nil if a._list_adapter then a._list_adapter:dispose()end a._list_adapter=nil super.dispose(a)end
function ctor(a,b,c)super.ctor(a)a._protection_id=c a._proxy=GodAnimalProtectionProxy:ins()a:dataReady()end _B(_M,
"dataReady",1675)function initLayout(a)a._panel=g.baseJsonUI:new("UI_godanimal_protection_star_check")a:addWidget(a._panel)
local b=a._panel:getUIByName("ListView_star_list")a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(
b,GodAnimalStarAddCell,100,5)end function updateLayout(a)if a._protection_id then local b=g.databaseManager.godAnimalProtectionReader:getRowById(
a._protection_id)local c=b["attr_plus_pencent"]local d=b["grow_star"]local e={}local f=1 for h,i in pairs(d)do e[f]={}e[
f]["star"]=h e[f]["add_value"]=i e[f]["attr"]=c f=f+1 end a._list_adapter:resetData(e)end end _B(_M,"closeHandler",143,
"createEventTable",533,"createTabSound",533)function getName(a)return g.panelNameConst.godAnimalStarAddPanel end end)_R(
"game/modules/godAnimal/protection/GodAnimalUnion",function(...)module(...,_SU"BaseUI",_PS)HeroUtil=_RM"hero.HeroUtil"
GodAnimalProxy=_RM"godAnimal.GodAnimalProxy"GodAnimalUnionItem=_RM"godAnimal.protection.GodAnimalUnionItem"ITEM_TYPE=1
LABEL_TYPE=2 function ctor(a,b)a._type=b or ITEM_TYPE a:initLayout()end function initLayout(a)if a._type==ITEM_TYPE then
a.titlePanel=g.baseJsonUI:new("UI_godanimal_protection_title")a:addChild(a.titlePanel)local b=a.titlePanel:getUIByName(
"Label_1")b:setText(lang("translate_1281"))a.height=a.titlePanel:getSize().height a._container=Layout:create()a:addChild(
a._container)else a.panel=g.baseJsonUI:new("UI_heroDetail_skill")a:addChild(a.panel)a.titlePanel=a.panel:getUIByName(
"Panel_4")a._titleLbl=a.panel:getUIByName("Label_title")a._titleLbl:setText(lang("hero_attr_title_union"))a._container=a.panel:getUIByName(
"Panel_container")a.image_title=a.panel:getUIByName("Image_title")a.image_title:loadTexture(g.resPathConst.PublicWordSource
.."public_word_jiban.png")end end function setRecord(a,b)a.record=b if a._type==ITEM_TYPE then a:setUnion()else a:setUnionUseLabel(
false)end end function setGodAnimalInfo(a,b)a.godanimalInfo=b a.record=b["dbItem"]if a._type==ITEM_TYPE then a:setUnion()
else a:setUnionUseLabel(true)end end function creatGodAnimalUnionItem(a)return GodAnimalUnionItem:new()end _B(_M,
"addGodAnimalUnionItem",2185,"getColor",4515,"creatLabelName",4894,"creatLabelDes",7389)function setUnionUseLabel(a,b)a._container:removeAllChildrenWithCleanup(
true)local c=0 local d=a:getUnionGodAnimalList(a.record)if(#d==0)then local e=Label:create()e:setColor(ccc3(0xec,0xd7,
0xb7))e:setFontSize(22)e:setAnchorPoint(ccp(0.5,1))a._container:addChild(e)e:setText(lang("translate_1282"))c=c+35 e:setPosition(
ccp(225,c))c=c+20 a.titlePanel:setPositionY(c)local f=10 local g,h=a.titlePanel:getSize().width,c+a.titlePanel:getSize().height
a:setSize(CCSize(g,h+f))return end for i=1,#d do local j=d[i]local k=false local l=nil if(b)then if a.godanimalInfo then
l=a.godanimalInfo.formationBind end k=a:getGodAnimalUnionState(j,l)end local m,n=a:getColor(k)local o=a:creatLabelName(n,
j["name"])a._container:addChild(o)local p=a:creatLabelDes(m,j["des"],j["des_name"])a._container:addChild(p)c=c+p:getTextHeight()
+10 o:setPosition(ccp(15,c))p:setPosition(ccp(135,c))end c=c+3 a.titlePanel:setPositionY(c)local q=10 local r,s=a.titlePanel:getSize().width,
c+a.titlePanel:getSize().height a:setSize(CCSize(r,s+q))end function setUnion(a)a._container:removeAllChildrenWithCleanup(
true)local b=0 local c=40 local d=190 local e=nil local f=nil local g=a:getUnionGodAnimalList(a.record)for h=1,#g do
local i=a:creatGodAnimalUnionItem()local j=g[h]i:setRecord(j)local k=nil if a.godanimalInfo then k=a.godanimalInfo.formationBind
end i:setState(a:getGodAnimalUnionState(j,k))a:addGodAnimalUnionItem(i,b)b=b+d end b=b+3 a.titlePanel:setPositionY(b)
local l=10 local m,n=a.titlePanel:getSize().width,b+a.titlePanel:getSize().height a:setSize(CCSize(m,n+l))end function
getGodAnimalUnionState(a,b,c)return HeroUtil:getGodAnimalUnionState(b,c)end function getUnionGodAnimalList(a,b)local c={}
for d,e in ipairs(b["union_godanimal_id"])do local f=g.databaseManager.godAnimalUnionReader:getRowById(e)table.insert(c,
f)end table.sort(c,a.sortUnionArm)return c end _B(_M,"sortUnionArm",5971,"createInstance",239)end)_R(
"game/modules/godAnimal/protection/GodAnimalUnionItem",function(...)module(...,_SU"BaseUI",_PS)AttrCalculateUtil=_RM
"heroFormation.AttrCalculateUtil"_B(_M,"dispose",224,"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_godanimal_protection_union_cell")a:addChild(a.panel)a:setSize(a.panel:getSize())a._lb_des=a.panel:getUIByName(
"Label_attrs")end function setRecord(a,b)a:removeItems()local c=b["des"]local d=b["des_name"]c=string.gsub(c,"%[name%]",
d)a._lb_des:setText(c)a.items={}local e=b["use_ids"]for f,h in pairs(e)do local i=a.panel:getUIByName("Panel_union"..f)
local j=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,h,1,g.priceTypeConst.TYPE_3,true,g.priceTypeConst.TIPS_TYPE_CLICK,
true,true)i:addChild(j)table.insert(a.items,j)end end function setState(a,b)if a.items then for c,d in pairs(a.items)do
if b then g.util:shader(d,0,true)else g.util:shader(d,1,true)end end if b then g.util:shader(a._lb_des,0,true)else g.util:shader(
a._lb_des,1,true)end end end function removeItems(a)if a.items then for b,c in pairs(a.items)do c:removeFromParentAndCleanup(
true)end end a.items=nil end _B(_M,"createInstance",239)end)_R(
"game/modules/godAnimal/purpleGold/GodAnimalPurpleGoldAttrItemAttr",function(...)module(...,_SU"BaseUI",_PS)
GodAnimalPurpleGoldUtil=_RM"godAnimal.purpleGold.GodAnimalPurpleGoldUtil"_B(_M,"ctor",152)function initLayout(a)a.panel=
g.baseJsonUI:new("UI_godanimal_purpleGold_attr")a:addChild(a.panel)a:setSize(a.panel:getSize())end function setData(a,b)
local c=a.panel:getSize()a.data=b a.panel:getUIByName("Label_layer_before"):setText(string.format(lang("translate_1776"),
b["rank"]-1))a.panel:getUIByName("Label_layer_after"):setText(string.format(lang("translate_1776"),b["rank"]))local d,e=
GodAnimalPurpleGoldUtil:getAttr(b.arm,b["rank"]-1,0)local f=GodAnimalPurpleGoldUtil:getAttr(b.arm,b["rank"],0)for h=1,5
do local i=f[h]local j=a.panel:getUIByName("Image_jiantou"..h+2)local k=a.panel:getUIByName("Label_attr_name"..h)local l
=a.panel:getUIByName("Label_attr_before"..h)local m=a.panel:getUIByName("Label_attr_after"..h)if i then local n=i[1]
local o=i[2]local p if n==9999999 then p=lang("translate_2327")else p=g.databaseManager.affixReader:getName(n)end k:setText(
p)l:setText(e[n]or 0)m:setText(o)j:setVisible(true)else k:setText("")l:setText("")m:setText("")j:setVisible(false)end
end end _B(_M,"createInstance",239)end)_R("game/modules/godAnimal/purpleGold/GodAnimalPurpleGoldAttrItemCost",function(
...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_godanimal_purpleGold_attr2")a:addChild(a.panel)a:setSize(a.panel:getSize())for b=1,8 do a["_lblLevel"..b]=a.panel:getUIByName(
"Label_attr_name"..b)a["_lblItemName"..b]=a.panel:getUIByName("Label_attr_before"..b)a["_lblNum"..b]=a.panel:getUIByName(
"Label_attr_after"..b)end a._lblItemName9=a.panel:getUIByName("Label_attr_before9")a._lblNum9=a.panel:getUIByName(
"Label_attr_afte9")end function setData(a,b)local c=a.panel:getSize()a.data=b a.arm=b.arm a.rank=b.rank-1 for d=1,8 do
local e=a.arm.dbItem local f=a.rank if d==8 then f=f+1 end a["_lblLevel"..d]:setText(string.format(lang("translate_2457"),
f,d%8))if e.purpleGold_cost_num[a.rank*8+d][1]then a["_lblItemName"..d]:setText(g.itemFactory:getRecord(e.purpleGold_cost_item[
a.rank*8+d][1]).name)a["_lblNum"..d]:setText("×"..e.purpleGold_cost_num[a.rank*8+d][1])end end if a.arm.dbItem.purpleGold_cost_num[
a.rank*8+8][2]>0 then a["_lblItemName9"]:setText(g.itemFactory:getRecord(a.arm.dbItem.purpleGold_cost_item[a.rank*8+8][2]).name)
a["_lblNum9"]:setText("×"..a.arm.dbItem.purpleGold_cost_num[a.rank*8+8][2])else a["_lblItemName9"]:setText("")a[
"_lblNum9"]:setText("")end end _B(_M,"createInstance",239)end)_R(
"game/modules/godAnimal/purpleGold/GodAnimalPurpleGoldAttrPanel",function(...)module(...,_SU"BasePanel",_PS)
ArmPurpleGoldAttrItemGift=_RM"armPurpleGold.component.ArmPurpleGoldAttrItemGift"GodAnimalPurpleGoldAttrItemAttr=_RM
"godAnimal.purpleGold.GodAnimalPurpleGoldAttrItemAttr"GodAnimalPurpleGoldAttrItemCost=_RM
"godAnimal.purpleGold.GodAnimalPurpleGoldAttrItemCost"ArmConst=_RC"ArmConst"TabButtonList=_RU"TabButtonList"_B(_M,"ctor",
4225)function initLayout(a)a.panel=g.baseJsonUI:new("UI_godanimal_purpleGold_data")a:addWidget(a.panel)a.listView=a.panel:getUIByName(
"ListView_tupodesc")a._btnAttr=a.panel:getUIByName("Button_shuxing")a._btnCost=a.panel:getUIByName("Button_xiaohao")
local b=a.panel:getUIByName("Label_title")b:setText(lang("translate_2159"))end function _onAttr(a)a.listView:removeAllItems()
local b=GodAnimalPurpleGoldAttrItemAttr:new()b:setData(a.args)a.listView:pushBackCustomItem(b)if a.args[
"purpleGold_gift"]and a.args["purpleGold_gift"][2]then local c=ArmPurpleGoldAttrItemGift:new()c:setData({a.args[
"purpleGold_gift"]})a.listView:pushBackCustomItem(c)end end function _onCost(a)a.listView:removeAllItems()local b=a.args.arm
local c=GodAnimalPurpleGoldAttrItemCost:new()c:setData(a.args)a.listView:pushBackCustomItem(c)end _B(_M,"_initButtons",
7508)function getName(a)return g.panelNameConst.godAnimalPurpleGoldAttrPanel end end)_R(
"game/modules/godAnimal/purpleGold/GodAnimalPurpleGoldChangeRoutePanel",function(...)module(...,_SU"BasePanel",_PS)
ArmPurpleGoldConst=_RM"armPurpleGold.ArmPurpleGoldConst"_B(_M,"ctor",5480)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_godanimal_purpleGold_selecttips")a:addWidget(a.panel)a.labelDes=a.panel:getUIByName("Label_des")a.labelGold=a.panel:getUIByName(
"Label_goldNum")a.panelCost=a.panel:getUIByName("Panel_show")a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(
a:createTabSound())end _B(_M,"createEventTable",4189,"onConfirm",1776,"createTabSound",3341)function getName(a)return g.panelNameConst.godAnimalPurpleGoldChangeRoutePanel
end _B(_M,"dispose",224)function initDes(a)if not a.route then return end if a.arm.route>0 then local b=lang(
"translate_3107")local c=ArmPurpleGoldConst["NAME_BROCHURE_ROUTE_"..a.arm.route]local d=ArmPurpleGoldConst[
"NAME_BROCHURE_ROUTE_"..a.route]a.labelDes:setText(string.format(b,c,d))local e=a.arm.dbItem.item_transfer_cost[1][2]a.labelGold:setText(
e)a.panelCost:setVisible(true)else local f=lang("translate_2822")local g=ArmPurpleGoldConst["NAME_BROCHURE_ROUTE_"..a.route]
a.labelDes:setText(string.format(f,g))a.panelCost:setVisible(false)end end end)_R(
"game/modules/godAnimal/purpleGold/GodAnimalPurpleGoldNewPanel",function(...)module(...,_SU"BasePanel",_PS)
ArmPurpleGoldAttrItemGift=_RM"armPurpleGold.component.ArmPurpleGoldAttrItemGift"ArmGoldAttrItemGift=_RM
"armGold.component.ArmGoldAttrItemGift"ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"BaseItemBigIcon=_RS
"itemIcon.BaseItemBigIcon"ArmConst=_RC"ArmConst"GodAnimalArmatureView=_RM"godAnimal.component.GodAnimalArmatureView"
ArmFragmentDetailCell=_RU"itemsTipsUI.armFragment.components.ArmFragmentDetailCell"ArmDetailSuitCell=_RU
"itemsTipsUI.arm.components.ArmDetailSuitCell"ArmDetailInfoCell=_RU"itemsTipsUI.arm.components.ArmDetailInfoCell"
ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"ArmStarMasterCell=_RU
"itemsTipsUI.arm.components.ArmStarMasterCell"ArmStarGiftCell=_RU"itemsTipsUI.arm.components.ArmStarGiftCell"
TreasureGiftPanel=_RU"itemsTipsUI.arm.components.TreasureGiftPanel"GodAnimalGoldItemSkill=_RM
"godAnimal.upRedAndGold.component.GodAnimalGoldItemSkill"TemplateItem=_RS"item.TemplateItem"_B(_M,"dispose",3912,"ctor",
3758)function initLayout(a)a.panel=g.baseJsonUI:new("UI_godanimal_purpleGold_preview")a.panel:getUIByName("Panel_2"):setTouchEnabled(
false)a.panel:getUIByName("Image_bg2"):setTouchEnabled(true)a:addWidget(a.panel)a._lb_name=a.panel:getUIByName(
"Label_heroname")a._lb_pinji=a.panel:getUIByName("Label_pinji")a.listView=a.panel:getUIByName("ListView_newhero_des")a._panel_arm
=a.panel:getUIByName("Panel_hero")local b=lang("ui_3400")local c=a.panel:getUIByName("Label_title")c:setText(b)local d=
""local e=0 local f=nil if a.arm:isPurpleGoldMax()then d=a.arm["dbItem"]["name"]f=a.arm["dbItem"]["id"]e=a.arm["dbItem"].item_class
else local h=a.arm["dbItem"]["after_purpleGold"]local i=g.itemFactory:getRecord(h)d=i["name"]f=i["id"]e=i.item_class end
a._lb_name:setText(d)a._lb_pinji:setText(e)local j=ccc3(g.qualityColourConst.getColourByQualityId(8))a._lb_name:setColor(
j)a:addArmIcon(f)if ArmConst.isArm(a.arm.type)then a:initArmAttr(f)else if a.arm["dbItem"]["purpleGold_gift"..a.arm.route]
and#a.arm["dbItem"]["purpleGold_gift"..a.arm.route]>0 then local k=ArmPurpleGoldAttrItemGift:new()k:setData(a.arm[
"dbItem"]["purpleGold_gift"..a.arm.route])a.listView:pushBackCustomItem(k)end local l=a.arm.dbItem.purpleGold_skill if l
then local m=GodAnimalGoldItemSkill:new()m:setData({l})a.listView:pushBackCustomItem(m)end local n=ArmJiBanPanel:new()
local o=lang("ui_226")if(ArmConst.isAwake(a.arm.type))then o=lang("arm_17")local p=a.arm["dbItem"]["purpleGold_union"]n:setData(
p,o)a.listView:pushBackCustomItem(n)elseif(ArmConst.isTreasure(a.arm.type))then o=lang("translate_642")local q={}if a.arm:isPurpleGoldMax()
then gold_union=a.arm["dbItem"]["purpleGold_union"]else local r=g.itemFactory:getRecord(a.arm["dbItem"]["purpleGold_id"])
gold_union=r["purpleGold_union"]end n:setData(gold_union,o)a.listView:pushBackCustomItem(n)elseif ArmConst.isGodArm(a.arm.type)
then o=lang("translate_2498")local s={}if a.arm:isPurpleGoldMax()then gold_union=a.arm["dbItem"]["union_hero"]else local
t=g.itemFactory:getRecord(a.arm["dbItem"]["purpleGold_id"])gold_union=t["union_hero"]end n:setData(gold_union,o)a.listView:pushBackCustomItem(
n)elseif ArmConst.isArm(a.arm.type)then o=lang("translate_643")local u={}if a.arm:isPurpleGoldMax()then gold_union=a.arm[
"dbItem"]["union_hero"]else local v=g.itemFactory:getRecord(a.arm["dbItem"]["purpleGold_id"])gold_union=v["union_hero"]
end n:setData(gold_union,o)a.listView:pushBackCustomItem(n)end end end _B(_M,"addArmIcon",6446)function initArmAttr(a,b)
local c=g.itemFactory:getRecord(b)local d=ArmFragmentDetailCell:new()d:setData(c["base_ids"])a.listView:pushBackCustomItem(
d)local e=ArmFragmentDetailCell:new()e:setData(c["grow_ids"],lang("zyl_bag_33"))a.listView:pushBackCustomItem(e)if c.suit_id
then local f=c["suit_id"]local h=g.databaseManager.suitReader:getRowById(f)local i=ArmDetailSuitCell:new()local j,k=a:getSuitAttr(
b)i:setData(j,h.suit_items,k,4)a.listView:pushBackCustomItem(i)end if#c.strength_gift>0 then local l=TreasureGiftPanel:new()
local m=c.strength_gift[#c.strength_gift][1]l:setData(c.strength_gift,lang("zyl_bag_34"),m,lang("zyl_bag_40"))a.listView:pushBackCustomItem(
l)end if#c.advanced_gift>0 then local n=TreasureGiftPanel:new()local o=c.advanced_gift[#c.advanced_gift][1]n:setData(c.advanced_gift,
lang("zyl_bag_35"),o,lang("zyl_bag_38"))a.listView:pushBackCustomItem(n)end if(ArmConst.isArm(c["type"])and c["quality"]
>=6)then local p=c.star_gift[#c.star_gift][1]local q=ArmStarGiftCell:new()q:setData(c,p)a.listView:pushBackCustomItem(q)
end local r=c.gold_gift if(r and#r>0)then local s=r[#r][1]local t=ArmGoldAttrItemGift:new()t:setData(r,s)a.listView:pushBackCustomItem(
t)end local u=c.purpleGold_gift if(u and#u>0)then local v=u[#u][1]local w=ArmPurpleGoldAttrItemGift:new()w:setData(u,v)a.listView:pushBackCustomItem(
w)end if(ArmConst.isArm(c["type"])and c["quality"]>=6)then local x=ArmStarMasterCell:new()x:setData(nil,5)a.listView:pushBackCustomItem(
x)end local y=ArmDetailInfoCell:new()y:setData(c.des or"")a.listView:pushBackCustomItem(y)end _B(_M,"getSuitAttr",7221)
function getName(a)return g.panelNameConst.godAnimalPurpleGoldNewPanel end end)_R(
"game/modules/godAnimal/purpleGold/GodAnimalPurpleGoldOkPanel",function(...)module(...,_SM"armRed.ArmToRedOkPanel",_PS)
GodAnimalArmatureView=_RM"godAnimal.component.GodAnimalArmatureView"jinengjiesuoTX="common/jinengjiesuoTX"_B(_M,
"loadRes",2723,"removeRes",2724,"parseArgs",5281)function updateValue(a)a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,
"word/public_word_tupochenggong"))local b if a.skill_id then a.haveGift=true a.isSkill=true local c=g.databaseManager.skillReader:getRowById(
a.skill_id)a.iconQuality=ImageView:create()a.iconQuality:ignoreContentAdaptWithSize(false)a.panel_skill:addChild(a.iconQuality)
a._frame=g.util:getColorBgPathByQuality(5)a.iconQuality:loadTexture(a._frame)a.iconQuality:setSize(CCSize(80,80))a.iconQuality:setAnchorPoint(
ccp(0.5,0.5))a.iconQuality:setScale(0)a.imgSkill=ImageView:create()a.imgSkill:ignoreContentAdaptWithSize(false)a.imgSkill:loadTexture(
string.format("%s%s.png",g.resPathConst.Icon,c["icon"]))a.imgSkill:setSize(CCSize(80,80))a.iconQuality:addChild(a.imgSkill)
a.imgSkill:setAnchorPoint(ccp(0.5,0.5))a.label_unlock:setText(" ")a.label_des:setText(" ")a.des=c["desc"]else local d=a.arm:getDarkGoldGift()
if d then a.haveGift=true local e=g.databaseManager.herogiftReader:getRowById(d)a.label_unlock:setText(e["name"])a.label_des:setText(
" ")a.des=e["des"]else a.haveGift=false a.panel_gift:setVisible(false)end end a.labelName1:setColor(ccc3(0xff,0x8a,0x00))
a.labelName2:setColor(ccc3(0xff,0x8a,0x00))a.labelName1:setText(string.format(lang("translate_2702"),a.arm[
"purpleGold_rank"]-1))a.labelName2:setText(string.format(lang("translate_2702"),a.arm["purpleGold_rank"]))a.attr_add={}
for f=1,4 do local h=a[string.format("label_attrName%s",f)]local i=a[string.format("label_attrBefore%s",f)]local j=a[
string.format("label_attrAfter%s",f)]local k=a[string.format("label_num%s",f)]local l=a[string.format("image_point%s",f)]
local m=a[string.format("image_add%s",f)]local n=a.attr_after[f]if n then local o=n[1]local p=g.databaseManager.affixReader:getName(
o)local q=a.attr_before[o]or 0 local r=n[2]h:setText(p)i:setText(q)j:setText(r)k:setText(0)a.attr_add[f]=r-q l:setVisible(
true)m:setVisible(true)else h:setText("")i:setText("")j:setText("")k:setText("")l:setVisible(false)m:setVisible(false)
end end end _B(_M,"getSkillDes",6262,"getSkillValue",4143,"playEffect",7581,"_creatImage",5418,"addArmatureFirst",6826,
"addArmature",7525,"playSkillAction",7939,"getName",407,"close",2271)end)_R(
"game/modules/godAnimal/purpleGold/GodAnimalPurpleGoldPanel",function(...)module(...,_SU"BasePanel",_PS)ResourcesUI=_RM
"uiModule.ResourcesFreeCombineUI"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"GodAnimalPurpleDarkGoldUtil=_RM
"godAnimal.purpleGold.GodAnimalPurpleGoldUtil"HeroProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"
GodAnimalProxy=_RM"godAnimal.GodAnimalProxy"FormationTipUtil=_RM"heroFormation.FormationTipUtil"UIEffectUtil=_RU
"UIEffectUtil"HeroPurpleGoldJieItem=_RM"heroPurpleGold.HeroPurpleGoldJieItem"ArmPurpleGoldConst=_RM
"armPurpleGold.ArmPurpleGoldConst"POSITION8={ccp(63.88,65.67),ccp(65.24,69.60),ccp(71.68,70.04),ccp(73.91,68.74),ccp(
74.64,62.07),ccp(70.63,61.19),ccp(67.52,60.87),ccp(64.93,61.31),}POSITION_BURST8={ccp(47,55),ccp(65,109),ccp(41,91),ccp(
34,73),ccp(85,48),ccp(108,64),ccp(99,92),ccp(74,66)}function getJsonName(a)return"UI_godanimal_purpleGold_main"end
function dispose(a)a:removeNote()a:removeRes()if a._spine_bg then a._spine_bg:dispose()end a._spine_bg=nil a.select_level
=nil a.is_level_up=nil a:removeLihuiSprite()AudioEngine.setMusicVolume(1)if a.callback then a.callback()end
sendNotification(g.noteConst.GODANIMAL_BACK_UPDATE)super.dispose(a)end _B(_M,"regNote",1430,"removeNote",841)function
loadRes(a)g.assetManager:loadRes("common/zijin_baoshiTX")g.assetManager:loadRes("common/zijin_xuanwoTX")g.assetManager:loadRes(
"common/zijinpingTX_yan")g.assetManager:loadRes("common/zijin_mowangTX1")g.assetManager:loadRes(
"common/anjinTX_dianliang2")g.assetManager:loadRes("common/anjinTX_dianliang1")g.assetManager:loadRes("common/fushi_xin")
end function removeRes(a)g.assetManager:removeRes("common/zijin_baoshiTX")g.assetManager:removeRes(
"common/zijin_xuanwoTX")g.assetManager:removeRes("common/zijinpingTX_yan")g.assetManager:removeRes(
"common/zijin_mowangTX1")g.assetManager:removeRes("common/anjinTX_dianliang2")g.assetManager:removeRes(
"common/anjinTX_dianliang1")g.assetManager:removeRes("common/fushi_xin")end _B(_M,"removeLihuiSprite",4490)function ctor(
a,b,c)super.ctor(a,b,c)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return
end a._proxy=GodAnimalProxy:ins()a:regNote()a:loadRes()a.arm=c[1]a.callback=c[2]or a.callback a:initLayout()a:initBottle()
a:hideUI()a:panelReady()AudioEngine.setMusicVolume(0.35)end function initLayout(a)a._panel=g.baseJsonUI:new(a:getJsonName())
a:addWidget(a._panel)a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:createTabSound())a.panel_arm
=a._panel:getUIByName("Panel_wujianglihui")a._lb_heroname=a._panel:getUIByName("Label_heroname")a._btn_complete=a._panel:getUIByName(
"Button_achievement_finish")a._btn_complete:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a._btn_complete:setVisible(
false)a._btn_type=a._panel:getUIByName("Button_type")a._btn_type:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.label_num1
=a._panel:getUIByName("Label_num1")a.label_num2=a._panel:getUIByName("Label_num2")a.panel_item1=a._panel:getUIByName(
"Panel_item1")a.panel_item2=a._panel:getUIByName("Panel_item2")a.panel_item3=a._panel:getUIByName("Panel_item3")a.image_itemBg
=a._panel:getUIByName("Image_item_bg")a.label_level_before=a._panel:getUIByName("Label_level_before")a.label_level_after
=a._panel:getUIByName("Label_level_after")a.label_gold_condition=a._panel:getUIByName("Label_tipe")a.panel_gold_gift=a._panel:getUIByName(
"Panel_awake_gift")a.label_gift_name=a._panel:getUIByName("Label_gift_name")a.label_gift_des=a._panel:getUIByName(
"Label_gift_des")a.panel_attr_after=a._panel:getUIByName("Panel_attr_after")a.panel_attr_before=a._panel:getUIByName(
"Panel_attr_befor")a.label_attr_all=a._panel:getUIByName("Label_attrs_all")a.img_bottleEnd=a._panel:getUIByName(
"Image_bottleend")a.label_bottle=a._panel:getUIByName("Label_exp")a.label_bottle:setVisible(false)a.label_num3=a._panel:getUIByName(
"Label_num3")a._lb_copper=a._panel:getUIByName("Label_num4")a._img_copper=a._panel:getUIByName("Image_coin")a.panel_bottle
=a._panel:getUIByName("Image_panel")a.button_back=a._panel:getUIByName("Button_back")a.imgType=a._panel:getUIByName(
"Image_typenow")a._lb_class=a._panel:getUIByName("Label_pinji")for b=1,5 do a["label_attr_name"..b]=a._panel:getUIByName(
"Label_attr_name"..b)a["label_attr_before"..b]=a._panel:getUIByName("Label_attr_before"..b)a["label_attr_after"..b]=a._panel:getUIByName(
"Label_attr_after"..b)end for c=1,3 do a._panel:getUIByName("Image_stone"..c):setVisible(false)a["panel_rank"..c]=a._panel:getUIByName(
"Panel_effect"..c)a["image_rankBg"..c]=UIEffectUtil:playArmature("zijin_xuanwoTX",nil,ccp(74,70),1,a["panel_rank"..c],0,
nil,nil,0.8)a["image_rankBg2"..c]=a._panel:getUIByName("Image_heartbg2_stone"..c)a["image_rankBg3"..c]=a._panel:getUIByName(
"Image_heartbg3_stone"..c)a["image_rank"..c]=UIEffectUtil:playArmature("fushi_xin",nil,ccp(74,70),1,a["panel_rank"..c],0,
nil,nil,0.9)end for d=1,a.arm["purpleGold_rank"]do local e=a["panel_rank"..d]UIEffectUtil:playArmature("zijin_baoshiTX",
nil,ccp(74,75),1,e,0,nil,nil,0.9)end end _B(_M,"initBottle",6960,"setSmokeScale",3731,"updateSmoke",7211)function hideUI(
a)a.select_level=a.arm["purpleGold_level"]+1 a:initSlot()a:initJieItem()a:updateMaterials()a:updateValue()a:updateJieItem()
end function reOpen(a)a:updateMaterials()a:updateValue()a:updateJieItem()end function showFinished(a)super.showFinished(
a)a:addArmBg()a:addMoWangTX(a)end function initJieItem(a)for b=1,3 do local c=HeroPurpleGoldJieItem:new()a["panel_rank"
..b]:addChild(c,0)local d=a["panel_rank"..b]:getSize()c:setAnchorPoint(ccp(0.5,0.5))c:setPosition(ccp(d.width/2,d.height
/2))c:setScale(0.8)a["item_jie"..b]=c end end function initSlot(a)for b=1,3 do local c=HeroProgressItemSlot:new()c:regUi(
a["panel_item"..b])a["slot_item"..b]=c end end _B(_M,"addArmBg",5300)function addMoWangTX(a)UIEffectUtil:delayDoCallback(
a.panel_arm,60*5,function()local b,c=a.arm:getPurpleGoldRankAndLevel()local d=b+1 if d>3 then d=3 end UIEffectUtil:playArmature(
"zijin_mowangTX1","zijin_mowangTX"..d,ccp(0,200),1,a.panel_arm,1,function()local function b()UIEffectUtil:delayDoCallback(
a.panel_arm,60*15,function()local c,d=a.arm:getPurpleGoldRankAndLevel()local e=c+1 if e>3 then e=3 end UIEffectUtil:playArmature(
"zijin_mowangTX1","zijin_mowangTX"..e,ccp(0,200),1,a.panel_arm,1,b)AudioEngine.playEffectByID(563)end)UIEffectUtil:delayDoCallback(
a.panel_arm,60*11,function()AudioEngine.playEffectByID(562)end)UIEffectUtil:delayDoCallback(a.panel_arm,60*13,function()
AudioEngine.playEffectByID(562)end)end b()end)AudioEngine.playEffectByID(563)end)UIEffectUtil:delayDoCallback(a.panel_arm,
60*1,function()AudioEngine.playEffectByID(562)end)UIEffectUtil:delayDoCallback(a.panel_arm,60*3,function()AudioEngine.playEffectByID(
562)end)end function updateLihuiSprite(a,b)if b then sendNotification(g.noteConst.BROCHURE_PROGRESS_OK,a.arm)end if(b or
a.arm:isPurpleGoldMax())then if a.armBg then a.armBg:dispose()a.armBg:removeFromParentAndCleanup(true)a.armBg=nil end a.armBg
=nil a:addArmBg()end end function updateMaterials(a)if(a.arm:isPurpleGoldMax())then a.panel_item1:setVisible(false)a.label_num1:setVisible(
false)a.panel_item2:setVisible(false)a.label_num2:setVisible(false)a._lb_copper:setVisible(false)a._img_copper:setVisible(
false)return end local b=g.mainData.userdata.currentConfig["godanimal_purpleGold_number"]local c=a.arm.purpleGold_rank*b[
2]+a.select_level local d=a.arm.purpleGold_level_attr_index+1 a.is_less=false if c then local e=g.databaseManager.godAnimalPurpleGoldUpReader:getRowById(
c)local f=a.arm.dbItem.purpleGold_cost_item[d][1]local h=a.arm.dbItem.purpleGold_cost_num[d][1]if f and h and h>0 then
local i=ccc3(0xce,0xba,0xad)local j,k=f,h a["slot_item1"]:addContent(j)a["slot_item3"]:addContent(j)local l=g.mainData.bagData:getNumByTempId(
j)if(l<k)then i=ccc3(0xdc,0x37,0x37)a.is_less=true end a.label_num1:setText(string.format("%s/%s",l,k))a.label_num3:setText(
string.format("%s/%s",l,k))local m=l/k a:setSmokeScale(m)a["panel_item1"]:setVisible(true)a.label_num1:setVisible(true)a.label_num1:setColor(
i)a.label_num3:setColor(i)else a.panel_item1:setVisible(false)a.label_num1:setVisible(false)end local n=a.arm.dbItem.purpleGold_cost_item[
d][2]local o=a.arm.dbItem.purpleGold_cost_num[d][2]if n and o and o>0 then local p=ccc3(0xce,0xba,0xad)local q,r=n,o a[
"slot_item2"]:addContent(q)local s=g.mainData.bagData:getNumByTempId(q)if(s<r)then p=ccc3(0xdc,0x37,0x37)a.is_less=true
end a.label_num2:setText(string.format("%s/%s",s,r))a["panel_item2"]:setVisible(true)a.label_num2:setVisible(true)a.label_num2:setColor(
p)else a.panel_item2:setVisible(false)a.label_num2:setVisible(false)end local t=a.arm.dbItem["purpleGold_cost_coin"]if t
and t>0 then a._img_copper:setVisible(true)a._lb_copper:setVisible(true)a._lb_copper:setText(t)else a._img_copper:setVisible(
false)a._lb_copper:setVisible(false)end else a.panel_item1:setVisible(false)a.label_num1:setVisible(false)a.panel_item2:setVisible(
false)a.label_num2:setVisible(false)a._img_copper:setVisible(false)a._lb_copper:setVisible(false)end if a.select_level==
a.arm.purpleGold_level+1 then if a.is_less then a._btn_complete:setTitleText(lang("ui_203"))else a._btn_complete:setTitleText(
lang("ui_3399"))end end a:setCanPurpleGoldUp(true)end function setCanPurpleGoldUp(a,b)if b then local c=g.mainData.userdata.currentConfig[
"godanimal_purpleGold_number"]local d=a.select_level==c[2]a._btn_complete:setVisible(d)a.panel_item1:setVisible(d)a.panel_item2:setVisible(
d)a.panel_item3:setVisible(not d)a.image_itemBg:setVisible(d)a.panel_bottle:setVisible(not d)a.label_num3:setVisible(not
d)a.img_bottleEnd:setVisible(not d)else a._btn_complete:setVisible(false)a.panel_item1:setVisible(false)a.panel_item2:setVisible(
false)a.panel_item3:setVisible(false)a.image_itemBg:setVisible(false)a.panel_bottle:setVisible(false)a.label_num3:setVisible(
false)a.img_bottleEnd:setVisible(false)end end function updateValue(a)a._lb_heroname:setText(a.arm["dbItem"]["name"])a._lb_class:setText(
string.format("%s",a.arm["dbItem"]["item_class"]))local b=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem[
"quality"]))a._lb_heroname:setColor(b)if a.arm.dbItem["quality"]==9 then g.util.addLabelStroke(a._lb_heroname,ccc3(0x66,
0x2f,0x03),2)end local c,d=a.arm:getPurpleGoldRankAndLevel()local e,f=a.arm:getNextPurpleGoldRankAndLevel()a.is_level_up
=f>d if a.arm:isPurpleGoldMax()then a.label_level_before:setText(lang("ui_4094"))else a.label_level_before:setText(
string.format(lang("translate_2704"),c,d))end for h=1,3 do if c<h then a["image_rank"..h]:setOpacity(0)else a[
"image_rank"..h]:setOpacity(255)end a["item_jie"..h]:setVisible(c==h-1)a["image_rankBg"..h]:setOpacity(c<h-1 and 255 or
0)a["image_rankBg2"..h]:setVisible(c>=h)a["image_rankBg3"..h]:setVisible(c==h-1)end a:updateAttrValue()a:updateDes()a:updateGift()
a:updateRoute()end function updateRoute(a)local b=a.arm.route local c=string.format("%sgodanimal_purplegold/%s.png",g.resPathConst.UiSource,
ArmPurpleGoldConst["IMG_GOD_ANIMAL_ROUTE_"..b])a.imgType:loadTexture(c)end function updateAttrValue(a)if a.arm:isPurpleGoldMax()
then a:updateAttrLayer()a.label_attr_all:setText("")else local b,c=a.arm:getNextPurpleGoldRankAndLevel()if b>=g.mainData.userdata.currentConfig[
"godanimal_purpleGold_number"][1]then a.label_level_after:setText(lang("ui_4094"))elseif a.select_level==8 then a.label_level_after:setText(
string.format(lang("translate_2704"),a.arm["purpleGold_rank"]+1,0))else a.label_level_after:setText(string.format(lang(
"translate_2704"),b,a.select_level))end local d=g.mainData.userdata.currentConfig["godanimal_purpleGold_number"]local e=
a.arm.purpleGold_rank*d[2]+a.select_level local f=g.databaseManager.godAnimalPurpleGoldUpReader:getRowById(e)if false
and#attrs>0 then a.panel_attr_before:setVisible(false)a.panel_attr_after:setVisible(false)local h=lang("translate_1773")
h=string.format(lang("translate_2875"),f.purpleGold_morale)..h local i=#attrs for j,k in pairs(attrs)do local l=g.databaseManager.affixReader:getName(
k[1])h=h..l..": "..k[2]if j<i then h=h.."\n"end end a.label_attr_all:setText(h)local m,n=a.arm:getPurpleGoldRankAndLevel()
local o,p=GodAnimalPurpleDarkGoldUtil:getAttr(a.arm,m,n)a.attrMap_before=p local q,r=a.arm:getNextPurpleGoldRankAndLevel()
local s=GodAnimalPurpleDarkGoldUtil:getAttr(a.arm,q,r)a.attrMap_after=s else a:updateAttrLayer()end end end function
updateAttrLayer(a)a.panel_attr_before:setVisible(true)a.label_attr_all:setText("")local b,c=a.arm:getPurpleGoldRankAndLevel()
local d,e=GodAnimalPurpleDarkGoldUtil:getAttr(a.arm,b,c)a.attrMap_before=e if(a.arm:isPurpleGoldMax())then a.label_level_after:setText(
" ")a.panel_attr_after:setVisible(false)a._panel:getUIByName("Image_jiantou1"):setVisible(false)for f=1,5 do local h=d[f]
if h then local i=h[1]local j=h[2]local k local l if i~=9999999 then k=g.databaseManager.affixReader:getName(i)l=g.databaseManager.affixReader:getShowValue(
i,j)else k=lang("ui_3583")l=j end a["label_attr_name"..f]:setText(k)a["label_attr_before"..f]:setText(l)else a[
"label_attr_name"..f]:setText("")a["label_attr_before"..f]:setText("")end end return end a.panel_attr_after:setVisible(
true)local m=GodAnimalPurpleDarkGoldUtil:getAttr(a.arm,b,a.select_level)a.attrMap_after=m for n=1,5 do local o=m[n]local
p=a._panel:getUIByName("Image_jiantou2_"..n)if o then local q=o[1]local r=o[2]local s if q==9999999 then a[
"label_attr_after"..n]:setText(r)a["label_attr_name"..n]:setText(lang("ui_3583"))local t=e[q]if t then a[
"label_attr_before"..n]:setText(t)else a["label_attr_before"..n]:setText("0")end else s=g.databaseManager.affixReader:getShowValue(
q,r)a["label_attr_after"..n]:setText(s)local u=g.databaseManager.affixReader:getName(q)a["label_attr_name"..n]:setText(u)
local v=e[q]if v then local w=g.databaseManager.affixReader:getShowValue(q,v)a["label_attr_before"..n]:setText(w)else a[
"label_attr_before"..n]:setText("0")end end p:setVisible(true)else a["label_attr_name"..n]:setText("")a[
"label_attr_before"..n]:setText("")a["label_attr_after"..n]:setText("")p:setVisible(false)end end end function
updateGift(a)if(a.arm:isPurpleGoldMax())then a.panel_gold_gift:setVisible(false)return end local b,c=a.arm:getNextPurpleGoldGift()
if(b)then local d=g.databaseManager.herogiftReader:getRowById(b)a.panel_gold_gift:setVisible(true)a.label_gift_name:setText(
string.format(lang("translate_2705"),d["name"],c))a.label_gift_des:setText(d["des"])else a.panel_gold_gift:setVisible(
false)end end function updateDes(a)if(a.arm:isPurpleGoldMax())then a.label_gold_condition:setText(lang("translate_2827"))
a:setCanPurpleGoldUp(false)else if a.arm:isDarkGoldMax()then if a.select_level>a.arm["purpleGold_level"]+1 then a:setCanPurpleGoldUp(
false)else local b=g.mainData.userdata.currentConfig.godanimal_purpleGold_limit if a.arm.reinforce_level<b then a:setCanPurpleGoldUp(
false)a.label_gold_condition:setText(string.format(lang("translate_3105"),b))else a.label_gold_condition:setText("")a:setCanPurpleGoldUp(
true)end end else if a.select_level>a.arm["purpleGold_level"]+1 then a:setCanPurpleGoldUp(false)else if a.arm:isCanUpPurpleGold()
then a.label_gold_condition:setText("")a:setCanPurpleGoldUp(true)else a.label_gold_condition:setText(lang(
"translate_3033"))a:setCanPurpleGoldUp(false)end end end end end function updateJieItem(a)if(a.arm:isPurpleGoldMax())
then if a._amature and not tolua.isnull(a._amature)then a._amature:getAnimation():stop()a._amature:removeFromParentAndCleanup(true)end a._amature=nil return end local
b=g.mainData.userdata.currentConfig["godanimal_purpleGold_number"]local c=(a.arm["purpleGold_rank"])*b[2]for d=1,8 do
local e=a["item_jie"..a.arm["purpleGold_rank"]+1]local f=c+d local h=g.databaseManager.godAnimalPurpleGoldUpReader:getRowById(
f)if d<=a.arm["purpleGold_level"]then e:setImageBallGray(false,d)e:setData({},d)else local i=g.itemFactory:getRecord(a.arm.dbItem.prototype)[
"quality"]local j if i==5 then j="OpurpleGold_attrs_all"elseif i==6 then j="RpurpleGold_attrs_all"elseif i==7 then j=
"GpurpleGold_attrs_all"end if d==a.select_level then local k=h[j]or{}e:setData(k,d,true)e:setImageBallGray(true,d)if a._amature and not tolua.isnull(a._amature)
then a._amature:getAnimation():stop()a._amature:removeFromParentAndCleanup(true)end a._amature=nil a["item_jie"..a.arm[
"purpleGold_rank"]+1]:setChosen(false)a["item_jie"..a.arm["purpleGold_rank"]+1]:setChosen(true,d)else e:setData({},d)e:setImageBallGray(
true,d)end end end end _B(_M,"onBagChange",1289)function setCanOperate(a,b)if b==nil then return end a.isCanOperate=b a._btn_complete:setTouchEnabled(
b)a.button_back:setTouchEnabled(b)a.panel_bottle:setTouchEnabled(b)end function playUpLevelEffect(a,b)local c=a.arm.purpleGold_level
local d=nil local e=nil local f="anjinTX_dianliang1"local g=10 if c==0 then d=a["panel_rank"..a.arm["purpleGold_rank"]]e
=POSITION_BURST8[8]else d=a["panel_rank"..a.arm["purpleGold_rank"]+1]e=POSITION_BURST8[c]end AudioEngine.playEffectByID(
540)local h=UIEffectUtil:playArmatureOnce(f,nil,e,1,d,1)local i=function()FormationTipUtil:showFcTip()a:setCanOperate(
true)if b then b()end end UIEffectUtil:delayDoCallback(d,g,i)end function playUpRankEffect(a,b)local c=a["panel_rank"..a.arm[
"purpleGold_rank"]]local d="anjinTX_dianliang1"local e=10 AudioEngine.playEffectByID(541)UIEffectUtil:playArmatureOnce(d,
nil,POSITION_BURST8[8],1,c,0,function()local d=a["panel_rank"..a.arm["purpleGold_rank"]]AudioEngine.playEffectByID(542)
UIEffectUtil:playArmatureOnce("anjinTX_dianliang2",nil,ccp(70,70),1,d,0,function()if b then b()end end)UIEffectUtil:delayDoCallback(
c,45,function()a["item_jie"..a.arm["purpleGold_rank"]]:setVisible(false)a["image_rank"..a.arm["purpleGold_rank"]]:setOpacity(
255)UIEffectUtil:playArmature("zijin_baoshiTX",nil,ccp(74,75),1,d,0,nil,nil,0.9)end)end)UIEffectUtil:delayDoCallback(c,e,
function()local b=a["item_jie"..a.arm["purpleGold_rank"]]b:setImageBallGray(false,8)end)end function
showUpPurpleGoldOkPanel(a)local b={}b["arm"]=a.arm b["attr_before"]=a.attrMap_before_temp b["attr_after"]=a.attrMap_after_temp
b["id_before"]=a.arm["dbItem"]["before_purpleGold"]or a.arm["dbItem"]["id"]g.moduleManager.open(g.panelNameConst.armPurpleGoldOkPanel,
b)a:setCanOperate(true)end function onButtonYulan(a)g.moduleManager.open(g.panelNameConst.godAnimalPurpleGoldNewPanel,a.arm)
end function onButtonPurpleGold(a)a.attrMap_before_temp=a.attrMap_before a.attrMap_after_temp=a.attrMap_after local b=
function(b)a:updateValue()a:updateJieItem()a:updateLihuiSprite(b)a:updateMaterials()a:setCanOperate(a.isCanOperate)end
local c=nil if(a.is_level_up)then c=function()a.select_level=a.arm["purpleGold_level"]+1 a:playUpLevelEffect(b)end else
c=function()a.select_level=a.arm["purpleGold_level"]+1 a:playUpRankEffect(function()a:showUpPurpleGoldOkPanel()b(true)
end)end end if a._proxy:sendGodAnimalToPurpleGold(a.arm,c)then a:setCanOperate(false)else a:setCanOperate(true)end end
function onPanelItem1(a)local b=g.mainData.userdata.currentConfig["godanimal_purpleGold_number"]local c=a.arm.purpleGold_rank
*b[2]+a.select_level local d=c if d then local e=a.arm.dbItem["purpleGold_cost_item"][c][1]or{}if e then g.moduleManager.open(
g.panelNameConst.bagGuidePanel,{type="item",data=e})end end end function onPanelItem2(a)local b=g.mainData.userdata.currentConfig[
"godanimal_purpleGold_number"]local c=a.arm.purpleGold_rank*b[2]+a.select_level local d=c if d then local e=a.arm.dbItem.purpleGold_cost_item[
d][2]if e then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=e})end end end function onPanelAttr(
a,b)local c={b,a.arm.giftMap_purpleGold[b]}local d=g.mainData.userdata.currentConfig["godanimal_purpleGold_number"]local
e=nil if b==d[1]then e=a.arm.dbItem.purpleGold_union1 end g.moduleManager.open(g.panelNameConst.godAnimalPurpleGoldAttrPanel,{
rank=b,arm=a.arm,purpleGold_gift=c,purpleGold_union=e})end function createTabSound(a)local b={}b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_achievement_finish"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_yulan"]=g.soundConst.SOUND_UI_NORMAL_CLICK b[
"Panel_item1"]=g.soundConst.SOUND_CHAT_SEND_BTN b["Panel_item2"]=g.soundConst.SOUND_CHAT_SEND_BTN b["Panel_item3"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_effect1"]=g.soundConst.SOUND_CHAT_SEND_BTN b["Panel_effect2"]=g.soundConst.SOUND_CHAT_SEND_BTN b[
"Panel_effect3"]=g.soundConst.SOUND_CHAT_SEND_BTN b["Button_type"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function createEventTable(a)local b={}b["Button_back"]=function()a:close()end b["Button_achievement_finish"]=function()a:onButtonPurpleGold()
end b["Button_type"]=function()g.moduleManager.open(g.panelNameConst.godAnimalPurpleGoldRoutePanel,{a.arm,a.callback})
end b["Image_panel"]=function()a:onBottle()end b["Button_yulan"]=function()a:onButtonYulan()end b["Panel_item1"]=
function()a:onPanelItem1()end b["Panel_item2"]=function()a:onPanelItem2()end b["Panel_item3"]=function()a:onPanelItem1()
end b["Panel_effect1"]=function()a:onPanelAttr(1)end b["Panel_effect2"]=function()a:onPanelAttr(2)end b["Panel_effect3"]
=function()a:onPanelAttr(3)end return b end function onBottle(a)AudioEngine.playEffectByID(564)a.bottleState=2 a:setCanOperate(
false)a.effect:playAnimation(a.doudongName,false)if a.smokeScale*100>=20 then a.smoke:setVisible(true)a.smoke:playAnimation(
"zijinpingTX_yanwu"..a.smokeId.."_doudong",false)else a.smoke:setVisible(false)end local b=function()local b=function()a.bottleState
=1 a:updateSmoke()AudioEngine.playEffectByID(561)UIEffectUtil:playArmature("zijinpingTX_yan",nil,ccp(-360,200),1,a.panel_bottle,
1,function()a:onButtonPurpleGold()end,nil,1,1,0.8)end if a.smokeScale*100>=100 then a.effect:playAnimation("pen",false)
UIEffectUtil:delayDoCallback(a.panel_bottle,30,b)a.bottleState=3 else a:setCanOperate(true)a.bottleState=1 a:onButtonPurpleGold()
a.effect:playAnimation("daiji",true)if a.smokeScale*100<20 then a.smoke:setVisible(false)else a.smoke:setVisible(true)a.smoke:playAnimation(
"zijinpingTX_yanwu"..a.smokeId.."_changtai",true)end end end UIEffectUtil:delayDoCallback(a.panel_bottle,30,b)end
function getName(a)return g.panelNameConst.godAnimalPurpleGoldPanel end end)_R(
"game/modules/godAnimal/purpleGold/GodAnimalPurpleGoldRoutePanel",function(...)module(...,_SU"BasePanel",_PS)
GodAnimalProxy=_RM"godAnimal.GodAnimalProxy"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"function ctor(a,b,c)super.ctor(
a,b,c)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.brochure=c[
1]a.cb=c[2]a.proxy=GodAnimalProxy:ins()a:initLayout()a:initRoutes()a:addArmBg()end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_godanimal_purpleGold_select")a:addWidget(a.panel)a.panelEffect=a.panel:getUIByName("Panel_effect")a._lb_heroname=a.panel:getUIByName(
"Label_jeweldes")a._lb_class=a.panel:getUIByName("Label_jewellevel")for b=1,3 do a["icon1"..b]=a.panel:getUIByName(
"Image_attack"..b)a["icon2"..b]=a.panel:getUIByName("Image_defend"..b)a["icon3"..b]=a.panel:getUIByName("Image_common"..
b)a["label1"..b]=a.panel:getUIByName("Label_attack_level"..b)a["label2"..b]=a.panel:getUIByName("Label_defend_level"..b)
a["label3"..b]=a.panel:getUIByName("Label_common_level"..b)end a["line11"]=a.panel:getUIByName("Image_light_line0")a[
"line21"]=a.panel:getUIByName("Image_light_line0_2")a["line31"]=a.panel:getUIByName("Image_light_line0_1")for c=1,3 do a[
"btnRoute"..c]=a.panel:getUIByName("Button_type_"..c)a["btnRoute"..c]:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a[
"line"..c.."2"]=a.panel:getUIByName("Image_light_line"..c)a["line"..c.."3"]=a.panel:getUIByName("Image_light_line"..c..
"_0")a["imgSelect"..c]=a.panel:getUIByName("Image_select"..c)end a._lb_heroname:setText(a.brochure["dbItem"]["name"])g.util.addLabelStroke(
a._lb_heroname,ccc3(0,0,0))g.util.addLabelStroke(a._lb_class,ccc3(0,0,0))a._lb_class:setText(string.format(lang(
"translate_2823"),a.brochure["dbItem"]["item_class"]))local d=ccc3(g.qualityColourConst.getColourByQualityId(a.brochure.dbItem[
"quality"]))a._lb_heroname:setColor(d)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())
end _B(_M,"createEventTable",6756,"onIcon",6669)function onBtn(a,b)if b==a.brochure.route then g.moduleManager.open(g.panelNameConst.godAnimalPurpleGoldPanel,{
a.brochure,a.cb})a:close()elseif a.brochure.route and a.brochure.route>0 then g.moduleManager.open(g.panelNameConst.godAnimalPurpleGoldChangeRoutePanel,{
a.brochure,b,function()a.proxy:godAnimalChangeRoute(a.brochure,b,function()g.moduleManager.open(g.panelNameConst.godAnimalPurpleGoldPanel,{
a.brochure,a.cb})AudioEngine.playEffectByID(428)a:close()end)end})else g.moduleManager.open(g.panelNameConst.godAnimalPurpleGoldChangeRoutePanel,{
a.brochure,b,function()a.proxy:godAnimalChooseRoute(a.brochure,b,function()g.moduleManager.open(g.panelNameConst.godAnimalPurpleGoldPanel,{
a.brochure,a.cb})a:close()end)end})end end _B(_M,"addArmBg",5301)function initRoutes(a)local b=a.brochure.route local c=
g.mainData.userdata.currentConfig["godanimal_purpleGold_number"]local d=g.mainData.userdata.currentConfig[
"godanimal_purpleGold_typeNum"]for e=1,d do if b==e then a["btnRoute"..e]:setTitleText(lang("ui_3611"))a["imgSelect"..e]:setVisible(
true)local f,h=a.brochure:getPurpleGoldRankAndLevel()for i=1,c[1]do a["label"..e..i]:setVisible(true)if i<=f then g.util:shader(
a["icon"..e..i],0,true)a["label"..e..i]:setText(string.format("Lv%s/%s",c[2],c[2]))a["line"..e..i]:setVisible(true)else
g.util:shader(a["icon"..e..i],1,true)if i==f+1 then a["label"..e..i]:setText(string.format("Lv%s/%s",h,c[2]))a["line"..e
..i]:setVisible(true)else a["label"..e..i]:setText(string.format("Lv%s/%s",0,c[2]))a["line"..e..i]:setVisible(false)end
end end else a["btnRoute"..e]:setTitleText(lang("ui_577"))a["imgSelect"..e]:setVisible(false)for j=1,c[1]do g.util:shader(
a["icon"..e..j],1,true)a["label"..e..j]:setVisible(false)a["line"..e..j]:setVisible(false)end end end end _B(_M,
"createTabSound",5891)function getName(a)return g.panelNameConst.godAnimalPurpleGoldRoutePanel end _B(_M,"dispose",988,
"removeLihuiSprite",4490)end)_R("game/modules/godAnimal/purpleGold/GodAnimalPurpleGoldUtil",function(...)module(...,
seeall("lib.Class"),_PS)function getAttr(a,b,c,d)local e=b["dbItem"]local f={}local h=g.mainData.userdata.currentConfig[
"godanimal_purpleGold_number"]if c==h[1]then d=0 end local i=c*(h[2])+d for j=1,i do local k=j local l=g.databaseManager.godAnimalPurpleGoldUpReader:getRowById(
k)local m=b.route or 0 local n=g.itemFactory:getRecord(e.prototype)["quality"]local o if n==5 then o=
"OpurpleGold_attrs_all"elseif n==6 then o="RpurpleGold_attrs_all"elseif n==7 then o="GpurpleGold_attrs_all"end a:_addValue(
9999999,l.purpleGold_morale,f)local p=l[o]or{}for q,r in pairs(p)do a:_addValue(r[1],r[2],f)end end local s={}for t,u in
pairs(f)do f[t]=math.floor(u)local v={}v[1]=t v[2]=math.floor(u)table.insert(s,v)end local w=function(a,b)return a[1]<b[
1]end table.sort(s,w)return s,f end _B(_M,"_addValue",2891)end)_R(
"game/modules/godAnimal/trayGold/GodAnimalTrayGoldAttrItemAttr",function(...)module(...,_SU"BaseUI",_PS)
GodAnimalTrayGoldUtil=_RM"godAnimal.trayGold.GodAnimalTrayGoldUtil"_B(_M,"ctor",152,"initLayout",6233)function setData(a,
b)local c=a.panel:getSize()a.data=b a.panel:getUIByName("Label_layer_before"):setText(string.format(lang(
"translate_1776"),b["rank"]-1))a.panel:getUIByName("Label_layer_after"):setText(string.format(lang("translate_1776"),b[
"rank"]))local d,e=GodAnimalTrayGoldUtil:getTrayGoldAttr(b.arm,b["rank"]-1,0)local f=GodAnimalTrayGoldUtil:getTrayGoldAttr(
b.arm,b["rank"],0)for h=1,5 do local i=f[h]local j=a.panel:getUIByName("Image_jiantou"..h+2)local k=a.panel:getUIByName(
"Label_attr_name"..h)local l=a.panel:getUIByName("Label_attr_before"..h)local m=a.panel:getUIByName("Label_attr_after"..
h)if i then local n=i[1]local o=i[2]local p if n==9999999 then p=lang("translate_3134")a.panel:getUIByName(
"Image_title1"):setVisible(true)a.panel:getUIByName("Image_deco3"):setVisible(true)a.panel:getUIByName("Image_deco4"):setVisible(
true)else p=g.databaseManager.affixReader:getName(n)end k:setText(p)l:setText(e[n]or 0)m:setText(o)j:setVisible(true)
else k:setText("")l:setText("")m:setText("")j:setVisible(false)end end end _B(_M,"createInstance",239)end)_R(
"game/modules/godAnimal/trayGold/GodAnimalTrayGoldAttrItemCost",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152,
"initLayout",6962)function setData(a,b)local c=a.panel:getSize()a.data=b a.rank=b.rank-1 a.arm=b.arm local d=a.arm.dbItem[
"trayGold_cost_item"]local e=a.arm.dbItem["trayGold_cost_num"]local f=a.arm.dbItem["trayGold_cost_item2"]local h=a.arm.dbItem[
"trayGold_cost_num2"]for i=1,8 do local j=a.rank if i==8 then j=j+1 end a["_lblLevel"..i]:setText(string.format(lang(
"translate_2457"),j,i%8))local k=i+(i-1-(i-1)%4)/4 if e[a.rank*8+i]>0 then a["_lblItemName"..k]:setText(g.itemFactory:getRecord(
d).name)a["_lblNum"..k]:setText("×"..e[a.rank*8+i])if i%4==0 then a["_lblItemName"..k+1]:setText(f<=0 and""or g.itemFactory:getRecord(
f).name)a["_lblNum"..k+1]:setText("×"..h[a.rank*8+i])end else a["_lblItemName"..k]:setText(f<=0 and""or g.itemFactory:getRecord(
f).name)a["_lblNum"..k]:setText("×"..h[a.rank*8+i])a["_lblItemName"..k+1]:setVisible(false)a["_lblNum"..k+1]:setVisible(
false)end end end _B(_M,"createInstance",239)end)_R("game/modules/godAnimal/trayGold/GodAnimalTrayGoldAttrPanel",
function(...)module(...,_SU"BasePanel",_PS)ArmPurpleGoldAttrItemGift=_RM
"armPurpleGold.component.ArmPurpleGoldAttrItemGift"GodAnimalTrayGoldAttrItemAttr=_RM
"godAnimal.trayGold.GodAnimalTrayGoldAttrItemAttr"GodAnimalTrayGoldAttrItemCost=_RM
"godAnimal.trayGold.GodAnimalTrayGoldAttrItemCost"GodArmPurpleGoldAttrItemAttr=_RM
"godArm.component.attr.GodArmPurpleGoldAttrItemAttr"ArmTrayGoldAttrItemCost=_RM
"armTrayGold.component.ArmTrayGoldAttrItemCost"AwakeTrayGoldAttrItemCost=_RM
"armTrayGold.component.AwakeTrayGoldAttrItemCost"TreasureTrayGoldAttrItemCost=_RM
"armTrayGold.component.TreasureTrayGoldAttrItemCost"GodArmTrayGoldAttrItemCost=_RM
"godArm.component.attr.GodArmTrayGoldAttrItemCost"ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"ArmConst=
_RC"ArmConst"TabButtonList=_RU"TabButtonList"_B(_M,"ctor",4225,"initLayout",6777)function _onAttr(a)a.listView:removeAllItems()
local b=GodAnimalTrayGoldAttrItemAttr:new()b:setData(a.args)a.listView:pushBackCustomItem(b)end function _onCost(a)a.listView:removeAllItems()
local b=GodAnimalTrayGoldAttrItemCost:new()b:setData(a.args)a.listView:pushBackCustomItem(b)end _B(_M,"_initButtons",
7508)function getName(a)return g.panelNameConst.godAnimalTrayGoldAttrPanel end end)_R(
"game/modules/godAnimal/trayGold/GodAnimalTrayGoldChangeRoutePanel",function(...)module(...,_SU"BasePanel",_PS)NAME={
lang("ui_1016"),lang("ui_791"),lang("translate_3123")}_B(_M,"ctor",5481,"initLayout",6489,"createEventTable",4189,
"onConfirm",1776,"createTabSound",3341)function getName(a)return g.panelNameConst.godAnimalTrayGoldChangeRoutePanel end
_B(_M,"dispose",224)function initDes(a)if a.arm.trayGoldRoute>0 then local b=lang("translate_3124")local c=NAME[a.arm.trayGoldRoute]
a.labelDes:setText(string.format(b,c))local d=g.mainData.userdata.currentConfig.colorgold_reset a.labelGold:setText(d)a.panelCost:setVisible(
true)elseif a.trayGoldRoute then local e=lang("translate_2822")local f=NAME[a.trayGoldRoute]a.labelDes:setText(string.format(
e,f))a.panelCost:setVisible(false)end end end)_R("game/modules/godAnimal/trayGold/GodAnimalTrayGoldGiftDetailPanel",
function(...)module(...,_SU"BasePanel",_PS)GodAnimalProxy=_RM"godAnimal.GodAnimalProxy"FormationTipUtil=_RM
"heroFormation.FormationTipUtil"_B(_M,"dispose",224,"ctor",6038)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_godAnimal_traygold_gift_skill")a:addWidget(a.panel)a.labelName=a.panel:getUIByName("Label_skillname")a.labelTips=a.panel:getUIByName(
"Label_tips")a.labelLevel=a.panel:getUIByName("Label_skill")a.listView=a.panel:getUIByName("ListView_des")a.imageIcon=a.panel:getUIByName(
"Image_skillicon")a.labelCost=a.panel:getUIByName("Label_cost")a.labelLimit=a.panel:getUIByName("Label_active_limit")a.labelLimitNum
=a.panel:getUIByName("Label_limitnum")g.util.addLabelStroke(a.labelName,ccc3(0x9e,0x29,0x1b))g.util.addLabelStroke(a.labelTips,
ccc3(0x9e,0x29,0x1b))g.util.addLabelStroke(a.labelLevel,ccc3(0x9e,0x29,0x1b))g.util.addLabelStroke(a.labelCost,ccc3(0x9e,
0x29,0x1b))g.util.addLabelStroke(a.labelLimit,ccc3(0x9e,0x29,0x1b))a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(
a:createTabSound())a:updateUI(true)end function createEventTable(a)local b={}b["Button_upgrade"]=function()if a.ispreview
then g.alertSuspend:showAlert(lang("translate_3125"))return end local b,c=a.proxy:isGodAnimalCanAddTrayGoldGift(a.arm,a.gift)
if b then a.proxy:godAnimalAddTrayGoldGift(a.arm,a.gift,function()FormationTipUtil:showFcTip()a:updateUI()if a.cb then a.cb()
end end)else g.alertSuspend:showAlert(c)end end return b end _B(_M,"createTabSound",1979)function updateUI(a,b)local c=g.databaseManager.godAnimalTrayGoldGiftReader:getRowById(
a.gift)a.imageIcon:loadTexture(string.format("%sgodAnimalTrayGold/%s.png",g.resPathConst.Icon,c.icon))local d=a.arm.trayGoldGifts[
a.gift]or 0 a.labelLevel:setText(d.."/"..c.level)a.labelName:setText(c.name)local e,f=a.proxy:isGodAnimalCanAddTrayGoldGift(
a.arm,a.gift)a.labelTips:setText(f~=lang("translate_3126")and f or"")a.labelCost:setText((e or f==lang("translate_3126"))
and lang("translate_3127")..c.cost[d+1]or"")a:updateGift(b)a:updateLimit()end function updateGift(a,b)local c=g.databaseManager.godAnimalTrayGoldGiftReader:getRowById(
a.gift)local d=a.arm.trayGoldGifts[a.gift]or 0 local e=c["giftid"..a.arm.origin_quality]if not a.giftItem then a.giftItem
={}for f,h in ipairs(e)do local i=g.baseJsonUI:new("UI_godAnimal_traygold_gift_skill_cell")table.insert(a.giftItem,i)a.listView:pushBackCustomItem(
i)end end local j=#e for k,l in ipairs(e)do local m=a.giftItem[k]:getUIByName("Label_des")local n=g.databaseManager.herogiftReader:getRowById(
l)m:setText(n.des..(j>1 and lang("translate_3128")..lang("number_"..k)..")"or""))if k==d then m:setColor(ccc3(0x42,0xcd,
0x46))else m:setColor(ccc3(0x64,0x3d,0x27))end end local o=0 if d==2 then o=55 elseif d>2 then o=100 end if b then g.uiEffectUtil:delayDoCallback(
a.listView,0,function()a.listView:jumpToPercentVertical(o)end)else a.listView:jumpToPercentVertical(o)end end function
updateLimit(a)local b=g.databaseManager.godAnimalTrayGoldGiftReader:getRowById(a.gift)local c=b.max_time if not c then a.labelLimit:setVisible(
false)a.labelLimitNum:setVisible(false)return end local d=a.proxy:getFormationTrayGoldGiftNum(a.gift)a.labelLimitNum:setText(
d.."/"..c)if d>c then a.labelLimitNum:setColor(ccc3(0xdc,0x37,0x37))else a.labelLimitNum:setColor(ccc3(0x2f,0xf1,0x35))
end end function updateLimit1(a)local b=g.databaseManager.godAnimalTrayGoldGiftReader:getRowById(a.gift)local c=b.general_max_limit
if not c then a.labelLimit1:setVisible(false)a.labelLimit1Num:setVisible(false)return end local d=a.proxy:getPositionTrayGoldGiftNum(
a.arm,a.gift)a.labelLimit1Num:setText(d.."/"..c)if d>c then a.labelLimit1Num:setColor(ccc3(0xdc,0x37,0x37))else a.labelLimit1Num:setColor(
ccc3(0x2f,0xf1,0x35))end end function getName(a)return g.panelNameConst.godAnimalTrayGoldGiftDetailPanel end end)_R(
"game/modules/godAnimal/trayGold/GodAnimalTrayGoldGiftPanel",function(...)module(...,_SU"BasePanel",_PS)GodAnimalProxy=
_RM"godAnimal.GodAnimalProxy"FormationTipUtil=_RM"heroFormation.FormationTipUtil"_B(_M,"dispose",224)function ctor(a,b,c)
super.ctor(a,b,c)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.arm
=c[1]a.preview=c[2]a.proxy=GodAnimalProxy:ins()a.indexTab=a.arm.dbItem.colorgift[a.preview or a.arm.trayGoldRoute]a:initLayout()
end function initLayout(a)a.panel=g.baseJsonUI:new("UI_godAnimal_traygold_gift")a:addWidget(a.panel)a.listView=a.panel:getUIByName(
"ListView_85")a.labelPoint=a.panel:getUIByName("Label_giftpoint")a.panel:getUIByName("Panel_top"):setTouchEnabled(false)
a.panelGift=g.baseJsonUI:new("UI_godAnimal_traygold_gift_cell")a.listView:pushBackCustomItem(a.panelGift)for b=1,17 do a[
"skillIcon"..b]=a.panelGift:getUIByName("Image_skill"..b.."icon")a["skillIcon"..b]:setTouchEnabled(true)a["lbSkillLv"..b]
=a.panelGift:getUIByName("Label_skill"..b)g.util.addLabelStroke(a["lbSkillLv"..b])end a.panel:addEvent(a:createEventTable1())
a.panel:addTouchBeginSoundMap(a:createTabSound1())a.panelGift:addEvent(a:createEventTable2())a.panelGift:addTouchBeginSoundMap(
a:createTabSound2())a:updateUI()end _B(_M,"createEventTable1",5653,"createTabSound1",4368,"createEventTable2",4112,
"createTabSound2",3611)function resetGift(a)if a.preview then return end g.moduleManager.open(g.panelNameConst.godAnimalTrayGoldChangeRoutePanel,{
a.arm,nil,function()a.proxy:godAnimalResetTrayGoldGift(a.arm,function()AudioEngine.playEffectByID(428)g.alertSuspend:showAlert(
lang("dota_reset_ok"))FormationTipUtil:showFcTip()a:close()end)end})end function onIcon(a,b)g.moduleManager.open(g.panelNameConst.godAnimalTrayGoldGiftDetailPanel,{
a.arm,a.indexTab[b],a.preview,function()a:updateUI()end})end function updateUI(a)a.labelPoint:setText(lang(
"translate_3129")..(a.arm._trayGoldGiftPoint-a.arm._trayGoldGiftPointUsed))for b=1,17 do local c=g.databaseManager.godAnimalTrayGoldGiftReader:getRowById(
a.indexTab[b])a["skillIcon"..b]:loadTexture(string.format("%sgodAnimalTrayGold/%s.png",g.resPathConst.Icon,c.icon))local
d=a.arm.trayGoldGifts[a.indexTab[b]]or 0 a["lbSkillLv"..b]:setText(d.."/"..c.level)g.util:shader(a["skillIcon"..b],(d>0
or a.proxy:isGodAnimalCanAddTrayGoldGift(a.arm,a.indexTab[b]))and 0 or 1,true)end end function getName(a)return g.panelNameConst.godAnimalTrayGoldGiftPanel
end end)_R("game/modules/godAnimal/trayGold/GodAnimalTrayGoldItemSkill",function(...)module(...,_SU"BaseUI",_PS)
GodAnimalTrayGoldItemSkillItem=_RM"godAnimal.trayGold.GodAnimalTrayGoldItemSkillItem"_B(_M,"ctor",152)function
initLayout(a)a.panel=g.baseJsonUI:new("UI_godAnimal_traygold_skill")a:addChild(a.panel)a:setSize(a.panel:getSize())a.titlePanel
=a.panel:getUIByName("Panel_4")a._container=a.panel:getUIByName("Panel_container")end _B(_M,"createInstance",239,
"setData",1265)function addSkillItem(a,b,c)a._container:removeAllChildrenWithCleanup(true)local d=#b local e=0 for f=d,1,
-1 do local g=b[f]local h=GodAnimalTrayGoldItemSkillItem:new()local i=0 if(c)then i=c[f]end h:setSkillId(g,i)h:setPosition(
ccp(0,e+100))local j=0 local k=h.label_des:getSize().height-100 if k>0 then j=math.ceil(k/30)end e=e+h.label_des:getSize().height
<=100 and 240 or(240+j*30)a._container:addChild(h)end a.titlePanel:setPositionY(e)local l=10 a:setSize(CCSize(a.panel:getSize().width,
e+a.titlePanel:getSize().height+l))end _B(_M,"update",2)end)_A(
"game/modules/godAnimal/trayGold/GodAnimalTrayGoldItemSkillItem",
"game/modules/godAnimal/colorGold/GodAnimalColorGoldItemSkillItem")_R(
"game/modules/godAnimal/trayGold/GodAnimalTrayGoldNewArmCell",function(...)module(...,_SU"BaseUI",_PS)
BaseItemWithNameIcon=_RS"itemIcon.BaseItemWithNameIcon"HalidomConst=_RC"HalidomConst"GodAnimalProxy=_RM
"godAnimal.GodAnimalProxy"_B(_M,"createInstance",199,"ctor",3538,"_initLayout",7992)function setData(a,b,c,d)a.item=b a.gift_id
=d local e=g.databaseManager.godAnimalTrayGoldGiftReader:getRowById(d)a.img_gem:loadTexture(string.format(
"%sgodAnimalTrayGold/%s.png",g.resPathConst.Icon,e.icon))a.lbName:setText(e.name)a:addAttr()end _B(_M,"addAttr",3208,
"createAttribute",6807)function createLabel(a)local b={}local c=a.item.trayGoldGifts[a.gift_id]or 0 local d=g.databaseManager.godAnimalTrayGoldGiftReader:getRowById(
a.gift_id)if c<=0 and a.proxy:isGodAnimalCanAddGift(a.item,a.gift_id)==false then local e=d.groupid local f=d.limit
local h={[1]=lang("ui_1016"),[2]=lang("ui_791"),[3]=lang("translate_3123"),}local i=h[e]local j={}j.text=string.format(
lang("translate_4218"),f,i)j.color=ccc3(0xff,0xc8,0x5c)table.insert(b,j)end local k={}k.text=g.databaseManager.herogiftReader:getRowById(
d["giftid"..a.item.origin_quality][1]).des k.color=ccc3(0xff,0xff8,0xd0)table.insert(b,k)local l={["type"]=1,["fontSize"]
=22}local m=g.richTextUtil:createRichTextFromTable(b,CCSize(300,100),l)m:setAnchorPoint(ccp(0,0))return m end _B(_M,
"dispose",224)end)_R("game/modules/godAnimal/trayGold/GodAnimalTrayGoldNewArmPanel",function(...)module(...,_SU
"BasePanel",_PS)ArmPurpleGoldAttrItemGift=_RM"armPurpleGold.component.ArmPurpleGoldAttrItemGift"ArmDarkGoldAttrItemGift=
_RM"armDarkGold.component.ArmDarkGoldAttrItemGift"ArmGoldAttrItemGift=_RM"armGold.component.ArmGoldAttrItemGift"
ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"GodArmInfoItemUnion=_RM
"godArm.component.attr.GodArmInfoItemUnion"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"ArmConst=_RC"ArmConst"
ArmFragmentDetailCell=_RU"itemsTipsUI.armFragment.components.ArmFragmentDetailCell"ArmDetailSuitCell=_RU
"itemsTipsUI.arm.components.ArmDetailSuitCell"ArmDetailInfoCell=_RU"itemsTipsUI.arm.components.ArmDetailInfoCell"
ArmJiBanPanel=_RU"itemsTipsUI.arm.components.ArmJiBanPanel"ArmStarMasterCell=_RU
"itemsTipsUI.arm.components.ArmStarMasterCell"ArmStarGiftCell=_RU"itemsTipsUI.arm.components.ArmStarGiftCell"
TreasureGiftPanel=_RU"itemsTipsUI.arm.components.TreasureGiftPanel"GodAnimalTrayGoldItemSkill=_RM
"godAnimal.trayGold.GodAnimalTrayGoldItemSkill"TemplateItem=_RS"item.TemplateItem"ArmPurpleGoldSuitTipsSkillItem=_RM
"armPurpleGold.component.ArmPurpleGoldSuitTipsSkillItem"ArmPurpleGoldSuitTipsAttrItem=_RM
"armPurpleGold.component.ArmPurpleGoldSuitTipsAttrItem"ArmTrayGoldSuitTipsSkillItem=_RM
"armTrayGold.component.ArmTrayGoldSuitTipsSkillItem"ArmTrayGoldSuitTipsAttrItem=_RM
"armTrayGold.component.ArmTrayGoldSuitTipsAttrItem"GodAnimalTrayGoldNewArmCell=_RM
"godAnimal.trayGold.GodAnimalTrayGoldNewArmCell"BrochureTrayGoldNewArmTitle=_RM
"brochure.trayGold.BrochureTrayGoldNewArmTitle"GodAnimalTrayGoldSkillTitle=_RM
"godAnimal.trayGold.GodAnimalTrayGoldSkillTitle"_B(_M,"dispose",3912,"ctor",3758)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_godAnimal_traygold_preview")a.panel:getUIByName("Panel_2"):setTouchEnabled(false)a.panel:getUIByName("Image_bg2"):setTouchEnabled(
true)a:addWidget(a.panel)a._lb_name=a.panel:getUIByName("Label_heroname")a.listView=a.panel:getUIByName(
"ListView_newhero_des")a._panel_arm=a.panel:getUIByName("Panel_hero")local b=lang("ui_4344")local c=a.panel:getUIByName(
"Label_title")c:setText(b)local d=""local e=0 local f=nil if a.arm:isTrayGoldMax()then d=a.arm["dbItem"]["name"]f=a.arm[
"dbItem"]["id"]e=a.arm["dbItem"].item_class else local h=a.arm["dbItem"]["after_trayGold"]local i=g.itemFactory:getRecord(
h)d=i["name"]f=i["id"]e=i.item_class end a._lb_name:setText(d)local j=ccc3(g.qualityColourConst.getColourByQualityId(10))
a._lb_name:setColor(j)a:addArmIcon(f)local k={[1]=16,[2]=23,[3]=30,}local l=GodAnimalTrayGoldSkillTitle:new()a.listView:pushBackCustomItem(
l)for m,n in ipairs(k)do local o=GodAnimalTrayGoldNewArmCell:new()o:setData(a.arm,m,n)a.listView:pushBackCustomItem(o)
end local p=a.arm.dbItem.trayGold_skill if p then local q=GodAnimalTrayGoldItemSkill:new()q:setData({p})a.listView:pushBackCustomItem(
q)end end _B(_M,"addArmIcon",6581,"addPurpleGoldSuit",8333,"initArmAttr",8402,"getSuitAttr",7221)function getName(a)
return g.panelNameConst.godAnimalTrayGoldNewArmPanel end end)_R("game/modules/godAnimal/trayGold/GodAnimalTrayGoldPanel",
function(...)module(...,_SU"BasePanel",_PS)ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"BaseItemBigIcon=_RS
"itemIcon.BaseItemBigIcon"GodAnimalTrayGoldUtil=_RM"godAnimal.trayGold.GodAnimalTrayGoldUtil"HeroProgressItemSlot=_RM
"heroFormation.component.HeroProgressItemSlot"GodAnimalProxy=_RM"godAnimal.GodAnimalProxy"ArmSucessEffectUtil=_RM
"arm.ArmSucessEffectUtil"FormationTipUtil=_RM"heroFormation.FormationTipUtil"UIEffectUtil=_RU"UIEffectUtil"POSITION8={
ccp(63.88,65.67),ccp(65.24,69.60),ccp(71.68,70.04),ccp(73.91,68.74),ccp(74.64,62.07),ccp(70.63,61.19),ccp(67.52,60.87),
ccp(64.93,61.31),}POSITION_BURST8={ccp(47,55),ccp(65,109),ccp(41,91),ccp(34,73),ccp(85,48),ccp(108,64),ccp(99,92),ccp(74,
66)}function getJsonName(a)return"UI_godAnimal_traygold_main"end _B(_M,"dispose",6964,"regNote",3453,"removeNote",2376,
"loadRes",5542,"removeRes",5544,"removeLihuiSprite",4490,"ctor",6673)function initLayout(a)a._panel=g.baseJsonUI:new(a:getJsonName())
a:addWidget(a._panel)a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:createTabSound())a.panel_arm
=a._panel:getUIByName("Panel_wujianglihui")a._lb_heroname=a._panel:getUIByName("Label_heroname")a._btn_complete=a._panel:getUIByName(
"Button_achievement_finish")a._btn_complete:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a._btn_complete:setVisible(
false)a._btn_type=a._panel:getUIByName("Button_yulan")a._btn_type:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.label_num1
=a._panel:getUIByName("Label_num1")a.label_num2=a._panel:getUIByName("Label_num2")a.panel_item1=a._panel:getUIByName(
"Panel_item1")a.panel_item2=a._panel:getUIByName("Panel_item2")a.panel_item4=a._panel:getUIByName("Panel_item4")a.image_itemBg
=a._panel:getUIByName("Image_item_bg")a.label_level_before=a._panel:getUIByName("Label_level_before")a.label_level_after
=a._panel:getUIByName("Label_level_after")a.label_gold_condition=a._panel:getUIByName("Label_tipe")a.panel_attr_after=a._panel:getUIByName(
"Panel_attr_after")a.panel_attr_before=a._panel:getUIByName("Panel_attr_befor")a.label_attr_all=a._panel:getUIByName(
"Label_attrs_all")a.img_bottleEnd=a._panel:getUIByName("Image_bottleend")a.label_bottle=a._panel:getUIByName("Label_exp")
a.label_bottle:setVisible(false)a.label_num3=a._panel:getUIByName("Label_num3")a._lb_copper=a._panel:getUIByName(
"Label_num4")a._img_copper=a._panel:getUIByName("Image_coin")a.panel_bottle=a._panel:getUIByName("Button_level")a.button_back
=a._panel:getUIByName("Button_back")a._lb_class=a._panel:getUIByName("Label_pinji")a._lb_gift=a._panel:getUIByName(
"Label_attr_name_gift")a._lb_giftNum=a._panel:getUIByName("Label_attr_gift")a.panelThree=a._panel:getUIByName(
"Panel_three")a.giftRedPoint=a._panel:getUIByName("Image_redpoint")a.labelUp=a._panel:getUIByName("Label_up")g.util.addLabelStroke(
a._lb_gift)g.util.addLabelStroke(a._lb_giftNum)g.util.addLabelStroke(a.label_attr_all)for b=1,5 do a["label_attr_name"..
b]=a._panel:getUIByName("Label_attr_name"..b)a["label_attr_before"..b]=a._panel:getUIByName("Label_attr_before"..b)a[
"label_attr_after"..b]=a._panel:getUIByName("Label_attr_after"..b)g.util.addLabelStroke(a["label_attr_name"..b])g.util.addLabelStroke(
a["label_attr_before"..b])g.util.addLabelStroke(a["label_attr_after"..b])end for c=1,3 do a["panel_rank"..c]=a._panel:getUIByName(
"Panel_effect"..c)a["image_rankBg2"..c]=a._panel:getUIByName("Image_heartbg2_stone"..c)a["image_rankIcon2"..c]=a._panel:getUIByName(
"Image_"..c.."l")a["image_rankBg3"..c]=a._panel:getUIByName("Image_heartbg3_stone"..c)a["image_rankIcon3"..c]=a._panel:getUIByName(
"Image_"..c.."g")UIEffectUtil:playFloat(a.panelThree,ccp(0,-5),ccp(0,5),2)end for d=1,a.arm["trayGold_rank"]do local e=a[
"panel_rank"..d]UIEffectUtil:playArmature("hero_colorgold_effect",nil,ccp(75,76),1,e,0,nil,nil,1.1)end end function
hideUI(a)a.select_level=a.arm["trayGold_level"]+1 a:initSlot()a:updateMaterials()a:updateValue()end _B(_M,"reOpen",827,
"showFinished",1030,"initSlot",4161)function addArmBg(a)a.armBg=BaseItemBigIcon:new()a.armBg:setItemInfo(a.arm)a.panel_arm:addChild(
a.armBg,1)a.armBg:setPosition(ccp(0,-150))a.armBg:playFloat()end function updateLihuiSprite(a,b)if b then
sendNotification(g.noteConst.BROCHURE_PROGRESS_OK,a.arm)end if(b or a.arm:isTrayGoldMax())then if a.armBg then a.armBg:dispose()
a.armBg:removeFromParentAndCleanup(true)a.armBg=nil end a.armBg=nil a:addArmBg()end end function updateMaterials(a)if(a.arm:isTrayGoldMax())
then a.panel_item1:setVisible(false)a.label_num1:setVisible(false)a.panel_item2:setVisible(false)a.label_num2:setVisible(
false)a._lb_copper:setVisible(false)a._img_copper:setVisible(false)return end local b=g.mainData.userdata.currentConfig[
"godAnimal_trayGold_number"]local c=a.arm.trayGold_rank*b[2]+a.select_level a.is_less=false if c then local d=a.arm.dbItem
local e=d["trayGold_cost_item"]local f=e local h=d.trayGold_cost_num[c]if f and h>0 then local i=ccc3(0xff,0xff,0xff)
local j,k=f,h a["slot_item1"]:addContent(j)local l=g.mainData.bagData:getNumByTempId(j)if(l<k)then i=ccc3(0xdc,0x37,0x37)
a.is_less=true end a.label_num1:setText(string.format("%s/%s",l,k))a["panel_item1"]:setVisible(true)a.label_num1:setVisible(
true)a.label_num1:setColor(i)else a["slot_item1"]:removeContent()a.panel_item1:setVisible(false)a.label_num1:setVisible(
false)end local m=d["trayGold_cost_item2"]local n=d["trayGold_cost_num2"][c]if m and n>0 then local o=ccc3(0xff,0xff,
0xff)local p,q=m,n a["slot_item2"]:addContent(p)local r=g.mainData.bagData:getNumByTempId(p)if g.itemFactory:getItemTypeByTid(
p)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then r=a._proxy:getGodAnimalItemMaterialNum(p,a.arm)end if(r<q)then o=ccc3(0xdc,
0x37,0x37)a.is_less=true end a.label_num2:setText(string.format("%s/%s",r,q))a["panel_item2"]:setVisible(true)a.label_num2:setVisible(
true)a.label_num2:setColor(o)else a["slot_item2"]:removeContent()a.panel_item2:setVisible(false)a.label_num2:setVisible(
false)end local s=d["trayGold_cost_coin"]if s and s>0 then a._img_copper:setVisible(true)a._lb_copper:setVisible(true)a._lb_copper:setText(
s)else a._img_copper:setVisible(false)a._lb_copper:setVisible(false)end else a.panel_item1:setVisible(false)a.label_num1:setVisible(
false)a.panel_item2:setVisible(false)a.label_num2:setVisible(false)a._img_copper:setVisible(false)a._lb_copper:setVisible(
false)end if a.select_level==a.arm.trayGold_level+1 then if a.is_less then a._btn_complete:setTitleText(lang("ui_203"))
else a._btn_complete:setTitleText(lang("translate_3164"))end end a:setCanTrayGoldUp(true)end function setCanTrayGoldUp(a,
b)if b then local c=g.mainData.userdata.currentConfig["godAnimal_trayGold_number"]local d=true a.panel_item1:setVisible(
d)a.image_itemBg:setVisible(d)a.label_num3:setVisible(not d)a.panel_item4:setVisible(d)else a._btn_complete:setVisible(
false)a.panel_item1:setVisible(false)a.panel_item2:setVisible(false)a.panel_item4:setVisible(false)a.image_itemBg:setVisible(
false)a.panel_bottle:setVisible(false)a.label_num3:setVisible(false)end end function updateValue(a)a._lb_heroname:setText(
a.arm["dbItem"]["name"])a._lb_class:setText(string.format("%s",a.arm["dbItem"]["item_class"]))local b=ccc3(g.qualityColourConst.getColourByQualityId(
a.arm.dbItem["quality"]))a._lb_heroname:setColor(b)if a.arm.dbItem["quality"]==9 then g.util.addLabelStroke(a._lb_heroname,
ccc3(0x66,0x2f,0x03),2)end local c,d=a.arm:getTrayGoldRankAndLevel()local e,f=a.arm:getNextTrayGoldRankAndLevel()a.is_level_up
=f>d if a.arm:isTrayGoldMax()then a.label_level_before:setText(lang("ui_4800"))else a.label_level_before:setText(string.format(
lang("translate_3722"),c,d))end for h=1,3 do if c<h-1 then a["image_rankBg3"..h]:setOpacity(255)elseif c==h-1 then a[
"image_rankBg3"..h]:setOpacity(255*(1-d/8))else a["image_rankBg3"..h]:setOpacity(0)end end a:updateAttrValue()a:updateDes()
a.giftRedPoint:setVisible(a._proxy:isTrayGoldGiftRedPoint(a.arm))end function updateAttrValue(a)if a.arm:isTrayGoldMax()
then a:updateAttrLayer()a.label_attr_all:setText("")a._lb_gift:setText("")a._lb_giftNum:setText("")else local b,c=a.arm:getNextTrayGoldRankAndLevel()
if b>=g.mainData.userdata.currentConfig["godAnimal_trayGold_number"][1]then a.label_level_after:setText(lang("ui_4800"))
elseif a.select_level==8 then a.label_level_after:setText(string.format(lang("translate_3722"),a.arm["trayGold_rank"]+1,
0))else a.label_level_after:setText(string.format(lang("translate_3722"),b,a.select_level))end local d=g.mainData.userdata.currentConfig[
"godAnimal_trayGold_number"]local e=a.arm.trayGold_rank*d[2]+a.select_level local f=g.databaseManager.godAnimalTrayGoldUpReader:getRowById(
e)a._lb_giftNum:setText("+"..f["trayGold_gift_point"])local h=f["trayGold_all_atts"]or{}if#h>0 then a.panel_attr_before:setVisible(
false)a.panel_attr_after:setVisible(false)local i=lang("translate_1773")local j=#h for k,l in pairs(h)do local m=g.databaseManager.affixReader:getName(
l[1])i=i..m..": "..l[2]if k<j then i=i.."\n"end end a.label_attr_all:setText(i)local n,o=a.arm:getTrayGoldRankAndLevel()
local p,q=GodAnimalTrayGoldUtil:getTrayGoldAttr(a.arm,n,o)a.attrMap_before=q local r,s=a.arm:getNextTrayGoldRankAndLevel()
local t=GodAnimalTrayGoldUtil:getTrayGoldAttr(a.arm,r,s)a.attrMap_after=t else a:updateAttrLayer()end end end function
updateAttrLayer(a)a.panel_attr_before:setVisible(true)a.label_attr_all:setText("")local b,c=a.arm:getTrayGoldRankAndLevel()
local d,e=GodAnimalTrayGoldUtil:getTrayGoldAttr(a.arm,b,c)a.attrMap_before=e if(a.arm:isTrayGoldMax())then a.label_level_after:setText(
" ")a.panel_attr_after:setVisible(false)a._panel:getUIByName("Image_jiantou1"):setVisible(false)for f=1,5 do local h=d[f]
if h then local i=h[1]local j=h[2]local k local l if i~=9999999 then k=g.databaseManager.affixReader:getName(i)l=g.databaseManager.affixReader:getShowValue(
i,j)else k=lang("translate_3723")l=j end a["label_attr_name"..f]:setText(k)a["label_attr_before"..f]:setText(l)else a[
"label_attr_name"..f]:setText("")a["label_attr_before"..f]:setText("")end end return end a.panel_attr_after:setVisible(
true)local m=GodAnimalTrayGoldUtil:getTrayGoldAttr(a.arm,b,a.select_level)a.attrMap_after=m for n=1,5 do local o=m[n]
local p=a._panel:getUIByName("Image_jiantou2_"..n)if o then local q=o[1]local r=o[2]local s if q==9999999 then a[
"label_attr_after"..n]:setText(r)a["label_attr_name"..n]:setText(lang("translate_3723"))local t=e[q]if t then a[
"label_attr_before"..n]:setText(t)else a["label_attr_before"..n]:setText("0")end else s=g.databaseManager.affixReader:getShowValue(
q,r)a["label_attr_after"..n]:setText(s)local u=g.databaseManager.affixReader:getName(q)a["label_attr_name"..n]:setText(u)
local v=e[q]if v then local w=g.databaseManager.affixReader:getShowValue(q,v)a["label_attr_before"..n]:setText(w)else a[
"label_attr_before"..n]:setText("0")end end p:setVisible(true)else a["label_attr_name"..n]:setText("")a[
"label_attr_before"..n]:setText("")a["label_attr_after"..n]:setText("")p:setVisible(false)end end end function updateDes(
a)if(a.arm:isTrayGoldMax())then a.label_gold_condition:setText(lang("translate_3724"))a:setCanTrayGoldUp(false)else if a.arm:isPurpleGoldMax()
then if a.select_level>a.arm["trayGold_level"]+1 then a:setCanTrayGoldUp(false)else local b=g.mainData.userdata.currentConfig.godAnimal_trayGold_limit
if a.arm.reinforce_level<b then a:setCanTrayGoldUp(false)a.label_gold_condition:setText(string.format(lang(
"translate_4226"),b))else a.label_gold_condition:setText("")a:setCanTrayGoldUp(true)end end else a.label_gold_condition:setText(
lang("translate_4227"))a:setCanTrayGoldUp(false)end end end _B(_M,"onBagChange",1289,"setCanOperate",3741)function
playUpLevelEffect(a,b)local c=a.arm.trayGold_level local d=nil local e=nil local f="anjinTX_dianliang1"local g=10 if c==
0 then d=a["panel_rank"..a.arm["trayGold_rank"]]e=ccp(70,70)else d=a["panel_rank"..a.arm["trayGold_rank"]+1]e=ccp(70,70)
end AudioEngine.playEffectByID(540)local h=UIEffectUtil:playArmatureOnce(f,nil,e,1,d,1,nil,nil,1.8)local i=function()
FormationTipUtil:showFcTip()a:setCanOperate(true)if b then b()end end UIEffectUtil:delayDoCallback(d,g,i)end function
playUpRankEffect(a,b)local c=a["panel_rank"..a.arm["trayGold_rank"]]local d="anjinTX_dianliang1"local e=10 AudioEngine.playEffectByID(
541)UIEffectUtil:playArmatureOnce(d,nil,ccp(70,70),1,c,0,function()local d=a["panel_rank"..a.arm["trayGold_rank"]]
AudioEngine.playEffectByID(542)UIEffectUtil:playArmatureOnce("anjinTX_dianliang2",nil,ccp(70,70),1,d,0,function()if b
then b()end end)UIEffectUtil:delayDoCallback(c,45,function()UIEffectUtil:playArmature("hero_colorgold_effect",nil,ccp(75,
76),1,d,0,nil,nil,1.1)end)end,nil,1.2)UIEffectUtil:delayDoCallback(c,e,function()end)end function showUpTrayGoldOkPanel(
a)local b={}b["arm"]=a.arm b["attr_before"]=a.attrMap_before_temp b["attr_after"]=a.attrMap_after_temp b["id_before"]=a.arm[
"dbItem"]["before_trayGold"]or a.arm["dbItem"]["id"]g.moduleManager.open(g.panelNameConst.armTrayGoldOkPanel,b)a:setCanOperate(
true)end function onButtonYulan(a)g.moduleManager.open(g.panelNameConst.godAnimalTrayGoldNewArmPanel,a.arm)end function
onButtonTrayGold(a)a.attrMap_before_temp=a.attrMap_before a.attrMap_after_temp=a.attrMap_after local b=function(b)a:updateValue()
a:updateLihuiSprite(b)a:updateMaterials()a:setCanOperate(a.isCanOperate)end local c=nil if(a.is_level_up)then c=function()
a.select_level=a.arm["trayGold_level"]+1 a:playUpLevelEffect(b)end else c=function()a.select_level=a.arm[
"trayGold_level"]+1 a:playUpRankEffect(function()a:showUpTrayGoldOkPanel()b(true)end)end end if a._proxy:sendGodAnimalToTrayGold(
a.arm,c)then a:setCanOperate(false)else a:setCanOperate(true)end end function onPanelItem1(a)local b=g.mainData.userdata.currentConfig[
"godAnimal_trayGold_number"]local c=a.arm.trayGold_rank*b[2]+a.select_level local d=a.arm.dbItem local e=d[
"trayGold_cost_item"]if e then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=e})end end function
onPanelItem2(a)local b=g.mainData.userdata.currentConfig["godAnimal_trayGold_number"]local c=a.arm.trayGold_rank*b[2]+a.select_level
local d=a.arm.dbItem local e=d["trayGold_cost_item2"]if e then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type
="item",data=e})end end function onPanelAttr(a,b)local c=g.mainData.userdata.currentConfig["godAnimal_trayGold_number"]
local d=nil if b==c[1]then d=a.arm.dbItem.trayGold_union1 end g.moduleManager.open(g.panelNameConst.godAnimalTrayGoldAttrPanel,{
rank=b,arm=a.arm,trayGold_gift=gift,trayGold_union=d})end _B(_M,"createTabSound",7127)function createEventTable(a)local
b={}b["Button_back"]=function()a:close()end b["Button_level"]=function()a:onButtonTrayGold()end b["Button_gift"]=
function()if a.arm.trayGoldRoute==0 then g.moduleManager.open(g.panelNameConst.godAnimalTrayGoldRoutePanel,a.arm)else g.moduleManager.open(
g.panelNameConst.godAnimalTrayGoldGiftPanel,{a.arm})end end b["Button_yulan"]=function()a:onButtonYulan()end b[
"Panel_item1"]=function()a:onPanelItem1()end b["Panel_item2"]=function()a:onPanelItem2()end b["Panel_effect1"]=function()
a:onPanelAttr(1)end b["Panel_effect2"]=function()a:onPanelAttr(2)end b["Panel_effect3"]=function()a:onPanelAttr(3)end
return b end function getName(a)return g.panelNameConst.godAnimalTrayGoldPanel end end)
