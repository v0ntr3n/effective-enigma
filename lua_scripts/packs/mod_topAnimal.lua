local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/topAnimal/TopAnimalMainPanel",function(...) module(...,_SU"BasePanel",_PS)TopAnimalInfoUIAdapter=_RM"topAnimal.component.TopAnimalInfoUIAdapter"TopAnimalStrengthUIAdapter=_RM"topAnimal.component.TopAnimalStrengthUIAdapter"TopAnimalAdvanceStarUIAdapter=_RM"topAnimal.component.TopAnimalAdvanceStarUIAdapter"TopAnimalGuideUIAdapter=_RM"topAnimal.component.TopAnimalGuideUIAdapter"TopAnimalAdvanceStarView=_RM"topAnimal.component.TopAnimalAdvanceStarView"TopAnimalArmatureView=_RM"topAnimal.component.TopAnimalArmatureView"FormationProxy=_RM"formation.FormationProxy"TopAnimalProxy=_RM"topAnimal.TopAnimalProxy"ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"FormationUtil=_RM"heroFormation.FormationUtil"TabButtonList=require"ui.TabButtonList"CircularQueue=require"lib.CircularQueue"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"FormationTipUtil=_RM"heroFormation.FormationTipUtil"UIEffectUtil=require"ui.UIEffectUtil"PAGE_INFO=1 PAGE_STRENGTH=2 PAGE_ADVANCE=3 PAGE_GUIDE=4 page=nil TYPE_DEFAULT=0 TYPE_FORMATION=1 type=nil CHOOSE_FORMATION=1 CHOOSE_PROTECTION=2 adapterMap={}adapterMap[PAGE_INFO]=TopAnimalInfoUIAdapter adapterMap[PAGE_STRENGTH]=TopAnimalStrengthUIAdapter adapterMap[PAGE_ADVANCE]=TopAnimalAdvanceStarUIAdapter adapterMap[PAGE_GUIDE]=TopAnimalGuideUIAdapter resourcesUIMap={}resourcesUIMap[PAGE_INFO]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_STRENGTH]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_ADVANCE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_GUIDE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}currentAdapterClass=nil adapterInsMap=nil
function ctor(a,b,c)super.ctor(a,b,c)a._resourcesUI=nil a.adapterInsMap={}a.item=c.item a.page=c.page or PAGE_INFO a.type=c.type or TYPE_DEFAULT a.choose_type=c.choose_type or CHOOSE_FORMATION a.protection_id=c.protection_id a.is_other_view=c.is_other_view or false c.itemList=nil a:initQueue(c.itemList)a.formationProxy=FormationProxy:ins()a.topAnimalProxy=TopAnimalProxy:ins()a:dataReady()end
_B(_M,"dataReady",3664)
function initLayout(a)a.panel=g.baseJsonUI:new"UI_topLevelAnimal_main"a:addWidget(a.panel)a.redP={}a.label_name=a.panel:getUIByName"Label_name"a.label_pinji=a.panel:getUIByName"Label_pinji"a.label_position=a.panel:getUIByName"Label_position"a.button_change=a.panel:getUIByName"Button_change"a.button_takeOff=a.panel:getUIByName"Button_takeOff"a.panel_topAnimal=a.panel:getUIByName"Panel_godAnimal"a.strengthRp=a.panel:getUIByName"Image_level_redpoint"a.advanceStarRp=a.panel:getUIByName"Image_shengxing_redpoint"a.img_change_red=a.panel:getUIByName"Image_change_redpoint"a.img_change_red:setVisible(false)a.panel_star=a.panel:getUIByName"Panel_star"a.redP[PAGE_STRENGTH]={redP=a.strengthRp,cb=function(...)local b=a.topAnimalProxy:getCanLevelUp(a.item)return b end}a.redP[PAGE_ADVANCE]={redP=a.advanceStarRp,cb=function(...)local b=a.topAnimalProxy:getCanStarUp(a.item)return b end}a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.godArmArmatrueView=TopAnimalArmatureView:new()a.panel_topAnimal:addChild(a.godArmArmatrueView)a._effect_util=ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel)a._star=TopAnimalAdvanceStarView:new()a._star:regUI(a.panel_star,260)a._star:setStarNum(a.item.star_level)if a.queue==nil then a.panel:getUIByName"Button_left":setVisible(false)a.panel:getUIByName"Button_right":setVisible(false)end end
function refreshButton(a)do return end if a:checkOpenGold()then a.bt_gold:setVisible(true)a.img_gold_red:setVisible(true)else a.bt_gold:setVisible(false)a.img_gold_red:setVisible(false)end if false and a:checkOpenDarkGold()then a.bt_darkGold:setVisible(true)a.img_darkGold_red:setVisible(true)else a.bt_darkGold:setVisible(false)a.img_darkGold_red:setVisible(false)end if false and a:checkOpenPurpleGold()then a.bt_purpleGold:setVisible(true)a.img_purpleGold_red:setVisible(true)else a.bt_purpleGold:setVisible(false)a.img_purpleGold_red:setVisible(false)end if a.item:isCanUpColorGold()then a.bt_colorGold:setVisible(true)if a.topAnimalProxy:isTopAnimalCanToColorGold(a.item)then a.img_colorGold_red:setVisible(true)else a.img_colorGold_red:setVisible(false)end else a.bt_colorGold:setVisible(false)end if a.item:isCanUpTrayGold()then a.bt_trayGold:setVisible(true)if a.topAnimalProxy:isTopAnimalCanToTrayGold(a.item)or a.topAnimalProxy:isTrayGoldGiftRedPoint(a.item)then a.img_trayGold_red:setVisible(true)else a.img_trayGold_red:setVisible(false)end else a.bt_trayGold:setVisible(false)end end
function goldRedPoint(a)local b=a.topAnimalProxy:getStateRankData(a.item)a.img_gold_red:setVisible(TopAnimalRedAndGoldUtil:isTopAnimalCanToRedGold(a.item,b))end
function darkGoldRedPoint(a)a.img_darkGold_red:setVisible(a.topAnimalProxy:isTopAnimalCanToDarkGold(a.item))end
function purpleGoldRedPoint(a)a.img_purpleGold_red:setVisible(a.topAnimalProxy:isTopAnimalCanToPurpleGold(a.item))end
function checkOpenGold(a)if g.itemFactory:getRecord(a.item.dbItem.prototype).quality>=g.itemQualityConst.ITEN_QUALITY_GOLD then return false end if a.item.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_ORANGE and g.mainData.userdata.level>=g.mainData.userdata.currentConfig.topAnimal_gold_open then return true end return false end
_B(_M,"checkOpenDarkGold",4175,"checkOpenPurpleGold",4174,"initQueue",3950,"touchChangePet",3156)
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_change=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_takeOff=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_left=g.soundConst.SOUND_CHANGE_PAGE_BTN b.Button_right=g.soundConst.SOUND_CHANGE_PAGE_BTN return b end
function createEventTable(a)local b={}b.Button_back=function()a:close()end b.Button_change=function()a:onButtonChange()end b.Button_takeOff=function()a:onButtonTakeOff()end b.Button_left=function()a:leftHandler()end b.Button_right=function()a:rightHandler()end return b end
function onButtonColorGold(a)local b=function(...)a:setItem()a.uiAdapter:update(a.item)end if a.topAnimalProxy:isTopAnimalCanEnterColorGold(a.item,true)then g.moduleManager.open(g.panelNameConst.topAnimalColorGoldPanel,{a.item,b})end end
function onButtonTrayGold(a)local b=function(...)a:setItem()a.uiAdapter:update(a.item)end if a.topAnimalProxy:isTopAnimalCanEnterTrayGold(a.item,true)then g.moduleManager.open(g.panelNameConst.topAnimalTrayGoldPanel,{a.item,b})end end
function addNoter(a)regNotification(g.noteConst.HERO_REMOVE_ARMING_OK,a.close,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)regNotification(g.noteConst.TOPANIMAL_BACK_UPDATE,a.onBackPanel,a)end
function removeNoter(a)removeNotification(g.noteConst.HERO_REMOVE_ARMING_OK,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.TOPANIMAL_BACK_UPDATE,a)end
_B(_M,"onBackPanel",1565,"bagUpdate",188,"leftHandler",2960,"rightHandler",2958)
function onButtonChange(a)if a.type==TYPE_FORMATION then local b=a.item.formationBind local c=function()a:close()end if b then g.moduleManager.open(g.panelNameConst.topAnimalChoosePanel,{index=a.item.index,sure_back=c})elseif a.item.protectionPos then g.moduleManager.open(g.panelNameConst.topAnimalChoosePanel,{use_type=a.choose_type,id=a.protection_id,sure_back=c})end end end
function onButtonTakeOff(a)if a.type==TYPE_FORMATION then if a.choose_type==CHOOSE_FORMATION then a.formationProxy:sendRemoveTopAnimal(a.item,a.item.index,function()a:close()end)end end end
function onGold(a)g.moduleManager.open(g.panelNameConst.topAnimalRedAndGoldPanel,a.item)end
function onDarkGold(a)g.moduleManager.open(g.panelNameConst.topAnimalDarkGoldPanel,{a.item})end
function onPurpleGold(a)if a.item.route>0 then g.moduleManager.open(g.panelNameConst.topAnimalPurpleGoldPanel,{a.item})else g.moduleManager.open(g.panelNameConst.topAnimalPurpleGoldRoutePanel,{a.item})end end
function setItem(a)a.button_change:setVisible(false)a.button_takeOff:setVisible(false)if a.type==TYPE_DEFAULT then a.button_change:setVisible(false)a.button_takeOff:setVisible(false)else a.button_change:setVisible(true)a.button_takeOff:setVisible(true)end a.label_name:setText(a.item.dbItem.name)local b=ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem.quality))a.label_name:setColor(b)g.util.addLabelStroke(a.label_name,ccc3(0x88,0x34,0x32))a.label_pinji:setText(a.item.dbItem.item_class)if a.is_other_view then a.label_position:setText""end if a.item:getIsBindFormation()then a.label_position:setVisible(true)else a.label_position:setVisible(false)end a:addTopAnimalView()a:updateRedPoint()a:updateTopAnimalAdvanceStarView()end
_B(_M,"setPage",2913)
function initTabButtons(a,b)local c=a.panel:getUIByName"Button_information"local d=a.panel:getUIByName"Button_levelUp"local e=a.panel:getUIByName"Button_shengxing"local f=a.panel:getUIByName"Button_huoqutujing"a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff))a.tabButtons:setAllDefaultSound()local g={c,d,e,f}a.btnList=g local h={}h[c]=function()a:_tabBtnsHandler(1)end h[d]=function()a:_tabBtnsHandler(2)end h[e]=function()a:_tabBtnsHandler(3)end h[f]=function()a:_tabBtnsHandler(4)end a.tabButtons:setButtons(h)a.tabButtons:setDefaultSelect(g[b])a.tabButtons:setBtnList(g)a:setTabBtnListVisible()end
_B(_M,"_tabBtnsHandler",1503)
function setTabBtnListVisible(a)a.tabButtons:resetBtnVisible()local b={}if a.is_other_view then b[PAGE_STRENGTH]=true b[PAGE_ADVANCE]=true b[PAGE_GUIDE]=true end if next(b)then a.tabButtons:setBtnVisible(b)end end
_B(_M,"showUIAdapter",5010)
function getUIAdapter(a,b)local c=a.adapterInsMap[b]if c==nil then local d=adapterMap[b]c=d:new()a.adapterInsMap[b]=c a.panel:addChild(c.panel)c.is_other_view=a.is_other_view c:setItem(a.item)c.topAnimalMainPanel=a else c:update(a.item)end c.panel:setVisible(true)return c end
_B(_M,"addResourceUI",4511,"addTopAnimalView",4545)
function updateRedPoint(a)for b=2,3 do local c=a.redP[b]c.redP:setVisible(c.cb())end end
_B(_M,"updateRedPointById",2871,"onLevelUp",2785,"playLvUpEffect",774,"playFlashEffect",192,"updateTopAnimalAdvanceStarView",1069)
function getName(a)return g.panelNameConst.topAnimalMainPanel end
function close(a)if a.type==TYPE_FORMATION then FormationTipUtil:showFcTip()g.mainData.heroFormationData:clearTopAnimalRedP()sendNotification(g.noteConst.FORMATION_TOPANIMAL_CHG_OK)end super.close(a)end
function clear(a)a.godArmArmatrueView:dispose()a._star:dispose()a:removeNoter()a:removeRes()if a._resourcesUI then a._resourcesUI:dispose()a._resourcesUI=nil end a.currentAdapterClass=nil a.uiAdapter=nil for b,c in pairs(a.adapterInsMap)do c:dispose()end a.adapterInsMap=nil if a._effect_util then a._effect_util:dispose()a._effect_util=nil end g.util:reload_scripts_dir(g.scriptPath,"/game/modules/topAnimal")end
if not _patchedRecheck4LoadRes_scripts_game_modules_topAnimal_TopAnimalMainPanel_lua_V1 then _patchedRecheck4LoadRes_scripts_game_modules_topAnimal_TopAnimalMainPanel_lua_V1=true function loadRes(a)g.assetManager:loadRes"common/wujiangshengji_shengji_down"g.assetManager:loadRes"common/wujiangshengji_shengji_up"g.assetManager:loadRes"common/qianghuajinglianTX"g.assetManager:loadRes"common/wjlihuisjTX_renwu"end function removeRes(a)g.assetManager:removeRes"common/wujiangshengji_shengji_down"g.assetManager:removeRes"common/wujiangshengji_shengji_up"g.assetManager:removeRes"common/qianghuajinglianTX"g.assetManager:removeRes"common/wjlihuisjTX_renwu"end end end)
_R("game/modules/topAnimal/TopAnimalProxy",function(...) module(...,_SC"BaseProxy",_PS)
GodAnimalRedAndGoldUtil=_RM"godAnimal.upRedAndGold.GodAnimalRedAndGoldUtil"
ItemFactory=_RS("item.ItemFactory"):ins()
_ins=nil
_B(_M,"ins",951,"ctor",4341)
function reinforce(a,b,c)
g.network:sendMsg(g.netConst.CS_TOP_ANIMAL_REINFORCE,function(c,d)a:onReinforce(c,d,b)end,{b.id,c})
end
function onReinforce(a,b,c,d)
local e=b["exp"]
local f=b["newlv"]
b["addExp"]=e-d.reinforce_exp
d:setReinforceLevel(f,e)
if d["protectionPos"]then
g.mainData.heroFormationData:setAttrProtectionCalculateFlag()
end
sendNotification(g.noteConst.TOPANIMAL_REINFORCE_OK,b)
end
function starUp(a,b,c)
g.network:sendMsg(g.netConst.CS_TOP_ANIMAL_STAR,function(d,e)a:onStarUp(d,e,b,c)end,{b.id})
end
function onStarUp(a,b,c,d,e)
local f,h,i=d:getReinforceExp()
d:setStarLevel(d.star_level+1)
g.spendManager:spendByInfo(g.priceTypeConst.COPPER,e)
if d["protectionPos"]then
g.mainData.heroFormationData:setAttrProtectionCalculateFlag()
end
sendNotification(g.noteConst.TOPANIMAL_STARUP_OK,b)
end
_B(_M,"progress",8301,"onProgress",5190,"getCanLevelUp",7053,"getCanTouchLevelUp",7351)
function getCanStarUp(a,b,c)
if(b.star_level>=b:getStarMax())then
if(c)then g.alertSuspend:showAlert(lang("pet_9"))end
return false
end
if b.reinforce_level<b["dbItem"]["star_need_level"][b.star_level+1]then
if(c)then g.alertSuspend:showAlert(lang("pet_10"))end
return false
end
local d=b.dbItem
local e=b.star_level+1
if d["star_cost_coin"][e]>g.mainData.userdata.copper then
if(c)then g.alertSuspend:showAlert(lang("pet_11"))end
return false
end
local f=d["star_cost"][e]
local h=d["star_cost_num"][e]
local i=g.mainData.bagData:getNumByTempId(f)
local j=h<=i
if(c)and not j then g.alertSuspend:showAlert(lang("pet_12"))end
return j
end
function getCanProgress(a,b)
do return false end
local c,d,e=b:getProgressExp()
if(c>=b:getProgressMax())then
return false,"level_limit"
end
if b.reinforce_level<b["dbItem"]["progress_need_level"][b.progress_level+1]then
if(isShowAlert)then g.alertSuspend:showAlert(lang("pet_10"))end
return false,"strenth_level_not_enough"
end
local f=e-d
local h=0
for i=1,3 do
local j=a.progressItemList[i]
local k=g.mainData.bagData:getNumByTempId(j)
local l=ItemFactory:getRecord(j)
h=h+l["enhance_provide_exp"]*k
end
if(f>h)then
return false,"item_limit"
end
return true
end
function getCanTouchProgress(a,b)
do return false end
local c,d,e=b:getProgressExp()
if(c>=b:getProgressMax())then
return false,"level_limit"
end
if b.reinforce_level<b["dbItem"]["progress_need_level"][b.progress_level+1]then
if(isShowAlert)then g.alertSuspend:showAlert(lang("pet_10"))end
return false,"strenth_level_not_enough"
end
local f=e-d
local h=0
for i=1,3 do
local j=a.progressItemList[i]
local k=g.mainData.bagData:getNumByTempId(j)
local l=ItemFactory:getRecord(j)
h=h+l["enhance_provide_exp"]*k
end
if h==0 then
return false,"item_limit"
end
return true
end
_B(_M,"getTopAnimalItemMaterialNum",1615)
function getStateRankData(a,b)
local c={}
c["level"]=0
c["rank"]=0
c["flag"]=3
return c
end
function getNoOperationTopAnimal(a,b)
local c=g.mainData.bagData:getTopAnimals()
local d={}
for e,f in ipairs(c)do
if(gopAnimal_id==f["templateId"])and(not f:isReinforced())and(f.star_level==0)then
table.insert(d,f)
end
end
return d
end end)
_A("game/modules/topAnimal/TopAnimalSkillPreviewItem","game/modules/godAnimal/GodAnimalSkillPreviewItem")
_R("game/modules/topAnimal/TopAnimalSkillPreviewPanel",function(...) module(...,_SU"BasePanel",_PS)
TopAnimalSkillPreviewItem=_RM"topAnimal.TopAnimalSkillPreviewItem"
_B(_M,"ctor",2787,"initPanel",3805)
function initComp(a)
local b={}
local c
for d,e in ipairs(a.data.angry_atk)do
if c~=e then
table.insert(b,{d-1,e})
c=e
end
end
local f=a.panel:getUIByName("ListView_preview")
f:setDirection(1)
f:setTouchEnabled(true)
f:setBounceEnabled(true)
for g,h in ipairs(b)do
item=TopAnimalSkillPreviewItem:new()
item:setData(h)
f:pushBackCustomItem(item)
end
end
function getName(a)return g.panelNameConst.topAnimalSkillPreviewPanel end
_B(_M,"clear",221) end)
_R("game/modules/topAnimal/TopAnimalView",function(...) module(...,seeall("lib.Class"),_PS)
FormationProxy=_RM"formation.FormationProxy"
PageNavigator=_RU"PageNavigatorUI"
HeroBuddyCell=_RM"heroBuddy.component.HeroBuddyCell"
TopAnimalArmatureView=_RM"topAnimal.component.TopAnimalArmatureView"
TopAnimalAdvanceStarView=_RM"topAnimal.component.TopAnimalAdvanceStarView"
TopAnimalItemIcon=_RS"itemIcon.TopAnimalItemIcon"
UIEffectUtil=_RU"UIEffectUtil"
INDEXES={1,2,3,4}
_B(_M,"ctor",4041,"loadEffect",2,"removeEffect",2)
function regNote(a)regNotification(g.noteConst.FORMATION_TOPANIMAL_CHG_OK,a.update,a)end
function removeNote(a)removeNotification(g.noteConst.FORMATION_TOPANIMAL_CHG_OK,a)end
function initLayout(a)
a.ui=g.baseJsonUI:new("UI_topLevelAnimal_base")
a.nameLab=a.ui:getUIByName("Label_name")
a.pinjiLab=a.ui:getUIByName("Label_pinji")
a.changeBtn=a.ui:getUIByName("Button_change")
a.takeOffBtn=a.ui:getUIByName("Button_takeOff")
a.protecionBtn=a.ui:getUIByName("Button_protection")
a.protecionBtn:setVisible(false)
a.skillBg1=a.ui:getUIByName("Image_skillBg1")
a.skillBg2=a.ui:getUIByName("Image_skillBg2")
a.skill1=a.ui:getUIByName("Image_skill1")
a.skill2=a.ui:getUIByName("Image_skill2")
a.lhPnl=a.ui:getUIByName("Panel_lh")
a.levelLab=a.ui:getUIByName("Label_level")
a.skillRate=a.ui:getUIByName("Label_skillRate")
a.starPnl=a.ui:getUIByName("Panel_star")
a.topAnimalPnl=a.ui:getUIByName("Panel_godAnimalTouch")
a.topAnimalCarrer=a.ui:getUIByName("Panel_career")
a.btnSkillRate=a.ui:getUIByName("Button_skillRate")
a.btnSkillRate:setVisible(false)
a.existPnl=a.ui:getUIByName("Panel_exist")
a.emptyPnl=a.ui:getUIByName("Panel_empty")
a.changeRedP=a.ui:getUIByName("Image_change_redpoint")
a.emptyImg=a.ui:getUIByName("Image_empty")
a.starComp=TopAnimalAdvanceStarView:new()
a.starComp:regUI(a.starPnl,0)
local b,c,d={},{},{}
for e=1,4 do
b[e]=a.ui:getUIByName("Label_attr_"..e)
c[e]=a.ui:getUIByName("Label_addAttr_left_"..e)
d[e]=a.ui:getUIByName("Label_addAttr_right_"..e)
end
a.baseAttr=b
a.baseAdd=c
a.rateAdd=d
a.iconCarrer=ImageView:create()
a.topAnimalCarrer:addChild(a.iconCarrer)
a.TopAnimalArmatureView=TopAnimalArmatureView:new()
a.lhPnl:addChild(a.TopAnimalArmatureView)
a.ui:addEvent(a:createEventTable())
a.ui:addTouchBeginSoundMap(a:createTabSound())
for f=1,#INDEXES do
a["image_add"..f]=a.ui:getUIByName("Image_add"..f)
a["image_chose"..f]=a.ui:getUIByName("Image_chose"..f)
a["image_head"..f]=a.ui:getUIByName("Image_head"..f)
UIEffectUtil:playFadeOutAndFadeIn(a["image_add"..f],1.5,1.5)
if a["icon_head"..f]then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
a["icon_head"..f]=TopAnimalItemIcon:new()
a["image_head"..f]:addChild(a["icon_head"..f],1)
end
end
function updateIcon(a)
for b=1,#INDEXES do
local c=g.mainData.heroFormationData:getTopAnimalData()[b]
if c then
a["icon_head"..b]:setItemInfo(c,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
a["icon_head"..b]:setVisible(true)
a["image_add"..b]:setVisible(false)
else
a["icon_head"..b]:setVisible(false)
a["image_add"..b]:setVisible(true)
end
end
end
function update(a)
local b=a:getItemData()
a.item=b
for c=1,#INDEXES do
a["image_chose"..c]:setVisible(c==a.index)
end
a.changeRedP:setVisible(false)
if b then
a.existPnl:setVisible(true)
a.emptyPnl:setVisible(false)
a.levelLab:setText(string.format("LV.%d",b.reinforce_level))
a.starComp:setStarNum(b.star_level)
if b.dbItem.position==1 then
a.iconCarrer:loadTexture(g.resPathConst.GameImage.."career/career_1.png")
else
a.iconCarrer:loadTexture(g.resPathConst.GameImage.."career/career_4.png")
end
local d=b.dbItem
a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d.quality)))
if b.progress_level>0 then
a.nameLab:setText(string.format("%s +%d",d.name,b.progress_level))
else
a.nameLab:setText(d.name)
end
g.util.addLabelStroke(a.nameLab,ccc3(0x88,0x34,0x32))
a.pinjiLab:setText(d.item_class)
local e=b.attrMap
local f=b.progressAttrMap
local h=b.attrRate
local i=g.databaseManager.affixReader
for j=1,4 do
local k=e[j][1]
local l=b:getAttr(k)
a.baseAttr[j]:setText(math.floor(l))
a.baseAdd[j]:setText(string.format("%s:%d",i:getAffixNameById(f[j][1]),f[j][2]))
a.rateAdd[j]:setText(string.format("%d(%d%%)",math.floor(l*h),h*100))
end
if(b["dbItem"]["lh_id"])then
a.TopAnimalArmatureView:addLihui(b["dbItem"]["lh_id"])
else
a.TopAnimalArmatureView:addArmature(b["dbItem"]["motion_id"])
end
local m=b["dbItem"].com_atk
local n=b["dbItem"].angry_atk[b.star_level+1]
if b.dbItem.quality>=12 then
n=b.dbItem.gildGold_skill or n
elseif b.dbItem.quality>=11 then
n=b.dbItem.trayGold_skill or n
elseif b.dbItem.quality>=10 then
n=b.dbItem.colorGold_skill or n
elseif b.dbItem.quality>=9 then
n=b.dbItem.purpleGold_skill or n
elseif b.dbItem.quality>=8 then
n=b.dbItem.darkGold_skill or n
elseif b.dbItem.quality>=7 then
n=b.dbItem.gold_skill or n
end
a.skill1:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,g.databaseManager.skillReader:getRowById(m)["icon"]))
a.skill2:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,g.databaseManager.skillReader:getRowById(n)["icon"]))
local o=g.databaseManager.skillReader:getRowById(n)
local p=1
if(#b.dbItem["attribute_init_fightNum_times"]>0)then
p=0
local q=math.floor(g.mainData.userdata.fc/10000)
for r=#b.dbItem["attribute_init_fightNum_times"],1,-1 do
local s=b.dbItem["attribute_init_fightNum_times"][r]
if q>s[1]then
local t=q-s[1]
p=p+s[2]/10000*t
q=s[1]
end
end
end
a.skillRate:setText("")
g.floatTipsManager:regNode(a.skillBg1,g.floatTipsTypeConst.GODANIMAL_SKILL_TYPE,{m,b})
g.floatTipsManager:regNode(a.skillBg2,g.floatTipsTypeConst.GODANIMAL_SKILL_TYPE,{n,b})
else
a.existPnl:setVisible(false)
a.emptyPnl:setVisible(true)
end
a:updateIcon()
end
_B(_M,"playChooseSound",2428)
function getItemData(a)return g.mainData.heroFormationData:getTopAnimalData()[a.index or 1]end
function createEventTable(a)
local b={}
b["Panel_godAnimalTouch"]=function()g.moduleManager.open(g.panelNameConst.topAnimalMainPanel,{item=a.item,type=1})end
b["Image_empty"]=function()
g.moduleManager.open(g.panelNameConst.topAnimalChoosePanel,{index=a.index})
end
b["Button_skillRate"]=function()g.moduleManager.open(g.panelNameConst.godAnimalSkillRatePanel)end
b["Button_change"]=function()g.moduleManager.open(g.panelNameConst.topAnimalChoosePanel,{index=a.index})end
b["Button_takeOff"]=function()a.proxy:sendRemoveTopAnimal(a.item,a.index)end
b["Button_protection"]=function()g.moduleManager.open(g.panelNameConst.topAnimalProtectionPanel,{call_back=function()
a:update()
end})end
b["Image_head1"]=function()a.index=1 a:update()end
b["Image_head2"]=function()a.index=2 a:update()end
b["Image_head3"]=function()a.index=3 a:update()end
b["Image_head4"]=function()a.index=4 a:update()end
b["Button_left"]=function()a.index=INDEXES[(a.index-2)%#INDEXES+1]a:update()end
b["Button_right"]=function()a.index=INDEXES[a.index%#INDEXES+1]a:update()end
return b
end
_B(_M,"createTabSound",7398,"dispose",2081) end)
_R("game/modules/topAnimal/component/TopAnimalAdvanceStarUIAdapter",function(...) module(...,seeall"lib.Class",_PS)GodAnimalProgressItemSlot=_RM"godAnimal.component.GodAnimalProgressItemSlot"TopAnimalProxy=_RM"topAnimal.TopAnimalProxy"PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"topAnimalMainPanel=nil panel=nil
function ctor(a)a.proxy=TopAnimalProxy:ins()a:initLayout()a:regNote()end
function regNote(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)regNotification(g.noteConst.TOPANIMAL_STARUP_OK,a.onStarUp,a)end
function removeNote(a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.TOPANIMAL_STARUP_OK,a)end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_topLevelAnimal_starUp"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.pl_star=a.panel:getUIByName"Panel_star"a.pl_starNext=a.panel:getUIByName"Panel_starNext"a.label_name1=a.panel:getUIByName"Label_name1"a.label_num1=a.panel:getUIByName"Label_num1"a.label_name2=a.panel:getUIByName"Label_name2"a.label_num2=a.panel:getUIByName"Label_num2"a.label_des=a.panel:getUIByName"Label_max"a.label_cost=a.panel:getUIByName"Label_cost"a.image_silver=a.panel:getUIByName"Image_cost"a.image_skill=a.panel:getUIByName"Image_unlockSkill"a.label_skillName=a.panel:getUIByName"Label_skillName"a.image_point=a.panel:getUIByName"Image_point"a.panel_cost=a.panel:getUIByName"Panel_cost"a.listView=a.panel:getUIByName"ListView_skill"a.label_levelRequire=a.panel:getUIByName"Label_levelRequire"a.label_name1:setText" "a.label_name2:setText" "a.label_num1:setText" "a.label_num2:setText" "g.util.addLabelStrokeHex(a.label_cost,"5c3320")for b=1,4 do a[string.format("label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_att_name%s",b))a[string.format("label_att_old%s",b)]=a.panel:getUIByName(string.format("Label_att_old%s",b))a[string.format("label_att_new%s",b)]=a.panel:getUIByName(string.format("Label_att_new%s",b))a[string.format("image_point%s",b)]=a.panel:getUIByName(string.format("Image_point%s",b))end a.button_starUp=a.panel:getUIByName"Button_starUp"a.button_starUp:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a:initSlot()a.star1=PetAdvanceStarView:new()a.star2=PetAdvanceStarView:new()a.star1:regUI(a.pl_star,180,nil,-12,nil,30,30)a.star2:regUI(a.pl_starNext,180,nil,-12,nil,30,30)end
function createEventTable(a)local b={}b.Button_starUp=function()a:onButtonStarUp()end b.Image_frame1=function()a:onTouchSlot1()end b.Image_frame2=function()a:onTouchSlot2()end return b end
function createTabSound(a)local b={}b.Button_starUp=g.soundConst.SOUND_UI_NORMAL_CLICK b.Image_frame1=58 b.Image_frame2=58 return b end
_B(_M,"setItem",1243,"update",1243)
function onBagChange(a)local b=a.item.star_level+1 if a.item:getStarMax()==a.item.star_level then a.label_num1:setVisible(false)a.label_num2:setVisible(false)a.slot_1 ._ui:setVisible(false)a.slot_2 ._ui:setVisible(false)return end a.item_id_1,a.item_id_2=a.record.star_cost[b],0 local c,d=a.record.star_cost_num[b],0 a.slot_1:addContent(a.item_id_1)a.label_name1:setText" "local e=g.mainData.bagData:getNumByTempId(a.item_id_1)a.label_num1:setText(string.format("%s/%s",e,c))local f=e<c a.slot_1:setIconOpacity(f)if f then a.label_num1:setColor(ccc3(0xdc,0x37,0x37))else a.label_num1:setColor(ccc3(0xce,0xba,0xad))end if d>0 then a.slot_2:addContent(a.item_id_2)a.label_name2:setText" "a.slot_2 ._ui:setVisible(true)local h=a.proxy:getTopAnimalItemMaterialNum(a.item_id_2,a.item)a.label_num2:setText(string.format("%s/%s",h,d))local i=h<d a.label_num2:setVisible(true)a.slot_2:setIconOpacity(i)a.slot_2 ._ui:setVisible(true)if i then a.label_num2:setColor(ccc3(0xdc,0x37,0x37))else a.label_num2:setColor(ccc3(0xce,0xba,0xad))end else a.slot_2 ._ui:setVisible(false)a.label_num2:setVisible(false)end end
_B(_M,"updateValue",5144)
function showSkill(a,b)a.listView:removeAllItems()local c=a.item.dbItem.angry_atk[b+1]local d=g.databaseManager.skillReader:getRowById(c)local e=a:getLabel()e:getUIByName"Label_skillTips":setText(d.desc)a.listView:pushBackCustomItem(e)end
function getLabel(a)local b=g.baseJsonUI:new"UI_topLevelAnimal_starUp_cell"return b end
_B(_M,"updateGift",2)
function updateValue_max(a)local b=a.item.star_level if a.item:getStarMax()==b then a.label_num1:setVisible(false)a.label_num2:setVisible(false)a.slot_1 ._ui:setVisible(false)a.slot_2 ._ui:setVisible(false)end a.star1:setStarNum(a.item.star_level)a.label_des:setVisible(a.isStarMax)a:updateCopper(0)a.image_point:setVisible(false)a.pl_starNext:setVisible(false)local c=a.item:getStarAdd(1)local d=a.item:getStarAdd(a.item.star_level)for e=1,4 do local f=a[string.format("label_attrName%s",e)]local h=a[string.format("label_att_old%s",e)]local i=a[string.format("label_att_new%s",e)]local j=a[string.format("image_point%s",e)]local k=a.item:getStarMax()>b i:setVisible(k)j:setVisible(k)local l=d[e]local m=c[e]if l then local n=g.databaseManager.affixReader:getName(l[1])local o=l[2]+m[2]f:setText(n..lang"translate_4529")h:setText(l[2]or 0)i:setText(o or 0)else f:setText" "h:setText" "i:setText" "end end a.label_levelRequire:setText""local p=a.item.dbItem.angry_atk[a.item.star_level+1]if p then a.image_skill:setVisible(true)local q=g.databaseManager.skillReader:getRowById(p)a.label_skillName:setText(q.name)else a.image_skill:setVisible(false)end a:showSkill(b)end
function updateValue_normal(a)local b=a.item.dbItem a.label_des:setVisible(a.isStarMax)a.label_cost:setVisible(not a.isStarMax)a.image_silver:setVisible(not a.isStarMax)local c=a.item.star_level+1 if c>=a.item:getStarMax()then c=a.item:getStarMax()end a.item_id_1,a.item_id_2=a.record.star_cost[c],0 local d,e=a.record.star_cost_num[c],0 a.slot_1:addContent(a.item_id_1)a.slot_1 ._ui:setVisible(true)a.label_num1:setVisible(true)a.label_name1:setText" "local f=g.mainData.bagData:getNumByTempId(a.item_id_1)a.label_num1:setText(string.format("%s/%s",f,d))local h=f<d a.slot_1:setIconOpacity(h)if h then a.label_num1:setColor(ccc3(0xdc,0x37,0x37))else a.label_num1:setColor(ccc3(0xce,0xba,0xad))end if e>0 then a.slot_2 ._ui:setVisible(true)a.slot_2:addContent(a.item_id_2)a.label_name2:setText" "local i=a.proxy:getTopAnimalItemMaterialNum(a.item_id_2,a.item)a.label_num2:setText(string.format("%s/%s",i,e))local j=i<e a.label_num2:setVisible(true)a.slot_2:setIconOpacity(j)a.slot_2 ._ui:setVisible(true)if j then a.label_num2:setColor(ccc3(0xdc,0x37,0x37))else a.label_num2:setColor(ccc3(0xce,0xba,0xad))end else a.slot_2 ._ui:setVisible(false)a.label_num2:setVisible(false)end a.star1:setStarNum(a.item.star_level)a.star2:setStarNum(c)a:updateCopper(a.record.star_cost_coin[c]or 0)a.image_point:setVisible(true)a.pl_starNext:setVisible(true)local k=a.item:getStarAdd(1)local l=a.item:getStarAdd(a.item.star_level)for m=1,4 do local n=a[string.format("label_attrName%s",m)]local o=a[string.format("label_att_old%s",m)]local p=a[string.format("label_att_new%s",m)]local q=a[string.format("image_point%s",m)]p:setVisible(true)q:setVisible(true)local r=l[m]local s=k[m]if r then local t=g.databaseManager.affixReader:getName(r[1])local u=r[2]+s[2]n:setText(t..lang"translate_4529")o:setText(r[2]or 0)p:setText(u or 0)else n:setText" "o:setText" "p:setText" "end end if a.item.reinforce_level>=a.item.dbItem.star_need_level[c]then a.label_levelRequire:setColor(ccc3(0x2f,0xf1,0x35))a.panel_cost:setVisible(true)a.label_levelRequire:setText""else a.label_levelRequire:setColor(ccc3(0xff,0x1e,0x1e))a.panel_cost:setVisible(false)a.label_levelRequire:setText(string.format(lang"pet_4",a.item.dbItem.star_need_level[c]))end local v,w=b.angry_atk[a.item.star_level+1],b.angry_atk[a.item.star_level+2]if v and w then a.image_skill:setVisible(true)local x=g.databaseManager.skillReader:getRowById(w)a.label_skillName:setText(x.name)else a.image_skill:setVisible(false)end a:showSkill(c)end
function updateCopper(a,b)a.label_cost:setText(b)a.cost_copper=b if b==0 then a.label_cost:setVisible(false)a.image_silver:setVisible(false)else a.label_cost:setVisible(true)a.image_silver:setVisible(true)end end
function onButtonStarUp(a)if a.proxy:getCanStarUp(a.item,true)==false then return end a.proxy:starUp(a.item,a.cost_copper)end
function onStarUp(a,b)ret=b.data a:updateValue()a.topAnimalMainPanel:updateTopAnimalAdvanceStarView()a.topAnimalMainPanel:updateRedPointById(3)g.moduleManager.open(g.panelNameConst.topAnimalStarOkPanel,{item=a.item})end
_B(_M,"onTouchSlot1",2928,"onTouchSlot2",2929)
function initSlot(a)local b=GodAnimalProgressItemSlot:new()local c=a.panel:getUIByName"Image_frame1"b:regUi(c)a.slot_1=b local d=GodAnimalProgressItemSlot:new()local e=a.panel:getUIByName"Image_frame2"d:regUi(e)a.slot_2=d end
function dispose(a)a.star1:dispose()a.star2:dispose()a:removeNote()a.listView:removeAllItems()a.panel:removeFromParentAndCleanup(true)a.proxy=nil super.dispose(a)end end)
_A("game/modules/topAnimal/component/TopAnimalAdvanceStarView","game/modules/godAnimal/component/GodAnimalAdvanceStarView")
_A("game/modules/topAnimal/component/TopAnimalArmatureView","game/modules/godAnimal/component/GodAnimalArmatureView")
_A("game/modules/topAnimal/component/TopAnimalGuideUIAdapter","game/modules/bingShu/component/BingShuGuideUIAdapter")
_R("game/modules/topAnimal/component/TopAnimalInfoUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
GodArmInfoItemAttr=_RM"topAnimal.component.attr.TopAnimalInfoItemAttr"
GodArmInfoItemSkill=_RM"topAnimal.component.attr.TopAnimalInfoItemSkill"
petMainPanel=nil
panel=nil
_B(_M,"ctor",152,"initLayout",2905)
function setItem(a,b)
a:removeItem()
a.godArmInfoItemAttr=GodArmInfoItemAttr:new()
a.godArmInfoItemAttr:setItem(b)
a.listView:pushBackCustomItem(a.godArmInfoItemAttr)
a.godArmInfoItemSkill=GodArmInfoItemSkill:new()
a.godArmInfoItemSkill:setItem(b)
a.listView:pushBackCustomItem(a.godArmInfoItemSkill)
end
function setDbItem(a,b)
a:removeItem()
a.godArmInfoItemAttr=GodArmInfoItemAttr:new()
a.godArmInfoItemAttr:setDbItem(b)
a.listView:pushBackCustomItem(a.godArmInfoItemAttr)
a.godArmInfoItemSkill=GodArmInfoItemSkill:new()
a.godArmInfoItemSkill:setDbItem(b)
a.listView:pushBackCustomItem(a.godArmInfoItemSkill)
end
_B(_M,"update",1346,"removeItem",1305,"dispose",1402) end)
_R("game/modules/topAnimal/component/TopAnimalSlot",function(...) module(...,seeall("lib.Class"),_PS)
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
HeroSlotLock=_RM"heroUnion.component.HeroSlotLock"
FormationProxy=_RM"formation.FormationProxy"
UIEffectUtil=_RU"UIEffectUtil"
TopAnimalItemIcon=_RS"itemIcon.TopAnimalItemIcon"
_ui=nil
_icon=nil
_index=nil
function ctor(a,...)
super.ctor(a,...)
a.openLevel=g.databaseManager.openSwitchReader:getRowById(g.openSwitchConst.NODE_268)["require_lv"]
a.proxy=FormationProxy:ins()
end
_B(_M,"regUI",569,"setLock",6250)
function setData(a,b)
a:removeTopAnimal()
if b then
a._icon=a:_createIcon(b)
a._ui:addChild(a._icon)
a:setIconPlus(false)
else
a:setIconPlus(true)
end
end
_B(_M,"removeTopAnimal",2582,"setIconPlus",6026,"_creatIconPlus",4493)
function _createIcon(a,b)
local c=TopAnimalItemIcon:new()
c:setItemInfo(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
return c
end end)
_R("game/modules/topAnimal/component/TopAnimalStarOkPanel",function(...) module(...,_SM"pet.component.PetAdvanceOkPanel",_PS)
_B(_M,"updateValue",8395)
function getName(a)return g.panelNameConst.topAnimalStarOkPanel end end)
_R("game/modules/topAnimal/component/TopAnimalStrengthUIAdapter",function(...) module(...,seeall"lib.Class",_PS)BaseItemIcon=_RM"heroFormation.component.HeroLvUpItemIcon"AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"ProgressBarAdapter=require"ui.progressBar.ProgressBarAdapter"ItemFactory=_RS("item.ItemFactory"):ins()TopAnimalProxy=_RM"topAnimal.TopAnimalProxy"UIEffectUtil=require"ui.UIEffectUtil"topAnimalMainPanel=nil panel=nil
function ctor(a)a.proxy=TopAnimalProxy:ins()a.isBtnAvailable=true a.itemList=a.proxy.expItemList a:initLayout()a:initItem()a:regNote()a:loadRes()end
_B(_M,"initLayout",8225,"initItem",7543,"createEventTable",6755,"createTabSound",4995)
function regNote(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)regNotification(g.noteConst.TOPANIMAL_REINFORCE_OK,a.onLvUp,a)end
function removeNote(a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.TOPANIMAL_REINFORCE_OK,a)end
_B(_M,"onBagChange",5202,"checkPetLevelUpRequest",5938,"playEffect",1859,"onButtonLvUp",6166)
function showAddExpArm(a,b)g.alertSuspend:showAlert(string.format(lang"translate_1541",b))end
function onLvUp(a,b)local c=b.data a.isBtnAvailable=true local d=c.newlv-a.v1 local e=c.itemCost local f={}local g=a.item:getReinforceExp()local h=a.item:getReinforceAdd(g)local i=a.item:getReinforceAdd(g-d)for j,k in ipairs(a.item.reinforce_attr)do h[j][2]=h[j][2]-i[j][2]table.insert(f,h[j])end local l if c.newlv-a.oldLv>0 then l=function()a.topAnimalMainPanel:onLevelUp(d,f)end else l=function()a:showAddExpArm(c.addExp)end end a:playEffect(l,e)a:updateValue(true)a.topAnimalMainPanel:updateRedPointById(2)end
_B(_M,"onTouchSlot",4017,"setItem",2762,"update",3615,"setHistoryExpInfo",2204,"getHistoryExpInfo",1221)
function updateValue(a,b)if false and b then local c,d,e=a:getHistoryExpInfo()local f,h,i=a.item:getReinforceExp()local j=a:getStrengthExpMap(c,f)local k={lv=c,exp=d,total_exp=e}local l={lv=f,exp=h,total_exp=i}a.progressBarAdapter:play(k,l,j)a.label_exp:setText(string.format("%s/%s",h,i))a:setHistoryExpInfo()else local m,n,o=a.item:getReinforceExp()a:setHistoryExpInfo()a.label_level:setText(m)a.label_exp:setText(string.format("%s/%s",n,o))a.bar:setPercent(n/o*100)end local p if not a.item:isReinforceLimit()then p=a.item:getReinforceAdd(1)else a.label_exp:setText(lang"pet_6")end for q,r in ipairs(a.item.reinforce_attr)do local s=a[string.format("label_attrName%s",q)]local t=a[string.format("label_attr%s",q)]local u=a[string.format("label_attrAdd%s",q)]local v=g.databaseManager.affixReader:getName(r[1])s:setText(string.format("%s:",v))t:setText(r[2])if p then u:setText(string.format("+%s",p[q][2]))else u:setText" "end end end
_B(_M,"getUnlockSkillIsShow",5409,"getStrengthExpMap",5293,"dispose",4241)
if not _patchedRecheck4LoadRes_scripts_game_modules_topAnimal_component_TopAnimalStrengthUIAdapter_lua_V1 then _patchedRecheck4LoadRes_scripts_game_modules_topAnimal_component_TopAnimalStrengthUIAdapter_lua_V1=true function loadRes(a)g.assetManager:loadRes"common/wujiangshengji_bao"end function removeRes(a)g.assetManager:removeRes"common/wujiangshengji_bao"end end end)
_R("game/modules/topAnimal/component/attr/TopAnimalInfoItemAttr",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_topLevelAnimal_info_attr")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.attrBonus=a.panel:getUIByName("Label_attrBonus")
for b=1,4 do
a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)
a["label_name"..b]=a.panel:getUIByName("Label_name"..b)
end
end
function setItem(a,b)
a.item=b
for c,d in ipairs(a.item.attrMap)do
local e=g.databaseManager.affixReader:getName(d[1])
a["label_attr"..c]:setText(string.format("%s",d[2]))
a["label_name"..c]:setText(string.format("%s:",e))
end
a.attrBonus:setText("")
end
_B(_M,"setDbItem",6474,"update",706,"createInstance",239) end)
_R("game/modules/topAnimal/component/attr/TopAnimalInfoItemSkill",function(...) module(...,_SU"BaseUI",_PS)
TopAnimalInfoItemSkillItem=_RM"topAnimal.component.attr.TopAnimalInfoItemSkillItem"
_B(_M,"ctor",152,"initLayout",6779,"createInstance",239,"setItem",7923,"setDbItem",7684)
function createTabEvent(a)
local b={}
b["Button_preview"]=
function()
g.moduleManager.open(g.panelNameConst.topAnimalSkillPreviewPanel,a.itemDb)
end
return b
end
_B(_M,"createTabSound",1961)
function addSkillItem(a,b)
a._container:removeAllChildrenWithCleanup(true)
local c=#b
local d=0
local e=0
a._items={}
for f=1,c do
local g=b[f]
local h=TopAnimalInfoItemSkillItem:new()
h:setSkillId(g,a.item)
local i=h:getSize().height
e=e-i
d=d+i
h:setPosition(ccp(0,e))
a._items[f]=h
a._container:addChild(h,-f,f)
end
for j=1,c do
a._items[j]:setPositionY(d+a._items[j]:getPositionY())
end
a.titlePanel:setPositionY(d)
local k=10
a:setSize(CCSize(a.panel:getSize().width,d+a.titlePanel:getSize().height+k))
end
_B(_M,"update",2) end)
_R("game/modules/topAnimal/component/attr/TopAnimalInfoItemSkillItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_topLevelAnimal_info_skill_item")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.defaultHeight=a.panel:getSize().height
a.label_name=a.panel:getUIByName("Label_name")
a.label_des=a.panel:getUIByName("Label_des")
a.image_skill=a.panel:getUIByName("Image_skill")
end
function setSkillId(a,b,c)
a.record=g.databaseManager.skillReader:getRowById(b)
a.item=c
local d=ImageView:create()
d:ignoreContentAdaptWithSize(false)
d:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a.record["icon"]))
d:setSize(CCSize(80,80))
a.image_skill:addChild(d)
a.image_skill:loadTexture(string.format("gameImage/frame/frame_%s.png",5))
d:setAnchorPoint(ccp(0.5,0.5))
a.label_name:setText(a.record.name)
local e=a:getSkillDes(a.record)
a.label_des:setText(e)
a.height=math.ceil(g.stringUtil.getShowStrLen(e)/(a.label_des:getSize().width/10))*22
if g.config.currentOS~=g.config.TargetIOS then a.height=a.height*1.2 end
if a.height<100 then a.height=100 end
a.panel:setSize(CCSize(a.panel:getSize().width,a.height))
a:setSize(a.panel:getSize())
local f=a.height-a.defaultHeight
a.image_skill:setPositionY(a.image_skill:getPositionY()+f)
a.label_name:setPositionY(a.label_name:getPositionY()+f)
a.label_des:setPositionY(a.label_des:getPositionY()+f)
end
_B(_M,"getSkillNextLevelRequire",3846,"createInstance",239,"getSkillDes",6380,"getSkillValue",4585,"getDarkGoldValue",4627) end)
